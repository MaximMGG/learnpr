#include <cstdext/core.h>
#include <string.h>


typedef enum {
  QUEUE_NUMBER, QUEUE_POINTER
} Queue_Data_Type;

typedef struct {
  byte *data;
  i32 *indeces;
  Queue_Data_Type type;
  u32 type_size;
  u32 index;
  u32 len;
  u32 cap;
} Queue_Arr;


Queue_Arr *queueArrCreate(Queue_Data_Type type, u32 type_size) {
  Queue_Arr *q = make(Queue_Arr);
  q->type = type;
  if (type == QUEUE_NUMBER) {
    q->cap = 32;
    q->data = ALLOC(type_size * q->cap);
    q->indeces = make_many(i32, q->cap);
    q->type_size = type_size;
    q->len = 0;
  } else {
    q->cap = 32;
    q->data = ALLOC(sizeof(ptr) * q->cap);
    q->type_size = type_size;
    q->len = 0;
  }
  for(i32 i = 0; i < q->cap; i++) {
    memset(q->indeces, -1, q->cap * sizeof(i32));
  }
  return q;
}

u32 get_free_index(Queue_Arr *q) {
  for(u32 i = 0; i < q->cap; i++) {
    if (q->indeces[i] == -1) {
      return i;
    }
  }

  q->cap <<= 1;
  q->indeces = RESIZE(q->indeces, sizeof(i32) * q->cap);
  for(i32 i = q->cap / 2; i < q->cap; i++) {
    daAppend(q->indeces, -1);
  }

  if (q->type == QUEUE_NUMBER) {
    q->data = RESIZE(q->data, q->cap * q->type_size);
  } else {
    q->data = RESIZE(q->data, q->cap * sizeof(ptr));
  }

  return q->len;
}


void queueArrPush(Queue_Arr *q, ptr data) {
  u32 free_index = get_free_index(q);
  if (q->type == QUEUE_NUMBER) {
    memcpy(&q->data[free_index * q->type_size], data, q->type_size);
    q->indeces[free_index] = q->index;
    q->index++;
  } else {
    ptr *queue_data = cast(ptr *, q->data);
    queue_data[free_index] = data;
    q->indeces[free_index] = q->index;
    q->index++;
  }
  q->len++;
}

u32 get_smallest_index(Queue_Arr *q) {
  i32 smallest = 0x7fffffff;
  for(i32 i = 0; i < q->cap; i++) {
    if (q->indeces[i] != -1) {
      if (q->indeces[i] < smallest) {
        smallest = q->indeces[i];
      }
    }
  }
  return smallest;
}



ptr queueArrPop(Queue_Arr *q) {
  if (q->len == 0) return null;
  ptr res = null;
  i32 smallest = get_smallest_index(q);
  if (q->type == QUEUE_NUMBER) {
    res = &q->data[smallest * q->type_size];
  } else {
    ptr *queue_data = cast(ptr *, q->data);
    res = queue_data[smallest];
  }
  q->indeces[smallest] = -1;
  q->len--;

  return res;
}

void queueArrDestroy(Queue_Arr *q) {
  DEALLOC(q->indeces);
  DEALLOC(q->data);
  DEALLOC(q);
}

i32 main() {
  Queue_Arr *q = queueArrCreate(QUEUE_NUMBER, sizeof(i32));

  for(i32 i = 0; i < 10; i++) {
    queueArrPush(q, &i);
  }

  i32 *a = queueArrPop(q);
  i32 *b = queueArrPop(q);
  i32 *c = queueArrPop(q);

  for(i32 i = 0; i < 10000; i++) {
    queueArrPush(q, &i);
  }


  i32 *res = queueArrPop(q);
  while(res != null) {
    res = queueArrPop(q);
  }

  queueArrDestroy(q);

  return 0;
}
