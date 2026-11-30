"""RC76 shared painted miniature surface treatments, applied to actual exported meshes."""
def diorama_recolor():
    # Update material objects in place so both the GLB and studio render use the same surface.
    table={
      "shell":((.035,.065,.18),.15,.35),"steel":((.21,.30,.52),.16,.38),
      "white":((.93,.88,.79),.02,.40),"blue":((.015,.37,.83),.10,.32),
      "black":((.022,.032,.034),.08,.74),"led":((.015,.67,1.0),0,.28),
      "green":((.15,.58,.31),0,.60),"gold":((1.0,.50,.025),.12,.33),
      "cream":((.94,.82,.65),0,.55),"pearl":((.95,.90,.84),0,.44),
      "orange":((1.0,.30,.025),.05,.40),"rose":((.68,.20,.27),0,.83),
      "petal":((.84,.40,.48),0,.82),"pale":((.87,.59,.61),0,.85),
      "leaf":((.14,.42,.025),0,.63),"lime":((.40,.68,.035),0,.59),
      "wood":((.32,.16,.065),0,.88),"water":((.012,.46,.92),.08,.22),
      "pane":((.18,.39,.43),.04,.28),"bark":((.26,.13,.06),0,.89),
      "leaf0":((.09,.32,.015),0,.68),"leaf1":((.23,.55,.024),0,.64),"leaf2":((.51,.72,.045),0,.62)}
    for key,(color,metal,rough) in table.items():
        if key not in M:continue
        material=M[key];material.diffuse_color=(*color,1)
        node=material.node_tree.nodes.get("Principled BSDF")
        node.inputs["Base Color"].default_value=(*color,1)
        node.inputs["Metallic"].default_value=metal
        node.inputs["Roughness"].default_value=rough
        if key in ["led","green"]:
            node.inputs["Emission Color"].default_value=(*color,1)
            node.inputs["Emission Strength"].default_value=2.0 if key=="led" else .8
def diorama_rack_details(h):
    # A miniature rack has a painted frame, mounting-hole rows and transport feet.
    for s in [-1,1]:
        for j in range(10):
            cube("Recessed rail mounting hole",(s*.315,-.394,.17+(h-.24)*j/10),(.015,.012,.020),"black",.003)
        for y in [-.26,.26]:
            cube("Rubber isolation foot",(s*.265,y,.022),(.14,.14,.044),"rubber",.012)
    cube("Equipment asset tag",(-.23,-.401,max(.12,h-.08)),(.10,.014,.035),"white",.006)
def diorama_tree():
    # Weld several overlapping crown clusters, then retain an organic silhouette with subtle relief.
    prop("canopy")
    leaves=[o for o in bpy.context.scene.objects if o.type=="MESH" and (o.name.startswith("Canopy cluster") or o.name.startswith("Crown"))]
    if leaves:
        crown=pilot_union("Sculpted continuous tree canopy",leaves,.021,"leaf1")
        rc74_smooth(crown,5)
        for vert in crown.data.vertices:
            p=vert.co
            p.z+=.012*math.sin(p.x*29+p.y*17)*math.sin(p.y*26+p.z*13)
        crown.data.update()
        # Small hand-painted leaf tufts give the crown depth without thousands of blades.
        for j in range(20):
            a=j*2.399963;z=1.17+.55*((j*7)%19)/18
            rr=.43 if z<1.50 else .31
            sphere("Small foliage tuft",(rr*math.cos(a),rr*math.sin(a),z),(.13,.12,.105),"leaf"+str(j%3))
def diorama_vehicle_details():
    for y in [-.27,.27]:
        cube("Painted side mirror",(-.41,y*1.18,.64),(.085,.075,.065),"steel",.014)
        cube("Door handle",(-.23,y,.49),(.075,.02,.018),"steel",.005)
        cube("Rear lamp",(.54,y*.83,.30),(.034,.09,.065),"orange",.009)
    cube("Front bumper",(-.565,0,.20),(.085,.49,.085),"steel",.022)
    cube("Rear bumper",(.565,0,.20),(.085,.49,.085),"steel",.022)
