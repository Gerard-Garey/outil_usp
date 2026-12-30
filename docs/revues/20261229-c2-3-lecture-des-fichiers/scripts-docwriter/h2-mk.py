import csv,openpyxl,zipfile
R='/home/user/outil_usp/tests/donnees/donnees_ln.csv'
rows=list(csv.reader(open(R)));H=rows[0];V=[[float(z) for z in r] for r in rows[1:]]
bad=[list(r) for r in V];bad[0][1]=904.2
def mk(n,fs):
  wb=openpyxl.Workbook();wb.remove(wb.active)
  for nom,st,vals in fs:
    w=wb.create_sheet(nom);w.sheet_state=st;w.append(H)
    for r in vals:w.append(r)
  for i,f in enumerate(fs):
    if f[1]=='visible':wb.active=i;break
  wb.save(n)
def mod(src,dst,ps):
  a=zipfile.ZipFile(src);b=zipfile.ZipFile(dst,'w',zipfile.ZIP_DEFLATED)
  for i in a.namelist():
    d=a.read(i)
    if i in ps:
      e=ps[i](d.decode());assert e!=d.decode(),dst;d=e.encode()
    b.writestr(i,d)
  b.close()
mk('deux.xlsx',[('Donnees','visible',V),('Ancien','visible',bad)])
mk('une.xlsx',[('Donnees','visible',V)])
mk('mas.xlsx',[('Ancien','hidden',bad),('Donnees','visible',V)])
f={'xl/workbook.xml':lambda s:s.replace('r:id="rId1"','r:id="rId99"')}
mod('deux.xlsx','r1.xlsx',f);mod('une.xlsx','r1une.xlsx',f)
g={'xl/_rels/workbook.xml.rels':lambda s:s.replace('Target="','x:Target="',1)}
mod('mas.xlsx','mas_target.xlsx',g); mod('deux.xlsx','vis_target.xlsx',g)
