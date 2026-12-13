#include <build.h>

void build(Args *args) {
  Exe *e = exeCreate("rnd");
  exeSetSrc(e, EXE_FILE, "rng_image.c");
  exeAddSysLibrary(e, "cext");
  exeSetOptimization(e, "-g");
  exeCompile(e);
  if (argsExist(args, "run")) {
    exeRun(e);
  }
  exeDestroy(e);
}
