# BilgiArena – 1.0.2 (test)
Android / Flutter • Paket: `com.bilgiarena.app` • Sürüm: `1.0.2+3`

## 1.0.2 yenilikleri
- Günlük Arena: yerel tarihe bağlı 10 benzersiz bilgi, bir günde yalnızca bir tamamlanma, +50 XP ve +25 jeton ek ödül; adil günlük yarışma için joker kapalı.
- Üç günlük ve üç haftalık görev; ilerleme ve tek seferlik ödül toplama. Haftalar pazartesi başlar.
- 30 başarı rozeti: oyun, doğru cevaplar, seviyeler, mod rekorları, seri, günlük yarışma, çark ve görevler.
- 7 günlük hediye takvimi: her gün bir hediye, yedinci hediyeden sonra yeni döngü; ödüllü reklamla günün hediyesini ikiye katlama.
- Görsel Arena ödül çarkı: günde bir ücretsiz çevirme, ardından bir isteğe bağlı ödüllü reklam hakkı. Kazançlar sadece uygulama içi jetondur.
- Günlük giriş serisi, en uzun seri, 100 jetonla tek günlük kaçırmayı karşılayan seri koruma.
- Geliştirilmiş seviye unvanları; önceki XP eşiği değişmez.
- Android sistem dosya seçicisinden JSON yedek oluşturma ve onayla geri yükleme; mevcut XP, jeton, tema, rekor, istatistik, görev, rozet, hediye ve çark durumunu içerir. Rozetler kayıtlı ilerlemeden tekrar hesaplanır.
- Önceki beş oyun modu, 600 soru, banner konumu ve test reklamları korunur.

## GitHub güncelleme
1. ZIP'i çıkar, tüm içeriği mevcut BilgiArena GitHub deposunun köküne yükle.
2. GitHub dosya yüklemesi gizli klasörü atlayabilir: `.github/workflows/android.yml` dosyasını ZIP'teki yeni içerikle güncelle.
3. Commit: `BilgiArena v1.0.2 - Daily rewards and JSON backup`.
4. Actions -> BilgiArena test APK -> başarılı son çalışmada `BilgiArena-v1.0.2-test` Artifact'ını indir.
5. Yeni APK'yı eskisini kaldırmadan yüklemeyi dene. 1.0.1'deki debug key cache anahtarı aynen tutuldu; önbellek silinmişse imza uyuşmazlığı olabilir. Eski uygulamayı hemen kaldırma.

## JSON yedekleme
Profil > JSON yedek oluştur. Android dosya seçicisinden İndirilenler veya başka bir klasör seçip JSON dosyasını kaydet. Uygulamayı kaldırmadan önce yedeği telefonun uygulama dışı bir klasöründe sakla. Profil > Yedeği geri yükle, JSON dosyasını seç ve gösterilen verileri kontrol ettikten sonra onayla. Geçersiz dosya geri yüklenmez; onay verilmeden mevcut veriler değişmez. Bu özellik 1.0.2'den itibaren kullanılabilir; 1.0.1'de dışa aktarım yoktur.

## Test
- [ ] Sürüm 1.0.2, mevcut 1.0.1 verileri korunuyor.
- [ ] Günlük Arena 10 soru, ek ödül, aynı gün ikinci tamamlanma engeli.
- [ ] Günlük ve haftalık görev ilerlemesi, görev ödülü ve tekrar engeli.
- [ ] 30 rozet ve kazanılan rozetler.
- [ ] Günlük hediye, takvim ve reklam bonusu.
- [ ] Ücretsiz çark, ödüllü ekstra çark, ödül ve tekrar engeli.
- [ ] Seri ve seri koruma.
- [ ] JSON yedek kaydet, geri yükle, geçersiz dosyayı reddet.
- [ ] Önceki oyun modları ve reklamlar çalışıyor.

Soru bankası ve ZIP yapısı yerel olarak doğrulandı. Flutter SDK ortamda bulunmadığından Dart/Flutter testleri ve Android derlemesi GitHub Actions'ta çalışacaktır. JSON dosya seçicisinin gerçek Android cihazda denenmesi gerekir. Yerel tarih ve yerel veri ile çalışır; sunucu doğrulaması, gerçek para ödülü, çevrimiçi yarışma ve üretim reklamları yoktur.
