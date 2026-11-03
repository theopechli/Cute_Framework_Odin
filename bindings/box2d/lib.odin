// Bindings for [[ Box2D ; https://box2d.org ]].
package vendor_box2d

import "base:intrinsics"

_ :: intrinsics

// Box2D 3.2 selects AVX2 or SSE2 at run time, so there is one library per platform. Only the WASM build comes in two
// flavors, one with SIMD and one without.
when ODIN_ARCH == .wasm32 || ODIN_ARCH == .wasm64p32 {
	@(private) VECTOR_EXT :: "_simd" when #config(VENDOR_BOX2D_ENABLE_SIMD128, intrinsics.has_target_feature("simd128")) else ""
}

when ODIN_OS == .JS {
	@(private) LIB_PATH :: #config(CF_WASM_LIB, "../cute_framework/lib/web/release/libcute.a")
} else when ODIN_OS == .Windows {
	when ODIN_DEBUG {
		@(private) LIB_PATH :: "../cute_framework/lib/desktop/debug/cute.lib"
	} else {
		@(private) LIB_PATH :: "../cute_framework/lib/desktop/release/cute.lib"
	}
} else when ODIN_DEBUG {
	@(private) LIB_PATH :: "../cute_framework/lib/desktop/debug/libcute.so"
} else {
	@(private) LIB_PATH :: "../cute_framework/lib/desktop/release/libcute.a"
}
