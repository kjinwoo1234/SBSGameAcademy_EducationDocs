# Chapter 21 구조체와 사용자 정의 자료형 1

## 학습 목표

- 이름, HP, 공격력처럼 자료형이 다른 값 여러 개를 따로 된 변수로 다룰 때 생기는 불편을 설명하고, 구조체가 왜 필요한지 말할 수 있다.
- `struct`로 구조체를 정의하고, 그 구조체 자료형의 변수를 선언할 수 있다.
- 점(`.`) 연산자로 멤버에 값을 넣고 읽고, `scanf`로 멤버에 값을 입력받을 수 있다.
- 순서대로 초기화, 일부만 초기화, `{ 0 }`, 멤버 이름을 지정한 초기화를 구분해서 쓸 수 있다.
- 문자열 멤버는 `=`로 바꿀 수 없고 `strcpy`로 바꾼다는 점, 구조체 변수끼리는 `=`로 통째로 복사되지만 `==`로 비교할 수는 없다는 점을 설명할 수 있다.
- `sizeof`로 구조체의 크기를 구하고, 멤버가 메모리에 어떤 순서로 놓이는지 그림으로 그릴 수 있다.
- 구조체 배열을 선언하고 반복문으로 모든 원소를 출력, 입력, 검색할 수 있다.
- 구조체 포인터로 멤버에 접근할 때 `(*p).hp`와 `p->hp`가 같다는 점을 설명하고, 포인터로 구조체 배열을 돌 수 있다.
- 구조체를 함수에 값으로 넘길 때와 포인터로 넘길 때의 차이를 그림으로 설명하고, 읽기만 하는 함수에는 `const` 구조체 포인터를 쓸 수 있다.
- 구조체 배열을 길이와 함께 함수에 넘겨 출력, 수정, 검색하는 함수를 만들 수 있다.

## 본문

### 21-1 여러 정보를 한 덩어리로 묶어야 하는 이유

게임 캐릭터 하나에는 여러 정보가 붙어 있습니다. 이름은 문자열, HP는 정수, 공격력도 정수입니다. 지금까지 배운 방법으로는 정보 하나마다 변수를 하나씩 만들어야 합니다. 캐릭터 두 명을 만들면 다음과 같습니다.

```c
#include <stdio.h>

int main(void)
{
    char name1[20] = "Arin";
    int hp1 = 120;
    int attack1 = 15;

    char name2[20] = "Bora";
    int hp2 = 90;
    int attack2 = 22;

    printf("%s HP:%d 공격력:%d\n", name1, hp1, attack1);
    printf("%s HP:%d 공격력:%d\n", name2, hp2, attack2);
    return 0;
}
```

**실행 결과**

```text
Arin HP:120 공격력:15
Bora HP:90 공격력:22
```

결과는 맞지만, 이 방식에는 문제가 여러 가지 있습니다.

| 문제 | 설명 |
|---|---|
| 변수가 너무 많아짐 | 캐릭터 한 명에 변수 세 개가 필요합니다. 캐릭터가 100명이면 변수가 300개입니다. |
| 짝이 쉽게 어긋남 | `name1`과 `hp1`이 같은 캐릭터라는 것은 이름 끝의 숫자로만 알 수 있습니다. `hp2`를 써야 할 곳에 `hp1`을 써도 컴파일러는 모릅니다. |
| 함수에 넘기기 번거로움 | 캐릭터 한 명을 출력하는 함수를 만들면 매개변수가 세 개 필요합니다. 정보가 늘어날 때마다 모든 함수의 매개변수를 고쳐야 합니다. |

이름 배열, HP 배열, 공격력 배열을 따로 만들어 같은 인덱스끼리 짝을 지어도 사정은 비슷합니다. 배열이 세 개로 흩어져 있어서 한 캐릭터를 다른 함수에 넘기려면 배열 세 개와 인덱스를 모두 넘겨야 합니다.

정말 원하는 것은 캐릭터 한 명을 **카드 한 장**처럼 다루는 것입니다.

```text
   캐릭터 카드 한 장              캐릭터 카드 한 장
+------------------------+    +------------------------+
| 이름   : "Arin"        |    | 이름   : "Bora"        |
| HP     : 120           |    | HP     : 90            |
| 공격력 : 15            |    | 공격력 : 22            |
+------------------------+    +------------------------+
```

카드 한 장에는 자료형이 다른 칸이 여러 개 있지만, 들고 다닐 때는 카드 한 장으로 움직입니다. C에서 이런 카드를 만드는 문법이 **구조체**입니다. 구조체는 자료형이 서로 다른 변수 여러 개를 하나로 묶어 새로운 자료형을 만드는 문법입니다.

`int`, `double`, `char`처럼 C가 처음부터 가지고 있는 자료형과 달리, 구조체는 프로그래머가 필요에 맞게 직접 만드는 자료형입니다. 이렇게 직접 만든 자료형을 **사용자 정의 자료형**이라고 부릅니다.

### 21-2 구조체 정의하기

캐릭터 카드를 구조체로 만들면 다음과 같습니다. 이것을 **구조체 정의**라고 합니다.

```c
struct Player
{
    char name[20];
    int hp;
    int attack;
};
```

각 부분의 뜻은 다음과 같습니다.

```text
struct  Player          <- struct: 구조체를 정의한다는 예약어
  |       |                Player: 이 구조체의 이름(태그)
{
    char name[20];      <- 멤버 1: 이름을 담을 char 배열
    int hp;             <- 멤버 2: HP를 담을 int
    int attack;         <- 멤버 3: 공격력을 담을 int
};                      <- 닫는 중괄호 뒤에 세미콜론
```

- **`struct`**는 "지금부터 구조체를 정의한다"는 뜻의 예약어입니다.
- **태그**는 구조체에 붙인 이름입니다. 여기서는 `Player`입니다. 변수 이름과 같은 규칙을 따르고, 보통 첫 글자를 대문자로 씁니다.
- **멤버**는 구조체 안에 들어 있는 변수 하나하나입니다. 변수 선언과 똑같이 자료형과 이름을 적고 세미콜론으로 끝냅니다. 배열도 멤버가 될 수 있습니다.
- 닫는 중괄호 `}` 뒤에 **세미콜론**을 꼭 붙입니다. 함수 정의의 `}` 뒤에는 세미콜론이 없어서 자주 빠뜨립니다. 빠뜨리면 빌드 오류가 나는데, 오류 목록은 세미콜론이 빠진 줄이 아니라 그다음 줄을 가리키는 경우가 많습니다. 구조체 바로 아래 줄에서 이상한 오류가 나면 `};`부터 확인합니다.

구조체 정의는 **틀**입니다. 붕어빵 틀을 만들었다고 붕어빵이 생기지 않듯이, 구조체를 정의해도 메모리에 값이 들어갈 칸은 아직 하나도 생기지 않습니다. "이름 칸, HP 칸, 공격력 칸이 이 순서로 붙어 있는 자료형이 있다"고 컴파일러에게 알려 줄 뿐입니다. 실제 칸은 이 틀로 변수를 만들 때 생깁니다.

새로 만든 자료형의 이름은 `Player`가 아니라 `struct Player`입니다. 두 단어가 함께 하나의 자료형 이름입니다. `int`로 정수 변수를 만들 듯이, `struct Player`로 캐릭터 변수를 만듭니다.

```text
int            score;      <- 자료형 int,           변수 이름 score
struct Player  hero;       <- 자료형 struct Player, 변수 이름 hero
```

구조체 정의는 보통 `#include` 줄 아래, 모든 함수보다 위에 적습니다. 전역 변수처럼 그 아래에 있는 모든 함수가 이 자료형을 쓸 수 있게 하기 위해서입니다. `main` 안에서 정의하면 `main` 안에서만 쓸 수 있습니다.

멤버가 모두 정수인 간단한 구조체도 만들 수 있습니다. 게임 화면의 좌표처럼 x와 y가 늘 함께 다니는 값을 묶을 때 씁니다.

```c
struct Point
{
    int x;
    int y;
};
```

### 21-3 구조체 변수와 멤버 접근 연산자 `.`

구조체 변수를 만들면 멤버마다 칸이 생깁니다. 이 칸을 쓰려면 **멤버 접근 연산자** `.`(점)을 씁니다. `변수이름.멤버이름`은 "이 변수 안의 이 멤버 칸"이라는 뜻입니다.

```c
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int main(void)
{
    struct Point pos;

    pos.x = 3;
    pos.y = 7;
    printf("x = %d, y = %d\n", pos.x, pos.y);

    pos.x = pos.x + 2;
    printf("오른쪽으로 2칸 이동: (%d, %d)\n", pos.x, pos.y);
    return 0;
}
```

**실행 결과**

```text
x = 3, y = 7
오른쪽으로 2칸 이동: (5, 7)
```

`struct Point pos;`로 변수 `pos`가 생기면서 `x` 칸과 `y` 칸이 함께 생깁니다. `pos.x = 3;`은 `pos` 안의 `x` 칸에 3을 넣습니다. `pos.x = pos.x + 2;`는 `x` 칸의 값 3을 읽어 2를 더한 5를 다시 `x` 칸에 넣습니다. `y` 칸은 건드리지 않았으므로 7 그대로입니다.

```text
pos.x = 3; pos.y = 7; 실행 후         pos.x = pos.x + 2; 실행 후

pos                                  pos
+-----+-----+                        +-----+-----+
|  x  |  y  |                        |  x  |  y  |
|  3  |  7  |                        |  5  |  7  |
+-----+-----+                        +-----+-----+
```

`pos.x`는 `int` 변수 하나와 똑같이 쓸 수 있습니다. `pos.x++`, `pos.x += 2`, `pos.x > 0` 같은 식이 모두 됩니다.

같은 구조체로 변수를 여러 개 만들면, 변수마다 자기만의 멤버 칸을 따로 가집니다.

```c
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int main(void)
{
    struct Point a;
    struct Point b;

    a.x = 1;
    a.y = 2;
    b.x = 10;
    b.y = 20;

    printf("a: (%d, %d)\n", a.x, a.y);
    printf("b: (%d, %d)\n", b.x, b.y);
    return 0;
}
```

**실행 결과**

```text
a: (1, 2)
b: (10, 20)
```

`a.x`와 `b.x`는 멤버 이름은 같지만 서로 다른 칸입니다. 틀 하나로 붕어빵을 두 개 구우면 붕어빵마다 팥이 따로 들어 있는 것과 같습니다.

```text
a                     b
+-----+-----+         +-----+-----+
|  x  |  y  |         |  x  |  y  |
|  1  |  2  |         | 10  | 20  |
+-----+-----+         +-----+-----+
```

멤버 이름은 반드시 변수 이름과 함께 써야 합니다. `main` 안에서 `x = 5;`처럼 멤버 이름만 쓰면 Visual Studio가 오류 C2065를 보여 줍니다. "`x`는 선언되지 않은 식별자"라는 뜻입니다. `x`는 `struct Point` 안에서만 의미가 있는 이름이라서, 어느 변수의 `x`인지 `a.x`, `b.x`처럼 밝혀야 합니다.

멤버에 키보드로 값을 입력받을 때도 일반 변수와 같이 `&`를 붙입니다. `scanf`는 값을 넣을 칸의 주소가 필요하기 때문입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int main(void)
{
    struct Point pos;

    printf("좌표 입력: ");
    scanf("%d %d", &pos.x, &pos.y);
    printf("입력한 좌표: (%d, %d)\n", pos.x, pos.y);
    return 0;
}
```

**실행 결과** (4와 9를 입력한 경우)

```text
좌표 입력: 4 9
입력한 좌표: (4, 9)
```

`&pos.x`는 `&(pos.x)`, 곧 "`pos`의 `x` 칸의 주소"로 읽힙니다. `.`이 `&`보다 먼저 계산되기 때문입니다. 괄호를 붙여 `&(pos.x)`로 적어도 뜻은 같습니다.

### 21-4 구조체 초기화

구조체 변수도 선언과 동시에 값을 넣을 수 있습니다. 배열처럼 중괄호 안에 값을 적으면, **멤버를 정의한 순서대로** 하나씩 들어갑니다.

```text
struct Player
{
    char name[20];      <- 첫 번째 값 "Arin"
    int hp;             <- 두 번째 값 120
    int attack;         <- 세 번째 값 15
};

struct Player a = { "Arin", 120, 15 };
```

값을 일부만 적으면, 적지 않은 뒤쪽 멤버는 모두 0이 됩니다. 배열을 일부만 초기화하면 나머지 칸이 0이 되는 것과 같은 규칙입니다. `{ 0 }`이라고 쓰면 모든 멤버가 0이 됩니다. `char` 배열 멤버가 0으로 채워지면 첫 칸이 `'\0'`이므로 빈 문자열이 됩니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player a = { "Arin", 120, 15 };
    struct Player b = { "Bora" };
    struct Player c = { 0 };

    printf("a: %s %d %d\n", a.name, a.hp, a.attack);
    printf("b: %s %d %d\n", b.name, b.hp, b.attack);
    printf("c: [%s] %d %d\n", c.name, c.hp, c.attack);
    return 0;
}
```

**실행 결과**

```text
a: Arin 120 15
b: Bora 0 0
c: [] 0 0
```

| 변수 | 초기화 | `name` | `hp` | `attack` |
|---|---|---|---|---|
| `a` | `{ "Arin", 120, 15 }` | `"Arin"` | 120 | 15 |
| `b` | `{ "Bora" }` | `"Bora"` | 0 (적지 않음) | 0 (적지 않음) |
| `c` | `{ 0 }` | 빈 문자열 | 0 | 0 |

`c`의 이름은 빈 문자열이라서 `[%s]`의 대괄호 사이에 아무것도 나오지 않았습니다.

멤버가 많아지면 순서를 헷갈리기 쉽습니다. 이때는 중괄호 안에 `.멤버이름 = 값` 모양으로 멤버 이름을 직접 적을 수 있습니다. 이것을 **지정 초기화**라고 합니다. 이름을 적으므로 순서를 바꿔 적어도 되고, 적지 않은 멤버는 0이 됩니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player d = { .hp = 90, .name = "Cora" };

    printf("d: %s %d %d\n", d.name, d.hp, d.attack);
    return 0;
}
```

**실행 결과**

```text
d: Cora 90 0
```

`.hp = 90`을 먼저 적었지만 `hp` 칸에 정확히 들어갔고, 적지 않은 `attack`은 0입니다.

초기화할 때 주의할 점이 두 가지 있습니다.

- 중괄호로 한꺼번에 값을 넣는 것은 **선언할 때만** 됩니다. `struct Player e;`로 선언한 뒤 다음 줄에서 `e = { "Dan", 80, 10 };`이라고 쓰면 빌드 오류가 납니다. 선언 뒤에는 `e.hp = 80;`처럼 멤버마다 따로 넣습니다. 배열도 같은 규칙이었습니다.
- 초기화하지 않은 지역 구조체 변수의 멤버에는 지역 변수와 마찬가지로 쓰레기값이 들어 있습니다. 값을 넣기 전에 읽을 일이 있다면 `{ 0 }`으로 초기화해 둡니다.

### 21-5 문자열 멤버 다루기

`name`처럼 `char` 배열인 멤버는 다른 멤버와 다르게 다뤄야 할 때가 있습니다. 정수 멤버는 `a.hp = 50;`으로 바꿀 수 있지만, 이름을 같은 방식으로 바꾸면 빌드되지 않습니다.

```c
struct Player hero = { "Arin", 120, 15 };
hero.name = "Dan";      /* 빌드 오류 */
```

Visual Studio는 이 줄에 오류 C2106을 보여 줍니다. `=`의 왼쪽에는 값을 넣을 수 있는 칸이 와야 하는데 그렇지 않다는 뜻입니다. `hero.name`은 `char` 배열이고, 배열에는 `=`로 다른 문자열을 통째로 넣을 수 없기 때문입니다. 구조체 밖의 `char` 배열에서도 똑같은 규칙이었습니다.

문자열 멤버의 내용을 바꾸려면 `strcpy`를 씁니다. `strcpy`는 `<string.h>`에 들어 있고, `scanf`처럼 Visual Studio에서 C4996이 나는 함수라서 맨 위에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다. 한 글자만 바꿀 때는 배열 칸에 바로 넣고, 길이는 `strlen`으로 구합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player hero = { "Arin", 120, 15 };

    printf("처음 이름: %s\n", hero.name);

    strcpy(hero.name, "Dan");
    printf("바꾼 이름: %s\n", hero.name);

    hero.name[0] = 'J';
    printf("첫 글자 변경: %s\n", hero.name);

    printf("이름 길이: %zu\n", strlen(hero.name));
    return 0;
}
```

**실행 결과**

```text
처음 이름: Arin
바꾼 이름: Dan
첫 글자 변경: Jan
이름 길이: 3
```

`hero.name`은 "`hero` 안의 `name` 배열"이므로, 배열 이름을 쓰던 자리에 그대로 쓰면 됩니다. `strcpy(hero.name, "Dan")`은 그 배열에 `"Dan"`을 복사하고, `hero.name[0]`은 그 배열의 첫 칸입니다. 각 단계에서 `name` 배열의 앞쪽 칸은 다음과 같습니다.

```text
인덱스          [0]  [1]  [2]  [3]  [4]  [5] ...
처음            'A'  'r'  'i'  'n'  '\0' '\0'
strcpy 뒤       'D'  'a'  'n'  '\0' '\0' '\0'
name[0] = 'J'   'J'  'a'  'n'  '\0' '\0' '\0'
```

`strcpy`는 `"Dan"`의 세 글자와 끝의 `'\0'`까지 네 칸을 복사합니다. 원래 `'n'`이 있던 `[3]` 칸이 `'\0'`으로 덮였으므로, `%s`는 `Dan`까지만 출력합니다.

문자열 멤버에 키보드로 입력받을 때는 `&`를 붙이지 않습니다. `hero.name`은 배열 이름이라서 이미 첫 칸의 주소이기 때문입니다. 정수 멤버에는 `&`를 붙입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player hero;

    printf("이름 HP 공격력: ");
    scanf("%s %d %d", hero.name, &hero.hp, &hero.attack);
    printf("[%s] HP %d / 공격력 %d\n", hero.name, hero.hp, hero.attack);
    return 0;
}
```

**실행 결과** (`Eve 100 30`을 입력한 경우)

```text
이름 HP 공격력: Eve 100 30
[Eve] HP 100 / 공격력 30
```

| 멤버 | 자료형 | `scanf`에 넘기는 것 |
|---|---|---|
| `hero.name` | `char[20]` | `hero.name` (`&` 없음) |
| `hero.hp` | `int` | `&hero.hp` |
| `hero.attack` | `int` | `&hero.attack` |

`name` 배열은 20칸이므로 `'\0'` 자리를 빼면 19글자까지 담을 수 있습니다. 더 긴 이름을 입력하면 배열 밖의 메모리, 곧 바로 뒤의 `hp` 칸까지 덮어써서 값이 망가집니다. 이름이 길어질 수 있다면 배열 크기를 넉넉히 잡습니다.

### 21-6 구조체 변수끼리 대입하기와 비교하기

같은 구조체 자료형의 변수끼리는 `=`로 **통째로 대입**할 수 있습니다. 그러면 모든 멤버의 값이 한꺼번에 복사됩니다. 배열끼리는 `=`로 대입할 수 없었지만, 구조체 안에 든 배열은 구조체를 대입할 때 함께 복사됩니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player a = { "Arin", 120, 15 };
    struct Player b;

    b = a;
    printf("복사 직후 b: %s %d %d\n", b.name, b.hp, b.attack);

    b.hp = 50;
    b.name[0] = 'E';
    printf("a: %s %d %d\n", a.name, a.hp, a.attack);
    printf("b: %s %d %d\n", b.name, b.hp, b.attack);
    return 0;
}
```

**실행 결과**

```text
복사 직후 b: Arin 120 15
a: Arin 120 15
b: Erin 50 15
```

`b = a;`는 `a`의 `name` 배열 20칸, `hp`, `attack`을 모두 `b`의 칸으로 복사합니다. 복사가 끝나면 `a`와 `b`는 서로 다른 칸이므로, `b`의 HP와 이름 첫 글자를 바꿔도 `a`는 그대로입니다.

```text
b = a; 직후                          b.hp = 50; b.name[0] = 'E'; 뒤

a                b                   a                b
+--------+       +--------+          +--------+       +--------+
| "Arin" | ----> | "Arin" |          | "Arin" |       | "Erin" |
|  120   | ----> |  120   |          |  120   |       |   50   |
|   15   | ----> |   15   |          |   15   |       |   15   |
+--------+       +--------+          +--------+       +--------+
```

대입과 달리, 구조체 변수끼리 `==`로 비교할 수는 없습니다. `if (a == b)`라고 쓰면 Visual Studio가 오류 C2088을 보여 줍니다. `==` 연산자를 구조체에는 쓸 수 없다는 뜻입니다. 두 구조체가 같은지 알고 싶으면 멤버를 하나씩 비교합니다. 정수 멤버는 `==`로, 문자열 멤버는 `strcmp`로 비교합니다.

```c
#include <stdio.h>
#include <string.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player a = { "Arin", 120, 15 };
    struct Player b = { "Arin", 120, 15 };
    struct Player c = { "Arin", 99, 15 };

    if (strcmp(a.name, b.name) == 0 && a.hp == b.hp && a.attack == b.attack)
    {
        printf("a와 b는 같습니다\n");
    }
    else
    {
        printf("a와 b는 다릅니다\n");
    }

    if (strcmp(a.name, c.name) == 0 && a.hp == c.hp && a.attack == c.attack)
    {
        printf("a와 c는 같습니다\n");
    }
    else
    {
        printf("a와 c는 다릅니다\n");
    }
    return 0;
}
```

**실행 결과**

```text
a와 b는 같습니다
a와 c는 다릅니다
```

`a`와 `b`는 세 멤버가 모두 같아서 `&&`로 이은 조건 세 개가 모두 참입니다. `a`와 `c`는 이름과 공격력은 같지만 HP가 120과 99로 달라서 `a.hp == c.hp`가 거짓이고, 전체 조건도 거짓입니다.

### 21-7 구조체의 크기와 메모리 모양

구조체 변수 하나는 멤버들이 **정의한 순서대로** 메모리에 이어 붙은 모양입니다. `sizeof`로 구조체 자료형이나 변수의 크기를 구할 수 있습니다.

```c
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player hero = { "Arin", 120, 15 };

    printf("struct Point: %zu바이트\n", sizeof(struct Point));
    printf("struct Player: %zu바이트\n", sizeof(struct Player));
    printf("변수 hero: %zu바이트\n", sizeof(hero));
    printf("멤버 hero.name: %zu바이트\n", sizeof(hero.name));
    printf("멤버 hero.hp: %zu바이트\n", sizeof(hero.hp));
    return 0;
}
```

**실행 결과**

```text
struct Point: 8바이트
struct Player: 28바이트
변수 hero: 28바이트
멤버 hero.name: 20바이트
멤버 hero.hp: 4바이트
```

`struct Point`는 4바이트 `int` 두 개라서 8바이트, `struct Player`는 `char` 20칸(20바이트)과 `int` 두 개(8바이트)라서 28바이트입니다. `sizeof`에는 `struct Player` 같은 자료형 이름을 넣어도 되고, `hero` 같은 변수를 넣어도 됩니다. 멤버 하나의 크기도 구할 수 있습니다.

`hero`가 차지하는 28바이트를 그림으로 그리면 다음과 같습니다. 왼쪽 숫자는 `hero`가 시작하는 곳에서 몇 바이트 떨어져 있는지입니다.

```text
       0                   19 20      23 24      27
       +--------------------+---------+---------+
hero   | name (20바이트)     | hp (4)  | attack  |
       | A r i n \0 \0 ...  |   120   |   15    |
       +--------------------+---------+---------+
```

멤버 사이에 빈 바이트가 끼어서 구조체 크기가 멤버 크기의 합보다 커지는 경우도 있습니다. 이 내용은 Chapter 22에서 다룹니다.

### 21-8 구조체 배열

캐릭터가 여러 명이면 구조체로 **배열**을 만듭니다. `struct Player party[3];`은 `struct Player` 세 개가 나란히 있는 배열입니다. `party[0]`, `party[1]`, `party[2]`가 각각 캐릭터 카드 한 장이고, 그 안의 멤버는 `party[1].hp`처럼 인덱스 뒤에 `.`을 붙여 씁니다.

```text
party[1].hp
  |     |
  |     +-- 그 캐릭터의 hp 멤버
  +-------- 배열의 1번 칸: struct Player 하나
```

초기화할 때는 바깥 중괄호 안에 원소 하나마다 안쪽 중괄호를 씁니다. 배열의 칸 개수는 `int` 배열과 같은 방법인 `sizeof(party) / sizeof(party[0])`으로 구합니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player party[3] = {
        { "Arin", 120, 15 },
        { "Bora", 90, 22 },
        { "Cora", 150, 10 }
    };
    int count = (int)(sizeof(party) / sizeof(party[0]));
    int i;

    printf("파티 인원: %d명\n", count);
    for (i = 0; i < count; i++)
    {
        printf("%d번 %s HP:%d 공격력:%d\n", i + 1, party[i].name, party[i].hp, party[i].attack);
    }
    return 0;
}
```

**실행 결과**

```text
파티 인원: 3명
1번 Arin HP:120 공격력:15
2번 Bora HP:90 공격력:22
3번 Cora HP:150 공격력:10
```

`sizeof(party)`는 28바이트짜리 구조체 세 개라서 84이고, `sizeof(party[0])`은 28이므로 칸 개수는 84 / 28 = 3입니다. 반복문의 `i`가 0, 1, 2로 바뀌면서 `party[i]`가 차례로 각 캐릭터를 가리킵니다.

메모리에서는 28바이트짜리 칸 세 개가 빈틈없이 이어져 있습니다.

```text
       party[0]                party[1]                party[2]
+------+-----+--------+ +------+-----+--------+ +------+-----+--------+
| Arin | 120 |   15   | | Bora |  90 |   22   | | Cora | 150 |   10   |
+------+-----+--------+ +------+-----+--------+ +------+-----+--------+
 name   hp    attack     name   hp    attack     name   hp    attack
|<----- 28바이트 ----->|
```

구조체 배열에도 배열에서 쓰던 반복 패턴을 그대로 쓸 수 있습니다. 아래 프로그램은 캐릭터 세 명을 입력받아 HP 합계와 공격력이 가장 높은 캐릭터를 찾습니다. 최댓값을 찾을 때 값만이 아니라 **위치(인덱스)**를 기억해 두면, 그 캐릭터의 이름까지 한꺼번에 꺼낼 수 있습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player party[3];
    int total_hp = 0;
    int best = 0;
    int i;

    for (i = 0; i < 3; i++)
    {
        scanf("%s %d %d", party[i].name, &party[i].hp, &party[i].attack);
    }

    for (i = 0; i < 3; i++)
    {
        total_hp += party[i].hp;
        if (party[i].attack > party[best].attack)
        {
            best = i;
        }
    }

    printf("HP 합계: %d\n", total_hp);
    printf("최고 공격력: %s (%d)\n", party[best].name, party[best].attack);
    return 0;
}
```

**실행 결과** (세 줄을 입력한 경우)

```text
Arin 120 15
Bora 90 22
Cora 150 10
HP 합계: 360
최고 공격력: Bora (22)
```

두 번째 반복문이 도는 동안 변수는 다음과 같이 바뀝니다.

| `i` | `party[i]` | `total_hp` | 비교 | `best` |
|---|---|---|---|---|
| 0 | Arin 120 15 | 120 | 15 > 15 거짓 | 0 |
| 1 | Bora 90 22 | 210 | 22 > 15 참 | 1 |
| 2 | Cora 150 10 | 360 | 10 > 22 거짓 | 1 |

마지막에 `best`가 1이므로 `party[1].name`인 `Bora`와 `party[1].attack`인 22를 출력합니다.

### 21-9 구조체 포인터와 화살표 연산자 `->`

`int` 변수의 주소를 `int *` 포인터에 담았듯이, 구조체 변수의 주소는 **구조체 포인터**에 담습니다. 자료형 이름이 `struct Player`이므로 포인터 자료형은 `struct Player *`입니다.

```c
struct Player hero = { "Arin", 120, 15 };
struct Player *p = &hero;
```

```text
p (8바이트)                hero (28바이트)
+----------------+         +--------+-----+--------+
| hero의 주소     | ------> | "Arin" | 120 |   15   |
+----------------+         +--------+-----+--------+
                             name     hp    attack
```

`*p`는 `p`가 가리키는 구조체, 곧 `hero` 자체입니다. 그러므로 `hero.hp`는 `(*p).hp`로도 쓸 수 있습니다. 여기서 괄호는 꼭 필요합니다. `.`이 `*`보다 먼저 계산되기 때문에 괄호 없이 `*p.hp`라고 쓰면 `*(p.hp)`, 곧 "포인터 `p`의 `hp` 멤버"로 읽힙니다. 포인터에는 멤버가 없으므로 Visual Studio가 오류 C2231을 보여 줍니다. "`.`의 왼쪽이 구조체를 가리키는 포인터이니 `->`를 쓰라"는 뜻입니다.

`(*p).hp`는 괄호와 별표 때문에 쓰기도 읽기도 번거롭습니다. 그래서 C에는 같은 뜻의 **화살표 연산자** `->`가 있습니다. `p->hp`는 `(*p).hp`와 완전히 같은 뜻입니다. 빼기 기호 `-`와 꺾쇠 `>`를 붙여 적습니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player hero = { "Arin", 120, 15 };
    struct Player *p = &hero;

    printf("(*p).hp = %d\n", (*p).hp);
    printf("p->hp = %d\n", p->hp);
    printf("p->name = %s\n", p->name);

    p->hp = p->hp - 30;
    p->attack += 5;
    printf("hero: %s %d %d\n", hero.name, hero.hp, hero.attack);

    printf("포인터 p: %zu바이트, 구조체 hero: %zu바이트\n", sizeof(p), sizeof(hero));
    return 0;
}
```

**실행 결과**

```text
(*p).hp = 120
p->hp = 120
p->name = Arin
hero: Arin 90 20
포인터 p: 8바이트, 구조체 hero: 28바이트
```

출력에서 알 수 있는 것은 세 가지입니다.

- `(*p).hp`와 `p->hp`는 같은 칸을 읽어서 둘 다 120입니다.
- `p->hp = p->hp - 30;`과 `p->attack += 5;`는 `p`가 가리키는 `hero`의 칸을 바꿉니다. 그래서 `hero.hp`가 90, `hero.attack`이 20이 되었습니다.
- 포인터 `p`는 구조체가 아무리 커도 주소 하나만 담으므로 8바이트입니다.

`.`과 `->` 중 무엇을 쓸지는 왼쪽에 무엇이 있는지로 정합니다.

| 왼쪽에 있는 것 | 연산자 | 예 | 잘못 쓰면 |
|---|---|---|---|
| 구조체 변수 | `.` | `hero.hp` | `hero->hp`: 오류 C2232 (`->`의 왼쪽이 구조체이니 `.`을 쓰라는 뜻) |
| 구조체 포인터 | `->` | `p->hp` | `p.hp`: 오류 C2231 |

`->`로 꺼낸 멤버도 일반 변수처럼 쓸 수 있습니다. 문자열 멤버 `p->name`은 배열이므로 `scanf("%s", p->name)`처럼 `&` 없이 넘기고, 정수 멤버는 `scanf("%d", &p->hp)`처럼 `&`를 붙입니다. `->`가 `&`보다 먼저 계산되므로 `&p->hp`는 `&(p->hp)`입니다.

포인터가 아무것도 가리키지 않는 `NULL`일 때 `p->hp`를 쓰면, 없는 구조체의 칸을 읽으려는 것이라서 프로그램이 비정상 종료됩니다. 포인터가 `NULL`일 수 있다면 `if (p != NULL)`로 먼저 확인합니다.

### 21-10 포인터로 구조체 배열 다루기

배열 이름은 첫 원소의 주소입니다. 구조체 배열도 마찬가지라서 `party`는 `&party[0]`과 같고, `struct Player *` 포인터에 그대로 담을 수 있습니다.

포인터에 1을 더하면 가리키는 자료형의 크기만큼 주소가 커집니다. `int *`는 4바이트씩 움직였고, `struct Player *`는 28바이트씩 움직입니다. 그래서 `p + 1`은 정확히 다음 캐릭터를 가리킵니다. 아래 그림의 주소는 설명을 위해 1000부터 시작한다고 가정한 값입니다.

```text
주소(예)   1000          1028          1056
           +-------------+-------------+-------------+
party      |  party[0]   |  party[1]   |  party[2]   |
           |  Arin 120   |  Bora 90    |  Cora 150   |
           +-------------+-------------+-------------+
             ^             ^             ^
             p             p + 1         p + 2
```

배열 원소의 멤버는 여러 방법으로 쓸 수 있습니다.

| 쓰는 방법 | 뜻 |
|---|---|
| `party[1].name` | 배열의 1번 원소의 `name` |
| `p[1].name` | 포인터에도 인덱스를 쓸 수 있으므로 같은 원소 |
| `(p + 1)->name` | `p + 1`은 1번 원소의 주소이므로 `->` |
| `(*(p + 1)).name` | `*(p + 1)`은 1번 원소 자체이므로 `.` |

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player party[3] = {
        { "Arin", 120, 15 },
        { "Bora", 90, 22 },
        { "Cora", 150, 10 }
    };
    struct Player *p = party;

    printf("%s %s %s\n", party[1].name, p[1].name, (p + 1)->name);
    printf("%d %d\n", (p + 2)->hp, (*(p + 2)).hp);
    printf("p->name = %s\n", p->name);
    return 0;
}
```

**실행 결과**

```text
Bora Bora Bora
150 150
p->name = Arin
```

세 가지 방법이 모두 1번 원소 `Bora`를 가리키고, `(p + 2)->hp`와 `(*(p + 2)).hp`도 모두 2번 원소의 HP 150입니다. `p`는 `party`, 곧 0번 원소의 주소이므로 `p->name`은 `Arin`입니다.

포인터를 한 칸씩 옮기면서 배열 전체를 돌 수도 있습니다. 아래 프로그램은 모든 캐릭터의 HP를 10씩 회복시킵니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player party[3] = {
        { "Arin", 120, 15 },
        { "Bora", 90, 22 },
        { "Cora", 150, 10 }
    };
    struct Player *p = party;
    int i;

    for (i = 0; i < 3; i++)
    {
        p->hp += 10;
        printf("%s 회복 -> HP %d\n", p->name, p->hp);
        p++;
    }

    printf("party[1].hp = %d\n", party[1].hp);
    return 0;
}
```

**실행 결과**

```text
Arin 회복 -> HP 130
Bora 회복 -> HP 100
Cora 회복 -> HP 160
party[1].hp = 100
```

`p++`는 `p`를 28바이트 뒤, 곧 다음 원소로 옮깁니다. `p->hp += 10`은 그때 `p`가 가리키는 원소의 HP를 바꾸므로, 반복문이 끝난 뒤 배열 이름으로 `party[1].hp`를 읽어도 바뀐 값 100이 나옵니다.

### 21-11 함수에 구조체를 값으로 넘기기

구조체도 `int`처럼 함수의 매개변수가 될 수 있습니다. 매개변수 자료형 자리에 `struct Player`를 적습니다. 이렇게 넘기면 **값에 의한 전달**이 일어나서, 구조체의 모든 멤버가 매개변수로 복사됩니다. `int`를 넘길 때처럼 함수 안에서 매개변수를 바꿔도 호출한 쪽의 변수는 그대로입니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

void heal_copy(struct Player pl)
{
    pl.hp = pl.hp + 50;
    printf("함수 안: %s HP %d\n", pl.name, pl.hp);
}

int main(void)
{
    struct Player hero = { "Arin", 70, 15 };

    heal_copy(hero);
    printf("main: %s HP %d\n", hero.name, hero.hp);
    return 0;
}
```

**실행 결과**

```text
함수 안: Arin HP 120
main: Arin HP 70
```

`heal_copy(hero)`를 호출하면 `hero`의 28바이트가 매개변수 `pl`의 칸으로 모두 복사됩니다. 함수 안에서 바꾼 것은 복사본 `pl`의 HP뿐이고, 함수가 끝나면 `pl`은 사라집니다.

```text
[1] heal_copy(hero) 호출: 28바이트 전체가 복사됨

    main                        heal_copy
    hero                        pl
    +--------+-----+----+       +--------+-----+----+
    | "Arin" |  70 | 15 | ----> | "Arin" |  70 | 15 |
    +--------+-----+----+       +--------+-----+----+

[2] pl.hp = pl.hp + 50: 복사본만 바뀜

    +--------+-----+----+       +--------+-----+----+
    | "Arin" |  70 | 15 |       | "Arin" | 120 | 15 |
    +--------+-----+----+       +--------+-----+----+

[3] 함수가 끝나면 pl은 사라지고 hero는 70 그대로
```

구조체를 매개변수로 쓰는 함수는 그 구조체 정의보다 **아래**에 있어야 합니다. 컴파일러가 위에서 아래로 읽으므로, `struct Player`가 무엇인지 먼저 알아야 매개변수 자료형으로 쓸 수 있습니다. 그래서 구조체 정의를 파일 맨 위에 둡니다.

값으로 넘기는 방법은 원본을 바꾸지 않으므로 안전하지만, 호출할 때마다 구조체 전체를 복사합니다. `struct Player`는 28바이트라 부담이 작지만, 이름 100칸과 능력치 `int` 50개를 가진 구조체라면 호출할 때마다 300바이트를 복사합니다.

### 21-12 함수에 구조체 포인터 넘기기

함수가 원본 구조체를 바꾸게 하려면 구조체의 **주소**를 넘깁니다. 매개변수는 `struct Player *`이고, 호출할 때는 `&hero`를 넘기고, 함수 안에서는 `->`로 멤버를 씁니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

void heal(struct Player *pl, int amount)
{
    pl->hp = pl->hp + amount;
}

void take_damage(struct Player *pl, int damage)
{
    pl->hp = pl->hp - damage;
    if (pl->hp < 0)
    {
        pl->hp = 0;
    }
}

int main(void)
{
    struct Player hero = { "Arin", 70, 15 };

    heal(&hero, 50);
    printf("회복 후: %s HP %d\n", hero.name, hero.hp);

    take_damage(&hero, 30);
    printf("피해 후: %s HP %d\n", hero.name, hero.hp);

    take_damage(&hero, 200);
    printf("큰 피해 후: %s HP %d\n", hero.name, hero.hp);
    return 0;
}
```

**실행 결과**

```text
회복 후: Arin HP 120
피해 후: Arin HP 90
큰 피해 후: Arin HP 0
```

`heal(&hero, 50)`은 `hero`의 주소를 넘기므로, 함수 안의 `pl`은 `main`의 `hero`를 가리킵니다. `pl->hp`를 바꾸는 것은 곧 `hero.hp`를 바꾸는 것이라서 70이 120이 됩니다. `take_damage(&hero, 30)`은 120에서 30을 빼 90을 만들고, `take_damage(&hero, 200)`은 90 - 200 = -110이 되었다가 `if`에서 0으로 고쳐집니다.

```text
main                               heal
hero                               pl (8바이트)
+--------+---------+----+          +--------------+
| "Arin" | 70→120  | 15 | <------- | hero의 주소   |
+--------+---------+----+          +--------------+
          pl->hp를 바꾸면 hero.hp가 바뀜
```

포인터로 넘기면 복사되는 것은 주소 8바이트뿐입니다. 구조체가 커져도 8바이트 그대로이므로, 큰 구조체를 넘길 때도 부담이 없습니다.

### 21-13 const 구조체 포인터: 읽기만 하는 함수

캐릭터 정보를 출력만 하는 함수는 구조체를 바꿀 일이 없습니다. 복사를 피하려고 포인터로 넘기되, 실수로 값을 바꾸지 못하게 하려면 매개변수에 `const`를 붙여 `const struct Player *`로 적습니다. 이 포인터로는 멤버를 읽을 수만 있습니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

void print_player(const struct Player *pl)
{
    printf("[%s] HP %d / 공격력 %d\n", pl->name, pl->hp, pl->attack);
}

int main(void)
{
    struct Player hero = { "Arin", 120, 15 };
    struct Player slime = { "Slime", 30, 4 };

    print_player(&hero);
    print_player(&slime);
    return 0;
}
```

**실행 결과**

```text
[Arin] HP 120 / 공격력 15
[Slime] HP 30 / 공격력 4
```

`print_player` 안에 `pl->hp = 0;` 같은 줄을 실수로 넣으면 Visual Studio가 오류 C2166을 보여 주고 빌드를 막습니다. `const`로 지정한 대상의 값을 바꾸려 했다는 뜻입니다. 함수의 머리만 보고도 "이 함수는 넘긴 구조체를 바꾸지 않는다"는 것을 알 수 있다는 점도 장점입니다.

구조체를 함수에 넘기는 세 가지 방법을 정리하면 다음과 같습니다.

| 매개변수 | 호출 | 복사되는 양 | 원본 변경 | 쓰는 때 |
|---|---|---|---|---|
| `struct Player pl` | `f(hero)` | 구조체 전체 (28바이트) | 안 됨 | 작은 구조체를 읽기만 할 때 |
| `struct Player *pl` | `f(&hero)` | 주소 (8바이트) | 됨 | 함수가 원본을 바꿔야 할 때 |
| `const struct Player *pl` | `f(&hero)` | 주소 (8바이트) | 안 됨 (빌드 오류) | 구조체를 읽기만 할 때 |

### 21-14 구조체 배열을 함수에 넘기기

구조체 배열도 `int` 배열과 같은 방법으로 함수에 넘깁니다. 배열 이름은 첫 원소의 주소라서 함수에는 주소가 넘어가고, 함수는 배열의 길이를 모르므로 길이를 따로 넘깁니다. 매개변수는 `struct Player party[]`로 적어도 되고 `struct Player *party`로 적어도 뜻이 같습니다. 읽기만 하는 함수에는 `const`를 붙입니다.

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

void print_party(const struct Player party[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%s HP:%d\n", party[i].name, party[i].hp);
    }
}

void heal_all(struct Player party[], int n, int amount)
{
    int i;
    for (i = 0; i < n; i++)
    {
        party[i].hp += amount;
    }
}

int main(void)
{
    struct Player party[3] = {
        { "Arin", 120, 15 },
        { "Bora", 90, 22 },
        { "Cora", 150, 10 }
    };
    int count = (int)(sizeof(party) / sizeof(party[0]));

    print_party(party, count);
    heal_all(party, count, 25);
    printf("--- 회복 후 ---\n");
    print_party(party, count);
    return 0;
}
```

**실행 결과**

```text
Arin HP:120
Bora HP:90
Cora HP:150
--- 회복 후 ---
Arin HP:145
Bora HP:115
Cora HP:175
```

`heal_all`의 매개변수 `party`는 `main`의 배열을 가리키는 주소이므로, `party[i].hp += amount`는 `main`의 배열 원소를 직접 바꿉니다. 그래서 두 번째 `print_party`에서 바뀐 HP가 나옵니다. 배열 전체가 복사되지 않는다는 점이 구조체 하나를 값으로 넘길 때와 다릅니다.

배열 안에서 조건에 맞는 원소를 찾는 함수는 보통 그 원소의 **인덱스**를 돌려줍니다. 찾지 못하면 인덱스로 쓸 수 없는 -1을 돌려주는 것이 흔한 약속입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int find_player(const struct Player party[], int n, const char *name)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (strcmp(party[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int main(void)
{
    struct Player party[3] = {
        { "Arin", 120, 15 },
        { "Bora", 90, 22 },
        { "Cora", 150, 10 }
    };
    char name[20];
    int index;

    printf("찾을 이름: ");
    scanf("%s", name);

    index = find_player(party, 3, name);
    if (index == -1)
    {
        printf("%s은(는) 파티에 없습니다\n", name);
    }
    else
    {
        printf("%d번 칸: %s HP:%d 공격력:%d\n", index, party[index].name, party[index].hp, party[index].attack);
    }
    return 0;
}
```

**실행 결과** (`Cora`를 입력한 경우)

```text
찾을 이름: Cora
2번 칸: Cora HP:150 공격력:10
```

**실행 결과** (`Dan`을 입력한 경우)

```text
찾을 이름: Dan
Dan은(는) 파티에 없습니다
```

`find_player`는 `strcmp`로 이름을 하나씩 비교하다가 같은 이름을 만나면 그 자리에서 인덱스를 돌려줍니다. `Cora`는 2번 칸에서 찾았고, `Dan`은 반복문이 끝날 때까지 같은 이름이 없어서 -1을 돌려받았습니다. 인덱스를 돌려받으면 `main`에서 `party[index]`로 그 캐릭터의 모든 멤버를 꺼내 쓸 수 있습니다.

## 연습문제

모든 문제는 구조체를 정의해서 풉니다. 입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다.

### 쉬움

#### 1. 좌표 출력

멤버 `x`, `y`를 가진 `struct Point`를 정의하세요. 변수 `pos`를 만들고 `.`으로 `x`에 3, `y`에 4를 넣은 뒤 출력하세요.

입력: 없음

출력 예:

```text
(3, 4)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int main(void)
{
    struct Point pos;

    pos.x = 3;
    pos.y = 4;
    printf("(%d, %d)\n", pos.x, pos.y);
    return 0;
}
```

</details>

#### 2. 좌표 입력받기

`struct Point` 변수에 정수 두 개를 입력받아 `x=값, y=값` 모양으로 출력하세요.

입력 예:

```text
7 -2
```

출력 예:

```text
x=7, y=-2
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int main(void)
{
    struct Point pos;

    scanf("%d %d", &pos.x, &pos.y);
    printf("x=%d, y=%d\n", pos.x, pos.y);
    return 0;
}
```

정수 멤버에 입력받을 때는 `&pos.x`처럼 `&`를 붙입니다.

</details>

#### 3. 책 한 권

제목(`char title[30]`)과 가격(`int price`)을 멤버로 가진 `struct Book`을 정의하세요. 선언과 동시에 제목 `"C Book"`, 가격 15000으로 초기화하고 한 줄로 출력하세요.

입력: 없음

출력 예:

```text
C Book 15000
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Book
{
    char title[30];
    int price;
};

int main(void)
{
    struct Book b = { "C Book", 15000 };

    printf("%s %d\n", b.title, b.price);
    return 0;
}
```

</details>

#### 4. 몬스터 정보 입력

이름(`char name[20]`), HP, 공격력을 멤버로 가진 `struct Monster`를 정의하세요. 몬스터 하나의 정보를 입력받아 세 줄로 출력하세요.

입력 예:

```text
Slime 30 5
```

출력 예:

```text
이름: Slime
HP: 30
공격력: 5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Monster
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Monster m;

    scanf("%s %d %d", m.name, &m.hp, &m.attack);
    printf("이름: %s\n", m.name);
    printf("HP: %d\n", m.hp);
    printf("공격력: %d\n", m.attack);
    return 0;
}
```

`m.name`은 배열이라서 `&`를 붙이지 않습니다.

</details>

#### 5. 직사각형의 넓이

가로(`width`)와 세로(`height`)를 멤버로 가진 `struct Rect`를 정의하세요. 가로와 세로를 입력받아 넓이를 출력하세요.

입력 예:

```text
4 6
```

출력 예:

```text
넓이: 24
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Rect
{
    int width;
    int height;
};

int main(void)
{
    struct Rect r;

    scanf("%d %d", &r.width, &r.height);
    printf("넓이: %d\n", r.width * r.height);
    return 0;
}
```

</details>

#### 6. 일부만 초기화

이름(`char name[20]`), 가격, 개수를 멤버로 가진 `struct Item`을 정의하세요. `{ "Potion", 50 }`으로 이름과 가격만 초기화하고, 세 멤버를 모두 출력하세요.

입력: 없음

출력 예:

```text
Potion 50 0
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Item
{
    char name[20];
    int price;
    int count;
};

int main(void)
{
    struct Item it = { "Potion", 50 };

    printf("%s %d %d\n", it.name, it.price, it.count);
    return 0;
}
```

적지 않은 `count`는 0으로 초기화됩니다.

</details>

#### 7. 멤버 이름 지정 초기화

`struct Point` 변수를 지정 초기화로 `y`만 9로 초기화하고 출력하세요.

입력: 없음

출력 예:

```text
(0, 9)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int main(void)
{
    struct Point p = { .y = 9 };

    printf("(%d, %d)\n", p.x, p.y);
    return 0;
}
```

지정 초기화에서 적지 않은 `x`는 0입니다.

</details>

#### 8. 구조체 복사

이름, HP, 공격력을 가진 `struct Player` 변수 `a`를 `{ "Arin", 120, 15 }`로 초기화하세요. `b = a;`로 복사한 뒤 `b`의 HP만 1로 바꾸고, `a`와 `b`의 이름과 HP를 출력하세요.

입력: 없음

출력 예:

```text
a: Arin 120
b: Arin 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player a = { "Arin", 120, 15 };
    struct Player b;

    b = a;
    b.hp = 1;
    printf("a: %s %d\n", a.name, a.hp);
    printf("b: %s %d\n", b.name, b.hp);
    return 0;
}
```

`b = a;`로 모든 멤버가 복사된 뒤에는 `a`와 `b`가 서로 다른 칸이므로, `b.hp`를 바꿔도 `a.hp`는 그대로입니다.

</details>

#### 9. 구조체의 크기

국어, 영어, 수학 점수(`int kor, eng, math`)를 멤버로 가진 `struct Score`를 정의하세요. `struct Score` 하나의 크기와, `struct Score` 4개짜리 배열의 크기를 출력하세요.

입력: 없음

출력 예:

```text
Score 하나: 12바이트
Score 4개 배열: 48바이트
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Score
{
    int kor;
    int eng;
    int math;
};

int main(void)
{
    struct Score list[4];

    printf("Score 하나: %zu바이트\n", sizeof(struct Score));
    printf("Score 4개 배열: %zu바이트\n", sizeof(list));
    return 0;
}
```

`int` 세 개라서 12바이트이고, 그런 구조체 4개는 48바이트입니다.

</details>

#### 10. 상점 목록

이름(`char name[20]`)과 가격을 가진 `struct Item` 배열을 `{ "Potion", 50 }`, `{ "Ether", 120 }`, `{ "Sword", 500 }`으로 초기화하고, 반복문으로 번호와 함께 출력하세요.

입력: 없음

출력 예:

```text
1. Potion 50골드
2. Ether 120골드
3. Sword 500골드
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Item
{
    char name[20];
    int price;
};

int main(void)
{
    struct Item shop[3] = {
        { "Potion", 50 },
        { "Ether", 120 },
        { "Sword", 500 }
    };
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%d. %s %d골드\n", i + 1, shop[i].name, shop[i].price);
    }
    return 0;
}
```

</details>

#### 11. 학생 세 명의 합계와 평균

이름(`char name[20]`)과 점수를 가진 `struct Student` 배열에 학생 세 명을 입력받아 점수의 합계와 평균(소수 둘째 자리까지)을 출력하세요.

입력 예:

```text
Arin 80
Bora 95
Cora 70
```

출력 예:

```text
합계: 245
평균: 81.67
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Student
{
    char name[20];
    int score;
};

int main(void)
{
    struct Student list[3];
    int sum = 0;
    int i;

    for (i = 0; i < 3; i++)
    {
        scanf("%s %d", list[i].name, &list[i].score);
        sum += list[i].score;
    }
    printf("합계: %d\n", sum);
    printf("평균: %.2f\n", (double)sum / 3);
    return 0;
}
```

245 / 3 = 81.666...이므로 소수 둘째 자리까지 81.67입니다. `(double)`로 바꿔야 정수 나눗셈이 되지 않습니다.

</details>

#### 12. 포인터로 좌표 옮기기

`struct Point pos = { 1, 1 };`과 `pos`를 가리키는 포인터 `p`를 만드세요. `p`와 `->`만 써서 `x`를 2, `y`를 3 늘린 뒤, `pos`를 출력하세요.

입력: 없음

출력 예:

```text
(3, 4)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int main(void)
{
    struct Point pos = { 1, 1 };
    struct Point *p = &pos;

    p->x += 2;
    p->y += 3;
    printf("(%d, %d)\n", pos.x, pos.y);
    return 0;
}
```

</details>

#### 13. 포인터로 이름 바꾸기

`struct Player hero = { "Arin", 120, 15 };`와 `hero`를 가리키는 포인터 `p`를 만드세요. 새 이름을 입력받아 `p`를 통해 이름을 바꾸고, 바꾸기 전과 후의 이름을 출력하세요.

입력 예:

```text
Hero
```

출력 예:

```text
변경 전: Arin
변경 후: Hero
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

struct Player
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Player hero = { "Arin", 120, 15 };
    struct Player *p = &hero;
    char new_name[20];

    scanf("%s", new_name);
    printf("변경 전: %s\n", p->name);
    strcpy(p->name, new_name);
    printf("변경 후: %s\n", hero.name);
    return 0;
}
```

문자열 멤버는 `=`로 바꿀 수 없으므로 `strcpy`를 씁니다.

</details>

#### 14. 좌표를 출력하는 함수

`struct Point`를 값으로 받아 `(x, y)` 모양으로 출력하는 함수 `void print_point(struct Point p)`를 만드세요. `main`에서 좌표를 입력받아 호출합니다.

입력 예:

```text
5 8
```

출력 예:

```text
(5, 8)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

void print_point(struct Point p)
{
    printf("(%d, %d)\n", p.x, p.y);
}

int main(void)
{
    struct Point pos;

    scanf("%d %d", &pos.x, &pos.y);
    print_point(pos);
    return 0;
}
```

</details>

#### 15. 좌표를 옮기는 함수

좌표의 주소와 이동량 `dx`, `dy`를 받아 좌표를 옮기는 함수 `void move(struct Point *p, int dx, int dy)`를 만드세요. `main`에서 시작 좌표 (5, 5)를 만들고, `dx`와 `dy`를 입력받아 `move`를 호출한 뒤 좌표를 출력하세요.

입력 예:

```text
3 -2
```

출력 예:

```text
(8, 3)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

void move(struct Point *p, int dx, int dy)
{
    p->x += dx;
    p->y += dy;
}

int main(void)
{
    struct Point pos = { 5, 5 };
    int dx, dy;

    scanf("%d %d", &dx, &dy);
    move(&pos, dx, dy);
    printf("(%d, %d)\n", pos.x, pos.y);
    return 0;
}
```

함수가 원본을 바꿔야 하므로 주소 `&pos`를 넘깁니다.

</details>

### 보통

#### 16. 최고 점수 학생

이름과 점수를 가진 `struct Student` 배열에 학생 다섯 명을 입력받아, 점수가 가장 높은 학생의 이름과 점수를 출력하세요. 최고 점수가 여럿이면 먼저 입력된 학생을 출력합니다.

입력 예:

```text
Arin 82
Bora 95
Cora 77
Dan 91
Eve 60
```

출력 예:

```text
최고 점수: Bora 95
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Student
{
    char name[20];
    int score;
};

int main(void)
{
    struct Student list[5];
    int best = 0;
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%s %d", list[i].name, &list[i].score);
    }
    for (i = 1; i < 5; i++)
    {
        if (list[i].score > list[best].score)
        {
            best = i;
        }
    }
    printf("최고 점수: %s %d\n", list[best].name, list[best].score);
    return 0;
}
```

점수 대신 인덱스 `best`를 기억하면 이름까지 함께 꺼낼 수 있습니다. `>`로 비교하므로 같은 점수가 나와도 먼저 입력된 학생이 남습니다.

</details>

#### 17. 두 점 사이의 거리

두 좌표의 주소를 받아 가로 거리와 세로 거리의 합 |x1 - x2| + |y1 - y2|를 돌려주는 함수 `int distance(const struct Point *a, const struct Point *b)`를 만드세요. 두 점의 좌표를 입력받아 거리를 출력합니다.

입력 예:

```text
1 2 4 6
```

출력 예:

```text
거리: 7
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Point
{
    int x;
    int y;
};

int abs_int(int n)
{
    if (n < 0)
    {
        return -n;
    }
    return n;
}

int distance(const struct Point *a, const struct Point *b)
{
    return abs_int(a->x - b->x) + abs_int(a->y - b->y);
}

int main(void)
{
    struct Point p1, p2;

    scanf("%d %d %d %d", &p1.x, &p1.y, &p2.x, &p2.y);
    printf("거리: %d\n", distance(&p1, &p2));
    return 0;
}
```

|1 - 4| + |2 - 6| = 3 + 4 = 7입니다. 거리를 구할 때 좌표를 바꾸지 않으므로 `const` 포인터로 받습니다.

</details>

#### 18. 한 번 공격하기

이름, HP, 공격력을 가진 `struct Character`를 정의하세요. 공격하는 캐릭터와 공격받는 캐릭터의 주소를 받아, 공격받는 쪽의 HP를 공격하는 쪽의 공격력만큼 줄이는 함수 `void attack_target(const struct Character *attacker, struct Character *target)`을 만드세요. HP는 0 아래로 내려가지 않게 하고, 공격할 때마다 결과를 출력합니다. `main`에서 `{ "Arin", 100, 30 }`이 `{ "Slime", 50, 8 }`을 두 번 공격한 뒤, Slime의 HP가 0이면 `Slime 쓰러짐`을 출력합니다.

입력: 없음

출력 예:

```text
Arin의 공격! Slime HP: 20
Arin의 공격! Slime HP: 0
Slime 쓰러짐
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Character
{
    char name[20];
    int hp;
    int attack;
};

void attack_target(const struct Character *attacker, struct Character *target)
{
    target->hp -= attacker->attack;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s의 공격! %s HP: %d\n", attacker->name, target->name, target->hp);
}

int main(void)
{
    struct Character hero = { "Arin", 100, 30 };
    struct Character slime = { "Slime", 50, 8 };

    attack_target(&hero, &slime);
    attack_target(&hero, &slime);
    if (slime.hp == 0)
    {
        printf("%s 쓰러짐\n", slime.name);
    }
    return 0;
}
```

첫 공격에서 50 - 30 = 20, 두 번째 공격에서 20 - 30 = -10이 되어 0으로 고쳐집니다. 공격하는 쪽은 바뀌지 않으므로 `const`, 공격받는 쪽은 HP가 바뀌므로 `const` 없이 받습니다.

</details>

#### 19. 아이템 검색

이름, 가격, 개수를 가진 `struct Item` 배열을 `{ "Potion", 50, 3 }`, `{ "Ether", 120, 0 }`, `{ "Sword", 500, 1 }`으로 초기화하세요. 아이템 이름을 입력받아 배열에서 찾고, 있으면 가격과 개수를, 없으면 `없는 아이템`을 출력하세요. 찾는 일은 인덱스를 돌려주는 함수 `int find_item(const struct Item list[], int n, const char *name)`가 합니다.

입력 예 1:

```text
Ether
```

출력 예 1:

```text
Ether: 120골드, 0개
```

입력 예 2:

```text
Bow
```

출력 예 2:

```text
없는 아이템
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

struct Item
{
    char name[20];
    int price;
    int count;
};

int find_item(const struct Item list[], int n, const char *name)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (strcmp(list[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int main(void)
{
    struct Item bag[3] = {
        { "Potion", 50, 3 },
        { "Ether", 120, 0 },
        { "Sword", 500, 1 }
    };
    char name[20];
    int index;

    scanf("%s", name);
    index = find_item(bag, 3, name);
    if (index == -1)
    {
        printf("없는 아이템\n");
    }
    else
    {
        printf("%s: %d골드, %d개\n", bag[index].name, bag[index].price, bag[index].count);
    }
    return 0;
}
```

</details>

#### 20. 등급 매기기

이름, 점수, 등급(`char grade`)을 가진 `struct Student`를 정의하세요. 학생 한 명의 주소를 받아 점수에 따라 등급 멤버를 정하는 함수 `void set_grade(struct Student *s)`를 만드세요. 90점 이상 `A`, 80점 이상 `B`, 70점 이상 `C`, 그 아래는 `F`입니다. 학생 세 명을 입력받아 등급을 정한 뒤 출력합니다.

입력 예:

```text
Arin 93
Bora 85
Cora 58
```

출력 예:

```text
Arin 93 A
Bora 85 B
Cora 58 F
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Student
{
    char name[20];
    int score;
    char grade;
};

void set_grade(struct Student *s)
{
    if (s->score >= 90)
    {
        s->grade = 'A';
    }
    else if (s->score >= 80)
    {
        s->grade = 'B';
    }
    else if (s->score >= 70)
    {
        s->grade = 'C';
    }
    else
    {
        s->grade = 'F';
    }
}

int main(void)
{
    struct Student list[3];
    int i;

    for (i = 0; i < 3; i++)
    {
        scanf("%s %d", list[i].name, &list[i].score);
        set_grade(&list[i]);
    }
    for (i = 0; i < 3; i++)
    {
        printf("%s %d %c\n", list[i].name, list[i].score, list[i].grade);
    }
    return 0;
}
```

`&list[i]`는 배열의 `i`번 원소의 주소입니다. 함수 안에서 `s->grade`를 바꾸면 그 원소의 등급이 바뀝니다.

</details>

#### 21. 최대 HP까지만 회복

이름, 현재 HP(`hp`), 최대 HP(`max_hp`)를 가진 `struct Character`를 정의하세요. 배열과 길이, 회복량을 받아 모든 캐릭터의 HP를 회복량만큼 늘리되 최대 HP를 넘지 않게 하는 함수 `void heal_all(struct Character party[], int n, int amount)`를 만드세요. 파티는 `{ "Arin", 50, 120 }`, `{ "Bora", 80, 90 }`, `{ "Cora", 10, 100 }`이고, 회복량을 입력받아 회복 후 `이름 현재HP/최대HP`를 출력합니다.

입력 예:

```text
30
```

출력 예:

```text
Arin 80/120
Bora 90/90
Cora 40/100
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Character
{
    char name[20];
    int hp;
    int max_hp;
};

void heal_all(struct Character party[], int n, int amount)
{
    int i;
    for (i = 0; i < n; i++)
    {
        party[i].hp += amount;
        if (party[i].hp > party[i].max_hp)
        {
            party[i].hp = party[i].max_hp;
        }
    }
}

int main(void)
{
    struct Character party[3] = {
        { "Arin", 50, 120 },
        { "Bora", 80, 90 },
        { "Cora", 10, 100 }
    };
    int amount;
    int i;

    scanf("%d", &amount);
    heal_all(party, 3, amount);
    for (i = 0; i < 3; i++)
    {
        printf("%s %d/%d\n", party[i].name, party[i].hp, party[i].max_hp);
    }
    return 0;
}
```

Bora는 80 + 30 = 110이 되었다가 최대 HP 90으로 고쳐집니다.

</details>

#### 22. 포인터로 거꾸로 출력

`{ "Arin", 120 }`, `{ "Bora", 90 }`, `{ "Cora", 150 }`으로 초기화한 구조체 배열이 있습니다. 포인터 `p`를 마지막 원소에 맞춘 뒤, `p--`로 한 칸씩 앞으로 옮기면서 이름과 HP를 거꾸로 출력하세요. 배열 인덱스 `[ ]`는 쓰지 않습니다.

입력: 없음

출력 예:

```text
Cora 150
Bora 90
Arin 120
```

<details><summary>정답</summary>

```c
#include <stdio.h>

struct Player
{
    char name[20];
    int hp;
};

int main(void)
{
    struct Player party[3] = {
        { "Arin", 120 },
        { "Bora", 90 },
        { "Cora", 150 }
    };
    struct Player *p = party + 2;
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%s %d\n", p->name, p->hp);
        p--;
    }
    return 0;
}
```

`party + 2`는 2번 원소의 주소입니다. `p--`는 `p`를 구조체 하나 크기만큼 앞으로 옮깁니다.

</details>

### 어려움

#### 23. 점수 순으로 정렬

이름과 점수를 가진 학생 다섯 명을 입력받아, 점수가 높은 순서로 정렬해서 출력하세요. 점수가 같으면 먼저 입력된 학생이 앞에 옵니다. 이웃한 두 원소를 비교해서 앞쪽 점수가 더 작으면 두 구조체를 통째로 바꾸는 일을 반복합니다(버블 정렬).

입력 예:

```text
Arin 82
Bora 95
Cora 77
Dan 95
Eve 60
```

출력 예:

```text
1. Bora 95
2. Dan 95
3. Arin 82
4. Cora 77
5. Eve 60
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Student
{
    char name[20];
    int score;
};

void sort_by_score(struct Student list[], int n)
{
    struct Student temp;
    int i, j;

    for (i = 0; i < n - 1; i++)
    {
        for (j = 0; j < n - 1 - i; j++)
        {
            if (list[j].score < list[j + 1].score)
            {
                temp = list[j];
                list[j] = list[j + 1];
                list[j + 1] = temp;
            }
        }
    }
}

int main(void)
{
    struct Student list[5];
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%s %d", list[i].name, &list[i].score);
    }
    sort_by_score(list, 5);
    for (i = 0; i < 5; i++)
    {
        printf("%d. %s %d\n", i + 1, list[i].name, list[i].score);
    }
    return 0;
}
```

구조체는 `=`로 통째로 대입할 수 있으므로, 두 학생을 바꿀 때 이름과 점수를 따로 바꿀 필요 없이 `temp`를 거쳐 구조체 전체를 바꿉니다. 바깥 반복이 한 번 끝날 때마다 아직 정렬되지 않은 부분에서 가장 낮은 점수가 맨 뒤로 갑니다. 첫 바퀴가 끝나면 Eve 60이 맨 뒤에 자리를 잡습니다.

| 바퀴 | 바퀴가 끝난 뒤 순서 |
|---|---|
| 처음 | Arin 82, Bora 95, Cora 77, Dan 95, Eve 60 |
| 1 | Bora 95, Arin 82, Dan 95, Cora 77, Eve 60 |
| 2 | Bora 95, Dan 95, Arin 82, Cora 77, Eve 60 |
| 3 | Bora 95, Dan 95, Arin 82, Cora 77, Eve 60 |
| 4 | Bora 95, Dan 95, Arin 82, Cora 77, Eve 60 |

`<`로 비교하므로 Bora 95와 Dan 95처럼 점수가 같으면 바꾸지 않아서, 먼저 입력된 Bora가 앞에 남습니다.

</details>

#### 24. 전투 시뮬레이션

이름, HP, 공격력을 가진 `struct Character` 두 개를 한 줄씩 입력받으세요. 첫 번째 캐릭터부터 번갈아 상대를 공격하고, 한쪽의 HP가 0이 되면 전투를 끝내고 승자를 출력합니다. HP는 0 아래로 내려가지 않습니다. 한 번 공격하는 일은 함수 `void attack_target(const struct Character *attacker, struct Character *target, int turn)`이 맡고, 공격마다 `턴번호턴: 공격자 -> 대상 피해량 피해 (대상 HP 남은HP)`를 출력합니다.

입력 예:

```text
Arin 100 18
Orc 80 25
```

출력 예:

```text
1턴: Arin -> Orc 18 피해 (Orc HP 62)
1턴: Orc -> Arin 25 피해 (Arin HP 75)
2턴: Arin -> Orc 18 피해 (Orc HP 44)
2턴: Orc -> Arin 25 피해 (Arin HP 50)
3턴: Arin -> Orc 18 피해 (Orc HP 26)
3턴: Orc -> Arin 25 피해 (Arin HP 25)
4턴: Arin -> Orc 18 피해 (Orc HP 8)
4턴: Orc -> Arin 25 피해 (Arin HP 0)
Orc 승리!
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

struct Character
{
    char name[20];
    int hp;
    int attack;
};

void attack_target(const struct Character *attacker, struct Character *target, int turn)
{
    target->hp -= attacker->attack;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%d턴: %s -> %s %d 피해 (%s HP %d)\n",
        turn, attacker->name, target->name, attacker->attack, target->name, target->hp);
}

int main(void)
{
    struct Character a, b;
    int turn = 1;

    scanf("%s %d %d", a.name, &a.hp, &a.attack);
    scanf("%s %d %d", b.name, &b.hp, &b.attack);

    while (1)
    {
        attack_target(&a, &b, turn);
        if (b.hp == 0)
        {
            printf("%s 승리!\n", a.name);
            break;
        }
        attack_target(&b, &a, turn);
        if (a.hp == 0)
        {
            printf("%s 승리!\n", b.name);
            break;
        }
        turn++;
    }
    return 0;
}
```

같은 함수 `attack_target`을 `(&a, &b)`와 `(&b, &a)`로 순서만 바꿔 부르면 공격자와 대상이 뒤바뀝니다. Orc의 HP는 80, 62, 44, 26, 8로 줄고, Arin의 HP는 100, 75, 50, 25, 0으로 줄어서 4턴에 Arin이 먼저 0이 됩니다. `printf`의 인자가 길어서 두 줄로 나누어 적었습니다. 쉼표 뒤에서 줄을 바꿔도 하나의 문장입니다.

</details>

#### 25. 인벤토리 관리

이름(`char name[20]`)과 개수를 가진 `struct Item` 5칸짜리 가방과, 지금 들어 있는 아이템 종류 수 `size`(처음 0)로 인벤토리를 만드세요. 명령을 반복해서 입력받아 처리하고, `0`을 입력하면 `종료`를 출력하고 끝냅니다.

| 명령 | 입력 모양 | 하는 일 |
|---|---|---|
| 1 | `1 이름 개수` | 같은 이름이 있으면 개수를 더하고, 없으면 빈 칸에 새로 넣습니다. 가방이 가득 차 있으면 `가방이 가득 찼습니다`를 출력합니다. 성공하면 `이름 N개 추가 (보유 M개)`를 출력합니다. |
| 2 | `2 이름 개수` | 없는 이름이면 `없는 아이템`, 개수가 모자라면 `개수가 부족합니다`를 출력합니다. 성공하면 개수를 빼고 `이름 N개 사용 (보유 M개)`를 출력합니다. 남은 개수가 0이 되면 그 아이템을 가방에서 빼고, 뒤의 아이템들을 한 칸씩 앞으로 당깁니다. |
| 3 | `3` | 가방의 아이템을 `번호. 이름 x개수`로 한 줄씩 출력합니다. 비어 있으면 `(비어 있음)`을 출력합니다. |
| 0 | `0` | `종료`를 출력하고 끝냅니다. |

아이템 찾기는 `int find_item(const struct Item bag[], int size, const char *name)`, 넣기는 `void add_item(struct Item bag[], int *size, const char *name, int n)`, 쓰기는 `void use_item(struct Item bag[], int *size, const char *name, int n)`, 목록 출력은 `void print_bag(const struct Item bag[], int size)` 함수로 만듭니다. `size`를 바꾸는 함수는 `size`의 주소를 받습니다.

입력 예:

```text
1 Potion 3
1 Ether 2
1 Potion 2
2 Ether 2
2 Potion 9
3
0
```

출력 예:

```text
Potion 3개 추가 (보유 3개)
Ether 2개 추가 (보유 2개)
Potion 2개 추가 (보유 5개)
Ether 2개 사용 (보유 0개)
개수가 부족합니다
1. Potion x5
종료
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

struct Item
{
    char name[20];
    int count;
};

int find_item(const struct Item bag[], int size, const char *name)
{
    int i;
    for (i = 0; i < size; i++)
    {
        if (strcmp(bag[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

void add_item(struct Item bag[], int *size, const char *name, int n)
{
    int index = find_item(bag, *size, name);

    if (index == -1)
    {
        if (*size == 5)
        {
            printf("가방이 가득 찼습니다\n");
            return;
        }
        index = *size;
        strcpy(bag[index].name, name);
        bag[index].count = 0;
        *size = *size + 1;
    }
    bag[index].count += n;
    printf("%s %d개 추가 (보유 %d개)\n", name, n, bag[index].count);
}

void use_item(struct Item bag[], int *size, const char *name, int n)
{
    int index = find_item(bag, *size, name);
    int i;

    if (index == -1)
    {
        printf("없는 아이템\n");
        return;
    }
    if (bag[index].count < n)
    {
        printf("개수가 부족합니다\n");
        return;
    }
    bag[index].count -= n;
    printf("%s %d개 사용 (보유 %d개)\n", name, n, bag[index].count);

    if (bag[index].count == 0)
    {
        for (i = index; i < *size - 1; i++)
        {
            bag[i] = bag[i + 1];
        }
        *size = *size - 1;
    }
}

void print_bag(const struct Item bag[], int size)
{
    int i;

    if (size == 0)
    {
        printf("(비어 있음)\n");
        return;
    }
    for (i = 0; i < size; i++)
    {
        printf("%d. %s x%d\n", i + 1, bag[i].name, bag[i].count);
    }
}

int main(void)
{
    struct Item bag[5];
    int size = 0;
    int cmd;
    char name[20];
    int n;

    while (1)
    {
        scanf("%d", &cmd);
        if (cmd == 0)
        {
            printf("종료\n");
            break;
        }
        else if (cmd == 1)
        {
            scanf("%s %d", name, &n);
            add_item(bag, &size, name, n);
        }
        else if (cmd == 2)
        {
            scanf("%s %d", name, &n);
            use_item(bag, &size, name, n);
        }
        else if (cmd == 3)
        {
            print_bag(bag, size);
        }
    }
    return 0;
}
```

명령마다 가방과 `size`는 다음과 같이 바뀝니다.

| 명령 | 처리 | 가방 | `size` |
|---|---|---|---|
| `1 Potion 3` | 없음 → 0번 칸에 새로 넣음 | Potion 3 | 1 |
| `1 Ether 2` | 없음 → 1번 칸에 새로 넣음 | Potion 3, Ether 2 | 2 |
| `1 Potion 2` | 0번 칸에 있음 → 3 + 2 | Potion 5, Ether 2 | 2 |
| `2 Ether 2` | 2 - 2 = 0 → Ether를 뺌 | Potion 5 | 1 |
| `2 Potion 9` | 5 < 9 → 개수 부족 | Potion 5 | 1 |
| `3` | 목록 출력 | Potion 5 | 1 |

`add_item`과 `use_item`은 아이템 종류 수를 바꿔야 하므로 `size`의 주소를 받아 `*size`로 읽고 씁니다. 아이템을 뺄 때 `bag[i] = bag[i + 1];`은 구조체 대입이라서 이름과 개수가 한꺼번에 앞 칸으로 옮겨집니다.

</details>

---

[<< 이전 문서](./20-character-string-functions.md) / [다음 문서 >>](./22-struct-user-type-2.md)

[상위 문서로 돌아가기](./README.md)
