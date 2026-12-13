#include <cstdext/core.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>


typedef struct { u64 state;  u64 inc; } Rnd_state;
static Rnd_state state = {0x853c49e6748fea9bULL, 0xda3e39cb94b95bdbULL};

u32 rnd_u32() {
    u64 oldstate = state.state;
    // Advance internal state
    state.state = oldstate * 6364136223846793005ULL + (state.inc|1);
    // Calculate output function (XSH RR), uses old state for max ILP
    u32 xorshifted = ((oldstate >> 18u) ^ oldstate) >> 27u;
    u32 rot = oldstate >> 59u;
    return (xorshifted >> rot) | (xorshifted << ((-rot) & 31));
}


void rnd_set_state(u64 val) {
    state.state = val;
    u64 shift = (val >> 14ull) ^ 0x9ba307caf784;
    state.inc *= shift;
}

#define RNG_FUNC rnd_u32()
#define SAMPLE_COUNT (1 << 20)
#define WIDTH 960
#define HEIGHT 540
#define DEPTH 3

#define BUF_LEN (WIDTH * HEIGHT * DEPTH)

i32 main() {
    // srand(time(null));
    // rnd_set_state(time(null));
    i8 pixel_buffer[BUF_LEN] = {0};
    

    f64 rand_max_inv = 1.0 / (0xFFFFFFFF + 1.0);
    // f64 rand_max_inv = 1.0 / (RAND_MAX + 1.0);

    for(i32 i = 0; i < SAMPLE_COUNT; i++) {
        u32 roll_a = RNG_FUNC;
        u32 roll_b = RNG_FUNC + RNG_FUNC + RNG_FUNC;

        i32 pixel_index = roll_a * rand_max_inv * WIDTH * HEIGHT;
        i8 *pixel = &pixel_buffer[pixel_index * DEPTH];

        f64 pixel_val = roll_b * rand_max_inv;
        u32 pixel_color = pixel_val * (1 << 24);
        memcpy(pixel, &pixel_color, DEPTH);
    }

    FILE *f = fopen("impage.ppm", "wb");
    if (f == null) {
        fprintf(stderr, "Can't open file\n");
        return 1;
    }

    fprintf(f, "P6\n");
    fprintf(f, "%d %d\n", WIDTH, HEIGHT);
    fprintf(f, "255\n");
    fwrite(pixel_buffer, 1, BUF_LEN, f);
    fclose(f);
    return 0;
}
