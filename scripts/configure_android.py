"""Configure generated Android packaging, API 36, branding and ads."""
import os,re
from pathlib import Path
import xml.etree.ElementTree as ET

root_dir = Path(__file__).resolve().parents[1]
manifest = root_dir / 'android/app/src/main/AndroidManifest.xml'
ns = 'http://schemas.android.com/apk/res/android'
attr = lambda name: '{' + ns + '}' + name
ET.register_namespace('android',ns)
tree = ET.parse(manifest)
root = tree.getroot()
app = root.find('application')
assert app is not None
app.set(attr('label'),'Quizvion')
app.set(attr('icon'),'@mipmap/ic_launcher')
app.set(attr('roundIcon'),'@mipmap/ic_launcher')
app_id=os.environ.get('ARENA_ADMOB_APP_ID','ca-app-pub-3940256099942544~3347511713')
assert re.fullmatch(r'ca-app-pub-\d{16}~\d{10}',app_id),'Invalid AdMob application ID'
for permission in ['android.permission.INTERNET','android.permission.ACCESS_NETWORK_STATE','android.permission.POST_NOTIFICATIONS','android.permission.RECEIVE_BOOT_COMPLETED']:
    if not any(p.get(attr('name')) == permission for p in root.findall('uses-permission')):
        root.insert(0, ET.Element('uses-permission',{attr('name'):permission}))
for entry in app.findall('meta-data'):
    if entry.get(attr('name')) == 'com.google.android.gms.ads.APPLICATION_ID':
        app.remove(entry)
ET.SubElement(app,'meta-data',{
    attr('name'):'com.google.android.gms.ads.APPLICATION_ID',
    attr('value'):app_id,
})
for entry in app.findall('receiver'):
    if entry.get(attr('name')) == '.ArenaReminderReceiver':
        app.remove(entry)
receiver = ET.SubElement(app,'receiver',{attr('name'):'.ArenaReminderReceiver',attr('exported'):'false'})
intent_filter = ET.SubElement(receiver,'intent-filter')
for action in ['android.intent.action.BOOT_COMPLETED','android.intent.action.TIME_SET','android.intent.action.TIMEZONE_CHANGED']:
    ET.SubElement(intent_filter,'action',{attr('name'):action})
ET.indent(tree,space='    ')
tree.write(manifest,encoding='utf-8',xml_declaration=True)

# Pre-rendered branding files: Pillow is not needed by CI.
from shutil import copyfile
res=manifest.parent/'res'
brand=root_dir/'assets/branding'
for density in ('mdpi','hdpi','xhdpi','xxhdpi','xxxhdpi'):
    target=res/f'mipmap-{density}/ic_launcher.png'
    target.parent.mkdir(parents=True,exist_ok=True)
    copyfile(brand/f'icon-{density}.png',target)
splash=res/'drawable-nodpi/arena_splash.png'
splash.parent.mkdir(parents=True,exist_ok=True)
copyfile(brand/'splash.png',splash)
for folder in ('drawable','drawable-v21'):
    launch=res/folder/'launch_background.xml'
    launch.parent.mkdir(parents=True,exist_ok=True)
    launch.write_text("""<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
  <item><shape android:shape="rectangle"><solid android:color="#111428"/></shape></item>
  <item android:gravity="center" android:width="180dp" android:height="180dp" android:drawable="@drawable/arena_splash"/>
</layer-list>
""",encoding='utf-8')
# Android 12+ native splash. Existing NormalTheme is left intact.
for folder in ('values','values-night','values-v31','values-night-v31'):
    style=res/folder/'styles.xml'
    style.parent.mkdir(parents=True,exist_ok=True)
    if style.exists():
        styles=ET.parse(style)
    else:
        styles=ET.ElementTree(ET.Element('resources'))
    resources=styles.getroot()
    launch=next((e for e in resources.findall('style') if e.get('name')=='LaunchTheme'),None)
    if launch is None:
        launch=ET.SubElement(resources,'style',{'name':'LaunchTheme','parent':'@android:style/Theme.Black.NoTitleBar'})
    updates={'android:windowBackground':'@drawable/launch_background'}
    if 'v31' in folder:
        updates.update({'android:windowSplashScreenBackground':'#111428','android:windowSplashScreenAnimatedIcon':'@drawable/arena_splash'})
    for key,value in updates.items():
        item=next((e for e in launch.findall('item') if e.get('name')==key),None)
        if item is None:item=ET.SubElement(launch,'item',{'name':key})
        item.text=value
    ET.indent(styles,space='    ')
    styles.write(style,encoding='utf-8',xml_declaration=True)
# Check Android application ID in Flutter-generated Gradle file.
gradle = next((p for p in [root_dir/'android/app/build.gradle.kts',root_dir/'android/app/build.gradle'] if p.is_file()),None)
assert gradle is not None and 'com.doglacik.quizvion' in gradle.read_text(), 'Expected Android package ID not found.'
print('Android: applicationId=com.doglacik.quizvion; AdMob application ID configured.')

# Android Storage Access Framework: no broad storage permission is required.
from shutil import copyfile
activity = manifest.parent / 'kotlin/com/doglacik/quizvion/MainActivity.kt'
activity.parent.mkdir(parents=True, exist_ok=True)
copyfile(root_dir / 'scripts/MainActivity.kt', activity)
print('Android JSON backup document picker configured.')

# The generated Flutter Android project uses Kotlin DSL. Configure release
# signing only when all four secrets are supplied at build time.
if gradle.suffix == '.kts':
    text = gradle.read_text()
    text=re.sub(r'compileSdk\s*=\s*[^\n]+','compileSdk = 36',text)
    text=re.sub(r'targetSdk\s*=\s*[^\n]+','targetSdk = 36',text)
    assert 'compileSdk = 36' in text and 'targetSdk = 36' in text, 'API 36 configuration failed'
    marker = '// Quizvion persistent release signing'
    if marker not in text:
        needle = 'android {'
        assert needle in text, 'Android Gradle block not found'
        extra = """
    // Quizvion persistent release signing
    val arenaKeyPath = System.getenv("ARENA_KEYSTORE_PATH")
    if (!arenaKeyPath.isNullOrBlank()) {
        signingConfigs.create("arenaRelease") {
            storeFile = file(arenaKeyPath)
            storeType = "PKCS12"
            storePassword = System.getenv("ARENA_STORE_PASSWORD")
            keyAlias = System.getenv("ARENA_KEY_ALIAS")
            keyPassword = System.getenv("ARENA_KEY_PASSWORD")
        }
    }
"""
        text = text.replace(needle, needle + extra, 1)
        old = 'signingConfig = signingConfigs.getByName("debug")'
        assert old in text, 'Expected generated Flutter release signing line not found'
        text = text.replace(old, 'signingConfig = signingConfigs.getByName(if (arenaKeyPath.isNullOrBlank()) "debug" else "arenaRelease")', 1)
    gradle.write_text(text)
else:
    # Existing Groovy scaffold can still build fallback debug APK. Do not
    # silently use a different release key when signing secrets are present.
    raise RuntimeError('API 36 build requires Kotlin DSL Flutter scaffold.')
print('Android reminder receiver and conditional release signing configured.')
