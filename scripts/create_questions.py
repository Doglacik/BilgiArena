"""Build 600 deterministic, local questions from 360 authored fact pairs."""
from pathlib import Path
import json, random

# Categories: question templates and (answer pair) fact data. Each fact is
# asked from both directions; the two variants never appear in one round.
BANK = [
("genel", "“{a}” hangi ülkenin para birimidir?", "{b} ülkesinin para birimi hangisidir?", """
Türk lirası|Türkiye
Japon yeni|Japonya
İngiliz sterlini|Birleşik Krallık
İsviçre frangı|İsviçre
ABD doları|Amerika Birleşik Devletleri
Hint rupisi|Hindistan
Çin yuanı|Çin
Güney Kore wonu|Güney Kore
Rus rublesi|Rusya
Brezilya reali|Brezilya
Meksika pesosu|Meksika
İsveç kronu|İsveç
Norveç kronu|Norveç
Danimarka kronu|Danimarka
Polonya zlotisi|Polonya
Macar forinti|Macaristan
Güney Afrika randı|Güney Afrika
Kanada doları|Kanada
Avustralya doları|Avustralya
Tayland bahtı|Tayland
İsrail şekeli|İsrail
Mısır lirası|Mısır
Fas dirhemi|Fas
Vietnam dongu|Vietnam
Endonezya rupiahı|Endonezya
"""),
("tarih", "“{a}” hangi yılda gerçekleşti?", "{b} yılında gerçekleşen olay hangisidir?", """
İstanbul'un fethi|1453
Türkiye Cumhuriyeti'nin ilanı|1923
Berlin Duvarı'nın yıkılması|1989
Fransız İhtilali'nin başlangıcı|1789
İkinci Dünya Savaşı'nın bitişi|1945
Amerikan Bağımsızlık Bildirgesi'nin kabulü|1776
Ay'a ilk insanlı iniş|1969
Ankara'nın başkent oluşu|1923 (13 Ekim)
Magna Carta'nın imzalanması|1215
Birinci Dünya Savaşı'nın başlangıcı|1914
Malazgirt Savaşı|1071
Tanzimat Fermanı'nın ilanı|1839
Çanakkale Deniz Zaferi|1915
Türkiye Büyük Millet Meclisinin açılışı|1920
Saltanatın kaldırılması|1922
Lozan Barış Antlaşması'nın imzalanması|1923 (24 Temmuz)
Soyadı Kanunu'nun kabulü|1934
Süveyş Kanalı'nın açılışı|1869
Küba Füze Krizi|1962
İlk modern Olimpiyat Oyunları|1896
Viyana Kongresi'nin sonuçlanması|1815
Amerikan İç Savaşı'nın bitişi|1865
Hindistan'ın bağımsızlığı|1947
İlk yapay uydu Sputnik 1'in fırlatılması|1957
Avrupa Birliği'nin Maastricht Antlaşması ile kurulması|1993
"""),
("cografya", "{a} ülkesinin başkenti neresidir?", "{b} hangi ülkenin başkentidir?", """
Türkiye|Ankara
Fransa|Paris
İtalya|Roma
Almanya|Berlin
Japonya|Tokyo
İspanya|Madrid
Birleşik Krallık|Londra
Yunanistan|Atina
Portekiz|Lizbon
Norveç|Oslo
Finlandiya|Helsinki
Avusturya|Viyana
Polonya|Varşova
Macaristan|Budapeşte
Çekya|Prag
Kanada|Ottawa
Avustralya|Canberra
Brezilya|Brasília
Arjantin|Buenos Aires
Yeni Zelanda|Wellington
Güney Kore|Seul
Vietnam|Hanoi
Fas|Rabat
Kenya|Nairobi
Peru|Lima
"""),
("bilim", "{a} elementinin kimyasal sembolü nedir?", "“{b}” hangi elementin kimyasal sembolüdür?", """
Hidrojen|H
Oksijen|O
Karbon|C
Azot|N
Demir|Fe
Altın|Au
Gümüş|Ag
Bakır|Cu
Helyum|He
Sodyum|Na
Potasyum|K
Kalsiyum|Ca
Magnezyum|Mg
Alüminyum|Al
Klor|Cl
Silisyum|Si
Kükürt|S
Fosfor|P
Çinko|Zn
Cıva|Hg
Kurşun|Pb
Kalay|Sn
Volfram|W
Nikel|Ni
Kobalt|Co
"""),
("sinema", "“{a}” filminin yönetmeni kimdir?", "Aşağıdaki filmlerden hangisini {b} yönetmiştir?", """
Titanic|James Cameron
Jurassic Park|Steven Spielberg
Kara Şövalye|Christopher Nolan
Baba (The Godfather)|Francis Ford Coppola
Pulp Fiction|Quentin Tarantino
Yüzüklerin Efendisi: Yüzük Kardeşliği|Peter Jackson
Forrest Gump|Robert Zemeckis
Dövüş Kulübü|David Fincher
Gladyatör|Ridley Scott
Ruhların Kaçışı|Hayao Miyazaki
Modern Zamanlar|Charlie Chaplin
Sapık (Psycho, 1960)|Alfred Hitchcock
Otomatik Portakal|Stanley Kubrick
Hayat Güzeldir|Roberto Benigni
Amélie|Jean-Pierre Jeunet
Parazit|Bong Joon-ho
İyi, Kötü ve Çirkin|Sergio Leone
Yurttaş Kane|Orson Welles
Büyük Budapeşte Oteli|Wes Anderson
Whiplash|Damien Chazelle
Roma (2018)|Alfonso Cuarón
Metropolis (1927)|Fritz Lang
Bisiklet Hırsızları|Vittorio De Sica
Yedi Samuray|Akira Kurosawa
Ayrılık (A Separation)|Asghar Farhadi
"""),
("muzik", "“{a}” adlı eser hangi besteciye aittir?", "Aşağıdaki eserlerden hangisi {b} tarafından bestelenmiştir?", """
Dokuzuncu Senfoni (Koral)|Ludwig van Beethoven
Dört Mevsim|Antonio Vivaldi
Sihirli Flüt|Wolfgang Amadeus Mozart
Kuğu Gölü|Pyotr İlyiç Çaykovski
Macar Dansları|Johannes Brahms
Ay Işığı (Clair de lune)|Claude Debussy
Boléro|Maurice Ravel
Carmen|Georges Bizet
Aida|Giuseppe Verdi
Tosca|Giacomo Puccini
Moldau (Vltava)|Bedřich Smetana
Yeni Dünya Senfonisi|Antonín Dvořák
Finlandia|Jean Sibelius
Peer Gynt|Edvard Grieg
Hayvanlar Karnavalı|Camille Saint-Saëns
Orpheus Cehennemde|Jacques Offenbach
Bahar Ayini|Igor Stravinsky
Fantastik Senfoni|Hector Berlioz
Tristan ve Isolde|Richard Wagner
Macar Rapsodisi No. 2|Franz Liszt
Gezegenler|Gustav Holst
Peter ve Kurt|Sergey Prokofyev
Şehrazat|Nikolay Rimski-Korsakov
Bir Sergiden Tablolar|Modest Musorgski
Gymnopédie No. 1|Erik Satie
"""),
("spor", "“{a}” terimi veya hareketi hangi sporla ilişkilidir?", "{b} sporuyla doğrudan ilişkili terim hangisidir?", """
Ofsayt|Futbol
Smaç (potaya)|Basketbol
Libero|Voleybol
Ace (servis sayısı)|Tenis
Hole-in-one|Golf
Nakavt|Boks
Home run|Beyzbol
Touchdown|Amerikan futbolu
Şah mat|Satranç
Ippon|Judo
Scrum|Ragbi
Puck|Buz hokeyi
Wicket|Kriket
Peloton|Yol bisikleti
Halterde koparma|Halter
Barfiks aleti|Artistik cimnastik
Flöre|Eskrim
Slalom kapıları|Alp disiplini kayak
Coxswain (dümenci)|Kürek
Kelebek stili|Yüzme
Fosbury flop|Yüksek atlama
Spare|Bowling
Break (seri sayı)|Snooker
Axel sıçrayışı|Artistik buz pateni
Kopuz değil, bokken ile form çalışması|Kendo
"""),
("teknoloji", "“{a}” kısaltmasının İngilizce açılımı hangisidir?", "“{b}” ifadesinin kısaltması hangisidir?", """
CPU|Central Processing Unit
RAM|Random Access Memory
USB|Universal Serial Bus
GPS|Global Positioning System
HTML|HyperText Markup Language
PDF|Portable Document Format
URL|Uniform Resource Locator
AI|Artificial Intelligence
VR|Virtual Reality
GPU|Graphics Processing Unit
SSD|Solid State Drive
DNS|Domain Name System
HTTP|Hypertext Transfer Protocol
IP|Internet Protocol
VPN|Virtual Private Network
SQL|Structured Query Language
API|Application Programming Interface
CSS|Cascading Style Sheets
LAN|Local Area Network
WAN|Wide Area Network
BIOS|Basic Input/Output System
NFC|Near Field Communication
OCR|Optical Character Recognition
SMTP|Simple Mail Transfer Protocol
ASCII|American Standard Code for Information Interchange
"""),
("edebiyat", "“{a}” eserinin yazarı kimdir?", "Aşağıdaki eserlerden hangisi {b} tarafından yazılmıştır?", """
Küçük Prens|Antoine de Saint-Exupéry
Suç ve Ceza|Fyodor Dostoyevski
Savaş ve Barış|Lev Tolstoy
Don Kişot|Miguel de Cervantes
1984|George Orwell
Dönüşüm|Franz Kafka
Sefiller|Victor Hugo
Kürk Mantolu Madonna|Sabahattin Ali
İnce Memed|Yaşar Kemal
Çalıkuşu|Reşat Nuri Güntekin
Saatleri Ayarlama Enstitüsü|Ahmet Hamdi Tanpınar
Tutunamayanlar|Oğuz Atay
Mai ve Siyah|Halit Ziya Uşaklıgil
Eylül|Mehmet Rauf
Yaban|Yakup Kadri Karaosmanoğlu
Ateşten Gömlek|Halide Edip Adıvar
Dokuzuncu Hariciye Koğuşu|Peyami Safa
Kuyucaklı Yusuf değil, Bereketli Topraklar Üzerinde|Orhan Kemal
Yüzyıllık Yalnızlık|Gabriel García Márquez
Simyacı|Paulo Coelho
Denizler Altında Yirmi Bin Fersah|Jules Verne
Gurur ve Önyargı|Jane Austen
Bülbülü Öldürmek|Harper Lee
Uğultulu Tepeler|Emily Brontë
Cesur Yeni Dünya|Aldous Huxley
"""),
("doga", "“{a}” canlının bilimsel adı hangisidir?", "“{b}” bilimsel adı hangi canlıya aittir?", """
Modern insan|Homo sapiens
Evcil kedi|Felis catus
Aslan|Panthera leo
Kaplan|Panthera tigris
Bozayı|Ursus arctos
Kutup ayısı|Ursus maritimus
Bozkurt|Canis lupus
Kızıl tilki|Vulpes vulpes
Bayağı şempanze|Pan troglodytes
Dev panda|Ailuropoda melanoleuca
Mavi balina|Balaenoptera musculus
Çita|Acinonyx jubatus
Kar leoparı|Panthera uncia
İmparator penguen|Aptenodytes forsteri
Bayağı deve kuşu|Struthio camelus
Bayağı yunus|Delphinus delphis
Bayağı karga (leş kargası)|Corvus corone
Bayağı kuzgun|Corvus corax
Altın kartal|Aquila chrysaetos
Afrika savan fili|Loxodonta africana
Hipopotam|Hippopotamus amphibius
Nil timsahı|Crocodylus niloticus
Komodo ejderi|Varanus komodoensis
Ornitorenk|Ornithorhynchus anatinus
Yeşil deniz kaplumbağası|Chelonia mydas
"""),
("sanat", "“{a}” adlı tabloyu hangi sanatçı yapmıştır?", "Aşağıdaki tablolardan hangisi {b} tarafından yapılmıştır?", """
Mona Lisa|Leonardo da Vinci
Yıldızlı Gece|Vincent van Gogh
Guernica|Pablo Picasso
Belleğin Azmi|Salvador Dalí
Çığlık|Edvard Munch
İnci Küpeli Kız|Johannes Vermeer
Gece Devriyesi|Rembrandt van Rijn
Venüs'ün Doğuşu|Sandro Botticelli
Atina Okulu (fresk)|Raffaello Sanzio
Kaplumbağa Terbiyecisi|Osman Hamdi Bey
Öpücük (1907–1908)|Gustav Klimt
Özgürlük Halka Yol Gösteriyor|Eugène Delacroix
Raft of the Medusa (Medusa'nın Salı)|Théodore Géricault
Las Meninas (Nedimeler)|Diego Velázquez
3 Mayıs 1808|Francisco Goya
İzlenim: Gün Doğumu|Claude Monet
Kırda Öğle Yemeği|Édouard Manet
Dans (1910)|Henri Matisse
Su Perisi Ophelia|John Everett Millais
Amerikan Gotiği|Grant Wood
Gece Kuşları (Nighthawks)|Edward Hopper
Arnolfini'nin Evlenmesi|Jan van Eyck
Avignonlu Kızlar değil, Mavi At I|Franz Marc
İnsanlığın Oğlu|René Magritte
Saman Arabası (The Hay Wain)|John Constable
"""),
("turkiye", "“{a}” hangi ilimizde bulunur?", "{b} ilimizde bulunan simge yapı veya doğal alan hangisidir?", """
Anıtkabir|Ankara
Galata Kulesi|İstanbul
Saat Kulesi (Konak)|İzmir
Sümela Manastırı|Trabzon
Balıklıgöl|Şanlıurfa
Mevlâna Müzesi|Konya
Pamukkale Travertenleri|Denizli
Ulu Cami (Bursa)|Bursa
Selimiye Camii|Edirne
Göbeklitepe|Şanlıurfa (Haliliye)
Antik tiyatro Aspendos|Antalya
Nemrut Dağı'ndaki Kommagene heykelleri|Adıyaman
İshak Paşa Sarayı|Ağrı
Divriği Ulu Camii ve Darüşşifası|Sivas
Safranbolu tarihî evleri|Karabük
Akdamar Kilisesi|Van
Hattuşa Antik Kenti|Çorum
Gordion Antik Kenti|Ankara (Polatlı)
Kızkalesi|Mersin
Ani Harabeleri|Kars
Amasra Kalesi|Bartın
Odunpazarı tarihî evleri|Eskişehir
Zeugma Mozaik Müzesi|Gaziantep
Truva Antik Kenti|Çanakkale
Deyrulzafaran Manastırı|Mardin
""")
]
# Remove any ambiguity in the reverse direction by replacing same-parent facts
# and polishing prompts/labels. 25 distinct pairs per category.
BANK[1] = (*BANK[1][:3], BANK[1][3].replace("Ankara'nın başkent oluşu|1923 (13 Ekim)", "Türk Medeni Kanunu'nun kabulü|1926").replace("Lozan Barış Antlaşması'nın imzalanması|1923 (24 Temmuz)", "Harf Devrimi kapsamında yeni Türk harflerinin kabulü|1928"))
BANK[11] = (*BANK[11][:3], BANK[11][3].replace("Göbeklitepe|Şanlıurfa (Haliliye)", "Alacahan (Taşhan)|Tokat").replace("Gordion Antik Kenti|Ankara (Polatlı)", "Aizanoi Antik Kenti|Kütahya"))
BANK[6] = (*BANK[6][:3], BANK[6][3].replace("Kopuz değil, bokken ile form çalışması|Kendo", "Shinai (bambu kılıç)|Kendo"))
BANK[8] = (*BANK[8][:3], BANK[8][3].replace("Kuyucaklı Yusuf değil, Bereketli Topraklar Üzerinde", "Bereketli Topraklar Üzerinde"))
BANK[10] = (*BANK[10][:3], BANK[10][3].replace("Avignonlu Kızlar değil, Mavi At I", "Mavi At I"))
BANK[11] = (*BANK[11][:3], BANK[11][3].replace("Alacahan (Taşhan)|Tokat", "Ballıca Mağarası|Tokat"))
# More precise general culture question wording; some currencies are also legal
# tender elsewhere, so the reverse question asks which listed country uses it.
BANK[0] = (BANK[0][0], "“{a}” aşağıdaki ülkelerden hangisinde kullanılan resmî para birimidir?", BANK[0][2], BANK[0][3])

# Mix several topics in broad categories so they are not limited to one
# memorization task. Each group has its own coherent distractor pool.
MIXED = {
"genel": [
("“{a}” hangi ülkede resmî para birimidir?", "{b} ülkesinin para birimi nedir?", BANK[0][3].strip().splitlines()[:5]),
("“{a}” hangi ölçümü yapmak için kullanılır?", "{b} ölçümünde kullanılan araç hangisidir?", """Termometre|Sıcaklık
Barometre|Atmosfer basıncı
Higrometre|Hava nemi
Anemometre|Rüzgâr hızı
Kronometre|Geçen süre""".splitlines()),
("“{a}” kısaltması hangi kuruluşu belirtir?", "“{b}” kuruluşunun kısaltması hangisidir?", """UNICEF|Birleşmiş Milletler Çocuklara Yardım Fonu
WHO|Dünya Sağlık Örgütü
UNESCO|Birleşmiş Milletler Eğitim, Bilim ve Kültür Örgütü
IMF|Uluslararası Para Fonu
ILO|Uluslararası Çalışma Örgütü""".splitlines()),
("{a} dili aşağıdaki ülkelerden hangisinin resmî dillerindendir?", "{b} ülkesinin resmî dillerinden biri hangisidir?", """İsveççe|İsveç
Fince|Finlandiya
Macarca|Macaristan
Lehçe|Polonya
Felemenkçe|Hollanda""".replace("Fince|Finlandiya","İzlandaca|İzlanda").splitlines()),
("“{a}” ifadesi kaç adedi belirtir?", "{b} adet için kullanılan ifade hangisidir?", """Düzine|12
Deste|10
Çeyrek düzine|3
Yarım düzine|6
Bir skor (İngilizcede score)|20""".splitlines())
],
"cografya": [
(BANK[2][1], BANK[2][2], BANK[2][3].strip().splitlines()[:10]),
("“{a}” yapısı hangi ülkededir?", "{b} ülkesindeki simge yapı hangisidir?", """Tac Mahal|Hindistan
Eyfel Kulesi|Fransa
Kolezyum|İtalya
Petra antik kenti|Ürdün
Machu Picchu|Peru""".splitlines()),
("{a} ülkesi hangi kıtadadır?", "Aşağıdaki ülkelerden hangisi {b} kıtasındadır?", """Kenya|Afrika
Japonya|Asya
Norveç|Avrupa
Peru|Güney Amerika
Kanada|Kuzey Amerika""".splitlines()),
("“{a}” coğrafi özelliğini taşıyan okyanus hangisidir?", "{b} için doğru tanım hangisidir?", """Yüzölçümü en büyük okyanus|Pasifik Okyanusu
Atlas Okyanusu olarak da bilinen okyanus|Atlantik Okyanusu
Adını Hindistan bölgesinden alan okyanus|Hint Okyanusu
Kuzey Kutbu çevresindeki okyanus|Arktik Okyanusu
Antarktika çevresindeki okyanus|Güney Okyanusu""".splitlines())
],
"bilim": [
(BANK[3][1], BANK[3][2], BANK[3][3].strip().splitlines()[:10]),
("“{a}” gezegen tanımı hangisine aittir?", "{b} gezegeninin ayırt edici özelliği hangisidir?", """Güneş'e en yakın gezegen|Merkür
Güneş Sistemi'nin en büyük gezegeni|Jüpiter
Yüzey sıcaklığı en yüksek gezegen|Venüs
Güneş'e en uzak gezegen|Neptün
Yaşam barındırdığı bilinen tek gezegen|Dünya""".splitlines()),
("“{a}” görevi hücrede hangi yapıyla ilişkilidir?", "{b} yapısının temel görevi hangisidir?", """Protein sentezi|Ribozom
Fotosentez|Kloroplast
Genetik bilginin büyük bölümünü barındırma (ökaryotta)|Çekirdek
ATP'nin önemli bölümünü üretme (ökaryotta)|Mitokondri
Hücre içi sindirim|Lizozom""".splitlines()),
("“{a}” fiziksel büyüklüğünün SI birimi nedir?", "{b} hangi büyüklüğün SI birimidir?", """Kuvvet|Newton
Enerji|Joule
Güç|Watt
Basınç|Pascal
Elektrik akımı|Amper""".splitlines())
],
"doga": [
("“{a}” hangi canlının bilimsel adıdır?", "{b} canlının bilimsel adı hangisidir?", [f"{b}|{a}" for a,b in [line.split("|") for line in BANK[9][3].strip().splitlines()[:10]]]),
("“{a}” özelliğine sahip canlı hangisidir?", "{b} için aşağıdaki özelliklerden hangisi doğrudur?", """En büyük yaşayan kara hayvanı|Afrika savan fili
En büyük yaşayan hayvan|Mavi balina
Günümüzde yaşayan en hızlı kara hayvanı|Çita
Yumurta bırakan, ördek gagalı memeli|Ornitorenk
Erkeği yavruları kesesinde taşıyan balık|Denizatı""".splitlines()),
("“{a}” aşağıdaki hayvan gruplarından hangisine aittir?", "{b} grubunun bir örneği hangisidir?", """Yunus|Meme­ liler
Kartal|Kuşlar
Semender|İki yaşamlılar
Kelebek|Böcekler
Timsah|Sürüngenler""".replace("Meme­ liler","Memeliler").splitlines()),
("“{a}” orman ve bitki terimi ne anlama gelir?", "“{b}” tanımının karşılığı nedir?", """Fotosentez|Işık enerjisiyle organik madde üretimi
Polen|Çiçekli bitkilerde erkek üreme hücrelerini taşıyan tanecikler
Kök|Bitkiyi toprağa bağlayan ve su alımında görevli yapı
Stoma|Yaprakta gaz alışverişini sağlayan gözenek
Tohum|Embriyoyu taşıyan ve yeni bitkiyi oluşturabilen yapı""".splitlines())
]
}

EXTRA = {
"genel": ("“{a}” hangi alandaki ödülle tanınır?", "{b} alanındaki tanınmış ödül hangisidir?", """Oscar|Sinema
Grammy|Müzik
Booker Ödülü|Roman
Pritzker Ödülü|Mimarlık
Fields Madalyası|Matematik"""),
"cografya": ("“{a}” hangi ülkede bulunan doğal veya coğrafi bir simgedir?", "{b} ülkesinde bulunan coğrafi simge hangisidir?", """Fuji Dağı|Japonya
Kilimanjaro Dağı|Tanzanya
Uluru|Avustralya
Vezüv|İtalya
Table Mountain (Masa Dağı)|Güney Afrika"""),
"bilim": ("“{a}” bilimi hangi konuyu inceler?", "“{b}” konusu ile doğrudan ilgilenen bilim dalı hangisidir?", """Astronomi|Gök cisimleri
Jeoloji|Yerkürenin yapısı
Botanik|Bitkiler
Mikrobiyoloji|Mikroorganizmalar
Paleontoloji|Fosiller"""),
"doga": ("“{a}” yaşam alanı aşağıdakilerden hangisiyle ilişkilidir?", "“{b}” ile yakından ilişkili yaşam alanı hangisidir?", """Bambu ormanları|Dev panda
Sığ mercan resifleri|Palyaço balığı
Antarktika'nın deniz buzları|İmparator penguen
Çöl kumulları|Çöl tilkisi
Avustralya okaliptüs ormanları|Koala"""),
"tarih": (BANK[1][1], BANK[1][2], """Kristof Kolomb'un Amerika kıtasına ulaşması|1492
İlk Türkçe resmî gazete Takvim-i Vekayi'nin yayına başlaması|1831
Türkiye'nin NATO'ya katılması|1952
Osmanlı Devleti'nde I. Meşrutiyet'in ilanı|1876
Apartheid sonrası Güney Afrika'da ilk çok ırklı genel seçim|1994"""),
"sinema": (BANK[4][1], BANK[4][2], """12 Öfkeli Adam (1957)|Sidney Lumet
Yağmur Adam|Barry Levinson
Altıncı His|M. Night Shyamalan
Kayıp Balık Nemo|Andrew Stanton
İhtiyarlara Yer Yok|Joel ve Ethan Coen"""),
"muzik": (BANK[5][1], BANK[5][2], """Fındıkkıran değil, Goldberg Varyasyonları|Johann Sebastian Bach
Yaratılış oratoryosu|Joseph Haydn
Karnaval (Carnaval, Op. 9)|Robert Schumann
Trout Quintet (Alabalık Beşlisi)|Franz Schubert
Pomp and Circumstance Marches|Edward Elgar""".replace("Fındıkkıran değil, ","")),
"spor": (BANK[6][1], BANK[6][2], """Shuttlecock (tüytop)|Badminton
Pony ile chucka (chukker)|Polo
Double fault değil, let (masa üzerindeki file servisi)|Masa tenisi
Clinch değil, yapışkan reçineyle sıçrayarak şut|Hentbol
Kaya rotasında boulder|Sportif tırmanış""".replace("Pony ile chucka (chukker)","Chukker (oyun devresi)").replace("Double fault değil, let (masa üzerindeki file servisi)","Penhold raket tutuşu").replace("Clinch değil, yapışkan reçineyle sıçrayarak şut","Yedi metre atışı")),
"teknoloji": (BANK[7][1], BANK[7][2], """JPEG|Joint Photographic Experts Group
FTP|File Transfer Protocol
GUI|Graphical User Interface
OS|Operating System
RFID|Radio Frequency Identification"""),
"edebiyat": (BANK[8][1], BANK[8][2], """Huzursuzluk|Zülfü Livaneli
Beyaz Kale|Orhan Pamuk
Frankenstein|Mary Shelley
Robinson Crusoe|Daniel Defoe
Define Adası|Robert Louis Stevenson"""),
"sanat": (BANK[10][1], BANK[10][2], """Davut ile Golyat (yaklaşık 1599)|Caravaggio
Düşünen Adam (heykel)|Auguste Rodin
Amerika'yı Keşfeden Kristof Kolomb'un Rüyası|Salvador Dalí (değiştirilecek)
Köprü (Brucke, 1906) değil, Sokak, Berlin (1913)|Ernst Ludwig Kirchner
Pompeii'nin Son Günü|Karl Bryullov""".replace("Düşünen Adam (heykel)|Auguste Rodin","Büyük Odalık|Jean-Auguste-Dominique Ingres").replace("Amerika'yı Keşfeden Kristof Kolomb'un Rüyası|Salvador Dalí (değiştirilecek)","Bir Pazar Öğleden Sonrası Grande Jatte Adası'nda|Georges Seurat").replace("Köprü (Brucke, 1906) değil, ","")),
"turkiye": (BANK[11][1], BANK[11][2], """Saklıkent Kanyonu'nun Muğla tarafındaki giriş kapısı|Muğla
Hasankeyf|Batman
Yedigöller Millî Parkı|Bolu
Ihlara Vadisi|Aksaray
Ağlayan Kaya (Niobe)|Manisa""".replace("Saklıkent Kanyonu'nun Muğla tarafındaki giriş kapısı","Bodrum Kalesi")),
}
# Keep the bank heterogeneous; group distractors are always of the same type.
rng = random.Random(20261229)
out = []
for cat, direct, reverse, raw in BANK:
    groups = list(MIXED.get(cat, [(direct,reverse,raw.strip().splitlines())]))
    ed, er, extra = EXTRA[cat]
    if cat in MIXED:
        groups.append((ed,er,extra.splitlines()))
    else:
        groups[0] = (direct,reverse,groups[0][2]+extra.splitlines())
    facts = []
    for direct, reverse, rows in groups:
        pairs = [tuple(row.split("|")) for row in rows]
        assert len(pairs) >= 4, cat
        assert len({a for a,b in pairs}) == len(pairs)
        assert len({b for a,b in pairs}) == len(pairs)
        for group_index,(a,b) in enumerate(pairs):
            facts.append((direct,reverse,pairs,group_index,a,b))
    assert len(facts) == 30, (cat,len(facts))
    if cat in MIXED:
        # Spread themes across three relative rather than absolute levels.
        facts = [facts[j] for offset in range(3) for j in range(offset,30,3)]
    for i,(direct,reverse,pairs,group_index,a,b) in enumerate(facts):
        level = ["easy","medium","hard"][i//10]
        # Each level contains ten distinct facts. 7+7+6 facts have a reverse
        # variant, so there are exactly 50 questions per category.
        repeat = i%10 < (7 if i<20 else 6)
        variants = [(0,direct,b,1)]
        if repeat:
            variants.append((1,reverse,a,0))
        for direction, template, correct, column in variants:
            distractor_pool = [pair[column] for j,pair in enumerate(pairs) if j != group_index]
            choices = [correct] + rng.sample(distractor_pool,3)
            rng.shuffle(choices)
            out.append({
                "id": f"{cat}_{i+1:02d}_{direction+1}",
                "factId": f"{cat}_{i+1:02d}",
                "category": cat, "difficulty": level,
                "prompt": template.format(a=a,b=b),
                "choices": choices, "answer": choices.index(correct),
                "explanation": f"{a} — {b}."
            })
assert len(out) == 600
assert len({q["id"] for q in out}) == 600
assert len({q["prompt"] for q in out}) == 600
path = Path(__file__).resolve().parents[1] / "assets" / "questions.json"
path.write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"{len(out)} questions written to {path}")
