// Based on layered-15716/late.cpp. New early parameters, improved strip and mixed-term enclosures.
// Uniform lower bound for the earlier-earlier chord integral.
// ./late delta.dat <base/r2040000_500.dat. Integer comparisons only. Use -ftrapv.
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
using ll=long long;
using wide=__int128_t;
constexpr int K=160,U=4,V=64,CUT=915000;
int T[K+1][K+1],H[K][K];
struct Dot{int x,y,h,side=1,tier=0;};
struct Rec{int l,r;ll w;int tier;};
struct Box{int x,y,len;};
void require(bool ok){if(!ok)abort();}
int raw(int x,int y,int U){
    int i=min(x/U,K-1),j=min(y/U,K-1);
    int a=x-i*U,b=y-j*U;
    return T[i][j]*(U-max(a,b))+T[i+1][j+1]*min(a,b)
        +T[i+1][j]*max(a-b,0)+T[i][j+1]*max(b-a,0);
}
// Direction parameter modulo 4. The first chart is 1+y/x, the second 3-x/y.
int slope(int x,int y,int B){
    require(x||y);
    if(abs(x)>=abs(y)){
        if(x<0){x=-x;y=-y;}
        return B*(x+y)/x;
    }
    if(y<0){x=-x;y=-y;}
    return B*(3*y-x)/y;
}
constexpr int P=K*U*V;
constexpr int S=1000475;

// Signed perturbation in units of 10^-5.

int tab[K][K];
int added(int i,int j){return tab[i][j];}
int effective(int i,int j){
    int d=added(i,j);
    return H[i][j]+(d>=0?int(ll(d)*1000000/S):d);
}
int root_up(ll v){ // ceiling of sqrt
    int a=0,b=2000000;
    require(v>=0 && ll(b)*b>=v);
    while(a<b){int m=(a+b)/2;if(ll(m)*m>=v)b=m;else a=m+1;}
    return a;
}
// Enclose the pivot clock on each box after clipping along diagonals.
void cover(Box p,int &low,int &high){
    low=3000001;high=-3000001;int w=U*V;
    for(int i=p.x/w;i<=(p.x+p.len-1)/w;i++)
        for(int j=p.y/w;j<=(p.y+p.len-1)/w;j++){
            int a=max(0,p.x-i*w),b=min(w,p.x+p.len-i*w);
            int c=max(0,p.y-j*w),d=min(w,p.y+p.len-j*w);
            auto point=[&](int u,int v){
                int z=raw(i*w+u,j*w+v,w);
                high=max(high,(z+w-1)/w);low=min(low,(z-w+1)/w);
            };
            for(int u:{a,b})for(int v:{c,d})point(u,v);
            if(max(a,c)<=min(b,d)){
                 point(max(a,c),max(a,c));point(min(b,d),min(b,d));
            }
        }

}
// Envelope of the original predecessor density, in 10^-5 units.
// Reflect the y axis for negative slopes. Columns outside the square
// are zero. Row numbers are shifted by K.
constexpr int W=U*V;
struct Cell{int lo,hi,dh;};
static thread_local Cell ht[2][K][3*K+2];
static int ming[K][K],maxg[K][K];
void setup(){
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
   ming[i][j]=min({T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]});
   maxg[i][j]=max({T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]});
 }
}
// Signed positive terms are retained when possible; negatives only if
// the whole cell must be a predecessor. The zero clock set has area 0.
void build(int low,int high){
 for(int i=0;i<K;i++)for(int j=0;j<K;j++){
   int h=H[i][j],d=tab[i][j];
   ht[0][i][K+j]=ht[1][i][2*K-j-1]={maxg[i][j]<=low?h:0,(h&&ming[i][j]<=high)?h+1:0, ((d>=0&&ming[i][j]<=high)||(d<0&&maxg[i][j]<=low))?d:0};
 }
}
inline Cell strip(Box p,int flip,int l,int N){
    // Signed dh is an upper bound. For positive jumps use the upper ray
    // and for negative jumps the lower ray, retaining the signed base.
    if(flip)p.y=P-p.y-p.len;
    int den=N*W, lw=l*W, norm=max(1,l)*W;
    ll lower=0,upper=0,pert=0;
    int A=(p.y+P)*N-l*(p.x+p.len);
    int B=A+p.len*(N+l);
    for(int i=0;i<K;i++,A+=lw,B+=lw){
        int a=A+min(0,i*W-p.x-p.len);
        int b=B+max(0,(i+1)*W-p.x);
        if(b+lw<=K*den||a>=2*K*den)continue;
        const Cell *z=ht[flip][i];
        require(a>=0 && b+lw<=3*K*den);
        int j=a>>__builtin_ctz(den);
        if(l==0){
            int lo=z[j].lo,hi=z[j].hi,d=z[j].dh;
            for(j++;j*den<=b;j++){lo=min(lo,z[j].lo);hi=max(hi,z[j].hi);d=max(d,z[j].dh);}
            lower+=ll(lo)*norm;
            upper+=ll(hi)*norm;pert+=ll(d)*norm;
            continue;
        }
        // For any actual ray, the column crosses at most one horizontal grid edge.
        if((j+1)*den>b+lw){
            lower+=ll(z[j].lo)*lw;upper+=ll(z[j].hi)*lw;pert+=ll(z[j].dh)*lw;
            continue;
        }
        ll al=1LL<<60,au=-al,ad=-al;
        for(j++;j*den<=b+lw;j++){
            int first=clamp(b+lw-j*den,0,lw),last=clamp(a+lw-j*den,0,lw);
            int lo=z[j].lo-z[j-1].lo,hi=z[j].hi-z[j-1].hi,dd=z[j].dh-z[j-1].dh;
            al=min(al,ll(z[j-1].lo)*lw+ll(lo)*(lo>0?last:first));
            au=max(au,ll(z[j-1].hi)*lw+ll(hi)*(hi>0?first:last));
            ad=max(ad,ll(z[j-1].dh)*lw+ll(dd)*(dd>0?first:last));
        }
        lower+=al;upper+=au;pert+=ad;
    }
    lower=max(0LL,lower);require(upper>=lower);
    ll d=ll(K)*norm;
    // For pert<0, C++ integer division toward zero rounds up.
    return {int(10*lower/d),int((10*upper+d-1)/d),int((100*pert+(pert>0?d-1:0))/d)};
}
// Upper bound on ||sF+D||^2 in 10^-12 units.

ll refined(Box p,int N,ll target){
    int low,high;
    cover(p,low,high);build(low,high);
    require(N>0&&N<=2048&&(N&(N-1))==0);
    Cell chords[4*2048];
    int m=0;wide sum=0;
    for(int axis=0;axis<2;axis++){
        for(int flip=0;flip<2;flip++)for(int l=0;l<N;l++){
            Cell f=strip(p,flip,l,N);
            sum+=wide(f.dh)*f.dh;
            chords[m++]=f;
        }
        swap(p.x,p.y);
    }
    ll den=ll(N)*100000000;
    ll sq=(wide(303964)*sum+den-1)/den;
    ll r=root_up(sq),best=ll(S+r)*(S+r);
    if(!r||best<=target)return best;
    // Support bound on the mixed term, with a Lagrange multiplier h/10^6.
    auto bound=[&](ll h){
        wide grad=0,total=0;
        for(int i=0;i<m;i++) {
            ll l=chords[i].lo,u=chords[i].hi;
            ll a=100000LL*chords[i].dh;
            ll z=clamp(a,h*l,h*u);
            grad+=wide(z)*z;
            if(a>=h*u) total+=wide(2*a-h*u)*u;
            else if(a<=h*l)total+=wide(2*a-h*l)*l;
            else total+=(wide(a)*a+h-1)/h;
        }
        const wide den2=wide(1000000000000000000LL)*N;
        wide num=wide(S)*(total>=0?303964:303963)*total;
        ll cand=ll(S)*S+sq+S*h+ll((num+(num>0?den2-1:0))/den2);
        best=min(best,cand);
        return h*h*den2>=303964*grad;
    };
    bound(0);
    if(best<=target||bound(1))return best;
    ll left=1,right=r;
    for(int it=0;it<8 && right-left>1;it++){
        ll mid=(left+right)/2;
        if(bound(mid))right=mid;
        else left=mid;
    }
    bound(right);
    return best;
}
constexpr int cap_t=1250000;
bool useful(Box p){
    int w=U*V;
    for(int i=p.x/w;i<=(p.x+p.len-1)/w;i++)
        for(int j=p.y/w;j<=(p.y+p.len-1)/w;j++){
            if(H[i][j] && max({T[i][j],T[i+1][j],T[i][j+1],T[i+1][j+1]})>=cap_t)return true;
        }
    return false;
}

constexpr int m=52; // weak z <=48
int value[m];
int adaptive(const vector<Dot>& pts,Box p,int B){
    int R=4*B;
    vector<ll> s(R*m);
    vector<Rec> a;a.reserve(pts.size());
    for(auto z:pts){
        int x=z.x*V-p.x-p.len,X=(z.x+z.side)*V-p.x;
        int y=z.y*V-p.y-p.len,Y=(z.y+z.side)*V-p.y;
        if(x<=0&&X>=0&&y<=0&&Y>=0)continue;
        int L=2*R,Ri=-R,c=slope(x+X,y+Y,B);
        for(int u:{x,X})for(int v:{y,Y}){
            int l=slope(u,v,B);
            if(x>0||X<0){if(l>=3*B)l-=R;}
            else if(l<B)l+=R;
            L=min(L,l);Ri=max(Ri,l);
        }
        if(Ri-L>=R/2)continue;
        ll w=ll(z.h)*V*1000/max({abs(x),abs(X),abs(y),abs(Y)});
        a.push_back({L+R,Ri+R,w,z.tier});
        s[(c%R)*m+z.tier]+=w;
    }
    vector<ll> b(R*m);
    ll Q=0,A=0;
    ll top=0;
    for(int i=0;i<R;i++){
       ll row=0;
       for(int j=1;j<m;j++)row+=2*s[i*m+j]+s[(i+R-1)%R*m+j]+s[(i+1)%R*m+j];
       top=max(top,row);
    }
    if(!top)return 0;
    for(int i=0;i<R;i++){
       ll h[m]={},total=0,pre=0;
       for(int j=1;j<m;j++){
           h[j]=2000LL*(2*s[i*m+j]+s[(i+R-1)%R*m+j]+s[(i+1)%R*m+j])/top;
           total+=h[j];
       }
       for(int j=1;j<m;j++){
           ll v=2*(pre+value[j]*total)+value[j]*h[j];
           b[i*m+j]=v;Q+=v*h[j];
           pre+=value[j]*h[j];total-=h[j];
       }
    }
    for(auto z:a){
        ll mn=b[(z.l%R)*m+z.tier];
        for(int i=z.l+1;i<=z.r;i++)mn=min(mn,b[(i%R)*m+z.tier]);
        A+=mn*z.w;
    }
    if(!Q)return 0;
    const wide D=wide(100000000)*K*U;
    wide rhs=(D*D/(25000*B))*987*Q;
    require(D*D%(25000*B)==0);
    return (int)min(wide(100000),wide(A)*A/rhs);
}
bool check(const vector<Dot>& pts,Box p,int B,int depth){
    ll credit=adaptive(pts,p,B);
    ll target=999995000000LL+1000000*credit;
    ll up=refined(p,depth>=11?1024:(depth>=9?512:(depth>=8?256:4*B)),target);
    if(up<=target)return true;
    if(depth>=11){
        credit=max(credit,ll(adaptive(pts,p,32)));
        target=999995000000LL+1000000*credit;
        if(up<=target)return true;
    }
    if(depth>=12) return refined(p,2048,target)<=target;
    return false;
}
int main(int argc,char**argv){
    FILE *fp=fopen(argc>1?argv[1]:"delta.dat","r");require(fp!=nullptr);
    for(auto&r:tab)for(int&z:r)require(fscanf(fp,"%d",&z)==1);
    fclose(fp);

    ll extra=0;
    for(int i=0;i<K;i++)for(int j=0;j<K;j++)extra+=added(i,j);
    printf("total=%lld\n",extra);
    int k;require(scanf("%d",&k)==1&&k==K);
    for(auto &r:H)for(int &v:r)require(scanf("%d",&v)==1&&v>=0&&v<=875337);
    for(auto &r:T)for(int &v:r)require(scanf("%d",&v)==1&&abs(v)<=3000000);
    for(int i=0;i<=K;i++)for(int j=0;j<=K;j++){
        require(T[i][j]==T[j][i]);
        if(i<K&&j<K)require(H[i][j]==H[j][i]);
    }
    for(int i=0;i<K;i++)for(int j=0;j<K;j++)require(added(i,j)==added(j,i));
    setup();
    for(int i=0;i<K;i++)for(int j=0;j<K;j++){
       int d=added(i,j);
       require(d>=-8000 && d<=8000 && H[i][j]+d>=0);
       if(d)require(H[i][j]>0);
       if(ming[i][j]<CUT)require(d<=0);
    }
    vector<Dot> pts;
    for(int j=1;j<=48;j++)value[j]=j;
    value[49]=160;value[50]=304;value[51]=565;
    constexpr int D=8;
    for(int i=0;i<K*U;i++)for(int j=0;j<K*U;j++){
        int count[3]={};
        int x=i/U,y=j/U;
        if(!H[x][y])continue;
        if(min({T[x][y],T[x+1][y],T[x][y+1],T[x+1][y+1]})>=CUT)continue;
        for(int a=D*i;a<D*i+D;a++)for(int b=D*j;b<D*j+D;b++){
            int v0=raw(a,b,D*U),v1=raw(a+1,b,D*U),v2=raw(a,b+1,D*U),v3=raw(a+1,b+1,D*U);
            if(max({v0,v1,v2,v3})<=D*U*CUT){
                int c1=(a+b>=76*D*U)+(a+b>=80*D*U);
                int c2=(a+b+2>76*D*U)+(a+b+2>80*D*U);
                count[c1]++;count[c2]++;
            }
        }
        for(int k=0;k<3;k++)if(count[k]){
           int hh=ll(effective(x,y))*count[k]/(2*D*D);
           if(hh)pts.push_back({i,j,hh,1,51-k});
        }
    }

    printf("prior %zu\n",pts.size());
    FILE* zz=fopen("tiers.dat","w");require(zz);int band=0;
    ll charge=0;
    int cut0=CUT;
    for(int cut1:{935000,955000,975000,995000,1015000,1035000,1055000,1075000,1095000,1115000,1135000,1155000,1175000,1195000,1215000,1235000,cap_t}){
        require(cut1>cut0);
        int bad=0; ll min_delta=1000000;
        static int lev[K][K];
#pragma omp parallel for schedule(dynamic) reduction(+:bad) reduction(min:min_delta)
        for(int i=0;i<K;i++)for(int j=0;j<=i;j++){
            int a=min({T[i][j],T[i+1][j],T[i+1][j+1],T[i][j+1]});
            int b=max({T[i][j],T[i+1][j],T[i+1][j+1],T[i][j+1]});
            lev[i][j]=lev[j][i]=0;
            if(!H[i][j]||b<cut0||a>=cut1)continue;
            ll margin=1000000;
            for(int u=0;u<2;u++)for(int v=0;v<2;v++){
               Box p{i*W+u*(W/2),j*W+v*(W/2),W/2};
               int lo,hi;cover(p,lo,hi);
               if(hi<cut0||lo>=cut1) continue;
               int score=adaptive(pts,p,32);
               ll up=refined(p,256,0);
               margin=min(margin,score-(up-999995000000LL+999999)/1000000);
            }
            if(margin==1000000)continue;
            min_delta=min(min_delta,margin);
            if(margin<0){bad++;continue;}
            lev[i][j]=lev[j][i]=min(48LL,margin/1000);
        }
        printf("cut=%d bad=%d margin=%lld\n",cut1,bad,min_delta);fflush(stdout);
        if(bad)return 1;
        for(int i=0;i<K;i++)for(int j=0;j<K;j++)if(lev[i][j]){
            int z=lev[i][j];fprintf(zz,"%d %d\n",(band*K+i)*K+j,z);charge+=ll(z)*(1001LL*H[i][j]+1000*added(i,j));
            constexpr int G=U*D;int count=0;
            for(int a=G*i;a<G*i+G;a++)for(int b=G*j;b<G*j+G;b++){
                int v0=raw(a,b,G),v1=raw(a+1,b,G),v2=raw(a,b+1,G),v3=raw(a+1,b+1,G);
                if(min({v0,v1,v2,v3})>=G*cut0 && max({v0,v1,v2,v3})<=G*cut1)count++;
            }
            int h=ll(effective(i,j))*count/(D*D);
            if(h)pts.push_back({i*U,j*U,h,U,z});
        }
        cut0=cut1;band++;
    }
    require(fclose(zz)==0);
    printf("charge=%lld dots=%zu\n",charge,pts.size());fflush(stdout);


    vector<Box> boxes={{0,0,K*U*V}};
    for(int d=0;d<=13;d++){
        int b=d<7 ? 4<<min(d/2,4) : (d<10?32:64);
        vector<Box>next;
#pragma omp parallel for schedule(dynamic)
        for(int l=0;l<(int)boxes.size();l++){
            auto p=boxes[l];
            if(useful(p)&&!check(pts,p,b,d)){
                if(d==13){printf("fail %d %d\n",p.x,p.y);fflush(stdout);abort();}
                require(p.len%2==0);
#pragma omp critical
                {
                    for(int i=0;i<2;i++)for(int j=0;j<2;j++)
                        if(p.x+i*p.len/2>=p.y+j*p.len/2)
                            next.push_back({p.x+i*p.len/2,p.y+j*p.len/2,p.len/2});
                }
            }
        }
        printf("depth=%d B=%d boxes=%zu next=%zu\n",d,b,boxes.size(),next.size());fflush(stdout);
        if(next.empty()){puts("PASS");return 0;}
        if(next.size()>1000000)return 1;
        boxes.swap(next);
    }
    puts("INCONCLUSIVE");return 1;
}
