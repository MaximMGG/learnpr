#include <build.h>

void build(Args *args) {
  Exe *e = exeCreate("rand_test");
  exeSetSrc(e, EXE_FILE, "rnd_image.c");
  exeAddSysLibrary(e, "cext");
  exeCompile(e);
  if (argsExist(args, "run")) {
    exeRun(e);
  } 
  if (argsExist(args, "hot")) {
    buildScript("ls rand_test.c | entr cbuild run");
  }
  exeDestroy(e);
}
