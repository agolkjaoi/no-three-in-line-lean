// Positive rank-one bound, compressed on a coarse triangle and angular mesh.
#include <algorithm>
#include <cstdint>
#include <cassert>
#include <cmath>
using I=__int128_t;
using L=int64_t;
constexpr L F=6000000000000LL,R=1LL<<24;
inline L isqrt(I a){
 assert(0<a&&a<=I(F+60000)*(F+60000)*100000*100000);
 L d=(L)sqrt((double)a);
 assert(d>=1&&d<1000000000000000000LL);
 while(I(d)*d>a)d--;
 while(I(d+1)*(d+1)<=a)d++;
 assert(d>=1);
 return d;
}
extern "C" void reduce21(const L*b,int bins,const L*A,L*dest){
 for(int t=0;t<bins;t++,b+=126,dest+=7){
  int active[21],k=0;
  L h[21]={},f[21]={},total=0;
  for(int j=0;j<21;j++){
   for(int i=0;i<6;i++)h[j]+=b[21*i+j];
   if(h[j])active[k++]=j;
   total+=h[j];
  }
  if(!k){for(int j=0;j<7;j++)dest[j]=0; continue;}
  int s=0;
  while((total>>s)>100000)++s;
  for(int j=0;j<k;j++)h[active[j]]>>=s;
  I sum=0;
  for(int i=0;i<k;i++){
   int l=active[i];
   for(int j=0;j<k;j++){
    int r=active[j];
    f[l]+=A[21*l+r]*h[r];
   }
   sum+=I(f[l])*h[l];
  }
  L den=isqrt(F*sum);
  L eta=3*R;
  for(int i=0;i<k;i++){
   int l=active[i];
   f[l]=(I(f[l])*R+den-1)/den;
   assert(f[l]>0&&f[l]<=2*R);
   eta=std::min(eta,f[l]);
  }
  dest[0]=eta;
  for(int p=0;p<6;p++){
   L x=0;
   for(int i=0;i<k;i++){
    int l=active[i];x+=(f[l]-eta)*b[21*p+l];
   }
   dest[1+p]=x;
  }
 }
}
// The 3 rows of G are the barycentric coordinates of the child vertices, scaled by g.
// Compressed residual endpoints are in units 1/(R*10^6), total endpoints in units 1/10^6.
extern "C" void assemble(const L*r,const L*u,int coarse,int ratio,const L*G,int g,uint64_t*out){
 assert(g>=1&&g<=16&&ratio>=1&&ratio<=16);
 I H[3]={};
 for(int t=0;t<coarse;t++,r+=7){
  L z[3][2];
  for(int a=0;a<3;a++)for(int e=0;e<2;e++){
   L x=0;
   for(int i=0;i<3;i++)x+=G[3*a+i]*r[1+2*i+e];
   z[a][e]=(x+g-1)/g;
  }
  for(int s=0;s<ratio;s++,u+=6){
   for(int a=0;a<3;a++){
    L p[2];
    for(int e=0;e<2;e++){
     int k=s+e;
     L x=((ratio-k)*z[a][0]+k*z[a][1]+ratio-1)/ratio;
     x+=r[0]*u[2*a+e];
     p[e]=(x+R-1)/R;
    }
    H[a]+=I(p[0])*p[0]+I(p[0])*p[1]+I(p[1])*p[1];
   }
  }
 }
 for(int i=0;i<3;i++){*out++=H[i]>>64;*out++=H[i];}
}
