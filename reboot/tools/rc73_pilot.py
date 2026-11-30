"""RC73 pilot: continuous remeshed clothing, weighted armature and exported animation clips.
One original facilities engineer only; other roles must not be copied until art review."""
def pilot_materials():
    for k,c,r in [
        ("pilot_skin",(.83,.47,.27),.62),("pilot_blue",(.025,.20,.68),.78),
        ("pilot_dark",(.025,.065,.17),.78),("pilot_seam",(.085,.33,.78),.73),
        ("pilot_hair",(.115,.038,.016),.66),("pilot_eye",(.026,.014,.020),.38),
        ("pilot_blush",(.91,.34,.28),.76),("pilot_mouth",(.23,.057,.045),.65),
        ("pilot_helmet",(1,.47,.025),.35),("pilot_belt",(.38,.14,.035),.75),
        ("pilot_shoe",(.055,.044,.04),.60),("pilot_sole",(.10,.08,.07),.85),
        ("pilot_glint",(.97,.96,.90),.35),("pilot_badge",(.85,.94,1),.45)]:
        M[k]=mat(k,c,0,r)
def pilot_ball(name,loc,sc,material):
    o=sphere(name,loc,sc,material); bpy.context.view_layer.update(); return o
def pilot_union(name,objects,voxel,material):
    # Apply scales before welding. The result is one manifold organic garment surface.
    bpy.ops.object.select_all(action="DESELECT")
    for o in objects:o.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.ops.object.join()
    o=bpy.context.object; o.name=name
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    o.data.remesh_voxel_size=voxel
    bpy.ops.object.voxel_remesh()
    o.data.materials.clear();o.data.materials.append(M[material])
    smooth=o.modifiers.new("Soft sculpt finish","SMOOTH");smooth.factor=.75;smooth.iterations=5
    bpy.ops.object.modifier_apply(modifier=smooth.name)
    for poly in o.data.polygons:poly.use_smooth=True
    return o
def pilot_shape(name,rings,material):
    o=sculpt_rings(name,rings,material)
    bpy.ops.object.select_all(action="DESELECT");o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.object.modifier_apply(modifier=o.modifiers[0].name)
    return o
def pilot_armature():
    data=bpy.data.armatures.new("EngineerSkeleton"); rig=bpy.data.objects.new("EngineerRig",data)
    bpy.context.collection.objects.link(rig)
    bpy.ops.object.select_all(action="DESELECT");rig.select_set(True);bpy.context.view_layer.objects.active=rig
    bpy.ops.object.mode_set(mode="EDIT")
    def bone(name,a,b,parent=None):
        o=data.edit_bones.new(name);o.head=a;o.tail=b
        if parent:o.parent=data.edit_bones[parent]
    bone("Hips",(0,0,.28),(0,0,.40))
    bone("Spine",(0,0,.40),(0,0,.65),"Hips")
    bone("Head",(0,0,.65),(0,0,1.11),"Spine")
    for s,side in [(-1,"L"),(1,"R")]:
        bone("UpperArm"+side,(s*.125,0,.59),(s*.232,0,.44),"Spine")
        bone("Forearm"+side,(s*.232,0,.44),(s*.258,-.02,.31),"UpperArm"+side)
        bone("Hand"+side,(s*.258,-.02,.31),(s*.258,-.04,.25),"Forearm"+side)
        bone("Thigh"+side,(s*.086,0,.30),(s*.090,0,.18),"Hips")
        bone("Shin"+side,(s*.090,0,.18),(s*.09,0,.066),"Thigh"+side)
        bone("Foot"+side,(s*.09,0,.066),(s*.09,-.12,.047),"Shin"+side)
    bpy.ops.object.mode_set(mode="OBJECT")
    return rig
def pilot_bind(o,rig,weights):
    # Vertex weights are calculated in rest world coordinates, never on unapplied scaled spheres.
    bpy.context.view_layer.update()
    matrix=o.matrix_world.copy()
    groups={}
    for vertex in o.data.vertices:
        p=matrix@vertex.co
        w=weights(p)
        total=sum(w.values())
        for name,value in w.items():
            if value<1e-5:continue
            if name not in groups:groups[name]=o.vertex_groups.new(name=name)
            groups[name].add([vertex.index],value/total,"REPLACE")
    o.parent=rig;o.matrix_world=matrix
    mod=o.modifiers.new("Smooth skeletal deformation","ARMATURE");mod.object=rig
def pilot_lerp(x,a,b):return min(1,max(0,(x-a)/(b-a)))
def pilot_mix(a,b,t):
    out={}
    for k,v in a.items():out[k]=out.get(k,0)+v*(1-t)
    for k,v in b.items():out[k]=out.get(k,0)+v*t
    return out
def pilot_shirt_weight(p):
    side="L" if p.x<0 else "R"
    arm=pilot_mix({"Forearm"+side:1},{"UpperArm"+side:1},pilot_lerp(p.z,.39,.49))
    return pilot_mix({"Spine":1},arm,pilot_lerp(abs(p.x),.13,.225))
def pilot_pants_weight(p):
    side="L" if p.x<0 else "R"
    leg=pilot_mix({"Shin"+side:1},{"Thigh"+side:1},pilot_lerp(p.z,.14,.23))
    return pilot_mix(leg,{"Hips":1},pilot_lerp(p.z,.25,.34))
def pilot_clips(rig):
    # Explicit animation keys exported as NLA clips; Godot uses AnimationPlayer, not loose limb rotation.
    scene=bpy.context.scene;scene.render.fps=30
    rig.animation_data_create()
    def pose(name,frame,rx=0,ry=0,rz=0):
        bone=rig.pose.bones[name];bone.rotation_mode="XYZ";bone.rotation_euler=(rx,ry,rz)
        bone.keyframe_insert(data_path="rotation_euler",frame=frame,group=name)
    def clip(name,frames,fn):
        action=bpy.data.actions.new(name);rig.animation_data.action=action
        for frame in frames:
            for bone in rig.pose.bones:
                bone.rotation_mode="XYZ";bone.rotation_euler=(0,0,0)
                bone.keyframe_insert(data_path="rotation_euler",frame=frame,group=bone.name)
            fn(frame)
        rig.animation_data.action=None
        track=rig.animation_data.nla_tracks.new();track.name=name
        strip=track.strips.new(name,1,action);strip.name=name
        track.mute=True
    def walk(f):
        a=math.tau*(f-1)/30;w=math.sin(a)
        for s,side in [(-1,"L"),(1,"R")]:
            pose("Thigh"+side,f,s*w*.34)
            pose("Shin"+side,f,max(0,s*w)*.52)
            pose("UpperArm"+side,f,-s*w*.26)
            pose("Forearm"+side,f,-.12-max(0,-s*w)*.12)
        pose("Spine",f,0,0,.025*math.sin(a));pose("Head",f,.025*math.cos(a))
    def idle(f):pose("Head",f,.025*math.sin((f-1)*math.tau/60),.045*math.sin((f-1)*math.tau/60))
    def inspect(f):
        a=math.sin((f-1)*math.tau/60)
        pose("UpperArmR",f,-.30,0,.12);pose("ForearmR",f,-.65+.05*a);pose("Head",f,.12,.08)
    def repair(f):
        a=math.sin((f-1)*math.tau/30)
        pose("UpperArmR",f,-.60+.08*a);pose("ForearmR",f,-.45+.22*a);pose("Head",f,.13)
    def cheer(f):
        a=math.sin((f-1)*math.tau/30)
        pose("UpperArmL",f,-.45,0,-.9-.10*a);pose("UpperArmR",f,-.45,0,.9+.10*a)
        pose("ForearmL",f,-.48);pose("ForearmR",f,-.48)
    clip("Idle",[1,16,31,46,61],idle)
    clip("Walk",[1,5,9,13,17,21,25,29,31],walk)
    clip("Inspect",[1,16,31,46,61],inspect)
    clip("Repair",[1,5,9,13,17,21,25,29,31],repair)
    clip("Celebrate",[1,5,9,13,17,21,25,29,31],cheer)
    # Restore the neutral pose for art previews; NLA tracks are enabled for glTF export separately.
    for bone in rig.pose.bones:bone.rotation_euler=(0,0,0)
    scene.frame_set(1)
def pilot_engineer():
    pilot_materials();rig=pilot_armature()
    B=pilot_ball
    # Weld torso, shoulders and sleeves into one sculpt; no visible shoulder/elbow balls.
    shirt=[B("torso",(0,0,.475),(.156,.105,.192),"pilot_blue")]
    for s in [-1,1]:
        for loc,sc in [((s*.126,0,.565),(.085,.087,.098)),((s*.18,0,.505),(.075,.072,.100)),((s*.221,0,.441),(.068,.065,.097)),((s*.24,-.006,.365),(.061,.060,.086))]:
            shirt.append(B("sleeve",loc,sc,"pilot_blue"))
    pilot_bind(pilot_union("Continuous work shirt",shirt,.009,"pilot_blue"),rig,pilot_shirt_weight)
    pants=[B("pelvis",(0,0,.318),(.148,.104,.107),"pilot_dark")]
    for s in [-1,1]:
        for z,sc in [(.245,(.081,.081,.102)),(.16,(.071,.075,.105)),(.096,(.067,.066,.064))]:
            pants.append(B("trouser",(s*.086,0,z),sc,"pilot_dark"))
    pilot_bind(pilot_union("Continuous work trousers",pants,.008,"pilot_dark"),rig,pilot_pants_weight)
    def attach(o,name):pilot_bind(o,rig,lambda p:{name:1})
    for s,side in [(-1,"L"),(1,"R")]:
        hand=pilot_union("Soft mitten hand "+side,[B("palm",(s*.251,-.014,.298),(.058,.057,.065),"pilot_skin"),B("thumb",(s*.222,-.035,.313),(.027,.028,.037),"pilot_skin")],.006,"pilot_skin")
        attach(hand,"Hand"+side)
        shoe=pilot_union("Rounded work boot "+side,[B("boot",(s*.09,-.052,.053),(.093,.139,.055),"pilot_shoe"),B("heel",(s*.09,.015,.075),(.071,.067,.063),"pilot_shoe")],.006,"pilot_shoe")
        attach(shoe,"Foot"+side)
        attach(B("Soft rubber sole",(s*.09,-.052,.018),(.095,.141,.018),"pilot_sole"),"Foot"+side)
        attach(cube("Bib strap",(s*.081,-.106,.50),(.047,.035,.22),"pilot_dark",.02),"Spine")
        attach(cube("Buckle",(s*.081,-.130,.535),(.049,.025,.041),"pilot_helmet",.01),"Spine")
    attach(cube("Bib pocket",(0,-.107,.417),(.18,.045,.12),"pilot_dark",.025),"Spine")
    attach(cube("Stitched pocket trim",(0,-.135,.448),(.125,.012,.012),"pilot_seam",.004),"Spine")
    attach(cube("Tool belt",(0,-.064,.313),(.28,.13,.053),"pilot_belt",.02),"Hips")
    attach(cube("Belt buckle",(0,-.139,.316),(.055,.025,.04),"pilot_helmet",.01),"Hips")
    for s in [-1,1]:attach(cube("Rounded belt pouch",(s*.139,-.025,.306),(.086,.115,.105),"pilot_belt",.025),"Hips")
    # Short collar, wider rounded cheeks and soft chin: the head sits directly above the shoulders.
    head=pilot_shape("Continuous sculpted head",[(.615,.050,.049,0),(.650,.11,.098,-.016),(.690,.180,.157,-.014),(.755,.237,.193,0),(.825,.256,.213,.008),(.907,.252,.215,.015),(.990,.215,.186,.026),(1.045,.135,.121,.027),(1.071,.025,.025,.027)],"pilot_skin")
    ears=[B("Ear",(s*.245,.004,.810),(.042,.045,.060),"pilot_skin") for s in [-1,1]]
    nose=B("Soft nose",(0,-.203,.790),(.032,.030,.030),"pilot_skin")
    attach(pilot_union("Welded face ears and nose",[head,nose]+ears,.006,"pilot_skin"),"Head")
    # Minimal dot eyes with one catchlight: avoid protruding doll eyeballs, teeth and thick lips.
    for s in [-1,1]:
        attach(B("Inset oval eye",(s*.085,-.194,.844),(.030,.014,.047),"pilot_eye"),"Head")
        attach(B("Tiny eye highlight",(s*.085-.008,-.206,.859),(.009,.005,.012),"pilot_glint"),"Head")
        attach(B("Soft cheek tint",(s*.151,-.158,.777),(.035,.009,.017),"pilot_blush"),"Head")
        attach(tube("Soft eyebrow",[(s*.051,-.199,.911),(s*.082,-.204,.920),(s*.115,-.191,.912)],.007,"pilot_hair"),"Head")
    attach(tube("Small smiling mouth",[(-.044,-.184,.737),(0,-.201,.720),(.044,-.184,.737)],.010,"pilot_mouth"),"Head")
    # Smooth hair mass and subtle sweeping fringe, welded into a single silhouette.
    hair=[B("hair cap",(0,.07,.965),(.248,.190,.124),"pilot_hair"),B("hair back",(0,.115,.875),(.226,.126,.157),"pilot_hair")]
    for s in [-1,1]:hair.append(B("sideburn",(s*.218,.003,.891),(.046,.102,.094),"pilot_hair"))
    for j in range(3):
        hair.append(B("fringe",(-.13+j*.095,-.131,.955),(.085,.078,.050),"pilot_hair"))
    attach(pilot_union("Continuous swept hair",hair,.007,"pilot_hair"),"Head")
    helmet=pilot_shape("Rounded hardhat shell",[(.978,.238,.211,0),(1.002,.267,.234,0),(1.052,.254,.224,0),(1.115,.205,.183,.012),(1.159,.124,.110,.015),(1.175,.025,.025,.015)],"pilot_helmet")
    brim=B("Curved brim",(0,-.033,.985),(.284,.265,.027),"pilot_helmet")
    attach(pilot_union("Seamless helmet and brim",[helmet,brim],.006,"pilot_helmet"),"Head")
    for x,z,r in [(-.036,1.041,.029),(0,1.055,.039),(.036,1.041,.029)]:
        attach(B("Cloud badge",(x,-.222,z),(r,.012,r*.66),"pilot_badge"),"Head")
    attach(rod("Wrench shaft",(.252,-.074,.263),(.252,-.074,.405),.016,"steel"),"HandR")
    attach(tube("Wrench head",[(.219,-.074,.425),(.218,-.074,.396),(.252,-.074,.385),(.285,-.074,.396),(.286,-.074,.425)],.014,"steel"),"HandR")
    pilot_clips(rig)
    return rig,1.19
def pilot_export(rig,name):
    # NLA tracks are exported as independent named clips. All rest meshes have proper skin weights.
    for t in rig.animation_data.nla_tracks:t.mute=False
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+".glb")),export_format="GLB",use_selection=True,
        export_apply=False,export_animations=True,export_animation_mode="NLA_TRACKS",export_nla_strips=True)
    for t in rig.animation_data.nla_tracks:t.mute=True
    for bone in rig.pose.bones:bone.rotation_euler=(0,0,0)
    bpy.context.scene.frame_set(1)
