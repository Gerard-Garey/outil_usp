import re,hashlib,base64,html,difflib
D="/home/user/outil_usp/"
F={"2024":"TEXTE consolidé_ 32015R0035 — FR — 14.11.2024.xhtml","2027":"TEXTE consolidé_ 32015R0035 — FR — 30.01.2027.xhtml"}
def toks(s):
    def img(m):
        src=re.search(r'src="([^"]*)"',m.group(0)); b=src.group(1) if src else ''
        return ' ⟦IMG:%s:%d⟧ '%(hashlib.md5(b.encode()).hexdigest()[:10],len(b))
    s=re.sub(r'<img\b[^>]*>',img,s)
    s=re.sub(r'<[^>]+>',' ',s); s=html.unescape(s); return re.sub(r'\s+',' ',s)
T={k:toks(open(D+f,encoding='utf-8').read()) for k,f in F.items()}
def cut(t,a,b,nth=-1):
    i=[m.start() for m in re.finditer(a,t)]
    if not i: return None
    i=i[nth]; j=re.search(b,t[i+20:]); return t[i:i+20+(j.start() if j else 10**6)]
S={'XVII':(r'ANNEXE XVII EXIGENCES','ANNEXE XVIII'),'II':(r'ANNEXE II ','ANNEXE III '),'XIV':(r'ANNEXE XIV ','ANNEXE XV ')}
for a in (19,117,147,148,149,218,219,220): S['art%d'%a]=(r'Article %d (?=[A-ZÉ])'%a, r'Article %d (?=[A-ZÉ])'%(a+1))
out={}
for n,(a,b) in S.items():
    r=[cut(T[k],a,b) for k in ('2024','2027')]
    if None in r: print(n,'absent',[x is None for x in r]); continue
    w=[x.split(' ') for x in r]; out[n]=r
    d=[o for o in difflib.SequenceMatcher(None,w[0],w[1],autojunk=False).get_opcodes() if o[0]!='equal']
    print(n,len(r[0]),len(r[1]),'images',r[0].count('⟦IMG'),r[1].count('⟦IMG'),'differences',len(d))
    for o in d[:12]: print('   ',o[0],'|',' '.join(w[0][o[1]:o[2]])[:200],'|',' '.join(w[1][o[3]:o[4]])[:200])
open('cons2027_xvii.txt','w').write(out.get('XVII',['',''])[1])
open('cons2024_xvii.txt','w').write(out.get('XVII',['',''])[0])
