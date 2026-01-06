CREATE DATABASE bibliotheque CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bibliotheque;

CREATE TABLE AUTEUR (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL
);

CREATE TABLE OUVRAGE (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titre VARCHAR(255) NOT NULL,
    disponible BOOLEAN DEFAULT TRUE,
    auteur_id INT,
    CONSTRAINT fk_ouvrage_auteur FOREIGN KEY (auteur_id) 
        REFERENCES AUTEUR(id) ON DELETE CASCADE
);

CREATE TABLE ABONNE (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
);

CREATE TABLE EMPRUNT (
    ouvrage_id INT,
    abonne_id INT,
    date_debut DATE NOT NULL,
    date_fin DATE,
    PRIMARY KEY (ouvrage_id, abonne_id, date_debut),
    CONSTRAINT fk_emprunt_ouvrage FOREIGN KEY (ouvrage_id) REFERENCES OUVRAGE(id),
    CONSTRAINT fk_emprunt_abonne FOREIGN KEY (abonne_id) REFERENCES ABONNE(id),
    CONSTRAINT chk_dates CHECK (date_fin IS NULL OR date_fin >= date_debut)
);

SET FOREIGN_KEY_CHECKS = 0;

SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO AUTEUR (nom) VALUES 
('Victor Hugo'),
('Albert Camus'),
('J.K. Rowling'),
('Antoine de Saint-Exupéry');

INSERT INTO OUVRAGE (titre, disponible, auteur_id) VALUES 
('Les Misérables', TRUE, 1),
('L''Étranger', TRUE, 2),
('Harry Potter à l''école des sorciers', TRUE, 3),
('Le Petit Prince', TRUE, 4),
('Notre-Dame de Paris', TRUE, 1);

INSERT IGNORE  INTO abonne (nom, email) VALUES 
('Bob Durand', 'bob83@yahoo.fr'),
('Charlie Lecocq', 'charlie.pro@gmail.com'),
('Diane Royer', 'diane.royer@outlook.com');

INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_debut, date_fin) VALUES 
(1, 1, '2024-12-01', '2024-12-15'), 
(2, 1, '2025-01-05', NULL),         
(3, 2, '2025-01-10', NULL),         
(4, 3, '2024-11-20', '2024-12-05'); 







SELECT titre FROM OUVRAGE WHERE disponible = TRUE;

SELECT nom FROM ABONNE WHERE email LIKE '%@gmail.com';

SELECT * FROM EMPRUNT WHERE date_fin IS NULL;

SELECT ABONNE.nom, OUVRAGE.titre
FROM EMPRUNT
JOIN ABONNE ON EMPRUNT.abonne_id = ABONNE.id
JOIN OUVRAGE ON EMPRUNT.ouvrage_id = OUVRAGE.id;




SELECT abonne_id, COUNT(*) as nb_emprunts 
FROM EMPRUNT GROUP BY abonne_id;

SELECT AUTEUR.nom, COUNT(OUVRAGE.id) AS total_livres
FROM AUTEUR
LEFT JOIN OUVRAGE ON AUTEUR.id = OUVRAGE.auteur_id
GROUP BY AUTEUR.id
ORDER BY total_livres DESC;

SELECT AUTEUR.nom
FROM AUTEUR
JOIN OUVRAGE ON AUTEUR.id = OUVRAGE.auteur_id
GROUP BY AUTEUR.id
HAVING COUNT(OUVRAGE.id) >= 3;



UPDATE OUVRAGE SET disponible = FALSE WHERE id = 1;
select * from ouvrage;

DELETE FROM EMPRUNT WHERE date_fin < '2025-01-01';
select * from emprunt;

UPDATE EMPRUNT SET date_fin = CURDATE() 
WHERE ouvrage_id = 1 AND abonne_id = 2 AND date_fin IS NULL;
select * from emprunt;



START TRANSACTION;

INSERT INTO ABONNE (nom, email) VALUES ('Jean Dupont', 'jean@example.com');
SET @new_user_id = LAST_INSERT_ID();

INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_debut) VALUES (10, @new_user_id, CURDATE());
INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_debut) VALUES (11, @new_user_id, CURDATE());


COMMIT;


alter table ouvrage add column slug varchar(50);
INSERT INTO ouvrage (titre, disponible, auteur_id, slug)
VALUES ('Le Petit Prince', TRUE, 1, 'le-petit-prince') AS nouv
ON DUPLICATE KEY UPDATE
disponible = nouv.disponible;

select * from ouvrage;




DELIMITER //

CREATE PROCEDURE p_creer_emprunt(IN p_ouvrage_id INT, IN p_abonne_id INT)
BEGIN
    DECLARE v_dispo BOOLEAN;

    SELECT disponible INTO v_dispo FROM OUVRAGE WHERE id = p_ouvrage_id;

    IF v_dispo = TRUE THEN
        START TRANSACTION;
            INSERT INTO EMPRUNT (ouvrage_id, abonne_id, date_debut) 
            VALUES (p_ouvrage_id, p_abonne_id, CURDATE());
            
            UPDATE OUVRAGE SET disponible = FALSE WHERE id = p_ouvrage_id;
        COMMIT;
        SELECT 'Emprunt réussi' AS message;
    ELSE
        SELECT 'Erreur : Ouvrage non disponible' AS message;
    END IF;
END //

DELIMITER ;


CALL p_creer_emprunt(2, 1);

SELECT * FROM EMPRUNT;
SELECT titre, disponible FROM OUVRAGE WHERE id = 2;