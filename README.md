# Quizvion – 1.0.8 (telefon ekranı ızgara düzeltmesi)

Android / Flutter • Paket: `com.doglacik.quizvion` • Sürüm: `1.0.8+9` • Android hedefi: API 36.

## Yenilikler
- 1.0.7 cihaz ekranında tek sütuna düşen yarışma, kategori ve rozet kartları normal telefonlarda tekrar iki sütun gösterilir; aynı satırdaki yükseklikler eşit kalır. Yalnızca çok dar veya çok büyük yazı ölçekli ekranlarda tek sütuna geçer.
- Kişisel rekorlarda kategori adı ve yüzde ayrı, sağa hizalı satırlara yerleştirildi.
- Ekranlar, görevler, rozetler, seviye adları, web sitesi ve günlük bildirimlerdeki eski Arena marka ifadeleri kaldırıldı. Günün Yarışması, Karışık Yarışma ve Quizvion Çarkı adları kullanılmaktadır.
- Premium ana kart, eşit yükseklikte uyarlanabilir kart ızgaraları, kompakt profil, hizalı rekor değerleri ve güvenli banner boşluğu.
- Paket kimliği, kayıt ve yedek şemaları, hatırlatma kanalı, reklam ve imzalama ayarları değişmedi.
- Yeni marka: Quizvion – Bilgi Yarışması. BilgiArena paketinden ayrılarak `com.doglacik.quizvion` kimliği kullanılmaktadır. Eski JSON yedekleri doğrudan geri yüklenebilir.
- Özgün Quizvion logosu, Android açılış görseli ve ilk kullanım ekranı.
- Profil > Uygulama ve destek: paylaş, değerlendir, destek e-postası, web sitesi, reklam izinleri, gizlilik ve koşullar. Yasal metinler çevrimdışı okunabilir.
- Önceki 2.000 soru, 12 kategori, oyun modları, ödüller, 7/30 günlük grafikler, yanlışlar, avatar, JSON yedekleme ve hatırlatmalar korunur.
- Varsayılan APK yalnızca demo reklam birimlerini kullanır. UMP izin akışı, gerçek uygulama kimliğiyle isteğe bağlı test edilir. Canlı AAB reklamları UMP izin kontrolü olmadan yüklemez.
- 512×512 mağaza logosu, 1024×500 tanıtım grafiği ve GitHub Pages kaynakları dahil.
- Flutter 3.35.7 / JDK 17 ve API 36; yayın AAB içinde 64 bit ELF yük bölümü hizalaması kontrol edilir.

## 1. Önce test APK
1. Mevcut Quizvion uygulamasında Profil > JSON yedek oluştur ile İndirilenler klasörüne yedek alın.
2. ZIP içeriğini mevcut Quizvion GitHub deposuna yükleyin. Commit: `Quizvion v1.0.8 - Restore responsive two-column grids`.
3. Gizli `.github/workflows/android.yml` içeriğini 1.0.8 yapılandırmasıyla değiştirin. Commit: `Configure Quizvion v1.0.8 Android APK and signed AAB workflow`.
4. Actions > Quizvion Android > en son başarılı çalışma > `Quizvion-v1.0.8-test` dosyasını indirin.
5. Önceki sürümle aynı paket kimliği ve imza kullanıldığında üzerine güncelleme yapılabilir. İmza eşleşmezse uygulamayı silmeden önce JSON yedeğini doğrulayın. Yedek uyumluluğu korunur.
6. Test APK her zaman test birimleri kullanır; gerçek reklamlara geliştirici olarak tıklamayın.

## 2. GitHub Pages
GitHub > Settings > Pages > Deploy from a branch > main > /docs > Save.
- Ana sayfa: https://doglacik.github.io/Quizvion/
- Gizlilik: https://doglacik.github.io/Quizvion/privacy.html
- Koşullar: https://doglacik.github.io/Quizvion/terms.html
Yayınlamadan önce geliştirici adı, e-posta, veri işleme ve saklama açıklamalarını doğrulayın. Gizlilik ve kullanım koşulları teknik taslaktır; uygulamaya özel hukuki değerlendirme ve doğru mağaza beyanları geliştiricinin sorumluluğundadır. Mağaza bağlantısı henüz etkin olmayabilir. AdMob app-ads.txt için geliştirici web sitesinin kök alanını ve AdMob'un verdiği gerçek yayıncı satırını ayrıca doğrulayın; sahte yayıncı ID eklenmemiştir.

## 3. Kalıcı imzalama (bir defalık)
Anahtarı depoya veya sohbete yüklemeyin. JDK 17 ve keytool bulunan Windows bilgisayarda `scripts/create_signing_key.ps1` betiğini çalıştırın. Önceden bu proje için oluşturduğunuz özel anahtar varsa yeniden kullanabilirsiniz. Yeni anahtar gerekirse yalnızca kendi bilgisayarınızda üretin. Önceki BILGIARENA_ isimli secret’lar varsa yeni QUIZVION_ adlarıyla yeniden tanımlayın; parola ve anahtar bilgilerini depoya eklemeyin.
https://github.com/Doglacik/Quizvion/settings/secrets/actions > Repository secrets > New repository secret
- QUIZVION_KEYSTORE_BASE64: yerel özel Base64 anahtar dosyasındaki metin
- QUIZVION_STORE_PASSWORD: depo parolası
- QUIZVION_KEY_ALIAS: quizvion (betikteki varsayılan alias)
- QUIZVION_KEY_PASSWORD: PKCS12 anahtarı için depo parolasıyla aynı
Anahtar ve şifreyi güvenle saklayın. Dördü varsa APK kalıcı anahtarla imzalanır; önceki debug imzasından geçişte bir defalık temiz kurulum gerekebilir. Hiçbiri yoksa APK eski debug cache ile üretilir; eksik secret varsa işlem durur. Play App Signing dağıtım anahtarı ve yükleme anahtarı ayrı kavramlardır; mağazadan indirilen APK ile yerel test APK'sı farklı imzaya sahip olabilir.

## 4. AdMob ve gerçek izin testi
AdMob hesabında com.doglacik.quizvion için Android uygulaması ve üç reklam birimi (banner, geçiş, ödüllü) oluşturun. Gizlilik ve mesajlaşma kısmında gerekli mesajları yapılandırın. GitHub Settings > Secrets and variables > Actions > Variables alanına dört repo değişkenini ekleyin:
- QUIZVION_ADMOB_APP_ID: ca-app-pub-…~…
- QUIZVION_ADMOB_BANNER_ID: ca-app-pub-…/…
- QUIZVION_ADMOB_INTERSTITIAL_ID: ca-app-pub-…/…
- QUIZVION_ADMOB_REWARDED_ID: ca-app-pub-…/…
ID'ler aynı gerçek yayıncıya ait olmalıdır. Gizli keystore şifrelerinden farklı olarak reklam ID'leri uygulamada açıkça bulunur.
Actions > Quizvion Android > Run workflow > consent_test seçin, build_aab kapalı kalsın. Bu APK gerçek uygulama kimliği ve UMP kullanır; birim kimlikleri Google test birimleridir. Gerekli izin ekranının gösterilmesi bölge ve AdMob mesaj yapılandırmasına bağlıdır. İzin denetimi başarısızsa reklamlar yüklenmez, yarışmalar devam eder. Android cihaz ve AdMob mesaj yapılandırması üzerinde doğrulayın.

## 5. Yayın AAB
Testler, gerçek AdMob ID ve UMP mesaj yapılandırması, dört imza secret'ı ve gizlilik sayfası tamamlandığında Actions > Quizvion Android > Run workflow > build_aab seçip çalıştırın. `Quizvion-v1.0.8-release` artifact içindeki .aab dosyası gerçek reklam birimleriyle ve özel yükleme anahtarıyla imzalanır. APK artifact'ı her durumda test reklamı kullanır. Canlı derlemenin mağaza kabulü, hedef kitle, veri güvenliği, SDK ve 16 KB uyumluluğu Play Console'da kontrol edilmelidir.

## 6. Test
- İlk açılışta logo ve karşılama, ikinci açılışta ana ekran.
- 1.0.7 üzerine güncellemede verilerin korunması, eski BilgiArena ve Quizvion JSON yedeğinin aktarılması; 2.000 soru ve eski modlar.
- Açık/koyu temada eşit kartlar, kompakt profil, rekor hizalaması, banner boşluğu; görevler, rozetler ve hatırlatma bildiriminde yeni adlar.
- Paylaşım, destek, politika, koşullar, çevrimdışı metin, bağlantı kopyalama. Play değerlendirme bağlantısı sadece yayın sürümünde açılır.
- Test reklamı modunun görünmesi, kayıtlar ve bildirim.
- Ayrı consent_test APK ile UMP ve izin yokken çevrimdışı oyun.
- Aynı kalıcı imzayla sonraki APK güncellemesi; signed AAB Play Console kontrolü.

Resmî referanslar: https://developers.google.com/admob/flutter/privacy ; https://developers.google.com/admob/android/privacy/play-data-disclosure ; https://support.google.com/googleplay/android-developer/answer/11926878 ; https://support.google.com/googleplay/android-developer/answer/9859455 .
Bu ortamda Flutter/Android SDK yoktur. Yapısal kontroller yerelde, derleme ve cihaz testleri GitHub Actions/telefonda yapılmalıdır. Canlı reklam ID'leri veya özel imza anahtarı pakete dahil değildir.
