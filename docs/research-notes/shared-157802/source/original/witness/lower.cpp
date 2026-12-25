// Exact angular lower sum. Use -O3 -std=c++20 -fopenmp -fsanitize=signed-integer-overflow -fno-sanitize-recover=all
#include <algorithm>
#include <array>
#include <cassert>
#include <iostream>
#include <vector>
using namespace std;
using I=long long;
using W=__int128_t;
constexpr I U=10000000000LL;
struct Plane { I a,b; W h; };
W read_h(){
 string x; cin>>x;assert(cin && !x.empty() && x.size()<=26);
 W a=0; for(size_t j=x[0]=='-';j<x.size();j++){assert(x[j]>='0'&&x[j]<='9');a=a*10+x[j]-'0';}
 return x[0]=='-'?-a:a;
}
struct Piece { int x,y; I g; int label,k; Plane e[8]; };
void output(W w){ if(w>=10)output(w/10);cout<<char('0'+w%10); }
W down(W a,W b){assert(b>0);return a/b-(a%b<0);}
int main(int argc,char**argv){
    I X,Y,D,c[21][21]; int count;
    cin>>X>>Y>>D>>count;
    assert(cin&&D==100000000&&count>0);
    for(auto &r:c)for(auto &z:r){cin>>z;assert(z>0&&z<=6000000000000LL);}
    vector<Piece> list(count);
    for(auto &p:list){
        cin>>p.x>>p.y>>p.g>>p.label>>p.k;
        assert(cin&&p.label>=0&&p.label<=20&&p.k>=3&&p.k<=8&&p.g>0);
        for(int i=0;i<p.k;i++){auto &v=p.e[i];cin>>v.a>>v.b; v.h=read_h();assert(abs(v.a)<=80000000000LL && abs(v.b)<=80000000000LL);assert(cin);}
    }
    for(int ar=1;ar<argc;ar++){
        int n=stoi(argv[ar]);assert(n>0&&n<=(1<<24));
        constexpr int B=2048;
        int chunks=(n+B-1)/B;
        vector<W> partial(4*chunks);
        #pragma omp parallel for schedule(dynamic,1)
        for(int block=0;block<4*chunks;block++){
            int dir=block/chunks,lo=block%chunks*B,hi=min(lo+B,n);
            vector<array<W,21>> chord(hi-lo);
            for(auto &p:list){
                // Only a speed filter. Skipping any subset gives a valid lower sum.
                I a=I(p.x)*D-X,b=I(p.y)*D-Y;
                if(dir&1)b=-b-D;
                if(dir>=2)swap(a,b);
                if(a+D<=0){a=-a-D;b=-b-D;}
                int L=lo,H=hi;
                if(a>0){
                    if(b>0)L=max<I>(L,b*n/(a+D));
                    if(b+D<0)continue;
                    H=min<I>(H,(b+D)*n/a+1);
                }
                if(L>=H)continue;
                Plane q[8]; W right[8];
                for(int e=0;e<p.k;e++){
                    auto v=p.e[e];
                    if(dir&1)v.b=-v.b;
                    if(dir>=2)swap(v.a,v.b);
                    q[e]={v.a*n,v.b,0};
                    right[e]=W(v.h)*(U/D)*n;
                }
                for(int j=L;j<H;j++){
                    // Keep only signed r (in cell units) valid throughout the bin.
                    I left=-160*U,upper=160*U;
                    for(int e=0;e<p.k;e++){
                        I a0=q[e].a+q[e].b*j,a1=a0+q[e].b;
                        W w=right[e];
                        auto impose=[&](I den){
                            if(den>0){
                                W t=down(w,den);
                                if(t<upper)upper=I(max<W>(t,-160*U));
                            }else if(den<0){
                                W t=-down(w,-den);
                                if(t>left)left=I(min<W>(t,160*U));
                            }else if(w<=0)upper=-160*U;
                        };
                        // For equal signs the more restrictive endpoint is determined by w.
                        if((a0>0&&a1>0)||(a0<0&&a1<0)){
                            impose(((w>=0)==(a0>0))?max(a0,a1):min(a0,a1));
                        }else{impose(a0);impose(a1);}
                        if(left>=upper)break;
                    }
                    if(left<upper)chord[j-lo][p.label]+=W(upper-left)*p.g;
                }
            }
            W total=0;
            for(auto &h:chord){
                I J[21];
                for(int i=0;i<21;i++){
                    // J is in 1e-10 units, the density is in 1e-12, the square has side 160.
                    W z=h[i]/(160LL*1000000000000LL);assert(z>=0&&z<=12*U);J[i]=I(z);
                }
                W val=0;
                for(int i=0;i<21;i++)if(J[i])for(int l=0;l<21;l++)
                    val+=W(c[i][l])*J[i]*J[l];
                // Coefficient in units 1/(6*10^12). Retain 13 decimals of the score.
                total+=val/(W(6)*10000000000LL*1000000000LL);
            }
            partial[block]=total;
        }
        cout<<n;
        for(int i=0;i<4;i++){W z=0;for(int j=0;j<chunks;j++)z+=partial[i*chunks+j];cout<<" ";output(z);}
        cout<<endl;
    }
}
