"""read_fbx: joint motion out of an FBX take, as world rotations relative to its T-pose, at 60 frames a second.
Run with Blender's Python (bpy):  python read_fbx.py <fbx folder> <out folder> <take> [<take> ...]
"""
import sys
import bpy
import numpy as np

C = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0.]])            # Blender's z-up to y-up, facing +z
src, dst = sys.argv[1:3]
for nm in sys.argv[3:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.wm.fbx_import(filepath='%s/%s.fbx' % (src, nm))
    a = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
    sc = bpy.context.scene
    hi = max(x.frame_range[1] for x in bpy.data.actions); fps = sc.render.fps / sc.render.fps_base
    names = [b.name for b in a.data.bones]
    t = np.arange(1.2 / fps, (hi - 1) / fps, 1 / 60.)         # the first key is the T-pose: start after it
    M = np.zeros((len(t), len(names), 4, 4))
    for k, s in enumerate(t):
        f = 1 + s * fps; sc.frame_set(int(f), subframe=f - int(f)); w = a.matrix_world
        for i, n in enumerate(names):
            M[k, i] = np.array(w @ a.pose.bones[n].matrix)
    rest = np.array([np.array(a.matrix_world @ b.matrix_local) for b in a.data.bones])
    s = np.linalg.norm(rest[:, :3, 0], axis=1)[:, None, None]; R0 = rest[:, :3, :3] / s
    G = np.einsum('ab,njbc,jdc,ed->njae', C, M[:, :, :3, :3] / np.linalg.norm(M[:, :, :3, :1], axis=2, keepdims=True), R0, C)
    P = np.einsum('ab,njb->nja', C, M[:, :, :3, 3])
    np.savez('%s/%s.npz' % (dst, nm), G=G, P=P, names=names, rest=np.einsum('ab,jb->ja', C, rest[:, :3, 3]))
    print(nm, len(t), 'frames at 60', flush=True)
