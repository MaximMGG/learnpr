#include <cstdext/core.h>
#include <stdio.h>
#include <math.h>



#define COUNT 160000
#define COLS 72
#define ROWS 32

i32 main() {
  f32 arr[COUNT] = {0};

  rnd_set_state(time(null), 123);
  for(i32 i = 0; i < COUNT; i++) {
    f32 roll = rnd_f32();
    arr[i] = roll - 0.5f;
  }
  printf("\n");

  f32 x_min = INFINITY;
  f32 x_max = -INFINITY;
  for(i32 i = 0; i < COUNT; i++) {
    if (arr[i] < x_min) {
      x_min = arr[i];
    }
    if (arr[i] > x_max) {
      x_max = arr[i];
    }
  }
  printf("Range [%.2f %.2f]\n", x_min, x_max);

  i32 buckets[COLS] = {0};
  u32 max_val = 0;
  i32 min_val = 0;
  for(i32 i = 0; i < COUNT; i++) {
    i32 bucket_i = ((arr[i] - x_min) / (x_max - x_min)) * COLS;
    bucket_i = bucket_i > COLS - 1 ? COLS - 1 : bucket_i;

    // printf("Bucket i: %d\n", bucket_i);

    buckets[bucket_i]++;
    if (buckets[bucket_i] > max_val) {
      max_val = buckets[bucket_i];
    }
  }


  for(i32 i = 0; i < COLS; i++) {
    buckets[i] = (buckets[i] * ROWS * 8) / max_val;
  }


  i8 *blocks[] = {" ", "\u2581", "\u2582", "\u2583", "\u2584", "\u2585", "\u2586", "\u2587", "\u2588"};


  for(i32 i = 0; i < ROWS; i++) {
    i32 height = (ROWS - 1 - i) * 8;
    for(i32 j = 0; j < COLS; j++) {
      i32 block_index = buckets[j] - height;
      block_index = block_index < 0 ? 0 : block_index;
      block_index = block_index > 8 ? 8 : block_index;
      printf("%s", blocks[block_index]);

    }
    printf("\n");
  }

  return 0;
}
