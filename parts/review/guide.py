from PIL import Image, ImageDraw, ImageFont, ImageChops, ImageOps
import textwrap
def F(s): return ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial Bold.ttf", s)
def FR(s): return ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial.ttf", s)
def crop(p, pad=30):
    im = Image.open(p).convert("RGB"); bg = Image.new("RGB", im.size, im.getpixel((2,2)))
    bb = ImageChops.difference(im, bg).convert("L").point(lambda v: 255 if v > 12 else 0).getbbox()
    im = im.crop((max(bb[0]-pad,0), max(bb[1]-pad,0), min(bb[2]+pad,im.width), min(bb[3]+pad,im.height)))
    return ImageOps.expand(im, border=40, fill=bg.getpixel((0,0))), bg.getpixel((0,0))
def card(p, title, text, W=1200, Hmax=900):
    im, bgc = crop(p); s = min(W/im.width, Hmax/im.height); im = im.resize((int(im.width*s), int(im.height*s)), Image.LANCZOS)
    lines = textwrap.wrap(text, 78); th = 70 + 36*len(lines) + 20
    C = Image.new("RGB", (W, th + im.height), "white"); d = ImageDraw.Draw(C)
    d.text((24, 16), title, fill="black", font=F(40))
    for i, l in enumerate(lines): d.text((24, 70 + 36*i), l, fill=(60,60,60), font=FR(29))
    C.paste(Image.new("RGB", (W, im.height), bgc), (0, th)); C.paste(im, ((W-im.width)//2, th))
    ImageDraw.Draw(C).rectangle([0,0,W-1,C.height-1], outline=(190,190,190), width=2)
    return C
def stack(cards, cols, out, title=None):
    W = cards[0].width; rows = [cards[i:i+cols] for i in range(0, len(cards), cols)]
    H = sum(max(c.height for c in r) for r in rows) + (90 if title else 0)
    O = Image.new("RGB", (W*cols, H), "white"); y = 0
    if title: ImageDraw.Draw(O).text((24, 22), title, fill="black", font=F(48)); y = 90
    for r in rows:
        for i, c in enumerate(r): O.paste(c, (i*W, y))
        y += max(c.height for c in r)
    O.save(out, quality=88); print(out, O.size)
    return O
STEPS = [
 ("raw_step1.png", "Step 1 - Electronics into the core",
  "From underneath: press the button cap up into its hole (flange inside), lay the ESP32-C3 on its rails with the USB-C in the back port, slide the ULN2003 board up into its guide slots. Bay cover goes on last: push up, twist to lock."),
 ("raw_step2.png", "Step 2 - Auger cartridge, motor, motor cap",
  "Drop the auger (yellow) into the sleeve, hub end against the sleeve's closed end. Slide that cartridge into the back of the motor ball until it stops. Slide the motor in behind it so its D-shaft goes through the end-wall hole into the auger. Motor cap: push on, twist to lock."),
 ("raw_step3.png", "Step 3 - Servo, flap, head cap, spout tip",
  "Servo into the head pocket from the open end, gear boss through the wall. Push the flap (magenta) up through the spout onto the servo spline. Head cap: push on, twist to lock. Spout tip: push up into the neck, twist to lock."),
 ("raw_step4.png", "Step 4 - Arm into the core",
  "Plug the arm's wires into the bay. Offer the arm up turned 60 deg counter-clockwise (seen from above), push it fully into the turret, then twist CLOCKWISE 60 deg so it points at the lid hole. (Turning the other way is blocked by the bay - on purpose.)"),
 ("raw_step5.png", "Step 5 - Rim mount onto the tank",
  "Press the 2 M4 nuts into the hidden pockets. Hook the mount over the rim with its inner leg down the lid's square opening, then snug the 2 M4 screws with a screwdriver."),
 ("raw_step6.png", "Step 6 - Feeder onto the mount",
  "Drop the core's dovetail tongue down into the mount post. The spout tip lands in the round lid hole."),
 ("raw_step7.png", "Step 7 - Jar",
  "Take the lid off the food jar, screw the jar into the jar adapter, turn it over, push the adapter into the top of the core and twist to lock. Plug USB-C into the back."),
]
cards = [card(*s) for s in STEPS]
stack(cards, 2, "assembly_guide.jpg", "Fish feeder - assembly guide (7 steps)")
for i, c in enumerate(cards): c.save(f"guide_step{i+1}.jpg", quality=88)
FIN = [("raw_final.png", "Finished feeder on the 75 g rim", "Jar on top, core on the rim mount, arm reaching over the lid into the round feed hole. Only the USB-C cable leaves the back."),
       ("raw_nojar.png", "Same, jar hidden", "Shows the arm, head and spout tip going into the lid hole."),
       ("raw_section.png", "Cutaway: the food path", "Food falls from the jar through the core into the sleeve (light blue); the auger (yellow) pushes it to the outlet, past the flap (magenta, opened by the servo) and down the spout tip (orange) through the lid. Motor and servo sit in their own sealed pockets."),
       ("raw_spout.png", "Same spot from under the lid", "The spout tip comes through the hole, so food falls straight into the tank."),]
stack([card(*f) for f in FIN], 2, "final_product.jpg", "Fish feeder - finished product")
