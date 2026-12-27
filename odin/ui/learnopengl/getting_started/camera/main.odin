package camera


import gl "vendor:OpenGL"
import "vendor:glfw"
import "core:fmt"
import "../util/shader"
import tex "../util/texture"
//import "../util/camera"


WIDTH :: 1280
HEIGHT :: 720
//cam: camera.Camera



framebuffer_callback :: proc "c" (w: glfw.WindowHandle, width, height: i32) {
  gl.Viewport(0, 0, width, height)
}

main :: proc() {

  glfw.Init()
  defer glfw.Terminate()
  glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
  glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
  glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

  window := glfw.CreateWindow(WIDTH, HEIGHT, "Camera toing", nil, nil)
  if window == nil {
    fmt.eprintln("glfwCreateWindow return error")
    return
  }
  defer glfw.DestroyWindow(window)




}
