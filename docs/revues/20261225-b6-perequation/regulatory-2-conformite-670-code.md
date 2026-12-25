*Rédigé par l'agent regulatory (IA). Contrôle aval de #670 (circuit 2, code seulement), 25/12/2026, `a1607a1..3b3d445`, `R/engine.R` md5 `5a1f3129341f2ced5ffa5f5c29d7088f` (identique au tableau de visa). Lecture seule ; `git status` vide.*

# Conclusion

**Les nombres sont conformes. Le visa sur σ_USP peut être demandé.** Il n'y a aucun écart de valeur, de formule, de barème, de facteur NP ou de CDD.

**Quatre écarts de rédaction sont à corriger dans #670 (R-1 à R-4)** ; aucun ne change un résultat. R-1 et R-2 sont des affirmations devenues fausses pour une activité entièrement soumise. R-3 et R-4 présentent la lecture de l'outil sans dire que c'en est une. Je conseille de les corriger **avant** le visa : le tableau relève les md5 de `R/engine.R` et de `R/display_helpers.R`, et il faudra le refaire (315 s selon sa provenance).

Le message `"en_partie"` est exact sur le fond ; seul son début est à refaire (§ 3).

# 1. Verdict par critère (§ 6 de ma lecture, amendé par l'ADR 0024)

| N° | Objet | Verdict | Preuve |
|---|---|---|---|
| 1 | Terme du mélange | **conforme** | exécuté : `identical()` à 0,027 (primes brutes et nettes) et 0,05 (réserves n° 1 et n° 2), aux deux dates |
| 2 | Table sourcée | **conforme** | 0,027 = article 1er, a) ; 0,05 = article 1er, b) de l'acte (UE) 2015/2013, JO L 295 du 12.11.2015, p. 9 ; règle lue sur la table, essai de substitution réussi. « 2,7 % » et « 5 % » restent écrits dans le message `TRUE`, ce que le commentaire de la table signale |
| 3 | Formule B(4), C(4), D(4) | **conforme** | exécuté à T = 8 : 0,1018528021 ; 0,1062228021 ; 0,0271778536. Écarts −0,00437, −0,00133, −0,00133. T = 5 à 7 du tableau : écarts refaits à la main, exacts |
| 4 | Crédibilité, G(2) | **conforme** | barème court, c = 0,81 à T = 8, 1 à T = 10 |
| 5 | Facteur NP, art. 148(3) | **conforme** | 1 sur données nettes ; `reassurance_np` TRUE ou FALSE sans effet, aux deux dates |
| 6 | CDD au 30.1.2027 | **conforme** | absente ou `TRUE` : refus, activité entièrement soumise comprise |
| 7 | Bornes de l'art. 149(2) | **conforme** | aucun plafond ni plancher ajouté ; commentaire explicite |
| 8 | Énumération | **conforme** | refaite : 640 cas, 0 anomalie ; seul XIV-1 change |
| 9 | Non-changements | **conforme**, sur pièces | tableau : 136/136 et 384/384 ; script lu en partie, non relancé |
| 10 | « En partie » | **conforme** ; début à refaire | refus, moyenne pondérée, « choix de perimetre », 149(5) en deux phrases |
| 11 | Valeur mal formée | **conforme** | exécuté pour `"Entierement"` et `NA` ; autres formes par les tests |
| 12 | Trace | **conforme** | annexe et acte sur deux lignes, 149(3) ou (4) avec (5) ; la ligne de l'annexe reste à 5 % / 5,7 % |
| 13 | Dérogations | **conforme** ; bandeau à corriger (R-2) | primes : 0,027 `TRUE`, 0,05 `FALSE` ; réserves : 0,05 `TRUE`, 0,057 `FALSE` |
| 14 | Textes | **écart de rédaction** | aucune formulation proscrite du § 2.3 ; mais R-1 à R-4 |
| 15 | m-40 | **conforme** (code) | assertion à 1e-12 sur les trois écarts, deux textes ; renvoi du `.tex` à venir |
| 16 | m-41, m-42, m-43 | **conforme** | réassurance proportionnelle, activité de l'entreprise dans le segment, date et provisions anciennes ; moyenne pondérée dans le message `TRUE` |
| 17 | Emploi de σ_USP | **sans objet ici** | relève du `.tex` |
| 18 | Avertissement | **conforme** | texte de l'ADR ; exact, que σ soit saisi ou non |

`tests/unitaires/test_perequation.R` : 50 assertions sur 50. Texte des § 3 à 5 de l'art. 149 relu dans les deux consolidations.

**Décisions du mainteneur**

| Décision | Verdict |
|---|---|
| D-1, un état pour le segment | conforme : « provisions des contrats anciens comprises » |
| D-2, date de référence | conforme : dans le libellé, avec le rappel sur les années retenues |
| D-3, données | conforme : « exigences retenues par l'outil », jamais prêtées au règlement |
| D-4, réassurance | conforme : mots de l'acte, sans choix |

**Seconde phrase du 149(5) et art. 110.** #670 ne demande que la seconde phrase. Elle est citée dans le commentaire de la table et dans le message `"en_partie"`. **L'art. 110 n'est cité nulle part dans `R/engine.R`** : ce n'est pas un manquement à #670. Mon critère 14 l'associe à cette phrase au `.tex` et dans l'ADR. Ajout conseillé (R-5).

# 2. Écarts, avec texte proposé

**R-1. Aide de l'application et motif du moteur sur la nature des données : faux si l'activité est entièrement soumise en primes.**
- `app.R`, l. 1003 : « Brutes : sigma standard = sigma brut de l'annexe. » Ici, il vaut 0,027 et non 0,05. La phrase s'affiche juste sous la question de péréquation.
- `R/engine.R`, l. 778-781 (`.nature_erreurs()`) : même affirmation.
- *Application*, après « (B(2)(d)). » : « Activite declaree entierement soumise a un systeme de perequation : l'ecart type de l'acte d'execution remplace le sigma brut de l'annexe. »
- *Moteur*, avant « ; aucune valeur par defaut. » : « ; pour une activite declaree entierement soumise a un systeme de perequation, l'ecart type de l'acte d'execution remplace le sigma brut de l'annexe ».

**R-2. Bandeau du σ saisi.**
- `app.R`, l. 2356-2357, et `R/display_helpers.R`, l. 3826-3828 (rapport figé, vérifié par exécution) : « … et non le paramètre réglementaire **de l'annexe** (même s'il en égale la valeur) ». Pour une activité entièrement soumise, le paramètre réglementaire est celui de l'acte.
- *Remplacement* : retirer « de l'annexe » aux deux endroits. La phrase devient vraie dans tous les cas. Vérifier qu'aucun test ne cite l'ancien texte.

**R-3. Message `TRUE`** (`R/engine.R`, l. 1194 et suivantes). Il affirme que le paramètre standard du mélange « est » celui de l'acte. Or l'acte vaut pour la formule standard ; son emploi dans le mélange de l'annexe XVII est la lecture de l'outil (E4).
- *Remplacement* : « … 5 %% pour le risque de reserve **; lecture retenue par l'outil**). Activite soumise en partie seulement : … »

**R-4. Tableau de visa, « En bref ».** Exact et lisible, mais il ne dit nulle part que le mélange repose sur une lecture. Le mainteneur va viser cette pièce, qui sera versée au dossier. À corriger dans `tests/tableau_perequation_entiere.R`.
- *Ajout après « Ce qui change »* : « **Lecture retenue par l'outil** (décision CV-10). L'article 149, paragraphe 5, du règlement délégué permet de remplacer l'écart-type des activités soumises par un paramètre propre, et l'autorité de contrôle peut l'exiger. Les articles 218 et 220 et l'annexe XVII ne citent pas l'article 149 : appliquer la méthode de l'annexe XVII avec l'écart-type du règlement d'exécution est une lecture, non une prescription. »

**R-5. Facultatif, commentaires de la table** (`R/engine.R`).
- « l'autorite de controle peut l'exiger (seconde phrase ; art. 110 de la directive) ».
- « aucune modification ni abrogation relevee au 29/11/2026 » : ajouter « et au 25/12/2026 (docs/revues/20261225-b6-perequation/) ».

# 3. Message `"en_partie"`

**Je partage l'avis de `coder`** : la parenthèse initiale est abrupte, et aucun autre refus ne commence ainsi. Le défaut vient de l'ADR 0024, point 8, qui la demande. Remplacer le début :

> « Activite declaree soumise en partie seulement a un systeme de perequation (activite_perequation = \"en_partie\") : pour %s, le parametre standard est alors la moyenne, ponderee par les mesures de volume, … »

La suite ne change pas. La sous-chaîne `(activite_perequation = "en_partie")` est conservée, donc un test qui la cherche reste valable. Si R-5 est retenu, finir par : « et l'autorite de controle peut les exiger (art. 110 de la directive 2009/138/CE). » `architect` doit aligner les mots « précédé de » au point 8 de l'ADR.

# 4. À traiter hors de ce diff

- `README.md`, l. 110-114, dit encore « TRUE refuse, hors du domaine » : faux après #670, déjà prévu au commit `docs:`.
- Le `.tex` : critères 14 (art. 110), 15 et 17, à contrôler après `docwriter`.

**Tri (ADR 0018).** R-1 à R-5 relèvent du périmètre de #670 : aucune issue nouvelle proposée. Aucun constat hors périmètre.

# 5. Limites

- **Non fait** : application au navigateur (`app-review`), script du tableau, autres batteries.
- **T = 10** : seul c = 1 est vérifié par exécution ; la ligne d'effet à zéro n'a pas été relancée.
- **Acte (UE) 2015/2013** : valeurs comparées à ma lecture du matin, texte non rechargé.
- **Statut** : `complet` sur le périmètre demandé.

Fichiers : `/home/user/outil_usp/R/engine.R`, `/home/user/outil_usp/app.R`, `/home/user/outil_usp/R/display_helpers.R`, `/home/user/outil_usp/tests/tableau_perequation_entiere.R`, `/home/user/outil_usp/docs/tableaux/20261225-issue670-perequation-entiere.md`.
