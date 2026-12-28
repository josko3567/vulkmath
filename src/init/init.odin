package init

import "core:log"
// import "../
import sdl "vendor:sdl3"

APP_IDENTIFIER :: "com." + APP_NAME + ".josko3567.org"
APP_VERSION    :: "0.0"
APP_NAME       :: "vulkmath"

InitError :: enum {
    None,
    SDLFunctionFailed,
    NoRenderDriver
}

Context :: struct {
    driver:   string,
    window:   ^sdl.Window,
    renderer: ^sdl.Renderer
}

// From https://forum.odin-lang.org/t/sdl3-hellope-example/1399
@require_results
get_driver_names :: proc() -> (drivers: []cstring, count: i32) {
	count = sdl.GetNumRenderDrivers()
	drivers = make([]cstring, count)
	for d in 0 ..< count {
		drivers[d] = sdl.GetRenderDriver(d)
	}
	return
}

// From https://forum.odin-lang.org/t/sdl3-hellope-example/1399
set_driver_by_priority :: proc(priority_list: []cstring) -> (driver: cstring) {
	driver_list, _ := get_driver_names()
	defer delete(driver_list)
	for priority in priority_list {
		for d in driver_list {
			if d == priority {
				return priority
			}
		}
	}
	return
}

// Initalize App Metadata, SDL3 Window & Renderer.
init :: proc() -> (cxt: Context, err: InitError) {

    meta_ok := sdl.SetAppMetadata(
        APP_NAME, 
        APP_VERSION, 
        APP_IDENTIFIER
    )
    
    if !meta_ok {
        log.error("SDL_SetAppMetadata failed")
        log.error(string(sdl.GetError()))
        return cxt, .SDLFunctionFailed
    }
    
    log.debug("Set app metadata.");
    
    sdl_ok := sdl.Init({.VIDEO})    
    
    if !sdl_ok {
        log.error("SDL_Init failed")
        log.error(string(sdl.GetError()))
        return cxt, .SDLFunctionFailed
    }

    defer {if err != .None {sdl.Quit()}}
    
    log.debug("SDL initialized.");
    
    // Here we decide which graphics API
    driver: cstring
    
    #partial switch os := ODIN_OS; os {
    case .Linux:
        driver = set_driver_by_priority({
            "vulkan", 
            "gpu", 
            "opengl", 
            "software"
        })
    case .Windows:
        driver = set_driver_by_priority({
            "direct3d12", 
            "direct3d11",
            "direct3d", 
            "vulkan", 
            "gpu", 
            "opengl", 
            "software"
        })
    case .Darwin:
        driver = set_driver_by_priority({
            "metal", 
            "gpu", 
            "opengl", 
            "software"
        })
    case: // Default
        driver = set_driver_by_priority({
            "vulkan",
            "gpu", 
            "opengl", 
            "software"
        })
    }
    
    if driver == nil {
        log.error("Unable to find a suitable graphics API/render driver.")
        log.error(string(sdl.GetError()))
        return cxt, .NoRenderDriver
    }
    
    log.debug("Graphics API/Render Driver:", driver)
    
    window := sdl.CreateWindow(
        APP_NAME, 
        1024, 768, 
        {.RESIZABLE}
    )
    
    if window == nil {
        log.error("SDL_CreateWindow failed")
        log.error(string(sdl.GetError()))
        return cxt, .SDLFunctionFailed
    }
    
    defer {if err != .None {sdl.DestroyWindow(window)}}
    
    renderer := sdl.CreateRenderer(
        window, 
        driver
    )
    
    if renderer == nil {
        log.error("SDL_CreateRenderer failed")
        log.error(string(sdl.GetError()))
        return cxt, .SDLFunctionFailed
    }
    
    defer {if err != .None {sdl.DestroyRenderer(renderer)}}
    
    rlp_ok := sdl.SetRenderLogicalPresentation(
        renderer, 
        1024, 768,
        .LETTERBOX
    )
    
    if !rlp_ok {
        log.error("SDL_SetRenderLogicalPresnetation failed")
        log.error(string(sdl.GetError()))
        return cxt, .SDLFunctionFailed
    }
    
    return Context {
        driver   = string(driver),
        window   = window,
        renderer = renderer
    }, .None
}

uninit :: proc(cxt: Context) {
    sdl.DestroyRenderer(cxt.renderer)
    sdl.DestroyWindow(cxt.window)
    sdl.Quit()
}
