"""Open an isolated editable inspection copy; never save into asset source."""
import bpy
import atexit
import mathutils
import os
import sys
import tempfile

origin = bpy.data.filepath
if not origin:
    raise RuntimeError("Select an existing .blend file")
scratch = os.path.join(tempfile.gettempdir(), f"CozyStylized3D-Preview-{os.getpid()}.blend")
bpy.ops.wm.save_as_mainfile(filepath=scratch, relative_remap=True)
def clean():
    for suffix in ("", "1"):
        try:
            os.remove(scratch + suffix)
        except FileNotFoundError:
            pass
atexit.register(clean)
scene = bpy.context.scene
scene.render.threads_mode = 'FIXED'
scene.render.threads = 4
args = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []

# A kit can contain several independent displays. Hide other displays in the
# inspection copy, retaining the source camera orientation as a framing hint.
if '--collection' in args:
    name = args[args.index('--collection')+1]
    selected = bpy.data.collections.get(name)
    if selected is None:
        raise RuntimeError(f"Unknown display collection: {name}")
    def contains(c):
        return c == selected or any(contains(child) for child in c.children)
    def hosts(s):
        return contains(s.collection) or any(
            obj.instance_type == 'COLLECTION' and obj.instance_collection and contains(obj.instance_collection)
            for obj in s.objects
        )
    if not hosts(scene):
        match = next((s for s in bpy.data.scenes if hosts(s)), None)
        if match:
            bpy.context.window.scene = match
            scene = match
        else:
            # Unlinked standalone Asset Browser collection: link only in scratch.
            scene.collection.children.link(selected)
    def show_layers(layer):
        if contains(layer.collection) or layer.collection in selected.children_recursive or layer.collection == selected:
            layer.exclude = False
            layer.hide_viewport = False
            layer.collection.hide_viewport = False
        for child in layer.children:
            show_layers(child)
    show_layers(bpy.context.view_layer.layer_collection)
    keep = set(selected.all_objects)
    keep.update(obj for obj in scene.objects if obj.instance_type == 'COLLECTION'
                and obj.instance_collection and contains(obj.instance_collection))
    for obj in scene.objects:
        if obj.type not in {'CAMERA','LIGHT'}:
            obj.hide_set(obj not in keep)
            if obj in keep:
                obj.hide_viewport = False
    bpy.context.view_layer.update()

def layout():
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type != 'VIEW_3D':
                continue
            space = area.spaces.active
            space.overlay.show_overlays = False
            space.lock_camera = False
            space.shading.type = 'MATERIAL' if '--materials' in args else 'SOLID'
            if space.shading.type == 'SOLID':
                space.shading.color_type = 'MATERIAL'
            # Orbit about the subject from its authored presentation camera.
            region = space.region_3d
            if region and scene.camera:
                q = scene.camera.matrix_world.to_quaternion()
                # Evaluated collection instances carry their own world transforms.
                deps = bpy.context.evaluated_depsgraph_get()
                pts = [inst.matrix_world @ mathutils.Vector(v)
                       for inst in deps.object_instances if inst.object.type == 'MESH'
                       for v in inst.object.bound_box]
                if pts:
                    low = mathutils.Vector(tuple(min(v[i] for v in pts) for i in range(3)))
                    high = mathutils.Vector(tuple(max(v[i] for v in pts) for i in range(3)))
                    center = (low+high)/2
                    region.view_location = center
                    region.view_rotation = q
                    region.view_distance = max((high-low).length*0.85, 0.3)
                    region.view_perspective = 'PERSP'
                    if '--eye' in args:
                        # Neutral standalone room display, viewed at furniture/eye height.
                        size = high-low
                        offset = scene.camera.matrix_world.translation-center
                        horizontal = mathutils.Vector((offset.x, offset.y, 0)).normalized()
                        eye_z = low.z + size.z*0.56
                        target = mathutils.Vector((center.x, center.y, eye_z-size.z*0.05))
                        eye = mathutils.Vector((center.x,center.y,eye_z)) + horizontal * max(size.x,size.y)*0.50
                        region.view_location = target
                        region.view_rotation = (target-eye).to_track_quat('-Z','Y')
                        region.view_distance = (eye-target).length
    return None
layout()
print(f"COZY_VIEWER_COPY={os.path.basename(bpy.data.filepath)}, source={os.path.basename(origin)}, objects={len(scene.objects)}, threads={scene.render.threads}", flush=True)
if '--test' in args:
    if bpy.app.background:
        deps = bpy.context.evaluated_depsgraph_get()
        count = sum(1 for i in deps.object_instances if i.object.type in {'MESH', 'CURVE', 'FONT'})
        if count == 0:
            raise RuntimeError("No evaluated geometry in selected display")
        print(f"COZY_VIEWER_GEOMETRY={count}", flush=True)
        bpy.ops.wm.quit_blender()
    else:
        def finish_test():
            try:
                win = bpy.context.window_manager.windows[0]
                with bpy.context.temp_override(window=win):
                    bpy.ops.screen.screenshot(filepath=os.path.join(tempfile.gettempdir(), "CozyStylized3D-3d-selftest.png"))
            finally:
                bpy.ops.wm.quit_blender()
        bpy.app.timers.register(finish_test, first_interval=3)
