> *Rédigé par l'agent actuary (IA), #656. Rapport intégral, versé par la session principale le 24/12/2026.*

# Avis `actuary` sur #656 : relecture de fond de `tests/juger_batterie_windows.R`

**Verdict : visa avec une réserve, à lever avant le commit.** R1 à R15 sont fidèlement codées, et le code n'admet rien de plus que ma spécification. Mais celle-ci laissait passer un écart imprimé faux : il faut le recalculer (point 2.2).

## 1. Fidélité à R1-R15 : conforme

J'ai lu le code règle par règle :
- **R1** : liste fermée, tout autre chemin au-delà du seuil est refusé.
- **R2** : lue au catalogue.
- **R3 à R6** : prédicat exact ; la statistique observée du poste est lue si elle est listée.
- **R7, R8** : `arrayInd` sur les dimensions réelles, valeurs de référence prises dans le `.rds`.
- **R9** : `trimws` présent.
- **R10** : seuil « ≥ », décomptes contrôlés.
- **R11, R12, R14** : conformes, y compris `nature_p` à `NA` (arrêt).
- **R13, R15** : conformes.

Exécutions :
- Tests unitaires : 70 assertions sur 70.
- Relevé de JS3 : code 0, avec les deux seules feuilles `[13470]` (`BP`) et `[14469]` (`BP79`).
- Le catalogue choisi a les mêmes colonnes que `stats_boot`, dans le même ordre, pour les sept cas.

## 2. Les deux doutes de `coder`

### 2.1 Gardes ajoutées : les garder toutes

- **Nombre de feuilles : nécessaire.** Elle corrige une insuffisance de mon premier avis. J'y écrivais que mon prototype « accepte » JS2 et 3.1.1. Il les jugeait en fait contre des références d'un autre état : 57 022 feuilles au relevé contre 58 061 aujourd'hui. R9 seule ne le voyait pas.
  - Le script refuse à raison le relevé de 3.1.1 avec les références courantes.
  - Il l'accepte avec celles de son SHA (`7ad4e2f`), ce que j'ai vérifié.
  - Le relevé de JS2 est refusé aussi parce que son `codes_de_sortie.txt` n'a pas le format attendu. C'est sans conséquence.
- **Cohérence des deux sorties** : à garder. Ce sont deux exécutions du même poste, et le point 4 suppose leur identité.
- **σ_USP imprimé contre la référence** : à garder. C'est la seconde moitié du point 2.
- **Marge avant signe** : à garder. L'ordre ne change que le motif affiché, jamais le verdict.

### 2.2 Recalcul de l'écart : oui, sur toutes les lignes

Le défaut est réel. J'ai modifié la valeur du poste en laissant l'écart imprimé, et le relevé reste **accepté** dans les trois cas :

| Feuille | Poste modifié | Écart imprimé | Verdict actuel |
|---|---|---|---|
| `premium`, `stats_boot[652]` (référence 0,2424) | 5,5 | 1,724e-09 | accepté |
| `premium`, `sigma_boot[883]` (référence 0,0847) | 0,5 | 6,868e-10 | accepté |
| `premium_interieur`, `stats_boot[13470]` | 0,05 | 1,814e-06 | accepté |

Se limiter aux lignes proches du seuil ne suffit pas : les deux premiers cas en sont loin.

**Correction exacte**, dans `juger_cas()`, après la garde R9 (donc après son `return`) et avant le calcul de `au_dela` :

```r
# Ecart et mesure recalcules : reference du .rds, valeur du poste a dix chiffres.
r_ref <- vapply(idx, function(i) as.numeric(ff[[i]]), numeric(1))
v_poste <- as.numeric(f$obtenu); e_imp <- as.numeric(f$ecart)
relatif <- abs(r_ref) > TOLERANCE
den <- ifelse(relatif, abs(r_ref), 1)
tol_e <- 1e-9 * (abs(v_poste) + abs(r_ref)) / den + 1e-3 * e_imp
incoherent <- !is.finite(v_poste) | abs(abs(v_poste - r_ref) / den - e_imp) > tol_e |
  f$mesure != ifelse(relatif, "relatif", "absolu")
if (any(incoherent))
  refuser("garde", sprintf("ecart ou mesure imprime incoherent avec les valeurs sur %d ligne(s), dont %s",
                           sum(incoherent), f$chemin[which(incoherent)[1L]]))
```

- Le premier terme de la tolérance couvre l'arrondi à dix chiffres (au plus 5e-10 en relatif), doublé. Le second couvre l'écart imprimé à trois décimales (au plus 5e-4 en relatif), doublé aussi.
- **Mesure de cette règle** : aucun faux refus sur les 9 734 lignes de JS3 ni sur les 9 014 de 3.1.1 et de JS2. L'incohérence maximale vaut 0,24 fois la tolérance, et la mesure (relatif / absolu) concorde partout. Je n'ai pas exécuté le bloc inséré dans le script.
- Le classement « au-delà » reste fait sur l'écart **imprimé**, qui a plus d'information près du seuil que deux valeurs à dix chiffres.

**Tests à adapter**, car leurs altérations deviennent incohérentes :
- **A5a, A5b** (et le relevé altéré de l'essai par `Rscript`) : imprimer l'écart correspondant, |poste − r| / |r|, soit 3,799e+00 pour 0,076.
- **A5f** : une dérive de `stats_obs$BP` de 0,075 à 0,0158 n'est plus compatible avec 9e-7. Dans la vue, mettre `stats_obs$BP` à 0,01583627 ; dans le relevé, lister cette feuille avec la référence 0,01583627, le poste 0,015836262 et l'écart 5,052e-07. La statistique observée du poste passe alors sous la réplication (0,01583626742) : le motif attendu reste « franchit ». La vue doit être modifiée dans `ref` **et** dans `feuilles`, sinon R9 se déclenche.
- **R10** (écart imprimé 1.000e-06) : deux motifs de garde sont désormais attendus.
- **À ajouter** : les trois altérations du tableau ci-dessus, refusées pour ce motif, et une mesure « absolu » mise à la place de « relatif ».

## 3. Interaction avec B4 (#659) : critère applicable, sans changement de code

- **Colonne `Bartels`** : la décision CV-17 garde la ligne calculée. L'entrée reste donc au catalogue et dans `stats_boot`, et les indices ne bougent pas. Si elle était retirée, R7 et R2 suivraient quand même, car la colonne est lue par son nom.
- **Ligne en diagnostic** : `p_retenue` et `nature_p` passeront à `NA`, donc `p_retenue` ne sera pas listée. Sa `p_mc`, si elle reste calculée, demeure couverte par R11, comme les p de famille E. et globale.
- **Références régénérées** :
  - Un relevé postérieur à B4 se juge avec les `.rds` de son SHA, ce que fait le défaut du script.
  - JS3 se juge avec l'extrait figé ou `--references`. **Ne pas reconstruire l'extrait après B4** ; son contrôle par md5 devient sans objet et l'annonce.
- **Limite** : `CAS` et les catalogues sont ceux de l'arbre courant. L'annotation de l'ADR 0006 (point 3) le dit. Pour un ancien relevé, lancer le script depuis un arbre compatible.
- B4 peut faire apparaître d'autres feuilles au-delà du seuil. Le critère les juge alors, sans extension d'avance.

## Retour

- **Statut** : `complet` pour cette mission. La correction 2.2 est à relire sur son diff.
- **Résultat** : visa avec réserve. Bloquant avant commit : le recalcul de l'écart et ses tests. Rien d'autre à changer.
- **Hypothèse** : B4 suit le texte actuel de #659 (ligne calculée et affichée, en diagnostic).
- **Non vérifié** : aucun relevé postérieur à B4 n'existe ; le point 3 est déduit du code et de l'issue.
- **Décisions non résolues** (mainteneur) : L1, L2 et L3, que l'annotation de l'ADR 0006 présente fidèlement.
- **Critères déclenchés** : aucun nouveau. Je n'ai pas vu le rapport d'`audit`.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** : `coder` applique 2.2 et adapte les tests, puis `audit` relit ce diff. Une nouvelle consultation d'`actuary` n'est utile que si la tolérance `tol_e` est modifiée.
