# BilgiArena – 1.0.5 (yayın hazırlığı)

Android / Flutter • Paket: `com.bilgiarena.app` • Sürüm: `1.0.5+6` • Android hedefi: API 36.

## Yenilikler
- Özgün BilgiArena logosu, Android açılış görseli ve ilk kullanım ekranı.
- Profil > Uygulama ve destek: paylaş, değerlendir, destek e-postası, web sitesi, reklam izinleri, gizlilik ve koşullar. Yasal metinler çevrimdışı okunabilir.
- Önceki 2.000 soru, 12 kategori, oyun modları, ödüller, 7/30 günlük grafikler, yanlışlar, avatar, JSON yedekleme ve hatırlatmalar korunur.
- Varsayılan APK yalnızca demo reklam birimlerini kullanır. UMP izin akışı, gerçek uygulama kimliğiyle isteğe bağlı test edilir. Canlı AAB reklamları UMP izin kontrolü olmadan yüklemez.
- 512×512 mağaza logosu, 1024×500 tanıtım grafiği ve GitHub Pages kaynakları dahil.
- Flutter 3.35.7 / JDK 17 ve API 36; yayın AAB içinde 64 bit ELF yük bölümü hizalaması kontrol edilir.

## 1. Önce test APK
1. 1.0.4'te Profil > JSON yedek oluştur ile uygulama dışına yedek alın.
2. ZIP içeriğini mevcut GitHub reposunun köküne yükleyin. Commit: `BilgiArena v1.0.5 - Release preparation and privacy`.
3. Gizli `.github/workflows/android.yml` içeriğini yeni dosyayla değiştirin. Commit: `Configure v1.0.5 Android APK and signed AAB workflow`.
4. Actions > BilgiArena Android > son başarılı çalışma > `BilgiArena-v1.0.5-test` dosyasını indirin.
5. Önce eski uygulamanın üzerine yüklemeyi deneyin. İlk imza değişimi nedeniyle gerekirse yedek aldıktan sonra temiz kurulum yapın ve yedeği geri yükleyin.
6. Test APK her zaman test birimleri kullanır; gerçek reklamlara geliştirici olarak tıklamayın.

## 2. GitHub Pages
GitHub > Settings > Pages > Deploy from a branch > main > /docs > Save.
- Ana sayfa: https://doglacik.github.io/BilgiArena/
- Gizlilik: https://doglacik.github.io/BilgiArena/privacy.html
- Koşullar: https://doglacik.github.io/BilgiArena/terms.html
Yayınlamadan önce geliştirici adı, e-posta, veri işleme ve saklama açıklamalarını doğrulayın. Gizlilik ve kullanım koşulları teknik taslaktır; uygulamaya özel hukuki değerlendirme ve doğru mağaza beyanları geliştiricinin sorumluluğundadır. Mağaza bağlantısı henüz etkin olmayabilir. AdMob app-ads.txt için geliştirici web sitesinin kök alanını ve AdMob'un verdiği gerçek yayıncı satırını ayrıca doğrulayın; sahte yayıncı ID eklenmemiştir.

## 3. Kalıcı imzalama (bir defalık)
Anahtarı depoya veya sohbete yüklemeyin. JDK 17 ve keytool bulunan Windows bilgisayarda `scripts/create_signing_key.ps1` betiğini çalıştırın. Önceden BilgiArena için oluşturduğunuz özel anahtar varsa onu yeniden kullanın; yeni anahtar oluşturmayın.
https://github.com/Doglacik/BilgiArena/settings/secrets/actions > Repository secrets > New repository secret
- BILGIARENA_KEYSTORE_BASE64: yerel özel Base64 anahtar dosyasındaki metin
- BILGIARENA_STORE_PASSWORD: depo parolası
- BILGIARENA_KEY_ALIAS: bilgiarena (betikteki varsayılan alias)
- BILGIARENA_KEY_PASSWORD: PKCS12 anahtarı için depo parolasıyla aynı
Anahtar ve şifreyi güvenle saklayın. Dördü varsa APK kalıcı anahtarla imzalanır; önceki debug imzasından geçişte bir defalık temiz kurulum gerekebilir. Hiçbiri yoksa APK eski debug cache ile üretilir; eksik secret varsa işlem durur. Play App Signing dağıtım anahtarı ve yükleme anahtarı ayrı kavramlardır; mağazadan indirilen APK ile yerel test APK'sı farklı imzaya sahip olabilir.

## 4. AdMob ve gerçek izin testi
AdMob hesabında com.bilgiarena.app için Android uygulaması ve üç reklam birimi (banner, geçiş, ödüllü) oluşturun. Gizlilik ve mesajlaşma kısmında gerekli mesajları yapılandırın. GitHub Settings > Secrets and variables > Actions > Variables alanına dört repo değişkenini ekleyin:
- BILGIARENA_ADMOB_APP_ID: ca-app-pub-…~…
- BILGIARENA_ADMOB_BANNER_ID: ca-app-pub-…/…
- BILGIARENA_ADMOB_INTERSTITIAL_ID: ca-app-pub-…/…
- BILGIARENA_ADMOB_REWARDED_ID: ca-app-pub-…/…
ID'ler aynı gerçek yayıncıya ait olmalıdır. Gizli keystore şifrelerinden farklı olarak reklam ID'leri uygulamada açıkça bulunur.
Actions > BilgiArena Android > Run workflow > consent_test seçin, build_aab kapalı kalsın. Bu APK gerçek uygulama kimliği ve UMP kullanır; birim kimlikleri Google test birimleridir. Gerekli izin ekranının gösterilmesi bölge ve AdMob mesaj yapılandırmasına bağlıdır. İzin denetimi başarısızsa reklamlar yüklenmez, yarışmalar devam eder. Android cihaz ve AdMob mesaj yapılandırması üzerinde doğrulayın.

## 5. Yayın AAB
Testler, gerçek AdMob ID ve UMP mesaj yapılandırması, dört imza secret'ı ve gizlilik sayfası tamamlandığında Actions > BilgiArena Android > Run workflow > build_aab seçip çalıştırın. `BilgiArena-v1.0.5-release` artifact içindeki .aab dosyası gerçek reklam birimleriyle ve özel yükleme anahtarıyla imzalanır. APK artifact'ı her durumda test reklamı kullanır. Canlı derlemenin mağaza kabulü, hedef kitle, veri güvenliği, SDK ve 16 KB uyumluluğu Play Console'da kontrol edilmelidir.

## 6. Test
- İlk açılışta logo ve karşılama, ikinci açılışta ana ekran.
- 1.0.5 ve eski kayıtlar; 2.000 soru ve eski modlar.
- Paylaşım, Play bağlantısı, destek, politika, koşullar, çevrimdışı metin, bağlantı kopyalama.
- Test reklamı modunun görünmesi, kayıtlar ve bildirim.
- Ayrı consent_test APK ile UMP ve izin yokken çevrimdışı oyun.
- Aynı kalıcı imzayla sonraki APK güncellemesi; signed AAB Play Console kontrolü.

Resmî referanslar: https://developers.google.com/admob/flutter/privacy ; https://developers.google.com/admob/android/privacy/play-data-disclosure ; https://support.google.com/googleplay/android-developer/answer/11926878 ; https://support.google.com/googleplay/android-developer/answer/9859455 .
Bu ortamda Flutter/Android SDK yoktur. Yapısal kontroller yerelde, derleme ve cihaz testleri GitHub Actions/telefonda yapılmalıdır. Canlı reklam ID'leri veya özel imza anahtarı pakete dahil değildir.
