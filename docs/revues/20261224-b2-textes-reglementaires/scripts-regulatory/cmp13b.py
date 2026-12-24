import sys;sys.path.insert(0,sys.argv[1])
from seg import *
P=open(T+'/m13.txt').read().split('\f')
def grab(pages,a,b):
    t='\n'.join(P[n-1] for n in pages)
    t='\n'.join(l for l in t.split('\n') if not re.search(r'JO L du 18\.2|ELI: http',l))
    i=t.index(a); return t[i:t.index(b,i)]
def c(t):
    t=t.replace('’',"'").replace('◄',' ')
    t=re.sub(r'►M13|▼M13|▼B|◄',' ',t)
    return re.sub(r'\s+','',re.sub(r'[«»]','',t))
import unicodedata
s={'art 117':grab((25,26),'29)     L’article 117','30)   À l’article 120'),'art 148':grab((29,30),'39)     L’article 148','40)   L’article 157')}
it,im=load('c27');S=seg(it)
import subprocess
# substitution des formules par des jetons, lues a l'image a part
F1=r'Vðnet;res;sÞ·3·σðres;s;annexÞ.ADCðrec;sÞ·C·Pr\+Par(Adjust\(NP,s\)=max\(0;)\)Vðnet;res;sÞ·3·σðres;s;annexÞ'
for k in s:
    ref=c(s[k]); ref,n=re.subn(F1,r'\1[F])',ref); print(k)
    ref=ref.replace('σðres;s;annexÞ','[S]').replace('Vðnet;res;sÞ','[V]')
    ref,n=re.subn(r'\[V\]·3·\[S\].ADCðrec;sÞ·C·Pr\+Par(Adjust\(NP,s\)=max\(0;)\)\[V\]·3·\[S\]',r'\1[F])',ref); print('  bloc de la formule remis en ligne:',n)
    h={'794fdfbb0b61':'[F]','c3b70872457a':'[S]','7a1a103ab11b':'[V]'}
    g=' '.join(t for cl,t in S[k] if not re.fullmatch(r'▼[BM]\d*',t))
    g=re.sub(r'⟦IMG(\d+)⟧',lambda m:h.get(hashlib.sha256(im[int(m[1])][1]).hexdigest()[:12],'??'),g); g=c(g)
    None
    # retirer du JO les phrases d'instruction, decouper en dispositions
    ins=[r"^29\)L'article117estmodifiécommesuit:",r"^39\)L'article148estmodifiécommesuit:",r"a\)auparagraphe2,lepointb\)estremplacéparletextesuivant:",r"b\)leparagraphe3estremplacéparletextesuivant:",r"b\)auparagraphe3,lapremièrephraseestremplacéeparletextesuivant:",r"c\)lesparagraphes4et5suivantssontajoutés:"]
    for r in ins: ref=re.sub(r,'|',ref)
    parts=[p.rstrip(';.') for p in ref.split('|') if p]
    for p in parts:
        ok=p in g
        print('  disposition de',len(p),'car.:','CONFORME' if ok else 'ECART',p[:50])
        if not ok:
            sm=difflib.SequenceMatcher(None,p,g,autojunk=False)
            j=g.rfind(p[2:60]) - 2; 
            for o in difflib.SequenceMatcher(None,p,g[j:j+len(p)+10],autojunk=False).get_opcodes():
                if o[0]!='equal': print('    ',o[0],repr(p[max(0,o[1]-25):o[2]+10]),'->',repr(g[j+max(0,o[3]-10):j+o[4]+10]))
for h in('794fdfbb0b61','c3b70872457a','7a1a103ab11b'):
    d=[x[1] for x in im if hashlib.sha256(x[1]).hexdigest().startswith(h)]; open(f'{T}/img/M13_{h}.jpg','wb').write(d[0]); print(h,len(d),len(d[0]))
