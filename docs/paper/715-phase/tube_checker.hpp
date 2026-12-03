#pragma once
// Deterministic geometric verification only. No search or floating-point pilot.
#include <cstdlib>
// Every adopted closed root cell is verified with exact integer upper bounds.
#include <algorithm>
#include <array>
#include <cassert>
#include <chrono>
#include <climits>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>
#include <omp.h>
using I=long long;
constexpr I Q=1000000,Q2=Q*Q,LIMIT=(I)9999*750*Q2/190000;
I ceildiv(I a,I b){assert(a>=0&&b>0);return (a+b-1)/b;}
// Exact division via a precomputed reciprocal. q is at most one below floor(a/d).
struct DivUp {
 uint64_t d,inv;
 explicit DivUp(uint64_t x):d(x),inv(x==1?0:(uint64_t)(((__uint128_t)1<<64)/x)){assert(x>0);}
 I operator()(uint64_t a) const {
  if(d==1)return a;
  uint64_t q=(uint64_t)(((__uint128_t)a*inv)>>64),r=a-q*d;
  return q+(r!=0)+(r>d);
 }
};

// Stable 30-bit radix sort of the nonnegative projected coordinate (upper word).
void radix_projected(std::vector<uint64_t>& a,std::vector<uint64_t>&tmp,int n){
 for(int pass=0;pass<3;pass++){
  int counts[1024]={0};int shift=32+10*pass;
  for(int k=0;k<n;k++)counts[(a[k]>>shift)&1023]++;
  int start=0;for(int k=0;k<1024;k++){int c=counts[k];counts[k]=start;start+=c;}
  for(int k=0;k<n;k++)tmp[counts[(a[k]>>shift)&1023]++]=a[k];
  std::copy(tmp.begin(),tmp.begin()+n,a.begin());
 }
}
struct Frac{int p,q;};
struct Geom{std::vector<int> vert,query;};
struct Corner{int i,j;};
struct Solver{
 int G,scale,N,H,unit;std::vector<I>w;std::vector<Frac>cuts;
 std::vector<Corner>vertices,queries;
 std::vector<int>qindex;std::array<std::vector<I>,12> kc;
 std::vector<Geom> geoms;
 std::array<I,4> globals;
 Solver(int g,int sc,std::vector<I>in):G(g),scale(sc),w(std::move(in)){
  N=std::getenv("ANGLE_BINS")?std::stoi(std::getenv("ANGLE_BINS")):1024;
  assert(N>=G && N<=8192 && (2*N)%G==0);H=2*N;unit=H/G;
  for(int k=0;k<N;k++)cuts.push_back({2*k+1,2*N});

 }
 I at(int r,int i,int j,int reflect)const{if(i<0||i>=G||j<0||j>=G)return 0;return w[r*G*G+i*G+(reflect?G-1-j:j)];}
 void setup(std::vector<char> selected){
  vertices.clear();queries.clear();qindex.assign(G*G,-1);for(auto&v:kc)v.clear();

  std::array<int,6>rs{0,0,0,1,1,2},ss{1,2,3,2,3,3};
  auto scaled=[&](int r,int i,int j,int reflect)->I{return ceildiv(at(r,i,j,reflect)*scale,100000);};
  for(int i=0;i<=G;i++)for(int j=0;j<=G;j++){
   std::array<I,12>km,kp;bool anym=false,anyp=false;
   for(int k=0;k<12;k++){
    int r=rs[k%6],s=ss[k%6],f=k/6;
    I jl=scaled(r,i-1,j,f)+scaled(s,i-1,j,f)-scaled(r,i-1,j-1,f)-scaled(s,i-1,j-1,f);
    I jr=scaled(r,i,j,f)+scaled(s,i,j,f)-scaled(r,i,j-1,f)-scaled(s,i,j-1,f);
    km[k]=std::max(I(0),jl)-std::max(I(0),jr);
    kp[k]=std::min(I(0),jl)-std::min(I(0),jr);
    if(km[k])anym=true;if(kp[k])anyp=true;
   }
   if(anym){vertices.push_back({i*unit,j*unit-1});for(int k=0;k<12;k++)kc[k].push_back(km[k]);}
   if(anyp){vertices.push_back({i*unit,j*unit+1});for(int k=0;k<12;k++)kc[k].push_back(kp[k]);}
  }

  for(int i=0;i<G;i++)for(int j=0;j<G;j++)if(selected[i*G+j]){qindex[i*G+j]=queries.size();queries.push_back({i,j});}
  int NV=vertices.size(),NQ=queries.size();geoms.resize(cuts.size());
  #pragma omp parallel for schedule(dynamic)
  for(int z=0;z<(int)cuts.size();z++){
   int p=cuts[z].p,q=cuts[z].q;auto&geo=geoms[z];geo.vert.resize(NV);geo.query.resize(NQ);
   std::vector<uint64_t> keys(std::max(NV,NQ)),tmp(keys.size());
   for(int k=0;k<NV;k++)keys[k]=(uint64_t(q*vertices[k].j-p*vertices[k].i+p*H+q)<<32)|uint32_t(k);
   radix_projected(keys,tmp,NV);for(int k=0;k<NV;k++)geo.vert[k]=uint32_t(keys[k]);
   for(int k=0;k<NQ;k++)keys[k]=(uint64_t(unit*(q*queries[k].j-p*queries[k].i)+p*H+q)<<32)|uint32_t(k);
   radix_projected(keys,tmp,NQ);for(int k=0;k<NQ;k++)geo.query[k]=uint32_t(keys[k]);
  }
 }
 std::vector<I> integrate(int r,int s,int reflect)const{
  int pair_id=0;for(int a=0;a<r;a++)pair_id+=3-a;pair_id+=s-r-1;pair_id+=6*reflect;
  int NV=vertices.size(),NQ=queries.size();std::vector<I>out(NQ+1,0),prev(NQ+1,0),cur(NQ+1,0),K(NV),v(NV),d(NV);
  std::vector<int>T(NV),dq(NV);Frac before{0,1};
  for(int z=0;z<(int)cuts.size();z++){
   int p=cuts[z].p,q=cuts[z].q;auto&geo=geoms[z];int n=0;
   for(int id:geo.vert){
    int t=q*vertices[id].j-p*vertices[id].i;I k=kc[pair_id][id];
    if(n&&T[n-1]==t)K[n-1]+=k;else{T[n]=t;K[n]=k;n++;}
   }
   I val=0,der=0,maxval=0;
   for(int a=0;a<n;a++){if(a)val+=I(T[a]-T[a-1])*der;v[a]=val;maxval=std::max(maxval,val);der+=K[a];d[a]=der;assert(val>=0);}
   assert(v[0]==0&&v[n-1]==0&&d[n-1]==0);
   DivUp chord_div(I(p)*H);
   int pl=-1,ph=-1,front=0,back=0,added=0;
   for(int id:geo.query){
    auto c=queries[id];int lo=unit*(q*c.j-p*(c.i+1)),hi=lo+unit*(p+q);
    while(pl+1<n&&T[pl+1]<=lo)pl++;
    while(ph+1<n&&T[ph+1]<=hi)ph++;
    I a=(pl<0?0:v[pl]+I(lo-T[pl])*d[pl]);
    I b=(ph<0?0:v[ph]+I(hi-T[ph])*d[ph]);
    while(added<n&&T[added]<=hi){while(front<back&&v[dq[back-1]]<=v[added])back--;dq[back++]=added++;}
    while(front<back&&T[dq[front]]<lo)front++;
    I mx=std::max(a,b);if(front<back)mx=std::max(mx,v[dq[front]]);
    assert(mx>=0&&mx<=I(p)*H*13000000LL);
    cur[id]=chord_div(mx);
   }

   cur[NQ]=chord_div(maxval);
   DivUp bin_div(N);
   for(int id=0;id<=NQ;id++)out[id]+=bin_div(cur[id]*cur[id]);

  }
  return out;
 }

 std::vector<I> risks(){
  for(int r=0;r<4;r++)for(int i=0;i<G;i++)for(int j=0;j<G;j++)assert(at(r,i,j,0)==at(r,j,i,0));
  std::array<int,6>rs{0,0,0,1,1,2},ss{1,2,3,2,3,3};std::array<std::vector<I>,12>ints;
  #pragma omp parallel for schedule(dynamic)
  for(int k=0;k<12;k++)ints[k]=integrate(rs[k%6],ss[k%6],k/6);
  globals.fill(0);int nq=queries.size();
  for(int k=0;k<6;k++){I x=2*(ints[k][nq]+ints[k+6][nq]);globals[rs[k]]+=x;globals[ss[k]]+=x;}
  std::vector<I>out(4*G*G,LLONG_MAX/100);
  for(auto c:queries)for(int r=0;r<4;r++)out[r*G*G+c.i*G+c.j]=0;
  for(int k=0;k<6;k++)for(int id=0;id<(int)queries.size();id++){
   auto c=queries[id];int i=c.i,j=c.j;
   int b=qindex[j*G+i],a1=qindex[i*G+G-1-j],b1=qindex[j*G+G-1-i];assert(b>=0&&a1>=0&&b1>=0);
   I x=ints[k][id]+ints[k][b]+ints[k+6][a1]+ints[k+6][b1];
   out[rs[k]*G*G+i*G+j]+=x;out[ss[k]*G*G+i*G+j]+=x;
  }
  for(int r=0;r<4;r++)for(int i=0;i<G*G;i++)out[r*G*G+i]=std::min(out[r*G*G+i],globals[r]);
  return out;
 }
};