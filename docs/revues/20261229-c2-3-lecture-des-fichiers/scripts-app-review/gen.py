import openpyxl, zipfile, os, sys
F=sys.argv[1]+"/"
xt=[104.2,109.7,113.4,118.41,121.28,127.9,133.6,140.15]; yt=[66.1,75.3,70.2,81.9,74.4,88.8,85.7,97.3]
def w(n,ls,nl="\n"): open(F+n,"wb").write((nl.join(ls)+nl).encode())
L=["t,xt,yt,note"]+[f"{i+1},{x},{y},stable" for i,(x,y) in enumerate(zip(xt,yt))]
w("s1_sain.csv",L)
m=L[:]; m[5]=m[5].replace("stable",'5" tuyau'); w("s2_guillemet.csv",m)
w("s3_pointvirgule.csv",[l.replace(",",";").replace(".",",") for l in L])
m=L[:]; m[6]="6,127,9,88.8,stable"; w("s4_virgule_decimale.csv",m)
open(F+"s5_vide.csv","wb").close()
open(F+"s6_utf16.csv","wb").write("\n".join(L).encode("utf-16"))
m=L[:]; m[4]='4,118.41,81.9,"deux\nlignes"'; w("s7_note_deux_lignes.csv",m)
# triangles
f=[3.2,1.65,1.32,1.14,1.08,1.05,1.02]
def tri(I,J):
  R=[]
  for i in range(I):
    r=[];v=300+11.3*i+(i%3)*4
    for j in range(J):
      if j: v=v*f[j-1]*(1+0.02*((i*7+j*3)%5-2)/2)
      r.append(f"{v:.2f}" if i+j<=I-1 else "")
    R.append(r)
  return R
C=tri(8,8);T=tri(8,6)
w("t1_sain.csv",["i,"+",".join(f"j{j}" for j in range(8))]+[",".join([str(2017+i)]+r) for i,r in enumerate(C)])
w("t2_sans_entete.csv",[",".join(r) for r in T])
w("t3_annee.csv",["annee,"+",".join(f"j{j}" for j in range(6))]+[",".join([str(2017+i)]+r) for i,r in enumerate(T)])
w("t4_millesimes.csv",["i,"+",".join(str(2017+j) for j in range(8))]+[",".join([str(2017+i)]+r) for i,r in enumerate(C)])
w("t5_transpose.csv",["i,"+",".join(str(2017+j) for j in range(8))]+[",".join([str(i)]+[C[k][i] for k in range(8)]) for i in range(8)])
w("t6_sain_trapeze.csv",["i,"+",".join(f"j{j}" for j in range(6))]+[",".join([str(2017+i)]+r) for i,r in enumerate(T)])
def ser(ws,k=1,note=None):
  ws.append(["t","xt","yt","note"])
  for i,(x,y) in enumerate(zip(xt,yt)): ws.append([i+1,x*k,y*k if k==1 else y*k+i*5,note if (note and i==3) else "stable"])
def wb(n,feuilles,tr=False):
  b=openpyxl.Workbook(); b.remove(b.active)
  for nom,k,etat,note in feuilles:
    ws=b.create_sheet("tmp%d"%len(b.sheetnames)); ws._WorkbookChild__title=nom; ws.sheet_state=etat
    if k=="vide": ws.append(["Commentaire"]); ws.append(["rien"])
    else: ser(ws,k,note)
  for i,s in enumerate(b.worksheets):
    if s.sheet_state=="visible": b.active=i; break
  b.save(F+n)
wb("x1_une_feuille.xlsx",[("Series",1,"visible",None)])
wb("x2_masquee.xlsx",[("Ancienne version",2,"hidden",None),("Donnees 2024",1,"visible",None)])
wb("x3_deux_feuilles.xlsx",[("Donnees 2024",1,"visible",None),("Notes","vide","visible",None)])
wb("x4_hostile.xlsx",[("A<b>&B",1,"visible",None),("Notes","vide","visible",None)])
wb("x5_hostile_masquee.xlsx",[("A<b>&B<img src=x onerror=alert(1)>",1,"hidden",None),("D",1,"visible",None)])
wb("x6_nom_31.xlsx",[("W"*31,1,"visible",None),("Notes","vide","visible",None)])
wb("x7_nom_100_refus.xlsx",[("Q"*140,1,"veryHidden",None),("Notes","vide","visible",None)])
wb("x8_mauvaise_feuille.xlsx",[("Notes","vide","visible",None),("Donnees 2024",1,"visible",None)])
wb("y_note.xlsx",[("Series",1,"visible","Reprise de provision\nsinistre majeur"),("Commentaires","vide","visible",None)])
# altere : un octet du flux non compresse (deflate niveau 0) change
src=F+"x1_une_feuille.xlsx"; z=zipfile.ZipFile(src); o=zipfile.ZipFile(F+"x9_altere.xlsx","w",zipfile.ZIP_STORED)
for i in z.namelist(): o.writestr(i,z.read(i))
o.close(); d=open(F+"x9_altere.xlsx","rb").read(); assert d.count(b"<v>104.2</v>")==1
open(F+"x9_altere.xlsx","wb").write(d.replace(b"<v>104.2</v>",b"<v>904.2</v>"))
d=open(src,"rb").read(); open(F+"x10_tronque.xlsx","wb").write(d[:len(d)*2//3])
