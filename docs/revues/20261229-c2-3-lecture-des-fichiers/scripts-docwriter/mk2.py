import zipfile,re,os,subprocess,sys
exec(open("../mk.py").read().split("wb(fn=\"a.xlsx\")")[0])
import openpyxl
base="lo/op_lf.xlsx"
z=zipfile.ZipFile(base); ss=z.read("xl/sharedStrings.xml").decode(); print(ss[:700])
n=0
cas={}
for code,nm in (("&#10;","10"),("&#x0A;","x0A"),("&#13;","13"),("&#9;","9"),("&#X0A;","X0Amaj"),("&#8232;","8232"),("\n","clair")):
    cas["note_"+nm]=lambda t,c=code:t.replace("a&#10;b","a"+c+"b")
    cas["xtfin_"+nm]=lambda t,c=code:t.replace(">xt<",">xt"+c+"<").replace("a&#10;b","ab")
    cas["xtcoupe_"+nm]=lambda t,c=code:t.replace(">xt<",">x"+c+"t<").replace("a&#10;b","ab")
for k,f in cas.items(): edit(base,"r_%s.xlsx"%k,"xl/sharedStrings.xml",f)
for nm,c in (("10","&#10;"),("clair","\n")):
    edit(base,"r_nb_%s.xlsx"%nm,"xl/worksheets/sheet1.xml",lambda t:t.replace("<v>104.2</v>","<v>104.2"+c+"</v>"))
    # valeur texte
for nm,c in (("10","&#10;"),("13","&#13;"),("clair","\n")):
  for p,(u,v) in {"fin":("104.2",""),"coupe":("10","4.2")}.items():
    def f(t): return re.sub(r'<c r="B2"([^>]*?) t="n"([^>]*)>.*?</c>', lambda m:'<c r="B2" t="inlineStr"><is><t>'+u+c+v+'</t></is></c>', t, count=1)
    edit(base,"r_val%s_%s.xlsx"%(p,nm),"xl/worksheets/sheet1.xml",f)
# styles altere
z0=zipfile.ZipFile("a.xlsx"); zo=zipfile.ZipFile("altsty.xlsx","w",zipfile.ZIP_STORED); [zo.writestr(n,z0.read(n)) for n in z0.namelist()]; zo.close()
d=open("altsty.xlsx","rb").read(); i=d.index(b"<styleSheet"); d=d[:i+1]+b"T"+d[i+2:]; open("altsty.xlsx","wb").write(d)
# rid inconnu
edit("vis.xlsx","rid.xlsx","xl/workbook.xml",lambda t:t.replace('r:id="rId1"','r:id="rId99"',1))
