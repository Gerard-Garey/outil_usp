import uno,subprocess,time,sys
from com.sun.star.beans import PropertyValue
D='/tmp/claude-0/s/384839443229/scratchpad/actuary721'
p=subprocess.Popen(['soffice','--headless','--norestore','--accept=socket,host=localhost,port=2721;urp;'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
ctx=uno.getComponentContext();r=ctx.ServiceManager.createInstanceWithContext('com.sun.star.bridge.UnoUrlResolver',ctx)
for _ in range(60):
  try: c=r.resolve('uno:socket,host=localhost,port=2721;urp;StarOffice.ComponentContext');break
  except Exception: time.sleep(.5)
desk=c.ServiceManager.createInstanceWithContext('com.sun.star.frame.Desktop',c)
def pv(n,v):
  x=PropertyValue();x.Name=n;x.Value=v;return x
doc=desk.loadComponentFromURL('file://'+D+'/x/xwr_cr.xlsx','_blank',0,(pv('Hidden',True),))
sh=doc.Sheets.getByIndex(0);cell=sh.getCellRangeByName('D2');print(ascii(cell.String))
for m in ('\\r','\\x0D','\\x{000D}','\\n','[:cntrl:]','[[:cntrl:]]','\\p{Cc}'):
  s=sh.createSearchDescriptor();s.SearchRegularExpression=True;s.SearchString=m
  f=sh.findAll(s);print(m,f.RangeAddressesAsString if f else None)
def save(n): doc.storeToURL('file://'+D+'/out/'+n,(pv('FilterName','Calc MS Excel 2007 XML'),))
s=sh.createReplaceDescriptor();s.SearchRegularExpression=True;s.SearchString='\\r';s.ReplaceString=' ';print('remplaces',sh.replaceAll(s),ascii(cell.String));save('rempl.xlsx')
cell.String='';cell.String='deux\nlignes';save('ressaisi.xlsx')
doc.close(True);
try: desk.terminate()
except Exception: pass
p.wait(20)
