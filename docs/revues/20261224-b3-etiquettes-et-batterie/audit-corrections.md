# Revue des corrections m1 à m4 (diff non commité sur `4f06768`)

**Conclusion : conforme.** Les quatre constats sont résolus et le diff n'en ajoute aucun. J'ai tout exécuté sur une copie hors du dépôt, sauf la lecture du diff ; je n'ai rien écrit dans le dépôt et la tête est inchangée.

## Constats

| Constat | État | Mesure |
|---|---|---|
| **m1** `yml_conforme()` | résolu | `shell: bash -c 'true' {0}`, `ref: dev` et `env:` au niveau du job font échouer le test (code 1), alors qu'ils passaient. Une ligne retirée, un second job et un checkout `@v4` sont refusés aussi. Une montée de version du checkout passe (code 0) |
| **m2** formes d'affectation | résolu par la rédaction | `=`, `->>` et `assign()` sont refusés (code 1). `delayedAssign()`, ``base::`<-`()``, `list2env()` et le nom passé par une variable ne sont pas relevés (code 0), exactement comme l'écrivent `moteur.md` et l'en-tête du test |
| **m3** juge silencieux sur la batterie unitaire | résolu | ligne `test_perequation.R` en code 1 : avertissement qui nomme la commande et son code, verdict toujours ACCEPTE, code 0 |
| **m4** `README.md` | résolu | la phrase est exacte : le script juge un relevé déjà produit, la batterie unitaire complète est exigée en plus, et il ne la juge pas (ADR 0006, annotation du 24/12/2026, points 1 et 4) |

## Points demandés

- **Cas négatifs de `test_garde_etiquettes.R`** : aucun perdu. Les neuf variantes d'origine d'`etiquettes.yml` restent dans le fichier et sont toujours refusées. Quatre s'y ajoutent, plus un cas positif (montée de version du checkout). La partie sur `poser_etiquettes.sh` n'est pas touchée.
- **Verdict et code de sortie du juge** : inchangés.
  - JS3 intact : ACCEPTE, code 0.
  - Arbre modifié : REFUSE, code 1.
  - Dossier absent : REFUSE, code 1.
  - Le rappel suit le verdict dans les trois cas, et aussi quand le jugement est impossible.
- **Les nouveaux contrôles peuvent échouer** : avertissement retiré, rappel du verdict retiré, rappel du cas d'erreur retiré ; les trois mutants sont détectés (code 1).

## Tests, sous `LC_ALL=C.UTF-8`

| Fichier | Résultat |
|---|---|
| `test_garde_etiquettes.R` | 72 sur 72, code 0 |
| `test_copies_fk.R` | 27 sur 27, code 0 |
| `test_juger_batterie_windows.R` | 130 sur 130, code 0 |

`git diff --check` ne signale rien.

## À savoir

Toute modification voulue d'`etiquettes.yml` hors du SHA et du commentaire de version du checkout (délai, image, nom d'un pas) demandera désormais de mettre à jour `YML_ATTENDU`. C'est voulu et écrit dans le commentaire du test.

## Non vérifié

- Rien n'a été exécuté sous Windows.
- Je n'ai pas relu `audit-revue-finale.md`, non suivi dans l'arbre, ni `tests/durees_unitaires.tsv`, que tu verses à part.
- m5 et m6 (feuille de route, ligne 191 ; `README.md` du dossier de revue) relèvent de `docs/` et restent à solder dans ce versement.

**Questions pour `actuary`** : aucune.
