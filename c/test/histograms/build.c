#include <build.h>

void build(Args *args) {
  Exe *e = exeCreate("histo");
  exeSetSrc(e, EXE_FILE, "main.c");
  exeAddSysLibrary(e, "cext");
  exeAddSysLibrary(e, "m");
  exeCompile(e);
  if (argsExist(args, "run")) {
    exeRun(e);
  }
  if (argsExist(args, "hot")) {
    buildScript("ls main.c | entr -c cbuild run");
  }
  exeDestroy(e);
}
