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
for role in manifest["staff_roles"]:
    model=read_glb("staff_"+role)
    names={n.get("name") for n in model["nodes"]}
    assert {"StaffRig","LegL","LegR","ArmL","ArmR","HeadJoint","KneeL","KneeR","ElbowL","ElbowR","EyeL","EyeR"} <= names,role
    png(p/("staff_"+role+".png"))
    # Inspect the actual generated file, not a claimed art score.
    assert len(model["meshes"])>=45 and len(model["materials"])>=12,role
    w,h=struct.unpack(">II",(p/("staff_"+role+".png")).read_bytes()[16:24])
    assert w>=640 and h>=640,role

print("RC72 verified four detailed articulated staff models and high-resolution portraits")
