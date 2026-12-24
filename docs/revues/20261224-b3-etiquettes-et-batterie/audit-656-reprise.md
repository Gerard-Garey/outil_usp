> *Rédigé par l'agent audit (IA), #656. Rapport intégral, versé par la session principale le 24/12/2026.*

# Audit de la reprise, issue #656

**Conclusion : conforme.** Aucun constat bloquant, majeur ou mineur nouveau. M1, M2 et m1 à m5 sont résolus, avec une limite résiduelle assumée et écrite sur M1. J'ai tout exécuté sur copie dans `/tmp/claude-0/s/967815350270/scratchpad/a656` ; les fichiers audités et les références sont inchangés (md5).

## Constats du tour précédent

| Constat | État | Preuve |
|---|---|---|
| **M1** coupure en fin de liste ECHEC | résolu | SHA non exempté : refus sans ligne FIN, refus si FIN annonce 2 échecs pour 1 entrée lue, accepté avec `FIN : 1 echec(s)` |
| **M2** écart cru sur parole | résolu | les cinq scénarios d'écart ou de mesure faux sont refusés, pour ce motif |
| **m1** références d'un autre état | résolu | `stats_obs$BP` mis à 0,5 : refus « modifie dans l'arbre de travail » ; une fois commité, refus « differe de celui de HEAD » |
| **m2** gardes sans cas négatif | résolu | voir « Mutants » |
| **m3** lignes parasites | résolu | erreur R entre blocs, au milieu ou en fin, lignes sous « Part non numerique : 0 », bilan coupé ou citant un autre cas, synthèse fausse : tous refusés |
| **m4** coût | résolu | formatage vectorisé, 124 assertions en 38 à 44 s (70 assertions en 38 à 45 s avant) |
| **m5** lancement hors de la racine | résolu | dit dans l'en-tête |

**Limite résiduelle de M1.** Pour les seuls SHA exemptés (JS3 et 3.1.1), une coupure après un bloc complet reste indétectable. Le script l'imprime en avertissement et l'ADR 0006 (ligne 214) l'écrit. Une coupure au milieu du bloc est refusée même pour eux : je l'ai testé après la synthèse et après la première feuille.

## Points demandés

**Tolérance** : le bloc de `juger_cas()` est celui d'`actuary` (§ 2.2) mot pour mot. Il est placé après le `return` de R9 et avant `au_dela`, et le classement « au-delà » reste fait sur l'écart imprimé.

**La lecture stricte ne refuse pas à tort une sortie réelle.** J'ai exécuté les deux commandes en entier, sur deux copies versionnées, et jugé les sorties brutes :
- **Tout vert** (références intactes) : codes 0 et 0, 0 feuille listée, `FIN : 0 echec(s)`, relevé accepté.
- **NON CONFORME** : 14 réplications de `BP` altérées dans `premium_interieur` (donc la mention « ... et 4 autre(s) ») et une dans `reserve2`. Codes 1 et 1, `FIN : 2 echec(s)`, relevé accepté. Le catalogue Merz-Wüthrich et deux entrées ECHEC sont ainsi couverts sur une sortie réelle.

Les deux scripts n'écrivent rien sur la sortie d'erreur dans ces exécutions. Conséquence à connaître pour le poste : si la capture mêle les deux flux et que R émet un avertissement, le relevé sera refusé. C'est le sens prudent.

**Aucun lecteur de `test_reproductibilite.R` n'est cassé** (vérifié par lecture) :
- `ci.yml:308` n'utilise que le code de sortie, inchangé.
- `references.yml:461` recopie la sortie par `tee`, sans la lire.
- `regenerer_et_rendre_compte.R:585` filtre sur `^(TOTAL|OK|ECHEC)|CONFORME|sigma_USP` : la ligne FIN n'y entre pas, ses tableaux ne changent pas.
- Les skills et `circuit-technique.js` lancent le script sans analyser son texte.

**Relevés historiques** :
- JS3 est accepté (code 0) avec l'avertissement attendu.
- 3.1.1 est accepté avec ses propres références, et refusé avec celles du dépôt, le motif disant d'employer `--references`.
- SHA inconnu du dépôt (clone superficiel simulé) : avertissement et md5 des sept `.rds`, sans refus.

**Mutants** : 28 contrôles neutralisés un par un, 27 détectés.
- Pour l'un des 27 (garde « FIN absente »), la suite s'arrête sur une erreur R, code 1.
- Le seul survivant est la condition « non juge » du verdict. C'est une double sécurité : tout cas non jugé porte déjà un motif de refus. Rien à corriger.

**Extrait figé** : reconstruit à l'octet près (74 392 octets).

**Après régénération simulée** : le test reste vert (117 ok, les sept contrôles d'accord étant déclarés sans objet).

**Coût en CI** : environ 40 s, soit à peu près 1 % des 3 510 s de la table des durées. Le fichier y manque et sera compté 60 s, comportement documenté. C'est acceptable.

## Non vérifié
- Je n'ai pas relancé la batterie unitaire entière, ni rien exécuté sous Windows.
- L'annotation de l'ADR 0006 est hors de mon périmètre : je n'en ai lu que les lignes sur la troncature et la ligne FIN, qui sont exactes.

**Questions pour `actuary`** : aucune, la tolérance n'ayant pas été modifiée. **Pour le mainteneur** : L1 à L3 restent à confirmer. **Constats hors périmètre** : aucun.
