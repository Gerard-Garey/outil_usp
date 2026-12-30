import openpyxl, xlsxwriter, csv, os
R='/tmp/claude-0/s/384839443229/scratchpad/audit720/tests/donnees/donnees_ln.csv'
rows=list(csv.reader(open(R)));rows=[rows[0]]+[[float(x) for x in r] for r in rows[1:]]
bad=[rows[0]]+[[r[0],999.0,r[2]] for r in rows[1:]]
cas={'une':[('Données','visible',rows)],
'visible2':[('A>b & "é" \'q\' <x>','visible',rows),('Ancien','visible',bad)],
'apres_hid':[('state="hidden">','visible',rows),('Ancien','hidden',bad)],
'apres_vh':[('Données 😀','visible',rows),('Ancien','veryHidden',bad)],
'hid1':[('Anc>ien','hidden',bad),('Données','visible',rows)],
'vh1':[('Ancien','veryHidden',bad),('Données','visible',rows)]}
for k,f in cas.items():
  wb=openpyxl.Workbook();wb.remove(wb.active)
  for n,s,d in f:
    w=wb.create_sheet(n);w.sheet_state=s
    for r in d:w.append(r)
  wb.active=next(i for i,x in enumerate(f) if x[1]=='visible')
  wb.save(f'w/opx_{k}.xlsx')
  wb=xlsxwriter.Workbook(f'w/xwr_{k}.xlsx')
  for n,s,d in f:
    w=wb.add_worksheet(n)
    for i,r in enumerate(d):w.write_row(i,0,r)
    if s=='hidden':w.hide()
    elif s=='veryHidden':w.very_hidden()
    else: w.activate();w.set_first_sheet()
  if k=='visible2':
    c=wb.add_chartsheet('Gr');ch=wb.add_chart({'type':'line'});ch.add_series({'values':"=Ancien!$B$2:$B$5"});c.set_chart(ch)
  wb.close()
