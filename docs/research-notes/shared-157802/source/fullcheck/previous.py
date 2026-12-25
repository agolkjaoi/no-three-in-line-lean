from patch import *
levels=[(256,0),(512,0),(1024,0),(2048,0),(2048,1),(4096,1),(8192,1),(32768,0),(65536,0)]
# New codes J .. P. Separate resolutions for the residual and the sum.
split=[(768,1536,1),(1536,3072,1),(2048,4096,1),(3072,6144,1),(4096,8192,1),(32768,32768,0),(65536,65536,0)]
def attempt(root,z,k,threads):
 if k<9:
  n,zone=levels[k]
  return bound(root,z,n,threads,zone)
 n,nt,zone=split[k-9]
 return max(divided(z,(*root,v),n,threads,zone,nt) if v>=18 else score(chord(z,(*root,v),n,threads,zone),v,n,zone) for v in roles(root,z))
def choose(root,z,depth,threads):
 early=max(roles(root,z))<18
 if early:
  k=[0,0,1,2,3,4,4,5,6,6,7,7,7,8,8][depth]
 else:
  if depth<4:return b'S'
  k=[9,10,10,11,12,13,13,14,14,15,15][depth-4]
 val=attempt(root,z,k,threads)
 if val<1:return bytes([65+k])
 if k not in (8,15) and val<F(100025,100000) and depth>=4:
  k+=1
  if attempt(root,z,k,threads)<1:return bytes([65+k])
 if depth==14:return b'?'
 return b'S'
