# Chapter 26 매크로와 전처리기

## 학습 목표

- 빌드가 전처리 → 컴파일 → 링크 순서로 이루어지고, 전처리기가 `#`으로 시작하는 줄을 처리해 소스 코드의 글자를 바꾼다는 것을 설명할 수 있다.
- `#define`으로 이름 붙은 상수를 만들고, `const` 변수와 무엇이 다른지 예제로 설명할 수 있다.
- `#include <...>`와 `#include "..."`의 차이, `stdio.h`가 무엇인지 설명하고, 직접 만든 헤더 파일을 포함할 수 있다.
- 인자를 받는 함수형 매크로를 만들고, 괄호 누락, 인자가 두 번 계산되는 문제, 여러 문장 매크로의 함정을 피할 수 있다.
- `#ifdef`, `#ifndef`, `#if`, `#elif`, `#else`, `#endif`로 필요한 코드만 빌드되게 할 수 있다.
- `#` 연산자, `##` 연산자, `__FILE__`이나 `__LINE__` 같은 미리 정의된 매크로를 쓸 수 있다.
- `#define _CRT_SECURE_NO_WARNINGS`가 왜 `#include <stdio.h>`보다 위에 있어야 하는지 헤더 파일 안의 조건부 컴파일로 설명할 수 있다.

## 본문

### 26-1 빌드의 첫 단계, 전처리

Chapter 01에서 빌드는 컴파일과 링크, 두 단계로 이루어진다고 했습니다. 사실 컴파일 바로 앞에는 한 단계가 더 있습니다. 컴파일러가 소스 코드를 기계어로 번역하기 전에, 소스 코드의 글자를 먼저 한 번 고쳐 쓰는 단계입니다. 이 단계를 **전처리**라고 하고, 전처리를 하는 프로그램을 **전처리기**라고 합니다. Visual Studio에서는 컴파일러가 컴파일 직전에 전처리를 함께 합니다.

```text
main.c (우리가 쓴 소스 코드)
   │
   ▼  ① 전처리: #으로 시작하는 줄을 처리해서 소스 코드의 글자를 바꾼다
전처리가 끝난 소스 코드 (# 줄이 하나도 없음)
   │
   ▼  ② 컴파일: 기계어 조각으로 번역한다
main.obj (기계어 조각)
   │
   ▼  ③ 링크: 조각과 미리 만들어진 기능(printf 등)을 이어 붙인다
실행 파일 (.exe)
```

전처리기가 처리하는 줄은 `#`으로 시작하는 줄입니다. 이런 줄을 **전처리 지시문**이라고 합니다. 지금까지 모든 프로그램의 맨 위에 적은 두 줄이 바로 전처리 지시문입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
```

전처리 지시문은 C 문장과 모양이 다릅니다.

- `#`으로 시작하고, 한 줄에 하나만 씁니다.
- 끝에 세미콜론 `;`을 붙이지 않습니다.
- 함수 안이든 밖이든, 파일 어디에나 쓸 수 있습니다. 보통은 파일 맨 위에 모아 둡니다.

전처리기는 C 문법을 모릅니다. 변수가 무엇인지, 함수가 무엇인지 따지지 않고, 지시문이 시키는 대로 **글자를 바꾸고, 붙여 넣고, 지울 뿐**입니다. 워드 프로그램의 「찾아 바꾸기」와 「다른 파일 내용 붙여 넣기」를 자동으로 해 주는 도구라고 생각하면 됩니다. 이렇게 글자를 바꾼 결과를 컴파일러가 받아서 번역합니다.

```text
전처리 전 (main.c)                          전처리 후 (컴파일러가 받는 코드)

#define MAX_HP 100            ─────▶       (이 줄은 사라짐)
int hp = MAX_HP;              ─────▶       int hp = 100;
```

전처리 지시문의 종류는 다음과 같습니다.

| 지시문 | 하는 일 |
|---|---|
| `#include` | 다른 파일의 내용을 그 자리에 붙여 넣는다 |
| `#define` | 이름을 정해 두고, 그 이름이 나오는 곳을 정해 둔 글자로 바꾼다 |
| `#undef` | `#define`으로 정한 이름을 없앤다 |
| `#ifdef`, `#ifndef`, `#if`, `#elif`, `#else`, `#endif` | 조건에 맞는 줄만 남기고 나머지는 지운다 |

Chapter 06에서 C4996을 끌 때 연 메뉴의 이름이 **C/C++ → 전처리기**였고, 값을 넣은 칸이 「전처리기 정의」였습니다. 그 설정도 전처리기에게 이름을 미리 알려 주는 곳입니다.

### 26-2 #define으로 상수 만들기

`#define`은 이름 하나를 정해 두고, 소스 코드에서 그 이름이 나오는 곳을 정해 둔 글자로 바꾸라는 지시문입니다.

```text
#define  이름      바꿀 내용
#define  MAX_HP    100
```

이렇게 `#define`으로 정한 이름을 **매크로**라고 합니다. 위처럼 이름 하나가 값 하나로 바뀌는 매크로를 **객체형 매크로**라고 부릅니다. 바꿀 내용은 정수, 실수, 문자열 등 무엇이든 됩니다.

```c
#include <stdio.h>

#define MAX_HP 100
#define PI 3.14159
#define GAME_TITLE "Dungeon"

int main(void)
{
    int hp = MAX_HP;

    hp = hp - 30;
    printf("%s\n", GAME_TITLE);
    printf("HP: %d / %d\n", hp, MAX_HP);
    printf("PI: %.2f\n", PI);
    return 0;
}
```

**실행 결과**

```text
Dungeon
HP: 70 / 100
PI: 3.14
```

전처리가 끝나면 `main` 안은 다음과 같이 바뀝니다. 컴파일러가 실제로 받는 코드는 오른쪽입니다.

| 전처리 전 | 전처리 후 |
|---|---|
| `int hp = MAX_HP;` | `int hp = 100;` |
| `printf("%s\n", GAME_TITLE);` | `printf("%s\n", "Dungeon");` |
| `printf("HP: %d / %d\n", hp, MAX_HP);` | `printf("HP: %d / %d\n", hp, 100);` |
| `printf("PI: %.2f\n", PI);` | `printf("PI: %.2f\n", 3.14159);` |

`#define` 줄 세 개는 전처리가 끝나면 사라집니다. 컴파일러는 `MAX_HP`라는 이름을 아예 보지 못하고, 처음부터 `100`이라고 적힌 코드를 번역합니다. 그래서 출력은 숫자를 직접 적은 것과 똑같습니다.

매크로 이름은 보통 `MAX_HP`처럼 **대문자와 밑줄**로 짓습니다. 이름 규칙 자체는 변수와 같지만(영문자, 숫자, `_`, 숫자로 시작하지 않음), 대문자로 쓰면 코드를 읽을 때 "이것은 변수가 아니라 전처리기가 바꿔 넣는 이름"이라는 것이 바로 보입니다.

매크로를 쓰는 가장 큰 이유는 **한 곳만 고치면 모든 곳이 바뀐다**는 점입니다. 아래 코드는 인벤토리 칸 수를 `SLOT_COUNT` 하나로 정해 두고, 배열 크기와 두 반복문에서 함께 씁니다.

```c
#include <stdio.h>

#define SLOT_COUNT 5

int main(void)
{
    int items[SLOT_COUNT] = { 0 };
    int i;

    for (i = 0; i < SLOT_COUNT; i++)
    {
        items[i] = (i + 1) * 10;
    }
    for (i = 0; i < SLOT_COUNT; i++)
    {
        printf("%d번 칸: %d\n", i, items[i]);
    }
    return 0;
}
```

**실행 결과**

```text
0번 칸: 10
1번 칸: 20
2번 칸: 30
3번 칸: 40
4번 칸: 50
```

`SLOT_COUNT`가 세 군데에서 쓰였지만, 칸 수를 3으로 바꾸려면 `#define SLOT_COUNT 3` 한 줄만 고치면 됩니다. 배열 크기와 두 반복문의 조건이 함께 바뀌어서 출력도 세 줄이 됩니다.

```text
0번 칸: 10
1번 칸: 20
2번 칸: 30
```

숫자 5를 세 곳에 직접 적었다면 세 곳을 모두 찾아 고쳐야 하고, 한 곳이라도 빠뜨리면 배열 범위 밖을 읽는 버그가 생깁니다.

### 26-3 #define을 쓸 때 주의할 점

전처리기는 글자를 그대로 바꿔 넣을 뿐이라서, 바꿀 내용을 잘못 적으면 그 잘못도 그대로 옮겨집니다. 자주 하는 실수 세 가지를 하나씩 봅니다.

**1. 끝에 세미콜론이나 등호를 붙이지 않는다**

변수 선언에 익숙하면 `#define` 끝에도 `;`을 붙이기 쉽습니다.

```c
#include <stdio.h>

#define MAX_HP 100;

int main(void)
{
    printf("%d\n", MAX_HP);
    return 0;
}
```

이 코드는 빌드되지 않습니다. 바꿀 내용이 `100;`이므로, 전처리가 끝나면 `printf` 줄이 다음과 같이 됩니다.

```c
printf("%d\n", 100;);
```

괄호가 닫히기 전에 `;`이 나왔으므로 Visual Studio는 오류 C2143 「구문 오류: ')'이(가) ';' 앞에 없습니다.」를 보여 줍니다. 오류가 `#define` 줄이 아니라 `MAX_HP`를 **쓴 줄**에 표시된다는 점에 주의합니다. 매크로를 쓴 줄에서 이해되지 않는 오류가 나면, 그 매크로의 `#define` 줄부터 확인합니다.

`#define MAX_HP = 100`처럼 등호를 넣어도 같은 일이 일어납니다. `int hp = MAX_HP;`가 `int hp = = 100;`이 되어 오류 C2059 「구문 오류: '='」이 납니다. `#define` 줄에는 이름과 바꿀 내용 사이에 띄어쓰기만 둡니다.

**2. 문자열 안이나 다른 이름의 일부는 바뀌지 않는다**

전처리기는 소스 코드를 **토큰** 단위로 봅니다. 토큰은 코드를 이루는 낱말 하나하나입니다. `int`, `hp`, `100`, `=`, `;`, `"HP\n"`이 각각 토큰 하나입니다. 매크로는 이름과 똑같은 토큰만 바꿉니다.

```c
#include <stdio.h>

#define HP 100

int main(void)
{
    int HP_BONUS = 20;

    printf("HP\n");
    printf("%d\n", HP);
    printf("%d\n", HP + HP_BONUS);
    return 0;
}
```

**실행 결과**

```text
HP
100
120
```

- `printf("HP\n");`의 `"HP\n"`은 문자열 토큰 하나입니다. 그 안의 글자 `HP`는 바뀌지 않아서 그대로 `HP`가 출력됩니다.
- `printf("%d\n", HP);`의 `HP`는 토큰 하나가 매크로 이름과 같으므로 `100`으로 바뀝니다.
- `HP_BONUS`는 `HP`로 시작하지만 `HP_BONUS`라는 다른 토큰입니다. 바뀌지 않고 변수 이름으로 남습니다. 그래서 `100 + 20`인 120이 출력됩니다.

**3. 바꿀 내용이 계산식이면 괄호로 감싼다**

```c
#include <stdio.h>

#define BASE_ATK 10 + 20

int main(void)
{
    printf("%d\n", BASE_ATK * 2);
    return 0;
}
```

**실행 결과**

```text
50
```

기본 공격력 30을 두 배 하면 60이어야 하는데 50이 나왔습니다. 전처리기는 계산을 하지 않고 글자만 바꾸기 때문입니다.

```text
BASE_ATK * 2
   │
   ▼  BASE_ATK를 10 + 20으로 바꿈
10 + 20 * 2
   │
   ▼  곱셈을 먼저 계산 (연산자 우선순위)
10 + 40 = 50
```

바꿀 내용을 괄호로 감싸면 해결됩니다.

```c
#include <stdio.h>

#define BASE_ATK (10 + 20)

int main(void)
{
    printf("%d\n", BASE_ATK * 2);
    return 0;
}
```

**실행 결과**

```text
60
```

이번에는 `(10 + 20) * 2`가 되어 괄호 안 30이 먼저 계산되고, 60이 나옵니다. 바꿀 내용에 연산자가 하나라도 있으면 전체를 괄호로 감싸는 습관을 들입니다.

### 26-4 #define 상수와 const 변수

Chapter 05에서 바뀌면 안 되는 값을 `const` 변수로 만들었습니다. `#define` 매크로도 이름 붙은 상수를 만듭니다. 둘은 비슷해 보이지만 처리되는 단계가 다릅니다. 매크로는 전처리 단계에서 글자로 바뀌어 사라지고, `const` 변수는 컴파일러가 다루는 진짜 변수입니다. 이 차이에서 나머지 차이가 모두 나옵니다.

| | `#define MAX_HP 100` | `const int MAX_HP = 100;` |
|---|---|---|
| 처리하는 것 | 전처리기 (글자 바꾸기) | 컴파일러 (변수) |
| 자료형 | 없음. 글자일 뿐 | 있음 (`int`) |
| 메모리 칸과 주소 | 없음. `&MAX_HP`는 오류 | 있음. `&MAX_HP`로 주소를 구할 수 있음 |
| 쓸 수 있는 범위 | `#define` 줄부터 파일 끝까지. 중괄호와 상관없음 | 선언한 블록 안 (지역 변수 규칙) |
| 배열 크기로 쓰기 | 된다 | C에서는 안 된다 |
| 디버거에서 이름으로 값 보기 | 안 된다 | 된다 |

**배열 크기**

C에서 배열의 크기는 빌드할 때 정해진 숫자여야 합니다. 매크로는 전처리 뒤에 숫자 `5`가 되므로 배열 크기로 쓸 수 있습니다. `const` 변수는 값을 바꿀 수 없을 뿐 변수이므로, C에서는 배열 크기로 쓸 수 없습니다.

```c
#include <stdio.h>

int main(void)
{
    const int SIZE = 5;
    int scores[SIZE];

    scores[0] = 90;
    printf("%d\n", scores[0]);
    return 0;
}
```

이 코드는 빌드되지 않습니다. `int scores[SIZE];` 줄에 오류 C2057 「상수 식이 필요합니다.」가 나타나고, 이어서 배열 크기를 알 수 없다는 오류가 몇 개 더 나옵니다. `const int SIZE = 5;`를 `#define SIZE 5`로 바꾸면 `int scores[5];`가 되어 빌드되고 `90`이 출력됩니다. 26-2의 `items[SLOT_COUNT]`가 빌드된 것도 그래서입니다.

**쓸 수 있는 범위**

매크로는 중괄호를 모릅니다. 함수 안에서 `#define`을 해도, 그 줄 아래라면 다른 함수에서도 쓸 수 있습니다.

```c
#include <stdio.h>

void show_limit(void);

int main(void)
{
#define LIMIT 10
    const int max_count = 3;

    printf("main: %d %d\n", LIMIT, max_count);
    show_limit();
    return 0;
}

void show_limit(void)
{
    printf("show_limit: %d\n", LIMIT);
}
```

**실행 결과**

```text
main: 10 3
show_limit: 10
```

`LIMIT`은 `main` 안에서 정의했지만 `show_limit`에서도 10으로 바뀌었습니다. 전처리기는 파일을 위에서 아래로 읽으면서 `#define LIMIT 10` 줄을 지난 뒤에 나오는 `LIMIT`을 모두 바꾸기 때문입니다. 반대로 `const` 변수 `max_count`는 `main`의 지역 변수라서 `show_limit`에서 쓰면 Chapter 10의 오류 C2065 「선언되지 않은 식별자」가 납니다.

이 성질 때문에 매크로는 이름이 겹치기 쉽습니다. 어느 함수에서 정의하든 파일 전체에 퍼지므로, 매크로는 함수 안이 아니라 파일 맨 위에 모아 두고 이름도 다른 것과 겹치지 않게 짓습니다.

**무엇을 쓸까**

- 배열 크기, 26-11에서 다룰 조건부 컴파일처럼 **빌드할 때 정해진 숫자**가 꼭 필요한 곳에는 `#define`을 씁니다.
- 그 밖의 상수는 둘 다 쓸 수 있습니다. 자료형 검사를 받고 디버거로 값을 볼 수 있다는 점에서는 `const`가 더 안전합니다. 실제 C 프로그램에서는 두 방법이 모두 많이 쓰이므로 둘 다 읽을 수 있어야 합니다.

### 26-5 #include와 stdio.h

**`#include`**는 지정한 파일의 내용 전체를 그 줄 자리에 그대로 붙여 넣으라는 지시문입니다. 복사해서 붙여 넣기를 전처리기가 대신 해 주는 것입니다.

```text
main.c                                 전처리 후

#include <stdio.h>     ─────▶          (stdio.h의 내용 수천 줄)
                                        ...
int main(void)                          int main(void)
{                                       {
    printf("Hi\n");                         printf("Hi\n");
    return 0;                               return 0;
}                                       }
```

`stdio.h`처럼 `#include`로 붙여 넣으려고 만든 파일을 **헤더 파일**이라고 합니다. 파일 맨 위(머리)에 붙여 넣는다고 해서 붙은 이름이고, 확장자는 `.h`입니다. 헤더 파일에는 주로 다음과 같은 것이 들어 있습니다.

- 함수 원형: 어떤 이름, 어떤 매개변수, 어떤 반환형의 함수가 있는지 알려 주는 선언 (Chapter 10)
- 매크로: `#define`으로 정한 이름
- 자료형: Chapter 24의 `FILE`처럼 미리 만들어 둔 자료형

**`stdio.h`가 하는 일**

`stdio.h`는 standard input output header, 곧 **표준 입출력 헤더**입니다. `printf`, `scanf`, `getchar`, `fgets`, `fopen`, `fprintf`처럼 화면, 키보드, 파일로 글자를 주고받는 함수들의 선언이 들어 있습니다.

Chapter 10에서 컴파일러는 소스 코드를 위에서 아래로 읽기 때문에, 함수를 호출하기 전에 함수 원형으로 그 함수가 어떤 함수인지 알려 줘야 한다고 했습니다. `printf`도 마찬가지입니다. `main`에서 `printf`를 호출하기 전에 `printf`가 어떤 함수인지 알려 주는 선언이 있어야 하는데, 그 선언이 `stdio.h` 안에 있습니다. `#include <stdio.h>`를 맨 위에 적으면 그 선언이 `main`보다 위에 붙여 넣어지므로, 컴파일러가 `main`을 읽을 때 이미 `printf`를 알고 있게 됩니다.

함수의 실제 기계어는 헤더 파일이 아니라 Visual Studio와 함께 설치된 **라이브러리** 파일에 미리 번역되어 들어 있습니다. 빌드의 링크 단계에서 이 기계어가 우리 프로그램에 이어 붙습니다. Chapter 01에서 링크를 「미리 만들어져 있는 기능들을 하나로 이어 붙이는 일」이라고 한 것이 이것입니다.

| 단계 | `printf`에 대해 일어나는 일 |
|---|---|
| 전처리 | `#include <stdio.h>` 자리에 `printf`의 선언이 붙여 넣어진다 |
| 컴파일 | 선언을 보고 `printf` 호출이 올바른지 검사하고 번역한다 |
| 링크 | 라이브러리에 들어 있는 `printf`의 기계어를 이어 붙인다 |

`stdio.h` 안에는 매크로도 많이 들어 있습니다. Chapter 20과 24에서 입력이나 파일의 끝을 알리는 값으로 쓴 `EOF`도 `stdio.h` 안에 `#define`으로 정해진 매크로입니다.

```c
#include <stdio.h>

int main(void)
{
    printf("EOF = %d\n", EOF);
    printf("BUFSIZ = %d\n", BUFSIZ);
    return 0;
}
```

**실행 결과**

```text
EOF = -1
BUFSIZ = 512
```

이 프로그램에는 `EOF`와 `BUFSIZ`를 정의하는 줄이 없는데도 빌드되고 값이 출력됩니다. `stdio.h` 안에 `#define EOF (-1)`, `#define BUFSIZ 512`가 들어 있고, `#include`가 그 줄들을 붙여 넣었기 때문입니다. `BUFSIZ`는 파일 입출력에서 쓰는 기본 버퍼 크기를 뜻하는 매크로입니다. Chapter 12의 `NULL`도 Visual Studio의 헤더 파일 안에 `#define`으로 정해진 매크로입니다.

**표준 헤더 파일**

C에는 이런 헤더 파일이 여러 개 있고, 함수의 종류마다 나뉘어 있습니다. C 언어와 함께 제공되는 헤더 파일을 **표준 헤더 파일**이라고 합니다. 지금까지 쓴 것은 다음 세 개입니다.

| 헤더 파일 | 들어 있는 것 | 배운 곳 |
|---|---|---|
| `stdio.h` | `printf`, `scanf`, `getchar`, `fgets`, `fopen`, `fclose`, `EOF`, `FILE` | Chapter 02, 06, 20, 24 |
| `string.h` | `strlen`, `strcmp`, `strcpy`, `strcat`, `strncpy` | Chapter 20 |
| `stdlib.h` | `qsort`, `malloc`, `calloc`, `realloc`, `free` | Chapter 19, 25 |

쓰려는 함수가 어느 헤더에 들어 있는지에 따라 필요한 `#include`를 적습니다. `strlen`을 쓰면서 `#include <string.h>`를 빠뜨리면 Chapter 10의 경고 C4013 「정의되지 않았습니다. extern은 int형을 반환하는 것으로 간주합니다.」가 나타납니다. 컴파일러가 `strlen`의 선언을 보지 못했다는 뜻입니다.

**stdio.h 직접 열어 보기**

헤더 파일은 컴퓨터에 실제로 있는 텍스트 파일이라서 Visual Studio에서 열어 볼 수 있습니다.

1. `main.c`에서 `#include <stdio.h>` 줄의 `stdio.h` 글자 위를 클릭해 커서를 둡니다.
2. **F12**를 누릅니다. 마우스 오른쪽 버튼을 누르고 **정의로 이동**을 눌러도 됩니다.
3. 편집기에 `stdio.h` 탭이 새로 열립니다. 탭 위에 마우스를 올리면 파일 위치가 보입니다. `C:\Program Files (x86)\Windows Kits\10\Include\10.0.숫자.0\ucrt\stdio.h`처럼, 우리 프로젝트 폴더가 아닌 Visual Studio가 설치한 폴더에 있습니다.
4. **Ctrl+F**를 누르고 `EOF`를 입력하면 `#define EOF (-1)` 줄을 찾을 수 있습니다. 숫자와 괄호 사이의 띄어쓰기 개수는 파일마다 다를 수 있습니다.
5. 다 봤으면 탭의 X를 눌러 닫습니다. 이 파일은 **절대 고치지 않습니다.** 컴퓨터의 모든 C 프로젝트가 함께 쓰는 파일이기 때문입니다.

파일 안에는 아직 배우지 않은 낯선 단어가 가득하지만, `#define`, `#ifdef`, `#endif` 같은 전처리 지시문이 아주 많이 보입니다. 26-11부터 배울 조건부 컴파일이 실제로 이렇게 쓰입니다.

### 26-6 전처리 결과 파일 보기

전처리가 끝난 코드는 보통 컴파일러에게 바로 넘어가서 눈에 보이지 않습니다. Visual Studio 설정을 바꾸면 전처리 결과를 파일로 저장해서 직접 볼 수 있습니다. 아래 코드를 `main.c`에 적고 따라 해 봅니다.

```c
#include <stdio.h>

#define MAX_HP 100

int main(void)
{
    // 최대 체력 출력
    printf("%d\n", MAX_HP);
    return 0;
}
```

1. 위쪽 메뉴에서 **프로젝트 → 속성**을 누릅니다.
2. 속성 창 맨 위의 **구성**이 「활성(Debug)」인지 확인합니다.
3. 왼쪽 목록에서 **구성 속성 → C/C++ → 전처리기**를 차례로 엽니다. Chapter 06에서 「전처리기 정의」를 고친 바로 그 화면입니다.
4. 오른쪽에서 **파일로 전처리** 줄을 누르고, 줄 끝의 ▼ 단추를 눌러 **예 (/P)**를 고릅니다.
5. **적용**, **확인**을 누릅니다.
6. 위쪽 메뉴에서 **빌드 → 솔루션 빌드**(Ctrl+Shift+B)를 누릅니다. 출력 창에 링크 오류 LNK1104(`main.obj` 파일을 열 수 없다는 뜻)가 나타납니다. 이 설정을 켜면 컴파일러가 전처리만 하고 기계어 번역을 하지 않아서 `main.obj`가 생기지 않기 때문입니다. 이 오류는 정상입니다.
7. 편집기의 `main.c` 탭을 마우스 오른쪽 버튼으로 누르고 **포함하는 폴더 열기**를 누릅니다. `main.c`가 저장된 폴더가 파일 탐색기로 열립니다.
8. 그 폴더에 새로 생긴 `main.i` 파일이 전처리 결과입니다. 보이지 않으면 그 폴더 안의 `x64\Debug` 폴더를 엽니다. Visual Studio에서 **파일 → 열기 → 파일**(Ctrl+O)을 누르고 `main.i`를 골라 엽니다.
9. 다 봤으면 1~5단계를 다시 따라 가서 「파일로 전처리」를 **아니요**로 되돌립니다. 되돌리지 않으면 앞으로 어떤 프로그램도 실행 파일이 만들어지지 않습니다.

`main.i`를 열면 세 가지를 확인할 수 있습니다.

- 파일이 1만 줄 안팎입니다. 우리가 쓴 코드는 10줄인데, `#include <stdio.h>` 자리에 `stdio.h`와 그 안에서 다시 `#include`한 다른 헤더 파일의 내용이 모두 붙여 넣어졌기 때문입니다.
- 파일 맨 끝으로 가면(Ctrl+End) 우리가 쓴 `main` 함수가 있는데, `MAX_HP`가 `100`으로 바뀌어 있고 `#define` 줄과 주석은 사라졌습니다.
- 중간중간 `#line`으로 시작하는 줄이 보입니다. 원래 어느 파일의 몇 번째 줄이었는지 컴파일러에게 알려 주는 표시입니다. 그래서 오류 메시지가 `main.i`가 아니라 `main.c`의 줄 번호로 나옵니다.

맨 끝 부분은 다음과 같은 모양입니다. 빈 줄의 개수는 조금 다를 수 있습니다.

```c
int main(void)
{

    printf("%d\n", 100);
    return 0;
}
```

주석 `// 최대 체력 출력`이 있던 자리는 빈 줄이 되었습니다. 주석을 지우는 것도 전처리기가 하는 일입니다. 컴파일러가 실제로 번역하는 코드는 이렇게 `#` 줄도, 주석도, 매크로 이름도 없는 코드입니다.

### 26-7 직접 만든 헤더 파일과 #include "..."

`#include` 뒤의 파일 이름은 두 가지 방법으로 감쌀 수 있습니다. 감싸는 기호에 따라 전처리기가 파일을 찾는 곳이 다릅니다.

| 모양 | 찾는 곳 | 쓰는 경우 |
|---|---|---|
| `#include <stdio.h>` | Visual Studio가 설치한 표준 헤더 폴더 | 표준 헤더 파일 |
| `#include "game.h"` | 먼저 `#include`를 적은 파일이 있는 폴더(프로젝트 폴더), 거기 없으면 표준 헤더 폴더 | 직접 만든 헤더 파일 |

자주 쓰는 매크로를 헤더 파일에 모아 두고 `#include "..."`로 붙여 넣어 봅니다. 먼저 프로젝트에 헤더 파일을 추가합니다.

1. 솔루션 탐색기에서 **헤더 파일** 폴더를 마우스 오른쪽 버튼으로 누릅니다.
2. **추가 → 새 항목**을 누릅니다.
3. 「새 항목 추가」 창의 가운데 목록에서 **헤더 파일(.h)**을 고릅니다.
4. 아래 **이름** 칸에 `game.h`를 입력하고 **추가**를 누릅니다.
5. 솔루션 탐색기의 「헤더 파일」 아래에 `game.h`가 생기고 편집기에 열립니다. 파일은 `main.c`와 같은 폴더에 저장됩니다.

새 헤더 파일에는 `#pragma once` 한 줄이 미리 적혀 있을 수 있습니다. 같은 헤더 파일이 두 번 붙여 넣어지는 것을 막는 줄로, 자세한 뜻은 Chapter 27에서 다룹니다. 지금은 그대로 두고 그 아래에 매크로를 적습니다.

`game.h`

```c
#pragma once

#define GAME_TITLE "Dungeon"
#define MAX_LEVEL 99
#define START_GOLD 500
```

`main.c`

```c
#include <stdio.h>
#include "game.h"

int main(void)
{
    printf("%s\n", GAME_TITLE);
    printf("최대 레벨: %d\n", MAX_LEVEL);
    printf("시작 골드: %d\n", START_GOLD);
    return 0;
}
```

**실행 결과**

```text
Dungeon
최대 레벨: 99
시작 골드: 500
```

`main.c`에는 세 매크로를 정의하는 줄이 없지만, `#include "game.h"` 자리에 `game.h`의 내용이 붙여 넣어졌으므로 `main.c` 맨 위에 직접 적은 것과 똑같이 동작합니다.

```text
main.c 전처리 과정

#include <stdio.h>    ──▶  표준 헤더 폴더에서 stdio.h를 찾아 붙여 넣음
#include "game.h"     ──▶  main.c가 있는 폴더에서 game.h를 찾아 붙여 넣음
                              #define GAME_TITLE "Dungeon"
                              #define MAX_LEVEL 99
                              #define START_GOLD 500
int main(void)        ──▶  GAME_TITLE, MAX_LEVEL, START_GOLD를 값으로 바꿈
...
```

`game.h`를 `#include <game.h>`로 적으면 표준 헤더 폴더에서만 찾으므로 파일을 찾지 못합니다. Visual Studio는 오류 C1083 「포함 파일을 열 수 없습니다. 'game.h': No such file or directory」를 보여 줍니다. 이 오류가 나면 파일 이름의 철자와 감싼 기호를 확인합니다. 직접 만든 헤더는 `" "`, 표준 헤더는 `< >`로 감싼다고 기억합니다.

헤더 파일로 나누어 두면 매크로를 여러 `.c` 파일이 함께 쓸 수 있습니다. 여러 `.c` 파일로 프로그램을 나누는 방법은 Chapter 27에서 다룹니다.

### 26-8 함수형 매크로

매크로는 함수처럼 인자를 받을 수도 있습니다. 이름 바로 뒤에 소괄호와 매개변수를 적습니다. 이런 매크로를 **함수형 매크로**라고 합니다.

```text
#define  SQUARE(x)   ((x) * (x))
         이름(매개변수)  바꿀 내용: 매개변수 x 자리에 인자가 들어감
```

```c
#include <stdio.h>

#define SQUARE(x) ((x) * (x))

int main(void)
{
    int n = 4;

    printf("%d\n", SQUARE(n));
    printf("%d\n", SQUARE(3));
    printf("%.2f\n", SQUARE(1.5));
    return 0;
}
```

**실행 결과**

```text
16
9
2.25
```

함수형 매크로도 전처리 단계에서 글자로 바뀝니다. 바꿀 내용 안의 `x`를 호출할 때 적은 인자 글자로 바꿔 넣습니다.

| 전처리 전 | 전처리 후 | 결과 |
|---|---|---|
| `SQUARE(n)` | `((n) * (n))` | 16 |
| `SQUARE(3)` | `((3) * (3))` | 9 |
| `SQUARE(1.5)` | `((1.5) * (1.5))` | 2.25 |

함수와 다른 점이 보입니다. Chapter 10의 함수 `int square(int x)`는 정수만 받으므로 `square(1.5)`는 1.5가 1로 잘려서 1을 돌려줍니다. 매크로는 자료형이 없고 글자를 바꿔 넣을 뿐이라서, 같은 `SQUARE`가 정수에도 실수에도 쓰입니다.

매개변수가 여러 개인 매크로도 만들 수 있습니다. Chapter 07의 조건 연산자 `? :`로 두 값 중 큰 값을 고르는 매크로입니다.

```c
#include <stdio.h>

#define MAX(a, b) ((a) > (b) ? (a) : (b))

int main(void)
{
    int hp = 35;

    printf("%d\n", MAX(3, 9));
    printf("%d\n", MAX(10, -2));
    printf("%d\n", MAX(hp - 50, 0));
    return 0;
}
```

**실행 결과**

```text
9
10
0
```

`MAX(hp - 50, 0)`은 `((hp - 50) > (0) ? (hp - 50) : (0))`이 됩니다. `hp - 50`은 -15이고 0보다 크지 않으므로 0이 나옵니다. 체력이 음수로 내려가지 않게 할 때 이런 모양을 씁니다.

함수형 매크로를 정의할 때는 이름과 `(` 사이에 **띄어쓰기를 두면 안 됩니다.** `#define SQUARE (x) ((x) * (x))`처럼 띄우면 전처리기는 이것을 객체형 매크로로 읽습니다. 이름은 `SQUARE`이고 바꿀 내용은 `(x) ((x) * (x))` 전체가 됩니다. 그러면 `SQUARE(3)`이 `(x) ((x) * (x))(3)`이 되어 `x`가 선언되지 않았다는 오류 C2065가 납니다.

### 26-9 함수형 매크로의 함정

`SQUARE`의 바꿀 내용에는 괄호가 여러 겹입니다. 매개변수마다 괄호를 두르고, 전체를 다시 괄호로 감쌌습니다. 괄호가 없으면 무슨 일이 생기는지 하나씩 봅니다.

**1. 매개변수에 괄호가 없을 때**

```c
#include <stdio.h>

#define SQUARE_BAD(x) x * x
#define SQUARE(x) ((x) * (x))

int main(void)
{
    printf("%d\n", SQUARE_BAD(1 + 2));
    printf("%d\n", SQUARE(1 + 2));
    return 0;
}
```

**실행 결과**

```text
5
9
```

3의 제곱은 9인데 `SQUARE_BAD`는 5를 냈습니다. 인자가 `3`이 아니라 글자 `1 + 2` 그대로 들어가기 때문입니다.

```text
SQUARE_BAD(1 + 2)  ──▶  1 + 2 * 1 + 2  ──▶  1 + 2 + 2 = 5   (곱셈 먼저)
SQUARE(1 + 2)      ──▶  ((1 + 2) * (1 + 2))  ──▶  3 * 3 = 9
```

**2. 전체에 괄호가 없을 때**

```c
#include <stdio.h>

#define DOUBLE_BAD(x) (x) + (x)
#define DOUBLE(x) ((x) + (x))

int main(void)
{
    printf("%d\n", 10 * DOUBLE_BAD(3));
    printf("%d\n", 10 * DOUBLE(3));
    return 0;
}
```

**실행 결과**

```text
33
60
```

매개변수에는 괄호가 있지만 전체에 괄호가 없어서, 매크로 앞에 붙은 `10 *`가 첫 번째 `(3)`에만 곱해졌습니다.

```text
10 * DOUBLE_BAD(3)  ──▶  10 * (3) + (3)    ──▶  30 + 3 = 33
10 * DOUBLE(3)      ──▶  10 * ((3) + (3))  ──▶  10 * 6 = 60
```

규칙은 두 가지입니다. **매개변수마다 괄호**, **바꿀 내용 전체에도 괄호**.

**3. 인자가 두 번 계산될 때**

괄호를 잘 둘러도 피할 수 없는 함정이 있습니다. `SQUARE(x)`의 바꿀 내용에는 `x`가 두 번 나오므로, 인자로 적은 식도 두 번 계산됩니다. 아래 코드의 `next_number`는 호출될 때마다 1, 2, 3, …을 차례로 돌려주는 함수입니다.

```c
#include <stdio.h>

#define SQUARE(x) ((x) * (x))

int call_count = 0;

int next_number(void)
{
    call_count++;
    return call_count;
}

int square(int x)
{
    return x * x;
}

int main(void)
{
    int a = square(next_number());
    printf("함수: %d, 호출 %d번\n", a, call_count);

    call_count = 0;
    int b = SQUARE(next_number());
    printf("매크로: %d, 호출 %d번\n", b, call_count);
    return 0;
}
```

**실행 결과**

```text
함수: 1, 호출 1번
매크로: 2, 호출 2번
```

- 함수 `square(next_number())`는 `next_number()`를 한 번 호출해 받은 값 1을 매개변수 `x`에 복사합니다. 결과는 1 × 1 = 1입니다.
- 매크로 `SQUARE(next_number())`는 `((next_number()) * (next_number()))`로 바뀝니다. `next_number()`가 두 번 호출되어 1과 2를 돌려주므로 결과는 1 × 2 = 2입니다. 같은 수를 제곱하려던 의도와 다른 값이 나왔습니다.

`SQUARE(n++)`처럼 `++`나 `--`가 들어간 식을 넘기면 더 나쁩니다. `((n++) * (n++))`가 되어 한 식 안에서 같은 변수를 두 번 바꾸게 됩니다. C 표준은 이런 식의 결과를 정해 두지 않았기 때문에, 컴파일러나 설정에 따라 결과가 달라질 수 있습니다. 함수형 매크로의 인자에는 `++`, `--`, 대입, 그리고 화면 출력처럼 다른 일을 하는 함수 호출을 넣지 않습니다.

**매크로와 함수 비교**

| | 함수형 매크로 | 함수 |
|---|---|---|
| 처리 시점 | 전처리: 호출한 자리에 글자로 바뀌어 들어감 | 실행: 실행 흐름이 함수로 갔다가 돌아옴 |
| 자료형 검사 | 없음. 정수와 실수에 같은 매크로를 쓸 수 있음 | 있음. 매개변수 자료형으로 바뀜 |
| 인자 계산 | 바꿀 내용에 나온 횟수만큼 | 호출할 때 한 번 |
| 괄호 실수 | 결과가 틀어짐 | 걱정 없음 |
| 디버거로 한 줄씩 따라가기 | 안 됨 | 됨 |

함수형 매크로는 `SQUARE`, `MAX`처럼 아주 짧은 계산이나, 26-14와 26-15의 `#`, `##`처럼 함수로는 할 수 없는 일에 씁니다. 여러 줄이 필요한 일은 함수로 만듭니다.

### 26-10 여러 줄 매크로와 #undef

**줄 이어 쓰기 `\`**

전처리 지시문은 한 줄에 하나라서, 바꿀 내용이 길면 줄 끝에 `\`를 적어 다음 줄로 이어 씁니다. 전처리기는 `\`와 줄바꿈을 지우고 두 줄을 한 줄로 붙여서 읽습니다. `\` 바로 뒤에는 줄바꿈만 와야 하므로 `\` 뒤에 띄어쓰기나 주석을 적지 않습니다.

```c
#include <stdio.h>

#define PRINT_STATUS(hp, mp)  \
    printf("HP: %d\n", hp);   \
    printf("MP: %d\n", mp)

int main(void)
{
    PRINT_STATUS(100, 30);
    return 0;
}
```

**실행 결과**

```text
HP: 100
MP: 30
```

`PRINT_STATUS(100, 30);`이 `printf("HP: %d\n", 100); printf("MP: %d\n", 30);`으로 바뀌어 두 줄이 출력됩니다. 마지막 `printf` 뒤의 `;`은 매크로에 적지 않고, 호출하는 쪽에서 붙인 `;`을 씁니다.

**여러 문장 매크로의 함정**

Chapter 07에서 `if` 블록의 중괄호를 생략하면 바로 다음 문장 하나만 조건에 묶인다고 했습니다. 문장 두 개로 바뀌는 매크로는 이 상황에서 문제를 일으킵니다.

```c
#include <stdio.h>

#define PRINT_STATUS(hp, mp)  \
    printf("HP: %d\n", hp);   \
    printf("MP: %d\n", mp)

int main(void)
{
    int is_dead = 1;

    if (!is_dead)
        PRINT_STATUS(100, 30);
    printf("끝\n");
    return 0;
}
```

**실행 결과**

```text
MP: 30
끝
```

캐릭터가 죽었으므로(`is_dead`가 1) 상태가 하나도 출력되지 않아야 하는데 `MP: 30`이 출력되었습니다. 전처리 결과를 보면 이유가 보입니다.

```c
if (!is_dead)
    printf("HP: %d\n", 100); printf("MP: %d\n", 30);
printf("끝\n");
```

한 줄처럼 보이지만 문장은 두 개이고, `if`에 묶이는 것은 첫 번째 `printf`뿐입니다. 두 번째 `printf`는 조건과 상관없이 실행됩니다.

해결 방법은 여러 문장을 `do { ... } while (0)`으로 감싸는 것입니다. Chapter 08의 `do-while`은 본문을 먼저 한 번 실행한 뒤 조건을 검사하므로, 조건이 `0`이면 본문이 정확히 한 번 실행되고 끝납니다. 그러면서 문장 여러 개가 `do-while` 문장 하나로 묶입니다.

```c
#include <stdio.h>

#define PRINT_STATUS(hp, mp)        \
    do                              \
    {                               \
        printf("HP: %d\n", hp);     \
        printf("MP: %d\n", mp);     \
    } while (0)

int main(void)
{
    int is_dead = 1;

    if (!is_dead)
        PRINT_STATUS(100, 30);
    printf("끝\n");

    is_dead = 0;
    if (!is_dead)
        PRINT_STATUS(100, 30);
    return 0;
}
```

**실행 결과**

```text
끝
HP: 100
MP: 30
```

첫 번째 `if`는 조건이 거짓이라 `do-while` 문장 전체를 건너뛰고, 두 번째 `if`는 조건이 참이라 두 줄을 모두 출력합니다. 호출할 때 붙인 `;`은 `while (0)` 뒤에 붙어서 `do-while` 문장을 끝냅니다. 중괄호 `{ }`만으로 감싸면 호출 뒤의 `;` 때문에 `if ... else` 사이에 빈 문장이 끼어 `else`에서 오류가 날 수 있어서, 이렇게 `do-while (0)`을 씁니다. 문장 여러 개로 바뀌는 매크로는 항상 이 모양으로 만듭니다.

**`#undef`로 매크로 없애기**

**`#undef 이름`**은 그 매크로의 정의를 없앱니다. `#undef` 아래에서는 그 이름이 더 이상 바뀌지 않습니다. 같은 이름을 다른 값으로 다시 정하고 싶을 때 씁니다.

```c
#include <stdio.h>

#define DAMAGE 10

int main(void)
{
    printf("%d\n", DAMAGE);
#undef DAMAGE
#define DAMAGE 25
    printf("%d\n", DAMAGE);
    return 0;
}
```

**실행 결과**

```text
10
25
```

전처리기는 위에서 아래로 읽으므로, 첫 번째 `printf`의 `DAMAGE`는 그 시점의 정의인 10으로, 두 번째 `printf`의 `DAMAGE`는 새 정의인 25로 바뀝니다.

`#undef` 없이 `#define DAMAGE 25`를 바로 적으면 Visual Studio는 경고 C4005 「'DAMAGE': 매크로 재정의」를 보여 줍니다. 결과는 같지만, 실수로 같은 이름을 두 번 정했을 수도 있다고 알려 주는 것입니다. Chapter 06에서 「두 방법을 함께 쓰면 C4005가 보일 수 있다」고 한 것도 같은 경고입니다. `#undef`만 하고 다시 정의하지 않은 채 `DAMAGE`를 쓰면, `DAMAGE`는 그냥 이름으로 남아서 오류 C2065 「선언되지 않은 식별자」가 납니다.

### 26-11 조건부 컴파일: #ifdef, #ifndef, #else, #endif

**조건부 컴파일**은 조건에 따라 일부 줄을 남기거나 지워서, 필요한 코드만 빌드되게 하는 것입니다. 조건을 검사하는 것은 실행 중의 `if`가 아니라 전처리기입니다. 조건에 맞지 않는 줄은 전처리 단계에서 지워지므로 실행 파일에 아예 들어가지 않습니다.

| 지시문 | 뜻 |
|---|---|
| `#ifdef 이름` | 그 이름의 매크로가 정의되어 있으면 아래 줄을 남긴다 |
| `#ifndef 이름` | 그 이름의 매크로가 정의되어 있지 않으면 아래 줄을 남긴다 |
| `#else` | 위 조건이 맞지 않았으면 아래 줄을 남긴다 |
| `#endif` | 조건부 컴파일 구역의 끝 |

`#ifdef`는 if defined(정의되어 있으면), `#ifndef`는 if not defined(정의되어 있지 않으면)의 줄임말입니다. `#ifdef`나 `#ifndef`로 시작한 구역은 반드시 `#endif`로 닫습니다. 중괄호는 쓰지 않습니다.

**`#ifdef`: 디버그 출력 켜고 끄기**

```c
#include <stdio.h>

#define DEBUG_MODE

int main(void)
{
    int hp = 100;

    hp = hp - 35;
#ifdef DEBUG_MODE
    printf("[디버그] hp = %d\n", hp);
#endif
    printf("남은 체력: %d\n", hp);
    return 0;
}
```

**실행 결과**

```text
[디버그] hp = 65
남은 체력: 65
```

`#define DEBUG_MODE`처럼 바꿀 내용 없이 이름만 적어도 매크로가 정의됩니다. `#ifdef`는 값이 무엇인지가 아니라 **정의되어 있는지만** 봅니다. `DEBUG_MODE`가 정의되어 있으므로 `#ifdef`와 `#endif` 사이의 `printf`가 남았습니다.

`#define DEBUG_MODE` 줄을 지우거나 앞에 `//`를 붙여 주석으로 만들고 다시 실행하면 다음과 같습니다.

```text
남은 체력: 65
```

개발하는 동안에는 값을 확인하는 출력을 켜 두고, 게임을 내보낼 때는 `#define` 한 줄만 지워서 모든 디버그 출력을 한 번에 없앨 수 있습니다.

조건에 맞지 않는 줄은 컴파일러에게 전달되지도 않습니다. 그래서 그 안에 오류가 있어도 빌드됩니다.

```c
#include <stdio.h>

int main(void)
{
#ifdef OLD_CODE
    printf("%d\n", not_declared);
#endif
    printf("빌드 성공\n");
    return 0;
}
```

**실행 결과**

```text
빌드 성공
```

`not_declared`는 어디에도 선언되지 않은 이름이라 원래는 오류 C2065가 나야 합니다. 하지만 `OLD_CODE`가 정의되어 있지 않아서 그 줄이 전처리 단계에서 지워졌으므로, 컴파일러는 그 줄을 본 적이 없습니다. 실행 중에 조건을 검사하는 `if (0) { ... }`와 가장 크게 다른 점입니다. `if`는 실행되지 않는 블록도 컴파일러가 모두 검사하고 번역합니다.

**`#else`: 둘 중 하나 고르기**

```c
#include <stdio.h>

#define KOREAN

int main(void)
{
#ifdef KOREAN
    printf("게임 시작\n");
#else
    printf("Game Start\n");
#endif
    return 0;
}
```

**실행 결과**

```text
게임 시작
```

`KOREAN`이 정의되어 있으므로 위쪽 `printf`만 남고, `#else`와 `#endif` 사이는 지워집니다. `#define KOREAN` 줄을 지우면 반대로 `Game Start`가 출력됩니다. 실행 파일에는 둘 중 한 문장만 들어 있습니다.

**`#ifndef`: 정의되어 있지 않을 때만 기본값 정하기**

```c
#include <stdio.h>

#ifndef MAX_PLAYER
#define MAX_PLAYER 4
#endif

int main(void)
{
    printf("최대 인원: %d\n", MAX_PLAYER);
    return 0;
}
```

**실행 결과**

```text
최대 인원: 4
```

`MAX_PLAYER`가 정의되어 있지 않으므로 `#define MAX_PLAYER 4`가 남아서 4가 됩니다. 파일 맨 위, `#ifndef`보다 먼저 `#define MAX_PLAYER 8`을 적으면 `#ifndef` 구역이 지워지므로 기본값 4는 정의되지 않고 8이 출력됩니다. "이미 누가 정해 두었으면 그 값을 쓰고, 아무도 정하지 않았으면 기본값을 쓴다"는 모양으로, 헤더 파일에서 많이 씁니다.

**위에서 아래로 읽는 순서가 중요하다**

전처리기는 파일을 위에서 아래로 한 번만 읽으면서, `#ifdef`를 만나는 **그 순간**에 매크로가 정의되어 있는지 확인합니다.

```c
#include <stdio.h>

int main(void)
{
#ifdef BONUS
    printf("보너스 지급\n");
#endif
    printf("끝\n");
    return 0;
}

#define BONUS
```

**실행 결과**

```text
끝
```

파일 안에 `#define BONUS`가 있는데도 `보너스 지급`이 출력되지 않았습니다. 전처리기가 `#ifdef BONUS`를 만난 시점에는 `#define BONUS` 줄을 아직 읽지 않았기 때문입니다. 그 시점에 `BONUS`는 정의되어 있지 않으므로 `printf` 줄이 지워졌고, 나중에 정의해도 이미 지운 줄은 돌아오지 않습니다. 이 성질은 26-17에서 `_CRT_SECURE_NO_WARNINGS`의 위치를 설명할 때 다시 씁니다.

### 26-12 #if, #elif와 defined

`#ifdef`는 정의되어 있는지만 보지만, **`#if`**는 매크로의 **값**으로 조건을 검사합니다. 여러 갈래로 나눌 때는 **`#elif`**를 씁니다. `else if`와 같은 뜻입니다.

```c
#include <stdio.h>

#define DIFFICULTY 2

int main(void)
{
#if DIFFICULTY == 1
    printf("쉬움: 적 체력 50\n");
#elif DIFFICULTY == 2
    printf("보통: 적 체력 100\n");
#else
    printf("어려움: 적 체력 200\n");
#endif
    return 0;
}
```

**실행 결과**

```text
보통: 적 체력 100
```

전처리기는 `DIFFICULTY`를 2로 바꾼 뒤 `2 == 1`은 거짓, `2 == 2`는 참으로 계산하여 두 번째 `printf`만 남깁니다. Chapter 07의 `if`, `else if`, `else`와 모양이 같지만, 고르는 시점이 실행할 때가 아니라 빌드하기 전이라는 점이 다릅니다.

`#if`의 조건에는 정수와 매크로, 그리고 비교 연산자, 논리 연산자, 산술 연산자만 쓸 수 있습니다. 변수는 쓸 수 없습니다. 전처리 단계에는 아직 변수가 만들어지지 않았기 때문입니다. `#if` 조건에 매크로가 아닌 이름을 적으면 전처리기는 그 이름을 0으로 계산하므로, `int level = 3;` 아래에서 `#if level == 3`이라고 써도 `0 == 3`이 되어 항상 거짓입니다.

**`defined`로 여러 조건 묶기**

`#if` 안에서 `defined(이름)`은 그 매크로가 정의되어 있으면 1, 아니면 0이 됩니다. `#ifdef 이름`과 같은 뜻이지만, `&&`, `||`, `!`와 함께 써서 조건 여러 개를 묶을 수 있습니다.

```c
#include <stdio.h>

#define DEBUG_MODE
#define DIFFICULTY 3

int main(void)
{
#if defined(DEBUG_MODE) && DIFFICULTY >= 2
    printf("[디버그] 어려운 난이도 시험 중\n");
#endif
#if !defined(KOREAN)
    printf("Language: English\n");
#endif
    return 0;
}
```

**실행 결과**

```text
[디버그] 어려운 난이도 시험 중
Language: English
```

- 첫 번째 조건은 `DEBUG_MODE`가 정의되어 있고(1) `3 >= 2`도 참(1)이므로 참입니다.
- 두 번째 조건의 `!defined(KOREAN)`은 `KOREAN`이 정의되어 있지 않을 때 참입니다. `#ifndef KOREAN`과 같은 뜻입니다.

**`#if 0`으로 코드 잠시 끄기**

`#if 0`은 조건이 항상 거짓이므로, `#endif`까지의 줄이 모두 지워집니다. 코드 여러 줄을 지우지 않고 잠시 꺼 둘 때 씁니다.

```c
#include <stdio.h>

int main(void)
{
    printf("A\n");
#if 0
    printf("B\n"); /* 잠시 끔 */
    printf("C\n");
#endif
    printf("D\n");
    return 0;
}
```

**실행 결과**

```text
A
D
```

같은 일을 `/* */` 주석으로 하려고 `printf("B\n");`부터 `printf("C\n");`까지를 `/*`와 `*/`로 감싸면 문제가 생깁니다. 안에 이미 `/* 잠시 끔 */`이 있어서, 그 안쪽의 `*/`에서 주석이 끝나 버리기 때문입니다. `#if 0`은 안에 주석이 있어도 상관없습니다. 다시 켜려면 `0`을 `1`로 바꿉니다.

### 26-13 Visual Studio 설정으로 매크로 정하기

매크로는 소스 코드의 `#define` 말고, Visual Studio의 설정으로도 정할 수 있습니다. 그러면 소스 코드를 한 글자도 고치지 않고 조건부 컴파일의 결과를 바꿀 수 있습니다.

**Debug와 Release**

Visual Studio 위쪽 도구 모음 가운데에 「Debug」라고 적힌 목록 상자가 있습니다. **솔루션 구성**이라고 부르는 상자로, 같은 소스 코드를 어떤 방식으로 빌드할지 고르는 곳입니다. 바로 옆에는 「x64」라고 적힌 **솔루션 플랫폼** 상자가 있습니다.

| 구성 | 쓰임 | Visual Studio가 정의하는 매크로 |
|---|---|---|
| Debug | 개발하면서 디버거로 버그를 찾을 때. 지금까지 모든 빌드 | `_DEBUG` |
| Release | 완성된 프로그램을 내보낼 때. 실행 속도가 빠르게 번역됨 | `NDEBUG` |

Chapter 06에서 「전처리기 정의」에 `_CRT_SECURE_NO_WARNINGS`를 추가했을 때 값이 `_DEBUG;_CONSOLE;_CRT_SECURE_NO_WARNINGS;...`처럼 보였습니다. 맨 앞의 `_DEBUG`가 바로 Debug 구성에서 Visual Studio가 미리 넣어 둔 매크로입니다.

```c
#include <stdio.h>

int main(void)
{
#ifdef _DEBUG
    printf("Debug 빌드입니다\n");
#else
    printf("Release 빌드입니다\n");
#endif
    return 0;
}
```

**실행 결과** (Debug 구성)

```text
Debug 빌드입니다
```

구성을 바꿔서 다시 실행해 봅니다.

1. 도구 모음의 **Debug** 상자 옆 ▼를 누르고 **Release**를 고릅니다.
2. **Ctrl+F5**로 빌드하고 실행합니다.

**실행 결과** (Release 구성)

```text
Release 빌드입니다
```

소스 코드는 그대로인데, Release 구성에서는 `_DEBUG`가 정의되지 않으므로 `#else` 쪽이 남았습니다. 확인이 끝나면 다시 **Debug**로 돌려 둡니다. Chapter 06의 방법 1로 `_CRT_SECURE_NO_WARNINGS`를 Debug 구성에만 넣었다면, Release 구성에서는 `scanf`를 쓰는 프로그램에 C4996이 다시 나타납니다.

**직접 만든 매크로를 설정에 넣기**

Chapter 06의 방법 1과 같은 곳에 직접 만든 매크로 이름을 넣을 수도 있습니다. 아래 코드를 준비합니다.

```c
#include <stdio.h>

int main(void)
{
    int gold = 500;

#ifdef CHEAT_MODE
    gold = 99999;
    printf("치트 모드 켜짐\n");
#endif
    printf("골드: %d\n", gold);
    return 0;
}
```

설정에 아무것도 넣지 않고 실행하면 `골드: 500` 한 줄만 나옵니다. 이제 설정에 `CHEAT_MODE`를 넣습니다.

1. 위쪽 메뉴에서 **프로젝트 → 속성**을 누릅니다.
2. **구성**이 「활성(Debug)」인지 확인합니다.
3. 왼쪽에서 **구성 속성 → C/C++ → 전처리기**를 엽니다.
4. 오른쪽 **전처리기 정의** 줄의 ▼를 누르고 **<편집...>**을 고릅니다.
5. 위쪽 입력 칸의 새 줄에 `CHEAT_MODE`를 입력하고 **확인**을 누릅니다.
6. **적용**, **확인**을 누르고 Ctrl+F5로 실행합니다.

**실행 결과**

```text
치트 모드 켜짐
골드: 99999
```

설정에 적은 이름은 프로젝트의 모든 `.c` 파일 맨 위에 `#define`을 적은 것과 같습니다. 이름만 적으면 값이 1인 매크로가 되므로, 위 설정은 `#define CHEAT_MODE 1`과 같습니다. 값을 정하고 싶으면 `START_LEVEL=10`처럼 `이름=값`으로 적습니다. 확인이 끝나면 4단계 창에서 `CHEAT_MODE` 줄을 지워 둡니다.

### 26-14 문자열로 바꾸는 # 연산자

**붙어 있는 문자열은 하나로 합쳐진다**

먼저 문자열의 성질 하나를 봅니다. 큰따옴표로 감싼 문자열 두 개를 사이에 띄어쓰기만 두고 나란히 적으면, 컴파일러가 하나의 문자열로 이어 붙입니다.

```c
#include <stdio.h>

int main(void)
{
    printf("Hello, " "World\n");
    printf("HP: " "%d" "\n", 80);
    return 0;
}
```

**실행 결과**

```text
Hello, World
HP: 80
```

`"Hello, " "World\n"`은 `"Hello, World\n"`과 같고, `"HP: " "%d" "\n"`은 `"HP: %d\n"`과 같습니다.

**`#` 연산자**

함수형 매크로의 바꿀 내용 안에서 매개변수 앞에 `#`을 붙이면, 인자로 적은 글자를 큰따옴표로 감싼 **문자열**로 바꿉니다. 이것을 **문자열화**라고 합니다.

```c
#include <stdio.h>

#define STR(x) #x

int main(void)
{
    printf("%s\n", STR(player_hp));
    printf("%s\n", STR(3 + 4));
    return 0;
}
```

**실행 결과**

```text
player_hp
3 + 4
```

`STR(player_hp)`는 `"player_hp"`로, `STR(3 + 4)`는 `"3 + 4"`로 바뀝니다. 계산하지 않고 적은 글자 그대로 문자열이 되므로 7이 아니라 `3 + 4`가 출력됩니다. `player_hp`라는 변수가 없어도 됩니다. 글자로만 쓰이기 때문입니다.

**식과 값을 함께 출력하는 매크로**

문자열화와 문자열 이어 붙이기를 함께 쓰면, 디버깅할 때 아주 편한 매크로를 만들 수 있습니다.

```c
#include <stdio.h>

#define SHOW(x) printf(#x " = %d\n", x)

int main(void)
{
    int hp = 80;
    int atk = 15;

    SHOW(hp);
    SHOW(atk * 2);
    SHOW(hp - atk);
    return 0;
}
```

**실행 결과**

```text
hp = 80
atk * 2 = 30
hp - atk = 65
```

`SHOW(atk * 2)`는 다음 순서로 바뀝니다.

```text
SHOW(atk * 2)
  ▼  #x는 "atk * 2"로, x는 atk * 2로 바뀜
printf("atk * 2" " = %d\n", atk * 2)
  ▼  붙어 있는 문자열 두 개가 합쳐짐
printf("atk * 2 = %d\n", atk * 2)
```

같은 인자가 한 번은 글자로, 한 번은 계산식으로 쓰였습니다. 함수는 인자의 값만 받으므로 이런 일을 할 수 없습니다. `#`은 함수형 매크로의 매개변수 앞에서만 쓸 수 있습니다.

### 26-15 이름을 이어 붙이는 ## 연산자

**`##`**는 바꿀 내용 안에서 양쪽의 토큰 두 개를 이어 붙여 토큰 하나로 만드는 연산자입니다. 이것을 **토큰 결합**이라고 합니다. 이름 조각을 이어 붙여 변수 이름이나 함수 이름을 만들 때 씁니다.

```c
#include <stdio.h>

#define JOIN(a, b) a##b

int main(void)
{
    int score = 70;

    printf("%d\n", JOIN(12, 34));
    printf("%d\n", JOIN(sco, re));
    return 0;
}
```

**실행 결과**

```text
1234
70
```

`JOIN(12, 34)`는 `12`와 `34`를 붙인 정수 토큰 `1234`가 됩니다. `JOIN(sco, re)`는 `sco`와 `re`를 붙인 이름 `score`가 되어 변수 `score`의 값 70이 출력됩니다. 더하기나 문자열 이어 붙이기가 아니라, 코드의 글자를 이어 붙여 새 낱말을 만든 것입니다.

게임에서 이름이 일정한 규칙으로 지어진 변수들을 다룰 때 `#`과 `##`를 함께 쓸 수 있습니다.

```c
#include <stdio.h>

#define PLAYER(name) player_##name
#define PRINT_STAT(name) printf(#name ": %d\n", player_##name)

int main(void)
{
    int player_hp = 100;
    int player_mp = 40;

    PLAYER(hp) = PLAYER(hp) - 25;
    PRINT_STAT(hp);
    PRINT_STAT(mp);
    return 0;
}
```

**실행 결과**

```text
hp: 75
mp: 40
```

| 전처리 전 | 전처리 후 |
|---|---|
| `PLAYER(hp) = PLAYER(hp) - 25;` | `player_hp = player_hp - 25;` |
| `PRINT_STAT(hp);` | `printf("hp" ": %d\n", player_hp);` |
| `PRINT_STAT(mp);` | `printf("mp" ": %d\n", player_mp);` |

`PRINT_STAT`에서 같은 인자 `hp`가 `#name`으로는 문자열 `"hp"`가, `player_##name`으로는 변수 이름 `player_hp`가 되었습니다.

| 연산자 | 하는 일 | 예 | 결과 |
|---|---|---|---|
| `#` | 인자를 문자열로 바꾼다 | `#x`에 `hp` | `"hp"` |
| `##` | 양쪽 토큰을 이어 붙인다 | `player_##name`에 `hp` | `player_hp` |

`##`는 코드를 짧게 해 주지만, 코드에 적힌 글자와 실제 이름이 달라서 읽기 어려워집니다. `player_hp`를 검색해도 `PLAYER(hp)`는 찾을 수 없습니다. 같은 모양의 코드를 많이 반복해야 할 때만 씁니다.

### 26-16 미리 정의된 매크로

`#define`을 하지 않아도 처음부터 정의되어 있는 매크로가 있습니다. 이런 매크로를 **미리 정의된 매크로**라고 합니다. 이름 앞뒤에 밑줄이 두 개씩 붙은 다음 네 개는 C 표준이 정해 두어서 어느 컴파일러에서나 쓸 수 있습니다.

| 매크로 | 바뀌는 내용 | 자료형 |
|---|---|---|
| `__FILE__` | 지금 전처리 중인 소스 파일의 경로 | 문자열 |
| `__LINE__` | 이 매크로가 적힌 줄 번호 | 정수 |
| `__DATE__` | 빌드한 날짜, `"Mmm dd yyyy"` 모양 | 문자열 |
| `__TIME__` | 빌드한 시각, `"hh:mm:ss"` 모양 | 문자열 |

```c
#include <stdio.h>

int main(void)
{
    printf("파일: %s\n", __FILE__);
    printf("줄: %d\n", __LINE__);
    printf("빌드 날짜: %s\n", __DATE__);
    printf("빌드 시각: %s\n", __TIME__);
    return 0;
}
```

**실행 결과** (예)

```text
파일: C:\Users\user\source\repos\Project1\Project1\main.c
줄: 6
빌드 날짜: Dec  1 2026
빌드 시각: 14:05:31
```

- `__FILE__`은 `main.c`가 저장된 전체 경로로 바뀝니다. 프로젝트를 만든 위치에 따라 다르게 나옵니다.
- `__LINE__`은 `__LINE__`이 적힌 줄의 번호로 바뀝니다. `#include`가 1번 줄, 빈 줄이 2번 줄이므로 두 번째 `printf`는 6번 줄입니다.
- `__DATE__`는 월을 영어 세 글자로, 일을 두 칸으로 적습니다. 1일이면 `Dec  1`처럼 일 앞에 빈칸이 하나 더 있습니다.
- `__DATE__`와 `__TIME__`은 **실행한** 때가 아니라 **빌드한** 때입니다. 전처리할 때 그 순간의 날짜와 시각이 문자열로 박혀 들어가기 때문입니다. 코드를 고치지 않고 Ctrl+F5를 다시 누르면 다시 빌드하지 않으므로 같은 시각이 나옵니다.

**`__LINE__`으로 위치 알려 주는 로그 만들기**

`__LINE__`을 함수형 매크로 안에 적으면, 매크로를 정의한 줄이 아니라 매크로를 **호출한 줄**의 번호로 바뀝니다. 매크로가 호출한 자리에 글자로 바뀌어 들어간 뒤에 `__LINE__`이 처리되기 때문입니다.

```c
#include <stdio.h>

#define LOG(msg) printf("[%d번 줄] %s\n", __LINE__, msg)

int main(void)
{
    int hp = 30;

    LOG("게임 시작");
    hp = hp - 40;
    if (hp < 0)
    {
        LOG("체력이 0 아래로 내려감");
        hp = 0;
    }
    LOG("게임 끝");
    return 0;
}
```

**실행 결과**

```text
[9번 줄] 게임 시작
[13번 줄] 체력이 0 아래로 내려감
[16번 줄] 게임 끝
```

세 `LOG`가 각각 9번, 13번, 16번 줄에 있으므로 그 번호가 출력됩니다. 프로그램이 길어지면 로그가 어느 줄에서 출력되었는지 바로 알 수 있어서 버그를 찾기 쉽습니다. 이런 일은 함수로는 할 수 없습니다. 함수 안에 `__LINE__`을 적으면 항상 함수 안의 그 줄 번호가 나오기 때문입니다.

**Visual Studio가 정의하는 매크로**

Visual Studio는 자기만의 매크로도 미리 정의합니다. 이 이름들은 다른 컴파일러에는 없을 수 있습니다.

| 매크로 | 정의되는 경우 |
|---|---|
| `_WIN32` | Windows용으로 빌드할 때 (32비트, 64비트 모두) |
| `_WIN64` | 64비트 Windows용으로 빌드할 때 (솔루션 플랫폼 x64) |
| `_MSC_VER` | 항상. 값은 컴파일러의 버전 번호 |
| `_DEBUG` | Debug 구성일 때 (26-13) |

```c
#include <stdio.h>

int main(void)
{
#ifdef _WIN64
    printf("64비트 Windows용 빌드\n");
#endif
    printf("_MSC_VER = %d\n", _MSC_VER);
    return 0;
}
```

**실행 결과** (예)

```text
64비트 Windows용 빌드
_MSC_VER = 1944
```

솔루션 플랫폼이 x64이므로 첫 줄이 출력됩니다. `_MSC_VER`의 숫자는 설치한 Visual Studio의 버전마다 다릅니다. 여러 운영체제에서 빌드되는 C 프로그램은 `#ifdef _WIN32`처럼 이런 매크로로 운영체제마다 다른 코드를 고릅니다. Chapter 01에서 말한 C의 이식성을 지키는 데 조건부 컴파일이 쓰이는 것입니다.

### 26-17 _CRT_SECURE_NO_WARNINGS 완전히 이해하기

Chapter 06부터 `scanf`, `fopen`을 쓰는 모든 프로그램의 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 적었습니다. 지금까지 배운 것으로 이 줄이 하는 일을 처음부터 끝까지 설명할 수 있습니다.

**이름의 뜻**

| 조각 | 뜻 |
|---|---|
| `CRT` | C Run-Time library. `printf`, `scanf` 같은 함수의 기계어가 들어 있는 Visual Studio의 C 라이브러리 |
| `SECURE` | 보안 |
| `NO_WARNINGS` | 경고를 내지 않음 |

곧 "C 라이브러리의 보안 경고를 내지 마라"는 뜻의 이름입니다. 바꿀 내용 없이 이름만 정의하는 매크로이고, 26-11에서 본 것처럼 **정의되어 있는지만** 중요합니다.

**경고는 헤더 파일 안의 조건부 컴파일이 만든다**

C4996의 메시지를 다시 보면, 영어 문장 안에 `_CRT_SECURE_NO_WARNINGS`라는 이름이 들어 있습니다.

```text
'scanf': This function or variable may be unsafe. Consider using scanf_s instead.
To disable deprecation, use _CRT_SECURE_NO_WARNINGS. See online help for details.
```

이 문장은 컴파일러 안이 아니라 헤더 파일 안에 문자열로 적혀 있습니다. `stdio.h`는 맨 앞에서 `corecrt.h`라는 다른 헤더를 `#include`하고, `corecrt.h`는 다시 `vcruntime.h`를 `#include`합니다. 이 `vcruntime.h` 안에 다음과 같은 조건부 컴파일이 있습니다. 실제 파일은 더 복잡하므로 핵심만 남긴 모양입니다.

```c
/* vcruntime.h 안 (핵심만 남긴 모양) */
#ifdef _CRT_SECURE_NO_WARNINGS
    #define _CRT_INSECURE_DEPRECATE(_Replacement)
#else
    #define _CRT_INSECURE_DEPRECATE(_Replacement) __declspec(deprecated(      \
        "This function or variable may be unsafe. Consider using "          \
        #_Replacement                                                        \
        " instead. To disable deprecation, use _CRT_SECURE_NO_WARNINGS. "    \
        "See online help for details."))
#endif

/* stdio.h 안 (핵심만 남긴 모양) */
_CRT_INSECURE_DEPRECATE(scanf_s) int scanf(const char *format, ...);
```

처음 보는 것은 두 가지입니다.

- `__declspec(deprecated("메시지"))`는 Visual Studio에만 있는 표시로, "이 표시가 붙은 함수를 호출하면 이 메시지로 경고 C4996을 내라"는 뜻입니다.
- `scanf` 원형의 매개변수 자리에 있는 `...`은 "인자 개수가 정해지지 않았다"는 뜻입니다. `scanf`와 `printf`가 인자를 몇 개든 받을 수 있는 것이 이 때문입니다.

이제 두 경우를 전처리기의 눈으로 따라가 봅니다.

**경우 1. `_CRT_SECURE_NO_WARNINGS`를 정의하지 않았을 때**

```text
① #ifdef _CRT_SECURE_NO_WARNINGS → 정의되어 있지 않음 → #else 쪽이 남음
② _CRT_INSECURE_DEPRECATE(_Replacement)가 __declspec(deprecated(...))로 정의됨
③ stdio.h의 _CRT_INSECURE_DEPRECATE(scanf_s)가 바뀜
     #_Replacement → "scanf_s"   (26-14의 문자열화)
     붙어 있는 문자열들이 하나로 합쳐짐
④ 결과:
     __declspec(deprecated("This function ... Consider using scanf_s instead. ..."))
     int scanf(const char *format, ...);
⑤ main에서 scanf를 호출 → 컴파일러가 표시를 보고 C4996을 냄
```

경고 문장에 `scanf_s`라는 대체 함수 이름이 들어간 것은 `#_Replacement`의 문자열화 덕분입니다. `fopen`의 원형에는 `_CRT_INSECURE_DEPRECATE(fopen_s)`가 붙어 있어서, Chapter 24에서 본 C4996 메시지에는 `fopen_s`가 들어갑니다. 매크로 하나로 함수마다 다른 경고 문장을 만든 것입니다.

**경우 2. 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 적었을 때**

```text
① #define _CRT_SECURE_NO_WARNINGS → 이름이 정의됨
② #include <stdio.h> → vcruntime.h의 #ifdef _CRT_SECURE_NO_WARNINGS → 정의되어 있음
③ 위쪽이 남음: _CRT_INSECURE_DEPRECATE(_Replacement)의 바꿀 내용은 비어 있음
④ stdio.h의 _CRT_INSECURE_DEPRECATE(scanf_s)가 아무 글자도 아닌 것으로 바뀜
⑤ 결과: int scanf(const char *format, ...);   (표시가 없음)
⑥ main에서 scanf를 호출해도 경고가 나지 않음
```

**`#include`보다 아래에 적으면 효과가 없는 이유**

```c
#include <stdio.h>
#define _CRT_SECURE_NO_WARNINGS
```

이렇게 적으면 전처리기는 `#include <stdio.h>`를 먼저 처리합니다. 그 안의 `#ifdef _CRT_SECURE_NO_WARNINGS`를 만난 순간에는 아직 다음 줄의 `#define`을 읽지 않았으므로 경우 1이 되고, `scanf`에는 이미 경고 표시가 붙습니다. 그다음 줄에서 이름을 정의해도 이미 지나간 `#ifdef`는 다시 검사하지 않습니다. 26-11의 `BONUS` 예제와 같은 원리입니다. 그래서 이 줄은 반드시 `#include`보다 **위**에 적습니다.

**프로젝트 설정으로 넣은 경우**

Chapter 06의 방법 1, 곧 「전처리기 정의」에 `_CRT_SECURE_NO_WARNINGS`를 넣으면, 26-13에서 본 것처럼 모든 `.c` 파일의 맨 위, 첫 줄보다도 앞에 `#define _CRT_SECURE_NO_WARNINGS 1`을 적은 것과 같습니다. 어떤 `#include`보다도 먼저 정의되므로 항상 효과가 있습니다.

방법 1과 방법 2를 함께 쓰면, 설정이 정의한 값은 `1`이고 소스 코드의 `#define`은 바꿀 내용이 비어 있어서 같은 이름을 다른 내용으로 두 번 정의한 것이 됩니다. 그래서 26-10에서 본 경고 C4005 「매크로 재정의」가 나타납니다. `#ifdef`는 정의되어 있는지만 보므로 결과에는 차이가 없고, 경고만 보일 뿐 빌드와 실행에는 문제가 없습니다.

| 적은 곳 | 정의되는 때 | 결과 |
|---|---|---|
| 첫 줄, `#include`보다 위 | `stdio.h`를 붙여 넣기 전 | 경고 없음 |
| `#include`보다 아래 | `stdio.h`를 이미 처리한 뒤 | C4996 그대로 |
| 프로젝트 설정 「전처리기 정의」 | 모든 파일의 첫 줄보다 먼저 | 경고 없음 |
| 첫 줄과 프로젝트 설정 둘 다 | 두 번 | 경고 없음, 대신 C4005 |

직접 확인하고 싶으면 26-5에서 `stdio.h`를 연 것처럼 `stdio.h`를 열고 **Ctrl+F**로 `corecrt.h`를 찾은 뒤, 그 `#include` 줄에서 F12를 눌러 `corecrt.h`를 엽니다. `corecrt.h`에서도 같은 방법으로 `vcruntime.h`를 찾아 F12로 엽니다. 거기서 `_CRT_SECURE_NO_WARNINGS`를 검색하면 위와 같은 `#ifdef` 구역을 찾을 수 있습니다. 실제 파일에는 `#ifndef`가 한 겹 더 있고 `__declspec(deprecated(...))` 대신 그것을 바꿔 주는 다른 매크로 이름이 적혀 있지만, 흐름은 같습니다.

**전처리 지시문 정리**

| 지시문·연산자 | 하는 일 | 예 |
|---|---|---|
| `#include <파일>` | 표준 헤더 폴더에서 찾아 붙여 넣기 | `#include <stdio.h>` |
| `#include "파일"` | 프로젝트 폴더부터 찾아 붙여 넣기 | `#include "game.h"` |
| `#define 이름 내용` | 객체형 매크로 | `#define MAX_HP 100` |
| `#define 이름(매개변수) 내용` | 함수형 매크로 | `#define SQUARE(x) ((x) * (x))` |
| `#undef 이름` | 매크로 정의 없애기 | `#undef DAMAGE` |
| `#ifdef` / `#ifndef` | 정의되어 있는지로 줄 남기기 | `#ifdef DEBUG_MODE` |
| `#if` / `#elif` / `#else` / `#endif` | 값으로 줄 남기기 | `#if DIFFICULTY == 2` |
| `defined(이름)` | `#if` 안에서 정의 여부 (1 또는 0) | `#if defined(A) && B > 1` |
| `#` | 인자를 문자열로 | `#define STR(x) #x` |
| `##` | 토큰 이어 붙이기 | `#define JOIN(a, b) a##b` |

## 연습문제

입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다. `scanf`를 쓰는 답은 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 둡니다.

### 쉬움

#### 1. 상수 매크로 출력

`#define`으로 게임 이름 `GAME_NAME`을 `"Hero"`로, 최대 레벨 `MAX_LEVEL`을 99로 정하고 출력하세요.

입력: 없음

출력 예:

```text
게임: Hero
최대 레벨: 99
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define GAME_NAME "Hero"
#define MAX_LEVEL 99

int main(void)
{
    printf("게임: %s\n", GAME_NAME);
    printf("최대 레벨: %d\n", MAX_LEVEL);
    return 0;
}
```

문자열 매크로는 `%s`, 정수 매크로는 `%d`로 출력합니다. `#define` 줄 끝에는 세미콜론을 붙이지 않습니다.

</details>

#### 2. 원의 넓이

`#define PI 3.14`를 정하고, 정수 반지름을 입력받아 원의 넓이를 소수 둘째 자리까지 출력하세요.

입력 예:

```text
5
```

출력 예:

```text
넓이: 78.50
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define PI 3.14

int main(void)
{
    int r = 0;

    scanf("%d", &r);
    printf("넓이: %.2f\n", PI * r * r);
    return 0;
}
```

`PI * r * r`은 `3.14 * r * r`로 바뀝니다. 실수가 섞였으므로 결과는 실수 78.5입니다.

</details>

#### 3. 배열 크기 매크로

`#define SIZE 5`를 정하고, 이 매크로로 배열 크기와 반복 횟수를 정해 정수 5개를 입력받은 뒤 합을 출력하세요.

입력 예:

```text
3 1 4 1 5
```

출력 예:

```text
합: 14
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define SIZE 5

int main(void)
{
    int nums[SIZE];
    int sum = 0;
    int i;

    for (i = 0; i < SIZE; i++)
    {
        scanf("%d", &nums[i]);
        sum += nums[i];
    }
    printf("합: %d\n", sum);
    return 0;
}
```

`const int SIZE = 5;`로는 C에서 배열 크기를 정할 수 없지만, 매크로는 전처리 뒤 숫자 5가 되므로 쓸 수 있습니다.

</details>

#### 4. 세미콜론 실수 고치기

아래 코드는 빌드되지 않습니다. 원인을 찾아 고치고, 고친 코드의 출력을 쓰세요.

```c
#include <stdio.h>

#define SPEED 10;

int main(void)
{
    int distance = SPEED * 3;
    printf("%d\n", distance);
    return 0;
}
```

입력: 없음

출력 예:

```text
30
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define SPEED 10

int main(void)
{
    int distance = SPEED * 3;
    printf("%d\n", distance);
    return 0;
}
```

원래 코드는 `int distance = 10; * 3;`으로 바뀝니다. `10;`에서 선언이 끝나고 `* 3;`이라는 이상한 문장이 남아 오류가 납니다. `#define` 줄 끝의 `;`을 지우면 `int distance = 10 * 3;`이 되어 30이 출력됩니다.

</details>

#### 5. 괄호 없는 상수 매크로

`#define BAD_TOTAL 3 + 4`와 `#define TOTAL (3 + 4)`를 정하고, 각각에 10을 곱한 값을 한 줄씩 출력하세요.

입력: 없음

출력 예:

```text
43
70
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define BAD_TOTAL 3 + 4
#define TOTAL (3 + 4)

int main(void)
{
    printf("%d\n", BAD_TOTAL * 10);
    printf("%d\n", TOTAL * 10);
    return 0;
}
```

`BAD_TOTAL * 10`은 `3 + 4 * 10`이 되어 곱셈을 먼저 하므로 3 + 40 = 43입니다. `TOTAL * 10`은 `(3 + 4) * 10`이 되어 70입니다.

</details>

#### 6. 직접 만든 헤더 파일

프로젝트에 헤더 파일 `game.h`를 추가하고, 그 안에 `#define MAX_HP 100`과 `#define START_GOLD 500`을 적으세요. `main.c`에서 `game.h`를 포함해 두 값을 출력합니다.

입력: 없음

출력 예:

```text
최대 체력: 100
시작 골드: 500
```

<details><summary>정답</summary>

`game.h`

```c
#pragma once

#define MAX_HP 100
#define START_GOLD 500
```

`main.c`

```c
#include <stdio.h>
#include "game.h"

int main(void)
{
    printf("최대 체력: %d\n", MAX_HP);
    printf("시작 골드: %d\n", START_GOLD);
    return 0;
}
```

직접 만든 헤더 파일은 `" "`로 감쌉니다. `<game.h>`로 쓰면 표준 헤더 폴더에서만 찾으므로 오류 C1083이 납니다.

</details>

#### 7. 제곱 매크로

함수형 매크로 `SQUARE(x)`를 만들고, 정수 하나를 입력받아 제곱을 출력하세요.

입력 예:

```text
7
```

출력 예:

```text
49
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define SQUARE(x) ((x) * (x))

int main(void)
{
    int n = 0;

    scanf("%d", &n);
    printf("%d\n", SQUARE(n));
    return 0;
}
```

`SQUARE(n)`은 `((n) * (n))`으로 바뀝니다.

</details>

#### 8. 세제곱 매크로

세제곱을 구하는 함수형 매크로 `CUBE(x)`를 만드세요. `CUBE(2 + 1)`은 27, `CUBE(-2)`는 -8이 나와야 합니다.

입력: 없음

출력 예:

```text
27
-8
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define CUBE(x) ((x) * (x) * (x))

int main(void)
{
    printf("%d\n", CUBE(2 + 1));
    printf("%d\n", CUBE(-2));
    return 0;
}
```

`CUBE(2 + 1)`은 `((2 + 1) * (2 + 1) * (2 + 1))`이 되어 27입니다. 매개변수에 괄호가 없으면 `2 + 1 * 2 + 1 * 2 + 1`이 되어 7이 나옵니다.

</details>

#### 9. 큰 값 매크로

두 값 중 큰 값을 고르는 함수형 매크로 `MAX(a, b)`를 만들고, 정수 두 개를 입력받아 큰 값을 출력하세요.

입력 예:

```text
3 9
```

출력 예:

```text
9
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define MAX(a, b) ((a) > (b) ? (a) : (b))

int main(void)
{
    int a = 0;
    int b = 0;

    scanf("%d %d", &a, &b);
    printf("%d\n", MAX(a, b));
    return 0;
}
```

</details>

#### 10. 세 수 중 가장 작은 값

두 값 중 작은 값을 고르는 함수형 매크로 `MIN(a, b)`를 만들고, 이 매크로를 두 번 써서 정수 세 개 중 가장 작은 값을 출력하세요.

입력 예:

```text
7 2 5
```

출력 예:

```text
2
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define MIN(a, b) ((a) < (b) ? (a) : (b))

int main(void)
{
    int a = 0;
    int b = 0;
    int c = 0;

    scanf("%d %d %d", &a, &b, &c);
    printf("%d\n", MIN(MIN(a, b), c));
    return 0;
}
```

안쪽 `MIN(a, b)`가 먼저 바뀌고, 그 결과 식 전체가 바깥 `MIN`의 첫 번째 인자가 됩니다. 7과 2 중 2, 2와 5 중 2입니다.

</details>

#### 11. 짝수 판별 매크로

정수가 짝수이면 1, 홀수이면 0이 되는 함수형 매크로 `IS_EVEN(n)`을 만들고, 입력한 수가 짝수인지 홀수인지 출력하세요.

입력 예:

```text
7
```

출력 예:

```text
홀수
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define IS_EVEN(n) ((n) % 2 == 0)

int main(void)
{
    int n = 0;

    scanf("%d", &n);
    if (IS_EVEN(n))
    {
        printf("짝수\n");
    }
    else
    {
        printf("홀수\n");
    }
    return 0;
}
```

비교 연산의 결과가 1 또는 0이므로 `if`의 조건으로 바로 쓸 수 있습니다.

</details>

#### 12. 디버그 출력 켜기

`#define DEBUG_MODE`를 적고, `#ifdef`로 `DEBUG_MODE`가 정의되어 있을 때만 `[디버그]` 줄이 출력되게 하세요. 골드 300에서 120을 뺀 뒤 출력합니다. `#define DEBUG_MODE` 줄을 지우면 `남은 골드` 줄만 출력되어야 합니다.

입력: 없음

출력 예:

```text
[디버그] gold = 180
남은 골드: 180
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define DEBUG_MODE

int main(void)
{
    int gold = 300;

    gold = gold - 120;
#ifdef DEBUG_MODE
    printf("[디버그] gold = %d\n", gold);
#endif
    printf("남은 골드: %d\n", gold);
    return 0;
}
```

`DEBUG_MODE`가 정의되어 있지 않으면 `#ifdef`부터 `#endif`까지의 줄이 전처리 단계에서 지워집니다.

</details>

#### 13. 언어 고르기

`#define ENGLISH`가 있으면 `Hello`, 없으면 `안녕하세요`를 출력하도록 `#ifdef`, `#else`, `#endif`로 만드세요. 아래 출력 예는 `#define ENGLISH`가 있을 때입니다.

입력: 없음

출력 예:

```text
Hello
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define ENGLISH

int main(void)
{
#ifdef ENGLISH
    printf("Hello\n");
#else
    printf("안녕하세요\n");
#endif
    return 0;
}
```

</details>

#### 14. 기본값 정하기

`#ifndef`를 써서 `MAX_PLAYER`가 정의되어 있지 않을 때만 4로 정의하세요. 파일 맨 위에 `#define MAX_PLAYER 2`를 적어 두고 실행하면 2가, 그 줄을 지우면 4가 출력되어야 합니다. 아래 출력 예는 `#define MAX_PLAYER 2`가 있을 때입니다.

입력: 없음

출력 예:

```text
최대 인원: 2
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define MAX_PLAYER 2

#ifndef MAX_PLAYER
#define MAX_PLAYER 4
#endif

int main(void)
{
    printf("최대 인원: %d\n", MAX_PLAYER);
    return 0;
}
```

`#ifndef MAX_PLAYER`를 만났을 때 이미 2로 정의되어 있으므로 `#define MAX_PLAYER 4`는 지워집니다. 순서가 반대라면, 곧 `#define MAX_PLAYER 2`가 `#endif` 아래에 있다면 4로 정의된 뒤 2로 다시 정의되어 C4005 경고가 납니다.

</details>

#### 15. 문자열화 매크로

`#define STR(x) #x`를 만들고, `STR(sword)`와 `STR(10 * 3)`을 써서 아래처럼 출력하세요. 둘째 줄의 30은 실제로 계산한 값입니다.

입력: 없음

출력 예:

```text
sword
10 * 3 = 30
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define STR(x) #x

int main(void)
{
    printf("%s\n", STR(sword));
    printf("%s = %d\n", STR(10 * 3), 10 * 3);
    return 0;
}
```

`STR(10 * 3)`은 계산하지 않고 글자 그대로 `"10 * 3"`이 됩니다. 값 30은 `%d` 자리의 `10 * 3`이 계산한 것입니다.

</details>

### 보통

#### 16. 식과 값 함께 출력하기

`#`과 문자열 이어 붙이기로 `SHOW(x)` 매크로를 만드세요. `SHOW(식)`은 `식 = 값` 한 줄을 출력합니다. 정수 `hp`, `atk`를 입력받아 `SHOW(hp)`, `SHOW(atk)`, `SHOW(hp - atk)`, `SHOW(atk * 2)`를 차례로 호출합니다.

입력 예:

```text
80 15
```

출력 예:

```text
hp = 80
atk = 15
hp - atk = 65
atk * 2 = 30
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define SHOW(x) printf(#x " = %d\n", x)

int main(void)
{
    int hp = 0;
    int atk = 0;

    scanf("%d %d", &hp, &atk);
    SHOW(hp);
    SHOW(atk);
    SHOW(hp - atk);
    SHOW(atk * 2);
    return 0;
}
```

`SHOW(hp - atk)`는 `printf("hp - atk" " = %d\n", hp - atk)`가 되고, 붙어 있는 두 문자열이 합쳐져 `"hp - atk = %d\n"`이 됩니다.

</details>

#### 17. 범위 안으로 맞추기

값 `x`가 `lo`보다 작으면 `lo`, `hi`보다 크면 `hi`, 그 사이면 `x` 그대로가 되는 함수형 매크로 `CLAMP(x, lo, hi)`를 만드세요. 정수 세 개를 입력받아 각각 0~100 범위로 맞춘 값을 한 줄씩 출력합니다.

입력 예:

```text
150 -20 55
```

출력 예:

```text
100
0
55
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define CLAMP(x, lo, hi) ((x) < (lo) ? (lo) : ((x) > (hi) ? (hi) : (x)))

int main(void)
{
    int a = 0;
    int b = 0;
    int c = 0;

    scanf("%d %d %d", &a, &b, &c);
    printf("%d\n", CLAMP(a, 0, 100));
    printf("%d\n", CLAMP(b, 0, 100));
    printf("%d\n", CLAMP(c, 0, 100));
    return 0;
}
```

조건 연산자 안에 조건 연산자를 하나 더 넣었습니다. 150은 0보다 작지 않고 100보다 크므로 100, -20은 0보다 작으므로 0, 55는 그대로입니다. `x`가 여러 번 나오므로 인자에 `++` 같은 식을 넣으면 안 됩니다.

</details>

#### 18. 스탯 출력 매크로

변수 `player_hp`, `player_mp`, `player_atk`에 정수 세 개를 입력받으세요. `#`과 `##`를 함께 쓰는 매크로 `PRINT_STAT(name)`을 만들어, `PRINT_STAT(hp)`가 `hp: 값`을 출력하게 합니다.

입력 예:

```text
120 50 30
```

출력 예:

```text
hp: 120
mp: 50
atk: 30
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define PRINT_STAT(name) printf(#name ": %d\n", player_##name)

int main(void)
{
    int player_hp = 0;
    int player_mp = 0;
    int player_atk = 0;

    scanf("%d %d %d", &player_hp, &player_mp, &player_atk);
    PRINT_STAT(hp);
    PRINT_STAT(mp);
    PRINT_STAT(atk);
    return 0;
}
```

`PRINT_STAT(atk)`는 `printf("atk" ": %d\n", player_atk)`가 됩니다. `#name`은 문자열 `"atk"`, `player_##name`은 변수 이름 `player_atk`입니다.

</details>

#### 19. 난이도별 적 능력치

`#define DIFFICULTY 3`을 정하고, `#if`, `#elif`, `#else`로 난이도에 따라 매크로 `ENEMY_HP`와 `ENEMY_ATK`를 다르게 정의하세요. 난이도 1이면 50과 5, 2이면 100과 15, 그 밖이면 200과 30입니다. 난이도와 두 값을 출력합니다.

입력: 없음

출력 예:

```text
난이도: 3
적 체력: 200
적 공격력: 30
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define DIFFICULTY 3

#if DIFFICULTY == 1
#define ENEMY_HP 50
#define ENEMY_ATK 5
#elif DIFFICULTY == 2
#define ENEMY_HP 100
#define ENEMY_ATK 15
#else
#define ENEMY_HP 200
#define ENEMY_ATK 30
#endif

int main(void)
{
    printf("난이도: %d\n", DIFFICULTY);
    printf("적 체력: %d\n", ENEMY_HP);
    printf("적 공격력: %d\n", ENEMY_ATK);
    return 0;
}
```

조건부 컴파일 구역 안에 `#define`을 넣으면 조건에 맞는 쪽의 정의만 남습니다. `DIFFICULTY`를 1이나 2로 바꾸면 `main`은 고치지 않아도 출력이 바뀝니다.

</details>

#### 20. 중괄호 없는 if에서도 안전한 매크로

이름과 점수를 두 줄로 출력하는 매크로 `PRINT_RESULT(name, score)`를 만드세요. 아래 `main`을 **고치지 않고** 그대로 썼을 때 올바르게 동작해야 합니다. 점수가 60 이상이면 두 줄, 아니면 `불합격`만 출력됩니다.

```c
int main(void)
{
    char name[20];
    int score = 0;

    scanf("%19s %d", name, &score);
    if (score >= 60)
        PRINT_RESULT(name, score);
    else
        printf("불합격\n");
    return 0;
}
```

입력 예 1:

```text
Kim 75
```

출력 예 1:

```text
이름: Kim
점수: 75
```

입력 예 2:

```text
Lee 40
```

출력 예 2:

```text
불합격
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define PRINT_RESULT(name, score)       \
    do                                  \
    {                                   \
        printf("이름: %s\n", name);     \
        printf("점수: %d\n", score);    \
    } while (0)

int main(void)
{
    char name[20];
    int score = 0;

    scanf("%19s %d", name, &score);
    if (score >= 60)
        PRINT_RESULT(name, score);
    else
        printf("불합격\n");
    return 0;
}
```

`do { ... } while (0)`로 감싸면 두 `printf`가 문장 하나로 묶이고, 호출 뒤의 `;`이 `while (0)` 뒤에 붙어 문장이 끝납니다. `printf` 두 개만 나란히 두면 `if`에 첫 번째만 묶여서 `else`가 짝 잃은 `else`가 되어 빌드 오류가 납니다. 중괄호 `{ }`로만 감싸도 `{ ... };`의 `;` 때문에 같은 오류가 납니다.

</details>

#### 21. 줄 번호 로그

아래 코드의 3번 줄 `LOG` 매크로를 완성하세요. `LOG("문장")`은 `줄번호: 문장`을 출력합니다. 3번 줄은 한 줄로 완성하고, 나머지 줄은 그대로 둡니다.

```c
#include <stdio.h>

#define LOG(msg) /* 이 부분을 완성하세요 */

int main(void)
{
    int gold = 50;

    LOG("상점 입장");
    if (gold < 100)
    {
        LOG("골드 부족");
    }
    LOG("상점 퇴장");
    return 0;
}
```

입력: 없음

출력 예:

```text
9: 상점 입장
12: 골드 부족
14: 상점 퇴장
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define LOG(msg) printf("%d: %s\n", __LINE__, msg)

int main(void)
{
    int gold = 50;

    LOG("상점 입장");
    if (gold < 100)
    {
        LOG("골드 부족");
    }
    LOG("상점 퇴장");
    return 0;
}
```

`__LINE__`은 매크로를 정의한 3번 줄이 아니라 `LOG`를 호출한 줄의 번호로 바뀝니다. 세 호출은 9번, 12번, 14번 줄에 있습니다.

</details>

#### 22. 매크로로 크기를 정한 맵

`#define`으로 `ROWS` 3, `COLS` 5, 플레이어 위치 `PLAYER_ROW` 1, `PLAYER_COL` 3을 정하세요. `char` 2차원 배열 맵을 `.`로 채우고 플레이어 칸에 `P`를 넣은 뒤 출력합니다. 매크로 값만 바꾸면 맵 크기와 플레이어 위치가 바뀌어야 합니다.

입력: 없음

출력 예:

```text
.....
...P.
.....
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define ROWS 3
#define COLS 5
#define PLAYER_ROW 1
#define PLAYER_COL 3

int main(void)
{
    char map[ROWS][COLS];
    int r;
    int c;

    for (r = 0; r < ROWS; r++)
    {
        for (c = 0; c < COLS; c++)
        {
            map[r][c] = '.';
        }
    }
    map[PLAYER_ROW][PLAYER_COL] = 'P';

    for (r = 0; r < ROWS; r++)
    {
        for (c = 0; c < COLS; c++)
        {
            printf("%c", map[r][c]);
        }
        printf("\n");
    }
    return 0;
}
```

2차원 배열의 크기도 빌드할 때 정해진 숫자여야 하므로 매크로를 씁니다. 행 1, 열 3은 둘째 줄의 넷째 칸입니다.

</details>

### 어려움

#### 23. 배열 길이와 범위 검사 매크로

아래 두 매크로를 만드세요.

- `ARRAY_LEN(a)`: 배열 `a`의 칸 수. `sizeof`로 구합니다.
- `IN_RANGE(x, lo, hi)`: `x`가 `lo` 이상 `hi` 이하이면 1, 아니면 0.

아이템 이름 배열 `const char *items[] = { "검", "방패", "포션", "활" };`을 만들고, 번호 하나를 입력받으세요. 먼저 아이템 수를 출력하고, 번호가 0부터 (아이템 수 - 1) 사이이면 `번호번: 이름`, 아니면 `잘못된 번호`를 출력합니다. 아이템 수는 숫자 4를 직접 적지 말고 `ARRAY_LEN`으로 구합니다.

입력 예 1:

```text
2
```

출력 예 1:

```text
아이템 수: 4
2번: 포션
```

입력 예 2:

```text
7
```

출력 예 2:

```text
아이템 수: 4
잘못된 번호
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

#define ARRAY_LEN(a) (sizeof(a) / sizeof((a)[0]))
#define IN_RANGE(x, lo, hi) ((x) >= (lo) && (x) <= (hi))

int main(void)
{
    const char *items[] = { "검", "방패", "포션", "활" };
    int count = (int)ARRAY_LEN(items);
    int index = 0;

    scanf("%d", &index);
    printf("아이템 수: %d\n", count);
    if (IN_RANGE(index, 0, count - 1))
    {
        printf("%d번: %s\n", index, items[index]);
    }
    else
    {
        printf("잘못된 번호\n");
    }
    return 0;
}
```

`items`는 포인터 4개짜리 배열이라 `sizeof(items)`는 8 × 4 = 32, `sizeof(items[0])`은 8이므로 `ARRAY_LEN(items)`는 4입니다. `sizeof`의 결과는 `int`가 아닌 자료형이므로 `(int)`로 바꿔 `int` 변수에 담았습니다.

`ARRAY_LEN`을 함수로 만들 수는 없습니다. Chapter 14에서 본 것처럼 배열을 함수에 넘기면 첫 칸의 주소만 넘어가서, 함수 안의 `sizeof`는 포인터 크기 8을 돌려줍니다. 매크로는 `main` 안의 `items` 자리에 글자로 바뀌어 들어가므로 배열 전체의 크기를 구할 수 있습니다.

`IN_RANGE(index, 0, count - 1)`은 `((index) >= (0) && (index) <= (count - 1))`이 됩니다. 인자에 `count - 1` 같은 식이 들어와도 계산 순서가 틀어지지 않도록 매개변수마다 괄호를 둡니다.

</details>

#### 24. 버전별 메뉴

`#define VERSION 3`을 정하고, 조건부 컴파일로 버전에 따라 메뉴 항목을 켜고 끄세요.

- 항상: `모험`, 그리고 맨 아래 `0. 종료`
- `VERSION`이 2 이상이면 `상점`
- `VERSION`이 3 이상이면 `대장간`
- `DEBUG_MODE`가 정의되어 있으면 `디버그`

번호는 1부터 차례로 붙이되, 꺼진 항목이 있어도 번호가 빠지지 않게 변수로 셉니다. 아래 출력 예는 `VERSION`이 3이고 `DEBUG_MODE`가 정의되어 있지 않을 때입니다. `VERSION`을 1로 바꾸면 `1. 모험`과 `0. 종료`만, `#define DEBUG_MODE`를 추가하면 `4. 디버그`가 더 나와야 합니다.

입력: 없음

출력 예:

```text
=== 메뉴 (버전 3) ===
1. 모험
2. 상점
3. 대장간
0. 종료
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define VERSION 3

int main(void)
{
    int number = 1;

    printf("=== 메뉴 (버전 %d) ===\n", VERSION);
    printf("%d. 모험\n", number++);
#if VERSION >= 2
    printf("%d. 상점\n", number++);
#endif
#if VERSION >= 3
    printf("%d. 대장간\n", number++);
#endif
#ifdef DEBUG_MODE
    printf("%d. 디버그\n", number++);
#endif
    printf("0. 종료\n");
    return 0;
}
```

`number++`는 지금 값을 출력에 쓴 뒤 1을 늘리므로, 남아 있는 항목에만 차례로 번호가 붙습니다. `VERSION`이 3이면 두 `#if`가 모두 참이라 상점과 대장간이 남고, `DEBUG_MODE`는 정의되어 있지 않아 디버그 줄이 지워집니다. 지워진 줄은 실행 파일에 들어 있지 않으므로 `number++`도 실행되지 않습니다.

</details>

#### 25. 간단한 검사 도구

식 하나를 받아서, 식이 참이면 `[통과] 식`, 거짓이면 `[실패] 식`을 출력하고 통과와 실패 횟수를 세는 매크로 `CHECK(expr)`를 만드세요. 횟수는 전역 변수 `pass_count`, `fail_count`에 셉니다. `CHECK`는 여러 문장으로 바뀌므로 `do { ... } while (0)`으로 감쌉니다. 아래 `main`을 그대로 쓰고, 필요한 매크로 `SQUARE`, `SQUARE_BAD`와 전역 변수를 `main` 위에 만드세요. `SQUARE`는 괄호를 제대로 두른 제곱 매크로, `SQUARE_BAD(x)`는 `x * x`입니다.

```c
int main(void)
{
    int hp = 100;
    int damage = 30;

    CHECK(hp - damage == 70);
    CHECK(SQUARE(2 + 3) == 25);
    CHECK(SQUARE_BAD(2 + 3) == 25);
    CHECK(hp / 3 == 33);
    CHECK(damage * 2 > hp);
    printf("통과 %d개, 실패 %d개\n", pass_count, fail_count);
    return 0;
}
```

입력: 없음

출력 예:

```text
[통과] hp - damage == 70
[통과] SQUARE(2 + 3) == 25
[실패] SQUARE_BAD(2 + 3) == 25
[통과] hp / 3 == 33
[실패] damage * 2 > hp
통과 3개, 실패 2개
```

<details><summary>정답</summary>

```c
#include <stdio.h>

#define SQUARE(x) ((x) * (x))
#define SQUARE_BAD(x) x * x

#define CHECK(expr)                             \
    do                                          \
    {                                           \
        if (expr)                               \
        {                                       \
            pass_count++;                       \
            printf("[통과] %s\n", #expr);       \
        }                                       \
        else                                    \
        {                                       \
            fail_count++;                       \
            printf("[실패] %s\n", #expr);       \
        }                                       \
    } while (0)

int pass_count = 0;
int fail_count = 0;

int main(void)
{
    int hp = 100;
    int damage = 30;

    CHECK(hp - damage == 70);
    CHECK(SQUARE(2 + 3) == 25);
    CHECK(SQUARE_BAD(2 + 3) == 25);
    CHECK(hp / 3 == 33);
    CHECK(damage * 2 > hp);
    printf("통과 %d개, 실패 %d개\n", pass_count, fail_count);
    return 0;
}
```

같은 인자 `expr`가 `if (expr)`에서는 계산할 식으로, `#expr`에서는 문자열로 쓰입니다. `#expr`는 인자를 매크로로 바꾸기 전의 글자 그대로 문자열로 만들기 때문에 `SQUARE(2 + 3)`이 바뀌지 않고 출력됩니다. 반면 `if (expr)` 쪽은 `SQUARE_BAD(2 + 3)`이 `2 + 3 * 2 + 3`으로 바뀌어 11이 되므로 25와 달라 실패합니다.

나머지 식도 계산해 보면 `100 - 30 == 70`은 참, `((2 + 3) * (2 + 3)) == 25`는 참, `100 / 3`은 정수 나눗셈으로 33이라 참, `30 * 2 > 100`은 60 > 100이라 거짓입니다. 통과 3개, 실패 2개입니다.

매크로 안에서 `pass_count`, `fail_count`를 쓰지만, 매크로는 `main` 안에 글자로 바뀌어 들어간 뒤에 컴파일되므로 전역 변수 선언이 `#define`보다 아래에 있어도 `main`보다 위에만 있으면 됩니다.

</details>

---

[<< 이전 문서](./25-memory-dynamic-allocation.md) / [다음 문서 >>](./27-file-split-header-design.md)

[상위 문서로 돌아가기](./README.md)
