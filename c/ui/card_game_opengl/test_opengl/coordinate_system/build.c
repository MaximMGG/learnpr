#include <build.h>


void build(Args *args) {
    Exe *e = exeCreate("coord");
    exeSetSrc(e, EXE_FILE, "main.c");
    exeSetSrc(e, EXE_FILE, "shader.c");
    exeAddSysLibrary(e, "glfw");
    exeAddSysLibrary(e, "GL");
    exeAddSysLibrary(e, "glad");
    exeAddSysLibrary(e, "cext");
    exeCompile(e);
    if (argsExist(args, "run")) {
        exeRun(e);
    }
    exeDestroy(e);
}
