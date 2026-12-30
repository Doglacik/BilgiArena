# BilgiArena – 1.0.1 (test)
Android / Flutter • Paket: `com.bilgiarena.app` • Sürüm: `1.0.1+2`

## 1.0.1 yenilikleri
- **Klasik:** 10 soru, 12 kategori, kolay/orta/zor/karışık.
- **Hızlı Yarışma:** 60 saniye, en çok 60 benzersiz bilgi; isteğe bağlı ödüllü reklamla bir kez +15 saniye. Süre, aktif oyun ekranında işler; reklam ve çıkış onayında durur.
- **Hayatta Kal:** 3 can, yanlış cevapta bir can azalır, en çok 100 soru. Bir defa ödüllü reklamla +1 can; sıfır canda da kullanılabilir.
- **Milyoner:** 5 kolay + 5 orta + 5 zor soru; ilk yanlış cevapta sonlanır.
- **Doğru/Yanlış:** 10 iki seçenekli soru; sunulan örnek cevabın doğru olup olmadığı belirlenir.
- %50 jokeri (iki yanlış seçeneği kaldırır), soru değiştirme jokeri. Her joker sadece bir defa ve reklam ödülü kazanıldıktan sonra kullanılır. Doğru/Yanlış'ta %50 yoktur. Soru değiştirmede aynı zorlukta kullanılmamış bilgi yoksa aynı kategoride başka zorluk seçilebilir; Milyoner'de seviye korunur.
- Mod bazlı rekorlar; mevcut XP, jeton, klasik rekor, tema, kategori performansı, oyun sayısı korunur.
- Banner alt menünün hemen üstünde; her 3 tamamlanmış tur sonrası hazırsa geçiş reklamı; sonuç ekranı ödüllü jeton artırma. Sadece Google test kimlikleri.
- 600 soruluk önceki yerel soru bankası korunur (360 farklı temel bilgi; bazı bilgiler iki yönlü sorulur). Oyunlar çevrimdışı çalışır, reklamlar bağlantı gerektirir.

## Mevcut GitHub deposunu güncelleme
1. ZIP'i çıkar. İçeriği mevcut BilgiArena deposunun köküne yükle; klasörleri ve dosyaları aynı adlarla güncelle. ZIP'in kendisini yükleme.
2. Gizli `.github/workflows/android.yml` dosyası yükleme ekranında atlanıyorsa, GitHub'da mevcut workflow dosyasını açıp ZIP'teki yeni dosyanın içeriğini yapıştır.
3. Commit: `BilgiArena v1.0.1 - New game modes and jokers`.
4. Actions -> BilgiArena test APK -> başarılı son çalışmanın Artifacts bölümünden `BilgiArena-v1.0.1-test` dosyasını indir. Zip'teki test APK'yı çıkar.
5. Eski uygulamayı kaldırmadan yükseltmeyi dene.

**Debug imzası uyarısı:** Aynı paket adı ve kayıt anahtarı korunmuştur. Ancak 1.0.0 GitHub çalışmasındaki geçici debug imza anahtarı elde değilse Android güncellemeyi reddedebilir. Bu durumda eski uygulamayı VERİLERİNİ KORUMAK İSTİYORSAN kaldırma; hata ekranını paylaş. Yeni workflow gelecekteki debug derlemeleri için anahtarı cache'lemeyi dener (cache silinebilir). Yayın için kalıcı özel imza anahtarı gerekir.

## Yerel derleme
Flutter 3.29.3 ve JDK 17:
```sh
python3 scripts/validate_questions.py
bash scripts/bootstrap_android.sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

## Kontrol
- [ ] 1.0.0 kayıtları ve tema güncelleme sonrasında korunuyor.
- [ ] Klasik yarışma, istatistik ve mevcut reklamlar çalışıyor.
- [ ] Hızlı Yarışma süresi 60 sn, +15 sn reklamı yalnızca bir defa.
- [ ] Hayatta Kal 3 can, yanlışlar can azaltıyor; ekstra can ve sıfır can sonucu çalışıyor.
- [ ] Milyoner 15 soru, seviyeler kademeli, ilk yanlışta bitiyor.
- [ ] Doğru/Yanlış iki seçenek ve doğru puanlama.
- [ ] %50 doğru seçeneği kaldırmıyor; soru değiştirme yeni bilgi sunuyor.
- [ ] Reklam erken kapanırsa joker/bonus verilmiyor.
- [ ] Mod rekorları kapanıp açınca korunuyor.

Soru bankası ve paket yapısı yerel olarak kontrol edilmiştir. Bu ortamda Flutter SDK olmadığından Dart/Flutter testleri ve APK derleme ilk GitHub Actions koşusunda gerçekleştirilecektir. Bu test sürümü üretim AAB'si değildir; gerçek AdMob kimlikleri, gizlilik/izinler ve yayın imzalaması sonraki aşamaya bırakılmıştır.
