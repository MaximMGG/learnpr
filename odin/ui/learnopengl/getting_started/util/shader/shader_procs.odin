package shader

import gl "vendor:OpenGL"
import la "core:math/linalg"
import "core:os"
import "core:fmt"


Shader :: struct {
    id: u32
}


@(private)
check_status :: proc(id: u32, type: u32) -> bool {
    switch type {
    case gl.VERTEX_SHADER:
        status: i32
        gl.GetShaderiv(id, gl.COMPILE_STATUS, &status)
        if bool(status) == gl.FALSE {
            err_buf: [1024]u8
            len: i32
            gl.GetShaderInfoLog(id, 1024, &len, &err_buf[0])
            fmt.eprintln("Compile VERTEX shader error:", transmute(string)err_buf[0:len])
            return false
        }
    case gl.FRAGMENT_SHADER:
        status: i32
        gl.GetShaderiv(id, gl.COMPILE_STATUS, &status)
        if bool(status) == gl.FALSE {
            err_buf: [1024]u8
            len: i32
            gl.GetShaderInfoLog(id, 1024, &len, &err_buf[0])
            fmt.eprintln("Compile FRAGMENT shader error:", transmute(string)err_buf[0:len])
            return false
        }
    case gl.PROGRAM:
        status: i32
        gl.GetProgramiv(id, gl.LINK_STATUS, &status)
        if bool(status) == gl.FALSE {
            err_buf: [1024]u8
            len: i32
            gl.GetProgramInfoLog(id, 1024, &len, &err_buf[0])
            fmt.eprintln("Link program error:", transmute(string)err_buf[0:len])
            return false
        }
    }
    return true
}

@(private)
compile_shader :: proc(path: string, type: u32) -> (u32, bool) {
    f, f_ok := os.open(path, {.Read})
    if f_ok != nil {
        fmt.eprintln("Open file:", path, "error")
        return 0, false
    }
    defer os.close(f)
    buf: [4096]u8
    read_bytes, read_error := os.read(f, buf[:])
    if read_error != nil {
        fmt.eprintln("Read from file:", path, "error")
        return 0, false
    }

    id := gl.CreateShader(type)
    s_source := cstring(raw_data(buf[:read_bytes]))
    gl.ShaderSource(id, 1, &s_source, nil)
    gl.CompileShader(id)
    if !check_status(id, type) {
        gl.DeleteShader(id)
        return 0, false
    }
    return id, true
}


load :: proc(vertex_path, fragment_path: string) -> (Shader, bool) {
    vertex_shader, v_ok := compile_shader(vertex_path, gl.VERTEX_SHADER)
    if !v_ok {
        fmt.eprintln("Load shader error")
        return Shader{0}, false
    }
    fragment_shader, f_ok := compile_shader(fragment_path, gl.FRAGMENT_SHADER)
    if !f_ok {
        fmt.eprintln("Load shader error")
        return Shader{0}, false
    }
    s: Shader
    s.id = gl.CreateProgram()
    gl.AttachShader(s.id, vertex_shader)
    gl.AttachShader(s.id, fragment_shader)
    gl.LinkProgram(s.id)
    if !check_status(s.id, gl.PROGRAM) {
        fmt.eprintln("Load shader error")
        return Shader{0}, false
    }
    return s, true
}



