# Chapter 25 메모리 관리와 동적 할당

## 학습 목표

- 실행 중인 프로그램의 메모리가 코드, 데이터, 스택, 힙 영역으로 나뉘고, 각 영역에 무엇이 언제 만들어지고 언제 사라지는지 설명할 수 있다.
- 배열 크기를 실행 중에 정해야 할 때와 큰 배열이 필요할 때 스택만으로는 왜 부족한지 설명할 수 있다.
- `malloc`으로 힙 메모리를 받아 포인터로 쓰고, `NULL` 검사를 한 뒤 `free`로 돌려줄 수 있다.
- `calloc`과 `malloc`의 차이를 출력으로 확인하고, `realloc`으로 크기를 바꿀 때 임시 포인터를 쓰는 이유를 설명할 수 있다.
- 입력받은 개수만큼 동적 배열과 동적 구조체 배열을 만들고, 힙 메모리를 돌려주는 함수를 만들 수 있다.
- 메모리 누수, 해제 후 사용, 이중 해제, 범위 밖 쓰기가 무엇인지 알고, Visual Studio로 누수를 찾고 피할 수 있다.

## 본문

### 25-1 프로그램이 쓰는 메모리 영역

프로그램을 실행하면 운영체제가 그 프로그램이 쓸 메모리를 내어 줍니다. 이 메모리는 쓰임새에 따라 네 영역으로 나누어 생각합니다.

| 영역 | 들어 있는 것 | 만들어지는 때 | 사라지는 때 | 크기 |
|---|---|---|---|---|
| **코드 영역** | `main`과 직접 만든 함수들의 기계어 명령 | 프로그램 시작 | 프로그램 끝 | 빌드할 때 정해짐 |
| **데이터 영역** | 전역 변수, `static` 지역 변수 | 프로그램 시작 | 프로그램 끝 | 빌드할 때 정해짐 |
| **스택** | 지역 변수, 매개변수 | 함수가 호출될 때 | 함수가 끝날 때 | 작음(Visual Studio 기본 1MB) |
| **힙** | 프로그램이 실행 중에 요청한 메모리 | 요청할 때 | 돌려줄 때 | 컴퓨터 메모리가 허락하는 만큼 |

그림으로 그리면 다음과 같습니다. 실제로 각 영역이 어느 주소에 놓이는지는 운영체제가 정하므로, 그림은 영역의 종류만 나타냅니다.

```text
+----------------+
|     스택       |  <- 지역 변수, 매개변수 (함수 호출마다 쌓이고, 끝나면 치워짐)
+----------------+
|       |        |
|   (빈 공간)    |
|       |        |
+----------------+
|      힙        |  <- 실행 중에 요청한 메모리 (요청하면 생기고, 돌려주면 사라짐)
+----------------+
|     데이터     |  <- 전역 변수, static 변수 (프로그램 내내 남아 있음)
+----------------+
|      코드      |  <- main과 직접 만든 함수들의 기계어 명령
+----------------+
```

이 가운데 데이터 영역과 스택은 Chapter 10에서 이미 만났습니다.

- **데이터 영역**: 전역 변수와 `static` 지역 변수는 프로그램이 시작될 때 만들어지고 끝날 때까지 남아 있었습니다. 두 변수가 사는 곳이 데이터 영역입니다. 값을 넣지 않아도 0으로 시작하는 것도 이 영역의 특징입니다.
- **스택**: 지역 변수는 함수가 호출될 때 만들어지고 함수가 끝나면 사라졌습니다. 재귀 함수에서 호출마다 `n`의 칸이 위로 쌓였다가 위에서부터 치워지는 그림을 그렸는데, 그 공간이 스택입니다.
- **코드 영역**: 빌드할 때 기계어로 번역된 함수들이 실행 중에 놓이는 곳입니다. 프로그램은 이 영역의 명령을 차례로 읽으며 실행됩니다.
- **힙**: 아직 써 본 적이 없는 영역입니다. 프로그램이 실행 중에 "메모리를 이만큼 주세요"라고 요청하면 힙에서 그만큼을 떼어 줍니다.

전역 변수, `static` 지역 변수, 지역 변수의 주소를 출력하면 서로 다른 영역에 있다는 것이 숫자로 보입니다.

```c
#include <stdio.h>

int g_count = 10;

void show(void)
{
    static int s_count = 20;
    int local = 30;

    printf("전역 변수 g_count  : %p\n", &g_count);
    printf("static 변수 s_count: %p\n", &s_count);
    printf("지역 변수 local    : %p\n", &local);
}

int main(void)
{
    show();
    return 0;
}
```

**실행 결과(한 예)**

```text
전역 변수 g_count  : 00007FF6C2A1D000
static 변수 s_count: 00007FF6C2A1D004
지역 변수 local    : 000000D3F8EFF6F4
```

- 주소는 실행할 때마다 달라질 수 있으므로 숫자 자체를 기대하지 말고 모양을 봅니다.
- `g_count`와 `s_count`는 앞자리가 같은 가까운 주소입니다. 둘 다 데이터 영역에 있기 때문입니다.
- `local`은 앞자리가 전혀 다른 주소입니다. 지역 변수는 스택에 있기 때문입니다.

이 가운데 스택은 쓰기 편하지만 두 가지 한계가 있습니다. 크기가 작고, 함수가 끝나면 그 안의 지역 변수가 모두 사라집니다. 힙은 이 두 한계를 해결하는 영역입니다.

### 25-2 스택만으로 부족한 경우

#### 배열 크기를 실행 중에 정할 수 없다

학생 수를 먼저 입력받고, 그 수만큼 점수를 담을 배열을 만들고 싶다고 합시다. 다음처럼 쓰고 싶어집니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    scanf("%d", &n);

    int scores[n];
    scores[0] = 100;
    printf("%d\n", scores[0]);
    return 0;
}
```

이 코드는 Visual Studio에서 빌드되지 않습니다. `int scores[n];` 줄에 오류 C2057이 나옵니다. "배열 크기 자리에는 상수 식이 필요하다"는 뜻입니다. 같은 줄에 C2466, C2133 오류가 함께 보이기도 하는데, 모두 "배열 크기를 빌드할 때 알 수 없다"는 같은 원인입니다.

지역 배열은 스택에 만들어지고, 함수 하나가 스택에서 차지할 크기는 빌드할 때 정해집니다. 그래서 배열 크기 자리에는 `5`, `100`처럼 빌드할 때 값을 아는 상수만 쓸 수 있습니다. `n`은 실행해서 입력을 받아야 값이 정해지므로 쓸 수 없습니다.

`int scores[1000];`처럼 넉넉하게 잡는 방법도 있지만, 학생이 3명이면 997칸을 낭비하고 1001명이면 모자랍니다.

#### 큰 배열은 스택에 들어가지 않는다

스택의 크기는 Visual Studio 기본 설정에서 1MB입니다. `int` 100만 개짜리 배열은 4,000,000바이트, 곧 약 4MB이므로 스택에 들어가지 않습니다.

```c
#include <stdio.h>

int main(void)
{
    int big[1000000];

    big[0] = 1;
    printf("%d\n", big[0]);
    return 0;
}
```

이 코드는 빌드는 되지만, 실행하면 아무것도 출력하지 못하고 바로 끝납니다. Ctrl+F5로 실행하면 콘솔 창 마지막 줄의 종료 코드가 0이 아니라 `-1073741571`로 표시됩니다. F5(디버그 → 디버깅 시작)로 실행하면 Visual Studio가 `Stack overflow` 예외 창을 띄웁니다. Chapter 10에서 종료 조건 없는 재귀가 일으킨 **스택 오버플로**와 같은 현상입니다. 이번에는 호출이 쌓여서가 아니라 배열 하나가 스택보다 커서 넘쳤습니다.

#### 함수가 끝나면 지역 변수가 사라진다

Chapter 14에서 함수가 지역 변수의 주소를 돌려주면 안 된다고 했습니다. 함수가 끝나는 순간 그 지역 변수의 칸은 스택에서 치워지기 때문입니다. 그래서 "함수 안에서 배열을 만들어 채운 뒤 호출한 쪽에 넘겨주는" 일은 지역 배열로는 할 수 없습니다.

세 문제를 정리하면 다음과 같습니다.

| 하고 싶은 일 | 스택(지역 변수) | 힙 |
|---|---|---|
| 실행 중에 입력받은 크기로 만들기 | 불가능(크기는 빌드할 때 정해짐) | 가능 |
| 수 MB 이상 큰 메모리 | 불가능(기본 1MB) | 가능 |
| 함수가 끝난 뒤에도 남기기 | 불가능(함수가 끝나면 사라짐) | 가능(돌려줄 때까지 남음) |
| 만들고 치우는 일 | 자동 | 프로그래머가 직접 |

실행 중에 필요한 만큼 힙에서 메모리를 받아 쓰는 것을 **동적 할당**이라고 합니다. "동적"은 "실행 중에 정해진다"는 뜻입니다. 반대로 빌드할 때 크기가 정해지는 지역 변수와 전역 변수는 **정적**으로 정해진다고 말합니다. 표의 마지막 줄처럼, 동적 할당의 대가는 받은 메모리를 프로그래머가 직접 돌려주어야 한다는 점입니다.

### 25-3 `malloc`으로 메모리 받기

힙에서 메모리를 받는 가장 기본 함수는 **`malloc`**입니다. memory allocation(메모리 할당)을 줄인 이름입니다. `malloc`을 쓰려면 파일 맨 위에 다음 줄을 적습니다.

```c
#include <stdlib.h>
```

Chapter 19에서 `qsort`를 쓸 때 적었던 그 줄입니다. `stdlib.h`에는 `qsort`뿐 아니라 `malloc`, `free` 같은 메모리 함수도 들어 있습니다. 자세한 뜻은 Chapter 26에서 다룹니다.

`malloc`의 원형은 다음과 같습니다.

```c
void *malloc(size_t size);
```

| 부분 | 뜻 |
|---|---|
| `size_t size` | 받고 싶은 메모리의 **바이트 수** |
| `void *` | 받은 메모리의 시작 주소를 돌려줌 |

- **`size_t`**는 `sizeof`의 결과와 같은 자료형으로, 크기를 나타내는 0 이상의 정수형입니다. Visual Studio 64비트에서는 8바이트이고, `printf`로 출력할 때는 `sizeof`처럼 `%zu`를 씁니다.
- 반환형이 `void *`인 이유는 `malloc`이 받은 메모리에 무엇을 담을지 모르기 때문입니다. Chapter 19에서 본 것처럼 `void *`는 자료형이 정해지지 않은 주소입니다. `.c` 파일에서는 `void *`를 `int *` 같은 포인터 변수에 그대로 대입할 수 있습니다.

정수 하나를 담을 메모리를 힙에서 받아 써 봅니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int *p = malloc(sizeof(int));

    *p = 42;
    printf("*p = %d\n", *p);

    free(p);
    return 0;
}
```

**실행 결과**

```text
*p = 42
```

한 줄씩 보면 다음과 같습니다.

1. `malloc(sizeof(int))`: `int` 하나 크기인 4바이트를 힙에 달라고 요청합니다. `malloc`은 받은 4바이트의 시작 주소를 돌려줍니다.
2. `int *p = ...`: 그 주소를 `int` 포인터 `p`에 담습니다. 이제 `p`는 힙의 4바이트를 가리킵니다.
3. `*p = 42;`: Chapter 12에서 배운 대로 `*p`는 `p`가 가리키는 칸입니다. 힙의 칸에 42를 넣습니다.
4. `free(p);`: 다 쓴 메모리를 힙에 돌려줍니다. `free`는 25-5에서 자세히 다룹니다.

메모리를 그리면 다음과 같습니다.

```text
       스택                                   힙
+---+------------------+            +----------------+
| p | 힙 칸의 주소  ---+----------> |       42       |  int 4바이트, 이름 없음
+---+------------------+            +----------------+
  포인터 변수, 8바이트
```

여기서 꼭 알아야 할 점이 두 가지 있습니다.

- 힙의 칸에는 **이름이 없습니다**. `int score;`처럼 이름 붙은 변수가 아니므로, 그 칸에 닿는 방법은 `p`에 든 주소뿐입니다.
- `p` 자신은 `main`의 지역 변수이므로 스택에 있습니다. 스택에 있는 포인터가 힙에 있는 칸을 가리키는 모양입니다.

`p` 자신의 주소와 `p`에 담긴 주소를 함께 출력하면 이 그림이 숫자로 보입니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int local = 1;
    int *p = malloc(sizeof(int));

    printf("local의 주소     : %p\n", &local);
    printf("p 변수의 주소    : %p\n", &p);
    printf("p에 담긴 주소    : %p\n", p);

    free(p);
    return 0;
}
```

**실행 결과(한 예)**

```text
local의 주소     : 0000008A3E6FF7A4
p 변수의 주소    : 0000008A3E6FF7C8
p에 담긴 주소    : 000001D2F4A35F20
```

- `&local`과 `&p`는 앞자리가 같은 가까운 주소입니다. 둘 다 `main`의 지역 변수라서 스택에 있습니다.
- `p`에 담긴 주소는 앞자리가 다릅니다. `malloc`이 힙에서 떼어 준 칸의 주소이기 때문입니다.

`int`가 아닌 자료형도 같은 방법으로 받습니다. 요청하는 크기를 그 자료형의 `sizeof`로 바꾸고, 포인터의 자료형을 맞춥니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    double *speed = malloc(sizeof(double));

    *speed = 3.5;
    *speed = *speed * 2;
    printf("이동 속도: %.1f\n", *speed);
    printf("받은 크기: %zu바이트\n", sizeof(double));

    free(speed);
    return 0;
}
```

**실행 결과**

```text
이동 속도: 7.0
받은 크기: 8바이트
```

`malloc`에는 바이트 수를 넘기므로 `malloc(8)`이라고 적어도 같은 크기를 받습니다. 그래도 `sizeof(double)`로 적는 이유는 두 가지입니다. 읽는 사람이 "`double` 하나를 받는구나" 하고 바로 알 수 있고, 자료형의 크기를 외워서 틀릴 일이 없습니다.

다른 책이나 코드에서는 `int *p = (int *)malloc(sizeof(int));`처럼 앞에 `(int *)`를 붙인 모양도 자주 보입니다. `void *`를 `int *`로 바꾸는 형 변환입니다. `.c` 파일에서는 붙여도 되고 안 붙여도 됩니다. 파일 확장자가 `.cpp`이면 C++로 컴파일되어 형 변환이 꼭 필요합니다. 이 과정의 예제는 `main.c`이므로 붙이지 않습니다.

위의 예제들을 Visual Studio에 입력하면 `*p = 42;` 같은 줄 아래에 초록색 물결선이 보이고, 마우스를 올리면 경고 C6011이 나옵니다. "`p`가 `NULL`일 수도 있는데 그대로 역참조한다"는 뜻입니다. `malloc`은 메모리를 주지 못할 때가 있고, 그때 `p`에는 `NULL`이 들어 있기 때문입니다.

### 25-4 할당 실패와 `NULL` 검사

`malloc`은 언제나 성공하지 않습니다. 컴퓨터에 남은 메모리보다 많이 요청하면 메모리를 줄 수 없고, 이때 `malloc`은 주소 대신 **`NULL`**을 돌려줍니다. Chapter 12에서 본 것처럼 `NULL`은 "아무것도 가리키지 않는다"는 표시입니다.

일부러 아주 큰 메모리를 요청해 실패를 만들어 봅니다. 4,000,000,000,000바이트는 약 4TB입니다. 보통의 PC에는 이만큼의 메모리가 없습니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    size_t huge = 4000000000000;
    int *p = malloc(huge);

    if (p == NULL)
    {
        printf("메모리를 받지 못했습니다.\n");
        return 1;
    }

    printf("메모리를 받았습니다.\n");
    free(p);
    return 0;
}
```

**실행 결과**

```text
메모리를 받지 못했습니다.
```

`malloc`이 `NULL`을 돌려주었으므로 `if` 안으로 들어가 안내 문구를 출력하고, `return 1;`로 `main`을 끝냈습니다. `main`이 0을 돌려주면 정상 종료라는 뜻이었고, 0이 아닌 값은 "문제가 생겨서 끝났다"는 뜻으로 씁니다.

만약 `if` 검사 없이 `*p = 42;`를 실행했다면 `NULL`이 가리키는 곳에 값을 쓰려다가 프로그램이 비정상 종료됩니다. Chapter 12에서 `NULL` 포인터를 역참조하면 안 된다고 한 바로 그 상황입니다. 경고 C6011은 이 위험을 미리 알려 주는 것입니다.

그래서 `malloc`을 호출한 다음에는 **항상** 결과가 `NULL`인지 확인합니다. 모양은 언제나 같습니다.

```text
p = malloc(크기);
if (p == NULL)
{
    실패했을 때 할 일 (안내 출력, return 1; 등)
}
p를 사용
free(p);
```

검사를 넣은 정수 하나 예제는 다음과 같습니다. 이 코드에는 경고 C6011이 나오지 않습니다. `if`를 지나 `*p`를 쓰는 줄에 도착했다면 `p`가 `NULL`이 아니라는 것을 Visual Studio도 알기 때문입니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int *p = malloc(sizeof(int));
    if (p == NULL)
    {
        printf("메모리 부족\n");
        return 1;
    }

    *p = 42;
    printf("*p = %d\n", *p);

    free(p);
    return 0;
}
```

**실행 결과**

```text
*p = 42
```

작은 메모리를 요청할 때는 실패하는 일이 드물지만, 실패했을 때 프로그램이 엉뚱한 곳에서 멈추는 것보다 이유를 알리고 끝나는 편이 훨씬 낫습니다. 이후의 예제는 모두 이 검사를 넣습니다.

### 25-5 `free`로 메모리 돌려주기

**`free`**는 `malloc`으로 받은 메모리를 힙에 돌려주는 함수입니다. 원형은 다음과 같습니다.

```c
void free(void *ptr);
```

`malloc`이 돌려준 주소를 그대로 넘기면, 그 주소에서 시작하는 블록 전체가 힙에 반납됩니다. 몇 바이트였는지는 넘기지 않아도 됩니다. 힙이 받은 블록의 크기를 기억하고 있기 때문입니다. 반납된 메모리는 나중에 다른 `malloc` 요청에 다시 쓰입니다.

지역 변수는 함수가 끝나면 저절로 치워지지만, 힙의 메모리는 `free`를 호출하기 전까지 절대 저절로 사라지지 않습니다. 그래서 `malloc` 한 번에는 반드시 `free` 한 번이 짝으로 있어야 합니다.

#### `free`한 뒤에도 포인터의 값은 그대로다

`free(p)`를 호출한 뒤 `p`에는 무엇이 남아 있을까요?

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

    *p = 7;
    printf("free 전 p: %p\n", p);

    free(p);
    printf("free 후 p: %p\n", p);

    p = NULL;
    printf("NULL 대입 후 p: %p\n", p);
    return 0;
}
```

**실행 결과(한 예)**

```text
free 전 p: 0000020B6C3E5F30
free 후 p: 0000020B6C3E5F30
NULL 대입 후 p: 0000000000000000
```

- `free` 전과 후의 주소가 같습니다. `free`는 힙에 메모리를 돌려줄 뿐, `p`의 값을 바꾸지 않습니다. Chapter 10의 값에 의한 전달 그대로입니다. `free(p)`에는 `p`에 든 주소 값이 복사되어 넘어가므로, `free`는 `main`의 `p`를 바꿀 수 없습니다.
- 그래서 `free` 뒤의 `p`는 이미 반납한, 더 이상 내 것이 아닌 메모리를 계속 가리킵니다. 이런 포인터를 **댕글링 포인터**(허공에 매달린 포인터)라고 합니다. 이 포인터로 읽거나 쓰는 것은 25-14에서 다룰 심각한 실수입니다.
- `p = NULL;`을 넣으면 `p`가 아무것도 가리키지 않는다는 것이 분명해집니다. `NULL`은 `%p`로 출력하면 0으로 나옵니다.

```text
free 전              free 후                 p = NULL 후
p ---> [ 7 ]         p ---> [ ??? ]          p = NULL
       (내 메모리)          (반납된 메모리)        (아무것도 가리키지 않음)
```

`free`한 포인터에 `NULL`을 넣어 두면 두 가지 좋은 점이 있습니다.

- `if (p != NULL)`로 "아직 쓸 수 있는 메모리인지" 확인할 수 있습니다.
- `free(NULL)`은 아무 일도 하지 않는 것으로 정해져 있습니다. 실수로 같은 포인터를 한 번 더 `free`해도 `p`가 `NULL`이면 문제가 생기지 않습니다.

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

    *p = 7;
    free(p);
    p = NULL;

    if (p == NULL)
    {
        printf("p는 이제 아무것도 가리키지 않습니다\n");
    }

    free(p);
    printf("free(NULL)은 아무 일도 하지 않습니다\n");
    return 0;
}
```

**실행 결과**

```text
p는 이제 아무것도 가리키지 않습니다
free(NULL)은 아무 일도 하지 않습니다
```

두 번째 `free(p)`는 `free(NULL)`이므로 아무 일도 일어나지 않고 다음 줄로 넘어갑니다.

#### 프로그램이 끝나면?

프로그램이 끝나면 운영체제가 그 프로그램이 쓰던 메모리를 힙까지 모두 회수합니다. 그렇다고 `free`를 생략해도 되는 것은 아닙니다. 게임처럼 몇 시간씩 실행되는 프로그램이 매 프레임 `malloc`만 하고 `free`를 하지 않으면, 쓰는 메모리가 끝없이 늘어나 결국 느려지거나 멈춥니다. "다 쓴 메모리는 바로 돌려준다"를 습관으로 만듭니다.

### 25-6 동적 배열

`malloc`에 `int` 하나가 아니라 여러 개의 크기를 요청하면, 그 크기만큼 이어진 메모리 블록을 받습니다. `int` 5개라면 `sizeof(int) * 5`, 곧 20바이트입니다.

```c
int *a = malloc(sizeof(int) * 5);
```

```text
 a
 |
 v
+------+------+------+------+------+
| a[0] | a[1] | a[2] | a[3] | a[4] |   힙에 이어진 20바이트
+------+------+------+------+------+
```

Chapter 13에서 `p[i]`는 `*(p + i)`와 같고, 포인터에 1을 더하면 자료형 크기만큼 주소가 움직인다고 했습니다. 그래서 이어진 블록의 시작 주소를 가진 `a`는 배열처럼 `a[0]`부터 `a[4]`까지 쓸 수 있습니다. 이렇게 힙에 만든 배열을 **동적 배열**이라고 합니다.

25-2에서 만들지 못했던 "입력받은 학생 수만큼의 점수 배열"을 동적 배열로 만듭니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n;
    int i;
    int sum = 0;
    int *scores;

    printf("학생 수: ");
    scanf("%d", &n);

    scores = malloc(sizeof(int) * n);
    if (scores == NULL)
    {
        printf("메모리 부족\n");
        return 1;
    }

    printf("점수 %d개: ", n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &scores[i]);
        sum = sum + scores[i];
    }

    printf("합계: %d\n", sum);
    printf("평균: %.2f\n", (double)sum / n);

    free(scores);
    return 0;
}
```

**실행 결과** (5와 점수 다섯 개를 입력한 경우)

```text
학생 수: 5
점수 5개: 80 92 75 64 99
합계: 410
평균: 82.00
```

- `n`을 입력받은 **다음에** `malloc`을 호출하므로, 실행할 때마다 필요한 만큼만 메모리를 받습니다. 3을 입력하면 12바이트, 1000을 입력하면 4000바이트를 받습니다.
- `scanf("%d", &scores[i])`는 Chapter 09에서 배열을 채우던 모양과 똑같습니다.
- 80 + 92 + 75 + 64 + 99 = 410이고, 410 / 5 = 82.00입니다.

#### 동적 배열의 길이는 직접 기억한다

Chapter 09에서는 `sizeof(a) / sizeof(a[0])`로 배열의 칸 수를 구했습니다. 동적 배열에는 이 방법이 통하지 않습니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int arr[5] = { 1, 2, 3, 4, 5 };
    int *p = malloc(sizeof(int) * 5);
    if (p == NULL)
    {
        return 1;
    }

    printf("sizeof(arr) = %zu\n", sizeof(arr));
    printf("sizeof(p)   = %zu\n", sizeof(p));

    free(p);
    return 0;
}
```

**실행 결과**

```text
sizeof(arr) = 20
sizeof(p)   = 8
```

`arr`는 배열이므로 `sizeof`가 배열 전체 크기 20을 알려 줍니다. `p`는 포인터 변수이므로 `sizeof(p)`는 포인터 하나의 크기인 8입니다. 20바이트를 가리키고 있어도 `p` 자신은 주소 하나를 담은 8바이트 변수일 뿐입니다. 그래서 동적 배열은 위의 `n`처럼 칸 수를 담은 변수를 따로 두고 함께 다닙니다. Chapter 14에서 배열을 함수에 넘길 때 길이를 따로 넘긴 것과 같은 이유입니다.

자주 하는 실수는 `malloc(n)`처럼 바이트 수 대신 칸 수를 넘기는 것입니다. `int` 5칸이 필요할 때 `malloc(5)`는 5바이트만 받으므로, `a[1]`부터는 받지 않은 메모리를 쓰게 됩니다. 크기는 언제나 `sizeof(자료형) * 칸 수`로 적습니다.

### 25-7 `calloc`: 0으로 채워서 받기

`malloc`이 준 메모리에는 아무 값도 넣어 주지 않습니다. 직접 확인해 봅니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int i;
    int *a = malloc(sizeof(int) * 3);
    int *b = calloc(3, sizeof(int));

    if (a == NULL || b == NULL)
    {
        free(a);
        free(b);
        return 1;
    }

    printf("malloc:");
    for (i = 0; i < 3; i++)
    {
        printf(" %d", a[i]);
    }
    printf("\n");

    printf("calloc:");
    for (i = 0; i < 3; i++)
    {
        printf(" %d", b[i]);
    }
    printf("\n");

    free(a);
    free(b);
    return 0;
}
```

**실행 결과** (디버그 빌드)

```text
malloc: -842150451 -842150451 -842150451
calloc: 0 0 0
```

- `malloc`으로 받은 칸에서는 `-842150451`이라는 의미 없는 값이 나왔습니다. Chapter 03의 쓰레기값과 같은 종류입니다. Visual Studio의 디버그 빌드는 `malloc`으로 내준 메모리를 모든 바이트가 16진수 `CD`인 무늬로 채워 둡니다. `int` 4바이트가 `0xCDCDCDCD`이면, Chapter 04의 2의 보수로 읽어 `-842150451`이 됩니다. 디버그 빌드에서 이 숫자가 보이면 "`malloc`으로 받고 값을 넣지 않은 칸을 읽었다"는 신호입니다. 릴리스 빌드에서는 그때그때 다른 값이 나옵니다.
- **`calloc`**으로 받은 칸은 모두 0입니다. `calloc`은 메모리를 받으면서 모든 바이트를 0으로 채워 줍니다.

`calloc`의 원형과 `malloc`과의 차이는 다음과 같습니다.

```c
void *calloc(size_t count, size_t size);
```

| | `malloc` | `calloc` |
|---|---|---|
| 넘기는 값 | 전체 바이트 수 하나 | 칸 수, 한 칸의 크기 두 개 |
| `int` 3칸 받기 | `malloc(sizeof(int) * 3)` | `calloc(3, sizeof(int))` |
| 받은 메모리의 값 | 정해지지 않음(쓰레기값) | 모두 0 |
| 실패하면 | `NULL` | `NULL` |
| 돌려줄 때 | `free` | `free` |

`calloc`은 개수를 세는 배열처럼 0부터 시작해야 하는 경우에 편합니다. `malloc`을 쓰면 반복문으로 0을 채우는 과정이 한 번 더 필요합니다. 예를 들어 주사위 눈이 나온 횟수를 셀 때는 `calloc(7, sizeof(int))`로 받아 `count[1]`부터 `count[6]`까지 쓰면, 처음부터 모두 0이므로 바로 `count[눈]++`를 할 수 있습니다.

위 코드의 `if (a == NULL || b == NULL)` 부분도 보아 둡니다. 둘 중 하나만 실패했을 수도 있으므로, 실패했을 때 둘 다 `free`합니다. 실패한 쪽은 `NULL`이고 `free(NULL)`은 아무 일도 하지 않으므로 안전합니다.

### 25-8 `realloc`: 크기 바꾸기

이미 받은 블록의 크기를 늘리거나 줄일 때는 **`realloc`**을 씁니다.

```c
void *realloc(void *ptr, size_t new_size);
```

`ptr`에는 지금 가진 블록의 주소를, `new_size`에는 원하는 새 크기를 바이트로 넘깁니다. `realloc`은 새 크기의 블록 주소를 돌려줍니다. 원래 블록에 들어 있던 값은 새 블록으로 그대로 옮겨집니다.

블록을 늘릴 때 `realloc` 안에서는 두 가지 중 하나가 일어납니다.

```text
[경우 1] 바로 뒤가 비어 있으면 그 자리에서 늘림 (주소 그대로)

   전: items --> [10][20][30]
   후: items --> [10][20][30][ ? ][ ? ]

[경우 2] 뒤가 비어 있지 않으면 새 자리로 옮김 (주소가 바뀜)

   전: items --> [10][20][30][다른 블록...]
   후: 새 주소 --> [10][20][30][ ? ][ ? ]
       옛 블록은 realloc이 알아서 free함
```

어느 경우가 될지는 미리 알 수 없습니다. 그래서 `realloc`이 돌려준 주소를 받아서 그 뒤로는 그 주소만 씁니다. 늘어난 칸 `[ ? ]`에는 아직 값이 없으므로 직접 넣어야 합니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int i;
    int *temp;
    int *items = malloc(sizeof(int) * 3);
    if (items == NULL)
    {
        return 1;
    }

    items[0] = 10;
    items[1] = 20;
    items[2] = 30;

    temp = realloc(items, sizeof(int) * 5);
    if (temp == NULL)
    {
        free(items);
        return 1;
    }
    items = temp;

    items[3] = 40;
    items[4] = 50;

    for (i = 0; i < 5; i++)
    {
        printf("%d ", items[i]);
    }
    printf("\n");

    free(items);
    return 0;
}
```

**실행 결과**

```text
10 20 30 40 50
```

앞의 세 값 10, 20, 30은 `realloc` 뒤에도 그대로 남아 있고, 늘어난 두 칸에 40과 50을 넣었습니다. 마지막에는 `realloc`이 돌려준 주소를 담은 `items`를 `free`합니다. 옛 블록은 이미 `realloc`이 처리했으므로 따로 `free`하지 않습니다.

#### 왜 `temp`에 먼저 받는가

`realloc`도 실패할 수 있고, 실패하면 `NULL`을 돌려줍니다. 이때 **원래 블록은 그대로 남아 있습니다**. 만약 다음처럼 바로 `items`에 받으면 어떻게 될까요?

```c
items = realloc(items, sizeof(int) * 5);
```

```text
실패하면:
   items = NULL                     원래 블록 [10][20][30]
   (아무것도 가리키지 않음)          (아직 힙에 있지만 주소를 아는 변수가 없음)
```

`items`에 `NULL`이 들어가면서 원래 블록의 주소를 잃어버립니다. 원래 블록은 힙에 그대로 남아 있는데, 그 주소를 아는 변수가 하나도 없으므로 다시는 쓸 수도 `free`할 수도 없습니다. 이런 상태를 **메모리 누수**라고 합니다(25-13). 그래서 `realloc`의 결과는 `temp` 같은 임시 포인터에 먼저 받고, `NULL`이 아닐 때만 원래 포인터에 옮깁니다. 실패했다면 원래 포인터가 아직 블록을 가리키고 있으므로 `free(items)`로 정리할 수 있습니다.

#### 줄이기

새 크기를 원래보다 작게 넘기면 블록이 줄어듭니다. 앞쪽 값은 남고, 잘린 뒤쪽 칸은 더 이상 쓰면 안 됩니다.

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int i;
    int *temp;
    int *hp = malloc(sizeof(int) * 4);
    if (hp == NULL)
    {
        return 1;
    }

    for (i = 0; i < 4; i++)
    {
        hp[i] = (i + 1) * 100;
    }

    temp = realloc(hp, sizeof(int) * 2);
    if (temp == NULL)
    {
        free(hp);
        return 1;
    }
    hp = temp;

    for (i = 0; i < 2; i++)
    {
        printf("%d ", hp[i]);
    }
    printf("\n");

    free(hp);
    return 0;
}
```

**실행 결과**

```text
100 200
```

처음 4칸에는 100, 200, 300, 400이 들어 있었습니다. 2칸으로 줄인 뒤에는 앞의 100과 200만 남고, 이제 쓸 수 있는 칸은 `hp[0]`과 `hp[1]`뿐입니다.

### 25-9 `realloc`으로 필요할 때마다 늘리기

입력이 몇 개 올지 모를 때는 처음에 조금만 받고, 칸이 다 차면 `realloc`으로 늘립니다. 늘릴 때마다 한 칸씩 늘리면 `realloc`을 너무 자주 호출하므로, 보통 **두 배씩** 늘립니다. 지금 받아 둔 칸 수를 **용량**(capacity), 실제로 값이 든 칸 수를 **개수**(count)라고 따로 기억합니다.

아래 프로그램은 0을 입력할 때까지 정수를 받아 모두 저장합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int capacity = 2;
    int count = 0;
    int value;
    int i;
    int *nums = malloc(sizeof(int) * capacity);
    if (nums == NULL)
    {
        return 1;
    }

    while (1)
    {
        scanf("%d", &value);
        if (value == 0)
        {
            break;
        }

        if (count == capacity)
        {
            int *temp = realloc(nums, sizeof(int) * capacity * 2);
            if (temp == NULL)
            {
                free(nums);
                return 1;
            }
            nums = temp;
            capacity = capacity * 2;
            printf("칸을 %d개로 늘림\n", capacity);
        }

        nums[count] = value;
        count++;
    }

    printf("입력한 수 %d개:", count);
    for (i = 0; i < count; i++)
    {
        printf(" %d", nums[i]);
    }
    printf("\n");

    free(nums);
    return 0;
}
```

**실행 결과** (`5 8 2 9 4 0`을 한 줄에 입력한 경우)

```text
5 8 2 9 4 0
칸을 4개로 늘림
칸을 8개로 늘림
입력한 수 5개: 5 8 2 9 4
```

값을 하나 받을 때마다 용량과 개수가 어떻게 바뀌는지 표로 따라가 봅니다.

| 입력 | 넣기 전 `count` | `capacity` | 일어난 일 | 넣은 뒤 `count` |
|---|---|---|---|---|
| 5 | 0 | 2 | `nums[0]`에 넣음 | 1 |
| 8 | 1 | 2 | `nums[1]`에 넣음 | 2 |
| 2 | 2 | 2 → 4 | 꽉 참, 4칸으로 늘린 뒤 `nums[2]`에 넣음 | 3 |
| 9 | 3 | 4 | `nums[3]`에 넣음 | 4 |
| 4 | 4 | 4 → 8 | 꽉 참, 8칸으로 늘린 뒤 `nums[4]`에 넣음 | 5 |
| 0 | 5 | 8 | 반복 끝 | 5 |

`count == capacity`는 "받아 둔 칸이 모두 찼다"는 뜻입니다. 이때만 `realloc`을 호출하고, 그 밖에는 이미 받아 둔 칸에 값을 넣기만 합니다. 마지막에 용량은 8칸이지만 값이 든 칸은 5개이므로, 출력할 때는 `count`까지만 돌립니다.

### 25-10 힙 메모리를 돌려주는 함수

Chapter 14에서 함수가 지역 변수의 주소를 돌려주면 안 된다고 했습니다. 지역 변수는 함수가 끝나면 사라지기 때문입니다. 힙의 메모리는 `free`하기 전까지 남아 있으므로, 함수 안에서 `malloc`으로 받은 주소는 돌려주어도 됩니다.

```c
#include <stdio.h>
#include <stdlib.h>

int *make_squares(int n)
{
    int i;
    int *arr = malloc(sizeof(int) * n);
    if (arr == NULL)
    {
        return NULL;
    }

    for (i = 0; i < n; i++)
    {
        arr[i] = (i + 1) * (i + 1);
    }
    return arr;
}

int main(void)
{
    int i;
    int *sq = make_squares(5);
    if (sq == NULL)
    {
        return 1;
    }

    for (i = 0; i < 5; i++)
    {
        printf("%d ", sq[i]);
    }
    printf("\n");

    free(sq);
    return 0;
}
```

**실행 결과**

```text
1 4 9 16 25
```

`make_squares`가 끝날 때 무엇이 사라지고 무엇이 남는지 그리면 다음과 같습니다.

```text
make_squares 실행 중                      make_squares가 끝난 뒤

스택                   힙                 스택                힙
+-----------------+                       +---------------+
| make_squares    |    +--+--+--+--+--+   | main          |   +--+--+--+--+--+
|  n = 5, i       |    |1 |4 |9 |16|25|   |  sq --------- +-->|1 |4 |9 |16|25|
|  arr -----------+--> +--+--+--+--+--+   +---------------+   +--+--+--+--+--+
+-----------------+                       (make_squares의 칸은 치워짐)
| main            |
|  sq (아직 없음) |
+-----------------+
```

함수가 끝나면 스택에 있던 `n`, `i`, `arr`는 모두 치워집니다. 하지만 힙의 다섯 칸은 그대로 남고, `return arr;`로 돌려준 주소가 `main`의 `sq`에 담깁니다. 그래서 `main`에서 `sq[0]`부터 `sq[4]`까지 읽을 수 있습니다.

이런 함수에는 지켜야 할 약속이 하나 생깁니다. **메모리를 받은 함수와 돌려주는 곳이 다릅니다.** `malloc`은 `make_squares` 안에서 했지만 `free`는 `main`이 해야 합니다. 함수 이름이나 주석으로 "돌려받은 주소는 호출한 쪽이 `free`한다"는 점을 분명히 해 둡니다. 함수 안에서 할당에 실패하면 `NULL`을 돌려주어, 호출한 쪽이 `NULL` 검사로 알 수 있게 합니다.

#### 문자열 복사본 만들기

Chapter 20의 `strlen`과 `strcpy`를 함께 쓰면, 문자열 길이에 딱 맞는 크기로 복사본을 힙에 만들 수 있습니다. 필요한 크기는 글자 수에 널 문자 `'\0'` 한 칸을 더한 `strlen(src) + 1`바이트입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

char *copy_string(const char *src)
{
    char *copy = malloc(strlen(src) + 1);
    if (copy == NULL)
    {
        return NULL;
    }
    strcpy(copy, src);
    return copy;
}

int main(void)
{
    char name[] = "Dragon";
    char *copy = copy_string(name);
    if (copy == NULL)
    {
        return 1;
    }

    copy[0] = 'd';
    printf("원본  : %s\n", name);
    printf("복사본: %s\n", copy);
    printf("복사본에 받은 크기: %zu바이트\n", strlen(copy) + 1);

    free(copy);
    return 0;
}
```

**실행 결과**

```text
원본  : Dragon
복사본: dragon
복사본에 받은 크기: 7바이트
```

```text
name (스택)  : [D][r][a][g][o][n][\0]
copy (힙)    : [d][r][a][g][o][n][\0]   <- strlen("Dragon") + 1 = 7바이트
```

- `"Dragon"`은 6글자이므로 `malloc(7)`로 7바이트를 받고, `strcpy`로 `'\0'`까지 복사했습니다. `char`는 1바이트이므로 `sizeof(char) * 7`과 같습니다.
- 복사본의 첫 글자를 `'d'`로 바꿔도 원본은 `Dragon` 그대로입니다. 두 문자열은 서로 다른 메모리에 있기 때문입니다.
- `+ 1`을 빠뜨리면 `'\0'`이 들어갈 칸이 없어서 받은 메모리 바로 뒤를 침범합니다. 문자열을 담을 메모리는 언제나 `strlen + 1`입니다.

### 25-11 구조체 동적 할당

Chapter 21과 22에서 만든 구조체도 `malloc`으로 받을 수 있습니다. 크기는 `sizeof(구조체 자료형)`으로 적습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct
{
    char name[20];
    int hp;
    int attack;
} Monster;

int main(void)
{
    Monster *m = malloc(sizeof(Monster));
    if (m == NULL)
    {
        return 1;
    }

    strcpy(m->name, "Slime");
    m->hp = 30;
    m->attack = 5;

    printf("sizeof(Monster) = %zu\n", sizeof(Monster));
    printf("%s: HP %d, 공격력 %d\n", m->name, m->hp, m->attack);

    m->hp = m->hp - 12;
    printf("공격받은 뒤 HP: %d\n", m->hp);

    free(m);
    return 0;
}
```

**실행 결과**

```text
sizeof(Monster) = 28
Slime: HP 30, 공격력 5
공격받은 뒤 HP: 18
```

- `Monster`는 `char` 20칸(20바이트)과 `int` 두 개(8바이트)로 28바이트입니다. `malloc(sizeof(Monster))`는 이 28바이트를 힙에서 받습니다.
- `m`은 구조체를 가리키는 포인터이므로, Chapter 21에서 배운 `->`로 멤버에 접근합니다. `m->hp`는 `(*m).hp`와 같습니다.

```text
스택              힙 (Monster 28바이트)
+---+             +--------------------+------+--------+
| m | ----------> | name: "Slime"      | hp   | attack |
+---+             | (20바이트)         | 30   | 5      |
                  +--------------------+------+--------+
```

#### 동적 구조체 배열

구조체 여러 개도 `sizeof(Monster) * n`으로 한 번에 받습니다. 받은 뒤에는 Chapter 21의 구조체 배열처럼 `list[i].멤버`로 씁니다. `list[i]`가 구조체 하나 자체이므로 `->`가 아니라 `.`을 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

typedef struct
{
    char name[20];
    int hp;
    int attack;
} Monster;

int main(void)
{
    int n;
    int i;
    int total_hp = 0;
    Monster *list;

    scanf("%d", &n);
    list = malloc(sizeof(Monster) * n);
    if (list == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%s %d %d", list[i].name, &list[i].hp, &list[i].attack);
    }

    for (i = 0; i < n; i++)
    {
        printf("%d. %s (HP %d, 공격력 %d)\n", i + 1, list[i].name, list[i].hp, list[i].attack);
        total_hp = total_hp + list[i].hp;
    }
    printf("전체 HP 합계: %d\n", total_hp);

    free(list);
    return 0;
}
```

**실행 결과** (아래 네 줄을 입력한 경우)

```text
3
Slime 30 5
Goblin 55 12
Orc 120 25
1. Slime (HP 30, 공격력 5)
2. Goblin (HP 55, 공격력 12)
3. Orc (HP 120, 공격력 25)
전체 HP 합계: 205
```

- `n`이 3이므로 28 × 3 = 84바이트를 한 번에 받았습니다. 구조체 세 개가 힙에 이어져 있습니다.
- `list[i].name`은 `char` 배열이므로 `scanf`에 `&` 없이 넘기고, `list[i].hp`는 `int`이므로 `&`를 붙입니다.
- 블록을 한 번에 받았으므로 `free(list);` 한 번으로 세 구조체를 모두 돌려줍니다.

### 25-12 안쪽에도 동적 할당이 있는 구조체

구조체의 멤버가 포인터이고, 그 포인터도 `malloc`으로 받은 메모리를 가리킬 때가 있습니다. 이름 길이가 사람마다 다르고 아이템 칸 수도 플레이어마다 다른 경우입니다.

```c
typedef struct
{
    char *name;
    int *items;
    int item_count;
} Player;
```

이런 구조체를 하나 만들려면 `malloc`이 세 번 필요합니다. 구조체 자체, 이름, 아이템 배열입니다.

```text
스택            힙
+---+           +---------------+
| p | --------> | name  --------+------> [H][e][r][o][\0]        (5바이트)
+---+           | items --------+------> [101][  0][205]         (int 3칸)
                | item_count: 3 |
                +---------------+
                 Player 구조체
```

돌려줄 때는 **안쪽부터** `free`합니다. 구조체를 먼저 `free`하면 `p->name`과 `p->items`도 함께 반납된 메모리가 되어 읽을 수 없으므로, 이름과 아이템 배열의 주소를 잃어버립니다. 만드는 일과 치우는 일을 함수 두 개로 묶어 두면 순서를 틀리지 않습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct
{
    char *name;
    int *items;
    int item_count;
} Player;

Player *create_player(const char *name, int item_count)
{
    Player *p = malloc(sizeof(Player));
    if (p == NULL)
    {
        return NULL;
    }

    p->name = malloc(strlen(name) + 1);
    p->items = calloc(item_count, sizeof(int));
    if (p->name == NULL || p->items == NULL)
    {
        free(p->name);
        free(p->items);
        free(p);
        return NULL;
    }

    strcpy(p->name, name);
    p->item_count = item_count;
    return p;
}

void destroy_player(Player *p)
{
    if (p == NULL)
    {
        return;
    }
    free(p->name);
    free(p->items);
    free(p);
}

int main(void)
{
    int i;
    Player *hero = create_player("Hero", 3);
    if (hero == NULL)
    {
        return 1;
    }

    hero->items[0] = 101;
    hero->items[2] = 205;

    printf("%s의 아이템:", hero->name);
    for (i = 0; i < hero->item_count; i++)
    {
        printf(" %d", hero->items[i]);
    }
    printf("\n");

    destroy_player(hero);
    hero = NULL;
    return 0;
}
```

**실행 결과**

```text
Hero의 아이템: 101 0 205
```

- `create_player`는 구조체, 이름, 아이템 배열을 차례로 받습니다. 아이템 배열은 `calloc`으로 받았으므로 값을 넣지 않은 `items[1]`은 0입니다.
- 이름이나 아이템 배열 중 하나라도 실패하면, 이미 받은 것을 모두 `free`하고 `NULL`을 돌려줍니다. 실패한 쪽은 `NULL`이므로 `free`해도 아무 일도 일어나지 않습니다.
- `destroy_player`는 `name`, `items`를 먼저 `free`한 뒤 마지막에 구조체 `p`를 `free`합니다. `malloc` 세 번에 `free` 세 번으로 짝이 맞습니다.

만드는 함수(`create_...`)와 치우는 함수(`destroy_...`)를 짝으로 만들어 두면, 쓰는 쪽은 안에 `malloc`이 몇 번 있었는지 몰라도 `destroy_player` 한 번으로 모두 정리할 수 있습니다.

### 25-13 메모리 누수

**메모리 누수**는 `malloc`으로 받은 메모리를 `free`하지 않아서, 프로그램이 끝날 때까지 아무도 쓰지 않는 메모리가 힙을 차지하고 있는 상태입니다. 누수가 한 번이면 티가 나지 않지만, 반복해서 일어나면 프로그램이 쓰는 메모리가 계속 불어납니다.

#### 원인 1: `free`를 잊음

반복해서 호출되는 함수 안에서 `malloc`만 하고 `free`를 하지 않으면, 호출할 때마다 누수가 쌓입니다.

```c
#include <stdio.h>
#include <stdlib.h>

size_t leaked_bytes = 0;

void calc_damage(int turn)
{
    int *record = malloc(sizeof(int) * 1000);
    if (record == NULL)
    {
        return;
    }
    record[0] = turn;
    leaked_bytes = leaked_bytes + sizeof(int) * 1000;
}

int main(void)
{
    int turn;
    for (turn = 1; turn <= 1000; turn++)
    {
        calc_damage(turn);
    }
    printf("돌려주지 않은 메모리: %zu바이트\n", leaked_bytes);
    return 0;
}
```

**실행 결과**

```text
돌려주지 않은 메모리: 4000000바이트
```

`calc_damage`는 호출될 때마다 4000바이트를 받는데, 함수가 끝나면 그 주소를 담은 지역 변수 `record`가 사라집니다. 주소를 아는 변수가 없으니 다시는 `free`할 수 없습니다. 1000번 호출하면 4,000,000바이트, 약 4MB가 쌓입니다. 게임이 1초에 60번 이 함수를 부른다면 1분에 3600번, 약 14MB씩 늘어납니다. 해결은 함수 끝에 `free(record);`를 넣는 것입니다. 전역 변수 `leaked_bytes`는 쌓인 양을 보여 주려고 받은 바이트 수를 직접 더한 것이고, 크기를 담으므로 `size_t`로 만들고 `%zu`로 출력했습니다.

#### 원인 2: 포인터를 덮어씀

`free`하지 않은 채 같은 포인터에 새 주소를 넣으면, 원래 블록의 주소를 잃습니다.

```c
int *p = malloc(sizeof(int) * 10);
p = malloc(sizeof(int) * 5);
free(p);
```

```text
첫 줄 뒤:   p ---> [40바이트 블록]

둘째 줄 뒤: p ---> [20바이트 블록]
                   [40바이트 블록]   <- 아무도 가리키지 않음, free할 수 없음

셋째 줄 뒤: 20바이트 블록만 반납, 40바이트 블록은 누수
```

`realloc`의 결과를 원래 포인터에 바로 받는 실수(25-8)와, 구조체를 안쪽보다 먼저 `free`하는 실수(25-12)도 같은 원인입니다. 모두 "주소를 아는 변수가 사라져서 `free`할 수 없게 된" 경우입니다.

#### Visual Studio로 누수 찾기

Visual Studio의 디버그 빌드에는 프로그램이 끝날 때 `free`하지 않은 블록을 찾아 알려 주는 함수 `_CrtDumpMemoryLeaks`가 있습니다. 쓰려면 `#include <crtdbg.h>`를 적습니다. 이 줄은 Visual Studio가 제공하는 디버그 도구를 쓰기 위한 줄입니다.

```c
#include <stdio.h>
#include <stdlib.h>
#include <crtdbg.h>

int main(void)
{
    int *p = malloc(sizeof(int) * 10);
    p = malloc(sizeof(int) * 5);
    free(p);

    _CrtDumpMemoryLeaks();
    return 0;
}
```

이 프로그램은 콘솔 창에 아무것도 출력하지 않습니다. 결과는 Visual Studio의 **출력 창**에 나옵니다. 다음 순서로 확인합니다.

1. 위쪽 도구 모음의 구성이 「Debug」인지 확인합니다.
2. 메뉴에서 디버그 → 디버깅 시작(F5)을 눌러 실행합니다. Ctrl+F5(디버그하지 않고 시작)로 실행하면 출력 창에 나오지 않습니다.
3. 프로그램이 끝나면 메뉴에서 보기 → 출력을 눌러 출력 창을 엽니다. 창 위쪽의 「다음에서 출력 보기」가 「디버그」인지 확인합니다.
4. DLL을 불러왔다는 줄들 사이에서 다음과 같은 부분을 찾습니다.

**출력 창 내용(한 예)**

```text
Detected memory leaks!
Dumping objects ->
{87} normal block at 0x000001F2E8B26F90, 40 bytes long.
 Data: <                > CD CD CD CD CD CD CD CD CD CD CD CD CD CD CD CD 
Object dump complete.
```

| 부분 | 뜻 |
|---|---|
| `Detected memory leaks!` | `free`하지 않은 블록이 있다 |
| `{87}` | 프로그램이 시작된 뒤 몇 번째로 받은 블록인지(실행마다 다를 수 있음) |
| `at 0x000001F2E8B26F90` | 그 블록의 주소 |
| `40 bytes long` | 블록의 크기. `sizeof(int) * 10`인 첫 블록이다 |
| `Data: ... CD CD ...` | 블록 앞부분 16바이트의 값. 값을 넣지 않아 디버그 무늬 `CD`가 그대로 있다 |

크기가 40바이트이므로 덮어써서 잃어버린 첫 번째 블록이 누수라는 것을 알 수 있습니다. 첫 줄 다음에 `free(p);`를 넣고 다시 실행하면 `Detected memory leaks!`가 더 이상 나오지 않습니다.

### 25-14 해제한 메모리와 범위를 잘못 다루는 실수

누수는 `free`를 안 해서 생기는 문제였습니다. 반대로 `free`를 잘못 해도 문제가 생깁니다. 이런 실수는 빌드 오류가 나지 않고, 실행했을 때 엉뚱한 값이 나오거나 전혀 다른 곳에서 프로그램이 멈추는 식으로 드러나서 찾기 어렵습니다.

#### 해제한 뒤에 사용

```c
int *p = malloc(sizeof(int));
*p = 100;
free(p);
printf("%d\n", *p);
```

`free(p)` 뒤의 `p`는 댕글링 포인터입니다. 그 메모리는 이미 힙에 돌려주었으므로, 다른 `malloc` 요청에 다시 쓰였을 수도 있고 힙이 관리용 정보를 적었을 수도 있습니다. 그래서 무엇이 출력될지 정해져 있지 않습니다. 100이 나올 수도 있고, 의미 없는 값이 나올 수도 있습니다. 더 위험한 것은 `*p = 5;`처럼 해제한 메모리에 **쓰는** 경우입니다. 그 자리를 새로 받아 쓰고 있던 다른 데이터가 몰래 바뀝니다.

막는 방법은 `free(p);` 바로 다음에 `p = NULL;`을 적는 것입니다. 그 뒤에 실수로 `*p`를 쓰면 엉뚱한 값을 읽는 대신 그 자리에서 바로 멈추므로, 디버거로 실수한 줄을 바로 찾을 수 있습니다.

#### 같은 메모리를 두 번 해제

```c
int *p = malloc(sizeof(int));
free(p);
free(p);
```

이미 반납한 블록을 또 반납하는 것을 **이중 해제**라고 합니다. 디버그 빌드에서는 두 번째 `free`에서 `Debug Assertion Failed!` 창이 뜨고 프로그램이 멈춥니다. 릴리스 빌드에서는 힙의 관리 정보가 망가져, 한참 뒤의 다른 `malloc`이나 `free`에서 프로그램이 멈추기도 합니다.

첫 번째 `free` 뒤에 `p = NULL;`을 넣으면 두 번째는 `free(NULL)`이 되어 아무 일도 일어나지 않습니다. 같은 주소를 두 포인터가 함께 가리킬 때도 조심합니다. `int *q = p;`라고 했다면 `free(p);`와 `free(q);`는 같은 블록을 두 번 해제하는 것입니다.

#### `malloc`으로 받지 않은 주소를 해제

```c
int arr[3] = { 1, 2, 3 };
int *p = malloc(sizeof(int) * 3);

free(arr);
free(p + 1);
```

- `arr`는 스택에 있는 지역 배열입니다. 스택의 메모리는 함수가 끝날 때 저절로 치워지므로 `free`하면 안 됩니다.
- `p + 1`은 블록의 두 번째 칸 주소입니다. `free`에는 `malloc`, `calloc`, `realloc`이 돌려준 **시작 주소 그대로**를 넘겨야 합니다.

두 경우 모두 디버그 빌드에서 `Debug Assertion Failed!` 창이 뜹니다.

#### 받은 크기보다 넘쳐서 쓰기

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int i;
    int *a = malloc(sizeof(int) * 3);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i <= 3; i++)
    {
        a[i] = i;
    }

    free(a);
    printf("끝\n");
    return 0;
}
```

`for`의 조건이 `i <= 3`이라서 받지 않은 `a[3]`에 값을 씁니다. Chapter 09에서 배열 범위 밖 접근을 조심하라고 했던 것과 같은 실수인데, 힙에서는 블록 바로 뒤에 힙의 관리 정보나 다른 블록이 있어서 그것을 망가뜨립니다. Visual Studio의 디버그 빌드는 블록 앞뒤에 감시용 바이트를 두고 있다가, `free(a)`를 할 때 그 바이트가 바뀐 것을 발견하고 다음과 같은 오류 창을 띄웁니다.

```text
HEAP CORRUPTION DETECTED: after Normal block (#87) at 0x000001F2E8B26F90.
CRT detected that the application wrote to memory after end of heap buffer.
```

"힙 블록의 끝 뒤에 썼다"는 뜻입니다. 그래서 `끝`은 출력되지 않습니다. 블록 번호와 주소는 실행마다 다를 수 있습니다. 이 오류 창이 보이면 그 블록을 쓰는 반복문의 범위, 그리고 `malloc`에 넘긴 크기(`sizeof`를 빠뜨리지 않았는지, 문자열에 `+ 1`을 했는지)를 확인합니다.

### 25-15 동적 메모리 안전 수칙

동적 메모리를 쓸 때 지킬 수칙은 다음과 같습니다.

| 수칙 | 코드 | 지키지 않으면 |
|---|---|---|
| 크기는 `sizeof(자료형) * 칸 수` | `malloc(sizeof(int) * n)` | 모자란 메모리를 받아 범위 밖 쓰기 |
| 문자열은 `strlen + 1` | `malloc(strlen(s) + 1)` | `'\0'`이 블록 밖으로 넘침 |
| 받은 직후 `NULL` 검사 | `if (p == NULL) { ... }` | 할당 실패 때 `NULL` 역참조로 비정상 종료 |
| `malloc` 한 번에 `free` 한 번 | `free(p);` | 메모리 누수 |
| `free` 뒤에는 `NULL` 대입 | `free(p); p = NULL;` | 해제 후 사용, 이중 해제 |
| `realloc`은 임시 포인터로 받기 | `temp = realloc(p, ...);` | 실패하면 원래 블록 주소를 잃음 |
| 안쪽부터 `free` | `free(p->name); free(p);` | 안쪽 블록 누수 |
| 받은 시작 주소만 `free` | `free(p);` (`free(p + 1)`, `free(arr)` 금지) | `Debug Assertion Failed!` |
| 동적 배열의 칸 수는 변수로 기억 | `int n;`과 함께 넘기기 | `sizeof(p)`는 8일 뿐 |
| 메모리를 받는 함수와 치우는 함수를 짝으로 | `create_player` / `destroy_player` | 누가 `free`할지 헷갈림 |

네 가지 할당 함수를 한 표로 모으면 다음과 같습니다. 모두 `#include <stdlib.h>`가 필요합니다.

| 함수 | 하는 일 | 받은 메모리의 값 | 실패하면 |
|---|---|---|---|
| `malloc(바이트 수)` | 메모리 받기 | 정해지지 않음 | `NULL` |
| `calloc(칸 수, 한 칸 크기)` | 메모리 받기 | 모두 0 | `NULL` |
| `realloc(주소, 새 바이트 수)` | 크기 바꾸기 | 원래 값 유지, 늘어난 칸은 정해지지 않음 | `NULL`, 원래 블록 유지 |
| `free(주소)` | 돌려주기 | | `free(NULL)`은 아무 일도 안 함 |

## 연습문제

모든 문제는 `malloc`, `calloc`, `realloc` 가운데 필요한 함수로 메모리를 받아 풀고, 받은 직후 `NULL` 검사를 하고, 끝나기 전에 모두 `free`합니다. 입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다.

### 쉬움

#### 1. 정수 하나 동적 할당

`int` 하나를 `malloc`으로 받아 정수를 입력받아 저장하고, 그 값의 두 배를 출력하세요.

입력 예:

```text
21
```

출력 예:

```text
42
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int *p = malloc(sizeof(int));
    if (p == NULL)
    {
        return 1;
    }

    scanf("%d", p);
    printf("%d\n", *p * 2);

    free(p);
    return 0;
}
```

`scanf`에는 값을 넣을 칸의 주소를 넘깁니다. `p`에 힙 칸의 주소가 이미 들어 있으므로 `&` 없이 `p`를 넘깁니다.

</details>

#### 2. 실수 하나 동적 할당

`double` 하나를 `malloc`으로 받아 실수를 입력받아 저장하고, 그 값의 제곱을 소수 둘째 자리까지 출력하세요.

입력 예:

```text
2.5
```

출력 예:

```text
6.25
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    double *x = malloc(sizeof(double));
    if (x == NULL)
    {
        return 1;
    }

    scanf("%lf", x);
    printf("%.2f\n", *x * *x);

    free(x);
    return 0;
}
```

`double`을 입력받으므로 `%lf`를 씁니다. `*x * *x`에서 가운데 `*`는 곱하기, 양쪽의 `*`는 역참조입니다. 2.5 × 2.5 = 6.25입니다.

</details>

#### 3. 1부터 n까지 담기

정수 `n`(1 이상)을 입력받아 `int` `n`칸짜리 동적 배열을 만들고, 1부터 `n`까지 차례로 넣은 뒤 한 줄에 출력하세요.

입력 예:

```text
5
```

출력 예:

```text
1 2 3 4 5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, i;
    int *a;

    scanf("%d", &n);
    a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        a[i] = i + 1;
    }
    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    free(a);
    return 0;
}
```

</details>

#### 4. 거꾸로 출력

첫 줄에 개수 `n`(1 이상), 둘째 줄에 정수 `n`개를 입력받아 동적 배열에 저장한 뒤, 거꾸로 출력하세요.

입력 예:

```text
5
1 2 3 4 5
```

출력 예:

```text
5 4 3 2 1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, i;
    int *a;

    scanf("%d", &n);
    a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }
    for (i = n - 1; i >= 0; i--)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    free(a);
    return 0;
}
```

</details>

#### 5. 합계와 평균

첫 줄에 개수 `n`(1 이상), 둘째 줄에 정수 `n`개를 입력받아 동적 배열에 저장하고, 합계와 평균(소수 둘째 자리)을 출력하세요.

입력 예:

```text
4
10 20 30 45
```

출력 예:

```text
합계: 105
평균: 26.25
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, i;
    int sum = 0;
    int *a;

    scanf("%d", &n);
    a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
        sum = sum + a[i];
    }

    printf("합계: %d\n", sum);
    printf("평균: %.2f\n", (double)sum / n);

    free(a);
    return 0;
}
```

10 + 20 + 30 + 45 = 105이고, 105 / 4 = 26.25입니다. `(double)`을 빼면 정수 나눗셈이 되어 26이 됩니다.

</details>

#### 6. 최댓값

첫 줄에 개수 `n`(1 이상), 둘째 줄에 정수 `n`개를 입력받아 동적 배열에 저장하고, 가장 큰 값을 출력하세요.

입력 예:

```text
6
3 17 8 -2 17 5
```

출력 예:

```text
최댓값: 17
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, i, max;
    int *a;

    scanf("%d", &n);
    a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    max = a[0];
    for (i = 1; i < n; i++)
    {
        if (a[i] > max)
        {
            max = a[i];
        }
    }
    printf("최댓값: %d\n", max);

    free(a);
    return 0;
}
```

</details>

#### 7. `calloc`으로 받은 값 확인

정수 `n`(1 이상)을 입력받아 `calloc`으로 `int` `n`칸을 받고, 값을 넣지 않은 채로 모든 칸을 출력하세요.

입력 예:

```text
4
```

출력 예:

```text
0 0 0 0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, i;
    int *a;

    scanf("%d", &n);
    a = calloc(n, sizeof(int));
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    free(a);
    return 0;
}
```

`calloc`은 모든 바이트를 0으로 채워서 주므로 모든 칸이 0입니다. `malloc`으로 바꾸면 디버그 빌드에서 `-842150451`이 출력됩니다.

</details>

#### 8. 해제 후 `NULL`

`int` 하나를 `malloc`으로 받아 5를 넣고 출력하세요. 그다음 `free`하고 포인터에 `NULL`을 넣은 뒤, 포인터가 `NULL`이면 `p는 NULL입니다`를 출력하세요.

입력: 없음

출력 예:

```text
*p = 5
p는 NULL입니다
```

<details><summary>정답</summary>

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

    *p = 5;
    printf("*p = %d\n", *p);

    free(p);
    p = NULL;

    if (p == NULL)
    {
        printf("p는 NULL입니다\n");
    }
    return 0;
}
```

`free`는 `p`의 값을 바꾸지 않으므로, `p = NULL;`을 직접 적어야 `if`가 참이 됩니다.

</details>

#### 9. 포인터 크기와 받은 크기

`int` 5칸을 `malloc`으로 받은 뒤, 포인터 변수의 크기와 실제로 받은 바이트 수를 출력하세요. 받은 바이트 수는 `malloc`에 넘긴 식과 같은 식으로 계산합니다.

입력: 없음

출력 예:

```text
포인터 크기: 8
받은 바이트: 20
```

<details><summary>정답</summary>

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int *p = malloc(sizeof(int) * 5);
    if (p == NULL)
    {
        return 1;
    }

    printf("포인터 크기: %zu\n", sizeof(p));
    printf("받은 바이트: %zu\n", sizeof(int) * 5);

    free(p);
    return 0;
}
```

`sizeof(p)`는 가리키는 블록 크기가 아니라 포인터 변수 자신의 크기 8입니다. 받은 크기는 포인터로 알 수 없으므로 `malloc`에 넘긴 식으로 따로 계산합니다.

</details>

#### 10. 카운트다운 배열을 돌려주는 함수

정수 `n`을 받아 `n`, `n - 1`, …, 1이 들어 있는 동적 배열을 만들어 돌려주는 함수 `int *make_countdown(int n)`을 만드세요. `main`에서 `n`(1 이상)을 입력받아 함수가 돌려준 배열을 출력하고 `free`합니다.

입력 예:

```text
4
```

출력 예:

```text
4 3 2 1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int *make_countdown(int n)
{
    int i;
    int *a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return NULL;
    }

    for (i = 0; i < n; i++)
    {
        a[i] = n - i;
    }
    return a;
}

int main(void)
{
    int n, i;
    int *a;

    scanf("%d", &n);
    a = make_countdown(n);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    free(a);
    return 0;
}
```

`a[0]`은 `n - 0 = 4`, `a[3]`은 `4 - 3 = 1`입니다. 메모리는 함수 안에서 받았지만 `free`는 `main`이 합니다.

</details>

#### 11. 짝수 개수

첫 줄에 개수 `n`(1 이상), 둘째 줄에 정수 `n`개를 입력받아 동적 배열에 저장하고, 짝수가 몇 개인지 출력하세요.

입력 예:

```text
5
4 7 10 3 8
```

출력 예:

```text
짝수 개수: 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, i;
    int count = 0;
    int *a;

    scanf("%d", &n);
    a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }
    for (i = 0; i < n; i++)
    {
        if (a[i] % 2 == 0)
        {
            count++;
        }
    }
    printf("짝수 개수: %d\n", count);

    free(a);
    return 0;
}
```

</details>

#### 12. `realloc`으로 늘리기

`int` 3칸을 `malloc`으로 받아 1, 2, 3을 넣으세요. `realloc`으로 6칸으로 늘린 뒤 4, 5, 6을 넣고 모두 출력하세요. `realloc`의 결과는 임시 포인터로 받습니다.

입력: 없음

출력 예:

```text
1 2 3 4 5 6
```

<details><summary>정답</summary>

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int i;
    int *temp;
    int *a = malloc(sizeof(int) * 3);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < 3; i++)
    {
        a[i] = i + 1;
    }

    temp = realloc(a, sizeof(int) * 6);
    if (temp == NULL)
    {
        free(a);
        return 1;
    }
    a = temp;

    for (i = 3; i < 6; i++)
    {
        a[i] = i + 1;
    }
    for (i = 0; i < 6; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    free(a);
    return 0;
}
```

1, 2, 3은 `realloc` 뒤에도 남아 있고, 늘어난 `a[3]`부터 `a[5]`에만 새로 값을 넣습니다.

</details>

#### 13. `realloc`으로 줄이기

`int` 5칸을 `malloc`으로 받아 10, 20, 30, 40, 50을 넣으세요. `realloc`으로 3칸으로 줄인 뒤 남은 칸을 모두 출력하세요.

입력: 없음

출력 예:

```text
10 20 30
```

<details><summary>정답</summary>

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int i;
    int *temp;
    int *a = malloc(sizeof(int) * 5);
    if (a == NULL)
    {
        return 1;
    }

    for (i = 0; i < 5; i++)
    {
        a[i] = (i + 1) * 10;
    }

    temp = realloc(a, sizeof(int) * 3);
    if (temp == NULL)
    {
        free(a);
        return 1;
    }
    a = temp;

    for (i = 0; i < 3; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    free(a);
    return 0;
}
```

줄인 뒤에는 `a[0]`부터 `a[2]`까지만 쓸 수 있습니다. `a[3]`, `a[4]`를 읽으면 범위 밖 접근입니다.

</details>

#### 14. 아이템 구조체 하나

`char name[20]`과 `int price`를 멤버로 가진 구조체 `Item`을 `typedef`로 만드세요. `Item` 하나를 `malloc`으로 받아 이름과 가격을 입력받고, `이름: 가격골드` 모양으로 출력하세요.

입력 예:

```text
Potion 50
```

출력 예:

```text
Potion: 50골드
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

typedef struct
{
    char name[20];
    int price;
} Item;

int main(void)
{
    Item *item = malloc(sizeof(Item));
    if (item == NULL)
    {
        return 1;
    }

    scanf("%s %d", item->name, &item->price);
    printf("%s: %d골드\n", item->name, item->price);

    free(item);
    return 0;
}
```

`item`은 구조체 포인터이므로 `->`로 멤버에 접근합니다. `item->name`은 배열이라 `&`를 붙이지 않고, `item->price`는 `int`라서 `&`를 붙입니다.

</details>

#### 15. 대문자 복사본

영어 소문자로 된 단어 하나(99글자 이하)를 입력받으세요. 길이에 딱 맞는 크기로 힙에 복사본을 만들고, 복사본만 대문자로 바꾼 뒤 원본과 복사본을 출력하세요.

입력 예:

```text
slime
```

출력 예:

```text
원본: slime
복사본: SLIME
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void)
{
    char word[100];
    char *copy;
    int i;

    scanf("%s", word);

    copy = malloc(strlen(word) + 1);
    if (copy == NULL)
    {
        return 1;
    }
    strcpy(copy, word);

    for (i = 0; copy[i] != '\0'; i++)
    {
        if (copy[i] >= 'a' && copy[i] <= 'z')
        {
            copy[i] = copy[i] - 32;
        }
    }

    printf("원본: %s\n", word);
    printf("복사본: %s\n", copy);

    free(copy);
    return 0;
}
```

`"slime"`은 5글자이므로 `'\0'`까지 6바이트를 받습니다. 복사본만 바꿨으므로 원본은 소문자 그대로입니다.

</details>

### 보통

#### 16. 평균 이상인 학생

첫 줄에 학생 수 `n`(1 이상), 다음 `n`줄에 이름(19글자 이하, 띄어쓰기 없음)과 점수를 입력받습니다. `char name[20]`, `int score`를 가진 구조체 `Student`의 동적 배열에 저장하고, 평균(소수 둘째 자리)과 평균 이상인 학생의 이름과 점수를 입력 순서대로 출력하세요.

입력 예:

```text
4
Kim 80
Lee 65
Park 92
Choi 71
```

출력 예:

```text
평균: 77.00
Kim 80
Park 92
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

typedef struct
{
    char name[20];
    int score;
} Student;

int main(void)
{
    int n, i;
    int sum = 0;
    double avg;
    Student *list;

    scanf("%d", &n);
    list = malloc(sizeof(Student) * n);
    if (list == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%s %d", list[i].name, &list[i].score);
        sum = sum + list[i].score;
    }

    avg = (double)sum / n;
    printf("평균: %.2f\n", avg);
    for (i = 0; i < n; i++)
    {
        if (list[i].score >= avg)
        {
            printf("%s %d\n", list[i].name, list[i].score);
        }
    }

    free(list);
    return 0;
}
```

80 + 65 + 92 + 71 = 308이고 308 / 4 = 77.00입니다. 77 이상인 학생은 Kim(80)과 Park(92)입니다.

</details>

#### 17. 0이 나올 때까지

정수를 0이 나올 때까지 입력받아(0은 저장하지 않음) 동적 배열에 저장하세요. 처음에는 2칸으로 시작하고, 칸이 다 차면 `realloc`으로 두 배로 늘립니다. 저장한 개수, 합계, 거꾸로 된 순서를 출력하세요. 0 앞에는 정수가 하나 이상 있습니다.

입력 예:

```text
4 7 1 9 3 0
```

출력 예:

```text
개수: 5
합계: 24
거꾸로: 3 9 1 7 4
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int capacity = 2;
    int count = 0;
    int sum = 0;
    int value, i;
    int *nums = malloc(sizeof(int) * capacity);
    if (nums == NULL)
    {
        return 1;
    }

    while (1)
    {
        scanf("%d", &value);
        if (value == 0)
        {
            break;
        }
        if (count == capacity)
        {
            int *temp = realloc(nums, sizeof(int) * capacity * 2);
            if (temp == NULL)
            {
                free(nums);
                return 1;
            }
            nums = temp;
            capacity = capacity * 2;
        }
        nums[count] = value;
        count++;
        sum = sum + value;
    }

    printf("개수: %d\n", count);
    printf("합계: %d\n", sum);
    printf("거꾸로:");
    for (i = count - 1; i >= 0; i--)
    {
        printf(" %d", nums[i]);
    }
    printf("\n");

    free(nums);
    return 0;
}
```

용량은 2 → 4 → 8로 늘어납니다. 4 + 7 + 1 + 9 + 3 = 24입니다.

</details>

#### 18. 두 배열 이어 붙이기

개수 `n`과 정수 `n`개, 개수 `m`과 정수 `m`개를 입력받아 각각 동적 배열에 저장하세요(`n`, `m`은 1 이상). `n + m`칸짜리 새 동적 배열을 만들어 첫 배열 뒤에 둘째 배열을 이어 붙여 출력하세요.

입력 예:

```text
3
1 2 3
2
10 20
```

출력 예:

```text
1 2 3 10 20
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, m, i;
    int *a = NULL;
    int *b = NULL;
    int *c = NULL;

    scanf("%d", &n);
    a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return 1;
    }
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    scanf("%d", &m);
    b = malloc(sizeof(int) * m);
    if (b == NULL)
    {
        free(a);
        return 1;
    }
    for (i = 0; i < m; i++)
    {
        scanf("%d", &b[i]);
    }

    c = malloc(sizeof(int) * (n + m));
    if (c == NULL)
    {
        free(a);
        free(b);
        return 1;
    }
    for (i = 0; i < n; i++)
    {
        c[i] = a[i];
    }
    for (i = 0; i < m; i++)
    {
        c[n + i] = b[i];
    }

    for (i = 0; i < n + m; i++)
    {
        printf("%d ", c[i]);
    }
    printf("\n");

    free(a);
    free(b);
    free(c);
    return 0;
}
```

둘째 배열의 `b[i]`는 새 배열의 `c[n + i]` 자리에 들어갑니다. `malloc` 세 번에 `free` 세 번이고, 중간에 실패하면 그때까지 받은 것만 `free`합니다.

</details>

#### 19. 짝수만 골라 새 배열

첫 줄에 개수 `n`(1 이상), 둘째 줄에 정수 `n`개를 입력받아 동적 배열에 저장하세요. 짝수의 개수를 먼저 센 다음, 딱 그 개수만큼의 새 동적 배열을 만들어 짝수만 옮겨 담고 출력하세요. 짝수가 하나도 없으면 `짝수 없음`을 출력합니다.

입력 예:

```text
7
3 8 5 12 7 6 1
```

출력 예:

```text
짝수 3개: 8 12 6
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int n, i;
    int count = 0;
    int k = 0;
    int *a;
    int *even;

    scanf("%d", &n);
    a = malloc(sizeof(int) * n);
    if (a == NULL)
    {
        return 1;
    }
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
        if (a[i] % 2 == 0)
        {
            count++;
        }
    }

    if (count == 0)
    {
        printf("짝수 없음\n");
        free(a);
        return 0;
    }

    even = malloc(sizeof(int) * count);
    if (even == NULL)
    {
        free(a);
        return 1;
    }
    for (i = 0; i < n; i++)
    {
        if (a[i] % 2 == 0)
        {
            even[k] = a[i];
            k++;
        }
    }

    printf("짝수 %d개:", count);
    for (i = 0; i < count; i++)
    {
        printf(" %d", even[i]);
    }
    printf("\n");

    free(a);
    free(even);
    return 0;
}
```

`k`는 새 배열에서 다음에 넣을 칸의 번호입니다. 짝수가 없을 때는 새 배열을 만들지 않고, 그 경우에도 `a`는 `free`하고 끝냅니다.

</details>

#### 20. 동적 2차원 표

행 수 `rows`와 열 수 `cols`(둘 다 1 이상)를 입력받으세요. `int **grid`로 행마다 `int` 배열을 따로 받아 2차원 표를 만들고, `grid[r][c]`에 `(r + 1) * (c + 1)`을 넣어 칸마다 폭 4로 출력하세요. 행 배열을 모두 `free`한 뒤 `grid`를 `free`합니다.

입력 예:

```text
3 4
```

출력 예:

```text
   1   2   3   4
   2   4   6   8
   3   6   9  12
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int rows, cols, r, c;
    int **grid;

    scanf("%d %d", &rows, &cols);

    grid = malloc(sizeof(int *) * rows);
    if (grid == NULL)
    {
        return 1;
    }
    for (r = 0; r < rows; r++)
    {
        grid[r] = malloc(sizeof(int) * cols);
        if (grid[r] == NULL)
        {
            int k;
            for (k = 0; k < r; k++)
            {
                free(grid[k]);
            }
            free(grid);
            return 1;
        }
    }

    for (r = 0; r < rows; r++)
    {
        for (c = 0; c < cols; c++)
        {
            grid[r][c] = (r + 1) * (c + 1);
        }
    }

    for (r = 0; r < rows; r++)
    {
        for (c = 0; c < cols; c++)
        {
            printf("%4d", grid[r][c]);
        }
        printf("\n");
    }

    for (r = 0; r < rows; r++)
    {
        free(grid[r]);
    }
    free(grid);
    return 0;
}
```

```text
grid --> [ grid[0] ] --> [1][2][3][4]
         [ grid[1] ] --> [2][4][6][8]
         [ grid[2] ] --> [3][6][9][12]
```

`grid`는 `int *` 세 칸짜리 배열이고, 각 칸이 `int` 네 칸짜리 행을 가리킵니다. `grid`를 먼저 `free`하면 행들의 주소를 잃으므로 행부터 `free`합니다.

</details>

#### 21. 플레이어 만들고 치우기

`char *name`, `int *items`, `int item_count`를 가진 구조체 `Player`를 만드세요. 이름(49글자 이하)과 아이템 개수 `k`(1 이상)를 입력받고, 다음 줄에 아이템 번호 `k`개를 입력받습니다. 함수 `Player *create_player(const char *name, int item_count)`로 구조체와 이름, 아이템 배열을 모두 동적으로 만들고, 함수 `void destroy_player(Player *p)`로 모두 돌려줍니다. 이름과 글자 수, 아이템 목록을 출력하세요.

입력 예:

```text
Hero 3
101 205 330
```

출력 예:

```text
이름: Hero (4글자)
아이템 3개: 101 205 330
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct
{
    char *name;
    int *items;
    int item_count;
} Player;

Player *create_player(const char *name, int item_count)
{
    Player *p = malloc(sizeof(Player));
    if (p == NULL)
    {
        return NULL;
    }

    p->name = malloc(strlen(name) + 1);
    p->items = malloc(sizeof(int) * item_count);
    if (p->name == NULL || p->items == NULL)
    {
        free(p->name);
        free(p->items);
        free(p);
        return NULL;
    }

    strcpy(p->name, name);
    p->item_count = item_count;
    return p;
}

void destroy_player(Player *p)
{
    if (p == NULL)
    {
        return;
    }
    free(p->name);
    free(p->items);
    free(p);
}

int main(void)
{
    char name[50];
    int k, i;
    Player *hero;

    scanf("%s %d", name, &k);
    hero = create_player(name, k);
    if (hero == NULL)
    {
        return 1;
    }

    for (i = 0; i < hero->item_count; i++)
    {
        scanf("%d", &hero->items[i]);
    }

    printf("이름: %s (%zu글자)\n", hero->name, strlen(hero->name));
    printf("아이템 %d개:", hero->item_count);
    for (i = 0; i < hero->item_count; i++)
    {
        printf(" %d", hero->items[i]);
    }
    printf("\n");

    destroy_player(hero);
    hero = NULL;
    return 0;
}
```

`strlen`의 결과는 `size_t`이므로 `%zu`로 출력합니다. `destroy_player`는 `name`과 `items`를 먼저, 구조체를 마지막에 `free`합니다.

</details>

#### 22. 이름 목록

첫 줄에 이름 수 `n`(1 이상), 다음 `n`줄에 이름(99글자 이하, 띄어쓰기 없음)을 입력받습니다. `char **names`로 `char *` `n`칸을 받고, 이름마다 길이에 딱 맞는 메모리를 받아 복사하세요. 가장 긴 이름(같으면 먼저 나온 이름)과 이름들을 담는 데 받은 바이트 수의 합을 출력하세요.

입력 예:

```text
3
Kim
Alexander
Lee
```

출력 예:

```text
가장 긴 이름: Alexander
이름에 쓴 바이트: 18
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(void)
{
    char buf[100];
    char **names;
    int n, i;
    int longest = 0;
    int total = 0;

    scanf("%d", &n);
    names = malloc(sizeof(char *) * n);
    if (names == NULL)
    {
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%s", buf);
        names[i] = malloc(strlen(buf) + 1);
        if (names[i] == NULL)
        {
            int k;
            for (k = 0; k < i; k++)
            {
                free(names[k]);
            }
            free(names);
            return 1;
        }
        strcpy(names[i], buf);
        total = total + (int)strlen(buf) + 1;
    }

    for (i = 1; i < n; i++)
    {
        if (strlen(names[i]) > strlen(names[longest]))
        {
            longest = i;
        }
    }

    printf("가장 긴 이름: %s\n", names[longest]);
    printf("이름에 쓴 바이트: %d\n", total);

    for (i = 0; i < n; i++)
    {
        free(names[i]);
    }
    free(names);
    return 0;
}
```

`Kim`은 4바이트, `Alexander`는 10바이트, `Lee`는 4바이트로 합계 18바이트입니다. 모두 `char buf[100]` 크기로 잡았다면 300바이트가 필요했습니다. `longest`는 가장 긴 이름의 번호이고, `>`로 비교하므로 길이가 같으면 먼저 나온 이름이 남습니다.

</details>

### 어려움

#### 23. 길이 제한 없는 한 줄

`getchar`로 한 글자씩 읽어 엔터가 나올 때까지 한 줄을 입력받으세요. 길이를 미리 알 수 없으므로 `char` 4칸으로 시작하고, 널 문자 자리까지 모자라면 `realloc`으로 두 배씩 늘립니다. 입력받은 줄의 글자 수와 거꾸로 뒤집은 문자열을 출력하세요. 줄에는 띄어쓰기가 들어갈 수 있습니다.

입력 예:

```text
Hello, World
```

출력 예:

```text
길이: 12
거꾸로: dlroW ,olleH
```

<details><summary>정답</summary>

```c
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int capacity = 4;
    int len = 0;
    int ch, i;
    char *line = malloc(capacity);
    if (line == NULL)
    {
        return 1;
    }

    while (1)
    {
        ch = getchar();
        if (ch == '\n')
        {
            break;
        }
        if (len + 1 == capacity)
        {
            char *temp = realloc(line, capacity * 2);
            if (temp == NULL)
            {
                free(line);
                return 1;
            }
            line = temp;
            capacity = capacity * 2;
        }
        line[len] = (char)ch;
        len++;
    }
    line[len] = '\0';

    printf("길이: %d\n", len);
    printf("거꾸로: ");
    for (i = len - 1; i >= 0; i--)
    {
        printf("%c", line[i]);
    }
    printf("\n");

    free(line);
    return 0;
}
```

글자를 `len`번 칸에 넣기 전에 `len + 1 == capacity`인지 봅니다. 이때 그대로 넣으면 마지막 칸까지 글자로 차서 `'\0'`을 넣을 칸이 없으므로 먼저 늘립니다. `Hello, World`(12글자)를 읽는 동안 용량은 4 → 8 → 16으로 늘고, 마지막에 `line[12]`에 `'\0'`을 넣습니다. `char`는 1바이트이므로 `malloc(capacity)`가 `capacity`칸입니다.

</details>

#### 24. 인벤토리 명령 처리

`char name[20]`, `int count`를 가진 구조체 `Item`의 동적 배열로 인벤토리를 만드세요. 처음 용량은 2이고, 꽉 차면 `realloc`으로 두 배로 늘립니다. 명령을 한 줄씩 입력받아 처리합니다.

| 명령 | 동작 | 출력 |
|---|---|---|
| `add 이름 개수` | 같은 이름이 있으면 개수를 더하고, 없으면 맨 뒤에 새로 넣음 | `이름 추가 (보유 합계)` |
| `remove 이름` | 그 아이템을 지우고 뒤의 아이템을 한 칸씩 앞으로 당김 | `이름 삭제` 또는 `이름 없음` |
| `list` | 아이템 종류 수와 목록 출력 | `[인벤토리 N종류]` 다음 줄부터 `이름 x개수` |
| `quit` | 끝냄 | 없음 |

입력 예:

```text
add Potion 3
add Sword 1
add Potion 2
add Shield 1
list
remove Sword
remove Bow
list
quit
```

출력 예:

```text
Potion 추가 (보유 3)
Sword 추가 (보유 1)
Potion 추가 (보유 5)
Shield 추가 (보유 1)
[인벤토리 3종류]
Potion x5
Sword x1
Shield x1
Sword 삭제
Bow 없음
[인벤토리 2종류]
Potion x5
Shield x1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct
{
    char name[20];
    int count;
} Item;

int find_item(Item *items, int size, const char *name)
{
    int i;
    for (i = 0; i < size; i++)
    {
        if (strcmp(items[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int main(void)
{
    char cmd[20];
    char name[20];
    int amount, i, idx;
    int capacity = 2;
    int size = 0;
    Item *items = malloc(sizeof(Item) * capacity);
    if (items == NULL)
    {
        return 1;
    }

    while (1)
    {
        scanf("%s", cmd);

        if (strcmp(cmd, "quit") == 0)
        {
            break;
        }
        else if (strcmp(cmd, "add") == 0)
        {
            scanf("%s %d", name, &amount);
            idx = find_item(items, size, name);
            if (idx == -1)
            {
                if (size == capacity)
                {
                    Item *temp = realloc(items, sizeof(Item) * capacity * 2);
                    if (temp == NULL)
                    {
                        free(items);
                        return 1;
                    }
                    items = temp;
                    capacity = capacity * 2;
                }
                strcpy(items[size].name, name);
                items[size].count = 0;
                idx = size;
                size++;
            }
            items[idx].count = items[idx].count + amount;
            printf("%s 추가 (보유 %d)\n", name, items[idx].count);
        }
        else if (strcmp(cmd, "remove") == 0)
        {
            scanf("%s", name);
            idx = find_item(items, size, name);
            if (idx == -1)
            {
                printf("%s 없음\n", name);
            }
            else
            {
                for (i = idx; i < size - 1; i++)
                {
                    items[i] = items[i + 1];
                }
                size--;
                printf("%s 삭제\n", name);
            }
        }
        else if (strcmp(cmd, "list") == 0)
        {
            printf("[인벤토리 %d종류]\n", size);
            for (i = 0; i < size; i++)
            {
                printf("%s x%d\n", items[i].name, items[i].count);
            }
        }
    }

    free(items);
    return 0;
}
```

`Shield`를 넣을 때 `size`와 `capacity`가 모두 2이므로 4칸으로 늘어납니다. `Sword`(1번 칸)를 지울 때는 `items[1] = items[2];`로 `Shield`를 앞으로 당기고 `size`를 2로 줄입니다. 구조체는 `=`로 통째로 대입할 수 있으므로 이름과 개수가 함께 옮겨집니다. 칸을 지워도 받아 둔 용량은 그대로이고, 마지막에 `free(items);` 한 번으로 모두 돌려줍니다.

</details>

#### 25. 학생마다 과목 수가 다른 성적표

첫 줄에 학생 수 `n`(1 이상)을 입력받습니다. 다음 `n`줄에는 학생마다 과목 수 `k`(1 이상)와 점수 `k`개가 주어집니다. `int **scores`와 `int *counts`를 써서, 학생마다 과목 수에 딱 맞는 크기의 행을 동적으로 만드세요. 학생마다 과목 수와 평균(소수 둘째 자리)을 출력하고, 평균이 가장 높은 학생(같으면 앞 번호)을 출력하세요. 끝에는 모든 메모리를 돌려줍니다.

입력 예:

```text
3
4 90 80 70 100
2 55 65
3 88 92 79
```

출력 예:

```text
학생 1: 4과목, 평균 85.00
학생 2: 2과목, 평균 60.00
학생 3: 3과목, 평균 86.33
최고 평균: 학생 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

void free_table(int **scores, int *counts, int filled_rows)
{
    int i;
    for (i = 0; i < filled_rows; i++)
    {
        free(scores[i]);
    }
    free(scores);
    free(counts);
}

int main(void)
{
    int n, i, j;
    int best = 0;
    double best_avg = 0;
    int **scores;
    int *counts;

    scanf("%d", &n);
    scores = malloc(sizeof(int *) * n);
    counts = malloc(sizeof(int) * n);
    if (scores == NULL || counts == NULL)
    {
        free(scores);
        free(counts);
        return 1;
    }

    for (i = 0; i < n; i++)
    {
        scanf("%d", &counts[i]);
        scores[i] = malloc(sizeof(int) * counts[i]);
        if (scores[i] == NULL)
        {
            free_table(scores, counts, i);
            return 1;
        }
        for (j = 0; j < counts[i]; j++)
        {
            scanf("%d", &scores[i][j]);
        }
    }

    for (i = 0; i < n; i++)
    {
        int sum = 0;
        double avg;
        for (j = 0; j < counts[i]; j++)
        {
            sum = sum + scores[i][j];
        }
        avg = (double)sum / counts[i];
        printf("학생 %d: %d과목, 평균 %.2f\n", i + 1, counts[i], avg);

        if (i == 0 || avg > best_avg)
        {
            best = i;
            best_avg = avg;
        }
    }
    printf("최고 평균: 학생 %d\n", best + 1);

    free_table(scores, counts, n);
    return 0;
}
```

```text
scores --> [ scores[0] ] --> [90][80][70][100]   counts[0] = 4
           [ scores[1] ] --> [55][65]            counts[1] = 2
           [ scores[2] ] --> [88][92][79]        counts[2] = 3
```

행마다 길이가 달라서 각 행의 칸 수를 `counts`에 따로 기억합니다. 평균은 340 / 4 = 85.00, 120 / 2 = 60.00, 259 / 3 = 86.33…이므로 학생 3이 가장 높습니다. `free_table`은 받아 둔 행 수만큼 행을 `free`한 뒤 `scores`와 `counts`를 `free`하므로, 중간에 실패했을 때와 정상으로 끝날 때 모두 같은 함수로 정리합니다.

</details>

---

[<< 이전 문서](./24-file-io.md) / [다음 문서 >>](./26-macro-preprocessor.md)

[상위 문서로 돌아가기](./README.md)
