import csv,openpyxl,zipfile
R='/tmp/claude-0/s/384839443229/scratchpad/audit721/tests/donnees/donnees_ln.csv'
rows=list(csv.reader(open(R)))
def c(nom,note,eol='\r\n',entete='note'):
  with open(f'in/{nom}.csv','w',newline='') as f:
    f.write(','.join(rows[0]+[entete])+eol)
    for i,r in enumerate(rows[1:]): f.write(','.join(r+[note if i==0 else ''])+eol)
c('crlf','"deux\r\nlignes"'); c('lf','"deux\nlignes"'); c('cr','"deux\rlignes"')
c('entcr','a',entete='"note\r\nb"')
# xlsx a la Excel : _x000D_ + saut de ligne en clair (openpyxl ecrit le texte, on remplace)
for nom,v in (('x000d','deux_x000D_\nlignes'),('x000dseul','deux_x000D_lignes'),('temoin','a')):
  wb=openpyxl.Workbook();w=wb.active;w.append(rows[0]+['note'])
  for i,r in enumerate(rows[1:]): w.append([float(z) for z in r]+([v] if i==0 else []))
  wb.save(f'in/{nom}.xlsx')
# deuxieme feuille : note CR en autre feuille, via csv impossible -> x000d en feuille 2
wb=openpyxl.Workbook();w=wb.active;w.append(rows[0])
for r in rows[1:]: w.append([float(z) for z in r])
wb.create_sheet('Notes')['C7']='deux_x000D_\nlignes'; wb.save('in/autre.xlsx')
