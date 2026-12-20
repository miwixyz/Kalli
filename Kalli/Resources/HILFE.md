# Kalli — Hilfe

Kalli zeigt deinen Kalender im Menübalken. Bestehende Termine werden nur gelesen; Aufgaben lassen sich direkt abhaken und schnell neu anlegen.

## Menüleiste

**Kallis Symbol** — ein Kalenderblatt mit der heutigen Tageszahl darin — ist
ab Werk sichtbar und unter Einstellungen → Menüleiste abschaltbar.

Jede App der Familie hat in der Leiste ihre eigene Form, damit sie nebeneinander
gut zu unterscheiden sind. Kallis Form ist das Kalenderblatt mit zwei Ringen.
Läuft eine Zeiterfassung, steht im Blatt das Abspielzeichen statt der Tageszahl,
bei Pause zwei Striche. Das Symbol ist damit zugleich Marke und Information. Daneben lassen sich
einblenden:

- **Datum als Text** — Format frei wählbar (`EEE d. MMM` → Mo 21. Sep)
- **Termin in der Leiste** — Uhrzeit, Titel und Countdown („10:00 P&O in 13 Min."),
  gekürzt auf eine feste Länge, damit die Breite der Leiste nicht bei jedem
  Terminwechsel springt.
  Ist der Termin nicht heute, steht der Tag davor („morgen 08:00 Praxis") — dann
  ohne Countdown, weil der Tagesname die Angabe schon trägt.

  **Er erscheint erst kurz vorher** — wählbar 15 Min., 30 Min., 1 Stunde oder
  2 Stunden (Einstellungen → Menüleiste). Davor bleibt die Leiste schmal. Ein
  Termin, der erst in fünf Stunden beginnt, ist in einer stets sichtbaren Leiste
  kein Hinweis, sondern Belegung.

  Die Vorlaufzeit ist bewusst **getrennt** von der des Popover-Hinweises: Das
  Popover sieht man nur, wenn man es öffnet — dort darf früher gewarnt werden.
- **Restzeit des laufenden Termins** — erscheint, solange **kein** Termin in
  Vorlaufzeit ansteht. Was kommt, schlägt was läuft: Bei „Praxis 08:00–16:00"
  würde die Praxis sonst acht Stunden lang alles verdecken, was dazwischen
  liegt.

  Laufen mehrere Termine gleichzeitig, steht der in der Leiste, der **zuerst
  endet** — nicht der, der zuerst begann.

  Auch **über Mitternacht**: Ein Nachtdienst 22–06 zeigt um 03:00 seine
  Restzeit. Ausgenommen sind nur Termine über 12 Stunden — dort sagt eine
  Restzeit nichts.

  **Ganz ohne Termin in der Leiste:** „Termin in der Leiste anzeigen"
  abschalten. Dann erscheint weder ein kommender noch ein laufender — nur
  Symbol und Datum. Der Fortschrittsbalken **im Popover** bleibt davon
  unberührt; der hängt an „Fortschritt laufender Termine". Wer wissen will, wann er wieder frei
  ist, meint den nächsten Endzeitpunkt. Die Leiste wandert damit von innen nach
  außen: erst der 30-Minuten-Termin, dann der zweistündige, dann der Tagesblock.

Die Leiste zeigt immer, was **jetzt** ansteht — unabhängig davon, welchen Monat
das Popover gerade zeigt oder ob es seit Tagen nicht geöffnet wurde.

Schaltest du Symbol *und* Datum ab, bliebe der Eintrag leer und Kalli wäre in
der Leiste nicht mehr auffindbar. Das Symbol bleibt in dem Fall sichtbar —
ebenso, wenn der Text aus einem anderen Grund leer wäre (z. B. ein leeres
Datumsformat).

### Prominenter Hinweis vor dem Termin

Zwei Kanäle, **beide ab Werk aus** und einzeln schaltbar (Einstellungen →
Menüleiste). Eine Unterbrechung erteilt man, man erbt sie nicht.

- **Systemmitteilung** — erscheint oben rechts mit Titel, Uhrzeit und Dauer,
  auch im Vollbild und auch dann, wenn du gerade nicht in die Leiste schaust.
  Die Berechtigung wird **erst beim Einschalten** erfragt. Verweigert macOS sie,
  springt der Schalter zurück und Kalli sagt es — ein Schalter, der „an" zeigt
  und nichts tut, wäre eine Behauptung.
- **Pulsierender Punkt in der Leiste** — wechselt im Sekundentakt zwischen `●`
  und `○`. Bewusst zwei Zeichen gleicher Breite: ein Wechsel zwischen Zeichen
  und Nichts ließe die Leiste im Sekundentakt springen. Der Takt läuft nur
  innerhalb der Vorlaufzeit, nicht dauerhaft.

Der **Vorlauf** gilt für beide Kanäle gemeinsam: 5, 10 oder 30 Minuten. Zwei
getrennte Zeiten für dieselbe Frage („wann will ich Bescheid?") wären zwei
Zahlen, die auseinanderlaufen.

**Kalli meldet nur Termine ohne eigenen Alarm.** Trägt der Termin im Kalender
schon eine Erinnerung, meldet Apple Kalender selbst — Kalli hält dann still.
Zwei Klingeln für denselben Termin sind kein doppelter Hinweis, sondern einer,
dem man nicht mehr glaubt.

> **Was die Mitteilung enthält:** Titel und Uhrzeit des Termins. macOS speichert
> sie bis zur Auslieferung, danach steht sie in der Mitteilungszentrale, und je
> nach deinen Einstellungen erscheint der Titel **auf dem Sperrbildschirm**.
> Neben „Link öffnen“ im Vollbild-Hinweis ist das der einzige Fall, in dem ein
> Termininhalt Kalli verlässt. Nichts geht an einen Server. Wer keine Titel auf dem Sperrbildschirm will: macOS-
> Einstellungen → Mitteilungen → Kalli → *Vorschau anzeigen: Wenn entsperrt*.
> Details in **Rechtliches**.

Kalli plant die Mitteilungen bei jeder Kalenderänderung, nach dem Aufwachen,
beim Tageswechsel und stündlich neu. Wurde die Erlaubnis später in den
Systemeinstellungen entzogen, plant Kalli nichts und zeigt unter Einstellungen →
Menüleiste einen orangen Hinweis.

Eine Mitteilung kann ausbleiben, wenn der Mac aus ist, schläft oder „Nicht
stören" aktiv ist. Für Unverzichtbares bleibt der Alarm im Kalender selbst der
verlässlichere Weg.

### Vollbild-Hinweis vor dem Termin

Der dritte Kanal, für alle, die in der Arbeit versinken und Mitteilungen
übersehen. **Ab Werk aus**, einzuschalten unter Einstellungen → Menüleiste →
Vollbild-Hinweis.

- Kurz vor Beginn legt sich eine Glasfläche über die untere Bildschirmhälfte,
  darüber ein Verlauf. Deine Arbeit bleibt oben sichtbar.
- **Zeigen auf:** alle Bildschirme (ab Werk), nur den **Hauptbildschirm** (der mit
  der Menüleiste) oder nur die **anderen Bildschirme**. Ist bei „Andere
  Bildschirme“ nur ein Bildschirm angeschlossen, etwa am MacBook unterwegs,
  erscheint der Hinweis dort, statt unsichtbar zu bleiben.
- Du siehst Titel, Uhrzeit und einen Countdown („Beginnt in 1 Min.“).
- **Schließen** mit Esc, Return oder dem Knopf „Schließen“.
- **„Zum Beginn nochmal“** schließt den Hinweis und holt ihn **genau zum
  Terminbeginn** zurück, egal welcher Vorlauf eingestellt ist. Bei 5 Minuten
  Vorlauf heißt das: in 5 Minuten noch einmal. Der Knopf fehlt, wenn der Termin
  in weniger als 30 Sekunden beginnt oder schon läuft. Beim zweiten Mal gibt es
  ihn deshalb nicht mehr. Beendest du Kalli zwischendurch, ist das Nochmal vergessen.
- **Eigener Vorlauf:** zum Beginn, 1, 2 oder 5 Minuten. Getrennt vom Vorlauf der
  Mitteilung, denn die warnt vor, der Vollbild-Hinweis holt dich im letzten
  Moment aus der Arbeit.
- Gilt für **alle Termine mit Uhrzeit**, auch mit eigenem Kalender-Alarm. Das
  ist ein anderer Kanal als eine Mitteilung, und gerade wichtige Termine haben
  meist einen Alarm. Nicht für ganztägige Termine und **nicht für abgelehnte
  Einladungen**.
- **Dringende Aufgaben (ab 0.10.0):** Eine offene Erinnerung mit Priorität „Hoch“
  (in Apple Erinnerungen „!!!“, in Kalli ein rotes Ausrufezeichen) **und Uhrzeit**
  bekommt den Hinweis ebenfalls, und zwar **genau zur Fälligkeit**, ohne Vorlauf. Oben
  steht dann „Dringend · jetzt fällig“. „Zum Beginn nochmal“ gibt es dafür nicht.
  Der Schalter „Vollbild-Hinweis“ muss dafür an sein.
- **Ton zum Hinweis** (ab Werk aus): Kallis kurzer Ton (ein Blatt-Schnippen,
  knapp eine Viertelsekunde), sobald der Hinweis erscheint, auch beim zweiten Mal
  zum Beginn. Die Systemmitteilung behält ihren eigenen Ton.
- Beginnen mehrere Termine gleichzeitig, stehen sie in **einem** Hinweis.
- Schläft der Mac zum Zeitpunkt, holt Kalli den Hinweis nach dem Aufwachen nach,
  aber nur bis 5 Minuten nach Beginn.

### Aufgaben des Tages (ab 0.15.0)

Einmal am Tag zeigt Kalli dir die Aufgaben, die heute fällig sind. **Ab Werk aus**,
einzuschalten unter Einstellungen → Menüleiste → **Aufgaben des Tages**.

- Zur eingestellten **Uhrzeit** (volle Stunde, ab Werk 9 Uhr) erscheint oben links ein
  kleines Glasfenster mit den **offenen Erinnerungen, die heute fällig sind**. Es liegt
  über deinen Fenstern, nimmt dir aber weder Maus noch Tastatur weg. Du kannst es am
  Hintergrund verschieben; Kalli merkt sich die Stelle und zeigt es beim nächsten Mal dort.
- **Abhaken** direkt im Fenster: Klick auf den Kreis. Ist die letzte Aufgabe erledigt,
  schließt sich das Fenster von selbst.
- **„In 1 Std. wieder“** schließt das Fenster und holt es eine Stunde später zurück, so oft
  du willst. Das Schlummern übersteht einen Neustart von Kalli. Kurz vor Mitternacht
  wirkt der Knopf wie „Schließen“, denn in einer Stunde wären es nicht mehr die Aufgaben
  von heute.
- **„Schließen“** beendet es für heute. Morgen kommt es wieder.
- Sind zur Uhrzeit **keine offenen Aufgaben** für heute da, erscheint nichts.
- War der Mac zur Uhrzeit aus oder im Ruhezustand, kommt das Fenster beim nächsten
  Aufwachen am selben Tag.
- Gezeigt werden nur Erinnerungen mit Fälligkeit **heute** aus eingeblendeten Listen.
  Überfällige von gestern und Erinnerungen ohne Datum gehören nicht dazu. Dringende
  stehen oben, dann die mit Uhrzeit, dann die ohne. Mehr als acht werden gezählt.

**„Link öffnen“:** Steht im Termin ein Web-Link (URL-Feld, Ort oder Notizen),
zeigt der Hinweis einen Knopf mit der Zieladresse, z. B. „Link öffnen · zoom.us“.
Geöffnet wird nur auf Klick und nur `http`/`https`. Einladungen können von
Fremden stammen, und andere Adressarten könnten Programme starten. Kalli erkennt
keine einzelnen Videokonferenz-Dienste, es nimmt den ersten Web-Link.

> **Bildschirm teilen:** Der Hinweis liegt über allem, auch über einer geteilten
> Präsentation. Wer oft präsentiert, schaltet ihn vorher aus.

Das **App-Symbol** — Kalli als Maskottchen — steht unten in diesem Reiter. Es
taucht sonst nirgends auf: Kalli hat kein Dock-Symbol und kein „Über"-Fenster.

## Zeiterfassung (ab 0.21.0)

Im Popover oben zwischen **Kalender** und **Zeit** umschalten.

- **Projekt anlegen:** im Reiter Zeit unten bei „Neues Projekt“ den Namen tippen, Return. Rechtsklick auf ein
  Projekt: Umbenennen oder Löschen (löscht auch seine Einträge).
- **Starten und Stoppen:** Abspielknopf beim Projekt oder ein Klick auf die Projektzeile. Läuft schon eine Erfassung, bucht der Klick auf ein anderes
  Projekt die alte und startet die neue. **Pause** und **Weiter** halten die Zeit an; **Stoppen & buchen** legt
  den Eintrag an.
- **In der Menüleiste:** Läuft die Erfassung, zeigt das Symbol ein Abspielzeichen statt der Tageszahl und davor
  steht die Netto-Laufzeit, bei Pause zwei Striche und die Zeit steht still.
- **Kommentar:** Läuft ein Timer, kannst du im Feld „Kommentar (optional)“ notieren, woran du arbeitest. Der Text
  kommt in den Eintrag. Jeder Start und Stopp ist ein eigener Eintrag, ein Projekt hat also beliebig viele Timer.
- **Übersicht:** Woche oder Monat, nach Projekt gruppiert, mit den Pfeilen blättern. Ein Klick auf einen Eintrag öffnet ihn zum Ändern
  (Projekt, Von, Bis, Notiz, Pausen) oder Löschen.
- **Exportieren:** unten im Reiter, CSV oder Markdown, für den angezeigten Zeitraum.
- **Ton:** Schalter „Ton“ unten im Reiter, ab Werk aus; klingt nur bei Klick, nie beim Beenden.
- **Ablage:** `zeit.json` im Ordner „Application Support/Kalli“. Eine laufende Erfassung steht sofort darin und
  übersteht Absturz, Abmelden und Ausschalten. **Beenden** von Kalli bucht sie bis jetzt. Ist die Datei einmal
  unlesbar, legt Kalli sie unverändert als `zeit-defekt-…json` daneben und meldet es im Reiter.

## Die eine Sache (ab 0.7.0)

Ein Text als **eigener Eintrag in der Menüleiste**, neben dem Datum — die eine Aufgabe,
um die es gerade geht. Der Eintrag ist nur da, solange eine Sache gesetzt ist.

- **Setzen:** Kalli öffnen, oben ins Feld „Die eine Sache …“ schreiben, **Return**.
  Ein Klick auf den Eintrag in der Leiste öffnet dasselbe Feld. Das **x** entfernt ihn.
- **Eine Erinnerung nehmen:** in der Tagesliste **Rechtsklick** auf eine offene Erinnerung →
  „Als eine Sache in die Leiste“. Sie trägt dann ein Zielsymbol. Sobald du sie
  **abhakst** — in Kalli oder in der Erinnerungen-App —, verschwindet sie aus der Leiste.
- **Aus jeder App:** Text markieren → Rechtsklick → **Dienste** → „Als eine Sache in Kalli“.
  Taucht der Eintrag nicht auf: Kalli einmal neu starten; macOS liest die Dienste beim Start.
- In der Leiste stehen höchstens 40 Zeichen, der Rest steht im Feld. Zu breite Einträge
  blendet macOS sonst ohne Hinweis aus.

## Popover

- **Monatsraster** — heute ist ein gefüllter Kreis in Kallis Blau, der
  angeklickte Tag ein Ring. Ein Punkt unter der Zahl heißt: an diesem Tag steht etwas an.
- **Schriftgröße** in fünf Stufen (Einstellungen → Ansicht). Sie skaliert
  Schrift, Rasterzellen und Fensterbreite **gemeinsam** — sonst wüchse der Text
  und das Raster bliebe stehen.
- **Kalenderwochen** links, abschaltbar
- **Wochentage hervorheben** — z. B. jeder Donnerstag rot (Einstellungen → Ansicht →
  „Wochentage hervorheben“, je Wochentag eine Farbe oder „Keine“). Die Tageszahl
  steht dann in dieser Farbe; heute bleibt im Kalli-Blau.
- **Hinweis oben** — was gerade läuft oder bald beginnt, mit Fortschrittsbalken.
  Die Vorlaufzeit ist einstellbar (5 bis 240 Minuten).
- **Tagesliste** in drei Gruppen. **„Ganztägig“ und „Aufgaben“ lassen sich zuklappen:**
  Klick auf die Überschrift. Zugeklappt steht die Anzahl dahinter („AUFGABEN 3“).
  Kalli merkt sich das, auch über einen Neustart. **Reihenfolge** ab Werk: Aufgaben,
  Ganztägig, Termine — änderbar unter Einstellungen → Ansicht → Tagesliste → Reihenfolge
  (Pfeile hoch/runter).
  - **Ganztägig** (Balken-Marker)
  - **Termine** mit Uhrzeit (Kreis). Ein Termin über Mitternacht steht an
    **jedem** Tag, den er berührt; endet er genau um 00:00, nicht mehr am
    Folgetag.
  - **Aufgaben** aus der Erinnerungen-App (Kreisumriss, abgehakt = durchgestrichen).
    **Ein Klick auf den Kreis hakt die Aufgabe ab** — die Änderung landet sofort in
    der Erinnerungen-App.

    Die Zeile bleibt danach **drei Sekunden lang sichtbar**: durchgestrichen,
    abgedunkelt und mit einem **Rückgängig**-Knopf. Erst dann blendet sie aus.
    Ohne dieses Nachleuchten verschwände sie im selben Moment wie der Klick —
    und ein Versehen wäre von einer Absicht nicht zu unterscheiden.

    Sind erledigte Erinnerungen eingeblendet (Einstellungen → Ansicht), bleibt
    die Zeile ohnehin stehen; ein weiterer Klick nimmt das Häkchen zurück.

    **Wiederkehrende Aufgaben** haben kein Rückgängig: Das Abhaken rückt dort
    womöglich die Fälligkeit auf das nächste Mal, ein Zurücknehmen träfe dann
    das falsche. Versehentlich abgehakt → in der Erinnerungen-App korrigieren.

### Neue Aufgabe anlegen (ab 0.10.0)

Das **„+“ rechts neben AUFGABEN** öffnet eine Eingabezeile. Die Gruppe steht auch an
leeren Tagen da, solange Kalli auf Erinnerungen zugreifen darf.

- **Titel** eintippen, **Return** sichert, **Esc** oder das „x“ bricht ab.
- **Tag:** Heute · Morgen · Nächste Woche (Montag) · oder über das Kalendersymbol ein
  anderes Datum (es erscheint dann als eigener Knopf, z. B. „31. Okt.“).
  Vorbelegt ist der Tag, den du im Raster angeklickt hast (liegt er zurück: heute).
- **Zeit:** Ohne · 9:00 · 12:00 · 18:00 · oder über das Uhrsymbol eine eigene Uhrzeit. Mit Uhrzeit meldet
  sich Apple Erinnerungen zur Fälligkeit; ohne Uhrzeit gilt die Aufgabe für den Tag.
- **Tag und Zeit im Text:** „Zahnarzt anrufen morgen 15 Uhr“ stellt Tag und Uhrzeit
  selbst ein und speichert „Zahnarzt anrufen“. Kalli versteht: heute, morgen,
  übermorgen, Wochentage („Freitag“, „nächsten Montag“), „nächste Woche“, ein Datum
  („24.10.“, „24.10.2027“) und Uhrzeiten („15 Uhr“, „15:30“, „15.30 Uhr“, „um 9“).
  Darunter steht, was erkannt wurde. Was Kalli nicht versteht, bleibt im Titel —
  dann die Knöpfe nehmen. Ein Klick auf einen Knopf gilt, bis du den Text wieder änderst.
- **Dringend:** setzt in Apple Erinnerungen die Priorität „Hoch“ („!!!“). Mit Uhrzeit
  kommt zusätzlich Kallis Vollbild-Hinweis (siehe dort). Apples eigenes „Dringend“
  (der Wecker) ist für andere Apps nicht erreichbar.
- Gespeichert wird in deiner **Standardliste** von Apple Erinnerungen. Kalli prüft
  danach nach, ob die Aufgabe wirklich angekommen ist, und sagt es, wenn nicht.

**Vergangene Termine anzeigen** (Einstellungen → Ansicht) ist ab Werk an.
Abgeschaltet räumt sich die Liste im Lauf des Tages auf. Der Filter gilt **nur
für heute** — an anderen Tagen wäre
entweder alles vergangen oder nichts, und die Liste sähe leer statt aufgeräumt
aus. Ganztägige Termine und Aufgaben bleiben sichtbar: Eine überfällige Aufgabe
ist nicht erledigt, sondern das Gegenteil davon.

Unter der Liste steht dann, wie viele Einträge verborgen sind — ein Klick darauf
zeigt sie wieder. Eine versteckte Zeile ohne Hinweis sieht aus wie ein fehlender
Termin.

Die Farbe kommt jeweils vom Kalender, die **Form** von der Art. So bleibt die
Bedeutung erkennbar, auch wenn zwei Kalender ähnlich eingefärbt sind.

## Tagesblatt auf dem Schreibtisch (ab 0.14.0)

Einstellungen → Ansicht → **Tagesblatt auf dem Schreibtisch**, ab Werk aus. Dann liegt
ein Blatt auf dem Schreibtisch: Datum, darunter die Termine und Aufgaben des Tages in
denselben Gruppen und derselben Reihenfolge wie die Tagesliste im Popover. Unter
**Aussehen** wählst du zwischen Papierblatt, Glas und **Punkti** (dunkles Glas wie die
Punkti-Widgets: Tagesring mit LED-Tageszahl, Monat daneben, Einträge mit LED-Uhrzeit; heute
steht oben, was gerade läuft oder ansteht, Vorbeiges ist abgedunkelt).

- **Papierblatt blättern:** Das Blatt nach oben ziehen, es klappt nach hinten weg und der
  nächste Tag liegt da. Nach unten ziehen holt das vorige zurück. Ein kurzer Schwung reicht.
  **Seitlich ziehen** reißt das Blatt an der Perforation ab: Es schwingt aus, fällt weg und
  der nächste Tag liegt da. Ein kurzes Zupfen lässt es zurückfedern. **Doppelklick auf die
  große Zahl** springt auf heute. Mit VoiceOver gibt es die Aktionen
  „Nächster Tag“, „Vorheriger Tag“ und „Blatt abreißen“.
- **Glas- und Punkti-Blatt blättern:** **‹ Heute ›** geht einen Tag zurück, zu heute oder
  einen Tag vor.
- Solange du nicht weitergeblättert hast, springt das Blatt um Mitternacht auf den neuen Tag.
  Das Blatt lädt seinen Tag selbst, der Monat im Popover bleibt, wo er ist.
- **Ausblenden:** Rechtsklick auf das Blatt → **Tagesblatt ausblenden**. Wieder einschalten
  unter Einstellungen → Ansicht → Tagesblatt.
- **Aufgaben abhaken:** Ein Klick auf den Kreis, wie im Popover.
- **Verschieben:** am Rand des Bretts bzw. an einer freien Stelle des Glas-Blatts ziehen.
  Kalli merkt sich den Platz.
- **Kleine Bildschirme:** Ist der Bildschirm niedriger als das Blatt, wird es kleiner
  gezeichnet, bis es ganz draufpasst (höchstens auf die Hälfte). Auf einem größeren
  Bildschirm hat es wieder die eingestellte Textgröße.

## Tagesblatt als Widget

Statt oder neben dem Blatt auf dem Schreibtisch gibt es das Tagesblatt als Widget, im
Glas-Look der Punkti-Widgets: Glasscheibe mit Tagesring und LED-Tageszahl, daneben bzw.
darunter die anstehenden Termine und Aufgaben von heute, in **Groß** dazu der Monat.
Hinzufügen: Rechtsklick auf den Schreibtisch → **Widgets bearbeiten** → **Kalli** →
**Tagesblatt**, Größe Klein, Mittel oder Groß.

- **Bedienen (ab 0.23):** In Groß hakst du Aufgaben mit dem Kreis ab, das „+“ öffnet ein kleines
  Fenster für eine neue Aufgabe (Tag, Uhrzeit, Dringend). Ein Klick auf einen Termin zeigt in Apple
  Kalender die Woche des Termins. Wiederkehrende Aufgaben springen beim Abhaken
  wie in Apple Erinnerungen auf den nächsten Termin. Kalli muss dafür laufen.
- Klicks wirken nur, wenn die Widgets farbig sind. Liegen Fenster davor und die Widgets sind grau,
  erst auf das Hintergrundbild klicken.
- Ein Klick auf eine freie Stelle des Widgets öffnet Apple Kalender in der Woche von heute. Beim ersten
  Klick fragt macOS, ob Kalli Kalender steuern darf. Springt Kalender nicht auf heute:
  Systemeinstellungen → **Datenschutz & Sicherheit** → **Automation** → **Kalli** →
  **Kalender** einschalten.
- Vorbei ist vorbei: Termine, die schon zu Ende sind, und erledigte Aufgaben fehlen im
  Widget. Passt nicht alles hinein, steht in der letzten Zeile „+2“ usw.
- **Groß** zeigt drei Termine (ab 0.24, vorher zwei) und darunter **Aufgaben**: die nächsten drei offenen
  Erinnerungen, egal an welchem Tag. Zuerst kommen überfällige, dann die nach Fälligkeit, zuletzt
  solche ohne Datum. Rechts steht, wann sie fällig sind: „Überfällig“, die Uhrzeit (heute),
  „Morgen“, der Wochentag oder das Datum.
- Es liest Kalender und Erinnerungen selbst, mit der Erlaubnis, die du Kalli gegeben hast.
  Fehlt sie, steht dort „Kalender-Zugriff in Kalli erlauben“.
- Es aktualisiert sich alle paar Minuten, um Mitternacht und sobald Kalli eine Änderung im
  Kalender bemerkt, beim Start von Kalli und nach dem Aufwachen.
- **Widget grau mit Platzhaltern:** Das zeichnet macOS, solange es kein fertiges Bild hat. Kalli
  lässt das Widget nach Start und Aufwachen deshalb nach 30 Sekunden noch einmal zeichnen. Bleibt
  es trotzdem grau, Kalli beenden und neu öffnen.
- **Ebene:** über den Symbolen des Schreibtischs, hinter jedem App-Fenster. Zum Ansehen den
  Schreibtisch freilegen (Klick aufs Hintergrundbild, wenn macOS das erlaubt).
- **Größe:** folgt der Textgröße unter Einstellungen → Darstellung.

Das Blatt liest dieselben Kalender und Erinnerungslisten wie das Popover; ausgeblendete
bleiben ausgeblendet. Es zeigt immer den ganzen Tag, auch vergangene Termine.

## Hell und Dunkel

Unten links neben dem Zahnrad sitzt ein runder Knopf. Jeder Klick schaltet
weiter: **System → Hell → Dunkel**. Das Symbol zeigt den aktuellen Stand
(Halbkreis, Sonne, Mond). Die Wahl gilt für ganz Kalli, also Kalender-Fenster,
Einstellungen und Vollbild-Hinweis. Dieselbe Wahl steht unter Einstellungen →
Ansicht → Darstellung.

## Aussehen (ab 0.6.0)

Kalli trägt das Design der App-Familie, das künftig auch Tippi, TippAI und Qotti
bekommen: die Farbwelt **„Schiefer“**, ein ruhiges Blaugrau, und die Schrift
**Plus Jakarta Sans**. Kallis eigener Akzent ist Schieferindigo. Auf dem Akzent
steht im Hellen weiße, im Dunklen dunkle Schrift, damit beides gut lesbar
bleibt.

Ab 0.13.0 sitzen Zurück, Heute und Weiter sowie Zahnrad und Hell/Dunkel in je
einer Glaskapsel. Ein Lichtpunkt auf dem Rand folgt dem Mauszeiger, ein weicher
Schatten gleitet von Knopf zu Knopf. Ist in den Systemeinstellungen
„Kontrast erhöhen“ an, nutzt Kalli kräftigere Farben für Akzent, Nebentexte und
Rahmen. Die Schrift ist frei lizenziert (SIL Open Font License), der Lizenztext
steht unter **Drittanbieter-Lizenzen**.

## Einstellungen

Zahnrad unten links, drei Reiter. Jeder Bereich ist eine eigene Karte mit
Symbol im Kalli-Akzent, im Stil der Systemeinstellungen:

| Reiter | Inhalt |
|---|---|
| **Kalender** | Berechtigungen · jeder Kalender und jede Erinnerungsliste einzeln ein- und ausblendbar, nach Account gruppiert · Kalendergruppen |
| **Menüleiste** | Anzeige in der Leiste (Symbol, Datum, Format) · Termin in der Leiste · Hinweis vor dem Termin (Mitteilung, Puls) · Vollbild-Hinweis · Aufgaben des Tages |
| **Ansicht** | Darstellung (Hell/Dunkel, Schriftgröße, Kalenderwochen) · Wochentage hervorheben · Tagesliste · Laufend und kommend · System (Start bei der Anmeldung) |

### Kalendergruppen

Für den schnellen Wechsel zwischen „Arbeit“ und „Privat“, ohne jedes Mal Häkchen zu setzen.

1. Unter Einstellungen → Kalender die Häkchen so setzen, wie die Gruppe aussehen soll.
2. „Aktuelle Auswahl als neue Gruppe sichern“. Die Gruppe ist sofort aktiv, der Name lässt sich direkt ändern.
3. Für die nächste Gruppe die Häkchen umsetzen und wieder sichern.

Umschalten: unten im Popover über den Knopf mit dem Gruppennamen, oder bei offenem Popover mit command 1 bis 9
(command 1 ist die erste Gruppe). Raster, Tagesliste, Leiste und Hinweise zeigen danach nur noch die Kalender
der Gruppe.

- Häkchen, die du bei aktiver Gruppe änderst, gelten für diese Gruppe mit.
- „Keine Gruppe“ im Umschalter lässt die Auswahl stehen, ändert aber keine Gruppe mehr mit.
- Löschen (Papierkorb) entfernt nur die Gruppe, nicht die Kalender.
- Ein neuer Kalender erscheint in allen Gruppen, bis du ihn dort abwählst.
- Höchstens neun Gruppen, eine je Taste.

### datewlr (ab 0.26)

datewlr ist die große Kalender-App der Familie (Fenster, Tag/Woche/Monat, Termine bearbeiten). Ist sie
installiert, arbeitet Kalli mit ihr zusammen:

- Klicks aufs Tagesblatt-Widget öffnen datewlr statt Apple Kalender: eine freie Stelle zeigt heute, ein Termin
  öffnet genau diesen Termin mit Details.
- Im Popover: Klick auf einen Termin öffnet ihn in datewlr (ab 0.26.1). Rechtsklick auf einen Termin oder einen Tag im
  Raster → **In datewlr öffnen**.
- Abschalten unter Einstellungen → **datewlr** → „Termine in datewlr öffnen“. Dann gilt wieder Apple Kalender.
  Ohne datewlr gibt es den Abschnitt nicht, und alles bleibt wie bisher.

## Start bei der Anmeldung

Der Schalter liegt unter **Ansicht**. Kalli fragt dabei nicht sich selbst,
sondern macOS — zeigt der Schalter „an", ist der Eintrag wirklich registriert.

Erscheint ein oranger Hinweis „macOS wartet auf deine Freigabe", musst du den
Eintrag einmal in den Systemeinstellungen bestätigen; der Knopf führt direkt
dorthin.

Klappt das Einschalten nicht, zeigt Kalli die Fehlermeldung von macOS unter dem
Schalter. Am zuverlässigsten funktioniert der Autostart, wenn Kalli in
`/Applications` liegt. (Bis 0.8.0 war der Schalter dort fälschlich ausgegraut.)

## Updates

Kalli kann sich selbst aktualisieren. **Ab Werk fragt es nicht von allein** —
beim ersten Mal fragt es dich, ob es selbständig nachsehen darf.

- **Von Hand:** der Knopf **„Updates“** unten im Popover. Kalli sagt auch, wenn
  es **kein** Update gibt — ein Knopf, der nichts sichtbar tut, sieht wie ein
  kaputter Knopf aus.
- **Automatisch:** nur wenn du es erlaubt hast. Die Entscheidung lässt sich
  jederzeit ändern.
- **Was ist neu:** Das Update-Fenster zeigt ab 0.13.0, was in der neuen Version
  steckt.

Sagst du nein, gibt es **keinen** Netzwerkzugriff, außer du drückst den Knopf.

**Was dabei übertragen wird:** Kalli ruft eine kleine Textdatei bei GitHub ab.
GitHub sieht dabei — wie bei jedem Aufruf einer Webadresse — deine IP-Adresse
und die installierte Version. Nichts darüber hinaus, keine Kalenderdaten.
Vollständig in **Rechtliches**.

**Warum ein Update sicher ist:** Jedes trägt zwei Signaturen, die Kalli prüft,
**bevor** es etwas ersetzt: die Signatur des Archivs und Apples
Developer-ID-Signatur. Die Archiv-Signatur ist in den Versionen nach 0.4.9
Pflicht — ohne sie wird ein Update nicht einmal entpackt. Die App-Signatur muss
unversehrt sein, darf aber bei einem Zertifikatswechsel neu sein. Bis 0.4.9
genügte eine der beiden; genauer in **Rechtliches**.

**Wenn die automatische Suche etwas findet,** öffnet Kalli **kein** Fenster —
macOS würde es hinter deine anderen Apps legen, wo man es nicht sieht. Stattdessen
kommt eine Mitteilung **„Kalli … ist da“**, und der Knopf unten heißt **„Update …“**.
Ein Klick auf eins von beiden öffnet das Update-Fenster, und zwar vorn.

Eine Mitteilung über ein Update kann ausbleiben, wenn der Mac aus ist oder
schläft. Der Knopf funktioniert immer.

**Mit Gnotchi (ab Gnotchi 0.4.0):** Läuft Gnotchi, die Notch-App der Familie, steht ein
gefundenes Update auch in der Notch, bis es installiert ist. Ein Klick darauf öffnet Kalli
mit dem Update-Fenster. Kalli meldet Gnotchi dafür nur seinen Namen und die Versionsnummer.
In Gnotchi lässt sich das unter Einstellungen → Live-Aktivitäten → „Updates der App-Familie“
abschalten, dann meldet Kalli nichts.

**Nächster Termin in der Notch (ab 0.12.0, mit Gnotchi ab 0.5.0):** Der Termin, den Kallis
Menüleiste als nächsten zeigt, erscheint 15 Minuten vor Beginn in der Notch, mit Uhrzeit und
Restzeit. Ganztägige Termine und Erinnerungen nicht. Kalli schickt nur Titel, Beginn und
Kalenderfarbe, über eine lokale Verbindung, bei der beide Apps vorher die Signatur der anderen
prüfen; andere Programme bekommen nichts. Abschalten in Gnotchi: Einstellungen → „Termine aus
Kalli anzeigen“.

**Nächster Termin fürs Schreibtischgerät (ab 0.17.0):** Einstellungen → Menüleiste →
„Schreibtischgerät“. Ein Gerät auf dem Schreibtisch, das den Mac selbst nicht erreicht, kann den
nächsten Termin aus einem Briefkasten abholen, den du selbst betreibst. Trag dort dessen Adresse
(beginnt mit https://) und den Schreibschlüssel ein und tippe auf „Speichern“. Kalli sendet nur
Titel (höchstens 40 Zeichen) und Beginn des nächsten Termins, bei jeder Änderung und alle
5 Minuten. Unter dem Schalter steht, ob das letzte Senden geklappt hat. Ab Werk aus.

**Schnelleingabe aus Gnotchi (ab Kalli 0.16.0, mit Gnotchi ab 0.40.0):** In Gnotchi lässt sich eine Eingabezeile in der
Notch einschalten (Einstellungen → Aktivitäten → „Schnelleingabe“, Kürzel ab Werk control + option + N).
Dort tippst du zum Beispiel „Zahnarzt morgen 15 Uhr“. Gespeichert wird über Kalli, deshalb muss
Kalli laufen. Termine landen in deinem Standardkalender für neue Termine, Erinnerungen in der
Standardliste wie bei „Neue Erinnerung“. Kalli prüft jeden Eintrag, bevor es ihn speichert, und
liest ihn danach noch einmal nach. ⌘Z direkt nach dem Speichern nimmt ihn zurück. Kalli löscht
dabei nur, was gerade eben über die Schnelleingabe entstanden ist, nie etwas anderes.

## Berechtigungen

Beim ersten Öffnen fragt macOS nach Zugriff auf **Kalender** und
**Erinnerungen**.

Kalender werden **gelesen**. Einen neuen Termin legt Kalli nur an, wenn du ihn in
Gnotchis Schnelleingabe eingibst. Bei Erinnerungen schreibt Kalli zwei Dinge: das
**Erledigt-Kennzeichen**, wenn du ein Häkchen setzt, und eine **neue Erinnerung**,
wenn du sie über das „+“ oder die Schnelleingabe anlegst. Bestehendes wird nie
umbenannt oder gelöscht. Gelöscht wird nur ein Eintrag, den du gerade über die
Schnelleingabe angelegt hast und mit ⌘Z sofort zurücknimmst.

Wurde der Zugriff abgelehnt, bleibt die Liste leer und Kalli zeigt einen
Hinweis mit Direktlink in die Systemeinstellungen. Erteilst du ihn dort später,
lädt Kalli beim nächsten Öffnen des Popovers — ohne Neustart.

**Stand prüfen und neu anstoßen:** Einstellungen → **Kalender**, ganz oben.
Dort steht für Kalender und Erinnerungen getrennt, ob die Berechtigung erteilt,
noch nicht gefragt, abgelehnt oder durch eine Geräteverwaltung gesperrt ist —
bei jedem Öffnen frisch von macOS gelesen, nicht gespiegelt.

- **„noch nicht gefragt"** → Knopf *Fehlende Berechtigung anfragen*
- **„abgelehnt"** → Knopf *Systemeinstellungen*. macOS zeigt den Dialog nur
  einmal; danach hilft ausschließlich dieser Weg.

Fehlt eine der beiden, erscheint außerdem oben im Popover eine orange Zeile
„Eine Berechtigung fehlt — hier prüfen", die direkt dorthin führt. Bis 0.4.2
war dieser Teilfall unsichtbar: Kalender erteilt, Erinnerungen nicht — die
Ansicht funktionierte, und nichts sagte, dass die Hälfte fehlt.

**Mitteilungen** sind eine dritte, davon unabhängige Berechtigung. Sie wird
ausschließlich dann erfragt, wenn du „Systemmitteilung vor dem Termin"
einschaltest — nie beim Start.

**Der Netzzugriff für Updates** ist keine macOS-Berechtigung, sondern Kallis
eigene Frage beim ersten Mal — siehe **Updates** oben. Bis dahin und bei einem
Nein findet kein Netzzugriff statt.

## Was Kalli nicht kann — und nicht können soll

Termine anlegen oder ändern · Aufgaben umbenennen, verschieben oder löschen ·
freie Eingabe in natürlicher Sprache (nur Tag und Uhrzeit beim Anlegen einer
Aufgabe, siehe oben) · Weltzeituhren ·
Zeitzonen-Umrechnung · Erkennung einzelner Videokonferenz-Dienste (Kalli
nimmt nur den ersten Web-Link, siehe Vollbild-Hinweis) · Datumsrechner.

Das ist kein Rückstand, sondern der Zweck. Wer diese Dinge braucht, ist mit
[Calendr](https://github.com/pakerwreah/Calendr) (kostenlos, MIT) oder
[Dato](https://sindresorhus.com/dato) (einmalig ca. 15 €) besser bedient —
beide sind ausgereifter und werden gepflegt.

## Wenn etwas nicht stimmt

- **Kalli ist nicht in der Leiste** → Menüleiste voll? Symbol in den
  Einstellungen einschalten.
- **Liste bleibt leer** → Berechtigung prüfen, oder alle Kalender sind unter
  „Kalender" abgewählt.
- **Termin fehlt** → Gehört er zu einem abgewählten Kalender?
- **Ein Termin sieht falsch aus** → Kalli ändert bestehende Termine nicht; die Quelle ist
  die Kalender-App. Dort korrigieren, Kalli zieht automatisch nach.
- **Ein Häkchen kommt nicht an** → Kalli meldet den Fehler unter der Liste.
  Bleibt er bestehen, fehlt vermutlich die Schreibberechtigung für Erinnerungen
  (Systemeinstellungen → Datenschutz & Sicherheit → Erinnerungen).

## Widgets „Uhr“, „Wetter“ und „Systemwerte“ (ab 0.24)

Rechtsklick auf den Schreibtisch → **Widgets bearbeiten** → **Kalli** → **Uhr**, **Wetter** oder **Systemwerte**.

- **Uhr** (Klein, Mittel, Groß): Stunde und Minute in LED-Ziffern, die Sekunde wandert außen im Punktering.
  Mittel zeigt daneben Wochentag, Tag, Monat und Kalenderwoche. Wie oft
  das Widget neu gezeichnet wird, entscheidet macOS; die Sekunde springt deshalb meist in Schritten von etwa zwei
  Sekunden.
- **Wetter** (Klein, Mittel): Temperatur, Ort, Wetterlage, Höchst- und Tiefstwert. Der Ring zeigt die Stunden des
  Tages, Stunden mit Regen leuchten stärker. Mittel zeigt dazu die nächsten fünf Tage.
  - **Ort ändern:** Rechtsklick aufs Widget → **„Wetter“ bearbeiten** → Ort eintippen (Vorgabe München).
  - Die Daten kommen von **Open-Meteo**, etwa einmal pro Stunde. Open-Meteo bekommt dabei den Ortsnamen, die
    Koordinaten der Ortsmitte und deine IP-Adresse. Kalli fragt nicht nach deinem Standort. Ohne Netz zeigt das
    Widget den letzten Stand (höchstens sechs Stunden alt) oder „Kein Wetter“.
- **Systemwerte** (Klein, Mittel): Prozessorlast, belegter Arbeitsspeicher (wie „Benutzter Speicher“ in der
  Aktivitätsanzeige), freier Speicherplatz auf dem Startvolume (wie im Finder, mit löschbaren Daten) und
  Netzwerk-Durchsatz, jede Minute neu. Wird es eng (Prozessor oder Arbeitsspeicher über 85 %, weniger als 10 %
  Speicherplatz frei), leuchtet der Pegel bernsteinfarben. Temperatur und Lüfter gibt macOS einem Widget nicht.

## Widget „Zeiterfassung“ (ab 0.23)

Rechtsklick auf den Schreibtisch → **Widgets bearbeiten** → **Kalli** → **Zeiterfassung**, Größe Klein oder Mittel.

- Zeigt das laufende Projekt, die Zeit läuft im Widget mit. **Pause** hält sie an, **Play** setzt fort,
  **Stopp** bucht den Eintrag, wie im Reiter „Zeit“.
- **Mittel** zeigt die drei zuletzt genutzten Projekte. Ein Klick startet das Projekt; läuft schon ein
  anderes, wird es vorher gebucht. Rechts unten steht, was heute zusammengekommen ist.
- Projekte legst du im Popover im Reiter „Zeit“ an. Kommentare ebenfalls dort.
- Kalli muss laufen; das Widget selbst schreibt nichts in deine Zeiten.

