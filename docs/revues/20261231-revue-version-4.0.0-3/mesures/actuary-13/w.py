import csv,sys,xlsxwriter
S=sys.argv[1]; R=list(csv.reader(open('/home/user/outil_usp/tests/donnees/donnees_ln.csv')))
wb=xlsxwriter.Workbook(S+'/an.xlsx'); w=wb.add_worksheet()
for j,h in enumerate(R[0]): w.write(0,j,h)
for i,r in enumerate(R[1:],1):
    if i==8: w.write_formula(i,0,'=A8+1')
    else: w.write_number(i,0,i)
    w.write_number(i,1,float(r[-2])); w.write_number(i,2,float(r[-1]))
wb.close()
