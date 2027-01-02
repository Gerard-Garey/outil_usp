import openpyxl, csv, xlsxwriter, zipfile, re
D='/tmp/claude-0/s/133555905580/scratchpad/act2/depot/tests/donnees/'
def lire(f): 
    r=list(csv.reader(open(D+f))); return [r[0]]+[[None if v in('','NA') else float(v) for v in l] for l in r[1:]]
LN,TRI,TRA=lire('donnees_ln.csv'),lire('triangle_mw.csv'),lire('triangle_mw_trapeze.csv')
ANC=[LN[0],[-1,95,85],[0,99,60]]+LN[1:]
FIL=[['segment','xt','yt']]+[['B',l[1]*3,l[2]*1.7] for l in LN[1:]]+[['A',l[1],l[2]] for l in LN[1:]]
def ecr(nom,d,rows=(),cols=()):
    wb=openpyxl.Workbook(); w=wb.active
    for l in d: w.append(l)
    for r in rows: w.row_dimensions[r].hidden=True
    for c in cols: w.column_dimensions[c].hidden=True
    wb.save('f/'+nom+'.xlsx')
ecr('ln',LN);ecr('tri',TRI);ecr('tra',TRA);ecr('anc',ANC);ecr('fil',FIL)
ecr('tra_sans12',[TRA[0]]+TRA[3:]); ecr('tri_sans_j67',[l[:-2] for l in TRI])
ecr('anc_m23',ANC,(2,3)); ecr('fil_m',FIL,range(2,10)); ecr('tra_m23',TRA,(2,3)); ecr('tri_mHI',TRI,(),('H','I'))
ecr('tri_mi',TRI,(),('A',)); ecr('tri_m9',TRI,(9,)); ecr('ln_m1',LN,(1,)); ecr('ln_mC',LN,(),('C',)); ecr('ln_mA',LN,(),('A',))
NOTE=[LN[0]+['note']]+[l+[40+i] for i,l in enumerate(LN[1:],1)]
ecr('note_mD',NOTE,(),('D',))
# note en tete : note(A) t xt yt(D)
NA=[['note']+LN[0]]+[[40+i]+l for i,l in enumerate(LN[1:],1)]
ecr('noteA_mA',NA,(),('A',)); ecr('noteA_mD',NA,(),('D',)); ecr('noteA',NA)
# xlsxwriter width 0
wb=xlsxwriter.Workbook('f/xw_w0.xlsx');w=wb.add_worksheet()
for i,l in enumerate(LN): w.write_row(i,0,l)
w.set_column(2,2,0);wb.close()
wb=xlsxwriter.Workbook('f/xw_zero.xlsx');w=wb.add_worksheet()
for i,l in enumerate(LN): w.write_row(i,0,l)
w.set_default_row(hide_unused_rows=True); w.set_column('D:XFD',None,None,{'hidden':1});wb.close()
def ret(src,dst,f,part='xl/worksheets/sheet1.xml'):
    a=zipfile.ZipFile('f/'+src+'.xlsx'); b=zipfile.ZipFile('f/'+dst+'.xlsx','w',zipfile.ZIP_DEFLATED)
    for n in a.namelist():
        x=a.read(n).decode() if n==part else a.read(n)
        if n==part:
            y=f(x); assert y!=x,dst; x=y
        b.writestr(n,x)
    b.close()
def col(c): return lambda s: re.sub(r'<sheetData>','<cols>'+c+'</cols><sheetData>',s)
ret('ln','col_sansguill',col('<col min="3" max="3" hidden=1/>'))
ret('ln','col_sansguill2',col('<col min="3" max="3" width="9" hidden=1 />'))
ret('ln','col_minsansguill',col('<col min=3 max=3 hidden="1"/>'))
ret('ln','col_guillouv',col('<col min="3" max="3" hidden="1/>'))
ret('anc','row_sansguill',lambda s:s.replace('<row r="2"','<row hidden=1 r="2"',1))
ret('ln','sheet_sansguill',lambda s:re.sub(r'<sheet ','<sheet state=hidden ',s,1).replace(' state="visible"',''),'xl/workbook.xml')
ret('anc','row_ht0',lambda s:s.replace('<row r="2"','<row ht="0" customHeight="1" r="2"',1))
ret('ln','col_w0',col('<col min="3" max="3" width="0" customWidth="1"/>'))
