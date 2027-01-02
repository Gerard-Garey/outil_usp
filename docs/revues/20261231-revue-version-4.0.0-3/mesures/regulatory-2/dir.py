import re,html,difflib
def T(f):
    s=open(f,encoding='utf-8').read(); s=re.sub(r'<(style|script).*?</\1>','',s,flags=re.S); s=html.unescape(re.sub(r'<[^>]+>',' ',s)); return re.sub(r'\s+',' ',s)
a,b=T('02009L0138-20250117.fr'),T('02009L0138-20270130.fr'); print(len(a),len(b))
def art(t,n,nx):
    c=[]
    for m in re.finditer(r'Article %s (?=[A-ZÉÀ])'%n,t):
        x=t[m.start():]; j=re.search(r'Article %s (?=[A-ZÉÀ])'%nx,x[10:]); c.append(x[:10+j.start()] if j else x[:3000])
    return max(c,key=len) if c else None
for n,nx in (('101','102'),('104','105'),('109 bis','110'),('110','111'),('111','112')):
    x,y=art(a,n,nx),art(b,n,nx)
    if x is None or y is None: print(n,'absent'); continue
    N=lambda s: re.sub(r'▼\w+|►\w+|◄|\s+',' ',s).replace('’',"'").split()
    d=[o for o in difflib.SequenceMatcher(None,N(x),N(y),autojunk=False).get_opcodes() if o[0]!='equal']
    print('art',n,len(x),len(y),'identiques' if x==y else 'differences %d'%len(d)); 
    for o in d[:3]: print('   ',o[0],' '.join(N(x)[o[1]:o[2]])[:150],'|',' '.join(N(y)[o[3]:o[4]])[:200])
i=art(b,'104','105'); print(i[i.find('7.'):][:1500]); k=art(b,'109 bis','110'); print(k[-2600:]); print(art(b,'110','111')[:900])
