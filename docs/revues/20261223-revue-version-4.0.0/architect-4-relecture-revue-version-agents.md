# Relecture de fond — revue de version, agents et routage

*Rédigé par l'agent `architect-approfondi` (IA), revue de version 4.0.0, étape 4, consultation « revue de version, agents et routage », le 23/12/2026.*

Modèle annoncé par l'environnement de la consultation : `claude-fable-5-2`. L'effort appliqué n'est pas observable par l'agent. Dépôt lu à la tête `4943054` de `claude/revue-version-4.0.0` (les règles, les fiches, la CI et les ADR y sont identiques à `main` `3772147`). Aucun fichier du dépôt n'a été écrit ; `git status` est vide en fin de consultation.

**En bref.** Les 44 décisions du lot portent un verdict : 26 sont confirmées, 18 renvoient à l'un des huit constats ci-dessous (GR-1 à GR-8). Aucun constat ne touche un résultat du moteur. Deux demandent une décision du mainteneur à tête reposée : la suite à donner aux seuils de dix, dont le dépassement mène, si le plan de correction est accepté, à une seconde revue complète (GR-1), et ce que désigne « la version 4.0.0 » une fois la revue fusionnée (GR-2). Trois sont des défauts de règle ou de contrôle, prouvés par une commande : la procédure copiée du dépôt modèle n'a pas été confrontée aux règles propres à ce dépôt (GR-3), la fiche servie à la présente consultation est celle d'avant l'adoption de la revue de version, sans que le contrôle prescrit puisse le voir (GR-4), et le contrôle de CI qui doit refuser le fichier de revue hors brouillon ne bloque pas la fusion (GR-5).

## 1. Couverture

### 1.1 Ce qui a été lu

**En entier**

- Le brief commun de l'étape 4 et le message de lot.
- `docs/agents/revue-de-version.md` (229 lignes), `docs/agents/routage.md` (196 lignes), `docs/agents/issue-tracker.md`, `docs/agents/triage-labels.md`, `docs/agents/domain.md`.
- ADR 0023, ADR 0013 et ADR 0015, annotations comprises.
- `CLAUDE.md`, dans ses deux états : celui du commit `e52d7c3`, chargé au démarrage de la session, et celui de la branche (voir GR-4).
- `.claude/agents/architect.md` ; pour `actuary`, `regulatory`, `coder`, `audit`, `app-review` et `docwriter` : la mission de revue de version, « Retour », « Fin de mission », « Compte rendu » ou « Rapport ». Les trois fiches `-approfondi` par `bash .claude/outils/fiches_jumelles.sh --verifier` (« conformes à leur fiche de base »).
- `.github/pull_request_template.md` ; `.github/workflows/pdf-invariant.yml` ; dans `.github/workflows/ci.yml`, les lignes 1 à 125 et 550 à 720 (événements, filtre des chemins, agrégat des tests, compilation, job « Fiches d'agents »).
- `CONTEXT.md`, lignes 289 à 368 (section « Organisation des contributeurs », dont les dix entrées de la revue de version).
- `docs/feuille-de-route.md` : le § 7 en entier (l. 10102 à 10256) ; le § 8 en entier (l. 10257 à 10279) ; au § 6, les calibrations du routage du 75e au 83e point et les écarts et leçons des bilans d'A3 à A5 ; au § 4, les lignes M40, E-23/12 (correctif #643) et E-23/12 (revue de version).
- `docs/revue-de-version.md` : la rubrique 1 et les 44 lignes du lot ; inventaire `regulatory-2-inventaire-organisation.md`, lignes O-30 à O-59 et O-65 à O-77.
- Export : `pr-631.md`, `pr-643.md`, `pr-644.md` (dont le handoff du 23/12), `issue-523.md`, `issue-641.md`.
- `.github/etiquettes/v4.0.0.txt`.

**En partie**

- `.github/workflows/ci.yml`, lignes 126 à 549 (jobs de tests) : noms et conditions des jobs seulement.
- `docs/feuille-de-route.md` : au § 4, des extraits autour de Q-75-5, Q-79-3 à Q-79-5, Q-80-9, Q-81-8, Q-81-9 et Q-82-10 ; au § 6, les bilans de branche par leurs en-têtes.
- ADR 0007 : point 3 (correctif rapide), annotations du 09/10 (branche de sauvegarde) et du 10/11 (plafond de cinq numéros), liste des annotations. ADR 0011 et ADR 0010 : passages sur le patch des références. ADR 0018 : « Champ » et « Critères ». ADR 0021 : § 1 et titres des annotations.
- `tests/patcher_reference.R`, en-tête (l. 1 à 45).
- `docs/revues/20261223-correctif-641/` : la synthèse en entier, les deux rapports par leur tête.
- `README.md` : la section « Routage du modèle et de l'effort ».

**Non lu**

- Le reste de `README.md`, de `CONTEXT.md` et de la feuille de route ; `docs/exigences.md` ; le `.tex` ; les ADR hors de ceux cités ; les autres inventaires (lignes A-n, R-n, C-n, T-n : les décisions ont été lues dans la rubrique 2 du fichier de revue).
- Les exports des autres PR, sauf deux lignes de `pr-632.md` (relance de l'étape 6b).

### 1.2 Mesures exécutées

| Objet | Commande | Résultat |
|---|---|---|
| Patchs locaux des références (D-247) | script R de comparaison feuille à feuille des `.rds` de `0881e33` et de `fa83766` contre leur parent (`readRDS`, `identical()`), hors dépôt | `0881e33` : une feuille modifiée par cas, de type chaîne (`tests[[31]]$loi`), cinq cas ; `fa83766` : une feuille ajoutée par cas, logique `NA` (`metadata$activite_perequation`), sept cas ; aucune autre feuille modifiée |
| Fiches servies (GR-4) | `git reflog` ; `git show e52d7c3:.claude/agents/<fiche>.md \| grep -c -i 'revue de version'` | session démarrée sur `e52d7c3` à 06:20:37 UTC ; 0 occurrence dans les six fiches à ce commit, 1 à 3 sur la branche |
| Vérifications requises (GR-5) | `gh api repos/…/rulesets/<id>` (lecture seule) | « Protection main » : cinq contextes requis, sans « Fiches d'agents » |
| Commande de l'étape 2 (GR-3) | `git log --oneline 3dae8bb..origin/main -- docs/handoff.md \| wc -l` | 0 |
| Étiquette et `main` (GR-2) | `git diff --stat e25dc06 3772147 -- docs/latex R app.R tests DESCRIPTION` ; `md5sum R/engine.R` | `.tex` (9 lignes) et PDF diffèrent, `\versiondoc` 5.2 puis 5.3 ; `R/engine.R` inchangé (`393cfe9d…`) |
| Consignes absentes des règles (GR-7) | `grep -rni 'butoir'` et `grep -niE 'navigateur\|chromium'` sur `CLAUDE.md`, `.claude`, `docs/agents`, `.github` | aucune occurrence |
| Volume à auditer (GR-1, GR-6) | `wc -l` | `R/` et `app.R` : 26 547 lignes ; `tests/` : 112 fichiers R, 99 251 lignes |

### 1.3 Verdict par décision

« Confirmée » : la décision tient sur ses mérites. « → GR-k » : le constat peut changer la décision ou la manière de l'appliquer.

| D-n | Verdict | Justification |
|---|---|---|
| D-86 | → GR-7 | Sur l'organisation, la règle est bonne (cinq fermetures sur cinq dans A5, contre deux sur six dans S11), mais elle n'est écrite que dans la feuille de route. Le fond (sources gardées en mention datée) relève d'`actuary`. |
| D-114 | → GR-8 | La dispense de la revue réglementaire d'avant remise a été étendue à `regulatory` par la session, sans que la revue de version en rende le livrable. |
| D-208 | confirmée | Le principe répond à un besoin réel de ce dépôt (quinze PR en cinq jours, décisions prises vite, dossier relu par un tiers). Son échelle ici est l'objet de GR-1. |
| D-209 | → GR-3 | La dérogation est une instruction du mainteneur, consignée (E-23/12). Sa conséquence : une règle de 21 fichiers adoptée en 32 minutes, sans consultation d'`architect`. |
| D-210 | → GR-3 | La copie telle quelle laisse dans la procédure des renvois morts et des règles en tension avec les ADR de ce dépôt. |
| D-211 | confirmée | Conforme à la décision 1 de l'ADR 0013 (`regulatory` sur Opus, sans fiche `-approfondi`, jamais Fable). |
| D-212 | confirmée | Adaptation juste aux usages du dépôt. Les renvois morts qui subsistent dans le texte copié sont dans GR-3. |
| D-213 | → GR-1 | Les marques « À ADAPTER » sont toujours là ; personne n'a décidé de ces valeurs pour ce dépôt. |
| D-214 | confirmée | Cohérent avec l'objet de la revue. Le coût n'est borné par rien et l'effort appliqué reste non observable : les bilans du journal de cette revue en seront la première mesure. |
| D-215 | confirmée | Une seule réponse du mainteneur, tracée dans la PR #644 ; le plafond de trois par branche reste entier pour le reste. |
| D-216 | → GR-6 | Pour l'interface, le réglage de la revue de version (Sonnet) est plus faible que celui d'une revue finale ordinaire de ce dépôt (Opus). |
| D-217 | confirmée | Un désaccord entre deux relecteurs déjà servis par Fable ne gagne rien à une troisième consultation Fable d'office ; le mainteneur tranche de toute façon. |
| D-218 | confirmée | Coût mesuré : une consultation de 985 s (bilan collé dans la PR #644) ; l'accord permanent évite une question sans enjeu. |
| D-219 | confirmée | L'audit du code lit une théorie déjà arrêtée ; l'exception M32 de la règle 9 couvre un écart de concordance entre code corrigé et `.tex` en attente. |
| D-220 | confirmée | Le critère d'importance donné aux relecteurs (résultat final, verdict, validité de la version, retour en arrière coûteux) fait office de critère commun. La charge de questions pour le mainteneur est traitée dans GR-1. |
| D-221 | → GR-1 | Même objet que D-213 : seuil et alerte. |
| D-222 | → GR-2 | Sans étiquette de clôture, l'état corrigé par la revue n'a pas de nom propre dans un dépôt où une version est définie par son étiquette. |
| D-223 | → GR-6 | Les corrections de l'étape 6 ne passent jamais par `/code-review`, que la version crédite de ses trouvailles les plus nettes. |
| D-224 | → GR-2 | La définition du § 8 contredit celle du glossaire. |
| D-225 | confirmée | Périmètre confirmé par le mainteneur le 23/12 ; les PR #640 et #643 sont bien dans l'intervalle relu. La mention « à confirmer » du § 8 reste à lever (défaut mineur). |
| D-226 | → GR-3 | L'exception au périmètre fermé n'est pas annotée dans l'ADR 0007, où toutes les exceptions précédentes le sont. |
| D-227 | → GR-5 | Le second passage complet de CI n'est pas nécessaire au contrôle qui le motive. |
| D-228 | confirmée | `ci.yml` n'écoute pas `edited` ; un workflow léger distinct, qui se relance quand le corps de la PR change, garde son motif. |
| D-229 | → GR-5 | Le job qui porte le contrôle n'est pas une vérification requise. |
| D-230 | → GR-4 | Les missions sont écrites dans les fiches, mais celle d'`architect-approfondi` n'a pas été servie à la présente consultation ; le même écart est probable pour les autres relecteurs. |
| D-231 | confirmée | Les dix entrées sont nettes et « constat » garde son sens. Deux réserves : l'entrée « Version » (GR-2) et la coexistence de « défaut mineur » avec « constat mineur écarté » (GR-3). |
| D-232 | confirmée | Ne pas reprendre `docs/handoff.md` et `docs/agents/handoff.md` est cohérent avec la règle du handoff en commentaire de PR. Les renvois restés dans le texte copié sont dans GR-3. |
| D-233 | confirmée | La rubrique a produit des constats dès l'étape 4 de S10 (bilan de S10, leçon (iv)) ; les deux fiches la portent (`audit.md` l. 35, `architect.md` l. 37). |
| D-234 | confirmée | Le motif du plafond de tours tient toujours : la fiche de la présente consultation plafonne à 80 tours, celle de routine à 60. Le motif « profil lisible au journal par le nom d'agent » est affaibli depuis l'ADR 0023, qui sert trois profils (`high`, `xhigh`, Fable) sous un même nom : pas assez pour rouvrir. |
| D-235 | confirmée | Décision d'ordonnancement dont l'effet est épuisé : S8 fusionnée à 08:09 UTC le 27/11, S9 ouverte à 09:10 UTC. |
| D-236 | confirmée | Cas unique, sur décision expresse, branche supprimée depuis (Q-80-10 (a)) ; le besoin est traité par D-237. L'annotation manquante de l'ADR 0007 est un défaut mineur. |
| D-237 | → GR-7 | Pratique constante depuis le 73e point, motivée, mais écrite nulle part dans les règles ; la fiche `architect` dit même le contraire. |
| D-238 | confirmée | Apport constaté à la calibration du 80e point : l'une a évité d'étendre S10 à Merz-Wüthrich, l'autre a donné une forme tenue sans retouche. |
| D-239 | confirmée | Conforme au § 5.2 de `routage.md` (l'accord du mainteneur lève le plafond) et tracé dans la PR #632. |
| D-240 | confirmée | Conforme à l'annotation du 10/11 de l'ADR 0007 : au-delà de cinq numéros, décision expresse consignée. |
| D-241 | confirmée | Placer les revues périodiques avant le jalon final a fait apparaître #634 et #636 à temps ; les pièces sont dans `docs/revues/20261129-s11-cloture/`. |
| D-242 | confirmée | Nom sans ambiguïté avec la branche A4 du 12/10. |
| D-243 | confirmée | Emplois sur accord, tracés, conformes au § 10 de `routage.md`. Les cinq emplois d'`app-review` sur Opus sont une pièce de GR-6. |
| D-244 | confirmée | L'écart est reconnu, sans effet sur un résultat, et la présente revue le comble : l'ADR 0022 est relu sous Fable par la consultation « architecture » (sous réserve de son verdict sur D-93 et D-94). |
| D-245 | → GR-7 | La consigne est déjà écrite (`routage.md` l. 146 et décision M40 (a)), contrairement à ce que dit l'inventaire ; elle n'est pas tenue de façon fiable. |
| D-246 | → GR-7 | Consigne en vigueur, absente de `CLAUDE.md` et de la fiche `app-review`. |
| D-247 | confirmée | Mesuré : les deux patchs ne posent qu'une chaîne et un `NA` logique, toutes les autres feuilles identiques au bit près ; c'est le cadre écrit de l'ADR 0011 et de `tests/patcher_reference.R`. |
| D-248 | confirmée | Application d'une règle antérieure (`CONVENTIONS.md` l. 91 à 93 ; `CLAUDE.md`, « Documentation LaTeX ») ; les entrées `fiche:bartels` et `mw:m3dw` existent au suivi. Le fond des paragraphes déplacés relève d'`actuary`. |
| D-249 | → GR-6 | Juste pour les audits de branche. La même pièce pèse sur l'audit de version, qui repose sur ce seul vérificateur. |

## 2. Constats de version

Chaque conclusion est marquée *vérifiée* (pièce lue ou commande exécutée), *hypothèse* ou *non vérifiée*. Les numéros de ligne sont ceux de la tête de la branche de revue.

### GR-1 — Les seuils de dix n'ont pas été fixés pour ce dépôt, et le plan qu'ils déclenchent se termine par une seconde revue complète

- **Nature** : décision à reconfirmer.
- **Importance** : haute.
- **Objet** : D-213 et D-221 ; l'échelle de D-208.

**Constat et preuve.**

1. *Les valeurs ne sont pas décidées ici.* `docs/agents/revue-de-version.md`, l. 174 et 176 : « Au-delà de dix (**À ADAPTER**) », deux fois. L'ADR 0023, points 18 et 26 : « Valeur de départ, que chaque projet adapte ». `docs/agents/routage.md`, l. 166, range « seuil de défauts et seuil d'alerte » parmi ce qu'un projet adapte. L'inventaire n'a trouvé aucune décision propre à ce dépôt (ligne O-34). *Vérifié.*
2. *Ce que le dépassement entraîne.* Au-delà de dix défauts reconnus, la session propose un plan de correction : des branches de trois à cinq issues, puis une « nouvelle revue de version, complète, depuis l'étape 1 » (`revue-de-version.md`, l. 15 et 183). Cette complétude n'est pas une décision du mainteneur : c'est la mise en œuvre f de l'ADR 0023, « choisie par la session, non soumise au mainteneur (modifiable sans rouvrir les points 1 à 26) » (l. 81 et 88). *Vérifié.*
3. *L'échelle de la revue en cours.* 286 décisions à l'inventaire, là où l'ADR 0023 écrit que la revue « ne doit pas être énorme » (l. 19). Cinq consultations d'inventaire, de 800 à 985 s chacune, avec des contextes allant jusqu'à 301 467 tokens (bilan du journal, commentaire `7983558096` de la PR #644). Onze consultations de relecture en effort `xhigh`, dont neuf sous Fable (`docs/revue-de-version.md`, rubrique 2, « Relecture de fond », l. 82 à 100). Reste l'audit de version : 26 547 lignes de `R/` et d'`app.R`, 99 251 lignes de tests. Seule mesure antérieure de Fable en `xhigh` dans ce dépôt : la mission #296, six consultations, contexte moyen 287 958 tokens, durée moyenne 1 104 s (feuille de route, § 7, ligne du 15/10). *Vérifié* pour ces chiffres ; le coût de l'audit de version n'est mesuré nulle part (*non vérifié* ; l'ADR 0023 le dit lui-même, l. 155).
4. *Dix est à portée.* Est un défaut toute « contradiction entre code et documentation » (`revue-de-version.md`, l. 133). Le document fait 23 722 lignes, tenues synchrones avec un moteur de 19 926 lignes ; onze relecteurs, puis plusieurs consultations d'audit, classent chacun la gravité de leur côté (ADR 0023, point 16). *Hypothèse* : le compte ne sera connu qu'à la fin de la première séance.
5. *Pendant ce temps, le projet attend.* Une seule branche de travail à la fois (ADR 0007, point 1), et aucun cadrage de la version suivante avant la clôture (ADR 0023, point 3). *Vérifié.*

**Ce que cela change.** Aucun résultat. Si plus de dix défauts sont reconnus, la session devra proposer un plan dont la fin obligée est une seconde revue complète : les 286 décisions inventoriées de nouveau, plus celles des corrections ; le document relu en entier ; tout le code audité. Le coût et le calendrier du projet en dépendent, et rien n'a été décidé pour ce dépôt.

**Solutions.**

1. **Maintenir** dix, dix, et la nouvelle revue complète ; lever les deux marques « À ADAPTER » par une décision datée. Effet : règle identique au modèle. Coût : nul aujourd'hui ; une seconde revue complète si le seuil est franchi et le plan accepté.
2. **Garder dix, et rendre ciblée la revue qui suit un plan de correction.** Elle porterait sur les décisions prises pendant la correction, sur les parties de la théorie que la correction a modifiées, et sur le diff des branches de correction avec les interfaces touchées, à la profondeur de l'audit de version. Effet : un plan reste possible sans doubler la revue. Coût : une annotation de l'ADR 0023 (mise en œuvre f) et trois lignes de la procédure ; un défaut situé hors de ce que la correction a touché n'est pas relu une seconde fois.
3. **Ne compter pour le seuil que les défauts de résultat ou de conformité** : ceux qui remplissent un critère E1 à E4 ou E6 de l'ADR 0018 (σ_USP, verdict, p-value, conformité réglementaire, reproductibilité). Les autres défauts majeurs, de documentation ou d'organisation, se corrigent sans compter. Effet : le seuil mesure ce qui compte pour le dossier. Coût : une règle propre au dépôt ; un classement de plus par défaut.
4. **Abaisser à cinq**, la taille d'une branche de travail (ADR 0007, annotation du 10/11/2026) : c'est l'option que la session du modèle recommandait (ADR 0023, l. 121). Effet : cohérence avec le plafond des branches. Coût : à cette échelle, un plan presque certain.

**Avis du relecteur.** La solution 2, décidée avant le décompte de la première séance. La valeur de dix peut rester : c'est sa conséquence, refaire toute la revue, qui n'est pas à l'échelle de ce dépôt. La solution 3 s'y ajoute si le mainteneur veut un seuil qui distingue un défaut de fond d'un défaut de rédaction.

### GR-2 — Une fois la revue fusionnée, « version 4.0.0 » désignera deux états différents du dépôt

- **Nature** : décision à reconfirmer.
- **Importance** : haute.
- **Objet** : D-222 et D-224 ; l'entrée « Version » du glossaire (D-231).

**Constat et preuve.**

1. *Deux définitions.* Feuille de route, § 8, l. 10259 : « Lecture retenue : une version est un état de `main` désigné par une étiquette `v<Version>` » (écrit par la session, « à confirmer par le mainteneur »). `CONTEXT.md`, l. 337-338 : une version « est close par la fusion de sa revue de version ». La première désigne un commit fixe, la seconde un commit postérieur. Elles ne coïncident que si la revue ne corrige rien. *Vérifié.*
2. *L'étiquette ne bouge pas.* `.github/etiquettes/v4.0.0.txt` : cible `e25dc06`, md5 de `R/engine.R`, PDF en `\versiondoc` 5.2, 487 pages. ADR 0021, § 1, point 5 : une erreur relevée après la pose « ne se corrige ni dans le fichier ni par un déplacement de l'étiquette ». *Vérifié.*
3. *`main` s'en écarte déjà pour le document.* `git diff --stat e25dc06 3772147 -- docs/latex R app.R tests DESCRIPTION` : le `.tex` (9 lignes) et le PDF ; `\versiondoc` vaut 5.3 depuis le correctif #641. `R/engine.R` est identique (`md5sum` : `393cfe9d2ff8b4c1f355baf681a83740`, celui du message de l'étiquette). *Vérifié.*
4. *La revue peut changer le code et des résultats*, et sa clôture n'est notée que dans la feuille de route. ADR 0023, l. 151 : « Une revue de version peut en changer : tableau avant / après et visa restent dus » ; point 21 : clôture « dans la seule feuille de route ». L'option « feuille de route et tag » était celle que la session du modèle recommandait ; elle est écartée « sans raison consignée » (l. 127). *Vérifié.*
5. *Le numéro que lit l'utilisateur.* `DESCRIPTION` : `Version: 4.0.0`, restitué par l'affichage (`R/display_helpers.R`, l. 3390 : « Version de l'outil : … (DESCRIPTION) »). L'usage de ce dépôt après une étiquette est écrit : un jalon court, donc un nouveau numéro, suit une branche qui « change une p-value ou un verdict sur une entrée admissible » (Q-75-5 (a), feuille de route, § 4 ; d'où le numéro 3.1.1). La procédure de revue de version ne dit rien du numéro ni d'une étiquette. *Vérifié.*

**Ce que cela change.** Si une correction de la revue touche le moteur, deux états porteront le numéro 4.0.0 : celui de l'étiquette et celui de la clôture, avec des résultats qui peuvent différer. Un rapport produit par l'un ou par l'autre affichera la même version. Pour le dossier, le numéro ne suffira plus à dire de quel état vient un chiffre. Si la revue ne touche ni `R/` ni `app.R`, la question se réduit au document, que `\versiondoc` distingue déjà.

**Solutions.**

1. **Maintenir** : clôture dans la feuille de route seule, « version 4.0.0 close » valant le SHA de fusion noté au § 8. Coût : nul. Deux états sous un même numéro si le code change ; une phrase du § 8 ou du glossaire reste à corriger pour n'avoir qu'une définition.
2. **Appliquer à la revue l'usage existant du dépôt.** Si la revue change `R/`, `app.R` ou un résultat, la branche porte le numéro suivant dans `DESCRIPTION` (4.0.1) et la fusion est suivie d'une PR d'étiquette (ADR 0021). Si elle ne change que la documentation et les règles, pas de numéro nouveau. Effet : un numéro, un état. Coût : dans le premier cas, une PR d'étiquette et son préalable, la batterie sous Windows ; une annotation du point 21 de l'ADR 0023 pour ce dépôt.
3. **Définir la version par sa clôture et n'étiqueter qu'après la revue.** Effet : une règle simple pour les versions à venir. Coût : l'ordre de l'ADR 0021 change (l'étiquette suit aujourd'hui le jalon), et la 4.0.0, déjà étiquetée, n'est pas réglée.

**Avis du relecteur.** La solution 2 pour la 4.0.0, à décider avant l'étape 9. Dans tous les cas, une seule définition doit rester entre le § 8 et le glossaire. Le sujet recoupe l'ADR 0021, relu par la consultation « jalons et étiquettes » : si elle rend un avis sur le même point, les deux avis font un seul constat.

### GR-3 — La procédure copiée du dépôt modèle n'a pas été confrontée aux règles propres à ce dépôt

- **Nature** : défaut, majeur.
- **Importance** : normale.
- **Objet** : D-209, D-210 et D-226 ; ADR 0023, « Rapport aux ADR acceptés ».

**Constat et preuve.**

*La cause.* La section « Rapport aux ADR acceptés » de l'ADR 0023 (l. 130 à 137) examine trois ADR : ceux qui existent dans le dépôt modèle (ici 0013 et 0015, plus un ADR du modèle « sans équivalent ici »). Aucun des ADR propres à ce dépôt que la procédure touche n'y figure : 0007 (branche de travail), 0008 (PDF), 0010 (règles 9 et 10), 0018 (tri des mineurs), 0021 (étiquettes). La PR d'adoption, #643, est restée ouverte 32 minutes (créée à 06:13:23 UTC, fusionnée à 06:45:51 UTC). Le bilan du journal de sa session ne montre aucune consultation d'`architect` (commentaire `7982118960` : `actuary-approfondi`, `docwriter`, `general-purpose`, `regulatory`), alors que `docs/agents/routage.md`, § 3, confie à `architect`, en jugement, la « rédaction d'un ADR d'organisation » et la « relecture d'une PR ou d'un diff de processus ». Les deux reports précédents depuis le modèle avaient eu leur branche (ADR 0013, PR #176 ; ADR 0015, PR #337), et l'ADR 0015 porte une « Évaluation de pertinence pour ce projet » en sept points, tranchés par le mainteneur. L'ADR 0023 n'en a pas. *Vérifié.*

*Les effets relevés*, chacun *vérifié* par lecture, le premier par une commande :

1. **Une commande qui ne rend rien.** `revue-de-version.md`, l. 57, fait recenser les handoffs par `git log -p <départ>..origin/main -- docs/handoff.md`. Ici : 0 commit. La correspondance (`CLAUDE.md`, l. 164 ; ADR 0023, l. 12) renvoie aux commentaires de PR, mais une session qui suit le texte de la procédure obtient un résultat vide, sans erreur.
2. **Un renvoi vers un fichier absent.** L'étape 9, point 6 (l. 123), renvoie à « Sortir du brouillon » de `docs/agents/handoff.md`. L'ADR 0023, l. 144, cite ce fichier parmi ceux que la décision modifie.
3. **Un handoff qui n'existe pas sous cette forme.** Le fichier de revue est « retiré avant le handoff de fin de branche », lequel serait un commit, « le dernier de la branche » (ADR 0023, point 20 et l. 137 ; trame, l. 192). Ici, le handoff est un commentaire de PR, fait à la demande du mainteneur (`CLAUDE.md`, « Git et GitHub »), et le dernier commit d'une branche est celui du PDF.
4. **Une forme de décision qui n'a plus cours.** La procédure fait consigner les décisions des séances en « M-n » (l. 57, 120 et 166 ; fiche `architect`, l. 46). La dernière décision M-n du dépôt est M42, du 27/10/2026 ; toutes celles de la version sont des lignes E-jj/mm, « sans numéro M » (feuille de route, l. 5683 et 5684). Rien ne dit laquelle des deux formes prendront les décisions des séances.
5. **Deux sorts pour un défaut mineur.** La procédure propose de « les corriger sur la branche, en faire des issues, ou les laisser », avec « une seule issue pour le lot » (l. 144 et 170 ; ADR 0023, point 17). `CLAUDE.md` et l'ADR 0018 posent qu'« un mineur est écarté », sans issue. Le champ de l'ADR 0018 est le problème « hors périmètre » : la procédure ne dit pas si un défaut mineur relevé en revue de version en relève. Le glossaire porte désormais deux entrées voisines, « Constat mineur écarté » (l. 333) et « Défaut mineur (revue de version) » (l. 354).
6. **Une exception sans trace dans l'ADR qu'elle touche.** L'ADR 0007, point 1, pose une « liste fermée d'issues, fixée par le plan d'`architect` », que `CLAUDE.md`, « Git et GitHub », répète sans réserve. L'exception n'est écrite que dans `CLAUDE.md`, « Revue de version », et dans l'ADR 0023, l. 152. Toutes les exceptions précédentes ont leur annotation dans l'ADR 0007, dont la dernière est du 15/11/2026. De plus, au-delà de cinq numéros, l'annotation du 10/11 exige une décision expresse consignée en trois endroits, et un bilan à partir de huit : la procédure ne dit pas si la décision prise en séance en tient lieu.
7. **Le procès-verbal quitte `main`.** L'étape 9, point 5, retire `docs/revue-de-version.md` : les 286 décisions, leurs verdicts et les décisions du mainteneur. L'option de le conserver est écartée « sans raison consignée » (ADR 0023, l. 126). Dans ce dépôt, « la traçabilité […] prime sur tout le reste » (`CLAUDE.md`, « Contexte »), et les rapports de fond sont « versés intégralement » dans `docs/revues/` (Q-54-10). Les rapports des relecteurs y sont versés ; le tableau réuni, non : il ne resterait que dans l'historique git.

**Ce que cela change.** Aucun résultat. Une session qui suit la procédure, « à suivre avant d'en ouvrir, mener ou clore une » (`CLAUDE.md`), doit lui appliquer de tête une table de correspondance écrite ailleurs, et les points 4 à 7 n'ont pas de réponse écrite. Le risque se concentre à l'étape 9 : décisions consignées sous une forme incohérente, procès-verbal perdu pour un relecteur externe, exception à l'ADR 0007 introuvable depuis cet ADR.

**Solutions.**

1. **Maintenir** : procédure identique au modèle, lue avec les correspondances. Coût : nul. Les points 4 à 7 restent sans réponse.
2. **Garder la procédure identique au modèle et réunir les écarts en un seul endroit** (le paragraphe « Écarts de ce dépôt » de `CLAUDE.md`, ou une section de l'ADR 0023), pour les sept points ; annoter l'ADR 0007. Effet : alignement sur le modèle préservé. Coût : une consultation d'`architect` en jugement, un commit `claude:` et un commit `docs:` ; le lecteur continue de lire deux textes.
3. **Corriger le texte de la procédure pour ce dépôt** (renvois, forme des décisions, sort des mineurs, versement du fichier dans `docs/revues/` avant son retrait), et annoter l'ADR 0023 d'un « Rapport aux ADR de ce dépôt », ainsi que l'ADR 0007. Effet : un seul document, qui se suit sans table. Coût : les mêmes consultations ; le texte s'écarte du modèle, et un futur alignement se fera à la main.

**Avis du relecteur.** La solution 3. Une procédure faite pour être suivie pas à pas ne devrait pas demander de table de correspondance, et le modèle annonce lui-même qu'il sera revu « après la première revue réelle » (ADR 0023, l. 154). Les règles du projet se corrigent à l'étape 6, les ADR à l'étape 9. Pour le point 7, verser l'état final du fichier dans `docs/revues/20261223-revue-version-4.0.0/` avant de le retirer : la CI ne refuse que le chemin `docs/revue-de-version.md`.

### GR-4 — La fiche servie à cette consultation est celle d'avant l'adoption de la revue de version, et le contrôle prescrit ne peut pas le voir

- **Nature** : défaut, majeur.
- **Importance** : normale.
- **Objet** : D-230 ; `docs/agents/routage.md`, § 2 et § 10.

**Constat et preuve.**

1. *Ce que la consultation a reçu.* Le prompt de la présente consultation est la fiche `architect-approfondi` sans sa section « Revue de version » et sans la puce de « Supervision » sur l'état des versions. Le `CLAUDE.md` chargé au démarrage n'a ni le paragraphe « Revue de version », ni la ligne sur la relance de la CI à la sortie du brouillon. *Observation directe du relecteur* ; un tiers peut la contrôler en comparant le transcript de la consultation à `git show e52d7c3:.claude/agents/architect-approfondi.md`.
2. *D'où cela vient.* `git reflog` : le conteneur de la session a cloné `e52d7c3` à 06:20:37 UTC (la tête de `main` à cette heure : la fusion de #640, du 01/12), puis est passé sur `claude/revue-version-4.0.0` à 08:00:02 UTC. La PR #643, qui apporte les missions, a été fusionnée entre les deux, à 06:45:51 UTC. À `e52d7c3`, les six fiches concernées comptent 0 occurrence de « revue de version » ; sur la branche, de 1 à 3. *Vérifié.*
3. *La règle ne voit pas ce cas.* L'étape 4 a été lancée après 08:09:01 UTC (commit `4943054`), neuf minutes après le changement de branche. `routage.md`, l. 30 et l. 191, fait attendre le rechargement d'une fiche modifiée, quinze minutes au plus, puis « vérifier le modèle servi », qui « fait foi ». Entre les deux états des fiches, le modèle n'a pas changé : seul le corps a changé, et le contrôle prescrit ne peut pas le voir. *Vérifié* pour la règle ; que les dix autres relecteurs aient reçu les anciennes fiches est une *hypothèse* (même session, même registre de fiches).

**Ce que cela change.** Pour l'étape 4, peu de chose : le brief portait la mission. Pour la suite, davantage. Si l'étape 7 part de la même session, la profondeur « Audit de version » de la fiche `audit` et la mission de revue de version d'`app-review` ne seront pas dans les fiches servies. Et l'étape 6 peut elle-même modifier des fiches, avec le même effet. La décision D-230 n'a d'effet que dans une session dont le commit de départ porte déjà les fiches.

**Solutions.**

1. **Maintenir** : les briefs portent la mission, comme à l'étape 4. Coût : nul. Tout repose sur chaque brief, et une fiche corrigée à l'étape 6 n'est pas servie.
2. **Ajouter une sonde.** Après un changement de branche ou une modification de fiche, la session demande à chaque agent concerné de citer une ligne de sa fiche (le titre de sa section de revue de version, par exemple) et la compare au fichier, avant toute consultation réelle. La sonde s'écrit dans `routage.md`, § 2, à côté du contrôle du modèle servi. Coût : un appel court par fiche.
3. **Lancer les étapes 7 et 9 depuis une session neuve.** Effet : les fiches de `main` sont servies. Coût : un handoff ; le défaut revient si l'étape 6 corrige une fiche sur la branche, que `main` n'a pas encore.

**Avis du relecteur.** La solution 2, dès maintenant : elle coûte peu et corrige l'angle mort de la règle. Une ligne dans la PR #644 devrait noter que les consultations de l'étape 4 ont été servies avec les fiches de `e52d7c3`.

### GR-5 — Le contrôle qui doit refuser le fichier de revue hors brouillon ne bloque pas la fusion

- **Nature** : défaut, majeur.
- **Importance** : normale.
- **Objet** : D-229 et D-227.

**Constat et preuve.**

1. *La règle.* `docs/agents/revue-de-version.md`, l. 122 : « La CI refuse une PR sortie du brouillon qui le contient encore. » *Vérifié.*
2. *Sa réalisation.* `.github/workflows/ci.yml`, l. 706 à 720 : l'étape « Fichier de revue de version retiré », dans le job « Fiches d'agents » (l. 695-696), exécutée sauf sur une PR en brouillon (l. 711). *Vérifié.*
3. *Ce job n'est pas requis.* Le ruleset « Protection main » exige cinq contextes : « Fichiers modifiés », « Tests du moteur (unitaires, reproductibilité) », « Compilation de la documentation LaTeX », « PDF versionné à jour du .tex » et « mots-cles-fermeture ». « Fiches d'agents » n'en fait pas partie (`gh api repos/…/rulesets/23991563`, lecture seule, le 23/12/2026). Si l'étape échoue, la PR affiche une croix rouge mais reste fusionnable. Il en va de même du contrôle des fiches jumelles de l'ADR 0013, porté par le même job depuis avant la version. *Vérifié.*
4. *Aucun cas négatif connu.* La PR #643 ne contenait pas le fichier ; la PR #644 est en brouillon, où l'étape est sautée. Le dépôt exige pourtant, pour tout contrôle, « un cas négatif exécuté » (Q-79-5 ; `.claude/agents/audit.md`, l. 35). *Hypothèse* : aucun journal de CI n'a été consulté.
5. *Le second passage complet de CI (D-227) a été ajouté pour ce contrôle.* `ci.yml`, l. 7-8 : « la sortie du brouillon relance les contrôles, dont celui du fichier de revue de version ». Or `pdf-invariant.yml` écoute déjà `ready_for_review`, est sauté sur un brouillon (l. 43), est requis, et ne lance pas R (délai de 5 minutes, l. 45). Le second passage garde un intérêt propre : il reteste le commit de fusion contre la tête de `main` du moment. *Vérifié* pour les fichiers ; l'intérêt est une appréciation.

**Ce que cela change.** Aucun résultat. L'étape 9 s'appuie sur un garde-fou qui ne retient rien : si le retrait du fichier est oublié, la fusion reste possible, le fichier arrive sur `main`, et le job y échoue ensuite à chaque push sans rien bloquer.

**Solutions.**

1. **Maintenir** : contrôle indicatif ; la case du modèle de PR et le point 5 de l'étape 9 suffisent. Coût : nul.
2. **Ajouter « Fiches d'agents » aux vérifications requises** du ruleset. Effet : le refus devient réel, et le contrôle des fiches jumelles aussi. Le job n'a pas de filtre de chemins : il rend toujours un statut. Coût : un réglage fait par le mainteneur, sans code.
3. **Déplacer l'étape dans `pdf-invariant.yml`**, déjà requis et déjà sauté en brouillon. Effet : refus bloquant ; `ci.yml` n'a plus besoin de `ready_for_review` pour ce contrôle, et le second passage complet devient un choix séparé. Coût : un commit `repo:`, à placer en respectant la règle d'ordre de l'ADR 0021 sur les workflows.

Dans les cas 2 et 3, exécuter une fois le cas négatif : un lancement manuel de `ci.yml` sur la branche de revue doit échouer à cette étape tant que le fichier est présent (l. 711 : l'étape tourne pour tout événement autre qu'une PR en brouillon).

**Avis du relecteur.** La solution 2, avec le cas négatif exécuté sur la branche de la PR #644 avant l'étape 9. Le second passage de CI peut rester pour ce qu'il reteste ; ce contrôle ne suffit plus à le justifier.

### GR-6 — L'audit de version repose sur un seul vérificateur, et relit l'interface avec un réglage plus faible qu'une revue finale ordinaire

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-216, D-223 et D-249.

**Constat et preuve.**

1. *Les réglages de l'étape 7.* `revue-de-version.md`, l. 27-28 : `audit` sur Opus, « jamais Fable », en `xhigh` ; `app-review` sur « Sonnet (fiche) », en `high`. L'option « `app-review` en `xhigh`, ou sur Opus en `xhigh` » est écartée « sans raison consignée » (ADR 0023, l. 113). *Vérifié.*
2. *La règle ordinaire de ce dépôt est plus forte pour l'interface.* `CLAUDE.md`, règle 10 : `app-review` en `model: "opus"` pour la revue finale complète quand l'interface est touchée (ADR 0015, décision D-P5, l. 97). Motif, l. 85 : l'écrivain et le vérificateur sur le même modèle partagent leurs angles morts. Dans S11, la relecture intégrale de l'interface a été faite sur Opus, sur accord (calibration du 81e point, feuille de route, l. 10060 : cinq emplois). La revue la plus profonde du dépôt relirait donc l'interface avec un modèle plus faible que la revue finale d'une branche ordinaire. *Vérifié.*
3. *Les angles morts d'`audit` sont documentés dans la version.* Le défaut CR1 a été « manqué par l'audit léger […] et par la revue finale `high` ; trouvé par `/code-review` » (l. 10011). Dans S10, « `/code-review` a de nouveau trouvé le défaut le plus net […] ; `audit` en `high` l'avait vu mais classé mineur » (l. 10035). `/code-review` apporte des lignes propres sur quatre branches sur cinq (l. 9945). *Vérifié.*
4. *`/code-review` n'intervient qu'en fin de revue.* À l'étape 9, point 4, sur le seul diff qui suit la tête auditée (`revue-de-version.md`, l. 121). Les corrections de l'étape 6 reçoivent un audit léger, puis l'audit de version (l. 96 et 104) : elles ne passent jamais par `/code-review`, que la règle 10 donne à toute correction d'une branche ordinaire. *Vérifié.*
5. *L'ADR le dit lui-même* : « indépendance limitée des relecteurs […] les angles morts sont peut-être communs (hypothèse, non mesurée) » (ADR 0023, l. 158).

**Ce que cela change.** L'étape 7 est la seule lecture du code de toute la revue, et ses constats font la seconde séance. Un défaut qu'elle ne voit pas n'est pas rattrapé ensuite : la revue finale ne porte que sur ce qui la suit.

**Solutions.**

1. **Maintenir** les réglages de la procédure.
2. **`app-review` sur Opus à l'étape 7**, comme en revue finale et comme dans S11. Coût : une consultation Opus au lieu de Sonnet.
3. **`/code-review` sur le diff des corrections de l'étape 6**, avant ou avec l'audit de version. Effet : toute correction de code de la branche reçoit ce que la règle 10 donne ailleurs. Coût : une passe.
4. **Les deux** (2 et 3).

**Avis du relecteur.** La solution 4. Elle ne touche pas à « Opus, jamais Fable » pour `audit`, que je ne conteste pas : l'angle mort de CR1 était de méthode, et la rubrique ajoutée le 28/11 l'a traité pour les audits de branche (D-249 tient sur ce point).

### GR-7 — Trois consignes en vigueur ne sont écrites que dans la feuille de route ; une quatrième est déjà dans les règles et n'est pas tenue

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-86, D-237, D-245 et D-246.

**Constat et preuve.** La feuille de route pèse 4,27 Mo et les fiches font lire ce fichier « par recherche ciblée » seulement (`architect.md`, l. 14) : une session neuve ne trouve pas une consigne qu'elle ne sait pas chercher.

| Consigne | Où elle vit | Ce que disent les règles | Preuve de son utilité |
|---|---|---|---|
| **D-86** — pas de ligne de fermeture sur une issue qui dépend d'une pièce extérieure sans date butoir ni repli | feuille de route, § 6, leçon (i) des bilans de S11 et d'A5 (l. 10052 et 10076) | rien : `grep -rni 'butoir'` sur `CLAUDE.md`, `.claude`, `docs/agents` et `.github` ne rend aucune ligne | S11 : « deux fermetures sur six » (l. 10044) ; A5, avec la règle : « cinq sur cinq » (l. 10076) |
| **D-237** — point d'étape hors branche, en deux consultations : `architect-approfondi` rend le plan sans écrire, `architect` consigne au premier commit `docs:` de la branche suivante | feuille de route, § 7, depuis le 73e point (l. 10220-10221), puis l. 10244-10245 ; Q-81-9 (a), Q-82-1 (a) | `routage.md`, § 3 : une seule fiche pour le point d'étape. `architect.md`, l. 28 : « Tu écris uniquement dans `docs/adr/` […] et `CONTEXT.md` », alors que le § 7 montre 23 consignations d'`architect` dans la feuille de route sur la seule version, et que la l. 46 de la même fiche lui demande d'y reporter les décisions | le partage répond au plafond de 80 tours, atteint les 17/10, 16/11 et 23/11 (l. 10135, 10209 et 10219) ; un commit `claude:` qui l'écrirait était prévu dès le 17/10 (Q-Ff-13, l. 10138) et n'a pas été fait |
| **D-246** — mesure dans un navigateur avant la sortie du brouillon, pour une branche d'affichage | feuille de route, § 6, calibration du 80e point (l. 10038) ; Q-81-8 (a) | rien : `grep -niE 'navigateur\|chromium'` sur `CLAUDE.md`, la fiche `app-review`, `routage.md` et le modèle de PR ne rend aucune ligne | S10 a été fusionnée avec la mesure « non faite à la fusion » (l. 10022) ; elle est faisable en session (A5, leçon (iii), l. 10078) |
| **D-245** — bilan du journal des agents collé dans la PR à la fin de chaque session cloud | **déjà dans les règles** : `routage.md`, l. 146, et décision M40 (a) du 23/10 (feuille de route, l. 5547) | l'inventaire (ligne O-76, reprise en rubrique 2) écrit que « ni `CLAUDE.md` ni `routage.md` ne la portent » : c'est faux pour `routage.md`, où la phrase est présente dès le départ de la version (`git show 3dae8bb:docs/agents/routage.md`, l. 142) | non tenue de façon fiable : « troisième occurrence connue » au 80e point (l. 10031), partielle sur S11 (l. 10048), absente pour la session cloud du 30/11 (l. 10098) ; avant la version, le § 7 note un journal absent ou inexploitable à onze points d'étape, du 05/10 au 22/10 |

Toutes ces lignes sont *vérifiées* par lecture ou par commande. Pour D-245, la cause n'est pas l'emplacement de la règle : le journal disparaît avec le conteneur, et un redémarrage imprévu l'emporte avant la fin de session.

**Ce que cela change.** Aucun résultat. Des consignes qui ont prouvé leur utilité dépendent de la mémoire du plan suivant ; l'une contredit la fiche de l'agent qui l'applique.

**Solutions.**

1. **Maintenir** : les plans et les briefs portent ces consignes. Coût : nul. Chacune tient tant qu'`architect` la reprend.
2. **Écrire D-86, D-237 et D-246 dans les règles, et rendre D-245 contrôlable.** D-86 : une ligne dans `CLAUDE.md`, « Git et GitHub », après « Corps de PR ». D-237 : la fiche `architect` (ce qu'elle écrit ; le partage en deux consultations) et la ligne « Point d'étape » de `routage.md`, § 3. D-246 : une phrase dans la fiche `app-review`, sous « Revue finale complète ». D-245 : une case dans le modèle de PR, et le bilan collé après chaque lot de consultations plutôt qu'en fin de session. Coût : un commit `claude:`, un commit `repo:`, la fiche jumelle régénérée ; une seule ligne nouvelle dans `CLAUDE.md`.
3. **Abandonner** D-246 comme règle générale et le « chaque session » de D-245 : seuls les plans les portent, au cas par cas. Coût : nul ; le risque de S10 (mesure non faite à la fusion) revient.

**Avis du relecteur.** La solution 2, à l'étape 6.

### GR-8 — La revue de version dispense de la revue réglementaire d'avant remise, sans en rendre le livrable

- **Nature** : décision à reconfirmer.
- **Importance** : normale.
- **Objet** : D-114.

**Constat et preuve.**

1. *La dispense.* `CLAUDE.md`, « Revues périodiques » : « Pour une version relue, la revue de version tient lieu de celles d'`actuary` et d'`app-review`, et de celle de `regulatory` avant la remise. » Dans l'ADR 0023, c'est la mise en œuvre i (l. 91), rangée parmi les choix « non soumis au mainteneur » ; l'extension à `regulatory` vient de la correspondance « expert », écrite par la session. *Vérifié.*
2. *Ce que rend la revue périodique.* Fiche `regulatory`, l. 3 : elle confronte « les formules, paramètres, barèmes et conditions implémentés dans le moteur et décrits dans la documentation au texte du règlement délégué ». L. 22 : « ton livrable est une matrice de conformité ». L. 31 : pour chaque élément, « l'extrait du texte, la fonction du moteur, la section de la doc, et un verdict ». La dernière est `docs/revues/20261129-s11-cloture/regulatory-matrice-cloture-s11.md` (D-241). *Vérifié.*
3. *Ce que la revue de version demande à `regulatory`.* Lire « la théorie de la version dans [son] domaine » et rendre « couverture, constats de version, défauts mineurs » (fiche, l. 38). Le code est lu à l'étape 7 par `audit`, « contre la théorie arrêtée », c'est-à-dire contre le document (`revue-de-version.md`, l. 104), non contre le règlement. La conformité du moteur au règlement n'est donc établie qu'à travers le document. Les données réglementaires placées en tête de `R/engine.R` (annexes II et XIV, barèmes de crédibilité) ne sont confrontées au texte par personne, sauf si le document les reproduit toutes. *Vérifié* pour les textes ; que le document ne les reproduise pas toutes est *non vérifié*.
4. *Pour la 4.0.0, rien ne manque.* La matrice du 29/11 existe, et le changement d'A5 a suivi le circuit 2, avec le contrôle de `regulatory`. *Vérifié* pour l'existence de la pièce ; son contenu n'a pas été lu.

**Ce que cela change.** Rien pour la 4.0.0. Pour une version future, relue puis remise : la matrice moteur ↔ règlement d'avant remise, pièce du dossier, ne serait plus due.

**Solutions.**

1. **Maintenir** la dispense telle qu'elle est écrite.
2. **Retirer l'extension à `regulatory`** : sa revue d'avant remise reste due. Coût : une phrase de `CLAUDE.md` ; une consultation de `regulatory` avant chaque remise, comme aujourd'hui.
3. **Garder la dispense, et faire rendre la matrice par la consultation de l'étape 4**, moteur compris. Coût : une consultation de relecture plus lourde ; un écart de plus avec la procédure du modèle.

**Avis du relecteur.** La solution 2. La remise est un acte distinct de la version (Q-82-9 (a) : « une remise de l'état étiqueté est un passage distinct après JS3 ») : la matrice d'avant remise lui appartient. `regulatory` examine aussi D-114 ; si son avis diffère, les deux font un seul constat.

## 3. Défauts mineurs

Aucun ne change un résultat, une décision ni l'usage de la version.

- `docs/agents/routage.md:3` — l'introduction dit que `regulatory` « n'est pas concerné », alors que la matrice du § 3 a désormais deux lignes pour lui (l. 51-52) ; `docs/adr/0015-modele-effort-agents-execution.md:40` écrit encore qu'« il reste hors de la matrice du § 3 ».
- `docs/agents/routage.md:10` — « `xhigh` pour la seule relecture de fond d'une revue de version », alors que la l. 181 donne aussi `xhigh` à l'audit de version.
- `docs/agents/routage.md:17` — l'effort passé à l'appel serait une « possibilité employée au § 10 mais pas encore ici », alors que la l. 25 du même § 2 l'emploie.
- `docs/agents/routage.md:110` — « `maxTurns` de la fiche (40, 60 ou 80) » : plus aucune fiche n'est à 40 (l. 21-22).
- `docs/agents/issue-tracker.md:7` — `gh` y est dit « absent » en session cloud ; il y est présent, et la recette d'export de l'étape 1 s'en sert (`docs/revue-de-version.md`, fin de la rubrique 1).
- `.claude/agents/architect.md:14-15` — « le fichier dépasse 600 Ko » pour la feuille de route (4,27 Mo) et « dépasse 100 Ko » pour `CONTEXT.md` (311 Ko).
- `CLAUDE.md`, « Documentation LaTeX », première puce — « ~20 500 lignes » pour un `.tex` de 23 722 lignes.
- `.claude/agents/regulatory.md:42` et `.claude/agents/architect.md:78` — la « Fin de mission » ne connaît pas la revue de version : `regulatory` a terminé « quand chaque paragraphe du périmètre a un verdict », `architect` quand « les décisions prises sont consignées », alors qu'à l'étape 4 il n'écrit rien.
- `docs/adr/0013-routage-modele-effort.md:59`, `docs/adr/0015-modele-effort-agents-execution.md:107` et `docs/adr/0023-revue-de-version.md:3` — annotations et ADR datés du 2026-12-22, date de la décision dans le dépôt modèle ; ils sont entrés ici le 23/12 (`db9cf75`), et leur forme de date diffère des annotations voisines.
- `docs/feuille-de-route.md:10259` — la mention « à confirmer par le mainteneur » subsiste après la confirmation du 23/12 (à lever à l'étape 9, comme le note la rubrique 1).
- `docs/feuille-de-route.md:10268` — la colonne « Branches (PR) » de la 4.0.0 omet #640 et #643, que la note de la l. 10270 rattache à l'intervalle.
- `docs/adr/0007-une-branche-de-travail-a-la-fois.md` — aucune annotation pour la branche `claude/sauvegarde-78e-point` du 27/11 (D-236), hors des six traits de l'annotation du 09/10 (l. 119 à 131) ; `CLAUDE.md`, « Git et GitHub », ne connaît que `claude/sauvegarde-<issue>`.
- `CONTEXT.md:306` — « Consultation : une sollicitation d'`architect` ou d'`actuary` » ; la revue de version consulte aussi `regulatory` comme relecteur.
- `docs/revue-de-version.md`, ligne D-245 de la rubrique 2 — « ni `CLAUDE.md` ni `routage.md` ne la portent » : inexact pour `routage.md` (l. 146). À corriger en reportant le verdict.

## 4. Questions pour un autre relecteur

- **`actuary`** — D-86, côté fond : fermer #377, #388 et #501 en gardant des sources de classe A « en mention datée » est-il défendable devant un relecteur externe ? (`.github/etiquettes/v4.0.0.txt`, « Limites » ; feuille de route, § 4, E-29/11 (Q-81).)
- **`regulatory`** — D-114 (GR-8) : la relecture de l'étape 4 établit-elle la conformité du moteur lui-même, ou seulement celle du document ? Le document reproduit-il toutes les données réglementaires placées en tête de `R/engine.R` ?
- **`audit`** (étape 7) — exécuter le cas négatif de l'étape de CI « Fichier de revue de version retiré » (`ci.yml`, l. 706 à 720 ; GR-5). D-247 : le refus d'une feuille numérique par `tests/patcher_reference.R` a-t-il un cas négatif dans les tests ? Je n'ai mesuré que les deux patchs faits.
- **`app-review`** (étape 7) — D-246 : dans quelles sessions la mesure au navigateur est-elle réellement possible ? Les bilans de S10 (l. 10028) et d'A5 (l. 10078) se contredisent en apparence.
- **`architect`, consultation « jalons et étiquettes »** — GR-2 : numéro de version et étiquette après une revue qui change le code (ADR 0021 ; Q-75-5 (a)).
- **`architect`, consultation « architecture »** — D-244 : l'ADR 0022 a été rédigé par la fiche de routine ; ma confirmation suppose que sa relecture sous Fable (D-93, D-94) ne relève aucun défaut de forme.

## 5. Retour

- **Statut** : `complet`. Les 44 décisions portent un verdict, et chaque constat cite sa pièce ou sa commande. Les lectures faites en partie sont listées au § 1.1.
- **Résultat** : 26 décisions confirmées, 18 renvoyées à huit constats. Deux décisions à reconfirmer d'importance haute (GR-1, GR-2) ; trois défauts majeurs d'importance normale (GR-3, GR-4, GR-5) ; trois décisions à reconfirmer d'importance normale (GR-6, GR-7, GR-8) ; quatorze défauts mineurs. Aucun constat ne touche σ_USP, un verdict ou une p-value.
- **Réponses aux quatre points demandés par la session** :
  1. *Cohérence de la procédure copiée avec les règles du dépôt* : sept écarts prouvés, dont une commande qui ne rend rien et un renvoi vers un fichier absent (GR-3). Les ADR 0013 et 0015 sont correctement annotés ; les ADR 0007, 0018 et 0021 n'ont pas été confrontés.
  2. *Seuils de dix* : la valeur peut rester ; c'est la seconde revue complète qu'elle déclenche qui n'est pas à l'échelle d'une revue de 286 décisions (GR-1).
  3. *Consignes vivant dans la seule feuille de route* : trois à écrire dans les règles ; la quatrième y est déjà, et son défaut est d'application (GR-7).
  4. *Inapplicable en pratique* : une fiche modifiée n'a pas été servie dans une session démarrée avant elle, et le contrôle prescrit ne le voit pas (GR-4) ; le garde-fou de CI ne bloque pas (GR-5) ; le plafond de 80 tours et la lecture « en entier » obligent à découper la relecture en nombreuses consultations (onze ici), ce qui pèse sur GR-1.
- **Preuves** : § 1.2 pour les commandes ; `fichier:ligne` dans chaque constat.
- **Informations manquantes** : l'effort réellement appliqué à cette consultation (non observable) ; si les dix autres relecteurs ont reçu les anciennes fiches (GR-4, hypothèse) ; un journal de CI montrant l'étape de GR-5 en échec ; le coût de l'audit de version, jamais mesuré.
- **Décisions non résolues**, toutes au mainteneur : la suite d'un dépassement de seuil (GR-1), à trancher avant le décompte de la première séance ; ce que désigne la version close (GR-2), avant l'étape 9 ; le choix entre procédure identique au modèle et procédure corrigée pour ce dépôt (GR-3).
- **Critères déclenchés** (`docs/agents/routage.md`, § 4) : ADR acceptés à annoter si les corrections sont retenues — 0023 (mise en œuvre f, point 21, rapport aux ADR de ce dépôt), 0007 (exception de la branche de revue), 0021 si la solution 2 ou 3 de GR-2 est retenue. Aucun invariant de `CLAUDE.md`, « Architecture », aucun contrat partagé, aucun changement de résultat. Recoupements possibles, à réunir par la session en un seul constat chacun : GR-2 avec la consultation « jalons et étiquettes », GR-8 avec `regulatory`, D-86 avec `actuary`.
- **Si une correction est retenue, qui la fait** :

  | Constat | Réalisation | Vérification | Étape |
  |---|---|---|---|
  | GR-1 | session (commit `claude:` sur la procédure) ; `architect-approfondi` (annotation de l'ADR 0023, ADR d'organisation : jugement) | relecture du diff de processus par `architect-approfondi` | 6, puis 9 |
  | GR-2 | décision du mainteneur ; `architect` (annotation, § 8, glossaire) ; session (PR d'étiquette, ADR 0021) si le code change | `/code-review` en revue finale | 9 |
  | GR-3 | `architect-approfondi` (annotations des ADR 0023 et 0007) ; session (commit `claude:` sur la procédure, versement du fichier) | relecture du diff de processus | 6, puis 9 |
  | GR-4 | session (sonde ; commit `claude:` sur `routage.md`, § 2) | modèle et corps servis, constatés | avant l'étape 7 |
  | GR-5 | mainteneur (ruleset), ou `coder` en circuit 3 (commit `repo:`) | `audit` léger ; cas négatif exécuté | 6 |
  | GR-6 | session (réglages de l'étape 7 dans la procédure) | — | avant l'étape 7 |
  | GR-7 | session (commits `claude:` et `repo:`, fiche jumelle régénérée) | job « Fiches d'agents » | 6 |
  | GR-8 | session (une phrase de `CLAUDE.md`) | `regulatory` | 6 |

- **Prochaine action recommandée** : avant la première séance, présenter GR-1 seul, puis GR-2 seul ; faire la sonde de GR-4 avant tout nouveau lot de consultations.
