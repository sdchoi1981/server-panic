"""RC72 original character sculpt: shaped continuous head and torso surfaces,
individual costume silhouettes and hierarchical rigid joints for Godot."""
def character_palette(role):
    extra_palette()
    skin={"technician":(.88,.53,.32),"server":(.66,.36,.19),"office":(.94,.63,.43),"manager":(.78,.46,.28)}[role]
    for key,col,rough,metal in [
        ("face",skin,.49,0),("inner_ear",(.73,.28,.19),.65,0),
        ("cheek",(.98,.29,.31),.64,0),("lip",(.42,.10,.085),.48,0),
        ("mouth",(.075,.018,.022),.51,0),("teeth",(.99,.94,.83),.36,0),
        ("sclera",(.99,.98,.91),.23,0),("iris",(.16,.075,.027),.24,0),
        ("pupil",(.012,.007,.009),.18,0),("spark",(1,1,1),.17,0),
        ("hair_dark",(.085,.026,.012),.44,0),("hair_light",(.26,.078,.022),.47,0),
        ("workblue",(.015,.19,.73),.58,0),("workcyan",(.025,.44,.88),.52,0),
        ("navy",(.022,.055,.14),.66,0),("shirt",(.94,.96,1),.67,0),
        ("suit",(.028,.065,.17),.60,0),("orange_trim",(1,.24,.012),.42,0),
        ("helmet",(1,.48,.012) if role=="technician" else (.88,.95,1),.25,.04),
        ("boot",(.045,.035,.037),.40,0),("sole",(.13,.10,.095),.67,0),
        ("leather",(.40,.16,.035),.57,0),("lens",(.08,.16,.24),.23,.10)]:
        M[key]=mat(key,col,metal,rough)
    # Subtle subsurface scattering is baked into the studio render only; GLB retains PBR colors.
    node=M["face"].node_tree.nodes.get("Principled BSDF")
    if "Subsurface Weight" in node.inputs: node.inputs["Subsurface Weight"].default_value=.045
def sculpt_rings(name,rings,material):
    # Cross sections create a single shaped surface, instead of disconnected head/body spheres.
    count=48; verts=[]
    for z,rx,ry,cy in rings:
        for i in range(count):
            a=math.tau*i/count
            verts.append((rx*math.cos(a),cy+ry*math.sin(a),z))
    faces=[tuple(reversed(range(count)))]
    for j in range(len(rings)-1):
        for i in range(count):
            k=(i+1)%count
            faces.append((j*count+i,j*count+k,(j+1)*count+k,(j+1)*count+i))
    faces.append(tuple((len(rings)-1)*count+i for i in range(count)))
    mesh=bpy.data.meshes.new(name); mesh.from_pydata(verts,[],faces); mesh.update()
    obj=bpy.data.objects.new(name,mesh); bpy.context.collection.objects.link(obj)
    obj.data.materials.append(M[material])
    for poly in mesh.polygons: poly.use_smooth=True
    sub=obj.modifiers.new("Continuous sculpt subdivision","SUBSURF"); sub.levels=2; sub.render_levels=2
    return obj
def staff_sculpt(role,offset=(0,0,0),scale=1.0):
    character_palette(role)
    tech=role=="technician"; server=role=="server"; office=role=="office"; manager=role=="manager"
    before=set(bpy.context.scene.objects)
    def group():
        return set(bpy.context.scene.objects)-before
    def fresh(fn):
        a=set(bpy.context.scene.objects); fn()
        bpy.context.view_layer.update()
        return sorted(set(bpy.context.scene.objects)-a,key=lambda o:o.name)
    def ball(n,pos,dim,m): return sphere(n,pos,dim,m)
    def block(n,pos,dim,m,bev=.025): return cube(n,pos,dim,m,bev)
    def oval_tube(n,points,r,m): return tube(n,points,r,m)
    # Head occupies roughly 39% of the height; cheek, jaw, forehead and cranium are distinct profiles.
    root=pivot("StaffRig",(0,0,0),[])
    def head():
        sculpt_rings("Sculpted face and jaw",[(.748,.065,.065,-.012),(.765,.132,.117,-.018),(.802,.190,.169,-.012),(.856,.226,.198,0),(.918,.239,.208,.004),(.987,.228,.202,.014),(1.047,.177,.158,.027),(1.082,.090,.083,.027),(1.09,.025,.025,.027)],"face")
        for side in [-1,1]:
            ball("Ear",(side*.224,.012,.858),(.049,.047,.069),"face")
            ball("Ear inner",(side*.250,-.018,.857),(.023,.019,.038),"inner_ear")
            ball("Rosy cheek",(side*.153,-.164,.835),(.047,.018,.022),"cheek")
            oval_tube("Expressive eyebrow",[(side*.045,-.195,.987),(side*.086,-.209,.996),(side*.128,-.188,.983)],.012,"hair_dark")
        ball("Soft rounded nose",(0,-.204,.875),(.033,.037,.033),"face")
        # Smile is an integrated curved lip and inset mouth, rather than a floating black sphere.
        ball("Smile interior",(0,-.178,.802),(.070,.026,.039),"mouth")
        ball("Upper smile teeth",(0,-.201,.815),(.048,.007,.012),"teeth")
        ball("Smile tongue",(0,-.201,.790),(.033,.008,.009),"lip")
        oval_tube("Smile lower lip",[(-.055,-.184,.797),(0,-.204,.774),(.055,-.184,.797)],.007,"lip")
        # Overlapping directional locks form a deliberate hairstyle, not a single hair cap.
        ball("Hair crown",(0,.045,1.023),(.241,.207,.119),"hair_dark")
        ball("Hair back",(0,.105,.925),(.222,.143,.189),"hair_dark")
        for side in [-1,1]:
            lock=ball("Temple lock",(side*.189,-.020,.951),(.056,.125,.105),"hair_dark")
            lock.rotation_euler.y=side*.16
        if office:
            for j in range(5):
                o=ball("Side swept bang",(-.145+j*.066,-.125,1.018+j*.004),(.091,.100,.068),"hair_light" if j%3==0 else "hair_dark")
                o.rotation_euler.y=-.35
            ball("Ponytail tie",(0,.213,.992),(.080,.05,.08),"orange_trim")
            ball("Ponytail",(0,.254,.914),(.101,.095,.164),"hair_dark")
            ball("Ponytail tip",(.044,.254,.796),(.070,.076,.083),"hair_light")
        elif manager:
            for j in range(6):
                o=ball("Combed quiff",(-.16+j*.059,-.113,1.055),(.065,.092,.068+j*.003),"hair_dark")
                o.rotation_euler.y=-.45
        else:
            for j in range(4):
                ball("Helmet fringe",(-.13+j*.083,-.134,1.006),(.064,.073,.060),"hair_dark")
            # The brim and crown are modeled as curved manufactured profiles, with ribs and cloud badge.
            sculpt_rings("Hardhat dome",[(1.024,.235,.211,0),(1.042,.252,.220,0),(1.09,.241,.213,0),(1.149,.202,.180,.003),(1.191,.127,.119,.005),(1.205,.035,.035,.005)],"helmet")
            ball("Hardhat curved brim",(0,-.036,1.039),(.273,.258,.029),"helmet")
            for x in [-.09,.09]:
                oval_tube("Molded hardhat rib",[(x,-.16,1.078),(x,-.09,1.155),(x,0,1.184),(x,.10,1.151)],.012,"helmet")
            for x,z,rr in [(-.035,1.095,.031),(0,1.111,.04),(.035,1.095,.031)]:
                ball("Helmet cloud insignia",(x,-.205,z),(rr,.014,rr*.72),"shirt" if tech else "workblue")
        if server:
            oval_tube("Headset arc",[(-.228,.03,.92),(-.216,.08,1.02),(0,.14,1.10),(.216,.08,1.02),(.228,.03,.92)],.018,"navy")
            for x in [-.242,.242]: ball("Headset earpad",(x,.006,.885),(.039,.047,.063),"workcyan")
            oval_tube("Headset microphone",[(.24,-.02,.86),(.217,-.13,.822),(.113,-.192,.819)],.012,"navy")
            ball("Microphone capsule",(.11,-.193,.819),(.027,.016,.018),"navy")
    head_parts=fresh(head)
    head_joint=pivot("HeadJoint",(0,0,.744),head_parts,root)
    for side,suffix in [(-1,"L"),(1,"R")]:
        def eyes():
            x=side*.090
            ball("Eye white",(x,-.190,.924),(.057,.034,.069),"sclera")
            ball("Iris",(x+.006,-.219,.921),(.036,.013,.047),"iris")
            ball("Pupil",(x+.006,-.230,.924),(.024,.010,.034),"pupil")
            ball("Primary catchlight",(x-.006,-.239,.943),(.012,.007,.015),"spark")
            ball("Secondary catchlight",(x+.021,-.238,.910),(.006,.005,.007),"spark")
            oval_tube("Upper eyelid",[(x-.048,-.203,.943),(x,-.225,.989),(x+.048,-.202,.944)],.008,"hair_dark")
        # Pivot helper positions are absolute before parenting. Keep the local transform explicitly.
        ep=fresh(eyes)
        joint=pivot("Eye"+suffix,(side*.09,-.19,.924),ep)
        world=joint.matrix_world.copy(); joint.parent=head_joint; joint.matrix_world=world
    if manager:
        def glasses():
            for side in [-1,1]:
                x=side*.09
                oval_tube("Round spectacle frame",[(x+.064*math.cos(j*math.tau/24),-.244,.925+.073*math.sin(j*math.tau/24)) for j in range(25)],.008,"lens")
                oval_tube("Spectacle temple",[(x+side*.06,-.244,.93),(side*.222,-.08,.94),(side*.238,.025,.91)],.009,"lens")
            oval_tube("Spectacle bridge",[(-.026,-.246,.94),(0,-.25,.95),(.026,-.246,.94)],.009,"lens")
        for obj in fresh(glasses):
            world=obj.matrix_world.copy();obj.parent=head_joint;obj.matrix_world=world
    # Torso profile and clothing, separate silhouette per profession.
    def torso():
        color="workblue" if tech else "workcyan" if server else "shirt" if office else "suit"
        sculpt_rings("Tailored torso",[(.326,.100,.076,0),(.355,.151,.105,0),(.435,.158,.112,0),(.553,.181,.107,.005),(.618,.151,.089,0),(.647,.079,.066,0)],color)
        ball("Neck",(0,0,.678),(.078,.072,.100),"face")
        if tech or server:
            for side in [-1,1]:
                oval_tube("Overall shoulder strap",[(side*.093,-.078,.607),(side*.091,-.116,.527),(side*.086,-.116,.421)],.025,"navy")
                block("Metal strap buckle",(side*.091,-.137,.533),(.048,.022,.040),"gold",.01)
            block("Bib pocket",(0,-.124,.457),(.135,.034,.084),"navy",.021)
            block("Orange pocket piping",(0,-.149,.48),(.105,.010,.012),"orange_trim",.005)
            for side in [-1,1]:
                block("Tool belt pouch",(side*.151,-.041,.351),(.095,.126,.123),"leather",.027)
            block("Belt",(0,-.082,.350),(.28,.085,.051),"leather",.015)
            block("Belt buckle",(0,-.137,.350),(.060,.026,.043),"gold",.009)
        else:
            for side in [-1,1]:
                collar=block("Shirt collar",(side*.046,-.089,.608),(.080,.042,.080),"shirt",.018)
                collar.rotation_euler.y=side*.47
            if manager:
                block("Shirt inset",(0,-.110,.516),(.10,.024,.17),"shirt",.01)
                block("Tie knot",(0,-.132,.593),(.044,.026,.045),"orange_trim",.012)
                block("Silk tie",(0,-.137,.515),(.043,.018,.13),"orange_trim",.012)
                for side in [-1,1]:
                    lap=block("Jacket lapel",(side*.070,-.118,.550),(.064,.030,.15),"navy",.012)
                    lap.rotation_euler.y=side*.29
            else:
                oval_tube("Blue lanyard",[(-.06,-.098,.616),(-.043,-.122,.531),(0,-.13,.472),(.043,-.122,.531),(.06,-.098,.616)],.009,"workblue")
                block("Employee ID",(0,-.144,.455),(.066,.016,.087),"shirt",.009)
                block("ID portrait",(0,-.155,.47),(.033,.005,.030),"workcyan",.003)
        for j in range(3):
            ball("Clothing button",(0,-.112,.40+j*.046),(.010,.008,.010),"gold" if tech else "navy")
    for obj in fresh(torso):
        world=obj.matrix_world.copy();obj.parent=root;obj.matrix_world=world
    bpy.context.view_layer.update()
    for side,suffix in [(-1,"L"),(1,"R")]:
        x=side*.100
        def thigh():
            ball("Upper trouser leg",(x,0,.265),(.088,.087,.116),"navy" if not office else "suit")
            if tech: block("Cargo seam",(x+side*.071,-.005,.264),(.022,.080,.09),"workblue",.006)
        leg=pivot("Leg"+suffix,(x,0,.355),fresh(thigh),root)
        def lower_leg():
            ball("Shaped lower leg",(x,.005,.143),(.071,.074,.100),"navy" if not office else "suit")
            ball("Rounded footwear",(x,-.049,.063),(.093,.143,.063),"boot")
            block("Shoe outsole",(x,-.043,.021),(.178,.266,.036),"sole",.015)
            for j in range(2): block("Shoe seam",(x,-.104+j*.036,.104),(.091,.011,.012),"workcyan" if tech or server else "sole",.004)
        knee=pivot("Knee"+suffix,(x,0,.211),fresh(lower_leg))
        world=knee.matrix_world.copy();knee.parent=leg;knee.matrix_world=world
        color="workblue" if tech else "workcyan" if server else "shirt" if office else "suit"
        def upper_arm():
            ball("Rounded shoulder",(side*.182,0,.567),(.084,.089,.090),color)
            ball("Upper sleeve",(side*.219,0,.494),(.068,.069,.101),color)
        arm=pivot("Arm"+suffix,(side*.180,0,.586),fresh(upper_arm),root)
        def forearm():
            ball("Forearm",(side*.236,-.006,.390),(.058,.062,.083),color if manager or tech else "face")
            block("Sleeve cuff",(side*.236,-.006,.350),(.103,.110,.042),color,.018)
            ball("Mitten palm",(side*.242,-.015,.302),(.056,.060,.068),"face")
            ball("Sculpted thumb",(side*.204,-.048,.322),(.026,.028,.041),"face")
            oval_tube("Finger seam",[(side*.218,-.066,.286),(side*.243,-.070,.277),(side*.267,-.061,.286)],.0035,"inner_ear")
            if side==1:
                if tech:
                    rod("Wrench handle",(side*.245,-.065,.265),(side*.245,-.065,.45),.020,"steel")
                    oval_tube("Open wrench head",[(.202,-.065,.468),(.206,-.065,.425),(.245,-.065,.415),(.285,-.065,.425),(.289,-.065,.468)],.017,"steel")
                elif server or office:
                    block("Tablet shell",(.243,-.106,.377),(.19,.047,.25),"navy",.026)
                    block("Tablet display",(.243,-.133,.377),(.163,.012,.216),"glass",.012)
                    for j in range(3): block("Tablet telemetry",(.19+j*.05,-.141,.33+j*.019),(.022,.007,.052+j*.03),"led",.004)
                else:
                    block("Manager clipboard",(.245,-.099,.365),(.18,.033,.235),"leather",.018)
                    block("Clipboard sheet",(.245,-.119,.367),(.152,.010,.197),"shirt",.005)
                    for j in range(4): block("Checklist line",(.245,-.127,.315+j*.034),(.096,.005,.009),"workblue",.002)
        elbow=pivot("Elbow"+suffix,(side*.236,0,.435),fresh(forearm))
        world=elbow.matrix_world.copy();elbow.parent=arm;elbow.matrix_world=world
    # Validate each world-space part before scaling the root for the dock.
    bpy.context.view_layer.update()
    for obj in group():
        if obj.type=="MESH":
            assert max(obj.dimensions)<.75,(role,obj.name,tuple(obj.dimensions))
    root.scale=(scale,scale,scale);root.location=offset
    bpy.context.view_layer.update()
    return 1.22*scale
