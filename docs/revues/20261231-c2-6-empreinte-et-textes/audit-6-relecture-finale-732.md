# Dernière relecture de #732 : **prêt pour le visa**, sous réserve d'une batterie complète verte sur ce commit

Aucun bloquant ni majeur. Commit relu : `7dc0aed7` ; moteur, md5 `628769146d46e15757a2a46365c1a0d4` ; tableau, md5 `58f8930bad4285027d78b238d5a404aa`.

**1. Le majeur est levé.** Avec le vrai `bit64` 4.8.6, `xt` en `integer64` et `yt` décimale donnent 0,1106439252 → 0,1112067739, objet identique à celui des doubles. Le tableau porte :
- le cas, son contrôle et deux cas négatifs ;
- la phrase d'introduction demandée ;
- la section 3, limitée à « deux séries `integer64` ».

Le test unitaire a son assertion, qui exige aussi un σ_USP différent de celui des valeurs tronquées.

**2. La simulation de `bit64` est fidèle.** J'ai comparé l'ancien moteur sous le vrai paquet et sous la simulation, sur cinq cas : deux séries, T = 5, `xt` seule, `yt` seule, `xt` avec `yt` décimale. Lignes, types, verdicts, p retenues et p Monte-Carlo sont `identical()`, et les σ_USP coïncident à 10 chiffres. L'objet complet, lui, diffère ; je n'en ai pas cherché la cause, et le script n'affirme pas le contraire. Le nouveau moteur rend l'objet des doubles dans les deux situations.

**3. Les décomptes et phrases ajoutés sont exacts.** Remesurés avec le vrai paquet :

| Cas | Verdicts retrouvés | Types ou verdicts changés |
|---|---|---|
| Deux `integer64`, sans T | 14 | 26 |
| Deux `integer64`, T = 5 | 12 | 23 |
| `xt` en `integer64`, `yt` décimale | 14 | 26 |

- L'écart de 0,51 % est juste.
- La phrase « négligeable en euros » s'accorde avec ma mesure précédente : environ 2e-10 à l'échelle × 1e8. Cette mesure n'est pas dans le tableau.
- Les md5 du moteur, du script et de la simulation cités par le tableau sont ceux du commit.

**4. Le moteur ne change que par le texte du motif `zoo`/`xts` et des commentaires.** Avec le vrai `zoo`, le motif sort bien au nouveau texte.

## Mineurs, sans correction exigée
- `yt` seule en `integer64` retrouve aussi un verdict, à σ_USP égal (4 lignes changées). Ce cas n'est pas au tableau ; il relève de la catégorie « verdicts changés à σ_USP égal », déjà annoncée.
- Une ligne de commentaire d'`engine_valider_donnees()` est encore trop longue.

## Avant de demander le visa
- **Batterie** : elle doit être verte sur `7dc0aed7`, y compris `test_reproductibilite.R` et la concordance. Je ne les ai pas lancées, ni `test_series_ts.R`, ni le script du tableau.
- **Relecture du motif** : si ce n'est pas fait, `actuary` doit relire le nouveau texte du motif `zoo`/`xts`, par une consultation autre que celle qui l'a dicté.
- **Tableau** : à commiter tel quel. Toute retouche du moteur, même d'un commentaire, change le md5 qu'il cite et oblige à le refaire. Mieux vaut donc laisser la ligne trop longue.
- **Un seul commit** : la branche éphémère en a deux. Sur la branche de travail, il en faut un seul pour #732, avec un message qui annonce aussi le σ_USP corrigé.

Script de mesure : `/tmp/claude-0/s/524208687384/scratchpad/audit-732/g.R`. Arbre de travail inchangé.
