// Integer tube enclosure on equal root subboxes. Compile with UBSan and assertions.
// The field is invariant under transposition and central inversion, checked on input.
// Use the published 481-phase tube geometry with upward-rounded field heights.
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <map>
#include <sstream>
#include <numeric>
#include <stdexcept>
#include <string>
#include <vector>
#include <omp.h>
using I=int64_t;
constexpr int G=256;
constexpr I default_limit=9999LL*750*1000000000000LL/190000;
const std::array<int,6> L{0,0,0,1,1,2}, R{1,2,3,2,3,3};
struct Point {int r,x,y;};
struct Vertex {int x,y; I jump;};
struct Query {int x,y,id;};
I ceildiv(I a,I b){assert(a>=0 && b>0);return a/b+(a%b!=0);}

std::vector<Vertex> corners(const std::vector<I>& w,int pair,int reflect,int h) {
    auto at=[&](int x,int y){
        if(x<0||y<0||x>=G||y>=G)return I(0);
        const int id=x*G+(reflect?G-1-y:y);
        return w[L[pair]*G*G+id]+w[R[pair]*G*G+id];
    };
    std::vector<Vertex> out;
    for(int x=0;x<=G;x++)for(int y=0;y<=G;y++){
        I left=at(x-1,y)-at(x-1,y-1), right=at(x,y)-at(x,y-1);
        I lower=std::max(I(0),left)-std::max(I(0),right);
        I upper=std::min(I(0),left)-std::min(I(0),right);
        if(lower)out.push_back({x*(h/G),y*(h/G)-1,lower});
        if(upper)out.push_back({x*(h/G),y*(h/G)+1,upper});
    }
    return out;
}

std::vector<I> prices(const std::vector<I>& field,const std::vector<Point>& roots,
                      int n,int split) {
    int h=2*n, grid=G*split, unit=h/grid;
    assert(roots.size()>0 && h%grid==0 && n<=16384);
    int size=roots.size()*split*split;
    std::vector<I> sum(size,0);
    for(int reflect=0;reflect<=1;reflect++)for(int pair=0;pair<6;pair++){
        std::vector<Query> queries;
        for(size_t idx=0;idx<roots.size();idx++){
            auto [t,x,y]=roots[idx]; if(t!=L[pair]&&t!=R[pair])continue;
            for(int i=0;i<split;i++)for(int j=0;j<split;j++){
                int a=split*x+i, b=split*y+j, id=(int(idx)*split+i)*split+j;
                queries.push_back({a,reflect?grid-1-b:b,id});
                queries.push_back({b,reflect?grid-1-a:a,id});
            }
        }
        if(queries.empty())continue;
        auto v=corners(field,pair,reflect,h); if(v.empty())continue;
        #pragma omp parallel
        {
            std::vector<I> partial(size),t(v.size()),height(v.size()),slope(v.size());
            std::vector<std::pair<I,int>> keys(v.size()), ordered(queries.size());
            std::vector<int> queue(v.size());
            #pragma omp for schedule(static)
            for(int angle=0;angle<n;angle++){
                int p=2*angle+1;
                for(size_t z=0;z<v.size();z++) keys[z]={I(h)*v[z].y-I(p)*v[z].x,int(z)};
                std::sort(keys.begin(),keys.end());
                int count=0;I last=keys.front().first,d=0,val=0;
                for(size_t k=0;k<keys.size();){
                    I pos=keys[k].first; val+=(pos-last)*d;
                    do { d+=v[keys[k].second].jump; ++k; }while(k<keys.size()&&keys[k].first==pos);
                    assert(val>=0);t[count]=pos;height[count]=val;slope[count]=d;count++;last=pos;
                }
                assert(val==0&&d==0);
                for(size_t z=0;z<queries.size();z++)
                    ordered[z]={unit*(I(h)*queries[z].y-I(p)*(queries[z].x+1)),int(z)};
                std::sort(ordered.begin(),ordered.end());
                int left=-1,right=-1,head=0,tail=0;
                for(auto [lo,index]:ordered){
                    I hi=lo+I(unit)*(h+p);
                    while(left+1<count&&t[left+1]<=lo)++left;
                    while(right+1<count&&t[right+1]<=hi){
                        ++right;while(head<tail&&height[queue[tail-1]]<=height[right])--tail;
                        queue[tail++]=right;
                    }
                    while(head<tail&&t[queue[head]]<lo)++head;
                    I a=left<0?0:height[left]+(lo-t[left])*slope[left];
                    I b=right<0?0:height[right]+(hi-t[right])*slope[right];
                    I mx=std::max(a,b);
                    if(head<tail)mx=std::max(mx,height[queue[head]]);
                    I price=ceildiv(mx,I(p)*h);
                    assert(price<=13000000);
                    partial[queries[index].id]+=ceildiv(price*price,n);
                }
            }
            #pragma omp critical
            for(int i=0;i<size;i++)sum[i]+=partial[i];
        }
    }
    std::vector<I> out(roots.size());
    for(int i=0;i<size;i++)out[i/(split*split)]=std::max(out[i/(split*split)],sum[i]);
    return out;
}

int main(int argc,char**argv){
    if(argc!=9&&argc!=10)throw std::runtime_error("DATA FROM TO NBINS SPLIT EXTRA_SPLIT EXTRA_BINS OUTPUT [PRIOR]");
    std::string path=argv[1];
    I limit=std::getenv("RISK_LIMIT_UNITS")?std::stoll(std::getenv("RISK_LIMIT_UNITS")):default_limit;
    assert(limit>0 && limit<=default_limit);
    int from=std::stoi(argv[2]),to=std::stoi(argv[3]),n=std::stoi(argv[4]),split=std::stoi(argv[5]);
    int extra=std::stoi(argv[6]),fineN=std::stoi(argv[7]);
    std::vector<I> u(1024);std::ifstream fin(path+"/field_units.txt");
    for(auto& a:u)if(!(fin>>a)||a<0||a>1000000000)throw std::runtime_error("bad field");
    std::string surplus;assert(!(fin>>surplus));
    std::vector<int32_t> ranks(4*G*G);std::ifstream f(path+"/full_rank.bin",std::ios::binary);
    f.read(reinterpret_cast<char*>(ranks.data()),ranks.size()*4);assert(f&&f.peek()==EOF);
    std::vector<I>w(ranks.size());int maxrank=*std::max_element(ranks.begin(),ranks.end());
    assert(0<=from&&from<=to&&to<=maxrank+1);
    for(int t=0;t<4;t++)for(int x=0;x<G;x++)for(int y=0;y<G;y++){
        int z=(t*G+x)*G+y;I val=u[t*256+(x/16)*16+y/16];
        assert((ranks[z]>=0)==(val>0)&&ranks[z]>=-1);
        assert(ranks[z]==ranks[(t*G+y)*G+x]&&ranks[z]==ranks[(t*G+G-1-x)*G+G-1-y]);
        assert(val==u[t*256+(y/16)*16+x/16]&&val==u[t*256+(15-x/16)*16+15-y/16]);
        if(ranks[z]>=from)w[z]=ceildiv(val*249,25000);
    }
    struct Entry{I value=-1;int split=0,bins=0;};
    std::vector<Entry> prior(ranks.size());
    if(argc==10){
        std::ifstream source(argv[9]);assert(source);std::string line;std::getline(source,line);
        assert(line=="phase,type,x,y,upper_units,split,bins");
        while(std::getline(source,line)){
            std::replace(line.begin(),line.end(),',',' ');std::istringstream row(line);
            int phase,t,x,y,s,b;I value;
            if(!(row>>phase>>t>>x>>y>>value>>s>>b))throw std::runtime_error("bad prior row");
            assert(t>=0&&t<4&&x>=0&&x<G&&y>=0&&y<G&&value>=0&&s>0&&b>0);
            int k=(t*G+x)*G+y;assert(ranks[k]==phase&&prior[k].value<0);
            prior[k]={value,s,b};
        }
    }
    std::ofstream out(argv[8]);assert(out);
    out<<"phase,type,x,y,upper_units,split,bins\n";
    for(int j=from;j<to;j++){
        std::vector<Point> roots;
        for(int t=0;t<4;t++)for(int x=0;x<G;x++)for(int y=x;y<G-x;y++)
            if(ranks[(t*G+x)*G+y]==j)roots.push_back({t,x,y});
        assert(!roots.empty());
        std::vector<I> res(roots.size());
        if(argc==9)res=prices(w,roots,n,split);
        std::vector<Point> redo;std::vector<int> ids;std::vector<int> sd(roots.size(),split),bins(roots.size(),n);
        for(size_t i=0;i<roots.size();i++){
            if(argc==10){auto [t,x,y]=roots[i];auto entry=prior[(t*G+x)*G+y];
                assert(entry.value>=0);res[i]=entry.value;sd[i]=entry.split;bins[i]=entry.bins;}
            if(res[i]>limit && (argc==9||sd[i]<extra||bins[i]<fineN)){redo.push_back(roots[i]);ids.push_back(i);}
        }
        if(std::getenv("REPLAY_FINAL")){
            assert(argc==10);
            std::map<std::pair<int,int>,std::vector<int>> jobs;
            for(size_t i=0;i<roots.size();i++)jobs[{sd[i],bins[i]}].push_back(int(i));
            for(const auto& job:jobs){
                auto [s,b]=job.first;
                assert((s==1||s==2||s==4||s==8||s==16) && b>=256 && b<=16384);
                std::vector<Point> targets;for(int i:job.second)targets.push_back(roots[i]);
                auto fresh=prices(w,targets,b,s);
                for(size_t k=0;k<targets.size();k++){
                    if(fresh[k]!=res[job.second[k]])throw std::runtime_error("fresh upper differs from archive");
                    res[job.second[k]]=fresh[k];
                }
            }
        }else if(!redo.empty()&&(argc==10||extra>split||fineN>n)){
            auto refined=prices(w,redo,fineN,extra);
            for(size_t i=0;i<ids.size();i++)if(refined[i]<res[ids[i]]){
                res[ids[i]]=refined[i];sd[ids[i]]=extra;bins[ids[i]]=fineN;
            }
        }
        int bad=0;I maximum=0;
        for(size_t i=0;i<roots.size();i++){
            auto [t,x,y]=roots[i];out<<j<<','<<t<<','<<x<<','<<y<<','<<res[i]<<','<<sd[i]<<','<<bins[i]<<'\n';
            bad+=res[i]>limit;maximum=std::max(maximum,res[i]);
        }
        out.flush();std::cout<<j<<" roots="<<roots.size()<<" refined="<<redo.size()<<" failed="<<bad<<" max="<<maximum<<std::endl;
        for(size_t z=0;z<ranks.size();z++)if(ranks[z]==j)w[z]=0;
    }
}
