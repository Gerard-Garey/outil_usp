> *Rapport de `regulatory` (IA), 26/12/2026, versé tel quel.*

*Rédigé par l'agent regulatory (IA). Contrôle de conformité final de B6 (circuit 2, règle 10), hors `.tex`, 26/12/2026. Objet : `origin/main...3485132`, lu dans `/tmp/claude-0/s/471224103984/scratchpad/rf`, `R/engine.R` md5 `028bd6e01248871ea0463f594504b4e1`. Lecture seule : aucun fichier du dépôt n'est modifié.*

# Conclusion

**Conforme. Je n'ai relevé aucun écart au texte dans le code ni dans les documents hors `.tex`.**
- R-1 à R-5 sont soldés.
- Aucune formulation proscrite (§ 2.3 de ma lecture) n'est employée dans `R/`, `app.R`, le README, `CLAUDE.md`, `.claude/`, `CONTEXT.md` et l'ADR 0024. Dans ces deux derniers, elles n'apparaissent que pour être proscrites, écartées ou attribuées à la lecture adverse.
- Deux mineurs de tenue de dossier restent (§ 3), sans portée réglementaire.
- Restent dus au `.tex` : critères 14 (seconde phrase du 149(5) avec l'art. 110), 15 et 17.

# 1. Solde de R-1 à R-5

| N° | État | Preuve |
|---|---|---|
| R-1, nature des données | **soldé** | `app.R` (aide sous la question) et `.nature_erreurs()` du moteur disent que l'écart-type de l'acte remplace le sigma brut de l'annexe |
| R-2, bandeau du σ saisi | **soldé** | « de l'annexe » retiré dans `app.R` et `R/display_helpers.R` ; l'ancien texte ne subsiste que dans deux assertions d'absence (`test_application_partie_2.R`, l. 1283-1284) |
| R-3, message `TRUE` | **soldé** | message exécuté : « … 5 % pour le risque de reserve ; lecture retenue par l'outil » |
| R-4, tableau de visa | **soldé** | paragraphe « Lecture retenue par l'outil … une lecture, non une prescription » présent dans le tableau et dans le script (l. 671) |
| R-5, facultatif | **soldé** | art. 110 dans le commentaire de la table et dans le message `"en_partie"` ; relevé « et au 25/12/2026 » avec renvois |
| Message `"en_partie"` (§ 3 du rapport 2) | **soldé** | début et fin conformes à ma proposition ; ADR 0024, point 8, aligné |

# 2. Matrice

L'art. 149, § 3 à 5, et les hypothèses de l'annexe XVII ont été relus dans la consolidation du 14.11.2024. Dans celle du 30.1.2027, le § 5 et les hypothèses ont été relus et sont identiques. Le texte des § 3 et 4 de cette dernière est repris de mes lectures antérieures.

| Texte | Code ou document | Verdict |
|---|---|---|
| Règlement d'exécution (UE) 2015/2013, article 1er, a) et b) : 2,7 % / 5 % | `SYSTEMES_PEREQUATION` : 0,027 et 0,05, sources en commentaire ; mêmes valeurs dans README, règle du moteur, `CONTEXT.md` et ADR | **conforme** (acte comparé à ma lecture du 25/12, non rechargé) |
| Art. 149(3)-(4), premier alinéa : « en lieu et place » de l'annexe XIV | `"entierement"` : σ standard réglementaire = valeur de l'acte ; `sigma_annexe` garde 5 % / 5,7 % sur sa propre ligne | **conforme** |
| Annexe XVII, B(4), C(4), D(4), avec l'écart-type de l'acte | exécuté à T = 8, aux deux dates : 0,1018528021 ; 0,1062228021 ; 0,0271778536. Avec `FALSE` : 0,1062228021 ; 0,1075528021 ; 0,0285078536 | **conforme** ; rattachement = **interprétation** tranchée par CV-10 et présentée comme telle |
| Art. 149(3)-(4), second alinéa (σ′) | `"en_partie"` : refus, σ′ décrite, « choix de perimetre de l'outil » ; `TRUE` et absence : refus citant σ′ | **conforme** |
| Art. 149(5), deux phrases, et art. 110 de la directive | commentaire de la table, message `"en_partie"`, `CONTEXT.md`, ADR : « permet », « peut l'exiger » | **conforme** |
| Art. 218, 220 et annexe XVII, muets sur l'art. 149 | formule « ne citent pas l'art. 149 » dans la table, l'ADR, `CONTEXT.md` et le tableau ; lecture adverse « écartée par décision, non démentie » | **conforme** |
| Annexe XVII, G(2) : barème court | c = 0,81 à T = 8 | **conforme** |
| Art. 148(3) ; art. 148(4)-(5) au 30.1.2027 | facteur NP de 1 ; `cdd_qualifiante = TRUE` refusée en réserve n° 1, activité entièrement soumise comprise (exécuté) | **conforme** |
| Art. 149(2), bornes de l'écart-type de l'acte | aucune borne posée sur σ_USP ; commentaire et ADR (E8) explicites | **conforme** |
| Mots de l'acte (frais médicaux **et** réassurance proportionnelle) ; « activités d'une entreprise … dans un segment s » | `LIBELLE_ACTIVITE_PEREQUATION`, trois définitions, aide d'`app.R`, `CONTEXT.md` ; D-4 laissé ouvert | **conforme** |
| Exigences de données, absentes de l'annexe XVII | avertissement et aide : « Exigences retenues par l'outil, a la charge de l'entreprise » | **conforme** (choix de l'outil dit comme tel) |
| README, l. 94 et 105-125 | trois états, `TRUE` refusé, « lecture retenue par l'outil », « choix de perimetre » ; « hors du domaine » pour la seule CDD, ce qui est admis | **conforme** |
| `CLAUDE.md` et `.claude/rules/moteur.md` | table sourcée ; règle et valeurs exactes ; « lecture retenue par l'outil » | **conforme** |
| `CONTEXT.md` ; ADR 0024 ; annotations des ADR 0019 et 0022 | texte et interprétation séparés (E1 à E8) ; motif de l'ADR 0022 annoté « contesté » | **conforme** |
| Annexe XVII, B(2)(g)(i) et C(2)(e)(i) : « relation linéaire proportionnelle » | sous-titre H1, « (lecture de l'outil) » | **conforme** : le texte n'écrit ni l'équation ni β constant |
| B(2)(g)(ii) et C(2)(e)(ii) : « relation quadratique » | sous-titre H2, « (lecture de l'outil) » | **conforme** : le texte n'écrit pas la formule à cet endroit |
| B(2)(g)(iv) et C(2)(e)(iv) : « l'estimation de la vraisemblance maximum est adéquate » | sous-titre H4, « lecture de l'outil, non du texte » | **conforme** : le texte ne parle ni d'indépendance ni d'autocorrélation |
| Citations `ref` des groupes | inchangées ; B(2)(g) et C(2)(e) vérifiés | **conforme** |
| Message d'un objet antérieur refusé (#671) | cause et conduite nommées, aucune valeur devinée | **sans objet réglementaire** ; σ_USP recalculés ci-dessus inchangés |

`tests/unitaires/test_perequation.R` : 52 assertions sur 52, contrôle automatique des formulations proscrites compris.

# 3. Constats mineurs (ADR 0018 : critère « aucun »)

- **F-1.** ADR 0024, l. 400, « Reste dû » : le critère 21 y figure encore pour le README, alors que `17a700c` l'a réalisé. Un renvoi daté suffit, une fois le `.tex` livré.
- **F-2.** `docs/revues/20261225-b6-perequation/README.md` : la synthèse n'indexe pas `audit-685-671-leger.md`, `app-review-685-legere.md` et `coder-4-685-671.md`, pourtant versés.

Aucune issue proposée. Aucun constat hors périmètre, aucune interprétation nouvelle à trancher.

# 4. Limites

- **Non relancés** : la batterie complète, le script du tableau de visa (136 cas) et le navigateur.
- **Primes nettes** : contrôlées par la déclaration (σ de 0,027, facteur 1), sans recalcul de σ_USP.
- **Non relu** : le `.tex`, à contrôler dans la relance prévue.
- **Statut** : `complet` sur le périmètre demandé.

Fichiers : `/tmp/claude-0/s/471224103984/scratchpad/rf/R/engine.R`, `/tmp/claude-0/s/471224103984/scratchpad/rf/app.R`, `/tmp/claude-0/s/471224103984/scratchpad/rf/R/display_helpers.R`, `/tmp/claude-0/s/471224103984/scratchpad/rf/README.md`, `/tmp/claude-0/s/471224103984/scratchpad/rf/CONTEXT.md`, `/tmp/claude-0/s/471224103984/scratchpad/rf/docs/adr/0024-perequation-activite-entierement-soumise-ecart-type-de-l-acte.md`, `/tmp/claude-0/s/471224103984/scratchpad/rf/docs/revues/20261225-b6-perequation/README.md`.
