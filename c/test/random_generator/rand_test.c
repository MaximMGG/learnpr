#include <cstdext/core.h>
#include <stdlib.h>
#include <stdio.h>


static u32 state = 1;

u32 rng_u32() {

  return state *= 123456789;
}











i32 main() {
  for(i32 i = 0; i < 10; i++) {
    u32 roll = rng_u32();
    printf("You rolled this: %u\n", roll);
  }

  return 0;
}


