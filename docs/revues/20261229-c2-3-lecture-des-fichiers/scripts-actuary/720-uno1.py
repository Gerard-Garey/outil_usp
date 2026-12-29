import subprocess,time,os
try: import uno
except ImportError:
    import sys; sys.path.append('/usr/lib/python3/dist-packages'); import uno
from com.sun.star.beans import PropertyValue
p=subprocess.Popen(["soffice","--headless","--accept=socket,host=localhost,port=2099;urp;","--norestore"])
r=uno.getComponentContext().ServiceManager.createInstance("com.sun.star.bridge.UnoUrlResolver")
for i in range(40):
    try: c=r.resolve("uno:socket,host=localhost,port=2099;urp;StarOffice.ComponentContext"); break
    except Exception: time.sleep(.5)
d=c.ServiceManager.createInstanceWithContext("com.sun.star.frame.Desktop",c)
def pv(n,v): x=PropertyValue(); x.Name=n; x.Value=v; return x
u=lambda f:"file://"+os.path.abspath(f)
def go(src,out,act):
    doc=d.loadComponentFromURL(u(src),"_blank",0,(pv("Hidden",True),)); s=doc.Sheets; act(s,doc)
    print(out,[(n,s.getByName(n).IsVisible) for n in s.ElementNames],flush=True)
    doc.storeToURL(u(out),(pv("FilterName","Calc MS Excel 2007 XML"),)); doc.close(True)
go("hidden.xlsx","lo_tel_quel.xlsx",lambda s,x:None)
go("Hid.xlsx","lo_Hid_reenregistre.xlsx",lambda s,x:None)
go("vis.xlsx","lo_vis.xlsx",lambda s,x:None)
go("hidden.xlsx","lo_place_premier.xlsx",lambda s,x:s.moveByName("Donnees",0))
go("hidden.xlsx","lo_supprime.xlsx",lambda s,x:s.removeByName("Ancien"))
go("hidden.xlsx","lo_affiche.xlsx",lambda s,x:setattr(s.getByName("Ancien"),"IsVisible",True))
try: d.terminate()
except Exception: pass
