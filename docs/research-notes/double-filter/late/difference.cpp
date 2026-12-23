// All-pivot lower bound on the decrease, integer arithmetic. No upper angular input here.
#include <cstdio>
#include <cstdlib>
#include <algorithm>
#include <vector>
using namespace std;
using ll=long long;
using i128=__int128_t;
void ok(bool v){if(!v)abort();}
const int K=160,W=128,cap=1450000;
constexpr int topcut=1950000;int wgt[K][K];int H[K][K],T[K+1][K+1],D[K][K],Z[K][K],mi[K][K],ma[K][K];
struct Box{int x,y,r;};
struct Column{int a,b,c,e;};
static thread_local Column F[2][K][K*3+1];
int raw(int x,int y){
 int i=min(x/W,K-1),j=min(y/W,K-1),a=x-i*W,b=y-j*W;
 return T[i][j]*(W-max(a,b))+T[i+1][j+1]*min(a,b)+T[i+1][j]*max(a-b,0)+T[i][j+1]*max(b-a,0);
}
int upperTime(Box p){
 int t=-3000001;
 for(int x:{p.x,p.x+p.r})for(int y:{p.y,p.y+p.r})t=max(t,(raw(x,y)+W-1)/W);
 return t;
}
void build(int t){
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
  ll fr=H[i][j]+D[i][j];
  // For the scaled density 1.0000024 * (1.000475 * gamma H + D), lower and upper.
  ll top=(H[i][j]*1000500LL+1000000LL*D[i][j]+1100000)/1000000;
  int a=ma[i][j]<=1250000?int(fr)*wgt[i][j]:0;
  int b=Z[i][j]*int(fr);
  int c=min(i,j)>=52&&max(i,j)<=153&&mi[i][j]>=cap&&mi[i][j]<topcut&&mi[i][j]<=t&&H[i][j]?int(top):0;
  F[0][i][K+j]=F[1][i][K*2-1-j]={a,b,c,max(0,D[i][j])};
 }
}
// For each slope bin get two lower chords and one upper chord in 1e-5 units.
Column ray(Box p,int flip,int l,int n){
 int d=n*W,k=l*W,v=max(l,1)*W;
 ll al=0,bl=0,cu=0,eu=0;
 if(flip)p.y=K*W-p.y-p.r;
 int A=(p.y+K*W)*n-l*(p.x+p.r),B=A+p.r*(n+l);
 for(int i=0;i<K;i++,A+=k,B+=k){
  int a=A+min(0,i*W-p.x-p.r), b=B+max(0,(i+1)*W-p.x);
  if(b+k<=K*d||a>=2*K*d)continue;
  const auto *f=F[flip][i];
  ok(a>=0&&b+k<=3*K*d);
  int j=a/d;
  if((j+1)*d>b+k){
   al+=ll(f[j].a)*v;bl+=ll(f[j].b)*v;cu+=ll(f[j].c)*v;eu+=ll(f[j].e)*v;continue;
  }
  ll la=1LL<<60,lb=la,hc=0,he=0;
  for(j++;j*d<=b+k;j++){
   int first=l?clamp(b+k-j*d,0,k):v,last=l?clamp(a+k-j*d,0,k):0;
   auto P=f[j-1],Q=f[j];
   la=min(la,ll(P.a)*v+ll(Q.a-P.a)*(Q.a>P.a?last:first));
   lb=min(lb,ll(P.b)*v+ll(Q.b-P.b)*(Q.b>P.b?last:first));
   he=max(he,ll(P.e)*v+ll(Q.e-P.e)*(Q.e>P.e?first:last));
   hc=max(hc,ll(P.c)*v+ll(Q.c-P.c)*(Q.c>P.c?first:last));
  }
  al+=la;bl+=lb;cu+=hc;eu+=he;
 }
 ll den=ll(K)*v;
 return {int(al/den),int(bl/den),int((cu+den-1)/den),int((eu+den-1)/den)};
}
struct Stats{ll gain, norm, pos;};
Stats check(Box p,int n){
 build(upperTime(p));
 i128 gain=0,norm=0,pos=0;
 for(int axis=0;axis<2;axis++){
  for(int flip=0;flip<2;flip++)for(int l=0;l<n;l++){
   auto r=ray(p,flip,l,n);
   gain+=ll(20)*r.a*r.b+ll(r.b)*r.b;
   norm+=ll(r.c)*r.c;pos+=ll(r.e)*r.e;
  }
  swap(p.x,p.y);
 }
 // 10^9 (2<P/6,B> + <B,B>/60)/60000, 10^9 ||Y||^2.
 i128 den=i128(n)*1000000*10;
 return {ll(gain*303963/(den*3600000)),ll((norm*303964+den-1)/den),ll((pos*303964+den-1)/den)};
}
int main(){
 constexpr int n=768;
 FILE *delta=fopen("d.dat","r"),*ms=fopen("mask.dat","r");FILE *wt=fopen("weight.dat","r");ok(delta&&ms&&wt);
 int k;ok(scanf("%d",&k)==1&&k==K);
 for(auto&r:H)for(int&v:r)ok(scanf("%d",&v)==1&&v>=0&&v<=875337);
 for(auto&r:T)for(int&v:r)ok(scanf("%d",&v)==1&&abs(v)<=3000000);
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
  ok(fscanf(delta,"%d",&D[i][j])==1&&abs(D[i][j])<=6000&&D[i][j]+H[i][j]>=0);
  ok(fscanf(ms,"%d",&Z[i][j])==1&&Z[i][j]>=0&&Z[i][j]<=60);
  ok(fscanf(wt,"%d",&wgt[i][j])==1&&wgt[i][j]>=0&&wgt[i][j]<=6);
  mi[i][j]=min({T[i][j],T[i][j+1],T[i+1][j],T[i+1][j+1]});
  ma[i][j]=max({T[i][j],T[i][j+1],T[i+1][j],T[i+1][j+1]});
  if(Z[i][j])ok(mi[i][j]>=1250000&&ma[i][j]<=cap);
 }
 for(int i=0;i<K;i++)for(int j=0;j<K;j++)ok(H[i][j]==H[j][i]&&D[i][j]==D[j][i]&&Z[i][j]==Z[j][i]&&wgt[i][j]==wgt[j][i]);
 for(int i=0;i<=K;i++)for(int j=0;j<=K;j++)ok(T[i][j]==T[j][i]);
#pragma omp parallel for schedule(dynamic)
 for(int i=0;i<K;i++)for(int j=0;j<=i;j++){
  if(!H[i][j]||ma[i][j]<cap) continue;
  auto r=check({i*W,j*W,W},n);printf("%d %d %d %lld %lld %lld\n",i,j,ma[i][j],r.gain,r.norm,r.pos);
 }
}
