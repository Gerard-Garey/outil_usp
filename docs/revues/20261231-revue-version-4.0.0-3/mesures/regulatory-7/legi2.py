import tarfile,re,sys,collections
CA=b'LEGITEXT000006073984'; tot=collections.Counter(); voisins={}
for f in sys.argv[1:]:
    s=0;h=0
    with tarfile.open(f,'r|gz') as T:
        for m in T:
            if not m.isfile(): continue
            b=T.extractfile(m).read(); ca=CA in b or CA in m.name.encode()
            if re.search(rb'(?<![\d\w])R352-5(?!\d)|(?<![\d\w])R356-19(?!\d)',b):
                if ca: s+=1; print('CA',f[-27:],m.name[-32:])
                else: h+=1
            if ca:
                n=re.search(rb'<NUM>(R\*?35[26]-\d+(?:-\d+)?)</NUM>',b)
                if n: voisins[n[1].decode()]=f[-27:]
    tot['ca']+=s; tot['hom_fichiers']+=h; tot['hom_archives']+=h>0
print(dict(tot)); print('articles R352/R356 du code des assurances touches:',voisins)
