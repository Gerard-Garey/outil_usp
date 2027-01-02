import sys; sys.argv=["x"]; exec(open("/tmp/claude-0/s/250433500012/scratchpad/act3/scr/forge.py").read())
os.makedirs(B+"g",exist_ok=True); O=B+"g/"
sous={}
L=[list(l)+[""]*(9-len(l)) for l in mw]
ecrire("sous_diag", feuille(L,{"I9":'<c r="I9"><f>1000*3</f></c>',"I8":'<c r="I8"><f>1000*3</f><v/></c>'}))
ecrire("ext_f", feuille(ln,{"B9":'<c r="B9"><v>131.22</v><extLst><ext uri="u"><f>1</f></ext></extLst></c>'}))
ecrire("ext_f_vide", feuille(ln,fin='<row r="10"><c r="A10"><extLst><ext uri="u"><f>1</f></ext></extLst></c></row>'))
ecrire("f_prefixe", feuille(ln,{"B9":'<c r="B9"><x:f>1</x:f></c>'}))
ecrire("texte_f", feuille(ln,fin='').replace('</c><c r="B1"','</c><c r="B1"'))
ecrire("masquee_f_sans_v", feuille(ln,fin='<row r="10" hidden="1"><c r="A10"><f>A9</f></c></row>'))
ecrire("masquee_f_str", feuille(ln,fin='<row r="10" hidden="1"><c r="A10" t="str"><f>A9</f><v></v></c></row>'))
