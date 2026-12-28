package config
import "core:encoding/json"
import "core:os"
import "core:log"

DEFAULT_WINDOW_WIDTH  :: 1024
DEFAULT_WINDOW_HEIGHT :: 768

Error :: enum {
    None,
    CannotReadConfig,
    FailedToParseFile,
    CannotSetExectuablePathAsPWD,
    CannotResetPWD
}

Config :: struct {
    window_width:  i16,
    window_height: i16
}

default_config :: proc() -> Config {
    return Config {
        window_width  = DEFAULT_WINDOW_WIDTH,
        window_height = DEFAULT_WINDOW_HEIGHT
    }
}

set_pwd_to_exe_path :: proc() -> (previous_pwd_path: string, err: os.Error) {
    
    os_err: os.Error = nil
    
    pwd_path: string
    pwd_path, os_err = os.get_working_directory(context.allocator)
    if os_err != nil {
        log.error("os.get_working_directory failed.")
        log.error("Error:", os.error_string(os_err))
        return "", os_err
    }
    
    defer {
        if err != nil {
            delete(pwd_path)
        }
    }
    
    exe_path: string
    exe_path, os_err = os.get_executable_directory(context.allocator)
    if os_err != nil {
        log.error("get_working_directory failed.")
        log.error("Error:", os.error_string(os_err))
        return "", os_err
    }
    
    defer delete(exe_path)
    
    os_err = os.set_working_directory(exe_path); 
    if os_err != nil 
    {
        log.error("os.get_working_directory failed.")
        log.error("Error:", os.error_string(os_err))
        return "", os_err    
    }
    
    return pwd_path, nil
}

reset_to_previous_pwd :: proc(pwd_path: string) -> (err: os.Error) {
    return os.set_working_directory(pwd_path)
}

load_config :: proc() -> (config: Config, err: Error) {
    
    os_err: os.Error = nil

    pwd_path: string
    pwd_path, os_err = set_pwd_to_exe_path()
    if os_err != nil
    {
        return {}, .CannotSetExectuablePathAsPWD
    }
    
    defer {
        if os_err := reset_to_previous_pwd(pwd_path);
            os_err != nil
        {
            err = .CannotResetPWD
        }
        delete(pwd_path)
    }
    
    data: []u8
    data, os_err = os.read_entire_file("config.json", context.allocator)
	if os_err != nil {
		log.error("read_entire_file failed.")
		log.error("Error:", os.error_string(os_err))
		return {}, .CannotReadConfig
	}
	defer delete(data)
	
	log.debug("Raw config file:", string(data))
	
	unmarshal_err := json.unmarshal(data, &config)
	if unmarshal_err != nil {
	   log.error("json.unmarshal failed.")
	   log.error(unmarshal_err)
	   return {}, .FailedToParseFile
	}
	
	log.debug("Parsed config struct:", config)
	
    return config, .None
}  