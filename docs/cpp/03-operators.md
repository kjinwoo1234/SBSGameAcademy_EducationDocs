# Chapter 03 연산자와 형 변환

## 학습 목표

- 비교·논리 연산의 결과가 `bool`임을 확인하고, `bool`과 정수 사이의 변환 규칙을 말할 수 있다.
- `<<`와 다른 연산자가 섞인 출력식에서 괄호가 필요한 경우를 가려낼 수 있다.
- `char` 계산 결과가 숫자로 출력되는 이유를 설명하고 문자로 출력할 수 있다.
- 암시적 변환에서 나오는 경고 C4244의 뜻을 설명하고 `static_cast`로 의도를 드러낼 수 있다.
- C 스타일 캐스트 대신 `static_cast`를 쓰는 이유를 설명할 수 있다.
- `const_cast`, `reinterpret_cast`가 무엇을 하는 캐스트인지 구분할 수 있다.
- C++에서 `void*`를 다른 포인터에 넣을 때 캐스트가 필요한 이유를 설명할 수 있다.
- `<cmath>` 함수와 `min`, `max`로 게임 수치를 계산할 수 있다.

## 본문

### 03-1 C와 같은 연산자

C에서 쓰던 연산자는 C++에서도 모양, 뜻, 우선순위가 모두 같습니다.

| 분류 | 연산자 | 예 |
|---|---|---|
| 산술 | `+` `-` `*` `/` `%` | `attack - defense / 2` |
| 대입 | `=` | `hp = 100` |
| 복합 대입 | `+=` `-=` `*=` `/=` `%=` | `hp -= damage` |
| 증감 | `++` `--` | `turn++` |
| 비교 | `==` `!=` `<` `>` `<=` `>=` | `hp > 0` |
| 논리 | `&&` `\|\|` `!` | `hp > 0 && mp >= 10` |
| 비트 | `&` `\|` `^` `~` `<<` `>>` | `flags & 1` |
| 조건 | `? :` | `hp < 20 ? 5 : 0` |
| 크기 | `sizeof` | `sizeof(damage)` |

Arin이 Slime을 한 번 공격하는 계산을 C에서 쓰던 연산자 그대로 적고, 출력만 `cout`으로 바꾼 프로그램입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;
    int defense = 8;
    int slimeHp = 30;
    int turn = 0;

    int damage = attack - defense / 2;
    slimeHp -= damage;
    turn++;

    int bonus = slimeHp < 20 ? 5 : 0;

    cout << "피해량: " << damage << endl;
    cout << "Slime의 남은 HP: " << slimeHp << endl;
    cout << "턴: " << turn << endl;
    cout << "턴을 2로 나눈 나머지: " << turn % 2 << endl;
    cout << "추가 피해: " << bonus << endl;
    cout << "damage의 크기: " << sizeof(damage) << endl;
    return 0;
}
```

**실행 결과**

```text
피해량: 11
Slime의 남은 HP: 19
턴: 1
턴을 2로 나눈 나머지: 1
추가 피해: 5
damage의 크기: 4
```

- `defense / 2`는 정수끼리의 나눗셈이라 4이고, 곱셈·나눗셈이 뺄셈보다 먼저이므로 `damage`는 15 - 4 = 11입니다.
- `slimeHp -= damage;`, `turn++;`, `? :`도 C에서 쓰던 그대로 동작합니다.

계산하는 방법은 달라지지 않았습니다. 달라진 것은 세 가지입니다.

| 달라진 것 | 내용 | 절 |
|---|---|---|
| 결과의 타입 | 비교와 논리 연산의 결과가 `int`가 아니라 `bool` | 03-2, 03-3 |
| 출력하는 방법 | `printf`의 형식 지정자가 없어져서 식의 타입과 `<<`의 우선순위가 출력을 결정 | 03-4, 03-5 |
| 형 변환 | 타입을 바꾸는 문법이 목적별로 나뉘고, C가 허용하던 변환 일부가 오류 | 03-6 \~ 03-11 |

### 03-2 비교와 논리의 결과는 `bool`

C에서 `hp > 0` 같은 비교식의 결과는 `int` 값 1 또는 0이었습니다. C++에서는 비교 연산자와 논리 연산자의 결과가 `bool` 값 `true` 또는 `false`입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 80;
    int mp = 5;

    cout << (hp > 0) << endl;
    cout << (mp >= 10) << endl;

    cout << boolalpha;
    cout << (hp > 0) << endl;
    cout << (mp >= 10) << endl;
    cout << (hp > 0 && mp >= 10) << endl;
    cout << (hp > 0 || mp >= 10) << endl;
    cout << !(hp > 0) << endl;
    return 0;
}
```

**실행 결과**

```text
1
0
true
false
false
true
false
```

- 처음 두 줄은 `bool` 값을 그대로 출력해서 `1`, `0`으로 보입니다. C에서 보던 것과 같은 모양입니다.
- `boolalpha`를 보낸 뒤에는 같은 식이 `true`, `false`로 출력됩니다. 결과가 정수였다면 `boolalpha`는 아무 영향도 주지 않았을 것입니다. 결과의 타입이 `bool`이라는 증거입니다.
- `&&`, `||`, `!`의 결과도 `bool`입니다.
- 비교식을 감싼 괄호는 꼭 있어야 합니다. 이유는 03-4에서 다룹니다.

**`sizeof`로 확인하기**

타입이 다르면 크기도 다릅니다. 같은 식의 크기를 C와 C++에서 각각 출력해 봅니다.

```c
#include <stdio.h>

int main(void)
{
    int hp = 80;

    printf("%d\n", (int)sizeof(hp > 0));
    return 0;
}
```

**실행 결과**

```text
4
```

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 80;

    cout << sizeof(hp > 0) << endl;
    return 0;
}
```

**실행 결과**

```text
1
```

| | C | C++ |
|---|---|---|
| `hp > 0`의 타입 | `int` | `bool` |
| `sizeof(hp > 0)` | 4 | 1 |
| 결과 값 | 1 또는 0 | `true` 또는 `false` |

**결과를 `bool` 변수에 담기**

결과가 `bool`이므로 `bool` 변수에 그대로 담을 수 있습니다. C에서는 이런 값을 `int` 변수에 담았습니다.

```c
int isAlive = hp > 0;
int canCast = isAlive && mp >= 10;
```

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 80;
    int mp = 5;

    bool isAlive = hp > 0;
    bool canCast = isAlive && mp >= 10;

    cout << boolalpha;
    cout << "생존: " << isAlive << endl;
    cout << "스킬 사용 가능: " << canCast << endl;

    mp += 10;
    canCast = isAlive && mp >= 10;
    cout << "MP 회복 뒤 스킬 사용 가능: " << canCast << endl;
    return 0;
}
```

**실행 결과**

```text
생존: true
스킬 사용 가능: false
MP 회복 뒤 스킬 사용 가능: true
```

- `bool isAlive = hp > 0;`은 비교 결과 `true`를 그대로 저장합니다.
- `isAlive && mp >= 10`은 `bool` 변수와 비교식을 `&&`로 묶은 식입니다. 처음에는 `mp`가 5라서 `false`이고, `mp`를 15로 올린 뒤 다시 계산하면 `true`입니다.
- 변수의 타입이 `bool`이면 코드를 읽는 사람이 "이 변수에는 참 또는 거짓만 들어간다"는 것을 선언에서 바로 알 수 있습니다. `int isAlive`는 2나 -1이 들어가도 막을 방법이 없습니다.

### 03-3 `bool`과 정수의 변환

C에서 조건식에 정수를 쓰면 0은 거짓, 0이 아닌 값은 참이었습니다. C++의 `bool`도 같은 규칙으로 정수와 서로 바뀝니다. 다만 `bool` 변수에 저장되는 순간 값은 `true`나 `false` 둘 중 하나로 정리됩니다.

**정수와 실수에서 `bool`로**

| 원래 값 | `bool`로 바뀐 값 |
|---|---|
| 0, `0.0` | `false` |
| 그 밖의 모든 값 | `true` |

```cpp
#include <iostream>
using namespace std;

int main()
{
    int zero = 0;
    int potionCount = 3;
    int debt = -500;
    double rate = 0.5;

    bool a = zero;
    bool b = potionCount;
    bool c = debt;
    bool d = rate;

    cout << boolalpha;
    cout << a << endl;
    cout << b << endl;
    cout << c << endl;
    cout << d << endl;
    return 0;
}
```

**실행 결과**

```text
false
true
true
true
```

- 0만 `false`가 됩니다.
- 3, -500, 0.5는 모두 0이 아니므로 `true`입니다. 음수도, 1보다 작은 실수도 `true`입니다.

**`bool`에서 정수로**

| `bool` 값 | 정수로 바뀐 값 |
|---|---|
| `false` | 0 |
| `true` | 1 |

`bool` 값을 계산에 쓰면 먼저 `int`로 바뀝니다. 그래서 `true + true`는 2입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool hasRedKey = true;
    bool hasBlueKey = false;
    bool hasGoldKey = true;

    int keyCount = hasRedKey + hasBlueKey + hasGoldKey;

    cout << "true + true: " << true + true << endl;
    cout << "sizeof(true + true): " << sizeof(true + true) << endl;
    cout << "열쇠 개수: " << keyCount << endl;
    return 0;
}
```

**실행 결과**

```text
true + true: 2
sizeof(true + true): 4
열쇠 개수: 2
```

- `true + true`의 크기가 4라는 것은 덧셈 결과가 `bool`이 아니라 `int`라는 뜻입니다.
- `true`가 1이므로 `bool` 변수 여러 개를 더하면 `true`인 것의 개수가 됩니다.

**개수를 `bool`에 담으면 사라진다**

`bool` 변수는 `true`와 `false`만 기억합니다. 3을 넣었다가 다시 꺼내도 3은 돌아오지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int potionCount = 3;

    bool hasPotion = potionCount;
    int restored = hasPotion;

    cout << "potionCount: " << potionCount << endl;
    cout << "hasPotion: " << hasPotion << endl;
    cout << "restored: " << restored << endl;
    return 0;
}
```

**실행 결과**

```text
potionCount: 3
hasPotion: 1
restored: 1
```

```text
potionCount (int)      hasPotion (bool)       restored (int)
┌─────────┐   0 아님   ┌─────────┐    true    ┌─────────┐
│    3    │ ─────────▶ │  true   │ ─────────▶ │    1    │
└─────────┘            └─────────┘            └─────────┘
```

- `hasPotion`에는 "3개"가 아니라 "있다"만 저장됩니다.
- 그 값을 다시 `int`에 넣으면 `true`가 1로 바뀔 뿐입니다. 개수는 `int` 변수에, 있고 없음은 `bool` 변수에 담습니다.

**숫자를 직접 넣으면 나오는 경고**

변수가 아니라 숫자를 직접 `bool` 변수에 넣으면 컴파일러가 경고로 알려 줍니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool hasKey = 42;

    cout << hasKey << endl;
    return 0;
}
```

**컴파일 경고**

```text
warning C4305: '초기화 중': 'int'에서 'bool'(으)로 잘립니다.
```

**실행 결과**

```text
1
```

경고는 "`int` 값 42가 `bool`에 들어가면서 잘린다"는 뜻입니다. 프로그램은 만들어지고, 42는 0이 아니므로 `hasKey`는 `true`가 되어 `1`이 출력됩니다.

**중괄호 초기화는 막는다**

Chapter 02에서 중괄호 초기화는 축소 변환을 오류로 막았습니다. `int`에서 `bool`로 바뀌는 것도 값을 잃는 축소 변환입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool hasKey{42};

    cout << hasKey << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C2397: 'int'에서 'bool'(으)로의 변환에는 축소 변환이 필요합니다.
warning C4305: '초기화 중': 'int'에서 'bool'(으)로 잘립니다.
```

같은 줄에 경고 C4305도 함께 나오지만, 오류 C2397이 있으므로 프로그램은 만들어지지 않습니다. `=`로 넣으면 경고만 내고 통과시키던 것을 `{}`는 오류로 막습니다.

`bool hasKey{true};`처럼 `bool` 값을 넣거나, `bool hasKey{potionCount > 0};`처럼 비교식을 넣으면 오류가 없습니다. 개수가 있는지 묻고 싶을 때는 `potionCount > 0`이라고 비교식으로 적는 편이 뜻도 분명합니다.

### 03-4 `<<`와 연산자 우선순위

`<<`는 C에서 비트를 왼쪽으로 미는 시프트 연산자였습니다. C++은 이 연산자를 `cout`과 함께 쓸 때 "출력"이라는 뜻으로 다시 쓰고 있을 뿐, 연산자 자체는 같은 것입니다. 그래서 우선순위도 시프트 연산자의 우선순위 그대로입니다.

```text
높음   *  /  %
       +  -
       <<  >>            ← cout의 << 는 여기
       <  >  <=  >=
       ==  !=
       &
       ^
       |
       &&
       ||
낮음   ? :
```

`<<`보다 위에 있는 산술 연산자는 `<<`보다 먼저 계산되므로 괄호 없이 써도 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a = 7;
    int b = 2;

    cout << a + b << endl;
    cout << a * b - 1 << endl;
    cout << a % b << endl;
    return 0;
}
```

**실행 결과**

```text
9
13
1
```

`<<`보다 아래에 있는 연산자는 사정이 다릅니다. 컴파일러가 `<<`를 먼저 묶어 버립니다.

**오류가 나는 경우: 비교 연산자**

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a = 7;
    int b = 2;

    cout << a > b;
    return 0;
}
```

**컴파일 오류**

```text
error C2678: 이항 '>': 왼쪽 피연산자로 'std::basic_ostream<char,std::char_traits<char>>' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
```

컴파일러는 이 문장을 다음과 같이 묶습니다.

```text
cout << a > b;
└───┬───┘
    ① cout << a     a를 출력하고, 결과는 cout
        └────┬────┘
             ② cout > b     cout과 b를 비교?  → 오류
```

`<<`가 `>`보다 우선순위가 높아서 `cout << a`가 먼저 묶이고, 그 결과인 `cout`과 `b`를 `>`로 비교하려다 실패합니다. 오류 메시지의 `std::basic_ostream<...>`은 `cout`의 타입 이름입니다. 메시지는 "`>`의 왼쪽에 `cout`이 왔는데, `cout`을 `>`로 비교하는 방법이 없다"는 뜻입니다.

줄 끝에 `<< endl`을 붙이면 같은 실수인데도 오류 메시지가 달라집니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a = 7;
    int b = 2;

    cout << a > b << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C2563: 정식 매개 변수 목록과 일치하지 않는 항목이 있습니다.
error C2568: '<<': 함수 오버로드를 확인할 수 없습니다.
```

이번에는 `b << endl`이 먼저 묶입니다. 컴파일러는 정수 `b`를 `endl`만큼 시프트하는 식으로 읽으려다 실패하고, 그 사실을 `<<`에 대한 오류로 알립니다. 메시지에 `>`가 보이지 않아 원인을 찾기 어렵지만, `cout` 줄에서 이 두 오류가 함께 나오면 괄호가 빠진 비교식을 먼저 의심합니다.

**오류가 나는 경우: 비트 연산자**

```cpp
#include <iostream>
using namespace std;

int main()
{
    int flags = 5;

    cout << flags & 1;
    return 0;
}
```

**컴파일 오류**

```text
error C2678: 이항 '&': 왼쪽 피연산자로 'std::basic_ostream<char,std::char_traits<char>>' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
```

같은 이유입니다. `cout << flags`가 먼저 묶이고, 그 결과인 `cout`과 1을 `&`로 계산하려다 실패합니다. `|`, `^`, `==`, `!=`도 같은 오류가 납니다.

**오류 없이 틀린 결과가 나오는 경우**

더 조심해야 하는 것은 컴파일이 되는데 결과가 틀리는 경우입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a = 7;
    int b = 0;
    int level = 1;
    int hp = 0;

    cout << a && b;
    cout << endl;

    cout << level << 3;
    cout << endl;

    cout << hp ? 1 : 2;
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
7
13
0
```

세 줄 모두 오류도 경고도 없이 컴파일되지만, 의도한 값은 하나도 나오지 않았습니다.

| 문장 | 의도 | 컴파일러가 묶은 모양 | 출력 |
|---|---|---|---|
| `cout << a && b;` | `a && b`의 결과 0 | `(cout << a) && b;` | `7` |
| `cout << level << 3;` | `level`을 3칸 시프트한 8 | `(cout << level) << 3;` | `13` |
| `cout << hp ? 1 : 2;` | `hp`가 0이므로 2 | `(cout << hp) ? 1 : 2;` | `0` |

- 첫째 줄은 `a`만 출력하고, 그 뒤의 `&& b`는 계산만 되고 버려집니다.
- 둘째 줄은 `<<`가 두 번 다 출력으로 해석되어 1과 3이 붙어서 `13`이 됩니다.
- 셋째 줄은 `hp`만 출력하고, `? :`가 고른 값은 버려집니다.

**괄호로 고치기**

`<<`보다 우선순위가 낮은 연산자가 들어간 식과 시프트 식은 괄호로 감쌉니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a = 7;
    int b = 0;
    int level = 1;
    int hp = 0;
    int flags = 5;

    cout << (a > b) << endl;
    cout << (flags & 1) << endl;
    cout << (a && b) << endl;
    cout << (level << 3) << endl;
    cout << (hp ? 1 : 2) << endl;
    return 0;
}
```

**실행 결과**

```text
1
1
0
8
2
```

괄호 안이 먼저 계산되어 값 하나가 되고, 그 값이 `cout`으로 들어갑니다.

| 괄호 없이 되는 것 | 괄호가 필요한 것 |
|---|---|
| 산술 `+` `-` `*` `/` `%` | 비교 `<` `>` `<=` `>=` `==` `!=` |
| 증감 `++` `--` | 논리 `&&` `\|\|` |
| 부호 `-a`, 논리 부정 `!a`, 비트 부정 `~a` | 비트 `&` `\|` `^` |
| 함수 호출, `sizeof` | 시프트 `<<` `>>` |
| | 조건 `? :` |

외우기 어렵다면 "산술 계산이 아니면 괄호로 감싼다"로 기억하면 충분합니다. 필요 없는 괄호는 결과를 바꾸지 않습니다.

### 03-5 문자 계산과 출력

C에서 문자는 정수 코드였고, 같은 값을 `%c`로 찍으면 문자, `%d`로 찍으면 숫자가 나왔습니다.

```c
#include <stdio.h>

int main(void)
{
    char c = 'A';

    printf("%c\n", c + 1);
    printf("%d\n", c + 1);
    return 0;
}
```

**실행 결과**

```text
B
66
```

C++의 `cout`에는 형식 지정자가 없습니다. 무엇으로 출력할지는 식의 타입이 정합니다. `char`이면 문자로, `int`이면 숫자로 나옵니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char c = 'A';

    cout << c << endl;
    cout << c + 1 << endl;
    cout << sizeof(c) << endl;
    cout << sizeof(c + 1) << endl;
    return 0;
}
```

**실행 결과**

```text
A
66
1
4
```

- `c`는 `char`이므로 문자 `A`가 출력됩니다.
- `c + 1`은 `B`가 아니라 `66`으로 출력됩니다. `char`를 계산에 쓰면 먼저 `int`로 바뀌고, `int + int`의 결과는 `int`이기 때문입니다.
- `sizeof(c + 1)`이 4인 것이 그 증거입니다.

**문자로 출력하기**

계산 결과를 문자로 출력하려면 결과의 타입을 `char`로 바꿉니다. `static_cast<char>(식)`은 괄호 안의 값을 `char` 타입으로 바꾸라는 뜻입니다. `static_cast`의 자세한 규칙은 03-8에서 다룹니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char c = 'A';

    cout << static_cast<char>(c + 1) << endl;
    cout << static_cast<int>(c) << endl;

    char next = c + 1;
    cout << next << endl;

    c++;
    cout << c << endl;
    return 0;
}
```

**실행 결과**

```text
B
65
B
B
```

- `static_cast<char>(c + 1)`은 66을 `char`로 바꾸므로 문자 `B`가 출력됩니다.
- 반대로 문자의 코드를 보고 싶으면 `static_cast<int>(c)`로 `int`로 바꿉니다. `A`의 코드 65가 출력됩니다.
- `char next = c + 1;`처럼 `char` 변수에 담아도 됩니다. 변수의 타입이 `char`이므로 문자로 출력됩니다.
- `c++`은 `c` 자신을 바꾸는 연산이라 `c`는 여전히 `char`입니다.

| 하고 싶은 일 | C | C++ |
|---|---|---|
| 문자로 출력 | `printf("%c", c + 1);` | `cout << static_cast<char>(c + 1);` |
| 코드로 출력 | `printf("%d", c);` | `cout << static_cast<int>(c);` |
| 정하는 것 | 형식 지정자 | 식의 타입 |

반복문과 함께 쓰면 문자를 차례로 만들 수 있습니다. 던전의 방 이름을 A부터 E까지 붙이는 예입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    for (int i = 0; i < 5; i++)
    {
        cout << "Room " << static_cast<char>('A' + i) << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Room A
Room B
Room C
Room D
Room E
```

`'A' + i`는 `int`이므로 `static_cast<char>`가 없으면 `Room 65`, `Room 66`처럼 출력됩니다.

### 03-6 암시적 변환

타입이 다른 값끼리 계산하거나, 한 타입의 값을 다른 타입의 변수에 넣으면 컴파일러가 알아서 타입을 맞춥니다. 코드에 아무것도 적지 않아도 일어나는 이 변환을 **암시적 변환**이라고 합니다. C에도 있던 규칙이고, C++에서도 그대로입니다.

**계산할 때: 큰 쪽으로 맞춘다**

두 값의 타입이 다르면 표현 범위가 더 넓은 타입으로 맞춘 뒤 계산합니다.

```text
bool, char, short → int → long long → float → double
                                        넓은 쪽으로 →
```

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;
    double rate = 1.5;

    cout << attack * rate << endl;
    cout << sizeof(attack * rate) << endl;
    cout << sizeof(attack + 10LL) << endl;
    cout << sizeof('A' + 1) << endl;
    return 0;
}
```

**실행 결과**

```text
22.5
8
8
4
```

| 식 | 피연산자 타입 | 결과 타입 | 크기 |
|---|---|---|---|
| `attack * rate` | `int`, `double` | `double` | 8 |
| `attack + 10LL` | `int`, `long long` | `long long` | 8 |
| `'A' + 1` | `char`, `int` | `int` | 4 |

`attack * rate`에서 15가 15.0으로 바뀐 뒤 15.0 × 1.5 = 22.5가 계산됩니다. 넓은 쪽으로 가는 변환은 값을 잃지 않습니다.

**저장할 때: 변수의 타입으로 맞춘다**

계산 결과를 변수에 넣을 때는 변수의 타입으로 바뀝니다. 변수 쪽이 좁으면 값의 일부가 사라집니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;
    int damage = attack * 1.5;

    cout << damage << endl;
    return 0;
}
```

**컴파일 경고**

```text
warning C4244: '초기화 중': 'double'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

![오류 목록 창에 경고 C4244가 표시된 화면](./img/03-conv-01-c4244.png)

**실행 결과**

```text
22
```

- `attack * 1.5`는 `double` 값 22.5입니다. 이것을 `int` 변수에 넣으면 소수 부분이 버려져 22가 됩니다.
- 프로그램은 만들어지고 실행도 됩니다. 컴파일러는 값이 사라질 수 있는 자리를 경고 C4244로 알려 줄 뿐입니다.

경고는 Visual Studio 아래쪽의 「출력」 창과 「오류 목록」 창에 나옵니다. 메시지는 세 부분으로 읽습니다.

```text
warning C4244: '초기화 중': 'double'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
        │        │          └─ 무엇이 무엇으로 바뀌는지
        │        └──────────── 어디에서: 변수를 초기화하는 자리
        └───────────────────── 경고 번호
```

「오류 목록」 창에서 경고 줄을 두 번 누르면 그 줄로 커서가 이동합니다.

소수 부분만 사라지는 것이 아닙니다. 큰 정수 타입에서 작은 정수 타입으로 갈 때도 같은 경고가 나옵니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    long long gold = 5'000'000'000;
    int wallet = gold;

    cout << wallet << endl;
    return 0;
}
```

**컴파일 경고**

```text
warning C4244: '초기화 중': '__int64'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

**실행 결과**

```text
705032704
```

- `__int64`는 Visual Studio가 `long long`을 부르는 다른 이름입니다.
- 50억은 `int`의 최댓값 2,147,483,647을 넘습니다. 8바이트 가운데 아래쪽 4바이트만 `wallet`에 들어가서 전혀 다른 수 705,032,704가 되었습니다.

경고 C4244가 나오면 두 가지 중 하나입니다.

| 상황 | 할 일 |
|---|---|
| 값이 사라지면 안 된다 | 받는 변수의 타입을 넓힌다: `double damage`, `long long wallet` |
| 버리는 것이 의도다 | 03-8의 `static_cast`로 의도를 적는다 |

**`unsigned`가 섞일 때**

`int`와 `unsigned int`를 함께 계산하면 `int` 쪽이 `unsigned int`로 바뀝니다. 음수는 `unsigned`로 표현할 수 없으므로 아주 큰 양수가 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    unsigned int coin = 3;
    int cost = 5;
    int debt = -1;

    cout << coin - cost << endl;
    cout << (debt < coin) << endl;
    return 0;
}
```

**컴파일 경고**

```text
warning C4018: '<': signed 또는 unsigned가 일치하지 않습니다.
```

**실행 결과**

```text
4294967294
0
```

- `coin - cost`는 3 - 5이지만 결과 타입이 `unsigned int`라서 -2가 아니라 4,294,967,294가 됩니다.
- `debt < coin`은 -1 < 3이라 참일 것 같지만 `0`이 나옵니다. -1이 `unsigned int`로 바뀌면 4,294,967,295가 되고, 이 값은 3보다 큽니다.
- 비교에는 경고 C4018이 나오지만 `coin - cost`에는 경고조차 없습니다.

음수가 될 수 있는 값은 `int`로 선언하고, `unsigned`와 섞어 계산하지 않는 것이 가장 안전합니다.

암시적 변환은 편리하지만 조용히 일어납니다. 경고는 컴파일러가 "여기서 값이 달라질 수 있다"고 알려 주는 유일한 신호이므로, 경고를 남겨 둔 채 넘어가지 않습니다.

### 03-7 C 스타일 캐스트의 문제

C에서는 타입을 직접 바꿀 때 값 앞에 `(타입)`을 붙였습니다. `(double)a / b`가 대표적입니다. 이 문법은 C++에서도 동작하지만, 세 가지 전혀 다른 일을 똑같은 모양으로 해 버린다는 문제가 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    double rate = 3.5;
    const char* constText = "Arin";

    int a = (int)rate;
    int* p = (int*)&rate;
    char* t = (char*)constText;

    cout << a << endl;
    cout << *p << endl;
    cout << t << endl;
    return 0;
}
```

**실행 결과**

```text
3
0
Arin
```

세 줄 모두 오류도 경고도 없이 컴파일됩니다. 하지만 하는 일은 서로 다릅니다.

| 코드 | 실제로 하는 일 | 위험 |
|---|---|---|
| `(int)rate` | 실수 3.5를 정수 3으로 바꿈 | 없음. 의도한 변환 |
| `(int*)&rate` | `double`이 있는 주소를 `int`가 있는 주소인 것처럼 다룸 | `*p`가 엉뚱한 값 |
| `(char*)constText` | `const`를 떼어 냄 | 바꾸면 안 되는 곳에 쓸 수 있게 됨 |

- 첫째 줄은 값을 바꾸는 정상적인 변환입니다.
- 둘째 줄의 `p`는 `double` 변수 `rate`를 가리키지만 타입은 `int*`입니다. `*p`는 `rate`의 8바이트 가운데 앞의 4바이트만 `int`로 읽습니다. 3.5와 아무 관계없는 `0`이 출력되었습니다.
- 셋째 줄은 `const char*`에서 `const`를 없앴습니다. 출력만 하면 문제가 드러나지 않지만, 이제 `t[0] = 'B';` 같은 문장이 컴파일됩니다. 문자열 리터럴은 바꿀 수 없는 영역에 있어서, 이 문장을 실행하면 프로그램이 그 자리에서 비정상 종료됩니다.

```text
(int*)&rate

rate (double, 8바이트)
┌────┬────┬────┬────┬────┬────┬────┬────┐
│ 00 │ 00 │ 00 │ 00 │ 00 │ 00 │ 0C │ 40 │   전체를 double로 읽으면 3.5
└────┴────┴────┴────┴────┴────┴────┴────┘
└──── *p가 읽는 4바이트 ────┘                int로 읽으면 0
```

C 스타일 캐스트의 문제를 정리하면 다음과 같습니다.

- 같은 모양 `(타입)값`이 숫자 변환, 포인터 재해석, `const` 제거를 모두 해 줍니다. 코드를 읽는 사람은 어떤 일이 일어나는지 타입을 하나하나 따져 봐야 압니다.
- 실수로 위험한 변환을 적어도 컴파일러가 막지 않습니다. `(int)rate`를 쓰려다 `(int*)&rate`를 써도 조용히 통과합니다.
- 찾기 어렵습니다. 괄호와 타입 이름은 코드 어디에나 있어서, `Ctrl + F`로 캐스트만 골라 찾을 수 없습니다.

C++은 이 세 가지 일을 서로 다른 이름의 캐스트로 나누었습니다.

| 하는 일 | C++ 캐스트 | 절 |
|---|---|---|
| 숫자 타입끼리 값 바꾸기 | `static_cast` | 03-8 |
| `const` 떼어 내기 | `const_cast` | 03-10 |
| 메모리를 다른 타입으로 다시 해석하기 | `reinterpret_cast` | 03-10 |

### 03-8 `static_cast`

코드에 직접 적어서 타입을 바꾸는 것을 **명시적 변환**이라고 하고, C++에서 명시적 변환에 쓰는 `static_cast` 같은 연산자를 **캐스트 연산자**라고 합니다. `static_cast`는 그 가운데 가장 자주 쓰는 것으로, 숫자 타입끼리 값을 바꿉니다.

```text
static_cast<int>(attack * 1.5)
     │       │        └─ 바꿀 값
     │       └────────── 바꾼 뒤의 타입
     └────────────────── 캐스트 연산자 이름
```

`<` `>` 사이에 원하는 타입을, `(` `)` 사이에 바꿀 값을 적습니다. 03-6에서 경고가 났던 코드를 고쳐 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;
    int damage = static_cast<int>(attack * 1.5);

    cout << damage << endl;
    return 0;
}
```

**실행 결과**

```text
22
```

- 결과는 22로 같지만 경고 C4244가 사라졌습니다.
- `static_cast<int>`는 컴파일러와 코드를 읽는 사람 모두에게 "소수 부분을 버리는 것은 의도한 일"이라고 알립니다.

**`static_cast`가 하는 변환**

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;

    cout << static_cast<int>(2.7) << endl;
    cout << static_cast<int>(-2.7) << endl;
    cout << static_cast<double>(attack) / 2 << endl;
    cout << static_cast<char>(65) << endl;
    cout << static_cast<int>('A') << endl;
    return 0;
}
```

**실행 결과**

```text
2
-2
7.5
A
65
```

| 변환 | 예 | 결과 |
|---|---|---|
| 실수 → 정수 | `static_cast<int>(2.7)` | 2 |
| 음의 실수 → 정수 | `static_cast<int>(-2.7)` | -2 |
| 정수 → 실수 | `static_cast<double>(attack) / 2` | 7.5 |
| 정수 → 문자 | `static_cast<char>(65)` | `A` |
| 문자 → 정수 | `static_cast<int>('A')` | 65 |

- 실수를 정수로 바꾸면 반올림이 아니라 소수 부분을 버립니다. -2.7도 -3이 아니라 -2가 됩니다. 0에 가까운 쪽으로 잘립니다.
- `static_cast<double>(attack)`은 15를 15.0으로 바꿉니다. 그래서 `/ 2`가 실수 나눗셈이 되어 7.5가 나옵니다.

`static_cast`는 값을 바꿀 뿐 원래 변수를 바꾸지 않습니다. `static_cast<double>(attack)`을 써도 `attack`은 여전히 `int` 변수 15입니다.

**`static_cast`는 위험한 변환을 거절한다**

03-7에서 C 스타일 캐스트가 통과시킨 위험한 두 줄을 `static_cast`로 적어 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    double rate = 3.5;
    int* p = static_cast<int*>(&rate);

    cout << *p << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C2440: 'static_cast': 'double *'에서 'int *'(으)로 변환할 수 없습니다.
```

```cpp
#include <iostream>
using namespace std;

int main()
{
    const char* constText = "Arin";
    char* t = static_cast<char*>(constText);

    cout << t << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C2440: 'static_cast': 'const char *'에서 'char *'(으)로 변환할 수 없습니다.
```

`double`을 가리키는 포인터를 `int`를 가리키는 포인터로 바꾸는 것도, `const`를 떼어 내는 것도 `static_cast`는 해 주지 않습니다. 실수로 적은 위험한 변환이 실행 중의 이상한 값이 아니라 컴파일 오류로 드러납니다.

| | C 스타일 캐스트 | `static_cast` |
|---|---|---|
| 모양 | `(int)x` | `static_cast<int>(x)` |
| 숫자 ↔ 숫자 | 됨 | 됨 |
| 관계없는 포인터끼리 | 됨 | 컴파일 오류 |
| `const` 제거 | 됨 | 컴파일 오류 |
| 코드에서 찾기 | 어려움 | `static_cast`로 검색 |

이 과정의 C++ 코드는 C 스타일 캐스트를 쓰지 않고 `static_cast`를 씁니다.

### 03-9 정수 나눗셈과 캐스트 위치

정수끼리 나누면 몫만 남는 규칙은 C와 같습니다. 실수 결과가 필요하면 나누기 전에 한쪽을 실수로 바꿉니다. 이때 `static_cast`를 어디에 두느냐에 따라 결과가 달라집니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << 7 / 2 << endl;
    cout << static_cast<double>(7) / 2 << endl;
    cout << static_cast<double>(7 / 2) << endl;
    return 0;
}
```

**실행 결과**

```text
3
3.5
3
```

| 식 | 계산 순서 | 결과 |
|---|---|---|
| `7 / 2` | 정수 나눗셈 | 3 |
| `static_cast<double>(7) / 2` | 7을 7.0으로 바꾼 뒤 7.0 / 2 | 3.5 |
| `static_cast<double>(7 / 2)` | 7 / 2 = 3을 먼저 계산한 뒤 3.0으로 바꿈 | 3 |

셋째 줄은 캐스트를 썼지만 이미 소수 부분이 버려진 3을 실수로 바꾼 것이라 소용이 없습니다. 캐스트의 괄호는 나눗셈 전체가 아니라 나누어지는 값 하나만 감싸야 합니다.

**평균 구하기**

세 번의 전투 점수 80, 75, 90의 평균을 구합니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int score1 = 80;
    int score2 = 75;
    int score3 = 90;
    int sum = score1 + score2 + score3;

    cout << sum / 3 << endl;
    cout << static_cast<double>(sum) / 3 << endl;
    cout << sum / 3.0 << endl;
    cout << fixed << setprecision(2) << static_cast<double>(sum) / 3 << endl;
    return 0;
}
```

**실행 결과**

```text
81
81.6667
81.6667
81.67
```

- `sum / 3`은 245 / 3의 몫 81입니다.
- 합을 `double`로 바꾸거나 나누는 수를 `3.0`으로 적으면 실수 나눗셈이 됩니다. 나누는 수가 변수라서 `.0`을 붙일 수 없을 때는 `static_cast`를 씁니다.
- `fixed`와 `setprecision(2)`로 소수 둘째 자리까지 맞춰 출력했습니다.

**HP 백분율**

HP 45, 최대 HP 120일 때 남은 HP가 몇 퍼센트인지 구합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 45;
    int maxHp = 120;

    cout << hp / maxHp * 100 << endl;
    cout << hp * 100 / maxHp << endl;
    cout << static_cast<double>(hp) / maxHp * 100 << endl;
    return 0;
}
```

**실행 결과**

```text
0
37
37.5
```

| 식 | 계산 과정 | 결과 |
|---|---|---|
| `hp / maxHp * 100` | 45 / 120 = 0, 0 × 100 | 0 |
| `hp * 100 / maxHp` | 45 × 100 = 4500, 4500 / 120 | 37 |
| `static_cast<double>(hp) / maxHp * 100` | 45.0 / 120 = 0.375, 0.375 × 100 | 37.5 |

- 첫째 식은 나눗셈을 먼저 해서 0이 되어 버립니다. HP가 가득 찬 경우가 아니면 언제나 0이 나옵니다.
- 정수 퍼센트만 필요하면 둘째 식처럼 곱셈을 먼저 합니다.
- 소수까지 필요하면 셋째 식처럼 나누기 전에 `double`로 바꿉니다.

### 03-10 `const_cast`와 `reinterpret_cast`

03-7의 나머지 두 가지 일에는 각각 전용 캐스트가 있습니다. 둘 다 위험한 변환이라서 일부러 길고 눈에 띄는 이름이 붙어 있습니다.

**`const_cast`: `const`를 떼어 낸다**

`const_cast`는 포인터에서 `const`를 떼어 냅니다. 쓸 일이 생기는 곳은 거의 한 가지입니다. 값을 바꾸지 않는데도 매개변수를 `const` 없이 `char*`로 선언해 둔 오래된 함수에 `const char*`를 넘겨야 할 때입니다.

```cpp
#include <iostream>
using namespace std;

void PrintBanner(char* text)
{
    cout << "== " << text << " ==" << endl;
}

int main()
{
    const char* title = "STAGE 1";

    PrintBanner(title);
    return 0;
}
```

**컴파일 오류**

```text
error C2664: 'void PrintBanner(char *)': 인수 1을(를) 'const char *'에서 'char *'(으)로 변환할 수 없습니다.
```

`PrintBanner`는 문자열을 출력만 하지만 매개변수가 `char*`입니다. `const char*`를 `char*`로 넘기면 함수가 내용을 바꿀 수도 있으므로 컴파일러가 막습니다. 함수를 고칠 수 없는 상황이라면 `const_cast`로 `const`를 떼어 넘깁니다.

```cpp
#include <iostream>
using namespace std;

void PrintBanner(char* text)
{
    cout << "== " << text << " ==" << endl;
}

int main()
{
    const char* title = "STAGE 1";

    PrintBanner(const_cast<char*>(title));
    return 0;
}
```

**실행 결과**

```text
== STAGE 1 ==
```

- `const_cast<char*>(title)`은 "`const`를 떼는 것을 알고 한다"는 표시입니다.
- `const`를 뗐다고 해서 원래 바꿀 수 없던 것이 바꿀 수 있게 되지는 않습니다. `PrintBanner`가 `text[0] = 's';`처럼 내용을 바꾸면 03-7에서처럼 프로그램이 비정상 종료될 수 있습니다. 함수가 값을 바꾸지 않는다는 것을 확인한 경우에만 씁니다.
- 함수를 고칠 수 있다면 매개변수를 `const char* text`로 바꾸는 것이 올바른 해결입니다. 그러면 캐스트가 필요 없습니다.

**`reinterpret_cast`: 메모리를 다른 타입으로 다시 읽는다**

`reinterpret_cast`는 값을 바꾸지 않고, 같은 메모리를 다른 타입인 것처럼 다루게 합니다. `int` 변수의 4바이트를 1바이트씩 들여다보는 예입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int n = 0x12345678;
    unsigned char* p = reinterpret_cast<unsigned char*>(&n);

    cout << hex;
    for (int i = 0; i < 4; i++)
    {
        cout << static_cast<int>(p[i]) << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
78 56 34 12 
```

```text
n = 0x12345678

주소      p[0]   p[1]   p[2]   p[3]
        ┌──────┬──────┬──────┬──────┐
        │  78  │  56  │  34  │  12  │
        └──────┴──────┴──────┴──────┘
          낮은 주소 ──────────▶ 높은 주소
```

- `&n`의 타입은 `int*`입니다. `reinterpret_cast<unsigned char*>`는 주소는 그대로 두고 "이 주소에 `unsigned char`가 있다"고 보게 합니다.
- `p[0]`부터 `p[3]`까지가 `n`의 4바이트입니다. 낮은 자리 바이트 `78`이 가장 앞 주소에 저장되어 있습니다.
- `p[i]`는 `unsigned char`라서 그대로 출력하면 문자로 나옵니다. 03-5와 같은 이유로 `static_cast<int>`를 붙여 숫자로 출력했습니다.

`reinterpret_cast`는 컴파일러의 타입 검사를 끄는 것과 같습니다. 03-7의 `(int*)&rate`도 `reinterpret_cast<int*>(&rate)`로 적으면 컴파일되고, 똑같이 엉뚱한 값을 읽습니다. 달라지는 것은 위험한 변환이 코드에서 눈에 띈다는 점입니다.

**네 가지 캐스트**

| 캐스트 | 하는 일 | 쓰는 때 |
|---|---|---|
| `static_cast` | 숫자 타입끼리 값을 바꿈 | 평소에 쓰는 캐스트 |
| `const_cast` | `const`를 떼어 냄 | 값을 바꾸지 않는 오래된 함수에 넘길 때 |
| `reinterpret_cast` | 메모리를 다른 타입으로 다시 읽음 | 바이트 단위로 다뤄야 할 때 |
| `dynamic_cast` | 클래스 사이의 변환을 실행 중에 검사 | Chapter 14 |

캐스트가 필요하면 먼저 `static_cast`를 씁니다. `static_cast`가 오류를 낸다면 대부분 변환 자체가 잘못된 것입니다. `const_cast`와 `reinterpret_cast`는 본문에서 쓰라고 한 곳에서만 씁니다. `reinterpret_cast`는 Chapter 12에서 파일에 바이트를 그대로 쓸 때 다시 나옵니다. `dynamic_cast`는 Chapter 14에서 다룹니다.

### 03-11 `void*`는 자동으로 바뀌지 않는다

C에서 `malloc`은 `void *`를 돌려주고, 이 값은 캐스트 없이 어떤 포인터 변수에도 넣을 수 있었습니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int *p = malloc(sizeof(int));

    if (p == NULL)
    {
        return 1;
    }

    *p = 100;
    printf("%d\n", *p);
    free(p);
    return 0;
}
```

**실행 결과**

```text
100
```

같은 코드를 C++로 옮기면 컴파일되지 않습니다.

```cpp
#include <iostream>
#include <cstdlib>
using namespace std;

int main()
{
    int* p = malloc(sizeof(int));

    if (p == NULL)
    {
        return 1;
    }

    *p = 100;
    cout << *p << endl;
    free(p);
    return 0;
}
```

**컴파일 오류**

```text
error C2440: '초기화 중': 'void *'에서 'int *'(으)로 변환할 수 없습니다.
```

`void*`는 "무엇이 들어 있는지 모르는 주소"입니다. 이것을 `int*`에 넣는다는 것은 "거기에 `int`가 있다"고 단정하는 일이고, 03-7의 포인터 재해석과 같은 종류의 위험이 있습니다. C는 이 변환을 조용히 해 주었지만 C++은 암시적 변환으로 해 주지 않습니다. 프로그래머가 `static_cast`로 직접 적어야 합니다.

```cpp
#include <iostream>
#include <cstdlib>
using namespace std;

int main()
{
    int* p = static_cast<int*>(malloc(sizeof(int)));

    if (p == NULL)
    {
        return 1;
    }

    *p = 100;
    cout << *p << endl;
    free(p);
    return 0;
}
```

**실행 결과**

```text
100
```

반대 방향은 여전히 캐스트 없이 됩니다. 어떤 포인터든 `void*`에 넣는 것은 정보를 버릴 뿐 위험한 단정이 아니기 때문입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 120;

    void* box = &hp;
    int* p = static_cast<int*>(box);

    cout << *p << endl;
    return 0;
}
```

**실행 결과**

```text
120
```

| 방향 | C | C++ |
|---|---|---|
| `int*` → `void*` | 캐스트 없이 됨 | 캐스트 없이 됨 |
| `void*` → `int*` | 캐스트 없이 됨 | `static_cast<int*>` 필요 |

`void*`를 원래 타입의 포인터로 되돌리는 것은 `static_cast`가 허용하는 변환입니다. 원래 타입이 무엇이었는지는 프로그래머가 책임집니다.

C++에는 `malloc`을 대신하는 `new`가 있어서 이 캐스트를 쓸 일 자체가 줄어듭니다. `malloc` 대신 쓰는 `new`는 Chapter 10에서 다룹니다.

### 03-12 `<cmath>` 수학 함수

C의 `<math.h>`에 있던 수학 함수는 C++에서 `<cmath>` 헤더로 씁니다.

| 함수 | 뜻 | 예 | 결과 |
|---|---|---|---|
| `sqrt(x)` | 제곱근 | `sqrt(16.0)` | 4 |
| `pow(x, y)` | x의 y제곱 | `pow(2, 10)` | 1024 |
| `abs(x)` | 절댓값 | `abs(-7)` | 7 |
| `floor(x)` | 내림 | `floor(3.7)` | 3 |
| `ceil(x)` | 올림 | `ceil(3.2)` | 4 |
| `round(x)` | 반올림 | `round(3.5)` | 4 |

**`sqrt`와 `pow`**

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    cout << sqrt(16.0) << endl;
    cout << sqrt(2.0) << endl;
    cout << pow(2, 10) << endl;
    cout << pow(1.5, 2) << endl;
    return 0;
}
```

**실행 결과**

```text
4
1.41421
1024
2.25
```

- `sqrt(16.0)`은 제곱해서 16이 되는 수 4입니다. `sqrt(2.0)`처럼 딱 떨어지지 않으면 실수로 나옵니다.
- `pow(2, 10)`은 2를 10번 곱한 1024이고, `pow(1.5, 2)`는 1.5 × 1.5 = 2.25입니다. C에는 거듭제곱 연산자가 없었고 C++에도 없습니다. `^`는 비트 XOR입니다.

**`abs`**

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    int playerLevel = 12;
    int monsterLevel = 17;

    cout << abs(-7) << endl;
    cout << abs(-2.5) << endl;
    cout << "레벨 차이: " << abs(playerLevel - monsterLevel) << endl;
    return 0;
}
```

**실행 결과**

```text
7
2.5
레벨 차이: 5
```

- `abs`는 부호를 떼어 낸 값을 돌려줍니다. 정수를 넣으면 정수가, 실수를 넣으면 실수가 나옵니다.
- 두 값의 차이가 얼마인지만 필요하고 어느 쪽이 큰지는 상관없을 때 `abs(a - b)`를 씁니다.

**`floor`, `ceil`, `round`**

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    cout << floor(3.7) << " " << ceil(3.7) << " " << round(3.7) << endl;
    cout << floor(3.2) << " " << ceil(3.2) << " " << round(3.2) << endl;
    cout << floor(3.5) << " " << ceil(3.5) << " " << round(3.5) << endl;
    cout << floor(-3.7) << " " << ceil(-3.7) << " " << round(-3.7) << endl;
    cout << static_cast<int>(-3.7) << endl;
    return 0;
}
```

**실행 결과**

```text
3 4 4
3 4 3
3 4 4
-4 -3 -4
-3
```

| 값 | `floor` | `ceil` | `round` | `static_cast<int>` |
|---|---|---|---|---|
| 3.7 | 3 | 4 | 4 | 3 |
| 3.2 | 3 | 4 | 3 | 3 |
| 3.5 | 3 | 4 | 4 | 3 |
| -3.7 | -4 | -3 | -4 | -3 |

- `floor`는 그 값보다 크지 않은 가장 큰 정수, `ceil`은 그 값보다 작지 않은 가장 작은 정수, `round`는 가장 가까운 정수입니다.
- 음수에서 `floor(-3.7)`은 -4이고 `static_cast<int>(-3.7)`은 -3입니다. `floor`는 언제나 아래쪽으로, `static_cast<int>`는 0 쪽으로 갑니다.

**결과는 `double`이다**

이 함수들은 정수처럼 보이는 값을 돌려줘도 타입은 `double`입니다.

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    int need = pow(2, 10);

    cout << need << endl;
    cout << pow(10, 7) << endl;
    cout << static_cast<int>(pow(10, 7)) << endl;
    cout << sizeof(pow(2, 10)) << endl;
    return 0;
}
```

**컴파일 경고**

```text
warning C4244: '초기화 중': 'double'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

**실행 결과**

```text
1024
1e+07
10000000
8
```

- `int need = pow(2, 10);`은 `double`을 `int`에 넣으므로 경고 C4244가 나옵니다. `static_cast<int>(pow(2, 10))`으로 적으면 경고가 없습니다.
- `pow(10, 7)`을 그대로 출력하면 `10000000`이 아니라 `1e+07`이 나옵니다. `cout`은 `double`을 유효 숫자 6자리까지만 보여 주고, 넘치면 지수 표기로 바꾸기 때문입니다. `1e+07`은 1 × 10⁷이라는 뜻입니다.
- 정수로 출력하려면 `static_cast<int>`로 바꿉니다.

**두 위치 사이의 거리**

맵에서 두 위치 (x1, y1), (x2, y2) 사이의 거리는 가로 차이와 세로 차이를 각각 제곱해 더한 값의 제곱근입니다.

```text
        (x2, y2)
           ●
          /│
   거리  / │ dy = y2 - y1
        /  │
       ●───┘
(x1, y1)  dx = x2 - x1

거리 = sqrt(dx * dx + dy * dy)
```

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    int playerX = 1;
    int playerY = 2;
    int slimeX = 4;
    int slimeY = 6;

    int dx = slimeX - playerX;
    int dy = slimeY - playerY;
    double distance = sqrt(dx * dx + dy * dy);

    cout << "dx: " << dx << ", dy: " << dy << endl;
    cout << "거리: " << distance << endl;
    return 0;
}
```

**실행 결과**

```text
dx: 3, dy: 4
거리: 5
```

- 3 × 3 + 4 × 4 = 25이고 `sqrt(25)`는 5입니다.
- `sqrt`의 결과는 `double`이므로 `distance`도 `double`로 선언했습니다.
- 제곱은 `pow(dx, 2)`로도 쓸 수 있지만 `dx * dx`가 더 간단하고 정수 계산으로 끝납니다.

### 03-13 `min`과 `max`

두 값 가운데 작은 값과 큰 값을 고르는 함수 `min`, `max`는 `<algorithm>` 헤더에 있습니다.

```cpp
#include <iostream>
#include <algorithm>
using namespace std;

int main()
{
    cout << max(3, 7) << endl;
    cout << min(3, 7) << endl;
    cout << max(2.5, 1.5) << endl;
    cout << min('a', 'b') << endl;
    return 0;
}
```

**실행 결과**

```text
7
3
2.5
a
```

`int`, `double`, `char` 어느 타입이든 같은 이름으로 씁니다. 결과의 타입은 넣은 값의 타입과 같습니다.

**범위를 벗어나지 않게 하기**

게임 수치에는 넘으면 안 되는 한계가 있습니다. HP는 0보다 작아질 수 없고 최대 HP보다 커질 수 없습니다. C에서는 `if`로 고쳤습니다.

```c
hp = hp - damage;
if (hp < 0)
{
    hp = 0;
}
```

`max`를 쓰면 한 줄입니다.

```cpp
#include <iostream>
#include <algorithm>
using namespace std;

int main()
{
    int hp = 20;
    int maxHp = 120;
    int damage = 35;
    int heal = 30;

    cout << "그냥 뺀 값: " << hp - damage << endl;

    hp = max(0, hp - damage);
    cout << "피해를 받은 뒤 HP: " << hp << endl;

    hp = 100;
    cout << "그냥 더한 값: " << hp + heal << endl;

    hp = min(hp + heal, maxHp);
    cout << "회복한 뒤 HP: " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
그냥 뺀 값: -15
피해를 받은 뒤 HP: 0
그냥 더한 값: 130
회복한 뒤 HP: 120
```

- `max(0, hp - damage)`는 0과 -15 가운데 큰 값 0을 고릅니다. 결과가 0보다 작으면 0으로 바뀌는 셈입니다.
- `min(hp + heal, maxHp)`는 130과 120 가운데 작은 값 120을 고릅니다. 결과가 최대 HP보다 크면 최대 HP로 바뀝니다.

이름과 하는 일이 반대로 느껴질 수 있습니다. 아래쪽 한계를 지키려면 `max`, 위쪽 한계를 지키려면 `min`입니다.

| 하고 싶은 일 | 코드 |
|---|---|
| 0 아래로 내려가지 않게 | `max(0, value)` |
| 100 위로 올라가지 않게 | `min(value, 100)` |
| 0 이상 100 이하로 | `min(max(value, 0), 100)` |

**두 인수의 타입은 같아야 한다**

```cpp
#include <iostream>
#include <algorithm>
using namespace std;

int main()
{
    cout << max(1, 2.5) << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C2672: 'std::max': 일치하는 오버로드된 함수가 없습니다.
```

`max`는 두 인수의 타입이 같아야 합니다. 1은 `int`이고 2.5는 `double`이라서, 컴파일러는 결과를 어느 타입으로 해야 할지 정하지 못하고 "맞는 `max`가 없다"고 알립니다. 산술 연산자와 달리 암시적 변환으로 맞춰 주지 않습니다. 프로그래머가 한쪽을 다른 쪽 타입으로 맞춰서 넘겨야 합니다.

```cpp
#include <iostream>
#include <algorithm>
using namespace std;

int main()
{
    int level = 1;

    cout << max(1.0, 2.5) << endl;
    cout << max(static_cast<double>(level), 2.5) << endl;
    cout << max(level, static_cast<int>(2.5)) << endl;
    return 0;
}
```

**실행 결과**

```text
2.5
2.5
2
```

- 숫자를 직접 적을 때는 `1.0`처럼 타입에 맞는 모양으로 적습니다.
- 변수일 때는 `static_cast`로 한쪽을 바꿉니다. 어느 쪽으로 맞추느냐에 따라 결과가 2.5 또는 2로 달라지므로, 필요한 결과의 타입에 맞춥니다.

### 03-14 종합: 전투 수치 계산기

공격력, 방어력, 레벨을 입력받아 전투에 쓰는 수치를 계산합니다.

| 수치 | 규칙 |
|---|---|
| 기본 피해 | 공격력 - 방어력 / 2, 최소 1 |
| 치명타 피해 | 기본 피해의 1.5배, 소수 버림 |
| 명중률 | 70 + 레벨 × 1.5, 최대 95, 소수 한 자리 출력 |
| Orc의 HP | 80에서 시작, 0 아래로 내려가지 않음 |
| 필요한 공격 횟수 | 80 / 기본 피해를 올림 |
| Arin의 회복 | HP 100에 Potion 30, 최대 HP 120을 넘지 않음 |

```cpp
#include <iostream>
#include <iomanip>
#include <algorithm>
#include <cmath>
using namespace std;

int main()
{
    const int OrcMaxHp = 80;
    const int ArinMaxHp = 120;
    const int PotionHeal = 30;
    const double CritRate = 1.5;
    const double MaxHitRate = 95.0;

    int attack = 0;
    int defense = 0;
    int level = 0;

    cout << "공격력 방어력 레벨: ";
    cin >> attack >> defense >> level;

    // 피해량: 최소 1, 치명타는 1.5배에서 소수 버림
    int baseDamage = max(1, attack - defense / 2);
    int critDamage = static_cast<int>(baseDamage * CritRate);

    // 명중률: 레벨마다 1.5씩 오르고 95를 넘지 않음
    double hitRate = min(MaxHitRate, 70 + level * 1.5);

    // Orc의 HP: 일반 공격 한 번, 치명타 두 번
    int orcHp = OrcMaxHp;
    orcHp = max(0, orcHp - baseDamage);
    int afterNormal = orcHp;
    orcHp = max(0, orcHp - critDamage);
    int afterFirstCrit = orcHp;
    orcHp = max(0, orcHp - critDamage);
    int afterSecondCrit = orcHp;

    // 일반 공격만으로 쓰러뜨리는 데 필요한 횟수: 올림
    double exactHits = static_cast<double>(OrcMaxHp) / baseDamage;
    int hitsToKill = static_cast<int>(ceil(exactHits));

    // Arin의 회복: 최대 HP를 넘지 않음
    int arinHp = 100;
    int healedHp = min(arinHp + PotionHeal, ArinMaxHp);

    bool isOneShot = critDamage >= OrcMaxHp;
    bool isOrcAlive = afterSecondCrit > 0;
    bool isHitRateMax = hitRate >= MaxHitRate;

    cout << endl;
    cout << "[피해량]" << endl;
    cout << "기본 피해   : " << setw(5) << baseDamage << endl;
    cout << "치명타 피해 : " << setw(5) << critDamage << endl;
    cout << fixed << setprecision(1);
    cout << "명중률      : " << setw(5) << hitRate << "%" << endl;
    cout << endl;

    cout << "[Orc HP " << OrcMaxHp << "]" << endl;
    cout << "일반 공격 뒤      : " << setw(3) << afterNormal << endl;
    cout << "첫 번째 치명타 뒤 : " << setw(3) << afterFirstCrit << endl;
    cout << "두 번째 치명타 뒤 : " << setw(3) << afterSecondCrit << endl;
    cout << "일반 공격만 쓸 때 필요한 횟수: " << hitsToKill << endl;
    cout << endl;

    cout << "[Arin]" << endl;
    cout << "Potion 사용: HP " << arinHp << " -> " << healedHp << endl;
    cout << endl;

    cout << boolalpha;
    cout << "[판정]" << endl;
    cout << "치명타 한 번에 처치: " << isOneShot << endl;
    cout << "Orc 생존: " << isOrcAlive << endl;
    cout << "명중률 상한 도달: " << isHitRateMax << endl;
    cout << "치명타가 더 강한가: " << (critDamage > baseDamage) << endl;
    return 0;
}
```

`40 18 12`를 입력한 결과입니다.

**실행 결과**

```text
공격력 방어력 레벨: 40 18 12

[피해량]
기본 피해   :    31
치명타 피해 :    46
명중률      :  88.0%

[Orc HP 80]
일반 공격 뒤      :  49
첫 번째 치명타 뒤 :   3
두 번째 치명타 뒤 :   0
일반 공격만 쓸 때 필요한 횟수: 3

[Arin]
Potion 사용: HP 100 -> 120

[판정]
치명타 한 번에 처치: false
Orc 생존: false
명중률 상한 도달: false
치명타가 더 강한가: true
```

| 줄 | 쓰인 것 | 계산 |
|---|---|---|
| `max(1, attack - defense / 2)` | 정수 나눗셈, `max` | 40 - 18 / 2 = 31, 1보다 크므로 31 |
| `static_cast<int>(baseDamage * CritRate)` | 암시적 변환, `static_cast` | 31 × 1.5 = 46.5에서 소수를 버려 46 |
| `min(MaxHitRate, 70 + level * 1.5)` | 암시적 변환, `min` | 70 + 18.0 = 88.0, 95.0보다 작으므로 88.0 |
| `max(0, orcHp - critDamage)` | `max` | 3 - 46 = -43 대신 0 |
| `ceil(exactHits)` | 캐스트 위치, `ceil` | 80.0 / 31 = 2.58…을 올려 3 |
| `min(arinHp + PotionHeal, ArinMaxHp)` | `min` | 130 대신 120 |
| `(critDamage > baseDamage)` | `bool` 결과, 괄호, `boolalpha` | 46 > 31은 `true` |

- `min(MaxHitRate, 70 + level * 1.5)`의 두 인수는 모두 `double`입니다. `MaxHitRate`를 `95`가 아닌 `95.0`으로 둔 `const double`로 선언했기 때문에 타입이 맞습니다.
- `static_cast<double>(OrcMaxHp) / baseDamage`에서 캐스트를 빼면 80 / 31이 정수 나눗셈으로 2가 되고, `ceil(2)`는 2라서 필요한 횟수가 틀립니다.
- 마지막 줄의 비교식은 괄호로 감쌌습니다. 괄호가 없으면 03-4에서 본 컴파일 오류 C2563, C2568이 납니다.

## 연습문제

모든 문제는 입력 안내 문장 없이 바로 입력을 받고, 출력 예와 똑같이 출력합니다. 정답 코드는 경고 없이 컴파일되어야 합니다.

### 쉬움

#### 1. 열쇠 개수 세기

`bool hasRedKey = true;`, `bool hasBlueKey = false;`, `bool hasGoldKey = true;`가 있습니다. 세 변수를 더해 가진 열쇠의 개수를 구하고, 세 개를 모두 모았는지를 `boolalpha`로 출력하세요.

**입력 예**

없음

**출력 예**

```text
열쇠 개수: 2
모두 모았는가: false
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool hasRedKey = true;
    bool hasBlueKey = false;
    bool hasGoldKey = true;

    int keyCount = hasRedKey + hasBlueKey + hasGoldKey;
    bool hasAll = keyCount == 3;

    cout << boolalpha;
    cout << "열쇠 개수: " << keyCount << endl;
    cout << "모두 모았는가: " << hasAll << endl;
    return 0;
}
```

`bool`을 계산에 쓰면 `true`는 1, `false`는 0이 되므로 합이 `true`의 개수입니다. `boolalpha`는 `bool`에만 영향을 주므로 `int`인 `keyCount`는 숫자 2로 출력됩니다.

</details>

#### 2. 두 가지 나눗셈

정수 두 개를 입력받아 몫, 나머지, 실수 나눗셈 결과를 출력하세요. 두 번째 수는 0이 아니라고 가정합니다.

**입력 예**

```text
17 5
```

**출력 예**

```text
몫: 3
나머지: 2
실수 나눗셈: 3.4
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int a = 0;
    int b = 0;

    cin >> a >> b;

    cout << "몫: " << a / b << endl;
    cout << "나머지: " << a % b << endl;
    cout << "실수 나눗셈: " << static_cast<double>(a) / b << endl;
    return 0;
}
```

`static_cast<double>(a / b)`라고 쓰면 이미 3이 된 몫을 실수로 바꾸는 것이라 `3`이 출력됩니다.

</details>

#### 3. 경고 C4244 없애기

다음 프로그램은 실행은 되지만 경고 C4244가 두 개 나옵니다. 소수 부분을 버리는 것이 의도라고 할 때, 출력은 그대로 두고 경고가 나오지 않게 고치세요.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;
    double playTime = 125.8;

    int damage = attack * 1.5;
    int seconds = playTime;

    cout << damage << endl;
    cout << seconds << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
22
125
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;
    double playTime = 125.8;

    int damage = static_cast<int>(attack * 1.5);
    int seconds = static_cast<int>(playTime);

    cout << damage << endl;
    cout << seconds << endl;
    return 0;
}
```

`double` 값을 `int` 변수에 넣는 두 줄에 `static_cast<int>`를 붙입니다. 125.8은 반올림되지 않고 소수 부분이 버려져 125가 됩니다.

</details>

#### 4. 내림, 올림, 반올림

실수 하나를 입력받아 내림, 올림, 반올림한 값을 출력하세요.

**입력 예**

```text
3.6
```

**출력 예**

```text
내림: 3
올림: 4
반올림: 4
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    double value = 0.0;

    cin >> value;

    cout << "내림: " << floor(value) << endl;
    cout << "올림: " << ceil(value) << endl;
    cout << "반올림: " << round(value) << endl;
    return 0;
}
```

</details>

#### 5. 0 아래로 내려가지 않는 HP

현재 HP와 받은 피해량을 입력받아 남은 HP를 출력하세요. 남은 HP는 0보다 작아지지 않습니다. `if`를 쓰지 않고 `max`로 처리합니다.

**입력 예**

```text
30 45
```

**출력 예**

```text
남은 HP: 0
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <algorithm>
using namespace std;

int main()
{
    int hp = 0;
    int damage = 0;

    cin >> hp >> damage;

    hp = max(0, hp - damage);

    cout << "남은 HP: " << hp << endl;
    return 0;
}
```

30 - 45 = -15와 0 가운데 큰 값은 0입니다.

</details>

### 보통

#### 6. 평균과 합격 여부

정수 점수 세 개를 입력받아 평균을 소수 둘째 자리까지 출력하고, 다음 세 가지를 `bool` 변수에 담아 `boolalpha`로 출력하세요.

- 평균이 60 이상인가
- 세 점수가 모두 40 이상인가
- 위의 두 가지를 모두 만족하는가

**입력 예**

```text
72 65 58
```

**출력 예**

```text
평균: 65.00
평균 60 이상: true
과락 없음: true
합격: true
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int score1 = 0;
    int score2 = 0;
    int score3 = 0;

    cin >> score1 >> score2 >> score3;

    double average = static_cast<double>(score1 + score2 + score3) / 3;

    bool isAverageOk = average >= 60;
    bool hasNoFail = score1 >= 40 && score2 >= 40 && score3 >= 40;
    bool isPassed = isAverageOk && hasNoFail;

    cout << fixed << setprecision(2) << boolalpha;
    cout << "평균: " << average << endl;
    cout << "평균 60 이상: " << isAverageOk << endl;
    cout << "과락 없음: " << hasNoFail << endl;
    cout << "합격: " << isPassed << endl;
    return 0;
}
```

비교와 논리 연산의 결과를 `bool` 변수에 담아 두면 조건마다 이름이 생기고, 마지막 조건을 `isAverageOk && hasNoFail`처럼 읽기 쉽게 쓸 수 있습니다.

</details>

#### 7. HP 막대

현재 HP와 최대 HP를 입력받아 20칸짜리 막대와 백분율을 출력하세요. 채워진 칸은 `#`, 빈칸은 `-`이고, 채울 칸 수는 `HP 비율 × 20`에서 소수를 버린 값입니다. 백분율은 소수 첫째 자리까지 출력합니다.

**입력 예**

```text
45 120
```

**출력 예**

```text
[#######-------------] 37.5%
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int hp = 0;
    int maxHp = 0;

    cin >> hp >> maxHp;

    double ratio = static_cast<double>(hp) / maxHp;
    int filled = static_cast<int>(ratio * 20);

    cout << "[";
    for (int i = 0; i < 20; i++)
    {
        if (i < filled)
        {
            cout << "#";
        }
        else
        {
            cout << "-";
        }
    }
    cout << "] " << fixed << setprecision(1) << ratio * 100 << "%" << endl;
    return 0;
}
```

`hp / maxHp`를 정수끼리 나누면 0이 되므로 먼저 `double`로 바꿉니다. 비율 0.375에 20을 곱한 7.5에서 소수를 버려 7칸을 채웁니다.

</details>

#### 8. 상태 이상 플래그

상태 이상은 비트 플래그로 저장합니다. 중독은 1, 화상은 2, 빙결은 4입니다. 플래그 값을 정수로 입력받아 각 상태 이상에 걸렸는지를 `boolalpha`로 출력하세요.

**입력 예**

```text
5
```

**출력 예**

```text
중독: true
화상: false
빙결: true
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int Poison = 1;
    const int Burn = 2;
    const int Freeze = 4;

    int flags = 0;

    cin >> flags;

    cout << boolalpha;
    cout << "중독: " << ((flags & Poison) != 0) << endl;
    cout << "화상: " << ((flags & Burn) != 0) << endl;
    cout << "빙결: " << ((flags & Freeze) != 0) << endl;
    return 0;
}
```

`flags & Freeze`의 결과는 `int` 값 4라서 `boolalpha`를 써도 `4`로 출력됩니다. `!= 0`으로 비교해 `bool`로 만들어야 `true`가 나옵니다. `&`와 `!=` 모두 `<<`보다 우선순위가 낮으므로 식 전체를 괄호로 감쌉니다.

</details>

### 어려움

#### 9. 데미지 공식

공격력, 방어율, 치명타 여부, 속성 배율을 입력받아 피해량을 단계별로 계산해 출력하세요.

- 입력 순서: 공격력 정수, 방어율 정수 퍼센트, 치명타 여부 0 또는 1, 속성 배율 실수
- 방어 적용: 공격력 × (100 - 방어율) / 100, 소수 버림
- 치명타 적용: 치명타이면 방어 적용 값의 1.5배, 소수 버림. 아니면 그대로
- 속성 적용: 치명타 적용 값 × 속성 배율, 소수 버림
- 최종 피해: 속성 적용 값. 단, 최소 1
- 각 단계의 값은 폭 5칸에 오른쪽 정렬하고, 마지막 줄에 치명타 여부를 `boolalpha`로 출력

**입력 예**

```text
120 25 1 1.5
```

**출력 예**

```text
기본 공격력 :   120
방어 적용   :    90
치명타 적용 :   135
속성 적용   :   202
최종 피해   :   202
치명타: true
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
#include <algorithm>
using namespace std;

int main()
{
    int attack = 0;
    int defensePercent = 0;
    int critInput = 0;
    double elementRate = 0.0;

    cin >> attack >> defensePercent >> critInput >> elementRate;

    bool isCritical = critInput != 0;
    double critRate = isCritical ? 1.5 : 1.0;

    int afterDefense = static_cast<int>(attack * (100 - defensePercent) / 100.0);
    int afterCrit = static_cast<int>(afterDefense * critRate);
    int afterElement = static_cast<int>(afterCrit * elementRate);
    int finalDamage = max(1, afterElement);

    cout << "기본 공격력 : " << setw(5) << attack << endl;
    cout << "방어 적용   : " << setw(5) << afterDefense << endl;
    cout << "치명타 적용 : " << setw(5) << afterCrit << endl;
    cout << "속성 적용   : " << setw(5) << afterElement << endl;
    cout << "최종 피해   : " << setw(5) << finalDamage << endl;
    cout << boolalpha << "치명타: " << isCritical << endl;
    return 0;
}
```

- 방어 적용에서 `/ 100`이 아니라 `/ 100.0`으로 나눠 실수 계산을 한 뒤 `static_cast<int>`로 한 번만 버립니다. 120 × 75 / 100.0 = 90.0입니다.
- 치명타 배율은 조건 연산자로 1.5 또는 1.0을 골라 곱합니다. 90 × 1.5 = 135.0입니다.
- 135 × 1.5 = 202.5에서 소수를 버려 202입니다.
- 단계마다 `int`로 버리므로, 모든 배율을 한꺼번에 곱한 뒤 한 번만 버린 값과 다를 수 있습니다. 문제에서 정한 순서대로 계산합니다.
- `max(1, afterElement)`는 방어율이 100이어서 값이 0이 되어도 최소 1의 피해를 보장합니다.

</details>

#### 10. 거리와 사거리 판정

플레이어의 위치 x, y와 몬스터의 위치 x, y를 정수로, 사거리를 실수로 입력받아 다음을 출력하세요.

- 두 위치 사이의 거리를 소수 둘째 자리로 반올림한 값
- 몬스터가 사거리 안에 있는지 여부. 거리가 사거리 이하이면 안에 있는 것이며, 반올림하기 전의 거리로 판정
- 사거리에서 거리를 뺀 여유를 소수 둘째 자리로 반올림한 값

`setprecision`을 쓰지 않고 `round`로 반올림한 값을 만들어 출력합니다.

**입력 예**

```text
0 0 3 5 6
```

**출력 예**

```text
거리: 5.83
사거리 안: true
여유: 0.17
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    int playerX = 0;
    int playerY = 0;
    int monsterX = 0;
    int monsterY = 0;
    double range = 0.0;

    cin >> playerX >> playerY >> monsterX >> monsterY >> range;

    int dx = monsterX - playerX;
    int dy = monsterY - playerY;
    double distance = sqrt(dx * dx + dy * dy);

    bool isInRange = distance <= range;
    double roundedDistance = round(distance * 100) / 100;
    double roundedMargin = round((range - distance) * 100) / 100;

    cout << boolalpha;
    cout << "거리: " << roundedDistance << endl;
    cout << "사거리 안: " << isInRange << endl;
    cout << "여유: " << roundedMargin << endl;
    return 0;
}
```

- 거리는 `sqrt(9 + 25)`로 5.8309…입니다.
- `round`는 정수 자리로만 반올림합니다. 소수 둘째 자리에서 반올림하려면 100을 곱해 583.09…로 만든 뒤 `round`로 583을 얻고, 다시 100으로 나눠 5.83을 만듭니다.
- `round`의 결과는 `double`이므로 `/ 100`은 실수 나눗셈입니다.
- 판정에는 반올림한 값이 아니라 원래의 `distance`를 씁니다. 반올림한 값으로 비교하면 경계 근처에서 결과가 달라질 수 있습니다.

</details>

---

[<< 이전 문서](./02-variables.md) / [다음 문서 >>](./04-condition-branch.md)

[상위 문서로 돌아가기](./README.md)
