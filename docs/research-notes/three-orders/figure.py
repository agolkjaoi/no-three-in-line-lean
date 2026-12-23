from matplotlib import pyplot as plt
from matplotlib.colors import LinearSegmentedColormap
import numpy as np
from pathlib import Path
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.labelcolor':'#334b60','xtick.color':'#334b60','ytick.color':'#334b60','axes.edgecolor':'#a7b6bf','pdf.fonttype':42})
v=np.fromstring((Path(__file__).resolve().parent.parent / 'layered-15716' / 'base' / 'r2040000_500.dat').read_text(),sep=' ',dtype=int)
H=v[1:25601].reshape(160,160)
T=v[25601:].reshape(161,161)
fig,axes=plt.subplots(1,3,figsize=(8.7,2.97),layout='constrained')
D=np.linspace(-104,104,1249); S=np.linspace(56,104,961)
d,s=np.meshgrid(D,S)
x,y=(s+d)/2,(s-d)/2
i=np.maximum(0,np.floor(x).astype(int));j=np.maximum(0,np.floor(y).astype(int))
a,b=x-i,y-j
t=T[i,j]*(1-np.maximum(a,b))+T[i+1,j+1]*np.minimum(a,b)+T[i+1,j]*np.maximum(0,a-b)+T[i,j+1]*np.maximum(0,b-a)
good=(x>=0)&(y>=0)&(H[i,j]>0)&(t<915000)
ab=np.abs(d)
cmap=LinearSegmentedColormap.from_list('water',['#fee39a','#67c5b6','#147f89','#133755'])
for k,(ax,F,lo,hi,title) in enumerate(zip(axes,[5*ab-s,2*ab+sum(m*np.clip(s-76-j,0,1) for j,m in enumerate([20,6,3,1])),16*s-np.maximum(0,ab-30)],[56,76,80],[76,80,104],['1   Start near the diagonal','2   Delay the ends','3   Advance the ends'])):
 mask=good&(s>=lo)&(s<hi)
 z=np.where(mask,F,np.nan)
 z=(z-np.nanmin(z))/(np.nanmax(z)-np.nanmin(z))
 ax.set_facecolor('#f0f4f5')
 ax.pcolormesh(D,S,z,shading='auto',cmap=cmap,rasterized=True)
 ax.contour(D,S,z,levels=np.arange(.1,1,.1),colors='white',linewidths=.65,alpha=.86)
 ax.set(xlim=(-104,104),ylim=(lo,hi),xticks=[-100,-50,0,50,100],yticks=np.linspace(lo,hi,5),xlabel='X − Y')
 ax.set_title(title,color='#10374c',fontsize=10,pad=8)
 ax.tick_params(length=2)
axes[0].set_ylabel('X + Y')
fig.savefig(Path(__file__).with_name('regions.pdf'), dpi=220, metadata={'CreationDate':None})
