// Check the risk on the initial part of the ordinary160 sweep after
// replacing its order by increasing x+y. Input is the patched basis table.
// Integer strip bounds for the three tiers. Read base/r2040000_500.dat on stdin.
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
using I = __int128_t;
using L = int64_t;
constexpr int K=160;
int heightz[K][K], timez[K+1][K+1];
int cutoff;
int mask[2][K][3*K+2];
int H[2][K][3*K+2], low[2][K], high[2][K];
void require(bool b){if(!b)abort();}

// D times the piecewise affine clock, with the diagonal from SW to NE.
int clock_at(int x,int y,int D) {
    int i=min(K-1,x/D), j=min(K-1,y/D);
    int a=x-i*D,b=y-j*D;
    return timez[i][j]*(D-max(a,b))+timez[i+1][j+1]*min(a,b)
         + timez[i+1][j]*max(a-b,0)+timez[i][j+1]*max(b-a,0);
}
bool meets(int x,int y,int D,int cut){
    return min({clock_at(x,y,D),clock_at(x+1,y,D),
                clock_at(x,y+1,D),clock_at(x+1,y+1,D)}) < cut*D;
}



// All lengths below are in s units. Endpoints are rounded outwards
// onto a 1/G grid. "le" intersects with a+b*s <= 0.
constexpr L G=16384;
struct Seg{
    L lo,hi;
    L len() const {return max(L(0),hi-lo);}
    void le(L a,L b){
        if(b<0){
            if(a>0)lo=max(lo,G*a/(-b));
        }else if(b>0){
            if(a>0)hi=-1;
            else hi=min(hi,(-G*a+b-1)/b);
        }else if(a>0)hi=-1;
    }
};
Seg intersect(Seg a,Seg b){return {max(a.lo,b.lo),min(a.hi,b.hi)};}
Seg hull(Seg a,Seg b){
    if(!a.len())return b;
    if(!b.len())return a;
    return {min(a.lo,b.lo),max(a.hi,b.hi)};
}
// For this row, the ordinate (after reflection, relative to the
// bottom of the row, times T=D*N) must be in [0,T] and between
// lo+(l+1)*s and hi+l*s. Each affine clock plane must be capable of
// attaining a value <=cutoff on this intersection if the clock is
// the max of the two planes. If it is the min, either plane suffices.
// Every necessary test is just a linear inequality in s.
Seg possible(int i,int j,int flip,int w,int D,int N,int l,int A,int B){
    int T=D*N;
    int lo=A-j*T, hi=B-l*w-j*T;
    Seg range{0,G*w};
    range.le(lo-T,l+1);
    range.le(-hi,-l);
    if(!range.len()||!mask[flip][i][j])return range;
    int y=flip?2*K-1-j:j-K;
    L a=timez[i][y], b=timez[i+1][y], c=timez[i][y+1], d=timez[i+1][y+1];
    auto plane=[&](L dx,L dy){
        L p=(a-cutoff)*T, q=dx*N;
        if(flip){p+=dy*T;dy=-dy;}
        Seg J=range;
        if(dy>=0){J.le(p+dy*lo,q+dy*(l+1));J.le(p,q);}
        else {J.le(p+dy*hi,q+dy*l);J.le(p+dy*T,q);}
        return J;
    };
    Seg P=plane(b-a,d-b), R=plane(d-c,c-a);
    return b+c>=a+d?intersect(P,R):hull(P,R);
}
// Major coordinate decreases. Reflection in the other coordinate handles
// negative slopes. Coordinates are measured in original cell units.
// A pivot in [X,X+1] x [Y,Y+1] divided by D, slope in [l,l+1]/N.
// Over x'=i+s/D with 0<=s<=w, the ray's height plus K, times N*D,
// lies between A+(l+1)*s and B-l*(w-s). This interval has width
// at most (2/D+K/N)*N*D <= N*D, so at most one row boundary is
// crossed at a time except at isolated endpoints.
I chart(int X,int Y,int D,int N,int flip) {
    if(flip)Y=K*D-Y-1;
    const int T=N*D;
    require(2*N+K*D<=T);
    I score=0;
    for(int l=0;l<N;l++){
        L base=0,pos=0,neg=0,extra=0;
        for(int i=X/D;i>=0;i--){
            int r=X-i*D, w=min(D,r+1);
            int A=(Y+K*D)*N-(l+1)*(r+1);
            int B=(Y+1+K*D)*N-l*(r-w);
            if(A>=high[flip][i]*T||B<low[flip][i]*T)continue;
            int j=A/T;
            const int *a=H[flip][i];
            int end=B/T;
            bool clipped=false;
            for(int row=j;row<=end;row++)if(mask[flip][i][row])clipped=true;
            if(clipped){
                // Pointwise, sum of heights minus the minimum of each
                // consecutive pair still dominates their maximum.
                Seg prev{0,0};
                for(int row=j;row<=end;row++)if(a[row]){
                    Seg here=possible(i,row,flip,w,D,N,l,A,B);
                    extra+=a[row]*here.len();
                    if(row>j)extra-=min(a[row-1],a[row])*intersect(prev,here).len();
                    prev=here;
                }else prev={0,0};
                continue;
            }
            base+=a[j]*w;
            // Integrate the row envelope. Upward density jumps count
            // from when the upper boundary reaches the next row.
            // Downward jumps count only when the lower one reaches it.
            while((j+1)*T<=B){
                ++j;
                int d=a[j]-a[j-1];
                if(d>0){
                    if(l==0)base+=d*w;
                    else pos+=L(d)*min(l*w,B-j*T);
                }
                if(d<0)neg+=L(d)*clamp(A+(l+1)*w-j*T,0,(l+1)*w);
            }
        }
        // Both divisions round upwards, since neg<=0.
        L u=base+(l?(pos+l-1)/l:0)+neg/(l+1)+(extra+G-1)/G;
        require(0<=u && u<=L(K)*D*875337+1000);
        score+=I(u)*u;
    }
    return score;
}

struct Box{int x,y;};
int limits[]={699000,802750,902000};
int main(){
    const int cut=915000;
    cutoff=cut;
    int k;
    require(scanf("%d",&k)==1 && k==K);
    for(auto &r:heightz)for(auto &z:r)require(scanf("%d",&z)==1 && 0<=z && z<=875337);
    for(auto &r:timez)for(auto &z:r)require(scanf("%d",&z)==1 && -3000000<=z && z<=3000000);
    for(int i=0;i<=K;i++)for(int j=0;j<=K;j++)require(timez[i][j]==timez[j][i]);
    vector<Box> pack;
    for(int i=0;i<K;i++)for(int j=0;j<K;j++){
        require(heightz[i][j]==heightz[j][i]);
        int a=meets(i,j,1,cut)?heightz[i][j]:0;
        H[0][i][j+K]=H[1][i][2*K-1-j]=a;
        int part=(a && max({timez[i][j],timez[i+1][j],timez[i][j+1],timez[i+1][j+1]})>=cut);
        mask[0][i][j+K]=mask[1][i][2*K-1-j]=part;
        if(a&&i>=j)pack.push_back({i,j});
    }
    for(int f=0;f<2;f++)for(int i=0;i<K;i++){
        low[f][i]=3*K;high[f][i]=0;
        for(int j=K;j<2*K;j++)if(H[f][i][j]){
            low[f][i]=min(low[f][i],j);
            high[f][i]=max(high[f][i],j+1);
        }
    }
    printf("cut %d bounds %d %d %d initial %zu\n",cut,limits[0],limits[1],limits[2],pack.size());
    for(int D=4;D<=64 && !pack.empty();D*=2){
        const int N=80*D,z=D==4?4:2;
        vector<Box> next;
        int visited=0,peak[3]={};
        const I den=I(N)*(100000*K*D)*(100000*K*D);
#pragma omp parallel for schedule(dynamic)
        for(int a=0;a<(int)pack.size();a++){
            auto [i,j]=pack[a];
            for(int x=z*i;x<z*(i+1);x++)for(int y=z*j;y<z*(j+1);y++)if(x>=y){
                if(!meets(x,y,D,cut))continue;
                I q=chart(x,y,D,N,0)+chart(x,y,D,N,1)+chart(y,x,D,N,0)+chart(y,x,D,N,1);
                // 3 gamma^2 / pi^2 < 0.303965 using pi>3.14159 and gamma<1.000001.
                int up=int((303965*q+den-1)/den);
#pragma omp critical
                {
                    ++visited;
                    int m=(x+y>=76*D)+(x+y>=80*D);
                    peak[m]=max(peak[m],up);
                    int limit=limits[m];
                    if(up>limit)next.push_back({x,y});
                }
            }
        }
        printf("D=%d N=%d visits=%d max=%d %d %d unresolved=%zu\n",D,N,visited,peak[0],peak[1],peak[2],next.size());
        fflush(stdout);
        pack.swap(next);
    }
    if(!pack.empty()){puts("INCONCLUSIVE");return 1;}
    puts("PASS");
}
