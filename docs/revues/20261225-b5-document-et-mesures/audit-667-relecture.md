# Relecture de la reprise de #667 (agent audit, IA), 25/12/2026

**Conforme. La mesure officielle peut être lancée**, une fois les fichiers commités ensemble et l'arbre propre. Aucun constat nouveau ; aucune graine officielle tirée, rien d'écrit dans le dépôt.

État relu (md5) : `tests/niveau_bandes_regime_t8.R` e2dc40d5…, `tests/outils_mesure_enveloppes.R` 6244517a… (inchangé), `tests/mesure_enveloppe_qq_t8.R` 86ffb2f6…, `tests/unitaires/test_niveau_bandes_regime.R` bf762b5e…, `R/engine.R` 4288b3a7… (inchangé). Essais en copie, bases 555000000 et 888000000.

- **m1 résolu** : même scénario qu'au premier audit (fichier partagé retiré du suivi, commit, `--ecrire`) : refus, code 1, « tests/outils_mesure_enveloppes.R non suivi par git », 0 fichier.
- **m2 résolu** : marge portée à 0,13 : 1 échec sur 41 (« Marge de K1 figee ») ; sans mutation, 41 sur 41.
- **Amendement** :
  - règle du § 5 présente mot pour mot dans l'en-tête (comparaison de texte) ; constantes 1 000, 4 000 et 120 ;
  - condition (b) évaluée au choix des jeux, avant les bootstraps de bandes, sur les seuls delta** et à graine propre ; `nb_compter_interieurs()` donne le compte du bootstrap du moteur à la même graine (783 et 783 ; 147 et 147 sur 4 000) ;
  - graines de part comprises dans le contrôle (5), cas négatif au test unitaire ;
  - refus de bout en bout (mutant, minimum porté à 148) : le jeu S1 de l'essai 29 (147) est refusé, l'essai 49 retenu, relevé « 47 ; 1 » ;
  - phrase des effectifs exacte pour des bandes et un échantillon indépendant sous la cible (essai : 971 au lieu de 999, 947 au lieu de 1000), et quand tout est atteint (fonction appelée seule).
- **Rien d'autre n'a bougé** : base 888000000, `-brut.tsv` identique avant et après (md5 f4db858e…) ; tableaux T3 à T8 identiques, à cette base et en `--essai`. `mesure_enveloppe_qq_t8.R`, exécution complète : seules la ligne des md5 (exacts) et la durée changent.

Remarque sans suite demandée : « avant tout bootstrap » (en-tête et relevé) s'entend des bootstraps de la mesure ; le contrôle (2) en fait un auparavant, sur la référence, sans effet sur le choix.

Non relancé : batterie complète (4 914 sur 4 914 selon `coder`), reproductibilité (moteur inchangé).
