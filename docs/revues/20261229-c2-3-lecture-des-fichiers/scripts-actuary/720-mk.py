import openpyxl,zipfile,re,sys
def mk(f,state,first=904.2):
    wb=openpyxl.Workbook(); a=wb.active; a.title="Ancien"; b=wb.create_sheet("Donnees")
    for s,v in((a,first),(b,104.2)):
        s.append(["t","xt","yt"])
        for i in range(8): s.append([i+1,v+i,60+i*1.5])
    wb.active=1; wb.save("t.xlsx")
    zi=zipfile.ZipFile("t.xlsx"); zo=zipfile.ZipFile(f,"w",zipfile.ZIP_DEFLATED)
    for n in zi.namelist():
        d=zi.read(n)
        if n=="xl/workbook.xml":
            s=d.decode(); s=re.sub(r' state="[^"]*"','',s)
            s=s.replace('name="Ancien"','name="Ancien"'+(f' state="{state}"' if state is not None else ''))
            d=s.encode()
        zo.writestr(n,d)
    zo.close()
for n,s in dict(hidden="hidden",vh="veryHidden",Hid="Hidden",vide="",vis="visible",absent=None).items(): mk(n+".xlsx",s)
