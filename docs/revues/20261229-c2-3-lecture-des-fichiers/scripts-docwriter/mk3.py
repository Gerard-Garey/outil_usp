import openpyxl,zipfile,re,subprocess,csv
w=openpyxl.Workbook(); s=w.active
for i,r in enumerate(csv.reader(open('/tmp/claude-0/s/384839443229/scratchpad/regen/tests/donnees/donnees_ln.csv'))):
    s.append([x if i==0 else float(x) for x in r]+(["note"] if i==0 else ["x"]))
s["D2"]='="a"&CHAR(10)&"b"'; w.save("fo10.xlsx"); s["D2"]='="a"&CHAR(13)&"b"'; w.save("fo13.xlsx")
for n in ("triangle_mw","triangle_mw_trapeze"):
    w=openpyxl.Workbook(); s=w.active
    for i,r in enumerate(csv.reader(open('/tmp/claude-0/s/384839443229/scratchpad/regen/tests/donnees/%s.csv'%n))): s.append([x if i==0 else (float(x) if x else None) for x in r])
    w.save(n+".xlsx")
subprocess.run(["soffice","--headless","--convert-to","xlsx:Calc MS Excel 2007 XML","--outdir","lo","fo10.xlsx","fo13.xlsx","triangle_mw.xlsx","triangle_mw_trapeze.xlsx","capH.xlsx","r_note_13.xlsx"],capture_output=True)
for f in("fo10","fo13"): print(re.findall(r'<c r="D2".*?</c>',zipfile.ZipFile("lo/%s.xlsx"%f).read("xl/worksheets/sheet1.xml").decode(),re.S))
print(re.findall(r'<sheet .*?>',zipfile.ZipFile("lo/capH.xlsx").read("xl/workbook.xml").decode()))
