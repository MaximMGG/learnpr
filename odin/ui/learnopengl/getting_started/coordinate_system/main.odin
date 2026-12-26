package coordinate_system

import "vendor:glfw"
import gl "vendor:OpenGL"
import "core:fmt"


WIDTH :: 1280
HEIGHT :: 720


framebuffer_callback :: proc "c" (window: glfw.WindowHandle, width, height: i32) {
    gl.Viewport(0, 0, width, height)
}


main :: proc() {
    glfw.Init()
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

    





}
