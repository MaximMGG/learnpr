#ifndef REMEXE_HELPER_H
#define REMEXE_HELPER_H

#include <sys/stat.h>
#include <string.h>



static inline int is_exe(unsigned char *path, int path_len) {
  char buf[1024] = {0};
  memcpy(buf, path, path_len);
  buf[path_len] = '\0';
  struct stat st;
  stat(buf, &st);
  if ((st.st_mode & S_IXUSR) != 0) return 1;
  return 0;
} 

#endif
