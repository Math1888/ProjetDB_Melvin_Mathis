-- ============================================================================
-- XTI107 - Bases de données 1 : Concepts de base
-- Projet : Plateforme de CTF (Capture The Flag) - Sujet n°1
-- Groupe : Melvin Davitian, Mathis Fortin Correia
-- Partie 2 - II. MPD : script de création de la base de données (MySQL 8.0)
-- ============================================================================
-- Ce script traduit en SQL le MLD obtenu par application des règles de
-- passage MCD -> MLD (voir README.md, section 9). Il inclut :
--   - les clés primaires et étrangères,
--   - les contraintes NOT NULL / UNIQUE / CHECK nécessaires,
--   - des triggers pour les règles de gestion non exprimables par de
--     simples contraintes déclaratives (voir README.md, section 4).
-- ============================================================================

DROP DATABASE IF EXISTS ctf_platform;
CREATE DATABASE ctf_platform
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE ctf_platform;

-- ----------------------------------------------------------------------------
-- 1. PARTICIPANT
-- ----------------------------------------------------------------------------
CREATE TABLE PARTICIPANT (
    id_participant   INT AUTO_INCREMENT,
    pseudo           VARCHAR(50)  NOT NULL,
    email            VARCHAR(255) NOT NULL,
    mdp_hash         VARCHAR(255) NOT NULL,
    date_inscription DATE         NOT NULL,
    pays             VARCHAR(100) NULL,
    PRIMARY KEY (id_participant),
    UNIQUE (pseudo),
    UNIQUE (email)
) ENGINE = InnoDB;
-- ----------------------------------------------------------------------------
-- 2. ORGANISATEUR (sous-type de PARTICIPANT, clé primaire partagée)
--    Déclarée avant JOUEUR car EQUIPE/JOUEUR n'en dépendent pas directement,
--    mais JOUEUR dépend d'EQUIPE : on règle l'ordre de création plus bas avec
--    ALTER TABLE pour éviter les dépendances circulaires JOUEUR <-> EQUIPE.
-- ----------------------------------------------------------------------------
CREATE TABLE ORGANISATEUR (
    id_participant INT,
    PRIMARY KEY (id_participant),
    FOREIGN KEY (id_participant) REFERENCES PARTICIPANT (id_participant)
        ON DELETE CASCADE
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 3. JOUEUR (sous-type de PARTICIPANT, clé primaire partagée)
--    id_equipe est ajoutée plus bas par ALTER TABLE (dépendance circulaire
--    avec EQUIPE : EQUIPE.id_capitaine référence JOUEUR, et JOUEUR.id_equipe
--    référence EQUIPE).
-- ----------------------------------------------------------------------------
CREATE TABLE JOUEUR (
    id_participant INT,
    id_equipe      INT NULL,
    date_arrivee   DATE NULL,
    PRIMARY KEY (id_participant),
    FOREIGN KEY (id_participant) REFERENCES PARTICIPANT (id_participant)
        ON DELETE CASCADE
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 4. EQUIPE
-- ----------------------------------------------------------------------------
CREATE TABLE EQUIPE (
    id_equipe     INT AUTO_INCREMENT,
    nom           VARCHAR(100) NOT NULL,
    id_capitaine  INT NOT NULL,
    PRIMARY KEY (id_equipe),
    UNIQUE (nom),
    FOREIGN KEY (id_capitaine) REFERENCES JOUEUR (id_participant)
) ENGINE = InnoDB;

-- Clé étrangère différée de JOUEUR vers EQUIPE (dépendance circulaire) :
ALTER TABLE JOUEUR
    ADD CONSTRAINT fk_joueur_equipe
    FOREIGN KEY (id_equipe) REFERENCES EQUIPE (id_equipe)
    ON DELETE SET NULL;

-- ----------------------------------------------------------------------------
-- 5. EVENEMENT
-- ----------------------------------------------------------------------------
CREATE TABLE EVENEMENT (
    id_evenement     INT AUTO_INCREMENT,
    nom              VARCHAR(150) NOT NULL,
    description      TEXT NULL,
    date_debut       DATETIME NOT NULL,
    date_fin         DATETIME NOT NULL,
    id_organisateur  INT NOT NULL,
    PRIMARY KEY (id_evenement),
    FOREIGN KEY (id_organisateur) REFERENCES ORGANISATEUR (id_participant),
    CHECK (date_fin > date_debut)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 6. DOMAINE
-- ----------------------------------------------------------------------------
CREATE TABLE DOMAINE (
    id_domaine INT AUTO_INCREMENT,
    nom        VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_domaine),
    UNIQUE (nom)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 7. EPREUVE
-- ----------------------------------------------------------------------------
CREATE TABLE EPREUVE (
    id_epreuve      INT AUTO_INCREMENT,
    titre           VARCHAR(150) NOT NULL,
    enonce          TEXT NOT NULL,
    difficulte      VARCHAR(20) NOT NULL,
    points          INT NOT NULL,
    flag_hash       VARCHAR(255) NOT NULL,
    id_evenement    INT NOT NULL,
    id_organisateur INT NOT NULL,
    id_domaine      INT NOT NULL,
    PRIMARY KEY (id_epreuve),
    FOREIGN KEY (id_evenement) REFERENCES EVENEMENT (id_evenement),
    FOREIGN KEY (id_organisateur) REFERENCES ORGANISATEUR (id_participant),
    FOREIGN KEY (id_domaine) REFERENCES DOMAINE (id_domaine),
    CHECK (difficulte IN ('facile', 'moyen', 'difficile')),
    CHECK (points > 0)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 8. INDICE
-- ----------------------------------------------------------------------------
CREATE TABLE INDICE (
    id_indice  INT AUTO_INCREMENT,
    texte      TEXT NOT NULL,
    cout       INT NOT NULL,
    id_epreuve INT NOT NULL,
    PRIMARY KEY (id_indice),
    FOREIGN KEY (id_epreuve) REFERENCES EPREUVE (id_epreuve),
    CHECK (cout >= 0)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 9. INSCRIPTION
-- ----------------------------------------------------------------------------
CREATE TABLE INSCRIPTION (
    id_inscription   INT AUTO_INCREMENT,
    date_inscription DATETIME NOT NULL,
    id_equipe        INT NOT NULL,
    id_evenement     INT NOT NULL,
    PRIMARY KEY (id_inscription),
    FOREIGN KEY (id_equipe) REFERENCES EQUIPE (id_equipe),
    FOREIGN KEY (id_evenement) REFERENCES EVENEMENT (id_evenement),
    UNIQUE (id_equipe, id_evenement)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 10. DISQUALIFICATION
-- ----------------------------------------------------------------------------
CREATE TABLE DISQUALIFICATION (
    id_disqualification   INT AUTO_INCREMENT,
    date_disqualification DATETIME NOT NULL,
    motif                 TEXT NOT NULL,
    id_inscription        INT NOT NULL,
    PRIMARY KEY (id_disqualification),
    FOREIGN KEY (id_inscription) REFERENCES INSCRIPTION (id_inscription),
    UNIQUE (id_inscription)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 11. SOUMISSION
-- ----------------------------------------------------------------------------
CREATE TABLE SOUMISSION (
    id_soumission INT AUTO_INCREMENT,
    date_heure    DATETIME NOT NULL,
    flag_propose  VARCHAR(255) NOT NULL,
    resultat      BOOLEAN NOT NULL,
    id_joueur     INT NOT NULL,
    id_epreuve    INT NOT NULL,
    PRIMARY KEY (id_soumission),
    FOREIGN KEY (id_joueur) REFERENCES JOUEUR (id_participant),
    FOREIGN KEY (id_epreuve) REFERENCES EPREUVE (id_epreuve)
) ENGINE = InnoDB;

-- ----------------------------------------------------------------------------
-- 12. DEBLOQUE (table de jonction EQUIPE <-> INDICE, n:n)
-- ----------------------------------------------------------------------------
CREATE TABLE DEBLOQUE (
    id_equipe      INT,
    id_indice      INT,
    date_deblocage DATETIME NOT NULL,
    PRIMARY KEY (id_equipe, id_indice),
    FOREIGN KEY (id_equipe) REFERENCES EQUIPE (id_equipe),
    FOREIGN KEY (id_indice) REFERENCES INDICE (id_indice)
) ENGINE = InnoDB;
-- ============================================================================
-- TRIGGERS : règles de gestion non exprimables par de simples contraintes
-- déclaratives (voir README.md, section 4)
-- ============================================================================

DELIMITER $$

-- ----------------------------------------------------------------------------
-- T1. Exclusivité des rôles : un participant ne peut pas être à la fois
--     JOUEUR et ORGANISATEUR (la "totalité" de la spécialisation, elle,
--     reste garantie applicativement au moment de la création du compte).
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_joueur_exclusif
BEFORE INSERT ON JOUEUR
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM ORGANISATEUR WHERE id_participant = NEW.id_participant) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ce participant est déjà organisateur : un rôle exclusif est requis.';
    END IF;
END$$

CREATE TRIGGER trg_organisateur_exclusif
BEFORE INSERT ON ORGANISATEUR
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM JOUEUR WHERE id_participant = NEW.id_participant) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ce participant est déjà joueur : un rôle exclusif est requis.';
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- T2. Taille maximale d'une équipe : entre 1 et 5 membres (maintien du
--     maximum ; le minimum de 1 membre est garanti par la création de
--     l'équipe avec un capitaine, cf. EQUIPE.id_capitaine NOT NULL).
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_taille_equipe_insert
BEFORE INSERT ON JOUEUR
FOR EACH ROW
BEGIN
    DECLARE nb_membres INT;
    IF NEW.id_equipe IS NOT NULL THEN
        SELECT COUNT(*) INTO nb_membres FROM JOUEUR WHERE id_equipe = NEW.id_equipe;
        IF nb_membres >= 5 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Une équipe ne peut pas compter plus de 5 membres.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_taille_equipe_update
BEFORE UPDATE ON JOUEUR
FOR EACH ROW
BEGIN
    DECLARE nb_membres INT;
    IF NEW.id_equipe IS NOT NULL
       AND (OLD.id_equipe IS NULL OR OLD.id_equipe <> NEW.id_equipe) THEN
        SELECT COUNT(*) INTO nb_membres FROM JOUEUR WHERE id_equipe = NEW.id_equipe;
        IF nb_membres >= 5 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Une équipe ne peut pas compter plus de 5 membres.';
        END IF;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- T3. Un joueur ne peut soumettre un flag que pour une épreuve d'un
--     événement auquel son équipe est inscrite (et non disqualifiée).
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_soumission_eligibilite
BEFORE INSERT ON SOUMISSION
FOR EACH ROW
BEGIN
    DECLARE nb_eligible INT;
    SELECT COUNT(*) INTO nb_eligible
    FROM JOUEUR j
    JOIN INSCRIPTION i ON i.id_equipe = j.id_equipe
    JOIN EPREUVE e ON e.id_evenement = i.id_evenement
    LEFT JOIN DISQUALIFICATION d ON d.id_inscription = i.id_inscription
    WHERE j.id_participant = NEW.id_joueur
      AND e.id_epreuve = NEW.id_epreuve
      AND d.id_disqualification IS NULL;

    IF nb_eligible = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ce joueur ne peut pas soumettre un flag pour cette épreuve : son équipe n''est pas inscrite (et non disqualifiée) à l''événement correspondant.';
    END IF;
END$$

DELIMITER ;
