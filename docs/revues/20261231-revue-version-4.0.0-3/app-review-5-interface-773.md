# Revue du diff d'interface de #773

**Conclusion : conforme.** Aucun écart bloquant, majeur ou mineur sur le diff. Les trois remarques ci-dessous sont facultatives et ne retiennent pas le commit. Une phrase du `.tex` est à compléter (surface documentaire). Aucune issue à proposer.

## Base vérifiée
- Clone à `3a961ba1`, patch `056656228aaec8dc42072a0cce8d175a`. `app.R` a pour md5 `8d6c1c0e7fa84ea9a87206e6809c851d`, avant les mesures et après.
- `R/` n'est pas touché : `engine.R` `3a07c604…`, `display_helpers.R` `adba1724…`, soit les md5 de la revue finale.
- Mesures : Chromium 159.0.8154.112 (Playwright), un seul processus R, B = 199. Aucune erreur JavaScript.
- Je n'ai pas relancé les tests. J'ai lu les journaux présents dans le scratchpad :
  - avec la correction : partie 1, 199 ok ; partie 2, 282 ok ;
  - sans la correction (`773_partie2_sans.log`) : 5 échecs, tous sur #773. Le critère « tests qui échouent sans la correction » est donc rempli d'après ce journal.

## C-1, import refusé : corrigé

| Scénario (navigateur) | Constat |
|---|---|
| Série sans colonne t avec ligne de total, puis trois refus de suite (colonne manquante, fichier vide, 41 années) | un seul motif affiché, le dernier ; l'information « Aucune colonne t… 9 lignes » reste dessous ; grille inchangée |
| Puis calcul | T = 9 et σ_USP = 0,0466, sans changement. L'information est toujours dans l'onglet Données |
| Série rangée par t (`inv_t.csv`), puis refus | information de rangement gardée |
| Triangle avec cellules sous la diagonale, puis refus (lecture, fichier vide, cellule manquante, 41 x 41) | un seul motif, avertissement gardé, grille inchangée ; encore là après calcul (σ_USP = 0,0595) |
| Import accepté avec avertissement | l'information du nouveau fichier remplace l'ancienne (9 lignes, puis 8) ; σ_USP = 0,0582 |
| Import accepté sans avertissement, puis refus (série et triangle) | statut vert, puis refus seul : rien de l'ancien fichier ne revient |
| Réinitialisation, puis refus (série et triangle) | statut effacé, puis refus seul |
| Passage de la série au triangle et retour | chaque famille garde son statut, sans mélange |
| Démarrage sur `usp_donnees_LN.csv` et `usp_donnees_MW.csv` avec avertissement, puis refus | information affichée une seule fois, dans le bloc orange du démarrage ; effacée par l'import accepté suivant |

Aucun débordement de page à 800, 1024, 1280, 1366 et 1920 px, avec le bloc de refus affiché.

## H-1, aide sous σ standard : corrigé
- L'aide est masquée quand la case est décochée. Elle apparaît juste sous le champ (15 px) quand elle est cochée, et disparaît quand on la décoche.
- Elle est lisible partout, en 14 px et sans débordement : 7 lignes à 800 px, 5 à 1024, 4 à 1280, 3 à 1366, 2 à 1920.
- En `en-US` : « 0,08 » donne 008 et σ_USP = 3,2972 sans refus. « 0.08 » donne 0,0500. Le comportement du moteur n'a pas changé et aucune borne n'a été ajoutée, comme le demande l'issue. Les 3,3501 de l'issue viennent d'un autre jeu de données.

## Libellé « Avertissements sur les donnees conservees : »
**Clair, à garder.** Il reprend les mots de la phrase du dessus (« donnees courantes conservees »). On ne peut donc pas attribuer l'avertissement au fichier refusé. Le titre en gras et la puce le séparent du motif.

## Remarques facultatives
Critère ADR 0018 pour les trois : aucun.
1. **Deux blocs d'avertissements voisins.** Le bloc orange juste dessous (« Avertissements : », `validation_live`) porte aussi sur les données conservées. « Avertissements de lecture des donnees conservees : » distinguerait mieux les deux.
2. **Exemple de l'aide.** « 110,5 devient 1105 » vient des montants de la grille. Sous σ standard, « 0,08 devient 8 » parlerait davantage. Le texte commun reste juste, et un test impose aujourd'hui le même texte aux deux endroits.
3. **Information non recalculée après correction à la main** (comportement antérieur). Après avoir corrigé la ligne t = 9 dans la grille, l'écran dit toujours « Les 9 lignes ont ete prises… ». D'après le code, il en irait de même après « Retirer la derniere ligne » (non mesuré). L'information décrit la lecture du fichier et pèche par excès de prudence.

## Points de contrôle (revue sur diff)

| Point | Verdict |
|---|---|
| Disposition, calcul sur clic seul | conforme : aucun import ni refus n'a lancé de calcul |
| Onglet Données | conforme : aucune donnée modifiée par un refus |
| Tests, graphiques, calibration, rapport figé | non touchés par le diff, non remesurés |
| Aucun calcul hors du moteur | conforme : le diff ne pose que des textes et reprend tels quels les avertissements du moteur |
| Messages | conforme : aucune erreur R brute à l'écran ; la cause R du fichier vide va au journal |

## Surface documentaire
- `docs/latex/doc_tests_usp.tex`, l. 5476-5481 : la « seule forme » d'un refus d'import y est décrite comme le motif suivi du texte du moteur. Cette description est désormais incomplète : il manque les avertissements de lecture des données conservées, affichés dessous, pour les séries comme pour le triangle. Rappel borné de `docwriter`.
- Je n'ai trouvé l'aide sur la virgule ni dans le `.tex` ni dans le README : rien à corriger de ce côté.

## Hors périmètre
- À 800 px, le bouton « Export Excel » recouvre une partie de « Export CSV », et le champ « Importer » une partie d'« Export Excel » (`refus_800.png`). Ces boutons ne sont pas touchés par le diff. Mineur, critère ADR 0018 : aucun.

## Pièces
Dossier `/tmp/claude-0/s/250433500012/scratchpad/app773/`, hors du dépôt. Scripts à verser avec ce rapport :
- `/tmp/claude-0/s/250433500012/scratchpad/app773/s.js` (md5 `124d5a45a58578fc5ef1270ff4f7474e`), lancé par `node s.js en`, `fr` puis `dem`. Entre `fr` et `dem`, je n'y ai ajouté que des imports de triangle au mode `dem`.
- `/tmp/claude-0/s/250433500012/scratchpad/app773/gen.py` (md5 `22e2bb2928935475f24686d0e47147d6`). Il ne produit pas `mw_trou.csv` ni `mw_41.csv`, générés par une commande à part : ces deux fichiers sont à verser avec lui.
- Fichiers d'essai : `/tmp/claude-0/s/250433500012/scratchpad/app773/data/`
- Captures : `/tmp/claude-0/s/250433500012/scratchpad/app773/mes/`

L'application est arrêtée, les fichiers de démarrage sont retirés du clone et le dépôt n'a pas été modifié.
