#include <cstdext/core.h>
#include <cstdext/io/histo.h>
#include <stdio.h>

#define COUNT 1000000


f32 u_to_f(u32 u) {
  return u * 1.0f / F32(0xffffffff) + 1.0f;
}

f32 rng_f_new() {
  return u_to_f(rnd_u32());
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
  f32 f = u_to_f(u);
  printf(" ")

  printf("range: [%f, %f], - mean: %.3f\n", min, max, mean);
}
