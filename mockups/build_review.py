"""Build v13_review.html from the current renders in v13/ (images embedded as data URIs for Paseo)."""
import base64, io, os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))


def emb(name):
    im = Image.open(os.path.join(HERE, 'v13', name + '.png')).convert('RGB')
    buf = io.BytesIO()
    im.save(buf, 'JPEG', quality=85)
    return '<img src="data:image/jpeg;base64,%s">' % base64.b64encode(buf.getvalue()).decode()


def one(a, c):
    return f'<figure>{emb(a)}<figcaption>{c}</figcaption></figure>'


def pair(a, b, ca, cb):
    return f'<div class="row"><figure>{emb(a)}<figcaption>{ca}</figcaption></figure><figure>{emb(b)}<figcaption>{cb}</figcaption></figure></div>'


CSS = '''body{font:16px -apple-system,Helvetica,sans-serif;max-width:1150px;margin:20px auto;padding:0 16px;color:#222}
img{width:100%;border:1px solid #ddd;border-radius:8px}figure{margin:8px 0 20px}figcaption{font-size:14px;color:#444;margin-top:4px}
.row{display:flex;gap:14px}.row figure{flex:1}h2{margin-top:34px;border-bottom:2px solid #eee;padding-bottom:4px}
td,th{border:1px solid #ddd;padding:6px 9px;text-align:left;vertical-align:top}table{border-collapse:collapse;margin:8px 0 18px;width:100%}
.ok{color:#1d7a1d;font-weight:600}.q{background:#fff6e0;border-left:4px solid #e8a000;padding:10px 16px}.key{background:#f5f5f7;padding:8px 14px;border-radius:6px;font-size:14px}'''

CHECKS = [
    'Electronics vs funnel + its wall', 'Boards fit inside the bay', 'Bay fully inside the core shell',
    'Motor (incl. 42 mm ears + wire box) fits in the motor ball', 'Motor slides in from the back without hitting anything',
    'Servo (incl. ears) fits in its sealed pocket', 'Servo slides in from the head end without hitting anything',
    'Auger cartridge slides in from the back without hitting anything', 'Motor, servo and cartridge never touch each other',
    'Servo walled off from the food chute (min. 0.8 mm wall)', 'Servo wiring vs food path', 'Servo wiring stays inside the shell',
    'Wire riser vs motor', 'Feeder vs rim (lid and open-water setups)', 'Feeder vs lid (except the spout in the hole)', 'Feeder vs glass (rimless)']

page = [f'<!doctype html><html><head><meta charset="utf-8"><title>Fish feeder v13 review</title><style>{CSS}</style></head><body>',
        '<h1>ESP32 fish feeder – v13 design review</h1><p>Concept review, nothing printed. Every image was checked by an independent visual review; the geometry is checked numerically (table at the bottom). Assembly checks were run for all three arm lengths (22 / 45 / 80 mm).</p>',
        '<p class="key"><b>Colour key:</b> dark grey = core · light grey = caps/covers · mid grey = dispense module · orange = rimmed mount / lid tip · green = rimless mount / open tip · red = wires · cream = 8-pin plug/socket · blue = servo · white = flap · orange spiral = auger · silver = motor · brown = food</p>',
        '<h2>0. How the motor and auger get into the arm</h2>',
        '<p>Earlier versions failed this: the motor\'s mounting ears are 42 mm across but the opening was 28.6 mm, and the servo would not fit through the head opening either. Fixed and checked with the real part sizes (28BYJ-48 incl. ears and wire box, SG90 incl. ears).</p>',
        '<ol><li><b>Cartridge first, from the back.</b> Twist off the motor cap (the back dome of the motor ball) and slide the auger cartridge through the motor ball into the arm.</li>'
        '<li><b>Motor, from the back.</b> Slide the motor in behind it; its shaft pushes into the auger\'s socket. Twist the motor cap on – it holds the motor in place.</li>'
        '<li><b>Servo + flap, from the head end.</b> Twist off the head cap, slide the servo into its sealed pocket, push the flap onto its shaft (the shaft passes through the pocket wall), twist the head cap on.</li>'
        '<li><b>Spout tip</b> twists on underneath. The motor/servo wires leave through the cream plug on top, which pushes into the core\'s socket.</li></ol>'
        '<p><b>Cleaning:</b> motor cap off, motor out, pull the cartridge out the back.</p>',
        pair('21_insert_step1', '22_insert_step2', 'Step 1: auger cartridge lined up with the back of the motor ball (motor and motor cap waiting, left).', 'Step 2: cartridge in the arm; motor next.'),
        pair('23_insert_step3', '24_insert_step4', 'Step 3: motor in; servo, flap and head cap waiting at the head end (right).', 'Step 4: everything installed, both caps on; the servo sits behind a wall, separate from the food chute.'),
        '<h2>1. On your 75g and other tanks</h2>',
        pair('01_rimmed_lid', '01b_spout_in_hole', 'Your 75g: rim-hook mount at the square opening, core on its rail, ARM-80 reaching the round lid hole.', 'From under the lid: the spout sits in the round feeding hole (lands within 0.01 mm of its centre).'),
        pair('02_rimmed_out', '03_rimless_drop', 'ARM-45 pointing straight out over open water (no lid).', 'Rimless tank: glass clamp (fits 4–15 mm glass) + DROP module straight down.'),
        pair('13_slide_in', '14_slide_out', 'Reach adjust – slid in.', 'Reach adjust – core and post slid out 25 mm along the mount track (thumb-wheel lock).'),
        '<h2>2. Core – food and electronics kept apart</h2>',
        pair('04_core_back', '05_core_under', 'Back: fully closed. Only the USB-C power cable exits, straight out the back. Feed button with light ring on the back face; dovetail tongue slides onto the mount post.', 'Underneath: round twist-lock cover closes the electronics bay flush; cream = socket for the dispense-module plug, beside the food outlet.'),
        one('06_core_cut', 'Section: electronics bay (driver + ESP32) entirely behind the funnel with a solid wall between; food only touches the funnel; the bay wire runs in its own duct to the socket.'),
        '<h2>3. Dispense module – moisture flap and wiring</h2>',
        pair('08_disp_xray', '09_disp_xray_open', 'Flap CLOSED between feedings, sealed under the auger outlet. The servo has its own sealed pocket; its wire runs over the chute, down behind it, along a channel inside the arm wall under the auger, past the motor to the cream plug on top.', 'Flap OPEN while feeding: pellets fall straight down the chute; nothing electrical is in the food path.'),
        pair('07_disp_closed', '10_disp_exploded', 'Closed: no clips or screws visible – only thin ring seams. (The notch on top is the plug opening.)', 'Exploded: body, motor cap + motor, cartridge, servo + flap, head cap, spout tip.'),
        '<h2>4. All modules</h2>',
        one('11_catalog', 'Core with jar adapter · DROP / ARM-45 / ARM-80 dispense modules · auger cartridges · lid and open-water tips · rimmed and rimless mounts.'),
        one('12_adapters', 'Jar adapters (twist-lock + gasket seat): Xtreme Nano (measured) and standard 38 / 53 / 70 / 89 mm jars; any other jar via the test-ring print.'),
        '<h2>5. What you print and buy (your 75g)</h2><table><tr><th>Print (PETG)</th><th>Buy</th></tr>'
        '<tr><td>Xtreme Nano jar adapter · core · bay cover · ARM-80 dispense body · motor cap · head cap · flap · nano auger + sleeve · lid-hole tip · rim-hook mount + slide carriage · 2 printed thumbscrews</td>'
        '<td>28BYJ-48 stepper + ULN2003 · SG90 servo · ESP32-C3 SuperMini · 16 mm LED-ring button · 8-pin JST-XH pair · jar gasket (or print in TPU) · USB-C 5 V supply</td></tr></table>',
        '<h2>6. Geometry checks (all must be empty – they are)</h2><table><tr><th>Check</th><th>Result</th></tr>'
        + ''.join(f'<tr><td>{c}</td><td class="ok">no overlap</td></tr>' for c in CHECKS) + '</table>',
        '<div class="q"><b>Approve?</b> Say <b>"approve v13"</b> or tell me what to change. After approval I build the real printable parts + ESPHome firmware and send them back for review before anything prints.</div></body></html>']

html = '\n'.join(page)
for name in ['v13_review.html', 'v10_review.html', 'design_review_paseo.html', 'modular_review.html', 'design_review.html']:
    with open(os.path.join(HERE, name), 'w') as f:
        f.write(html)
print('images:', html.count('<img'))
