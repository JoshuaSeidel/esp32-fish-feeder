from PIL import Image, ImageDraw, ImageFont
import textwrap
W, H, M = 1700, 2200, 110          # US Letter @ 200 dpi
def F(s, b=True): return ImageFont.truetype("/System/Library/Fonts/Supplemental/Arial%s.ttf" % (" Bold" if b else ""), s)
def page(title, n):
    p = Image.new("RGB", (W, H), "white"); d = ImageDraw.Draw(p)
    d.text((M, 70), title, fill="black", font=F(64)); d.line([M, 160, W-M, 160], fill=(40,110,170), width=5)
    d.text((W-M-260, H-80), f"ESP32 fish feeder  ·  page {n}", fill=(140,140,140), font=F(26, False))
    return p, d
def put(p, path, y, maxh, maxw=W-2*M):
    im = Image.open(path).convert("RGB")
    if path.startswith("raw_"):
        from PIL import ImageChops, ImageOps
        bg = Image.new("RGB", im.size, im.getpixel((2,2)))
        bb = ImageChops.difference(im, bg).convert("L").point(lambda v: 255 if v > 12 else 0).getbbox()
        im = ImageOps.expand(im.crop(bb), border=30, fill=im.getpixel((2,2)))
    s = min(maxw/im.width, maxh/im.height)
    im = im.resize((int(im.width*s), int(im.height*s)), Image.LANCZOS); p.paste(im, ((W-im.width)//2, y)); return y + im.height
def para(d, y, text, size=36, b=False, wrap=70, color=(40,40,40), x=M, gap=12):
    for l in textwrap.wrap(text, wrap): d.text((x, y), l, fill=color, font=F(size, b)); y += size + gap
    return y + 10
pages = []
# 1 cover
p, d = page("ESP32 Fish Feeder - Assembly Guide", 1)
y = para(d, 190, "75 g Marineland rimmed tank  ·  Xtreme Nano jar  ·  12 printed parts", 38, False)
y = put(p, "raw_final.png", y+20, 1250)
para(d, y+30, "Food path and electronics are sealed from each other. All joints are hidden twist-locks; the only screws are the 2 M4 screws in the rim mount. Only the USB-C cable leaves the back.", 34)
pages.append(p)
# 2 parts + buy list
p, d = page("What you need", 2)
y = put(p, "parts_grid.jpg", 190, 1150)
y = para(d, y+30, "Buy / have on hand", 44, True)
for t in ["28BYJ-48 5 V stepper motor + ULN2003 driver board", "SG90 micro servo", "ESP32-C3 SuperMini", "6 x 6 mm tact switch (5 mm tall)",
          "2x M4 nuts + 2x M4 x 12-16 mm screws (rim mount)", "8-way Dupont connector pair + ~15 cm of 8 thin wires", "470 uF capacitor", "USB-C 5 V 2 A power supply"]:
    y = para(d, y, "•  " + t, 34, False, 80)
y = para(d, y+10, "Tools: small screwdriver, flush cutters / needle-nose pliers (for supports).", 34, False)
pages.append(p)
# 3 before you start
p, d = page("Before you start: clean the prints", 3)
y = 200
for h, t in [("Core", "Pull the tree supports out of the electronics bay through the round bay-cover hole underneath. Check the three twist-lock grooves (bay cover, arm turret, jar adapter) are clear."),
             ("Motor cap & head cap", "Snap out the small supports inside each dome."),
             ("Arm", "Remove the outside supports under the motor ball and head. Look down the spout and through the back: the food tube must be clear."),
             ("Test-fit dry first", "Before any electronics go in, try each twist-lock empty: bay cover, motor cap, head cap, spout tip, arm into core, jar adapter into core. Each should push in, then turn about 60° to a firm stop."),
             ("Arm direction", "The arm only locks one way: hold it turned 60° counter-clockwise (seen from above), push up, twist CLOCKWISE. The other way is blocked on purpose.")]:
    y = para(d, y, h, 44, True); y = para(d, y, t, 36, False, 72) + 20
y = put(p, "raw_section.png", y+20, H-y-200)
pages.append(p)
# step pages
for i in range(1, 8):
    p, d = page(f"Step {i} of 7", 3 + i)
    put(p, f"guide_step{i}.jpg", 200, H-330)
    pages.append(p)
# final check page
p, d = page("Finished - first power-up", 11)
y = put(p, "final_product.jpg", 190, 1250)
y = para(d, y+30, "First power-up", 44, True)
for t in ["Plug in USB-C. The status LED shows Wi-Fi state; the device appears in Home Assistant (ESPHome).",
          "In Home Assistant, use 'Flap test open' / 'Flap test close' and adjust 'Flap open position' / 'Flap closed position' until the flap seals the outlet and swings clear.",
          "Press 'Prime auger' once to fill the tube, then 'Feed now' (or the button on the feeder) for a test feed with the jar fitted.",
          "Set 'Auger turns per portion' to taste. Set Feeding 1-3 time / portions / enabled on the device; extra feedings run from Home Assistant automations."]:
    y = para(d, y, "•  " + t, 34, False, 80)
pages.append(p)
pages[0].save("Fish_Feeder_Assembly_Guide.pdf", save_all=True, append_images=pages[1:], resolution=200)
print(len(pages), "pages")
for i,pg in enumerate(pages,1): pg.resize((850,1100), Image.LANCZOS).save(f"chat/pdf_p{i}.jpg", quality=72)
