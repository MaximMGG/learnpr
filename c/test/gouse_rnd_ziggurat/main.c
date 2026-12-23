#include <cstdext/core.h>
#include <cstdext/io/histo.h>
#include <math.h>
#include <stdio.h>
#include <time.h>

#define COUNT (10 * 1000 * 1000)
#define NS_COUNT 8 

f32 prob_dens(f32 x) {
  return 1.0f - x * x;
}


f32 rnd_norm_new() {
  for(;;) {
    f32 x = -2.0f + rnd_f32() * 4.0f;
    f32 y = rnd_f32();
    if (y < prob_dens(x)) {
      return x;
    }
  }
}


f32 rnd_norm_n(u32 times) {
  f32 res = -0.5 * times;

  for(i32 i = 0; i < times; i++) {
    res += rnd_f32();
  }

  return res;
}


f32 rnd_norm() {
  f32 res = -6.0f;

  for(i32 i = 0; i < 12; i++) {
    res += rnd_f32();
  }

  return res;
}



i32 main() {
  rnd_set_state(time(null), 1);

  f32 *buffer = ALLOCZERO(sizeof(f32) * COUNT);

  u64 best_time_ns = 0xffffffffffffffff;
  for(u32 j = 0; j < NS_COUNT; j++) {
    struct timespec start_ns = {0};
    clock_gettime(CLOCK_MONOTONIC, &start_ns);
    for(u64 i = 0; i < COUNT; i++) {
      // buffer[i] = rnd_f32_norm(12);
      // buffer[i] = rnd_norm_n(12);
      buffer[i] = rnd_norm_new();
    }
    struct timespec end_ns = {0};
    clock_gettime(CLOCK_MONOTONIC, &end_ns);
    u64 cur = end_ns.tv_nsec - start_ns.tv_nsec;
    if (cur < best_time_ns) {
      best_time_ns = cur;
    }
  }

  f64 mean = 0;
  f64 x_min = buffer[0], x_max = buffer[0];
  for(u64 i = 0; i < COUNT; i++) {
    mean += buffer[i];
    if (buffer[i] > x_max) x_max = buffer[i];
    if (buffer[i] < x_min) x_min = buffer[i];

  }
  mean /= COUNT;

  f64 var = 0.0f;
  f64 kur = 0.0f;
  for(u64 i = 0; i < COUNT; i++) {
    f64 dev = (buffer[i] - mean);
    f64 dev_sq = dev * dev;
    var += dev_sq;
    kur += dev_sq * dev_sq;
  }

  var /= COUNT;
  kur /= COUNT;
  f64 std = sqrtf(var);
  histo_view_f32(buffer, COUNT, 72, 24);
  printf("Range [%.1lf %.1lf] | mean: %.3lf | std: %.3lf | cur: %.3lf\n", x_min, x_max, mean, std, kur - 3.0f);
  f64 time_res = F64(best_time_ns) / COUNT;
  printf("Ns per sycle: %lf\n", time_res);
  DEALLOC(buffer);

  return 0;
}
