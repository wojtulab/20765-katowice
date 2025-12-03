# Specyfikacja Funkcjonalna: Manager Najmu Kamienicy

## 1. Wstęp
Niniejszy dokument określa wymagania funkcjonalne i techniczne dla aplikacji desktopowej "Manager Najmu Kamienicy". Celem systemu jest usprawnienie zarządzania wynajmem lokali mieszkalnych i użytkowych, automatyzacja procesu fakturowania oraz kontrola płatności.

### 1.1 Platforma i Technologia
*   **Typ aplikacji:** Windows Desktop Application.
*   **Sugerowany stos technologiczny:** C# .NET 8 (WPF lub WinForms).
*   **Baza danych:** SQLite (lokalny plik `.db` niewymagający osobnego serwera, łatwy do przenoszenia/backupowania).
*   **Raportowanie:** Generowanie plików PDF (np. biblioteka QuestPDF lub PDFsharp).

---

## 2. Model Danych (Struktura Bazy Danych)
Aplikacja będzie oparta na relacyjnej bazie danych. Poniżej przedstawiono kluczowe tabele i pola.

### 2.1 Tabela: `Lokale` (Units)
Przechowuje informacje o nieruchomościach.
*   `ID` (PK, Integer, Autoinkrementacja)
*   `NumerLokalu` (String) - np. "1A", "Lok. 5"
*   `TypLokalu` (Enum/String) - "Mieszkanie" lub "Lokal Użytkowy"
*   `Powierzchnia` (Decimal) - w m²
*   `StawkaCzynszu` (Decimal) - kwota bazowa
*   `Status` (Enum/String) - "Wolny", "Wynajęty"
*   `MetodaRozliczeniaWody` (Enum) - "Licznik" lub "Ryczałt"
*   `LiczbaOsob` (Integer) - istotne przy metodzie "Ryczałt"

### 2.2 Tabela: `Najemcy` (Tenants)
Przechowuje dane podmiotów wynajmujących.
*   `ID` (PK, Integer)
*   `Nazwa` (String) - Imię i Nazwisko lub Nazwa Firmy
*   `NIP` (String, Opcjonalne)
*   `AdresKorespondencyjny` (String)
*   `Telefon` (String)
*   `Email` (String)

### 2.3 Tabela: `Umowy` / Przypisania (Leases)
Łączy lokal z najemcą.
*   `ID` (PK, Integer)
*   `LokalID` (FK -> Lokale)
*   `NajemcaID` (FK -> Najemcy)
*   `DataOd` (Date)
*   `DataDo` (Date, Nullable)

### 2.4 Tabela: `Ustawienia` (Settings)
Przechowuje globalne parametry rozliczeń.
*   `Klucz` (String, PK) - np. "StawkaWodaM3", "NormaWodaOsoba", "StawkaVAT_Woda", "StawkaVAT_Czynsz"
*   `Wartosc` (String/Decimal)

### 2.5 Tabela: `Faktury` (Invoices)
Nagłówki dokumentów sprzedażowych.
*   `ID` (PK, Integer)
*   `NumerFaktury` (String) - format np. "FV/1/05/2024"
*   `LokalID` (FK -> Lokale)
*   `NajemcaID` (FK -> Najemcy)
*   `DataWystawienia` (Date)
*   `DataSprzedazy` (Date) - okres rozliczeniowy
*   `TerminPlatnosci` (Date)
*   `SumaNetto` (Decimal)
*   `SumaVAT` (Decimal)
*   `SumaBrutto` (Decimal)
*   `CzyOplacona` (Boolean)

### 2.6 Tabela: `PozycjeFaktury` (InvoiceItems)
Szczegółowe wiersze na fakturze.
*   `ID` (PK, Integer)
*   `FakturaID` (FK -> Faktury)
*   `NazwaUslugi` (String) - np. "Czynsz", "Woda", "Ogrzewanie"
*   `Ilosc` (Decimal)
*   `Jednostka` (String) - "szt.", "m3", "m2"
*   `CenaNetto` (Decimal)
*   `StawkaVAT` (Decimal) - w % (np. 23)
*   `WartoscNetto` (Decimal)
*   `WartoscBrutto` (Decimal)

---

## 3. Szczegółowy Opis Funkcjonalności

### 3.1 Moduł A: Zarządzanie Najemcami i Lokalami
*   **Widok Lokali:** Lista kafelkowa lub tabela ze statusem (zielony - wolny, czerwony - zajęty).
*   **Edycja Lokalu:** Formularz umożliwiający zmianę parametrów lokalu, w tym *krytyczne ustawienie metody rozliczania wody* (przypisane do lokalu, nie do najemcy, choć może być nadpisywane przy zmianie umowy).
*   **Historia:** (Opcjonalnie) Widok historii najemców dla danego lokalu.

### 3.2 Moduł B: Ustawienia Opłat i Logika Wody (Kluczowa Funkcjonalność)
System musi obsługiwać elastyczne definiowanie stawek w panelu "Ustawienia".

#### Algorytm Obliczania Opłaty za Wodę
Aplikacja przed wygenerowaniem faktury sprawdza pole `MetodaRozliczeniaWody` w tabeli `Lokale`.

**Wariant 1: Rozliczenie wg. Zużycia Bieżącego (Licznik)**
1.  Użytkownik wprowadza `StanPoprzedni` i `StanBiezacy` licznika.
2.  Obliczenie: `Zużycie = StanBiezacy - StanPoprzedni`.
3.  Kwota Netto = `Zużycie * GlobalnaStawkaZaM3`.

**Wariant 2: Rozliczenie wg. Liczby Osób (Ryczałt)**
1.  System pobiera `LiczbaOsob` przypisaną do lokalu.
2.  System pobiera `NormaZuzyciaNaOsobe` (np. 3 m³) z ustawień globalnych.
3.  Obliczenie: `SzacowaneZużycie = LiczbaOsob * NormaZuzyciaNaOsobe`.
4.  Kwota Netto = `SzacowaneZużycie * GlobalnaStawkaZaM3`.

### 3.3 Moduł C: Wystawianie Faktur
*   **Generator Faktur:**
    *   Użytkownik wybiera miesiąc/okres rozliczeniowy.
    *   System generuje listę roboczą faktur dla wszystkich wynajętych lokali.
    *   Dla lokali z wodą "na licznik", system prosi o podanie stanów liczników (lub używa wprowadzonych wcześniej odczytów).
*   **Szablon PDF:**
    *   Zawiera logo (opcjonalnie), dane sprzedawcy i nabywcy.
    *   Tabela z pozycjami: Lp., Nazwa, Ilość, JM, Cena Netto, VAT, Wartość Brutto.
    *   Podsumowanie stawek VAT.

### 3.4 Moduł D: Raportowanie i Windykacja
*   **Status Płatności:** Możliwość ręcznego "odptaszkowania" faktury jako opłaconej.
*   **Raport Zaległości:** Lista najemców z nieopłaconymi fakturami, których `TerminPlatnosci` minął. Filtrowanie po liczbie dni opóźnienia.

---

## 4. Interfejs Użytkownika (UI Mockup Description)

### 4.1 Główne Okno
*   **Menu Boczne/Górne:**
    *   Dashboard (Skrót statusu: ile wolnych lokali, ile zaległości).
    *   Lokale & Najemcy.
    *   Faktury.
    *   Raporty.
    *   Ustawienia.

### 4.2 Ekran "Generuj Fakturę"
*   Lista rozwijana: "Wybierz Lokal" (lub "Wszystkie").
*   Pola dat: "Data Wystawienia", "Miesiąc Rozliczeniowy".
*   Sekcja dynamiczna "Media Zmienne":
    *   Jeżeli wybrany lokal ma wodę "Na licznik": Wyświetl pole `Stan Licznika (Bieżący)`.
    *   Jeżeli wybrany lokal ma wodę "Ryczałt": Wyświetl informację `Rozliczenie ryczałtowe (X osób)`.

---

## 5. Wymagania Niefunkcjonalne
*   **Bezpieczeństwo danych:** Baza danych zabezpieczona przed przypadkowym usunięciem (automatyczne kopie zapasowe przy zamykaniu aplikacji - opcja).
*   **Dostępność:** Aplikacja działa offline.
*   **Instalacja:** Prosty instalator (MSI lub Setup.exe) lub wersja Portable.
