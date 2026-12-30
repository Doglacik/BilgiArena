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
for permission in ['android.permission.INTERNET','android.permission.ACCESS_NETWORK_STATE']:
    if not any(p.get(attr('name')) == permission for p in root.findall('uses-permission')):
        root.insert(0, ET.Element('uses-permission',{attr('name'):permission}))
for entry in app.findall('meta-data'):
    if entry.get(attr('name')) == 'com.google.android.gms.ads.APPLICATION_ID':
        app.remove(entry)
ET.SubElement(app,'meta-data',{
    attr('name'):'com.google.android.gms.ads.APPLICATION_ID',
    attr('value'):'ca-app-pub-3940256099942544~3347511713',
})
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
