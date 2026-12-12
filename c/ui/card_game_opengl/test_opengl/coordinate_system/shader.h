#ifndef SHADER_H
#define SHADER_H
#include <cstdext/core.h>
#include <cglm/cglm.h>


typedef struct {
    u32 id;

} Shader;

Shader *shaderLoad(str vertex_path, str fragment_path);
void    shaderDestroy(Shader *s);
void    shaderUse(Shader *s);
void    shaderSetBool(Shader *s, str name, bool val);
void    shaderSetInt(Shader *s, str name, i32 val);
void    shaderSetF32(Shader *s, str name, f32 val);
void    shaderSetVec2(Shader *s, str name, vec2 val);
void    shaderSetVec2Val(Shader *s, str name, f32 v1, f32 v2);
void    shaderSetVec3(Shader *s, str name, vec3 val);
void    shaderSetVec3Val(Shader *s, str name, f32 v1, f32 v2, f32 v3);
void    shaderSetVec4(Shader *s, str name, vec4 val);
void    shaderSetVec4Val(Shader *s, str name, f32 v1, f32 v2, f32 v3, f32 v4);
void    shaderSetMat2(Shader *s, str name, mat2 val);
void    shaderSetMat3(Shader *s, str name, mat3 val);
void    shaderSetMat4(Shader *s, str name, mat4 val);




#endif //SHADER_H
