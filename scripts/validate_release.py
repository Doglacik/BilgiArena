"""Validate packaged brand/legal files and explicit live-ad inputs."""
from pathlib import Path
import os,re,struct,sys,zipfile
root=Path(__file__).resolve().parents[1]
def app_id():
    value=os.getenv('ADMOB_APP_ID','')
    assert re.fullmatch(r'ca-app-pub-\d{16}~\d{10}',value) and not value.startswith('ca-app-pub-3940256099942544'), 'Real AdMob app ID required.'
    return value.split('~')[0]
if '--app-id' in sys.argv or '--live' in sys.argv:
    publisher=app_id()
    if '--live' in sys.argv:
        values=[os.getenv('ADMOB_'+kind+'_ID','') for kind in ('BANNER','INTERSTITIAL','REWARDED')]
        assert len(set(values))==3,'Distinct AdMob ad units required.'
        for value in values:
            assert re.fullmatch(r'ca-app-pub-\d{16}/\d{10}',value) and value.startswith(publisher+'/'),'Valid live units from same publisher required.'
    print('AdMob inputs validated (values not printed).')
elif '--bundle' in sys.argv:
    path=Path(sys.argv[sys.argv.index('--bundle')+1])
    # Check ELF PT_LOAD alignment for packaged 64-bit native libraries.
    with zipfile.ZipFile(path) as z:
        libs=[n for n in z.namelist() if re.search(r'/lib/(arm64-v8a|x86_64)/[^/]+\.so$',n)]
        assert libs,'No 64-bit native libraries found.'
        for name in libs:
            data=z.read(name)
            assert data[:4]==b'\x7fELF' and data[4]==2
            endian='<' if data[5]==1 else '>'
            phoff=struct.unpack_from(endian+'Q',data,32)[0]
            phsize,phnum=struct.unpack_from(endian+'HH',data,54)
            for i in range(phnum):
                ph=phoff+i*phsize
                if struct.unpack_from(endian+'I',data,ph)[0]==1:
                    align=struct.unpack_from(endian+'Q',data,ph+48)[0]
                    assert align>=16384,f'16 KB ELF alignment failed: {name}'
    print('64-bit ELF load segment alignment >= 16 KB; Play validation still required.')
else:
    expected={'assets/branding/logo.png':(1024,1024),'assets/branding/splash.png':(432,432),'store-assets/BilgiArena-logo-512.png':(512,512),'store-assets/BilgiArena-banner-1024x500.png':(1024,500)}
    for density,size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
        expected[f'assets/branding/icon-{density}.png']=(size,size)
    for filename,shape in expected.items():
        data=(root/filename).read_bytes()[:24]
        assert data[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack('>II',data[16:24])==shape,filename
    for kind in ['privacy','terms']:
        assert (root/f'assets/legal/{kind}.txt').stat().st_size>900
        assert (root/f'docs/{kind}.html').stat().st_size>1000
    print('Brand, offline legal and website assets validated.')
