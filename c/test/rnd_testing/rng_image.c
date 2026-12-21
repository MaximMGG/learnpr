#include <cstdext/core.h>
#include <cstdext/io/histo.h>
#include <stdio.h>

#define COUNT 1000000



f32 rng_f_new() {
  return (rnd_u32() >> 8) *  0x1.0p-24f;
}


i32 main() {
  rnd_set_state(time(null), 32);

  f32 buffer[COUNT] = {0};
  f32 mean = 0.0f;
  f32 min = 0.5f, max = 0.5f;
  for(i32 i = 0; i < COUNT; i++) {
    buffer[i] = rng_f_new();

    mean += buffer[i];

    if (buffer[i] < min) min = buffer[i];
    if (buffer[i] > max) max = buffer[i];
  }

  mean /= COUNT;

  histo_view_f32(buffer, COUNT, 48, 16);
  u32 u = 0;

  for(u32 i = 0; i < 20; i++) {
    printf("%f\n", rng_f_new());
  }


}
