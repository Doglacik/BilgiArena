# BilgiArena – 1.0.3 (test)

Android / Flutter • Paket: `com.bilgiarena.app` • Sürüm: `1.0.3+4`

## 1.0.3 yenilikleri

- 2.000 soruluk yerel havuz: 1.960 metin + 40 görsel soru, 1.080 ayrı bilgi kimliği.
- Orijinal 600 soru, cevapları ve kimlikleri korunur. Yeni 1.360 metin sorusu, 680 bilgi çiftinin iki farklı sorgu yönünden oluşturulmuştur; bir turda aynı bilgi kimliği tekrarlanmaz.
- Görseli Tahmin Et: 32 ülke bayrağı ve 8 geometrik şekilden 10 görsel soru. Görseller özgün eğitim çizimleridir; bayraklar 3:2 ölçüye uyarlanmıştır.
- Bilgi Zinciri: 20 soru, yanlış cevapta zincir sıfırlanır; en uzun zincir kaydedilir ve her adımı 5 ek XP verir.
- İstatistikler > Yanlışlarım: bu sürümde yanlış cevaplanan sorular kaydedilir. En çok 10 soru tekrar çözülür; doğru cevaplanan soru listeden çıkar.
- Kategori kartları gerçek metin soru sayılarını gösterir. Görsel sorular klasik veya süreli metin modlarına karışmaz; cevap incelemede görseller gösterilir.
- Genişletilen soru havuzunda cümle biçiminde açıklamalar yer alır.
- 1.0.2'deki görevler, Günlük Arena, hediye, çark, 30 rozet, seri koruma, reklamlar ve JSON yedek sistemi korunur. Yeni rekorlar ve yanlış soru listesi de yedeğe dahil edilir.

## GitHub güncellemesi
1. Önce mevcut 1.0.2 uygulamasında Profil > JSON yedek oluştur ile kayıtlarını uygulama dışındaki İndirilenler klasörüne kaydet.
2. ZIP içeriğini mevcut GitHub BilgiArena deposunun köküne yükle.
3. Commit: `BilgiArena v1.0.3 - Expanded questions and visual modes`.
4. Gizli `.github/workflows/android.yml` dosyasını ZIP'teki yeni içerikle güncelle.
5. Actions > BilgiArena test APK > son başarılı çalışmada `BilgiArena-v1.0.3-test` Artifact'ını indir.
6. Eski uygulamayı kaldırmadan yüklemeyi dene. İmza uyuşmazlığı varsa yedeğin elinde olduğundan emin ol; gerekirse temiz kurulum sonrası Profil > Yedeği geri yükle.
7. Debug imza cache anahtarı değiştirilmedi, ancak önbellek silinebilir. Kalıcı üretim imzası ayrıca özel anahtar ve GitHub Secrets ile kurulmalıdır.

## Test listesi
- [ ] 1.0.3 sürümü, mevcut XP/jeton/ödüller ve kayıtlar korunuyor veya yedekten dönüyor.
- [ ] Yarış ekranında 2.000 toplam soru, 40 görsel ve kategori sayıları görünüyor.
- [ ] Görsel modda bayrak ve şekil seçenekleri, görseller ve sonuç inceleme çalışıyor.
- [ ] Görsel soru değiştirme jokeri başka görsel getiriyor.
- [ ] Bilgi Zinciri 20 soru, doğru zincir artıyor, yanlışta sıfırlanıyor ve en uzun zincir rekoru kaydediliyor.
- [ ] Yanlış cevaplanan sorular İstatistikler > Yanlışlarım bölümünde görünüyor ve doğru çözülünce kaldırılıyor.
- [ ] Günlük Arena, görevler, rozetler, hediye, çark ve önceki reklamlar çalışıyor.
- [ ] JSON yedek yeni kayıtları da koruyor.

Soru yapısı, seçenek/cevap indeksleri, 40 PNG varlığı, ZIP yapısı ve orijinal 600 sorunun korunması doğrulandı. Yeni bilgi içerikleri bağımsız editoryal doğrulamadan geçmemiştir. Zorluk dağılımı başlangıç tahminidir. Bu ortamda Flutter SDK bulunmadığı için Dart/Flutter testleri ve APK derleme GitHub Actions üzerinde çalıştırılmalıdır. Görsel ve soru üreten Python betikleri kaynak olarak eklendi; hazır varlıklar pakette bulunduğundan derleme sırasında Pillow gerekmez. Yalnızca test reklam kimlikleri kullanılır, uygulama yayına hazır imzalı AAB değildir.
