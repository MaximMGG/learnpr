#include <cstdext/core.h>
#include <cstdext/core/math.h>


i32 main() {
  Mat a = {2, 2, (f32[]){1, 2, 3, 4}};
  Mat b = {2, 2, (f32[]){4, 3, 2, 1}};
  Mat c = {2, 2, (f32[4]){0}};

  mat_print(c);
  mat_mul(a, b, &c);
  mat_print(c);

  return 0;
}
