package color

import gl "vendor:OpenGL"
import "vendor:glfw"
import "core:fmt"
import la "core:math/linalg"
import "base:runtime"
import "../../getting_started/util/camera"
import "../../getting_started/util/shader"

WIDTH :: 1280
HEIGHT :: 720
cam: ^camera.Camera
lastX: f32 = f32(WIDTH) / 2.0
lastY: f32 = f32(HEIGHT) / 2.0
first_mouse: bool = true

delta_time: f32 = 0
last_frame: f32 = 0

light_pos: la.Vector3f32 = {1.2, 1.0, 2.0}

framebuffer_callback :: proc "c" (window: glfw.WindowHandle, width, height: i32) {
  gl.Viewport(0, 0, width, height)
}

mouse_callback :: proc "c" (window: glfw.WindowHandle, xpos, ypos: f64) {
  context = runtime.default_context()

}

scroll_callback :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
  context = runtime.default_context()

}

process_input :: proc(window: glfw.WindowHandle) {
  if glfw.GetKey(window, glfw.KEY_ESCAPE) == glfw.PRESS {
    glfw.SetWindowShouldClose(window, true)
  }
  if glfw.GetKey(window, glfw.KEY_W) == glfw.PRESS {
  }
  if glfw.GetKey(window, glfw.KEY_S) == glfw.PRESS {
  }
  if glfw.GetKey(window, glfw.KEY_A) == glfw.PRESS {
  }
  if glfw.GetKey(window, glfw.KEY_D) == glfw.PRESS {
  }
}


main :: proc() {
  _cam := camera.init(la.Vector3f32{0.0, 0.0, 3.0})
  cam = &_cam

  glfw.Init()
  defer glfw.Terminate()
  glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
  glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
  glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

  window := glfw.CreateWindow(WIDTH, HEIGHT, "Light experiments", nil, nil)
  if window == nil {
    fmt.eprintln("glfwCreateWindow error: Terminate")
    return
  }
  defer glfw.DestroyWindow(window)

  glfw.MakeContextCurrent(window)
  glfw.SetFramebufferSizeCallback(window, framebuffer_callback)
  glfw.SetCursorPosCallback(window, mouse_callback)
  glfw.SetScrollCallback(window, scroll_callback)

  glfw.SetInputMode(window, glfw.CURSOR, glfw.CURSOR_DISABLED)

  gl.load_up_to(3, 3, proc(p: rawptr, name: cstring) {
    (^rawptr)(p)^ = glfw.GetProcAddress(name)
  })
  
  gl.Enable(gl.DEPTH_TEST)

  light_shader, light_shader_ok := shader.load("vertex_color.glsl", "fragment_color.glsl")
  if !light_shader_ok {
    fmt.eprintln("Load color shader error, terminate")
    return
  }
  defer shader.delete(light_shader)

  cube_shader, cube_shader_ok := shader.load("vertex_cube.glsl", "fragment_cube.glsl")
  if !cube_shader_ok {
    fmt.eprintln("Load cube shader error, terminate")
    return
  }
  defer shader.delete(cube_shader)

  vertices := [?]f32 {
        -0.5, -0.5, -0.5, 
         0.5, -0.5, -0.5,  
         0.5,  0.5, -0.5,  
         0.5,  0.5, -0.5,  
        -0.5,  0.5, -0.5, 
        -0.5, -0.5, -0.5, 

        -0.5, -0.5,  0.5, 
         0.5, -0.5,  0.5,  
         0.5,  0.5,  0.5,  
         0.5,  0.5,  0.5,  
        -0.5,  0.5,  0.5, 
        -0.5, -0.5,  0.5, 

        -0.5,  0.5,  0.5, 
        -0.5,  0.5, -0.5, 
        -0.5, -0.5, -0.5, 
        -0.5, -0.5, -0.5, 
        -0.5, -0.5,  0.5, 
        -0.5,  0.5,  0.5, 

         0.5,  0.5,  0.5,  
         0.5,  0.5, -0.5,  
         0.5, -0.5, -0.5,  
         0.5, -0.5, -0.5,  
         0.5, -0.5,  0.5,  
         0.5,  0.5,  0.5,  

        -0.5, -0.5, -0.5, 
         0.5, -0.5, -0.5,  
         0.5, -0.5,  0.5,  
         0.5, -0.5,  0.5,  
        -0.5, -0.5,  0.5, 
        -0.5, -0.5, -0.5, 

        -0.5,  0.5, -0.5, 
         0.5,  0.5, -0.5,  
         0.5,  0.5,  0.5,  
         0.5,  0.5,  0.5,  
        -0.5,  0.5,  0.5, 
        -0.5,  0.5, -0.5,
  }

  VBO, cubeVAO: u32

  gl.GenVertexArrays(1, &cubeVAO)
  gl.GenBuffers(1, &VBO)
  defer {
    gl.DeleteVertexArrays(1, &cubeVAO)
    gl.DeleteBuffers(1, &VBO)
  }

  gl.BindVertexArray(cubeVAO)
  gl.BindBuffer(gl.ARRAY_BUFFER, VBO)
  gl.BufferData(gl.ARRAY_BUFFER, size_of(vertices), &vertices[0], gl.STATIC_DRAW)

  gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 3 * size_of(f32), uintptr(0))
  gl.EnableVertexAttribArray(0)

  lightVAO: u32
  gl.GenVertexArrays(1, &lightVAO)
  defer gl.DeleteVertexArrays(1, &lightVAO)
  gl.BindVertexArray(lightVAO)
  gl.BindBuffer(gl.ARRAY_BUFFER, VBO)

  gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 3 * size_of(f32), uintptr(0))
  gl.EnableVertexAttribArray(0)



  for !glfw.WindowShouldClose(window) {
    current_frame := f32(glfw.GetTime())
    delta_time = current_frame - last_frame
    last_frame = current_frame

    process_input(window)

    gl.ClearColor(0.1, 0.1, 0.1, 1.0)
    gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)




    glfw.SwapBuffers(window)
    glfw.PollEvents()
  }





}
