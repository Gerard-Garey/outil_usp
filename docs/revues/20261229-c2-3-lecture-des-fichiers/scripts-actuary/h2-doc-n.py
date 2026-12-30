import re
exec(open('mk.py').read().split("mk('deux.xlsx'")[0])
mk('deux.xlsx',[('Donnees','visible',V),('Ancien','visible',bad)])
def rel(s):
    m=re.search(r'<Relationship [^>]*worksheets/sheet1\.xml[^>]*>',s).group(0); return m
R1='xl/_rels/workbook.xml.rels'
mod('deux.xlsx','t_maj.xlsx',{R1:lambda s:s.replace(rel(s),rel(s).replace('/worksheet"','/Worksheet"'))})
mod('deux.xlsx','t_autre.xlsx',{R1:lambda s:s.replace(rel(s),rel(s).replace('/worksheet"','/feuille"'))})
mod('deux.xlsx','t_vide.xlsx',{R1:lambda s:s.replace(rel(s),re.sub(r'Type="[^"]*"','Type=""',rel(s)))})
mod('deux.xlsx','t_sansrel.xlsx',{R1:lambda s:s.replace(rel(s),'')})
mod('deux.xlsx','t_apres.xlsx',{'xl/workbook.xml':lambda s:s.replace('r:id="rId2"','r:id="rId99"')})
