
--Section 1 : Création de la base et du schéma 

IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'CliniquePlusDB')
BEGIN
    CREATE DATABASE CliniquePlusDB;
END


USE CliniquePlusDB;
 --1.1 creation Schemas
CREATE SCHEMA Clinique;

--Section 2 : Création des tables 
CREATE TABLE Clinique.Specialites(
    NumeroSpecialite INT IDENTITY(1,1) PRIMARY KEY,
    NomSpecialite NVARCHAR(40) NOT NULL, 
    Nombreconsultation BIGINT
);


CREATE TABLE Clinique.Medecins(
    NumeroMedecin INT IDENTITY(1,1) PRIMARY KEY,
    Nom NVARCHAR(20) NOT NULL,
    Prenom NVARCHAR(40) NOT NULL,
    DateNaissance DATE,
    Age AS DATEDIFF(YEAR, DateNaissance, GETDATE()),
    Sexe CHAR(1) CHECK (Sexe IN ('M','F')) DEFAULT 'M',
    Telephone VARCHAR(20),
    Email VARCHAR(40) UNIQUE NOT NULL CHECK (Email NOT LIKE '% %' AND Email LIKE '%_@_%._%'),
    Active BIT,
	NumeroSpecialite INT,
	Adresse Varchar(30),
	Matricules VARCHAR(30) UNIQUE,
    CONSTRAINT FK_Medecins_Specialites
        FOREIGN KEY (NumeroSpecialite)
        REFERENCES Clinique.Specialites(NumeroSpecialite)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);


CREATE TABLE Clinique.Patients(
    NumeroPatient INT IDENTITY(1,1) PRIMARY KEY,
    Nom NVARCHAR(20) NOT NULL,
    Prenom NVARCHAR(40) NOT NULL,
    DateNaissance DATE,
    Age AS DATEDIFF(YEAR, DateNaissance, GETDATE()),
    Sexe CHAR(1) CHECK (Sexe IN ('M','F')) DEFAULT 'M',
    Telephone VARCHAR(20),
    Email VARCHAR(40) UNIQUE NOT NULL CHECK (Email NOT LIKE '% %' AND Email LIKE '%_@_%._%'),
	Adresse NVARCHAR(40),
	DateIncription DATE DEFAULT GETDATE(),
	GroupeSanguin NVARCHAR(10) CHECK(GroupeSanguin In('O+', 'O-', 'AB+', 'AB-', 'A+','A-','B+','B-')),
	Numeros VARCHAR(30) UNIQUE
);

CREATE TABLE Clinique.Consultations(
    NumeroConsultation INT IDENTITY(1,1) PRIMARY KEY,
    NumeroPatient INT,
    NumeroMedecin INT,
    DateConsultation DATE,
    Motif NVARCHAR(MAX),
    Diagnostic NVARCHAR(100),
    Statut NVARCHAR(15) CHECK (Statut IN ('en attente','terminée','annulée')) DEFAULT 'en attente',
	PrixConsultation DECIMAL(10,2) CHECK (PrixConsultation > 0),
	CONSTRAINT FK_Consultations_Patients
        FOREIGN KEY (NumeroPatient)
        REFERENCES Clinique.Patients(NumeroPatient)
		ON DELETE CASCADE
		ON UPDATE CASCADE,
    CONSTRAINT FK_Consultations_Medecins
        FOREIGN KEY (NumeroMedecin)
        REFERENCES Clinique.Medecins(NumeroMedecin)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);


CREATE TABLE Clinique.Medicaments(
    NumeroMedicament INT IDENTITY(1,1) PRIMARY KEY,
	NomCommercial NVARCHAR(50),
    DCI VARCHAR(40) NOT NULL,
    Categorie VARCHAR(100),
    PrixUnitaire DECIMAL(10,2) CHECK (PrixUnitaire > 0),
    Stock INT DEFAULT 0
);

CREATE TABLE Clinique.Prescriptions(
    NumeroPrescription INT IDENTITY(1,1) PRIMARY KEY,
    Dose INT NOT NULL,
    Frequence NVARCHAR(30) NOT NULL,
    Duree NVARCHAR(30) NOT NULL,
    Modalite NVARCHAR(30) NOT NULL,
	Quantite INT,
    DatePrescription DATE DEFAULT GETDATE(),
    NumeroMedicament INT,
    NumeroConsultation INT,
	CONSTRAINT FK_Prescriptions_Medicaments
        FOREIGN KEY (NumeroMedicament)
        REFERENCES Clinique.Medicaments(NumeroMedicament)
		ON DELETE CASCADE
		ON UPDATE CASCADE,
   CONSTRAINT FK_Presciptions_Consultation
        FOREIGN KEY (NumeroConsultation)
        REFERENCES Clinique.Consultations(NumeroConsultation)
		ON DELETE CASCADE
		ON UPDATE CASCADE
		);


CREATE TABLE Clinique.RendezVous(
    NumeroRendezVous INT IDENTITY(1,1) PRIMARY KEY,
    NumeroPatient INT,
    NumeroMedecin INT,
    Note NVARCHAR(MAX),
    DateRDV DATE,
    HeureRDV TIME,
    Statut NVARCHAR(20) CHECK (Statut IN ('Planifier','Confirmer','Annuler','Terminer')),
    CONSTRAINT FK_RendezVous_Patients
        FOREIGN KEY (NumeroPatient)
        REFERENCES Clinique.Patients(NumeroPatient)
		ON DELETE CASCADE
		ON UPDATE CASCADE,
    CONSTRAINT FK_RendezVous_Medecins
        FOREIGN KEY (NumeroMedecin)
        REFERENCES Clinique.Medecins(NumeroMedecin)
		ON DELETE CASCADE
		ON UPDATE CASCADE
);

CREATE TABLE Clinique.Factures(
    NumeroFacture INT IDENTITY(1,1) PRIMARY KEY,
    NumeroPatient INT NOT NULL,
	NumeroConsultation INT NOT NULL,
	MontantBase DECIMAL(10,2),
    DateFacture DATE DEFAULT GETDATE(),
	RemisePourcentage DECIMAL(5,2) DEFAULT 0 CHECK (RemisePourcentage BETWEEN 0 AND 100),
    MontantNet AS (MontantBase - (MontantBase * RemisePourcentage / 100)),
    StatutPaiement VARCHAR(15) CHECK (StatutPaiement IN ('En Attente','Payee','Non Payee','Rembourser','En Retard','')) DEFAULT 'EN Attente',
    Note NVARCHAR(MAX) DEFAULT 'Merci de nous avoir fait confiance',
    CONSTRAINT FK_Factures_Patients
        FOREIGN KEY (NumeroPatient)
        REFERENCES Clinique.Patients(NumeroPatient)
		ON DELETE CASCADE
		ON UPDATE CASCADE	
);


		--Section 3 : Création des index et des vues 
		--3.1 index
-- index non-clustored
 --1. pour la Table Medecins
CREATE NONCLUSTERED INDEX IX_Medecins_Nom_Prenom_Numero
ON Clinique.Medecins (Nom, Prenom, NumeroMedecin, Adresse );

--2. pour la table Patient
CREATE NONCLUSTERED INDEX IX_Patients_Nom_Prenom_Sexe_Adresse
ON Clinique.Patients (Nom, Prenom, Sexe, Adresse);

--3. Pour la table Consultation
CREATE  NONCLUSTERED INDEX IX_Consultations_NumPatient_NumMedecin_Statut_Prix
ON Clinique.Consultations (NumeroPatient, NumeroMedecin, Statut, PrixConsultation);

-- 4. Pour La table Rendez-Vous
CREATE NONCLUSTERED INDEX IX_RendezVous_NumPatient_NumMedcin_DateRDV_Statut
ON Clinique.RendezVous (NumeroPatient, NumeroMedecin, DateRDV, Statut);


-- 5. pour la table Factures
CREATE NONCLUSTERED INDEX IX_Factures_NumPatient_MontantBase_Date_MontantNet_Statut
ON Clinique.Factures (NumeroPatient, MontantBase, DateFacture, MontantNet, StatutPaiement);
			
			-- 3.2 vues
-- 1. Vue_Consultations_Detail
CREATE VIEW Vue_Consultations_Completes
AS
SELECT 
    c.NumeroConsultation,
    p.Nom + ' ' + p.Prenom AS NomCompletPatient,
    m.Nom + ' ' + m.Prenom AS NomCompletMedecin,
    s.NomSpecialite AS Specialite,
    c.DateConsultation,
    c.Motif,
    c.Statut
FROM Clinique.Consultations c
INNER JOIN Clinique.Patients p
    ON c.NumeroPatient = p.NumeroPatient
INNER JOIN Clinique.Medecins m
    ON c.NumeroMedecin = m.NumeroMedecin
INNER JOIN Clinique.Specialites s
    ON m.NumeroSpecialite = s.NumeroSpecialite;

--2. Vue_Factures_Impayees 

CREATE VIEW Vue_Factures_Impayees 
AS 
SELECT
    f.NumeroFacture,
    p.Nom,
    p.Telephone,
    f.MontantNet,
	f.StatutPaiement,
    f.DateFacture
FROM Clinique.Factures f
INNER JOIN Clinique.Patients p 
    ON f.NumeroPatient = p.NumeroPatient
WHERE f.StatutPaiement = 'Non Payee';


			-- Section 4 : Modifications ALTER TABLE 
			-- Ajout de Colonnes
ALTER TABLE Clinique.Consultations
ADD NotesInternes TEXT DEFAULT'Consultations Reusir';


ALTER TABLE Clinique.Medecins
ADD SpecialisationComplementaire NVARCHAR(50) NULL;

ALTER TABLE Clinique.Patients
ADD DerniereMaj DATETIME NULL;

-- Triger permet de mettre la date du derniere modification.
CREATE TRIGGER TR_Patients_Update
	ON Clinique.Patients
AFTER UPDATE
	AS
BEGIN
    SET NOCOUNT ON;
    UPDATE p
    SET DerniereMaj = GETDATE()
    FROM Clinique.Patients p
    INNER JOIN inserted i ON p.NumeroPatient = i.NumeroPatient;
END;

-- Modification DE colonne

-- Supression de l'index
DROP INDEX IX_Patients_Nom_Prenom_Sexe_Adresse
ON Clinique.Patients;

ALTER TABLE Clinique.Patients
ALTER COLUMN Adresse VARCHAR(150) NOT NULL;

-- Ajout de l'index suprime
CREATE NONCLUSTERED INDEX IX_Patients_Nom_Prenom_Sexe_Adresse
ON Clinique.Patients (Nom, Prenom, Sexe, Adresse);

-- Ajour Des Contraint

ALTER TABLE Clinique.Patients
ADD CONSTRAINT CK_PatientDate CHECK(DateNaissance <GETDATE());

-- Supression d'une Colonne
-- Supression D'arbord la Contrainte 
SELECT 
    cc.name AS NomContrainte,
    c.name AS NomColonne,
    t.name AS NomTable
FROM sys.check_constraints cc
INNER JOIN sys.columns c 
    ON cc.parent_object_id = c.object_id 
    AND cc.parent_column_id = c.column_id
INNER JOIN sys.tables t 
    ON t.object_id = c.object_id
WHERE t.name = 'Patients'
  AND c.name = 'GroupeSanguin';

ALTER TABLE Clinique.Patients
DROP CONSTRAINT CK__Patients__Groupe__59063A47;

-- Colonne a Suprimer
ALTER TABLE Clinique.Patients
DROP COLUMN GroupeSanguin;

-- Creation Nouvelle Table

CREATE TABLE  Clinique.AuditConnexions (
	NumeroAudit INT PRIMARY KEY IDENTITY(1,1),
	Utilisateur NVARCHAR(40) NOT NULL,
	DateEtHeure DATETIME DEFAULT GETDATE(),
	TypeAction NVARCHAR(20) CHECK(TypeAction IN( 'Connexion', 'Deconnexion', 'Modification')),
	TableCiblee NVARCHAR(50)
	);


-- Section 5 : Insertions de données 

drop table Clinique.Prescriptions;

INSERT INTO Clinique.Specialites (NomSpecialite, Nombreconsultation )
VALUES  ('Cardiologie', '9000'),
		('Pédiatrie', '500000'),
		('Dermatologie', '10000'),
		('Orthopédie', '70000'),
		('Ophtamologie', '800'),
		('Neurologie', '1000');


INSERT INTO Clinique.Medecins (Nom, Prenom, DateNaissance, Sexe, Telephone, Email, Active,NumeroSpecialite, Adresse, Matricules)
VALUES	('Dupont', 'Jean', '1980-03-15', 'M', '22330912', 'j.dupont@clinique.com',1, 1, '12 Rue Generale Marrion', 'MED-001'),
		('Martin', 'Claire', '1985-07-22', 'F', '33100122', 'c.martin@clinique.com',0, 1, '15 Rue Trois Frere Hugo', 'MED-002'),
		('Lemoine', 'Pierre', '1978-05-12', 'M', '46110000', 'p.lemoine@clinique.com',1, 2, '8 Avenue Catagena', 'MED-003'),
		('Blanc', 'Sophie', '1982-11-30', 'F', '55001211', 's.blanc@clinique.com',1, 2, '10 Boulevard 4 Chemins', 'MED-004'),
		('Moreau', 'Paul', '1975-02-20', 'M', '55001122', 'p.moreau@clinique.com',0, 3, '20 Grand Rue', 'MED-005'),
		('Girard', 'Anne', '1988-09-17', 'F', '46091100', 'a.girard@clinique.com',0, 3, '5  Saint-Louis', 'MED-006'),
		('Roux', 'Marc', '1980-06-25', 'M', '48099090', 'm.roux@clinique.com',0, 4, '30 Rue Saint-Michel', 'MED-007'),
		('Fabre', 'Julie', '1983-12-05', 'F', '46787879', 'j.fabre@clinique.com',1, 4, '25 Avenue Catagena', 'MED-008');


INSERT INTO Clinique.Patients (Nom, Prenom, DateNaissance, Sexe, Telephone, Email, Adresse, DateIncription,  Numeros)
VALUES	('Durand','Lucas','2000-01-10','M','28120090','lucas.durand@exemple.com','30 Rue Saint-Michel',GETDATE(),'PAT-0001-001'),
		('Petit','Emma','1995-03-22','F','46788909','emma.petit@exemple.com','2 Verner 2',GETDATE(),'PAT-0002-002'),
		('Bernard','Noah','1988-07-15','M','33456889','noah.bernard@exemple.com','3 Dexia 4',GETDATE(),'PAT-0003-003'),
		('Robert','CherLine','1992-05-30','F','33456789','chloe.robert@exemple.com','10 Dexia 4',GETDATE(),'PAT-0004-004'),
		('Richard','Louis','1985-12-01','M','46710285','louis.richard@exemple.com','5 Rue Capitale',GETDATE(),'PAT-0005-005'),
		('Thomas','Léa','2001-08-14','F','33901200','lea.thomas@exemple.com','6 Rue Toussaint-Louverture',GETDATE(),'PAT-0006-006'),
		('Henry','Gabriel','1990-11-20','M','22673355','gabriel.henry@exemple.com','7 Carrefour',GETDATE(),'PAT-0007-007'),
		('Noel','Manon','1998-02-28','F','55447788','manon.noel@exemple.com','8 Grand Rue',GETDATE(),'PAT-0008-008'),
		('Michel','Arthur','1975-06-05','M','33445566','arthur.michel@exemple.com','9 Grand Rue ',GETDATE(),'PAT-0009-009'),
		('Garcia','Camille','1987-09-12','F','44667788','camille.garcia@exemple.com','8 Carrefour',GETDATE(),'PAT-0010-010'),
		('David','Hugo','1993-04-18','M','46778899','hugo.david@exemple.com','11 Rue Prospere',GETDATE(),'PAT-0011-011'),
		('Leroy','Julia','1996-12-23','F','56778899','julia.leroy@exemple.com','9 Carrefour',GETDATE(),'PAT-0012-012'),
		('Simon','Ethan','2002-07-07','M','12445566','ethan.simon@exemple.com','13 Rue Faure',GETDATE(),'PAT-0013-013'),
		('Martinez','Sarah','1991-10-16','F','46102834','sarah.martinez@exemple.com','14 Rue Capitale',GETDATE(),'PAT-0014-014'),
		('Gauthier','Lucas','1989-03-09','M','32890989','lucas.gauthier@exemple.com','15 Rue Prospere',GETDATE(),'PAT-0015-015');

		

INSERT INTO Clinique.Consultations (NumeroPatient, NumeroMedecin, DateConsultation, Motif, Diagnostic, Statut, PrixConsultation)
VALUES	(1,1,'2023-02-01','Fièvre et maux de tête','Grippe','terminée',50),
		(1,2,'2025-02-05','Consultation suivi','Aucun problème','terminée',50),
		(2,4,'2022-01-02','Toux persistante','Bronchite','terminée',60),
		(2,3,'2026-02-08','Douleur abdominale','Gastrite','en attente',55),
		(3,3,'2026-02-03','Douleur thoracique','Angine','en attente',70),
		(3,4,'2026-01-10','Rendez-vous préventif','Contrôle','terminée',55),
		(4,4,'2026-02-04','Éruption cutanée','Allergie','annulée',55),
		(4,7,'2026-02-14','Éruption cutanée','Dermatite','terminée',55),
		(5,5,'2020-02-05','Maux de tête','Migraine','terminée',65),
		(5,6,'2026-02-11','Fièvre','Infection','terminée',65),
		(6,6,'2026-02-06','Fatigue','Anémie','en attente',50),
		(6,5,'2026-02-15','Fatigue','Dépression','en attente',50),
		(7,7,'2019-04-07','Vertiges','Problème vestibulaire','terminée',75),
		(7,8,'2026-02-12','Maux de dos','Lombalgie','terminée',70),
		(8,8,'2018-05-08','Douleur abdominale','Gastrite','en attente',60),
		(9,7,'2026-02-17','Contrôle général','Aucun problème','terminée',60),
		(11,3,'2026-02-19','Toux','Bronchite','terminée',55),
		(12,4,'2026-02-20','Douleur thoracique','Angine','terminée',70),
		(13,5,'2026-01-21','Maux de tête','Migraine','en attente',65),
		(14,6,'2024-02-22','Fatigue','Anémie','terminée',50),
		(15,7,'2023-01-23','Contrôle général','Aucun problème','terminée',60);


INSERT INTO Clinique.Medicaments (NomCommercial, DCI, Categorie, PrixUnitaire, Stock)
VALUES
    ('Doliprane', 'Paracetamol', 'Analgesique', 2, 100),
    ('Tylenol', 'Paracetamol', 'Analgesique', 2, 80),
    ('Advil', 'Ibuprofen', 'Analgesique', 3, 70),
    ('Amoxil', 'Amoxicilline', 'Antibiotique', 5, 50),
    ('Zithromax', 'Azithromycine', 'Antibiotique', 6, 40),
    ('Ceftriaxone', 'Ceftriaxone', 'Antibiotique', 10, 35),
    ('Plaquenil', 'Chloroquine', 'Antipaludeen', 4, 30),
    ('Glucophage', 'Metformine', 'Diabete', 7, 25),
    ('Mopral', 'Omeprazole', 'Gastro', 5, 60),
    ('Claritin', 'Loratadine', 'Antiallergique', 3, 70),
    ('Cortancyl', 'Prednisone', 'Corticoide', 8, 15),
    ('Aspirine', 'Aspirine', 'Analgesique', 2, 90),
    ('Ventoline', 'Salbutamol', 'Bronchodilatateur', 4, 50),
    ('Augmentin', 'Amoxicilline/Acide Clavulanique', 'Antibiotique', 6, 45),
    ('Cardensiel', 'Bisoprolol', 'Cardiologie', 5, 40);

	select *from Clinique.Medecins;

INSERT INTO Clinique.Prescriptions (Dose, Frequence, Duree, Modalite, Quantite, NumeroMedicament, NumeroConsultation )
VALUES	(500,'2 fois/j','5 jours','Oral',3,1,33),
		(200,'3 fois/j','7 jours','Oral',4,2,17),
		(250,'1 fois/j','10 jours','Oral',5,3,18),
		(150,'2 fois/j','5 jours','Oral',10,4,19),
		(500,'1 fois/j','3 jours','Oral',7,5,20),
		(1000,'2 fois/j','5 jours','Oral',8,6,21),
		(10,'1 fois/j','7 jours','Oral',7,2,22),
		(20,'1 fois/j','5 jours','Oral',1,8,23),
		(50,'2 fois/j','10 jours','Oral',4,9,24),
		(500,'3 fois/j','7 jours','Oral',2,10,25),
		(250,'2 fois/j','5 jours','Oral',6,1,26),
		(200,'1 fois/j','3 jours','Oral',6,2,27),
		(150,'2 fois/j','7 jours','Oral',8,3,34),
		(500,'1 fois/j','5 jours','Oral',8,4,35),
		(100,'2 fois/j','5 jours','Oral',9,5,36);

INSERT INTO Clinique.RendezVous (NumeroPatient, NumeroMedecin, Note, DateRDV, HeureRDV, Statut)
VALUES
(1,6,'Rendez-vous de suivi','2026-03-05','09:00','Planifier'),
(2,8,'Premier rendez-vous','2026-03-06','10:00','Confirmer'),
(3,3,'Consultation enfant','2026-03-07','11:00','Annuler'),
(4,4,'Contrôle régulier','2026-03-08','14:00','Terminer'),
(5,5,'Rendez-vous vaccination','2026-03-09','15:00','Planifier'),
(6,6,'Suivi patient','2026-03-10','09:30','Confirmer'),
(7,7,'Consultation spéciale','2026-03-11','10:30','Terminer'),
(8,8,'Consultation préventive','2026-03-12','11:30','Annuler');


INSERT INTO Clinique.Factures (NumeroPatient, NumeroConsultation, MontantBase, RemisePourcentage, StatutPaiement)
VALUES
(2,2,600,0,'Payee'),
(2,3,300,10,'Non Payee'),
(3,5,700,5,'Payee'),
(4,4,550,15,'Payee'),
(5,6,650,0,'Non Payee'),
(6,7,500,5,'Payee'),
(7,8,75,2,'Payee'),
(8,16,600,20,'Non Payee'),
(1,9,50,3,'Payee'),
(3,10,56,10,'Non Payee'),
(5,11,65,0,'Payee'),
(7,12,70,5,'Non Payee'),
(1,13,2500,2,'Payee'),
(3,14,4000,10,'Payee');




 -- Section 6 : Requêtes SELECT (numérotées 4.1 à 5.8) 

-- PARTIE 4 — DML — SELECT, Fonctions, Agrégations

-- Requête 4.1 — Médecins actifs avec leur spécialité 
SELECT 
	m.Matricules,
	m.Nom +' '+ m.Prenom AS NomComplet,
	m.Email,
	s.NomSpecialite
FROM Clinique.Medecins m
INNER JOIN Clinique.Specialites s
	ON m.NumeroSpecialite = s.NumeroSpecialite
ORDER BY
	s.NomSpecialite, m.Nom ASC;

-- Requête 4.2 — Patients avec leur âge calculé 

SELECT 
	p.Numeros,
	p.Nom +' '+ p.Prenom AS NomComplet,
	p.DateNaissance,
	DATEDIFF(YEAR, p.DateNaissance, GETDATE()) AS AgePatient
FROM Clinique.Patients p
WHERE p.DateNaissance >'1990-12-31'
ORDER BY 
	age ASC;
	
-- Requête 4.3 — Consultations terminées avec date formatée 

SELECT 
	c.NumeroConsultation,
	c.Motif,
	c.Statut,
	FORMAT(c.DateConsultation, 'dd/MM/yyyy') AS DateConsultation
FROM Clinique.Consultations c
WHERE c.Statut= 'terminée' AND YEAR (c.DateConsultation)=2024
ORDER BY  
	c.DateConsultation DESC;

--Requête 4.4 — Top 5 des médicaments les plus chers 
	
SELECT TOP 5 WITH TIES
	m.DCI,
	m.Categorie,
	m.PrixUnitaire
FROM 
	Clinique.Medicaments m
ORDER BY m.PrixUnitaire DESC;

--4.2 — Agrégations et GROUP BY 
	--Requête 4.5 — Nombre de consultations par médecin 

SELECT 
    m.NumeroMedecin,
    m.nom + ' ' + m.prenom AS nomcomplet,
	s.NomSpecialite,
    COUNT(c.NumeroConsultation) AS total_consultations,
    SUM(CASE 
            WHEN c.Statut = 'terminée' THEN 1 
            ELSE 0 
        END) AS ConsultationsTerminees
FROM Clinique.Medecins m
INNER JOIN Clinique.Specialites s
    ON m.NumeroSpecialite = s.NumeroSpecialite
LEFT JOIN Clinique.Consultations c 
    ON m.NumeroMedecin = c.NumeroMedecin
GROUP BY 
    m.NumeroMedecin,
    m.nom,
    m.prenom,
	s.NomSpecialite
ORDER BY total_consultations DESC;

 select *from clinique.Specialites;

--Requête 4.6 — Chiffre d'affaires par spécialité

SELECT 
    s.NomSpecialite AS Specialite,
    COUNT(f.NumeroFacture) AS NombreFacturesPayees,
    ROUND(SUM(f.MontantNet), 2) AS ChiffreAffairesTotal
FROM Clinique.Specialites s

INNER JOIN Clinique.Medecins m
    ON s.NumeroSpecialite = m.NumeroSpecialite

INNER JOIN Clinique.Consultations c
    ON m.NumeroMedecin = c.NumeroMedecin

INNER JOIN Clinique.Factures f
    ON c.NumeroConsultation = f.NumeroConsultation

WHERE f.StatutPaiement = 'Payee'

GROUP BY s.NomSpecialite

HAVING SUM(f.MontantNet) > 2000

ORDER BY ChiffreAffairesTotal DESC;

	select *from Clinique.Factures;


--Requête 4.7 — Statistiques patients par sexe
SELECT 
    Sexe,
    COUNT(*) AS NombrePatients,
    ROUND(AVG(CAST(DATEDIFF(YEAR, DateNaissance, GETDATE()) AS FLOAT)), 1) AS MoyenneAge,
    MAX(DateNaissance) AS DateNaissancePlusJeune,
    MIN(DateNaissance) AS DateNaissancePlusAge
FROM Clinique.Patients
GROUP BY Sexe;

--Requête 4.8 — Alerte stock médicaments 
SELECT 
    DCI,
    Categorie,
    COALESCE(Stock, 0) AS Stock,
    CASE 
        WHEN COALESCE(Stock, 0) < 20 THEN 'CRITIQUE'
        ELSE 'FAIBLE'
    END AS NiveauAlerte
FROM Clinique.Medicaments
WHERE COALESCE(Stock, 0) <= 50
ORDER BY COALESCE(Stock, 0) ASC;
	
-- Requête 4.9 — Rapport mensuel 2024 

SELECT
	c.NumeroConsultation AS ID,
    FORMAT(c.DateConsultation, '%Y-%m') AS Mois,
    COUNT(*) AS TotalConsultations,
    SUM(CASE WHEN c.Statut = 'terminée' THEN 1 ELSE 0 END) AS ConsultationsTerminees,
    ROUND(
        SUM(CASE WHEN c.statut = 'terminée' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        1) AS taux_realisation
FROM Clinique.Consultations c
WHERE YEAR(DateConsultation) = 2024
GROUP BY 
	c.NumeroConsultation,
	FORMAT(c.DateConsultation, '%Y-%m')
ORDER BY Mois;

 
-- PARTIE 5 — DML — Jointures & APPLY 

		--5.1 — INNER JOIN 
			--Requête 5.1 — Détail complet des prescriptions 

SELECT
	pr.NumeroPrescription,
    c.DateConsultation,
    p.Nom + ' ' + p.Prenom AS NomCompletPatient,
    m.Nom + ' ' + m.Prenom AS NomCompletMedecin,
    md.NomCommercial,
    pr.Dose,
    pr.Frequence AS Posologie,
    pr.Duree,
    pr.Quantite
FROM Clinique.Prescriptions pr

INNER JOIN Clinique.Consultations c
    ON pr.NumeroConsultation = c.NumeroConsultation

INNER JOIN Clinique.Patients p
    ON c.NumeroPatient = p.NumeroPatient
INNER JOIN Clinique.Medecins m
    ON c.NumeroMedecin = m.NumeroMedecin
INNER JOIN Clinique.Medicaments md
    ON pr.NumeroMedicament = md.NumeroMedicament
ORDER BY 
    c.DateConsultation DESC;


--Requête 5.2 — Factures payées avec détail 
SELECT 
    f.NumeroFacture,
    f.DateFacture,
    p.Nom + ' ' + p.Prenom AS NomPatient,
    ISNULL(m.Nom + ' ' + m.Prenom, 'Médecin inconnu') AS NomMedecin,
    f.MontantBase,
    f.RemisePourcentage,
    f.MontantNet,
	f.StatutPaiement
FROM Clinique.Factures f
LEFT JOIN Clinique.Consultations c
    ON f.NumeroConsultation = c.NumeroConsultation
LEFT JOIN Clinique.Medecins m
    ON c.NumeroMedecin = m.NumeroMedecin
LEFT JOIN Clinique.Patients p
    ON f.NumeroPatient = p.NumeroPatient
WHERE f.StatutPaiement = 'Payee'
ORDER BY f.DateFacture DESC;

		--5.2 — LEFT JOIN 
-- Requête 5.3 — Patients sans aucune consultation 
SELECT 
    p.Numeros,
    CONCAT(p.Nom, ' ', p.Prenom) AS NomComplet,
    p.DateIncription
FROM Clinique.Patients p
LEFT JOIN Clinique.Consultations c
    ON p.NumeroPatient = c.NumeroPatient
WHERE c.NumeroConsultation IS NULL
ORDER BY p.DateIncription;

-- Requête 5.4 — Revenus par médecin (avec zéros) 

SELECT 
    m.Nom AS NomMedecin,
    s.NomSpecialite AS Specialite,
    ISNULL(SUM(f.MontantNet), 0) AS TotalFacturesPayees
FROM Clinique.Medecins m
INNER JOIN Clinique.Specialites s
    ON m.NumeroMedecin = s.NumeroSpecialite
LEFT JOIN Clinique.Consultations c
    ON m.NumeroMedecin = c.NumeroMedecin
LEFT JOIN Clinique.Factures f
    ON c.NumeroConsultation = f.NumeroConsultation
    AND f.StatutPaiement = 'Payee'
WHERE m.Active = 1  
GROUP BY m.Nom, s.NomSpecialite
ORDER BY m.Nom;

--Requête 5.5 — Inventaire spécialités et médecins 

SELECT 
    COALESCE(s.NomSpecialite, 'Spécialité non renseignée') AS LibelleSpecialite,
    COALESCE(m.Nom, 'Aucun médecin') AS NomMedecin
FROM Clinique.Specialites s
FULL OUTER JOIN Clinique.Medecins m
    ON s.NumeroSpecialite = m.NumeroSpecialite
ORDER BY s.NomSpecialite, NomMedecin;

-- 5.4 — Auto-jointure 
--Requête 5.6 — Patients ayant consulté plusieurs médecins différents 

SELECT 
	p.Nom,
	p.NumeroPatient,
	COUNT(DISTINCT Numeromedecin) AS NombreMedcins
FROM Clinique.Consultations c
INNER JOIN Clinique.Patients p
	ON c.NumeroPatient = p.NumeroPatient
GROUP BY
	p.Nom,
	p.NumeroPatient
HAVING COUNT(DISTINCT NumeroMedecin) >=2
ORDER BY p.Nom;

--5.5 — OUTER APPLY 

--Requête 5.7 — Dernière consultation par patient 
SELECT 
    p.Nom AS NomPatient,
    cDerniere.DateConsultation,
    cDerniere.Motif,
    m.Nom AS NomMedecin
FROM Clinique.Patients p
OUTER APPLY (
    SELECT TOP 1 c.DateConsultation, c.Motif, c.NumeroMedecin
    FROM Clinique.Consultations c
    WHERE c.NumeroPatient = p.NumeroPatient
    ORDER BY c.DateConsultation DESC
) AS cDerniere
LEFT JOIN Clinique.Medecins m
    ON cDerniere.NumeroMedecin = m.NumeroMedecin
ORDER BY p.Nom;

--Requête 5.8 — Consultations avec leurs prescriptions (CROSS APPLY)

SELECT 
    c.DateConsultation,
    p.Nom AS NomPatient,
    m.NomCommercial
FROM Clinique.Consultations c
INNER JOIN Clinique.Patients p
    ON c.NumeroPatient = p.NumeroPatient
CROSS APPLY (
    SELECT m.NomCommercial
    FROM Clinique.Prescriptions pr
    INNER JOIN Clinique.Medicaments m
        ON pr.NumeroMedicament = m.NumeroMedicament
    WHERE pr.NumeroConsultation = c.NumeroConsultation
) AS m
WHERE c.Statut = 'terminée'
ORDER BY p.NumeroPatient,DateConsultation, p.Nom, m.NomCommercial;



