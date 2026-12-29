package camera_practise


import gl "vendor:OpenGL"
import "vendor:glfw"
import "core:fmt"
import "../util/shader"
import tex "../util/texture"
import "../util/camera"
import la "core:math/linalg"
import "base:runtime"


WIDTH :: 1280
HEIGHT :: 720
_cam: ^camera.Camera
lastX: f32 = f32(WIDTH) / 2.0
lastY: f32 = f32(HEIGHT) / 2.0
first_mouse := true

delta_time: f32
last_frame: f32

framebuffer_callback :: proc "c" (w: glfw.WindowHandle, width, height: i32) {
  gl.Viewport(0, 0, width, height)
}

mouse_callback :: proc "c" (w: glfw.WindowHandle, _xoffset, _yoffset: f64) {
  context = runtime.default_context()
  xpos := f32(_xoffset)
  ypos := f32(_yoffset)

  if first_mouse {
    lastX = xpos
    lastY = ypos
    first_mouse = false
  }

  xoffset: f32 = xpos - lastX
  yoffset: f32 = lastY - ypos

  lastX = xpos
  lastY = ypos
  camera.process_mouse_movement(_cam, xoffset, yoffset)
}

scroll_callback :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
  context = runtime.default_context()
  camera.process_mouse_scroll(_cam, f32(yoffset))
}

check_error :: proc() {
    status: u32 = gl.GetError()
    for status != 0 {
        fmt.eprintln("OpenGL Error:", gl.GetString(status))
    }
}

main :: proc() {
    cam := camera.init(camera.Vec3{0.0, 0.0, 3.0})
    _cam = &cam
    defer _cam = nil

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

    glfw.MakeContextCurrent(window)
    glfw.SetFramebufferSizeCallback(window, framebuffer_callback)
    glfw.SetCursorPosCallback(window, mouse_callback)
    glfw.SetScrollCallback(window, scroll_callback)

    glfw.SetInputMode(window, glfw.CURSOR, glfw.CURSOR_CAPTURED)

    gl.load_up_to(3, 3, proc(p: rawptr, name: cstring) {
        (^rawptr)(p)^ = glfw.GetProcAddress(name)
    })

    gl.Enable(gl.DEPTH_TEST)

    s, s_ok := shader.load("vertex.glsl", "fragment.glsl")
    if !s_ok {
        fmt.eprintln("Load shader error, Terminate")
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

    cube_positions := [?]camera.Vec3{
        camera.Vec3{ 0.0,  0.0,  0.0},
        camera.Vec3{ 2.0,  5.0, -15.0},
        camera.Vec3{-1.5, -2.2, -2.5},
        camera.Vec3{-3.8, -2.0, -12.3},
        camera.Vec3{ 2.4, -0.4, -3.5},
        camera.Vec3{-1.7,  3.0, -7.5},
        camera.Vec3{ 1.3, -2.0, -2.5},
        camera.Vec3{ 1.5,  2.0, -2.5},
        camera.Vec3{ 1.5,  0.2, -1.5},
        camera.Vec3{-1.3,  1.0, -1.5}
    }

    VBO, VAO: u32
    gl.GenVertexArrays(1, &VAO)
    gl.GenBuffers(1, &VBO)

    defer gl.DeleteBuffers(1, &VBO)
    defer gl.DeleteVertexArrays(1, &VAO)

    gl.BindVertexArray(VAO)
    gl.BindBuffer(gl.ARRAY_BUFFER, VBO)
    gl.BufferData(gl.ARRAY_BUFFER, size_of(vertices), &vertices[0], gl.STATIC_DRAW)

    gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 5 * size_of(f32), uintptr(0))
    gl.EnableVertexAttribArray(0)

    gl.VertexAttribPointer(1, 2, gl.FLOAT, gl.FALSE, 5 * size_of(f32), uintptr(3 * size_of(f32)))
    gl.EnableVertexAttribArray(1)
    check_error()

    t1, t1_ok := tex.load_jpg("container.jpg")
    if !t1_ok {
        fmt.eprintln("Load texture error, terminate")
        return
    }
    defer tex.delete(t1)
    t2, t2_ok := tex.load_png("awesomeface.png")
    if !t2_ok {
        fmt.eprintln("Load texture error, terminate")
        return
    }
    defer tex.delete(t2)

    shader.use(s)
    shader.set_int(s, "texture1", 0)
    shader.set_int(s, "texture2", 1)

    check_error()

    for !glfw.WindowShouldClose(window) {
        current_frame := f32(glfw.GetTime())
        delta_time = current_frame - last_frame
        last_frame = current_frame

        proces_input(window)

        gl.ClearColor(0.2, 0.3, 0.3, 1.0)
        gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)

        tex.activate(0)
        tex.bind_2d(t1)
        tex.activate(1)
        tex.bind_2d(t2)

        shader.use(s)

        projection := la.MATRIX4F32_IDENTITY
        projection *= la.matrix4_perspective_f32(f32(la.to_radians(45.0)), f32(WIDTH) / f32(HEIGHT), 0.1, 100.0)
        shader.set_mat4(s, "projection", projection)

        view := la.MATRIX4F32_IDENTITY
        view *= camera.get_view_mat(&cam)
        shader.set_mat4(s, "view", view)

        gl.BindVertexArray(VAO)
        for i in 0..<len(cube_positions) {
            model := camera.Mat4(1)
            model *= la.matrix4_translate_f32(cube_positions[i])
            angle := f32(glfw.GetTime()) * f32(i) * 20.0
            model *= la.matrix4_rotate_f32(la.to_radians(angle), camera.Vec3{1.0, 0.3, 0.5})
            shader.set_mat4(s, "model", model)
            gl.DrawArrays(gl.TRIANGLES, 0, 36)
        }

        glfw.SwapBuffers(window)
        glfw.PollEvents()
        check_error()
        fmt.eprintln("Zoom:", cam.zoom)
    }
}

proces_input :: proc(window: glfw.WindowHandle) {
  if glfw.GetKey(window, glfw.KEY_ESCAPE) == glfw.PRESS {
    glfw.SetWindowShouldClose(window, true)
  }

  if glfw.GetKey(window, glfw.KEY_W) == glfw.PRESS {
    camera.process_keyboard(_cam, .FORWARD, delta_time)
  }
  if glfw.GetKey(window, glfw.KEY_S) == glfw.PRESS {
    camera.process_keyboard(_cam, .BACKWARD, delta_time)
  }
  if glfw.GetKey(window, glfw.KEY_A) == glfw.PRESS {
    camera.process_keyboard(_cam, .LEFT, delta_time)
  }
  if glfw.GetKey(window, glfw.KEY_D) == glfw.PRESS {
    camera.process_keyboard(_cam, .RIGHT, delta_time)
  }
}
