package cute_framework

import "core:c"

import sdl "vendor:sdl3"

DisplayID :: distinct c.uint32_t

AppOptionFlags :: distinct bit_set[AppOptionFlagBits; c.int]
AppOptionFlagBits :: enum c.int {
	NO_GFX_BIT,
	FULLSCREEN_BIT,
	RESIZABLE_BIT,
	HIDDEN_BIT,
	WINDOW_POS_CENTERED_BIT,
	FILE_SYSTEM_DONT_DEFAULT_MOUNT_BIT,
	NO_AUDIO_BIT,
	GFX_D3D11_BIT,
	GFX_D3D12_BIT,
	GFX_METAL_BIT,
	GFX_VULKAN_BIT,
	GFX_OPENGL_BIT,
	GFX_DEBUG_BIT,
	NO_HIGH_DPI_BIT,
	GFX_WEBGPU_BIT,
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	default_display      :: proc() -> DisplayID ---
	display_count        :: proc() -> c.int ---
	display_width        :: proc(display_id: DisplayID) -> c.int ---
	display_height       :: proc(display_id: DisplayID) -> c.int ---
	display_refresh_rate :: proc(display_id: DisplayID) -> c.float ---
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	make_app                      :: proc(window_title: cstring, display_id: DisplayID, x, y, w, h: c.int, options: AppOptionFlags, argv0: cstring) -> Result ---
	destroy_app                   :: proc() ---
	app_is_running                :: proc() -> bool ---
	app_signal_shutdown           :: proc() ---
	app_update                    :: proc(on_update: OnUpdateFn = nil) ---
	app_draw_onto_screen          :: proc(clear: bool = false) -> c.int ---
	app_get_size                  :: proc(w, h: ^c.int) ---
	app_get_width                 :: proc() -> c.int ---
	app_get_height                :: proc() -> c.int ---
	app_get_display_scale         :: proc() -> c.float ---
	app_display_scale_was_changed :: proc() -> bool ---
	app_get_pixel_scale           :: proc() -> c.float ---
	app_set_size                  :: proc(w, h: c.int) ---
	app_get_position              :: proc(x, y: ^c.int) ---
	app_set_position              :: proc(x, y: c.int) ---
	app_center_window             :: proc() ---
	app_was_resized               :: proc() -> bool ---
	app_was_minimized             :: proc() -> bool ---
	app_was_restored              :: proc() -> bool ---
	app_init_imgui                :: proc() -> rawptr ---
}

MSAA :: enum c.int {
	NONE,
	_2X,
	_4X,
	_8X,
}

PresentMode :: enum c.int {
	IMMEDIATE,
	VSYNC,
	MAILBOX,
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	app_set_msaa                       :: proc(sample_count: c.int) -> bool ---
	app_get_canvas                     :: proc() -> Canvas ---
	app_set_canvas_size                :: proc(w, h: c.int) ---
	app_get_canvas_width               :: proc() -> c.int ---
	app_get_canvas_height              :: proc() -> c.int ---
	app_set_present_mode               :: proc(mode: PresentMode) -> bool ---
	app_get_present_mode               :: proc() -> PresentMode ---
	app_set_windowed_mode              :: proc() ---
	app_set_borderless_fullscreen_mode :: proc() ---
	app_set_fullscreen_mode            :: proc() ---
	app_get_framerate                  :: proc() -> c.float ---
}

@(link_prefix = "cf_", default_calling_convention = "c")
foreign lib {
	app_get_window :: proc() -> ^sdl.Window ---
}
