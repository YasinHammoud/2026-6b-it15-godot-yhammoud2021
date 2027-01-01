# Clockwork Bullet Hell – Game Design Document

**Autor:** Yasin Hammoud, 6B · **Fach:** IT-15 · **Engine:** Godot 4.7

## 1. Titel & Pitch

**Clockwork Bullet Hell**

> Kämpfe dich durch einen Turm voller verrückt gewordener Maschinen – deine Armbanduhr ist gleichzeitig dein Leben und deine stärkste Waffe.

**Die Wendung:** Statt eines Lebensbalkens trägt man eine Uhr mit 12 Strichen. Jeder Strich ist ein Lebenspunkt. Dieselbe Uhr hat eine Spezialfähigkeit. Wer Schaden macht, zieht ihre Feder auf, und mit voller Feder ist die Fähigkeit gratis. Wer sie früher braucht, überdreht die Uhr und zahlt mit eigenen Lebenspunkten.

**Geschichte:** Ein Erfinder ist in seinem Uhrenturm verschwunden. Seitdem laufen seine Maschinen von allein und greifen jeden an. Man spielt seinen Lehrling und steigt hinauf, um den Turm anzuhalten.

## 2. Genre, Plattform, Zielgruppe

- **Genre:** 2D-Top-Down-Shooter, genauer ein Bullet-Hell-Roguelite: viele Kugeln zum Ausweichen, und jeder Durchlauf ist anders aufgebaut.
- **Plattform:** PC (Windows), mit Tastatur und Maus oder Controller.
- **Zielgruppe:** Spieler ab etwa 12 Jahren, die schnelle und fordernde Spiele wie *Enter the Gungeon* mögen.
- **Einstieg:** Ein Tutorial erklärt die Steuerung und die Uhr, bevor es losgeht.
- **Sprachen:** Deutsch und Englisch.

## 3. Spielidee & Core Loop

Man geht von Raum zu Raum. Beim Betreten eines Kampfraums schließen sich die Türen, und sie öffnen sich erst wieder, wenn alle Gegner besiegt sind. Dafür gibt es Zahnräder (die Währung), etwas Leben und manchmal ein Item. Am Ende jedes Stockwerks wartet ein Boss.

```mermaid
flowchart LR
    A[Raum betreten] --> B[Ausweichen und schießen]
    B --> C[Schaden zieht die Uhr auf]
    C --> D[Uhr-Fähigkeit einsetzen]
    D --> B
    B --> E[Raum geschafft:<br/>Zahnräder, Leben, Items]
    E --> F[Ausrüstung verbessern]
    F --> A
    E --> G[Boss besiegen]
    G --> H[Nächstes, schwereres Stockwerk]
    H --> A
    B -- Uhr abgelaufen --> I[Werkstatt:<br/>neue Uhren bauen]
    I --> A
```

Es gibt also zwei Schleifen: Die kleine (Kampf und Uhr) dauert Sekunden, die große (Turm, Tod, Werkstatt) einen ganzen Durchlauf. Weil man in der Werkstatt dauerhaft neue Uhren freischaltet, bringt auch ein verlorener Durchlauf etwas.

## 4. Steuerung

| Aktion | Tastatur & Maus | Controller (Xbox-Namen) |
|---|---|---|
| Bewegen | WASD oder Pfeiltasten | Linker Stick |
| Zielen | Maus | Rechter Stick |
| Schießen | Linke Maustaste | RT |
| Ausweichen | Leertaste oder rechte Maustaste | LB |
| Uhr-Fähigkeit | Q | LT |
| Nachladen | R | X |
| Benutzen, aufheben | E | A |
| Karte zeigen | Tab (halten) | Y |
| Pause | Esc oder P | Menü-Taste |

Beim Ausweichen ist man kurz unverwundbar und kann durch Kugeln hindurch. Die Tasten lassen sich in den Einstellungen ändern.

## 5. Regeln, Sieg und Niederlage

- **Leben:** 12 Striche auf der Uhr. Ein normaler Treffer kostet einen Strich, starke Angriffe kosten mehr. Danach ist man 0,9 Sekunden geschützt.
- **Heilung:** Leben lädt sich nicht von selbst auf. Ein geschaffter Raum gibt einen Strich zurück, ein neues Stockwerk vier. Dazu kommen Items und der Laden.
- **Uhr-Fähigkeit:** Mit voller Feder ist sie gratis, sonst kostet sie Striche. Den letzten Strich nimmt sie nie, man kann sich damit also nicht selbst besiegen.
- **Pro Durchlauf nur eine Uhr.** Man wählt sie vorher in der Werkstatt, zum Beispiel:
  - *Taschenblasebalg:* bläst Kugeln in der Nähe weg.
  - *Taktregler:* verlangsamt Gegner und ihre Kugeln für 4 Sekunden.
  - *Zahnradherz:* Das nächste Magazin durchschlägt Gegner und macht doppelten Schaden.
- **Sieg:** Man schafft drei Stockwerke und besiegt an der Turmspitze den Endboss.
- **Niederlage:** Bei 0 Strichen bleibt die Uhr stehen, und man beginnt wieder unten. Die Hälfte der Zahnräder und alle freigeschalteten Uhren bleiben erhalten.

## 6. Gegner und Herausforderungen

Jeder Gegner hat ein eigenes Angriffsmuster und kündigt gefährliche Angriffe an, damit man fair reagieren kann. Jedes Stockwerk hat seine eigenen Gegner. Eine Auswahl:

| Gegner | Stockwerk | Verhalten | Was hilft |
|---|---|---|---|
| Zahnradschleuder | 1 | schießt Ringe, Spiralen und Fächer | Lücken im Muster suchen |
| Aufziehsoldat | 1 | hält Abstand, feuert 4 Schüsse dorthin, wo man hinläuft | Richtung wechseln |
| Federmine | 1 | liegt still und explodiert, wenn man zu nahe kommt | aus der Ferne abschießen |
| Pavesenträger | 2 | blockt mit dem Schild alle Schüsse von vorne | um ihn herumlaufen |
| Spiegelwache | 2 | zielt kurz und schwenkt dann einen Lichtstrahl, der 3 Striche kostet | Deckung nutzen |
| Wasserträger | 3 | schüttet viele Tropfen in schneller Folge aus | seitlich ausweichen |

**Bosse:** Pro Stockwerk wird einer zufällig ausgewählt, etwa *Die Zugfeder*, *Der Ornithopter* oder *Die Elefantenuhr*. Sie haben mehrere Phasen und werden im Kampf nie schwächer, nur schwieriger.

**Fallen:** Pendel und Dampfdüsen arbeiten in einem festen Takt. Sie verletzen auch Gegner, man kann sie also für sich nutzen.

## 7. Fortschritt & Schwierigkeit

**Das Spiel wird schwerer durch:**

- drei Stockwerke mit neuen, stärkeren Gegnern (*Die Werkstatt des Meisters*, *Das Zeughaus*, *Die Palastuhr*) und die Turmspitze
- Gegnerwellen innerhalb eines Raums
- Bosse mit mehr Leben: Die Zugfeder hat 180, Die Elefantenuhr 450 und der Endboss 600 Lebenspunkte
- Überraschungen wie Minibosse und seltene „überdrehte“ Gegner mit einer veränderten Regel

**Der Spieler wird stärker durch:**

- **Bauteile**, die die Uhr oder die Schüsse für einen Durchlauf verändern, zum Beispiel Kugeln, die von Wänden abprallen
- **neue Uhren**, die man in der Werkstatt dauerhaft freischaltet
- **eigenes Können**, weil man die Muster mit der Zeit lernt

Die Räume werden jedes Mal neu zusammengestellt. Auswendig lernen reicht deshalb nicht.

## 8. Benutzeroberfläche

Im Kampf zeigt das HUD möglichst keine Wörter, sondern nur Symbole und Zahlen. So bleibt der Blick auf den Kugeln.

### Hauptmenü
Spielen, Tutorial, Einstellungen, Sammlung, Beenden. Im Hintergrund steht der Turm.

<!-- TODO: Handskizze als bilder/skizze_hauptmenue.jpg einfügen -->
![Hauptmenü](bilder/hauptmenue.png)

### HUD
Links oben die Uhr (Leben), daneben die Feder und die Kosten der Fähigkeit, darunter Bauteile und Munition. Rechts oben Zahnräder und Minikarte. Bei Bossen kommt oben in der Mitte ein Lebensbalken dazu.

<!-- TODO: Handskizze als bilder/skizze_hud.jpg einfügen -->
![HUD](bilder/hud_stock1.png)

### Pausemenü
Links die Knöpfe (Weiter, Neu starten, Sammlung, Einstellungen, Hauptmenü), in der Mitte Uhr und Bauteile, rechts die Steuerung.

<!-- TODO: Handskizze als bilder/skizze_pause.jpg einfügen -->
![Pausemenü](bilder/pause.png)

### Game Over
Die stehen gebliebene Uhr, was einen besiegt hat, Zeit, Räume, Punkte und das erreichte Stockwerk. Von hier geht es zu „Nochmal“ oder in die Werkstatt.

<!-- TODO: Handskizze als bilder/skizze_game_over.jpg einfügen -->
![Game Over](bilder/game_over.png)

### Einstellungen
Fünf Reiter: Ton, Bild, Barrierefreiheit (zum Beispiel weniger Blitze und Bildschirmwackeln), Steuerung und Sprache.

<!-- TODO: Handskizze als bilder/skizze_einstellungen.jpg einfügen -->
![Einstellungen](bilder/einstellungen.png)

### Werkstatt
Kein Menü, sondern ein Raum, in dem man herumgeht: Uhr und Waffe wählen, an der Werkbank Uhren bauen, in der Sammlung lesen und durch die Tür in den Turm gehen.

<!-- TODO: Handskizze als bilder/skizze_werkstatt.jpg einfügen -->
![Werkstatt](bilder/werkstatt.png)

## 9. Visueller Stil & Audio

**Stil:** Pixel-Art in 640 × 360 Pixeln. Die Welt ist „Clockpunk“: Messing, Holz und Zahnräder, aber kein Strom und keine modernen Roboter. Viele Maschinen haben echte Vorbilder von Leonardo da Vinci und dem Erfinder al-Dschazarī (um 1200).

**Stimmung:** dunkel und geheimnisvoll, aber durch Lampenlicht und Messing auch warm. Jedes Stockwerk hat eine eigene Farbe: Holzbraun, Ziegelrot und Türkis.

### Moodboard

| | |
|---|---|
| ![Riesenarmbrust](https://commons.wikimedia.org/wiki/Special:FilePath/Leonardo_da_vinci,_Giant_Crossbow.jpg?width=500) | ![Elefantenuhr](https://commons.wikimedia.org/wiki/Special:FilePath/Al-Jazari_Automata_Elephant-Clock_1315.jpg?width=500) |
| Leonardo da Vinci: Riesenarmbrust, um 1480. Vorbild für einen Boss in Stockwerk 2. ([Quelle](https://commons.wikimedia.org/wiki/File:Leonardo_da_vinci,_Giant_Crossbow.jpg), gemeinfrei) | Elefantenuhr nach al-Dschazarī, Handschrift von 1315. Vorbild für einen Boss in Stockwerk 3. ([Quelle](https://commons.wikimedia.org/wiki/File:Al-Jazari_Automata_Elephant-Clock_1315.jpg), CC0) |
| ![Zeughaus](bilder/stock2.png) | ![Palastuhr](bilder/stock3.png) |
| Eigenes Spiel: Das Zeughaus, Ziegelrot und Holz. | Eigenes Spiel: Die Palastuhr, Türkis und Wasser. |

### Farbpalette

| Farbe | Hex | Verwendung |
|---|---|---|
| Messing | `#D69A51` | Uhren, Zahnräder, Menürahmen |
| Dunkles Holz | `#4B2B18` | Möbel und Wände |
| Elfenbein | `#EFE3C4` | Zifferblatt, Schrift |
| Nachtviolett | `#3D2150` | Turm und Himmel im Menü |
| Türkis | `#2F716B` | Wasser im dritten Stockwerk |
| Signalrot | `#FF0000` | gegnerische Kugeln und Warnungen |

Die leuchtenden Rottöne sind vor allem für Gefahr reserviert. So erkennt man Kugeln auf jedem Boden sofort.

### Musik und Sound

- **Musik:** historische Instrumente passend zum Stockwerk: Laute und Cembalo unten, Horn und Feldtrommel in der Mitte, Oud und Flöte oben. Beginnt ein Kampf, setzt eine zweite Tonspur ein.
- **Bosse:** Jeder hat ein eigenes Stück, das in der letzten Phase dichter wird.
- **Effekte:** Ticken, Metall, Federn und Glocken, dazu kurze Retro-Töne beim Schießen.
- **Warnungen:** Viele gefährliche Angriffe hört man, bevor sie treffen.

## 10. Umfang & Zeitplan

Ein spielbarer Prototyp existiert schon, und viele Teile sind bereits eingebaut. ✅ heißt: im Spiel vorhanden. 🔧 heißt: noch in Arbeit.

**Must – ohne geht es nicht**
- ✅ Bewegen, Zielen, Schießen, Ausweichen
- ✅ Uhr als Lebensanzeige mit Fähigkeit zum Aufziehen
- ✅ Räume mit Türen, mindestens 2 Gegnertypen, ein Boss
- ✅ Sieg, Niederlage und Neustart
- ✅ HUD, Hauptmenü, Pause, Game Over, Einstellungen
- 🔧 fertiger Windows-Export ohne schwere Fehler

**Should – wichtig**
- ✅ mehrere Uhren und die Werkstatt
- ✅ drei Stockwerke mit eigenen Gegnern und Bossen, Endboss
- ✅ Musik, Soundeffekte und Tutorial
- 🔧 fertige Grafik statt Platzhaltern
- 🔧 ausgewogene Schwierigkeit

**Could – wenn Zeit bleibt**
- ✅ Controller, deutsche Übersetzung, Minibosse
- 🔧 eigene Sounds für die neuesten Gegner
- 🔧 Zusatzmodus, in dem sich der Turm merkt, wie man spielt

**Won't – bewusst weggelassen**
- Mehrspieler- oder Online-Modus
- 3D-Grafik
- Sprachausgabe
- weitere Stockwerke vor der Abgabe

### Zeitplan

<!-- TODO: Themen mit den echten Aufgabentiteln vergleichen, sobald alle bekannt sind -->

| Aufgabe | Schwerpunkt | Was ich mache | Zeit |
|---|---|---|---|
| 15.11 | Spiellogik | Kernablauf prüfen, Fehler beheben | 2 UE |
| 15.12 | Gegner | Gegner und Bosse testen, Werte anpassen | 3 UE |
| 15.13 | HUD | Lesbarkeit prüfen, letzte Symbole ersetzen | 2 UE |
| 15.14 | Menüs | alle Menüs in beiden Sprachen testen | 2 UE |
| 15.15 | Sound | fehlende Sounds auswählen, Lautstärken abstimmen | 2 UE |
| 15.16 | Optik | Platzhalter durch fertige Pixel-Art ersetzen | 4 UE |
| 15.17 | Polish & Release | Testspiele, letzte Fehler, Windows-Export | 3 UE |

Mit den 2 Einheiten für dieses GDD sind das 20 Unterrichtseinheiten.

## Risiken

| Risiko | Plan B |
|---|---|
| Das Spiel ist schon groß, und jede neue Idee kostet Zeit zum Testen. | Keine neuen Stockwerke oder Gegner mehr. Was nicht gut funktioniert, wird abgeschaltet. |
| Die Pixel-Art wird nicht fertig. | Zuerst Spieler, häufige Gegner und Böden, der Rest behält die Platzhalter. |
| Das Spiel ist für andere zu schwer, weil ich es selbst zu gut kenne. | Mitschüler testen lassen und Werte ändern. Alle Zahlen liegen in eigenen Dateien. |
| Zu viele Kugeln machen schwache PCs langsam. | Auf einem Schul-Laptop testen und notfalls die Kugelanzahl senken. |
| Der Export läuft auf anderen PCs nicht. | Früh exportieren und testen, nicht erst am letzten Tag. |

## Technik

- **Godot-Version:** 4.7 (GDScript, Renderer „Compatibility“)
- **Versionsverwaltung:** Git mit GitHub Desktop
- **Projektordner:** [`clockwork-bullet-hell/`](../../) mit den Ordnern `scenes/`, `scripts/`, `assets/` und `docs/`.
- **Hilfsmittel:** Bei Code, Musik, einem Teil der Grafik und diesem Dokument habe ich die KI Claude verwendet.
