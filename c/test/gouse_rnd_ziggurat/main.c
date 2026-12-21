#include <cstdext/core.h>
#include <cstdext/io/histo.h>
#include <math.h>
#include <stdio.h>



#define COUNT 1000000

i32 main() {
  rnd_set_state(time(null), 10);

  f32 buffer[COUNT] = {0};
  for(u32 i = 0; i < COUNT; i++) {
    buffer[i] = rnd_f32_norm(12);
  }

  f64 mean = 0;
  f64 x_min, x_max = buffer[0];
  for(u32 i = 0; i < COUNT; i++) {
    mean += buffer[i];
    if (buffer[i] > x_max) x_max = buffer[i];
    if (buffer[i] < x_min) x_min = buffer[i];

  }
  mean /= COUNT;

  f64 var = 0.0;
  for(i32 i = 0; i < COUNT; i++) {
    f64 dev = (buffer[i] - mean);
    var += dev * dev;
  }

  var /= COUNT;
  f64 std = sqrtf(var);
  histo_view_f32(buffer, COUNT, 56, 24);
  printf("Range [%.1lf %.1lf] | mean: %.3lf | std: %.3lf\n", x_min, x_max, mean, std);

  return 0;
}
