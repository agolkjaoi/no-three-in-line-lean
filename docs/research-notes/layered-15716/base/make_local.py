"""Generate a restriction of Alswek123's original sector.cpp to the affected pivots."""
from pathlib import Path
import hashlib
f = Path('input/sector.cpp').read_bytes().replace(b'\r\n',b'\n')
assert hashlib.sha256(f).hexdigest()=='437786a10615beea7ade2ccbb5c875cea53be78b0d3c6a2f7e5c52e6d1451f85'
s = f.decode()
i=s.index('    int parts=atoi(')
j=s.index('    I numerator=0;',i)
s=s[:i]+"""
    int cut=atoi(argv[6]);
    require(atoi(argv[7])==0);
    vector<Node> jobs;
    for(int x=0;x<k*d;x++)for(int y=x;y<k*d;y++){
        if (I(F.a[0][x/d][y/d].high)<=cut) continue;
        for(int u=x==y?1:0;u<=1;u++){
            auto p=F.get(x,y,u,d);
            if(max({p.t[0],p.t[1],p.t[2]})>I(cut)*d) jobs.push_back({x,y,u});
        }
    }
    require(!jobs.empty());
    cout<<"cut "<<cut<<endl;
"""+s[j:]
s=s.replace('maxD parts part','maxD cut 0')
Path('local.cpp').write_text(s,encoding='ascii',newline='\n')
