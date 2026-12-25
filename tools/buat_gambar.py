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
def pakai(dasar,**ganti): return dict(CH[dasar],**ganti)
CH['pemain-santai']=pakai('pemain',shirt='#d8553f',shd='#a83c30',sar='#3b4a78',sal='#3b4a78',sad='#2a3558',celana=True)
CH['ketua-santai']=pakai('ketua',shirt='#e9e2cf',shd='#bdb39c',sar='#4a4038',sal='#4a4038',sad='#352d28',celana=True)
CH['asep']=pakai('pemain',skin='#e0a87a',skd='#bd8259',shirt='#e8c65a',shd='#bd9836',sar='#5a4a45',sal='#5a4a45',sad='#42352f',celana=True)
CH['rizal']=pakai('pemain',skin='#a8693f',skd='#84502f',hair='#1d1519',hh='#352a30',shirt='#4c9a6a',shd='#35734e',sar='#2f3f6a',sal='#2f3f6a',sad='#22304f',celana=True)
CH['andi']=pakai('pemain',skin='#cf9060',skd='#a96f48',hair='#3a2620',hh='#5a3f34',shirt='#8a6fb8',shd='#665090',sar='#8d5a3c',sal='#c98a52',sad='#6e432d')
CH['ujang']=pakai('pemain',skin='#d9a27a',skd='#b57d57',shirt='#79a9c9',shd='#5585a6',sar='#6b4a35',sal='#6b4a35',sad='#4f3626',celana=True)
CH['ustadz']=pakai('ketua',skin='#cc8d5e',skd='#a86d45',shirt='#f4efe2',shd='#cfc7b8',sar='#33302f',sal='#33302f',sad='#232021',celana=True,kumis=True)
CH['ibu']=pakai('pemain',skin='#d9a27a',skd='#b57d57',shirt='#b8688a',shd='#94506e',sar='#7d4560',sal='#a0607e',sad='#64364c',jilbab=('#e9d8c0','#c9b493'),tall=1)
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
    if c.get('celana'):
        for yy in range(top+3,36):
            for x in range(24): im.putpixel((x,yy),(0,0,0,0))
        if d=='side':
            for s,col in ((12-step*3,c['sad']),(9+step*3,c['sar'])): R(s,top+3,s+3,32,col); R(s,33,s+4,34,h('6b4a35'))
        else:
            a=1 if step>0 else 0; b=1 if step<0 else 0
            for x,l,col in ((7,a,c['sar']),(13,b,c['sad'])): R(x,top+3,x+3,32-l,col); R(x,33-l,x+3,34-l,h('6b4a35'))
    if d=='down' and not c.get('celana'): R(11,top,12,hem,c['sad'])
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
        if c.get('jilbab'): a,b=c['jilbab']; R(4,y-1,15,y+3,a); R(3,y+1,9,y+16,a); R(9,y+13,14,y+17,a); R(3,y+12,5,y+16,b); R(10,y+4,10,y+12,b)
        if c['peci']: R(5,y-1,16,y+3,c['peci'][0]); R(6,y-1,15,y-1,c['peci'][1]); R(5,y+4,7,y+8,c['hair']); R(8,y+4,15,y+4,c['skin'])
    else:
        head(4,19)
        if d=='down':
            R(5,y,18,y+3,c['hair']); R(4,y+2,5,y+6,c['hair']); R(18,y+2,19,y+6,c['hair']); R(7,y+1,13,y+1,c['hh'])
            for x in(7,10,14): R(x,y+4,x+1,y+4,c['hair'])
            for x in(8,14): R(x,y+6,x+1,y+8,O); im.putpixel((x,y+6),(255,255,255,255))
            for x in(6,16): R(x,y+9,x+1,y+9,h('e8846b') if not c['peci'] else c['skd'])
            R(11,y+10,12,y+10,h('8a3f35'))
            if c.get('kumis'): R(9,y+9,14,y+9,c['hair'])
        else:
            R(4,y+1,19,y+9,c['hair']); R(5,y,18,y+10,c['hair']); R(7,y+2,14,y+2,c['hh']); R(8,y+11,15,y+12,c['skd']); R(3,y+6,3,y+7,c['skin']); R(20,y+6,20,y+7,c['skin'])
        if c.get('jilbab'):
            a,b=c['jilbab']
            if d=='down':
                R(5,y-1,18,y+3,a); R(3,y+1,5,y+15,a); R(18,y+1,20,y+15,b); R(5,y+13,18,y+17,a); R(7,y+18,16,y+18,b); R(6,y+4,17,y+4,b)
            else: R(4,y-1,19,y+16,a); R(18,y,19,y+16,b); R(6,y+17,17,y+18,b); R(3,y+3,3,y+12,a); R(20,y+3,20,y+12,b)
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
    if c.get('jilbab'):
        a,b=c['jilbab']; muka=im.copy(); topeng=Image.new('L',(64,64),0); ImageDraw.Draw(topeng).ellipse((16,16,48,49),fill=255)
        E(8,3,56,58,a); g.polygon([(9,38),(55,38),(60,64),(4,64)],fill=a); g.polygon([(46,40),(55,36),(60,64),(48,64)],fill=b); g.line((22,52,34,63),fill=b,width=2)
        E(14,14,50,51,b); im.paste(muka,(0,0),topeng)
        for y in range(16,50):
            for x in range(16,49):
                if im.getpixel((x,y)) in (c['hair'],c['hh']): im.putpixel((x,y),c['skin'])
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
    if c.get('kumis'): R(26,39,38,40,c['hair']); R(29,48,35,49,c['hair'])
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
# kitab di tikar; makanan tidak boleh dibawa ke asrama
B(132,120,144,129,'2f7a55','4f9f76'); L(133,126,143,126,'f7f1e0'); B(148,124,158,132,'b23a3a','d8553f'); L(149,129,157,129,'f7f1e0')
# koper, ember, sapu, sandal
B(54,164,76,181,'7a4a5e','a56d84','54303f'); R(54,170,76,171,'54303f'); R(61,161,69,163,'2b1e2a'); R(63,170,67,173,'e8c65a')
B(210,182,224,196,'3f86b8','86c3e6','2a5f88'); g.arc((209,176,225,190),180,360,fill=h('8c8c99')); L(230,164,230,192,'c78a52'); L(231,164,231,192,'8d5a3c'); g.polygon([(226,192),(235,192),(237,198),(224,198)],fill=h('e0b34c'))
for x,y,c in((108,188,'c0453a'),(116,191,'2f6f8f'),(166,189,'3f7f5a'),(176,187,'5a4a45')):
    for k in(0,4): R(x+k,y,x+k+2,y+6,c); R(x+k,y+2,x+k+2,y+2,'2b1e2a')
im.save(KELUARAN/'kamar.png'); LANTAI_KAMAR=im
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

# ==== lokasi lain. R, L, dan B menggambar ke im/g yang sedang aktif ====
def kanvas(w,hh,c):
    global im,g
    im=Image.new('RGBA',(w,hh),h(c)); g=ImageDraw.Draw(im)
def gelap(x0,y0,x1,y1,k=.75):
    for y in range(max(0,y0),min(im.height,y1+1)):
        for x in range(max(0,x0),min(im.width,x1+1)):
            p=im.getpixel((x,y)); im.putpixel((x,y),tuple(int(v*k) for v in p[:3])+(255,))
def pohon(x,y):
    g.ellipse((x-15,y-5,x+15,y+4),fill=h('5b8a45')); B(x-3,y-16,x+3,y,'8d5a3c','a8683d')
    for a,b,q in((x-17,y-34,17),(x+1,y-35,17),(x-9,y-46,20)): g.ellipse((a-1,b-1,a+q+1,b+q+1),fill=h('2b1e2a'))
    for a,b,q in((x-17,y-34,17),(x+1,y-35,17),(x-9,y-46,20)): g.ellipse((a,b,a+q,b+q),fill=h('3f7a45')); g.ellipse((a+1,b+1,a+q-5,b+q-6),fill=h('5b9a4f')); g.ellipse((a+3,b+3,a+q-10,b+q-11),fill=h('86bd62'))
def genteng(x0,y0,x1,y1,miring,a='b5532f',b='8f3f25',c='d0703f'):
    for y in range(y0,y1+1):
        k=(y1-y)*miring/(y1-y0); l,r2=int(x0+k),int(x1-k); R(l-1,y,r2+1,y,'2b1e2a'); R(l,y,r2,y,b if (y-y0)%5==4 else a)
        if (y-y0)%5 in(1,2):
            for x in range(l+((y-y0)//5%2)*3,r2,6): im.putpixel((x,y),h(c))
    L(int(x0+miring),y0-1,int(x1-miring),y0-1,'2b1e2a'); L(x0-1,y1+1,x1+1,y1+1,'2b1e2a')
# ---- halaman 640x320
kanvas(640,320,'7fb05b')
for _ in range(1200):
    x,y=random.randint(0,638),random.randint(0,318); c=random.choice(('8dbd66','6f9f4f','75a654')); R(x,y,x+random.randint(0,2),y,c)
def jalan(x0,y0,x1,y1):
    R(x0-1,y0,x1+1,y1,'b58a58'); R(x0,y0,x1,y1,'d0a670')
    for _ in range((x1-x0)*(y1-y0)//40): x,y=random.randint(x0,x1-2),random.randint(y0,y1); R(x,y,x+2,y,random.choice(('c0955f','ddb886')))
R(196,150,404,250,'b58a58'); jalan(198,152,402,248); g.ellipse((280,180,320,220),outline=h('f4e6c4')); L(300,152,300,248,'f4e6c4'); R(200,154,400,154,'f4e6c4'); R(200,246,400,246,'f4e6c4')
jalan(96,98,112,140); jalan(96,126,530,140); jalan(352,106,368,140); jalan(230,140,250,319); jalan(64,234,240,246); jalan(150,140,164,236); jalan(232,98,246,128); jalan(514,102,530,140); jalan(508,140,522,168)
# sawah di selatan dan timur
for x0,y0,x1,y1 in((0,284,222,319),(258,284,639,319),(606,0,639,284)):
    R(x0,y0,x1,y1,'6e432d'); R(x0+1,y0+2,x1,y1,'5d8f9a')
    for y in range(y0+4,y1,5):
        for x in range(x0+3,x1-1,5): L(x,y,x,y-2,'8fd06a'); L(x+1,y,x+1,y-1,'4f9e4a')
    R(x0,(y0+y1)//2,x1,(y0+y1)//2+1,'8d6a3f')
# pagar dan gerbang
for x in list(range(0,222,8))+list(range(260,606,8)): B(x,268,x+5,280,'e9e2cf','fffaf0','bdb39c')
R(0,273,221,274,'bdb39c');R(260,273,606,274,'bdb39c')
for y in range(4,270,8): B(598,y,603,y+6,'e9e2cf','fffaf0','bdb39c')
for x in(220,254): B(x,254,x+7,282,'5f9f7c','b9dcc0','3f7359'); B(x-1,250,x+8,255,'e9f3dc')
# asrama
gelap(24,97,186,101); B(24,56,184,96,'b9dcc0'); R(25,82,183,95,'5f9f7c'); L(25,81,183,81,'e9f3dc'); genteng(16,18,192,58,16)
B(95,66,113,96,'8d5a3c','c78a52','6e432d'); R(98,70,110,93,'6e432d'); im.putpixel((109,82),h('e8c65a')); R(92,97,116,99,'c9b9a0')
for x in(36,62,126,154): B(x,66,x+18,80,'8d5a3c'); R(x+2,68,x+8,78,'9ed8ee'); R(x+10,68,x+16,78,'7cc0dc')
# masjid beratap tumpang
gelap(292,105,430,109); B(296,68,424,104,'f7f1e0'); R(297,92,423,103,'5f9f7c'); L(297,91,423,91,'3f7359')
genteng(284,46,436,70,22,'4c8a63','356b4b','6fb083'); genteng(318,24,402,46,18,'4c8a63','356b4b','6fb083'); B(357,10,363,24,'e8c65a','fff0a8'); g.ellipse((355,5,365,14),fill=h('2b1e2a')); g.ellipse((356,6,364,13),fill=h('e8c65a'))
B(349,74,371,104,'6e432d'); g.pieslice((349,66,371,86),180,360,fill=h('2b1e2a')); g.pieslice((351,68,369,86),180,360,fill=h('6e432d')); R(359,76,361,103,'2b1e2a')
for x in(304,326,378,400): g.pieslice((x,72,x+16,88),180,360,fill=h('2b1e2a')); R(x,80,x+16,90,'2b1e2a'); g.pieslice((x+2,74,x+14,88),180,360,fill=h('9ed8ee')); R(x+2,81,x+14,88,'9ed8ee')
# kamar mandi
gelap(22,233,122,237); B(24,196,120,232,'c4c8cf','dfe3e8','8f95a6'); genteng(18,176,126,198,6,'8f95a6','767c8e','b9bdc9')
for x in(34,64,94): B(x,206,x+14,232,'4f8bb3','79b4d6','3a6a8c'); im.putpixel((x+11,219),h('e8c65a'))
B(128,214,144,234,'3f86b8','86c3e6','2a5f88'); R(130,216,142,218,'bfe6f5')
# jemuran, gawang, pohon
for x in(136,178): B(x,100,x+2,122,'8d5a3c')
L(138,102,178,102,'2b1e2a')
for x,c in((141,'d8553f'),(150,'f4efe2'),(159,'3b4a78'),(168,'2f7a55')): B(x,103,x+7,115,c)
for x in(196,400): B(x,178,x+4,222,'fffaf0')
# teras dengan TV bersama
gelap(202,99,278,103); B(202,60,276,98,'e9e2cf'); R(203,90,275,97,'c98a6a'); L(203,90,275,90,'8f5a3c'); genteng(196,30,282,62,10)
B(228,66,250,82,'4a4038','6b5a4a','2b2522'); R(231,69,244,79,'9ed8ee'); R(232,70,237,72,'e4f6fb'); B(226,82,252,88,'8d5a3c','c78a52')
for x in(204,270): B(x,62,x+4,98,'f7f1e0','ffffff','c9b98f')
# dapur
gelap(462,101,582,105); B(462,56,580,100,'f1dfb8'); R(463,88,579,99,'b5622f'); L(463,87,579,87,'8f3f25'); B(552,8,562,32,'8f95a6','b9bdc9'); genteng(454,26,588,58,14)
B(511,68,533,100,'6e432d'); R(514,71,530,99,'8d5a3c'); L(522,71,522,99,'6e432d')
for x in(472,546): B(x,66,x+26,82,'8d5a3c'); R(x+2,68,x+24,80,'3a2a2a'); R(x+4,74,x+12,80,'b9bdc9'); R(x+15,72,x+22,80,'8f95a6')
# lapangan basket
R(446,166,588,250,'5f6774'); R(447,167,587,249,'8f95a6'); R(449,169,585,247,'9aa1b1')
for a in((452,172,582,244),): g.rectangle(a,outline=h('f4f6fa'))
g.rectangle((496,172,538,204),outline=h('f4f6fa')); g.arc((496,186,538,222),0,180,fill=h('f4f6fa'))
im.save(KELUARAN/'halaman.png')
# ---- dapur 288x208
kanvas(288,208,'2b1e2a')
R(8,4,279,55,'f1dfb8'); R(8,40,279,55,'b5622f'); L(8,39,279,39,'8f3f25'); R(8,4,279,6,'c9a978')
for ty in range(56,200,16):
    for tx in range(8,280,16): c=('c98a6a','bd7d5e')[((tx-8)//16+(ty-56)//16)%2]; R(tx,ty,min(279,tx+15),min(199,ty+15),c); L(tx,min(199,ty+15),min(279,tx+15),min(199,ty+15),'a66a4d')
gelap(8,56,279,59)
R(0,0,7,207,'8f5a3c');R(280,0,287,207,'8f5a3c');R(0,0,287,3,'8f5a3c');R(0,200,127,207,'8f5a3c');R(161,200,287,207,'8f5a3c');R(128,200,160,207,'c98a6a')
B(12,40,88,68,'a89a8a','cfc2b0','7d7064')  # tungku dan dandang
for x in(20,56): R(x+2,56,x+20,66,'2b1e2a'); R(x+5,60,x+17,66,'e8842f'); R(x+8,62,x+14,66,'ffd96a'); B(x,22,x+22,46,'9aa1b1','d5dade','6f7686'); B(x-2,20,x+24,25,'b9bdc9','e4e8ec'); B(x+8,16,x+14,20,'2b1e2a')
B(112,14,176,40,'8d5a3c','c78a52')          # rak piring
for x in range(116,166,9): g.ellipse((x,17,x+7,24),fill=h('fffaf0')); g.ellipse((x+2,19,x+5,22),fill=h('b9dcc0'))
L(113,27,175,27,'6e432d')
for x in range(116,170,9): B(x,30,x+5,37,'79b4d6','c4e6f0')
B(196,44,274,70,'8d5a3c','d39a5e','6e432d') # meja lauk
for x,c in((202,'e0b34c'),(226,'4c9a4c'),(250,'b5622f')): g.ellipse((x,42,x+18,54),fill=h('2b1e2a')); g.ellipse((x+1,43,x+17,53),fill=h('d5dade')); g.ellipse((x+3,44,x+15,51),fill=h(c))
def tikar(x0,y0,x1,y1):
    R(x0-1,y0-1,x1+1,y1+1,'2b1e2a')
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            a,b=(x-x0)//3,(y-y0)//3; c='e3c581' if (a+b)%2 else 'd3b06a'
            if x<x0+3 or x>x1-3 or y<y0+3 or y>y1-3: c='b5472f' if (a+b)%3 else 'e8d9a0'
            im.putpixel((x,y),h(c))
for x in(24,112,200): tikar(x,92,x+64,120); tikar(x,150,x+64,178)
im.save(KELUARAN/'dapur.png')
# ---- teras 288x208, TV bersama di atas lemari
kanvas(288,208,'7fb05b')
for _ in range(300): x,y=random.randint(0,286),random.randint(0,207); R(x,y,x+1,y,random.choice(('8dbd66','6f9f4f')))
R(20,0,267,57,'2b1e2a'); R(21,0,266,56,'f7f1e0'); R(21,40,266,56,'5f9f7c'); L(21,39,266,39,'3f7359')
for x in(34,214): B(x,8,x+40,34,'8d5a3c','c78a52'); R(x+3,11,x+18,31,'9ed8ee'); R(x+22,11,x+37,31,'7cc0dc')
for ty in range(58,184,14):
    for tx in range(20,268,14): c=('d9c3a0','cdb48f')[((tx-20)//14+(ty-58)//14)%2]; R(tx,ty,min(267,tx+13),min(183,ty+13),c); L(tx,min(183,ty+13),min(267,tx+13),min(183,ty+13),'b89f7a')
R(20,184,267,191,'a58a66'); R(20,184,267,184,'e9dcc0'); L(20,192,267,192,'2b1e2a'); R(112,192,175,199,'b89f7a'); L(112,200,175,200,'2b1e2a')
gelap(20,58,267,61)
B(118,38,170,66,'8d5a3c','c78a52','6e432d'); L(144,40,144,65,'6e432d'); R(140,52,141,54,'e8c65a'); R(147,52,148,54,'e8c65a')
B(122,8,166,38,'4a4038','6b5a4a','2b2522'); R(126,12,153,34,'2b1e2a'); R(127,13,152,33,'9ed8ee'); R(129,15,136,18,'e4f6fb'); R(158,13,162,16,'e8c65a'); R(158,20,162,21,'8f95a6'); R(158,24,162,25,'8f95a6'); L(140,8,132,0,'8f95a6'); L(146,8,156,0,'8f95a6')
for x in(20,256): B(x,60,x+11,186,'e9f3dc','ffffff','b9dcc0'); B(x-2,180,x+13,190,'5f9f7c')
for x in(4,274): B(x,150,x+9,162,'b5622f','d0703f'); g.ellipse((x-3,136,x+12,152),fill=h('3f7a45')); g.ellipse((x,138,x+8,146),fill=h('86bd62'))
im.save(KELUARAN/'teras.png')
# ---- masjid 288x208
kanvas(288,208,'2b1e2a')
R(8,4,279,55,'f7f1e0'); R(8,40,279,55,'5f9f7c'); R(8,39,279,39,'3f7359'); R(8,4,279,6,'c9b98f')
for i,y in enumerate(range(56,200,24)):
    R(8,y,279,y+23,('2f7a55','35855d')[i%2]); R(8,y,279,y+1,'e8c65a'); R(8,y+22,279,y+22,'1f553f')
    for x in range(20,276,24): g.polygon([(x,y+12),(x+5,y+6),(x+10,y+12),(x+5,y+18)],fill=h('4f9f76')); im.putpixel((x+5,y+12),h('e8c65a'))
gelap(8,56,279,60)
R(0,0,7,207,'3f7359');R(280,0,287,207,'3f7359');R(0,0,287,3,'3f7359');R(0,200,127,207,'3f7359');R(161,200,287,207,'3f7359');R(128,200,160,207,'8d5a3c');L(8,200,127,200,'2b1e2a');L(161,200,279,200,'2b1e2a')
g.pieslice((118,2,170,54),180,360,fill=h('2b1e2a')); R(118,28,170,56,'2b1e2a'); g.pieslice((121,5,167,51),180,360,fill=h('e8c65a')); R(121,28,167,55,'e8c65a'); g.pieslice((126,10,162,46),180,360,fill=h('3f7359')); R(126,28,162,55,'3f7359'); R(130,46,158,58,'a83c30'); R(131,47,157,49,'d8553f')
for x in(36,74,196,234): g.pieslice((x,10,x+20,30),180,360,fill=h('2b1e2a')); R(x,20,x+20,36,'2b1e2a'); g.pieslice((x+2,12,x+18,28),180,360,fill=h('9ed8ee')); R(x+2,21,x+18,34,'9ed8ee'); L(x+10,12,x+10,34,'2b1e2a')
B(180,38,194,62,'8d5a3c','c78a52','6e432d'); B(178,34,196,42,'a8683d','d39a5e')
g.ellipse((14,50,50,86),fill=h('2b1e2a')); g.ellipse((16,52,48,84),fill=h('8d5a3c')); g.ellipse((20,56,44,80),fill=h('efe0b0')); R(12,80,16,92,'6e432d'); R(48,80,52,92,'6e432d')
B(244,52,274,74,'a8683d','d39a5e','6e432d')
for i,c in enumerate(('2f7a55','b23a3a','2f6f8f','e0b34c','2f7a55','6b4a8a')): B(247+i*4,56,250+i*4,70,c)
for x in(76,204): gelap(x-1,150,x+14,154); B(x,78,x+12,150,'f7f1e0','ffffff','c9b98f'); R(x+9,80,x+11,148,'d9d2bf'); B(x-2,74,x+14,80,'e8c65a'); B(x-2,146,x+14,152,'e8c65a')
im.save(KELUARAN/'masjid.png')
# ---- kamar mandi 288x208
kanvas(288,208,'2b1e2a')
R(8,4,279,71,'d5dade')
for y in range(4,72,8):
    for x in range(8+(y//8%2)*8,280,16): R(x,y,x,y+7,'bcc3ca')
    R(8,y,279,y,'bcc3ca')
R(8,60,279,71,'8f95a6'); R(8,4,279,8,'8f95a6')
for ty in range(72,200,12):
    for tx in range(8,280,12): c=('a9b3b8','9fa9af')[((tx-8)//12+(ty-72)//12)%2]; R(tx,ty,min(279,tx+11),ty+11,c); L(tx,ty+11,min(279,tx+11),ty+11,'8a959c')
gelap(8,72,279,75)
for x,y,w in((100,128,40),(190,104,30),(60,170,46),(170,176,36)): g.ellipse((x,y,x+w,y+8),fill=h('8fc3d6')); g.ellipse((x+4,y+2,x+w-14,y+4),fill=h('c4e6f0'))
R(0,0,7,207,'6f7686');R(280,0,287,207,'6f7686');R(0,0,287,3,'6f7686');R(0,200,127,207,'6f7686');R(161,200,287,207,'6f7686');R(128,200,160,207,'8a959c')
for x in(50,132,214): B(x-2,16,x+26,72,'6e7a8a'); B(x,18,x+24,72,'4f8bb3','79b4d6','3a6a8c'); B(x+4,24,x+20,42,'5f9bc2','8fc6e4'); B(x+4,46,x+20,66,'5f9bc2','8fc6e4'); R(x+20,44,x+22,46,'e8c65a')
B(10,150,46,190,'b9bdc9','dfe3e8','8f95a6'); R(13,153,43,178,'4fa3c4'); R(15,155,30,156,'c4e6f0'); R(24,164,38,165,'8fd0e4')
B(248,84,274,92,'8d5a3c','c78a52'); B(251,74,256,84,'d8553f'); B(259,72,264,84,'4c9a6a'); B(267,78,272,84,'f4efe2')
for x,c in((92,'f4efe2'),(100,'e0b34c'),(186,'79b4d6'),(194,'d8553f')): B(x,30,x+6,50,c)
B(236,176,250,190,'d8553f','f08a6a','a83c30'); g.arc((235,170,251,184),180,360,fill=h('8c8c99'))
im.save(KELUARAN/'kamar-mandi.png')
# ---- pohon dipisah supaya tokoh bisa berjalan di belakangnya; titik tanah di (24, 56)
kanvas(48,64,'000000'); im.paste((0,0,0,0),(0,0,48,64)); pohon(24,56); im.save(KELUARAN/'pohon.png')
# ---- benda kecil
d=new(34,25); q=ImageDraw.Draw(d); q.ellipse((1,1,31,23),fill=h('b9bdc9')); q.ellipse((3,2,29,20),fill=h('8f95a6')); q.ellipse((5,1,27,17),fill=h('fffaf0')); q.ellipse((8,2,20,10),fill=h('ffffff')); q.rectangle((19,7,25,12),fill=h('b5622f')); q.line((19,7,25,7),fill=h('e08a4a')); q.rectangle((8,10,12,12),fill=h('4c9a4c')); q.rectangle((10,8,13,10),fill=h('c0392b')); outline(d).save(KELUARAN/'nampan.png')
d=new(16,11); q=ImageDraw.Draw(d); q.ellipse((1,2,14,9),fill=h('d5dade')); q.ellipse((3,1,12,6),fill=h('fffaf0')); q.rectangle((8,3,11,5),fill=h('b5622f')); outline(d).save(KELUARAN/'piring.png')
d=new(26,20); q=ImageDraw.Draw(d); q.rectangle((1,6,24,18),fill=h('4a4038')); q.line((1,6,24,6),fill=h('8d7a68')); q.ellipse((3,8,11,16),fill=h('1f1a18')); q.ellipse((5,10,9,14),fill=h('8f95a6')); q.rectangle((14,9,22,11),fill=h('e8c65a')); q.rectangle((14,14,16,16),fill=h('d5dade')); q.rectangle((19,14,21,16),fill=h('d5dade')); q.line((20,5,24,1),fill=h('b9bdc9')); outline(d).save(KELUARAN/'radio.png')
for nama,dasar,garis in(('bola','f7f1e0','2b1e2a'),('bola-basket','d8773a','6e3218')):
    d=new(11,11); q=ImageDraw.Draw(d); q.ellipse((1,1,9,9),fill=h(dasar)); q.line((5,1,5,9),fill=h(garis)); q.line((1,5,9,5),fill=h(garis))
    if nama=='bola': q.rectangle((1,1,9,9),fill=(0,0,0,0)); q.ellipse((1,1,9,9),fill=h(dasar)); q.rectangle((4,4,6,6),fill=h(garis)); q.point([(5,1),(1,5),(9,5),(3,9),(7,9)],fill=h(garis))
    outline(d).save(KELUARAN/(nama+'.png'))
for nama in('hidup','mati'):
    d=new(16,14); q=ImageDraw.Draw(d); t=h('2b1e2a'); q.rectangle((0,5,3,9),fill=t); q.polygon([(3,5),(7,1),(7,13),(3,9)],fill=t)
    if nama=='hidup': q.arc((5,3,11,11),-60,60,fill=t); q.arc((4,0,15,14),-55,55,fill=t)
    else: q.line((10,4,15,10),fill=h('a83c30'),width=2); q.line((15,4,10,10),fill=h('a83c30'),width=2)
    d.save(KELUARAN/f'suara-{nama}.png')
kanvas(40,64,'000000'); im.paste((0,0,0,0),(0,0,40,64))  # ring basket; titik tanah di (20, 60)
B(18,20,22,60,'8f95a6','d5dade'); B(4,2,36,26,'fffaf0'); g.rectangle((13,11,27,21),outline=h('d8553f')); R(13,24,27,25,'d8553f')
for x in(14,18,22,26): L(x,26,16+(x-14)//2,34,'f4efe2')
L(15,30,25,30,'f4efe2'); im.save(KELUARAN/'ring.png')
d=new(14,9); q=ImageDraw.Draw(d); q.ellipse((1,2,12,8),fill=h('b9a08a')); q.ellipse((3,1,9,6),fill=h('d9c6b0')); q.point([(2,1),(12,2),(6,0)],fill=h('8a7360')); outline(d).save(KELUARAN/'debu.png')
d=new(11,10); q=ImageDraw.Draw(d); q.polygon([(1,1),(9,1),(9,4),(5,8),(1,4)],fill=h('e8c65a')); q.line((1,1,9,1),fill=h('fff0a8')); outline(d).save(KELUARAN/'tanda.png')
d=Image.new('RGBA',(32,32),h('3f7359')); d.alpha_composite(portrait(CH['pemain'],'senyum').resize((32,32),0)); d.resize((256,256),0).save(KELUARAN/'ikon.png')
# ikon Android: latar 432 px, tokoh di bagian tengah yang tidak terpotong bentuk ikon
d.resize((192,192),0).save(KELUARAN/'ikon-android.png')
Image.new('RGBA',(432,432),h('3f7359')).save(KELUARAN/'ikon-latar.png')
d=new(432,432); d.alpha_composite(portrait(CH['pemain'],'senyum').resize((256,256),0),(88,92)); d.save(KELUARAN/'ikon-depan.png')
m=Image.new('RGBA',(432,432),(0,0,0,0)); terang=d.convert('L').point(lambda v:255 if v>70 else 0); terang.paste(255,(0,0,432,228)); terang.paste(255,(0,296,432,432)); terang.paste(255,(0,0,150,432)); terang.paste(255,(290,0,432,432))
m.paste((255,255,255,255),(0,0),Image.composite(terang,Image.new('L',d.size,0),d.getchannel('A'))); m.save(KELUARAN/'ikon-siluet.png')

# ---- kelas 288x208
kanvas(288,208,'2b1e2a')
R(8,4,279,55,'efe6cf'); R(8,40,279,55,'6f9fb5'); L(8,39,279,39,'4f7d94'); R(8,4,279,6,'c9b98f')
for ty in range(56,200,12):
    for tx in range(8,280,24): c=('b98d62','c4976b')[((tx-8)//24+(ty-56)//12)%2]; R(tx,ty,min(279,tx+23),ty+11,c); L(tx,ty+11,min(279,tx+23),ty+11,'9c734d')
gelap(8,56,279,60)
R(0,0,7,207,'4f7d94');R(280,0,287,207,'4f7d94');R(0,0,287,3,'4f7d94');R(0,200,127,207,'4f7d94');R(161,200,287,207,'4f7d94');R(128,200,160,207,'b98d62');L(8,200,127,200,'2b1e2a');L(161,200,279,200,'2b1e2a')
B(88,9,200,45,'8d5a3c','c78a52','6e432d'); R(91,12,197,42,'2b1e2a'); R(92,13,196,41,'35594a')  # papan tulis
for a,b,c in((100,18,34),(100,23,50),(100,28,42),(150,18,30),(150,23,18)): L(a,b,a+c,b,'cfe0d2')
g.ellipse((166,27,180,37),outline=h('cfe0d2')); R(120,46,134,48,'f7f1e0'); R(150,46,160,49,'8d5a3c')
for x in(18,50,212,244): B(x,10,x+24,34,'8d5a3c','c78a52'); R(x+3,13,x+11,31,'9ed8ee'); R(x+14,13,x+21,31,'7cc0dc')
B(214,56,262,74,'b0713f','e0a868','7d4b2f'); B(222,56,234,64,'f7f1e0'); B(244,53,250,62,'d8553f')
for y in(98,146):
    for x in(24,90,162,228):
        gelap(x+1,y+15,x+37,y+18); B(x,y,x+36,y+14,'c98d55','e8b87a','8d5a3c'); R(x+2,y+11,x+34,y+13,'9b5e38')
        B(x+6,y+2,x+16,y+9,'f7f1e0'); L(x+11,y+3,x+11,y+8,'b7ae9f'); L(x+20,y+4,x+27,y+7,'e8c65a')
im.save(KELUARAN/'kelas.png')
# ---- rumah 288x208: ruang tamu
kanvas(288,208,'2b1e2a')
R(8,4,279,55,'f3dcc0'); R(8,44,279,55,'c98a6a'); L(8,43,279,43,'9c6348'); R(8,4,279,6,'c9a978')
for x in range(20,276,16): L(x,8,x,42,'ead0b0')
for ty in range(56,200,18):
    for tx in range(8,280,18): c=('e2d6c0','d6c8ae')[((tx-8)//18+(ty-56)//18)%2]; R(tx,ty,min(279,tx+17),min(199,ty+17),c); L(tx,min(199,ty+17),min(279,tx+17),min(199,ty+17),'bfae90')
gelap(8,56,279,60)
R(0,0,7,207,'9c6348');R(280,0,287,207,'9c6348');R(0,0,287,3,'9c6348');R(0,200,127,207,'9c6348');R(161,200,287,207,'9c6348');R(128,200,160,207,'d6c8ae');L(8,200,127,200,'2b1e2a');L(161,200,279,200,'2b1e2a')
B(28,10,70,38,'8d5a3c','c78a52'); R(31,13,47,35,'9ed8ee'); R(51,13,67,35,'7cc0dc'); R(26,8,33,40,'d8553f'); R(65,8,72,40,'d8553f')
B(118,12,136,34,'e8c65a','fff0a8'); R(121,15,133,31,'9ed8ee'); g.ellipse((123,18,127,23),fill=h('b8688a')); g.ellipse((128,18,132,23),fill=h('3b4a78')); R(123,24,132,31,'5f9f7c')
B(150,14,166,32,'8d5a3c'); g.ellipse((152,16,164,28),fill=h('f7f1e0')); L(158,22,158,18,'2b1e2a'); L(158,22,161,22,'c0453a')
B(200,16,250,66,'a8683d','d39a5e','6e432d')  # lemari pajangan
for y in(20,36): R(204,y,246,y+12,'5a3a2a')
for x,c in((207,'79b4d6'),(217,'f7f1e0'),(227,'e0b34c'),(237,'79b4d6')): B(x,24,x+6,32,c); B(x,40,x+6,48,'f7f1e0' if c!='f7f1e0' else '4c9a6a')
B(20,84,46,142,'b5622f','d8864a','8f3f25'); R(26,90,43,136,'e0b34c'); L(26,113,43,113,'b5622f')  # kursi rotan
B(242,84,268,142,'b5622f','d8864a','8f3f25'); R(245,90,262,136,'e0b34c'); L(245,113,262,113,'b5622f')
tikar(88,92,200,150)
g.ellipse((122,106,166,134),fill=h('2b1e2a')); g.ellipse((123,107,165,133),fill=h('d5dade'))
for x,y,c in((128,110,'fffaf0'),(146,110,'b5622f'),(137,120,'4c9a4c')): g.ellipse((x,y,x+14,y+10),fill=h('8f95a6')); g.ellipse((x+1,y+1,x+13,y+8),fill=h(c))
im.save(KELUARAN/'rumah.png')
# ---- warung koperasi; titik tanah di (24, 46)
kanvas(48,48,'000000'); im.paste((0,0,0,0),(0,0,48,48))
B(5,16,8,46,'8d5a3c'); B(39,16,42,46,'8d5a3c'); B(8,18,39,30,'5a3a2a'); B(4,29,43,45,'c98d55','e8b87a','8d5a3c'); R(6,37,41,37,'9b5e38')
for x,c in((11,'d8553f'),(17,'79b4d6'),(23,'e8c65a'),(29,'4c9a6a'),(34,'f7f1e0')): B(x,22,x+4,29,c)
for i in range(6): R(2+i*7+1,6,2+i*7+7,17,('d8553f','f7f1e0')[i%2]); R(2+i*7+1,16,2+i*7+7,18,('a83c30','cfc7b8')[i%2])
g.rectangle((2,5,45,18),outline=h('2b1e2a')); im.save(KELUARAN/'koperasi.png')
d=new(10,16); q=ImageDraw.Draw(d); q.rectangle((3,7,6,13),fill=h('fffaf0')); q.rectangle((1,13,8,14),fill=h('8f95a6')); q.polygon([(4,1),(6,4),(5,6),(3,5)],fill=h('ffb84a')); q.point((4,4),fill=h('fff6c0')); outline(d).save(KELUARAN/'lilin.png')
d=new(16,12); q=ImageDraw.Draw(d); q.rectangle((1,1,14,10),fill=h('f7f1e0')); q.line((1,1,8,6),fill=h('b7ae9f')); q.line((14,1,8,6),fill=h('b7ae9f')); q.rectangle((11,7,13,9),fill=h('c0453a')); outline(d).save(KELUARAN/'surat.png')
