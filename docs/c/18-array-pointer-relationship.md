# Chapter 18 다차원 배열과 포인터의 관계

## 학습 목표

- 2차원 배열이 메모리에 행 순서대로 한 줄로 이어져 놓인다는 것을 그림으로 설명하고, `int *` 포인터 하나로 모든 칸을 차례로 읽는다.
- `arr[i]`는 i행 첫 칸의 주소이고 `arr`는 첫 행 전체의 주소라는 차이를 `sizeof`와 `+ 1`로 확인한다.
- 행 포인터 `int (*p)[3]`을 선언해서 쓰고, 포인터 배열 `int *p[3]`과 구분한다.
- `arr[i][j]`, `*(arr[i] + j)`, `*(*(arr + i) + j)`가 모두 같은 칸이라는 것을 단계별로 설명한다.
- 2차원 배열을 함수에 넘길 때 열 개수를 반드시 적는 이유를 설명하고, 행 개수를 함께 넘기는 함수를 작성한다.
- 2차원 배열의 한 행을 1차원 배열용 함수에 넘기고, 문자열 여러 개를 `char` 2차원 배열로 다룬다.
- 2차원 배열을 `int **` 매개변수에 넘기면 안 되는 이유를 메모리 그림으로 설명한다.

## 본문

### 18-1 2차원 배열은 메모리에 한 줄로 놓인다

2차원 배열은 행과 열로 된 표처럼 선언하고 `arr[행][열]`로 칸을 고릅니다.

```c
int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
```

사람이 생각하는 모양은 2행 3열의 표입니다.

```text
           [0]  [1]  [2]
arr[0]      1    2    3
arr[1]      4    5    6
```

그런데 메모리는 번호(주소)가 붙은 칸이 한 줄로 늘어선 것입니다. 표 모양의 메모리는 없습니다. 그래서 C는 2차원 배열을 **0행을 먼저 모두 놓고, 그 바로 뒤에 1행을 놓는** 방식으로 한 줄에 펼쳐 둡니다. 이렇게 행을 차례로 이어 붙이는 배치를 **행 우선 배치**라고 합니다.

```text
메모리 (한 칸 = int 1개 = 4바이트)

  arr[0][0] arr[0][1] arr[0][2] arr[1][0] arr[1][1] arr[1][2]
 +---------+---------+---------+---------+---------+---------+
 |    1    |    2    |    3    |    4    |    5    |    6    |
 +---------+---------+---------+---------+---------+---------+
 |<----------- 0행 ----------->|<----------- 1행 ----------->|
```

주소를 직접 출력해서 칸들이 정말 붙어 있는지 확인합니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int i, j;

    for (i = 0; i < 2; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("arr[%d][%d] = %d, 주소 %p\n", i, j, arr[i][j], &arr[i][j]);
        }
    }
    return 0;
}
```

**실행 결과(한 예)**

```text
arr[0][0] = 1, 주소 00000071A5AFF7E8
arr[0][1] = 2, 주소 00000071A5AFF7EC
arr[0][2] = 3, 주소 00000071A5AFF7F0
arr[1][0] = 4, 주소 00000071A5AFF7F4
arr[1][1] = 5, 주소 00000071A5AFF7F8
arr[1][2] = 6, 주소 00000071A5AFF7FC
```

**코드 해석**

- 주소는 실행할 때마다 달라지지만, 끝 두 자리를 보면 `E8`, `EC`, `F0`, `F4`, `F8`, `FC`로 매번 4씩 커집니다. 16진수로 `E8 + 4 = EC`, `EC + 4 = F0`입니다. `int` 한 칸이 4바이트이므로 칸들이 빈틈없이 붙어 있다는 뜻입니다.
- `arr[0][2]`(`F0`)와 `arr[1][0]`(`F4`) 사이도 4입니다. 0행의 마지막 칸 바로 뒤에 1행의 첫 칸이 이어집니다.
- 표의 줄이 바뀌는 곳에서도 메모리에는 아무 표시가 없습니다. 어디서 행이 끝나는지는 "한 행에 칸이 3개"라는 선언 정보로만 알 수 있습니다.

#### `int *` 하나로 모든 칸 읽기

칸들이 한 줄로 이어져 있으므로, 첫 칸의 주소를 `int *` 포인터에 담고 인덱스를 0부터 5까지 늘리면 2차원 배열의 모든 칸을 1차원 배열처럼 차례로 읽을 수 있습니다. 포인터에 `p[k]`를 쓰면 `p`에서 `k`칸 뒤의 값을 읽습니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int *p = &arr[0][0];
    int k;

    for (k = 0; k < 6; k++)
    {
        printf("%d ", p[k]);
    }
    printf("\n");

    printf("arr[1][2] = %d, p[1 * 3 + 2] = %d\n", arr[1][2], p[1 * 3 + 2]);
    return 0;
}
```

**실행 결과**

```text
1 2 3 4 5 6
arr[1][2] = 6, p[1 * 3 + 2] = 6
```

**코드 해석**

- `p`는 `arr[0][0]`의 주소를 담습니다. `p[0]`은 `1`, `p[3]`은 0행 세 칸을 지난 1행의 첫 칸 `4`입니다.
- `i`행 `j`열 칸은 첫 칸에서 `i * 열개수 + j`칸 뒤에 있습니다. 앞에 있는 `i`개의 행을 통째로 건너뛰고(`i * 3`칸), 그 행에서 다시 `j`칸 더 가기 때문입니다.

| 칸 | `i * 3 + j` | `p[...]` |
|---|---|---|
| `arr[0][0]` | 0 * 3 + 0 = 0 | `p[0]` = 1 |
| `arr[0][2]` | 0 * 3 + 2 = 2 | `p[2]` = 3 |
| `arr[1][0]` | 1 * 3 + 0 = 3 | `p[3]` = 4 |
| `arr[1][2]` | 1 * 3 + 2 = 5 | `p[5]` = 6 |

컴파일러도 `arr[i][j]`를 만나면 이 계산을 해서 칸을 찾습니다. 그러려면 **한 행에 칸이 몇 개인지(열 개수)**를 알아야 합니다. 열 개수는 2차원 배열을 함수에 넘길 때 꼭 필요한 정보가 됩니다(18-7).

### 18-2 `arr[i]`는 i행이라는 1차원 배열

`int arr[2][3]`은 "`int` 3칸짜리 배열"이 2개 모인 배열입니다. 2차원 배열의 칸 하나하나가 사실은 **한 행 전체**입니다.

```text
arr  = [ 0행 , 1행 ]
          │      │
          │      └─ arr[1] = { 4, 5, 6 }  (int 3칸짜리 배열)
          └──────── arr[0] = { 1, 2, 3 }  (int 3칸짜리 배열)
```

그래서 `arr[0]`, `arr[1]`은 각각 그 자체로 1차원 배열의 이름처럼 쓰입니다. `sizeof`로 크기를 재 보면 확인할 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int rows = (int)(sizeof(arr) / sizeof(arr[0]));
    int cols = (int)(sizeof(arr[0]) / sizeof(arr[0][0]));

    printf("sizeof(arr)       = %zu\n", sizeof(arr));
    printf("sizeof(arr[0])    = %zu\n", sizeof(arr[0]));
    printf("sizeof(arr[0][0]) = %zu\n", sizeof(arr[0][0]));
    printf("행 %d개, 열 %d개\n", rows, cols);
    return 0;
}
```

**실행 결과**

```text
sizeof(arr)       = 24
sizeof(arr[0])    = 12
sizeof(arr[0][0]) = 4
행 2개, 열 3개
```

**코드 해석**

| 식 | 무엇인가 | 크기 |
|---|---|---|
| `arr` | 배열 전체 (`int` 6칸) | 6 × 4 = 24바이트 |
| `arr[0]` | 0행 (`int` 3칸) | 3 × 4 = 12바이트 |
| `arr[0][0]` | 0행 0열 칸 (`int` 1칸) | 4바이트 |

- 배열 전체를 한 행의 크기로 나누면 행 개수 `24 / 12 = 2`가 나옵니다.
- 한 행을 칸 하나의 크기로 나누면 열 개수 `12 / 4 = 3`이 나옵니다.
- 1차원 배열의 칸 개수를 구하던 `sizeof(a) / sizeof(a[0])`과 같은 원리입니다. 2차원 배열에서는 `a[0]`이 한 행이므로 결과가 행 개수가 됩니다.

#### `arr[i]`는 i행 첫 칸의 주소가 된다

1차원 배열의 이름은 식에 쓰이면 첫 칸의 주소가 됩니다. `arr[1]`도 1차원 배열(1행)의 이름이므로, 식에 쓰이면 1행 첫 칸 `arr[1][0]`의 주소가 됩니다. 자료형은 `int *`입니다. 따라서 `int *` 변수에 담아 1차원 배열처럼 쓸 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int *row = arr[1];
    int j;

    printf("arr[1] == &arr[1][0] : %d\n", arr[1] == &arr[1][0]);

    for (j = 0; j < 3; j++)
    {
        printf("%d ", row[j]);
    }
    printf("\n");

    row[0] = 40;
    printf("arr[1][0] = %d\n", arr[1][0]);
    return 0;
}
```

**실행 결과**

```text
arr[1] == &arr[1][0] : 1
4 5 6
arr[1][0] = 40
```

**코드 해석**

- 두 주소를 `==`로 비교한 결과가 `1`(참)입니다. `arr[1]`과 `&arr[1][0]`은 같은 주소입니다.
- `row`는 1행의 첫 칸을 가리키므로 `row[0]`, `row[1]`, `row[2]`가 `4`, `5`, `6`입니다.
- `row[0] = 40;`은 `row`가 가리키는 칸, 즉 `arr[1][0]`을 바꿉니다. 포인터는 배열을 복사한 것이 아니라 그 칸의 주소를 들고 있을 뿐입니다.
- 1차원 배열 이름에 대입할 수 없었던 것처럼 `arr[1] = row;` 같은 대입도 할 수 없습니다. `arr[1]`은 배열이지 포인터 변수가 아닙니다.

### 18-3 배열 이름 `arr`는 첫 행의 주소

같은 규칙을 `arr`에 그대로 적용합니다. 배열 이름은 식에 쓰이면 첫 칸의 주소가 됩니다. `arr`의 칸은 행이므로, `arr`는 **첫 칸 = 0행 전체**의 주소, 즉 `&arr[0]`이 됩니다.

0행은 `arr[0][0]`에서 시작하므로 숫자로 보면 `arr`, `arr[0]`, `&arr[0][0]`은 모두 같은 주소입니다. 차이는 **가리키는 대상의 크기**입니다. 포인터에 1을 더하면 가리키는 대상 하나만큼 주소가 커지므로, 이 차이는 `+ 1`을 해 보면 드러납니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };

    printf("arr        : %p\n", arr);
    printf("arr + 1    : %p\n", arr + 1);
    printf("arr[0]     : %p\n", arr[0]);
    printf("arr[0] + 1 : %p\n", arr[0] + 1);
    printf("&arr[1][0] : %p\n", &arr[1][0]);
    return 0;
}
```

**실행 결과(한 예)**

```text
arr        : 00000071A5AFF7E8
arr + 1    : 00000071A5AFF7F4
arr[0]     : 00000071A5AFF7E8
arr[0] + 1 : 00000071A5AFF7EC
&arr[1][0] : 00000071A5AFF7F4
```

**코드 해석**

- `arr`와 `arr[0]`은 같은 주소 `...E8`에서 시작합니다.
- `arr + 1`은 `...F4`입니다. `E8`에서 16진수 `C`(10진수 12)만큼 커졌습니다. `arr`가 가리키는 대상은 `int` 3칸짜리 행(12바이트)이므로, 1을 더하면 **한 행**을 건너뜁니다. 그래서 `&arr[1][0]`과 같은 주소가 됩니다.
- `arr[0] + 1`은 `...EC`입니다. `arr[0]`이 가리키는 대상은 `int` 한 칸(4바이트)이므로 **한 칸**만 움직입니다. `arr[0][1]`의 주소입니다.

```text
           arr          arr + 1
            │              │
            ▼              ▼
          +----+----+----+----+----+----+
          |  1 |  2 |  3 |  4 |  5 |  6 |
          +----+----+----+----+----+----+
            ▲    ▲
            │    │
        arr[0]  arr[0] + 1
```

| 식 | 가리키는 대상 | 대상의 크기 | `+ 1`을 하면 |
|---|---|---|---|
| `arr` | 0행 전체 (`int` 3칸) | 12바이트 | 12바이트 뒤, 1행 |
| `arr[0]` | 0행 0열 칸 (`int` 1칸) | 4바이트 | 4바이트 뒤, 0행 1열 |

### 18-4 행 포인터 `int (*p)[3]`

`arr`를 변수에 담으려면 "`int` 3칸짜리 행 하나를 가리키는 포인터"라는 자료형이 필요합니다. 이런 포인터를 **행 포인터**(배열을 가리키는 포인터라서 **배열 포인터**라고도 함)라고 하며, 아래처럼 선언합니다.

```c
int (*p)[3];
```

선언은 괄호 안부터 읽습니다.

| 순서 | 부분 | 뜻 |
|---|---|---|
| 1 | `(*p)` | `p`는 포인터다 |
| 2 | `[3]` | 그 포인터가 가리키는 것은 3칸짜리 배열이다 |
| 3 | `int` | 그 배열의 칸은 `int`다 |

`[3]`의 3은 열 개수와 같아야 합니다. `int (*p)[3]`은 "칸이 3개인 행"만 가리킬 수 있고, 칸이 4개인 행을 가리키려면 `int (*p)[4]`로 선언합니다.

행 포인터에 `arr`를 넣으면 `p`를 `arr`와 똑같이 `p[i][j]`로 쓸 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int (*p)[3] = arr;

    printf("p[1][2] = %d\n", p[1][2]);

    p[0][1] = 20;
    printf("arr[0][1] = %d\n", arr[0][1]);
    return 0;
}
```

**실행 결과**

```text
p[1][2] = 6
arr[0][1] = 20
```

**코드 해석**

- `p`에는 `arr`, 즉 0행의 주소가 들어 있습니다. `p[1][2]`는 `arr[1][2]`와 같은 칸이라 `6`입니다.
- `p[0][1] = 20;`으로 바꾼 칸은 `arr[0][1]`입니다. `p`는 `arr`의 칸들을 가리킬 뿐 따로 된 배열이 아니므로 `arr`가 바뀝니다.

#### `int *`에 `arr`를 넣으면

`int *q = arr;`라고 쓰면 Visual Studio가 **경고 C4047**("간접 참조 수준이 다르다", 즉 포인터의 종류가 다르다는 뜻)을 냅니다. `q`는 `int` 한 칸을 가리키는 포인터인데 `arr`는 행 하나를 가리키는 포인터이기 때문입니다. `int` 한 칸을 가리키는 포인터가 필요하면 `&arr[0][0]`이나 `arr[0]`을 넣습니다.

| 선언 | 넣을 값 | 1을 더하면 |
|---|---|---|
| `int *q` | `&arr[0][0]` 또는 `arr[0]` | 4바이트(한 칸) 이동 |
| `int (*p)[3]` | `arr` | 12바이트(한 행) 이동 |

#### 괄호가 없으면 포인터 배열

`int (*p)[3]`에서 괄호를 빼면 `int *p[3]`이 되는데, 이것은 전혀 다른 선언인 **포인터 배열**입니다. `[]`가 `*`보다 먼저 묶이기 때문에 `p[3]`이 먼저 "칸 3개짜리 배열"이 되고, 그 칸의 자료형이 `int *`가 됩니다.

| 선언 | 읽는 법 | `p` 자체의 크기 |
|---|---|---|
| `int (*p)[3]` | 포인터 1개. `int` 3칸짜리 행을 가리킴 | 8바이트 |
| `int *p[3]` | 배열. 칸 3개, 칸마다 `int *` | 3 × 8 = 24바이트 |

크기를 출력해서 확인합니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int (*p)[3] = arr;
    int *q[3] = { NULL, NULL, NULL };

    printf("sizeof(p)  = %zu\n", sizeof(p));
    printf("sizeof(*p) = %zu\n", sizeof(*p));
    printf("sizeof(q)  = %zu\n", sizeof(q));
    return 0;
}
```

**실행 결과**

```text
sizeof(p)  = 8
sizeof(*p) = 12
sizeof(q)  = 24
```

**코드 해석**

- `p`는 포인터 하나라서 64비트 Windows에서 8바이트입니다.
- `*p`는 `p`가 가리키는 대상, 즉 행 하나라서 `int` 3칸 = 12바이트입니다.
- `q`는 `int *` 칸 3개짜리 배열이라서 8 × 3 = 24바이트입니다.

### 18-5 같은 칸을 가리키는 세 가지 표기

포인터와 배열에서 `a[i]`는 `*(a + i)`와 같은 뜻입니다. "`a`에서 `i`칸 뒤로 가서(`a + i`), 그곳의 값을 꺼낸다(`*`)"는 계산입니다. 이 규칙을 `arr[i][j]`에 두 번 적용하면 같은 칸을 세 가지로 쓸 수 있습니다.

```text
arr[i][j]
= (arr[i])[j]          arr[i]를 하나의 1차원 배열로 보면
= *(arr[i] + j)        [j]를 *( + j)로 바꿈
= *(*(arr + i) + j)    arr[i]도 *(arr + i)로 바꿈
```

`*(*(arr + i) + j)`를 안쪽부터 한 단계씩 풀면 이렇습니다.

| 단계 | 식 | 뜻 |
|---|---|---|
| 1 | `arr + i` | `i`행의 주소 (행 포인터, `i`행 건너뜀) |
| 2 | `*(arr + i)` | `i`행 그 자체 = `arr[i]`. 식에서는 `i`행 첫 칸의 주소(`int *`)가 됨 |
| 3 | `*(arr + i) + j` | `i`행 `j`열 칸의 주소 (`j`칸 건너뜀) |
| 4 | `*(*(arr + i) + j)` | `i`행 `j`열 칸의 값 |

2단계에서 `*`를 붙였는데 값이 나오지 않고 주소가 나오는 점이 1차원과 다릅니다. `arr + i`가 가리키는 대상이 `int` 하나가 아니라 행 하나이므로, `*`로 꺼낸 것도 행(1차원 배열)이고, 그 배열 이름이 다시 첫 칸의 주소가 됩니다. 값을 얻으려면 `*`를 한 번 더 붙여야 합니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int i, j;

    printf("%d %d %d\n", arr[1][2], *(arr[1] + 2), *(*(arr + 1) + 2));

    for (i = 0; i < 2; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%d ", *(*(arr + i) + j));
        }
        printf("\n");
    }
    return 0;
}
```

**실행 결과**

```text
6 6 6
1 2 3
4 5 6
```

**코드 해석**

- 첫 줄의 세 식은 모두 1행 2열 칸이라 `6`이 세 번 나옵니다.
- `*(*(arr + 1) + 2)`: `arr + 1`로 1행에 가고, `*`로 1행 첫 칸의 주소를 얻고, `+ 2`로 두 칸 가서, `*`로 값 `6`을 꺼냅니다.
- 이중 반복문은 `arr[i][j]` 대신 `*(*(arr + i) + j)`로 모든 칸을 출력합니다. 결과는 `arr[i][j]`로 쓴 것과 같습니다. 코드를 쓸 때는 읽기 쉬운 `arr[i][j]`를 쓰고, 세 표기가 같다는 것은 포인터 코드를 읽을 때 활용합니다.

### 18-6 행 포인터를 움직이며 한 행씩 처리하기

행 포인터에 1을 더하면 다음 행으로 갑니다. 그래서 `p++`를 반복하면 한 행씩 차례로 방문할 수 있습니다. 이때 `p`가 가리키는 행 그 자체는 `*p`이고, 그 행의 `j`번 칸은 `(*p)[j]`입니다.

#### `(*p)[j]`와 `*p[j]`는 다르다

`[]`가 `*`보다 먼저 계산되므로 괄호를 빼면 뜻이 바뀝니다.

```c
#include <stdio.h>

int main(void)
{
    int arr[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };
    int (*p)[3] = arr;

    printf("(*p)[1] = %d\n", (*p)[1]);
    printf("*p[1]   = %d\n", *p[1]);
    return 0;
}
```

**실행 결과**

```text
(*p)[1] = 2
*p[1]   = 4
```

**코드 해석**

| 식 | 계산 순서 | 결과 |
|---|---|---|
| `(*p)[1]` | `*p`(지금 행, 0행) → 그 행의 1번 칸 | `arr[0][1]` = 2 |
| `*p[1]` | `p[1]`(1행) → 그 행의 첫 칸 값 | `arr[1][0]` = 4 |

"지금 가리키는 행의 `j`번 칸"을 원하면 반드시 `(*p)[j]`로 씁니다.

#### 행마다 합계 구하기

학생 3명의 과목 점수 3개가 들어 있는 표에서 학생별 합계를 구합니다. `p`는 0행에서 시작해 한 행을 처리할 때마다 `p++`로 다음 행으로 갑니다.

```c
#include <stdio.h>

int main(void)
{
    int scores[3][3] = { { 90, 80, 70 }, { 60, 75, 85 }, { 100, 95, 90 } };
    int (*p)[3] = scores;
    int i, j, sum;

    for (i = 0; i < 3; i++)
    {
        sum = 0;
        for (j = 0; j < 3; j++)
        {
            sum += (*p)[j];
        }
        printf("%d번 학생 합계: %d\n", i + 1, sum);
        p++;
    }
    return 0;
}
```

**실행 결과**

```text
1번 학생 합계: 240
2번 학생 합계: 220
3번 학생 합계: 285
```

**코드 해석**

| `i` | `p`가 가리키는 행 | `(*p)[0]`, `(*p)[1]`, `(*p)[2]` | `sum` |
|---|---|---|---|
| 0 | 0행 | 90, 80, 70 | 240 |
| 1 | 1행 | 60, 75, 85 | 220 |
| 2 | 2행 | 100, 95, 90 | 285 |

- `sum = 0;`은 바깥 반복 안에 있어서 학생이 바뀔 때마다 0에서 다시 시작합니다.
- `p++`는 12바이트, 즉 한 행을 건너뜁니다. `int *` 포인터로 다음 행에 가려면 열 개수인 3을 더해야 하지만, 행 포인터는 1만 더하면 됩니다.

### 18-7 2차원 배열을 함수에 넘기기

1차원 배열을 함수에 넘기면 배열 전체가 복사되지 않고 첫 칸의 주소가 넘어갑니다. 그래서 매개변수 `int a[]`는 사실 `int *a`이고, 함수 안에서는 칸 개수를 알 수 없으므로 개수를 따로 넘겼습니다.

2차원 배열도 똑같습니다. `print_table(arr, 2)`처럼 이름을 넘기면 `arr`의 첫 칸, 즉 **0행의 주소**가 넘어갑니다. 그 자료형은 행 포인터 `int (*)[3]`입니다. 그래서 매개변수는 아래 두 가지 중 하나로 씁니다. 둘은 완전히 같은 뜻입니다.

| 매개변수 모양 | 뜻 |
|---|---|
| `int a[][3]` | 열이 3개인 2차원 배열을 받는다 (실제로는 행 포인터) |
| `int (*a)[3]` | `int` 3칸짜리 행을 가리키는 포인터를 받는다 |

행 개수는 함수가 알 수 없으므로 1차원 배열의 칸 개수처럼 `int rows`로 따로 받습니다.

```c
#include <stdio.h>

void print_table(int a[][3], int rows)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%4d", a[i][j]);
        }
        printf("\n");
    }
}

int main(void)
{
    int small[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int big[4][3] = { { 10, 20, 30 }, { 40, 50, 60 }, { 70, 80, 90 }, { 100, 110, 120 } };

    print_table(small, 2);
    printf("----\n");
    print_table(big, 4);
    return 0;
}
```

**실행 결과**

```text
   1   2   3
   4   5   6
----
  10  20  30
  40  50  60
  70  80  90
 100 110 120
```

**코드 해석**

- `print_table(small, 2)`는 `small`의 0행 주소와 행 개수 2를 넘깁니다. 함수 안의 `a[i][j]`는 `small`의 칸을 그대로 읽습니다.
- 행 개수는 인자로 받으므로 같은 함수가 2행짜리 `small`과 4행짜리 `big`을 모두 출력합니다. 열 개수는 둘 다 3이어야 합니다.
- `%4d`는 값을 4칸 폭에 오른쪽 정렬로 출력해서 표의 열을 맞춥니다.

#### 열 개수를 반드시 적는 이유

함수 안에서 `a[i][j]`를 읽으려면 컴파일러가 그 칸이 시작 주소에서 몇 바이트 뒤에 있는지 계산해야 합니다. 18-1의 식 그대로입니다.

```text
a[i][j]의 위치 = 시작 주소 + (i * 열개수 + j) * 4바이트

a[1][2] → (1 * 3 + 2) * 4 = 20바이트 뒤
```

이 계산에 열 개수는 들어가지만 행 개수는 들어가지 않습니다. 그래서 `int a[][3]`처럼 행 자리는 비워도 되고 열 자리는 비울 수 없습니다. `int a[][]`라고 쓰면 열 개수를 모르므로 Visual Studio가 **오류 C2087**("첨자가 없습니다")을 내고 빌드하지 않습니다. 열 자리에는 `3`처럼 숫자를 적습니다.

#### 함수 안에서는 `sizeof`로 행 개수를 구할 수 없다

매개변수 `a`는 배열이 아니라 행 포인터 하나입니다. 함수 안에서 `sizeof(a)`를 하면 배열 크기가 아니라 포인터의 크기가 나옵니다.

```c
#include <stdio.h>

void show_size(int a[][3])
{
    printf("함수 안 sizeof(a)   : %zu\n", sizeof(a));
    printf("함수 안 sizeof(a[0]): %zu\n", sizeof(a[0]));
}

int main(void)
{
    int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };

    printf("main 안 sizeof(arr) : %zu\n", sizeof(arr));
    show_size(arr);
    return 0;
}
```

**실행 결과**

```text
main 안 sizeof(arr) : 24
함수 안 sizeof(a)   : 8
함수 안 sizeof(a[0]): 12
```

**코드 해석**

- `main`에서 `arr`는 배열이라 전체 크기 24가 나옵니다.
- 함수 안의 `a`는 행 포인터 하나라서 8입니다. `a[0]`은 행 하나라서 여전히 12입니다.
- 함수 안에서 `sizeof(a) / sizeof(a[0])`를 계산하면 `8 / 12 = 0`이 되어 엉뚱한 값이 됩니다. 행 개수는 반드시 호출하는 쪽에서 구해서 넘깁니다.

### 18-8 함수에서 2차원 배열의 값 바꾸기

함수가 받는 것은 배열의 복사본이 아니라 원래 배열의 주소입니다. 그래서 함수 안에서 `a[i][j]`에 값을 넣으면 호출한 쪽의 배열이 바뀝니다. 이번에는 매개변수를 `int (*a)[3]` 모양으로 써 봅니다.

```c
#include <stdio.h>

void add_bonus(int (*a)[3], int rows, int bonus)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            a[i][j] += bonus;
        }
    }
}

void print_table(int a[][3], int rows)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%4d", a[i][j]);
        }
        printf("\n");
    }
}

int main(void)
{
    int hp[2][3] = { { 50, 70, 90 }, { 30, 60, 80 } };

    printf("보너스 전\n");
    print_table(hp, 2);

    add_bonus(hp, 2, 10);

    printf("보너스 후\n");
    print_table(hp, 2);
    return 0;
}
```

**실행 결과**

```text
보너스 전
  50  70  90
  30  60  80
보너스 후
  60  80 100
  40  70  90
```

**코드 해석**

- `add_bonus`의 `a`는 `hp`의 0행을 가리킵니다. `a[i][j] += bonus;`는 `hp[i][j]`에 10을 더합니다.
- `add_bonus`는 `void` 함수라 아무것도 돌려주지 않지만, 호출 뒤 `main`에서 출력한 `hp`는 모두 10씩 커졌습니다.
- `int (*a)[3]`로 쓴 `add_bonus`와 `int a[][3]`로 쓴 `print_table`이 같은 `hp`를 받습니다. 두 모양이 같은 뜻이라는 것을 보여 줍니다.

#### 결과를 배열로 돌려받기

함수의 결과가 여러 개일 때는 결과를 담을 1차원 배열을 함께 넘기고, 함수가 그 배열을 채우게 합니다. 아래 `row_sums`는 행마다 합계를 구해 `sums`에 넣습니다.

```c
#include <stdio.h>

void row_sums(int a[][3], int rows, int sums[])
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        sums[i] = 0;
        for (j = 0; j < 3; j++)
        {
            sums[i] += a[i][j];
        }
    }
}

int main(void)
{
    int scores[3][3] = { { 90, 80, 70 }, { 60, 75, 85 }, { 100, 95, 90 } };
    int sums[3];
    int i;

    row_sums(scores, 3, sums);

    for (i = 0; i < 3; i++)
    {
        printf("%d번 학생: %d점\n", i + 1, sums[i]);
    }
    return 0;
}
```

**실행 결과**

```text
1번 학생: 240점
2번 학생: 220점
3번 학생: 285점
```

**코드 해석**

- `sums`는 1차원 배열이므로 첫 칸의 주소가 넘어가고, 함수가 넣은 값이 `main`의 `sums`에 그대로 남습니다.
- `sums[i] = 0;`으로 행마다 0에서 시작합니다. `main`의 `int sums[3];`은 초기화하지 않았지만 함수가 먼저 0을 넣으므로 쓰레기값이 섞이지 않습니다.
- `sums`는 행 개수만큼 칸이 있어야 합니다.

### 18-9 한 행만 함수에 넘기기

`arr[i]`는 `i`행 첫 칸의 주소(`int *`)입니다(18-2). 1차원 배열을 받는 함수의 매개변수 `int a[]`도 `int *`이므로, 2차원 배열의 한 행을 1차원 배열 함수에 그대로 넘길 수 있습니다.

```c
#include <stdio.h>

int sum_array(int a[], int n)
{
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += a[i];
    }
    return sum;
}

int main(void)
{
    int scores[3][4] = { { 80, 90, 70, 60 }, { 100, 85, 95, 90 }, { 50, 65, 75, 70 } };
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%d번 학생 합계: %d\n", i + 1, sum_array(scores[i], 4));
    }

    printf("전체 합계: %d\n", sum_array(&scores[0][0], 12));
    return 0;
}
```

**실행 결과**

```text
1번 학생 합계: 300
2번 학생 합계: 370
3번 학생 합계: 260
전체 합계: 930
```

**코드 해석**

- `sum_array(scores[i], 4)`는 `i`행 첫 칸의 주소와 그 행의 칸 개수 4를 넘깁니다. 함수는 그 행만 1차원 배열로 보고 4칸을 더합니다.
- `sum_array(&scores[0][0], 12)`는 첫 칸의 주소와 전체 칸 개수 12(3 × 4)를 넘깁니다. 칸들이 한 줄로 이어져 있으므로(18-1) 12칸을 차례로 더하면 전체 합계 `300 + 370 + 260 = 930`이 됩니다.
- 같은 `sum_array`가 한 행에도, 배열 전체에도 쓰였습니다. 넘기는 주소와 칸 개수만 다릅니다.

### 18-10 열 개수가 다른 배열과 `int **`

#### 열 개수가 다른 배열을 넘기면

`print_table(int a[][3], int rows)`는 한 행이 3칸이라고 믿고 계산합니다. 여기에 4칸짜리 행으로 된 배열을 넘기면 Visual Studio가 **경고 C4048**("배열 첨자가 다르다")을 냅니다. 경고를 무시하고 실행하면 행이 잘못 나뉩니다.

```c
#include <stdio.h>

void print_table(int a[][3], int rows)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%4d", a[i][j]);
        }
        printf("\n");
    }
}

int main(void)
{
    int b[2][4] = { { 1, 2, 3, 4 }, { 5, 6, 7, 8 } };

    print_table(b, 2);
    return 0;
}
```

**실행 결과**

```text
   1   2   3
   4   5   6
```

**코드 해석**

```text
메모리     | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
b의 행     |<--- b[0] ---->|<--- b[1] ---->|
함수의 행  |<- a[0] ->|<- a[1] ->|
```

- `b`의 1행은 `5`부터 시작하지만, 함수는 3칸마다 행이 바뀐다고 계산하므로 `a[1]`이 `4`부터 시작합니다.
- 행 2개 × 3칸 = 6칸만 읽으므로 `7`, `8`은 출력되지 않습니다.
- 열 개수가 4인 배열은 `int a[][4]`를 받는 함수로 처리합니다. 매개변수의 열 개수는 넘기는 배열의 열 개수와 반드시 같아야 합니다.

#### 2차원 배열은 `int **`가 아니다

이중 포인터 `int **`는 "`int *`를 가리키는 포인터"입니다. 포인터 배열 `int *ptrs[2]`의 이름은 첫 칸(`int *`)의 주소이므로 `int **`에 맞습니다. 이때 `a[i][j]`는 "`a[i]` 칸에 **저장된 주소**를 꺼내고, 그 주소에서 `j`칸 뒤"로 계산됩니다.

```c
#include <stdio.h>

void print_rows(int **a, int rows, int cols)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < cols; j++)
        {
            printf("%d ", a[i][j]);
        }
        printf("\n");
    }
}

int main(void)
{
    int r0[3] = { 1, 2, 3 };
    int r1[3] = { 4, 5, 6 };
    int *ptrs[2] = { r0, r1 };

    print_rows(ptrs, 2, 3);
    return 0;
}
```

**실행 결과**

```text
1 2 3
4 5 6
```

**코드 해석**

- `ptrs[0]`에는 `r0`의 주소, `ptrs[1]`에는 `r1`의 주소가 저장되어 있습니다. `a[1][2]`는 `ptrs[1]`에 저장된 주소(`r1`)를 꺼내 2칸 뒤의 `6`을 읽습니다.
- `int **`로 행을 찾을 때는 저장된 주소를 꺼내므로 열 개수로 계산할 필요가 없습니다. 대신 함수는 한 행이 몇 칸인지 알 수 없으므로 `cols`로 따로 받습니다.

2차원 배열 `int arr[2][3]`의 메모리에는 이런 주소 칸이 없습니다. 값 6개만 있습니다.

```text
포인터 배열 + 행 배열 (int ** 로 받을 수 있음)

  ptrs                r0
 +----------+        +---+---+---+
 | r0의 주소 | -----> | 1 | 2 | 3 |
 +----------+        +---+---+---+
 | r1의 주소 | --+     r1
 +----------+   |    +---+---+---+
                +--> | 4 | 5 | 6 |
                     +---+---+---+

2차원 배열 (int ** 로 받을 수 없음)

  arr
 +---+---+---+---+---+---+
 | 1 | 2 | 3 | 4 | 5 | 6 |    ← 주소를 담은 칸이 없음
 +---+---+---+---+---+---+
```

`print_rows(arr, 2, 3)`처럼 2차원 배열을 넘기면 Visual Studio가 포인터의 종류가 다르다는 경고를 냅니다. 경고를 무시하고 실행하면 함수는 `a[0]`을 읽을 때 `arr`의 앞 8바이트(값 `1`과 `2`가 든 칸 두 개)를 주소로 착각합니다. 그런 주소에는 읽을 수 있는 메모리가 없으므로 프로그램은 아무것도 출력하지 못하고 비정상 종료됩니다. 디버그 모드(F5)로 실행하면 Visual Studio가 "읽기 액세스 위반" 예외 창을 띄웁니다.

| 받는 쪽 매개변수 | 넘길 수 있는 것 | 행을 찾는 방법 |
|---|---|---|
| `int a[][3]`, `int (*a)[3]` | 2차원 배열 `int arr[N][3]` | 주소 계산 (`i * 3`칸 건너뜀) |
| `int **a` | 포인터 배열 `int *ptrs[N]` | `a[i]`에 저장된 주소를 꺼냄 |

### 18-11 문자열 여러 개를 `char` 2차원 배열로

문자열은 `char` 배열입니다. 문자열 여러 개는 `char` 배열 여러 개, 즉 `char` 2차원 배열에 담을 수 있습니다. 행 하나가 문자열 하나입니다.

```c
char names[3][10] = { "Kim", "Lee", "Park" };
```

```text
          [0]  [1]  [2]  [3]  [4]  [5]  ...  [9]
names[0]  'K'  'i'  'm'  '\0' '\0' '\0' ...  '\0'
names[1]  'L'  'e'  'e'  '\0' '\0' '\0' ...  '\0'
names[2]  'P'  'a'  'r'  'k'  '\0' '\0' ...  '\0'
```

- 행마다 10칸이므로 `'\0'`을 빼고 9글자까지 담을 수 있습니다. 남는 칸은 `'\0'`으로 채워집니다.
- `names[i]`는 `i`행 첫 칸의 주소(`char *`)이므로 `%s`에 그대로 넘길 수 있습니다.
- 함수에 넘길 때도 열 개수(한 문자열의 칸 수)를 적어 `char names[][10]`으로 받습니다.

```c
#include <stdio.h>

void print_names(char names[][10], int count)
{
    int i;

    for (i = 0; i < count; i++)
    {
        printf("%d. %s\n", i + 1, names[i]);
    }
}

int main(void)
{
    char names[3][10] = { "Kim", "Lee", "Park" };

    names[0][0] = 'J';
    print_names(names, 3);
    printf("sizeof(names) = %zu\n", sizeof(names));
    return 0;
}
```

**실행 결과**

```text
1. Jim
2. Lee
3. Park
sizeof(names) = 30
```

**코드 해석**

- `names[0][0] = 'J';`는 0행 첫 글자 `'K'`를 `'J'`로 바꿉니다. 글자들이 배열 안에 직접 들어 있으므로 바꿀 수 있습니다.
- `print_names`는 `names[i]`를 `%s`로 출력합니다. 각 행이 `'\0'`에서 끝나므로 행마다 한 이름이 나옵니다.
- `sizeof(names)`는 3행 × 10칸 × 1바이트 = 30입니다. 짧은 이름도 10칸을 다 차지합니다.

문자열 리터럴의 주소를 모은 포인터 배열 `const char *names[3] = { "Kim", "Lee", "Park" };`과 비교하면 차이가 분명해집니다.

| | `char names[3][10]` | `const char *names[3]` |
|---|---|---|
| 배열 안에 든 것 | 글자들 자체 | 문자열 리터럴의 주소 3개 |
| `sizeof(names)` | 30 | 24 (8바이트 × 3) |
| 글자 바꾸기 `names[0][0] = 'J'` | 가능 | 불가능 (리터럴은 바꿀 수 없음) |
| 함수 매개변수 | `char names[][10]` | `const char *names[]` |
| 문자열 길이 제한 | 행의 칸 수 - 1 (여기서는 9글자) | 없음 |

이름처럼 프로그램이 내용을 바꿔야 하는 문자열은 `char` 2차원 배열에, 메뉴 문구처럼 바뀌지 않는 문자열은 `const char *` 포인터 배열에 담습니다.

## 연습문제

### 쉬움

#### 1. 행과 열의 개수

`int map[4][5] = { 0 };`의 행 개수와 열 개수를 `sizeof`로 구해 출력하세요.

**입력 예**: 없음

**출력 예**

```text
행: 4, 열: 5
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int map[4][5] = { 0 };
    int rows = (int)(sizeof(map) / sizeof(map[0]));
    int cols = (int)(sizeof(map[0]) / sizeof(map[0][0]));

    printf("행: %d, 열: %d\n", rows, cols);
    return 0;
}
```

`sizeof(map)`은 80, `sizeof(map[0])`은 한 행 20, `sizeof(map[0][0])`은 4입니다. 80 / 20 = 4, 20 / 4 = 5입니다.

</details>

#### 2. 한 줄로 펼쳐 출력

`int a[3][2] = { { 1, 2 }, { 3, 4 }, { 5, 6 } };`의 모든 값을 `int *` 포인터 하나와 반복문 하나로 한 줄에 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1 2 3 4 5 6
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3][2] = { { 1, 2 }, { 3, 4 }, { 5, 6 } };
    int *p = &a[0][0];
    int k;

    for (k = 0; k < 6; k++)
    {
        printf("%d ", p[k]);
    }
    printf("\n");
    return 0;
}
```

칸 6개가 행 순서로 이어져 있으므로 첫 칸부터 6칸을 읽으면 됩니다.

</details>

#### 3. 세 가지 크기

`int a[3][4] = { 0 };`에 대해 `sizeof(a)`, `sizeof(a[0])`, `sizeof(a[0][0])`을 한 줄씩 출력하세요.

**입력 예**: 없음

**출력 예**

```text
48
16
4
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3][4] = { 0 };

    printf("%zu\n", sizeof(a));
    printf("%zu\n", sizeof(a[0]));
    printf("%zu\n", sizeof(a[0][0]));
    return 0;
}
```

전체 12칸 × 4 = 48, 한 행 4칸 × 4 = 16, 한 칸 4바이트입니다.

</details>

#### 4. 한 행 꺼내기

`int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };`에서 `int *row = a[2];`로 2행을 가리키게 한 뒤, `row`만 써서 2행을 한 줄에 출력하세요.

**입력 예**: 없음

**출력 예**

```text
7 8 9
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };
    int *row = a[2];
    int j;

    for (j = 0; j < 3; j++)
    {
        printf("%d ", row[j]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 5. 위치 계산으로 읽기

`int a[2][4] = { { 1, 2, 3, 4 }, { 5, 6, 7, 8 } };`에서 `int *p = &a[0][0];`을 만들고, `a[1][2]`와 같은 칸을 `p[행 * 열개수 + 열]` 모양으로 읽어 두 값을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
7 7
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[2][4] = { { 1, 2, 3, 4 }, { 5, 6, 7, 8 } };
    int *p = &a[0][0];

    printf("%d %d\n", a[1][2], p[1 * 4 + 2]);
    return 0;
}
```

열 개수가 4이므로 1행 2열은 첫 칸에서 1 × 4 + 2 = 6칸 뒤입니다.

</details>

#### 6. 행 포인터로 읽기

`int a[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };`을 행 포인터 `int (*p)[3]`에 담고, `p`를 써서 `a[0][2]`와 `a[1][0]`의 값을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
3 4
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int (*p)[3] = a;

    printf("%d %d\n", p[0][2], p[1][0]);
    return 0;
}
```

</details>

#### 7. 행 포인터로 값 바꾸기

6번의 배열과 행 포인터 `p`를 쓰되, `p`를 통해 1행 1열 값을 50으로 바꾼 뒤 `a`의 1행을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
4 50 6
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int (*p)[3] = a;

    p[1][1] = 50;
    printf("%d %d %d\n", a[1][0], a[1][1], a[1][2]);
    return 0;
}
```

`p`는 `a`의 칸을 가리키므로 `p[1][1]`을 바꾸면 `a[1][1]`이 바뀝니다.

</details>

#### 8. 세 가지 표기

`int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };`에서 2행 0열 값을 `a[2][0]`, `*(a[2] + 0)`, `*(*(a + 2) + 0)` 세 가지로 출력하세요.

**입력 예**: 없음

**출력 예**

```text
7 7 7
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };

    printf("%d %d %d\n", a[2][0], *(a[2] + 0), *(*(a + 2) + 0));
    return 0;
}
```

</details>

#### 9. 포인터 표기로 표 출력

`int a[2][3] = { { 10, 20, 30 }, { 40, 50, 60 } };`을 이중 반복문으로 행마다 한 줄씩 출력하세요. 칸은 `a[i][j]` 대신 `*(*(a + i) + j)`로 읽으세요.

**입력 예**: 없음

**출력 예**

```text
10 20 30
40 50 60
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[2][3] = { { 10, 20, 30 }, { 40, 50, 60 } };
    int i, j;

    for (i = 0; i < 2; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%d ", *(*(a + i) + j));
        }
        printf("\n");
    }
    return 0;
}
```

</details>

#### 10. 행 포인터 옮기기

`int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };`을 행 포인터 `p`에 담은 뒤 `p = p + 2;`로 옮기고, `(*p)[j]`로 `p`가 가리키는 행을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
7 8 9
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };
    int (*p)[3] = a;
    int j;

    p = p + 2;
    for (j = 0; j < 3; j++)
    {
        printf("%d ", (*p)[j]);
    }
    printf("\n");
    return 0;
}
```

행 포인터에 2를 더하면 두 행을 건너뛰어 2행을 가리킵니다.

</details>

#### 11. 행 포인터와 포인터 배열의 크기

`int (*p)[4];`와 `int *q[4];`의 크기를 출력하세요. 두 변수는 선언과 동시에 각각 `NULL`로 초기화하세요.

**입력 예**: 없음

**출력 예**

```text
sizeof(p) = 8
sizeof(q) = 32
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int (*p)[4] = NULL;
    int *q[4] = { NULL, NULL, NULL, NULL };

    printf("sizeof(p) = %zu\n", sizeof(p));
    printf("sizeof(q) = %zu\n", sizeof(q));
    return 0;
}
```

`p`는 포인터 하나(8바이트), `q`는 `int *` 4칸짜리 배열(8 × 4 = 32바이트)입니다.

</details>

#### 12. 표 출력 함수

열이 4개인 2차원 배열과 행 개수를 받아 행마다 한 줄씩 출력하는 함수 `void print_table(int a[][4], int rows)`를 만들고, `{ { 1, 2, 3, 4 }, { 5, 6, 7, 8 } }`을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1 2 3 4
5 6 7 8
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void print_table(int a[][4], int rows)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 4; j++)
        {
            printf("%d ", a[i][j]);
        }
        printf("\n");
    }
}

int main(void)
{
    int a[2][4] = { { 1, 2, 3, 4 }, { 5, 6, 7, 8 } };

    print_table(a, 2);
    return 0;
}
```

</details>

#### 13. 전체 합 함수

열이 3개인 2차원 배열과 행 개수를 받아 모든 칸의 합을 돌려주는 함수 `int total(int a[][3], int rows)`를 만들고, `{ { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } }`의 합을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
합계: 45
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int total(int a[][3], int rows)
{
    int sum = 0;
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            sum += a[i][j];
        }
    }
    return sum;
}

int main(void)
{
    int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };

    printf("합계: %d\n", total(a, 3));
    return 0;
}
```

</details>

#### 14. 한 행을 1차원 함수에

1차원 배열의 합을 돌려주는 함수 `int sum_array(int a[], int n)`을 만들고, `int a[2][3] = { { 3, 5, 7 }, { 2, 4, 6 } };`의 각 행을 이 함수에 넘겨 행별 합을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
0행: 15
1행: 12
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int sum_array(int a[], int n)
{
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += a[i];
    }
    return sum;
}

int main(void)
{
    int a[2][3] = { { 3, 5, 7 }, { 2, 4, 6 } };
    int i;

    for (i = 0; i < 2; i++)
    {
        printf("%d행: %d\n", i, sum_array(a[i], 3));
    }
    return 0;
}
```

`a[i]`는 `i`행 첫 칸의 주소(`int *`)이므로 1차원 배열 매개변수에 그대로 넘어갑니다.

</details>

#### 15. 아이템 목록 출력

`char items[3][10] = { "sword", "shield", "potion" };`을 받아 한 줄에 하나씩 `- 이름` 모양으로 출력하는 함수 `void print_items(char items[][10], int count)`를 만드세요.

**입력 예**: 없음

**출력 예**

```text
- sword
- shield
- potion
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void print_items(char items[][10], int count)
{
    int i;

    for (i = 0; i < count; i++)
    {
        printf("- %s\n", items[i]);
    }
}

int main(void)
{
    char items[3][10] = { "sword", "shield", "potion" };

    print_items(items, 3);
    return 0;
}
```

</details>

### 보통

#### 16. 열별 합계 함수

열이 3개인 2차원 배열의 열마다 합계를 구해 1차원 배열 `sums`에 넣는 함수 `void col_sums(int a[][3], int rows, int sums[])`를 만드세요. `main`에서 `{ { 90, 80, 70 }, { 60, 75, 85 }, { 100, 95, 90 } }`의 열별 합계를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
0열: 250
1열: 250
2열: 245
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void col_sums(int a[][3], int rows, int sums[])
{
    int i, j;

    for (j = 0; j < 3; j++)
    {
        sums[j] = 0;
        for (i = 0; i < rows; i++)
        {
            sums[j] += a[i][j];
        }
    }
}

int main(void)
{
    int scores[3][3] = { { 90, 80, 70 }, { 60, 75, 85 }, { 100, 95, 90 } };
    int sums[3];
    int j;

    col_sums(scores, 3, sums);

    for (j = 0; j < 3; j++)
    {
        printf("%d열: %d\n", j, sums[j]);
    }
    return 0;
}
```

열별 합계는 바깥 반복을 열(`j`), 안쪽 반복을 행(`i`)으로 돌립니다. 0열은 90 + 60 + 100 = 250입니다.

</details>

#### 17. 입력받아 채우는 함수

2행 3열 배열을 입력으로 채우는 함수 `void read_table(int a[][3], int rows)`와, 행마다 값과 그 행의 합을 `값 값 값 | 합` 모양으로 출력하는 함수 `void print_with_sum(int a[][3], int rows)`를 만드세요.

**입력 예**

```text
1 2 3
4 5 6
```

**출력 예**

```text
1 2 3 | 6
4 5 6 | 15
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void read_table(int a[][3], int rows)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            scanf("%d", &a[i][j]);
        }
    }
}

void print_with_sum(int a[][3], int rows)
{
    int i, j, sum;

    for (i = 0; i < rows; i++)
    {
        sum = 0;
        for (j = 0; j < 3; j++)
        {
            printf("%d ", a[i][j]);
            sum += a[i][j];
        }
        printf("| %d\n", sum);
    }
}

int main(void)
{
    int a[2][3];

    read_table(a, 2);
    print_with_sum(a, 2);
    return 0;
}
```

`read_table`은 `main`의 `a`의 주소를 받으므로 함수 안에서 넣은 값이 `main`의 `a`에 남습니다.

</details>

#### 18. 모든 칸 곱하기

행 포인터 매개변수를 쓰는 함수 `void scale(int (*a)[3], int rows, int k)`를 만들어 모든 칸에 `k`를 곱하세요. `{ { 1, 2, 3 }, { 4, 5, 6 } }`에 3을 곱한 결과를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
3 6 9
12 15 18
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void scale(int (*a)[3], int rows, int k)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            a[i][j] *= k;
        }
    }
}

int main(void)
{
    int a[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int i, j;

    scale(a, 2, 3);

    for (i = 0; i < 2; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%d ", a[i][j]);
        }
        printf("\n");
    }
    return 0;
}
```

</details>

#### 19. 두 행 바꾸기

열이 3개인 2차원 배열에서 `r1`행과 `r2`행의 내용을 서로 바꾸는 함수 `void swap_rows(int a[][3], int r1, int r2)`를 만드세요. `{ { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } }`에서 0행과 2행을 바꾼 결과를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
7 8 9
4 5 6
1 2 3
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void swap_rows(int a[][3], int r1, int r2)
{
    int j, temp;

    for (j = 0; j < 3; j++)
    {
        temp = a[r1][j];
        a[r1][j] = a[r2][j];
        a[r2][j] = temp;
    }
}

int main(void)
{
    int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };
    int i, j;

    swap_rows(a, 0, 2);

    for (i = 0; i < 3; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%d ", a[i][j]);
        }
        printf("\n");
    }
    return 0;
}
```

배열의 행은 대입으로 통째로 바꿀 수 없으므로 같은 열끼리 한 칸씩 `temp`로 맞바꿉니다.

</details>

#### 20. 두 표 더하기

열이 3개인 두 2차원 배열 `a`, `b`의 같은 위치끼리 더해 `result`에 넣는 함수 `void add_tables(int a[][3], int b[][3], int result[][3], int rows)`를 만드세요. `a = { { 1, 2, 3 }, { 4, 5, 6 } }`과 `b = { { 10, 20, 30 }, { 40, 50, 60 } }`을 더한 `result`를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
11 22 33
44 55 66
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void add_tables(int a[][3], int b[][3], int result[][3], int rows)
{
    int i, j;

    for (i = 0; i < rows; i++)
    {
        for (j = 0; j < 3; j++)
        {
            result[i][j] = a[i][j] + b[i][j];
        }
    }
}

int main(void)
{
    int a[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
    int b[2][3] = { { 10, 20, 30 }, { 40, 50, 60 } };
    int result[2][3];
    int i, j;

    add_tables(a, b, result, 2);

    for (i = 0; i < 2; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%d ", result[i][j]);
        }
        printf("\n");
    }
    return 0;
}
```

</details>

#### 21. 펼쳐서 찾은 최댓값의 위치

`int a[3][4] = { { 3, 8, 1, 9 }, { 7, 2, 14, 5 }, { 6, 11, 4, 10 } };`의 최댓값을 `int *p = &a[0][0];`과 반복문 하나(`k`는 0부터 11)로 찾으세요. 찾은 `k`로 행과 열을 계산해 출력하세요.

**입력 예**: 없음

**출력 예**

```text
최댓값 14, 위치 1행 2열
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3][4] = { { 3, 8, 1, 9 }, { 7, 2, 14, 5 }, { 6, 11, 4, 10 } };
    int *p = &a[0][0];
    int maxIndex = 0;
    int k;

    for (k = 1; k < 12; k++)
    {
        if (p[k] > p[maxIndex])
        {
            maxIndex = k;
        }
    }

    printf("최댓값 %d, 위치 %d행 %d열\n", p[maxIndex], maxIndex / 4, maxIndex % 4);
    return 0;
}
```

`k = i * 4 + j`이므로 거꾸로 행은 `k / 4`, 열은 `k % 4`입니다. 14는 `k = 6`에 있으므로 6 / 4 = 1행, 6 % 4 = 2열입니다.

</details>

#### 22. 맵에서 플레이어 찾기

`#`은 벽, `.`은 길, `P`는 플레이어인 맵 `char map[4][6] = { "#####", "#...#", "#.P.#", "#####" };`이 있습니다. 맵과 행 개수, 결과를 담을 두 변수의 주소를 받아 `P`의 행과 열을 알려 주는 함수 `void find_player(char map[][6], int rows, int *row, int *col)`을 만드세요. `P`가 없으면 두 값을 `-1`로 두세요.

**입력 예**: 없음

**출력 예**

```text
P 위치: 2행 2열
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void find_player(char map[][6], int rows, int *row, int *col)
{
    int i, j;

    *row = -1;
    *col = -1;
    for (i = 0; i < rows; i++)
    {
        for (j = 0; map[i][j] != '\0'; j++)
        {
            if (map[i][j] == 'P')
            {
                *row = i;
                *col = j;
            }
        }
    }
}

int main(void)
{
    char map[4][6] = { "#####", "#...#", "#.P.#", "#####" };
    int r, c;

    find_player(map, 4, &r, &c);
    printf("P 위치: %d행 %d열\n", r, c);
    return 0;
}
```

한 행은 글자 5개와 `'\0'`으로 6칸입니다. 안쪽 반복은 행마다 `'\0'`까지 돕니다. 결과가 두 개라서 `main`의 `r`, `c`의 주소를 넘겨 함수가 채우게 합니다.

</details>

### 어려움

#### 23. 제자리 전치

3행 3열 배열의 행과 열을 맞바꾸는(`a[i][j]`와 `a[j][i]`를 교환하는) 함수 `void transpose(int a[][3])`를 만드세요. 다른 배열을 쓰지 말고 받은 배열 안에서 바꾸세요. `{ { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } }`을 바꾼 결과를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1 4 7
2 5 8
3 6 9
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void transpose(int a[][3])
{
    int i, j, temp;

    for (i = 0; i < 3; i++)
    {
        for (j = i + 1; j < 3; j++)
        {
            temp = a[i][j];
            a[i][j] = a[j][i];
            a[j][i] = temp;
        }
    }
}

int main(void)
{
    int a[3][3] = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 } };
    int i, j;

    transpose(a);

    for (i = 0; i < 3; i++)
    {
        for (j = 0; j < 3; j++)
        {
            printf("%d ", a[i][j]);
        }
        printf("\n");
    }
    return 0;
}
```

| 바꾸는 쌍 | 바꾼 값 |
|---|---|
| `a[0][1]`과 `a[1][0]` | 2와 4 |
| `a[0][2]`와 `a[2][0]` | 3과 7 |
| `a[1][2]`와 `a[2][1]` | 6과 8 |

`j`를 `i + 1`부터 돌려 대각선 위쪽 칸만 한 번씩 바꿉니다. `j`를 0부터 돌리면 같은 쌍을 두 번 바꿔 원래대로 돌아갑니다.

</details>

#### 24. 합이 가장 큰 행을 포인터로 돌려주기

열이 4개인 2차원 배열에서 합이 가장 큰 행을 찾아 **그 행 첫 칸의 주소**를 돌려주는 함수 `int *best_row(int a[][4], int rows)`를 만드세요. `main`은 돌려받은 포인터만으로 그 행의 값과 합을 출력합니다. 배열은 `{ { 10, 20, 30, 40 }, { 50, 5, 5, 5 }, { 25, 25, 25, 30 } }`을 씁니다.

**입력 예**: 없음

**출력 예**

```text
가장 합이 큰 행: 25 25 25 30 (합 105)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int *best_row(int a[][4], int rows)
{
    int best = 0;
    int bestSum = 0;
    int i, j, sum;

    for (i = 0; i < rows; i++)
    {
        sum = 0;
        for (j = 0; j < 4; j++)
        {
            sum += a[i][j];
        }
        if (i == 0 || sum > bestSum)
        {
            best = i;
            bestSum = sum;
        }
    }
    return a[best];
}

int main(void)
{
    int a[3][4] = { { 10, 20, 30, 40 }, { 50, 5, 5, 5 }, { 25, 25, 25, 30 } };
    int *row = best_row(a, 3);
    int sum = 0;
    int j;

    printf("가장 합이 큰 행: ");
    for (j = 0; j < 4; j++)
    {
        printf("%d ", row[j]);
        sum += row[j];
    }
    printf("(합 %d)\n", sum);
    return 0;
}
```

행별 합은 100, 65, 105라서 2행이 뽑힙니다. `a[best]`는 `main`이 만든 배열 안의 주소라서 함수가 끝난 뒤에도 유효합니다. 함수의 지역 변수 주소를 돌려주는 것과 다릅니다. `i == 0`일 때는 비교 없이 첫 행의 합을 기준값으로 삼습니다.

</details>

#### 25. 맵에서 플레이어 움직이기

맵 `char map[5][6] = { "#####", "#P..#", "#.#.#", "#...#", "#####" };`에서 플레이어는 1행 1열에 있습니다. 이동 명령 문자열(`U` 위, `D` 아래, `L` 왼쪽, `R` 오른쪽)을 입력받아 차례로 움직이세요. 가려는 칸이 벽(`#`)이면 움직이지 않습니다.

한 번 움직이는 함수는 `int move_player(char map[][6], int *row, int *col, char cmd)`로 만듭니다. 움직였으면 1, 벽에 막혔으면 0을 돌려주고, 움직였을 때는 원래 칸을 `.`으로, 새 칸을 `P`로 바꾸고 `*row`, `*col`도 새 위치로 바꿉니다. 모든 명령을 처리한 뒤 맵, 최종 위치, 벽에 막힌 횟수를 출력하세요.

**입력 예**

```text
RRDDLU
```

**출력 예**

```text
#####
#...#
#.#.#
#.P.#
#####
위치: 3행 2열, 막힌 횟수: 1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int move_player(char map[][6], int *row, int *col, char cmd)
{
    int nr = *row;
    int nc = *col;

    if (cmd == 'U')
    {
        nr--;
    }
    else if (cmd == 'D')
    {
        nr++;
    }
    else if (cmd == 'L')
    {
        nc--;
    }
    else if (cmd == 'R')
    {
        nc++;
    }

    if (map[nr][nc] == '#')
    {
        return 0;
    }

    map[*row][*col] = '.';
    map[nr][nc] = 'P';
    *row = nr;
    *col = nc;
    return 1;
}

int main(void)
{
    char map[5][6] = { "#####", "#P..#", "#.#.#", "#...#", "#####" };
    char cmds[50];
    int row = 1;
    int col = 1;
    int blocked = 0;
    int i;

    scanf("%s", cmds);

    for (i = 0; cmds[i] != '\0'; i++)
    {
        if (move_player(map, &row, &col, cmds[i]) == 0)
        {
            blocked++;
        }
    }

    for (i = 0; i < 5; i++)
    {
        printf("%s\n", map[i]);
    }
    printf("위치: %d행 %d열, 막힌 횟수: %d\n", row, col, blocked);
    return 0;
}
```

| 명령 | 가려는 칸 | 칸의 글자 | 결과 위치 |
|---|---|---|---|
| 시작 | | | (1, 1) |
| R | (1, 2) | `.` | (1, 2) |
| R | (1, 3) | `.` | (1, 3) |
| D | (2, 3) | `.` | (2, 3) |
| D | (3, 3) | `.` | (3, 3) |
| L | (3, 2) | `.` | (3, 2) |
| U | (2, 2) | `#` | 막힘, (3, 2) |

맵 가장자리가 모두 벽이므로 `nr`, `nc`가 배열 범위를 벗어나기 전에 항상 벽에 막힙니다. `map[i]`는 `i`행 문자열의 첫 칸 주소라서 `%s`로 한 행씩 출력할 수 있습니다.

</details>

---

[<< 이전 문서](./17-pointer-to-pointer.md) / [다음 문서 >>](./19-function-void-pointer.md)

[상위 문서로 돌아가기](./README.md)
