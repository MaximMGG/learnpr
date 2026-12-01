#include <cstdext/core.h>
#include <string.h>


typedef enum {
  QUEUE_NUMBER, QUEUE_POINTER
} Queue_Data_Type;

typedef struct {
  byte *data;
  Queue_Data_Type type;
  u32 type_size;
  u32 pop_index;
  u32 push_index;
  u32 len;
  u32 cap;
} Queue_Arr;


Queue_Arr *queueArrCreate(Queue_Data_Type type, u32 type_size) {
  Queue_Arr *q = make(Queue_Arr);
  q->type = type;
  q->pop_index = 0;
  q->push_index = 0;
  q->len = 0;
  q->cap = 32;
  if (type == QUEUE_NUMBER) {
    q->type_size = type_size;
    q->data = ALLOC(type_size * q->cap);
  } else {
    q->type_size = sizeof(ptr);
    q->data = ALLOC(sizeof(ptr) * q->cap);
  }
  return q;
}


//You should call this func only id q->push_index == q->cap
void queueProcessSize(Queue_Arr *q) {
  if (F32(q->push_index - q->pop_index) > F32(q->cap * 0.75)) {
    q->cap <<= 1;
    byte *new_data = ALLOC(q->cap * q->type_size);
    memcpy(new_data, &q->data[q->pop_index * q->type_size], q->type_size * q->len);
    DEALLOC(q->data);
    q->data = new_data;
    q->pop_index = 0;
    q->push_index = q->len;
  } else {
    //byte *tmp = ALLOC(q->type_size * q->len);
    // memcpy(tmp, &q->data[q->pop_index * q->type_size], q->type_size * q->len);
    // memcpy(q->data, tmp, q->type_size * q->len);
    memmove(q->data, &q->data[q->pop_index * q->type_size], q->type_size * q->len);
    q->pop_index = 0;
    q->push_index = q->len;
  }
}

void queueArrPush(Queue_Arr *q, ptr data) {
  if (q->push_index == q->cap) {
    queueProcessSize(q);
  }

  if (q->type == QUEUE_NUMBER) {
    memcpy(&q->data[q->push_index * q->type_size], data, q->type_size);
    q->push_index++;
    q->len++;
  } else {
    ptr *queue_data = cast(ptr *, q->data);
    queue_data[q->push_index] = data;
    q->push_index++;
    q->len++;
  }
}


ptr queueArrPop(Queue_Arr *q) {
  if (q->len == 0) return null;
  ptr res;
  if (q->type == QUEUE_NUMBER) {
    res = &q->data[q->pop_index * q->type_size];
  } else {
    ptr *queue_data = cast(ptr *, q->data);
    res = queue_data[q->pop_index];
  }
  q->pop_index++;
  q->len--;

  if (q->len == 0) {
    q->pop_index = 0;
    q->push_index = 0;
  }

  return res;
}

void queueArrDestroy(Queue_Arr *q) {
  DEALLOC(q->data);
  DEALLOC(q);
}
#define DEFAULT_ITERATIONS 10000

i32 main(i32 argc, str *args) {
  i32 iterations = 0;
  if (argc == 1) {
    iterations = DEFAULT_ITERATIONS;
  } else {
    iterations = atol(args[1]);
  }
  Queue_Arr *q = queueArrCreate(QUEUE_NUMBER, sizeof(i32));

  for(i32 i = 0; i < 10; i++) {
    queueArrPush(q, &i);
  }

  i32 *a = queueArrPop(q);
  i32 *b = queueArrPop(q);
  i32 *c = queueArrPop(q);

  for(i32 i = 0; i < iterations; i++) {
    queueArrPush(q, &i);
  }

  i32 *tmp_res = queueArrPop(q);
  while(q->len > iterations / 2) {
    tmp_res = queueArrPop(q);
  }

  for(i32 i = 0; i < iterations; i++) {
    queueArrPush(q, &i);
  }

  i32 *res = queueArrPop(q);
  while(res != null) {
    res = queueArrPop(q);
  }
  queueArrDestroy(q);

  return 0;
}
