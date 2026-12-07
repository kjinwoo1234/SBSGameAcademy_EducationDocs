# Chapter 08 함수와 참조

## 학습 목표

- 기본 인자가 있는 함수를 선언하고 규칙에 맞게 호출할 수 있다.
- 매개변수가 다른 같은 이름의 함수를 오버로딩하고, 모호한 호출 오류를 고칠 수 있다.
- 참조 변수를 선언하고 원래 변수와 같은 대상임을 주소로 확인할 수 있다.
- 포인터 매개변수로 쓰던 함수를 참조 매개변수로 바꿔 쓸 수 있다.
- `string`, `vector`, 구조체를 `const` 참조로 넘겨 복사 없이 읽을 수 있다.
- 범위 기반 `for`에서 `auto&`와 `const auto&`를 골라 쓸 수 있다.
- 값, 참조, `const` 참조 매개변수를 상황에 맞게 고를 수 있다.

## 본문

### 08-1 C와 같은 것

함수를 정의하고, 호출하고, 값을 돌려받는 방법은 C와 같습니다. 아래 프로그램은 C 과정에서 다룬 함수 문법을 한데 모아 `cout`으로 출력합니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense);
void PrintLine();
int NextTurn();

int main()
{
    PrintLine();
    cout << "피해: " << CalcDamage(15, 5) << endl;
    cout << "피해: " << CalcDamage(8, 12) << endl;
    PrintLine();
    cout << NextTurn() << "턴" << endl;
    cout << NextTurn() << "턴" << endl;
    cout << NextTurn() << "턴" << endl;
    return 0;
}

int CalcDamage(int attack, int defense)
{
    int damage = attack - defense;

    if (damage < 1)
    {
        damage = 1;
    }
    return damage;
}

void PrintLine()
{
    cout << "--------------------" << endl;
}

int NextTurn()
{
    static int turn = 0;

    turn++;
    return turn;
}
```

**실행 결과**

```text
--------------------
피해: 10
피해: 1
--------------------
1턴
2턴
3턴
```

| 문법 | 프로그램에서 쓰인 곳 | C와 다른 점 |
|---|---|---|
| 함수 정의 | `int CalcDamage(int attack, int defense) { ... }` | 없음 |
| 함수 호출 | `CalcDamage(15, 5)` | 없음 |
| 프로토타입 | `main` 위의 세 줄 | 없음 |
| 반환값이 없는 함수 | `void PrintLine()` | 없음 |
| `return` | `return damage;` | 없음 |
| 지역 변수 | `CalcDamage`의 `damage` | 없음 |
| `static` 지역 변수 | `NextTurn`의 `turn` | 없음 |
| 매개변수가 없는 함수 | `void PrintLine()`, `int NextTurn()` | `(void)` 대신 `()` |

값 전달, 재귀 호출, 전역 변수도 C와 똑같이 동작합니다. 이 과정은 함수 이름을 `CalcDamage`처럼 단어마다 대문자로 시작해 적습니다.

달라진 점은 두 가지입니다.

**빈 괄호 `()`의 뜻**

C에서는 매개변수가 없는 함수를 `int Roll(void)`로 적었습니다. C의 `int Roll()`은 "매개변수가 없다"가 아니라 "매개변수를 알려 주지 않는다"는 뜻이어서, `Roll(6)`처럼 잘못 호출해도 컴파일러가 막지 못했기 때문입니다.

C++에서 `int Roll()`은 매개변수가 없다는 뜻입니다. 인자를 넣어 호출하면 오류입니다.

```cpp
#include <iostream>
using namespace std;

int Roll()
{
    return 4;
}

int main()
{
    int dice = Roll(6);

    cout << dice << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2660: 'Roll': 함수는 1개의 인수를 사용하지 않습니다.
```

- `Roll`은 인자를 받지 않는 함수인데 인자 1개를 넘겼다는 오류입니다.
- C++에서도 `int Roll(void)`라고 쓸 수 있고 뜻은 `int Roll()`과 같습니다. 이 과정은 `()`로 씁니다. `int main()`도 같은 이유로 `(void)`를 적지 않습니다.

| 선언 | C에서의 뜻 | C++에서의 뜻 |
|---|---|---|
| `int Roll(void)` | 매개변수 없음 | 매개변수 없음 |
| `int Roll()` | 매개변수를 알려 주지 않음 | 매개변수 없음 |

**쓰기 전에 반드시 선언**

C++은 선언을 보지 못한 함수를 호출할 수 없습니다. 아래 프로그램은 `Roll`의 정의가 `main` 아래에 있고 프로토타입이 없습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int dice = Roll();

    cout << "주사위: " << dice << endl;
    return 0;
}

int Roll()
{
    return 4;
}
```

**빌드 결과**

```text
error C3861: 'Roll': 식별자를 찾을 수 없습니다.
```

- 컴파일러는 파일을 위에서 아래로 읽습니다. `main` 안의 `Roll()`을 만났을 때 `Roll`이라는 이름을 아직 본 적이 없어서 오류를 냅니다.
- C 컴파일러 가운데에는 이런 호출을 경고만 내고 통과시키는 것이 있었습니다. C++에서는 언제나 오류입니다.

고치는 방법은 C 과정에서 쓰던 두 가지 그대로입니다.

| 방법 | 코드 |
|---|---|
| 정의를 `main` 위로 옮김 | `int Roll() { return 4; }`를 `main` 앞에 둠 |
| 프로토타입을 `main` 위에 적음 | `int Roll();` |

### 08-2 기본 인자

피해량을 계산하는 함수가 공격력, 방어력, 배율을 받는다고 합시다. 대부분의 공격은 방어력 0, 배율 1.0으로 계산하고, 가끔만 다른 값을 씁니다. C에서는 그래도 호출할 때마다 세 값을 모두 적어야 했습니다.

```c
int calc_damage(int attack, int defense, double rate);

calc_damage(15, 0, 1.0);
calc_damage(15, 5, 1.0);
calc_damage(15, 5, 2.0);
```

C++에서는 매개변수에 **기본 인자**를 줄 수 있습니다. 기본 인자는 호출하는 쪽이 인자를 적지 않았을 때 대신 들어가는 값입니다. 매개변수 이름 뒤에 `= 값`을 적습니다.

```cpp
int CalcDamage(int attack, int defense = 0, double rate = 1.0)
```

```text
int CalcDamage(int attack, int defense = 0, double rate = 1.0)
                   │            │                  │
                   │            │                  └─ 생략하면 1.0
                   │            └──────────────────── 생략하면 0
                   └───────────────────────────────── 기본 인자 없음: 반드시 적어야 함
```

인자를 1개, 2개, 3개 넘겨 호출해 봅니다. 함수 안에서 매개변수에 들어온 값을 그대로 출력합니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense = 0, double rate = 1.0)
{
    cout << "attack=" << attack << ", defense=" << defense << ", rate=" << rate << endl;
    return static_cast<int>((attack - defense) * rate);
}

int main()
{
    int damage = CalcDamage(15);
    cout << "피해 " << damage << endl;

    damage = CalcDamage(15, 5);
    cout << "피해 " << damage << endl;

    damage = CalcDamage(15, 5, 2.0);
    cout << "피해 " << damage << endl;
    return 0;
}
```

**실행 결과**

```text
attack=15, defense=0, rate=1
피해 15
attack=15, defense=5, rate=1
피해 10
attack=15, defense=5, rate=2
피해 20
```

| 호출 | 컴파일러가 바꿔 주는 호출 | 기본 인자를 쓴 매개변수 |
|---|---|---|
| `CalcDamage(15)` | `CalcDamage(15, 0, 1.0)` | `defense`, `rate` |
| `CalcDamage(15, 5)` | `CalcDamage(15, 5, 1.0)` | `rate` |
| `CalcDamage(15, 5, 2.0)` | 그대로 | 없음 |

- 인자는 왼쪽 매개변수부터 차례로 채워집니다. `CalcDamage(15, 5)`의 5는 두 번째 매개변수 `defense`로 갑니다.
- 채워지지 않은 오른쪽 매개변수에는 기본 인자가 들어갑니다. 출력의 `defense=0`, `rate=1`이 그 값입니다.
- 기본 인자는 컴파일러가 호출문에 빠진 인자를 대신 적어 주는 기능입니다. 함수 본체는 언제나 세 값을 받습니다.
- `attack`에는 기본 인자가 없으므로 `CalcDamage()`처럼 인자 없이 호출하면 오류입니다.

기본 인자는 "거의 항상 같은 값을 쓰지만 가끔 바꾸고 싶은" 매개변수에 씁니다. 구분선을 출력하는 함수를 예로 봅니다.

```cpp
#include <iostream>
using namespace std;

void PrintLine(int length = 20, char mark = '-')
{
    for (int i = 0; i < length; i++)
    {
        cout << mark;
    }
    cout << endl;
}

int main()
{
    PrintLine();
    PrintLine(10);
    PrintLine(10, '=');
    return 0;
}
```

**실행 결과**

```text
--------------------
----------
==========
```

- `PrintLine()`은 두 매개변수 모두 기본 인자를 씁니다. 길이 20, 문자 `-`입니다.
- `PrintLine(10)`은 길이만 바꾸고 문자는 기본 인자를 씁니다.
- 모든 매개변수에 기본 인자가 있으면 인자 없이도 호출할 수 있습니다.

### 08-3 기본 인자의 규칙

기본 인자에는 세 가지 규칙이 있습니다.

| 규칙 | 내용 |
|---|---|
| 오른쪽부터 채운다 | 기본 인자가 있는 매개변수의 오른쪽 매개변수에는 모두 기본 인자가 있어야 한다 |
| 가운데를 건너뛸 수 없다 | 호출할 때 앞의 인자를 생략하고 뒤의 인자만 적을 수 없다 |
| 한 번만 적는다 | 프로토타입이 있으면 프로토타입에만 적는다 |

**규칙 1: 오른쪽부터 채운다**

가운데 매개변수에만 기본 인자를 주면 오류입니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense = 0, double rate)
{
    return static_cast<int>((attack - defense) * rate);
}

int main()
{
    int damage = CalcDamage(15, 5, 2.0);

    cout << damage << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2548: 'CalcDamage': 매개 변수 3의 기본 인수가 없습니다.
```

- Visual Studio는 기본 인자를 "기본 인수"라고 표시합니다. 두 번째 매개변수에 기본 인자가 있는데 세 번째 매개변수 `rate`에는 없다는 오류입니다.
- 인자는 왼쪽부터 채워지므로 생략할 수 있는 것은 오른쪽 끝의 인자뿐입니다. `defense`를 생략하고 `rate`만 넘길 방법이 없으니, `defense`에 기본 인자가 있다면 `rate`에도 있어야 합니다.

```text
(int attack, int defense = 0, double rate = 1.0)    가능
(int attack, int defense,     double rate = 1.0)    가능
(int attack, int defense = 0, double rate)          오류 C2548
(int attack = 10, int defense, double rate)         오류 C2548
```

그래서 자주 생략할 매개변수일수록 오른쪽에 둡니다.

**규칙 2: 가운데를 건너뛸 수 없다**

`defense`는 기본 인자로 두고 `rate`만 2.0으로 바꾸고 싶어도, 가운데 자리를 비워 둘 수는 없습니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense = 0, double rate = 1.0)
{
    return static_cast<int>((attack - defense) * rate);
}

int main()
{
    int damage = CalcDamage(15, , 2.0);

    cout << damage << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2059: 구문 오류: ','
```

세 번째 인자를 적으려면 두 번째 인자도 적어야 합니다. 기본 인자와 같은 값을 직접 적습니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense = 0, double rate = 1.0)
{
    return static_cast<int>((attack - defense) * rate);
}

int main()
{
    int damage = CalcDamage(15, 0, 2.0);

    cout << damage << endl;
    return 0;
}
```

**실행 결과**

```text
30
```

**규칙 3: 한 번만 적는다**

프로토타입과 정의가 따로 있을 때 기본 인자를 양쪽에 모두 적으면 오류입니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense = 0, double rate = 1.0);

int main()
{
    int damage = CalcDamage(15);

    cout << damage << endl;
    return 0;
}

int CalcDamage(int attack, int defense = 0, double rate = 1.0)
{
    return static_cast<int>((attack - defense) * rate);
}
```

**빌드 결과**

```text
error C2572: 'CalcDamage': 기본 인수 재정의.
```

같은 값을 적었더라도 두 번 적으면 "기본 인수 재정의" 오류입니다. 매개변수마다 한 줄씩, 모두 두 줄이 나옵니다.

기본 인자는 프로토타입에만 적습니다. 호출문에서 빠진 인자를 채우는 일은 컴파일러가 호출문을 읽을 때 하는데, 그때 컴파일러가 본 것은 위쪽의 프로토타입뿐이기 때문입니다.

```cpp
#include <iostream>
using namespace std;

int CalcDamage(int attack, int defense = 0, double rate = 1.0);

int main()
{
    cout << CalcDamage(15) << endl;
    cout << CalcDamage(15, 5) << endl;
    cout << CalcDamage(15, 5, 2.0) << endl;
    return 0;
}

int CalcDamage(int attack, int defense, double rate)
{
    return static_cast<int>((attack - defense) * rate);
}
```

**실행 결과**

```text
15
10
20
```

| 함수를 적는 모양 | 기본 인자를 적는 곳 |
|---|---|
| 정의만 `main` 위에 있음 | 정의 |
| 프로토타입이 위에, 정의가 아래에 있음 | 프로토타입 |
| 프로토타입이 헤더 파일에, 정의가 `.cpp` 파일에 있음 | 헤더 파일의 프로토타입 |

### 08-4 함수 오버로딩

C에서는 한 프로그램 안에 같은 이름의 함수가 둘 있을 수 없었습니다. 정수, 실수, 문자열을 꾸며서 출력하는 함수가 필요하면 하는 일이 같아도 이름을 모두 다르게 지어야 했습니다.

```c
void print_int(int value);
void print_double(double value);
void print_text(const char *text);

print_int(120);
print_double(0.25);
print_text("Arin");
```

C++에서는 매개변수가 다르면 같은 이름의 함수를 여러 개 만들 수 있습니다. 이것을 **함수 오버로딩**이라고 합니다. 함수 오버로딩은 이름이 같고 매개변수의 개수나 자료형이 다른 함수를 여러 개 정의하는 것입니다.

```cpp
#include <iostream>
using namespace std;

void Print(int value)
{
    cout << "정수: " << value << endl;
}

void Print(double value)
{
    cout << "실수: " << value << endl;
}

void Print(const char* text)
{
    cout << "문자열: " << text << endl;
}

int main()
{
    Print(120);
    Print(0.25);
    Print("Arin");
    return 0;
}
```

**실행 결과**

```text
정수: 120
실수: 0.25
문자열: Arin
```

| 호출 | 인자의 자료형 | 불리는 함수 |
|---|---|---|
| `Print(120)` | `int` | `void Print(int value)` |
| `Print(0.25)` | `double` | `void Print(double value)` |
| `Print("Arin")` | 문자열 리터럴 | `void Print(const char* text)` |

- 세 함수의 이름은 모두 `Print`입니다. 컴파일러는 호출문에 적힌 인자의 자료형을 보고 셋 중 맞는 함수를 고릅니다.
- 어느 함수를 부를지는 컴파일할 때 정해집니다. 실행 중에 고르는 것이 아니므로 느려지지 않습니다.
- 호출하는 쪽은 "출력한다"는 이름 하나만 기억하면 됩니다. 자료형마다 다른 이름을 외울 필요가 없습니다.
- `const char* text`는 C 과정의 `const char *text`와 같은 선언입니다. 이 과정은 `*`를 자료형 쪽에 붙여 씁니다.

매개변수의 개수가 달라도 오버로딩이 됩니다.

```cpp
#include <iostream>
using namespace std;

int Sum(int a, int b)
{
    return a + b;
}

int Sum(int a, int b, int c)
{
    return a + b + c;
}

double Sum(double a, double b)
{
    return a + b;
}

int main()
{
    cout << Sum(10, 20) << endl;
    cout << Sum(10, 20, 30) << endl;
    cout << Sum(1.5, 2.25) << endl;
    return 0;
}
```

**실행 결과**

```text
30
60
3.75
```

- `Sum(10, 20)`은 `int` 두 개를 받는 함수, `Sum(10, 20, 30)`은 `int` 세 개를 받는 함수가 불립니다.
- `Sum(1.5, 2.25)`는 `double` 두 개를 받는 함수가 불립니다. 반환형도 `double`이라 3.75가 그대로 나옵니다.

| | C | C++ |
|---|---|---|
| 같은 이름의 함수 | 하나만 가능 | 매개변수가 다르면 여러 개 가능 |
| 자료형별 함수 | `print_int`, `print_double` | `Print`, `Print` |
| 함수를 고르는 사람 | 호출문을 쓰는 사람 | 컴파일러 |

### 08-5 오버로딩의 규칙

**규칙 1: 매개변수의 개수나 자료형이 달라야 한다**

컴파일러는 호출문의 인자만 보고 함수를 고릅니다. 그래서 매개변수 목록이 같은 함수는 구분할 수 없습니다. 매개변수의 이름만 다른 것은 다른 함수가 아닙니다.

```cpp
#include <iostream>
using namespace std;

int Add(int a, int b)
{
    return a + b;
}

int Add(int x, int y)
{
    return x + y;
}

int main()
{
    cout << "Add" << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2084: 'int Add(int,int)' 함수에 이미 본문이 있습니다.
```

- 오류 메시지의 `int Add(int,int)`에는 매개변수 이름이 없습니다. 컴파일러가 함수를 구분할 때 보는 것은 함수 이름과 매개변수의 자료형 목록입니다.
- `main`이 `Add`를 호출하지 않는데도 오류가 납니다. 같은 함수를 두 번 정의한 것 자체가 오류입니다.

| 두 함수 | 오버로딩 |
|---|---|
| `void Print(int value)`와 `void Print(double value)` | 가능: 자료형이 다름 |
| `int Sum(int a, int b)`와 `int Sum(int a, int b, int c)` | 가능: 개수가 다름 |
| `void Show(int hp, double rate)`와 `void Show(double rate, int hp)` | 가능: 자료형의 순서가 다름 |
| `int Add(int a, int b)`와 `int Add(int x, int y)` | 불가능: 이름만 다름 |
| `int GetRate()`와 `double GetRate()` | 불가능: 반환형만 다름 |

**규칙 2: 반환형만 다르면 안 된다**

```cpp
#include <iostream>
using namespace std;

int GetRate()
{
    return 25;
}

double GetRate()
{
    return 0.25;
}

int main()
{
    GetRate();
    return 0;
}
```

**빌드 결과**

```text
error C2556: 'double GetRate(void)': 오버로드된 함수가 'int GetRate(void)'과(와) 반환 형식만 다릅니다.
```

- 오류 목록에는 같은 줄에 C2371 "재정의. 기본 형식이 다릅니다."도 함께 나옵니다. 원인은 같습니다.
- `main`의 `GetRate();`는 반환값을 쓰지 않고 호출만 합니다. 이 호출문에는 `int`를 원하는지 `double`을 원하는지 알려 주는 것이 없습니다.
- 반환값은 버릴 수도 있고 다른 자료형의 변수에 넣을 수도 있으므로, 컴파일러는 반환형을 함수를 고르는 기준으로 쓰지 않습니다.
- 고치려면 이름을 `GetRatePercent`, `GetRateRatio`처럼 다르게 짓습니다.

**규칙 3: 딱 맞는 함수가 없으면 가장 가까운 함수를 고른다**

인자의 자료형과 똑같은 매개변수를 가진 함수가 없을 때, 컴파일러는 인자를 변환해서 부를 수 있는 함수 가운데 가장 가까운 것을 고릅니다. 08-4의 세 `Print`에 `char`, `float`, `bool` 값을 넘겨 봅니다.

```cpp
#include <iostream>
using namespace std;

void Print(int value)
{
    cout << "정수: " << value << endl;
}

void Print(double value)
{
    cout << "실수: " << value << endl;
}

void Print(const char* text)
{
    cout << "문자열: " << text << endl;
}

int main()
{
    Print('A');
    Print(3.5f);
    Print(true);
    return 0;
}
```

**실행 결과**

```text
정수: 65
실수: 3.5
정수: 1
```

- `Print('A')`: `char`를 받는 `Print`가 없습니다. `char`는 `int`로 넓혀지므로 `Print(int)`가 불리고, 문자 `'A'`의 코드 65가 출력됩니다.
- `Print(3.5f)`: `float`를 받는 `Print`가 없습니다. `float`는 `double`로 넓혀지므로 `Print(double)`이 불립니다.
- `Print(true)`: `bool`은 `int`로 넓혀져 1이 출력됩니다.

`'A'`를 문자로 출력하고 싶다면 `char`를 받는 `Print`를 하나 더 만듭니다. 이제 딱 맞는 함수가 있으므로 그 함수가 불립니다.

```cpp
#include <iostream>
using namespace std;

void Print(int value)
{
    cout << "정수: " << value << endl;
}

void Print(char value)
{
    cout << "문자: " << value << endl;
}

int main()
{
    Print('A');
    Print(65);
    return 0;
}
```

**실행 결과**

```text
문자: A
정수: 65
```

컴파일러가 함수를 고르는 순서는 다음과 같습니다. 위 단계에서 맞는 함수가 하나 나오면 거기서 끝납니다.

| 순서 | 기준 | 예 |
|---|---|---|
| 1 | 자료형이 정확히 같은 함수 | `Print(65)` → `Print(int)` |
| 2 | 작은 자료형을 넓히면 맞는 함수 | `char`, `bool` → `int`, `float` → `double` |
| 3 | 그 밖의 변환으로 맞는 함수 | `int` → `double`, `double` → `int` |

같은 단계에서 맞는 함수가 둘 이상 나오면 컴파일러는 고르지 못하고 오류를 냅니다.

### 08-6 모호한 호출

부를 수 있는 함수가 둘 이상인데 어느 쪽이 더 가까운지 가릴 수 없는 호출을 **모호한 호출**이라고 합니다. 모호한 호출은 컴파일 오류입니다. 세 가지 경우를 차례로 봅니다.

**경우 1: 인자마다 가까운 함수가 다를 때**

```cpp
#include <iostream>
using namespace std;

double Scale(int value, double factor)
{
    return value * factor;
}

double Scale(double value, int factor)
{
    return value * factor;
}

int main()
{
    double result = Scale(1, 2);

    cout << result << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2666: 'Scale': 오버로드된 함수에 유사한 변환이 있습니다.
```

| 함수 | 첫째 인자 `1` | 둘째 인자 `2` |
|---|---|---|
| `Scale(int, double)` | 정확히 맞음 | `int` → `double` 변환 필요 |
| `Scale(double, int)` | `int` → `double` 변환 필요 | 정확히 맞음 |

- 두 함수 모두 인자 하나는 정확히 맞고 하나는 변환해야 합니다. 어느 쪽이 더 가깝다고 할 수 없어서 컴파일러가 고르지 못합니다.
- 오류 목록에는 이 오류 아래에 후보 함수 두 개가 "일 수 있습니다", "또는"으로 함께 표시됩니다.

고치는 방법은 세 가지입니다.

| 방법 | 코드 |
|---|---|
| 인자를 한 함수에 정확히 맞춤 | `Scale(1, 2.0)` |
| 변수라면 캐스트로 맞춤 | `Scale(count, static_cast<double>(level))` |
| 그 인자에 딱 맞는 함수를 추가 | `double Scale(int value, int factor)` |

```cpp
#include <iostream>
using namespace std;

double Scale(int value, double factor)
{
    cout << "(int, double) ";
    return value * factor;
}

double Scale(double value, int factor)
{
    cout << "(double, int) ";
    return value * factor;
}

int main()
{
    int count = 3;
    int level = 4;
    double result = Scale(1, 2.0);

    cout << result << endl;
    result = Scale(1.5, 2);
    cout << result << endl;
    result = Scale(count, static_cast<double>(level));
    cout << result << endl;
    return 0;
}
```

**실행 결과**

```text
(int, double) 2
(double, int) 3
(int, double) 12
```

**경우 2: 변환할 곳이 둘일 때**

`Print(int)`와 `Print(double)`이 있을 때 `long long` 값을 넘깁니다.

```cpp
#include <iostream>
using namespace std;

void Print(int value)
{
    cout << "정수: " << value << endl;
}

void Print(double value)
{
    cout << "실수: " << value << endl;
}

int main()
{
    long long gold = 5000000000;

    Print(gold);
    return 0;
}
```

**빌드 결과**

```text
error C2668: 'Print': 오버로드된 함수에 대한 호출이 모호합니다.
```

- `long long`은 `int`로도 `double`로도 바꿀 수 있습니다. 둘 다 08-5 표의 3단계 변환이라 우열이 없습니다.
- `long long`을 받는 `Print`를 추가하거나, 호출할 때 `Print(static_cast<double>(gold))`처럼 원하는 자료형을 직접 정합니다.

```cpp
#include <iostream>
using namespace std;

void Print(int value)
{
    cout << "정수: " << value << endl;
}

void Print(double value)
{
    cout << "실수: " << value << endl;
}

void Print(long long value)
{
    cout << "큰 정수: " << value << endl;
}

int main()
{
    long long gold = 5000000000;

    Print(gold);
    Print(120);
    return 0;
}
```

**실행 결과**

```text
큰 정수: 5000000000
정수: 120
```

**경우 3: 오버로딩과 기본 인자가 겹칠 때**

```cpp
#include <iostream>
using namespace std;

void Attack()
{
    cout << "기본 공격" << endl;
}

void Attack(int power = 10)
{
    cout << "공격력 " << power << " 공격" << endl;
}

int main()
{
    Attack(20);
    Attack();
    return 0;
}
```

**빌드 결과**

```text
error C2668: 'Attack': 오버로드된 함수에 대한 호출이 모호합니다.
```

![오류 목록 창에 모호한 호출 오류 C2668이 표시된 화면](./img/08-overload-01-ambiguous.png)

- `Attack(20)`은 문제없습니다. 인자를 받는 함수는 하나뿐입니다.
- `Attack()`은 인자 없는 `Attack()`도 맞고, 기본 인자를 채운 `Attack(10)`도 맞습니다. 둘 다 정확히 맞아서 고를 수 없습니다.
- 두 함수를 정의하는 것만으로는 오류가 나지 않고, 모호한 호출문이 있을 때 그 줄에서 오류가 납니다.

두 함수가 같은 호출을 받지 않도록 한쪽을 지웁니다. 인자 없는 `Attack()`을 지우고 기본 인자만 남긴 프로그램입니다.

```cpp
#include <iostream>
using namespace std;

void Attack(int power = 10)
{
    cout << "공격력 " << power << " 공격" << endl;
}

int main()
{
    Attack(20);
    Attack();
    return 0;
}
```

**실행 결과**

```text
공격력 20 공격
공격력 10 공격
```

| 오류 | Visual Studio의 표시 | 뜻 |
|---|---|---|
| C2666 | 오버로드된 함수에 유사한 변환이 있습니다 | 인자마다 가까운 함수가 달라서 고를 수 없음 |
| C2668 | 오버로드된 함수에 대한 호출이 모호합니다 | 똑같이 가까운 함수가 둘 이상임 |

두 오류 모두 "호출문만 보고는 함수를 하나로 정할 수 없다"는 뜻이고, 고치는 방법도 같습니다. 오버로딩한 함수에 기본 인자를 줄 때는 인자를 생략한 호출이 다른 함수와 겹치지 않는지 확인합니다.

### 08-7 값 전달과 포인터 전달 복습

**값 전달**

함수에 변수를 넘기면 매개변수에는 그 변수의 값이 복사됩니다. 함수 안에서 매개변수를 바꿔도 호출한 쪽의 변수는 그대로입니다.

```cpp
#include <iostream>
using namespace std;

void TakeDamage(int hp, int damage)
{
    hp -= damage;
    cout << "함수 안의 hp: " << hp << endl;
}

int main()
{
    int hp = 100;

    TakeDamage(hp, 10);
    cout << "main의 hp: " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
함수 안의 hp: 90
main의 hp: 100
```

```text
main                          TakeDamage
┌──────────┐    값 100 복사    ┌──────────┐
│   100    │  hp ───────────▶ │ 100 → 90 │  hp
└──────────┘                  └──────────┘
 그대로 100                     함수가 끝나면 사라짐
```

- `main`의 `hp`와 `TakeDamage`의 `hp`는 이름만 같고 서로 다른 칸입니다.
- 함수는 자기 칸의 값을 90으로 바꿨고, 그 칸은 함수가 끝나면서 사라집니다. `main`의 `hp`는 100 그대로입니다.

**C의 방법: 포인터 전달**

호출한 쪽의 변수를 바꾸려면 C에서는 변수의 주소를 넘겼습니다.

```cpp
#include <iostream>
#include <cstdlib>
using namespace std;

void TakeDamage(int* hp, int damage)
{
    if (hp == NULL)
    {
        return;
    }
    *hp -= damage;
    cout << "함수 안의 *hp: " << *hp << endl;
}

int main()
{
    int hp = 100;

    TakeDamage(&hp, 10);
    cout << "main의 hp: " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
함수 안의 *hp: 90
main의 hp: 90
```

```text
main                          TakeDamage
┌──────────┐                  ┌──────────┐
│ 100 → 90 │  hp  ◀────────── │ hp의 주소 │  hp
└──────────┘    주소를 따라가   └──────────┘
                 값을 바꿈
```

이 방법은 C++에서도 그대로 쓸 수 있습니다. 하지만 불편한 점이 세 가지 있습니다.

| 불편한 점 | 코드 |
|---|---|
| 함수 안에서 값을 쓸 때마다 `*`를 붙여야 한다 | `*hp -= damage;` |
| 호출할 때마다 `&`를 붙여야 한다 | `TakeDamage(&hp, 10);` |
| 주소 대신 `NULL`이 들어올 수 있어 검사해야 한다 | `if (hp == NULL)` |

`*`를 하나 빠뜨려 `hp -= damage;`라고 쓰면 값이 아니라 주소가 바뀌고, `&`를 빠뜨리면 컴파일 오류가 납니다. C++에는 이런 기호 없이 호출한 쪽의 변수를 바꾸는 방법이 있습니다.

### 08-8 참조 변수

**참조**는 이미 있는 변수에 붙이는 또 하나의 이름입니다. 참조로 선언한 변수를 **참조 변수**라고 합니다. 자료형 뒤에 `&`를 붙여 선언하고, 이름을 붙일 변수로 초기화합니다.

```cpp
int hp = 100;
int& ref = hp;
```

```text
int  &  ref  =  hp ;
 │   │   │      └─ 이름을 붙일 대상
 │   │   └──────── 새 이름
 │   └──────────── 이 변수는 참조라는 표시
 └──────────────── 대상의 자료형
```

`int& ref = hp;`는 "`ref`는 `int` 변수 `hp`의 참조"라고 읽습니다. 이 줄은 새 칸을 만들지 않습니다. `hp` 칸에 `ref`라는 이름표를 하나 더 붙입니다.

```text
        hp   ref        ← 이름표 두 개
         ╲   ╱
      ┌──────────┐
      │   100    │      ← 칸은 하나
      └──────────┘
```

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int& ref = hp;

    cout << "hp = " << hp << ", ref = " << ref << endl;

    ref = 70;
    cout << "ref = 70 뒤: hp = " << hp << ", ref = " << ref << endl;

    hp -= 20;
    cout << "hp -= 20 뒤: hp = " << hp << ", ref = " << ref << endl;

    ref++;
    cout << "ref++ 뒤: hp = " << hp << ", ref = " << ref << endl;
    return 0;
}
```

**실행 결과**

```text
hp = 100, ref = 100
ref = 70 뒤: hp = 70, ref = 70
hp -= 20 뒤: hp = 50, ref = 50
ref++ 뒤: hp = 51, ref = 51
```

- `ref = 70;`은 `ref`라는 이름으로 `hp` 칸에 70을 넣습니다. 그래서 `hp`도 70입니다.
- `hp -= 20;`으로 `hp`를 바꾸면 `ref`로 읽은 값도 50입니다.
- 어느 이름으로 쓰든 읽든 같은 칸입니다. 두 값이 따로 움직이는 일은 없습니다.

**같은 칸이라는 증거: 주소**

두 이름이 정말 같은 칸인지 주소를 출력해 확인합니다. `cout`에 `&hp`처럼 주소를 넘기면 C의 `%p`처럼 16진수로 출력합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int copy = hp;
    int& ref = hp;

    cout << "&hp  : " << &hp << endl;
    cout << "&copy: " << &copy << endl;
    cout << "&ref : " << &ref << endl;
    cout << boolalpha;
    cout << "&ref == &hp : " << (&ref == &hp) << endl;
    cout << "&copy == &hp: " << (&copy == &hp) << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
&hp  : 000000F436AFF7B4
&copy: 000000F436AFF7B8
&ref : 000000F436AFF7B4
&ref == &hp : true
&copy == &hp: false
```

- `int copy = hp;`는 새 칸을 만들고 값을 복사합니다. 주소가 `hp`와 다릅니다.
- `int& ref = hp;`는 새 칸을 만들지 않습니다. `&ref`는 `&hp`와 같은 주소입니다.
- 주소 자체는 실행할 때마다 달라질 수 있지만, `&hp`와 `&ref`가 같다는 것은 언제나 같습니다.

| 선언 | 새 칸 | `hp`를 바꾸면 | 이 변수를 바꾸면 |
|---|---|---|---|
| `int copy = hp;` | 만듦 | `copy`는 그대로 | `hp`는 그대로 |
| `int& ref = hp;` | 만들지 않음 | `ref`도 바뀜 | `hp`도 바뀜 |

**`&`의 세 가지 뜻**

`&`는 쓰인 자리에 따라 뜻이 다릅니다.

| 쓰인 자리 | 뜻 | 예 |
|---|---|---|
| 선언에서 자료형 뒤 | 이 변수는 참조 | `int& ref = hp;` |
| 식에서 변수 이름 앞 | 주소 구하기 | `&hp` |
| 식에서 두 값 사이 | 비트 AND | `flags & 1` |

`int& ref = hp;`의 오른쪽에는 `&`가 없습니다. 주소를 넣는 것이 아니라 변수 자체를 적습니다. 포인터 선언 `int* p = &hp;`와 비교하면 다음과 같습니다.

| | 포인터 | 참조 |
|---|---|---|
| 선언 | `int* p = &hp;` | `int& ref = hp;` |
| 값 읽기 | `*p` | `ref` |
| 값 바꾸기 | `*p = 70;` | `ref = 70;` |

**배열 원소와 구조체 멤버의 참조**

참조는 변수뿐 아니라 배열의 원소나 구조체의 멤버에도 붙일 수 있습니다. 긴 식에 짧은 이름을 붙이는 용도로 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 0;
};

int main()
{
    int scores[3] = {70, 85, 90};
    Monster slime{"Slime", 30, 5};

    int& last = scores[2];
    int& slimeHp = slime.hp;

    last = 100;
    slimeHp -= 12;

    cout << scores[0] << ' ' << scores[1] << ' ' << scores[2] << endl;
    cout << slime.name << " HP " << slime.hp << endl;
    return 0;
}
```

**실행 결과**

```text
70 85 100
Slime HP 18
```

- `last`는 `scores[2]`의 다른 이름입니다. `last = 100;`은 `scores[2] = 100;`과 같습니다.
- `slimeHp`는 `slime.hp`의 다른 이름입니다. `slimeHp -= 12;`로 `slime.hp`가 18이 됩니다.

### 08-9 참조의 규칙

참조에는 포인터에 없는 규칙이 있습니다.

| 규칙 | 내용 |
|---|---|
| 선언할 때 초기화해야 한다 | 대상 없는 참조는 만들 수 없다 |
| 대상을 바꿀 수 없다 | 한 번 붙인 이름표는 다른 칸으로 옮길 수 없다 |
| 리터럴에 붙일 수 없다 | `10`, `hp + 5` 같은 값에는 붙일 수 없다 |
| 자료형이 같아야 한다 | `int` 변수에는 `int&`만 붙일 수 있다 |

**규칙 1: 선언할 때 초기화해야 한다**

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int& ref;

    ref = hp;
    cout << ref << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2530: 'ref': 참조를 초기화해야 합니다.
```

참조는 "어떤 변수의 다른 이름"이므로 그 변수가 정해지지 않은 참조는 있을 수 없습니다. 포인터는 `int* p;`처럼 비워 두었다가 나중에 주소를 넣을 수 있었지만, 참조는 선언하는 줄에서 대상을 정해야 합니다.

**규칙 2: 대상을 바꿀 수 없다**

참조에 다른 변수를 대입하면 대상이 바뀌는 것이 아니라 값이 복사됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int mp = 30;
    int& ref = hp;

    ref = mp;
    cout << "ref = mp 뒤: hp = " << hp << ", mp = " << mp << endl;

    ref = 99;
    cout << "ref = 99 뒤: hp = " << hp << ", mp = " << mp << endl;

    cout << boolalpha;
    cout << "&ref == &hp: " << (&ref == &hp) << endl;
    cout << "&ref == &mp: " << (&ref == &mp) << endl;
    return 0;
}
```

**실행 결과**

```text
ref = mp 뒤: hp = 30, mp = 30
ref = 99 뒤: hp = 99, mp = 30
&ref == &hp: true
&ref == &mp: false
```

- `ref = mp;`는 "`ref`가 이제 `mp`를 가리킨다"가 아닙니다. `ref`는 `hp`의 다른 이름이므로 이 줄은 `hp = mp;`와 같습니다. `hp`에 30이 복사됩니다.
- 그 뒤 `ref = 99;`로 바뀌는 것은 여전히 `hp`입니다. `mp`는 30 그대로입니다.
- `ref`의 주소는 끝까지 `hp`의 주소와 같습니다.

포인터와 비교하면 차이가 분명합니다.

| 코드 | 하는 일 |
|---|---|
| `p = &mp;` | 포인터 `p`가 `mp`를 가리키도록 대상을 바꿈 |
| `*p = mp;` | `p`가 가리키는 칸에 `mp`의 값을 복사 |
| `ref = mp;` | `ref`의 대상에 `mp`의 값을 복사. 대상은 그대로 |

참조에는 `p = &mp;`에 해당하는 동작이 없습니다.

**규칙 3: 리터럴에 붙일 수 없다**

```cpp
#include <iostream>
using namespace std;

int main()
{
    int& r = 10;

    cout << r << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2440: '초기화 중': 'int'에서 'int &'(으)로 변환할 수 없습니다.
```

참조는 칸에 붙이는 이름표입니다. 리터럴 `10`은 값일 뿐 이름을 붙일 칸이 없습니다. `r = 20;`이라고 썼을 때 바뀔 칸이 없으므로 컴파일러가 막습니다. `hp + 5` 같은 계산 결과도 같은 이유로 안 됩니다.

**규칙 4: 자료형이 같아야 한다**

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    double& d = hp;

    cout << d << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2440: '초기화 중': 'int'에서 'double &'(으)로 변환할 수 없습니다.
```

`hp` 칸은 4바이트 `int`입니다. 이 칸에 8바이트 `double`이라는 이름표를 붙일 수는 없습니다. `double d = hp;`처럼 새 칸에 값을 복사하는 것은 되지만, 같은 칸을 다른 자료형으로 부를 수는 없습니다.

**아무것도 가리키지 않는 참조는 없다**

포인터에는 `NULL`을 넣어 "아무것도 가리키지 않음"을 나타낼 수 있었습니다. 참조는 규칙 1과 2 때문에 언제나 처음 정한 변수 하나에 붙어 있습니다. 그래서 참조를 쓰기 전에 `NULL` 검사를 할 필요가 없습니다.

### 08-10 참조 매개변수와 `std::swap`

매개변수를 참조로 선언하면 호출한 쪽의 변수에 이름표를 붙여서 받습니다. 이렇게 인자를 넘기는 방식을 **참조 전달**이라고 합니다. 참조 전달은 값을 복사하지 않고 호출한 쪽의 변수 자체를 매개변수로 넘기는 방식입니다.

```cpp
#include <iostream>
using namespace std;

void TakeDamage(int& hp, int damage)
{
    hp -= damage;
    cout << "함수 안의 hp: " << hp << endl;
}

int main()
{
    int arinHp = 120;
    int boraHp = 90;

    TakeDamage(arinHp, 10);
    TakeDamage(boraHp, 25);
    TakeDamage(arinHp, 30);
    cout << "Arin HP " << arinHp << endl;
    cout << "Bora HP " << boraHp << endl;
    return 0;
}
```

**실행 결과**

```text
함수 안의 hp: 110
함수 안의 hp: 65
함수 안의 hp: 80
Arin HP 80
Bora HP 65
```

매개변수는 함수가 호출될 때 인자로 초기화됩니다. `TakeDamage(arinHp, 10);`이 실행되면 매개변수는 다음과 같이 만들어집니다.

```text
int& hp     = arinHp;   ← hp는 arinHp의 다른 이름
int  damage = 10;       ← damage는 10을 복사한 새 칸
```

```text
main                              TakeDamage(arinHp, 10)
      arinHp ─────────┐
      ┌──────────┐    │ 같은 칸
      │120 → 110 │ ◀──┴── hp
      └──────────┘
                              ┌──────────┐
                              │    10    │  damage
                              └──────────┘
```

- 함수 안의 `hp -= damage;`는 `arinHp -= 10;`과 같은 일을 합니다.
- 두 번째 호출에서는 `hp`가 `boraHp`의 다른 이름이 됩니다. 참조의 대상은 바꿀 수 없지만, 매개변수는 호출할 때마다 새로 만들어지므로 호출마다 다른 변수에 붙을 수 있습니다.
- 함수 안에는 `*`가 없고, 호출문에는 `&`가 없습니다.

**두 변수 맞바꾸기**

C 과정에서 포인터로 만들던 `swap` 함수를 참조로 다시 씁니다.

```cpp
#include <iostream>
using namespace std;

void Swap(int& a, int& b)
{
    int temp = a;

    a = b;
    b = temp;
}

int main()
{
    int x = 3;
    int y = 7;

    cout << "바꾸기 전: x = " << x << ", y = " << y << endl;
    Swap(x, y);
    cout << "바꾼 뒤  : x = " << x << ", y = " << y << endl;
    return 0;
}
```

**실행 결과**

```text
바꾸기 전: x = 3, y = 7
바꾼 뒤  : x = 7, y = 3
```

- `a`는 `x`의 다른 이름, `b`는 `y`의 다른 이름입니다.
- 함수 본체는 `main` 안에서 두 변수를 맞바꿀 때 쓰는 코드와 글자 하나 다르지 않습니다.

**결과를 여러 개 돌려주기**

`return`으로는 값을 하나만 돌려줄 수 있습니다. 결과가 둘 이상이면 결과를 받을 변수를 참조 매개변수로 넘깁니다.

```cpp
#include <iostream>
using namespace std;

void MinMax(int a, int b, int& lo, int& hi)
{
    if (a < b)
    {
        lo = a;
        hi = b;
    }
    else
    {
        lo = b;
        hi = a;
    }
}

int main()
{
    int low = 0;
    int high = 0;

    MinMax(22, 15, low, high);
    cout << "작은 값: " << low << endl;
    cout << "큰 값  : " << high << endl;
    return 0;
}
```

**실행 결과**

```text
작은 값: 15
큰 값  : 22
```

- `a`, `b`는 읽기만 하는 값이라 값 전달입니다.
- `lo`, `hi`는 함수가 결과를 써 넣을 자리라 참조 전달입니다. 함수가 `lo`, `hi`에 넣은 값이 `main`의 `low`, `high`에 들어갑니다.

**포인터 버전과 비교**

| | 포인터 매개변수 | 참조 매개변수 |
|---|---|---|
| 함수 머리 | `void TakeDamage(int* hp, int damage)` | `void TakeDamage(int& hp, int damage)` |
| 함수 안에서 쓰기 | `*hp -= damage;` | `hp -= damage;` |
| 호출 | `TakeDamage(&hp, 10);` | `TakeDamage(hp, 10);` |
| `NULL` 검사 | 필요 | 필요 없음 |
| 맞바꾸기 | `Swap(&x, &y);` | `Swap(x, y);` |

참조 전달의 호출문 `TakeDamage(hp, 10)`은 값 전달의 호출문과 모양이 같습니다. 호출문만 보고는 `hp`가 바뀌는지 알 수 없으므로, 함수 이름을 `TakeDamage`, `Swap`, `AddGold`처럼 바꾼다는 뜻이 드러나게 짓습니다.

**`std::swap`**

두 변수를 맞바꾸는 함수는 표준 라이브러리에 이미 있습니다. `<utility>` 헤더의 `swap`입니다. `int`, `double`, `string`, 구조체 등 자료형이 같은 변수 두 개면 무엇이든 맞바꿉니다. 함수 하나가 여러 자료형에 쓰이는 원리는 Chapter 17에서 다룹니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

int main()
{
    int x = 3;
    int y = 7;
    string first = "Arin";
    string second = "Bora";
    vector<int> damages = {15, 22, 8, 30};

    swap(x, y);
    swap(first, second);
    swap(damages[0], damages[3]);

    cout << x << ' ' << y << endl;
    cout << first << ' ' << second << endl;
    for (int d : damages)
    {
        cout << d << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
7 3
Bora Arin
30 22 8 15
```

- `swap(x, y)`도 참조 매개변수로 두 변수를 받기 때문에 `&` 없이 호출합니다.
- `swap(damages[0], damages[3])`처럼 `vector`의 원소 두 개도 맞바꿀 수 있습니다.
- 직접 만든 `Swap`은 참조 매개변수를 연습하는 용도입니다. 실제 코드에서는 `swap`을 씁니다.

### 08-11 큰 값을 넘길 때: 복사 비용

값 전달은 인자를 매개변수에 복사합니다. `int` 하나는 4바이트만 복사하면 되지만, `vector`나 `string`은 그 안의 원소와 글자를 모두 복사합니다.

`vector<string>`을 값으로 받는 함수를 만들고, 첫 원소의 주소를 함수 밖과 안에서 출력합니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void PrintNames(vector<string> names)
{
    cout << "함수 안 첫 원소의 주소: " << &names[0] << endl;
    for (size_t i = 0; i < names.size(); i++)
    {
        cout << names[i] << ' ';
    }
    cout << endl;
}

int main()
{
    vector<string> party = {"Arin", "Bora", "Coco"};

    cout << "main의 첫 원소의 주소 : " << &party[0] << endl;
    PrintNames(party);
    return 0;
}
```

**실행 결과(한 예)**

```text
main의 첫 원소의 주소 : 0000019A34D07020
함수 안 첫 원소의 주소: 0000019A34D07090
Arin Bora Coco
```

- 두 주소가 다릅니다. 함수 안의 `names`는 `party`와 다른 곳에 있는 별개의 벡터입니다.
- `PrintNames(party)`가 호출될 때 새 벡터가 만들어지고, 문자열 세 개가 글자까지 모두 복사됩니다. 함수가 끝나면 그 복사본은 버려집니다.
- 이름을 출력만 하는 함수인데 호출할 때마다 벡터 전체를 복사하고 버립니다. 원소가 10만 개면 10만 개를 복사합니다.

```text
값 전달: PrintNames(vector<string> names)

main의 party                     함수의 names
┌──────┬──────┬──────┐   전체 복사   ┌──────┬──────┬──────┐
│ Arin │ Bora │ Coco │ ─────────▶ │ Arin │ Bora │ Coco │
└──────┴──────┴──────┘            └──────┴──────┴──────┘
```

매개변수를 참조로 바꾸면 복사가 사라집니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void PrintNames(vector<string>& names)
{
    cout << "함수 안 첫 원소의 주소: " << &names[0] << endl;
    for (size_t i = 0; i < names.size(); i++)
    {
        cout << names[i] << ' ';
    }
    cout << endl;
}

int main()
{
    vector<string> party = {"Arin", "Bora", "Coco"};

    cout << "main의 첫 원소의 주소 : " << &party[0] << endl;
    PrintNames(party);
    return 0;
}
```

**실행 결과(한 예)**

```text
main의 첫 원소의 주소 : 000001ECC71B7020
함수 안 첫 원소의 주소: 000001ECC71B7020
Arin Bora Coco
```

두 주소가 같습니다. `names`는 `party`의 다른 이름이므로 복사가 일어나지 않습니다.

하지만 이 함수에는 새 문제가 있습니다. 참조 매개변수는 호출한 쪽의 변수를 바꿀 수 있습니다. 출력만 해야 하는 함수가 실수로 벡터를 고쳐도 컴파일러는 막지 않습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void PrintNames(vector<string>& names)
{
    for (size_t i = 0; i < names.size(); i++)
    {
        cout << names[i] << ' ';
    }
    cout << endl;
    names[0] = "???";
}

int main()
{
    vector<string> party = {"Arin", "Bora", "Coco"};

    PrintNames(party);
    PrintNames(party);
    return 0;
}
```

**실행 결과**

```text
Arin Bora Coco
??? Bora Coco
```

- 함수 끝의 `names[0] = "???";`가 `main`의 `party[0]`을 바꿨습니다. 두 번째 호출에서 바뀐 이름이 출력됩니다.
- 호출문 `PrintNames(party)`만 봐서는 이 함수가 `party`를 바꾸는지 알 수 없습니다.

| 매개변수 | 복사 | 함수가 원본을 바꿀 수 있는가 |
|---|---|---|
| `vector<string> names` | 전체 복사 | 없음. 복사본만 바뀜 |
| `vector<string>& names` | 없음 | 있음 |

필요한 것은 "복사하지 않으면서 바꾸지도 못하는" 매개변수입니다.

### 08-12 `const` 참조

참조 선언 앞에 `const`를 붙이면 그 이름으로는 읽기만 할 수 있습니다. 이것을 **`const` 참조**라고 합니다. `const` 참조는 대상을 읽을 수만 있고 바꿀 수 없는 참조입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    const int& view = hp;

    cout << "view = " << view << endl;
    hp = 70;
    cout << "hp = 70 뒤 view = " << view << endl;
    return 0;
}
```

**실행 결과**

```text
view = 100
hp = 70 뒤 view = 70
```

- `view`는 `hp`의 다른 이름입니다. `hp`가 바뀌면 `view`로 읽은 값도 바뀝니다.
- `view = 50;`처럼 `view`라는 이름으로 값을 바꾸려 하면 컴파일 오류입니다. `hp` 자체는 `const`가 아니므로 `hp = 70;`은 됩니다.

이 `const` 참조를 매개변수에 씁니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void PrintNames(const vector<string>& names)
{
    cout << "함수 안 첫 원소의 주소: " << &names[0] << endl;
    for (size_t i = 0; i < names.size(); i++)
    {
        cout << names[i] << ' ';
    }
    cout << endl;
}

int main()
{
    vector<string> party = {"Arin", "Bora", "Coco"};

    cout << "main의 첫 원소의 주소 : " << &party[0] << endl;
    PrintNames(party);
    return 0;
}
```

**실행 결과(한 예)**

```text
main의 첫 원소의 주소 : 000001DD9DDD7020
함수 안 첫 원소의 주소: 000001DD9DDD7020
Arin Bora Coco
```

두 주소가 같으므로 복사는 없습니다. 그리고 이 함수 안에서 `names`를 바꾸려 하면 컴파일 오류가 납니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void PrintNames(const vector<string>& names)
{
    names.push_back("Hacker");
    for (size_t i = 0; i < names.size(); i++)
    {
        cout << names[i] << ' ';
    }
    cout << endl;
}

int main()
{
    vector<string> party = {"Arin", "Bora", "Coco"};

    PrintNames(party);
    return 0;
}
```

**빌드 결과**

```text
error C2663: 'std::vector<std::string,std::allocator<std::string>>::push_back': 오버로드된 함수에 'this' 포인터에 대한 유효한 변환이 없습니다.
```

- 메시지가 길지만 뜻은 "`const`인 벡터에는 `push_back`을 쓸 수 없다"입니다. 오류 목록의 다음 줄에 "변환하면서 한정자가 손실됩니다."가 함께 나옵니다. 여기서 한정자는 `const`를 가리킵니다.
- `const` 참조로 받은 `vector`에는 `size()`, `empty()`, `[]`로 읽기, `at()`으로 읽기, `front()`, `back()`처럼 내용을 바꾸지 않는 기능만 쓸 수 있습니다. `push_back`, `pop_back`, `clear`, `erase`, 원소에 대입하기는 모두 오류입니다.

`string`도 같은 방식으로 넘깁니다. 글자를 바꾸려는 줄에서 오류가 납니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

void PrintName(const string& name)
{
    name[0] = 'X';
    cout << "이름: " << name << endl;
}

int main()
{
    string hero = "Arin";

    PrintName(hero);
    return 0;
}
```

**빌드 결과**

```text
error C3892: 'name': const 한정된 'const std::string &' 형식의 변수에의 할당입니다.
```

`name[0] = 'X';` 줄을 지우면 정상으로 빌드됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

void PrintName(const string& name)
{
    cout << "이름: " << name << ", 글자 수: " << name.size() << endl;
}

int main()
{
    string hero = "Arin";

    PrintName(hero);
    return 0;
}
```

**실행 결과**

```text
이름: Arin, 글자 수: 4
```

세 가지 매개변수를 정리하면 다음과 같습니다.

| 매개변수 | 복사 | 함수 안에서 수정 | 쓰는 곳 |
|---|---|---|---|
| `vector<string> names` | 전체 복사 | 복사본만 바뀜 | 함수가 자기만의 복사본이 필요할 때 |
| `vector<string>& names` | 없음 | 원본이 바뀜 | 원본을 바꾸는 함수 |
| `const vector<string>& names` | 없음 | 컴파일 오류 | 읽기만 하는 함수 |

**C 대응**

C에서 구조체를 읽기만 하는 함수는 `const` 포인터로 받았습니다. `const` 참조는 같은 약속을 `*`, `&`, `->` 없이 적는 방법입니다.

```c
void print_status(const Character *c)
{
    printf("%s HP %d\n", c->name, c->hp);
}

print_status(&arin);
```

| | C | C++ |
|---|---|---|
| 읽기만 하는 매개변수 | `const Character *c` | `const Character& c` |
| 호출 | `print_status(&arin);` | `PrintStatus(arin);` |
| 수정하려 하면 | 컴파일 오류 | 컴파일 오류 |

`const` 참조 매개변수는 함수 머리만 보고도 "이 함수는 인자를 바꾸지 않는다"는 것을 알려 줍니다. 08-11에서 호출문만으로는 알 수 없던 정보가 함수 선언에 적혀 있는 셈입니다.

### 08-13 `const` 참조와 리터럴

참조 매개변수와 `const` 참조 매개변수는 받을 수 있는 인자의 범위도 다릅니다. `string&`로 이름을 받는 함수에 문자열 리터럴을 넘겨 봅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

void Greet(string& name)
{
    cout << name << "님, 환영합니다." << endl;
}

int main()
{
    string hero = "Arin";

    Greet(hero);
    Greet("Bora");
    return 0;
}
```

**빌드 결과**

```text
error C2664: 'void Greet(std::string &)': 인수 1을(를) 'const char [5]'에서 'std::string &'(으)로 변환할 수 없습니다.
```

- `Greet(hero)`는 문제없습니다. 오류는 `Greet("Bora")` 줄에서 납니다.
- `"Bora"`는 `string` 변수가 아니라 문자열 리터럴입니다. 메시지의 `const char [5]`는 널 문자까지 5칸짜리 `char` 배열이라는 뜻입니다.

매개변수를 `const string&`로 바꾸면 두 호출 모두 됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

void Greet(const string& name)
{
    cout << name << "님, 환영합니다." << endl;
}

int main()
{
    string hero = "Arin";

    Greet(hero);
    Greet("Bora");
    Greet(hero + "2");
    return 0;
}
```

**실행 결과**

```text
Arin님, 환영합니다.
Bora님, 환영합니다.
Arin2님, 환영합니다.
```

`int`에서도 같은 일이 일어납니다.

```cpp
#include <iostream>
using namespace std;

void Show(int& value)
{
    cout << "값: " << value << endl;
}

int main()
{
    int hp = 120;

    Show(hp);
    Show(10);
    Show(hp + 5);
    return 0;
}
```

**빌드 결과**

```text
error C2664: 'void Show(int &)': 인수 1을(를) 'int'에서 'int &'(으)로 변환할 수 없습니다.
```

같은 오류가 `Show(10)` 줄과 `Show(hp + 5)` 줄에서 한 번씩 나옵니다. 매개변수를 `const int&`로 바꾸면 세 호출 모두 됩니다.

```cpp
#include <iostream>
using namespace std;

void Show(const int& value)
{
    cout << "값: " << value << endl;
}

int main()
{
    int hp = 120;

    Show(hp);
    Show(10);
    Show(hp + 5);
    return 0;
}
```

**실행 결과**

```text
값: 120
값: 10
값: 125
```

**이유**

리터럴 `10`, 계산 결과 `hp + 5`, 리터럴 `"Bora"`로 만든 `string`은 이름 붙은 변수가 아니라 그 줄에서만 쓰이고 사라지는 임시 값입니다.

- `int&`, `string&`는 "이 변수를 바꾸겠다"는 뜻입니다. 곧 사라질 임시 값을 바꾸는 것은 의미가 없고 대개 실수이므로 컴파일러가 막습니다. 08-9의 규칙 3과 같은 이유입니다.
- `const int&`, `const string&`는 "읽기만 하겠다"는 뜻입니다. 임시 값을 읽는 것은 문제가 없으므로 허용합니다. 이때 컴파일러는 임시 값을 담을 칸을 만들어 함수가 끝날 때까지 유지합니다. `Greet("Bora")`에서는 `"Bora"`로 임시 `string`을 만들어 넘깁니다.

| 인자 | `T&` 매개변수 | `const T&` 매개변수 | 값 매개변수 `T` |
|---|---|---|---|
| 변수 `hp` | 가능 | 가능 | 가능 |
| `const` 변수 `MaxHp` | 오류 | 가능 | 가능 |
| 리터럴 `10`, `"Bora"` | 오류 | 가능 | 가능 |
| 계산 결과 `hp + 5` | 오류 | 가능 | 가능 |

`const` 변수를 `int&`에 넘길 수 없는 것도 같은 맥락입니다. 바꾸지 않겠다고 선언한 변수를, 바꿀 수 있는 이름으로 넘길 수는 없습니다.

`const` 참조 매개변수는 값 매개변수가 받을 수 있는 인자를 모두 받으면서 복사를 하지 않습니다. 그래서 `string`이나 `vector`를 읽기만 하는 함수의 매개변수는 `const` 참조로 씁니다. `int`, `double`, `char`, `bool` 같은 작은 값은 복사 비용이 없으므로 `const int&` 대신 그냥 `int`로 받습니다.

### 08-14 범위 기반 for와 참조

Chapter 05의 범위 기반 `for`는 원소를 하나씩 변수에 복사해 주었습니다. 그래서 반복 변수를 바꿔도 원소는 바뀌지 않았고, 원소를 고칠 때는 인덱스를 썼습니다. 반복 변수를 참조로 선언하면 원소 자체에 이름을 붙여 받습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

void PrintScores(const vector<int>& scores)
{
    for (int s : scores)
    {
        cout << s << ' ';
    }
    cout << endl;
}

int main()
{
    vector<int> scores = {70, 85, 90};

    for (int s : scores)
    {
        s += 10;
    }
    cout << "int s  뒤: ";
    PrintScores(scores);

    for (int& s : scores)
    {
        s += 10;
    }
    cout << "int& s 뒤: ";
    PrintScores(scores);
    return 0;
}
```

**실행 결과**

```text
int s  뒤: 70 85 90
int& s 뒤: 80 95 100
```

범위 기반 `for`는 반복할 때마다 반복 변수를 원소로 초기화합니다.

```text
for (int s : scores)     매번  int  s = 원소;   → 복사본. s를 바꿔도 원소는 그대로
for (int& s : scores)    매번  int& s = 원소;   → 원소의 다른 이름. s를 바꾸면 원소가 바뀜
```

- 첫 번째 반복문은 복사본 `s`에 10을 더하고 버립니다. `scores`는 그대로입니다.
- 두 번째 반복문의 `s`는 원소의 참조입니다. `s += 10;`이 원소를 직접 바꿉니다.

**`auto`와 함께 쓰기**

`auto` 뒤에도 `&`를 붙일 수 있습니다. 원소가 `string`일 때 세 가지 모양을 비교합니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> names = {"Arin", "Bora", "Coco"};

    for (auto name : names)
    {
        name += "!";
    }
    cout << "auto 뒤       : ";
    for (const auto& name : names)
    {
        cout << name << ' ';
    }
    cout << endl;

    for (auto& name : names)
    {
        name += "!";
    }
    cout << "auto& 뒤      : ";
    for (const auto& name : names)
    {
        cout << name << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
auto 뒤       : Arin Bora Coco
auto& 뒤      : Arin! Bora! Coco!
```

- `for (auto name : names)`의 `name`은 `string` 복사본입니다. 반복할 때마다 문자열 하나를 통째로 복사합니다. `!`는 복사본에 붙고 버려집니다.
- `for (auto& name : names)`의 `name`은 원소의 참조입니다. 원소에 `!`가 붙습니다.
- `for (const auto& name : names)`의 `name`은 원소의 `const` 참조입니다. 복사하지 않고 읽기만 합니다. 출력하는 반복문에 이 모양을 썼습니다.

`const auto&`로 받은 반복 변수를 바꾸려 하면 컴파일 오류입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 85, 90};

    for (const int& s : scores)
    {
        s += 10;
    }
    return 0;
}
```

**빌드 결과**

```text
error C3892: 's': const 한정된 'const int &' 형식의 변수에의 할당입니다.
```

| 모양 | 반복 변수 | 원소 수정 | 쓰는 곳 |
|---|---|---|---|
| `for (auto x : v)` | 원소의 복사본 | 안 됨 | 원소가 `int`, `double`, `char`처럼 작을 때 읽기 |
| `for (auto& x : v)` | 원소의 참조 | 됨 | 원소를 바꿀 때 |
| `for (const auto& x : v)` | 원소의 `const` 참조 | 컴파일 오류 | 원소가 `string`, 구조체처럼 클 때 읽기 |

`auto` 자리에 `int`, `string`처럼 자료형을 직접 적어도 됩니다. 배열에도 똑같이 쓸 수 있습니다.

**구조체 원소에 쓰기**

몬스터 전체에 피해를 주는 광역 공격입니다. 바꾸는 반복문은 `auto&`, 출력하는 반복문은 `const auto&`를 씁니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 0;
};

int main()
{
    vector<Monster> monsters = {
        {"Slime", 30, 5},
        {"Goblin", 45, 8},
        {"Orc", 80, 12}
    };

    for (auto& m : monsters)
    {
        m.hp -= 20;
    }

    for (const auto& m : monsters)
    {
        cout << m.name << " HP " << m.hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Slime HP 10
Goblin HP 25
Orc HP 60
```

첫 번째 반복문을 `for (auto m : monsters)`로 쓰면 복사본의 HP만 줄고 `monsters`는 그대로입니다. 원소를 바꾸는 반복문에서 `&`를 빠뜨리는 것은 자주 하는 실수입니다.

### 08-15 구조체를 참조로 넘기기

구조체는 멤버가 여러 개라 값으로 넘기면 복사할 것이 많고, `string` 멤버가 있으면 글자까지 복사합니다. C에서는 구조체를 포인터로 넘기고 `->`로 멤버를 썼습니다.

```c
struct Monster
{
    char name[20];
    int hp;
    int attack;
};

void print_status(const struct Monster *m)
{
    printf("%s HP %d\n", m->name, m->hp);
}

void take_damage(struct Monster *m, int amount)
{
    m->hp -= amount;
    if (m->hp < 0)
    {
        m->hp = 0;
    }
}

print_status(&slime);
take_damage(&slime, 12);
```

C++에서는 읽기만 하는 함수는 `const` 참조로, 바꾸는 함수는 참조로 받습니다. 매개변수가 포인터가 아니므로 멤버는 `.`으로 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 0;
};

void PrintStatus(const Monster& m)
{
    cout << m.name << " HP " << m.hp << endl;
}

void TakeDamage(Monster& m, int amount)
{
    m.hp -= amount;
    if (m.hp < 0)
    {
        m.hp = 0;
    }
}

int main()
{
    Monster slime{"Slime", 30, 5};

    PrintStatus(slime);
    TakeDamage(slime, 12);
    PrintStatus(slime);
    TakeDamage(slime, 50);
    PrintStatus(slime);
    return 0;
}
```

**실행 결과**

```text
Slime HP 30
Slime HP 18
Slime HP 0
```

| | C | C++ |
|---|---|---|
| 읽기만 하는 함수 | `void print_status(const struct Monster *m)` | `void PrintStatus(const Monster& m)` |
| 바꾸는 함수 | `void take_damage(struct Monster *m, int amount)` | `void TakeDamage(Monster& m, int amount)` |
| 멤버 쓰기 | `m->hp` | `m.hp` |
| 호출 | `take_damage(&slime, 12);` | `TakeDamage(slime, 12);` |

- `PrintStatus`의 `m`은 `const` 참조이므로 구조체를 복사하지 않고, 함수 안에서 멤버를 바꿀 수도 없습니다.
- `TakeDamage`의 `m`은 참조이므로 `m.hp -= amount;`가 `main`의 `slime.hp`를 바꿉니다.

`const` 참조로 받은 구조체의 멤버를 바꾸려 하면 다음 오류가 납니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 0;
};

void PrintStatus(const Monster& m)
{
    m.hp = 0;
    cout << m.name << " HP " << m.hp << endl;
}

int main()
{
    Monster slime{"Slime", 30, 5};

    PrintStatus(slime);
    return 0;
}
```

**빌드 결과**

```text
error C3490: 'hp'은(는) const 개체를 통해 액세스되고 있으므로 수정할 수 없습니다.
```

**`vector`의 원소를 참조로 잡기**

`vector<Monster>`의 원소를 여러 번 쓸 때 `monsters[0].hp`, `monsters[0].name`을 반복해 적는 대신 참조 변수로 이름을 붙입니다. 이때 `&`를 빠뜨리면 복사본이 만들어집니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 0;
};

void PrintStatus(const Monster& m)
{
    cout << m.name << " HP " << m.hp << endl;
}

void TakeDamage(Monster& m, int amount)
{
    m.hp -= amount;
    if (m.hp < 0)
    {
        m.hp = 0;
    }
}

int main()
{
    vector<Monster> monsters = {
        {"Slime", 30, 5},
        {"Goblin", 45, 8}
    };

    Monster& target = monsters[0];
    Monster copy = monsters[1];

    TakeDamage(target, 15);
    TakeDamage(copy, 15);

    for (const auto& m : monsters)
    {
        PrintStatus(m);
    }
    cout << "copy: ";
    PrintStatus(copy);
    return 0;
}
```

**실행 결과**

```text
Slime HP 15
Goblin HP 45
copy: Goblin HP 30
```

- `Monster& target = monsters[0];`의 `target`은 벡터 안의 슬라임 자체입니다. `TakeDamage(target, 15)`로 벡터 안의 슬라임 HP가 15가 됩니다.
- `Monster copy = monsters[1];`의 `copy`는 고블린을 복사한 별개의 변수입니다. `copy`의 HP는 30이 됐지만 벡터 안의 고블린은 45 그대로입니다.
- `TakeDamage(monsters[0], 15)`처럼 원소를 바로 넘겨도 됩니다. 매개변수 `m`이 그 원소의 참조가 됩니다.

### 08-16 값으로 돌려주기

C에서는 함수가 배열을 돌려줄 수 없었습니다. 문자열이나 여러 개의 값을 만들어 주는 함수는 호출한 쪽이 버퍼를 준비해 넘기고, 함수가 그 버퍼를 채웠습니다.

```c
void make_status_line(char *buffer, int size, const char *name, int hp, int max_hp);

char line[64];
make_status_line(line, 64, "Arin", 120, 120);
```

`string`, `vector`, 구조체는 `int`처럼 `return`으로 돌려줄 수 있습니다. 버퍼 크기를 정할 필요도, 결과를 받을 매개변수를 따로 둘 필요도 없습니다.

**`string` 돌려주기**

```cpp
#include <iostream>
#include <string>
using namespace std;

string MakeStatusLine(const string& name, int hp, int maxHp)
{
    string line = name + " HP " + to_string(hp) + "/" + to_string(maxHp);

    return line;
}

int main()
{
    string line = MakeStatusLine("Arin", 120, 120);

    cout << line << endl;
    cout << MakeStatusLine("Bora", 45, 90) << endl;
    cout << "글자 수: " << MakeStatusLine("Slime", 30, 30).size() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120
Bora HP 45/90
글자 수: 14
```

- 함수 안에서 만든 지역 변수 `line`을 `return`하면 그 값이 호출한 쪽으로 넘어갑니다.
- 돌려받은 값은 변수에 담아도 되고, 바로 출력하거나 `.size()`처럼 이어서 써도 됩니다.

**`vector` 돌려주기**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<int> MakeDamageLog(int turns)
{
    vector<int> log;

    for (int turn = 1; turn <= turns; turn++)
    {
        log.push_back(10 + turn * 3);
    }
    return log;
}

int main()
{
    vector<int> damages = MakeDamageLog(5);
    int total = 0;

    for (int d : damages)
    {
        cout << d << ' ';
        total += d;
    }
    cout << endl;
    cout << "합계: " << total << endl;
    return 0;
}
```

**실행 결과**

```text
13 16 19 22 25
합계: 95
```

함수가 원소 개수를 스스로 정해서 돌려줍니다. 호출한 쪽은 `damages.size()`로 개수를 알 수 있으므로, C처럼 개수를 따로 돌려받지 않아도 됩니다.

**구조체 돌려주기**

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 0;
};

Monster MakeMonster(const string& name, int level)
{
    Monster m;

    m.name = name;
    m.hp = 20 + level * 10;
    m.attack = 3 + level * 2;
    return m;
}

int main()
{
    Monster slime = MakeMonster("Slime", 1);
    Monster orc = MakeMonster("Orc", 6);

    cout << slime.name << " HP " << slime.hp << " 공격력 " << slime.attack << endl;
    cout << orc.name << " HP " << orc.hp << " 공격력 " << orc.attack << endl;
    return 0;
}
```

**실행 결과**

```text
Slime HP 30 공격력 5
Orc HP 80 공격력 15
```

| 돌려줄 것 | C | C++ |
|---|---|---|
| 문자열 | 버퍼와 크기를 매개변수로 받아 채움 | `string`을 `return` |
| 여러 개의 값 | 배열과 개수를 매개변수로 받아 채움 | `vector`를 `return` |
| 구조체 | 구조체를 `return` | 구조체를 `return` |

함수가 새로 만든 값은 이렇게 값으로 돌려주는 것이 기본입니다. 큰 `vector`를 돌려줘도 느리지 않습니다. 복사 없이 넘어오는 이유는 Chapter 22에서 다룹니다.

매개변수와 달리 반환형에는 아직 참조를 쓰지 않습니다. 참조를 돌려주는 함수와 그때의 주의점은 Chapter 09에서 다룹니다.

### 08-17 매개변수 고르는 기준

매개변수를 적을 때마다 값, 참조, `const` 참조 가운데 하나를 골라야 합니다. 기준은 "함수가 그 인자로 무엇을 하는가"와 "자료형이 얼마나 큰가" 두 가지입니다.

| 상황 | 매개변수 | 예 |
|---|---|---|
| 작은 값을 읽기만 함 | 값 `T` | `int damage`, `double rate`, `bool isCritical`, `char grade`, `ItemType type` |
| 큰 값을 읽기만 함 | `const T&` | `const string& name`, `const vector<int>& scores`, `const Monster& m` |
| 호출한 쪽의 변수를 바꿈 | `T&` | `int& hp`, `vector<Item>& bag`, `Monster& target` |
| 대상이 없을 수도 있음 | 포인터 | Chapter 09 |

- 작은 값은 `int`, `double`, `bool`, `char`, `enum class`처럼 크기가 8바이트 이하인 기본 자료형입니다. 복사하는 것이 참조로 넘기는 것보다 느리지 않습니다.
- 큰 값은 `string`, `vector`, 구조체입니다.
- 참조는 언제나 대상이 있어야 합니다. "공격 대상이 없을 수도 있다"처럼 대상이 없는 경우까지 나타내야 하면 포인터를 씁니다.

```text
함수가 인자를 바꾸는가?
 ├─ 예 ──────────────────────▶ T&
 └─ 아니요
      └─ 자료형이 큰가?
           ├─ 예  string, vector, 구조체 ─▶ const T&
           └─ 아니요  int, double, bool ──▶ T
```

한 프로그램 안에서 세 가지를 모두 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp = 0;
    int maxHp = 0;
};

bool IsLow(int hp, int maxHp)
{
    return hp * 4 < maxHp;
}

void PrintStatus(const Player& p)
{
    cout << p.name << " HP " << p.hp << "/" << p.maxHp;
    if (IsLow(p.hp, p.maxHp))
    {
        cout << " 위험";
    }
    cout << endl;
}

void Heal(Player& p, int amount)
{
    p.hp += amount;
    if (p.hp > p.maxHp)
    {
        p.hp = p.maxHp;
    }
}

int main()
{
    Player arin{"Arin", 25, 120};

    PrintStatus(arin);
    Heal(arin, 30);
    PrintStatus(arin);
    Heal(arin, 200);
    PrintStatus(arin);
    return 0;
}
```

**실행 결과**

```text
Arin HP 25/120 위험
Arin HP 55/120
Arin HP 120/120
```

| 함수 | 매개변수 | 고른 이유 |
|---|---|---|
| `IsLow` | `int hp`, `int maxHp` | 작은 값을 읽기만 함 |
| `PrintStatus` | `const Player& p` | 구조체를 읽기만 함 |
| `Heal` | `Player& p` | `main`의 `arin`을 바꿈 |
| `Heal` | `int amount` | 작은 값을 읽기만 함 |

함수 머리의 매개변수 모양이 그 함수가 인자를 어떻게 다루는지 알려 줍니다. `const`가 붙은 참조는 "읽기만 한다", `const` 없는 참조는 "바꾼다"는 약속입니다.

### 08-18 종합: 파티 관리 함수 모음

파티원 목록을 `vector<Player>`로 두고, 이 벡터를 다루는 함수들을 만듭니다. 기본 인자, 오버로딩, 참조, `const` 참조, `swap`을 모두 씁니다.

| 함수 | 하는 일 | 쓰인 기능 |
|---|---|---|
| `PrintParty` | 파티원 전체를 출력 | `const` 참조 매개변수 |
| `HealAll` | 전원의 HP를 회복 | 참조 매개변수, 기본 인자, `auto&` 반복 |
| `Find` | 이름으로 찾아 번호를 돌려줌 | 오버로딩, `const string&` |
| `Find` | HP가 기준 이상인 첫 파티원의 번호를 돌려줌 | 오버로딩 |
| `SwapMembers` | 두 파티원의 순서를 바꿈 | 참조 매개변수, `swap` |

두 `Find`는 찾지 못하면 -1을 돌려줍니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int hp = 0;
    int maxHp = 0;
    int attack = 0;
};

void PrintParty(const vector<Player>& party);
void HealAll(vector<Player>& party, int amount = 10);
int Find(const vector<Player>& party, const string& name);
int Find(const vector<Player>& party, int minHp);
bool SwapMembers(vector<Player>& party, int a, int b);

int main()
{
    vector<Player> party = {
        {"Arin", 60, 120, 15},
        {"Bora", 85, 90, 22},
        {"Coco", 20, 70, 9}
    };

    cout << "[처음]" << endl;
    PrintParty(party);

    HealAll(party);
    cout << "[전원 회복]" << endl;
    PrintParty(party);

    cout << "[찾기]" << endl;
    cout << "Bora의 번호: " << Find(party, "Bora") << endl;
    cout << "Dain의 번호: " << Find(party, "Dain") << endl;
    cout << "HP 80 이상인 첫 파티원의 번호: " << Find(party, 80) << endl;
    cout << "HP 200 이상인 첫 파티원의 번호: " << Find(party, 200) << endl;

    cout << "[순서 바꾸기]" << endl;
    if (SwapMembers(party, 0, 2))
    {
        PrintParty(party);
    }
    if (!SwapMembers(party, 1, 5))
    {
        cout << "1번과 5번은 바꿀 수 없습니다." << endl;
    }

    HealAll(party, 40);
    cout << "[전원 40 회복]" << endl;
    PrintParty(party);
    return 0;
}

void PrintParty(const vector<Player>& party)
{
    for (size_t i = 0; i < party.size(); i++)
    {
        const Player& p = party[i];

        cout << i << ". " << p.name << " HP " << p.hp << "/" << p.maxHp
             << " 공격력 " << p.attack << endl;
    }
}

void HealAll(vector<Player>& party, int amount)
{
    for (auto& p : party)
    {
        p.hp += amount;
        if (p.hp > p.maxHp)
        {
            p.hp = p.maxHp;
        }
    }
}

int Find(const vector<Player>& party, const string& name)
{
    for (size_t i = 0; i < party.size(); i++)
    {
        if (party[i].name == name)
        {
            return static_cast<int>(i);
        }
    }
    return -1;
}

int Find(const vector<Player>& party, int minHp)
{
    for (size_t i = 0; i < party.size(); i++)
    {
        if (party[i].hp >= minHp)
        {
            return static_cast<int>(i);
        }
    }
    return -1;
}

bool SwapMembers(vector<Player>& party, int a, int b)
{
    int count = static_cast<int>(party.size());

    if (a < 0 || a >= count || b < 0 || b >= count)
    {
        return false;
    }
    swap(party[a], party[b]);
    return true;
}
```

**실행 결과**

```text
[처음]
0. Arin HP 60/120 공격력 15
1. Bora HP 85/90 공격력 22
2. Coco HP 20/70 공격력 9
[전원 회복]
0. Arin HP 70/120 공격력 15
1. Bora HP 90/90 공격력 22
2. Coco HP 30/70 공격력 9
[찾기]
Bora의 번호: 1
Dain의 번호: -1
HP 80 이상인 첫 파티원의 번호: 1
HP 200 이상인 첫 파티원의 번호: -1
[순서 바꾸기]
0. Coco HP 30/70 공격력 9
1. Bora HP 90/90 공격력 22
2. Arin HP 70/120 공격력 15
1번과 5번은 바꿀 수 없습니다.
[전원 40 회복]
0. Coco HP 70/70 공격력 9
1. Bora HP 90/90 공격력 22
2. Arin HP 110/120 공격력 15
```

- **프로토타입과 기본 인자**: `HealAll`의 기본 인자 `= 10`은 프로토타입에만 있고 아래의 정의에는 없습니다. `HealAll(party)`는 10씩, `HealAll(party, 40)`은 40씩 회복합니다.
- **`const` 참조**: `PrintParty`와 두 `Find`는 파티를 읽기만 하므로 `const vector<Player>&`로 받습니다. 벡터를 복사하지 않고, 실수로 바꿀 수도 없습니다. `PrintParty` 안의 `const Player& p = party[i];`는 원소에 짧은 이름을 붙인 것입니다.
- **참조**: `HealAll`과 `SwapMembers`는 파티를 바꾸므로 `vector<Player>&`로 받습니다. `HealAll`의 `for (auto& p : party)`에서 `&`를 빼면 복사본만 회복되고 파티는 그대로입니다.
- **오버로딩**: `Find(party, "Bora")`는 둘째 인자가 문자열이라 이름으로 찾는 `Find`가, `Find(party, 80)`은 둘째 인자가 `int`라 HP로 찾는 `Find`가 불립니다. 문자열 리터럴은 `int`로 바뀔 수 없고 `int`는 `string`으로 바뀔 수 없으므로 모호한 호출이 생기지 않습니다.
- **`const string&`와 리터럴**: 이름으로 찾는 `Find`의 매개변수가 `const string&`이므로 `"Bora"` 같은 리터럴을 바로 넘길 수 있습니다.
- **`swap`**: `SwapMembers`는 번호가 범위 안인지 먼저 검사한 뒤 `swap(party[a], party[b])`로 구조체 두 개를 통째로 맞바꿉니다. 바꿨는지 여부를 `bool`로 돌려줍니다.
- 처음에 Bora의 HP는 85라서 10을 회복하면 95가 되지만, 최대 HP 90을 넘지 않도록 90으로 맞춥니다.

## 연습문제

정답 코드는 Visual Studio x64, C++ 언어 표준 C++17 기준입니다. 입력이 있는 문제는 **입력 예**의 값을 키보드로 입력했을 때 **출력 예**가 나와야 합니다.

### 쉬움

#### 1. 프로토타입에 기본 인자 넣기

다음 프로그램은 `int first = Heal(50);` 줄에서 오류가 납니다. 한 줄만 고쳐서 회복량을 생략하면 10이 회복되게 하세요.

```cpp
#include <iostream>
using namespace std;

int Heal(int hp, int amount);

int main()
{
    int first = Heal(50);
    int second = Heal(50, 30);

    cout << first << endl;
    cout << second << endl;
    return 0;
}

int Heal(int hp, int amount)
{
    return hp + amount;
}
```

**빌드 결과**

```text
error C2660: 'Heal': 함수는 1개의 인수를 사용하지 않습니다.
```

**출력 예**

```text
60
80
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int Heal(int hp, int amount = 10);

int main()
{
    int first = Heal(50);
    int second = Heal(50, 30);

    cout << first << endl;
    cout << second << endl;
    return 0;
}

int Heal(int hp, int amount)
{
    return hp + amount;
}
```

기본 인자는 프로토타입에만 적습니다. 아래의 정의에도 `= 10`을 적으면 기본 인수 재정의 오류 C2572가 납니다.

</details>

#### 2. `Max` 오버로딩

두 값 가운데 큰 값을 돌려주는 함수 `Max`를 `int`용과 `double`용으로 오버로딩하세요. `main`에서 `Max(3, 7)`과 `Max(2.5, 1.5)`의 결과를 출력합니다.

**출력 예**

```text
7
2.5
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int Max(int a, int b)
{
    if (a > b)
    {
        return a;
    }
    return b;
}

double Max(double a, double b)
{
    if (a > b)
    {
        return a;
    }
    return b;
}

int main()
{
    cout << Max(3, 7) << endl;
    cout << Max(2.5, 1.5) << endl;
    return 0;
}
```

`Max(3, 7)`은 인자가 둘 다 `int`라 `int` 버전이, `Max(2.5, 1.5)`는 둘 다 `double`이라 `double` 버전이 불립니다. `Max(3, 2.5)`처럼 섞어 넘기면 두 함수가 똑같이 가까워서 오류 C2666이 납니다.

</details>

#### 3. 모호한 호출 고치기

다음 프로그램은 `Heal();` 줄에서 오류가 납니다. 함수 하나를 지워서 출력 예처럼 나오게 하세요.

```cpp
#include <iostream>
using namespace std;

void Heal()
{
    cout << "HP 10 회복" << endl;
}

void Heal(int amount = 10)
{
    cout << "HP " << amount << " 회복" << endl;
}

int main()
{
    Heal();
    Heal(30);
    return 0;
}
```

**빌드 결과**

```text
error C2668: 'Heal': 오버로드된 함수에 대한 호출이 모호합니다.
```

**출력 예**

```text
HP 10 회복
HP 30 회복
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

void Heal(int amount = 10)
{
    cout << "HP " << amount << " 회복" << endl;
}

int main()
{
    Heal();
    Heal(30);
    return 0;
}
```

`Heal()`은 인자 없는 `Heal()`에도, 기본 인자를 채운 `Heal(10)`에도 맞아서 모호했습니다. 기본 인자가 있는 함수 하나로 두 호출을 모두 처리할 수 있으므로 인자 없는 함수를 지웁니다.

</details>

#### 4. 참조로 맞바꾸기

정수 두 개를 입력받아 참조 매개변수를 쓰는 함수 `Swap`으로 맞바꾼 뒤 출력하세요.

**입력 예**

```text
3 7
```

**출력 예**

```text
7 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

void Swap(int& a, int& b)
{
    int temp = a;

    a = b;
    b = temp;
}

int main()
{
    int x = 0;
    int y = 0;

    cin >> x >> y;
    Swap(x, y);
    cout << x << ' ' << y << endl;
    return 0;
}
```

</details>

#### 5. 모든 원소 두 배로

첫 줄에 개수 N, 둘째 줄에 정수 N개를 입력받아 `vector<int>`에 넣으세요. 범위 기반 `for`와 `auto&`로 모든 원소를 두 배로 만든 뒤 한 줄에 출력합니다.

**입력 예**

```text
3
5 12 8
```

**출력 예**

```text
10 24 16
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> values;
    int n = 0;

    cin >> n;
    for (int i = 0; i < n; i++)
    {
        int value = 0;

        cin >> value;
        values.push_back(value);
    }

    for (auto& v : values)
    {
        v *= 2;
    }

    for (int v : values)
    {
        cout << v << ' ';
    }
    cout << endl;
    return 0;
}
```

두 배로 만드는 반복문에서 `&`를 빼면 복사본만 두 배가 되어 `5 12 8`이 그대로 출력됩니다.

</details>

### 보통

#### 6. 최솟값과 최댓값 한 번에 구하기

`vector<int>`를 읽기만 하는 매개변수로 받고, 최솟값과 최댓값을 참조 매개변수 두 개에 넣어 주는 함수 `MinMax`를 만드세요. 첫 줄에 개수 N, 둘째 줄에 정수 N개를 입력받습니다. N은 1 이상입니다.

**입력 예**

```text
5
15 22 8 30 12
```

**출력 예**

```text
최소: 8
최대: 30
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

void MinMax(const vector<int>& values, int& lo, int& hi)
{
    lo = values[0];
    hi = values[0];
    for (int v : values)
    {
        if (v < lo)
        {
            lo = v;
        }
        if (v > hi)
        {
            hi = v;
        }
    }
}

int main()
{
    vector<int> damages;
    int n = 0;
    int low = 0;
    int high = 0;

    cin >> n;
    for (int i = 0; i < n; i++)
    {
        int value = 0;

        cin >> value;
        damages.push_back(value);
    }

    MinMax(damages, low, high);
    cout << "최소: " << low << endl;
    cout << "최대: " << high << endl;
    return 0;
}
```

읽기만 하는 벡터는 `const vector<int>&`, 결과를 써 넣을 변수는 `int&`로 받습니다. 한 함수 안에서 두 종류의 참조를 역할에 따라 나눠 씁니다.

</details>

#### 7. `Clamp` 오버로딩

값이 범위를 벗어나면 범위의 끝 값으로 맞춰 돌려주는 함수 `Clamp`를 `int`용과 `double`용으로 오버로딩하세요. 매개변수는 값, 하한, 상한 순서입니다. 다음 네 호출의 결과를 차례로 출력합니다.

- `Clamp(150, 0, 120)`
- `Clamp(-5, 0, 120)`
- `Clamp(1.75, 0.0, 1.0)`
- `Clamp(0.25, 0.0, 1.0)`

**출력 예**

```text
120
0
1
0.25
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int Clamp(int value, int lo, int hi)
{
    if (value < lo)
    {
        return lo;
    }
    if (value > hi)
    {
        return hi;
    }
    return value;
}

double Clamp(double value, double lo, double hi)
{
    if (value < lo)
    {
        return lo;
    }
    if (value > hi)
    {
        return hi;
    }
    return value;
}

int main()
{
    cout << Clamp(150, 0, 120) << endl;
    cout << Clamp(-5, 0, 120) << endl;
    cout << Clamp(1.75, 0.0, 1.0) << endl;
    cout << Clamp(0.25, 0.0, 1.0) << endl;
    return 0;
}
```

세 인자의 자료형을 맞춰서 호출해야 합니다. `Clamp(1.75, 0, 1)`처럼 `double`과 `int`를 섞으면 첫째 인자는 `double` 버전에, 나머지 인자는 `int` 버전에 더 가까워서 오류 C2666이 납니다.

</details>

#### 8. 상점에서 구매하기

함수 `Buy`는 소지금 `gold`, 단가 `price`, 개수 `count`를 받습니다. 개수의 기본 인자는 1입니다. 소지금이 충분하면 소지금에서 값을 빼고 `true`를, 부족하면 소지금을 그대로 두고 `false`를 돌려줍니다.

소지금 500으로 시작해 다음 순서로 구매하고, 구매할 때마다 결과와 남은 골드를 출력하세요.

- `Potion` 단가 50, 1개
- `Potion` 단가 50, 3개
- `Elixir` 단가 200, 2개
- `Sword` 단가 300, 1개

**출력 예**

```text
Potion 1개 구매 성공, 남은 골드 450
Potion 3개 구매 성공, 남은 골드 300
Elixir 2개 구매 실패, 남은 골드 300
Sword 1개 구매 성공, 남은 골드 0
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

bool Buy(int& gold, int price, int count = 1)
{
    int total = price * count;

    if (total > gold)
    {
        return false;
    }
    gold -= total;
    return true;
}

void Report(const string& name, int count, bool success, int gold)
{
    cout << name << ' ' << count << "개 구매 ";
    if (success)
    {
        cout << "성공";
    }
    else
    {
        cout << "실패";
    }
    cout << ", 남은 골드 " << gold << endl;
}

int main()
{
    int gold = 500;
    bool success = false;

    success = Buy(gold, 50);
    Report("Potion", 1, success, gold);

    success = Buy(gold, 50, 3);
    Report("Potion", 3, success, gold);

    success = Buy(gold, 200, 2);
    Report("Elixir", 2, success, gold);

    success = Buy(gold, 300);
    Report("Sword", 1, success, gold);
    return 0;
}
```

- `gold`는 함수가 바꿔야 하므로 `int&`, `price`와 `count`는 읽기만 하는 작은 값이라 `int`입니다.
- `Report`의 `gold`는 출력만 하므로 값으로 받습니다.
- `Buy`의 결과를 변수 `success`에 먼저 담은 뒤 `Report`를 호출합니다. `Report("Potion", 1, Buy(gold, 50), gold)`처럼 한 줄에 쓰면 `Buy`가 `gold`를 바꾸기 전의 값이 넷째 인자로 넘어갈 수 있습니다.

</details>

### 어려움

#### 9. 포인터 매개변수 함수 묶음을 참조로 다시 쓰기

다음은 C 과정의 방식으로 쓴 프로그램입니다. 같은 출력을 내는 C++ 프로그램으로 다시 쓰세요.

- `char name[20]`은 `string`으로, `printf`는 `cout`으로 바꿉니다.
- 구조체를 읽기만 하는 함수는 `const` 참조로, 바꾸는 함수는 참조로 받습니다.
- 함수 이름은 `PrintStatus`, `TakeDamage`, `Heal`, `Attack`, `Drain`, `IsAlive`로 하고, `IsAlive`는 `bool`을 돌려줍니다.
- 프로그램 어디에도 `*`, `->`, 주소 연산자 `&`가 남지 않아야 합니다.

```c
#include <stdio.h>

struct Character
{
    char name[20];
    int hp;
    int max_hp;
    int attack;
};

void print_status(const struct Character *c)
{
    printf("%s HP %d/%d\n", c->name, c->hp, c->max_hp);
}

void take_damage(struct Character *c, int amount)
{
    c->hp -= amount;
    if (c->hp < 0)
    {
        c->hp = 0;
    }
}

void heal(struct Character *c, int amount)
{
    c->hp += amount;
    if (c->hp > c->max_hp)
    {
        c->hp = c->max_hp;
    }
}

void attack(const struct Character *attacker, struct Character *target)
{
    printf("%s의 공격! %s에게 %d 피해\n", attacker->name, target->name, attacker->attack);
    take_damage(target, attacker->attack);
}

void drain(struct Character *attacker, struct Character *target, int amount)
{
    printf("%s의 흡수! %s의 HP %d 흡수\n", attacker->name, target->name, amount);
    take_damage(target, amount);
    heal(attacker, amount);
}

int is_alive(const struct Character *c)
{
    return c->hp > 0;
}

int main(void)
{
    struct Character arin = {"Arin", 120, 120, 15};
    struct Character slime = {"Slime", 30, 30, 5};

    print_status(&arin);
    print_status(&slime);
    attack(&arin, &slime);
    attack(&slime, &arin);
    drain(&arin, &slime, 10);
    print_status(&arin);
    print_status(&slime);
    attack(&arin, &slime);
    print_status(&slime);
    if (!is_alive(&slime))
    {
        printf("%s 쓰러짐\n", slime.name);
    }
    return 0;
}
```

**출력 예**

```text
Arin HP 120/120
Slime HP 30/30
Arin의 공격! Slime에게 15 피해
Slime의 공격! Arin에게 5 피해
Arin의 흡수! Slime의 HP 10 흡수
Arin HP 120/120
Slime HP 5/30
Arin의 공격! Slime에게 15 피해
Slime HP 0/30
Slime 쓰러짐
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Character
{
    string name;
    int hp = 0;
    int maxHp = 0;
    int attack = 0;
};

void PrintStatus(const Character& c)
{
    cout << c.name << " HP " << c.hp << "/" << c.maxHp << endl;
}

void TakeDamage(Character& c, int amount)
{
    c.hp -= amount;
    if (c.hp < 0)
    {
        c.hp = 0;
    }
}

void Heal(Character& c, int amount)
{
    c.hp += amount;
    if (c.hp > c.maxHp)
    {
        c.hp = c.maxHp;
    }
}

void Attack(const Character& attacker, Character& target)
{
    cout << attacker.name << "의 공격! " << target.name << "에게 " << attacker.attack << " 피해" << endl;
    TakeDamage(target, attacker.attack);
}

void Drain(Character& attacker, Character& target, int amount)
{
    cout << attacker.name << "의 흡수! " << target.name << "의 HP " << amount << " 흡수" << endl;
    TakeDamage(target, amount);
    Heal(attacker, amount);
}

bool IsAlive(const Character& c)
{
    return c.hp > 0;
}

int main()
{
    Character arin{"Arin", 120, 120, 15};
    Character slime{"Slime", 30, 30, 5};

    PrintStatus(arin);
    PrintStatus(slime);
    Attack(arin, slime);
    Attack(slime, arin);
    Drain(arin, slime, 10);
    PrintStatus(arin);
    PrintStatus(slime);
    Attack(arin, slime);
    PrintStatus(slime);
    if (!IsAlive(slime))
    {
        cout << slime.name << " 쓰러짐" << endl;
    }
    return 0;
}
```

| C의 함수 | C++의 함수 | 매개변수를 고른 이유 |
|---|---|---|
| `print_status(const struct Character *c)` | `PrintStatus(const Character& c)` | 읽기만 함 |
| `take_damage(struct Character *c, int amount)` | `TakeDamage(Character& c, int amount)` | `c`의 HP를 바꿈 |
| `heal(struct Character *c, int amount)` | `Heal(Character& c, int amount)` | `c`의 HP를 바꿈 |
| `attack(const struct Character *attacker, struct Character *target)` | `Attack(const Character& attacker, Character& target)` | 공격자는 읽기만 하고 대상은 바꿈 |
| `drain(struct Character *attacker, struct Character *target, int amount)` | `Drain(Character& attacker, Character& target, int amount)` | 둘 다 바꿈 |
| `int is_alive(const struct Character *c)` | `bool IsAlive(const Character& c)` | 읽기만 함 |

- `Attack` 안에서 `target`을 `TakeDamage`에 그대로 넘깁니다. 참조로 받은 매개변수를 다른 함수의 참조 매개변수로 넘기면 맨 처음 호출한 쪽의 변수까지 이어집니다. `TakeDamage`가 바꾸는 것은 `main`의 `slime`입니다.
- `Attack`의 `attacker`는 `const` 참조이므로 `TakeDamage(attacker, 5)`처럼 바꾸는 함수에 넘기면 컴파일 오류가 납니다. 읽기만 하겠다는 약속을 컴파일러가 지켜 줍니다.
- 흡수로 Arin의 HP는 115에서 125가 되지만 최대 HP 120으로 맞춰집니다.

</details>

#### 10. 인벤토리 함수 세트

구조체 `Item`은 이름 `name`, 가격 `price`, 개수 `count`를 가집니다. 가방 `vector<Item>`을 다루는 함수 네 개를 만들고 메뉴와 연결하세요. 매개변수를 값, 참조, `const` 참조 가운데 알맞은 것으로 정합니다.

| 함수 | 하는 일 |
|---|---|
| `AddItem` | 가방, 이름, 가격, 개수를 받음. 개수의 기본 인자는 1. 같은 이름이 있으면 개수만 더하고 없으면 새로 넣음. `이름 N개 추가`를 출력 |
| `UseItem` | 가방과 이름을 받음. 개수를 1 줄이고 0이 되면 가방에서 지움. 사용했으면 `true`, 그 이름이 없으면 `false`를 돌려줌 |
| `TotalValue` | 가방을 받아 가격 × 개수의 합을 돌려줌 |
| `PrintBag` | 가방을 받아 아이템마다 `이름 가격G x개수`를 출력하고 마지막 줄에 `총액: 합계G`를 출력. 비어 있으면 `가방이 비었습니다.`를 출력 |

프로그램은 시작할 때 `AddItem(bag, "Potion", 50);`으로 포션 1개를 넣습니다. 그 뒤 메뉴 번호를 반복해 입력받습니다.

| 입력 | 동작 |
|---|---|
| `1 이름 가격 개수` | `AddItem` 호출 |
| `2 이름` | `UseItem` 호출. 결과에 따라 `이름 사용` 또는 `이름 없음` 출력 |
| `3` | `PrintBag` 호출 |
| `0` | `종료`를 출력하고 끝냄 |

**입력 예**

```text
1 Potion 50 3
1 Sword 300 1
1 Potion 50 2
3
2 Potion
2 Shield
2 Sword
3
0
```

**출력 예**

```text
Potion 1개 추가
Potion 3개 추가
Sword 1개 추가
Potion 2개 추가
Potion 50G x6
Sword 300G x1
총액: 600G
Potion 사용
Shield 없음
Sword 사용
Potion 50G x5
총액: 250G
종료
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price = 0;
    int count = 0;
};

int FindItem(const vector<Item>& bag, const string& name)
{
    for (size_t i = 0; i < bag.size(); i++)
    {
        if (bag[i].name == name)
        {
            return static_cast<int>(i);
        }
    }
    return -1;
}

void AddItem(vector<Item>& bag, const string& name, int price, int count = 1)
{
    int index = FindItem(bag, name);

    if (index == -1)
    {
        bag.push_back({name, price, count});
    }
    else
    {
        bag[index].count += count;
    }
    cout << name << ' ' << count << "개 추가" << endl;
}

bool UseItem(vector<Item>& bag, const string& name)
{
    int index = FindItem(bag, name);

    if (index == -1)
    {
        return false;
    }
    bag[index].count--;
    if (bag[index].count == 0)
    {
        bag.erase(bag.begin() + index);
    }
    return true;
}

int TotalValue(const vector<Item>& bag)
{
    int total = 0;

    for (const auto& item : bag)
    {
        total += item.price * item.count;
    }
    return total;
}

void PrintBag(const vector<Item>& bag)
{
    if (bag.empty())
    {
        cout << "가방이 비었습니다." << endl;
        return;
    }
    for (const auto& item : bag)
    {
        cout << item.name << ' ' << item.price << "G x" << item.count << endl;
    }
    cout << "총액: " << TotalValue(bag) << "G" << endl;
}

int main()
{
    vector<Item> bag;
    int menu = 0;

    AddItem(bag, "Potion", 50);

    while (cin >> menu && menu != 0)
    {
        if (menu == 1)
        {
            string name;
            int price = 0;
            int count = 0;

            cin >> name >> price >> count;
            AddItem(bag, name, price, count);
        }
        else if (menu == 2)
        {
            string name;

            cin >> name;
            if (UseItem(bag, name))
            {
                cout << name << " 사용" << endl;
            }
            else
            {
                cout << name << " 없음" << endl;
            }
        }
        else if (menu == 3)
        {
            PrintBag(bag);
        }
    }
    cout << "종료" << endl;
    return 0;
}
```

| 함수 | 가방 매개변수 | 이유 |
|---|---|---|
| `FindItem` | `const vector<Item>&` | 찾기만 함 |
| `AddItem` | `vector<Item>&` | 원소를 넣거나 개수를 바꿈 |
| `UseItem` | `vector<Item>&` | 개수를 줄이거나 원소를 지움 |
| `TotalValue` | `const vector<Item>&` | 읽기만 함 |
| `PrintBag` | `const vector<Item>&` | 읽기만 함 |

- 이름은 모든 함수가 `const string&`로 받습니다. `AddItem(bag, "Potion", 50)`의 리터럴도, `cin`으로 입력받은 `string` 변수도 받을 수 있습니다.
- 가격과 개수는 작은 값이라 `int`로 받습니다.
- 같은 이름을 찾는 일이 `AddItem`과 `UseItem`에 모두 필요해서 `FindItem`으로 따로 뺐습니다. 찾으면 번호를, 없으면 -1을 돌려줍니다.
- `PrintBag`은 `const` 참조로 받은 `bag`을 `TotalValue`에 그대로 넘깁니다. `TotalValue`의 매개변수도 `const` 참조라서 넘길 수 있습니다. `const` 참조로 받은 것을 `vector<Item>&`를 받는 `AddItem`에 넘기면 컴파일 오류입니다.

</details>

---

[<< 이전 문서](./07-string.md) / [다음 문서 >>](./09-pointer.md)

[상위 문서로 돌아가기](./README.md)
