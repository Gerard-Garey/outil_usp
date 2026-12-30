exec(open('g.py').read().split("mk('deux.xlsx'")[0])
R_='xl/_rels/workbook.xml.rels'
mk('mbase.xlsx',[('Ancien','visible',bad,None),('Donnees','visible',V,None)])
for k,t in (('tab','<Relationship\t'),('lf','<Relationship\n'),('X','<RelationshipX '),('coupe','<Relation\nship\t')):
  mod('mbase.xlsx','rel_%s.xlsx'%k,R_,lambda s:s.replace('<Relationship ',t,1))
mk('hvide.xlsx',[('D','visible',V,'n')]); mod('hvide.xlsx','xtlf.xlsx','xl/worksheets/sheet1.xml',lambda s:s.replace('<t>xt</t>','<t>xt&#x0A;</t>'))
mod('hvide.xlsx','xtcoupe.xlsx','xl/worksheets/sheet1.xml',lambda s:s.replace('<t>xt</t>','<t>x&#10;t</t>'))
mod('hvide.xlsx','sty.xlsx','xl/styles.xml',lambda s:s.replace('<fonts','<fontz',1))
# octet change dans la feuille (stocke), CRC inchange
b=zipfile.ZipFile('hs.zip','w',zipfile.ZIP_STORED);a=zipfile.ZipFile('hvide.xlsx')
for i in a.namelist():b.writestr(i,a.read(i))
b.close();o=open('hs.zip','rb').read();assert o.count(b'>104.2<')==1
open('octet.xlsx','wb').write(o.replace(b'>104.2<',b'>904.2<'))
o=o.replace(b'xl/styles.xml',b'xl/styles.xml');i=o.find(b'<fonts');open('styoct.xlsx','wb').write(o[:i+1]+b'g'+o[i+2:])
open('tronq.xlsx','wb').write(o[:len(o)//2])
import openpyxl
for f in ('st_Hidden.xlsx','st_vide.xlsx'):
  try: openpyxl.load_workbook(f);print(f,'lu')
  except Exception as e:print(f,type(e).__name__,str(e)[:90])
