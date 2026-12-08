import base64, io
from PIL import Image
def uri(p, w=1400):
    im = Image.open(p).convert("RGB"); 
    if im.width > w: im = im.resize((w, int(im.height*w/im.width)), Image.LANCZOS)
    b = io.BytesIO(); im.save(b, "JPEG", quality=82); return "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode()
steps = "".join(f'<img src="{uri(f"guide_step{i}.jpg", 1100)}">' for i in range(1, 8))
html = f"""<!doctype html><html><head><meta charset="utf-8"><title>Fish feeder review</title>
<style>body{{font-family:-apple-system,Helvetica,Arial,sans-serif;max-width:1150px;margin:20px auto;padding:0 12px;color:#222}}
img{{width:100%;margin:10px 0 24px;border:1px solid #ccc}} h2{{margin-top:36px;border-bottom:2px solid #ddd}} li{{margin:4px 0}}</style></head><body>
<h1>ESP32 fish feeder - parts, finished product, assembly guide</h1>
<p>Review before any more printing. 12 printed parts. All 41 geometry/fit checks and the 66-pair all-parts clash check pass.</p>
<h2>Fixed today (found by checking every part against every other part, assembled)</h2><ul>
<li><b>Motor cap</b>: had a thin knife-edge point and a loose island. It is now a clean 2 mm dome.</li>
<li><b>Core underside</b>: the motor ball and arm tube rubbed into the core by up to 3.5 mm, which would have stopped the arm seating. Relief cut added.</li>
<li><b>Flap</b>: its hub and plate hit the chute wall, open and closed. A swing pocket was added, still sealed from the servo.</li>
<li><b>Head cap</b>: its twist-lock ring hit the servo's lower ear. The seam moved out 3 mm.</li>
<li><b>Arm twist direction is now defined</b>: insert turned 60&deg; counter-clockwise, then twist clockwise. Twisting the other way runs into the electronics lobe.</li>
<li>Auger: model position corrected by 0.5 mm. <b>Your printed auger is unchanged and still correct.</b></li></ul>
<h2>Finished product</h2><img src="{uri('final_product.jpg')}">
<h2>All printed parts</h2><img src="{uri('parts_grid.jpg')}">
<h2>Assembly guide</h2>{steps}
<h2>Next (only after you approve)</h2><p>Re-slice and print the two verification plates on slot 2C (PETG/test): core + bay cover + button, then arm + caps + tip + flap + auger.</p>
</body></html>"""
open("feeder_review.html", "w").write(html); print(len(html)//1024, "KB")
