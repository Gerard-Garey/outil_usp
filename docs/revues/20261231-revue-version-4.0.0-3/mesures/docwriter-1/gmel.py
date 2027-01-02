import csv,xlsxwriter,zipfile,re,sys
R=sys.argv[1]; s=list(csv.reader(open(R+"/tests/donnees/donnees_ln.csv")))
w=xlsxwriter.Workbook("t0.xlsx"); h=w.add_worksheet()
for i,r in enumerate([s[0]]+[[float(x) for x in r] for r in s[1:]]): h.write_row(i,0,r)
h.write(0,3,"aide"); h.write_formula("D9","=17.37*1"); h.write_formula("C9","=100+D9"); w.close()
with zipfile.ZipFile("t0.xlsx") as a, zipfile.ZipFile("f/melange2.xlsx","w") as q:
    for n in a.namelist():
        d=a.read(n)
        if n.endswith("sheet1.xml"):
            d,k=re.subn(rb'(<c r="C9"[^>]*><f>[^<]*</f>)<v>0</v>',rb'\1',d); assert k==1; print(re.findall(rb'<row r="9".*?</row>',d))
        q.writestr(n,d)
with zipfile.ZipFile("t0.xlsx") as a: print(re.findall(rb'<calcPr[^>]*>',a.read("xl/workbook.xml")))
