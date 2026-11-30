"""RC70 original casual art modules. Executed by bake_art.py in its modeling namespace."""
import random
def extra_palette():
    for k,col,metal,rough,emit in [
        ("cream",(.92,.80,.61),.02,.42,0),("orange",(1,.31,.025),.10,.30,0),
        ("rose",(.96,.17,.38),0,.55,0),("petal",(1,.44,.65),0,.58,0),
        ("pale",(1,.72,.79),0,.58,0),("leaf",(.19,.49,.055),0,.58,0),
        ("lime",(.42,.75,.06),0,.53,0),("wood",(.42,.19,.065),0,.52,0),
        ("water",(.015,.47,.91),.18,.22,0),("warm",(1,.63,.14),0,.30,2),
        ("hair",(.12,.047,.023),0,.53,0),("uniform",(.025,.25,.82),0,.56,0),
        ("pane",(.12,.53,.79),.05,.19,0),("pearl",(.95,.94,1),.02,.34,0)]:
        M[k]=mat(k,col,metal,rough,emit)
    n=M["pane"].node_tree.nodes.get("Principled BSDF")
    n.inputs["Alpha"].default_value=.36
    if hasattr(M["pane"],"surface_render_method"): M["pane"].surface_render_method="DITHERED"
    elif hasattr(M["pane"],"blend_method"): M["pane"].blend_method="BLEND"
def arc_mesh(name,cx,cy,r,width,z0,z1,material,a0=0,a1=math.pi/2):
    # Real swept annular segment, not a stack of intersecting rectangular blocks.
    verts=[]; faces=[]; steps=32
    for i in range(steps+1):
        a=a0+(a1-a0)*i/steps
        for rr,zz in [(r-width/2,z0),(r+width/2,z0),(r+width/2,z1),(r-width/2,z1)]:
            verts.append((cx+rr*math.cos(a),cy+rr*math.sin(a),zz))
    for i in range(steps):
        for j in range(4):
            q=(j+1)%4; faces.append((4*i+j,4*(i+1)+j,4*(i+1)+q,4*i+q))
    faces.extend([(3,2,1,0),(steps*4,steps*4+1,steps*4+2,steps*4+3)])
    mesh=bpy.data.meshes.new(name); mesh.from_pydata(verts,[],faces); mesh.update()
    obj=bpy.data.objects.new(name,mesh); bpy.context.collection.objects.link(obj)
    return finish(obj,name,material,.012)
def tube(name,coords,r,material):
    curve=bpy.data.curves.new(name,"CURVE"); curve.dimensions="3D"; curve.resolution_u=12
    curve.bevel_depth=r; curve.bevel_resolution=4; curve.use_fill_caps=True
    sp=curve.splines.new("BEZIER"); sp.bezier_points.add(len(coords)-1)
    for bp,co in zip(sp.bezier_points,coords):
        bp.co=co; bp.handle_left_type="AUTO"; bp.handle_right_type="AUTO"
    obj=bpy.data.objects.new(name,curve); bpy.context.collection.objects.link(obj); obj.data.materials.append(M[material])
    bpy.ops.object.select_all(action="DESELECT"); obj.select_set(True); bpy.context.view_layer.objects.active=obj
    bpy.ops.object.convert(target="MESH")
    return bpy.context.object
def blossom(x,y,z,s):
    sphere("Leaf base",(x,y,z),(.10*s,.085*s,.055*s),"leaf")
    for j in range(5):
        a=math.tau*j/5
        sphere("Petal",(x+.042*s*math.cos(a),y+.042*s*math.sin(a),z+.04*s),(.042*s,.038*s,.026*s),"petal" if j%2 else "rose")
    sphere("Flower center",(x,y,z+.065*s),(.025*s,.025*s,.015*s),"gold")
def cloud(x,y,z,s=1):
    for dx,dz,r in [(-.23,0,.23),(0,.13,.31),(.25,0,.23)]:
        sphere("Cloud puff",(x+dx*s,y,z+dz*s),(r*s,.19*s,r*.84*s),"pearl")
    for dx in [-.14,.14]:
        sphere("Cloud eye",(x+dx*s,y-.177*s,z+.04*s),(.034*s,.018*s,.047*s),"black")
        sphere("Cloud cheek",(x+dx*1.55*s,y-.16*s,z-.03*s),(.047*s,.018*s,.026*s),"petal")
    sphere("Cloud smile",(x,y-.193*s,z-.045*s),(.056*s,.017*s,.030*s),"black")
def character(x=0,y=0,office=False,scale=1):
    # Full-body sculpted character with separate limbs; source is editable geometry.
    def p(a,b,c): return (x+a*scale,y+b*scale,c*scale)
    def ball(n,a,b,c,dim,m): return sphere(n,p(a,b,c),tuple(t*scale for t in dim),m)
    def block(n,a,b,c,dim,m,bev=.025): return cube(n,p(a,b,c),tuple(t*scale for t in dim),m,bev*scale)
    for side in [-1,1]:
        ball("Boot",side*.10,-.045,.085,(.092,.14,.075),"shell")
        ball("Trouser leg",side*.10,0,.21,(.085,.085,.16),"shell")
        ball("Sleeve",side*.21,0,.46,(.078,.085,.13),"pearl" if office else "uniform")
        ball("Hand",side*.24,-.045,.34,(.063,.065,.075),"skin")
    ball("Body",0,0,.42,(.19,.13,.22),"pearl" if office else "uniform")
    block("Belt",0,-.10,.27,(.29,.065,.045),"wood")
    block("Badge",.08,-.135,.48,(.065,.025,.08),"gold")
    ball("Hair back",0,.055,.76,(.25,.20,.24),"hair")
    ball("Head",0,-.015,.74,(.23,.20,.235),"skin")
    for side in [-1,1]:
        ball("Ear",side*.225,-.02,.72,(.042,.055,.065),"skin")
        ball("Eye",side*.087,-.195,.765,(.035,.023,.051),"black")
        ball("Eye glint",side*.087+.009,-.213,.783,(.012,.008,.014),"pearl")
        ball("Blush",side*.135,-.186,.69,(.044,.019,.024),"petal")
    ball("Nose",0,-.21,.71,(.039,.035,.033),"skin")
    ball("Smile",0,-.205,.655,(.060,.019,.036),"black")
    ball("Tongue",0,-.219,.641,(.028,.008,.012),"petal")
    if office:
        ball("Hair sweep",-.09,-.09,.91,(.17,.13,.10),"hair")
        ball("Bun",0,.17,.90,(.12,.11,.13),"hair")
        block("Tablet",.19,-.14,.39,(.20,.045,.26),"blue")
    else:
        ball("Hard hat",0,0,.94,(.26,.23,.125),"gold")
        ball("Helmet brim",0,-.04,.875,(.28,.26,.036),"gold")
        block("Helmet ridge",0,.01,1.035,(.07,.28,.035),"gold")
        cloud(x,y-.23*scale,.945*scale,.15*scale)
        block("Tool pouch",.18,-.03,.28,(.10,.13,.14),"wood")
    return 1.08*scale
def production_prop(key):
    extra_palette()
    if key=="entrance":
        cube("Entry threshold",(0,0,.045),(2.32,.88,.09),"cream",.035)
        for x in [-.96,.96]:
            cube("Rounded pillar",(x,.03,.68),(.25,.33,1.26),"pearl",.095)
            cube("Cyan pillar strip",(x,-.155,.66),(.075,.03,.70),"led",.02)
        for x in [-.43,.43]:
            cube("Sliding door frame",(x,.04,.65),(.84,.075,1.16),"blue",.035)
            cube("Glass door",(x,-.01,.66),(.75,.025,1.06),"pane",.005)
            cube("Brass handle",(x*.20,-.05,.63),(.045,.05,.23),"gold",.016)
        cube("Deep rounded canopy",(0,-.10,1.34),(2.40,.84,.25),"orange",.12)
        cube("White canopy cap",(0,-.08,1.48),(2.36,.80,.09),"pearl",.045)
        for x in [-.68,0,.68]: cyl("Recessed downlight",(x,-.32,1.21),.075,.02,"warm")
        for x,z,r in [(-.48,1.57,.38),(0,1.77,.48),(.48,1.57,.38)]:
            sphere("Rounded cloud sign",(x,-.48,z),(r,.15,r*.83),"blue")
        cube("Cloud sign foundation",(0,-.48,1.53),(1.62,.28,.46),"blue",.10)
        tube("Luminous cloud outline",[(-.25,-.65,1.79),(-.34,-.65,1.91),(-.19,-.65,2.01),(0,-.65,2.10),(.20,-.65,2.01),(.32,-.65,1.89),(.23,-.65,1.79),(-.25,-.65,1.79)],.025,"led")
        return 2.16
    if key=="glass_corner":
        for z0,z1,m,w in [(0,.12,"pearl",.23),(.12,.24,"blue",.13),(1.42,1.64,"pearl",.25),(1.39,1.43,"led",.09)]:
            arc_mesh("Continuous curved fascia",0,0,.77,w,z0,z1,m)
        arc_mesh("Curved glazing",0,0,.77,.025,.24,1.39,"pane")
        for j in range(5):
            a=j*math.pi/8; x=.77*math.cos(a); y=.77*math.sin(a)
            cube("Window mullion",(x,y,.81),(.058,.058,1.18),"blue",.02)
        return 1.64
    if key=="roof_solar":
        cube("Rounded rooftop base",(0,0,.09),(1.9,1.15,.18),"pearl",.08)
        for x in [-.44,.44]:
            for y in [-.18,.30]:
                frame=cube("Solar frame",(x,y,.46),(.78,.43,.055),"steel",.02); frame.rotation_euler.x=.35
                for j in range(4):
                    panel=cube("Photovoltaic cell",(x-.27+j*.18,y,.49),(.155,.38,.025),"blue",.005); panel.rotation_euler.x=.35
            for y in [-.27,.27]: rod("Solar support",(x,y,.17),(x,y,.43),.035,"steel")
        return .65
    if key=="blossom":
        rng=random.Random(17)
        rod("Trunk",(0,0,0),(0,0,1.13),.105,"wood")
        for j in range(7):
            a=j*math.tau/7; x=.42*math.cos(a); y=.42*math.sin(a); z=1.10+.17*(j%2)
            rod("Branch",(0,0,.57),(x,y,z),.052,"wood")
            sphere("Blossom crown",(x,y,z),(.31,.30,.29),["petal","rose","pale"][j%3])
            for k in range(12):
                theta=k*2.399963
                zz=z+.26*math.cos(k*math.pi/12)
                rr=.25*math.sin((k+.5)*math.pi/12)
                sphere("Pink flower cluster",(x+rr*math.cos(theta),y+rr*math.sin(theta),zz),(.17,.16,.15),["petal","rose","pale"][(j+k)%3])
                if k%3==0: blossom(x+rr*math.cos(theta),y+rr*math.sin(theta),zz+.10,.75)
        sphere("Upper crown",(0,0,1.55),(.44,.43,.35),"pale")
        for j in range(9):
            a=j*math.tau/9; blossom(.33*math.cos(a),.33*math.sin(a),1.77,.8)
        return 1.91
    if key=="fountain":
        cyl("Stone foundation",(0,0,.09),.76,.18,"cream")
        cyl("Pool rim",(0,0,.19),.73,.10,"pearl")
        cyl("Blue water surface",(0,0,.255),.63,.025,"water")
        cyl("Central pedestal",(0,0,.35),.19,.20,"blue")
        cyl("Upper basin",(0,0,.48),.37,.08,"pearl")
        cyl("Upper water",(0,0,.528),.33,.018,"water")
        for j in range(12):
            a=j*math.tau/12
            tube("Water cascade",[(.32*math.cos(a),.32*math.sin(a),.55),(.39*math.cos(a),.39*math.sin(a),.49),(.48*math.cos(a),.48*math.sin(a),.27)],.013,"led")
        for j in range(5):
            a=j*math.tau/5
            tube("Arcing fountain jet",[(0,0,.55),(.08*math.cos(a),.08*math.sin(a),.95),(.31*math.cos(a),.31*math.sin(a),.72),(.42*math.cos(a),.42*math.sin(a),.29)],.022,"led")
        for j in range(18):
            a=j*math.tau/18; blossom(.69*math.cos(a),.69*math.sin(a),.23,.65)
        return 1.16
    if key=="bench":
        for x in [-.45,.45]:
            for y in [-.16,.16]: cube("Rounded bench foot",(x,y,.10),(.085,.085,.20),"shell",.02)
            cube("Back support",(x,.18,.35),(.07,.09,.48),"shell",.015)
        for j in range(4): cube("Seat slat",(0,-.20+j*.105,.24),(1.12,.09,.07),"orange",.023)
        for j in range(3): cube("Backrest slat",(0,.19,.34+j*.10),(1.12,.07,.085),"wood",.02)
        return .60
    if key=="planter":
        cube("Rounded ceramic planter",(0,0,.15),(1.10,.48,.30),"cream",.10)
        cube("Soil bed",(0,0,.30),(.96,.39,.04),"wood",.015)
        for j in range(7):
            x=-.42+j*.14; y=.07*(-1)**j
            sphere("Shrub",(x,y,.37),(.14,.15,.12),"lime" if j%2 else "leaf")
            blossom(x,y,.46,1.0)
        return .57
    if key=="street_lamp":
        cyl("Base",(0,0,.05),.14,.10,"shell")
        rod("Pole",(0,0,.10),(0,0,.93),.042,"shell")
        cyl("Lantern lower ring",(0,0,.95),.105,.07,"gold")
        cyl("Glowing lantern",(0,0,1.06),.083,.17,"warm")
        cyl("Rounded cap",(0,0,1.17),.12,.07,"shell")
        return 1.21
    if key=="sofa":
        for x in [-.45,.45]:
            for y in [-.19,.19]: cyl("Short leg",(x,y,.06),.045,.12,"wood")
        cube("Upholstered base",(0,0,.18),(1.18,.62,.23),"orange",.09)
        for x in [-.25,.25]:
            cube("Seat cushion",(x,-.03,.32),(.47,.50,.18),"gold",.08)
            cube("Back cushion",(x,.24,.51),(.47,.21,.43),"orange",.09)
        for x in [-.53,.53]: cube("Rounded armrest",(x,0,.38),(.18,.61,.27),"orange",.08)
        cloud(.14,-.14,.56,.48)
        return .75
    if key=="monitor":
        cube("Foot",(0,0,.035),(.54,.31,.07),"steel",.03)
        cube("Stem",(0,.04,.18),(.12,.12,.26),"steel",.025)
        cube("Rounded monitor frame",(0,0,.43),(.94,.12,.50),"shell",.055)
        cube("Display",(0,-.066,.43),(.84,.016,.40),"glass",.008)
        for j in range(5):
            h=.07+j*.043; cube("Telemetry bars",(-.32+j*.13,-.078,.25+h/2),(.085,.012,h),"led",.004)
        return .70
    if key=="mascot":
        cyl("Plaza podium",(0,0,.10),.48,.20,"cream")
        cyl("Blue trim",(0,0,.20),.43,.045,"blue")
        cloud(0,0,.49,1.05)
        return .90
    if key in ["technician","office_worker"]: return character(office=key=="office_worker")
    raise ValueError(key)

PRODUCTION_KEYS=["entrance","glass_corner","roof_solar","blossom","fountain","bench","planter","street_lamp","sofa","monitor","mascot","technician","office_worker"]
