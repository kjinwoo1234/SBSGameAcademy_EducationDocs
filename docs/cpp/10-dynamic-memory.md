# Chapter 10 동적 메모리와 스마트 포인터

## 학습 목표

- `new`/`delete`, `new[]`/`delete[]`로 힙 메모리를 받고 돌려줄 수 있으며 `malloc`/`free`와의 차이를 설명할 수 있다.
- 메모리 누수, 해제 뒤 사용, 이중 해제를 코드에서 찾아낼 수 있다.
- CRT 누수 보고서로 누수가 있는지 확인할 수 있다.
- 소유권이 무엇인지 설명하고, 누가 해제할지 코드에 드러낼 수 있다.
- `unique_ptr`와 `make_unique`로 메모리를 자동으로 해제되게 만들 수 있다.
- `unique_ptr`를 함수에 빌려주거나 `std::move`로 넘겨줄 수 있다.
- `shared_ptr`의 참조 횟수와 `weak_ptr`의 역할을 설명할 수 있다.

## 본문

### 10-1 `malloc`과 `free` 복습

C 과정 Chapter 25에서 메모리를 두 곳으로 나누어 썼습니다.

| 영역 | 무엇이 놓이는가 | 언제 생기고 사라지는가 |
|---|---|---|
| 스택 | 지역 변수, 매개변수 | 블록에 들어갈 때 생기고 블록이 끝나면 자동으로 사라짐 |
| 힙 | `malloc`으로 받은 메모리 | 받을 때 생기고 `free`를 부를 때까지 남음 |

힙은 크기를 실행 중에 정할 수 있고, 함수가 끝나도 메모리가 남습니다. 그 대신 다 쓴 메모리를 직접 돌려줘야 합니다.

C에서 쓰던 `malloc`과 `free`는 C++에서도 그대로 쓸 수 있습니다. `<cstdlib>` 헤더에 들어 있습니다.

```cpp
#include <cstdlib>
#include <iostream>
using namespace std;

int main()
{
    int* hp = static_cast<int*>(malloc(sizeof(int)));
    if (hp == nullptr)
    {
        cout << "메모리를 받지 못했습니다." << endl;
        return 1;
    }

    *hp = 100;
    cout << "HP: " << *hp << endl;

    free(hp);
    hp = nullptr;
    return 0;
}
```

**실행 결과**

```text
HP: 100
```

- `malloc(sizeof(int))`는 힙에서 4바이트를 받아 그 첫 칸의 주소를 `void*`로 돌려줍니다. 크기는 바이트 수로 직접 계산해 넘깁니다.
- 받지 못하면 널 포인터를 돌려주므로 쓰기 전에 검사합니다.
- 받은 칸에는 쓰레기 값이 들어 있으므로 `*hp = 100;`으로 값을 넣습니다.
- `free(hp);`로 돌려준 뒤 `hp`에 `nullptr`을 넣어 더는 가리키는 곳이 없다고 표시합니다.

```text
스택                                힙
┌────────────────┐                 ┌──────────────┐
│ hp: 0x5000  ───┼────────────────▶│     100      │  0x5000 (int, 4바이트)
└────────────────┘                 └──────────────┘
main이 끝나면 자동으로 사라짐         free를 부를 때까지 남음
```

포인터 변수 `hp`는 스택에 있고, `hp`가 가리키는 4바이트 칸은 힙에 있습니다. 두 칸은 수명이 서로 다릅니다.

C와 달라진 점은 캐스트 하나입니다. C에서는 `int *hp = malloc(sizeof(int));`처럼 `void *`를 그대로 대입했지만, C++에서는 `void*`를 다른 포인터 자료형으로 바꿀 때 캐스트가 꼭 필요합니다. Chapter 03에서 다룬 규칙입니다. 캐스트를 빼면 다음 오류가 납니다.

```cpp
int* hp = malloc(sizeof(int));
```

```text
error C2440: '초기화 중': 'void *'에서 'int *'(으)로 변환할 수 없습니다.
```

`malloc`은 쓸 때마다 캐스트를 쓰고, 바이트 수를 계산하고, 널 검사를 하고, 값을 따로 넣어야 합니다. C++에는 이 일을 한 번에 하는 전용 문법이 있습니다.

### 10-2 `new`와 `delete`

실행 중에 힙에서 메모리를 받아 쓰는 것을 **동적 할당**이라고 합니다. C++에서 동적 할당은 **`new`** 연산자로 하고, 돌려주는 일은 **`delete`** 연산자로 합니다. 둘 다 키워드라서 헤더가 필요 없습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* hp = new int;

    *hp = 100;
    cout << "HP: " << *hp << endl;

    delete hp;
    hp = nullptr;
    return 0;
}
```

**실행 결과**

```text
HP: 100
```

```text
int* hp = new int;
          │   └─ 힙에 만들 값의 자료형
          └───── 힙에 칸을 만들고 그 주소를 돌려주는 연산자
```

- `new int`는 힙에 `int` 하나가 들어갈 칸을 만들고 그 주소를 돌려줍니다.
- 크기를 적지 않습니다. `int`라고 적었으므로 컴파일러가 `sizeof(int)`만큼 받습니다.
- 캐스트도 없습니다. `new int`의 결과는 처음부터 `int*`입니다.
- `delete hp;`는 `hp`가 가리키는 힙의 칸을 돌려줍니다. `free(hp);`가 하던 일입니다.

**초기값 주기**

`new int`만 쓰면 `malloc`과 마찬가지로 칸에 쓰레기 값이 들어 있습니다. 자료형 뒤에 괄호나 중괄호를 붙이면 만들면서 값을 넣을 수 있습니다. Chapter 02의 변수 초기화 `int a(100);`, `int a{100};`, `int a{};`와 같은 모양입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* a = new int;
    int* b = new int(100);
    int* c = new int{100};
    int* d = new int{};

    cout << "new int      : " << *a << endl;
    cout << "new int(100) : " << *b << endl;
    cout << "new int{100} : " << *c << endl;
    cout << "new int{}    : " << *d << endl;

    delete a;
    delete b;
    delete c;
    delete d;
    return 0;
}
```

**실행 결과(한 예)**

```text
new int      : -842150451
new int(100) : 100
new int{100} : 100
new int{}    : 0
```

| 식 | 힙에 만들어지는 값 |
|---|---|
| `new int` | 쓰레기 값 |
| `new int(100)` | 100 |
| `new int{100}` | 100 |
| `new int{}` | 0 |

- 첫 줄의 값은 실행 환경에 따라 다릅니다. Visual Studio의 Debug 구성은 `new`로 막 받은 칸을 `0xCD`로 채워 두므로 `0xCDCDCDCD`, 곧 -842150451이 나옵니다. 초기화하지 않은 힙 메모리를 읽었다는 표시로 기억해 두면 좋습니다.
- 중괄호 안을 비운 `new int{}`는 0으로 초기화합니다.
- `new`를 네 번 썼으므로 `delete`도 네 번 씁니다.

**자료형이 크기와 포인터를 정한다**

`new` 뒤에는 어떤 자료형이든 올 수 있습니다. 그 자료형이 받을 크기와 결과 포인터의 자료형을 모두 정합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    double* rate = new double{1.5};
    char* grade = new char{'A'};
    bool* alive = new bool{true};

    cout << "배율: " << *rate << ", 크기 " << sizeof(*rate) << endl;
    cout << "등급: " << *grade << ", 크기 " << sizeof(*grade) << endl;
    cout << boolalpha;
    cout << "생존: " << *alive << ", 크기 " << sizeof(*alive) << endl;

    delete rate;
    delete grade;
    delete alive;
    return 0;
}
```

**실행 결과**

```text
배율: 1.5, 크기 8
등급: A, 크기 1
생존: true, 크기 1
```

- `new double{1.5}`는 8바이트를 받고 `double*`를 돌려줍니다. `new char{'A'}`는 1바이트를 받고 `char*`를 돌려줍니다.
- `malloc(sizeof(double))`처럼 크기를 계산하는 식이 어디에도 없습니다.

**`delete`가 하는 일**

`delete hp;`는 `hp`가 가리키는 힙의 칸을 돌려줄 뿐, 스택에 있는 포인터 변수 `hp`는 그대로 둡니다. `hp` 안에는 방금 돌려준 칸의 주소가 여전히 남아 있습니다.

```text
delete hp; 실행 전                        delete hp; 실행 후
스택              힙                      스택              힙
┌──────────┐     ┌───────┐               ┌──────────┐     ┌ ─ ─ ─ ┐
│ hp:0x5000├────▶│  100  │               │ hp:0x5000├────▶  돌려준 칸
└──────────┘     └───────┘               └──────────┘     └ ─ ─ ─ ┘
                                          주소는 그대로 남음
```

돌려준 칸을 가리키는 포인터는 Chapter 09에서 다룬 댕글링 포인터입니다. 그래서 `delete` 바로 뒤에 `hp = nullptr;`을 써서 가리키는 곳이 없다고 표시합니다.

```text
hp = nullptr; 실행 후
┌─────────────┐
│ hp: nullptr │   아무것도 가리키지 않음
└─────────────┘
```

### 10-3 `new`와 `malloc` 비교

같은 일을 두 방법으로 나란히 씁니다. 힙에 `int` 하나를 만들고 100을 넣은 뒤 돌려줍니다.

C에서는 이렇게 썼습니다.

```c
int *hp = malloc(sizeof(int));
if (hp == NULL)
{
    return 1;
}
*hp = 100;

free(hp);
```

C++에서는 이렇게 씁니다.

```cpp
int* hp = new int(100);

delete hp;
```

| 항목 | `malloc` / `free` | `new` / `delete` |
|---|---|---|
| 종류 | 함수. `<cstdlib>` 필요 | 연산자. 헤더 필요 없음 |
| 캐스트 | C++에서는 `static_cast<int*>(...)` 필요 | 필요 없음. 결과가 `int*` |
| 크기 | `sizeof(int)`처럼 바이트 수를 직접 계산 | 자료형만 적으면 컴파일러가 계산 |
| 초기값 | 줄 수 없음. 받은 뒤 따로 대입 | `new int(100)`처럼 만들면서 줌 |
| 실패했을 때 | `NULL`을 돌려줌. 매번 검사 | 예외로 알림 |
| 돌려주는 짝 | `free` | `delete` |

- `new`는 메모리를 받지 못하면 널 포인터를 돌려주는 대신 **예외**라는 방법으로 실패를 알립니다. 그래서 `new`의 결과를 `nullptr`과 비교하는 코드를 쓰지 않습니다. 예외는 Chapter 20에서 다룹니다.
- 클래스 객체를 만들 때는 `new`만 생성자를 호출합니다. 생성자는 Chapter 11에서 다룹니다.

두 방법으로 만든 메모리를 한 프로그램에서 함께 쓸 수는 있습니다. 각자 자기 짝으로 돌려주기만 하면 됩니다.

```cpp
#include <cstdlib>
#include <iostream>
using namespace std;

int main()
{
    int* oldWay = static_cast<int*>(malloc(sizeof(int)));
    if (oldWay == nullptr)
    {
        return 1;
    }
    *oldWay = 100;

    int* newWay = new int(100);

    cout << "malloc으로 만든 값: " << *oldWay << endl;
    cout << "new로 만든 값     : " << *newWay << endl;

    free(oldWay);
    delete newWay;
    return 0;
}
```

**실행 결과**

```text
malloc으로 만든 값: 100
new로 만든 값     : 100
```

**짝을 섞지 않는다**

`malloc`으로 받은 메모리는 `free`로, `new`로 받은 메모리는 `delete`로 돌려줍니다. 서로 바꿔 쓰면 컴파일은 되지만 동작이 정해져 있지 않습니다. 겉보기에 멀쩡하게 돌아가다가 전혀 다른 곳에서 프로그램이 멈출 수 있습니다.

| 받은 방법 | 돌려주는 방법 | 결과 |
|---|---|---|
| `malloc` | `free` | 올바름 |
| `new` | `delete` | 올바름 |
| `malloc` | `delete` | 잘못됨 |
| `new` | `free` | 잘못됨 |

이 과정의 C++ 코드는 `new`와 `delete`만 씁니다. `malloc`과 `free`는 C로 만든 라이브러리가 요구할 때만 씁니다.

### 10-4 `new[]`와 `delete[]`, 짝 맞추기

배열의 길이는 컴파일할 때 정해져 있어야 합니다. `int hps[count];`처럼 변수로 길이를 정할 수 없습니다. 길이를 실행 중에 정하려면 힙에 배열을 만듭니다. C에서는 `malloc(sizeof(int) * count)`로 했고, C++에서는 **`new int[count]`**로 합니다. 돌려줄 때는 **`delete[]`**를 씁니다.

다음 프로그램에 3, 30, 45, 80을 차례로 입력합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int count = 0;
    cout << "몬스터 수: ";
    cin >> count;

    int* hps = new int[count];

    for (int i = 0; i < count; i++)
    {
        cout << i + 1 << "번 HP: ";
        cin >> hps[i];
    }

    int total = 0;
    for (int i = 0; i < count; i++)
    {
        total += hps[i];
    }
    cout << "HP 합계: " << total << endl;

    delete[] hps;
    hps = nullptr;
    return 0;
}
```

**실행 결과**

```text
몬스터 수: 3
1번 HP: 30
2번 HP: 45
3번 HP: 80
HP 합계: 155
```

```text
스택                          힙
┌────────────────┐           ┌──────┬──────┬──────┐
│ hps: 0x6000 ───┼──────────▶│  30  │  45  │  80  │
└────────────────┘           └──────┴──────┴──────┘
┌────────────────┐            hps[0] hps[1] hps[2]
│ count: 3       │
└────────────────┘
```

- `new int[count]`는 `int` `count`개가 이어진 칸을 힙에 만들고 첫 칸의 주소를 돌려줍니다. 결과의 자료형은 `int*`입니다.
- 쓰는 법은 C에서 배운 그대로입니다. `hps[i]`는 `*(hps + i)`와 같습니다.
- 포인터 `hps`는 첫 칸의 주소만 알고 길이는 모릅니다. 길이 `count`는 따로 들고 다녀야 합니다. 같은 이유로 `for (int hp : hps)` 같은 범위 기반 for는 쓸 수 없습니다.
- `delete[] hps;`가 배열 전체를 돌려줍니다.

**배열의 초기값**

`new int[count]`로 만든 칸에는 쓰레기 값이 들어 있습니다. 뒤에 중괄호를 붙이면 초기값을 줄 수 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* kills = new int[5]{};
    int* drops = new int[5]{10, 20, 30};

    cout << "kills: ";
    for (int i = 0; i < 5; i++)
    {
        cout << kills[i] << ' ';
    }
    cout << endl;

    cout << "drops: ";
    for (int i = 0; i < 5; i++)
    {
        cout << drops[i] << ' ';
    }
    cout << endl;

    delete[] kills;
    delete[] drops;
    return 0;
}
```

**실행 결과**

```text
kills: 0 0 0 0 0
drops: 10 20 30 0 0
```

- `new int[5]{}`는 다섯 칸을 모두 0으로 채웁니다. C의 `calloc`이 하던 일입니다.
- `new int[5]{10, 20, 30}`은 앞의 세 칸에 값을 넣고 나머지를 0으로 채웁니다. `int drops[5] = {10, 20, 30};`과 같은 규칙입니다.
- 횟수를 세거나 합계를 모으는 배열은 `{}`를 붙여 0에서 시작하게 만듭니다.

**짝 맞추기**

하나를 만드는 `new`와 배열을 만드는 `new[]`는 서로 다른 연산자이고, 돌려주는 연산자도 따로 있습니다.

| 받을 때 | 돌려줄 때 | 대상 |
|---|---|---|
| `new int` | `delete p;` | 값 하나 |
| `new int[count]` | `delete[] p;` | 길이 `count`인 배열 |

두 경우 모두 결과가 `int*`라서 포인터만 보고는 하나짜리인지 배열인지 알 수 없습니다. 컴파일러도 알지 못하므로 짝을 틀려도 오류를 내지 않습니다.

```cpp
int* hps = new int[3];

delete hps;
```

이 코드는 컴파일되고, 실행해도 아무 일 없이 끝나는 것처럼 보일 때가 많습니다. 하지만 동작이 정해져 있지 않은 잘못된 코드입니다. `int`처럼 단순한 자료형에서는 우연히 넘어가다가, `string`이나 클래스의 배열로 바뀌는 순간 프로그램이 멈춥니다. 반대로 `new int`로 받은 하나짜리를 `delete[]`로 돌려주는 것도 똑같이 잘못입니다.

짝은 받는 줄을 쓸 때 정해집니다. `new`에 `[]`가 있으면 `delete`에도 `[]`를 붙입니다.

| 받은 방법 | `delete p;` | `delete[] p;` |
|---|---|---|
| `new T` | 올바름 | 잘못됨 |
| `new T[n]` | 잘못됨 | 올바름 |

### 10-5 구조체를 힙에 만들기

`new` 뒤에는 구조체도 올 수 있습니다. 중괄호 초기화로 멤버 값을 함께 줍니다.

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
    Monster* boss = new Monster{"Dragon", 300, 30};

    cout << boss->name << " HP " << boss->hp << " 공격력 " << boss->attack << endl;

    boss->hp -= 120;
    cout << boss->name << " HP " << boss->hp << endl;
    cout << (*boss).name << " HP " << (*boss).hp << endl;

    delete boss;
    boss = nullptr;
    return 0;
}
```

**실행 결과**

```text
Dragon HP 300 공격력 30
Dragon HP 180
Dragon HP 180
```

```text
스택                          힙
┌────────────────┐           ┌──────────────────┐
│ boss: 0x7000 ──┼──────────▶│ name:   "Dragon" │
└────────────────┘           │ hp:     300      │
                             │ attack: 30       │
                             └──────────────────┘
```

- `new Monster{"Dragon", 300, 30}`은 힙에 `Monster` 하나를 만들고 멤버를 순서대로 초기화한 뒤 `Monster*`를 돌려줍니다.
- 포인터로 멤버에 접근하므로 `->`를 씁니다. `boss->hp`는 `(*boss).hp`와 같습니다.
- 하나를 만들었으므로 `delete boss;`로 돌려줍니다.

C에서는 같은 일을 이렇게 썼습니다.

```c
struct Monster *boss = malloc(sizeof(struct Monster));
strcpy(boss->name, "Dragon");
boss->hp = 300;
boss->attack = 30;

free(boss);
```

| C | C++ |
|---|---|
| `malloc(sizeof(struct Monster))` | `new Monster{...}` |
| 멤버를 한 줄씩 대입 | 중괄호 안에 초기값을 한 번에 |
| `free(boss);` | `delete boss;` |

`string` 멤버가 있는 구조체는 반드시 `new`로 만듭니다. `malloc`은 바이트만 받아 올 뿐 `string`을 쓸 수 있는 상태로 만들어 주지 않습니다.

**힙에 만든 몬스터 여러 마리**

포인터 배열에 힙 몬스터의 주소를 하나씩 담으면 여러 마리를 반복문으로 다룰 수 있습니다.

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
    const int Count = 3;
    string names[Count] = {"Slime", "Goblin", "Orc"};
    int hps[Count] = {30, 45, 80};
    int attacks[Count] = {5, 8, 12};

    Monster* field[Count] = {};

    for (int i = 0; i < Count; i++)
    {
        field[i] = new Monster{names[i], hps[i], attacks[i]};
    }

    for (int i = 0; i < Count; i++)
    {
        cout << i + 1 << ". " << field[i]->name << " HP " << field[i]->hp << endl;
    }

    for (int i = 0; i < Count; i++)
    {
        delete field[i];
        field[i] = nullptr;
    }
    return 0;
}
```

**실행 결과**

```text
1. Slime HP 30
2. Goblin HP 45
3. Orc HP 80
```

```text
스택: field                    힙
┌──────────┐                  ┌───────────────────┐
│ field[0] ├─────────────────▶│ Slime   30    5   │
├──────────┤                  └───────────────────┘
│ field[1] ├─────────────────▶┌───────────────────┐
├──────────┤                  │ Goblin  45    8   │
│ field[2] ├────────┐         └───────────────────┘
└──────────┘        └────────▶┌───────────────────┐
                              │ Orc     80    12  │
                              └───────────────────┘
```

- `Monster* field[Count] = {};`는 `Monster*` 세 개짜리 배열이고 모두 `nullptr`로 시작합니다. 배열 자체는 스택에 있습니다.
- `new`를 세 번 실행했으므로 `delete`도 세 번 실행합니다. `field`가 `new[]`로 만든 배열이 아니므로 `delete[] field;`는 쓰지 않습니다.

**함수가 끝나도 남는 값**

지역 변수의 주소를 돌려주면 함수가 끝나는 순간 댕글링 포인터가 됩니다. 힙에 만든 값은 함수가 끝나도 남으므로 주소를 돌려줘도 안전합니다.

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

Monster* CreateMonster(const string& name, int level)
{
    Monster* m = new Monster{name, 30 * level, 5 * level};
    return m;
}

int main()
{
    Monster* goblin = CreateMonster("Goblin", 2);

    cout << goblin->name << " HP " << goblin->hp << " 공격력 " << goblin->attack << endl;

    delete goblin;
    goblin = nullptr;
    return 0;
}
```

**실행 결과**

```text
Goblin HP 60 공격력 10
```

- `CreateMonster`가 끝나면 지역 변수 `m`은 사라지지만, `m`에 들어 있던 주소는 반환값으로 `main`의 `goblin`에 복사됩니다. 힙의 `Monster`는 그대로 남아 있습니다.
- 만든 곳은 `CreateMonster`이고 돌려주는 곳은 `main`입니다. 받는 줄과 돌려주는 줄이 서로 다른 함수에 놓이면 `delete`를 빠뜨리기 쉬워집니다.

### 10-6 메모리 누수

힙의 칸은 주소로만 찾아갈 수 있습니다. 그 주소를 가진 포인터가 하나도 남지 않으면 그 칸은 쓸 수도, 돌려줄 수도 없게 됩니다. 이렇게 돌려주지 못한 채 남은 힙 메모리가 **메모리 누수**입니다. C 과정 Chapter 25에서 `free`를 빠뜨렸을 때와 같은 문제이며, 주소를 잃어버리는 길은 크게 세 가지입니다.

**포인터에 다른 주소를 덮어쓴다**

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* damage = new int(15);
    cout << "첫 번째 값: " << *damage << endl;

    damage = new int(22);
    cout << "두 번째 값: " << *damage << endl;

    delete damage;
    damage = nullptr;
    return 0;
}
```

**실행 결과**

```text
첫 번째 값: 15
두 번째 값: 22
```

```text
damage = new int(22); 실행 후

스택                    힙
┌─────────────┐        ┌──────┐
│ damage ─────┼───┐    │  15  │  ← 주소를 아는 포인터가 없음: 누수
└─────────────┘   │    └──────┘
                  │    ┌──────┐
                  └───▶│  22  │
                       └──────┘
```

- `new`는 두 번, `delete`는 한 번입니다.
- `damage = new int(22);`가 15가 든 칸의 주소를 지워 버렸습니다. 마지막의 `delete damage;`는 22가 든 칸만 돌려줍니다.
- 고치려면 덮어쓰기 전에 `delete damage;`를 먼저 씁니다.

**함수가 끝나면서 포인터가 사라진다**

```cpp
#include <iostream>
using namespace std;

void ShowDamage(int attack)
{
    int* damage = new int(attack * 2);
    cout << "피해: " << *damage << endl;
}

int main()
{
    for (int turn = 1; turn <= 3; turn++)
    {
        ShowDamage(turn * 10);
    }
    return 0;
}
```

**실행 결과**

```text
피해: 20
피해: 40
피해: 60
```

- 지역 변수 `damage`는 스택에 있으므로 함수가 끝나면 사라집니다. `damage`가 가리키던 힙의 칸은 사라지지 않습니다.
- `ShowDamage`를 부를 때마다 4바이트씩 새어 나갑니다. 세 번 불렀으므로 칸 세 개가 남습니다.

**`delete`에 닿기 전에 `return`한다**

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

bool Fight(int playerAttack)
{
    Monster* slime = new Monster{"Slime", 30, 5};

    if (playerAttack <= 0)
    {
        cout << "공격할 수 없습니다." << endl;
        return false;
    }

    slime->hp -= playerAttack;
    cout << slime->name << " HP " << slime->hp << endl;

    delete slime;
    return true;
}

int main()
{
    Fight(15);
    Fight(0);
    return 0;
}
```

**실행 결과**

```text
Slime HP 15
공격할 수 없습니다.
```

- `Fight(15)`는 끝까지 실행되어 `delete slime;`에 닿습니다.
- `Fight(0)`은 `if` 안의 `return false;`로 함수를 빠져나갑니다. 그 아래의 `delete slime;`은 실행되지 않으므로 슬라임 한 마리가 힙에 남습니다.
- 함수 끝에 `delete`를 써 두었더라도, 중간에 빠져나가는 길이 하나라도 있으면 그 길마다 `delete`가 필요합니다.

**받은 쪽이 `delete`를 잊는다**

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

Monster* Spawn(const string& name, int hp, int attack)
{
    return new Monster{name, hp, attack};
}

int main()
{
    for (int wave = 1; wave <= 3; wave++)
    {
        Monster* m = Spawn("Slime", 30 * wave, 5);
        cout << wave << "번째 " << m->name << " HP " << m->hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1번째 Slime HP 30
2번째 Slime HP 60
3번째 Slime HP 90
```

- `Spawn` 안에는 잘못이 없습니다. 힙에 만들어 주소를 돌려주는 함수입니다.
- `main`의 `m`은 반복문의 블록이 끝날 때마다 사라지고, 다음 반복에서 새 주소를 받습니다. 세 마리 모두 돌려주지 않았습니다.
- `Spawn`이라는 이름과 반환형 `Monster*`만 보고는 "받은 쪽이 `delete`해야 한다"는 사실을 알 수 없습니다.

**누수는 눈에 보이지 않는다**

네 프로그램 모두 출력은 멀쩡합니다. 오류도 경고도 없습니다. 프로그램이 끝나면 운영체제가 그 프로그램이 쓰던 메모리를 통째로 거둬 가므로, 금방 끝나는 프로그램에서는 아무 증상이 없습니다.

문제는 오래 실행되는 프로그램에서 드러납니다. 게임은 몇 시간씩 켜져 있고 1초에 수십 번 같은 코드를 실행합니다. 전투 한 번에 몬스터 한 마리씩 새는 코드가 있으면 메모리 사용량이 계속 늘어나고, 결국 느려지거나 메모리가 모자라 멈춥니다.

### 10-7 누수를 눈으로 확인하기

Visual Studio에는 프로그램이 끝날 때 돌려주지 않은 힙 메모리를 찾아 알려 주는 기능이 들어 있습니다. C 런타임 라이브러리, 줄여서 CRT의 기능이라서 **CRT 누수 보고서**라고 부릅니다. 코드 세 곳에 줄을 추가하면 켜집니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
using namespace std;

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    int* gold = new int(500);
    int* scores = new int[5]{};

    cout << "골드: " << *gold << endl;
    cout << "첫 점수: " << scores[0] << endl;
    return 0;
}
```

| 추가한 줄 | 하는 일 |
|---|---|
| `#define _CRTDBG_MAP_ALLOC` | `malloc`으로 받은 메모리는 받은 파일 이름과 줄 번호까지 보고서에 나오게 함. 다른 `#include`보다 위에 적음 |
| `#include <cstdlib>`<br>`#include <crtdbg.h>` | 누수 검사 기능이 들어 있는 헤더. 이 순서로 적음 |
| `_CrtSetDbgFlag(...)` | `main`의 첫 줄에 적음. 프로그램이 끝날 때 남은 힙 메모리를 검사해 보고하게 함 |

이 프로그램은 `new`를 두 번 쓰고 `delete`를 한 번도 쓰지 않았습니다. 보고서는 콘솔 창이 아니라 Visual Studio의 **출력 창**에 나옵니다. 다음 순서로 확인합니다.

1. 위쪽 도구 모음의 구성이 **Debug**, 플랫폼이 **x64**인지 확인합니다. 누수 검사는 Debug 구성에서만 동작합니다.
2. `F5`를 누르거나 메뉴에서 **디버그 → 디버깅 시작**을 고릅니다. 지금까지 쓰던 `Ctrl + F5`와 달리 Visual Studio가 프로그램을 지켜보면서 실행하는 방법이며, 누수 보고서는 이렇게 실행했을 때만 출력 창으로 전달됩니다.
3. 콘솔 창에 프로그램의 출력이 나옵니다. 아무 키나 눌러 콘솔 창을 닫습니다.
4. Visual Studio 아래쪽의 **출력** 창을 봅니다. 보이지 않으면 메뉴에서 **보기 → 출력**을 고르거나 `Ctrl + Alt + O`를 누릅니다.
5. 출력 창 위쪽의 **출력 보기 선택** 목록이 **디버그**인지 확인하고, 아래로 내려 `Detected memory leaks!`로 시작하는 부분을 찾습니다.

   ![출력 창의 디버그 출력에 Detected memory leaks!와 20바이트, 4바이트 블록이 보이는 화면](./img/10-leak-01-report.png)

콘솔 창에는 프로그램의 출력만 나옵니다.

**실행 결과**

```text
골드: 500
첫 점수: 0
```

출력 창에는 다음 보고서가 나옵니다.

**실행 결과(한 예)**

```text
Detected memory leaks!
Dumping objects ->
{186} normal block at 0x0000018BB8104D10, 20 bytes long.
 Data: <                > 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
{185} normal block at 0x0000018BB80FA510, 4 bytes long.
 Data: <    > F4 01 00 00
Object dump complete.
```

- `Detected memory leaks!`는 "메모리 누수를 찾았다"는 뜻입니다. 이 줄이 보이면 돌려주지 않은 메모리가 있습니다.
- 블록 하나가 `new` 한 번에 해당합니다. 두 블록이 나왔으므로 두 번의 `new`가 짝을 찾지 못했습니다.
- `{번호}`는 프로그램이 시작한 뒤 몇 번째로 받은 메모리인지를 나타냅니다. 번호가 큰 것이 나중에 받은 것이고, 보고서에는 나중에 받은 것이 먼저 나옵니다.
- `20 bytes long`은 `int` 다섯 칸짜리 배열 `scores`입니다. `4 bytes long`은 `int` 하나인 `gold`입니다. 크기를 보면 어느 `new`인지 짐작할 수 있습니다.
- `Data:`는 그 칸에 들어 있던 바이트를 16진수로 보여 줍니다. `F4 01 00 00`은 500입니다. 500은 16진수로 `1F4`이고, 메모리에는 낮은 자리 바이트부터 `F4`, `01` 순서로 들어갑니다.
- 주소와 번호는 실행 환경에 따라 달라질 수 있습니다.

출력 창에는 이 밖에도 `로드되었습니다`나 `종료되었습니다` 같은 줄이 여러 개 나옵니다. Visual Studio가 남기는 실행 기록이므로 `Detected memory leaks!`가 있는지만 확인하면 됩니다.

**누수를 고친 뒤**

`delete`와 `delete[]`를 짝에 맞게 추가하고 같은 방법으로 실행합니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
using namespace std;

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    int* gold = new int(500);
    int* scores = new int[5]{};

    cout << "골드: " << *gold << endl;
    cout << "첫 점수: " << scores[0] << endl;

    delete gold;
    delete[] scores;
    return 0;
}
```

**실행 결과**

```text
골드: 500
첫 점수: 0
```

콘솔 창의 출력은 같고, 출력 창에는 `Detected memory leaks!`가 나오지 않습니다. 보고서가 없으면 프로그램이 받은 힙 메모리를 모두 돌려준 것입니다.

![누수를 고친 뒤 출력 창에 프로그램 종료 줄만 보이는 화면](./img/10-leak-02-clean.png)

누수 검사를 켜는 세 군데의 줄은 Release 구성에서는 아무 일도 하지 않으므로 그대로 두어도 됩니다. `F5`로 실행하는 방법은 여기서 누수 보고서를 보는 용도로만 씁니다. 프로그램을 한 줄씩 멈춰 가며 살펴보는 방법은 Chapter 26에서 다룹니다.

### 10-8 해제한 뒤의 실수

돌려주지 않는 것만 문제가 아닙니다. 돌려준 뒤에 하는 실수는 누수보다 더 위험합니다.

**해제한 메모리를 다시 쓴다**

`delete`한 칸은 더 이상 이 포인터의 것이 아닙니다. 그 칸을 읽거나 쓰는 것을 **해제 뒤 사용**이라고 합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* hp = new int(100);
    cout << "delete 전: " << *hp << endl;

    delete hp;
    cout << "delete 후: " << *hp << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
delete 전: 100
delete 후: -572662307
```

- `delete hp;` 뒤에도 `hp`에는 예전 주소가 남아 있어서 `*hp`가 컴파일되고 실행됩니다. 하지만 읽어 온 값은 100이 아닙니다.
- Visual Studio의 Debug 구성은 돌려받은 칸을 `0xDD`로 채웁니다. -572662307은 `0xDDDDDDDD`입니다. 이 값이 보이면 해제한 메모리를 읽었다고 의심합니다.
- Release 구성이나 다른 컴파일러에서는 100이 그대로 나올 수도, 전혀 다른 값이 나올 수도 있습니다. 그 칸을 이미 다른 `new`가 받아 갔다면 남의 값을 읽거나 망가뜨리게 됩니다.

**같은 메모리를 두 번 해제한다**

이미 돌려준 칸을 다시 `delete`하는 것이 **이중 해제**입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* hp = new int(100);

    delete hp;
    cout << "첫 번째 delete 끝" << endl;

    delete hp;
    cout << "두 번째 delete 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
첫 번째 delete 끝
```

두 번째 `delete hp;`에서 프로그램이 멈춥니다. Visual Studio 2026의 Debug x64 구성에서 `Ctrl + F5`로 실행하면 콘솔 창에 다음 줄이 찍히고 끝납니다.

```text
C:\Study\CppStudy\x64\Debug\CppStudy.exe(프로세스 30828)이(가) -1073741819 코드(0xc0000005)와 함께 종료되었습니다.
```

![첫 번째 delete 끝 다음에 0xc0000005 코드로 종료된 디버그 콘솔](./img/10-double-01-crash.png)

0xc0000005는 접근하면 안 되는 메모리를 건드렸다는 액세스 위반 코드입니다. 프로세스 번호는 실행할 때마다 다릅니다. 배열을 두 번 해제하는 22장의 예제처럼 경우에 따라서는 `Debug Assertion Failed!` 대화 상자가 뜨고 `Expression: _CrtIsValidHeapPointer(block)` 줄이 보이기도 합니다. "이 주소는 돌려줄 수 있는 힙 메모리가 아니다"라는 검사에 걸렸다는 뜻입니다. Release 구성에서는 이런 안내 없이 프로그램이 그냥 꺼지거나, 힙의 관리 정보가 망가진 채로 계속 실행되다가 한참 뒤에 엉뚱한 곳에서 멈춥니다.

**`delete` 뒤에 `nullptr`을 넣는다**

두 실수 모두 포인터에 예전 주소가 남아 있어서 생깁니다. `delete` 바로 뒤에 `nullptr`을 넣으면 둘 다 막을 수 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* hp = new int(100);

    delete hp;
    hp = nullptr;

    if (hp != nullptr)
    {
        cout << "HP: " << *hp << endl;
    }
    else
    {
        cout << "hp는 아무것도 가리키지 않습니다." << endl;
    }

    delete hp;
    cout << "널 포인터를 delete해도 아무 일도 일어나지 않습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
hp는 아무것도 가리키지 않습니다.
널 포인터를 delete해도 아무 일도 일어나지 않습니다.
```

- 널 포인터는 `if (hp != nullptr)`로 검사할 수 있습니다. 댕글링 포인터는 검사할 방법이 없습니다. 예전 주소와 쓸 수 있는 주소는 값만 봐서는 구분되지 않기 때문입니다.
- `delete nullptr;`은 아무 일도 하지 않도록 정해져 있습니다. 그래서 `hp`가 `nullptr`이면 두 번째 `delete hp;`는 안전합니다. `delete` 앞에 `if (hp != nullptr)`을 쓸 필요도 없습니다.

**같은 칸을 가리키는 포인터가 둘일 때**

`nullptr`을 넣는 습관으로도 막지 못하는 경우가 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* a = new int(100);
    int* b = a;

    delete a;
    a = nullptr;

    cout << boolalpha;
    cout << "a는 nullptr인가: " << (a == nullptr) << endl;
    cout << "b는 nullptr인가: " << (b == nullptr) << endl;
    return 0;
}
```

**실행 결과**

```text
a는 nullptr인가: true
b는 nullptr인가: false
```

```text
delete a; a = nullptr; 실행 후

┌─────────────┐
│ a: nullptr  │
└─────────────┘        ┌ ─ ─ ─ ┐
┌─────────────┐         돌려준 칸
│ b: 0x5000 ──┼───────▶└ ─ ─ ─ ┘
└─────────────┘         b는 댕글링 포인터
```

- `a`에만 `nullptr`을 넣었습니다. `b`는 여전히 예전 주소를 들고 있는 댕글링 포인터입니다.
- 이 뒤에 `*b`를 읽으면 해제 뒤 사용이고, `delete b;`를 쓰면 이중 해제입니다.
- 한 칸을 가리키는 포인터가 여러 개면, 그 가운데 누가 `delete`할지와 나머지가 언제까지 써도 되는지를 정해 두어야 합니다.

| 실수 | 코드 모양 | 결과 |
|---|---|---|
| 메모리 누수 | `new` 뒤에 `delete`가 없음 | 메모리 사용량이 계속 늘어남 |
| 해제 뒤 사용 | `delete p;` 뒤에 `*p` | 엉뚱한 값, 남의 메모리 훼손 |
| 이중 해제 | `delete p;` 뒤에 다시 `delete p;` | 프로그램이 멈춤 |
| 짝 틀림 | `new[]` 뒤에 `delete p;` | 동작이 정해져 있지 않음 |

### 10-9 소유권

네 가지 실수는 모두 한 가지 질문으로 모입니다. "이 메모리를 누가 해제하는가." 어떤 힙 메모리를 해제할 책임을 **소유권**이라고 하고, 그 책임을 진 쪽을 **소유자**라고 합니다.

- 소유자가 없으면 아무도 해제하지 않습니다. 메모리 누수입니다.
- 소유자가 둘이면 둘 다 해제합니다. 이중 해제입니다.
- 소유자가 해제한 뒤에 다른 쪽이 계속 쓰면 해제 뒤 사용입니다.

힙 메모리 하나에는 소유자가 정확히 하나 있어야 하고, 나머지는 소유자가 살아 있는 동안만 빌려 써야 합니다. 문제는 `Monster*`라는 자료형에 이 정보가 전혀 들어 있지 않다는 점입니다.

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

Monster* g_target = nullptr;

void PrintStatus(Monster* m)
{
    cout << m->name << " HP " << m->hp << endl;
}

void SetTarget(Monster* m)
{
    g_target = m;
}

void Defeat(Monster* m)
{
    cout << m->name << " 처치" << endl;
    delete m;
}

int main()
{
    Monster* orc = new Monster{"Orc", 80, 12};

    PrintStatus(orc);
    SetTarget(orc);
    Defeat(orc);

    cout << boolalpha;
    cout << "g_target은 nullptr인가: " << (g_target == nullptr) << endl;
    return 0;
}
```

**실행 결과**

```text
Orc HP 80
Orc 처치
g_target은 nullptr인가: false
```

세 함수는 매개변수가 똑같이 `Monster* m`입니다. 하지만 받은 포인터로 하는 일은 전혀 다릅니다.

| 함수 | 선언 | 받은 포인터로 하는 일 | 호출한 뒤 |
|---|---|---|---|
| `PrintStatus` | `void PrintStatus(Monster* m)` | 읽기만 함 | `orc`를 계속 써도 됨 |
| `SetTarget` | `void SetTarget(Monster* m)` | 주소를 전역 변수에 보관함 | `orc`를 해제하면 `g_target`이 댕글링 포인터가 됨 |
| `Defeat` | `void Defeat(Monster* m)` | 해제함 | `orc`를 쓰면 안 됨. 다시 `delete`해도 안 됨 |

- `main`에서 `Defeat(orc);`가 끝나면 `orc`와 `g_target`은 둘 다 댕글링 포인터입니다. 마지막 줄의 `false`가 `g_target`에 예전 주소가 그대로 남아 있음을 보여 줍니다.
- `main`을 쓰는 사람은 세 함수의 본문을 전부 읽어야만 `Defeat` 뒤에 `delete orc;`를 쓰면 안 된다는 것을 알 수 있습니다. 선언만 봐서는 알 수 없습니다.
- 10-6의 `Spawn`도 같은 문제입니다. `Monster* Spawn(...)`이라는 선언은 "받은 쪽이 해제해야 한다"고 말해 주지 않습니다.

`Monster*`는 "어딘가에 있는 `Monster`의 주소"라는 뜻만 담고 있습니다. 그 `Monster`를 이 포인터가 소유하는지, 잠깐 빌려 보는 것인지는 주석이나 약속으로만 전할 수 있고, 컴파일러는 그 약속을 지켰는지 검사하지 못합니다.

C++는 이 문제를 자료형으로 풉니다. 소유한다는 사실을 자료형에 담고, 소유자가 사라질 때 메모리를 자동으로 해제하는 포인터를 표준 라이브러리가 제공합니다.

### 10-10 `unique_ptr`와 `make_unique`

포인터처럼 쓰면서 가리키는 메모리를 자동으로 해제해 주는 자료형을 **스마트 포인터**라고 합니다. `<memory>` 헤더에 들어 있습니다. 이와 구분해서 지금까지 쓰던 `int*`, `Monster*` 같은 포인터를 **원시 포인터**라고 부릅니다.

스마트 포인터 가운데 가장 먼저 쓰는 것이 **`unique_ptr`**입니다. `unique_ptr`는 힙 메모리 하나를 혼자 소유하고, 자신이 사라질 때 그 메모리를 해제합니다. 만들 때는 **`make_unique`** 함수를 씁니다.

```cpp
#include <iostream>
#include <memory>
using namespace std;

int main()
{
    unique_ptr<int> hp = make_unique<int>(100);

    cout << "HP: " << *hp << endl;

    *hp -= 30;
    cout << "HP: " << *hp << endl;
    return 0;
}
```

**실행 결과**

```text
HP: 100
HP: 70
```

```text
unique_ptr<int> hp = make_unique<int>(100);
           │         │           │    └─ 초기값
           │         │           └────── 힙에 만들 값의 자료형
           │         └────────────────── 힙에 값을 만들고 unique_ptr에 담아 돌려주는 함수
           └──────────────────────────── 이 스마트 포인터가 소유할 값의 자료형
```

- `unique_ptr<int>`는 "`int` 하나를 소유하는 스마트 포인터"라는 자료형입니다. `vector<int>`처럼 꺾쇠 안에 자료형을 적습니다.
- `make_unique<int>(100)`은 `new int(100)`이 하던 일을 하고, 그 주소를 `unique_ptr<int>`에 담아 돌려줍니다.
- `*hp`로 값을 읽고 씁니다. 원시 포인터와 쓰는 법이 같습니다.
- 프로그램 어디에도 `delete`가 없습니다. `main`이 끝나 지역 변수 `hp`가 사라질 때 `hp`가 소유한 힙의 `int`도 함께 해제됩니다.

```text
스택                              힙
┌──────────────────────┐         ┌───────┐
│ hp (unique_ptr<int>) ├────────▶│  100  │
└──────────────────────┘         └───────┘
 hp가 사라질 때 ──────────────────▶ 함께 해제됨
```

자료형 이름이 길기 때문에 `auto`로 받는 경우가 많습니다. 오른쪽에 `make_unique<int>`가 있어서 자료형이 무엇인지 코드에서 바로 읽힙니다.

```cpp
auto hp = make_unique<int>(100);
```

**구조체를 `unique_ptr`로 만들기**

```cpp
#include <iostream>
#include <memory>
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
    unique_ptr<Monster> boss = make_unique<Monster>(Monster{"Dragon", 300, 30});

    cout << boss->name << " HP " << boss->hp << " 공격력 " << boss->attack << endl;

    boss->hp -= 120;
    cout << boss->name << " HP " << boss->hp << endl;
    cout << (*boss).name << " HP " << (*boss).hp << endl;
    return 0;
}
```

**실행 결과**

```text
Dragon HP 300 공격력 30
Dragon HP 180
Dragon HP 180
```

- `make_unique<Monster>(Monster{"Dragon", 300, 30})`은 괄호 안의 `Monster` 값으로 힙의 `Monster`를 초기화합니다.
- 멤버는 `boss->hp`처럼 `->`로 접근합니다. 10-5의 `Monster* boss`와 쓰는 법이 같고, `delete boss;`만 없습니다.

| 원시 포인터 | `unique_ptr` |
|---|---|
| `Monster* boss = new Monster{"Dragon", 300, 30};` | `auto boss = make_unique<Monster>(Monster{"Dragon", 300, 30});` |
| `boss->hp`, `*boss` | `boss->hp`, `*boss` |
| `delete boss;`를 직접 씀 | 쓰지 않음. `boss`가 사라질 때 자동 해제 |

**정말 해제되는지 확인하기**

10-6에서 `return` 때문에 슬라임이 새던 `Fight` 함수에 누수 검사를 켜고 `F5`로 실행합니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

bool Fight(int playerAttack)
{
    Monster* slime = new Monster{"Slime", 30, 5};

    if (playerAttack <= 0)
    {
        cout << "공격할 수 없습니다." << endl;
        return false;
    }

    slime->hp -= playerAttack;
    cout << slime->name << " HP " << slime->hp << endl;

    delete slime;
    return true;
}

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    Fight(15);
    Fight(0);
    return 0;
}
```

출력 창에 다음 보고서가 나옵니다.

**실행 결과(한 예)**

```text
Detected memory leaks!
Dumping objects ->
{218} normal block at 0x000001983819FB30, 16 bytes long.
 Data: < \ 8            > A0 5C 1A 38 98 01 00 00 00 00 00 00 00 00 00 00
{217} normal block at 0x00000198381A5CA0, 48 bytes long.
 Data: <0  8    Slime   > 30 FB 19 38 98 01 00 00 53 6C 69 6D 65 00 00 00
Object dump complete.
```

- `Fight(0)`에서 만든 슬라임이 보고서에 잡혔습니다. `Data:`의 오른쪽에 `Slime`이라는 글자가 보입니다.
- 블록이 두 개인 것은 `Monster` 안의 `string` 때문입니다. Debug 구성의 `string`은 글자가 짧아도 검사용으로 작은 블록을 힙에 따로 받습니다. `Monster`를 해제하지 않았으므로 그 안의 `string`이 받은 블록도 함께 남았습니다.

`Monster*`를 `unique_ptr<Monster>`로 바꾸고 `delete`를 지웁니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

bool Fight(int playerAttack)
{
    unique_ptr<Monster> slime = make_unique<Monster>(Monster{"Slime", 30, 5});

    if (playerAttack <= 0)
    {
        cout << "공격할 수 없습니다." << endl;
        return false;
    }

    slime->hp -= playerAttack;
    cout << slime->name << " HP " << slime->hp << endl;
    return true;
}

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    Fight(15);
    Fight(0);
    return 0;
}
```

**실행 결과**

```text
Slime HP 15
공격할 수 없습니다.
```

콘솔 창의 출력은 같고, 출력 창에 `Detected memory leaks!`가 나오지 않습니다.

- `slime`은 `Fight`의 지역 변수입니다. 함수를 `return false;`로 빠져나가든 `return true;`로 빠져나가든 지역 변수는 사라지고, 그때 `slime`이 소유한 `Monster`가 해제됩니다.
- 빠져나가는 길이 몇 개든 `delete`를 길마다 쓸 필요가 없습니다. 쓸 줄이 없으니 빠뜨릴 수도 없습니다.

`unique_ptr`가 사라질 때 메모리를 해제하는 일은 소멸자라는 기능이 합니다. 객체가 사라질 때 자동으로 실행되는 소멸자는 Chapter 11에서 다룹니다.

### 10-11 `unique_ptr` 다루기

`unique_ptr`에는 포인터처럼 쓰는 `*`, `->` 말고도 스마트 포인터 자신을 다루는 멤버 함수가 있습니다. 가리키는 대상의 멤버는 `boss->hp`처럼 `->`로, 스마트 포인터 자신의 멤버 함수는 `boss.reset()`처럼 `.`으로 부릅니다.

| 쓰는 법 | 하는 일 |
|---|---|
| `if (boss)`, `boss == nullptr` | 무언가를 소유하고 있는지 검사 |
| `boss.reset()` | 소유한 메모리를 지금 해제하고 빈 상태가 됨 |
| `boss = make_unique<...>(...)` | 예전 것을 해제하고 새것을 소유 |
| `boss.reset(new ...)` | 예전 것을 해제하고 `new`로 만든 것을 소유 |
| `boss.get()` | 소유한 메모리의 주소를 원시 포인터로 돌려줌. 소유권은 그대로 |
| `boss.release()` | 소유권을 내려놓고 주소를 돌려줌. 해제하지 않음 |

**비어 있는지 검사하기와 `reset`**

초기값 없이 만든 `unique_ptr`는 아무것도 소유하지 않는 빈 상태이며 `nullptr`과 같습니다.

```cpp
#include <iostream>
#include <memory>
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
    unique_ptr<Monster> boss;

    if (boss == nullptr)
    {
        cout << "보스가 아직 없습니다." << endl;
    }

    boss = make_unique<Monster>(Monster{"Dragon", 300, 30});
    if (boss)
    {
        cout << boss->name << " 등장" << endl;
    }

    boss.reset();
    if (!boss)
    {
        cout << "보스가 사라졌습니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
보스가 아직 없습니다.
Dragon 등장
보스가 사라졌습니다.
```

- `unique_ptr<Monster> boss;`는 원시 포인터와 달리 쓰레기 주소가 아니라 항상 빈 상태로 시작합니다.
- `if (boss)`는 무언가를 소유하고 있으면 참입니다. `if (boss != nullptr)`과 같습니다. `if (!boss)`는 비어 있으면 참입니다.
- `boss.reset();`은 블록이 끝나기를 기다리지 않고 지금 해제합니다. 원시 포인터의 `delete boss; boss = nullptr;` 두 줄을 한 번에 합니다.
- 빈 `unique_ptr`에 `*`나 `->`를 쓰는 것은 널 포인터를 역참조하는 것과 같은 잘못입니다. 비어 있을 수 있는 곳에서는 먼저 검사합니다.

**다른 것으로 바꾸기**

```cpp
#include <iostream>
#include <memory>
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
    unique_ptr<Monster> enemy = make_unique<Monster>(Monster{"Slime", 30, 5});
    cout << "현재 적: " << enemy->name << endl;

    enemy = make_unique<Monster>(Monster{"Goblin", 45, 8});
    cout << "현재 적: " << enemy->name << endl;

    enemy.reset(new Monster{"Orc", 80, 12});
    cout << "현재 적: " << enemy->name << endl;
    return 0;
}
```

**실행 결과**

```text
현재 적: Slime
현재 적: Goblin
현재 적: Orc
```

- 10-6에서는 포인터에 새 주소를 덮어쓰면 예전 칸이 샜습니다. `unique_ptr`는 새것을 받는 순간 예전에 소유하던 것을 해제합니다. 슬라임과 고블린은 덮어쓸 때 해제되고, 오크는 `main`이 끝날 때 해제됩니다.
- `enemy.reset(new Monster{...})`도 같은 일을 합니다. 새로 쓰는 코드는 `make_unique`를 대입하는 쪽을 씁니다. `new`를 직접 쓰지 않아도 되기 때문입니다.

**`get`으로 주소만 빌리기**

원시 포인터를 받는 함수에 넘기거나 잠깐 가리켜 둘 때는 `get()`으로 주소를 얻습니다.

```cpp
#include <iostream>
#include <memory>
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
    unique_ptr<Monster> boss = make_unique<Monster>(Monster{"Dragon", 300, 30});

    Monster* view = boss.get();
    view->hp -= 50;

    cout << "view로 본 HP: " << view->hp << endl;
    cout << "boss로 본 HP: " << boss->hp << endl;
    return 0;
}
```

**실행 결과**

```text
view로 본 HP: 250
boss로 본 HP: 250
```

- `view`와 `boss`는 같은 `Monster`를 가리킵니다. `view`로 바꾼 값이 `boss`로도 보입니다.
- 소유자는 여전히 `boss` 하나입니다. `view`는 보기만 하는 포인터이므로 `delete view;`를 쓰면 안 됩니다. `boss`가 사라질 때 한 번 더 해제되어 이중 해제가 됩니다.
- `boss`가 사라지거나 `reset`되면 `view`는 댕글링 포인터가 됩니다. `get()`으로 얻은 주소는 소유자보다 오래 들고 있지 않습니다.

**`release`는 해제가 아니다**

이름이 비슷해서 헷갈리기 쉬운 함수가 `release()`입니다. `release()`는 메모리를 해제하지 않습니다. 소유권만 내려놓고 주소를 돌려줍니다.

```cpp
#include <iostream>
#include <memory>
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
    unique_ptr<Monster> boss = make_unique<Monster>(Monster{"Dragon", 300, 30});

    Monster* raw = boss.release();

    cout << boolalpha;
    cout << "boss가 비었는가: " << (boss == nullptr) << endl;
    cout << "raw가 가리키는 몬스터: " << raw->name << endl;

    delete raw;
    raw = nullptr;
    return 0;
}
```

**실행 결과**

```text
boss가 비었는가: true
raw가 가리키는 몬스터: Dragon
```

- `release()` 뒤에 `boss`는 비었지만 드래곤은 힙에 그대로 있습니다. 이제 해제할 책임은 주소를 받은 `raw` 쪽에 있습니다. `delete raw;`를 빼면 누수입니다.
- `boss.release();`처럼 반환값을 받지 않고 쓰면 그 자리에서 누수가 됩니다. 해제하려던 것이라면 `reset()`을 써야 합니다.
- `release()`는 원시 포인터로 소유권을 받아 가는 옛 함수에 넘길 때만 씁니다.

| 함수 | 메모리 | 스마트 포인터 |
|---|---|---|
| `reset()` | 해제함 | 비게 됨 |
| `release()` | 해제하지 않음 | 비게 됨 |
| `get()` | 그대로 | 그대로 |

### 10-12 `unique_ptr`는 복사할 수 없다

`unique_ptr`는 소유자가 하나뿐임을 보장합니다. 그래서 복사가 막혀 있습니다.

```cpp
#include <iostream>
#include <memory>
using namespace std;

int main()
{
    unique_ptr<int> a = make_unique<int>(100);
    unique_ptr<int> b = a;

    cout << *b << endl;
    return 0;
}
```

컴파일하면 `unique_ptr<int> b = a;` 줄에서 다음 오류가 납니다.

```text
error C2280: 'std::unique_ptr<int,std::default_delete<int>>::unique_ptr(const std::unique_ptr<int,std::default_delete<int>> &)': 삭제된 함수를 참조하려고 합니다.
```

- "삭제된 함수"는 일부러 쓰지 못하게 막아 둔 함수라는 뜻입니다. `unique_ptr`를 복사하는 함수가 막혀 있어서 `b = a`를 컴파일할 수 없습니다.
- 복사가 된다면 `a`와 `b`가 같은 칸을 소유하게 됩니다. 둘이 사라질 때 각자 해제하므로 10-8의 이중 해제가 됩니다. `unique_ptr`는 이 실수를 실행하기 전에 컴파일 오류로 막습니다.

**`std::move`로 소유권 넘기기**

복사는 안 되지만 소유권을 다른 `unique_ptr`로 넘길 수는 있습니다. `<utility>` 헤더의 **`std::move`**로 감싸서 넘깁니다. `<memory>`를 포함하면 함께 쓸 수 있습니다.

```cpp
#include <iostream>
#include <memory>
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
    unique_ptr<Monster> a = make_unique<Monster>(Monster{"Orc", 80, 12});
    cout << boolalpha;
    cout << "넘기기 전 a가 비었는가: " << (a == nullptr) << endl;

    unique_ptr<Monster> b = std::move(a);

    cout << "넘긴 뒤 a가 비었는가: " << (a == nullptr) << endl;
    cout << "b: " << b->name << " HP " << b->hp << endl;
    return 0;
}
```

**실행 결과**

```text
넘기기 전 a가 비었는가: false
넘긴 뒤 a가 비었는가: true
b: Orc HP 80
```

```text
넘기기 전                              std::move(a)로 넘긴 뒤
┌─────┐      ┌───────────────┐        ┌─────────────┐
│  a  ├─────▶│ Orc  80  12   │        │ a: 비어 있음 │
└─────┘      └───────────────┘        └─────────────┘
┌─────────────┐                       ┌─────┐      ┌───────────────┐
│ b: 아직 없음 │                       │  b  ├─────▶│ Orc  80  12   │
└─────────────┘                       └─────┘      └───────────────┘
```

- `std::move(a)`는 "`a`가 가진 것을 가져가도 좋다"는 표시입니다. `b`가 오크의 소유권을 가져가고 `a`는 빈 상태가 됩니다.
- 힙의 오크는 움직이지 않습니다. 복사되지도 않습니다. 소유자만 `a`에서 `b`로 바뀝니다.
- 넘긴 뒤의 `a`는 `nullptr`과 같으므로 `a->name`처럼 쓰면 안 됩니다. 넘겨준 변수는 다시 값을 넣기 전까지 쓰지 않습니다.
- `using namespace std;`가 있어도 `std::move`는 `std::`를 붙여 씁니다. 소유권을 넘기는 줄이 눈에 잘 띄게 하는 관례입니다.

`std::move`가 하는 일은 Chapter 22에서 다룹니다. 지금은 "`unique_ptr`의 소유권을 넘길 때 감싸는 함수"로 씁니다.

### 10-13 함수와 `unique_ptr`

10-9에서는 `Monster*` 매개변수만 보고 함수가 읽기만 하는지, 해제까지 하는지 알 수 없었습니다. `unique_ptr`를 쓰면 함수의 선언이 소유권을 말해 줍니다. 경우는 세 가지입니다.

| 하려는 일 | 매개변수 또는 반환형 | 호출하는 모양 |
|---|---|---|
| 빌려주기: 함수가 쓰기만 함 | `const Monster&`, `Monster&`, `Monster*` | `PrintStatus(*boss)`, `Heal(boss.get(), 20)` |
| 넘겨주기: 함수가 소유권을 가져감 | `unique_ptr<Monster>` | `Banish(std::move(boss))` |
| 만들어 돌려주기: 호출한 쪽이 소유권을 받음 | 반환형 `unique_ptr<Monster>` | `auto boss = Spawn("Orc", 2);` |

**빌려주기**

함수가 몬스터를 읽거나 고치기만 하고 소유권에는 관심이 없다면, 매개변수는 Chapter 08에서 쓰던 참조 그대로입니다. 호출할 때 `*boss`로 가리키는 대상을 넘깁니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

void PrintStatus(const Monster& m)
{
    cout << m.name << " HP " << m.hp << endl;
}

void TakeDamage(Monster& m, int amount)
{
    m.hp -= amount;
}

void Heal(Monster* m, int amount)
{
    if (m == nullptr)
    {
        cout << "회복할 대상이 없습니다." << endl;
        return;
    }
    m->hp += amount;
}

int main()
{
    unique_ptr<Monster> boss = make_unique<Monster>(Monster{"Orc", 80, 12});
    unique_ptr<Monster> nobody;

    PrintStatus(*boss);
    TakeDamage(*boss, 30);
    PrintStatus(*boss);

    Heal(boss.get(), 20);
    Heal(nobody.get(), 20);
    PrintStatus(*boss);
    return 0;
}
```

**실행 결과**

```text
Orc HP 80
Orc HP 50
회복할 대상이 없습니다.
Orc HP 70
```

- `PrintStatus`와 `TakeDamage`는 `Monster`가 스택에 있는지, 힙에 있는지, 누가 소유하는지 알 필요가 없습니다. `unique_ptr`를 쓰기 전에 만든 함수를 고치지 않고 그대로 씁니다.
- 대상이 없을 수도 있는 함수는 Chapter 09의 기준대로 포인터를 받습니다. `get()`은 빈 `unique_ptr`에서 `nullptr`을 돌려주므로 `Heal(nobody.get(), 20);`은 안전하게 처리됩니다.
- 빌려 간 함수는 받은 것을 해제하지 않고, 함수가 끝난 뒤까지 주소를 보관하지도 않습니다.

**넘겨주기**

함수가 몬스터의 소유권을 가져가야 한다면 매개변수를 `unique_ptr<Monster>`로 받습니다. 복사할 수 없으므로 호출하는 쪽은 `std::move`로 넘겨야 합니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

void Banish(unique_ptr<Monster> m)
{
    cout << m->name << " 추방" << endl;
}

int main()
{
    unique_ptr<Monster> boss = make_unique<Monster>(Monster{"Orc", 80, 12});

    Banish(std::move(boss));

    cout << boolalpha;
    cout << "boss가 비었는가: " << (boss == nullptr) << endl;
    return 0;
}
```

**실행 결과**

```text
Orc 추방
boss가 비었는가: true
```

- `Banish(std::move(boss));`에서 오크의 소유권이 `main`의 `boss`에서 `Banish`의 매개변수 `m`으로 넘어갑니다. `m`은 `Banish`가 끝날 때 사라지므로 오크도 그때 해제됩니다.
- 호출한 뒤 `boss`는 비어 있습니다. 10-9의 `Defeat(orc)` 뒤에는 `orc`가 댕글링 포인터로 남았지만, 여기서는 검사할 수 있는 빈 상태가 됩니다.
- `Banish(boss);`라고 쓰면 10-12와 같은 C2280 오류가 납니다. 소유권이 넘어가는 호출에는 반드시 `std::move`가 보이게 됩니다.

**만들어 돌려주기**

힙에 만들어 돌려주는 함수는 반환형을 `unique_ptr<Monster>`로 씁니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

unique_ptr<Monster> Spawn(const string& name, int level)
{
    return make_unique<Monster>(Monster{name, 30 * level, 5 * level});
}

int main()
{
    for (int level = 1; level <= 3; level++)
    {
        unique_ptr<Monster> m = Spawn("Slime", level);
        cout << "레벨 " << level << " " << m->name << " HP " << m->hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
레벨 1 Slime HP 30
레벨 2 Slime HP 60
레벨 3 Slime HP 90
```

- 함수가 돌려주는 `unique_ptr`는 받는 쪽으로 소유권이 그대로 넘어갑니다. `return`에는 `std::move`를 쓰지 않습니다.
- 반환형 `unique_ptr<Monster>`가 "받은 쪽이 소유자"라고 말해 줍니다. 10-6의 `Monster* Spawn(...)`에서는 받은 쪽이 `delete`를 잊어 세 마리가 샜습니다. 여기서는 `m`이 반복문의 블록 끝에서 사라질 때마다 슬라임이 해제됩니다.

10-9의 세 함수를 다시 쓰면 선언만 보고 구분할 수 있습니다.

| 10-9의 선언 | 하는 일 | 소유권을 드러낸 선언 |
|---|---|---|
| `void PrintStatus(Monster* m)` | 읽기만 함 | `void PrintStatus(const Monster& m)` |
| `void SetTarget(Monster* m)` | 주소를 보관함 | `void SetTarget(Monster* m)` |
| `void Defeat(Monster* m)` | 해제함 | `void Defeat(unique_ptr<Monster> m)` |

원시 포인터 `Monster*`는 "소유하지 않고 가리키기만 한다"는 뜻으로만 남습니다. 해제할 책임이 있는 곳에는 항상 `unique_ptr`가 보입니다.

### 10-14 `vector<unique_ptr<Monster>>`

힙에 만든 몬스터 여러 마리는 `unique_ptr`를 원소로 갖는 `vector`에 담습니다. 10-5의 포인터 배열 `Monster* field[3]`을 대신합니다.

```cpp
#include <iostream>
#include <memory>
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
    vector<unique_ptr<Monster>> field;

    field.push_back(make_unique<Monster>(Monster{"Slime", 30, 5}));
    field.push_back(make_unique<Monster>(Monster{"Goblin", 45, 8}));

    unique_ptr<Monster> orc = make_unique<Monster>(Monster{"Orc", 80, 12});
    field.push_back(std::move(orc));

    for (const auto& m : field)
    {
        cout << m->name << " HP " << m->hp << endl;
    }

    field[0]->hp -= 10;
    cout << field[0]->name << " HP " << field[0]->hp << endl;
    cout << "몬스터 수: " << field.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Slime HP 30
Goblin HP 45
Orc HP 80
Slime HP 20
몬스터 수: 3
```

```text
field (vector)                     힙
┌──────────┐                      ┌───────────────────┐
│ field[0] ├─────────────────────▶│ Slime   20    5   │
├──────────┤                      └───────────────────┘
│ field[1] ├─────────────────────▶┌───────────────────┐
├──────────┤                      │ Goblin  45    8   │
│ field[2] ├────────────┐         └───────────────────┘
└──────────┘            └────────▶┌───────────────────┐
                                  │ Orc     80    12  │
                                  └───────────────────┘
```

- `make_unique`의 결과를 바로 `push_back`에 넣으면 소유권이 `vector`의 원소로 들어갑니다.
- 이미 변수에 담긴 `unique_ptr`는 복사할 수 없으므로 `std::move(orc)`로 넘깁니다. 그 뒤 `orc`는 비어 있습니다.
- 원소가 `unique_ptr`이므로 `field[0]->hp`처럼 `->`를 씁니다.
- 범위 기반 for는 `const auto&`나 `auto&`로 받습니다. `for (auto m : field)`는 원소를 복사하려는 것이므로 C2280 오류가 납니다. `const auto& m`이어도 `m`이 가리키는 몬스터의 `hp`는 바꿀 수 있습니다. 바꿀 수 없는 것은 스마트 포인터 `m` 자신입니다.
- `field`가 사라질 때 원소인 `unique_ptr`들이 사라지고, 각자 소유한 몬스터를 해제합니다. 해제하는 반복문이 필요 없습니다.

**쓰러진 몬스터 제거하기**

`vector`에서 원소를 지우면 그 원소인 `unique_ptr`가 사라지고, 소유하던 몬스터도 해제됩니다.

```cpp
#include <iostream>
#include <memory>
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
    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Monster>(Monster{"Slime", 30, 5}));
    field.push_back(make_unique<Monster>(Monster{"Goblin", 45, 8}));
    field.push_back(make_unique<Monster>(Monster{"Orc", 80, 12}));

    for (auto& m : field)
    {
        m->hp -= 40;
    }

    for (size_t i = 0; i < field.size(); )
    {
        if (field[i]->hp <= 0)
        {
            cout << field[i]->name << " 제거" << endl;
            field.erase(field.begin() + i);
        }
        else
        {
            i++;
        }
    }

    cout << "남은 몬스터: " << field.size() << endl;
    for (const auto& m : field)
    {
        cout << m->name << " HP " << m->hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Slime 제거
남은 몬스터: 2
Goblin HP 5
Orc HP 40
```

- 모든 몬스터에게 40의 피해를 주면 슬라임은 -10, 고블린은 5, 오크는 40이 됩니다.
- `field.erase(field.begin() + i);`가 `i`번째 원소를 지웁니다. 지워진 `unique_ptr`가 슬라임을 해제합니다. `delete`를 쓰는 줄이 없습니다.
- 원소를 지우면 뒤의 원소가 한 칸씩 당겨지므로, 지운 경우에는 `i`를 늘리지 않고 같은 자리를 다시 검사합니다. 그래서 `i++`를 `for`의 괄호가 아니라 `else` 안에 둡니다.

**`vector<Monster>`와 다른 점**

Chapter 09에서 `vector<Monster>`에 원소를 추가하면 원소들이 새 자리로 옮겨져, 전에 얻어 둔 원소의 주소가 무효가 되는 것을 다뤘습니다. `vector<unique_ptr<Monster>>`에서는 `vector`가 옮기는 것이 스마트 포인터뿐이고, 몬스터는 힙의 제자리에 그대로 있습니다.

```cpp
#include <iostream>
#include <memory>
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
    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Monster>(Monster{"Dragon", 300, 30}));

    Monster* target = field[0].get();

    for (int i = 1; i <= 10; i++)
    {
        field.push_back(make_unique<Monster>(Monster{"Slime", 30, 5}));
    }

    cout << boolalpha;
    cout << "몬스터 수: " << field.size() << endl;
    cout << "target이 여전히 첫 몬스터인가: " << (target == field[0].get()) << endl;
    cout << "target: " << target->name << " HP " << target->hp << endl;
    return 0;
}
```

**실행 결과**

```text
몬스터 수: 11
target이 여전히 첫 몬스터인가: true
target: Dragon HP 300
```

- `push_back`을 열 번 하는 동안 `vector`의 용량이 여러 번 바뀌었지만 `target`은 계속 같은 드래곤을 가리킵니다.
- `target`이 무효가 되는 때는 그 몬스터가 해제될 때입니다. 드래곤을 `erase`하면 `target`은 댕글링 포인터가 되므로, 지우는 곳에서 `target`을 `nullptr`로 바꿔야 합니다.

**`unique_ptr<int[]>`**

배열을 소유하는 `unique_ptr`도 있습니다. 꺾쇠 안에 `int[]`처럼 적고, 원소는 `[]`로 접근합니다. 사라질 때 `delete[]`로 해제합니다.

```cpp
#include <iostream>
#include <memory>
using namespace std;

int main()
{
    int count = 3;
    unique_ptr<int[]> scores = make_unique<int[]>(count);

    for (int i = 0; i < count; i++)
    {
        scores[i] = (i + 1) * 10;
    }

    for (int i = 0; i < count; i++)
    {
        cout << scores[i] << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
10 20 30
```

`make_unique<int[]>(count)`는 `count`칸을 0으로 채워 만듭니다. 다만 길이를 따로 들고 다녀야 하고 크기를 바꿀 수도 없습니다. 길이가 실행 중에 정해지는 배열이 필요하면 `vector`를 먼저 고릅니다.

### 10-15 `shared_ptr`

소유자를 하나로 정할 수 없는 경우가 있습니다. 퀘스트 기록도, 미니맵도 같은 드래곤을 가리키는데, 둘 중 어느 쪽이 먼저 사라질지 알 수 없다고 합시다. 한쪽을 소유자로 정하면 그쪽이 먼저 사라졌을 때 다른 쪽이 댕글링 포인터를 들게 됩니다.

**`shared_ptr`**는 여러 소유자가 메모리 하나를 함께 소유하는 스마트 포인터입니다. 소유자가 몇인지 세어 두었다가 마지막 소유자가 사라질 때 메모리를 해제합니다. 이 수를 **참조 횟수**라고 하고 `use_count()`로 읽습니다. 만들 때는 **`make_shared`**를 씁니다.

```cpp
#include <iostream>
#include <memory>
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
    shared_ptr<Monster> a = make_shared<Monster>(Monster{"Dragon", 300, 30});
    cout << "a만 있을 때 소유자 수: " << a.use_count() << endl;

    shared_ptr<Monster> b = a;
    cout << "b = a 뒤 소유자 수: " << a.use_count() << endl;

    b->hp -= 100;
    cout << "a로 본 HP: " << a->hp << endl;

    {
        shared_ptr<Monster> c = a;
        cout << "블록 안 소유자 수: " << a.use_count() << endl;
    }
    cout << "블록 밖 소유자 수: " << a.use_count() << endl;

    b.reset();
    cout << "b.reset() 뒤 소유자 수: " << a.use_count() << endl;
    return 0;
}
```

**실행 결과**

```text
a만 있을 때 소유자 수: 1
b = a 뒤 소유자 수: 2
a로 본 HP: 200
블록 안 소유자 수: 3
블록 밖 소유자 수: 2
b.reset() 뒤 소유자 수: 1
```

```text
shared_ptr<Monster> b = a; 실행 후

┌─────┐
│  a  ├──────┐       ┌───────────────────┐
└─────┘      ├──────▶│ Dragon  300   30  │
┌─────┐      │       ├───────────────────┤
│  b  ├──────┘       │ 참조 횟수: 2       │
└─────┘              └───────────────────┘
```

- `shared_ptr`는 `unique_ptr`와 달리 복사할 수 있습니다. `b = a`는 드래곤을 복사하지 않고 소유자를 하나 늘립니다. 참조 횟수가 1에서 2가 됩니다.
- `a`와 `b`는 같은 드래곤을 가리키므로 `b->hp`를 바꾸면 `a->hp`로도 바뀐 값이 보입니다.
- 블록 안에서 `c`가 생기면 3이 되고, 블록이 끝나 `c`가 사라지면 다시 2가 됩니다.
- `b.reset();`은 `b`가 소유권을 내려놓는 것입니다. 참조 횟수가 1로 줄 뿐 드래곤은 해제되지 않습니다. `a`가 아직 소유하고 있기 때문입니다.
- `main`이 끝나 `a`가 사라지면 참조 횟수가 0이 되고, 그때 드래곤이 해제됩니다.

| 일어난 일 | 참조 횟수 |
|---|---|
| `make_shared`로 만듦 | 1 |
| 다른 `shared_ptr`에 복사됨 | 1 늘어남 |
| 소유자 하나가 사라지거나 `reset()`됨 | 1 줄어듦 |
| 0이 됨 | 메모리 해제 |

**퀘스트 기록과 미니맵**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

struct QuestLog
{
    string title;
    shared_ptr<Monster> target;
};

struct Minimap
{
    shared_ptr<Monster> marker;
};

int main()
{
    QuestLog quest;
    quest.title = "드래곤 토벌";
    Minimap minimap;

    {
        shared_ptr<Monster> dragon = make_shared<Monster>(Monster{"Dragon", 300, 30});
        quest.target = dragon;
        minimap.marker = dragon;
        cout << "블록 안 소유자 수: " << dragon.use_count() << endl;
    }

    cout << "블록 밖 소유자 수: " << quest.target.use_count() << endl;

    quest.target->hp -= 120;
    cout << "미니맵이 보는 " << minimap.marker->name << " HP " << minimap.marker->hp << endl;

    minimap.marker.reset();
    cout << "미니맵이 표시를 지운 뒤 소유자 수: " << quest.target.use_count() << endl;

    quest.target.reset();
    cout << boolalpha;
    cout << "퀘스트 대상이 비었는가: " << (quest.target == nullptr) << endl;
    return 0;
}
```

**실행 결과**

```text
블록 안 소유자 수: 3
블록 밖 소유자 수: 2
미니맵이 보는 Dragon HP 180
미니맵이 표시를 지운 뒤 소유자 수: 1
퀘스트 대상이 비었는가: true
```

- 블록 안에서는 `dragon`, `quest.target`, `minimap.marker` 세 곳이 드래곤을 소유합니다.
- 블록이 끝나 `dragon` 변수가 사라져도 드래곤은 남습니다. 소유자가 둘 남아 있기 때문입니다. 처음 만든 변수가 사라졌는데도 메모리가 유지되는 점이 `unique_ptr`와 다릅니다.
- 미니맵과 퀘스트 기록이 어떤 순서로 소유권을 내려놓든, 마지막 하나가 내려놓는 순간에 드래곤이 해제됩니다. 누가 마지막인지 코드를 쓰는 사람이 미리 알 필요가 없습니다.
- `shared_ptr`도 `if (p)`, `p == nullptr`, `get()`, `reset()`을 `unique_ptr`와 같은 뜻으로 씁니다.

**주의할 점**

- `shared_ptr`는 참조 횟수를 따로 저장하고 복사할 때마다 고치므로 `unique_ptr`보다 느리고 메모리를 더 씁니다. 소유자가 하나로 정해지는 곳에는 `unique_ptr`를 씁니다.
- 함수가 대상을 쓰기만 한다면 `shared_ptr`를 넘기지 않고 10-13처럼 `*p`를 참조로 넘깁니다.
- 원시 포인터 하나로 `shared_ptr`를 두 번 만들면 안 됩니다. 두 `shared_ptr`가 서로를 모른 채 참조 횟수를 따로 세어 이중 해제가 됩니다. 소유자를 늘릴 때는 항상 기존 `shared_ptr`를 복사합니다.

### 10-16 `weak_ptr`

**`weak_ptr`**는 `shared_ptr`가 소유한 대상을 소유하지 않고 지켜보기만 하는 스마트 포인터입니다. `weak_ptr`가 가리켜도 참조 횟수는 늘지 않습니다. 대상이 아직 살아 있는지 물어볼 수 있다는 점이 원시 포인터와 다릅니다.

| 쓰는 법 | 하는 일 |
|---|---|
| `weak_ptr<Monster> w = sp;` | `shared_ptr`인 `sp`의 대상을 지켜봄. 참조 횟수는 그대로 |
| `w.expired()` | 대상이 이미 해제되었으면 `true` |
| `w.lock()` | 대상이 살아 있으면 그 대상을 소유하는 `shared_ptr`를, 해제되었으면 빈 `shared_ptr`를 돌려줌 |

`weak_ptr`에는 `*`와 `->`가 없습니다. 대상을 쓰려면 `lock()`으로 `shared_ptr`를 얻어야 합니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

void Report(const weak_ptr<Monster>& watcher)
{
    shared_ptr<Monster> locked = watcher.lock();
    if (locked)
    {
        cout << "지켜보는 대상: " << locked->name << " HP " << locked->hp << endl;
    }
    else
    {
        cout << "지켜보던 대상이 이미 없습니다." << endl;
    }
}

int main()
{
    weak_ptr<Monster> watcher;
    cout << boolalpha;

    {
        shared_ptr<Monster> dragon = make_shared<Monster>(Monster{"Dragon", 300, 30});
        watcher = dragon;

        cout << "소유자 수: " << dragon.use_count() << endl;
        cout << "expired: " << watcher.expired() << endl;
        Report(watcher);
    }

    cout << "expired: " << watcher.expired() << endl;
    Report(watcher);
    return 0;
}
```

**실행 결과**

```text
소유자 수: 1
expired: false
지켜보는 대상: Dragon HP 300
expired: true
지켜보던 대상이 이미 없습니다.
```

- `watcher = dragon;` 뒤에도 소유자 수는 1입니다. `weak_ptr`는 소유자가 아닙니다.
- 블록이 끝나 `dragon`이 사라지면 참조 횟수가 0이 되어 드래곤이 해제됩니다. `watcher`가 지켜보고 있었지만 해제를 막지 못합니다.
- 해제된 뒤 `expired()`는 `true`가 되고 `lock()`은 빈 `shared_ptr`를 돌려줍니다. 원시 포인터였다면 댕글링 포인터가 되어 검사할 방법이 없었을 자리에서, `weak_ptr`는 "이미 없다"는 답을 줍니다. 10-15에서 참조 횟수가 0이 되면 해제된다고 한 것을 여기서 `expired()`로 확인할 수 있습니다.
- `lock()`으로 얻은 `locked`는 `shared_ptr`이므로, `locked`가 살아 있는 동안에는 대상이 해제되지 않습니다. 쓰는 도중에 대상이 사라질 걱정이 없습니다.

**서로를 소유하면 해제되지 않는다**

`weak_ptr`가 꼭 필요한 경우는 두 대상이 서로를 `shared_ptr`로 가리킬 때입니다. 두 캐릭터가 서로를 파트너로 가리키는 프로그램에 누수 검사를 켭니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Character
{
    string name;
    shared_ptr<Character> partner;
};

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    shared_ptr<Character> arin = make_shared<Character>();
    arin->name = "Arin";
    shared_ptr<Character> bora = make_shared<Character>();
    bora->name = "Bora";

    arin->partner = bora;
    bora->partner = arin;

    cout << "Arin 소유자 수: " << arin.use_count() << endl;
    cout << "Bora 소유자 수: " << bora.use_count() << endl;
    cout << arin->name << "의 파트너: " << arin->partner->name << endl;
    return 0;
}
```

**실행 결과**

```text
Arin 소유자 수: 2
Bora 소유자 수: 2
Arin의 파트너: Bora
```

콘솔 창의 출력은 정상입니다. 그런데 출력 창에 누수 보고서가 나옵니다.

**실행 결과(한 예)**

```text
Detected memory leaks!
Dumping objects ->
{188} normal block at 0x0000013450EBF770, 16 bytes long.
 Data: <@L P4           > 40 4C EC 50 34 01 00 00 00 00 00 00 00 00 00 00
{187} normal block at 0x0000013450EC4C30, 72 bytes long.
 Data: <Xf              > 58 66 84 E2 F7 7F 00 00 01 00 00 00 01 00 00 00
{186} normal block at 0x0000013450EC00D0, 16 bytes long.
 Data: < N P4           > 80 4E EC 50 34 01 00 00 00 00 00 00 00 00 00 00
{185} normal block at 0x0000013450EC4E70, 72 bytes long.
 Data: <Xf              > 58 66 84 E2 F7 7F 00 00 01 00 00 00 01 00 00 00
Object dump complete.
```

`delete`를 한 번도 쓰지 않았고 스마트 포인터만 썼는데도 메모리가 샜습니다.

```text
main이 끝나기 직전                        main이 끝난 뒤

arin ──▶┌──────────────────┐             ┌──────────────────┐
        │ Arin             │             │ Arin             │
   ┌───▶│ partner ─────────┼──┐     ┌───▶│ partner ─────────┼──┐
   │    │ 참조 횟수: 2      │  │     │    │ 참조 횟수: 1      │  │
   │    └──────────────────┘  │     │    └──────────────────┘  │
   │    ┌──────────────────┐  │     │    ┌──────────────────┐  │
   │    │ Bora             │◀─┘     │    │ Bora             │◀─┘
   └────┼───────── partner │        └────┼───────── partner │
bora ──▶│ 참조 횟수: 2      │             │ 참조 횟수: 1      │
        └──────────────────┘             └──────────────────┘
                                          변수는 사라졌지만 서로가 서로를 소유
```

- Arin을 소유하는 것은 변수 `arin`과 Bora의 `partner`입니다. 그래서 참조 횟수가 2입니다. Bora도 마찬가지입니다.
- `main`이 끝나 변수 `arin`과 `bora`가 사라지면 참조 횟수는 각각 1이 됩니다. 0이 아니므로 아무것도 해제되지 않습니다.
- Arin이 해제되려면 Bora의 `partner`가 사라져야 하고, 그러려면 Bora가 해제되어야 합니다. Bora가 해제되려면 Arin이 먼저 해제되어야 합니다. 서로를 기다리므로 영원히 0이 되지 않습니다. 이것을 **순환 참조**라고 합니다.
- 보고서의 72바이트 블록 두 개가 Arin과 Bora입니다. `make_shared`는 대상과 참조 횟수를 한 블록에 함께 만들기 때문에 `Character`보다 조금 큽니다. 16바이트 블록 두 개는 캐릭터마다 `string`이 따로 받은 작은 블록입니다.

**한쪽을 `weak_ptr`로 바꾼다**

`partner`를 `weak_ptr`로 바꾸면 파트너를 가리키되 소유하지는 않습니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Character
{
    string name;
    weak_ptr<Character> partner;
};

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    shared_ptr<Character> arin = make_shared<Character>();
    arin->name = "Arin";
    shared_ptr<Character> bora = make_shared<Character>();
    bora->name = "Bora";

    arin->partner = bora;
    bora->partner = arin;

    cout << "Arin 소유자 수: " << arin.use_count() << endl;
    cout << "Bora 소유자 수: " << bora.use_count() << endl;

    shared_ptr<Character> partner = arin->partner.lock();
    if (partner)
    {
        cout << arin->name << "의 파트너: " << partner->name << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Arin 소유자 수: 1
Bora 소유자 수: 1
Arin의 파트너: Bora
```

- 참조 횟수가 둘 다 1입니다. `partner`는 지켜보기만 하므로 수에 들어가지 않습니다.
- `main`이 끝나 변수 `arin`과 `bora`가 사라지면 참조 횟수가 0이 되어 둘 다 해제됩니다. 출력 창에 누수 보고서가 나오지 않습니다.
- 파트너의 이름을 읽을 때는 `arin->partner->name` 대신 `lock()`으로 `shared_ptr`를 얻어 검사한 뒤 씁니다.

서로를 가리키는 구조에서는 "누가 누구를 소유하는가"를 한 방향으로 정합니다. 소유하는 쪽은 `shared_ptr`, 거꾸로 가리키는 쪽은 `weak_ptr`를 씁니다. 길드가 멤버를 소유하고 멤버는 자기 길드를 `weak_ptr`로 가리키는 구조가 그 예입니다.

### 10-17 무엇을 쓸까

값을 어디에 어떻게 둘지는 위에서부터 차례로 따져 고릅니다. 위쪽일수록 단순하고 실수할 곳이 적습니다.

| 순서 | 상황 | 고르는 것 |
|---|---|---|
| 1 | 블록 안에서만 쓰고 크기가 정해져 있음 | 지역 변수 |
| 2 | 개수나 길이가 실행 중에 정해짐 | `vector`, `string` |
| 3 | 힙에 하나를 만들어야 하고 소유자가 하나임 | `unique_ptr` |
| 4 | 소유자가 여럿이고 누가 마지막일지 알 수 없음 | `shared_ptr`, 거꾸로 가리키는 쪽은 `weak_ptr` |
| 5 | 문법을 익힐 때, 옛 코드나 C 라이브러리를 다룰 때 | `new`와 `delete`를 직접 |

- 대부분의 값은 1번과 2번으로 충분합니다. `int`, `Monster` 하나, `vector<Monster>`는 힙을 직접 다루지 않아도 됩니다.
- 3번이 필요한 때는 함수가 끝난 뒤에도 남아야 하고 주소가 바뀌면 안 되는 대상을 만들 때입니다. 10-14의 몬스터 목록이 그 예입니다.
- 4번은 3번으로 풀 수 없을 때만 고릅니다.
- 원시 포인터와 참조는 사라지지 않습니다. "소유하지 않고 보기만 하는" 자리에 그대로 씁니다. 함수 매개변수 `const Monster&`, 현재 타깃을 가리키는 `Monster*`가 그 예입니다. 원시 포인터에 `delete`를 쓰는 코드만 사라집니다.

**`vector`와 `string`이 이미 하는 일**

`vector`는 안에서 `new[]`로 배열을 만들고, 원소가 늘면 더 큰 배열을 만들어 옮기고, 자신이 사라질 때 `delete[]`로 해제합니다. `string`도 긴 글자를 힙에 두고 같은 방식으로 관리합니다. 둘 다 이 장의 규칙을 내부에서 대신 지켜 주는 자료형입니다.

10-4의 프로그램을 `vector`로 다시 씁니다. 3, 30, 45, 80을 차례로 입력합니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int count = 0;
    cout << "몬스터 수: ";
    cin >> count;

    vector<int> hps(count);

    for (int i = 0; i < count; i++)
    {
        cout << i + 1 << "번 HP: ";
        cin >> hps[i];
    }

    int total = 0;
    for (int hp : hps)
    {
        total += hp;
    }
    cout << "HP 합계: " << total << endl;
    return 0;
}
```

**실행 결과**

```text
몬스터 수: 3
1번 HP: 30
2번 HP: 45
3번 HP: 80
HP 합계: 155
```

| `new[]`로 직접 | `vector`로 |
|---|---|
| `int* hps = new int[count];` | `vector<int> hps(count);` |
| 길이를 `count`에 따로 보관 | `hps.size()`로 언제든 알 수 있음 |
| 범위 기반 for를 쓸 수 없음 | 쓸 수 있음 |
| 크기를 바꾸려면 새 배열을 만들어 옮김 | `push_back`, `resize` |
| `delete[] hps;`를 직접 씀 | 쓰지 않음 |

- `vector<int> hps(count);`는 원소 `count`개를 0으로 채워 만듭니다. 괄호를 쓴다는 점에 주의합니다. `vector<int> hps{count};`는 값이 `count`인 원소 하나를 만듭니다.
- 빠져나가는 길이 여러 개여도, 중간에 `return`해도 `hps`가 사라질 때 메모리가 해제됩니다.

실행 중에 길이가 정해지는 배열은 `vector`로 만듭니다. `new[]`와 `delete[]`는 `vector`가 안에서 무슨 일을 하는지 이해하고, 포인터와 길이를 따로 받는 옛 함수를 다룰 때를 위해 알아 둡니다.

### 10-18 종합: 몬스터 스포너

웨이브마다 몬스터를 만들어 필드에 올리고, 플레이어가 가장 약한 몬스터부터 공격해 쓰러뜨리는 프로그램입니다.

- 필드는 `vector<unique_ptr<Monster>>`입니다. 필드가 몬스터의 소유자입니다.
- `Spawn`은 `unique_ptr<Monster>`를 돌려주어 소유권을 호출한 쪽에 넘깁니다.
- 현재 타깃은 원시 포인터 `Monster*`입니다. 소유하지 않고 가리키기만 합니다.
- 타깃인 몬스터가 쓰러져 필드에서 지워질 때 `target`을 `nullptr`로 되돌립니다.
- 누수 검사를 켜 두었습니다.

```cpp
#define _CRTDBG_MAP_ALLOC
#include <cstdlib>
#include <crtdbg.h>
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

unique_ptr<Monster> Spawn(const string& name, int wave)
{
    int bonus = (wave - 1) * 10;

    if (name == "Slime")
    {
        return make_unique<Monster>(Monster{name, 30 + bonus, 5});
    }
    if (name == "Goblin")
    {
        return make_unique<Monster>(Monster{name, 45 + bonus, 8});
    }
    return make_unique<Monster>(Monster{name, 80 + bonus, 12});
}

void SpawnWave(vector<unique_ptr<Monster>>& field, int wave)
{
    field.push_back(Spawn("Goblin", wave));
    field.push_back(Spawn("Slime", wave));
    if (wave >= 2)
    {
        field.push_back(Spawn("Orc", wave));
    }
}

void PrintField(const vector<unique_ptr<Monster>>& field)
{
    for (const auto& m : field)
    {
        cout << "  " << m->name << " HP " << m->hp << endl;
    }
}

Monster* FindWeakest(const vector<unique_ptr<Monster>>& field)
{
    Monster* weakest = nullptr;

    for (const auto& m : field)
    {
        if (weakest == nullptr || m->hp < weakest->hp)
        {
            weakest = m.get();
        }
    }
    return weakest;
}

void RemoveDead(vector<unique_ptr<Monster>>& field, Monster*& target)
{
    for (size_t i = 0; i < field.size(); )
    {
        if (field[i]->hp <= 0)
        {
            cout << "  " << field[i]->name << " 쓰러짐" << endl;
            if (field[i].get() == target)
            {
                target = nullptr;
            }
            field.erase(field.begin() + i);
        }
        else
        {
            i++;
        }
    }
}

int main()
{
    _CrtSetDbgFlag(_CRTDBG_ALLOC_MEM_DF | _CRTDBG_LEAK_CHECK_DF);

    const int PlayerAttack = 30;
    vector<unique_ptr<Monster>> field;
    Monster* target = nullptr;

    for (int wave = 1; wave <= 2; wave++)
    {
        SpawnWave(field, wave);
        cout << "[웨이브 " << wave << "] 몬스터 " << field.size() << "마리" << endl;
        PrintField(field);

        while (!field.empty())
        {
            if (target == nullptr)
            {
                target = FindWeakest(field);
                cout << "타깃 변경: " << target->name << endl;
            }

            target->hp -= PlayerAttack;
            cout << "Arin의 공격! " << target->name << "에게 " << PlayerAttack << " 피해" << endl;
            RemoveDead(field, target);
        }
    }

    cout << "모든 웨이브 종료" << endl;
    return 0;
}
```

**실행 결과**

```text
[웨이브 1] 몬스터 2마리
  Goblin HP 45
  Slime HP 30
타깃 변경: Slime
Arin의 공격! Slime에게 30 피해
  Slime 쓰러짐
타깃 변경: Goblin
Arin의 공격! Goblin에게 30 피해
Arin의 공격! Goblin에게 30 피해
  Goblin 쓰러짐
[웨이브 2] 몬스터 3마리
  Goblin HP 55
  Slime HP 40
  Orc HP 90
타깃 변경: Slime
Arin의 공격! Slime에게 30 피해
Arin의 공격! Slime에게 30 피해
  Slime 쓰러짐
타깃 변경: Goblin
Arin의 공격! Goblin에게 30 피해
Arin의 공격! Goblin에게 30 피해
  Goblin 쓰러짐
타깃 변경: Orc
Arin의 공격! Orc에게 30 피해
Arin의 공격! Orc에게 30 피해
Arin의 공격! Orc에게 30 피해
  Orc 쓰러짐
모든 웨이브 종료
```

- `Spawn`의 반환형이 `unique_ptr<Monster>`이므로 `field.push_back(Spawn(...))`에서 소유권이 함수에서 `vector`의 원소로 곧바로 넘어갑니다. 중간에 `delete`를 맡을 변수가 없습니다.
- `PrintField`와 `FindWeakest`는 필드를 `const` 참조로 빌려 읽기만 합니다. `FindWeakest`는 `m.get()`으로 얻은 주소를 돌려줍니다. 필드가 비어 있으면 `nullptr`을 돌려줍니다.
- `main`의 `target`은 필드 안의 몬스터를 가리키기만 합니다. `vector`에 원소가 추가되어도 몬스터는 힙의 제자리에 있으므로 `target`은 무효가 되지 않습니다.
- `RemoveDead`는 `target`을 `Monster*&`로 받습니다. 지우려는 몬스터가 타깃이면 `erase`하기 전에 `target`을 `nullptr`로 바꿉니다. 이 줄이 없으면 `main`의 `target`은 해제된 몬스터를 가리키는 댕글링 포인터가 되고, 다음 `target->hp`가 해제 뒤 사용이 됩니다.
- `erase`가 원소인 `unique_ptr`를 없애면서 몬스터를 해제합니다. 프로그램 전체에 `new`도 `delete`도 없고, `F5`로 실행했을 때 출력 창에 누수 보고서가 나오지 않습니다.

## 연습문제

### 쉬움

#### 1. 골드 한 칸

`new`로 힙에 `int` 하나를 만들면서 100으로 초기화하고 출력하세요. 포인터를 통해 50을 더한 뒤 다시 출력하고, 메모리를 돌려준 다음 포인터에 `nullptr`을 넣으세요.

**출력 예**

```text
골드: 100
골드: 150
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* gold = new int(100);
    cout << "골드: " << *gold << endl;

    *gold += 50;
    cout << "골드: " << *gold << endl;

    delete gold;
    gold = nullptr;
    return 0;
}
```

`new int(100)`은 캐스트도 `sizeof`도 없이 `int*`를 돌려줍니다. `new` 한 번에 `delete` 한 번을 짝지웁니다.

</details>

#### 2. 누수 찾기: 물약 개수

다음 프로그램은 출력이 올바르지만 메모리가 샙니다. 새는 줄을 찾아 고치세요.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* potion = new int(3);
    cout << "물약: " << *potion << endl;

    potion = new int(5);
    cout << "물약: " << *potion << endl;

    delete potion;
    return 0;
}
```

**출력 예**

```text
물약: 3
물약: 5
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int* potion = new int(3);
    cout << "물약: " << *potion << endl;

    delete potion;
    potion = new int(5);
    cout << "물약: " << *potion << endl;

    delete potion;
    potion = nullptr;
    return 0;
}
```

`potion = new int(5);`가 3이 든 칸의 주소를 덮어써서 그 칸을 돌려줄 수 없게 됩니다. 덮어쓰기 전에 `delete potion;`을 먼저 씁니다. 값만 바꾸려는 것이라면 새로 받지 않고 `*potion = 5;`로 쓰는 것이 더 간단합니다.

</details>

#### 3. `vector`로 다시 쓰기

다음 프로그램은 수를 입력받아 거꾸로 출력합니다. `new[]`와 `delete[]`를 쓰지 않고 `vector`로 다시 쓰세요.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int count = 0;
    cin >> count;

    int* numbers = new int[count];
    for (int i = 0; i < count; i++)
    {
        cin >> numbers[i];
    }

    for (int i = count - 1; i >= 0; i--)
    {
        cout << numbers[i] << ' ';
    }
    cout << endl;

    delete[] numbers;
    return 0;
}
```

**입력 예**

```text
5
1 2 3 4 5
```

**출력 예**

```text
5 4 3 2 1
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int count = 0;
    cin >> count;

    vector<int> numbers(count);
    for (int i = 0; i < count; i++)
    {
        cin >> numbers[i];
    }

    for (int i = count - 1; i >= 0; i--)
    {
        cout << numbers[i] << ' ';
    }
    cout << endl;
    return 0;
}
```

`vector<int> numbers(count);`가 `count`칸을 만들고, `numbers`가 사라질 때 스스로 해제합니다. 바뀐 줄은 선언 한 줄이고, `delete[]` 줄은 없어졌습니다.

</details>

#### 4. `make_unique`로 만든 고블린

구조체 `Monster`를 정의하고 `make_unique`로 `Goblin`, HP 45, 공격력 8인 몬스터를 만드세요. 상태를 출력하고, 15의 피해를 두 번 주면서 그때마다 HP를 출력하세요.

**출력 예**

```text
Goblin HP 45 공격력 8
Goblin HP 30
Goblin HP 15
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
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
    unique_ptr<Monster> goblin = make_unique<Monster>(Monster{"Goblin", 45, 8});
    cout << goblin->name << " HP " << goblin->hp << " 공격력 " << goblin->attack << endl;

    for (int i = 0; i < 2; i++)
    {
        goblin->hp -= 15;
        cout << goblin->name << " HP " << goblin->hp << endl;
    }
    return 0;
}
```

`unique_ptr`도 멤버에 접근할 때 `->`를 씁니다.

</details>

#### 5. 소유자 수 예상하기

다음 프로그램의 출력을 실행하지 않고 적으세요.

```cpp
#include <iostream>
#include <memory>
using namespace std;

int main()
{
    shared_ptr<int> a = make_shared<int>(7);
    cout << a.use_count() << endl;

    shared_ptr<int> b = a;
    shared_ptr<int> c = b;
    cout << a.use_count() << endl;

    {
        shared_ptr<int> d = c;
        cout << c.use_count() << endl;
    }

    b.reset();
    cout << a.use_count() << endl;

    c = make_shared<int>(9);
    cout << a.use_count() << ' ' << c.use_count() << endl;
    return 0;
}
```

<details><summary>정답</summary>

```text
1
3
4
2
1 1
```

- `a`만 있을 때 1, `b`와 `c`가 복사해 가면 3입니다. `c = b`도 같은 대상의 소유자를 늘립니다.
- 블록 안에서 `d`가 더해져 4가 되고, 블록이 끝나면 3으로 돌아옵니다.
- `b.reset()`으로 2가 됩니다.
- `c`에 새 `make_shared`를 대입하면 `c`는 7이 든 칸의 소유권을 내려놓고 9가 든 새 칸을 혼자 소유합니다. 그래서 `a`는 1, `c`도 1입니다.

</details>

### 보통

#### 6. 입력한 수만큼 몬스터 만들기

몬스터의 수를 입력받고, 그 수만큼 이름, HP, 공격력을 입력받아 몬스터를 하나씩 힙에 만드세요. 주소는 `new Monster*[count]`로 만든 포인터 배열에 담습니다. HP가 가장 높은 몬스터를 출력하고, 받은 메모리를 모두 돌려주세요.

**입력 예**

```text
3
Slime 30 5
Orc 80 12
Goblin 45 8
```

**출력 예**

```text
가장 튼튼한 몬스터: Orc HP 80
```

<details><summary>정답</summary>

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
    int count = 0;
    cin >> count;

    Monster** field = new Monster*[count];

    for (int i = 0; i < count; i++)
    {
        string name;
        int hp = 0;
        int attack = 0;
        cin >> name >> hp >> attack;
        field[i] = new Monster{name, hp, attack};
    }

    Monster* strongest = field[0];
    for (int i = 1; i < count; i++)
    {
        if (field[i]->hp > strongest->hp)
        {
            strongest = field[i];
        }
    }
    cout << "가장 튼튼한 몬스터: " << strongest->name << " HP " << strongest->hp << endl;

    for (int i = 0; i < count; i++)
    {
        delete field[i];
    }
    delete[] field;
    return 0;
}
```

`new`는 포인터 배열에 한 번, 몬스터마다 한 번씩 실행됩니다. 몬스터는 `delete`로 하나씩, 포인터 배열은 `delete[]`로 돌려줍니다. 순서도 중요합니다. 포인터 배열을 먼저 돌려주면 몬스터들의 주소를 잃어버립니다. `strongest`는 가리키기만 하는 포인터이므로 `delete`하지 않습니다.

</details>

#### 7. 원시 포인터를 `unique_ptr`로 바꾸기

다음 프로그램은 누수 없이 동작하지만 `delete`를 두 군데에 써야 했습니다. `MakeItem`이 `unique_ptr<Item>`을 돌려주게 바꾸고, `PrintItem`은 `const` 참조로 빌려 받게 바꿔서 `delete`가 하나도 없게 만드세요.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price;
};

Item* MakeItem(const string& name, int price)
{
    return new Item{name, price};
}

void PrintItem(const Item* item)
{
    cout << item->name << " " << item->price << "G" << endl;
}

int main()
{
    int gold = 0;
    cin >> gold;

    Item* sword = MakeItem("Sword", 300);
    PrintItem(sword);

    if (gold < sword->price)
    {
        cout << "골드가 부족합니다." << endl;
        delete sword;
        return 0;
    }

    cout << "구매 완료. 남은 골드 " << gold - sword->price << endl;
    delete sword;
    return 0;
}
```

**입력 예**

```text
250
```

**출력 예**

```text
Sword 300G
골드가 부족합니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Item
{
    string name;
    int price;
};

unique_ptr<Item> MakeItem(const string& name, int price)
{
    return make_unique<Item>(Item{name, price});
}

void PrintItem(const Item& item)
{
    cout << item.name << " " << item.price << "G" << endl;
}

int main()
{
    int gold = 0;
    cin >> gold;

    unique_ptr<Item> sword = MakeItem("Sword", 300);
    PrintItem(*sword);

    if (gold < sword->price)
    {
        cout << "골드가 부족합니다." << endl;
        return 0;
    }

    cout << "구매 완료. 남은 골드 " << gold - sword->price << endl;
    return 0;
}
```

`main`을 빠져나가는 길이 두 개지만 어느 길에서도 `sword`가 사라지면서 아이템이 해제됩니다. 반환형 `unique_ptr<Item>`은 받은 쪽이 소유자임을, 매개변수 `const Item&`는 읽기만 한다는 것을 선언에서 말해 줍니다.

</details>

#### 8. 순환 참조 끊기

다음 프로그램은 두 방이 `next`와 `prev`로 서로를 가리킵니다. 블록이 끝난 뒤에도 로비가 해제되지 않아 `로비가 해제되었는가: false`가 출력됩니다. 한 멤버의 자료형을 바꿔 `true`가 출력되게 고치고, 동굴에서 이전 방의 이름을 읽는 줄도 그에 맞게 고치세요.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Room
{
    string name;
    shared_ptr<Room> next;
    shared_ptr<Room> prev;
};

int main()
{
    weak_ptr<Room> watcher;
    cout << boolalpha;

    {
        shared_ptr<Room> lobby = make_shared<Room>();
        lobby->name = "Lobby";
        shared_ptr<Room> cave = make_shared<Room>();
        cave->name = "Cave";

        lobby->next = cave;
        cave->prev = lobby;
        watcher = lobby;

        cout << "로비 소유자 수: " << lobby.use_count() << endl;
        cout << "동굴의 이전 방: " << cave->prev->name << endl;
    }

    cout << "로비가 해제되었는가: " << watcher.expired() << endl;
    return 0;
}
```

**출력 예**

```text
로비 소유자 수: 1
동굴의 이전 방: Lobby
로비가 해제되었는가: true
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Room
{
    string name;
    shared_ptr<Room> next;
    weak_ptr<Room> prev;
};

int main()
{
    weak_ptr<Room> watcher;
    cout << boolalpha;

    {
        shared_ptr<Room> lobby = make_shared<Room>();
        lobby->name = "Lobby";
        shared_ptr<Room> cave = make_shared<Room>();
        cave->name = "Cave";

        lobby->next = cave;
        cave->prev = lobby;
        watcher = lobby;

        cout << "로비 소유자 수: " << lobby.use_count() << endl;

        shared_ptr<Room> prev = cave->prev.lock();
        if (prev)
        {
            cout << "동굴의 이전 방: " << prev->name << endl;
        }
    }

    cout << "로비가 해제되었는가: " << watcher.expired() << endl;
    return 0;
}
```

고치기 전에는 로비가 동굴을, 동굴이 로비를 소유해서 로비의 소유자 수가 2였고, 블록이 끝나도 서로가 서로를 붙잡아 해제되지 않았습니다. `prev`를 `weak_ptr`로 바꾸면 "앞 방이 뒷방을 소유한다"는 한 방향만 남습니다. 로비의 소유자 수는 1이 되고, 블록이 끝나면 로비가 해제되고 이어서 동굴도 해제됩니다. `weak_ptr`에는 `->`가 없으므로 `lock()`으로 `shared_ptr`를 얻어 검사한 뒤 씁니다.

</details>

### 어려움

#### 9. 몬스터 관리 프로그램 고치기

다음 프로그램에는 메모리 누수가 두 곳, 이중 해제가 한 곳 있습니다.

1. 세 곳을 찾아 무엇이 문제인지 설명하세요.
2. 원시 포인터를 그대로 쓰면서 세 곳을 고치세요.
3. `unique_ptr`를 써서 `new`와 `delete`가 하나도 없는 프로그램으로 다시 쓰세요. `Spawn`은 `unique_ptr<Monster>`를 돌려주고, `Defeat`는 소유권을 넘겨받고, `TotalHp`는 빌려 받습니다.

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

Monster* Spawn(const string& name, int hp, int attack)
{
    return new Monster{name, hp, attack};
}

int TotalHp(Monster* a, Monster* b)
{
    int* total = new int(a->hp + b->hp);
    return *total;
}

void Defeat(Monster* m)
{
    cout << m->name << " 처치" << endl;
    delete m;
}

int main()
{
    Monster* slime = Spawn("Slime", 30, 5);
    Monster* goblin = Spawn("Goblin", 45, 8);
    cout << "HP 합계: " << TotalHp(slime, goblin) << endl;

    Monster* target = slime;
    Defeat(target);

    goblin = Spawn("Orc", 80, 12);
    cout << "새 몬스터: " << goblin->name << endl;

    delete slime;
    delete goblin;
    return 0;
}
```

**출력 예**

```text
HP 합계: 75
Slime 처치
새 몬스터: Orc
```

<details><summary>정답</summary>

| 위치 | 문제 | 까닭 |
|---|---|---|
| `TotalHp`의 `new int(...)` | 누수 | 합계를 힙에 만들고 값만 돌려준 뒤 주소를 잃어버림. 힙에 만들 이유가 없는 값 |
| `goblin = Spawn("Orc", 80, 12);` | 누수 | 고블린의 주소를 오크의 주소로 덮어씀 |
| `delete slime;` | 이중 해제 | `target`과 `slime`은 같은 슬라임을 가리키고, `Defeat(target)`이 이미 해제함 |

원시 포인터로 고친 프로그램입니다.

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

Monster* Spawn(const string& name, int hp, int attack)
{
    return new Monster{name, hp, attack};
}

int TotalHp(Monster* a, Monster* b)
{
    return a->hp + b->hp;
}

void Defeat(Monster* m)
{
    cout << m->name << " 처치" << endl;
    delete m;
}

int main()
{
    Monster* slime = Spawn("Slime", 30, 5);
    Monster* goblin = Spawn("Goblin", 45, 8);
    cout << "HP 합계: " << TotalHp(slime, goblin) << endl;

    Monster* target = slime;
    Defeat(target);
    target = nullptr;
    slime = nullptr;

    delete goblin;
    goblin = Spawn("Orc", 80, 12);
    cout << "새 몬스터: " << goblin->name << endl;

    delete goblin;
    goblin = nullptr;
    return 0;
}
```

`Defeat`가 해제한다는 사실은 함수 본문을 읽어야만 알 수 있고, 같은 슬라임을 가리키던 `target`과 `slime`을 둘 다 `nullptr`로 바꾸는 것도 사람이 기억해야 합니다.

`unique_ptr`로 다시 쓴 프로그램입니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
    int attack;
};

unique_ptr<Monster> Spawn(const string& name, int hp, int attack)
{
    return make_unique<Monster>(Monster{name, hp, attack});
}

int TotalHp(const Monster& a, const Monster& b)
{
    return a.hp + b.hp;
}

void Defeat(unique_ptr<Monster> m)
{
    cout << m->name << " 처치" << endl;
}

int main()
{
    unique_ptr<Monster> slime = Spawn("Slime", 30, 5);
    unique_ptr<Monster> goblin = Spawn("Goblin", 45, 8);
    cout << "HP 합계: " << TotalHp(*slime, *goblin) << endl;

    Defeat(std::move(slime));

    goblin = Spawn("Orc", 80, 12);
    cout << "새 몬스터: " << goblin->name << endl;
    return 0;
}
```

- `Defeat(std::move(slime));`에서 소유권이 넘어가고 `slime`은 빈 상태가 됩니다. 같은 슬라임을 가리키는 두 번째 소유자를 만들 방법이 없으므로 이중 해제가 일어날 수 없습니다.
- `goblin = Spawn(...)`은 새 몬스터를 받으면서 예전 고블린을 해제합니다.
- `TotalHp`는 참조로 빌려 읽고 합계를 값으로 돌려줍니다.

</details>

#### 10. 웨이브 전투

`vector<unique_ptr<Monster>>`인 필드와 현재 타깃을 가리키는 `Monster* target`으로 전투를 처리하는 프로그램을 만드세요. 명령을 한 줄에 하나씩 입력받아 `Q`가 나올 때까지 처리합니다.

| 명령 | 뜻 | 출력 |
|---|---|---|
| `S 이름 HP` | 몬스터를 만들어 필드에 추가 | `이름 등장` |
| `T 번호` | 필드의 번호째 몬스터를 타깃으로 지정. 번호는 1부터 | `타깃: 이름`, 범위를 벗어나면 `그런 몬스터가 없습니다.` |
| `A 피해` | 타깃을 공격 | `이름에게 피해 피해, HP 남은값`, 타깃이 없으면 `타깃이 없습니다.` |
| `B 피해` | 필드의 모든 몬스터를 공격 | `광역 공격 피해` |
| `P` | 필드 출력 | 몬스터마다 `이름 HP 값`, 타깃에는 뒤에 ` <- 타깃` |
| `Q` | 끝 | `남은 몬스터 N마리` |

`A`와 `B` 뒤에는 HP가 0 이하인 몬스터를 필드에서 지우고 `이름 쓰러짐`을 출력합니다. 지워지는 몬스터가 타깃이면 타깃을 `nullptr`로 되돌리고 `타깃이 사라졌습니다.`를 출력합니다. 해제된 몬스터를 가리키는 포인터가 남지 않아야 합니다.

**입력 예**

```text
S Slime 30
S Goblin 45
S Orc 80
T 2
A 20
P
B 30
A 10
P
Q
```

**출력 예**

```text
Slime 등장
Goblin 등장
Orc 등장
타깃: Goblin
Goblin에게 20 피해, HP 25
Slime HP 30
Goblin HP 25 <- 타깃
Orc HP 80
광역 공격 30
Slime 쓰러짐
Goblin 쓰러짐
타깃이 사라졌습니다.
타깃이 없습니다.
Orc HP 50
남은 몬스터 1마리
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

void RemoveDead(vector<unique_ptr<Monster>>& field, Monster*& target)
{
    for (size_t i = 0; i < field.size(); )
    {
        if (field[i]->hp <= 0)
        {
            cout << field[i]->name << " 쓰러짐" << endl;
            if (field[i].get() == target)
            {
                target = nullptr;
                cout << "타깃이 사라졌습니다." << endl;
            }
            field.erase(field.begin() + i);
        }
        else
        {
            i++;
        }
    }
}

void PrintField(const vector<unique_ptr<Monster>>& field, const Monster* target)
{
    for (const auto& m : field)
    {
        cout << m->name << " HP " << m->hp;
        if (m.get() == target)
        {
            cout << " <- 타깃";
        }
        cout << endl;
    }
}

int main()
{
    vector<unique_ptr<Monster>> field;
    Monster* target = nullptr;

    char command = ' ';
    while (cin >> command && command != 'Q')
    {
        if (command == 'S')
        {
            string name;
            int hp = 0;
            cin >> name >> hp;
            field.push_back(make_unique<Monster>(Monster{name, hp}));
            cout << name << " 등장" << endl;
        }
        else if (command == 'T')
        {
            size_t number = 0;
            cin >> number;
            if (number < 1 || number > field.size())
            {
                cout << "그런 몬스터가 없습니다." << endl;
            }
            else
            {
                target = field[number - 1].get();
                cout << "타깃: " << target->name << endl;
            }
        }
        else if (command == 'A')
        {
            int damage = 0;
            cin >> damage;
            if (target == nullptr)
            {
                cout << "타깃이 없습니다." << endl;
            }
            else
            {
                target->hp -= damage;
                cout << target->name << "에게 " << damage << " 피해, HP " << target->hp << endl;
                RemoveDead(field, target);
            }
        }
        else if (command == 'B')
        {
            int damage = 0;
            cin >> damage;
            cout << "광역 공격 " << damage << endl;
            for (auto& m : field)
            {
                m->hp -= damage;
            }
            RemoveDead(field, target);
        }
        else if (command == 'P')
        {
            PrintField(field, target);
        }
    }

    cout << "남은 몬스터 " << field.size() << "마리" << endl;
    return 0;
}
```

- 필드가 몬스터의 유일한 소유자이고, `target`은 `get()`으로 얻은 주소를 들고 가리키기만 합니다.
- 몬스터가 해제되는 곳은 `RemoveDead`의 `erase` 한 군데뿐입니다. 그래서 `target`을 `nullptr`로 되돌리는 코드도 그 바로 앞 한 군데에만 있으면 됩니다. `target`을 `Monster*&`로 받아 `main`의 변수를 직접 고칩니다.
- `S`로 몬스터를 추가해 `vector`의 용량이 바뀌어도 몬스터는 힙의 제자리에 있으므로 `target`은 그대로 쓸 수 있습니다. `vector<Monster>`였다면 추가할 때마다 `target`이 무효가 될 수 있습니다.
- `A` 명령은 `target`이 널 포인터인지 먼저 검사합니다. 광역 공격으로 타깃이 쓰러진 뒤의 `A 10`이 `타깃이 없습니다.`로 처리됩니다.

</details>

---

[<< 이전 문서](./09-pointer.md) / [다음 문서 >>](./11-class.md)

[상위 문서로 돌아가기](./README.md)
