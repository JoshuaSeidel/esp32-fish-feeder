from PIL import Image, ImageDraw, ImageFont, ImageChops, ImageOps
import textwrap, base64
W,H,M=1700,2200,110
def F(s,b=True): return ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial%s.ttf"%(" Bold" if b else ""), s)
def crop(p):
    im=Image.open(p).convert("RGB"); bg=Image.new("RGB",im.size,im.getpixel((2,2)))
    bb=ImageChops.difference(im,bg).convert("L").point(lambda v:255 if v>12 else 0).getbbox()
    return ImageOps.expand(im.crop(bb),border=30,fill=im.getpixel((2,2)))
def page(title,n,sub=None):
    p=Image.new("RGB",(W,H),"white"); d=ImageDraw.Draw(p)
    d.text((M,70),title,fill="black",font=F(62)); d.line([M,160,W-M,160],fill=(40,110,170),width=5)
    if sub: d.text((M,180),sub,fill=(90,90,90),font=F(34,False))
    d.text((W-M-420,H-80),f"Fish feeder - look concepts  ·  page {n}",fill=(140,140,140),font=F(26,False)); return p,d
def row(p,files,y,h,labels=None):
    ims=[crop(f) for f in files]; ims=[i.resize((int(i.width*h/i.height),h),Image.LANCZOS) for i in ims]
    tot=sum(i.width for i in ims)+30*(len(ims)-1)
    if tot>W-2*M:
        s=(W-2*M)/tot; ims=[i.resize((int(i.width*s),int(i.height*s)),Image.LANCZOS) for i in ims]; tot=W-2*M
    x=(W-tot)//2; d=ImageDraw.Draw(p)
    for k,i in enumerate(ims):
        p.paste(i,(x,y))
        if labels: d.text((x+8,y+i.height+8),labels[k],fill=(70,70,70),font=F(28,False))
        x+=i.width+30
    return y+max(i.height for i in ims)+(50 if labels else 0)
def para(d,y,t,size=34,b=False,wrap=78,col=(40,40,40)):
    for l in textwrap.wrap(t,wrap): d.text((M,y),l,fill=col,font=F(size,b)); y+=size+12
    return y+12
def bullets(d,y,items,size=34):
    for t in items:
        ls=textwrap.wrap(t,74)
        for k,l in enumerate(ls): d.text((M+(0 if k==0 else 34),y),("•  " if k==0 else "")+l,fill=(40,40,40),font=F(size,False)); y+=size+10
        y+=8
    return y
P=[]
p,d=page("Fish feeder - three looks",1,"Mocked up on your 75 g rim, lid (19 mm hole) and the Xtreme Nano jar")
y=para(d,250,"Why the current one looks odd",44,True)
y=bullets(d,y,["The arm reads as a 'dumbbell': two balls joined by a tube.","The electronics box is a separate square block; the teal post is exposed.","Many visible rings and flanges, each in a different shape language."])
y=row(p,["A_hero.png","B_hero.png","C_hero.png"],y+30,700,["A  Column (recommended)","B  Pebble","C  Refined current"])
P.append(p)
p,d=page("A - Column (recommended)",2,"Plinth under the jar; the lid hole sits under its front edge. No arm.")
y=row(p,["A_hero.png","A_side.png","A_sec_crop.png"],260,760,["Front 3/4","Side","Cutaway: jar > funnel > auger > spout"])
y=bullets(d,y+10,["Matte black cylinder 96 mm wide x 72 mm tall; jar (89 mm) sits on top so they read as one product.",
 "Visible: one front button, a thin light line, USB-C at the back. Rim mount hidden underneath.",
 "Food drops almost straight down into the lid hole - no arm to aim, fewer parts (arm + both caps go away).",
 "Real parts placed and checked in the model: motor, auger + sleeve, servo + flap, ESP32-C3, ULN2003 all fit inside the walls, none touch the food path, none collide.",
 "Funnel walls ~56 deg steep so nano pellets slide. Food path and electronics stay in separate sealed spaces.",
 "Height 162 mm above the lid with the jar on - please check clearance under your light/hood."])
P.append(p)
p,d=page("B - Pebble",3,"Low smooth pod from the rim to the hole, jar at the back end")
y=row(p,["B_hero.png","B_side.png","B_cut.png"],260,700,["Front 3/4","Side","Inside (rough)"])
y=bullets(d,y+10,["Very low and soft-looking on its own.","With the tall jar standing on its back end it reads like a boot - the jar and pod don't belong together.","Look-only mockup: internal fit NOT checked yet."])
P.append(p)
p,d=page("C - Refined current",4,"Same layout as today, one continuous swept shell")
y=row(p,["C_hero.png","C_side.png"],260,800,["Front 3/4","Side"])
y=bullets(d,y+10,["Cleaner than today: balls, tube and electronics block merge into one tapered shape; post hidden.","Still reads as a robotic arm reaching over the lid; most parts of the three.","Twist-lock tests from the current design carry over directly.","Look-only mockup: internal fit NOT checked yet."])
P.append(p)
p,d=page("Compare and next step",5)
rows=[("","A Column","B Pebble","C Refined"),("Look","one product w/ jar","boot-like w/ jar","robot arm"),("Arm","none","none","yes"),("Printed parts","fewer (no arm, no caps)","fewer (no arm)","12 (today)"),("Height over lid","162 mm","122 mm","154 mm"),("Fit checked","yes","no","no")]
y=260
for r in rows:
    for k,c in enumerate(r): d.text((M+[0,330,800,1150][k],y),c,fill="black" if k==0 or y==260 else (40,40,40),font=F(36,k==0 or y==260))
    y+=70; d.line([M,y-14,W-M,y-14],fill=(220,220,220),width=2)
y=para(d,y+40,"Recommendation: A - Column.",42,True)
y=para(d,y,"Next, on your OK: engineer A into real parts (hidden twist-locks, per-part supports, full fit checks), show the parts + assembly pictures, then a test print on slot 2C.",36)
P.append(p)
P[0].save("Fish_Feeder_Look_Concepts.pdf",save_all=True,append_images=P[1:],resolution=200)
html=""
for i,pg in enumerate(P,1):
    sm=pg.resize((850,1100),Image.LANCZOS); sm.save(f"pdf_p{i}.jpg",quality=74)
    html+='<img src="data:image/jpeg;base64,%s">'%base64.b64encode(open(f"pdf_p{i}.jpg","rb").read()).decode()
open("look_concepts_pages.html","w").write('<!doctype html><html><head><meta charset=utf-8><style>body{background:#888;margin:0;padding:12px}img{max-width:850px;width:100%;margin:10px auto;display:block}</style></head><body>'+html+'</body></html>')
print(len(P),"pages")
