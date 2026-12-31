# substitue plotly.js 2.11.1 au script integre d'un rapport : v2111.py <entree> <sortie> <plotly.min.js>
import sys, re
s = open(sys.argv[1], encoding="utf-8").read(); js = open(sys.argv[3], encoding="utf-8").read()
m = re.search(r'(<script data-dependance="plotly-main [^"]*">\n)(.*?)(\n</script>)', s, re.S)
assert m, "script plotly introuvable"
print("substitue :", m.group(1).strip(), len(m.group(2)), "->", len(js))
s = s[:m.start(2)] + js + s[m.end(2):]
open(sys.argv[2], "w", encoding="utf-8").write(s)
