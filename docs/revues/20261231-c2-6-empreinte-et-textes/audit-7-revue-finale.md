# Audit 7 : revue finale complète de C2-6 (`claude/empreinte-et-textes`, PR #746)

> *Rédigé par l'agent `audit` (IA), 31/12/2026.* Tête `a8d1c7d3`, base `origin/main` (`R/engine.R` md5 `9749b198…`), moteur de la tête md5 `628769146d46e15757a2a46365c1a0d4`. Lecture seule : rien n'a été écrit dans le dépôt.

## Conclusion

**Conforme.** Aucun constat bloquant ni majeur. Trois mineurs nouveaux, dont aucun n'impose de toucher au moteur avant la fusion.

- Aucun nombre ne change dans les références.
- Les deux tableaux de la branche, relancés à la tête, redonnent les mêmes lignes de résultat.
- Les cinq changements ne se gênent pas entre eux dans les cas essayés.

## Constats

### m-1. Une fonction, un environnement ou un symbole donné comme série, en ordre inverse, lève une erreur R (mineur)

- **Emplacement** : `R/engine.R`, `run_engine()`, section « 1. Donnees et controles de validite » (`xt <- rev(xt)`).
- **Scénario** : `run_engine(mean, Y, …, plus_recent_en_dernier = FALSE)`. `.engine_defauts_forme()` ne rend aucun motif pour un objet non numérique, donc `rev()` est appelé dessus. Sans l'ordre inverse, le même appel est refusé proprement.
- **Mesure** :
```
fonction xt (ordre inverse) : ERREUR R: object of type 'closure' is not subsettable
env xt      (ordre inverse) : ERREUR R: object of type 'environment' is not subsettable
symbole xt  (ordre inverse) : ERREUR R: object of type 'symbol' is not subsettable
fonction xt (ordre normal)  : ok=FALSE | xt et yt doivent etre numeriques. / …
```
- **Portée** : aucun σ_USP n'est rendu. Les formes citées par l'issue (complexe, liste, liste imbriquée) sont refusées avec motif dans les deux ordres. `test_series_ts.R` essaie une fonction en ordre normal seulement. C'est le pendant du mineur déjà écarté sur le triangle donné comme fonction.
- **Correction suggérée** : n'inverser que si `is.numeric(xt) && is.numeric(yt)`. À faire seulement si le moteur est rouvert pour une autre raison.
- **ADR 0018** : aucun critère.

### m-2. La preuve de #702 n'a pas de fin de vie écrite (mineur ; à trancher par `architect`)

- **Emplacement** : `tests/unitaires/test_fraicheur_preuves.R` (en-tête) ; `tests/tableau_perequation_entiere.R`, `juger_liste()` et `juger_inchange()` ; ADR 0024, annotation du 31/12/2026, point 3.
- **Scénario** : une version postérieure à 4.1.0 change volontairement une p-value dans un des 136 cas.
  - Le test de fraîcheur exige un relevé neuf finissant par `CONTROLES OK`.
  - Le script compare l'objet complet au moteur `e6381bc` et n'admet que des substitutions de texte sans nombre changé : il finira par `CONTROLES ECHEC`.
  - La CI restera donc rouge tant que le test n'aura pas été retiré ou refondu.
- **Preuve** :
  - par lecture : `juger_liste()` refuse « nombre change par une substitution » ;
  - par le relevé : un verdict changé, ou une réplication décalée, y est un cas négatif détecté ;
  - par recherche de « fraicheur » et « fraîcheur » dans les ADR, la feuille de route, `docs/agents` et les revues du plan : aucun passage ne dit quand la preuve cesse d'être exigée.
- **Portée** : nulle pour C3 et le gel de 4.1.0, où ce blocage est voulu (plan, § 2.9).
- **Correction suggérée** : une phrase dans l'ADR 0024 ou au gel (#678), disant quand et par qui ce test est retiré.
- **ADR 0018** : aucun critère.

### m-3. La règle nouvelle de #702 n'est pas dans les consignes permanentes (mineur)

- **Emplacement** : `.claude/skills/verifier-reproductibilite/SKILL.md`, `CLAUDE.md`, `.claude/rules/moteur.md`.
- **Scénario** : une session modifie `R/display_helpers.R` par un correctif rapide. La procédure qu'elle suit ne lui demande pas de relevé ; elle le découvre par une CI rouge.
- **Mesure** : `grep -n "702\|perequation_entiere\|fraicheur"` sur ces trois fichiers et `README.md` ne rend rien. La règle n'est écrite que dans la feuille de route, le handoff, l'ADR 0024, la PR et l'en-tête des scripts.
- **Atténuation** : le message d'échec du test donne la commande complète (vérifié sur une copie, un commentaire ajouté à `R/engine.R`).
- **Correction suggérée** : une ligne dans la skill, par un commit `claude:`.
- **ADR 0018** : aucun critère.

## Vérifications exécutées

### Références patchées, comparées feuille par feuille à `origin/main`

`identical()` strict sur chaque feuille.

| Fichier | Mêmes chemins | Feuilles différentes | Dont non textuelles |
|---|---|---|---|
| `premium`, `premium_ii6`, `premium_net`, `reserve1` | oui | 12 chacun | 0 |
| `premium_interieur` | oui | 10 | 0 |
| `reserve2`, `reserve2_trapeze` | oui | 1 chacun | 0 |

- Les textes changés sont ceux de la PR, sans autre : libellé de H4 (45 champs), `loi` à π̂ constant (8), amplitude (5), cellule aberrante (2).
- Les nombres imprimés dans l'amplitude (1.29, 6.00) et `N_t = 22` sont inchangés.
- Le `detail` de la cellule compte 372 caractères, pour 400 admis.

### Moteur de `main` contre moteur de la tête, 33 cas

- **Cas** : T = 5, 7, 8 et 12 ; volumes constants ; δ̂ au bord et δ̂ intérieur ; entiers ; ex-æquo ; amplitude de 128 ; résidus nuls ; triangles 8 × 8, 8 × 5, 5 × 5, à colonne dégénérée et en `data.frame`.
- **Résultat** : mêmes chemins partout et **aucune feuille non textuelle différente**. Les deux cas à résidus nuls sont refusés à l'identique.
- **Textes changés** : tous dans les catégories annoncées. Le seuil de la constante passe de « 0 % » à « 0.41 % » dans le cas d'amplitude 128.

### Tableau visé de #732

- Même objet git au commit visé `7dc0aed7` et à la tête (`f7bb7a8c`), md5 `58f8930b…`, comme le dit la feuille de route.
- `R/`, `app.R`, `tests/` et `docs/tableaux/` identiques entre `7dc0aed7` et `e74c134e` ; `R/` et `app.R` identiques entre `e74c134e` et la tête.
- **Script relancé à la tête** : `CONTROLES OK`. Seules la commande, la ligne HEAD et la durée diffèrent ; les 55 lignes de cas sont identiques.
- Décompte : 7 + 1 + 2 + 1 + 14 + 3 + 12 + 9 + 6 = 55, conforme à l'introduction, à la PR et au message de commit.

### Preuve de compatibilité de #702

- **Script relancé à la tête** : `CONTROLES OK`. Seules la commande, la ligne HEAD et la durée diffèrent.
- Test de fraîcheur : 8 sur 8 sur une copie de la tête ; 7 sur 8 après ajout d'un commentaire au moteur (« md5 perime : R/engine.R »).

### ADR 0024, point 4, contre le vrai moteur 4.0.0

Le tableau de #732 compare à `5bdf406c`, alors que l'ADR parle de « quatorze appels que **4.0.0** calculait ». J'ai donc relancé ces cas sur le moteur de `e25dc06e` (md5 `393cfe9d…`).

- Les 14 appels y rendent bien un σ_USP, égal à la valeur « avant » du tableau, et sont refusés à la tête.
- `xt` en `integer64` avec `yt` décimale : 0,1106439252 en 4.0.0, 0,1112067739 à la tête, valeur des mêmes données en doubles.

L'affirmation de l'ADR est exacte.

### Interactions entre les cinq changements

- **#731 et #732** : vecteurs, `ts`, matrices et vecteur nommé ont la même empreinte (`026a6ca1…`) ; matrice, `mts` et matrice `zoo` aussi (`a32fa0df…`). `engine_empreinte()` accepte tous les refus rendus, y compris pour un complexe, une liste ou une fonction : l'entrée refusée n'est pas gardée dans le résultat.
- **#733, #694 et #702** : la liste de quatre substitutions couvre exactement les textes changés sur les 136 cas.
- **Formes d'entrée** : 79 appels adverses. Les seules erreurs R sont celles de m-1 et le triangle donné comme fonction, déjà écarté.

### Contrôles qui ne peuvent pas échouer

- Les comparaisons neuves refusent les objets vides, `NULL` ou réduits (`memes()`, `plein()`, `juger_simple()`, `juger_inchange()`).
- Chaque comparaison neuve que j'ai lue a un cas négatif exécuté. Les deux tableaux versés en comptent 29 et 82, tous détectés à la relance.

### Forme des commits et CI

- Un commit par issue qui change le code ; auteur `Claude <noreply@anthropic.com>` ; aucun mot-clé de fermeture dans les messages ; cinq lignes `Closes` séparées dans la PR.
- `git diff --check` ne relève rien.
- CI `success` sur `4db46137`, `6d4b5679`, `c81ed898`, `11a38a2a`, `e74c134e`, `fd0e6773` et `a8d1c7d3`.
- `5bdf406c` et `85093939` n'ont pas d'exécution propre, et celle de `ab624617` a été annulée. Leur code est couvert : `R/`, `app.R`, `tests/` et `DESCRIPTION` sont identiques entre `5bdf406c` et `c81ed898`, et entre `85093939` et `fd0e6773`.

### Concordance des textes

- Commentaires du moteur, annotations des ADR 0009, 0023 et 0024, `CONTEXT.md` (« Empreinte ») et feuille de route (md5, décomptes, valeurs de σ_USP) : concordants avec le code et les mesures.
- `.tex` : la ligne d'index d'`engine_empreinte()` (l. 23219-23221) dit encore « objet sérialisé », ce qui est faux depuis #731. La correction est portée sur la ligne C3 de la feuille de route, comme le prévoit le plan ; ce n'est pas un constat nouveau.

### Architecture et reproductibilité

Aucun calcul hors de `R/engine.R`, aucune dépendance ajoutée, aucune source d'aléa nouvelle, aucun nombre issu du bootstrap dans un `detail` modifié.

## Textes de fond changés

Aucune question nouvelle pour `actuary`. Les textes modifiés sont : `detail` de la cellule aberrante, motif de D'Agostino à T ≥ 8, `loi` de DWr et de Grubbsr, amplitude, seuil de la constante, libellé de H4 et motifs de refus de #732. Selon le README des pièces et la PR, ils ont été dictés ou relus par `actuary`, et par `regulatory` pour H4 et les citations de l'annexe XVII. Je n'ai pas rejugé leur fond.

## Limites

- Batteries complètes non relancées, selon la consigne : je m'appuie sur la CI de la tête.
- `zoo`, `xts` et `bit64` sont simulés ; je n'ai pas refait la comparaison avec les vrais paquets.
- Le visa n'est vérifiable que par sa consignation. Les horodatages sont compatibles : commit visé à 11:55 UTC, code entré à 12:42 UTC.
- `tests/tableau_series_ts.R` : lignes 120 à 449 lues ; la mise en page, au-delà, est jugée par sa sortie.
- L'affichage dans le navigateur relève d'`app-review`.
