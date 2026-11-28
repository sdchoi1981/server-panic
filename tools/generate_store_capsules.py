"""Generate draft store capsule PNGs from original procedural art and project logo.
Run with /usr/bin/python3 and python3-pil, python3-cairosvg installed.
No screenshots are retouched and no publishing or packaging is performed.
"""
from pathlib import Path
from io import BytesIO
from PIL import Image, ImageOps
import cairosvg

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build" / "store-capsules"
OUT.mkdir(parents=True, exist_ok=True)
SIZES = {"header": (920,430), "small": (462,174), "main": (1232,706), "vertical": (748,896)}

def poly(points, fill, stroke="none"):
    return '<polygon points="' + ' '.join(f'{x},{y}' for x,y in points) + f'" fill="{fill}" stroke="{stroke}" stroke-width="1"/>'

def rack(x, y, w, h, depth, accent):
    shapes = [
        poly([(x,y),(x+w,y-depth),(x+w,y+h-depth),(x,y+h)],"#284857","#537987"),
        poly([(x,y),(x-depth,y-depth),(x-depth,y+h-depth),(x,y+h)],"#132b3b","#416879"),
        poly([(x,y),(x-depth,y-depth),(x+w-depth,y-2*depth),(x+w,y-depth)],"#70989c","#537987"),
    ]
    for i in range(5):
        yy=y+int(h*(i+0.7)/6)
        shapes.append(poly([(x+4,yy),(x+w-4,yy-depth),(x+w-4,yy-depth+6),(x+4,yy+6)],"#102535"))
        shapes.append(f'<circle cx="{x+9}" cy="{yy+3}" r="2.4" fill="{accent}"/>')
    return ''.join(shapes)

def artwork():
    a = ['<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="850" viewBox="0 0 1200 850">',
         '<defs><linearGradient id="bg" x2="1" y2="1"><stop stop-color="#102131"/><stop offset="1" stop-color="#31545c"/></linearGradient></defs>',
         '<rect width="1200" height="850" fill="url(#bg)"/>']
    a.append(poly([(90,600),(690,270),(1120,515),(520,845)],"#182e3f"))
    a.append(poly([(90,575),(690,245),(1120,490),(520,820)],"#52767a","#729496"))
    for i in range(8):
        x=110+i*76
        y=575-i*41
        a.append(f'<path d="M{x} {y} l430 245" stroke="#76999b" stroke-opacity=".32" stroke-width="2"/>')
    for row in range(3):
        for col in range(5):
            a.append(rack(340+col*90+row*95,390-col*40+row*55,64,150,23,["#75e8c1","#ffd080","#77d8ee"][row]))
    for i in range(4):
        x=680+i*92; y=670-i*48
        a.append(poly([(x,y),(x+63,y-32),(x+85,y-18),(x+22,y+14)],"#b3cbc1"))
        a.append(poly([(x,y),(x+22,y+14),(x+22,y+48),(x,y+34)],"#3f626a"))
        a.append(poly([(x+22,y+14),(x+85,y-18),(x+85,y+16),(x+22,y+48)],"#648b8d"))
    a.append('</svg>')
    return ''.join(a)

base = Image.open(BytesIO(cairosvg.svg2png(bytestring=artwork().encode()))).convert("RGBA")
logo = Image.open(BytesIO(cairosvg.svg2png(url=str(ROOT/"assets/art/rc12_brand.svg")))).convert("RGBA")
logo = logo.crop(logo.getbbox())
for name, (w,h) in SIZES.items():
    art=ImageOps.fit(base,(w,h),method=Image.Resampling.LANCZOS,centering=(0.55,0.58))
    shade=Image.new("RGBA",(w,h))
    # Reserve upper area for an unmodified project logo; no promotional text.
    shade.putdata([(8,19,31, max(0, int(224*(1-y/max(1,h*0.66))))) for y in range(h) for x in range(w)])
    art=Image.alpha_composite(art,shade)
    scale=min(w*0.88/logo.width,h*0.28/logo.height)
    mark=logo.resize((max(1,round(logo.width*scale)),max(1,round(logo.height*scale))),Image.Resampling.LANCZOS)
    art.alpha_composite(mark,((w-mark.width)//2,round(h*0.07)))
    art.convert("RGB").save(OUT/f"{name}.png")
    assert Image.open(OUT/f"{name}.png").size==(w,h)
