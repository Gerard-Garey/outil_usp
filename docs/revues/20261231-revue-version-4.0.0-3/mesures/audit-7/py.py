import openpyxl, xlsxwriter, csv,sys,os
d=list(csv.reader(open('depot/tests/donnees/donnees_ln.csv')))
out='mes/x/';os.makedirs(out,exist_ok=True)
def wr(n,f):
    wb=openpyxl.Workbook();ws=wb.active
    for i,r in enumerate(d):
        for j,v in enumerate(r): ws.cell(i+1,j+1,v if i==0 else float(v))
    f(wb,ws);wb.save(out+n+'.xlsx')
def f1(wb,ws):
    for c in 'ABC': ws[c+'9']='='+c+'8+1'
wr('op_formule',f1)
def f2(wb,ws):
    from openpyxl.worksheet.formula import ArrayFormula
    ws['A9']=ArrayFormula('A9:C9','=A8:C8')
    ws['B9']=None; ws['C9']=None
wr('op_array',f2)
def f3(wb,ws):
    w=wb.create_sheet('calc'); w['A1']='=1+1'
wr('op_autre_feuille',f3)
def f4(wb,ws):
    w=wb.create_sheet('formules',0); w['A1']='=1+1'
wr('op_premiere_feuille_formules',f4)
wr('op_temoin',lambda a,b:None)
from openpyxl.worksheet.formula import DataTableFormula
def f5(wb,ws):
    ws['C9']=DataTableFormula(ref='C9:C9',r1='A1')
wr('op_datatable',f5)
for nm,val in(('xw_0',0),('xw_vide','')):
    wb=xlsxwriter.Workbook(out+nm+'.xlsx');ws=wb.add_worksheet()
    for i,r in enumerate(d):
        for j,v in enumerate(r):
            if i==8: ws.write_formula(i,j,'=1+1',None,val)
            else: ws.write(i,j,v if i==0 else float(v))
    wb.close()
print(openpyxl.LXML)
