import tarfile,re
ids=('LEGIARTI000030564441','LEGIARTI000036332133','LEGIARTI000030582072'); CA=b'LEGITEXT000006073984'
n=0
with tarfile.open('stock/stock.tar.gz','r|gz') as T:
    for m in T:
        n+=1
        if not m.isfile(): continue
        base=m.name.rsplit('/',1)[-1]
        if not base.startswith('LEGIARTI'): continue
        if CA.decode() not in m.name and base[:20] not in ids:
            continue
        b=T.extractfile(m).read(); r=re.search(rb'<NUM>(R352-5|R356-19)</NUM>',b)
        if r or base[:20] in ids:
            open('stock/'+base,'wb').write(b); print(base,r and r[1],CA in b or CA.decode() in m.name,m.name,flush=True)
print('entrees',n)
