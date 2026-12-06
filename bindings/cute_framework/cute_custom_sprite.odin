package cute_framework

import "core:c"

Frame :: struct {
	id:    c.uint64_t,
	delay: c.float,
}

Animation :: struct {
	name:           cstring,
	play_direction: PlayDirection,
	frames:         [^]Frame,
	frame_offset:   c.int,
}

AnimationTable :: [^]^Animation

Png :: struct {
	path: cstring,
	id:   c.uint64_t,
	pix:  [^]Pixel,
	w:    c.int,
	h:    c.int,
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	custom_sprite_load_png :: proc(png_path: cstring, png: ^Png = nil) -> Result ---
	custom_sprite_load_png_from_memory :: proc(png_path: cstring, memory: rawptr, size: c.size_t, png: ^Png = nil) ---
	custom_sprite_unload_png :: proc(png: Png) -> Result ---
	make_custom_sprite_animation :: proc(name: cstring, pngs: [^]Png, pngs_count: c.int, delays: [^]c.float, delays_count: c.int) -> ^Animation ---
	custom_sprite_get_animation :: proc(name: cstring) -> ^Animation ---
	make_custom_sprite_animation_table :: proc(sprite_name: cstring, animations: [^]^Animation, animations_count: c.int) -> ^AnimationTable ---
	custom_sprite_get_animation_table :: proc(sprite_name: cstring) -> ^AnimationTable ---
	make_custom_sprite :: proc(sprite_name: cstring, table: ^AnimationTable = nil) -> Sprite ---
}
