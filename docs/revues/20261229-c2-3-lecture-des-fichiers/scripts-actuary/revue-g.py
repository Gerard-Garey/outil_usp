import csv,openpyxl,zipfile,re
R='/tmp/claude-0/s/743482382977/scratchpad/revue-actu/tests/donnees/donnees_ln.csv'
rows=list(csv.reader(open(R)));H=rows[0];V=[[float(z) for z in r] for r in rows[1:]]
bad=[list(r) for r in V];bad[0][1]=904.2
def mk(n,fs):
  wb=openpyxl.Workbook();wb.remove(wb.active)
  for nom,st,vals,note in fs:
    w=wb.create_sheet(nom);w.sheet_state=st;w.append(H+(['note'] if note else []))
    for i,r in enumerate(vals):w.append(r+([note] if note and i==0 else []))
  for i,f in enumerate(fs):
    if f[1]=='visible':wb.active=i;break
  wb.save(n)
def mod(src,dst,part,f):
  a=zipfile.ZipFile(src);b=zipfile.ZipFile(dst,'w',zipfile.ZIP_DEFLATED)
  for i in a.namelist():
    d=a.read(i)
    if i==part:
      e=f(d.decode());assert e!=d.decode(),dst;d=e.encode()
    b.writestr(i,d)
  b.close()
mk('deux.xlsx',[('Donnees','visible',V,None),('Ancien','visible',bad,None)])
mk('mas.xlsx',[('Ancien','hidden',bad,None),('Donnees','visible',V,None)])
mk('une.xlsx',[('Donnees','visible',V,None)])
print(zipfile.ZipFile('deux.xlsx').read('xl/workbook.xml').decode()[-700:]);print(zipfile.ZipFile('deux.xlsx').read('xl/_rels/workbook.xml.rels').decode())
W='xl/workbook.xml'
mod('deux.xlsx','h1.xlsx',W,lambda s:s.replace('r:id="rId1"','r:id="rId99"'))
mod('une.xlsx','h1une.xlsx',W,lambda s:s.replace('r:id="rId1"','r:id="rId99"'))
mod('deux.xlsx','h1typ.xlsx','xl/_rels/workbook.xml.rels',lambda s:s.replace('relationships/worksheet"','relationships/worksheetX"',1))
for v in ('Hidden','','visible'):
  mod('mas.xlsx','st_%s.xlsx'%(v or 'vide'),W,lambda s:s.replace('state="hidden"','state="%s"'%v))
for k,c in (('lf','a\nb'),('tab','a\tb'),('cr','a\rb'),('crlf','a\r\nb')):
  mk('n_%s.xlsx'%k,[('D','visible',V,c)])
  s=zipfile.ZipFile('n_%s.xlsx'%k).read('xl/worksheets/sheet1.xml').decode() ;print(k,re.findall(r'<is>.*?</is>',s,re.S)[-1:] )
  mk('ln2_%s.xlsx'%k,[('D','visible',V,None),('Notes','visible',V,c)])
