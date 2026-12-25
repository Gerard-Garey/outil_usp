*Rapport de l'agent actuary (IA), 25/12/2026, versé tel quel par la session principale.*

# Relecture finale du diff de `docwriter` (B4, #661)

**Verdict : visa plein du `.tex`.** Le statut `partiel` de mon visa du 25/12 est levé. Aucune correction du `.tex` n'est demandée. Une phrase du suivi `II.md` est inexacte ; la retouche est mineure et ne demande pas de recompilation.

## `docs/latex/doc_tests_usp.tex`

- **Mes textes sont appliqués à la lettre.** J'ai comparé le fichier réel à ma copie d'essai, qui porte les blocs 1 et 2, V-1, V-2, V-4 et V-5. Deux lignes seulement diffèrent : `\versiondoc` 5.5, comme prévu, et l'ajout de `docwriter`.
- **Ajout en `fiche:durbin-watson` accepté** (« compatible avec $\alpha$ sous quatre plans, dans l'ordre de leurs volumes, sauf un écart mineur conservateur »).
  - Il est exact : dans l'ordre réel des volumes, 7 cellules sur 8 sont compatibles. La huitième est l'écart cité, 0,0414 [0,0355 ; 0,0479], plan P4, $\delta = 0$.
  - Il est utile : sans cette réserve, la phrase serait contredite par `sec:base-residus`, où Durbin-Watson dépasse 0,10 dans ses ordres défavorables sous I, II et IV.
  - La fiche fait 10 415 caractères, sous le plafond de 10 500.

## `docs/suivi-documentation/II.md`

- **Première entrée modifiée : acceptée.** La mention « validés par `actuary` le 25/12/2026 » est exacte.
- **Nouvelle entrée : une phrase à corriger.** « Retiré de `sec:t8` : « les écarts libéraux restent mineurs », sans réserve d'ordre » est inexact. L'ancienne phrase renvoyait bien à l'ordre des volumes. Son défaut était de rester vague et de sembler viser aussi Spearman contre volume, qui n'en dépend pas. Remplacer par :

```
Remplacé en `sec:t8` : « les écarts libéraux restent mineurs (…, où il est établi que le sens de l'écart dépend de l'ordre chronologique des volumes) », qui ne disait pas que le constat ne vaut que pour l'ordre mesuré et semblait viser aussi Spearman contre volume, qui n'en dépend pas.
```

Le reste de l'entrée est exact : commits, sortie, et motif de l'ajout Durbin-Watson.

---

# Retour

- **Statut** : `complet`.
- **Résultat** : `.tex` **validé**, sans réserve ; une retouche de suivi, hors `.tex`, que la session peut appliquer sans nouvelle relecture.
- **Preuves**
  - *Vérifié* :
    - comparaison du `.tex` réel avec ma copie d'essai ;
    - chiffres de Durbin-Watson relus dans `docs/tableaux/20261225-issue661-regime-p-exactes.md` ;
    - contrôles relancés : `controle_doc_nd.R --bloquant` code 0, concordance stricte 0 écart, aucun renvoi indéfini dans le journal de compilation présent.
  - *Hypothèse* : aucune.
  - *Non vérifié* : je n'ai pas recompilé le `.tex` réel, ni relu `docs/feuille-de-route.md` et le `README.md` du dossier de revue, aussi modifiés mais hors de cette demande.
- **Informations manquantes** : aucune.
- **Décisions non résolues** : aucune.
- **Critères déclenchés** : aucun nouveau.
- **Constats hors périmètre** : aucun.
- **Prochaine action recommandée** :
  1. corriger la phrase de `II.md`, puis commiter ;
  2. ajouter à la PR la ligne d'information au mainteneur, si ce n'est pas fait (J1 concerné aussi ; Mann-Kendall 0,060 à 0,05 sous I ; Durbin-Watson 0,135 à 0,10 sous IV) ;
  3. commiter le PDF seul, `\datedoc` étant au 25 décembre : à changer avant, si le PDF est produit un autre jour.
