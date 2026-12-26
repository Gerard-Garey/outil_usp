import csv,math
from collections import Counter
R='/home/user/outil_usp/docs/tableaux/'
def rd(f):
    with open(R+f) as h: return list(csv.DictReader(h,delimiter='\t'))
n=rd('20261226-issue297-calibration-famille-ln-brut.tsv'); o=rd('20261026-issue297-calibration-famille-ln-brut.tsv')
co=[c for c in o[0] if c in n[0]]; print('cols',len(o[0]),len(n[0]),'nouv',[c for c in n[0] if c not in o[0]],'disp',[c for c in o[0] if c not in n[0]])
O={(r['jeu'],r['b']):r for r in o};N={(r['jeu'],r['b']):r for r in n}
assert len(O)==len(N)==4000 and O.keys()==N.keys()
d=nn=0
for k in O:
    for c in co:
        if O[k][c]!=N[k][c]: d+=1
        if O[k][c] not in('NA',''): nn+=1
print('cellules',len(co)*4000,'diff',d,'nonNA',nn)
print(Counter((r['jeu'],r['regime']) for r in n))
B={k:float(r['p_mc:Bartels']) for k,r in N.items()}
for j in('J1','J2'):
  for a in(.1,.05):
    print(j,a,'tous',sum(B[k]<a-1e-12 for k in B if k[0]==j),{g:sum(B[k]<a-1e-12 for k in B if k[0]==j and N[k]['regime']==g) for g in sorted({r['regime'] for r in n})}, '300 premiers',sum(B[k]<a-1e-12 for k in B if k[0]==j and int(k[1])<=300))
for a,ref in((.1,.0932),(.05,.04474)):
  s=[((B['J1',str(b)]<a-1e-12)+(B['J2',str(b)]<a-1e-12)) for b in range(1,2001)]
  m=sum(s)/4000;v=sum((x/2-m)**2 for x in s)/1999;se=math.sqrt(v/2000)
  print('reunion',a,sum(s),m,'deux',s.count(2),'se apparie',se,'IC',m-1.96*se,m+1.96*se,'se naif',math.sqrt(m*(1-m)/4000))
x=[B['J1',str(b)] for b in range(1,2001)];y=[B['J2',str(b)] for b in range(1,2001)]
mx=sum(x)/2000;my=sum(y)/2000
print('corr',sum((p-mx)*(q-my) for p,q in zip(x,y))/math.sqrt(sum((p-mx)**2 for p in x)*sum((q-my)**2 for q in y)))
print('NA Bartels',sum(r['p_mc:Bartels']=='NA' for r in n), Counter(r['p_retenue:Test de Bartels (rangs de von Neumann)'] for r in n))
for s in('MK','DW','BPs','BP','Runs'):
  if 'p_mc:'+s in n[0]:
    print(s,[(j,a,sum(float(r['p_mc:'+s])<a-1e-12 for r in n if r['jeu']==j and r['regime']==g and r['p_mc:'+s]!='NA'),g) for j in('J1','J2') for g in sorted({r['regime'] for r in n}) for a in(.1,.05)])
