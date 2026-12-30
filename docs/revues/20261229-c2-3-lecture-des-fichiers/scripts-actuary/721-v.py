# reference &#13; contre &#10; aux places sensibles
import openpyxl,csv,os
os.makedirs('v',exist_ok=True)
R='/tmp/claude-0/s/384839443229/scratchpad/audit721/tests/donnees/donnees_ln.csv'
rows=list(csv.reader(open(R)))
for cn,c in (('cr','\r'),('lf','\n'),('crlf','\r\n')):
  for p in ('xt_fin','xt_milieu','val_fin','val_milieu','note_entete'):
    h=list(rows[0])+['note'];d=[[float(z) for z in r]+['a'] for r in rows[1:]]
    if p=='xt_fin':h[1]='xt'+c
    if p=='xt_milieu':h[1]='x'+c+'t'
    if p=='val_fin':d[0][1]='104.2'+c
    if p=='val_milieu':d[0][1]='10'+c+'4.2'
    if p=='note_entete':h[3]='note'+c+'b'
    wb=openpyxl.Workbook();w=wb.active;w.append(h)
    for r in d:w.append(r)
    wb.save(f'v/{p}_{cn}.xlsx')
