# Chapter 04 조건문

## 학습 목표

- 조건식이 `bool`로 바뀌는 규칙을 말하고, `if (hp)`와 `if (hp > 0)`의 차이를 설명할 수 있다.
- `string`을 `==`, `<`로 비교해 분기할 수 있다.
- `if (cin >> n)`으로 입력 성공 여부에 따라 분기할 수 있다.
- 초기화 구문이 있는 `if`와 `switch`로 변수의 범위를 조건문 안으로 좁힐 수 있다.
- C의 `enum`이 가진 문제를 설명하고 `enum class`를 정의해 `타입::값`으로 쓸 수 있다.
- `enum class`와 정수를 `static_cast`로 바꾸고 `switch`에서 사용할 수 있다.
- `case` 안에서 변수를 선언할 때 생기는 오류를 고치고, 의도한 fall-through를 `[[fallthrough]]`로 표시할 수 있다.
- 조건 연산자의 두 결과가 같은 타입이어야 하는 이유를 설명할 수 있다.

## 본문

### 04-1 C와 같은 것

`if`, `else if`, `else`, 중첩 `if`, 조건 연산자 `? :`, `switch`는 C에서 쓰던 문법 그대로 C++에서도 씁니다. 실행 순서도 같습니다. 달라지는 것은 입력과 출력을 `cin`, `cout`으로 한다는 점뿐입니다.

아래 프로그램은 점수와 메뉴 번호를 입력받아 C에서 배운 조건문을 한 번씩 씁니다. `85 2`를 입력합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int score;
    int menu;

    cout << "점수와 메뉴 번호: ";
    cin >> score >> menu;

    if (score >= 90)
    {
        cout << "등급: A" << endl;
    }
    else if (score >= 70)
    {
        cout << "등급: B" << endl;
    }
    else
    {
        cout << "등급: C" << endl;
    }

    if (score >= 60)
    {
        if (score == 100)
        {
            cout << "만점으로 합격" << endl;
        }
        else
        {
            cout << "합격" << endl;
        }
    }

    cout << "보상: " << (score >= 60 ? 100 : 10) << " 골드" << endl;

    switch (menu)
    {
    case 1:
        cout << "게임을 시작합니다." << endl;
        break;
    case 2:
        cout << "설정을 엽니다." << endl;
        break;
    default:
        cout << "잘못된 번호입니다." << endl;
        break;
    }

    return 0;
}
```

**실행 결과**

```text
점수와 메뉴 번호: 85 2
등급: B
합격
보상: 100 골드
설정을 엽니다.
```

- `85`는 `score >= 90`에서 거짓, `score >= 70`에서 참이므로 `등급: B`만 출력됩니다. 위에서부터 검사해 처음 참인 갈래 하나만 실행합니다.
- 바깥 `if (score >= 60)`이 참이라 안쪽 `if`를 검사하고, 100이 아니므로 `합격`을 출력합니다.
- 조건 연산자는 `cout`의 `<<`와 함께 쓸 때 괄호로 묶습니다.
- `menu`가 2이므로 `case 2:`로 가서 한 줄을 출력하고 `break`로 `switch`를 빠져나옵니다.

| 형태 | 쓰는 때 |
|---|---|
| `if` | 조건이 참일 때만 할 일이 있을 때 |
| `if` / `else` | 참과 거짓에 따라 둘 중 하나를 할 때 |
| `if` / `else if` / `else` | 여러 조건 가운데 처음 맞는 하나를 할 때 |
| 중첩 `if` | 어떤 조건이 참인 경우 안에서 다시 나눌 때 |
| `? :` | 조건에 따라 두 값 중 하나를 고를 때 |
| `switch` / `case` / `break` / `default` | 값 하나가 정해진 후보 가운데 어느 것인지에 따라 나눌 때 |

C++에서 조건문에 새로 생기는 것은 다음과 같습니다.

| C에서 하던 방식 | C++에서 달라지는 점 | 절 |
|---|---|---|
| 조건식의 결과는 `int` 1 또는 0 | 조건식은 `bool`로 바뀐다 | 04-2 |
| `strcmp(a, b) == 0` | `string`은 `==`, `<`로 비교한다 | 04-3 |
| `scanf`의 반환값 검사 | `if (cin >> n)` | 04-4 |
| 조건에만 쓰는 변수를 `if` 앞에 선언 | 초기화 구문이 있는 `if`, `switch` | 04-6, 04-13 |
| `enum` | `enum class` | 04-7 \~ 04-10 |
| `break`를 일부러 뺀 `case`에 주석 | `[[fallthrough]]` | 04-12 |

### 04-2 조건식은 `bool`

`if`의 괄호 안에 쓴 식은 `bool`로 바뀐 다음 검사됩니다. Chapter 03의 변환 규칙이 그대로 적용됩니다.

| 조건 자리에 온 값 | 바뀐 결과 |
|---|---|
| 정수 `0` | `false` |
| 실수 `0.0` | `false` |
| 아무것도 가리키지 않는 포인터 `NULL` | `false` |
| 그 밖의 모든 값 | `true` |

`static_cast<bool>`로 직접 바꿔서 출력해 보면 조건 자리에서 일어나는 일을 볼 수 있습니다.

```cpp
#include <iostream>
#include <cstdlib>
using namespace std;

int main()
{
    int hp = 0;
    int gold = -50;
    double rate = 0.0;
    int* target = NULL;

    cout << boolalpha;
    cout << "hp 0      -> " << static_cast<bool>(hp) << endl;
    cout << "gold -50  -> " << static_cast<bool>(gold) << endl;
    cout << "rate 0.0  -> " << static_cast<bool>(rate) << endl;
    cout << "target    -> " << static_cast<bool>(target) << endl;

    if (gold)
    {
        cout << "gold는 0이 아닙니다." << endl;
    }

    if (!hp)
    {
        cout << "hp는 0입니다." << endl;
    }

    return 0;
}
```

**실행 결과**

```text
hp 0      -> false
gold -50  -> true
rate 0.0  -> false
target    -> false
gold는 0이 아닙니다.
hp는 0입니다.
```

- 0, `0.0`, `NULL`만 `false`가 되고 나머지는 모두 `true`입니다. 음수 `-50`도 0이 아니므로 `true`입니다.
- `if (gold)`는 `if (gold != 0)`과 같고, `if (!hp)`는 `if (hp == 0)`과 같습니다.
- `int* target`처럼 `*`를 자료형 쪽에 붙여 쓴 것은 C의 `int *target`과 같은 선언입니다.

포인터가 비어 있는지 검사할 때 쓰는 `nullptr`은 Chapter 09에서 다룹니다.

**`if (hp)`와 `if (hp > 0)`**

두 조건은 `hp`가 0 이상일 때는 같은 결과를 냅니다. 음수일 때 달라집니다. HP 30인 몬스터가 50의 피해를 받은 경우입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 30;
    hp -= 50;

    cout << "hp: " << hp << endl;

    if (hp)
    {
        cout << "if (hp)     : 살아 있음" << endl;
    }
    else
    {
        cout << "if (hp)     : 쓰러짐" << endl;
    }

    if (hp > 0)
    {
        cout << "if (hp > 0) : 살아 있음" << endl;
    }
    else
    {
        cout << "if (hp > 0) : 쓰러짐" << endl;
    }

    return 0;
}
```

**실행 결과**

```text
hp: -20
if (hp)     : 살아 있음
if (hp > 0) : 쓰러짐
```

- `hp`는 -20입니다. 0이 아니므로 `if (hp)`는 참이 되어 쓰러진 몬스터를 살아 있다고 판단합니다.
- `if (hp > 0)`은 비교의 결과인 `false`를 검사하므로 올바르게 판단합니다.

수를 검사할 때는 `hp > 0`, `count == 0`처럼 비교식을 적습니다. 무엇과 비교하는지가 코드에 드러나고, 음수 같은 경우를 놓치지 않습니다.

**`bool` 변수는 그대로 쓴다**

`bool` 변수는 이미 참 또는 거짓이므로 비교 없이 조건 자리에 씁니다.

```cpp
bool isAlive = true;

if (isAlive == true)    // 동작은 하지만 == true는 필요 없음
{
}

if (isAlive)            // 살아 있다면
{
}

if (!isAlive)           // 살아 있지 않다면
{
}
```

`isAlive == true`의 결과는 `isAlive`와 똑같은 `bool` 값입니다. 같은 값을 한 번 더 만들 뿐이므로 `if (isAlive)`로 씁니다. 변수 이름을 `isAlive`, `hasKey`, `canAttack`처럼 지어 두면 `if (hasKey)`를 "열쇠가 있다면"으로 그대로 읽을 수 있습니다.

`== true`는 `bool`이 아닌 값에 쓰면 틀린 결과를 냅니다. 포션이 3개 있는 경우입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int potionCount = 3;

    if (potionCount == true)
    {
        cout << "== true : 포션이 있습니다." << endl;
    }
    else
    {
        cout << "== true : 포션이 없습니다." << endl;
    }

    if (potionCount > 0)
    {
        cout << "> 0     : 포션이 있습니다." << endl;
    }

    return 0;
}
```

빌드하면 경고가 하나 나옵니다.

```text
warning C4805: '==': 연산에 'int' 형식과 'bool' 형식을 함께 사용하는 것은 안전하지 않습니다.
```

**실행 결과**

```text
== true : 포션이 없습니다.
> 0     : 포션이 있습니다.
```

- `potionCount == true`에서 `true`가 정수 1로 바뀌어 `3 == 1`을 계산합니다. 결과는 거짓입니다.
- 경고 C4805는 `int`와 `bool`을 `==`로 비교했다는 것을 알려 줍니다. 개수는 `potionCount > 0`으로 검사합니다.

**`=`와 `==`**

조건 자리에 `==` 대신 `=`를 쓰는 실수는 C++에서도 컴파일됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    bool isAlive = true;

    if (isAlive = false)
    {
        cout << "쓰러졌습니다." << endl;
    }
    else
    {
        cout << "살아 있습니다." << endl;
    }

    cout << boolalpha << "isAlive: " << isAlive << endl;
    return 0;
}
```

**실행 결과**

```text
살아 있습니다.
isAlive: false
```

- `isAlive = false`는 비교가 아니라 대입입니다. `isAlive`에 `false`를 넣고, 대입식의 값인 `false`가 조건이 됩니다. 그래서 이 `if`는 언제나 거짓입니다.
- 화면에는 `살아 있습니다.`가 나오지만 그 사이에 `isAlive`는 `false`로 바뀌었습니다. 출력과 변수의 값이 서로 어긋난 상태입니다.
- 이 코드는 Visual Studio의 기본 경고 수준에서 경고 없이 빌드됩니다. "쓰러졌다면"은 `if (!isAlive)`로 쓰면 `=`와 `==`를 헷갈릴 일이 없습니다.

| 검사하려는 것 | 쓰는 조건 |
|---|---|
| `bool` 변수가 참인가 | `if (isAlive)` |
| `bool` 변수가 거짓인가 | `if (!isAlive)` |
| 수가 0보다 큰가 | `if (hp > 0)` |
| 수가 0인가 | `if (count == 0)` |

### 04-3 `string` 비교로 분기하기

Chapter 02에서 `string`은 `==`로 비교할 수 있다고 했습니다. 비교의 결과가 `bool`이므로 `if`의 조건에 그대로 쓸 수 있습니다. 명령어를 입력받아 행동을 고르는 프로그램입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string command;

    cout << "명령: ";
    cin >> command;

    if (command == "attack")
    {
        cout << "Slime을 공격합니다." << endl;
    }
    else if (command == "defend")
    {
        cout << "방어 자세를 취합니다." << endl;
    }
    else if (command == "run")
    {
        cout << "도망칩니다." << endl;
    }
    else
    {
        cout << "알 수 없는 명령입니다: " << command << endl;
    }

    return 0;
}
```

`attack`을 입력한 경우입니다.

**실행 결과**

```text
명령: attack
Slime을 공격합니다.
```

`Attack`을 입력한 경우입니다.

**실행 결과**

```text
명령: Attack
알 수 없는 명령입니다: Attack
```

- `command == "attack"`은 두 문자열의 길이와 모든 글자가 같을 때만 `true`입니다.
- 대문자 `A`와 소문자 `a`는 다른 글자입니다. `Attack`은 어느 조건과도 같지 않아 `else`로 갑니다.
- `!=`는 `==`의 반대입니다. `if (command != "run")`은 `command`가 `run`이 아닐 때 참입니다.

**`<`로 사전 순서 비교하기**

`string`은 `<`, `>`, `<=`, `>=`로도 비교할 수 있습니다. 두 문자열을 앞 글자부터 하나씩 비교해 처음으로 다른 글자가 나오면 그 글자의 문자 코드가 작은 쪽을 작다고 판단합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string a = "Arin";
    string b = "Bora";
    string c = "Zed";
    string d = "arin";
    string e = "Arina";

    cout << boolalpha;
    cout << "Arin == arin : " << (a == d) << endl;
    cout << "Arin != Bora : " << (a != b) << endl;
    cout << "Arin < Bora  : " << (a < b) << endl;
    cout << "Zed < arin   : " << (c < d) << endl;
    cout << "Arin < Arina : " << (a < e) << endl;
    cout << "Bora > Arina : " << (b > e) << endl;
    return 0;
}
```

**실행 결과**

```text
Arin == arin : false
Arin != Bora : true
Arin < Bora  : true
Zed < arin   : true
Arin < Arina : true
Bora > Arina : true
```

```text
"Arin"  과 "Bora"  : 첫 글자 'A'(65) < 'B'(66)        → "Arin"이 작다
"Zed"   과 "arin"  : 첫 글자 'Z'(90) < 'a'(97)        → "Zed"가 작다
"Arin"  과 "Arina" : 네 글자가 같고 "Arin"이 먼저 끝남 → "Arin"이 작다
```

- 첫 글자가 다르면 거기서 결정됩니다. `A`의 아스키 코드 65가 `B`의 66보다 작으므로 `"Arin" < "Bora"`입니다.
- 대문자의 코드는 65\~90, 소문자의 코드는 97\~122입니다. 모든 대문자가 모든 소문자보다 작으므로 `"Zed" < "arin"`이 참입니다. 사전과 같은 순서를 얻으려면 대소문자를 한쪽으로 맞춰 두어야 합니다.
- 한쪽이 다른 쪽의 앞부분과 똑같으면 짧은 쪽이 작습니다.

두 이름을 입력받아 사전 순서로 출력하는 프로그램입니다. `Bora Arin`을 입력합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string first;
    string second;

    cout << "이름 두 개: ";
    cin >> first >> second;

    if (first == second)
    {
        cout << "같은 이름입니다." << endl;
    }
    else if (first < second)
    {
        cout << first << ", " << second << endl;
    }
    else
    {
        cout << second << ", " << first << endl;
    }

    return 0;
}
```

**실행 결과**

```text
이름 두 개: Bora Arin
Arin, Bora
```

`"Bora" < "Arin"`이 거짓이므로 `else`에서 `second`를 먼저 출력합니다.

`==`와 `<`는 양쪽 가운데 적어도 한쪽이 `string`일 때 문자열의 내용을 비교합니다. `"Arin" < "Bora"`처럼 따옴표로 쓴 문자열끼리 비교하면 양쪽 모두 `const char*`이므로 글자가 아니라 주소를 비교합니다. 비교할 문자열은 `string` 변수에 담아 둡니다.

**C에서는 이렇게 썼습니다**

C의 `char` 배열은 `==`로 내용을 비교할 수 없어서 `strcmp`를 썼습니다. `==`를 쓰면 컴파일은 되지만 두 배열의 주소를 비교합니다. `attack`을 입력합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char command[20];

    scanf("%s", command);

    if (command == "attack")
    {
        printf("==     : 같음\n");
    }
    else
    {
        printf("==     : 다름\n");
    }

    if (strcmp(command, "attack") == 0)
    {
        printf("strcmp : 같음\n");
    }
    else
    {
        printf("strcmp : 다름\n");
    }

    return 0;
}
```

**실행 결과**

```text
attack
==     : 다름
strcmp : 같음
```

`command`에는 `attack`이 들어 있지만 `command == "attack"`은 배열 `command`의 주소와 문자열 상수 `"attack"`의 주소를 비교하므로 거짓입니다. `string`에서는 같은 모양의 코드가 내용을 비교합니다.

| 하려는 일 | C의 `char` 배열 | C++의 `string` |
|---|---|---|
| 같은지 검사 | `strcmp(a, b) == 0` | `a == b` |
| 다른지 검사 | `strcmp(a, b) != 0` | `a != b` |
| 사전 순서로 앞인지 검사 | `strcmp(a, b) < 0` | `a < b` |
| `a == b`라고 쓰면 | 주소를 비교 | 내용을 비교 |

### 04-4 `if (cin >> n)`

Chapter 02에서 `int` 변수에 `abc`를 입력하면 입력이 실패하고, 그 뒤의 입력도 모두 건너뛴다는 것을 확인했습니다. 입력이 성공했는지는 `cin >> n`을 조건 자리에 써서 검사합니다.

`cin >> n`이라는 식의 결과는 `cin` 자신입니다. `cin`이 조건 자리에 오면 `bool`로 바뀌는데, 방금 한 입력이 성공했으면 `true`, 입력 실패 상태이면 `false`가 됩니다.

```text
if (cin >> level)
    └─────┬────┘
     ① level에 값을 읽어 넣는다
     ② 읽기에 성공했으면 true, 실패했으면 false
```

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level;

    cout << "레벨: ";

    if (cin >> level)
    {
        cout << level << "레벨로 시작합니다." << endl;
    }
    else
    {
        cout << "숫자를 입력해야 합니다." << endl;
    }

    return 0;
}
```

`7`을 입력한 경우입니다.

**실행 결과**

```text
레벨: 7
7레벨로 시작합니다.
```

`abc`를 입력한 경우입니다.

**실행 결과**

```text
레벨: abc
숫자를 입력해야 합니다.
```

- `7`은 `int`로 읽을 수 있으므로 조건이 참이 되고, `level`에는 7이 들어 있습니다.
- `abc`는 `int`로 읽을 수 없습니다. 조건이 거짓이 되어 `else`가 실행됩니다. 실패했을 때는 `level`의 값을 쓰지 않습니다.
- 입력과 검사가 한 줄에 있으므로 "읽고, 성공했으면"으로 읽습니다.

C의 `scanf`는 읽은 값의 개수를 돌려주었습니다. 같은 검사를 C에서는 `if (scanf("%d", &level) == 1)`로 썼습니다.

**성공한 뒤에 범위 검사하기**

숫자가 맞더라도 범위를 벗어난 값일 수 있습니다. 숫자가 아닌 경우와 범위를 벗어난 경우를 구분하려면 `if`를 중첩합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level;

    cout << "레벨 1~99: ";

    if (cin >> level)
    {
        if (level >= 1 && level <= 99)
        {
            cout << level << "레벨로 시작합니다." << endl;
        }
        else
        {
            cout << "1에서 99 사이의 수를 입력해야 합니다." << endl;
        }
    }
    else
    {
        cout << "숫자를 입력해야 합니다." << endl;
    }

    return 0;
}
```

`150`을 입력한 경우입니다.

**실행 결과**

```text
레벨 1~99: 150
1에서 99 사이의 수를 입력해야 합니다.
```

`x`를 입력한 경우입니다.

**실행 결과**

```text
레벨 1~99: x
숫자를 입력해야 합니다.
```

`12abc`를 입력한 경우입니다.

**실행 결과**

```text
레벨 1~99: 12abc
12레벨로 시작합니다.
```

- `150`은 읽기에는 성공했으므로 바깥 `if`는 참이고, 안쪽 범위 검사에서 걸러집니다.
- `12abc`는 앞의 `12`까지 읽고 성공합니다. `>>`는 수로 읽을 수 있는 데까지만 읽고 멈추기 때문입니다. `abc`는 입력 버퍼에 남습니다.

**여러 값을 한 번에 검사하기**

`cin >> hp >> attack`처럼 이어 쓴 입력도 조건 자리에 쓸 수 있습니다. 모든 값을 읽는 데 성공했을 때만 참입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp;
    int attack;

    cout << "HP와 공격력: ";

    if (cin >> hp >> attack)
    {
        cout << "HP " << hp << ", 공격력 " << attack << endl;
    }
    else
    {
        cout << "숫자 두 개를 입력해야 합니다." << endl;
    }

    return 0;
}
```

`120 15`를 입력한 경우입니다.

**실행 결과**

```text
HP와 공격력: 120 15
HP 120, 공격력 15
```

`120 abc`를 입력한 경우입니다.

**실행 결과**

```text
HP와 공격력: 120 abc
숫자 두 개를 입력해야 합니다.
```

`120`은 읽었지만 `abc`에서 실패했으므로 조건 전체가 거짓입니다.

지금은 입력이 틀리면 안내문을 출력하고 끝냅니다. 입력이 틀렸을 때 다시 입력받는 반복은 Chapter 05에서 다룹니다.

### 04-5 조건문 안의 변수 범위

중괄호 `{ }` 안에서 선언한 변수는 그 중괄호가 끝날 때 사라집니다. C와 같은 규칙입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 80;
    int damage = 30;

    if (damage > 0)
    {
        int remain = hp - damage;
        cout << "남은 HP: " << remain << endl;
    }

    cout << "전투 종료" << endl;
    return 0;
}
```

**실행 결과**

```text
남은 HP: 50
전투 종료
```

`remain`은 `if`의 중괄호 안에서만 쓸 수 있습니다. 중괄호 밖에서 쓰면 오류입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 80;
    int damage = 30;

    if (damage > 0)
    {
        int remain = hp - damage;
        cout << "남은 HP: " << remain << endl;
    }

    cout << "전투 종료, 남은 HP: " << remain << endl;
    return 0;
}
```

```text
error C2065: 'remain': 선언되지 않은 식별자입니다.
```

변수가 쓰이는 범위가 좁으면 그 변수를 잘못 쓸 수 있는 곳도 줄어듭니다. 그런데 조건식 자체에 쓸 변수는 `if`보다 먼저 있어야 하므로 중괄호 안에 선언할 수 없습니다. `if` 앞에 선언하면 그 변수는 함수가 끝날 때까지 남습니다.

아래 프로그램에서 `remain`은 첫 번째 공격을 검사할 때만 필요한 변수입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int potion = 30;

    int remain = hp - 45;

    if (remain <= 0)
    {
        cout << "쓰러졌습니다." << endl;
    }
    else
    {
        hp = remain;
        cout << "첫 번째 공격 뒤 HP: " << hp << endl;
    }

    hp += potion;
    cout << "포션 사용 뒤 HP: " << hp << endl;

    if (remain - 60 <= 0)
    {
        cout << "두 번째 공격: 쓰러졌습니다." << endl;
    }
    else
    {
        cout << "두 번째 공격 뒤 HP: " << remain - 60 << endl;
    }

    return 0;
}
```

**실행 결과**

```text
첫 번째 공격 뒤 HP: 55
포션 사용 뒤 HP: 85
두 번째 공격: 쓰러졌습니다.
```

- 포션을 쓴 뒤 HP는 85이고 두 번째 피해는 60이므로 25가 남아야 합니다.
- 두 번째 `if`는 `hp`를 써야 할 자리에 `remain`을 썼습니다. `remain`에는 첫 번째 공격 때 계산한 55가 그대로 남아 있어서 `55 - 60`을 계산했습니다.
- `remain`이 첫 번째 `if`와 함께 사라졌다면 두 번째 `if`에서 `remain`을 쓴 순간 C2065 오류가 나서 실수를 바로 알 수 있었습니다.

조건에 쓸 변수를 그 조건문 안에서만 살게 하는 문법이 04-6의 초기화 구문입니다.

### 04-6 초기화 구문이 있는 if

**초기화 구문이 있는 if**는 `if`의 괄호 안에서 변수를 선언하고, 세미콜론 뒤에 조건식을 쓰는 문법입니다. 여기서 선언한 변수는 그 `if`와 거기에 딸린 `else if`, `else`가 끝날 때 사라집니다.

```text
if (int remain = hp - damage; remain <= 0)
    └──────────┬───────────┘  └─────┬────┘
           초기화 구문            조건식
```

실행 순서는 다음과 같습니다.

1. 초기화 구문을 한 번 실행합니다. `remain`이 만들어지고 `hp - damage`가 들어갑니다.
2. 조건식 `remain <= 0`을 검사합니다.
3. 참이면 `if`의 블록을, 거짓이면 `else`의 블록을 실행합니다.
4. 조건문 전체가 끝나면 `remain`이 사라집니다.

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 30;
    int damage = 45;

    if (int remain = hp - damage; remain <= 0)
    {
        cout << "쓰러졌습니다. 초과 피해: " << -remain << endl;
    }
    else
    {
        cout << "남은 HP: " << remain << endl;
    }

    return 0;
}
```

**실행 결과**

```text
쓰러졌습니다. 초과 피해: 15
```

- `remain`은 `30 - 45`인 -15가 됩니다. `remain <= 0`이 참이므로 첫 블록이 실행됩니다.
- `remain`은 `if` 블록과 `else` 블록 양쪽에서 쓸 수 있습니다. `damage`를 20으로 바꾸면 `else`에서 `남은 HP: 10`을 출력합니다.

조건문이 끝난 뒤에 `remain`을 쓰면 오류입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 30;
    int damage = 45;

    if (int remain = hp - damage; remain <= 0)
    {
        cout << "쓰러졌습니다." << endl;
    }
    else
    {
        cout << "남은 HP: " << remain << endl;
    }

    cout << remain << endl;
    return 0;
}
```

```text
error C2065: 'remain': 선언되지 않은 식별자입니다.
```

프로젝트의 C++ 언어 표준이 기본값인 C++14로 남아 있으면 초기화 구문을 쓴 줄에서 다음 오류가 납니다. 이 오류를 만나면 Chapter 01의 설정을 다시 확인합니다.

```text
error C2429: 언어 기능 'if/switch의 init-statements'에 컴파일러 플래그 '/std:c++17'이(가) 필요합니다.
```

**같은 이름을 다시 쓰기**

04-5의 프로그램을 초기화 구문으로 고칩니다. 공격마다 `remain`을 따로 만들므로 앞에서 계산한 값이 뒤에 남지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 100;
    int potion = 30;

    if (int remain = hp - 45; remain <= 0)
    {
        cout << "쓰러졌습니다." << endl;
    }
    else
    {
        hp = remain;
        cout << "첫 번째 공격 뒤 HP: " << hp << endl;
    }

    hp += potion;
    cout << "포션 사용 뒤 HP: " << hp << endl;

    if (int remain = hp - 60; remain <= 0)
    {
        cout << "두 번째 공격: 쓰러졌습니다." << endl;
    }
    else
    {
        hp = remain;
        cout << "두 번째 공격 뒤 HP: " << hp << endl;
    }

    return 0;
}
```

**실행 결과**

```text
첫 번째 공격 뒤 HP: 55
포션 사용 뒤 HP: 85
두 번째 공격 뒤 HP: 25
```

- 첫 번째 `remain`은 첫 번째 조건문과 함께 사라졌으므로 두 번째 `if`에서 같은 이름으로 새 변수를 선언할 수 있습니다.
- 두 번째 `remain`은 그 자리에서 `hp - 60`으로 새로 계산되므로 85 - 60 = 25가 됩니다.

**`else if`에서도 쓸 수 있다**

초기화 구문의 변수는 뒤에 이어지는 모든 `else if`와 `else`에서 쓸 수 있습니다. HP의 비율을 한 번 계산해 세 갈래에서 씁니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 45;
    int maxHp = 120;

    if (int percent = hp * 100 / maxHp; percent >= 70)
    {
        cout << "정상 " << percent << "%" << endl;
    }
    else if (percent >= 30)
    {
        cout << "주의 " << percent << "%" << endl;
    }
    else
    {
        cout << "위험 " << percent << "%" << endl;
    }

    return 0;
}
```

**실행 결과**

```text
주의 37%
```

`45 * 100 / 120`은 정수 나눗셈이라 37입니다. `percent >= 70`은 거짓, `percent >= 30`은 참이므로 둘째 갈래가 실행됩니다.

**입력받을 변수를 초기화 구문에 두기**

초기화 구문에는 값을 넣지 않은 선언만 둘 수도 있습니다. 입력받을 변수를 선언하고 조건식에서 바로 읽는 모양입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "레벨: ";

    if (int level; cin >> level)
    {
        cout << level << "레벨로 시작합니다." << endl;
    }
    else
    {
        cout << "숫자를 입력해야 합니다." << endl;
    }

    return 0;
}
```

`7`을 입력한 경우입니다.

**실행 결과**

```text
레벨: 7
7레벨로 시작합니다.
```

`abc`를 입력한 경우입니다.

**실행 결과**

```text
레벨: abc
숫자를 입력해야 합니다.
```

`level`은 이 조건문에서만 쓰는 변수입니다. 초기화 구문에 두면 조건문 밖에서 입력에 실패했을 수도 있는 `level`을 쓰는 실수를 할 수 없습니다.

| 선언하는 자리 | 변수가 살아 있는 범위 | 조건식에 쓸 수 있는가 |
|---|---|---|
| `if` 앞 | 함수가 끝날 때까지 | 가능 |
| `if`의 중괄호 안 | 그 중괄호 안 | 불가능 |
| `if`의 초기화 구문 | `if`부터 마지막 `else`까지 | 가능 |

### 04-7 C의 `enum` 다시 보기

C에서 배운 `enum`은 C++에서도 그대로 쓸 수 있습니다. C++에서는 구조체와 마찬가지로 `enum Job` 대신 `Job`만 써도 됩니다. 그런데 이 `enum`에는 세 가지 문제가 있습니다.

**문제 1: 정수로 저절로 바뀐다**

```cpp
#include <iostream>
using namespace std;

enum Job { Warrior, Mage, Archer };
enum Element { Fire, Water, Grass };

int main()
{
    Job job = Mage;
    Element element = Water;

    int number = job;
    cout << "job을 int에 대입: " << number << endl;
    cout << "Mage + Water: " << Mage + Water << endl;

    if (job == element)
    {
        cout << "직업과 속성이 같습니다." << endl;
    }

    return 0;
}
```

**실행 결과**

```text
job을 int에 대입: 1
Mage + Water: 2
직업과 속성이 같습니다.
```

- `Mage`는 1이고 `Water`도 1입니다. 열거 상수는 필요한 곳에서 저절로 `int`가 됩니다.
- `Mage + Water`는 뜻이 없는 계산이지만 `1 + 1`로 계산되어 2가 나옵니다.
- `job == element`는 직업과 속성을 비교하는 뜻 없는 조건입니다. 양쪽이 모두 `int` 1로 바뀌어 참이 되었습니다. 오류도 경고도 없습니다.

**문제 2: 다른 열거형과 비교할 수 있다**

위 프로그램의 `job == element`가 이 문제입니다. `Job` 변수에 `Element`의 값을 견주는 코드는 거의 언제나 변수를 잘못 쓴 실수인데, 컴파일러가 잡아 주지 않습니다.

반대 방향인 정수에서 열거형으로의 대입은 C와 다르게 C++에서 오류입니다.

```cpp
Job job = 1;
```

```text
error C2440: '초기화 중': 'int'에서 'Job'(으)로 변환할 수 없습니다.
```

**문제 3: 열거 상수의 이름이 서로 충돌한다**

열거 상수의 이름은 열거형 안에 들어 있지 않고 열거형이 선언된 곳에 그대로 놓입니다. 그래서 두 열거형이 같은 이름의 열거 상수를 가질 수 없습니다.

```cpp
#include <iostream>
using namespace std;

enum Job { None, Warrior, Mage };
enum Element { None, Fire, Water };

int main()
{
    Job job = None;
    return 0;
}
```

```text
error C2365: 'None': 재정의: 이전 정의는 '열거자'입니다.
```

직업 없음과 속성 없음을 둘 다 `None`이라고 부르고 싶지만 그럴 수 없습니다. C에서는 `JOB_NONE`, `ELEMENT_NONE`처럼 열거형마다 앞에 붙이는 말을 정해서 피했습니다.

| 문제 | 예 | 결과 |
|---|---|---|
| 정수로 저절로 바뀐다 | `int n = job;`, `Mage + Water` | 뜻 없는 계산이 컴파일된다 |
| 다른 열거형과 비교된다 | `job == element` | 실수를 컴파일러가 잡지 못한다 |
| 이름이 충돌한다 | 두 열거형에 `None` | 오류 C2365, 이름에 접두어를 붙여야 한다 |

### 04-8 `enum class`

**범위 있는 열거형**은 열거 상수의 이름이 열거형 안에 들어 있는 열거형입니다. `enum` 뒤에 `class`를 붙여 `enum class`로 정의하고, 값을 쓸 때는 `열거형 이름::열거 상수`로 씁니다.

```text
enum class Job { Warrior, Mage, Archer };
     │      │    └───────────┬────────┘
     │      │           열거 상수
     │      └─ 열거형 이름
     └──────── 범위 있는 열거형이라는 표시

Job::Mage
 │  │  └─ 열거 상수
 │  └──── 범위 지정 연산자
 └─────── 열거형 이름
```

`::`는 Chapter 01에서 `std::cout`에 쓴 범위 지정 연산자입니다. `std::cout`이 "`std` 안의 `cout`"이듯 `Job::Mage`는 "`Job` 안의 `Mage`"입니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior, Mage, Archer };

int main()
{
    Job job = Job::Mage;

    if (job == Job::Mage)
    {
        cout << "마법사입니다." << endl;
    }

    if (job != Job::Warrior)
    {
        cout << "전사가 아닙니다." << endl;
    }

    job = Job::Archer;

    if (job == Job::Archer)
    {
        cout << "궁수로 전직했습니다." << endl;
    }

    return 0;
}
```

**실행 결과**

```text
마법사입니다.
전사가 아닙니다.
궁수로 전직했습니다.
```

- 변수의 자료형은 `Job`이고 값은 `Job::Mage`처럼 씁니다.
- 같은 `enum class`끼리는 `==`, `!=`로 비교하고 `=`로 대입할 수 있습니다. `<`, `>`도 쓸 수 있으며 열거 상수의 값으로 비교합니다.

`Job::` 없이 `Mage`만 쓰면 오류입니다. 이름이 열거형 안에 들어 있어서 밖에서는 보이지 않기 때문입니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior, Mage, Archer };

int main()
{
    Job job = Mage;
    return 0;
}
```

```text
error C2065: 'Mage': 선언되지 않은 식별자입니다.
```

**같은 이름을 여러 열거형에서 쓰기**

이름이 열거형 안에 들어 있으므로 두 `enum class`가 같은 이름의 열거 상수를 가질 수 있습니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { None, Warrior, Mage };
enum class Element { None, Fire, Water };

int main()
{
    Job job = Job::None;
    Element element = Element::Fire;

    if (job == Job::None)
    {
        cout << "직업이 없습니다." << endl;
    }

    if (element != Element::None)
    {
        cout << "속성이 있습니다." << endl;
    }

    return 0;
}
```

**실행 결과**

```text
직업이 없습니다.
속성이 있습니다.
```

`Job::None`과 `Element::None`은 서로 다른 이름입니다. 접두어를 붙여 `JOB_NONE`이라고 쓰던 일을 `Job::`이 대신합니다.

**다른 열거형과 비교하면 오류**

서로 다른 `enum class`의 값은 비교할 수 없습니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { None, Warrior, Mage };
enum class Element { None, Fire, Water };

int main()
{
    Job job = Job::None;

    if (job == Element::None)
    {
        cout << "같습니다." << endl;
    }

    return 0;
}
```

```text
error C2676: 이항 '==': 'Job'이(가) 이 연산자를 정의하지 않거나 미리 정의된 연산자에 허용되는 형식으로의 변환을 정의하지 않습니다.
```

오류 C2676은 `Job`과 `Element`를 견주는 `==`가 없다는 뜻입니다. 04-7에서 조용히 참이 되던 실수가 이제 빌드 단계에서 잡힙니다.

| | `enum` | `enum class` |
|---|---|---|
| 정의 | `enum Job { Warrior, Mage };` | `enum class Job { Warrior, Mage };` |
| 값 쓰기 | `Mage` | `Job::Mage` |
| 다른 열거형과 같은 이름 | 오류 | 가능 |
| 다른 열거형과 비교 | 컴파일됨 | 오류 |
| 정수로 저절로 변환 | 됨 | 안 됨 |

새로 만드는 열거형은 `enum class`로 정의합니다. 열거형 이름과 열거 상수 이름은 `Job`, `Mage`처럼 첫 글자를 대문자로 씁니다. 범위가 이름 충돌을 막아 주므로 `JOB_MAGE`처럼 모두 대문자로 쓰고 접두어를 붙일 필요가 없습니다.

### 04-9 `enum class`와 정수

`enum class`의 값은 정수로 저절로 바뀌지 않습니다. `int` 변수에 대입할 수 없고 `cout`으로 출력할 수도 없습니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior, Mage, Archer };

int main()
{
    Job job = Job::Mage;

    int number = job;
    cout << job << endl;
    return 0;
}
```

```text
error C2440: '초기화 중': 'Job'에서 'int'(으)로 변환할 수 없습니다.
error C2679: 이항 '<<': 오른쪽 피연산자로 'Job' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
```

- C2440은 `Job`을 `int`로 바꿀 수 없다는 오류입니다.
- C2679는 `cout`이 `Job`을 출력하는 방법을 모른다는 오류입니다. `cout`은 `int`, `double`, `string`처럼 미리 정해진 자료형만 출력할 수 있고, `Job`은 정수로 바뀌지도 않기 때문입니다.

**`static_cast<int>`로 정수 얻기**

열거 상수의 값이 필요하면 `static_cast<int>`로 바꿉니다. 변환을 코드에 직접 적어야 하므로 뜻하지 않은 계산이 생기지 않습니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior, Mage, Archer };

int main()
{
    Job job = Job::Mage;

    int number = static_cast<int>(job);

    cout << "Mage의 값: " << number << endl;
    cout << "Warrior의 값: " << static_cast<int>(Job::Warrior) << endl;
    cout << "Archer의 값: " << static_cast<int>(Job::Archer) << endl;
    return 0;
}
```

**실행 결과**

```text
Mage의 값: 1
Warrior의 값: 0
Archer의 값: 2
```

값을 정하는 규칙은 C의 `enum`과 같습니다. 첫 열거 상수가 0이고 1씩 커집니다. `= 값`을 붙이면 그 값이 되고, 그 뒤는 다시 1씩 커집니다.

```cpp
#include <iostream>
using namespace std;

enum class MenuItem { Buy = 1, Sell, Exit };
enum class Coin { Bronze = 1, Silver = 10, Gold = 100 };

int main()
{
    cout << "Buy: " << static_cast<int>(MenuItem::Buy) << endl;
    cout << "Sell: " << static_cast<int>(MenuItem::Sell) << endl;
    cout << "Exit: " << static_cast<int>(MenuItem::Exit) << endl;
    cout << "Silver: " << static_cast<int>(Coin::Silver) << endl;
    cout << "Gold 3개: " << static_cast<int>(Coin::Gold) * 3 << endl;
    return 0;
}
```

**실행 결과**

```text
Buy: 1
Sell: 2
Exit: 3
Silver: 10
Gold 3개: 300
```

- `Buy`를 1로 정했으므로 `Sell`은 2, `Exit`는 3입니다. 화면에 보여 주는 메뉴 번호가 1부터 시작할 때 이렇게 맞춥니다.
- `static_cast<int>(Coin::Gold) * 3`처럼 정수로 바꾼 다음에는 계산에 쓸 수 있습니다.

**`static_cast<Job>`으로 정수를 열거형으로 바꾸기**

사용자는 `Job::Mage`를 입력할 수 없고 숫자를 입력합니다. 입력받은 정수는 `static_cast<Job>(정수)`로 열거형 값으로 바꿉니다. 바꾸기 전에 그 정수가 열거 상수의 범위 안에 있는지 검사합니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior = 1, Mage, Archer };

int main()
{
    int input;

    cout << "직업 번호 1 전사, 2 마법사, 3 궁수: ";
    cin >> input;

    if (input < 1 || input > 3)
    {
        cout << "없는 직업 번호입니다." << endl;
        return 0;
    }

    Job job = static_cast<Job>(input);

    if (job == Job::Warrior)
    {
        cout << "전사를 골랐습니다." << endl;
    }
    else if (job == Job::Mage)
    {
        cout << "마법사를 골랐습니다." << endl;
    }
    else
    {
        cout << "궁수를 골랐습니다." << endl;
    }

    return 0;
}
```

`2`를 입력한 경우입니다.

**실행 결과**

```text
직업 번호 1 전사, 2 마법사, 3 궁수: 2
마법사를 골랐습니다.
```

`7`을 입력한 경우입니다.

**실행 결과**

```text
직업 번호 1 전사, 2 마법사, 3 궁수: 7
없는 직업 번호입니다.
```

- 범위를 벗어난 번호는 `return 0;`으로 프로그램을 끝내므로 `static_cast<Job>`까지 가지 않습니다.
- 범위 검사를 통과한 뒤에는 `job`이 세 열거 상수 가운데 하나라는 것이 보장됩니다. 그래서 마지막 `else`를 궁수로 처리할 수 있습니다.

범위 검사를 빼면 어떻게 되는지 확인합니다. `7`을 입력합니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior = 1, Mage, Archer };

int main()
{
    int input;

    cout << "직업 번호: ";
    cin >> input;

    Job job = static_cast<Job>(input);

    if (job == Job::Warrior || job == Job::Mage || job == Job::Archer)
    {
        cout << "직업을 골랐습니다." << endl;
    }
    else
    {
        cout << "이름 없는 값: " << static_cast<int>(job) << endl;
    }

    return 0;
}
```

**실행 결과**

```text
직업 번호: 7
이름 없는 값: 7
```

`static_cast<Job>(7)`은 오류 없이 실행되고, `job`은 어느 열거 상수와도 같지 않은 값 7을 가집니다. `static_cast`는 값이 맞는지 검사해 주지 않으므로 범위 검사는 직접 해야 합니다.

| 방향 | 코드 | 주의할 점 |
|---|---|---|
| 열거형 → 정수 | `static_cast<int>(job)` | 언제나 안전하다 |
| 정수 → 열거형 | `static_cast<Job>(n)` | `n`이 열거 상수의 범위 안인지 먼저 검사한다 |

**바탕 타입 정하기**

`enum class`의 값은 따로 정하지 않으면 `int`로 저장됩니다. 그래서 `sizeof`가 4입니다. 열거형 이름 뒤에 `: 자료형`을 붙이면 값을 저장할 정수 자료형을 직접 정할 수 있습니다. 이 자료형을 열거형의 **바탕 타입**이라고 합니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior, Mage, Archer };
enum class Tile : unsigned char { Empty, Wall, Door };

int main()
{
    Tile tile = Tile::Door;

    cout << "sizeof(Job): " << sizeof(Job) << endl;
    cout << "sizeof(Tile): " << sizeof(Tile) << endl;
    cout << "Door의 값: " << static_cast<int>(tile) << endl;
    cout << "100 x 100 맵을 Job 크기로: " << sizeof(Job) * 100 * 100 << "바이트" << endl;
    cout << "100 x 100 맵을 Tile 크기로: " << sizeof(Tile) * 100 * 100 << "바이트" << endl;
    return 0;
}
```

**실행 결과**

```text
sizeof(Job): 4
sizeof(Tile): 1
Door의 값: 2
100 x 100 맵을 Job 크기로: 40000바이트
100 x 100 맵을 Tile 크기로: 10000바이트
```

- `Tile`은 `unsigned char`로 저장되므로 1바이트입니다. 열거 상수가 3개뿐이라 0\~255를 담는 1바이트로 충분합니다.
- 맵의 칸처럼 같은 열거형 값을 수만 개 저장할 때는 바탕 타입을 작게 정해 메모리를 줄입니다. 그렇지 않은 열거형은 바탕 타입을 적지 않고 `int`로 둡니다.
- 바탕 타입을 정해도 쓰는 방법은 같습니다. `Tile::Door`로 쓰고 `static_cast`로 바꿉니다.

### 04-10 `switch`와 `enum class`

`switch`의 괄호 안에 `enum class` 변수를 쓸 수 있습니다. `case` 뒤에는 `열거형 이름::열거 상수`를 적습니다.

`enum class`는 `cout`으로 출력할 수 없으므로 값마다 이름을 출력하는 `switch`를 만들어 씁니다. 직업 번호를 입력받아 이름을 출력합니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior = 1, Mage, Archer };

int main()
{
    int input;

    cout << "직업 번호: ";
    cin >> input;

    Job job = static_cast<Job>(input);

    switch (job)
    {
    case Job::Warrior:
        cout << "전사" << endl;
        break;
    case Job::Mage:
        cout << "마법사" << endl;
        break;
    case Job::Archer:
        cout << "궁수" << endl;
        break;
    default:
        cout << "알 수 없는 직업: " << static_cast<int>(job) << endl;
        break;
    }

    return 0;
}
```

`3`을 입력한 경우입니다.

**실행 결과**

```text
직업 번호: 3
궁수
```

`9`를 입력한 경우입니다.

**실행 결과**

```text
직업 번호: 9
알 수 없는 직업: 9
```

- `case Job::Archer:`처럼 열거형 이름을 붙여 씁니다. `if`와 `==`를 세 번 쓰는 것보다 값마다 하는 일이 한눈에 보입니다.
- 열거 상수를 모두 `case`로 썼더라도 `default`를 둡니다. 정수를 `static_cast`로 바꾼 값은 9처럼 어느 열거 상수에도 해당하지 않을 수 있고, 그런 값은 `default`가 받습니다.

**게임 상태 바꾸기**

게임은 타이틀 화면, 플레이 중, 일시 정지, 게임 오버 같은 상태 가운데 하나에 있고, 입력에 따라 다른 상태로 넘어갑니다. 상태를 `enum class`로 만들고 `switch`로 상태마다 받을 키를 나눕니다.

| 지금 상태 | 키 | 다음 상태 |
|---|---|---|
| `Title` | `s` | `Playing` |
| `Playing` | `p` | `Paused` |
| `Playing` | `x` | `GameOver` |
| `Paused` | `p` | `Playing` |
| `GameOver` | `r` | `Title` |

표에 없는 키는 무시합니다. 키를 다섯 번 입력받습니다. `s`, `p`, `p`, `x`, `r`을 차례로 입력합니다.

```cpp
#include <iostream>
using namespace std;

enum class GameState { Title, Playing, Paused, GameOver };

int main()
{
    GameState state = GameState::Title;

    for (int i = 0; i < 5; i++)
    {
        switch (state)
        {
        case GameState::Title:
            cout << "[타이틀] ";
            break;
        case GameState::Playing:
            cout << "[플레이 중] ";
            break;
        case GameState::Paused:
            cout << "[일시 정지] ";
            break;
        case GameState::GameOver:
            cout << "[게임 오버] ";
            break;
        }

        char key;
        cout << "키: ";
        cin >> key;

        switch (state)
        {
        case GameState::Title:
            if (key == 's')
            {
                state = GameState::Playing;
            }
            break;
        case GameState::Playing:
            if (key == 'p')
            {
                state = GameState::Paused;
            }
            else if (key == 'x')
            {
                state = GameState::GameOver;
            }
            break;
        case GameState::Paused:
            if (key == 'p')
            {
                state = GameState::Playing;
            }
            break;
        case GameState::GameOver:
            if (key == 'r')
            {
                state = GameState::Title;
            }
            break;
        }
    }

    cout << "마지막 상태의 값: " << static_cast<int>(state) << endl;
    return 0;
}
```

**실행 결과**

```text
[타이틀] 키: s
[플레이 중] 키: p
[일시 정지] 키: p
[플레이 중] 키: x
[게임 오버] 키: r
마지막 상태의 값: 0
```

- 첫 번째 `switch`는 지금 상태의 이름을 출력하고, 두 번째 `switch`는 지금 상태에서 받은 키에 따라 `state`를 바꿉니다.
- 같은 키 `p`가 상태에 따라 다른 일을 합니다. `Playing`에서는 일시 정지가 되고 `Paused`에서는 다시 플레이 중이 됩니다. 바깥 `switch`가 상태를 나누고 안쪽 `if`가 키를 나누기 때문입니다.
- 마지막에 `r`을 눌러 `Title`로 돌아왔으므로 값은 0입니다.
- `state`에는 `static_cast`로 바꾼 값이 들어가지 않고 `GameState::`으로 쓴 값만 대입됩니다. 그래서 이 프로그램의 `switch`에는 `default`를 두지 않았습니다.

상태를 `int`와 숫자 0, 1, 2, 3으로 만들면 `state = 5;` 같은 잘못된 대입이 컴파일됩니다. `enum class`로 만들면 `state`에는 `GameState`의 값만 대입할 수 있습니다.

### 04-11 `case` 안의 변수 선언

`case` 아래에서 변수를 선언하면서 값을 넣으면 그다음 `case`에서 오류가 납니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 50;
    int item;

    cout << "아이템 번호 1 Potion, 2 Elixir: ";
    cin >> item;

    switch (item)
    {
    case 1:
        int heal = 30;
        hp += heal;
        cout << "Potion 사용, HP +" << heal << endl;
        break;
    case 2:
        hp = 120;
        cout << "Elixir 사용, HP 전부 회복" << endl;
        break;
    default:
        cout << "없는 아이템입니다." << endl;
        break;
    }

    cout << "HP: " << hp << endl;
    return 0;
}
```

```text
error C2360: 'heal' 초기화가 'case' 레이블에 의해 생략되었습니다.
error C2361: 'heal' 초기화가 'default' 레이블에 의해 생략되었습니다.
```

![오류 목록 창에 C2360과 C2361 오류가 표시된 화면](./img/04-switch-01-c2360.png)

오류가 표시되는 줄은 `int heal = 30;`이 아니라 `case 2:`와 `default:`입니다.

`switch`의 중괄호는 `case`가 몇 개든 하나의 블록입니다. `case 1:`, `case 2:`는 그 블록 안에서 건너뛸 자리를 표시하는 이름표일 뿐이고 블록을 나누지 않습니다. 그래서 `case 1:` 아래에서 선언한 `heal`은 `switch`의 닫는 중괄호까지 살아 있습니다.

```text
switch (item)
{                       ┐
case 1:                 │
    int heal = 30;      │  heal이 살아 있는 범위 시작
    ...                 │
    break;              │
case 2:        ◀─────── │  item이 2이면 여기로 바로 건너뜀
    ...                 │  heal의 범위 안이지만 = 30은 실행되지 않음
    break;              │
}                       ┘  heal이 사라짐
```

`item`이 2이면 실행은 `case 2:`로 바로 건너뜁니다. 그곳은 `heal`의 범위 안인데 `int heal = 30;`은 지나쳐 왔으므로 `heal`은 초기화되지 않은 변수가 됩니다. C++은 초기화를 건너뛰어 변수의 범위 안으로 들어가는 것을 허용하지 않으므로 오류 C2360을 냅니다. `default:`로 건너뛰는 경우가 C2361입니다.

**중괄호로 고치기**

`case`의 내용을 중괄호로 감싸면 `heal`의 범위가 그 중괄호 안으로 줄어듭니다. `case 2:`는 `heal`의 범위 밖에 있으므로 오류가 사라집니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 50;
    int item;

    cout << "아이템 번호 1 Potion, 2 Elixir: ";
    cin >> item;

    switch (item)
    {
    case 1:
    {
        int heal = 30;
        hp += heal;
        cout << "Potion 사용, HP +" << heal << endl;
        break;
    }
    case 2:
    {
        int before = hp;
        hp = 120;
        cout << "Elixir 사용, HP +" << hp - before << endl;
        break;
    }
    default:
        cout << "없는 아이템입니다." << endl;
        break;
    }

    cout << "HP: " << hp << endl;
    return 0;
}
```

`1`을 입력한 경우입니다.

**실행 결과**

```text
아이템 번호 1 Potion, 2 Elixir: 1
Potion 사용, HP +30
HP: 80
```

`2`를 입력한 경우입니다.

**실행 결과**

```text
아이템 번호 1 Potion, 2 Elixir: 2
Elixir 사용, HP +70
HP: 120
```

- `case 1:` 다음 줄에 `{`를 열고 `break;` 다음 줄에 `}`를 닫습니다. `break`는 중괄호 안에 있어도 `switch`를 빠져나갑니다.
- `heal`은 `case 1:`의 중괄호 안에서만, `before`는 `case 2:`의 중괄호 안에서만 살아 있습니다.
- 변수를 선언하지 않는 `default:`에는 중괄호가 필요 없습니다.

`case` 안에서 변수를 선언할 때는 언제나 그 `case`의 내용을 중괄호로 감쌉니다.

### 04-12 `[[fallthrough]]`

`case`의 끝에 `break`가 없으면 실행이 다음 `case`로 이어집니다. C에서 배운 fall-through입니다. fall-through에는 두 가지 모양이 있습니다.

**이름표만 나란히 놓은 경우**

여러 값에 같은 일을 시킬 때는 `case`를 연달아 적습니다. 사이에 코드가 없으므로 한 묶음이라는 것이 분명하고, 따로 표시할 것이 없습니다. `Y`를 입력합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char answer;

    cout << "저장하시겠습니까? y/n: ";
    cin >> answer;

    switch (answer)
    {
    case 'y':
    case 'Y':
        cout << "저장했습니다." << endl;
        break;
    case 'n':
    case 'N':
        cout << "저장하지 않았습니다." << endl;
        break;
    default:
        cout << "y 또는 n을 입력해야 합니다." << endl;
        break;
    }

    return 0;
}
```

**실행 결과**

```text
저장하시겠습니까? y/n: Y
저장했습니다.
```

**코드를 실행한 뒤 다음 `case`로 넘어가는 경우**

`case`에서 코드를 실행하고 `break` 없이 다음 `case`로 내려가면, 읽는 사람은 일부러 뺀 것인지 `break`를 빠뜨린 것인지 알 수 없습니다. 일부러 뺀 자리에는 `[[fallthrough]];`를 적어 의도를 표시합니다.

`[[ ]]` 안에 적는 표시를 **특성**이라고 합니다. 특성은 프로그램의 동작을 바꾸지 않고, 컴파일러와 읽는 사람에게 코드에 대한 정보를 알려 줍니다. `[[fallthrough]]`는 "여기서 다음 `case`로 넘어가는 것은 의도한 것"이라는 특성입니다.

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

랭크 보상을 주는 프로그램입니다. 높은 랭크는 자기 보상과 그 아래 랭크의 보상을 모두 받습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char rank;
    int gold = 0;

    cout << "랭크: ";
    cin >> rank;

    switch (rank)
    {
    case 'S':
        cout << "S 보상: Sword" << endl;
        gold += 500;
        [[fallthrough]];
    case 'A':
        cout << "A 보상: Elixir" << endl;
        gold += 200;
        [[fallthrough]];
    case 'B':
        cout << "B 보상: Potion" << endl;
        gold += 50;
        break;
    default:
        cout << "보상이 없습니다." << endl;
        break;
    }

    cout << "받은 골드: " << gold << endl;
    return 0;
}
```

`S`를 입력한 경우입니다.

**실행 결과**

```text
랭크: S
S 보상: Sword
A 보상: Elixir
B 보상: Potion
받은 골드: 750
```

`A`를 입력한 경우입니다.

**실행 결과**

```text
랭크: A
A 보상: Elixir
B 보상: Potion
받은 골드: 250
```

`C`를 입력한 경우입니다.

**실행 결과**

```text
랭크: C
보상이 없습니다.
받은 골드: 0
```

- `S`는 `case 'S':`에서 시작해 `break`를 만나는 `case 'B':`의 끝까지 내려갑니다. 세 보상을 모두 받아 골드는 500 + 200 + 50 = 750입니다.
- `A`는 `case 'A':`에서 시작하므로 S 보상은 받지 않습니다.
- `[[fallthrough]];`를 지워도 실행 결과는 같습니다. 달라지는 것은 코드를 읽는 사람이 `break`를 빠뜨린 것이 아님을 알 수 있다는 점입니다. 표시 없는 fall-through를 찾아 알려 주는 분석 도구도 이 표시가 있는 자리는 문제로 보지 않습니다.

`[[fallthrough]];`는 다음 `case`나 `default`의 바로 앞에만 쓸 수 있습니다. 뒤에 다른 문장이 오면 다음 경고가 나옵니다.

```text
warning C4468: [[fallthrough]] 특성 뒤에는 case 레이블 또는 default 레이블이 있어야 합니다.
```

| `case`의 끝 | 뜻 | 쓰는 방법 |
|---|---|---|
| `break;` | 이 `case`에서 끝낸다 | 기본 |
| 코드 없이 다음 `case` | 여러 값을 한 묶음으로 처리한다 | 표시 없이 연달아 적는다 |
| 코드 뒤에 `[[fallthrough]];` | 일부러 다음 `case`까지 실행한다 | 표시를 반드시 적는다 |
| 코드 뒤에 아무것도 없음 | `break`를 빠뜨린 것으로 본다 | 쓰지 않는다 |

### 04-13 초기화 구문이 있는 switch

`switch`에도 `if`와 같은 초기화 구문을 쓸 수 있습니다. **초기화 구문이 있는 switch**는 괄호 안에서 변수를 선언하고, 세미콜론 뒤에 검사할 값을 씁니다. 선언한 변수는 `switch`가 끝날 때 사라집니다.

```text
switch (Job job = static_cast<Job>(input); job)
        └───────────────┬───────────────┘  └┬┘
                   초기화 구문           검사할 값
```

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior = 1, Mage, Archer };

int main()
{
    int input;

    cout << "직업 번호: ";
    cin >> input;

    switch (Job job = static_cast<Job>(input); job)
    {
    case Job::Warrior:
        cout << "전사: HP 150, 공격력 12" << endl;
        break;
    case Job::Mage:
        cout << "마법사: HP 80, 공격력 25" << endl;
        break;
    case Job::Archer:
        cout << "궁수: HP 100, 공격력 18" << endl;
        break;
    default:
        cout << "없는 직업 번호입니다: " << static_cast<int>(job) << endl;
        break;
    }

    return 0;
}
```

`2`를 입력한 경우입니다.

**실행 결과**

```text
직업 번호: 2
마법사: HP 80, 공격력 25
```

`5`를 입력한 경우입니다.

**실행 결과**

```text
직업 번호: 5
없는 직업 번호입니다: 5
```

- 정수 `input`을 `Job`으로 바꾼 `job`은 이 `switch`에서만 필요합니다. 초기화 구문에 선언했으므로 `switch` 안의 모든 `case`와 `default`에서 쓸 수 있고, `switch`가 끝나면 사라집니다.
- `switch` 뒤에서 `job`을 쓰면 04-6과 같은 오류 C2065가 납니다.

### 04-14 조건 연산자와 타입

조건 연산자 `조건 ? 값1 : 값2`는 식이므로 결과의 타입이 하나로 정해져야 합니다. `값1`과 `값2`의 타입이 같으면 그 타입이 결과의 타입입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    int hp = 0;

    cout << "상태: " << (hp > 0 ? "생존" : "사망") << endl;

    string status = hp > 0 ? "alive" : "dead";
    cout << "status: " << status << endl;

    hp = 75;
    status = hp > 0 ? "alive" : "dead";
    cout << "status: " << status << endl;
    return 0;
}
```

**실행 결과**

```text
상태: 사망
status: dead
status: alive
```

- `"생존"`과 `"사망"`은 둘 다 문자열이므로 결과도 문자열이고 `cout`으로 바로 출력됩니다. `<<`와 함께 쓸 때는 조건 연산자 전체를 괄호로 묶습니다.
- `"alive"`와 `"dead"` 가운데 고른 문자열로 `string` 변수를 초기화하거나 대입할 수 있습니다.

**두 값의 타입이 다른 수일 때**

`int`와 `double`처럼 서로 바뀔 수 있는 수이면 Chapter 03의 암시적 변환 규칙에 따라 더 넓은 타입으로 맞춰집니다. 어느 쪽이 골라지든 결과의 타입은 같습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int attack = 15;
    bool isCritical = false;

    cout << "배율: " << (isCritical ? 1.5 : 1) << endl;
    cout << "배율의 크기: " << sizeof(isCritical ? 1.5 : 1) << endl;

    int damage = attack * (isCritical ? 1.5 : 1);
    cout << "피해: " << damage << endl;
    return 0;
}
```

빌드하면 경고가 하나 나옵니다.

```text
warning C4244: '초기화 중': 'double'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

**실행 결과**

```text
배율: 1
배율의 크기: 8
피해: 15
```

- `isCritical`이 `false`라서 고른 값은 정수 `1`이지만, 결과의 타입은 `1.5`에 맞춘 `double`입니다. `sizeof`가 8인 것으로 확인할 수 있습니다.
- 그래서 `attack * (isCritical ? 1.5 : 1)`은 `double`이고, `int`인 `damage`에 넣을 때 경고 C4244가 나옵니다. `static_cast<int>(attack * (isCritical ? 1.5 : 1.0))`으로 변환을 드러내면 경고가 사라집니다.

**두 값의 타입을 맞출 수 없을 때**

정수와 문자열처럼 한 타입으로 맞출 수 없는 두 값을 쓰면 오류입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 0;

    cout << "HP: " << (hp > 0 ? hp : "dead") << endl;
    return 0;
}
```

```text
error C2446: ':': 'const char [5]'에서 'int'(으)로 변환되지 않았습니다.
```

살아 있으면 HP의 수를, 쓰러졌으면 `dead`를 출력하려는 코드입니다. `hp`는 `int`이고 `"dead"`는 문자열이라 결과의 타입을 하나로 정할 수 없습니다. 이런 경우는 조건 연산자 대신 `if`와 `else`로 나눕니다.

```cpp
#include <iostream>
using namespace std;

enum class Job { Warrior, Mage };

int main()
{
    int hp = 0;
    int input = 2;

    if (hp > 0)
    {
        cout << "HP: " << hp << endl;
    }
    else
    {
        cout << "HP: dead" << endl;
    }

    Job job = input == 1 ? Job::Warrior : Job::Mage;
    cout << "직업의 값: " << static_cast<int>(job) << endl;
    return 0;
}
```

**실행 결과**

```text
HP: dead
직업의 값: 1
```

- `if`와 `else`의 블록은 각각 다른 문장이므로 타입을 맞출 필요가 없습니다.
- `Job::Warrior`와 `Job::Mage`는 둘 다 `Job`이므로 조건 연산자로 고를 수 있습니다.

| 두 값 | 결과의 타입 | 예 |
|---|---|---|
| 같은 타입 | 그 타입 | `hp > 0 ? "생존" : "사망"` |
| `int`와 `double` | `double` | `isCritical ? 1.5 : 1` |
| 같은 `enum class` | 그 열거형 | `input == 1 ? Job::Warrior : Job::Mage` |
| 정수와 문자열 | 오류 C2446 | `hp > 0 ? hp : "dead"` |

### 04-15 종합: 상점 메뉴

상점에서 메뉴 하나를 골라 처리하는 프로그램입니다. 플레이어는 골드 120과 Potion 1개를 가지고 있습니다.

- 메뉴는 `enum class MenuItem`으로 만들고 번호가 1부터 시작하도록 `Buy = 1`로 정합니다.
- 메뉴 번호는 `cin >> input`의 성공 여부를 검사해 읽고, 범위를 검사한 뒤 `MenuItem`으로 바꿉니다.
- 초기화 구문이 있는 `switch`로 메뉴를 나누고, 변수를 선언하는 `case`는 중괄호로 감쌉니다.
- 물건 이름은 `string`으로 입력받아 `==`로 비교합니다.
- 골드가 충분한지는 초기화 구문이 있는 `if`로 검사합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

enum class MenuItem { Buy = 1, Sell, Exit };

int main()
{
    int gold = 120;
    int potionCount = 1;

    cout << "=== 상점 ===" << endl;
    cout << "골드 " << gold << ", Potion " << potionCount << "개" << endl;
    cout << "1. 사기  2. 팔기  3. 나가기" << endl;
    cout << "번호: ";

    int input;

    if (!(cin >> input))
    {
        cout << "숫자를 입력해야 합니다." << endl;
        return 0;
    }

    if (input < 1 || input > 3)
    {
        cout << "1에서 3 사이의 번호를 입력해야 합니다." << endl;
        return 0;
    }

    switch (MenuItem menu = static_cast<MenuItem>(input); menu)
    {
    case MenuItem::Buy:
    {
        string name;
        cout << "살 물건: ";
        cin >> name;

        int price = 0;

        if (name == "Potion")
        {
            price = 50;
        }
        else if (name == "Elixir")
        {
            price = 200;
        }
        else if (name == "Sword")
        {
            price = 300;
        }

        if (price == 0)
        {
            cout << "팔지 않는 물건입니다: " << name << endl;
        }
        else if (int remain = gold - price; remain < 0)
        {
            cout << "골드가 " << -remain << " 부족합니다." << endl;
        }
        else
        {
            gold = remain;
            potionCount += (name == "Potion" ? 1 : 0);
            cout << name << " 구매, 가격 " << price << endl;
        }
        break;
    }
    case MenuItem::Sell:
    {
        string name;
        cout << "팔 물건: ";
        cin >> name;

        if (name != "Potion")
        {
            cout << "가지고 있지 않은 물건입니다: " << name << endl;
        }
        else
        {
            int sellPrice = 50 / 2;
            potionCount--;
            gold += sellPrice;
            cout << "Potion 판매, 받은 골드 " << sellPrice << endl;
        }
        break;
    }
    case MenuItem::Exit:
        cout << "상점을 나갑니다." << endl;
        break;
    }

    cout << "골드 " << gold << ", Potion " << potionCount << "개" << endl;
    return 0;
}
```

`1`, `Potion`을 입력한 경우입니다.

**실행 결과**

```text
=== 상점 ===
골드 120, Potion 1개
1. 사기  2. 팔기  3. 나가기
번호: 1
살 물건: Potion
Potion 구매, 가격 50
골드 70, Potion 2개
```

`1`, `Sword`를 입력한 경우입니다.

**실행 결과**

```text
=== 상점 ===
골드 120, Potion 1개
1. 사기  2. 팔기  3. 나가기
번호: 1
살 물건: Sword
골드가 180 부족합니다.
골드 120, Potion 1개
```

`2`, `Potion`을 입력한 경우입니다.

**실행 결과**

```text
=== 상점 ===
골드 120, Potion 1개
1. 사기  2. 팔기  3. 나가기
번호: 2
팔 물건: Potion
Potion 판매, 받은 골드 25
골드 145, Potion 0개
```

`abc`를 입력한 경우입니다.

**실행 결과**

```text
=== 상점 ===
골드 120, Potion 1개
1. 사기  2. 팔기  3. 나가기
번호: abc
숫자를 입력해야 합니다.
```

- `if (!(cin >> input))`은 "읽기에 실패했다면"입니다. `cin >> input`을 괄호로 묶고 `!`를 붙였습니다. 숫자가 아닌 입력은 여기서 걸러져 프로그램이 끝나고, 범위를 벗어난 번호는 바로 아래 `if (input < 1 || input > 3)`에서 걸러집니다.
- 범위 검사를 통과한 `input`만 `MenuItem`으로 바뀌므로 `menu`는 세 열거 상수 가운데 하나입니다. 그래서 `switch`에 `default`를 두지 않았습니다.
- `case MenuItem::Buy:`와 `case MenuItem::Sell:`은 각각 `string name`을 선언하므로 중괄호로 감쌌습니다. 두 `name`은 서로 다른 변수입니다.
- `else if (int remain = gold - price; remain < 0)`처럼 초기화 구문은 `else if`에도 쓸 수 있습니다. `remain`은 이 `else if`와 그 뒤의 `else`에서 쓰입니다. 음수이면 부족한 금액을 출력하고, 아니면 `gold`에 넣습니다.
- `Sword`의 가격은 300이고 가진 골드는 120이므로 `remain`은 -180입니다.

## 연습문제

정답 코드는 입력 안내문을 출력하지 않습니다. 입력 예의 값을 그대로 입력하면 출력 예와 같은 결과가 나옵니다. 이름과 명령어는 영문으로 입력합니다.

### 쉬움

#### 1. 점수로 등급 나누기

점수를 입력받아 90점 이상이면 `A`, 80점 이상이면 `B`, 70점 이상이면 `C`, 나머지는 `F`를 출력하세요.

**입력 예**

```text
85
```

**출력 예**

```text
B
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int score;

    cin >> score;

    if (score >= 90)
    {
        cout << "A" << endl;
    }
    else if (score >= 80)
    {
        cout << "B" << endl;
    }
    else if (score >= 70)
    {
        cout << "C" << endl;
    }
    else
    {
        cout << "F" << endl;
    }

    return 0;
}
```

조건문의 모양은 C와 같고 입력과 출력만 `cin`, `cout`으로 바뀝니다.

</details>

#### 2. 두 이름이 같은지 검사하기

이름 두 개를 입력받아 같으면 `같은 이름입니다.`, 다르면 `다른 이름입니다.`를 출력하세요.

**입력 예**

```text
Arin arin
```

**출력 예**

```text
다른 이름입니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string first;
    string second;

    cin >> first >> second;

    if (first == second)
    {
        cout << "같은 이름입니다." << endl;
    }
    else
    {
        cout << "다른 이름입니다." << endl;
    }

    return 0;
}
```

`string`의 `==`는 대문자와 소문자를 다른 글자로 봅니다. `Arin`과 `arin`은 첫 글자가 다르므로 다른 이름입니다.

</details>

#### 3. 숫자가 아닌 입력 걸러 내기

정수 하나를 입력받아 그 두 배를 출력하세요. 정수로 읽을 수 없는 입력이면 `숫자가 아닙니다.`를 출력합니다.

**입력 예**

```text
21
```

**출력 예**

```text
42
```

**입력 예 2**

```text
abc
```

**출력 예 2**

```text
숫자가 아닙니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int n;

    if (cin >> n)
    {
        cout << n * 2 << endl;
    }
    else
    {
        cout << "숫자가 아닙니다." << endl;
    }

    return 0;
}
```

`cin >> n`은 읽기에 성공했을 때 참입니다. 실패했을 때는 `n`을 쓰지 않습니다.

</details>

#### 4. 초기화 구문으로 옮기기

아래 프로그램의 `shortage`는 조건문에서만 쓰는 변수입니다. 초기화 구문이 있는 `if`로 고쳐서 `shortage`가 조건문 안에서만 살아 있게 하세요. 출력은 그대로여야 합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int gold = 120;
    int price = 50;
    int count = 3;

    int shortage = price * count - gold;

    if (shortage > 0)
    {
        cout << shortage << " 골드가 부족합니다." << endl;
    }
    else
    {
        cout << "구매했습니다." << endl;
    }

    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
30 골드가 부족합니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int gold = 120;
    int price = 50;
    int count = 3;

    if (int shortage = price * count - gold; shortage > 0)
    {
        cout << shortage << " 골드가 부족합니다." << endl;
    }
    else
    {
        cout << "구매했습니다." << endl;
    }

    return 0;
}
```

선언을 괄호 안으로 옮기고 세미콜론 뒤에 조건식을 씁니다. `shortage`는 `else`가 끝나면 사라집니다.

</details>

#### 5. 방향 이름 출력하기

`enum class Direction { Up, Down, Left, Right };`를 정의하세요. 정수를 입력받아 `Direction`으로 바꾸고 `switch`로 `위`, `아래`, `왼쪽`, `오른쪽`을 출력합니다. 어느 열거 상수에도 해당하지 않으면 `default`에서 `알 수 없는 방향`을 출력합니다.

**입력 예**

```text
3
```

**출력 예**

```text
오른쪽
```

**입력 예 2**

```text
8
```

**출력 예 2**

```text
알 수 없는 방향
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

enum class Direction { Up, Down, Left, Right };

int main()
{
    int input;

    cin >> input;

    Direction direction = static_cast<Direction>(input);

    switch (direction)
    {
    case Direction::Up:
        cout << "위" << endl;
        break;
    case Direction::Down:
        cout << "아래" << endl;
        break;
    case Direction::Left:
        cout << "왼쪽" << endl;
        break;
    case Direction::Right:
        cout << "오른쪽" << endl;
        break;
    default:
        cout << "알 수 없는 방향" << endl;
        break;
    }

    return 0;
}
```

범위 검사 없이 바꾼 값은 열거 상수가 아닐 수 있으므로 `default`가 받습니다. `case` 뒤에는 `Direction::`을 붙여 씁니다.

</details>

### 보통

#### 6. 직업별 시작 능력치

직업 번호를 입력받아 그 직업의 이름과 시작 능력치를 출력하세요. `enum class Job`을 번호가 1부터 시작하도록 정의하고 `switch`로 나눕니다. 번호가 1\~3이 아니면 `없는 직업입니다.`를 출력합니다.

| 번호 | 직업 | HP | 공격력 |
|---|---|---|---|
| 1 | `Warrior` | 150 | 12 |
| 2 | `Mage` | 80 | 25 |
| 3 | `Archer` | 100 | 18 |

**입력 예**

```text
2
```

**출력 예**

```text
Mage HP 80 공격력 25
```

**입력 예 2**

```text
0
```

**출력 예 2**

```text
없는 직업입니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

enum class Job { Warrior = 1, Mage, Archer };

int main()
{
    int input;

    cin >> input;

    if (input < 1 || input > 3)
    {
        cout << "없는 직업입니다." << endl;
        return 0;
    }

    string name;
    int hp = 0;
    int attack = 0;

    switch (Job job = static_cast<Job>(input); job)
    {
    case Job::Warrior:
        name = "Warrior";
        hp = 150;
        attack = 12;
        break;
    case Job::Mage:
        name = "Mage";
        hp = 80;
        attack = 25;
        break;
    case Job::Archer:
        name = "Archer";
        hp = 100;
        attack = 18;
        break;
    }

    cout << name << " HP " << hp << " 공격력 " << attack << endl;
    return 0;
}
```

`name`, `hp`, `attack`은 `switch` 뒤에서 출력해야 하므로 `switch` 앞에 선언합니다. `job`은 `switch`에서만 쓰므로 초기화 구문에 두었습니다.

</details>

#### 7. 속성 상성

속성은 불, 물, 풀 세 가지이고 불은 풀에, 풀은 물에, 물은 불에 강합니다. 공격하는 쪽과 방어하는 쪽의 속성 번호를 차례로 입력받아 상성을 출력하세요.

- `enum class Element { Fire = 1, Water, Grass };`와 `enum class Matchup { Strong, Weak, Even };`을 정의합니다.
- 먼저 두 속성으로 `Matchup` 값을 정하고, 그 값을 `switch`로 나눠 출력합니다.
- 강하면 `유리: 피해 2배`, 약하면 `불리: 피해 절반`, 같은 속성이면 `보통`을 출력합니다.
- 번호가 1\~3이 아니면 `잘못된 속성 번호입니다.`를 출력합니다.

**입력 예**

```text
1 3
```

**출력 예**

```text
유리: 피해 2배
```

**입력 예 2**

```text
1 2
```

**출력 예 2**

```text
불리: 피해 절반
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

enum class Element { Fire = 1, Water, Grass };
enum class Matchup { Strong, Weak, Even };

int main()
{
    int a;
    int d;

    cin >> a >> d;

    if (a < 1 || a > 3 || d < 1 || d > 3)
    {
        cout << "잘못된 속성 번호입니다." << endl;
        return 0;
    }

    Element attacker = static_cast<Element>(a);
    Element defender = static_cast<Element>(d);
    Matchup matchup = Matchup::Even;

    if ((attacker == Element::Fire && defender == Element::Grass) ||
        (attacker == Element::Grass && defender == Element::Water) ||
        (attacker == Element::Water && defender == Element::Fire))
    {
        matchup = Matchup::Strong;
    }
    else if (attacker != defender)
    {
        matchup = Matchup::Weak;
    }

    switch (matchup)
    {
    case Matchup::Strong:
        cout << "유리: 피해 2배" << endl;
        break;
    case Matchup::Weak:
        cout << "불리: 피해 절반" << endl;
        break;
    case Matchup::Even:
        cout << "보통" << endl;
        break;
    }

    return 0;
}
```

속성이 세 가지뿐이므로 강한 관계가 아니면서 두 속성이 다르면 약한 관계입니다. 판정 결과를 `Matchup`에 담아 두면 판정하는 코드와 출력하는 코드가 나뉩니다. `Element`와 `Matchup`은 서로 다른 `enum class`라서 `attacker == Matchup::Strong`처럼 잘못 견주면 빌드 오류가 납니다.

</details>

#### 8. HP 상태를 문자열로 고르기

현재 HP와 최대 HP를 입력받아 HP의 비율을 정수 퍼센트로 구하세요. 비율이 70 이상이면 `정상`, 30 이상이면 `주의`, 나머지는 `위험`을 조건 연산자로 골라 `string` 변수에 담고, 첫 줄에 `HP 현재/최대 상태`를 출력합니다. 둘째 줄에는 비율이 30 미만인지에 따라 `회복 필요: 예` 또는 `회복 필요: 아니오`를 조건 연산자로 출력합니다.

**입력 예**

```text
45 120
```

**출력 예**

```text
HP 45/120 주의
회복 필요: 아니오
```

**입력 예 2**

```text
20 120
```

**출력 예 2**

```text
HP 20/120 위험
회복 필요: 예
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

int main()
{
    int hp;
    int maxHp;

    cin >> hp >> maxHp;

    int percent = hp * 100 / maxHp;
    string status = percent >= 70 ? "정상" : (percent >= 30 ? "주의" : "위험");

    cout << "HP " << hp << "/" << maxHp << " " << status << endl;
    cout << "회복 필요: " << (percent < 30 ? "예" : "아니오") << endl;
    return 0;
}
```

조건 연산자의 두 값이 모두 문자열이므로 결과도 문자열입니다. 거짓일 때의 값 자리에 조건 연산자를 한 번 더 써서 세 갈래를 만들었고, 읽기 쉽게 괄호로 묶었습니다. `cout`에 바로 쓸 때는 조건 연산자 전체를 괄호로 묶습니다.

</details>

### 어려움

#### 9. 가위바위보 판정

나와 상대가 낸 손의 번호를 차례로 입력받아 승패를 판정하세요. 번호는 1 바위, 2 보, 3 가위입니다.

- `enum class Hand { Rock = 1, Paper, Scissors };`와 `enum class Result { Win, Lose, Draw };`를 정의합니다.
- `Hand`를 받아 이름을 돌려주는 함수 `const char* HandName(Hand hand)`를 만들어 두 손의 이름을 출력합니다.
- 판정 결과를 `Result` 변수에 담은 뒤 `switch`로 `승리`, `패배`, `무승부`를 출력합니다.
- 두 값을 정수로 읽지 못하면 `숫자 두 개를 입력해야 합니다.`를, 번호가 1\~3이 아니면 `1에서 3 사이의 번호를 입력해야 합니다.`를 출력합니다.

**입력 예**

```text
3 2
```

**출력 예**

```text
나: 가위
상대: 보
결과: 승리
```

**입력 예 2**

```text
1 1
```

**출력 예 2**

```text
나: 바위
상대: 바위
결과: 무승부
```

**입력 예 3**

```text
4 1
```

**출력 예 3**

```text
1에서 3 사이의 번호를 입력해야 합니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

enum class Hand { Rock = 1, Paper, Scissors };
enum class Result { Win, Lose, Draw };

const char* HandName(Hand hand)
{
    switch (hand)
    {
    case Hand::Rock:
        return "바위";
    case Hand::Paper:
        return "보";
    case Hand::Scissors:
        return "가위";
    default:
        return "알 수 없음";
    }
}

int main()
{
    int a;
    int b;

    if (!(cin >> a >> b))
    {
        cout << "숫자 두 개를 입력해야 합니다." << endl;
        return 0;
    }

    if (a < 1 || a > 3 || b < 1 || b > 3)
    {
        cout << "1에서 3 사이의 번호를 입력해야 합니다." << endl;
        return 0;
    }

    Hand mine = static_cast<Hand>(a);
    Hand other = static_cast<Hand>(b);
    Result result = Result::Lose;

    if (mine == other)
    {
        result = Result::Draw;
    }
    else if ((mine == Hand::Rock && other == Hand::Scissors) ||
             (mine == Hand::Paper && other == Hand::Rock) ||
             (mine == Hand::Scissors && other == Hand::Paper))
    {
        result = Result::Win;
    }

    cout << "나: " << HandName(mine) << endl;
    cout << "상대: " << HandName(other) << endl;

    switch (result)
    {
    case Result::Win:
        cout << "결과: 승리" << endl;
        break;
    case Result::Lose:
        cout << "결과: 패배" << endl;
        break;
    case Result::Draw:
        cout << "결과: 무승부" << endl;
        break;
    }

    return 0;
}
```

- `HandName`은 `case`마다 `return`으로 함수를 끝내므로 `break`가 필요 없습니다. `default`가 없으면 열거 상수가 아닌 값이 들어왔을 때 돌려줄 값이 없으므로 `default`에서도 문자열을 돌려줍니다.
- `result`를 `Result::Lose`로 시작하고 비긴 경우와 이긴 경우만 바꿉니다. 이긴 경우는 세 가지 조합을 `||`로 묶었습니다.
- 손과 결과를 서로 다른 `enum class`로 만들었으므로 `mine == Result::Win`처럼 섞어 쓰면 빌드 오류가 납니다.

</details>

#### 10. 명령어 해석기

명령어 한 줄을 해석해 실행하는 프로그램을 만드세요. 입력은 명령어 단어 하나와 정수 인자 하나입니다. 플레이어의 HP는 50, 최대 HP는 100, 위치는 0입니다.

| 입력 | 하는 일 | 출력 |
|---|---|---|
| `attack N` | Slime을 N번 공격한다. 한 번에 15의 피해를 준다. N은 1\~3 | `Slime에게 45 피해` |
| `heal N` | HP를 N 회복한다. 최대 HP를 넘지 않는다. N은 1 이상 | `HP 50 -> 70` |
| `move N` | 위치를 N만큼 옮긴다. N은 음수도 된다 | `위치 0 -> 5` |
| `quit` | 인자 없이 끝낸다 | `게임을 끝냅니다.` |

- 명령어 단어를 `enum class Command { Attack, Heal, Move, Quit, Unknown };`의 값으로 먼저 바꿉니다.
- 모르는 단어이면 `알 수 없는 명령: ` 뒤에 그 단어를 출력하고 끝냅니다.
- `quit`이 아닌 명령은 정수 인자를 읽습니다. 초기화 구문이 있는 `if`에서 인자를 읽고, 읽지 못하면 `숫자 인자가 필요합니다: ` 뒤에 명령어 단어를 출력합니다.
- 인자를 읽었으면 `Command`를 `switch`로 나눠 실행합니다. `attack`의 인자가 1\~3이 아니면 `공격 횟수는 1에서 3 사이입니다.`, `heal`의 인자가 1보다 작으면 `회복량은 1 이상이어야 합니다.`를 출력합니다.

**입력 예**

```text
heal 70
```

**출력 예**

```text
HP 50 -> 100
```

**입력 예 2**

```text
attack x
```

**출력 예 2**

```text
숫자 인자가 필요합니다: attack
```

**입력 예 3**

```text
dance 3
```

**출력 예 3**

```text
알 수 없는 명령: dance
```

**입력 예 4**

```text
attack 3
```

**출력 예 4**

```text
Slime에게 45 피해
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <algorithm>
using namespace std;

enum class Command { Attack, Heal, Move, Quit, Unknown };

int main()
{
    const int MaxHp = 100;
    int hp = 50;
    int position = 0;

    string word;

    cin >> word;

    Command command = Command::Unknown;

    if (word == "attack")
    {
        command = Command::Attack;
    }
    else if (word == "heal")
    {
        command = Command::Heal;
    }
    else if (word == "move")
    {
        command = Command::Move;
    }
    else if (word == "quit")
    {
        command = Command::Quit;
    }

    if (command == Command::Unknown)
    {
        cout << "알 수 없는 명령: " << word << endl;
        return 0;
    }

    if (command == Command::Quit)
    {
        cout << "게임을 끝냅니다." << endl;
        return 0;
    }

    if (int amount; cin >> amount)
    {
        switch (command)
        {
        case Command::Attack:
            if (amount >= 1 && amount <= 3)
            {
                cout << "Slime에게 " << amount * 15 << " 피해" << endl;
            }
            else
            {
                cout << "공격 횟수는 1에서 3 사이입니다." << endl;
            }
            break;
        case Command::Heal:
        {
            if (amount < 1)
            {
                cout << "회복량은 1 이상이어야 합니다." << endl;
                break;
            }

            int after = min(hp + amount, MaxHp);
            cout << "HP " << hp << " -> " << after << endl;
            hp = after;
            break;
        }
        case Command::Move:
            cout << "위치 " << position << " -> " << position + amount << endl;
            position += amount;
            break;
        default:
            break;
        }
    }
    else
    {
        cout << "숫자 인자가 필요합니다: " << word << endl;
    }

    return 0;
}
```

- 프로그램은 세 단계로 나뉩니다. 단어를 `Command`로 바꾸는 단계, 인자를 읽는 단계, 명령을 실행하는 단계입니다. `string`은 `switch`에 쓸 수 없으므로 첫 단계에서 `if`와 `==`로 `Command`를 정해 두고, 실행은 `switch`로 나눕니다.
- 잘못된 입력은 세 가지로 구분됩니다. 모르는 단어는 `Command::Unknown`으로, 숫자가 아닌 인자는 `cin >> amount`의 실패로, 범위를 벗어난 인자는 `case` 안의 `if`로 걸러집니다.
- `amount`는 인자를 읽은 블록에서만 쓰므로 초기화 구문에 선언했습니다. `else`에서는 `amount`에 읽은 값이 없으므로 쓰지 않습니다.
- `case Command::Heal:`은 `after`를 선언하므로 중괄호로 감쌌습니다. `Unknown`과 `Quit`은 앞에서 이미 처리했으므로 `default`는 아무 일도 하지 않습니다.

</details>

---

[<< 이전 문서](./03-operators.md) / [다음 문서 >>](./05-loops.md)

[상위 문서로 돌아가기](./README.md)
