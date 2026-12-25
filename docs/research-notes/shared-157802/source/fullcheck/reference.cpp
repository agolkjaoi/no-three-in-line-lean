#include "core.cpp"
// density g is given in cells; T and S are vertex fields

constexpr int Q=21;
constexpr int group[Q]={0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,6,7,8,9};
// The first four broad epochs are split three times at integer distances before their right edge.
inline int role(double t,double d,const double*cuts) {
 if(t>=.978) return 18+(t>=1.052)+(t>=1.12);
 int r=0;while(r<4&&d>=cuts[r])++r;
 if(r==4)return d<cuts[4]?16:17;
 return 4*r+(d>=cuts[r]-4)+(d>=cuts[r]-2)+(d>=cuts[r]-1);
}
extern "C" void score_var(const double*T,const double*S,const double*G,const double*D,const double*cuts,int n,const XY*pts,int N,double*out,const double*ratio){
 const double*U=cuts+5;struct Cell{double mass,a,b,e,f;int label;};
 vector<Cell> H(C);
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
  int k=i*M+j;double a=1e5,b=-1e5,u=1e5,v=-1e5,e=1e5,f=-1e5;
  for(int z:{k,k+1,k+M,k+M+1}){
   a=min(a,T[z]);b=max(b,T[z]);u=min(u,S[z]);v=max(v,S[z]);e=min(e,U[z]);f=max(f,U[z]);
  }
  int r=role(a,max(0.,abs(i-j)-.999999),cuts);
  if(r!=role(b,abs(i-j)+.999999,cuts))r=-1;
  H[i*K+j]={G[i*K+j]/K,u,v,e,f,r};
 }
#pragma omp parallel for schedule(dynamic,4)
 for(int z=0;z<n;z++){
  double x=pts[z].x,y=pts[z].y,d=x-y,ad=abs(d);
  int i0=int(x),j0=int(y);
  double t0=interp(x,y,T,i0,j0),tm=interp(x,y,S,i0,j0),um=interp(x,y,U,i0,j0);
  int v=role(t0,ad,cuts);
  {
   double t=abs(ratio[z]);int dir=(int)D[z]*2+(ratio[z]<0);
   double dx=dir<2?1:t,dy=dir<2?t:1;if(dir&1)dy=-dy;double dd=dx-dy;
   double h[Q]={};
   double rx=1/dx,ry=1/dy,rd=1/dd;
   double a=max(-x*rx,(dy>0?-y:K-y)*ry);
   int i=clamp(int(x+dx*(a+1e-11)),0,K-1),j=clamp(int(y+dy*(a+1e-11)),0,K-1);
   int iy=dy>0?1:-1;
   double px=rx*(i+1-x),py=ry*(j+(iy>0)-y);
   while(i<K&&j>=0&&j<K){
    double b=min(px,py);
    auto c=H[i*K+j];
    if(c.mass&&b>a+1e-12){
     bool skip=v>=18?c.a>=tm:(c.label>=18||c.e>=um);
     if(!skip){
      bool full=v>=18?c.b<=tm:(c.f<=um);
      if(c.label>=0&&full)h[c.label]+=c.mass*(b-a);
      else{
       auto part=[&](double l,double r){
        double br[12]={l,r};int n=2;
        auto hit=[&](double a,double b,double u){if((a<u)!=(b<u))br[n++]=l+(r-l)*(u-a)/(b-a);};
        if(c.label<0){
         double t1=interp(x+l*dx,y+l*dy,T,i,j),t2=interp(x+r*dx,y+r*dy,T,i,j);
         hit(t1,t2,.978);hit(t1,t2,1.052);hit(t1,t2,1.12);
        }
        if(v>=18)hit(interp(x+l*dx,y+l*dy,S,i,j),interp(x+r*dx,y+r*dy,S,i,j),tm);
        else hit(interp(x+l*dx,y+l*dy,U,i,j),interp(x+r*dx,y+r*dy,U,i,j),um);
        sort(br,br+n);
        for(int q=1;q<n;q++){
         double u=(br[q-1]+br[q])/2,xx=x+u*dx,yy=y+u*dy;
         double absd=abs(xx-yy);
         int m=c.label>=0?c.label:role(interp(xx,yy,T,i,j),absd,cuts);
         if(v>=18?interp(xx,yy,S,i,j)<tm:(m<18&&interp(xx,yy,U,i,j)<um))h[m]+=c.mass*(br[q]-br[q-1]);
        }
       };
       double split=(i-j-d)*rd;
       if(split>a+1e-11&&split<b-1e-11){part(a,split);part(split,b);}else part(a,b);
      }
     }
    }
    a=b;if(px<=b){++i;px+=rx;}if(py<=b){j+=iy;py+=abs(ry);}
   }
   out[z*22]=v;
   for(int l=0;l<21;l++)out[z*22+l+1]=h[l];
  }
 }
}
