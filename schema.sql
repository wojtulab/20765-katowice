-- Baza danych: SQLite
-- Tabela Ustawienia (Globalne parametry)
CREATE TABLE Ustawienia (
    Klucz TEXT PRIMARY KEY,
    Wartosc TEXT NOT NULL,
    Opis TEXT
);

-- Przykładowe dane ustawień
INSERT INTO Ustawienia (Klucz, Wartosc, Opis) VALUES
('StawkaWodaM3', '12.50', 'Cena za 1 m3 wody netto'),
('NormaWodaOsoba', '3.0', 'Miesięczna norma zużycia wody w m3 na osobę (ryczałt)'),
('StawkaVAT_Woda', '0.08', 'Stawka VAT na wodę (8%)'),
('StawkaVAT_Czynsz', '0.23', 'Stawka VAT na czynsz komercyjny (23%)');

-- Tabela Lokale
CREATE TABLE Lokale (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    NumerLokalu TEXT NOT NULL,
    TypLokalu TEXT CHECK(TypLokalu IN ('Mieszkanie', 'LokalUzytkowy')) NOT NULL,
    Powierzchnia REAL NOT NULL, -- w m2
    StawkaCzynszuPodstawowa REAL NOT NULL, -- netto
    Status TEXT CHECK(Status IN ('Wolny', 'Wynajety')) DEFAULT 'Wolny',
    MetodaRozliczeniaWody TEXT CHECK(MetodaRozliczeniaWody IN ('Licznik', 'Ryczalt')) NOT NULL DEFAULT 'Ryczalt',
    LiczbaOsob INTEGER DEFAULT 0 -- Używane przy ryczałcie
);

-- Tabela Najemcy
CREATE TABLE Najemcy (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    Nazwa TEXT NOT NULL, -- Imię Nazwisko lub Firma
    NIP TEXT,
    AdresKorespondencyjny TEXT,
    Telefon TEXT,
    Email TEXT
);

-- Tabela Umowy (Przypisanie Najemcy do Lokalu)
CREATE TABLE Umowy (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    LokalID INTEGER NOT NULL,
    NajemcaID INTEGER NOT NULL,
    DataOd DATE NOT NULL,
    DataDo DATE,
    FOREIGN KEY(LokalID) REFERENCES Lokale(ID),
    FOREIGN KEY(NajemcaID) REFERENCES Najemcy(ID)
);

-- Tabela Faktury
CREATE TABLE Faktury (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    NumerFaktury TEXT NOT NULL UNIQUE,
    LokalID INTEGER NOT NULL,
    NajemcaID INTEGER NOT NULL,
    DataWystawienia DATE NOT NULL,
    DataSprzedazy DATE NOT NULL, -- Okres rozliczeniowy
    TerminPlatnosci DATE NOT NULL,
    SumaNetto REAL NOT NULL,
    SumaVAT REAL NOT NULL,
    SumaBrutto REAL NOT NULL,
    CzyOplacona BOOLEAN DEFAULT 0,
    FOREIGN KEY(LokalID) REFERENCES Lokale(ID),
    FOREIGN KEY(NajemcaID) REFERENCES Najemcy(ID)
);

-- Tabela PozycjeFaktury
CREATE TABLE PozycjeFaktury (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    FakturaID INTEGER NOT NULL,
    NazwaUslugi TEXT NOT NULL,
    Ilosc REAL NOT NULL,
    Jednostka TEXT NOT NULL, -- szt, m3, m2
    CenaNetto REAL NOT NULL, -- Cena jednostkowa
    StawkaVAT REAL NOT NULL, -- np. 0.23
    WartoscNetto REAL NOT NULL,
    WartoscBrutto REAL NOT NULL,
    FOREIGN KEY(FakturaID) REFERENCES Faktury(ID)
);
