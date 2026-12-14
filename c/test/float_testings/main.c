#include <cstdext/core.h>
#include <stdio.h>
#include <string.h>

void print_u32_bit(u32 x) {

    printf("Bit representation of value: %u\nIs:\n", x);
    for(i32 i = 31; i >= 0; i--) {
        if (((x >> i) & 0x1) > 0) {
            printf("1");
        } else {
            printf("0");
        }
    }
    printf("\n");
   
}

void print_f32(f32 x) {
    u32 y = *cast(u32 *, &x);
    printf("%*.4f -> ", 8, x);
    printf("\033[32;1m");
    for(i32 i = 31; i >= 0; i--) {
        if (((y >> i) & 0x1) > 0) {
            printf("1");
        } else {
            printf("0");
        }
        if ((i % 8) == 0) {
            printf(" ");
        }
    }
    printf("\033[0m\n");
}



i32 main() {

    f32 f_arr[] = {
        0.5f,
        1.0f,
        2.0f,
        4.0f,
        8.0f,
        16.0f,
        32.0f,
        64.0f,
    };
    f32 f = 1.0f;

    for(i32 i = 0; i < sizeof(f_arr) / sizeof(f_arr[0]); i++) {
        print_f32(f_arr[i]);
    }

    printf("\n");
//                    ^          ^
    u32 u = 0b00111111000000000000000000000000;
    print_f32(*cast(f32 *, &u));


    u32 r = 0b001111110;
    r <<= 23;
    rnd_set_state(time(null), 3);
    u32 v = rnd_u32();
    printf("Rnd u32: %u\n", v);
    r |= v >> 9;

    f32 fl = *cast(f32 *, &r);
    print_f32(fl);


    return 0;
}
