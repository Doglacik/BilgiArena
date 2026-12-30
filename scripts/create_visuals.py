"""Generate original flat educational illustrations of flags and polygons.
No third-party image assets or network access are required."""
from PIL import Image,ImageDraw
from pathlib import Path
import json,math,random
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/visual';OUT.mkdir(exist_ok=True)
R=random.Random(103)
W,H=480,320
flags=[]
def solid(c):
    im=Image.new('RGB',(W,H),c);return im,ImageDraw.Draw(im)
def bands(colors,vertical=False):
    im,d=solid(colors[0]);n=len(colors)
    for i,c in enumerate(colors):
        if vertical:d.rectangle((round(i*W/n),0,round((i+1)*W/n),H),fill=c)
        else:d.rectangle((0,round(i*H/n),W,round((i+1)*H/n)),fill=c)
    return im,d
def nordic(bg,color,border=None):
    im,d=solid(bg);x=round(W*.34);y=H//2
    if border:
        t=H*.15;d.rectangle((0,y-t/2,W,y+t/2),fill=border);d.rectangle((x-t/2,0,x+t/2,H),fill=border)
        t=H*.075
    else:t=H*.14
    d.rectangle((0,y-t/2,W,y+t/2),fill=color);d.rectangle((x-t/2,0,x+t/2,H),fill=color)
    return im,d
def circle(bg,color,x=.5,y=.5,r=.2):
    im,d=solid(bg);cx=x*W;cy=y*H;rad=r*H
    d.ellipse((cx-rad,cy-rad,cx+rad,cy+rad),fill=color)
    return im,d
def star(d,cx,cy,r,fill,n=5,angle=-math.pi/2):
    points=[]
    for j in range(2*n):
        dist=r if j%2==0 else r*.382
        a=angle+j*math.pi/n
        points.append((cx+dist*math.cos(a),cy+dist*math.sin(a)))
    d.polygon(points,fill=fill)
def save(name,label,im,note):
    im.save(OUT/f'{name}.png',optimize=True)
    flags.append((name,label,note))
red='#E22832';white='#FFFFFF';blue='#174A9C';green='#149B53';black='#141414';yellow='#F9D616'
for name,label,colors,vert,note in [
 ('france','Fransa',['#0055A4',white,'#EF4135'],True,'Dikey mavi, beyaz ve kırmızı şeritler.'),
 ('italy','İtalya',['#009246',white,'#CE2B37'],True,'Dikey yeşil, beyaz ve kırmızı şeritler.'),
 ('ireland','İrlanda',['#169B62',white,'#FF883E'],True,'Dikey yeşil, beyaz ve turuncu şeritler.'),
 ('belgium','Belçika',[black,'#FDDA24','#EF3340'],True,'Dikey siyah, sarı ve kırmızı şeritler.'),
 ('romania','Romanya',['#002B7F','#FCD116','#CE1126'],True,'Dikey mavi, sarı ve kırmızı şeritler.'),
 ('germany','Almanya',[black,'#DD0000','#FFCE00'],False,'Yatay siyah, kırmızı ve altın sarısı şeritler.'),
 ('austria','Avusturya',['#ED2939',white,'#ED2939'],False,'Yatay kırmızı, beyaz ve kırmızı şeritler.'),
 ('netherlands','Hollanda',['#AE1C28',white,'#21468B'],False,'Yatay kırmızı, beyaz ve mavi şeritler.'),
 ('russia','Rusya',[white,'#0039A6','#D52B1E'],False,'Yatay beyaz, mavi ve kırmızı şeritler.'),
 ('ukraine','Ukrayna',['#0057B7','#FFD700'],False,'Üstte mavi, altta sarı.'),
 ('poland','Polonya',[white,'#DC143C'],False,'Üstte beyaz, altta kırmızı.'),
 ('hungary','Macaristan',['#CE2939',white,'#477050'],False,'Yatay kırmızı, beyaz ve yeşil şeritler.'),
 ('bulgaria','Bulgaristan',[white,'#00966E','#D62612'],False,'Yatay beyaz, yeşil ve kırmızı şeritler.'),
 ('estonia','Estonya',['#4891D9',black,white],False,'Yatay mavi, siyah ve beyaz şeritler.'),
 ('lithuania','Litvanya',['#FDB913','#006A44','#C1272D'],False,'Yatay sarı, yeşil ve kırmızı şeritler.'),
 ('nigeria','Nijerya',['#008753',white,'#008753'],True,'Dikey yeşil, beyaz ve yeşil şeritler.'),
 ('indonesia','Endonezya',['#CE1126',white],False,'Üstte kırmızı, altta beyaz.'),
 ('colombia','Kolombiya',['#FCD116','#003893','#CE1126'],False,'Sarı, mavi ve kırmızı; sarı şerit daha geniştir.'),
 ('ivorycoast','Fildişi Sahili',['#F77F00',white,'#009E60'],True,'Dikey turuncu, beyaz ve yeşil şeritler.'),
 ('mali','Mali',['#14B53A','#FCD116','#CE1126'],True,'Dikey yeşil, sarı ve kırmızı şeritler.'),
]:
    if name=='colombia':
        im,d=solid(colors[0]);d.rectangle((0,H*.5,W,H*.75),fill=colors[1]);d.rectangle((0,H*.75,W,H),fill=colors[2])
    else:im,d=bands(colors,vert)
    save(name,label,im,note)
for name,label,bg,c,border,note in [
 ('denmark','Danimarka','#C60C30',white,None,'Kırmızı zemin ve beyaz İskandinav haçı.'),
 ('sweden','İsveç','#006AA7','#FECC00',None,'Mavi zemin ve sarı İskandinav haçı.'),
 ('finland','Finlandiya',white,'#003580',None,'Beyaz zemin ve mavi İskandinav haçı.'),
 ('norway','Norveç','#BA0C2F','#00205B',white,'Kırmızı zeminde beyaz çerçeveli mavi haç.'),
 ('iceland','İzlanda','#02529C','#DC1E35',white,'Mavi zeminde beyaz çerçeveli kırmızı haç.'),
]:
    im,d=nordic(bg,c,border);save(name,label,im,note)
im,d=circle(white,'#BC002D',r=.30);save('japan','Japonya',im,'Beyaz zemin üzerinde kırmızı daire.')
im,d=circle('#006A4E','#F42A41',x=.45,r=.30);save('bangladesh','Bangladeş',im,'Yeşil zemin üzerinde kırmızı daire.')
im,d=solid('#DA251D');star(d,W/2,H/2,H*.25,'#FFFF00');save('vietnam','Vietnam',im,'Kırmızı zeminde tek büyük sarı yıldız.')
im,d=solid('#E30A17');cx=W*.38;cy=H/2;rad=H*.25
d.ellipse((cx-rad,cy-rad,cx+rad,cy+rad),fill=white)
c2=cx+H*.06;r2=H*.20;d.ellipse((c2-r2,cy-r2,c2+r2,cy+r2),fill='#E30A17')
star(d,W*.60,cy,H*.105,white,angle=math.pi)
save('turkey','Türkiye',im,'Kırmızı zeminde beyaz hilal ve yıldız.')
im,d=bands([white,'#D7141A']);d.polygon([(0,0),(W*.48,H/2),(0,H)],fill='#11457E');save('czech','Çekya',im,'Beyaz ve kırmızı şeritler, gönder tarafında mavi üçgen.')
im,d=solid('#CE1126');d.rectangle((0,0,W,H*.5),fill=white);d.rectangle((0,0,W*.34,H*.5),fill='#0039A6');star(d,W*.17,H*.25,H*.10,white);save('chile','Şili',im,'Beyaz ve kırmızı şerit, mavi karede beyaz yıldız.')
im,d=solid('#75AADB');d.rectangle((0,H*.42,W,H*.58),fill=black);d.rectangle((0,H*.39,W,H*.42),fill=white);d.rectangle((0,H*.58,W,H*.61),fill=white);save('botswana','Botsvana',im,'Açık mavi zeminde beyaz kenarlı yatay siyah şerit.')
assert len(flags)==32,len(flags)

visual=[]
def make_q(name,cat,prompt,correct,pool,explanation,level):
    choices=[correct]+R.sample([x for x in pool if x!=correct],3);R.shuffle(choices)
    visual.append(dict(id='visual_'+name,factId='visual_'+name,category=cat,difficulty=level,
        prompt=prompt,choices=choices,answer=choices.index(correct),explanation=explanation,image=f'assets/visual/{name}.png'))
labels=[x[1] for x in flags]
for i,(name,label,note) in enumerate(flags):
    # The visuals are standardized drawings; ratios/details may differ.
    make_q(name,'cografya','Görseldeki bayrak hangi ülkeye aittir?',label,labels,f'{label} bayrağı. {note}', ['easy','medium','hard'][i%3])
shapes=[('triangle','Üçgen',3),('square','Kare',4),('pentagon','Beşgen',5),('hexagon','Altıgen',6),('heptagon','Yedigen',7),('octagon','Sekizgen',8),('nonagon','Dokuzgen',9),('decagon','Ongen',10)]
for i,(name,label,n) in enumerate(shapes):
    im,d=solid('#EEF1FA');cx=W/2;cy=H/2;r=H*.35
    pts=[(cx+r*math.cos(-math.pi/2+(math.pi/4 if n==4 else 0)+j*2*math.pi/n),cy+r*math.sin(-math.pi/2+(math.pi/4 if n==4 else 0)+j*2*math.pi/n)) for j in range(n)]
    d.polygon(pts,fill='#7151CF',outline='#3E2983');d.line(pts+[pts[0]],fill='#3E2983',width=5)
    for x,y in pts:d.ellipse((x-5,y-5,x+5,y+5),fill='#F7C14A')
    im.save(OUT/f'{name}.png',optimize=True)
    make_q(name,'bilim','Bu geometrik şeklin adı nedir?',label,[x[1] for x in shapes],f'{label}: {n} kenarı ve {n} köşesi vardır.', ['easy','medium','hard'][i%3])
assert len(visual)==40
(ROOT/'assets/visual_questions.json').write_text(json.dumps(visual,ensure_ascii=False,indent=2)+'\n')
print('Generated',len(visual),'visual assets')
