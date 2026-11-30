"""RC74: original painted miniature art pilot. Uses RC73 armature and clips.
Surface paint is exported as an actual UV texture, not a Blender-only shader."""
import numpy as np
def rc74_materials():
    pilot_materials()
    for key,color,roughness in [
        ("pilot_skin",(.73,.43,.26),.79),("pilot_blue",(.035,.26,.66),.58),
        ("pilot_dark",(.036,.072,.12),.88),("pilot_seam",(.14,.29,.42),.86),
        ("pilot_hair",(.085,.038,.021),.84),("pilot_eye",(.025,.016,.014),.23),
        ("pilot_helmet",(.91,.94,.99),.40),("pilot_belt",(.26,.105,.043),.86),
        ("pilot_shoe",(.075,.053,.038),.84),("pilot_sole",(.10,.085,.065),.94),
        ("pilot_glint",(.90,.83,.68),.72),("pilot_badge",(.025,.45,.92),.42)]:
        M[key]=mat(key,color,0,roughness)
def rc74_sweep(name,sections,material):
    # Elliptical cross-sections perpendicular to a smooth centerline, not a chain of spheres.
    verts=[];count=32
    for j,(x,y,z,rx,ry) in enumerate(sections):
        prev=Vector(sections[max(0,j-1)][:3]);nxt=Vector(sections[min(len(sections)-1,j+1)][:3])
        direction=(nxt-prev).normalized()
        u=direction.cross(Vector((0,1,0))).normalized()
        w=direction.cross(u).normalized()
        center=Vector((x,y,z))
        for k in range(count):
            a=math.tau*k/count
            verts.append(center+u*(rx*math.cos(a))+w*(ry*math.sin(a)))
    faces=[tuple(reversed(range(count)))]
    for j in range(len(sections)-1):
        for k in range(count):
            n=(k+1)%count;faces.append((j*count+k,j*count+n,(j+1)*count+n,(j+1)*count+k))
    faces.append(tuple((len(sections)-1)*count+k for k in range(count)))
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update()
    o=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(o);o.data.materials.append(M[material])
    bpy.ops.object.select_all(action="DESELECT");o.select_set(True);bpy.context.view_layer.objects.active=o
    sub=o.modifiers.new("Tailored profile","SUBSURF");sub.levels=2
    bpy.ops.object.modifier_apply(modifier=sub.name)
    return o
def rc74_smooth(o,iters=12):
    bpy.ops.object.select_all(action="DESELECT");o.select_set(True);bpy.context.view_layer.objects.active=o
    sm=o.modifiers.new("Hand polished surface","SMOOTH");sm.factor=.8;sm.iterations=iters
    bpy.ops.object.modifier_apply(modifier=sm.name)
    for f in o.data.polygons:f.use_smooth=True
    return o
def rc74_uv_texture(obj,key,mode):
    # Actual painted RGBA image, packed in the GLB. Deterministic fine brush/fabric grain.
    size=512
    rng=np.random.default_rng(7419 if mode=="face" else 7420)
    yy,xx=np.mgrid[0:size,0:size].astype(np.float32)/(size-1)
    noise=rng.normal(0,1,(size,size)).astype(np.float32)
    base=np.array(M[key].diffuse_color[:3],dtype=np.float32)
    srgb=lambda a:np.where(a<=.0031308,a*12.92,1.055*np.maximum(a,0)**(1/2.4)-.055)
    base=srgb(base)
    if mode=="face":
        x=xx*.66-.33;z=yy*.65+.56
        # Broad, low contrast painted blush and a small painted smile instead of raised pink meshes.
        blush=np.exp(-((np.abs(x)-.145)/.058)**2-((z-.778)/.036)**2)*.46
        smile=np.exp(-((z-(.733+5.6*x*x))/.0080)**2)*np.exp(-(x/.043)**8)
        rgb=np.broadcast_to(base,(size,size,3)).copy()
        rgb=rgb*(1-blush[...,None])+np.array([.88,.41,.32])*blush[...,None]
        rgb=rgb*(1-smile[...,None]*.88)+np.array([.29,.12,.10])*smile[...,None]*.88
        rgb+=noise[...,None]*.009
    else:
        weave=(np.sin(xx*math.tau*54)*np.sin(yy*math.tau*54))*.018
        grain=noise*.012+weave
        rgb=np.broadcast_to(base,(size,size,3)).copy()+grain[...,None]
    rgba=np.ones((size,size,4),dtype=np.float32);rgba[:,:,:3]=np.clip(rgb,0,1)
    img=bpy.data.images.new("RC74 "+mode+" paint "+key,width=size,height=size,alpha=True)
    img.colorspace_settings.name="sRGB";img.pixels.foreach_set(rgba.reshape(-1));img.update();img.pack()
    material=M[key].copy();material.name="RC74 "+mode+" "+key
    nodes=material.node_tree.nodes;bsdf=nodes.get("Principled BSDF")
    tex=nodes.new("ShaderNodeTexImage");tex.image=img;tex.extension="REPEAT"
    material.node_tree.links.new(tex.outputs["Color"],bsdf.inputs["Base Color"])
    obj.data.materials.clear();obj.data.materials.append(material)
    # Remove stale UV maps left by voxel remeshing so Blender and glTF sample the same paint.
    while len(obj.data.uv_layers):obj.data.uv_layers.remove(obj.data.uv_layers[0])
    uv=obj.data.uv_layers.new(name="PaintUV")
    uv.active_render=True
    bpy.context.view_layer.update()
    matrix=obj.matrix_world
    for face in obj.data.polygons:
        for li in face.loop_indices:
            p=matrix@obj.data.vertices[obj.data.loops[li].vertex_index].co
            if mode=="face":
                u=(p.x+.33)/.66 if p.y<-.065 else .015
                vv=(p.z-.56)/.65
            else:
                # Cylindrical cloth paint projection with repeatable small weave.
                u=math.atan2(p.y,p.x)/math.tau*2;vv=p.z*2
            uv.data[li].uv=(u,vv)
    obj.data.uv_layers.active=uv
def rc75_surface_point(mesh,x,z,offset=.0015):
    # Project tiny facial details onto the actual sculpt, avoiding detached or buried features.
    bpy.context.view_layer.update()
    inv=mesh.matrix_world.inverted()
    origin=inv@Vector((x,-.6,z)); direction=(inv.to_3x3()@Vector((0,1,0))).normalized()
    hit,loc,normal,index=mesh.ray_cast(origin,direction)
    assert hit,("face projection",x,z)
    p=mesh.matrix_world@loc
    return (p.x,p.y-offset,p.z)
def rc75_folds(obj,kind):
    # Broad, restrained garment folds sculpted into the surface before skinning.
    for vert in obj.data.vertices:
        p=vert.co; x,y,z=p.x,p.y,p.z
        if kind=="shirt":
            sleeve=max(0,min(1,(abs(x)-.135)/.09))
            elbow=math.exp(-((z-.435)/.048)**2)
            waist=math.exp(-((z-.357)/.035)**2)*(1-sleeve)
            amp=.0018*(sleeve*elbow*math.sin((z+.15*abs(x))*180)+waist*math.sin((z+.19*x)*150))
        else:
            knee=math.exp(-((z-.18)/.047)**2)
            amp=.0015*knee*math.sin((z+.16*abs(x))*155)
        # World transform is identity after union; fold only on front and back surfaces.
        p.y+=amp*max(-1,min(1,y/.045))
    obj.data.update()
def rc74_engineer(role="technician"):
    rc74_materials();rig=pilot_armature();B=pilot_ball
    assert role in ["technician","server","office","manager"]
    work=role in ["technician","server"]
    for key,color in {
        "server":{"pilot_blue":(.035,.38,.60),"pilot_helmet":(.90,.93,.98),"pilot_skin":(.49,.25,.13),"pilot_hair":(.043,.026,.018)},
        "office":{"pilot_blue":(.76,.67,.52),"pilot_dark":(.22,.30,.29),"pilot_skin":(.82,.51,.34),"pilot_hair":(.25,.10,.038)},
        "manager":{"pilot_blue":(.115,.155,.18),"pilot_dark":(.075,.10,.12),"pilot_skin":(.65,.37,.22),"pilot_hair":(.15,.12,.10)}
    }.get(role,{}).items():
        M[key]=mat(key,color,0,.84)
    M["eye_white"]=mat("eye white",(.94,.91,.85),0,.32)
    M["eye_iris"]=mat("warm iris",(.25,.10,.037),0,.28)
    M["safety_trim"]=mat("orange safety trim",(1,.36,.025),0,.48)
    for key,color in [("role_shirt",(.84,.79,.67)),("role_tie",(.57,.20,.08)),("role_screen",(.06,.32,.30)),("role_frame",(.09,.12,.14)),("role_paper",(.86,.80,.67)),("role_glasses",(.19,.13,.075))]:
        M[key]=mat(key,color,0,.68)
    shirt=[pilot_shape("Tailored jacket torso",[(.29,.105,.075,0),(.34,.146,.098,0),(.43,.153,.109,0),(.53,.165,.106,0),(.59,.148,.087,0),(.63,.085,.063,0)],"pilot_blue")]
    for s in [-1,1]:
        shirt.append(rc74_sweep("Tapered jacket sleeve",[(s*.10,0,.59,.045,.045),(s*.14,0,.565,.084,.083),(s*.185,0,.505,.073,.071),(s*.221,-.002,.441,.067,.065),(s*.239,-.006,.37,.059,.059),(s*.245,-.008,.324,.048,.048)],"pilot_blue"))
    jacket=rc74_smooth(pilot_union("Tailored continuous work jacket",shirt,.007,"pilot_blue"))
    rc75_folds(jacket,"shirt")
    rc74_uv_texture(jacket,"pilot_blue","fabric");pilot_bind(jacket,rig,pilot_shirt_weight)
    pants=[B("pelvis",(0,0,.318),(.143,.100,.098),"pilot_dark")]
    for s in [-1,1]:
        pants.append(rc74_sweep("Tapered trouser",[(s*.083,0,.35,.055,.06),(s*.086,0,.29,.080,.078),(s*.09,0,.235,.072,.073),(s*.09,.002,.18,.066,.067),(s*.09,.004,.12,.065,.064),(s*.09,.003,.07,.058,.058)],"pilot_dark"))
    trousers=rc74_smooth(pilot_union("Tailored continuous trousers",pants,.007,"pilot_dark"))
    rc75_folds(trousers,"pants")
    rc74_uv_texture(trousers,"pilot_dark","fabric");pilot_bind(trousers,rig,pilot_pants_weight)
    def attach(o,name):pilot_bind(o,rig,lambda p:{name:1})
    for s,side in [(-1,"L"),(1,"R")]:
        hand=rc74_smooth(pilot_union("Sculpted glove-free hand "+side,[B("palm",(s*.25,-.012,.291),(.052,.050,.059),"pilot_skin"),B("thumb",(s*.222,-.033,.306),(.025,.026,.033),"pilot_skin")],.005,"pilot_skin"),8)
        attach(hand,"Hand"+side)
        shoe=rc74_smooth(pilot_union("Painted leather boot "+side,[B("toe",(s*.09,-.055,.049),(.091,.130,.048),"pilot_shoe"),B("ankle",(s*.09,.009,.087),(.070,.071,.071),"pilot_shoe")],.005,"pilot_shoe"),8)
        attach(shoe,"Foot"+side)
        attach(B("Rubber sole",(s*.09,-.052,.018),(.092,.135,.016),"pilot_sole"),"Foot"+side)
        attach(tube("Boot welt",[(s*.09-.078,-.079,.037),(s*.09,-.17,.037),(s*.09+.078,-.079,.037)],.005,"pilot_sole"),"Foot"+side)
        if work: attach(tube("Stitched bib strap",[(s*.085,-.060,.603),(s*.083,-.101,.54),(s*.083,-.116,.46)],.020,"pilot_dark"),"Spine")
        if work: attach(cube("Painted brass buckle",(s*.083,-.127,.52),(.039,.020,.038),"safety_trim",.009),"Spine")
        attach(tube("Sleeve cuff seam",[(s*.245-.043,-.038,.337),(s*.245,-.058,.335),(s*.245+.043,-.038,.337)],.006,"pilot_seam"),"Forearm"+side)
        if role=="technician": attach(cube("Tool pouch",(s*.136,-.021,.316),(.077,.102,.087),"pilot_belt",.021),"Hips")
    if work:
        attach(cube("Rounded cloth bib",(0,-.103,.435),(.17,.040,.137),"pilot_dark",.025),"Spine")
        attach(tube("Bib pocket stitching",[(-.061,-.128,.46),(-.061,-.128,.414),(0,-.131,.402),(.061,-.128,.414),(.061,-.128,.46)],.005,"pilot_seam"),"Spine")
        attach(tube("Collar seam",[(-.059,-.059,.618),(0,-.077,.590),(.059,-.059,.618)],.008,"pilot_seam"),"Spine")
    else:
        for s in [-1,1]:
            collar=cube("Tailored collar",(s*.042,-.084,.593),(.064,.028,.070),"role_shirt",.012)
            collar.rotation_euler.y=s*.35;attach(collar,"Spine")
        if role=="office":
            attach(tube("Staff lanyard",[(-.052,-.087,.594),(-.045,-.111,.518),(0,-.122,.462),(.045,-.111,.518),(.052,-.087,.594)],.006,"pilot_dark"),"Spine")
            attach(cube("Office name badge",(0,-.132,.450),(.052,.012,.071),"role_paper",.009),"Spine")
            attach(cube("Badge portrait",(0,-.141,.464),(.025,.005,.026),"role_screen",.004),"Spine")
        else:
            attach(cube("Shirt insert",(0,-.107,.532),(.076,.022,.142),"role_shirt",.009),"Spine")
            attach(cube("Copper silk tie",(0,-.126,.521),(.029,.012,.121),"role_tie",.008),"Spine")
            attach(B("Tie knot",(0,-.131,.58),(.019,.010,.018),"role_tie"),"Spine")
            for s in [-1,1]:
                lapel=cube("Suit lapel",(s*.052,-.113,.548),(.045,.022,.135),"pilot_dark",.009)
                lapel.rotation_euler.y=s*.27;attach(lapel,"Spine")
            for z in [.392,.435]:attach(B("Suit button",(.012,-.119,z),(.009,.006,.009),"role_glasses"),"Spine")
    if work:
        attach(cube("Leather belt",(0,-.058,.325),(.268,.118,.040),"pilot_belt",.015),"Hips")
        attach(cube("Brass clasp",(0,-.128,.325),(.044,.018,.031),"pilot_helmet",.009),"Hips")
    # Slightly smaller head, flatter broad cheeks, sculpted chin and painted expression.
    head=pilot_shape("Miniature portrait",[(.626,.045,.05,0),(.651,.090,.085,-.015),(.691,.157,.141,-.020),(.745,.207,.180,-.007),(.815,.227,.202,.004),(.892,.229,.202,.012),(.960,.194,.174,.022),(1.004,.128,.109,.027),(1.025,.025,.025,.027)],"pilot_skin")
    ears=[B("Ear",(s*.217,.005,.810),(.036,.040,.052),"pilot_skin") for s in [-1,1]]
    nose=B("Subtle nose",(0,-.192,.790),{"technician":(.023,.025,.024),"server":(.028,.028,.021),"office":(.019,.023,.022),"manager":(.027,.029,.030)}[role],"pilot_skin")
    skin=rc74_smooth(pilot_union("Hand painted continuous portrait",[head,nose]+ears,.0045,"pilot_skin"),10)
    rc74_uv_texture(skin,"pilot_skin","face")
    smile_points=[rc75_surface_point(skin,x,.733+5.6*x*x,.0010) for x in [-.042,-.035,-.025,-.012,0,.012,.025,.035,.042]]
    attach(skin,"Head")
    attach(tube("Fine sculpt-following smile",smile_points,.0035,"pilot_mouth"),"Head")
    for s in [-1,1]:
        ep=rc75_surface_point(skin,s*.078,.844,.002)
        attach(B("Rounded eye white",ep,(.042,.015,.048),"eye_white"),"Head")
        attach(B("Warm iris",(ep[0],ep[1]-.013,ep[2]),(.029,.009,.034),"eye_iris"),"Head")
        attach(B("Dark pupil",(ep[0],ep[1]-.021,ep[2]),(.020,.006,.025),"pilot_eye"),"Head")
        attach(B("Eye catchlight",(ep[0]-.009,ep[1]-.026,ep[2]+.012),(.009,.003,.010),"pilot_glint"),"Head")
        attach(B("Secondary eye catchlight",(ep[0]+.010,ep[1]-.026,ep[2]-.013),(.004,.002,.005),"pilot_glint"),"Head")
        attach(tube("Tapered brow",[(s*.052,-.180,.896),(s*.077,-.192,.907),(s*.102,-.182,.899)],.006,"pilot_hair"),"Head")
    hair=[B("Hair cap",(0,.054,.927),(.228,.184,.109),"pilot_hair"),B("Hair back",(0,.10,.863),(.205,.119,.143),"pilot_hair")]
    for s in [-1,1]:hair.append(B("Side lock",(s*.197,.004,.872),(.043,.088,.084),"pilot_hair"))
    if role=="manager":
        hair.append(B("Combed short fringe",(.035,-.118,.941),(.157,.055,.036),"pilot_hair"))
    elif role=="office":
        hair.append(B("Side-swept fringe",(.095,-.128,.935),(.115,.065,.051),"pilot_hair"))
    else:
        hair.append(B("Swept fringe",(-.067,-.127,.932),(.147,.064,.052),"pilot_hair"))
    if role=="office":
        hair.append(B("Swept side part",(.06,-.102,.974),(.162,.099,.073),"pilot_hair"))
        hair.append(B("Low tied bun",(0,.205,.879),(.090,.088,.100),"pilot_hair"))
    if role=="manager":
        hair.append(B("Combed crown",(-.035,-.025,.980),(.195,.15,.071),"pilot_hair"))
    hair_mesh=rc74_smooth(pilot_union("Sculpted swept hair",hair,.005,"pilot_hair"),10)
    # Low relief sculpting lines follow the sweep, not separate thick hair cylinders.
    for vert in hair_mesh.data.vertices:
        p=vert.co
        if p.y>.025 and p.z>.80:
            mask=math.exp(-((p.z-.91)/.11)**2)
            p.y+=.0022*mask*math.sin(p.x*94+p.z*35)
    hair_mesh.data.update();attach(hair_mesh,"Head")
    if work:
        helmet=pilot_shape("Matte hardhat",[(.943,.222,.201,0),(.958,.246,.221,0),(1.004,.238,.213,0),(1.061,.193,.177,.012),(1.107,.117,.105,.012),(1.126,.025,.025,.012)],"pilot_helmet")
        brim=B("Rounded visor",(0,-.027,.954),(.260,.247,.020),"pilot_helmet")
        attach(rc74_smooth(pilot_union("Painted hardhat and visor",[helmet,brim],.005,"pilot_helmet"),10),"Head")
        for x,z,r in [(-.030,1.003,.023),(0,1.016,.030),(.030,1.003,.023)]:
            attach(B("Small cloud emblem",(x,-.204,z),(r,.009,r*.65),"pilot_badge"),"Head")
    if role=="technician":
        attach(rod("Wrench shaft",(.252,-.062,.255),(.252,-.062,.39),.014,"steel"),"HandR")
        attach(tube("Wrench head",[(.223,-.062,.411),(.224,-.062,.386),(.252,-.062,.374),(.280,-.062,.386),(.281,-.062,.411)],.012,"steel"),"HandR")
    elif role=="server":
        attach(tube("Headset headband",[(-.231,.02,.85),(-.22,.04,.95),(0,.06,1.04),(.22,.04,.95),(.231,.02,.85)],.014,"role_frame"),"Head")
        for s in [-1,1]:attach(B("Headset cushion",(s*.231,.005,.82),(.028,.045,.051),"role_frame"),"Head")
        attach(tube("Microphone boom",[(.237,-.01,.82),(.215,-.105,.79),(.145,-.165,.78)],.009,"role_frame"),"Head")
    elif role=="manager":
        for s in [-1,1]:
            x=s*.078
            attach(tube("Thin spectacle rim",[(x+.047*math.cos(j*math.tau/24),-.231,.844+.048*math.sin(j*math.tau/24)) for j in range(25)],.0045,"role_glasses"),"Head")
            attach(tube("Spectacle temple",[(x+s*.039,-.21,.85),(s*.206,-.06,.858),(s*.227,.015,.84)],.0045,"role_glasses"),"Head")
        attach(tube("Spectacle bridge",[(-.039,-.214,.85),(0,-.218,.86),(.039,-.214,.85)],.0045,"role_glasses"),"Head")
    if role in ["server","office","manager"]:
        if role=="manager":
            attach(cube("Leather folio",(.25,-.082,.34),(.146,.034,.201),"pilot_belt",.018),"HandR")
            attach(cube("Cream checklist",(.25,-.103,.34),(.118,.008,.166),"role_paper",.008),"HandR")
            for j in range(4):attach(cube("Checklist ink",(.25,-.109,.295+j*.025),(.074,.003,.005),"role_frame",.001),"HandR")
        else:
            attach(cube("Tablet enclosure",(.25,-.083,.34),(.145,.036,.198),"role_frame",.018),"HandR")
            attach(cube("Tablet glass",(.25,-.104,.34),(.119,.007,.168),"role_screen",.009),"HandR")
            for j in range(3):attach(cube("Telemetry bar",(.215+j*.034,-.110,.318+j*.012),(.020,.004,.034+j*.024),"pilot_glint",.003),"HandR")
    pilot_clips(rig)
    return rig,1.14 if work else 1.08
