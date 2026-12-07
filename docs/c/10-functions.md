# Chapter 10 함수

## 학습 목표

- 수학의 함수 f(x)와 C의 함수가 "입력 → 규칙 → 출력"이라는 같은 모양임을 설명하고, f(x) = 3x + 4를 C 함수로 직접 만들 수 있다.
- 함수의 반환형, 이름, 매개변수, 본문, `return`을 구분하고, 함수를 호출했을 때 실행이 어디로 갔다가 어디로 돌아오는지 그림으로 설명할 수 있다.
- 매개변수가 여러 개인 함수, 매개변수가 없는 함수, 반환값이 없는 `void` 함수를 직접 만들 수 있다.
- 함수 원형을 적어 `main`보다 아래에 정의한 함수를 호출할 수 있다.
- 값에 의한 전달 때문에 함수 안에서 매개변수를 바꿔도 원래 변수는 그대로라는 점을 그림으로 설명할 수 있다.
- 지역 변수, 전역 변수, `static` 지역 변수가 어디에서 쓰이고 언제까지 살아 있는지 구분할 수 있다.
- 종료 조건이 있는 재귀 함수로 팩토리얼을 구하고, 호출이 쌓였다가 풀리는 과정을 그릴 수 있다.

## 본문

### 10-1 수학의 함수와 C의 함수

수학의 함수 f(x) = 3x + 4는 값 x를 받아서 "3을 곱하고 4를 더한다"는 규칙대로 계산한 뒤, 결과 하나를 내놓습니다.

| 입력 | 규칙 | 출력 |
|---|---|---|
| x = 2 | 3 × 2 + 4 | 10 |
| x = 5 | 3 × 5 + 4 | 19 |
| x = 0 | 3 × 0 + 4 | 4 |

```text
x = 2  --->  [ 3 * x + 4 ]  --->  10
```

규칙은 한 번만 정해 두고, 넣는 값만 바꾸면 매번 알맞은 결과가 나옵니다. f(2)를 구할 때도, f(5)를 구할 때도 규칙을 다시 적지 않습니다.

C의 **함수**도 똑같습니다. 함수는 값을 받아서 정해진 규칙대로 처리하고, 결과를 돌려주는 **이름 붙은 코드 묶음**입니다. 지금까지 쓴 `main`, `printf`, `scanf`가 모두 함수입니다. `printf("안녕")`이 f(2)처럼 "이름(입력)" 모양인 것도 그래서입니다. 지금까지는 남이 만들어 둔 함수를 쓰기만 했고, 이제 f(x) 같은 함수를 직접 만듭니다.

f(x) = 3x + 4를 C로 옮기면 다음과 같습니다.

```c
#include <stdio.h>

int f(int x)
{
    return 3 * x + 4;
}

int main(void)
{
    int y = f(2);
    printf("f(2) = %d\n", y);
    printf("f(5) = %d\n", f(5));
    return 0;
}
```

**실행 결과**

```text
f(2) = 10
f(5) = 19
```

`main` 위에 있는 다섯 줄이 직접 만든 함수 `f`입니다. `main`에서 `f(2)`라고 쓰면 `x`에 2가 들어가 `3 * 2 + 4`를 계산하고, 그 결과 10이 `y`에 담깁니다. `f(5)`는 같은 규칙으로 19를 만듭니다. 규칙 `3 * x + 4`는 한 번만 적었는데 두 번 썼습니다.

수학의 표기와 C의 코드를 나란히 놓으면 이렇습니다.

| 수학 | C | 뜻 |
|---|---|---|
| f | `f` | 함수의 이름 |
| x | `int x` | 받는 값. C에서는 자료형도 함께 적습니다 |
| 3x + 4 | `return 3 * x + 4;` | 규칙. 곱하기는 `*`로 꼭 적습니다 |
| f(2) | `f(2)` | 함수에 2를 넣어 계산하라는 뜻 |
| f(2) = 10 | `int y = f(2);` | 계산 결과 10을 받아서 씀 |

수학과 다른 점은 두 가지입니다. 첫째, C는 받는 값과 내놓는 값의 **자료형**을 정해야 합니다. 위 코드의 두 `int`가 "정수를 받아서 정수를 내놓는다"는 뜻입니다. 둘째, `3x`처럼 곱하기를 생략할 수 없어서 `3 * x`로 적습니다.

### 10-2 함수의 구조

함수 하나는 머리와 본문으로 이루어집니다. 위의 `f`를 부분별로 나누어 보면 다음과 같습니다.

```text
int   f   (int x)          <- 머리: 반환형 이름(매개변수)
 |    |        |
 |    |        +-- 매개변수: 받을 값의 자료형과 이름
 |    +---------- 함수 이름: 호출할 때 쓰는 이름
 +--------------- 반환형: 돌려줄 값의 자료형
{
    return 3 * x + 4;      <- 본문: 중괄호 안, 함수가 할 일
}
```

각 부분의 뜻은 다음과 같습니다.

- **반환형**은 함수가 돌려주는 결과 값의 자료형입니다. `int`라고 쓰면 결과가 정수입니다. `int main(void)`의 `int`도 `main`이 정수 결과를 돌려준다는 같은 뜻입니다.
- **함수 이름**은 함수를 부를 때 쓰는 이름입니다. 변수 이름과 규칙이 같아서 영문자, 숫자, `_`만 쓸 수 있고 숫자로 시작할 수 없으며 예약어는 쓸 수 없습니다. `f`보다 `square`, `add`처럼 하는 일이 드러나는 이름이 좋습니다.
- **매개변수**는 함수가 받는 값을 담아 두는 변수입니다. 소괄호 안에 자료형과 이름을 적습니다. `int x`는 "정수 하나를 받아서 `x`라는 이름으로 쓰겠다"는 뜻입니다.
- **본문**은 중괄호 `{ }` 안의 문장들입니다. 함수가 불릴 때 실행되는 내용입니다.
- **`return` 문**은 `return 값;` 모양으로, 그 값을 함수를 부른 곳에 돌려주고 함수를 끝냅니다. 이때 돌려주는 값을 **반환값**이라고 합니다.

이렇게 머리와 본문을 모두 적어서 함수를 만드는 것을 **함수 정의**라고 합니다.

정의한 함수를 쓰는 쪽에도 이름이 있습니다. `f(2)`처럼 이름 뒤에 소괄호를 붙여 함수를 실행시키는 것을 **호출**이라고 하고, 호출할 때 소괄호 안에 넣는 값 2를 **인자**라고 합니다. 매개변수와 인자는 짝입니다. 인자는 호출하는 쪽이 넘기는 값이고, 매개변수는 함수 쪽에서 그 값을 받는 변수입니다.

```text
호출하는 쪽         f( 2 )            <- 2가 인자
                       |
                       | 2가 복사되어 들어감
                       v
함수 쪽       int f(int x)            <- x가 매개변수, x = 2
```

정의와 호출을 구분하는 것이 중요합니다. 함수를 정의만 해 두면 아무 일도 일어나지 않습니다. 프로그램은 언제나 `main`부터 실행되고, `main`이나 다른 함수가 호출해야 그 함수의 본문이 실행됩니다.

### 10-3 호출과 실행 흐름

함수를 호출하면 실행 순서가 바뀝니다. 아래 코드는 함수 `f` 안에도 `printf`가 있어서, 지금 어느 함수가 실행 중인지 출력으로 보입니다.

```c
#include <stdio.h>

int f(int x)
{
    printf("  f 시작: x = %d\n", x);
    printf("  f 끝: 돌려줄 값 %d\n", 3 * x + 4);
    return 3 * x + 4;
}

int main(void)
{
    printf("main 시작\n");
    int y = f(2);
    printf("main으로 돌아옴: y = %d\n", y);
    printf("main 끝\n");
    return 0;
}
```

**실행 결과**

```text
main 시작
  f 시작: x = 2
  f 끝: 돌려줄 값 10
main으로 돌아옴: y = 10
main 끝
```

코드에서는 `f`가 `main`보다 위에 있지만, 출력은 `main 시작`이 먼저입니다. 프로그램은 항상 `main`부터 실행되기 때문입니다. `main`이 `f(2)`를 만나면 실행이 `f`로 넘어가고, `f`가 `return`을 만나면 반환값 10을 가지고 `main`의 그 자리로 돌아옵니다. 실행 순서를 번호로 적으면 다음과 같습니다.

```text
[main]  ① "main 시작" 출력
[main]  ② f(2) 호출         -> 실행이 f로 넘어가고, x에 2가 들어감
[f]     ③ "  f 시작: x = 2" 출력
[f]     ④ "  f 끝: 돌려줄 값 10" 출력
[f]     ⑤ return 3 * x + 4; -> 10을 가지고 main으로 돌아감
[main]  ⑥ y에 10 저장
[main]  ⑦ "main으로 돌아옴: y = 10" 출력
[main]  ⑧ "main 끝" 출력
```

두 함수를 상자로 그리면 실행이 오가는 모습이 더 잘 보입니다.

```text
  main                        f
  +--------------------+      +--------------------+
  | printf(...);       |      |                    |
  | y = f(2);  --------+--2-->| x = 2              |
  |                    |      | printf(...);       |
  |                    |      | printf(...);       |
  | y = 10   <---------+--10--+ return 3 * x + 4;  |
  | printf(...);       |      +--------------------+
  | printf(...);       |
  +--------------------+
```

함수는 호출할 때마다 처음부터 다시 실행됩니다. 두 번 호출하면 본문도 두 번 실행됩니다.

```c
#include <stdio.h>

int f(int x)
{
    printf("f가 실행됨: x = %d\n", x);
    return 3 * x + 4;
}

int main(void)
{
    printf("시작\n");
    f(1);
    f(2);
    printf("끝\n");
    return 0;
}
```

**실행 결과**

```text
시작
f가 실행됨: x = 1
f가 실행됨: x = 2
끝
```

`f(1);`과 `f(2);`는 결과를 아무 변수에도 담지 않았습니다. 이렇게 써도 오류는 아닙니다. 함수 본문은 실행되지만, 돌려받은 7과 10은 쓰지 않고 그냥 버려집니다. 반환값이 필요하면 `int y = f(1);`처럼 변수에 담거나 `printf`의 인자로 바로 넘겨야 합니다.

### 10-4 인자와 반환값

인자 자리에는 값이 되는 것이라면 무엇이든 넣을 수 있습니다. 숫자를 그대로 적어도 되고, 변수를 넣어도 되고, 계산식을 넣어도 됩니다.

```c
#include <stdio.h>

int f(int x)
{
    return 3 * x + 4;
}

int main(void)
{
    int a = 3;
    printf("%d\n", f(1));
    printf("%d\n", f(a));
    printf("%d\n", f(a + 1));
    return 0;
}
```

**실행 결과**

```text
7
13
16
```

`f(1)`은 숫자 1을 넘깁니다. `f(a)`는 변수 `a`에 든 값 3을 넘깁니다. `f(a + 1)`은 먼저 `a + 1`을 계산한 4를 넘깁니다. 어떤 모양이든 함수가 받는 것은 결국 값 하나입니다.

반환값도 값이므로 계산식 안에 그대로 쓸 수 있습니다. 함수 호출 자체를 다른 함수의 인자로 넣을 수도 있습니다.

```c
#include <stdio.h>

int f(int x)
{
    return 3 * x + 4;
}

int main(void)
{
    int sum = f(1) + f(2);
    printf("%d\n", sum);
    printf("%d\n", f(f(0)));
    return 0;
}
```

**실행 결과**

```text
17
16
```

`f(1) + f(2)`는 7과 10을 각각 구한 뒤 더해서 17입니다. `f(f(0))`은 안쪽부터 계산합니다. `f(0)`이 4이므로 바깥은 `f(4)`가 되고, 결과는 16입니다. 수학에서 f(f(0))을 계산하는 순서와 같습니다.

키보드로 입력받은 값을 함수에 넘기는 것도 똑같습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int f(int x)
{
    return 3 * x + 4;
}

int main(void)
{
    int n;
    printf("x를 입력하세요: ");
    scanf("%d", &n);
    printf("f(%d) = %d\n", n, f(n));
    return 0;
}
```

**실행 결과** (7을 입력한 경우)

```text
x를 입력하세요: 7
f(7) = 25
```

`main`의 변수 이름은 `n`이고 함수의 매개변수 이름은 `x`입니다. 이름이 달라도 상관없습니다. 넘어가는 것은 이름이 아니라 값 7이기 때문입니다.

### 10-5 매개변수가 여러 개인 함수

수학에서 g(x, y) = x - y처럼 값을 여러 개 받는 함수가 있듯이, C 함수도 매개변수를 여러 개 가질 수 있습니다. 매개변수는 쉼표로 구분하고, 각각 자료형을 따로 적습니다.

```c
#include <stdio.h>

int minus(int a, int b)
{
    return a - b;
}

int main(void)
{
    printf("%d\n", minus(10, 3));
    printf("%d\n", minus(3, 10));
    return 0;
}
```

**실행 결과**

```text
7
-7
```

인자는 **순서대로** 매개변수에 들어갑니다. 첫 번째 인자는 첫 번째 매개변수에, 두 번째 인자는 두 번째 매개변수에 들어갑니다. 그래서 `minus(10, 3)`과 `minus(3, 10)`은 결과가 다릅니다.

```text
minus( 10 ,  3 )            minus(  3 , 10 )
        |    |                      |    |
        v    v                      v    v
  a = 10   b = 3              a = 3    b = 10
  return 10 - 3 → 7           return 3 - 10 → -7
```

주의할 점이 두 가지 있습니다.

- 매개변수마다 자료형을 적어야 합니다. 변수 선언처럼 `int a, b`라고 줄여 쓰면 빌드 오류가 납니다. `int a, int b`로 적습니다.
- 호출할 때 인자의 개수는 매개변수의 개수와 같아야 합니다. `minus(10)`처럼 하나만 넘기면 빌드 오류가 납니다.

### 10-6 return은 함수를 바로 끝낸다

`return`을 만나면 그 뒤에 문장이 더 있어도 함수는 그 자리에서 끝나고, 실행은 호출한 곳으로 돌아갑니다. 이 성질을 이용하면 `if`와 함께 상황에 따라 다른 값을 돌려줄 수 있습니다.

```c
#include <stdio.h>

int max2(int a, int b)
{
    if (a > b)
    {
        return a;
    }
    return b;
}

int main(void)
{
    printf("%d\n", max2(4, 9));
    printf("%d\n", max2(7, 2));
    return 0;
}
```

**실행 결과**

```text
9
7
```

두 호출에서 실행되는 줄이 다릅니다.

| 호출 | `a > b` | 실행되는 `return` | 반환값 |
|---|---|---|---|
| `max2(4, 9)` | 4 > 9 거짓 | `if`를 건너뛰고 `return b;` | 9 |
| `max2(7, 2)` | 7 > 2 참 | `return a;`에서 함수가 끝남 | 7 |

`max2(7, 2)`에서는 `return a;`로 함수가 끝나므로 아래의 `return b;`는 실행되지 않습니다. 그래서 `else`를 쓰지 않아도 됩니다. 단, 반환형이 `int`인 함수는 어느 길로 가든 마지막에 반드시 `return`을 만나도록 작성해야 합니다. `return`을 만나지 못하고 본문이 끝나면 돌려줄 값이 정해지지 않습니다.

### 10-7 int가 아닌 반환형

반환형과 매개변수의 자료형은 `int`만 되는 것이 아닙니다. `double`, `char`처럼 변수에 쓰는 자료형을 모두 쓸 수 있습니다. 실수를 돌려주려면 반환형을 `double`로 적습니다.

```c
#include <stdio.h>

double circle_area(double r)
{
    const double PI = 3.14;
    return PI * r * r;
}

int main(void)
{
    printf("%.2f\n", circle_area(2.0));
    printf("%.2f\n", circle_area(10.0));
    return 0;
}
```

**실행 결과**

```text
12.56
314.00
```

반지름 2.0이면 3.14 × 2.0 × 2.0 = 12.56, 반지름 10.0이면 314.00입니다. 반환값이 `double`이므로 `%d`가 아니라 `%f`나 `%.2f`로 출력합니다.

반환형을 잘못 고르면 결과가 달라집니다. 아래 코드는 같은 계산을 하면서 반환형만 `int`로 적었습니다.

```c
#include <stdio.h>

int bad_area(double r)
{
    return 3.14 * r * r;
}

int main(void)
{
    printf("%d\n", bad_area(2.0));
    return 0;
}
```

**실행 결과**

```text
12
```

계산 결과는 12.56이지만, 함수가 돌려줄 수 있는 것은 정수뿐이라서 소수점 아래가 잘려 12가 되었습니다. 실수를 정수 변수에 넣을 때 잘리는 것과 같은 현상입니다. Visual Studio는 이 줄에 경고 C4244를 보여 줍니다. "`double`을 `int`로 바꾸면서 데이터가 손실될 수 있다"는 뜻입니다. 이 경고가 보이면 반환형이 계산 결과와 맞는지 확인합니다.

문자 하나를 돌려주려면 반환형을 `char`로 적습니다. 아래 함수는 소문자를 받으면 대문자로 바꿔 돌려주고, 소문자가 아니면 받은 문자를 그대로 돌려줍니다. 아스키 코드에서 소문자는 대문자보다 32 큽니다.

```c
#include <stdio.h>

char to_upper(char c)
{
    if (c >= 'a' && c <= 'z')
    {
        return c - 32;
    }
    return c;
}

int main(void)
{
    printf("%c\n", to_upper('g'));
    printf("%c\n", to_upper('Q'));
    printf("%c\n", to_upper('3'));
    return 0;
}
```

**실행 결과**

```text
G
Q
3
```

`'g'`는 아스키 코드 103이고, 32를 빼면 71, 곧 `'G'`입니다. `'Q'`와 `'3'`은 소문자가 아니므로 `if`를 건너뛰고 그대로 돌려줍니다. 반환형이 `char`이므로 `%c`로 출력합니다.

### 10-8 매개변수가 없는 함수

받을 값이 없는 함수도 있습니다. 이때는 소괄호 안에 `void`라고 적습니다. **`void`**는 "없음"이라는 뜻의 예약어입니다. `int main(void)`의 `void`가 바로 "`main`은 받는 값이 없다"는 뜻이었습니다.

```c
#include <stdio.h>

int get_start_gold(void)
{
    return 500;
}

int main(void)
{
    int gold = get_start_gold();
    printf("시작 골드: %d\n", gold);
    return 0;
}
```

**실행 결과**

```text
시작 골드: 500
```

호출할 때는 인자 없이 빈 소괄호 `()`를 붙입니다. 소괄호까지 적어야 호출입니다.

매개변수가 없는 함수는 키보드 입력을 받아 오는 일에 자주 씁니다. 안내 문구 출력과 `scanf`를 함수 하나로 묶어 두면, 필요할 때마다 한 줄로 불러 쓸 수 있습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int read_number(void)
{
    int n;
    printf("정수 입력: ");
    scanf("%d", &n);
    return n;
}

int main(void)
{
    int a = read_number();
    int b = read_number();
    printf("합: %d\n", a + b);
    return 0;
}
```

**실행 결과** (3과 4를 차례로 입력한 경우)

```text
정수 입력: 3
정수 입력: 4
합: 7
```

`read_number`를 두 번 호출했으므로 안내 문구와 입력도 두 번 일어납니다. 첫 번째 호출이 돌려준 3은 `a`에, 두 번째 호출이 돌려준 4는 `b`에 담깁니다.

### 10-9 반환값이 없는 void 함수

화면에 무언가를 출력하기만 하고 돌려줄 결과가 없는 함수도 많습니다. 이런 함수는 반환형 자리에 `void`를 적습니다. 반환형이 `void`인 함수를 **`void` 함수**라고 부릅니다.

```c
#include <stdio.h>

void print_line(int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("=");
    }
    printf("\n");
}

int main(void)
{
    print_line(10);
    printf("  상태 창\n");
    print_line(10);
    return 0;
}
```

**실행 결과**

```text
==========
  상태 창
==========
```

`print_line`은 `=`를 n개 출력하고 줄을 바꿀 뿐, 돌려주는 값이 없습니다. 그래서 `return 값;`이 없고, 본문의 마지막 줄까지 실행되면 함수가 끝납니다. 돌려받을 값이 없으므로 `int x = print_line(10);`처럼 결과를 변수에 담으려고 하면 빌드 오류가 납니다.

`void` 함수도 중간에 끝내고 싶을 때가 있습니다. 이때는 값 없이 `return;`만 적습니다.

```c
#include <stdio.h>

void print_score(int score)
{
    if (score < 0)
    {
        printf("잘못된 점수\n");
        return;
    }
    printf("점수: %d\n", score);
}

int main(void)
{
    print_score(80);
    print_score(-5);
    return 0;
}
```

**실행 결과**

```text
점수: 80
잘못된 점수
```

`print_score(-5)`에서는 `if` 안의 `return;`을 만나 함수가 바로 끝나므로, 아래의 `점수:` 출력은 실행되지 않습니다.

매개변수와 반환값이 있는지 없는지에 따라 함수는 네 가지 모양이 됩니다.

| | 반환값 있음 | 반환값 없음 |
|---|---|---|
| 매개변수 있음 | `int f(int x)` | `void print_line(int n)` |
| 매개변수 없음 | `int get_start_gold(void)` | `void hello(void)` |

### 10-10 함수 안에서 다른 함수 호출하기

`main`에서만 함수를 호출할 수 있는 것은 아닙니다. 직접 만든 함수 안에서도 다른 함수를 호출할 수 있습니다. 아래의 `sum_of_squares`는 두 수를 각각 제곱해서 더하는데, 제곱은 `square`에게 맡깁니다.

```c
#include <stdio.h>

int square(int n)
{
    return n * n;
}

int sum_of_squares(int a, int b)
{
    return square(a) + square(b);
}

int main(void)
{
    printf("%d\n", sum_of_squares(3, 4));
    return 0;
}
```

**실행 결과**

```text
25
```

호출이 어떻게 이어지는지 그리면 다음과 같습니다.

```text
main
 |
 +-- sum_of_squares(3, 4) 호출
      |
      +-- square(3) 호출 ----> 9를 돌려줌
      +-- square(4) 호출 ----> 16을 돌려줌
      |
      +-- 9 + 16 = 25를 main에 돌려줌
 |
 +-- printf가 25 출력
```

`main`이 `sum_of_squares`를 부르고, `sum_of_squares`가 다시 `square`를 두 번 부릅니다. 안쪽 함수가 끝나야 바깥 함수가 계속 진행됩니다.

이렇게 일을 작은 함수로 나누면 좋은 점이 많습니다.

- **다시 쓰기**: 같은 일을 여러 곳에서 해야 할 때 코드를 복사하지 않고 함수를 호출만 합니다. `print_line`은 한 번 만들어서 두 번 썼습니다.
- **읽기 쉬움**: `sum_of_squares(3, 4)`라는 이름만 보고도 무슨 일을 하는지 알 수 있습니다.
- **고치기 쉬움**: 규칙이 바뀌면 함수 한 곳만 고치면 됩니다. 원의 넓이에서 `PI`를 3.14159로 바꾸려면 `circle_area` 안의 한 줄만 바꾸면 됩니다.

### 10-11 함수 원형: 선언과 정의 나누기

지금까지는 함수를 항상 `main`보다 위에 정의했습니다. 함수를 `main` 아래에 두면 어떻게 될까요?

```c
#include <stdio.h>

int main(void)
{
    printf("%.1f\n", average(3, 4));
    return 0;
}

double average(int a, int b)
{
    return (a + b) / 2.0;
}
```

이 코드는 빌드되지 않습니다. 컴파일러는 소스 파일을 **위에서 아래로** 읽습니다. `main` 안에서 `average`를 만난 순간에는 아직 `average`가 어떤 함수인지 모릅니다. Visual Studio는 두 가지를 알려 줍니다.

- 호출하는 줄의 **경고 C4013**: "`average`가 정의되지 않았으므로 `int`를 돌려주는 함수라고 짐작하겠다"는 뜻입니다.
- 정의하는 줄의 **오류 C2371**: "앞에서 `int`를 돌려준다고 짐작했는데, 실제로는 `double`을 돌려주는 함수가 나왔으니 같은 이름이 다르게 두 번 정의되었다"는 뜻입니다.

반환형이 `int`인 함수라면 경고 C4013만 나오고 실행되기도 하지만, 짐작에 기대는 코드이므로 경고를 그냥 두지 않습니다.

해결 방법은 두 가지입니다. 첫째는 지금까지처럼 함수 정의를 `main`보다 위로 옮기는 것입니다. 둘째는 `main` 위에 **함수 원형**을 적는 것입니다. 함수 원형은 함수의 머리만 적고 세미콜론으로 끝낸 문장으로, "이런 이름, 이런 매개변수, 이런 반환형의 함수가 아래 어딘가에 있다"고 컴파일러에게 미리 알려 줍니다. 함수 원형을 **함수 선언**이라고도 부릅니다.

```c
#include <stdio.h>

double average(int a, int b);

int main(void)
{
    printf("%.1f\n", average(3, 4));
    return 0;
}

double average(int a, int b)
{
    return (a + b) / 2.0;
}
```

**실행 결과**

```text
3.5
```

3번째 줄 `double average(int a, int b);`가 함수 원형입니다. 컴파일러는 이 줄을 읽고 `average`가 정수 두 개를 받아 `double`을 돌려준다는 것을 알게 되므로, `main`에서 호출하는 순간 올바르게 처리할 수 있습니다. 실제 계산 내용은 아래의 함수 정의에 있습니다. `(a + b) / 2.0`은 실수 2.0으로 나누므로 소수점이 버려지지 않고 3.5가 됩니다.

함수 원형을 쓸 때 지킬 점은 다음과 같습니다.

- 끝에 세미콜론 `;`을 붙입니다. 함수 정의의 머리에는 세미콜론을 붙이지 않습니다.
- 반환형, 이름, 매개변수의 자료형과 개수가 정의와 똑같아야 합니다.
- 매개변수 이름은 생략할 수 있습니다. `double average(int, int);`도 올바른 원형입니다. 하지만 이름을 적어 두면 무엇을 넣는 자리인지 알기 쉽습니다.

함수 원형을 쓰면 파일을 다음 순서로 정리할 수 있습니다. 파일을 연 사람은 맨 위의 원형만 보고도 어떤 함수들이 있는지 알 수 있고, 바로 아래 `main`에서 프로그램 전체 흐름을 먼저 읽을 수 있습니다.

```text
#include <stdio.h>

double average(int a, int b);     <- 함수 원형: 어떤 함수가 있는지 알려 주는 목차

int main(void)                    <- main: 프로그램 전체 흐름
{ ... }

double average(int a, int b)      <- 함수 정의: 각 함수의 세부 내용
{ ... }
```

### 10-12 값에 의한 전달

함수에 인자를 넘기면 인자의 **값이 복사**되어 매개변수에 들어갑니다. 이것을 **값에 의한 전달**이라고 합니다. 매개변수는 복사본이므로, 함수 안에서 매개변수를 바꿔도 호출한 쪽의 변수는 바뀌지 않습니다.

```c
#include <stdio.h>

void add_ten(int n)
{
    n = n + 10;
    printf("add_ten 안: n = %d\n", n);
}

int main(void)
{
    int score = 50;
    add_ten(score);
    printf("main: score = %d\n", score);
    return 0;
}
```

**실행 결과**

```text
add_ten 안: n = 60
main: score = 50
```

`add_ten` 안에서는 60이 되었는데, `main`의 `score`는 여전히 50입니다. 메모리를 칸으로 그려 보면 이유가 보입니다. `score`와 `n`은 서로 다른 칸입니다.

```text
[1] add_ten(score) 호출: score의 값 50이 n의 칸에 복사됩니다.

    main                  add_ten
    +-------+----+        +---+----+
    | score | 50 |  --->  | n | 50 |
    +-------+----+        +---+----+

[2] n = n + 10 실행: 바뀌는 것은 n의 칸뿐입니다.

    +-------+----+        +---+----+
    | score | 50 |        | n | 60 |
    +-------+----+        +---+----+

[3] add_ten이 끝나면 n의 칸은 사라지고, score는 50 그대로입니다.

    +-------+----+
    | score | 50 |
    +-------+----+
```

함수가 계산한 새 값을 호출한 쪽에서 쓰고 싶다면, 그 값을 `return`으로 돌려주고 호출한 쪽에서 변수에 다시 담습니다.

```c
#include <stdio.h>

int plus_ten(int n)
{
    n = n + 10;
    return n;
}

int main(void)
{
    int score = 50;
    score = plus_ten(score);
    printf("score = %d\n", score);
    return 0;
}
```

**실행 결과**

```text
score = 60
```

`plus_ten`은 복사본 `n`을 60으로 만들어 돌려주고, `main`이 `score = plus_ten(score);`로 그 값을 `score`에 담았습니다. `score`를 바꾼 것은 함수가 아니라 `main`의 대입문입니다. 함수가 `main`의 변수를 직접 바꾸게 하려면 변수의 주소를 넘겨야 하며, 이 방법은 Chapter 14에서 다룹니다.

### 10-13 지역 변수

함수 안에서 선언한 변수를 **지역 변수**라고 합니다. 지역 변수는 선언한 함수 안에서만 쓸 수 있습니다. 매개변수도 지역 변수입니다. 변수를 쓸 수 있는 코드의 범위를 **스코프**라고 부릅니다.

`main`에서 만든 변수를 다른 함수에서 쓰려고 하면 빌드 오류가 납니다.

```c
#include <stdio.h>

void show_hp(void)
{
    printf("%d\n", hp);
}

int main(void)
{
    int hp = 100;
    show_hp();
    return 0;
}
```

Visual Studio는 `show_hp` 안의 `hp`에 오류 C2065를 보여 줍니다. "`hp`는 선언되지 않은 식별자"라는 뜻입니다. `hp`는 `main`의 지역 변수라서 `show_hp`에서는 보이지 않습니다. `show_hp`가 그 값을 쓰려면 매개변수로 받아야 합니다. `void show_hp(int hp)`로 만들고 `show_hp(hp);`로 호출하면 됩니다.

서로 다른 함수에서 같은 이름의 지역 변수를 만들어도 둘은 완전히 다른 변수입니다.

```c
#include <stdio.h>

void func(void)
{
    int count = 5;
    printf("func의 count: %d\n", count);
}

int main(void)
{
    int count = 1;
    func();
    printf("main의 count: %d\n", count);
    return 0;
}
```

**실행 결과**

```text
func의 count: 5
main의 count: 1
```

`func`의 `count`에 5를 넣어도 `main`의 `count`는 1 그대로입니다. 이름만 같을 뿐 메모리의 다른 칸입니다.

지역 변수는 함수가 호출될 때 만들어지고, 함수가 끝나면 사라집니다. 그래서 같은 함수를 여러 번 호출해도 지역 변수의 값은 이어지지 않습니다.

```c
#include <stdio.h>

void visit(void)
{
    int count = 0;
    count++;
    printf("방문 횟수: %d\n", count);
}

int main(void)
{
    visit();
    visit();
    visit();
    return 0;
}
```

**실행 결과**

```text
방문 횟수: 1
방문 횟수: 1
방문 횟수: 1
```

방문 횟수를 세려고 했지만 매번 1이 나옵니다. 호출마다 일어나는 일은 다음과 같습니다.

```text
1번째 호출: count 칸 생성 → 0 → 1 → "1" 출력 → 칸 사라짐
2번째 호출: count 칸 새로 생성 → 0 → 1 → "1" 출력 → 칸 사라짐
3번째 호출: count 칸 새로 생성 → 0 → 1 → "1" 출력 → 칸 사라짐
```

호출이 끝날 때마다 `count`가 사라지므로 값을 쌓을 수 없습니다. 이 문제는 전역 변수나 `static` 지역 변수로 해결합니다.

지역 변수는 함수 단위보다 더 좁을 수도 있습니다. `if`나 `for`의 중괄호 안에서 선언한 변수는 그 중괄호 안에서만 쓸 수 있습니다.

### 10-14 전역 변수

함수 밖에서 선언한 변수를 **전역 변수**라고 합니다. 보통 `#include` 아래, 함수들보다 위에 적습니다. 전역 변수는 선언된 줄 아래의 모든 함수가 함께 쓰는 하나의 칸이고, 프로그램이 시작될 때 만들어져 프로그램이 끝날 때까지 남아 있습니다.

```c
#include <stdio.h>

int gold = 0;

void earn(int amount)
{
    gold = gold + amount;
    printf("%d골드 획득, 현재 %d골드\n", amount, gold);
}

void spend(int amount)
{
    gold = gold - amount;
    printf("%d골드 사용, 현재 %d골드\n", amount, gold);
}

int main(void)
{
    earn(100);
    earn(50);
    spend(30);
    printf("최종 골드: %d\n", gold);
    return 0;
}
```

**실행 결과**

```text
100골드 획득, 현재 100골드
50골드 획득, 현재 150골드
30골드 사용, 현재 120골드
최종 골드: 120
```

`earn`, `spend`, `main`이 모두 같은 `gold` 칸을 읽고 씁니다. 함수가 끝나도 `gold`는 사라지지 않으므로 값이 계속 쌓입니다.

```text
   earn         spend         main
     \            |            /
      \           |           /
       v          v          v
           +------+-----+
           | gold | 120 |    <- 하나뿐인 칸
           +------+-----+
```

전역 변수는 값을 넣지 않고 선언만 해도 0으로 시작합니다. 지역 변수에 쓰레기값이 들어 있던 것과 다른 점입니다.

```c
#include <stdio.h>

int g;

int main(void)
{
    printf("%d\n", g);
    return 0;
}
```

**실행 결과**

```text
0
```

함수 안에 전역 변수와 같은 이름의 지역 변수가 있으면, 그 함수 안에서는 지역 변수가 쓰입니다. 전역 변수는 가려질 뿐 바뀌지 않습니다.

```c
#include <stdio.h>

int level = 1;

void show_level(void)
{
    int level = 99;
    printf("show_level 안: %d\n", level);
}

int main(void)
{
    show_level();
    printf("main 안: %d\n", level);
    return 0;
}
```

**실행 결과**

```text
show_level 안: 99
main 안: 1
```

전역 변수는 편리하지만 조심해서 써야 합니다. 어느 함수든 값을 바꿀 수 있으므로, 값이 이상해졌을 때 어느 함수가 바꿨는지 찾기 어렵습니다. 함수에 필요한 값은 매개변수로 받고 결과는 `return`으로 돌려주는 것이 기본입니다. 게임의 골드처럼 여러 함수가 정말로 함께 써야 하는 값에만 전역 변수를 씁니다.

### 10-15 static 지역 변수

방문 횟수를 세는 `visit`처럼 함수 안에서 횟수를 세고 싶은데, 전역 변수로 만들어 모든 함수에 보이게 하고 싶지는 않을 때가 있습니다. 이럴 때 지역 변수 선언 앞에 `static`을 붙입니다. 이런 변수를 **`static` 지역 변수**라고 합니다.

```c
#include <stdio.h>

void visit(void)
{
    static int count = 0;
    count++;
    printf("방문 횟수: %d\n", count);
}

int main(void)
{
    visit();
    visit();
    visit();
    return 0;
}
```

**실행 결과**

```text
방문 횟수: 1
방문 횟수: 2
방문 횟수: 3
```

매번 1이 나오던 지역 변수 버전과 달라진 것은 `static` 한 단어뿐인데, 이번에는 횟수가 쌓였습니다. `static` 지역 변수는 다음과 같이 동작합니다.

- 초기화 `= 0`은 프로그램이 시작될 때 **한 번만** 일어납니다. 함수를 호출할 때마다 0으로 돌아가지 않습니다.
- 함수가 끝나도 사라지지 않고, 프로그램이 끝날 때까지 값을 간직합니다.
- 쓸 수 있는 곳은 일반 지역 변수처럼 그 함수 안뿐입니다. `main`에서 `count`를 쓰면 오류 C2065가 납니다.

```text
프로그램 시작: count 칸 생성, 0
1번째 호출: 0 → 1 → "1" 출력 (칸은 그대로 남음)
2번째 호출: 1 → 2 → "2" 출력 (칸은 그대로 남음)
3번째 호출: 2 → 3 → "3" 출력 (칸은 그대로 남음)
프로그램 끝: count 칸 사라짐
```

세 가지 변수를 비교하면 다음과 같습니다.

| | 지역 변수 | `static` 지역 변수 | 전역 변수 |
|---|---|---|---|
| 선언 위치 | 함수 안 | 함수 안, 앞에 `static` | 함수 밖 |
| 쓸 수 있는 곳 | 그 함수 안 | 그 함수 안 | 아래의 모든 함수 |
| 만들어지는 때 | 함수가 호출될 때 | 프로그램 시작 | 프로그램 시작 |
| 사라지는 때 | 함수가 끝날 때 | 프로그램 끝 | 프로그램 끝 |
| 초기화하지 않으면 | 쓰레기값 | 0 | 0 |

### 10-16 재귀 함수

함수 안에서 다른 함수를 호출할 수 있듯이, 함수가 **자기 자신**을 호출할 수도 있습니다. 자기 자신을 호출하는 함수를 **재귀 함수**라고 합니다. 먼저 숫자를 하나씩 줄이며 세는 함수로 모양을 봅니다.

```c
#include <stdio.h>

void countdown(int n)
{
    if (n == 0)
    {
        printf("발사!\n");
        return;
    }
    printf("%d\n", n);
    countdown(n - 1);
}

int main(void)
{
    countdown(3);
    return 0;
}
```

**실행 결과**

```text
3
2
1
발사!
```

`countdown(3)`은 3을 출력하고 `countdown(2)`를 호출합니다. `countdown(2)`는 2를 출력하고 `countdown(1)`을, `countdown(1)`은 1을 출력하고 `countdown(0)`을 호출합니다. `countdown(0)`은 `n == 0`이므로 `발사!`를 출력하고 `return;`으로 끝납니다. 더 이상 자기 자신을 부르지 않는 이 조건을 **종료 조건**이라고 합니다.

재귀는 수학에서 함수를 자기 자신으로 정의하는 방식과 같습니다. 팩토리얼 n!은 1부터 n까지 모두 곱한 값인데, 다음처럼 쓸 수도 있습니다.

```text
n! = n × (n - 1)!     (n이 2 이상일 때)
1! = 1

5! = 5 × 4!
   = 5 × 4 × 3!
   = 5 × 4 × 3 × 2!
   = 5 × 4 × 3 × 2 × 1!
   = 5 × 4 × 3 × 2 × 1 = 120
```

이 정의를 C 함수로 그대로 옮기면 다음과 같습니다.

```c
#include <stdio.h>

int factorial(int n)
{
    if (n <= 1)
    {
        return 1;
    }
    return n * factorial(n - 1);
}

int main(void)
{
    printf("5! = %d\n", factorial(5));
    return 0;
}
```

**실행 결과**

```text
5! = 120
```

`n <= 1`일 때 1을 돌려주는 부분이 종료 조건이고, `n * factorial(n - 1)`이 "n! = n × (n - 1)!"에 해당합니다.

함수 안에 `printf`를 넣으면 호출이 어떤 순서로 일어나고 어떤 순서로 끝나는지 보입니다.

```c
#include <stdio.h>

int factorial(int n)
{
    printf("factorial(%d) 호출\n", n);
    if (n <= 1)
    {
        printf("factorial(%d) = 1 반환\n", n);
        return 1;
    }
    int result = n * factorial(n - 1);
    printf("factorial(%d) = %d 반환\n", n, result);
    return result;
}

int main(void)
{
    printf("4! = %d\n", factorial(4));
    return 0;
}
```

**실행 결과**

```text
factorial(4) 호출
factorial(3) 호출
factorial(2) 호출
factorial(1) 호출
factorial(1) = 1 반환
factorial(2) = 2 반환
factorial(3) = 6 반환
factorial(4) = 24 반환
4! = 24
```

호출은 4, 3, 2, 1 순서로 일어나고, 반환은 거꾸로 1, 2, 3, 4 순서로 일어납니다. `factorial(4)`는 `4 * factorial(3)`을 계산하려다가 `factorial(3)`의 결과를 기다리며 멈춥니다. `factorial(3)`도 `factorial(2)`를 기다리고, 이렇게 기다리는 호출이 차곡차곡 쌓입니다. `factorial(1)`이 종료 조건에서 1을 돌려주는 순간부터, 기다리던 호출들이 위에서부터 하나씩 계산을 마치고 끝납니다. 마지막에 `main`의 `printf`가 24를 출력합니다.

왼쪽은 호출이 쌓이는 과정이고, 오른쪽은 아래에서부터 값이 정해지며 풀리는 과정입니다.

```text
factorial(4) = 4 * factorial(3)            → 4 * 6 = 24
  factorial(3) = 3 * factorial(2)          → 3 * 2 = 6
    factorial(2) = 2 * factorial(1)        → 2 * 1 = 2
      factorial(1) = 1                     → 1 (종료 조건)
```

함수가 호출될 때마다 그 호출만의 매개변수와 지역 변수 칸이 메모리에 새로 생깁니다. 이 칸들은 호출 순서대로 위로 쌓이고, 끝날 때는 맨 위부터 치워집니다. 이렇게 쌓였다가 위에서부터 치워지는 메모리 공간을 **스택**이라고 합니다. `factorial(1)`이 실행 중일 때 스택은 다음과 같습니다.

```text
+------------------------+
| factorial(1)    n = 1  |   <- 맨 위: 지금 실행 중
+------------------------+
| factorial(2)    n = 2  |   <- factorial(1)의 결과를 기다림
+------------------------+
| factorial(3)    n = 3  |   <- factorial(2)의 결과를 기다림
+------------------------+
| factorial(4)    n = 4  |   <- factorial(3)의 결과를 기다림
+------------------------+
| main                   |   <- factorial(4)의 결과를 기다림
+------------------------+
```

각 호출의 `n`은 모두 다른 칸입니다. 이름은 같지만 서로 다른 지역 변수이기 때문에, `factorial(1)`이 실행되는 동안에도 아래 칸의 `n`들은 2, 3, 4를 그대로 간직하고 있습니다.

팩토리얼 값은 금방 커집니다. 13!은 6227020800으로 `int`의 최댓값 2147483647을 넘어서 오버플로가 일어나므로, `int`로는 12!까지만 정확하게 구할 수 있습니다.

### 10-17 재귀의 종료 조건

종료 조건이 없는 재귀 함수는 끝나지 않습니다. 아래 코드는 `factorial`에서 `if` 부분을 지운 것입니다.

```c
#include <stdio.h>

int factorial(int n)
{
    return n * factorial(n - 1);
}

int main(void)
{
    printf("%d\n", factorial(5));
    return 0;
}
```

빌드할 때 Visual Studio가 경고 C4717을 보여 줍니다. "이 함수는 모든 경로에서 자기 자신을 호출하므로 실행 중에 스택 오버플로가 일어난다"는 뜻입니다. 실행하면 `factorial(5)`, `factorial(4)`, …, `factorial(0)`, `factorial(-1)`, …처럼 호출이 끝없이 쌓입니다. 스택의 크기는 정해져 있으므로 결국 가득 차고, 프로그램은 아무것도 출력하지 못한 채 비정상 종료됩니다. 이렇게 스택이 넘치는 것을 **스택 오버플로**라고 합니다. F5로 디버그하며 실행하면 Visual Studio가 `Stack overflow`라는 예외 창을 띄웁니다.

종료 조건이 있어도 호출할 때 문제가 작아지지 않으면 같은 일이 일어납니다. `factorial(n + 1)`처럼 잘못 적으면 n이 점점 커지기만 해서 `n <= 1`에 영영 도달하지 못합니다.

재귀 함수를 만들 때는 다음 세 가지를 차례로 정합니다.

1. **종료 조건**: 더 이상 나누지 않고 바로 답을 아는 경우는 언제인가? 팩토리얼에서는 `n <= 1`이면 1입니다.
2. **작아지는 호출**: 자기 자신을 부를 때 문제가 종료 조건 쪽으로 작아지는가? 팩토리얼에서는 n이 `n - 1`로 하나씩 줄어듭니다.
3. **결과 합치기**: 작은 문제의 답으로 지금 문제의 답을 어떻게 만드는가? 팩토리얼에서는 `n *`를 곱합니다.

종료 조건을 함수 맨 위에 먼저 적고, 그다음에 재귀 호출을 적는 습관을 들이면 실수가 줄어듭니다.

## 연습문제

모든 문제는 함수를 직접 만들어 `main`에서 호출하는 방식으로 풉니다. 입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다.

### 쉬움

#### 1. f(x) = 2x + 1

수학 함수 f(x) = 2x + 1을 C 함수 `int f(int x)`로 만드세요. `main`에서 정수 x를 입력받아 f(x)의 값을 출력합니다.

**입력 예**

```text
3
```

**출력 예**

```text
7
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int f(int x)
{
    return 2 * x + 1;
}

int main(void)
{
    int x;
    scanf("%d", &x);
    printf("%d\n", f(x));
    return 0;
}
```

수학의 2x는 C에서 `2 * x`로 적습니다. f(3) = 2 × 3 + 1 = 7입니다.

</details>

#### 2. 제곱 함수

정수 하나를 받아 그 수의 제곱을 돌려주는 함수 `int square(int n)`을 만드세요. `main`에서 정수를 입력받아 제곱을 출력합니다.

**입력 예**

```text
5
```

**출력 예**

```text
25
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int square(int n)
{
    return n * n;
}

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("%d\n", square(n));
    return 0;
}
```

</details>

#### 3. 두 수의 합

정수 두 개를 받아 합을 돌려주는 함수 `int add(int a, int b)`를 만드세요. `main`에서 정수 두 개를 입력받아 합을 출력합니다.

**입력 예**

```text
3 8
```

**출력 예**

```text
11
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int main(void)
{
    int a, b;
    scanf("%d %d", &a, &b);
    printf("%d\n", add(a, b));
    return 0;
}
```

매개변수는 `int a, int b`처럼 하나하나 자료형을 적습니다.

</details>

#### 4. 작은 값

정수 두 개를 받아 둘 중 작은 값을 돌려주는 함수 `int min2(int a, int b)`를 만드세요. 두 수가 같으면 그 값을 돌려줍니다.

**입력 예**

```text
4 9
```

**출력 예**

```text
4
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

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
    int a, b;
    scanf("%d %d", &a, &b);
    printf("%d\n", min2(a, b));
    return 0;
}
```

`a < b`이면 `return a;`에서 함수가 끝나므로 `else`가 없어도 됩니다.

</details>

#### 5. 절댓값

정수 하나를 받아 절댓값을 돌려주는 함수 `int my_abs(int n)`을 만드세요. 음수면 부호를 바꾸고, 0이나 양수면 그대로 돌려줍니다.

**입력 예**

```text
-7
```

**출력 예**

```text
7
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int my_abs(int n)
{
    if (n < 0)
    {
        return -n;
    }
    return n;
}

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("%d\n", my_abs(n));
    return 0;
}
```

</details>

#### 6. 짝수 판별

정수 하나를 받아 짝수면 1, 홀수면 0을 돌려주는 함수 `int is_even(int n)`을 만드세요. `main`은 반환값을 보고 `짝수` 또는 `홀수`를 출력합니다.

**입력 예**

```text
6
```

**출력 예**

```text
짝수
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int is_even(int n)
{
    return n % 2 == 0;
}

int main(void)
{
    int n;
    scanf("%d", &n);
    if (is_even(n))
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

비교 연산 `n % 2 == 0`의 결과가 1 또는 0이므로 그대로 돌려주면 됩니다.

</details>

#### 7. 인사 세 번

매개변수도 반환값도 없는 함수 `void hello(void)`를 만드세요. 이 함수는 `안녕하세요!`를 한 줄 출력합니다. `main`에서 이 함수를 세 번 호출합니다.

**입력 예**

```text
(입력 없음)
```

**출력 예**

```text
안녕하세요!
안녕하세요!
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
    hello();
    hello();
    hello();
    return 0;
}
```

매개변수가 없는 함수도 호출할 때는 빈 소괄호 `()`를 붙입니다.

</details>

#### 8. 별 한 줄

정수 n을 받아 `*`를 n개 출력하고 줄을 바꾸는 함수 `void print_stars(int n)`을 만드세요. `main`에서 n을 입력받아 호출합니다.

**입력 예**

```text
5
```

**출력 예**

```text
*****
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_stars(int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("*");
    }
    printf("\n");
}

int main(void)
{
    int n;
    scanf("%d", &n);
    print_stars(n);
    return 0;
}
```

</details>

#### 9. 직사각형의 넓이

가로와 세로를 받아 직사각형의 넓이를 돌려주는 함수 `int rect_area(int w, int h)`를 만드세요.

**입력 예**

```text
4 6
```

**출력 예**

```text
24
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int rect_area(int w, int h)
{
    return w * h;
}

int main(void)
{
    int w, h;
    scanf("%d %d", &w, &h);
    printf("%d\n", rect_area(w, h));
    return 0;
}
```

</details>

#### 10. 섭씨를 화씨로

섭씨 온도 c를 받아 화씨 온도를 돌려주는 함수 `double to_fahrenheit(double c)`를 만드세요. 화씨 = 섭씨 × 9 / 5 + 32입니다. 결과는 소수 첫째 자리까지 출력합니다.

**입력 예**

```text
25
```

**출력 예**

```text
77.0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

double to_fahrenheit(double c)
{
    return c * 9 / 5 + 32;
}

int main(void)
{
    double c;
    scanf("%lf", &c);
    printf("%.1f\n", to_fahrenheit(c));
    return 0;
}
```

`double` 변수에 입력받을 때는 `%lf`를 씁니다. 25 × 9 / 5 + 32 = 77입니다.

</details>

#### 11. 두 정수의 평균

정수 두 개를 받아 평균을 `double`로 돌려주는 함수 `double average(int a, int b)`를 만드세요. 결과는 소수 둘째 자리까지 출력합니다.

**입력 예**

```text
3 4
```

**출력 예**

```text
3.50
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
    int a, b;
    scanf("%d %d", &a, &b);
    printf("%.2f\n", average(a, b));
    return 0;
}
```

`(a + b) / 2`로 쓰면 정수끼리 나누어 3이 됩니다. 2.0으로 나누어야 3.5가 됩니다.

</details>

#### 12. 소문자로 바꾸기

문자 하나를 받아 대문자면 소문자로 바꿔 돌려주고, 대문자가 아니면 그대로 돌려주는 함수 `char to_lower(char c)`를 만드세요.

**입력 예**

```text
G
```

**출력 예**

```text
g
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

char to_lower(char c)
{
    if (c >= 'A' && c <= 'Z')
    {
        return c + 32;
    }
    return c;
}

int main(void)
{
    char c;
    scanf(" %c", &c);
    printf("%c\n", to_lower(c));
    return 0;
}
```

아스키 코드에서 소문자는 대문자보다 32 큽니다. `'G'`(71)에 32를 더하면 `'g'`(103)입니다.

</details>

#### 13. 함수 원형 쓰기

정수 n을 받아 n의 세제곱을 돌려주는 함수 `int cube(int n)`을 만드세요. 단, 함수 정의는 `main`보다 **아래**에 두고, `main` 위에는 함수 원형을 적습니다.

**입력 예**

```text
3
```

**출력 예**

```text
27
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int cube(int n);

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("%d\n", cube(n));
    return 0;
}

int cube(int n)
{
    return n * n * n;
}
```

원형 `int cube(int n);`은 끝에 세미콜론을 붙이고, 아래의 정의와 반환형, 이름, 매개변수를 똑같이 맞춥니다.

</details>

#### 14. 호출 횟수 세기

호출될 때마다 몇 번째 호출인지 출력하는 함수 `void count_call(void)`를 만드세요. `static` 지역 변수를 사용합니다. `main`에서 세 번 호출합니다.

**입력 예**

```text
(입력 없음)
```

**출력 예**

```text
1번째 호출
2번째 호출
3번째 호출
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void count_call(void)
{
    static int count = 0;
    count++;
    printf("%d번째 호출\n", count);
}

int main(void)
{
    count_call();
    count_call();
    count_call();
    return 0;
}
```

`static`을 빼면 호출할 때마다 `count`가 0에서 다시 시작해 세 줄 모두 `1번째 호출`이 됩니다.

</details>

#### 15. 상점에서 물건 사기

전역 변수 `int gold = 100;`을 만드세요. 가격을 받아 `gold`에서 빼고 `남은 골드: 값`을 출력하는 함수 `void buy(int price)`를 만드세요. `main`에서 가격 두 개를 입력받아 차례로 `buy`를 호출합니다.

**입력 예**

```text
30 50
```

**출력 예**

```text
남은 골드: 70
남은 골드: 20
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int gold = 100;

void buy(int price)
{
    gold = gold - price;
    printf("남은 골드: %d\n", gold);
}

int main(void)
{
    int a, b;
    scanf("%d %d", &a, &b);
    buy(a);
    buy(b);
    return 0;
}
```

`gold`는 전역 변수라서 `buy`가 끝나도 사라지지 않습니다. 첫 호출에서 70이 되고, 두 번째 호출은 70에서 50을 빼 20이 됩니다.

</details>

### 보통

#### 16. 1부터 n까지의 합

정수 n을 받아 1부터 n까지의 합을 돌려주는 함수 `int sum_to(int n)`을 반복문으로 만드세요.

**입력 예**

```text
10
```

**출력 예**

```text
55
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int sum_to(int n)
{
    int sum = 0;
    int i;
    for (i = 1; i <= n; i++)
    {
        sum += i;
    }
    return sum;
}

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("%d\n", sum_to(n));
    return 0;
}
```

`sum`과 `i`는 `sum_to`의 지역 변수입니다. 반복이 끝난 뒤 `sum`을 돌려줍니다.

</details>

#### 17. 거듭제곱

정수 base와 0 이상의 정수 exp를 받아 base를 exp번 곱한 값을 돌려주는 함수 `int power(int base, int exp)`를 만드세요. exp가 0이면 1을 돌려줍니다.

**입력 예**

```text
2 10
```

**출력 예**

```text
1024
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int power(int base, int exp)
{
    int result = 1;
    int i;
    for (i = 0; i < exp; i++)
    {
        result *= base;
    }
    return result;
}

int main(void)
{
    int base, exp;
    scanf("%d %d", &base, &exp);
    printf("%d\n", power(base, exp));
    return 0;
}
```

`result`를 1에서 시작하므로 exp가 0이면 반복이 한 번도 돌지 않고 1이 그대로 돌아갑니다.

</details>

#### 18. 소수 판별

정수 n을 받아 소수면 1, 아니면 0을 돌려주는 함수 `int is_prime(int n)`을 만드세요. 소수는 1과 자기 자신으로만 나누어떨어지는 2 이상의 정수입니다. `main`은 반환값을 보고 `소수입니다` 또는 `소수가 아닙니다`를 출력합니다.

**입력 예**

```text
13
```

**출력 예**

```text
소수입니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int is_prime(int n)
{
    int i;
    if (n < 2)
    {
        return 0;
    }
    for (i = 2; i < n; i++)
    {
        if (n % i == 0)
        {
            return 0;
        }
    }
    return 1;
}

int main(void)
{
    int n;
    scanf("%d", &n);
    if (is_prime(n))
    {
        printf("소수입니다\n");
    }
    else
    {
        printf("소수가 아닙니다\n");
    }
    return 0;
}
```

나누어떨어지는 수를 하나라도 찾으면 `return 0;`으로 반복 도중에 함수를 끝냅니다. 끝까지 찾지 못했을 때만 마지막 줄의 `return 1;`에 도달합니다.

</details>

#### 19. 학점 구하기

점수를 받아 학점 문자를 돌려주는 함수 `char grade(int score)`를 만드세요. 90점 이상은 `A`, 80점 이상은 `B`, 70점 이상은 `C`, 60점 이상은 `D`, 나머지는 `F`입니다.

**입력 예**

```text
85
```

**출력 예**

```text
B
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

char grade(int score)
{
    if (score >= 90)
    {
        return 'A';
    }
    else if (score >= 80)
    {
        return 'B';
    }
    else if (score >= 70)
    {
        return 'C';
    }
    else if (score >= 60)
    {
        return 'D';
    }
    return 'F';
}

int main(void)
{
    int score;
    scanf("%d", &score);
    printf("%c\n", grade(score));
    return 0;
}
```

반환형이 `char`이므로 작은따옴표로 문자를 돌려주고, `%c`로 출력합니다.

</details>

#### 20. 세 수 중 최댓값

두 수 중 큰 값을 돌려주는 함수 `int max2(int a, int b)`를 먼저 만드세요. 그다음 `max2`를 호출해서 세 수 중 가장 큰 값을 돌려주는 함수 `int max3(int a, int b, int c)`를 만드세요.

**입력 예**

```text
3 9 5
```

**출력 예**

```text
9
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

int max3(int a, int b, int c)
{
    return max2(max2(a, b), c);
}

int main(void)
{
    int a, b, c;
    scanf("%d %d %d", &a, &b, &c);
    printf("%d\n", max3(a, b, c));
    return 0;
}
```

`max2(max2(3, 9), 5)`는 안쪽부터 계산해 `max2(9, 5)`가 되고, 결과는 9입니다. `max3`가 `max2`를 부르므로 `max2`를 위에 정의합니다.

</details>

#### 21. 직사각형 별

가로 w와 세로 h를 받아 `*`로 가로 w칸, 세로 h줄의 직사각형을 출력하는 함수 `void print_rect(int w, int h)`를 만드세요.

**입력 예**

```text
4 3
```

**출력 예**

```text
****
****
****
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_rect(int w, int h)
{
    int i, j;
    for (i = 0; i < h; i++)
    {
        for (j = 0; j < w; j++)
        {
            printf("*");
        }
        printf("\n");
    }
}

int main(void)
{
    int w, h;
    scanf("%d %d", &w, &h);
    print_rect(w, h);
    return 0;
}
```

바깥 반복이 줄 수 h, 안쪽 반복이 한 줄의 별 개수 w를 맡습니다.

</details>

#### 22. 재귀로 1부터 n까지 출력

정수 n을 받아 1부터 n까지 한 줄에 하나씩 출력하는 재귀 함수 `void print_up(int n)`을 만드세요. 반복문은 쓰지 않습니다. n이 0이면 아무것도 하지 않고 끝나며, 그렇지 않으면 `print_up(n - 1)`을 먼저 호출한 뒤 n을 출력합니다.

**입력 예**

```text
5
```

**출력 예**

```text
1
2
3
4
5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void print_up(int n)
{
    if (n == 0)
    {
        return;
    }
    print_up(n - 1);
    printf("%d\n", n);
}

int main(void)
{
    int n;
    scanf("%d", &n);
    print_up(n);
    return 0;
}
```

`print_up(5)`는 5를 출력하기 전에 `print_up(4)`를 부르고, 이 호출이 `print_up(0)`까지 쌓입니다. 그다음 풀리는 순서대로 1, 2, 3, 4, 5가 출력됩니다. `countdown`처럼 출력을 재귀 호출보다 먼저 하면 5부터 거꾸로 출력됩니다.

</details>

### 어려움

#### 23. 재귀로 자릿수의 합

0 이상의 정수 n을 받아 각 자리 숫자의 합을 돌려주는 재귀 함수 `int digit_sum(int n)`을 만드세요. 반복문은 쓰지 않습니다. n이 한 자리 수면 n 자체가 답이고, 그렇지 않으면 일의 자리 `n % 10`과 나머지 자리 `n / 10`의 자릿수 합을 더합니다.

**입력 예**

```text
1234
```

**출력 예**

```text
10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int digit_sum(int n)
{
    if (n < 10)
    {
        return n;
    }
    return n % 10 + digit_sum(n / 10);
}

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("%d\n", digit_sum(n));
    return 0;
}
```

호출과 반환은 다음과 같습니다.

```text
digit_sum(1234) = 4 + digit_sum(123)    → 4 + 6 = 10
  digit_sum(123) = 3 + digit_sum(12)    → 3 + 3 = 6
    digit_sum(12) = 2 + digit_sum(1)    → 2 + 1 = 3
      digit_sum(1) = 1   <- 종료 조건
```

</details>

#### 24. 재귀로 피보나치 수열

피보나치 수열은 첫째 항과 둘째 항이 1이고, 셋째 항부터는 바로 앞 두 항을 더한 값입니다. n번째 항을 돌려주는 재귀 함수 `int fib(int n)`을 만드세요. `main`에서 n을 입력받아 첫째 항부터 n번째 항까지 한 줄에 공백으로 구분해 출력합니다. 마지막 수 뒤에는 공백 없이 줄을 바꿉니다.

**입력 예**

```text
10
```

**출력 예**

```text
1 1 2 3 5 8 13 21 34 55
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int fib(int n)
{
    if (n <= 2)
    {
        return 1;
    }
    return fib(n - 1) + fib(n - 2);
}

int main(void)
{
    int n, i;
    scanf("%d", &n);
    for (i = 1; i <= n; i++)
    {
        if (i > 1)
        {
            printf(" ");
        }
        printf("%d", fib(i));
    }
    printf("\n");
    return 0;
}
```

종료 조건은 첫째 항과 둘째 항인 `n <= 2`입니다. `fib(n)`은 자기 자신을 두 번 부르므로 호출이 가지처럼 퍼집니다. 예를 들어 `fib(4)`는 `fib(3)`과 `fib(2)`를 부르고, `fib(3)`은 다시 `fib(2)`와 `fib(1)`을 부릅니다. 공백은 둘째 수부터 수 앞에 출력해서 마지막 수 뒤에 공백이 남지 않게 합니다.

</details>

#### 25. 함수로 만드는 피라미드

두 함수를 만들어 높이 h의 별 피라미드를 출력하세요.

- `void print_repeat(char c, int count)`: 문자 c를 count번 출력합니다. 줄은 바꾸지 않습니다.
- `void print_pyramid(int height)`: `print_repeat`을 호출해 피라미드를 출력합니다. i번째 줄(1부터 시작)은 공백 `height - i`개와 별 `2 * i - 1`개로 이루어집니다.

`main`은 높이를 입력받아 `print_pyramid`만 호출합니다. 줄 끝에는 공백을 출력하지 않습니다.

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

void print_repeat(char c, int count)
{
    int i;
    for (i = 0; i < count; i++)
    {
        printf("%c", c);
    }
}

void print_pyramid(int height)
{
    int i;
    for (i = 1; i <= height; i++)
    {
        print_repeat(' ', height - i);
        print_repeat('*', 2 * i - 1);
        printf("\n");
    }
}

int main(void)
{
    int h;
    scanf("%d", &h);
    print_pyramid(h);
    return 0;
}
```

높이 4일 때 각 줄은 다음과 같습니다.

| i | 공백 `height - i` | 별 `2 * i - 1` |
|---|---|---|
| 1 | 3 | 1 |
| 2 | 2 | 3 |
| 3 | 1 | 5 |
| 4 | 0 | 7 |

`print_repeat`을 한 번 만들어 두니 공백과 별을 같은 함수로 출력할 수 있습니다. `print_repeat`과 `print_pyramid`에 모두 `i`가 있지만 서로 다른 지역 변수라서 섞이지 않습니다.

</details>

---

[<< 이전 문서](./09-one-dimensional-array.md) / [다음 문서 >>](./11-challenge-1.md)

[상위 문서로 돌아가기](./README.md)
