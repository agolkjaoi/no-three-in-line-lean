#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
using namespace std;
constexpr int K=160,N=128;
using L=int64_t;
int H[K][K],T[K+1][K+1],A[K][K],B[K][K];
void need(bool b){if(!b)abort();}
L score(int i,int j){
 L total=0;
 int cut=B[i][j];
 for(int axis=0;axis<2;axis++){
  for(int s:{-1,1}){
   int lo[K],hi[K];
   for(int p=52;p<154;p++){
    lo[p]=K;hi[p]=-1;
    for(int q=52;q<154;q++)if(H[p][q]&&A[p][q]>=1250000&&A[p][q]<=cut){
     lo[p]=min(lo[p],q);hi[p]=max(hi[p],q+1);
    }
   }
   for(int l=0;l<N;l++){
    int v=0;
    for(int p=52;p<154;p++){
      if(hi[p]<lo[p])continue;
      int a=s*(p-i)-1,b=a+2;
      if(N*j+a*l+min(a,0)<N*hi[p] && N*(j+1)+b*l+max(b,0)>N*lo[p])v++;
    }
    total+=v*v;
   }
  }
  swap(i,j);
 }
 return total;
}
int main(){
 int k;need(scanf("%d",&k)==1&&k==K);
 for(auto&r:H)for(int&x:r)need(scanf("%d",&x)==1);
 for(auto&r:T)for(int&x:r)need(scanf("%d",&x)==1);
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
  A[i][j]=min({T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]});
  B[i][j]=max({T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]});
 }
 for(int i=0;i<K;i++)for(int j=0;j<=i;j++){
  if(!H[i][j]||B[i][j]<1250000)continue;
  printf("%d %d %lld\n",i,j,(long long)score(i,j));
 }
}
