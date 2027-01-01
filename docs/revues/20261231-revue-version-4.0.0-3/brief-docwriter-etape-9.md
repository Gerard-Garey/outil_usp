# Passage unique de docwriter (règle 9), troisième revue de version 4.0.0

- Dépôt : `/home/user/outil_usp`, branche `claude/revue-version-4.0.0-3` ; tu n'y écris pas. Clone-le dans le dossier que te donne la session, puis `git config user.name Claude`, `git config user.email noreply@anthropic.com`. Si le commit de #771 n'y est pas encore (`git log --grep 771 --oneline -- R/engine.R`), le code final se lit à `git show origin/claude/regeneration-764:R/engine.R` (md5 `3a07c6041b1b2d42bb4a5df9c7d5c098`).
- Un commit `docs:` par issue dans ton clone, `.tex` et `docs/suivi-documentation/` seulement, renvoi « (Refs #N) », aucun mot-clé de fermeture, sans PDF ; pied des messages : `Claude-Session: https://claude.ai/code/session_01TA5STLuujiLoX6WBiV63MZ`. La session reprend tes commits. Ne touche ni README, ni CONTEXT.md, ni ADR, ni code.
- Compile pour contrôle (skill `compiler-doc`, mode contrôle), `LC_ALL=C.UTF-8 Rscript tests/concordance_doc_moteur.R --strict` à 0 écart, `tests/controle_doc_nd.R`.
- Chaque affirmation sur le code : lue dans le moteur final ou mesurée par toi (commande et sortie). Dossier `D` = `docs/revues/20261231-revue-version-4.0.0-3/`.

## À écrire, une issue par commit
1. **#749** lignes et colonnes masquées : `D/coder-4` (« Surface d'impact » : lignes à 8d6f2ac7, à recaler ; ne pas écrire « R13 »), limites dictées `D/actuary-5` § A.8 (texte dicté : à poser dans son contexte, à signaler) et les quatre points qui suivent, `D/actuary-6` § 4 (écarter une année est un choix de données à documenter, art. 219(1)(e)).
2. **#764** formules sans résultat enregistré : `D/actuary-8` § 1 (« Le document devra dire »), `D/actuary-9` (surface documentaire, XlsxWriter et 0, recalcul forcé, mélange rare 0,0993 au lieu de 0,1115), `D/actuary-10` § 3 (formule matricielle, limite décidée par le mainteneur) ; la phrase « aucune forme refusée n'a été trouvée dans les classeurs mesurés… » devient fausse.
3. **#771** T, delta_equiv, theta_equiv en integer64 : `D/coder-7`, `D/coder-7b`, `D/actuary-9`, `D/actuary-9b`.
4. **#770** information « aucune colonne t » : `D/coder-6` (trois passages), dont « ce champ est vide pour un fichier […] sans colonne t », devenu faux.
5. **#763** deux limites du CSV (vecteur en ligne à virgules décimales ; fichier coupé dans sa dernière valeur) : issue, et `docs/revue-de-version.md`, rubrique 4, `actuary-3` m-1 et `actuary-3b` m-8.
6. **#772** quatre limites : trapèze titré V1 à V6 puis « Total » ; ligne recouverte par une fusion « contenu gardé » ; série sans colonne d'années suivie d'un total (et `D/actuary-10` § 1, « À savoir ») ; grille à 15 chiffres, empreinte différente (`D/app-review-2` m-2). Sources : `D/actuary-8` § 3, `D/audit-4` § mineurs.
7. **#751** fiche `mw:m3cor`, **#754** mentions « sans script versionné » : `D/actuary-11-avis-754-751.md`, §§ 1 à 3, scripts sous `D/mesures/actuary-11/` ; deux passages y sont jugés faux en général et se corrigent ici : volume aberrant de Pitman (`fiche:student-pente`, rubrique 2) et plancher des suites sur ratios bruts (`fiche:suites-ratios-bruts`, rubrique 6).
8. **#753** Mann-Kendall au-delà de 8 années : issue ; `docs/revue-de-version.md`, CV-7 ; `D/actuary-2` AP-1 et `D/mesures/actuary-2/`. Indication avec ses conditions, statut de constat de simulation indicatif.
9. **#756** péréquation en réserve n° 2 : `D/regulatory-2` G-2, solution 1 (texte proposé par `regulatory` ; à signaler comme dicté), `sec:segments`.

`\datedoc` et `\versiondoc` selon CONVENTIONS.md ; `\dateconsultation` : ne pas y toucher (gel). Rends : SHA et objet de chaque commit, textes dictés et leur auteur, mesures, constats hors périmètre.
