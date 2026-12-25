"""Membuat semua gambar pixel art ke assets/gambar. Jalankan: python3 tools/buat_gambar.py (butuh Pillow)."""
from PIL import Image, ImageDraw
import random
from pathlib import Path
random.seed(7)  # hasil harus sama setiap kali dijalankan
KELUARAN=Path(__file__).resolve().parent.parent/'assets'/'gambar'
O=(43,30,42,255)
def new(w,h): return Image.new('RGBA',(w,h),(0,0,0,0))
def h(c): return tuple(int(c[i:i+2],16) for i in (0,2,4))+(255,)
def outline(im,c=O):
    p=im.load(); w,hh=im.size; o=im.copy(); q=o.load()
    for y in range(hh):
        for x in range(w):
            if p[x,y][3]==0 and any(0<=a<w and 0<=b<hh and p[a,b][3] for a,b in((x-1,y),(x+1,y),(x,y-1),(x,y+1))): q[x,y]=c
    return o
CH={
 'pemain':dict(skin='#d99a6c',skd='#b87650',hair='#2f2126',hh='#4d343a',shirt='#f4efe2',shd='#cfc7b8',sar='#2f7a55',sal='#8fc79a',sad='#1f553f',peci=None,tall=0),
 'ketua':dict(skin='#c58456',skd='#a1653f',hair='#231a20',hh='#3a2c36',shirt='#79b4d6',shd='#4f8bb3',sar='#8c2f3d',sal='#e0a85c',sad='#64202f',peci=('#26222e','#4b4560'),tall=2)}
for k in CH: CH[k]={a:(h(b[1:]) if isinstance(b,str) else tuple(h(z[1:]) for z in b) if isinstance(b,tuple) else b) for a,b in CH[k].items()}
def char(c,d,f):
    im=new(24,36); g=ImageDraw.Draw(im); R=lambda x0,y0,x1,y1,col:g.rectangle((x0,y0,x1,y1),fill=col)
    t=c['tall']; step={0:0,1:1,2:0,3:-1}[f]; up=1 if step else 0
    y=3-t-up+2      # atas kepala
    hem=31; sh=y+13  # bahu
    # kaki
    if d=='side':
        for s in ((9+step*3),(12-step*3)): R(s,32,s+3,33,c['skd'] if s!=9+step*3 else c['skin']); R(s,34,s+4,34,h('6b4a35'))
    else:
        a=1 if step>0 else 0; b=1 if step<0 else 0
        for x,l in((8,a),(13,b)): R(x,32-l,x+2,33-l,c['skin']); R(x,34-l,x+2,34-l,h('6b4a35'))
    # sarung
    top=sh+7; l0,r0=(8,15) if d=='side' else (7,16)
    for yy in range(top,hem+1):
        k=(yy-top)/(hem-top); sw=step if d=='side' and k>.6 else 0
        x0=l0-(1 if k>.7 else 0)+min(sw,0); x1=r0+(1 if k>.7 and d=='side' else 0)+max(sw,0)
        for x in range(x0,x1+1):
            col=c['sar']
            if (x+1)%4==0 or (yy-top)%4==2: col=c['sal'] if ((x+1)%4==0)!=((yy-top)%4==2) else c['shirt']
            if ((x+1)%4==0) and (yy-top)%2: col=c['sar']
            if x>=x1-1: col=c['sad']
            im.putpixel((x,yy),col)
    if d=='down': R(11,top,12,hem,c['sad'])
    # badan
    R(l0,sh,r0,top,c['shirt']); R(r0-1,sh+1,r0,top,c['shd']); R(l0,top,r0,top,c['shd'])
    if d=='down': 
        for yy in range(sh+2,top,2): im.putpixel((12,yy),c['shd'])
        R(10,sh,13,sh,c['skd'])
    # lengan
    if d=='side':
        s=step*2; R(10+s,sh+2,13+s,sh+6,c['shd']); R(10+s,sh+2,12+s,sh+5,c['shirt']); R(10+s,sh+7,12+s,sh+8,c['skin'])
    else:
        for x,l in((5,step),(17,-step)):
            R(x,sh+1,x+1,sh+6+l,c['shirt'] if x==5 else c['shd']); R(x,sh+7+l,x+1,sh+8+l,c['skin'])
    # kepala
    def head(x0,x1):
        R(x0+1,y,x1-1,y+12,c['skin']); R(x0,y+2,x1,y+10,c['skin']); R(x0+2,y+12,x1-2,y+12,c['skd'])
    if d=='side':
        head(5,17); R(5,y+1,9,y+10,c['hair']); R(4,y+3,5,y+8,c['hair']); R(6,y,16,y+3,c['hair']); R(8,y+1,13,y+1,c['hh'])
        R(9,y+6,10,y+8,c['skd']); R(14,y+6,15,y+8,O); im.putpixel((14,y+6),(255,255,255,255)); im.putpixel((13,y+10),h('e8846b')); R(16,y+10,17,y+10,c['skd']); im.putpixel((18,y+8),c['skin'])
        if c['peci']: R(5,y-1,16,y+3,c['peci'][0]); R(6,y-1,15,y-1,c['peci'][1]); R(5,y+4,7,y+8,c['hair']); R(8,y+4,15,y+4,c['skin'])
    else:
        head(4,19)
        if d=='down':
            R(5,y,18,y+3,c['hair']); R(4,y+2,5,y+6,c['hair']); R(18,y+2,19,y+6,c['hair']); R(7,y+1,13,y+1,c['hh'])
            for x in(7,10,14): R(x,y+4,x+1,y+4,c['hair'])
            for x in(8,14): R(x,y+6,x+1,y+8,O); im.putpixel((x,y+6),(255,255,255,255))
            for x in(6,16): R(x,y+9,x+1,y+9,h('e8846b') if c is CH['pemain'] else c['skd'])
            R(11,y+10,12,y+10,h('8a3f35'))
        else:
            R(4,y+1,19,y+9,c['hair']); R(5,y,18,y+10,c['hair']); R(7,y+2,14,y+2,c['hh']); R(8,y+11,15,y+12,c['skd']); R(3,y+6,3,y+7,c['skin']); R(20,y+6,20,y+7,c['skin'])
        if c['peci']:
            R(4,y-1,19,y+3,c['peci'][0]); R(5,y-1,18,y-1,c['peci'][1]); R(18,y-1,19,y+3,h('17141f'))
            if d=='down': R(5,y+4,18,y+4,c['skin'])
    return outline(im)
for n,c in CH.items():
    s=new(96,108)
    for r,d in enumerate(('down','side','up')):
        for f in range(4): s.paste(char(c,d,f),(f*24,r*36))
    s.save(KELUARAN/f'{n}.png')
def portrait(c,e):
    im=new(64,64); g=ImageDraw.Draw(im); R=lambda *a:g.rectangle(a[:4],fill=a[4]); E=lambda *a:g.ellipse(a[:4],fill=a[4])
    k=c['peci'] is not None
    E(7,48,56,84,c['shirt']); g.polygon([(44,50),(57,62),(57,64),(42,64)],fill=c['shd'])
    R(27,42,37,52,c['skd']); g.polygon([(24,50),(40,50),(32,60)],fill=c['skin']); g.line((24,50,32,61),fill=c['shd'],width=2); g.line((40,50,32,61),fill=c['shd'],width=2); g.line((32,60,32,64),fill=c['shd'])
    E(9,26,16,36,c['skin']); E(48,26,55,36,c['skd']); R(12,30,13,33,c['skd'])
    if k: g.rounded_rectangle((13,10,51,48),12,fill=c['skin'])
    else: g.rounded_rectangle((13,10,51,47),15,fill=c['skin'])
    for y in range(24,48):
        for x in range(46-(max(0,y-38)//1),52):
            if im.getpixel((x,y))==c['skin']: im.putpixel((x,y),c['skd'])
    R(13,14,16,27,c['hair']); R(48,14,51,27,c['hair'])
    if k:
        g.polygon([(12,21),(14,7),(50,7),(52,21)],fill=c['peci'][0]); R(15,7,49,8,c['peci'][1]); g.polygon([(44,9),(50,9),(52,21),(45,21)],fill=h('17141f')); g.line((18,11,17,18),fill=c['peci'][1])
    else:
        g.pieslice((11,4,53,38),180,360,fill=c['hair']); 
        for x,w in((14,7),(21,8),(30,6),(37,8),(45,6)): g.polygon([(x,19),(x+w,19),(x+w//2-2,26)],fill=c['hair'])
        for x in range(20,38): im.putpixel((x,9+abs(x-29)//5),c['hh']); im.putpixel((x,10+abs(x-29)//5),c['hh'])
    W=(255,250,240,255); ir=h('3b2320')
    by={'senyum':(27,27),'sedih':(28,25),'kaget':(25,25),'tegas':(26,29)}[e]
    g.line((19,by[0],26,by[1]),fill=c['hair'],width=2); g.line((37,by[1],44,by[0]),fill=c['hair'],width=2)
    for x in(19,37):
        if e=='senyum': g.arc((x,30,x+7,38),180,360,fill=O,width=2)
        else:
            hh=9 if e=='kaget' else 7; y=30 if e=='kaget' else 32
            R(x,y,x+7,y+hh-1,W); R(x+2,y+(0 if e!='sedih' else 1),x+5,y+hh-1,ir); R(x+2,y+1,x+3,y+2,W); R(x,y-1,x+7,y-1,O)
    if e=='sedih':
        R(22,40,24,44,h('9fd8ef')); R(23,39,23,39,h('9fd8ef')); R(40,40,41,42,h('9fd8ef'))
    R(31,36,33,38,c['skd'])
    m=h('7d3530')
    if e=='senyum': g.pieslice((25,35,39,46),0,180,fill=m); R(28,41,36,41,W); 
    if e=='sedih': g.arc((27,42,37,49),200,340,fill=m,width=1)
    if e=='kaget': E(29,41,35,46,m)
    if e=='tegas': R(27,43,37,43,m)
    if not k or e=='senyum':
        for x in(16,43): R(x,39,x+3,40,h('e8846b') if not k else h('bd6b4b'))
    return outline(im)
EX=('senyum','sedih','kaget','tegas')
for n,c in CH.items():
    s=new(256,64)
    for i,e in enumerate(EX): s.paste(portrait(c,e),(i*64,0))
    s.save(KELUARAN/f'potret-{n}.png')
# ---- kamar 288x208
W_,H_=288,208
im=Image.new('RGBA',(W_,H_),h('2b1e2a')); g=ImageDraw.Draw(im); R=lambda x0,y0,x1,y1,c:g.rectangle((x0,y0,x1,y1),fill=h(c)); L=lambda *a:g.line(a[:4],fill=h(a[4]))
def B(x0,y0,x1,y1,c,hi=None,lo=None,o='2b1e2a'):
    R(x0,y0,x1,y1,o); R(x0+1,y0+1,x1-1,y1-1,c)
    if hi: L(x0+1,y0+1,x1-1,y0+1,hi)
    if lo: L(x0+1,y1-1,x1-1,y1-1,lo)
for ty in range(56,200,16):
    for tx in range(8,280,16):
        i=((tx-8)//16+(ty-56)//16)%2; c=('c9825c','bd7551')[i]; R(tx,ty,tx+15,ty+15,c); L(tx,ty+15,tx+15,ty+15,'a5623f'); L(tx+15,ty,tx+15,ty+15,'a5623f'); L(tx,ty,tx+14,ty,('d6936d','c98460')[i])
        if random.random()<.22: x,y=tx+random.randint(3,10),ty+random.randint(3,10); R(x,y,x+random.randint(1,3),y,'a5623f')
R(8,4,279,55,'b9dcc0'); R(8,36,279,55,'5f9f7c'); R(8,35,279,35,'e9f3dc'); R(8,53,279,55,'3f7359'); R(8,4,279,6,'8fbf9d')
for _ in range(26): x,y=random.randint(10,270),random.randint(8,33); R(x,y,x+random.randint(1,5),y,'a8d0b2')
for x in range(8,280): 
    for k in range(5): p=im.getpixel((x,56+k)); im.putpixel((x,56+k),tuple(int(v*(.72+.05*k)) for v in p[:3])+(255,))
R(0,0,7,207,'3f7359');R(280,0,287,207,'3f7359');R(0,0,287,3,'3f7359');R(0,200,127,207,'3f7359');R(161,200,287,207,'3f7359');R(7,4,7,200,'2b1e2a');R(280,4,280,200,'2b1e2a');R(8,200,127,200,'2b1e2a');R(161,200,279,200,'2b1e2a')
R(128,200,160,207,'8d5a3c');L(128,203,160,203,'6e432d');R(127,200,127,207,'2b1e2a');R(161,200,161,207,'2b1e2a')
# lemari
for i in range(4):
    x=14+i*22; c=('a8683d','9b5e38','b0713f','a06239')[i]; B(x,24,x+20,67,c,'d39a5e','6e432d'); B(x+3,29,x+17,46,c,'c78a52'); B(x+3,49,x+17,62,c,'c78a52'); R(x+13,46,x+15,50,'e8c65a'); R(x+13,45,x+15,45,'8c8c99')
    for z in(33,36,39): L(x+6,z,x+14,z,'7d4b2f')
    for k in range(3): 
        for q in range(x,x+21):
            p=im.getpixel((q,68+k)); im.putpixel((q,68+k),tuple(int(v*.7) for v in p[:3])+(255,))
B(17,16,31,24,'7b5a86','9d7ba8'); B(60,18,76,24,'d9c08a','efe0b0') # kardus dan tas di atas lemari
# jendela (lubang transparan)
B(110,8,178,46,'8d5a3c','c78a52','6e432d')
for (a,b) in((113,142),(146,175)): g.rectangle((a,11,b,42),fill=(0,0,0,0))
R(107,46,181,48,'a8683d'); R(107,49,181,49,'6e432d')
# rak buku, kalender, jam, gantungan
B(190,24,228,28,'a8683d','d39a5e'); 
x=192
for c,w,hh in(('b23a3a',4,12),('2f6f8f',3,11),('e0b34c',4,13),('3f7f5a',5,12),('6b4a8a',3,10),('d9d2bf',4,12),('b2603a',3,11),('2f4f7f',4,13)): B(x,24-hh,x+w,24,c); x+=w
B(236,9,252,31,'f7f1e0'); R(237,10,251,15,'c0453a')
for a in range(3):
    for b in range(4): R(239+b*3,18+a*4,240+b*3,19+a*4,'8a7f78')
g.ellipse((258,9,274,25),fill=h('2b1e2a')); g.ellipse((259,10,273,24),fill=h('f7f1e0')); L(266,17,266,12,'2b1e2a'); L(266,17,270,19,'c0453a')
R(190,36,228,37,'6e432d')
for x,c,d in((194,'2f7a55','8fc79a'),(207,'d8d0c0','b7ae9f'),(219,'8c2f3d','e0a85c')): B(x,37,x+8,53,c); L(x+3,38,x+3,52,d); L(x+6,38,x+6,52,d)
# meja belajar
B(234,48,276,68,'b0713f','e0a868','7d4b2f'); R(237,68,239,72,'6e432d');R(271,68,273,72,'6e432d'); B(240,51,252,60,'f7f1e0'); L(246,52,246,59,'b7ae9f'); L(242,54,244,54,'8a7f78'); L(248,54,250,54,'8a7f78'); L(248,56,250,56,'8a7f78'); B(260,44,268,58,'e8c65a','fff0a8','a8683d'); R(262,58,266,60,'6e432d')
# ranjang tingkat
def bed(x,y,bl,bd,pat):
    w=36
    for k in range(5): 
        for q in range(x+1,x+w):
            yy=y+52+k-2
            if yy<200: p=im.getpixel((q,yy)); im.putpixel((q,yy),tuple(int(v*.72) for v in p[:3])+(255,))
    B(x,y,x+w-1,y+50,'8d5a3c','c78a52'); B(x+3,y+3,x+w-4,y+34,'efe6d2'); B(x+8,y+4,x+w-9,y+12,'fffaf0',None,'cfc7b8')
    B(x+3,y+15,x+w-4,y+34,bl); 
    for a in range(x+5,x+w-5,4):
        if pat: L(a,y+17,a,y+33,bd)
    for b in range(y+20,y+33,5): L(x+4,b,x+w-5,b,bd)
    L(x+4,y+16,x+w-5,y+16,'fffaf0')
    R(x+3,y+38,x+w-4,y+48,'3a2630'); R(x+4,y+43,x+w-5,y+48,bd); R(x+4,y+42,x+w-5,y+42,'efe6d2'); R(x+5,y+40,x+12,y+42,'fffaf0')
    for s in(x+w-13,x+w-7): R(s,y+33,s+1,y+50,'d39a5e')
    for s in(37,41,45): R(x+w-11,y+s,x+w-8,y+s,'d39a5e')
    for s in(x,x+w-3): B(s,y-3,s+2,y+4,'c78a52')
bed(12,82,'3d6fa5','7fb0d8',1); bed(12,142,'c0573f','eaa06a',0); bed(240,82,'d7a13b','f4d17e',0); bed(240,142,'4c8a63','9fd0a0',1)
# tikar
R(102,100,186,156,'2b1e2a')
for y in range(101,156):
    for x in range(103,186):
        a,b=(x-103)//3,(y-101)//3; c='e3c581' if (a+b)%2 else 'd3b06a'
        if x<106 or x>182 or y<104 or y>152: c='3f7f5a' if (a+b)%3 else 'e8d9a0'
        im.putpixel((x,y),h(c))
for q in range(102,187): 
    p=im.getpixel((q,157)); im.putpixel((q,157),tuple(int(v*.75) for v in p[:3])+(255,))
# tutup panci berisi nasi
g.ellipse((129,116,161,139),fill=h('2b1e2a')); g.ellipse((130,117,160,137),fill=h('b9bdc9')); g.ellipse((132,118,158,134),fill=h('8f95a6')); g.ellipse((134,117,156,131),fill=h('fffaf0')); g.ellipse((138,118,150,125),fill=h('ffffff')); B(148,122,155,128,'b5622f','e08a4a'); R(137,125,141,127,'4c9a4c'); R(139,123,142,125,'c0392b')
for x,y in((114,112),(170,112),(168,138)): B(x,y,x+6,y+8,'cfe8ea','ffffff'); R(x+1,y+4,x+5,y+7,'b5703a')
# koper, ember, sapu, sandal
B(54,164,76,181,'7a4a5e','a56d84','54303f'); R(54,170,76,171,'54303f'); R(61,161,69,163,'2b1e2a'); R(63,170,67,173,'e8c65a')
B(210,182,224,196,'3f86b8','86c3e6','2a5f88'); g.arc((209,176,225,190),180,360,fill=h('8c8c99')); L(230,164,230,192,'c78a52'); L(231,164,231,192,'8d5a3c'); g.polygon([(226,192),(235,192),(237,198),(224,198)],fill=h('e0b34c'))
for x,y,c in((108,188,'c0453a'),(116,191,'2f6f8f'),(166,189,'3f7f5a'),(176,187,'5a4a45')):
    for k in(0,4): R(x+k,y,x+k+2,y+6,c); R(x+k,y+2,x+k+2,y+2,'2b1e2a')
im.save(KELUARAN/'kamar.png')
# pemandangan sawah 3 waktu
SK={'pagi':('9ed8ee','fff0c2','7aa6b8','6fbf5a','4f9e4a','cfe9d8'),'sore':('f08a4b','ffd27a','8a5a78','a89a3e','7d7a34','ffc98a'),'malam':('141b3d','27305c','1b2247','1d3b3f','152d33','2f4668')}
v=new(68*3,34)
for i,(n,(a,b,m,r1,r2,wt)) in enumerate(SK.items()):
    q=new(68,34); d=ImageDraw.Draw(q); A,Bb=h(a),h(b)
    for y in range(18): t=(y//3)/6; d.line((0,y,67,y),fill=tuple(int(A[j]+(Bb[j]-A[j])*t) for j in range(3))+(255,))
    d.polygon([(0,18),(14,8),(20,11),(34,3),(46,12),(54,9),(68,18)],fill=h(m))
    for y in range(17,34): d.line((0,y,67,y),fill=h(r1 if (y//4)%2 else r2))
    for y in(20,25,31): d.line((0,y,67,y-1),fill=h(wt))
    for x in range(1,68,4): d.line((x,28,x,29),fill=h(r1)); 
    if n=='pagi': d.ellipse((50,3,56,9),fill=h('fffbe0'))
    if n=='sore': d.ellipse((8,8,17,17),fill=h('fff0a0')); d.polygon([(0,18),(14,8+6),(24,18)],fill=h(m))
    if n=='malam':
        d.ellipse((49,3,55,9),fill=h('f7f1d0')); d.ellipse((51,2,57,8),fill=A)
        for x,y in((6,4),(14,2),(24,5),(41,3),(62,6),(20,9)): q.putpixel((x,y),h('f7f1d0'))
    v.paste(q,(i*68,0))
v.save(KELUARAN/'sawah.png')
