import bpy, sys, math
S='/tmp/claude-0/s/443751283104/scratchpad'
view = sys.argv[sys.argv.index('--')+1]; out = sys.argv[sys.argv.index('--')+2]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.device = 'CPU'; sc.cycles.samples = int(sys.argv[sys.argv.index('--')+3]) if len(sys.argv) > sys.argv.index('--')+3 else 96; sc.cycles.use_denoising = True
sc.render.resolution_x, sc.render.resolution_y = (1200, 1600) if view=='front' else (1600, 1200)
sc.view_settings.view_transform = 'Standard'; sc.view_settings.exposure = -3.8
def mat(name, c1, c2=None, metal=0.0, rough=0.35, coat=0.3):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    b.inputs['Metallic'].default_value = metal; b.inputs['Roughness'].default_value = rough
    b.inputs['Coat Weight'].default_value = coat
    if c2:
        lw = nt.nodes.new('ShaderNodeLayerWeight'); lw.inputs['Blend'].default_value = 0.55
        mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'
        mix.inputs[6].default_value = (*c1, 1); mix.inputs[7].default_value = (*c2, 1)
        nt.links.new(lw.outputs['Facing'], mix.inputs[0]); nt.links.new(mix.outputs[2], b.inputs['Base Color'])
    else:
        b.inputs['Base Color'].default_value = (*c1, 1)
    return m
pastel = mat('pastel', (0.80, 0.36, 0.50), rough=0.45, coat=0.25)
duo    = mat('duo', (0.42, 0.26, 0.80), (0.95, 0.55, 0.42), metal=0.8, rough=0.25, coat=0.5)
duo2   = mat('duo2', (0.55, 0.40, 0.88), (0.92, 0.60, 0.70), metal=0.7, rough=0.28, coat=0.5)
wallm  = mat('wall', (0.70, 0.66, 0.64), rough=0.9, coat=0)
def imp(f, m):
    bpy.ops.wm.stl_import(filepath=f, global_scale=0.001)
    o = bpy.context.selected_objects[0]; o.data.materials.append(m)
    bpy.context.view_layer.objects.active = o
    try: bpy.ops.object.shade_smooth_by_angle(angle=math.radians(40))
    except Exception as e: print('smooth fail', e)
    return o
for f, m in [('r_board', pastel), ('r_accent', duo), ('r_panel', duo2), ('r_tray', duo2)]: imp(f'{S}/{f}.stl', m)
bpy.ops.mesh.primitive_plane_add(size=2, location=(0, 0.1, -0.0005)); bpy.context.object.data.materials.append(wallm)
def light(loc, power, size, rot):
    bpy.ops.object.light_add(type='AREA', location=loc, rotation=rot); l = bpy.context.object
    l.data.energy = power; l.data.size = size
light((-0.35, 0.40, 0.45), 60, 0.35, (math.radians(-40), math.radians(-35), 0))
light((0.40, 0.05, 0.35), 25, 0.5, (math.radians(10), math.radians(45), 0))
light((0.0, 0.30, 0.6), 12, 0.8, (0, 0, 0))
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (1, 0.97, 0.97, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 0.35
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
cam.lens = 85
if view == 'front':
    co.location = (0, 0.104, 0.64); co.rotation_euler = (0, 0, 0)
else:
    import mathutils
    co.location = mathutils.Vector((0.24, 0.02, 0.46)); tgt = mathutils.Vector((0, 0.10, 0.015))
    f = (tgt - co.location).normalized(); r = f.cross(mathutils.Vector((0,1,0))).normalized(); u = r.cross(f)
    co.rotation_euler = mathutils.Matrix((r, u, -f)).transposed().to_euler(); cam.lens = 65
sc.render.filepath = out
bpy.ops.render.render(write_still=True)
