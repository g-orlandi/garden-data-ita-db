-- QUERY DELLE OPERAZIONI

-- OPERAZIONE 1:
INSERT INTO Cliente (email) VALUES ('cliente20@gmail.com');

-- OPERAZIONE 2:
CALL acquisto_biglietto('2024-05-28', NULL, 'cliente20@gmail.com', ('Roma', 'Via Roma', 123), 'Feriale');

-- OPERAZIONE 3:
CALL acquisto_itinerario('2024-03-12', NULL, 'cliente20@gmail.com', 'Giro Valentino')


-- OPERAZIONE 4:
INSERT INTO Spettacolo (titolo, durata, descrizione, curatore, associazione) VALUES ('Canzoni del passato', 120, 'Balla e divertiti ascoltando le più belle canzoni del passato', NULL, 'Associazione1');


-- OPERAZIONE 5:
INSERT INTO Spettacolo (titolo, durata, descrizione, curatore, associazione) 
VALUES ('Canzoni del passato2', 120, 'Balla e divertiti ascoltando le più belle canzoni del passato', 'ABCDEF01A02B123C', NULL);


-- OPERAZIONE 6:
INSERT INTO Evento (parco, data, numero_posti, organizzatore, spettacolo)
VALUES (
    ('Roma', 'Via Roma', 123), 
    '2024-06-03',
    100,
    'ABCDEF01A02B123C',
    'Canzoni del passato'
);


-- OPERAZIONE 7:
SELECT * FROM frequentanti_parco
WHERE (parco = ('Roma', 'Via dei Giardini', 10) AND data_utilizzo = '2024-06-03');


-- OPERAZIONE 8:
SELECT numero_persone from clienti_albergo where (parco = ROW('Genova', 'Via Garibaldi', 258)::locazione AND data = '2024-03-15');


-- OPERAZIONE 9:
SELECT numero_persone from clienti_ristorante where (parco = ROW('Genova', 'Via Garibaldi', 258)::locazione AND data = '2024-03-15');


-- OPERAZIONE 10:
INSERT INTO Valutazione (Data, Modulo, parco, Punteggio, Botanico_Compilatore) VALUES ('2003-06-07', 5, ('Genova', 'Via Garibaldi', 258), 4, 'ASDFGH45I67J890K');


-- OPERAZIONE 11:
INSERT INTO Valutazione (Data, Modulo, parco, Punteggio, Botanico_Compilatore) VALUES ('2003-06-07', 5, ('Genova', 'Via Garibaldi', 258), 4, 'ASDFGH45I67J890K');


-- OPERAZIONE 12:
SELECT numero_articoli FROM team WHERE denominazione = 'team1';


-- OPERAZIONE 13:
Select * from articoli_botanici;

-- OPERAZIONE 14:
select * from curatori_membri
WHERE
associazione = 'associazione1';


-- OPERAZIONE 15:
UPDATE Acquisto
SET data_utilizzo = '2024-06-01'
WHERE Codice = 15;
