// Adapted from prior/early.cpp. First layer uses increasing |x-y|.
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
int H[4][K][3*K+2], low[4][K], high[4][K];
void require(bool b){if(!b)abort();}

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
// For each chart, use transformed X decreasing, Y increasing with X.
// Original coordinates (X,Y), (X,K-Y), (Y,K-X), (K-Y,K-X).
int rev[4][K][3*K+2],sm[4][K][3*K+2];
Seg possible(int i,int j,int flip,int w,int D,int N,int l,int A,int B,int R){
    int T=D*N,lo=A-j*T,hi=B-l*w-j*T;
    Seg range{0,G*w};
    range.le(lo-T,l+1);
    range.le(-hi,-l);
    auto half=[&](int minval,int limit,int dx,int dy){
        if((minval+2)*D<=limit)return;
        int v=(minval*D-limit)*N+(dx<0?T:0);
        range.le(v,dx*N);
        if(dy>0)range.le(v+lo,dx*N+l+1);
        else range.le(v+T-hi,dx*N-l);
    };
    int b=(flip%2?-1:1);
    half(sm[flip][i][j],76*D,flip<2?1:-1,b);
    half(rev[flip][i][j],R,-1,flip<2?b:-b);
    return range;
}
// Major coordinate decreases. Reflection in the other coordinate handles
// negative slopes. Coordinates are measured in original cell units.
// A pivot in [X,X+1] x [Y,Y+1] divided by D, slope in [l,l+1]/N.
// Over x'=i+s/D with 0<=s<=w, the ray's height plus K, times N*D,
// lies between A+(l+1)*s and B-l*(w-s). This interval has width
// at most (2/D+K/N)*N*D <= N*D, so at most one row boundary is
// crossed at a time except at isolated endpoints.
I chart(int x,int y,int D,int N,int flip) {
    int X=flip<2?x:K*D-y-1,Y=flip<2?y:x;
    if(flip%2)Y=K*D-Y-1;
    int R=x-y+1;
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
            for(int row=j;row<=end;row++)if(a[row]&&(sm[flip][i][row]+2>76||(rev[flip][i][row]+2)*D>R))clipped=true;
            if(clipped){
                // Pointwise, sum of heights minus the minimum of each
                // consecutive pair still dominates their maximum.
                Seg prev{0,0};
                for(int row=j;row<=end;row++)if(a[row]){
                    Seg here=possible(i,row,flip,w,D,N,l,A,B,R);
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

int main(){

    int k;
    require(scanf("%d",&k)==1 && k==K);
    for(auto &r:heightz)for(auto &z:r)require(scanf("%d",&z)==1 && 0<=z && z<=875337);
    for(auto &r:timez)for(auto &z:r)require(scanf("%d",&z)==1 && -3000000<=z && z<=3000000);
    for(int i=0;i<=K;i++)for(int j=0;j<=K;j++)require(timez[i][j]==timez[j][i]);
    vector<Box> pack;
    for(int i=0;i<K;i++)for(int j=0;j<K;j++){
        require(heightz[i][j]==heightz[j][i]);
        if(!heightz[i][j]||i+j>=76)continue;
        require(max({timez[i][j],timez[i][j+1],timez[i+1][j],timez[i+1][j+1]})<915000);
        if(i>=j)pack.push_back({i,j});
        for(int c=0;c<4;c++){
            int a=c<2?i:K-1-j,b=c<2?j:i;
            if(c%2)b=K-1-b;
            H[c][a][b+K]=heightz[i][j];sm[c][a][K+b]=i+j;rev[c][a][K+b]=j-i-1;
        }
    }
    for(int f=0;f<4;f++)for(int i=0;i<K;i++){
        low[f][i]=3*K;high[f][i]=0;
        for(int j=K;j<2*K;j++)if(H[f][i][j]){
            low[f][i]=min(low[f][i],j);
            high[f][i]=max(high[f][i],j+1);
        }
    }
    constexpr int limit=605550;
    for(int D=4;D<=64 && !pack.empty();D*=2){
        const int N=80*D,z=D==4?4:2;
        vector<Box> next;int cnt=0,peak=0;
        const I den=I(N)*(100000*K*D)*(100000*K*D);
#pragma omp parallel for schedule(dynamic)
        for(int a=0;a<(int)pack.size();a++){
            auto [i,j]=pack[a];
            for(int x=z*i;x<z*(i+1);x++)for(int y=z*j;y<z*(j+1);y++)if(x>=y&&x+y<76*D){
                I q=0;for(int c=0;c<4;c++)q+=chart(x,y,D,N,c);
                int up=int((303965*q+den-1)/den);
#pragma omp critical
                {
                    ++cnt;peak=max(peak,up);
                    if(up>limit)next.push_back({x,y});
                    else printf("%d %d %d %d\n",D,x,y,up);
                }
            }
        }
        fprintf(stderr,"D=%d N=%d checked=%d peak=%d next=%zu\n",D,N,cnt,peak,next.size());
        pack.swap(next);
    }
    if(!pack.empty())return 1;
    fprintf(stderr,"PASS\n");
}
