# BilgiArena – 1.0.0 (test)

Android / Flutter • Paket: `com.bilgiarena.app` • Sürüm: `1.0.0+1`

## Bu sürüm
- Lacivert, mor ve altın renkli özgün ana ekran, açık/koyu tema ve uygulama ikonu.
- 12 kategori, 600 soru (360 farklı bilgi; bazı bilgiler iki yönden sorulur).
- Kolay / Orta / Zor / Karışık. 10 soruluk klasik yarışma; aynı bilgi bir turda tekrarlanmaz.
- Her cevapta doğru/yanlış geri bildirimi, sonuç ekranı ve tüm cevapların incelenmesi.
- XP, jeton, seviye, doğruluk, kişisel rekor ve kategori bazında performans.
- SharedPreferences ile cihaz içi kalıcı kayıt. Yarışmalar internet olmadan oynanabilir.
- AdMob yalnızca Google test kimlikleri: ana menünün hemen üstünde banner, tamamlanan her üçüncü yarışmadan dönüşte geçiş reklamı (hazırsa), sonuç ekranında isteğe bağlı jetonu ikiye katlayan ödüllü reklam.
- Ağ yoksa reklam gösterilmeyebilir; oyun çalışmaya devam eder.

## GitHub'dan test APK oluşturma

1. GitHub'da yeni bir **BilgiArena** deposu oluştur (boş repo yeterli).
2. ZIP dosyasını çıkar. İçeriğindeki `pubspec.yaml`, `assets`, `lib`, `test`, `scripts`, **.github** ve diğer dosyaların tamamını repo köküne yükle. ZIP dosyasının kendisini yükleme. Özellikle `.github/workflows/android.yml` dosyasını atlama.
3. Actions sekmesinde **BilgiArena test APK** iş akışını seç. Otomatik tetiklenmediyse **Run workflow** ile başlat.
4. Başarılı iş akışının en altındaki Artifacts bölümünde **BilgiArena-v1.0.0-test** dosyasını indir.
5. Artifacts ZIP'ini çıkar ve içindeki `BilgiArena-v1.0.0-test.apk` dosyasını telefonuna yükle.

İş akışı Flutter 3.29.3 ve Java 17 ile Android Gradle projesini geçici bir klasörde oluşturur, paket adını, test AdMob uygulama kimliğini ve ikonu ayarlar; ardından analiz, test ve debug APK derlemesini yapar.

## Bilgisayarda çalıştırma (Flutter 3.29.3 + Android SDK + JDK 17)
Linux/macOS/Git Bash ortamı:
```sh
python3 scripts/validate_questions.py
bash scripts/bootstrap_android.sh
flutter pub get
flutter analyze
flutter test
flutter run
# veya:
flutter build apk --debug
```
APK: `build/app/outputs/flutter-apk/app-debug.apk`.

## Test kontrol listesi
- [ ] Kurulum, ana ekran ve tüm alt menüler
- [ ] 12 kategori, zorluk seçimleri, karışık klasik yarışma
- [ ] 10 cevap, doğru/yanlış göstergesi, sonuç ve cevap inceleme
- [ ] Kazanılan XP/jeton, istatistik, seviye ve rekor
- [ ] Uygulamayı kapat/aç: kayıt ve tema korunuyor
- [ ] İnternet kapalıyken soru çözme
- [ ] İnternet açıkken test banner; alt menünün hemen üstü
- [ ] 3 yarışmadan sonra, reklam hazırsa, test geçiş reklamı
- [ ] İsteğe bağlı ödüllü reklam tamamen izlenince yalnızca bir kere ek jeton
- [ ] Küçük ekranda ve büyük yazı ölçeğinde metinlerin okunabilirliği

## Önemli notlar
Bu ilk sürümün kaynak kodu ve soru bankası hazırlandı. Soru bankası yapısal doğrulamadan geçti; soruların bağımsız editoryal doğrulaması ve fiziksel cihaz testi yapılmadı. Zorluk dağılımı başlangıçta tahminidir ve güncellenebilir. Bu çalışma ortamında Flutter SDK bulunmadığından gerçek derleme, Dart analiz ve Flutter testlerinin çalıştırılması ilk GitHub Actions koşusuna bırakılmıştır.
 
Bu bir yayın paketi değildir: APK debug imzalıdır ve AdMob yalnızca test kimlikleri kullanır. Google Play yayını için üretim imzası, AAB, gizlilik politikası, Veri Güvenliği beyanları, gerçek reklam kimlikleri ve gerekli rıza/izin yönetimi ayrıca ayarlanmalıdır. Diğer oyun modları, günlük görevler/jokerler ve çevrimiçi özellikler sonraki sürümlerde eklenir.
