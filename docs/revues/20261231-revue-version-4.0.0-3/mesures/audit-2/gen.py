import openpyxl, xlsxwriter, csv, zipfile, re, sys
D='/tmp/claude-0/s/133555905580/scratchpad/aud749/depot/tests/donnees/'
s=[[float(v) for v in r] for r in list(csv.reader(open(D+'donnees_ln.csv')))[1:]]
H=['t','xt','yt','note']
rows=[H,[-1,95,85,1],[0,99,60,1]]+[r+[1] for r in s]
def op(n,f):
    wb=openpyxl.Workbook();w=wb.active
    for r in rows:w.append(r)
    f(w);wb.save('op_'+n+'.xlsx')
op('ordinaire',lambda w:(w.freeze_panes.__class__,setattr(w,'freeze_panes','A2'),setattr(w.column_dimensions['B'],'width',22),setattr(w.row_dimensions[3],'height',30)))
def f(w): w.row_dimensions[2].hidden=True
op('lig',f)
def f(w): w.row_dimensions[2].height=0
op('ht0',f)
def f(w): w.row_dimensions.group(2,3,hidden=True)
op('groupe',f)
def f(w): w.column_dimensions.group('B','D',hidden=True)
op('colgroupe',f)
def f(w): w.column_dimensions.group('E','H',hidden=True)
op('colvides',f)
def f(w): w.column_dimensions['D'].hidden=True
op('note',f)
def f(w): w.column_dimensions['C'].width=0
op('w0',f)
def f(w): w.sheet_format.zeroHeight=True
op('zero',f)
def f(w): w.sheet_format.defaultRowHeight=0
op('defrow0',f)
def f(w): w.auto_filter.ref='A1:D11'
op('filtre_nonapplique',f)
def f(w): w.merge_cells('F1:G2'); w['A14'].font=openpyxl.styles.Font(bold=True); w.row_dimensions[14].hidden=True
op('stylee_vide',f)
def xw(n,f,opt={}):
    wb=xlsxwriter.Workbook('xw_'+n+'.xlsx',opt);w=wb.add_worksheet()
    for i,r in enumerate(rows):
        w.write_row(i,0,r)
    f(w,wb);wb.close()
xw('ord',lambda w,b:(w.autofit(),w.freeze_panes(1,0),w.autofilter('A1:D11')))
xw('hideunused',lambda w,b:(w.set_default_row(hide_unused_rows=True),w.set_column('E:XFD',None,None,{'hidden':1})))
xw('defrow0',lambda w,b:w.set_default_row(0))
xw('defrow0b',lambda w,b:w.set_default_row(0,True))
xw('lig',lambda w,b:w.set_row(1,None,None,{'hidden':1}))
xw('col0',lambda w,b:w.set_column(2,2,0))
xw('table',lambda w,b:w.add_table('A1:D11',{'columns':[{'header':h} for h in H]}))
xw('niveau',lambda w,b:(w.set_row(1,None,None,{'level':1,'hidden':1}),w.set_row(2,None,None,{'level':1,'hidden':1}),w.set_row(3,None,None,{'collapsed':1})))
xw('niveau_ouvert',lambda w,b:(w.set_row(1,None,None,{'level':1}),w.set_column(3,3,None,None,{'level':1})))
xw('stylecol',lambda w,b:w.set_column('A:XFD',11,b.add_format({'bold':1})))
xw('memo',lambda w,b:None,{'constant_memory':True})
# forges depuis xw_memo-like
def forge(n,src,subs,part='xl/worksheets/sheet1.xml'):
    z=zipfile.ZipFile(src);o=zipfile.ZipFile('f_'+n+'.xlsx','w',zipfile.ZIP_DEFLATED)
    for i in z.namelist():
        d=z.read(i).decode()
        if i==part:
            for a,b in subs:
                assert re.search(a,d),(n,a,d[:900]); d=re.sub(a,b,d,count=1)
        o.writestr(i,d)
    o.close()
S='op_ordinaire.xlsx'
forge('dbl_row_vide',S,[(r'(<row r="2".*?</row>)',r'\1<row r="2" hidden="1"/>')])
forge('row_vide_avant',S,[(r'(<row r="2")',r'<row r="2" hidden="1"/>\1')])
forge('cols_apres',S,[(r'</sheetData>',r'</sheetData><cols><col min="3" max="3" hidden="1"/></cols>')])
forge('col_sans_guill',S,[(r'<cols>.*?</cols>',r'<cols><col min="3" max="3" hidden=1/></cols>')])
forge('deux_cols',S,[(r'(<cols>.*?</cols>)',r'\1<cols><col min="3" max="3" hidden="1"/></cols>')])
forge('nl',S,[(r'<row r="2"','<row\n r="2"\n\thidden\n=\n"1"')])
forge('ht_1e400',S,[(r'<row r="2"','<row r="2" ht="1e-400"')])
forge('ht_ref',S,[(r'<row r="2"','<row r="2" ht="&#48;"')])
forge('wneg0',S,[(r'<cols>.*?</cols>',r'<cols><col min="3" max="3" width="-0"/></cols>')])
forge('commentaire',S,[(r'<cols>.*?</cols>',r'<cols><!-- x --><col min="3" max="3" hidden="1"/></cols>')])
forge('customview',S,[(r'</sheetData>',r'</sheetData><customSheetViews><customSheetView guid="{00000000-0000-0000-0000-000000000000}" hiddenRows="1" hiddenColumns="1"/></customSheetViews>')])
