#!/usr/bin/env python3
# Mutations executees : une ligne par mutation ; chaque mutation est posee seule, le test lance, puis le fichier restaure.
import subprocess, sys, json, os, time
os.chdir('/tmp/claude-0/s/250433500012/scratchpad/aud7c')
spec = json.load(open(sys.argv[1]))
env = dict(os.environ, LC_ALL='C.UTF-8')
for m in spec:
    f = m['fichier']; src = open(f, encoding='utf-8').read()
    n = src.count(m['ancien'])
    if n != m.get('n', 1):
        print(f"?? {m['nom']} : {n} occurrence(s) de l'ancien texte", flush=True); continue
    open(f, 'w', encoding='utf-8').write(src.replace(m['ancien'], m['nouveau']))
    t0 = time.time()
    try:
        r = subprocess.run(m['cmd'], shell=True, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=m.get('delai', 900))
        out = r.stdout.decode('utf-8', 'replace'); rc = r.returncode
    except subprocess.TimeoutExpired:
        out, rc = 'DELAI', 99
    finally:
        open(f, 'w', encoding='utf-8').write(src)
    e = [l.strip()[:200] for l in out.splitlines() if '[ECHEC]' in l or 'Erreur' in l or 'Error' in l]
    print(f"{'VUE  ' if rc != 0 else 'SURVIT'} rc={rc} {time.time()-t0:.0f}s {m['nom']}", flush=True)
    for l in e[:3]: print('       ', l, flush=True)
