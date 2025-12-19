-- Domini
CREATE DOMAIN numero_telefono AS TEXT
    CHECK (VALUE ~ '^[0-9]{10}$');

CREATE DOMAIN indirizzo_email AS TEXT
    CHECK (VALUE ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');

CREATE DOMAIN codice_fiscale AS VARCHAR(16)
  CHECK (VALUE ~ '^[A-Z]{6}[0-9]{2}[A-Z][0-9]{2}[A-Z][0-9]{3}[A-Z]$');

-- Type
CREATE TYPE locazione AS (
	citta varchar(50),
	via varchar(50),
	numero int
);

CREATE TYPE giornata AS ENUM ('Feriale', 'Festivo', 'Festività');

CREATE TYPE tipo AS ENUM ('Ingresso', 'Albergo', 'Ristorante');

CREATE TYPE tipo_ingresso AS ENUM ('Ridotto', 'Intero', 'Gruppo');

-- Tabelle
create table Parco(
	locazione locazione,
	nome varchar(30),
	primary key(locazione)
);


create table Curatore(
	cf codice_fiscale primary key,
	nome varchar(50),
	cognome varchar(50),
	data_nascita date
);


create table DatiLavorativi(
	curatore codice_fiscale primary key,
	password varchar(50) NOT NULL,
	numero_telefono numero_telefono,
	email indirizzo_email,
	foreign key (curatore) references Curatore ON DELETE CASCADE ON UPDATE CASCADE	
);


create table Associazione(
	denominazione varchar(30) primary key,
	data_fondazione date,
	settore_attivita varchar(30),
	leader codice_fiscale not null,
	foreign key(leader) references Curatore on delete no action on update cascade
);


create table MembroAssociazione(
	associazione varchar(30),
	curatore codice_fiscale,
	primary key(curatore, associazione),
	foreign key(associazione) references Associazione ON DELETE CASCADE ON UPDATE CASCADE,
	foreign key(curatore) references Curatore ON DELETE CASCADE ON UPDATE CASCADE
);


create table Spettacolo(
	titolo varchar(30) primary key,
	durata int check(durata > 0),
	descrizione text,
	curatore codice_fiscale,
	associazione varchar(30),
	foreign key(curatore) references Curatore ON UPDATE CASCADE ON DELETE NO ACTION,
foreign key(associazione) references Associazione ON UPDATE CASCADE ON DELETE NO ACTION,
CHECK( (curatore IS NOT NULL AND associazione IS NULL) OR (curatore IS NULL AND associazione IS NOT NULL))
);


create table Evento(
	parco locazione not null,
	data date,
	numero_posti int check(numero_posti > 0),
	organizzatore codice_fiscale not null,
	spettacolo varchar(30) not null,
	primary key(parco, data),
	foreign key(parco) references Parco(locazione) ON DELETE NO ACTION ON UPDATE CASCADE,
 	foreign key(organizzatore) references Curatore ON DELETE NO ACTION ON UPDATE CASCADE, 
	foreign key(spettacolo) references Spettacolo ON DELETE CASCADE ON UPDATE CASCADE
);


create table Botanico(
	cf codice_fiscale primary key,
	nome varchar(50),
	cognome varchar(50),
	data_nascita date,
	email indirizzo_email,
	numero_telefono numero_telefono,
	password varchar(50) NOT NULL
);


create table Autorizzato(
	botanico codice_fiscale primary key,
	foreign key (botanico) references Botanico ON DELETE CASCADE ON UPDATE CASCADE
);


create table Team(
	denominazione varchar(30) primary key,
	categoria varchar(30),
	anno_fondazione int check(anno_fondazione > 0 and anno_fondazione < 2040),
	numero_articoli int check(numero_articoli > 0)
);


create table Articolo(
	titolo varchar(30) primary key,
	data date,
	contenuto text,
	categoria varchar(30),
	botanico codice_fiscale not null,
	parco locazione DEFAULT NULL,
	foreign key(parco) references Parco(locazione) ON DELETE SET DEFAULT ON UPDATE CASCADE,
	foreign key(botanico) references Botanico ON DELETE NO ACTION ON UPDATE CASCADE
);


create table Commissionato(
	articolo varchar(30),
	team varchar(30),
	primary key(articolo, team),
	foreign key(articolo) references Articolo ON DELETE CASCADE ON UPDATE CASCADE,
	foreign key(team) references Team ON DELETE CASCADE ON UPDATE CASCADE
);


create table Appartenenza(
	botanico codice_fiscale not null,
	inizio date,
	fine date,
	team varchar(30) not null,
	primary key(botanico, inizio),
	foreign key (botanico) references Botanico ON DELETE CASCADE ON UPDATE CASCADE,
	foreign key (team) references Team ON DELETE CASCADE ON UPDATE CASCADE
);


create table Modulo(
	id serial primary key,
	descrizione text,
	botanico_realizzatore codice_fiscale not null,
	foreign key(botanico_realizzatore) references Autorizzato ON DELETE NO ACTION ON UPDATE CASCADE
);


create table Valutazione(
	data date,
	modulo int not null,
	punteggio int check (punteggio > 0 and punteggio < 6),
	botanico_compilatore codice_fiscale not null,
	parco locazione not null,
	foreign key(parco) references Parco(locazione) ON DELETE CASCADE ON UPDATE CASCADE,
	foreign key(modulo) references Modulo ON DELETE NO ACTION ON UPDATE CASCADE,
	foreign key(botanico_compilatore) references Botanico ON DELETE NO ACTION ON UPDATE CASCADE,
	primary key(data, modulo, parco)
);


create table Cliente(
	email indirizzo_email primary key
);


create table Autenticato(
	cliente indirizzo_email primary key,
	cf codice_fiscale,
	nome varchar(50),
	cognome varchar(50),
	data_nascita date,
	password varchar(50) NOT NULL,
	foreign key(cliente) references Cliente ON UPDATE CASCADE ON DELETE CASCADE
);


create table TariffaBiglietto(
	parco locazione not null,
	giornata giornata,
	prezzo double precision check (prezzo > 0),
	tipo tipo,
	gestore codice_fiscale not null,
	primary key(parco, giornata),
	foreign key (gestore) references Curatore ON DELETE NO ACTION ON UPDATE CASCADE,
	foreign key(parco) references Parco (locazione) ON DELETE CASCADE ON UPDATE CASCADE
);


create table Gestione(
	curatore codice_fiscale not null,
	inizio date,
	fine date,
	parco locazione not null,
	foreign key(parco) references Parco (locazione) ON DELETE CASCADE ON UPDATE CASCADE,
	foreign key(curatore) references Curatore ON DELETE CASCADE ON UPDATE CASCADE,
	primary key(curatore, inizio)
);


create table Ingresso(
	parco locazione not null,
	giornata giornata not null,
	tipo tipo_ingresso,
	primary key(parco, giornata, tipo),
	sconto int,
	foreign key(parco, giornata) references TariffaBiglietto ON DELETE CASCADE ON UPDATE CASCADE
);


create table Itinerario(
	nome varchar(30) primary key,
	sconto int,
	costo_totale int,
	associazione_organizzatrice varchar(30) not null,
	foreign key (associazione_organizzatrice) references Associazione ON DELETE NO ACTION ON UPDATE CASCADE
);


create table Acquisto(
	codice serial primary key,
	cliente indirizzo_email,
	data date not null,
	data_utilizzo date,
	foreign key (cliente) references Cliente(email),
	check (data_utilizzo >= data OR data_utilizzo IS NULL)
);


create table AcquistoItinerario(
	itinerario varchar(30),
	foreign key (itinerario) references Itinerario ON DELETE CASCADE ON UPDATE CASCADE,
	acquisto int unique,
	foreign key(acquisto) references Acquisto ON DELETE CASCADE ON UPDATE CASCADE,
	primary key(itinerario, acquisto)
);


create table AcquistoBiglietto(
	acquisto int unique,
	foreign key(acquisto) references Acquisto  ON DELETE CASCADE ON UPDATE CASCADE,
	parco locazione,
	giornata giornata,
	foreign key(parco, giornata) references TariffaBiglietto  ON DELETE CASCADE ON UPDATE CASCADE,
	primary key(acquisto, parco, giornata)
);


create table BigliettoParteDiItinerario(
	parco locazione,
	giornata giornata,
	foreign key(parco, giornata) references TariffaBiglietto  ON DELETE CASCADE ON UPDATE CASCADE,
	itinerario varchar(30),
	foreign key(itinerario) references Itinerario  ON DELETE CASCADE ON UPDATE CASCADE,
	primary key(itinerario, parco, giornata)
);


create table AcquistoParco(
	acquisto int,
	foreign key(acquisto) references Acquisto  ON DELETE CASCADE ON UPDATE CASCADE,
	parco locazione,
	data_utilizzo date,
	foreign key(parco) references Parco (locazione)  ON DELETE CASCADE ON UPDATE CASCADE,
	primary key(parco, acquisto)

);

-- Trigger e procedure

-- Funzione che inserisce un nuovo acquisto con il biglietto o itinerario giusto, ricordati che ci sono altre cose che vanno passate. RV1

create procedure acquisto_biglietto(data date, data_utilizzo date, cliente indirizzo_email, parco locazione, giornata giornata) as
$$
DECLARE
    acquisto_codice INTEGER;
BEGIN
	insert into Acquisto (cliente, data, data_utilizzo) values (cliente, data, data_utilizzo) returning codice into acquisto_codice;
	insert into AcquistoBiglietto (acquisto, parco, giornata) values (acquisto_codice, parco, giornata);

END;
$$ LANGUAGE plpgsql;

create procedure acquisto_itinerario(data date, data_utilizzo date, cliente indirizzo_email, itinerario varchar(30)) as
$$
DECLARE
    acquisto_codice INTEGER;
BEGIN
	insert into Acquisto (cliente, data, data_utilizzo) values (cliente, data, data_utilizzo) returning codice into acquisto_codice;
	insert into AcquistoItinerario (itinerario, acquisto) values (itinerario, acquisto_codice);

END;
$$ LANGUAGE plpgsql;



-- trigger + procedura per inserire contemporaneamente leader in membro RV2
CREATE FUNCTION inserimento_associazione() 
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO MembroAssociazione (associazione, curatore) VALUES (NEW.denominazione, NEW.leader);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER gestione_inserimento_associazione
AFTER INSERT ON associazione
FOR EACH ROW
EXECUTE FUNCTION inserimento_associazione();


-- RV9 Trigger che controlla che la fk team su articolo corrisponda ad un team a cui il botanico che ha realizzato l’articolo appartiene 
CREATE FUNCTION COMMISSIONAMENTO_ARTICOLI() RETURNS TRIGGER AS $$
DECLARE
    team_list VARCHAR[]; -- Dichiarazione di un array per memorizzare i team restituiti dalla query
    team_count INT; -- Dichiarazione di una variabile per contare il numero di team restituiti
    team_exists BOOLEAN; -- Variabile per indicare se il team esiste nella lista
    bot codice_fiscale;
BEGIN
    -- Utilizza la funzione ARRAY_AGG per memorizzare tutti i team restituiti dalla query nella variabile team_list
    SELECT botanico from articolo where titolo = NEW.articolo into bot;
    SELECT ARRAY_AGG(team) INTO team_list
    FROM appartenenza
    WHERE botanico = bot AND fine IS NULL;

    -- Verifica se il team del nuovo record è presente nella lista dei team restituiti
    team_exists := NEW.team = ANY(team_list);

    -- Se il team non è presente nella lista, genera un'eccezione
    IF NOT team_exists THEN
        RAISE EXCEPTION 'Errore: botanico non appartiene al team';
    END IF;

   RETURN NEW;
END;
$$ LANGUAGE PLPGSQL;


CREATE TRIGGER GESTIONE_COMMISSIONAMENTO_ARTICOLI
BEFORE INSERT ON COMMISSIONATO
FOR EACH ROW
EXECUTE FUNCTION COMMISSIONAMENTO_ARTICOLI();

-- RV 6
CREATE FUNCTION INSERIMENTO_EVENTI()
RETURNS TRIGGER AS $$
BEGIN
    -- Controlla se il curatore organizzatore dell'evento è anche il gestore del parco
    IF NOT EXISTS (
        SELECT 1
        FROM Gestione g
        WHERE g.curatore = NEW.organizzatore AND g.parco = NEW.parco
    ) THEN
        RAISE EXCEPTION 'Errore: Il curatore organizzatore non gestisce il parco specificato';
    END IF;

    -- Controlla se lo spettacolo specificato è preparato dal curatore organizzatore o dall'associazione a cui appartiene
    IF NOT EXISTS (
        SELECT 1
        FROM Spettacolo s
        LEFT JOIN Associazione a ON s.associazione = a.denominazione
        WHERE (s.curatore = NEW.organizzatore OR a.leader = NEW.organizzatore)
        AND s.titolo = NEW.spettacolo
    ) THEN
        RAISE EXCEPTION 'Errore: Lo spettacolo non è preparato dal curatore organizzatore o dall''associazione di cui è membro';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER GESTIONE_INSERIMENTO_EVENTI
BEFORE INSERT ON EVENTO
FOR EACH ROW
EXECUTE FUNCTION INSERIMENTO_EVENTI();


-- RV3 
CREATE OR REPLACE FUNCTION controllo_biglietto()
RETURNS TRIGGER AS $$
BEGIN
    -- Verifica se il curatore gestisce il parco specificato nel biglietto
    IF NOT EXISTS (
        SELECT 1
        FROM Gestione g
        WHERE g.curatore = NEW.gestore
        AND g.parco = NEW.parco
    ) THEN
        RAISE EXCEPTION 'Errore: Il curatore non gestisce il parco specificato nel biglietto';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER verifica_biglietto
BEFORE INSERT ON TariffaBiglietto
FOR EACH ROW
EXECUTE FUNCTION controllo_biglietto();


--trigger + procedura per inserire i record di AcquistoBiglietto in AcquistoParco
CREATE FUNCTION inserimento_acquisto_parco() 
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO AcquistoParco (acquisto, parco, data_utilizzo) VALUES (NEW.acquisto, NEW.parco, NULL);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Creare la funzione del trigger
CREATE FUNCTION aggiornamento_data_utilizzo_fnz() 
RETURNS TRIGGER AS $$
BEGIN
    UPDATE AcquistoParco
    SET data_utilizzo = NEW.data_utilizzo
    WHERE AcquistoParco.acquisto = NEW.codice;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Creare il trigger
CREATE TRIGGER aggiornamento_data_utilizzo
AFTER UPDATE ON Acquisto
FOR EACH ROW
EXECUTE FUNCTION aggiornamento_data_utilizzo_fnz();

CREATE TRIGGER acquisto_biglietto_in_acquisto_parco
AFTER INSERT ON AcquistoBiglietto
FOR EACH ROW
EXECUTE FUNCTION inserimento_acquisto_parco();


-- Creazione view
CREATE VIEW frequentanti_parco AS
SELECT COUNT(*), parco, data_utilizzo as numero_persone
FROM ACQUISTOPARCO
GROUP BY parco, data_utilizzo;


CREATE VIEW clienti_albergo AS
SELECT COUNT(*)  AS NUMERO_PERSONE, B.Parco, A.data
FROM ACQUISTOBIGLIETTO AS AB
JOIN TariffaBIGLIETTO AS B ON AB.PARCO = B.PARCO
JOIN ACQUISTO AS A ON A.codice = AB.acquisto
WHERE B.tipo='Albergo'
GROUP BY B.parco, A.data;

CREATE VIEW clienti_ristorante AS
SELECT COUNT(*)  AS NUMERO_PERSONE, B.Parco, A.data
FROM ACQUISTOBIGLIETTO AS AB
JOIN TariffaBIGLIETTO AS B ON AB.PARCO = B.PARCO
JOIN ACQUISTO AS A ON A.codice = AB.acquisto
WHERE B.tipo='Ristorante'
GROUP BY B.parco, A.data;


create view articoli_botanici as
SELECT Botanico.nome, Botanico.cognome, Articolo.titolo
FROM Botanico
LEFT JOIN Articolo ON Botanico.cf = Articolo.botanico;


create view curatori_membri as
SELECT C.NOME, C.COGNOME, MA.Associazione
FROM MEMBROASSOCIAZIONE AS MA
JOIN CURATORE AS C ON MA.curatore=C.CF;



--UTENTI
create user Clienti with encrypted password 'Clienti';
create user Botanici with encrypted password 'Botanici';
create user Curatori with encrypted password 'Curatori';
REVOKE ALL PRIVILEGES ON DATABASE gardendataita FROM Clienti;
REVOKE ALL PRIVILEGES ON DATABASE gardendataita FROM Botanici;
REVOKE ALL PRIVILEGES ON DATABASE gardendataita FROM Curatori;

grant SELECT on TariffaBIGLIETTO, PARCO, ASSOCIAZIONE, SPETTACOLO, EVENTO, TEAM, ARTICOLO, VALUTAZIONE, CLIENTE, AUTENTICATO, INGRESSO, ITINERARIO, ACQUISTO, ACQUISTOITINERARIO, ACQUISTOBIGLIETTO, BIGLIETTOPARTEDIITINERARIO  TO Clienti;
grant UPDATE on Cliente, Autenticato to CLIENTI;
grant DELETE on Cliente, Autenticato to CLIENTI;


grant SELECT on Parco, Curatore, DatiLavorativi, Associazione, MembroAssociazione, Spettacolo, Evento, Team, Articolo, Commissionato, Valutazione, TariffaBiglietto, Gestione, Ingresso, Itinerario, AcquistoItinerario, AcquistoBiglietto, AcquistoParco, BigliettoParteDiItinerario to Curatori;
grant UPDATE on Parco, Curatore, DatiLavorativi, MembroAssociazione, Spettacolo, Evento, Commissionato, TariffaBiglietto, Gestione, Ingresso, Itinerario, BigliettoParteDiItinerario to Curatori;
grant DELETE on Curatore, DatiLavorativi, MembroAssociazione, Spettacolo, Evento, Commissionato, TariffaBiglietto, Gestione, Ingresso, Itinerario, BigliettoParteDiItinerario to Curatori;


grant SELECT, UPDATE, DELETE on appartenenza, modulo, valutazione, articolo, botanico, autorizzato to Botanici;
grant SELECT on team, commissionato to Botanici;


grant insert on Autorizzato, Team, Articolo, Appartenenza, Modulo, Valutazione to Botanici;
grant insert on Parco, Associazione, MembroAssociazione, Commissionato, Spettacolo, Evento, TariffaBiglietto, Gestione, Ingresso, Itinerario, BigliettoParteDiItinerario to Curatori;


grant execute on procedure acquisto_biglietto, acquisto_itinerario to clienti;


