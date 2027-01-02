package materials


import gl "vendor:OpenGL"
import "vendor:glfw"
import "core:fmt"
import la "core:math/linalg"
import "core:math"
import "base:runtime"
import "../../getting_started/util/camera"
import "../../getting_started/util/shader"


WIDTH :: 1280
HEIGHT :: 720
cam: ^camera.Camera
first_mouse: bool = true
delta_time: f32 = 0
last_frame: f32 = 0
lastX: f32 = f32(WIDTH) / 2.0
lastY: f32 = f32(HEIGHT) / 2.0
light_position: la.Vector3f32 = {1.2, 1.0, 2.0}

framebuffer_callback :: proc "c" (window: glfw.WindowHandle, width, height: i32) {
    gl.Viewport(0, 0, width, height)
}

mouse_callback :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
    context = runtime.default_context()
    x := f32(xoffset)
    y := f32(yoffset)

    if first_mouse {
        lastX = x
        lastY = y
        first_mouse = false
    }

    xoff := x - lastX
    yoff := lastY - y
    lastX = x
    lastY = y
    camera.process_mouse_movement(cam, xoff, yoff)
}

scroll_callback :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
    context = runtime.default_context()
    camera.process_mouse_scroll(cam, f32(yoffset))
}
process_input :: proc(window: glfw.WindowHandle) {
    if glfw.GetKey(window, glfw.KEY_ESCAPE) == glfw.PRESS {
        glfw.SetWindowShouldClose(window, true)
    }
    if glfw.GetKey(window, glfw.KEY_W) == glfw.PRESS {
        camera.process_keyboard(cam, .FORWARD, delta_time)
    }
    if glfw.GetKey(window, glfw.KEY_S) == glfw.PRESS {
        camera.process_keyboard(cam, .BACKWARD, delta_time)
    }
    if glfw.GetKey(window, glfw.KEY_A) == glfw.PRESS {
        camera.process_keyboard(cam, .LEFT, delta_time)
    }
    if glfw.GetKey(window, glfw.KEY_D) == glfw.PRESS {
        camera.process_keyboard(cam, .RIGHT, delta_time)
    }
}

main :: proc() {
    _cam := camera.init({0.0, 0.0, 3.0})
    cam = &_cam
    defer cam = nil

    glfw.Init()
    defer glfw.Terminate()
    glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
    glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
    glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

    window := glfw.CreateWindow(WIDTH, HEIGHT, "Materials experiments", nil, nil)
    if window == nil {
        fmt.eprintln("glfwCreateWindow error, terminate")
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

    vertices := [?]f32 {
        -0.5, -0.5, -0.5,  0.0,  0.0, -1.0,
        0.5, -0.5, -0.5,  0.0,  0.0, -1.0, 
        0.5,  0.5, -0.5,  0.0,  0.0, -1.0, 
        0.5,  0.5, -0.5,  0.0,  0.0, -1.0, 
        -0.5,  0.5, -0.5,  0.0,  0.0, -1.0, 
        -0.5, -0.5, -0.5,  0.0,  0.0, -1.0, 

        -0.5, -0.5,  0.5,  0.0,  0.0, 1.0,
        0.5, -0.5,  0.5,  0.0,  0.0, 1.0,
        0.5,  0.5,  0.5,  0.0,  0.0, 1.0,
        0.5,  0.5,  0.5,  0.0,  0.0, 1.0,
        -0.5,  0.5,  0.5,  0.0,  0.0, 1.0,
        -0.5, -0.5,  0.5,  0.0,  0.0, 1.0,

        -0.5,  0.5,  0.5, -1.0,  0.0,  0.0,
        -0.5,  0.5, -0.5, -1.0,  0.0,  0.0,
        -0.5, -0.5, -0.5, -1.0,  0.0,  0.0,
        -0.5, -0.5, -0.5, -1.0,  0.0,  0.0,
        -0.5, -0.5,  0.5, -1.0,  0.0,  0.0,
        -0.5,  0.5,  0.5, -1.0,  0.0,  0.0,

        0.5,  0.5,  0.5,  1.0,  0.0,  0.0,
        0.5,  0.5, -0.5,  1.0,  0.0,  0.0,
        0.5, -0.5, -0.5,  1.0,  0.0,  0.0,
        0.5, -0.5, -0.5,  1.0,  0.0,  0.0,
        0.5, -0.5,  0.5,  1.0,  0.0,  0.0,
        0.5,  0.5,  0.5,  1.0,  0.0,  0.0,

        -0.5, -0.5, -0.5,  0.0, -1.0,  0.0,
        0.5, -0.5, -0.5,  0.0, -1.0,  0.0,
        0.5, -0.5,  0.5,  0.0, -1.0,  0.0,
        0.5, -0.5,  0.5,  0.0, -1.0,  0.0,
        -0.5, -0.5,  0.5,  0.0, -1.0,  0.0,
        -0.5, -0.5, -0.5,  0.0, -1.0,  0.0,

        -0.5,  0.5, -0.5,  0.0,  1.0,  0.0,
        0.5,  0.5, -0.5,  0.0,  1.0,  0.0,
        0.5,  0.5,  0.5,  0.0,  1.0,  0.0,
        0.5,  0.5,  0.5,  0.0,  1.0,  0.0,
        -0.5,  0.5,  0.5,  0.0,  1.0,  0.0,
        -0.5,  0.5, -0.5,  0.0,  1.0,  0.0
    }

    cube_shader, cube_shader_ok := shader.load("cube_vertex.glsl", "cube_fragment.glsl")
    if !cube_shader_ok {
        fmt.eprintln("Load cube shader error, terminate")
        return
    }
    defer shader.delete(cube_shader)
    light_shader, light_shader_ok := shader.load("light_vertex.glsl", "light_fragment.glsl")
    if !light_shader_ok {
        fmt.eprintln("Load light shader error, terminate")
        return
    }
    defer shader.delete(light_shader)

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

    gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 6 * size_of(f32), uintptr(0))
    gl.EnableVertexAttribArray(0)
    gl.VertexAttribPointer(1, 3, gl.FLOAT, gl.FALSE, 6 * size_of(f32), uintptr(3 * size_of(f32)))
    gl.EnableVertexAttribArray(1)

    lightVAO: u32
    gl.GenVertexArrays(1, &lightVAO)
    defer gl.DeleteVertexArrays(1, &lightVAO)
    gl.BindVertexArray(lightVAO)
    gl.BindBuffer(gl.ARRAY_BUFFER, VBO)

    gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 6 * size_of(f32), uintptr(0))
    gl.EnableVertexAttribArray(0)


    for !glfw.WindowShouldClose(window) {
        current_frame := f32(glfw.GetTime())
        delta_time = current_frame - last_frame
        last_frame = current_frame

        process_input(window)

        gl.ClearColor(0.1, 0.1, 0.1, 1.0)
        gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)

        shader.use(cube_shader)

        shader.set_vec3(cube_shader, "light.position", light_position)
        shader.set_vec3(cube_shader, "viewPos", cam.position)

        light_color: la.Vector3f32
        light_color.x = f32(math.sin(glfw.GetTime() * 2.0))
        light_color.y = f32(math.sin(glfw.GetTime() * 0.7))
        light_color.z = f32(math.sin(glfw.GetTime() * 1.3))
        diffuse_color: la.Vector3f32 = light_color * la.Vector3f32(0.5)
        ambient_color: la.Vector3f32 = diffuse_color * la.Vector3f32(0.2)
        shader.set_vec3(cube_shader, "light.ambient", ambient_color)
        shader.set_vec3(cube_shader, "light.diffuse", diffuse_color)
        shader.set_vec3(cube_shader, "light.specular", {1.0, 1.0, 1.0})


        shader.set_vec3(cube_shader, "material.ambient", {1.0, 0.5, 0.31})
        shader.set_vec3(cube_shader, "material.diffuse", {1.0, 0.5, 0.31})
        shader.set_vec3(cube_shader, "material.specular", {0.5, 0.5, 0.5})
        shader.set_f32(cube_shader, "material.shininess", 32.0)


        projection := la.Matrix4f32(1.0)
        projection *= la.matrix4_perspective_f32(f32(cam.zoom), f32(WIDTH) / f32(HEIGHT), 0.1, 100.0)
        view := la.Matrix4f32(1.0)
        view *= camera.get_view_mat(cam)
        model := la.Matrix4f32(1.0)

        shader.set_mat4(cube_shader, "projection", projection)
        shader.set_mat4(cube_shader, "view", view)
        shader.set_mat4(cube_shader, "model", model)
        
        gl.BindVertexArray(cubeVAO)
        gl.DrawArrays(gl.TRIANGLES, 0, 36)

        shader.use(light_shader)
        shader.set_mat4(light_shader, "projection", projection)
        shader.set_mat4(light_shader, "view", view)

        model *= la.matrix4_translate_f32(light_position)
        model *= la.matrix4_scale_f32((0.2))
        shader.set_mat4(cube_shader, "model", model)

        gl.BindVertexArray(lightVAO)
        gl.DrawArrays(gl.TRIANGLES, 0, 36)

        glfw.SwapBuffers(window)
        glfw.PollEvents()
    }
}
