import tarfile,glob,re,html
seen=set()
for f in sorted(glob.glob('jorf/*.tar.gz')):
    with tarfile.open(f,'r|gz') as T:
        for m in T:
            if not m.name.endswith('.xml'): continue
            b=T.extractfile(m).read().decode('utf8','replace'); t=re.sub(r'\s+',' ',html.unescape(re.sub(r'<[^>]+>',' ',b)))
            d=re.search(r'date_publi="([\d-]+)"',b) or re.search(r'<DATE_PUBLI>([\d-]+)',b); d=d[1] if d else '?'
            if d<'2026-11-01' and d!='?': continue
            k=[]
            if re.search(r'2025/2\b|2009/138/CE|2015/35\b|2026/269|solvabilit[ée] (II|2)\b',t,re.I): k.append('SII')
            if re.search(r'code des assurances',t,re.I) and re.search(r'\bR\. ?35\d',t): k.append('R35x')
            if k and m.name not in seen:
                seen.add(m.name); ti=re.search(r'<TITRE(?:FULL|_TXT[^>]*)?>([^<]{5,250})',b)
                print(f[10:25],m.name[-28:],d,k,(ti[1] if ti else t[:200]))
