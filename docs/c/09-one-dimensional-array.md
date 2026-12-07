# Chapter 09 배열과 반복문

## 학습 목표

- 반복문의 변수를 인덱스로 써서 배열의 모든 칸을 출력하고, `scanf`로 모든 칸을 채운다.
- `sizeof(a) / sizeof(a[0])`로 배열의 칸 개수를 구해 반복 횟수로 쓴다.
- 합계와 평균, 최댓값과 최솟값과 위치, 값 찾기, 개수 세기, 뒤집기, 복사, 이웃 비교를 반복문으로 작성한다.
- `'\0'`이 나올 때까지 반복해서 문자열의 길이를 세고, 대소문자를 바꾸고, 특정 글자를 센다.

## 본문

### 09-1 배열 복습

**배열**은 같은 자료형의 값 여러 개를 연속된 칸에 담고, 이름 하나로 다루는 변수입니다. 칸마다 붙은 번호를 **인덱스**라고 하며, 인덱스는 0부터 시작합니다.

```c
int scores[5] = { 80, 95, 70, 100, 65 };
```

- `int`: 칸 하나에 들어가는 값의 자료형입니다.
- `scores`: 배열의 이름입니다.
- `[5]`: 칸이 5개라는 뜻입니다.
- `{ 80, 95, 70, 100, 65 }`: 선언과 동시에 넣는 값입니다. 앞에서부터 0번 칸, 1번 칸 순서로 들어갑니다.

메모리에는 아래처럼 다섯 칸이 붙어서 놓입니다.

```text
인덱스     [0]   [1]   [2]   [3]   [4]
scores  |  80 |  95 |  70 | 100 |  65 |
```

칸 5개짜리 배열의 인덱스는 0, 1, 2, 3, 4입니다. 마지막 인덱스는 칸 개수보다 1 작습니다. 칸 하나는 `배열이름[인덱스]`로 읽고, 같은 모양으로 값을 바꿉니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = { 80, 95, 70, 100, 65 };

    printf("%d\n", scores[0]);
    printf("%d\n", scores[4]);
    scores[2] = 75;
    printf("%d\n", scores[2]);
    return 0;
}
```

**출력**

```text
80
65
75
```

**코드 해석**

- `scores[0]`은 첫 칸이라 `80`, `scores[4]`는 마지막 칸이라 `65`입니다.
- `scores[2] = 75;`는 2번 칸의 `70`을 `75`로 바꿉니다. 칸 하나는 보통의 `int` 변수처럼 대입할 수 있습니다.

초기화할 때 값을 칸 개수보다 적게 적으면, 값을 적지 않은 나머지 칸은 모두 `0`이 됩니다.

```c
#include <stdio.h>

int main(void)
{
    int a[5] = { 1, 2 };
    int count[5] = { 0 };

    printf("%d %d %d %d %d\n", a[0], a[1], a[2], a[3], a[4]);
    printf("%d %d %d %d %d\n", count[0], count[1], count[2], count[3], count[4]);
    return 0;
}
```

**출력**

```text
1 2 0 0 0
0 0 0 0 0
```

**코드 해석**

- `a`는 0번과 1번 칸에만 값을 적었으므로 나머지 세 칸이 `0`입니다.
- `count`처럼 `{ 0 }`만 적으면 모든 칸이 `0`으로 시작합니다. 개수를 세는 배열을 만들 때 이 모양을 씁니다(09-8).

크기를 비워 두고 `int scores[] = { 80, 95, 70 };`처럼 쓰면 적은 값의 개수(여기서는 3)가 칸 개수가 됩니다.

#### 인덱스 자리에 변수 넣기

대괄호 안에는 숫자뿐 아니라 정수 변수도 쓸 수 있습니다. 변수의 값이 곧 인덱스가 됩니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = { 80, 95, 70, 100, 65 };
    int i = 3;

    printf("%d\n", scores[i]);
    i = 1;
    printf("%d\n", scores[i]);
    return 0;
}
```

**출력**

```text
100
95
```

**코드 해석**

- 처음에 `i`가 `3`이므로 `scores[i]`는 `scores[3]`, 즉 `100`입니다.
- `i`를 `1`로 바꾸면 같은 `scores[i]`가 이번에는 `scores[1]`, 즉 `95`가 됩니다.

다섯 칸을 모두 출력하려면 `printf`를 다섯 줄 써야 합니다. 칸이 100개라면 100줄입니다. 그런데 인덱스에 변수를 넣을 수 있으므로, 반복문의 변수를 0부터 1씩 늘리며 `scores[i]`를 쓰면 몇 칸이든 같은 코드 몇 줄로 처리할 수 있습니다.

### 09-2 반복문으로 모든 칸 출력하기

배열의 칸을 처음부터 끝까지 하나씩 차례로 방문하는 것을 **순회**라고 합니다. 순회는 `for`로 씁니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = { 80, 95, 70, 100, 65 };
    int i;

    for (i = 0; i < 5; i++)
    {
        printf("scores[%d] = %d\n", i, scores[i]);
    }
    return 0;
}
```

**출력**

```text
scores[0] = 80
scores[1] = 95
scores[2] = 70
scores[3] = 100
scores[4] = 65
```

**코드 해석**

반복이 도는 순서를 표로 보면 아래와 같습니다.

| `i` | `i < 5` | 출력하는 칸 | 출력 |
|---|---|---|---|
| 0 | 참 | `scores[0]` | `scores[0] = 80` |
| 1 | 참 | `scores[1]` | `scores[1] = 95` |
| 2 | 참 | `scores[2]` | `scores[2] = 70` |
| 3 | 참 | `scores[3]` | `scores[3] = 100` |
| 4 | 참 | `scores[4]` | `scores[4] = 65` |
| 5 | 거짓 | 없음 | 반복 끝 |

- `i = 0`: 인덱스가 0부터 시작하므로 `i`도 0에서 시작합니다.
- `i < 5`: 칸이 5개면 마지막 인덱스는 4입니다. `i`가 5가 되는 순간 조건이 거짓이 되어 멈춥니다.
- `i++`: 다음 칸으로 넘어갑니다.

"칸이 N개인 배열은 `for (i = 0; i < N; i++)`로 돈다"는 모양을 그대로 외워 두면 됩니다.

#### 한 줄에 출력하기

값만 공백으로 구분해서 한 줄에 찍으려면, 반복문 안에서는 줄을 바꾸지 않고 반복이 끝난 뒤에 `\n`을 한 번 출력합니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = { 80, 95, 70, 100, 65 };
    int i;

    for (i = 0; i < 5; i++)
    {
        printf("%d ", scores[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
80 95 70 100 65
```

**코드 해석**

- `"%d "`는 값 뒤에 공백 하나를 붙여 출력합니다. 마지막 `65` 뒤에도 공백이 하나 찍히지만 화면에서는 보이지 않습니다.
- 반복문이 끝난 뒤의 `printf("\n");`가 줄을 바꿉니다. 이 줄을 반복문 안에 넣으면 값이 한 줄에 하나씩 나옵니다.

#### 자주 하는 실수: `<=`로 한 칸 더 돌기

조건을 `i <= 5`로 쓰면 `i`가 5일 때도 본문이 실행되어 `scores[5]`를 읽습니다. 칸 5개짜리 배열에 5번 칸은 없습니다. 이렇게 배열 밖의 칸을 읽거나 쓰는 것을 **범위 밖 접근**이라고 합니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = { 80, 95, 70, 100, 65 };
    int i;

    for (i = 0; i <= 5; i++)
    {
        printf("%d ", scores[i]);
    }
    printf("\n");
    return 0;
}
```

**출력 (Visual Studio 디버그 빌드의 예)**

```text
80 95 70 100 65 -858993460
```

**코드 해석**

- 다섯 값 뒤에 배열에 넣은 적이 없는 값이 하나 더 나옵니다. 배열 바로 뒤 메모리에 남아 있던 의미 없는 값(쓰레기값)입니다. 빌드 설정이나 컴퓨터에 따라 다른 값이 나올 수 있습니다.
- C는 인덱스가 범위 안인지 검사하지 않으므로 컴파일도 되고 실행도 됩니다. 그래서 더 위험합니다.
- 범위 밖에 값을 **쓰면**(`scores[5] = 0;`) 다른 변수의 메모리를 망가뜨립니다. Visual Studio 디버그 빌드에서는 프로그램이 끝날 때 `Run-Time Check Failure #2 - Stack around the variable 'scores' was corrupted.` 창이 뜹니다. 이 창이 보이면 반복문의 조건과 인덱스 계산을 확인해서 인덱스가 0부터 (칸 개수 - 1)까지만 쓰이도록 고칩니다.

### 09-3 배열 길이 구하기: `sizeof(a) / sizeof(a[0])`

반복 조건에 `i < 5`처럼 숫자를 직접 적으면, 배열에 값을 하나 더 넣었을 때 반복문의 숫자도 같이 고쳐야 합니다. 하나라도 빠뜨리면 마지막 칸을 놓치거나 범위 밖으로 나갑니다. 칸 개수를 코드가 직접 계산하게 하면 이 문제가 없어집니다.

`sizeof`는 자료형이나 변수가 차지하는 바이트 수를 구하는 연산자입니다. 배열에 쓰면 배열 전체의 바이트 수가 나옵니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[5] = { 80, 95, 70, 100, 65 };

    printf("%zu\n", sizeof(scores));
    printf("%zu\n", sizeof(scores[0]));
    printf("%zu\n", sizeof(scores) / sizeof(scores[0]));
    return 0;
}
```

**출력**

```text
20
4
5
```

**코드 해석**

```text
          [0]    [1]    [2]    [3]    [4]
scores | 4바이트 | 4바이트 | 4바이트 | 4바이트 | 4바이트 |
         └──────────── 전체 20바이트 ────────────┘
```

- `sizeof(scores)`: 배열 전체 크기입니다. Visual Studio에서 `int` 한 칸은 4바이트이고 칸이 5개라서 20입니다.
- `sizeof(scores[0])`: 칸 하나의 크기, 4입니다. 0번 칸은 어떤 배열에든 반드시 있으므로 0번 칸을 씁니다.
- 전체 크기를 칸 하나의 크기로 나누면 칸 개수 `20 / 4 = 5`가 나옵니다.

`sizeof`의 결과는 `int`가 아니라 크기를 담기 위한 부호 없는 정수 자료형입니다(그래서 `%zu`로 출력합니다). 반복문의 `i`와 같은 `int`로 쓰기 위해 `(int)`로 형 변환해서 변수에 담습니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[] = { 80, 95, 70, 100, 65, 50 };
    int n = (int)(sizeof(scores) / sizeof(scores[0]));
    int i;

    printf("칸 개수: %d\n", n);
    for (i = 0; i < n; i++)
    {
        printf("%d ", scores[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
칸 개수: 6
80 95 70 100 65 50
```

**코드 해석**

- 초기화 목록에 `50`을 하나 더 넣었지만 반복문은 한 글자도 고치지 않았습니다. `n`이 알아서 6이 됩니다.
- 배열의 칸 개수가 필요할 때는 이 `n` 줄을 그대로 씁니다.
- 이 계산은 그 배열을 선언한 곳에서만 맞습니다. 배열을 다른 곳으로 넘기는 방법은 Chapter 14에서 다루며, 그때는 칸 개수를 따로 함께 넘깁니다.

### 09-4 입력받아 배열 채우기

`scanf`를 쓰는 코드는 Visual Studio의 C4996 오류를 막기 위해 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다.

`scanf`는 값을 넣을 메모리의 **주소**를 받습니다. 배열의 칸 하나 `nums[i]`는 `int` 변수 하나와 같으므로, 주소 연산자 `&`를 붙여 `&nums[i]`로 넘깁니다. `[]`가 먼저 계산되어 칸 `nums[i]`가 정해지고, 그 칸의 주소를 `&`가 구합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int nums[5];
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &nums[i]);
    }

    for (i = 0; i < 5; i++)
    {
        printf("nums[%d] = %d\n", i, nums[i]);
    }
    return 0;
}
```

**입력**

```text
3 8 1 9 4
```

**출력**

```text
nums[0] = 3
nums[1] = 8
nums[2] = 1
nums[3] = 9
nums[4] = 4
```

**코드 해석**

- 첫 번째 반복문은 `scanf`를 다섯 번 부릅니다. `i`가 0일 때 `nums[0]`에 `3`, `i`가 1일 때 `nums[1]`에 `8`이 들어가는 식입니다.
- `%d`는 공백과 줄바꿈을 건너뛰고 다음 정수를 읽습니다. 그래서 다섯 수를 한 줄에 띄어 써도, 한 줄에 하나씩 엔터로 입력해도 결과가 같습니다.
- `int nums[5];`는 초기화하지 않았지만 출력하기 전에 다섯 칸을 모두 채웠으므로 쓰레기값이 나오지 않습니다.
- 문자열을 받는 `scanf("%s", name)`은 배열 이름 자체가 첫 칸의 주소라서 `&`가 없습니다. 정수 배열의 칸 하나를 받을 때는 `&`가 꼭 있어야 합니다.

#### 개수를 먼저 입력받기

몇 개를 입력할지 미리 모를 때는 넉넉한 크기로 배열을 만들고, 개수 `n`을 먼저 입력받아 앞에서부터 `n`칸만 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int nums[100];
    int n, i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &nums[i]);
    }

    for (i = 0; i < n; i++)
    {
        printf("nums[%d] = %d\n", i, nums[i]);
    }
    return 0;
}
```

**입력**

```text
3
7 2 5
```

**출력**

```text
nums[0] = 7
nums[1] = 2
nums[2] = 5
```

**코드 해석**

- 배열은 100칸이지만 `n`이 3이라 0, 1, 2번 칸만 채우고 출력합니다. 나머지 97칸은 쓰지 않습니다.
- 이때 반복 횟수는 `sizeof`로 구한 100이 아니라 입력받은 `n`입니다. 쓰지 않은 칸까지 돌면 쓰레기값이 나옵니다.
- `n`이 100보다 크면 범위 밖에 쓰게 되므로, 이 프로그램은 100 이하의 개수만 받는다고 정해 둡니다.

### 09-5 합계와 평균

합계는 0에서 시작하는 변수 하나를 두고, 순회하면서 칸의 값을 차례로 더해 쌓아 갑니다. 이렇게 값을 계속 더해 모으는 것을 **누적**이라고 합니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[] = { 80, 95, 70, 100, 66 };
    int n = (int)(sizeof(scores) / sizeof(scores[0]));
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += scores[i];
    }

    printf("합계: %d\n", sum);
    printf("정수 나눗셈 평균: %d\n", sum / n);
    printf("평균: %.2f\n", (double)sum / n);
    return 0;
}
```

**출력**

```text
합계: 411
정수 나눗셈 평균: 82
평균: 82.20
```

**코드 해석**

| `i` | `scores[i]` | 더한 뒤 `sum` |
|---|---|---|
| 시작 | | 0 |
| 0 | 80 | 80 |
| 1 | 95 | 175 |
| 2 | 70 | 245 |
| 3 | 100 | 345 |
| 4 | 66 | 411 |

- `sum`은 반드시 `0`으로 초기화합니다. 초기화하지 않으면 쓰레기값에서 더하기 시작하고, Visual Studio는 오류 C4700으로 컴파일을 막습니다.
- `sum / n`은 정수끼리의 나눗셈이라 `411 / 5`의 소수점이 버려져 `82`가 됩니다.
- `(double)sum / n`은 `sum`을 실수로 바꾼 뒤 나누므로 `82.2`가 되고, `%.2f`로 소수 둘째 자리까지 `82.20`을 출력합니다.

### 09-6 최댓값과 최솟값, 그리고 위치

가장 큰 값을 찾을 때는 "지금까지 본 값 중 가장 큰 값"을 변수 `max`에 기억해 두고, 칸을 하나씩 보면서 `max`보다 큰 값이 나오면 바꿉니다. 그 값이 몇 번 칸에 있었는지도 함께 기억하면 위치를 알 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int nums[] = { 23, 7, 41, 15, 9 };
    int n = (int)(sizeof(nums) / sizeof(nums[0]));
    int max = nums[0];
    int maxIndex = 0;
    int i;

    for (i = 1; i < n; i++)
    {
        if (nums[i] > max)
        {
            max = nums[i];
            maxIndex = i;
        }
    }

    printf("최댓값: %d (인덱스 %d)\n", max, maxIndex);
    return 0;
}
```

**출력**

```text
최댓값: 41 (인덱스 2)
```

**코드 해석**

| `i` | `nums[i]` | `nums[i] > max` | 비교 뒤 `max` | 비교 뒤 `maxIndex` |
|---|---|---|---|---|
| 시작 | | | 23 | 0 |
| 1 | 7 | 7 > 23 거짓 | 23 | 0 |
| 2 | 41 | 41 > 23 참 | 41 | 2 |
| 3 | 15 | 15 > 41 거짓 | 41 | 2 |
| 4 | 9 | 9 > 41 거짓 | 41 | 2 |

- `max`는 첫 칸의 값으로 시작합니다. 0번 칸은 이미 `max`에 들어 있으므로 반복은 `i = 1`부터 돌아도 됩니다.
- `max`를 `0`으로 시작하면 안 되는 이유: 배열이 `{ -5, -2, -9 }`처럼 모두 음수이면 어떤 칸도 `0`보다 크지 않아서, 배열에 없는 `0`이 최댓값으로 출력됩니다. 첫 칸으로 시작하면 이런 일이 없습니다.

최솟값은 비교 방향만 `<`로 바꿉니다.

```c
#include <stdio.h>

int main(void)
{
    int nums[] = { 23, 7, 41, 15, 9 };
    int n = (int)(sizeof(nums) / sizeof(nums[0]));
    int min = nums[0];
    int minIndex = 0;
    int i;

    for (i = 1; i < n; i++)
    {
        if (nums[i] < min)
        {
            min = nums[i];
            minIndex = i;
        }
    }

    printf("최솟값: %d (인덱스 %d)\n", min, minIndex);
    return 0;
}
```

**출력**

```text
최솟값: 7 (인덱스 1)
```

**코드 해석**

- `i`가 1일 때 `7 < 23`이 참이라 `min`이 7, `minIndex`가 1이 됩니다.
- 그 뒤의 41, 15, 9는 모두 7보다 작지 않으므로 `min`과 `minIndex`는 더 바뀌지 않습니다.

#### 같은 값이 여러 개일 때

가장 큰 값이 두 칸 이상에 있으면 `>`와 `>=` 중 무엇을 쓰느냐에 따라 기억하는 위치가 달라집니다.

```c
#include <stdio.h>

int main(void)
{
    int nums[] = { 5, 9, 3, 9 };
    int n = (int)(sizeof(nums) / sizeof(nums[0]));
    int first = 0;
    int last = 0;
    int i;

    for (i = 1; i < n; i++)
    {
        if (nums[i] > nums[first])
        {
            first = i;
        }
        if (nums[i] >= nums[last])
        {
            last = i;
        }
    }

    printf(">  로 찾은 위치: %d\n", first);
    printf(">= 로 찾은 위치: %d\n", last);
    return 0;
}
```

**출력**

```text
>  로 찾은 위치: 1
>= 로 찾은 위치: 3
```

**코드 해석**

- 이 예제는 값 대신 위치만 기억하고, 최댓값은 `nums[first]`처럼 위치로 꺼내서 비교합니다.
- `>`: 3번 칸의 9는 지금 최댓값 9보다 **크지 않으므로** 바뀌지 않습니다. 처음 나온 1번 칸이 남습니다.
- `>=`: 3번 칸의 9가 9 **이상이므로** 바뀝니다. 마지막에 나온 3번 칸이 남습니다.

### 09-7 값 찾기

배열에 어떤 값이 있는지, 있다면 몇 번 칸인지 찾을 때는 칸을 앞에서부터 하나씩 비교합니다. 찾으면 그 인덱스를 기억하고 `break`로 반복을 끝냅니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int nums[] = { 12, 45, 7, 33, 45 };
    int n = (int)(sizeof(nums) / sizeof(nums[0]));
    int target;
    int found = -1;
    int i;

    scanf("%d", &target);

    for (i = 0; i < n; i++)
    {
        if (nums[i] == target)
        {
            found = i;
            break;
        }
    }

    if (found == -1)
    {
        printf("%d은(는) 없습니다.\n", target);
    }
    else
    {
        printf("%d은(는) 인덱스 %d에 있습니다.\n", target, found);
    }
    return 0;
}
```

**입력 1**

```text
33
```

**출력 1**

```text
33은(는) 인덱스 3에 있습니다.
```

**입력 2**

```text
45
```

**출력 2**

```text
45은(는) 인덱스 1에 있습니다.
```

**입력 3**

```text
50
```

**출력 3**

```text
50은(는) 없습니다.
```

**코드 해석**

- `found`는 `-1`로 시작합니다. 인덱스는 0 이상이므로 `-1`은 "아직 못 찾음"이라는 표시로 쓸 수 있습니다.
- 입력 1: 0, 1, 2번 칸은 33이 아니고, 3번 칸에서 같아져 `found`가 3이 되고 `break`로 반복이 끝납니다.
- 입력 2: 45는 1번과 4번 칸에 있지만, 1번 칸에서 찾자마자 `break`로 빠져나오므로 처음 나온 위치 1이 출력됩니다. `break`를 지우면 4번 칸까지 돌면서 `found`가 4로 바뀝니다.
- 입력 3: 끝까지 같은 칸이 없어 `found`가 `-1` 그대로이므로 "없습니다"가 출력됩니다.
- "없다"는 판단은 반복문이 **다 끝난 뒤에** 합니다. 반복문 안의 `else`에서 "없습니다"를 출력하면, 첫 칸이 다르다는 이유만으로 바로 없다고 말하게 됩니다.

### 09-8 개수 세기

조건에 맞는 칸이 몇 개인지 셀 때는 `0`에서 시작하는 변수를 두고, 조건이 참인 칸을 만날 때마다 1씩 늘립니다. 합계와 모양이 같고, 더하는 값이 칸의 값 대신 1입니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[] = { 55, 82, 60, 47, 91, 73 };
    int n = (int)(sizeof(scores) / sizeof(scores[0]));
    int pass = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        if (scores[i] >= 60)
        {
            pass++;
        }
    }

    printf("합격: %d명\n", pass);
    printf("불합격: %d명\n", n - pass);
    return 0;
}
```

**출력**

```text
합격: 4명
불합격: 2명
```

**코드 해석**

- 60 이상인 칸은 82, 60, 91, 73으로 네 개입니다. 그 칸을 만날 때마다 `pass++`가 실행됩니다.
- 60은 `>=`라서 합격에 들어갑니다. `>`로 쓰면 3명이 됩니다.
- 불합격은 다시 셀 필요 없이 전체 개수에서 합격 수를 뺍니다.

#### 배열로 여러 개를 한꺼번에 세기

주사위 눈 1부터 6이 각각 몇 번 나왔는지 세려면 세는 변수가 6개 필요합니다. 이 변수들도 배열로 만들고, **나온 눈을 인덱스로** 씁니다.

```c
#include <stdio.h>

int main(void)
{
    int rolls[] = { 3, 1, 6, 3, 2, 3, 6, 5 };
    int n = (int)(sizeof(rolls) / sizeof(rolls[0]));
    int count[7] = { 0 };
    int i, face;

    for (i = 0; i < n; i++)
    {
        count[rolls[i]]++;
    }

    for (face = 1; face <= 6; face++)
    {
        printf("%d: %d번\n", face, count[face]);
    }
    return 0;
}
```

**출력**

```text
1: 1번
2: 1번
3: 3번
4: 0번
5: 1번
6: 2번
```

**코드 해석**

- `count[rolls[i]]++`는 안쪽부터 읽습니다. `i`가 0이면 `rolls[0]`이 3이므로 `count[3]++`가 됩니다. 3이 나왔으니 3번 칸을 1 늘리는 것입니다.
- 눈이 1부터 6이므로 인덱스 6까지 쓰려면 칸이 7개 필요합니다. 0번 칸은 쓰지 않습니다.
- `{ 0 }`으로 모든 칸을 0에서 시작했기 때문에, 한 번도 나오지 않은 4는 `0번`으로 출력됩니다.

### 09-9 뒤집기

#### 거꾸로 출력하기

배열 자체는 그대로 두고 출력만 거꾸로 하려면 `i`를 마지막 인덱스 `n - 1`에서 시작해 0까지 1씩 줄입니다.

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 1, 2, 3, 4, 5 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int i;

    for (i = n - 1; i >= 0; i--)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
5 4 3 2 1
```

**코드 해석**

- `i`는 4, 3, 2, 1, 0 순서로 바뀝니다. `i`가 -1이 되면 `i >= 0`이 거짓이라 멈춥니다.
- 시작값을 `n`으로 쓰면 `a[5]`를 읽어 범위 밖 접근이 됩니다.

#### 두 변수의 값 바꾸기

배열 안의 순서를 실제로 뒤집으려면 칸 두 개의 값을 서로 바꿔야 합니다. 바꾸는 방법부터 확인합니다. 아래는 잘못된 방법입니다.

```c
#include <stdio.h>

int main(void)
{
    int x = 3;
    int y = 7;

    x = y;
    y = x;
    printf("x = %d, y = %d\n", x, y);
    return 0;
}
```

**출력**

```text
x = 7, y = 7
```

**코드 해석**

- `x = y;`에서 `x`가 7이 되는 순간 원래 `x`의 3이 사라집니다. 그다음 `y = x;`는 이미 7이 된 `x`를 넣으므로 둘 다 7입니다.

한쪽 값을 잠시 보관해 둘 변수 `temp`를 하나 더 쓰면 해결됩니다. 컵 두 개의 음료를 바꿀 때 빈 컵이 하나 더 필요한 것과 같습니다.

```c
#include <stdio.h>

int main(void)
{
    int x = 3;
    int y = 7;
    int temp;

    temp = x;
    x = y;
    y = temp;
    printf("x = %d, y = %d\n", x, y);
    return 0;
}
```

**출력**

```text
x = 7, y = 3
```

**코드 해석**

- `temp = x;`로 3을 먼저 보관합니다. `x = y;`로 `x`가 7이 되고, `y = temp;`로 보관해 둔 3이 `y`에 들어갑니다.

#### 배열 안에서 뒤집기

앞쪽 칸과 그에 대응하는 뒤쪽 칸을 바꾸는 일을 바깥쪽부터 가운데까지 반복합니다. `i`번 칸에 대응하는 뒤쪽 칸은 `n - 1 - i`번입니다.

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 1, 2, 3, 4, 5 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int i, temp;

    for (i = 0; i < n / 2; i++)
    {
        temp = a[i];
        a[i] = a[n - 1 - i];
        a[n - 1 - i] = temp;
    }

    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
5 4 3 2 1
```

**코드 해석**

| `i` | `n - 1 - i` | 바꾸는 칸 | 바꾼 뒤 배열 |
|---|---|---|---|
| 시작 | | | 1 2 3 4 5 |
| 0 | 4 | `a[0]`과 `a[4]` | 5 2 3 4 1 |
| 1 | 3 | `a[1]`과 `a[3]` | 5 4 3 2 1 |
| 2 | | `2 < 2` 거짓, 끝 | 5 4 3 2 1 |

- 한 번 바꿀 때 두 칸이 제자리를 찾으므로 반복은 칸 개수의 절반 `n / 2`번이면 됩니다. `n`이 5면 정수 나눗셈으로 2번, 가운데 2번 칸은 그대로 둡니다. `n`이 6이면 3번 바꿉니다.
- 조건을 `i < n`으로 쓰면 결과가 `1 2 3 4 5`로 돌아옵니다. `i`가 3일 때 `a[3]`과 `a[1]`을, 4일 때 `a[4]`와 `a[0]`을 다시 바꿔서 뒤집은 것을 한 번 더 뒤집기 때문입니다.

### 09-10 두 배열 복사

배열 `a`의 내용을 배열 `b`로 옮기고 싶을 때 `b = a;`처럼 대입하면 컴파일이 되지 않습니다.

```c
int a[5] = { 1, 2, 3, 4, 5 };
int b[5];
b = a;
```

Visual Studio는 이 줄에 오류 `C2106: '=': 왼쪽 피연산자는 l-value이어야 합니다`를 냅니다. **l-value**는 대입 연산자 왼쪽에 올 수 있는 것, 즉 값을 담을 수 있는 대상이라는 뜻입니다. 배열 이름은 배열 전체를 한 번에 대입받을 수 없습니다. 그래서 칸을 하나씩 복사합니다.

```c
#include <stdio.h>

int main(void)
{
    int a[5] = { 1, 2, 3, 4, 5 };
    int b[5];
    int i;

    for (i = 0; i < 5; i++)
    {
        b[i] = a[i];
    }

    b[0] = 100;

    printf("a: ");
    for (i = 0; i < 5; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    printf("b: ");
    for (i = 0; i < 5; i++)
    {
        printf("%d ", b[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
a: 1 2 3 4 5
b: 100 2 3 4 5
```

**코드 해석**

- 반복이 끝나면 `b`의 다섯 칸이 `a`와 같은 값을 갖습니다.
- `b[0] = 100;`은 `b`만 바꿉니다. `a`와 `b`는 메모리에서 서로 다른 칸들이므로 복사한 뒤에는 따로 움직입니다.
- 받는 배열 `b`는 `a`와 칸 개수가 같거나 더 커야 합니다. 더 작으면 범위 밖에 쓰게 됩니다.

복사하면서 순서를 바꿀 수도 있습니다. `b[i]`에 `a`의 뒤쪽 칸 `a[n - 1 - i]`를 넣으면 `a`는 그대로 두고 `b`에 거꾸로 된 배열이 만들어집니다.

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 10, 20, 30, 40 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int b[4];
    int i;

    for (i = 0; i < n; i++)
    {
        b[i] = a[n - 1 - i];
    }

    for (i = 0; i < n; i++)
    {
        printf("%d ", b[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
40 30 20 10
```

**코드 해석**

- `i`가 0이면 `b[0] = a[3]`, 1이면 `b[1] = a[2]`, 2면 `b[2] = a[1]`, 3이면 `b[3] = a[0]`입니다.
- 09-9의 뒤집기와 달리 값을 맞바꾸지 않으므로 `temp`가 필요 없고 반복도 `n`번 끝까지 돕니다.

### 09-11 이웃 비교

바로 옆 칸끼리 비교해야 할 때가 있습니다. 하루하루의 기온이 올랐는지 내렸는지처럼, 값 하나가 아니라 **앞뒤 칸의 관계**를 보는 경우입니다. `a[i]`와 그다음 칸 `a[i + 1]`을 비교합니다.

```c
#include <stdio.h>

int main(void)
{
    int temps[] = { 12, 15, 14, 18, 18, 20 };
    int n = (int)(sizeof(temps) / sizeof(temps[0]));
    int up = 0;
    int i;

    for (i = 0; i < n - 1; i++)
    {
        if (temps[i] < temps[i + 1])
        {
            printf("%d -> %d 올라감\n", temps[i], temps[i + 1]);
            up++;
        }
        else if (temps[i] > temps[i + 1])
        {
            printf("%d -> %d 내려감\n", temps[i], temps[i + 1]);
        }
        else
        {
            printf("%d -> %d 그대로\n", temps[i], temps[i + 1]);
        }
    }

    printf("올라간 횟수: %d\n", up);
    return 0;
}
```

**출력**

```text
12 -> 15 올라감
15 -> 14 내려감
14 -> 18 올라감
18 -> 18 그대로
18 -> 20 올라감
올라간 횟수: 3
```

**코드 해석**

```text
인덱스   [0]  [1]  [2]  [3]  [4]  [5]
temps    12   15   14   18   18   20
          └─┬─┘└─┬─┘└─┬─┘└─┬─┘└─┬─┘
       i:   0    1    2    3    4
```

- 칸이 6개면 이웃한 쌍은 5개입니다. 그래서 조건이 `i < n`이 아니라 `i < n - 1`입니다.
- `i < n`으로 쓰면 `i`가 5일 때 `temps[6]`을 읽어 범위 밖 접근이 됩니다.
- `i`를 1부터 시작해 `temps[i - 1]`과 `temps[i]`를 비교해도 같은 결과입니다. 이때 조건은 `i < n`입니다.

#### 정렬되어 있는지 확인하기

이웃 비교로 배열이 작은 값부터 큰 값 순서(**오름차순**)로 놓여 있는지 확인할 수 있습니다. 한 쌍이라도 앞이 뒤보다 크면 오름차순이 아닙니다.

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 3, 8, 8, 12, 20 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int sorted = 1;
    int i;

    for (i = 0; i < n - 1; i++)
    {
        if (a[i] > a[i + 1])
        {
            sorted = 0;
            break;
        }
    }

    if (sorted)
    {
        printf("오름차순입니다.\n");
    }
    else
    {
        printf("오름차순이 아닙니다.\n");
    }
    return 0;
}
```

**출력**

```text
오름차순입니다.
```

**코드 해석**

- `sorted`는 "지금까지 문제없음"을 뜻하는 1로 시작하고, 앞이 더 큰 쌍을 하나라도 만나면 0으로 바꾸고 멈춥니다.
- 8과 8처럼 같은 값은 `8 > 8`이 거짓이라 문제로 보지 않습니다.
- 배열을 `{ 3, 8, 5, 12, 20 }`으로 바꾸면 `i`가 1일 때 `8 > 5`가 참이 되어 "오름차순이 아닙니다."가 출력됩니다.

### 09-12 문자열을 반복문으로 돌기

문자열은 `char` 배열이고, 마지막 글자 다음 칸에 끝을 알리는 널 문자 `'\0'`이 들어 있습니다.

```text
인덱스   [0]  [1]  [2]  [3]  [4]  [5]
word     'H'  'e'  'l'  'l'  'o'  '\0'
```

정수 배열처럼 칸 개수로 반복할 수도 있을 것 같지만, 문자열에서는 칸 개수와 글자 수가 다릅니다.

```c
#include <stdio.h>

int main(void)
{
    char a[] = "Hello";
    char b[20] = "Hello";

    printf("%zu\n", sizeof(a));
    printf("%zu\n", sizeof(b));
    printf("%s %s\n", a, b);
    return 0;
}
```

**출력**

```text
6
20
Hello Hello
```

**코드 해석**

- `a`는 크기를 비워 두었으므로 글자 5개와 `'\0'` 하나, 6칸입니다.
- `b`는 20칸으로 만들었으므로 `sizeof`가 20입니다. 앞의 6칸에 `Hello`와 `'\0'`이 들어가고, 나머지 칸도 초기화 규칙에 따라 0(`'\0'`)으로 채워집니다.
- 두 배열은 같은 글자를 담고 있지만 `sizeof`는 다릅니다. 따라서 문자열은 칸 개수가 아니라 **`'\0'`을 만날 때까지** 돕니다.

```c
#include <stdio.h>

int main(void)
{
    char word[20] = "Hello";
    int i = 0;

    while (word[i] != '\0')
    {
        printf("%c\n", word[i]);
        i++;
    }
    return 0;
}
```

**출력**

```text
H
e
l
l
o
```

**코드 해석**

- `i`가 0부터 4까지일 때는 `word[i]`가 글자이므로 출력하고 다음 칸으로 갑니다.
- `i`가 5가 되면 `word[5]`가 `'\0'`이라 조건이 거짓이 되고 반복이 끝납니다. `'\0'`은 출력하지 않습니다.

같은 반복을 `for`로 쓰면 조건 자리에 `word[i] != '\0'`이 들어갑니다. 위와 똑같이 동작합니다.

```c
for (i = 0; word[i] != '\0'; i++)
{
    printf("%c\n", word[i]);
}
```

`for`의 조건이 꼭 `i < 숫자` 모양일 필요는 없습니다. 참과 거짓을 내는 식이면 무엇이든 됩니다.

### 09-13 문자열 길이 세기

`'\0'`까지 도는 동안 몇 칸을 지났는지 세면 그것이 문자열의 **길이**(글자 수)입니다. 반복이 끝났을 때 인덱스 변수의 값이 곧 길이입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[20];
    int len = 0;

    scanf("%s", word);

    while (word[len] != '\0')
    {
        len++;
    }

    printf("%s의 길이: %d\n", word, len);
    return 0;
}
```

**입력**

```text
apple
```

**출력**

```text
apple의 길이: 5
```

**코드 해석**

| `len` | `word[len]` | `!= '\0'` | 동작 |
|---|---|---|---|
| 0 | `'a'` | 참 | `len`이 1 |
| 1 | `'p'` | 참 | `len`이 2 |
| 2 | `'p'` | 참 | `len`이 3 |
| 3 | `'l'` | 참 | `len`이 4 |
| 4 | `'e'` | 참 | `len`이 5 |
| 5 | `'\0'` | 거짓 | 반복 끝 |

- `len`은 인덱스이면서 동시에 지나온 글자 수입니다. 인덱스가 0부터 시작하기 때문에, `'\0'`이 있는 칸의 인덱스가 바로 글자 수가 됩니다.
- `word`는 20칸이므로 `'\0'` 자리를 빼고 19글자까지 받을 수 있습니다. 그보다 긴 단어를 입력하면 범위 밖에 쓰게 됩니다.
- `%s`는 띄어쓰기 전까지만 읽으므로 `apple pie`를 입력하면 `apple`만 들어갑니다.
- 한글은 한 글자가 여러 바이트를 차지하므로 이 방법으로 세면 글자 수보다 큰 값이 나옵니다. 이 방법은 영어와 숫자에 씁니다.

### 09-14 대소문자 바꾸기

`char`는 작은 정수이고, 아스키 코드에서 소문자 `'a'`부터 `'z'`까지와 대문자 `'A'`부터 `'Z'`까지는 각각 연속된 번호입니다.

| 문자 | `'A'` | `'B'` | `'E'` | `'Z'` | `'a'` | `'b'` | `'e'` | `'z'` |
|---|---|---|---|---|---|---|---|---|
| 코드 | 65 | 66 | 69 | 90 | 97 | 98 | 101 | 122 |

어떤 소문자 `c`가 `'a'`에서 몇 번째 뒤인지는 `c - 'a'`이고, `'A'`에서 그만큼 뒤로 가면 같은 알파벳의 대문자입니다. 그래서 `c - 'a' + 'A'`가 대문자입니다. 문자열의 모든 칸에 이 계산을 하되, 소문자인 칸에만 적용합니다.

```c
#include <stdio.h>

int main(void)
{
    char text[] = "Hello, World!";
    int i;

    for (i = 0; text[i] != '\0'; i++)
    {
        if (text[i] >= 'a' && text[i] <= 'z')
        {
            text[i] = text[i] - 'a' + 'A';
        }
    }

    printf("%s\n", text);
    return 0;
}
```

**출력**

```text
HELLO, WORLD!
```

**코드 해석**

- `'e'`의 경우: `'e' - 'a'`는 `101 - 97 = 4`, 여기에 `'A'`(65)를 더하면 69, 즉 `'E'`입니다.
- `text[i] >= 'a' && text[i] <= 'z'`는 "소문자인가"를 검사합니다. 이 검사가 없으면 `'H'`, `','`, `' '`, `'!'`까지 계산에 들어가 엉뚱한 글자로 바뀝니다.
- 칸의 값을 바꾼 뒤 `%s`로 출력하면 바뀐 문자열 전체가 나옵니다.

대문자는 소문자로, 소문자는 대문자로 서로 바꾸려면 `else if`로 대문자 경우를 하나 더 둡니다. 대문자를 소문자로 바꾸는 계산은 반대 방향인 `c - 'A' + 'a'`입니다.

```c
#include <stdio.h>

int main(void)
{
    char text[] = "Hello, World!";
    int i;

    for (i = 0; text[i] != '\0'; i++)
    {
        if (text[i] >= 'a' && text[i] <= 'z')
        {
            text[i] = text[i] - 'a' + 'A';
        }
        else if (text[i] >= 'A' && text[i] <= 'Z')
        {
            text[i] = text[i] - 'A' + 'a';
        }
    }

    printf("%s\n", text);
    return 0;
}
```

**출력**

```text
hELLO, wORLD!
```

**코드 해석**

- `'H'`는 대문자라 `'h'`로, `'e'`는 소문자라 `'E'`로 바뀝니다.
- `if`와 `else if`로 나눈 이유: 두 검사를 따로 된 `if` 두 개로 쓰면, 소문자를 대문자로 바꾼 직후 그 칸이 다시 대문자 검사에 걸려 소문자로 돌아갑니다. `else if`는 앞 조건이 참이면 검사하지 않으므로 한 칸이 한 번만 바뀝니다.

### 09-15 특정 글자 세기

09-8의 개수 세기를 문자열에 쓰면 특정 글자가 몇 번 나오는지 셀 수 있습니다. 반복 조건만 `'\0'`까지로 바뀝니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[50];
    char target;
    int count = 0;
    int i;

    scanf("%s", word);
    scanf(" %c", &target);

    for (i = 0; word[i] != '\0'; i++)
    {
        if (word[i] == target)
        {
            count++;
        }
    }

    printf("%c: %d개\n", target, count);
    return 0;
}
```

**입력**

```text
programming
m
```

**출력**

```text
m: 2개
```

**코드 해석**

- `programming`의 칸 중 `'m'`과 같은 칸은 6번과 7번, 두 칸입니다.
- 두 번째 `scanf`의 `" %c"` 앞 공백은 단어를 입력하고 누른 엔터(줄바꿈)를 건너뛰게 합니다. 공백이 없으면 `target`에 줄바꿈 문자가 들어가 `0개`가 출력됩니다.
- 대소문자는 다른 글자입니다. `Programming`에서 `p`를 세면 첫 글자 `P`는 세지 않으므로 0개입니다.

여러 글자 중 하나에 해당하는지 셀 때는 `||`로 조건을 잇습니다. 아래는 모음(a, e, i, o, u)의 개수를 셉니다.

```c
#include <stdio.h>

int main(void)
{
    char word[] = "banana";
    int count = 0;
    int i;

    for (i = 0; word[i] != '\0'; i++)
    {
        if (word[i] == 'a' || word[i] == 'e' || word[i] == 'i' || word[i] == 'o' || word[i] == 'u')
        {
            count++;
        }
    }

    printf("모음: %d개\n", count);
    return 0;
}
```

**출력**

```text
모음: 3개
```

**코드 해석**

- `banana`에서 모음은 1번, 3번, 5번 칸의 `a` 세 개입니다.
- `word[i] == 'a' || 'e'`처럼 줄여 쓰면 안 됩니다. `'e'`는 0이 아닌 값이라 항상 참이 되어 모든 글자를 세게 됩니다. 비교는 매번 `word[i] ==`를 다시 적습니다.

## 연습문제

`scanf`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다.

### 쉬움

#### 1. 배열 전체 출력

배열 `{ 4, 8, 15, 16, 23, 42 }`의 값을 한 줄에 하나씩 출력하세요. 반복문을 쓰세요.

**입력 예**: 없음

**출력 예**

```text
4
8
15
16
23
42
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[6] = { 4, 8, 15, 16, 23, 42 };
    int i;

    for (i = 0; i < 6; i++)
    {
        printf("%d\n", a[i]);
    }
    return 0;
}
```

</details>

#### 2. 인덱스와 함께 출력

배열 `{ 10, 20, 30 }`의 각 칸을 `인덱스: 값` 모양으로 한 줄씩 출력하세요.

**입력 예**: 없음

**출력 예**

```text
0: 10
1: 20
2: 30
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3] = { 10, 20, 30 };
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%d: %d\n", i, a[i]);
    }
    return 0;
}
```

</details>

#### 3. 한 줄로 출력

배열 `{ 7, 3, 9, 1 }`의 값을 공백으로 구분해 한 줄에 출력하세요.

**입력 예**: 없음

**출력 예**

```text
7 3 9 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[4] = { 7, 3, 9, 1 };
    int i;

    for (i = 0; i < 4; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 4. 거꾸로 출력

배열 `{ 1, 2, 3, 4, 5 }`를 마지막 칸부터 거꾸로 한 줄에 출력하세요. 배열의 내용은 바꾸지 마세요.

**입력 예**: 없음

**출력 예**

```text
5 4 3 2 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[5] = { 1, 2, 3, 4, 5 };
    int i;

    for (i = 4; i >= 0; i--)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 5. 칸 개수 구하기

`int a[] = { 3, 1, 4, 1, 5, 9, 2, 6 };`의 칸 개수를 `sizeof`로 구해 출력하세요.

**입력 예**: 없음

**출력 예**

```text
칸 개수: 8
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 3, 1, 4, 1, 5, 9, 2, 6 };
    int n = (int)(sizeof(a) / sizeof(a[0]));

    printf("칸 개수: %d\n", n);
    return 0;
}
```

</details>

#### 6. 입력받아 두 배로 출력

정수 5개를 입력받아 배열에 저장한 뒤, 각 값을 두 배로 해서 한 줄에 출력하세요.

**입력 예**

```text
1 2 3 4 5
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
    int a[5];
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }

    for (i = 0; i < 5; i++)
    {
        printf("%d ", a[i] * 2);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 7. 합계

배열 `{ 3, 6, 9, 12 }`의 합계를 반복문으로 구해 출력하세요.

**입력 예**: 없음

**출력 예**

```text
합계: 30
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 3, 6, 9, 12 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += a[i];
    }
    printf("합계: %d\n", sum);
    return 0;
}
```

</details>

#### 8. 평균

점수 4개를 입력받아 배열에 저장하고, 평균을 소수 둘째 자리까지 출력하세요.

**입력 예**

```text
90 85 77 99
```

**출력 예**

```text
평균: 87.75
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int scores[4];
    int sum = 0;
    int i;

    for (i = 0; i < 4; i++)
    {
        scanf("%d", &scores[i]);
    }

    for (i = 0; i < 4; i++)
    {
        sum += scores[i];
    }
    printf("평균: %.2f\n", (double)sum / 4);
    return 0;
}
```

</details>

#### 9. 최댓값

배열 `{ 12, 45, 7, 33, 28 }`에서 가장 큰 값을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
최댓값: 45
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 12, 45, 7, 33, 28 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int max = a[0];
    int i;

    for (i = 1; i < n; i++)
    {
        if (a[i] > max)
        {
            max = a[i];
        }
    }
    printf("최댓값: %d\n", max);
    return 0;
}
```

</details>

#### 10. 최솟값

정수 5개를 입력받아 가장 작은 값을 출력하세요. 음수도 입력될 수 있습니다.

**입력 예**

```text
8 -3 5 0 -7
```

**출력 예**

```text
최솟값: -7
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[5];
    int min;
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }

    min = a[0];
    for (i = 1; i < 5; i++)
    {
        if (a[i] < min)
        {
            min = a[i];
        }
    }
    printf("최솟값: %d\n", min);
    return 0;
}
```

</details>

#### 11. 짝수 개수

배열 `{ 3, 8, 12, 5, 7, 10, 1 }`에서 짝수가 몇 개인지 출력하세요.

**입력 예**: 없음

**출력 예**

```text
짝수: 3개
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 3, 8, 12, 5, 7, 10, 1 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int count = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        if (a[i] % 2 == 0)
        {
            count++;
        }
    }
    printf("짝수: %d개\n", count);
    return 0;
}
```

</details>

#### 12. 값이 있는지 확인

배열 `{ 5, 12, 8, 21, 3 }`이 있습니다. 정수 하나를 입력받아 배열에 있으면 `있음`, 없으면 `없음`을 출력하세요.

**입력 예 1**

```text
8
```

**출력 예 1**

```text
있음
```

**입력 예 2**

```text
4
```

**출력 예 2**

```text
없음
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[] = { 5, 12, 8, 21, 3 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int target;
    int found = 0;
    int i;

    scanf("%d", &target);

    for (i = 0; i < n; i++)
    {
        if (a[i] == target)
        {
            found = 1;
            break;
        }
    }

    if (found)
    {
        printf("있음\n");
    }
    else
    {
        printf("없음\n");
    }
    return 0;
}
```

</details>

#### 13. 한 글자씩 출력

띄어쓰기 없는 영어 단어 하나를 입력받아 한 줄에 한 글자씩 출력하세요. `'\0'`까지 반복하세요.

**입력 예**

```text
cat
```

**출력 예**

```text
c
a
t
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int i;

    scanf("%s", word);

    for (i = 0; word[i] != '\0'; i++)
    {
        printf("%c\n", word[i]);
    }
    return 0;
}
```

</details>

#### 14. 문자열 길이

띄어쓰기 없는 영어 단어 하나를 입력받아 글자 수를 출력하세요. 직접 `'\0'`까지 세세요.

**입력 예**

```text
programming
```

**출력 예**

```text
11
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int len = 0;

    scanf("%s", word);

    while (word[len] != '\0')
    {
        len++;
    }
    printf("%d\n", len);
    return 0;
}
```

</details>

#### 15. 대문자로 바꾸기

소문자로 된 영어 단어 하나를 입력받아 모두 대문자로 바꿔 출력하세요.

**입력 예**

```text
game
```

**출력 예**

```text
GAME
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int i;

    scanf("%s", word);

    for (i = 0; word[i] != '\0'; i++)
    {
        if (word[i] >= 'a' && word[i] <= 'z')
        {
            word[i] = word[i] - 'a' + 'A';
        }
    }
    printf("%s\n", word);
    return 0;
}
```

</details>

### 보통

#### 16. 최댓값과 위치

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 가장 큰 값과 그 인덱스를 출력하세요. 가장 큰 값이 여러 칸에 있으면 가장 앞의 인덱스를 출력합니다.

**입력 예**

```text
6
4 9 2 9 1 7
```

**출력 예**

```text
최댓값: 9
위치: 1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[100];
    int n, i;
    int max, maxIndex;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    max = a[0];
    maxIndex = 0;
    for (i = 1; i < n; i++)
    {
        if (a[i] > max)
        {
            max = a[i];
            maxIndex = i;
        }
    }

    printf("최댓값: %d\n", max);
    printf("위치: %d\n", maxIndex);
    return 0;
}
```

`>`를 써야 같은 값이 다시 나와도 바뀌지 않아 가장 앞의 위치가 남습니다.

</details>

#### 17. 거꾸로 복사

배열 `a = { 1, 2, 3, 4, 5 }`를 거꾸로 된 순서로 배열 `b`에 복사한 뒤, `a`와 `b`를 각각 한 줄에 출력하세요. `a`는 바뀌면 안 됩니다.

**입력 예**: 없음

**출력 예**

```text
a: 1 2 3 4 5
b: 5 4 3 2 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[] = { 1, 2, 3, 4, 5 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    int b[5];
    int i;

    for (i = 0; i < n; i++)
    {
        b[i] = a[n - 1 - i];
    }

    printf("a: ");
    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");

    printf("b: ");
    for (i = 0; i < n; i++)
    {
        printf("%d ", b[i]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 18. 배열 안에서 뒤집기

정수 6개를 입력받아 배열에 저장하고, 다른 배열을 쓰지 않고 그 배열 안에서 순서를 뒤집은 뒤 출력하세요.

**입력 예**

```text
10 20 30 40 50 60
```

**출력 예**

```text
60 50 40 30 20 10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[6];
    int n = 6;
    int i, temp;

    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    for (i = 0; i < n / 2; i++)
    {
        temp = a[i];
        a[i] = a[n - 1 - i];
        a[n - 1 - i] = temp;
    }

    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

`n / 2`가 3이므로 0번과 5번, 1번과 4번, 2번과 3번을 바꿉니다.

</details>

#### 19. 평균 이상인 사람 수

점수 5개를 입력받아 평균을 소수 둘째 자리까지 출력하고, 평균 이상인 점수가 몇 개인지 출력하세요.

**입력 예**

```text
70 85 90 60 95
```

**출력 예**

```text
평균: 80.00
평균 이상: 3명
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int scores[5];
    int sum = 0;
    int count = 0;
    double avg;
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &scores[i]);
        sum += scores[i];
    }

    avg = (double)sum / 5;

    for (i = 0; i < 5; i++)
    {
        if (scores[i] >= avg)
        {
            count++;
        }
    }

    printf("평균: %.2f\n", avg);
    printf("평균 이상: %d명\n", count);
    return 0;
}
```

평균은 모든 값을 다 본 뒤에야 알 수 있으므로, 합계를 구하는 반복과 개수를 세는 반복을 두 번에 나눠 돌립니다. `scores[i] >= avg`에서 정수 `scores[i]`는 자동으로 실수로 바뀌어 비교됩니다.

</details>

#### 20. 이웃한 값의 차이

정수 5개를 입력받아, 이웃한 두 값마다 `뒤 값 - 앞 값`을 한 줄에 출력하세요.

**입력 예**

```text
3 7 4 10 10
```

**출력 예**

```text
4 -3 6 0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[5];
    int n = 5;
    int i;

    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    for (i = 0; i < n - 1; i++)
    {
        printf("%d ", a[i + 1] - a[i]);
    }
    printf("\n");
    return 0;
}
```

값이 5개면 이웃한 쌍은 4개이므로 조건이 `i < n - 1`입니다.

</details>

#### 21. 모음 개수

소문자로 된 영어 단어 하나를 입력받아 모음(a, e, i, o, u)이 몇 개인지 출력하세요.

**입력 예**

```text
education
```

**출력 예**

```text
모음: 5개
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int count = 0;
    int i;

    scanf("%s", word);

    for (i = 0; word[i] != '\0'; i++)
    {
        if (word[i] == 'a' || word[i] == 'e' || word[i] == 'i' || word[i] == 'o' || word[i] == 'u')
        {
            count++;
        }
    }
    printf("모음: %d개\n", count);
    return 0;
}
```

`education`의 모음은 e, u, a, i, o 다섯 개입니다.

</details>

#### 22. 주사위 눈 세기

주사위를 10번 던진 결과(1부터 6 사이의 정수 10개)를 입력받아, 눈마다 몇 번 나왔는지 출력하세요.

**입력 예**

```text
1 3 3 6 2 3 5 6 1 3
```

**출력 예**

```text
1: 2번
2: 1번
3: 4번
4: 0번
5: 1번
6: 2번
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int rolls[10];
    int count[7] = { 0 };
    int i, face;

    for (i = 0; i < 10; i++)
    {
        scanf("%d", &rolls[i]);
    }

    for (i = 0; i < 10; i++)
    {
        count[rolls[i]]++;
    }

    for (face = 1; face <= 6; face++)
    {
        printf("%d: %d번\n", face, count[face]);
    }
    return 0;
}
```

나온 눈을 인덱스로 써서 그 칸을 1 늘립니다. 인덱스 6까지 쓰기 위해 `count`는 7칸입니다.

</details>

### 어려움

#### 23. 가장 긴 연속 증가 구간

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받습니다. 바로 앞 값보다 큰 값이 끊기지 않고 이어지는 구간 가운데 가장 긴 구간의 길이를 출력하세요.

**입력 예**

```text
8
1 2 5 3 4 6 8 2
```

**출력 예**

```text
4
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[100];
    int n, i;
    int len = 1;
    int best = 1;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    for (i = 0; i < n - 1; i++)
    {
        if (a[i] < a[i + 1])
        {
            len++;
            if (len > best)
            {
                best = len;
            }
        }
        else
        {
            len = 1;
        }
    }

    printf("%d\n", best);
    return 0;
}
```

`len`은 지금 이어지고 있는 구간의 길이, `best`는 지금까지 가장 긴 길이입니다. 입력 예의 증가 구간은 `1 2 5`(3), `3 4 6 8`(4), `2`(1)이므로 4입니다. 이웃이 증가하면 `len`을 늘리고, 끊기면 1로 되돌립니다. 값이 하나뿐이면 반복이 한 번도 돌지 않고 1이 출력됩니다.

</details>

#### 24. 회문 판별

띄어쓰기 없는 영어 단어 하나를 입력받아, 앞에서 읽어도 뒤에서 읽어도 같은 단어(회문)이면 `회문입니다`, 아니면 `회문이 아닙니다`를 출력하세요.

**입력 예 1**

```text
level
```

**출력 예 1**

```text
회문입니다
```

**입력 예 2**

```text
hello
```

**출력 예 2**

```text
회문이 아닙니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int len = 0;
    int same = 1;
    int i;

    scanf("%s", word);

    while (word[len] != '\0')
    {
        len++;
    }

    for (i = 0; i < len / 2; i++)
    {
        if (word[i] != word[len - 1 - i])
        {
            same = 0;
            break;
        }
    }

    if (same)
    {
        printf("회문입니다\n");
    }
    else
    {
        printf("회문이 아닙니다\n");
    }
    return 0;
}
```

길이를 먼저 센 뒤, 뒤집기와 같은 짝(`i`번과 `len - 1 - i`번)을 비교합니다. `level`은 `l`과 `l`, `e`와 `e`가 같아 회문이고, `hello`는 첫 짝 `h`와 `o`부터 달라 바로 멈춥니다.

</details>

#### 25. 오름차순 정렬

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 작은 값부터 큰 값 순서로 정렬해 출력하세요. 방법: 0번 칸부터 차례로, 그 칸부터 끝까지에서 가장 작은 값의 위치를 찾아 그 칸과 맞바꿉니다.

**입력 예**

```text
5
29 10 14 37 13
```

**출력 예**

```text
10 13 14 29 37
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a[100];
    int n, i, j;
    int minIndex, temp;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    for (i = 0; i < n - 1; i++)
    {
        minIndex = i;
        for (j = i + 1; j < n; j++)
        {
            if (a[j] < a[minIndex])
            {
                minIndex = j;
            }
        }

        temp = a[i];
        a[i] = a[minIndex];
        a[minIndex] = temp;
    }

    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

바깥 반복이 한 번 돌 때마다 `i`번 칸에 남은 값 중 가장 작은 값이 들어옵니다.

| `i` | 찾은 최솟값 (위치) | 바꾼 뒤 배열 |
|---|---|---|
| 시작 | | 29 10 14 37 13 |
| 0 | 10 (1) | 10 29 14 37 13 |
| 1 | 13 (4) | 10 13 14 37 29 |
| 2 | 14 (2) | 10 13 14 37 29 |
| 3 | 29 (4) | 10 13 14 29 37 |

마지막 칸은 남은 값이 하나뿐이라 저절로 가장 큰 값이 되므로, 바깥 반복은 `n - 1`번이면 됩니다. 이 방법을 **선택 정렬**이라고 합니다.

</details>

---

[<< 이전 문서](./08-loops.md) / [다음 문서 >>](./10-functions.md)

[상위 문서로 돌아가기](./README.md)
