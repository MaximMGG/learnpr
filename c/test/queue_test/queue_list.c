#include <cstdext/core.h>
#include <string.h>

typedef enum {
  QUEUE_NUMBER, QUEUE_POINTER
} Queue_Data_Type;


typedef struct Queue_Node{
  ptr data;
  struct Queue_Node *next;
  struct Queue_Node *prev;
} Queue_Node;


typedef struct {
  Queue_Node *head;
  Queue_Node *tail;
  Queue_Data_Type type;
  u32 type_size;
  u32 len;
} Queue_List;

Queue_List *queueListCreate(Queue_Data_Type type, u32 type_size) {
  Queue_List *q = make(Queue_List);
  q->len = 0;
  q->type = type;
  if (type == QUEUE_NUMBER) {
    q->type_size = type_size;
  }
  q->head = null;
  q->tail = null;
  return q;
}

void queueListPush(Queue_List  *q, ptr data) {
  Queue_Node *new = make(Queue_Node);
  if (q->type == QUEUE_NUMBER) {
    new->data = ALLOC(q->type_size);
    memcpy(new->data, data, q->type_size);
  } else {
    new->data = data;
  }
  if (q->len == 0) {
    q->head = new;
    q->head->prev = null;
    q->tail = new;
    q->tail->next = null;
  } else if (q->len == 1) {
    q->head->next = new;
    new->prev = q->head;
    q->tail = new;
  } else {
    new->prev = q->tail;
    q->tail->next = new;
    q->tail = new;
  }
  q->len++;
}

ptr queueListPop(Queue_List *q) {
  if (q->len == 0) return null;
  if (q->len == 1) {
    ptr res = q->head->data;
    DEALLOC(q->head);
    q->len--;
    q->head = null;
    q->tail = null;
    return res;
  } else {
    Queue_Node *tmp = q->head;
    q->head = tmp->next;
    ptr res = tmp->data;
    DEALLOC(tmp);
    q->len--;
    return res;
  }
}

void queueListDestroy(Queue_List *q) {
  if (q->type == QUEUE_NUMBER) {
    Queue_Node *tmp = q->head;
    while(tmp != null) {
      DEALLOC(tmp->data);
      Queue_Node *next = tmp->next;
      DEALLOC(tmp);
      tmp = next;
    }
  } else {
    Queue_Node *tmp = q->head;
    while(tmp != null) {
      Queue_Node *next = tmp->next;
      DEALLOC(tmp);
      tmp = next;
    }
  }
  DEALLOC(q);
}

#define DEFAULT_ITERATION 10000

i32 main(i32 argc, str *args) {
  i32 iterations = 0;
  if (argc == 1) {
    iterations = DEFAULT_ITERATION;
  } else {
    iterations = atol(args[1]);
  }

  Queue_List *q = queueListCreate(QUEUE_NUMBER, sizeof(i32));

  for(i32 i = 0; i < 10; i++) {
    queueListPush(q, &i);
  }

  i32 *a = queueListPop(q);
  i32 *b = queueListPop(q);
  i32 *c = queueListPop(q);


  DEALLOC(a);
  DEALLOC(b);
  DEALLOC(c);
  for(i32 i = 0; i < iterations; i++) {
    queueListPush(q, &i);
  }

  i32 *res = queueListPop(q);
  while(res != null) {
    DEALLOC(res);
    res = queueListPop(q);
  }

  queueListDestroy(q);

  return 0;
}
