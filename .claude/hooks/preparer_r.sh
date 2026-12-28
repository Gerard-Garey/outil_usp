#!/usr/bin/env bash
###############################################################################
#  .claude/hooks/preparer_r.sh  --  HOOK SessionStart DE CLAUDE CODE
#
#  Rend Rscript disponible pour la session, en local comme dans le cloud :
#    - Rscript deja dans le PATH : R n'est pas reinstalle ;
#    - poste Windows : R installe mais absent du PATH -> ajout au PATH de la
#      session via $CLAUDE_ENV_FILE ;
#    - Linux sans R (session cloud) : installation de r-base-core par apt ;
#    - Linux, que R ait ete present ou installe : shiny et plotly, installes
#      par apt s'ils manquent (issue #706 : sans eux des blocs de la batterie
#      sautent). Tout present : deux appels de Rscript (version, puis etat des
#      paquets), rien n'est installe.
#  Le message affiche sur la sortie standard est ajoute au contexte de la
#  session. Le hook n'echoue jamais : au pire, il signale que R ou un paquet
#  manque.
###############################################################################

. "$(dirname "$0")/commun.sh"

rapport() {
  echo "R pour cette session : $(Rscript --version 2>&1 | head -n 1) ($1)."
}

# Paquets de l'application absents de la bibliotheque de R : "manque: ..." ;
# rien apres les deux-points s'ils sont tous la (rien n'est charge).
etat_paquets() {
  Rscript -e 'p <- c("shiny", "plotly"); cat(paste0("manque:", paste(p[!vapply(p, function(x) nzchar(system.file(package = x)), NA)], collapse = " ")))' 2>/dev/null
}

# Linux seulement. L'installation par apt ne sert que le R d'apt (/usr/lib/R) :
# un autre R ne verrait pas ces paquets.
paquets_application() {
  [ "$(uname -s)" = "Linux" ] || return 0
  etat=$(etat_paquets)
  [ "$etat" = "manque:" ] && return 0
  if command -v apt-get >/dev/null 2>&1 && [ "$(R RHOME 2>/dev/null)" = "/usr/lib/R" ]; then
    echo "Installation de shiny et plotly (r-cran-shiny, r-cran-plotly)..." >&2
    if installer_apt Rscript r-cran-shiny r-cran-plotly && [ "$(etat_paquets)" = "manque:" ]; then
      echo "shiny et plotly installes par apt ; la CI reste la reference pour leurs versions."
      return 0
    fi
  fi
  echo "ATTENTION : shiny ou plotly manquent et n'ont pas pu etre installes : les tests de l'application et des graphiques plotly sautent (lignes [saute])."
  return 0
}

if command -v Rscript >/dev/null 2>&1; then
  rapport "deja dans le PATH"
  paquets_application
  exit 0
fi

# --- Poste Windows (Git Bash) : R installe hors du PATH ---------------------
# Emplacements cherches : installation par defaut (Program Files), installation
# utilisateur, et dossier R a la racine du disque (\R\R-4.3.3 sur le poste du
# mainteneur, decision Q-E1f-8 du 06/10/2026). Une R 4.3.x, serie de la CI
# (R 4.3.1, ADR 0011), est preferee ; a defaut, la version la plus recente.
candidats=$(for base in "/c/Program Files/R" "$LOCALAPPDATA/Programs/R" "/c/R"; do
  [ -d "$base" ] && ls -d "$base"/R-*/bin 2>/dev/null
done | while IFS= read -r b; do
  [ -x "$b/Rscript.exe" ] && printf '%s\t%s\n' "$(basename "$(dirname "$b")")" "$b"
done | sort -t "$(printf '\t')" -k1,1V)
bin=$(printf '%s\n' "$candidats" | grep '^R-4\.3\.' | tail -n 1 | cut -f2)
[ -n "$bin" ] || bin=$(printf '%s\n' "$candidats" | tail -n 1 | cut -f2)
if [ -n "$bin" ]; then
  ajouter_au_path "$bin"
  rapport "ajoute au PATH depuis $bin"
  exit 0
fi

# --- Linux (session cloud) : installation par apt ---------------------------
if command -v apt-get >/dev/null 2>&1; then
  echo "Installation de R (r-base-core), 1 a 2 minutes..." >&2
  if installer_apt Rscript r-base-core; then
    rapport "installe par apt ; la CI reste la reference pour R 4.3.1"
    paquets_application
    exit 0
  fi
fi

echo "ATTENTION : R est introuvable et n'a pas pu etre installe. Les tests (tests/test_reproductibilite.R) et le moteur ne peuvent pas etre executes dans cette session."
exit 0
