import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageColor
p=Path(sys.argv[1])
# Alpha-crop product renders, then retain a consistent transparent safe margin.
for f in list(p.glob("equipment_*.png"))+list(p.glob("dock_*.png"))+list(p.glob("prop_*.png")):
    im=Image.open(f).convert("RGBA")
    bbox=im.getchannel("A").point(lambda x:255 if x>12 else 0).getbbox()
    if not bbox: raise RuntimeError(f"blank {f}")
    im=im.crop(bbox)
    scale=290/max(im.size)
    im=im.resize((max(1,round(im.width*scale)),max(1,round(im.height*scale))),Image.Resampling.LANCZOS)
    out=Image.new("RGBA",(320,320)); out.alpha_composite(im,((320-im.width)//2,(320-im.height)//2)); out.save(f)
# Nine-slice game skins: rounded bevel, vertical color gradient, inner gloss and bottom lip.
skins={
"hud_frame":("#5ee9ff","#078bd7","#075bad"),"hud_chip":("#ffffff","#e8f4ff","#a5d4f2"),
"journey_frame":("#c2faff","#40c6ee","#0b91cc"),
"gold":("#60d6ff","#078df2","#0053ad"),"gold_hover":("#a0edff","#2bb6ff","#0769bf"),
"teal":("#ffffff","#e6f1fc","#a4bad9"),"mint":("#f8ffff","#c5edff","#66a6da"),
"pressed":("#c6d9d4","#a8c0bc","#7a9694"),"disabled":("#f0eee7","#dfdfd5","#c0c2b7"),
"action":("#ffdc59","#ff9010","#b95209"),"action_hover":("#fff0a1","#ffb72d","#c76b08"),
"dock":("#fffdf0","#ffe9bc","#d4ae69"),"dock_hover":("#fff7df","#ebd8a8","#bda675"),
"panel":("#ffffff","#fff4e1","#168ecf"),"showcase":("#edfaff","#d4f4ff","#72c6ec")}
for name,(top,bottom,edge) in skins.items():
    N=384; scale=4; r=22*scale if name in ["hud_frame","journey_frame","dock","dock_hover"] else 17*scale
    im=Image.new("RGBA",(N,N)); d=ImageDraw.Draw(im)
    d.rounded_rectangle((4,8,N-5,N-5),r,fill=edge)
    mask=Image.new("L",(N,N)); md=ImageDraw.Draw(mask)
    md.rounded_rectangle((10,10,N-11,N-22),r-6,fill=255)
    layer=Image.new("RGBA",(N,N)); ld=ImageDraw.Draw(layer)
    a=ImageColor.getrgb(top); b=ImageColor.getrgb(bottom)
    for y in range(N):
        t=min(1,max(0,(y-10)/(N-32))); col=tuple(round(x*(1-t)+z*t) for x,z in zip(a,b))
        ld.line((0,y,N,y),fill=(*col,255))
    im.paste(layer,(0,0),mask)
    d=ImageDraw.Draw(im)
    d.rounded_rectangle((13,13,N-14,N-25),r-8,outline=(255,255,255,200),width=5)
    im.resize((96,96),Image.Resampling.LANCZOS).save(p/("ui_"+name+".png"))

# Compose two actual Blender character renders into the staff action icon.
pair=Image.new("RGBA",(320,320))
for idx,role in enumerate(["technician","office"]):
    im=Image.open(p/("staff_"+role+".png")).convert("RGBA")
    bbox=im.getchannel("A").point(lambda x:255 if x>12 else 0).getbbox()
    im=im.crop(bbox); im.thumbnail((170,270),Image.Resampling.LANCZOS)
    pair.alpha_composite(im,(10+idx*142+(170-im.width)//2,(320-im.height)//2+idx*12))
pair.save(p/"dock_staff.png")
opp=Image.new("RGBA",(320,320))
rack=Image.open(p/"equipment_00.png").convert("RGBA")
for x,y,size in [(91,18,144),(12,91,144),(166,91,144)]:
    item=rack.resize((size,size),Image.Resampling.LANCZOS)
    opp.alpha_composite(item,(x,y))
opp.save(p/"hud_opportunity.png")
mascot=Image.open(p/"hud_mascot.png").convert("RGBA")
bbox=mascot.getchannel("A").point(lambda x:255 if x>12 else 0).getbbox()
mascot=mascot.crop(bbox); mascot.thumbnail((300,300),Image.Resampling.LANCZOS)
square=Image.new("RGBA",(320,320));square.alpha_composite(mascot,((320-mascot.width)//2,(320-mascot.height)//2))
square.save(p/"hud_mascot.png")
# Contact sheet of the actual baked assets, not concept art.
from PIL import ImageFont
files=sorted(p.glob("prop_*.png"))+sorted(p.glob("equipment_*.png"))+sorted(p.glob("dock_*.png"))
cols=6; cell_w=240; cell_h=250
sheet=Image.new("RGB",(cols*cell_w,60+((len(files)+cols-1)//cols)*cell_h),"#e8e9df")
draw=ImageDraw.Draw(sheet)
draw.text((24,20),"RC79 | sculpted casual game production assets",fill="#173b65")
for i,file in enumerate(files):
    x=i%cols*cell_w; y=60+i//cols*cell_h
    draw.rounded_rectangle((x+8,y+6,x+cell_w-8,y+cell_h-6),18,fill="#ffffff",outline="#c0c7b6",width=2)
    im=Image.open(file).convert("RGBA"); im.thumbnail((208,208),Image.Resampling.LANCZOS)
    sheet.paste(im,(x+(cell_w-im.width)//2,y+10),im)
    draw.text((x+18,y+221),file.stem.replace("prop_","").replace("_"," "),fill="#173b65")
sheet.save(p/"production-contact-sheet.jpg",quality=93)

# Separate native 640px role renders are kept intact; create a review sheet from them.
roles=["technician","server","office","manager"]
sheet=Image.new("RGB",(1440,410),"#e8e9df"); draw=ImageDraw.Draw(sheet)
for i,role in enumerate(roles):
    file=p/("staff_"+role+".png")
    im=Image.open(file).convert("RGBA")
    bbox=im.getchannel("A").point(lambda x:255 if x>12 else 0).getbbox()
    im=im.crop(bbox); im.thumbnail((310,325),Image.Resampling.LANCZOS)
    x=i*360
    draw.rounded_rectangle((x+8,8,x+352,402),20,fill="white",outline="#c0c7b6",width=2)
    sheet.paste(im,(x+(360-im.width)//2,18+(325-im.height)//2),im)
    draw.text((x+24,370),role,fill="#173b65")
sheet.save(p/"staff-production-sheet.jpg",quality=95)
