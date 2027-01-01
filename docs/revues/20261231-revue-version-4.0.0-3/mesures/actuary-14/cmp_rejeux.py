import csv
d='/home/user/outil_usp/docs/tableaux/'
def brut(p):
    for r in csv.DictReader(open(d+p,encoding='utf8'),delimiter='\t',quoting=csv.QUOTE_NONE):
        if r['jeu']=='J1' and r['b']=='96': return r
def tr(p):
    L=open(p,encoding='utf8').read().split('\n')
    h=[l for l in L if l.startswith('REPCOLS\t')][0].split('\t')[1:]
    v=[l for l in L if l.startswith('REP\t')]; assert len(v)==1
    return dict(zip(h,v[0].split('\t')[1:]))
A=brut('20261226-issue297-calibration-famille-ln-brut.tsv');B=brut('20270101-issue297-calibration-famille-ln-brut.tsv')
for n in ('anc','av712','ap712','tete'):
    R=tr(f'rejeu_{n}.txt')
    print(n,'colonnes',len(R),'ecarts vs 26/12',sum(R[c]!=A[c] for c in R if c in A),'ecarts vs 01/01',sum(R[c]!=B[c] for c in R if c in B),'absentes',[c for c in R if c not in A])
