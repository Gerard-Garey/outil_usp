# Renvois des regles du projet : chemins cites entre accents graves, existence dans l'arbre
import re, os, glob, subprocess
F = ["CLAUDE.md","CONTEXT.md"]+glob.glob(".claude/agents/*.md")+glob.glob(".claude/skills/*/SKILL.md")+glob.glob(".claude/rules/*.md")+glob.glob("docs/agents/*.md")+["docs/latex/CONVENTIONS.md","docs/exigences.md",".github/pull_request_template.md"]
suivis = set(subprocess.run(["git","ls-files"],capture_output=True,text=True).stdout.split("\n"))
bases = {os.path.basename(x) for x in suivis}
for f in sorted(F):
    t = open(f,encoding="utf-8").read()
    vus=set()
    for m in re.findall(r"`([^`\n]+)`", t):
        m=m.strip()
        for c in re.findall(r"(?:\.?[A-Za-z0-9_\-]+/)+[A-Za-z0-9_.\-]+\.[A-Za-z]{1,5}|[A-Za-z0-9_\-]+\.(?:md|R|sh|yml|txt|js|json|tsv|csv|tex|pdf|py)\b", m):
            if c in vus: continue
            vus.add(c)
            if "/" in c: ok = os.path.exists(c)
            else: ok = c in bases or os.path.exists(c)
            if not ok: print(f,":",c, "   dans `%s`"%m[:90])
