
#include <vector>


class Dog {

  public:
    const char *name;
    int age;
    Dog(const char *name, int age) : name(name), age(age) {}
    ~Dog(){}
};


int main() {
  std::vector<Dog> d;
  d.push_back(Dog("Pritty", 12));
} 
