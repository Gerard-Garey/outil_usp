import uno,subprocess,time,os
from com.sun.star.beans import PropertyValue
from com.sun.star.sheet import TableFilterField
G=os.getcwd()+"/lo"
pr=subprocess.Popen(["soffice","--headless","--invisible","--norestore","-env:UserInstallation=file://"+G+"/prof","--accept=socket,host=127.0.0.1,port=20477;urp;"],stderr=subprocess.DEVNULL,stdout=subprocess.DEVNULL)
def p(n,v):
    x=PropertyValue(); x.Name=n; x.Value=v; return x
r=uno.getComponentContext().ServiceManager.createInstanceWithContext("com.sun.star.bridge.UnoUrlResolver",uno.getComponentContext())
for i in range(60):
    try: c=r.resolve("uno:socket,host=127.0.0.1,port=20477;urp;StarOffice.ComponentContext"); break
    except Exception: time.sleep(1)
d=c.ServiceManager.createInstanceWithContext("com.sun.star.frame.Desktop",c)
o=d.loadComponentFromURL("file://"+G+"/src.xlsx","_blank",0,(p("Hidden",True),)); s=o.Sheets.getByIndex(0)
rg=s.getCellRangeByName("A1:C11"); o.DatabaseRanges.addNewByName("db",rg.RangeAddress); b=o.DatabaseRanges.getByName("db"); b.AutoFilter=True
fd=b.getFilterDescriptor(); x=TableFilterField(); x.Field=0; x.IsNumeric=True; x.NumericValue=0.5; x.Operator=uno.Enum("com.sun.star.sheet.FilterOperator","GREATER"); fd.ContainsHeader=True; fd.setFilterFields((x,)); b.refresh()
print("filtrees:",[i+1 for i in range(11) if s.Rows.getByIndex(i).IsFiltered],"visibles:",[i+1 for i in range(11) if s.Rows.getByIndex(i).IsVisible])
o.storeToURL("file://"+G+"/f.csv",(p("FilterName","Text - txt - csv (StarCalc)"),p("FilterOptions","44,34,76,1")))
o.storeToURL("file://"+G+"/f.xlsx",(p("FilterName","Calc MS Excel 2007 XML"),)); o.close(True)
try: d.terminate()
except Exception: pass
pr.wait(30)
