# Chapter 12 포인터의 이해

## 학습 목표

- 주소를 담는 변수인 포인터를 `int *p = &n;`처럼 선언하고 초기화할 수 있다.
- 포인터 변수에 든 값(주소)과 포인터 변수 자신의 주소를 구분해 그림으로 그릴 수 있다.
- 역참조 연산자 `*`로 포인터가 가리키는 변수의 값을 읽고 바꿀 수 있다.
- `*`가 곱셈, 포인터 선언, 역참조 가운데 어떤 뜻으로 쓰였는지 구분할 수 있다.
- 포인터가 가리키는 대상을 바꾸고, 값 복사(`*pa = *pb`)와 주소 복사(`pa = pb`)의 차이를 설명할 수 있다.
- 포인터의 자료형을 가리킬 변수의 자료형과 맞춰야 하는 이유를 설명할 수 있다.
- `sizeof`로 포인터의 크기를 출력하고, 가리키는 자료형과 상관없이 64비트 프로그램에서 8바이트인 이유를 설명할 수 있다.
- 초기화하지 않은 포인터가 위험한 이유를 설명하고, `NULL`로 초기화한 뒤 검사하고 쓸 수 있다.
- `scanf`에 `&변수`를 넘기던 이유를 포인터로 다시 설명하고, 포인터 변수를 `scanf`에 넘겨 입력받을 수 있다.

## 본문

### 12-1 주소 다시 보기

Chapter 06에서 메모리와 주소를 다뤘습니다. 핵심만 다시 정리합니다.

- **메모리**는 1바이트짜리 칸이 줄지어 있는 공간이고, 칸마다 번호가 붙어 있습니다. 이 번호가 **주소**입니다.
- **변수**는 메모리의 칸에 붙인 이름입니다. 여러 칸을 차지하는 변수의 주소는 첫 칸의 주소입니다.
- 변수 이름 앞에 **주소 연산자** `&`를 붙이면 그 변수의 주소를 구합니다. 주소는 `%p`로 출력합니다.

```c
#include <stdio.h>

int main(void)
{
    int gold = 500;

    printf("gold의 값  : %d\n", gold);
    printf("gold의 주소: %p\n", &gold);
    return 0;
}
```

**실행 결과(한 예)**

```text
gold의 값  : 500
gold의 주소: 00000052D7EFF934
```

- 값 `500`은 언제나 같고, 주소는 실행할 때마다 달라질 수 있습니다.
- Visual Studio 64비트 프로그램은 주소를 16진수 16자리로 출력합니다.

그런데 이 주소는 `printf`로 한 번 출력하고 끝났습니다. 주소를 어딘가에 담아 두었다가 나중에 그 주소로 찾아가 값을 읽거나 바꾸려면, 주소를 담는 변수가 필요합니다.

주소를 `int` 변수에 담으면 될 것 같지만 크기가 맞지 않습니다. 16진수 한 자리는 4비트이므로 16자리 주소는 16 × 4 = 64비트, 곧 8바이트입니다. `int`는 4바이트라서 주소를 다 담지 못합니다. 그래서 C에는 주소만 담는 변수가 따로 있습니다.

### 12-2 포인터 변수 만들기

**포인터**는 주소를 담는 변수입니다. 포인터에 어떤 변수의 주소가 들어 있으면 "포인터가 그 변수를 **가리킨다**"고 말합니다. 이름의 pointer도 "가리키는 것"이라는 뜻입니다.

포인터 변수는 자료형과 이름 사이에 `*`를 붙여 선언합니다.

```c
int *p;
```

```text
int   *   p ;
 │    │   └─ 변수 이름
 │    └───── 이 변수는 포인터라는 표시
 └────────── 가리킬 변수의 자료형: int
```

`int *p;`는 "`p`는 `int` 변수를 가리키는 포인터"라고 읽습니다. `p`의 자료형을 **`int *`**라고 적고 "인트 포인터"라고 읽습니다. 여기에 `&`로 구한 주소를 넣습니다.

```c
#include <stdio.h>

int main(void)
{
    int gold = 500;
    int *p = &gold;

    printf("&gold : %p\n", &gold);
    printf("p     : %p\n", p);
    printf("같은가: %d\n", p == &gold);
    return 0;
}
```

**실행 결과(한 예)**

```text
&gold : 0000001B6A4FF7B4
p     : 0000001B6A4FF7B4
같은가: 1
```

- `int *p = &gold;`는 포인터 `p`를 만들면서 `gold`의 주소로 초기화합니다.
- `p`를 `%p`로 출력하면 `&gold`와 똑같은 주소가 나옵니다. `p` 안에 든 값이 바로 `gold`의 주소이기 때문입니다.
- 비교 연산자 `==`는 주소끼리도 비교할 수 있습니다. 두 주소가 같으므로 결과는 1입니다.

메모리를 그림으로 그리면 다음과 같습니다. 그림의 주소는 이해하기 쉽게 작은 번호를 씁니다.

```text
주소      메모리
         ┌──────────┐
0x1000   │   500    │  gold  (int, 4바이트)
         └──────────┘
              ▲
              │ p가 gold를 가리킴
              │
         ┌──────────┐
0x2000   │  0x1000  │  p     (int *, 8바이트)
         └──────────┘
```

`gold` 칸에는 값 500이 있고, `p` 칸에는 `gold`의 주소 `0x1000`이 있습니다. 칸 안에 든 것이 주소이므로 화살표로 그 주소의 칸을 가리키게 그립니다.

Chapter 06의 사물함 예로 보면, `gold`는 책이 든 사물함이고 `p`는 그 사물함 번호를 적어 둔 쪽지입니다. 쪽지에는 책이 아니라 번호가 적혀 있지만, 번호를 알면 언제든 그 사물함을 열 수 있습니다.

**선언과 대입을 나눠 쓰기**

포인터도 다른 변수처럼 먼저 선언하고 나중에 주소를 넣을 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int level = 3;
    int *p;

    p = &level;
    printf("p     : %p\n", p);
    printf("&level: %p\n", &level);
    return 0;
}
```

**실행 결과(한 예)**

```text
p     : 000000C4E21FF6F4
&level: 000000C4E21FF6F4
```

대입할 때는 `p = &level;`처럼 `*` 없이 씁니다. `*`는 선언할 때 "포인터"라는 표시로 한 번만 붙이고, 그 뒤로 변수 이름은 `p`입니다. 그래서 다음 두 코드는 같은 뜻입니다.

| 한 줄로 | 두 줄로 |
|---|---|
| `int *p = &level;` | `int *p;`<br>`p = &level;` |

**띄어쓰기**

`*`의 앞뒤 띄어쓰기는 뜻에 영향을 주지 않습니다. 아래 세 줄은 모두 같은 선언입니다. 이 과정은 첫 번째 모양을 씁니다.

```c
int *p;
int* p;
int * p;
```

### 12-3 포인터 변수도 변수다

포인터도 변수이므로 자기 칸과 자기 주소가 있습니다. `p` 칸 안의 값은 `gold`의 주소이고, `p` 칸 자체의 주소는 `&p`로 구합니다.

```c
#include <stdio.h>

int main(void)
{
    int gold = 500;
    int *p = &gold;

    printf("gold 칸: 값 %d, 주소 %p\n", gold, &gold);
    printf("p 칸   : 값 %p, 주소 %p\n", p, &p);
    return 0;
}
```

**실행 결과(한 예)**

```text
gold 칸: 값 500, 주소 0000003A1C6FF7F4
p 칸   : 값 0000003A1C6FF7F4, 주소 0000003A1C6FF818
```

- 첫 줄의 `gold`의 주소와 둘째 줄의 `p`의 값이 같습니다.
- 둘째 줄의 마지막 주소는 `p` 칸이 있는 곳입니다. `gold`의 주소와 다릅니다.

네 가지 식을 표로 정리하면 다음과 같습니다. 주소는 12-2 그림의 번호를 씁니다.

| 식 | 뜻 | 값 |
|---|---|---|
| `gold` | `gold` 칸 안의 값 | `500` |
| `&gold` | `gold` 칸의 주소 | `0x1000` |
| `p` | `p` 칸 안의 값 | `0x1000` |
| `&p` | `p` 칸의 주소 | `0x2000` |

포인터의 주소 `&p`를 담는 포인터도 만들 수 있으며, Chapter 17에서 다룹니다.

### 12-4 역참조 `*`로 값 읽기

포인터에 든 주소로 찾아가서 그 칸의 값을 읽으려면 포인터 이름 앞에 `*`를 붙입니다. 이 `*`를 **역참조 연산자**라고 하고, `*p`처럼 주소를 따라가 값에 닿는 것을 **역참조**라고 합니다. Visual Studio의 오류 메시지에서는 같은 뜻으로 **간접 참조**라는 말을 씁니다.

```c
#include <stdio.h>

int main(void)
{
    int gold = 500;
    int *p = &gold;

    printf("gold: %d\n", gold);
    printf("*p  : %d\n", *p);

    gold = 800;
    printf("gold를 바꾼 뒤 *p: %d\n", *p);
    return 0;
}
```

**실행 결과**

```text
gold: 500
*p  : 500
gold를 바꾼 뒤 *p: 800
```

`*p`는 다음 순서로 계산됩니다.

```text
*p
 │ ① p 칸 안의 값을 꺼냄        → 0x1000
 │ ② 0x1000번 칸으로 찾아감      → gold 칸
 │ ③ p가 int *이므로 int로 읽음  → 500
 ▼
500
```

- `*p`는 `p`가 가리키는 칸, 곧 `gold`의 값을 읽습니다. 그래서 `gold`와 같은 500이 나옵니다.
- `gold`를 800으로 바꾼 뒤 `*p`를 읽으면 800이 나옵니다. `p`는 값을 복사해 둔 것이 아니라 주소만 들고 있으므로, `*p`를 쓸 때마다 그 순간 `gold` 칸에 든 값을 읽습니다.

`p`와 `*p`를 헷갈리지 않도록 나란히 출력해 봅니다.

```c
#include <stdio.h>

int main(void)
{
    int gold = 500;
    int *p = &gold;

    printf("p : %p\n", p);
    printf("*p: %d\n", *p);
    return 0;
}
```

**실행 결과(한 예)**

```text
p : 0000008E3B0FF994
*p: 500
```

| 식 | 읽는 법 | 결과 | 형식 지정자 |
|---|---|---|---|
| `p` | 포인터 `p` 안의 값 | 주소 | `%p` |
| `*p` | `p`가 가리키는 칸의 값 | `int` 값 500 | `%d` |

### 12-5 역참조로 값 바꾸기

`*p`는 읽을 때만 쓰는 것이 아닙니다. 대입 연산자의 왼쪽에 `*p`를 쓰면 `p`가 가리키는 칸에 값을 넣습니다. 그 칸이 `hp`라면 `hp`의 값이 바뀝니다.

```c
#include <stdio.h>

int main(void)
{
    int hp = 100;
    int *p = &hp;

    *p = 70;
    printf("*p = 70 뒤 hp: %d\n", hp);

    *p = *p - 20;
    printf("*p = *p - 20 뒤 hp: %d\n", hp);

    *p += 5;
    printf("*p += 5 뒤 hp: %d\n", hp);

    (*p)++;
    printf("(*p)++ 뒤 hp: %d\n", hp);
    return 0;
}
```

**실행 결과**

```text
*p = 70 뒤 hp: 70
*p = *p - 20 뒤 hp: 50
*p += 5 뒤 hp: 55
(*p)++ 뒤 hp: 56
```

- `*p = 70;`은 "`p`가 가리키는 칸에 70을 넣어라"는 뜻입니다. 그 칸이 `hp`이므로 `hp`가 70이 됩니다. 코드 어디에도 `hp =`가 없는데 `hp`가 바뀌었습니다.
- `*p = *p - 20;`의 오른쪽 `*p`는 지금 값 70을 읽고, 왼쪽 `*p`는 그 칸에 50을 씁니다. `hp = hp - 20;`과 같은 일을 합니다.
- 복합 대입 연산자 `+=`도 `*p`에 그대로 쓸 수 있습니다.
- 증가 연산자는 `(*p)++`처럼 괄호로 묶습니다. `*p++`라고 쓰면 값이 아니라 포인터 `p` 자체를 움직이는 다른 식이 되며, 이 식은 Chapter 14에서 다룹니다.

`*p = 70;`이 실행되는 모습을 그림으로 보면 다음과 같습니다.

```text
실행 전                         *p = 70; 실행 후
┌──────────┐                   ┌──────────┐
│   100    │  hp  (0x1000)     │    70    │  hp  (0x1000)
└──────────┘                   └──────────┘
     ▲                              ▲
┌──────────┐                   ┌──────────┐
│  0x1000  │  p                │  0x1000  │  p   ← p는 그대로
└──────────┘                   └──────────┘
```

바뀌는 것은 `p`가 가리키는 칸(`hp`)이고, `p` 칸 안의 주소는 그대로입니다.

사물함으로 말하면, 쪽지(`p`)에 적힌 번호로 사물함을 열어 그 안의 물건을 바꾼 것입니다. 쪽지 자체는 바뀌지 않습니다.

### 12-6 `*`와 `&` 정리

`*`는 지금까지 세 가지 뜻으로 나왔습니다. 쓰인 자리를 보면 구분할 수 있습니다.

| 쓰인 자리 | 뜻 | 예 |
|---|---|---|
| 값 `*` 값 (양쪽에 값) | 곱셈 | `price * 3` |
| 선언에서 자료형 뒤 | 이 변수는 포인터 | `int *p;` |
| 식에서 포인터 이름 앞 | 역참조 | `*p = 10;` |

한 줄에 두 뜻이 함께 나오는 예입니다.

```c
#include <stdio.h>

int main(void)
{
    int price = 300;
    int *p = &price;
    int total = *p * 3;

    printf("total: %d\n", total);
    return 0;
}
```

**실행 결과**

```text
total: 900
```

- `int *p`의 `*`는 선언에서 포인터라는 표시입니다.
- `*p * 3`의 첫 번째 `*`는 `p` 앞에 붙은 역참조라서 300을 읽고, 두 번째 `*`는 양쪽에 값이 있는 곱셈입니다. 300 × 3 = 900입니다.

`&`와 역참조 `*`는 서로 반대 방향의 연산입니다. `&`는 변수에서 주소로 가고, `*`는 주소에서 변수로 갑니다.

```text
          &  (주소 구하기)
  price ─────────────────▶ 0x1000
        ◀─────────────────
          *  (역참조)
```

그래서 둘을 연달아 쓰면 제자리로 돌아옵니다.

```c
#include <stdio.h>

int main(void)
{
    int price = 300;
    int *p = &price;

    printf("*&price    : %d\n", *&price);
    printf("&*p == p   : %d\n", &*p == p);
    printf("*p == price: %d\n", *p == price);
    return 0;
}
```

**실행 결과**

```text
*&price    : 300
&*p == p   : 1
*p == price: 1
```

- `*&price`: `&price`로 주소를 구하고, 그 주소를 `*`로 따라가면 다시 `price`입니다.
- `&*p`: `*p`는 `price` 칸이고, 그 칸의 주소는 `p`에 든 주소와 같습니다.
- `p`가 `price`를 가리키는 동안 `*p`는 `price`와 같은 칸을 뜻합니다.

**자주 하는 실수: 대입할 때 `*` 붙이기**

선언 `int *p = &price;`를 보고 대입도 `*p = &price;`로 쓰기 쉽습니다. 하지만 선언이 아닌 곳의 `*p`는 역참조이므로 `*p = &price;`는 "`p`가 가리키는 `int` 칸에 주소를 넣어라"는 전혀 다른 뜻이 됩니다. 포인터에 주소를 넣을 때는 `p = &price;`로 씁니다.

| 코드 | 뜻 |
|---|---|
| `int *p = &price;` | 선언하면서 `p`에 `price`의 주소를 넣음 |
| `p = &price;` | `p`에 `price`의 주소를 넣음 |
| `*p = 300;` | `p`가 가리키는 칸에 300을 넣음 |

### 12-7 가리키는 대상 바꾸기

포인터에 다른 주소를 대입하면 다른 변수를 가리키게 됩니다.

```c
#include <stdio.h>

int main(void)
{
    int a = 10;
    int b = 20;
    int *p = &a;

    printf("*p = %d\n", *p);

    p = &b;
    printf("*p = %d\n", *p);

    *p = 99;
    printf("a = %d, b = %d\n", a, b);
    return 0;
}
```

**실행 결과**

```text
*p = 10
*p = 20
a = 10, b = 99
```

| 줄 | `p`가 가리키는 변수 | `*p` | `a` | `b` |
|---|---|---|---|---|
| `int *p = &a;` | `a` | 10 | 10 | 20 |
| `p = &b;` | `b` | 20 | 10 | 20 |
| `*p = 99;` | `b` | 99 | 10 | 99 |

- `p = &b;`로 `p` 안의 주소가 `b`의 주소로 바뀝니다. 이제 `*p`는 `b`입니다.
- 그 뒤의 `*p = 99;`는 `b`를 바꾸고 `a`는 건드리지 않습니다.

**포인터 두 개가 같은 변수를 가리키기**

포인터끼리 대입하면 주소가 복사됩니다. 그러면 두 포인터가 같은 변수를 가리킵니다.

```c
#include <stdio.h>

int main(void)
{
    int score = 50;
    int *p1 = &score;
    int *p2 = p1;

    *p1 = 80;
    printf("*p2 = %d\n", *p2);
    printf("p1 == p2: %d\n", p1 == p2);
    return 0;
}
```

**실행 결과**

```text
*p2 = 80
p1 == p2: 1
```

```text
┌──────────┐
│    80    │  score (0x1000)
└──────────┘
   ▲      ▲
   │      │
┌──────┐ ┌──────┐
│0x1000│ │0x1000│
└──────┘ └──────┘
   p1       p2
```

- `int *p2 = p1;`은 `p1` 안의 주소 `0x1000`을 `p2`에 복사합니다. `score`의 값 50을 복사한 것이 아닙니다.
- `p1`과 `p2`가 같은 칸을 가리키므로 `*p1`로 바꾼 값을 `*p2`로 읽을 수 있습니다.

**값 복사와 주소 복사**

`*pa = *pb;`와 `pa = pb;`는 비슷해 보이지만 하는 일이 다릅니다.

```c
#include <stdio.h>

int main(void)
{
    int a = 1;
    int b = 2;
    int *pa = &a;
    int *pb = &b;

    *pa = *pb;
    printf("*pa = *pb 뒤: a = %d, b = %d\n", a, b);

    b = 3;
    pa = pb;
    *pa = 7;
    printf("pa = pb 뒤  : a = %d, b = %d\n", a, b);
    return 0;
}
```

**실행 결과**

```text
*pa = *pb 뒤: a = 2, b = 2
pa = pb 뒤  : a = 2, b = 7
```

| 코드 | 복사되는 것 | 결과 |
|---|---|---|
| `*pa = *pb;` | `pb`가 가리키는 칸의 **값** | `a`에 `b`의 값 2가 들어감. `pa`는 여전히 `a`를 가리킴 |
| `pa = pb;` | `pb` 안의 **주소** | `pa`도 `b`를 가리킴. `a`, `b`의 값은 그대로 |

- `*pa = *pb;`는 `a = b;`와 같습니다. 그래서 `a`가 2가 됩니다.
- `pa = pb;` 뒤에는 `pa`가 `b`를 가리키므로 `*pa = 7;`은 `b`를 바꿉니다. `a`는 2 그대로입니다.

### 12-8 포인터의 자료형

`int`만 가리킬 수 있는 것은 아닙니다. 가리킬 변수의 자료형을 앞에 적어 `double *`, `char *` 포인터를 만듭니다.

```c
#include <stdio.h>

int main(void)
{
    double speed = 1.5;
    char grade = 'B';
    double *pd = &speed;
    char *pc = &grade;

    *pd = *pd * 2;
    *pc = 'A';

    printf("speed: %.1f\n", speed);
    printf("grade: %c\n", grade);
    return 0;
}
```

**실행 결과**

```text
speed: 3.0
grade: A
```

- `double *pd`는 `double` 변수를 가리키는 포인터입니다. `*pd * 2`는 1.5 × 2 = 3.0을 `speed`에 넣습니다.
- `char *pc`는 `char` 변수를 가리키는 포인터입니다. `*pc = 'A';`로 `grade`가 `'A'`가 됩니다.
- 포인터로 읽은 값을 출력할 때의 형식 지정자는 가리키는 변수와 같습니다. `*pd`는 `%f`, `*pc`는 `%c`입니다.

**자료형을 맞춰야 하는 이유**

포인터 안에 든 것은 주소 하나뿐입니다. 주소는 "어디서부터"만 알려 주고 "몇 칸을 어떤 모양으로" 읽을지는 알려 주지 않습니다. 그 정보는 포인터의 자료형이 줍니다.

| 포인터 | `*`로 읽고 쓰는 칸 수 | 해석하는 모양 |
|---|---|---|
| `char *` | 1바이트 | `char` |
| `int *` | 4바이트 | `int` |
| `double *` | 8바이트 | `double` |

그래서 `double` 변수를 `int *`로 가리키면 엉뚱한 값이 나옵니다.

```c
#include <stdio.h>

int main(void)
{
    double d = 3.5;
    int *p = &d;

    printf("d  = %f\n", d);
    printf("*p = %d\n", *p);
    return 0;
}
```

빌드하면 경고 C4133이 나옵니다. "`double *`를 `int *`에 넣으려 해서 형식이 맞지 않는다"는 뜻입니다. 경고라서 실행은 됩니다.

**실행 결과**

```text
d  = 3.500000
*p = 0
```

```text
d (double, 8바이트)
┌────┬────┬────┬────┬────┬────┬────┬────┐
│ 00 │ 00 │ 00 │ 00 │ 00 │ 00 │ 0C │ 40 │   3.5를 담은 8바이트(16진수)
└────┴────┴────┴────┴────┴────┴────┴────┘
 └───── *p가 읽는 곳 ─────┘
        int 4바이트
```

`*p`는 `p`가 `int *`이므로 `d`의 주소에서 4바이트만 꺼내 정수로 읽습니다. 3.5를 실수 모양으로 담은 8바이트 중 앞쪽 4바이트는 모두 0이라서 `*p`는 0입니다. 값 3.5는 그대로 있는데 읽는 방법이 틀려서 엉뚱한 값이 나온 것입니다. Chapter 06에서 `double` 변수에 `%f`로 입력받았을 때 0이 나온 것과 같은 원리입니다. 포인터의 자료형은 언제나 가리킬 변수의 자료형과 맞춥니다.

### 12-9 포인터의 크기

`sizeof`로 포인터의 크기를 확인합니다.

```c
#include <stdio.h>

int main(void)
{
    printf("char *     : %zu\n", sizeof(char *));
    printf("int *      : %zu\n", sizeof(int *));
    printf("double *   : %zu\n", sizeof(double *));
    printf("long long *: %zu\n", sizeof(long long *));
    return 0;
}
```

**실행 결과**

```text
char *     : 8
int *      : 8
double *   : 8
long long *: 8
```

`char`는 1바이트, `double`은 8바이트로 크기가 다른데, 그 변수들을 가리키는 포인터는 모두 8바이트입니다. 포인터에 담기는 것은 가리키는 변수의 값이 아니라 주소이고, 64비트 프로그램의 주소는 어느 변수의 주소든 64비트(8바이트)이기 때문입니다. 작은 집이든 큰 집이든 주소를 적은 쪽지의 길이는 같은 것과 같습니다.

변수, 포인터, 역참조한 값의 크기를 나란히 비교합니다.

```c
#include <stdio.h>

int main(void)
{
    int n = 10;
    double d = 2.5;
    char c = 'A';
    int *pn = &n;
    double *pd = &d;
    char *pc = &c;

    printf("n: %zu, pn: %zu, *pn: %zu\n", sizeof(n), sizeof(pn), sizeof(*pn));
    printf("d: %zu, pd: %zu, *pd: %zu\n", sizeof(d), sizeof(pd), sizeof(*pd));
    printf("c: %zu, pc: %zu, *pc: %zu\n", sizeof(c), sizeof(pc), sizeof(*pc));
    return 0;
}
```

**실행 결과**

```text
n: 4, pn: 8, *pn: 4
d: 8, pd: 8, *pd: 8
c: 1, pc: 8, *pc: 1
```

| 식 | 뜻 | 크기 |
|---|---|---|
| `sizeof(pn)` | 포인터 변수 자체 | 언제나 8 |
| `sizeof(*pn)` | 포인터가 가리키는 `int` | 4 |
| `sizeof(*pc)` | 포인터가 가리키는 `char` | 1 |

`sizeof(*pn)`은 `pn`이 가리키는 `int` 하나의 크기라서 `sizeof(n)`과 같습니다. 포인터의 크기와 가리키는 대상의 크기는 다른 것입니다.

**32비트 프로그램에서는 4바이트**

포인터의 크기는 프로그램이 64비트인지 32비트인지에 따라 다릅니다. Visual Studio에서 직접 바꿔 확인할 수 있습니다.

1. Visual Studio 위쪽 도구 모음에서 「Debug」 오른쪽에 있는 칸(솔루션 플랫폼)을 봅니다. 지금은 「x64」가 선택되어 있습니다. x64가 64비트 프로그램입니다.
2. 그 칸의 ▼를 눌러 「x86」을 고릅니다. x86이 32비트 프로그램입니다.
3. Ctrl+F5로 첫 번째 예제를 다시 실행합니다.

**실행 결과(x86)**

```text
char *     : 4
int *      : 4
double *   : 4
long long *: 4
```

32비트 프로그램의 주소는 32비트(4바이트)이므로 포인터도 모두 4바이트입니다. `%p`로 주소를 출력하면 16자리가 아니라 8자리 16진수가 나옵니다. 확인했으면 같은 칸을 다시 「x64」로 바꿉니다. 이 과정의 예제는 모두 x64 기준입니다.

**선언할 때 주의: `int* p, q;`**

여러 포인터를 한 줄에 선언할 때는 이름마다 `*`를 붙여야 합니다. `*`는 자료형이 아니라 바로 뒤의 이름 하나에만 붙기 때문입니다.

```c
#include <stdio.h>

int main(void)
{
    int n = 5;
    int* p, q;

    p = &n;
    q = 7;
    printf("sizeof(p) = %zu\n", sizeof(p));
    printf("sizeof(q) = %zu\n", sizeof(q));
    return 0;
}
```

**실행 결과**

```text
sizeof(p) = 8
sizeof(q) = 4
```

`int* p, q;`는 `int`처럼 붙여 써서 둘 다 포인터로 보이지만, 실제로는 `p`만 `int *`이고 `q`는 그냥 `int`입니다. `sizeof`로 확인하면 `q`는 4바이트 `int`입니다. 포인터 두 개를 선언하려면 다음처럼 씁니다.

```c
int *p, *q;
```

이 과정이 `*`를 이름 쪽에 붙여 `int *p`로 쓰는 것도 이 실수를 막기 위해서입니다.

### 12-10 초기화하지 않은 포인터

값을 넣지 않은 지역 변수에는 쓰레기값이 들어 있습니다(Chapter 03). 포인터도 마찬가지입니다. 그런데 포인터의 쓰레기값은 쓰레기 **주소**라서, 역참조하는 순간 아무 곳이나 읽거나 쓰게 됩니다.

```c
#include <stdio.h>

int main(void)
{
    int *p;

    printf("p에 든 주소: %p\n", p);
    *p = 10;
    printf("10을 넣었습니다\n");
    return 0;
}
```

이 코드를 Ctrl+F5로 실행하면 빌드가 실패합니다. 오류 목록에 오류 C4700 "초기화되지 않은 'p' 지역 변수를 사용했습니다"가 보입니다. Chapter 03의 쓰레기값 예제와 같은 오류이고, SDL 검사가 이 실수를 막아 준 것입니다.

무슨 일이 일어나는지 보기 위해 Chapter 03과 같은 방법으로 두 설정을 잠시 바꿉니다.

1. 솔루션 탐색기에서 프로젝트 이름을 마우스 오른쪽 단추로 클릭하고 「속성」을 클릭합니다.
2. 「구성 속성」 → 「C/C++」 → 「일반」 → 「SDL 검사」를 「아니요(/sdl-)」로 바꿉니다.
3. 「구성 속성」 → 「C/C++」 → 「코드 생성」 → 「기본 런타임 검사」를 `/RTCs`가 적힌 항목(스택 프레임)으로 바꿉니다.
4. 「확인」을 누르고 Ctrl+F5로 실행합니다.

**실행 결과**

```text
p에 든 주소: CCCCCCCCCCCCCCCC
```

- 디버그 빌드는 값을 넣지 않은 지역 변수 칸을 16진수 `CC`로 채워 둡니다. `int`에서는 이 무늬가 `-858993460`으로 보였고, 8바이트 포인터에서는 `CCCCCCCCCCCCCCCC`라는 주소로 보입니다.
- 이 주소에는 프로그램이 쓸 수 있는 메모리가 없습니다. 그래서 `*p = 10;`에서 프로그램이 비정상 종료되고, 둘째 `printf`는 실행되지 않습니다. 콘솔 창에는 프로그램이 `-1073741819` 코드로 종료되었다는 줄이 보입니다. 이 코드는 16진수로 `0xC0000005`이고, 쓸 수 없는 메모리에 접근했다는 **액세스 위반**을 뜻합니다.
- F5로 디버그하며 실행하면 Visual Studio가 `*p = 10;` 줄에서 멈추고 「예외 발생」 창에 액세스 위반이라고 알려 줍니다.

더 위험한 것은 프로그램이 멈추지 않는 경우입니다. 디버그 빌드가 아니거나 다른 컴파일러를 쓰면 쓰레기 주소가 우연히 다른 변수의 주소일 수 있습니다. 그러면 `*p = 10;`은 오류 없이 실행되고, 상관없는 변수의 값이 몰래 10으로 바뀝니다. 게임에서 갑자기 아이템 개수나 체력이 이상해지는 버그가 되며, 원인을 찾기가 아주 어렵습니다.

확인이 끝나면 설정을 원래대로 되돌립니다. 「SDL 검사」는 「예(/sdl)」로, 「기본 런타임 검사」는 `/RTC1`이 적힌 항목(둘 다)으로 바꾸고 「확인」을 누릅니다.

해결 방법은 포인터를 선언할 때 반드시 초기화하는 것입니다. 가리킬 변수가 있으면 그 주소로, 아직 가리킬 변수가 없으면 12-11의 `NULL`로 초기화합니다.

### 12-11 `NULL`: 아무것도 가리키지 않는 포인터

**`NULL`**은 "아무 곳도 가리키지 않는다"는 뜻의 특별한 포인터 값입니다. 값은 0이고, 0번 주소는 프로그램이 절대 쓰지 않는 자리로 정해져 있습니다. `NULL`은 `stdio.h` 안에 정해져 있으므로 `#include <stdio.h>`만 있으면 쓸 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int *p = NULL;

    printf("p: %p\n", p);
    printf("p == NULL: %d\n", p == NULL);
    return 0;
}
```

**실행 결과**

```text
p: 0000000000000000
p == NULL: 1
```

- `NULL`을 `%p`로 출력하면 0이 16자리로 나옵니다. 실행할 때마다 달라지지 않습니다.
- `p == NULL`로 포인터가 아무것도 가리키지 않는지 검사할 수 있습니다.

**쓰기 전에 검사하기**

쓰레기 주소는 정상 주소와 구별할 방법이 없지만, `NULL`은 `if`로 확인할 수 있습니다. 그래서 가리킬 대상이 아직 없는 포인터는 `NULL`로 초기화하고, 역참조하기 전에 `NULL`이 아닌지 검사합니다.

```c
#include <stdio.h>

int main(void)
{
    int hp = 100;
    int *target = NULL;

    if (target != NULL)
    {
        *target -= 30;
        printf("대상의 체력: %d\n", *target);
    }
    else
    {
        printf("공격할 대상이 없습니다\n");
    }

    target = &hp;

    if (target != NULL)
    {
        *target -= 30;
        printf("대상의 체력: %d\n", *target);
    }
    else
    {
        printf("공격할 대상이 없습니다\n");
    }
    return 0;
}
```

**실행 결과**

```text
공격할 대상이 없습니다
대상의 체력: 70
```

- 처음에는 `target`이 `NULL`이므로 `*target`을 쓰지 않고 `else`로 갑니다.
- `target = &hp;` 뒤에는 `NULL`이 아니므로 `*target -= 30;`으로 `hp`가 70이 됩니다.

**`NULL`을 역참조하면**

검사 없이 `NULL` 포인터를 역참조하면 0번 주소에 접근하게 되고, 프로그램이 비정상 종료됩니다.

```c
#include <stdio.h>

int main(void)
{
    int *p = NULL;

    printf("시작\n");
    *p = 10;
    printf("끝\n");
    return 0;
}
```

**실행 결과**

```text
시작
```

`*p = 10;`에서 12-10과 같은 액세스 위반으로 프로그램이 멈추고 `끝`은 출력되지 않습니다. 콘솔 창에는 역시 `-1073741819` 코드로 종료되었다는 줄이 보입니다. 쓰레기 주소와 달리 `NULL`은 언제나 같은 곳에서 확실히 멈추므로, 실수가 다른 변수를 몰래 망가뜨리지 않고 바로 드러납니다.

| 포인터 상태 | 들어 있는 주소 | 검사 | 역참조하면 |
|---|---|---|---|
| 초기화하지 않음 | 알 수 없는 쓰레기 주소 | 할 수 없음 | 멈추거나, 다른 변수를 몰래 바꿈 |
| `NULL` | 0 | `p == NULL`로 가능 | 언제나 멈춤 |
| `&변수` | 그 변수의 주소 | `p != NULL` | 그 변수를 읽고 씀 |

**입력에 따라 대상 고르기**

포인터는 "어느 변수를 다룰지"를 실행 중에 정할 때 쓸모가 있습니다. 입력한 번호에 따라 몬스터 하나를 가리키고, 공격 코드는 포인터로 한 번만 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int slime_hp = 50;
    int goblin_hp = 90;
    int choice = 0;
    int *target = NULL;

    printf("공격할 몬스터(1: 슬라임, 2: 고블린): ");
    scanf("%d", &choice);

    if (choice == 1)
    {
        target = &slime_hp;
    }
    else if (choice == 2)
    {
        target = &goblin_hp;
    }

    if (target != NULL)
    {
        *target -= 30;
        printf("공격 성공! 남은 체력: %d\n", *target);
    }
    else
    {
        printf("없는 번호입니다\n");
    }

    printf("슬라임 %d, 고블린 %d\n", slime_hp, goblin_hp);
    return 0;
}
```

**실행 화면 1** (입력 `1`)

```text
공격할 몬스터(1: 슬라임, 2: 고블린): 1
공격 성공! 남은 체력: 20
슬라임 20, 고블린 90
```

**실행 화면 2** (입력 `2`)

```text
공격할 몬스터(1: 슬라임, 2: 고블린): 2
공격 성공! 남은 체력: 60
슬라임 50, 고블린 60
```

**실행 화면 3** (입력 `3`)

```text
공격할 몬스터(1: 슬라임, 2: 고블린): 3
없는 번호입니다
슬라임 50, 고블린 90
```

- 1이나 2를 입력하면 `target`이 그 몬스터의 체력을 가리키고, `*target -= 30;` 한 줄이 그 몬스터의 체력을 깎습니다.
- 3을 입력하면 어느 `if`에도 걸리지 않아 `target`은 처음 값 `NULL` 그대로입니다. 검사 덕분에 `NULL`을 역참조하지 않고 안내 문구를 출력합니다.
- 몬스터가 늘어나도 공격 코드는 그대로 두고 `target`을 정하는 부분만 늘리면 됩니다.

### 12-12 `scanf`와 포인터

Chapter 06에서 `scanf`에는 값을 넣을 변수의 주소를 `&`로 구해서 넘겼습니다. 주소를 담는 변수가 포인터이므로, 이제 그 이유를 포인터로 다시 볼 수 있습니다.

`scanf("%d", &level);`에서 `&level`은 `level`의 주소이고, 자료형은 `int *`입니다. `scanf`의 `%d`는 "`int *` 주소를 받아 그 칸에 정수를 써라"는 뜻입니다. 그렇다면 `level`을 가리키는 포인터를 넘겨도 똑같이 동작해야 합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int level = 0;
    int *p = &level;

    printf("레벨을 입력하세요: ");
    scanf("%d", p);
    printf("level: %d\n", level);
    printf("*p   : %d\n", *p);
    return 0;
}
```

**실행 화면** (입력 `15`)

```text
레벨을 입력하세요: 15
level: 15
*p   : 15
```

- `p` 안에는 `level`의 주소가 들어 있으므로 `scanf("%d", p);`는 `scanf("%d", &level);`과 같습니다.
- `p`는 이미 주소이므로 `&`를 붙이지 않습니다. `scanf("%d", &p);`라고 쓰면 `level`이 아니라 `p` 칸의 주소가 넘어가서, 정수가 엉뚱하게 포인터 `p` 칸에 쓰입니다. Visual Studio는 이때도 경고 C4477을 보여 줍니다.

Chapter 06에서 `&`를 빠뜨렸을 때 본 경고 C4477의 뜻도 이제 정확히 읽을 수 있습니다. "형식 `%d`에는 `int *`가 필요한데 `int`를 넘겼다"는 말은 "`int`를 가리키는 포인터(주소)를 넘겨야 하는데 `int` 값을 넘겼다"는 뜻입니다.

| 넘긴 것 | 넘어가는 값 | `scanf`가 하는 일 |
|---|---|---|
| `&level` | `level`의 주소 (`int *`) | `level`에 정수를 씀 |
| `p` (`p = &level`) | `level`의 주소 (`int *`) | `level`에 정수를 씀 |
| `level` | `level` 안의 정수 값 | 값을 주소로 착각해 엉뚱한 곳에 쓰려다 비정상 종료 |
| `&p` | 포인터 `p` 칸의 주소 | `level`이 아니라 `p` 칸에 정수를 씀 |

**값을 넘기면 왜 안 되는가**

Chapter 10에서 함수에 인자를 넘기면 값이 복사된다고 했습니다(값에 의한 전달). `scanf`도 함수이므로 받는 것은 언제나 복사본입니다. 차이는 무엇을 복사해 주느냐입니다.

```text
① scanf("%d", level) 처럼 값을 넘기면

   main                          scanf
   ┌───────┬─────┐               ┌─────┐
   │ level │  0  │  ── 값 복사 ─▶ │  0  │   0이 어디서 왔는지 모름
   └───────┴─────┘               └─────┘   → level을 바꿀 방법이 없음

② scanf("%d", p) 처럼 주소를 넘기면

   main                          scanf
   ┌───────┬────────┐            ┌────────┐
   │ level │   0    │ ◀───┐      │ 0x1000 │   주소의 복사본
   └───────┴────────┘     │      └────────┘
     (0x1000)             │          │
                          └──────────┘  복사본도 같은 칸을 가리킴
                                       → *주소 = 15 로 level을 바꿈
```

주소를 복사해 주면 복사본도 같은 칸을 가리킵니다. 그래서 `scanf`는 받은 주소를 역참조해 `main`의 `level` 칸에 직접 값을 쓸 수 있습니다. 쪽지를 복사해 줘도 거기 적힌 사물함 번호는 같은 것과 같습니다.

`double` 변수도 같은 방법으로 입력받습니다. 포인터 자료형이 `double *`이고 형식 지정자가 `%lf`라는 점만 다릅니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    double speed = 0.0;
    double *pd = &speed;

    printf("속도를 입력하세요: ");
    scanf("%lf", pd);
    *pd = *pd * 2;
    printf("두 배 속도: %.1f\n", speed);
    return 0;
}
```

**실행 화면** (입력 `1.25`)

```text
속도를 입력하세요: 1.25
두 배 속도: 2.5
```

- `scanf("%lf", pd);`가 `speed`에 1.25를 쓰고, `*pd = *pd * 2;`가 `speed`를 2.5로 바꿉니다.
- `%lf`는 "8바이트 `double` 모양으로 써라"는 뜻이므로 넘기는 주소도 `double` 변수를 가리키는 `double *`여야 합니다.

직접 만든 함수가 주소를 받아 호출한 쪽의 변수를 바꾸게 하는 방법은 Chapter 14에서 다룹니다.

## 연습문제

`scanf`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다. 주소와 크기가 나오는 출력은 Visual Studio x64 기준입니다.

### 쉬움

#### 1. 주소 담기

`int coin = 30;`을 가리키는 포인터 `p`를 만들고, `*p`의 값과 `p == &coin`의 결과를 출력하세요.

입력: 없음

출력:

```text
*p = 30
p == &coin: 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int coin = 30;
    int *p = &coin;

    printf("*p = %d\n", *p);
    printf("p == &coin: %d\n", p == &coin);
    return 0;
}
```

</details>

#### 2. 바뀐 값 읽기

`int hp = 100;`을 가리키는 포인터 `p`를 만든 뒤, `hp = 40;`으로 `hp`를 직접 바꾸고 `*p`를 출력하세요.

입력: 없음

출력:

```text
*p = 40
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int hp = 100;
    int *p = &hp;

    hp = 40;
    printf("*p = %d\n", *p);
    return 0;
}
```

`p`는 주소만 들고 있으므로 `*p`는 읽는 순간의 `hp` 값 40을 읽습니다.

</details>

#### 3. 포인터로 값 넣기

`int gold = 0;`을 포인터로 가리키고, `*포인터`에 대입해 `gold`를 1000으로 만든 뒤 `gold`를 출력하세요. `gold =`는 쓰지 않습니다.

입력: 없음

출력:

```text
gold: 1000
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int gold = 0;
    int *p = &gold;

    *p = 1000;
    printf("gold: %d\n", gold);
    return 0;
}
```

</details>

#### 4. 두 배로 만들기

`int num = 6;`의 값을 포인터를 통해 두 배로 바꾸고, 바꾸기 전과 후의 `num`을 출력하세요.

입력: 없음

출력:

```text
변경 전: 6
변경 후: 12
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int num = 6;
    int *p = &num;

    printf("변경 전: %d\n", num);
    *p = *p * 2;
    printf("변경 후: %d\n", num);
    return 0;
}
```

`*p * 2`의 첫 `*`는 역참조, 둘째 `*`는 곱셈입니다.

</details>

#### 5. 경험치 더하기

`int exp = 10;`을 가리키는 포인터에 복합 대입 연산자를 써서 경험치를 25 늘리고 `exp`를 출력하세요.

입력: 없음

출력:

```text
exp: 35
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int exp = 10;
    int *p = &exp;

    *p += 25;
    printf("exp: %d\n", exp);
    return 0;
}
```

</details>

#### 6. 포인터로 1씩 늘리기

`int count = 0;`을 포인터로 가리키고, `for` 문으로 세 번 반복하며 포인터를 통해 1씩 늘리고 그때마다 `count`를 출력하세요.

입력: 없음

출력:

```text
1
2
3
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int count = 0;
    int *p = &count;
    int i;

    for (i = 0; i < 3; i++)
    {
        (*p)++;
        printf("%d\n", count);
    }
    return 0;
}
```

`*p++`가 아니라 `(*p)++`로 괄호를 씁니다.

</details>

#### 7. `double` 포인터

`double height = 170.5;`를 `double *` 포인터로 가리키고, 포인터를 통해 4.5를 더한 뒤 소수점 아래 1자리로 출력하세요.

입력: 없음

출력:

```text
키: 175.0
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    double height = 170.5;
    double *pd = &height;

    *pd = *pd + 4.5;
    printf("키: %.1f\n", height);
    return 0;
}
```

</details>

#### 8. `char` 포인터로 대문자 만들기

`char ch = 'g';`를 `char *` 포인터로 가리키고, 포인터를 통해 대문자로 바꾼 뒤 `ch`를 출력하세요. 32를 직접 쓰지 말고 `'a' - 'A'`를 쓰세요.

입력: 없음

출력:

```text
G
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char ch = 'g';
    char *pc = &ch;

    *pc = *pc - ('a' - 'A');
    printf("%c\n", ch);
    return 0;
}
```

`'g'`(103)에서 32를 빼면 71, 곧 `'G'`입니다.

</details>

#### 9. 포인터 자료형의 크기

`int *`, `double *`, `char *`의 크기를 `sizeof`로 구해 한 줄에 공백으로 구분해 출력하세요.

입력: 없음

출력:

```text
8 8 8
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    printf("%zu %zu %zu\n", sizeof(int *), sizeof(double *), sizeof(char *));
    return 0;
}
```

64비트 프로그램의 주소는 모두 8바이트이므로 가리키는 자료형과 상관없이 8입니다.

</details>

#### 10. 포인터와 가리키는 값의 크기

`char c = 'Z';`와 그것을 가리키는 포인터 `pc`를 만들고, `sizeof(pc)`와 `sizeof(*pc)`를 출력하세요.

입력: 없음

출력:

```text
sizeof(pc) = 8
sizeof(*pc) = 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char c = 'Z';
    char *pc = &c;

    printf("sizeof(pc) = %zu\n", sizeof(pc));
    printf("sizeof(*pc) = %zu\n", sizeof(*pc));
    return 0;
}
```

`pc`는 주소를 담는 8바이트 포인터이고, `*pc`는 1바이트 `char`입니다.

</details>

#### 11. `NULL` 포인터

`int` 포인터 `p`를 `NULL`로 초기화하고, `p`를 `%p`로 출력한 뒤 `p == NULL`의 결과를 출력하세요.

입력: 없음

출력:

```text
0000000000000000
1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int *p = NULL;

    printf("%p\n", p);
    printf("%d\n", p == NULL);
    return 0;
}
```

</details>

#### 12. 가리키는 대상 바꾸기

`int x = 10;`, `int y = 20;`을 만들고, 포인터 `p` 하나로 먼저 `x`를 가리켜 `*p`를 출력한 뒤, `y`를 가리키게 바꿔 다시 `*p`를 출력하세요.

입력: 없음

출력:

```text
10
20
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int x = 10;
    int y = 20;
    int *p = &x;

    printf("%d\n", *p);
    p = &y;
    printf("%d\n", *p);
    return 0;
}
```

</details>

#### 13. 포인터로 합 구하기

`int a = 4;`, `int b = 9;`를 각각 가리키는 포인터 `p1`, `p2`를 만들고, 합을 출력하세요. 덧셈 식에는 `a`, `b` 대신 `*p1`, `*p2`만 씁니다.

입력: 없음

출력:

```text
13
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a = 4;
    int b = 9;
    int *p1 = &a;
    int *p2 = &b;

    printf("%d\n", *p1 + *p2);
    return 0;
}
```

</details>

#### 14. 포인터로 입력받기

정수 하나를 입력받아 출력하세요. `scanf`에는 `&변수` 대신 그 변수를 가리키는 포인터를 넘깁니다.

입력:

```text
42
```

출력:

```text
입력한 수: 42
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n = 0;
    int *p = &n;

    scanf("%d", p);
    printf("입력한 수: %d\n", n);
    return 0;
}
```

`p`가 이미 `n`의 주소이므로 `&`를 붙이지 않습니다.

</details>

#### 15. 같은 변수를 가리키는 두 포인터

`int score = 0;`을 가리키는 포인터 `p1`을 만들고, `p2`에 `p1`을 대입하세요. `*p1 = 5;`로 바꾼 뒤 `*p2`를 출력하고, 다시 `*p2`를 10배로 만든 뒤 `score`를 출력하세요.

입력: 없음

출력:

```text
5
50
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int score = 0;
    int *p1 = &score;
    int *p2 = p1;

    *p1 = 5;
    printf("%d\n", *p2);
    *p2 = *p2 * 10;
    printf("%d\n", score);
    return 0;
}
```

`p1`과 `p2`가 같은 `score`를 가리키므로 어느 포인터로 바꿔도 `score`가 바뀝니다.

</details>

### 보통

#### 16. 포인터로 두 값 바꾸기

`int a = 3;`, `int b = 7;`을 가리키는 포인터 `pa`, `pb`를 만들고, 임시 변수 `temp`와 두 포인터만 써서 두 값을 맞바꾸세요. 바꾸는 코드에는 `a`, `b`라는 이름을 쓰지 않습니다.

입력: 없음

출력:

```text
a = 7, b = 3
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a = 3;
    int b = 7;
    int *pa = &a;
    int *pb = &b;
    int temp;

    temp = *pa;
    *pa = *pb;
    *pb = temp;
    printf("a = %d, b = %d\n", a, b);
    return 0;
}
```

| 줄 | `temp` | `a` | `b` |
|---|---|---|---|
| 시작 | | 3 | 7 |
| `temp = *pa;` | 3 | 3 | 7 |
| `*pa = *pb;` | 3 | 7 | 7 |
| `*pb = temp;` | 3 | 7 | 3 |

</details>

#### 17. 큰 값 가리키기

정수 두 개를 입력받아 `a`, `b`에 넣으세요. 포인터 `p`가 둘 중 큰 값을 가리키게 하고(같으면 `a`), `*p`를 출력한 뒤 `*p = 0;`으로 큰 값을 0으로 만들고 `a`, `b`를 출력하세요.

입력:

```text
4 9
```

출력:

```text
큰 값: 9
a = 4, b = 0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a = 0;
    int b = 0;
    int *p = NULL;

    scanf("%d %d", &a, &b);

    if (a >= b)
    {
        p = &a;
    }
    else
    {
        p = &b;
    }

    printf("큰 값: %d\n", *p);
    *p = 0;
    printf("a = %d, b = %d\n", a, b);
    return 0;
}
```

`p`가 어느 변수를 가리키는지는 입력에 따라 정해지고, `*p = 0;` 한 줄은 그 변수를 바꿉니다.

</details>

#### 18. 양수만 가리키기

정수 하나를 입력받아 `n`에 넣으세요. `int *p = NULL;`로 시작해서, `n`이 양수일 때만 `p`가 `n`을 가리키게 하세요. 그다음 `p`가 `NULL`이 아니면 `*p`를, `NULL`이면 `가리킬 값이 없습니다`를 출력하세요.

입력 1:

```text
5
```

출력 1:

```text
*p = 5
```

입력 2:

```text
-3
```

출력 2:

```text
가리킬 값이 없습니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n = 0;
    int *p = NULL;

    scanf("%d", &n);

    if (n > 0)
    {
        p = &n;
    }

    if (p != NULL)
    {
        printf("*p = %d\n", *p);
    }
    else
    {
        printf("가리킬 값이 없습니다\n");
    }
    return 0;
}
```

-3을 입력하면 `p = &n;`이 실행되지 않아 `p`는 `NULL` 그대로입니다.

</details>

#### 19. 포인터로 합계 쌓기

정수 5개를 입력받아 합계를 출력하세요. 합계 변수 `sum`을 가리키는 포인터 `ps`를 만들고, 반복문 안에서 더할 때는 `*ps`만 씁니다.

입력:

```text
1 2 3 4 5
```

출력:

```text
합계: 15
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int sum = 0;
    int *ps = &sum;
    int x = 0;
    int i;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &x);
        *ps += x;
    }
    printf("합계: %d\n", sum);
    return 0;
}
```

</details>

#### 20. 세 값 돌리기

`int a = 1;`, `int b = 2;`, `int c = 3;`을 가리키는 포인터 `pa`, `pb`, `pc`를 만드세요. 임시 변수 하나와 세 포인터만 써서 `a`에는 `b`의 값, `b`에는 `c`의 값, `c`에는 원래 `a`의 값이 들어가게 하세요.

입력: 없음

출력:

```text
a = 2, b = 3, c = 1
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a = 1;
    int b = 2;
    int c = 3;
    int *pa = &a;
    int *pb = &b;
    int *pc = &c;
    int temp;

    temp = *pa;
    *pa = *pb;
    *pb = *pc;
    *pc = temp;
    printf("a = %d, b = %d, c = %d\n", a, b, c);
    return 0;
}
```

| 줄 | `temp` | `a` | `b` | `c` |
|---|---|---|---|---|
| 시작 | | 1 | 2 | 3 |
| `temp = *pa;` | 1 | 1 | 2 | 3 |
| `*pa = *pb;` | 1 | 2 | 2 | 3 |
| `*pb = *pc;` | 1 | 2 | 3 | 3 |
| `*pc = temp;` | 1 | 2 | 3 | 1 |

</details>

#### 21. 가장 작은 값에 보너스

정수 세 개를 입력받아 `a`, `b`, `c`에 넣으세요. 포인터 `pmin`이 가장 작은 값을 가리키게 한 뒤(같으면 앞쪽 변수), 그 값을 출력하고 포인터를 통해 10을 더한 다음 세 값을 출력하세요.

입력:

```text
8 3 5
```

출력:

```text
가장 작은 값: 3
8 13 5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a = 0;
    int b = 0;
    int c = 0;
    int *pmin = NULL;

    scanf("%d %d %d", &a, &b, &c);

    pmin = &a;
    if (b < *pmin)
    {
        pmin = &b;
    }
    if (c < *pmin)
    {
        pmin = &c;
    }

    printf("가장 작은 값: %d\n", *pmin);
    *pmin += 10;
    printf("%d %d %d\n", a, b, c);
    return 0;
}
```

`pmin`은 처음에 `a`를 가리키고, 더 작은 값을 만날 때마다 그 변수로 옮겨 갑니다. 입력 `8 3 5`에서는 `b`(3)를 가리키게 되고, `*pmin += 10;`으로 `b`가 13이 됩니다.

</details>

#### 22. 포인터끼리 맞바꾸기

`int a = 10;`, `int b = 20;`을 만들고 `p1`은 `a`를, `p2`는 `b`를 가리키게 하세요. `*p1`, `*p2`를 출력한 뒤, `int *` 임시 변수 `t`로 **두 포인터에 든 주소**를 맞바꾸고 다시 `*p1`, `*p2`를 출력하세요. 마지막으로 `a`, `b`를 출력하세요.

입력: 없음

출력:

```text
*p1 = 10, *p2 = 20
*p1 = 20, *p2 = 10
a = 10, b = 20
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a = 10;
    int b = 20;
    int *p1 = &a;
    int *p2 = &b;
    int *t = NULL;

    printf("*p1 = %d, *p2 = %d\n", *p1, *p2);

    t = p1;
    p1 = p2;
    p2 = t;

    printf("*p1 = %d, *p2 = %d\n", *p1, *p2);
    printf("a = %d, b = %d\n", a, b);
    return 0;
}
```

바꾼 것은 포인터 안의 주소입니다. `p1`이 `b`를, `p2`가 `a`를 가리키게 되었을 뿐 `a`, `b`의 값은 그대로입니다. 문제 16은 값을 바꾸고, 이 문제는 가리키는 대상을 바꿉니다.

</details>

### 어려움

#### 23. 몬스터 골라 공격하기

몬스터 세 마리의 체력은 50, 80, 120입니다. 몬스터 번호를 0이 나올 때까지 반복해서 입력받으세요. 번호마다 다음을 합니다.

- 매번 `int *target = NULL;` 상태에서 시작해, 1, 2, 3이면 해당 몬스터의 체력을 가리키게 합니다.
- `target`이 `NULL`이면 `없는 번호입니다`를 출력합니다.
- `NULL`이 아니면 포인터를 통해 체력을 30 깎고, 0보다 작아지면 0으로 맞춘 뒤 `n번 몬스터 체력: 값`을 출력합니다.

0을 입력하면 반복을 끝내고 세 몬스터의 체력을 출력합니다.

입력:

```text
1 2 2 2 4 0
```

출력:

```text
1번 몬스터 체력: 20
2번 몬스터 체력: 50
2번 몬스터 체력: 20
2번 몬스터 체력: 0
없는 번호입니다
최종: 20 0 120
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int hp1 = 50;
    int hp2 = 80;
    int hp3 = 120;
    int num = 0;
    int *target = NULL;

    while (1)
    {
        scanf("%d", &num);
        if (num == 0)
        {
            break;
        }

        target = NULL;
        if (num == 1)
        {
            target = &hp1;
        }
        else if (num == 2)
        {
            target = &hp2;
        }
        else if (num == 3)
        {
            target = &hp3;
        }

        if (target == NULL)
        {
            printf("없는 번호입니다\n");
        }
        else
        {
            *target -= 30;
            if (*target < 0)
            {
                *target = 0;
            }
            printf("%d번 몬스터 체력: %d\n", num, *target);
        }
    }

    printf("최종: %d %d %d\n", hp1, hp2, hp3);
    return 0;
}
```

| 입력 | `target` | 처리 | `hp1` | `hp2` | `hp3` |
|---|---|---|---|---|---|
| 시작 | | | 50 | 80 | 120 |
| 1 | `&hp1` | 50 - 30 | 20 | 80 | 120 |
| 2 | `&hp2` | 80 - 30 | 20 | 50 | 120 |
| 2 | `&hp2` | 50 - 30 | 20 | 20 | 120 |
| 2 | `&hp2` | 20 - 30 = -10 → 0 | 20 | 0 | 120 |
| 4 | `NULL` | 없는 번호 | 20 | 0 | 120 |
| 0 | | 반복 끝 | 20 | 0 | 120 |

반복마다 `target = NULL;`로 되돌리지 않으면, 4를 입력했을 때 `target`이 직전의 `&hp2`를 그대로 가리켜 2번 몬스터를 한 번 더 공격하게 됩니다.

</details>

#### 24. 포인터로 세 수 정렬하기

정수 세 개를 입력받아 `a`, `b`, `c`에 넣으세요. `p1`, `p2`, `p3`이 처음에 각각 `a`, `b`, `c`를 가리키게 한 뒤, 변수의 값은 바꾸지 않고 **포인터에 든 주소만 맞바꿔서** `*p1 <= *p2 <= *p3`이 되게 하세요. 오름차순과 원래 순서를 출력합니다.

입력:

```text
7 2 5
```

출력:

```text
오름차순: 2 5 7
원래 순서: 7 2 5
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a = 0;
    int b = 0;
    int c = 0;
    int *p1 = &a;
    int *p2 = &b;
    int *p3 = &c;
    int *t = NULL;

    scanf("%d %d %d", &a, &b, &c);

    if (*p1 > *p2)
    {
        t = p1;
        p1 = p2;
        p2 = t;
    }
    if (*p2 > *p3)
    {
        t = p2;
        p2 = p3;
        p3 = t;
    }
    if (*p1 > *p2)
    {
        t = p1;
        p1 = p2;
        p2 = t;
    }

    printf("오름차순: %d %d %d\n", *p1, *p2, *p3);
    printf("원래 순서: %d %d %d\n", a, b, c);
    return 0;
}
```

입력 `7 2 5`에서 포인터가 가리키는 변수는 다음처럼 바뀝니다.

| 단계 | 비교 | `p1` | `p2` | `p3` |
|---|---|---|---|---|
| 시작 | | `a`(7) | `b`(2) | `c`(5) |
| 1 | 7 > 2 참, `p1`과 `p2` 교환 | `b`(2) | `a`(7) | `c`(5) |
| 2 | 7 > 5 참, `p2`와 `p3` 교환 | `b`(2) | `c`(5) | `a`(7) |
| 3 | 2 > 5 거짓 | `b`(2) | `c`(5) | `a`(7) |

첫 두 번의 비교로 가장 큰 값이 `p3`에 오고, 마지막 비교로 남은 두 값의 순서가 정해집니다. 변수 `a`, `b`, `c`의 값은 한 번도 바뀌지 않았으므로 원래 순서가 그대로 남습니다.

</details>

#### 25. 차례대로 골드 모으기

두 플레이어 A와 B가 번갈아 골드를 얻습니다. 0이 나올 때까지 정수를 입력받고, 입력마다 지금 차례인 플레이어의 골드에 더하세요. 처음 차례는 A입니다.

- 두 골드 변수 `gold_a`, `gold_b`와, 지금 차례인 플레이어의 골드를 가리키는 포인터 `cur`를 만듭니다.
- 더하기는 `*cur`로만 하고, 차례를 넘길 때는 `cur`가 다른 플레이어의 골드를 가리키게 바꿉니다.
- 입력마다 `플레이어: +얻은 골드 (합계 지금 골드)`를 출력하고, 마지막에 두 플레이어의 골드를 출력합니다.

입력:

```text
10 20 30 5 0
```

출력:

```text
A: +10 (합계 10)
B: +20 (합계 20)
A: +30 (합계 40)
B: +5 (합계 25)
결과: A 40, B 25
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int gold_a = 0;
    int gold_b = 0;
    int *cur = &gold_a;
    int x = 0;
    char who = 'A';

    while (1)
    {
        scanf("%d", &x);
        if (x == 0)
        {
            break;
        }

        *cur += x;
        who = (cur == &gold_a) ? 'A' : 'B';
        printf("%c: +%d (합계 %d)\n", who, x, *cur);

        cur = (cur == &gold_a) ? &gold_b : &gold_a;
    }

    printf("결과: A %d, B %d\n", gold_a, gold_b);
    return 0;
}
```

| 입력 | 더하기 전 `cur` | 더한 뒤 | 다음 `cur` |
|---|---|---|---|
| 10 | `&gold_a` | `gold_a` = 10 | `&gold_b` |
| 20 | `&gold_b` | `gold_b` = 20 | `&gold_a` |
| 30 | `&gold_a` | `gold_a` = 40 | `&gold_b` |
| 5 | `&gold_b` | `gold_b` = 25 | `&gold_a` |
| 0 | | 반복 끝 | |

- `cur == &gold_a`로 지금 `cur`가 A의 골드를 가리키는지 확인합니다. 주소끼리 비교하므로 두 골드의 값이 우연히 같아도 헷갈리지 않습니다.
- 차례를 넘길 때는 조건 연산자로 `cur`에 다른 플레이어의 골드 주소를 넣습니다. 골드를 더하는 코드 `*cur += x;`는 플레이어가 누구든 한 줄로 같습니다.

</details>

---

[<< 이전 문서](./11-challenge-1.md) / [다음 문서 >>](./13-pointer-array.md)

[상위 문서로 돌아가기](./README.md)
