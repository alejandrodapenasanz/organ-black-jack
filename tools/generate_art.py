"""Rebuild original H5 bitmap lettering, card faces, displays and procedural audio.
Python standard library only. Does not edit the imagegen material atlas.
"""
from pathlib import Path
import math, random, struct, wave, zlib, unicodedata
OUT=Path(__file__).resolve().parents[1]/"assets"
GLYPHS={
"A":["01110","10001","10001","11111","10001","10001","10001"],
"B":["11110","10001","10001","11110","10001","10001","11110"],
"C":["01111","10000","10000","10000","10000","10000","01111"],
"D":["11110","10001","10001","10001","10001","10001","11110"],
"E":["11111","10000","10000","11110","10000","10000","11111"],
"F":["11111","10000","10000","11110","10000","10000","10000"],
"G":["01111","10000","10000","10111","10001","10001","01111"],
"H":["10001","10001","10001","11111","10001","10001","10001"],
"I":["111","010","010","010","010","010","111"],
"J":["00111","00010","00010","00010","10010","10010","01100"],
"K":["10001","10010","10100","11000","10100","10010","10001"],
"L":["10000","10000","10000","10000","10000","10000","11111"],
"M":["10001","11011","10101","10101","10001","10001","10001"],
"N":["10001","11001","10101","10011","10001","10001","10001"],
"O":["01110","10001","10001","10001","10001","10001","01110"],
"P":["11110","10001","10001","11110","10000","10000","10000"],
"Q":["01110","10001","10001","10001","10101","10010","01101"],
"R":["11110","10001","10001","11110","10100","10010","10001"],
"S":["01111","10000","10000","01110","00001","00001","11110"],
"T":["11111","00100","00100","00100","00100","00100","00100"],
"U":["10001","10001","10001","10001","10001","10001","01110"],
"V":["10001","10001","10001","10001","10001","01010","00100"],
"W":["10001","10001","10001","10101","10101","11011","10001"],
"X":["10001","10001","01010","00100","01010","10001","10001"],
"Y":["10001","10001","01010","00100","00100","00100","00100"],
"Z":["11111","00001","00010","00100","01000","10000","11111"],
"0":["01110","10001","10011","10101","11001","10001","01110"],
"1":["010","110","010","010","010","010","111"],
"2":["01110","10001","00001","00010","00100","01000","11111"],
"3":["11110","00001","00001","01110","00001","00001","11110"],
"4":["00010","00110","01010","10010","11111","00010","00010"],
"5":["11111","10000","10000","11110","00001","00001","11110"],
"6":["01110","10000","10000","11110","10001","10001","01110"],
"7":["11111","00001","00010","00100","01000","01000","01000"],
"8":["01110","10001","10001","01110","10001","10001","01110"],
"9":["01110","10001","10001","01111","00001","00001","01110"],
"+":["00000","00100","00100","11111","00100","00100","00000"],
"-":["00000","00000","00000","11111","00000","00000","00000"],
".":["000","000","000","000","000","010","010"],
":":["000","010","010","000","010","010","000"],
"/":["00001","00001","00010","00100","01000","10000","10000"],
"#":["01010","11111","01010","01010","11111","01010","00000"],
"?":["01110","10001","00001","00010","00100","00000","00100"],
"%":["11001","11010","00100","00100","01011","10011","00000"],
"(":["001","010","100","100","100","010","001"],
")":["100","010","001","001","001","010","100"],
"·":["000","000","000","010","000","000","000"],
"→":["00000","00100","00010","11111","00010","00100","00000"],
" ":["000"]*7,
}
def glyph(ch):
    ch={"−":"-","—":"-","…":".","✓":"V"}.get(ch,ch)
    base=unicodedata.normalize("NFD",ch.upper())[0]
    return GLYPHS.get(base,GLYPHS.get(ch,GLYPHS["?"]))
class Canvas:
    def __init__(self,w,h,color=(0,0,0,0)): self.w=w;self.h=h;self.p=[color]*(w*h)
    def pixel(self,x,y,c):
        if 0<=x<self.w and 0<=y<self.h:self.p[y*self.w+x]=c
    def rect(self,x,y,w,h,c):
        for yy in range(max(0,y),min(self.h,y+h)):
            for xx in range(max(0,x),min(self.w,x+w)):self.pixel(xx,yy,c)
    def text(self,text,x,y,color,scale=1):
        for ch in text:
            g=glyph(ch)
            for yy,row in enumerate(g):
                for xx,v in enumerate(row):
                    if v=="1":self.rect(x+xx*scale,y+yy*scale,scale,scale,color)
            x+=(len(g[0])+1)*scale
    def line(self,a,b,c):
        dx,dy=b[0]-a[0],b[1]-a[1];count=max(abs(dx),abs(dy),1)
        for i in range(count+1):self.pixel(round(a[0]+dx*i/count),round(a[1]+dy*i/count),c)
    def save(self,path):
        path.parent.mkdir(parents=True,exist_ok=True)
        def chunk(n,d):return struct.pack(">I",len(d))+n+d+struct.pack(">I",zlib.crc32(n+d)&0xffffffff)
        raw=b"".join(b"\x00"+bytes(v for c in self.p[y*self.w:(y+1)*self.w] for v in c) for y in range(self.h))
        path.write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",self.w,self.h,8,6,0,0,0))+chunk(b"IDAT",zlib.compress(raw,9))+chunk(b"IEND",b""))
def font():
    chars=list(dict.fromkeys(chr(i) for i in range(32,256)))+list("−—→…✓")
    page=Canvas(256,128)
    rows=[]
    for i,ch in enumerate(chars):
        x=(i%32)*8;y=(i//32)*12
        g=glyph("-" if ch=="−" else ch)
        page.text(ch,x,y+2,(255,255,255,255))
        if unicodedata.normalize("NFD",ch)!=ch:
            page.pixel(x+2,y,(255,255,255,255));page.pixel(x+3,y+1,(255,255,255,255))
        rows.append(f"char id={ord(ch)} x={x} y={y} width=7 height=11 xoffset=0 yoffset=0 xadvance={len(g[0])+1} page=0 chnl=15")
    page.save(OUT/"fonts/terminal.png")
    data='info face="Operating Terminal" size=11 bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1\ncommon lineHeight=12 base=10 scaleW=256 scaleH=128 pages=1 packed=0\npage id=0 file="terminal.png"\nchars count=%d\n'%len(rows)
    (OUT/"fonts/terminal.fnt").write_text(data+"\n".join(rows),encoding="utf-8")
def suit(c,cx,cy,s,index,ink):
    for y in range(-s,s+1):
        for x in range(-s,s+1):
            nx=x/s;ny=y/s
            draw=False
            if index==0: # clubs
                draw=(nx*nx+(ny+.42)**2<.25 or (nx-.43)**2+(ny-.1)**2<.23 or (nx+.43)**2+(ny-.1)**2<.23 or abs(nx)<.17 and .05<ny<.95)
            elif index==1: # diamonds
                draw=abs(nx)+abs(ny)<1
            elif index==2: # hearts
                draw=((nx-.34)**2+(ny+.3)**2<.3 or (nx+.34)**2+(ny+.3)**2<.3 or ny>-.1 and abs(nx)<.85-ny)
            else: # spades
                draw=ny<.3 and abs(nx)<ny+1 or (nx-.3)**2+(ny-.22)**2<.2 or (nx+.3)**2+(ny-.22)**2<.2 or abs(nx)<.15 and .1<ny<1
            if draw:c.pixel(cx+x,cy+y,ink)
def cards():
    for i in range(53):
        c=Canvas(96,136);rng=random.Random(i+332)
        for y in range(c.h):
            for x in range(c.w):
                n=rng.randrange(-10,7);edge=min(x,y,c.w-1-x,c.h-1-y)
                stain=18 if edge<3 else 0
                base=(197,184,149) if i<52 else (76,43,32)
                c.pixel(x,y,tuple(max(0,v+n-stain) for v in base)+(255,))
        ink=(139,40,31,255) if i//13 in (1,2) else (24,31,27,255)
        if i<52:
            rank=["A","2","3","4","5","6","7","8","9","10","J","Q","K"][i%13]
            c.text(rank,8,8,ink,3);suit(c,16,43,7,i//13,ink)
            suit(c,48,70,24,i//13,ink)
            c.text(rank,64,110,ink,2);suit(c,77,99,7,i//13,ink)
        else:
            for k in range(5,12,3):
                c.line((k,k),(95-k,k),(153,113,78,255));c.line((k,135-k),(95-k,135-k),(153,113,78,255))
                c.line((k,k),(k,135-k),(153,113,78,255));c.line((95-k,k),(95-k,135-k),(153,113,78,255))
            for y in range(18,120,6):
                for x in range(18,80,6):
                    if (x+y)%12==0:c.rect(x,y,2,2,(141,95,63,255))
            c.text("OB",31,61,(206,172,119,255),3)
        c.save(OUT/("cards/card_%02d.png"%i))
def monitor():
    c=Canvas(256,160,(5,22,18,255))
    for y in range(0,160,12):c.line((0,y),(255,y),(20,43,33,255))
    for x in range(0,256,12):c.line((x,0),(x,159),(20,43,33,255))
    for x in range(12,192):
        k=x%48;y=68
        if k in range(19,22):y=68-(k-18)*12
        elif k in range(22,25):y=32+(k-21)*20
        elif k in range(25,28):y=92-(k-24)*8
        c.line((x,y),(x+1,68 if k==27 else y),(100,190,141,255))
    c.text("72",207,27,(127,205,158,255),3);c.text("98",207,66,(127,205,158,255),3)
    c.text("OR-01",12,12,(126,181,142,255),2);c.text("SINCRONIA",12,138,(67,119,88,255),1)
    c.save(OUT/"textures/monitor.png")
def sounds():
    rate=22050
    for name,seconds in [("card",.19),("chip",.35),("relay",.13),("servo",.55),("room",6.0)]:
        rng=random.Random(195+len(name));samples=[];last=0
        for i in range(int(rate*seconds)):
            t=i/rate;u=t/seconds;n=rng.uniform(-1,1);last=.9*last+.1*n
            if name=="card":v=(n-last)*.13*math.sin(math.pi*u)**2*(.6+.4*math.sin(t*90))
            elif name=="chip":v=.18*math.exp(-t*14)*(math.sin(t*2*math.pi*1530)+.35*math.sin(t*2*math.pi*2571))
            elif name=="relay":v=.08*math.exp(-t*40)*(math.sin(t*2*math.pi*830)+n)
            elif name=="servo":v=.08*math.sin(math.pi*u)**2*(math.sin(t*2*math.pi*112)+.35*math.sin(t*2*math.pi*337)+last)
            else:v=.045*(math.sin(t*2*math.pi*50)+.2*math.sin(t*2*math.pi*101))+.05*last
            samples.append(round(max(-.9,min(.9,v))*32767))
        p=OUT/("audio/"+name+".wav");p.parent.mkdir(parents=True,exist_ok=True)
        with wave.open(str(p),"wb") as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes(struct.pack("<%dh"%len(samples),*samples))
def panels():
    for name,base,edge in [('panel',(17,24,22),(94,94,74)),('button',(32,40,34),(138,126,91)),('active',(75,68,42),(193,156,88))]:
        c=Canvas(96,64);rng=random.Random(190)
        for y in range(64):
            for x in range(96):
                distance=min(x,y,95-x,63-y);n=rng.randrange(-4,5)
                color=edge if distance in [1,4] else base
                if distance==2:color=tuple(int(v*.45) for v in edge)
                c.pixel(x,y,tuple(max(0,min(255,v+n)) for v in color)+(255,))
        for x in [8,87]:
            for y in [8,55]:
                c.rect(x-1,y-1,3,3,edge+(255,));c.pixel(x,y,(24,28,22,255))
        c.save(OUT/('ui/'+name+'.png'))
if __name__=="__main__":
    font();cards();monitor();sounds();panels()
    print("Original H5 assets generated: bitmap font, 53 card faces/backs, CRT, 5 WAV.")

