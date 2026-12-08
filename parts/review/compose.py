import sys
from PIL import Image, ImageDraw, ImageFont
def font(s):
    for f in ["/System/Library/Fonts/Supplemental/Arial Bold.ttf", "/System/Library/Fonts/Helvetica.ttc"]:
        try: return ImageFont.truetype(f, s)
        except Exception: pass
    return ImageFont.load_default()
def grid(items, cols, out, title, cw=700, ch=560):
    rows = (len(items)+cols-1)//cols
    W, H = cols*cw, rows*(ch+70)+90
    img = Image.new("RGB", (W, H), "white"); d = ImageDraw.Draw(img)
    d.text((20, 20), title, fill="black", font=font(44))
    for i, (path, label, sub) in enumerate(items):
        x, y = (i % cols)*cw, 90 + (i//cols)*(ch+70)
        im = Image.open(path).convert("RGB").resize((cw, ch)); img.paste(im, (x, y+70))
        d.text((x+16, y+4), label, fill="black", font=font(34))
        d.text((x+16, y+42), sub, fill=(90,90,90), font=font(24))
        d.rectangle([x, y, x+cw-1, y+ch+69], outline=(200,200,200), width=2)
    img.save(out, quality=88)
if __name__ == "__main__":
    P = [("core","1. Core","holds jar, funnel + electronics bay"),
         ("bay_cover","2. Bay cover","twist-lock lid under the bay"),
         ("button_cap","3. Button cap","presses the tact switch"),
         ("jar_adapter","4. Jar adapter","jar screws in, twists into core"),
         ("dispense_body","5. Arm","motor ball + servo head, one piece"),
         ("motor_cap","6. Motor cap","closes motor ball, twist-lock"),
         ("head_cap","7. Head cap","closes servo head, twist-lock"),
         ("sleeve","8. Auger sleeve","food tube (already printed OK)"),
         ("auger","9. Auger","on motor D-shaft"),
         ("flap","10. Flap","on servo spline, seals outlet"),
         ("lid_tip","11. Spout tip","drops into lid hole"),
         ("mount","12. Rim mount","hook + post, 2x M4 screws")]
    grid([(f"part_{p}.png", a, b) for p, a, b in P], 4, "parts_grid.jpg", "Fish feeder - all 12 printed parts (print orientation)")
