import tarfile,glob,re,html,collections
c=collections.Counter();r=[]
for f in sorted(glob.glob('jorf/*.tar.gz')):
    with tarfile.open(f,'r|gz') as T:
        for m in T:
            if not m.name.endswith('.xml'): continue
            b=T.extractfile(m).read().decode('utf8','replace')
            ds=re.findall(r'(?i)date_publi[^\d]{1,4}(\d{4}-\d\d-\d\d)|<DATE_DEBUT>(\d{4}-\d\d-\d\d)',b); d=max([x or y for x,y in ds if (x or y)<'2990'] or ['?'])
            rec=d>='2026-12-15' ; c[('recent' if rec else 'ancien' if d!='?' else '?')]+=1
            t=re.sub(r'\s+',' ',html.unescape(re.sub(r'<[^>]+>',' ',b)))
            if (rec or d=='?') and re.search('code des assurances',t,re.I):
                c['recent CA']+=1
                x=re.findall(r'\bR\. ?35\d-\d+',t); s=re.search(r'solvabilit[ée] (II|2)\b|2009/138|2025/2\b',t,re.I)
                ti=re.search(r'<TITREFULL>([^<]+)|<TITRE_TXT[^>]*>([^<]+)',b)
                r.append((d,m.name[-28:],bool(s),x[:8],(ti and (ti[1] or ti[2]) or t[:160])[:200]))
print(c); print(len(set(x[1] for x in r)))
for x in sorted(set(map(str,r))): 
    if "True" in x or "'R." in x: print(x)
print('--- titres'); print('\n'.join(sorted({x[4] for x in r})[:60]))
