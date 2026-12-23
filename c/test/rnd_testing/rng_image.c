#include <cstdext/core.h>
#include <cstdext/io/histo.h>
#include <stdio.h>
#include <math.h>

#define COUNT 1000000


f32 rng_f_new() {
  return (rnd_u32() >> 8) *  0x1.0p-24f;
}


i32 main() {
  rnd_set_state(time(null), 32);

  f32 buffer[COUNT] = {0};
  f64 mean = 0.0f;
  f32 min = 0.5f, max = 0.5f;
  for(i32 i = 0; i < COUNT; i++) {
    buffer[i] = rng_f_new();

    mean += buffer[i];

    if (buffer[i] < min) min = buffer[i];
    if (buffer[i] > max) max = buffer[i];
  }

  mean /= COUNT;

  f64 var = 0.0f;
  f64 kur = 0.0f;
  for(u32 i = 0; i < COUNT; i++) {
    f64 dev = (buffer[i] - mean);

    var += dev * dev;
  }

  var /= COUNT;
  f64 std = sqrtf(var);
  histo_view_f32(buffer, COUNT, 48, 16);
  printf("range [%.1f %.1f] | mean %.3lf | std: %.3lf\n", min, max, mean, std);

}
