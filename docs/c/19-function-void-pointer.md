# Chapter 19 함수 포인터와 void 포인터

## 학습 목표

- 함수도 메모리에 놓여 있고 함수 이름이 그 함수의 주소라는 것을 `%p` 출력으로 확인한다.
- `int (*fp)(int, int)` 모양으로 함수 포인터를 선언하고, 함수를 넣고, 함수 포인터로 함수를 호출한다.
- 함수 포인터를 매개변수로 받아 대신 호출해 주는 콜백 함수를 만들고, 배열 처리와 정렬 기준에 쓴다.
- 함수 포인터 배열로 메뉴 번호에 따라 다른 함수를 실행하는 프로그램을 만든다.
- `void *`에 어떤 자료형의 주소든 담고, 알맞은 포인터 자료형으로 바꾸어 값을 읽고 쓴다.
- 표준 함수 `qsort`에 비교 함수를 넘겨 배열을 정렬한다.
- `int main(int argc, char *argv[])`로 명령 인수를 받고, Visual Studio의 「명령 인수」 설정과 명령 프롬프트로 인수를 넣어 실행한다.

## 본문

### 19-1 함수도 메모리에 있다

변수는 메모리의 칸에 들어 있고, `&변수`로 그 칸의 주소를 구할 수 있습니다. 함수도 마찬가지입니다. 프로그램을 실행하면 각 함수의 명령어(기계어)가 메모리에 올라가고, 함수의 명령어가 시작되는 위치에도 주소가 있습니다. 함수를 호출한다는 것은 "그 주소로 가서 명령어를 실행하고, 끝나면 돌아오라"는 뜻입니다.

C에서는 함수 이름 뒤에 소괄호를 붙이지 않고 **이름만 쓰면 그 함수의 주소**가 됩니다. 배열 이름만 쓰면 첫 칸의 주소가 되는 것과 비슷합니다. 아래 코드는 변수의 주소와 함수의 주소를 함께 출력합니다.

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int sub(int a, int b)
{
    return a - b;
}

int main(void)
{
    int score = 90;

    printf("score 변수의 주소: %p\n", &score);
    printf("add 함수의 주소  : %p\n", add);
    printf("sub 함수의 주소  : %p\n", sub);
    printf("add(7, 3)의 결과 : %d\n", add(7, 3));
    return 0;
}
```

**실행 결과(한 예)**

```text
score 변수의 주소: 000000A3C14FF8B4
add 함수의 주소  : 00007FF6E31B1023
sub 함수의 주소  : 00007FF6E31B1014
add(7, 3)의 결과 : 10
```

- `add`처럼 이름만 쓰면 함수가 실행되지 않고, 함수가 있는 주소가 됩니다. `%p`가 그 주소를 16진수 16자리로 출력합니다.
- `add(7, 3)`처럼 소괄호와 인자를 붙이면 함수가 호출되고, 그 결과 값 10이 됩니다.
- 함수의 주소와 지역 변수의 주소는 숫자 크기가 많이 다릅니다. 함수의 명령어가 놓이는 곳과 지역 변수가 놓이는 곳이 메모리에서 서로 다른 구역이기 때문입니다. 메모리 구역은 Chapter 25에서 다룹니다.
- 변수의 주소처럼 함수의 주소도 실행할 때마다 달라질 수 있습니다.

같은 이름이라도 소괄호가 있느냐 없느냐에 따라 뜻이 다릅니다.

| 쓴 모양 | 뜻 | 위 예제에서의 값 |
|---|---|---|
| `add` | `add` 함수의 주소 | `00007FF6E31B1023` 같은 주소 |
| `&add` | `add` 함수의 주소 (`add`와 같음) | `add`와 같은 주소 |
| `add(7, 3)` | `add` 함수를 호출한 결과 | `10` |

주소는 포인터 변수에 담을 수 있습니다. 함수의 주소도 포인터 변수에 담을 수 있고, 그런 포인터를 함수 포인터라고 합니다.

### 19-2 함수 포인터 선언하기

**함수 포인터**는 함수의 주소를 담는 포인터 변수입니다.

`int *p`를 선언할 때 `int`를 적는 이유는, 그 주소에 가서 몇 바이트를 어떤 모양으로 읽을지 알아야 하기 때문입니다. 함수 포인터도 같습니다. 그 주소의 함수를 호출하려면 **무엇을 넘기고 무엇을 돌려받는지**, 곧 함수의 매개변수 자료형과 반환형을 알아야 합니다. 그래서 함수 포인터의 선언에는 가리킬 함수의 모양을 모두 적습니다.

```text
반환형 (*포인터이름)(매개변수 자료형 목록);
```

`int` 두 개를 받아 `int`를 돌려주는 함수를 가리키는 포인터 `fp`는 이렇게 선언합니다.

```text
int   (*fp)   (int, int);
 |      |          |
 |      |          +-- 가리킬 함수의 매개변수 자료형: int, int
 |      +------------- fp는 포인터
 +-------------------- 가리킬 함수의 반환형: int
```

"`fp`는 `int` 두 개를 받아 `int`를 돌려주는 함수를 가리키는 포인터"라고 읽습니다.

선언을 쉽게 만드는 방법이 있습니다. 가리키고 싶은 함수의 원형을 적고, 함수 이름 자리를 `(*포인터이름)`으로 바꾸면 됩니다. 매개변수 이름은 적어도 되고 빼도 됩니다.

| 단계 | 모양 |
|---|---|
| 1. 함수 원형을 적는다 | `int add(int a, int b);` |
| 2. 이름 `add`를 `(*fp)`로 바꾼다 | `int (*fp)(int a, int b);` |
| 3. 매개변수 이름을 뺀다 (생략 가능) | `int (*fp)(int, int);` |

같은 방법으로 여러 모양의 함수에 맞는 함수 포인터를 선언할 수 있습니다.

| 가리킬 함수 | 함수 포인터 선언 |
|---|---|
| `int add(int a, int b)` | `int (*fp)(int, int);` |
| `double average(int a, int b)` | `double (*fp)(int, int);` |
| `char to_upper(char c)` | `char (*fp)(char);` |
| `void print_line(int n)` | `void (*fp)(int);` |
| `void hello(void)` | `void (*fp)(void);` |

`(*fp)`의 소괄호는 꼭 필요합니다. 소괄호 없이 `int *fp(int, int);`라고 쓰면 `*`가 반환형 `int` 쪽에 붙어서, "`int` 두 개를 받아 `int *`를 돌려주는 함수 `fp`"의 원형이 됩니다. 포인터 변수가 아니라 함수 원형이 되어 버립니다.

| 쓴 모양 | 뜻 |
|---|---|
| `int (*fp)(int, int);` | `fp`는 함수 포인터 변수 |
| `int *fp(int, int);` | `fp`는 `int *`를 돌려주는 함수 (함수 원형) |

이제 함수 포인터를 선언하고, 함수의 주소를 넣고, 호출해 봅니다.

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int main(void)
{
    int (*fp)(int, int);

    fp = add;
    printf("add의 주소: %p\n", add);
    printf("fp에 든 값: %p\n", fp);
    printf("fp(7, 3) = %d\n", fp(7, 3));
    printf("fp의 크기: %zu바이트\n", sizeof(fp));
    return 0;
}
```

**실행 결과(한 예)**

```text
add의 주소: 00007FF6E31B1023
fp에 든 값: 00007FF6E31B1023
fp(7, 3) = 10
fp의 크기: 8바이트
```

- `fp = add;`는 `add` 함수의 주소를 `fp`에 넣습니다. `add` 뒤에 소괄호를 붙이지 않습니다. `fp = add(7, 3);`이라고 쓰면 함수를 호출한 결과 10을 넣으려는 것이 되어 자료형이 맞지 않습니다.
- `add`의 주소와 `fp`에 든 값이 똑같습니다. `fp`가 `add`를 가리키고 있습니다.
- `fp(7, 3)`은 `fp`가 가리키는 함수, 곧 `add`를 7과 3으로 호출합니다. 결과는 `add(7, 3)`과 같은 10입니다.
- 함수 포인터도 주소를 담는 포인터이므로 64비트 Visual Studio에서 8바이트입니다. `int *`, `char *`와 같은 크기입니다.

그림으로 나타내면 다음과 같습니다.

```text
 fp (8바이트)                    메모리에 있는 add 함수
+------------------+           +---------------------------+
| 00007FF6E31B1023 | --------> | int add(int a, int b)     |
+------------------+           | {                         |
                               |     return a + b;         |
                               | }                         |
                               +---------------------------+
```

### 19-3 함수 포인터로 호출하는 두 가지 모양

함수 포인터에 주소를 넣을 때와 호출할 때, 각각 두 가지 모양을 쓸 수 있습니다.

| 하는 일 | 모양 1 | 모양 2 |
|---|---|---|
| 주소 넣기 | `fp = mul;` | `fp = &mul;` |
| 호출하기 | `fp(4, 5)` | `(*fp)(4, 5)` |

`*fp`는 "`fp`가 가리키는 것", 곧 함수 그 자체이므로 `(*fp)(4, 5)`는 그 함수를 호출한다는 뜻입니다. C는 함수 포인터에 소괄호를 바로 붙인 `fp(4, 5)`도 같은 뜻으로 받아 줍니다. 네 가지 조합이 모두 같은 결과인지 확인합니다.

```c
#include <stdio.h>

int mul(int a, int b)
{
    return a * b;
}

int main(void)
{
    int (*fp1)(int, int) = mul;
    int (*fp2)(int, int) = &mul;

    printf("%d\n", mul(4, 5));
    printf("%d\n", fp1(4, 5));
    printf("%d\n", (*fp1)(4, 5));
    printf("%d\n", fp2(4, 5));
    printf("%d\n", (*fp2)(4, 5));
    return 0;
}
```

**실행 결과**

```text
20
20
20
20
20
```

- `fp1`은 `mul`로, `fp2`는 `&mul`로 초기화했지만 둘 다 `mul`의 주소를 담습니다.
- 호출 모양이 달라도 모두 `mul(4, 5)`를 실행해 20이 나옵니다.

`(*fp1)(4, 5)`에서 `*fp1`을 감싼 소괄호를 빼고 `*fp1(4, 5)`라고 쓰면 안 됩니다. 함수 호출 `fp1(4, 5)`가 먼저 계산되어 20이 되고, 정수 20 앞에 `*`를 붙인 꼴이 되어 빌드 오류가 납니다. 이 과정에서는 짧고 읽기 쉬운 `fp = 함수이름;`과 `fp(인자)` 모양을 씁니다.

### 19-4 가리키는 함수 바꾸기

함수 포인터도 변수이므로, 담고 있는 주소를 바꿀 수 있습니다. 주소를 바꾸면 **같은 호출 문장이 다른 함수를 실행**합니다.

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int sub(int a, int b)
{
    return a - b;
}

int mul(int a, int b)
{
    return a * b;
}

int main(void)
{
    int (*fp)(int, int);

    fp = add;
    printf("%d\n", fp(10, 4));

    fp = sub;
    printf("%d\n", fp(10, 4));

    fp = mul;
    printf("%d\n", fp(10, 4));
    return 0;
}
```

**실행 결과**

```text
14
6
40
```

세 번의 `printf`는 모두 `fp(10, 4)`로 똑같이 생겼지만, 그때 `fp`에 든 주소가 다르므로 실행되는 함수가 다릅니다.

| 그때 `fp`가 가리키는 함수 | `fp(10, 4)`가 실제로 하는 일 | 결과 |
|---|---|---|
| `add` | `add(10, 4)` | 14 |
| `sub` | `sub(10, 4)` | 6 |
| `mul` | `mul(10, 4)` | 40 |

이 성질을 쓰면 **어떤 함수를 쓸지 고르는 부분**과 **고른 함수를 실행하는 부분**을 나눌 수 있습니다. 아래 코드는 입력받은 연산자에 따라 함수를 고르고, 계산은 `fp(a, b)` 한 곳에서만 합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int sub(int a, int b)
{
    return a - b;
}

int main(void)
{
    int a, b;
    char op;
    int (*fp)(int, int) = NULL;

    scanf("%d %c %d", &a, &op, &b);

    if (op == '+')
    {
        fp = add;
    }
    else if (op == '-')
    {
        fp = sub;
    }

    if (fp == NULL)
    {
        printf("모르는 연산자입니다.\n");
        return 0;
    }

    printf("%d %c %d = %d\n", a, op, b, fp(a, b));
    return 0;
}
```

**실행 결과** (`12 - 5`를 입력한 경우)

```text
12 - 5
12 - 5 = 7
```

**실행 결과** (`12 * 5`를 입력한 경우)

```text
12 * 5
모르는 연산자입니다.
```

- 형식 문자열 `"%d %c %d"`의 공백은 입력의 공백을 건너뛰게 해 줍니다. 그래서 `%c`에 공백이 아닌 `-`가 들어갑니다.
- `fp`를 `NULL`로 초기화해 두었으므로, `+`도 `-`도 아니면 `fp`는 계속 `NULL`입니다.
- `NULL`인 함수 포인터를 호출하면 주소 0에 있는 명령어를 실행하려다 프로그램이 강제로 종료됩니다. 그래서 호출하기 전에 `fp == NULL`인지 확인합니다. 일반 포인터를 역참조하기 전에 `NULL`을 확인하는 것과 같은 습관입니다.

### 19-5 함수 포인터의 자료형이 맞아야 한다

함수 포인터에는 선언할 때 적은 모양과 **똑같은 모양의 함수**만 넣어야 합니다. 매개변수 개수, 매개변수 자료형, 반환형이 모두 같아야 합니다. 모양이 다른 함수를 넣으면 어떻게 되는지 봅니다.

```c
#include <stdio.h>

int square(int n)
{
    return n * n;
}

int main(void)
{
    int (*fp)(int, int) = square;

    printf("%d\n", fp(3, 4));
    return 0;
}
```

`fp`는 `int` 두 개를 받는 함수를 가리키도록 선언했는데, `square`는 `int` 하나를 받습니다. Visual Studio는 이 줄에 **경고 C4113**을 보여 줍니다. "두 함수 포인터의 매개변수 목록이 다르다"는 뜻입니다. 경고라서 빌드는 되지만, `fp(3, 4)`는 인자 하나를 받는 함수에 인자 두 개를 넘기는 잘못된 호출입니다. 어떤 값이 나올지 정해져 있지 않으므로, 이 경고가 보이면 반드시 선언을 고칩니다.

가리킬 함수마다 모양에 맞는 함수 포인터를 따로 선언하면 됩니다.

```c
#include <stdio.h>

int square(int n)
{
    return n * n;
}

int add(int a, int b)
{
    return a + b;
}

int main(void)
{
    int (*one)(int) = square;
    int (*two)(int, int) = add;

    printf("%d\n", one(6));
    printf("%d\n", two(6, 7));
    return 0;
}
```

**실행 결과**

```text
36
13
```

| 함수 포인터 | 넣은 함수 | 모양이 맞는가 |
|---|---|---|
| `int (*one)(int)` | `int square(int n)` | 맞음: `int` 하나를 받아 `int`를 돌려줌 |
| `int (*two)(int, int)` | `int add(int a, int b)` | 맞음: `int` 두 개를 받아 `int`를 돌려줌 |
| `int (*fp)(int, int)` | `int square(int n)` | 틀림: 매개변수 개수가 다름 (경고 C4113) |

### 19-6 함수 포인터를 매개변수로 넘기기: 콜백

함수 포인터는 변수이므로 함수의 매개변수가 될 수 있습니다. 그러면 **함수를 다른 함수에게 넘길 수** 있습니다. 넘겨받은 쪽은 그 함수를 필요한 때에 대신 호출합니다.

이렇게 다른 함수에게 넘겨서, 그 함수가 대신 불러 주는 함수를 **콜백 함수**라고 합니다. 콜백(callback)은 "나중에 다시 불러 준다"는 뜻입니다. 식당에서 진동벨을 받아 두면 음식이 준비되었을 때 식당이 벨을 울려 주는 것처럼, 할 일을 미리 맡겨 두고 알맞은 때에 불려 가는 함수입니다.

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int mul(int a, int b)
{
    return a * b;
}

void calc_and_print(int a, int b, int (*op)(int, int))
{
    int result = op(a, b);
    printf("결과: %d\n", result);
}

int main(void)
{
    calc_and_print(6, 3, add);
    calc_and_print(6, 3, mul);
    return 0;
}
```

**실행 결과**

```text
결과: 9
결과: 18
```

- `calc_and_print`의 세 번째 매개변수 `int (*op)(int, int)`는 함수 포인터입니다. 매개변수 자리에서도 선언 모양은 같습니다.
- `calc_and_print(6, 3, add)`는 세 번째 인자로 `add`의 주소를 넘깁니다. 함수 이름 뒤에 소괄호를 붙이지 않습니다.
- `calc_and_print` 안의 `op(a, b)`는 넘겨받은 함수를 호출합니다. 첫 번째 호출에서는 `add(6, 3)`, 두 번째 호출에서는 `mul(6, 3)`이 됩니다.

첫 번째 호출의 흐름을 그리면 다음과 같습니다.

```text
main                          calc_and_print                    add
calc_and_print(6, 3, add) --> a = 6, b = 3, op = add
                              op(6, 3) 호출 ------------------> return 6 + 3;
                              result = 9  <------- 9 ----------
                              "결과: 9" 출력
main으로 돌아옴 <------------
```

`calc_and_print`는 "두 수로 무언가를 계산해서 결과를 출력한다"는 틀만 가지고 있고, 무엇을 계산할지는 호출하는 쪽이 함수를 넘겨서 정합니다. 계산 방법을 바꾸고 싶으면 `calc_and_print`는 그대로 두고 넘기는 함수만 바꾸면 됩니다.

콜백 함수는 반환값이 없는 `void` 함수여도 됩니다. 아래의 `repeat`는 넘겨받은 함수를 `n`번 호출합니다.

```c
#include <stdio.h>

void print_star(void)
{
    printf("*");
}

void print_dash(void)
{
    printf("-");
}

void repeat(int n, void (*action)(void))
{
    int i;
    for (i = 0; i < n; i++)
    {
        action();
    }
    printf("\n");
}

int main(void)
{
    repeat(5, print_star);
    repeat(3, print_dash);
    repeat(4, print_star);
    return 0;
}
```

**실행 결과**

```text
*****
---
****
```

- `void (*action)(void)`는 매개변수도 반환값도 없는 함수를 가리키는 포인터입니다.
- `action()`은 넘겨받은 함수를 호출합니다. 매개변수가 없는 함수도 호출할 때는 빈 소괄호를 붙입니다.
- `repeat(5, print_star)`는 `print_star`를 5번 호출해 `*****`를 출력하고 줄을 바꿉니다. 반복하는 틀은 `repeat` 하나이고, 반복할 일은 넘기는 함수가 정합니다.

### 19-7 콜백으로 배열 다루기

배열의 모든 칸에 같은 일을 하는 함수에 콜백을 넘기면, 반복문은 한 번만 쓰고 칸마다 할 일은 바꿔 끼울 수 있습니다. 함수에 배열을 넘기면 시작 주소가 넘어가므로, 함수 안에서 칸의 값을 바꾸면 원래 배열이 바뀝니다.

첫 번째 예제의 `apply`는 배열의 모든 칸을 넘겨받은 함수 `f`의 결과로 바꿉니다.

```c
#include <stdio.h>

int double_it(int x)
{
    return x * 2;
}

int square(int x)
{
    return x * x;
}

void apply(int arr[], int n, int (*f)(int))
{
    int i;
    for (i = 0; i < n; i++)
    {
        arr[i] = f(arr[i]);
    }
}

void print_array(int arr[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

int main(void)
{
    int a[5] = {1, 2, 3, 4, 5};

    print_array(a, 5);
    apply(a, 5, double_it);
    print_array(a, 5);
    apply(a, 5, square);
    print_array(a, 5);
    return 0;
}
```

**실행 결과**

```text
1 2 3 4 5 
2 4 6 8 10 
4 16 36 64 100 
```

| 호출 | 칸마다 하는 일 | 호출 뒤 배열 |
|---|---|---|
| (처음) | | 1 2 3 4 5 |
| `apply(a, 5, double_it)` | `arr[i] = double_it(arr[i])` | 2 4 6 8 10 |
| `apply(a, 5, square)` | `arr[i] = square(arr[i])` | 4 16 36 64 100 |

두 번째 `apply`는 이미 두 배가 된 배열에 적용되므로 2의 제곱 4, 4의 제곱 16처럼 계산됩니다.

두 번째 예제의 `count_if`는 조건을 검사하는 함수를 받아, 조건을 만족하는 칸의 개수를 셉니다. 조건 함수는 참이면 1, 거짓이면 0을 돌려줍니다. 비교 연산자의 결과가 1과 0이므로 `return x > 0;`처럼 비교식을 그대로 돌려주면 됩니다.

```c
#include <stdio.h>

int is_even(int x)
{
    return x % 2 == 0;
}

int is_positive(int x)
{
    return x > 0;
}

int is_big(int x)
{
    return x >= 100;
}

int count_if(int arr[], int n, int (*cond)(int))
{
    int i;
    int count = 0;
    for (i = 0; i < n; i++)
    {
        if (cond(arr[i]))
        {
            count++;
        }
    }
    return count;
}

int main(void)
{
    int a[8] = {12, -5, 7, 100, -20, 250, 3, 0};

    printf("짝수 개수: %d\n", count_if(a, 8, is_even));
    printf("양수 개수: %d\n", count_if(a, 8, is_positive));
    printf("100 이상 개수: %d\n", count_if(a, 8, is_big));
    return 0;
}
```

**실행 결과**

```text
짝수 개수: 5
양수 개수: 5
100 이상 개수: 2
```

| 값 | `is_even` | `is_positive` | `is_big` |
|---|---|---|---|
| 12 | 1 | 1 | 0 |
| -5 | 0 | 0 | 0 |
| 7 | 0 | 1 | 0 |
| 100 | 1 | 1 | 1 |
| -20 | 1 | 0 | 0 |
| 250 | 1 | 1 | 1 |
| 3 | 0 | 1 | 0 |
| 0 | 1 | 0 | 0 |
| 합계 | 5 | 5 | 2 |

-5는 `-5 % 2`가 -1이라 짝수가 아니고, 0은 `0 % 2`가 0이라 짝수입니다. 0은 0보다 크지 않으므로 양수가 아닙니다.

콜백이 없다면 `count_even`, `count_positive`, `count_big`처럼 반복문이 거의 똑같은 함수를 세 개 만들어야 합니다. 콜백을 쓰면 반복문은 `count_if` 하나에만 있고, 새 조건이 필요할 때는 조건 함수만 하나 더 만들면 됩니다.

### 19-8 정렬 기준을 콜백으로 바꾸기

Chapter 15의 15-4에서 배운 선택 정렬은 남은 칸 중 가장 작은 값을 찾아 앞으로 보냅니다. "가장 작은 값"을 찾는 비교 `arr[i] < arr[minIndex]`를 함수로 바꾸면, 함수만 바꿔 넘겨서 오름차순과 내림차순을 모두 할 수 있습니다.

비교 함수 `before(x, y)`는 "`x`가 `y`보다 앞에 와야 하면 1, 아니면 0"을 돌려줍니다.

```c
#include <stdio.h>

int ascending(int x, int y)
{
    return x < y;
}

int descending(int x, int y)
{
    return x > y;
}

void sort(int arr[], int n, int (*before)(int, int))
{
    int i, j, pick, temp;
    for (i = 0; i < n - 1; i++)
    {
        pick = i;
        for (j = i + 1; j < n; j++)
        {
            if (before(arr[j], arr[pick]))
            {
                pick = j;
            }
        }
        temp = arr[i];
        arr[i] = arr[pick];
        arr[pick] = temp;
    }
}

void print_array(int arr[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

int main(void)
{
    int scores[5] = {72, 95, 60, 88, 95};

    sort(scores, 5, ascending);
    printf("낮은 점수부터: ");
    print_array(scores, 5);

    sort(scores, 5, descending);
    printf("높은 점수부터: ");
    print_array(scores, 5);
    return 0;
}
```

**실행 결과**

```text
낮은 점수부터: 60 72 88 95 95 
높은 점수부터: 95 95 88 72 60 
```

- `ascending`을 넘기면 `before(arr[j], arr[pick])`이 `arr[j] < arr[pick]`이 되어, 남은 칸 중 가장 작은 값이 앞으로 옵니다.
- `descending`을 넘기면 `arr[j] > arr[pick]`이 되어, 남은 칸 중 가장 큰 값이 앞으로 옵니다.
- 정렬하는 반복문은 `sort` 하나입니다. 게임의 순위표에서 "점수 높은 순", "레벨 낮은 순"처럼 기준이 여러 개 필요할 때, 기준 함수만 새로 만들어 넘기면 됩니다.

`ascending`을 넘겼을 때 `sort`가 배열을 바꾸는 과정은 다음과 같습니다.

| `i` | 남은 칸에서 고른 값 (위치) | 바꾼 뒤 배열 |
|---|---|---|
| 시작 | | 72 95 60 88 95 |
| 0 | 60 (2) | 60 95 72 88 95 |
| 1 | 72 (2) | 60 72 95 88 95 |
| 2 | 88 (3) | 60 72 88 95 95 |
| 3 | 95 (3) | 60 72 88 95 95 |

### 19-9 함수 포인터 배열

같은 모양의 함수 포인터 여러 개는 배열로 묶을 수 있습니다. **함수 포인터 배열**은 칸마다 함수의 주소가 들어 있는 배열입니다.

선언은 함수 포인터 선언에서 이름 뒤에 `[칸 수]`를 붙입니다.

| 단계 | 모양 |
|---|---|
| 함수 포인터 하나 | `int (*op)(int, int);` |
| 이름 뒤에 `[4]`를 붙인 배열 | `int (*ops[4])(int, int);` |

```text
int   (*ops[4])   (int, int)
         |  |
         |  +-- ops는 칸이 4개인 배열
         +----- 각 칸은 포인터
나머지 부분: 각 칸이 가리키는 함수는 int 두 개를 받아 int를 돌려줌
```

다른 배열처럼 중괄호로 초기화하고, `ops[i]`로 칸을 고른 뒤 소괄호를 붙여 호출합니다. `ops[i](20, 6)`은 "`i`번 칸에 든 함수를 20과 6으로 호출하라"는 뜻입니다.

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int sub(int a, int b)
{
    return a - b;
}

int mul(int a, int b)
{
    return a * b;
}

int divide(int a, int b)
{
    return a / b;
}

int main(void)
{
    int (*ops[4])(int, int) = {add, sub, mul, divide};
    char symbols[4] = {'+', '-', '*', '/'};
    int i;

    for (i = 0; i < 4; i++)
    {
        printf("20 %c 6 = %d\n", symbols[i], ops[i](20, 6));
    }
    printf("ops의 크기: %zu바이트\n", sizeof(ops));
    return 0;
}
```

**실행 결과**

```text
20 + 6 = 26
20 - 6 = 14
20 * 6 = 120
20 / 6 = 3
ops의 크기: 32바이트
```

배열의 모습은 다음과 같습니다. `symbols`의 같은 번호 칸에 연산자 문자를 넣어 두어서, `i`번 칸의 함수와 문자가 짝을 이룹니다.

```text
          ops[0]    ops[1]    ops[2]    ops[3]
ops     +---------+---------+---------+---------+
        | add주소 | sub주소 | mul주소 | divide  |
        |         |         |         |  주소   |
        +---------+---------+---------+---------+
symbols    '+'       '-'       '*'       '/'
```

- 반복문이 `i`를 0부터 3까지 바꾸면서 `ops[i](20, 6)`을 호출하므로, 네 함수가 차례로 실행됩니다.
- `20 / 6`은 정수 나눗셈이라 3입니다.
- `ops`는 8바이트 포인터 4칸이므로 `sizeof(ops)`는 32바이트입니다.

### 19-10 함수 포인터 배열로 메뉴 만들기

게임의 메뉴는 번호를 입력받아 그 번호의 기능을 실행합니다. 메뉴 기능을 함수로 만들고 함수 포인터 배열에 담으면, 입력받은 번호를 인덱스로 써서 함수를 바로 고를 수 있습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int hp = 50;
int gold = 100;

void show_status(void)
{
    printf("HP: %d, 골드: %d\n", hp, gold);
}

void rest(void)
{
    hp = hp + 30;
    if (hp > 100)
    {
        hp = 100;
    }
    printf("휴식했습니다. HP: %d\n", hp);
}

void buy_potion(void)
{
    if (gold < 40)
    {
        printf("골드가 부족합니다.\n");
        return;
    }
    gold = gold - 40;
    printf("물약을 샀습니다. 남은 골드: %d\n", gold);
}

int main(void)
{
    void (*menu[3])(void) = {show_status, rest, buy_potion};
    int choice;

    do
    {
        printf("1.상태 2.휴식 3.물약 0.종료 > ");
        scanf("%d", &choice);

        if (choice >= 1 && choice <= 3)
        {
            menu[choice - 1]();
        }
        else if (choice != 0)
        {
            printf("없는 메뉴입니다.\n");
        }
    } while (choice != 0);

    printf("게임을 마칩니다.\n");
    return 0;
}
```

**실행 결과** (1, 2, 3, 3, 3, 1, 5, 0을 차례로 입력한 경우)

```text
1.상태 2.휴식 3.물약 0.종료 > 1
HP: 50, 골드: 100
1.상태 2.휴식 3.물약 0.종료 > 2
휴식했습니다. HP: 80
1.상태 2.휴식 3.물약 0.종료 > 3
물약을 샀습니다. 남은 골드: 60
1.상태 2.휴식 3.물약 0.종료 > 3
물약을 샀습니다. 남은 골드: 20
1.상태 2.휴식 3.물약 0.종료 > 3
골드가 부족합니다.
1.상태 2.휴식 3.물약 0.종료 > 1
HP: 80, 골드: 20
1.상태 2.휴식 3.물약 0.종료 > 5
없는 메뉴입니다.
1.상태 2.휴식 3.물약 0.종료 > 0
게임을 마칩니다.
```

- 메뉴 함수들은 매개변수도 반환값도 없으므로 `void (*menu[3])(void)`로 선언했습니다. 세 함수가 함께 쓰는 `hp`와 `gold`는 전역 변수입니다.
- 메뉴 번호는 1부터 시작하고 배열 인덱스는 0부터 시작하므로 `menu[choice - 1]`로 칸을 고릅니다. 1을 입력하면 `menu[0]`, 곧 `show_status`가 실행됩니다.
- `menu[choice - 1]()`의 마지막 `()`가 호출입니다. 매개변수가 없는 함수이므로 소괄호 안이 비어 있습니다.
- `choice >= 1 && choice <= 3` 검사가 꼭 필요합니다. 5를 입력했을 때 검사 없이 `menu[4]()`를 실행하면, 배열 밖의 알 수 없는 값을 함수 주소로 여기고 그곳으로 가서 실행하려다 프로그램이 강제로 종료될 수 있습니다.

같은 메뉴를 `switch`로 만들 수도 있습니다. 두 방법을 비교하면 다음과 같습니다.

| | `switch` | 함수 포인터 배열 |
|---|---|---|
| 번호로 기능 고르기 | `case 1:`, `case 2:`, ...마다 함수 호출 | `menu[choice - 1]()` 한 줄 |
| 메뉴 하나 추가 | 함수를 만들고 `case`를 하나 더 씀 | 함수를 만들고 배열 칸을 하나 늘림, 범위 검사의 3을 4로 |
| 어울리는 경우 | 메뉴마다 하는 일이 제각각이고 개수가 적을 때 | 같은 모양의 기능이 많을 때 |

### 19-11 void 포인터가 필요한 이유

포인터는 가리키는 자료형이 정해져 있습니다. `int *`에는 `int`의 주소를, `double *`에는 `double`의 주소를 넣습니다. Chapter 12에서 `double` 변수의 주소를 `int *`에 넣었을 때 Visual Studio가 **경고 C4133**("형식이 맞지 않는다")을 보여 주고, `*p`가 3.5가 아닌 0을 읽었습니다. 포인터의 자료형이 "그 주소에서 몇 바이트를 어떤 모양으로 읽을지"를 정하기 때문입니다. 자료형이 다른 포인터에 주소를 넣는 것은 실수일 가능성이 높아서 컴파일러가 경고로 알려 줍니다.

그런데 "자료형과 상관없이 아무 주소나 받는 함수"를 만들고 싶을 때가 있습니다. 예를 들어 `int`든 `double`이든 두 값을 맞바꿔 주는 함수, 어떤 자료형의 배열이든 정렬해 주는 함수가 그렇습니다. 이럴 때 쓰는 것이 `void` 포인터입니다.

**`void *`**(void 포인터)는 가리키는 곳의 자료형을 정하지 않은 포인터입니다. 어떤 자료형의 주소든 경고 없이 담을 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int level = 7;
    double speed = 2.5;
    char grade = 'S';
    void *vp;

    vp = &level;
    printf("&level: %p, vp: %p\n", &level, vp);

    vp = &speed;
    printf("&speed: %p, vp: %p\n", &speed, vp);

    vp = &grade;
    printf("&grade: %p, vp: %p\n", &grade, vp);

    printf("vp의 크기: %zu바이트\n", sizeof(vp));
    return 0;
}
```

**실행 결과(한 예)**

```text
&level: 0000007E2A6FF6A4, vp: 0000007E2A6FF6A4
&speed: 0000007E2A6FF6C8, vp: 0000007E2A6FF6C8
&grade: 0000007E2A6FF6E4, vp: 0000007E2A6FF6E4
vp의 크기: 8바이트
```

- 포인터 변수 `vp` 하나에 `int`, `double`, `char`의 주소를 차례로 넣었습니다. 경고가 나오지 않고, 넣은 주소가 그대로 들어 있습니다.
- `void *`도 주소 하나를 담으므로 8바이트입니다.

`void *`는 **"어디"는 알지만 "무엇"은 모르는** 포인터입니다.

| | `int *ip` | `void *vp` |
|---|---|---|
| 담는 것 | `int`의 주소 | 아무 자료형의 주소 |
| 주소가 가리키는 곳의 자료형 | `int`라고 알고 있음 | 모름 |
| `*`로 값 읽기 | `*ip` 가능 (4바이트를 `int`로 읽음) | `*vp` 불가 |

`void`라는 단어는 세 곳에서 쓰입니다. 모두 "정해진 것이 없다"는 뜻에서 나왔습니다.

| 쓰는 곳 | 예 | 뜻 |
|---|---|---|
| 반환형 자리 | `void print_line(int n)` | 돌려주는 값이 없음 |
| 매개변수 자리 | `int get_gold(void)` | 받는 값이 없음 |
| 포인터 | `void *vp` | 가리키는 곳의 자료형이 정해지지 않은 주소 |

### 19-12 void 포인터로 값 읽고 쓰기

`void *`로는 값을 바로 읽거나 쓸 수 없습니다. `printf("%d\n", *vp);`나 `*vp = 8;`처럼 `*vp`로 값을 쓰려고 하면 빌드 오류가 납니다. 그 주소에서 몇 바이트를 읽어야 하는지, 읽은 비트를 정수로 볼지 실수로 볼지 알 수 없기 때문입니다. 같은 이유로 `vp + 1`처럼 주소를 옮기는 계산도 빌드 오류입니다. 한 칸이 몇 바이트인지 모르기 때문입니다.

값을 읽으려면 먼저 `void *`를 **원래 자료형의 포인터로 바꿉니다.** `(double)`처럼 값의 자료형을 바꾸는 형 변환과 같은 모양으로, 소괄호 안에 포인터 자료형을 적습니다. `(int *)vp`는 "`vp`에 든 주소를 `int`의 주소로 여겨라"는 뜻입니다.

```c
#include <stdio.h>

int main(void)
{
    int level = 7;
    double speed = 2.5;
    void *vp;
    int *ip;

    vp = &level;
    ip = (int *)vp;
    printf("level: %d\n", *ip);

    *(int *)vp = 8;
    printf("level: %d\n", level);

    vp = &speed;
    printf("speed: %.1f\n", *(double *)vp);
    return 0;
}
```

**실행 결과**

```text
level: 7
level: 8
speed: 2.5
```

- `ip = (int *)vp;`는 `vp`의 주소를 `int *`로 바꿔 `ip`에 넣습니다. 그 뒤로는 `*ip`로 `level`의 값 7을 읽을 수 있습니다.
- `*(int *)vp = 8;`은 포인터 변수를 따로 만들지 않고 한 번에 씁니다. `vp`를 `int *`로 바꾸고, 그 주소의 `int` 칸에 8을 넣습니다. 그래서 `level`이 8이 되었습니다.
- `vp`에 `speed`의 주소를 넣은 뒤에는 `(double *)`로 바꿔서 읽습니다. 넣은 자료형과 같은 자료형으로 바꾸어 읽어야 올바른 값이 나옵니다.

`*(int *)vp`는 안쪽부터 읽습니다.

```text
*  (int *)vp
   ---------  1단계: vp의 주소를 int의 주소로 바꿈
-             2단계: 그 주소에 있는 int 값을 읽음 (또는 그 칸에 씀)
```

C에서는 `void *`를 다른 포인터 변수에 넣을 때 `ip = vp;`처럼 형 변환을 생략해도 자동으로 바뀝니다. 그래도 어떤 자료형으로 바꾸는지 눈에 보이도록 이 과정에서는 `(int *)`를 적습니다. `*(int *)vp`처럼 바로 역참조할 때는 형 변환을 생략할 수 없습니다.

### 19-13 잘못된 자료형으로 읽으면

`void *`를 형 변환할 때 컴파일러는 그 주소에 정말로 그 자료형이 있는지 확인하지 않습니다. 프로그래머가 `(char *)`라고 적으면 그대로 믿고 1바이트를 `char`로 읽습니다. 무슨 일이 생기는지 보려면 먼저 `int`가 메모리에 어떻게 놓이는지 알아야 합니다.

`unsigned char *`로 바꾸면 주소에서 1바이트씩 읽을 수 있습니다. `int` 4바이트를 한 바이트씩 16진수로 출력해 봅니다. `%02x`는 16진수를 두 자리로, 빈자리는 0으로 채워 출력합니다.

```c
#include <stdio.h>

int main(void)
{
    int n = 0x12345678;
    void *vp = &n;
    unsigned char *bp = (unsigned char *)vp;
    int i;

    for (i = 0; i < 4; i++)
    {
        printf("%d번째 바이트: %02x\n", i, bp[i]);
    }
    return 0;
}
```

**실행 결과**

```text
0번째 바이트: 78
1번째 바이트: 56
2번째 바이트: 34
3번째 바이트: 12
```

`0x12345678`을 적은 순서와 반대로, 가장 낮은 자리 바이트 `78`이 가장 앞 주소에 있습니다. Windows가 도는 인텔·AMD 계열 CPU는 여러 바이트로 된 값을 **낮은 자리 바이트부터** 메모리에 놓습니다. 이 방식을 **리틀 엔디언**이라고 합니다.

```text
int n = 0x12345678;

주소       n의 시작 +0   +1   +2   +3
          +-----------+----+----+----+
바이트     |    78     | 56 | 34 | 12 |
          +-----------+----+----+----+
            낮은 자리 ----------> 높은 자리
```

이제 `int`가 든 주소를 `char *`로 잘못 바꿔 읽어 봅니다. 321은 16진수로 `0x00000141`이고, 메모리에는 `41 01 00 00` 순서로 놓입니다.

```c
#include <stdio.h>

int main(void)
{
    int n = 321;
    void *vp = &n;

    printf("int로 읽기 : %d\n", *(int *)vp);
    printf("char로 읽기: %d\n", *(char *)vp);
    printf("char로 읽기: %c\n", *(char *)vp);
    return 0;
}
```

**실행 결과**

```text
int로 읽기 : 321
char로 읽기: 65
char로 읽기: A
```

```text
n = 321 = 0x00000141

          +----+----+----+----+
          | 41 | 01 | 00 | 00 |
          +----+----+----+----+
(int *)   |<----- 4바이트 ----->|  0x00000141 = 321
(char *)  |<-->|                    0x41 = 65 = 'A'
```

- `(int *)`로 바꾸면 4바이트를 모두 읽어 321이 나옵니다.
- `(char *)`로 바꾸면 첫 1바이트 `0x41`만 읽습니다. 0x41은 65이고, 아스키 코드 65는 `'A'`입니다. 저장한 적 없는 값 `A`가 나왔습니다.
- 빌드 오류도 경고도 나오지 않습니다. 형 변환을 적으면 컴파일러는 확인 없이 그 말을 믿기 때문입니다.

더 위험한 경우도 있습니다. 4바이트 `int`의 주소를 `(double *)`로 바꿔 읽으면 8바이트를 읽으므로, `int` 뒤에 있는 4바이트, 곧 다른 변수의 칸까지 읽게 됩니다. 써 넣으면 다른 변수의 값을 망가뜨립니다. 그래서 `void *`를 쓸 때는 **넣은 자료형 그대로 꺼낸다**는 규칙을 지킵니다. 무엇을 넣었는지는 컴파일러가 아니라 프로그래머가 기억해야 합니다.

### 19-14 void 포인터를 받는 함수

매개변수를 `void *`로 만들면 어떤 자료형의 주소든 받는 함수를 만들 수 있습니다. 대신 함수는 그 주소에 무엇이 있는지 모르므로, 자료형을 알려 주는 값을 함께 받거나 크기를 함께 받아야 합니다.

첫 번째 예제의 `print_value`는 주소와 함께 자료형을 나타내는 문자를 받습니다. `'i'`는 `int`, `'d'`는 `double`, `'c'`는 `char`입니다.

```c
#include <stdio.h>

void print_value(void *p, char type)
{
    if (type == 'i')
    {
        printf("정수: %d\n", *(int *)p);
    }
    else if (type == 'd')
    {
        printf("실수: %.2f\n", *(double *)p);
    }
    else if (type == 'c')
    {
        printf("문자: %c\n", *(char *)p);
    }
}

int main(void)
{
    int hp = 120;
    double rate = 0.75;
    char rank = 'B';

    print_value(&hp, 'i');
    print_value(&rate, 'd');
    print_value(&rank, 'c');
    return 0;
}
```

**실행 결과**

```text
정수: 120
실수: 0.75
문자: B
```

- `&hp`는 `int *`, `&rate`는 `double *`, `&rank`는 `char *`이지만 모두 `void *` 매개변수 `p`에 형 변환 없이 들어갑니다.
- 함수 안에서는 `type`을 보고 알맞은 자료형으로 바꿔 읽습니다. `print_value(&hp, 'd')`처럼 자료형 문자를 잘못 넘기면 19-13처럼 엉뚱한 값을 읽으므로, 주소와 자료형 문자를 맞게 넘기는 것은 호출하는 쪽의 책임입니다.

두 번째 예제의 `swap_any`는 자료형 문자 대신 **크기**를 받습니다. 어떤 자료형이든 결국 바이트들이므로, 크기만 알면 두 주소의 바이트를 하나씩 맞바꿔서 값을 교환할 수 있습니다.

크기는 `sizeof`로 구해 넘깁니다. **`size_t`**는 `sizeof`의 결과를 담는 자료형으로, 0 이상의 정수만 담는 부호 없는 정수입니다. 64비트 Visual Studio에서는 8바이트이고, `%zu`로 출력합니다.

```c
#include <stdio.h>

void swap_any(void *a, void *b, size_t size)
{
    unsigned char *pa = (unsigned char *)a;
    unsigned char *pb = (unsigned char *)b;
    unsigned char temp;
    size_t i;

    for (i = 0; i < size; i++)
    {
        temp = pa[i];
        pa[i] = pb[i];
        pb[i] = temp;
    }
}

int main(void)
{
    int x = 10, y = 20;
    double p = 1.5, q = 9.25;
    char c1 = 'A', c2 = 'Z';

    swap_any(&x, &y, sizeof(int));
    swap_any(&p, &q, sizeof(double));
    swap_any(&c1, &c2, sizeof(char));

    printf("x = %d, y = %d\n", x, y);
    printf("p = %.2f, q = %.2f\n", p, q);
    printf("c1 = %c, c2 = %c\n", c1, c2);
    return 0;
}
```

**실행 결과**

```text
x = 20, y = 10
p = 9.25, q = 1.50
c1 = Z, c2 = A
```

- `pa`와 `pb`는 두 주소를 1바이트 단위로 다루기 위한 `unsigned char *`입니다. `pa[i]`는 `a`의 주소에서 `i`바이트 떨어진 칸입니다.
- `int`를 바꿀 때는 4바이트, `double`은 8바이트, `char`는 1바이트를 하나씩 맞바꿉니다. 모든 바이트가 바뀌면 값 전체가 바뀐 것과 같습니다.
- Chapter 14의 `swap`은 `int *`를 받아서 `int`만 바꿀 수 있었지만, `swap_any`는 함수 하나로 세 자료형을 모두 바꿉니다.

`x = 10`, `y = 20`을 바꾸는 모습입니다. 10은 `0x0000000A`, 20은 `0x00000014`이고 리틀 엔디언으로 놓입니다.

```text
          i = 0  i = 1  i = 2  i = 3
바꾸기 전
  x:      | 0a | 00 | 00 | 00 |     = 10
  y:      | 14 | 00 | 00 | 00 |     = 20
바꾼 뒤 (i = 0부터 3까지 한 바이트씩 교환)
  x:      | 14 | 00 | 00 | 00 |     = 20
  y:      | 0a | 00 | 00 | 00 |     = 10
```

### 19-15 표준 함수 qsort: 콜백과 void 포인터를 함께

C 표준 라이브러리에는 배열을 정렬해 주는 함수 **`qsort`**가 있습니다. `qsort`는 어떤 자료형의 배열이든 정렬할 수 있도록 `void *`로 배열을 받고, 두 칸을 어떻게 비교할지는 콜백 함수로 받습니다. 함수 포인터와 `void *`를 함께 쓰는 대표적인 예입니다.

`qsort`를 쓰려면 맨 위에 `#include <stdlib.h>`를 적습니다. `#include <stdio.h>`가 `printf`를 쓰기 위한 줄인 것처럼, 이 줄은 `qsort`를 쓰기 위한 줄입니다. 자세한 뜻은 Chapter 26에서 다룹니다.

```text
qsort(배열의 시작 주소, 칸 수, 한 칸의 크기, 비교 함수);
```

| 인자 | 뜻 | 정수 배열 `scores`의 예 |
|---|---|---|
| 배열의 시작 주소 | 정렬할 배열 (`void *`로 받음) | `scores` |
| 칸 수 | 정렬할 칸의 개수 | `n` |
| 한 칸의 크기 | 한 칸이 몇 바이트인지 | `sizeof(scores[0])` |
| 비교 함수 | 두 칸을 비교하는 콜백 함수 | `compare_int` |

`qsort`는 배열이 `int`인지 모르기 때문에 한 칸의 크기를 받아서 칸을 나누고, 두 칸의 순서를 정해야 할 때마다 두 칸의 **주소**를 비교 함수에 넘깁니다. 비교 함수는 다음 모양으로 만듭니다.

```text
int 비교함수이름(const void *a, const void *b)
```

| 비교 함수의 반환값 | 뜻 |
|---|---|
| 음수 | `a`의 칸이 `b`의 칸보다 앞에 와야 함 |
| 0 | 두 칸의 순서가 상관없음 |
| 양수 | `a`의 칸이 `b`의 칸보다 뒤에 와야 함 |

`const void *`의 `const`는 "이 주소로 값을 읽기만 하고 바꾸지 않는다"는 약속입니다. 비교 함수는 값을 비교만 하므로 `const`가 붙어 있고, 형 변환할 때도 `(const int *)`처럼 `const`를 붙입니다.

```c
#include <stdio.h>
#include <stdlib.h>

int compare_int(const void *a, const void *b)
{
    int x = *(const int *)a;
    int y = *(const int *)b;

    if (x < y)
    {
        return -1;
    }
    if (x > y)
    {
        return 1;
    }
    return 0;
}

int main(void)
{
    int scores[6] = {72, 95, 60, 88, 41, 79};
    int n = sizeof(scores) / sizeof(scores[0]);
    int i;

    qsort(scores, n, sizeof(scores[0]), compare_int);

    for (i = 0; i < n; i++)
    {
        printf("%d ", scores[i]);
    }
    printf("\n");
    return 0;
}
```

**실행 결과**

```text
41 60 72 79 88 95 
```

- `qsort`는 정렬하는 동안 `compare_int`를 여러 번 호출합니다. 호출할 때마다 두 칸의 주소를 `a`와 `b`로 넘깁니다.
- `compare_int`는 받은 주소를 `const int *`로 바꿔 값을 읽고, `x`가 작으면 음수 -1을 돌려줍니다. 그러면 `qsort`는 작은 값을 앞에 둡니다. 그래서 작은 값부터 정렬되었습니다.
- `qsort`가 내부에서 어떤 순서로 비교 함수를 부르는지는 알 필요가 없습니다. 비교 규칙만 정확히 돌려주면 됩니다.

```text
main --- qsort(scores, 6, 4, compare_int) ---> qsort
                                                |
                     두 칸의 주소 a, b ------->  compare_int(a, b)
                     -1, 0, 1 중 하나 <--------  (필요할 때마다 여러 번)
                                                |
main <------------------- 정렬 끝 --------------+
```

비교 함수만 바꾸면 자료형도 순서도 바꿀 수 있습니다. 아래는 `double` 배열을 큰 값부터 정렬합니다. 큰 값이 앞에 와야 하므로 `x > y`일 때 음수를 돌려줍니다.

```c
#include <stdio.h>
#include <stdlib.h>

int compare_double_desc(const void *a, const void *b)
{
    double x = *(const double *)a;
    double y = *(const double *)b;

    if (x > y)
    {
        return -1;
    }
    if (x < y)
    {
        return 1;
    }
    return 0;
}

int main(void)
{
    double records[5] = {12.5, 9.75, 15.0, 11.25, 9.8};
    int i;

    qsort(records, 5, sizeof(records[0]), compare_double_desc);

    for (i = 0; i < 5; i++)
    {
        printf("%.2f ", records[i]);
    }
    printf("\n");
    return 0;
}
```

**실행 결과**

```text
15.00 12.50 11.25 9.80 9.75 
```

- 한 칸의 크기로 `sizeof(records[0])`, 곧 8을 넘겼으므로 `qsort`는 8바이트씩 칸을 나눕니다.
- 비교 함수에서 `return x - y;`처럼 차이를 돌려주면 안 됩니다. 반환형이 `int`라서 9.8 - 9.75 = 0.05 같은 차이가 0으로 잘려, 다른 두 값을 같은 값으로 판단하게 됩니다. 그래서 `if`로 비교해 -1, 1, 0을 돌려줍니다.

### 19-16 main 함수의 매개변수 argc와 argv

지금까지 `main`은 `int main(void)`로 받는 값이 없었습니다. 그런데 프로그램은 실행할 때 추가 정보를 받을 수 있습니다. 명령 프롬프트에서 `notepad memo.txt`라고 입력하면 메모장이 `memo.txt` 파일을 열고 시작합니다. 여기서 프로그램 이름 뒤에 적은 `memo.txt` 같은 단어들을 **명령 인수**라고 합니다.

`main`을 다음 모양으로 쓰면 명령 인수를 받을 수 있습니다.

```text
int main(int argc, char *argv[])
```

| 매개변수 | 이름의 유래 | 뜻 |
|---|---|---|
| `argc` | argument count | 명령 인수의 개수. **프로그램 이름도 하나로 셉니다** |
| `argv` | argument vector | 각 인수 문자열을 가리키는 포인터 배열 |

`argv`는 Chapter 17에서 본 문자열 포인터 배열입니다. 각 칸이 문자열 하나의 첫 글자 주소를 담습니다. 명령 프롬프트에서 `game.exe hello 123`으로 실행했다면 다음과 같습니다.

```text
argc = 3

argv[0] ---> "game.exe"   | g | a | m | e | . | e | x | e | \0 |
argv[1] ---> "hello"      | h | e | l | l | o | \0 |
argv[2] ---> "123"        | 1 | 2 | 3 | \0 |
argv[3] ---> NULL
```

- `argv[0]`은 프로그램 이름입니다. 사용자가 넣은 인수는 `argv[1]`부터입니다.
- `argv[argc]`, 곧 마지막 인수 다음 칸에는 `NULL`이 들어 있습니다.
- `123`도 정수가 아니라 문자열 `"123"`입니다. 명령 인수는 모두 문자열로 들어옵니다.
- `argc`, `argv`는 다른 이름으로 지어도 동작하지만, 거의 모든 C 코드가 이 이름을 쓰므로 그대로 씁니다.

받은 인수를 모두 출력하는 프로그램입니다.

```c
#include <stdio.h>

int main(int argc, char *argv[])
{
    int i;

    printf("argc = %d\n", argc);
    for (i = 0; i < argc; i++)
    {
        printf("argv[%d] = %s\n", i, argv[i]);
    }
    return 0;
}
```

Visual Studio에서 지금까지처럼 Ctrl+F5로 실행하면 명령 인수가 없으므로 다음처럼 출력됩니다.

**실행 결과(한 예)**

```text
argc = 1
argv[0] = C:\Users\사용자\source\repos\Chapter19\x64\Debug\Chapter19.exe
```

- 인수를 하나도 넣지 않아도 프로그램 이름이 있으므로 `argc`는 1입니다.
- Visual Studio가 실행하면 `argv[0]`에는 실행 파일의 전체 경로가 들어옵니다. 경로는 프로젝트를 만든 위치와 프로젝트 이름에 따라 다릅니다.
- 반복문 조건이 `i < argc`이므로 `argv[0]`부터 `argv[argc - 1]`까지 출력합니다.

### 19-17 Visual Studio에서 명령 인수 넣기

Visual Studio에서 Ctrl+F5로 실행할 때 명령 인수를 넣으려면 프로젝트 속성에 적어 둡니다.

1. 위쪽 메뉴에서 **프로젝트 → 속성**을 누릅니다. 솔루션 탐색기에서 프로젝트 이름을 마우스 오른쪽 버튼으로 누르고 맨 아래 **속성**을 눌러도 됩니다.
2. 속성 창 맨 위의 **구성**이 「활성(Debug)」인지 확인합니다.
3. 왼쪽 목록에서 **구성 속성 → 디버깅**을 누릅니다.
4. 오른쪽 목록에서 **명령 인수** 줄의 값 칸을 누르고 `hello 123`을 입력합니다. 프로그램 이름은 적지 않고, 프로그램 이름 뒤에 올 인수만 적습니다.
5. **적용**, **확인**을 누릅니다.
6. Ctrl+F5로 실행합니다.

19-16의 프로그램을 이렇게 실행하면 다음과 같이 출력됩니다.

**실행 결과(한 예)**

```text
argc = 3
argv[0] = C:\Users\사용자\source\repos\Chapter19\x64\Debug\Chapter19.exe
argv[1] = hello
argv[2] = 123
```

명령 인수는 공백을 기준으로 나뉩니다. 공백이 들어간 인수를 하나로 넘기려면 큰따옴표로 감쌉니다. 큰따옴표는 인수에 들어가지 않습니다.

| 「명령 인수」 칸에 적은 것 | `argc` | `argv[1]`부터 |
|---|---|---|
| (비워 둠) | 1 | 없음 |
| `hello` | 2 | `hello` |
| `hello 123` | 3 | `hello`, `123` |
| `a    b` (공백 여러 개) | 3 | `a`, `b` |
| `"Kim Minsu" 30` | 3 | `Kim Minsu`, `30` |

「명령 인수」 칸의 값은 프로젝트 설정에 저장되어, 지울 때까지 이후의 모든 실행에 쓰입니다. 인수 없이 실행하고 싶으면 같은 칸을 비우고 **적용**을 누릅니다. 이 설정은 2단계에서 고른 구성에만 적용되므로, 구성을 Release로 바꿔 실행한다면 Release에도 따로 적어야 합니다.

### 19-18 명령 프롬프트에서 직접 실행하기

빌드한 실행 파일은 Visual Studio 없이 명령 프롬프트에서 직접 실행할 수도 있습니다. 이때는 프로그램 이름 뒤에 인수를 바로 적습니다.

1. 위쪽 메뉴에서 **빌드 → 솔루션 빌드**를 눌러 실행 파일을 만듭니다.
2. 솔루션 탐색기 맨 위의 「솔루션 '프로젝트이름'」을 마우스 오른쪽 버튼으로 누르고 **파일 탐색기에서 폴더 열기**를 누릅니다. 솔루션 폴더가 파일 탐색기로 열립니다.
3. 파일 탐색기에서 `x64` 폴더, 그 안의 `Debug` 폴더로 차례로 들어갑니다. `프로젝트이름.exe` 파일이 보입니다.
4. 파일 탐색기 위쪽의 주소 표시줄을 누르고, 경로를 지운 자리에 `cmd`를 입력한 뒤 Enter를 누릅니다. 이 폴더를 현재 위치로 하는 명령 프롬프트 창이 열립니다.
5. 명령 프롬프트에 `Chapter19.exe hello 123`처럼 실행 파일 이름과 인수를 입력하고 Enter를 누릅니다. 실행 파일 이름은 자신의 프로젝트 이름으로 바꿔 적습니다.

**실행 결과(한 예)**

```text
C:\Users\사용자\source\repos\Chapter19\x64\Debug>Chapter19.exe hello 123
argc = 3
argv[0] = Chapter19.exe
argv[1] = hello
argv[2] = 123
```

명령 프롬프트에서 실행하면 `argv[0]`에는 사용자가 입력한 그대로의 프로그램 이름이 들어옵니다. `Chapter19 hello 123`처럼 `.exe`를 빼고 입력해도 실행되고, 그때 `argv[0]`은 `Chapter19`입니다. 이처럼 `argv[0]`의 내용은 실행한 방법에 따라 달라지므로, 프로그램에서는 보통 `argv[1]`부터 씁니다.

### 19-19 숫자 명령 인수 다루기

명령 인수는 모두 문자열이므로 `"25"`를 숫자로 쓰려면 정수로 바꿔야 합니다. 숫자 문자에서 `'0'`을 빼면 그 숫자가 되는 성질을 쓰면 됩니다. 앞에서부터 한 글자씩 읽으면서 지금까지의 값에 10을 곱하고 새 숫자를 더합니다. 맨 앞이 `-`이면 음수로 만듭니다.

```c
int to_int(const char *s)
{
    int i = 0;
    int sign = 1;
    int result = 0;

    if (s[0] == '-')
    {
        sign = -1;
        i = 1;
    }
    while (s[i] != '\0')
    {
        result = result * 10 + (s[i] - '0');
        i++;
    }
    return sign * result;
}
```

`"257"`을 바꾸는 과정은 다음과 같습니다.

| `i` | `s[i]` | `s[i] - '0'` | `result * 10 + 숫자` | `result` |
|---|---|---|---|---|
| 0 | `'2'` | 2 | 0 × 10 + 2 | 2 |
| 1 | `'5'` | 5 | 2 × 10 + 5 | 25 |
| 2 | `'7'` | 7 | 25 × 10 + 7 | 257 |
| 3 | `'\0'` | | 반복 끝 | 257 |

`"-40"`이면 `sign`이 -1이 되고 `i`가 1부터 시작해 `result`가 40이 되므로, -1 × 40 = -40을 돌려줍니다. 매개변수가 `const char *`인 것은 받은 문자열을 읽기만 하고 바꾸지 않기 때문입니다.

이 함수로 명령 인수로 받은 수를 모두 더합니다.

```c
#include <stdio.h>

int to_int(const char *s)
{
    int i = 0;
    int sign = 1;
    int result = 0;

    if (s[0] == '-')
    {
        sign = -1;
        i = 1;
    }
    while (s[i] != '\0')
    {
        result = result * 10 + (s[i] - '0');
        i++;
    }
    return sign * result;
}

int main(int argc, char *argv[])
{
    int i;
    int sum = 0;

    if (argc < 2)
    {
        printf("사용법: 프로그램 이름 뒤에 더할 정수를 적으세요.\n");
        return 1;
    }

    for (i = 1; i < argc; i++)
    {
        sum = sum + to_int(argv[i]);
    }
    printf("%d개의 합: %d\n", argc - 1, sum);
    return 0;
}
```

**실행 결과** (명령 인수 `10 -3 25`)

```text
3개의 합: 32
```

**실행 결과** (명령 인수 없음)

```text
사용법: 프로그램 이름 뒤에 더할 정수를 적으세요.
```

- 반복문이 `i = 1`부터 시작하는 것은 `argv[0]`이 프로그램 이름이기 때문입니다.
- 인수가 `10`, `-3`, `25`이면 10 + (-3) + 25 = 32입니다. 더한 수의 개수는 프로그램 이름을 뺀 `argc - 1`입니다.
- 인수가 없으면 사용법을 알려 주고 `return 1;`로 끝냅니다. `main`이 0을 돌려주면 정상 종료, 0이 아닌 값을 돌려주면 "제대로 끝나지 않았다"는 뜻으로 프로그램을 실행한 쪽(운영체제)에 전해집니다. 명령 인수를 쓰는 프로그램은 인수가 부족할 때 이렇게 사용법을 출력하고 0이 아닌 값으로 끝내는 것이 관례입니다.
- `to_int`는 숫자와 맨 앞의 `-`만 처리합니다. `abc`처럼 숫자가 아닌 인수를 넣으면 엉뚱한 값이 나옵니다.

### 19-20 모두 합치기: 명령 인수 계산기

명령 인수로 `12 x 4`처럼 수, 연산자, 수를 받아 계산하는 프로그램입니다. 연산자 문자를 찾아 그 번호의 함수를 함수 포인터 배열에서 꺼내 호출합니다. 곱하기는 `x`로 적습니다.

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int sub(int a, int b)
{
    return a - b;
}

int mul(int a, int b)
{
    return a * b;
}

int divide(int a, int b)
{
    return a / b;
}

int to_int(const char *s)
{
    int i = 0;
    int sign = 1;
    int result = 0;

    if (s[0] == '-')
    {
        sign = -1;
        i = 1;
    }
    while (s[i] != '\0')
    {
        result = result * 10 + (s[i] - '0');
        i++;
    }
    return sign * result;
}

int main(int argc, char *argv[])
{
    int (*ops[4])(int, int) = {add, sub, mul, divide};
    char symbols[4] = {'+', '-', 'x', '/'};
    int a, b, i;
    int index = -1;

    if (argc != 4)
    {
        printf("사용법: 수 연산자 수 (연산자: + - x /)\n");
        return 1;
    }

    a = to_int(argv[1]);
    b = to_int(argv[3]);

    for (i = 0; i < 4; i++)
    {
        if (argv[2][0] == symbols[i])
        {
            index = i;
        }
    }

    if (index == -1)
    {
        printf("모르는 연산자: %s\n", argv[2]);
        return 1;
    }
    if (symbols[index] == '/' && b == 0)
    {
        printf("0으로 나눌 수 없습니다.\n");
        return 1;
    }

    printf("%d %c %d = %d\n", a, symbols[index], b, ops[index](a, b));
    return 0;
}
```

| 명령 인수 | 출력 |
|---|---|
| `12 x 4` | `12 x 4 = 48` |
| `20 / 6` | `20 / 6 = 3` |
| `-7 + 10` | `-7 + 10 = 3` |
| `7 p 2` | `모르는 연산자: p` |
| `5 / 0` | `0으로 나눌 수 없습니다.` |
| `12 x` | `사용법: 수 연산자 수 (연산자: + - x /)` |

- 프로그램 이름과 수, 연산자, 수를 합쳐 4개여야 하므로 `argc != 4`이면 사용법을 출력합니다.
- `argv[2]`는 연산자 문자열의 첫 글자 주소이고, `argv[2][0]`은 그 첫 글자입니다. 명령 인수 `12 x 4`에서 `argv[2][0]`은 `'x'`입니다.
- 반복문이 `symbols`에서 같은 문자를 찾으면 그 위치를 `index`에 저장합니다. `'x'`는 2번 칸이므로 `index`는 2이고, `ops[2]`, 곧 `mul`이 호출됩니다.
- 새 연산(예: 나머지)을 추가하려면 함수를 하나 만들고, `ops`와 `symbols`에 칸을 하나씩 늘리면 됩니다. 계산하는 줄 `ops[index](a, b)`는 바뀌지 않습니다.

## 연습문제

명령 인수를 쓰는 문제는 「명령 인수 예」에 적힌 값을 Visual Studio의 「명령 인수」 칸(프로젝트 → 속성 → 구성 속성 → 디버깅)에 넣고 실행합니다. 키보드 입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다.

### 쉬움

#### 1. 함수의 주소

`안녕하세요!`를 출력하는 함수 `void hello(void)`를 만드세요. `main`에서 `hello` 함수의 주소를 `%p`로 출력한 뒤, `hello`를 호출하세요. 주소는 실행할 때마다 다를 수 있습니다.

**입력 예**

```text
(입력 없음)
```

**출력 예(한 예)**

```text
hello의 주소: 00007FF7C2A11005
안녕하세요!
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void hello(void)
{
    printf("안녕하세요!\n");
}

int main(void)
{
    printf("hello의 주소: %p\n", hello);
    hello();
    return 0;
}
```

`hello`는 함수의 주소이고, `hello()`는 함수 호출입니다.

</details>

#### 2. 함수 포인터 선언

두 정수의 평균을 돌려주는 함수 `double average(int a, int b)`를 만드세요. `main`에서 이 함수를 가리키는 함수 포인터 `fp`를 선언해 `average`를 넣고, 정수 두 개를 입력받아 `fp`로 평균을 구해 소수점 아래 한 자리로 출력하세요.

**입력 예**

```text
3 4
```

**출력 예**

```text
3.5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

double average(int a, int b)
{
    return (a + b) / 2.0;
}

int main(void)
{
    double (*fp)(int, int) = average;
    int a, b;

    scanf("%d %d", &a, &b);
    printf("%.1f\n", fp(a, b));
    return 0;
}
```

함수 원형 `double average(int a, int b)`에서 이름을 `(*fp)`로 바꾸고 매개변수 이름을 빼면 `double (*fp)(int, int)`입니다.

</details>

#### 3. 두 가지 호출 모양

정수를 받아 세 배를 돌려주는 함수 `int triple(int x)`를 만드세요. `main`에서 함수 포인터 `fp`에 `triple`을 넣고, 정수 하나를 입력받아 `fp(x)` 모양과 `(*fp)(x)` 모양으로 한 번씩 호출해 결과를 한 줄에 하나씩 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
21
21
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int triple(int x)
{
    return x * 3;
}

int main(void)
{
    int (*fp)(int) = triple;
    int x;

    scanf("%d", &x);
    printf("%d\n", fp(x));
    printf("%d\n", (*fp)(x));
    return 0;
}
```

</details>

#### 4. 가리키는 함수 바꾸기

큰 값을 돌려주는 `int max2(int a, int b)`와 작은 값을 돌려주는 `int min2(int a, int b)`를 만드세요. `main`에서는 함수 포인터 `fp` **하나만** 써서, 정수 두 개를 입력받아 먼저 `max2`를 넣어 큰 값을, 다음에 `min2`를 넣어 작은 값을 출력하세요.

**입력 예**

```text
8 3
```

**출력 예**

```text
큰 값: 8
작은 값: 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int max2(int a, int b)
{
    if (a > b)
    {
        return a;
    }
    return b;
}

int min2(int a, int b)
{
    if (a < b)
    {
        return a;
    }
    return b;
}

int main(void)
{
    int (*fp)(int, int);
    int a, b;

    scanf("%d %d", &a, &b);

    fp = max2;
    printf("큰 값: %d\n", fp(a, b));

    fp = min2;
    printf("작은 값: %d\n", fp(a, b));
    return 0;
}
```

</details>

#### 5. void 함수를 가리키는 포인터

`좋은 아침입니다.`를 출력하는 `void morning(void)`와 `안녕히 주무세요.`를 출력하는 `void night(void)`를 만드세요. `main`에서 함수 포인터 하나에 `morning`을 넣어 호출하고, 다시 `night`를 넣어 호출하세요.

**입력 예**

```text
(입력 없음)
```

**출력 예**

```text
좋은 아침입니다.
안녕히 주무세요.
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void morning(void)
{
    printf("좋은 아침입니다.\n");
}

void night(void)
{
    printf("안녕히 주무세요.\n");
}

int main(void)
{
    void (*greet)(void);

    greet = morning;
    greet();

    greet = night;
    greet();
    return 0;
}
```

매개변수도 반환값도 없는 함수이므로 `void (*greet)(void)`로 선언합니다.

</details>

#### 6. NULL 확인

`문이 열렸습니다.`를 출력하는 `void open_door(void)`를 만드세요. `main`에서 함수 포인터를 `NULL`로 초기화하고, 정수 하나를 입력받아 1이면 `open_door`를 넣으세요. 그다음 함수 포인터가 `NULL`이 아니면 호출하고, `NULL`이면 `실행할 함수가 없습니다.`를 출력하세요.

**입력 예 1**

```text
1
```

**출력 예 1**

```text
문이 열렸습니다.
```

**입력 예 2**

```text
2
```

**출력 예 2**

```text
실행할 함수가 없습니다.
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void open_door(void)
{
    printf("문이 열렸습니다.\n");
}

int main(void)
{
    void (*action)(void) = NULL;
    int n;

    scanf("%d", &n);
    if (n == 1)
    {
        action = open_door;
    }

    if (action != NULL)
    {
        action();
    }
    else
    {
        printf("실행할 함수가 없습니다.\n");
    }
    return 0;
}
```

`NULL`인 함수 포인터를 호출하면 프로그램이 강제로 종료되므로 호출 전에 확인합니다.

</details>

#### 7. 콜백으로 계산하기

함수 `void show(int a, int b, int (*op)(int, int))`를 만드세요. 이 함수는 넘겨받은 `op`로 `a`와 `b`를 계산해 `결과: 값`을 출력합니다. `add`와 `mul` 함수도 만들고, `main`에서 정수 두 개를 입력받아 `show`에 `add`를 넘겨 한 번, `mul`을 넘겨 한 번 호출하세요.

**입력 예**

```text
5 6
```

**출력 예**

```text
결과: 11
결과: 30
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int mul(int a, int b)
{
    return a * b;
}

void show(int a, int b, int (*op)(int, int))
{
    printf("결과: %d\n", op(a, b));
}

int main(void)
{
    int a, b;

    scanf("%d %d", &a, &b);
    show(a, b, add);
    show(a, b, mul);
    return 0;
}
```

</details>

#### 8. 반복 콜백

`#`을 하나 출력하는 `void print_hash(void)`와, 넘겨받은 함수를 `n`번 호출한 뒤 줄을 바꾸는 `void repeat(int n, void (*action)(void))`를 만드세요. `main`에서 정수 `n`을 입력받아 `repeat(n, print_hash)`를 호출하세요.

**입력 예**

```text
4
```

**출력 예**

```text
####
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_hash(void)
{
    printf("#");
}

void repeat(int n, void (*action)(void))
{
    int i;
    for (i = 0; i < n; i++)
    {
        action();
    }
    printf("\n");
}

int main(void)
{
    int n;

    scanf("%d", &n);
    repeat(n, print_hash);
    return 0;
}
```

</details>

#### 9. 모든 칸에 함수 적용

10을 더한 값을 돌려주는 `int plus_ten(int x)`와, 배열의 모든 칸을 `f(칸의 값)`으로 바꾸는 `void apply(int arr[], int n, int (*f)(int))`를 만드세요. `main`에서 정수 5개를 입력받아 `apply`로 `plus_ten`을 적용한 뒤 한 줄에 출력하세요.

**입력 예**

```text
1 2 3 4 5
```

**출력 예**

```text
11 12 13 14 15 
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int plus_ten(int x)
{
    return x + 10;
}

void apply(int arr[], int n, int (*f)(int))
{
    int i;
    for (i = 0; i < n; i++)
    {
        arr[i] = f(arr[i]);
    }
}

int main(void)
{
    int a[5];
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }

    apply(a, 5, plus_ten);

    for (i = 0; i < 5; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 10. 조건에 맞는 칸 세기

홀수이면 1, 아니면 0을 돌려주는 `int is_odd(int x)`와, 조건 함수를 받아 조건을 만족하는 칸의 개수를 돌려주는 `int count_if(int arr[], int n, int (*cond)(int))`를 만드세요. `main`에서 정수 6개를 입력받아 홀수의 개수를 출력하세요.

**입력 예**

```text
3 8 5 10 7 2
```

**출력 예**

```text
홀수 개수: 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int is_odd(int x)
{
    return x % 2 != 0;
}

int count_if(int arr[], int n, int (*cond)(int))
{
    int i;
    int count = 0;
    for (i = 0; i < n; i++)
    {
        if (cond(arr[i]))
        {
            count++;
        }
    }
    return count;
}

int main(void)
{
    int a[6];
    int i;

    for (i = 0; i < 6; i++)
    {
        scanf("%d", &a[i]);
    }
    printf("홀수 개수: %d\n", count_if(a, 6, is_odd));
    return 0;
}
```

`x % 2 != 0`으로 검사하면 -3처럼 `% 2`가 -1인 음수 홀수도 홀수로 셉니다.

</details>

#### 11. 함수 포인터 배열 차례로 호출

두 배를 돌려주는 `double_it`, 제곱을 돌려주는 `square`, 부호를 바꾼 값을 돌려주는 `negate` 함수를 만드세요. 셋 다 `int` 하나를 받아 `int`를 돌려줍니다. `main`에서 세 함수를 함수 포인터 배열에 담고, 정수 하나를 입력받아 반복문으로 세 함수를 차례로 호출한 결과를 한 줄에 하나씩 출력하세요.

**입력 예**

```text
5
```

**출력 예**

```text
10
25
-5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int double_it(int x)
{
    return x * 2;
}

int square(int x)
{
    return x * x;
}

int negate(int x)
{
    return -x;
}

int main(void)
{
    int (*funcs[3])(int) = {double_it, square, negate};
    int x, i;

    scanf("%d", &x);
    for (i = 0; i < 3; i++)
    {
        printf("%d\n", funcs[i](x));
    }
    return 0;
}
```

`int` 하나를 받아 `int`를 돌려주는 함수 포인터 `int (*f)(int)`의 이름 뒤에 `[3]`을 붙여 `int (*funcs[3])(int)`로 선언합니다.

</details>

#### 12. void 포인터로 정수 읽기

`main`에서 정수 하나를 입력받아 변수 `n`에 저장하고, `void *vp`에 `n`의 주소를 넣으세요. `vp`를 `int *`로 바꿔서 읽은 값의 두 배를 출력하세요.

**입력 예**

```text
21
```

**출력 예**

```text
42
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n;
    void *vp;
    int *ip;

    scanf("%d", &n);
    vp = &n;
    ip = (int *)vp;
    printf("%d\n", *ip * 2);
    return 0;
}
```

`*ip * 2`에서 앞의 `*`는 역참조, 뒤의 `*`는 곱하기입니다. 역참조가 먼저 계산되어 21 × 2 = 42입니다.

</details>

#### 13. void 포인터로 값 쓰기

`main`에 `double speed = 0.0;`을 선언하고 `void *vp`에 `speed`의 주소를 넣으세요. 실수 하나를 입력받아 다른 변수 `input`에 저장한 뒤, `vp`를 통해 그 값을 `speed`에 넣으세요. 마지막으로 `speed`를 `speed: 값` 모양으로, 소수점 아래 두 자리까지 출력하세요.

**입력 예**

```text
3.75
```

**출력 예**

```text
speed: 3.75
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    double speed = 0.0;
    double input;
    void *vp = &speed;

    scanf("%lf", &input);
    *(double *)vp = input;
    printf("speed: %.2f\n", speed);
    return 0;
}
```

`*(double *)vp = input;`은 `vp`의 주소를 `double *`로 바꾸고 그 칸에 `input`을 넣습니다. 그 칸이 `speed`이므로 `speed`가 바뀝니다.

</details>

#### 14. 인수 개수

명령 인수로 받은 인수가 몇 개인지 출력하세요. 프로그램 이름은 세지 않습니다.

**명령 인수 예**

```text
a b c
```

**출력 예**

```text
인수 3개
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(int argc, char *argv[])
{
    printf("인수 %d개\n", argc - 1);
    return 0;
}
```

`argc`는 프로그램 이름까지 세므로 4이고, 1을 빼면 3입니다. 인수 없이 실행하면 `인수 0개`가 출력됩니다.

</details>

#### 15. 인수 거꾸로 출력

명령 인수를 마지막 것부터 첫 번째 것까지 거꾸로 한 줄에 출력하세요. 프로그램 이름은 출력하지 않습니다.

**명령 인수 예**

```text
one two three
```

**출력 예**

```text
three two one 
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(int argc, char *argv[])
{
    int i;

    for (i = argc - 1; i >= 1; i--)
    {
        printf("%s ", argv[i]);
    }
    printf("\n");
    return 0;
}
```

마지막 인수는 `argv[argc - 1]`이고, 첫 번째 인수는 `argv[1]`입니다.

</details>

### 보통

#### 16. 사칙연산 메뉴

`add`, `sub`, `mul`, `divide` 함수를 함수 포인터 배열에 담으세요. 정수 두 개와 메뉴 번호(1: 덧셈, 2: 뺄셈, 3: 곱셈, 4: 나눗셈)를 입력받아, 함수 포인터 배열로 고른 함수의 결과를 출력하세요. 메뉴 번호가 1~4가 아니면 `잘못된 선택`, 나눗셈인데 두 번째 수가 0이면 `0으로 나눌 수 없음`을 출력하세요.

**입력 예**

```text
20 6 3
```

**출력 예**

```text
120
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int sub(int a, int b)
{
    return a - b;
}

int mul(int a, int b)
{
    return a * b;
}

int divide(int a, int b)
{
    return a / b;
}

int main(void)
{
    int (*ops[4])(int, int) = {add, sub, mul, divide};
    int a, b, choice;

    scanf("%d %d %d", &a, &b, &choice);

    if (choice < 1 || choice > 4)
    {
        printf("잘못된 선택\n");
    }
    else if (choice == 4 && b == 0)
    {
        printf("0으로 나눌 수 없음\n");
    }
    else
    {
        printf("%d\n", ops[choice - 1](a, b));
    }
    return 0;
}
```

메뉴 3은 `ops[2]`, 곧 `mul`이므로 20 × 6 = 120입니다. 범위 검사를 먼저 해야 배열 밖의 칸을 함수로 호출하는 일이 없습니다.

</details>

#### 17. 정렬 기준 고르기

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개, 셋째 줄에 1 또는 2를 입력받으세요. 1이면 작은 값부터, 2이면 큰 값부터 정렬해 출력합니다. 정렬 함수는 `void sort(int arr[], int n, int (*before)(int, int))` 하나만 만들고, 기준은 콜백 함수로 넘기세요.

**입력 예**

```text
5
29 10 14 37 13
2
```

**출력 예**

```text
37 29 14 13 10 
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int ascending(int x, int y)
{
    return x < y;
}

int descending(int x, int y)
{
    return x > y;
}

void sort(int arr[], int n, int (*before)(int, int))
{
    int i, j, pick, temp;
    for (i = 0; i < n - 1; i++)
    {
        pick = i;
        for (j = i + 1; j < n; j++)
        {
            if (before(arr[j], arr[pick]))
            {
                pick = j;
            }
        }
        temp = arr[i];
        arr[i] = arr[pick];
        arr[pick] = temp;
    }
}

int main(void)
{
    int a[100];
    int n, i, order;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }
    scanf("%d", &order);

    if (order == 1)
    {
        sort(a, n, ascending);
    }
    else
    {
        sort(a, n, descending);
    }

    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

</details>

#### 18. 가장 좋은 칸 찾기

`int find_best(int arr[], int n, int (*better)(int, int))`를 만드세요. 이 함수는 `better(arr[i], arr[best])`가 참일 때마다 `best`를 `i`로 바꿔서, 가장 좋은 칸의 인덱스를 돌려줍니다. 같은 값이 여러 개면 앞의 칸을 고릅니다. `bigger`와 `smaller`를 콜백으로 넘겨, 입력받은 정수들의 최댓값과 최솟값, 그 위치를 출력하세요. 첫 줄은 개수 `n`(1 이상 100 이하)입니다.

**입력 예**

```text
5
40 75 12 75 30
```

**출력 예**

```text
최댓값: 75 (위치 1)
최솟값: 12 (위치 2)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int bigger(int x, int y)
{
    return x > y;
}

int smaller(int x, int y)
{
    return x < y;
}

int find_best(int arr[], int n, int (*better)(int, int))
{
    int best = 0;
    int i;
    for (i = 1; i < n; i++)
    {
        if (better(arr[i], arr[best]))
        {
            best = i;
        }
    }
    return best;
}

int main(void)
{
    int a[100];
    int n, i, maxIndex, minIndex;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    maxIndex = find_best(a, n, bigger);
    minIndex = find_best(a, n, smaller);
    printf("최댓값: %d (위치 %d)\n", a[maxIndex], maxIndex);
    printf("최솟값: %d (위치 %d)\n", a[minIndex], minIndex);
    return 0;
}
```

75가 1번과 3번에 있지만, `bigger`는 더 클 때만 참이므로 3번 칸의 75는 1번 칸의 75를 이기지 못합니다. 그래서 위치는 1입니다.

</details>

#### 19. 자료형을 고르는 출력 함수

`void print_value(void *p, char type)`를 만드세요. `type`이 `'i'`이면 `정수: 값`, `'d'`이면 `실수: 값`(소수점 아래 두 자리), `'c'`이면 `문자: 값`을 출력합니다. `main`에서 자료형 문자 하나와 그 자료형의 값 하나를 입력받아, 알맞은 변수에 저장하고 그 주소를 `print_value`에 넘기세요. 자료형 문자가 셋 중 하나가 아니면 `모르는 자료형`을 출력합니다.

**입력 예**

```text
d 3.5
```

**출력 예**

```text
실수: 3.50
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_value(void *p, char type)
{
    if (type == 'i')
    {
        printf("정수: %d\n", *(int *)p);
    }
    else if (type == 'd')
    {
        printf("실수: %.2f\n", *(double *)p);
    }
    else if (type == 'c')
    {
        printf("문자: %c\n", *(char *)p);
    }
}

int main(void)
{
    char type;
    int i;
    double d;
    char c;

    scanf(" %c", &type);

    if (type == 'i')
    {
        scanf("%d", &i);
        print_value(&i, type);
    }
    else if (type == 'd')
    {
        scanf("%lf", &d);
        print_value(&d, type);
    }
    else if (type == 'c')
    {
        scanf(" %c", &c);
        print_value(&c, type);
    }
    else
    {
        printf("모르는 자료형\n");
    }
    return 0;
}
```

자료형 문자를 먼저 읽고, 그 문자에 맞는 형식 지정자로 값을 읽습니다. 문자 값을 읽을 때는 앞의 공백을 건너뛰도록 `" %c"`를 씁니다. 입력이 `i 42`이면 `정수: 42`, `c Z`이면 `문자: Z`가 출력됩니다.

</details>

#### 20. swap_any로 배열 뒤집기

19-14의 `swap_any`를 그대로 쓰세요. `double` 4개를 입력받아 배열에 넣고, `swap_any`로 앞뒤 칸을 맞바꿔 배열을 뒤집은 뒤 소수점 아래 두 자리로 한 줄에 출력하세요.

**입력 예**

```text
1.5 2.25 3.0 4.75
```

**출력 예**

```text
4.75 3.00 2.25 1.50 
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap_any(void *a, void *b, size_t size)
{
    unsigned char *pa = (unsigned char *)a;
    unsigned char *pb = (unsigned char *)b;
    unsigned char temp;
    size_t i;

    for (i = 0; i < size; i++)
    {
        temp = pa[i];
        pa[i] = pb[i];
        pb[i] = temp;
    }
}

int main(void)
{
    double a[4];
    int i;

    for (i = 0; i < 4; i++)
    {
        scanf("%lf", &a[i]);
    }

    for (i = 0; i < 4 / 2; i++)
    {
        swap_any(&a[i], &a[3 - i], sizeof(double));
    }

    for (i = 0; i < 4; i++)
    {
        printf("%.2f ", a[i]);
    }
    printf("\n");
    return 0;
}
```

`i`가 0일 때 0번과 3번, `i`가 1일 때 1번과 2번 칸을 바꿉니다. 칸마다 8바이트를 한 바이트씩 맞바꿉니다.

</details>

#### 21. qsort로 큰 값부터

첫 줄에 개수 `n`(1 이상 100 이하), 둘째 줄에 정수 `n`개를 입력받아 `qsort`로 큰 값부터 정렬해 출력하세요. 비교 함수는 직접 만듭니다.

**입력 예**

```text
6
5 -2 9 0 9 3
```

**출력 예**

```text
9 9 5 3 0 -2 
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <stdlib.h>

int compare_desc(const void *a, const void *b)
{
    int x = *(const int *)a;
    int y = *(const int *)b;

    if (x > y)
    {
        return -1;
    }
    if (x < y)
    {
        return 1;
    }
    return 0;
}

int main(void)
{
    int a[100];
    int n, i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }

    qsort(a, n, sizeof(a[0]), compare_desc);

    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

큰 값이 앞에 와야 하므로 `x > y`일 때 음수를 돌려줍니다.

</details>

#### 22. 명령 인수의 최댓값

명령 인수로 받은 정수들 중 가장 큰 값을 출력하세요. 문자열을 정수로 바꾸는 `to_int` 함수는 19-19의 것을 씁니다. 인수가 하나도 없으면 `정수를 하나 이상 적으세요.`를 출력하고 1을 돌려주며 끝냅니다.

**명령 인수 예**

```text
7 -2 15 3
```

**출력 예**

```text
최댓값: 15
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int to_int(const char *s)
{
    int i = 0;
    int sign = 1;
    int result = 0;

    if (s[0] == '-')
    {
        sign = -1;
        i = 1;
    }
    while (s[i] != '\0')
    {
        result = result * 10 + (s[i] - '0');
        i++;
    }
    return sign * result;
}

int main(int argc, char *argv[])
{
    int i, value, max;

    if (argc < 2)
    {
        printf("정수를 하나 이상 적으세요.\n");
        return 1;
    }

    max = to_int(argv[1]);
    for (i = 2; i < argc; i++)
    {
        value = to_int(argv[i]);
        if (value > max)
        {
            max = value;
        }
    }
    printf("최댓값: %d\n", max);
    return 0;
}
```

첫 번째 인수로 `max`를 시작하고, 두 번째 인수 `argv[2]`부터 비교합니다. 인수가 모두 음수여도 올바른 최댓값이 나옵니다.

</details>

### 어려움

#### 23. 스킬 메뉴로 몬스터 잡기

몬스터의 HP는 100에서 시작합니다. 스킬 함수 세 개를 만드세요. 모두 몬스터 HP의 주소 `int *hp`를 받아 HP를 바꾸고 메시지를 출력합니다.

| 번호 | 함수 | 하는 일 | 메시지 |
|---|---|---|---|
| 1 | `slash` | HP를 20 줄임 | `베기! 20 피해` |
| 2 | `fire` | HP를 35 줄임 | `화염! 35 피해` |
| 3 | `halve` | HP를 2로 나눈 몫으로 만듦 | `반감! HP 절반` |

`main`에서 세 함수를 함수 포인터 배열에 담고, 몬스터 HP가 0보다 큰 동안 스킬 번호를 입력받아 실행하세요. 1~3이 아니면 `없는 스킬입니다.`를 출력합니다. 매번 스킬 처리 뒤에 `몬스터 HP: 값`을 출력하는데, HP가 0보다 작아졌으면 0으로 바꾼 뒤 출력합니다. HP가 0이 되어 반복이 끝나면 `몬스터를 쓰러뜨렸습니다!`를 출력합니다.

**입력 예**

```text
1 3 2 4 2
```

**출력 예**

```text
베기! 20 피해
몬스터 HP: 80
반감! HP 절반
몬스터 HP: 40
화염! 35 피해
몬스터 HP: 5
없는 스킬입니다.
몬스터 HP: 5
화염! 35 피해
몬스터 HP: 0
몬스터를 쓰러뜨렸습니다!
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void slash(int *hp)
{
    *hp = *hp - 20;
    printf("베기! 20 피해\n");
}

void fire(int *hp)
{
    *hp = *hp - 35;
    printf("화염! 35 피해\n");
}

void halve(int *hp)
{
    *hp = *hp / 2;
    printf("반감! HP 절반\n");
}

int main(void)
{
    void (*skills[3])(int *) = {slash, fire, halve};
    int monster_hp = 100;
    int choice;

    while (monster_hp > 0)
    {
        scanf("%d", &choice);

        if (choice >= 1 && choice <= 3)
        {
            skills[choice - 1](&monster_hp);
        }
        else
        {
            printf("없는 스킬입니다.\n");
        }

        if (monster_hp < 0)
        {
            monster_hp = 0;
        }
        printf("몬스터 HP: %d\n", monster_hp);
    }

    printf("몬스터를 쓰러뜨렸습니다!\n");
    return 0;
}
```

스킬 함수는 `int *` 하나를 받고 반환값이 없으므로 `void (*f)(int *)` 모양이고, 세 칸짜리 배열은 `void (*skills[3])(int *)`입니다. 스킬이 HP를 바꿔야 하므로 `&monster_hp`로 주소를 넘깁니다.

| 입력 | 실행된 함수 | HP 변화 |
|---|---|---|
| 1 | `slash` | 100 → 80 |
| 3 | `halve` | 80 → 40 |
| 2 | `fire` | 40 → 5 |
| 4 | 없음 | 5 → 5 |
| 2 | `fire` | 5 → -30 → 0 |

</details>

#### 24. 명령 인수 단어 정렬

명령 인수로 받은 단어들을 `qsort`로 사전 순(아스키 코드 순)으로 정렬해 한 줄에 출력하세요. 인수가 없으면 `단어를 하나 이상 적으세요.`를 출력하고 1을 돌려주며 끝냅니다. `argv[1]`부터 `argv[argc - 1]`까지의 포인터들을 정렬하면 됩니다. 두 문자열을 비교할 때는 앞에서부터 같은 동안 넘어가다가, 처음 다른 글자(또는 `'\0'`)의 코드 차이를 돌려주세요.

**명령 인수 예**

```text
pear apple banana app
```

**출력 예**

```text
app apple banana pear 
```

<details><summary>정답</summary>

```c
#include <stdio.h>
#include <stdlib.h>

int compare_word(const void *a, const void *b)
{
    char *x = *(char **)a;
    char *y = *(char **)b;
    int i = 0;

    while (x[i] != '\0' && x[i] == y[i])
    {
        i++;
    }
    return x[i] - y[i];
}

int main(int argc, char *argv[])
{
    int i;

    if (argc < 2)
    {
        printf("단어를 하나 이상 적으세요.\n");
        return 1;
    }

    qsort(argv + 1, argc - 1, sizeof(argv[0]), compare_word);

    for (i = 1; i < argc; i++)
    {
        printf("%s ", argv[i]);
    }
    printf("\n");
    return 0;
}
```

- 정렬할 칸은 `argv`의 칸들이고, 한 칸은 `char *`입니다. 그래서 한 칸의 크기는 `sizeof(argv[0])`, 곧 8바이트입니다. 프로그램 이름은 정렬하지 않도록 시작 주소를 `argv + 1`, 칸 수를 `argc - 1`로 넘깁니다.
- `qsort`가 비교 함수에 넘기는 것은 **칸의 주소**입니다. 칸에 `char *`가 들어 있으므로 칸의 주소는 `char **`입니다. `*(char **)a`로 칸 안의 `char *`, 곧 단어의 첫 글자 주소를 꺼냅니다.
- `app`과 `apple`은 3글자까지 같고, 4번째에서 `'\0'`(0)과 `'l'`(108)을 비교해 음수가 나오므로 짧은 `app`이 앞에 옵니다.
- 문자열을 옮기지 않고 포인터만 맞바꿔 정렬하므로, 단어 글자들은 메모리에서 제자리에 있습니다.

</details>

#### 25. 이어서 계산하는 명령 인수 계산기

명령 인수로 `3 + 4 x 2 - 5`처럼 수와 연산자가 번갈아 오는 식을 받아, **왼쪽부터 차례로** 계산하세요(곱셈을 먼저 하지 않습니다). 연산자는 `+`, `-`, `x`, `/`이고, 계산은 함수 포인터 배열로 합니다. 한 번 계산할 때마다 그 단계를 출력하고, 마지막에 `결과: 값`을 출력하세요.

- 인수가 없거나 개수가 맞지 않으면(수로 시작해서 수로 끝나지 않으면) `사용법: 수 연산자 수 연산자 수 ...`를 출력하고 1을 돌려주며 끝냅니다.
- 모르는 연산자가 나오면 `모르는 연산자: 연산자`, 0으로 나누려 하면 `0으로 나눌 수 없습니다.`를 출력하고 1을 돌려주며 끝냅니다.

**명령 인수 예**

```text
3 + 4 x 2 - 5
```

**출력 예**

```text
3 + 4 = 7
7 x 2 = 14
14 - 5 = 9
결과: 9
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int sub(int a, int b)
{
    return a - b;
}

int mul(int a, int b)
{
    return a * b;
}

int divide(int a, int b)
{
    return a / b;
}

int to_int(const char *s)
{
    int i = 0;
    int sign = 1;
    int result = 0;

    if (s[0] == '-')
    {
        sign = -1;
        i = 1;
    }
    while (s[i] != '\0')
    {
        result = result * 10 + (s[i] - '0');
        i++;
    }
    return sign * result;
}

int find_op(char c, char symbols[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (symbols[i] == c)
        {
            return i;
        }
    }
    return -1;
}

int main(int argc, char *argv[])
{
    int (*ops[4])(int, int) = {add, sub, mul, divide};
    char symbols[4] = {'+', '-', 'x', '/'};
    int result, b, next, i, index;

    if (argc < 2 || argc % 2 != 0)
    {
        printf("사용법: 수 연산자 수 연산자 수 ...\n");
        return 1;
    }

    result = to_int(argv[1]);
    for (i = 2; i + 1 < argc; i = i + 2)
    {
        index = find_op(argv[i][0], symbols, 4);
        if (index == -1)
        {
            printf("모르는 연산자: %s\n", argv[i]);
            return 1;
        }

        b = to_int(argv[i + 1]);
        if (symbols[index] == '/' && b == 0)
        {
            printf("0으로 나눌 수 없습니다.\n");
            return 1;
        }

        next = ops[index](result, b);
        printf("%d %c %d = %d\n", result, symbols[index], b, next);
        result = next;
    }

    printf("결과: %d\n", result);
    return 0;
}
```

- 식은 "수 (연산자 수) (연산자 수) ..." 모양이므로 인수 개수는 1, 3, 5, ...처럼 홀수이고, 프로그램 이름을 더한 `argc`는 짝수입니다. 그래서 `argc % 2 != 0`이면 모양이 틀린 것입니다.
- `argv[1]`로 `result`를 시작하고, `i`를 2씩 늘리며 `argv[i]`(연산자)와 `argv[i + 1]`(수)을 한 쌍씩 처리합니다. 계산한 값을 `next`에 담아 단계를 출력한 뒤 `result`에 넣습니다.

| `i` | 연산자 `argv[i]` | 수 `argv[i + 1]` | 계산 | `result` |
|---|---|---|---|---|
| 시작 | | | `argv[1]` = 3 | 3 |
| 2 | `+` | 4 | 3 + 4 | 7 |
| 4 | `x` | 2 | 7 × 2 | 14 |
| 6 | `-` | 5 | 14 - 5 | 9 |
| 8 | | | `8 + 1 < 8` 거짓, 반복 끝 | 9 |

</details>

---

[<< 이전 문서](./18-array-pointer-relationship.md) / [다음 문서 >>](./20-character-string-functions.md)

[상위 문서로 돌아가기](./README.md)
