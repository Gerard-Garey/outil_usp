*Rédigé par l'agent audit (IA), le 26/12/2026. Audit léger, lecture seule : aucune écriture dans le dépôt, calibration non relancée.*

# Audit léger de la calibration complète (#677), commit bc2c0a61

**Verdict : conforme avec réserves.** Aucun constat bloquant ni majeur ; quatre mineurs ; trois questions pour `actuary`. Rien n'empêche le visa.

Pièces d'essai : `/tmp/claude-0/s/343136038069/scratchpad/a677/` (`ind.py`, `bartels.R`, `egal.R`, `w/` ; sauvegarde extraite sous `sv/`).

## 1. Conditions des § 4.1 et 5.1

| Condition | Mesure | Résultat |
|---|---|---|
| 40 sorties intègres | `INTEGRITE OK` dans 40 fichiers sur 40, `FIN` en dernière ligne partout | tenue |
| md5 | recalculés sur la branche : 40 sur 40 égaux à la ligne « Sortie » du JOURNAL, à celle de `lanceur.log` et au journal de combinaison ; `controler_md5.sh` : code 0 | tenue |
| code du lanceur | 40 lignes « code 0 » ; fins de segment en code 0 | tenue, lue au JOURNAL |
| `--combiner` | relancé par moi sur les 40 sorties extraites, sans `--ecrire` : code 0 ; rapport identique au rapport versé, sauf la ligne « Commit de la combinaison » (tête courante) | tenue |
| 4 000 réplications | clés (J1, J2) x 1..2 000 : couverture exacte, sans doublon | tenue |
| Régimes (bord 1 / bord 0 / intérieur) | J1 995 / 930 / 75 ; J2 722 / 814 / 464 | tenue |
| « Versionnable (--ecrire) » | oui | tenue |
| Commit mesuré | `66502cac` dans les 40 sorties ; ancêtre de bc2c0a61 ; `R/`, `tests/`, `app.R`, `DESCRIPTION` sans différence entre les deux, ni `R/` et `tests/` avec 568f802 | tenue |
| Moteur, script, outils, repères, `premium.rds` | md5 recalculés à 66502cac : les cinq valeurs du § 5.1 | tenue |
| Empreinte sans commentaires | `bf572412...` dans les 40 sorties ; même valeur recalculée par moi sur le moteur | tenue |
| Brut de #297 | `17ee373e...` | tenue |
| Plateforme | R 4.3.3, Ubuntu 24.04.5, BLAS et LAPACK 3.12.0 : identique dans les 40 sorties | tenue |
| Essai de durée | 40 unités, m = 10,913 s, segment 1,385 h, recalculés sur les fichiers de l'essai | tenue |

## 2. Valeurs brutes contre tranches

- Contrôle indépendant (`ind.py`, chaînes, sans R) : 780 000 cellules (4 000 x 195 colonnes), **0 différence**. Aucune colonne `REP` des tranches ne manque au brut ; le brut n'ajoute que `jeu`.
- md5 du brut, du rapport et du JOURNAL versés : égaux à ceux qu'annoncent le T0 et le journal de combinaison.

## 3. Identité avec #297

- **Comparateur versé** : code 0, sortie identique au fichier versé `comparaison-677-au-bit.txt`. Même résultat en partant des 40 tranches.
- **Contrôle indépendant** : 768 000 cellules communes, **0 différente**, 633 295 non NA ; colonnes nouvelles : les quatre de Bartels, aucune disparue. Il échoue bien sur une cellule modifiée (1 différence comptée).
- **Au-delà des p** : les tableaux des deux rapports, lignes communes comparées, sont identiques, y compris les types, natures de p et comptes de verdicts de T2. Seules différences : les lignes de Bartels et le retrait de la colonne « procédure de décision ». Le comparateur versé ne couvre pas ces comptes.

**Le comparateur peut-il échouer ? Oui.** Essais sur fichiers :

| Perturbation | Code |
|---|---|
| une cellule `minf:LC` | 1 |
| une `p_retenue` (RESET) | 1 |
| clé (jeu, b) en double | 1 |
| effectif attendu 3 999 au lieu de 4 000 | 1 |
| une `p_mc:Bartels` | **0, « IDENTIQUE »** (constat m1) |

## 4. Bartels, recalculé depuis le brut

Tous les effectifs et intervalles de Clopper-Pearson du rapport sont retrouvés. Référence lissée : 0,0932 et 0,0447.

| Plan, régime | n | < 0,10 | taux [IC 95 %] | réf. dans l'IC | < 0,05 | taux [IC 95 %] | réf. dans l'IC |
|---|---|---|---|---|---|---|---|
| **J1** | 2000 | 205 | 0,1025 [0,0895 ; 0,1166] | oui | 91 | 0,0455 [0,0368 ; 0,0556] | oui |
| J1 bord 1 | 995 | 100 | 0,1005 [0,0825 ; 0,1209] | oui | 39 | 0,0392 [0,0280 ; 0,0532] | oui |
| J1 bord 0 | 930 | 101 | 0,1086 [0,0893 ; 0,1304] | oui | 50 | 0,0538 [0,0402 ; 0,0703] | oui |
| J1 intérieur | 75 | 4 | 0,0533 [0,0147 ; 0,1310] | oui | 2 | 0,0267 [0,0032 ; 0,0930] | oui |
| **J2** | 2000 | 207 | 0,1035 [0,0905 ; 0,1177] | oui | 103 | 0,0515 [0,0422 ; 0,0621] | oui |
| J2 bord 1 | 722 | 86 | 0,1191 [0,0964 ; 0,1450] | **non** | 45 | 0,0623 [0,0458 ; 0,0825] | **non** |
| J2 bord 0 | 814 | 89 | 0,1093 [0,0887 ; 0,1328] | oui | 41 | 0,0504 [0,0364 ; 0,0677] | oui |
| J2 intérieur | 464 | 32 | 0,0690 [0,0476 ; 0,0960] | oui | 17 | 0,0366 [0,0215 ; 0,0580] | oui |

- Bornes de compatibilité du § 4.3 retrouvées : 161 à 212, et 72 à 108.
- Comparaison flottante au seuil sans effet : même compte après arrondi à 12 décimales. Aucune p absente.
- La ligne de Bartels est un diagnostic sur les 4 000 réplications, sans p retenue : la mesure porte sur sa p Monte-Carlo, non sur un verdict.

## 5. Phrases vérifiées

- **Message de commit** : exact (commit mesuré, empreinte, tête `d21e3f27`, égale à celle du dépôt distant).
- **`docs/revue-de-version.md`, « #677, exécution »** : horaires, 40 sur 40, 4 000, 768 000, 205 / 207 / 91 / 103 exacts. « Compatibles avec la taille lissée » : exact par plan, incomplet par régime (m2).
- **JOURNAL** : identique, octet pour octet, à celui de la branche ; md5 `7f15200c...` égal au T0.

## 6. Ce que perdrait la suppression de `claude/sauvegarde-677`

- **Rien des valeurs par réplication** (dans le brut) **ni du JOURNAL** (copie versée, `lanceur.log` compris).
- **Perdu** : les 40 sorties elles-mêmes (13 Mo), donc leurs tableaux partiels, leurs comptes `COMPTE` par tranche (types, natures de p, verdicts, voisinage des seuils) et leurs durées. Seuls les totaux restent, dans le rapport. Les types et verdicts ne sont pas dans le brut.
- **Conséquences** : les 40 md5 du JOURNAL ne seraient plus vérifiables et `--combiner` ne pourrait plus être rejoué. Le rejeu au gel (§ 5.2) n'en dépend pas : il part du brut versé.
- La suppression est conforme à l'ADR 0007 (point 6), une fois la CI verte et l'acte noté dans la PR. Le faire après le visa d'`actuary` garde la preuve disponible jusque-là. CI et PR non consultées.

## 7. Constats

**m1, mineur. Le comparateur ne contrôle pas les colonnes nouvelles.** `mesures/comparer_brut_677.R`, `comparer()`, `co <- intersect(...)`.
- Scénario : `p_mc:Bartels` remplacée par 0,5 sur une réplication, référence du 26/10 : « IDENTIQUE au bit pres », code 0. Inévitable ici (la référence n'a pas ces colonnes) et annoncé par la ligne « nouvelles : ».
- Au gel, la référence sera le brut du 26/12, qui les contient. Mais si l'ancien brut était passé par erreur, le code resterait 0 : la règle « aucune colonne nouvelle » du § 5.2 se lit à l'œil.
- Correction suggérée : au gel, vérifier que « nouvelles : » est vide et le consigner. Ne pas modifier le fichier, dont le md5 est cité.

**m2, mineur. L'exclusion de J2 au bord 1 n'est pas signalée.** `docs/revue-de-version.md`, l. 33. 86 et 45 rejets sur 722 : la référence est hors de l'IC aux deux seuils, taux dans la bande. Le rapport le montre (l. 722), la synthèse n'en dit rien. T1 bis « localise un écart » sans référence exacte : ce n'est pas une distorsion établie. Correction : une phrase, après la réponse à Q1.

**m3, mineur. Empreintes du § 5.1 incomplètement citées.** Les md5 de `premium.rds` et du brut de #297 ne sont ni dans les quatre fichiers versés, ni dans `docs/revue-de-version.md`, ni dans le message de commit ; ils ne figurent que dans la spécification. Correction : les ajouter à « #677, exécution » ou dans la PR ; ne pas toucher au JOURNAL, dont le md5 est au T0.

**m4, mineur. Suivi non à jour.** `docs/feuille-de-route.md` porte encore « [ ] #677 versée » (l. 5524) et « en cours » (l. 9668). À consigner par `architect`.

Critère de tri de l'ADR 0018 : aucun pour les quatre.

## 8. Questions pour `actuary`

- **Q1.** J2, bord 1 : exclusion aux deux seuils (0,1191 et 0,0623 contre 0,0932 et 0,0447). Effet du conditionnement par le régime et du hasard, ou à écrire dans le document ?
- **Q2.** J1 et J2 partagent leurs graines : la corrélation des p de Bartels entre plans vaut 0,83, et 150 réplications rejettent dans les deux à 0,10. Les résultats 205 et 207 ne sont donc pas deux confirmations indépendantes. Faut-il l'écrire ? Une réunion naïve (412 sur 4 000, IC [0,0937 ; 0,1128]) exclurait la référence, mais cet IC suppose une indépendance qui n'existe pas.
- **Q3.** La référence lissée suppose l'échangeabilité. Vaut-elle pour Bartels hors du bord 1, où π̂* varie ?

## 9. Non fait

- Batteries de tests non lancées : le commit ne touche ni `R/` ni `tests/`.
- Aucune réplication recalculée : l'identité est établie entre fichiers, non par un nouveau calcul.
- CI et corps de la PR non consultés.
