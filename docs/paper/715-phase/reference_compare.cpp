// Cross-check a root orbit against the earlier, separate radix-sort / deque backend.
// Compile with -I pointing at the historical original_checker directory.
#include "tube_checker.hpp"
#include <filesystem>
#include <sstream>
int main(int argc,char**argv){
    assert(argc==8);
    std::string dir=argv[1];int phase=std::stoi(argv[2]),type=std::stoi(argv[3]);
    int x=std::stoi(argv[4]),y=std::stoi(argv[5]),s=std::stoi(argv[6]),n=std::stoi(argv[7]);
    assert(type>=0&&type<4&&x>=0&&x<256&&y>=0&&y<256);
    assert(s==1||s==2||s==4||s==8||s==16);
    setenv("ANGLE_BINS",argv[7],1);
    std::ifstream f(dir+"/field_units.txt");std::vector<I>u(1024);for(auto&v:u)assert(f>>v);
    std::vector<int32_t>r(4*256*256);std::ifstream rf(dir+"/full_rank.bin",std::ios::binary);
    rf.read(reinterpret_cast<char*>(r.data()),r.size()*4);assert(rf&&rf.peek()==EOF);
    assert(r[(type*256+x)*256+y]==phase);
    int g=256*s;std::vector<I>w(4*g*g);
    for(int t=0;t<4;t++)for(int i=0;i<g;i++)for(int j=0;j<g;j++){
        int a=i/s,b=j/s;
        if(r[(t*256+a)*256+b]>=phase)w[(t*g+i)*g+j]=u[t*256+(a/16)*16+b/16];
    }
    Solver sol(g,996,std::move(w));std::vector<char>sel(g*g,0);
    for(int a=s*x;a<s*(x+1);a++)for(int b=s*y;b<s*(y+1);b++)
        for(int swap=0;swap<2;swap++)for(int flipx=0;flipx<2;flipx++)for(int flipy=0;flipy<2;flipy++){
            int i=swap?b:a,j=swap?a:b;sel[(flipx?g-1-i:i)*g+(flipy?g-1-j:j)]=1;
        }
    sol.setup(sel);auto v=sol.risks();I bound=0;
    for(int a=s*x;a<s*(x+1);a++)for(int b=s*y;b<s*(y+1);b++)
        bound=std::max(bound,v[(type*g+a)*g+b]);
    std::cout<<bound<<"\n";
}
