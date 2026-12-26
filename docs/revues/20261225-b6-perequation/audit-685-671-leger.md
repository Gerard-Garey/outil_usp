> *Rapport d'`audit` (IA), 26/12/2026, versé tel quel.*

# Audit léger : diff non commité sur 17a700c (#685 et #671)

**Conclusion : conforme.** Aucun constat bloquant ni majeur. Un mineur, sans correction de code.

Je n'ai rien écrit dans le dépôt. Les essais ont tourné sur une copie, encore identique à l'arbre (`cmp`) à la fin des tests ciblés.

## Constat

**Mineur M-1 : la lecture exacte de `n_fournies` change un refus dans un cas construit**
- **Emplacement** : `R/engine.R:19772`, `.engine_trace_profondeur()`.
- **Scénario** : `n_fournies` est absent et un autre champ de `metadata` commence par ce nom (essai : renommé `n_fournies_bis`). L'ancien `m$n_fournies` le lisait par correspondance partielle et `engine_derogations()` acceptait. Le nouveau code refuse (« absent »).
- **Mesure** : différentiel HEAD / arbre, 6 objets sur 6 divergent dans ce cas et dans ce cas seul.
- **Portée** : aucun champ de `metadata` des objets du moteur courant n'a ce préfixe, donc inatteignable sans altération. Le nouveau comportement est le bon.
- **Suggestion** : une phrase dans le message de commit, au lieu de « aucun changement d'acceptation » sans réserve. Rien à trancher.

## #685
- **Textes** : H1, H2 et H4 mot pour mot conformes à `actuary-2-texte-685.md`. `ref`, titres et `cle` inchangés.
- **Accord avec le document** : H4 reprend les termes du `.tex` (`sec:h4`).
- **Affichage** : application (`app.R:2186`) et rapport figé (`display_helpers.R:3913`) lisent le même `g$sous`. Les tests couvrent les deux vues de l'onglet Tests, et la section 5 du rapport en primes et en réserve n° 1.
- **Cas négatif** : « non du texte » retiré dans une copie, `test_rapport_html` échoue.
- σ_USP, p-values et verdicts hors d'atteinte (chaînes d'affichage).
- **Reste à `app-review`** : le rendu visuel.

## #671, critères un par un

| Critère | État | Preuve |
|---|---|---|
| Cause et conduite nommées | tenu | message « absent : objet produit par une version anterieure… Relancer le calcul avec run_engine(). » pour les 8 champs relus |
| Objet sans le champ **et** objet 4.0.0 | tenu | suite : 8 champs × 3 méthodes, et objets « de même forme », ce que le test dit (S-5). J'ai aussi mesuré des objets réels, ci-dessous |
| `rapport_html()` exécuté | tenu | sections 1, 2 et 3 de `test_trace_metadata.R` |
| Règle refus / tolérance écrite | tenu | `CONTEXT.md`, « Objet antérieur » ; l'ADR 0022 y renvoie |

**Objets réellement produits par les anciens moteurs** (`git show <étiquette>:R/engine.R`), donnés au code neuf :
- **v4.0.0** : 3 méthodes × annexes II et XIV, 6 sur 6 acceptés par les deux traces et par `rapport_html()`.
- **v3.0.0 et v3.1.0** : 12 sur 12 refusés par les trois fonctions, avec le nouveau message (`activite_perequation`).
- **v2.1.0** (annexe II) : 3 sur 3 refusés par les deux traces, avec le nouveau message (`date_reference`).

**Refus et valeurs inchangés** : 15 156 appels comparés entre HEAD et l'arbre (chaque champ de `metadata` retiré ou remplacé par environ 40 valeurs, 6 objets, 2 fonctions).
- 7 écarts : les 6 de M-1, et un artefact de mon harnais (un symbole R placé dans `sigma_standard`, évalué dans mon script).
- Les messages ne changent que pour les 8 champs prévus.

**Autres points demandés**
- **Un seul siège** : les deux messages ne sont écrits que dans `.engine_champ_trace()`. « absent ou invalide » subsiste pour `metadata$T` et pour le barème : hors des 8 champs, et `test_calibration.R` fige celui de `T`, que le `.tex` cite (l. 3038).
- **Absent ≠ invalide** : la présence se lit sur le nom, et un champ présent de valeur `NULL` est dit altéré. J'ai vérifié que ce mot n'accuse pas à tort un ancien objet : v3.0.0, v3.1.0 et v4.0.0 sans date rendent `ok = FALSE`, donc aucun objet `ok` à date `NA` ne vient de ces versions.
- **`CONTEXT.md` et commentaires** : vrais au regard du code pour ce que j'ai contrôlé (cinq champs `NA` d'`engine_table_tests()`, champs seulement affichés tolérés par le rapport, application qui n'importe que des données).
- **`.tex`** : les passages l. 1789 et 3025-3038 restent exacts. Rien d'obligatoire pour `docwriter`.

**Tests capables d'échouer** : 5 mutations du moteur, toutes détectées (code de sortie 1).
- présence lue par `is.null()` ;
- conduite retirée du message ;
- contrôle de recevabilité neutralisé ;
- contrôle de `n_fournies` neutralisé ;
- contrôle de la péréquation faussé.

## Commits séparables
Oui, aucun fichier commun :
- **#685** : `R/display_helpers.R`, `test_rapport_html.R`, `test_application_partie_2.R`.
- **#671** : `R/engine.R`, `test_trace_metadata.R` (à ajouter à l'index, non suivi), `test_perequation.R`, `test_date_reference.R`, `CONTEXT.md`, ADR 0022.

Aucun test de l'un ne dépend du code de l'autre (vérifié par lecture, je n'ai pas exécuté chaque commit isolément).

## Vérifications exécutées
- **Six fichiers ciblés** (`trace_metadata`, `rapport_html`, `perequation`, `date_reference`, `calibration`, `application_partie_2`) : 712 assertions, 712 ok.
- `git diff --check` : propre.
- **Non rejoués**, je m'appuie sur la déclaration du `coder` : batterie entière, reproductibilité, concordance stricte et les 1740 comparaisons.
- **Tableau** `tests/tableau_perequation_entiere.R` : encore en cours à ma dernière vérification, sa sortie n'est pas auditée. L'ADR 0024 (S-5) le rend obligatoire comme preuve suivie de la compatibilité 4.0.0 : attendre son code 0 avant le commit de #671.

## Questions pour `actuary`
Aucune. Aucun `detail` ni `reference` du registre des tests n'est modifié.

## Hors périmètre
Aucun constat.

Scripts de mesure : `/tmp/claude-0/s/471224103984/scratchpad/aud/diff.R`, `d2.R`, `d3.R` et `d4.R` dans le même dossier ; journal des tests : `/tmp/claude-0/s/471224103984/scratchpad/aud/unit.log`.
