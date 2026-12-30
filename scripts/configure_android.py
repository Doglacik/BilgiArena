"""Configure the generated Android manifest for a TEST-ONLY build."""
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
app.set(attr('label'),'BilgiArena')
app.set(attr('icon'),'@drawable/bilgiarena_icon')
for permission in ['android.permission.INTERNET','android.permission.ACCESS_NETWORK_STATE','android.permission.POST_NOTIFICATIONS','android.permission.RECEIVE_BOOT_COMPLETED']:
    if not any(p.get(attr('name')) == permission for p in root.findall('uses-permission')):
        root.insert(0, ET.Element('uses-permission',{attr('name'):permission}))
for entry in app.findall('meta-data'):
    if entry.get(attr('name')) == 'com.google.android.gms.ads.APPLICATION_ID':
        app.remove(entry)
ET.SubElement(app,'meta-data',{
    attr('name'):'com.google.android.gms.ads.APPLICATION_ID',
    attr('value'):'ca-app-pub-3940256099942544~3347511713',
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

icon = manifest.parent / 'res/drawable/bilgiarena_icon.xml'
icon.parent.mkdir(parents=True, exist_ok=True)
icon.write_text('''<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#111428" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#8057DF" android:pathData="M18,16h72q5,0 5,5v66q0,5 -5,5h-72q-5,0 -5,-5v-66q0,-5 5,-5z"/>
    <path android:fillColor="#FFCA51" android:pathData="M58,23L32,58h20l-5,27L78,43H57z"/>
    <path android:fillColor="#FFFFFF" android:pathData="M24,25h12v4h-12zM28,21h4v12h-4zM72,75h12v4h-12zM76,71h4v12h-4z"/>
</vector>
''',encoding='utf-8')
# Check Android application ID in Flutter-generated Gradle file.
gradle = next((p for p in [root_dir/'android/app/build.gradle.kts',root_dir/'android/app/build.gradle'] if p.is_file()),None)
assert gradle is not None and 'com.bilgiarena.app' in gradle.read_text(), 'Expected Android package ID not found.'
print('Android: applicationId=com.bilgiarena.app; test AdMob app ID configured.')

# Android Storage Access Framework: no broad storage permission is required.
from shutil import copyfile
activity = manifest.parent / 'kotlin/com/bilgiarena/app/MainActivity.kt'
activity.parent.mkdir(parents=True, exist_ok=True)
copyfile(root_dir / 'scripts/MainActivity.kt', activity)
print('Android JSON backup document picker configured.')

# The generated Flutter Android project uses Kotlin DSL. Configure release
# signing only when all four secrets are supplied at build time.
if gradle.suffix == '.kts':
    text = gradle.read_text()
    marker = '// BilgiArena persistent release signing'
    if marker not in text:
        needle = 'android {'
        assert needle in text, 'Android Gradle block not found'
        extra = """
    // BilgiArena persistent release signing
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
    import os
    assert not os.environ.get('ARENA_KEYSTORE_PATH'), 'Persistent signing requires Kotlin DSL Flutter scaffold.'
print('Android reminder receiver and conditional release signing configured.')
