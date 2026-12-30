package colors


import gl "vendor:OpenGL"
import "vendor:glfw"
import "core:fmt"


WIDTH :: 1280
HEIGHT :: 720

main :: proc() {

    glfw.Init()
    defer glfw.Terminate()


    window := glfw.CreateWindow(WIDTH, HEIGHT, "Color window", nil, nil)
    if window == nil {
        fmt.eprintln("glfwCreateWindow error: Terminate")
        return
    }
    defer glfw.DestroyWindow(window)

}
