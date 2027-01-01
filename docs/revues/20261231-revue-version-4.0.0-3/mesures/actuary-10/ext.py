import re,html,sys,glob
for f in sorted(glob.glob('/home/user/outil_usp/TEXTE*.xhtml')):
    s=open(f,encoding='utf-8').read()
    s=re.sub(r'<[^>]+>',' ',s); s=re.sub(r'\s+',' ',html.unescape(s))
    print('##',f[-22:])
    for m in re.finditer(r'sinistres catastrophiques|risque de catastrophe en santé» ou|pertes agrégées sont ajustées',s):
        print('-',m.start(),s[max(0,m.start()-500):m.end()+450]); print()
