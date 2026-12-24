import sys;sys.path.insert(0,sys.argv[1])
from seg import *
a,ia=load('c24');b,ib=load('c27')
A,B=seg(a),seg(b)
import json
def norm(l,im,mark,img=True):
    r=[]
    for c,t in l:
        if not mark and re.fullmatch(r'[▼►◄]?\s*[BMC]\d*(?: ?◄)?',t.strip()) and t.strip()[0] in '▼►◄': continue
        if not mark: t=re.sub(r'\s*(►[MC]\d+|◄)\s*',' ',t).strip()
        t=re.sub(r'⟦IMG(\d+)⟧',lambda m:'⟦'+(hashlib.sha256(im[int(m[1])][1]).hexdigest()[:12] if img else 'IMG')+'⟧',t)
        r.append(t)
    return r
def show(k):
    x,y=norm(A.get(k,[]),ia,True),norm(B.get(k,[]),ib,True)
    print('#####',k,len(x),len(y),sum(map(len,x)),sum(map(len,y)))
    for l in difflib.unified_diff(x,y,lineterm='',n=0): print(l[:1500])
for k in sys.argv[2:]:
    for q in dict.fromkeys(list(A)+list(B)):
        if re.fullmatch(k,q): show(q)
