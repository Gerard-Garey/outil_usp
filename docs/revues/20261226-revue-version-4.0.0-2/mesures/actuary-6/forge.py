import zipfile,re,sys
S="/tmp/claude-0/s/343136038069/scratchpad/etape7/4/lo/temoin.xlsx"
z=zipfile.ZipFile(S); P={i.filename:z.read(i) for i in z.infolist()}
ss=P["xl/sharedStrings.xml"].decode(); print(ss[:700])
def ec(nom,f):
    q=dict(P); q["xl/sharedStrings.xml"]=f(ss).encode(); assert q["xl/sharedStrings.xml"]!=ss.encode() or nom=="ref"
    with zipfile.ZipFile("x/"+nom+".xlsx","w",zipfile.ZIP_DEFLATED) as o:
        for k,v in q.items(): o.writestr(k,v)
ec("ref",lambda s:s)
def rep(a,b): return lambda s:s.replace(">"+a+"<",">"+b+"<",1)
for nom,r,l in (("lf","&#10;","\n"),("tab","&#9;","\t"),("hexlf","&#xA;","\n")):
    ec("entfin_ref_"+nom,rep("xt","xt"+r)); ec("entfin_clair_"+nom,rep("xt","xt"+l))
    ec("entmil_ref_"+nom,rep("xt","x"+r+"t")); ec("entmil_clair_"+nom,rep("xt","x"+l+"t"))
ec("entfin_ref_cr",rep("xt","xt&#13;")); ec("entfin_ref_ffef",rep("t","&#65279;t"))
