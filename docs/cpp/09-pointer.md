# Chapter 09 포인터와 참조자

## 학습 목표

- C에서 배운 포인터 문법을 `cout`과 함께 그대로 쓰고, 이 과정의 표기 `int* p`로 선언할 수 있다.
- `cout`으로 포인터를 출력할 때 `char*`만 다르게 동작하는 이유를 설명할 수 있다.
- `NULL` 대신 `nullptr`을 쓰는 이유를 오버로딩 예로 설명할 수 있다.
- `const`가 붙은 포인터 세 가지를 읽고, 어떤 줄이 컴파일되지 않는지 가려낼 수 있다.
- 포인터와 참조의 차이를 세 가지 이상 말하고 상황에 맞게 고를 수 있다.
- 포인터 자체를 바꾸는 함수를 `T*&` 매개변수로 만들 수 있다.
- 참조를 돌려주는 함수를 만들고, 지역 변수의 참조를 돌려주면 안 되는 이유를 설명할 수 있다.
- `vector`에 원소를 추가한 뒤 이전에 얻은 포인터와 참조가 무효가 되는 것을 설명할 수 있다.
- `auto`, `auto&`, `auto*`가 추론하는 타입을 구분할 수 있다.
- 함수 포인터 타입에 `using`으로 이름을 붙여 스킬 표를 만들 수 있다.

## 본문

### 09-1 C와 같은 것

포인터는 C에서 배운 그대로 C++에서도 동작합니다. 주소를 구하는 `&`, 주소를 따라가는 `*`, 포인터 덧셈, `p[i]`, 구조체 포인터의 `->`, 포인터 매개변수가 모두 같습니다. 달라지는 것은 출력에 `printf` 대신 `cout`을 쓴다는 점뿐입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

void TakeDamage(Monster* target, int damage)
{
    target->hp -= damage;
}

int main()
{
    int gold = 500;
    int* p = &gold;
    *p += 100;
    cout << "gold: " << gold << ", *p: " << *p << endl;

    int scores[4] = {80, 95, 70, 100};
    int* s = scores;
    cout << "*s: " << *s << ", *(s + 2): " << *(s + 2) << ", s[3]: " << s[3] << endl;

    Monster slime = {"Slime", 30, 5};
    Monster* m = &slime;
    cout << m->name << " HP " << m->hp << endl;

    TakeDamage(&slime, 12);
    cout << m->name << " HP " << (*m).hp << endl;
    return 0;
}
```

**실행 결과**

```text
gold: 600, *p: 600
*s: 80, *(s + 2): 70, s[3]: 100
Slime HP 30
Slime HP 18
```

- `int* p = &gold;`로 `p`가 `gold`를 가리키고, `*p += 100;`이 `gold`를 600으로 바꿉니다.
- 배열 이름 `scores`는 첫 원소의 주소입니다. `*(s + 2)`와 `s[2]`는 같은 원소이고, `s[3]`은 네 번째 원소 100입니다.
- `m->hp`는 `(*m).hp`와 같습니다. 두 줄에서 서로 다른 모양으로 써도 같은 멤버를 읽습니다.
- `TakeDamage(&slime, 12)`는 `slime`의 주소를 넘기므로 함수 안의 `target->hp -= damage;`가 `main`의 `slime`을 바꿉니다.

이 프로그램에 쓰인 문법과 C 과정에서 다룬 곳을 표로 정리하면 다음과 같습니다.

| 문법 | 코드 | 뜻 | C 과정 |
|---|---|---|---|
| 주소 연산자 | `&gold` | `gold`의 주소 | Chapter 12 |
| 역참조 | `*p` | `p`가 가리키는 변수 | Chapter 12 |
| 포인터 덧셈 | `s + 2` | 두 원소 뒤의 주소 | Chapter 13 |
| 포인터에 `[]` | `s[3]` | `*(s + 3)` | Chapter 13 |
| 화살표 연산자 | `m->hp` | `(*m).hp` | Chapter 21 |
| 포인터 매개변수 | `Monster* target` | 호출한 쪽 변수의 주소를 받음 | Chapter 14 |

**표기: `*`를 자료형 쪽에 붙인다**

C 과정은 `int *p`처럼 `*`를 변수 이름에 붙여 썼습니다. 이 과정은 `int* p`처럼 `*`를 자료형에 붙여 씁니다. 띄어쓰기만 다르고 컴파일러에게는 같은 선언입니다. `int*`를 한 덩어리로 읽어 "`p`의 자료형은 `int*`"라고 바로 읽을 수 있어서 C++ 코드에서 널리 쓰는 표기입니다. 참조도 같은 방식으로 `int& r`, `const string& name`처럼 씁니다.

이 표기에는 주의할 점이 하나 있습니다. 한 줄에 변수를 둘 선언하면 `*`는 바로 뒤의 변수 하나에만 붙습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* a, b;

    cout << "sizeof(a): " << sizeof(a) << endl;
    cout << "sizeof(b): " << sizeof(b) << endl;
    return 0;
}
```

**실행 결과**

```text
sizeof(a): 8
sizeof(b): 4
```

- `int* a, b;`는 `a`와 `b`가 모두 포인터인 것처럼 보이지만, 포인터는 `a`뿐입니다. `a`의 크기는 포인터 크기인 8바이트이고 `b`는 `int`라서 4바이트입니다.
- `b`에 주소를 넣으면 컴파일되지 않습니다. `b = &gold;` 같은 줄은 오류 C2440 `'=': 'int *'에서 'int'(으)로 변환할 수 없습니다.`를 냅니다.

그래서 포인터나 참조를 선언할 때는 한 줄에 변수를 하나만 선언합니다.

```cpp
int* a = nullptr;
int* b = nullptr;
```

`nullptr`은 "아무것도 가리키지 않음"을 뜻하는 값이며 09-3에서 다룹니다.

### 09-2 `cout`과 포인터

**주소 출력하기**

C에서는 주소를 `printf`의 `%p`로 출력했습니다. `cout`에는 형식 지정자가 없습니다. 포인터를 `<<`에 그대로 넘기면 주소가 16진수로 출력됩니다.

```cpp
#include <cstdio>
#include <iostream>
using namespace std;

int main()
{
    int hp = 120;
    int* p = &hp;

    printf("printf %%p  : %p\n", p);
    cout << "cout << p  : " << p << endl;
    cout << "cout << &hp: " << &hp << endl;
    cout << "cout << *p : " << *p << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
printf %p  : 00000049270FFB60
cout << p  : 00000049270FFB60
cout << &hp: 00000049270FFB60
cout << *p : 120
```

- 첫 줄은 C의 방법이고 둘째 줄은 C++의 방법입니다. 같은 주소가 같은 모양으로 나옵니다. x64 프로그램에서 주소는 8바이트이므로 16진수 16자리입니다.
- `p`에 든 값이 `hp`의 주소이므로 `cout << p`와 `cout << &hp`의 결과가 같습니다.
- `*p`는 `int`입니다. `cout`은 넘겨받은 값의 자료형을 보고 출력 방법을 고르므로 `*p`는 정수 120으로, `p`는 주소로 출력합니다.
- 주소는 실행할 때마다 달라질 수 있습니다.

**배열 원소의 주소**

배열의 원소는 메모리에 빈틈없이 이어져 있습니다. 원소마다 주소를 출력하면 자료형의 크기만큼씩 늘어납니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int damages[4] = {15, 22, 8, 30};

    for (int i = 0; i < 4; i++)
    {
        cout << "&damages[" << i << "] = " << &damages[i] << ", 값 " << damages[i] << endl;
    }

    int* p = damages;
    cout << "p         = " << p << endl;
    cout << "p + 1     = " << p + 1 << endl;
    cout << "원소 간격 = " << &damages[3] - &damages[0] << "칸" << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
&damages[0] = 000000CAEFD8F9B0, 값 15
&damages[1] = 000000CAEFD8F9B4, 값 22
&damages[2] = 000000CAEFD8F9B8, 값 8
&damages[3] = 000000CAEFD8F9BC, 값 30
p         = 000000CAEFD8F9B0
p + 1     = 000000CAEFD8F9B4
원소 간격 = 3칸
```

- 주소의 끝자리가 4씩 늘어납니다. `int`가 4바이트이기 때문입니다.
- `p`는 `&damages[0]`과 같고, `p + 1`은 `&damages[1]`과 같습니다. 포인터에 1을 더하면 주소가 1이 아니라 원소 하나의 크기만큼 늘어납니다.
- 포인터끼리 빼면 바이트 수가 아니라 원소 몇 칸 차이인지가 나옵니다. `&damages[3] - &damages[0]`은 3입니다.

**`char*`는 글자가 나온다**

포인터를 출력하면 주소가 나오지만, 예외가 하나 있습니다. `char*`와 `const char*`를 `cout`에 넘기면 주소가 아니라 그 주소에서 시작하는 문자열이 출력됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const char* name = "Arin";
    char job[] = "Warrior";
    char* j = job;

    cout << "name    : " << name << endl;
    cout << "j       : " << j << endl;
    cout << "j + 3   : " << j + 3 << endl;
    cout << "*name   : " << *name << endl;
    cout << "name 주소: " << static_cast<const void*>(name) << endl;
    cout << "j 주소   : " << static_cast<void*>(j) << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
name    : Arin
j       : Warrior
j + 3   : rior
*name   : A
name 주소: 00007FF73000F3C0
j 주소   : 0000008116CFF840
```

- `name`과 `j`는 포인터인데도 주소가 아니라 `Arin`, `Warrior`가 출력됩니다.
- `j + 3`은 네 번째 글자 `'r'`의 주소입니다. `cout`은 그 주소부터 널 문자를 만날 때까지 출력하므로 `rior`가 나옵니다.
- `*name`은 `char` 하나라서 글자 `A`가 출력됩니다.
- 주소를 보고 싶으면 `static_cast<const void*>(name)`처럼 `void` 포인터로 바꿔서 넘깁니다. `void*`는 무엇을 가리키는지 정해지지 않은 포인터이므로 `cout`이 글자로 해석하지 않고 주소를 출력합니다.

이렇게 동작하는 이유는 함수 오버로딩입니다. `<<`도 넘겨받는 자료형마다 따로 준비된 함수이고, `cout`은 다음 표처럼 자료형에 맞는 것을 고릅니다.

| `<<`에 넘긴 것 | 고르는 출력 방법 | 출력 |
|---|---|---|
| `int`, `double` 같은 숫자 | 숫자 출력 | `120` |
| `char` | 글자 하나 출력 | `A` |
| `const char*`, `char*` | 널 문자까지 문자열 출력 | `Arin` |
| 그 밖의 포인터 `int*`, `Monster*`, `void*` | 주소 출력 | `000000A1B2CFF7C4` |

`char*`를 문자열로 출력하는 덕분에 `cout << "Hello"`가 동작합니다. 문자열 리터럴 `"Hello"`의 자료형이 `const char*`로 바뀌어 넘어가기 때문입니다.

**자주 하는 실수: `char` 변수의 주소 출력**

`char` 변수 하나의 주소를 보려고 `&`를 붙여 출력하면 주소가 나오지 않습니다.

```cpp
char grade = 'A';
cout << &grade << endl;
```

`&grade`의 자료형은 `char*`입니다. `cout`은 이것을 문자열의 시작으로 보고 `A`를 출력한 뒤, 널 문자가 나올 때까지 그 뒤 메모리의 내용을 글자로 계속 출력합니다. `grade` 뒤에는 널 문자가 있다는 보장이 없으므로 알 수 없는 글자가 붙어 나오거나 프로그램이 잘못된 메모리를 읽게 됩니다. `char` 변수의 주소는 다음처럼 출력합니다.

```cpp
cout << static_cast<const void*>(&grade) << endl;
```

### 09-3 `nullptr`

포인터가 아무것도 가리키지 않는 상태를 C에서는 `NULL`로 나타냈습니다. C++에서는 **`nullptr`**을 씁니다. `nullptr`은 "어떤 변수도 가리키지 않는 포인터 값"을 나타내는 키워드이고, 이 값이 든 포인터를 **널 포인터**라고 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

int main()
{
    Monster slime = {"Slime", 30, 5};
    Monster* target = nullptr;

    cout << "target: " << target << endl;
    if (target == nullptr)
    {
        cout << "공격할 대상이 없습니다." << endl;
    }

    target = &slime;
    if (target != nullptr)
    {
        cout << "대상: " << target->name << " HP " << target->hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
target: 0000000000000000
공격할 대상이 없습니다.
대상: Slime HP 30
```

- `Monster* target = nullptr;`은 "아직 대상이 없음"을 나타냅니다. 널 포인터를 출력하면 주소 0이 나옵니다.
- `target == nullptr`로 대상이 없는지 검사하고, `target != nullptr`로 대상이 있는지 검사합니다.
- `target = &slime;` 뒤에는 `target->name`으로 `slime`의 멤버를 읽을 수 있습니다.

널 포인터를 역참조하면 안 된다는 규칙은 C와 같습니다. `target`이 `nullptr`일 때 `target->hp`나 `*target`을 쓰면 프로그램이 그 자리에서 멈춥니다. 그래서 "없을 수도 있는" 포인터는 쓰기 전에 반드시 검사합니다.

**짧게 쓰는 검사**

포인터는 조건식에 그대로 쓸 수 있습니다. 널 포인터는 거짓, 그 밖의 주소는 참으로 취급됩니다.

| 길게 쓴 조건 | 짧게 쓴 조건 | 참이 되는 때 |
|---|---|---|
| `if (target != nullptr)` | `if (target)` | 대상이 있을 때 |
| `if (target == nullptr)` | `if (!target)` | 대상이 없을 때 |

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

void PrintTarget(const Monster* target)
{
    if (!target)
    {
        cout << "대상 없음" << endl;
        return;
    }
    cout << "대상: " << target->name << " HP " << target->hp << endl;
}

int main()
{
    Monster goblin = {"Goblin", 45, 8};

    PrintTarget(nullptr);
    PrintTarget(&goblin);
    return 0;
}
```

**실행 결과**

```text
대상 없음
대상: Goblin HP 45
```

- `PrintTarget(nullptr)`처럼 함수에 `nullptr`을 직접 넘길 수 있습니다. 함수는 맨 앞에서 `if (!target)`으로 걸러 내고 돌아갑니다.
- 검사를 통과한 뒤에는 `target`이 유효한 주소이므로 `->`를 안전하게 씁니다.

두 모양은 같은 뜻입니다. 이 과정의 예제는 뜻이 바로 읽히는 `== nullptr`, `!= nullptr`을 주로 씁니다.

**C++의 `NULL`은 정수 0이다**

C++에서도 `NULL`을 쓸 수는 있습니다. 하지만 C++의 `NULL`은 포인터가 아니라 정수 `0`입니다.

```cpp
#include <cstdlib>
#include <iostream>
using namespace std;

int main()
{
    int count = NULL;

    cout << "count: " << count << endl;
    cout << "sizeof(NULL): " << sizeof(NULL) << endl;
    cout << "sizeof(nullptr): " << sizeof(nullptr) << endl;
    return 0;
}
```

**실행 결과**

```text
count: 0
sizeof(NULL): 4
sizeof(nullptr): 8
```

- `int count = NULL;`이 오류 없이 컴파일되고 `count`는 0이 됩니다. `NULL`이 `0`이라는 정수이기 때문입니다.
- `sizeof(NULL)`은 `int`의 크기인 4이고, `sizeof(nullptr)`은 포인터의 크기인 8입니다.

같은 일을 `nullptr`로 하면 컴파일러가 막습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int count = nullptr;

    cout << "count: " << count << endl;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(6): error C2440: '초기화 중': 'nullptr'에서 'int'(으)로 변환할 수 없습니다.
main.cpp(6): note: 네이티브 nullptr은 bool로만 변환할 수 있지만 reinterpret_cast를 사용하면 정수 계열 형식으로 변환할 수 있습니다.
```

`nullptr`은 포인터에만 넣을 수 있는 값입니다. 정수 변수에 넣으려는 실수를 컴파일할 때 잡아 줍니다.

두 언어에서 `NULL`이 다른 이유는 `void*`의 규칙에 있습니다.

| | C | C++ |
|---|---|---|
| `NULL`의 정의 | `((void *)0)` | `0` |
| `void*`를 `int*`에 대입 | 캐스트 없이 가능 | 캐스트 필요 |

C의 `NULL`은 `void*`여서 어떤 포인터에든 넣을 수 있었습니다. C++은 `void*`를 다른 포인터로 바꿀 때 캐스트를 요구하므로, `NULL`이 `void*`라면 `int* p = NULL;`조차 쓸 수 없게 됩니다. 그래서 C++은 `NULL`을 정수 `0`으로 정하고, 정수 `0`만은 포인터에 넣을 수 있게 허용했습니다. 이 결정이 09-4의 문제를 만들었고, 그 문제를 없애려고 나중에 추가한 것이 `nullptr`입니다.

### 09-4 `NULL`이 문제를 일으키는 경우

`NULL`이 정수라는 사실은 함수 오버로딩과 만나면 버그가 됩니다. 아이템을 쓰는 함수 `Use`를 두 가지로 오버로딩합니다. 하나는 개수를 받고, 하나는 아이템의 주소를 받습니다.

```cpp
#include <cstdlib>
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int count;
};

void Use(int count)
{
    cout << "Use(int): " << count << "개 사용" << endl;
}

void Use(Item* item)
{
    if (item == nullptr)
    {
        cout << "Use(Item*): 아이템 없음" << endl;
        return;
    }
    cout << "Use(Item*): " << item->name << " 사용" << endl;
}

int main()
{
    Item potion = {"Potion", 3};

    Use(2);
    Use(&potion);
    Use(NULL);
    Use(nullptr);
    return 0;
}
```

**실행 결과**

```text
Use(int): 2개 사용
Use(Item*): Potion 사용
Use(int): 0개 사용
Use(Item*): 아이템 없음
```

- `Use(2)`는 `int` 버전을, `Use(&potion)`은 `Item*` 버전을 부릅니다.
- `Use(NULL)`을 쓴 사람은 "아이템 없음"을 넘기려 했지만 `int` 버전이 불렸습니다. `NULL`이 정수 `0`이라서 컴파일러가 `Use(0)`으로 보고 `int` 버전을 골랐기 때문입니다. 오류도 경고도 없이 엉뚱한 함수가 실행됩니다.
- `Use(nullptr)`은 `Item*` 버전을 부릅니다. `nullptr`은 포인터로만 바뀌고 정수로는 바뀌지 않으므로 `int` 버전은 후보가 되지 못합니다.

컴파일러가 각 호출에서 고른 함수를 표로 보면 다음과 같습니다.

| 호출 | 인자의 자료형 | 불린 함수 | 의도와 같은가 |
|---|---|---|---|
| `Use(2)` | `int` | `Use(int)` | 같음 |
| `Use(&potion)` | `Item*` | `Use(Item*)` | 같음 |
| `Use(NULL)` | `int` 값 0 | `Use(int)` | 다름 |
| `Use(nullptr)` | 널 포인터 | `Use(Item*)` | 같음 |

**포인터 오버로딩이 둘일 때**

`nullptr`은 어떤 포인터 자료형으로든 바뀔 수 있습니다. 그래서 포인터를 받는 오버로딩이 둘이면 `nullptr`만으로는 어느 쪽인지 정할 수 없습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int count;
};

struct Monster
{
    string name;
    int hp;
    int attack;
};

void Use(Item* item)
{
    cout << "Use(Item*)" << endl;
}

void Use(Monster* monster)
{
    cout << "Use(Monster*)" << endl;
}

int main()
{
    Use(nullptr);
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(30): error C2668: 'Use': 오버로드된 함수에 대한 호출이 모호합니다.
main.cpp(23): note: 'void Use(Monster *)'일 수 있습니다.
main.cpp(18): note: 또는       'void Use(Item *)'
main.cpp(30): note: 인수 목록 '(nullptr)'을(를) 일치시키는 동안
```

엉뚱한 함수가 조용히 불리는 `NULL`과 달리, 이번에는 컴파일러가 모호하다고 알려 줍니다. 이럴 때는 자료형이 정해진 포인터 변수를 넘깁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int count;
};

struct Monster
{
    string name;
    int hp;
    int attack;
};

void Use(Item* item)
{
    cout << "Use(Item*)" << endl;
}

void Use(Monster* monster)
{
    cout << "Use(Monster*)" << endl;
}

int main()
{
    Item* noItem = nullptr;
    Monster* noMonster = nullptr;

    Use(noItem);
    Use(noMonster);
    return 0;
}
```

**실행 결과**

```text
Use(Item*)
Use(Monster*)
```

`noItem`과 `noMonster`는 둘 다 널 포인터이지만 자료형이 다르므로 컴파일러가 맞는 함수를 고릅니다.

정리하면 규칙은 하나입니다. C++ 코드에서 "가리키는 것 없음"은 언제나 `nullptr`로 씁니다. `NULL`과 `0`은 포인터 자리에 쓰지 않습니다.

| 쓰는 값 | 자료형 | 포인터에 대입 | 정수에 대입 | 오버로딩에서 |
|---|---|---|---|---|
| `0` | `int` | 가능 | 가능 | 정수 버전을 고름 |
| `NULL` | `int` 값 0 | 가능 | 가능 | 정수 버전을 고름 |
| `nullptr` | 널 포인터 전용 | 가능 | 오류 | 포인터 버전을 고름 |

### 09-5 `const`와 포인터 다시 보기

포인터에는 `const`를 붙일 수 있는 자리가 둘 있습니다. `*`의 왼쪽에 붙이면 가리키는 값이 `const`가 되고, `*`의 오른쪽에 붙이면 포인터 자신이 `const`가 됩니다. C 과정에서 다룬 규칙이며 C++에서도 같습니다.

선언은 변수 이름에서 시작해 오른쪽에서 왼쪽으로 읽으면 뜻이 드러납니다.

```text
const int * p            p는 포인터(*)이고, 가리키는 것은 const int
                         → *p로 값을 바꿀 수 없다. p에 다른 주소는 넣을 수 있다.

int * const p            p는 const 포인터(* const)이고, 가리키는 것은 int
                         → p에 다른 주소를 넣을 수 없다. *p로 값은 바꿀 수 있다.

const int * const p      p는 const 포인터이고, 가리키는 것은 const int
                         → 둘 다 할 수 없다.
```

| 선언 | `*p = 값;` | `p = &다른변수;` | 쓰임 |
|---|---|---|---|
| `int* p` | 가능 | 가능 | 읽고 쓰는 보통 포인터 |
| `const int* p` | 오류 | 가능 | 읽기만 하는 포인터 |
| `int* const p` | 가능 | 오류 | 대상이 고정된 포인터 |
| `const int* const p` | 오류 | 오류 | 대상도 값도 고정 |

허용되는 동작만 모아 실행해 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int mp = 50;

    const int* view = &hp;
    cout << "*view: " << *view << endl;
    view = &mp;
    cout << "view = &mp 뒤 *view: " << *view << endl;

    int* const fixed = &hp;
    *fixed = 80;
    cout << "*fixed = 80 뒤 hp: " << hp << endl;

    const int* const lock = &mp;
    cout << "*lock: " << *lock << endl;

    mp = 10;
    cout << "mp = 10 뒤 *lock: " << *lock << endl;
    return 0;
}
```

**실행 결과**

```text
*view: 100
view = &mp 뒤 *view: 50
*fixed = 80 뒤 hp: 80
*lock: 50
mp = 10 뒤 *lock: 10
```

- `view`는 `const int*`입니다. 값을 읽을 수 있고, `view = &mp;`로 다른 변수를 가리키게 할 수도 있습니다.
- `fixed`는 `int* const`입니다. `*fixed = 80;`으로 `hp`를 바꿀 수 있지만 다른 변수를 가리키게 할 수는 없습니다.
- `lock`은 읽기만 할 수 있습니다.
- 마지막 두 줄이 중요합니다. `const int*`는 "이 포인터를 통해서는 바꾸지 않는다"는 약속일 뿐, 원래 변수 `mp`가 상수가 되는 것은 아닙니다. `mp = 10;`으로 직접 바꾸면 `*lock`으로 읽는 값도 10으로 바뀝니다.

이번에는 금지된 동작을 모두 넣어 컴파일해 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int mp = 50;

    const int* view = &hp;
    *view = 10;
    view = &mp;

    int* const fixed = &hp;
    *fixed = 10;
    fixed = &mp;

    const int* const lock = &hp;
    *lock = 10;
    lock = &mp;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(10): error C3892: 'view': const 한정된 'const int *' 형식의 변수에의 할당입니다.
main.cpp(15): error C3892: 'fixed': const 한정된 'int *const ' 형식의 변수에의 할당입니다.
main.cpp(18): error C3892: 'lock': const 한정된 'const int *const ' 형식의 변수에의 할당입니다.
main.cpp(19): error C3892: 'lock': const 한정된 'const int *const ' 형식의 변수에의 할당입니다.
```

- 10번 줄 `*view = 10;`은 `const int`를 바꾸려 해서 오류입니다. 11번 줄 `view = &mp;`는 오류가 아닙니다.
- 14번 줄 `*fixed = 10;`은 오류가 아니고, 15번 줄 `fixed = &mp;`가 오류입니다.
- `lock`은 18번 줄과 19번 줄이 모두 오류입니다.
- 오류 메시지의 `const 한정된`은 "`const`가 붙은"이라는 뜻입니다. 메시지에 적힌 자료형을 보면 어느 쪽 `const`에 걸렸는지 알 수 있습니다.

**`const`를 떼는 방향은 막힌다**

`const` 변수의 주소를 보통 포인터에 넣을 수는 없습니다. 넣을 수 있다면 그 포인터로 상수를 바꿀 수 있게 되기 때문입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int MaxHp = 120;
    int hp = 100;

    const int* a = &MaxHp;
    const int* b = &hp;
    int* c = &MaxHp;

    cout << *a << " " << *b << " " << *c << endl;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(11): error C2440: '초기화 중': 'const int *'에서 'int *'(으)로 변환할 수 없습니다.
main.cpp(11): note: 변환하면서 한정자가 손실됩니다.
```

- `const int* a = &MaxHp;`는 됩니다. 상수를 읽기 전용 포인터로 가리킵니다.
- `const int* b = &hp;`도 됩니다. 바꿀 수 있는 변수를 읽기 전용으로 보는 것은 안전합니다.
- `int* c = &MaxHp;`는 오류입니다. 메시지의 `한정자가 손실됩니다`는 "`const`가 떨어져 나간다"는 뜻입니다.

| 주소의 자료형 | `int*`에 대입 | `const int*`에 대입 |
|---|---|---|
| `int*` | 가능 | 가능 |
| `const int*` | 오류 | 가능 |

`const`를 붙이는 방향은 언제나 되고, 떼는 방향은 안 됩니다.

**문자열 리터럴은 `const char*`로만 가리킨다**

같은 규칙이 문자열 리터럴에 적용됩니다. `"Dragon Slayer"` 같은 문자열 리터럴은 바꿀 수 없는 `const char` 배열입니다. C는 이것을 `char*`로 가리키는 것을 허용했지만 C++은 허용하지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char* title = "Dragon Slayer";

    cout << title << endl;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(6): error C2440: '초기화 중': 'const char [14]'에서 'char *'(으)로 변환할 수 없습니다.
main.cpp(6): note: 문자열 리터럴로부터의 변환은 const 한정자가 손실됩니다(/Zc:strictStrings 참조).
```

메시지의 `const char [14]`는 글자 13개와 널 문자 하나로 된 `const char` 배열이라는 뜻입니다. Visual Studio가 새 프로젝트에 켜 두는 준수 모드 설정에서 이 줄은 오류입니다. 준수 모드는 프로젝트 → 속성 → 구성 속성 → C/C++ → 언어 → 준수 모드에서 확인할 수 있고, 기본값은 「예(/permissive-)」입니다.

고치는 방법은 `const`를 붙이는 것입니다.

```cpp
#include <iostream>
using namespace std;

void PrintTitle(const char* title)
{
    cout << "[" << title << "]" << endl;
}

int main()
{
    const char* title = "Dragon Slayer";

    cout << title << endl;
    PrintTitle(title);
    PrintTitle("Slime Hunter");
    return 0;
}
```

**실행 결과**

```text
Dragon Slayer
[Dragon Slayer]
[Slime Hunter]
```

- 문자열 리터럴을 가리키는 포인터는 `const char*`로 선언합니다.
- 문자열 리터럴을 받는 함수의 매개변수도 `const char*`여야 `PrintTitle("Slime Hunter")`처럼 리터럴을 바로 넘길 수 있습니다. 매개변수가 `char*`이면 같은 오류가 납니다.

C++에서 글자를 다룰 때는 대부분 `string`을 쓰므로 `const char*`를 직접 선언할 일은 많지 않습니다. C 함수에 문자열을 넘기거나 문자열 리터럴을 표로 만들어 둘 때 만나게 됩니다.

### 09-6 참조의 속을 들여다보기

Chapter 08에서 참조는 "변수의 다른 이름"이라고 했습니다. 포인터와 나란히 놓고 주소와 크기를 출력해 보면 그 뜻이 분명해집니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 120;
    int* p = &hp;
    int& r = hp;

    cout << "&hp: " << &hp << endl;
    cout << "&r : " << &r << endl;
    cout << "p  : " << p << endl;
    cout << "&p : " << &p << endl;

    cout << "sizeof(hp): " << sizeof(hp) << endl;
    cout << "sizeof(r) : " << sizeof(r) << endl;
    cout << "sizeof(p) : " << sizeof(p) << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
&hp: 000000CB41EFF970
&r : 000000CB41EFF970
p  : 000000CB41EFF970
&p : 000000CB41EFF978
sizeof(hp): 4
sizeof(r) : 4
sizeof(p) : 8
```

- `&r`은 `&hp`와 같습니다. 참조에 `&`를 붙이면 참조 자신의 주소가 아니라 대상의 주소가 나옵니다.
- `p`에 든 값도 `hp`의 주소입니다. 하지만 `&p`는 다른 주소입니다. 포인터는 자기 칸을 따로 가진 변수이기 때문입니다.
- `sizeof(r)`은 4로 `sizeof(hp)`와 같습니다. 참조에 `sizeof`를 쓰면 대상의 크기가 나옵니다. `sizeof(p)`는 포인터 크기인 8입니다.

참조에는 어떤 연산을 해도 대상에게 적용됩니다. `r = 90;`은 `hp`를 바꾸고, `&r`은 `hp`의 주소이고, `sizeof(r)`은 `hp`의 크기입니다. 프로그램에서 "참조 자신"을 따로 만질 방법이 없습니다. 이것이 "다른 이름"이라는 말의 뜻입니다.

```text
int* p = &hp;                         int& r = hp;

┌──────────┐                          ┌──────────┐
│   120    │ hp   (0x1000)            │   120    │ hp, r   (0x1000)
└──────────┘                          └──────────┘
     ▲                                 이름표가 둘 붙은 칸 하나
     │
┌──────────┐
│  0x1000  │ p    (0x2000)
└──────────┘
칸이 둘: p 칸에는 주소가 들어 있음
```

**컴파일러는 참조를 어떻게 만드는가**

그렇다면 함수의 참조 매개변수는 어떻게 호출한 쪽 변수를 바꿀 수 있을까요. 컴파일러는 대부분의 경우 참조를 "항상 자동으로 역참조되는 포인터"로 만듭니다. 참조를 멤버로 가진 구조체의 크기를 재 보면 확인할 수 있습니다.

```cpp
#include <iostream>
using namespace std;

struct ValueBox
{
    int value;
};

struct PointerBox
{
    int* target;
};

struct ReferenceBox
{
    int& target;
};

int main()
{
    int hp = 120;
    ReferenceBox box = {hp};

    box.target = 90;
    cout << "hp: " << hp << endl;

    cout << "sizeof(ValueBox)    : " << sizeof(ValueBox) << endl;
    cout << "sizeof(PointerBox)  : " << sizeof(PointerBox) << endl;
    cout << "sizeof(ReferenceBox): " << sizeof(ReferenceBox) << endl;
    return 0;
}
```

**실행 결과**

```text
hp: 90
sizeof(ValueBox)    : 4
sizeof(PointerBox)  : 8
sizeof(ReferenceBox): 8
```

- `box.target = 90;`은 참조를 통해 `hp`를 바꿉니다.
- `int` 하나를 담은 구조체는 4바이트인데, `int&` 하나를 담은 구조체는 포인터를 담은 구조체와 같은 8바이트입니다. 구조체 안에서 참조가 주소 하나만큼의 자리를 차지한다는 뜻입니다.

같은 일을 하는 두 함수를 나란히 놓으면 컴파일러가 대신 해 주는 일이 보입니다.

| | 포인터 매개변수 | 참조 매개변수 |
|---|---|---|
| 선언 | `void Hit(int* hp)` | `void Hit(int& hp)` |
| 함수 안 | `*hp -= 10;` | `hp -= 10;` |
| 호출 | `Hit(&hp);` | `Hit(hp);` |
| 실제로 넘어가는 것 | `hp`의 주소 | `hp`의 주소 |

참조 버전에서는 호출할 때 `&`를 붙이는 일과 함수 안에서 `*`를 붙이는 일을 컴파일러가 대신 합니다. 넘어가는 것은 두 경우 모두 주소 하나이므로, 큰 구조체나 `vector`를 참조로 넘겨도 복사가 일어나지 않습니다.

### 09-7 포인터와 참조 비교

포인터와 참조는 둘 다 다른 변수에 닿는 수단이지만 규칙이 다릅니다.

| 항목 | 포인터 `int* p` | 참조 `int& r` |
|---|---|---|
| 초기화 | 나중에 해도 됨 | 선언할 때 반드시 대상을 정함 |
| 대상 없음 | `nullptr`로 나타냄 | 나타낼 수 없음 |
| 대상 바꾸기 | `p = &other;`로 바꿈 | 바꿀 수 없음. `r = other;`는 값 복사 |
| 대상에 접근 | `*p`, `p->멤버` | `r`, `r.멤버` |
| 주소 얻기 | `p` 자체가 주소 | `&r`이 대상의 주소 |
| 덧셈 | `p + 1`은 다음 원소의 주소 | `r + 1`은 대상의 값에 1을 더한 값 |
| 겹쳐 쓰기 | 포인터의 포인터 `int**` 가능 | 참조의 참조 없음 |
| 배열과 `vector` | `int* arr[3]`, `vector<int*>` 가능 | 참조의 배열, `vector<int&>` 없음 |

표의 행을 하나씩 실행해 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int mp = 50;
    int scores[3] = {10, 20, 30};

    int* p = nullptr;
    int& r = hp;

    p = &hp;
    *p = 90;
    r = 80;
    cout << "hp: " << hp << endl;

    p = &mp;
    r = mp;
    cout << "hp: " << hp << ", mp: " << mp << endl;

    cout << boolalpha;
    cout << "p == &mp : " << (p == &mp) << endl;
    cout << "&r == &hp: " << (&r == &hp) << endl;

    p = scores;
    p = p + 1;
    int& first = scores[0];
    int sum = first + 1;
    cout << "*p: " << *p << ", first + 1: " << sum << endl;
    return 0;
}
```

**실행 결과**

```text
hp: 80
hp: 50, mp: 50
p == &mp : true
&r == &hp: true
*p: 20, first + 1: 11
```

- 초기화: `p`는 `nullptr`로 시작했다가 나중에 `&hp`를 받습니다. `r`은 선언하는 줄에서 `hp`와 묶입니다.
- 접근: `*p = 90;`과 `r = 80;`이 같은 `hp`를 바꿉니다. 포인터는 `*`가 필요하고 참조는 이름만 씁니다.
- 대상 바꾸기: `p = &mp;` 뒤에 `p`는 `mp`를 가리킵니다. `r = mp;`는 `r`이 `mp`의 다른 이름이 되는 것이 아니라 `hp`에 `mp`의 값 50을 넣습니다. 그래서 `hp`가 50이 되었고 `&r`은 여전히 `&hp`입니다.
- 덧셈: `p + 1`은 `scores[1]`의 주소여서 `*p`가 20입니다. `first + 1`은 `scores[0]`의 값 10에 1을 더한 11입니다. 참조로는 다음 원소로 넘어갈 수 없습니다.

참조에 없는 것들을 쓰면 컴파일러가 알려 줍니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;

    int& r;
    int& none = nullptr;
    int& refs[3];
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(8): error C2530: 'r': 참조를 초기화해야 합니다.
main.cpp(9): error C2440: '초기화 중': 'nullptr'에서 'int &'(으)로 변환할 수 없습니다.
main.cpp(10): error C2234: 'refs': 참조 배열이 잘못되었습니다.
```

- `int& r;`은 대상 없이 선언해서 오류입니다.
- `int& none = nullptr;`은 "아무것도 참조하지 않는 참조"를 만들려 한 것입니다. 참조는 실제 변수에만 묶을 수 있습니다.
- `int& refs[3];`은 참조의 배열입니다. 참조는 자기 칸을 가진 변수가 아니어서 배열의 원소가 될 수 없습니다. 같은 이유로 `vector<int&>`도 만들 수 없습니다. 여러 대상을 모아 두려면 포인터를 담으며, 이 방법은 09-13에서 다룹니다.

### 09-8 무엇을 쓸까

두 가지 중 무엇을 쓸지는 표의 차이에서 바로 나옵니다.

| 상황 | 고르는 것 | 이유 |
|---|---|---|
| 대상이 반드시 있고 바뀌지 않는다 | 참조 | 검사할 것이 없고 문법이 간단함 |
| 대상이 없을 수도 있다 | 포인터 | `nullptr`로 "없음"을 나타냄 |
| 가리키는 대상이 도중에 바뀐다 | 포인터 | 참조는 대상을 바꿀 수 없음 |
| 배열의 원소를 차례로 걸어간다 | 포인터 | `p + 1`, `p++`가 필요함 |
| 여러 대상을 배열이나 `vector`에 모은다 | 포인터 | 참조는 원소가 될 수 없음 |
| 동적 메모리를 가리킨다 | 포인터 | Chapter 10에서 다룸 |

기본은 참조이고, 참조로 할 수 없는 일이 있을 때 포인터를 씁니다. 함수의 선언을 읽는 사람에게도 이 선택이 정보가 됩니다. 매개변수가 `Monster&`이면 "반드시 몬스터를 넘겨야 한다", `Monster*`이면 "`nullptr`일 수도 있다"는 뜻으로 읽습니다.

다음 프로그램에는 두 경우가 함께 있습니다. 가장 약한 몬스터를 찾는 함수는 목록이 비어 있으면 돌려줄 몬스터가 없으므로 포인터를 돌려줍니다. 공격 함수는 대상 없이는 부를 수 없으므로 참조를 받습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

Monster* FindWeakest(vector<Monster>& monsters)
{
    if (monsters.empty())
    {
        return nullptr;
    }

    Monster* weakest = &monsters[0];
    for (Monster& m : monsters)
    {
        if (m.hp < weakest->hp)
        {
            weakest = &m;
        }
    }
    return weakest;
}

void Attack(Monster& target, int damage)
{
    target.hp -= damage;
    cout << target.name << "에게 " << damage << " 피해, 남은 HP " << target.hp << endl;
}

int main()
{
    vector<Monster> monsters = {{"Orc", 80, 12}, {"Slime", 30, 5}, {"Goblin", 45, 8}};
    vector<Monster> emptyField;

    Monster* target = FindWeakest(monsters);
    if (target != nullptr)
    {
        cout << "가장 약한 몬스터: " << target->name << endl;
        Attack(*target, 15);
    }

    target = FindWeakest(emptyField);
    if (target == nullptr)
    {
        cout << "빈 필드: 대상 없음" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
가장 약한 몬스터: Slime
Slime에게 15 피해, 남은 HP 15
빈 필드: 대상 없음
```

- `FindWeakest`의 반환형은 `Monster*`입니다. 빈 목록이면 `nullptr`을 돌려주고, 아니면 가장 HP가 낮은 원소의 주소를 돌려줍니다.
- 함수 안의 `weakest`는 반복하는 동안 가리키는 대상이 바뀝니다. 대상이 바뀌어야 하므로 참조가 아니라 포인터입니다.
- `for (Monster& m : monsters)`의 `m`은 원소 자체의 다른 이름이므로 `&m`은 `vector` 안에 있는 원소의 주소입니다. `for (Monster m : monsters)`로 쓰면 `m`이 복사본이 되어 `&m`이 곧 사라질 지역 변수의 주소가 됩니다.
- `Attack(*target, 15)`의 `*target`은 포인터가 가리키는 몬스터 자체입니다. 포인터를 참조 매개변수에 넘길 때는 이렇게 `*`를 붙이며, 그 전에 `nullptr`이 아닌지 검사합니다. `Attack(target, 15)`처럼 포인터를 그대로 넘기면 오류 C2664가 납니다.

포인터와 참조 사이를 오가는 방법은 두 가지뿐입니다.

| 가진 것 | 필요한 것 | 쓰는 식 |
|---|---|---|
| 포인터 `Monster* p` | 참조 | `*p` |
| 참조 또는 변수 `Monster& r` | 포인터 | `&r` |

### 09-9 포인터를 바꾸는 함수 `T*&`

함수가 호출한 쪽의 포인터 변수 자체를 바꿔야 할 때가 있습니다. "공격 대상을 골라 주는 함수"가 그런 경우입니다. 호출한 쪽의 `Monster* target`이 함수 호출 뒤에 다른 몬스터를 가리켜야 합니다.

포인터도 변수이므로 값으로 넘기면 복사됩니다. 함수 안에서 복사본에 주소를 넣어도 호출한 쪽의 포인터는 그대로입니다. C에서는 이 문제를 포인터의 주소를 넘기는 이중 포인터 `Monster**`로 풀었습니다. C++에서는 포인터를 참조로 받으면 됩니다. 세 가지를 한 프로그램에서 비교합니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

void SelectByValue(Monster* target, vector<Monster>& monsters, size_t index)
{
    target = &monsters[index];
}

void SelectByDoublePointer(Monster** target, vector<Monster>& monsters, size_t index)
{
    *target = &monsters[index];
}

void SelectByReference(Monster*& target, vector<Monster>& monsters, size_t index)
{
    target = &monsters[index];
}

void PrintTarget(const Monster* target)
{
    if (target == nullptr)
    {
        cout << "대상 없음" << endl;
        return;
    }
    cout << "대상 " << target->name << endl;
}

int main()
{
    vector<Monster> monsters = {{"Slime", 30, 5}, {"Goblin", 45, 8}, {"Orc", 80, 12}};
    Monster* target = nullptr;

    SelectByValue(target, monsters, 0);
    cout << "SelectByValue 뒤        : ";
    PrintTarget(target);

    SelectByDoublePointer(&target, monsters, 1);
    cout << "SelectByDoublePointer 뒤: ";
    PrintTarget(target);

    SelectByReference(target, monsters, 2);
    cout << "SelectByReference 뒤    : ";
    PrintTarget(target);
    return 0;
}
```

**실행 결과**

```text
SelectByValue 뒤        : 대상 없음
SelectByDoublePointer 뒤: 대상 Goblin
SelectByReference 뒤    : 대상 Orc
```

- `SelectByValue`의 매개변수 `target`은 `main`의 `target`을 복사한 다른 변수입니다. 함수 안에서 주소를 넣어도 `main`의 `target`은 `nullptr` 그대로입니다.
- `SelectByDoublePointer`는 `main`의 `target`이 있는 곳의 주소 `&target`을 받아 `*target = ...`으로 그 칸에 주소를 넣습니다. 동작하지만 호출할 때 `&`, 함수 안에서 `*`를 빠뜨리면 안 됩니다.
- `SelectByReference`의 매개변수 `Monster*& target`은 `main`의 `target`의 다른 이름입니다. 함수 안에서 평범하게 `target = ...`이라고 쓰면 `main`의 포인터가 바뀝니다.

`Monster*& target`도 오른쪽에서 왼쪽으로 읽습니다.

```text
Monster * & target
        │ │    └─ 변수 이름
        │ └────── target은 참조이다
        └──────── 참조하는 것은 Monster* (몬스터를 가리키는 포인터)
```

"`Monster*`에 대한 참조"입니다. `int& r`의 `int` 자리에 `Monster*`가 들어간 것과 같습니다. 순서를 바꾼 `Monster&*`는 "참조를 가리키는 포인터"가 되는데, 참조는 자기 주소가 없으므로 이런 자료형은 없습니다.

| | C의 이중 포인터 | C++의 포인터 참조 |
|---|---|---|
| 매개변수 | `Monster** target` | `Monster*& target` |
| 함수 안에서 포인터 바꾸기 | `*target = &monsters[i];` | `target = &monsters[i];` |
| 함수 안에서 멤버 읽기 | `(*target)->hp` | `target->hp` |
| 호출 | `Select(&target, ...)` | `Select(target, ...)` |
| `nullptr`로 되돌리기 | `*target = NULL;` | `target = nullptr;` |

**살아 있는 대상 고르기**

실제 쓰임에 가까운 예입니다. `SelectTarget`은 살아 있는 첫 몬스터를 대상으로 정하고, 모두 쓰러졌으면 대상을 `nullptr`로 만듭니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

void SelectTarget(Monster*& target, vector<Monster>& monsters)
{
    target = nullptr;
    for (Monster& m : monsters)
    {
        if (m.hp > 0)
        {
            target = &m;
            return;
        }
    }
}

int main()
{
    vector<Monster> monsters = {{"Slime", 30, 5}, {"Goblin", 45, 8}};
    Monster* target = nullptr;

    for (int turn = 1; turn <= 4; turn++)
    {
        SelectTarget(target, monsters);
        if (target == nullptr)
        {
            cout << turn << "턴: 남은 몬스터가 없습니다." << endl;
            break;
        }

        target->hp -= 30;
        if (target->hp < 0)
        {
            target->hp = 0;
        }
        cout << turn << "턴: " << target->name << " 공격, 남은 HP " << target->hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1턴: Slime 공격, 남은 HP 0
2턴: Goblin 공격, 남은 HP 15
3턴: Goblin 공격, 남은 HP 0
4턴: 남은 몬스터가 없습니다.
```

- 1턴에는 `Slime`이 대상이 됩니다. 2턴에는 `Slime`의 HP가 0이므로 `SelectTarget`이 `main`의 `target`을 `Goblin`으로 바꿉니다.
- 4턴에는 살아 있는 몬스터가 없어서 `target`이 `nullptr`이 되고, `main`은 그것을 검사해 반복을 끝냅니다.
- `SelectTarget`은 결과를 돌려주는 대신 호출한 쪽의 포인터를 직접 바꿉니다. 같은 일을 `Monster* SelectTarget(vector<Monster>& monsters)`처럼 포인터를 돌려주는 함수로도 만들 수 있습니다. 바꿀 포인터가 하나이고 다른 결과를 돌려줄 필요가 없다면 돌려주는 쪽이 호출하는 코드에서 더 잘 읽힙니다. `T*&`는 함수가 포인터를 바꾸면서 성공 여부 같은 다른 값도 돌려줘야 할 때나, 포인터 여러 개를 한꺼번에 바꿀 때 씁니다.

### 09-10 참조를 돌려주는 함수

함수의 반환형에도 `&`를 붙일 수 있습니다. 반환형이 `int`이면 함수는 값의 복사본을 돌려주고, `int&`이면 변수 자체를 돌려줍니다. 참조를 돌려주는 함수의 호출식은 그 변수의 다른 이름이 되므로 대입의 왼쪽에 쓸 수 있습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int& At(vector<int>& v, size_t i)
{
    return v[i];
}

int main()
{
    vector<int> scores = {80, 95, 70};

    At(scores, 2) = 100;
    At(scores, 0) += 5;
    cout << "At(scores, 1): " << At(scores, 1) << endl;

    int& last = At(scores, 2);
    last -= 1;

    for (int s : scores)
    {
        cout << s << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
At(scores, 1): 95
85 95 99
```

- `At(scores, 2)`는 `scores[2]` 자체입니다. 그래서 `At(scores, 2) = 100;`이 원소에 100을 넣고, `At(scores, 0) += 5;`가 첫 원소를 85로 만듭니다.
- 값을 읽을 때는 보통 함수처럼 씁니다. `At(scores, 1)`은 95입니다.
- `int& last = At(scores, 2);`로 돌려받은 참조를 참조 변수에 받으면 `last`가 `scores[2]`의 다른 이름이 됩니다. `last -= 1;`이 원소를 99로 바꿉니다.

반환형에서 `&`를 빼면 호출식에 대입할 수 없습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int AtCopy(vector<int>& v, size_t i)
{
    return v[i];
}

int main()
{
    vector<int> scores = {80, 95, 70};

    AtCopy(scores, 2) = 100;
    cout << scores[2] << endl;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(14): error C2106: '=': 왼쪽 피연산자는 l-value이어야 합니다.
```

`AtCopy`가 돌려주는 것은 70이라는 값의 복사본입니다. 변수가 아닌 값에는 대입할 수 없습니다. 메시지의 `l-value`는 "대입의 왼쪽에 올 수 있는 것", 곧 메모리에 자리가 있는 변수를 뜻합니다.

| 반환형 | 돌려주는 것 | `F() = 값;` | 돌려받은 것을 고치면 |
|---|---|---|---|
| `int` | 값의 복사본 | 오류 | 원본은 그대로 |
| `int&` | 변수 자체 | 가능 | 원본이 바뀜 |
| `const int&` | 읽기 전용으로 본 변수 자체 | 오류 | 고칠 수 없음 |

**구조체의 참조 돌려주기**

원소 하나를 골라 그 원소 자체를 돌려주는 함수에 잘 맞습니다. `GetBoss`는 HP가 가장 높은 몬스터를 돌려줍니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

Monster& GetBoss(vector<Monster>& monsters)
{
    size_t boss = 0;
    for (size_t i = 1; i < monsters.size(); i++)
    {
        if (monsters[i].hp > monsters[boss].hp)
        {
            boss = i;
        }
    }
    return monsters[boss];
}

int main()
{
    vector<Monster> monsters = {{"Goblin", 45, 8}, {"Dragon", 300, 30}, {"Orc", 80, 12}};

    GetBoss(monsters).hp -= 50;
    cout << "한 번 공격: " << monsters[1].name << " HP " << monsters[1].hp << endl;

    Monster& boss = GetBoss(monsters);
    boss.hp -= 50;
    cout << "참조로 받아 공격: " << monsters[1].hp << endl;

    Monster copied = GetBoss(monsters);
    copied.hp = 0;
    cout << "복사본을 0으로: 원본 " << monsters[1].hp << ", 복사본 " << copied.hp << endl;
    return 0;
}
```

**실행 결과**

```text
한 번 공격: Dragon HP 250
참조로 받아 공격: 200
복사본을 0으로: 원본 200, 복사본 0
```

- `GetBoss(monsters).hp -= 50;`은 돌려받은 몬스터의 멤버를 바로 고칩니다. `monsters[1]`인 `Dragon`의 HP가 250이 됩니다.
- `Monster& boss = GetBoss(monsters);`는 원소의 다른 이름을 만듭니다. `boss.hp`를 고치면 원소가 바뀝니다.
- `Monster copied = GetBoss(monsters);`는 받는 쪽이 참조가 아니므로 그 자리에서 복사가 일어납니다. `copied`를 고쳐도 원본은 200 그대로입니다. 함수가 참조를 돌려줘도 받는 변수에 `&`가 없으면 복사본이 됩니다.
- `GetBoss`는 반드시 몬스터 하나를 돌려줘야 하므로 빈 `vector`로 부르면 안 됩니다. "없을 수도 있음"을 돌려줘야 하는 함수는 09-8의 `FindWeakest`처럼 포인터를 돌려줍니다.

**`const` 참조 돌려주기**

읽기만 할 큰 값을 복사 없이 돌려줄 때는 `const` 참조를 돌려줍니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;
    int maxHp;
    int attack;
};

const string& GetName(const Player& p)
{
    return p.name;
}

string GetNameCopy(const Player& p)
{
    return p.name;
}

int main()
{
    Player arin = {"Arin", 120, 120, 15};

    const string& name = GetName(arin);
    string copied = GetNameCopy(arin);

    cout << name << " / " << copied << endl;
    cout << boolalpha;
    cout << "name이 원본과 같은 칸인가  : " << (&name == &arin.name) << endl;
    cout << "copied가 원본과 같은 칸인가: " << (&copied == &arin.name) << endl;
    return 0;
}
```

**실행 결과**

```text
Arin / Arin
name이 원본과 같은 칸인가  : true
copied가 원본과 같은 칸인가: false
```

- `GetName`은 `arin.name` 자체를 읽기 전용으로 돌려줍니다. `name`의 주소가 `arin.name`의 주소와 같으므로 글자가 복사되지 않았습니다.
- `GetNameCopy`는 `string`을 값으로 돌려주므로 글자를 복사한 새 `string`이 만들어집니다.
- `const` 참조이므로 `GetName(arin) = "Bora";`처럼 고치려 하면 컴파일 오류입니다.
- 매개변수 `p`가 `const Player&`이므로 그 멤버 `p.name`도 `const`입니다. 그래서 반환형이 `string&`이면 컴파일되지 않고, `const string&`이어야 합니다.

**`vector`와 `string`이 하는 일**

지금까지 써 온 `scores[2] = 100;`, `scores.front() = 1;` 같은 코드가 동작하는 이유가 바로 이것입니다. `vector`의 `[]`, `at`, `front`, `back`과 `string`의 `[]`는 원소의 참조를 돌려줍니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {80, 95, 70};
    string name = "Arin";

    scores.front() = 1;
    scores.back() += 5;
    scores.at(1) = 2;
    name[0] = 'E';

    int& middle = scores[1];
    middle *= 10;

    cout << scores[0] << " " << scores[1] << " " << scores[2] << endl;
    cout << name << endl;
    return 0;
}
```

**실행 결과**

```text
1 20 75
Erin
```

- `scores.front()`는 첫 원소의 참조, `scores.back()`은 마지막 원소의 참조를 돌려주므로 대입과 `+=`를 바로 쓸 수 있습니다.
- `int& middle = scores[1];`처럼 원소의 참조를 변수로 받아 둘 수도 있습니다.

### 09-11 댕글링 참조

참조를 돌려주는 함수에는 반드시 지켜야 할 규칙이 있습니다. 함수가 끝나면 사라지는 변수의 참조를 돌려주면 안 됩니다.

```cpp
#include <iostream>
using namespace std;

int& MakeDamage(int attack)
{
    int damage = attack * 2;
    return damage;
}

void PrintBanner()
{
    int a = 777;
    int b = 888;
    int c = 999;
    cout << "배너 번호 " << a + b + c << endl;
}

int main()
{
    int& damage = MakeDamage(15);

    cout << damage << endl;
    PrintBanner();
    cout << damage << endl;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(7): warning C4172: 지역 변수 또는 임시 : damage의 주소를 반환하는 중
```

![오류 목록 창에 경고 C4172가 표시된 화면](./img/09-ref-01-c4172.png)

**실행 결과(한 예)**

```text
30
배너 번호 2664
1991909408
```

- 컴파일러가 경고 C4172를 냅니다. 지역 변수 `damage`의 주소를 돌려주고 있다는 뜻입니다. 참조는 속으로 주소를 넘기므로 메시지에 "주소"라고 나옵니다. 경고이므로 프로그램은 만들어지고 실행됩니다.
- 첫 출력은 30입니다. 제대로 동작하는 것처럼 보이지만 우연입니다. `MakeDamage`가 끝난 직후에는 `damage`가 있던 칸의 내용이 아직 덮어쓰이지 않았을 뿐입니다.
- 다른 함수 `PrintBanner`를 부른 뒤 같은 `damage`를 출력하면 30이 아닌 엉뚱한 값이 나옵니다. `PrintBanner`의 지역 변수들이 같은 자리를 다시 썼기 때문입니다. `main`은 `damage`에 아무것도 대입하지 않았는데 값이 바뀌었습니다.
- 출력되는 값은 컴퓨터와 빌드 설정에 따라 다릅니다. 첫 출력부터 30이 아닐 수도 있습니다. 어떤 값이 나오든 이 프로그램은 잘못된 프로그램입니다.

지역 변수는 함수가 끝나면 사라집니다. `MakeDamage`가 돌려준 참조는 이미 사라진 변수를 가리킵니다. 이렇게 사라진 대상을 가리키는 참조를 **댕글링 참조**라고 하고, 사라진 대상의 주소를 든 포인터를 **댕글링 포인터**라고 합니다. C 과정에서 지역 변수의 주소를 돌려주면 안 된다고 한 것과 같은 규칙입니다.

```text
MakeDamage 실행 중                 MakeDamage가 끝난 뒤

스택                               스택
┌───────────────┐                  ┌───────────────┐
│ damage = 30   │ MakeDamage       │ 주인 없는 칸  │ ← main의 damage가 가리킴
├───────────────┤                  ├───────────────┤
│ main의 변수   │ main             │ main의 변수   │ main
└───────────────┘                  └───────────────┘
                                   다음에 부른 함수가 이 칸을 다시 씀
```

매개변수를 값으로 받은 경우도 같습니다. 값 매개변수는 함수 안의 지역 변수이므로 그 참조를 돌려주면 댕글링 참조가 됩니다.

```cpp
int& Larger(int a, int b)
{
    return a > b ? a : b;
}
```

`a`와 `b`는 호출한 쪽 변수의 복사본이고 함수가 끝나면 사라집니다.

**참조로 돌려줘도 되는 것**

돌려줘도 되는 것은 함수가 끝난 뒤에도 살아 있는 대상입니다.

| 돌려주는 대상 | 안전한가 | 이유 |
|---|---|---|
| 함수의 지역 변수 | 위험 | 함수가 끝나면 사라짐 |
| 값으로 받은 매개변수 | 위험 | 지역 변수와 같음 |
| 참조로 받은 매개변수 | 안전 | 호출한 쪽에 원본이 있음 |
| 참조로 받은 컨테이너의 원소 | 안전 | 컨테이너가 호출한 쪽에 있음 |
| 전역 변수, `static` 지역 변수 | 안전 | 프로그램이 끝날 때까지 있음 |

```cpp
#include <iostream>
#include <vector>
using namespace std;

int& Larger(int& a, int& b)
{
    return a > b ? a : b;
}

int& FirstScore(vector<int>& scores)
{
    return scores[0];
}

int& KillCount()
{
    static int count = 0;
    return count;
}

int main()
{
    int arinHp = 120;
    int boraHp = 90;
    vector<int> scores = {80, 95, 70};

    Larger(arinHp, boraHp) -= 50;
    cout << "arinHp: " << arinHp << ", boraHp: " << boraHp << endl;

    FirstScore(scores) = 100;
    cout << "scores[0]: " << scores[0] << endl;

    KillCount()++;
    KillCount()++;
    cout << "KillCount: " << KillCount() << endl;
    return 0;
}
```

**실행 결과**

```text
arinHp: 70, boraHp: 90
scores[0]: 100
KillCount: 2
```

- `Larger`는 참조로 받은 두 변수 가운데 큰 쪽을 돌려줍니다. 두 변수 모두 `main`에 있으므로 안전합니다. HP가 더 높은 `arinHp`가 50 줄었습니다.
- `FirstScore`는 참조로 받은 `vector`의 원소를 돌려줍니다.
- `KillCount`의 `count`는 `static` 지역 변수여서 함수가 끝나도 남아 있습니다.

**고치는 방법**

`MakeDamage`처럼 함수 안에서 새로 만든 값을 돌려줄 때는 참조가 아니라 값으로 돌려줍니다.

```cpp
#include <iostream>
using namespace std;

int MakeDamage(int attack)
{
    int damage = attack * 2;
    return damage;
}

void PrintBanner()
{
    int a = 777;
    int b = 888;
    int c = 999;
    cout << "배너 번호 " << a + b + c << endl;
}

int main()
{
    int damage = MakeDamage(15);

    cout << "damage: " << damage << endl;
    PrintBanner();
    cout << "damage: " << damage << endl;
    return 0;
}
```

**실행 결과**

```text
damage: 30
배너 번호 2664
damage: 30
```

값으로 돌려주면 `main`의 `damage`가 자기 칸에 30을 복사해 받으므로 다른 함수를 불러도 바뀌지 않습니다. 기준은 다음과 같습니다.

- 함수 안에서 새로 만든 값은 값으로 돌려줍니다. `string`, `vector`, 구조체도 마찬가지입니다.
- 이미 호출한 쪽에 있는 것 가운데 하나를 골라 돌려줄 때만 참조를 돌려줍니다.
- 경고 C4172가 보이면 무시하지 말고 반환형을 고칩니다.

### 09-12 `vector`와 무효가 되는 포인터

댕글링 포인터는 지역 변수에서만 생기지 않습니다. `vector`의 원소를 가리키는 포인터와 참조도 `vector`가 커지는 순간 댕글링이 될 수 있습니다.

Chapter 06에서 `vector`는 용량이 모자라면 더 큰 메모리를 새로 받아 원소를 모두 옮기고 옛 메모리를 돌려준다고 했습니다. 원소가 이사를 가면 이사 가기 전에 얻어 둔 주소는 더 이상 원소의 주소가 아닙니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

int main()
{
    vector<Monster> monsters = {{"Slime", 30, 5}, {"Goblin", 45, 8}};
    Monster* first = &monsters[0];

    cout << "추가 전 용량        : " << monsters.capacity() << endl;
    cout << "추가 전 &monsters[0]: " << &monsters[0] << endl;
    cout << "추가 전 first       : " << first << endl;

    monsters.push_back({"Orc", 80, 12});

    cout << "추가 후 용량        : " << monsters.capacity() << endl;
    cout << "추가 후 &monsters[0]: " << &monsters[0] << endl;
    cout << "추가 후 first       : " << first << endl;
    cout << boolalpha;
    cout << "first가 첫 원소를 가리키는가: " << (first == &monsters[0]) << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
추가 전 용량        : 2
추가 전 &monsters[0]: 000002A233881B30
추가 전 first       : 000002A233881B30
추가 후 용량        : 3
추가 후 &monsters[0]: 000002A233881E00
추가 후 first       : 000002A233881B30
first가 첫 원소를 가리키는가: false
```

- 추가하기 전에는 `first`와 `&monsters[0]`이 같습니다.
- 원소가 2개이고 용량도 2인 상태에서 `push_back`을 하면 자리가 없으므로 `vector`가 새 메모리로 이사합니다. 용량이 바뀌었고 `&monsters[0]`도 바뀌었습니다.
- `first`에는 옛 주소가 그대로 들어 있습니다. 그 자리는 `vector`가 이미 돌려준 메모리입니다.
- 이 프로그램은 주소만 출력하고 `first->hp`는 쓰지 않았습니다. 이 상태에서 `first->hp`를 읽거나 쓰면 결과를 알 수 없습니다. 옛 값이 보일 수도, 쓰레기 값이 보일 수도, 프로그램이 멈출 수도 있습니다.

```text
push_back 전                         push_back 후

first ──┐                            first ──┐
        ▼                                    ▼
      ┌───────┬────────┐                   ┌───────┬────────┐
      │ Slime │ Goblin │                   │ 돌려준 메모리  │
      └───────┴────────┘                   └───────┴────────┘
        ▲
monsters                             monsters
                                       │
                                       ▼
                                     ┌───────┬────────┬─────┐
                                     │ Slime │ Goblin │ Orc │
                                     └───────┴────────┴─────┘
```

참조도 똑같습니다. `Monster& boss = monsters[0];`으로 받아 둔 참조는 속으로 주소를 들고 있으므로 이사 뒤에는 댕글링 참조가 됩니다. 이렇게 전에 얻은 포인터나 참조를 더는 쓸 수 없게 되는 것을 "무효가 된다"고 말합니다.

| `vector`에 한 일 | 무효가 되는 포인터와 참조 |
|---|---|
| `push_back`으로 용량이 바뀜 | 모든 원소 |
| `push_back`을 했지만 용량이 그대로임 | 없음 |
| `insert`, `erase` | 그 위치와 그 뒤의 원소. 용량이 바뀌면 모든 원소 |
| `clear`, 크기를 줄이는 `resize` | 없어진 원소 |
| `reserve`로 용량이 바뀜 | 모든 원소 |

용량이 언제 바뀔지를 일일이 따지는 것은 실수하기 쉽습니다. 규칙은 간단하게 잡습니다. 원소를 넣거나 빼는 코드를 사이에 두고 원소의 포인터나 참조를 들고 있지 않습니다.

**고치는 방법 1: 인덱스를 들고 있기**

주소 대신 몇 번째 원소인지를 기억합니다. 원소가 이사해도 번호는 그대로입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

int main()
{
    vector<Monster> monsters = {{"Slime", 30, 5}, {"Dragon", 300, 30}};
    size_t bossIndex = 1;

    monsters.push_back({"Goblin", 45, 8});
    monsters.push_back({"Orc", 80, 12});
    monsters.push_back({"Slime", 30, 5});

    monsters[bossIndex].hp -= 100;
    cout << monsters[bossIndex].name << " HP " << monsters[bossIndex].hp << endl;
    cout << "몬스터 수: " << monsters.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Dragon HP 200
몬스터 수: 5
```

- `bossIndex`는 숫자 1일 뿐이므로 `push_back`이 몇 번 일어나도 `monsters[bossIndex]`는 지금 메모리의 둘째 원소를 찾습니다.
- 인덱스도 `erase`나 `insert`로 원소의 순서가 바뀌면 다른 원소를 가리키게 됩니다. 앞쪽 원소를 지웠다면 인덱스를 1 줄여야 합니다.

**고치는 방법 2: `reserve`로 자리를 먼저 잡기**

넣을 원소의 최대 개수를 알면 `reserve`로 용량을 먼저 확보합니다. 그 용량을 넘지 않는 동안에는 이사가 일어나지 않습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

int main()
{
    vector<Monster> monsters;
    monsters.reserve(10);
    monsters.push_back({"Slime", 30, 5});
    monsters.push_back({"Dragon", 300, 30});

    Monster* first = &monsters[0];
    Monster& boss = monsters[1];

    monsters.push_back({"Goblin", 45, 8});
    monsters.push_back({"Orc", 80, 12});
    monsters.push_back({"Slime", 30, 5});

    boss.hp -= 100;
    cout << boolalpha;
    cout << "용량: " << monsters.capacity() << endl;
    cout << "first가 첫 원소를 가리키는가: " << (first == &monsters[0]) << endl;
    cout << monsters[1].name << " HP " << monsters[1].hp << endl;
    return 0;
}
```

**실행 결과**

```text
용량: 10
first가 첫 원소를 가리키는가: true
Dragon HP 200
```

- 용량 10을 먼저 잡았으므로 원소 5개를 넣는 동안 이사가 없습니다. `first`는 여전히 첫 원소를 가리키고, `boss`로 고친 값이 `monsters[1]`에 반영됩니다.
- 원소가 11개가 되는 순간 이사가 일어나고 `first`와 `boss`는 무효가 됩니다. `reserve`는 넘지 않을 개수를 확실히 알 때만 쓰는 방법입니다.

09-8의 `FindWeakest`나 09-10의 `GetBoss`처럼 원소의 포인터나 참조를 돌려주는 함수도 같은 규칙을 따릅니다. 돌려받은 포인터와 참조는 그 자리에서 쓰고, `vector`에 원소를 넣거나 뺀 뒤에는 다시 찾습니다.

### 09-13 포인터를 담는 `vector`

참조는 `vector`의 원소가 될 수 없지만 포인터는 될 수 있습니다. `vector<Monster*>`는 몬스터 자체가 아니라 몬스터의 주소를 담는 `vector`입니다. 몬스터는 다른 곳에 그대로 있고, 그 가운데 몇을 골라 "선택된 대상 목록"을 만들 때 씁니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

int main()
{
    vector<Monster> monsters = {{"Slime", 30, 5}, {"Orc", 80, 12}, {"Goblin", 45, 8}, {"Dragon", 300, 30}};
    vector<Monster*> targets;

    for (Monster& m : monsters)
    {
        if (m.hp <= 50)
        {
            targets.push_back(&m);
        }
    }
    cout << "선택된 대상: " << targets.size() << "마리" << endl;

    for (size_t i = 0; i < targets.size(); i++)
    {
        targets[i]->hp -= 20;
    }

    for (Monster* t : targets)
    {
        cout << "대상 " << t->name << " HP " << t->hp << endl;
    }

    cout << "전체 목록:";
    for (const Monster& m : monsters)
    {
        cout << " " << m.name << " " << m.hp;
    }
    cout << endl;

    targets.clear();
    cout << "targets.clear() 뒤 몬스터 수: " << monsters.size() << endl;
    return 0;
}
```

**실행 결과**

```text
선택된 대상: 2마리
대상 Slime HP 10
대상 Goblin HP 25
전체 목록: Slime 10 Orc 80 Goblin 25 Dragon 300
targets.clear() 뒤 몬스터 수: 4
```

- `targets.push_back(&m);`은 HP가 50 이하인 몬스터의 주소를 담습니다. `m`이 참조이므로 `&m`은 `monsters` 안에 있는 원소의 주소입니다.
- `targets[i]`는 `Monster*`이므로 멤버는 `->`로 씁니다. `targets[i]->hp -= 20;`은 `monsters` 안의 원본을 바꿉니다. 전체 목록에서 `Slime`과 `Goblin`의 HP만 줄어든 것을 볼 수 있습니다.
- 범위 기반 for에서는 `for (Monster* t : targets)`처럼 원소의 자료형인 포인터로 받습니다.
- `targets.clear()`는 주소 목록만 비웁니다. 몬스터는 `monsters`가 가지고 있으므로 4마리 그대로입니다.

```text
targets                    monsters
┌────┬────┐                ┌───────┬─────┬────────┬────────┐
│ ●  │ ●  │                │ Slime │ Orc │ Goblin │ Dragon │
└─│──┴─│──┘                └───────┴─────┴────────┴────────┘
  │    │                       ▲                ▲
  └────│───────────────────────┘                │
       └────────────────────────────────────────┘
```

`vector<Monster>`와 `vector<Monster*>`의 차이는 다음과 같습니다.

| | `vector<Monster>` | `vector<Monster*>` |
|---|---|---|
| 담는 것 | 몬스터 자체 | 몬스터의 주소 |
| `push_back` | 몬스터를 복사해 넣음 | 주소만 넣음 |
| 멤버 접근 | `monsters[i].hp` | `targets[i]->hp` |
| 원소를 고치면 | 이 `vector` 안의 몬스터가 바뀜 | 다른 곳에 있는 원본이 바뀜 |
| 비우면 | 몬스터가 없어짐 | 주소 목록만 없어짐 |

주의할 점은 09-12와 이어집니다. `targets`가 담은 주소는 `monsters`의 원소 주소이므로, `targets`를 쓰는 동안 `monsters`에 원소를 넣거나 빼면 `targets` 안의 포인터가 무효가 됩니다. 원본 목록을 다 만든 뒤에 주소 목록을 만들고, 원본이 바뀌면 주소 목록을 다시 만듭니다.

### 09-14 `auto`와 포인터·참조

`auto`는 초기값을 보고 자료형을 정합니다. 초기값이 참조이거나 포인터일 때의 규칙은 따로 알아 두어야 합니다. 핵심은 한 줄입니다. `auto`만 쓰면 참조가 떨어져 나가 복사본이 되고, 참조로 받으려면 `auto&`라고 직접 적어야 합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int& ref = hp;

    auto a = ref;
    a = 1;
    cout << "auto a = ref;  a = 1 뒤 hp : " << hp << endl;

    auto& b = ref;
    b = 2;
    cout << "auto& b = ref; b = 2 뒤 hp : " << hp << endl;

    auto p = &hp;
    *p = 3;
    cout << "auto p = &hp;  *p = 3 뒤 hp: " << hp << endl;

    auto* q = &hp;
    *q = 4;
    cout << "auto* q = &hp; *q = 4 뒤 hp: " << hp << endl;

    const auto& c = hp;
    hp = 5;
    cout << "const auto& c = hp; hp = 5 뒤 c: " << c << endl;

    cout << "sizeof(a): " << sizeof(a) << ", sizeof(p): " << sizeof(p) << ", sizeof(q): " << sizeof(q) << endl;
    return 0;
}
```

**실행 결과**

```text
auto a = ref;  a = 1 뒤 hp : 100
auto& b = ref; b = 2 뒤 hp : 2
auto p = &hp;  *p = 3 뒤 hp: 3
auto* q = &hp; *q = 4 뒤 hp: 4
const auto& c = hp; hp = 5 뒤 c: 5
sizeof(a): 4, sizeof(p): 8, sizeof(q): 8
```

- `auto a = ref;`: `ref`가 `int&`여도 `a`는 `int`입니다. `hp`의 값을 복사한 새 변수이므로 `a = 1;`은 `hp`를 바꾸지 못합니다.
- `auto& b = ref;`: `&`를 적었으므로 `b`는 `int&`이고 `hp`의 다른 이름입니다. `b = 2;`가 `hp`를 바꿉니다.
- `auto p = &hp;`: 초기값 `&hp`가 `int*`이므로 `p`는 `int*`입니다. 포인터는 값 자체가 주소이므로 `auto`만 써도 포인터가 됩니다.
- `auto* q = &hp;`: `q`도 `int*`입니다. `auto p`와 결과는 같고, 읽는 사람에게 포인터라는 것을 드러내는 표기입니다.
- `const auto& c = hp;`: `c`는 `const int&`입니다. 복사하지 않고 읽기 전용으로 봅니다. `hp`를 5로 바꾸면 `c`로 읽는 값도 5입니다.

| 선언 | 초기값의 자료형 | 추론된 자료형 | 원본과의 관계 |
|---|---|---|---|
| `auto a = ref;` | `int&` | `int` | 복사본 |
| `auto& b = ref;` | `int&` | `int&` | 원본의 다른 이름 |
| `const auto& c = hp;` | `int` | `const int&` | 읽기 전용으로 보는 원본 |
| `auto p = &hp;` | `int*` | `int*` | 원본을 가리킴 |
| `auto* q = &hp;` | `int*` | `int*` | 원본을 가리킴 |

`auto*`와 `const auto&`는 맞지 않는 초기값이나 대입을 컴파일러가 잡아 줍니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;

    const auto& c = hp;
    c = 5;

    auto* x = hp;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(9): error C3892: 'c': const 한정된 'const int &' 형식의 변수에의 할당입니다.
main.cpp(11): error C3535: 'auto *'의 형식을 'int'에서 추론할 수 없습니다.
main.cpp(11): error C2440: '초기화 중': 'int'에서 '<error type> *'(으)로 변환할 수 없습니다.
main.cpp(11): note: 정수 계열 형식에서 포인터 형식으로 변환하려면 reinterpret_cast, C 스타일 캐스트 또는 괄호가 있는 함수 스타일 캐스트가 필요합니다.
```

- `c`는 `const int&`이므로 `c = 5;`가 오류입니다.
- `auto* x = hp;`는 포인터가 아닌 `int`로 초기화해서 오류입니다. `auto x = hp;`였다면 조용히 `int` 복사본이 되었을 것입니다. `auto*`라고 적어 두면 "여기는 포인터여야 한다"는 뜻을 컴파일러가 검사합니다.

**범위 기반 for와 함수의 반환값**

같은 규칙이 가장 자주 문제를 일으키는 곳은 범위 기반 for와 참조를 돌려주는 함수입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

Monster& GetBoss(vector<Monster>& monsters)
{
    size_t boss = 0;
    for (size_t i = 1; i < monsters.size(); i++)
    {
        if (monsters[i].hp > monsters[boss].hp)
        {
            boss = i;
        }
    }
    return monsters[boss];
}

void PrintHp(const vector<Monster>& monsters)
{
    for (const auto& m : monsters)
    {
        cout << m.name << " " << m.hp << "  ";
    }
    cout << endl;
}

int main()
{
    vector<Monster> monsters = {{"Slime", 30, 5}, {"Dragon", 300, 30}, {"Goblin", 45, 8}};

    for (auto m : monsters)
    {
        m.hp = 0;
    }
    cout << "auto m       : ";
    PrintHp(monsters);

    for (auto& m : monsters)
    {
        m.hp -= 10;
    }
    cout << "auto& m      : ";
    PrintHp(monsters);

    vector<Monster*> targets = {&monsters[0], &monsters[2]};
    for (auto* t : targets)
    {
        t->hp -= 5;
    }
    cout << "auto* t      : ";
    PrintHp(monsters);

    auto copied = GetBoss(monsters);
    copied.hp = 1;
    cout << "auto copied  : ";
    PrintHp(monsters);

    auto& boss = GetBoss(monsters);
    boss.hp = 1;
    cout << "auto& boss   : ";
    PrintHp(monsters);
    return 0;
}
```

**실행 결과**

```text
auto m       : Slime 30  Dragon 300  Goblin 45
auto& m      : Slime 20  Dragon 290  Goblin 35
auto* t      : Slime 15  Dragon 290  Goblin 30
auto copied  : Slime 15  Dragon 290  Goblin 30
auto& boss   : Slime 15  Dragon 1  Goblin 30
```

- `for (auto m : monsters)`의 `m`은 원소의 복사본입니다. `m.hp = 0;`은 복사본만 바꾸므로 원본은 그대로입니다.
- `for (auto& m : monsters)`의 `m`은 원소 자체입니다. 모든 원소의 HP가 10씩 줄었습니다.
- `targets`의 원소는 `Monster*`입니다. `for (auto* t : targets)`의 `t`는 `Monster*`이고, `t->hp`로 원본을 바꿉니다. `for (auto t : targets)`로 써도 `t`는 포인터이지만, `auto*`라고 쓰면 포인터를 도는 반복문이라는 것이 드러납니다.
- `GetBoss`는 `Monster&`를 돌려주지만 `auto copied = GetBoss(monsters);`의 `copied`는 `Monster`입니다. 복사본을 1로 바꿔도 `Dragon`은 290 그대로입니다.
- `auto& boss = GetBoss(monsters);`로 받아야 원본이 바뀝니다.

원본을 고치려고 한 코드가 아무 효과가 없다면 `auto` 뒤에 `&`가 빠졌는지 먼저 확인합니다.

| 하려는 일 | 쓰는 모양 |
|---|---|
| 복사본을 받아 따로 쓰기 | `auto x = ...;` |
| 원본을 고치기 | `auto& x = ...;` |
| 복사 없이 읽기만 하기 | `const auto& x = ...;` |
| 주소를 받기 | `auto* p = ...;` |

### 09-15 함수 포인터와 `using`

함수의 주소를 담는 함수 포인터도 C와 같은 방식으로 동작합니다. C에서는 선언이 복잡해서 `typedef`로 이름을 붙여 썼습니다.

```c
void (*skill)(Monster *);            /* 함수 포인터 변수 skill */
typedef void (*Skill)(Monster *);    /* 함수 포인터 자료형에 Skill이라는 이름 붙이기 */
```

`typedef` 선언은 새 이름 `Skill`이 선언 한가운데에 끼어 있어서 읽기 어렵습니다. C++에서는 Chapter 02의 타입 별칭 `using`으로 씁니다. 새 이름이 왼쪽에, 자료형이 오른쪽에 옵니다.

```cpp
using Skill = void (*)(Monster&);
```

```text
using Skill = void (*)(Monster&);
        │      │    │      └─ 매개변수: Monster&
        │      │    └──────── 포인터
        │      └───────────── 반환형: void
        └──────────────────── 새 이름
```

"`Skill`은 `Monster&`를 받고 아무것도 돌려주지 않는 함수를 가리키는 포인터"입니다. 변수 이름이 들어갈 자리를 비워 두고 `(*)`만 남긴 모양입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

using Skill = void (*)(Monster&);

void Slash(Monster& target)
{
    target.hp -= 15;
    cout << "베기! " << target.name << "에게 15 피해" << endl;
}

void Fireball(Monster& target)
{
    target.hp -= 30;
    cout << "화염구! " << target.name << "에게 30 피해" << endl;
}

int main()
{
    Monster orc = {"Orc", 80, 12};

    void (*rawSkill)(Monster&) = Slash;
    Skill skill = Fireball;
    Skill empty = nullptr;

    rawSkill(orc);
    skill(orc);

    if (empty == nullptr)
    {
        cout << "빈 스킬 칸입니다." << endl;
    }

    skill = Slash;
    skill(orc);
    cout << orc.name << " HP " << orc.hp << endl;
    return 0;
}
```

**실행 결과**

```text
베기! Orc에게 15 피해
화염구! Orc에게 30 피해
빈 스킬 칸입니다.
베기! Orc에게 15 피해
Orc HP 20
```

- `void (*rawSkill)(Monster&) = Slash;`와 `Skill skill = Fireball;`은 같은 자료형의 변수를 만듭니다. 별칭을 쓴 쪽이 보통 변수 선언처럼 읽힙니다.
- 함수 이름 `Slash`는 그 함수의 주소입니다. 함수 포인터에 넣은 뒤에는 `skill(orc)`처럼 함수 이름 대신 변수 이름으로 호출합니다.
- 함수 포인터도 포인터이므로 `nullptr`을 넣을 수 있고, 호출하기 전에 검사할 수 있습니다. `nullptr`인 함수 포인터를 호출하면 프로그램이 멈춥니다.
- `skill = Slash;`로 가리키는 함수를 바꾸면 같은 `skill(orc)`가 다른 함수를 실행합니다.

| | C의 `typedef` | C++의 `using` |
|---|---|---|
| 별칭 만들기 | `typedef void (*Skill)(Monster *);` | `using Skill = void (*)(Monster&);` |
| 변수 선언 | `Skill skill = Slash;` | `Skill skill = Slash;` |
| 호출 | `skill(&orc);` | `skill(orc);` |

`typedef`는 C++에서도 쓸 수 있지만, 이 과정은 `using`을 씁니다.

**스킬 표**

별칭이 있으면 함수 포인터의 배열도 `int` 배열처럼 선언할 수 있습니다. 메뉴 번호로 스킬을 고르는 프로그램에서 `if`나 `switch`로 번호마다 갈라 쓰는 대신 표에서 꺼내 호출합니다. 실행하고 `2`를 입력합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

using Skill = void (*)(Monster&);

void Slash(Monster& target)
{
    target.hp -= 15;
    cout << "베기! " << target.name << "에게 15 피해" << endl;
}

void Fireball(Monster& target)
{
    target.hp -= 30;
    cout << "화염구! " << target.name << "에게 30 피해" << endl;
}

void Poison(Monster& target)
{
    target.hp -= 8;
    cout << "독! " << target.name << "에게 8 피해" << endl;
}

int main()
{
    Skill skills[3] = {Slash, Fireball, Poison};
    Monster orc = {"Orc", 80, 12};
    int choice = 0;

    cout << "스킬 번호(1: 베기, 2: 화염구, 3: 독): ";
    cin >> choice;

    if (choice < 1 || choice > 3)
    {
        cout << "없는 스킬입니다." << endl;
        return 0;
    }

    Skill selected = skills[choice - 1];
    selected(orc);
    cout << orc.name << " HP " << orc.hp << endl;
    return 0;
}
```

**실행 결과**

```text
스킬 번호(1: 베기, 2: 화염구, 3: 독): 2
화염구! Orc에게 30 피해
Orc HP 50
```

- `Skill skills[3] = {Slash, Fireball, Poison};`은 함수 주소 3개를 담은 배열입니다.
- 입력한 번호에서 1을 빼 인덱스로 쓰고, 범위를 벗어난 번호는 배열을 읽기 전에 걸러 냅니다.
- 스킬을 하나 더 만들면 함수를 추가하고 표에 이름을 하나 더 적으면 됩니다. 호출하는 코드 `selected(orc);`는 바뀌지 않습니다.

`vector`에도 담을 수 있습니다. 실행할 스킬을 순서대로 넣어 두면 연속기가 됩니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

using Skill = void (*)(Monster&);

void Slash(Monster& target)
{
    target.hp -= 15;
    cout << "베기! " << target.name << "에게 15 피해" << endl;
}

void Fireball(Monster& target)
{
    target.hp -= 30;
    cout << "화염구! " << target.name << "에게 30 피해" << endl;
}

int main()
{
    Monster orc = {"Orc", 80, 12};
    vector<Skill> combo;

    combo.push_back(Slash);
    combo.push_back(Slash);
    combo.push_back(Fireball);

    for (Skill skill : combo)
    {
        skill(orc);
    }
    cout << orc.name << " HP " << orc.hp << endl;
    return 0;
}
```

**실행 결과**

```text
베기! Orc에게 15 피해
베기! Orc에게 15 피해
화염구! Orc에게 30 피해
Orc HP 20
```

`vector<Skill>`은 `push_back`으로 스킬을 실행 중에 늘릴 수 있습니다. 반복문은 담긴 순서대로 함수를 호출합니다.

함수를 그 자리에서 바로 만들어 넘기는 람다와, 함수 포인터보다 더 많은 것을 담을 수 있는 `std::function`은 Chapter 19에서 다룹니다.

### 09-16 종합: 타깃 시스템

파티와 몬스터를 `vector`에 두고 턴마다 대상을 골라 싸우는 프로그램입니다. 지금까지 다룬 것이 모두 들어 있습니다.

| 함수 | 선언 | 쓰인 것 |
|---|---|---|
| `FindWeakest` | `Monster* FindWeakest(vector<Monster>& monsters)` | 없으면 `nullptr`을 돌려주는 포인터 |
| `SelectTarget` | `void SelectTarget(Monster*& target, vector<Monster>& monsters)` | 호출한 쪽의 포인터를 바꾸는 `T*&` |
| `GetBoss` | `Monster& GetBoss(vector<Monster>& monsters)` | 원소 자체를 돌려주는 참조 |
| `FindWounded` | `Player* FindWounded(vector<Player>& party)` | 치료할 사람이 없으면 `nullptr` |
| `Slash`, `PowerStrike` | `void (const Player&, Monster&)` | `Skill` 표에 담는 함수 |

전투하는 동안에는 두 `vector`에 원소를 넣거나 빼지 않습니다. 쓰러진 몬스터는 지우지 않고 HP를 0으로 둡니다. 그래서 `target`이 든 주소가 전투가 끝날 때까지 유효합니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int hp;
    int maxHp;
    int attack;
};

struct Monster
{
    string name;
    int hp;
    int attack;
};

using Skill = void (*)(const Player&, Monster&);

void Slash(const Player& user, Monster& target)
{
    target.hp -= user.attack;
    cout << user.name << "의 베기! " << target.name << "에게 " << user.attack << " 피해" << endl;
}

void PowerStrike(const Player& user, Monster& target)
{
    target.hp -= user.attack * 2;
    cout << user.name << "의 강타! " << target.name << "에게 " << user.attack * 2 << " 피해" << endl;
}

Monster* FindWeakest(vector<Monster>& monsters)
{
    Monster* weakest = nullptr;
    for (Monster& m : monsters)
    {
        if (m.hp > 0 && (weakest == nullptr || m.hp < weakest->hp))
        {
            weakest = &m;
        }
    }
    return weakest;
}

void SelectTarget(Monster*& target, vector<Monster>& monsters)
{
    if (target != nullptr && target->hp > 0)
    {
        return;
    }
    target = FindWeakest(monsters);
}

Monster& GetBoss(vector<Monster>& monsters)
{
    size_t boss = 0;
    for (size_t i = 1; i < monsters.size(); i++)
    {
        if (monsters[i].hp > monsters[boss].hp)
        {
            boss = i;
        }
    }
    return monsters[boss];
}

Player* FindWounded(vector<Player>& party)
{
    Player* wounded = nullptr;
    for (Player& p : party)
    {
        if (p.hp < p.maxHp && (wounded == nullptr || p.hp < wounded->hp))
        {
            wounded = &p;
        }
    }
    return wounded;
}

int main()
{
    vector<Player> party = {{"Arin", 120, 120, 15}, {"Bora", 90, 90, 22}};
    vector<Monster> monsters = {{"Goblin", 45, 8}, {"Slime", 30, 5}, {"Orc", 80, 12}};
    Skill skills[2] = {Slash, PowerStrike};
    Monster* target = nullptr;

    for (int turn = 1; turn <= 10; turn++)
    {
        cout << "[" << turn << "턴]" << endl;
        for (size_t i = 0; i < party.size(); i++)
        {
            SelectTarget(target, monsters);
            if (target == nullptr)
            {
                break;
            }
            Skill skill = skills[(turn + i) % 2];
            skill(party[i], *target);
            if (target->hp <= 0)
            {
                target->hp = 0;
                cout << target->name << " 쓰러짐" << endl;
            }
        }

        SelectTarget(target, monsters);
        if (target == nullptr)
        {
            cout << "모든 몬스터를 쓰러뜨렸습니다." << endl;
            break;
        }

        Monster& boss = GetBoss(monsters);
        Player& victim = party[turn % party.size()];
        victim.hp -= boss.attack;
        cout << boss.name << "의 반격! " << victim.name << "에게 " << boss.attack << " 피해" << endl;

        Player* wounded = FindWounded(party);
        if (wounded != nullptr)
        {
            wounded->hp += 5;
            cout << wounded->name << " 회복, HP " << wounded->hp << "/" << wounded->maxHp << endl;
        }
    }

    for (const auto& p : party)
    {
        cout << p.name << " HP " << p.hp << "/" << p.maxHp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[1턴]
Arin의 강타! Slime에게 30 피해
Slime 쓰러짐
Bora의 베기! Goblin에게 22 피해
Orc의 반격! Bora에게 12 피해
Bora 회복, HP 83/90
[2턴]
Arin의 베기! Goblin에게 15 피해
Bora의 강타! Goblin에게 44 피해
Goblin 쓰러짐
Orc의 반격! Arin에게 12 피해
Bora 회복, HP 88/90
[3턴]
Arin의 강타! Orc에게 30 피해
Bora의 베기! Orc에게 22 피해
Orc의 반격! Bora에게 12 피해
Bora 회복, HP 81/90
[4턴]
Arin의 베기! Orc에게 15 피해
Bora의 강타! Orc에게 44 피해
Orc 쓰러짐
모든 몬스터를 쓰러뜨렸습니다.
Arin HP 108/120
Bora HP 81/90
```

- `target`은 `nullptr`로 시작합니다. `SelectTarget`은 대상이 없거나 대상이 쓰러졌을 때만 `FindWeakest`로 새 대상을 찾아 `main`의 `target`을 바꿉니다. 대상이 살아 있으면 그대로 둡니다.
- `FindWeakest`는 살아 있는 몬스터 가운데 HP가 가장 낮은 것의 주소를 돌려주고, 모두 쓰러졌으면 `nullptr`을 돌려줍니다. `main`은 `target == nullptr`로 전투가 끝났는지 판단합니다.
- `skills[(turn + i) % 2]`로 표에서 스킬을 꺼냅니다. 턴과 순서에 따라 베기와 강타가 번갈아 나옵니다. `skill(party[i], *target)`의 `*target`은 포인터가 가리키는 몬스터를 참조 매개변수에 넘깁니다.
- `GetBoss`는 HP가 가장 높은 몬스터 자체를 돌려줍니다. 이 줄에 왔을 때는 살아 있는 몬스터가 적어도 하나 있으므로 참조를 돌려줘도 됩니다.
- `Player& victim = party[turn % party.size()];`는 원소의 다른 이름입니다. `victim.hp`를 줄이면 `party` 안의 원소가 바뀝니다.
- `FindWounded`는 HP가 깎인 파티원 가운데 HP가 가장 낮은 사람의 주소를 돌려줍니다. 모두 최대 HP이면 `nullptr`이므로 검사한 뒤 회복시킵니다.

`new`로 만든 메모리를 가리키는 포인터와 스마트 포인터는 Chapter 10에서 다룹니다.

## 연습문제

주소와 크기가 나오는 출력은 Visual Studio x64 기준입니다. 구조체가 필요한 문제는 문제에 적힌 멤버를 가진 구조체를 직접 정의합니다.

### 쉬움

#### 1. 주소와 값 출력하기

`int gold = 500;`을 가리키는 포인터 `p`를 만드세요. `*p`의 값과 `p == &gold`의 결과를 출력한 뒤, `*p`에 250을 더하고 `gold`를 출력하세요. 비교 결과는 `true`나 `false`로 나오게 합니다.

**입력 예**

없음

**출력 예**

```text
*p: 500
p == &gold: true
gold: 750
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int gold = 500;
    int* p = &gold;

    cout << boolalpha;
    cout << "*p: " << *p << endl;
    cout << "p == &gold: " << (p == &gold) << endl;

    *p += 250;
    cout << "gold: " << gold << endl;
    return 0;
}
```

`p == &gold`는 `<<`보다 우선순위가 낮으므로 괄호로 묶습니다.

</details>

#### 2. 널 검사 뒤 쓰기

함수 `void PrintHp(const int* hp)`를 만드세요. `hp`가 `nullptr`이면 `HP 정보 없음`을, 아니면 `HP 값`을 출력합니다. `main`에서 `int hp = 75;`의 주소로 한 번, `nullptr`로 한 번 호출하세요.

**입력 예**

없음

**출력 예**

```text
HP 75
HP 정보 없음
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

void PrintHp(const int* hp)
{
    if (hp == nullptr)
    {
        cout << "HP 정보 없음" << endl;
        return;
    }
    cout << "HP " << *hp << endl;
}

int main()
{
    int hp = 75;

    PrintHp(&hp);
    PrintHp(nullptr);
    return 0;
}
```

`nullptr` 검사를 역참조 `*hp`보다 먼저 합니다.

</details>

#### 3. 포인터와 참조 따라가기

다음 프로그램의 출력을 실행하기 전에 예상해 적고, 실행해서 확인하세요.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a = 10;
    int b = 20;
    int* p = &a;
    int& r = b;

    *p = 30;
    r = a;
    p = &b;
    *p += 5;
    r++;

    cout << "a: " << a << ", b: " << b << ", *p: " << *p << ", r: " << r << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

`a: 값, b: 값, *p: 값, r: 값` 모양의 한 줄이 출력됩니다.

<details><summary>정답</summary>

**실행 결과**

```text
a: 30, b: 36, *p: 36, r: 36
```

| 줄 | `p`가 가리키는 것 | `a` | `b` |
|---|---|---|---|
| 처음 | `a` | 10 | 20 |
| `*p = 30;` | `a` | 30 | 20 |
| `r = a;` | `a` | 30 | 30 |
| `p = &b;` | `b` | 30 | 30 |
| `*p += 5;` | `b` | 30 | 35 |
| `r++;` | `b` | 30 | 36 |

`r = a;`는 `r`이 `a`의 다른 이름이 되는 것이 아니라 `b`에 `a`의 값을 넣습니다. `p = &b;`는 포인터가 가리키는 대상을 바꿉니다. 마지막에는 `*p`와 `r`이 모두 `b`입니다.

</details>

#### 4. 값을 찾아 포인터 돌려주기

함수 `int* Find(vector<int>& v, int value)`를 만드세요. `v`에서 `value`와 같은 첫 원소의 주소를 돌려주고, 없으면 `nullptr`을 돌려줍니다. `main`에서는 `{15, 22, 8, 30}`에서 입력받은 값을 찾아, 있으면 그 원소를 0으로 바꾸고 전체를 출력하고, 없으면 `없음`을 출력하세요.

**입력 예**

```text
8
```

**출력 예**

```text
15 22 0 30
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int* Find(vector<int>& v, int value)
{
    for (int& x : v)
    {
        if (x == value)
        {
            return &x;
        }
    }
    return nullptr;
}

int main()
{
    vector<int> damages = {15, 22, 8, 30};
    int value = 0;

    cin >> value;

    int* found = Find(damages, value);
    if (found == nullptr)
    {
        cout << "없음" << endl;
        return 0;
    }

    *found = 0;
    for (int d : damages)
    {
        cout << d << " ";
    }
    cout << endl;
    return 0;
}
```

`for (int& x : v)`의 `x`는 원소 자체이므로 `&x`가 원소의 주소입니다. `for (int x : v)`로 쓰면 복사본의 주소를 돌려주게 됩니다. `7`을 입력하면 `없음`이 출력됩니다.

</details>

#### 5. 최고 점수의 주소

함수 `const int* FindMax(const vector<int>& scores)`를 만드세요. 가장 큰 원소의 주소를 돌려주고, `scores`가 비어 있으면 `nullptr`을 돌려줍니다. `main`에서는 개수 n과 점수 n개를 입력받아 `최고 점수: 값`을 출력하고, n이 0이면 `점수 없음`을 출력하세요.

**입력 예**

```text
4
80 95 70 100
```

**출력 예**

```text
최고 점수: 100
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

const int* FindMax(const vector<int>& scores)
{
    if (scores.empty())
    {
        return nullptr;
    }

    const int* best = &scores[0];
    for (const int& s : scores)
    {
        if (s > *best)
        {
            best = &s;
        }
    }
    return best;
}

int main()
{
    vector<int> scores;
    int n = 0;

    cin >> n;
    for (int i = 0; i < n; i++)
    {
        int score = 0;
        cin >> score;
        scores.push_back(score);
    }

    const int* best = FindMax(scores);
    if (best == nullptr)
    {
        cout << "점수 없음" << endl;
    }
    else
    {
        cout << "최고 점수: " << *best << endl;
    }
    return 0;
}
```

`scores`가 `const` 참조이므로 원소의 주소는 `const int*`입니다. `best`는 반복하는 동안 가리키는 대상이 바뀌므로 참조가 아니라 포인터입니다. `FindMax`는 입력을 모두 받은 뒤에 부르므로 돌려받은 포인터가 무효가 되지 않습니다. `0`을 입력하면 `점수 없음`이 출력됩니다.

</details>

### 보통

#### 6. 큰 쪽을 깎기

두 변수 가운데 값이 큰 쪽의 참조를 돌려주는 함수 `int& Larger(int& a, int& b)`를 만드세요. 두 값이 같으면 `b`를 돌려줍니다. 두 파티원의 HP를 입력받아 `Larger(arinHp, boraHp) -= 10;`을 세 번 실행하고 두 HP를 출력하세요.

**입력 예**

```text
100 95
```

**출력 예**

```text
Arin 80, Bora 85
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int& Larger(int& a, int& b)
{
    if (a > b)
    {
        return a;
    }
    return b;
}

int main()
{
    int arinHp = 0;
    int boraHp = 0;

    cin >> arinHp >> boraHp;

    for (int i = 0; i < 3; i++)
    {
        Larger(arinHp, boraHp) -= 10;
    }
    cout << "Arin " << arinHp << ", Bora " << boraHp << endl;
    return 0;
}
```

첫 번째에는 100인 `arinHp`가 90이 되고, 두 번째에는 95인 `boraHp`가 85가 되고, 세 번째에는 90인 `arinHp`가 80이 됩니다. 호출할 때마다 그 순간 큰 쪽의 변수 자체가 돌아오므로 호출식에 바로 `-=`를 쓸 수 있습니다. 매개변수를 `int a, int b`로 받으면 복사본의 참조를 돌려주는 댕글링 참조가 됩니다.

</details>

#### 7. 댕글링 참조 고치기

다음 프로그램은 지역 변수의 참조를 돌려줍니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

string& MakeTitle(const string& name, int level)
{
    string title = name + " Lv." + to_string(level);
    return title;
}

int main()
{
    string& title = MakeTitle("Arin", 7);

    cout << title << endl;
    return 0;
}
```

**컴파일 결과**

```text
main.cpp(8): warning C4172: 지역 변수 또는 임시 : title의 주소를 반환하는 중
```

같은 출력을 내도록 세 가지 방법으로 고치세요.

1. 값으로 돌려준다.
2. 결과를 담을 `string`을 참조 매개변수로 받는다.
3. `static` 지역 변수에 담아 그 참조를 돌려준다.

**입력 예**

없음

**출력 예**

```text
Arin Lv.7
```

<details><summary>정답</summary>

방법 1: 값으로 돌려줍니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

string MakeTitle(const string& name, int level)
{
    string title = name + " Lv." + to_string(level);
    return title;
}

int main()
{
    string title = MakeTitle("Arin", 7);

    cout << title << endl;
    return 0;
}
```

방법 2: 호출한 쪽의 `string`을 참조로 받아 거기에 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

void MakeTitle(const string& name, int level, string& title)
{
    title = name + " Lv." + to_string(level);
}

int main()
{
    string title;

    MakeTitle("Arin", 7, title);
    cout << title << endl;
    return 0;
}
```

방법 3: `static` 지역 변수는 함수가 끝나도 남아 있으므로 그 참조를 돌려줄 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

const string& MakeTitle(const string& name, int level)
{
    static string title;
    title = name + " Lv." + to_string(level);
    return title;
}

int main()
{
    const string& title = MakeTitle("Arin", 7);

    cout << title << endl;
    return 0;
}
```

보통은 방법 1을 씁니다. 방법 3은 `static` 변수가 하나뿐이어서, `MakeTitle`을 다시 부르면 전에 돌려받은 참조로 읽는 내용도 함께 바뀝니다. 두 캐릭터의 칭호를 참조로 받아 두면 둘 다 나중에 만든 칭호가 됩니다.

</details>

#### 8. HP가 절반 이하인 파티원 치료하기

멤버가 `string name; int hp; int maxHp;`인 구조체 `Player`가 있고, 파티는 `Arin 50/120`, `Bora 80/90`, `Cain 30/100`, `Dana 100/100`입니다. HP가 최대 HP의 절반 이하인 파티원의 주소를 `vector<Player*>`에 모으는 함수 `vector<Player*> FindWeak(vector<Player>& party)`를 만드세요. `main`에서 모은 대상의 수를 출력하고, 포인터를 통해 대상의 HP를 20씩 올린 뒤 파티 전체를 출력하세요.

**입력 예**

없음

**출력 예**

```text
치료 대상: 2명
Arin HP 70/120
Bora HP 80/90
Cain HP 50/100
Dana HP 100/100
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int hp;
    int maxHp;
};

vector<Player*> FindWeak(vector<Player>& party)
{
    vector<Player*> weak;
    for (Player& p : party)
    {
        if (p.hp * 2 <= p.maxHp)
        {
            weak.push_back(&p);
        }
    }
    return weak;
}

int main()
{
    vector<Player> party = {{"Arin", 50, 120}, {"Bora", 80, 90}, {"Cain", 30, 100}, {"Dana", 100, 100}};

    vector<Player*> weak = FindWeak(party);
    cout << "치료 대상: " << weak.size() << "명" << endl;

    for (Player* p : weak)
    {
        p->hp += 20;
    }

    for (const Player& p : party)
    {
        cout << p.name << " HP " << p.hp << "/" << p.maxHp << endl;
    }
    return 0;
}
```

`weak`는 주소만 담고 있으므로 `p->hp += 20;`이 `party` 안의 원본을 바꿉니다. 함수 안에서 만든 `weak`는 값으로 돌려줍니다. 담긴 주소는 `main`의 `party` 원소를 가리키므로 함수가 끝나도 유효합니다. `weak`를 쓰는 동안 `party`에 원소를 넣거나 빼지 않습니다.

</details>

### 어려움

#### 9. 이중 포인터 코드를 참조로 다시 쓰기

다음은 이중 포인터를 쓴 C 프로그램입니다. `select_target`은 호출한 쪽의 포인터가 `hp[index]`를 가리키게 하고 인덱스가 범위를 벗어나면 `NULL`로 만듭니다. `swap_str`은 두 문자열 포인터를 맞바꿉니다.

```c
#include <stdio.h>

void select_target(int **target, int *hp, int n, int index)
{
    if (index >= 0 && index < n)
    {
        *target = &hp[index];
    }
    else
    {
        *target = NULL;
    }
}

void swap_str(const char **a, const char **b)
{
    const char *temp = *a;
    *a = *b;
    *b = temp;
}

int main(void)
{
    int hp[3] = {30, 45, 80};
    int *target = NULL;
    const char *first = "Red";
    const char *second = "Blue";

    select_target(&target, hp, 3, 1);
    if (target != NULL)
    {
        *target -= 20;
    }
    printf("hp[1] = %d\n", hp[1]);

    select_target(&target, hp, 3, 7);
    if (target == NULL)
    {
        printf("no target\n");
    }

    swap_str(&first, &second);
    printf("%s %s\n", first, second);
    return 0;
}
```

이 프로그램을 C++로 다시 쓰세요. 조건은 다음과 같습니다.

- 이중 포인터 대신 포인터의 참조 `T*&`를 씁니다.
- `hp`는 `vector<int>`로 바꾸고 길이 매개변수 `n`을 없앱니다.
- `NULL`은 `nullptr`로, `printf`는 `cout`으로 바꿉니다.
- 함수 이름은 `SelectTarget`, `SwapStr`로 합니다.

**입력 예**

없음

**출력 예**

```text
hp[1] = 25
no target
Blue Red
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

void SelectTarget(int*& target, vector<int>& hp, int index)
{
    if (index >= 0 && index < static_cast<int>(hp.size()))
    {
        target = &hp[index];
    }
    else
    {
        target = nullptr;
    }
}

void SwapStr(const char*& a, const char*& b)
{
    const char* temp = a;
    a = b;
    b = temp;
}

int main()
{
    vector<int> hp = {30, 45, 80};
    int* target = nullptr;
    const char* first = "Red";
    const char* second = "Blue";

    SelectTarget(target, hp, 1);
    if (target != nullptr)
    {
        *target -= 20;
    }
    cout << "hp[1] = " << hp[1] << endl;

    SelectTarget(target, hp, 7);
    if (target == nullptr)
    {
        cout << "no target" << endl;
    }

    SwapStr(first, second);
    cout << first << " " << second << endl;
    return 0;
}
```

| C | C++ |
|---|---|
| `int **target` | `int*& target` |
| `*target = &hp[index];` | `target = &hp[index];` |
| `select_target(&target, hp, 3, 1)` | `SelectTarget(target, hp, 1)` |
| `const char **a` | `const char*& a` |
| `*a = *b;` | `a = b;` |
| `swap_str(&first, &second)` | `SwapStr(first, second)` |

- `const char*& a`는 "`const char*`에 대한 참조"입니다. 글자는 바꿀 수 없고, 포인터가 가리키는 곳은 바꿀 수 있습니다. `SwapStr`은 글자를 복사하지 않고 두 포인터에 든 주소만 맞바꿉니다.
- `vector`가 길이를 알고 있으므로 `n`을 따로 넘기지 않습니다. `hp.size()`는 `size_t`이므로 `int`인 `index`와 비교할 때 `static_cast<int>`로 바꿉니다.
- `SwapStr`이 하는 일은 `std::swap(first, second)`와 같습니다.

</details>

#### 10. 파티 관리 모듈

멤버가 `string name; int hp; int maxHp; int attack;`인 구조체 `Player`의 `vector`를 다루는 함수 묶음을 만드세요. 대상이 없을 수 있는 함수는 포인터를, 반드시 있는 함수는 참조를 돌려줍니다.

| 함수 | 하는 일 |
|---|---|
| `Player* FindByName(vector<Player>& party, const string& name)` | 이름이 같은 파티원의 주소, 없으면 `nullptr` |
| `Player* FindLowestHp(vector<Player>& party)` | HP가 가장 낮은 파티원의 주소, 파티가 비어 있으면 `nullptr` |
| `Player& GetLeader(vector<Player>& party)` | 첫 파티원. 파티가 비어 있지 않을 때만 부름 |
| `int& HpOf(Player& p)` | `hp` 멤버의 참조 |
| `const string& NameOf(const Player& p)` | `name` 멤버의 읽기 전용 참조 |
| `void PrintParty(const vector<Player>& party)` | 한 줄에 한 명씩 `이름 HP 현재/최대` |

파티는 `Arin 120/120 공격력 15`, `Bora 90/90 공격력 22`, `Cain 100/100 공격력 18`입니다. `main`에서 다음을 차례로 실행하세요.

1. 리더의 HP를 `HpOf(GetLeader(party))`로 40 깎습니다.
2. `Bora`를 찾아 HP를 60 깎습니다.
3. `Zed`를 찾아, 없으면 `Zed: 파티에 없음`을 출력합니다.
4. HP가 가장 낮은 파티원을 찾아 이름을 출력하고 HP를 25 올립니다.
5. 리더의 이름을 `const string&`로 받아 출력합니다.
6. 파티 전체를 출력합니다.

**입력 예**

없음

**출력 예**

```text
Zed: 파티에 없음
가장 약한 파티원: Bora
리더: Arin
Arin HP 80/120
Bora HP 55/90
Cain HP 100/100
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int hp;
    int maxHp;
    int attack;
};

Player* FindByName(vector<Player>& party, const string& name)
{
    for (Player& p : party)
    {
        if (p.name == name)
        {
            return &p;
        }
    }
    return nullptr;
}

Player* FindLowestHp(vector<Player>& party)
{
    Player* lowest = nullptr;
    for (Player& p : party)
    {
        if (lowest == nullptr || p.hp < lowest->hp)
        {
            lowest = &p;
        }
    }
    return lowest;
}

Player& GetLeader(vector<Player>& party)
{
    return party[0];
}

int& HpOf(Player& p)
{
    return p.hp;
}

const string& NameOf(const Player& p)
{
    return p.name;
}

void PrintParty(const vector<Player>& party)
{
    for (const auto& p : party)
    {
        cout << NameOf(p) << " HP " << p.hp << "/" << p.maxHp << endl;
    }
}

int main()
{
    vector<Player> party = {{"Arin", 120, 120, 15}, {"Bora", 90, 90, 22}, {"Cain", 100, 100, 18}};

    HpOf(GetLeader(party)) -= 40;

    Player* bora = FindByName(party, "Bora");
    if (bora != nullptr)
    {
        HpOf(*bora) -= 60;
    }

    Player* zed = FindByName(party, "Zed");
    if (zed == nullptr)
    {
        cout << "Zed: 파티에 없음" << endl;
    }

    Player* weakest = FindLowestHp(party);
    if (weakest != nullptr)
    {
        cout << "가장 약한 파티원: " << NameOf(*weakest) << endl;
        HpOf(*weakest) += 25;
    }

    const string& leaderName = NameOf(GetLeader(party));
    cout << "리더: " << leaderName << endl;

    PrintParty(party);
    return 0;
}
```

- 검색 함수 `FindByName`, `FindLowestHp`는 결과가 없을 수 있으므로 포인터를 돌려주고, 호출한 쪽은 `nullptr`인지 검사합니다. 접근 함수 `GetLeader`, `HpOf`, `NameOf`는 결과가 반드시 있으므로 참조를 돌려줍니다.
- `HpOf(GetLeader(party)) -= 40;`은 참조를 돌려주는 함수의 결과를 참조 매개변수로 다시 넘긴 것입니다. 중간에 복사가 한 번도 없으므로 `party[0].hp`가 바뀝니다.
- 포인터를 참조 매개변수에 넘길 때는 `HpOf(*bora)`처럼 `*`를 붙입니다.
- 돌려주는 참조는 모두 호출한 쪽의 `party` 안에 있는 것입니다. 함수의 지역 변수를 돌려주는 곳은 없습니다.
- `NameOf`는 `const Player&`를 받으므로 `PrintParty`의 `const auto& p`에도 쓸 수 있습니다. `HpOf`는 `Player&`를 받으므로 `const`인 `p`에는 쓸 수 없고, 읽기만 할 때는 `p.hp`를 직접 읽습니다.
- `main`은 이 포인터와 참조를 쓰는 동안 `party`에 원소를 넣거나 빼지 않습니다.

</details>

---

[<< 이전 문서](./08-function.md) / [다음 문서 >>](./10-dynamic-memory.md)

[상위 문서로 돌아가기](./README.md)
