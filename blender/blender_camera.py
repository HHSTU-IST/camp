import bpy

bpy.ops.object.camera_add(location=(6, -6, 4))
cam = bpy.context.object
bpy.context.scene.camera = cam

look = -cam.location
quat = look.to_track_quat("-Z", "Y")
cam.rotation_euler = quat.to_euler()
