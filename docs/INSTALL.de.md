# Zeilenkompass for macOS

[English](../README.md#english) · [Türkçe](../README.md#türkçe)

## Deutsch

Ateş Kayra Bolat entwickelt Zeilenkompass als nichtkommerzielles Projekt. Die native SwiftUI-App ordnet deutsche Schlagzeilen einzeln oder als Liste auf deinem Mac ein.

**Mein Entwicklungsgerät** · Apple M5 Pro · 48 GB RAM

> **Dieses Projekt verfolgt keinerlei kommerzielle Ziele.** Ich habe Zeilenkompass entwickelt, um maschinelles Lernen praktisch zu erproben und meine Arbeit mit anderen zu teilen. Ich beabsichtige damit keine Einnahmen. Die Anwendung enthält weder Werbung noch Abonnements oder kostenpflichtige Funktionen. Für die einzelnen Bestandteile gelten die unten genannten Lizenzen.

![Zeilenkompass für macOS mit deutscher Oberfläche und neun Themenwerten zu einer politischen Schlagzeile](preview-de.png)

### Was verrät eine Schlagzeile?

Wenn ein Softwareunternehmen einen Rekordgewinn meldet, passt die Nachricht sowohl ins Wirtschaftsressort als auch zur Technik. Zeilenkompass zeigt die Werte aller Ressorts. So lässt sich erkennen, welche Alternative knapp hinter dem ersten Vorschlag liegt. Mich interessiert, was ein Modell aus redaktionellen Entscheidungen lernen kann und wann eine Person die Zuordnung prüfen sollte.

### Die Mac-App starten

Öffne die lokal erstellte **Zeilenkompass.app**. Für einen eigenen Build brauchst du macOS 14 oder neuer und aktuelle Xcode Command Line Tools. Öffne das Terminal im entpackten Projektordner.

~~~bash
bash build.sh
open Zeilenkompass.app
~~~

Die App wird lokal signiert und ist nicht von Apple notarisiert. Wenn macOS einen heruntergeladenen Build blockiert, erstelle ihn aus dem geprüften Quellcode auf deinem Mac.

Wähle ein Beispiel in der Seitenleiste. **⌘O** liest die erste nicht leere Zeile einer UTF-8-Textdatei. **⌘Return** startet die Zuordnung und **⌘N** leert den Editor. Bis zu zwölf Überschriften bleiben im Arbeitsspeicher. Mit dem Papierkorb löschst du den Verlauf. Sprache und Erscheinungsbild werden gespeichert. [Helle Ansicht](../docs/light.png)

### Das passende Modell auswählen

- **Neun Themen** stehen für Sport, Wirtschaft, Technik, Politik, Welt, Wissenschaft, Kultur, Gesellschaft und Natur. Dieses Modell eignet sich für gemischte deutschsprachige Nachrichten. Politik umfasst vor allem österreichische Innenpolitik. Internationale Politik fällt häufig unter Welt.
- **Drei Themen** beschränken die Auswahl auf Sport, Wirtschaft und Technik. Diese Variante eignet sich für entsprechend vorsortierte Meldungen. Bei fachfremden Überschriften kann sie einer unpassenden Kategorie einen hohen Wert geben.

**Sprache der Oberfläche.** Du kannst offline zwischen 249 Sprachen wählen. Schaltflächen und Menüs folgen der Auswahl. Automatische Übersetzungen können Fehler enthalten. Beide Modelle analysieren nur deutsche Schlagzeilen. Die eingegebenen Titel werden nicht übersetzt.

### Zwei Beispiele zum Ausprobieren

1. Gib *Bayern München gewinnt das Finale der Champions League* ein. Beide deutschen Modelle wählen Sport.
2. Probiere *Berlin heute*. Bei aktiviertem Konfidenzfilter fordert die App eine Prüfung an. Für eine sichere Zuordnung fehlen Hinweise zum Thema.

### Mehrere Überschriften bearbeiten

Mit **⇧⌘B** öffnest du die [Stapelverarbeitung](../docs/batch.png). Füge pro Zeile einen deutschen Titel ein oder öffne eine UTF-8-Datei im TXT- oder CSV-Format. Die CSV muss durch Kommas getrennt sein und genau eine Spalte namens `title` enthalten. Die Grenzen liegen bei 8 MiB und 10.000 nicht leeren Titeln. Wähle vor dem Import ein Modell. Du kannst einen Lauf abbrechen, unsichere Kategorien ausblenden, prüfbedürftige Zeilen filtern und einzelne Titel im Editor öffnen. Die exportierte CSV enthält die gefilterten Zeilen mit Titel, Kategorie, Status und Wert.

### Die Ergebnisse verstehen

Der längste Balken zeigt den höchsten Wert. Eine Kategorie „Sonstiges“ gibt es nicht. Hervorgehobene Wörter zeigen mögliche Anhaltspunkte. Liegen die beiden höchsten Werte weniger als 10 Prozentpunkte auseinander, fordert die App auch bei ausgeschaltetem Filter eine Prüfung an. Die Kategorie bleibt leer, die Werte bleiben sichtbar. Der Konfidenzfilter markiert zusätzlich Vorhersagen unter der Schwelle.

| Deutsches Modell | Richtig im gesamten Test | Schwelle | Richtig unter den angenommenen Titeln | Abdeckung | Zu prüfen |
|---|---:|---:|---:|---:|---:|
| Neun Themen | 1.439 / 1.921 (74,91 %) | 90 % | 511 / 527 (96,96 %) | 27,43 % | 1.394 |
| Drei Themen | 762 / 858 (88,81 %) | 77,7 % | 536 / 550 (97,45 %) | 64,10 % | 308 |

Die Abdeckung gibt an, welcher Anteil aller Überschriften die Schwelle erreicht. Von 527 angenommenen Vorhersagen im Neun-Themen-Test waren 16 falsch. Die Modelle verwenden unterschiedliche Testmengen. Bei Natur erkannte das Modell nur 15 von 44 Überschriften. Die Anwendung prüft keine Tatsachenbehauptungen.

**Externe Kontrolle.** Das Modell für neun Themen ordnete 53 von 90 Schlagzeilen des [Deutschlandfunk](https://www.deutschlandfunk.de/rss-angebot-102.html) aus dem Jahr 2026 richtig zu. Auf Sport entfielen 27/30 Treffer, auf Kultur 15/30 und auf Wirtschaft 11/30. Von 17 Vorhersagen mit hoher Konfidenz waren 16 richtig. Die Stichprobe umfasst nur diese drei Ressorts.

### Technischer Hintergrund

Beide Modelle verwenden überlappende Folgen von drei bis fünf Zeichen, TF-IDF und logistische Regression. Das Modell für neun Themen berücksichtigt zusätzlich ganze Wörter. Sein Training umfasste 7.759 Titel, darunter 79 aus `supplement.csv`, sowie 75.389 Textausschnitte aus Trainingsartikeln. Das Modell für drei Themen nutzt weiterhin nur Zeichenfolgen. Für die Vorhersage genügt die Überschrift.

### Aufbau der Anwendung

[Workspace.swift](../mac/Workspace.swift) stellt den SwiftUI-Editor in einem AppKit-Fenster dar. [Engine.swift](../mac/Engine.swift) führt die lokalen Modelle mit JavaScriptCore aus. Ein Browser ist nicht erforderlich.

Mit `bash Tests/run.sh` testest du den Dateiimport. Nach dem Build prüft `bash verify.sh` die Signatur, die Ressourcen und die Modellbeispiele. Dafür benötigst du Node.js 22. [Technische Hinweise](../docs/DEVELOPMENT.md)

### Quellen, Datenschutz und Lizenzen

Die deutschsprachigen Artikel von derStandard.at stammen aus dem [One Million Posts-Korpus](https://ofai.github.io/million-post-corpus/) von Dietmar Schabus, Marcin Skowron und Martin Trapp. Da das Material aus einer einzigen Redaktion stammt, können die Ergebnisse bei anderen Medien, Zeiträumen oder Formulierungen abweichen. Die [Modelldokumentation](../docs/MODEL_CARD.md) enthält die Ergebnisse für jedes Ressort.

Die nichtkommerzielle Zielsetzung beschreibt meine Absicht als Autor. Der Quellcode steht unter der [MIT-Lizenz](../LICENSE). Für die aufgeführten Datensätze, trainierten Gewichte und Messergebnisse gilt [CC BY-NC-SA 4.0](../DATA_LICENSE.md). Die Verarbeitung erfolgt lokal und ohne Benutzerkonto.

*Bei der Entwicklung dieses Projekts kam KI zur Unterstützung zum Einsatz.*
