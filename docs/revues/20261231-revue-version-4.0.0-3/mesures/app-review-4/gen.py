import openpyxl, subprocess, os
D='/tmp/claude-0/s/250433500012/scratchpad/appfin/data/'
x=[110.5,112,118,121,125.5,131,136,142]; y=[78,85,80,90,88,97,95,104]
def csv(n,h,rows): open(D+n,'w',encoding='utf8').write('\n'.join([h]+rows)+'\n')
R=[f"{2018+i},{x[i]},{y[i]}" for i in range(8)]
csv('t.csv','t,xt,yt',R); csv('annee.csv','annee,xt,yt',R)
csv('inv_t.csv','t,xt,yt',R[::-1])
L='colonne_'+'tres'*60
csv('long.csv',L+',xt,yt',R)
csv('html.csv','"<img src=q onerror=alert(1)>",xt,yt,a&b,annee,annee',[r+',1,2,3' for r in R])
csv('uneligne.csv','annee,xt,yt',R[:1])
csv('texte.csv','annee,xt,yt',[r if i else '2018,abc,78' for i,r in enumerate(R)])
csv('quarante1.csv','annee,xt,yt',[f"{1980+i},{100+i},{70+i%7}" for i in range(41)])
def wb(n,h,rows,sheet='S&P <1>',extra=None):
    w=openpyxl.Workbook(); s=w.active; s.title=sheet
    s.append(h)
    for r in rows: s.append(r)
    if extra: extra(w,s)
    w.save(D+n)
base=[[2018+i,x[i],y[i]] for i in range(8)]
wb('ok.xlsx',['t','xt','yt'],base)
wb('f_derniere.xlsx',['t','xt','yt'],base[:7]+[['=A8+1','=71*2','=52*2']])
wb('f_toutes.xlsx',['t','xt','yt'],[[a,f'={b}*1',f'={c}*1'] for a,b,c in base])
wb('f_note.xlsx',['annee','xt','yt','note'],[r+['=B%d/C%d'%(i+2,i+2)] for i,r in enumerate(base)])
def f2(w,s): w.create_sheet('autre')['A1']='=1+1'
wb('f_feuille2.xlsx',['annee','xt','yt'],base,extra=f2)
import random; random.seed(1)
T=8; tri=[[None]*T for _ in range(T)]
for i in range(T):
    v=100+5*i
    for j in range(T-i):
        tri[i][j]=round(v,1); v*= [1.6,1.25,1.1,1.05,1.03,1.01,1.005,1][j]*(1+0.01*random.uniform(-1,1))
wb('mw_ok.xlsx',['d%d'%j for j in range(8)],tri,sheet='Tri')
t2=[r[:] for r in tri]; t2[0][7]='=G2*1.005'
wb('mw_f.xlsx',['d%d'%j for j in range(8)],t2,sheet='Tri')
os.makedirs(D+'lo',exist_ok=True)
for f in ['f_derniere','f_note','mw_f']:
    subprocess.run(['soffice','--headless','--convert-to','xlsx','--outdir',D+'lo',D+f+'.xlsx'],check=True,stdout=subprocess.DEVNULL,timeout=300)
    os.rename(D+'lo/'+f+'.xlsx',D+f+'_lo.xlsx')
