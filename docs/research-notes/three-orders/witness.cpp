// Lower enclosure at fixed pivot coordinates.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
using namespace std;
using L=int64_t;
using W=__int128_t;
constexpr int K=160,G=65536, N=131072;
int H[K][K],D[K][K],T[K+1][K+1];
void need(bool b){if(!b)abort();}
struct Seg{
 L a,b;
 L len() const{return max(L(0),b-a);}
 void le(L p,L q){
  if(q>0){if(p>=0)b=0;else b=min(b,L(W(-p)*G*N/q));}
  else if(q<0){if(p>0)a=max(a,L((W(p)*G*N-q-1)/(-q)));}
  else if(p>0)b=0;
 }
};
Seg both(Seg x,Seg y){return {max(x.a,y.a),min(x.b,y.b)};}
void test(int px,int py,int layer){
 W total=0,risk=0;
 need(H[px-1][py-1]>0&&T[px][py]<915000);
 for(int axis=0;axis<2;axis++)for(int sign:{-1,1})for(int l=0;l<N;l++){
  int x=axis?py:px,y=axis?px:py;
  L ch=0,wt[3]={};
  for(int r=0;r<x;r++){
   int i=x-1-r;
   const int j0=(r*l)/N,j1=(r+1)*(l+1)/N;
   for(int j=j0;j<=j1;j++){
    int k=sign>0?y+j:y-1-j;
    if(k<0||k>=K||!H[i][k])continue;
    Seg z{L(r)*G,L(r+1)*G};
    if(l==0&&j)continue;
    if(l)z.a=max(z.a,(L(j)*N*G+l-1)/l);
    z.b=min(z.b,L(j+1)*N*G/(l+1));
    if(!z.len())continue;
    L a=T[i][k],b=T[i+1][k],c=T[i][k+1],d=T[i+1][k+1];
    if(min({a,b,c,d})>=915000)continue;
    Seg f=z,g{0,0};
    if(max({a,b,c,d})>=915000){
     auto clip=[&](L u,L v){
      Seg w=z;
      w.le(a-915000+u*(x-i)+v*(y-k),-u*N+sign*v*l+max(L(0),sign*v));
      return w;
     };
     f=clip(b-a,d-b);g=clip(d-c,c-a);
     if(b+c>=a+d){f=both(f,g);g={0,0};}
    }
    auto len=[&](Seg w){
     return both(f,w).len()+both(g,w).len()-both(both(f,g),w).len();
    };
    ch+=H[i][k]*len(z);
    for(int u=0;u<layer;u++){
     int lo=u==0?0:u==1?76:80,hi=u==0?76:u==1?80:320;
     Seg w=z;
     w.le(x+y-hi,-N+sign*l+max(0,sign));
     w.le(lo-x-y,N-sign*l+max(0,-sign));
     wt[u]+=(H[i][k]+D[i][k])*len(w);
    }
   }
  }
  total+=W(ch)*ch;
  for(int i=0;i<layer;i++)for(int j=0;j<layer;j++){
   int z[3]={565,304,160};
   int m=1+(i!=j)+(i!=layer-1&&j!=layer-1);
   risk+=W(wt[i])*wt[j]*(12000-(6/m)*min(z[i],z[j]));
  }
 }
 W U=L(100000)*G*K,den=U*U*N;
 int B=int(303963*total/den),R=int(303963*(risk/12000)/den);
 printf("layer=%d pivot=(%d,%d) B_lower=%d R_lower=%d\n",layer,px,py,B,R);
}
int main(){
 int k;need(scanf("%d",&k)==1&&k==K);
 for(auto&r:H)for(int&x:r)need(scanf("%d",&x)==1);
 for(auto&r:T)for(int&x:r)need(scanf("%d",&x)==1);
 FILE*f=fopen("delta.dat","r");need(f!=nullptr);
 for(auto&r:D)for(int&x:r)need(fscanf(f,"%d",&x)==1);
 fclose(f);
 for(int i=0;i<K;i++)for(int j=0;j<K;j++)need(H[i][j]==H[j][i]&&D[i][j]==D[j][i]&&H[i][j]+D[i][j]>=0);
 test(52,24,1);test(65,15,2);test(82,5,3);
}
