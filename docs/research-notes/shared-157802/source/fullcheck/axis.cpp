// Uniform envelopes for the first slope band. All selected replacements
// are common across the entire pivot triangle. Requires the hashed 160 table.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdint>
using I=__int128_t;
using L=int64_t;
using U=uint64_t;
constexpr L D=1638400000LL, R=1LL<<24, M=1000000000000LL;
constexpr int K=160;
using Three=std::array<I,3>;
static I peak(const Three& v) {return std::max({v[0],v[1],v[2]});}
static L floor_div(L x,L y){return x/y-(x%y<0);}
// Axis chart 0 uses (1,t), chart 1 uses (t,1). t in [l/f,r/f] signed.
// hi is ceil(max(0.978, max S(z_k))*10^12).
extern "C" L strip(const L* G,const L*S,const L*z,L hi,int chart,int f,int l,int r){
 assert(0<=chart && chart<=1 && f>0 && f<=65536 && -f<=l && l<r && r<=f);
 L xl=160*D,xh=0,yl=160*D,yh=0;
 for(int a=0;a<3;++a){
  L x=z[2*a+chart],y=z[2*a+1-chart];
  xl=std::min(xl,x);xh=std::max(xh,x);yl=std::min(yl,y);yh=std::max(yh,y);
 }
 L sum=0;
 for(int i=0;i<K;++i){
  L a=i*D-xh,b=(i+1)*D-xl;
  L left=yl*f+std::min({a*l,a*r,b*l,b*r});
  L right=yh*f+std::max({a*l,a*r,b*l,b*r});
  int low=std::max<L>(0,floor_div(left-1,D*f));
  int high=std::min<L>(159,floor_div(right,D*f));
  L mx=0;
  for(int j=low;j<=high;++j){
   int x=chart?j:i,y=chart?i:j;
   L g=G[x*K+y];
   if(g<=mx)continue;
   const L *s=S+161*x+y;
   if(std::min({s[0],s[1],s[161],s[162]})<hi)mx=g;
  }
  sum+=mx;
 }
 return (sum+K*(M/1000000)-1)/(K*(M/1000000));
}
static Three old_bin(const L* h,const L*u,const L*B,int g,int ratio,int k){
 const L *v=h+7*(k/ratio);
 int s=k%ratio;
 Three t{};
 for(int a=0;a<3;++a){
  L z[2],p[2];
  for(int e=0;e<2;++e){
   L b=0;
   for(int j=0;j<3;++j)b+=B[3*a+j]*v[1+2*j+e];
   z[e]=(b+g-1)/g;
  }
  for(int e=0;e<2;++e){
   L b=((ratio-s-e)*z[0]+(s+e)*z[1]+ratio-1)/ratio;
   p[e]=(b+v[0]*u[6*k+2*a+e]+R-1)/R;
  }
  t[a]=I(p[0])*p[0]+I(p[1])*p[1]+I(p[0])*p[1];
 }
 return t;
}
// H contains all 4 angular bands, rational units as in shared.merge.
// Replace any one block only when this improves the maximum of the 3 bounds.
extern "C" int tighten(const L* G,const L*S,const L*z,L hi,const L*h,const L*u,
                        const L*B,int g,int n,int ratio,U*out){
 assert(g>=1&&g<=16&&ratio>=1&&ratio<=16&&n%32==0&&n*ratio<=8192);
 Three H;
 for(int a=0;a<3;++a)H[a]=I(out[2*a])*(I(1)<<64)+out[2*a+1];
 int changes=0;
 int f=8*n*ratio,len=n*ratio/4;
 for(int c=0;c<4;++c){
  int sign=(c&1)?-1:1;
  for(int l=0;l<std::min(64,len);l=l?2*l:1){
   int r=std::min(len,l?2*l:1);
   int x=sign>0?l:-r,y=sign>0?r:-l;
   L e=strip(G,S,z,hi,c/2,f,x,y);
   I cap=3*I(e)*e;
   for(int j=l;j<r;j++){
    int k=c*len+(sign>0?j:len-1-j);
    Three cost=old_bin(h,u,B,g,ratio,k);
    if(peak(cost)<=cap)continue;
    Three trial;
    for(int a=0;a<3;++a){
     assert(H[a]>=cost[a]);
     trial[a]=H[a]-cost[a]+cap;
    }
    if(peak(trial)<peak(H)){H=trial;++changes;}
   }
  }
 }
 for(int a=0;a<3;++a){out[2*a]=H[a]>>64;out[2*a+1]=H[a];}
 return changes;
}
