import csv, math, sys, collections
f = sys.argv[1]
rows = []
with open(f, newline='') as h:
    rd = csv.DictReader(h, delimiter='\t')
    for r in rd:
        if r['G'] in ('8x7', '8x8'):
            rows.append(r)
print("lignes 8x7/8x8 :", len(rows))
cnt = collections.Counter((r['bloc'], r['G'], r['loi'], r['variante'], r['statut']) for r in rows)
for k in sorted(cnt): print(k, cnt[k])
# carres : cumuls_retires
car = [r for r in rows if r['G'] == '8x8']
print("carres :", len(car), "cumuls_retires :", collections.Counter(r['cumuls_retires'] for r in car))
t87 = [r for r in rows if r['G'] == '8x7']
print("8x7 cumuls_retires par variante :", collections.Counter((r['variante'], r['cumuls_retires']) for r in t87))
cles = ['Calendrier','CorrDev','BP','MinP4','DW','Runs','PenteIntra','Origine','HomogF','Courbure','Alpha','ExpVar','KruskalAcc']
C = {(r['loi'], r['b']): r for r in car}
V2 = {(r['loi'], r['b']): r for r in t87 if r['variante'] == 'V2'}
V0 = {(r['loi'], r['b']): r for r in t87 if r['variante'] == 'V0'}
keys = sorted(set(C) & set(V2))
print("paires carre / 8x7 V2 :", len(keys), " ; paires V0 :", len(set(C) & set(V0)))
# 1. statistiques observees identiques ?
for k in cles:
    ident = sum(1 for q in keys if C[q]['obs:'+k] == V2[q]['obs:'+k])
    mx = max(abs(float(C[q]['obs:'+k]) - float(V2[q]['obs:'+k])) for q in keys if C[q]['obs:'+k] not in ('NA','') and V2[q]['obs:'+k] not in ('NA',''))
    print("obs %-11s identiques (texte) %d / %d ; ecart abs max %.3g" % (k, ident, len(keys), mx))
# 2. p identiques ? ecarts standardises
def fl(x):
    try: return float(x)
    except: return float('nan')
rs = sorted(fl(V2[q]['r']) for q in keys)
q1 = rs[len(rs)//4 - 1]; q2 = rs[len(rs)//2 - 1]; q3 = rs[3*len(rs)//4 - 1]
print("quartiles de r (N et E reunis) : %.4g %.4g %.4g" % (q1, q2, q3))
def quart(q):
    r = fl(V2[q]['r'])
    return 1 if r <= q1 else 2 if r <= q2 else 3 if r <= q3 else 4
def zstats(sel, k):
    zs = []
    for q in sel:
        a = fl(V2[q]['p:'+k]); b = fl(C[q]['p:'+k])
        if math.isnan(a) or math.isnan(b): continue
        m = (a + b) / 2
        v = 2 * m * (1 - m) / 999
        if v <= 0: continue
        zs.append((a - b) / math.sqrt(v))
    n = len(zs); mu = sum(zs)/n; sd = math.sqrt(sum((z-mu)**2 for z in zs)/(n-1))
    return n, mu, sd, mu/(sd/math.sqrt(n))
print("\nEcarts standardises (p_8x7V2 - p_8x8)/sqrt(2 p(1-p)/999), PenteIntra, par quartile de r :")
for qq in (1,2,3,4):
    sel = [q for q in keys if quart(q) == qq]
    print(" quartile", qq, "n=%d moyenne=%.4f ecart-type=%.4f t=%.2f" % zstats(sel, 'PenteIntra'))
print(" ensemble : n=%d moyenne=%.4f ecart-type=%.4f t=%.2f" % zstats(keys, 'PenteIntra'))
print("\nToutes cles, ensemble :")
for k in cles:
    print(" %-11s n=%d moyenne=%.4f ecart-type=%.4f t=%.2f" % ((k,) + zstats(keys, k)))
# 3. discordances
def disc(sel, k, a):
    n10 = n01 = 0
    for q in sel:
        x = fl(V2[q]['p:'+k]) < a; y = fl(C[q]['p:'+k]) < a
        if x and not y: n10 += 1
        if y and not x: n01 += 1
    return n10, n01
def binom2(n10, n01):
    n = n10 + n01; k = min(n10, n01)
    if n == 0: return 1.0
    p = sum(math.comb(n, i) for i in range(0, k+1)) / 2**n
    return min(1.0, 2*p)
print("\nDiscordances PenteIntra (8x7 V2 rejette seul, carre rejette seul), p de McNemar exacte bilaterale :")
for a in (0.05, 0.10):
    for loi in ('N', 'E'):
        sel = [q for q in keys if q[0] == loi]
        d = disc(sel, 'PenteIntra', a); print("  alpha", a, "loi", loi, d, "p=%.4f" % binom2(*d))
    for qq in (1,2,3,4):
        sel = [q for q in keys if quart(q) == qq]
        d = disc(sel, 'PenteIntra', a); print("  alpha", a, "quartile", qq, "n=", len(sel), d, "p=%.4f" % binom2(*d))
print("\nDiscordances, toutes cles, N et E reunis :")
for a in (0.05, 0.10):
    tot10 = tot01 = 0
    for k in cles:
        d = disc(keys, k, a); tot10 += d[0]; tot01 += d[1]
        print("  alpha", a, "%-11s" % k, d, "p=%.4f" % binom2(*d))
    print("  alpha", a, "TOTAL", (tot10, tot01))
# 4. rang exact : nombre de repliques >= obs ; sous meme loi et tirages independants, difference symetrique
