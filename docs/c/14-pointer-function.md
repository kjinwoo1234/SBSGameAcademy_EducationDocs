# Chapter 14 포인터와 함수

## 학습 목표

- 값에 의한 전달로는 함수가 호출한 쪽의 변수를 바꿀 수 없는 이유를 주소로 설명하고, 변수의 주소를 넘겨 원래 변수를 바꾸는 함수를 만든다.
- 포인터 매개변수로 두 변수의 값을 바꾸는 `swap` 함수를 만들고, 실행 과정을 단계별로 설명한다.
- `return`으로는 값을 하나만 돌려줄 수 있다는 한계를 포인터 매개변수로 넘어, 결과 여러 개를 한 번에 돌려받는다.
- 배열을 함수에 넘기면 첫 칸의 주소가 전달된다는 점을 확인하고, 배열의 길이를 함께 넘기는 함수를 만든다.
- 함수 안에서 배열의 칸과 문자열의 글자를 바꾸고, 문자열은 `'\0'`까지 돌아 길이 없이 처리한다.
- 읽기만 하는 포인터 매개변수에 `const`를 붙여 실수로 값을 바꾸는 코드를 빌드 단계에서 막는다.
- 배열 칸의 주소를 돌려주는 함수를 만들고, 지역 변수의 주소를 돌려주면 안 되는 이유를 스택 그림으로 설명한다.

## 본문

### 14-1 값에 의한 전달 다시 보기

함수에 인자를 넘기면 인자의 값이 복사되어 매개변수에 들어갑니다. 이것이 Chapter 10의 **값에 의한 전달**입니다. 매개변수는 복사본이라서, 함수 안에서 매개변수를 바꿔도 호출한 쪽의 변수는 그대로입니다.

이제 주소를 출력할 수 있으므로, 두 변수가 정말 다른 칸인지 `%p`로 확인합니다.

```c
#include <stdio.h>

void add_ten(int n)
{
    n = n + 10;
    printf("add_ten: n의 주소 %p, 값 %d\n", &n, n);
}

int main(void)
{
    int score = 50;

    printf("main   : score의 주소 %p, 값 %d\n", &score, score);
    add_ten(score);
    printf("main   : score의 주소 %p, 값 %d\n", &score, score);
    return 0;
}
```

**실행 결과** (주소는 실행할 때마다 다릅니다)

```text
main   : score의 주소 000000A1C35FF9F4, 값 50
add_ten: n의 주소 000000A1C35FF9D0, 값 60
main   : score의 주소 000000A1C35FF9F4, 값 50
```

`score`의 주소와 `n`의 주소가 다릅니다. `add_ten(score)`는 `score` 칸 안의 값 50을 꺼내 `n`이라는 새 칸에 복사할 뿐입니다. `n`을 60으로 바꿔도 `score` 칸에는 손이 닿지 않습니다.

```text
    main                              add_ten
    주소 ...9F4                       주소 ...9D0
    +-------+----+    값 50 복사      +---+----+
    | score | 50 | -----------------> | n | 60 |  <- n만 바뀜
    +-------+----+                    +---+----+
```

`add_ten`이 `score`를 바꾸려면 `score` 칸이 어디 있는지, 곧 `score`의 **주소**를 알아야 합니다. Chapter 06에서 `scanf("%d", &age);`에 `&age`를 넘긴 것과 같은 이유입니다. 값만 받은 함수는 그 값이 어느 칸에서 왔는지 모르므로 그 칸에 새 값을 써 넣을 수 없습니다.

### 14-2 주소를 넘겨서 원래 변수 바꾸기

함수가 주소를 받으려면 매개변수를 **포인터 변수**로 만듭니다. Chapter 12에서 `int *p`는 `int` 칸의 주소를 담는 변수이고, `*p`는 "`p`가 가리키는 칸"이라고 배웠습니다. 매개변수에도 똑같이 씁니다.

```c
#include <stdio.h>

void add_ten(int *p)
{
    *p = *p + 10;
}

int main(void)
{
    int score = 50;

    add_ten(&score);
    printf("score = %d\n", score);
    return 0;
}
```

**실행 결과**

```text
score = 60
```

이번에는 `main`의 `score`가 60이 되었습니다. 코드에서 바뀐 곳은 매개변수, 호출, 함수 안의 계산 세 군데입니다.

| 바뀐 곳 | 값에 의한 전달 | 주소를 넘기는 방식 |
|---|---|---|
| 매개변수 | `int n` | `int *p` |
| 호출 | `add_ten(score)` | `add_ten(&score)` |
| 함수 안 | `n = n + 10;` | `*p = *p + 10;` |
| 넘어가는 것 | `score`의 값 50 | `score`의 주소 |
| `score`가 바뀌는가 | 바뀌지 않음 | 바뀜 |

실행 과정을 메모리 그림으로 따라가면 다음과 같습니다. 그림의 주소는 이해하기 쉽게 작은 번호로 적었습니다.

```text
[1] add_ten(&score) 호출: score의 주소 0x1000이 p에 복사됩니다.

    main                          add_ten
    주소 0x1000
    +-------+----+                +---+--------+
    | score | 50 |                | p | 0x1000 |
    +-------+----+                +---+--------+
        ^                               |
        +------- p가 가리키는 칸 -------+

[2] *p = *p + 10 실행: *p는 0x1000번지 칸, 곧 score 칸입니다.
    오른쪽 *p로 50을 읽고, 10을 더한 60을 왼쪽 *p 칸에 씁니다.

    +-------+----+                +---+--------+
    | score | 60 |                | p | 0x1000 |
    +-------+----+                +---+--------+

[3] add_ten이 끝나면 p의 칸은 사라지지만, score에 쓴 60은 남습니다.

    +-------+----+
    | score | 60 |
    +-------+----+
```

여기서도 복사는 일어납니다. 복사되는 것이 값 50이 아니라 주소 0x1000일 뿐입니다. `p`는 주소의 복사본이지만, 같은 주소를 담고 있으므로 `main`의 `score` 칸을 그대로 가리킵니다. 친구에게 사물함 번호를 적은 쪽지를 건네면, 쪽지는 복사본이어도 그 번호로 찾아간 사물함은 내 사물함인 것과 같습니다. 이렇게 변수의 주소를 넘겨서 함수가 원래 변수를 읽고 쓰게 하는 방법을 **주소에 의한 전달**이라고 합니다.

주소를 담은 포인터 변수를 그대로 넘겨도 됩니다. 포인터 변수 안에 든 값이 곧 주소이기 때문입니다.

```c
#include <stdio.h>

void add_ten(int *p)
{
    *p = *p + 10;
}

int main(void)
{
    int score = 50;
    int *ptr = &score;

    add_ten(ptr);
    add_ten(&score);
    printf("score = %d\n", score);
    return 0;
}
```

**실행 결과**

```text
score = 70
```

`add_ten(ptr)`과 `add_ten(&score)`는 같은 주소를 넘기므로 같은 칸에 10씩 두 번 더해져 70이 됩니다. `ptr` 앞에 `&`를 붙이지 않는 것에 주의합니다. `&ptr`은 `score`의 주소가 아니라 포인터 변수 `ptr` 자신이 있는 칸의 주소입니다.

`&`를 빠뜨리고 `add_ten(score);`라고 쓰면, Visual Studio는 이 줄에 경고 C4047을 보여 줍니다. "`int *`가 필요한 자리에 `int`가 왔다"는 뜻입니다. 무시하고 실행하면 `score`의 값 50을 주소로 여기고 50번지라는 엉뚱한 곳에 쓰려다가 프로그램이 비정상 종료됩니다. 포인터 매개변수에 넘기는 인자에는 `&변수`나 주소를 담은 포인터 변수를 넣어야 합니다.

### 14-3 포인터 매개변수와 증감 연산자

포인터 매개변수가 가리키는 값을 1 늘릴 때는 `*p = *p + 1;`, `*p += 1;`, `(*p)++;`를 쓸 수 있습니다. 세 문장은 결과가 같습니다. 그런데 `(*p)++`에서 괄호를 빼면 결과가 달라집니다.

```c
#include <stdio.h>

void count_up_wrong(int *count)
{
    *count++;
}

void count_up(int *count)
{
    (*count)++;
}

int main(void)
{
    int hits = 0;

    count_up_wrong(&hits);
    count_up_wrong(&hits);
    printf("괄호 없이 두 번: %d\n", hits);

    count_up(&hits);
    count_up(&hits);
    printf("괄호 넣고 두 번: %d\n", hits);
    return 0;
}
```

**실행 결과**

```text
괄호 없이 두 번: 0
괄호 넣고 두 번: 2
```

괄호가 없는 `*count++`는 `hits`를 바꾸지 못했습니다. 원인은 연산자 우선순위입니다. 뒤에 붙는 `++`가 앞에 붙는 `*`보다 먼저 묶이기 때문에, `*count++`는 `*(count++)`로 해석됩니다.

| 코드 | 해석 | 1 늘어나는 것 |
|---|---|---|
| `*count++` | `*(count++)` | 포인터 `count` 자신. 다음 `int` 칸으로 옮겨 가고, 가리키던 값은 읽기만 하고 버림 |
| `(*count)++` | `count`가 가리키는 칸의 값에 `++` | `hits`의 값 |

`*count++`에서 바뀐 것은 `count_up_wrong` 안의 지역 변수 `count`(주소의 복사본)뿐이고, 그마저 함수가 끝나면 사라집니다. 가리키는 값을 늘리거나 줄일 때는 `(*count)++`, `(*count)--`처럼 괄호로 묶습니다.

### 14-4 두 변수의 값 바꾸기: swap

두 변수의 값을 서로 바꾸는 일은 정렬, 뒤집기 같은 곳에서 자주 씁니다. Chapter 09에서는 `temp` 변수를 하나 더 써서 `main` 안에서 두 값을 바꿨습니다. 이 일을 함수로 만들어 봅니다. 먼저 값에 의한 전달로 만들면 다음과 같습니다.

```c
#include <stdio.h>

void swap_wrong(int a, int b)
{
    int temp = a;
    a = b;
    b = temp;
    printf("swap_wrong 안: a = %d, b = %d\n", a, b);
}

int main(void)
{
    int x = 3;
    int y = 7;

    swap_wrong(x, y);
    printf("main: x = %d, y = %d\n", x, y);
    return 0;
}
```

**실행 결과**

```text
swap_wrong 안: a = 7, b = 3
main: x = 3, y = 7
```

함수 안의 복사본 `a`, `b`는 바뀌었지만 `main`의 `x`, `y`는 그대로입니다. 바꾸고 싶은 것은 `main`의 두 칸이므로, 두 칸의 주소를 넘겨야 합니다.

```c
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

int main(void)
{
    int x = 3;
    int y = 7;

    swap(&x, &y);
    printf("x = %d, y = %d\n", x, y);
    return 0;
}
```

**실행 결과**

```text
x = 7, y = 3
```

`a`는 `x`를, `b`는 `y`를 가리킵니다. 그래서 `*a`는 `x` 칸, `*b`는 `y` 칸입니다. 세 줄이 실행될 때 각 칸의 값은 다음과 같이 바뀝니다.

| 실행한 줄 | `temp` | `*a` (`x` 칸) | `*b` (`y` 칸) |
|---|---|---|---|
| 호출 직후 | 없음 | 3 | 7 |
| `int temp = *a;` | 3 | 3 | 7 |
| `*a = *b;` | 3 | 7 | 7 |
| `*b = temp;` | 3 | 7 | 3 |

```text
    main                         swap
    +---+---+                    +------+-----+
    | x | 7 | <----------------- | a    | &x  |
    +---+---+                    +------+-----+
    | y | 3 | <----------------- | b    | &y  |
    +---+---+                    +------+-----+
                                 | temp |  3  |
                                 +------+-----+
```

`temp`는 `swap` 안의 보통 지역 변수입니다. `x`의 원래 값 3을 잠시 보관해 두지 않으면, `*a = *b;`에서 `x`가 7이 되는 순간 3이 사라집니다. `temp` 없이 `*a = *b; *b = *a;`로 쓰면 두 칸 모두 7이 됩니다.

### 14-5 결과 여러 개를 돌려받기

`return`은 값을 **하나만** 돌려줍니다. 17을 5로 나눈 몫과 나머지처럼 결과가 두 개인 계산은 `return` 하나로 돌려받을 수 없습니다. 이럴 때는 결과를 넣을 변수의 주소를 함수에 넘기고, 함수가 그 주소에 결과를 써 넣게 합니다.

```c
#include <stdio.h>

void div_mod(int a, int b, int *q, int *r)
{
    *q = a / b;
    *r = a % b;
}

int main(void)
{
    int quot;
    int rem;

    div_mod(17, 5, &quot, &rem);
    printf("17 / 5 = 몫 %d, 나머지 %d\n", quot, rem);
    return 0;
}
```

**실행 결과**

```text
17 / 5 = 몫 3, 나머지 2
```

`div_mod`는 `void` 함수라서 아무것도 `return`하지 않습니다. 대신 `main`의 `quot`, `rem` 칸에 결과를 직접 써 줍니다.

```text
    main                         div_mod(17, 5, &quot, &rem)
    +------+---+                 +---+-------+
    | quot | 3 | <-- *q = 17 / 5 | q | &quot |
    +------+---+                 +---+-------+
    | rem  | 2 | <-- *r = 17 % 5 | r | &rem  |
    +------+---+                 +---+-------+
```

매개변수 `a`, `b`는 계산에 쓸 값을 받는 자리이고, `q`, `r`은 결과를 내보내는 자리입니다. 이렇게 결과를 담을 주소를 받는 매개변수를 **출력 매개변수**라고 합니다. `quot`, `rem`을 초기화하지 않았지만 문제가 없습니다. 값을 읽기 전에 `div_mod`가 먼저 써 넣기 때문입니다. `scanf`도 같은 모양의 함수입니다. 입력받은 값을 돌려주는 대신, 넘겨받은 주소에 써 넣습니다.

출력 매개변수와 `return`을 함께 쓰는 모양도 자주 씁니다. 결과 값은 출력 매개변수로 내보내고, `return`으로는 계산에 성공했는지를 1과 0으로 알려 줍니다. 0으로 나누는 계산은 할 수 없으므로, 나누는 수가 0이면 실패를 알리는 함수를 만들어 봅니다.

```c
#include <stdio.h>

int safe_divide(int a, int b, int *result)
{
    if (b == 0)
    {
        return 0;
    }
    *result = a / b;
    return 1;
}

int main(void)
{
    int value = 0;

    if (safe_divide(20, 4, &value))
    {
        printf("20 / 4 = %d\n", value);
    }
    else
    {
        printf("20 / 4: 0으로 나눌 수 없습니다\n");
    }

    if (safe_divide(20, 0, &value))
    {
        printf("20 / 0 = %d\n", value);
    }
    else
    {
        printf("20 / 0: 0으로 나눌 수 없습니다\n");
    }
    return 0;
}
```

**실행 결과**

```text
20 / 4 = 5
20 / 0: 0으로 나눌 수 없습니다
```

| 호출 | `b == 0` | `*result` | 반환값 | `main`이 실행하는 쪽 |
|---|---|---|---|---|
| `safe_divide(20, 4, &value)` | 거짓 | `value`에 5를 씀 | 1 | `if` 쪽: 5 출력 |
| `safe_divide(20, 0, &value)` | 참 | 쓰지 않음 | 0 | `else` 쪽: 안내 출력 |

두 번째 호출에서는 `return 0;`으로 함수가 바로 끝나므로 `*result = a / b;`가 실행되지 않습니다. 0으로 나누는 계산을 하지 않고, 실패했다는 사실만 `main`에 알려 줍니다.

### 14-6 배열을 함수에 넘기기

배열을 함수에 넘길 때는 매개변수를 `int arr[]`처럼 대괄호를 붙여 적고, 호출할 때는 배열 이름만 씁니다. 배열의 칸 개수는 따로 `int n`으로 함께 넘깁니다.

```c
#include <stdio.h>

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
    int a[5] = { 10, 20, 30, 40, 50 };
    int b[3] = { 7, 8, 9 };

    print_array(a, 5);
    print_array(b, 3);
    return 0;
}
```

**실행 결과**

```text
10 20 30 40 50
7 8 9
```

함수 하나로 크기가 다른 두 배열을 출력했습니다. 첫 호출에서는 `arr`이 `a`를, 두 번째 호출에서는 `b`를 가리킵니다.

호출할 때 넘어가는 것은 무엇일까요? Chapter 13에서 배운 대로 **배열 이름은 배열 첫 칸의 주소**입니다. 그래서 `print_array(a, 5)`는 배열 5칸을 통째로 복사하는 것이 아니라, `a[0]`의 주소 하나를 넘깁니다. 주소를 출력해서 확인합니다.

```c
#include <stdio.h>

void show_address(int arr[])
{
    printf("함수 안 arr : %p\n", arr);
}

int main(void)
{
    int a[3] = { 1, 2, 3 };

    printf("main의 a    : %p\n", a);
    printf("main의 &a[0]: %p\n", &a[0]);
    show_address(a);
    return 0;
}
```

**실행 결과** (주소는 실행할 때마다 다릅니다)

```text
main의 a    : 0000003D8E2FFAB8
main의 &a[0]: 0000003D8E2FFAB8
함수 안 arr : 0000003D8E2FFAB8
```

세 줄의 주소가 모두 같습니다. 함수 안의 `arr`은 `main`의 `a`가 있는 바로 그 메모리를 가리킵니다.

```text
    main의 배열 a                          show_address
    주소 0x2000  0x2004  0x2008
    +-------+-------+-------+              +-----+--------+
    |   1   |   2   |   3   |              | arr | 0x2000 |
    +-------+-------+-------+              +-----+--------+
     a[0]    a[1]    a[2]                         |
        ^                                         |
        +------------- arr이 가리키는 곳 ---------+
```

### 14-7 배열의 길이를 함께 넘기는 이유

Chapter 09에서는 `sizeof(a) / sizeof(a[0])`로 배열의 칸 개수를 구했습니다. 함수 안에서 이 식을 쓰면 어떻게 될까요?

```c
#include <stdio.h>

void show_size(int arr[])
{
    printf("함수 안: sizeof(arr) = %zu\n", sizeof(arr));
    printf("함수 안: 칸 개수 계산 = %zu\n", sizeof(arr) / sizeof(arr[0]));
}

int main(void)
{
    int a[5] = { 10, 20, 30, 40, 50 };

    printf("main: sizeof(a) = %zu\n", sizeof(a));
    printf("main: 칸 개수 계산 = %zu\n", sizeof(a) / sizeof(a[0]));
    show_size(a);
    return 0;
}
```

**실행 결과**

```text
main: sizeof(a) = 20
main: 칸 개수 계산 = 5
함수 안: sizeof(arr) = 8
함수 안: 칸 개수 계산 = 2
```

`main`에서는 칸 개수가 5로 맞게 나오지만, 함수 안에서는 2라는 엉뚱한 값이 나옵니다.

| 위치 | 이름 | 실제 정체 | `sizeof` | `sizeof(...[0])` | 나눈 결과 |
|---|---|---|---|---|---|
| `main` | `a` | `int` 5칸짜리 배열 | 20 | 4 | 5 |
| 함수 안 | `arr` | 주소를 담은 포인터 변수 | 8 | 4 | 2 |

매개변수 `int arr[]`는 대괄호로 적었지만 실제로는 **포인터 변수**입니다. 넘어온 것이 주소 하나뿐이기 때문입니다. Chapter 12에서 본 것처럼 64비트 프로그램의 포인터는 8바이트이므로 `sizeof(arr)`은 8입니다. 함수는 주소만 받았을 뿐, 그 주소에서부터 칸이 몇 개 이어지는지는 알 길이 없습니다.

그래서 배열을 받는 함수는 **칸 개수를 매개변수로 함께 받습니다**. 칸 개수는 배열을 선언한 `main`에서 `sizeof`로 구해 넘깁니다.

```c
#include <stdio.h>

int sum_array(int arr[], int n)
{
    int sum = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return sum;
}

int main(void)
{
    int scores[] = { 80, 95, 70, 88 };
    int n = (int)(sizeof(scores) / sizeof(scores[0]));

    printf("칸 개수: %d\n", n);
    printf("합계: %d\n", sum_array(scores, n));
    return 0;
}
```

**실행 결과**

```text
칸 개수: 4
합계: 333
```

`scores`가 선언된 `main`에서는 `sizeof(scores)`가 16이므로 칸 개수 4가 맞게 나옵니다. 이 값을 `n`으로 넘기면 `sum_array`는 `arr[0]`부터 `arr[3]`까지 정확히 네 칸만 더합니다. 80 + 95 + 70 + 88 = 333입니다. 배열에 값을 더 넣어도 `main`의 `sizeof` 식이 칸 개수를 다시 구하므로 함수는 고칠 필요가 없습니다.

### 14-8 매개변수 `int arr[]`와 `int *arr`

매개변수 `int arr[]`가 사실 포인터 변수라면, 처음부터 `int *arr`로 적어도 될까요? 됩니다. 매개변수 자리에서는 두 표기가 완전히 같은 뜻입니다. 또 Chapter 13에서 배운 대로 `arr[i]`와 `*(arr + i)`도 같은 칸입니다.

```c
#include <stdio.h>

int sum_a(int arr[], int n)
{
    int sum = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return sum;
}

int sum_b(int *arr, int n)
{
    int sum = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        sum += *(arr + i);
    }
    return sum;
}

int main(void)
{
    int nums[6] = { 1, 2, 3, 4, 5, 6 };

    printf("sum_a(nums, 6) = %d\n", sum_a(nums, 6));
    printf("sum_b(nums, 6) = %d\n", sum_b(nums, 6));
    printf("sum_b(nums + 2, 3) = %d\n", sum_b(nums + 2, 3));
    printf("sum_a(&nums[2], 3) = %d\n", sum_a(&nums[2], 3));
    return 0;
}
```

**실행 결과**

```text
sum_a(nums, 6) = 21
sum_b(nums, 6) = 21
sum_b(nums + 2, 3) = 12
sum_a(&nums[2], 3) = 12
```

첫 두 줄은 표기만 다른 두 함수가 같은 결과 21을 냅니다. 둘 중 어느 쪽을 써도 되지만, "배열을 받는다"는 뜻이 잘 드러나도록 배열을 받을 때는 `int arr[]`, 변수 하나의 주소를 받을 때는 `int *p`로 적는 경우가 많습니다.

뒤의 두 줄은 함수가 주소를 받는다는 성질을 이용합니다. `nums + 2`는 `nums[2]`의 주소이고, `&nums[2]`와 같습니다. 함수는 이 주소를 배열의 시작으로 여기므로, 함수 안의 `arr[0]`은 `nums[2]`입니다.

```text
    nums     [0]  [1]  [2]  [3]  [4]  [5]
            +----+----+----+----+----+----+
            |  1 |  2 |  3 |  4 |  5 |  6 |
            +----+----+----+----+----+----+
                       ^
                       nums + 2
    함수 안           arr[0] arr[1] arr[2]   -> 3 + 4 + 5 = 12
```

배열의 일부만 함수에 맡기고 싶을 때 시작 주소와 칸 개수만 바꿔서 넘기면 됩니다.

### 14-9 함수 안에서 배열 바꾸기

함수는 배열의 복사본이 아니라 원래 배열의 주소를 받습니다. 따라서 함수 안에서 `arr[i]`에 값을 넣으면 호출한 쪽의 배열이 바뀝니다. `int` 하나를 넘겼을 때 원래 변수가 그대로였던 것과 다른 점입니다.

```c
#include <stdio.h>

void print_array(int arr[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

void double_all(int arr[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        arr[i] = arr[i] * 2;
    }
}

int main(void)
{
    int a[4] = { 1, 2, 3, 4 };

    printf("전: ");
    print_array(a, 4);
    double_all(a, 4);
    printf("후: ");
    print_array(a, 4);
    return 0;
}
```

**실행 결과**

```text
전: 1 2 3 4
후: 2 4 6 8
```

`double_all`은 아무것도 돌려주지 않는데도 `main`의 `a`가 바뀌었습니다. `arr[i]`가 `a[i]` 칸 그 자체이기 때문입니다.

| 넘긴 것 | 함수가 받는 것 | 함수 안에서 바꾸면 |
|---|---|---|
| `int` 변수 `score` | 값의 복사본 | `score`는 그대로 |
| `&score` | `score`의 주소 | `score`가 바뀜 |
| 배열 `a` | `a[0]`의 주소 | `a`의 칸이 바뀜 |

이 성질을 이용하면 배열에 값을 입력받는 일도 함수로 만들 수 있습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void read_array(int arr[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        scanf("%d", &arr[i]);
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
    int scores[5];

    read_array(scores, 5);
    printf("입력한 점수: ");
    print_array(scores, 5);
    return 0;
}
```

**입력**

```text
90 75 60 88 100
```

**출력**

```text
입력한 점수: 90 75 60 88 100
```

`read_array` 안의 `scanf("%d", &arr[i]);`는 `arr[i]` 칸, 곧 `main`의 `scores[i]` 칸의 주소에 입력값을 씁니다. `&arr[i]`는 Chapter 13의 포인터 연산으로 `arr + i`라고 써도 같은 주소입니다.

배열의 칸도 변수 하나와 마찬가지로 주소를 가지므로, `swap`에 배열 칸의 주소를 넘겨 두 칸을 바꿀 수 있습니다.

```c
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

int main(void)
{
    int a[5] = { 1, 2, 3, 4, 5 };
    int i;

    swap(&a[0], &a[4]);
    for (i = 0; i < 5; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

**실행 결과**

```text
5 2 3 4 1
```

`&a[0]`과 `&a[4]`를 넘겼으므로 `swap` 안의 `*a`는 `a[0]` 칸, `*b`는 `a[4]` 칸입니다. 첫 칸의 1과 마지막 칸의 5가 바뀌었습니다. 두 칸을 바꾸는 이 한 줄을 반복문 안에서 쓰면 배열 뒤집기나 정렬을 만들 수 있습니다.

### 14-10 배열에서 결과 여러 개 얻기

배열을 받는 함수와 출력 매개변수를 함께 쓰면, 배열을 한 번만 돌면서 결과를 여러 개 얻을 수 있습니다. 아래 함수는 최솟값과 최댓값을 한꺼번에 구합니다.

```c
#include <stdio.h>

void min_max(int arr[], int n, int *min, int *max)
{
    int i;
    *min = arr[0];
    *max = arr[0];
    for (i = 1; i < n; i++)
    {
        if (arr[i] < *min)
        {
            *min = arr[i];
        }
        if (arr[i] > *max)
        {
            *max = arr[i];
        }
    }
}

int main(void)
{
    int a[5] = { 7, 2, 9, 4, 5 };
    int low;
    int high;

    min_max(a, 5, &low, &high);
    printf("최솟값: %d, 최댓값: %d\n", low, high);
    return 0;
}
```

**실행 결과**

```text
최솟값: 2, 최댓값: 9
```

`*min`은 `main`의 `low` 칸, `*max`는 `high` 칸입니다. 반복하는 동안 두 칸의 값이 어떻게 바뀌는지 따라가면 다음과 같습니다.

| `i` | `arr[i]` | 비교 | `*min` (`low`) | `*max` (`high`) |
|---|---|---|---|---|
| 시작 | 7 | `arr[0]`으로 시작 | 7 | 7 |
| 1 | 2 | 2 < 7 | 2 | 7 |
| 2 | 9 | 9 > 7 | 2 | 9 |
| 3 | 4 | 바뀌지 않음 | 2 | 9 |
| 4 | 5 | 바뀌지 않음 | 2 | 9 |

`*min`과 `*max`를 지역 변수처럼 쓰면서 비교하고, 바꿀 때마다 `main`의 칸에 바로 써 넣습니다. 함수가 끝났을 때 `low`에는 2, `high`에는 9가 남아 있습니다.

### 14-11 문자열을 함수에 넘기기

문자열은 `char` 배열이므로 함수에 넘기면 첫 글자의 주소가 전달됩니다. 매개변수는 `char *s`로 적습니다. 정수 배열과 달리 문자열은 칸 개수를 넘기지 않아도 됩니다. 문자열의 끝에는 언제나 `'\0'`이 있어서, 함수가 `'\0'`을 만날 때까지 돌면 되기 때문입니다.

Chapter 13에서 포인터를 한 칸씩 옮기며 문자열을 돌았던 방법으로 길이를 세는 함수를 만듭니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int my_strlen(char *s)
{
    int len = 0;
    while (*s != '\0')
    {
        len++;
        s++;
    }
    return len;
}

int main(void)
{
    char word[20];

    scanf("%s", word);
    printf("%s의 길이: %d\n", word, my_strlen(word));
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

`s`는 처음에 `word[0]`을 가리키고, `s++`를 할 때마다 다음 글자로 옮겨 갑니다.

| `s`가 가리키는 칸 | `*s` | `*s != '\0'` | `len` |
|---|---|---|---|
| `word[0]` | `'a'` | 참 | 1 |
| `word[1]` | `'p'` | 참 | 2 |
| `word[2]` | `'p'` | 참 | 3 |
| `word[3]` | `'l'` | 참 | 4 |
| `word[4]` | `'e'` | 참 | 5 |
| `word[5]` | `'\0'` | 거짓 | 반복 끝, 5를 돌려줌 |

`s++`로 옮겨 가는 것은 `my_strlen` 안의 포인터 변수 `s`(주소의 복사본)입니다. `main`의 `word`는 그대로 첫 글자부터 출력됩니다.

문자열도 배열이므로 함수 안에서 글자를 바꾸면 원래 문자열이 바뀝니다. 아래 함수는 소문자를 모두 대문자로 바꿉니다. 아스키 코드에서 소문자는 대문자보다 32 큽니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void to_upper_str(char *s)
{
    while (*s != '\0')
    {
        if (*s >= 'a' && *s <= 'z')
        {
            *s = *s - 32;
        }
        s++;
    }
}

int main(void)
{
    char word[20];

    scanf("%s", word);
    to_upper_str(word);
    printf("%s\n", word);
    return 0;
}
```

**입력**

```text
game123
```

**출력**

```text
GAME123
```

`*s = *s - 32;`는 `s`가 가리키는 글자 칸에 대문자를 써 넣습니다. `g`, `a`, `m`, `e`는 소문자라서 바뀌고, `1`, `2`, `3`은 `if` 조건이 거짓이라 그대로 남습니다. 함수가 끝난 뒤 `main`의 `word`에는 `GAME123`이 들어 있습니다.

### 14-12 읽기만 하는 매개변수에 `const` 붙이기

배열을 넘기면 함수가 원래 배열을 바꿀 수 있습니다. `double_all`처럼 바꾸려고 만든 함수에는 이 성질이 필요하지만, 합계나 개수 세기처럼 읽기만 하는 함수에서는 실수로 값을 바꾸면 원래 배열이 망가집니다. 아래 함수는 0이 몇 개인지 세려다가 `==`를 `=`로 잘못 적었습니다.

```c
#include <stdio.h>

int count_zero(int arr[], int n)
{
    int count = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        if (arr[i] = 0)
        {
            count++;
        }
    }
    return count;
}

int main(void)
{
    int a[4] = { 3, 0, 5, 0 };
    int i;

    printf("0의 개수: %d\n", count_zero(a, 4));
    printf("배열: ");
    for (i = 0; i < 4; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

**실행 결과**

```text
0의 개수: 0
배열: 0 0 0 0
```

0이 두 개 있는데 0개라고 나왔고, 배열까지 모두 0이 되었습니다. `arr[i] = 0`은 비교가 아니라 대입이라서 `arr[i]` 칸, 곧 `main`의 `a[i]`에 0을 넣습니다. 대입식 전체의 값은 넣은 값 0이므로 `if`는 언제나 거짓이 되어 `count`도 늘지 않습니다. 빌드는 오류 없이 끝나므로 실행해 보기 전에는 알아채기 어렵습니다.

이런 실수를 빌드 단계에서 막는 방법이 매개변수 앞의 **`const`**입니다. Chapter 05에서 `const` 변수는 값을 바꿀 수 없다고 배웠습니다. 포인터 매개변수를 `const int arr[]` 또는 `const int *arr`로 적으면 "이 포인터로 가리키는 값을 읽기만 하고 바꾸지 않는다"는 뜻이 됩니다. 같은 실수를 `const`를 붙인 매개변수로 다시 적어 봅니다.

```c
int count_zero(const int arr[], int n)
{
    int count = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        if (arr[i] = 0)
        {
            count++;
        }
    }
    return count;
}
```

이번에는 빌드가 되지 않습니다. Visual Studio는 `if (arr[i] = 0)` 줄에 오류 C2166을 보여 줍니다. "대입하려는 왼쪽이 `const` 개체다", 곧 바꾸면 안 되는 칸에 값을 넣으려 한다는 뜻입니다. 오류 목록에서 이 줄을 찾아 `==`로 고치면 빌드되고 결과가 바르게 나옵니다.

```c
#include <stdio.h>

int count_zero(const int arr[], int n)
{
    int count = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        if (arr[i] == 0)
        {
            count++;
        }
    }
    return count;
}

int main(void)
{
    int a[4] = { 3, 0, 5, 0 };
    int i;

    printf("0의 개수: %d\n", count_zero(a, 4));
    printf("배열: ");
    for (i = 0; i < 4; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

**실행 결과**

```text
0의 개수: 2
배열: 3 0 5 0
```

`main`의 `a`는 `const` 배열이 아닌 보통 배열이지만, `const` 매개변수에 그대로 넘길 수 있습니다. `const`는 "이 함수 안에서는 바꾸지 않겠다"는 약속일 뿐이고, 함수 밖의 배열에는 아무 제한도 걸지 않습니다.

문자열을 읽기만 하는 함수에는 `const char *`를 씁니다. Chapter 13에서 문자열 리터럴은 바꾸면 안 되는 글자들이라 `const char *`로 가리킨다고 배웠습니다. 매개변수가 `const char *`이면 `char` 배열과 문자열 리터럴을 모두 넘길 수 있습니다.

```c
#include <stdio.h>

int count_char(const char *s, char c)
{
    int count = 0;
    while (*s != '\0')
    {
        if (*s == c)
        {
            count++;
        }
        s++;
    }
    return count;
}

int main(void)
{
    char word[20] = "apple";

    printf("%d\n", count_char(word, 'p'));
    printf("%d\n", count_char("banana", 'a'));
    return 0;
}
```

**실행 결과**

```text
2
3
```

`apple`에는 `p`가 2개, `banana`에는 `a`가 3개 있습니다. 함수 안에서 `s++`는 문제없이 실행됩니다. `const char *s`에서 바꿀 수 없는 것은 `s`가 **가리키는 글자**(`*s`)이고, 포인터 `s` 자신은 다른 칸으로 옮길 수 있기 때문입니다.

| 코드 | `const char *s`일 때 | 이유 |
|---|---|---|
| `s++` | 됨 | 포인터 `s` 자신을 옮김 |
| `*s == c` | 됨 | 가리키는 글자를 읽기만 함 |
| `*s = 'A'` | 오류 C2166 | 가리키는 글자를 바꾸려 함 |

반대 방향은 막힙니다. `const char *msg = "hello";`처럼 `const`가 붙은 포인터를 `to_upper_str(msg);`처럼 `const`가 없는 매개변수에 넘기면 Visual Studio는 경고 C4090을 보여 줍니다. "`const` 여부가 다르다"는 뜻으로, 바꾸면 안 되는 글자들을 바꾸는 함수에 넘기고 있다는 경고입니다.

매개변수에 `const`를 붙일지는 함수가 하는 일로 정합니다.

| 함수가 하는 일 | 매개변수 | 예 |
|---|---|---|
| 배열을 읽기만 함 | `const int arr[]` | 합계, 평균, 최댓값, 개수 세기, 출력 |
| 배열의 칸을 바꿈 | `int arr[]` | 모두 두 배로, 입력받아 채우기, 뒤집기 |
| 문자열을 읽기만 함 | `const char *s` | 길이 세기, 글자 세기 |
| 문자열의 글자를 바꿈 | `char *s` | 대문자로 바꾸기 |

함수의 머리만 보고도 "이 함수에 넘긴 배열은 바뀌지 않는다"는 것을 알 수 있으므로, 읽기만 하는 포인터 매개변수에는 `const`를 붙이는 습관을 들입니다.

### 14-13 포인터를 돌려주는 함수

반환형에 포인터를 적으면 함수가 주소를 돌려줄 수 있습니다. 반환형 `int *`는 "`int` 칸의 주소를 돌려준다"는 뜻입니다. 아래 함수는 배열에서 값을 찾아 **그 칸의 주소**를 돌려주고, 찾지 못하면 Chapter 12의 `NULL`을 돌려줍니다.

```c
#include <stdio.h>

int *find_value(int arr[], int n, int target)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (arr[i] == target)
        {
            return &arr[i];
        }
    }
    return NULL;
}

int main(void)
{
    int items[5] = { 3, 8, 5, 8, 1 };
    int *p;
    int i;

    p = find_value(items, 5, 5);
    if (p != NULL)
    {
        printf("5를 찾음: %d\n", *p);
        *p = 50;
    }

    p = find_value(items, 5, 7);
    if (p == NULL)
    {
        printf("7은 없음\n");
    }

    for (i = 0; i < 5; i++)
    {
        printf("%d ", items[i]);
    }
    printf("\n");
    return 0;
}
```

**실행 결과**

```text
5를 찾음: 5
7은 없음
3 8 50 8 1
```

| 호출 | 결과 | `main`에서 한 일 |
|---|---|---|
| `find_value(items, 5, 5)` | `&items[2]` | `*p`로 5를 읽고, `*p = 50`으로 `items[2]`를 50으로 바꿈 |
| `find_value(items, 5, 7)` | `NULL` | `p == NULL`이라 "7은 없음" 출력 |

인덱스를 돌려주는 대신 주소를 돌려주면, 호출한 쪽은 그 주소로 찾은 칸을 바로 읽고 바꿀 수 있습니다. 같은 값이 두 번 있어도 `return &arr[i];`에서 함수가 끝나므로 처음 찾은 칸의 주소가 돌아옵니다. 돌려받은 포인터가 `NULL`일 수 있으므로 `*p`를 쓰기 전에 반드시 `NULL`인지 확인합니다. `NULL`인 포인터에 `*`를 쓰면 프로그램이 비정상 종료됩니다.

`find_value`가 돌려준 주소는 `main`의 배열 `items` 안의 칸입니다. `items`는 `main`이 끝날 때까지 남아 있으므로, 함수가 끝난 뒤에 이 주소를 써도 안전합니다.

### 14-14 지역 변수의 주소를 돌려주면 안 되는 이유

주소를 돌려주는 함수에는 꼭 지켜야 할 규칙이 하나 있습니다. **함수 안의 지역 변수의 주소를 돌려주면 안 됩니다.**

```c
#include <stdio.h>

int *make_bonus(void)
{
    int bonus = 100;
    return &bonus;
}

int main(void)
{
    int *p = make_bonus();
    printf("%d\n", *p);
    return 0;
}
```

Visual Studio는 `return &bonus;` 줄에 경고 C4172를 보여 줍니다. "지역 변수의 주소를 반환하고 있다"는 뜻입니다. 경고라서 빌드와 실행은 되지만, 출력되는 값은 정해져 있지 않습니다. 100이 나올 수도 있고, 전혀 다른 수가 나올 수도 있으며, 같은 코드라도 빌드 설정이나 그 사이에 호출한 함수에 따라 달라집니다.

이유는 Chapter 10의 스택에 있습니다. 지역 변수의 칸은 함수가 호출될 때 스택에 만들어지고, 함수가 끝나면 치워집니다.

```text
[1] make_bonus 실행 중

    +--------------------------+
    | make_bonus   bonus = 100 |  <- 주소 0x3000
    +--------------------------+
    | main         p = ?       |
    +--------------------------+

[2] return &bonus; 로 0x3000을 돌려주고 make_bonus가 끝남

    +--------------------------+
    | (치워진 자리)            |  <- 0x3000: 더 이상 bonus의 칸이 아님
    +--------------------------+
    | main         p = 0x3000  |  <- 치워진 자리를 가리킴
    +--------------------------+

[3] main이 printf 같은 다른 함수를 호출하면
    그 함수의 칸이 치워진 자리에 새로 만들어지고, 0x3000의 내용이 덮어써짐
```

함수가 끝난 뒤의 `p`는 이미 치워진 자리를 가리킵니다. 그 자리는 다음에 호출되는 함수가 다시 쓰는 곳이라, `*p`로 읽은 값이 100으로 남아 있을지 다른 값으로 덮어써졌을지 알 수 없습니다. 이사 간 집의 옛 주소를 들고 찾아가면 새로 이사 온 사람이 살고 있는 것과 같습니다. 지역 배열도 마찬가지라서, 함수 안에서 만든 `char` 배열의 이름을 돌려주어도 같은 경고 C4172가 나옵니다.

함수에서 만든 값을 밖으로 전하는 올바른 방법은 다음 세 가지입니다.

```c
#include <stdio.h>

int make_bonus_value(void)
{
    int bonus = 100;
    return bonus;
}

void make_bonus_out(int *out)
{
    *out = 100;
}

int *make_bonus_static(void)
{
    static int bonus = 100;
    return &bonus;
}

int main(void)
{
    int a;
    int b;
    int *p;

    a = make_bonus_value();
    make_bonus_out(&b);
    p = make_bonus_static();

    printf("값을 돌려받음: %d\n", a);
    printf("출력 매개변수: %d\n", b);
    printf("static 지역 변수의 주소: %d\n", *p);
    return 0;
}
```

**실행 결과**

```text
값을 돌려받음: 100
출력 매개변수: 100
static 지역 변수의 주소: 100
```

| 방법 | 함수 | 안전한 이유 |
|---|---|---|
| 값 자체를 돌려줌 | `make_bonus_value` | 주소가 아니라 값 100이 복사되어 `a`에 들어감 |
| 호출한 쪽이 칸을 마련하고 주소를 넘김 | `make_bonus_out` | `b`는 `main`의 지역 변수라서 `main`이 끝날 때까지 남아 있음 |
| `static` 지역 변수의 주소를 돌려줌 | `make_bonus_static` | `static` 지역 변수는 함수가 끝나도 프로그램이 끝날 때까지 남아 있음 |

`static` 지역 변수는 하나뿐인 칸이므로, `make_bonus_static`을 여러 번 호출하면 언제나 같은 칸의 주소가 돌아옵니다. 한 호출에서 그 칸을 바꾸면 다른 호출에서 받은 포인터로 읽어도 바뀐 값이 보입니다. 보통은 앞의 두 방법을 씁니다. 함수가 끝난 뒤에도 남아 있는 칸을 필요한 만큼 새로 만들어 돌려주는 방법은 Chapter 25의 동적 할당에서 다룹니다.

### 14-15 함수와 포인터 정리

하고 싶은 일에 따라 매개변수와 반환형의 모양이 정해집니다.

| 하고 싶은 일 | 함수 모양 | 호출 모양 |
|---|---|---|
| 값을 받아 계산만 함 | `int square(int n)` | `square(x)` |
| 호출한 쪽의 변수 하나를 바꿈 | `void add_ten(int *p)` | `add_ten(&x)` |
| 두 변수의 값을 바꿈 | `void swap(int *a, int *b)` | `swap(&x, &y)` |
| 결과 여러 개를 돌려받음 | `void div_mod(int a, int b, int *q, int *r)` | `div_mod(17, 5, &q, &r)` |
| 배열을 읽기만 함 | `int sum_array(const int arr[], int n)` | `sum_array(a, n)` |
| 배열의 칸을 바꿈 | `void double_all(int arr[], int n)` | `double_all(a, n)` |
| 문자열을 읽기만 함 | `int my_strlen(const char *s)` | `my_strlen(word)` |
| 문자열의 글자를 바꿈 | `void to_upper_str(char *s)` | `to_upper_str(word)` |
| 배열 안의 칸을 찾아 줌 | `int *find_value(int arr[], int n, int target)` | `p = find_value(a, n, 5)` 후 `NULL` 확인 |

지킬 점을 함께 모으면 다음과 같습니다.

- 포인터 매개변수에는 `&변수`, 배열 이름, 주소를 담은 포인터 변수를 넘깁니다. 값을 넘기면 경고 C4047이 나옵니다.
- 가리키는 값을 늘리고 줄일 때는 `(*p)++`처럼 괄호를 씁니다.
- 배열을 받는 함수 안에서는 `sizeof`로 칸 개수를 구할 수 없으므로 칸 개수를 매개변수로 함께 받습니다. 문자열은 `'\0'`까지 돕니다.
- 읽기만 하는 포인터 매개변수에는 `const`를 붙입니다.
- 포인터를 돌려받으면 쓰기 전에 `NULL`인지 확인합니다.
- 지역 변수의 주소는 돌려주지 않습니다.

## 연습문제

모든 문제는 함수를 직접 만들어 `main`에서 호출하는 방식으로 풉니다. 입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다. `scanf`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다.

### 쉬움

#### 1. 두 배로 만들기

정수 하나를 가리키는 포인터를 받아, 그 값을 두 배로 바꾸는 함수 `void make_double(int *p)`를 만드세요. `main`에서 정수를 입력받아 함수를 호출한 뒤 그 변수를 출력합니다.

**입력 예**

```text
7
```

**출력 예**

```text
14
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void make_double(int *p)
{
    *p = *p * 2;
}

int main(void)
{
    int n;
    scanf("%d", &n);
    make_double(&n);
    printf("%d\n", n);
    return 0;
}
```

`make_double(&n)`으로 `n`의 주소를 넘기므로 `*p`는 `n` 칸입니다.

</details>

#### 2. 0으로 되돌리기

포인터가 가리키는 값을 0으로 바꾸는 함수 `void reset(int *p)`를 만드세요. `main`에서 정수를 입력받아 호출 전과 호출 후의 값을 출력합니다.

**입력 예**

```text
35
```

**출력 예**

```text
전: 35
후: 0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void reset(int *p)
{
    *p = 0;
}

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("전: %d\n", n);
    reset(&n);
    printf("후: %d\n", n);
    return 0;
}
```

</details>

#### 3. 두 수 바꾸기

두 정수의 값을 서로 바꾸는 함수 `void swap(int *a, int *b)`를 만드세요. `main`에서 정수 두 개를 입력받아 `swap`을 호출한 뒤 입력받은 순서대로 두 변수를 출력합니다.

**입력 예**

```text
3 8
```

**출력 예**

```text
8 3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

int main(void)
{
    int x, y;
    scanf("%d %d", &x, &y);
    swap(&x, &y);
    printf("%d %d\n", x, y);
    return 0;
}
```

</details>

#### 4. 레벨 올리기

포인터가 가리키는 레벨을 1 올리는 함수 `void level_up(int *level)`을 만드세요. 함수 안에서는 증감 연산자 `++`를 씁니다. `main`에서 레벨을 입력받아 `level_up`을 세 번 호출한 뒤 `레벨: 값`을 출력합니다.

**입력 예**

```text
5
```

**출력 예**

```text
레벨: 8
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void level_up(int *level)
{
    (*level)++;
}

int main(void)
{
    int level;
    scanf("%d", &level);
    level_up(&level);
    level_up(&level);
    level_up(&level);
    printf("레벨: %d\n", level);
    return 0;
}
```

괄호 없이 `*level++;`로 쓰면 포인터 `level`이 다음 칸으로 옮겨 갈 뿐이라 `main`의 `level`은 5 그대로입니다.

</details>

#### 5. 초를 분과 초로 나누기

전체 초 `total`을 받아 몇 분 몇 초인지 출력 매개변수로 돌려주는 함수 `void split_time(int total, int *min, int *sec)`를 만드세요.

**입력 예**

```text
135
```

**출력 예**

```text
2분 15초
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void split_time(int total, int *min, int *sec)
{
    *min = total / 60;
    *sec = total % 60;
}

int main(void)
{
    int total, m, s;
    scanf("%d", &total);
    split_time(total, &m, &s);
    printf("%d분 %d초\n", m, s);
    return 0;
}
```

135를 60으로 나누면 몫이 2, 나머지가 15입니다.

</details>

#### 6. 합과 차를 한 번에

두 정수의 합과 차(앞의 수 - 뒤의 수)를 출력 매개변수로 돌려주는 함수 `void sum_diff(int a, int b, int *sum, int *diff)`를 만드세요.

**입력 예**

```text
10 4
```

**출력 예**

```text
합: 14, 차: 6
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void sum_diff(int a, int b, int *sum, int *diff)
{
    *sum = a + b;
    *diff = a - b;
}

int main(void)
{
    int a, b, s, d;
    scanf("%d %d", &a, &b);
    sum_diff(a, b, &s, &d);
    printf("합: %d, 차: %d\n", s, d);
    return 0;
}
```

</details>

#### 7. 배열 출력 함수

배열과 칸 개수를 받아 값을 공백으로 구분해 한 줄에 출력하는 함수 `void print_array(const int arr[], int n)`을 만드세요. `main`에서 배열 `{ 5, 10, 15, 20 }`을 넘깁니다.

**입력 예**: 없음

**출력 예**

```text
5 10 15 20
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void print_array(const int arr[], int n)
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
    int a[4] = { 5, 10, 15, 20 };
    print_array(a, 4);
    return 0;
}
```

출력만 하고 칸을 바꾸지 않으므로 `const`를 붙입니다.

</details>

#### 8. 배열의 합계

배열과 칸 개수를 받아 합계를 돌려주는 함수 `int sum_array(const int arr[], int n)`을 만드세요. `main`은 첫 줄에 개수 n(100 이하), 둘째 줄에 정수 n개를 입력받습니다.

**입력 예**

```text
5
1 2 3 4 5
```

**출력 예**

```text
15
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int sum_array(const int arr[], int n)
{
    int sum = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return sum;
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
    printf("%d\n", sum_array(a, n));
    return 0;
}
```

배열은 100칸이지만 실제로 쓰는 칸은 n개이므로 `sizeof`가 아니라 입력받은 `n`을 넘깁니다.

</details>

#### 9. 배열의 평균

배열과 칸 개수를 받아 평균을 `double`로 돌려주는 함수 `double average(const int arr[], int n)`을 만드세요. 입력 형식은 8번과 같고, 평균은 소수 둘째 자리까지 출력합니다.

**입력 예**

```text
4
80 90 70 100
```

**출력 예**

```text
85.00
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

double average(const int arr[], int n)
{
    int sum = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        sum += arr[i];
    }
    return (double)sum / n;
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
    printf("%.2f\n", average(a, n));
    return 0;
}
```

`sum / n`은 정수끼리 나누어 소수점이 버려지므로 `(double)`로 형 변환합니다. 340 / 4 = 85.00입니다.

</details>

#### 10. 배열의 최댓값

배열과 칸 개수를 받아 가장 큰 값을 돌려주는 함수 `int max_array(const int arr[], int n)`을 만드세요. `main`에서 배열 `{ 3, 9, 2, 7 }`을 넘깁니다.

**입력 예**: 없음

**출력 예**

```text
9
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int max_array(const int arr[], int n)
{
    int max = arr[0];
    int i;
    for (i = 1; i < n; i++)
    {
        if (arr[i] > max)
        {
            max = arr[i];
        }
    }
    return max;
}

int main(void)
{
    int a[] = { 3, 9, 2, 7 };
    int n = (int)(sizeof(a) / sizeof(a[0]));
    printf("%d\n", max_array(a, n));
    return 0;
}
```

칸 개수는 배열을 선언한 `main`에서 `sizeof`로 구해 넘깁니다.

</details>

#### 11. 짝수 개수

배열과 칸 개수를 받아 짝수가 몇 개인지 돌려주는 함수 `int count_even(const int arr[], int n)`을 만드세요. 입력 형식은 8번과 같습니다.

**입력 예**

```text
6
1 2 3 4 5 6
```

**출력 예**

```text
3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int count_even(const int arr[], int n)
{
    int count = 0;
    int i;
    for (i = 0; i < n; i++)
    {
        if (arr[i] % 2 == 0)
        {
            count++;
        }
    }
    return count;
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
    printf("%d\n", count_even(a, n));
    return 0;
}
```

</details>

#### 12. 모든 칸에 더하기

배열의 모든 칸에 `value`를 더하는 함수 `void add_all(int arr[], int n, int value)`를 만드세요. `main`에서 배열 `{ 1, 2, 3 }`을 만들고, 더할 값을 입력받아 호출한 뒤 배열을 출력합니다.

**입력 예**

```text
10
```

**출력 예**

```text
11 12 13
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void add_all(int arr[], int n, int value)
{
    int i;
    for (i = 0; i < n; i++)
    {
        arr[i] += value;
    }
}

int main(void)
{
    int a[3] = { 1, 2, 3 };
    int value, i;
    scanf("%d", &value);
    add_all(a, 3, value);
    for (i = 0; i < 3; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

칸을 바꾸는 함수이므로 `const`를 붙이지 않습니다.

</details>

#### 13. 같은 값으로 채우기

배열의 모든 칸을 `value`로 채우는 함수 `void fill(int arr[], int n, int value)`를 만드세요. `main`에서 5칸짜리 배열을 만들고, 채울 값을 입력받아 호출한 뒤 배열을 출력합니다.

**입력 예**

```text
7
```

**출력 예**

```text
7 7 7 7 7
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void fill(int arr[], int n, int value)
{
    int i;
    for (i = 0; i < n; i++)
    {
        arr[i] = value;
    }
}

int main(void)
{
    int a[5];
    int value, i;
    scanf("%d", &value);
    fill(a, 5, value);
    for (i = 0; i < 5; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

`a`는 초기화하지 않았지만, 출력하기 전에 `fill`이 모든 칸에 값을 넣습니다.

</details>

#### 14. 문자열 길이

문자열의 길이를 돌려주는 함수 `int my_strlen(const char *s)`를 만드세요. 인덱스를 쓰지 말고 포인터 `s`를 한 칸씩 옮기며 셉니다.

**입력 예**

```text
hello
```

**출력 예**

```text
5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int my_strlen(const char *s)
{
    int len = 0;
    while (*s != '\0')
    {
        len++;
        s++;
    }
    return len;
}

int main(void)
{
    char word[50];
    scanf("%s", word);
    printf("%d\n", my_strlen(word));
    return 0;
}
```

`const char *s`라도 포인터 `s` 자신은 `s++`로 옮길 수 있습니다.

</details>

#### 15. 글자 세기

문자열에서 글자 `c`가 몇 번 나오는지 돌려주는 함수 `int count_char(const char *s, char c)`를 만드세요. `main`은 단어와 글자 하나를 입력받습니다.

**입력 예**

```text
banana a
```

**출력 예**

```text
3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int count_char(const char *s, char c)
{
    int count = 0;
    while (*s != '\0')
    {
        if (*s == c)
        {
            count++;
        }
        s++;
    }
    return count;
}

int main(void)
{
    char word[50];
    char c;
    scanf("%s %c", word, &c);
    printf("%d\n", count_char(word, c));
    return 0;
}
```

`word`는 배열 이름이 이미 주소라서 `&`를 붙이지 않고, `c`는 변수 하나라서 `&c`로 넘깁니다.

</details>

### 보통

#### 16. 세 수 정렬

세 정수를 작은 값부터 순서대로 놓이도록 바꾸는 함수 `void sort3(int *a, int *b, int *c)`를 만드세요. `sort3` 안에서는 3번의 `swap`을 호출해서 값을 바꿉니다. `main`은 세 수를 입력받아 `sort3`을 호출한 뒤 출력합니다.

**입력 예**

```text
9 2 5
```

**출력 예**

```text
2 5 9
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

void sort3(int *a, int *b, int *c)
{
    if (*a > *b)
    {
        swap(a, b);
    }
    if (*b > *c)
    {
        swap(b, c);
    }
    if (*a > *b)
    {
        swap(a, b);
    }
}

int main(void)
{
    int x, y, z;
    scanf("%d %d %d", &x, &y, &z);
    sort3(&x, &y, &z);
    printf("%d %d %d\n", x, y, z);
    return 0;
}
```

`sort3` 안의 `a`, `b`, `c`는 이미 주소를 담은 포인터이므로 `swap(a, b)`처럼 `&` 없이 넘깁니다. 입력 9 2 5에서 값은 다음과 같이 바뀝니다.

| 단계 | 비교 | 결과 |
|---|---|---|
| 시작 | | 9 2 5 |
| 1 | `*a > *b` (9 > 2) 참 | 2 9 5 |
| 2 | `*b > *c` (9 > 5) 참 | 2 5 9 |
| 3 | `*a > *b` (2 > 5) 거짓 | 2 5 9 |

</details>

#### 17. 최댓값과 그 위치

배열에서 가장 큰 값과 그 값이 처음 나오는 인덱스를 출력 매개변수로 돌려주는 함수 `void find_max(const int arr[], int n, int *max, int *index)`를 만드세요. 입력 형식은 8번과 같습니다.

**입력 예**

```text
5
3 8 1 8 2
```

**출력 예**

```text
최댓값: 8, 위치: 1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void find_max(const int arr[], int n, int *max, int *index)
{
    int i;
    *max = arr[0];
    *index = 0;
    for (i = 1; i < n; i++)
    {
        if (arr[i] > *max)
        {
            *max = arr[i];
            *index = i;
        }
    }
}

int main(void)
{
    int a[100];
    int n, i, max, index;
    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }
    find_max(a, n, &max, &index);
    printf("최댓값: %d, 위치: %d\n", max, index);
    return 0;
}
```

비교가 `>`이므로 인덱스 3의 8은 `*max`의 8보다 크지 않아 위치가 바뀌지 않습니다. 그래서 처음 나온 위치 1이 남습니다.

</details>

#### 18. 배열 뒤집기

배열의 순서를 실제로 뒤집는 함수 `void reverse(int arr[], int n)`을 만드세요. 칸을 바꿀 때는 `swap`을 호출합니다. 입력 형식은 8번과 같고, 뒤집은 배열을 출력합니다.

**입력 예**

```text
5
1 2 3 4 5
```

**출력 예**

```text
5 4 3 2 1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

void reverse(int arr[], int n)
{
    int i;
    for (i = 0; i < n / 2; i++)
    {
        swap(&arr[i], &arr[n - 1 - i]);
    }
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
    reverse(a, n);
    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

| `i` | 바꾸는 두 칸 | 결과 |
|---|---|---|
| 0 | `arr[0]`, `arr[4]` | 5 2 3 4 1 |
| 1 | `arr[1]`, `arr[3]` | 5 4 3 2 1 |

`n / 2`는 5 / 2 = 2이므로 두 번만 바꿉니다. 가운데 `arr[2]`는 그대로 둡니다. `n`번 끝까지 돌면 바꾼 칸을 다시 바꿔서 원래대로 돌아옵니다.

</details>

#### 19. 대소문자 뒤집기

문자열에서 대문자는 소문자로, 소문자는 대문자로 바꾸는 함수 `void toggle_case(char *s)`를 만드세요. 알파벳이 아닌 글자는 그대로 둡니다.

**입력 예**

```text
HeLLo
```

**출력 예**

```text
hEllO
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void toggle_case(char *s)
{
    while (*s != '\0')
    {
        if (*s >= 'A' && *s <= 'Z')
        {
            *s = *s + 32;
        }
        else if (*s >= 'a' && *s <= 'z')
        {
            *s = *s - 32;
        }
        s++;
    }
}

int main(void)
{
    char word[50];
    scanf("%s", word);
    toggle_case(word);
    printf("%s\n", word);
    return 0;
}
```

`if`와 `else if`로 나누어야 합니다. `if` 두 개로 따로 쓰면 대문자를 소문자로 바꾼 직후 두 번째 `if`가 그 글자를 다시 대문자로 바꿉니다.

</details>

#### 20. 찾아서 바꾸기

배열에서 `target`이 처음 나오는 칸의 주소를 돌려주고, 없으면 `NULL`을 돌려주는 함수 `int *find_value(int arr[], int n, int target)`을 만드세요. `main`은 개수 n, 정수 n개, 찾을 값과 새 값을 입력받습니다. 찾으면 그 칸을 새 값으로 바꾼 뒤 배열을 출력하고, 없으면 `없음`을 출력합니다.

**입력 예**

```text
5
4 7 1 7 9
7 0
```

**출력 예**

```text
4 0 1 7 9
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int *find_value(int arr[], int n, int target)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (arr[i] == target)
        {
            return &arr[i];
        }
    }
    return NULL;
}

int main(void)
{
    int a[100];
    int n, i, target, new_value;
    int *p;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }
    scanf("%d %d", &target, &new_value);

    p = find_value(a, n, target);
    if (p == NULL)
    {
        printf("없음\n");
    }
    else
    {
        *p = new_value;
        for (i = 0; i < n; i++)
        {
            printf("%d ", a[i]);
        }
        printf("\n");
    }
    return 0;
}
```

`find_value`는 처음 찾은 `a[1]`의 주소를 돌려주므로 `*p = new_value;`는 `a[1]`만 0으로 바꿉니다. `a[3]`의 7은 그대로입니다. 돌려받은 주소로 칸을 바꾸므로 `arr`에 `const`를 붙이지 않습니다.

</details>

#### 21. 배열 복사

`src`의 앞 n칸을 `dst`에 복사하는 함수 `void copy_array(int dst[], const int src[], int n)`을 만드세요. `main`에서 `src`를 `{ 1, 2, 3, 4 }`로 만들어 `dst`에 복사한 뒤, `dst[0]`만 100으로 바꾸고 두 배열을 출력합니다.

**입력 예**: 없음

**출력 예**

```text
src: 1 2 3 4
dst: 100 2 3 4
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void copy_array(int dst[], const int src[], int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        dst[i] = src[i];
    }
}

void print_array(const int arr[], int n)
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
    int src[4] = { 1, 2, 3, 4 };
    int dst[4];

    copy_array(dst, src, 4);
    dst[0] = 100;
    printf("src: ");
    print_array(src, 4);
    printf("dst: ");
    print_array(dst, 4);
    return 0;
}
```

읽기만 하는 `src`에는 `const`를 붙이고, 값을 써 넣는 `dst`에는 붙이지 않습니다. `dst`는 `src`와 다른 배열이므로 `dst[0]`을 바꿔도 `src[0]`은 1 그대로입니다.

</details>

#### 22. 점수 통계

점수 배열을 받아 합계, 평균, 60점 이상인 합격 인원을 출력 매개변수로 돌려주는 함수 `void score_stats(const int arr[], int n, int *sum, double *avg, int *pass)`를 만드세요. 입력 형식은 8번과 같고, 평균은 소수 둘째 자리까지 출력합니다.

**입력 예**

```text
5
90 45 70 60 30
```

**출력 예**

```text
합계: 295
평균: 59.00
합격: 3명
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void score_stats(const int arr[], int n, int *sum, double *avg, int *pass)
{
    int i;
    *sum = 0;
    *pass = 0;
    for (i = 0; i < n; i++)
    {
        *sum += arr[i];
        if (arr[i] >= 60)
        {
            (*pass)++;
        }
    }
    *avg = (double)*sum / n;
}

int main(void)
{
    int a[100];
    int n, i, sum, pass;
    double avg;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &a[i]);
    }
    score_stats(a, n, &sum, &avg, &pass);
    printf("합계: %d\n", sum);
    printf("평균: %.2f\n", avg);
    printf("합격: %d명\n", pass);
    return 0;
}
```

`double *avg`는 `double` 칸을 가리키는 포인터라서 `main`의 `double avg`의 주소를 받습니다. `*sum`과 `*pass`는 `main`의 변수가 쓰레기값일 수 있으므로 함수 안에서 먼저 0으로 맞춥니다. 합격 인원을 늘릴 때는 괄호를 넣은 `(*pass)++`를 씁니다. 90, 70, 60이 합격이라 3명이고, 295 / 5 = 59.00입니다.

</details>

### 어려움

#### 23. 버블 정렬

배열을 작은 값부터 정렬하는 함수 `void bubble_sort(int arr[], int n)`을 만드세요. 방법은 다음과 같습니다.

- 이웃한 두 칸 `arr[j]`와 `arr[j + 1]`을 앞에서부터 차례로 비교해, 앞 칸이 더 크면 `swap`으로 바꿉니다.
- 이 과정을 한 바퀴 돌면 가장 큰 값이 맨 끝으로 갑니다. 한 바퀴를 돌 때마다 끝의 한 칸은 자리가 정해지므로, 다음 바퀴는 그 칸 앞까지만 비교합니다.
- 바퀴는 모두 n - 1번 돕니다.

입력 형식은 8번과 같고, 정렬한 배열을 출력합니다.

**입력 예**

```text
6
5 2 9 1 7 3
```

**출력 예**

```text
1 2 3 5 7 9
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void swap(int *a, int *b)
{
    int temp = *a;
    *a = *b;
    *b = temp;
}

void bubble_sort(int arr[], int n)
{
    int i, j;
    for (i = 0; i < n - 1; i++)
    {
        for (j = 0; j < n - 1 - i; j++)
        {
            if (arr[j] > arr[j + 1])
            {
                swap(&arr[j], &arr[j + 1]);
            }
        }
    }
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
    bubble_sort(a, n);
    for (i = 0; i < n; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

바퀴마다 배열은 다음과 같이 바뀝니다.

| 바퀴 `i` | 비교하는 `j` | 바퀴가 끝난 뒤 | 자리가 정해진 값 |
|---|---|---|---|
| 시작 | | 5 2 9 1 7 3 | |
| 0 | 0부터 4 | 2 5 1 7 3 9 | 9 |
| 1 | 0부터 3 | 2 1 5 3 7 9 | 7 |
| 2 | 0부터 2 | 1 2 3 5 7 9 | 5 |
| 3 | 0부터 1 | 1 2 3 5 7 9 | 3 |
| 4 | 0 | 1 2 3 5 7 9 | 2, 1 |

첫 바퀴에서 9는 `(9, 1)`, `(9, 7)`, `(9, 3)`과 차례로 바뀌며 맨 끝으로 갑니다. 안쪽 반복의 끝 `n - 1 - i`가 바퀴마다 1씩 줄어서 이미 정해진 끝 칸은 다시 비교하지 않습니다.

</details>

#### 24. 문자열 뒤집기와 회문 판별

두 함수를 만드세요.

- `int is_palindrome(const char *s)`: 문자열을 앞에서 읽으나 뒤에서 읽으나 같으면(회문이면) 1, 아니면 0을 돌려줍니다.
- `void reverse_str(char *s)`: 문자열의 글자 순서를 실제로 뒤집습니다.

두 함수 모두 글자 수가 필요하므로 14번의 `my_strlen`을 함께 만들어 호출합니다. `main`은 단어를 입력받아 먼저 회문인지 판별해 두고, 그다음 단어를 뒤집어 출력한 뒤 판별 결과를 출력합니다.

**입력 예**

```text
hello
```

**출력 예**

```text
뒤집은 단어: olleh
회문이 아닙니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int my_strlen(const char *s)
{
    int len = 0;
    while (*s != '\0')
    {
        len++;
        s++;
    }
    return len;
}

int is_palindrome(const char *s)
{
    int len = my_strlen(s);
    int i;
    for (i = 0; i < len / 2; i++)
    {
        if (s[i] != s[len - 1 - i])
        {
            return 0;
        }
    }
    return 1;
}

void reverse_str(char *s)
{
    int len = my_strlen(s);
    int i;
    char temp;
    for (i = 0; i < len / 2; i++)
    {
        temp = s[i];
        s[i] = s[len - 1 - i];
        s[len - 1 - i] = temp;
    }
}

int main(void)
{
    char word[50];
    int result;

    scanf("%s", word);
    result = is_palindrome(word);
    reverse_str(word);
    printf("뒤집은 단어: %s\n", word);
    if (result)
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

`reverse_str`은 `word`를 직접 바꾸므로, 원래 단어로 판별하려면 뒤집기 전에 `is_palindrome`을 먼저 호출해 결과를 `result`에 담아 둡니다. `hello`는 첫 글자 `h`와 마지막 글자 `o`가 달라 첫 비교에서 0을 돌려줍니다. `level`을 입력하면 `뒤집은 단어: level`과 `회문입니다`가 출력됩니다. `reverse_str`이 바꾸는 칸은 인덱스 0부터 `len - 1`까지이고 `'\0'`은 인덱스 `len`에 있으므로, `'\0'`은 옮겨지지 않고 제자리에 남습니다.

</details>

#### 25. 체력과 물약

게임 캐릭터의 체력(HP)을 다루는 두 함수를 만드세요.

- `void take_damage(int *hp, int damage)`: HP를 `damage`만큼 줄입니다. 0보다 작아지면 0으로 맞춥니다.
- `int use_potion(int *hp, int max_hp, int *potions)`: 물약이 없으면 아무것도 바꾸지 않고 0을 돌려줍니다. 있으면 물약을 1개 줄이고 HP를 50 회복한 뒤 1을 돌려줍니다. 회복한 HP가 `max_hp`를 넘으면 `max_hp`로 맞춥니다.

`main`은 HP 100, 최대 HP 100, 물약 2개로 시작합니다. 명령 개수를 입력받고, 명령을 하나씩 입력받습니다. `1 피해량`은 피해를 받는 명령이고, `2`는 물약을 쓰는 명령입니다. 물약을 쓰지 못했으면 `물약이 없습니다`를 출력합니다. 명령마다 마지막에 `HP 값, 물약 개수`를 출력합니다.

**입력 예**

```text
6
1 30
1 50
2
2
1 150
2
```

**출력 예**

```text
HP 70, 물약 2
HP 20, 물약 2
HP 70, 물약 1
HP 100, 물약 0
HP 0, 물약 0
물약이 없습니다
HP 0, 물약 0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void take_damage(int *hp, int damage)
{
    *hp -= damage;
    if (*hp < 0)
    {
        *hp = 0;
    }
}

int use_potion(int *hp, int max_hp, int *potions)
{
    if (*potions == 0)
    {
        return 0;
    }
    (*potions)--;
    *hp += 50;
    if (*hp > max_hp)
    {
        *hp = max_hp;
    }
    return 1;
}

int main(void)
{
    int hp = 100;
    int max_hp = 100;
    int potions = 2;
    int count, cmd, damage, i;

    scanf("%d", &count);
    for (i = 0; i < count; i++)
    {
        scanf("%d", &cmd);
        if (cmd == 1)
        {
            scanf("%d", &damage);
            take_damage(&hp, damage);
        }
        else if (cmd == 2)
        {
            if (!use_potion(&hp, max_hp, &potions))
            {
                printf("물약이 없습니다\n");
            }
        }
        printf("HP %d, 물약 %d\n", hp, potions);
    }
    return 0;
}
```

| 명령 | 함수 | HP | 물약 |
|---|---|---|---|
| 시작 | | 100 | 2 |
| `1 30` | `take_damage` | 70 | 2 |
| `1 50` | `take_damage` | 20 | 2 |
| `2` | `use_potion` 1 반환 | 70 | 1 |
| `2` | `use_potion` 1 반환, 120을 100으로 맞춤 | 100 | 0 |
| `1 150` | `take_damage`, -50을 0으로 맞춤 | 0 | 0 |
| `2` | `use_potion` 0 반환 | 0 | 0 |

`use_potion`은 HP와 물약 두 값을 바꿔야 하므로 둘 다 주소로 받고, 성공 여부는 `return`으로 알려 줍니다. 최대 HP는 읽기만 하므로 값으로 받습니다. `(*potions)--`처럼 괄호를 넣어야 물약 개수가 줄어듭니다.

</details>

---

[<< 이전 문서](./13-pointer-array.md) / [다음 문서 >>](./15-challenge-2.md)

[상위 문서로 돌아가기](./README.md)
