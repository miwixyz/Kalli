# Changelog

Alle nennenswerten Änderungen an Kalli.

## [0.26.1] — 2026-12-20

### Behoben

- **Klick auf einen Termin im Menüleisten-Fenster** öffnet ihn in datewlr (bisher tat ein Linksklick nichts,
  nur der Rechtsklick bot „In datewlr öffnen“). Ohne datewlr oder bei abgewähltem Schalter bleibt alles wie bisher.

## [0.26.0] — 2026-12-19

Zusammenarbeit mit datewlr, der großen Kalender-App der Familie.

### Neu

- **In datewlr öffnen**: Ist datewlr installiert, öffnen Klicks aufs Tagesblatt-Widget datewlr statt Apple
  Kalender, ein Termin direkt mit Details. Im Popover per Rechtsklick auf Termin oder Tag. Abschaltbar unter
  Einstellungen → datewlr; ohne datewlr bleibt alles wie bisher.

## [0.25.0] — 2026-12-03

Kalendergruppen: zwischen „Arbeit“ und „Privat“ mit einem Klick wechseln.

### Neu

- **Kalendergruppen**: Eine Gruppe merkt sich, welche Kalender und Erinnerungslisten abgewählt sind, zum Beispiel
  „Arbeit“ und „Privat“. Anlegen unter Einstellungen → Kalender → Gruppen („Aktuelle Auswahl als neue Gruppe
  sichern“), umschalten unten im Popover oder mit command 1 bis 9. Raster, Tagesliste, Leiste und Hinweise folgen
  sofort. Häkchen in den Einstellungen ändern die gerade aktive Gruppe mit. Ein neu hinzugekommener Kalender
  erscheint in jeder Gruppe, bis er dort abgewählt wird. Höchstens neun Gruppen. Vorbild: der Menüleisten-Kalender
  „Practical“.

## [0.24.1] — 2026-12-02

Wartungs-Release: Der Baustein für Updates (Sparkle) ist auf Version 2.10.1 aktualisiert.

### Behoben

- In seltenen Fällen konnte ein Update zu früh installiert werden, wenn der Ordner mit dem Update Umlaute im Namen
  hatte. Der Fehler lag in Sparkle und ist dort behoben.

### Intern

- Sparkle 2.10.0 → 2.10.1 (`project.yml`, `Package.resolved`).

## [0.24.0] — 2026-12-01

Drei neue Widgets im Glas-Look: Uhr, Wetter und Systemwerte.

### Neu

- **Widget „Uhr“** (Klein, Mittel, Groß): Stunde und Minute in LED-Ziffern, außen wandert die Sekunde als Punkt
  durch einen Ring aus 60 Punkten. Wie oft macOS ein Widget neu zeichnet, entscheidet das System; die Sekunde springt
  deshalb meist in Schritten von etwa zwei Sekunden. In Mittel stehen daneben Wochentag, Tag, Monat und
  Kalenderwoche.
- **Widget „Wetter“** (Klein, Mittel): Temperatur, Ort, Wetterlage, Höchst- und Tiefstwert, im Ring die Stunden des
  Tages, Stunden mit Regen leuchten stärker. Mittel zeigt dazu die nächsten fünf Tage. Den Ort tippst du in der
  Widget-Einstellung ein (Rechtsklick aufs Widget → „Wetter bearbeiten“), Kalli fragt nicht nach deinem Standort. Die
  Daten kommen von Open-Meteo, etwa einmal pro Stunde.
- **Widget „Systemwerte“** (Klein, Mittel): Prozessorlast, belegter Arbeitsspeicher, freier Speicherplatz und
  Netzwerk-Durchsatz dieses Macs, jede Minute neu. Eigene Spielart des Glas-Looks: vier Glas-Kacheln mit großen
  LED-Zahlen und einem Punkte-Pegel darunter; beim Netz zeigt der Pegel logarithmisch, wie viel gerade durchgeht.
  Wird es eng (über 85 % Last bzw. Belegung, weniger als 10 % frei), leuchtet der Pegel bernsteinfarben.

### Geändert

- **Großes Tagesblatt-Widget zeigt drei Termine** statt zwei; die Aufgaben darunter bleiben.
- **Termintitel im Tagesblatt-Widget größer**, in einer Zeile; ein langer Titel endet mit „…“ statt umzubrechen
  und kleiner zu werden. Temperatur und Lüfter gibt macOS einem Widget nicht.

### Datenschutz

- Das Wetter-Widget ist nach der Update-Prüfung und dem (ab Werk ausgeschalteten) Briefkasten der dritte Netzzugriff.
  Open-Meteo bekommt den Ortsnamen, die Koordinaten der Ortsmitte und deine IP-Adresse, sonst nichts: keine Kennung,
  keine Version, keine Termine. Ohne Wetter-Widget auf dem Schreibtisch geht nichts dorthin, auch das Durchblättern
  der Widget-Auswahl nicht.

### Intern

- Nur die Widget-Erweiterung bekommt Netz (ausgehend), für das Wetter. Flüchtige Sitzung ohne Cookies und
  Zwischenspeicher, `User-Agent: Kalli` ohne Version, Koordinaten auf zwei Nachkommastellen, Antworten streng gelesen
  und auf 64 KB begrenzt (K5 in `docs/SECURE-DESIGN.md`).
- Systemwerte aus Mach-Zählern und Schnittstellenzählern, „Benutzter Speicher“ wie die Aktivitätsanzeige; Netz zählt
  nur echte Netzwerkkarten (`en…`), kein VPN doppelt. Reine Logik in `Systemwerte.swift` und `Wetter.swift`, mit Tests.

## [0.23.0] — 2026-12-01

Widget für die Zeiterfassung, und das Tagesblatt-Widget lässt sich bedienen.

### Neu

- **Widget „Zeiterfassung“** (Klein und Mittel): Das laufende Projekt mit mitlaufender Zeit, dazu Pause bzw.
  Fortsetzen und Stopp. Mittel zeigt die drei zuletzt genutzten Projekte zum Starten und die Summe von heute.
- **Tagesblatt-Widget bedienen:** In Groß hakst du Aufgaben direkt im Widget ab, und das „+“ öffnet ein kleines
  Fenster für eine neue Aufgabe mit Tag, Uhrzeit und „Dringend“ (Text eintippen geht in einem Widget nicht). Ein Klick
  auf einen Termin zeigt in Apple Kalender die Woche des Termins.

### Geändert

- Ein Klick auf das Tagesblatt-Widget öffnet Apple Kalender in der Woche statt am Tag.

### Intern

- Widget und Kalli teilen sich einen Ordner (App-Group). Knöpfe im Widget legen dort einen Befehl ab, Kalli prüft ihn
  streng und führt ihn aus. Bewusst keine `kalli://`-Links dafür: Die könnte jede Webseite öffnen (K4 in
  `docs/SECURE-DESIGN.md`).
- Protokollzeilen je Widget-Knopf (Kategorie `widget-befehl`) und beim Termin-Klick (gefunden, wiederkehrend), ohne
  Titel. Serientermine öffnet Kalli über Kalenders eigenen Link auf das Vorkommen.

## [0.22.1] — 2026-12-01

Das Tagesblatt-Widget bleibt seltener ausgegraut hängen.

### Behoben

- **Widget zeigte ausgegraute Platzhalter:** Nach einem Update, einem Neustart oder dem Aufwachen
  blieb das Tagesblatt-Widget manchmal bis zu einer Stunde grau, obwohl die Termine schon gelesen
  waren. Kalli lässt das Widget jetzt 30 Sekunden nach dem Start und nach dem Aufwachen ein zweites
  Mal zeichnen. Hängt es trotzdem einmal, hilft es, Kalli zu beenden und neu zu öffnen.

### Intern

- `WidgetRefresh`: zweites Neuladen mit Abstand. Messung und Ursache im Kommentar.

## [0.22.0] — 2026-12-01

Das große Tagesblatt-Widget zeigt die nächsten drei Aufgaben.

### Neu

- **Widget Tagesblatt, Groß:** Unter den Terminen stehen jetzt die nächsten drei offenen Aufgaben aus
  Erinnerungen, auch überfällige, kommende und solche ohne Datum. Rechts steht, wann sie fällig sind
  („ÜBERFÄLLIG“, Uhrzeit, „MORGEN“, Wochentag oder Datum). Die Terminzeilen zeigen dafür zwei Termine.

### Intern

- `NextTasks` (rein, mit Tests) wählt die Aufgaben und beschriftet die Fälligkeit.

## [0.21.2] — 2026-11-28

Neues Menüleistensymbol.

### Geändert

- **Menüleiste:** Kallis Symbol ist jetzt ein Kalenderblatt mit zwei Ringen, die Tageszahl steht im Blatt. Bisher
  hatte Kalli dieselbe Kopfform mit Ohren wie die anderen Apps der Familie, nebeneinander waren sie kaum zu
  unterscheiden. Läuft eine Zeiterfassung, steht im Blatt das Abspielzeichen, bei Pause zwei Striche.

## [0.21.1] — 2026-11-28

Zwei Fehler der Zeiterfassung aus 0.21.0.

### Behoben

- **Übersicht im Reiter „Zeit“ war leer:** Unter „Woche“ und „Monat“ stand nur die Summe, die Projekte und die
  einzelnen Timer mit Kommentar fehlten. Die Liste fiel auf Höhe 0 zusammen. Jetzt steht sie da, nach Projekt
  gruppiert, und ein Klick auf einen Timer öffnet ihn zum Ändern.
- **Projekt anklicken:** Ein Klick auf die Projektzeile startet und stoppt jetzt den Timer, nicht nur der
  Abspielknopf.

## [0.21.0] — 2026-11-28

Zeiterfassung aus MacStd, damit eine App genügt.

### Neu

- **Reiter „Zeit“ im Popover** (neben „Kalender“): Projekte anlegen, umbenennen, löschen; Erfassung mit dem
  Abspielknopf starten und stoppen, Pause und Weiter; die laufende Zeit steht groß im Reiter.
- **Menüleiste:** Läuft eine Erfassung, zeigt das Kopf-Symbol ein Abspielzeichen statt der Tageszahl und die
  Netto-Laufzeit („1:05“) steht vorn; bei Pause zwei Striche, die Zeit steht still.
- **Kommentar zum Timer:** Während eine Erfassung läuft, steht ein Feld „Kommentar“ im Reiter; der Text wandert beim
  Stoppen in den Eintrag. Mehrere Timer im selben Projekt sind einfach mehrere Einträge, jeder mit eigenem Kommentar.
- **Übersicht Woche/Monat** nach Projekt gruppiert, darunter die einzelnen Timer mit Kommentar; ein Eintrag lässt sich nachträglich bearbeiten
  (Projekt, Von/Bis, Notiz, Pausen) oder löschen.
- **Export** des angezeigten Zeitraums als CSV (Semikolon, Excel-tauglich) oder Markdown.
- **Ton** beim Starten und Stoppen per Knopf (`zeit.caf`), ab Werk aus, Schalter im Reiter.
- Dauern unter einer Minute stehen in Sekunden („20 s“) statt als „0:00“.
- Eine laufende Erfassung steht sofort in der Datei und übersteht Absturz, Abmelden und Ausschalten. „Beenden“
  von Kalli bucht sie bis jetzt als Eintrag.

### Intern

- `Kalli/Zeit/` (Modell, Speicher, Logik, Export, Ton), Oberfläche `ZeitView` und `ZeitEintragEditor`.
  Datei `zeit.json` in „Application Support/Kalli“, im Format von MacStd (Schema 3).
- Eine unlesbare `zeit.json` wird nicht überschrieben, sondern als `zeit-defekt-<Zeit>.json` zur Seite gelegt und
  gemeldet (in MacStd ging sie beim nächsten Speichern still verloren).
- Die Bild-Testkopie bekommt einen eigenen Zeit-Ordner (nach ihrer Kennung); der Selbsttest hat den Schritt
  „Zeiterfassung“, `kallictl snapshot zeit` zeigt den Reiter mit Beispieldaten.
- Nicht übernommen aus MacStd: PDF- und TXT-Export, eigener Dock-Modus, eigene Hell/Dunkel-Wahl.

## [0.20.0] — 2026-11-27

Kalli bekommt die Glas-Sprache der App-Familie (wie Knippi 0.7.0).

### Geändert

- **Neuer Popover-Hintergrund:** ein ruhig lebender Verlauf mit leichtem Glühen im Kalli-Indigo
  statt getöntem Glas. Er ist deckend, ein buntes Schreibtischbild färbt das Popover nicht mehr ein.
  Bei „Bewegung reduzieren“ steht er still. Bei „Transparenz reduzieren“ und „Kontrast erhöhen“
  ist er ein fester Verlauf.
- **Schwebende Glas-Inseln:** Kopfzeile (Monat, Zurück/Heute/Weiter) und Fußleiste (Zahnrad,
  Hell/Dunkel, Updates, Beenden) liegen je in einer Glaskapsel. Die Reiter der Einstellungen
  sind ebenfalls eine Glaskapsel.
- **Leuchtende Akzent-Pille:** Der gewählte Reiter und der heutige Tag im Monatsraster tragen
  dieselbe Pille im Akzent, mit weißer Schrift.
- **Feste Karten:** Monatsraster, Tagesliste und die Gruppen der Einstellungen liegen auf
  Karten mit feinem Rand und weichem Schatten.

### Intern

- `Kalli/UI/FamilyGlassKit.swift` (neu) ist eine Kopie des Glas-Kits aus der Vault-Vorlage
  „App-Familie Design-System“. `Kalli/UI/FamilyTheme.swift` wurde auf die aktuelle Vorlage
  gebracht (mit `accentFill`). Das Testziel kompiliert das Kit mit.
- `Kalli/UI/PopoverChrome.swift` (neu): `popoverChrome()` und `familyContentCard()`.
  Die Insel-Lichter des Kits sind bewusst nicht im Popover: Sie sind für große Fenster bemessen
  und wurden im 360 pt breiten Popover zu einem dunklen Schrägbalken.
- Die Bild-Testkopie zeigt Einstellungen und Hilfe auf demselben Hintergrund wie das Popover.
- SwiftLint: `FamilyGlassKit.swift` ausgenommen (Vorlagen-Kopie), Fußleiste von `PopoverView` in eine
  Erweiterung verschoben (Typ-Rumpf unter 350 Zeilen).

## [0.19.0] — 2026-11-27

Ein Klick aufs Tagesblatt-Widget öffnet Apple Kalender am heutigen Tag, dazu ein Ton zum
Vollbild-Hinweis und das neue App-Symbol der App-Familie.

### Behoben

- **Klick aufs Tagesblatt-Widget tat nichts:** Er öffnet jetzt Apple Kalender in der Tagesansicht
  von heute. Beim ersten Klick fragt macOS, ob Kalli Kalender steuern darf. Springt Kalender nicht
  auf heute: Systemeinstellungen → Datenschutz & Sicherheit → Automation → Kalli → Kalender
  einschalten. Kalli liest oder ändert dabei nichts in Kalender.

### Neu

- **Ton zum Hinweis (ab Werk aus):** Einstellungen → Menüleiste → Vollbild-Hinweis → „Ton zum
  Hinweis“. Kallis kurzer Ton aus der App-Familie (Blatt-Schnippen mit Ton, 0,24 s), sobald der
  Vollbild-Hinweis erscheint, auch beim „Zum Beginn nochmal“. Die Systemmitteilung behält ihren
  eigenen Ton.

### Geändert

- **Neues App-Symbol:** das Kalli-Maskottchen der App-Familie statt des Glas-Symbols, in derselben
  Geometrie wie Tippi, TippAI und Seam (Squircle 1000 × 1000 im 1024er-Feld, transparente Ecken).
  Das Menüleisten-Symbol bleibt: Es trägt die Tageszahl und ist damit Information, kein festes Symbol.

### Intern

- `Kalli/App/CalendarToday.swift`: URL-Schema `kalli:`, angenommen wird nur `kalli://kalender-heute`;
  festes AppleScript an Apple Kalender (60 s Zeitlimit, eigene Warteschlange), danach
  `yieldActivation` + `NSWorkspace`, damit Kalender nach vorn kommt. Neue Berechtigung
  `com.apple.security.automation.apple-events` mit `NSAppleEventsUsageDescription`.
  Sicherheitsentwurf K3 in `docs/SECURE-DESIGN.md`.
- `Kalli/Core/AlertSound.swift` spielt `Kalli/Resources/kalli.caf` per `NSSound`; fehlende oder
  unlesbare Datei → `Logger` `.notice` (Kategorie `ton`). Ausgelöst in `FullScreenAlerts.fire`
  nach `presenter.show`, Einstellung `fullScreenSound` (Schlüssel `fullScreenSound`).
- `scripts/make-icon.py` baut aus der freigestellten Familien-Vorlage
  (`assets/Kalli-App_Icon-quelle.png`), schneidet den grauen Schattensaum unten ab; alte Vorlage
  nach `design/Kalli-App_Icon-alt.jpg`.

## [0.18.0] — 2026-11-26

Das Tagesblatt als Widget und im Punkti-Look, und es passt auf kleine Bildschirme.

### Neu

- **Tagesblatt als Widget:** Rechtsklick auf den Schreibtisch → „Widgets bearbeiten“ → Kalli →
  „Tagesblatt“, in Klein, Mittel und Groß. Im Glas-Look der Punkti-Widgets: Glasscheibe mit
  Tagesring und LED-Tageszahl, die anstehenden Termine und Aufgaben von heute mit LED-Uhrzeit,
  in Groß dazu der Monat. Nur anzeigend; liest Kalender und Erinnerungen lokal mit Kallis
  Erlaubnis, nichts verlässt den Mac.

- **Tagesblatt im Punkti-Look:** Einstellungen → Ansicht → Tagesblatt → Aussehen „Punkti“. Dunkles
  Glas wie die Punkti-Widgets, Tagesring mit LED-Tageszahl, Monat daneben, alle Einträge des Tages
  mit LED-Uhrzeit; heute steht oben, was läuft oder ansteht. Blättern mit ‹ HEUTE ›, Aufgaben abhakbar.

### Verbessert

- **Tagesblatt auf kleinen Bildschirmen:** Ist der Bildschirm niedriger als das Blatt, wird es
  so weit verkleinert, dass es ganz draufpasst (vorher war es unten abgeschnitten). Auch nach
  dem Umstecken eines Bildschirms und nach dem Ziehen auf einen anderen.

### Intern

- Neue Widget-Erweiterung `KalliWidget` (Sandbox, nur lesender Kalender- und
  Erinnerungszugriff). `release.sh` prüft, dass sie mit Sandbox signiert im Paket liegt;
  `dev-signed.sh` signiert sie mit eigenen Rechten nach.
- `bild-test.sh`: Die Bild-Testkopie enthält die Widget-Erweiterung nicht (kein Kalenderzugriff, keine zweite Widget-Quelle).
- Punkti-Bausteine (`PunktiStyle.swift`, `PunktiDayParts.swift`) teilen sich Widget und Fenster.
- Kalli lädt das Widget beim Start neu (sonst bis zu einer Stunde alter Stand nach einem Update).
- `AgendaGroupKind` aus `Preferences.swift` in eine eigene Datei verschoben (unverändert),
  damit das Widget es ohne die Einstellungen nutzen kann.

## [0.17.0] — 2026-11-22

Der nächste Termin auch auf einem Schreibtischgerät.

### Neu

- **Nächster Termin fürs Schreibtischgerät:** Einstellungen → Menüleiste → „Schreibtischgerät“.
  Kalli legt den Termin, den die Menüleiste als nächsten kennt, in einem eigenen Briefkasten ab
  (ein kleiner Server, den du selbst betreibst, Adresse und Schlüssel trägst du ein). Ein Gerät
  auf dem Schreibtisch holt ihn dort ab und zeigt ihn an. Gesendet werden nur Titel (höchstens
  40 Zeichen) und Beginn, bei jeder Änderung und alle 5 Minuten. Keine Teilnehmer, Orte, Notizen
  oder Kalendernamen. Ganztägige Termine und Erinnerungen nicht. Ab Werk aus.
- Der Schlüssel liegt in einem eigenen Eintrag im Schlüsselbund, nicht in den Einstellungen.
  Kalli folgt keiner Weiterleitung, damit der Schlüssel nie an eine andere Adresse geht, und
  zeigt unter dem Schalter, ob das letzte Senden geklappt hat.

### Intern

- Einstellungsgruppe „Schreibtischgerät“ in eigener Datei (`KumikiTerminSettings.swift`), weil
  `SettingsView.swift` sonst über der Längengrenze des Lint lag.

## [0.16.0] — 2026-11-19

Neue Termine und Erinnerungen direkt aus der Notch, mit Gnotchi ab 0.40.0.

### Neu

- **Schnelleingabe aus Gnotchi:** Gnotchi hat eine Eingabezeile in der Notch für Termine und
  Erinnerungen in Alltagssprache („Zahnarzt morgen 15 Uhr“). Gespeichert wird über Kalli, denn
  Gnotchi selbst hat keinen Zugriff auf Kalender und Erinnerungen. Termine landen im
  Standardkalender für neue Termine, Erinnerungen wie bei „Neue Erinnerung“ in der Standardliste.
  Kalli liest jeden Eintrag nach dem Speichern noch einmal nach und meldet erst dann „gespeichert“.
  ⌘Z direkt danach nimmt den Eintrag über Kalli wieder zurück, aber nur, solange er frisch ist
  (30 Sekunden) und über diesen Weg angelegt wurde.
- **Kalli prüft jede Anfrage selbst** und vertraut Gnotchi nicht blind: Titel 1 bis 200 Zeichen
  ohne Steuerzeichen, Beginn zwischen gestern und in fünf Jahren, Termine höchstens 24 Stunden,
  höchstens 20 Einträge pro Minute. Abgelehntes kommt mit Grund zurück. Ins Protokoll kommt nur
  Art und Ergebnis, nie der Titel (Sicherheitsentwurf K2).

## [0.15.3] — 2026-11-18

Zwei Fehler im Popover behoben, beide gemessen.

### Behoben

- **Popover passt auf den Bildschirm:** Bei großer Schrift und vollem Tag wurde das Popover
  höher als ein kleiner Bildschirm (gemessen 1.167 pt), die Zeile mit Einstellungen und
  Beenden lag dann außerhalb. Die Tagesliste wird jetzt so weit gekürzt und gescrollt, dass
  das Popover auf den Bildschirm passt, auf dem es aufgeht.
- **Nach einem Tageswechsel zeigt Kalli heute:** Der zuletzt angeklickte Tag blieb über
  Nacht markiert, morgens stand noch die Liste von gestern. Kalli springt jetzt beim ersten
  Öffnen eines neuen Tages auf heute; am selben Tag bleibt der angeklickte Tag stehen.

## [0.15.2] — 2026-11-18

Sechs Fehler aus einer Gesamtprüfung behoben, dazu Bedienhilfen im Monatsraster.

### Behoben

- **Neue Erinnerung:** Ein Datum, das keines ist („31.2.“, „Version 0.15.“) oder schon
  vorbei ist („Rechnung vom 12.03.2024“), bleibt jetzt im Titel stehen, statt still daraus
  zu verschwinden.
- **Abgelehnte Einladungen** erscheinen nicht mehr als nächster Termin in der Menüleiste
  und bei Gnotchi und bekommen keine Mitteilung mehr.
- **Vollbild-Hinweis:** Verschiebst du eine dringende Erinnerung, nachdem ihr Hinweis
  erschienen ist, kommt er zur neuen Zeit noch einmal.
- **Aufgaben des Tages:** Passt das Fenster an der gemerkten Stelle nicht ganz auf den
  Bildschirm (an Tagen mit mehr Aufgaben), wird es dort hineingeschoben, statt nach oben
  links zu springen.
- **Berechtigung Erinnerungen:** Der Text im macOS-Dialog und in der Hilfe sagt jetzt, dass
  Kalli auch neue Erinnerungen anlegt.

### Bedienhilfen

- **Monatsraster:** VoiceOver liest jeden Tag mit Datum und „Einträge vorhanden“ vor und
  kann ihn auswählen. Die Pfeiltasten verschieben den gewählten Tag.

## [0.15.1] — 2026-11-18

Das Aufgaben-Fenster steht den Mitteilungen von macOS nicht mehr im Weg.

### Geändert

- **Aufgaben des Tages:** Das Fenster erscheint jetzt oben links statt oben rechts, wo es die
  Mitteilungen von macOS überdeckt hat. Verschiebst du es, merkt sich Kalli die Stelle und
  zeigt es beim nächsten Mal dort.

## [0.15.0] — 2026-11-17

Einmal am Tag zeigt dir Kalli, was heute fällig ist.

### Neu

- **Aufgaben des Tages:** Zur eingestellten Stunde (ab Werk 9 Uhr) erscheint oben rechts ein
  kleines Glasfenster mit den offenen Erinnerungen, die heute fällig sind. Du hakst sie direkt
  dort ab. **„In 1 Std. wieder“** schließt das Fenster und holt es eine Stunde später zurück,
  so oft du willst, **„Schließen“** beendet es für heute. Das Fenster liegt über deinen
  Fenstern, nimmt dir aber weder Maus noch Tastatur weg, und lässt sich verschieben. Sind
  keine offenen Aufgaben für heute da, erscheint nichts. War der Mac zur Uhrzeit aus, kommt
  es beim nächsten Aufwachen am selben Tag. Ab Werk aus; einschalten unter Einstellungen →
  Menüleiste → Aufgaben des Tages.

### Intern

- Das Download-ZIP wird ohne `._`-Einträge gebaut und wie ein Browser-Download geprüft.
- Bild-Testkopie: Selbsttest (`kallictl selftest`) und Bild des Aufgaben-Fensters mit Beispieldaten.

## [0.14.1] — 2026-11-15

Das Papierblatt sieht zusammenhängender aus, und der Doppelklick springt richtig.

### Geändert

- **Papierblatt neu gezeichnet:** Das Brett ist jetzt eine Glasplatte in kräftigem Indigo mit
  heller Randkante und einem Glanz, der deinem Mauszeiger folgt. Das Blatt ist eine einzige
  Karte mit abgerundeten Ecken und einem Kopfband mit Monat und Jahr, darunter die
  Perforationslinie. Die Zahl ist größer. Der Schatten liegt innerhalb des Fensters, damit
  kein gepunkteter Rand mehr entsteht.

### Behoben

- **Doppelklick auf die Zahl:** Von einem fernen Tag aus sprang das Blatt einmal zu weit
  zurück (etwa von Dienstag auf Samstag statt auf Sonntag). Jetzt landet es auf heute.

## [0.14.0] — 2026-11-15

Ein Tagesblatt für den Schreibtisch.

### Neu

- **Tagesblatt auf dem Schreibtisch:** Ein Blatt zeigt den Tag mit Datum, Terminen und Aufgaben,
  in denselben Gruppen und derselben Reihenfolge wie die Tagesliste. Es liegt hinter allen
  Fenstern auf dem Schreibtisch, auf jedem Space, und lässt sich mit der Maus verschieben.
  Zwei Aussehen: das **Papierblatt** (Abreißblock auf einem Brett in Kalli-Farben, großes
  Datum, Monatsraster am Fuß) und ein **Glas-Blatt**. Beim Papierblatt blätterst du durch
  Ziehen: nach oben schlägt das Blatt nach hinten weg, nach unten kommt das vorige zurück,
  seitlich ziehen reißt das Blatt an der Perforation ab (es schwingt aus, fällt weg und der
  nächste Tag liegt da), ein Doppelklick auf die Zahl springt auf heute. Beim Glas-Blatt
  blättert ‹ Heute ›.
  Aufgaben lassen sich abhaken, Rechtsklick auf das Blatt blendet es aus. Ab Werk aus; einschalten unter Einstellungen → Ansicht →
  Tagesblatt.

## [0.13.0] — 2026-11-13

Ruhigere, lebendigere Knöpfe und kräftigere Farben, wenn du sie brauchst.

### Neu

- **Knöpfe in Glasgruppen:** Zurück, Heute und Weiter oben im Kalender sitzen jetzt in einer
  gemeinsamen Glaskapsel, ebenso Zahnrad und Hell/Dunkel unten. Ein Lichtpunkt auf dem Rand
  folgt dem Mauszeiger, ein weicher Schatten gleitet von Knopf zu Knopf, und ein gedrückter
  Knopf federt kurz nach. Die Reiter der Einstellungen sind eine Pille, die zum gewählten
  Reiter gleitet. Dieselbe Optik haben Porter, Tippi, TippAI und Gnotchi.
- **Farben für „Kontrast erhöhen“:** Ist in den Systemeinstellungen unter Bedienungshilfen →
  Anzeige „Kontrast erhöhen“ an, nutzt Kalli kräftigere Farben für Akzent, Nebentexte und
  Rahmen. Ohne die Einstellung bleibt alles wie gewohnt.
- **Neuerungen im Update-Fenster:** Findet Kalli ein Update, zeigt das Fenster jetzt, was
  in der neuen Version steckt.

### Behoben

- **Knöpfe mit Namen für VoiceOver:** Acht Knöpfe, die nur ein Symbol zeigen, hatten für
  VoiceOver und andere Bedienungshilfen keinen Namen. Jetzt sagt jeder, was er tut.

### Intern

- `Kalli/UI/GlassEffects.swift` (Familien-Datei wie Tippi/TippAI/Gnotchi, dazu `GlassGroup`
  mit Lichtkante und `GlassMotion.rimPoint`), Tests im Testziel ohne Host-App.
- `scripts/release-notes.py` + `--embed-release-notes`. Bild-Testkopie mit Befehlskanal
  (`scripts/bild-test.sh`, nur Debug). `make test` startet keine zweite Kalli mehr.
- Impressum und Datenschutz: neue Anschrift.

## [0.12.0] — 2026-10-21

Dein nächster Termin in der Notch.

### Neu

- **Nächster Termin in Gnotchi:** Läuft [Gnotchi](https://github.com/miwixyz/Gnotchi) ab 0.5.0,
  erscheint dein nächster Termin 15 Minuten vor Beginn in der Notch, mit Uhrzeit und Restzeit.
  Es ist derselbe Termin, den Kallis Menüleiste zeigt. Kalli schickt nur Titel, Beginn und
  Kalenderfarbe, über eine lokale Verbindung, bei der beide Apps vorher die Signatur der anderen
  prüfen. Abschalten in Gnotchi: „Termine aus Kalli anzeigen“.

### Behoben

- **Updates in der Notch auch bei automatischer Installation:** Ist „Automatisch installieren“
  an, lädt Kalli ein Update still und installiert es beim Beenden. Gnotchi erfuhr davon bisher
  nichts. Jetzt steht auch dieses Update in der Notch, ein Klick zeigt „Installieren und neu starten“.
- **Nach einem Neustart von Gnotchi** meldet Kalli ein bereites Update jetzt wieder. macOS meldet
  den Start von Apps ohne Dock-Symbol nicht als App-Start; Kalli beobachtet jetzt die Liste der
  laufenden Programme.

### Intern

- `GnotchiEventSender` (Socket `kalli.sock`, Gnotchi SECURE-DESIGN G26), `StilleInstallation`
  (`SPUUpdaterDelegate`), `GnotchiLaunchWatcher`. 157 Tests. `rafter run` Scan `fee0de22` ohne Befund.

## [0.11.0] — 2026-10-21

### Neu

- **Updates in der Notch:** Läuft [Gnotchi](https://github.com/miwixyz/Gnotchi) ab 0.4.0,
  steht ein gefundenes Kalli-Update auch dort, bis es installiert ist. Ein Klick in der
  Notch öffnet Kalli mit dem Update-Fenster. Kalli meldet dafür nur Namen und Versionsnummer
  und nur an ein echtes, signiertes Gnotchi.

## [0.10.0] — 2026-10-21

### Neu

- **Ganztägig und Aufgaben zuklappen:** Ein Klick auf die Überschrift klappt die Gruppe zu,
  dahinter steht dann die Anzahl. Kalli merkt sich das.
- **Reihenfolge der Tagesliste:** Aufgaben stehen jetzt oben, dann Ganztägig, dann Termine.
  Unter Einstellungen → Ansicht → Tagesliste → Reihenfolge lässt sich das umstellen.
- **Neue Aufgabe anlegen:** das „+“ neben AUFGABEN. Titel, Tag (Heute, Morgen, Nächste Woche
  oder Datum), Uhrzeit (9, 12, 18 Uhr oder eigene) und „Dringend“. Tag und Uhrzeit lassen sich
  auch einfach mittippen: „Zahnarzt anrufen morgen 15 Uhr“. Gespeichert wird in der
  Standardliste von Apple Erinnerungen; Kalli prüft nach, ob die Aufgabe angekommen ist.
- **Dringende Aufgaben:** Priorität „Hoch“ steht in Kalli als rotes Ausrufezeichen. Hat eine
  dringende Aufgabe eine Uhrzeit und ist der Vollbild-Hinweis an, kommt er genau zur Fälligkeit.

### Intern

- **Rechtliches und Datenschutzseite:** Kalli schreibt jetzt auch neue Erinnerungen, das steht dort.
- **Website und One-Pager:** Abschnitt „Neu in 0.10“ mit vereinfachter Eingabezeile, Funktionskarten,
  „Was bewusst fehlt“ und Fragen angepasst, Aufgaben in der Nachbildung oben. Vorschaubild neu.
- Abbildung EventKit → Liste (`CalendarStore+Abbildung.swift`) und Tageslisten-Zeilen
  (`AgendaList.swift`) in eigene Dateien verschoben, unverändert (SwiftLint-Längengrenze).

## [0.9.0] — 2026-10-12

### Neu

- **Wochentage hervorheben:** Einstellungen → Ansicht → „Wochentage hervorheben“. Für jeden
  Wochentag lässt sich eine Farbe wählen (Rot, Orange, Grün, Blau, Lila, Rosa), z. B. jeder
  Donnerstag rot. Die Tageszahl steht dann im Monatsraster in dieser Farbe. Ab Werk ist kein
  Tag hervorgehoben; heute bleibt immer im Kalli-Blau.

### Intern

- **Website und One-Pager:** Abschnitt „Neu in 0.9“ mit vereinfachtem Monatsraster, der
  Vollbild-Hinweis steht weiter als „Seit 0.8“ darunter. Vorschaubild für geteilte Links neu.

## [0.8.1] — 2026-10-10

### Behoben

- **„Start bei der Anmeldung“ ließ sich nicht einschalten.** Der Schalter war ausgegraut mit dem
  Hinweis „Autostart ist für diesen Build nicht verfügbar“, obwohl Kalli in /Applications lag.
  macOS meldet vor der allerersten Anmeldung „nicht gefunden“, Kalli hielt das für „geht nicht“.
  Jetzt lässt sich der Schalter einschalten (gefunden in Seam, gemessen 10.10.).

- **Rechtliches:** Der Abschnitt zum Vollbild-Hinweis sprach noch von „allen Bildschirmen“. Seit 0.8.0
  gilt die Wahl unter „Zeigen auf“ (ab Werk alle). In der App von 0.8.0 steht noch der alte Satz.

### Intern

- **Website** unter [miwixyz.github.io/Kalli](https://miwixyz.github.io/Kalli/) (GitHub Pages aus `docs/`):
  Design der App-Familie wie tippi.mwlr.dev, deutsch, hell und dunkel, mit Impressum und Datenschutz.

## [0.8.0] — 2026-10-08

### Neu

- **„Zum Beginn nochmal“ im Vollbild-Hinweis:** schließt den Hinweis und holt ihn **genau
  zum Terminbeginn** zurück, unabhängig vom eingestellten Vorlauf (bei 5 Min. Vorlauf also
  in 5 Minuten). Der Knopf erscheint nur, solange der Beginn mindestens 30 Sekunden entfernt
  ist. Beginnen mehrere Termine gleichzeitig, kommen alle noch nicht begonnenen wieder.
- **Vollbild-Hinweis: Bildschirme wählbar** — Einstellungen → Menüleiste → „Zeigen auf“:
  alle Bildschirme (ab Werk, wie bisher), nur der Hauptbildschirm (der mit der Menüleiste)
  oder nur die anderen. Ist bei „Andere Bildschirme“ nur einer angeschlossen, erscheint der
  Hinweis dort, statt unsichtbar zu bleiben.

### Intern

- 116 Tests (9 neu: Schlummern ab 30 s, Rückkehr genau zum Beginn, unabhängig von „schon
  gezeigt“, nach dem Ruhezustand nur bis 5 Min., Bildschirmwahl mit 1/2/3 Bildschirmen,
  Einstellung speichern).
- Geschlummerte Termine stehen in einer eigenen Menge, nicht nur in einem Timer: `sync` stellt
  alle Timer neu (stündlich, bei Kalenderänderungen). Live gemessen: viermal neu geplant,
  der Hinweis kam trotzdem um 11:03:00,6 bei Beginn 11:03:00.
- Debug-Demo `-vollbildDemo` übernimmt die Bildschirmwahl direkt aus den Einstellungen,
  weil sie vor dem ersten Abgleich laufen kann.
- Neu: `docs/ONE-PAGER.md`, eine Kurzvorstellung zum Weitergeben, oben im README verlinkt.
  Im README steht keine feste Testzahl mehr (stand bei 81, es waren 107).

## [0.7.0] — 2026-10-07

### Neu

- **Die eine Sache** (nach dem Vorbild von [One Thing](https://sindresorhus.com/one-thing)):
  ein Text, der als **eigener Eintrag in der Menüleiste** neben Kallis Datum steht — die
  Aufgabe, um die es heute geht. Der Eintrag erscheint nur, solange eine Sache gesetzt ist.
  - **Setzen:** oben im Kalli-Fenster ins Feld „Die eine Sache …“ schreiben, Return.
    Klick auf den Eintrag selbst öffnet dasselbe Feld. Das x leert ihn.
  - **Eine Erinnerung als Sache:** Rechtsklick auf eine offene Erinnerung in der Tagesliste →
    „Als eine Sache in die Leiste“. Sie trägt dann ein Zielsymbol. **Hakst du sie ab** — in
    Kalli oder in der Erinnerungen-App —, **verschwindet sie aus der Leiste**; wird sie
    umbenannt, zieht der Text mit.
  - **Aus anderen Apps:** Text markieren → Rechtsklick → Dienste → „Als eine Sache in Kalli“.
    Mehrzeiliges wird zu einer Zeile, höchstens 200 Zeichen.
  - In der Leiste stehen höchstens 40 Zeichen (sonst „…“): macOS blendet zu breite Einträge
    ohne Hinweis aus.
  - Ohne Erinnerungs-Berechtigung bleibt eine gebundene Sache stehen, statt still zu verschwinden.

### Intern

- 107 Tests (9 neu: Bereinigung, Kürzung, Abgleich mit Erinnerungen inkl. „nicht prüfbar“, Speichern, Dienst).
- SwiftLint: `cyclomatic_complexity.ignores_case_statements` wie bei Tippi. Die gespiegelte
  Textstil-Tabelle in `FamilyTheme.swift` (Commit `beb4dd9`) hatte `make lint` und damit jedes
  Release blockiert.
- Gemessen am echten System (Testkopie, Bedienungshilfen): Dienst angemeldet und per
  `NSPerformService` ausgelöst → zweiter Leisteneintrag mit dem Text; bleibt nach Neustart;
  langer Text 40 Zeichen mit „…“; ohne Sache wieder nur ein Eintrag.

## [0.6.0] — 2026-09-29

### Neu

- **Neues Design der App-Familie** (gilt künftig auch für Tippi, TippAI und Qotti):
  Farbwelt „Schiefer“, ein ruhiges Blaugrau. Kallis Akzent ist jetzt Schieferindigo
  (hell `#3E4D98`, dunkel `#98A4E1`) statt des bisherigen Blaus `#3070F0`.
- **Neue Schrift: Plus Jakarta Sans**, modern und gut lesbar, im ganzen Popover, in
  den Einstellungen und im Vollbild-Hinweis. Symbole bleiben Apples SF Symbols.
- **Besser lesbar im Dunkelmodus:** Auf dem hellen Akzent (heute im Monatsraster,
  „Link öffnen“) steht jetzt dunkle Schrift statt weißer.
- Die Einstellungskarten tragen einheitlich den Kalli-Akzent statt bunter Symbole.
  Warnungen und Hinweise verwenden die Warnfarbe des Design-Systems.
- Der Vollbild-Hinweis nimmt die Schiefer-Töne statt reinem Schwarz/Weiß.
- **Ruhigeres Glas:** Über dem Glas des Kalender-Fensters liegt eine Schiefer-Tönung.
  Vorher schien ein buntes Schreibtischbild voll durch und färbte alles ein.
- **Neutrale Glas-Knöpfe** oben („‹ Heute ›“) und unten (Einstellungen, Hell/Dunkel,
  Updates, Beenden). Vorher waren alle in der Akzentfarbe gefüllt. Den Akzent trägt
  jetzt nur noch, was hervorgehoben sein soll, etwa der heutige Tag.

### Lizenzen

- Plus Jakarta Sans steht unter der SIL Open Font License 1.1. Der Lizenztext ist in
  `THIRD-PARTY-LICENSES.md` ergänzt (in der App unter Einstellungen → Hilfe).

## [0.5.0] — 2026-09-29

### Neu

- **Vollbild-Hinweis vor dem Termin** (nach dem Vorbild von „In Your Face“). Kurz
  vor Beginn legt sich über alle Bildschirme eine Liquid-Glass-Fläche über die
  untere Hälfte, darüber ein Verlauf. Er bleibt, bis du ihn schließt (Esc, Return
  oder „Schließen“). Du bekommst Titel, Uhrzeit und Countdown. Eigener Vorlauf:
  zum Beginn, 1, 2 oder 5 Minuten. Er gilt für alle Termine mit Uhrzeit, auch
  solche mit eigenem Kalender-Alarm, aber nicht für ganztägige und abgelehnte.
  Beginnen mehrere Termine gleichzeitig, stehen sie in einem Hinweis. Ab Werk
  **aus**: Einstellungen › Menüleiste › Vollbild-Hinweis.
- **„Link öffnen“** im Vollbild-Hinweis, wenn im Termin ein Web-Link steht (URL,
  Ort oder Notizen). Geöffnet wird nur auf Klick und nur `http`/`https`. Der Knopf
  nennt die echte Zieladresse.
- **Hell/Dunkel-Knopf** unten im Kalender-Fenster: System → Hell → Dunkel. Gilt
  für ganz Kalli. Auch unter Einstellungen › Ansicht › Darstellung.
- **Neuer Look** im Stil von macOS 26: Glas-Knöpfe im Kalender-Fenster, keine
  Trennlinien mehr, Einstellungen als Karten mit farbigen Symbolen wie in den
  Systemeinstellungen, Schalter statt Häkchen.
- **Neues App-Symbol.** Das bisherige zeigte in allen Größen nur einen Ausschnitt.

### Datenschutz

- Kalli liest zusätzlich URL, Ort, Notizen und deinen Teilnahmestatus eines
  Termins, nur um einen Link zu finden und abgelehnte Einladungen auszulassen.
  `RECHTLICHES.md` ist entsprechend ergänzt.

## [0.4.10] — 2026-09-27

Ergebnis einer gründlichen Code-Prüfung (vier Prüfer, acht Gegenprüfer, eigener
Review der Reparatur). Nur Fehlerbehebungen, keine neuen Funktionen.

### Behoben

- **Die Leiste zeigte nach einiger Zeit keinen Termin mehr.** Der nächste und der
  laufende Termin kamen aus dem Monat, der im Kalender-Fenster zuletzt offen war.
  Wer weitergeblättert hatte oder Kalli über einen Monatswechsel laufen ließ, sah
  eine leere Leiste und keinen pulsierenden Punkt. Die Leiste hat jetzt ihren
  eigenen Zeitraum (die nächsten 24 Stunden), unabhängig vom Kalender-Fenster.
- **Termine über Mitternacht standen nur am ersten Tag.** Ein Nachtdienst von
  22 bis 6 Uhr war um 3 Uhr nachts nirgends zu sehen. Jetzt steht ein Termin an
  jedem Tag, den er berührt, und gilt, solange er läuft, als laufender Termin
  (bis 12 Stunden Dauer). Endet er genau um Mitternacht, erscheint er nicht mehr
  am Folgetag.
- **Die letzten Tage im Monatsraster blieben leer.** Geladen wurde nur bis eine
  Woche nach Monatsende, das Raster zeigt aber bis zu zwei Wochen des
  Folgemonats. Im Februar 2027 fehlte die ganze letzte Zeile.
- **Doppelte Erinnerung möglich.** Bekam ein Termin nachträglich einen eigenen
  Kalender-Alarm, blieb Kallis schon geplante Mitteilung trotzdem stehen.
- **Mitteilungen wurden nur bei Kalender-Änderungen neu geplant.** Jetzt auch
  stündlich, nach dem Aufwachen und beim Tageswechsel.
- **Entzogene Mitteilungs-Erlaubnis blieb unbemerkt.** Der Schalter zeigte „an",
  es kam aber nichts. Die Einstellungen zeigen jetzt einen Hinweis.
- **Später erteilter Kalender-Zugriff wirkte erst nach einem Neustart.**
- **Teilweise entzogener Zugriff konnte ausgeblendete Listen vergessen.**
- **Die Leiste konnte ganz verschwinden**, wenn das Symbol aus und das
  Datumsformat leer war. Jetzt erscheint in dem Fall das Symbol.
- **Wiederkehrende Erinnerungen meldeten beim Abhaken „nicht angekommen".**
  Apple verschiebt bei Serien das Fälligkeitsdatum, statt die Erinnerung zu
  erledigen. Das gilt jetzt als Erfolg. „Rückgängig" gibt es bei Serien nicht.

### Sicherheit und Datenschutz

- Termintitel stehen nicht mehr lesbar im Systemprotokoll.
- Updates müssen jetzt die EdDSA-Signatur aus dem Update-Feed tragen, geprüft vor
  dem Entpacken (`SUVerifyUpdateBeforeExtraction`). Die Beschreibung der
  Signaturprüfung in Hilfe, README und RECHTLICHES war zu stark formuliert und ist
  korrigiert: Sparkle verlangt eine gültige von zwei Signaturen, nicht beide.

### Intern

- `release.sh`: `PUBLISH` nur 0 oder 1 (vorher veröffentlichte `PUBLISH=no`);
  Sauberkeitsprüfung zählt auch ungetrackte Dateien.
- `make install` ersetzt keine Release-Kalli in `/Applications` mehr.
- 85 Tests (vorher 55).

## [0.4.9] — 2026-09-24

### Behoben

- **Das Update-Fenster lag hinter anderen Apps.** Michael: „Das Update-Fenster
  bei Tippi und Kalli fokussiert immer noch nicht im Vordergrund. Das
  irritiert!"

  Sparkle beschreibt es selbst: Findet eine **automatische** Prüfung ein Update,
  zeigt es das Fenster bei Apps ohne Dock-Symbol „immediately, but behind other
  running applications". macOS lässt eine App ohne vorherige Nutzeraktion nicht
  nach vorn. Sparkle schrieb die Lücke sogar ins Protokoll: *„Background app
  automatically schedules for update checks but does not implement gentle
  reminders."*

  Jetzt: **kein Fenster mehr bei automatischer Prüfung**, sondern eine Mitteilung
  „Kalli … ist da" und der Knopf zeigt „Update …". Ein Klick auf eins von beiden
  öffnet das Fenster — als Nutzeraktion, also vorn. Das gilt auch direkt nach
  dem Start: Dort meinte Sparkle, das Fenster komme nach vorn; gemessen lag es
  (an Tippi) auf Platz 3 hinter anderen Fenstern.

  Gemessen statt angenommen: Testversion mit Versionsnummer 0.4.7 gegen das
  echte 0.4.8, Protokoll „sanfte Erinnerung statt Fenster", Klick auf die
  Mitteilung → Fenster vorn.

## [0.4.8] — 2026-09-22

### Behoben

- **„Gar kein Termin in der Leiste" war nicht wählbar.** Michael: „Wenn man
  *Nächsten Termin anzeigen* abwählt, wird der aktuelle angezeigt. Es muss aber
  auswählbar sein, dass gar kein Termin angezeigt wird."

  Die Ursache ist die eigene Änderung aus 0.1.1. Davor hing der laufende Termin
  allein an „Fortschritt laufender Termine" und der nächste allein an „Nächsten
  Termin anzeigen". Mit dem Vorrang-Rückfall aus 0.1.1 (`nächster ?? laufender`)
  **überlebte der laufende Termin das Abwählen des nächsten** — und
  „Fortschritt" abzuschalten war kein Ausweg, weil das auch den
  Fortschrittsbalken **im Popover** wegnimmt.

  Damit war die **Beschriftung seit 0.1.1 unwahr**: Sie sprach vom „nächsten
  Termin" und zeigte auch den laufenden. Der Schalter heißt jetzt **„Termin in
  der Leiste anzeigen"** und deckt beides. Abgeschaltet erscheint nichts —
  weder kommend noch laufend.

  Ein Schalter, drei erreichbare Zustände: nächster Termin · laufender, wenn
  nichts ansteht · gar keiner. Der Popover-Fortschritt ist davon unabhängig.

### Neu

- **7 Tests auf diese Regel** (55 gesamt), inklusive aller **vier**
  Schalterstellungen — damit keine Kombination unbeobachtet bleibt. Die
  Entscheidung ist dafür als reine Funktion herausgezogen
  (`MenuBarLabel.eventPart`), prüfbar ohne Timer, Einstellungen und EventKit.

  Durch Mutationsprobe abgenommen: Nimmt man die Schalter-Prüfung heraus —
  also den Zustand von 0.1.1 bis 0.4.7 — fallen **4 von 7** Tests.

## [0.4.7] — 2026-09-22

### Behoben

- **Kalender-Zugriff war ab dem ersten Developer-ID-Release tot.** Ursache:
  **Hardened Runtime verlangt für geschützte Ressourcen ein
  Resource-Access-Entitlement**, und Kallis Entitlements-Datei war leer.

  `com.apple.security.personal-information.calendars` ergänzt (plus
  `.reminders`).

  Der Befund kam durch eine Diff-Frage, nicht durch Code-Lesen. Kalender
  funktionierte am Morgen und ab 0.2.3 nicht mehr — die Frage war also nicht
  „was ist am Code falsch", sondern **was hat sich geändert**:

  | | |
  |---|---|
  | `make install` (bis 0.2.1) | signiert ad-hoc, Build meldet **„Disabling hardened runtime"** → Zugriff ging |
  | `make release` (ab 0.2.3) | Developer ID, `flags=0x10000(runtime)` → **Hardened Runtime AN** → ohne Entitlement lehnt macOS ab |

  Ohne das Entitlement gibt `requestFullAccessToEvents()` **sofort `false`**
  zurück: kein Dialog, keine Statusänderung, **kein Eintrag in den
  Systemeinstellungen** — im Kalender-Bereich standen Alcove, Bartender und
  Calendr, Kalli fehlte ganz.

  Dass **Erinnerungen weiter funktionierten**, passt exakt: Hardened Runtime
  listet *Calendars*, nicht *Reminders*.

  In der Entitlements-Datei stand mein eigener Kommentar, diese Schlüssel
  gehörten „später bei einem App-Store-Build" hinein. Dieser Halbsatz hat einen
  Tag Fehlersuche gekostet — er ist jetzt durch die Begründung ersetzt.

### Nacharbeit

- **Der Testlauf erzeugte eine zweite TCC-Identität.** `xcodebuild test`
  startet die App als Test-Host; mit `CODE_SIGNING_ALLOWED=NO` war das ein
  zweites, ad-hoc signiertes `com.kalli.app` neben dem ausgelieferten. Das
  erklärt die **drei** verwaisten Kalender-Einträge (`tccutil reset` meldete
  dreimal Erfolg) und das leere App-Symbol in den Systemeinstellungen.

  `make test` und das Test-Gate in `release.sh` signieren jetzt wie das
  Release. Der Test-Host ist damit identitätsgleich und hinterlässt keinen
  zweiten Eintrag.

  Ursache des Problems war das **nicht** — die gescheiterten Versuche lagen
  zeitlich vor diesem Testlauf.

## [0.4.6] — 2026-09-22

### Behoben (Verdacht, jetzt prüfbar)

- **`NSCalendarsUsageDescription` und `NSRemindersUsageDescription` ergänzt.**

  Das Diagnose-Release 0.4.5 hat geliefert, was drei Hypothesen nicht konnten —
  sobald das Protokoll überhaupt lesbar war (siehe unten):

  ```
  Anfrage startet  — Kalender noch nicht gefragt, Erinnerungen erteilt
  Anfrage beendet  — Rueckgabe Kalender FALSE, Status weiter: noch nicht gefragt
  Nichts hat sich geaendert                              (dreimal)
  START — Rohwerte event=0 reminder=3, canPrompt true
  ```

  `requestFullAccessToEvents()` gibt **sofort `false`** zurück, ohne Dialog und
  ohne den Status zu ändern — bei **frisch zurückgesetztem TCC** und mit
  vorhandener, befüllter `NSCalendarsFullAccessUsageDescription`. Das ist das
  Bild einer Anfrage, die macOS direkt ablehnt.

  Widerlegt wurde dabei auch die TCC-Verschmutzung durch einen Debug-Testlauf:
  Der fand **nach** den gescheiterten Versuchen statt.

  Die alten Schlüssel kosten nichts. Ob sie es waren, sagt der nächste Lauf —
  deshalb stehen sie **allein** in diesem Release.

### Der eigentliche Fehler lag in meinem Messwerkzeug

- **`log` war in der Shell überschattet.** Jeder `log show`-Aufruf lief gegen
  eine Shell-Funktion, nicht gegen `/usr/bin/log`, und antwortete
  `too many arguments`. Meine `2>/dev/null` haben genau diese Fehlermeldung
  verschluckt — das stille Überspringen an einer Systemgrenze.

  Folge: **Jedes „das Protokoll ist leer" von heute war falsch.** Darauf wurden
  drei Diagnose-Runden gebaut, ein `.info`→`.notice`-Umbau (dessen Begründung
  damit ebenfalls unbelegt ist) und ein ganzes Diagnose-Release. Die Daten waren
  die ganze Zeit da.

  Dieselbe Klasse war vorher schon bei `grep` aufgefallen (auf `ugrep`
  überschattet, lief bei der Appcast-Signatur still leer). **Zweite
  Wiederholung heißt Mechanismus:** Systemwerkzeuge in Diagnosen nur mit
  absolutem Pfad, und **kein `2>/dev/null` auf einem Messbefehl**.

## [0.4.5] — 2026-09-22

Reines **Diagnose-Release**. Keine Verhaltensänderung, kein Lösungsversuch.

### Warum

Die Kalender-Berechtigung steht auf „noch nicht gefragt", ein Klick auf
*Fehlende Berechtigung anfragen* bewirkt nichts, und in den Systemeinstellungen
war Kalli mit **leerem Symbol** gelistet — ein TCC-Eintrag, den macOS nicht
auflösen kann. Ein `tccutil reset Calendar com.kalli.app` meldete
**dreimal** „Successfully reset", was auf mehrere verwaiste Einträge deutet.

Danach: kein Dialog, und im Protokoll **kein einziger Eintrag**. Gemessen wurde
außerdem, dass der laufende Prozess wirklich 0.4.4 mit Messpunkt ist
(Binary 13:00:34 von Sparkle geschrieben, Prozess 13:06:34 gestartet).

**Drei widerlegte Hypothesen.** Ab der dritten wird nicht weiter geraten,
sondern gemessen — und der Messpunkt saß an der falschen Stelle: mitten im
Anfrage-Pfad, der offenbar nie läuft.

### Neu

- **Startprotokoll, bedingungslos.** Bei jedem Programmstart, als Erstes:
  Status beider Berechtigungen, `canPrompt`, **und die Rohwerte** von
  `EKAuthorizationStatus` (0 = notDetermined, 1 = restricted, 2 = denied,
  3 = fullAccess, 4 = writeOnly). Die übersetzten Bezeichnungen sind eine
  Interpretation; die Rohwerte sind es nicht.
- **Popover-Öffnen wird protokolliert**, auch wenn daraus **keine** Anfrage
  folgt. „Es passiert nichts" muss unterscheidbar sein von „es wurde nichts
  versucht" — genau das war es nicht.

Auslesen:

```bash
log show --last 10m --predicate 'subsystem == "com.kalli.app"'
```

### Bewusst nicht enthalten

`NSCalendarsUsageDescription` fehlt in der `Info.plist` und ist der nächste
Verdächtige. Der Schlüssel wird **absichtlich noch nicht** ergänzt: Würden
Diagnose und Lösungsversuch zusammen ausgeliefert und es funktionierte danach,
bliebe unklar, was gewirkt hat — und das nächste Projekt erbte eine Vermutung
statt einer Erkenntnis.

## [0.4.4] — 2026-09-22

### Behoben

- **Der Knopf „Fehlende Berechtigung anfragen" tat sichtbar nichts.** Michael:
  „Abfrage ist da, es geschieht nach Klick aber nichts."

  Ursache, im Nachbarcode gefunden: Die Ansicht las `store.eventPermission`
  **direkt im `body`**. Das ist eine `nonisolated var`, die
  `EKEventStore.authorizationStatus` aufruft — und damit **kein Teil des
  Observation-Graphen**. SwiftUI hatte keinen Grund, nach der Anfrage neu zu
  zeichnen. Die Anfrage konnte also gelingen, und die Anzeige blieb gleich.

  `LoginItemToggle` macht es im gleichen Datei seit Tag eins richtig:
  `@State` + `.onAppear`-Neulesen. Genau das Muster hätte ich nehmen müssen —
  „frisch lesen" heißt **in beobachtbaren Zustand hinein**, nicht mitten im
  `body`. Jetzt: `@State` für beide Berechtigungen, frisch gelesen beim
  Erscheinen und nach jeder Anfrage.

- **Wirkungslosigkeit ist jetzt sichtbar.** `requestAccess()` gibt zurück, ob
  sich **überhaupt etwas geändert** hat (Status vorher/nachher verglichen).
  Wenn nicht, sagt die App: „macOS hat keinen Dialog gezeigt" — samt Grund
  (die Entscheidung fiel schon einmal) und dem Knopf, der dann allein hilft.
  Ein Knopf, der nichts sichtbar tut, sieht wie ein kaputter Knopf aus.

- **Messpunkt für die Anfrage.** Status vor und nach dem Aufruf plus die
  Rückgabewerte landen im Protokoll:
  `log show --last 10m --predicate 'subsystem == "com.kalli.app"'`.
  Ob macOS keinen Dialog zeigt, ob die Anfrage fehlschlägt oder ob nur die
  Anzeige nicht nachzieht, war von außen nicht unterscheidbar — und Raten hat
  an diesem Tag mehrfach nicht funktioniert.

## [0.4.3] — 2026-09-22

### Behoben

- **Die fehlende Berechtigung wurde nie mehr angefragt — und war nirgends zu
  sehen.** Michael: „Die Kalender-Berechtigung wird nicht mehr abgefragt und es
  gibt keine Möglichkeit in der App das zu überprüfen und neu anzustoßen."
  Beides stimmte, und die Ursache war der eigene Fix aus 0.1.1:

  `loadIfAlreadyAuthorized()` setzte `access = .partial(events: true,
  reminders: false)`, sobald **eine** der beiden Berechtigungen schon erteilt
  war. Die Anfrage hing aber an `access == .unknown` — und war damit
  ausgeschlossen. Angezeigt wurde der Teilfall auch nicht: Der Hinweis im
  Popover hing an `.denied`. Ein Zustand, der den Anfrage-Pfad blockiert und
  keine Anzeige hat.

  Drei Änderungen:
  - **Gefragt wird jetzt nach dem, was zählt:** Steht eine der beiden auf
    `notDetermined`? Nur dann kann ein Dialog etwas bewirken.
  - **Einstellungen → Kalender** zeigt oben für Kalender und Erinnerungen
    getrennt den Zustand — **bei jedem Öffnen frisch von macOS gelesen**, nicht
    gespiegelt (gleiche Haltung wie beim Autostart). Mit *Anfragen* wo das wirkt
    und *Systemeinstellungen* wo nur das hilft. Ein Knopf, der nichts tun kann,
    wird nicht angeboten.
  - **Orange Zeile im Popover**, wenn etwas fehlt — blockiert die Ansicht nicht,
    ist aber nicht zu übersehen, und führt direkt hin.

  Ersetzt wurde dabei auch „Keine Kalender gefunden — **fehlt die
  Berechtigung?**". Eine Frage statt einer Antwort, ohne Weg zur Behebung.

- **`writeOnly` gilt als nicht erteilt.** Den Status gibt es nur für Kalender;
  Kalli liest ausschließlich. „Erteilt" anzuzeigen, während die Liste leer
  bleibt, wäre eine Behauptung. Durch Mutationsprobe abgenommen: Setzt man ihn
  auf „erteilt", fällt genau der zugehörige Test.

### Neu

- **5 weitere Tests** (48 gesamt) für die Abbildung von EventKits
  Berechtigungsstatus, inklusive der Zusicherung, dass **jeder** Zustand eine
  Beschriftung hat — ein leeres Label wäre genau die stille Lücke, die den
  Befund ausgelöst hat.

## [0.4.2] — 2026-09-22

### Behoben

- **Der Update-Knopf war nicht zu verstehen.** In 0.4.0 stand in der Fußzeile
  allein ein Kreispfeil. Michaels Rückmeldung nach dem ersten echten Update:
  „Das Reload-Icon allein ist aber nicht zu verstehen." Zu Recht — ein
  Kreispfeil in einer **Kalender**-App liest sich wie „Termine neu laden".

  Jetzt: Beschriftung **„Updates“** mit einem Pfeil nach unten
  (`arrow.down.circle`). Das Zahnrad daneben darf symbolfrei bleiben, weil es
  überall dasselbe bedeutet — dieses hier nicht.

- **Die In-App-Hilfe hatte den Updates-Abschnitt nie bekommen.** Für 0.4.0 war
  er geschrieben, aber das Skript, das ihn einsetzen sollte, brach an einem
  Anker ab: Im Text steht „eine dritte, **davon** unabhängige Berechtigung",
  mein Anker ließ das „davon" weg. Frühere Dateien desselben Laufs waren
  geschrieben, `HILFE.md` nicht — und die Erfolgsmeldung, auf die ich mich
  berief, war nie erschienen. Ich hatte nur das Ende der Ausgabe gelesen.

  Nachgeholt: Abschnitt **Updates** (von Hand / automatisch, was übertragen
  wird, warum ein Update sicher ist) plus ein Hinweis bei den Berechtigungen,
  dass der Netzzugriff Kallis eigene Frage ist und keine macOS-Berechtigung.

  **Zwei Lehren, beide über diesen Fall hinaus:** Bei einem Skript, das mehrere
  Dateien anfasst, muss geprüft werden, dass **alle** Erfolgsmeldungen
  erschienen sind — nicht nur die letzte Zeile. Und Schreiben, Committen,
  Freigeben gehören **nicht** in eine `&&`-Kette: Scheitert ein früher Schritt,
  laufen die späteren auf einem falschen Zustand weiter. Genau so entstand der
  Commit `a890e7a`, dessen Nachricht „0.4.2" behauptete, während die Version
  noch auf 0.4.1 stand. Diese Version braucht deshalb zwei Commits.

### Belegt

- **Das Update ist einmal echt durchgespielt** (0.4.0 → 0.4.1): angeboten,
  installiert, bestätigt. Das war das letzte offene Abnahmekriterium aus
  `docs/AUTO-UPDATE-DESIGN.md` — bei einem Updater lässt sich aus dem Code
  nicht schließen, dass er wirkt.

## [0.4.1] — 2026-09-22

### Behoben

- **Das Release-Gate prüfte die falsche Signaturart.** Es rief
  `sign_update --verify appcast.xml` — das prüft eine **Feed**-Signatur, ein
  separates, optionales Sparkle-Merkmal, das `generate_appcast` gar nicht
  erzeugt. Der Lauf für 0.4.0 brach daran ab, obwohl der Appcast korrekt war.

  Richtig ist die Frage: **Passt die Signatur im Appcast zum Archiv, das
  ausgeliefert wird?** Beide Richtungen gemessen — passende Signatur `EXIT 0`,
  ein einziges verfälschtes Zeichen „failed to pass signing verification".

  Gut, dass das Gate überhaupt geprüft hat: Es prüfte das Falsche, aber es hat
  nicht stillschweigend ausgeliefert.

- **Appcast-Prüfung parst mit Python statt `grep`.** Auf dem Entwickler-Mac ist
  `grep` auf **ugrep** gemappt, dessen Regex-Verhalten abweicht — die
  Signatur-Extraktion lief damit still leer. Eine stille Fehlextraktion ist an
  dieser Stelle besonders teuer.

## [0.4.0] — 2026-09-22

### Neu

- **Automatische Updates über Sparkle** — möglich geworden, weil das Repo
  öffentlich ist. Vollständiger Sicherheitsentwurf **vor** der ersten Zeile
  Code: [`docs/AUTO-UPDATE-DESIGN.md`](docs/AUTO-UPDATE-DESIGN.md), mit
  Datenflussdiagramm, STRIDE je Vertrauensgrenze, Missbrauchsfällen,
  verworfenen Alternativen und getragenen Restrisiken.

  - **Ab Werk aus.** `SUEnableAutomaticChecks` ist bewusst **nicht** gesetzt;
    Sparkle fragt dadurch beim ersten Mal. Kalli hatte bis 0.3.1 keinen
    Netzzugriff — ihn ab Werk einzuschalten wäre eine Vollmacht, die niemand
    erteilt hat. Gleiche Haltung wie bei Kalenderzugriff und Mitteilungen.
  - **Von Hand** jederzeit über das Pfeil-Symbol unten im Popover.
  - **Zwei unabhängige Signaturen** werden geprüft, bevor etwas ersetzt wird:
    EdDSA gegen den eingebauten öffentlichen Schlüssel **und** Apples
    Developer ID. Ein Angreifer bräuchte beide Schlüssel; ein manipulierter
    Appcast allein liefert nichts aus.
  - **Der Appcast liegt im Repo**, nicht in einem Gist. Jede Änderung daran ist
    damit ein öffentlicher, datierter Commit — die billigste
    Manipulationserkennung, die zu haben ist.
  - **Sparkle exakt auf 2.10.0**, `Package.resolved` versioniert und auf die
    Commit-SHA gepinnt. Ein verschobener Tag würde auffallen. Eine direkte
    Abhängigkeit, **null** transitive.
  - **Die Werkzeuge kommen aus derselben festgelegten Version**, die in der App
    steckt — nicht aus einem handplatzierten Ordner. Und ohne `2>/dev/null`:
    Der Appcast wird nach dem Signieren **kryptografisch gegengelesen**
    (`sign_update --verify`), zusätzlich werden Version und Download-URL
    geprüft. Ein still unsignierter Appcast wäre entweder „niemand kann
    updaten" oder etwas Schlimmeres.

### Geändert — Datenschutz-Zusage, im selben Commit

- **„Kalli sendet nichts" ist ersetzt, nicht relativiert.** Mit dem Updater wäre
  der Satz falsch geworden: Kalli ruft `raw.githubusercontent.com` ab und
  übermittelt dabei — wie jeder HTTP-Aufruf — IP-Adresse und implizit die
  installierte Version. Kein Tracking, keine Kennung, aber Verkehr, wo vorher
  keiner war.

  Offengelegt in `RECHTLICHES.md` (eigener Abschnitt mit dem, was GitHub sieht),
  `HILFE.md`, README und README-Fußzeile. Das war ein Abnahmekriterium des
  Entwurfs: **ohne diese Änderung wird nicht ausgeliefert.**

- **Lizenzhinweis für Fremdcode mitgeliefert.** Sparkle steht unter MIT, und MIT
  verlangt, dass Urheberhinweis und Lizenztext der **Auslieferung** beigefügt
  werden. Gemessen: Das ausgelieferte `Sparkle.framework` enthält **keine**
  Lizenzdatei. Kalli führt sie jetzt selbst mit — `THIRD-PARTY-LICENSES.md`, im
  Repo **und im App-Bundle**, erreichbar unter Einstellungen → Hilfe →
  Fremdcode. Das Doku-Gate prüft ihr Vorhandensein.

  Dabei fiel auf, dass `RECHTLICHES.md` einen Abschnitt „Verwendete
  Fremdsoftware: **Keine.**" trug. Richtiggestellt statt einen zweiten daneben
  zu setzen.

## [0.3.1] — 2026-09-22

### Neu

- **43 automatisierte Tests** (`make test`, unter einer Sekunde). Sie prüfen
  ausschließlich reine Entscheidungslogik: welcher Termin in die Leiste kommt,
  welcher eine Mitteilung bekommt, wie Beschriftungen und Kennungen gebildet
  werden. Kein EventKit, keine Berechtigungen, **keine Systemuhr** — jede
  geprüfte Funktion bekommt `now` übergeben.

  Die Tests sind rückwirkend zu **echten Fehlern** geschrieben, nicht zu Zeilen:
  der Termin von gestern, der als „läuft gerade" galt · der Tagesblock, der acht
  Stunden alles Kommende verdeckte · die Serien-Kennung, die Mitteilungen
  gegenseitig ersetzte · „00:00" bei Erinnerungen ohne Uhrzeit · die überfällige
  Aufgabe, die der Vergangenheitsfilter nicht verstecken darf.

- **Mutationsprobe als Abnahme der Tests.** Die behobenen Fehler wurden
  absichtlich wieder eingebaut, um zu prüfen, ob die Tests sie fangen. Sechs von
  sieben Regeln wurden sofort gefangen — **eine nicht**: Der Test zur
  Tagesgrenze war grün, obwohl die Prüfung im Code fehlte. Sein Aufbau benutzte
  einen 21-Stunden-Termin bei `now` = 12:00, und damit schloss ihn schon die
  Dauergrenze aus; die Tagesgrenze wurde nie befragt. Mit `now` = 12:00 ist die
  Regel sogar mathematisch verdeckt — sie greift nur am frühen Morgen. Der Test
  arbeitet jetzt mit 06:00 und einem Termin über Nacht und schreibt seine
  eigenen Vorbedingungen mit fest.

### Geändert

- **`make release` läuft jetzt die Tests**, als Schritt 2 von 9, vor dem Bauen.
  Ein Release ohne Abnahme ist ein Release ohne Abnahme; die Tests brauchen
  unter einer Sekunde.
- **Auswahl- und Kandidatenlogik als reine Funktionen** (`CalendarStore.nextEvent`,
  `.runningEvent`, `.eventID`, `EventAlerts.candidates`). Vorher lasen sie
  `Date()` selbst und waren damit nicht prüfbar. Verhalten unverändert; die eine
  inhaltliche Änderung ist `isDateInToday(start)` → `isDate(start, inSameDayAs: now)`
  — in der Anwendung identisch, aber ohne Griff zur Systemuhr.

## [0.3.0] — 2026-09-22

Ergebnis eines vollständigen Code-Audits vor der geplanten Veröffentlichung.
Drei Funde, alle behoben, plus einer, der beim Nachprüfen des eigenen Fixes
auffiel.

### Behoben

- **🔴 Ein Monatswechsel im Popover löschte die geplanten Mitteilungen.** Die
  Planung leitete „welcher Termin existiert noch?" aus der Liste ab, die die
  Oberfläche anzeigt — und die enthält nur den geladenen Monat ±7 Tage. Ein
  Klick auf „nächster Monat" ließ die heutigen Termine daraus verschwinden,
  worauf sie als *gelöscht* galten und ihre Mitteilungen entfernt wurden. Das
  Feature schaltete sich still ab, ausgelöst durch eine harmlose Navigation.
  Der Mitteilungs-Horizont wird jetzt **eigens abgefragt** (24 Stunden ab
  jetzt), unabhängig vom angezeigten Monat. Nebeneffekt: Ein **verschobener**
  Termin wird dadurch korrekt neu geplant.
- **🟠 Die Datenschutz-Zusage stimmte nicht mehr.** Dort stand „Keine
  Termininhalte", während Systemmitteilungen seit 0.2.0 Titel und Uhrzeit an
  macOS weitergeben — mit Folgen für Mitteilungszentrale und Sperrbildschirm.
  Jetzt vollständig offengelegt in `RECHTLICHES.md`, `HILFE.md`, README und
  README-Fußzeile, samt Hinweis, wie man Titel auf dem Sperrbildschirm
  abschaltet.
- **🟡 Serientermine teilten sich eine Kennung.** `eventIdentifier` ist laut
  EventKit-Vertrag für **alle** Vorkommen einer Serie identisch. Folge: Bei
  einem Termin, der mehrmals innerhalb von 24 Stunden wiederkehrt, wurde nur
  **eine** Mitteilung geplant (jede ersetzte die vorige), und `ForEach` bekam
  doppelte IDs, wenn zwei Vorkommen auf denselben Tag fielen. Die Kennung
  enthält jetzt zusätzlich die Startzeit. Bei täglichen Serien fiel das nie
  auf — bei „alle 4 Stunden" sofort.
- **Überflüssige EventKit-Abfrage** (beim Nachprüfen des eigenen Fixes
  gefunden): Der 24-Stunden-Horizont wurde bei jeder Kalenderänderung geholt,
  auch wenn Mitteilungen ausgeschaltet waren — und danach verworfen. Jetzt
  wird erst geprüft, dann abgefragt.

### Geändert

- **`make release` gibt keinen fremden Projektnamen mehr vor.** Das
  notarytool-Profil wird in der Reihenfolge `kalli-notary`, `notary`,
  `tippi-notary` gesucht und das gefundene **gemeldet** — ein stiller Rückfall
  wäre eine Überraschung beim Debuggen. Eigenes Profil weiter über
  `NOTARY_PROFILE=…`.

## [0.2.3] — 2026-09-22

### Behoben

- **Die Installationsanleitung hätte die App zerstört.** README und
  `release.sh` sagten `unzip`. `unzip` zerstört die Bundle-Metadaten eines
  signierten `.app` — Gatekeeper meldet danach „a sealed resource is missing or
  invalid", und das sieht nach einem kaputten Release aus, obwohl das Artefakt
  einwandfrei ist. Jetzt `ditto -x -k`, mit Begründung an beiden Stellen.
  (Ein Doppelklick im Finder war immer sicher; das Archivierungsprogramm macht
  es richtig.)
- **Das Release-Gate prüfte eine Stufe zu früh.** Es fragte Gatekeeper zum
  Build **vor** dem Packen und meldete „akzeptiert" — während das
  heruntergeladene ZIP abgelehnt wurde. Jetzt wird das ausgelieferte ZIP
  ausgepackt und geprüft: Ticket angeheftet, Gatekeeper-Urteil. Geprüft wird,
  was ankommt, nicht was gebaut wurde.

## [0.2.2] — 2026-09-22

### Neu

- **`make release`** — signiertes, notarisiertes ZIP und GitHub-Release.
  Damit läuft Kalli auf einem zweiten Mac **ohne Xcode**: Release herunterladen,
  nach `/Applications` ziehen, fertig.

  Der eigentliche Gewinn ist ein anderer: **TCC bindet die
  Kalender-Berechtigung an die Code-Signatur.** `make install` signiert ad-hoc,
  also bei jedem Build anders — macOS fragt deshalb immer wieder neu. Mit einer
  stabilen Developer-ID-Signatur fragt es einmal, auf jedem Mac.

  Bewusst **kein Sparkle und kein Appcast** (Entscheidung vom 2026-09-21 gilt
  weiter): ein öffentlicher Appcast geht bei privatem Repo nicht. Ein
  Release-Asset geht trotzdem — `gh release download` läuft mit der eigenen
  Anmeldung. Bewusst **ZIP statt DMG**: Ein DMG lohnt sich, wenn ein
  Installationsfenster etwas erklären muss; hier zieht einer eine App nach
  `/Applications`.

  Das Skript prüft **vor** dem Bauen Zertifikat, Notar-Profil, sauberen Baum
  und CHANGELOG-Abschnitt — und **nach** dem Bauen, ob wirklich mit Developer
  ID signiert wurde, ob das Hardened Runtime aktiv ist, ob Apple angenommen
  hat, ob das Ticket angeheftet ist und ob Gatekeeper die App akzeptiert. Zum
  Schluss fragt es GitHub, ob das Asset dort liegt: Ein lokal erfolgreicher
  Ablauf sagt nichts darüber, was veröffentlicht ist.

  Übernommen aus Tippis Release-Pfad, nicht neu erfunden: `archive` +
  `exportArchive` statt `build`. Manuelles Signieren ohne Profil-Angabe bettet
  gar kein Provisioning-Profil ein — unsichtbar, solange die App keine
  Entitlements hat, und ein Startabbruch durch `amfid` (-413), sobald doch.

## [0.2.1] — 2026-09-22

### Behoben

- **Zwei Ankreuzfelder untereinander mit umgekehrter Logik.** „Erledigte
  Erinnerungen **anzeigen**" stand direkt über „Vergangene Termine
  **ausblenden**" — angekreuzt bedeutete einmal mehr und einmal weniger zu
  sehen. Beide fragen jetzt positiv: **„Vergangene Termine anzeigen"**.
  Apples HIG rät von negativ formulierten Ankreuzfeldern ab; „ausblenden" plus
  Häkchen ist eine doppelte Negation, die man bei jedem Blick neu übersetzt.

  **Die gespeicherte Einstellung bleibt unberührt.** Intern heißt der Schlüssel
  weiter `hidePastEvents`; die Oberfläche liest ihn nur umgekehrt. Ein
  Umbenennen hätte bei jedem bestehenden Nutzer die Einstellung still
  umgedeutet — wer „ausblenden" angehakt hatte, hätte plötzlich alles gesehen.
  Eine Umbenennung, die Verhalten ändert, ist keine Umbenennung.

## [0.2.0] — 2026-09-22

### Neu

- **Prominenter Hinweis vor dem nächsten Termin** — zwei Kanäle, **beide ab
  Werk aus** und einzeln schaltbar. Eine Unterbrechung erteilt man, man erbt
  sie nicht.
  - **Systemmitteilung** mit Titel, Uhrzeit und Dauer. Die Berechtigung wird
    erst beim Einschalten erfragt, nie beim Start. Verweigert macOS sie,
    springt der Schalter zurück und Kalli sagt es — ein Schalter, der „an"
    zeigt und nichts tut, wäre eine Behauptung.
  - **Pulsierender Punkt in der Leiste**, Wechsel zwischen `●` und `○`.
    Bewusst zwei Zeichen **gleicher Breite**: ein Wechsel zwischen Zeichen und
    Nichts ließe die Leiste im Sekundentakt springen. Der Sekundentakt läuft
    nur innerhalb der Vorlaufzeit und wird danach abgeräumt.
- **Vorlauf 5, 10 oder 30 Minuten** — gemeinsam für beide Kanäle. Zwei
  getrennte Zeiten für dieselbe Frage wären zwei Zahlen, die auseinanderlaufen.
- **Kein Doppel-Alarm:** Kalli meldet nur Termine, die im Kalender keinen
  eigenen Alarm tragen. Sonst klingelt es zweimal für denselben Termin — und
  dann glaubt man keinem von beiden.

### Behoben

- **Mitteilungen wären bei offenem Popover stillschweigend unterdrückt worden.**
  macOS zeigt sie nicht, wenn die App vordergründig ist — also genau dann, wenn
  man in den Kalender schaut. Ein `UNUserNotificationCenterDelegate` erzwingt
  die Anzeige.
- **Doku-Drift aus 0.1.1 nachgezogen.** Sowohl die In-App-Hilfe als auch der
  Erklärtext in den Einstellungen behaupteten noch, ein laufender Termin
  verdränge den nächsten und „laufende Termine erscheinen hier nie". Beides war
  seit 0.1.1 falsch.

## [0.1.3] — 2026-09-22

### Behoben

- **Bei überlappenden Terminen stand der falsche in der Leiste.** Laufen
  mehrere gleichzeitig, gewinnt jetzt der, der **zuerst endet**. Vorher nahm
  Kalli den mit dem frühesten Start — und damit bei „Praxis 08:00–16:00" acht
  Stunden lang die Praxis, obwohl um 10:00 ein Termin über 30 Minuten darin
  lag. Wer wissen will, wann er wieder frei ist, meint den nächsten
  Endzeitpunkt, nicht den ältesten Anfang.
- **Bei gleicher Startzeit gewinnt der kürzere Termin.** „P&O 10:00–10:30" ist
  konkreter als „Abfrage 10:00–12:00". Vorher entschied die Reihenfolge, in der
  EventKit die Termine zufällig lieferte.
- **Der Messpunkt fürs Abhaken war stumpf.** Die Bestätigung lief auf Stufe
  `info`, und die hält macOS nur im Speicher — im Protokoll stand danach
  nichts. Jetzt `notice`, also dauerhaft nachlesbar.

## [0.1.2] — 2026-09-22

### Neu

- **Countdown in der Leiste** — der nächste Termin steht jetzt mit „in 13 Min."
  dort. Nur für heute: „morgen 08:00 Praxis in 22:15 Std." wäre eine Zahl, die
  niemand liest — der Tagesname sagt es schon.

### Behoben

- **Abgehaktes wurde nicht nachgeprüft.** Ein `save()` ohne Fehler heißt nur,
  dass der Aufruf durchgelaufen ist — nicht, dass das Kennzeichen steht. Kalli
  liest das Häkchen jetzt frisch aus EventKit zurück und meldet ausdrücklich,
  wenn Apple Erinnerungen die Änderung nicht übernommen hat. Vorher blendete
  sich die Zeile nach drei Sekunden aus und sah nach Erfolg aus, egal was
  wirklich passiert war.
- **Die Fehlermeldung lag unter der Falz.** Sie stand innerhalb der
  Scrollfläche hinter der Terminliste und war bei voller Agenda nur nach
  Scrollen zu sehen. Eine Meldung, die man suchen muss, ist keine — sie hat
  jetzt einen festen Platz über der Fußzeile.
- **Messpunkt für das Abhaken**, lesbar von außen:
  `log show --last 15m --predicate 'subsystem == "com.kalli.app"' --info`

## [0.1.1] — 2026-09-22

Zwei Befunde aus dem ersten Tag im Alltag. Beide gemessen, nicht vermutet.

### Behoben

- **Die Leiste war nach jedem Start leer, bis man das Symbol anklickte.**
  `reload()` stieg aus, solange kein Monat geladen war — und geladen wurde
  ausschließlich vom Popover. Der Minuten-Timer rechnete also brav über eine
  leere Liste: Erfolg gemeldet, während die Vorbedingung verletzt war. Die App
  lädt jetzt beim Start selbst, sofern die Berechtigung schon erteilt ist. Der
  Vorsatz, beim Login **keinen** Berechtigungsdialog aufzuwerfen, bleibt
  unangetastet — es wird nur der Status gelesen, nie gefragt.
- **Ein laufender Termin verdrängte den nächsten vollständig.** Bei
  „Praxis 08:00–16:00" hieß das acht Stunden Fortschrittsbalken, während zwei
  Termine um 10:00 die Leiste nie erreichten. Jetzt gilt: **was kommt, schlägt
  was läuft** — sobald der nächste Termin in Vorlaufzeit ist, steht er in der
  Leiste. Der Fortschritt des laufenden Termins bleibt im Popover, wo Platz
  dafür ist.

## [0.1.0] — 2026-09-21

Erste Fassung, in einer Sitzung gebaut.

### Enthalten

- **App-Symbol** — Kalli als 3D-Maskottchen, Geschwister von Tippi: gleiche
  Bauform, gleiche Farbwelt, aber ein Kalenderblatt statt einer Sprechblase
- **App-Symbol in der Hilfe sichtbar** — Kalli hat kein Dock-Symbol und kein
  „Über"-Fenster; ohne diesen Platz wäre das Maskottchen nur im Finder zu sehen
- **Menüleisten-Symbol** — Kallis Kopf-Silhouette mit der heutigen Tageszahl.
  Gleiche Kopfform wie Tippis Leistensymbol, damit beide Apps nebeneinander als
  Familie lesbar sind; an die Stelle des Visiers tritt die Zahl. Template-Image
  (folgt Hell/Dunkel), abschaltbar
- **Hilfe, Änderungen und Rechtliches in der App** — als Dateien im Bundle,
  bei jedem Build frisch gespiegelt; die Versionsnummer kommt aus der Info.plist
- **Start bei der Anmeldung** über `SMAppService`, Systemzustand wird gelesen
  statt gespiegelt
- **Fortschritt laufender Termine** — Balken im Popover, Restzeit in der Leiste;
  nur für Termine, die heute begannen und unter 12 Stunden dauern
- **Hinweis auf Kommendes** mit einstellbarer Vorlaufzeit
- **Aufgaben direkt abhaken** — ein Klick auf den Kreis setzt das
  Erledigt-Kennzeichen in der Erinnerungen-App, ein weiterer nimmt es zurück.
  Der Marker ist zugleich der Schalter; ein separater Knopf wäre eine zweite
  Stelle für dieselbe Information. Fehler werden angezeigt statt geschluckt —
  ein Häkchen, das sichtbar gesetzt wird und nicht ankommt, ist schlimmer als
  eine Fehlermeldung.
  **Damit gilt „Kalli schreibt nie" nicht mehr.** Geschrieben wird ausschließlich
  dieses eine Kennzeichen; Info.plist, RECHTLICHES, HILFE und README sind
  entsprechend nachgezogen.
- **Vorlaufzeit für den nächsten Termin in der Leiste** — 15 Min., 30 Min.,
  1 Stunde oder 2 Stunden. Davor bleibt die Leiste schmal. Eigener Wert,
  getrennt vom Popover-Hinweis: Die Leiste ist immer sichtbar und muss knapp
  bleiben, das Popover sieht man nur auf Klick
- **Eigene Akzentfarbe** (`#3070F0`, aus der Tippi-Familie) statt der
  System-Akzentfarbe, als Verlauf mit weichem Schein. Heute ist jetzt ein
  gefüllter **Kreis**, der ausgewählte Tag ein Ring — Kreise wirken leichter
  als Kacheln und sind die Form, die Apple für „jetzt" verwendet
- **Eigener Fortschrittsbalken** mit runden Enden statt `ProgressView(.linear)`;
  der Systembalken bringt eigene Höhe, Einfassung und eine eckige Spur mit, die
  sich nicht anpassen lassen
- **Hinweisfläche** in Markenfarbe mit feiner Kontur statt grauem Kasten
- **Schriftgröße in fünf Stufen** — über `dynamicTypeSize` für alle Texte, plus
  ein Layoutfaktor für Rasterzellen und Fensterbreite. Beides muss zusammen
  skalieren; eine Stufe statt Punktwerte je Textstelle, weil die App durchgehend
  semantische Schriften nutzt. *Nachgebessert:* Das Monatsraster nutzte feste
  Punktgrößen (`.system(size:)`), die `dynamicTypeSize` grundsätzlich ignorieren —
  dort wirkt jetzt derselbe Faktor wie für die Zellen
- **Nachleuchten beim Abhaken** — die erledigte Aufgabe bleibt drei Sekunden
  sichtbar (durchgestrichen, abgedunkelt, mit Rückgängig-Knopf) und blendet
  dann aus. Vorher verschwand sie im selben Moment wie der Klick, womit ein
  Versehen von einer Absicht nicht zu unterscheiden war
- **Vergangene Termine ausblendbar** — nur für den heutigen Tag, ganztägige
  Termine und Aufgaben bleiben sichtbar. Ein Hinweis unter der Liste nennt die
  Zahl der verborgenen Einträge und zeigt sie auf Klick wieder
- **Tagesliste in drei Gruppen** — Ganztägig, Termine, Aufgaben, je mit eigener
  Markerform
- Menüleiste: Datum in frei wählbarem Format; optional der nächste Termin,
  auf eine feste Zeichenzahl gekürzt, damit die Leistenbreite nicht springt
- Popover mit Monatsraster (Kalenderwochen abschaltbar), Punktmarkierung an
  Tagen mit Einträgen, Sprung zu „Heute"
- Tagesliste mit Terminen **und Erinnerungen**; Termine zuerst, Erinnerungen
  darunter, weil sie oft keine Uhrzeit haben
- Kalender und Erinnerungslisten einzeln ein-/ausblendbar, nach Account gruppiert
- Hell/Dunkel folgt dem System; Liquid Glass auf dem Popover
- Klare Anleitung statt leerer Liste, wenn die Berechtigung fehlt

### Bewusst nicht enthalten
Termine anlegen/ändern, Aufgaben anlegen/umbenennen/löschen, Natural-Language-Eingabe, Weltzeituhren,
Zeitzonen-Schieberegler, Videokonferenz-Erkennung, Datumsrechner, Shortcuts.

### Behoben während der Entwicklung

- **Absturz beim ersten Erteilen der Berechtigung.** Das Mapping der
  Erinnerungen stand in einer `@MainActor`-Klasse und erbte deren Isolation,
  lief aber auf EventKits Queue. Swift 6 prüft das zur Laufzeit
  (`_dispatch_assert_queue_fail`). Jetzt explizit `nonisolated`.
- **App war in der Menüleiste unsichtbar** — ein reines Text-Label verschwindet
  spurlos, wenn der Text leer ist. Das Symbol wird jetzt immer gezeichnet.
- **Einstellungen waren unerreichbar** — `openSettings()` läuft in einer
  `LSUIElement`-App wirkungslos durch. Die Einstellungen liegen jetzt im
  Popover selbst.
- **Erinnerungen ohne Uhrzeit zeigten „00:00"** — ein Fälligkeitsdatum ohne
  Zeitanteil liefert Mitternacht; das ist keine Uhrzeit, sondern die
  Abwesenheit einer.
- **Ein Termin von gestern galt als „läuft gerade"** — `start <= now && end > now`
  trifft auch mehrtägige Termine.
- **Terminliste war auf eine Zeile gequetscht** — eine `ScrollView` hat keine
  eigene Höhe und bekommt im `VStack` sonst nur das Minimum.
- **Heute und ausgewählter Tag sahen gleich aus** — dieselbe Farbe in zwei
  Deckkraftstufen sind keine zwei Zustände. Jetzt Füllung gegen Ring.

### Technische Entscheidungen
- Kein RxSwift, keine externen Pakete — `@Observable`, SwiftUI, `MenuBarExtra`
- Swift 6 mit `SWIFT_STRICT_CONCURRENCY: complete`, Build warnungsfrei
- Kein `nonisolated(unsafe)` und kein `assumeIsolated`: EventKit-Objekte werden
  im Callback sofort in `Sendable`-Werte gemappt, statt die Isolationsgrenze
  mit einer Behauptung zu überqueren
- Wiederkehrende Termine werden von EventKit expandiert, nicht selbst gerechnet
- Ganztägige Termine werden nur nach Kalenderdatum verglichen (sie haben keine
  Zeitzone und rutschen sonst auf den Vortag)
- **Kein Sparkle.** Automatische Updates brauchen einen öffentlich erreichbaren
  Appcast; das Repo ist privat. `git pull && make install` ist der Update-Weg.
- **Doku als Bundle-Ressource statt als Swift-String**, plus ein Gate, das eine
  Installation blockiert, wenn die Doku dem Code hinterherhinkt
