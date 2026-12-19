# Rechtliches

## Wer

Kalli wird entwickelt von **Michael Wildenauer**, München.
Kontakt: tippi@mwlr.dev

## Lizenz

Kalli steht unter der **MIT-Lizenz**. Der vollständige Text liegt als `LICENSE`
im Quelltext-Verzeichnis.

Kurz: Nutzung, Änderung und Weitergabe sind erlaubt, auch kommerziell, solange
Urheberhinweis und Lizenztext erhalten bleiben. Die Software wird **ohne jede
Gewährleistung** bereitgestellt.

## Datenschutz

**Kein Server, keine Analyse, keine Absturzberichte an Dritte, keine Werbung,
keine Kennungen.** Netzwerkzugriffe gibt es drei, alle unten vollständig beschrieben:
die Update-Prüfung, den Briefkasten fürs Schreibtischgerät (ab Werk aus) und das
Wetter-Widget (nur wenn du es auf den Schreibtisch legst, ab 0.24.0).

> Bis Version 0.3.1 stand hier „Kalli sendet nichts". Mit der eingebauten
> Update-Funktion (ab 0.4.0) wäre dieser Satz **falsch** geworden. Er ist
> ersetzt, nicht relativiert.

Was Kalli liest:

| Quelle | Zugriff | Zweck |
|---|---|---|
| Kalender (EventKit) | **lesen**; ab 0.16.0 zusätzlich neue Termine **anlegen**, nur über Gnotchis Schnelleingabe | Termine im Raster und in der Tagesliste anzeigen. Ab 0.5.0 zusätzlich URL, Ort und Notizen (nur um darin einen Web-Link für „Link öffnen“ zu finden) sowie deinen Teilnahmestatus (abgelehnte Einladungen bekommen keinen Vollbild-Hinweis). Bestehende Termine werden nie geändert |
| Erinnerungen (EventKit) | lesen, Erledigt-Kennzeichen setzen **und** neue Erinnerungen anlegen (ab 0.10.0, ab 0.16.0 auch über Gnotchis Schnelleingabe) | Aufgaben anzeigen, abhaken und über das „+“ neu anlegen |
| Gnotchi, Schnelleingabe (nur auf diesem Mac, ab 0.16.0) | **empfangen** über dieselbe geprüfte Verbindung wie der Termin, nur von einem echten, signierten Gnotchi | Termin oder Erinnerung anlegen, die du in Gnotchi eintippst (Titel, Zeitpunkt, Art, dringend). Kalli prüft jede Anfrage selbst und löscht per ⌘Z nur einen Eintrag, der in den letzten 30 Sekunden über diesen Weg entstand. Nichts davon wird gespeichert oder protokolliert außer dem Eintrag selbst |
| Briefkasten fürs Schreibtischgerät (Netz, ab 0.17.0) | **senden**, nur wenn du „Schreibtischgerät“ einschaltest und eine eigene Adresse samt Schlüssel einträgst (ab Werk aus) | den nächsten Termin auf einem Gerät am Schreibtisch zeigen. Gesendet werden nur Titel (höchstens 40 Zeichen) und Beginn, per HTTPS an die Adresse, die du einträgst, bei jeder Änderung und alle 5 Minuten. Keine Teilnehmer, Orte, Notizen oder Kalendernamen. Was der Server damit macht, liegt bei dem, der ihn betreibt |
| Widget „Tagesblatt“ (nur auf diesem Mac, ab 0.18.0) | **lesen**, nur wenn du das Widget auf den Schreibtisch legst | Termine und Aufgaben von heute im Widget zeigen, in Groß ab 0.22.0 dazu die nächsten drei offenen Aufgaben, egal an welchem Tag. Das Widget liest Kalender und Erinnerungen selbst, mit der Erlaubnis, die du Kalli gegeben hast, und darf nichts ändern und keine Dateien lesen; Termine und Aufgaben schickt es nirgends hin (Netz nutzt ab 0.24.0 nur das Wetter-Widget). Was es zeigt, zeichnet macOS auf dem Schreibtisch |
| Apple Kalender steuern (ab 0.19.0) | **Ansicht wechseln**, nur beim Klick aufs Widget und mit deiner Erlaubnis „Kalli darf Kalender steuern“ | Kalender in der Tagesansicht von heute öffnen. Kalli liest dabei nichts aus Kalender und ändert keine Termine |
| Widgets bedienen (ab 0.23.0, nur auf diesem Mac) | **ändern**, nur auf deinen Klick im Widget | Ein Knopf im Widget legt einen Befehl in einen Ordner, den nur Kalli und seine Widgets erreichen (App-Group). Kalli prüft ihn und führt ihn aus: Zeiterfassung starten, pausieren, stoppen; eine Erinnerung abhaken; das Fenster für eine neue Aufgabe öffnen; Kalender auf die Woche eines Termins stellen. Für das Zeiterfassungs-Widget legt Kalli dort Projektnamen, Startzeit und Tagessumme ab, keine Kommentare. Nichts davon verlässt den Mac |
| Widget „Wetter“ (Netz, ab 0.24.0) | **abrufen**, nur wenn du das Wetter-Widget auf den Schreibtisch legst, etwa einmal pro Stunde | Wetter für den Ort zeigen, den du in der Widget-Einstellung eintippst. Open-Meteo (OpenMeteo GmbH, Schweiz, `geocoding-api.open-meteo.com`, `api.open-meteo.com`) bekommt per HTTPS den Ortsnamen, die Koordinaten der Ortsmitte (auf ~1 km gerundet) und deine IP-Adresse. Keine Kennung, keine Version, keine Termine. Kalli fragt nicht nach deinem Standort. Was Open-Meteo mit Abrufprotokollen tut, regelt Open-Meteos Datenschutzerklärung |
| Widget „Uhr“ und „Systemwerte“ (nur auf diesem Mac, ab 0.24.0) | **lesen**, nur Zähler des Macs | Uhrzeit; Prozessorlast, Arbeitsspeicher, freien Speicherplatz und Netz-Durchsatz zeigen. Nichts davon wird gespeichert oder verschickt |
| Mitteilungen (macOS) | **schreiben**, nur wenn du sie einschaltest | Hinweis vor einem Termin |
| GitHub (Netz) | **abrufen**, nur für Updates | Nachsehen, ob eine neuere Fassung vorliegt |
| Gnotchi, Termin (nur auf diesem Mac, ab 0.12.0) | **senden**, nur an ein echtes, signiertes Gnotchi, das Kalli vorher über eine geschützte lokale Verbindung geprüft hat | den nächsten Termin 15 Minuten vor Beginn in der Notch zeigen. Gesendet werden nur Titel (höchstens 200 Zeichen), Beginn und Kalenderfarbe des Termins, den die Menüleiste ohnehin zeigt. Gnotchi speichert ihn nicht. Andere Programme können die Verbindung nicht lesen |
| datewlr (nur auf diesem Mac, ab 0.26.0) | **öffnen**, nur wenn datewlr installiert ist und du auf das Widget klickst oder „In datewlr öffnen“ wählst; fest an datewlrs App-Kennung gebunden, keine andere App erhält die Adresse | den Tag oder Termin in datewlr zeigen. Übergeben werden nur Datum, die Kennung des Termins und seine Startzeit, kein Titel. datewlr speichert über diesen Weg nichts. Abschaltbar unter Einstellungen → datewlr |
| Gnotchi (nur auf diesem Mac, ab 0.11.0) | **melden**, nur wenn ein echtes, signiertes Gnotchi ≥ 0.4.0 läuft und dort „Updates der App-Familie“ an ist | „Kalli 0.11.0 bereit“ in der Notch zeigen. Gemeldet werden nur App-Name und Versionsnummer, über eine Systemmeldung, die jedes Programm auf diesem Mac mitlesen kann. Nichts davon verlässt den Mac |

**Was geschrieben wird — vollständig:** das Erledigt-Kennzeichen einer Erinnerung,
nur wenn du das Häkchen anklickst, und ab 0.10.0 eine **neue Erinnerung** in deiner
Standardliste (Titel, Fälligkeit, bei Uhrzeit ein Alarm, bei „Dringend“ die Priorität
„Hoch“), nur wenn du sie über das „+“ sicherst. Kalli legt keine Termine an, ändert
keine bestehenden Erinnerungen außer dem Häkchen, verschiebt nichts und **löscht
nichts** — weder Termine noch Erinnerungen noch Kalender.

Was Kalli speichert: die eigenen Einstellungen in den macOS-UserDefaults unter
`com.kalli.app` — welche Kalender ausgeblendet sind, das Datumsformat, die
Schalter. **Keine Termininhalte.** Ab 0.21.0 kommt die Zeiterfassung dazu: Projektnamen, Zeiten und
Notizen, die du selbst eingibst, liegen als Datei `zeit.json` in „Application Support/Kalli“ auf deinem Mac. Sie
werden nirgends hingeschickt.

### Eine Ausnahme, die du kennen musst: Systemmitteilungen

Ist **„Systemmitteilung vor dem Termin"** eingeschaltet (ab Werk **aus**), gibt
Kalli den **Titel und die Uhrzeit** des Termins an macOS weiter, damit die
Mitteilung erscheinen kann. Folgen, die man wissen sollte:

- macOS **speichert** die geplante Mitteilung bis zur Auslieferung.
- Nach der Auslieferung steht sie in der **Mitteilungszentrale**.
- Je nach deinen macOS-Einstellungen erscheint der Titel auf dem
  **Sperrbildschirm** — also sichtbar, ohne den Mac zu entsperren.

Das bleibt vollständig auf dem Gerät und geht an keinen Server. Neben „Link
öffnen“ (siehe unten) ist es der einzige Fall, in dem ein Termininhalt Kalli
verlässt — deshalb steht er hier und nicht im Kleingedruckten. Wer das nicht will, lässt den Schalter aus; dann
entstehen keine Mitteilungen. Wer ihn will, aber keine Titel auf dem
Sperrbildschirm: macOS-Einstellungen → Mitteilungen → Kalli → **Vorschau
anzeigen: Wenn entsperrt**.

Die Mitteilungs-Berechtigung wird **erst beim Einschalten** erfragt, nie beim
Start, und kann jederzeit in den Systemeinstellungen entzogen werden.

### Vollbild-Hinweis und „Link öffnen“ (ab 0.5.0)

Ist **„Vollbild-Hinweis vor dem Termin“** eingeschaltet (ab Werk **aus**), zeigt
Kalli Titel und Uhrzeit groß auf den Bildschirmen, die du unter „Zeigen auf“
wählst (ab Werk **alle**, seit 0.8.0 auch nur der Hauptbildschirm oder nur die
anderen). Wer gerade einen dieser Bildschirme teilt oder präsentiert, zeigt
diesen Titel damit auch den anderen.

Steht im Termin ein Web-Link, bietet der Hinweis **„Link öffnen“** an. Erst **auf
deinen Klick** übergibt Kalli diese eine Adresse an deinen Standardbrowser. Kalli
selbst ruft sie nicht ab. Geöffnet werden nur `http`- und `https`-Adressen, denn
Einladungen können von Fremden stammen, und andere Adressarten könnten Programme
starten. Der Knopf nennt immer die echte Zieladresse (z. B. „zoom.us“).

### Netzwerkzugriff: die Update-Prüfung

Kalli kann nachsehen, ob eine neuere Fassung vorliegt. Dazu ruft es zwei
Adressen bei GitHub ab:

- `raw.githubusercontent.com` — eine kleine Textdatei mit der neuesten
  Versionsnummer
- `github.com` — nur wenn du ein Update installierst: die Programmdatei selbst

**Was GitHub dabei sieht**, wie bei jedem Aufruf einer Webadresse: deine
**IP-Adresse**, den Zeitpunkt und einen Programmkenner, aus dem sich die
installierte Version ablesen lässt. Kalli sendet **nichts darüber hinaus** —
keine Kennung, keine Kalenderdaten, keine Statistik. Es gibt keinen Server von
Michael Wildenauer; GitHub ist die Bezugsquelle, nicht ein Auswertungsdienst.
Was GitHub mit Abrufprotokollen tut, regeln GitHubs eigene
Datenschutzbestimmungen.

**Ab Werk ist die automatische Suche AUS.** Beim ersten Mal fragt Kalli, ob es
selbständig nachsehen darf — sagst du nein, findet **kein** Netzwerkzugriff
statt, außer du drückst den Knopf „Nach Updates suchen" von Hand. Die
Entscheidung lässt sich jederzeit ändern.

**Wie sichergestellt ist, dass ein Update echt ist:** Jedes Update trägt zwei
Signaturen — eine Signatur des Archivs (EdDSA) mit einem Schlüssel, dessen
öffentlicher Teil in Kalli eingebaut ist, und Apples Developer-ID-Signatur der
App. Beide werden geprüft, **bevor** irgendetwas ersetzt wird.

Die Update-Komponente Sparkle akzeptiert ein Update grundsätzlich schon dann,
wenn **eine** der beiden Prüfungen besteht — so bleibt ein Schlüsselwechsel
möglich. Bis Version 0.4.9 stand hier, dass Kalli abbricht, sobald eine
fehlschlägt; das war falsch. In den Versionen danach ist die Archiv-Signatur
**Pflicht**: Ohne gültige EdDSA-Signatur wird ein Update nicht einmal entpackt.
Die App-Signatur muss unversehrt sein, darf aber von einem anderen Zertifikat
stammen. Das gilt für Updates, die **aus** einer solchen Version heraus
installiert werden — das Update auf sie selbst prüft noch nach den alten Regeln.

**Kein Doppel-Alarm:** Kalli meldet nur Termine, die im Kalender keinen eigenen
Alarm tragen.

Alle Daten bleiben auf dem Gerät. Der Zugriff auf Kalender und Erinnerungen
wird von macOS verwaltet und kann jederzeit in den Systemeinstellungen unter
*Datenschutz & Sicherheit* entzogen werden.

## Keine Gewährleistung

Kalli ist ein privates Werkzeug, kein Produkt mit Supportzusage. Es kann Fehler
enthalten, Termine falsch darstellen oder unerwartet beenden.

**Verlasse dich für wichtige Termine nicht allein auf Kalli.** Maßgeblich sind
immer die Kalender- und die Erinnerungen-App von Apple. Kalli ist im
Wesentlichen eine Ansicht darauf; die einzigen Änderungen, die es vornimmt, sind
das Abhaken einer Erinnerung auf deinen Klick hin, das Planen von
Systemmitteilungen und das Installieren eines Updates — die letzten beiden nur,
falls eingeschaltet bzw. von dir bestätigt.

**Verlasse dich für wichtige Termine auch nicht allein auf Kallis Hinweise.**
Eine Mitteilung kann ausbleiben, wenn der Mac aus ist, schläft, „Nicht stören"
aktiv ist oder die Berechtigung entzogen wurde.

## Verwendete Fremdsoftware

**Eine Komponente:** **Sparkle** (MIT-Lizenz) für die Update-Funktion.
Urheberhinweis und vollständiger Lizenztext liegen in
`THIRD-PARTY-LICENSES.md` — im Quelltext-Verzeichnis **und in der App** unter
Einstellungen → Hilfe → Fremdcode. Das ausgelieferte Sparkle-Framework bringt
selbst keine Lizenzdatei mit; Kalli führt sie deshalb mit, weil die Lizenz das
für Auslieferungen verlangt.

Sonst ausschließlich Apples eigene Frameworks (SwiftUI, AppKit, EventKit,
UserNotifications, ServiceManagement).

> Bis Version 0.3.1 stand hier „Keine". Das war bis dahin richtig.

## Marken

**Calendr** und **Dato** werden in der Dokumentation als Vergleich genannt.
Beide sind Werke ihrer jeweiligen Urheber und stehen in keiner Verbindung zu
Kalli. Kalli enthält keinen Code aus diesen Projekten.

macOS, EventKit und Liquid Glass sind Marken bzw. Technologien der Apple Inc.
