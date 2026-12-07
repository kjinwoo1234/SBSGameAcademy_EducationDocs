# Chapter 08 반복문

## 학습 목표

- 같은 코드를 여러 번 실행해야 할 때 반복문이 왜 필요한지 설명할 수 있다.
- `while`, `do-while`, `for`의 실행 순서를 흐름 그림으로 설명하고, 세 가지로 같은 일을 할 수 있다.
- 무한 루프가 생기는 원인을 알고, `break`와 `continue`로 반복의 흐름을 바꿀 수 있다.
- 반복문 안에 반복문을 넣어 구구단과 별 모양을 출력할 수 있다.

## 본문

### 08-1 반복이 필요한 이유

"안녕하세요"를 다섯 줄 출력하려면 지금까지 배운 방법으로는 `printf`를 다섯 번 적어야 합니다.

```c
#include <stdio.h>

int main(void)
{
    printf("안녕하세요\n");
    printf("안녕하세요\n");
    printf("안녕하세요\n");
    printf("안녕하세요\n");
    printf("안녕하세요\n");
    return 0;
}
```

**실행 결과**

```text
안녕하세요
안녕하세요
안녕하세요
안녕하세요
안녕하세요
```

다섯 번은 버틸 만합니다. 하지만 이런 경우는 어떨까요?

- 100번 출력해야 한다면 같은 줄을 100번 적어야 합니다.
- 출력 횟수를 5에서 7로 바꾸려면 줄을 직접 더 적어야 합니다.
- 사용자가 입력한 횟수만큼 출력하는 일은 이 방법으로는 아예 할 수 없습니다. 몇 줄을 적어 둘지 코드를 쓰는 시점에는 모르기 때문입니다.

**반복문**은 정해 둔 문장들을 조건이 참인 동안 되풀이해서 실행하는 문장입니다. 반복할 내용은 한 번만 적고, "몇 번" 또는 "언제까지"만 정해 주면 됩니다. 게임도 반복문 덩어리입니다. 화면을 그리고, 입력을 확인하고, 몬스터를 움직이는 일을 1초에 수십 번씩 되풀이합니다.

### 08-2 반복문 세 가지 한눈에

C에는 반복문이 세 가지 있습니다.

| 형태 | 모양 | 뜻 |
|---|---|---|
| `while` | `while (조건) { 본문 }` | 조건을 먼저 검사하고, 참이면 본문을 실행하는 일을 되풀이 |
| `do-while` | `do { 본문 } while (조건);` | 본문을 먼저 한 번 실행하고, 그 뒤 조건이 참이면 되풀이 |
| `for` | `for (초기식; 조건식; 증감식) { 본문 }` | 준비, 검사, 변화를 괄호 한 줄에 모아 적은 반복 |

**본문**은 반복해서 실행할 문장들로, 중괄호 `{ }` 안에 적습니다. 본문을 한 번 실행하는 것을 반복의 **한 회차**라고 부릅니다.

반복문을 쓸 때는 항상 세 가지 재료가 필요합니다.

1. **준비**: 조건에 쓸 변수를 만들고 처음 값을 넣습니다. 예: `count = 1`
2. **검사**: 계속 반복할지 정하는 조건입니다. 예: `count <= 5`
3. **변화**: 본문에서 그 변수를 바꿔서 언젠가 조건이 거짓이 되게 합니다. 예: `count++`

이렇게 반복 횟수를 세거나 반복을 끝내는 데 쓰는 변수를 **반복 변수**라고 합니다. 세 형태는 이 재료를 어디에 적는지만 다릅니다.

### 08-3 `while` 문

**`while`**은 영어로 "하는 동안"이라는 뜻입니다. 조건이 참인 동안 본문을 되풀이합니다.

```c
while (조건)
{
    본문
}
```

실행 순서는 다음과 같습니다.

1. 조건을 검사합니다.
2. 참이면 본문을 끝까지 실행하고 1번으로 돌아갑니다.
3. 거짓이면 본문을 건너뛰고 `while` 다음 문장으로 갑니다.

**흐름 그림**

```text
[준비] count = 1
   │
   ▼
┌─▶ [검사] count <= 5 ? ── 거짓 ──▶ 반복을 빠져나가 다음 문장으로
│      │ 참
│      ▼
│   [본문] printf(...);
│          count++;      ← 변화
│      │
└──────┘  다시 검사로
```

**예제**: "안녕하세요"를 번호와 함께 다섯 번 출력합니다.

```c
#include <stdio.h>

int main(void)
{
    int count = 1;

    while (count <= 5)
    {
        printf("%d번째: 안녕하세요\n", count);
        count++;
    }

    printf("반복 끝, count = %d\n", count);
    return 0;
}
```

**실행 결과**

```text
1번째: 안녕하세요
2번째: 안녕하세요
3번째: 안녕하세요
4번째: 안녕하세요
5번째: 안녕하세요
반복 끝, count = 6
```

**한 회차씩 따라가기**

| 회차 | 검사할 때 `count` | `count <= 5` | 하는 일 |
|---|---|---|---|
| 1 | 1 | 참 | `1번째` 출력, `count`가 2가 됨 |
| 2 | 2 | 참 | `2번째` 출력, `count`가 3이 됨 |
| 3 | 3 | 참 | `3번째` 출력, `count`가 4가 됨 |
| 4 | 4 | 참 | `4번째` 출력, `count`가 5가 됨 |
| 5 | 5 | 참 | `5번째` 출력, `count`가 6이 됨 |
| - | 6 | 거짓 | 반복을 끝내고 다음 문장으로 |

**결과가 보여 주는 것**

- 출력하는 `printf`는 한 번만 적었는데 다섯 번 실행되었습니다.
- 조건은 여섯 번 검사되었습니다. 마지막 검사에서 거짓이 나와야 반복이 끝나기 때문입니다.
- 반복이 끝난 뒤 `count`는 6입니다. 조건을 거짓으로 만든 값이 그대로 남아 있습니다.
- `while (count <= 5)`의 5를 100으로 바꾸면 100번 출력됩니다. 고칠 곳은 한 군데뿐입니다.

### 08-4 `do-while` 문

**`do-while`**은 본문을 먼저 실행하고, 그다음에 조건을 검사합니다. 그래서 조건이 처음부터 거짓이어도 본문은 **최소 한 번** 실행됩니다.

```c
do
{
    본문
} while (조건);
```

`while (조건)` 뒤에 세미콜론 `;`이 붙는 점이 `while` 문과 다릅니다. 빠뜨리면 빌드 오류가 납니다.

실행 순서는 다음과 같습니다.

1. 본문을 실행합니다.
2. 조건을 검사합니다.
3. 참이면 1번으로 돌아가고, 거짓이면 `do-while` 다음 문장으로 갑니다.

**흐름 그림**

```text
[시작]
   │
   ▼
┌─▶ [본문] 실행
│      │
│      ▼
│   [검사] 조건 ? ── 거짓 ──▶ 반복을 빠져나가 다음 문장으로
│      │ 참
└──────┘  다시 본문으로
```

**예제 1**: 조건이 처음부터 거짓일 때 두 반복문을 비교합니다.

```c
#include <stdio.h>

int main(void)
{
    int n = 10;

    while (n < 5)
    {
        printf("while 본문 실행\n");
    }

    do
    {
        printf("do-while 본문 실행\n");
    } while (n < 5);

    printf("끝\n");
    return 0;
}
```

**실행 결과**

```text
do-while 본문 실행
끝
```

**결과가 보여 주는 것**

- `n`은 10이라 `n < 5`는 처음부터 거짓입니다.
- `while`은 조건부터 보므로 본문을 한 번도 실행하지 않았습니다. 출력에 `while 본문 실행`이 없습니다.
- `do-while`은 본문부터 실행하므로 한 번 출력한 뒤, 조건이 거짓이라 끝났습니다.

**예제 2**: 올바른 값이 들어올 때까지 다시 입력받습니다. 입력은 최소 한 번은 받아야 하므로 `do-while`이 잘 맞습니다. `scanf`를 쓰는 예제는 Chapter 06에서처럼 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int num;

    do
    {
        printf("1부터 5 사이의 숫자: ");
        scanf("%d", &num);
    } while (num < 1 || num > 5);

    printf("입력한 숫자는 %d입니다.\n", num);
    return 0;
}
```

**실행 결과** (7, 0, 3을 차례로 입력)

```text
1부터 5 사이의 숫자: 7
1부터 5 사이의 숫자: 0
1부터 5 사이의 숫자: 3
입력한 숫자는 3입니다.
```

**결과가 보여 주는 것**

- 7은 `num > 5`가 참이라 조건 전체가 참입니다. 그래서 다시 묻습니다.
- 0은 `num < 1`이 참이라 다시 묻습니다.
- 3은 두 비교가 모두 거짓이라 조건 전체가 거짓이 되고, 반복이 끝납니다.
- `while`로 쓰면 첫 검사 전에 `num`에 값이 없어서, 반복 앞에 `scanf`를 한 번 더 적어야 합니다. `do-while`은 그럴 필요가 없습니다.

### 08-5 `for` 문

**`for`**는 반복의 세 재료인 준비, 검사, 변화를 괄호 안 한 줄에 모아 적는 반복문입니다. 몇 번 반복할지 정해져 있을 때 가장 많이 씁니다.

```c
for (초기식; 조건식; 증감식)
{
    본문
}
```

- **초기식**: 반복을 시작할 때 **딱 한 번** 실행합니다. 예: `i = 1`
- **조건식**: 매 회차 본문 전에 검사합니다. 거짓이면 반복이 끝납니다. 예: `i <= 10`
- **증감식**: 매 회차 본문이 끝난 뒤 실행합니다. 예: `i++`

괄호 안의 세 칸은 세미콜론 `;` 두 개로 나눕니다. 반복 변수 이름으로는 관습적으로 `i`를 많이 씁니다.

**흐름 그림** (동그라미 숫자는 실행 순서)

```text
① [초기식] i = 1    ← 처음 한 번만
   │
   ▼
┌─▶ ② [조건식] i <= 10 ? ── 거짓 ──▶ 반복을 빠져나가 다음 문장으로
│      │ 참
│      ▼
│   ③ [본문] 실행
│      │
│      ▼
│   ④ [증감식] i++
│      │
└──────┘  다시 ②로
```

실행 순서를 줄 세우면 ① → ② → ③ → ④ → ② → ③ → ④ → ... → ② 거짓, 끝입니다. 초기식 ①은 처음 한 번뿐이고, 증감식 ④는 본문 ③ **다음에** 실행된다는 점이 중요합니다.

**예제**: 1부터 10까지 더합니다.

```c
#include <stdio.h>

int main(void)
{
    int sum = 0;
    int i;

    for (i = 1; i <= 10; i++)
    {
        sum += i;
        printf("i = %d, sum = %d\n", i, sum);
    }

    printf("1부터 10까지의 합: %d\n", sum);
    printf("반복이 끝난 뒤 i = %d\n", i);
    return 0;
}
```

**실행 결과**

```text
i = 1, sum = 1
i = 2, sum = 3
i = 3, sum = 6
i = 4, sum = 10
i = 5, sum = 15
i = 6, sum = 21
i = 7, sum = 28
i = 8, sum = 36
i = 9, sum = 45
i = 10, sum = 55
1부터 10까지의 합: 55
반복이 끝난 뒤 i = 11
```

**결과가 보여 주는 것**

- `sum`은 0에서 시작해 매 회차 `i`만큼 커집니다. 합을 구할 때는 합을 담을 변수를 반복 **밖에서** 0으로 초기화해 두어야 합니다. 반복 안에서 `int sum = 0;`을 하면 회차마다 0으로 돌아갑니다.
- 마지막 회차에서 `i`가 10일 때 본문을 실행하고, 증감식으로 11이 된 뒤 `11 <= 10`이 거짓이라 끝났습니다. 그래서 반복 뒤 `i`는 11입니다.

**증감식 바꾸기**: 증감식에는 `i++`뿐 아니라 반복 변수를 바꾸는 어떤 식이든 올 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int i;

    printf("2씩 커지기: ");
    for (i = 1; i <= 9; i += 2)
    {
        printf("%d ", i);
    }
    printf("\n");

    printf("1씩 작아지기: ");
    for (i = 5; i >= 1; i--)
    {
        printf("%d ", i);
    }
    printf("\n");

    printf("0부터 3번: ");
    for (i = 0; i < 3; i++)
    {
        printf("%d ", i);
    }
    printf("\n");

    return 0;
}
```

**실행 결과**

```text
2씩 커지기: 1 3 5 7 9
1씩 작아지기: 5 4 3 2 1
0부터 3번: 0 1 2
```

**결과가 보여 주는 것**

- `i += 2`는 `i`를 2씩 키웁니다. 1, 3, 5, 7, 9 다음 11은 `11 <= 9`가 거짓이라 출력되지 않습니다.
- 거꾸로 셀 때는 초기식을 큰 값으로, 조건식을 `>=`로, 증감식을 `i--`로 바꿉니다.
- `for (i = 0; i < 3; i++)`는 0, 1, 2로 정확히 3번 돕니다. "n번 반복"을 `for (i = 0; i < n; i++)`로 적는 경우가 많으니 눈에 익혀 둡니다.

### 08-6 세 반복문 비교

같은 일, 1부터 5까지 출력하기를 세 반복문으로 각각 해 봅니다.

```c
#include <stdio.h>

int main(void)
{
    int i;

    printf("while   : ");
    i = 1;
    while (i <= 5)
    {
        printf("%d ", i);
        i++;
    }
    printf("\n");

    printf("do-while: ");
    i = 1;
    do
    {
        printf("%d ", i);
        i++;
    } while (i <= 5);
    printf("\n");

    printf("for     : ");
    for (i = 1; i <= 5; i++)
    {
        printf("%d ", i);
    }
    printf("\n");

    return 0;
}
```

**실행 결과**

```text
while   : 1 2 3 4 5
do-while: 1 2 3 4 5
for     : 1 2 3 4 5
```

세 재료가 각각 어디에 적혀 있는지 표로 맞춰 보면 다음과 같습니다.

| 재료 | `while` | `do-while` | `for` |
|---|---|---|---|
| 준비 `i = 1` | 반복문 위 | 반복문 위 | 괄호 첫 칸 |
| 검사 `i <= 5` | 맨 앞 `while (...)` | 맨 끝 `while (...);` | 괄호 둘째 칸 |
| 변화 `i++` | 본문 안 | 본문 안 | 괄호 셋째 칸 |

세 반복문의 차이와 쓰임은 다음과 같습니다.

| | `while` | `do-while` | `for` |
|---|---|---|---|
| 조건 검사 시점 | 본문 전 | 본문 후 | 본문 전 |
| 최소 실행 횟수 | 0번 | 1번 | 0번 |
| 잘 맞는 상황 | 끝나는 시점이 입력이나 상태에 달려 있을 때 | 일단 한 번은 해야 할 때(입력받기, 메뉴) | 반복 횟수나 범위가 정해져 있을 때 |

### 08-7 무한 루프

**무한 루프**는 조건이 영원히 거짓이 되지 않아서 끝나지 않는 반복입니다. 가장 흔한 원인은 변화 재료를 빠뜨리는 것입니다.

```c
#include <stdio.h>

int main(void)
{
    int count = 1;

    while (count <= 5)
    {
        printf("%d번째: 안녕하세요\n", count);
    }

    return 0;
}
```

**실행 결과** (끝없이 이어지므로 앞부분만)

```text
1번째: 안녕하세요
1번째: 안녕하세요
1번째: 안녕하세요
1번째: 안녕하세요
...
```

같은 줄이 멈추지 않고 계속 출력됩니다. `count++`가 없어서 `count`가 영원히 1이고, `1 <= 5`는 언제나 참이기 때문입니다. 실행 중인 프로그램은 콘솔 창을 클릭한 뒤 `Ctrl + C`를 누르거나 콘솔 창을 닫으면 멈춥니다.

**세미콜론 실수**: `while (조건)` 바로 뒤에 `;`을 붙여도 무한 루프가 됩니다.

```c
int count = 1;

while (count <= 5);
{
    printf("%d번째: 안녕하세요\n", count);
    count++;
}
```

`;` 하나가 "아무것도 안 하는 본문"이 되어, 컴퓨터는 아무것도 안 하면서 `count <= 5`만 계속 검사합니다. 아래 중괄호는 반복과 상관없는 블록이 됩니다. 화면에는 아무것도 나오지 않고 프로그램이 멈춘 것처럼 보입니다. `;`은 `do-while`의 끝에만 붙입니다.

**일부러 만드는 무한 루프**: C의 조건은 값이 0이면 거짓, 0이 아니면 참입니다. 그래서 `while (1)`은 조건이 항상 참인, 일부러 만든 무한 루프입니다. "언제 끝날지 반복 안에서 정하겠다"는 뜻으로 씁니다. 이런 반복은 본문 안에서 `break`로 끝냅니다.

### 08-8 `break`

**`break`**는 자신을 감싸고 있는 가장 가까운 반복문을 그 자리에서 즉시 끝냅니다. 본문의 남은 문장도, 조건 검사도 하지 않고 반복문 다음 문장으로 갑니다. Chapter 07에서 `switch`를 빠져나갈 때 쓰던 `break`와 같은 단어이고, 반복문 안에서는 반복을 빠져나갑니다.

**흐름 그림**

```text
┌─▶ [검사] 조건 ? ── 거짓 ──▶ 반복문 다음 문장으로
│      │ 참
│      ▼
│   [본문 앞부분]
│      │
│   if (끝낼 조건) ── 참 ──▶ break ──▶ 남은 본문과 검사를 건너뛰고 반복문 다음 문장으로
│      │ 거짓
│      ▼
│   [본문 뒷부분]
│      │
└──────┘  다시 검사로
```

**예제 1**: 0을 입력할 때까지 숫자를 받아 더합니다. 몇 번 입력할지 모르므로 `while (1)`과 `break`를 함께 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int num;
    int sum = 0;

    while (1)
    {
        printf("숫자 입력(0이면 끝): ");
        scanf("%d", &num);

        if (num == 0)
        {
            break;
        }

        sum += num;
    }

    printf("합계: %d\n", sum);
    return 0;
}
```

**실행 결과** (3, 5, 10, 0을 차례로 입력)

```text
숫자 입력(0이면 끝): 3
숫자 입력(0이면 끝): 5
숫자 입력(0이면 끝): 10
숫자 입력(0이면 끝): 0
합계: 18
```

**결과가 보여 주는 것**

- 3, 5, 10은 `if`가 거짓이라 `sum += num;`까지 실행되어 합이 18이 됩니다.
- 0을 넣으면 `break`가 실행되어 `sum += num;`을 건너뛰고 곧바로 `printf("합계...")`로 갑니다.

**예제 2**: `for` 안에서 원하는 값을 찾으면 바로 멈춥니다. 6과 8의 공배수 중 가장 작은 수를 찾습니다.

```c
#include <stdio.h>

int main(void)
{
    int i;

    for (i = 1; i <= 100; i++)
    {
        if (i % 6 == 0 && i % 8 == 0)
        {
            printf("6과 8의 공배수 중 가장 작은 수: %d\n", i);
            break;
        }
    }

    printf("멈춘 곳의 i = %d\n", i);
    return 0;
}
```

**실행 결과**

```text
6과 8의 공배수 중 가장 작은 수: 24
멈춘 곳의 i = 24
```

**결과가 보여 주는 것**

- 조건식은 `i <= 100`이지만 24에서 `break`로 끝났습니다. 48, 72, 96은 출력되지 않습니다.
- `break`로 끝나면 증감식도 실행되지 않으므로 `i`는 25가 아니라 24입니다.

### 08-9 `continue`

**`continue`**는 이번 회차에서 본문의 남은 부분을 건너뛰고 다음 회차로 넘어갑니다. 반복 자체는 끝나지 않습니다. `while`과 `do-while`에서는 조건 검사로, `for`에서는 증감식으로 갑니다.

**흐름 그림** (`for` 기준)

```text
① [초기식]
   │
   ▼
┌─▶ ② [조건식] ── 거짓 ──▶ 반복을 빠져나가 다음 문장으로
│      │ 참
│      ▼
│   [본문 앞부분]
│      │
│   if (건너뛸 조건) ── 참 ──▶ continue ──▶ 본문 뒷부분을 건너뛰고 ④로
│      │ 거짓
│      ▼
│   [본문 뒷부분]
│      │
│      ▼
│   ④ [증감식]
│      │
└──────┘  다시 ②로
```

**예제**: 1부터 10까지 출력하되 3의 배수는 건너뜁니다.

```c
#include <stdio.h>

int main(void)
{
    int i;

    for (i = 1; i <= 10; i++)
    {
        if (i % 3 == 0)
        {
            continue;
        }
        printf("%d ", i);
    }
    printf("\n");

    return 0;
}
```

**실행 결과**

```text
1 2 4 5 7 8 10
```

**결과가 보여 주는 것**

- `i`가 3, 6, 9일 때는 `continue`가 `printf`를 건너뛰었습니다.
- 반복은 끝나지 않고 다음 값 4, 7, 10으로 계속 갔습니다. `break`였다면 3에서 끝나 `1 2`만 나왔을 것입니다.

**`while`에서 `continue`를 쓸 때 주의할 점**: `while`은 변화 문장이 본문 안에 있습니다. `continue`가 변화 문장을 건너뛰면 무한 루프가 됩니다.

```c
int i = 1;

while (i <= 10)
{
    if (i % 3 == 0)
    {
        continue;    // i가 3일 때 i++를 건너뛰어 i가 영원히 3
    }
    printf("%d ", i);
    i++;
}
```

이 코드는 `1 2 `를 출력한 뒤 멈춘 것처럼 보입니다. `i`가 3에서 더 이상 바뀌지 않기 때문입니다. 변화 문장을 `continue`보다 앞으로 옮기면 해결됩니다.

```c
#include <stdio.h>

int main(void)
{
    int i = 0;

    while (i < 10)
    {
        i++;
        if (i % 3 == 0)
        {
            continue;
        }
        printf("%d ", i);
    }
    printf("\n");

    return 0;
}
```

**실행 결과**

```text
1 2 4 5 7 8 10
```

`i`를 0에서 시작해 본문 맨 앞에서 먼저 1 늘리므로, 본문에서 쓰는 `i`는 1부터 10까지입니다.

### 08-10 중첩 반복문

반복문의 본문에는 어떤 문장이든 올 수 있고, 반복문도 올 수 있습니다. 반복문 안에 반복문이 있는 것을 **중첩 반복문**이라고 합니다. 바깥 반복이 한 회차 돌 때마다 안쪽 반복은 처음부터 끝까지 전부 돕니다. 시계의 시침과 분침을 떠올리면 됩니다. 시침이 한 칸 갈 때 분침은 한 바퀴를 다 돕니다.

**예제 1**: 바깥 3번, 안쪽 2번 반복하며 두 반복 변수를 출력합니다. 안쪽 반복 변수는 보통 `j`라고 짓습니다.

```c
#include <stdio.h>

int main(void)
{
    int i;
    int j;

    for (i = 1; i <= 3; i++)
    {
        for (j = 1; j <= 2; j++)
        {
            printf("i = %d, j = %d\n", i, j);
        }
    }

    return 0;
}
```

**실행 결과**

```text
i = 1, j = 1
i = 1, j = 2
i = 2, j = 1
i = 2, j = 2
i = 3, j = 1
i = 3, j = 2
```

**흐름 그림**

```text
바깥 i = 1 ─┬─ 안쪽 j = 1  출력
            └─ 안쪽 j = 2  출력   (j가 3이 되어 안쪽 끝 → i++)
바깥 i = 2 ─┬─ 안쪽 j = 1  출력   (안쪽 for가 새로 시작해 j가 다시 1)
            └─ 안쪽 j = 2  출력
바깥 i = 3 ─┬─ 안쪽 j = 1  출력
            └─ 안쪽 j = 2  출력   (i가 4가 되어 바깥도 끝)
```

**결과가 보여 주는 것**

- `i`가 한 값일 때 `j`는 1, 2를 모두 돕니다. `printf`는 모두 3 × 2 = 6번 실행되었습니다.
- 안쪽 `for`는 바깥 회차마다 새로 시작하므로 초기식 `j = 1`도 그때마다 실행됩니다. 그래서 `j`가 매번 1부터 다시 셉니다.

**예제 2**: 구구단 2단부터 9단까지를 한 단에 한 줄씩 출력합니다. 바깥 반복은 단, 안쪽 반복은 곱하는 수입니다. `%3d`는 Chapter 06에서 배운 폭 지정으로, 숫자를 3칸에 오른쪽 정렬해서 줄을 맞춥니다.

```c
#include <stdio.h>

int main(void)
{
    int dan;
    int i;

    for (dan = 2; dan <= 9; dan++)
    {
        printf("%d단:", dan);
        for (i = 1; i <= 9; i++)
        {
            printf("%3d", dan * i);
        }
        printf("\n");
    }

    return 0;
}
```

**실행 결과**

```text
2단:  2  4  6  8 10 12 14 16 18
3단:  3  6  9 12 15 18 21 24 27
4단:  4  8 12 16 20 24 28 32 36
5단:  5 10 15 20 25 30 35 40 45
6단:  6 12 18 24 30 36 42 48 54
7단:  7 14 21 28 35 42 49 56 63
8단:  8 16 24 32 40 48 56 64 72
9단:  9 18 27 36 45 54 63 72 81
```

**결과가 보여 주는 것**

- 바깥 반복이 8번(2단부터 9단까지) 돌아서 8줄이 나왔습니다.
- 한 줄 안의 숫자 9개는 안쪽 반복이 9번 돌며 출력한 것입니다.
- `printf("\n");`은 안쪽 반복이 끝난 **뒤**, 바깥 반복 안에 있습니다. 그래서 한 단을 다 출력한 뒤에 한 번씩 줄이 바뀝니다.

### 08-11 별로 사각형 그리기

중첩 반복문으로 `*`을 찍어 모양을 만들 수 있습니다. 이런 연습을 흔히 **별찍기**라고 합니다. 바깥 반복은 **줄**, 안쪽 반복은 **한 줄에 찍을 별**을 맡습니다. 반복 변수 이름도 줄은 `row`, 칸은 `col`로 지으면 읽기 쉽습니다.

**예제**: 3줄, 한 줄에 별 5개인 사각형을 출력합니다.

```c
#include <stdio.h>

int main(void)
{
    int row;
    int col;

    for (row = 1; row <= 3; row++)
    {
        for (col = 1; col <= 5; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

**실행 결과**

```text
*****
*****
*****
```

**결과가 보여 주는 것**

- 안쪽 반복이 별 5개를 한 줄에 붙여 찍습니다.
- 안쪽 반복이 끝나면 `printf("\n");`으로 줄을 바꿉니다.
- 바깥 반복이 이 일을 3번 해서 3줄이 됩니다.

**`\n`의 위치가 중요합니다.** `printf("\n");`을 빠뜨리면 줄이 바뀌지 않아 별 15개가 한 줄에 이어집니다.

```text
***************
```

반대로 `printf("\n");`을 안쪽 반복 안, `printf("*");` 바로 아래에 넣으면 별을 하나 찍을 때마다 줄이 바뀌어 별 하나짜리 줄이 15줄 나옵니다. 별찍기에서 모양이 이상하면 가장 먼저 `\n`이 어느 반복 안에 있는지 확인합니다.

### 08-12 줄마다 별 개수가 다른 모양

사각형은 모든 줄의 별 개수가 같았습니다. 삼각형처럼 줄마다 개수가 다르면, 안쪽 반복의 조건식에 바깥 반복 변수 `row`를 넣습니다.

모양을 만들기 전에 **줄 번호와 개수의 관계를 표로** 적으면 조건식이 바로 보입니다. 아래 직각삼각형을 예로 듭니다.

```text
*
**
***
****
```

| 줄 번호 `row` | 별 개수 |
|---|---|
| 1 | 1 |
| 2 | 2 |
| 3 | 3 |
| 4 | 4 |

별 개수가 줄 번호와 같으므로, 안쪽 반복은 `col`이 1부터 `row`까지 돌면 됩니다.

```c
#include <stdio.h>

int main(void)
{
    int row;
    int col;

    for (row = 1; row <= 4; row++)
    {
        for (col = 1; col <= row; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

**실행 결과**

```text
*
**
***
****
```

**결과가 보여 주는 것**

- `row`가 1이면 안쪽 조건식은 `col <= 1`이라 별 1개, `row`가 4이면 `col <= 4`라 별 4개를 찍었습니다.
- 안쪽 반복의 횟수가 바깥 반복 변수에 따라 달라지면 모양이 바뀝니다.

별 앞에 빈칸이 필요한 모양(오른쪽 정렬, 피라미드)도 같은 방법으로 만듭니다. 표에 **공백 개수** 칸을 하나 더 만들고, 한 줄 안에서 공백을 찍는 반복 `printf(" ");`을 먼저, 별을 찍는 반복을 그다음에 둡니다. 줄바꿈은 두 반복이 모두 끝난 뒤에 합니다.

## 연습문제

### 쉬움

#### 1. 인사 다섯 번

`while` 문으로 `Hello, C!`를 다섯 줄 출력하세요.

**입력 예**: 없음

**출력 예**

```text
Hello, C!
Hello, C!
Hello, C!
Hello, C!
Hello, C!
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int count = 1;

    while (count <= 5)
    {
        printf("Hello, C!\n");
        count++;
    }

    return 0;
}
```

`count`가 1, 2, 3, 4, 5일 때 출력하고, 6이 되면 조건이 거짓이라 끝납니다.

</details>

#### 2. 1부터 10까지 출력

`for` 문으로 1부터 10까지 한 줄에 빈칸을 두고 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1 2 3 4 5 6 7 8 9 10
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int i;

    for (i = 1; i <= 10; i++)
    {
        printf("%d ", i);
    }
    printf("\n");

    return 0;
}
```

줄바꿈은 반복이 끝난 뒤 한 번만 합니다. 반복 안에 `\n`을 넣으면 숫자가 한 줄에 하나씩 나옵니다.

</details>

#### 3. 카운트다운

10부터 1까지 거꾸로 출력한 뒤, 다음 줄에 `발사!`를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
10 9 8 7 6 5 4 3 2 1
발사!
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int i;

    for (i = 10; i >= 1; i--)
    {
        printf("%d ", i);
    }
    printf("\n발사!\n");

    return 0;
}
```

초기식은 10, 조건식은 `i >= 1`, 증감식은 `i--`입니다.

</details>

#### 4. 입력한 횟수만큼 반복

정수 `n`을 입력받아 `1번째 반복`부터 `n번째 반복`까지 한 줄씩 출력하세요.

**입력 예**

```text
3
```

**출력 예**

```text
1번째 반복
2번째 반복
3번째 반복
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int i;

    scanf("%d", &n);

    for (i = 1; i <= n; i++)
    {
        printf("%d번째 반복\n", i);
    }

    return 0;
}
```

조건식에 숫자 대신 변수 `n`을 쓰면 실행할 때마다 반복 횟수가 달라집니다.

</details>

#### 5. 별 한 줄

정수 `n`을 입력받아 별 `*`을 `n`개 한 줄로 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
*******
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int i;

    scanf("%d", &n);

    for (i = 1; i <= n; i++)
    {
        printf("*");
    }
    printf("\n");

    return 0;
}
```

별은 반복 안에서 하나씩 붙여 찍고, 줄바꿈은 반복이 끝난 뒤에 한 번 합니다.

</details>

#### 6. 짝수만 출력

정수 `n`을 입력받아 1부터 `n`까지의 짝수를 한 줄에 출력하세요.

**입력 예**

```text
10
```

**출력 예**

```text
2 4 6 8 10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int i;

    scanf("%d", &n);

    for (i = 2; i <= n; i += 2)
    {
        printf("%d ", i);
    }
    printf("\n");

    return 0;
}
```

2에서 시작해 2씩 키우면 짝수만 지나갑니다. `for (i = 1; i <= n; i++)` 안에서 `if (i % 2 == 0)`일 때만 출력해도 같은 결과입니다.

</details>

#### 7. 구구단 한 단

단을 입력받아 그 단의 구구단을 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
7 x 1 = 7
7 x 2 = 14
7 x 3 = 21
7 x 4 = 28
7 x 5 = 35
7 x 6 = 42
7 x 7 = 49
7 x 8 = 56
7 x 9 = 63
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int dan;
    int i;

    scanf("%d", &dan);

    for (i = 1; i <= 9; i++)
    {
        printf("%d x %d = %d\n", dan, i, dan * i);
    }

    return 0;
}
```

단은 고정이고 곱하는 수 `i`만 1부터 9까지 바뀝니다.

</details>

#### 8. 1부터 100까지의 합

1부터 100까지 더한 값을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1부터 100까지의 합: 5050
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int sum = 0;
    int i;

    for (i = 1; i <= 100; i++)
    {
        sum += i;
    }

    printf("1부터 100까지의 합: %d\n", sum);
    return 0;
}
```

합을 담을 `sum`은 반복 밖에서 0으로 초기화하고, 결과는 반복이 끝난 뒤 한 번만 출력합니다.

</details>

#### 9. 1부터 n까지의 합

정수 `n`을 입력받아 1부터 `n`까지의 합을 출력하세요.

**입력 예**

```text
10
```

**출력 예**

```text
1부터 10까지의 합: 55
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int sum = 0;
    int i;

    scanf("%d", &n);

    for (i = 1; i <= n; i++)
    {
        sum += i;
    }

    printf("1부터 %d까지의 합: %d\n", n, sum);
    return 0;
}
```

8번 문제의 100을 변수 `n`으로 바꾼 것입니다.

</details>

#### 10. 팩토리얼

정수 `n`을 입력받아 `n!`(1부터 `n`까지 모두 곱한 값)을 출력하세요. `n`은 1 이상 12 이하라고 가정합니다.

**입력 예**

```text
5
```

**출력 예**

```text
5! = 120
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int result = 1;
    int i;

    scanf("%d", &n);

    for (i = 1; i <= n; i++)
    {
        result *= i;
    }

    printf("%d! = %d\n", n, result);
    return 0;
}
```

곱을 담을 변수는 0이 아니라 1로 초기화합니다. 0에서 시작하면 무엇을 곱해도 0입니다. 1 × 2 × 3 × 4 × 5 = 120입니다.

</details>

#### 11. 3의 배수 개수

정수 `n`을 입력받아 1부터 `n`까지의 수 중 3의 배수가 몇 개인지 출력하세요.

**입력 예**

```text
20
```

**출력 예**

```text
3의 배수 개수: 6
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int count = 0;
    int i;

    scanf("%d", &n);

    for (i = 1; i <= n; i++)
    {
        if (i % 3 == 0)
        {
            count++;
        }
    }

    printf("3의 배수 개수: %d\n", count);
    return 0;
}
```

조건에 맞을 때만 `count`를 1 늘립니다. 20까지의 3의 배수는 3, 6, 9, 12, 15, 18로 6개입니다.

</details>

#### 12. 짝수의 합과 홀수의 합

정수 `n`을 입력받아 1부터 `n`까지의 짝수의 합과 홀수의 합을 각각 출력하세요.

**입력 예**

```text
10
```

**출력 예**

```text
짝수의 합: 30
홀수의 합: 25
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int evenSum = 0;
    int oddSum = 0;
    int i;

    scanf("%d", &n);

    for (i = 1; i <= n; i++)
    {
        if (i % 2 == 0)
        {
            evenSum += i;
        }
        else
        {
            oddSum += i;
        }
    }

    printf("짝수의 합: %d\n", evenSum);
    printf("홀수의 합: %d\n", oddSum);
    return 0;
}
```

2 + 4 + 6 + 8 + 10 = 30, 1 + 3 + 5 + 7 + 9 = 25입니다.

</details>

#### 13. 0이 나올 때까지 개수와 합계

0을 입력할 때까지 정수를 계속 입력받아, 0을 뺀 입력한 수의 개수와 합계를 출력하세요.

**실행 예** (4, 7, 2, 0을 차례로 입력)

```text
숫자 입력(0이면 끝): 4
숫자 입력(0이면 끝): 7
숫자 입력(0이면 끝): 2
숫자 입력(0이면 끝): 0
입력한 수의 개수: 3
합계: 13
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int num;
    int count = 0;
    int sum = 0;

    while (1)
    {
        printf("숫자 입력(0이면 끝): ");
        scanf("%d", &num);

        if (num == 0)
        {
            break;
        }

        count++;
        sum += num;
    }

    printf("입력한 수의 개수: %d\n", count);
    printf("합계: %d\n", sum);
    return 0;
}
```

0이 들어오면 `break`가 `count++`와 `sum += num`을 건너뛰므로 0은 개수에 들어가지 않습니다.

</details>

#### 14. 비밀번호 확인

비밀번호 `1234`를 맞힐 때까지 계속 입력받으세요. 틀리면 `틀렸습니다.`, 맞히면 `통과!`를 출력합니다. `do-while`을 사용하세요.

**실행 예** (1111, 4321, 1234를 차례로 입력)

```text
비밀번호: 1111
틀렸습니다.
비밀번호: 4321
틀렸습니다.
비밀번호: 1234
통과!
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int pw;

    do
    {
        printf("비밀번호: ");
        scanf("%d", &pw);

        if (pw != 1234)
        {
            printf("틀렸습니다.\n");
        }
    } while (pw != 1234);

    printf("통과!\n");
    return 0;
}
```

비밀번호는 최소 한 번 물어야 하므로 `do-while`이 맞습니다. 맞히면 `if`도 거짓, 반복 조건도 거짓이 되어 `통과!`로 갑니다.

</details>

#### 15. 5의 배수 건너뛰기

1부터 20까지 출력하되 5의 배수는 `continue`로 건너뛰세요.

**입력 예**: 없음

**출력 예**

```text
1 2 3 4 6 7 8 9 11 12 13 14 16 17 18 19
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int i;

    for (i = 1; i <= 20; i++)
    {
        if (i % 5 == 0)
        {
            continue;
        }
        printf("%d ", i);
    }
    printf("\n");

    return 0;
}
```

5, 10, 15, 20에서는 `continue`가 `printf`를 건너뛰고 증감식 `i++`로 갑니다.

</details>

### 보통

#### 16. 구구단 범위 출력

두 정수 `start`, `end`를 입력받아 `start`단부터 `end`단까지 구구단을 출력하세요. 각 단 앞에 `[N단]`을 출력하고, 각 단의 마지막 줄 뒤에는 빈 줄을 하나 출력합니다. `start`는 `end`보다 작거나 같다고 가정합니다.

**입력 예**

```text
3 4
```

**출력 예**

```text
[3단]
3 x 1 = 3
3 x 2 = 6
3 x 3 = 9
3 x 4 = 12
3 x 5 = 15
3 x 6 = 18
3 x 7 = 21
3 x 8 = 24
3 x 9 = 27

[4단]
4 x 1 = 4
4 x 2 = 8
4 x 3 = 12
4 x 4 = 16
4 x 5 = 20
4 x 6 = 24
4 x 7 = 28
4 x 8 = 32
4 x 9 = 36
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int start;
    int end;
    int dan;
    int i;

    scanf("%d %d", &start, &end);

    for (dan = start; dan <= end; dan++)
    {
        printf("[%d단]\n", dan);
        for (i = 1; i <= 9; i++)
        {
            printf("%d x %d = %d\n", dan, i, dan * i);
        }
        printf("\n");
    }

    return 0;
}
```

7번 문제의 한 단 출력을 바깥 반복으로 감쌌습니다. 바깥 반복의 시작과 끝을 입력값으로 정합니다.

</details>

#### 17. 별 사각형

줄 수와 한 줄의 별 개수를 입력받아 별 사각형을 출력하세요.

**입력 예**

```text
3 6
```

**출력 예**

```text
******
******
******
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int rows;
    int cols;
    int row;
    int col;

    scanf("%d %d", &rows, &cols);

    for (row = 1; row <= rows; row++)
    {
        for (col = 1; col <= cols; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

바깥 반복은 줄 수 `rows`만큼, 안쪽 반복은 별 개수 `cols`만큼 돕니다.

</details>

#### 18. 별 직각삼각형

정수 `n`을 입력받아 `n`줄짜리 직각삼각형을 출력하세요.

**입력 예**

```text
5
```

**출력 예**

```text
*
**
***
****
*****
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= row; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

| `row` | 별 개수 |
|---|---|
| 1 | 1 |
| 2 | 2 |
| `row` | `row` |

별 개수가 줄 번호와 같으므로 안쪽 조건식이 `col <= row`입니다.

</details>

#### 19. 숫자 직각삼각형

정수 `n`을 입력받아 각 줄에 1부터 그 줄 번호까지의 숫자를 붙여서 출력하세요.

**입력 예**

```text
4
```

**출력 예**

```text
1
12
123
1234
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= row; col++)
        {
            printf("%d", col);
        }
        printf("\n");
    }

    return 0;
}
```

18번과 모양은 같고, 별 대신 안쪽 반복 변수 `col`을 출력합니다. `col`은 줄마다 1부터 다시 세므로 매 줄이 1로 시작합니다.

</details>

#### 20. 별 역삼각형

정수 `n`을 입력받아 별이 한 줄에 하나씩 줄어드는 역삼각형을 출력하세요.

**입력 예**

```text
5
```

**출력 예**

```text
*****
****
***
**
*
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= n - row + 1; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

`n`이 5일 때의 표입니다.

| `row` | 별 개수 |
|---|---|
| 1 | 5 |
| 2 | 4 |
| 3 | 3 |
| 4 | 2 |
| 5 | 1 |

줄 번호와 별 개수를 더하면 항상 6, 즉 `n + 1`입니다. 그래서 별 개수는 `n - row + 1`입니다. 바깥 반복을 `for (row = n; row >= 1; row--)`로 거꾸로 돌리고 안쪽을 `col <= row`로 두어도 같은 모양이 나옵니다.

</details>

#### 21. 오른쪽 정렬 직각삼각형

정수 `n`을 입력받아 별이 오른쪽에 맞춰진 직각삼각형을 출력하세요. 별 앞은 빈칸으로 채웁니다.

**입력 예**

```text
4
```

**출력 예**

```text
   *
  **
 ***
****
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= n - row; col++)
        {
            printf(" ");
        }
        for (col = 1; col <= row; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

`n`이 4일 때의 표입니다.

| `row` | 공백 개수 | 별 개수 |
|---|---|---|
| 1 | 3 | 1 |
| 2 | 2 | 2 |
| 3 | 1 | 3 |
| 4 | 0 | 4 |

공백은 `n - row`개, 별은 `row`개입니다. 한 줄 안에서 공백 반복을 먼저, 별 반복을 그다음에 두고, 줄바꿈은 둘 다 끝난 뒤에 합니다. 4번째 줄은 공백 반복의 조건 `col <= 0`이 처음부터 거짓이라 공백을 하나도 찍지 않습니다.

</details>

#### 22. 홀수 개씩 늘어나는 별

정수 `n`을 입력받아 별이 1개, 3개, 5개처럼 2개씩 늘어나는 `n`줄을 출력하세요.

**입력 예**

```text
4
```

**출력 예**

```text
*
***
*****
*******
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= 2 * row - 1; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

| `row` | 별 개수 |
|---|---|
| 1 | 1 |
| 2 | 3 |
| 3 | 5 |
| 4 | 7 |

줄이 하나 늘 때 별은 2개 늘므로 `2 * row`에 가깝고, 실제 값은 그보다 1 작습니다. 그래서 별 개수는 `2 * row - 1`입니다.

</details>

### 어려움

#### 23. 피라미드

정수 `n`을 입력받아 `n`줄짜리 피라미드를 출력하세요.

**입력 예**

```text
4
```

**출력 예**

```text
   *
  ***
 *****
*******
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= n - row; col++)
        {
            printf(" ");
        }
        for (col = 1; col <= 2 * row - 1; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

`n`이 4일 때의 표입니다.

| `row` | 공백 개수 | 별 개수 |
|---|---|---|
| 1 | 3 | 1 |
| 2 | 2 | 3 |
| 3 | 1 | 5 |
| 4 | 0 | 7 |

공백은 21번처럼 `n - row`개, 별은 22번처럼 `2 * row - 1`개입니다. 두 문제의 반복을 한 줄 안에 이어 붙이면 피라미드가 됩니다.

</details>

#### 24. 역피라미드

정수 `n`을 입력받아 피라미드를 위아래로 뒤집은 모양을 출력하세요.

**입력 예**

```text
4
```

**출력 예**

```text
*******
 *****
  ***
   *
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= row - 1; col++)
        {
            printf(" ");
        }
        for (col = 1; col <= 2 * (n - row) + 1; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

`n`이 4일 때의 표입니다.

| `row` | 공백 개수 | 별 개수 |
|---|---|---|
| 1 | 0 | 7 |
| 2 | 1 | 5 |
| 3 | 2 | 3 |
| 4 | 3 | 1 |

공백은 줄 번호보다 1 작은 `row - 1`개입니다. 별은 7, 5, 3, 1로 2개씩 줄어듭니다. 남은 줄 수 `n - row`가 3, 2, 1, 0이므로 별 개수는 `2 * (n - row) + 1`입니다.

</details>

#### 25. 다이아몬드

정수 `n`을 입력받아 위쪽 절반이 `n`줄인 다이아몬드를 출력하세요. 전체 줄 수는 `2 * n - 1`줄입니다.

**입력 예**

```text
3
```

**출력 예**

```text
  *
 ***
*****
 ***
  *
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    int row;
    int col;

    scanf("%d", &n);

    // 위쪽: n줄짜리 피라미드
    for (row = 1; row <= n; row++)
    {
        for (col = 1; col <= n - row; col++)
        {
            printf(" ");
        }
        for (col = 1; col <= 2 * row - 1; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    // 아래쪽: 가장 긴 줄을 뺀 n - 1줄짜리 역피라미드
    for (row = 1; row <= n - 1; row++)
    {
        for (col = 1; col <= row; col++)
        {
            printf(" ");
        }
        for (col = 1; col <= 2 * (n - row) - 1; col++)
        {
            printf("*");
        }
        printf("\n");
    }

    return 0;
}
```

다이아몬드를 위쪽과 아래쪽 두 덩어리로 나눕니다. 위쪽은 23번 피라미드 그대로입니다. 아래쪽은 가운데 가장 긴 줄이 이미 찍혔으므로 그다음 줄부터 시작합니다. `n`이 3일 때 아래쪽 표입니다.

| `row` | 공백 개수 | 별 개수 |
|---|---|---|
| 1 | 1 | 3 |
| 2 | 2 | 1 |

공백은 `row`개, 별은 `2 * (n - row) - 1`개입니다. 24번 역피라미드와 비교하면 첫 줄을 건너뛴 만큼 공백은 1개 많고 별은 2개 적습니다.

</details>

---

[<< 이전 문서](./07-condition-branch.md) / [다음 문서 >>](./09-one-dimensional-array.md)

[상위 문서로 돌아가기](./README.md)
