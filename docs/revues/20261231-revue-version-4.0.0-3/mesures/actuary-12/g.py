import uno,subprocess,time,os
from com.sun.star.beans import PropertyValue
from com.sun.star.sheet import TableFilterField
G=os.getcwd()+"/lo"
pr=subprocess.Popen(["soffice","--headless","--invisible","--norestore","-env:UserInstallation=file://"+G+"/prof","--accept=socket,host=127.0.0.1,port=20478;urp;"],stderr=subprocess.DEVNULL,stdout=subprocess.DEVNULL)
def p(n,v):
    x=PropertyValue(); x.Name=n; x.Value=v; return x
r=uno.getComponentContext().ServiceManager.createInstanceWithContext("com.sun.star.bridge.UnoUrlResolver",uno.getComponentContext())
for i in range(60):
    try: c=r.resolve("uno:socket,host=127.0.0.1,port=20478;urp;StarOffice.ComponentContext"); break
    except Exception: time.sleep(1)
d=c.ServiceManager.createInstanceWithContext("com.sun.star.frame.Desktop",c)
o=d.loadComponentFromURL("file://"+G+"/src.xlsx","_blank",0,(p("Hidden",True),)); s=o.Sheets.getByIndex(0)
s.Columns.getByIndex(2).IsVisible=False

o.storeToURL("file://"+G+"/g.csv",(p("FilterName","Text - txt - csv (StarCalc)"),p("FilterOptions","44,34,76,1")))
o.storeToURL("file://"+G+"/g.xlsx",(p("FilterName","Calc MS Excel 2007 XML"),)); o.close(True)
try: d.terminate()
except Exception: pass
pr.wait(30)
