struct Corr{
 struct Delta{I p,q;};
 struct Active{Delta cw[3][2];};
 vector<vector<L>> weights;
 Corr():weights(Q,vector<L>(161*161)){}
 void cell(int i,int j,int c,L g){
  auto &w=weights[c];int r=i*161+j;
  w[r]-=g;w[r+161]+=g;w[r+1]+=g;w[r+162]-=g;
 }
 vector<pair<int,L>> nz[Q];
 void compact(){
  for(int j=0;j<Q;j++)for(int k=0;k<161*161;k++)
   if(weights[j][k])nz[j].emplace_back(k,weights[j][k]);
 }
 void sweep(const Point*z,int chart,int s,int n,int li,int ri,Bin*out)const{
  int a=max(1,s>0?li:-ri),b=min(n,s>0?ri:-li);
  if(a>=b)return;
  vector<Active> diff(b+1-a);
  for(int role=0;role<Q;role++){
   if(nz[role].empty())continue;
   bool used=false;
   fill(diff.begin(),diff.end(),Active{});
   for(auto [f,w]:nz[role]){
    L c=s*w,p[3],q[3];L x=chart?f%161:f/161,y=chart?f/161:f%161;
    L ps=0,qs=0;
    for(int i=0;i<3;i++){
     p[i]=D*x-(chart?z[i].y:z[i].x);
     q[i]=s*n*((chart?z[i].x:z[i].y)-D*y);
     ps+=p[i];qs+=q[i];
    }
    if(c<0&&2*qs+ps*(2*(ps>=0?b-1:a)+1)<0)continue;
    for(int i=0;i<3;i++)for(int e=0;e<2;e++){
     // activation at individual endpoints for positive coefficients, shared midpoint for negative ones
     L P=c>0?p[i]:2*ps;
     L B=c>0?q[i]+p[i]*e:2*qs+ps;
     if(B+P*(P>0?b-1:a)<0)continue;
     int k=a,h=b;
     if(B+P*(P>0?a:b-1)<0){
      if(P>0)k=(-B+P-1)/P;else h=B/(-P)+1;
     }
     assert(a<=k&&k<h&&h<=b);
     used=true;
     I pc=I(c)*p[i],qc=I(c)*q[i];
     auto &start=diff[k-a].cw[i][e],&fin=diff[h-a].cw[i][e];
     start.p+=pc;start.q+=qc;fin.p-=pc;fin.q-=qc;
    }
   }
   if(!used)continue;
   Active curr{};
   for(int k=a;k<b;k++){
    int t=s>0?k:-k-1;auto &target=out[t-li];
    for(int i=0;i<3;i++){
     I v[2];
     for(int e=0;e<2;e++){
      auto &x=curr.cw[i][e];auto &y=diff[k-a].cw[i][e];
      x.p+=y.p;x.q+=y.q;
      v[e]=up((x.p*(k+e)+x.q)*LD,k+e);
      assert(v[e]>=0);
     }
     I er=v[1]>v[0]?up(v[1]-v[0],4*k):0;
     for(int e=0;e<2;e++)target.u[i][s==1?e:1-e][role]+=v[e]+er;
    }
   }
  }
 }
};
