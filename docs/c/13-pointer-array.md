# Chapter 13 포인터와 배열

## 학습 목표

- 배열 이름이 식 안에서 첫 칸의 주소로 쓰인다는 것을 `%p` 출력으로 확인하고, `int *p = arr;`로 포인터가 배열을 가리키게 할 수 있다.
- 배열 이름과 포인터 변수의 차이(`sizeof` 결과, 다른 주소를 대입할 수 있는지)를 설명할 수 있다.
- 포인터에 정수를 더하면 가리키는 자료형의 크기만큼 주소가 움직인다는 것을 그림으로 설명하고, 두 포인터의 차로 칸 수를 구할 수 있다.
- `p[i]`와 `*(p + i)`가 같은 뜻임을 알고, 두 표기로 배열의 칸을 읽고 바꿀 수 있다.
- 포인터를 한 칸씩 옮기며 배열과 문자열의 모든 칸을 처리할 수 있다.
- 문자열 리터럴을 `const char *`로 가리키는 이유와, 내용을 바꿔야 할 때 `char` 배열을 쓰는 이유를 설명할 수 있다.
- 포인터 배열로 여러 문자열을 묶어 출력하고, 포인터만 맞바꿔 순서를 바꿀 수 있다.

## 본문

### 13-1 배열 이름은 첫 칸의 주소

Chapter 12에서 **포인터 변수**는 주소를 담는 변수라고 했습니다. `int *p = &x;`라고 쓰면 `p`에 `x`의 주소가 들어가고, `*p`는 `p`가 가리키는 칸, 즉 `x`를 뜻합니다. `*p`로 그 칸의 값을 읽을 수도 있고 `*p = 5;`처럼 값을 바꿀 수도 있습니다.

배열에도 주소가 있습니다. 06-20에서 `char name[20]`의 이름 `name`이 `&name[0]`과 같은 주소라는 것을 확인했습니다. 이 규칙은 `char` 배열만의 것이 아니라 모든 배열에 해당합니다. **배열 이름은 식 안에서 쓰이면 그 배열의 첫 칸(0번 칸)의 주소가 됩니다.** `int` 배열로 확인합니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 10, 20, 30 };

    printf("arr     : %p\n", arr);
    printf("&arr[0] : %p\n", &arr[0]);
    printf("&arr[1] : %p\n", &arr[1]);
    printf("&arr[2] : %p\n", &arr[2]);
    return 0;
}
```

**실행 결과(한 예)**

```text
arr     : 0000006A5F8FFA08
&arr[0] : 0000006A5F8FFA08
&arr[1] : 0000006A5F8FFA0C
&arr[2] : 0000006A5F8FFA10
```

**코드 해석**

- 주소 값은 실행할 때마다 달라질 수 있습니다. 그래도 첫째 줄과 둘째 줄은 언제나 같습니다. `arr`가 곧 `&arr[0]`이기 때문입니다.
- `&arr[1]`은 `&arr[0]`보다 4 큽니다(16진수 `A08` + 4 = `A0C`). `int` 한 칸이 4바이트이고, 배열의 칸은 메모리에 빈틈없이 이어져 있기 때문입니다. `&arr[2]`는 다시 4 큰 `A10`입니다.

그림으로 그리면 다음과 같습니다. 06-9처럼 이해하기 쉽게 작은 주소를 씁니다.

```text
주소      0x1000      0x1004      0x1008
        ┌───────────┬───────────┬───────────┐
arr     │    10     │    20     │    30     │
        └───────────┴───────────┴───────────┘
          arr[0]      arr[1]      arr[2]
          ▲
          arr (= &arr[0] = 0x1000)
```

배열 이름이 주소이므로, 그 주소를 포인터 변수에 그대로 담을 수 있습니다. `int *p = arr;`는 `int *p = &arr[0];`과 같은 뜻입니다. 이렇게 하면 `p`가 배열의 첫 칸을 가리킵니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 10, 20, 30 };
    int *p = arr;

    printf("p == &arr[0] : %d\n", p == &arr[0]);
    printf("*p           : %d\n", *p);

    *p = 99;
    printf("arr[0]       : %d\n", arr[0]);
    return 0;
}
```

**출력**

```text
p == &arr[0] : 1
*p           : 10
arr[0]       : 99
```

**코드 해석**

- `p == &arr[0]`은 두 주소가 같은지 비교합니다. 같으므로 결과는 `1`입니다.
- `p`가 `arr[0]`을 가리키므로 `*p`는 `arr[0]`의 값 `10`입니다.
- `*p = 99;`는 `p`가 가리키는 칸, 즉 `arr[0]`에 99를 씁니다. 그래서 `arr[0]`을 출력하면 `99`가 나옵니다. 포인터로 바꾼 것은 다른 복사본이 아니라 배열의 칸 그 자체입니다.
- `p`는 `int *`이고 배열의 칸도 `int`이므로 자료형이 맞습니다. `double` 배열이면 `double *`, `char` 배열이면 `char *`로 가리킵니다.

### 13-2 배열 이름과 포인터 변수의 차이

배열 이름 `arr`와 포인터 변수 `p`는 둘 다 같은 주소로 쓰이지만 같은 것은 아닙니다. `arr`는 칸 세 개짜리 **배열 전체**의 이름이고, `p`는 **주소 하나를 담는 변수**입니다. 두 가지 차이가 출력과 오류로 드러납니다.

첫째, `sizeof`의 결과가 다릅니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 10, 20, 30 };
    int *p = arr;

    printf("sizeof(arr) = %zu\n", sizeof(arr));
    printf("sizeof(p)   = %zu\n", sizeof(p));
    return 0;
}
```

**출력**

```text
sizeof(arr) = 12
sizeof(p)   = 8
```

**코드 해석**

- `sizeof(arr)`는 배열 전체의 크기입니다. `int` 4바이트가 3칸이라 12입니다. 배열 이름이 첫 칸의 주소로 바뀌는 규칙에는 예외가 있는데, `sizeof` 안에 쓴 배열 이름은 주소로 바뀌지 않고 배열 전체를 뜻합니다. 09-3의 `sizeof(a) / sizeof(a[0])`가 칸 개수를 구할 수 있었던 것도 이 예외 덕분입니다.
- `sizeof(p)`는 포인터 변수 하나의 크기입니다. 64비트 프로그램에서 주소는 8바이트이므로 8입니다. `p`가 몇 칸짜리 배열을 가리키든 8입니다.
- 그래서 포인터만 가지고는 `sizeof`로 배열의 칸 개수를 구할 수 없습니다. `sizeof(p) / sizeof(p[0])`은 `8 / 4 = 2`라는 엉뚱한 값이 됩니다.

둘째, 포인터 변수에는 다른 주소를 대입할 수 있지만 배열 이름에는 대입할 수 없습니다. 포인터에 1을 더하면 다음 칸을 가리키는데(13-3에서 자세히 다룹니다), `p`에는 그 주소를 다시 넣을 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 10, 20, 30 };
    int *p = arr;

    printf("%d\n", *p);
    p = p + 1;
    printf("%d\n", *p);
    p = p + 1;
    printf("%d\n", *p);
    return 0;
}
```

**출력**

```text
10
20
30
```

**코드 해석**

- 처음 `p`는 `arr[0]`을 가리키므로 `10`이 나옵니다.
- `p = p + 1;` 뒤에는 `arr[1]`을 가리켜 `20`, 한 번 더 하면 `arr[2]`를 가리켜 `30`이 나옵니다. `p`는 변수라서 담은 주소를 바꿀 수 있습니다.

같은 일을 배열 이름에 하면 빌드되지 않습니다.

```c
int arr[3] = { 10, 20, 30 };
arr = arr + 1;
```

Visual Studio는 둘째 줄에 오류 `C2106: '=': 왼쪽 피연산자는 l-value이어야 합니다`를 냅니다. 09-10에서 `b = a;`로 배열을 대입하려 했을 때와 같은 오류입니다. 배열 이름은 그 배열이 놓인 자리를 뜻하고, 배열은 선언된 자리에서 움직이지 않으므로 다른 주소를 대입할 수 없습니다.

| 비교 | 배열 이름 `arr` | 포인터 변수 `p` |
|---|---|---|
| 정체 | 칸 여러 개로 된 배열 전체 | 주소 하나를 담는 변수 |
| 식 안에서의 값 | 첫 칸의 주소 | 담고 있는 주소 |
| `sizeof` | 배열 전체 크기 (`12`) | 주소 크기 (`8`) |
| 다른 주소 대입 | 불가 (오류 C2106) | 가능 (`p = p + 1;`) |

### 13-3 포인터에 정수 더하기

포인터에 정수를 더하거나 빼는 것을 **포인터 연산**이라고 합니다. 주소는 바이트 단위 번호이지만, `p + 1`은 주소를 1바이트 늘리는 것이 아닙니다. **`p`가 가리키는 자료형 한 개의 크기만큼** 늘립니다. `int *`이면 4바이트, `double *`이면 8바이트, `char *`이면 1바이트입니다. 세 자료형의 포인터를 나란히 놓고 확인합니다.

```c
#include <stdio.h>

int main(void)
{
    int nums[3] = { 10, 20, 30 };
    double reals[3] = { 1.5, 2.5, 3.5 };
    char chars[3] = { 'A', 'B', 'C' };
    int *ip = nums;
    double *dp = reals;
    char *cp = chars;

    printf("int   : %p %p %p\n", ip, ip + 1, ip + 2);
    printf("double: %p %p %p\n", dp, dp + 1, dp + 2);
    printf("char  : %p %p %p\n", cp, cp + 1, cp + 2);
    printf("값    : %d %.1f %c\n", *(ip + 1), *(dp + 1), *(cp + 1));
    return 0;
}
```

**실행 결과(한 예)**

```text
int   : 000000D4C24FF6A8 000000D4C24FF6AC 000000D4C24FF6B0
double: 000000D4C24FF6D8 000000D4C24FF6E0 000000D4C24FF6E8
char  : 000000D4C24FF704 000000D4C24FF705 000000D4C24FF706
값    : 20 2.5 B
```

**코드 해석**

| 포인터 | 가리키는 자료형 | 크기 | `+ 1` 할 때 주소 변화 | 위 결과 |
|---|---|---|---|---|
| `ip` | `int` | 4바이트 | 4 증가 | `6A8` → `6AC` → `6B0` |
| `dp` | `double` | 8바이트 | 8 증가 | `6D8` → `6E0` → `6E8` |
| `cp` | `char` | 1바이트 | 1 증가 | `704` → `705` → `706` |

- 주소 숫자는 실행마다 다르지만, 한 줄 안에서 주소가 커지는 간격(4, 8, 1)은 언제나 같습니다.
- 마지막 줄은 각 포인터에 1을 더한 곳의 값입니다. 세 경우 모두 1번 칸의 값 `20`, `2.5`, `B`가 나옵니다.

왜 자료형 크기만큼 움직일까요? `int` 배열에서 `ip + 1`이 1바이트만 움직인다면 아래 그림의 `0x1001`을 가리키게 됩니다. 그 자리는 `10`을 이루는 4바이트 중 둘째 바이트라서 거기서부터 4바이트를 읽으면 의미 없는 값이 나옵니다. 자료형 크기만큼 움직여야 정확히 다음 칸의 시작에 닿습니다.

```text
주소     0x1000 0x1001 0x1002 0x1003 0x1004 ...    0x1008 ...
        ┌──────────────────────────┬─────────────┬─────────────┐
nums    │            10            │     20      │     30      │
        └──────────────────────────┴─────────────┴─────────────┘
         ▲                          ▲             ▲
         ip                         ip + 1        ip + 2
         (0x1000)                   (0x1004)      (0x1008)
```

그래서 `ip + i`는 언제나 "`ip`에서 `i`칸 뒤"입니다. 바이트 수를 직접 계산할 필요가 없습니다. 이 규칙 덕분에 배열의 `i`번 칸의 주소는 자료형과 상관없이 `arr + i`입니다.

#### 포인터를 앞뒤로 옮기기

`p + 1`은 새 주소를 계산만 할 뿐 `p`는 그대로입니다. `p` 자체를 옮기려면 결과를 `p`에 다시 넣습니다. 03장의 복합 대입과 증감 연산자도 포인터에 그대로 쓸 수 있습니다.

| 식 | 뜻 |
|---|---|
| `p++` 또는 `++p` | 한 칸 뒤로 (`p = p + 1`) |
| `p--` 또는 `--p` | 한 칸 앞으로 (`p = p - 1`) |
| `p += 2` | 두 칸 뒤로 |
| `p = p - 2` | 두 칸 앞으로 |

```c
#include <stdio.h>

int main(void)
{
    int arr[5] = { 10, 20, 30, 40, 50 };
    int *p = arr;

    p++;
    printf("p++ 뒤    : %d\n", *p);
    p += 2;
    printf("p += 2 뒤 : %d\n", *p);
    p--;
    printf("p-- 뒤    : %d\n", *p);
    p = p - 2;
    printf("p - 2 뒤  : %d\n", *p);
    return 0;
}
```

**출력**

```text
p++ 뒤    : 20
p += 2 뒤 : 40
p-- 뒤    : 30
p - 2 뒤  : 10
```

**코드 해석**

| 실행한 줄 | `p`가 가리키는 칸 | `*p` |
|---|---|---|
| 시작 | `arr[0]` | 10 |
| `p++;` | `arr[1]` | 20 |
| `p += 2;` | `arr[3]` | 40 |
| `p--;` | `arr[2]` | 30 |
| `p = p - 2;` | `arr[0]` | 10 |

- 포인터를 옮길 때는 언제나 그 배열 안에 머물러야 합니다. `p`가 `arr[0]`을 가리킬 때 `p--`를 하면 배열 앞의 엉뚱한 칸을 가리키게 되고, 거기서 읽고 쓰는 것은 09-2의 범위 밖 접근과 같습니다.

#### 두 포인터의 차

같은 배열 안을 가리키는 두 포인터는 서로 뺄 수 있습니다. 결과는 바이트 수가 아니라 **두 포인터 사이의 칸 수**입니다. 더하기가 칸 단위로 움직였으니 빼기도 칸 단위로 셉니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[6] = { 5, 10, 15, 20, 25, 30 };
    int *p = &arr[1];
    int *q = &arr[4];

    printf("q - p   = %d\n", (int)(q - p));
    printf("p - q   = %d\n", (int)(p - q));
    printf("q - arr = %d\n", (int)(q - arr));
    return 0;
}
```

**출력**

```text
q - p   = 3
p - q   = -3
q - arr = 4
```

**코드 해석**

```text
인덱스   [0]  [1]  [2]  [3]  [4]  [5]
arr       5   10   15   20   25   30
               ▲              ▲
               p              q
               └──── 3칸 ─────┘
```

- `q`는 `p`보다 주소가 12바이트 크지만, `q - p`는 `12 / 4`인 `3`입니다. 칸 수로 셉니다.
- 순서를 바꾸면 음수 `-3`이 됩니다.
- `q - arr`는 배열의 시작에서 `q`까지의 칸 수, 즉 `q`가 가리키는 칸의 **인덱스** `4`입니다. 포인터로 배열을 돌다가 지금 몇 번 칸인지 알고 싶을 때 이 계산을 씁니다.
- 두 포인터의 차는 `int`가 아닌 정수 자료형이라서, 09-3의 `sizeof` 결과처럼 `(int)`로 바꿔 `%d`로 출력합니다.
- 서로 다른 배열을 가리키는 두 포인터의 차는 의미가 없습니다. 같은 배열 안에서만 뺍니다.

### 13-4 `*(p + i)`와 `p[i]`

`p + i`가 `i`칸 뒤의 주소이므로, 그 칸의 값은 `*(p + i)`입니다. C에서 대괄호 표기 `p[i]`는 바로 이 `*(p + i)`를 줄여 쓴 것입니다. 배열 이름도 첫 칸의 주소이므로 같은 규칙이 적용되어, `arr[i]`는 `*(arr + i)`와 같습니다.

| 표기 | 뜻 |
|---|---|
| `p + i` | `p`에서 `i`칸 뒤의 주소 |
| `*(p + i)` | 그 주소에 있는 칸 |
| `p[i]` | `*(p + i)`를 줄여 쓴 것 |
| `arr[i]` | `*(arr + i)`를 줄여 쓴 것 |

네 가지 표기가 모두 같은 칸을 읽는지 확인합니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[4] = { 3, 6, 9, 12 };
    int *p = arr;
    int i;

    for (i = 0; i < 4; i++)
    {
        printf("%d: %d %d %d %d\n", i, arr[i], *(arr + i), p[i], *(p + i));
    }
    return 0;
}
```

**출력**

```text
0: 3 3 3 3
1: 6 6 6 6
2: 9 9 9 9
3: 12 12 12 12
```

**코드 해석**

- 한 줄의 네 값이 모두 같습니다. 배열 이름에 `*`와 `+`를 쓸 수 있고, 포인터에 대괄호를 쓸 수 있다는 뜻입니다.
- 지금까지 써 온 `arr[i]`도 컴퓨터 안에서는 "첫 칸 주소에서 `i`칸 뒤로 가서 그 칸을 읽는다"는 포인터 연산으로 처리됩니다. 인덱스가 1이 아니라 0부터 시작하는 이유도 여기에 있습니다. 첫 칸은 시작 주소에서 0칸 뒤이기 때문입니다.

#### `p[i]`는 `p`가 가리키는 곳에서부터 센다

`p[i]`의 `i`는 배열의 처음이 아니라 **`p`가 가리키는 칸에서부터** 셉니다. `p`가 배열 중간을 가리키면 `p[0]`도 배열 중간의 칸입니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[5] = { 10, 20, 30, 40, 50 };
    int *p = &arr[2];

    printf("p[0]  = %d\n", p[0]);
    printf("p[1]  = %d\n", p[1]);
    printf("p[-1] = %d\n", p[-1]);
    return 0;
}
```

**출력**

```text
p[0]  = 30
p[1]  = 40
p[-1] = 20
```

**코드 해석**

```text
인덱스      [0]   [1]   [2]   [3]   [4]
arr         10    20    30    40    50
                 p[-1] p[0]  p[1]
                        ▲
                        p
```

- `p`가 `arr[2]`를 가리키므로 `p[0]`은 `*(p + 0)`, 즉 `arr[2]`의 30입니다.
- `p[1]`은 `*(p + 1)`이라 `arr[3]`의 40입니다.
- `p[-1]`은 `*(p - 1)`이라 `arr[1]`의 20입니다. 배열 이름에는 음수 인덱스를 쓰면 범위 밖이 되지만, 포인터는 배열 안의 앞쪽 칸을 가리킬 수 있습니다. 이때도 결과 칸이 배열 안에 있어야 합니다.

#### 괄호를 빠뜨리면 다른 뜻이 된다

`*(p + 1)`의 괄호는 꼭 필요합니다. `*`는 `+`보다 먼저 계산되므로, 괄호 없이 `*p + 1`이라고 쓰면 "`p`가 가리키는 값에 1을 더한 것"이 됩니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 10, 20, 30 };
    int *p = arr;

    printf("*(p + 1) = %d\n", *(p + 1));
    printf("*p + 1   = %d\n", *p + 1);
    return 0;
}
```

**출력**

```text
*(p + 1) = 20
*p + 1   = 11
```

**코드 해석**

| 식 | 계산 순서 | 결과 |
|---|---|---|
| `*(p + 1)` | 주소를 한 칸 옮김 → 그 칸의 값 | `arr[1]` = 20 |
| `*p + 1` | `p`가 가리키는 값 → 거기에 1 더함 | `arr[0] + 1` = 11 |

- 두 식 모두 오류 없이 빌드되므로 실수해도 Visual Studio가 알려 주지 않습니다. 다음 칸을 원할 때는 괄호를 꼭 씁니다. 헷갈리면 `p[1]`처럼 대괄호 표기를 쓰면 됩니다.

#### 두 표기로 칸의 값 바꾸기

`p[i]`와 `*(p + i)`는 칸 그 자체이므로 대입 연산자 왼쪽에 써서 값을 바꿀 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 10, 20, 30 };
    int *p = arr;

    p[1] = 200;
    *(p + 2) = 300;
    printf("%d %d %d\n", arr[0], arr[1], arr[2]);
    return 0;
}
```

**출력**

```text
10 200 300
```

**코드 해석**

- `p[1] = 200;`은 `arr[1]`을, `*(p + 2) = 300;`은 `arr[2]`를 바꿉니다.
- 바꾼 뒤 `arr`로 출력해도 바뀐 값이 나옵니다. `p`와 `arr`는 같은 메모리를 가리키기 때문입니다.

### 13-5 포인터로 배열 돌기

09장에서는 인덱스 `i`를 0부터 늘리며 `arr[i]`로 배열을 돌았습니다. 포인터를 쓰면 인덱스 없이 **포인터 자체를 한 칸씩 옮기며** 돌 수 있습니다. 시작은 첫 칸 `arr`, 끝은 마지막 칸의 바로 다음 주소 `arr + n`입니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[5] = { 80, 95, 70, 100, 65 };
    int n = (int)(sizeof(arr) / sizeof(arr[0]));
    int *p;

    for (p = arr; p < arr + n; p++)
    {
        printf("%d ", *p);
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

| `p` | `p < arr + 5` | `*p` | 출력 |
|---|---|---|---|
| `arr + 0` | 참 | 80 | `80` |
| `arr + 1` | 참 | 95 | `95` |
| `arr + 2` | 참 | 70 | `70` |
| `arr + 3` | 참 | 100 | `100` |
| `arr + 4` | 참 | 65 | `65` |
| `arr + 5` | 거짓 | 읽지 않음 | 반복 끝 |

- `p = arr`: 첫 칸에서 시작합니다. `int i = 0`에 해당합니다.
- `p < arr + n`: 같은 배열 안의 두 주소는 `<`, `>`, `==` 같은 비교 연산자로 비교할 수 있습니다. 뒤쪽 칸일수록 주소가 큽니다. `i < n`에 해당합니다.
- `p++`: 다음 칸으로 옮깁니다. `i++`에 해당합니다.
- `arr + n`은 마지막 칸 `arr[4]`의 바로 다음 자리입니다. 이 주소는 비교에 쓰는 것까지만 괜찮고, `*(arr + n)`으로 읽으면 범위 밖 접근입니다. 반복 조건이 거짓이 되어 읽기 전에 멈추므로 안전합니다.

#### 합계와 최댓값을 포인터로 구하기

09장의 합계와 최댓값 패턴도 포인터로 쓸 수 있습니다. 최댓값의 위치는 인덱스 대신 **최댓값 칸을 가리키는 포인터**로 기억하고, 인덱스가 필요하면 13-3의 두 포인터의 차로 구합니다.

```c
#include <stdio.h>

int main(void)
{
    int nums[] = { 23, 7, 41, 15, 9 };
    int n = (int)(sizeof(nums) / sizeof(nums[0]));
    int sum = 0;
    int *maxp = nums;
    int *p;

    for (p = nums; p < nums + n; p++)
    {
        sum += *p;
        if (*p > *maxp)
        {
            maxp = p;
        }
    }

    printf("합계: %d\n", sum);
    printf("최댓값: %d (인덱스 %d)\n", *maxp, (int)(maxp - nums));
    return 0;
}
```

**출력**

```text
합계: 95
최댓값: 41 (인덱스 2)
```

**코드 해석**

| `p`가 가리키는 칸 | `*p` | 더한 뒤 `sum` | `*p > *maxp` | 비교 뒤 `maxp` |
|---|---|---|---|---|
| 시작 | | 0 | | `nums + 0` (23) |
| `nums[0]` | 23 | 23 | 23 > 23 거짓 | `nums + 0` (23) |
| `nums[1]` | 7 | 30 | 7 > 23 거짓 | `nums + 0` (23) |
| `nums[2]` | 41 | 71 | 41 > 23 참 | `nums + 2` (41) |
| `nums[3]` | 15 | 86 | 15 > 41 거짓 | `nums + 2` (41) |
| `nums[4]` | 9 | 95 | 9 > 41 거짓 | `nums + 2` (41) |

- `maxp`는 첫 칸을 가리키며 시작합니다. 09-6에서 `max`를 첫 칸의 값으로 시작한 것과 같은 이유입니다.
- `maxp = p;`는 값을 복사하지 않고 "지금 가장 큰 칸이 어디인지"만 기억합니다. 최댓값은 `*maxp`로 꺼냅니다.
- `maxp - nums`는 `nums + 2`와 `nums` 사이의 칸 수 2, 즉 최댓값의 인덱스입니다.

#### 포인터로 입력받기

`scanf`는 값을 넣을 칸의 주소를 받습니다. 09-4에서는 `&nums[i]`로 주소를 구했습니다. 포인터 `p`는 그 자체가 칸의 주소이므로 `&` 없이 `p`를 그대로 넘깁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int nums[5];
    int *p;

    for (p = nums; p < nums + 5; p++)
    {
        scanf("%d", p);
    }

    for (p = nums; p < nums + 5; p++)
    {
        printf("%d ", *p);
    }
    printf("\n");
    return 0;
}
```

**입력**

```text
3 8 1 9 4
```

**출력**

```text
3 8 1 9 4
```

**코드 해석**

| 같은 칸의 주소를 쓰는 방법 | 모양 |
|---|---|
| 칸에 `&`를 붙인다 | `scanf("%d", &nums[i]);` |
| 배열 이름에 인덱스를 더한다 | `scanf("%d", nums + i);` |
| 그 칸을 가리키는 포인터를 쓴다 | `scanf("%d", p);` |

- 세 줄은 모두 같은 주소를 넘깁니다. `&nums[i]`는 `&*(nums + i)`이고, 주소로 칸을 찾아간 뒤(`*`) 다시 그 칸의 주소를 구하므로(`&`) 결국 `nums + i`입니다.
- `scanf("%d", &p);`라고 쓰면 안 됩니다. `&p`는 배열 칸의 주소가 아니라 포인터 변수 `p` 자신이 있는 자리의 주소입니다.
- 두 번째 반복문은 `p = nums`로 다시 처음부터 시작합니다. 첫 번째 반복이 끝났을 때 `p`는 배열의 끝 `nums + 5`에 가 있기 때문입니다.

#### 자주 하는 실수: 다 돈 포인터를 다시 쓰기

포인터를 옮기며 배열을 한 번 돌고 나면, 포인터는 배열의 끝 `arr + n`에 가 있습니다. 처음으로 되돌리지 않고 다시 돌면 반복이 한 번도 실행되지 않습니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 1, 2, 3 };
    int *p = arr;

    printf("첫 번째: ");
    while (p < arr + 3)
    {
        printf("%d ", *p);
        p++;
    }
    printf("\n");

    printf("두 번째: ");
    while (p < arr + 3)
    {
        printf("%d ", *p * 10);
        p++;
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
첫 번째: 1 2 3
두 번째:
```

**코드 해석**

- 첫 번째 반복이 끝났을 때 `p`는 `arr + 3`입니다. 두 번째 반복의 조건 `p < arr + 3`이 처음부터 거짓이라 아무것도 출력하지 않습니다.
- `printf("두 번째: ");` 바로 다음 줄에 `p = arr;`를 넣으면 `두 번째: 10 20 30`이 출력됩니다. `for (p = arr; ...)` 모양으로 쓰면 시작할 때마다 `p = arr`가 실행되므로 이 실수를 막을 수 있습니다.

### 13-6 포인터로 문자열 돌기

문자열은 끝에 `'\0'`이 있는 `char` 배열입니다. `char *` 포인터를 첫 글자에 두고 `'\0'`을 만날 때까지 한 칸씩 옮기면 문자열의 모든 글자를 차례로 볼 수 있습니다. 문자열은 칸 개수가 아니라 `'\0'`으로 끝을 알기 때문에, 끝 주소를 따로 계산할 필요가 없습니다.

```c
#include <stdio.h>

int main(void)
{
    char word[] = "Hello";
    char *s = word;

    while (*s != '\0')
    {
        printf("%c\n", *s);
        s++;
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

| `s`가 가리키는 칸 | `*s` | `*s != '\0'` | 동작 |
|---|---|---|---|
| `word[0]` | `'H'` | 참 | `H` 출력, `s++` |
| `word[1]` | `'e'` | 참 | `e` 출력, `s++` |
| `word[2]` | `'l'` | 참 | `l` 출력, `s++` |
| `word[3]` | `'l'` | 참 | `l` 출력, `s++` |
| `word[4]` | `'o'` | 참 | `o` 출력, `s++` |
| `word[5]` | `'\0'` | 거짓 | 반복 끝 |

- 09-12의 `while (word[i] != '\0')`와 같은 일을 합니다. 인덱스 `i`를 늘리는 대신 포인터 `s`를 옮깁니다.
- `char` 배열이므로 포인터도 `char *`입니다. `s++`는 `char` 크기인 1바이트씩 움직여 정확히 다음 글자로 갑니다.

#### 문자열 길이: 끝 포인터 - 시작 포인터

`'\0'`에서 멈춘 포인터와 시작 주소의 차는 그 사이의 칸 수, 즉 글자 수입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[20];
    char *s;

    scanf("%19s", word);

    s = word;
    while (*s != '\0')
    {
        s++;
    }

    printf("%s의 길이: %d\n", word, (int)(s - word));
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

```text
인덱스   [0]  [1]  [2]  [3]  [4]  [5]
word     'a'  'p'  'p'  'l'  'e'  '\0'
          ▲                        ▲
         word                      s (반복이 끝났을 때)
          └──────── 5칸 ───────────┘
```

- 반복문 본문은 `s++` 하나뿐입니다. 글자를 셀 변수 없이 끝까지 가기만 합니다.
- 반복이 끝나면 `s`는 `'\0'`이 있는 `word + 5`를 가리킵니다. `s - word`는 5이고, 이것이 글자 수입니다.
- `%19s`는 06-20처럼 20칸 배열에 `'\0'` 자리를 남기고 최대 19글자만 읽게 합니다.

#### 문자열 중간부터 출력하기

`printf`의 `%s`는 넘겨받은 **주소부터** `'\0'`이 나올 때까지 글자를 출력합니다(06-20). 그래서 첫 칸이 아닌 중간 칸의 주소를 넘기면 그 칸부터 끝까지 출력됩니다.

```c
#include <stdio.h>

int main(void)
{
    char word[] = "basketball";

    printf("%s\n", word);
    printf("%s\n", word + 6);
    printf("%s\n", &word[3]);
    printf("%c\n", *(word + 6));
    return 0;
}
```

**출력**

```text
basketball
ball
ketball
b
```

**코드 해석**

```text
인덱스  [0] [1] [2] [3] [4] [5] [6] [7] [8] [9] [10]
word     b   a   s   k   e   t   b   a   l   l   \0
                     ▲           ▲
                &word[3]      word + 6
```

- `word + 6`은 6번 칸 `'b'`의 주소입니다. 거기서부터 `'\0'`까지 `ball`이 출력됩니다.
- `&word[3]`은 `word + 3`과 같은 주소라 `ketball`이 출력됩니다.
- `%c`에는 주소가 아니라 글자 하나를 넘겨야 하므로 `*(word + 6)`처럼 `*`로 칸의 값을 꺼냅니다. `%s`에는 주소, `%c`에는 값입니다.

#### 포인터로 글자 바꾸기

포인터가 가리키는 칸에 대입하면 배열의 글자가 바뀝니다. 09-14의 대문자 바꾸기를 포인터로 쓰면 다음과 같습니다.

```c
#include <stdio.h>

int main(void)
{
    char text[] = "Hello, World!";
    char *s;

    for (s = text; *s != '\0'; s++)
    {
        if (*s >= 'a' && *s <= 'z')
        {
            *s = *s - 'a' + 'A';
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

- `for`의 세 자리가 `s = text`(시작), `*s != '\0'`(끝 검사), `s++`(다음 글자)입니다.
- `*s = *s - 'a' + 'A';`는 `s`가 가리키는 칸의 소문자를 대문자로 바꿔 그 칸에 다시 씁니다. `text`의 칸이 직접 바뀌므로 반복이 끝난 뒤 `text`를 출력하면 바뀐 문자열이 나옵니다.

### 13-7 문자열 리터럴과 `const char *`

코드에 큰따옴표로 직접 적은 문자열을 **문자열 리터럴**이라고 했습니다(05-7). 프로그램을 빌드하면 문자열 리터럴은 끝에 `'\0'`이 붙은 `char` 배열로 프로그램 안에 저장되고, 프로그램이 실행되는 내내 메모리에 있습니다. 그리고 배열 이름처럼, 식 안에 쓴 문자열 리터럴은 **그 첫 글자의 주소**가 됩니다. 그래서 문자열 리터럴을 포인터에 담을 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    const char *msg = "Hello";

    printf("%s\n", msg);
    printf("%c\n", msg[1]);
    printf("%c\n", *(msg + 4));
    printf("%s\n", msg + 2);
    printf("%zu\n", sizeof(msg));
    return 0;
}
```

**출력**

```text
Hello
e
o
llo
8
```

**코드 해석**

- `msg`에는 문자열 `"Hello"` 전체가 아니라 첫 글자 `'H'`의 주소만 들어 있습니다. `sizeof(msg)`가 글자 수와 상관없이 주소 크기 8인 것이 그 증거입니다.
- 주소가 있으므로 지금까지의 규칙이 모두 통합니다. `msg[1]`은 `'e'`, `*(msg + 4)`는 `'o'`, `msg + 2`부터 `%s`로 출력하면 `llo`입니다.
- `const char *`는 "가리키는 `char`를 이 포인터로는 바꾸지 않는다"는 뜻입니다. 05-3의 `const` 변수가 값을 바꿀 수 없는 변수였던 것처럼, `const char *`로 가리킨 글자는 이 포인터로 바꿀 수 없습니다.

#### 배열에 담은 문자열과 포인터로 가리킨 문자열

같은 `"Hello"`라도 `char` 배열을 초기화하는 것과 포인터에 담는 것은 메모리 모양이 다릅니다.

```c
#include <stdio.h>

int main(void)
{
    char arr[] = "Hello";
    const char *ptr = "Hello";

    printf("sizeof(arr) = %zu\n", sizeof(arr));
    printf("sizeof(ptr) = %zu\n", sizeof(ptr));

    arr[0] = 'J';
    printf("%s %s\n", arr, ptr);
    return 0;
}
```

**출력**

```text
sizeof(arr) = 6
sizeof(ptr) = 8
Jello Hello
```

**코드 해석**

```text
char arr[] = "Hello";               const char *ptr = "Hello";

arr (6바이트, 내 배열)               ptr (8바이트, 주소 하나)
┌───┬───┬───┬───┬───┬────┐          ┌──────────┐
│ H │ e │ l │ l │ o │ \0 │          │  0x5000  │
└───┴───┴───┴───┴───┴────┘          └────┬─────┘
 글자를 바꿀 수 있음                      │
                                         ▼  주소 0x5000
                                ┌───┬───┬───┬───┬───┬────┐
                                │ H │ e │ l │ l │ o │ \0 │  문자열 리터럴
                                └───┴───┴───┴───┴───┴────┘  (바꾸면 안 됨)
```

- `char arr[] = "Hello";`는 리터럴의 글자 6개를 **내 배열 `arr`에 복사**합니다. `arr`는 6칸짜리 보통 배열이므로 `arr[0] = 'J';`로 글자를 바꿀 수 있습니다.
- `const char *ptr = "Hello";`는 글자를 복사하지 않고, 리터럴이 있는 곳의 **주소만** 담습니다. `ptr`는 8바이트짜리 포인터입니다.
- `arr`를 `Jello`로 바꿔도 `ptr`가 가리키는 리터럴은 `Hello` 그대로입니다. 둘은 서로 다른 메모리입니다.

#### 문자열 리터럴은 바꾸면 안 된다

`const` 없이 `char *`로 리터럴을 가리키는 것도 Visual Studio에서 빌드됩니다. 그런데 그 포인터로 글자를 바꾸면 문제가 생깁니다.

```c
char *p = "Hello";
p[0] = 'J';
```

C 표준은 문자열 리터럴을 바꿨을 때 무슨 일이 일어날지 정해 두지 않았습니다. 리터럴을 읽기 전용 메모리에 두는 빌드 설정(예: Visual Studio의 Release 구성)에서는 `p[0] = 'J';` 줄을 실행하는 순간 쓰기 액세스 위반이 일어나 프로그램이 강제 종료됩니다. 설정에 따라서는 아무 일 없는 것처럼 보이기도 하지만, 어느 쪽이든 믿고 쓸 수 없는 코드입니다.

`const char *`로 가리키면 이런 줄을 빌드 단계에서 막을 수 있습니다.

```c
const char *p = "Hello";
p[0] = 'J';
```

Visual Studio는 둘째 줄에 **오류 C2166**을 냅니다. 05-3에서 `const` 변수에 값을 넣으려 했을 때 본 것과 같은 오류로, "`const`인 대상에 값을 넣으려 했다"는 뜻입니다. 실행하다가 강제 종료되는 대신 빌드할 때 바로 알 수 있으므로, **문자열 리터럴을 가리키는 포인터는 `const char *`로 선언합니다.** 글자를 바꿔야 하는 문자열이라면 포인터 대신 `char arr[] = "Hello";`처럼 배열에 복사해서 씁니다.

#### `const char *` 포인터는 다른 문자열을 가리킬 수 있다

`const char *`의 `const`는 **가리키는 글자**에 붙은 것입니다. 포인터 변수 자신은 보통 변수라서 다른 문자열의 주소를 새로 담을 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    const char *msg = "Ready";

    printf("%s\n", msg);
    msg = "Go!";
    printf("%s\n", msg);
    return 0;
}
```

**출력**

```text
Ready
Go!
```

**코드 해석**

- `msg = "Go!";`는 글자를 바꾸는 것이 아니라 `msg`가 다른 리터럴 `"Go!"`의 첫 글자를 가리키게 합니다. `"Ready"`의 글자는 그대로 남아 있습니다.
- 배열이었다면 `arr = "Go!";`는 오류 C2106입니다(13-2). 포인터이기 때문에 가능한 일입니다.

| 코드 (`const char *msg`일 때) | 가능한가 | 이유 |
|---|---|---|
| `printf("%s", msg);` | 가능 | 읽기만 함 |
| `msg[0]`, `*msg` 읽기 | 가능 | 읽기만 함 |
| `msg = "Go!";` | 가능 | 포인터 변수에 다른 주소를 넣음 |
| `msg[0] = 'X';` | 불가 (오류 C2166) | 가리키는 글자를 바꾸려 함 |
| `*msg = 'X';` | 불가 (오류 C2166) | 가리키는 글자를 바꾸려 함 |

### 13-8 포인터 배열

**포인터 배열**은 칸마다 포인터(주소)가 들어 있는 배열입니다. `int` 배열이 정수 여러 개를 담듯, 포인터 배열은 주소 여러 개를 담습니다. 선언은 보통 배열 선언에서 자료형 자리에 포인터 자료형을 쓰면 됩니다.

```c
int *ptrs[3];
```

`ptrs`는 칸이 3개인 배열이고, 각 칸의 자료형은 `int *`입니다. 먼저 정수 변수 세 개의 주소를 담아 봅니다.

```c
#include <stdio.h>

int main(void)
{
    int a = 10, b = 20, c = 30;
    int *ptrs[3] = { &a, &b, &c };
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%d ", *ptrs[i]);
    }
    printf("\n");

    for (i = 0; i < 3; i++)
    {
        *ptrs[i] += 5;
    }
    printf("a=%d b=%d c=%d\n", a, b, c);
    printf("sizeof(ptrs) = %zu\n", sizeof(ptrs));
    return 0;
}
```

**출력**

```text
10 20 30
a=15 b=25 c=35
sizeof(ptrs) = 24
```

**코드 해석**

```text
ptrs (주소 3개)
     ┌────────┐
 [0] │   &a   │ ───▶ a  [ 10 ]
     ├────────┤
 [1] │   &b   │ ───▶ b  [ 20 ]
     ├────────┤
 [2] │   &c   │ ───▶ c  [ 30 ]
     └────────┘
```

- `*ptrs[i]`는 대괄호가 먼저 계산됩니다. 09-4의 `&nums[i]`에서 `[]`가 `&`보다 먼저였던 것과 같습니다. `ptrs[i]`로 `i`번 칸의 주소를 꺼내고, `*`로 그 주소의 변수를 찾아갑니다.
- `*ptrs[i] += 5;`는 `a`, `b`, `c` 자체를 바꿉니다. 배열에 담긴 것이 값의 복사본이 아니라 주소이기 때문입니다.
- 포인터 한 칸이 8바이트이므로 3칸짜리 포인터 배열은 24바이트입니다.

#### 문자열 여러 개를 포인터 배열로 묶기

포인터 배열이 가장 많이 쓰이는 곳은 문자열 여러 개를 묶을 때입니다. 문자열 리터럴은 첫 글자의 주소이므로 `const char *` 칸에 담을 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    const char *names[3] = { "Kim", "Lee", "Park" };
    int n = (int)(sizeof(names) / sizeof(names[0]));
    int i;

    printf("sizeof(names) = %zu\n", sizeof(names));
    printf("이름 수 = %d\n", n);
    for (i = 0; i < n; i++)
    {
        printf("%d: %s (첫 글자 %c)\n", i, names[i], names[i][0]);
    }
    return 0;
}
```

**출력**

```text
sizeof(names) = 24
이름 수 = 3
0: Kim (첫 글자 K)
1: Lee (첫 글자 L)
2: Park (첫 글자 P)
```

**코드 해석**

```text
names (포인터 3개 = 24바이트)
     ┌──────────┐
 [0] │  0x5000  │ ───▶ ┌───┬───┬───┬────┐
     │          │      │ K │ i │ m │ \0 │
     ├──────────┤      └───┴───┴───┴────┘
 [1] │  0x6000  │ ───▶ ┌───┬───┬───┬────┐
     │          │      │ L │ e │ e │ \0 │
     ├──────────┤      └───┴───┴───┴────┘
 [2] │  0x7000  │ ───▶ ┌───┬───┬───┬───┬────┐
     │          │      │ P │ a │ r │ k │ \0 │
     └──────────┘      └───┴───┴───┴───┴────┘
```

- `const char *names[3]`은 "`const char *` 칸이 3개인 배열"입니다. 각 칸에는 문자열의 첫 글자 주소가 들어 있습니다.
- `sizeof(names)`는 글자 수와 상관없이 포인터 3개의 크기 24입니다. 글자들은 배열 밖, 각 리터럴이 있는 곳에 따로 있습니다. 그래서 `"Park"`처럼 길이가 다른 문자열도 칸 낭비 없이 묶을 수 있습니다.
- `sizeof(names) / sizeof(names[0])`은 `24 / 8 = 3`으로, 문자열이 몇 개인지 구합니다.
- `names[i]`는 `i`번 문자열의 주소라서 `%s`에 넘기면 그 문자열이 출력됩니다.
- `names[i][0]`은 왼쪽부터 계산합니다. `names[i]`가 주소이고, 그 주소에 `[0]`을 붙였으므로 그 문자열의 첫 글자입니다. `names[2][1]`이라면 `"Park"`의 `'a'`입니다.

#### 포인터만 맞바꿔 순서 바꾸기

포인터 배열의 두 칸을 맞바꾸면 출력 순서가 바뀝니다. 이때 움직이는 것은 8바이트짜리 주소뿐이고, 문자열의 글자는 제자리에 그대로 있습니다.

```c
#include <stdio.h>

int main(void)
{
    const char *names[3] = { "Kim", "Lee", "Park" };
    const char *temp;
    int i;

    temp = names[0];
    names[0] = names[2];
    names[2] = temp;

    for (i = 0; i < 3; i++)
    {
        printf("%s ", names[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
Park Lee Kim
```

**코드 해석**

- 09-9의 `temp`를 쓴 맞바꾸기와 같은 모양입니다. 맞바꾸는 값이 정수가 아니라 주소라서 `temp`도 `const char *`입니다.
- 맞바꾼 뒤 `names[0]`은 `"Park"`을, `names[2]`는 `"Kim"`을 가리킵니다. 글자를 한 자도 옮기지 않고 순서만 바꿨습니다. 긴 문자열 여러 개를 정렬할 때 이 방법을 쓰면 글자를 복사할 필요가 없습니다.

#### 번호로 문자열 고르기

게임 메뉴처럼 번호를 입력받아 그에 맞는 이름을 보여 줄 때 포인터 배열이 편합니다. 번호에서 1을 빼면 인덱스가 됩니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    const char *items[4] = { "검", "방패", "포션", "활" };
    int choice;
    int i;

    for (i = 0; i < 4; i++)
    {
        printf("%d. %s\n", i + 1, items[i]);
    }
    printf("번호를 고르세요: ");
    scanf("%d", &choice);

    if (choice >= 1 && choice <= 4)
    {
        printf("%s을(를) 골랐습니다.\n", items[choice - 1]);
    }
    else
    {
        printf("잘못된 번호입니다.\n");
    }
    return 0;
}
```

**실행 화면** (`3`은 키보드로 입력하고 Enter를 누른 것)

```text
1. 검
2. 방패
3. 포션
4. 활
번호를 고르세요: 3
포션을(를) 골랐습니다.
```

**코드 해석**

- 메뉴 번호는 1부터, 인덱스는 0부터이므로 `items[choice - 1]`로 꺼냅니다. 3을 입력하면 `items[2]`, 즉 `"포션"`입니다.
- `choice`가 1에서 4 사이인지 먼저 검사합니다. 검사 없이 `5`를 입력받아 `items[4]`를 읽으면 범위 밖의 엉뚱한 주소를 `%s`로 출력하게 되어 프로그램이 강제 종료될 수 있습니다.
- 한글 문자열도 리터럴이므로 같은 방법으로 담을 수 있습니다.

## 연습문제

`scanf`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다.

### 쉬움

#### 1. 포인터로 첫 값 읽기

배열 `{ 7, 14, 21 }`을 만들고, 포인터 `p`가 배열을 가리키게 한 뒤 `*p`로 첫 값을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
7
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 7, 14, 21 };
    int *p = arr;

    printf("%d\n", *p);
    return 0;
}
```

배열 이름 `arr`는 첫 칸의 주소이므로 `p`는 `arr[0]`을 가리킵니다.

</details>

#### 2. 세 번째 값 읽기

배열 `{ 5, 10, 15, 20, 25 }`에서 세 번째 값을 `*(p + 인덱스)` 모양으로 출력하세요. 대괄호는 선언에만 쓰세요.

**입력 예**: 없음

**출력 예**

```text
15
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[5] = { 5, 10, 15, 20, 25 };
    int *p = arr;

    printf("%d\n", *(p + 2));
    return 0;
}
```

세 번째 값은 인덱스 2이므로 첫 칸에서 2칸 뒤인 `p + 2`입니다.

</details>

#### 3. `p[i]`로 전체 출력

배열 `{ 3, 6, 9, 12 }`를 포인터 `p`에 담고, 반복문에서 `p[i]`로 모든 값을 한 줄에 출력하세요.

**입력 예**: 없음

**출력 예**

```text
3 6 9 12
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[4] = { 3, 6, 9, 12 };
    int *p = arr;
    int i;

    for (i = 0; i < 4; i++)
    {
        printf("%d ", p[i]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 4. `*(p + i)`로 거꾸로 출력

배열 `{ 1, 2, 3, 4, 5 }`를 마지막 칸부터 거꾸로 한 줄에 출력하세요. 칸을 읽을 때는 `*(p + i)` 모양만 쓰세요.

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
    int arr[5] = { 1, 2, 3, 4, 5 };
    int *p = arr;
    int i;

    for (i = 4; i >= 0; i--)
    {
        printf("%d ", *(p + i));
    }
    printf("\n");
    return 0;
}
```

</details>

#### 5. 포인터를 옮기며 출력

배열 `{ 4, 9, 1 }`의 모든 값을 한 줄에 출력하세요. 인덱스 변수 없이, 포인터 `p`를 `p++`로 한 칸씩 옮기세요.

**입력 예**: 없음

**출력 예**

```text
4 9 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 4, 9, 1 };
    int *p;

    for (p = arr; p < arr + 3; p++)
    {
        printf("%d ", *p);
    }
    printf("\n");
    return 0;
}
```

`arr + 3`은 마지막 칸의 바로 다음 주소라서, `p`가 거기에 닿으면 반복이 끝납니다.

</details>

#### 6. 포인터로 합계

배열 `{ 2, 5, 8, 1 }`의 합계를 포인터를 옮기며 구해 출력하세요.

**입력 예**: 없음

**출력 예**

```text
합계: 16
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[] = { 2, 5, 8, 1 };
    int n = (int)(sizeof(arr) / sizeof(arr[0]));
    int sum = 0;
    int *p;

    for (p = arr; p < arr + n; p++)
    {
        sum += *p;
    }
    printf("합계: %d\n", sum);
    return 0;
}
```

</details>

#### 7. 포인터로 한 칸 바꾸기

배열 `{ 1, 2, 3 }`의 가운데 칸을 포인터 `p`와 `*(p + 1)`을 써서 99로 바꾼 뒤, 배열을 `arr[i]`로 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1 99 3
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[3] = { 1, 2, 3 };
    int *p = arr;
    int i;

    *(p + 1) = 99;

    for (i = 0; i < 3; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
    return 0;
}
```

`p`와 `arr`는 같은 메모리를 가리키므로 포인터로 바꾼 값이 `arr[1]`에 그대로 보입니다.

</details>

#### 8. 모든 칸 두 배

배열 `{ 1, 2, 3, 4 }`의 모든 칸을 포인터를 옮기며 두 배로 바꾼 뒤, 배열을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
2 4 6 8
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[4] = { 1, 2, 3, 4 };
    int *p;
    int i;

    for (p = arr; p < arr + 4; p++)
    {
        *p = *p * 2;
    }

    for (i = 0; i < 4; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 9. 포인터로 입력받아 합계

정수 5개를 입력받아 배열에 저장하고 합계를 출력하세요. `scanf`에는 `&` 대신 포인터를 넘기세요.

**입력 예**

```text
1 2 3 4 5
```

**출력 예**

```text
합계: 15
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int nums[5];
    int sum = 0;
    int *p;

    for (p = nums; p < nums + 5; p++)
    {
        scanf("%d", p);
    }

    for (p = nums; p < nums + 5; p++)
    {
        sum += *p;
    }
    printf("합계: %d\n", sum);
    return 0;
}
```

`p`가 이미 칸의 주소이므로 `&`를 붙이지 않습니다. 두 번째 반복문은 `p = nums`로 다시 처음부터 시작합니다.

</details>

#### 10. 두 포인터 사이의 칸 수

`int a[8];`에서 `p`는 `a[1]`을, `q`는 `a[6]`을 가리키게 하고 `q - p`를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
q - p = 5
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[8] = { 0 };
    int *p = &a[1];
    int *q = &a[6];

    printf("q - p = %d\n", (int)(q - p));
    return 0;
}
```

두 주소는 20바이트 떨어져 있지만, 포인터의 차는 칸 수로 세므로 `20 / 4 = 5`입니다.

</details>

#### 11. 포인터로 한 글자씩 출력

띄어쓰기 없는 영어 단어 하나를 입력받아, `char *` 포인터를 옮기며 한 줄에 한 글자씩 출력하세요.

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
    char *s;

    scanf("%99s", word);

    for (s = word; *s != '\0'; s++)
    {
        printf("%c\n", *s);
    }
    return 0;
}
```

</details>

#### 12. 포인터의 차로 길이 구하기

띄어쓰기 없는 영어 단어 하나를 입력받아, 포인터를 `'\0'`까지 옮긴 뒤 `끝 포인터 - 시작 주소`로 글자 수를 출력하세요.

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
    char *s;

    scanf("%99s", word);

    s = word;
    while (*s != '\0')
    {
        s++;
    }
    printf("%d\n", (int)(s - word));
    return 0;
}
```

</details>

#### 13. 중간부터 출력

첫 줄에 띄어쓰기 없는 영어 단어, 둘째 줄에 정수 `k`를 입력받아 단어의 `k`번 칸부터 끝까지 출력하세요. `k`는 0 이상이고 단어 길이보다 작다고 정합니다.

**입력 예**

```text
superman
5
```

**출력 예**

```text
man
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    int k;

    scanf("%99s", word);
    scanf("%d", &k);

    printf("%s\n", word + k);
    return 0;
}
```

`word + k`는 `k`번 칸의 주소이고, `%s`는 그 주소부터 `'\0'`까지 출력합니다. `superman`의 5번 칸은 `m`입니다.

</details>

#### 14. 문자열 리터럴 가리키기

`const char *msg = "Game Over";`를 만들고, 문자열 전체, 첫 글자, 5번 칸부터의 문자열을 차례로 출력하세요.

**입력 예**: 없음

**출력 예**

```text
Game Over
첫 글자: G
뒷부분: Over
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *msg = "Game Over";

    printf("%s\n", msg);
    printf("첫 글자: %c\n", msg[0]);
    printf("뒷부분: %s\n", msg + 5);
    return 0;
}
```

`"Game Over"`는 `G`(0) `a`(1) `m`(2) `e`(3) 공백(4) `O`(5) 순서라서, 5번 칸부터 출력하면 `Over`입니다.

</details>

#### 15. 포인터 배열 출력

`const char *` 포인터 배열에 `"red"`, `"green"`, `"blue"`를 담고, 번호를 붙여 한 줄에 하나씩 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1. red
2. green
3. blue
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *colors[3] = { "red", "green", "blue" };
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%d. %s\n", i + 1, colors[i]);
    }
    return 0;
}
```

</details>

### 보통

#### 16. 최댓값과 최솟값의 위치

배열 `{ 23, 7, 41, 15, 9 }`에서 최댓값과 최솟값을 찾아 인덱스와 함께 출력하세요. 위치는 포인터 `maxp`, `minp`로 기억하고, 인덱스는 포인터의 차로 구하세요.

**입력 예**: 없음

**출력 예**

```text
최댓값: 41 (인덱스 2)
최솟값: 7 (인덱스 1)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int nums[] = { 23, 7, 41, 15, 9 };
    int n = (int)(sizeof(nums) / sizeof(nums[0]));
    int *maxp = nums;
    int *minp = nums;
    int *p;

    for (p = nums + 1; p < nums + n; p++)
    {
        if (*p > *maxp)
        {
            maxp = p;
        }
        if (*p < *minp)
        {
            minp = p;
        }
    }

    printf("최댓값: %d (인덱스 %d)\n", *maxp, (int)(maxp - nums));
    printf("최솟값: %d (인덱스 %d)\n", *minp, (int)(minp - nums));
    return 0;
}
```

두 포인터 모두 첫 칸에서 시작하므로 반복은 `nums + 1`부터 돌아도 됩니다.

</details>

#### 17. 포인터로 대문자 바꾸기

영어 단어 하나를 입력받아 소문자를 모두 대문자로 바꿔 출력하세요. 글자는 `char *` 포인터로 바꾸세요. 숫자와 대문자는 그대로 둡니다.

**입력 예**

```text
level99Up
```

**출력 예**

```text
LEVEL99UP
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    char *s;

    scanf("%99s", word);

    for (s = word; *s != '\0'; s++)
    {
        if (*s >= 'a' && *s <= 'z')
        {
            *s = *s - 'a' + 'A';
        }
    }
    printf("%s\n", word);
    return 0;
}
```

</details>

#### 18. 특정 글자 세기

첫 줄에 영어 단어, 둘째 줄에 글자 하나를 입력받아, 단어에 그 글자가 몇 번 나오는지 포인터를 옮기며 세어 출력하세요.

**입력 예**

```text
banana
a
```

**출력 예**

```text
a: 3개
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    char target;
    int count = 0;
    char *s;

    scanf("%99s", word);
    scanf(" %c", &target);

    for (s = word; *s != '\0'; s++)
    {
        if (*s == target)
        {
            count++;
        }
    }
    printf("%c: %d개\n", target, count);
    return 0;
}
```

`" %c"`의 앞 공백은 단어를 입력하고 누른 Enter를 건너뛰게 합니다(06-21).

</details>

#### 19. 포인터 두 개로 배열 뒤집기

배열 `{ 1, 2, 3, 4, 5, 6 }`을 배열 안에서 뒤집은 뒤 출력하세요. 인덱스 대신 첫 칸을 가리키는 `left`와 마지막 칸을 가리키는 `right` 두 포인터를 쓰고, 두 칸을 맞바꾼 뒤 `left`는 한 칸 뒤로, `right`는 한 칸 앞으로 옮기세요.

**입력 예**: 없음

**출력 예**

```text
6 5 4 3 2 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int arr[] = { 1, 2, 3, 4, 5, 6 };
    int n = (int)(sizeof(arr) / sizeof(arr[0]));
    int *left = arr;
    int *right = arr + n - 1;
    int *p;
    int temp;

    while (left < right)
    {
        temp = *left;
        *left = *right;
        *right = temp;
        left++;
        right--;
    }

    for (p = arr; p < arr + n; p++)
    {
        printf("%d ", *p);
    }
    printf("\n");
    return 0;
}
```

| 맞바꾸는 칸 | 바꾼 뒤 배열 |
|---|---|
| 시작 | 1 2 3 4 5 6 |
| `arr[0]`과 `arr[5]` | 6 2 3 4 5 1 |
| `arr[1]`과 `arr[4]` | 6 5 3 4 2 1 |
| `arr[2]`와 `arr[3]` | 6 5 4 3 2 1 |

세 번 바꾸고 나면 `left`는 `arr + 3`, `right`는 `arr + 2`가 되어 `left < right`가 거짓이므로 멈춥니다.

</details>

#### 20. 포인터 배열 거꾸로 출력

`const char *` 포인터 배열에 `"one"`, `"two"`, `"three"`, `"four"`를 담고, 마지막 문자열부터 거꾸로 한 줄에 하나씩 출력하세요. 문자열 개수는 `sizeof`로 구하세요.

**입력 예**: 없음

**출력 예**

```text
four
three
two
one
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *words[] = { "one", "two", "three", "four" };
    int n = (int)(sizeof(words) / sizeof(words[0]));
    int i;

    for (i = n - 1; i >= 0; i--)
    {
        printf("%s\n", words[i]);
    }
    return 0;
}
```

`sizeof(words)`는 포인터 4개의 크기 32이고 `sizeof(words[0])`은 8이라서 `n`은 4입니다.

</details>

#### 21. 직업 고르기

포인터 배열에 직업 `"전사"`, `"마법사"`, `"궁수"`를 담고 번호 목록을 출력한 뒤, 번호를 입력받아 고른 직업을 출력하세요. 1부터 3이 아니면 `없는 번호입니다.`를 출력하세요.

**입력 예 1**

```text
2
```

**출력 예 1**

```text
1. 전사
2. 마법사
3. 궁수
선택한 직업: 마법사
```

**입력 예 2**

```text
7
```

**출력 예 2**

```text
1. 전사
2. 마법사
3. 궁수
없는 번호입니다.
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    const char *jobs[3] = { "전사", "마법사", "궁수" };
    int choice;
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%d. %s\n", i + 1, jobs[i]);
    }
    scanf("%d", &choice);

    if (choice >= 1 && choice <= 3)
    {
        printf("선택한 직업: %s\n", jobs[choice - 1]);
    }
    else
    {
        printf("없는 번호입니다.\n");
    }
    return 0;
}
```

</details>

#### 22. 가장 긴 이름

포인터 배열 `{ "Kim", "Park", "Seo", "Hwang" }`에서 가장 긴 이름과 그 글자 수를 출력하세요. 각 이름의 길이는 `const char *` 포인터를 `'\0'`까지 옮긴 뒤 포인터의 차로 구하세요.

**입력 예**: 없음

**출력 예**

```text
가장 긴 이름: Hwang (5글자)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *names[] = { "Kim", "Park", "Seo", "Hwang" };
    int n = (int)(sizeof(names) / sizeof(names[0]));
    int best = 0;
    int bestLen = 0;
    int len;
    const char *s;
    int i;

    for (i = 0; i < n; i++)
    {
        s = names[i];
        while (*s != '\0')
        {
            s++;
        }
        len = (int)(s - names[i]);

        if (len > bestLen)
        {
            bestLen = len;
            best = i;
        }
    }

    printf("가장 긴 이름: %s (%d글자)\n", names[best], bestLen);
    return 0;
}
```

| `i` | 이름 | `len` | `bestLen` | `best` |
|---|---|---|---|---|
| 0 | Kim | 3 | 3 | 0 |
| 1 | Park | 4 | 4 | 1 |
| 2 | Seo | 3 | 4 | 1 |
| 3 | Hwang | 5 | 5 | 3 |

`s`는 리터럴을 가리키므로 `const char *`로 선언합니다. 글자를 읽기만 하고 바꾸지 않습니다.

</details>

### 어려움

#### 23. 포인터 두 개로 회문 판별

띄어쓰기 없는 영어 단어를 입력받아, 앞에서 읽어도 뒤에서 읽어도 같으면 `회문입니다`, 아니면 `회문이 아닙니다`를 출력하세요. 인덱스를 쓰지 말고, 첫 글자를 가리키는 `left`와 마지막 글자를 가리키는 `right` 두 포인터를 가운데로 옮기며 비교하세요.

**입력 예 1**

```text
racecar
```

**출력 예 1**

```text
회문입니다
```

**입력 예 2**

```text
rocket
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
    char *left;
    char *right;
    int same = 1;

    scanf("%99s", word);

    right = word;
    while (*right != '\0')
    {
        right++;
    }
    right--;

    left = word;
    while (left < right)
    {
        if (*left != *right)
        {
            same = 0;
            break;
        }
        left++;
        right--;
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

`right`를 `'\0'`까지 옮긴 뒤 한 칸 되돌리면 마지막 글자를 가리킵니다. `racecar`는 `r`과 `r`, `a`와 `a`, `c`와 `c`를 비교한 뒤 두 포인터가 가운데 `e`에서 만나 멈추므로 회문입니다. `rocket`은 첫 비교 `r`과 `t`부터 달라 바로 멈춥니다.

</details>

#### 24. 포인터만 옮겨 길이순 정렬

포인터 배열 `{ "Hwang", "Kim", "Park", "Jo" }`를 이름이 짧은 것부터 긴 것 순서로 정렬해 이름과 글자 수를 출력하세요. 먼저 각 이름의 길이를 포인터로 세어 `int` 배열 `len`에 넣고, 09장 연습문제 25의 선택 정렬로 정렬하되 맞바꿀 때 `names`의 포인터와 `len`의 값을 함께 맞바꾸세요. 문자열의 글자는 옮기지 않습니다.

**입력 예**: 없음

**출력 예**

```text
Jo (2)
Kim (3)
Park (4)
Hwang (5)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *names[] = { "Hwang", "Kim", "Park", "Jo" };
    int n = (int)(sizeof(names) / sizeof(names[0]));
    int len[4];
    const char *s;
    const char *tempName;
    int tempLen;
    int i, j, minIndex;

    for (i = 0; i < n; i++)
    {
        s = names[i];
        while (*s != '\0')
        {
            s++;
        }
        len[i] = (int)(s - names[i]);
    }

    for (i = 0; i < n - 1; i++)
    {
        minIndex = i;
        for (j = i + 1; j < n; j++)
        {
            if (len[j] < len[minIndex])
            {
                minIndex = j;
            }
        }

        tempName = names[i];
        names[i] = names[minIndex];
        names[minIndex] = tempName;

        tempLen = len[i];
        len[i] = len[minIndex];
        len[minIndex] = tempLen;
    }

    for (i = 0; i < n; i++)
    {
        printf("%s (%d)\n", names[i], len[i]);
    }
    return 0;
}
```

| `i` | 찾은 가장 짧은 이름 (위치) | 바꾼 뒤 `names` |
|---|---|---|
| 시작 | | Hwang Kim Park Jo |
| 0 | Jo (3) | Jo Kim Park Hwang |
| 1 | Kim (1) | Jo Kim Park Hwang |
| 2 | Park (2) | Jo Kim Park Hwang |

`names`와 `len`을 같은 인덱스끼리 함께 맞바꿔야 이름과 길이의 짝이 어긋나지 않습니다. `names`의 `const`는 가리키는 글자에 붙은 것이라 칸에 다른 주소를 넣는 것은 괜찮습니다.

</details>

#### 25. 문자열 압축

소문자로 된 영어 단어를 입력받아, 같은 글자가 연달아 나오는 구간마다 `글자` + `연달아 나온 개수`로 줄여 출력하세요. 각 구간의 시작을 가리키는 포인터 `start`와, 같은 글자가 끝날 때까지 옮기는 포인터 `s`를 쓰고, 개수는 `s - start`로 구하세요.

**입력 예 1**

```text
aaabccdddd
```

**출력 예 1**

```text
a3b1c2d4
```

**입력 예 2**

```text
hello
```

**출력 예 2**

```text
h1e1l2o1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[100];
    char *start;
    char *s;

    scanf("%99s", word);

    s = word;
    while (*s != '\0')
    {
        start = s;
        while (*s == *start)
        {
            s++;
        }
        printf("%c%d", *start, (int)(s - start));
    }
    printf("\n");
    return 0;
}
```

`aaabccdddd`를 처리하는 과정입니다.

| `start` 위치 | `*start` | 안쪽 반복이 끝난 `s` 위치 | `s - start` | 출력 |
|---|---|---|---|---|
| 0 | `a` | 3 (`b`) | 3 | `a3` |
| 3 | `b` | 4 (`c`) | 1 | `b1` |
| 4 | `c` | 6 (`d`) | 2 | `c2` |
| 6 | `d` | 10 (`'\0'`) | 4 | `d4` |

안쪽 반복은 `s`가 다른 글자를 만나면 멈춥니다. 마지막 구간에서는 `'\0'`이 `'d'`와 달라 멈추고, 바깥 반복의 조건 `*s != '\0'`이 거짓이 되어 끝납니다.

</details>

---

[<< 이전 문서](./12-pointer-basics.md) / [다음 문서 >>](./14-pointer-function.md)

[상위 문서로 돌아가기](./README.md)
