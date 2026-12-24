Ligne citée de ma fiche, « Revue de version » : « - **clôture** (étape 9) : tu reportes les décisions des séances dans la feuille de route (M-n), tu consignes par un ADR ou une décision M-n les décisions structurantes confirmées que l'inventaire donnait écrites « nulle part », tu annotes ou remplaces les ADR des décisions renversées, et tu notes l'état de la version ; »

La fiche qui m'est servie est `architect-approfondi`, dans son état d'avant `1716875` : elle n'a pas la puce sur le point d'arrêt du visa, et garde « M-n ». À retenir pour la sonde de #647.

## Retour

**Statut** : `revue requise`. Tout ce qui était demandé est écrit. Un point revient au mainteneur : le lieu d'attente du code sans régénération (point 6 du brief).

### Passages écrits, par issue
Tous dans `/home/user/outil_usp/`, non commités.

| Issue | Fichier | Passage |
|---|---|---|
| #649 | `docs/adr/0010-workflows-bornes-docwriter-unique-revue-finale.md` | annotation finale du 23/12 (seul ajout) |
| #648 | `docs/adr/0018-tri-des-constats-hors-perimetre-apres-la-remise.md` | annotation finale ; deux renvois entre crochets dans le corps (ligne E5 du § 2 ; § 5, point 1) |
| #648 | `CONTEXT.md` | « Problème marquant » : E2, E5, urgence |
| #645 | `docs/adr/0023-revue-de-version.md` | annotation finale : points du corps lus autrement, revue ciblée, étiquette, sept écarts, rapport aux ADR 0007, 0008, 0010, 0018 et 0021 |
| #645 | `docs/adr/0007-une-branche-de-travail-a-la-fois.md` | 1re annotation du 23/12 (périmètre en séance, plus de cinq numéros, lot des mineurs) |
| #645 | `CONTEXT.md` | « Revue de version », « Défaut mineur », « Audit de version », « Plan de correction » |
| #646 | `docs/adr/0011-plateforme-ci-production-des-references.md` | annotation finale (seul ajout) |
| #646 | `docs/adr/0007-…` | 3e annotation du 23/12 (branche éphémère sans régénération) |
| #672 (m-87) | ADR 0013 et 0015 | en-tête de l'annotation du 22/12, redatée du 23 |
| #672 (m-87) | ADR 0023 | une phrase ajoutée au premier paragraphe cité (« Repris de… ») ; le `date:` de l'en-tête reste au 22/12 et y est expliqué |
| #672 (m-80, part ADR) | ADR 0015 | crochet à la décision 7 |
| #672 (m-90) | `docs/adr/0007-…` | 2e annotation du 23/12 (`claude/sauvegarde-78e-point`) |
| #672 (m-91) | `CONTEXT.md` | « Consultation » |

- **Fichiers partagés** : ADR 0007 (#645, #646, #672), ADR 0023 (#645, #672), `CONTEXT.md` (#645, #648, #672). Les passages sont des blocs distincts, à indexer séparément.
- #646 a déjà son commit `1716875` : les annotations des ADR 0011 et 0007 demandent un second commit.
- **Entrées sur le visa** : aucune entrée de `CONTEXT.md` ne devient fausse (`grep`). Il n'y a pas d'entrée « Visa » ; je n'en ai pas créé.

### Avis sur le point 6
**Favorable à la branche éphémère.** Je ne vois pas de meilleure solution :
- du code non commité se perd en session cloud ;
- `claude/sauvegarde-<issue>` a un contenu fermé aux sorties brutes ;
- commiter puis viser contredit CV-29.

**Contradiction levée** : l'ADR 0007 (annotation du 24/09) réserve cette branche à la régénération. D'où la 3e annotation de l'ADR 0007, qui n'était pas dans le brief.

Quatre réserves :
1. **Confirmation du mainteneur.** Le mainteneur a décidé le point d'arrêt et demandé que le lieu soit écrit. Le choix du lieu est de la session, et il élargit une exception bornée. L'ADR 0011 le dit « à confirmer par le mainteneur avant la fusion ». Une fois la réponse donnée, il faut y remplacer cette ligne.
2. **Patch non numérique.** La branche éphémère ne porte aucun `.rds` : le patch se fait donc sur la branche de travail, après le visa. La skill ne le dit pas.
3. **Contrôle manquant dans la skill.** Texte proposé, après le dernier commit : « `git diff --quiet <tête visée> HEAD -- R app.R tests ':(exclude)tests/reference'` rend 0 ; sinon le tableau visé n'est pas celui du code entré ». Commande non exécutée.
4. **« CI verte à chacun ».**
   - `ci.yml` ne se déclenche que sur PR, sur `main` ou à la main : rien ne tourne sur la branche éphémère.
   - Un nouveau push sur la PR annule l'exécution en cours (`cancel-in-progress`). Il faut donc pousser `moteur:`, attendre le vert, puis pousser `app:`. À écrire dans la skill.

### Preuves
- **Vérifié** :
  - les huit SHA des ADR 0010, 0011 et 0023 (`git cat-file`) ; `51d3fbc` et la reprise de `141f423` (API, commits de la PR #629) ;
  - la branche de sauvegarde est absente du dépôt distant (`git ls-remote`) ;
  - #620 : p-values 0,023 et 0,010, ECHEC des deux côtés à 0,10, plage ]0,010 ; 0,046] ;
  - les trois notices du `.tex` n'ont pas de mention, et l'inventaire les classe [P] ;
  - les deux lignes de `regulatory` au § 3 de `routage.md` ;
  - les annotations concordent avec les ajouts de la session à `docs/agents/revue-de-version.md`, lus en cours de rédaction ;
  - aucun mot-clé de fermeture dans mes ajouts ; `git diff --check` vide.
- **Repris de l'état final de la revue, non recontrôlé** : trois dérogations sur six branches, deux rappels de `docwriter` en S8, constat des trois notices écarté le 29/11.
- **Non fait** : aucune batterie lancée (aucun code touché) ; `docs/feuille-de-route.md` lue par recherche ciblée.

### Décision non résolue
- **Mainteneur** : confirmer la branche éphémère pour un résultat changé sans régénération. Je recommande oui.

### Critères déclenchés
- § 4.2 de `routage.md` : ADR annotés, dont l'exception de l'ADR 0007 élargie. Aucun résultat ni contrat partagé touché.

### Prochaine action recommandée
1. Poser la question au mainteneur.
2. Compléter la skill (réserves 2 à 4), par un commit `claude:` sous #646.
3. Commiter les annotations par issue selon le tableau.
4. Facultatif : dans `CLAUDE.md`, « Un problème hors périmètre… », ajouter « ou un résultat prêté à un texte non lu, sans le dire » (E5 étendu). Les critères de #648 ne le demandent pas.
