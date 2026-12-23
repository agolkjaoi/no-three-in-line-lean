// Uniform lower bounds on <J_1,J_2> and ||J_2||^2 for late pivots.
// Lines are parametrized by S=X+Y and t=dX/dS.
#include <cstdio>
#include <cstdlib>
#include <algorithm>
#include <cstdint>
using namespace std;
using W=__int128_t;
using L=int64_t;
int H[160][160],T[161][161],D[160][160];
constexpr int K=160,M=1024,U=4;
int low[160][160],high[160][160];
void need(bool b){if(!b)abort();}
int main(){
 int k;need(scanf("%d",&k)==1&&k==K);
 for(auto&r:H)for(int&x:r)need(scanf("%d",&x)==1);
 for(auto&r:T)for(int&x:r)need(scanf("%d",&x)==1);
 FILE*f=fopen("delta.dat","r");need(f);
 for(auto&r:D)for(int&x:r)need(fscanf(f,"%d",&x)==1);
 fclose(f);
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
  low[i][j]=min({T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]});
  high[i][j]=max({T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]});
  need(H[i][j]+D[i][j]>=0);
  if(i+j<80&&H[i][j])need(high[i][j]<915000);
 }
 int worst=100000000,oi=0,oj=0,count=0;
 for(int i=0;i<K;i++)for(int j=0;j<=i;j++){
  if(!H[i][j]||high[i][j]<1250000)continue;
  need(i+j>80);count++;
  W sum11=0,sum12=0,sum22=0;
  for(int a=-M;a<2*M;a++){
   L s1=0,s2=0;
   for(int s=57*U;s<80*U;s++){
    // For fixed S and pivot, X decreases with t. At an endpoint take all box extrema.
    // Y has the same formula with the pivot indices exchanged and t -> 1-t.
    int den=U*M;
    auto base=[&](int i,int j,int t){return i*den-((i+j)*U-s)*t;};
    auto lo=[&](int i,int j,int t){return base(i,j,t)+U*(min(0,M-t)+min(0,-t))+min(0,t);};
    auto hi=[&](int i,int j,int t){return base(i,j,t)+U*(max(0,M-t)+max(0,-t))+max(0,t);};
    int x0=lo(i,j,a+1),x1=hi(i,j,a);
    int y0=lo(j,i,M-a),y1=hi(j,i,M-a-1);
    if(x0<0||y0<0||x1>K*den||y1>K*den)continue;
    int v=10000000;
    for(int x=x0/den;x<=(x1-1)/den;x++)for(int y=y0/den;y<=(y1-1)/den;y++)
      v=min(v,H[x][y]+D[x][y]);
    (s<76*U?s1:s2)+=v;
   }
   sum11+=s1*s1;sum12+=s1*s2;sum22+=s2*s2;
  }
  L den=100000*K*U;
  int score=int(W(303963)*(15*sum11+64*sum12+48*sum22)*1000/(W(12000)*den*den*M));
  printf("%d %d %d\n",i,j,score);
  if(score<worst){worst=score;oi=i;oj=j;}
 }
 printf("cells=%d min_gain_in_billionths=%d at %d %d\n",count,worst,oi,oj);
}
