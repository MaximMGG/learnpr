#include "shader.h"
#include <glad/glad.h>
#include <cstdext/io/reader.h>
#include <cstdext/io/logger.h>


static bool shaderCheckCompileErrors(u32 element, u32 type) {
    switch(type) {
        case GL_VERTEX_SHADER: {
            i32 status;
            glGetShaderiv(element, GL_COMPILE_STATUS, &status);
            if (status == GL_FALSE) {
                byte err_msg[512] = {0};
                glGetShaderInfoLog(element, 512, null, err_msg);
                LOG(ERROR, "Compile vertex shader error: %s", err_msg);
                return false;
            }
        } break;
        case GL_FRAGMENT_SHADER: {
            i32 status;
            glGetShaderiv(element, GL_COMPILE_STATUS, &status);
            if (status == GL_FALSE) {
                byte err_msg[512] = {0};
                glGetShaderInfoLog(element, 512, null, err_msg);
                LOG(ERROR, "Compile fragment shader error: %s", err_msg);
                return false;
            }
        } break;
        case 0: {
            i32 status;
            glGetProgramiv(element, GL_LINK_STATUS, &status);
            if (status == GL_FALSE) {
                byte err_msg[512] = {0};
                glGetProgramInfoLog(element, 512, null, err_msg);
                LOG(ERROR, "Link program error: %s", err_msg);
                return false;
            }
        } break;
    }
    return true;
}


Shader *shaderLoad(str vertex_path, str fragment_path) {
    Shader *s = make(Shader);

    str vertex_source = readEntireFile(vertex_path);
    if (vertex_source == null) {
        LOG(ERROR, "readEntireFile: %s error", vertex_path);
        DEALLOC(s);
        return null;
    }
    str fragment_source = readEntireFile(fragment_path);
    if (fragment_source == null) {
        LOG(ERROR, "readEntireFile: %s error", fragment_path);
        DEALLOC(s);
        return null;
    }

    u32 vertex_shader = glCreateShader(GL_VERTEX_SHADER);
    glShaderSource(vertex_shader, 1, (const char **)&vertex_source, null);
    glCompileShader(vertex_shader);
    if (shaderCheckCompileErrors(vertex_shader, GL_VERTEX_SHADER)) {
        DEALLOC(s);
        glDeleteShader(vertex_shader);
        return null;
    }
    u32 fragment_shader = glCreateShader(GL_FRAGMENT_SHADER);
    glShaderSource(fragment_shader, 1, (const i8 **)&fragment_source, null);
    glCompileShader(fragment_shader);
    if (shaderCheckCompileErrors(fragment_shader, GL_FRAGMENT_SHADER)) {
        DEALLOC(s);
        glDeleteShader(vertex_shader);
        glDeleteShader(fragment_shader);
        return null;
    }
    s->id = glCreateProgram();
    glAttachShader(s->id, vertex_shader);
    glAttachShader(s->id, fragment_shader);
    glLinkProgram(s->id);
    glDeleteShader(vertex_shader);
    glDeleteShader(fragment_shader);
    if (shaderCheckCompileErrors(s->id, 0)) {
        glDeleteProgram(s->id);
        DEALLOC(s);
        return null;
    }
    return s;
}
void shaderDestroy(Shader *s) {
    glDeleteProgram(s->id);
    DEALLOC(s);
}

void shaderUse(Shader *s) {
    glUseProgram(s->id);
}

static i32 shaderGetUniformLocation(Shader *s, str name) {
    i32 loc = glGetUniformLocation(s->id, name);
    if (loc == -1) {
        LOG(ERROR, "Can't find uniform: %s", name);
        return -1;
    }
    return loc;
}

void shaderSetBool(Shader *s, str name, bool val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform1i(loc, val);
    }
}

void shaderSetInt(Shader *s, str name, i32 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform1i(loc, val);
    }
}

void shaderSetF32(Shader *s, str name, f32 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform1f(loc, val);
    }
}

void shaderSetVec2(Shader *s, str name, vec2 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform2fv(loc, 1, val);
    }
}

void shaderSetVec2Val(Shader *s, str name, f32 v1, f32 v2) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform2f(loc, v1, v2);
    }
}

void shaderSetVec3(Shader *s, str name, vec3 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform3fv(loc, 1, val);
    }
}
void shaderSetVec3Val(Shader *s, str name, f32 v1, f32 v2, f32 v3) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform3f(loc, v1, v2, v3);
    }
}

void shaderSetVec4(Shader *s, str name, vec4 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform4fv(loc, 1, val);
    }
}
void shaderSetVec4Val(Shader *s, str name, f32 v1, f32 v2, f32 v3, f32 v4) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniform4f(loc, v1, v2, v3, v4);
    }
}
void shaderSetMat2(Shader *s, str name, mat2 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniformMatrix2fv(loc, 1, GL_FALSE, &val[0][0]);
    }
} 
void shaderSetMat3(Shader *s, str name, mat3 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniformMatrix3fv(loc, 1, GL_FALSE, &val[0][0]);
    }
} 
void shaderSetMat4(Shader *s, str name, mat4 val) {
    i32 loc = shaderGetUniformLocation(s, name);
    if (loc != -1) {
        glUniformMatrix4fv(loc, 1, GL_FALSE, &val[0][0]);
    }
}    
