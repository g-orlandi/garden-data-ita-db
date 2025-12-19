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
    INSERT INTO AcquistoParco (acquisto, parco) VALUES (NEW.acquisto, NEW.parco);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER acquisto_biglietto_in_acquisto_parco
AFTER INSERT ON AcquistoBiglietto
FOR EACH ROW
EXECUTE FUNCTION inserimento_acquisto_parco();
select * from AcquistoBiglietto;


-- Popolamento DB
INSERT INTO Parco (locazione, nome) VALUES
(('Roma', 'Via Roma', 123), 'Parco Villa Borghese'),
(('Milano', 'Corso Italia', 456), 'Parco Sempione'),
(('Firenze', 'Via dei Martiri', 789), 'Parco delle Cascine'),
(('Napoli', 'Via Toledo', 321), 'Parco Virgiliano'),
(('Torino', 'Via Po', 654), 'Parco del Valentino'),
(('Bologna', 'Via Indipendenza', 987), 'Parco della Montagnola'),
(('Palermo', 'Via Vittorio Emanuele', 147), 'Parco della Favorita'),
(('Genova', 'Via Garibaldi', 258), 'Parco di Villa Scassi'),
(('Bari', 'Corso Cavour', 369), 'Parco 2 Giugno'),
(('Catania', 'Via Etnea', 741), 'Parco Giovanni Verga'),
(('Venezia', 'Calle Larga', 852), 'Parco delle Rimembranze'),
(('Verona', 'Corso Porta Nuova', 963), 'Parco delle Cascate'),
(('Trieste', 'Piazza Unità', 159), 'Parco di Miramare'),
(('Cagliari', 'Via Roma', 753), 'Parco di Monte Claro'),
(('Padova', 'Via Venezia', 951), 'Parco delle Valli'),
(('Taranto', 'Corso Due Mari', 246), 'Parco Archeologico Saturo'),
(('Reggio Calabria', 'Corso Garibaldi', 357), 'Parco Nazionale Aspromonte'),
(('Modena', 'Via Emilia', 468), 'Parco di Villa Fontana'),
(('Reggio Emilia', 'Corso Giuseppe Garibaldi', 579), 'Parco del Popolo'),
(('Perugia', 'Corso Vannucci', 864), 'Parco Santa Giuliana');

-- Curatore
INSERT INTO Curatore (cf, nome, cognome, data_nascita) VALUES
('ABCDEF01A02B123C', 'Mario', 'Rossi', '1980-05-10'),
('ZYXWVU99Y88X765W', 'Luca', 'Bianchi', '1975-12-25'),
('QWERTY23W56Y789X', 'Giulia', 'Verdi', '1990-08-15'),
('ASDFGH45G67H890J', 'Laura', 'Neri', '1988-03-20'),
('POIUYT78T90Y654R', 'Giovanni', 'Bianco', '1972-11-05'),
('ZXCVBN11B22N333M', 'Martina', 'Verde', '1985-07-30'),
('REWQPO33O11P678I', 'Alessandro', 'Russo', '1992-02-18'),
('LKJHGF66F44G321Z', 'Sara', 'Gialli', '1983-09-01'),
('MNBVCX98X76C543Q', 'Paolo', 'Rosa', '1977-06-12'),
('IIIIII12I34O567A', 'Giorgio', 'Blu', '1986-04-27'),
('EEEEEE67E89P432B', 'Alessia', 'Giallo', '1995-10-03'),
('UUUUUU90U12T345V', 'Francesco', 'Azzurro', '1979-01-08'),
('WWWWWW45W67Y890H', 'Elena', 'Celeste', '1981-08-22'),
('RRRRRR78R90U123K', 'Marco', 'Viola', '1984-12-15');


-- Inserimenti per DatiLavorativi
INSERT INTO DatiLavorativi (curatore, password, numero_telefono, email) VALUES
('ABCDEF01A02B123C', 'password1', '1234567890', 'mario.rossi@example.com'),
('ZYXWVU99Y88X765W', 'password2', '2345678901', 'luca.bianchi@example.com'),
('QWERTY23W56Y789X', 'password3', '3456789012', 'giulia.verdi@example.com'),
('ASDFGH45G67H890J', 'password4', '4567890123', 'laura.neri@example.com'),
('POIUYT78T90Y654R', 'password5', '5678901234', 'giovanni.bianco@example.com'),
('ZXCVBN11B22N333M', 'password6', '6789012345', 'martina.verde@example.com'),
('REWQPO33O11P678I', 'password7', '7890123456', 'alessandro.russo@example.com'),
('LKJHGF66F44G321Z', 'password8', '8901234567', 'sara.gialli@example.com'),
('MNBVCX98X76C543Q', 'password9', '9012345678', 'paolo.rosa@example.com'),
('IIIIII12I34O567A', 'password10', '0123456789', 'giorgio.blu@example.com'),
('EEEEEE67E89P432B', 'password11', '9876543210', 'alessia.giallo@example.com'),
('UUUUUU90U12T345V', 'password12', '8765432109', 'francesco.azzurro@example.com'),
('WWWWWW45W67Y890H', 'password13', '7654321098', 'elena.celeste@example.com'),
('RRRRRR78R90U123K', 'password14', '6543210987', 'marco.viola@example.com');

-- Gestione
INSERT INTO Gestione (curatore, inizio, fine, parco) VALUES
('ABCDEF01A02B123C', '2023-01-01', NULL, ('Roma', 'Via Roma', 123)),
('ABCDEF01A02B123C', '2022-01-01', NULL, ('Milano', 'Corso Italia', 456)),
('QWERTY23W56Y789X', '2021-01-01', NULL, ('Firenze', 'Via dei Martiri', 789)),
('ASDFGH45G67H890J', '2020-01-01', NULL, ('Napoli', 'Via Toledo', 321)),
('POIUYT78T90Y654R', '2019-01-01', NULL, ('Torino', 'Via Po', 654)),
('ZXCVBN11B22N333M', '2024-01-01', NULL, ('Bologna', 'Via Indipendenza', 987)),
('REWQPO33O11P678I', '2018-01-01', NULL, ('Palermo', 'Via Vittorio Emanuele', 147)),
('LKJHGF66F44G321Z', '2017-01-01', NULL, ('Genova', 'Via Garibaldi', 258)),
('MNBVCX98X76C543Q', '2016-01-01', NULL, ('Bari', 'Corso Cavour', 369)),
('IIIIII12I34O567A', '2024-04-01', NULL, ('Catania', 'Via Etnea', 741)),
('EEEEEE67E89P432B', '2024-03-01', NULL, ('Venezia', 'Calle Larga', 852)),
('UUUUUU90U12T345V', '2024-02-01', NULL, ('Verona', 'Corso Porta Nuova', 963)),
('WWWWWW45W67Y890H', '2024-01-01', NULL, ('Trieste', 'Piazza Unità', 159)),
('RRRRRR78R90U123K', '2024-09-01', NULL, ('Cagliari', 'Via Roma', 753)),
('LKJHGF66F44G321Z', '2023-07-01', NULL, ('Padova', 'Via Venezia', 951)),
('LKJHGF66F44G321Z', '2023-08-01', NULL, ('Taranto', 'Corso Due Mari', 246)),
('LKJHGF66F44G321Z', '2022-09-01', NULL, ('Reggio Calabria', 'Corso Garibaldi', 357)),
('IIIIII12I34O567A', '2022-12-01', NULL, ('Modena', 'Via Emilia', 468)),
('EEEEEE67E89P432B', '2021-11-01', NULL, ('Reggio Emilia', 'Corso Giuseppe Garibaldi', 579)),
('EEEEEE67E89P432B', '2020-10-01', NULL, ('Perugia', 'Corso Vannucci', 864));


-- Inserimenti per Associazione
INSERT INTO Associazione (denominazione, data_fondazione, settore_attivita, leader) VALUES
('Associazione1', '2020-01-01', 'Settore1', 'ABCDEF01A02B123C'),
('Associazione2', '2019-02-02', 'Settore2', 'ZYXWVU99Y88X765W'),
('Associazione3', '2018-03-03', 'Settore3', 'QWERTY23W56Y789X'),
('Associazione4', '2017-04-04', 'Settore4', 'ASDFGH45G67H890J'),
('Associazione5', '2016-05-05', 'Settore5', 'POIUYT78T90Y654R');


-- Inserimenti per MembroAssociazione
INSERT INTO MembroAssociazione (associazione, curatore) VALUES
('Associazione1', 'ABCDEF01A02B123C'),
('Associazione2', 'ZYXWVU99Y88X765W'),
('Associazione3', 'QWERTY23W56Y789X'),
('Associazione4', 'ASDFGH45G67H890J'),
('Associazione5', 'POIUYT78T90Y654R'),
('Associazione3', 'ZXCVBN11B22N333M'),
('Associazione2', 'REWQPO33O11P678I'),
('Associazione2', 'LKJHGF66F44G321Z'),
('Associazione3', 'MNBVCX98X76C543Q'),
('Associazione5', 'IIIIII12I34O567A'),
('Associazione1', 'EEEEEE67E89P432B'),
('Associazione2', 'UUUUUU90U12T345V'),
('Associazione3', 'WWWWWW45W67Y890H'),
('Associazione4', 'RRRRRR78R90U123K');

-- Inserimenti per Spettacolo
INSERT INTO Spettacolo (titolo, durata, descrizione, curatore, associazione) VALUES
('Spettacolo1', 120, 'Descrizione spettacolo 1', 'ABCDEF01A02B123C', NULL),
('Spettacolo4', 100, 'Descrizione spettacolo 4', NULL, 'Associazione1'),
('Spettacolo5', 110, 'Descrizione spettacolo 5', NULL, 'Associazione2'),
('Spettacolo6', 80, 'Descrizione spettacolo 6', 'ZXCVBN11B22N333M', NULL),
('Spettacolo7', 130, 'Descrizione spettacolo 7', 'REWQPO33O11P678I', NULL),
('Spettacolo8', 140, 'Descrizione spettacolo 8', 'LKJHGF66F44G321Z', NULL),
('Spettacolo9', 95, 'Descrizione spettacolo 9', 'MNBVCX98X76C543Q', NULL),
('Spettacolo14', 115, 'Descrizione spettacolo 14', 'RRRRRR78R90U123K', NULL),
('Spettacolo15', 75, 'Descrizione spettacolo 15', NULL, 'Associazione4'),
('Spettacolo16', 155, 'Descrizione spettacolo 16', NULL, 'Associazione3'),
('Spettacolo17', 85, 'Descrizione spettacolo 17', NULL, 'Associazione3'),
('Spettacolo18', 105, 'Descrizione spettacolo 18', NULL, 'Associazione4'),
('Spettacolo19', 110, 'Descrizione spettacolo 19', NULL, 'Associazione1'),
('Spettacolo20', 100, 'Descrizione spettacolo 20', NULL, 'Associazione2');

-- Inserimenti per Botanico
INSERT INTO Botanico (cf, nome, cognome, data_nascita, email, numero_telefono, password) VALUES
('ASDFGH45I67J890K', 'Anna', 'Verdi', '1982-04-15', 'anna.verdi@example.com', '3456789012', 'password21'),
('QWERTY12Y34U567I', 'Luigi', 'Rossi', '1977-07-20', 'luigi.rossi@example.com', '4567890123', 'password22'),
('ZXCVBN56N78M901O', 'Gianna', 'Bianchi', '1985-10-25', 'gianna.bianchi@example.com', '5678901234', 'password23'),
('POIUYT78T90R123Q', 'Marco', 'Neri', '1990-01-30', 'marco.neri@example.com', '6789012345', 'password24'),
('LKJHGF90G12P345A', 'Elena', 'Gialli', '1974-03-05', 'elena.gialli@example.com', '7890123456', 'password25'),
('MNBVCX34C56V789S', 'Giovanni', 'Blu', '1980-06-10', 'giovanni.blu@example.com', '8901234567', 'password26'),
('REWQPO67O89I234L', 'Laura', 'Verde', '1988-09-15', 'laura.verde@example.com', '9012345678', 'password27'),
('IIIIII12I34A567B', 'Simona', 'Celeste', '1976-12-20', 'simona.celeste@example.com', '0123456789', 'password28'),
('PPPPPP34P56S789D', 'Alessandro', 'Viola', '1995-02-25', 'alessandro.viola@example.com', '9876543210', 'password29'),
('SSSSSS78S90U123F', 'Giulia', 'Arancione', '1983-05-01', 'giulia.arancione@example.com', '8765432109', 'password30'),
('EEEEEE23E45T678P', 'Luca', 'Rosa', '1992-08-06', 'luca.rosa@example.com', '7654321098', 'password31'),
('UUUUUU56U78Y901H', 'Martina', 'Azzurro', '1986-11-11', 'martina.azzurro@example.com', '6543210987', 'password32'),
('FFFFFF67F89G123Z', 'Paolo', 'Giallo', '1978-02-16', 'paolo.giallo@example.com', '5432109876', 'password33'),
('NNNNNN78N90H123X', 'Sara', 'Bianco', '1981-05-21', 'sara.bianco@example.com', '4321098765', 'password34'),
('KKKKKK45K67J890C', 'Antonio', 'Verdi', '1993-09-26', 'antonio.verdi@example.com', '3210987654', 'password35'),
('TTTTTT90T12I345V', 'Chiara', 'Rossi', '1987-01-30', 'chiara.rossi@example.com', '2109876543', 'password36'),
('ZZZZZZ12Z34O567L', 'Matteo', 'Gialli', '1975-04-05', 'matteo.gialli@example.com', '0987654321', 'password37'),
('BBBBBB34B56A789N', 'Cristina', 'Blu', '1994-07-10', 'cristina.blu@example.com', '9876543210', 'password38'),
('GGGGGG78G90P123M', 'Davide', 'Arancione', '1988-10-15', 'davide.arancione@example.com', '8765432109', 'password39'),
('HHHHHH23H45R678F', 'Francesca', 'Viola', '1979-01-20', 'francesca.viola@example.com', '7654321098', 'password40');


-- Inserimenti per Autorizzato
INSERT INTO Autorizzato (botanico) VALUES
('ASDFGH45I67J890K'),
('LKJHGF90G12P345A'),
('GGGGGG78G90P123M'),
('EEEEEE23E45T678P'),
('TTTTTT90T12I345V');

-- Inserimenti per Team
INSERT INTO Team (denominazione, categoria, anno_fondazione, numero_articoli) VALUES
('Team1', 'Categoria1', 2010, 50),
('Team2', 'Categoria2', 2012, 45),
('Team3', 'Categoria3', 2014, 60),
('Team4', 'Categoria4', 2016, 55),
('Team5', 'Categoria5', 2018, 70);


-- Inserimenti per Articolo
INSERT INTO Articolo (titolo, data, contenuto, categoria, botanico) VALUES
('Articolo1', '2024-01-01', 'Contenuto articolo 1', 'Categoria1', 'ASDFGH45I67J890K'),
('Articolo2', '2024-01-02', 'Contenuto articolo 2', 'Categoria2', 'ASDFGH45I67J890K'),
('Articolo3', '2024-01-03', 'Contenuto articolo 3', 'Categoria3', 'ASDFGH45I67J890K'),
('Articolo4', '2024-01-04', 'Contenuto articolo 4', 'Categoria4', 'TTTTTT90T12I345V'),
('Articolo5', '2024-01-05', 'Contenuto articolo 5', 'Categoria5', 'TTTTTT90T12I345V'),
('Articolo6', '2024-01-06', 'Contenuto articolo 6', 'Categoria6', 'UUUUUU56U78Y901H'),
('Articolo7', '2024-01-07', 'Contenuto articolo 7', 'Categoria7', 'UUUUUU56U78Y901H'),
('Articolo8', '2024-01-08', 'Contenuto articolo 8', 'Categoria8', 'UUUUUU56U78Y901H'),
('Articolo9', '2024-01-09', 'Contenuto articolo 9', 'Categoria9', 'EEEEEE23E45T678P'),
('Articolo10', '2024-01-10', 'Contenuto articolo 10', 'Categoria10', 'POIUYT78T90R123Q'),
('Articolo11', '2024-01-11', 'Contenuto articolo 11', 'Categoria11', 'POIUYT78T90R123Q'),
('Articolo12', '2024-01-12', 'Contenuto articolo 12', 'Categoria12', 'IIIIII12I34A567B'),
('Articolo13', '2024-01-13', 'Contenuto articolo 13', 'Categoria13', 'ZXCVBN56N78M901O'),
('Articolo14', '2024-01-14', 'Contenuto articolo 14', 'Categoria14', 'ZXCVBN56N78M901O'),
('Articolo15', '2024-01-15', 'Contenuto articolo 15', 'Categoria15', 'ASDFGH45I67J890K'),
('Articolo16', '2024-01-16', 'Contenuto articolo 16', 'Categoria16', 'ZXCVBN56N78M901O'),
('Articolo17', '2024-01-17', 'Contenuto articolo 17', 'Categoria17', 'SSSSSS78S90U123F'),
('Articolo18', '2024-01-18', 'Contenuto articolo 18', 'Categoria18', 'SSSSSS78S90U123F'),
('Articolo19', '2024-01-19', 'Contenuto articolo 19', 'Categoria19', 'SSSSSS78S90U123F'),
('Articolo20', '2024-01-20', 'Contenuto articolo 20', 'Categoria20', 'SSSSSS78S90U123F');


-- Commissionato
INSERT INTO Commissionato (articolo, team) VALUES
('Articolo1', 'Team1'),
('Articolo2', 'Team1'),
('Articolo3', 'Team1'),
('Articolo4', 'Team2'),
('Articolo5', 'Team2'),
('Articolo6', 'Team3'),
('Articolo7', 'Team3'),
('Articolo8', 'Team4'),
('Articolo9', 'Team4'),
('Articolo10', 'Team4'),
('Articolo11', 'Team1'),
('Articolo12', 'Team2');

-- Appartenenza
INSERT INTO Appartenenza (botanico, inizio, fine, team) VALUES
('ZXCVBN56N78M901O', '2023-01-01', NULL, 'Team1'),
('EEEEEE23E45T678P', '2022-01-01', NULL, 'Team2'),
('EEEEEE23E45T678P', '2021-01-01', NULL, 'Team3'),
('KKKKKK45K67J890C', '2021-03-01', NULL, 'Team4'),
('KKKKKK45K67J890C', '2023-03-01', NULL, 'Team5'),
('GGGGGG78G90P123M', '2023-04-01', NULL, 'Team1'),
('KKKKKK45K67J890C', '2023-05-01', NULL, 'Team1'),
('GGGGGG78G90P123M', '2023-06-01', NULL, 'Team2'),
('GGGGGG78G90P123M', '2023-07-01', NULL, 'Team3'),
('ZXCVBN56N78M901O', '2023-11-01', NULL, 'Team4'),
('FFFFFF67F89G123Z', '2018-01-01', NULL, 'Team4'),
('FFFFFF67F89G123Z', '2010-01-01', NULL, 'Team5'),
('FFFFFF67F89G123Z', '2011-01-01', NULL, 'Team5'),
('SSSSSS78S90U123F', '1992-01-01', NULL, 'Team5'),
('SSSSSS78S90U123F', '2023-01-01', NULL, 'Team5'),
('POIUYT78T90R123Q', '2019-01-01', '2023-01-01', 'Team1'),
('POIUYT78T90R123Q', '2021-01-01', NULL, 'Team1'),
('EEEEEE23E45T678P', '2003-01-01', NULL, 'Team2'),
('POIUYT78T90R123Q', '2005-01-01', '2023-01-01', 'Team3'),
('ZXCVBN56N78M901O', '1990-01-01', '2023-01-01', 'Team2');

-- Modulo
INSERT INTO Modulo (descrizione, botanico_realizzatore) VALUES
('Descrizione1', 'ASDFGH45I67J890K'),
('Descrizione2', 'LKJHGF90G12P345A'),
('Descrizione3', 'TTTTTT90T12I345V'),
('Descrizione4', 'TTTTTT90T12I345V'),
('Descrizione5', 'GGGGGG78G90P123M'),
('Descrizione6', 'ASDFGH45I67J890K'),
('Descrizione7', 'GGGGGG78G90P123M'),
('Descrizione8', 'ASDFGH45I67J890K');

-- Valutazione
INSERT INTO Valutazione (data, modulo, punteggio, botanico_compilatore, parco) VALUES
('2024-06-01', 1, 5, 'ASDFGH45I67J890K', ('Roma', 'Via Roma', 123)),
('2024-06-02', 2, 4, 'EEEEEE23E45T678P', ('Milano', 'Corso Italia', 456)),
('2024-06-03', 3, 3, 'KKKKKK45K67J890C', ('Firenze', 'Via dei Martiri', 789)),
('2024-06-04', 4, 2, 'KKKKKK45K67J890C', ('Napoli', 'Via Toledo', 321)),
('2024-06-05', 5, 1, 'NNNNNN78N90H123X', ('Torino', 'Via Po', 654)),
('2024-06-06', 6, 5, 'NNNNNN78N90H123X', ('Bologna', 'Via Indipendenza', 987)),
('2024-06-07', 7, 4, 'ASDFGH45I67J890K', ('Palermo', 'Via Vittorio Emanuele', 147)),
('2024-06-08', 1, 3, 'TTTTTT90T12I345V', ('Genova', 'Via Garibaldi', 258)),
('2024-06-09', 2, 2, 'TTTTTT90T12I345V', ('Verona', 'Corso Porta Nuova', 963)),
('2024-06-10', 3, 1, 'ASDFGH45I67J890K', ('Trieste', 'Piazza Unità', 159)),
('2024-06-11', 3, 5, 'EEEEEE23E45T678P', ('Bari', 'Corso Cavour', 369)),
('2024-06-12', 1, 4, 'NNNNNN78N90H123X', ('Catania', 'Via Etnea', 741));


-- Cliente
INSERT INTO Cliente (email) VALUES
('cliente1@example.com'),
('cliente2@example.com'),
('cliente3@example.com'),
('cliente4@example.com'),
('cliente5@example.com'),
('cliente6@example.com'),
('cliente7@example.com'),
('cliente8@example.com'),
('cliente9@example.com'),
('cliente10@example.com'),
('cliente11@example.com'),
('cliente12@example.com'),
('cliente13@example.com'),
('cliente14@example.com'),
('cliente15@example.com'),
('cliente16@example.com'),
('cliente17@example.com'),
('cliente18@example.com'),
('cliente19@example.com'),
('cliente20@example.com');

-- Autenticato
INSERT INTO Autenticato (cliente, cf, nome, cognome, data_nascita, password) VALUES
('cliente1@example.com', 'ABCDEF01A02B123C', 'Mario', 'Rossi', '1980-05-10', 'password1'),
('cliente2@example.com', 'ZYXWVU99Y88X765W', 'Luca', 'Bianchi', '1975-12-25', 'password2'),
('cliente3@example.com', 'QWERTY23W56Y789X', 'Giulia', 'Verdi', '1990-08-15', 'password3'),
('cliente4@example.com', 'ASDFGH45G67H890J', 'Laura', 'Neri', '1988-03-20', 'password4'),
('cliente5@example.com', 'POIUYT78T90Y654R', 'Giovanni', 'Bianco', '1972-11-05', 'password5'),
('cliente6@example.com', 'ZXCVBN11B22N333M', 'Martina', 'Verde', '1985-07-30', 'password6'),
('cliente7@example.com', 'REWQPO33O11P678I', 'Alessandro', 'Russo', '1992-02-18', 'password7'),
('cliente8@example.com', 'LKJHGF66F44G321Z', 'Sara', 'Gialli', '1983-09-01', 'password8'),
('cliente9@example.com', 'MNBVCX98X76C543Q', 'Paolo', 'Rosa', '1977-06-12', 'password9'),
('cliente10@example.com', 'IIIIII12I34O567A', 'Giorgio', 'Blu', '1986-04-27', 'password10'),
('cliente11@example.com', 'EEEEEE67E89P432B', 'Alessia', 'Giallo', '1995-10-03', 'password11'),
('cliente12@example.com', 'UUUUUU90U12T345V', 'Francesco', 'Azzurro', '1979-01-08', 'password12');

-- TariffaBiglietto
INSERT INTO TariffaBiglietto (parco, giornata, prezzo, tipo, gestore) VALUES
(('Roma', 'Via Roma', 123), 'Feriale', 10.50, 'Ingresso', 'ABCDEF01A02B123C'),
(('Milano', 'Corso Italia', 456), 'Festivo', 15.00, 'Ingresso', 'ABCDEF01A02B123C'),
(('Firenze', 'Via dei Martiri', 789), 'Festività', 20.00, 'Albergo', 'QWERTY23W56Y789X'),
(('Napoli', 'Via Toledo', 321), 'Feriale', 8.00, 'Ristorante', 'ASDFGH45G67H890J'),
(('Torino', 'Via Po', 654), 'Festivo', 12.50, 'Ingresso', 'POIUYT78T90Y654R'),
(('Bologna', 'Via Indipendenza', 987), 'Festività', 18.00, 'Ingresso', 'ZXCVBN11B22N333M'),
(('Palermo', 'Via Vittorio Emanuele', 147), 'Feriale', 9.00, 'Ingresso', 'REWQPO33O11P678I'),
(('Genova', 'Via Garibaldi', 258), 'Festivo', 13.50, 'Albergo', 'LKJHGF66F44G321Z'),
(('Bari', 'Corso Cavour', 369), 'Festività', 22.00, 'Ingresso', 'MNBVCX98X76C543Q'),
(('Catania', 'Via Etnea', 741), 'Feriale', 7.50, 'Ristorante', 'IIIIII12I34O567A'),
(('Venezia', 'Calle Larga', 852), 'Festivo', 11.00, 'Ingresso', 'EEEEEE67E89P432B'),
(('Verona', 'Corso Porta Nuova', 963), 'Festività', 16.00, 'Ingresso', 'UUUUUU90U12T345V'),
(('Trieste', 'Piazza Unità', 159), 'Feriale', 9.50, 'Ingresso', 'WWWWWW45W67Y890H'),
(('Cagliari', 'Via Roma', 753), 'Festivo', 14.50, 'Albergo', 'RRRRRR78R90U123K'),
(('Padova', 'Via Venezia', 951), 'Festività', 19.00, 'Ingresso', 'LKJHGF66F44G321Z'),
(('Taranto', 'Corso Due Mari', 246), 'Feriale', 6.50, 'Ristorante', 'LKJHGF66F44G321Z'),
(('Reggio Calabria', 'Corso Garibaldi', 357), 'Festivo', 10.50, 'Ingresso', 'LKJHGF66F44G321Z'),
(('Modena', 'Via Emilia', 468), 'Festività', 17.00, 'Ingresso', 'IIIIII12I34O567A'),
(('Reggio Emilia', 'Corso Giuseppe Garibaldi', 579), 'Feriale', 8.50, 'Albergo', 'EEEEEE67E89P432B'),
(('Perugia', 'Corso Vannucci', 864), 'Festivo', 12.00, 'Ingresso', 'EEEEEE67E89P432B');


-- Ingresso
INSERT INTO Ingresso (parco, giornata, tipo, sconto) VALUES
(('Roma', 'Via Roma', 123), 'Feriale', 'Intero', 0),
(('Milano', 'Corso Italia', 456), 'Festivo', 'Intero', 0),
(('Firenze', 'Via dei Martiri', 789), 'Festività', 'Ridotto', 15),
(('Napoli', 'Via Toledo', 321), 'Feriale', 'Ridotto', 10),
(('Torino', 'Via Po', 654), 'Festivo', 'Ridotto', 25),
(('Bologna', 'Via Indipendenza', 987), 'Festività', 'Intero', 0),
(('Palermo', 'Via Vittorio Emanuele', 147), 'Feriale', 'Intero', 0),
(('Genova', 'Via Garibaldi', 258), 'Festivo', 'Ridotto', 40),
(('Bari', 'Corso Cavour', 369), 'Festività', 'Intero', 0),
(('Catania', 'Via Etnea', 741), 'Feriale', 'Ridotto', 20),
(('Venezia', 'Calle Larga', 852), 'Festivo', 'Intero', 0),
(('Verona', 'Corso Porta Nuova', 963), 'Festività', 'Ridotto', 30),
(('Trieste', 'Piazza Unità', 159), 'Feriale', 'Intero', 0),
(('Cagliari', 'Via Roma', 753), 'Festivo', 'Ridotto', 35),
(('Padova', 'Via Venezia', 951), 'Festività', 'Intero', 0),
(('Taranto', 'Corso Due Mari', 246), 'Feriale', 'Ridotto', 15),
(('Reggio Calabria', 'Corso Garibaldi', 357), 'Festivo', 'Intero', 0),
(('Modena', 'Via Emilia', 468), 'Festività', 'Ridotto', 25),
(('Reggio Emilia', 'Corso Giuseppe Garibaldi', 579), 'Feriale', 'Intero', 0);

-- Acquisto
INSERT INTO Acquisto (cliente, data)
VALUES
('cliente15@example.com', '2024-05-20'),
('cliente3@example.com', '2024-04-10'),
('cliente12@example.com', '2024-03-15'),
('cliente8@example.com', '2024-05-02'),
('cliente2@example.com', '2024-02-28'),
('cliente6@example.com', '2024-01-05'),
('cliente9@example.com', '2024-06-18'),
('cliente11@example.com', '2024-05-01'),
('cliente1@example.com', '2024-04-20'),
('cliente4@example.com', '2024-03-30'),
('cliente5@example.com', '2024-02-15'),
('cliente19@example.com', '2024-01-10'),
('cliente10@example.com', '2024-06-05'),
('cliente16@example.com', '2024-05-08'),
('cliente7@example.com', '2024-04-12'),
('cliente20@example.com', '2024-03-25'),
('cliente18@example.com', '2024-02-20'),
('cliente13@example.com', '2024-01-15'),
('cliente14@example.com', '2024-06-01'),
('cliente17@example.com', '2024-05-10'),
('cliente2@example.com', '2024-04-05'),
('cliente4@example.com', '2024-03-02'),
('cliente7@example.com', '2024-02-12'),
('cliente5@example.com', '2024-01-22'),
('cliente1@example.com', '2024-06-18'),
('cliente20@example.com', '2024-05-20'),
('cliente10@example.com', '2024-04-10'),
('cliente9@example.com', '2024-03-15'),
('cliente12@example.com', '2024-02-05'),
('cliente8@example.com', '2024-01-28'),
('cliente3@example.com', '2024-06-02'),
('cliente6@example.com', '2024-05-12'),
('cliente11@example.com', '2024-04-20'),
('cliente15@example.com', '2024-03-10'),
('cliente14@example.com', '2024-02-28'),
('cliente13@example.com', '2024-01-15'),
('cliente19@example.com', '2024-06-05'),
('cliente16@example.com', '2024-05-25'),
('cliente18@example.com', '2024-04-01'),
('cliente17@example.com', '2024-03-20');


-- Itinerario
INSERT INTO Itinerario (nome, sconto, costo_totale, associazione_organizzatrice) VALUES
('Tour Villa Borghese', 10, 50, 'Associazione1'),
('Scoperta Parco Sempione', 15, 60, 'Associazione1'),
('Passeggiata Cascine', 5, 40, 'Associazione2'),
('Percorso Virgiliano', 20, 70, 'Associazione1'),
('Giro Valentino', 10, 55, 'Associazione2'),
('Visita Montagnola', 25, 80, 'Associazione2'),
('Escursione Favorita', 10, 65, 'Associazione3'),
('Giro Villa Scassi', 15, 75, 'Associazione4'),
('Percorso 2 Giugno', 5, 45, 'Associazione4'),
('Tour Giovanni Verga', 20, 85, 'Associazione5');


-- AcquistoItinerario
INSERT INTO AcquistoItinerario (itinerario, acquisto) VALUES
('Scoperta Parco Sempione', 1),
('Percorso Virgiliano', 2),
('Passeggiata Cascine', 3),
('Percorso Virgiliano', 4),
('Giro Valentino', 5),
('Escursione Favorita', 6),
('Escursione Favorita', 7),
('Passeggiata Cascine', 8),
('Passeggiata Cascine', 9),
('Tour Giovanni Verga', 10);

--AcquistoBiglietto
INSERT INTO AcquistoBiglietto (acquisto, parco, giornata) VALUES
(40, ('Roma', 'Via Roma', 123), 'Feriale'),
(39, ('Milano', 'Corso Italia', 456), 'Festivo'),
(38, ('Firenze', 'Via dei Martiri', 789), 'Festività'),
(37, ('Napoli', 'Via Toledo', 321), 'Feriale'),
(35, ('Torino', 'Via Po', 654), 'Festivo'),
(36, ('Bologna', 'Via Indipendenza', 987), 'Festività'),
(34, ('Palermo', 'Via Vittorio Emanuele', 147), 'Feriale'),
(33, ('Genova', 'Via Garibaldi', 258), 'Festivo'),
(32, ('Bari', 'Corso Cavour', 369), 'Festività'),
(31, ('Catania', 'Via Etnea', 741), 'Feriale'),
(11, ('Venezia', 'Calle Larga', 852), 'Festivo'),
(12, ('Verona', 'Corso Porta Nuova', 963), 'Festività'),
(13, ('Trieste', 'Piazza Unità', 159), 'Feriale'),
(14, ('Cagliari', 'Via Roma', 753), 'Festivo'),
(15, ('Padova', 'Via Venezia', 951), 'Festività'),
(16, ('Taranto', 'Corso Due Mari', 246), 'Feriale'),
(17, ('Reggio Calabria', 'Corso Garibaldi', 357), 'Festivo'),
(18, ('Modena', 'Via Emilia', 468), 'Festività'),
(19, ('Reggio Emilia', 'Corso Giuseppe Garibaldi', 579), 'Feriale'),
(20, ('Perugia', 'Corso Vannucci', 864), 'Festivo'),
(21, ('Roma', 'Via Roma', 123), 'Feriale'),
(22, ('Milano', 'Corso Italia', 456), 'Festivo'),
(23, ('Firenze', 'Via dei Martiri', 789), 'Festività'),
(24, ('Napoli', 'Via Toledo', 321), 'Feriale'),
(25, ('Torino', 'Via Po', 654), 'Festivo'),
(26, ('Bologna', 'Via Indipendenza', 987), 'Festività'),
(27, ('Palermo', 'Via Vittorio Emanuele', 147), 'Feriale'),
(28, ('Genova', 'Via Garibaldi', 258), 'Festivo'),
(29, ('Bari', 'Corso Cavour', 369), 'Festività'),
(30, ('Catania', 'Via Etnea', 741), 'Feriale');


-- BigliettoParteDiItinerario
INSERT INTO BigliettoParteDiItinerario (parco, giornata, itinerario)
VALUES
(('Roma', 'Via Roma', 123), 'Feriale', 'Passeggiata Cascine'),
(('Torino', 'Via Po', 654), 'Festivo', 'Percorso Virgiliano'),
(('Bologna', 'Via Indipendenza', 987), 'Festività', 'Giro Valentino'),
(('Milano', 'Corso Italia', 456), 'Festivo', 'Visita Montagnola'),
(('Napoli', 'Via Toledo', 321), 'Feriale', 'Escursione Favorita'),
(('Palermo', 'Via Vittorio Emanuele', 147), 'Feriale', 'Giro Villa Scassi'),
(('Catania', 'Via Etnea', 741), 'Feriale', 'Percorso 2 Giugno'),
(('Bari', 'Corso Cavour', 369), 'Festività', 'Tour Giovanni Verga'),
(('Firenze', 'Via dei Martiri', 789), 'Festività', 'Tour Villa Borghese');


-- Creazione view
CREATE VIEW frequentanti_parco AS
SELECT COUNT(*) as numero_persone
FROM ACQUISTOPARCO;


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


-- QUERY DELLE OPERAZIONI

--OPERAZIONE 1:
INSERT INTO Cliente (email) VALUES ('cliente1@gmail.com');

--OPERAZIONE 2:
acquisto_biglietto('2024-05-28', NULL, 'cliente1@gmail.com', ('Perugia', 'Corso Vannucci', 864), 'Feriale');

--OPERAZIONE 3:
acquisto_itinerario('2024-03-12', NULL, 'cliente2@gmail.com', 'Parchi Emiliani')

-- OP4
INSERT INTO Spettacolo (titolo, durata, descrizione, curatore, associazione) VALUES ('Canzoni del passato', 120, 'Balla e divertiti ascoltando le più belle canzoni del passato', NULL, ‘ASSOCIAZIONE1’);

-- OP 5
INSERT INTO Spettacolo (titolo, durata, descrizione, curatore, associazione) 
VALUES ('Canzoni del passato', 120, 'Balla e divertiti ascoltando le più belle canzoni del passato', ‘CURATORE1’, NULL);

-- OP 6
INSERT INTO Evento (parco, data, numero_posti, organizzatore, spettacolo)
VALUES (
    ('Roma', 'Via dei Giardini', 10), 
    '2024-06-03',
    100,
    'BLLLCU04C07F257G',
    'Canzoni del passato'
);

-- OP 7
SELECT * FROM frequentanti_parco
WHERE parco = ('Roma', 'Via dei Giardini', 10) AND acquisto IN (
    SELECT codice
    FROM Acquisto
    WHERE data_utilizzo = '2024-06-03'
);

-- OP 8
SELECT NUMERO_PERSONE FROM clienti_albergo where (parco = ('Roma', 'Via dei Giardini', 10) AND data = '2024-12-03');

--OP 9 
SELECT NUMERO_PERSONE FROM clienti_ristorante where (parco = ('Roma', 'Via dei Giardini', 10) AND data = '2024-12-03');

-- OP 10
INSERT INTO Articolo(Titolo, Data, Contenuto, Categoria, Botanico)
VALUES (‘Articolo Clamoroso’, ‘2010-09-11’, ‘DESCRIZIONE1’, ‘Alberi e piante’, 'FNNNCU09C07F243G');

-- OP 11
INSERT INTO Valutazione (Data, Modulo, Città, Via, Numero, Punteggio, BotanicoCompilatore) 
VALUES (‘2003-06-07’, LASTVAL(), ('Roma', 'Via dei Giardini', 10), 15);

-- OP 12
SELECT numero_articolo FROM team WHERE denominazione = ‘team1’;

--OPERAZIONE 13:
Select * from articoli_botanici;

--OPERAZIONE 14:
select * from curatori_membri
WHERE
associazione = 'associazione1';

--OPERAZIONE 15:
UPDATE Acquisto
SET Data_di_utilizzo = '2024-06-01'
WHERE Codice = 15;



--UTENTI
create user Clienti with encrypted password 'Clienti';
create user Botanici with encrypted password 'Botanici';
create user Curatori with encrypted password 'Curatori';
REVOKE ALL PRIVILEGES ON DATABASE progetto FROM Clienti;
REVOKE ALL PRIVILEGES ON DATABASE progetto FROM Botanici;
REVOKE ALL PRIVILEGES ON DATABASE progetto FROM Curatori;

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


