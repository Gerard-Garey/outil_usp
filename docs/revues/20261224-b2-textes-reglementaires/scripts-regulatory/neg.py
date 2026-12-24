# cas negatifs : la comparaison doit voir une difference
import sys;sys.path.insert(0,sys.argv[1])
from ext import *; from seg import *; import pickle,os
src=open(T+'/c27.xhtml',encoding='utf8').read()
def cles(items,ims):
    return {k:' '.join(re.sub(r'⟦IMG(\d+)⟧',lambda m:hashlib.sha256(ims[int(m[1])][1]).hexdigest(),t) for _,t in l) for k,l in seg(items).items()}
ref=cles(*load('c27'))
i17=src.index('>ANNEXE XVII<')
def essai(nom,mod):
    assert mod!=src; open(T+'/neg.xhtml','w',encoding='utf8').write(mod); n=cles(*parse(T+'/neg.xhtml'))
    print(nom,'->',[k[:50] for k in ref if ref[k]!=n.get(k)])
j=src.index('17,2',src.index('>ANNEXE II<')); essai('17,2 -> 17,3 (annexe II, segment 6)',src[:j]+'17,3'+src[j+4:])
j=src.index('cinq années',src.index('Méthode du risque de réserve n',i17)); essai('« cinq annees » -> « six années »',src[:j]+'six années'+src[j+11:])
k=src.index('Méthode du risque de réserve n',i17); k=src.index('erreur quadratique moyenne de prédiction se calcule',k); a=src.index('base64,',k)+7+4000; c=src[a]; 
while c not in 'ABCDEFabcdef': a+=1;c=src[a]
essai('un caractere base64 de l image de la MSEP',src[:a]+('B' if c!='B' else 'C')+src[a+1:])
os.remove(T+'/neg.xhtml')
# garde contre l'extraction vide
for n in('c24','c27'):
    S=seg(load(n)[0])
    for k in ['art 117','art 148','art 149','art 218','art 219','art 220','ann XIV']+[x for x in S if x.startswith(('ann II/','ann XVII/'))]:
        L=sum(len(t) for _,t in S[k]); assert L>600,(k,L)
    print(n,'garde vide : tous > 600 car.')
print([ (k[:40],[t for c,t in seg(load(n)[0])[k] if t.strip()[0] in '▼►']) for n in('c24','c27') for k in seg(load(n)[0]) if k.startswith('ann XVII')])
