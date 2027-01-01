import glob, sys
from PIL import Image
C={'OK':(30,132,73),'ALERTE':(185,119,14),'ECHEC':(146,43,33),'INFO':(93,109,126),'gris171':(171,171,171)}
for f in ['rapport','rapport_sans','appli_tests']:
    pages=sorted(glob.glob('pg/%s-*.png'%f))
    tot={k:0 for k in C}; par={}
    for i,pg in enumerate(pages,1):
        im=Image.open(pg).convert('RGB')
        for n,c in im.getcolors(10**7):
            for k,v in C.items():
                if max(abs(a-b) for a,b in zip(c,v))<=6:
                    tot[k]+=n; par.setdefault(i,{}).setdefault(k,0); par[i][k]+=n
    print(f,len(pages),'pages',tot)
    print('   ',{i:d for i,d in par.items() if any(k!='gris171' and v>100 for k,v in d.items())})
