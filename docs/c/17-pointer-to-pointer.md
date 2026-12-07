# Chapter 17 포인터의 포인터

## 학습 목표

- 포인터 변수도 메모리의 한 칸이라서 자기 주소가 있다는 것을 `%p`로 확인하고, 그 주소를 담는 이중 포인터 `int **`를 선언할 수 있다.
- `pp`, `*pp`, `**pp`가 각각 무엇을 뜻하는지, 자료형과 크기가 어떻게 다른지 표와 그림으로 설명할 수 있다.
- `**pp = 값`은 끝에 있는 값을 바꾸고, `*pp = 주소`는 포인터가 가리키는 곳을 바꾼다는 차이를 예제로 보일 수 있다.
- 함수 안에서 호출한 쪽의 포인터 변수를 바꾸려면 `int **` 매개변수와 `&포인터`가 필요한 이유를 값에 의한 전달로 설명할 수 있다.
- 함수가 찾은 위치를 이중 포인터 매개변수로 돌려주고, 포인터를 `NULL`로 되돌리는 함수를 만들 수 있다.
- 문자열 포인터 배열의 이름이 `const char **`라는 것을 이해하고, 문자열 포인터 배열을 함수에 넘기거나 원소를 맞바꿀 수 있다.

## 본문

### 17-1 포인터 변수에도 주소가 있다

**포인터**는 주소를 담는 변수입니다. `int *p = &num;`이라고 쓰면 `p`라는 칸에 `num`의 주소가 들어갑니다. 여기서 중요한 사실이 하나 있습니다. `p`도 **변수**라는 점입니다. 변수는 메모리의 칸에 붙인 이름이므로, `p` 역시 메모리 어딘가에 자기 칸을 가지고 있고, 그 칸에도 주소가 있습니다.

아래 코드는 `num`의 주소, `p`에 든 값, `p` 자신의 주소를 차례로 출력합니다.

```c
#include <stdio.h>

int main(void)
{
    int num = 10;
    int *p = &num;

    printf("num의 값  : %d\n", num);
    printf("num의 주소: %p\n", &num);
    printf("p의 값    : %p\n", p);
    printf("p의 주소  : %p\n", &p);
    printf("p의 크기  : %zu바이트\n", sizeof(p));
    return 0;
}
```

**실행 결과(한 예)**

```text
num의 값  : 10
num의 주소: 000000A3B6EFF7C4
p의 값    : 000000A3B6EFF7C4
p의 주소  : 000000A3B6EFF7E8
p의 크기  : 8바이트
```

- 두 번째 줄과 세 번째 줄이 같습니다. `p`에 `num`의 주소를 넣었기 때문입니다.
- 네 번째 줄은 다른 값입니다. `&p`는 `p`에 **들어 있는** 주소가 아니라 `p`라는 칸 **자체의** 주소입니다.
- 마지막 줄의 8은 64비트 Windows에서 포인터 하나가 8바이트를 차지한다는 뜻입니다. 그래서 `p`의 칸은 8바이트입니다.
- 주소 값은 실행할 때마다 달라질 수 있습니다. 같은지 다른지만 확인합니다.

메모리를 그림으로 그리면 다음과 같습니다. 이해하기 쉽게 `num`의 주소를 `0x1000`, `p`의 주소를 `0x2000`이라고 하겠습니다.

```text
      p  (int *, 8바이트)                 num  (int, 4바이트)
      주소 0x2000                          주소 0x1000
     +----------+                         +------+
     |  0x1000  |  ------ 가리킴 ------>   |  10  |
     +----------+                         +------+
```

`num`의 주소 `0x1000`은 `p`에 담았습니다. 그러면 `p`의 주소 `0x2000`은 어디에 담을 수 있을까요? `int *`에는 `int` 변수의 주소만 담습니다. `p`는 `int`가 아니라 `int *` 변수이므로, `p`의 주소를 담으려면 "`int *` 변수의 주소를 담는 포인터"가 필요합니다.

### 17-2 이중 포인터 선언하기

포인터 변수의 주소를 담는 포인터를 **이중 포인터** 또는 **포인터의 포인터**라고 합니다. `int *` 변수의 주소를 담는 이중 포인터는 별표를 두 개 붙여 `int **`로 선언합니다.

```c
int num = 10;
int *p = &num;     /* p는 int 변수의 주소를 담는다 */
int **pp = &p;     /* pp는 int * 변수의 주소를 담는다 */
```

선언을 읽는 방법은 다음과 같습니다. 별표 하나를 떼어 내면 "그 칸에 든 것을 따라갔을 때 나오는 자료형"이 됩니다.

| 선언 | 담는 값 | 따라가면 나오는 것 | 예 |
|---|---|---|---|
| `int num` | 정수 | 없음 | `10` |
| `int *p` | `int` 변수의 주소 | `int` | `&num` |
| `int **pp` | `int *` 변수의 주소 | `int *` | `&p` |

`pp`에서 출발해 별표를 하나씩 붙이며 따라가 보겠습니다.

```c
#include <stdio.h>

int main(void)
{
    int num = 10;
    int *p = &num;
    int **pp = &p;

    printf("&num = %p\n", &num);
    printf("&p   = %p\n", &p);
    printf("\n");
    printf("pp   = %p\n", pp);
    printf("*pp  = %p\n", *pp);
    printf("**pp = %d\n", **pp);
    return 0;
}
```

**실행 결과(한 예)**

```text
&num = 0000004F1C6FF9A4
&p   = 0000004F1C6FF9C8

pp   = 0000004F1C6FF9C8
*pp  = 0000004F1C6FF9A4
**pp = 10
```

- `pp`는 `&p`와 같습니다. `pp`에 `p`의 주소를 넣었기 때문입니다.
- `*pp`는 `&num`과 같습니다. `pp`가 가리키는 칸은 `p`이고, `p`에 든 값이 `num`의 주소이기 때문입니다.
- `**pp`는 10입니다. `*pp`가 가리키는 칸, 곧 `num`의 값입니다.

세 변수를 그림으로 이으면 화살표가 두 번 이어집니다. `pp`의 주소는 `0x3000`이라고 하겠습니다.

```text
   pp (int **)              p (int *)               num (int)
   주소 0x3000              주소 0x2000              주소 0x1000
  +----------+            +----------+            +------+
  |  0x2000  |  ------>   |  0x1000  |  ------>   |  10  |
  +----------+            +----------+            +------+
```

`**pp`를 계산하는 과정을 단계로 나누면 다음과 같습니다.

| 단계 | 식 | 하는 일 | 결과 |
|---|---|---|---|
| 0 | `pp` | `pp` 칸에 든 값을 읽음 | `0x2000` (`p`의 주소) |
| 1 | `*pp` | `0x2000` 칸으로 가서 값을 읽음 | `0x1000` (`p`의 값) |
| 2 | `**pp` | `0x1000` 칸으로 가서 값을 읽음 | `10` (`num`의 값) |

`*` 하나가 "화살표를 한 번 따라간다"는 뜻입니다. `**pp`는 화살표를 두 번 따라가서 `num`에 도착합니다.

### 17-3 식마다 자료형과 크기가 다르다

`pp`, `*pp`, `**pp`는 모양이 비슷하지만 자료형이 모두 다릅니다. 자료형이 다르면 크기도 다를 수 있습니다. `sizeof`와 비교 연산자로 확인해 봅니다. 비교 연산자는 참이면 1, 거짓이면 0을 돌려줍니다.

```c
#include <stdio.h>

int main(void)
{
    int num = 10;
    int *p = &num;
    int **pp = &p;

    printf("sizeof(pp)   = %zu\n", sizeof(pp));
    printf("sizeof(*pp)  = %zu\n", sizeof(*pp));
    printf("sizeof(**pp) = %zu\n", sizeof(**pp));
    printf("pp == &p     : %d\n", pp == &p);
    printf("*pp == p     : %d\n", *pp == p);
    printf("*pp == &num  : %d\n", *pp == &num);
    printf("**pp == num  : %d\n", **pp == num);
    return 0;
}
```

**실행 결과**

```text
sizeof(pp)   = 8
sizeof(*pp)  = 8
sizeof(**pp) = 4
pp == &p     : 1
*pp == p     : 1
*pp == &num  : 1
**pp == num  : 1
```

- `pp`와 `*pp`는 둘 다 포인터라서 8바이트입니다. 포인터는 무엇을 가리키든 크기가 같습니다.
- `**pp`는 `int`라서 4바이트입니다.
- 비교 네 줄이 모두 1이므로, 17-2의 그림이 맞다는 것이 확인됩니다.

식과 자료형을 한 표에 모으면 규칙이 보입니다.

| 식 | 자료형 | 뜻 |
|---|---|---|
| `num` | `int` | 정수 값 10 |
| `&num` | `int *` | `num`의 주소 |
| `p` | `int *` | `num`의 주소 |
| `*p` | `int` | `num`의 값 |
| `&p` | `int **` | `p`의 주소 |
| `pp` | `int **` | `p`의 주소 |
| `*pp` | `int *` | `p`의 값, 곧 `num`의 주소 |
| `**pp` | `int` | `num`의 값 |

- 식 앞에 `&`를 붙이면 자료형에 별표가 **하나 늘어납니다**. `p`는 `int *`, `&p`는 `int **`입니다.
- 식 앞에 `*`를 붙이면 자료형에서 별표가 **하나 줄어듭니다**. `pp`는 `int **`, `*pp`는 `int *`, `**pp`는 `int`입니다.

**별표 개수가 맞지 않으면**

이중 포인터에 `int` 변수의 주소를 넣으면 어떻게 될까요?

```c
int num = 10;
int **pp = &num;   /* 잘못된 코드 */
```

`&num`은 `int *`인데 `pp`는 `int **`입니다. Visual Studio는 이 줄에 경고 C4047을 보여 줍니다. "`int **`와 `int *`의 간접 참조 수준이 다르다"는 뜻으로, 간접 참조 수준은 별표의 개수입니다. 경고라서 빌드는 되지만, 실행하면 `*pp`가 `num` 칸과 그 옆 칸의 내용을 주소로 여기고 따라가므로 `**pp`가 의미 없는 위치를 읽다가 프로그램이 비정상 종료될 수 있습니다. 포인터에 관한 경고 C4047이 보이면 양쪽의 별표 개수부터 맞춥니다.

**별표를 더 붙이면**

이중 포인터 변수의 주소를 담으려면 별표가 세 개인 `int ***`를 씁니다. 원리는 같아서, 별표 세 개를 붙이면 화살표를 세 번 따라갑니다.

```c
#include <stdio.h>

int main(void)
{
    int num = 10;
    int *p = &num;
    int **pp = &p;
    int ***ppp = &pp;

    printf("%d\n", ***ppp);
    return 0;
}
```

**실행 결과**

```text
10
```

`ppp` → `pp` → `p` → `num` 순서로 세 번 따라가 10을 읽었습니다. 실제 프로그램에서는 이중 포인터까지가 대부분이고, 별표가 세 개 이상인 포인터는 드뭅니다.

### 17-4 `**pp`로 값 바꾸기

`*p`로 `num`의 값을 읽을 수도 있고 바꿀 수도 있었습니다. `**pp`도 마찬가지입니다. `**pp`는 `num` 칸 그 자체이므로, `**pp`에 대입하면 `num`이 바뀝니다. 아래 코드는 `num`을 세 가지 방법으로 바꾸고 매번 세 식을 모두 출력합니다.

```c
#include <stdio.h>

int main(void)
{
    int num = 10;
    int *p = &num;
    int **pp = &p;

    num = 20;
    printf("%d %d %d\n", num, *p, **pp);

    *p = 30;
    printf("%d %d %d\n", num, *p, **pp);

    **pp = 40;
    printf("%d %d %d\n", num, *p, **pp);
    return 0;
}
```

**실행 결과**

```text
20 20 20
30 30 30
40 40 40
```

`num`, `*p`, `**pp`는 모두 같은 칸을 부르는 세 가지 이름입니다. 어느 이름으로 바꾸든 세 식이 함께 바뀝니다.

```text
   pp                 p                  num
  +--------+        +--------+         +------+
  | p 주소 | ---->  | num주소 | ---->   |  40  |  <- num, *p, **pp 모두 이 칸
  +--------+        +--------+         +------+
```

`**pp`에 값을 더하거나 1 늘릴 때는 괄호에 주의합니다. `(**pp)++`는 `num`을 1 늘리지만, 괄호 없는 `**pp++`는 뜻이 다릅니다. 뒤에 붙는 `++`가 `*`보다 먼저 계산되어 `**(pp++)`, 곧 `pp` 자신을 다음 칸으로 옮기는 식이 되기 때문입니다. 값을 늘릴 때는 `(**pp)++` 또는 `**pp = **pp + 1`로 씁니다.

### 17-5 `*pp`로 포인터 바꾸기

`*pp`는 `p` 칸 그 자체입니다. 그래서 `*pp`에 다른 주소를 넣으면 `p`에 든 주소가 바뀌고, `p`는 다른 변수를 가리키게 됩니다.

```c
#include <stdio.h>

int main(void)
{
    int a = 10;
    int b = 20;
    int *p = &a;
    int **pp = &p;

    printf("*p = %d\n", *p);

    *pp = &b;
    printf("*p = %d\n", *p);
    printf("p == &b: %d\n", p == &b);

    **pp = 99;
    printf("a = %d, b = %d\n", a, b);
    return 0;
}
```

**실행 결과**

```text
*p = 10
*p = 20
p == &b: 1
a = 10, b = 99
```

- 처음에 `p`는 `a`를 가리키므로 `*p`는 10입니다.
- `*pp = &b;`는 `pp`가 가리키는 칸, 곧 `p`에 `b`의 주소를 넣습니다. 코드에 `p = &b;`라고 쓴 것과 같은 결과입니다. 이제 `*p`는 20입니다.
- 그 뒤의 `**pp = 99;`는 `p`가 지금 가리키는 `b`를 바꿉니다. `a`는 10 그대로입니다.

`*pp = &b;` 전후의 그림은 다음과 같습니다.

```text
[전]   pp ----> p ----> a (10)
                         b (20)

[후]   pp ----> p       a (10)
                  \
                   ---> b (20)
```

이중 포인터 `pp`로 바꿀 수 있는 것은 세 가지이고, 별표 개수로 구분합니다.

| 문장 | 바뀌는 칸 | 결과 |
|---|---|---|
| `**pp = 값;` | `num` 같은 끝의 `int` | 값이 바뀜 |
| `*pp = 주소;` | `p` | `p`가 다른 곳을 가리킴 |
| `pp = 주소;` | `pp` 자신 | `pp`가 다른 포인터를 가리킴 |

### 17-6 함수 안에서 포인터를 바꾸지 못하는 이유

이중 포인터가 꼭 필요한 곳은 함수입니다. 포인터 `p`가 `a`를 가리키고 있을 때, 함수를 불러서 `p`가 `b`를 가리키도록 바꾸고 싶다고 해 봅니다. 먼저 포인터를 그대로 넘기는 방법을 시도합니다.

```c
#include <stdio.h>

void retarget(int *q, int *next)
{
    q = next;
    printf("retarget 안: *q = %d\n", *q);
}

int main(void)
{
    int a = 10;
    int b = 20;
    int *p = &a;

    retarget(p, &b);
    printf("main: *p = %d\n", *p);
    return 0;
}
```

**실행 결과**

```text
retarget 안: *q = 20
main: *p = 10
```

함수 안에서는 `q`가 `b`를 가리켰는데, `main`의 `p`는 여전히 `a`를 가리킵니다. 함수에 인자를 넘기면 **값이 복사**되기 때문입니다. `retarget(p, &b)`에서 복사되는 값은 `p`에 든 주소, 곧 `a`의 주소입니다. `q`는 `p`와 같은 주소를 담은 **다른 칸**일 뿐입니다.

```text
[1] retarget(p, &b) 호출: p에 든 값(a의 주소)이 q에 복사됩니다.

    main                          retarget
    +---+---------+               +---+---------+
    | p | a의 주소 |  -- 복사 -->   | q | a의 주소 |
    +---+---------+               +---+---------+

[2] q = next 실행: 바뀌는 것은 q의 칸뿐입니다.

    +---+---------+               +---+---------+
    | p | a의 주소 |               | q | b의 주소 |
    +---+---------+               +---+---------+

[3] retarget이 끝나면 q는 사라지고, p는 a의 주소 그대로입니다.

    +---+---------+
    | p | a의 주소 |
    +---+---------+
```

함수 안에서 `int` 매개변수를 바꿔도 `main`의 `int` 변수가 그대로였던 것과 똑같은 일입니다. 복사된 값이 정수가 아니라 주소라는 점만 다릅니다.

`main`의 `int` 변수를 함수에서 바꾸려면 그 변수의 **주소**를 넘겨야 했습니다. 포인터 변수도 똑같습니다. `main`의 `p`를 바꾸려면 `p`의 주소 `&p`를 넘겨야 하고, `&p`의 자료형이 `int **`이므로 매개변수도 `int **`가 됩니다.

| 함수에서 바꾸고 싶은 것 | 넘기는 인자 | 매개변수 | 함수 안에서 쓰는 문장 |
|---|---|---|---|
| `int num` | `&num` | `int *q` | `*q = 값;` |
| `int *p` | `&p` | `int **pp` | `*pp = 주소;` |

### 17-7 이중 포인터 매개변수로 포인터 바꾸기

`retarget`이 `p`의 주소를 받도록 고칩니다.

```c
#include <stdio.h>

void retarget(int **pp, int *next)
{
    *pp = next;
}

int main(void)
{
    int a = 10;
    int b = 20;
    int *p = &a;

    printf("호출 전: *p = %d\n", *p);
    retarget(&p, &b);
    printf("호출 후: *p = %d\n", *p);
    printf("p == &b: %d\n", p == &b);
    return 0;
}
```

**실행 결과**

```text
호출 전: *p = 10
호출 후: *p = 20
p == &b: 1
```

이번에는 `main`의 `p`가 바뀌었습니다. `pp`에는 `p`의 주소가 들어 있으므로, `*pp`는 `main`의 `p` 칸 그 자체입니다. `*pp = next;`는 그 칸에 `b`의 주소를 넣습니다.

```text
[1] retarget(&p, &b) 호출: p의 주소가 pp에 복사됩니다.

    main                              retarget
    +---+---------+                   +----+---------+
    | p | a의 주소 |  <---- 가리킴 ---- | pp | p의 주소 |
    +---+---------+                   +----+---------+

[2] *pp = next 실행: pp가 가리키는 칸, 곧 main의 p가 바뀝니다.

    +---+---------+                   +----+---------+
    | p | b의 주소 |  <---- 가리킴 ---- | pp | p의 주소 |
    +---+---------+                   +----+---------+

[3] retarget이 끝나 pp는 사라져도, p는 b의 주소를 간직합니다.
```

호출할 때 `&`를 빠뜨려 `retarget(p, &b);`라고 쓰면 `int *`를 `int **` 자리에 넘기게 됩니다. Visual Studio는 경고 C4047과 C4024를 보여 줍니다. C4024는 "매개변수와 인자의 자료형이 다르다"는 뜻입니다. 이 경고를 무시하고 실행하면 함수가 `a`의 칸을 포인터 칸으로 여기고 덮어쓰므로 엉뚱한 결과가 나옵니다.

함수 안에서 별표를 몇 개 쓰느냐에 따라 바뀌는 대상이 달라집니다. 위 프로그램의 `*pp = next;` 자리에 다른 문장을 넣었을 때 호출 뒤의 결과를 비교하면 다음과 같습니다.

| 함수 안의 문장 | 바뀌는 칸 | 호출 뒤 `a` | 호출 뒤 `b` | 호출 뒤 `p`가 가리키는 것 |
|---|---|---|---|---|
| `*pp = next;` | `main`의 `p` | 10 | 20 | `b` |
| `**pp = *next;` | `p`가 가리키던 `a` | 20 | 20 | `a` |

두 번째 줄은 `b`의 값 20을 `a`에 복사했을 뿐, `p`는 여전히 `a`를 가리킵니다. 출력되는 `*p`는 둘 다 20이지만 일어난 일은 전혀 다릅니다.

인자와 매개변수의 짝을 정리하면 다음과 같습니다.

| 호출 | 매개변수 | 함수가 바꿀 수 있는 `main`의 변수 |
|---|---|---|
| `f(num)` | `int n` | 없음. 복사본만 바뀜 |
| `f(&num)` | `int *q` | `num` (`*q = 값;`) |
| `f(p)` | `int *q` | `p`가 가리키는 `num` (`*q = 값;`). `p` 자신은 못 바꿈 |
| `f(&p)` | `int **pp` | `p` (`*pp = 주소;`)와 `num` (`**pp = 값;`) |

### 17-8 찾은 위치를 이중 포인터로 돌려주기

함수가 결과를 여러 개 내놓아야 할 때, 결과를 담을 변수의 주소를 받아서 그 칸에 써 주는 방법을 썼습니다. 결과가 **주소**일 때도 같은 방법을 씁니다. 결과를 담을 포인터 변수의 주소를 받으므로 매개변수는 이중 포인터가 됩니다.

아래 함수 `find_value`는 배열에서 `target`과 같은 값을 찾습니다. 찾으면 그 칸의 주소를 `*out`에 넣고 1을 돌려주며, 못 찾으면 0을 돌려줍니다. 반환값으로는 "찾았는지"를, `*out`으로는 "어디에서 찾았는지"를 알려 주는 것입니다.

```c
#include <stdio.h>

int find_value(int *arr, int n, int target, int **out)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (arr[i] == target)
        {
            *out = &arr[i];
            return 1;
        }
    }
    return 0;
}

int main(void)
{
    int hp[5] = {30, 0, 75, 0, 50};
    int *found = NULL;
    int i;

    if (find_value(hp, 5, 0, &found))
    {
        printf("0을 찾았습니다. 그 칸을 100으로 바꿉니다.\n");
        *found = 100;
    }

    for (i = 0; i < 5; i++)
    {
        printf("%d ", hp[i]);
    }
    printf("\n");

    found = NULL;
    if (find_value(hp, 5, 999, &found) == 0)
    {
        printf("999는 없습니다. found == NULL: %d\n", found == NULL);
    }
    return 0;
}
```

**실행 결과**

```text
0을 찾았습니다. 그 칸을 100으로 바꿉니다.
30 100 75 0 50
999는 없습니다. found == NULL: 1
```

- 첫 번째 호출에서 `hp[1]`이 0이므로 `*out = &hp[1];`이 실행되어 `main`의 `found`가 `hp[1]`을 가리킵니다.
- `*found = 100;`은 `found`가 가리키는 `hp[1]`을 바꿉니다. 출력에서 두 번째 값만 100이 되었고, 같은 0이라도 뒤에 있는 `hp[3]`은 그대로입니다. 함수가 처음 찾은 칸에서 `return 1;`로 끝났기 때문입니다.
- 두 번째 호출에서는 999를 찾지 못해 `*out`에 아무것도 넣지 않았으므로 `found`는 호출 전에 넣어 둔 `NULL` 그대로입니다. 그래서 포인터를 쓰기 전에 반환값이나 `NULL`을 꼭 확인합니다.

```text
find_value(hp, 5, 0, &found) 이 끝난 뒤

  found                     hp
  +-------------+          +----+----+----+----+----+
  | hp[1]의 주소 | ------>  | 30 |  0 | 75 |  0 | 50 |
  +-------------+          +----+----+----+----+----+
                                  [1]
```

`*out = &arr[i];`에서 `arr[i]`는 `main`의 배열 `hp`의 칸이므로, 함수가 끝난 뒤에도 그 주소는 안전하게 쓸 수 있습니다. 반대로 함수 안에서 만든 지역 변수의 주소를 `*out`에 넣으면, 함수가 끝나는 순간 그 칸이 사라지므로 `main`에서 쓰면 안 됩니다. 함수의 지역 변수 주소를 반환하면 안 되는 것과 같은 이유입니다.

### 17-9 포인터를 NULL로 되돌리기: 공격 대상 고르기

게임에서 "지금 공격할 대상"을 포인터로 들고 있는 경우를 생각해 봅니다. 대상이 없으면 `NULL`, 대상을 고르면 그 몬스터의 HP 칸을 가리킵니다. 대상을 고르는 함수와 대상을 비우는 함수는 `main`의 포인터 변수를 바꿔야 하므로 이중 포인터를 받습니다. 공격하는 함수는 포인터가 가리키는 HP만 바꾸므로 보통 포인터를 받습니다.

```c
#include <stdio.h>

void select_target(int **target, int *monster)
{
    *target = monster;
}

void clear_target(int **target)
{
    *target = NULL;
}

void attack(int *target, int damage)
{
    if (target == NULL)
    {
        printf("대상이 없습니다.\n");
        return;
    }
    *target = *target - damage;
    printf("공격! 남은 HP: %d\n", *target);
}

int main(void)
{
    int slime = 30;
    int goblin = 50;
    int *target = NULL;

    attack(target, 10);
    select_target(&target, &slime);
    attack(target, 10);
    select_target(&target, &goblin);
    attack(target, 15);
    clear_target(&target);
    attack(target, 10);

    printf("slime: %d, goblin: %d\n", slime, goblin);
    return 0;
}
```

**실행 결과**

```text
대상이 없습니다.
공격! 남은 HP: 20
공격! 남은 HP: 35
대상이 없습니다.
slime: 20, goblin: 35
```

`target`이 가리키는 곳이 어떻게 바뀌는지 따라가 봅니다.

| 문장 | `target`이 가리키는 것 | 출력 |
|---|---|---|
| `attack(target, 10);` | 없음 (`NULL`) | 대상이 없습니다. |
| `select_target(&target, &slime);` | `slime` | |
| `attack(target, 10);` | `slime` | 공격! 남은 HP: 20 |
| `select_target(&target, &goblin);` | `goblin` | |
| `attack(target, 15);` | `goblin` | 공격! 남은 HP: 35 |
| `clear_target(&target);` | 없음 (`NULL`) | |
| `attack(target, 10);` | 없음 (`NULL`) | 대상이 없습니다. |

함수마다 받는 자료형이 다른 이유는 바꾸는 대상이 다르기 때문입니다.

| 함수 | 바꾸는 것 | 매개변수 | 호출 |
|---|---|---|---|
| `select_target`, `clear_target` | `main`의 포인터 `target` | `int **` | `&target` |
| `attack` | `target`이 가리키는 HP | `int *` | `target` |

### 17-10 문자열 위치를 옮기는 함수

`const char *` 포인터로 문자열을 한 글자씩 훑을 수 있었습니다. 포인터에 1을 더하면 `char` 한 칸(1바이트) 뒤를 가리킵니다. 이번에는 "앞쪽의 공백을 건너뛰고 첫 글자를 가리키게 하는" 일을 함수에 맡깁니다. 함수가 `main`의 포인터를 앞으로 옮겨야 하므로 매개변수는 `const char **`입니다.

```c
#include <stdio.h>

void skip_spaces(const char **pos)
{
    while (**pos == ' ')
    {
        (*pos)++;
    }
}

int main(void)
{
    const char *text = "   hello";

    printf("[%s]\n", text);
    skip_spaces(&text);
    printf("[%s]\n", text);
    return 0;
}
```

**실행 결과**

```text
[   hello]
[hello]
```

`%s`는 넘겨받은 주소부터 `'\0'`까지 출력합니다. 호출 전의 `text`는 첫 공백을 가리키므로 공백 세 개가 함께 출력되고, 호출 뒤의 `text`는 `h`를 가리키므로 `hello`만 출력됩니다. 문자열의 글자는 하나도 바뀌지 않았고, `text`가 가리키는 위치만 바뀌었습니다.

함수 안의 식은 다음과 같은 뜻입니다.

| 식 | 자료형 | 뜻 |
|---|---|---|
| `pos` | `const char **` | `main`의 `text`의 주소 |
| `*pos` | `const char *` | `main`의 `text` 그 자체 |
| `**pos` | `const char` | `text`가 지금 가리키는 글자 |
| `(*pos)++` | | `text`를 한 글자 뒤로 옮김 |

문자열 `"   hello"`는 인덱스 0, 1, 2가 공백, 3부터 7까지가 `hello`, 8이 `'\0'`입니다. 반복이 진행되는 모습은 다음과 같습니다.

| 검사 횟수 | `text`가 가리키는 인덱스 | `**pos` | 동작 |
|---|---|---|---|
| 1 | 0 | `' '` | 한 칸 이동 |
| 2 | 1 | `' '` | 한 칸 이동 |
| 3 | 2 | `' '` | 한 칸 이동 |
| 4 | 3 | `'h'` | 반복 끝 |

여기서도 괄호가 중요합니다. `(*pos)++`를 `*pos++`로 쓰면 `*(pos++)`가 되어, `main`의 `text`가 아니라 함수의 매개변수 `pos`가 옮겨집니다. 그러면 `pos`는 `text` 옆의 엉뚱한 메모리를 가리키고, 다음 `**pos`가 의미 없는 위치를 읽게 됩니다.

매개변수의 `const`는 "가리키는 **글자**를 바꾸지 않는다"는 뜻이지 포인터를 옮기지 못한다는 뜻이 아닙니다. 그래서 `(*pos)++`는 되지만, 함수 안에서 `**pos = 'x';`처럼 글자를 바꾸려 하면 Visual Studio가 오류 C2166("l-value가 const 개체를 지정합니다")을 보여 줍니다. 문자열 리터럴은 바꿀 수 없는 글자들이므로 `const`가 이런 실수를 빌드 단계에서 막아 줍니다.

### 17-11 문자열 포인터 배열 다시 보기

포인터를 여러 개 담는 배열이 포인터 배열이었습니다. 그중 가장 많이 쓰는 것이 문자열 리터럴의 주소를 담는 `const char *` 배열입니다. 게임의 직업 이름 목록을 만들어 봅니다.

```c
#include <stdio.h>

int main(void)
{
    const char *jobs[4] = {"Warrior", "Mage", "Archer", "Necromancer"};
    int i;

    for (i = 0; i < 4; i++)
    {
        printf("%d: %s (첫 글자 %c)\n", i, jobs[i], jobs[i][0]);
    }
    printf("sizeof(jobs)    = %zu\n", sizeof(jobs));
    printf("sizeof(jobs[0]) = %zu\n", sizeof(jobs[0]));
    return 0;
}
```

**실행 결과**

```text
0: Warrior (첫 글자 W)
1: Mage (첫 글자 M)
2: Archer (첫 글자 A)
3: Necromancer (첫 글자 N)
sizeof(jobs)    = 32
sizeof(jobs[0]) = 8
```

- `jobs[i]`는 `const char *`, 곧 i번째 문자열의 시작 주소입니다. `%s`에 넘기면 그 문자열이 출력됩니다.
- `jobs[i][0]`은 그 주소에서 0번째 글자입니다. 자료형은 `const char`이므로 `%c`로 출력합니다.
- `sizeof(jobs)`는 32입니다. 문자열의 길이와 상관없이 `jobs`에는 8바이트짜리 포인터 4개만 들어 있기 때문입니다.

메모리 그림으로 보면 `jobs`에는 글자가 아니라 화살표만 들어 있습니다. 글자들은 문자열 리터럴이 저장된 다른 곳에 있습니다.

```text
 jobs (const char * 4칸, 32바이트)
 +-----+
 | [0] | ---> | W | a | r | r | i | o | r | \0 |
 +-----+
 | [1] | ---> | M | a | g | e | \0 |
 +-----+
 | [2] | ---> | A | r | c | h | e | r | \0 |
 +-----+
 | [3] | ---> | N | e | c | r | o | m | a | n | c | e | r | \0 |
 +-----+
```

**2차원 `char` 배열과 비교**

같은 이름 목록을 2차원 `char` 배열로도 만들 수 있습니다. 2차원 배열은 모든 행의 길이가 같아야 하므로, 가장 긴 `"Necromancer"`(11글자 + `'\0'`)에 맞춰 행마다 12칸을 잡아야 합니다.

```c
#include <stdio.h>

int main(void)
{
    const char *jobs[4] = {"Warrior", "Mage", "Archer", "Necromancer"};
    char names[4][12] = {"Warrior", "Mage", "Archer", "Necromancer"};

    printf("sizeof(jobs)  = %zu\n", sizeof(jobs));
    printf("sizeof(names) = %zu\n", sizeof(names));

    names[1][0] = 'P';
    printf("names[1] = %s\n", names[1]);
    return 0;
}
```

**실행 결과**

```text
sizeof(jobs)  = 32
sizeof(names) = 48
names[1] = Page
```

`names`는 12칸짜리 행 4개, 48바이트이고 글자들이 배열 안에 직접 들어 있습니다. 짧은 이름의 행은 남는 칸이 `'\0'`으로 채워집니다.

```text
 names (char 4행 12열, 48바이트)
       0   1   2   3   4   5   6   7   8   9  10  11
 [0]   W   a   r   r   i   o   r  \0  \0  \0  \0  \0
 [1]   P   a   g   e  \0  \0  \0  \0  \0  \0  \0  \0     <- M을 P로 바꿈
 [2]   A   r   c   h   e   r  \0  \0  \0  \0  \0  \0
 [3]   N   e   c   r   o   m   a   n   c   e   r  \0
```

글자가 배열 안에 있으므로 `names[1][0] = 'P';`로 글자를 바꿀 수 있습니다. 같은 일을 `jobs[1][0] = 'P';`로 하면 `jobs[1]`이 가리키는 것이 바꿀 수 없는 문자열 리터럴이라서 오류 C2166이 납니다.

| | `const char *jobs[4]` | `char names[4][12]` |
|---|---|---|
| 배열에 든 것 | 문자열의 주소 4개 | 글자 48개 |
| 크기 | 32바이트 (글자는 따로 저장) | 48바이트 |
| 행의 길이 | 문자열마다 다름 | 모두 12칸 |
| 글자 바꾸기 | 안 됨 (리터럴) | 됨 |
| 두 이름 순서 바꾸기 | 주소 두 개만 맞바꿈 | 글자를 칸마다 옮겨야 함 |

이름을 정해 두고 읽기만 하는 목록에는 포인터 배열이 알맞고, 이름을 입력받거나 글자를 고쳐야 하면 2차원 `char` 배열이 알맞습니다.

### 17-12 포인터 배열의 이름은 이중 포인터

배열의 이름은 첫 번째 원소의 주소였습니다. `int a[5]`의 원소는 `int`이므로 `a`는 `int *`처럼 쓰였습니다. 같은 규칙을 `jobs`에 적용하면 다음과 같습니다.

- `jobs`의 원소 `jobs[0]`의 자료형은 `const char *`입니다.
- 그 원소의 주소 `&jobs[0]`의 자료형은 별표가 하나 늘어난 `const char **`입니다.
- 따라서 배열 이름 `jobs`는 `const char **` 변수에 담을 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    const char *jobs[4] = {"Warrior", "Mage", "Archer", "Necromancer"};
    const char **p = jobs;

    printf("%s\n", *p);
    printf("%c\n", **p);
    printf("%s\n", *(p + 1));
    printf("%s\n", p[2]);
    printf("%c\n", p[3][0]);
    printf("%c\n", *(*(p + 3) + 1));
    return 0;
}
```

**실행 결과**

```text
Warrior
W
Mage
Archer
N
e
```

각 식을 하나씩 풀어 보면 다음과 같습니다.

| 식 | 자료형 | 뜻 | 결과 |
|---|---|---|---|
| `p` | `const char **` | `jobs[0]` 칸의 주소 | |
| `*p` | `const char *` | `jobs[0]`, 곧 `"Warrior"`의 주소 | `Warrior` |
| `**p` | `const char` | `"Warrior"`의 첫 글자 | `W` |
| `*(p + 1)` | `const char *` | `jobs[1]` | `Mage` |
| `p[2]` | `const char *` | `*(p + 2)`와 같음, `jobs[2]` | `Archer` |
| `p[3][0]` | `const char` | `jobs[3]`의 0번째 글자 | `N` |
| `*(*(p + 3) + 1)` | `const char` | `jobs[3]`의 1번째 글자 | `e` |

`p + 1`은 주소에 1이 아니라 `const char *` 하나의 크기인 8을 더합니다. 포인터에 정수를 더하면 가리키는 자료형의 크기만큼 움직이기 때문입니다. 그래서 `p + 1`은 정확히 다음 원소 `jobs[1]` 칸을 가리킵니다.

```text
   p                jobs
  +-------+        +-----+
  | jobs  | -----> | [0] | ---> "Warrior"        <- p + 0
  | [0]의 |        +-----+
  | 주소  |        | [1] | ---> "Mage"           <- p + 1 (8바이트 뒤)
  +-------+        +-----+
                   | [2] | ---> "Archer"         <- p + 2 (16바이트 뒤)
                   +-----+
                   | [3] | ---> "Necromancer"    <- p + 3 (24바이트 뒤)
                   +-----+
```

### 17-13 문자열 포인터 배열을 함수에 넘기기

배열을 함수에 넘기면 첫 원소의 주소가 넘어가고, 함수는 배열의 길이를 모르므로 길이를 따로 넘겼습니다. 문자열 포인터 배열도 같습니다. 넘어가는 것이 `const char **`이므로 매개변수를 `const char **`로 적습니다.

```c
#include <stdio.h>

void print_list(const char **list, int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%d. %s\n", i + 1, list[i]);
    }
}

int main(void)
{
    const char *jobs[] = {"Warrior", "Mage", "Archer", "Necromancer"};
    int count = sizeof(jobs) / sizeof(jobs[0]);

    printf("직업 %d개\n", count);
    print_list(jobs, count);
    return 0;
}
```

**실행 결과**

```text
직업 4개
1. Warrior
2. Mage
3. Archer
4. Necromancer
```

- `jobs[]`처럼 크기를 비워 두면 초기화한 문자열 수만큼, 곧 4칸이 만들어집니다.
- `sizeof(jobs) / sizeof(jobs[0])`은 32 / 8 = 4입니다. 이 계산은 배열이 선언된 `main`에서만 맞습니다. 함수 안의 `list`는 포인터 하나라서 `sizeof(list)`가 8입니다. 그래서 개수를 `count`로 계산해 넘깁니다.
- 함수 안의 `list[i]`는 `main`의 `jobs[i]`와 같은 칸입니다.

매개변수는 `const char *list[]`로 적어도 뜻이 같습니다. `int arr[]`와 `int *arr`가 같은 뜻이었던 것처럼, `const char *list[]`도 `const char **list`와 같습니다. 배열을 받는다는 것을 강조하고 싶을 때는 `[]` 모양을, 포인터로 다룬다는 것을 강조하고 싶을 때는 `**` 모양을 씁니다.

### 17-14 문자열 포인터 맞바꾸기와 목록 뒤집기

두 정수 변수의 값을 맞바꾸는 함수는 두 변수의 주소를 `int *`로 받았습니다. 두 문자열 포인터 변수를 맞바꾸려면 두 포인터 변수의 주소를 받아야 하므로, 매개변수는 `const char **` 두 개입니다.

```c
#include <stdio.h>

void swap_str(const char **a, const char **b)
{
    const char *temp = *a;
    *a = *b;
    *b = temp;
}

void print_list(const char **list, int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%s ", list[i]);
    }
    printf("\n");
}

int main(void)
{
    const char *jobs[4] = {"Warrior", "Mage", "Archer", "Necromancer"};

    print_list(jobs, 4);
    swap_str(&jobs[0], &jobs[3]);
    print_list(jobs, 4);
    return 0;
}
```

**실행 결과**

```text
Warrior Mage Archer Necromancer
Necromancer Mage Archer Warrior
```

`&jobs[0]`은 `jobs[0]` 칸의 주소이므로 자료형이 `const char **`입니다. 함수는 `*a`와 `*b`, 곧 `jobs[0]`과 `jobs[3]` 칸에 든 주소를 맞바꿉니다. 글자는 한 글자도 옮겨지지 않았고, 화살표 두 개만 바뀌었습니다.

```text
[전]  jobs[0] ---> "Warrior"          [후]  jobs[0] ---> "Necromancer"
      jobs[3] ---> "Necromancer"            jobs[3] ---> "Warrior"
```

`temp`의 자료형은 `const char *`입니다. 맞바꾸는 대상이 `const char *` 값이므로 잠시 담아 둘 칸도 같은 자료형이어야 합니다. 정수를 맞바꿀 때 `int temp`를 쓴 것과 같은 원리입니다.

`swap_str`을 반복문에서 쓰면 목록 전체를 뒤집을 수 있습니다. 앞의 i번째와 뒤의 i번째를 맞바꾸는 일을 목록의 절반까지 반복합니다.

```c
#include <stdio.h>

void swap_str(const char **a, const char **b)
{
    const char *temp = *a;
    *a = *b;
    *b = temp;
}

void reverse_list(const char **list, int n)
{
    int i;
    for (i = 0; i < n / 2; i++)
    {
        swap_str(&list[i], &list[n - 1 - i]);
    }
}

int main(void)
{
    const char *monsters[5] = {"Slime", "Goblin", "Orc", "Dragon", "Golem"};
    int i;

    reverse_list(monsters, 5);
    for (i = 0; i < 5; i++)
    {
        printf("%s\n", monsters[i]);
    }
    return 0;
}
```

**실행 결과**

```text
Golem
Dragon
Orc
Goblin
Slime
```

`n`이 5이므로 `n / 2`는 2이고, 반복은 두 번입니다.

| i | 맞바꾸는 칸 | 결과 |
|---|---|---|
| 처음 | | Slime Goblin Orc Dragon Golem |
| 0 | `list[0]`과 `list[4]` | Golem Goblin Orc Dragon Slime |
| 1 | `list[1]`과 `list[3]` | Golem Dragon Orc Goblin Slime |

가운데 `list[2]`의 `"Orc"`는 자기 자리 그대로입니다. `reverse_list`가 받는 `list`도 `main`의 배열 `monsters`의 첫 원소 주소이므로, `list[i]` 칸을 바꾸면 `monsters[i]`가 바뀝니다.

### 17-15 조건에 맞는 문자열 찾아 돌려주기

17-8의 `find_value`처럼, 문자열 목록에서 조건에 맞는 문자열을 찾아 그 주소를 돌려줄 수 있습니다. 결과가 `const char *`이므로 결과를 받을 매개변수는 `const char **`입니다. 아래 함수는 첫 글자가 `initial`인 직업을 찾습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int find_by_initial(const char **list, int n, char initial, const char **out)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (list[i][0] == initial)
        {
            *out = list[i];
            return 1;
        }
    }
    return 0;
}

int main(void)
{
    const char *jobs[4] = {"Warrior", "Mage", "Archer", "Necromancer"};
    const char *picked = NULL;
    char key;

    printf("직업의 첫 글자: ");
    scanf(" %c", &key);

    if (find_by_initial(jobs, 4, key, &picked))
    {
        printf("선택한 직업: %s\n", picked);
    }
    else
    {
        printf("%c로 시작하는 직업이 없습니다.\n", key);
    }
    return 0;
}
```

**실행 결과** (`M`을 입력한 경우)

```text
직업의 첫 글자: M
선택한 직업: Mage
```

**실행 결과** (`Z`를 입력한 경우)

```text
직업의 첫 글자: Z
Z로 시작하는 직업이 없습니다.
```

같은 함수 안에 `const char **`가 두 번 나오지만 하는 일이 다릅니다.

| 매개변수 | 받는 인자 | 가리키는 것 | 함수 안에서 하는 일 |
|---|---|---|---|
| `list` | `jobs` | 배열 `jobs`의 첫 칸 | `list[i]`로 목록을 읽음 |
| `out` | `&picked` | `main`의 변수 `picked` | `*out = ...`으로 결과를 써 줌 |

`*out = list[i];`는 문자열을 복사하는 것이 아니라 주소 하나를 넣는 것입니다. `M`을 입력하면 `picked`는 `jobs[1]`과 같은 주소, 곧 `"Mage"`가 저장된 곳을 가리킵니다.

## 연습문제

### 쉬움

#### 1. 이중 포인터로 값 읽기

`int num = 7;`, `num`을 가리키는 `int *p`, `p`를 가리키는 `int **pp`를 만드세요. `num`, `*p`, `**pp`를 한 줄에 출력합니다.

입력: 없음

출력 예:

```text
7 7 7
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int num = 7;
    int *p = &num;
    int **pp = &p;

    printf("%d %d %d\n", num, *p, **pp);
    return 0;
}
```

`pp`는 `p`를, `p`는 `num`을 가리키므로 `**pp`는 화살표를 두 번 따라가 `num`의 값 7을 읽습니다.

</details>

#### 2. 이중 포인터로 값 바꾸기

`int num = 1;`을 만들고 `int *p`, `int **pp`로 연결하세요. `num`에 직접 대입하지 말고 `**pp`만 써서 `num`을 100으로 바꾼 뒤 `num`을 출력합니다.

입력: 없음

출력 예:

```text
100
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int num = 1;
    int *p = &num;
    int **pp = &p;

    **pp = 100;
    printf("%d\n", num);
    return 0;
}
```

`**pp`는 `num` 칸 그 자체이므로 `**pp = 100;`은 `num = 100;`과 같은 결과입니다.

</details>

#### 3. 식마다 다른 크기

`char c = 'A';`, `c`를 가리키는 `char *p`, `p`를 가리키는 `char **pp`를 만드세요. `sizeof(pp)`, `sizeof(*pp)`, `sizeof(**pp)`를 한 줄에 출력하고, 다음 줄에 `**pp`를 문자로 출력합니다.

입력: 없음

출력 예:

```text
8 8 1
A
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char c = 'A';
    char *p = &c;
    char **pp = &p;

    printf("%zu %zu %zu\n", sizeof(pp), sizeof(*pp), sizeof(**pp));
    printf("%c\n", **pp);
    return 0;
}
```

`pp`(`char **`)와 `*pp`(`char *`)는 포인터라서 8바이트이고, `**pp`는 `char`라서 1바이트입니다.

</details>

#### 4. 같은 주소인지 확인하기

`int num = 5;`, `int *p = &num;`, `int **pp = &p;`를 만들고, `pp == &p`와 `*pp == &num`의 결과를 출력하세요.

입력: 없음

출력 예:

```text
pp == &p: 1
*pp == &num: 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int num = 5;
    int *p = &num;
    int **pp = &p;

    printf("pp == &p: %d\n", pp == &p);
    printf("*pp == &num: %d\n", *pp == &num);
    return 0;
}
```

`pp`에는 `p`의 주소가, `*pp`(곧 `p`)에는 `num`의 주소가 들어 있으므로 두 비교가 모두 참(1)입니다.

</details>

#### 5. `*pp`로 입력받기

`int num = 0;`, `int *p = &num;`, `int **pp = &p;`를 만드세요. `scanf`에 `&num`이나 `p`를 쓰지 말고 `*pp`를 넘겨 정수를 입력받은 뒤 `num`을 출력합니다.

입력 예:

```text
42
```

출력 예:

```text
num = 42
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int num = 0;
    int *p = &num;
    int **pp = &p;

    scanf("%d", *pp);
    printf("num = %d\n", num);
    return 0;
}
```

`scanf`의 `%d`에는 값을 넣을 `int` 칸의 주소를 넘깁니다. `*pp`는 `p`의 값, 곧 `num`의 주소이므로 `&num`을 넘긴 것과 같습니다.

</details>

#### 6. 두 변수를 번갈아 가리키기

`int a = 3;`, `int b = 8;`, `int *p = &a;`, `int **pp = &p;`를 만드세요. `**pp`를 출력하고, `*pp`에 `b`의 주소를 넣은 뒤 `**pp`를 다시 출력합니다.

입력: 없음

출력 예:

```text
3
8
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a = 3;
    int b = 8;
    int *p = &a;
    int **pp = &p;

    printf("%d\n", **pp);
    *pp = &b;
    printf("%d\n", **pp);
    return 0;
}
```

`*pp = &b;`는 `p`가 `b`를 가리키게 바꿉니다. 그래서 두 번째 `**pp`는 `b`의 값 8입니다.

</details>

#### 7. `**pp`로 1 늘리기

정수 하나를 입력받아 `num`에 넣고, `int *p`, `int **pp`로 연결하세요. `(**pp)++`로 `num`을 1 늘린 뒤 `num`을 출력합니다.

입력 예:

```text
9
```

출력 예:

```text
10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int num;
    int *p = &num;
    int **pp = &p;

    scanf("%d", &num);
    (**pp)++;
    printf("%d\n", num);
    return 0;
}
```

괄호를 빼고 `**pp++;`로 쓰면 `**(pp++)`가 되어 `num`이 아니라 `pp`가 다음 칸으로 옮겨지고, `num`은 9 그대로입니다.

</details>

#### 8. 함수로 포인터 바꾸기

`int a = 5;`, `int b = 9;`, `int *p = &a;`가 있습니다. 함수 `void point_to(int **pp, int *target)`을 만들어 `p`가 `b`를 가리키게 바꾸세요. 호출 전과 후에 `*p`를 출력합니다.

입력: 없음

출력 예:

```text
5
9
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void point_to(int **pp, int *target)
{
    *pp = target;
}

int main(void)
{
    int a = 5;
    int b = 9;
    int *p = &a;

    printf("%d\n", *p);
    point_to(&p, &b);
    printf("%d\n", *p);
    return 0;
}
```

`main`의 `p`를 바꾸려면 `p`의 주소 `&p`를 넘기고, 함수 안에서 `*pp`에 새 주소를 넣습니다.

</details>

#### 9. 함수로 포인터 비우기

포인터를 `NULL`로 만드는 함수 `void reset(int **pp)`를 만드세요. `int num = 3;`, `int *p = &num;`에서 `*p`를 출력하고, `reset(&p);`를 호출한 뒤 `p`가 `NULL`이면 `p는 NULL입니다.`를 출력합니다.

입력: 없음

출력 예:

```text
3
p는 NULL입니다.
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void reset(int **pp)
{
    *pp = NULL;
}

int main(void)
{
    int num = 3;
    int *p = &num;

    printf("%d\n", *p);
    reset(&p);
    if (p == NULL)
    {
        printf("p는 NULL입니다.\n");
    }
    return 0;
}
```

`reset` 안의 `*pp`는 `main`의 `p` 칸이므로 `*pp = NULL;`이 `p`를 `NULL`로 바꿉니다. `num`은 3 그대로입니다.

</details>

#### 10. 문자열 포인터 바꾸기

`const char *msg = "Before";`가 있습니다. 함수 `void set_text(const char **p)`를 만들어 `msg`가 `"After"`를 가리키게 바꾸세요. 호출 전과 후에 `msg`를 출력합니다.

입력: 없음

출력 예:

```text
Before
After
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void set_text(const char **p)
{
    *p = "After";
}

int main(void)
{
    const char *msg = "Before";

    printf("%s\n", msg);
    set_text(&msg);
    printf("%s\n", msg);
    return 0;
}
```

글자를 고친 것이 아니라, `msg`에 든 주소를 `"After"`가 저장된 곳의 주소로 바꾼 것입니다.

</details>

#### 11. 아이템 목록 출력하기

`const char *items[3] = {"Potion", "Sword", "Shield"};`를 만들고, 반복문으로 번호와 함께 출력하세요.

입력: 없음

출력 예:

```text
1. Potion
2. Sword
3. Shield
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *items[3] = {"Potion", "Sword", "Shield"};
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%d. %s\n", i + 1, items[i]);
    }
    return 0;
}
```

`items[i]`는 i번째 문자열의 주소이므로 `%s`로 출력합니다.

</details>

#### 12. 첫 글자 모으기

`const char *items[3] = {"Potion", "Bow", "Shield"};`에서 각 문자열의 첫 글자만 이어서 한 줄로 출력하세요.

입력: 없음

출력 예:

```text
PBS
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *items[3] = {"Potion", "Bow", "Shield"};
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%c", items[i][0]);
    }
    printf("\n");
    return 0;
}
```

`items[i]`는 문자열의 주소이고, 거기에 `[0]`을 붙이면 그 문자열의 0번째 글자입니다.

</details>

#### 13. 포인터 배열의 개수와 크기

`const char *days[7] = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};`의 원소 개수와 배열 전체 크기를 `sizeof`로 계산해 출력하세요.

입력: 없음

출력 예:

```text
7개, 56바이트
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *days[7] = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};

    printf("%zu개, %zu바이트\n", sizeof(days) / sizeof(days[0]), sizeof(days));
    return 0;
}
```

원소 하나는 `const char *`라서 8바이트이고, 7개이므로 56바이트입니다. 문자열의 글자 수는 배열 크기에 들어가지 않습니다.

</details>

#### 14. 이중 포인터를 옮기며 출력하기

`const char *items[3] = {"Potion", "Bow", "Shield"};`와 `const char **p = items;`를 만드세요. 반복문에서 `*p`를 출력하고 `p++`로 다음 칸으로 옮기는 일을 세 번 합니다. `items[i]`는 쓰지 않습니다.

입력: 없음

출력 예:

```text
Potion
Bow
Shield
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    const char *items[3] = {"Potion", "Bow", "Shield"};
    const char **p = items;
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%s\n", *p);
        p++;
    }
    return 0;
}
```

`p++`는 `const char *` 하나의 크기인 8바이트만큼 움직여 다음 원소를 가리킵니다.

</details>

#### 15. 두 문자열 포인터 맞바꾸기

`const char *first = "Red";`, `const char *second = "Blue";`가 있습니다. 함수 `void swap_str(const char **a, const char **b)`를 만들어 두 포인터를 맞바꾼 뒤 `first`와 `second`를 출력하세요.

입력: 없음

출력 예:

```text
Blue Red
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void swap_str(const char **a, const char **b)
{
    const char *temp = *a;
    *a = *b;
    *b = temp;
}

int main(void)
{
    const char *first = "Red";
    const char *second = "Blue";

    swap_str(&first, &second);
    printf("%s %s\n", first, second);
    return 0;
}
```

두 포인터 변수를 바꾸려면 두 변수의 주소 `&first`, `&second`를 넘깁니다. 임시 변수 `temp`는 맞바꿀 값과 같은 `const char *`입니다.

</details>

### 보통

#### 16. 가장 작은 칸 찾아 0으로 만들기

정수 5개를 입력받아 배열에 넣으세요. 함수 `void find_min(int *arr, int n, int **out)`은 가장 작은 값이 있는 칸의 주소를 `*out`에 넣습니다. 가장 작은 값이 여러 개면 앞쪽 칸을 고릅니다. `main`은 돌려받은 포인터로 그 칸을 0으로 바꾼 뒤 배열을 출력합니다.

입력 예:

```text
7 3 9 3 5
```

출력 예:

```text
7 0 9 3 5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void find_min(int *arr, int n, int **out)
{
    int i;
    *out = &arr[0];
    for (i = 1; i < n; i++)
    {
        if (arr[i] < **out)
        {
            *out = &arr[i];
        }
    }
}

int main(void)
{
    int a[5];
    int *min_p = NULL;
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }

    find_min(a, 5, &min_p);
    *min_p = 0;

    for (i = 0; i < 5; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

`**out`은 지금까지 찾은 가장 작은 값입니다. `a[3]`의 3은 `a[1]`의 3보다 작지 않으므로(`<`) 바뀌지 않고, 앞쪽 `a[1]`이 0이 됩니다.

</details>

#### 17. 최솟값과 최댓값 자리 바꾸기

정수 5개를 입력받아 배열에 넣으세요. 함수 `void find_min_max(int *arr, int n, int **min_out, int **max_out)`은 가장 작은 값의 칸 주소와 가장 큰 값의 칸 주소를 각각 돌려줍니다. `main`은 두 값을 출력한 뒤, 돌려받은 두 포인터로 두 칸의 값을 맞바꾸고 배열을 출력합니다.

입력 예:

```text
4 8 1 9 6
```

출력 예:

```text
최소: 1, 최대: 9
4 8 9 1 6
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void find_min_max(int *arr, int n, int **min_out, int **max_out)
{
    int i;
    *min_out = &arr[0];
    *max_out = &arr[0];
    for (i = 1; i < n; i++)
    {
        if (arr[i] < **min_out)
        {
            *min_out = &arr[i];
        }
        if (arr[i] > **max_out)
        {
            *max_out = &arr[i];
        }
    }
}

int main(void)
{
    int a[5];
    int *min_p = NULL;
    int *max_p = NULL;
    int temp;
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }

    find_min_max(a, 5, &min_p, &max_p);
    printf("최소: %d, 최대: %d\n", *min_p, *max_p);

    temp = *min_p;
    *min_p = *max_p;
    *max_p = temp;

    for (i = 0; i < 5; i++)
    {
        printf("%d ", a[i]);
    }
    printf("\n");
    return 0;
}
```

결과가 두 개이고 둘 다 주소이므로 `int **` 매개변수 두 개로 돌려받습니다. `min_p`는 `a[2]`, `max_p`는 `a[3]`을 가리키므로 두 칸의 값 1과 9가 맞바뀝니다.

</details>

#### 18. 공백 건너뛰고 첫 단어 길이 세기

`const char *text = "  hello world";`가 있습니다. 함수 `void skip_spaces(const char **pos)`로 `text`를 첫 글자로 옮긴 뒤 `[ ]` 안에 출력하세요. 그다음 함수 `int word_length(const char *s)`로 공백이나 `'\0'`이 나오기 전까지의 글자 수를 세어 출력합니다.

입력: 없음

출력 예:

```text
[hello world]
첫 단어 길이: 5
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void skip_spaces(const char **pos)
{
    while (**pos == ' ')
    {
        (*pos)++;
    }
}

int word_length(const char *s)
{
    int len = 0;
    while (s[len] != ' ' && s[len] != '\0')
    {
        len++;
    }
    return len;
}

int main(void)
{
    const char *text = "  hello world";

    skip_spaces(&text);
    printf("[%s]\n", text);
    printf("첫 단어 길이: %d\n", word_length(text));
    return 0;
}
```

`skip_spaces`는 `text` 자체를 옮겨야 하므로 `&text`를 받고, `word_length`는 글자를 읽기만 하므로 `text`를 그대로 받습니다.

</details>

#### 19. 목록 한 칸씩 돌리기

`const char *monsters[4] = {"Slime", "Goblin", "Orc", "Dragon"};`이 있습니다. 함수 `void rotate_left(const char **list, int n)`을 만들어 모든 원소를 한 칸씩 앞으로 당기고, 맨 앞의 원소는 맨 뒤로 보내세요. 호출 전과 후의 목록을 출력합니다.

입력: 없음

출력 예:

```text
Slime Goblin Orc Dragon
Goblin Orc Dragon Slime
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void rotate_left(const char **list, int n)
{
    const char *first = list[0];
    int i;
    for (i = 0; i < n - 1; i++)
    {
        list[i] = list[i + 1];
    }
    list[n - 1] = first;
}

void print_list(const char **list, int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%s ", list[i]);
    }
    printf("\n");
}

int main(void)
{
    const char *monsters[4] = {"Slime", "Goblin", "Orc", "Dragon"};

    print_list(monsters, 4);
    rotate_left(monsters, 4);
    print_list(monsters, 4);
    return 0;
}
```

맨 앞의 주소를 `first`에 먼저 담아 두지 않으면 당기는 동안 덮어써져 사라집니다. 옮겨지는 것은 문자열이 아니라 주소들입니다.

</details>

#### 20. 가장 긴 이름 찾기

`const char *items[4] = {"Potion", "Sword", "Elixir of Life", "Bow"};`가 있습니다. 문자열 길이를 세는 함수 `int str_len(const char *s)`를 직접 만들고, 함수 `int find_longest(const char **list, int n, const char **out)`은 가장 긴 문자열의 주소를 `*out`에 넣고 그 길이를 돌려주게 하세요. 길이가 같으면 앞의 것을 고릅니다.

입력: 없음

출력 예:

```text
가장 긴 이름: Elixir of Life (14글자)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int str_len(const char *s)
{
    int len = 0;
    while (s[len] != '\0')
    {
        len++;
    }
    return len;
}

int find_longest(const char **list, int n, const char **out)
{
    int best = str_len(list[0]);
    int i;

    *out = list[0];
    for (i = 1; i < n; i++)
    {
        int len = str_len(list[i]);
        if (len > best)
        {
            best = len;
            *out = list[i];
        }
    }
    return best;
}

int main(void)
{
    const char *items[4] = {"Potion", "Sword", "Elixir of Life", "Bow"};
    const char *longest = NULL;
    int len;

    len = find_longest(items, 4, &longest);
    printf("가장 긴 이름: %s (%d글자)\n", longest, len);
    return 0;
}
```

길이는 6, 5, 14, 3입니다. 공백도 한 글자로 셉니다. 반환값으로 길이를, `*out`으로 주소를 돌려받아 결과 두 개를 한 번에 얻습니다.

</details>

#### 21. 대상을 바꾸며 공격하기

몬스터 HP 배열 `int hp[3] = {30, 50, 20};`과 대상 포인터 `int *target = NULL;`이 있습니다. "몬스터 번호와 피해량"을 세 번 입력받아, 매번 대상을 고르고 공격하세요.

- `void select_target(int **target, int *hp, int n, int index)`: `index`가 0 이상 `n` 미만이면 `*target`이 `hp[index]`를 가리키게 하고, 아니면 `NULL`로 만듭니다.
- `void attack(int *target, int damage)`: 대상이 `NULL`이면 `대상이 없습니다.`를 출력합니다. 아니면 HP를 깎되 0보다 작아지면 0으로 맞추고 `남은 HP: 값`을 출력합니다.

마지막에 세 몬스터의 HP를 출력합니다.

입력 예:

```text
0 10
2 25
5 10
```

출력 예:

```text
남은 HP: 20
남은 HP: 0
대상이 없습니다.
20 50 0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void select_target(int **target, int *hp, int n, int index)
{
    if (index >= 0 && index < n)
    {
        *target = &hp[index];
    }
    else
    {
        *target = NULL;
    }
}

void attack(int *target, int damage)
{
    if (target == NULL)
    {
        printf("대상이 없습니다.\n");
        return;
    }
    *target = *target - damage;
    if (*target < 0)
    {
        *target = 0;
    }
    printf("남은 HP: %d\n", *target);
}

int main(void)
{
    int hp[3] = {30, 50, 20};
    int *target = NULL;
    int index, damage;
    int i;

    for (i = 0; i < 3; i++)
    {
        scanf("%d %d", &index, &damage);
        select_target(&target, hp, 3, index);
        attack(target, damage);
    }
    printf("%d %d %d\n", hp[0], hp[1], hp[2]);
    return 0;
}
```

`select_target`은 `main`의 `target`을 바꾸므로 `&target`을 받고, `attack`은 HP만 바꾸므로 `target`을 받습니다. 두 번째 공격은 20 - 25 = -5라서 0으로 맞춰지고, 세 번째는 5번 몬스터가 없으므로 `target`이 `NULL`이 됩니다.

</details>

#### 22. 단어 수 세기

`const char *text = "  I  love   C  ";`의 단어 수를 세세요. 공백을 건너뛰는 `void skip_spaces(const char **pos)`와 단어 하나를 건너뛰는 `void skip_word(const char **pos)`를 만들고, `main`은 `text`를 복사한 포인터 `pos`를 두 함수로 옮기며 단어를 셉니다. 마지막에 `text`가 그대로인지 확인하려고 `[ ]` 안에 출력합니다.

입력: 없음

출력 예:

```text
단어 수: 3
원래 문자열: [  I  love   C  ]
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void skip_spaces(const char **pos)
{
    while (**pos == ' ')
    {
        (*pos)++;
    }
}

void skip_word(const char **pos)
{
    while (**pos != ' ' && **pos != '\0')
    {
        (*pos)++;
    }
}

int main(void)
{
    const char *text = "  I  love   C  ";
    const char *pos = text;
    int count = 0;

    while (1)
    {
        skip_spaces(&pos);
        if (*pos == '\0')
        {
            break;
        }
        count++;
        skip_word(&pos);
    }

    printf("단어 수: %d\n", count);
    printf("원래 문자열: [%s]\n", text);
    return 0;
}
```

공백을 건너뛴 뒤 글자가 있으면 단어 하나를 세고 그 단어를 건너뜁니다. 옮겨진 것은 `pos`뿐이라서 `text`는 처음 위치를 그대로 가리킵니다.

</details>

### 어려움

#### 23. 길이순으로 정렬하기

`const char *items[5] = {"Shield", "Bow", "Potion of Mana", "Sword", "Ax"};`를 문자열 길이가 짧은 순서로 정렬해 한 줄에 하나씩 출력하세요. 다음 방법을 씁니다.

- `int str_len(const char *s)`: 문자열 길이를 직접 셉니다.
- `void swap_str(const char **a, const char **b)`: 두 문자열 포인터를 맞바꿉니다.
- `void sort_by_length(const char **list, int n)`: i = 0부터 n - 2까지, i번째부터 끝까지에서 가장 짧은 문자열의 위치를 찾아 i번째와 맞바꿉니다.

입력: 없음

출력 예:

```text
Ax
Bow
Sword
Shield
Potion of Mana
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int str_len(const char *s)
{
    int len = 0;
    while (s[len] != '\0')
    {
        len++;
    }
    return len;
}

void swap_str(const char **a, const char **b)
{
    const char *temp = *a;
    *a = *b;
    *b = temp;
}

void sort_by_length(const char **list, int n)
{
    int i, j;
    for (i = 0; i < n - 1; i++)
    {
        int min = i;
        for (j = i + 1; j < n; j++)
        {
            if (str_len(list[j]) < str_len(list[min]))
            {
                min = j;
            }
        }
        swap_str(&list[i], &list[min]);
    }
}

int main(void)
{
    const char *items[5] = {"Shield", "Bow", "Potion of Mana", "Sword", "Ax"};
    int i;

    sort_by_length(items, 5);
    for (i = 0; i < 5; i++)
    {
        printf("%s\n", items[i]);
    }
    return 0;
}
```

길이는 Shield 6, Bow 3, Potion of Mana 14, Sword 5, Ax 2입니다. 매 단계에서 남은 것 중 가장 짧은 문자열을 앞으로 보내므로 2, 3, 5, 6, 14 순서가 됩니다. 정렬하는 동안 옮겨지는 것은 8바이트짜리 주소뿐이고, 글자는 한 글자도 복사되지 않습니다.

</details>

#### 24. 단어 하나씩 꺼내기

함수 `int next_word(const char **pos, const char **start)`를 만드세요. 이 함수는 `*pos`가 가리키는 곳에서 공백을 건너뛰고, 단어가 시작되는 위치를 `*start`에 넣은 뒤, `*pos`를 단어 바로 뒤로 옮기고, 단어의 글자 수를 돌려줍니다. 더 이상 단어가 없으면 0을 돌려줍니다. `main`은 `const char *text = "  Hero  attacks Slime ";`에서 단어를 하나씩 꺼내 `단어 (글자 수)` 모양으로 출력합니다. 단어는 `*start`부터 글자 수만큼 `%c`로 출력합니다.

입력: 없음

출력 예:

```text
Hero (4)
attacks (7)
Slime (5)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int next_word(const char **pos, const char **start)
{
    int len = 0;

    while (**pos == ' ')
    {
        (*pos)++;
    }
    *start = *pos;
    while (**pos != ' ' && **pos != '\0')
    {
        (*pos)++;
        len++;
    }
    return len;
}

int main(void)
{
    const char *text = "  Hero  attacks Slime ";
    const char *pos = text;
    const char *word = NULL;
    int len, k;

    while (1)
    {
        len = next_word(&pos, &word);
        if (len == 0)
        {
            break;
        }
        for (k = 0; k < len; k++)
        {
            printf("%c", word[k]);
        }
        printf(" (%d)\n", len);
    }
    return 0;
}
```

함수가 `main`의 포인터 두 개를 바꿉니다. `pos`는 다음에 읽을 위치로 옮겨지고, `word`는 방금 찾은 단어의 시작을 가리킵니다. `%s`로 `word`를 출력하면 문자열 끝까지 모두 나오므로, 글자 수만큼만 `%c`로 출력합니다. 마지막 공백 뒤에는 `'\0'`만 남아 0이 돌아오고 반복이 끝납니다.

</details>

#### 25. 파티 자리 관리하기

자리가 3개인 파티 `const char *party[3] = {NULL, NULL, NULL};`을 만드세요. 빈 자리는 `NULL`입니다.

- `int join(const char **party, int n, const char *name)`: 앞에서부터 첫 번째 빈 자리에 `name`을 넣고 자리 번호(1부터)를 돌려줍니다. 빈 자리가 없으면 `자리가 없습니다: 이름`을 출력하고 0을 돌려줍니다.
- `void leave(const char **slot)`: 자리 하나를 비웁니다. 호출은 `leave(&party[1]);`처럼 합니다.
- `void print_party(const char **party, int n)`: 자리마다 `번호: 이름` 또는 `번호: (빈 자리)`를 출력합니다.

`main`은 Warrior, Mage, Archer, Thief 순서로 참가시키고, 2번 자리를 비운 뒤 파티를 출력합니다. `---`를 출력하고, Thief를 다시 참가시켜 들어간 자리 번호를 출력한 뒤 파티를 다시 출력합니다.

입력: 없음

출력 예:

```text
자리가 없습니다: Thief
1: Warrior
2: (빈 자리)
3: Archer
---
Thief 참가: 2번 자리
1: Warrior
2: Thief
3: Archer
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int join(const char **party, int n, const char *name)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (party[i] == NULL)
        {
            party[i] = name;
            return i + 1;
        }
    }
    printf("자리가 없습니다: %s\n", name);
    return 0;
}

void leave(const char **slot)
{
    *slot = NULL;
}

void print_party(const char **party, int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (party[i] == NULL)
        {
            printf("%d: (빈 자리)\n", i + 1);
        }
        else
        {
            printf("%d: %s\n", i + 1, party[i]);
        }
    }
}

int main(void)
{
    const char *party[3] = {NULL, NULL, NULL};

    join(party, 3, "Warrior");
    join(party, 3, "Mage");
    join(party, 3, "Archer");
    join(party, 3, "Thief");
    leave(&party[1]);
    print_party(party, 3);

    printf("---\n");
    printf("Thief 참가: %d번 자리\n", join(party, 3, "Thief"));
    print_party(party, 3);
    return 0;
}
```

`join`과 `leave`의 매개변수는 둘 다 `const char **`이지만 받는 것이 다릅니다. `join`의 `party`는 배열의 첫 칸 주소라서 `party[i]`로 여러 칸을 다루고, `leave`의 `slot`은 칸 하나의 주소라서 `*slot`으로 그 칸만 바꿉니다. 네 번째 `join`은 세 자리가 모두 차 있어 메시지를 출력하고, `leave(&party[1])` 뒤에 다시 부른 `join`은 비어 있는 2번 자리를 찾습니다.

</details>

---

[<< 이전 문서](./16-multi-dimensional-array.md) / [다음 문서 >>](./18-array-pointer-relationship.md)

[상위 문서로 돌아가기](./README.md)
