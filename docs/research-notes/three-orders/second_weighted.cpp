// Integer angular upper bounds on layer E2.  Input v.dat followed by dnew.dat.
// Row-jump integration adapted from the earlier early.cpp and diagonal.cpp.
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <cstdint>
using namespace std;
using L=int64_t;
using W=__int128_t;
constexpr int K=160, G=256;
constexpr int slope[4]={20,6,3,1};
int H[K][K],T[K+1][K+1],Hf[4][K][3*K+2],rowlo[4][K],rowhi[4][K];
void require(bool q){if(!q)abort();}
struct Seg {
 int lo,hi;
 bool le(L p,int q) {  // p + q*r <= 0 on r>=0
    if(q<0){
       if(p>0){if(p>=-L(q)*hi)return false;lo=max(lo,int(p/(-q)));}
    }else if(q>0){
       if(p>=0)return false;
       if(-p<L(q)*hi)hi=int((-p+q-1)/q);
    }else if(p>0)return false;
    return lo<hi;
 }
};
int F(int s,int D){
 int ret=0;
 for(int a=0;a<4;a++)ret+=slope[a]*clamp(s-(76+a)*D,0,D);
 return ret;
}
struct Box{int x,y;};
struct Pivot{
 int S0,S1,D,N;
 int X[2],Y[2],P[4],Q[4];
 Pivot(int x,int y,int d,int n):D(d),N(n){
    X[0]=x;X[1]=y;Y[0]=y;Y[1]=x;
    S0=max(76*d,x+y);S1=min(80*d,x+y+2);
    require(S0<=S1&&x>=y);
    for(int j=0;j<4;j++){
       const int s=clamp((76+j)*d,S0,S1);
       P[j]=F(s,d)-F((76+j)*d,d)-slope[j]*(s-(76+j)*d);
       Q[j]=4*(x-y+1)+P[j];
       require(P[j]<=0);
    }
 }
 // Axis = 0 for x as major.  bit 1 of flip reflects the major coordinate,
 // bit 0 reflects the minor one.  In transformed coordinates both decrease.
 L ray(int axis,int flip,int l,int kind) const { // 0: both, 1: first, 2: second
    int U=flip&2?K*D-1-X[axis]:X[axis];
    int V=flip&1?K*D-1-Y[axis]:Y[axis];
    int a=(flip&2)?1:-1, b=(flip&1)?1:-1;
    int s=a*N+b*l,slo=s+min(b,0),shi=s+max(b,0);
    int diff=(axis?-2:2)*(a*N-b*l), difstep=(axis?2:-2)*b;
    int end=(U+1)*G;
    L scale=L(N)*G;
    Seg range[5];int cnt=0;
    auto add=[&](Seg r){
       // r is rho * D * G. Project to U' * D * G and intersect with the board.
       int z=cnt++;
       while(z&&range[z-1].lo>U*G-r.hi){range[z]=range[z-1];--z;}
       range[z]={max(0,U*G-r.hi),end-r.lo};
    };
    if(a<0&&kind!=2){
       Seg r{0,end};
       if(r.le(scale*(S0-76*D),slo))add(r);
    }
    if(kind!=1)for(int j=0;j<4;j++){
       int s0=(76+j)*D,s1=s0+D;
       if((a<0&&S1<=s0)||(a>0&&S0>=s1))continue;
       Seg r{0,end};
       if(!r.le(scale*(S0-s1),slo)||!r.le(scale*(s0-S1),-shi))continue;
       int v=slope[j];
       if(!r.le(-scale*P[j], v*s+diff+min(0,v*b+difstep)))continue;
       if(!r.le(-scale*Q[j], v*s-diff+min(0,v*b-difstep)))continue;
       add(r);
    }
    if(!cnt)return 0;
    int m=0;
    for(int j=1;j<cnt;j++)
       if(range[j].lo<=range[m].hi)range[m].hi=max(range[m].hi,range[j].hi);
       else range[++m]=range[j];
    const int T0=D*N, W0=D*G;
    L base=0,pos=0,neg=0;
    for(int j=0;j<=m;j++){
       int hi=range[j].hi,lo=range[j].lo;
       for(int i=lo/W0;i<=(hi-1)/W0;i++){
          int A=(V+K*D)*N-(l+1)*(U+1-i*D);
          int B=(V+1+K*D)*N-l*(U-i*D);
          if(A>=rowhi[flip][i]*T0||B+l*D<rowlo[flip][i]*T0)continue;
          const int *p=Hf[flip][i];
          int x=max(0,lo-i*W0),y=min(W0,hi-i*W0);
          int z=A/T0;
          base+=L(p[z])*(y-x);
          while((z+1)*T0<=B+l*D){
             z++;
             int d=p[z]-p[z-1];
             if(d>0){
                if(l==0)base+=L(d)*(y-x);
                else pos+=d*clamp(L(B-z*T0)*G+L(l)*y,L(0),L(l)*(y-x));
             }
             if(d<0)neg+=d*clamp(L(A-z*T0)*G+L(l+1)*y,L(0),L(l+1)*(y-x));
          }
       }
    }
    L u=base+(l?(pos+l-1)/l:0)+neg/(l+1);
    require(u>=0&&u<=L(K)*W0*875337+1000);
    return u;
 }
 int upper() const {
    require(2*N+K*D<=N*D);
    W score=0;
    constexpr L m=113,d=64,c=400; // delta_1=m/c, delta_2=d/c
    for(int axis=0;axis<2;axis++)for(int f=0;f<2;f++)for(int l=0;l<N;l++){
       L u=ray(axis,f,l,0)+ray(axis,3-f,l,0);
       if(!u)continue;
       L first=ray(axis,f,l,1); // other half has nondecreasing X+Y
       L second=ray(axis,f,l,2)+ray(axis,3-f,l,2);
       L loss=max({L(0),d*u-m*first,(m-d)*u-m*second});
       score+=W(2*m*(c-d)+d*d)*u*u-W(loss)*loss;
    }
    score=(score+2*m*c-1)/(2*m*c);
    W unit=W(K)*100000*D*G,den=unit*unit*N;
    return int((303965*score+den-1)/den);
 }
};
int main(int argc,char**argv){
 int limit=argc>1?atoi(argv[1]):679100;
 int k;require(scanf("%d",&k)==1&&k==K);
 for(auto &r:H)for(int &h:r)require(scanf("%d",&h)==1&&0<=h&&h<=875337);
 for(auto &r:T)for(int &t:r)require(scanf("%d",&t)==1&&-3000000<=t&&t<=3000000);
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
    int dn;require(scanf("%d",&dn)==1&&-7000<=dn&&dn<=7000);
    if(i+j<80){
       require(dn<=0&&(H[i][j]?H[i][j]+dn>0:dn==0));
       H[i][j]+=dn*1000/1001; // toward zero
    }
 }
 vector<Box> pack;
 for(int x=0;x<K;x++)for(int y=0;y<K;y++){
    require(H[x][y]==H[y][x]);
    if(!H[x][y]||x+y>=80)continue;
    require(max({T[x][y],T[x+1][y],T[x][y+1],T[x+1][y+1]})<915000);
    if(x>=y&&x+y>=75)pack.push_back({x,y});
    for(int f=0;f<4;f++){
       int i=(f&2)?K-1-x:x,j=(f&1)?K-1-y:y;
       Hf[f][i][K+j]=H[x][y];
    }
 }
 for(int f=0;f<4;f++)for(int i=0;i<K;i++){
    rowlo[f][i]=3*K;rowhi[f][i]=0;
    for(int j=K;j<2*K;j++)if(Hf[f][i][j]){
       rowlo[f][i]=min(rowlo[f][i],j);
       rowhi[f][i]=max(rowhi[f][i],j+1);
    }
 }
 for(int D=4;D<=128&&!pack.empty();D*=2){
    int N=80*D,R=D==4?4:2;
    int cnt=0,peak=0,xmax=0,ymax=0;
    vector<Box> next;
#pragma omp parallel for schedule(dynamic,2) num_threads(2)
    for(int j=0;j<(int)pack.size();j++){
       auto [x0,y0]=pack[j];
       for(int x=x0*R;x<x0*R+R;x++)for(int y=y0*R;y<y0*R+R;y++)
       if(x>=y&&x+y+2>76*D&&x+y<80*D){
          int up=Pivot(x,y,D,N).upper();
#pragma omp critical
          {
             ++cnt;if(up>peak){peak=up;xmax=x;ymax=y;}
             if(up>limit)next.push_back({x,y});
             else printf("%d %d %d %d\n",D,x,y,up);
          }
       }
    }
    fprintf(stderr,"D=%d N=%d visits=%d peak=%d at %d %d unresolved=%zu\n",D,N,cnt,peak,xmax,ymax,next.size());
    pack.swap(next);
 }
 if(!pack.empty()){fprintf(stderr,"INCONCLUSIVE\n");return 1;}
 fprintf(stderr,"PASS %d\n",limit);
}
