import json, struct, sys, pathlib
p=pathlib.Path(sys.argv[1])
manifest=json.loads((p/"manifest.json").read_text())
assert len(manifest["equipment"])==20
assert len(manifest["dock"])==6
def png(file):
    data=file.read_bytes()
    assert data[:8]==b"\x89PNG\r\n\x1a\n", file
    w,h=struct.unpack(">II",data[16:24])
    assert w>=320 and h>=320 and data[25]==6, file
    assert len(data)>3000, file
for i in range(20):
    stem=f"equipment_{i:02d}"
    data=(p/(stem+".glb")).read_bytes()
    magic,version,length,chunk_len,chunk_type=struct.unpack("<4sIIII",data[:20])
    assert magic==b"glTF" and version==2 and length==len(data) and chunk_type==0x4e4f534a
    model=json.loads(data[20:20+chunk_len])
    assert len(model["meshes"])>=5 and len(model["materials"])>=3, stem
    png(p/(stem+".png"))
for name in manifest["dock"]: png(p/("dock_"+name+".png"))
for name in ["hud_mascot","hud_opportunity"]: png(p/(name+".png"))
assert len(manifest["props"])==13
for name in manifest["props"]:
    stem="prop_"+name
    data=(p/(stem+".glb")).read_bytes()
    magic,version,length,chunk_len,chunk_type=struct.unpack("<4sIIII",data[:20])
    assert magic==b"glTF" and version==2 and length==len(data) and chunk_type==0x4e4f534a
    model=json.loads(data[20:20+chunk_len])
    assert len(model["meshes"])>=3 and len(model["materials"])>=2, stem
    png(p/(stem+".png"))
assert (p/"production-contact-sheet.jpg").stat().st_size>10000
print("Verified 20 equipment GLBs, 13 production props, 39 RGBA renders and contact sheet")

def read_glb(stem):
    data=(p/(stem+".glb")).read_bytes()
    magic,version,length,chunk_len,chunk_type=struct.unpack("<4sIIII",data[:20])
    assert magic==b"glTF" and version==2 and length==len(data) and chunk_type==0x4e4f534a,stem
    return json.loads(data[20:20+chunk_len])
for n in manifest["campus_sizes"]:
    for prefix in ["campus_shell_","campus_roof_"]:
        model=read_glb(prefix+str(n))
        assert len(model["meshes"])>=5 and len(model["materials"])>=3
# Resolve the actual glTF hierarchy and check every transformed mesh AABB.
# Do not accept a successful import if a unit sphere swallows the entire character.
import math,itertools
def mult(a,b):
    return [[sum(a[i][k]*b[k][j] for k in range(4)) for j in range(4)] for i in range(4)]
def transform(node):
    if "matrix" in node:
        a=node["matrix"]; return [[a[j*4+i] for j in range(4)] for i in range(4)]
    x,y,z,w=node.get("rotation",[0,0,0,1]); sx,sy,sz=node.get("scale",[1,1,1]); tx,ty,tz=node.get("translation",[0,0,0])
    return [[(1-2*y*y-2*z*z)*sx,(2*x*y-2*z*w)*sy,(2*x*z+2*y*w)*sz,tx],
            [(2*x*y+2*z*w)*sx,(1-2*x*x-2*z*z)*sy,(2*y*z-2*x*w)*sz,ty],
            [(2*x*z-2*y*w)*sx,(2*y*z+2*x*w)*sy,(1-2*x*x-2*y*y)*sz,tz],[0,0,0,1]]
def check_character_bounds(model,role):
    mins=[math.inf]*3; maxs=[-math.inf]*3
    def visit(i,parent):
        node=model["nodes"][i]; m=mult(parent,transform(node))
        if "mesh" in node:
            for prim in model["meshes"][node["mesh"]]["primitives"]:
                a=model["accessors"][prim["attributes"]["POSITION"]]
                pts=[[sum(m[k][j]*q[j] for j in range(4)) for k in range(3)] for p in itertools.product(*zip(a["min"],a["max"])) for q in [(*p,1)]]
                lo=[min(p[k] for p in pts) for k in range(3)]; hi=[max(p[k] for p in pts) for k in range(3)]
                assert max(hi[k]-lo[k] for k in range(3))<.85,(role,node["name"],lo,hi)
                for k in range(3): mins[k]=min(mins[k],lo[k]); maxs[k]=max(maxs[k],hi[k])
        for child in node.get("children",[]): visit(child,m)
    identity=[[float(i==j) for j in range(4)] for i in range(4)]
    for i in model["scenes"][model.get("scene",0)]["nodes"]: visit(i,identity)
    assert -.10<=mins[1]<=.12 and 1.02<=maxs[1]<=1.40,(role,mins,maxs)
    assert maxs[0]-mins[0]<.95 and maxs[2]-mins[2]<.90,(role,mins,maxs)
    print("Verified staff world bounds",role,mins,maxs)
for role in manifest["staff_roles"]:
    model=read_glb("staff_"+role)
    check_character_bounds(model,role)
    names={n.get("name") for n in model["nodes"]}
    if role in manifest["staff_roles"]:
        assert model.get("skins"),"staff has no skin"
        assert any("Fine sculpt-following smile" in n for n in names if n),"Missing projected smile"
        assert len(model.get("images",[]))>=3,"Missing embedded face and fabric paint"
        assert sum(1 for m in model["materials"] if "baseColorTexture" in m.get("pbrMetallicRoughness",{}))>=3,"Missing painted PBR materials"
        assert {"Hips","Spine","Head","UpperArmL","UpperArmR","ForearmL","ForearmR","ThighL","ThighR","ShinL","ShinR"} <= names,role
        clips={a["name"] for a in model.get("animations",[])}
        assert {"Idle","Walk","Inspect","Repair","Celebrate"} <= clips,clips
        assert any("JOINTS_0" in prim["attributes"] and "WEIGHTS_0" in prim["attributes"] for mesh in model["meshes"] for prim in mesh["primitives"])
        if role=="technician":
            for view in ["pilot-front.png","pilot-side.png"]:png(p/view)
        required={"technician":"Wrench shaft","server":"Headset headband","office":"Office name badge","manager":"Thin spectacle rim"}[role]
        assert any(required in n for n in names if n),(role,required)
    png(p/("staff_"+role+".png"))
    w,h=struct.unpack(">II",(p/("staff_"+role+".png")).read_bytes()[16:24])
    assert w>=640 and h>=640,role

print("RC76 verified four skinned diorama staff models and high-resolution portraits")
