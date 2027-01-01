# Zeilenkompass for macOS

[English](#english) · [Deutsch](#deutsch) · [Türkçe](#türkçe)

**Ateş Kayra Bolat** · [MIT](LICENSE) · [Data & models](DATA_LICENSE.md) · [Technical notes](docs/DEVELOPMENT.md)

## English

Ateş Kayra Bolat is developing Zeilenkompass as a non-commercial project. The native SwiftUI app classifies German headlines individually or in batches on your Mac.

**My development Mac** · Apple M5 Pro · 48 GB RAM

> **Non-commercial project.** I developed Zeilenkompass for learning, experimentation and sharing my work. I have no commercial purpose or financial objective for this project. There are no ads, subscription fees or paid features. The license of each component is listed below.

![Zeilenkompass showing a German headline and the scores of all nine topics](docs/preview.png)

### What can a headline tell us?

A short headline can sit between two desks. A story about a software company reporting record profits might go to Technology or Economy. Zeilenkompass shows how each topic scores, so you can see which alternative came close. I built it to explore what a model learns from a newspaper’s editorial choices and when a person should make the final decision.

### Open the Mac app

If you have the local build, open **Zeilenkompass.app**. To compile from source, use macOS 14 or later and recent Xcode Command Line Tools. From the extracted project directory, run the following commands.

~~~bash
bash build.sh
open Zeilenkompass.app
~~~

The build uses an ad hoc local signature. Apple has not notarized it. If a downloaded build is blocked, build from the reviewed source on your Mac.

Choose an example in the sidebar. Use **⌘O** to read the first nonempty line from a UTF-8 text file, **⌘Return** to classify, or **⌘N** to clear the editor. The app keeps up to twelve recent headlines in memory. Clear them with the trash icon. Language and appearance preferences persist between sessions. [Light appearance](docs/light.png)

### Choose a model before you classify

- **Nine topics** covers Sports, Economy, Technology, Politics, World, Science, Culture, Society and Nature. Start here for general German news. Politics reflects domestic Austrian coverage. International political events often appear under World.
- **Three topics** covers Sports, Economy and Technology. Choose it when you already know the headlines belong to these sections. A smaller set of choices can give surprisingly strong scores to an unrelated story.

**Interface language.** Choose from 249 offline interface languages. Buttons and menus use the selected language. Some translations are automatic and may contain errors. Both models analyze German headlines only. Your headline stays in its original language.

### A two-minute experiment

1. Enter *Bayern München gewinnt das Finale der Champions League*. The two German models agree on Sports.
2. Enter *Berlin heute*. With **High confidence only** enabled, the application asks for a review. The title alone leaves too many possibilities open.

### Working with a list

Open [Batch analysis](docs/batch.png) with **⇧⌘B**. Paste one German title per line or open a UTF-8 TXT or comma-separated CSV file with exactly one `title` column. Files are limited to 8 MiB and 10,000 nonempty titles. Choose a model before importing. You can cancel a long run, show only cases requiring review, hide uncertain labels, or open a row in the main editor. The CSV export includes the filtered rows and records the headline, category, status and score.

### How to read the results

The longest bar shows the highest score. Neither model has an “other” class. Highlighted words give clues about the decision. If the two highest scores differ by less than 10 percentage points, the app requests review and leaves the category blank even with the filter off. Scores remain visible. **High confidence only** also flags predictions below the cutoff.

| German model | Correct on all test titles | Score cutoff | Correct among accepted | Coverage | Review |
|---|---:|---:|---:|---:|---:|
| Nine topics | 1,439 / 1,921 (74.91%) | 90% | 511 / 527 (96.96%) | 27.43% | 1,394 |
| Three topics | 762 / 858 (88.81%) | 77.7% | 536 / 550 (97.45%) | 64.10% | 308 |

Coverage is the share of headlines that passed the filter. Of 527 accepted nine-topic predictions, 16 were wrong. The models use different test sets. Nature remains difficult, with 15 of 44 titles detected. Neither model checks factual accuracy.

**External check.** The nine-topic model correctly classified 53 of 90 headlines from three [Deutschlandfunk](https://www.deutschlandfunk.de/rss-angebot-102.html) sections in 2026. It identified 27/30 Sports, 15/30 Culture and 11/30 Economy headlines. Of 17 high-confidence predictions, 16 were correct. This sample covers only these three sections.

### How it works

Both models use overlapping sequences of three to five characters, TF-IDF weighting and logistic regression. The nine-topic model also uses whole words. Training used 7,759 headlines, including 79 from `supplement.csv`, and 75,389 passages from training articles. The three-topic model still uses character sequences alone. Both models need only a headline at prediction time.

### Inside the application

[Workspace.swift](mac/Workspace.swift) hosts the SwiftUI editor in an AppKit window. [Engine.swift](mac/Engine.swift) evaluates local classifiers using JavaScriptCore. No browser is required.

To run the checks, use `bash Tests/run.sh` for file parsing and `bash verify.sh` after a build for bundle integrity, model tests and example predictions. The second command requires Node.js 22. [Build and test notes](docs/DEVELOPMENT.md)

### Sources, privacy and reuse

I used German articles from derStandard.at in the [One Million Posts corpus](https://ofai.github.io/million-post-corpus/) by Dietmar Schabus, Marcin Skowron and Martin Trapp. The data comes from one publication, so results can change with the publisher, period or wording. The [model card](docs/MODEL_CARD.md) includes results by topic and details of the split.

The project’s non-commercial purpose describes my intent. The [MIT license](LICENSE) applies to the source code. The listed datasets, trained weights and measurements are shared under [CC BY-NC-SA 4.0](DATA_LICENSE.md). Headlines are processed locally. No account is required.

*AI tools assisted with the development of this project.*

---

[English](#english) · [Deutsch](#deutsch) · [Türkçe](#türkçe)

## Deutsch

Ateş Kayra Bolat entwickelt Zeilenkompass als nichtkommerzielles Projekt. Die native SwiftUI-App ordnet deutsche Schlagzeilen einzeln oder als Liste auf deinem Mac ein.

**Mein Entwicklungsgerät** · Apple M5 Pro · 48 GB RAM

> **Dieses Projekt verfolgt keinerlei kommerzielle Ziele.** Ich habe Zeilenkompass entwickelt, um maschinelles Lernen praktisch zu erproben und meine Arbeit mit anderen zu teilen. Ich beabsichtige damit keine Einnahmen. Die Anwendung enthält weder Werbung noch Abonnements oder kostenpflichtige Funktionen. Für die einzelnen Bestandteile gelten die unten genannten Lizenzen.

![Zeilenkompass für macOS mit deutscher Oberfläche und neun Themenwerten zu einer politischen Schlagzeile](docs/preview-de.png)

### Was verrät eine Schlagzeile?

Wenn ein Softwareunternehmen einen Rekordgewinn meldet, passt die Nachricht sowohl ins Wirtschaftsressort als auch zur Technik. Zeilenkompass zeigt die Werte aller Ressorts. So lässt sich erkennen, welche Alternative knapp hinter dem ersten Vorschlag liegt. Mich interessiert, was ein Modell aus redaktionellen Entscheidungen lernen kann und wann eine Person die Zuordnung prüfen sollte.

### Die Mac-App starten

Öffne die lokal erstellte **Zeilenkompass.app**. Für einen eigenen Build brauchst du macOS 14 oder neuer und aktuelle Xcode Command Line Tools. Öffne das Terminal im entpackten Projektordner.

~~~bash
bash build.sh
open Zeilenkompass.app
~~~

Die App wird lokal signiert und ist nicht von Apple notarisiert. Wenn macOS einen heruntergeladenen Build blockiert, erstelle ihn aus dem geprüften Quellcode auf deinem Mac.

Wähle ein Beispiel in der Seitenleiste. **⌘O** liest die erste nicht leere Zeile einer UTF-8-Textdatei. **⌘Return** startet die Zuordnung und **⌘N** leert den Editor. Bis zu zwölf Überschriften bleiben im Arbeitsspeicher. Mit dem Papierkorb löschst du den Verlauf. Sprache und Erscheinungsbild werden gespeichert. [Helle Ansicht](docs/light.png)

### Das passende Modell auswählen

- **Neun Themen** stehen für Sport, Wirtschaft, Technik, Politik, Welt, Wissenschaft, Kultur, Gesellschaft und Natur. Dieses Modell eignet sich für gemischte deutschsprachige Nachrichten. Politik umfasst vor allem österreichische Innenpolitik. Internationale Politik fällt häufig unter Welt.
- **Drei Themen** beschränken die Auswahl auf Sport, Wirtschaft und Technik. Diese Variante eignet sich für entsprechend vorsortierte Meldungen. Bei fachfremden Überschriften kann sie einer unpassenden Kategorie einen hohen Wert geben.

**Sprache der Oberfläche.** Du kannst offline zwischen 249 Sprachen wählen. Schaltflächen und Menüs folgen der Auswahl. Automatische Übersetzungen können Fehler enthalten. Beide Modelle analysieren nur deutsche Schlagzeilen. Die eingegebenen Titel werden nicht übersetzt.

### Zwei Beispiele zum Ausprobieren

1. Gib *Bayern München gewinnt das Finale der Champions League* ein. Beide deutschen Modelle wählen Sport.
2. Probiere *Berlin heute*. Bei aktiviertem Konfidenzfilter fordert die App eine Prüfung an. Für eine sichere Zuordnung fehlen Hinweise zum Thema.

### Mehrere Überschriften bearbeiten

Mit **⇧⌘B** öffnest du die [Stapelverarbeitung](docs/batch.png). Füge pro Zeile einen deutschen Titel ein oder öffne eine UTF-8-Datei im TXT- oder CSV-Format. Die CSV muss durch Kommas getrennt sein und genau eine Spalte namens `title` enthalten. Die Grenzen liegen bei 8 MiB und 10.000 nicht leeren Titeln. Wähle vor dem Import ein Modell. Du kannst einen Lauf abbrechen, unsichere Kategorien ausblenden, prüfbedürftige Zeilen filtern und einzelne Titel im Editor öffnen. Die exportierte CSV enthält die gefilterten Zeilen mit Titel, Kategorie, Status und Wert.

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

[Workspace.swift](mac/Workspace.swift) stellt den SwiftUI-Editor in einem AppKit-Fenster dar. [Engine.swift](mac/Engine.swift) führt die lokalen Modelle mit JavaScriptCore aus. Ein Browser ist nicht erforderlich.

Mit `bash Tests/run.sh` testest du den Dateiimport. Nach dem Build prüft `bash verify.sh` die Signatur, die Ressourcen und die Modellbeispiele. Dafür benötigst du Node.js 22. [Technische Hinweise](docs/DEVELOPMENT.md)

### Quellen, Datenschutz und Lizenzen

Die deutschsprachigen Artikel von derStandard.at stammen aus dem [One Million Posts-Korpus](https://ofai.github.io/million-post-corpus/) von Dietmar Schabus, Marcin Skowron und Martin Trapp. Da das Material aus einer einzigen Redaktion stammt, können die Ergebnisse bei anderen Medien, Zeiträumen oder Formulierungen abweichen. Die [Modelldokumentation](docs/MODEL_CARD.md) enthält die Ergebnisse für jedes Ressort.

Die nichtkommerzielle Zielsetzung beschreibt meine Absicht als Autor. Der Quellcode steht unter der [MIT-Lizenz](LICENSE). Für die aufgeführten Datensätze, trainierten Gewichte und Messergebnisse gilt [CC BY-NC-SA 4.0](DATA_LICENSE.md). Die Verarbeitung erfolgt lokal und ohne Benutzerkonto.

*Bei der Entwicklung dieses Projekts kam KI zur Unterstützung zum Einsatz.*

---

[English](#english) · [Deutsch](#deutsch) · [Türkçe](#türkçe)

## Türkçe

Ateş Kayra Bolat, Zeilenkompass’ı ticari amaç taşımayan bir proje olarak geliştiriyor. SwiftUI ile hazırlanan macOS uygulaması Almanca haber başlıklarını Mac’inde tek tek veya toplu olarak sınıflandırır.

**Geliştirme için kullandığım Mac** · Apple M5 Pro · 48 GB RAM

> **Bu proje hiçbir ticari amaç taşımamaktadır.** Zeilenkompass’ı makine öğrenmesini uygulamalı olarak öğrenmek, farklı yaklaşımları denemek ve çalışmalarımı paylaşmak için geliştirdim. Projeden gelir elde etmeyi amaçlamıyorum. Uygulamada reklam, abonelik veya ücretli özellik yoktur. Her bileşenin lisans koşulları aşağıda belirtilmiştir.

![Zeilenkompass macOS Türkçe arayüzünde siyaset başlığı ve dokuz kategoriye ait puanlar](docs/light.png)

### Bir başlık ne kadar bilgi verir?

Bir yazılım şirketinin rekor kâr açıkladığını düşün. Bu haber ekonomi sayfasında mı yer almalı, teknoloji sayfasında mı? Zeilenkompass her kategorinin puanını gösterir. Böylece ilk iki seçeneğin birbirine ne kadar yakın olduğunu görebilirsin. Bu projede bir modelin gazetenin yayın tercihlerini nasıl öğrendiğini ve hangi başlıkların insan değerlendirmesi gerektirdiğini araştırdım.

### Mac uygulamasını aç

Hazır yerel sürümü kullanıyorsan **Zeilenkompass.app** dosyasını aç. Kaynak koddan derlemek için macOS 14 veya üzeri ve güncel Xcode Command Line Tools gerekir. Terminali proje klasöründe açıp şu komutları çalıştır.

~~~bash
bash build.sh
open Zeilenkompass.app
~~~

Uygulama yerel olarak imzalanmıştır. Apple noter onayı yoktur. İndirilen kopyanın açılması engellenirse kaynak kodunu inceleyip kendi Mac’inde derleyebilirsin.

Kenar çubuğundan örnek seç. **⌘O** bir UTF-8 metin dosyasının ilk dolu satırını açar. **⌘Return** sınıflandırır. **⌘N** düzenleyiciyi temizler. Son on iki başlık oturum belleğinde tutulur ve çöp kutusu simgesiyle silinebilir. Dil ve tema tercihleri kaydedilir.

### Hangi modeli seçmelisin?

- **Dokuz kategori** spor, ekonomi, teknoloji, siyaset, dünya, bilim, kültür, toplum ve doğayı kapsar. Farklı konulardaki Almanca haberler için bu seçenekle başla. Eğitim verisinde siyaset ağırlıklı olarak Avusturya iç politikasını kapsar. Uluslararası siyasi haberler dünya kategorisine girebilir.
- **Üç kategori** yalnızca spor, ekonomi ve teknoloji başlıklarına yöneliktir. Elindeki haberler bu üç konuyla sınırlıysa kullan. Başka bir konudaki haber, seçenekler dar olduğu için ilgisiz bir kategoriden yüksek puan alabilir.

**Arayüz dili.** Çevrimdışı kullanabileceğin 249 dil seçeneği var. Düğme ve menü metinleri seçtiğin dile göre değişir. Otomatik çeviriler hata içerebilir. Her iki model de yalnızca Almanca başlıkları analiz eder. Girdiğin başlıklar çevrilmez.

### İki örnekle dene

1. *Bayern München gewinnt das Finale der Champions League* başlığını gir. Her iki Almanca model de sporu ilk sıraya yerleştirir.
2. *Berlin heute* yaz. Yüksek güven filtresi açıkken uygulama başlığı incelemeye bırakır. Bu iki kelime, haberin konusunu belirlemek için yeterli ipucu vermez.

### Birden çok başlığı incele

**⇧⌘B** ile [toplu analiz](docs/batch.png) penceresini aç. Her satıra bir Almanca başlık yapıştırabilir veya UTF-8 kodlu bir TXT ya da CSV dosyası seçebilirsin. CSV dosyasında ayraç virgül olmalı ve `title` adında tek bir sütun bulunmalı. Üst sınır 8 MiB ve 10.000 dolu başlıktır. İçe aktarmadan önce modeli seç. Uzun süren işlemi iptal edebilir, yalnızca inceleme gerekenleri listeleyebilir, belirsiz etiketleri gizleyebilir veya bir satırı ana düzenleyicide açabilirsin. Dışa aktarılan CSV, süzülmüş satırların başlık, kategori, durum ve puan alanlarını içerir.

### Sonuçlar nasıl okunur?

En uzun çubuk en yüksek puanı gösterir. Modellerde “diğer” kategorisi yoktur. Vurgulanan kelimeler karar hakkında ipucu verir. İlk iki puan arasındaki fark 10 yüzde puanından azsa filtre kapalı olsa bile uygulama başlığı incelemeye ayırır. Kategori boş kalır, puanlar görünür. **Yalnızca yüksek güven** filtresi ayrıca eşik altındaki tahminleri işaretler.

| Almanca model | Tüm testte doğru | Puan eşiği | Eşiği geçenlerde doğru | Kapsam | İncelenecek |
|---|---:|---:|---:|---:|---:|
| Dokuz kategori | 1.439 / 1.921 (%74,91) | %90 | 511 / 527 (%96,96) | %27,43 | 1.394 |
| Üç kategori | 762 / 858 (%88,81) | %77,7 | 536 / 550 (%97,45) | %64,10 | 308 |

Kapsam, testteki başlıkların ne kadarının eşiği geçtiğini gösterir. Dokuz kategorili modelde 527 başlık eşiği geçti ve bunların 16’sında model yanıldı. İki modelin test kümeleri farklıdır. Doğa kategorisindeki 44 haberden yalnızca 15’i doğru tanındı. Bu araç haberin gerçekliğini denetlemez.

**Dış kontrol.** Dokuz kategorili model, [Deutschlandfunk](https://www.deutschlandfunk.de/rss-angebot-102.html) tarafından 2026’da yayımlanan 90 başlığın 53’ünü doğru sınıflandırdı. Sporda 30 başlığın 27’sini, kültürde 15’ini ve ekonomide 11’ini doğru buldu. Yüksek güven eşiğini geçen 17 tahminden 16’sı doğruydu. Bu örneklem yalnızca bu üç alanı kapsıyor.

### Teknik yaklaşım

Her iki model de üç ila beş karakterlik örtüşen dizileri TF-IDF ile ağırlıklandırır ve lojistik regresyonla puanlar. Dokuz kategorili model ayrıca tam kelimeleri kullanır. Eğitiminde 79’u `supplement.csv` dosyasından gelen toplam 7.759 başlık ve eğitim makalelerinden 75.389 metin parçası kullanıldı. Üç kategorili model yalnızca karakter dizilerini kullanmaya devam ediyor. Tahmin için başlık yeterli.

### Uygulamanın yapısı ve testler

[Workspace.swift](mac/Workspace.swift), SwiftUI düzenleyicisini bir AppKit penceresinde açar. [Engine.swift](mac/Engine.swift), yerel modelleri JavaScriptCore ile çalıştırır. Tarayıcı gerekmez.

Dosya okuma testlerini `bash Tests/run.sh` ile çalıştırabilirsin. Derlemeden sonra `bash verify.sh` imzayı, paket içeriğini ve örnek tahminleri kontrol eder. İkinci komut Node.js 22 gerektirir. [Teknik rehber](docs/DEVELOPMENT.md)

### Kaynaklar, gizlilik ve lisans

Almanca haberler, Dietmar Schabus, Marcin Skowron ve Martin Trapp tarafından yayımlanan [One Million Posts](https://ofai.github.io/million-post-corpus/) veri kümesindeki derStandard.at makalelerinden geliyor. Eğitim kaynağı tek bir gazete olduğu için farklı yayınlarda, dönemlerde ve anlatım biçimlerinde sonuçlar değişebilir. [Model raporu](docs/MODEL_CARD.md) her kategorinin sonuçlarını ayrı ayrı gösterir.

Ticari amaç taşımama beyanı, geliştirici olarak bu projeyi hangi amaçla yayımladığımı açıklar. Kaynak kodu [MIT lisansı](LICENSE) kapsamındadır. Listelenen veriler, eğitilmiş model ağırlıkları ve ölçüm sonuçları [CC BY-NC-SA 4.0](DATA_LICENSE.md) koşullarıyla paylaşılır. Başlıklar cihazında işlenir. Hesap açman gerekmez.

*Bu projenin geliştirilmesinde yapay zekâdan yardım alınmıştır.*
