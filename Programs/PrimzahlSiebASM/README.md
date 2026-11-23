Analyse Aufgabenstellung: 

In main.s --> nur Kommentare --> Ziel: Beschreibung, was Code machen muss

Alle Primzahlen von 2 bis 1000 herausfinden

Ziel der Aufgabe jetzt: Funktionalität festlegen

Grafische Umsetzung des Speichers

Teilfunktionen: 

1. Sieb 
- Filter Primzahlen
- Ein Feld der Größe 1001 Bytes (Indizes 0 bis 1000)
- Feldindex entspricht der jeweiligen Zahl
- Wert 1 = Zahl ist (noch) als Primzahl markiert
- Wert 0 = Zahl ist gestrichen (keine Primzahl)
- Äußere Schleife: p läuft von 2 bis sqrt(1000) also p <= 31
- Wenn SiebFeld[p] == 1:
    - Innere Schleife: Streiche Vielfache ab p*p (k = p*p; k <= 1000; k += p)
        SiebFeld[k] = 0

2. Abspeichern: 
- Durchlaufen SiebFeld von i = 2 bis 1000
- Wenn SiebFeld[i] == 1; 
    - Schreibe die Zahl i (den Index) in das Ergebnis-Feld 'Primzahl'

-------------------------------------------------

Java Code: 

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

´´´´