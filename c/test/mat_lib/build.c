#include <build.h>

void build(Args *args) {
  Exe *e = exeCreate("mat");
  exeSetSrc(e, EXE_FILE, "playground.c");
  exeAddSysLibrary(e, "cext");
  exeSetOptimization(e, "-g");
  exeCompile(e);
  if (argsExist(args, "run")) {
    exeRun(e);
  }
  exeDestroy(e);
}
