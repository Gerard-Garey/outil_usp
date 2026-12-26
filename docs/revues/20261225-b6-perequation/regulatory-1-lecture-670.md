*Rédigé par l'agent regulatory (IA). Lecture en amont de #670 (P26, branche B6), circuit 2, 25/12/2026, tête `1740d01`. Lecture seule : je n'ai écrit aucun fichier du dépôt, aucune issue, aucun commentaire. `git status` montre un fichier non suivi, `tests/tableau_refus_xiv1.R` (en-tête : #669). Il n'est pas de moi.*

# Lecture réglementaire de #670 : art. 149 et activité entièrement soumise à un système de péréquation

## 0. Résultat

1. **CV-10 est compatible avec le texte, mais le texte ne l'énonce pas.** Il établit quel écart-type sert dans la formule standard (2,7 % / 5 %) et que ce sont ces écarts-types que remplacent les paramètres propres. Le rattachement de ces paramètres aux méthodes de l'annexe XVII reste une **déduction** : ni l'art. 218, ni l'art. 220, ni l'annexe XVII ne citent l'art. 149.
2. **Je corrige deux de mes formulations du 23/12.**
   - RP-1, repris dans CV-10, dit que la chaîne « se lit sans pont » pour l'activité entièrement soumise. C'est vrai du **périmètre** (segment = activité soumise), pas du **rattachement** à la méthode. L'ADR ne doit pas reprendre « sans pont » tel quel.
   - RP-2 donnait pour « vérifié » qu'un réassureur en quote-part « entre dans le texte ». Seule la mention de la réassurance proportionnelle est vérifiée (point D-4 du § 7).
3. **La seconde phrase du § 5 ne change aucun nombre.** Elle interdit en revanche d'écrire que ces paramètres propres n'ont pas de méthode ou ne sont pas prévus.
4. **Crédibilité : `CRED_COURT`. Facteur NP : 100 %**, sous les deux textes et pour les trois méthodes.
5. **Écarts attendus, retrouvés à la tête actuelle (mesuré)** : −0,00437 en primes ; −0,00133 en réserve n° 1 **et** n° 2, à T = 8.
6. **Cinq points d'interprétation restent ouverts** (§ 7). Le premier porte sur la définition même de « entièrement soumise ».

## 1. Texte de l'art. 149 et renvois

### 1.1 Versions lues (vérifié)

- **JOUE L 12 du 17.1.2015** : § 2 et § 3, premier alinéa, p. 95 ; § 3, second alinéa, § 4 et § 5, p. 96. Pages rendues en image et lues.
- **Consolidations du 14.11.2024 et du 30.1.2027 (▼B)** :
  - la prose de l'art. 149 est identique entre les deux ;
  - les deux images de σ′ sont les mêmes fichiers, lues en rendu graphique et conformes au JOUE.
- Le règlement délégué (UE) 2026/269 ne modifie pas l'art. 149. Son point 39) porte sur l'art. 148 (p. 29-30/187), son point 40) sur l'art. 157.

### 1.2 Texte exact

**§ 3, premier alinéa (p. 95).** « Lorsque l'acte d'exécution adopté en vertu de l'article 109 bis, paragraphe 4, de la directive 2009/138/CE définit un écart type pour risque de primes en santé non-SLT pour les activités soumises à un système de péréquation qui répond aux exigences énoncées au paragraphe 2 du présent article, les entreprises d'assurance utilisent cet écart type en lieu et place de l'écart type du risque de primes en santé non-SLT du segment figurant à l'annexe XIV du présent règlement aux fins du calcul de l'écart type du risque de primes et de réserve en santé non-SLT visé à l'article 148, paragraphe 1 du présent règlement. »

**§ 3, second alinéa (p. 96).** « Dans les cas où une partie seulement des activités d'une entreprise d'assurance dans un segment s est soumise au système de péréquation, l'entreprise utilise un écart type pour risque de primes en santé non-SLT du segment concerné […] égal à : »

σ′(prem,s) = [σ(prem,s) · V(prem,s,nHRES) + σ(prem,s,HRES) · V(prem,s,HRES)] / [V(prem,s,nHRES) + V(prem,s,HRES)]

Les volumes se calculent comme à l'art. 147, restreints aux « engagements d'assurance et de réassurance » soumis (HRES) ou non soumis (nHRES).

**§ 4 (p. 96).** Même texte pour la réserve ; σ′(res,s) a la même forme, avec V(res,s,·). Le second alinéa écrit « écart type pour risque de **primes** » : anomalie déjà consignée au `.tex`.

**§ 5 (p. 96), en entier.** « Les entreprises d'assurance et de réassurance peuvent remplacer les écarts types pour risque de primes et de réserve en santé non-SLT des activités soumises à un système de péréquation par des paramètres spécifiques à l'entreprise conformément à l'article 104, paragraphe 7, de la directive 2009/138/CE. **Les autorités de contrôle peuvent exiger des entreprises d'assurance et de réassurance qu'elles remplacent cet écart type par des paramètres spécifiques à l'entreprise conformément à l'article 110 de la directive 2009/138/CE.** »

### 1.3 Ce que change la seconde phrase du § 5

| Elle établit (vérifié) | Elle ne change pas (vérifié) |
|---|---|
| Le remplacement peut être **imposé**, et pas seulement permis | L'écart-type remplacé, le terme du mélange, la crédibilité, les données |
| L'art. 110 l'encadre : décision motivée, profil de risque qui s'écarte significativement des hypothèses, paramètres calculés « conformément à l'article 104, paragraphe 7 » et de façon à respecter l'art. 101, § 3 | Elle ne nomme pas de méthode et n'oblige pas l'outil à calculer |

- **Singulier français.** « cet écart type » pourrait laisser croire à un seul risque. La version anglaise dit « *those standard deviations* » : les deux risques sont visés (vérifié, xhtml du JO, Cellar).
- **Argument d'effet utile (hypothèse, non texte).** Un remplacement que l'autorité peut exiger suppose une méthode pour le calculer. Cela appuie CV-10 sans l'établir.

### 1.4 Renvois

| Texte | Contenu utile | Statut |
|---|---|---|
| Directive 2009/138/CE, art. 104(7) | Remplacement « sous réserve de l'accord des autorités de contrôle » ; paramètres calibrés « sur la base des données internes […] ou de données directement pertinentes », « sur la base de méthodes standardisées » | vérifié ; consolidés Cellar du 17.1.2025 et du 30.1.2027, identiques |
| Art. 109 bis, § 4 et 5 | § 4 : écarts-types « relatifs aux mesures législatives nationales » fixés par norme technique d'exécution. § 5 : critères, dont assurance obligatoire et garantie de l'État | vérifié, mêmes versions |
| Art. 110 | voir § 1.3 | vérifié, mêmes versions |
| Art. 218(1)(c) (JOUE p. 142) | Pour chaque segment de l'annexe XIV : i) écart-type du 148(2)(a) ; ii) écart-type brut du 148(3) ; iv) écart-type de réserve. **Ne cite pas l'art. 149.** Identique dans les deux consolidations | vérifié |
| Art. 220(1)(a)-(b) | « pour chaque paramètre, les méthodes standardisées figurant à l'annexe XVII » : primes pour c) i) et c) ii) ; réserve n° 1 ou n° 2 pour c) iv). **Ne cite pas l'art. 149** | vérifié |
| Annexe XVII, A(2) (p. 272) | « segment s » = l'un des segments des annexes II ou XIV ; aucun sous-périmètre « activités soumises » | vérifié |
| Annexe XVII, B(4) (p. 273), C(4) (p. 275), D(4) (p. 277) | Formules lues à l'image (JOUE et consolidé) | vérifié |
| Annexe XVII, G(2) (p. 282) | Barème court « pour les segments visés à l'annexe XIV » | vérifié |

**Non consultés.**
- Consultation de l'AEAPP sur la norme (CP-14-060) : HTTP 403.
- Sources néerlandaises : refusées lors des lectures antérieures, non réessayées.
- Orientations de l'AEAPP sur les paramètres propres : non lues sur ce point. J'ignore si elles traitent l'art. 149(5).
- La page de l'art. 149 au « rulebook » de l'AEAPP ne m'a montré aucune question-réponse associée ; je n'ai pas cherché ailleurs.

## 2. Texte et ponts d'interprétation, énoncé par énoncé

### 2.1 Énoncés communs aux trois méthodes

| N° | Énoncé | Nature |
|---|---|---|
| E1 | Dans la formule standard, l'écart-type de l'acte s'emploie « en lieu et place » de celui de l'annexe XIV | **Texte** : 149(3)-(4), premier alinéa ; acte, art. 1er |
| E2 | L'écart-type que remplace le paramètre propre est celui « des activités soumises » | **Texte** : 149(5) |
| E3 | Ce remplacement suit l'art. 104(7), donc des « méthodes standardisées » | **Texte** |
| E4 | Ces méthodes sont celles de l'annexe XVII, le paramètre étant le c) i), c) ii) ou c) iv) de l'art. 218 | **Pont n° 1** (rattachement). Appui : 149(3)-(4) agit à l'endroit même que visent 148(2)-(3) et 218. Contre : aucun des trois textes ne cite l'art. 149 |
| E5 | Le terme standard du mélange vaut 2,7 % ou 5 % | **Conséquence de E1, E2 et E4**. Une fois E4 admis, l'annexe XIV ne peut plus être ce terme : B(4)(e) dit « le paramètre standard à remplacer » |
| E6 | Activité entièrement soumise : segment et activité soumise coïncident | **Sans pont** : 149(3)-(4), premier alinéa, avec A(2). σ′ = σ(HRES) quand V(nHRES) = 0 (algèbre) |
| E7 | Les données incluent les effets du système de péréquation | **Pont n° 2** (point D-3 du § 7) |
| E8 | Les bornes du § 2 (plafond annexe XIV, plancher d'un tiers) s'appliqueraient à σ_USP | **Non** : elles visent l'écart-type de l'acte. N'introduire aucune borne sur σ_USP |

### 2.2 Par méthode

| | Primes (B) | Réserve n° 1 (C) | Réserve n° 2 (D) |
|---|---|---|---|
| Écart-type du mélange | 2,7 % ; B(4)(e) « le paramètre standard à remplacer » | 5 % ; C(4)(e) écrit « σ(prem,s) » : anomalie connue, à lire σ(res,s) | 5 % ; D(4)(d) « le paramètre standard pour le risque de réserve […] du segment s » |
| Force de l'appui | la plus directe | par la formule (σ(res,s) à l'image), malgré l'anomalie | un peu moins directe : D ne dit pas « à remplacer ». L'appui est que 149(4) remplace l'écart-type **du segment** |
| Point de l'art. 218 | c) ii) sur données brutes, c) i) sur données nettes | c) iv) | c) iv) |
| Crédibilité | `CRED_COURT`, durée = années d'accident, G(3)(a) | `CRED_COURT`, durée = exercices, G(3)(b) | `CRED_COURT`, durée = années d'accident, G(3)(c) |
| Facteur NP | brut : sans objet ; net : 100 % × 2,7 % | aucun avant le 30.1.2027 ; ensuite 100 % (148(4)), CDD qualifiante déclarée absente | idem |
| Données | B(1) : pertes et primes acquises « dans le segment s » | C(1) : provisions et règlements « dans le segment s » | D(1) : paiements cumulés « dans le segment s » |

- **Crédibilité (texte, une fois E4 admis).** Le segment reste XIV-1, donc G(2) s'applique. L'acte ne fixe aucun facteur de crédibilité. `usp_bareme_segment(1, "XIV")` rend déjà `"court"` (vérifié).
- **Facteur NP (texte).** L'art. 148(3) donne 100 % par défaut à tous les segments XIV, phrase maintenue en 2027. L'acte ne dit pas si 2,7 % est « brut » ou « net » : effet nul.
- **`reassurance_np`** reste sans effet en XIV.
- **Données, activité entièrement soumise.** « dans le segment s » (annexe XVII) et « des activités soumises » (149(5)) désignent le même périmètre. En partie soumise, ils divergent : le refus évite cette question.

### 2.3 Formulations

**À employer**
- « L'article 149, paragraphe 5, permet de remplacer ces écarts types par des paramètres propres, et l'autorité de contrôle peut l'exiger. »
- « Les articles 218 et 220 et l'annexe XVII ne citent pas l'article 149. *Lecture retenue par l'outil* : pour une activité entièrement soumise, la méthode de l'annexe XVII s'applique au segment 1 de l'annexe XIV, avec l'écart type de l'acte d'exécution comme paramètre standard à remplacer. »
- « Activité soumise en partie : *choix de périmètre de l'outil*, le calcul n'est pas fait. »
- « assurance frais médicaux et réassurance proportionnelle y afférente soumises au système de péréquation des Pays-Bas » (mots de l'acte).

**À proscrire**
- « auquel ni l'art. 220 ni l'annexe XVII n'attribuent de méthode ». Présent dans `R/engine.R`, l. 227-228 et 1105-1107, dans `CONTEXT.md`, l. 242, et dans le `.tex`, « Activités soumises… ».
- « le règlement prescrit de mêler 2,7 % », « l'annexe XVII prévoit ce cas », « sans interprétation ».
- « l'art. 149(5) impose à l'entreprise des paramètres propres » : il permet, et l'autorité peut exiger.
- « écart-type de l'article 149 » comme source de la valeur. L'art. 149 organise la substitution ; les valeurs viennent de l'**article 1er du règlement d'exécution (UE) 2015/2013**.
- « ces écarts-types peuvent être remplacés » juste après σ′ : le § 5 vise ceux des activités soumises, non la moyenne du segment.
- « frais médicaux » seul, sans la réassurance proportionnelle.
- « hors du domaine » comme motif **de texte** du refus de l'activité soumise en partie.

**Libellé proposé.** « activité de l'entreprise dans le segment 1 de l'annexe XIV (assurance frais médicaux et réassurance proportionnelle y afférente) au regard du système de péréquation des risques en matière de santé désigné par le règlement d'exécution (UE) 2015/2013 (Pays-Bas, Zorgverzekeringswet) : entièrement soumise ; soumise en partie seulement ; non soumise »

**Message proposé, soumise en partie** (chaîne du moteur, sans accents). « Activite soumise en partie seulement a un systeme de perequation : pour %s, le parametre standard est alors la moyenne, ponderee par les mesures de volume, de l'ecart type de l'annexe XIV et de celui de l'acte d'execution (art. 149, paragraphes 3 et 4, second alinea, du reglement delegue (UE) 2015/35). L'annexe XVII raisonne par segment et ne precise pas les donnees a retenir dans ce cas : choix de perimetre de l'outil, la methode n'est pas calculee, sigma standard saisi compris. L'art. 149, paragraphe 5, permet des parametres propres pour les activites soumises, et l'autorite de controle peut les exiger. »

**Message pour `TRUE`** (sens 4.0.0 : « en tout ou en partie »). Même contenu, précédé de la demande de préciser « entièrement » ou « en partie ». Il doit citer σ′ (m-43).

## 3. Valeurs 2,7 % et 5 %

Acte lu en entier en français et en anglais (xhtml du JO, Cellar ; SHA-256 du français `f77b7b5d…3488`, identique au relevé antérieur). **Vérifié.**

- **Référence** : règlement d'exécution (UE) 2015/2013 du 11.11.2015, JO L 295 du 12.11.2015, p. 9, **article premier, a) et b)**.
- **Texte** : « Pour l'assurance frais médicaux et la réassurance proportionnelle y afférente soumises au système de péréquation des risques en matière de santé aux Pays-Bas, **les entreprises d'assurance et de réassurance** utilisent les écarts types suivants pour le calcul du module "risque de souscription en santé" : a) 2,7 % pour le risque de primes en santé non-SLT ; b) 5 % pour le risque de réserve en santé non-SLT. »
- **Segment** : ce libellé est celui du segment 1 de l'annexe XIV (lignes 1 et 13), et de lui seul. L'acte ne cite pas l'annexe : correspondance de libellés, non ambiguë.
- **Réassureurs** : l'art. 149(3)-(4) ne nomme que les « entreprises d'assurance ». Pour un réassureur, c'est l'article 1er de l'acte qui fonde la substitution : citer les deux textes.
- **Dates** : entrée en vigueur le 2.12.2015 (article 2), donc avant la borne du 1.1.2020. Le 25/12/2026, l'Office des publications donne : en vigueur, fin de validité 9999-12-31, aucune relation de modification ou d'abrogation rendue par ma requête.
- **Conformité au § 2** : l'acte n'affirme pas répondre à ces exigences. Les valeurs respectent les bornes sous M6 : 1,67 % ≤ 2,7 % ≤ 5 % et 1,9 % ≤ 5 % ≤ 5,7 % (calcul). L'acte étant directement applicable, ce silence n'empêche pas l'emploi des valeurs.
- **Réserve** : l'annexe XIV donnait 5 % en 2015 (JOUE p. 269) et 5,7 % depuis M6. L'écart en réserve ne vient que de M6.

**Effet de 2026/269**
- **Aucun** sur les valeurs, sur l'art. 149 ni sur l'annexe XVII : la prose des deux consolidations ne diffère que d'un caractère parasite, et les images appelées sont les mêmes (vérifié).
- **Primes** : 100 % dans tous les cas pour XIV.
- **Réserve** : 148(2)(b) renvoie désormais aux § 4 et 5. L'écart-type de l'acte prend la place de l'écart-type brut « indiqué à l'annexe XIV », multiplié par 100 % sans CDD qualifiante.
- **CDD qualifiante** : Adjust(NP,s) est écrit avec σ(res,s,annex) « tel que visé à l'annexe XIV ». Deux lectures pour une activité soumise : 5,7 % (lettre) ou 5 % (substitution). Aucun effet tant que `cdd_qualifiante = TRUE` est refusé. **La déclaration `cdd_qualifiante` reste donc exigée en réserve, activité soumise comprise**, à partir du 30.1.2027.

## 4. Déclaration à trois états

**Objet déclaré (règle m-42).** L'activité **de l'entreprise dans le segment 1 de l'annexe XIV**, et non « l'activité dont les données sont fournies ». Appuis : 149(3) (« une partie seulement des activités d'une entreprise d'assurance **dans un segment s** »), A(2), B(1), C(1), D(1). `CONTEXT.md`, l. 242, porte encore la mauvaise formule.

| État | Définition | Paramètre standard | Outil |
|---|---|---|---|
| **Entièrement soumise** | **Tous** les engagements d'assurance et de réassurance de l'entreprise dans le segment 1 sont soumis au système désigné par l'acte | 2,7 % / 5 % | calcule |
| **Soumise en partie** | L'entreprise a dans le segment **à la fois** des engagements soumis et des engagements non soumis, quelles que soient les données fournies | σ′ | refuse |
| **Non soumise** | **Aucun** engagement du segment n'est soumis à ce système | annexe XIV : 5 % / 5,7 % | calcule, inchangé (`FALSE`) |

**Cas à trancher par la définition**
- Entreprise mixte qui ne fournit que ses données non soumises, ou que ses données soumises : **en partie**, donc refus.
- Base néerlandaise soumise et complémentaire non soumise dans le segment 1 : **en partie**. Que ce soit le cas néerlandais courant est une hypothèse d'`actuary`, non vérifiée.
- Système d'un autre État, ou mécanisme français : **non soumise** au sens de l'acte, seul le système des Pays-Bas étant désigné.
- « Entièrement » n'admet aucun seuil : le texte n'en prévoit pas.

**Par segment**

| Segment | Effet de la déclaration |
|---|---|
| XIV-1 | exigée, trois états |
| XIV-2, XIV-3 | couverts par 149(2), mais l'acte n'y fixe aucune valeur : 149(3)-(4) ne se déclenche pas, annexe XIV ; consignée sans effet |
| XIV-4 | hors de 149(2) et de l'acte ; sans effet |
| Annexe II, 1 à 12 | l'art. 149 ne vise que la santé non-SLT ; sans effet |
| Aucun segment désigné | sans objet (limite P-6 de l'ADR 0022, inchangée) |

## 5. Mesures à `1740d01`

Script de travail hors dépôt. XIV-1, B = 99, jeux `donnees_ln.csv` et `triangle_mw.csv`. La valeur de l'acte est obtenue par σ saisi avec `activite_perequation = FALSE`.

| Méthode (T = 8, c = 0,81) | annexe XIV | valeur de l'acte | écart |
|---|---|---|---|
| primes, brutes et nettes | 0,1062228021 | 0,1018528021 | −0,00437 = −0,19 × 0,023 |
| réserve n° 1 | 0,1075528021 | 0,1062228021 | −0,00133 = −0,19 × 0,007 |
| réserve n° 2 | 0,0285078536 | 0,0271778536 | −0,00133 |

- Mêmes chiffres au 31.12.2026 et au 30.1.2027.
- Autres profondeurs (primes / réserve n° 1) : T = 5, −0,01518 / −0,00462 ; T = 6, −0,01127 / −0,00343 ; T = 7, −0,00759 / −0,00231. Dès T = 10, c = 1 : écart nul (texte, non mesuré).

**Portée du tableau avant / après.** En 4.0.0, une activité soumise est **refusée**. Le changement de résultat est donc « refus → σ_USP ». Les −0,00437 et −0,00133 comparent au calcul fait avec l'annexe XIV, non à la version 4.0.0. Le tableau du visa doit montrer les deux.

## 6. Critères de conformité pour le contrôle aval

1. **Terme du mélange** : XIV-1 entièrement soumise → σ standard réglementaire `identical()` à 0,027 (primes, brutes et nettes) et à 0,05 (réserves n° 1 et n° 2), aux deux dates.
2. **Valeurs lues sur une table sourcée** (article 1er, a) et b)), par segment et par risque, non écrites en dur dans la règle.
3. **Formule** : σ_USP = c · σ̂ · √((T+1)/(T−1)) + (1 − c) · σ_acte (B(4), C(4)), et c · √MSEP / Σ(Ĉ(i,J) − C(i,I−i)) + (1 − c) · σ_acte (D(4)). Contrôle à la main des trois lignes du § 5.
4. **Crédibilité** : barème court, c = 0,81 à T = 8 ; aucun nouveau barème.
5. **NP** : facteur 1 ; `reassurance_np` sans effet ; aucun produit par le facteur NP d'un autre segment.
6. **CDD** : réserve au 30.1.2027 → `cdd_qualifiante` exigée et `TRUE` refusée, activité soumise comprise.
7. **Aucune borne** du 149(2) appliquée à σ_USP.
8. **Énumération** : 3 méthodes × 16 segments × 2 textes × états (absente, `FALSE`, `TRUE`, entièrement, en partie) ; seul XIV-1 change ; ensemble énuméré non vide.
9. **Inchangé** : `FALSE` → `identical()` à 4.0.0 (valeur, trace, champs) ; `TRUE` et absence → refus ; objet 4.0.0 accepté par les fonctions de trace et `rapport_html()`.
10. **En partie** : refus, aucun σ_USP, σ saisi compris ; motif citant σ′ (149(3) et (4), second alinéa) et « choix de périmètre ».
11. **Valeur mal formée** : refusée sans conversion, en tout segment.
12. **Trace** : `engine_parametre_standard()` montre séparément l'écart-type de l'annexe XIV (5 % / 5,7 %) et celui de l'acte (2,7 % / 5 %), avec 149(3) ou (4), 149(5) et l'acte. La ligne « sigma de l'annexe XIV » n'affiche jamais 2,7 %.
13. **Dérogations** : pour une activité entièrement soumise, σ saisi à 2,7 % (5 % en réserve) → valeur réglementaire égale, `conforme = TRUE`, toujours signalé comme saisi ; σ saisi à 5 % en primes → `conforme = FALSE`. Pour `FALSE`, l'inverse, comme aujourd'hui.
14. **Textes** : aucune formulation proscrite du § 2.3 dans `R/`, `app.R`, le `.tex`, `CONTEXT.md` et le README ; « Lecture retenue par l'outil » visible au `.tex` et dans l'ADR ; seconde phrase du 149(5) citée avec l'art. 110.
15. **m-40** : assertion sur les trois écarts ; renvoi du `.tex` au test ou à `docs/revues/20261129-a5-pl-634/mesures/hres.R`.
16. **m-41, m-42, m-43** : libellé avec la réassurance ; objet = activité de l'entreprise dans le segment, partout ; σ′ dans le message pour `TRUE`.
17. **Emploi de σ_USP** : le `.tex` dit que le paramètre remplace l'écart-type de l'acte pour le segment, sous réserve de l'accord de l'autorité (104(7)).

## 7. Points à deux lectures (décrits, non tranchés)

**D-1. « Entièrement soumise » : pour le segment, ou pour le risque calculé ?** *Le plus important.*
- *Lecture 1* : un seul état pour l'activité du segment (« une partie seulement des activités […] dans un segment s »).
- *Lecture 2* : un état par risque, d'après le volume du risque calculé. Une entreprise peut être entièrement soumise en primes et garder des provisions d'anciens contrats non soumis.
- *Le nombre ne dépend pas de la lecture* : si V(prem,s,nHRES) = 0, σ′(prem,s) vaut exactement 2,7 %. Seul change le refus de l'outil, plus large sous la lecture 1.
- La lecture 1 est la plus simple à déclarer ; la lecture 2 suit la formule de plus près.

**D-2. À quelle date ?**
- *Lecture 1* : à la date de référence du calcul. Les volumes de l'art. 147 sont ceux du SCR ; les données doivent représenter les douze mois à venir (B(2)(a), C(2)(a), D(2)(a)).
- *Lecture 2* : sur toutes les années fournies, sinon les données mêlent deux régimes.
- Le texte n'exige expressément que la lecture 1. L'homogénéité de l'historique relève de la représentativité : avis d'`actuary`, à écrire comme exigence de données.

**D-3. Les données incluent-elles les flux de péréquation ?**
- *Pour* : 149(2)(b) et (c) mesurent l'écart-type de l'acte « y compris tout changement induit par ledit système » ; la cohérence des deux termes du mélange le demande.
- *Contre* : cette phrase vise l'écart-type de l'acte, non le paramètre propre ; B(1), C(1) et D(1) n'en disent rien.
- À présenter comme exigence de cohérence retenue par l'outil, à la charge de l'entreprise, jamais comme prescription de l'annexe XVII. Avis d'`actuary` utile.

**D-4. Réassurance proportionnelle acceptée : quand est-elle « soumise » ?**
- *Lecture 1* : dès qu'elle couvre une assurance soumise.
- *Lecture 2* : seulement si les engagements du réassureur relèvent eux-mêmes du système.
- L'acte dit « soumises », sans préciser. Reprendre ses mots dans le libellé, sans choisir, et le dire au `.tex`.

**D-5. Rattachement aux méthodes de l'annexe XVII (pont n° 1).** Tranché par CV-10. Je ne le rouvre pas ; l'ADR doit nommer la lecture adverse (silence des art. 218 et 220 et de l'annexe XVII) comme écartée par décision, non comme démentie par le texte.

## 8. Matrice de conformité de l'état actuel

| Texte | Moteur et documents à `1740d01` | Verdict |
|---|---|---|
| 149(3)-(4), premier alinéa | refus en XIV-1 soumise | **interprétation** (choix de périmètre), renversé par CV-10 : à coder |
| 149(3)-(4), second alinéa (σ′) | refus ; formule décrite au `.tex` | conforme |
| 149(5), première phrase | citée ; motif « n'attribuent de méthode » | **interprétation** présentée comme texte : à corriger |
| 149(5), seconde phrase | absente du code, du `.tex` et de `CONTEXT.md` | **omission** |
| Acte 2015/2013, article 1er | valeurs exactes en commentaire et dans le message ; objet tronqué dans le libellé | valeurs conformes ; libellé : **écart** de rédaction (m-41) |
| Annexe XVII, B(4), C(4), D(4), G(2), pour XIV-1 non soumise | annexe XIV, barème court | conforme |
| 148(3)-(5) dans la version 2027, XIV-1 non soumise | facteur 100 %, CDD qualifiante refusée | conforme |

## 9. Constats hors décision (critères de l'ADR 0018)

| N° | Constat | Critère | Preuve |
|---|---|---|---|
| L-1 | « se lit sans pont » dans CV-10 et RP-1 dit plus que le texte | E4 si repris dans l'ADR | § 2.1, E4 |
| L-2 | RP-2 présente comme vérifiée l'inclusion d'un réassureur en quote-part | aucun (pièce versée) ; E4 si repris | § 7, D-4 |
| L-3 | `CONTEXT.md`, l. 242 : « dont les données sont fournies » et motif contesté | E4, déjà couvert par m-42 et CV-10 | lecture |
| L-4 | Numéros de ligne de #670 périmés : `LIBELLE_ACTIVITE_PEREQUATION` en l. 800, message `TRUE` vers l. 1099-1109, libellé au `.tex` vers l. 2789 | aucun | `grep` |

Aucune issue nouvelle proposée : tout relève de #670.

## 10. Retour

- **Statut** : `complet` sur le périmètre demandé.
- **Pour l'arrêt 2, au mainteneur** : D-1 d'abord (il fixe le libellé), puis D-2. **Pour `actuary`** : D-2, D-3 et l'argument du « chemin non prudent », non instruit.
- **Informations manquantes** : orientations de l'AEAPP sur ce point, sources néerlandaises, existence d'une entreprise concernée (CV-9, non rouvert).
- **Critères déclenchés** : deux lectures d'une source (D-1 à D-4) ; changement de résultat (refus → σ_USP).

**Sources**
- Dépôt : `/home/user/outil_usp/Règlement délégué.pdf` ; `/home/user/outil_usp/Règlement délégué 2026-269.pdf` ; les deux `/home/user/outil_usp/TEXTE consolidé_ 32015R0035 — FR — *.xhtml` ; `/home/user/outil_usp/R/engine.R` ; `/home/user/outil_usp/docs/latex/doc_tests_usp.tex`
- [Règlement d'exécution (UE) 2015/2013](https://publications.europa.eu/resource/celex/32015R2013)
- [Directive 2009/138/CE, consolidée au 17.1.2025](https://publications.europa.eu/resource/celex/02009L0138-20250117) et [au 30.1.2027](https://publications.europa.eu/resource/celex/02009L0138-20270130)
- [Règlement délégué (UE) 2015/35, version anglaise](https://publications.europa.eu/resource/celex/32015R0035)
- [Art. 149 au rulebook de l'AEAPP](https://www.eiopa.europa.eu/rulebook/solvency-ii-single-rulebook/article-5769_en)
