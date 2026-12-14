#include <build.h>

void build(Args *args) {
  Exe *e = exeCreate("f_test");
  exeSetSrc(e, EXE_FILE, "main.c");
  exeAddSysLibrary(e, "cext");
  exeCompile(e);
  if (argsExist(args, "run")) {
    buildScript("clear");
    exeRun(e);
  }
  if (argsExist(args, "hot")) {
      buildScript("clear");
      buildScript("ls main.c | entr cbuild run");
  }
  exeDestroy(e);
}
