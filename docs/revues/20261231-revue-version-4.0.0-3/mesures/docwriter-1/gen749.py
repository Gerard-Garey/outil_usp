import csv,xlsxwriter,openpyxl,sys,zipfile,re,os
R=sys.argv[1]; O=sys.argv[2]
s=list(csv.reader(open(R+"/tests/donnees/donnees_ln.csv"))); num=[[float(x) for x in r] for r in s[1:]]
def xw(n,faire,rows=None):
    w=xlsxwriter.Workbook(f"{O}/{n}.xlsx"); h=w.add_worksheet("Donnees")
    for i,r in enumerate(rows or [s[0]]+num): h.write_row(i,0,r)
    faire(h); w.close()
xw("xw_width0",lambda h:h.set_column(2,2,0))
xw("xw_zero",lambda h:(h.set_default_row(hide_unused_rows=True),h.set_column("D:XFD",None,None,{"hidden":True})))
# valeurs invisibles : ht 0.75 dans gen.py ; largeur 0.1, police blanche, format ;;;
w=xlsxwriter.Workbook(f"{O}/invisible.xlsx"); h=w.add_worksheet("Donnees")
b=w.add_format({'font_color':'white'}); v=w.add_format({'num_format':';;;'})
for i,r in enumerate([["t","xt","yt"],[-1,95,85],[0,99,60]]+num): h.write_row(i,0,r,b if i==1 else v if i==2 else None)
h.set_column(1,1,0.1); w.close()
# #764 openpyxl (OPENPYXL_LXML selon l'environnement), derniere annee en formules
t=list(csv.reader(open(R+"/tests/donnees/triangle_mw.csv"))); z=list(csv.reader(open(R+"/tests/donnees/triangle_mw_trapeze.csv")))
conv=lambda l:[[float(x) if x not in("","NA") else None for x in r] for r in l[1:]]
def op(n,l,maj,suf):
    wb=openpyxl.Workbook(); ws=wb.active; ws.append(l[0])
    for r in conv(l): ws.append(r)
    for k,x in maj.items(): ws[k]=x
    wb.save(f"{O}/{n}_{suf}.xlsx")
suf="lxml" if openpyxl.LXML else "sanslxml"
op("f_an",s,{'A9':'=A8+1','B9':'=131.22*1','C9':'=117.37*1'},suf)
op("f_note",s,{'D1':'note','D2':'=C2/B2'},suf)
op("f_tricol",t,{'I1':'="j7"','I2':f'={t[1][8]}*1'},suf)
op("f_trap",z,{'A9':f'={z[8][0]}*1','B9':f'={z[8][1]}*1'},suf)
# XlsxWriter : 0
def xf(n,maj):
    w=xlsxwriter.Workbook(f"{O}/{n}.xlsx"); h=w.add_worksheet()
    for i,r in enumerate([s[0]]+num): h.write_row(i,0,r)
    for k,x in maj.items(): h.write_formula(k,x) if x.startswith('=') else h.write(k,x)
    w.close()
xf("xw_montant",{'C9':'=117.37*1'}); xf("xw_note",{'D1':'note','D2':'=C2/B2'}); xf("xw_annee",{'A9':'=A8+1'})
xf("m0",{'C8':'=78.89*1','C9':f'=C8*{117.37/78.89!r}'})
with zipfile.ZipFile(f"{O}/m0.xlsx") as a, zipfile.ZipFile(f"{O}/melange.xlsx","w") as q:
    for n in a.namelist():
        d=a.read(n)
        if n.endswith("sheet1.xml"): d,k=re.subn(rb'(<c r="C9"[^>]*><f>[^<]*</f>)<v>0</v>',rb'\1',d); assert k==1
        q.writestr(n,d)
os.remove(f"{O}/m0.xlsx")
# formule matricielle forgee : A9:C9 portee par A9 (avec resultat), B9 et C9 absentes ; et derniere ligne sans valeur, matrice A2:C9 portee par A2
