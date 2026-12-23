#include <build.h>

void build(Args *args) {
  Exe *e = exeCreate("rnd");
  exeSetSrc(e, EXE_FILE, "rng_image.c");
  exeAddSysLibrary(e, "cext");
  exeAddSysLibrary(e, "m");
  exeSetOptimization(e, "-g");
  exeCompile(e);
  if (argsExist(args, "run")) {
    exeRun(e);
  }
  if (argsExist(args, "hot")) {
    buildScript("ls rng_image.c | entr -c cbuild run");

  }
  exeDestroy(e);
}
