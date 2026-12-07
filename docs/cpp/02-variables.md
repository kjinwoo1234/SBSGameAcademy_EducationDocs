# Chapter 02 변수와 자료형

## 학습 목표

- `bool` 자료형과 `true`/`false`를 쓰고 `boolalpha`로 출력할 수 있다.
- `=`, `()`, `{}` 세 가지 초기화를 구분하고, 중괄호 초기화가 축소 변환을 막는 것을 설명할 수 있다.
- `auto`로 변수를 선언하고 추론된 타입을 말할 수 있다.
- `const`와 `constexpr`로 상수를 만들고 `#define` 상수 대신 쓸 수 있다.
- `string` 변수를 선언, 대입, 비교, 출력할 수 있다.
- `cin >>`로 정수, 실수, 문자, 단어를 입력받고, 잘못된 입력이 들어왔을 때 생기는 일을 설명할 수 있다.
- C++의 구조체에서 `struct` 예약어 없이 타입 이름을 쓰고 멤버 기본값을 줄 수 있다.
- `using`으로 타입 별칭을 만들 수 있다.

## 본문

### 02-1 C와 같은 것

C에서 배운 변수와 자료형은 C++에서도 그대로 씁니다. 선언하는 모양, 대입, 초기화하지 않은 지역 변수의 쓰레기값, 이름 짓는 규칙이 모두 같습니다.

| 항목 | C에서 배운 내용 | C++에서 |
|---|---|---|
| 선언 | `int hp;` | 같음 |
| 선언과 초기화 | `int hp = 120;` | 같음 |
| 대입 | `hp = hp - 15;` | 같음 |
| 초기화하지 않은 지역 변수 | 쓰레기값 | 같음 |
| 이름 규칙 | 영문자, 숫자, `_`를 쓰고 숫자로 시작할 수 없으며 예약어는 쓸 수 없음 | 같음 |
| 기본 자료형 | `char`, `int`, `long long`, `float`, `double`, `unsigned` | 같음 |
| 크기 확인 | `sizeof` | 같음 |
| 리터럴과 접미사 | `10`, `10LL`, `3.14`, `3.14f`, `'A'`, `0xFF` | 같음 |

달라지는 것은 출력하는 방법뿐입니다. `printf`의 `%d`, `%zu` 대신 `cout`과 `<<`를 씁니다. 자료형의 크기를 `sizeof`로 출력해 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "char     : " << sizeof(char) << endl;
    cout << "int      : " << sizeof(int) << endl;
    cout << "long long: " << sizeof(long long) << endl;
    cout << "float    : " << sizeof(float) << endl;
    cout << "double   : " << sizeof(double) << endl;
    cout << "int*     : " << sizeof(int*) << endl;
    return 0;
}
```

**실행 결과**

```text
char     : 1
int      : 4
long long: 8
float    : 4
double   : 8
int*     : 8
```

- 크기는 C에서 확인한 값과 같습니다. 같은 컴파일러가 같은 x64 플랫폼으로 빌드하기 때문입니다.
- 포인터의 크기는 가리키는 자료형과 상관없이 8바이트입니다.
- `sizeof`의 결과를 출력할 때 C에서는 `%zu`를 골라야 했습니다. `cout`은 값의 타입을 보고 알아서 출력합니다.

변수를 선언하고 값을 바꾸는 코드도 C와 똑같이 씁니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 7;
    double critRate = 0.25;
    char grade = 'A';
    int hp;

    hp = 120;
    hp = hp - 15;

    cout << "레벨: " << level << endl;
    cout << "HP: " << hp << endl;
    cout << "치명타 확률: " << critRate << endl;
    cout << "등급: " << grade << endl;
    return 0;
}
```

**실행 결과**

```text
레벨: 7
HP: 105
치명타 확률: 0.25
등급: A
```

**자릿수 구분자**

C++에는 C에 없던 작은 편의 기능이 하나 있습니다. 숫자 리터럴 중간에 작은따옴표 `'`를 넣어 자릿수를 끊어 적을 수 있습니다. 이 따옴표를 **자릿수 구분자**라고 합니다. 컴파일러는 따옴표를 무시하므로 값은 달라지지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int gold = 1'000'000;
    long long totalExp = 12'345'678'900;
    int mask = 0xFF'FF;

    cout << gold << endl;
    cout << totalExp << endl;
    cout << mask << endl;
    cout << gold + 2'500 << endl;
    return 0;
}
```

**실행 결과**

```text
1000000
12345678900
65535
1002500
```

- `1'000'000`과 `1000000`은 같은 값입니다. 0이 몇 개인지 세지 않아도 백만이라는 것이 바로 보입니다.
- 구분자는 소스 코드에서만 씁니다. 출력에는 나타나지 않고, 키보드로 입력하는 숫자에도 쓸 수 없습니다.
- 구분자는 숫자와 숫자 사이에만 넣습니다. 세 자리마다 넣지 않아도 되지만, 10진수는 세 자리, 16진수는 두 자리나 네 자리로 끊는 것이 보통입니다.
- 문자 리터럴 `'A'`는 따옴표 한 쌍으로 글자를 감싸고, 자릿수 구분자는 숫자 사이에 따옴표를 하나씩 넣습니다. 모양이 달라 헷갈리지 않습니다.

### 02-2 `bool`

C에서는 참과 거짓을 `int`에 담았습니다. 0이 거짓이고 0이 아닌 값이 참이었습니다.

```c
int isAlive = 1;
int hasKey = 0;
```

이 코드만 보면 `isAlive`가 참과 거짓을 담는 변수인지, 1이라는 개수를 담는 변수인지 알 수 없습니다. `isAlive = 5;`라고 써도 컴파일러는 막지 않습니다.

C++에는 참과 거짓만 담는 자료형 `bool`이 있습니다. 이 자료형을 **불 자료형**이라고 합니다. `bool` 변수에 담는 값은 두 가지뿐이고, 각각 예약어 `true`와 `false`로 적습니다.

| 값 | 뜻 |
|---|---|
| `true` | 참 |
| `false` | 거짓 |

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool isAlive = true;
    bool hasKey = false;

    cout << "isAlive: " << isAlive << endl;
    cout << "hasKey : " << hasKey << endl;
    cout << "sizeof(bool): " << sizeof(bool) << endl;

    hasKey = true;
    cout << "열쇠를 주운 뒤 hasKey: " << hasKey << endl;
    return 0;
}
```

**실행 결과**

```text
isAlive: 1
hasKey : 0
sizeof(bool): 1
열쇠를 주운 뒤 hasKey: 1
```

- `bool`, `true`, `false`는 C++의 예약어입니다. 헤더를 포함하지 않아도 쓸 수 있습니다.
- `cout`으로 `bool` 값을 출력하면 `true`는 `1`, `false`는 `0`으로 나옵니다. 글자로 출력하는 방법은 02-3에서 다룹니다.
- `bool`의 크기는 1바이트입니다. 두 가지 값만 담으면 되므로 4바이트인 `int`보다 작습니다.
- `bool`도 변수이므로 `hasKey = true;`처럼 다른 값을 대입할 수 있습니다.

`bool` 변수는 `if`의 조건에 그대로 씁니다. 변수의 값이 `true`이면 블록을 실행합니다. 논리 부정 연산자 `!`를 붙이면 반대가 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool isAlive = true;
    bool hasKey = false;

    if (isAlive)
    {
        cout << "모험을 계속합니다." << endl;
    }
    if (!hasKey)
    {
        cout << "열쇠가 없어 문을 열 수 없습니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
모험을 계속합니다.
열쇠가 없어 문을 열 수 없습니다.
```

- `if (isAlive)`는 `isAlive`가 `true`일 때 실행됩니다. `if (isAlive == true)`라고 쓰지 않아도 됩니다.
- `hasKey`가 `false`이므로 `!hasKey`는 참이 되어 둘째 블록도 실행됩니다.

조건에 따라 `bool` 변수의 값을 정할 때는 `if` 안에서 `true`나 `false`를 대입합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 12;
    bool canEnterDungeon = false;

    if (level >= 10)
    {
        canEnterDungeon = true;
    }

    cout << "던전 입장 가능: " << canEnterDungeon << endl;
    return 0;
}
```

**실행 결과**

```text
던전 입장 가능: 1
```

C의 `int`와 비교하면 다음과 같습니다.

| | C의 `int` | C++의 `bool` |
|---|---|---|
| 선언 | `int isAlive = 1;` | `bool isAlive = true;` |
| 담는 값 | 모든 정수 | `true`, `false` |
| 크기 | 4바이트 | 1바이트 |
| 코드를 읽을 때 | 숫자인지 참과 거짓인지 이름으로 짐작 | 타입만 보고 참과 거짓임을 앎 |

이름은 `isAlive`, `hasKey`, `canEnterDungeon`처럼 `is`, `has`, `can`으로 시작하게 지으면 "예 또는 아니요"로 답하는 값이라는 것이 드러납니다.

비교식의 결과가 `bool`이라는 것과 `bool`과 정수 사이의 변환 규칙은 Chapter 03에서 다룹니다.

### 02-3 `boolalpha`

`bool` 값을 `1`과 `0` 대신 글자 `true`와 `false`로 출력하려면 `cout`에 조작자 `boolalpha`를 보냅니다. `boolalpha`는 `<iostream>`에 들어 있어서 헤더를 더 포함하지 않아도 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool mainQuestDone = true;
    bool sideQuestDone = false;
    bool bossDefeated = false;

    cout << "메인 퀘스트: " << mainQuestDone << endl;

    cout << boolalpha;
    cout << "메인 퀘스트: " << mainQuestDone << endl;
    cout << "보조 퀘스트: " << sideQuestDone << endl;
    cout << "보스 처치  : " << bossDefeated << endl;

    cout << noboolalpha;
    cout << "보스 처치  : " << bossDefeated << endl;
    return 0;
}
```

**실행 결과**

```text
메인 퀘스트: 1
메인 퀘스트: true
보조 퀘스트: false
보스 처치  : false
보스 처치  : 0
```

- 첫 줄은 `boolalpha`를 보내기 전이라 `1`이 나옵니다.
- `cout << boolalpha;`를 한 번 실행한 뒤로는 `bool` 값이 모두 글자로 나옵니다. `fixed`나 `left`처럼 한 번 보내면 계속 적용되는 조작자입니다.
- 숫자 출력으로 되돌리려면 `noboolalpha`를 보냅니다. 마지막 줄은 다시 `0`이 나옵니다.

`boolalpha`는 다른 값과 같은 문장에 이어 쓸 수 있고, `bool`이 아닌 값에는 영향을 주지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool hasKey = true;
    int keyCount = 1;

    cout << boolalpha << "열쇠 보유: " << hasKey << ", 열쇠 개수: " << keyCount << endl;
    return 0;
}
```

**실행 결과**

```text
열쇠 보유: true, 열쇠 개수: 1
```

- `hasKey`는 `bool`이라 `true`로 나오고, `keyCount`는 `int`라 값이 1이어도 `1`로 나옵니다.

| 조작자 | 하는 일 | 적용 범위 |
|---|---|---|
| `boolalpha` | `bool`을 `true`/`false`로 출력 | `noboolalpha`를 보낼 때까지 계속 |
| `noboolalpha` | `bool`을 `1`/`0`으로 출력 | `boolalpha`를 보낼 때까지 계속 |

### 02-4 초기화의 세 가지 모양

C에서는 변수를 `=`로 초기화했습니다. C++에서는 같은 초기화를 세 가지 모양으로 쓸 수 있습니다.

| 모양 | 예 | 읽는 법 |
|---|---|---|
| `=` | `int hp = 100;` | `hp`를 100으로 초기화 |
| `()` | `int hp(100);` | `hp`를 100으로 초기화 |
| `{}` | `int hp{100};` | `hp`를 100으로 초기화 |

세 번째처럼 중괄호 안에 초깃값을 적는 것을 **중괄호 초기화**라고 합니다. 세 모양 모두 변수에 같은 값이 들어갑니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int mp(50);
    int level{7};
    char grade{'A'};
    double critRate{0.25};

    cout << "hp: " << hp << endl;
    cout << "mp: " << mp << endl;
    cout << "level: " << level << endl;
    cout << "grade: " << grade << endl;
    cout << "critRate: " << critRate << endl;
    return 0;
}
```

**실행 결과**

```text
hp: 100
mp: 50
level: 7
grade: A
critRate: 0.25
```

**빈 중괄호**

중괄호 안을 비워 두면 그 자료형의 0에 해당하는 값으로 초기화됩니다. 정수는 `0`, 실수는 `0.0`, `bool`은 `false`가 됩니다.

먼저 초기화하지 않은 변수를 출력하는 코드입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int exp;

    cout << "exp: " << exp << endl;
    return 0;
}
```

**빌드 메시지**

```text
C4700: 초기화되지 않은 'exp' 지역 변수를 사용했습니다.
```

C 과정의 쓰레기값 예제에서 본 것과 같은 메시지입니다. `exp` 칸에는 이전에 메모리에 남아 있던 값이 들어 있고, Visual Studio의 새 프로젝트는 SDL 검사가 켜져 있어서 이 메시지를 오류로 처리하고 빌드를 멈춥니다.

선언에 빈 중괄호를 붙이면 값이 0으로 정해집니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int exp{};
    double critRate{};
    bool hasKey{};

    cout << "exp: " << exp << endl;
    cout << "critRate: " << critRate << endl;
    cout << boolalpha << "hasKey: " << hasKey << endl;
    return 0;
}
```

**실행 결과**

```text
exp: 0
critRate: 0
hasKey: false
```

- `int exp{};`는 `int exp = 0;`과 같은 결과입니다.
- `double`의 0.0은 `cout`이 `0`으로 출력합니다.
- `bool`의 0에 해당하는 값은 `false`입니다.

빈 괄호는 같은 뜻이 아닙니다. `int exp();`는 변수 선언이 아니라 "매개변수가 없고 `int`를 돌려주는 함수 `exp`의 원형"으로 읽힙니다. 0으로 초기화할 때는 `int exp{};`나 `int exp = 0;`을 씁니다.

| 선언 | 결과 |
|---|---|
| `int exp;` | 쓰레기값 |
| `int exp = 0;` | 0 |
| `int exp{};` | 0 |
| `int exp{0};` | 0 |
| `int exp(0);` | 0 |
| `int exp();` | 변수가 아니라 함수 원형 |

값이 같다면 세 모양을 구분할 이유가 없어 보입니다. 차이는 초깃값의 타입이 변수의 타입과 맞지 않을 때 드러납니다.

### 02-5 중괄호 초기화와 축소 변환

`int` 변수에 실수를 넣으면 소수점 아래가 잘립니다. C에서 본 동작이고 C++의 `=` 초기화도 똑같이 동작합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int damage = 3.7;

    cout << "damage: " << damage << endl;
    return 0;
}
```

**빌드 경고**

```text
warning C4244: '초기화 중': 'double'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

**실행 결과**

```text
damage: 3
```

- 빌드는 성공하고 프로그램도 실행됩니다. `3.7`의 소수점 아래가 사라지고 `3`이 들어갑니다.
- 컴파일러는 경고 C4244로 값이 손실될 수 있다는 것만 알려 줍니다. 경고는 출력 창을 보지 않으면 지나치기 쉽습니다.

`double`에서 `int`로 가는 것처럼, 원래 값을 다 담지 못할 수 있는 타입으로 바꾸는 변환을 **축소 변환**이라고 합니다. 값의 일부가 사라질 수 있는 변환입니다.

| 변환 | 사라질 수 있는 것 |
|---|---|
| `double` → `int` | 소수점 아래 |
| `long long` → `int` | 4바이트에 담기지 않는 큰 값 |
| `int` → `char` | 1바이트에 담기지 않는 값 |
| `double` → `float` | 정밀도 |

중괄호 초기화는 축소 변환을 허용하지 않습니다. 같은 코드를 중괄호로 바꾸면 경고가 아니라 오류가 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int damage{3.7};

    cout << "damage: " << damage << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2397: 'double'에서 'int'(으)로의 변환에는 축소 변환이 필요합니다.
```

![오류 목록 창에 축소 변환 오류 C2397이 표시된 화면](./img/02-brace-01-c2397.png)

- 빌드가 실패하므로 프로그램이 실행되지 않습니다. 값이 잘린 채로 게임이 돌아가는 일이 생기지 않습니다.
- 고치는 방법은 둘 중 하나입니다. 소수가 필요하면 변수를 `double damage{3.7};`로 바꾸고, 정수가 맞다면 초깃값을 `int damage{3};`으로 바꿉니다.

변수에 든 값을 넣을 때도 같습니다. 컴파일러는 값이 아니라 타입을 보고 판단합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    double critRate = 0.25;
    int percent{critRate};

    cout << "percent: " << percent << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2397: 'double'에서 'int'(으)로의 변환에는 축소 변환이 필요합니다.
```

정수끼리도 축소 변환이 있습니다. `char`는 1바이트라서 300을 담지 못합니다. 먼저 `=`로 초기화한 결과입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char code = 300;
    int value = code;

    cout << "value: " << value << endl;
    return 0;
}
```

**빌드 경고**

```text
warning C4305: '초기화 중': 'int'에서 'char'(으)로 잘립니다.
warning C4309: '초기화 중': 상수 값이 잘립니다.
```

**실행 결과**

```text
value: 44
```

- 300은 2진수로 `1 0010 1100`이고 9비트가 필요합니다. `char`에는 아래 8비트 `0010 1100`만 남아 44가 됩니다. C 과정에서 본 오버플로와 같은 일입니다.
- 경고가 두 개 나오지만 빌드는 성공합니다.

중괄호로 바꾸면 빌드가 실패합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char code{300};
    int value = code;

    cout << "value: " << value << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2397: 'int'에서 'char'(으)로의 변환에는 축소 변환이 필요합니다.
```

값이 사라지지 않는 초기화는 중괄호로 써도 통과합니다. 리터럴처럼 컴파일러가 값을 알고 있고 그 값이 대상 타입에 들어가면 축소 변환으로 보지 않습니다.

| 초기화 | 결과 | 이유 |
|---|---|---|
| `int a{3.7};` | 오류 C2397 | 소수점 아래가 사라짐 |
| `int a{critRate};` | 오류 C2397 | `critRate`가 `double` 변수 |
| `char c{300};` | 오류 C2397 | 300은 `char`에 담기지 않음 |
| `char c{65};` | 통과 | 65는 `char`에 담김 |
| `double d{3};` | 통과 | 3은 `double`로 정확히 표현됨 |
| `long long g{100};` | 통과 | 더 큰 타입으로 가는 변환 |

```cpp
#include <iostream>
using namespace std;

int main()
{
    char grade{65};
    double rate{3};
    long long gold{100};

    cout << grade << endl;
    cout << rate << endl;
    cout << gold << endl;
    return 0;
}
```

**실행 결과**

```text
A
3
100
```

- `char grade{65};`는 통과하고, 문자 코드 65에 해당하는 `A`가 출력됩니다.

세 가지 모양을 정리하면 다음과 같습니다.

| 모양 | 축소 변환이 있을 때 | 빈 초깃값 |
|---|---|---|
| `int a = 3.7;` | 경고 C4244, 값이 잘림 | 쓸 수 없음 |
| `int a(3.7);` | 경고 C4244, 값이 잘림 | `int a();`는 함수 원형 |
| `int a{3.7};` | 오류 C2397, 빌드 실패 | `int a{};`는 0 |

이 과정의 예제는 다음 규칙으로 씁니다.

- 숫자, 문자, `bool` 같은 단순한 값은 C에서 쓰던 대로 `=`로 초기화합니다.
- 구조체와 컨테이너는 `{}`로 초기화합니다. 구조체는 02-15에서, 컨테이너는 Chapter 06에서 다룹니다.
- 값이 잘리면 안 되는 곳에서는 단순한 값에도 `{}`를 써서 컴파일러가 잡아 주게 합니다.

소수점 아래를 일부러 버리고 싶을 때 의도를 코드에 드러내는 `static_cast`는 Chapter 03에서 다룹니다.

### 02-6 `auto`

변수를 초기화할 때 오른쪽 값에는 이미 타입이 있습니다. `5`는 `int`, `0.25`는 `double`, `'A'`는 `char`입니다. 그래서 `int level = 5;`는 같은 정보를 왼쪽과 오른쪽에 두 번 적는 셈입니다.

자료형 자리에 `auto`를 쓰면 컴파일러가 초깃값의 타입을 보고 변수의 타입을 정합니다. 이것을 **타입 추론**이라고 합니다. 초깃값에서 변수의 타입을 알아내는 일입니다.

```cpp
auto level = 5;
```

```text
auto  level  =  5 ;
 │              └─ 초깃값 5의 타입은 int
 └──────────────── 그래서 level의 타입도 int
```

추론된 타입은 `sizeof`로 확인할 수 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto level = 5;
    auto critRate = 0.25;
    auto grade = 'A';
    auto isAlive = true;
    auto gold = 3000000000LL;

    cout << "level   : " << level << ", " << sizeof(level) << "바이트" << endl;
    cout << "critRate: " << critRate << ", " << sizeof(critRate) << "바이트" << endl;
    cout << "grade   : " << grade << ", " << sizeof(grade) << "바이트" << endl;
    cout << "isAlive : " << isAlive << ", " << sizeof(isAlive) << "바이트" << endl;
    cout << "gold    : " << gold << ", " << sizeof(gold) << "바이트" << endl;
    return 0;
}
```

**실행 결과**

```text
level   : 5, 4바이트
critRate: 0.25, 8바이트
grade   : A, 1바이트
isAlive : 1, 1바이트
gold    : 3000000000, 8바이트
```

| 선언 | 초깃값의 타입 | 변수의 타입 | 크기 |
|---|---|---|---|
| `auto level = 5;` | `int` | `int` | 4 |
| `auto critRate = 0.25;` | `double` | `double` | 8 |
| `auto grade = 'A';` | `char` | `char` | 1 |
| `auto isAlive = true;` | `bool` | `bool` | 1 |
| `auto gold = 3000000000LL;` | `long long` | `long long` | 8 |

- 크기가 각 타입의 크기와 같습니다. `auto`로 선언한 변수도 `int`, `double`처럼 정해진 타입을 가집니다.
- `3000000000LL`은 접미사 `LL`이 붙은 `long long` 리터럴입니다. 그래서 `gold`도 `long long`이 되어 `int`의 최댓값 2147483647보다 큰 값을 담습니다.

**타입은 선언할 때 한 번 정해진다**

`auto`는 "아무 값이나 담는 변수"가 아닙니다. 타입은 컴파일할 때 초깃값으로 한 번 정해지고 그 뒤로 바뀌지 않습니다. `int`로 정해진 변수에 문자열을 넣으려 하면 빌드가 실패합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto level = 5;

    level = "five";
    cout << level << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2440: '=': 'const char [5]'에서 'int'(으)로 변환할 수 없습니다.
```

- `level`은 `int`입니다. 문자열 리터럴 `"five"`는 널 문자까지 5칸짜리 `const char` 배열이라서 `int`에 넣을 수 없습니다.
- `int level = 5;`로 선언한 변수에 `level = "five";`를 했을 때와 똑같은 오류입니다.

실수를 대입하면 `int` 변수에 실수를 넣을 때와 똑같이 경고가 나오고 값이 잘립니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto level = 5;

    level = 7.9;
    cout << level << endl;
    return 0;
}
```

**빌드 경고**

```text
warning C4244: '=': 'double'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

**실행 결과**

```text
7
```

- `level`은 여전히 `int`입니다. 7.9를 대입해도 타입이 `double`로 바뀌지 않고 소수점 아래가 잘린 7이 들어갑니다.

### 02-7 `auto`를 쓸 때 주의할 점

**초깃값이 반드시 있어야 한다**

`auto`는 초깃값에서 타입을 알아내므로, 초깃값이 없으면 타입을 정할 수 없습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto bonus;

    bonus = 10;
    cout << bonus << endl;
    return 0;
}
```

**빌드 오류**

```text
error C3531: 'bonus': 형식에 'auto'이(가) 포함된 기호에는 이니셜라이저가 있어야 합니다.
```

- 메시지의 "이니셜라이저"는 초깃값을 뜻합니다. `auto bonus = 10;`처럼 선언과 함께 값을 주면 해결됩니다.
- 다음 줄에 `bonus = 10;`이 있어도 소용없습니다. 컴파일러는 선언하는 줄만 보고 타입을 정합니다.

**리터럴의 모양이 타입을 정한다**

`auto`를 쓰면 리터럴의 접미사와 소수점이 그대로 변수의 타입이 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto a = 3.0;
    auto b = 3.0f;
    auto c = 10;
    auto d = 10LL;
    auto half = 1 / 2;
    auto realHalf = 1 / 2.0;

    cout << "a: " << sizeof(a) << "바이트" << endl;
    cout << "b: " << sizeof(b) << "바이트" << endl;
    cout << "c: " << sizeof(c) << "바이트" << endl;
    cout << "d: " << sizeof(d) << "바이트" << endl;
    cout << "half: " << half << endl;
    cout << "realHalf: " << realHalf << endl;
    return 0;
}
```

**실행 결과**

```text
a: 8바이트
b: 4바이트
c: 4바이트
d: 8바이트
half: 0
realHalf: 0.5
```

| 선언 | 추론된 타입 | 이유 |
|---|---|---|
| `auto a = 3.0;` | `double` | 소수점이 있는 리터럴은 `double` |
| `auto b = 3.0f;` | `float` | 접미사 `f` |
| `auto c = 10;` | `int` | 정수 리터럴 |
| `auto d = 10LL;` | `long long` | 접미사 `LL` |
| `auto half = 1 / 2;` | `int` | 정수끼리 나눈 결과는 정수 |
| `auto realHalf = 1 / 2.0;` | `double` | 한쪽이 `double`이면 결과도 `double` |

- `double half = 1 / 2;`라고 적으면 변수는 `double`이지만 값은 0입니다. `auto half = 1 / 2;`는 변수의 타입까지 `int`가 됩니다. 실수를 원하면 초깃값이 실수여야 합니다.
- `auto hp = 100;`이라고 쓰고 나중에 소수를 넣을 생각이었다면 `auto hp = 100.0;`이나 `double hp = 100;`으로 써야 합니다.

**문자열 리터럴은 `const char*`가 된다**

문자열 리터럴 `"Arin"`으로 초기화하면 변수의 타입은 문자열 리터럴의 첫 글자를 가리키는 포인터 `const char*`입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto name = "Arin";

    cout << name << endl;
    cout << sizeof(name) << "바이트" << endl;
    return 0;
}
```

**실행 결과**

```text
Arin
8바이트
```

- 크기가 포인터의 크기인 8바이트입니다. `name`은 글자를 담은 변수가 아니라 주소를 담은 포인터입니다.
- C++에서 문자열을 담는 타입 `string`은 02-10에서 다룹니다. `auto name = "Arin";`은 `string`이 되지 않으므로, 문자열 변수는 `string name = "Arin";`처럼 타입을 직접 적습니다.

**한 줄에 여러 개를 선언하면 타입이 모두 같아야 한다**

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto level = 1, critRate = 2.5;

    cout << level << " " << critRate << endl;
    return 0;
}
```

**빌드 오류**

```text
error C3538: 선언자 목록에서 'auto'은(는) 항상 동일한 형식으로 추론되어야 합니다.
```

- `level`은 `int`, `critRate`는 `double`로 추론되어 한 선언 안에서 타입이 갈립니다. 한 줄에 하나씩 선언하면 해결됩니다.

**이 과정에서 `auto`를 쓰는 기준**

| 상황 | 쓰는 모양 | 예 |
|---|---|---|
| 숫자, 문자, `bool` 같은 단순한 변수 | 타입을 직접 적음 | `int level = 5;` |
| 문자열 | 타입을 직접 적음 | `string name = "Arin";` |
| 타입 이름이 길거나 초깃값만 봐도 분명한 경우 | `auto` | Chapter 06부터 나옴 |

단순한 변수는 타입을 직접 적는 편이 읽기 쉽고, `1 / 2`나 `"Arin"` 같은 함정도 피합니다. `auto`가 편리해지는 것은 타입 이름이 길어지는 Chapter 06부터입니다.

### 02-8 `const`

`const`를 붙인 변수는 초기화한 뒤로 값을 바꿀 수 없습니다. C에서 배운 그대로입니다. C++에서는 세 가지가 달라집니다.

| | C | C++ |
|---|---|---|
| 초기화하지 않은 `const int a;` | 허용, 쓰레기값 | 오류 |
| `const` 변수에 대입 | 오류 C2166 | 오류 C3892 |
| `const int` 변수를 배열 크기로 쓰기 | 오류 | 가능 |

이 과정은 상수 이름을 `MaxHp`처럼 단어마다 첫 글자를 대문자로 적습니다. C 과정에서 `MAX_HP`로 적던 것과 뜻은 같습니다.

**반드시 초기화해야 한다**

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int MaxHp;

    cout << MaxHp << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2734: 'MaxHp': const 개체는 extern이 아닌 경우 초기화될 수 있습니다.
```

- 나중에 값을 넣을 수 없는 변수를 초기화하지 않으면 영원히 쓰레기값입니다. C++은 이런 선언을 오류로 막습니다.
- 메시지의 뜻은 "`extern`으로 선언한 것이 아니라면 `const` 변수는 초기화해야 한다"입니다. `const int MaxHp = 120;`처럼 값을 주면 해결됩니다.

**대입할 수 없다**

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int MaxHp = 120;

    MaxHp = 200;
    cout << MaxHp << endl;
    return 0;
}
```

**빌드 오류**

```text
error C3892: 'MaxHp': const 한정된 'const int' 형식의 변수에의 할당입니다.
```

- "할당"은 대입을 뜻합니다. `const`가 붙은 변수에 대입하려 했다는 오류입니다.
- C 컴파일러는 같은 실수에 오류 C2166을 냈습니다. 번호는 달라도 원인과 고치는 방법은 같습니다.

**배열 크기로 쓸 수 있다**

C에서 `const int` 변수는 "값을 못 바꾸는 변수"일 뿐이어서 배열 크기로 쓸 수 없었습니다. 아래 C 코드는 빌드되지 않습니다.

```c
#include <stdio.h>

int main(void)
{
    const int MaxSlots = 5;
    int slots[MaxSlots];

    slots[0] = 50;
    printf("%d\n", slots[0]);
    return 0;
}
```

**빌드 오류**

```text
error C2057: 상수 식이 필요합니다.
```

그래서 C에서는 배열 크기에 `#define MAX_SLOTS 5`를 썼습니다. C++에서는 상수로 초기화한 `const int` 변수가 컴파일할 때 값이 정해진 상수로 취급됩니다. 같은 코드를 C++로 옮기면 빌드됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int MaxSlots = 5;
    int slots[MaxSlots] = { 50, 200, 300 };

    for (int i = 0; i < MaxSlots; i++)
    {
        cout << "슬롯 " << i << ": " << slots[i] << endl;
    }
    return 0;
}
```

**실행 결과**

```text
슬롯 0: 50
슬롯 1: 200
슬롯 2: 300
슬롯 3: 0
슬롯 4: 0
```

- `MaxSlots`가 배열 크기와 반복 횟수에 함께 쓰였습니다. 칸 수를 바꿀 때는 `const int MaxSlots = 5;` 한 줄만 고칩니다.
- 초깃값을 세 개만 주었으므로 나머지 두 칸은 0입니다. C의 배열 초기화 규칙과 같습니다.

`const` 변수가 배열 크기가 되려면 초깃값이 `5`나 `2 + 3`처럼 컴파일할 때 계산되는 값이어야 합니다. 실행 중에 정해지는 값으로 초기화한 `const`는 배열 크기가 될 수 없습니다. 이 차이를 코드에 분명히 적는 방법이 `constexpr`입니다.

### 02-9 `constexpr`

`const`가 붙은 변수는 두 종류로 나뉩니다.

| 종류 | 예 | 값이 정해지는 때 |
|---|---|---|
| 컴파일할 때 값이 정해지는 상수 | `const int MaxLevel = 99;` | 빌드할 때 |
| 실행 중에 값이 정해지고 그 뒤로 못 바꾸는 변수 | `const int Bonus = level * 10;` | 프로그램이 그 줄을 실행할 때 |

둘 다 `const`라서 선언만 봐서는 구분되지 않습니다. `constexpr`은 앞의 종류만 만드는 예약어입니다. `constexpr`로 선언한 상수를 **컴파일 시간 상수**라고 합니다. 값이 빌드할 때 계산되어 정해지는 상수입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    constexpr int MaxLevel = 99;
    constexpr int MaxExp = MaxLevel * 1000;
    constexpr double CritRate = MaxLevel / 400.0;

    int expTable[MaxLevel + 1] = {};

    cout << "최대 레벨: " << MaxLevel << endl;
    cout << "최대 경험치: " << MaxExp << endl;
    cout << "치명타 확률: " << CritRate << endl;
    cout << "경험치 표의 칸 수: " << sizeof(expTable) / sizeof(expTable[0]) << endl;
    return 0;
}
```

**실행 결과**

```text
최대 레벨: 99
최대 경험치: 99000
치명타 확률: 0.2475
경험치 표의 칸 수: 100
```

- `constexpr` 상수는 다른 `constexpr` 상수로 계산해서 만들 수 있습니다. `MaxLevel * 1000`과 `MaxLevel / 400.0`은 컴파일러가 빌드할 때 계산합니다.
- `constexpr` 상수와 그것으로 만든 식 `MaxLevel + 1`은 배열 크기로 쓸 수 있습니다.
- `constexpr` 상수도 `const`입니다. 초기화하지 않거나 대입하면 02-8과 같은 종류의 오류가 납니다.

**실행 중에 정해지는 값은 `constexpr`이 될 수 없다**

일반 변수의 값은 실행 중에 바뀔 수 있으므로 컴파일러는 그 값을 상수로 보지 않습니다. 일반 변수로 계산한 값은 `const`에는 담을 수 있지만 `constexpr`에는 담을 수 없습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 5;
    const int Bonus = level * 10;
    constexpr int DoubleBonus = Bonus * 2;

    cout << Bonus << " " << DoubleBonus << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2131: 식이 상수로 계산되지 않았습니다.
```

- `const int Bonus = level * 10;`은 문제없습니다. `Bonus`는 실행 중에 50으로 정해지고 그 뒤로 바뀌지 않습니다.
- 오류는 `constexpr int DoubleBonus = Bonus * 2;` 줄에서 납니다. `Bonus`가 변수 `level`로 계산되어 빌드할 때는 값을 알 수 없기 때문입니다.
- `int slots[Bonus];`처럼 `Bonus`를 배열 크기로 써도 같은 오류 C2131이 납니다.

`constexpr`이라고 적어 두면 "이 값은 빌드할 때 정해진다"는 것을 컴파일러가 검사합니다. 조건에 맞지 않으면 빌드가 실패하므로, 배열 크기처럼 컴파일 시간 상수가 필요한 곳에 마음 놓고 쓸 수 있습니다.

**`#define` 상수와 비교**

C에서는 배열 크기 같은 상수를 `#define`으로 만들었습니다. `#define`은 컴파일하기 전에 글자를 바꿔 치우는 기능이라서 타입이 없고, 식을 그대로 붙여 넣기 때문에 계산 순서가 달라질 수 있습니다.

```cpp
#include <iostream>
using namespace std;

#define BONUS 10 + 5

int main()
{
    constexpr int Bonus = 10 + 5;

    cout << "매크로: " << BONUS * 2 << endl;
    cout << "constexpr: " << Bonus * 2 << endl;
    return 0;
}
```

**실행 결과**

```text
매크로: 20
constexpr: 30
```

- `BONUS * 2`는 글자 그대로 `10 + 5 * 2`로 바뀝니다. 곱셈이 먼저 계산되어 20이 됩니다.
- `Bonus`는 15라는 값을 가진 `int` 상수입니다. `Bonus * 2`는 30입니다.

| | `#define MAX_LEVEL 99` | `const int MaxLevel = 99;` | `constexpr int MaxLevel = 99;` |
|---|---|---|---|
| 처리하는 곳 | 전처리기가 글자를 치환 | 컴파일러 | 컴파일러 |
| 타입 | 없음 | 있음 | 있음 |
| 범위 | 그 줄 아래 파일 전체 | 선언한 블록 안 | 선언한 블록 안 |
| 오류 메시지에 나오는 이름 | 치환된 값 `99` | `MaxLevel` | `MaxLevel` |
| 배열 크기로 쓰기 | 가능 | 초깃값이 상수일 때만 가능 | 항상 가능 |
| 실행 중에 정해진 값으로 초기화 | 해당 없음 | 가능 | 오류 C2131 |

이 과정은 다음 기준으로 씁니다.

- 빌드할 때 값이 정해지는 상수는 `constexpr`로 선언합니다. 최대 레벨, 배열 크기, 세율 같은 값입니다.
- 실행 중에 정해지고 그 뒤로 바뀌면 안 되는 값은 `const`로 선언합니다. 입력받은 값으로 계산한 결과가 여기에 해당하며, 예는 02-12에 있습니다.
- 상수를 만들 목적으로는 `#define`을 쓰지 않습니다.

### 02-10 `string` 첫 만남

C에서 문자열은 `char` 배열이었습니다. 배열이라서 `=`로 대입할 수 없고 `==`로 비교할 수 없어서, `strcpy`, `strcmp`, `strcat` 같은 함수를 썼습니다. 배열 크기도 직접 정해야 했습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char name[20] = "Arin";
    char title[40] = "Brave ";

    printf("%s\n", name);

    strcpy(name, "Bora");
    printf("%s\n", name);

    if (strcmp(name, "Bora") == 0)
    {
        printf("Bora입니다.\n");
    }

    strcat(title, name);
    printf("%s\n", title);
    return 0;
}
```

**실행 결과**

```text
Arin
Bora
Bora입니다.
Brave Bora
```

C++ 표준 라이브러리에는 문자열을 담는 타입 `string`이 있습니다. `string` 타입의 변수를 **문자열 객체**라고 합니다. 글자들을 담고, 필요한 메모리를 스스로 관리하는 변수입니다. `string`을 쓰려면 `#include <string>`을 적습니다. 같은 프로그램을 `string`으로 쓰면 다음과 같습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";
    string title = "Brave ";

    cout << name << endl;

    name = "Bora";
    cout << name << endl;

    if (name == "Bora")
    {
        cout << "Bora입니다." << endl;
    }

    title = title + name;
    cout << title << endl;
    return 0;
}
```

**실행 결과**

```text
Arin
Bora
Bora입니다.
Brave Bora
```

| 하는 일 | C의 `char` 배열 | C++의 `string` |
|---|---|---|
| 준비 | `#include <string.h>` | `#include <string>` |
| 선언 | `char name[20] = "Arin";` | `string name = "Arin";` |
| 크기 | 직접 정함, 넘치면 메모리를 망가뜨림 | 정하지 않음, 필요한 만큼 늘어남 |
| 대입 | `strcpy(name, "Bora");` | `name = "Bora";` |
| 비교 | `strcmp(name, "Bora") == 0` | `name == "Bora"` |
| 이어 붙이기 | `strcat(title, name);` | `title = title + name;` |
| 출력 | `printf("%s", name);` | `cout << name;` |

`string`은 `int`처럼 대입하고 비교할 수 있는 문자열입니다. 기능을 하나씩 확인합니다.

**선언과 출력**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";
    string job{"Warrior"};
    string guild;

    cout << "이름: " << name << endl;
    cout << "직업: " << job << endl;
    cout << "길드: [" << guild << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin
직업: Warrior
길드: []
```

- 초깃값은 큰따옴표로 감싼 문자열 리터럴입니다. `=`와 `{}` 모두 쓸 수 있습니다.
- 초기화하지 않은 `string`은 쓰레기값이 아니라 글자가 하나도 없는 빈 문자열입니다. 그래서 대괄호 사이에 아무것도 출력되지 않았습니다. `int`와 다른 점입니다.
- `string`은 `std` 네임스페이스에 들어 있습니다. `using namespace std;`가 없으면 `std::string`이라고 적습니다.

**대입**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Arin";
    string backup = name;

    name = "Bora";
    cout << "name: " << name << endl;
    cout << "backup: " << backup << endl;

    name = "Alexandria the Great";
    cout << "name: " << name << endl;
    return 0;
}
```

**실행 결과**

```text
name: Bora
backup: Arin
name: Alexandria the Great
```

- `string backup = name;`은 글자들을 복사합니다. 그 뒤에 `name`을 바꿔도 `backup`은 `Arin` 그대로입니다.
- 처음보다 긴 문자열을 대입해도 됩니다. `string`이 필요한 만큼 메모리를 늘립니다. `char name[5]`에 긴 문자열을 `strcpy`하면 배열 밖을 덮어쓰던 것과 다릅니다.

**비교**

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string a = "Arin";
    string b = "Arin";
    string c = "arin";

    cout << boolalpha;
    cout << "a == b: " << (a == b) << endl;
    cout << "a == c: " << (a == c) << endl;
    cout << "a != c: " << (a != c) << endl;
    cout << "a == \"Arin\": " << (a == "Arin") << endl;
    return 0;
}
```

**실행 결과**

```text
a == b: true
a == c: false
a != c: true
a == "Arin": true
```

- `==`는 두 문자열의 글자가 모두 같은지 비교합니다. `a`와 `b`는 서로 다른 변수지만 내용이 같으므로 참입니다.
- 대문자와 소문자는 다른 글자입니다. `"Arin"`과 `"arin"`은 같지 않습니다.
- `string`과 문자열 리터럴도 `==`로 비교할 수 있습니다.
- 비교식을 `cout`으로 출력할 때는 괄호로 감쌉니다.

C의 `char` 배열에 `==`를 쓰면 글자가 아니라 두 배열의 주소를 비교했습니다. `string`의 `==`는 내용을 비교합니다.

**이어 붙이기**

`+`는 두 문자열을 이어 붙인 새 문자열을 만듭니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string first = "Arin";
    string last = "Kim";

    string full = first + " " + last;
    string greeting = "Hello, " + first + "!";

    cout << full << endl;
    cout << greeting << endl;
    cout << first << endl;
    return 0;
}
```

**실행 결과**

```text
Arin Kim
Hello, Arin!
Arin
```

- `first + " " + last`는 왼쪽부터 차례로 붙입니다. `string`과 문자열 리터럴을 섞어 쓸 수 있습니다.
- `+`는 새 문자열을 만들 뿐 `first`를 바꾸지 않습니다. 마지막 줄에서 `first`는 그대로 `Arin`입니다.

`+`의 양쪽 가운데 적어도 한쪽은 `string`이어야 합니다. 문자열 리터럴끼리는 더할 수 없습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "Ar" + "in";

    cout << name << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2110: '+': 두 포인터를 더할 수 없습니다.
```

- 문자열 리터럴은 `string`이 아니라 `char` 배열이고, 식에서는 첫 글자의 주소로 바뀝니다. 그래서 컴파일러는 이 식을 주소 두 개를 더하는 것으로 봅니다.
- `string first = "Ar";`을 먼저 만들고 `first + "in"`으로 쓰면 됩니다.

숫자를 문자열 뒤에 붙일 때는 `+`를 쓰지 않고 `cout << "HP: " << hp`처럼 `<<`로 이어서 출력합니다.

`string`의 길이 구하기, 자르기, 찾기, 한 줄 전체 입력받기는 Chapter 07에서 다룹니다.

### 02-11 `cin >>`으로 입력받기

C에서는 `scanf`로 키보드 입력을 받았습니다. 형식 지정자를 자료형에 맞춰 고르고, 변수 앞에 `&`를 붙이고, 경고 C4996을 끄는 줄도 넣어야 했습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int level = 0;

    printf("레벨을 입력하세요: ");
    scanf("%d", &level);
    printf("입력한 레벨: %d\n", level);
    return 0;
}
```

C++에서는 `cin`과 `>>`를 씁니다. `cin`은 키보드에서 들어오는 글자를 받아 두는 **입력 스트림**입니다. `>>`는 **스트림 추출 연산자**이고, 입력 스트림에서 값 하나를 꺼내 오른쪽 변수에 넣습니다. `cin`도 `cout`처럼 `<iostream>`에 들어 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;

    cout << "레벨을 입력하세요: ";
    cin >> level;
    cout << "입력한 레벨: " << level << endl;
    cout << "다음 레벨: " << level + 1 << endl;
    return 0;
}
```

`7`을 입력하고 `Enter`를 누른 결과입니다.

**실행 결과**

```text
레벨을 입력하세요: 7
입력한 레벨: 7
다음 레벨: 8
```

- 프로그램은 `cin >> level;`에서 멈춰 입력을 기다립니다. `Enter`를 누르면 입력한 글자 `7`이 정수 7로 바뀌어 `level`에 들어갑니다.
- 안내 문구 뒤에 `endl`을 붙이지 않았으므로 커서가 같은 줄에 남고, 입력한 값이 문구 옆에 보입니다.

화살표의 방향이 값이 흐르는 방향입니다.

```text
출력:  cout << level;      level ──▶ cout ──▶ 화면
입력:  cin >> level;       키보드 ──▶ cin ──▶ level
```

`<<`는 값이 `cout` 쪽으로 가고, `>>`는 값이 변수 쪽으로 갑니다.

| | C의 `scanf` | C++의 `cin >>` |
|---|---|---|
| 헤더 | `<stdio.h>` | `<iostream>` |
| 입력 | `scanf("%d", &level);` | `cin >> level;` |
| 형식 지정자 | 자료형에 맞춰 직접 고름 | 없음, 변수의 타입을 보고 정해짐 |
| `&` | 필요 | 필요 없음 |
| 경고 C4996 | 나옴 | 나오지 않음 |

`scanf`에서는 `double` 변수에 `%d`를 쓰거나 `&`를 빠뜨려도 빌드가 되고 실행 중에 잘못된 값이 들어갔습니다. `cin >>`은 변수의 타입에 맞는 방법으로 읽으므로 이런 실수가 생기지 않습니다. 같은 문장으로 `double`도 읽습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    double critRate = 0.0;

    cout << "치명타 확률: ";
    cin >> critRate;
    cout << "입력한 확률: " << critRate << endl;
    cout << "백분율: " << critRate * 100 << "%" << endl;
    return 0;
}
```

`0.25`를 입력한 결과입니다.

**실행 결과**

```text
치명타 확률: 0.25
입력한 확률: 0.25
백분율: 25%
```

**방향을 반대로 쓴 경우**

`cin`에 `<<`를 쓰면 빌드되지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;

    cin << level;
    cout << level << endl;
    return 0;
}
```

**빌드 오류**

```text
error C2678: 이항 '<<': 왼쪽 피연산자로 'std::istream' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
```

- `std::istream`은 `cin`의 타입입니다. "입력 스트림의 왼쪽에 쓸 수 있는 `<<`가 없다"는 뜻입니다.
- 이 메시지 아래로 참고 줄이 길게 이어집니다. 첫 줄의 연산자와 타입만 확인하고 `>>`로 고치면 됩니다.

입력받을 변수도 `int level = 0;`처럼 초기화해 둡니다. 입력이 실패했을 때 쓰레기값이 남지 않게 하기 위해서이며, 입력이 실패하는 경우는 02-14에서 다룹니다.

### 02-12 여러 값 입력

`<<`를 이어 쓰듯 `>>`도 이어 쓸 수 있습니다. 왼쪽 변수부터 차례로 값이 들어갑니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 0;
    int attack = 0;

    cout << "HP와 공격력: ";
    cin >> hp >> attack;
    cout << "HP " << hp << ", 공격력 " << attack << endl;
    return 0;
}
```

`120 15`를 한 줄에 입력한 결과입니다.

**실행 결과**

```text
HP와 공격력: 120 15
HP 120, 공격력 15
```

`120`을 입력하고 `Enter`, `15`를 입력하고 `Enter`를 눌러도 결과가 같습니다.

**실행 결과**

```text
HP와 공격력: 120
15
HP 120, 공격력 15
```

- `cin >> hp >> attack;`은 `cin >> hp;`와 `cin >> attack;`을 차례로 쓴 것과 같습니다.
- `>>`는 값을 읽기 전에 공백, 탭, 줄바꿈을 건너뜁니다. 그래서 값 사이를 공백으로 띄워도 되고 `Enter`로 나눠도 됩니다.
- 값이 모자라면 프로그램은 나머지 값이 들어올 때까지 기다립니다. 둘째 실행에서 `120`만 입력했을 때 다음 줄에서 기다린 이유입니다.

**타입이 다른 값을 한 문장으로**

`scanf("%d %lf %c", ...)`처럼 형식을 맞출 필요 없이, 변수만 순서대로 적습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;
    double critRate = 0.0;
    char grade = ' ';

    cout << "레벨, 치명타 확률, 등급: ";
    cin >> level >> critRate >> grade;

    cout << "레벨: " << level << endl;
    cout << "치명타 확률: " << critRate << endl;
    cout << "등급: " << grade << endl;
    return 0;
}
```

`7 0.25 A`를 입력한 결과입니다.

**실행 결과**

```text
레벨, 치명타 확률, 등급: 7 0.25 A
레벨: 7
치명타 확률: 0.25
등급: A
```

- 각 `>>`가 오른쪽 변수의 타입에 맞게 읽습니다. `level`에는 정수, `critRate`에는 실수, `grade`에는 문자 하나가 들어갑니다.
- `char`를 읽을 때도 앞의 공백과 줄바꿈을 건너뜁니다. C에서 `scanf(" %c", &grade);`처럼 `%c` 앞에 공백을 넣어 해결하던 문제가 `cin >>`에는 없습니다.

**값마다 안내 문구를 붙이기**

값을 하나씩 물어볼 때는 `cout`과 `cin`을 번갈아 씁니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;
    int gold = 0;

    cout << "레벨: ";
    cin >> level;
    cout << "골드: ";
    cin >> gold;

    cout << "레벨 " << level << ", 골드 " << gold << endl;
    return 0;
}
```

`7`과 `2500`을 차례로 입력한 결과입니다.

**실행 결과**

```text
레벨: 7
골드: 2500
레벨 7, 골드 2500
```

**입력받은 값으로 만든 `const`**

입력받은 값은 실행 중에 정해집니다. 이 값으로 계산한 결과를 더 바꾸지 않을 때는 `const`로 선언합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;

    cout << "레벨: ";
    cin >> level;

    const int Bonus = level * 10;
    cout << "보너스 공격력: " << Bonus << endl;
    return 0;
}
```

`5`를 입력한 결과입니다.

**실행 결과**

```text
레벨: 5
보너스 공격력: 50
```

- `Bonus`는 입력에 따라 달라지므로 빌드할 때는 값을 알 수 없습니다. `const`를 `constexpr`로 바꾸면 02-9에서 본 오류 C2131이 납니다.
- 실행 중에 정해지는 값은 `const`, 빌드할 때 정해지는 값은 `constexpr`입니다.

### 02-13 단어 입력

`string` 변수에도 `cin >>`으로 입력받습니다.

C에서는 `char name[20];`을 만들고 `scanf("%s", name);`으로 읽었습니다. 사용자가 20글자 이상 입력하면 배열 밖의 메모리를 덮어쓰는 문제가 있었습니다. `string`은 입력된 글자 수만큼 스스로 늘어나므로 크기를 정할 필요가 없고 넘칠 일도 없습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name;

    cout << "이름: ";
    cin >> name;
    cout << "환영합니다, " << name << "!" << endl;
    return 0;
}
```

`Arin`을 입력한 결과입니다.

**실행 결과**

```text
이름: Arin
환영합니다, Arin!
```

| | C | C++ |
|---|---|---|
| 변수 | `char name[20];` | `string name;` |
| 입력 | `scanf("%s", name);` | `cin >> name;` |
| 긴 입력 | 배열을 넘쳐 메모리를 망가뜨림 | 필요한 만큼 늘어남 |

**공백에서 멈춘다**

`cin >>`은 값을 공백으로 구분합니다. 그래서 `string`을 읽을 때도 공백을 만나면 멈춥니다. 한 번에 읽는 것은 단어 하나입니다. 이름과 직업을 차례로 묻는 프로그램에 `Arin Kim`을 입력해 봅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name;
    string job;

    cout << "이름: ";
    cin >> name;
    cout << "직업: ";
    cin >> job;

    cout << "이름 " << name << ", 직업 " << job << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin Kim
직업: 이름 Arin, 직업 Kim
```

- `직업: `이 출력된 뒤 프로그램이 입력을 기다리지 않고 바로 끝났습니다.
- `cin >> name;`은 공백 앞의 `Arin`만 가져갔습니다. 나머지 ` Kim`은 입력 스트림에 남아 있습니다.
- `cin >> job;`은 남아 있던 `Kim`을 읽었습니다. 읽을 것이 이미 있으므로 키보드 입력을 기다리지 않았습니다.

```text
입력한 줄:          A r i n ␣ K i m ⏎
cin >> name; 뒤:            ␣ K i m ⏎      name = "Arin"
cin >> job;  뒤:                    ⏎      job  = "Kim"
```

`scanf("%s", ...)`도 공백에서 멈췄습니다. 입력 버퍼에 남은 글자를 다음 입력이 가져가는 것도 C에서 본 동작과 같습니다.

이 성질 덕분에 한 줄에 여러 값을 적어 입력할 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name;
    int level = 0;
    int gold = 0;

    cout << "이름 레벨 골드: ";
    cin >> name >> level >> gold;

    cout << name << " Lv." << level << " " << gold << "G" << endl;
    return 0;
}
```

`Arin 7 2500`을 입력한 결과입니다.

**실행 결과**

```text
이름 레벨 골드: Arin 7 2500
Arin Lv.7 2500G
```

`Arin Kim`처럼 공백이 들어간 한 줄 전체를 문자열 하나로 받는 방법은 Chapter 07에서 다룹니다. 그때까지 예제의 이름은 공백 없는 단어로 입력합니다.

### 02-14 잘못된 입력

`int` 변수에 입력받는데 사용자가 숫자가 아닌 글자를 입력하면 어떻게 될까요? 레벨과 골드를 차례로 입력받는 프로그램으로 확인합니다. 두 변수의 처음 값은 1과 100입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 1;
    int gold = 100;

    cout << "레벨: ";
    cin >> level;
    cout << "골드: ";
    cin >> gold;

    cout << "레벨 " << level << ", 골드 " << gold << endl;
    cout << boolalpha << "입력 실패: " << cin.fail() << endl;
    return 0;
}
```

`7`과 `500`을 바르게 입력한 결과입니다.

**실행 결과**

```text
레벨: 7
골드: 500
레벨 7, 골드 500
입력 실패: false
```

레벨에 `abc`를 입력한 결과입니다.

**실행 결과**

```text
레벨: abc
골드: 레벨 0, 골드 100
입력 실패: true
```

세 가지 일이 일어났습니다.

- `level`이 0이 되었습니다. `cin >> level;`은 `abc`를 정수로 바꿀 수 없어서 읽기에 실패했고, 실패한 `>>`는 변수에 0을 넣습니다.
- 골드를 묻지 않고 지나갔습니다. `골드: ` 뒤에서 프로그램이 기다리지 않았고 `gold`는 처음 값 100 그대로입니다.
- `cin.fail()`이 `true`가 되었습니다.

읽기에 실패하면 `cin`은 **입력 실패 상태**가 됩니다. 입력 스트림이 "방금 읽기에 실패했다"는 표시를 켜 둔 상태입니다. 이 상태에서는 그 뒤의 모든 `>>`가 아무것도 읽지 않고 변수도 건드리지 않은 채 바로 끝납니다. 그래서 `cin >> gold;`가 건너뛰어졌습니다.

```text
cin >> level;   "abc"를 int로 바꿀 수 없음 → level = 0, 입력 실패 상태로 바뀜
cin >> gold;    입력 실패 상태 → 아무것도 하지 않음, gold는 100 그대로
```

`cin.fail()`은 `cin`이 입력 실패 상태인지 알려 주는 함수입니다. 구조체 멤버를 쓸 때처럼 `cin` 뒤에 점을 찍어 호출하고, 실패 상태이면 `true`, 아니면 `false`를 돌려줍니다.

**숫자로 시작하는 잘못된 입력**

레벨에 `12abc`를 입력한 결과입니다.

**실행 결과**

```text
레벨: 12abc
골드: 레벨 12, 골드 0
입력 실패: true
```

- `cin >> level;`은 숫자로 읽을 수 있는 데까지 읽습니다. `12`를 읽어 `level`에 넣고 `abc` 앞에서 멈췄습니다. 여기까지는 성공입니다.
- 남은 `abc`를 `cin >> gold;`가 읽으려다 실패했습니다. 이번에는 `gold`를 읽으려고 시도한 것이므로 `gold`에 0이 들어갔습니다.

| 입력 | `level` | `gold` | `cin.fail()` | 일어난 일 |
|---|---|---|---|---|
| `7`, `500` | 7 | 500 | `false` | 둘 다 성공 |
| `abc` | 0 | 100 | `true` | 첫 입력 실패, 둘째는 건너뜀 |
| `12abc` | 12 | 0 | `true` | 첫 입력 성공, 남은 `abc`에서 둘째 실패 |

기억할 규칙은 세 가지입니다.

- 실패한 `>>`는 그 변수에 0을 넣습니다.
- 한 번 실패하면 그 뒤의 `>>`는 모두 건너뛰고, 건너뛴 변수는 원래 값 그대로입니다.
- 읽지 못한 글자는 입력 스트림에 그대로 남습니다.

입력받을 변수를 초기화해 두면 건너뛴 변수에도 정해진 값이 들어 있으므로, 프로그램이 쓰레기값으로 움직이는 일은 없습니다. `cin.fail()`로 실패를 확인해 프로그램을 끝내는 예는 02-17에 있습니다.

입력 실패 상태를 풀고 다시 입력받는 반복은 Chapter 05에서 다룹니다.

### 02-15 C++의 구조체

C에서 배운 구조체는 C++에서도 그대로 쓸 수 있고, 세 가지가 편해집니다.

| | C | C++ |
|---|---|---|
| 타입 이름 | `struct Monster` 또는 `typedef` 필요 | 바로 `Monster` |
| 멤버 기본값 | 줄 수 없음 | `int hp = 30;`처럼 줄 수 있음 |
| 문자열 멤버 | `char name[20];`과 `strcpy` | `string name;`과 `=` |

**`struct` 예약어 없이 타입 이름 쓰기**

C에서는 구조체 변수를 선언할 때마다 `struct Monster slime;`이라고 쓰거나, `typedef`로 별명을 붙여야 했습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int hp;
    int attack;
} Monster;

int main(void)
{
    Monster slime = { "Slime", 30, 5 };
    Monster goblin;

    strcpy(goblin.name, "Goblin");
    goblin.hp = 45;
    goblin.attack = 8;

    printf("%s HP %d 공격력 %d\n", slime.name, slime.hp, slime.attack);
    printf("%s HP %d 공격력 %d\n", goblin.name, goblin.hp, goblin.attack);
    return 0;
}
```

**실행 결과**

```text
Slime HP 30 공격력 5
Goblin HP 45 공격력 8
```

C++에서는 `struct Monster { ... };`라고 정의하면 `Monster`가 곧 타입 이름입니다. `typedef`가 필요 없습니다.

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
    Monster slime{"Slime", 30, 5};
    Monster goblin;

    goblin.name = "Goblin";
    goblin.hp = 45;
    goblin.attack = 8;

    cout << slime.name << " HP " << slime.hp << " 공격력 " << slime.attack << endl;
    cout << goblin.name << " HP " << goblin.hp << " 공격력 " << goblin.attack << endl;
    return 0;
}
```

**실행 결과**

```text
Slime HP 30 공격력 5
Goblin HP 45 공격력 8
```

- `Monster slime{"Slime", 30, 5};`는 중괄호 초기화입니다. 멤버를 정의한 순서대로 `name`, `hp`, `attack`에 값이 들어갑니다. C에서 쓰던 `Monster slime = { "Slime", 30, 5 };`도 그대로 됩니다.
- 이름 멤버가 `string`이므로 `goblin.name = "Goblin";`으로 대입합니다. `strcpy`와 배열 크기 20이 사라졌습니다.
- 멤버에 접근하는 `.` 연산자는 C와 같습니다.

**멤버 기본값**

구조체 정의 안에서 멤버에 `=`로 값을 적어 두면, 변수를 만들 때 따로 값을 주지 않은 멤버가 그 값으로 초기화됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name = "Unknown";
    int hp = 30;
    int attack = 5;
};

int main()
{
    Monster a;
    Monster b{"Goblin", 45, 8};
    Monster c{"Slime"};

    cout << a.name << " HP " << a.hp << " 공격력 " << a.attack << endl;
    cout << b.name << " HP " << b.hp << " 공격력 " << b.attack << endl;
    cout << c.name << " HP " << c.hp << " 공격력 " << c.attack << endl;
    return 0;
}
```

**실행 결과**

```text
Unknown HP 30 공격력 5
Goblin HP 45 공격력 8
Slime HP 30 공격력 5
```

| 선언 | `name` | `hp` | `attack` |
|---|---|---|---|
| `Monster a;` | 기본값 `Unknown` | 기본값 30 | 기본값 5 |
| `Monster b{"Goblin", 45, 8};` | `Goblin` | 45 | 8 |
| `Monster c{"Slime"};` | `Slime` | 기본값 30 | 기본값 5 |

- 값을 하나도 주지 않은 `a`는 모든 멤버가 기본값입니다. C에서는 `Monster a;`의 `hp`가 쓰레기값이었습니다.
- 중괄호에 적은 값은 앞 멤버부터 채워지고, 값을 주지 않은 뒤쪽 멤버는 기본값이 됩니다.

기본값을 적지 않은 숫자 멤버는 C와 마찬가지로 쓰레기값입니다. 이런 구조체는 빈 중괄호로 모든 멤버를 0으로 만들 수 있습니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;
};

int main()
{
    Vec2 origin{};
    Vec2 pos{3, 4};

    cout << "origin: " << origin.x << ", " << origin.y << endl;
    cout << "pos: " << pos.x << ", " << pos.y << endl;
    return 0;
}
```

**실행 결과**

```text
origin: 0, 0
pos: 3, 4
```

**구조체 대입**

구조체 변수끼리 `=`로 대입하면 모든 멤버가 복사됩니다. `string` 멤버도 글자까지 복사되어, 두 변수는 서로 영향을 주지 않습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name = "Unknown";
    int hp = 30;
    int attack = 5;
};

int main()
{
    Monster slime{"Slime", 30, 5};
    Monster king = slime;

    king.name = "KingSlime";
    king.hp = 300;

    cout << slime.name << " HP " << slime.hp << " 공격력 " << slime.attack << endl;
    cout << king.name << " HP " << king.hp << " 공격력 " << king.attack << endl;
    return 0;
}
```

**실행 결과**

```text
Slime HP 30 공격력 5
KingSlime HP 300 공격력 5
```

- `Monster king = slime;`으로 세 멤버가 모두 복사되었습니다. 바꾸지 않은 `attack`은 5 그대로입니다.
- `king`의 이름과 HP를 바꿔도 `slime`은 달라지지 않습니다.

구조체 멤버에도 `cin >>`으로 바로 입력받을 수 있습니다. `cin >> slime.name >> slime.hp;`처럼 씁니다.

구조체 안에 함수를 넣는 방법은 Chapter 11에서 다룹니다.

### 02-16 `using` 별칭

C에서는 `typedef`로 자료형에 새 이름을 붙였습니다.

```c
typedef long long Gold;
```

C++에서는 `using`으로 같은 일을 합니다. 이렇게 붙인 새 이름을 **타입 별칭**이라고 합니다. 이미 있는 타입을 가리키는 또 하나의 이름입니다.

```cpp
using Gold = long long;
```

```text
using  Gold  =  long long ;
        │           └─ 원래 타입
        └───────────── 새 이름
```

`typedef long long Gold;`는 원래 타입이 먼저 나오고 새 이름이 뒤에 나옵니다. `using Gold = long long;`은 변수를 초기화하는 문장처럼 "`Gold`는 `long long`이다"라고 왼쪽에서 오른쪽으로 읽힙니다.

```cpp
#include <iostream>
using namespace std;

using Gold = long long;

int main()
{
    Gold price = 1'500'000;
    Gold wallet = 5'000'000'000;

    wallet = wallet - price;

    cout << "가격: " << price << endl;
    cout << "남은 골드: " << wallet << endl;
    cout << "sizeof(Gold): " << sizeof(Gold) << endl;
    return 0;
}
```

**실행 결과**

```text
가격: 1500000
남은 골드: 4998500000
sizeof(Gold): 8
```

- `Gold`로 선언한 변수는 `long long` 변수입니다. 크기가 8바이트이고 `int`에 담기지 않는 50억도 담습니다.
- 변수의 타입을 `Gold`라고 적으면 "이 값은 골드"라는 뜻이 드러납니다. 나중에 골드의 타입을 바꿀 때는 `using` 한 줄만 고치면 됩니다.

별칭은 새 타입을 만드는 것이 아닙니다. `Gold`와 `long long`은 같은 타입이라서 서로 섞어 쓸 수 있습니다.

```cpp
#include <iostream>
using namespace std;

using Gold = long long;
using Level = int;

int main()
{
    Level level = 12;
    Gold reward = 250'000;
    long long total = reward * level;
    Gold bonus = total / 2;

    cout << "보상 합계: " << total << endl;
    cout << "보너스: " << bonus << endl;
    return 0;
}
```

**실행 결과**

```text
보상 합계: 3000000
보너스: 1500000
```

| | C의 `typedef` | C++의 `using` |
|---|---|---|
| 모양 | `typedef long long Gold;` | `using Gold = long long;` |
| 순서 | 원래 타입, 새 이름 | 새 이름 `=` 원래 타입 |
| C++에서 | 그대로 쓸 수 있음 | 이 과정에서 쓰는 모양 |

`using namespace std;`의 `using`과 예약어는 같지만 하는 일이 다릅니다. `using 이름 = 타입;`처럼 `=`가 있으면 타입 별칭입니다.

### 02-17 종합: 캐릭터 생성

이름, 직업 문자, 레벨, 치명타 확률을 입력받아 캐릭터를 만들고 정보를 출력하는 프로그램입니다.

- 캐릭터의 정보는 멤버 기본값이 있는 `Player` 구조체에 담습니다.
- 게임 규칙에 해당하는 숫자는 `constexpr` 상수로 둡니다.
- 골드는 타입 별칭 `Gold`로 선언합니다.
- 입력이 잘못되면 `cin.fail()`로 확인해 프로그램을 끝냅니다.
- 출력은 Chapter 01의 `setw`, `fixed`, `setprecision`과 `boolalpha`로 맞춥니다.

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

using Gold = long long;

constexpr int MaxLevel = 99;
constexpr int BaseHp = 100;
constexpr int HpPerLevel = 20;
constexpr int DungeonLevel = 10;
constexpr Gold StartGold = 1'000;
constexpr Gold GoldPerLevel = 250'000;

struct Player
{
    string name = "Noname";
    char job = 'W';
    int level = 1;
    int hp = BaseHp;
    int maxHp = BaseHp;
    double critRate = 0.05;
    Gold gold = StartGold;
    bool isAlive = true;
    bool canEnterDungeon = false;
};

int main()
{
    Player player;

    cout << "===== 캐릭터 생성 =====" << endl;
    cout << "이름: ";
    cin >> player.name;
    cout << "직업 W 또는 M: ";
    cin >> player.job;
    cout << "레벨: ";
    cin >> player.level;
    cout << "치명타 확률: ";
    cin >> player.critRate;

    if (cin.fail())
    {
        cout << "입력이 올바르지 않아 캐릭터를 만들지 못했습니다." << endl;
        return 1;
    }

    if (player.level > MaxLevel)
    {
        player.level = MaxLevel;
    }

    string jobName = "전사";
    if (player.job == 'M')
    {
        jobName = "마법사";
    }

    player.maxHp = BaseHp + HpPerLevel * (player.level - 1);
    player.hp = player.maxHp;
    player.gold = StartGold + GoldPerLevel * player.level;
    if (player.level >= DungeonLevel)
    {
        player.canEnterDungeon = true;
    }

    const string title = jobName + " " + player.name;

    cout << endl;
    cout << "===== 캐릭터 정보 =====" << endl;
    cout << title << endl;
    cout << player.name << " HP " << player.hp << "/" << player.maxHp << endl;
    cout << "레벨       : " << setw(10) << player.level << endl;
    cout << fixed << setprecision(1);
    cout << "치명타 확률: " << setw(9) << player.critRate * 100 << "%" << endl;
    cout << "골드       : " << setw(10) << player.gold << endl;
    cout << boolalpha;
    cout << "생존       : " << setw(10) << player.isAlive << endl;
    cout << "던전 입장  : " << setw(10) << player.canEnterDungeon << endl;
    return 0;
}
```

`Arin`, `W`, `12`, `0.25`를 차례로 입력한 결과입니다.

**실행 결과**

```text
===== 캐릭터 생성 =====
이름: Arin
직업 W 또는 M: W
레벨: 12
치명타 확률: 0.25

===== 캐릭터 정보 =====
전사 Arin
Arin HP 320/320
레벨       :         12
치명타 확률:      25.0%
골드       :    3001000
생존       :       true
던전 입장  :       true
```

`Bora`, `M`, `3`, `0.4`를 입력한 결과입니다.

**실행 결과**

```text
===== 캐릭터 생성 =====
이름: Bora
직업 W 또는 M: M
레벨: 3
치명타 확률: 0.4

===== 캐릭터 정보 =====
마법사 Bora
Bora HP 140/140
레벨       :          3
치명타 확률:      40.0%
골드       :     751000
생존       :       true
던전 입장  :      false
```

레벨에 `abc`를 입력한 결과입니다.

**실행 결과**

```text
===== 캐릭터 생성 =====
이름: Arin
직업 W 또는 M: W
레벨: abc
치명타 확률: 입력이 올바르지 않아 캐릭터를 만들지 못했습니다.
```

코드에서 확인할 부분은 다음과 같습니다.

- **상수와 별칭.** `MaxLevel`, `BaseHp` 같은 규칙 값은 `main` 밖에 `constexpr`로 선언했습니다. 구조체의 멤버 기본값 `int hp = BaseHp;`에도 이 상수를 씁니다. `GoldPerLevel`은 `Gold` 타입이라서 `GoldPerLevel * player.level`의 결과도 `long long`입니다.
- **멤버 기본값.** `Player player;`만 선언해도 모든 멤버에 값이 들어 있습니다. 입력받지 않는 `isAlive`와 `canEnterDungeon`은 기본값에서 출발합니다.
- **멤버에 바로 입력.** `cin >> player.name;`처럼 구조체 멤버를 `>>`의 오른쪽에 적습니다. `job`은 `char`라서 문자 하나를 읽습니다.
- **입력 실패 검사.** 네 값을 모두 읽은 뒤 `cin.fail()`을 한 번 확인합니다. 셋째 실행에서 `abc`가 들어오자 레벨 읽기가 실패했고, 치명타 확률은 묻는 문구만 출력된 채 건너뛰어졌습니다. `main`에서 `return 1;`로 끝내면 프로그램이 거기서 종료됩니다.
- **`string` 대입과 이어 붙이기.** `jobName`은 `"전사"`로 시작해 직업 문자가 `M`일 때 `"마법사"`로 바뀝니다. `title`은 `+`로 만든 뒤 바꾸지 않으므로 `const`로 선언했습니다. 입력받은 이름으로 만들어지므로 `constexpr`은 될 수 없습니다.
- **`bool` 플래그.** `canEnterDungeon`은 `false`에서 시작해 레벨이 10 이상일 때만 `true`가 됩니다. `boolalpha`를 보낸 뒤라 `true`와 `false`로 출력됩니다. `setw`는 글자로 출력되는 `bool`에도 적용됩니다.
- **출력 형식.** `setw(10)`은 바로 다음 값 하나에만 적용되어 숫자를 오른쪽으로 맞춥니다. `fixed`와 `setprecision(1)`은 계속 적용되어 `25.0`처럼 소수 첫째 자리까지 나옵니다. 그 뒤에 출력하는 골드는 정수라서 영향을 받지 않습니다.

## 연습문제

입력이 있는 문제는 안내 문구를 출력하지 않고 바로 입력받습니다. 크기가 나오는 출력은 Visual Studio x64 기준입니다.

### 쉬움

#### 1. 자료형 크기 출력

`bool`, `char`, `int`, `double`, `long long`의 크기를 `sizeof`로 구해 한 줄에 하나씩 출력하세요.

**입력 예**

없음

**출력 예**

```text
bool: 1
char: 1
int: 4
double: 8
long long: 8
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "bool: " << sizeof(bool) << endl;
    cout << "char: " << sizeof(char) << endl;
    cout << "int: " << sizeof(int) << endl;
    cout << "double: " << sizeof(double) << endl;
    cout << "long long: " << sizeof(long long) << endl;
    return 0;
}
```

`bool`은 참과 거짓만 담으므로 1바이트입니다.

</details>

#### 2. 축소 변환 오류 고치기

아래 코드는 빌드되지 않습니다. 오류가 나는 줄을 찾고, 값이 사라지지 않도록 그 변수의 타입만 바꿔서 출력 예와 같은 결과가 나오게 하세요.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level{7};
    int damage{12.5};
    char grade{65};
    char code{1000};
    double rate{3};

    cout << level << endl;
    cout << damage << endl;
    cout << grade << endl;
    cout << code << endl;
    cout << rate << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
7
12.5
A
1000
3
```

<details><summary>정답</summary>

오류 C2397이 나는 줄은 `int damage{12.5};`와 `char code{1000};`입니다. 12.5는 `int`에 담으면 소수점 아래가 사라지고, 1000은 1바이트인 `char`에 담기지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level{7};
    double damage{12.5};
    char grade{65};
    int code{1000};
    double rate{3};

    cout << level << endl;
    cout << damage << endl;
    cout << grade << endl;
    cout << code << endl;
    cout << rate << endl;
    return 0;
}
```

`char grade{65};`와 `double rate{3};`은 값이 사라지지 않으므로 축소 변환이 아닙니다.

</details>

#### 3. `auto`가 정한 타입

아래 프로그램의 출력을 실행하지 않고 예상해 보세요. 각 변수의 타입도 말해 보세요.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto a = 10;
    auto b = 2.5;
    auto c = 'C';
    auto d = true;
    auto e = 2.5f;
    auto f = 10LL;
    auto g = 7 / 2;

    cout << sizeof(a) << " " << sizeof(b) << " " << sizeof(c) << " ";
    cout << sizeof(d) << " " << sizeof(e) << " " << sizeof(f) << endl;
    cout << g << endl;
    return 0;
}
```

**입력 예**

없음

<details><summary>정답</summary>

**실행 결과**

```text
4 8 1 1 4 8
3
```

| 변수 | 타입 | 크기 |
|---|---|---|
| `a` | `int` | 4 |
| `b` | `double` | 8 |
| `c` | `char` | 1 |
| `d` | `bool` | 1 |
| `e` | `float` | 4 |
| `f` | `long long` | 8 |
| `g` | `int` | 4 |

`7 / 2`는 정수끼리의 나눗셈이라 결과가 `int` 3이고, `g`의 타입도 `int`입니다.

</details>

#### 4. `constexpr` 상수 계산

최대 레벨 50과 레벨당 필요 경험치 1200을 `constexpr` 상수로 선언하고, 둘을 곱한 값도 `constexpr` 상수로 만들어 출력하세요.

**입력 예**

없음

**출력 예**

```text
만렙까지 필요한 경험치: 60000
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    constexpr int MaxLevel = 50;
    constexpr int ExpPerLevel = 1'200;
    constexpr int TotalExp = MaxLevel * ExpPerLevel;

    cout << "만렙까지 필요한 경험치: " << TotalExp << endl;
    return 0;
}
```

`constexpr` 상수끼리 계산한 값은 빌드할 때 정해지므로 다시 `constexpr`로 받을 수 있습니다.

</details>

#### 5. 여러 값 입력

이름, HP, 공격력, 치명타 확률을 한 문장의 `cin`으로 입력받아 출력 예처럼 출력하세요.

**입력 예**

```text
Bora 90 22 0.3
```

**출력 예**

```text
Bora HP 90/90
공격력: 22
치명타 확률: 0.3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name;
    int hp = 0;
    int attack = 0;
    double critRate = 0.0;

    cin >> name >> hp >> attack >> critRate;

    cout << name << " HP " << hp << "/" << hp << endl;
    cout << "공격력: " << attack << endl;
    cout << "치명타 확률: " << critRate << endl;
    return 0;
}
```

`>>`는 오른쪽 변수의 타입에 맞게 읽으므로 문자열, 정수, 실수를 한 문장으로 받을 수 있습니다.

</details>

### 보통

#### 6. 플레이 시간 변환

플레이 시간을 초 단위 정수로 입력받아 시간, 분, 초로 바꿔 출력하세요. 1분의 초 수와 1시간의 초 수는 `constexpr` 상수로 선언하고, 1시간의 초 수는 1분의 초 수로 계산합니다.

**입력 예**

```text
3725
```

**출력 예**

```text
1시간 2분 5초
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    constexpr int SecPerMin = 60;
    constexpr int SecPerHour = SecPerMin * 60;

    int total = 0;

    cin >> total;

    const int Hours = total / SecPerHour;
    const int Minutes = total % SecPerHour / SecPerMin;
    const int Seconds = total % SecPerMin;

    cout << Hours << "시간 " << Minutes << "분 " << Seconds << "초" << endl;
    return 0;
}
```

`SecPerMin`과 `SecPerHour`는 빌드할 때 정해지므로 `constexpr`입니다. `Hours`, `Minutes`, `Seconds`는 입력받은 값으로 계산하므로 `const`입니다.

</details>

#### 7. 공백이 들어간 입력

아래 프로그램에 `Dark Knight 30 500`을 입력하면 무엇이 출력되는지 예상하고, 그렇게 되는 이유를 설명하세요.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string job;
    int level = 1;
    int gold = 50;

    cin >> job >> level >> gold;

    cout << "직업: " << job << endl;
    cout << "레벨: " << level << endl;
    cout << "골드: " << gold << endl;
    cout << boolalpha << "입력 실패: " << cin.fail() << endl;
    return 0;
}
```

**입력 예**

```text
Dark Knight 30 500
```

<details><summary>정답</summary>

**실행 결과**

```text
직업: Dark
레벨: 0
골드: 50
입력 실패: true
```

- `cin >> job`은 공백 앞의 `Dark`만 읽습니다.
- `cin >> level`은 남아 있는 `Knight`를 정수로 읽으려다 실패합니다. 실패한 `>>`는 변수에 0을 넣으므로 `level`은 0이 됩니다.
- `cin`이 입력 실패 상태가 되었으므로 `cin >> gold`는 건너뛰고, `gold`는 처음 값 50 그대로입니다.

직업을 `DarkKnight`처럼 공백 없이 입력하면 세 값이 모두 바르게 들어갑니다.

</details>

#### 8. 정예 몬스터 만들기

이름, HP, 공격력을 멤버로 가진 `Monster` 구조체를 만드세요. 공격력의 기본값은 5입니다. 이름과 HP를 입력받아 몬스터를 하나 만들고, 그 몬스터를 복사해 정예 몬스터를 만드세요. 정예 몬스터는 이름 앞에 `Elite`가 붙고 HP는 3배, 공격력은 2배입니다. 두 몬스터를 출력하세요.

**입력 예**

```text
Goblin 45
```

**출력 예**

```text
Goblin HP 45 공격력 5
EliteGoblin HP 135 공격력 10
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp = 0;
    int attack = 5;
};

int main()
{
    Monster base;

    cin >> base.name >> base.hp;

    Monster elite = base;
    elite.name = "Elite" + base.name;
    elite.hp = base.hp * 3;
    elite.attack = base.attack * 2;

    cout << base.name << " HP " << base.hp << " 공격력 " << base.attack << endl;
    cout << elite.name << " HP " << elite.hp << " 공격력 " << elite.attack << endl;
    return 0;
}
```

`Monster elite = base;`는 `string` 멤버까지 복사하므로, `elite`의 이름을 바꿔도 `base`의 이름은 `Goblin` 그대로입니다.

</details>

### 어려움

#### 9. 상점 영수증

아이템 세 개의 이름, 단가, 개수를 한 줄에 하나씩 입력받아 영수증을 출력하세요.

- 아이템은 `Item` 구조체의 배열에 담습니다.
- 금액은 타입 별칭 `Gold`로 선언합니다. `Gold`는 `long long`입니다.
- 세율 0.1은 `constexpr double` 상수로 선언합니다.
- 이름은 폭 8에 왼쪽 정렬, 단가는 폭 8, 개수는 폭 5, 금액은 폭 8에 오른쪽 정렬입니다.
- 세금과 최종 합계는 소수 첫째 자리까지 출력합니다.

**입력 예**

```text
Potion 50 3
Elixir 200 1
Sword 300 2
```

**출력 예**

```text
Item       Price  Qty   Total
Potion        50    3     150
Elixir       200    1     200
Sword        300    2     600
=============================
Subtotal                  950
Tax                      95.0
Total                  1045.0
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
#include <string>
using namespace std;

using Gold = long long;

constexpr int ItemCount = 3;
constexpr int LineWidth = 29;
constexpr double TaxRate = 0.1;

struct Item
{
    string name;
    Gold price = 0;
    int count = 0;
};

int main()
{
    Item items[ItemCount];
    Gold subtotal = 0;

    for (int i = 0; i < ItemCount; i++)
    {
        cin >> items[i].name >> items[i].price >> items[i].count;
    }

    cout << left << setw(8) << "Item" << right << setw(8) << "Price" << setw(5) << "Qty" << setw(8) << "Total" << endl;
    for (int i = 0; i < ItemCount; i++)
    {
        const Gold LineTotal = items[i].price * items[i].count;

        subtotal += LineTotal;
        cout << left << setw(8) << items[i].name << right << setw(8) << items[i].price;
        cout << setw(5) << items[i].count << setw(8) << LineTotal << endl;
    }

    for (int i = 0; i < LineWidth; i++)
    {
        cout << "=";
    }
    cout << endl;

    const double Tax = subtotal * TaxRate;

    cout << left << setw(21) << "Subtotal" << right << setw(8) << subtotal << endl;
    cout << fixed << setprecision(1);
    cout << left << setw(21) << "Tax" << right << setw(8) << Tax << endl;
    cout << left << setw(21) << "Total" << right << setw(8) << subtotal + Tax << endl;
    return 0;
}
```

- `ItemCount`가 `constexpr`이라서 배열 크기와 반복 횟수에 함께 씁니다.
- `Item items[ItemCount];`로 만든 배열의 각 칸은 멤버 기본값으로 초기화됩니다.
- `LineTotal`과 `Tax`는 입력에 따라 달라지므로 `const`입니다.
- `subtotal`은 정수라서 `fixed`를 보내기 전후와 상관없이 `950`으로 나오고, `double`인 세금과 합계만 소수 첫째 자리까지 나옵니다.

</details>

#### 10. C 캐릭터 프로그램을 C++로 바꾸기

아래 C 프로그램은 이름, HP, 받은 피해를 입력받아 전투 뒤의 상태를 출력합니다. 같은 입력에 같은 출력을 내는 C++ 프로그램으로 바꾸세요.

- `#define` 상수는 `constexpr` 상수로 바꿉니다.
- `typedef struct`는 `struct`로 바꾸고, `main`에서 대입하던 처음 값은 멤버 기본값으로 옮깁니다.
- `char` 배열은 `string`으로, `strcpy`와 `strcmp`는 `=`와 `==`로 바꿉니다.
- `int is_alive`는 `bool`로 바꾸고 `boolalpha`로 출력합니다.
- `scanf`와 `printf`는 `cin`과 `cout`으로 바꿉니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

#define MAX_HP 200
#define POTION_HEAL 30
#define DANGER_HP 50

typedef struct
{
    char name[20];
    char job[20];
    int hp;
    int potions;
    int is_alive;
} Player;

int main(void)
{
    Player p;
    int damage;

    scanf("%s %d %d", p.name, &p.hp, &damage);
    strcpy(p.job, "Mage");
    p.potions = 2;
    p.is_alive = 1;

    if (strcmp(p.name, "Arin") == 0)
    {
        strcpy(p.job, "Warrior");
    }
    if (p.hp > MAX_HP)
    {
        p.hp = MAX_HP;
    }

    p.hp = p.hp - damage;
    if (p.hp <= 0)
    {
        p.hp = 0;
        p.is_alive = 0;
    }
    else if (p.hp < DANGER_HP)
    {
        p.hp = p.hp + POTION_HEAL;
        p.potions = p.potions - 1;
    }

    printf("[%s] %s\n", p.job, p.name);
    printf("HP %d/%d\n", p.hp, MAX_HP);
    printf("물약 %d개\n", p.potions);
    printf("생존: %s\n", p.is_alive ? "true" : "false");
    return 0;
}
```

**입력 예 1**

```text
Arin 120 85
```

**출력 예 1**

```text
[Warrior] Arin
HP 65/200
물약 1개
생존: true
```

**입력 예 2**

```text
Bora 90 120
```

**출력 예 2**

```text
[Mage] Bora
HP 0/200
물약 2개
생존: false
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

constexpr int MaxHp = 200;
constexpr int PotionHeal = 30;
constexpr int DangerHp = 50;

struct Player
{
    string name;
    string job = "Mage";
    int hp = 0;
    int potions = 2;
    bool isAlive = true;
};

int main()
{
    Player p;
    int damage = 0;

    cin >> p.name >> p.hp >> damage;

    if (p.name == "Arin")
    {
        p.job = "Warrior";
    }
    if (p.hp > MaxHp)
    {
        p.hp = MaxHp;
    }

    p.hp = p.hp - damage;
    if (p.hp <= 0)
    {
        p.hp = 0;
        p.isAlive = false;
    }
    else if (p.hp < DangerHp)
    {
        p.hp = p.hp + PotionHeal;
        p.potions = p.potions - 1;
    }

    cout << "[" << p.job << "] " << p.name << endl;
    cout << "HP " << p.hp << "/" << MaxHp << endl;
    cout << "물약 " << p.potions << "개" << endl;
    cout << boolalpha << "생존: " << p.isAlive << endl;
    return 0;
}
```

| C | C++ |
|---|---|
| `#define MAX_HP 200` | `constexpr int MaxHp = 200;` |
| `typedef struct { ... } Player;` | `struct Player { ... };` |
| `strcpy(p.job, "Mage");`, `p.potions = 2;`, `p.is_alive = 1;` | 멤버 기본값 `string job = "Mage";`, `int potions = 2;`, `bool isAlive = true;` |
| `char name[20];` | `string name;` |
| `strcmp(p.name, "Arin") == 0` | `p.name == "Arin"` |
| `int is_alive`와 `? :`로 고른 글자 | `bool isAlive`와 `boolalpha` |
| `scanf("%s %d %d", p.name, &p.hp, &damage);` | `cin >> p.name >> p.hp >> damage;` |

- 멤버 기본값 덕분에 `Player p;`만 선언해도 직업, 물약, 생존 여부가 정해져 있습니다. `main`에서 값을 채우던 세 줄이 사라집니다.
- `string`은 크기를 정하지 않으므로 20글자가 넘는 이름이 들어와도 메모리를 망가뜨리지 않습니다.

</details>

---

[<< 이전 문서](./01-output.md) / [다음 문서 >>](./03-operators.md)

[상위 문서로 돌아가기](./README.md)
