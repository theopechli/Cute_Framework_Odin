package cute_framework

import "core:c"
import la "core:math/linalg"

V2 :: [2]c.float

SinCos :: struct {
	s: c.float,
	c: c.float,
}

M2x2 :: struct {
	x: V2,
	y: V2,
}

M3x2 :: struct {
	m: M2x2,
	p: V2,
}

Transform :: struct {
	r: SinCos,
	p: V2,
}

Ray :: struct {
	/* @member Position. */
	p: V2,

	/* @member Direction (normalized). */
	d: V2,

	/* @member Distance along d from position p to find endpoint of ray. */
	t: c.float,
}

Raycast :: struct {
	/* @member True if the ray hit. When this is false then members t and n are zero'd out. */
	hit: bool,

	/* @member Time of impact. */
	t: c.float,

	/* @member Normal of surface at impact (unit length). */
	n: V2,
}

Circle :: struct {
	p: V2,
	r: c.float,
}

Aabb :: struct {
	min: V2,
	max: V2,
}

Rect :: struct {
	x, y, w, h: c.int,
}

POLY_MAX_VERTS :: 8

Poly :: struct {
	count: c.int,
	verts: [POLY_MAX_VERTS]V2,
	norms: [POLY_MAX_VERTS]V2,
}

Capsule :: struct {
	a: V2,
	b: V2,
	r: c.float,
}

Manifold :: struct {
	/* @member The number of points in the manifold (0, 1 or 2). */
	count: c.int,

	/* @member The collision depth of each point in the manifold. */
	depths: [2]c.float,

	/* @member Up to two points on the contact plane that sufficiently (and minimally) describe how two shapes are touching. */
	contact_points: [2]V2,

	/* @member Always points from shape A to shape B. */
	n: V2,
}

bezier :: #force_inline proc "c" (a: V2, c0: V2, b: V2, t: c.float) -> V2 { return la.lerp(la.lerp(a, c0, t), la.lerp(c0, b, t), t) }

sincos :: proc{
	sincos_f,
	sincos_identity,
}
sincos_f        :: #force_inline proc "c" (radians: c.float) -> SinCos { return SinCos{ s = la.sin(radians), c = la.cos(radians) } }
sincos_identity :: #force_inline proc "c" () -> SinCos { return SinCos{ s = 1.0, c = 0.0 } }

make_transform_TSR :: #force_inline proc "c" (p: V2, s: V2, radians: f32) -> M3x2 {
	sc := sincos(radians)
	m: M3x2
	m.m.x = { sc.c, -sc.s } * s.x
	m.m.y = { sc.s, sc.c } * s.y
	m.p = p
	return m
}


ortho_2d :: #force_inline proc "c" (x: c.float, y: c.float, scale_x: c.float, scale_y: c.float) -> M3x2 {
	return {
		m = {
			x = { 2.0 / scale_x, 0.0 },
			y = { 0.0, 2.0 / scale_y },
		},
		p = { -2.0 * x / scale_x, -2.0 * y / scale_y },
	}
}

make_transform          :: #force_inline proc "c" () -> Transform { return Transform { p = V2{ 0.0, 0.0 }, r = sincos() } }

make_circle             :: #force_inline proc "c" (pos: V2, radius: c.float) -> Circle { return Circle{ p = pos, r = radius } }
make_capsule            :: #force_inline proc "c" (a, b: V2, radius: c.float) -> Capsule { return {a = a, b = b, r = radius} }
make_aabb               :: #force_inline proc "c" (min: V2, max: V2) -> Aabb { return Aabb{ min = min, max = max } }
make_aabb_pos_w_h       :: #force_inline proc "c" (pos: V2, w: c.float, h: c.float) -> Aabb { he := V2{w, h} * 0.5; return Aabb{ min = pos - he, max = pos + he } }
make_aabb_from_top_left :: #force_inline proc "c" (top_left: V2, w: c.float, h: c.float) -> Aabb { return make_aabb(top_left + V2{ 0.0, -h }, top_left + V2{ w, 0.0 }) }
expand_aabb             :: #force_inline proc "c" (aabb: Aabb, v: V2) -> Aabb { return make_aabb(aabb.min - v, aabb.max + v) }

center       :: #force_inline proc "c" (bb: Aabb) -> V2 { return (bb.min + bb.max) * 0.5 }
top_left     :: #force_inline proc "c" (bb: Aabb) -> V2 { return V2{ bb.min.x, bb.max.y } }
top_right    :: #force_inline proc "c" (bb: Aabb) -> V2 { return V2{ bb.max.x, bb.max.y } }
bottom_left  :: #force_inline proc "c" (bb: Aabb) -> V2 { return V2{ bb.min.x, bb.min.y } }
bottom_right :: #force_inline proc "c" (bb: Aabb) -> V2 { return V2{ bb.max.x, bb.min.y } }

make_ray :: #force_inline proc "c" (start, direction_normalized: V2, length: c.float) -> Ray { return {p = start, d = direction_normalized, t = length} }
impact :: #force_inline proc "c" (r: Ray, t: c.float) -> V2 { return r.p + r.d*t }

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	center_of_mass :: proc(poly: Poly) -> V2 ---
}

ShapeType :: enum c.int {
	NONE,
	CIRCLE,
	AABB,
	CAPSULE,
	POLY,
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	inflate                     :: proc(shape: rawptr, type: ShapeType, skin_factor: c.float) ---
	norms                       :: proc(verts: [^]V2, norms: [^]V2, count: c.int) ---
	make_poly                   :: proc(p: ^Poly) ---
	aabb_to_aabb                :: proc(A: Aabb, B: Aabb) -> bool ---
	aabb_to_capsule             :: proc(A: Aabb, B: Capsule) -> bool ---
	circle_to_circle_manifold   :: proc(A: Circle, B: Circle) -> Manifold ---
	circle_to_aabb_manifold     :: proc(A: Circle, B: Aabb) -> Manifold ---
	circle_to_capsule_manifold  :: proc(A: Circle, B: Capsule) -> Manifold ---
	aabb_to_aabb_manifold       :: proc(A: Aabb, B: Aabb) -> Manifold ---
	aabb_to_capsule_manifold    :: proc(A: Aabb, B: Capsule) -> Manifold ---
	capsule_to_capsule_manifold :: proc(A: Capsule, B: Capsule) -> Manifold ---
	circle_to_poly_manifold     :: proc(A: Circle, B: ^Poly) -> Manifold ---
	aabb_to_poly_manifold       :: proc(A: Aabb, B: ^Poly) -> Manifold ---
	poly_to_poly_manifold       :: proc(A: ^Poly, B: ^Poly) -> Manifold ---
}

ToiResult :: struct {
	hit:        c.int,
	toi:        c.float,
	n:          V2,
	p:          V2,
	iterations: c.int,
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	toi      :: proc(A: rawptr, typeA: ShapeType, vA: V2, B: rawptr, typeB: ShapeType, vB: V2, use_radius: c.int) -> ToiResult ---
	collide  :: proc(A: rawptr, typeA: ShapeType, B: rawptr, typeB: ShapeType, m: ^Manifold) ---
	cast_ray :: proc(A: Ray, B: rawptr, typeB: ShapeType, out: ^Raycast) -> bool ---
}
