## Analytic two-bone IK used by MMFootIK and MMHandIK.
## Call only from inside a SkeletonModifier3D callback.
class_name MMIK
extends RefCounted


## Rotates bones a (root), b (mid) so that bone c (end) reaches `target` (skeleton space).
## `bend_hint` (skeleton space) biases the bend plane, keeping nearly straight limbs stable.
## `end_rot` is the global rotation for the end bone; when null its current global rotation is kept.
static func two_bone(skel: Skeleton3D, ia: int, ib: int, ic: int, target: Vector3, bend_hint: Vector3, end_rot: Variant = null) -> void:
	var ta := skel.get_bone_global_pose(ia)
	var tb := skel.get_bone_global_pose(ib)
	var tc := skel.get_bone_global_pose(ic)
	var a := ta.origin
	var b := tb.origin
	var c := tc.origin
	var c_gr: Quaternion = tc.basis.get_rotation_quaternion() if end_rot == null else end_rot
	if c.distance_to(target) > 1e-4:
		var a_gr := ta.basis.get_rotation_quaternion()
		var b_gr := tb.basis.get_rotation_quaternion()
		var lab := (b - a).length()
		var lcb := (c - b).length()
		var lat := clampf((target - a).length(), 0.01, (lab + lcb) * 0.999)
		var ac := (c - a).normalized()
		var ab := (b - a).normalized()
		var ba := (a - b).normalized()
		var bc := (c - b).normalized()
		var at := (target - a).normalized()
		var ac_ab_0 := acos(clampf(ac.dot(ab), -1.0, 1.0))
		var ba_bc_0 := acos(clampf(ba.dot(bc), -1.0, 1.0))
		var ac_at_0 := acos(clampf(ac.dot(at), -1.0, 1.0))
		var ac_ab_1 := acos(clampf((lcb * lcb - lab * lab - lat * lat) / (-2.0 * lab * lat), -1.0, 1.0))
		var ba_bc_1 := acos(clampf((lat * lat - lab * lab - lcb * lcb) / (-2.0 * lab * lcb), -1.0, 1.0))
		# Bend direction: the current bend, biased by the hint so a straight limb keeps a stable plane.
		var bend := (b - a) - ac * (b - a).dot(ac)
		var d := bend + bend_hint.normalized() * (lab * 0.05)
		var axis0 := ac.cross(d)
		if axis0.length_squared() < 1e-10:
			return
		axis0 = axis0.normalized()
		var axis1 := (c - a).cross(target - a)
		var r2 := Quaternion.IDENTITY
		if axis1.length_squared() > 1e-10:
			r2 = Quaternion(a_gr.inverse() * axis1.normalized(), ac_at_0)
		var r0 := Quaternion(a_gr.inverse() * axis0, ac_ab_1 - ac_ab_0)
		var r1 := Quaternion(b_gr.inverse() * axis0, ba_bc_1 - ba_bc_0)
		skel.set_bone_pose_rotation(ia, (skel.get_bone_pose_rotation(ia) * (r0 * r2)).normalized())
		skel.set_bone_pose_rotation(ib, (skel.get_bone_pose_rotation(ib) * r1).normalized())
	var new_b_g := skel.get_bone_global_pose(ib).basis.get_rotation_quaternion()
	skel.set_bone_pose_rotation(ic, (new_b_g.inverse() * c_gr).normalized())
