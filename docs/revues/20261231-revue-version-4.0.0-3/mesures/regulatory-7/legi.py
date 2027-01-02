import tarfile,re,sys,hashlib
ids=[b'LEGIARTI000030564441',b'LEGIARTI000036332133',b'LEGIARTI000030582072']
CA=b'LEGITEXT000006073984'
num=re.compile(rb'<NUM>\s*(R\*?\s?\.?\s?35[26]-(?:5|19))\s*</NUM>')
def scan(f,save=None):
    n=art=0;hid=[];hnum=[];hom=0;sup=[];autres=[]
    with tarfile.open(f,'r|gz') as T:
        for m in T:
            if not m.isfile(): continue
            n+=1; nm=m.name.encode()
            b=T.extractfile(m).read()
            base=m.name.rsplit('/',1)[-1]
            ca=CA in b or CA in nm
            if base.startswith('LEGIARTI') and ca: art+=1
            w=[i.decode() for i in ids if i in b or i in nm]
            if 'suppression' in base: sup.append((base,len(b),w))
            elif w: hid.append((base,w))
            r=num.search(b)
            if r and r[1] in (b'R352-5',b'R356-19'):
                if ca: hnum.append((base,r[1].decode()))
                else: hom+=1
            if save and base[:20].encode() in ids and base.startswith('LEGIARTI'):
                open('legi_stock_'+base,'wb').write(b)
    print(f.split('/')[-1],'entrees',n,'art.CA',art,'ids',hid,'NUM',hnum,'homonymes',hom,'suppr',[(a,c) for a,b,c in sup if c] or len(sup),flush=True)
for f in sys.argv[1:]:
    scan(f, 'Freemium' in f)
