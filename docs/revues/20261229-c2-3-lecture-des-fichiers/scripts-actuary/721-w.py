import openpyxl,csv,xlsxwriter,zipfile,re,sys,openpyxl.xml as ox
R='/tmp/claude-0/s/384839443229/scratchpad/audit721/tests/donnees/donnees_ln.csv'
rows=list(csv.reader(open(R)));t=sys.argv[1]
for nom,v in (('crlf','deux\r\nlignes'),('cr','deux\rlignes')):
  wb=openpyxl.Workbook();w=wb.active;w.append(rows[0]+['note'])
  for i,r in enumerate(rows[1:]): w.append([float(z) for z in r]+([v] if i==0 else []))
  wb.save(f'x/opx_{t}_{nom}.xlsx')
  wb=xlsxwriter.Workbook(f'x/xwr_{nom}.xlsx');w=wb.add_worksheet();w.write_row(0,0,rows[0]+['note'])
  for i,r in enumerate(rows[1:]): w.write_row(i+1,0,[float(z) for z in r]+([v] if i==0 else []))
  wb.close()
  for f in (f'x/opx_{t}_{nom}.xlsx',f'x/xwr_{nom}.xlsx'):
    z=zipfile.ZipFile(f);s=b''.join(z.read(n) for n in z.namelist() if 'sharedS' in n or 'sheet1' in n)
    print(ox.LXML,f,re.findall(rb'deux.*?lignes',s,re.S))
