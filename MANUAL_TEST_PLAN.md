# SwimCoachPad - Manueller Testplan

## Übersicht
Dieser Testplan dient zur systematischen Überprüfung aller Funktionen der SwimCoachPad App. Führen Sie die Tests in der angegebenen Reihenfolge durch und dokumentieren Sie Ihre Ergebnisse.

---

## 📱 **1. APP-START & GRUNDFUNKTIONEN**

### 1.1 App-Start
- [ ] **Test**: App startet ohne Absturz
- [ ] **Erwartung**: App lädt und zeigt ContentView
- [ ] **Feedback**: Dauert lange bis zum start 
  - Startet die App ohne Fehler?
  - Wie schnell lädt die App? nichzt besondrs gut
  - Gibt es Ladezeiten oder Hänger?

### 1.2 Core Data Initialisierung
- [ ] **Test**: Überprüfen Sie die Konsolen-Ausgabe beim Start
- [ ] **Erwartung**: "Core Data stack loaded successfully"
- [ ] **Feedback**:
  - Wird die Core Data Initialisierung erfolgreich gemeldet?
  - Gibt es Fehlermeldungen in der Konsole?
  - Werden Seed-Daten erstellt?

### 1.3 Navigation
- [ ] **Test**: Navigieren Sie durch alle Hauptbereiche
- [ ] **Erwartung**: Alle Buttons funktionieren und führen zu den richtigen Views
- [ ] **Feedback**:
  - Sind alle Navigationselemente sichtbar?
  - Funktioniert die Navigation flüssig?
  - Gibt es tote Links oder Abstürze?

---

## 🏊‍♂️ **2. TRAININGSUHR (TrainingClock)**

### 2.1 Grundfunktionen
- [ ] **Test**: Öffnen Sie die Trainingsuhr
- [ ] **Erwartung**: Große Uhr wird angezeigt mit Minuten und Sekunden
- [ ] **Feedback**:
  - Ist die Uhr groß genug und gut lesbar?
  - Werden Minuten und Sekunden korrekt angezeigt?
  - Ist die Darstellung intuitiv?

### 2.2 Timer-Funktionen
- [ ] **Test**: Starten Sie einen Timer
- [ ] **Erwartung**: Timer läuft und zählt herunter
- [ ] **Feedback**:
  - Funktioniert Start/Stop korrekt?
  - Läuft der Timer präzise?
  - Ist die Anzeige flüssig?

### 2.3 Vollbild-Modus
- [ ] **Test**: Aktivieren Sie den Vollbild-Modus
- [ ] **Erwartung**: App wechselt in Vollbild mit großer Uhr
- [ ] **Feedback**:
  - Funktioniert der Vollbild-Button?
  - Ist die Uhr im Vollbild-Modus groß genug?
  - Funktioniert die Orientierungssperre?
  - Ist der Bildschirm hell genug?

### 2.4 Training-Sessions
- [ ] **Test**: Erstellen Sie eine neue Training-Session
- [ ] **Erwartung**: Session-Editor öffnet sich
- [ ] **Feedback**:
  - Ist der Session-Editor intuitiv?
  - Können Sie Serien hinzufügen?
  - Funktioniert das Speichern?

### 2.5 Multi-Group Timer
- [ ] **Test**: Testen Sie mehrere Gruppen gleichzeitig
- [ ] **Erwartung**: Verschiedene Timer laufen parallel
- [ ] **Feedback**:
  - Funktioniert die Multi-Group-Funktion?
  - Sind die verschiedenen Timer unterscheidbar?
  - Funktioniert das Umschalten zwischen Gruppen?

---

## ⏱️ **3. STOPWATCH**

### 3.1 Grundfunktionen
- [ ] **Test**: Öffnen Sie die Stopwatch
- [ ] **Erwartung**: Stopwatch-Interface wird angezeigt
- [ ] **Feedback**:
  - Ist das Interface übersichtlich?
  - Sind alle Buttons sichtbar und funktional?

### 3.2 Timing-Funktionen
- [ ] **Test**: Starten Sie die Stopwatch
- [ ] **Erwartung**: Zeit läuft und wird angezeigt
- [ ] **Feedback**:
  - Läuft die Zeit präzise?
  - Funktioniert Start/Stop/Reset?
  - Werden Split-Zeiten korrekt erfasst?

### 3.3 Athleten-Management
- [ ] **Test**: Fügen Sie Athleten hinzu
- [ ] **Erwartung**: Athleten werden in der Liste angezeigt
- [ ] **Feedback**:
  - Können Sie Athleten hinzufügen?
  - Werden Athleten korrekt angezeigt?
  - Funktioniert das Bearbeiten/Löschen?

### 3.4 Session-Erstellung
- [ ] **Test**: Erstellen Sie eine neue Session
- [ ] **Erwartung**: Session-Editor öffnet sich
- [ ] **Feedback**:
  - Ist der Editor intuitiv?
  - Können Sie Athleten zur Session hinzufügen?
  - Funktioniert das Speichern?

---

## 🏆 **4. MEET MODE**

### 4.1 Meet-Erstellung
- [ ] **Test**: Erstellen Sie ein neues Meet
- [ ] **Erwartung**: Meet-Editor öffnet sich
- [ ] **Feedback**:
  - Ist der Meet-Editor benutzerfreundlich?
  - Können Sie alle erforderlichen Felder ausfüllen?
  - Funktioniert das Speichern?

### 4.2 Rennen-Management
- [ ] **Test**: Fügen Sie Rennen zum Meet hinzu
- [ ] **Erwartung**: Rennen werden korrekt erstellt
- [ ] **Feedback**:
  - Können Sie verschiedene Rennen-Typen erstellen?
  - Werden Athleten korrekt zugewiesen?
  - Funktioniert die Zeitnahme?

### 4.3 Timing-Interface
- [ ] **Test**: Verwenden Sie das Meet-Timing-Interface
- [ ] **Erwartung**: Timing-Funktionen funktionieren
- [ ] **Feedback**:
  - Ist das Timing-Interface übersichtlich?
  - Funktioniert die Zeitnahme für mehrere Bahnen?
  - Werden Ergebnisse korrekt gespeichert?

---

## 📊 **5. ANALYSE**

### 5.1 Daten-Anzeige
- [ ] **Test**: Öffnen Sie die Analyse-Ansicht
- [ ] **Erwartung**: Analysedaten werden angezeigt
- [ ] **Feedback**:
  - Werden Daten korrekt angezeigt?
  - Sind die Charts lesbar?
  - Funktioniert die Filterung?

### 5.2 Export-Funktionen
- [ ] **Test**: Exportieren Sie Daten
- [ ] **Erwartung**: Export-Funktion funktioniert
- [ ] **Feedback**:
  - Welche Export-Formate sind verfügbar?
  - Funktioniert der Export korrekt?
  - Sind die exportierten Daten vollständig?

---

## 👥 **6. ATHLETEN-MANAGEMENT**

### 6.1 Athleten-Liste
- [ ] **Test**: Öffnen Sie die Athleten-Ansicht
- [ ] **Erwartung**: Liste aller Athleten wird angezeigt
- [ ] **Feedback**:
  - Werden alle Athleten angezeigt?
  - Ist die Liste übersichtlich?
  - Funktioniert die Suche?

### 6.2 Athlet hinzufügen
- [ ] **Test**: Fügen Sie einen neuen Athleten hinzu
- [ ] **Erwartung**: Athlet wird erstellt und angezeigt
- [ ] **Feedback**:
  - Ist das Formular benutzerfreundlich?
  - Werden alle Felder korrekt validiert?
  - Funktioniert das Speichern?

### 6.3 Athlet bearbeiten
- [ ] **Test**: Bearbeiten Sie einen bestehenden Athleten
- [ ] **Erwartung**: Änderungen werden gespeichert
- [ ] **Feedback**:
  - Können Sie alle Felder bearbeiten?
  - Werden Änderungen korrekt gespeichert?
  - Funktioniert das Löschen?

---

## 🎨 **7. DESIGN SYSTEM**

### 7.1 Design System Showcase
- [ ] **Test**: Öffnen Sie die Design System Showcase
- [ ] **Erwartung**: Alle UI-Komponenten werden angezeigt
- [ ] **Feedback**:
  - Werden alle Komponenten korrekt angezeigt?
  - Sind die Farben konsistent?
  - Funktioniert die Interaktivität?

### 7.2 Farben und Typografie
- [ ] **Test**: Überprüfen Sie Farben und Schriftarten
- [ ] **Erwartung**: Konsistente Farben und Typografie
- [ ] **Feedback**:
  - Sind die Farben angenehm und lesbar?
  - Sind die Schriftarten gut lesbar?
  - Funktioniert der Dark/Light Mode?

---

## 🔧 **8. TECHNISCHE ASPEKTE**

### 8.1 Performance
- [ ] **Test**: Testen Sie die App-Performance
- [ ] **Erwartung**: Flüssige Bedienung ohne Hänger
- [ ] **Feedback**:
  - Läuft die App flüssig?
  - Gibt es Verzögerungen bei Navigation?
  - Wie ist die Reaktionszeit bei Timer-Funktionen?

### 8.2 Speicherverbrauch
- [ ] **Test**: Überprüfen Sie den Speicherverbrauch
- [ ] **Erwartung**: Angemessener Speicherverbrauch
- [ ] **Feedback**:
  - Wie hoch ist der Speicherverbrauch?
  - Steigt der Verbrauch bei längerer Nutzung?
  - Gibt es Memory Leaks?

### 8.3 Stabilität
- [ ] **Test**: Testen Sie die App-Stabilität
- [ ] **Erwartung**: Keine Abstürze oder Hänger
- [ ] **Feedback**:
  - Gibt es Abstürze?
  - Hängt die App manchmal?
  - Funktioniert die App nach längerer Nutzung noch?

---

## 📱 **9. GERÄTE-SPEZIFISCHE TESTS**

### 9.1 Orientierung
- [ ] **Test**: Testen Sie verschiedene Orientierungen
- [ ] **Erwartung**: App funktioniert in allen Orientierungen
- [ ] **Feedback**:
  - Funktioniert die App im Querformat?
  - Funktioniert die App im Hochformat?
  - Passt sich das Layout korrekt an?

### 9.2 Bildschirmgrößen
- [ ] **Test**: Testen Sie auf verschiedenen Geräten
- [ ] **Erwartung**: App funktioniert auf allen Bildschirmgrößen
- [ ] **Feedback**:
  - Wie sieht die App auf iPhone SE aus?
  - Wie sieht die App auf iPhone Pro Max aus?
  - Gibt es Layout-Probleme?

### 9.3 Haptisches Feedback
- [ ] **Test**: Testen Sie haptisches Feedback
- [ ] **Erwartung**: Haptisches Feedback funktioniert
- [ ] **Feedback**:
  - Spüren Sie haptisches Feedback bei Buttons?
  - Ist das Feedback angemessen?
  - Funktioniert es bei Timer-Events?

---

## 🎵 **10. AUDIO & BENACHRICHTIGUNGEN**

### 10.1 Audio-Feedback
- [ ] **Test**: Testen Sie Audio-Feedback
- [ ] **Erwartung**: Audio-Feedback funktioniert
- [ ] **Feedback**:
  - Hören Sie Audio-Signale bei Timer-Events?
  - Ist die Lautstärke angemessen?
  - Funktioniert das Audio in verschiedenen Modi?

### 10.2 Benachrichtigungen
- [ ] **Test**: Testen Sie Benachrichtigungen
- [ ] **Erwartung**: Benachrichtigungen funktionieren
- [ ] **Feedback**:
  - Erhalten Sie Benachrichtigungen?
  - Sind die Benachrichtigungen hilfreich?
  - Funktioniert die Konfiguration?

---

## 🔄 **11. DATEN-PERSISTENZ**

### 11.1 Speichern und Laden
- [ ] **Test**: Testen Sie das Speichern von Daten
- [ ] **Erwartung**: Daten werden korrekt gespeichert
- [ ] **Feedback**:
  - Werden Daten korrekt gespeichert?
  - Werden Daten nach App-Neustart geladen?
  - Gibt es Datenverlust?

### 11.2 Backup und Wiederherstellung
- [ ] **Test**: Testen Sie Backup-Funktionen
- [ ] **Erwartung**: Backup funktioniert
- [ ] **Feedback**:
  - Funktioniert das automatische Backup?
  - Können Sie Backups wiederherstellen?
  - Sind die Backup-Daten vollständig?

---

## 🚀 **12. ERWEITERTE FUNKTIONEN**

### 12.1 Vollbild-Trainingsuhr
- [ ] **Test**: Testen Sie alle Vollbild-Funktionen
- [ ] **Erwartung**: Alle Vollbild-Features funktionieren
- [ ] **Feedback**:
  - Funktioniert die Orientierungssperre?
  - Bleibt der Bildschirm an?
  - Funktioniert die Multi-Group-Anzeige?
  - Sind die Kontrollen im Vollbild-Modus zugänglich?

### 12.2 Präzise Timer
- [ ] **Test**: Testen Sie die Timer-Präzision
- [ ] **Erwartung**: Timer sind präzise
- [ ] **Feedback**:
  - Wie präzise sind die Timer?
  - Gibt es Drift bei langen Laufzeiten?
  - Funktioniert die Synchronisation?

### 12.3 Intervall-Anpassungen
- [ ] **Test**: Testen Sie Intervall-Anpassungen
- [ ] **Erwartung**: Anpassungen funktionieren
- [ ] **Feedback**:
  - Können Sie Intervalle anpassen?
  - Werden Anpassungen sofort angewendet?
  - Funktioniert das +/-5s Feature?

---

## 📝 **13. FEEDBACK-SAMMLUNG**

### 13.1 Benutzerfreundlichkeit
- [ ] **Test**: Bewerten Sie die Benutzerfreundlichkeit
- [ ] **Erwartung**: Intuitive Bedienung
- [ ] **Feedback**:
  - Ist die App intuitiv zu bedienen?
  - Sind die Menüs logisch strukturiert?
  - Gibt es verwirrende Elemente?

### 13.2 Funktionalität
- [ ] **Test**: Bewerten Sie die Funktionalität
- [ ] **Erwartung**: Alle Features funktionieren
- [ ] **Feedback**:
  - Welche Features funktionieren gut?
  - Welche Features haben Probleme?
  - Welche Features fehlen?

### 13.3 Design
- [ ] **Test**: Bewerten Sie das Design
- [ ] **Erwartung**: Ansprechendes Design
- [ ] **Feedback**:
  - Gefällt Ihnen das Design?
  - Sind die Farben angemessen?
  - Ist die Typografie lesbar?

---

## 🐛 **14. BUG-REPORTING**

### 14.1 Fehler dokumentieren
Für jeden gefundenen Fehler dokumentieren Sie:

1. **Beschreibung**: Was ist passiert?
2. **Schritte**: Wie können Sie den Fehler reproduzieren?
3. **Erwartetes Verhalten**: Was sollte passieren?
4. **Tatsächliches Verhalten**: Was ist passiert?
5. **Gerät**: Auf welchem Gerät ist der Fehler aufgetreten?
6. **iOS-Version**: Welche iOS-Version verwenden Sie?
7. **Screenshot**: Falls möglich, machen Sie einen Screenshot

### 14.2 Priorität
- **Kritisch**: App stürzt ab oder funktioniert nicht
- **Hoch**: Wichtige Funktionen funktionieren nicht
- **Mittel**: Funktionen funktionieren teilweise
- **Niedrig**: Kosmetische Probleme oder Verbesserungsvorschläge

---

## ✅ **15. TEST-ABSCHLUSS**

### 15.1 Zusammenfassung
- [ ] **Test**: Erstellen Sie eine Test-Zusammenfassung
- [ ] **Erwartung**: Vollständige Dokumentation der Testergebnisse
- [ ] **Feedback**:
  - Welche Bereiche funktionieren gut?
  - Welche Bereiche haben Probleme?
  - Welche Verbesserungen sind nötig?

### 15.2 Empfehlungen
- [ ] **Test**: Geben Sie Empfehlungen
- [ ] **Erwartung**: Konstruktive Verbesserungsvorschläge
- [ ] **Feedback**:
  - Was sollte priorisiert werden?
  - Welche Features sind wichtig?
  - Welche Verbesserungen würden die App deutlich verbessern?

---

## 📋 **TEST-CHECKLISTE**

### Vor dem Testen:
- [ ] App ist auf dem neuesten Stand
- [ ] Testgerät ist bereit
- [ ] Notizen-Möglichkeit vorhanden
- [ ] Screenshot-Funktion verfügbar

### Nach dem Testen:
- [ ] Alle Tests durchgeführt
- [ ] Feedback dokumentiert
- [ ] Bugs gemeldet
- [ ] Testbericht erstellt

---

**Viel Erfolg beim Testen! 🎯**
