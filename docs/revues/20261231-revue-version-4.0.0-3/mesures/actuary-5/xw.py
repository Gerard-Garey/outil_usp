import csv,xlsxwriter,sys
s=list(csv.reader(open("depot/tests/donnees/donnees_ln.csv")))[1:]
def f(n,faire,anc=True,note=False):
    w=xlsxwriter.Workbook(f"xw/{n}.xlsx"); h=w.add_worksheet("Donnees")
    rows=[["t","xt","yt"]]+([[-1,95,85],[0,99,60]] if anc else [])+[[int(a),float(b),float(c)] for a,b,c in s]
    for i,r in enumerate(rows): h.write_row(i,0,r)
    faire(h); w.close()
f("X1_set_row_0",lambda h:(h.set_row(1,0),h.set_row(2,0)))
f("X2_hidden",lambda h:(h.set_row(1,None,None,{"hidden":True}),h.set_row(2,None,None,{"hidden":True})))
f("X3_col_0",lambda h:h.set_column(2,2,0),False)
f("X4_col_hidden",lambda h:h.set_column(2,2,None,None,{"hidden":True}),False)
f("X5_reste_masque",lambda h:(h.set_default_row(hide_unused_rows=True),h.set_column("D:XFD",None,None,{"hidden":True})),False)
f("X6_filtre",lambda h:(h.autofilter("A1:C11"),h.filter_column("A","x > 0"),h.set_row(1,options={"hidden":True}),h.set_row(2,options={"hidden":True})))
f("X7_plan",lambda h:(h.set_row(1,None,None,{"level":1,"hidden":True}),h.set_row(2,None,None,{"level":1,"hidden":True}),h.set_row(3,None,None,{"collapsed":True})))
f("X8_autoajuste",lambda h:h.autofit(),False)
