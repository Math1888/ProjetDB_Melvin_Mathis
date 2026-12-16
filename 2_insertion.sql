-- ============================================================================
-- XTI107 - Bases de données 1 : Concepts de base
-- Partie 2 - III. Insertion des données
-- Groupe : Melvin Davitian, Mathis Fortin Correia
-- ============================================================================
-- Données générées par IA générative (voir prompt_insertion.txt) à partir du
-- schéma 1_creation.sql, puis vérifiées manuellement pour la cohérence
-- référentielle et les règles de gestion (éligibilité des soumissions,
-- taille d'équipe, exclusivité des rôles).
-- ============================================================================

USE ctf_platform;

SET FOREIGN_KEY_CHECKS = 0;

-- 1. PARTICIPANT (5 organisateurs : id 1-5 ; 13 joueurs : id 6-18)
INSERT INTO PARTICIPANT (id_participant, pseudo, email, mdp_hash, date_inscription, pays) VALUES
(1, 'LenaOrga', 'lena.orga@ctf-asso.fr', 'd8d3269672a7d431b411c8771e63e752e4b554e23a25b4f5265b05c6769bd5f2', '2026-01-01', NULL),
(2, 'MaxAdmin', 'max.admin@ctf-asso.fr', 'a632fb107a04b90fe51a58001c7802c544212e8081719f3ad17a2d5d91c2b24d', '2026-03-08', NULL),
(3, 'SophieSec', 'sophie.sec@ctf-asso.fr', '7b1f4c6aa0f75feb69e5e9ad703055e36a46765b2290d883c116a2e63f3fa0ec', '2026-02-24', 'Belgique'),
(4, 'KevinRoot', 'kevin.root@ctf-asso.fr', 'f9356d672617157f765014747ac20821cdc17b2ff641f54f72fe784fcbc2d9a2', '2026-06-24', 'France'),
(5, 'NoraByte', 'nora.byte@ctf-asso.fr', 'dbb26e3d01786e525046e0b80858696defccb44d62ce6a829ff3879b4bee715d', '2026-01-19', NULL),
(6, 'xXr00tXx', 'root.player1@mail.com', '3da82d3e5df4a103fe56e4ad2e0984100252308bf687cddbcb51f2311528d745', '2026-01-01', 'Canada'),
(7, 'crypto_kid', 'player2@mail.com', '2b872ff801d925c7754d65d40cea79a220aa7bb887f6501d3b4a28988329f33c', '2026-02-08', 'France'),
(8, 'ByteBandit', 'player3@mail.com', '656a004c3f3e91b33dd07b88874fb344162465069afa990523818f6fea91d98c', '2026-05-01', NULL),
(9, 'n0p_sled', 'player4@mail.com', '2f14d97777e570db3572cc3b3baf0051eefcc3656e3e1057d0844eeec12eef4a', '2026-02-23', NULL),
(10, 'ShellQueen', 'player5@mail.com', '69e5e7390aa44feaabd50e9171726bb6e979d1426b3453fadc29918867b63dc1', '2026-06-18', NULL),
(11, 'Forensiq', 'player6@mail.com', 'f08dc95094a9230f8a69f856dae19240a864cf48f0f85ac0ef44261daa54e7d5', '2026-02-15', 'Canada'),
(12, 'h4shmaster', 'player7@mail.com', '58a0954628d459db109e4a5a89a2b143983619d6aac53560e5d59d8bee775b80', '2026-03-26', NULL),
(13, 'PwnStar', 'player8@mail.com', 'fb2cb37a3a1519063123d964813a6d24f3c6f47c7ab85a0220ebe780ed7ef9d2', '2026-02-23', 'France'),
(14, 'WebWeaver', 'player9@mail.com', '3132ea7d76684264091adebb7d48dd5a0f4acc16985a734a741f6d2745511cfa', '2026-03-09', 'Canada'),
(15, 'StegoSaurus', 'player10@mail.com', '15a7e25fefbf00e20674547864131cd25bf875bf8fb1356a2f4934cdc5a5a504', '2026-02-25', 'Belgique'),
(16, 'NullPointer', 'player11@mail.com', '06f3f65b0bdb65981f393173ec8d09a128378eccac20259f98a67aa506b8251a', '2026-01-03', 'Suisse'),
(17, 'RegexRanger', 'player12@mail.com', '7b6425b0fb70895d88e7a40f1fd6939ae0372238e01879e17a328c1cd652efa1', '2026-01-12', 'Canada'),
(18, 'Cipherella', 'player13@mail.com', '2834bef45d9829baee762e2fdcca2c11e85591befe96e6f113536b5d05f7b83c', '2026-05-09', 'Suisse');

-- 2. ORGANISATEUR
INSERT INTO ORGANISATEUR (id_participant) VALUES
(1),
(2),
(3),
(4),
(5);

-- 3. JOUEUR (id_equipe/date_arrivee renseignés plus tard par UPDATE, cf. section 4)
INSERT INTO JOUEUR (id_participant, id_equipe, date_arrivee) VALUES
(6, NULL, NULL),
(7, NULL, NULL),
(8, NULL, NULL),
(9, NULL, NULL),
(10, NULL, NULL),
(11, NULL, NULL),
(12, NULL, NULL),
(13, NULL, NULL),
(14, NULL, NULL),
(15, NULL, NULL),
(16, NULL, NULL),
(17, NULL, NULL),
(18, NULL, NULL);

-- 4. EQUIPE
INSERT INTO EQUIPE (id_equipe, nom, id_capitaine) VALUES
(1, 'Les Octets Perdus', 6),
(2, 'ROP Chain Gang', 9),
(3, 'Segfault Society', 12),
(4, '404 Not Founders', 15);

-- 5. Affectation des joueurs aux équipes (JOUEUR.id_equipe, date_arrivee)
UPDATE JOUEUR SET id_equipe = 1, date_arrivee = '2026-06-24' WHERE id_participant = 6;
UPDATE JOUEUR SET id_equipe = 1, date_arrivee = '2026-09-18' WHERE id_participant = 7;
UPDATE JOUEUR SET id_equipe = 1, date_arrivee = '2026-06-13' WHERE id_participant = 8;
UPDATE JOUEUR SET id_equipe = 2, date_arrivee = '2026-06-18' WHERE id_participant = 9;
UPDATE JOUEUR SET id_equipe = 2, date_arrivee = '2026-08-27' WHERE id_participant = 10;
UPDATE JOUEUR SET id_equipe = 2, date_arrivee = '2026-08-19' WHERE id_participant = 11;
UPDATE JOUEUR SET id_equipe = 3, date_arrivee = '2026-07-23' WHERE id_participant = 12;
UPDATE JOUEUR SET id_equipe = 3, date_arrivee = '2026-06-02' WHERE id_participant = 13;
UPDATE JOUEUR SET id_equipe = 4, date_arrivee = '2026-07-25' WHERE id_participant = 15;
UPDATE JOUEUR SET id_equipe = 4, date_arrivee = '2026-08-03' WHERE id_participant = 16;
UPDATE JOUEUR SET id_equipe = 4, date_arrivee = '2026-07-28' WHERE id_participant = 17;
UPDATE JOUEUR SET id_equipe = 4, date_arrivee = '2026-06-13' WHERE id_participant = 18;

-- (joueur 14 reste sans équipe, cardinalité (0,1) : un joueur peut n'appartenir à aucune équipe)

-- 6. DOMAINE
INSERT INTO DOMAINE (id_domaine, nom) VALUES
(1, 'Web'),
(2, 'Cryptographie'),
(3, 'Forensics'),
(4, 'Reverse Engineering'),
(5, 'Pwn/Exploitation');

-- 7. EVENEMENT
INSERT INTO EVENEMENT (id_evenement, nom, description, date_debut, date_fin, id_organisateur) VALUES
(1, 'CTF de Rentrée 2026', 'Compétition CTF ouverte à tous les niveaux pour démarrer l''année.', '2026-10-04 09:00:00', '2026-10-05 18:00:00', 1),
(2, 'Winter Hack Challenge', 'Édition hivernale, épreuves plus difficiles, par équipes.', '2026-12-13 09:00:00', '2026-12-14 20:00:00', 2);
-- 8. EPREUVE (titre, difficulte, points, id_evenement, id_organisateur, id_domaine)
INSERT INTO EPREUVE (id_epreuve, titre, enonce, difficulte, points, flag_hash, id_evenement, id_organisateur, id_domaine) VALUES
(1, 'Injection SQL 101', 'Résolvez l''épreuve Injection SQL 101 et soumettez le flag au format CTF{...}.', 'facile', 50, 'ff528c45d11af15cd5dec1d871dc00895f742ebe455e5520945abbb5a76fec1b', 1, 1, 1),
(2, 'Cookie Monster', 'Résolvez l''épreuve Cookie Monster et soumettez le flag au format CTF{...}.', 'facile', 75, '68dfe794dd466a606e84e9487aa4c57aee0152cc5abc51b980c31192a1df6035', 1, 1, 1),
(3, 'César n''est pas mort', 'Résolvez l''épreuve César n''est pas mort et soumettez le flag au format CTF{...}.', 'facile', 40, 'ed0a6dac12d24e300f47eb9fdcef3cc67731016f2d0db58b0234ab9937c1c5f0', 1, 1, 2),
(4, 'RSA de poche', 'Résolvez l''épreuve RSA de poche et soumettez le flag au format CTF{...}.', 'moyen', 150, 'aecff8fc568473f3c355347d601c8cc636261ed4b1718f88e8c613568b569652', 1, 1, 2),
(5, 'Metadata Leak', 'Résolvez l''épreuve Metadata Leak et soumettez le flag au format CTF{...}.', 'facile', 60, 'd49e0d030e5e9450d0e2718087261f5b14cb3a92a428726805a8e1b48606c636', 1, 1, 3),
(6, 'Disk Image Dive', 'Résolvez l''épreuve Disk Image Dive et soumettez le flag au format CTF{...}.', 'moyen', 180, 'dcad5ccbcde5a4247314fd90e6c1b63e3bf22b40abc405cebd2de652fe6d08f4', 1, 1, 3),
(7, 'API REST en folie', 'Résolvez l''épreuve API REST en folie et soumettez le flag au format CTF{...}.', 'moyen', 120, 'cc691c4fc69aa08debdbccaccb9b9d01ec260cd08f3fda50f1ed2f373a6ba128', 2, 2, 1),
(8, 'JWT Forgery', 'Résolvez l''épreuve JWT Forgery et soumettez le flag au format CTF{...}.', 'difficile', 250, '6694bec68deec3a43cbc3b0b6af44d6f3f40fdfaaa63780afd045ca80b4bc21f', 2, 2, 1),
(9, 'Padding Oracle', 'Résolvez l''épreuve Padding Oracle et soumettez le flag au format CTF{...}.', 'difficile', 300, 'e9b108cee8e0043fb44eebb477c45ced114603acccd97d43dd35a0cdf3bae14f', 2, 2, 2),
(10, 'Strings et au-delà', 'Résolvez l''épreuve Strings et au-delà et soumettez le flag au format CTF{...}.', 'moyen', 110, '3db56575a99065c5fb92b4a2f50f3d0e043d76401c26debc245fe745e7daf59a', 2, 2, 4),
(11, 'Buffer Overflow Basique', 'Résolvez l''épreuve Buffer Overflow Basique et soumettez le flag au format CTF{...}.', 'moyen', 160, '0f6c7d3a4f2f133bc050dbfa4153c4e6b5a9cd0c7b4814656a6b2b91312325e1', 2, 2, 5),
(12, 'Format String Fury', 'Résolvez l''épreuve Format String Fury et soumettez le flag au format CTF{...}.', 'difficile', 280, '7af093601c91e6d2c0e83927f14637287e964f00801c8f72236dd5bd32c1d475', 2, 2, 5);

-- 9. INDICE
INSERT INTO INDICE (id_indice, texte, cout, id_epreuve) VALUES
(1, 'Indice 1 pour « Injection SQL 101 » : pensez à vérifier les en-têtes / la structure des données.', 10, 1),
(2, 'Indice 1 pour « Cookie Monster » : pensez à vérifier les en-têtes / la structure des données.', 10, 2),
(3, 'Indice 1 pour « César n''est pas mort » : pensez à vérifier les en-têtes / la structure des données.', 10, 3),
(4, 'Indice 1 pour « RSA de poche » : pensez à vérifier les en-têtes / la structure des données.', 10, 4),
(5, 'Indice 2 pour « RSA de poche » : pensez à vérifier les en-têtes / la structure des données.', 20, 4),
(6, 'Indice 1 pour « Metadata Leak » : pensez à vérifier les en-têtes / la structure des données.', 10, 5),
(7, 'Indice 1 pour « Disk Image Dive » : pensez à vérifier les en-têtes / la structure des données.', 10, 6),
(8, 'Indice 2 pour « Disk Image Dive » : pensez à vérifier les en-têtes / la structure des données.', 20, 6),
(9, 'Indice 1 pour « API REST en folie » : pensez à vérifier les en-têtes / la structure des données.', 10, 7),
(10, 'Indice 2 pour « API REST en folie » : pensez à vérifier les en-têtes / la structure des données.', 20, 7),
(11, 'Indice 1 pour « JWT Forgery » : pensez à vérifier les en-têtes / la structure des données.', 20, 8),
(12, 'Indice 2 pour « JWT Forgery » : pensez à vérifier les en-têtes / la structure des données.', 40, 8),
(13, 'Indice 1 pour « Padding Oracle » : pensez à vérifier les en-têtes / la structure des données.', 20, 9),
(14, 'Indice 2 pour « Padding Oracle » : pensez à vérifier les en-têtes / la structure des données.', 40, 9),
(15, 'Indice 1 pour « Strings et au-delà » : pensez à vérifier les en-têtes / la structure des données.', 10, 10),
(16, 'Indice 2 pour « Strings et au-delà » : pensez à vérifier les en-têtes / la structure des données.', 20, 10),
(17, 'Indice 1 pour « Buffer Overflow Basique » : pensez à vérifier les en-têtes / la structure des données.', 10, 11),
(18, 'Indice 2 pour « Buffer Overflow Basique » : pensez à vérifier les en-têtes / la structure des données.', 20, 11),
(19, 'Indice 1 pour « Format String Fury » : pensez à vérifier les en-têtes / la structure des données.', 20, 12),
(20, 'Indice 2 pour « Format String Fury » : pensez à vérifier les en-têtes / la structure des données.', 40, 12);

-- 10. INSCRIPTION (id_inscription, id_equipe, id_evenement, date_inscription)
INSERT INTO INSCRIPTION (id_inscription, id_equipe, id_evenement, date_inscription) VALUES
(1, 1, 1, '2026-09-20 10:00:00'),
(2, 1, 2, '2026-12-01 11:00:00'),
(3, 2, 1, '2026-09-22 09:15:00'),
(4, 3, 1, '2026-09-25 16:00:00'),
(5, 2, 2, '2026-12-02 09:45:00'),
(6, 4, 2, '2026-12-03 18:20:00');

-- 11. DISQUALIFICATION
INSERT INTO DISQUALIFICATION (id_disqualification, date_disqualification, motif, id_inscription) VALUES
(1, '2026-10-05 15:00:00', 'Partage de flag entre équipes concurrentes constaté par un organisateur.', 4);
-- 12. SOUMISSION (uniquement couples joueur/épreuve éligibles, cf. trigger trg_soumission_eligibilite)
INSERT INTO SOUMISSION (id_soumission, date_heure, flag_propose, resultat, id_joueur, id_epreuve) VALUES
(1, '2026-10-09 12:42:00', 'CTF{bravo_1_6}', 1, 6, 1),
(2, '2026-10-06 17:46:00', 'CTF{bravo_2_6}', 1, 6, 2),
(3, '2026-10-10 13:59:00', 'CTF{essai_3}', 0, 6, 3),
(4, '2026-10-12 12:43:00', 'CTF{bravo_3_6}', 1, 6, 3),
(5, '2026-10-04 14:25:00', 'CTF{bravo_4_6}', 1, 6, 4),
(6, '2026-10-13 20:20:00', 'CTF{essai_6}', 0, 6, 5),
(7, '2026-10-10 19:29:00', 'CTF{essai_7}', 0, 6, 6),
(8, '2026-10-06 12:47:00', 'CTF{bravo_6_6}', 1, 6, 6),
(9, '2026-12-10 18:25:00', 'CTF{essai_9}', 0, 6, 7),
(10, '2026-12-05 09:55:00', 'CTF{bravo_8_6}', 1, 6, 8),
(11, '2026-12-10 18:04:00', 'CTF{essai_11}', 0, 6, 9),
(12, '2026-12-12 13:35:00', 'CTF{essai_12}', 0, 6, 10),
(13, '2026-12-04 19:46:00', 'CTF{essai_13}', 0, 6, 10),
(14, '2026-12-09 10:18:00', 'CTF{essai_14}', 0, 6, 11),
(15, '2026-12-04 20:56:00', 'CTF{essai_15}', 0, 6, 12),
(16, '2026-12-12 11:32:00', 'CTF{essai_16}', 0, 6, 12),
(17, '2026-10-06 17:49:00', 'CTF{bravo_3_7}', 1, 7, 3),
(18, '2026-10-04 10:59:00', 'CTF{essai_18}', 0, 7, 6),
(19, '2026-10-08 12:03:00', 'CTF{bravo_6_7}', 1, 7, 6),
(20, '2026-12-11 10:48:00', 'CTF{bravo_7_7}', 1, 7, 7),
(21, '2026-12-11 17:10:00', 'CTF{bravo_8_7}', 1, 7, 8),
(22, '2026-12-07 17:48:00', 'CTF{essai_22}', 0, 7, 9),
(23, '2026-12-07 20:19:00', 'CTF{essai_23}', 0, 7, 9),
(24, '2026-12-12 16:07:00', 'CTF{bravo_10_7}', 1, 7, 10),
(25, '2026-12-13 17:14:00', 'CTF{bravo_11_7}', 1, 7, 11),
(26, '2026-12-14 09:14:00', 'CTF{bravo_12_7}', 1, 7, 12),
(27, '2026-10-05 17:15:00', 'CTF{essai_27}', 0, 8, 1),
(28, '2026-10-07 17:08:00', 'CTF{essai_28}', 0, 8, 2),
(29, '2026-10-13 18:30:00', 'CTF{essai_29}', 0, 8, 2),
(30, '2026-10-10 12:06:00', 'CTF{essai_30}', 0, 8, 3),
(31, '2026-10-10 14:27:00', 'CTF{bravo_3_8}', 1, 8, 3),
(32, '2026-10-14 10:03:00', 'CTF{essai_32}', 0, 8, 4),
(33, '2026-10-05 12:12:00', 'CTF{essai_33}', 0, 8, 5),
(34, '2026-10-06 15:11:00', 'CTF{essai_34}', 0, 8, 6),
(35, '2026-10-07 10:28:00', 'CTF{bravo_6_8}', 1, 8, 6),
(36, '2026-12-07 11:26:00', 'CTF{essai_36}', 0, 8, 9),
(37, '2026-12-04 11:24:00', 'CTF{essai_37}', 0, 8, 10),
(38, '2026-12-08 16:18:00', 'CTF{essai_38}', 0, 8, 11),
(39, '2026-12-12 19:45:00', 'CTF{bravo_11_8}', 1, 8, 11),
(40, '2026-12-04 18:47:00', 'CTF{bravo_12_8}', 1, 8, 12),
(41, '2026-10-13 16:32:00', 'CTF{bravo_1_9}', 1, 9, 1),
(42, '2026-10-05 11:04:00', 'CTF{essai_42}', 0, 9, 3),
(43, '2026-10-13 12:37:00', 'CTF{bravo_4_9}', 1, 9, 4),
(44, '2026-10-13 18:33:00', 'CTF{bravo_5_9}', 1, 9, 5),
(45, '2026-10-09 12:16:00', 'CTF{bravo_6_9}', 1, 9, 6),
(46, '2026-12-05 09:29:00', 'CTF{bravo_7_9}', 1, 9, 7),
(47, '2026-12-07 17:16:00', 'CTF{bravo_8_9}', 1, 9, 8),
(48, '2026-12-07 14:18:00', 'CTF{essai_48}', 0, 9, 9),
(49, '2026-12-14 17:00:00', 'CTF{bravo_10_9}', 1, 9, 10),
(50, '2026-12-05 11:16:00', 'CTF{essai_50}', 0, 9, 11),
(51, '2026-12-06 13:18:00', 'CTF{essai_51}', 0, 9, 12),
(52, '2026-10-14 13:32:00', 'CTF{bravo_1_10}', 1, 10, 1),
(53, '2026-10-10 13:02:00', 'CTF{bravo_2_10}', 1, 10, 2),
(54, '2026-10-08 11:47:00', 'CTF{bravo_3_10}', 1, 10, 3),
(55, '2026-10-12 09:07:00', 'CTF{essai_55}', 0, 10, 4),
(56, '2026-10-06 17:02:00', 'CTF{bravo_4_10}', 1, 10, 4),
(57, '2026-10-04 13:23:00', 'CTF{bravo_6_10}', 1, 10, 6),
(58, '2026-12-09 17:56:00', 'CTF{essai_58}', 0, 10, 11),
(59, '2026-10-06 15:01:00', 'CTF{essai_59}', 0, 11, 4),
(60, '2026-10-10 19:55:00', 'CTF{essai_60}', 0, 11, 5),
(61, '2026-12-05 15:55:00', 'CTF{essai_61}', 0, 11, 7),
(62, '2026-12-07 12:52:00', 'CTF{essai_62}', 0, 11, 8),
(63, '2026-12-09 13:52:00', 'CTF{essai_63}', 0, 11, 8),
(64, '2026-12-10 14:17:00', 'CTF{essai_64}', 0, 11, 10),
(65, '2026-12-14 17:21:00', 'CTF{essai_65}', 0, 15, 7),
(66, '2026-12-05 13:11:00', 'CTF{essai_66}', 0, 15, 7),
(67, '2026-12-13 15:22:00', 'CTF{bravo_8_15}', 1, 15, 8),
(68, '2026-12-13 12:16:00', 'CTF{bravo_10_15}', 1, 15, 10),
(69, '2026-12-04 17:59:00', 'CTF{essai_69}', 0, 15, 11),
(70, '2026-12-14 20:47:00', 'CTF{essai_70}', 0, 15, 11),
(71, '2026-12-05 19:58:00', 'CTF{essai_71}', 0, 16, 7),
(72, '2026-12-09 19:54:00', 'CTF{bravo_7_16}', 1, 16, 7),
(73, '2026-12-14 15:20:00', 'CTF{bravo_8_16}', 1, 16, 8),
(74, '2026-12-07 15:42:00', 'CTF{bravo_9_16}', 1, 16, 9),
(75, '2026-12-08 15:35:00', 'CTF{bravo_11_16}', 1, 16, 11),
(76, '2026-12-13 18:41:00', 'CTF{bravo_7_17}', 1, 17, 7),
(77, '2026-12-11 19:13:00', 'CTF{essai_77}', 0, 17, 8),
(78, '2026-12-06 19:05:00', 'CTF{bravo_8_17}', 1, 17, 8),
(79, '2026-12-07 19:19:00', 'CTF{bravo_9_17}', 1, 17, 9),
(80, '2026-12-04 12:30:00', 'CTF{bravo_10_17}', 1, 17, 10),
(81, '2026-12-14 18:12:00', 'CTF{bravo_11_17}', 1, 17, 11),
(82, '2026-12-07 11:41:00', 'CTF{essai_82}', 0, 18, 7),
(83, '2026-12-05 15:14:00', 'CTF{essai_83}', 0, 18, 7),
(84, '2026-12-04 17:15:00', 'CTF{essai_84}', 0, 18, 8),
(85, '2026-12-05 16:08:00', 'CTF{essai_85}', 0, 18, 8),
(86, '2026-12-11 18:52:00', 'CTF{essai_86}', 0, 18, 10),
(87, '2026-12-06 20:55:00', 'CTF{essai_87}', 0, 18, 12),
(88, '2026-12-08 12:53:00', 'CTF{bravo_12_18}', 1, 18, 12);

-- 13. DEBLOQUE (une équipe débloque un indice d'une épreuve de l'événement où elle est inscrite, non disqualifiée)
INSERT INTO DEBLOQUE (id_equipe, id_indice, date_deblocage) VALUES
(1, 6, '2026-10-08 12:17:00'),
(1, 9, '2026-12-06 12:24:00'),
(1, 12, '2026-12-10 14:34:00'),
(1, 14, '2026-12-10 15:57:00'),
(1, 17, '2026-12-13 15:30:00'),
(1, 18, '2026-12-09 13:48:00'),
(2, 20, '2026-12-10 11:55:00'),
(4, 10, '2026-12-10 14:13:00'),
(4, 20, '2026-12-09 12:41:00');

SET FOREIGN_KEY_CHECKS = 1;
