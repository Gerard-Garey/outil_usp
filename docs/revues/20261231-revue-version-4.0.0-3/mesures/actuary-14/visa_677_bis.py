import csv,math,re,sys
from collections import Counter,defaultdict
d='/home/user/outil_usp/docs/tableaux/'
def rd(p): return list(csv.DictReader(open(d+p,encoding='utf8'),delimiter='\t',quoting=csv.QUOTE_NONE))
N=rd('20270101-issue297-calibration-famille-ln-brut.tsv');O=rd('20261226-issue297-calibration-famille-ln-brut.tsv');P=rd('20261026-issue297-calibration-famille-ln-brut.tsv')
def lbeta(a,b): return math.lgamma(a)+math.lgamma(b)-math.lgamma(a+b)
def cdf(k,n,p): # P(X<=k)
    if k<0: return 0.
    return math.fsum(math.exp(math.lgamma(n+1)-math.lgamma(i+1)-math.lgamma(n-i+1)+i*math.log(p)+(n-i)*math.log1p(-p)) for i in range(k+1))
def cp(k,n):
    def bis(f):
        a,b=1e-12,1-1e-12
        for _ in range(60):
            m=(a+b)/2
            if f(m): a=m
            else: b=m
        return a
    lo=0. if k==0 else bis(lambda p:1-cdf(k-1,n,p)<.025)
    hi=1. if k==n else bis(lambda p:cdf(k,n,p)>.025)
    return lo,hi
K=lambda r:(r['jeu'],r['b'])
print('regimes',Counter((r['jeu'],r['regime']) for r in N), 'cles',len({K(r) for r in N}))
for nom,R in (('26/12',O),('26/10',P)):
    R={K(r):r for r in R};co=[c for c in N[0] if c in next(iter(R.values()))]
    dd=[(K(r),c,r[c],R[K(r)][c]) for r in N for c in co if r[c]!=R[K(r)][c]]
    print(nom,'colonnes',len(co),'cellules',len(co)*4000,'non NA',sum(r[c] not in('NA','') for r in N for c in co),'ecarts',len(dd),{x[0] for x in dd})
    # decisions
    ch=0
    for k,c,a,b in dd:
        if c.startswith(('p_mc','p_retenue','pf','minf')):
            for s in (.1,.05): ch+=(float(a)<s-1e-12)!=(float(b)<s-1e-12)
    print('  decisions changees',ch)
L=lambda v,a:v not in('NA','') and float(v)<a-1e-12
for c,ref in (('p_mc:Bartels',(.0932,.04474)),)+tuple((c,(.099,.049)) for c in N[0] if c.startswith('pf:')):
    for j in('J1','J2'):
        S=[r for r in N if r['jeu']==j and r[c] not in('NA','')]
        for a,rf in zip((.1,.05),ref):
            k=sum(L(r[c],a) for r in S);lo,hi=cp(k,len(S)) if S else (0,0)
            if S: print(c,j,a,k,len(S),round(k/len(S),4),'[%.4f ; %.4f]'%(lo,hi),'compatible' if lo<=rf<=hi else 'EXCLUT')
for g,n in (('bord1',0),):
    for a in(.1,.05):
        S=[r for r in N if r['jeu']=='J2' and r['regime']==g];k=sum(L(r['p_mc:Bartels'],a) for r in S);print('Bartels J2 bord1',a,k,len(S),k/len(S),cp(k,len(S)))
B={K(r):float(r['p_mc:Bartels']) for r in N};x=[B['J1',str(b)] for b in range(1,2001)];y=[B['J2',str(b)] for b in range(1,2001)]
mx=sum(x)/2000;my=sum(y)/2000
print('corr',sum((p-mx)*(q-my) for p,q in zip(x,y))/math.sqrt(sum((p-mx)**2 for p in x)*sum((q-my)**2 for q in y)),'communs .10',sum(p<.1-1e-12 and q<.1-1e-12 for p,q in zip(x,y)))
print('CP 0/2000',cp(0,2000))
prt=[c for c in N[0] if c.startswith('p_retenue:')]
for j in('J1','J2'):
    S=[r for r in N if r['jeu']==j]
    tt=[c for c in prt];
    print(j,'au moins un <.10 toutes p retenues',sum(any(L(r[c],.1) for c in tt) for r in S)/2000,'<.05',sum(any(L(r[c],.05) for c in tt) for r in S)/2000)
