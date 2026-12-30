# BilgiArena – 1.0.4 (test)

Android / Flutter • Paket: `com.bilgiarena.app` • Sürüm: `1.0.4+5`

## Yenilikler
- Ana ekran ve Yarış ekranının üstünde 2.000 toplam soru (1.960 metin + 40 görsel).
- İstatistik > Yanlışlarım: yalnızca geçmişte yanlış cevaplanan soru kimliklerinin listesi, kalan soru sayısı, 10 soruya kadar tekrar. Başarılı tekrar o soru kimliğini kaldırır. Aynı bilginin farklı soru varyantları ayrı kayıt olabilir.
- Sonuç > Cevapları ve açıklamaları incele: Tümü / Doğrular / Yanlışlar filtreleri. Tekrar sonucu kaç sorunun listeden çıkarıldığı gösterilir.
- 7/30 günlük yarışma grafiği, dönemsel doğru/cevaplanan, yarışma XP'si ve kategori yüzdeleri. Tarihli geçmiş 1.0.4 ile tutulmaya başlar; eski toplam kayıtlar korunur.
- 8 avatar, kişisel rekorlar; avatar ve tarihli kayıtlar JSON yedeğine eklenir.
- Profil > günlük yarışma hatırlatması, saat seçimi, Android bildirim izni ve test bildirimi. Alarm dakikası yaklaşık; pil optimizasyonu veya zorla durdurma geciktirebilir/engelleyebilir. Cihazdaki bildirim ayarı JSON'a dahil değildir.
- Önceki oyun modları, 30 rozet, hediyeler, görevler, çark, yedek ve test reklamları korunur.

## GitHub güncellemesi
1. Önce 1.0.3 uygulamasında Profil > JSON yedek oluştur ile kayıtları uygulama dışındaki İndirilenler klasörüne kaydet.
2. ZIP içeriğini mevcut GitHub BilgiArena deposunun köküne yükle (gizli .github hariç).
3. Commit: `BilgiArena v1.0.4 - Review, analytics and profile improvements`.
4. Gizli `.github/workflows/android.yml` dosyasını ZIP'teki yeni içerikle güncelle. Commit: `Configure v1.0.4 APK workflow and persistent signing`.
5. İmzalama kurulumunu aşağıdaki gibi tamamla. Secrets yoksa test derlemesi eski debug cache ile devam eder.
6. Actions > son başarılı çalışma > `BilgiArena-v1.0.4-test` Artifact'ını indir. İlk kalıcı imzalı derleme mevcut debug APK'dan farklı imzalı olabileceği için bir kez yeniden kurulum gerekebilir. Yedek geri yüklenebilir. Aynı anahtar ve paket adı korunduğunda sonraki sürümler güncelleme olarak yüklenebilir.

## Kalıcı APK imzası (bir defalık)
Anahtar ve şifreler sana ait olmalıdır; burada gerçek anahtar veya şifre yoktur. Windows'ta JDK 17 ve keytool varsa `scripts/create_signing_key.ps1` betiğini PowerShell ile çalıştır veya aşağıdaki komutla kendi anahtarını üret. Güçlü bir parola belirle. PKCS12 ile anahtar parolası ve depo parolası aynıdır. Oluşan özel klasörü güvenli yedekle, anahtarı yeniden oluşturma. Betiği GitHub Actions'ta çalıştırma.

GitHub: https://github.com/Doglacik/BilgiArena/settings/secrets/actions
Repository secrets > New repository secret:
- BILGIARENA_KEYSTORE_BASE64: özel klasördeki bilgiarena-keystore-base64.txt dosyasının tüm metni
- BILGIARENA_STORE_PASSWORD: keytool sırasında belirlediğin depo parolası
- BILGIARENA_KEY_ALIAS: bilgiarena
- BILGIARENA_KEY_PASSWORD: aynı parola (PKCS12 için)
Anahtar ve Base64 dosyasını depoya, sohbetlere veya herkese açık bir alana yükleme. Dört secret da varsa workflow özel anahtar ile release APK oluşturur. Eksik secret varsa bilinçli olarak hata verir. Hiç secret yoksa eski debug imzası ile test APK oluşturur. Her iki yapıda reklamlar test reklamıdır. Google Play yayın imzalama süreci ayrıca yapılandırılmalıdır.

## Test listesi
- [ ] Sürüm, 2.000 toplam soru ve eski kayıtlar.
- [ ] Yanlışlarım listesinde yalnızca yanlışlar, doğru tekrar sonrası kalan sayı azalıyor.
- [ ] Sonuç filtreleri.
- [ ] Günlük yarışma sonrası 7/30 gün grafiği ve dönemsel değerler.
- [ ] Avatar seçimi ve yeniden açılışta korunması.
- [ ] Hatırlatma izni, saat seçimi, test bildirimi, günlük hatırlatma ve kapatma.
- [ ] JSON yedek/geri yükleme (avatar, geçmiş, yanlışlar, önceki kayıtlar).
- [ ] Önceki oyun modları, görevler, ödüller ve reklamlar.
- [ ] Kalıcı imzalı APK ilk kurulumu ve sonraki sürümde üstüne güncelleme.

Flutter SDK yerelde olmadığından derleme, Flutter testleri, gerçek cihaz bildirimleri ve kalıcı imzalı APK'nın cihazda güncellenmesi CI/telefon üzerinde doğrulanmalıdır. Soru bankası önceki sürümle aynıdır.
