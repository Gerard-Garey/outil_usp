import zipfile
exec(open("mk.py").read())
import os; os.makedirs("y",exist_ok=True)
def alt(src,dst,f):
    a=zipfile.ZipFile(src); b=zipfile.ZipFile(dst,"w",zipfile.ZIP_DEFLATED)
    for n in a.namelist():
        d=a.read(n)
        if n=="xl/worksheets/sheet1.xml":
            e=f(d.decode()); assert e!=d.decode(); d=e.encode()
        b.writestr(n,d)
    b.close()
alt("x/sain.xlsx","y/ht0c.xlsx",lambda s:s.replace('<row r="2"','<row r="2" ht="0" customHeight="1"'))
alt("x/sain.xlsx","y/ht0nc.xlsx",lambda s:s.replace('<row r="2"','<row r="2" ht="0"'))
alt("x/sain.xlsx","y/w0.xlsx",lambda s:s.replace('<sheetData>','<cols><col min="3" max="3" width="0" customWidth="1"/></cols><sheetData>'))
alt("x/sain.xlsx","y/w0nc.xlsx",lambda s:s.replace('<sheetData>','<cols><col min="3" max="3" width="0"/></cols><sheetData>'))
alt("x/sain.xlsx","y/collapsed.xlsx",lambda s:s.replace('<row r="2"','<row r="2" outlineLevel="1"').replace('<row r="3"','<row r="3" collapsed="1"'))
alt("x/sain.xlsx","y/coltout.xlsx",lambda s:s.replace('<sheetData>','<cols><col min="5" max="16384" hidden="1" width="9"/></cols><sheetData>'))
w,s=wb(); s.auto_filter.ref="A1:D11"; s.auto_filter.add_filter_column(0,[str(k) for k in range(3,11)]); s.row_dimensions[2].hidden=True; s.row_dimensions[3].hidden=True; w.save("y/filtre.xlsx")
