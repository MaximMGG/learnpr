#include <cstdext/core.h>
#include <cstdext/io/histo.h>
#include <stdio.h>

#define COUNT 1000000

i32 main() {
  rnd_set_state(time(null), 32);

  f32 buffer[COUNT] = {0};
  f32 mean = 0.0f;
  f32 min = 0.5f, max = 0.5f;
  for(i32 i = 0; i < COUNT; i++) {
    buffer[i] = rnd_f32();

    mean += buffer[i];

    if (buffer[i] < min) min = buffer[i];
    if (buffer[i] > max) max = buffer[i];
  }

  mean /= COUNT;

  histo_view_f32(buffer, COUNT, 48, 16);

  printf("range: [%f, %f], - mean: %.3f\n", min, max, mean);
}
