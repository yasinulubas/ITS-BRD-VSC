# Praktikum 7 – Stoppuhr

Implementierung einer Stoppuhr mit einer Auflösung von **1/100 Sekunde** (`10 ms`). Verschiedene Zustände: `INIT`, `RUNNING`, `HOLD`, Tastersteuer durch: `S5`, `S6`, `S7` und LED-Statusanzeige `D8`, `D9`.

---

## Aufgabenanalyse & Funktionsübersicht

* **Zeitauflösung:** `1/100 s` (`10 ms` Tick-Intervall).
* **Hintergrundbetrieb bei `HOLD`:** Im Zustand `HOLD` wird die angehaltene Zeit auf der Anzeige festgehalten, während die interne Zeitmessung bzw. der Zähler im Hintergrund weiterläuft. Beim Zurückkehren in `RUNNING` wird wieder die aktuelle Zeit angezeigt.
* **Reset-Verhalten (`S5`):** Ein Druck auf `S5` setzt die Uhr in den Zustand `INIT` zurück (und startet die Zeitmessung bzw. Anzeige neu bei `0`).

---

## Zustandsautomat (State Machine)

| Aktueller Zustand | Taster-Eingabe | Nächster Zustand | Aktion / Verhalten |
| :--- | :---: | :---: | :--- |
| **`INIT`** | `S7` | **`RUNNING`** | Startet / aktiviert die Zeitmessung und Anzeige |
| **`RUNNING`** | `S6` | **`HOLD`** | Friert die angezeigte Zeit ein; Zeit läuft im Hintergrund weiter |
| **`RUNNING`** | `S5` | **`INIT`** | Setzt die Uhr zurück (`INIT`) |
| **`HOLD`** | `S7` | **`RUNNING`** | Zeigt wieder die aktuelle (im Hintergrund weitergelaufene) Zeit an |
| **`HOLD`** | `S5` | **`INIT`** | Restart / Reset zurück in den Zustand `INIT` |

---

## Bedienelemente & Status-LEDs

### Taster
* **`S5`:** Reset / Restart in den Zustand `INIT` (aus `RUNNING` oder `HOLD`).
* **`S6`:** Wechsel von `RUNNING` in den Zustand `HOLD` (Anzeige anhalten).
* **`S7`:** Start aus `INIT` in `RUNNING` bzw. Fortsetzen der Anzeige aus `HOLD` in `RUNNING`.

### LEDs
* **`D8`:** Leuchtet, wenn eine Zeitmessung aktiv ist (`RUNNING` und `HOLD`).
* **`D9`:** Leuchtet im Zustand `HOLD` (Anzeige angehalten).

---

## Technische Umsetzung

### 1. Zeitmessung & Genauigkeit
* Der Hardware-Zähler unter **`TIMER`** zählt mit `100.000` Schritten pro Sekunde (`10 µs` pro Tick).
* Interne Zitvariablen werden mit `10 µs` Auflösung geführt
* Mit einer Funktion wie `UpdateClk` lässt sich die seit dem letzten Schleifendurchlauf vergangene Differenz bestimmen und zur gemessenen Zeit addieren.
* Bei der Umrechnung in Minuten (`mm`), Sekunden (`ss`) und Hundertstel (`nn`). Zum Beispiel: 1 Hunderstelsekunde (10 ms) = 1.000 Schritte des 10 µs Zählers (1.000 x 10 µs = 10.000 µs = 10 ms)

12.345.000 Schritte (10 µs) = 123,45 Sekunden = 2 Minuten, 3 Sekunden und 45 Hundertstel

### 2. Hauptschleife (`SuperLoop`)
Nach der Hardware-Initialisierung (`initITSboard`) läuft das Programm in einer Endlosschleife (`SuperLoop`):
1. Vergangene Zeit seit dem letzten Durchlauf erfassen und ggf. zur laufenden Zeit addieren.
2. Tasterzustand einlesen (`S5`, `S6`, `S7`) und Tastendrücke erkennen.
3. Zustand der Teilfunktionen aktualisieren (`INIT`, `RUNNING`, `HOLD`).
4. Im Zustand `INIT` die gemessene Zeit auf `0` setzen.
5. LEDs `D8` und `D9` passend zum aktuellen Zustand setzen/löschen.
6. Außerhalb von `HOLD` (oder bei Zustandswechsel) die Zeit auf dem TFT aktualisieren.

### 3. Display-Ansteuerung
* Zeichenketten mit `lcdPrintS` (`R0` = Adresse des Strings) und einzelne Zeichen/Ziffern mit `lcdPrintC` (`R0` = ASCII-Wert) ausgeben.

### 4. Unterprogramme & Schnittstellen
* Jedes Unterprogramm übernimmt genau eine klar beschreibbare Aufgabe.
* Übergabe und Rückgabe erfolgen über Register `R0`–`R3` und werden am Unterprogramm dokumentiert.
* `R14` (`LR`) wird durch `BL` gesetzt und im Unterprogramm nicht verändert; geschachtelte `BL`-Aufrufe ohne `LR`-Sicherung werden vermieden.
