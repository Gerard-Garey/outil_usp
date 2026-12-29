import openpyxl, zipfile, csv, shutil, subprocess, os, re, lxml
rows=[ [x if i==0 else float(x) for x in r] for i,r in enumerate(csv.reader(open('/tmp/claude-0/s/384839443229/scratchpad/regen/tests/donnees/donnees_ln.csv')))]
def wb(note=None, title=None, state=None, order=("D",), fn="a.xlsx", bad=False):
    w=openpyxl.Workbook(); w.remove(w.active)
    for nm in order:
        s=w.create_sheet(nm)
        for i,r in enumerate(rows):
            r=list(r)
            if nm=="Ancien" and i==1: r[1]=904.2
            if note is not None: r.append("note" if i==0 else (note if i==1 else "x"))
            s.append(r)
    if state: w[order[0]].sheet_state=state; w.active=1
    w.save(fn)
def edit(src,dst,part,f):
    zi=zipfile.ZipFile(src); zo=zipfile.ZipFile(dst,"w",zipfile.ZIP_DEFLATED)
    for n in zi.namelist():
        b=zi.read(n); zo.writestr(n, f(b.decode()).encode() if n==part else b)
    zo.close()
wb(fn="a.xlsx")
wb(order=("Ancien","Donnees"),fn="vis.xlsx"); wb(order=("Ancien","Donnees"),state="hidden",fn="hid.xlsx"); wb(order=("Ancien","Donnees"),state="veryHidden",fn="vhid.xlsx")
wb(order=("Donnees","Ancien"),fn="two.xlsx")
w=openpyxl.load_workbook("two.xlsx"); w["Ancien"].sheet_state="hidden"; w.save("hid2.xlsx")
edit("hid.xlsx","Hid.xlsx_","xl/workbook.xml",lambda t:t.replace('state="hidden"','state="Hidden"')); os.replace("Hid.xlsx_","capH.xlsx")
edit("vis.xlsx","rep.xlsx","xl/workbook.xml",lambda t:re.sub(r'state="visible"','state="visible" state="visible"',t,1))
edit("vis.xlsx","pre.xlsx","xl/workbook.xml",lambda t:re.sub(r'state="visible"','x:state="hidden"',t,1))
print(zipfile.ZipFile("vis.xlsx").read("xl/workbook.xml").decode()[:900])
print(zipfile.ZipFile("vis.xlsx").read("xl/_rels/workbook.xml.rels").decode())
# relations
def first(t,new):
    return t.replace("<Relationship ",new,1)
for k,new in {"X":"<RelationshipX ","tab":"<Relationship\t","coup":"<Relation\nship\t","coup2":"<Relation\nship ","lf":"<Relationship\n"}.items():
    edit("vis.xlsx","rel_%s.xlsx"%k,"xl/_rels/workbook.xml.rels",lambda t:first(t,new))
# doublon
import warnings; warnings.simplefilter("ignore")
def dup(name2,fn):
    shutil.copy("a.xlsx",fn); z=zipfile.ZipFile(fn,"a",zipfile.ZIP_DEFLATED); b=zipfile.ZipFile("a.xlsx").read("xl/worksheets/sheet1.xml").replace(b"104.2",b"904.2"); z.writestr(name2,b); z.close()
dup("xl/worksheets/sheet1.xml","dup.xlsx"); dup("xl/worksheets/Sheet1.xml","dupc.xlsx")
shutil.copy("a.xlsx","dup3.xlsx"); z=zipfile.ZipFile("dup3.xlsx","a"); z.writestr("autre/workbook.xml","<x/>"); z.close()
# stockage simple puis octet change
zi=zipfile.ZipFile("a.xlsx")
def stored(fn,part=None,a=None,b=None):
    zo=zipfile.ZipFile(fn,"w",zipfile.ZIP_STORED)
    for n in zi.namelist(): zo.writestr(n,zi.read(n))
    zo.close()
    if a: 
        d=open(fn,"rb").read(); assert a in d; d=d.replace(a,b,1); open(fn,"wb").write(d)
stored("st.xlsx"); stored("alt.xlsx",None,b"104.2",b"904.2"); 
sty=zi.read("xl/styles.xml")[60:75]; stored("altsty.xlsx",None,sty,b"Q"+sty[1:])
d=open("a.xlsx","rb").read(); open("trunc.xlsx","wb").write(d[:len(d)//2]); open("txt.xlsx","wb").write(b"pas une archive")
# references : openpyxl avec lxml, LibreOffice
for k,s in {"lf":"a\nb","tab":"a\tb","cr":"a\rb","crlf":"a\r\nb"}.items(): wb(note=s,fn="op_%s.xlsx"%k)
print(openpyxl.LXML, openpyxl.xml.functions.tostring.__module__)
os.makedirs("lo",exist_ok=True)
subprocess.run(["soffice","--headless","--convert-to","ods","--outdir","ods"]+["op_%s.xlsx"%k for k in("lf","tab","cr","crlf")],capture_output=True)
subprocess.run(["soffice","--headless","--convert-to","xlsx:Calc MS Excel 2007 XML","--outdir","lo"]+["op_%s.xlsx"%k for k in("lf","tab","cr","crlf")]+["a.xlsx","hid.xlsx","two.xlsx"],capture_output=True)
for d in(".","lo"):
  for k in("lf","tab","cr","crlf"):
    f=d+"/op_%s.xlsx"%k; z=zipfile.ZipFile(f)
    t="".join(z.read(n).decode() for n in z.namelist() if n.endswith("sharedStrings.xml") or "sheet1.xml" in n)
    print(f, re.findall(r'<t[^>]*>a[^<]*b</t>',t).__repr__())
