"""Render original BilgiArena brand assets; generated files are included."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import math
root=Path(__file__).resolve().parents[1]
brand=root/'assets/branding'; store=root/'store-assets'; docs=root/'docs/images'
for p in (brand,store,docs): p.mkdir(parents=True,exist_ok=True)
# Clean, high-contrast arena monogram: forward-leaning A and gold bolt, within a ring.
N=1024
im=Image.new('RGB',(N,N))
pix=im.load()
for y in range(N):
    for x in range(N):
        t=max(0,1-math.hypot((x-360)/850,(y-230)/850))
        pix[x,y]=(int(15+35*t),int(19+20*t),int(41+57*t))
d=ImageDraw.Draw(im)
d.ellipse((147,147,877,877),outline='#322451',width=28)
d.arc((147,147,877,877),200,343,fill='#A58AFF',width=28)
d.arc((147,147,877,877),20,151,fill='#8258D8',width=28)
# Four radial ticks give the mark an arena/competition character.
for deg in [0,90,180,270]:
    a=math.radians(deg);x=512+365*math.cos(a);y=512+365*math.sin(a)
    d.ellipse((x-12,y-12,x+12,y+12),fill='#E7DAFF')
# A-shaped open gateway in lavender, with negative central counter.
d.polygon([(272,730),(475,284),(555,284),(752,730),(644,730),(510,411),(378,730)],fill='#C6B2FF')
d.polygon([(367,613),(645,613),(687,707),(325,707)],fill='#9E7AF8')
# lightning through center, distinct silhouette
bolt=[(552,344),(437,545),(514,545),(471,681),(621,467),(543,467)]
d.polygon([(x+5,y+7) for x,y in bolt],fill='#211A3E')
d.polygon(bolt,fill='#FFD067')
im.save(brand/'logo.png')
im.resize((512,512),Image.Resampling.LANCZOS).save(store/'BilgiArena-logo-512.png')
im.resize((512,512),Image.Resampling.LANCZOS).save(docs/'logo.png')
for density,size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    im.resize((size,size),Image.Resampling.LANCZOS).save(brand/f'icon-{density}.png')
# Android splash centered within its safe area.
splash=Image.new('RGBA',(432,432),(0,0,0,0));mark=im.resize((280,280),Image.Resampling.LANCZOS)
mask=Image.new('L',(280,280));ImageDraw.Draw(mask).rounded_rectangle((0,0,279,279),radius=65,fill=255)
splash.paste(mark,(76,76),mask);splash.save(brand/'splash.png')
# Play feature graphic, 1024x500: exact copy and restrained geometric motifs.
W,H=1024,500
banner=Image.new('RGB',(W,H));p=banner.load()
for y in range(H):
    for x in range(W):
        t=max(0,1-math.hypot((x-850)/1000,(y-150)/650))
        p[x,y]=(int(16+46*t),int(19+14*t),int(42+56*t))
b=ImageDraw.Draw(banner);b.arc((600,-150,1170,420),120,305,fill='#604499',width=3);b.arc((635,-105,1110,370),10,170,fill='#7254B3',width=2)
font='/usr/share/fonts/truetype/artifacts/inter/Inter_700Bold.ttf';regular='/usr/share/fonts/truetype/artifacts/inter/Inter_400Regular.ttf'
f=lambda sz:ImageFont.truetype(font,sz)
b.text((64,72),'BilgiArena',font=f(65),fill='#F8F5FF')
b.text((65,171),'Bilgini keşfet,',font=f(43),fill='#FFFFFF')
b.text((65,223),'rekorunu aş.',font=f(43),fill='#FFD067')
b.rounded_rectangle((65,330,529,397),radius=19,fill='#38285B')
b.text((89,347),'2.000 soru  •  12 kategori',font=ImageFont.truetype(regular,25),fill='#F0E9FF')
small=im.resize((325,325),Image.Resampling.LANCZOS);mask=Image.new('L',(325,325));ImageDraw.Draw(mask).rounded_rectangle((0,0,324,324),radius=75,fill=255)
banner.paste(small,(627,87),mask)
banner.save(store/'BilgiArena-banner-1024x500.png');banner.save(docs/'banner.png')
print('Brand assets rendered.')
