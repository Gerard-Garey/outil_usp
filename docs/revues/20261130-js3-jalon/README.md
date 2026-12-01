# Jalon JS3 : relevés (ouverture le 30/11/2026)

Pièces des étapes 3a, 3b et 4 de la fiche « Jalon JS3 » (§ 3 de `docs/feuille-de-route.md`), PR #639. Décisions : E-30/11 (Q-82), § 4.

## Batterie sous Windows (étape 3a) : acceptée sur les sept cas

- Le matin du 30/11/2026, le mainteneur n'avait pas accès au poste Windows et a demandé d'avancer sur le reste en attendant.
- L'étape 3a (critère de l'ADR 0006, annotation du 14/11, note du 25/11 ; Q-82-4 (a)) a été **faite le 30/11/2026, de 19:26:22 à 19:36:41 UTC**, au poste, par une session locale, au SHA de la batterie `fc023a3` (md5 conformes) : `poste-windows/README.md`.
- **Verdict : accepté sur les sept cas**, sans PF-1. Seules les deux feuilles connues de `premium_interieur` (réplication bootstrap 483, `BP` 1,814e-06 et `BP79` 1,779e-06) dépassent le seuil ; elles sont expliquées par le point 5. Les feuilles de S10 et d'A5, mesurées au poste pour la première fois, restent sous le seuil, ce qui vérifie l'hypothèse du 82e point. Les sept σ_USP sont ceux des références. `test_perequation.R` (22/22) et `test_bartels.R` (29/29) sont verts sous Windows.
- Droit `workflow` (point facultatif, PF-4) : le jeton de `gh` n'a pas la portée `workflow` ; pour le jeton de Git Credential Manager, c'est non déterminé.
- **Décisions du mainteneur du 30/11/2026 au soir**, à la session locale, après la batterie :
  - pas de séance 3b au poste : `\dateconsultation` **reste au 25/11/2026** et `docwriter` (étape 5) part sans attendre ;
  - rappels du 78e point : non faits ;
  - règlement d'exécution (UE) 2015/2013 : ajouté à la liste E11 de `CONVENTIONS.md` pour les prochaines séances, mais **son entrée n'est pas ancrée sur `\dateconsultation`** tant que la date reste au 25/11, parce que l'acte n'a pas été consulté ce jour-là (il l'a été le 29/11 pour A5 et le 30/11). C'est un écart à Q-82-5 (a), qui supposait la date déplacée au 30/11. L'ancrage se fera au premier déplacement de la date ;
  - sortie du brouillon de la PR #639 au terme des étapes 5 à 9.
- L'étape 3b (consultation des sources d'E11 et du règlement d'exécution (UE) 2015/2013, Q-82-5 (a) ; dernière veille de #463) a été **faite le 30/11/2026, de 07:59:42 à 08:24:14 UTC**, par une session enfant de l'environnement « Accès complet », sur accord du mainteneur : `etape-3b-sources.md`. **Aucun fait nouveau** et pas de PF-3. Légifrance et la page de l'ACPR ont répondu HTTP 403 ; elles ont été lues par substitut (base LEGI de la DILA ; PDF de l'avis, identique à l'octet près). **Décision du mainteneur** : `\dateconsultation` reste au 25/11/2026 (E11 stricte). *(Écrit le 30/11 au matin, avant les décisions du soir ci-dessus :)* une lecture directe au poste pourrait la déplacer, et `docwriter` (étape 5) attendait la visite. Le soir, le mainteneur a renoncé à la séance au poste : `docwriter` est passé le 01/12/2026 sans attendre (`e48bf71`), date inchangée.
- Les relevés ci-dessous **ne valent pas** le critère de l'ADR 0006. Ils établissent la non-régression sous Linux au SHA de la batterie. Ils n'établissent rien sur le poste (précédent : `../20261126-jalon-3.1.1/README.md`).

## Relevé en session cloud (`session-cloud/`)

- **SHA de la batterie** : `fc023a370359d93015730515c0d94b5045fb62ce` (commit `repo:` `Version: 4.0.0`). Arbre propre (`environnement.txt`).
- **Plateforme** : Linux, R 4.3.3 (2024-02-29), `LC_ALL=C.UTF-8`, quatre processus ; paquets `openxlsx`, `plotly`, `shiny` et `zip` absents.
- **md5** :
  - `R/engine.R` : `393cfe9d2ff8b4c1f355baf681a83740`, celui de `main` `5320788` ;
  - `R/charger_moteur.R` : `5ed6226c768d5ad781ea03a7306ccc11`, inchangé depuis 3.1.1.
- **Codes de sortie et heures UTC** (`codes_de_sortie.txt` ; sorties complètes dans `test_reproductibilite.txt`, `comparer_references.txt` et `test_unitaires.txt`) :

| Commande | Fenêtre (UTC) | Code | Résultat |
|---|---|---|---|
| `Rscript tests/test_reproductibilite.R` | 06:52:32 → 07:03:59, enchaînées | 0 | sept cas `CONFORME`, 0 feuille non strictement identique, écart maximal 0 |
| `Rscript tests/comparer_references.R --deux-parts` | (même fenêtre) | 0 | sept cas : part non numérique vide, part numérique 0 feuille, écart maximal 0 |
| `Rscript tests/test_unitaires.R --parallele` | (même fenêtre) | 0 | 67 fichiers ; 4 590 assertions, 4 590 ok, 0 échec, 0 échec attendu, 0 succès inattendu |

- **σ_USP** par cas : identiques aux références au bit.

| Cas | Feuilles | σ_USP |
|---|---|---|
| premium | 58 061 | 0,1114524114 |
| reserve1 | 58 060 | 0,1073524114 |
| reserve2 | 18 747 | 0,0497764613 |
| premium_ii6 | 58 061 | 0,1483524114 |
| premium_net | 58 061 | 0,1032524114 |
| premium_interieur | 66 150 | 0,0871308679 |
| reserve2_trapeze | 18 574 | 0,0475797067 |

- **Assertions sautées** : les assertions qui demandent `shiny`, `plotly`, `openxlsx` ou `zip`, absents de la session (« [saute] » dans `test_unitaires.txt`). La CI les exerce (voir plus bas). Le total de 4 590 est donc inférieur à celui de la revue finale d'A5 (4 843), qui avait les paquets.
- **Relevés informatifs de Q-82-4 (a), sous Linux** : `test_perequation.R` (chemin d'A5) donne 22 assertions ok, et `test_bartels.R` 29 assertions ok. Sous Windows, ils restaient à relever à l'étape 3a *(relevés depuis : 22/22 et 29/29, `poste-windows/README.md`)*.
- **Nombre de feuilles** : il diffère de celui du jalon 3.1.1 (57 022 pour premium). L'écart vient des feuilles ajoutées par S10 (Bartels, #386) et du champ `metadata$activite_perequation` d'A5 (patch non numérique `fa83766`). À la date de ce relevé, aucune de ces feuilles n'avait été mesurée au poste ; qu'elles restent sous le seuil était une *hypothèse* (82e point), *vérifiée depuis par l'étape 3a* (`poste-windows/README.md`).

## CI sur le SHA de la batterie

Exécution 46367240971 (pull request #639) : trois lots de tests unitaires, « Reproductibilité et concordance », témoin `openxlsx` et archive `zip`, fiches d'agents, fichiers modifiés, agrégat « Tests du moteur » : tous `success`. CodeQL et « mots-cles-fermeture » : `success`. « Écarts aux références » : sauté, comme prévu.

## Tri ADR 0018

- **Problèmes gardés** : aucun. La batterie et la consultation sont des étapes du jalon, pas des problèmes. La batterie sous Windows est acceptée, sans PF-1 ; la consultation n'a apporté aucun fait nouveau, sans PF-3.
- **Écartés** : aucun. Le relevé au poste ne fait apparaître aucun constat mineur.

## Étapes 5 à 8 (01/12/2026, session locale au poste)

- **Étape 5** : `docwriter` (fiche, circuit 4), brief borné, `e48bf71` : `\versiondoc` 5.2, `\datedoc` 1~décembre 2026, `\dateconsultation` inchangée ; règlement d'exécution (UE) 2015/2013 ajouté à E11 de `CONVENTIONS.md` sans ancrage (décision 3) ; deux entrées de `docs/suivi-documentation/IV.md`. Compilation de contrôle, `concordance_doc_moteur.R --strict` et contrôle ND (sous PowerShell) : code 0.
- **Étape 6** : visa d'`actuary-approfondi` accordé au premier passage, sans renvoi : `etape-6-visa-actuary.md` (rapport intégral et synthèse).
- **Étape 7** : PDF de fin de branche `877e1e5`, compilé depuis `e48bf71` : MiKTeX pdfTeX-1.40.29, 487 pages, une passe, code 0.
- **Étape 8** : `/code-review` (`medium`) de `git diff main...HEAD` : aucun constat sur du code (gel). Deux constats importants sur les relevés, corrigés à l'étape 9 : décompte des feuilles d'enveloppe de #386 dans `poste-windows/README.md` (une feuille, non cinq ; conclusion inchangée) et contradiction sur l'attente de la visite à l'étape 3b ci-dessus. Deux remarques, corrigées aussi : relevé cloud dépassé par 3a (annoté), cases de la fiche JS3 cochées. `audit` et `app-review` non déclenchés.

## Tri ADR 0018 de la revue finale

- **Problèmes gardés** : aucun ; les constats corrigés portent sur les relevés de ce dossier et non sur le `.tex` ou le code.
- **Écartés** (corps de la PR #639) : m1, `\datedoc` sans « er » (contrainte de la zone E10 du contrôle ND, `tests/` gelé ; piste `1\ier~` au mainteneur) ; m2, antécédent de « Elle » dans E11 de `CONVENTIONS.md` ; première regex d'A10 aveugle à `1\ier~<mois>` sans année.
