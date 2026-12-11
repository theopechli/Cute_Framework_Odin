package cute_framework

import "core:c"

import b2 "../box2d"

v2_to_b2      :: #force_inline proc "contextless" (v: V2) -> b2.Vec2 { return {v.x, v.y} }
b2_to_v2      :: #force_inline proc "contextless" (v: b2.Vec2) -> V2 { return {v.x, v.y} }
sincos_to_b2  :: #force_inline proc "contextless" (r: SinCos) -> b2.Rot { return {c = r.c, s = r.s} }
b2_to_sincos  :: #force_inline proc "contextless" (q: b2.Rot) -> SinCos { return {s = q.s, c = q.c} }
circle_to_b2  :: #force_inline proc "contextless" (circle: Circle) -> b2.Circle { return {center = v2_to_b2(circle.p), radius = circle.r} }
capsule_to_b2 :: #force_inline proc "contextless" (capsule: Capsule) -> b2.Capsule { return {center1 = v2_to_b2(capsule.a), center2 = v2_to_b2(capsule.b), radius = capsule.r} }
aabb_to_b2    :: #force_inline proc "contextless" (bb: Aabb) -> b2.AABB { return {lowerBound = v2_to_b2(bb.min), upperBound = v2_to_b2(bb.max)} }
b2_to_aabb    :: #force_inline proc "contextless" (bb: b2.AABB) -> Aabb { return make_aabb(b2_to_v2(bb.lowerBound), b2_to_v2(bb.upperBound)) }

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	poly_to_b2 :: proc(poly: ^Poly, radius: c.float) -> b2.Polygon ---
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	physics_draw :: proc(world: b2.WorldId, thickness: c.float) ---
	physics_step :: proc(world: b2.WorldId, substep_count: c.int) ---
}
