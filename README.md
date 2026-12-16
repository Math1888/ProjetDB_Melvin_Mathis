XTI107 – Bases de données 1 : Concepts de base
Projet – Partie 1 : Modèle Conceptuel de Données (MCD)

Groupe : Melvin Davitian, Mathis Fortin Correia
Sujet choisi : Sujet n°1 : Plateforme de CTF (Capture The Flag)

1. Choix du sujet

Nous avons choisi le sujet n°1 (plateforme de CTF). Une association étudiante de cybersécurité souhaite une plateforme permettant d'organiser des compétitions de CTF : les joueurs se regroupent en équipes, s'inscrivent à des événements, résolvent des épreuves classées par domaine et par difficulté en soumettant des flags, et peuvent débloquer des indices payants en points. Un classement par score est établi pour chaque événement.

2. Modèle Conceptuel de Données (MCD)

Le MCD a été modélisé avec Looping, un outil de modélisation MERISE dédié (plutôt qu'un schéma dessiné à la main) : entités, associations, attributs, identifiants et cardinalités sont saisis directement dans l'outil, qui gère le formalisme E/A. Le fichier source (MCD_CTF_Looping.loo) est versionné dans ce dépôt, ainsi qu'un export image (MCD_CTF_Looping.png, capture ci-dessous).

Une première version du modèle avait été construite avec Graphviz (notation DOT) pour itérer rapidement sur la structure ; elle reste disponible dans ce dépôt (MCD_CTF.dot et ses exports MCD_CTF.svg / .pdf) à titre de référence, mais c'est la version Looping ci-dessous qui constitue le rendu officiel.

MCD de la plateforme CTF (Looping)

Légende : les rectangles jaunes sont des entités  y compris INSCRIPTION, DISQUALIFICATION, SOUMISSION et DEBLOQUE, qui sont des associations réifiées en entités (voir justification 3.3) ; les ellipses cyan sont les associations porteuses de cardinalités.

Remarque sur la spécialisation PARTICIPANT : la contrainte « un participant est soit un joueur, soit un organisateur » est modélisée par les deux associations EST_JOUEUR et EST_ORGANISATEUR, chacune de cardinalité (0,1) côté PARTICIPANT. La version Graphviz représentait en plus explicitement cette spécialisation comme totale et exclusive (symbole CIF « T,X »), une notation que Looping n'exprime pas nativement de la même façon ; le caractère exclusif et obligatoire du rôle reste néanmoins une règle de gestion à vérifier applicativement (cf. section 4).

3. Dictionnaire des données et justifications de modélisation
3.1 Spécialisation de PARTICIPANT (contrainte T,X)

L'énoncé précise qu'« un participant est soit un joueur, soit un organisateur (un participant n'a qu'un seul rôle) ». Plutôt que d'ajouter un attribut role de type énuméré sur l'entité PARTICIPANT, nous avons modélisé une spécialisation totale et exclusive (T,X) entre PARTICIPANT et ses deux sous-types JOUEUR et ORGANISATEUR.

Utiliser une spécialisation plutôt qu'un simple attribut de rôle permet de rattacher directement à chaque sous-type les associations qui ne concernent que lui (un JOUEUR crée des équipes et soumet des flags, un ORGANISATEUR crée des événements et des épreuves) sans avoir à vérifier role = 'joueur' dans chaque contrainte applicative, et sans risquer qu'une association incohérente (ex. un organisateur capitaine d'équipe) soit représentable dans le schéma.

Note d'outillage : Looping ne propose pas de symbole graphique dédié pour une contrainte CIF totale/exclusive entre deux associations distinctes ; le modèle conserve donc ce choix de conception (spécialisation via deux associations EST_JOUEUR / EST_ORGANISATEUR), la totalité et l'exclusivité étant documentées ici et vérifiées applicativement (cf. section 4) plutôt que visibles sous forme de cercle « T,X » sur le diagramme.

3.2 Le capitaine d'équipe n'est pas un attribut redondant

Une équipe est « créée par un seul joueur, qui en devient le capitaine ». Nous avons choisi de ne pas dupliquer cette information par un attribut id_capitaine sur EQUIPE en plus de l'association d'appartenance : le capitaine est simplement le joueur lié à l'équipe par l'association CREE_EQUIPE (cardinalité 1,1 côté équipe : une équipe a exactement un créateur). Cela évite une redondance entre deux sources d'information (l'attribut et la relation d'appartenance) qui pourraient diverger.

L'appartenance « courante » à une équipe est modélisée par une association distincte, MEMBRE, portant l'attribut date_arrivee, avec la cardinalité (0,1) côté JOUEUR : « un joueur ne peut appartenir qu'à une seule équipe à la fois (ou à aucune) ». Deux associations différentes sont nécessaires ici car « créer une équipe » et « être membre actif » ne sont pas forcément synchrones dans le temps (un capitaine pourrait en théorie quitter son équipe) ; la contrainte « le capitaine est un membre de son équipe » reste une règle de gestion à vérifier par trigger (cf. section 4), le MCD ne pouvant pas exprimer de contrainte inter-associations.

La cardinalité (1,5) côté EQUIPE de l'association MEMBRE retranscrit la règle « une équipe compte entre 1 et 5 membres » ; comme toute cardinalité maximale dans un MCD, son maintien dynamique (interdire un 6ᵉ membre) relève d'un trigger au niveau du MLD/SQL, le MCD n'exprimant qu'une contrainte structurelle.

3.3 Réification de l'inscription et entité DISQUALIFICATION séparée

L'inscription d'une équipe à un événement est une association many-to-many porteuse de données (date_inscription), ce qui en MERISE classique suffirait à une simple association EQUIPE ↔ EVENEMENT. Cependant, l'énoncé ajoute qu'« un organisateur peut disqualifier une équipe d'un événement », avec une date et un motif conservés pour cette inscription précise.

Deux options étaient possibles :

ajouter des attributs date_disqualification et motif directement sur l'association d'inscription ;
réifier l'association d'inscription en entité INSCRIPTION (dotée de son propre identifiant id_inscription), puis créer une entité DISQUALIFICATION reliée à INSCRIPTION par une association (0,1)–(1,1).

Nous avons retenu la seconde solution : la première aurait introduit des attributs non renseignés pour la grande majorité des inscriptions (une équipe disqualifiée est l'exception), ce qui est contraire à l'esprit de la 3FN (un attribut doit décrire une propriété réellement caractéristique de l'entité/association qui le porte, pas un cas particulier rare) et aurait compliqué les requêtes de classement (il aurait fallu tester la nullité de plusieurs colonnes pour savoir si une équipe est toujours en course). En isolant la disqualification dans sa propre entité, une inscription « normale » n'a simplement aucune occurrence liée dans DISQUALIFICATION, ce qui est plus propre et plus proche de la sémantique métier (« disqualifiée » est un événement qui peut arriver à une inscription, pas une propriété intrinsèque de toute inscription).

3.4 SOUMISSION comme entité (et non comme simple association)

Un joueur « peut tenter plusieurs fois la même épreuve ». Une association classique entre JOUEUR et EPREUVE ne peut porter qu'une seule occurrence par couple (joueur, épreuve) : il est donc nécessaire de modéliser les tentatives comme une entité SOUMISSION dotée de son propre identifiant technique, reliée par deux associations (0,n)–(1,1) à JOUEUR et à EPREUVE. Cela permet un nombre illimité de tentatives par couple joueur/épreuve, chacune avec sa propre date, son flag proposé et son résultat.

3.5 DOMAINE comme entité plutôt qu'un attribut texte

Les domaines (Web, Cryptographie, Forensics…) sont « identifiés par un nom unique » et réutilisés par plusieurs épreuves : nous en avons fait une entité à part entière reliée à EPREUVE par une association (1,1)–(0,n), plutôt que de stocker le nom du domaine directement comme attribut texte de EPREUVE. Cela évite la duplication du libellé du domaine sur chaque épreuve (donc les incohérences de saisie, ex. « Web » vs « web ») et respecte la 3FN : le nom d'un domaine ne dépend que de la clé de DOMAINE, pas de celle de EPREUVE.

3.6 Score et classement : non modélisés comme attributs stockés

Le score d'une équipe à un événement (somme des points des épreuves validées, moins le coût des indices débloqués) est une donnée calculée, dérivable à partir de SOUMISSION, EPREUVE et DEBLOQUE. Nous ne l'avons donc pas représenté comme un attribut stocké sur INSCRIPTION ou EQUIPE : un attribut calculable à partir d'autres données du schéma est une redondance qui violerait la 3FN (dépendance fonctionnelle vers des données elles-mêmes dérivées d'autres entités) et risquerait de se désynchroniser. Le score sera calculé par une requête (vue SQL) lors du passage au MLD/SQL.

4. Règles de gestion non représentables structurellement dans le MCD

Certaines règles de gestion de l'énoncé sont transversales à plusieurs associations et ne peuvent pas être exprimées par de simples cardinalités ; elles seront implémentées par des triggers ou des contraintes applicatives lors du passage au modèle logique :

« Un participant est soit un joueur, soit un organisateur » (rôle exclusif et obligatoire) : dans la version Looping du MCD, cette règle est portée par les cardinalités (0,1) des associations EST_JOUEUR et EST_ORGANISATEUR, mais leur caractère exclusif (pas les deux à la fois) et total (toujours l'un des deux) n'est pas représentable par de simples cardinalités et sera vérifié par contrainte applicative (trigger ou CHECK) au niveau du MLD/SQL.
« Un joueur ne peut soumettre que pour les épreuves d'un événement auquel son équipe est inscrite » : nécessite de vérifier la chaîne JOUEUR → EQUIPE → INSCRIPTION → EVENEMENT → EPREUVE au moment de l'insertion d'une SOUMISSION.
« Une épreuve n'est comptabilisée qu'une seule fois dans le score d'une équipe, même si plusieurs de ses membres la valident » : règle de calcul du score, traitée au niveau de la requête de classement (agrégation par équipe avant somme, pas par joueur).
La taille d'équipe entre 1 et 5 membres (maintien dynamique du maximum).
Le capitaine (CREE_EQUIPE) doit rester cohérent avec l'appartenance (MEMBRE) : un organisateur ne peut pas être capitaine, et le capitaine est censé rester membre de son équipe.
5. Vérification de la 3ème forme normale (3FN)

Chaque entité du MCD respecte la 3FN :

Clé primaire unique et non décomposable pour chaque entité (identifiants techniques id_xxx), avec des clés candidates explicites quand elles existent (pseudo, email sur PARTICIPANT, nom sur EQUIPE et DOMAINE).
Aucune dépendance fonctionnelle partielle : toutes les entités ayant une clé simple (non composée), cette condition (propre à la 2FN) est trivialement vérifiée.
Aucune dépendance transitive : chaque attribut non-clé dépend directement et uniquement de la clé de son entité, jamais d'un autre attribut non-clé de la même entité. Les données qui décrivent un concept réutilisable et identifié indépendamment (le domaine d'une épreuve, le motif d'une disqualification) ont été extraites dans des entités séparées plutôt que dupliquées comme attributs (cf. sections 3.3 et 3.5), ce qui élimine les dépendances transitives potentielles.
Aucune donnée calculée stockée (score, classement), cf. section 3.6.
6. Pistes d'amélioration (bonus)

Quelques extensions pourraient enrichir la plateforme sans remettre en cause le cœur du modèle :

Historiser les équipes précédentes d'un joueur (garder une trace de tous les passages en équipe plutôt que seulement l'équipe courante), ce qui nécessiterait de transformer MEMBRE en entité historisée.
Ajouter une entité TAG/mots-clés multi-valués sur les épreuves en plus du domaine unique obligatoire, pour un classement secondaire transverse.
Tracer l'organisateur à l'origine d'une disqualification (ajout d'une association ORGANISATEUR ↔ DISQUALIFICATION).
Ajouter un système de badges/achievements pour les joueurs.
7. Fichiers du dépôt
Fichier	Description
README.md	Ce rapport
MCD_CTF_Looping.loo	Source Looping du MCD (modèle officiel)
MCD_CTF_Looping.png	Export image du MCD Looping (image utilisée ci-dessus)
MCD_CTF.dot	Source Graphviz de la première version du MCD (référence)
MCD_CTF.svg / MCD_CTF.png / MCD_CTF.pdf	Exports de la version Graphviz

---

## 9. Modèle Logique de Données (MLD) — Partie 2

Le MLD est obtenu en appliquant les règles de passage MCD → MLD à chaque
association du MCD de la partie 1 :

- une association portant un côté de cardinalité maximale **1** (de type
  `(0,1)` ou `(1,1)`) est **fusionnée dans la table du côté "1"**, sous forme
  de clé étrangère (et de ses éventuels attributs propres) ;
- une association dont **les deux côtés** ont une cardinalité maximale **n**
  devient une **table à part entière**, dont la clé primaire est la
  concaténation des deux clés étrangères ;
- la spécialisation totale et exclusive de `PARTICIPANT` (`EST_JOUEUR` /
  `EST_ORGANISATEUR`, toutes deux `(0,1)` côté `PARTICIPANT` et `(1,1)` côté
  sous-type) est traduite par la technique standard de **clé primaire
  partagée** : `JOUEUR` et `ORGANISATEUR` ont pour identifiant le même
  `id_participant`, qui est à la fois clé primaire et clé étrangère vers
  `PARTICIPANT`.

Notation : **soulignée** = clé primaire, `#` = clé étrangère.

```
PARTICIPANT(id_participant, pseudo, email, mdp_hash, date_inscription, pays)
   Clé primaire : id_participant

JOUEUR(id_participant#, id_equipe#, date_arrivee)
   Clé primaire : id_participant (= clé étrangère vers PARTICIPANT)
   Clé étrangère : id_equipe → EQUIPE (nullable : un joueur peut n'appartenir
   à aucune équipe sur le moment)

ORGANISATEUR(id_participant#)
   Clé primaire : id_participant (= clé étrangère vers PARTICIPANT)

EQUIPE(id_equipe, nom, id_capitaine#)
   Clé primaire : id_equipe
   Clé étrangère : id_capitaine → JOUEUR (non nul)

EVENEMENT(id_evenement, nom, description, date_debut, date_fin, id_organisateur#)
   Clé primaire : id_evenement
   Clé étrangère : id_organisateur → ORGANISATEUR (non nul)

EPREUVE(id_epreuve, titre, enonce, difficulte, points, flag_hash,
        id_evenement#, id_organisateur#, id_domaine#)
   Clé primaire : id_epreuve
   Clés étrangères : id_evenement → EVENEMENT (non nul),
                      id_organisateur → ORGANISATEUR (non nul),
                      id_domaine → DOMAINE (non nul)

DOMAINE(id_domaine, nom)
   Clé primaire : id_domaine

INDICE(id_indice, texte, cout, id_epreuve#)
   Clé primaire : id_indice
   Clé étrangère : id_epreuve → EPREUVE (non nul)

INSCRIPTION(id_inscription, date_inscription, id_equipe#, id_evenement#)
   Clé primaire : id_inscription
   Clés étrangères : id_equipe → EQUIPE (non nul), id_evenement → EVENEMENT (non nul)
   Contrainte additionnelle : unicité du couple (id_equipe, id_evenement)
   (une équipe ne s'inscrit qu'une fois au même événement)

DISQUALIFICATION(id_disqualification, date_disqualification, motif, id_inscription#)
   Clé primaire : id_disqualification
   Clé étrangère : id_inscription → INSCRIPTION (non nul, unique : une
   inscription a au plus une disqualification)

SOUMISSION(id_soumission, date_heure, flag_propose, resultat, id_joueur#, id_epreuve#)
   Clé primaire : id_soumission
   Clés étrangères : id_joueur → JOUEUR (non nul), id_epreuve → EPREUVE (non nul)

DEBLOQUE(id_equipe#, id_indice#, date_deblocage)
   Clé primaire : (id_equipe, id_indice)
   Clés étrangères : id_equipe → EQUIPE, id_indice → INDICE
```

### 9.1 Justifications des choix de transformation

- **`JOUEUR` / `ORGANISATEUR` à clé partagée plutôt qu'une colonne `role`** :
  conformément au choix fait en partie 1 (§3.1), la spécialisation est
  traduite par deux tables filles partageant la clé de `PARTICIPANT`, plutôt
  que par un attribut `role` sur une table unique. Le caractère strictement
  exclusif (pas de ligne dans les deux tables à la fois) reste vérifié par un
  **trigger** (cf. `1_creation.sql`), le MLD ne pouvant pas exprimer une
  contrainte d'exclusion inter-tables.
- **`id_capitaine` sur `EQUIPE` plutôt que sur `JOUEUR`** : l'association
  `CREE_EQUIPE` a sa cardinalité `(1,1)` côté `EQUIPE`, la clé étrangère est
  donc placée dans `EQUIPE` (chaque équipe a *exactement un* créateur), alors
  que `MEMBRE` (cardinalité `(0,1)` côté `JOUEUR`) place sa clé étrangère
  dans `JOUEUR` (un joueur appartient à *au plus une* équipe courante).
- **`DEBLOQUE` reste une table à part entière** : l'association liant
  `EQUIPE` et `INDICE` est de cardinalité `(0,n)` des deux côtés ; la règle
  de passage impose donc une table de jonction dédiée.
- **Ajout d'une contrainte d'unicité `(id_equipe, id_evenement)` sur
  `INSCRIPTION`** : règle de gestion implicite (« une équipe ne s'inscrit
  qu'une fois par événement ») ajoutée comme contrainte d'intégrité au
  niveau du MLD/SQL, une paire (équipe, événement) ne pouvant pas être une
  cardinalité MCD.

## 10. Partie 2 — Fichiers ajoutés

| Fichier | Description |
|---|---|
| `1_creation.sql` | Script SQL (MySQL) de création des tables du MPD, avec contraintes d'intégrité et triggers |

## 11. Deuxième rendu

Ce rendu intègre le MLD (section 9 ci-dessus, dérivé du MCD de la partie 1
par application des règles de passage MERISE) et le script SQL de création
de la base (`1_creation.sql`), incluant les contraintes d'intégrité
déclaratives (clés primaires/étrangères, `NOT NULL`, `UNIQUE`, `CHECK`) ainsi
que les triggers couvrant les règles de gestion non exprimables
structurellement (exclusivité des rôles, taille d'équipe, éligibilité d'une
soumission), conformément aux règles de gestion identifiées en section 4.

---

## 12. Scénario d'utilisation (Partie 2, section IV)

**Rôle retenu** : le responsable technique de l'association de
cybersécurité (un `ORGANISATEUR`) interroge la base après chaque
événement pour en tirer un bilan et préparer le suivant.

**Données extraites et justification** (requêtes correspondantes dans
`3_interrogation.sql`) :

1. **Pays et pseudos des joueurs** — pour cibler la communication
   (fuseau horaire, langue) selon la répartition géographique (A1).
2. **Épreuves les plus difficiles, triées par points** — pour les mettre
   en avant dans le bilan de l'événement (A2).
3. **Liste des équipes participantes** et **domaines couverts par
   événement** — pour vérifier la diversité des thématiques proposées et
   produire la liste à annoncer publiquement (A3, A4).
4. **Rythme des inscriptions** — pour anticiper la charge serveur avant
   un événement (A5).
5. **Joueurs les plus performants** (nombre de flags validés) — pour
   identifier des profils à solliciter comme mentors ou futurs
   organisateurs (B1).
6. **Taux de réussite par épreuve** — pour repérer les épreuves trop
   faciles ou trop difficiles et ajuster leur barème (B2).
7. **Taille des équipes actives** — pour vérifier qu'elles sont
   suffisamment complètes pour concourir (B3).
8. **Coût total des indices débloqués par équipe** — pour mesurer
   l'impact des indices sur le score net (B4).
9. **Charge de création de contenu par organisateur** — pour répartir le
   travail de préparation des épreuves (B5).
10. **Annuaire joueur/équipe**, **classement par événement** (score
    brut), **journal des validations**, **catalogue des indices** et
    **rapport disciplinaire des disqualifications** — pour l'accueil des
    participants, le podium de fin d'événement, l'audit des
    contestations, la préparation de la "boutique" d'indices du prochain
    événement, et le rapport remis au bureau de l'association (C1-C5).

Les 15 requêtes de `3_interrogation.sql` couvrent les trois catégories
demandées : au moins 5 projections/sélections avec tri et données
uniques (A1-A5), au moins 5 agrégations avec `GROUP BY`/`HAVING` (B1-B5),
et au moins 5 jointures simples ou multiples (C1-C5) ; plusieurs se
recoupent (par exemple C2 combine jointures multiples et agrégation).

## 13. Fichiers ajoutés (suite)

| Fichier | Description |
|---|---|
| `2_insertion.sql` | Jeu de données (18 participants, 4 équipes, 2 événements, 12 épreuves, 88 soumissions...) généré par IA puis validé |
| `prompt_insertion.txt` | Prompt utilisé pour générer `2_insertion.sql` |
| `3_interrogation.sql` | 15 requêtes SQL commentées (scénario d'utilisation ci-dessus) |
| `diaporama_soutenance.html` | Diaporama de soutenance (4 slides), ouvrable dans n'importe quel navigateur sans dependance externe |

Le fichier `diaporama_soutenance.pptx` (meme contenu, format PowerPoint) est disponible localement dans le depot de Mathis et sera pousse avant la soutenance.
