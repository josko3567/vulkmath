package config
import "core:encoding/json"
import "core:os"
import "core:log"

DEFAULT_WINDOW_WIDTH  :: 1024
DEFAULT_WINDOW_HEIGHT :: 768

Error :: enum {
    None,
    OSError
}

Config :: struct {
    window_width:  u16
    window_height: u16
}

default_config :: proc() -> Config {
    return Config {
        window_width  = DEFAULT_WINDOW_WIDTH,
        window_height = DEFAULT_WINDOW_HEIGHT
    }
}

load_config :: proc() -> (Config, err: Error) {
    pwd, gwd_err := get_working_directory()
    
    if gwd_err != nil {
        log.error("get_working_directory failed")
        log.error("Error:", os.error_string(gwd_err))
        return Config {}, .OSError
    }
    
    pwd, gwd_err := get_working_directory()
    
    if gwd_err != nil {
        log.error("get_working_directory failed")
        log.error("Error:", os.error_string(gwd_err))
        return Config {}, .OSError
    }
    
    data, read_err := os.read_entire_file("config.json", context.allocator)
	if read_err != nil {
		fmt.eprintfln("Failed to load the file: %v", read_err)
		return
	}
	defer delete(data)
    return Config {}, .None
}  