import math, sys
from PIL import Image, ImageDraw, ImageFilter
S=4096; out=sys.argv[1]
img=Image.new("RGB",(S,S))
# vertical gradient: deep navy -> near black
top=(28,42,78); bot=(6,8,16)
d=ImageDraw.Draw(img)
for y in range(S):
    t=y/(S-1); t=t*t*(3-2*t)
    d.line([(0,y),(S,y)],fill=tuple(int(top[i]+(bot[i]-top[i])*t) for i in range(3)))
cx,cy=S*0.47,S*0.53; R=S*0.30
# sun glow (top-right, behind ring)
sx,sy=S*0.70,S*0.30; sr=S*0.13
glow=Image.new("L",(S,S),0); gd=ImageDraw.Draw(glow)
gd.ellipse([sx-sr*2.1,sy-sr*2.1,sx+sr*2.1,sy+sr*2.1],fill=120)
glow=glow.filter(ImageFilter.GaussianBlur(S*0.06))
img=Image.composite(Image.new("RGB",(S,S),(255,150,60)),img,glow)
d=ImageDraw.Draw(img)
# sun disc with warm gradient
sun=Image.new("RGB",(S,S)); sd=ImageDraw.Draw(sun)
for i in range(int(sr*2)):
    t=i/(sr*2); c=(255,int(196-70*t),int(92-50*t))
    sd.line([(0,sy-sr+i),(S,sy-sr+i)],fill=c)
m=Image.new("L",(S,S),0); ImageDraw.Draw(m).ellipse([sx-sr,sy-sr,sx+sr,sy+sr],fill=255)
img.paste(sun,(0,0),m)
d=ImageDraw.Draw(img)
# dark disc for clock face (occludes part of sun) + ring
d.ellipse([cx-R,cy-R,cx+R,cy+R],fill=(10,14,26))
w=int(S*0.022)
d.ellipse([cx-R,cy-R,cx+R,cy+R],outline=(240,242,248),width=w)
# hour ticks
for k in range(12):
    a=math.radians(k*30); r1=R*0.80; r2=R*(0.70 if k%3==0 else 0.75)
    d.line([(cx+r1*math.sin(a),cy-r1*math.cos(a)),(cx+r2*math.sin(a),cy-r2*math.cos(a))],
           fill=(240,242,248) if k%3==0 else (130,140,165),width=int(S*(0.014 if k%3==0 else 0.008)))
def hand(angle,length,width,col):
    a=math.radians(angle); ex,ey=cx+length*math.sin(a),cy-length*math.cos(a)
    d.line([(cx,cy),(ex,ey)],fill=col,width=width)
    r=width/2; d.ellipse([ex-r,ey-r,ex+r,ey+r],fill=col)
hand(10*30+9*0.5*0+5,R*0.42,int(S*0.026),(240,242,248))   # hour ~10:10
hand(60,R*0.62,int(S*0.018),(240,242,248))                 # minute
hand(60,R*0.62,int(S*0.006),(255,160,70))
r=S*0.022; d.ellipse([cx-r,cy-r,cx+r,cy+r],fill=(255,160,70))
img.resize((1024,1024),Image.LANCZOS).save(out)
