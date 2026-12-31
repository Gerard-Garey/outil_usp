# Dernière relecture de #732 : motif `zoo` / `xts` et textes du tableau

**Verdict : validé, aucune reprise.** J'ai essayé `wt-732` à `7dc0aed7` (`R/engine.R` md5 `628769146d46e15757a2a46365c1a0d4`) et le moteur de `5bdf406c`, avec les vrais paquets `zoo`, `xts` et `bit64`. Un seul processus, aucun fichier modifié.

## 1. Motif `zoo` / `xts` : validé
Suivi à la lettre, le remède n'a rendu aucun σ_USP faux sans signal dans mes essais.

| Démarche | Résultat |
|---|---|
| Séries décalées d'un an, mises en `ts` datées de leurs vrais exercices | refus, périodes différentes |
| Séries décalées, vecteurs des exercices communs | 0,1011658, la valeur juste |
| Mêmes dates, vecteurs, T = 5 | 0,1196520, la valeur juste |
| Mêmes dates, `ts`, avec `plus_recent_en_dernier = FALSE` gardé | refus, ordre contraire |
| `as.ts()` sur deux `xts` décalées, **que le motif déconseille** | 0,1114524, faux |

- La mise en garde « as.ts() peut perdre les dates » est donc vraie et utile. « Peut » est le bon mot : une `zoo` datée par années garde ses dates.
- *Pour mémoire* : le motif ne dit pas que les exercices doivent être consécutifs. Des vecteurs où manque 2014 sont calculés sans signal. C'est vrai de tout vecteur saisi, `zoo` ou non : ce n'est pas un défaut de ce texte.

## 2. Cas « σ_USP corrigé » : validé
- **« L'ancien moteur perdait les décimales de y_t » est vrai.** Avec le vrai `bit64` et les y_t du jeu d'essai, l'ancien moteur rend 0,11137205, la valeur obtenue en tronquant y_t. Le nouveau rend 0,1111845299, comme les doubles.
- **Le sens est bien décrit.** Le cas inverse, `yt` en `integer64` et `xt` décimale, donne le même σ_USP avant et après.
- **« Négligeable en euros » est vrai.** Sur des montants de l'ordre de 10⁸, l'écart est de 1·10⁻¹⁰.
- **« 0,51 % »** est exact.
- **« Le cas à σ_USP corrigé en retrouve aussi (14) »** est clair. Mon essai voisin passe de 4 à 18 verdicts, soit 14 aussi.

## 3. Section 3 du tableau : validée
- J'ai compté 14 passages de INFO à un verdict dans les lignes du tableau, comme annoncé.
- « Des lignes étaient absentes, dont les p conjointes » est exact : les deux lignes d'IC bootstrap, les p de famille et la p globale.
- Le lecteur sait que le paquet est simulé et que le contrôle avec le vrai paquet a été fait à la main.
- L'introduction annonce les verdicts ALERTE et ECHEC : le mainteneur en est averti avant son visa.

## Retour

- **Statut** : `complet`.
- **Résultat** : motif et textes ajoutés validés. Je n'ai fourni aucun texte.
- **Preuves**
  - *Vérifié* : les mesures ci-dessus (primes, segment II-1, B = 99).
  - *Hypothèse* : aucune.
  - *Non vérifié* : le chiffre « 12 avec T = 5 », que la consultation précédente a mesuré ; la batterie de tests, non relancée ; la réserve n° 1 pour ce motif, qui ne dépend pas de la méthode.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune. Le refus de `zoo` / `xts` et le numéro 4.1.0 sont décidés, d'après les réponses du mainteneur jointes à ma mission. Reste le visa du tableau.
- **Critères déclenchés** (`routage.md`, § 4) : changement de résultat, déjà porté au visa.
- **Constats hors périmètre**
  - Mineur, critère ADR 0018 : aucun. Une `zoo` à **deux colonnes**, paquet chargé, provoque une erreur R (« number of columns differ ») au lieu du refus motivé. Aucun σ_USP n'est rendu. À écarter, sauf autre reprise du moteur.
- **Prochaine action** : présenter le tableau au visa du mainteneur.

Scripts, hors dépôt :
- `/tmp/claude-0/s/524208687384/scratchpad/actuary-relecture/z.R`
- `/tmp/claude-0/s/524208687384/scratchpad/actuary-relecture/z2.R`
