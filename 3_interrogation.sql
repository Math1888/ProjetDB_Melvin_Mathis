-- ============================================================================
-- XTI107 - Bases de données 1 : Concepts de base
-- Partie 2 - IV. Interrogation de la BD
-- Groupe : Melvin Davitian, Mathis Fortin Correia
-- ============================================================================
-- Scénario d'utilisation (voir README.md, section 12) :
-- Le responsable technique de l'association de cybersécurité (un
-- ORGANISATEUR) interroge la base après chaque événement pour en tirer un
-- bilan : performance des épreuves, classement, profils de joueurs actifs,
-- usage des indices, et suivi disciplinaire, afin de préparer le prochain
-- événement.
-- ============================================================================

USE ctf_platform;

-- ============================================================================
-- A. PROJECTIONS ET SELECTIONS (tri, données uniques) — au moins 5
-- ============================================================================

-- A1. Pseudos et pays des joueurs ayant renseigné un pays, triés par pays
-- puis par pseudo.
-- Pourquoi : cibler la communication (fuseau horaire, langue) par pays.
SELECT DISTINCT pseudo, pays
FROM PARTICIPANT
WHERE pays IS NOT NULL
ORDER BY pays, pseudo;

-- A2. Titre et points des épreuves de difficulté 'difficile', de la plus
-- gratifiante à la moins gratifiante.
-- Pourquoi : préparer la mise en avant de ces épreuves dans le diaporama
-- de clôture (celles qui ont le plus de valeur).
SELECT titre, points
FROM EPREUVE
WHERE difficulte = 'difficile'
ORDER BY points DESC;

-- A3. Noms distincts des équipes ayant au moins une inscription, par ordre
-- alphabétique.
-- Pourquoi : produire la liste des équipes participantes à annoncer.
SELECT DISTINCT EQUIPE.nom
FROM EQUIPE
JOIN INSCRIPTION ON INSCRIPTION.id_equipe = EQUIPE.id_equipe
ORDER BY EQUIPE.nom;

-- A4. Domaines distincts couverts par les épreuves de l'événement
-- "Winter Hack Challenge", triés par nom.
-- Pourquoi : vérifier que l'événement couvre bien une diversité de domaines.
SELECT DISTINCT DOMAINE.nom
FROM DOMAINE
JOIN EPREUVE ON EPREUVE.id_domaine = DOMAINE.id_domaine
JOIN EVENEMENT ON EVENEMENT.id_evenement = EPREUVE.id_evenement
WHERE EVENEMENT.nom = 'Winter Hack Challenge'
ORDER BY DOMAINE.nom;

-- A5. Dates d'inscription (aux événements) distinctes, triées
-- chronologiquement.
-- Pourquoi : visualiser le rythme des inscriptions pour anticiper la charge
-- serveur avant un événement.
SELECT DISTINCT date_inscription
FROM INSCRIPTION
ORDER BY date_inscription;

-- ============================================================================
-- B. FONCTIONS D'AGREGATION (GROUP BY / HAVING) — au moins 5
-- ============================================================================

-- B1. Nombre de soumissions correctes par joueur, pour les joueurs en ayant
-- au moins 3, du plus prolifique au moins prolifique.
-- Pourquoi : identifier les joueurs les plus performants, candidats à
-- devenir mentors ou futurs organisateurs.
SELECT id_joueur, COUNT(*) AS nb_flags_valides
FROM SOUMISSION
WHERE resultat = 1
GROUP BY id_joueur
HAVING COUNT(*) >= 3
ORDER BY nb_flags_valides DESC;

-- B2. Taux de réussite par épreuve (nombre de soumissions correctes /
-- nombre total de tentatives), pour les épreuves ayant reçu au moins 5
-- tentatives.
-- Pourquoi : repérer les épreuves trop faciles (taux proche de 1) ou trop
-- difficiles (taux proche de 0) pour ajuster leur barème de points.
SELECT id_epreuve,
       COUNT(*) AS nb_tentatives,
       SUM(resultat) AS nb_reussites,
       SUM(resultat) / COUNT(*) AS taux_reussite
FROM SOUMISSION
GROUP BY id_epreuve
HAVING COUNT(*) >= 5
ORDER BY taux_reussite DESC;

-- B3. Nombre de membres actuels par équipe, pour les équipes comptant au
-- moins 3 membres.
-- Pourquoi : vérifier quelles équipes sont suffisamment complètes pour
-- concourir sereinement au prochain événement.
SELECT id_equipe, COUNT(*) AS nb_membres
FROM JOUEUR
WHERE id_equipe IS NOT NULL
GROUP BY id_equipe
HAVING COUNT(*) >= 3
ORDER BY nb_membres DESC;

-- B4. Coût total des indices débloqués par équipe, pour les équipes ayant
-- débloqué au moins un indice.
-- Pourquoi : mesurer l'impact des indices sur le score net de chaque équipe.
SELECT DEBLOQUE.id_equipe, SUM(INDICE.cout) AS cout_indices_total
FROM DEBLOQUE
JOIN INDICE ON INDICE.id_indice = DEBLOQUE.id_indice
GROUP BY DEBLOQUE.id_equipe
HAVING COUNT(*) >= 1
ORDER BY cout_indices_total DESC;

-- B5. Nombre d'épreuves créées par organisateur, pour ceux en ayant créé
-- au moins 2.
-- Pourquoi : suivre la répartition de la charge de création de contenu
-- entre organisateurs.
SELECT id_organisateur, COUNT(*) AS nb_epreuves_creees
FROM EPREUVE
GROUP BY id_organisateur
HAVING COUNT(*) >= 2
ORDER BY nb_epreuves_creees DESC;
-- ============================================================================
-- C. JOINTURES SIMPLES OU MULTIPLES — au moins 5
-- ============================================================================

-- C1. (jointure simple) Annuaire des joueurs actuellement en équipe :
-- pseudo du joueur et nom de son équipe.
-- Pourquoi : produire l'annuaire des participants pour l'accueil le jour J.
SELECT PARTICIPANT.pseudo, EQUIPE.nom AS nom_equipe
FROM PARTICIPANT
JOIN JOUEUR ON JOUEUR.id_participant = PARTICIPANT.id_participant
JOIN EQUIPE ON EQUIPE.id_equipe = JOUEUR.id_equipe
ORDER BY EQUIPE.nom, PARTICIPANT.pseudo;

-- C2. (jointure multiple, avec sous-requête) Score brut par équipe et par
-- événement : somme des points des épreuves validées par au moins un
-- membre de l'équipe, pour les équipes inscrites (et non disqualifiées) à
-- cet événement.
-- Pourquoi : calculer le classement de chaque événement (cf. README §3.6,
-- une épreuve ne compte qu'une fois par équipe même si plusieurs membres
-- l'ont validée : la sous-requête DISTINCT isole donc chaque couple
-- équipe/épreuve avant de sommer les points, pour ne pas compter deux
-- fois une épreuve validée par deux coéquipiers différents).
SELECT EQUIPE.nom AS nom_equipe,
       EVENEMENT.nom AS nom_evenement,
       SUM(EPREUVE.points) AS score_brut
FROM (
    SELECT DISTINCT JOUEUR.id_equipe, SOUMISSION.id_epreuve
    FROM SOUMISSION
    JOIN JOUEUR ON JOUEUR.id_participant = SOUMISSION.id_joueur
    WHERE SOUMISSION.resultat = 1
) AS epreuves_validees_par_equipe
JOIN EQUIPE ON EQUIPE.id_equipe = epreuves_validees_par_equipe.id_equipe
JOIN EPREUVE ON EPREUVE.id_epreuve = epreuves_validees_par_equipe.id_epreuve
JOIN EVENEMENT ON EVENEMENT.id_evenement = EPREUVE.id_evenement
JOIN INSCRIPTION ON INSCRIPTION.id_equipe = EQUIPE.id_equipe
    AND INSCRIPTION.id_evenement = EVENEMENT.id_evenement
LEFT JOIN DISQUALIFICATION ON DISQUALIFICATION.id_inscription = INSCRIPTION.id_inscription
WHERE DISQUALIFICATION.id_disqualification IS NULL
GROUP BY EQUIPE.nom, EVENEMENT.nom
ORDER BY nom_evenement, score_brut DESC;

-- C3. (jointure multiple) Journal des validations : pseudo du joueur,
-- titre de l'épreuve, domaine et événement concernés, pour chaque
-- soumission correcte.
-- Pourquoi : audit détaillé des validations, utile en cas de contestation.
SELECT PARTICIPANT.pseudo,
       EPREUVE.titre,
       DOMAINE.nom AS domaine,
       EVENEMENT.nom AS evenement,
       SOUMISSION.date_heure
FROM SOUMISSION
JOIN PARTICIPANT ON PARTICIPANT.id_participant = SOUMISSION.id_joueur
JOIN EPREUVE ON EPREUVE.id_epreuve = SOUMISSION.id_epreuve
JOIN DOMAINE ON DOMAINE.id_domaine = EPREUVE.id_domaine
JOIN EVENEMENT ON EVENEMENT.id_evenement = EPREUVE.id_evenement
WHERE SOUMISSION.resultat = 1
ORDER BY SOUMISSION.date_heure;

-- C4. (jointure simple) Catalogue des indices : texte, coût et titre de
-- l'épreuve associée.
-- Pourquoi : préparer la "boutique" d'indices affichée aux joueurs lors du
-- prochain événement.
SELECT EPREUVE.titre, INDICE.texte, INDICE.cout
FROM INDICE
JOIN EPREUVE ON EPREUVE.id_epreuve = INDICE.id_epreuve
ORDER BY EPREUVE.titre, INDICE.cout;

-- C5. (jointure multiple) Rapport disciplinaire : équipe, événement, motif
-- et date de chaque disqualification.
-- Pourquoi : support du rapport remis au bureau de l'association après
-- chaque événement.
SELECT EQUIPE.nom AS nom_equipe,
       EVENEMENT.nom AS nom_evenement,
       DISQUALIFICATION.motif,
       DISQUALIFICATION.date_disqualification
FROM DISQUALIFICATION
JOIN INSCRIPTION ON INSCRIPTION.id_inscription = DISQUALIFICATION.id_inscription
JOIN EQUIPE ON EQUIPE.id_equipe = INSCRIPTION.id_equipe
JOIN EVENEMENT ON EVENEMENT.id_evenement = INSCRIPTION.id_evenement
ORDER BY DISQUALIFICATION.date_disqualification;
