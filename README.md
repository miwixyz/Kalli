# Kalli

<img src="assets/Kalli-App_Icon-1024.png" width="128" align="right" alt="Kalli">

Menüleisten-Kalender für macOS. Bewusst klein.

Zeigt Datum, Monatsraster, Termine und Erinnerungen — und sonst nichts.

**Website:** [kalli.mwlr.dev](https://kalli.mwlr.dev/) ·
**Kurzvorstellung zum Weitergeben:** [docs/ONE-PAGER.md](docs/ONE-PAGER.md) ·
**Herunterladen:** [neuestes Release](https://github.com/miwixyz/Kalli/releases/latest)

## Warum es das gibt

Es gibt gute Menüleisten-Kalender. [Calendr](https://github.com/pakerwreah/Calendr)
(MIT, sehr ausgereift) und [Dato](https://sindresorhus.com/dato) (~15 € einmalig)
sind beide besser gepflegt als dieses Projekt es je sein wird — wer ihre Funktionen
braucht, sollte sie nehmen.

Kalli existiert für den umgekehrten Fall: Beide werden mit jedem Release *voller*,
nie leerer. Natural-Language-Eingabe, Zeitzonen-Schieberegler, 50+ Videokonferenz-Dienste,
Datumsrechner, Weltzeituhren. Wer nur wissen will, welcher Tag heute ist und was
ansteht, bezahlt das mit Oberfläche.

## Funktionen

- **Zeiterfassung (ab 0.21.0, aus MacStd übernommen):** Reiter „Zeit“ im Popover: Projekte, Start/Stopp, Pause,
  Einträge nachträglich ändern, Übersicht Woche/Monat, Export CSV/Markdown, Ton ab Werk aus. Läuft sie, zeigt die
  Menüleiste Abspielzeichen und Laufzeit. Lokal in `zeit.json` (`Kalli/Zeit/`).
- **Nächster Termin in der Notch (ab 0.12.0):** Mit [Gnotchi](https://github.com/miwixyz/Gnotchi)
  ab 0.5.0 erscheint der nächste Termin 15 Minuten vor Beginn in der Notch. Nur Titel, Beginn und
  Farbe, über einen lokalen Socket, beide Apps prüfen vorher die Developer-ID-Signatur der anderen
  (Gnotchi SECURE-DESIGN G26).
- **Nächster Termin fürs Schreibtischgerät (ab 0.17.0, ab Werk aus):** Einstellungen → Menüleiste →
  „Schreibtischgerät“. Kalli legt Titel (höchstens 40 Zeichen) und Beginn des nächsten Termins per HTTPS in einem
  eigenen Briefkasten-Worker ab, den ein Schreibtischgerät abholt. Keine Teilnehmer, Orte oder Notizen; Schlüssel im
  Schlüsselbund, keine Weiterleitungen (`Kalli/Core/KumikiTermin.swift`).
- **Schnelleingabe aus Gnotchi (ab 0.16.0, mit Gnotchi ab 0.40.0):** Gnotchis Eingabezeile in der Notch legt Termine
  und Erinnerungen in Alltagssprache an, gespeichert über Kalli auf derselben geprüften
  Verbindung. Kalli prüft jede Anfrage selbst und nimmt per ⌘Z nur gerade angelegte Einträge
  zurück (`docs/SECURE-DESIGN.md` K2, Gnotchi G61).

- **Menüleiste:** Datum in frei wählbarem Format, optional ein Termin mit
  Countdown („10:00 P&O in 13 Min.", Titel auf feste Länge gekürzt, damit die
  Leistenbreite nicht springt). Ein Schalter, drei Zustände sind damit
  erreichbar: nächster Termin · laufender Termin, wenn nichts ansteht · **gar
  keiner**
- **Popover:** Monatsraster mit Kalenderwochen, Punkt an Tagen mit Einträgen,
  Tagesliste mit Terminen und Erinnerungen
- **Wochentage hervorheben** in einer wählbaren Farbe (z. B. jeder Donnerstag rot)
- **Kalender und Erinnerungslisten einzeln ein- und ausblendbar**, nach Account gruppiert
- **Kalendergruppen** („Arbeit“, „Privat“, bis zu neun): Auswahl sichern, umschalten im Popover oder mit command 1–9
- **Hell/Dunkel** folgt dem System, oder fest per Knopf unten im Popover (System → Hell → Dunkel)
- **Glas-Sprache der App-Familie** (wie Knippi 0.7.0): ruhig lebender Verlauf als Popover-Hintergrund,
  Kopf- und Fußleiste als schwebende Glaskapseln, Inhalte auf festen Karten, leuchtende Akzent-Pille
  für den gewählten Reiter und den heutigen Tag (`Kalli/UI/FamilyGlassKit.swift`, `PopoverChrome.swift`)
- **Glasgruppen** (ab 0.13.0): Lichtkante, die dem Mauszeiger folgt; die Reiter der Einstellungen
  sind eine gleitende Pille (`Kalli/UI/GlassEffects.swift`)
- **Bedienungshilfen:** kräftigere Farben bei „Kontrast erhöhen“ (ab 0.13.0), jeder Symbol-Knopf
  hat einen Namen für VoiceOver
- **Neuerungen im Update-Fenster** (ab 0.13.0): Sparkle zeigt, was in der neuen Version steckt
- **Design der App-Familie** (ab 0.6.0): Farbwelt „Schiefer“, Akzent Schieferindigo, Schrift
  **Plus Jakarta Sans** (SIL OFL, mitgeliefert, Lizenz in `THIRD-PARTY-LICENSES.md`). Farben und
  Schrift kommen aus `Kalli/UI/FamilyTheme.swift`, einer Kopie der Vault-Vorlage
  „App-Familie Design-System“. Werte dort ändern, nicht in Kalli
- **Tagesliste nach Art gruppiert:** Ganztägig, Termine, Aufgaben — je mit
  eigener Markerform, damit die Bedeutung nicht allein an der Kalenderfarbe hängt.
  „Ganztägig“ und „Aufgaben“ lassen sich zuklappen (ab 0.10.0, Zustand bleibt gespeichert);
  Reihenfolge einstellbar, ab Werk Aufgaben zuerst
- **Fortschritt laufender Termine** — Balken im Popover, Restzeit in der Leiste.
  In der Leiste hat der **nächste** Termin Vorrang, sobald er in Vorlaufzeit ist —
  ein Tagesblock würde sonst stundenlang alles verdecken, was dazwischen liegt.
  Laufen mehrere gleichzeitig, steht der dort, der **zuerst endet**
- **Hinweis auf Kommendes** mit einstellbarer Vorlaufzeit
- **Prominenter Hinweis vor dem Termin** — Systemmitteilung und/oder pulsierender
  Punkt in der Leiste, beide **ab Werk aus** und einzeln schaltbar, Vorlauf 5/10/30 Min.
  Kalli meldet nur Termine **ohne eigenen Kalender-Alarm** — sonst klingelte es zweimal.
  Die Mitteilung enthält Titel und Uhrzeit; was das für Mitteilungszentrale und
  Sperrbildschirm bedeutet, steht in `Kalli/Resources/RECHTLICHES.md`
- **Tagesblatt auf dem Schreibtisch** (ab 0.14.0) — Papierblatt (Abreißblock mit Perforation, durch
  Ziehen blätterbar, seitlich abreißbar, Doppelklick = heute), Glas-Blatt oder Punkti-Blatt (Glas-Look der Punkti-Widgets) hinter allen Fenstern, mit Datum,
  Terminen und Aufgaben des Tages, verschiebbar, Aufgaben abhakbar. **Ab Werk aus**, liest
  dieselben Quellen wie das Popover. Passt sich an kleine Bildschirme an.
- **Tagesblatt als Widget** — Schreibtisch-Widget (Klein, Mittel, Groß) im Glas-Look der Punkti-Widgets:
  Tagesring mit LED-Tageszahl, anstehende Termine und Aufgaben von heute, in Groß mit Monat und den nächsten
  drei offenen Aufgaben aus Erinnerungen (ab 0.22.0, auch überfällige und kommende). Nur anzeigend,
  liest lokal per EventKit; ab 0.23.0 in Groß Aufgaben abhaken und mit „+“ neu anlegen, Klick auf einen Termin
  zeigt dessen Woche in Apple Kalender (ab 0.26.0 in datewlr, wenn installiert)
- **datewlr-Verbindung** (ab 0.26.0) — ist die Kalender-App datewlr installiert, öffnen Widget-Klicks dort statt in
  Apple Kalender; im Popover öffnet ein Klick den Termin dort (ab 0.26.1), per Rechtsklick „In datewlr öffnen“ für
  Termin oder Tag. Abschaltbar, ohne datewlr
  unverändert
- **Widget „Zeiterfassung“** (ab 0.23.0) — Klein und Mittel: laufendes Projekt mit mitlaufender Zeit, Pause, Stopp,
  zuletzt genutzte Projekte zum Starten, Summe von heute. Bedienung über einen gemeinsamen Ordner mit Kalli, nicht
  über Links
- **Widgets „Uhr“, „Wetter“, „Systemwerte“** (ab 0.24.0) — im Glas-Look der Punkti-Widgets: Uhr mit LED-Ziffern
  und wandernder Sekunde; Wetter mit Temperatur, Wetterlage, Höchst-/Tiefstwert und fünf Tagen (Open-Meteo, Ort als
  Text, kein Standortzugriff); Prozessor, Arbeitsspeicher, freier Speicherplatz und Netz-Durchsatz des Macs
- **Aufgaben des Tages** (ab 0.15.0) — einmal täglich zur eingestellten Stunde ein kleines
  Glasfenster oben links (verschiebbar, Stelle bleibt gespeichert) mit den heute fälligen, offenen Erinnerungen, abhakbar. **„In 1 Std.
  wieder“** schlummert, „Schließen“ gilt für den Tag. Nimmt keinen Fokus, **ab Werk aus**
- **Vollbild-Hinweis vor dem Termin** (ab 0.5.0, nach dem Vorbild von „In Your Face“) —
  Glasfläche über der unteren Bildschirmhälfte, bis Esc/Return. Bildschirme wählbar:
  alle, Hauptbildschirm oder andere. **„Zum Beginn nochmal“** holt den Hinweis
  genau zum Terminbeginn zurück. Eigener Vorlauf 0/1/2/5 Min., **ab Werk aus**. Gilt für alle Termine mit Uhrzeit,
  auch mit eigenem Alarm, nicht für ganztägige und abgelehnte. **„Link öffnen“** für
  den ersten Web-Link im Termin, nur `http`/`https`, nur auf Klick. **„Ton zum Hinweis“**
  (unveröffentlicht, **ab Werk aus**): Kallis kurzer Ton der App-Familie (Blatt-Schnippen, 0,24 s),
  sobald der Hinweis erscheint (`Kalli/Core/AlertSound.swift`)
- **Die eine Sache** (ab 0.7.0, nach dem Vorbild von [One Thing](https://sindresorhus.com/one-thing)) —
  ein Text als eigener Leisteneintrag neben dem Datum, nur solange gesetzt. Setzen im Feld oben
  im Popover, per Rechtsklick auf eine Erinnerung (verschwindet beim Abhaken, auch in der
  Erinnerungen-App) oder aus jeder App über Dienste → „Als eine Sache in Kalli“
  (`NSServices`, `Kalli/Core/OneThing.swift`). Höchstens 40 Zeichen in der Leiste
- **Start bei der Anmeldung**, abschaltbar

**Aufgaben lassen sich direkt abhaken** — ein Klick auf den Kreis setzt das Erledigt-Kennzeichen
in der Erinnerungen-App. Kalli **liest das Kennzeichen danach zurück** und meldet, wenn es nicht
angekommen ist: Ein `save()` ohne Fehler heißt nur, dass der Aufruf durchlief.

**Neue Aufgabe schnell anlegen (ab 0.10.0)** — „+“ neben AUFGABEN: Titel, Tag (Heute, Morgen,
Nächste Woche, Datum), Uhrzeit (9/12/18 Uhr oder eigene), „Dringend“ (Priorität „Hoch“).
Tag und Uhrzeit werden auch im Titel erkannt („Zahnarzt morgen 15 Uhr“, kleine feste
Wortliste in `QuickReminder.swift`, kein allgemeiner Parser). Ziel ist die Standardliste von
Apple Erinnerungen, danach wird zurückgelesen. Dringende Aufgaben mit Uhrzeit bekommen den
Vollbild-Hinweis genau zur Fälligkeit. Apples „Dringend“ (Wecker) bietet EventKit nicht an
(macOS-27-SDK geprüft), daher Priorität 1.

Ausdrücklich nicht enthalten: Termine anlegen oder ändern, Aufgaben ändern oder löschen,
freie Natural-Language-Eingabe (über Tag/Uhrzeit beim Anlegen hinaus), Zeitzonen, Erkennung einzelner Videokonferenz-Dienste
(nur „Link öffnen“ für den ersten Web-Link), Datumsrechner.

## Bauen

```bash
make build     # xcodegen + xcodebuild
make test      # alle Tests, ohne Host-App, wenige Sekunden
make run       # bauen und aus dem build-Ordner starten
make install   # nach /Applications legen und starten (nicht über eine Release-Kalli)
```

**`make install` ist nicht optional, wenn du den Autostart willst.**
`SMAppService` verlangt eine App an einem festen Ort. Aus `build/` heraus
vergisst macOS die Registrierung beim nächsten Build. Scheitert die Anmeldung,
zeigt der Schalter den Fehler von macOS an, statt Erfolg zu behaupten. (`.notFound`
heißt dabei nur „noch nie angemeldet“ und sperrt den Schalter seit 0.8.1 nicht mehr.)

Die Signatur von `make install` ist **ad-hoc und ohne Hardened Runtime** — sie
ändert sich mit jedem Build. Liegt in `/Applications` bereits eine
**Developer-ID-signierte** Kalli (ein Release), bricht `make install` deshalb ab,
statt sie zu ersetzen: andere TCC-Identität, und ein wartendes Sparkle-Update
könnte den Build beim Beenden wieder überschreiben. Dort aktualisiert man über
den Knopf „Updates"; wer bewusst ersetzen will, entfernt die Release-Kalli
vorher selbst.

Voraussetzungen: macOS 26+, Xcode 27+, `xcodegen` (`brew install xcodegen`).

## Berechtigungen

Beim ersten Öffnen des Popovers fragt macOS nach Zugriff auf Kalender und
Erinnerungen. Kalender werden gelesen; neue Termine legt Kalli nur an, wenn du
sie in Gnotchis Schnelleingabe eingibst (ab 0.16.0). Bei Erinnerungen schreibt Kalli
das **Erledigt-Kennzeichen** (nur auf Klick) und legt ab 0.10.0 **neue Erinnerungen**
an (über das „+“ oder Gnotchis Schnelleingabe). Bestehendes wird nie umbenannt,
verschoben oder gelöscht. Gelöscht wird nur ein Eintrag, den du gerade über die
Schnelleingabe angelegt hast und per ⌘Z sofort zurücknimmst.

Wird der Dialog abgelehnt, bleibt die Liste leer. Die App zeigt dann eine
Anleitung mit Direktlink in die Systemeinstellungen, statt still nichts zu tun.

**Mitteilungen** sind eine dritte, unabhängige Berechtigung. Sie wird
ausschließlich beim Einschalten von „Systemmitteilung vor dem Termin" erfragt,
nie beim Start. Verweigert macOS sie, springt der Schalter zurück und die App
sagt es — ein Schalter, der „an" zeigt und nichts tut, wäre eine Behauptung.

Kalli gibt dabei **Titel und Uhrzeit** des Termins an macOS weiter — der einzige
Fall, in dem ein Termininhalt die App verlässt. Nichts davon geht an einen
Server. Vollständige Offenlegung inklusive Sperrbildschirm:
`Kalli/Resources/RECHTLICHES.md`.

> **Hinweis für Entwicklungs-Builds:** TCC (der Berechtigungsdienst) bindet die
> Zustimmung an die Code-Signatur. Ein unsignierter Build bekommt keinen Zugriff.
> `make run` signiert deshalb ad-hoc; nach einem Signatur-Wechsel fragt macOS erneut.

## Aufbau

```
Kalli/
  App/     KalliApp (MenuBarExtra + Settings), MenuBarLabel (Leistentext + Timer)
  Core/    CalendarStore (EventKit; schreibend: Erledigt-Kennzeichen, neue Erinnerung), QuickReminder, Preferences, Models,
           EventAlerts (Systemmitteilungen; plant idempotent, nur für Termine ohne eigenen Alarm),
           DeskPad (reine Logik des Tagesblatts: Gruppen, Blättern, Abreißen, Monatsraster)
           TaskDigest (tägliches Aufgaben-Pop-up: Zeitpunkt, Schlummern, Auswahl)
           AlertSound (Ton zum Vollbild-Hinweis, NSSound, ab Werk aus)
  UI/      PopoverView, AgendaList, MonthGrid, SettingsView, GlassBackground, GlassEffects (Glasgruppen, gleitende Pille),
           PaperPadView + DeskPadView + DeskPadWindow (Tagesblatt: Papierblatt, Glas-Blatt, Fenster), WindowDragArea,
           TaskDigestWindow (Fenster und Ansicht des Aufgaben-Pop-ups)
KalliTests/ Reine Entscheidungslogik — ohne EventKit, ohne Uhr
```

Eine direkte Abhängigkeit (**Sparkle**, für Updates), null transitive. Sonst
`@Observable` und SwiftUI — das reicht für diese Größe. Sparkle ist exakt auf
2.10.0 festgelegt, `Package.resolved` ist versioniert und pinnt die Commit-SHA;
ein verschobener Tag würde damit auffallen.

## Tests

```bash
make test
```

Die Tests in `KalliTests/` prüfen **ausschließlich reine Entscheidungslogik** —
welcher Termin in die Leiste kommt, welcher eine Mitteilung bekommt, wie
Beschriftungen und Kennungen gebildet werden. Kein EventKit, keine
Berechtigungen, keine Systemuhr: Jede geprüfte Funktion bekommt `now`
übergeben. Ein Test, der die Uhr befragt, schlägt irgendwann nachts fehl und
wird dann ignoriert statt gelesen.

Das Testziel hat **keine Host-App**: Die geprüften Dateien werden direkt ins
Testbündel kompiliert (`project.yml`), die Tests laufen im `xctest`-Agenten.
`make test` startet also keine zweite Kalli neben der installierten und braucht
keine Signatur. `Kalli/Core` ist ganz enthalten (außer `Updater.swift`, Sparkle);
braucht ein Test eine Datei von woanders, gehört sie in die `sources` von `KalliTests`.

Die Tests sind rückwirkend zu echten Fehlern geschrieben, nicht zu Zeilen. Jeder
prüft eine Regel, die einmal falsch war — mit dem Befund im Kommentar.

**Sie wurden per Mutationsprobe gegengeprüft:** Die behobenen Fehler wurden
absichtlich wieder eingebaut, um zu sehen, ob die Tests sie fangen. Dabei fiel
auf, dass einer aus dem **falschen Grund** grün war: Die Tagesgrenzen-Regel war
in seinem Aufbau von der Dauergrenze verdeckt, weil `now` mittags lag. Er ist
repariert und schreibt seine eigenen Vorbedingungen jetzt mit fest. Ein Test,
der nicht fehlschlagen kann, ist Dekoration — das prüft man einmal, oder man
weiß es nicht.

## Vier Entscheidungen, die nicht offensichtlich sind

1. **Wiederkehrende Termine werden nicht selbst aufgelöst.** `EKEventStore`
   expandiert sie inklusive Ausnahmen und verschobener Einzeltermine. Eigene
   Wiederholungslogik ist eine Fehlerquelle für Monate.
2. **Ganztägige Termine haben keine Zeitzone.** EventKit liefert sie in GMT.
   Mit lokaler Zeitzone verglichen rutschen sie auf den Vortag — deshalb wird
   bei ihnen nur das Kalenderdatum verglichen.
3. **Der Autostart-Schalter liest den Systemzustand, statt ihn zu spiegeln.**
   Ein `Bool` in den UserDefaults würde falsch, sobald jemand den Eintrag in den
   Systemeinstellungen abschaltet — dann stünde „an", während nichts startet.
   `SMAppService.mainApp.status` wird bei jedem Anzeigen frisch erfragt, und
   nach dem Umschalten wird der *tatsächliche* Zustand übernommen, nicht der
   gewünschte.
4. **Deckender Hintergrund, Glas nur auf Schwebendem.** Vollflächige Transluzenz
   mittelt das Hintergrundbild auf seine Durchschnittsfarbe; auf buntem Schreibtisch
   werden Fenster zu farbigem Nebel. Das Popover hat deshalb einen deckenden,
   lebenden Verlauf; Glas tragen nur Kopf- und Fußleiste und die Reiter. Inhalte
   liegen auf festen Karten, kein Glas auf Glas. Die zweite Glasfläche ist der Vollbild-Hinweis:
   eine kurzlebige, schwebende Fläche, also genau der Einsatzort nach Apples HIG.
5. **Signierte Testbuilds nie im Build-Ordner.** Ein mit Developer ID signiertes
   Paket schützt macOS danach vor Änderungen, und weitere Builds scheitern dann
   still mit „Operation not permitted“. `scripts/dev-signed.sh` baut nach
   `build-dev/` und signiert eine frische Kopie unter `/tmp`
   (`./scripts/dev-signed.sh -vollbildDemo` zeigt den Vollbild-Hinweis sofort, `-aufgabenDemo` das Aufgaben-Pop-up,
   nur in Debug-Builds). Das App-Symbol entsteht mit `scripts/make-icon.py` aus
   `assets/Kalli-App_Icon-quelle.png` (Maskottchen der App-Familie; das alte Glas-Symbol liegt in `design/`).

## Dokumentation

| Wo | Was |
|---|---|
| `Kalli/Resources/HILFE.md` | Bedienung — wird **in der App** unter Einstellungen → Hilfe angezeigt |
| `Kalli/Resources/RECHTLICHES.md` | Lizenz, Datenschutz, Gewährleistung — ebenfalls in der App |
| `CHANGELOG.md` | Änderungen je Version — in der App unter „Änderungen" |
| `docs/ONE-PAGER.md` | Kurzvorstellung für Werbezwecke (seit 0.8.0) — bei jeder neuen Funktion mitziehen, nur Gemessenes |
| `docs/index.html` + `style.css` | Website (GitHub Pages aus `docs/`), Design der App-Familie; `impressum.html`, `datenschutz.html` daneben. `<meta name="kalli:documented-version">` erst erhöhen, wenn die Seite gegen das Release gelesen ist |

Diese drei Dateien liegen **als Dateien im App-Bundle**, nicht als Zeichenketten
im Quelltext. `make build` spiegelt das CHANGELOG bei jedem Durchlauf frisch,
die Versionsnummer liest die App aus der `Info.plist`.

Der Grund ist eine teuer bezahlte Erfahrung aus Tippi: Eine Hilfe, die im Code
steht, driftet — sie ist eine Kopie, und Kopien veralten. Dort hing sie an einem
Tag fünf Versionen hinterher.

### Das Doku-Gate

`make install` und `make release` laufen nicht, wenn die Doku dem Code hinterherhinkt:

```bash
bash scripts/docs-gate.sh
```

Geprüft wird, was maschinell prüfbar ist — nicht, ob die Prosa gut ist:

1. Existieren `CHANGELOG.md`, `README.md`, `LICENSE`, `HILFE.md`, `RECHTLICHES.md`?
2. Kennt das CHANGELOG die Version aus `project.yml`?
3. Wurden Swift-Dateien geändert, seit die Doku zuletzt angefasst wurde?
4. Stimmt das CHANGELOG im Bundle mit dem im Repo überein?

Bewusst übergehen geht — aber nur laut, und die Begründung landet in der Ausgabe:

```bash
DOCS_WAIVER="nur Formatierung" make release
DOCS_WAIVER="nur Formatierung" make install   # nur ohne Release-Kalli in /Applications
```

Beim allerersten Lauf hat das Gate sofort eine fehlende `LICENSE` gefunden, die
beim Umbenennen des Projekts verloren gegangen war.

## Installieren auf einem zweiten Mac

Ohne Xcode, ohne Anmeldung, ohne geklontes Repo.

**Im Browser:** [neuestes Release](https://github.com/miwixyz/Kalli/releases/latest)
→ ZIP laden → doppelklicken → `Kalli.app` nach *Programme* ziehen.

**Auf der Kommandozeile:**

```bash
gh release download --repo miwixyz/Kalli --pattern '*.zip'   # ohne Tag = neuestes
ditto -x -k Kalli-*.zip . && mv Kalli.app /Applications/ && open /Applications/Kalli.app
```

> **Hier steht bewusst keine Versionsnummer.** Sie stand hier, und sie war nach
> drei Releases falsch — obwohl die Hausregel „README im selben Commit wie das
> Release" existiert. Eine Anleitung, die bei jedem Release von Hand
> nachgezogen werden muss, wird irgendwann nicht nachgezogen. `gh release
> download` ohne Tag nimmt das neueste; `Kalli-*.zip` passt auf jede Version.

> **`ditto`, nicht `unzip`.** `unzip` zerstört die Bundle-Metadaten eines
> signierten `.app`; Gatekeeper meldet danach „a sealed resource is missing or
> invalid" und die App sieht beschädigt aus, obwohl das Release einwandfrei ist.
> Ein Doppelklick im Finder ist ebenfalls sicher — das Archivierungsprogramm
> macht es richtig.

Das Asset ist mit **Developer ID signiert und notarisiert** — Gatekeeper lässt es
ohne Rechtsklick-Umweg starten. macOS fragt einmal nach Kalender- und
Erinnerungszugriff, danach nicht mehr: TCC bindet die Zustimmung an die
Code-Signatur, und die bleibt über Releases hinweg stabil.

Das Asset ist **ohne Anmeldung** ladbar — gegengeprüft mit `curl` ohne Token
gegen das anonym geladene Bundle: `accepted · source=Notarized Developer ID`.

## Release bauen

```bash
make release-dry-run    # Vorbedingungen zeigen, nichts bauen
make release            # signieren, notarisieren, GitHub-Release
make release PUBLISH=0  # alles außer der Veröffentlichung
```

Voraussetzungen auf dem Mac, der released: Developer-ID-Zertifikat im
Schlüsselbund und ein `notarytool`-Profil (Standard `tippi-notary`, anders über
`NOTARY_PROFILE=...`). Anlegen mit `xcrun notarytool store-credentials`.

Das Skript prüft **vor** dem Bauen, ob Zertifikat und Profil vorhanden sind, ob
der Baum sauber ist, ob das CHANGELOG die Version kennt und ob **alle Tests
bestehen** — und **nach** dem Bauen, ob wirklich mit Developer ID signiert wurde, ob das Hardened Runtime
aktiv ist, ob Apple die Notarisierung angenommen hat, ob das Ticket angeheftet
ist und ob Gatekeeper die App akzeptiert. Zum Schluss fragt es GitHub, ob das
Asset tatsächlich dort liegt. Ein lokal erfolgreicher Ablauf sagt nichts
darüber, was veröffentlicht ist.

## Aktualisieren

Kalli aktualisiert sich über **Sparkle** — aber nur, wenn du es erlaubst.

- **Ab Werk aus.** Beim ersten Mal fragt Sparkle, ob automatisch gesucht werden
  darf. Sagst du nein, gibt es keinen Netzwerkzugriff.
- **Von Hand** jederzeit über den Knopf **„Updates“** unten im Popover.
- **Findet die automatische Prüfung ein Update**, öffnet Kalli kein Fenster
  (das läge bei einer Menüleisten-App hinter anderen Apps), sondern meldet es
  sanft: eine Mitteilung und der Knopf zeigt **„Update X“**. Ein Klick auf
  eines von beiden öffnet das Update-Fenster vorn. Seit 0.4.9.
- **In der Notch (ab 0.11.0):** Läuft [Gnotchi](https://github.com/miwixyz/Gnotchi)
  ab 0.4.0, meldet Kalli ein bereites Update auch dorthin, bis es installiert ist.
  Ein Klick in der Notch öffnet das Update-Fenster. Gemeldet werden nur App-Name
  und Versionsnummer über eine lokale Systemmeldung, und nur an ein
  Developer-ID-signiertes Gnotchi (Abschnitt 9a im Sicherheitsentwurf).
- **Zwei Signaturen** werden geprüft, bevor etwas ersetzt wird: die
  EdDSA-Signatur des Archivs gegen den in der App eingebauten öffentlichen
  Schlüssel, und Apples Developer-ID-Signatur. **Nicht** „schlägt eine fehl,
  bricht Sparkle ab" — so stand es hier bis 0.4.9, und es war falsch: Sparkle
  akzeptiert, wenn eine der beiden besteht (für Schlüsselwechsel). Deshalb setzt
  Kalli seitdem `SUVerifyUpdateBeforeExtraction`: Die EdDSA-Signatur ist für
  ZIP-Updates Pflicht und wird vor dem Entpacken geprüft; die Code-Signatur
  muss unversehrt sein, darf aber von einem anderen Zertifikat stammen. Wirksam
  für Updates **aus** der ersten Version mit diesem Schlüssel heraus.
- Der **Appcast liegt im Repo** (`appcast.xml`), nicht in einem Gist: Jede
  Änderung daran ist damit ein öffentlicher, datierter Commit — die billigste
  Manipulationserkennung, die zu haben ist.

Auf einem Entwicklungs-Mac **ohne** Release-Kalli weiterhin: `git pull && make install`.
Liegt dort ein Release, verweigert `make install` das Überschreiben (siehe **Bauen**).

Vollständiger Sicherheitsentwurf — Datenflussdiagramm, STRIDE je
Vertrauensgrenze, Missbrauchsfälle, verworfene Alternativen und die bewusst
getragenen Restrisiken — in
[`docs/AUTO-UPDATE-DESIGN.md`](docs/AUTO-UPDATE-DESIGN.md).

## Lizenz

MIT — siehe [LICENSE](LICENSE). Rechtliche Hinweise und Datenschutz stehen in
`Kalli/Resources/RECHTLICHES.md` und in der App unter Einstellungen → Hilfe →
Rechtliches.

**Kurz zum Datenschutz:** Kein Server, keine Analyse, keine Kennungen. Kalender
werden gelesen, neue Termine nur über Gnotchis Schnelleingabe angelegt; bei Erinnerungen
wird das Erledigt-Kennzeichen gesetzt und auf Wunsch eine neue Erinnerung angelegt. Gespeichert werden nur die eigenen Einstellungen.

**Netzwerkzugriffe:** die Update-Prüfung bei GitHub — ab Werk **aus**,
beim ersten Mal wird gefragt. GitHub sieht dabei IP-Adresse und installierte
Version, nichts darüber hinaus. Dazu, nur wenn du es einrichtest: der Briefkasten
fürs Schreibtischgerät (ab 0.17.0) und das Wetter-Widget (ab 0.24.0, Open-Meteo
bekommt Ortsname, Ortskoordinaten und IP-Adresse).

**Eine Ausnahme, benannt statt versteckt:** Sind Systemmitteilungen
eingeschaltet (ab Werk **aus**), gibt Kalli Titel und Uhrzeit des Termins an
macOS weiter — und damit an Mitteilungszentrale und möglicherweise den
Sperrbildschirm. Alles bleibt auf dem Gerät. Vollständig in
`Kalli/Resources/RECHTLICHES.md`.
