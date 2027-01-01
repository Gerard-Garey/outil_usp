import tarfile,glob,re,html
for f in sorted(glob.glob('jorf/*.tar.gz')):
    n=0;h=[];ca=0;s2=0
    with tarfile.open(f,'r|gz') as T:
        for m in T:
            if not m.isfile(): continue
            n+=1; b=T.extractfile(m).read()
            if not m.name.endswith('.xml'): continue
            t=html.unescape(re.sub(r'<[^>]+>',' ',b.decode('utf8','replace')))
            a=bool(re.search(r'(?i)code des assurances',t)); ca+=a; s2+=bool(re.search(r'2009/138/CE|2015/35\b',t))
            if re.search(r'\b(352-5|356-19)\b',t): h.append((m.name[-45:],a,re.search(r'.{80}\b(352-5|356-19)\b.{60}',re.sub(r'\s+',' ',t))))
    print(f[5:],n,'code des assurances:',ca,'solva2:',s2,'352-5/356-19:',[(x[0],x[1],x[2] and x[2][0]) for x in h])
