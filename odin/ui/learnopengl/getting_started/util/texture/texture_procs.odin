package texture


import stb "vendor:stb/image"
import gl "vendor:OpenGL"
import "core:strings"
import "core:fmt"

Texture :: struct {
    id: u32
}


load_png :: proc(path: string) -> (Texture, bool) {
    t: u32
    gl.GenTextures(1, &t)
    gl.BindTexture(gl.TEXTURE_2D, t)
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.REPEAT)
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT)

    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR)
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)

    width, height, nr_channels: i32
    stb.set_flip_vertically_on_load(1)
    data := stb.load(cstring(raw_data(path)), &width, &height, &nr_channels, 0)
    if data == nil {
        fmt.eprintln("Stb image error, can't load this file:", path)
        return Texture{0}, false
    } else {
        gl.TexImage2D(gl.TEXTURE_2D, 0, gl.RGB, width, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, data)
        gl.GenerateMipmap(gl.TEXTURE_2D)
    }
    stb.image_free(data)
    return Texture{t}, true
}

load_jpg :: proc(path: string) -> (Texture, bool) {
    t: u32
    gl.GenTextures(1, &t)
    gl.BindTexture(gl.TEXTURE_2D, t)
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.REPEAT)
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT)

    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR)
    gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)

    width, height, nr_channels: i32
    stb.set_flip_vertically_on_load(1)
    data := stb.load(cstring(raw_data(path)), &width, &height, &nr_channels, 0)
    if data == nil {
        fmt.eprintln("Stb image error, can't load this file:", path)
        return Texture{0}, false
    } else {
        gl.TexImage2D(gl.TEXTURE_2D, 0, gl.RGB, width, height, 0, gl.RGB, gl.UNSIGNED_BYTE, data)
        gl.GenerateMipmap(gl.TEXTURE_2D)
    }
    stb.image_free(data)
    return Texture{t}, true
}

load :: proc(path: string) -> (Texture, bool) {
    if strings.index(path, "png") != -1 {
        return load_png(path)
    }
    if strings.index(path, "jpg") != -1 {
        return load_jpg(path)
    }
    fmt.eprintln("Doesn't work with this file format yet:", path)
    return Texture{0}, false
}

delete :: proc(t: Texture) {
    t := t
    gl.DeleteTextures(1, &t.id)
}

activate :: proc(index: u32) {
    gl.ActiveTexture(gl.TEXTURE0 + index)
}

bind_2d :: proc(t: Texture) {
    gl.BindTexture(gl.TEXTURE_2D, t.id)
}

