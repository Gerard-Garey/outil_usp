import uno,sys,os,glob,time,subprocess
from com.sun.star.beans import PropertyValue as P
def p(n,v): x=P(); x.Name=n; x.Value=v; return x
pr=subprocess.Popen(["soffice","--headless","--norestore","-env:UserInstallation=file:///tmp/claude-0/s/133555905580/scratchpad/act1/prof","--accept=socket,host=localhost,port=2912;urp;"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
lc=uno.getComponentContext(); r=lc.ServiceManager.createInstanceWithContext("com.sun.star.bridge.UnoUrlResolver",lc)
for _ in range(60):
    try: c=r.resolve("uno:socket,host=localhost,port=2912;urp;StarOffice.ComponentContext"); break
    except Exception: time.sleep(0.5)
d=c.ServiceManager.createInstanceWithContext("com.sun.star.frame.Desktop",c)
G=os.getcwd()
for f in sorted(glob.glob("gen/*.xlsx")):
    n=os.path.basename(f)[:-5]
    try:
        o=d.loadComponentFromURL("file://"+G+"/"+f,"_blank",0,(p("Hidden",True),))
        s=o.Sheets.getByIndex(0); cu=s.createCursor(); cu.gotoEndOfUsedArea(False); R,C=cu.RangeAddress.EndRow,cu.RangeAddress.EndColumn
        hr=[i+1 for i in range(max(R+1,10)) if not s.Rows.getByIndex(i).IsVisible or s.Rows.getByIndex(i).Height==0]
        hc=["ABCDEFGHIJKLMNOP"[j] for j in range(max(C+1,5)) if not s.Columns.getByIndex(j).IsVisible or s.Columns.getByIndex(j).Width==0]
        print(f"{n:26s} lignes masquees {hr} colonnes {hc}")
        if n in("L01_h1","C02_y_h1","L06_plan","L13_zero","T01_j67","L00_temoin"):
            o.storeToURL("file://"+G+"/lo/"+n+".xlsx",(p("FilterName","Calc MS Excel 2007 XML"),))
            for t,opt in (("defaut","44,34,76,1"),("affiche","44,34,76,1,,0,false,true,false"),("nonaffiche","44,34,76,1,,0,false,false,false")):
                o.storeToURL("file://"+G+"/csv/"+n+"_"+t+".csv",(p("FilterName","Text - txt - csv (StarCalc)"),p("FilterOptions",opt)))
        o.close(True)
    except Exception as e: print(f"{n:26s} ECHEC {type(e).__name__} {str(e)[:80]}")
# feuille filtree dans LO, plan replie, lignes de hauteur 0
from com.sun.star.sheet import TableFilterField
from com.sun.star.table import CellRangeAddress
import uno as U
def neuf(n,faire):
    o=d.loadComponentFromURL("file://"+G+"/gen/L00b_temoin_anc.xlsx","_blank",0,(p("Hidden",True),)); s=o.Sheets.getByIndex(0); faire(o,s)
    o.storeToURL("file://"+G+"/lo/"+n+".xlsx",(p("FilterName","Calc MS Excel 2007 XML"),))
    o.storeToURL("file://"+G+"/csv/"+n+".csv",(p("FilterName","Text - txt - csv (StarCalc)"),p("FilterOptions","44,34,76,1,,0,false,true,false"))); o.close(True)
def filtre(o,s):
    rg=s.getCellRangeByName("A1:C11"); a=rg.RangeAddress
    o.DatabaseRanges.addNewByName("db",a); b=o.DatabaseRanges.getByName("db"); b.AutoFilter=True
    fd=b.getFilterDescriptor(); x=TableFilterField(); x.Field=0; x.IsNumeric=True; x.NumericValue=0.5; x.Operator=U.Enum("com.sun.star.sheet.FilterOperator","GREATER")
    fd.ContainsHeader=True; fd.setFilterFields((x,)); b.refresh()
def plan(o,s):
    a=s.getCellRangeByName("A2:A3").RangeAddress; s.group(a,U.Enum("com.sun.star.table.TableOrientation","ROWS")); s.hideDetail(a)
def ht0(o,s): s.Rows.getByIndex(1).Height=0
def col(o,s): s.Columns.getByIndex(2).IsVisible=False
def colw0(o,s): s.Columns.getByIndex(2).Width=0
for n,f in (("LO_filtre",filtre),("LO_plan",plan),("LO_hauteur0",ht0),("LO_col",col),("LO_colw0",colw0)):
    try: neuf(n,f); print(n,"ecrit")
    except Exception as e: print(n,"ECHEC",type(e).__name__,str(e)[:200])
try: d.terminate()
except Exception: pass
pr.wait(20)
