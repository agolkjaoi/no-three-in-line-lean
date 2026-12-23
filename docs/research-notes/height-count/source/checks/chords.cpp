#ifdef NDEBUG
#error Assertions are required
#endif
// Exact angular polynomial values. Build with assertions enabled.
#include <algorithm>
#include <array>
#include <cassert>
#include <cstdlib>
#include <iostream>
#include <numeric>
#include <vector>
using namespace std;
using Z=__int128_t;
using L=long long;
void put(Z x){
 if(x<0){cout<<'-';x=-x;}
 if(x>=10)put(x/10);
 cout<<char('0'+x%10);
}
int main(){
 int K,S;cin>>K>>S;
 assert(cin&&2<=K&&K<=256&&1<=S&&S<=10000000);
 int N=(K+1)*(K+1);
 vector<int>d(N),p(N),key(N);
 for(int y=0;y<K;y++)for(int x=0;x<K;x++){
  int a;cin>>a;assert(cin&&0<=a&&a<=8*S);
  int i=x+(K+1)*y;
  d[i]-=a;d[i+1]+=a;d[i+K+1]+=a;d[i+K+2]-=a;
 }
 iota(p.begin(),p.end(),0);
 int a=0,b=1,c=1,e=K;
 while(a<b){
  for(int j=0;j<N;j++)key[j]=(b+e)*(j/(K+1))-(a+c)*(j%(K+1));
  sort(p.begin(),p.end(),[&](int i,int j){return key[i]<key[j];});
  cout<<a<<" "<<b<<" "<<c<<" "<<e;
  for(int t=-2;t<=2;t++){
   L slope=0,u=0;Z sum=0;
   int last=0;
   for(int j:p){
    int k=j/(K+1)-t*(j%(K+1)),w=k-last;
    L v;Z q=Z(u)+Z(w)*slope;
    assert(-Z(100000000000LL)<q&&q<Z(100000000000LL));v=(L)q;
    Z value=(Z(u)*u+Z(v)*v)*(u+v)*w;
    assert(!__builtin_add_overflow(sum,value,&sum));
    last=k;slope+=d[j];u=v;
   }
   assert(slope==0&&u==0&&sum>-(Z(1)<<126));
   cout<<" ";put(sum);
  }
  cout<<"\n";
  int r=(K+b)/e,h=r*c-a,i=r*e-b;a=c;b=e;c=h;e=i;
 }
}

