#ifdef TOTAL
// Integer sum of signed hinges. In each slope interval [a/n,b/n] combine
// all knots active throughout the pivot box using three integer moments.
struct Corr{
 struct Delta{I p,q;};
 struct Active{Delta pos[3]; L neg;I x,y;};
 vector<vector<L>> weights;
 Corr():weights(Q,vector<L>(161*161)){}
 void cell(int i,int j,int c,L g){
  auto &w=weights[c];int r=i*161+j;
  w[r]-=g;w[r+161]+=g;w[r+1]+=g;w[r+162]-=g;
 }
 struct Moments{L m,y; Moments(){} Moments(L a,L b):m(a),y(b){} };
 vector<Moments> pc;
 void compact(){
  pc.resize(2*161*162);
  for(int chart=0;chart<2;chart++)for(int x=0;x<=160;x++){
   auto row=pc.data()+(chart*161+x)*162;
   row[0]={0,0};L m=0,y=0;
   for(int j=0;j<=160;j++){
    L v=weights[0][chart?j*161+x:x*161+j];
    m+=v;y+=v*j;
    row[j+1]={m,y};
   }
  }
 }
 void sweep(const Point*z,int chart,int s,int n,int li,int ri,Bin*out)const{
  int a=max(1,s>0?li:-ri),b=min(n,s>0?ri:-li);
  if(a>=b)return;
  L x0[3],y0[3],xmin=160*D,xmax=0,ymin=160*D,ymax=-160*D;
  for(int i=0;i<3;i++){
   x0[i]=chart?z[i].y:z[i].x;
   y0[i]=s*(chart?z[i].x:z[i].y);
   xmin=min(xmin,x0[i]);xmax=max(xmax,x0[i]);
   ymin=min(ymin,y0[i]);ymax=max(ymax,y0[i]);
  }
  vector<Active> diff(b-a+1);
  for(int role=0;role<Q;role++){


   L mass=0; I mx=0,my=0;

   auto upper=[&](L x){
    L h=x/(n*D);h-=x<0&&(x%(n*D)!=0);
    return int(max(L(0),min(L(161),h+1)));
   };
   for(int x=0;x<=160;x++){
    L dx=x*D,lo=dx-xmax,hi=dx-xmin;
    L mxv=n*ymax+hi*(hi>=0?b:a),mnv=n*ymin+lo*(lo>=0?a:b);
    auto row=pc.data()+(chart*161+x)*162;
    int l=upper(s>0?mnv:-mxv),r=upper(s>0?mxv-1:-mnv-1);
    Moments P;
    if(s>0)P=row[l];
    else {P=row[r];P.m-=row[161].m;P.y=row[161].y-P.y;}
    mass+=P.m;mx+=P.m*x;my+=P.y;
    for(int j=l;j<r;j++){
    L c=s*weights[0][chart?j*161+x:x*161+j],dy=(s*j)*D;
    if(!c)continue;
    if(c<0){
     L P=2*(2*dx-xmin-xmax);
     L B=2*n*(ymin+ymax-2*dy)+P/2;
     if(B+P*(P>0?b-1:a)<0)continue;
     if(B+P*(P>0?a:b-1)>=0){
       mass+=c;mx+=c*x;my+=c*(s*j);
     }else{
      int k;
      if(P>0) k=(-B+P-1)/P;
      else {
       k=B/(-P)+1;
       mass+=c;mx+=c*x;my+=c*(s*j);c=-c;
      }
      auto &u=diff[k-a];u.neg+=c;u.x+=c*x;u.y+=c*(s*j);
     }
    }else for(int i=0;i<3;i++){
     L P=dx-x0[i],B=n*(y0[i]-dy);
     if(B+P*(P>0?b:a)<=0)continue;
     int k=a,h=b+1;
     if(B+P*(P>0?a:b)<0){
      if(P>0)k=(-B+P-1)/P;else h=B/(-P)+1;
     }
     I dp=I(c)*P,dq=I(c)*B;
     auto &u=diff[k-a].pos[i];
     u.p+=dp;u.q+=dq;
     if(h<=b){
      auto &v=diff[h-a].pos[i];v.p-=dp;v.q-=dq;
     }
    }
    }
   }
   Delta c[3];
   for(int i=0;i<3;i++){
    c[i].p=mx*D-I(mass)*x0[i]+diff[0].pos[i].p;
    c[i].q=n*(I(mass)*y0[i]-my*D)+diff[0].pos[i].q;
   }
   for(int k=a;k<b;k++){
    int t=s>0?k:-k-1;auto &target=out[t-li];
    auto &inc=diff[k-a];auto &next=diff[k+1-a];
    for(int i=0;i<3;i++){
     auto &u=c[i];
     if(inc.neg||inc.x||inc.y){
      u.p+=inc.x*D-I(inc.neg)*x0[i];
      u.q+=n*(I(inc.neg)*y0[i]-inc.y*D);
     }
     I x=u.p*k+u.q;
     u.p+=next.pos[i].p;u.q+=next.pos[i].q;
     I y=u.p*(k+1)+u.q;
     assert(x>=0&&y>=0);
     if(!x&&!y)continue;
     I v0=(x+k-1)/k;
     I v1=(y+k)/(k+1);
     I er=v1>v0?up(v1-v0,4*k):0;
     target.u[i][s==1?0:1][role]+=v0+er;
     target.u[i][s==1?1:0][role]+=v1+er;
    }
   }
  }
 }
};
#else
// Integer sum of signed hinges. In each slope interval [a/n,b/n] combine
// all knots active throughout the pivot box using three integer moments.
struct Corr{
 struct Delta{I p,q;};
 struct Active{Delta cw[3][2];};
 struct Knot{int x,y;L w;};
 struct Cell{L g;int c;};
 vector<Cell> cells;
 vector<Knot> nz[Q];
 Corr():cells(162*162){}
 void cell(int i,int j,int c,L g){
  cells[162*(i+1)+j+1]={g,c};
 }
 void compact(){
  for(int i=0;i<=160;i++)for(int j=0;j<=160;j++){
   auto p=cells.data()+162*i+j;
   auto emit=[&](int k,L w){if(w)nz[k].push_back({i,j,w});};
   if(p[0].c==p[163].c&&p[0].c==p[1].c&&p[0].c==p[162].c){
    emit(p[0].c,p[1].g+p[162].g-p[0].g-p[163].g);
   }else{
    int c[4]={p[0].c,p[1].c,p[162].c,p[163].c};
    L w[4]={-p[0].g,p[1].g,p[162].g,-p[163].g};
    for(int k=0;k<4;k++)if(w[k]){
     for(int l=k+1;l<4;l++)if(c[k]==c[l]){w[k]+=w[l];w[l]=0;}
     emit(c[k],w[k]);
    }
   }
  }
 }
 void sweep(const Point*z,int chart,int s,int n,int li,int ri,Bin*out)const{
  int a=max(1,s>0?li:-ri),b=min(n,s>0?ri:-li);
  if(a>=b)return;
  L x0[3],y0[3],xmin=160*D,xmax=0,ymin=160*D,ymax=-160*D;
  for(int i=0;i<3;i++){
   x0[i]=chart?z[i].y:z[i].x;
   y0[i]=s*(chart?z[i].x:z[i].y);
   xmin=min(xmin,x0[i]);xmax=max(xmax,x0[i]);
   ymin=min(ymin,y0[i]);ymax=max(ymax,y0[i]);
  }
  vector<Active> diff(b-a);
  for(int role=0;role<Q;role++){
   if(nz[role].empty())continue;
   bool used=false;
   L mass=0; I mx=0,my=0;
   Active curr{};
   for(auto [X,Y,w]:nz[role]){
    L c=s*w,x=chart?Y:X,y=s*(chart?X:Y);
    L dx=x*D,dy=y*D,lo=dx-xmax,hi=dx-xmin;
    if(hi*(hi>=0?b:a)+n*(ymax-dy)<=0)continue;
    if(lo*(lo>=0?a:b)+n*(ymin-dy)>=0){
     mass+=c;mx+=c*x;my+=c*y;
     continue;
    }
    auto event=[&](int k,int i,int e,L coeff){
     if(k>=b)return;
     used=true;
     auto &u=k<=a ? curr.cw[i][e] : diff[k-a].cw[i][e];
     u.p+=I(coeff)*(dx-x0[i]);u.q+=I(coeff)*(y0[i]-dy)*n;
    };
    if(c<0){
     L P=2*(3*dx-x0[0]-x0[1]-x0[2]);
     L B=2*n*(y0[0]+y0[1]+y0[2]-3*dy)+P/2;
     if(B+P*(P>0?b-1:a)<0)continue;
     int k=a,h=b;
     if(B+P*(P>0?a:b-1)<0){
      if(P>0)k=(-B+P-1)/P;else h=B/(-P)+1;
     }
     for(int i=0;i<3;i++)for(int e=0;e<2;e++){
      event(k,i,e,c);event(h,i,e,-c);
     }
    }else for(int i=0;i<3;i++){
     L P=dx-x0[i],B=n*(y0[i]-dy);
     if(B+P*(P>0?b:a)<=0)continue;
     int k=a,h=b+1;
     if(B+P*(P>0?a:b)<0){
      if(P>0)k=(-B+P-1)/P;else h=B/(-P)+1;
     }
     for(int e=0;e<2;e++){
      event(k-e,i,e,c);event(h-e,i,e,-c);
     }
    }
   }
   if(mass||mx||my){
    used=true;
    for(int i=0;i<3;i++)for(int e=0;e<2;e++){
     auto &u=curr.cw[i][e];
     u.p+=mx*D-I(mass)*x0[i];u.q+=n*(I(mass)*y0[i]-my*D);
    }
   }
   if(!used)continue;
   for(int k=a;k<b;k++){
    int t=s>0?k:-k-1;auto &target=out[t-li];
    auto &inc=diff[k-a];
    for(int i=0;i<3;i++){
     I v[2];
     for(int e=0;e<2;e++){
      auto &x=curr.cw[i][e];auto &y=inc.cw[i][e];
      x.p+=y.p;x.q+=y.q;
      v[e]=(x.p||x.q)?up((x.p*(k+e)+x.q)*LD,k+e):0;
      assert(v[e]>=0);
     }
     if(!v[0]&&!v[1])continue;
     I er=v[1]>v[0]?up(v[1]-v[0],4*k):0;
     for(int e=0;e<2;e++)target.u[i][s==1?e:1-e][role]+=v[e]+er;
    }
    inc={};
   }
  }
 }
};

#endif
