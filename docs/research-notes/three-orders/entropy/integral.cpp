// Bounds for integral of J^3 and the symmetric saved cubic, slopes [-1,1].
// Compile with g++ -O3 -fopenmp -std=c++17 -fsanitize=signed-integer-overflow -fno-sanitize-recover=all
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <numeric>
#include <array>
using namespace std;
using ll=long long;
using I=__int128_t;
constexpr int K=160,M=14;
int H[K][K],T[K+1][K+1],C[K][K];
void need(bool x){if(!x)abort();}
using Vec=array<int,M>;
constexpr int z[M]={5650,3040,3040,1600,1600,220,190,150,130,110,80,40,20,0};
constexpr bool pure[M]={true,true,false,true,false};
struct Frac{int a,q;};
struct Chord{Vec lo;int hi;};
struct Pair{int i,k;};
int pos(int a,int q,int i,int j){return a*(K-i)+q*j;}
// k=q K b+aK. Compute line coordinates for each integer k.
vector<Chord> trace(Frac f,int flip){
    int a=f.a,q=f.q,n=(a+q)*K;
    vector<Chord> out(n+1);if(!a)return out;
    vector<Vec> v(n+1);
    for(int i=0;i<K;i++)for(int j=0;j<K;j++){
       int y=flip?K-1-j:j,k=pos(a,q,i,j),c=C[i][y],h=H[i][y];
       v[k][c]+=h;v[k+q][c]-=h;
    }
    Vec cur={};
    for(int k=0;k<=n;k++)for(int i=0;i<M;i++){
        cur[i]+=v[k][i];
        v[k][i]=cur[i];
    }
    ll sum[M]={};
    for(int k=0;k<a;k++)for(int i=0;i<M;i++)sum[i]+=v[k][i];
    int d=a*K;
    for(int k=0;k<=n;k++){
        ll all=0;
        for(int i=0;i<M;i++){
            out[k].lo[i]=sum[i]/d;all+=sum[i];
            sum[i]-=v[k][i];
            if(k+a<=n)sum[i]+=v[k+a][i];
        }
        out[k].hi=1+(all+d-1)/d;
    }
    return out;
}
inline I signed_cubic(const Vec& x){
   ll l=0,r=0;
   for(int u:x)r+=u;
   I res=0;
   for(int i=0;i<M-1;i++){
       ll w=x[i];r-=w;
       if(w){
           ll base=(pure[i]?6:2)*w*w+(pure[i]?9:6)*w*(l+r)+12*l*r;
           res+=I(base)*z[i]*w;
           l+=w;
       }
   }
   return res;
}
inline I endpoint(int a,int b){
    return (I(a)*a+I(b)*b)*(a+b);
}
pair<I,I> cell(Frac x,Frac y,int flip,const vector<Chord>&X,const vector<Chord>&Y){
    int a=x.a,q=x.q,b=y.a,s=y.q;
    need(q*b-a*s==1);
    vector<Pair> ord((a+b+q+s)*K+1,{-1,-1});
    for(int i=0;i<=K;i++)for(int j=0;j<=K;j++){
        int k=pos(a,q,i,j),l=pos(b,s,i,j);
        need(ord[k+l].i==-1);
        ord[k+l]={k,l};
    }
    int k0=-1,l0=-1,q0=0,s0=0;
    I a00=0,a01=0,a10=0,a11=0,credit=0;
    Vec prev={}; I old=0;
    for(auto [k,l]:ord)if(k>=0){
        Chord u=a?X[k]:Y[l],v=Y[l];
        Vec cur,mid;
        for(int i=0;i<M;i++){
           cur[i]=min(u.lo[i],v.lo[i]);
           mid[i]=prev[i]+cur[i];
        }
        I now=signed_cubic(cur);
        if(k0>=0){
            int w0=(k-k0)*s,w1=(l-l0)*q;need(w0>=0&&w1>=0);
            I c0=endpoint(q0,u.hi),c1=endpoint(s0,v.hi);
            a00+=c0*w0;a01+=c1*w0;a10+=c0*w1;a11+=c1*w1;
            credit+=(2*(old+now)+signed_cubic(mid))*(w0+w1);
        }
        k0=k;l0=l;q0=u.hi;s0=v.hi;prev=cur;old=now;
    }
    I den=I(K)*q*q*s*s*1000;
    I lower=credit/(24*120000*den);
    I num,dd;
    if(!a){num=a01+a11;dd=8*den;}
    else{
        int m=a*s;
        num=2*m*(2*a00+a01+a10+2*a11)+max(I(0),a01-a00)+max(I(0),a11-a10);
        dd=48*m*den;
    }
    return {(num+dd-1)/dd,lower};
}
int main(){
    for(int i=0;i<K;i++)for(int j=0;j<K;j++){
        need(scanf("%d%d",&H[i][j],&C[i][j])==2);
        need(0<=H[i][j]&&H[i][j]<=8800000&&0<=C[i][j]&&C[i][j]<M);
    }
    for(int i=0;i<K;i++)for(int j=0;j<K;j++)
        need(C[i][j]==C[j][i]&&H[i][j]==H[j][i]);
    vector<Frac> fs;
    for(int q=1;q<=K;q++)for(int a=0;a<=q;a++)if(gcd(a,q)==1)fs.push_back({a,q});
    sort(fs.begin(),fs.end(),[](Frac x,Frac y){return x.a*y.q<x.q*y.a;});
    ll up=0,low=0;

#pragma omp parallel for reduction(+:up,low)
    for(int f=0;f<2;f++){
        auto X=trace(fs[0],f);
        for(int i=1;i<(int)fs.size();i++){
            auto Y=trace(fs[i],f);
            auto [u,l]=cell(fs[i-1],fs[i],f,X,Y);
            need(u>=0&&u<=100000000000000000LL&&l>=0&&l<=100000000000000000LL);
            up+=ll(u);low+=ll(l);X.swap(Y);
            if(!f&&!(i%1000)){printf("step %d\n",i);fflush(stdout);}
        }
    }
    printf("upper %lld\nlower %lld\n",up,low);
}
