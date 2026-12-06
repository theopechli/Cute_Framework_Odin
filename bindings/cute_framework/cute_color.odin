package cute_framework

import "core:c"

Color :: distinct [4]c.float

Pixel :: struct #raw_union {
	colors: [4]c.uint8_t,
	_:      [4]c.uint8_t,
	val:    c.uint32_t,
}

make_color :: proc{
	make_color_rgb_f,
	make_color_rgba_f,
	make_color_rgb,
	make_color_rgba,
}
make_color_rgb_f  :: #force_inline proc "c" (r, g, b: c.float) -> Color { return {r, g, b, 1.0} }
make_color_rgba_f :: #force_inline proc "c" (r, g, b, a: c.float) -> Color { return {r, g, b, a} }
make_color_rgb    :: #force_inline proc "c" (r, g, b: c.uint8_t) -> Color { return {c.float(r)/255.0, c.float(g)/255.0, c.float(b)/255.0, 1.0} }
make_color_rgba   :: #force_inline proc "c" (r, g, b, a: c.uint8_t) -> Color { return {c.float(r), c.float(g), c.float(b), c.float(a)} / 255.0 }
make_color_hex    :: #force_inline proc "c" (hex: c.int) -> Color { return make_color_rgba(c.uint8_t((hex & 0xFF0000) >> 16), c.uint8_t((hex & 0x00FF00) >> 8), c.uint8_t(hex & 0x0000FF), 0xFF) }

make_pixel :: proc{
	make_pixel_rgb,
}
make_pixel_rgb :: #force_inline proc "c" (r: c.uint8_t, g: c.uint8_t, b: c.uint8_t) -> Pixel { return {colors = {r, g, b, 255}} }

color_invisible :: #force_inline proc "c" () -> Color { return make_color_rgba_f(0.0, 0.0, 0.0, 0.0) }
color_clear     :: #force_inline proc "c" () -> Color { return make_color_rgba_f(0.0, 0.0, 0.0, 0.0) }
color_black     :: #force_inline proc "c" () -> Color { return make_color_rgb_f(0.0, 0.0, 0.0) }
color_white     :: #force_inline proc "c" () -> Color { return make_color_rgb_f(1.0, 1.0, 1.0) }
color_red       :: #force_inline proc "c" () -> Color { return make_color_rgb_f(1.0, 0.0, 0.0) }
color_green     :: #force_inline proc "c" () -> Color { return make_color_rgb_f(0.0, 1.0, 0.0) }
color_blue      :: #force_inline proc "c" () -> Color { return make_color_rgb_f(0.0, 0.0, 1.0) }
color_yellow    :: #force_inline proc "c" () -> Color { return make_color_rgb_f(1.0, 1.0, 0.0) }
color_orange    :: #force_inline proc "c" () -> Color { return make_color_rgb_f(1.0, 0.65, 0.0) }
color_purple    :: #force_inline proc "c" () -> Color { return make_color_rgb_f(1.0, 0.0, 1.0) }
color_grey      :: #force_inline proc "c" () -> Color { return make_color_rgb_f(0.5, 0.5, 0.5) }
color_cyan      :: #force_inline proc "c" () -> Color { return make_color_rgb(68, 220, 235) }
color_magenta   :: #force_inline proc "c" () -> Color { return make_color_rgb(224, 70, 224) }
