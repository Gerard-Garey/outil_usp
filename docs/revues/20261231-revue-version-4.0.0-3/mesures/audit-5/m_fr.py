import subprocess,os
os.chdir('/tmp/claude-0/s/250433500012/scratchpad/aud7c/_audit/c3')
f='tests/unitaires/test_fraicheur_preuves.R'; s=open(f,encoding='utf-8').read()
L=[('derniere ligne non exigee','m <- if (!identical(utils::tail(l[nzchar(l)], 1L), "CONTROLES OK"))','m <- if (FALSE)'),
('md5 perime admis','else if (!identical(cite, md5_arbre(racine, f)))','else if (FALSE)'),
('deux pieces admises','if (length(piece) != 1L) return(','if (FALSE) return('),
('date impossible admise','if (anyNA(jours)) return(','if (FALSE) return('),
('piece absente admise','if (!length(noms)) return("piece absente")','if (!length(noms)) return(character(0))'),
('md5 cite deux fois admis','if (length(cite) != 1L ||','if (length(cite) < 1L ||'),
('plus ancienne piece lue','noms[jours == max(jours)]','noms[jours == min(jours)]'),
('affichage non controle','FICHIERS_CITES <- c("R/engine.R", "R/display_helpers.R")','FICHIERS_CITES <- c("R/engine.R")')]
def run():
    r=subprocess.run(['Rscript',f],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,env=dict(os.environ,LC_ALL='C.UTF-8')).stdout.decode()
    return [l.strip()[:120] for l in r.splitlines() if '[ECHEC]' in l]
base=run(); print('base',base)
for n,a,b in L:
    assert s.count(a)==1,n
    open(f,'w',encoding='utf-8').write(s.replace(a,b)); e=[x for x in run() if x not in base]; print('VUE  ' if e else 'SURVIT',n,e[:1])
open(f,'w',encoding='utf-8').write(s)
