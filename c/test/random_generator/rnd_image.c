#include <cstdext/core.h>
#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>


#define RND_FUNC rnd_u32()
#define SAMPLE_COUNT (1 << 20)

#define WIDTH 960
#define HEIGHT 540
#define DEPTH 3

#define BUFFER_LEN WIDTH * HEIGHT * DEPTH


static u32 state = 1;

u32 rnd_u32() {
  return state *= 1235679;
}


i32 main() {
  i8 pixel_buffer[BUFFER_LEN] = {};

  // PPM

  f64 rand_max_inv = 1.0 / (0xffffffff + 1.0);
  for(i64 i = 0; i < SAMPLE_COUNT; i++) {
    u32 roll_a = RND_FUNC;
    u32 roll_b = RND_FUNC;

    i64 pixel_index = roll_a * rand_max_inv * WIDTH * HEIGHT;
    i8 *pixel = &pixel_buffer[pixel_index * DEPTH];

    f64 pixel_val = roll_b * rand_max_inv * 1.2 - 0.1;
    u32 pixel_col = pixel_val * (1 << 24);

    //memset(pixel, 255, 1);
    memcpy(pixel, &pixel_col, 3);
  }



  FILE *f = fopen("image.ppm", "wb");
  if (f == null) {
    fprintf(stderr, "Can't open file\n");
    return 1;
  }
  fprintf(f, "P6\n");
  fprintf(f, "%d %d\n", WIDTH, HEIGHT);
  fprintf(f, "255\n");

  u32 write_bytes = fwrite(pixel_buffer, 1, BUFFER_LEN, f);
  printf("Wrote %d bytes\n", write_bytes);

  fclose(f);
  return 0;
}
