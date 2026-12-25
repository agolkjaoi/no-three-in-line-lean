#include <cmath>
#include <cassert>
#include <cstdio>
#include <algorithm>
#include <vector>
#include <array>
using namespace std;
const int K=160,M=K+1,C=K*K;
struct Seg{int cell;double a,b;double t1,t2;};
struct XY{double x,y;};
inline double interp(double x,double y,const double*T,int i,int j){
 double u=x-i,v=y-j; const double*w=T+i*M+j;
 return w[0]+(w[M+1]-w[0])*min(u,v)+(u>v?(w[M]-w[0])*(u-v):(w[1]-w[0])*(v-u));
}
template<class F> inline void line(double x,double y,double dx,double dy,const double*T,F func){
 double rx=1/dx,ry=1/dy,rd=1/(dx-dy);
 double a=max((dx>0?-x:K-x)*rx,(dy>0?-y:K-y)*ry);
 int i=clamp(int(floor(x+dx*(a+1e-11))),0,K-1),j=clamp(int(floor(y+dy*(a+1e-11))),0,K-1);
 int ix=dx>0?1:-1,iy=dy>0?1:-1;
 double px=rx*(i+(ix>0)-x),py=ry*(j+(iy>0)-y);
 while(i>=0&&i<K&&j>=0&&j<K){
  double w=min(px,py);
  if(w>a+1e-12){
    int cell=i*K+j;
    auto val=[&](double r){return interp(x+r*dx,y+r*dy,T,i,j);};
    double d=(i-j+y-x)*rd;
    if(d<=a+1e-11||d>=w-1e-11)func(Seg{cell,a,w,val(a),val(w)});
    else{double t=val(d);func(Seg{cell,a,d,val(a),t});func(Seg{cell,d,w,t,val(w)});}
  }
  a=w;
  if(px<=py){i+=ix;px+=abs(rx);}else{j+=iy;py+=abs(ry);}
 }
}
inline double clip(double t1,double t2,double t){
 if(max(t1,t2)<=t)return 1;
 if(min(t1,t2)>=t)return 0;
 return (t-min(t1,t2))/abs(t1-t2);
}
extern "C" void baseline(const double*T,const double*G,int n,const XY *pts,int N,double *res){
#pragma omp parallel for schedule(dynamic,8)
 for(int z=0;z<n;z++){
  double x=pts[z].x,y=pts[z].y;int i=clamp(int(x),0,K-1),j=clamp(int(y),0,K-1);
  double tm=interp(x,y,T,i,j);
  double ans[10]={};
  for(int k=0;k<4*N;k++){
   double t=((k%N)+0.5)/N;int dir=k/N;
   double dx=dir<2?1:t,dy=dir<2?t:1;if(dir&1)dy=-dy;
   double ch=0,s[3]={};
   line(x,y,dx,dy,T,[&](const Seg&q){
    double d=G[q.cell]*(q.b-q.a)/K;
    if(!d||min(q.t1,q.t2)>tm)return;
    ch+=d*clip(q.t1,q.t2,tm);
    if(max(q.t1,q.t2)<.915){
     double a=x+y+(dx+dy)*q.a,b=x+y+(dx+dy)*q.b;
     double p1=clip(a,b,76),p2=clip(a,b,80);
     s[0]+=d*p1;s[1]+=d*(p2-p1);s[2]+=d*(1-p2);
    }
   });
   ans[0]+=ch*ch;ans[1]+=s[0]*s[0];ans[2]+=s[1]*s[1];ans[3]+=s[2]*s[2];
   ans[4]+=2*s[0]*s[1];ans[5]+=2*(s[0]+s[1])*s[2];
  }
  for(int k=0;k<6;k++)res[7*z+k]=ans[k]*3/(M_PI*M_PI*N);
  res[7*z+6]=tm;
 }
}
