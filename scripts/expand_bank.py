"""Expand the original bank with original, structured fact-pair questions."""
import json,random
from pathlib import Path
from collections import Counter
ROOT=Path(__file__).resolve().parents[1]
base=json.loads((ROOT/'assets/questions_v1.json').read_text())
rng=random.Random(103)
bank=list(base)
counts=Counter()
def group(cat, forward, reverse, explanation, data):
    rows=[x.strip().split('|') for x in data.strip().split(';') if x.strip()]
    assert len(rows)>=4,(cat,rows)
    assert len({x[0] for x in rows})==len(rows),(cat,'a duplicate')
    assert len({x[1] for x in rows})==len(rows),(cat,'b duplicate')
    for row in rows:
        a,b=row[:2]
        counts[cat]+=1
        fid=f'v103_{cat}_{counts[cat]:03}'
        level=['easy','medium','hard'][(counts[cat]-1)%3]
        detail=explanation.format(a=a,b=b)+((' '+row[2]) if len(row)>2 else '')
        for direction,template,correct,col in [(1,forward,b,1),(2,reverse,a,0)]:
            choices=[correct]+rng.sample([other[col] for other in rows if other!=row],3)
            rng.shuffle(choices)
            bank.append(dict(id=f'{fid}_{direction}',factId=fid,category=cat,difficulty=level,
                prompt=template.format(a=a,b=b),choices=choices,answer=choices.index(correct),explanation=detail))

# Broadly known facts, grouped so alternatives represent the same relationship.
group('genel','{a} hangi ülkenin para birimidir?','{b} ülkesinin resmî para birimi hangisidir?','{a}, {b} ülkesinin resmî para birimidir.', '''
Norveç kronu|Norveç;Danimarka kronu|Danimarka;İsveç kronu|İsveç;Polonya zlotisi|Polonya;Macar forinti|Macaristan;Çek korunası|Çekya;Meksika pesosu|Meksika;Brezilya reali|Brezilya;Güney Afrika randı|Güney Afrika;Güney Kore wonu|Güney Kore''')
group('genel','{a} neyi ölçmeye yarar?','{b} ölçümü için hangi araç kullanılır?','{a}, {b} ölçümünde kullanılan araçtır.', '''
Pusula|Yön;Ampermetre|Elektrik akımı;Voltmetre|Elektrik gerilimi;Ohmmetre|Elektrik direnci;Altimetre|Yükseklik;Tansiyon aleti|Kan basıncı;Desibelmetre|Ses düzeyi;Takometre|Dönme hızı;Lüksmetre|Aydınlanma düzeyi;İvmeölçer|İvme''')
group('genel','{a} kısaltması hangi kuruluşu ifade eder?','{b} kuruluşunun yaygın kısaltması nedir?','{a}, {b} kuruluşunun kısaltmasıdır.', '''
NATO|Kuzey Atlantik Antlaşması Örgütü;FAO|Birleşmiş Milletler Gıda ve Tarım Örgütü;WTO|Dünya Ticaret Örgütü;ESA|Avrupa Uzay Ajansı;FIFA|Uluslararası Futbol Federasyonları Birliği;IOC|Uluslararası Olimpiyat Komitesi;OECD|Ekonomik Kalkınma ve İşbirliği Örgütü;OPEC|Petrol İhraç Eden Ülkeler Örgütü;TÜBİTAK|Türkiye Bilimsel ve Teknolojik Araştırma Kurumu;AFAD|Afet ve Acil Durum Yönetimi Başkanlığı''')
group('genel','{a} ifadesinin eşdeğeri hangisidir?','{b} miktarına karşılık gelen ifade hangisidir?','{a}, {b} miktarına eşittir.', '''
1 kilometre|1000 metre;1 metre|100 santimetre;1 kilogram|1000 gram;1 litre|1000 mililitre;1 saat|60 dakika;1 dakika|60 saniye;1 gün|24 saat;1 hafta|7 gün;1 ton|1000 kilogram;1 hektar|10000 metrekare''')
group('genel','{a} kavramının anlamı hangisidir?','{b} tanımına karşılık gelen kavram hangisidir?','{a}: {b}.', '''
Kronoloji|Olayların zaman sırasına göre dizilmesi;Biyografi|Bir kişinin yaşam öyküsü;Otobiyografi|Kişinin kendi yaşam öyküsü;Arşiv|Belgelerin düzenli şekilde saklandığı yer;Ansiklopedi|Çok sayıda konuda bilgi veren kaynak;Atlas|Haritalar içeren kitap;Sözlük|Sözcüklerin anlamlarını açıklayan kaynak;Katalog|Bir koleksiyonun düzenli listesi;Kısaltma|Bir sözcüğün kısa yazılışı;Takvim|Gün ve ayları düzenleyen zaman çizelgesi''')

# Historical dates: civic, scientific and cultural milestones.
group('tarih','{a} hangi yıl gerçekleşmiştir?','{b} yılında hangi olay gerçekleşmiştir?','{a}, {b} yılında gerçekleşmiştir.', '''
İstanbul Üniversitesi’nin kuruluşuna temel olan Üniversite Reformu|1933;Türk Dil Kurumunun kuruluşu|1932;Türk Tarih Kurumunun kuruluşu|1931;Kadınlara milletvekili seçme ve seçilme hakkı verilmesi|1934;Ankara’nın başkent ilan edilmesi|1923;İstiklâl Marşı’nın kabulü|1921;Kabotaj Kanunu’nun uygulanmaya başlaması|1926;Halifeliğin kaldırılması|1924;Türkiye’de ilk çok partili genel seçim|1946;Kadınlara belediye seçimlerinde seçme ve seçilme hakkı verilmesi|1930''')
group('tarih','{a} hangi yıl gerçekleşmiştir?','{b} yılı hangi tarihsel gelişmeyle eşleşir?','{a}, {b} yılına tarihlenir.', '''
Martin Luther’in 95 Tez’ini yayımlaması|1517;James Cook’un Avustralya’nın doğu kıyılarına ulaşması|1770;Napolyon’un imparator ilan edilmesi|1804;Belçika’nın bağımsızlığını ilan etmesi|1830;İtalya Krallığı’nın ilanı|1861;Alman İmparatorluğu’nun kuruluşu|1871;Norveç’in İsveç ile birliğinin sona ermesi|1905;Birleşmiş Milletler’in kuruluşu|1945;Avrupa Ekonomik Topluluğu’nu kuran Roma Antlaşmalarının imzalanması|1957;Portekiz’de Karanfil Devrimi|1974''')
group('tarih','{a} hangi yılda olmuştur?','{b} tarihinde gerçekleşen gelişme hangisidir?','{a}, {b} yılında gerçekleşmiştir.', '''
İlk Nobel Ödüllerinin verilmesi|1901;Wright kardeşlerin motorlu uçuşu|1903;Einstein’ın özel görelilik makalesinin yayımlanması|1905;Yuri Gagarin’in uzaya çıkması|1961;Valentina Tereşkova’nın uzaya çıkması|1963;Voyager 1’in fırlatılması|1977;Hubble Uzay Teleskobu’nun fırlatılması|1990;Dünya çapında ağın (WWW) halka açılması|1991;İlk Uluslararası Uzay İstasyonu modülünün fırlatılması|1998;James Webb Uzay Teleskobu’nun fırlatılması|2021''')
group('tarih','{a} hangi uygarlıkla ilişkilidir?','{b} uygarlığıyla ilişkilendirilen örnek hangisidir?','{a}, {b} ile ilişkilidir.', '''
Çivi yazısının erken örnekleri|Sümerler;Gize piramitleri|Eski Mısır;Knossos Sarayı|Minos uygarlığı;Hammurabi Kanunları|Babiller;Persepolis|Ahameniş Persleri;Machu Picchu|İnkalar;Chichén Itzá|Mayalar;Pantheon (Roma)|Antik Roma;Partenon|Antik Yunan;Terrakotta Ordusu|Qin Hanedanı''')
group('tarih','{a} tarihî kişi hangi devlet veya siyasi yapıyla ilişkilidir?','{b} ile ilişkilendirilen tarihî kişi hangisidir?','{a}, {b} tarihiyle ilişkilidir.', '''
Cengiz Han|Moğol İmparatorluğu;Augustus|Roma İmparatorluğu;Şarlman|Karolenj İmparatorluğu;Süleyman Şah (Kutalmışoğlu)|Anadolu Selçuklu Devleti;Osman Gazi|Osmanlı Devleti;Akbar Şah|Babür İmparatorluğu;Büyük Kiros|Ahameniş İmparatorluğu;Tokugawa Ieyasu|Tokugawa Şogunluğu;Mansa Musa|Mali İmparatorluğu;Pachacuti|İnka İmparatorluğu''')

# Ninety capitals not present in the first bank.
group('cografya','{a} ülkesinin resmî başkenti hangisidir?','{b} hangi ülkenin başkentidir?','{b}, {a} ülkesinin başkentidir.', '''
Arnavutluk|Tiran;Andorra|Andorra la Vella;Avusturya|Viyana;Belçika|Brüksel;Bosna-Hersek|Saraybosna;Bulgaristan|Sofya;Çekya|Prag;Danimarka|Kopenhag;Estonya|Tallinn;Finlandiya|Helsinki;Hırvatistan|Zagreb;Hollanda|Amsterdam;İrlanda|Dublin;İsveç|Stockholm;Rusya|Moskova;İzlanda|Reykjavik;Kosova|Priştine;Letonya|Riga;Lihtenştayn|Vaduz;Litvanya|Vilnius;Lüksemburg|Lüksemburg;Macaristan|Budapeşte;Malta|Valletta;Moldova|Kişinev;Karadağ|Podgoritsa;Kuzey Makedonya|Üsküp;Polonya|Varşova;Romanya|Bükreş;Sırbistan|Belgrad;Slovakya|Bratislava;Slovenya|Ljubljana;Ukrayna|Kiev;Belarus|Minsk;Gürcistan|Tiflis;Ermenistan|Erivan;Azerbaycan|Bakü;Kazakistan|Astana;Kırgızistan|Bişkek;Özbekistan|Taşkent;Tacikistan|Duşanbe;Türkmenistan|Aşkabat;Moğolistan|Ulan Batur;Çin|Pekin;Güney Kore|Seul;Kuzey Kore|Pyongyang;Vietnam|Hanoi;Tayland|Bangkok;Laos|Vientiane;Kamboçya|Phnom Penh;Filipinler|Manila;Singapur|Singapur;Brunei|Bandar Seri Begawan;Malezya|Kuala Lumpur;Myanmar|Naypyidaw;Bangladeş|Dakka;Nepal|Katmandu;Bhutan|Thimphu;Pakistan|İslamabad;Hindistan|Yeni Delhi;Afganistan|Kabil;İran|Tahran;Irak|Bağdat;Ürdün|Amman;Lübnan|Beyrut;Suudi Arabistan|Riyad;Katar|Doha;Kuveyt|Kuveyt;Bahreyn|Manama;Umman|Maskat;Birleşik Arap Emirlikleri|Abu Dabi;Mısır|Kahire;Tunus|Tunus;Cezayir|Cezayir;Fas|Rabat;Senegal|Dakar;Gana|Akra;Nijerya|Abuja;Etiyopya|Addis Ababa;Kenya|Nairobi;Uganda|Kampala;Ruanda|Kigali;Tanzanya|Dodoma;Angola|Luanda;Mozambik|Maputo;Zambiya|Lusaka;Zimbabve|Harare;Namibya|Windhoek;Botsvana|Gaborone;Madagaskar|Antananarivo;Gabon|Libreville''')

group('bilim','{a} elementinin sembolü nedir?','{b} sembolü hangi elemente aittir?','{a} elementinin kimyasal sembolü {b} şeklindedir.', '''
Lityum|Li;Berilyum|Be;Bor|B;Flor|F;Neon|Ne;Magnezyum|Mg;Alüminyum|Al;Silisyum|Si;Fosfor|P;Kükürt|S''')
group('bilim','{a} elementinin atom numarası kaçtır?','Atom numarası {b} olan element hangisidir?','{a} elementinin atom numarası {b}; yani atom çekirdeğinde {b} proton bulunur.', '''
Hidrojen|1;Helyum|2;Lityum|3;Berilyum|4;Bor|5;Karbon|6;Azot|7;Oksijen|8;Flor|9;Neon|10;Sodyum|11;Magnezyum|12;Alüminyum|13;Silisyum|14;Fosfor|15;Kükürt|16;Klor|17;Argon|18;Potasyum|19;Kalsiyum|20''')
group('bilim','{a} organının temel görevlerinden biri nedir?','{b} görevini yapan temel organ hangisidir?','{a} organı, {b} işlevinde görev alır.', '''
Kalp|Kanı pompalama;Akciğer|Oksijen ve karbondioksit değişimi;Mide|Besinlerin mekanik ve kimyasal sindirimi;Böbrek|Kanı süzüp idrar oluşturma;Karaciğer|Safra üretme;Pankreas|İnsülin salgılama;İnce bağırsak|Besin maddelerinin büyük bölümünü emme;Dalak|Yaşlanmış alyuvarların temizlenmesi;Deri|Dış ortamdan fiziksel koruma;Beyin|Bilinçli düşünme ve koordinasyon''')
group('bilim','{a} fiziksel büyüklüğü hangi SI birimiyle ifade edilir?','{b} hangi fiziksel büyüklüğün SI birimidir?','{a} büyüklüğünün SI birimi {b}.', '''
Uzunluk|Metre;Kütle|Kilogram;Termodinamik sıcaklık|Kelvin;Madde miktarı|Mol;Işık şiddeti|Kandela;Frekans|Hertz;Elektrik yükü|Coulomb;Elektrik potansiyel farkı|Volt;Elektrik direnci|Ohm;Manyetik akı yoğunluğu|Tesla''')
group('bilim','{a} kavramı hangi tanımla eşleşir?','{b} olayı hangi fizik kavramıdır?','{a}: {b}.', '''
Yansıma|Işığın bir yüzeyden geri dönmesi;Kırılma|Işığın farklı ortamda yön değiştirmesi;Yoğunlaşma|Gazın sıvıya dönüşmesi;Süblimleşme|Katının doğrudan gaza dönüşmesi;Donma|Sıvının katıya dönüşmesi;Buharlaşma|Sıvının gaza dönüşmesi;Erime|Katının sıvıya dönüşmesi;Sürtünme|Temas eden yüzeylerin göreli hareketine karşı koyan etki;Kaldırma kuvveti|Akışkanın cisme yukarı yönde uyguladığı kuvvet;Eylemsizlik|Cismin hareket durumundaki değişime direnme eğilimi''')
group('bilim','{a} bilim insanı hangi çalışma ile tanınır?','{b} çalışmasıyla tanınan bilim insanı hangisidir?','{a}, {b} ile bilim tarihinde tanınır.', '''
Albert Einstein|Görelilik kuramı;Isaac Newton|Evrensel kütleçekim yasası;Marie Curie|Polonyum ve radyum çalışmaları;Charles Darwin|Doğal seçilim kuramı;Gregor Mendel|Kalıtım yasaları;Dmitri Mendeleyev|Periyodik tablonun geliştirilmesi;Alexander Fleming|Penisilinin keşfi;Michael Faraday|Elektromanyetik indüksiyon deneyleri;Johannes Kepler|Gezegen hareket yasaları;Louis Pasteur|Pastörizasyon yöntemi''')

group('sinema','“{a}” filmini yöneten kişi kimdir?','{b} yönetmeninin aşağıdaki filmlerden hangisini yönettiği bilinir?','“{a}” filminin yönetmeni {b}.', '''
E.T. the Extra-Terrestrial|Steven Spielberg;Inception|Christopher Nolan;Alien|Ridley Scott;Terminator 2: Judgment Day|James Cameron;Kill Bill: Vol. 1|Quentin Tarantino;The Social Network|David Fincher;Back to the Future|Robert Zemeckis;The Hobbit: An Unexpected Journey|Peter Jackson;Apocalypse Now|Francis Ford Coppola;Fantastic Mr. Fox|Wes Anderson''')
group('sinema','“{a}” filminin yönetmeni kimdir?','{b} yönetmeninin filmi hangisidir?','“{a}”, {b} tarafından yönetilmiştir.', '''
Vertigo|Alfred Hitchcock;The Shining|Stanley Kubrick;The Great Dictator|Charlie Chaplin;Princess Mononoke|Hayao Miyazaki;Rashomon|Akira Kurosawa;The Shape of Water|Guillermo del Toro;Gravity|Alfonso Cuarón;The Truman Show|Peter Weir;The Pianist|Roman Polanski;Signs|M. Night Shyamalan''')
group('sinema','“{a}” filmindeki başrol karakterini canlandıran oyuncu kimdir?','{b} oyuncusu hangi filmde başroldedir?','{b}, “{a}” filminin başrol oyuncularındandır.', '''
Rocky|Sylvester Stallone;The Mask|Jim Carrey;Cast Away|Tom Hanks;Erin Brockovich|Julia Roberts;Edward Scissorhands|Johnny Depp;Miss Congeniality|Sandra Bullock;The Matrix|Keanu Reeves;Legally Blonde|Reese Witherspoon;Black Swan|Natalie Portman;The Devil Wears Prada|Meryl Streep''')
group('sinema','{a} karakteri hangi film serisiyle tanınır?','{b} film serisinden tanınan karakter hangisidir?','{a}, {b} serisinde yer alan tanınmış karakterdir.', '''
Luke Skywalker|Star Wars;Jack Sparrow|Karayip Korsanları;Hermione Granger|Harry Potter;Katniss Everdeen|Açlık Oyunları;Ethan Hunt|Görevimiz Tehlike;Dominic Toretto|Hızlı ve Öfkeli;Frodo Baggins|Yüzüklerin Efendisi;Eşek (Donkey)|Shrek;Peter Parker|Spider-Man;James Bond|007''')
group('sinema','“{a}” animasyon filminde hangi karakter yer alır?','{b} hangi animasyon filminin karakteridir?','{b}, “{a}” animasyon filminde yer alır.', '''
The Lion King|Simba;Finding Nemo|Dory;Toy Story|Woody;Frozen|Elsa;Kung Fu Panda|Po;Ratatouille|Remy;WALL-E|EVE;Up|Carl Fredricksen;Coco|Miguel Rivera;Inside Out|Joy''')

group('muzik','{a} müzik teriminin anlamı nedir?','{b} anlamındaki müzik terimi hangisidir?','{a}: {b}.', '''
Piano (p)|Hafif sesle çalma;Forte (f)|Güçlü sesle çalma;Crescendo|Ses şiddetini giderek artırma;Decrescendo|Ses şiddetini giderek azaltma;Allegro|Canlı ve hızlı tempo;Adagio|Yavaş tempo;Staccato|Sesleri kesik çalma;Legato|Sesleri birbirine bağlayarak çalma;Presto|Çok hızlı tempo;Ritardando|Tempoyu giderek yavaşlatma''')
group('muzik','{a} enstrümanının karakteristik özelliği nedir?','{b} özelliği hangi enstrümanı tarif eder?','{a}: {b}.', '''
Keman|Yayla çalınan dört telli ince sesli çalgı;Kontrbas|Yaylı orkestranın en büyük ve pes sesli çalgısı;Trombon|Sürgülü bakır üflemeli çalgı;Obua|Çift kamışlı tahta üflemeli çalgı;Klarnet|Tek kamış kullanan silindirik üflemeli çalgı;Arp|Telleri elle çekilen büyük üçgen biçimli çalgı;Timpani|Akort edilebilen kazan davulu;Akordeon|Körükle hava üreten tuşlu çalgı;Flüt|Yan tutularak üflenen kamışsız çalgı;Ksilofon|Tahta ses çubuklarına tokmakla vurulan çalgı''')
group('muzik','“{a}” eserinin bestecisi kimdir?','{b} bestecisinin eserlerinden biri hangisidir?','“{a}”, {b} tarafından bestelenmiştir.', '''
Für Elise|Ludwig van Beethoven;Eine kleine Nachtmusik|Wolfgang Amadeus Mozart;Fındıkkıran|Pyotr İlyiç Çaykovski;Brandenburg Konçertoları|Johann Sebastian Bach;Su Müziği|Georg Friedrich Händel;Impromptu Op. 90|Franz Schubert;Requiem (Verdi)|Giuseppe Verdi;Madama Butterfly|Giacomo Puccini;Polonez Op. 53|Frédéric Chopin;Dört Son Şarkı|Richard Strauss''')
group('muzik','“{a}” albümü hangi sanatçı veya gruba aittir?','{b} sanatçısının/grubunun albümü hangisidir?','“{a}”, {b} tarafından yayımlanan albümdür.', '''
Thriller|Michael Jackson;Abbey Road|The Beatles;The Dark Side of the Moon|Pink Floyd;A Night at the Opera|Queen;Nevermind|Nirvana;21|Adele;Born to Run|Bruce Springsteen;Rumours|Fleetwood Mac;Purple Rain|Prince and the Revolution;Back in Black|AC/DC''')
group('muzik','“{a}” şarkısının tanınmış özgün sanatçısı/grubu kimdir?','{b} ile özdeşleşen şarkı hangisidir?','“{a}”, {b} ile tanınan şarkıdır.', '''
Imagine|John Lennon;Like a Rolling Stone|Bob Dylan;Billie Jean|Michael Jackson;Bohemian Rhapsody|Queen;Hey Jude|The Beatles;Smells Like Teen Spirit|Nirvana;Rolling in the Deep|Adele;Smooth Operator|Sade;Sultans of Swing|Dire Straits;Hotel California|Eagles''')

group('spor','{a} yaz olimpiyatlarına ev sahipliği yapan şehir hangisidir?','{b} şehri hangi yaz olimpiyatlarına ev sahipliği yapmıştır?','{a} Yaz Olimpiyatları {b} şehrinde düzenlendi.', '''
1960|Roma;1964|Tokyo;1968|Meksiko;1972|Münih;1976|Montreal;1980|Moskova;1984|Los Angeles;1988|Seul;1992|Barselona;1996|Atlanta''')
group('spor','{a} yaz olimpiyatları hangi şehirde düzenlendi?','{b} şehri hangi yaz olimpiyatlarıyla eşleşir?','{a} Yaz Olimpiyatları {b} şehrinde düzenlendi.', '''
2000|Sidney;2004|Atina;2008|Pekin;2012|Londra;2016|Rio de Janeiro;2020 (2021’de düzenlendi)|Tokyo;2024|Paris;1904|St. Louis;1912|Stockholm;1952|Helsinki''')
group('spor','{a} hangi spor dalıyla tanınır?','{b} spor dalının ünlü temsilcisi hangisidir?','{a}, {b} dalında tanınan bir sporcudur.', '''
Roger Federer|Tenis;Michael Jordan|Basketbol;Michael Phelps|Yüzme;Usain Bolt|Atletizm;Nadia Comăneci|Cimnastik;Muhammad Ali|Boks;Tiger Woods|Golf;Naim Süleymanoğlu|Halter;Magnus Carlsen|Satranç;Valentino Rossi|Motosiklet yarışı''')
group('spor','{a} spor terimi ne anlama gelir?','{b} tanımına karşılık gelen spor terimi hangisidir?','{a}: {b}.', '''
Hat-trick|Futbolda bir oyuncunun aynı maçta üç gol atması;Triple-double|Basketbolda üç istatistik kategorisinde çift haneli sayıya ulaşma;Eagle|Golfte bir deliği par değerinden iki vuruş azla bitirme;Birdie|Golfte bir deliği par değerinden bir vuruş azla bitirme;Maraton|42 kilometre 195 metre uzunlukta koşu;Tiebreak|Teniste eşitliği bozmak için oynanan özel oyun;Triatlon|Yüzme, bisiklet ve koşudan oluşan yarış;Dekatlon|Atletizmde on branştan oluşan yarış;Steeplechase|Engelli ve su engelli pist koşusu;Pit stop|Motor sporlarında bakım için duraklama''')
group('spor','{a} spor tesisinin bulunduğu şehir hangisidir?','{b} şehrinde yer alan spor tesisi hangisidir?','{a}, {b} şehrinde yer alır.', '''
Wembley Stadyumu|Londra;Maracanã|Rio de Janeiro;San Siro|Milano;Camp Nou|Barselona;Santiago Bernabéu|Madrid;Allianz Arena|Münih;Signal Iduna Park|Dortmund;La Bombonera|Buenos Aires;Old Trafford|Manchester;Stade Vélodrome|Marsilya''')

group('teknoloji','{a} kısaltmasının İngilizce açılımı nedir?','{b} ifadesinin kısaltması nedir?','{a}, {b} ifadesinin kısaltmasıdır.', '''
TCP|Transmission Control Protocol;UDP|User Datagram Protocol;SSH|Secure Shell;DHCP|Dynamic Host Configuration Protocol;MAC|Media Access Control;TLS|Transport Layer Security;HTTPS|Hypertext Transfer Protocol Secure;XML|Extensible Markup Language;JSON|JavaScript Object Notation;PNG|Portable Network Graphics;GIF|Graphics Interchange Format;BMP|Bitmap;HDD|Hard Disk Drive;LCD|Liquid Crystal Display;OLED|Organic Light-Emitting Diode;LED|Light-Emitting Diode;SIM|Subscriber Identity Module;SDK|Software Development Kit;IDE|Integrated Development Environment;DBMS|Database Management System''')
group('teknoloji','{a} programlama dilinin ilk geliştiricilerinden biri olarak kim tanınır?','{b} hangi dilin geliştirilmesinde rol oynamıştır?','{a}, {b} ile ilişkilendirilen programlama dilidir.', '''
Python|Guido van Rossum;Java|James Gosling;C|Dennis Ritchie;C++|Bjarne Stroustrup;JavaScript|Brendan Eich;Ruby|Yukihiro Matsumoto;Pascal|Niklaus Wirth;Lua|Roberto Ierusalimschy;Swift|Chris Lattner;Perl|Larry Wall''')
group('teknoloji','{a} kavramı nedir?','{b} kavramının bilişimdeki karşılığı hangisidir?','{a}: {b}.', '''
Algoritma|Problemi çözmek için sıralı işlemler;Değişken|Değer saklamak için kullanılan isimli alan;Döngü|İşlemleri belirli koşulla tekrarlama;Fonksiyon|Yeniden kullanılabilir işlem bloğu;Derleyici|Kaynak kodu başka yürütülebilir biçime dönüştüren program;Hata ayıklama|Program hatalarını bulup giderme;Sürüm kontrolü|Dosya değişikliklerinin geçmişini izleme;Veritabanı|Yapılandırılmış veri koleksiyonu;Şifreleme|Veriyi anahtar yardımıyla okunamaz biçime dönüştürme;Yedekleme|Verinin geri yüklenebilir kopyasını oluşturma''')
group('teknoloji','{a} teknolojisi hangi işleve sahiptir?','{b} işlevine karşılık gelen teknoloji hangisidir?','{a}: {b}.', '''
Bluetooth|Yakın mesafede kablosuz cihaz bağlantısı;Wi-Fi|Kablosuz yerel ağ bağlantısı;Ethernet|Kablolu yerel ağ bağlantısı;Fiber optik|Işıkla veri iletimi;Barkod|Çizgilerle kodlanmış ürün bilgisi;QR kod|Kare desenli iki boyutlu kod;Dokunmatik ekran|Parmak hareketiyle giriş yapma;Web kamerası|Bilgisayara görüntü aktarma;Tarayıcı (scanner)|Fiziksel belgeyi sayısallaştırma;3D yazıcı|Katmanlar oluşturarak fiziksel nesne üretme''')

group('edebiyat','“{a}” eserinin yazarı kimdir?','{b} tarafından yazılan eser hangisidir?','“{a}”, {b} tarafından yazılmıştır.', '''
Karamazov Kardeşler|Fyodor Dostoyevski;Anna Karenina|Lev Tolstoy;Jane Eyre|Charlotte Brontë;Oliver Twist|Charles Dickens;Tom Sawyer’ın Maceraları|Mark Twain;Beyaz Diş|Jack London;Muhteşem Gatsby|F. Scott Fitzgerald;Yaşlı Adam ve Deniz|Ernest Hemingway;Gazap Üzümleri|John Steinbeck;Moby Dick|Herman Melville''')
group('edebiyat','“{a}” adlı edebî eseri kim yazmıştır?','{b} yazarının eseri hangisidir?','“{a}” eserinin yazarı {b}.', '''
Ve Sonra Hiçbiri Kalmadı|Agatha Christie;Sherlock Holmes: Kızıl Dosya|Arthur Conan Doyle;Dracula|Bram Stoker;Dorian Gray’in Portresi|Oscar Wilde;Gulliver’in Gezileri|Jonathan Swift;Alice Harikalar Diyarında|Lewis Carroll;Peter Pan|J. M. Barrie;Sineklerin Tanrısı|William Golding;Fahrenheit 451|Ray Bradbury;Yabancı|Albert Camus''')
group('edebiyat','“{a}” romanı hangi yazara aittir?','{b} yazarının romanı hangisidir?','“{a}” romanı {b} tarafından yazılmıştır.', '''
Kuyucaklı Yusuf|Sabahattin Ali;Aylak Adam|Yusuf Atılgan;Hakkâri’de Bir Mevsim|Ferit Edgü;Kiralık Konak|Yakup Kadri Karaosmanoğlu;Fatih-Harbiye|Peyami Safa;Aganta Burina Burinata|Halikarnas Balıkçısı;Sinekli Bakkal|Halide Edip Adıvar;Huzur|Ahmet Hamdi Tanpınar;Devlet Ana|Kemal Tahir;Ağrı Dağı Efsanesi|Yaşar Kemal''')
group('edebiyat','“{a}” adlı eser kime aittir?','{b} tarafından kaleme alınan eser hangisidir?','“{a}”, {b} tarafından kaleme alınmıştır.', '''
Hamlet|William Shakespeare;İlyada|Homeros;İlahi Komedya|Dante Alighieri;Faust|Johann Wolfgang von Goethe;Candide|Voltaire;Denemeler|Michel de Montaigne;Savaş Sanatı|Sun Tzu;Devlet|Platon;Poetika|Aristoteles;Prens|Niccolò Machiavelli''')
group('edebiyat','“{a}” eseri hangi yazara aittir?','{b} yazarının kitabı hangisidir?','“{a}”, {b} tarafından yazılmıştır.', '''
Kara Kitap|Orhan Pamuk;Sevgili Arsız Ölüm|Latife Tekin;Puslu Kıtalar Atlası|İhsan Oktay Anar;Matmazel Noraliya’nın Koltuğu|Peyami Safa;Yılanların Öcü|Fakir Baykurt;Canistan|Yusuf Atılgan;Şu Çılgın Türkler|Turgut Özakman;Semaver|Sait Faik Abasıyanık;Hababam Sınıfı|Rıfat Ilgaz;Köprü|Ayşe Kulin''')

group('doga','{a} canlının bilimsel adı hangisidir?','{b} adı hangi canlıya aittir?','{a} türünün bilimsel adı {b}.', '''
Mavi balina|Balaenoptera musculus;Çita|Acinonyx jubatus;Afrika mandası|Syncerus caffer;Afrika savan fili|Loxodonta africana;Su aygırı|Hippopotamus amphibius;Ornitorenk|Ornithorhynchus anatinus;İmparator penguen|Aptenodytes forsteri;Komodo ejderi|Varanus komodoensis;Nil timsahı|Crocodylus niloticus;Yeşil deniz kaplumbağası|Chelonia mydas''')
group('doga','{a} canlı grubunun ayırt edici tanımı nedir?','{b} tanımı hangi canlı grubuna karşılık gelir?','{a}: {b}.', '''
Memeliler|Yavrularını sütle besleyen omurgalılar;Kuşlar|Tüyleri olan omurgalılar;Sürüngenler|Genellikle pullu derili omurgalılar;İki yaşamlılar|Yaşam döngüsü çoğu zaman su ve karayı kapsayan omurgalılar;Balıklar|Solungaçla solunum yapan su omurgalıları;Böcekler|Üç çift bacağı olan eklembacaklılar;Örümceğimsiler|Dört çift bacağı olan eklembacaklılar;Yumuşakçalar|Yumuşak vücutlu omurgasızlar;Halkalı solucanlar|Halkalara bölünmüş gövdeli omurgasızlar;Derisidikenliler|Denizyıldızlarının dahil olduğu deniz omurgasızları''')
group('doga','{a} ekosistem kavramı ne demektir?','{b} tanımına karşılık gelen ekoloji kavramı hangisidir?','{a}: {b}.', '''
Habitat|Bir canlının doğal yaşam alanı;Popülasyon|Aynı türün belirli alandaki bireyleri;Komünite|Bir alandaki farklı türlerin topluluğu;Ekosistem|Canlılar ve cansız çevrenin etkileşim sistemi;Üretici|Kendi organik besinini üretebilen canlı;Ayrıştırıcı|Organik kalıntıları parçalayan canlı;Besin zinciri|Beslenmeyle enerji aktarım sırası;Endemik tür|Doğal yayılışı belirli bölgeyle sınırlı tür;Göç|Canlıların dönemsel yer değiştirmesi;Kamuflaj|Canlının çevresine benzer görünerek gizlenmesi''')
group('doga','{a} bitkisinden genellikle hangi ürün elde edilir?','{b} ürününün kaynağı hangi bitkidir?','{a}, {b} üretiminde kullanılan bitkidir.', '''
Kakao ağacı|Kakao taneleri;Kahve ağacı|Kahve çekirdekleri;Çay bitkisi|Çay yaprakları;Zeytin ağacı|Zeytin ve zeytinyağı;Pamuk bitkisi|Pamuk lifi;Şeker kamışı|Şeker;Keten|Keten lifi;Ayçiçeği|Ayçiçek yağı;Tarçın ağacı|Tarçın kabuğu;Vanilya orkidesi|Vanilya çubuğu''')
group('doga','{a} hayvanın belirgin özelliği hangisidir?','{b} özelliğiyle tanınan hayvan hangisidir?','{a}, {b} özelliğiyle tanınır.', '''
Zürafa|Çok uzun boyun;Ahtapot|Sekiz kol;Kanguru|Yavrunun geliştiği kese;Kirpi|Savunmada kullanılan dikenler;Bukalemun|Renk değiştirme yeteneği;Kunduz|Su yollarında baraj kurma;Yarasalar|Aktif uçabilen memeli olma;Deve kuşu|Uçamayan büyük ve hızlı koşucu kuş;Tukan|Büyük ve renkli gaga;Karınca|İş bölümü yapan koloniler''')

group('sanat','“{a}” tablosunu kim yapmıştır?','{b} ressamının tablosu hangisidir?','“{a}” tablosu {b} tarafından yapılmıştır.', '''
Son Akşam Yemeği|Leonardo da Vinci;Ayçiçekleri (Arles serisi)|Vincent van Gogh;Avignonlu Kızlar|Pablo Picasso;Su Nilüferleri|Claude Monet;Çimenler Üzerinde Öğle Yemeği|Édouard Manet;Kırmızı Atölye|Henri Matisse;İsa’nın Göğe Yükselişi (1958)|Salvador Dalí;İki Frida|Frida Kahlo;Automat|Edward Hopper;Mavi Süvari|Wassily Kandinsky''')
group('sanat','“{a}” adlı resmin sanatçısı kimdir?','{b} sanatçısının eseri hangisidir?','“{a}”, {b} eseridir.', '''
Ders (Anatomi Dersi, Dr. Nicolaes Tulp)|Rembrandt van Rijn;Süt Döken Kadın|Johannes Vermeer;Primavera|Sandro Botticelli;Sistine Madonna|Raffaello Sanzio;Las Hilanderas|Diego Velázquez;Çıplak Maya|Francisco Goya;Vaaz Sonrası Görü|Paul Gauguin;Kâğıt Oynayanlar|Paul Cézanne;Paris’te Yağmurlu Bir Gün|Gustave Caillebotte;Balede bir prova (The Ballet Class)|Edgar Degas''')
group('sanat','“{a}” heykeli kimin eseridir?','{b} heykeltıraşının eseri hangisidir?','“{a}” heykeli {b} tarafından yapılmıştır.', '''
Davut (mermer, Floransa)|Michelangelo;Düşünen Adam|Auguste Rodin;Apollon ve Daphne|Gian Lorenzo Bernini;Perseus ve Medusa’nın Başı (bronz)|Benvenuto Cellini;Küçük Deniz Kızı (Kopenhag heykeli)|Edvard Eriksen;Özgürlük Heykeli|Frédéric Auguste Bartholdi;Mademoiselle Pogany|Constantin Brâncuși;Yürüyen Adam I|Alberto Giacometti;Reclining Figure (1938)|Henry Moore;Psyche’nin Aşk Tanrısı’nın Öpücüğüyle Canlanışı|Antonio Canova''')
group('sanat','{a} sanat akımının temel özelliği hangisidir?','{b} özelliğiyle tanınan sanat akımı hangisidir?','{a}: {b}.', '''
Empresyonizm|Işık ve anlık izlenimlere odaklanma;Kübizm|Nesneleri farklı açılardan geometrik parçalara ayırma;Sürrealizm|Rüya ve bilinçdışı imgeleri öne çıkarma;Pop art|Popüler kültür ve tüketim imgelerini kullanma;Fütürizm|Hız, makine ve hareketi yüceltme;Minimalizm|Biçimi yalın ve az öğeli tutma;Noktacılık|Renkli küçük noktalarla görüntü oluşturma;Fovizm|Yoğun ve doğal olmayan renkler kullanma;Dadaizm|Geleneksel sanat anlayışına karşı absürt yaklaşım;Romantizm|Duygu, hayal gücü ve doğayı vurgulama''')
group('sanat','{a} sanat tekniğinin tanımı nedir?','{b} tekniği hangi sanat terimidir?','{a}: {b}.', '''
Fresk|Yaş sıva üzerine boya uygulama;Mozaik|Küçük taş veya cam parçalarıyla desen oluşturma;Kolaj|Farklı malzemeleri yüzeye yapıştırarak kompozisyon kurma;Ebru|Su yüzeyindeki deseni kâğıda aktarma;Gravür|Bir yüzeye kazıyarak baskı kalıbı oluşturma;Sulu boya|Su ile çözünen saydam pigmentlerle resim;Heykel|Üç boyutlu biçimler oluşturma;Hat sanatı|Güzel yazı düzeni oluşturma;Seramik|Pişirilmiş kil ile nesne oluşturma;Origami|Kâğıt katlayarak biçim oluşturma''')

# 70 province code pairs (01–70). Preserve the remaining provinces for later.
province_names='Adana;Adıyaman;Afyonkarahisar;Ağrı;Amasya;Ankara;Antalya;Artvin;Aydın;Balıkesir;Bilecik;Bingöl;Bitlis;Bolu;Burdur;Bursa;Çanakkale;Çankırı;Çorum;Denizli;Diyarbakır;Edirne;Elazığ;Erzincan;Erzurum;Eskişehir;Gaziantep;Giresun;Gümüşhane;Hakkâri;Hatay;Isparta;Mersin;İstanbul;İzmir;Kars;Kastamonu;Kayseri;Kırklareli;Kırşehir;Kocaeli;Konya;Kütahya;Malatya;Manisa;Kahramanmaraş;Mardin;Muğla;Muş;Nevşehir;Niğde;Ordu;Rize;Sakarya;Samsun;Siirt;Sinop;Sivas;Tekirdağ;Tokat;Trabzon;Tunceli;Şanlıurfa;Uşak;Van;Yozgat;Zonguldak;Aksaray;Bayburt;Karaman'.split(';')
group('turkiye','{a} ilinin araç plaka kodu nedir?','{b} plaka kodu Türkiye’nin hangi iline aittir?','Türkiye’de {a} ilinin araç plaka kodu {b}.',';'.join(f'{p}|{i:02d}' for i,p in enumerate(province_names,1)))

assert counts=={'genel':50,'tarih':50,'cografya':90,'bilim':70,'sinema':50,'muzik':50,'spor':50,'teknoloji':50,'edebiyat':50,'doga':50,'sanat':50,'turkiye':70},counts
# The visual bank is generated separately by create_visuals.py; include it
# here so rebuilding the text bank does not require an image library.
visual=json.loads((ROOT/'assets/visual_questions.json').read_text())
bank+=visual
assert len(bank)==2000,len(bank)
assert len({q['id'] for q in bank})==2000
(ROOT/'assets/questions.json').write_text(json.dumps(bank,ensure_ascii=False,indent=2)+'\n')
print('Expanded:',len(bank),'questions;',len(visual),'visual questions;',len({q['factId'] for q in bank}),'fact IDs')
