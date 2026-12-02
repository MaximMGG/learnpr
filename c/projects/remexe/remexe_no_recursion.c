#include <cstdext/core.h>
#include <cstdext/container/queue.h>
#include <cstdext/io/writer.h>
#include <sys/stat.h>
#include <dirent.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>


bool check_exclude(str path) {
  if (strstr(path, ".sh") != null) {
    return false;
  }
  return true;
}


void process(Writer *w, str path) {
  auto_free(Queue) *q = queueCreate(POINTER(str));
  queuePush(q, strCopy(path));

  while(true) {
    if (q->len == 0) break;

    auto_free(str) cur_path = queuePop(q);
    DIR *cur = opendir(cur_path);
    writerPrint(w, "Looking in dir: %s\n", cur_path);
    if (cur == null) {
      fprintf(stderr, "Dir: %s can't be opened\n", path);
      exit(1);
    }
    struct dirent *d;
    while((d = readdir(cur)) != null) {
      if (d->d_name[0] == '.') continue;
      if (d->d_type == DT_DIR) {
        str new_path = strCreateFmt("%s/%s", cur_path, d->d_name);
        queuePush(q, new_path);
        continue;
      } 
      if (d->d_type == DT_REG) {
        struct stat st;
        byte buf[512] = {0};
        sprintf(buf, "%s/%s", cur_path, d->d_name);
        stat(buf, &st);
        if ((st.st_mode & S_IXUSR) != 0) {
          if (check_exclude(buf)) {
            writerPrint(w, "Delete exe: %s\n", buf);
            remove(buf);
          }
          continue;
        }
      }
    }
    closedir(cur);
  }
}

i32 main() {
  auto_free(Writer) *w = writerCreate(STDIN_FILENO, null, 4096);
  process(w, ".");
  writerFlush(w);
  return 0;
}
