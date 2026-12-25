// Upper interpolation for a triangle, a specified pivot clock and role.
#include <array>
#include <algorithm>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <vector>
using namespace std;
using I=__int128_t;using L=int64_t;
constexpr L M=1000000000000LL,D=1638400000LL,R=1638400000LL,LD=R/D;
#ifdef TOTAL
constexpr bool total_mode=true;
#else
constexpr bool total_mode=false;
#endif
constexpr int K=160,V=3,Q=total_mode?1:21;
struct Point{L x,y;};
struct Face{L a,b; I c[V];};
struct Bin{I u[V][2][Q];};
constexpr L ED[]={12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76};
constexpr L T0=978*M/1000,T1=1052*M/1000,T2=112*M/100;
struct Plane{L a,b,base;};
Plane plane(const L*field,int i,int j,int h){
 const L *f=field+161*i+j;
 return {(h?f[162]-f[1]:f[161]-f[0]),(h?f[1]-f[0]:f[162]-f[161]),f[0]};
}
I val(Plane p,int i,int j,Point z){return I(p.base)*D+I(p.a)*(z.x-D*i)+I(p.b)*(z.y-D*j);}
inline I up(I a,I b){assert(b>0);return a<=0?a/b:(a+b-1)/b;}
inline I dn(I a,I b){return -up(-a,b);}
struct Row{L value[V][2];};
template<typename W>inline bool evalnode(const Face &f,W a,W b,int n,Row &out){
 assert(a>=0&&b>=0&&a+b>0);
 for(int k=0;k<V;k++){
  W p=W(f.c[k])*n*LD;
  W x,y;
  if(p>0){
   assert(a&&b);x=(p+a-1)/a;y=(p+b-1)/b;
  }else{
   W z=max(-W(1000)*R,(2*p)/(a+b));
   W num=z*(b-a),den=a+b;
   W q=num/den,r=num%den;
   x=z+q+(r>0);y=z-q+(r<0);
  }
  if(x>1000*R||y>1000*R)return false;
  out.value[k][0]=(L)x;out.value[k][1]=(L)y;
 }
 return true;
}
inline void constnode(const Face &f,Row &out){
 for(int k=0;k<V;k++)out.value[k][0]=out.value[k][1]=f.c[k];
}
#include "hinge.h"
struct Data{
 const L *T,*U,*S,*G;const Point*z;int v,n;
 I clock[V];L xmin,xmax,ymin,ymax;
 I low,high;
 int ci,cj,tri,right;
 void initialise(){
  auto p=plane(v<18?U:S,ci,cj,tri);
  for(int k=0;k<V;k++)clock[k]=val(p,ci,cj,z[k]);
  if(total_mode){
   assert(v>=18);
   for(I& tick:clock)tick=max(tick,I(T0)*D);
  }
  low=*min_element(clock,clock+V);high=*max_element(clock,clock+V);
  xmin=ymin=160*D;xmax=ymax=0;
  for(int k=0;k<V;k++){
   xmin=min(xmin,z[k].x);xmax=max(xmax,z[k].x);
   ymin=min(ymin,z[k].y);ymax=max(ymax,z[k].y);
  }
  right=-1;
  if(total_mode) for(int i=0;i<3;i++){
   auto j=(i+1)%3,k=(i+2)%3;
   if(z[j].x+z[k].x==xmin+xmax&&z[j].y+z[k].y==ymin+ymax){right=i;break;}
  }
 }
 struct Task{int i,j,label;};
 struct Work{Corr hbulk;vector<Task> cells;};
 void prepare(Work &queue)const{
  auto &hbulk=queue.hbulk;
  if constexpr(total_mode){
   const L lo=dn(low,D), hi=up(high,D), border=160*D/n;
   queue.cells.reserve(1024);
   for(int i=0;i<K;i++){
    bool nearx=(i*D<=xmax+border && (i+1)*D>=xmin-border);
    for(int j=0;j<K;j++){
     L g=G[i*K+j];if(!g)continue;
     const L *p=S+161*i+j;
     L a=min(min(p[0],p[1]),min(p[161],p[162]));
     if(a>=hi)continue;
     L b=max(max(p[0],p[1]),max(p[161],p[162]));
     if(b<=lo){
      hbulk.cell(i,j,0,g);
      if(nearx || (j*D<=ymax+border && (j+1)*D>=ymin-border))
       queue.cells.push_back({i,j,0});
     }else queue.cells.push_back({i,j,-1});
    }
   }
   hbulk.compact();
   return;
  }

  for(int i=0;i<K;i++)for(int j=0;j<K;j++){
   L g=G[i*K+j];if(!g)continue;
   int q=161*i+j;
   auto range=[&](const L *f){return pair<L,L>{min({f[q],f[q+1],f[q+161],f[q+162]}),max({f[q],f[q+1],f[q+161],f[q+162]})};};
   auto [ta,tb]=range(T);
   if(!total_mode&&v<18&&ta>=T0)continue;
   int stage=(ta>=T0)+(ta>=T1)+(ta>=T2);
   auto [ca,cb]=range(stage?S:U);
   if(!total_mode&&((v<18&&!stage)||(v>=18&&stage))&&I(ca)*D>=high)continue;
   int dlo=lower_bound(ED,ED+17,abs(i-j))-ED,dhi=upper_bound(ED,ED+17,abs(i-j))-ED;
   if(total_mode&&I(range(S).first)*D>=high)continue;
   if(total_mode ? I(range(S).second)*D<=low :
     (stage==(tb>=T0)+(tb>=T1)+(tb>=T2)&&(stage||dlo==dhi)&&((v>=18&&!stage)||I(cb)*D<=low))){
    int label=total_mode?0:(stage?stage+17:dlo);
    hbulk.cell(i,j,label,g);
    L dx=max({L(0),i*D-xmax,xmin-(i+1)*D});
    L dy=max({L(0),j*D-ymax,ymin-(j+1)*D});
    if(min(dx,dy)*n<=160*D)queue.cells.push_back({i,j,label});
   }else queue.cells.push_back({i,j,-1});
  }
  hbulk.compact();
 }
 void chunk(int chart,int li,int ri,Bin *out,const Work&queue)const{
  const auto &hbulk=queue.hbulk;
  for(auto key:queue.cells){
   if(key.label>=0&&(li>=1||ri<=-1))continue;
   int i=key.i,j=key.j;
   L g=G[160*i+j];
   L a=i*D-xmax,b=(i+1)*D-xmin,c=j*D-ymax,d=(j+1)*D-ymin;
   if(chart){swap(a,c);swap(b,d);}
   if(b<=0){swap(a,b);swap(c,d);a=-a;b=-b;c=-c;d=-d;}
   int l=li,r=ri;
   if(c>max(-a,b)||d< -max(-a,b))r=l;
   if(l<r&&a>=0&&b>0){
    if(c>=0||a){L q=c>=0?b:a;l=max((L)li,c>=0?c*n/q:-(q-1-c*n)/q);}
    if(d<=0||a){L q=d<=0?b:a;r=min((L)ri,d<=0?d*n/q:(q-1+d*n)/q);}
   }
   
   if(l>=r)continue;
   if(key.label>=0&&(l>=1||r<=-1))continue;
   Face faces[10];int m=0;
   auto add=[&](L x,L y,I cap){
    Face &f=faces[m++];f.a=x;f.b=y;
    for(int k=0;k<V;k++)f.c[k]=cap-I(x)*z[k].x-I(y)*z[k].y;
   };
   add(1,0,D*(i+1));add(-1,0,-D*i);add(0,1,D*(j+1));add(0,-1,-D*j);
   auto process=[&](int label){
    L A[10],B[10];double C[10];bool pos[10];
    for(int f=0;f<m;f++){
     A[f]=chart?faces[f].b:faces[f].a;
     B[f]=chart?faces[f].a:faces[f].b;
     I p=0;pos[f]=false;
     for(I x:faces[f].c){p+=x;if(x>0)pos[f]=true;}
     if(total_mode && right>=0)p-=faces[f].c[right];
     C[f]=double(p);
    }
    auto select=[&](int t){
     int fi[2]={chart?2:0,chart?3:1};
     // Float proposals only. Feasibility and every contribution are exact.
     double best[2]={1e60,1e60};
     bool skip=false;
     int from=0;
     {
      int first=chart?2:0;
      best[0]=C[first]/(2*n);best[1]=C[first+1]/(2*n);
      first^=2;
      int neg=t<0;
      for(int h=0;h<2;h++){
       int f=first+(h^neg);
       if(abs(2*t+1)==1&&pos[f])continue;
       double w=C[f]/abs(2*t+1);
       if(w<best[h]){best[h]=w;fi[h]=f;}
      }
      from=4;
     }
     for(int f=from;f<m;f++){
      I q=I(n)*A[f]+I(t)*B[f],e=q+B[f];
      if(!q&&!e){
       if(!pos[f]&&*max_element(faces[f].c,faces[f].c+V)<0){skip=true;break;}
       continue;
      }
      if((q<0&&e>0)||(q>0&&e<0)||((!q||!e)&&pos[f]))continue;
      int neg=q+e<0;
      double w=C[f]/fabs(double(q+e));
      if(w<best[neg]){best[neg]=w;fi[neg]=f;}
     }
     return skip?-1:fi[0]*10+fi[1];
    };
    auto run=[&](int w,int start,int stop){
      if(w<0)return;
      int fi[2]={w/10,w%10};
      I a=I(n)*A[fi[0]]+I(start)*B[fi[0]],b=-I(n)*A[fi[1]]-I(start)*B[fi[1]];
      L da=B[fi[0]],db=-B[fi[1]];
      auto node2=[&](int h,I x,I y,Row&u){
       int f=fi[h];
       if(f<4 && !B[f])constnode(faces[f],u);
       else if(!(f<5 ? evalnode<L>(faces[f],x,y,n,u):evalnode<I>(faces[f],x,y,n,u)))
        constnode(faces[(chart?2:0)+h],u);
      };
      if(stop-start>=3){
       Row u,v;
       node2(0,a,a+I(da)*(stop-start),u);
       node2(1,b,b+I(db)*(stop-start),v);
       bool keep=false;
       for(int k=0;k<V;k++)for(int j=0;j<2;j++)keep|=u.value[k][j]+v.value[k][j]>0;
       if(!keep)return;
      }
      // Coalesce bins sharing the same two faces. Any power of two satisfying
      // 4 <= step <= stop-start works. The sign checks were done by select.
      // The approximate relative-variation test only chooses a width.
      if(stop-start>=4){
        auto bound_step=[&](I x,L d){
         if(!d)return 128;
         return int(min(128.,double(min(x,x+I(d)*(stop-start)))/(128.*abs(d))));
        };
        int lim=min({bound_step(a,da),bound_step(b,db),stop-start});
        if(lim>=4){
         int e=31-__builtin_clz(lim),step=1<<e;
         for(;stop-start>=4;){
          if(start+step>stop){e--;step>>=1;continue;}
          Row u[2];node2(0,a,a+da*step,u[0]);node2(1,b,b+db*step,u[1]);
          L v[V][2];bool wide=false;
          for(int k=0;k<V;k++)for(int p=0;p<2;p++){
           L x=u[0].value[k][p]+u[1].value[k][p];wide|=x>2*R;v[k][p]=x;
          }
          if(wide)for(auto &vv:v)vv[0]=vv[1]=R;
          for(int k=0;k<V;k++){
           L l=v[k][0],r=v[k][1];
           if(l<=0&&r<=0)continue;
           L i0=max(L(0),l);
           I first=I(i0)*g;
           // Upper interpolation on each little bin. Apply the positive part
           // only after restricting the signed majorant to the little bin.
           L a0=l*step+step-1;
           for(int t=start;t<start+step;t++){
             a0+=r-l;
             L y=(max(L(0),a0)>>e);
             I second=I(y)*g;
             auto &v1=out[t-li].u[k];
             v1[0][label]+=first;v1[1][label]+=second;
             first=second;
           }
          }
          start+=step;a+=da*step;b+=db*step;
         }
        }
      }
      for(int t=start;t<stop;t++,a+=da,b+=db){
       Row u[2];node2(0,a,a+da,u[0]);node2(1,b,b+db,u[1]);
     auto &v1=out[t-li];
     bool wide=false;
     for(int k=0;k<V;k++)for(int p=0;p<2;p++)if(u[0].value[k][p]+u[1].value[k][p]>R*2)wide=true;
     for(int k=0;k<V;k++)for(int p=0;p<2;p++){
      L len=wide?R:u[0].value[k][p]+u[1].value[k][p];
      if(len>0)v1.u[k][p][label]+=I(len)*g;
     }
      }
    };
    auto rec=[&](auto&& self,int i,int j,int first,int last)->void{
     if(first==last){run(first,i,j);return;}
     if(j-i<=5){
      run(first,i,i+1);
      for(int t=i+1;t<j-1;t++)run(select(t),t,t+1);
      run(last,j-1,j);
      return;
     }
     int m=(i+j)/2;
     self(self,i,m,first,select(m-1));
     self(self,m,j,select(m),last);
    };
    int first=l;
    auto stretch=[&](int end){
     if(first>=end)return;
     int x=select(first);
     rec(rec,first,end,x,first+1==end?x:select(end-1));
     first=end;
    };
    // Separate bins with poles or one inadmissible endpoint.
    int points[32];int cnt=0;
    for(int f=0;f<m;f++)if(B[f]){
     I a=I(n)*A[f]+I(l)*B[f],b=I(n)*A[f]+I(r)*B[f];
     if((a<=0&&b>=0)||(a>=0&&b<=0)){
      int k=int((-I(n)*A[f])/B[f]);
      points[cnt++]=k;
      points[cnt++]=k-1;
      points[cnt++]=k+1;
     }
    }
    sort(points,points+cnt);
    for(int i=0;i<cnt;i++)if(points[i]>l&&points[i]<r)stretch(points[i]);
    stretch(r);

   };
   if (key.label>=0){
    int label=key.label;
    l=max(l,-1);r=min(r,1);if(l<r)process(label);
    continue;
   }
   int q=161*i+j;
   for(int h=0;h<2;h++){
    auto span=[&](const L *f){return pair<L,L>{min({f[q],f[q+162],f[q+(h?1:161)]}),max({f[q],f[q+162],f[q+(h?1:161)]})};};
    auto [ta,tb]=span(T);
    for(int stage=0;stage<=(v<18?0:3);stage++){
     L lo=stage==1?T0:stage==2?T1:stage==3?T2:-10*M;
     L hi=stage==0?T0:stage==1?T1:stage==2?T2:10*M;
     if(total_mode){
      if(stage!=1)continue;
      lo=-10*M;hi=10*M;
     }
     if(ta>=hi||tb<lo)continue;
     bool cut=v<18||stage;
     auto [ca,cb]=span(stage?S:U);
     if(cut&&I(ca)*D>=high)continue;
     m=4;
     L s=2*h-1;add(s,-s,D*s*(i-j));
     auto p=plane(T,i,j,h);
     auto addplane=[&](Plane p,int sign,L bound){
      add(sign*p.a,sign*p.b,I(sign)*D*(I(bound)-p.base+I(p.a)*i+I(p.b)*j));
     };
     if(ta<lo)addplane(p,-1,lo);
     if(tb>hi)addplane(p,1,hi);
     if(cut&&I(cb)*D>low){
      addplane(plane(stage?S:U,i,j,h),1,0);
      for(int k=0;k<V;k++)faces[m-1].c[k]+=clock[k];
     }
     int role=total_mode?0:upper_bound(ED,ED+17,abs(i-j+.5-h))-ED;
     process(total_mode?0:(stage?stage+17:role));
    }
   }
  }
  for(int s:{-1,1})hbulk.sweep(z,chart,s,n,li,ri,out);
 }
};
extern "C" void chord(const L*T,const L*U,const L*S,const L*G,const Point*z,int i,int j,int h,int v,int n,L*output,int threads,int zone){
 Data dat{T,U,S,G,z,v,n};dat.ci=i;dat.cj=j;dat.tri=h;dat.initialise();
 // For zone=1 the four bands partition each chart. Resolution n,2n,4n,8n.
 struct Band{int chart,l,r,f,pos;};
 vector<Band> bands;
 int parts=threads<=2?1:(threads+1)/2;
 int offset=0;
 if(zone){
  assert(n%32==0&&n<=8192);
  int cut[5]={0,1,4,16,32};
  for(int q=0;q<4;q++)for(int chart:{0,1})for(int sign:{1,-1}){
   int f=n*(8>>q),l=cut[q]*f/32,r=cut[q+1]*f/32;
   bands.push_back({chart,sign==1?l:-r,sign==1?r:-l,f,offset});
   offset+=r-l;
  }
 }else{
  for(int k=0;k<2*parts;k++){
   int l=(k%parts)*2*n/parts-n,r=(k%parts+1)*2*n/parts-n;
   bands.push_back({k/parts,l,r,n,offset});offset+=r-l;
  }
 }
 Data::Work queue;dat.prepare(queue);
 #pragma omp parallel for num_threads(threads) schedule(dynamic,1)
 for(int k=0;k<(int)bands.size();k++){
  auto [chart,l,r,f,pos]=bands[k];
  vector<Bin> bins(r-l);
  Data local=dat;local.n=f;
  local.chunk(chart,l,r,bins.data(),queue);
  constexpr I scale=I(160)*R*M/1000000;
  for(int t=l;t<r;t++)for(int a=0;a<V;a++)for(int p=0;p<2;p++)for(int b=0;b<Q;b++){
   I x=up(bins[t-l].u[a][p][b],scale);
   assert(x<(I(1)<<60));
   output[(((pos+t-l)*V+a)*2+p)*Q+b]=(L)x;
  }
 }
}
#ifdef TOTAL
extern "C" void combine_total(const L*b,int n,L coeff,uint64_t*out){
 I H[3][3]={};
 for(int t=0;t<4*n;t++){
  const L *j=b+t*6;
  for(int a=0;a<3;a++)for(int d=a;d<3;d++){
   L p=j[2*d],q=j[2*d+1];
   H[a][d]+=I(j[2*a])*(2*p+q)+I(j[2*a+1])*(p+2*q);
  }
 }
 for(int a=0;a<3;a++)for(int d=a;d<3;d++){
  I z=H[a][d]*coeff;
  *out++=z>>64;*out++=z;
 }
}
#else
// Return integer coefficients of the degree-2 integral on the pivot triangle.
extern "C" void combine(const L*b,int n,const L*A,uint64_t*out){
 I H[3][3]={};
 for(int t=0;t<4*n;t++){
  I m[3][2][21]={};
  const L *j=b+t*126;
  int active[21],s=0;
  for(int l=0;l<21;l++)
   if(j[l]||j[21+l]||j[42+l]||j[63+l]||j[84+l]||j[105+l])active[s++]=l;
  for(int a=0;a<3;a++)for(int c=0;c<2;c++)for(int x=0;x<s;x++){
   int l=active[x];
   for(int y=0;y<s;y++){int r=active[y];m[a][c][l]+=I(A[l*21+r])*j[a*42+c*21+r];}
  }
  for(int a=0;a<3;a++)for(int d=a;d<3;d++)for(int x=0;x<s;x++){
   int l=active[x];L p=j[d*42+l],q=j[d*42+l+21];
   H[a][d]+=m[a][0][l]*(2*p+q)+m[a][1][l]*(p+2*q);
  }
 }
 for(int a=0;a<3;a++)for(int d=a;d<3;d++){
  *out++=H[a][d]>>64;*out++=H[a][d];
 }
}

#endif
