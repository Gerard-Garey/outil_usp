D='/tmp/claude-0/s/250433500012/scratchpad/app773/data/'
x=[110.5,112,118,121,125.5,131,136,142]; y=[78,85,80,90,88,97,95,104]
def w(n,l): open(D+n,'w',encoding='utf8').write('\n'.join(l)+'\n')
R=[f"{2018+i},{x[i]},{y[i]}" for i in range(8)]
w('t.csv',['t,xt,yt']+R); w('annee.csv',['annee,xt,yt']+R)
w('inv_t.csv',['t,xt,yt']+R[::-1])
w('total.csv',['annee,xt,yt']+R+[f"Total,{sum(x)},{sum(y)}"])
w('sanscol.csv',['xt,zz','100,60']); w('quarante1.csv',['annee,xt,yt']+[f"{1980+i},{100+i},{70+i%7}" for i in range(41)])
open(D+'vide.csv','w').close()
T=8; f=[1.6,1.25,1.1,1.05,1.03,1.01,1.005]
tri=[]
for i in range(T):
    v=100+5*i; r=[v]
    for j in range(T-1): v*=f[j]*(1+0.01*(((i*7+j*3)%5)-2)/2); r.append(round(v,2))
    tri.append(r)
H=','.join('d%d'%j for j in range(T))
w('mw_ok.csv',[H]+[','.join(str(tri[i][j]) if i+j<T else '' for j in range(T)) for i in range(T)])
w('mw_diag.csv',[H]+[','.join(str(tri[i][j]) if i+j<T else '1000' for j in range(T)) for i in range(T)])
w('mw_refus.csv',['j0,j1,j2','1,300,960,1560','1,310,980,','1,320,,'])
