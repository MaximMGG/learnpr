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
    gl.DeleteShader(vertex_shader)
    gl.DeleteShader(fragment_shader)
    if !check_status(s.id, gl.PROGRAM) {
        fmt.eprintln("Load shader error")
        return Shader{0}, false
    }
    return s, true
}

delete :: proc(s: Shader) {
    gl.DeleteProgram(s.id)
}

use :: proc(s: Shader) {
    gl.UseProgram(s.id)
}

@(private)
get_uniform_location :: proc(s: Shader, name: string) -> i32 {
    location := gl.GetUniformLocation(s.id, cstring(raw_data(name)))
    if location == -1 {
        fmt.eprintln("Can't find uniform:", name)
    }
    return location
}


set_bool :: proc(s: Shader, name: string, val: bool) {
    loc := get_uniform_location(s, name)
    gl.Uniform1i(loc, i32(val))
}

set_int :: proc(s: Shader, name: string, val: i32) {
    loc := get_uniform_location(s, name)
    gl.Uniform1i(loc, val)
}

set_f32 :: proc(s: Shader, name: string, val: f32) {
    loc := get_uniform_location(s, name)
    gl.Uniform1f(loc, val)
}

set_vec2 :: proc{
    set_vec2_vec,
    set_vec2_value
}

set_vec2_vec :: proc(s: Shader, name: string, val: la.Vector2f32) {
    loc := get_uniform_location(s, name)
    val := val
    gl.Uniform2fv(loc, 1, &val[0])
}

set_vec2_value :: proc(s: Shader, name: string, v1, v2: f32) {
    loc := get_uniform_location(s, name)
    gl.Uniform2f(loc, v1, v2)
}


set_vec3 :: proc{
    set_vec3_vec,
    set_vec3_val
}

set_vec3_vec :: proc(s: Shader, name: string, val: la.Vector3f32) {
    loc := get_uniform_location(s, name)
    val := val
    gl.Uniform3fv(loc, 1, &val[0])
}

set_vec3_val :: proc(s: Shader, name: string, v1, v2, v3: f32) {
    loc := get_uniform_location(s, name)
    gl.Uniform3f(loc, v1, v2, v3)
}

set_vec4 :: proc{
    set_vec4_vec,
    set_vec4_val
}

set_vec4_vec :: proc(s: Shader, name: string, val: la.Vector4f32) {
    loc := get_uniform_location(s, name)
    val := val
    gl.Uniform4fv(loc, 1, &val[0])
}

set_vec4_val :: proc(s: Shader, name: string, v1, v2, v3, v4: f32) {
    loc := get_uniform_location(s, name)
    gl.Uniform4f(loc, v1, v2, v3, v4)
}

set_mat3 :: proc(s: Shader, name: string, m: la.Matrix3f32) {
    loc := get_uniform_location(s, name)
    m := m
    gl.UniformMatrix3fv(loc, 1, false, &m[0][0])
}

set_mat4 :: proc(s: Shader, name: string, m: la.Matrix4f32) {
    loc := get_uniform_location(s, name)
    m := m
    gl.UniformMatrix4fv(loc, 1, false, &m[0][0])
}



