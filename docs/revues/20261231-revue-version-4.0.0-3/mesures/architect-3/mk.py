import openpyxl
from openpyxl.worksheet.dimensions import ColumnDimension
xt=[104.2,102.25,100.1,110.5,115.2,120.3,118.4,125.6,130.1,133.3]; yt=[70.1,75.2,68.3,80.1,82.2,79.9,90.3,88.8,95.1,91.2]
def wb():
    w=openpyxl.Workbook(); s=w.active; s.append(["t","xt","yt","note"])
    for i in range(10): s.append([i+1,xt[i],yt[i],"n%d"%i])
    return w,s
w,s=wb(); s.sheet_format.zeroHeight=True; w.save("x/zero.xlsx")
w,s=wb(); s.row_dimensions[2].hidden=True; s.row_dimensions[5].hidden=False; w.save("x/ligne.xlsx")
w,s=wb(); s.column_dimensions["D"].hidden=True; w.save("x/colD.xlsx")
w,s=wb(); s.column_dimensions["C"].hidden=True; w.save("x/colC.xlsx")
w,s=wb(); s.auto_filter.ref="A1:D11"; s.auto_filter.add_filter_column(0,["3","4","5","6","7","8","9","10"]); w.save("x/filtre.xlsx")
w,s=wb(); w.save("x/sain.xlsx")
