import re,html,sys,difflib,hashlib
def blocs(f):
    s=open(f,encoding='utf8').read()
    s=re.sub(r'(?s)<!--.*?-->','',s); s=re.sub(r'(?s)<(head|style|script)\b.*?</\1>','',s)
    s=re.sub(r'(?i)</?(p|div|tr|td|table|li|hr|br|h\d)\b[^>]*>','\n',s)
    s=re.sub(r'<img[^>]*src="([^"]*)"[^>]*>',lambda m:' [IMG %s] '%hashlib.md5(m[1].encode()).hexdigest(),s)
    t=html.unescape(re.sub(r'<[^>]+>','',s)).replace('\xa0',' ')
    return [x for x in (re.sub(r'\s+',' ',l).strip() for l in t.split('\n')) if x]
def art(b,n):
    i=[k for k,x in enumerate(b) if re.fullmatch(r'(▼\S+ )?Article %s'%n,x)]
    out=[]
    for k in i:
        j=k+1
        while j<len(b) and not re.match(r'(Article \d+|ANNEXE|CHAPITRE|SECTION|Sous-section|TITRE)\b',b[j],0) : j+=1
        out.append([x for x in b[k:j] if not re.match(r'^[▼►]\S*$',x)])
    return out
if sys.argv[1]=='full':
    a,b=blocs(sys.argv[2]),blocs(sys.argv[3]); print(len(a),len(b))
    d=[l for l in difflib.unified_diff(a,b,lineterm='',n=0)]; print(len(d)); print('\n'.join(x[:300] for x in d[:60]))
else:
    a,b=blocs(sys.argv[2]),blocs(sys.argv[3])
    for n in sys.argv[4:]:
        A,B=art(a,n),art(b,n); print(n,len(A),len(B),[len(' '.join(x)) for x in A],[len(' '.join(x)) for x in B],'IDENTIQUE' if A==B and A else 'DIFF/ABSENT')
        if A!=B:
            for l in difflib.unified_diff(sum(A,[]),sum(B,[]),lineterm='',n=0): print('  ',l[:400])
