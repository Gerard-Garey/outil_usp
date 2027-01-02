#!/usr/bin/env bash
# Une modification non commitee ne passe pas dans un « git clone » : la batterie du clone juge l'ancien code (lot MD).
set -e
d=$(mktemp -d "$1/clone_XXXX"); src="$d/session"; cl="$d/copie_agent"
git clone -q "$2" "$src"; git -C "$src" config user.name "Auteur local"
# « coder » : defaut volontaire, non commite (barme de credibilite force au bareme long), et un fichier non suivi
python3 -I - "$src/R/engine.R" <<'PY'
import sys
f=sys.argv[1]; t=open(f,encoding="utf-8").read()
a="T_MAX_LOI_MK <- "; i=t.index(a); j=t.index("\n",i)
open(f,"w",encoding="utf-8").write(t[:i]+"T_MAX_LOI_MK <- 7L"+t[j:])
PY
echo x > "$src/tests/unitaires/fichier_non_suivi.R"
echo "session : $(git -C "$src" status --short | tr '\n' ' ')"
git clone -q "$src" "$cl"
echo "copie de l'agent : status « $(git -C "$cl" status --short) » ; fichier non suivi present : $([ -e "$cl/tests/unitaires/fichier_non_suivi.R" ] && echo oui || echo non)"
echo "md5 moteur session $(md5sum < "$src/R/engine.R" | cut -c1-8) ; copie $(md5sum < "$cl/R/engine.R" | cut -c1-8)"
echo "git config --local user.name dans la copie : « $(git -C "$cl" config --local user.name || true) »"
for w in "$cl" "$src"; do echo "== test_lois_exactes.R dans ${w##*/}"; (cd "$w"; LC_ALL=C.UTF-8 Rscript tests/unitaires/test_lois_exactes.R 2>&1 | grep -E "assertions :|ECHEC|TOTAL" | cut -c1-150 | tail -4); done
rm -rf "$d"
