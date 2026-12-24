import sys;sys.path.insert(0,sys.argv[1])
from seg import *
def plain(items,arrows=False):
    t=' '.join(t for c,t in items if arrows or not re.fullmatch(r'[▼►◄] ?[BMC]\d*',t.strip()))
    return canon(re.sub(r'⟦IMG\d+⟧',' ',t))
def canon(t):
    t=t.replace('’',"'").replace('‘',"'").replace('\u00ad','').lower()
    t=re.sub(r'[«»“”"\s()\[\];:,.]+',' ',t); return re.sub(r'\s+',' ',t).strip()
a,_=load('c24');b,_=load('c27'); A,B=plain(a),plain(b)
d=open(T+'/doc.tex',encoding='utf8').read()
d=re.sub(r'(?<!\\)%.*','',d); d=d.replace('~',' ').replace('\\,',' ').replace("\\%",'%')
d=re.sub(r'\\(emph|textbf|code|textit|allowbreak|textsuperscript)\b\{?','',d); d=d.replace('{','').replace('}','').replace('$','').replace("``",'«')
q=re.findall(r'«([^«»]{12,900})»',d)
print(len(q),'citations;',len(A),len(B))
from collections import Counter
r=Counter()
for x in q:
    segs=[canon(s) for s in re.split(r'\[\s*(?:\\ldots|\.\.\.|…|\\dots)\s*\]|\\ldots',x)]
    segs=[s for s in segs if len(s)>14]
    if not segs: continue
    ia=all(s in A for s in segs); ib=all(s in B for s in segs); r[ia,ib]+=1
    if ia!=ib: print('24' if ia else '27',re.sub(r'\s+',' ',x)[:400])
print(r)
