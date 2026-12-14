# Sieb des Eratosthenes (ARM Assembly & Java Referenz)

Dokumentation und Vorstrukturierung für die Umsetzung des **Sieb des Eratosthenes** bis **1000** auf dem **ITS-Board** (`main.s`), inklusive Referenz-Implementierung in **Java**.

---
## Woche 04 - Konzept & Vorstrukturierung

### 1. Analyse der Aufgabenstellung

* **Ausgangslage in `main.s`:** Zu Beginn nur Kommentare als Struktur- und Funktionsbeschreibung, was der spätere Assembly-Code leisten muss.
* **Ziel der Aufgabe:** Alle Primzahlen von **2 bis 1000** ermitteln.
* **Aktueller Fokus:** Funktionalität klar festlegen, Speichermodell visualisieren und Teilfunktionen sauber strukturieren, bevor die finale ARM-Assembler-Implementierung geschrieben wird.

---

### 2. Speichermodell & grafische Umsetzung

#### Sieb-Feld (`SiebFeld` / `Sieb`)
* **Größe:** `1001` Bytes (Indizes `0` bis `1000`)
* **Bedeutung des Index:** Entspricht der geprüften Zahl `n` (`0 ≤ n ≤ 1000`)
* **Bedeutung des Wertes:**
  * `1` = Zahl ist aktuell als Primzahl markiert
  * `0` = Zahl ist gestrichen (keine Primzahl)

```text
Index:   [ 0 ] [ 1 ] [ 2 ] [ 3 ] [ 4 ] [ 5 ] [ 6 ] ... [ 31 ] ... [ 1000 ]
Wert:    [ 0 ] [ 0 ] [ 1 ] [ 1 ] [ 0 ] [ 1 ] [ 0 ] ... [ 1  ] ... [ 0/1  ]
Zahl:      0     1     2     3     4     5     6   ...   31   ...   1000

#### Java Code:

```Java

public class SiebDesEratosthenes
{
    // Instanzvariablen - ersetzen Sie das folgende Beispiel mit Ihren Variablen

    private int obergrenze;
    private int[] primzahlen;
    private int[] sieb; 
    private int anzahlPrimzahlen;
    
    public void sieben() {
        this.obergrenze = 1000; 
        this.sieb = new int[this.obergrenze + 1]; // 0 - 1000 = 1001 Felder
        
        // Keine Primzahlen: 
        sieb[0] = 0;
        sieb[1] = 0; 
        
        // Alle Werte sieb[Index] mit Index <= 2 <= Obergenze auf den Wert 1 setzen
        for (int zahl = 2; zahl <= this.obergrenze; zahl++) {
            this.sieb[zahl] = 1; 
        }
        
        for (int zahl = 2; zahl * zahl <= this.obergrenze; zahl++) {
            if (sieb[zahl] == 1) {
                int vielfaches = zahl * zahl; 
                while (vielfaches <= this.obergrenze) {
                   this.sieb[vielfaches] = 0; 
                   vielfaches = vielfaches + zahl; 
                }
            }
        }
        
    }
    
    public void abspeicher() {
        this.primzahlen = new int[this.obergrenze];
        this.anzahlPrimzahlen = 0; 
        
        for (int zahl = 2; zahl <= this.obergrenze; zahl++) {
            if (this.sieb[zahl] == 1) {
                this.primzahlen[this.anzahlPrimzahlen] = zahl; 
                this.anzahlPrimzahlen = this.anzahlPrimzahlen + 1;
            }
        }
        
        // bl initITSBoard
        // mov R0, Zahl --> die ausgegeben werden soll
        // bl ldcPrintInt
        
        for (int i = 0; i < this.primzahlen.length; i++) {
            if (this.primzahlen[i] != 0) {
                System.out.println("Primzahl " + (i+1) + " : " + this.primzahlen[i]);
            }
        }
    }   
}

```

---

## Woche 05 - Assembly: Sieb-Feld erstellen

In Woche 05 wurde das Sieb-Feld in ARM-Assembly (`main.s`) umgesetzt. Statt alle Einträge nachträglich in einer Schleife auf `1` zu setzen, wird der Speicherblock direkt vorbelegt und anschließend gezielt gesiebt.

### Umgesetzte Schritte
- **Speicher & Konstante:** Reservierung von `1001` Bytes (`Sieb FILL 1001, 1`) im Datensegment und Festlegen von `OBERGRENZE EQU 1000`.
- **Spezialfälle:** Setzen von `Sieb[0] = 0` und `Sieb[1] = 0` mittels `STRB`.
- **Hauptschleife:** Laufvariable `zahl` startet bei `2` und läuft, solange `zahl * zahl <= OBERGRENZE` gilt.
- **Vielfache streichen:** Ist `Sieb[zahl] == 1`, werden alle Vielfachen ab `zahl * zahl` in Schrittweite `zahl` mit `0` überschrieben (`STRB`).

### Registerbelegung (Hauptlogik)
- **`R0`:** Basisadresse des `Sieb`-Arrays
- **`R1`:** Aktuelle `zahl`
- **`R3`:** Zwischenergebnis `zahl * zahl` (Schleifenbedingung)
- **`R4`:** Aktuelles `vielfaches`
- **`R5`:** Geladener Sieb-Wert bzw. Markierungswert `0`

---

## Woche 06 - Assembly: Primzahlen in seperaten Feld abspeichern

- *(uint8_t (*)[200])&Sieb
- *(uint16_t (*)[200])&Primzahlen