*Rédigé par l'agent `actuary-approfondi` (IA), seconde revue de version 4.0.0, étape 2, le 26/12/2026.*

# Complément à l'inventaire `actuary-1` : lectures achevées, décisions A-85 à A-91

Ce fichier complète `actuary-1-inventaire.md`, qui n'est pas modifié. Recensement sans jugement ; mêmes abréviations. Diff `c24c922..568f802`.

## 1. Liste de lecture mise à jour

**Désormais lu en entier**
- Diff de `docs/latex/doc_tests_usp.tex`, par tranches de branche (B1 à B3, B4, B5, B6) : passages retirés compris, lignes ajoutées sans coupure. Forme employée : diff par mots pour B1 à B3 et la fin de B6 ; diff par lignes, retraits et ajouts, pour le reste.
- Diff de `docs/suivi-documentation/` (`I`, `II`, `III-H`, `III-M`, `IV`, `annexe`), sans coupure.
- Rapports de B4 et B5 d'`audit`, `coder`, `docwriter`, `app-review` et `regulatory`, et `actuary-6` et `actuary-7` de B4. Contrôle fait : aucune ligne de ces rapports ne dépasse 700 caractères, seuil le plus bas des coupures ; la réserve de la partie 1 du premier rapport est donc sans objet pour eux. Le passage manquant de `docwriter-fin-de-branche` (B4) a été lu, ainsi que les deux longues lignes d'`actuary-6` (B5).
- `actuary-2-specification-document.md` (B5), § 0 à § 7.

**Reste lu en partie** (hors de cette relance)
- `docs/references/inventaire-non-relu.md` (environ la moitié du diff) ; feuille de route (tranches ciblées) ; état final de la revue précédente (fiches CV-n non lues) ; § 8 d'`actuary-2` (B5), dont les textes ont été lus dans le `.tex`.

**Non lu**, conformément à la relance : `.tsv`, `editions.json`, essais, PDF. Non lus non plus : tableaux #659 des quatre autres cas.

## 2. Décisions nouvelles

A-85 à A-88 viennent du `.tex` et du suivi de B6, A-89 de B2 : probablement recensées aussi par `regulatory`, à dédoublonner. A-90 et A-91 sont de B5.

| N° | Décision (une phrase) | Auteur | Date, SHA ou PR | Consignée | Domaine | Ce qu'elle engage |
|---|---|---|---|---|---|---|
| A-85 | Pour une activité déclarée entièrement soumise, la conformité d'un σ standard saisi se juge contre l'écart-type de l'acte et non contre l'annexe XIV : 0,027 (primes) et 0,05 (réserve) sont conformes, 0,05 et 0,057 ne le sont plus. | `actuary-approfondi`, `architect` (ADR) ; auteur exact à confirmer au lot de `regulatory` | 25/12/2026 ; `4a5ffa7` ; PR #684 | ADR 0024, point 7 (l. 177 et suivantes) ; tex l. 3164 | fond (`regulatory`) ; code | verdict de conformité de la trace réglementaire |
| A-86 | Le reste de la méthode est appliqué sans changement à cette activité (barème court, facteur NP de 100 %, règle de la couverture qualifiante), et les bornes de l'article 149, § 2, ne sont pas appliquées à σ_USP. | `regulatory` et `actuary-approfondi`, dans le cadre de CV-10 | 25/12/2026 ; `4a5ffa7` | ADR 0024 (E8, l. 131 et 132) ; tex l. 2839 ; `CONTEXT.md:241`, *Avoid* | fond (`regulatory`) | valeur de σ_USP en XIV-1 |
| A-87 | L'outil ne compare pas le σ estimé à la valeur de l'acte ; il pose un avertissement sur tout résultat abouti, jamais sur un refus. | `actuary-approfondi` | 25/12/2026 ; `4a5ffa7` | ADR 0024 (l. 144) ; tex l. 2923 ; `R/engine.R:849` et `:18479` | fond (`actuary`) ; code | seule protection contre une déclaration fausse, qui abaisse σ_USP |
| A-88 | Le document présente la lecture contraire comme écartée par l'outil et non démentie par le texte, et retire l'ancien argument du « chemin qui abaisse σ_USP » comme motif de rejet, l'effet restant chiffré. | `regulatory` (point D-5), `docwriter` | 26/12/2026 ; PR #684 | ADR 0024 (l. 33) ; tex l. 2836 ; suivi `I.md` (texte retiré cité en entier) | fond (`regulatory`, `actuary`) | façon dont le dossier expose une lecture défavorable |
| A-89 | La première limite du trapèze n'est plus le statut de la formule, désormais publiée (acte 2016/467), mais les trois termes indéfinis pour I > J, que seule la convention (B) de l'outil fixe. | `regulatory` (texte T9), complété par `docwriter` (trois termes et non deux) | 24/12/2026 ; PR #680 | ADR 0005, annotation du 24/12/2026, point 4 (l. 391) ; tex l. 16890 ; suivi `III-M.md` | fond (`regulatory`) | ce que le dossier reconnaît comme non prescrit sur un trapèze |
| A-90 | La réserve sur la réserve n° 1 a un siège unique (`sec:t8`), rappelé là où une loi est dite exacte ; les fiches Breusch-Pagan, White, Goldfeld-Quandt et Brown-Forsythe n'en portent pas de rappel, et le document n'annonce pas la mesure à venir (#676). | `actuary-approfondi` (siège, silence sur #676) ; rappels étendus à son visa | 25/12/2026 ; `4614634`, `fe523c5` | doss. B5, `actuary-2`, § 2.4, et `actuary-5`, § 4.1 ; tex l. 8638 | fond (`actuary`) ; documentation | ce que voit le lecteur d'une fiche dont le niveau n'est pas établi en section C |
| A-91 | Le prix en puissance des p de famille se lit sur les puissances brutes, la comparaison des gains en excès sur le niveau étant retirée (m-13). | `actuary-approfondi` | 25/12/2026 ; `0398b54` | tex l. 20353 ; suivi `III-M.md` | fond (`actuary`) | conclusion : la ligne de famille est moins souvent sous α que l'événement « au moins un membre » |

## 3. Corrections et précisions aux lignes A-1 à A-84

Aucune ligne n'est à retirer.

| Ligne | Correction |
|---|---|
| A-29 | Le suivi (`II.md`) garde l'ancien tableau en entier, valeurs à π̂_t variable comprises ; sa lecture (Durbin-Watson conservateur dans ce régime, 0,090 à 0,10) n'est plus au document. |
| A-41 | À étendre : le traitement des volumes en covariables fixes est lui aussi dit de l'outil, et non plus du « modèle réglementaire » (`fiche:leviers`, V16 corrigée par `regulatory`, `4614634`). |
| A-67 | Ajouter le rapport de vraisemblance sur δ : la phrase « c'est la loi simulée qu'il faut employer », prêtée à Crainiceanu et Ruppert, est retirée ; le constat de simulation de l'outil reste. |
| A-79 | Ajouter Q1 (mainteneur, 25/12/2026) : `TRUE` garde son sens de 4.0.0 (« soumise, sans précision ») et reste refusé en XIV-1, avec la demande de préciser ; `"entierement"` et `"en_partie"` s'ajoutent. C'est ce qui tient la condition du numéro 4.1.0. |
| A-80 | Préciser le remède écrit : réduire T, ou le triangle avant de le fournir en réserve n° 2 ; si moins de cinq années relèvent du régime, « l'exigence ne peut pas être tenue », ce que l'outil ne contrôle pas. |
| A-83 | Préciser : deux causes, deux messages (`.engine_champ_trace()`, `R/engine.R:19664`) ; champ absent, objet antérieur ; champ présent mais non recevable, `NULL` compris, objet altéré. |

## 4. Signalements ajoutés, sans jugement

12. **Argument retiré avec Bartels.** Le document disait que cette ligne apportait « l'opérance au seuil 0,05, où les suites sont inopérantes à π̂_t constant ». Le passage est retiré comme sans objet (suivi `III-H.md`). Je n'ai pas trouvé, dans les pièces lues, de discussion de cet effet de CV-17 au seuil 0,05.
13. **Portée du signalement 9.** A-90 et A-91 ne sont pas non plus dans un ADR ni au § 4 de la feuille de route ; elles le sont dans les rapports, le `.tex` ou le suivi. Aucune décision « nulle part ».

## 5. Retour

- **Statut** : `complet` pour la relance ; les lectures partielles restantes (partie 1) sont hors de sa demande.
- **Résultat** : 7 décisions nouvelles, soit 91 au total (A-1 à A-91) ; six lignes précisées ; aucune retirée.
- **Preuves** — *vérifié* : passages retirés et ajoutés du `.tex` et du suivi lus ; emplacements relevés par Grep ; absence de rappel dans les quatre fiches d'A-90 cherchée sur les 70 lignes qui suivent leur étiquette. *Hypothèse* : auteurs d'A-85, A-86 et A-88, déduits de l'ADR 0024 et du suivi. *Non vérifié* : aucune mesure relancée.
- **Informations manquantes** : aucune. **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun. **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : dédoublonner A-85 à A-89 avec l'inventaire de `regulatory`.
