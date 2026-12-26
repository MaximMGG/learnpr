package coordinate_system

import "vendor:glfw"
import gl "vendor:OpenGL"
import "core:fmt"
import la "core:math/linalg"
import "../util/shader"


WIDTH :: 1280
HEIGHT :: 720


framebuffer_callback :: proc "c" (window: glfw.WindowHandle, width, height: i32) {
    gl.Viewport(0, 0, width, height)
}


main :: proc() {
    glfw.Init()
    defer glfw.Terminate()
    glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
    glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
    glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

    window := glfw.CreateWindow(WIDTH, HEIGHT, "Coordinate system", nil, nil) 
    if window == nil {
        fmt.eprintln("glfwCreateWindow error")
        return
    }
    defer glfw.DestroyWindow(window)
    glfw.MakeContextCurrent(window)
    glfw.SetFramebufferSizeCallback(window, framebuffer_callback)

    gl.load_up_to(3, 3, 
 proc(p: rawptr, name: cstring) {
     (^rawptr)(p)^ = glfw.GetProcAddress(name)
	//(^rawptr)(p)^ = GetProcAddress(name)
})
    gl.Enable(gl.DEPTH_TEST)

    s, s_ok := shader.load("vertex.glsl", "fragment.glsl")
    if !s_ok {
        fmt.eprintln("Load shader error, teminate")
        return
    }
    defer shader.delete(s)
    vertices := [?]f32 {
        -0.5, -0.5, -0.5,  0.0, 0.0,
         0.5, -0.5, -0.5,  1.0, 0.0,
         0.5,  0.5, -0.5,  1.0, 1.0,
         0.5,  0.5, -0.5,  1.0, 1.0,
        -0.5,  0.5, -0.5,  0.0, 1.0,
        -0.5, -0.5, -0.5,  0.0, 0.0,

        -0.5, -0.5,  0.5,  0.0, 0.0,
         0.5, -0.5,  0.5,  1.0, 0.0,
         0.5,  0.5,  0.5,  1.0, 1.0,
         0.5,  0.5,  0.5,  1.0, 1.0,
        -0.5,  0.5,  0.5,  0.0, 1.0,
        -0.5, -0.5,  0.5,  0.0, 0.0,

        -0.5,  0.5,  0.5,  1.0, 0.0,
        -0.5,  0.5, -0.5,  1.0, 1.0,
        -0.5, -0.5, -0.5,  0.0, 1.0,
        -0.5, -0.5, -0.5,  0.0, 1.0,
        -0.5, -0.5,  0.5,  0.0, 0.0,
        -0.5,  0.5,  0.5,  1.0, 0.0,

         0.5,  0.5,  0.5,  1.0, 0.0,
         0.5,  0.5, -0.5,  1.0, 1.0,
         0.5, -0.5, -0.5,  0.0, 1.0,
         0.5, -0.5, -0.5,  0.0, 1.0,
         0.5, -0.5,  0.5,  0.0, 0.0,
         0.5,  0.5,  0.5,  1.0, 0.0,

        -0.5, -0.5, -0.5,  0.0, 1.0,
         0.5, -0.5, -0.5,  1.0, 1.0,
         0.5, -0.5,  0.5,  1.0, 0.0,
         0.5, -0.5,  0.5,  1.0, 0.0,
        -0.5, -0.5,  0.5,  0.0, 0.0,
        -0.5, -0.5, -0.5,  0.0, 1.0,

        -0.5,  0.5, -0.5,  0.0, 1.0,
         0.5,  0.5, -0.5,  1.0, 1.0,
         0.5,  0.5,  0.5,  1.0, 0.0,
         0.5,  0.5,  0.5,  1.0, 0.0,
        -0.5,  0.5,  0.5,  0.0, 0.0,
        -0.5,  0.5, -0.5,  0.0, 1.0
    }

    cube_positions := [?]la.Vector3f32 {
        la.Vector3f32{ 0.0,  0.0,  0.0},
        la.Vector3f32{ 2.0,  5.0, -15.0},
        la.Vector3f32{-1.5, -2.2, -2.5},
        la.Vector3f32{-3.8, -2.0, -12.3},
        la.Vector3f32{ 2.4, -0.4, -3.5},
        la.Vector3f32{-1.7,  3.0, -7.5},
        la.Vector3f32{ 1.3, -2.0, -2.5},
        la.Vector3f32{ 1.5,  2.0, -2.5},
        la.Vector3f32{ 1.5,  0.2, -1.5},
        la.Vector3f32{-1.3,  1.0, -1.5}
    }

    VBO, VAO: u32
    gl.GenVertexArrays(1, &VAO)
    gl.GenBuffers(1, &VBO)

    gl.BindVertexArray(VAO)

    gl.BindBuffer(gl.ARRAY_BUFFER, VBO)
    gl.BufferData(gl.ARRAY_BUFFER, size_of(vertices), &vertices[0], gl.STATIC_DRAW)

    gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 5 * size_of(f32), uintptr(0))
    gl.EnableVertexAttribArray(0)

    gl.VertexAttribPointer(1, 2, gl.FLOAT, gl.FALSE, 5 * size_of(f32), uintptr(3 * size_of(f32)))
    gl.EnableVertexAttribArray(1)
    





}
