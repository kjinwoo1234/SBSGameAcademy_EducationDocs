# Chapter 06 printf 출력 서식과 scanf 입력

## 학습 목표

- `%5d`, `%-5d`, `%05d`, `%8.2f`, `%10s`, `%%`로 출력의 폭, 정렬, 자릿수를 맞추고 표 모양으로 출력할 수 있다.
- 메모리, 주소, 변수의 관계를 그림으로 설명하고, 주소 연산자 `&`와 `%p`로 변수의 주소를 출력할 수 있다.
- `scanf`가 입력을 형식에 맞게 해석해 주소가 가리키는 메모리에 저장한다는 점을 설명하고, `%d`, `%f`, `%lf`, `%c`, `%s`로 값을 입력받을 수 있다.
- 문자열을 입력받을 때 `&`를 붙이지 않는 이유를 설명할 수 있다.
- Visual Studio의 오류 C4996이 나는 이유를 설명하고, 프로젝트 설정과 `#define _CRT_SECURE_NO_WARNINGS` 두 가지 방법으로 해결할 수 있다.
- 입력 버퍼에 남은 엔터 때문에 `%c`가 바로 끝나는 문제를 `" %c"`로 해결할 수 있다.

## 본문

### 06-1 출력 서식이란

`printf`의 `f`는 **formatted**(서식이 있는)의 약자입니다. `printf`는 "서식에 맞춰 출력하는 함수"라는 뜻입니다. 지금까지 쓴 형식 지정자는 "이 자리에 어떤 종류의 값을 넣을지"만 정했습니다.

| 형식 지정자 | 넣는 값 | 예 |
|---|---|---|
| `%d` | 정수(`int`) | `printf("%d", 42);` → `42` |
| `%f` | 실수(`float`, `double`), 소수점 아래 6자리 | `printf("%f", 3.5);` → `3.500000` |
| `%.2f` | 실수, 소수점 아래 2자리 | `printf("%.2f", 3.14159);` → `3.14` |
| `%c` | 문자 하나(`char`) | `printf("%c", 'A');` → `A` |
| `%s` | 문자열(`char` 배열) | `printf("%s", "Kim");` → `Kim` |
| `%x` | 정수를 16진수로 | `printf("%x", 255);` → `ff` |
| `%zu` | `sizeof`의 결과 | `printf("%zu", sizeof(int));` → `4` |

게임의 점수표, 아이템 목록, 영수증처럼 여러 줄을 세로로 맞춰야 하는 화면에서는 "어떤 값인지"만으로는 부족합니다. 값이 몇 칸을 차지할지, 칸 안에서 왼쪽에 붙을지 오른쪽에 붙을지, 빈칸을 무엇으로 채울지도 정해야 합니다. 이렇게 값의 모양을 정하는 것을 **출력 서식**이라고 합니다.

출력 서식은 `%`와 형식 문자(`d`, `f`, `c`, `s` 등) 사이에 숫자와 기호를 넣어서 정합니다.

```text
%  -  8  .2  f
│  │  │   │  └─ 형식 문자: 실수를 출력한다
│  │  │   └──── 정밀도: 소수점 아래 2자리까지
│  │  └──────── 폭: 최소 8칸을 차지한다
│  └─────────── 플래그: 왼쪽 정렬
└────────────── 형식 지정자의 시작
```

| 부분 | 이름 | 뜻 | 예 |
|---|---|---|---|
| `5` | **폭** | 값이 최소 몇 칸을 차지할지 | `%5d` |
| `-` | **플래그** `-` | 칸 안에서 왼쪽 정렬 | `%-5d` |
| `0` | **플래그** `0` | 남는 칸을 공백 대신 `0`으로 채움 | `%05d` |
| `.2` | **정밀도** | 실수의 소수점 아래 자릿수 | `%8.2f` |
| `%%` | 퍼센트 기호 | `%` 글자 자체를 출력 | `95%%` |

**폭**은 값이 차지할 최소 칸 수, **정밀도**는 소수점 아래 자릿수, **플래그**는 정렬과 채움 방식을 바꾸는 기호입니다. 출력 서식 예제는 대부분 칸이 눈에 보이도록 값 양쪽에 `[` `]`를 찍습니다. 대괄호는 서식과 관계없는 그냥 글자입니다.

### 06-2 폭 지정 `%5d`

`%5d`는 "정수를 출력하되 최소 5칸을 차지하라"는 뜻입니다. 값이 5칸보다 짧으면 남는 칸을 **왼쪽**에 공백으로 채웁니다. 그래서 값은 칸의 오른쪽 끝에 붙습니다. 이것을 **오른쪽 정렬**이라고 합니다.

```c
#include <stdio.h>

int main(void)
{
    int a = 7;
    int b = 42;
    int c = 12345;
    int d = 1234567;

    printf("[%5d]\n", a);
    printf("[%5d]\n", b);
    printf("[%5d]\n", c);
    printf("[%5d]\n", d);
    printf("[%5d]\n", -42);
    return 0;
}
```

**실행 결과**

```text
[    7]
[   42]
[12345]
[1234567]
[  -42]
```

각 줄을 칸으로 나누어 보면 다음과 같습니다. `_`는 공백 한 칸입니다.

```text
칸 번호   1 2 3 4 5
7      → _ _ _ _ 7      (1칸짜리 값, 공백 4칸)
42     → _ _ _ 4 2      (2칸짜리 값, 공백 3칸)
12345  → 1 2 3 4 5      (5칸짜리 값, 공백 없음)
-42    → _ _ - 4 2      (부호 -도 한 칸)
```

- 값이 폭보다 짧으면 왼쪽에 공백이 들어가 오른쪽 정렬이 됩니다.
- `1234567`처럼 값이 폭보다 길면 값을 자르지 않고 전부 출력합니다. 폭은 "최소" 칸 수이기 때문입니다.
- 음수의 `-` 부호도 한 칸을 차지합니다.

숫자를 세로로 맞출 때 폭이 왜 필요한지는 폭이 없을 때와 비교하면 바로 보입니다.

```c
#include <stdio.h>

int main(void)
{
    printf("폭 없음\n");
    printf("%d\n", 5);
    printf("%d\n", 120);
    printf("%d\n", 3000);

    printf("폭 6\n");
    printf("%6d\n", 5);
    printf("%6d\n", 120);
    printf("%6d\n", 3000);
    return 0;
}
```

**실행 결과**

```text
폭 없음
5
120
3000
폭 6
     5
   120
  3000
```

폭이 없으면 숫자가 모두 왼쪽에서 시작해 일의 자리가 서로 어긋납니다. `%6d`로 폭을 주면 모든 숫자의 일의 자리가 같은 세로줄에 맞춰집니다. 계산기나 영수증의 숫자가 오른쪽으로 맞춰져 있는 것과 같은 모양입니다.

### 06-3 왼쪽 정렬 `%-5d`

폭 앞에 `-`를 붙이면 값이 칸의 **왼쪽**에 붙고 남는 칸이 **오른쪽**에 공백으로 채워집니다. 이것을 **왼쪽 정렬**이라고 합니다.

```c
#include <stdio.h>

int main(void)
{
    printf("[%-5d]\n", 7);
    printf("[%-5d]\n", 42);
    printf("[%-5d]\n", -42);
    printf("[%5d][%-5d]\n", 42, 42);
    return 0;
}
```

**실행 결과**

```text
[7    ]
[42   ]
[-42  ]
[   42][42   ]
```

```text
칸 번호       1 2 3 4 5
%5d  (42)  → _ _ _ 4 2      공백이 왼쪽
%-5d (42)  → 4 2 _ _ _      공백이 오른쪽
```

마지막 줄처럼 같은 값을 `%5d`와 `%-5d`로 나란히 찍으면 차이가 분명합니다. 두 경우 모두 5칸을 차지하는 것은 같고, 값이 어느 쪽에 붙는지만 다릅니다. 이름처럼 글자로 된 항목은 보통 왼쪽 정렬, 숫자는 오른쪽 정렬로 맞추면 읽기 좋은 표가 됩니다.

### 06-4 0 채우기 `%05d`

폭 앞에 `0`을 붙이면 남는 칸을 공백 대신 `0`으로 채웁니다. 학번 `00042`, 시각 `09:05`처럼 자릿수가 정해진 번호를 출력할 때 씁니다.

```c
#include <stdio.h>

int main(void)
{
    int id = 42;
    int hour = 9;
    int minute = 5;

    printf("[%05d]\n", id);
    printf("[%05d]\n", 7);
    printf("[%05d]\n", -42);
    printf("[%05d]\n", 1234567);
    printf("현재 시각 %02d:%02d\n", hour, minute);
    return 0;
}
```

**실행 결과**

```text
[00042]
[00007]
[-0042]
[1234567]
현재 시각 09:05
```

- `42`는 2칸이므로 앞에 `0` 3개가 붙어 `00042`가 됩니다.
- 음수는 부호 `-`가 맨 앞에 오고 그 뒤를 `0`으로 채웁니다. `-0042`도 전체 5칸입니다.
- 값이 폭보다 길면 `%5d`와 마찬가지로 자르지 않고 전부 출력합니다.
- `%02d`는 "최소 2칸, 남으면 0으로"라는 뜻입니다. 시와 분이 한 자리일 때도 `09:05`처럼 두 자리로 나옵니다. `%d:%d`로 찍었다면 `9:5`가 나옵니다.

`0` 플래그는 `-` 플래그와 함께 쓰면 무시됩니다. 왼쪽 정렬일 때 오른쪽에 `0`을 붙이면 `42000`처럼 다른 수로 보이기 때문입니다.

### 06-5 실수의 폭과 정밀도 `%8.2f`

실수는 폭과 정밀도를 함께 줄 수 있습니다. `%8.2f`는 "소수점 아래 2자리까지 출력하고, 전체가 최소 8칸을 차지하라"는 뜻입니다. 이때 폭 8에는 정수 부분, 소수점 `.`, 소수 부분이 모두 들어갑니다.

```text
%8.2f 로 3.14159 출력

칸 번호   1 2 3 4 5 6 7 8
          _ _ _ _ 3 . 1 4
          └─공백 4─┘└ 3.14 (4칸) ┘
```

`3.14159`를 소수점 아래 2자리로 줄이면 `3.14`이고, 이 글자는 `3`, `.`, `1`, `4`로 4칸입니다. 폭이 8이므로 왼쪽에 공백 4칸이 붙습니다.

```c
#include <stdio.h>

int main(void)
{
    double pi = 3.14159;
    double gold = 1234.5678;

    printf("[%f]\n", pi);
    printf("[%.2f]\n", pi);
    printf("[%8.2f]\n", pi);
    printf("[%8.3f]\n", pi);
    printf("[%.0f]\n", pi);
    printf("[%-8.2f]\n", pi);
    printf("[%08.2f]\n", pi);
    printf("[%8.2f]\n", gold);
    return 0;
}
```

**실행 결과**

```text
[3.141590]
[3.14]
[    3.14]
[   3.142]
[3]
[3.14    ]
[00003.14]
[ 1234.57]
```

| 서식 | 결과 | 설명 |
|---|---|---|
| `%f` | `3.141590` | 정밀도를 안 쓰면 소수점 아래 6자리 |
| `%.2f` | `3.14` | 소수점 아래 2자리, 폭은 정하지 않음 |
| `%8.2f` | `    3.14` | 4칸짜리 값 + 왼쪽 공백 4칸 = 8칸 |
| `%8.3f` | `   3.142` | 셋째 자리에서 반올림해 `3.142`(5칸) + 공백 3칸 |
| `%.0f` | `3` | 소수점 아래 0자리이면 소수점도 출력하지 않음 |
| `%-8.2f` | `3.14    ` | 왼쪽 정렬, 공백이 오른쪽 4칸 |
| `%08.2f` | `00003.14` | 남는 4칸을 0으로 채움 |
| `%8.2f` | ` 1234.57` | `1234.5678`이 `1234.57`(7칸)로 반올림되고 공백 1칸 |

정밀도는 버리는 것이 아니라 **반올림**합니다. `3.14159`를 3자리로 줄일 때 넷째 자리가 `5`이므로 `3.142`가 되고, `1234.5678`을 2자리로 줄일 때 셋째 자리가 `7`이므로 `1234.57`이 됩니다.

### 06-6 문자열과 문자의 폭 `%10s`, `%5c`

폭과 `-` 플래그는 문자열 `%s`와 문자 `%c`에도 똑같이 쓸 수 있습니다. `%10s`는 문자열이 최소 10칸을 차지하도록 왼쪽에 공백을 채우고, `%-10s`는 오른쪽에 공백을 채웁니다.

```c
#include <stdio.h>

int main(void)
{
    char name[] = "Kim";

    printf("[%10s]\n", name);
    printf("[%-10s]\n", name);
    printf("[%2s]\n", name);
    printf("[%5c]\n", 'A');
    printf("[%-5c]\n", 'A');
    return 0;
}
```

**실행 결과**

```text
[       Kim]
[Kim       ]
[Kim]
[    A]
[A    ]
```

- `"Kim"`은 3글자이므로 `%10s`에서는 공백 7칸이 왼쪽에, `%-10s`에서는 오른쪽에 붙습니다.
- `%2s`처럼 폭이 글자 수보다 작으면 자르지 않고 전부 출력합니다.
- 문자 하나 `'A'`도 `%5c`이면 공백 4칸 + `A`로 5칸을 차지합니다.

한글은 한 글자가 여러 바이트를 차지하기 때문에 `%10s`의 칸 수가 화면에 보이는 글자 수와 맞지 않아 줄이 어긋날 수 있습니다. 폭으로 줄을 맞추는 표에서는 영어 이름을 쓰고, 한글은 폭을 쓰지 않는 제목이나 설명에 씁니다.

### 06-7 퍼센트 기호 출력 `%%`

`printf`의 큰따옴표 안에서 `%`는 형식 지정자의 시작입니다. 그래서 `%` 글자 자체를 출력하려면 `%`를 두 번 연달아 `%%`로 씁니다. 이스케이프 문자에서 `\` 글자를 출력할 때 `\\`로 쓴 것과 같은 원리입니다.

```c
#include <stdio.h>

int main(void)
{
    int rate = 95;
    double sale = 12.5;

    printf("명중률: %d%%\n", rate);
    printf("[%5d%%]\n", rate);
    printf("할인율: %.1f%%\n", sale);
    printf("100%% 완료\n");
    return 0;
}
```

**실행 결과**

```text
명중률: 95%
[   95%]
할인율: 12.5%
100% 완료
```

- `%d%%`에서 `%d`는 `95`로 바뀌고, `%%`는 `%` 한 글자로 바뀝니다.
- `%5d%%`는 숫자가 5칸을 차지한 뒤 `%`가 붙습니다. `%`는 폭에 포함되지 않습니다.
- 값을 넣지 않는 문장에서도 `%` 글자는 `%%`로 씁니다.

### 06-8 표 모양 출력

폭과 정렬을 조합하면 여러 줄의 값을 세로로 맞춘 표를 만들 수 있습니다. 규칙은 두 가지입니다.

1. 같은 열은 모든 줄에서 같은 폭을 씁니다. 제목 줄도 마찬가지입니다.
2. 글자 열은 왼쪽 정렬(`%-10s`), 숫자 열은 오른쪽 정렬(`%6d`, `%8.1f`)로 맞춥니다.

```c
#include <stdio.h>

int main(void)
{
    printf("%-10s%6s%8s\n", "Name", "Level", "HP");
    printf("------------------------\n");
    printf("%-10s%6d%8.1f\n", "Archer", 12, 85.5);
    printf("%-10s%6d%8.1f\n", "Knight", 9, 120.0);
    printf("%-10s%6d%8.1f\n", "Mage", 15, 60.4);
    return 0;
}
```

**실행 결과**

```text
Name       Level      HP
------------------------
Archer        12    85.5
Knight         9   120.0
Mage          15    60.4
```

한 줄이 어떻게 만들어지는지 칸으로 나누어 보면 다음과 같습니다.

```text
열        이름(%-10s)  레벨(%6d)  HP(%8.1f)
칸 수     10칸         6칸        8칸
제목 줄   Name______   _Level     ______HP
Archer    Archer____   ____12     ____85.5
Knight    Knight____   _____9     ___120.0
Mage      Mage______   ____15     ____60.4
```

- 모든 줄이 10 + 6 + 8 = 24칸입니다. 그래서 구분선도 `-` 24개로 맞췄습니다.
- 제목 `"Level"`, `"HP"`도 `%6s`, `%8s`로 숫자 열과 같은 폭, 같은 오른쪽 정렬을 써서 숫자 바로 위에 옵니다.
- 이름은 왼쪽 정렬이라 첫 글자가, 숫자는 오른쪽 정렬이라 마지막 자리가 세로로 맞습니다.

### 06-9 변수, 메모리, 주소 다시 보기

입력을 받는 `scanf`를 이해하려면 변수가 실제로 어디에 있는지 알아야 합니다.

**메모리**는 프로그램이 실행되는 동안 값을 저장하는 곳입니다. 메모리는 1바이트짜리 칸이 아주 많이 줄지어 있는 모양이고, 칸마다 0번부터 차례로 번호가 붙어 있습니다. 이 번호를 **주소**라고 합니다. 아파트의 각 집에 호수가 붙어 있어서 "1203호"라고 하면 그 집을 정확히 찾을 수 있는 것과 같습니다.

**변수**는 메모리의 칸에 붙인 이름입니다. `int score = 90;`이라고 쓰면 컴퓨터는 메모리에서 `int` 크기(4바이트)만큼 빈칸을 잡고, 그 칸들에 `score`라는 이름을 붙인 뒤 `90`을 넣습니다. 사람은 이름 `score`로 부르고, 컴퓨터는 그 칸의 주소로 찾아갑니다.

```c
int score = 90;
char grade = 'A';
```

위 두 줄을 실행한 뒤의 메모리를 그림으로 그리면 다음과 같습니다. 실제 주소는 아주 큰 16진수이지만, 그림에서는 이해하기 쉽게 작은 번호를 씁니다.

```text
주소      메모리(1칸 = 1바이트)
         ┌──────────┐
0x1000   │          │ ┐
0x1001   │    90    │ │ score  (int, 4바이트)
0x1002   │          │ │ score의 주소 = 0x1000
0x1003   │          │ ┘
         ├──────────┤
0x1004   │   'A'    │ ─ grade  (char, 1바이트), grade의 주소 = 0x1004
         └──────────┘
```

- `score`는 4바이트이므로 `0x1000`부터 `0x1003`까지 4칸을 차지합니다.
- 여러 칸을 차지하는 변수의 주소는 **첫 칸의 주소**입니다. `score`의 주소는 `0x1000`입니다.
- `grade`는 1바이트라 한 칸만 차지합니다.

정리하면 변수에는 두 가지 정보가 있습니다.

| 정보 | `score`의 경우 | 쓰는 방법 |
|---|---|---|
| 값(칸 안에 든 것) | `90` | `score` |
| 주소(칸의 번호) | `0x1000` | `&score` |

### 06-10 주소 연산자 `&`와 `%p`

변수 이름 앞에 `&`를 붙이면 그 변수가 있는 메모리의 주소를 구합니다. 이 `&`를 **주소 연산자**라고 합니다. `score`는 "score 칸 안의 값", `&score`는 "score 칸의 주소"입니다.

주소를 출력할 때는 형식 지정자 **`%p`**를 씁니다. `p`는 주소를 가리키는 값이라는 뜻의 pointer에서 왔습니다.

```c
#include <stdio.h>

int main(void)
{
    int score = 90;
    double avg = 85.5;
    char grade = 'A';

    printf("score: 값 %d, 주소 %p\n", score, &score);
    printf("avg  : 값 %.1f, 주소 %p\n", avg, &avg);
    printf("grade: 값 %c, 주소 %p\n", grade, &grade);
    return 0;
}
```

**실행 결과(한 예)**

```text
score: 값 90, 주소 0000009C6D8FF6F4
avg  : 값 85.5, 주소 0000009C6D8FF718
grade: 값 A, 주소 0000009C6D8FF734
```

한 번 더 실행했을 때의 예입니다.

```text
score: 값 90, 주소 000000E1A21FFAD4
avg  : 값 85.5, 주소 000000E1A21FFAF8
grade: 값 A, 주소 000000E1A21FFB14
```

- Visual Studio 64비트 프로그램에서 `%p`는 주소를 16진수 16자리로 출력합니다. 앞에 `0x`는 붙지 않습니다.
- 값(`90`, `85.5`, `A`)은 매번 같지만 주소는 실행할 때마다 달라질 수 있습니다. Windows는 보안을 위해 프로그램을 실행할 때마다 메모리의 다른 위치에 배치하기 때문입니다. 위 숫자를 그대로 기대하지 말고, 16자리 16진수가 나오는지 확인합니다.
- 변수를 선언한 순서와 주소의 순서, 변수 사이의 간격은 컴파일러가 정합니다. 그림처럼 바로 옆에 붙어 있지 않을 수도 있습니다.

같은 기호 `&`가 비트 연산에서도 나왔습니다. 두 기호는 쓰는 모양으로 구분합니다.

| 모양 | 뜻 | 예 | 결과 |
|---|---|---|---|
| 값 `&` 값 (양쪽에 값) | 비트 AND | `a & b` | 두 값의 비트 AND |
| `&`변수 (변수 앞에 하나) | 주소 연산자 | `&score` | `score`의 주소 |

주소를 담아 두는 변수(포인터)는 Chapter 12에서 다룹니다.

### 06-11 `scanf`의 원리

`scanf`는 **키보드로 입력한 글자를 형식에 맞게 해석해서, 넘겨받은 주소의 메모리에 값을 저장하는 함수**입니다. 이름의 `f`는 `printf`와 같이 formatted(서식이 있는)의 약자이고, `scan`은 읽어 들인다는 뜻입니다.

```c
scanf("%d", &age);
```

이 한 줄은 다음 순서로 동작합니다.

```text
① 키보드:  2  0  Enter   ← 사용자가 입력
              │
              ▼
② 입력된 글자: '2' '0'    ← 이 단계에서는 아직 숫자가 아니라 글자
              │
              ▼   형식 %d: "정수로 해석하라"
③ 정수 값: 20
              │
              ▼   &age: "이 주소에 저장하라"
④ 메모리
   주소 0x1000 ┌──────┐
              │  20  │ age
              └──────┘
⑤ 이제 age의 값은 20
```

- 키보드로 친 `20`은 처음에는 문자 `'2'`와 `'0'`입니다. 문자는 아스키 코드로 저장되므로 `'2'`는 정수 2가 아니라 코드 50입니다.
- 형식 `%d`를 보고 `scanf`가 글자 `'2'` `'0'`을 정수 20으로 바꿉니다. 이것이 "형식에 맞게 해석한다"는 뜻입니다.
- `&age`는 `age` 칸의 주소입니다. `scanf`는 그 주소의 칸을 찾아가 20을 씁니다.
- 그 칸이 바로 `age`이므로, `scanf`가 끝나면 `age`의 값이 20이 됩니다.

**왜 `age`가 아니라 `&age`를 넘길까요?** `scanf("%d", age);`라고 쓰면 `scanf`에게는 `age` 칸 안에 들어 있던 **값**(예를 들어 0)만 전달됩니다. 값 0만 받은 `scanf`는 그 값이 어느 칸에서 왔는지 알 수 없으니 결과를 `age`에 넣어 줄 방법이 없습니다. 친구에게 "내 사물함에 책을 넣어 줘"라고 부탁하려면 사물함 안에 든 물건이 아니라 **사물함 번호**를 알려 줘야 하는 것과 같습니다. 그래서 `scanf`에는 값을 넣을 변수의 주소를 `&`로 구해서 넘깁니다.

`&`를 빠뜨리면 Visual Studio는 빌드할 때 경고 C4477(형식 `%d`에는 `int *`가 필요한데 `int`를 넘겼다는 뜻)을 보여 줍니다. 경고를 무시하고 실행하면 `scanf`가 엉뚱한 번호의 칸에 값을 쓰려다가 프로그램이 비정상 종료됩니다.

첫 입력 예제입니다.

```c
#include <stdio.h>

int main(void)
{
    int age = 0;

    printf("나이를 입력하세요: ");
    scanf("%d", &age);
    printf("입력한 나이: %d\n", age);
    printf("내년 나이: %d\n", age + 1);
    return 0;
}
```

이 코드를 Visual Studio에서 그대로 빌드하면 오류 C4996이 나서 실행되지 않습니다. 06-12의 방법으로 C4996을 해결한 뒤 실행하면 다음과 같습니다.

**실행 화면** (`20`은 키보드로 입력하고 Enter를 누른 것)

```text
나이를 입력하세요: 20
입력한 나이: 20
내년 나이: 21
```

- `printf("나이를 입력하세요: ");`에는 `\n`이 없어서, 입력하는 `20`이 같은 줄에 이어서 보입니다. 화면에 보이는 `20`은 프로그램이 출력한 것이 아니라 사용자가 친 글자입니다.
- `scanf`는 사용자가 Enter를 누를 때까지 기다립니다. 그 동안 프로그램은 멈춰 있습니다.
- `scanf` 다음 줄부터는 `age`가 20이므로 `age + 1`은 21입니다.

### 06-12 Visual Studio 오류 C4996과 해결 방법

06-11의 예제를 Visual Studio에서 빌드하면 오류 목록에 다음과 같은 오류가 나오고 빌드가 실패합니다.

```text
오류 C4996 'scanf': This function or variable may be unsafe. Consider using scanf_s instead. To disable deprecation, use _CRT_SECURE_NO_WARNINGS. See online help for details.
```

문장을 하나씩 풀면 다음과 같습니다.

| 원문 | 뜻 |
|---|---|
| This function or variable may be unsafe. | 이 함수는 안전하지 않을 수 있습니다. |
| Consider using scanf_s instead. | 대신 `scanf_s`를 쓰는 것을 고려하세요. |
| To disable deprecation, use _CRT_SECURE_NO_WARNINGS. | 이 경고를 끄려면 `_CRT_SECURE_NO_WARNINGS`를 쓰세요. |

코드가 틀린 것이 아닙니다. `scanf`는 C 언어 표준 함수이고 다른 컴파일러에서는 그대로 빌드됩니다. Visual Studio만 이 함수를 위험하다고 표시합니다.

**왜 위험하다고 할까요?** `scanf`는 주소만 받기 때문에 그 주소에서 몇 칸까지 써도 되는지 모릅니다. 예를 들어 5칸짜리 문자 배열에 `scanf("%s", word);`로 `Alexander`(9글자)를 입력받으면, `scanf`는 배열의 크기를 모르므로 끝 표시 `'\0'`까지 10칸을 그대로 씁니다. 배열 뒤에 있는 다른 변수의 칸까지 덮어쓰게 됩니다.

```text
char word[5];  입력: Alexander

         word[0] [1]  [2]  [3]  [4] │ 배열 밖(다른 변수의 칸)
쓰인 값   'A'   'l'  'e'  'x'  'a' │ 'n'  'd'  'e'  'r'  '\0'
                                    └─ 여기부터 남의 칸을 덮어씀
```

이런 일을 **버퍼 오버플로**라고 합니다. 게임에서는 다른 변수의 값이 망가지거나 프로그램이 갑자기 꺼지는 원인이 되고, 해킹에 쓰이기도 합니다. 그래서 Microsoft는 크기를 함께 받는 자기만의 함수 `scanf_s`를 만들고, `scanf`를 쓰면 C4996 경고를 냅니다.

**왜 경고가 아니라 오류일까요?** 새 프로젝트는 「SDL 검사」가 켜져 있습니다. 쓰레기값 오류 C4700과 같은 설정으로, SDL 검사는 몇몇 경고를 오류로 바꿔서 빌드를 막습니다. C4996도 그중 하나입니다.

`scanf_s`는 C 표준 함수가 아니라서 다른 컴파일러에서는 쓸 수 없고, `%s`와 `%c`에 크기를 하나 더 넘겨야 하는 등 사용법도 다릅니다. 이 과정은 표준 함수 `scanf`를 그대로 쓰고, 아래 두 방법 중 하나로 C4996을 끕니다. SDL 검사 자체를 끄는 방법도 있지만 C4700 같은 다른 보호까지 사라지므로 쓰지 않습니다.

**방법 1. 프로젝트 설정에 추가하기**

프로젝트 전체에 "C4996 경고를 내지 마라"는 이름 `_CRT_SECURE_NO_WARNINGS`를 등록합니다.

1. 위쪽 메뉴에서 **프로젝트 → 속성**을 누릅니다. 메뉴 맨 아래에 「프로젝트이름 속성」으로 보입니다. 솔루션 탐색기에서 프로젝트 이름을 마우스 오른쪽 버튼으로 누르고 맨 아래 **속성**을 눌러도 됩니다.
2. 속성 창 맨 위의 **구성**이 「활성(Debug)」인지 확인합니다. 지금 빌드하는 구성이 Debug이므로 Debug에 설정합니다.
3. 왼쪽 목록에서 **구성 속성 → C/C++ → 전처리기**를 차례로 엽니다. 프로젝트에 `.c` 파일이 하나도 없으면 「C/C++」 항목이 보이지 않으므로, `main.c`를 먼저 추가해 둡니다.
4. 오른쪽에서 **전처리기 정의** 줄을 누르고, 줄 끝에 생기는 ▼ 단추를 눌러 **<편집...>**을 고릅니다.
5. 「전처리기 정의」 창 위쪽 입력 칸에 `_CRT_SECURE_NO_WARNINGS`를 한 줄로 입력합니다. 이미 다른 줄이 있으면 새 줄에 입력합니다. 대소문자와 밑줄을 정확히 씁니다.
6. **확인**을 누르면 「전처리기 정의」 값이 `_DEBUG;_CONSOLE;_CRT_SECURE_NO_WARNINGS;%(PreprocessorDefinitions)`처럼 세미콜론으로 이어진 모양이 됩니다.
7. 속성 창에서 **적용**, **확인**을 누르고 다시 빌드합니다(Ctrl+F5).

나중에 구성을 Release로 바꿔 빌드한다면 2단계에서 구성을 「Release」로 바꾸고 같은 작업을 한 번 더 합니다.

**방법 2. 소스 파일 맨 첫 줄에 쓰기**

`main.c`의 **맨 첫 줄**에 다음 한 줄을 넣습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int age = 0;

    printf("나이를 입력하세요: ");
    scanf("%d", &age);
    printf("입력한 나이: %d\n", age);
    printf("내년 나이: %d\n", age + 1);
    return 0;
}
```

`#define _CRT_SECURE_NO_WARNINGS`는 "이 파일에서는 C4996 경고를 내지 마라"는 표시입니다. `#define`의 자세한 뜻은 Chapter 26에서 다룹니다.

이 줄은 반드시 `#include <stdio.h>`보다 **위**에 있어야 합니다. `scanf`에 경고를 붙이는 장치는 `stdio.h` 안에 들어 있고, `#include` 줄이 처리되는 순간 `_CRT_SECURE_NO_WARNINGS`가 이미 적혀 있는지 확인합니다. `#include` 아래에 쓰면 확인이 이미 끝난 뒤라 효과가 없고 C4996이 그대로 납니다.

**두 방법의 차이**

| | 방법 1: 프로젝트 설정 | 방법 2: `#define` 한 줄 |
|---|---|---|
| 적용 범위 | 그 프로젝트의 모든 `.c` 파일 | 그 줄을 쓴 파일 하나 |
| 저장되는 곳 | 프로젝트 설정 파일(`.vcxproj`) | 소스 코드 안 |
| 새 프로젝트를 만들면 | 다시 설정해야 함 | 소스를 복사하면 함께 따라옴 |
| 코드만 다른 사람에게 줄 때 | 받은 사람 프로젝트에서 다시 설정해야 함 | 그대로 빌드됨 |

이 과정의 `scanf` 예제는 어느 프로젝트에 붙여 넣어도 빌드되도록 방법 2의 줄을 맨 위에 넣습니다. 방법 1로 이미 설정했다면 이 줄은 없어도 됩니다. 두 방법을 함께 쓰면 같은 이름이 두 번 정해졌다는 경고 C4005가 보일 수 있지만 빌드와 실행에는 문제가 없습니다.

### 06-13 입력 형식 지정자

`scanf`에서 쓰는 형식 지정자는 `printf`와 거의 같지만, 실수 `double`만 다릅니다.

| 형식 지정자 | 입력받는 값 | 변수 자료형 | 넘기는 것 |
|---|---|---|---|
| `%d` | 정수 | `int` | `&변수` |
| `%f` | 실수 | `float` | `&변수` |
| `%lf` | 실수 | `double` | `&변수` |
| `%c` | 문자 하나 | `char` | `&변수` |
| `%s` | 문자열(공백 전까지) | `char` 배열 | 배열 이름(`&` 없음) |

입력 예제는 모두 06-12의 방법 2에 따라 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 둡니다. 실행 화면에서 프롬프트 뒤에 나오는 값은 키보드로 입력한 것이고, 입력 끝에는 Enter를 누릅니다.

### 06-14 정수 입력 `%d`

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int gold = 0;

    printf("가진 골드를 입력하세요: ");
    scanf("%d", &gold);
    printf("가진 골드: %d\n", gold);
    printf("두 배로 늘리면: %d\n", gold * 2);
    return 0;
}
```

**실행 화면 1** (입력 `150`)

```text
가진 골드를 입력하세요: 150
가진 골드: 150
두 배로 늘리면: 300
```

**실행 화면 2** (입력 `abc`)

```text
가진 골드를 입력하세요: abc
가진 골드: 0
두 배로 늘리면: 0
```

- `%d`는 앞에 있는 공백과 Enter를 건너뛰고, 숫자 글자가 나오는 동안 읽어서 정수로 바꿉니다.
- 실행 화면 2처럼 숫자 자리에 글자를 입력하면 정수로 해석할 수 없어 읽기에 실패합니다. 이때 `scanf`는 `gold`에 아무것도 쓰지 않으므로 `gold`는 초기화한 값 0 그대로입니다.
- `int gold = 0;`처럼 초기화해 두면 입력에 실패해도 쓰레기값 대신 0이 남습니다. 입력받을 변수도 초기화하는 습관을 들입니다.

### 06-15 `float` 입력 `%f`

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    float height = 0.0f;

    printf("키(cm)를 입력하세요: ");
    scanf("%f", &height);
    printf("키: %.1f cm\n", height);
    printf("미터로: %.2f m\n", height / 100);
    return 0;
}
```

**실행 화면 1** (입력 `172.5`)

```text
키(cm)를 입력하세요: 172.5
키: 172.5 cm
미터로: 1.73 m
```

**실행 화면 2** (입력 `180`)

```text
키(cm)를 입력하세요: 180
키: 180.0 cm
미터로: 1.80 m
```

- `%f`는 입력한 글자를 실수로 해석해 `float` 변수에 넣습니다.
- 실행 화면 2처럼 소수점 없이 `180`을 입력해도 실수 180.0으로 저장됩니다.
- `172.5 / 100`은 `1.725`이고, `%.2f`로 소수점 아래 2자리까지 반올림하면 `1.73`입니다.

### 06-16 `double` 입력 `%lf`

`double` 변수에 입력받을 때는 `%f`가 아니라 **`%lf`**를 씁니다. `l`은 long(길다)의 약자로, `float`보다 긴 실수라는 뜻입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    double weight = 0.0;

    printf("몸무게(kg)를 입력하세요: ");
    scanf("%lf", &weight);
    printf("몸무게: %.2f kg\n", weight);
    return 0;
}
```

**실행 화면** (입력 `65.25`)

```text
몸무게(kg)를 입력하세요: 65.25
몸무게: 65.25 kg
```

`printf`에서는 `float`도 `double`도 `%f`로 출력했는데, `scanf`에서는 왜 구분할까요? 두 함수가 받는 것이 다르기 때문입니다.

| 함수 | 받는 것 | 결과 |
|---|---|---|
| `printf("%f", weight)` | 값 | `float` 값은 `printf`에 넘어갈 때 자동으로 `double`로 바뀌므로 `%f` 하나로 둘 다 출력 |
| `scanf("%lf", &weight)` | 주소 | 그 주소에 몇 바이트를 써야 할지 형식 지정자로만 알 수 있음. `float`는 4바이트, `double`은 8바이트 |

`scanf`는 주소만 받기 때문에 그 칸이 4바이트 `float`인지 8바이트 `double`인지 모릅니다. `%f`는 "4바이트 `float` 모양으로 써라", `%lf`는 "8바이트 `double` 모양으로 써라"는 뜻입니다. `printf`에서 `%lf`를 써도 `%f`와 똑같이 출력되지만, 이 과정은 출력에 `%f`를 씁니다.

`double` 변수에 `%f`로 입력받으면 어떻게 되는지 직접 확인해 봅니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    double weight = 0.0;

    printf("몸무게(kg)를 입력하세요: ");
    scanf("%f", &weight);
    printf("몸무게: %f kg\n", weight);
    return 0;
}
```

**실행 화면** (입력 `65.5`)

```text
몸무게(kg)를 입력하세요: 65.5
몸무게: 0.000000 kg
```

빌드할 때 경고 C4477(형식 `%f`에는 `float *`가 필요한데 `double *`를 넘겼다는 뜻)이 나오지만 실행은 됩니다. 그런데 65.5를 입력했는데 0.000000이 나옵니다.

```text
weight (double, 8바이트)
┌────┬────┬────┬────┬────┬────┬────┬────┐
│ float 65.5의 4바이트  │  처음 값 0.0 그대로   │
└────┴────┴────┴────┴────┴────┴────┴────┘
  scanf("%f")가 쓴 곳     아무도 안 쓴 곳
```

`%f`를 본 `scanf`는 65.5를 4바이트 `float` 모양으로 만들어 8칸 중 앞 4칸에만 씁니다. 나머지 4칸은 처음 값 그대로입니다. 이 8칸을 `double` 하나로 읽으면 65.5가 아니라 0에 아주 가까운 엉뚱한 수가 되고, 소수점 아래 6자리로 출력하면 `0.000000`이 됩니다. `double`에는 반드시 `%lf`를 씁니다.

### 06-17 문자 입력 `%c`

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char grade = 'F';

    printf("등급을 입력하세요: ");
    scanf("%c", &grade);
    printf("등급: %c\n", grade);
    printf("아스키 코드: %d\n", grade);
    return 0;
}
```

**실행 화면 1** (입력 `A`)

```text
등급을 입력하세요: A
등급: A
아스키 코드: 65
```

**실행 화면 2** (입력 `Bcd`)

```text
등급을 입력하세요: Bcd
등급: B
아스키 코드: 66
```

- `%c`는 입력된 글자 **딱 하나**를 읽어서 `char` 변수에 그 글자의 코드를 넣습니다.
- 실행 화면 2처럼 여러 글자를 입력해도 첫 글자 `B`만 읽습니다.
- `%c`는 `%d`와 달리 공백과 Enter도 글자 하나로 읽습니다. 이 점 때문에 생기는 문제는 06-21에서 다룹니다.

### 06-18 여러 값을 한 번에 입력받기

형식 문자열에 형식 지정자를 여러 개 쓰고, 그 순서대로 주소를 넘기면 한 번에 여러 값을 입력받을 수 있습니다. `printf`에서 형식 지정자와 값의 순서를 맞춘 것과 같습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a = 0;
    int b = 0;

    printf("정수 두 개를 입력하세요: ");
    scanf("%d %d", &a, &b);
    printf("%d + %d = %d\n", a, b, a + b);
    return 0;
}
```

**실행 화면 1** (한 줄에 공백으로 구분해 입력)

```text
정수 두 개를 입력하세요: 3 4
3 + 4 = 7
```

**실행 화면 2** (한 값마다 Enter)

```text
정수 두 개를 입력하세요: 3
4
3 + 4 = 7
```

- 첫 `%d`가 `3`을 `a`에, 둘째 `%d`가 `4`를 `b`에 넣습니다.
- 값 사이는 공백, 탭, Enter 중 무엇으로 구분해도 됩니다. `%d`는 앞의 공백과 Enter를 건너뛰기 때문입니다.
- 실행 화면 2에서는 값이 하나밖에 들어오지 않았으므로 `scanf`가 둘째 값을 기다립니다.

자료형이 다른 값도 섞어서 받을 수 있습니다. 형식 지정자와 변수의 자료형을 순서대로 맞추기만 하면 됩니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int level = 0;
    double hp = 0.0;

    printf("레벨과 체력을 입력하세요: ");
    scanf("%d %lf", &level, &hp);
    printf("레벨 %d, 체력 %.1f\n", level, hp);
    return 0;
}
```

**실행 화면** (입력 `12 85.5`)

```text
레벨과 체력을 입력하세요: 12 85.5
레벨 12, 체력 85.5
```

형식 문자열에 형식 지정자가 아닌 글자를 쓰면, 입력에도 그 글자가 그 자리에 똑같이 있어야 합니다. 시각 `9:05`처럼 `:`로 구분된 입력을 받을 때 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int hour = 0;
    int minute = 0;

    printf("시각을 입력하세요(시:분): ");
    scanf("%d:%d", &hour, &minute);
    printf("%02d시 %02d분\n", hour, minute);
    return 0;
}
```

**실행 화면 1** (입력 `9:05`)

```text
시각을 입력하세요(시:분): 9:05
09시 05분
```

**실행 화면 2** (입력 `9 05`)

```text
시각을 입력하세요(시:분): 9 05
09시 00분
```

- 실행 화면 1에서 `%d`가 `9`를 읽고, 형식의 `:`가 입력의 `:`와 맞고, 다음 `%d`가 `05`를 정수 5로 읽습니다. 출력은 `%02d`로 다시 두 자리로 맞춥니다.
- 실행 화면 2에서는 `:` 자리에 공백이 들어와 형식과 맞지 않습니다. `scanf`는 거기서 읽기를 멈추므로 `minute`는 초기화한 값 0 그대로입니다.

### 06-19 문자열 입력 `%s`

문자열은 `char` 배열에 입력받습니다. 이때 배열 이름 앞에 `&`를 붙이지 않습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char name[20];

    printf("이름을 영어로 입력하세요: ");
    scanf("%s", name);
    printf("안녕하세요, %s님!\n", name);
    return 0;
}
```

**실행 화면 1** (입력 `Kim`)

```text
이름을 영어로 입력하세요: Kim
안녕하세요, Kim님!
```

**실행 화면 2** (입력 `Kim Minsu`)

```text
이름을 영어로 입력하세요: Kim Minsu
안녕하세요, Kim님!
```

`Kim`을 입력한 뒤 `name` 배열은 다음과 같습니다. `scanf`가 글자 3개를 차례로 넣고, 끝에 널 문자 `'\0'`을 자동으로 붙입니다.

```text
name     [0]  [1]  [2]  [3]   [4] ... [19]
값       'K'  'i'  'm'  '\0'   ?  ...   ?
```

- `%s`는 앞의 공백과 Enter를 건너뛴 뒤, 공백, 탭, Enter가 나오기 **전까지만** 읽습니다. 실행 화면 2에서 `Kim`까지만 저장되고 `Minsu`는 읽지 않습니다.
- `name`이 20칸이므로 `'\0'` 자리 1칸을 빼면 최대 19글자까지 안전하게 넣을 수 있습니다.

### 06-20 문자열에 `&`를 붙이지 않는 이유

**배열 이름은 그 배열의 첫 칸의 주소**입니다. `name`이라고만 써도 `&name[0]`과 같은 주소가 됩니다. `scanf`는 주소가 필요한데, 배열 이름이 이미 주소이므로 `&`를 붙일 필요가 없습니다. 두 값을 `%p`로 출력해 같은지 확인합니다.

```c
#include <stdio.h>

int main(void)
{
    char name[20] = "Kim";

    printf("name     : %p\n", name);
    printf("&name[0] : %p\n", &name[0]);
    printf("name[0]  : %c\n", name[0]);
    return 0;
}
```

**실행 결과(한 예)**

```text
name     : 000000B8F12FF6E8
&name[0] : 000000B8F12FF6E8
name[0]  : K
```

주소 값은 실행마다 다르지만, 첫 줄과 둘째 줄은 언제나 같습니다.

```text
        name  ─┐ (배열 이름 = 첫 칸의 주소)
               ▼
주소     0x2000 0x2001 0x2002 0x2003 0x2004
        ┌──────┬──────┬──────┬──────┬──────┬───
name    │ 'K'  │ 'i'  │ 'm'  │ '\0' │      │ ...
        └──────┴──────┴──────┴──────┴──────┴───
         name[0] name[1] name[2] name[3]
```

| 변수 | 칸 수 | `scanf`에 넘길 주소 | 쓰는 모양 |
|---|---|---|---|
| `int age` | 하나 | `age`의 주소 | `&age` |
| `char grade` | 하나 | `grade`의 주소 | `&grade` |
| `char name[20]` | 20칸 | 첫 칸 `name[0]`의 주소 | `name` (= `&name[0]`) |

`scanf("%s", name);`은 "`name` 주소부터 차례로 글자를 쓰고 끝에 `'\0'`을 붙여라"는 뜻입니다. `printf("%s", name);`도 같은 주소를 받아서 그 주소부터 `'\0'`이 나올 때까지 글자를 출력합니다. 문자열은 출력할 때도 입력할 때도 첫 칸의 주소로 다룹니다.

**길이 제한 `%19s`.** 06-12에서 본 버퍼 오버플로를 막으려면 `%`와 `s` 사이에 읽을 최대 글자 수를 씁니다. `char name[20];`이면 `'\0'` 자리를 남기고 `%19s`로 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char word[5];

    printf("단어를 입력하세요: ");
    scanf("%4s", word);
    printf("저장된 단어: %s\n", word);
    return 0;
}
```

**실행 화면** (입력 `Archer`)

```text
단어를 입력하세요: Archer
저장된 단어: Arch
```

`word`는 5칸이므로 `%4s`로 최대 4글자만 읽고 남은 한 칸에 `'\0'`을 넣습니다. `Archer` 중 `Arch`만 저장되어 배열 밖을 덮어쓰지 않습니다. 읽지 않은 `er`은 입력 버퍼에 남습니다.

### 06-21 입력 버퍼와 `" %c"`

키보드로 친 글자는 Enter를 누르는 순간 **입력 버퍼**라는 임시 저장 공간에 들어갑니다. `scanf`는 키보드에서 직접 읽는 것이 아니라 입력 버퍼에서 글자를 꺼내 갑니다. 이때 Enter도 줄바꿈 문자 `'\n'`으로 버퍼에 함께 들어갑니다.

정수를 입력받은 다음 문자를 입력받는 프로그램입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int age = 0;
    char grade = 'F';

    printf("나이: ");
    scanf("%d", &age);
    printf("등급: ");
    scanf("%c", &grade);
    printf("나이 %d, 등급 코드 %d\n", age, grade);
    return 0;
}
```

**실행 화면** (`20`을 입력하고 Enter)

```text
나이: 20
등급: 나이 20, 등급 코드 10
```

등급을 입력할 틈도 없이 프로그램이 끝나 버립니다. 등급 코드 10은 줄바꿈 문자 `'\n'`의 아스키 코드입니다. 입력 버퍼를 따라가면 원인이 보입니다.

```text
① 20 입력 후 Enter      버퍼: [ '2' ][ '0' ][ '\n' ]
② scanf("%d", &age)     '2' '0'을 꺼내 age = 20
                        버퍼: [ '\n' ]            ← Enter가 남음
③ scanf("%c", &grade)   버퍼에 글자가 있으니 기다리지 않고 '\n'을 꺼냄
                        grade = '\n' (코드 10)
```

`%d`는 숫자가 아닌 `'\n'` 앞에서 읽기를 멈추므로 Enter가 버퍼에 남습니다. `%c`는 공백과 Enter도 글자 하나로 읽기 때문에 남은 `'\n'`을 바로 가져갑니다.

해결 방법은 `%c` 앞에 공백 하나를 넣은 `" %c"`입니다. 형식 문자열의 공백은 "공백, 탭, Enter가 있으면 전부 건너뛰어라"는 뜻입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int age = 0;
    char grade = 'F';

    printf("나이: ");
    scanf("%d", &age);
    printf("등급: ");
    scanf(" %c", &grade);
    printf("나이 %d, 등급 %c, 등급 코드 %d\n", age, grade, grade);
    return 0;
}
```

**실행 화면** (`20` Enter, `A` Enter)

```text
나이: 20
등급: A
나이 20, 등급 A, 등급 코드 65
```

```text
③ scanf(" %c", &grade)  공백이 버퍼의 '\n'을 건너뜀 → 버퍼가 비어 입력을 기다림
④ A 입력 후 Enter       버퍼: [ 'A' ][ '\n' ] → 'A'를 꺼내 grade = 'A'
```

`%d`, `%f`, `%lf`, `%s`는 스스로 앞의 공백과 Enter를 건너뛰므로 이 문제가 없습니다. 다른 입력 뒤에 `%c`로 문자를 받을 때는 항상 `" %c"`로 씁니다.

## 연습문제

### 쉬움

#### 1. 폭 5칸 오른쪽 정렬

정수 `7`과 `123`을 각각 폭 5칸으로 오른쪽 정렬해 대괄호 안에 출력하세요.

입력: 없음

출력:

```text
[    7]
[  123]
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    printf("[%5d]\n", 7);
    printf("[%5d]\n", 123);
    return 0;
}
```

</details>

#### 2. 왼쪽 정렬

정수 `2026`을 폭 6칸으로 왼쪽 정렬해 대괄호 안에 출력하세요.

입력: 없음

출력:

```text
[2026  ]
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    printf("[%-6d]\n", 2026);
    return 0;
}
```

</details>

#### 3. 다섯 자리 학번

`int id = 42;`를 다섯 자리 학번으로 출력하세요. 빈자리는 0으로 채웁니다.

입력: 없음

출력:

```text
학번: 00042
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int id = 42;

    printf("학번: %05d\n", id);
    return 0;
}
```

</details>

#### 4. 실수 폭과 정밀도

`double e = 2.71828;`을 소수점 아래 2자리, 폭 8칸으로 대괄호 안에 출력하세요.

입력: 없음

출력:

```text
[    2.72]
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    double e = 2.71828;

    printf("[%8.2f]\n", e);
    return 0;
}
```

`2.72`는 4칸이므로 왼쪽에 공백 4칸이 붙습니다.

</details>

#### 5. 진행률

`int rate = 75;`를 사용해 진행률을 출력하세요.

입력: 없음

출력:

```text
진행률: 75%
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int rate = 75;

    printf("진행률: %d%%\n", rate);
    return 0;
}
```

</details>

#### 6. 문자열 폭

`char item[] = "Potion";`을 폭 10칸으로 오른쪽 정렬, 왼쪽 정렬 한 번씩 출력하세요.

입력: 없음

출력:

```text
[    Potion]
[Potion    ]
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char item[] = "Potion";

    printf("[%10s]\n", item);
    printf("[%-10s]\n", item);
    return 0;
}
```

</details>

#### 7. 시각 출력

`int hour = 9;`, `int minute = 5;`를 두 자리씩 맞춰 출력하세요.

입력: 없음

출력:

```text
09:05
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int hour = 9;
    int minute = 5;

    printf("%02d:%02d\n", hour, minute);
    return 0;
}
```

</details>

#### 8. 변수의 주소

`int level = 1;`의 값과 주소를 출력하세요. 주소는 실행할 때마다 다를 수 있습니다.

입력: 없음

출력(한 예):

```text
값: 1
주소: 000000F3A54FF8B4
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int level = 1;

    printf("값: %d\n", level);
    printf("주소: %p\n", &level);
    return 0;
}
```

</details>

#### 9. 정수 입력

정수 하나를 입력받아 그대로 출력하세요.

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

    scanf("%d", &n);
    printf("입력한 수: %d\n", n);
    return 0;
}
```

</details>

#### 10. `double` 입력

실수 하나를 `double` 변수에 입력받아 소수점 아래 2자리로 출력하세요.

입력:

```text
3.14159
```

출력:

```text
3.14
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    double x = 0.0;

    scanf("%lf", &x);
    printf("%.2f\n", x);
    return 0;
}
```

`double`에는 `%lf`로 입력받습니다.

</details>

#### 11. 문자와 코드

문자 하나를 입력받아 그 문자와 아스키 코드를 출력하세요.

입력:

```text
A
```

출력:

```text
문자: A, 코드: 65
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char ch = ' ';

    scanf("%c", &ch);
    printf("문자: %c, 코드: %d\n", ch, ch);
    return 0;
}
```

</details>

#### 12. 이름 인사

영어 이름(공백 없음, 19글자 이하)을 입력받아 인사를 출력하세요.

입력:

```text
Kim
```

출력:

```text
Hello, Kim!
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char name[20];

    scanf("%19s", name);
    printf("Hello, %s!\n", name);
    return 0;
}
```

배열 이름 `name`이 이미 주소이므로 `&`를 붙이지 않습니다.

</details>

#### 13. 두 수의 합

정수 두 개를 입력받아 합을 출력하세요.

입력:

```text
3 4
```

출력:

```text
7
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a = 0;
    int b = 0;

    scanf("%d %d", &a, &b);
    printf("%d\n", a + b);
    return 0;
}
```

</details>

#### 14. 키 입력

키(cm)를 `float` 변수에 입력받아 소수점 아래 1자리로 출력하세요.

입력:

```text
172.46
```

출력:

```text
키: 172.5 cm
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    float height = 0.0f;

    scanf("%f", &height);
    printf("키: %.1f cm\n", height);
    return 0;
}
```

`float`에는 `%f`로 입력받습니다. 소수점 아래 둘째 자리 `6`에서 반올림되어 `172.5`가 됩니다.

</details>

#### 15. 제곱과 세제곱

정수 하나를 입력받아 그 수, 제곱, 세제곱을 각각 폭 5칸으로 한 줄에 출력하세요.

입력:

```text
5
```

출력:

```text
    5   25  125
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int n = 0;

    scanf("%d", &n);
    printf("%5d%5d%5d\n", n, n * n, n * n * n);
    return 0;
}
```

</details>

### 보통

#### 16. 상점 목록 표

아래 세 아이템을 표로 출력하세요. 이름은 폭 10칸 왼쪽 정렬, 가격은 폭 7칸, 재고는 폭 5칸 오른쪽 정렬입니다. 구분선은 `=` 22개입니다.

| 이름 | 가격 | 재고 |
|---|---|---|
| Sword | 1500 | 3 |
| Shield | 980 | 12 |
| Potion | 50 | 100 |

입력: 없음

출력:

```text
Item        Price  Qty
======================
Sword        1500    3
Shield        980   12
Potion         50  100
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    printf("%-10s%7s%5s\n", "Item", "Price", "Qty");
    printf("======================\n");
    printf("%-10s%7d%5d\n", "Sword", 1500, 3);
    printf("%-10s%7d%5d\n", "Shield", 980, 12);
    printf("%-10s%7d%5d\n", "Potion", 50, 100);
    return 0;
}
```

한 줄은 10 + 7 + 5 = 22칸입니다.

</details>

#### 17. 총 초 계산

시각을 `시:분:초` 모양으로 입력받아 0시 0분 0초부터 몇 초가 지났는지 출력하세요.

입력:

```text
1:02:05
```

출력:

```text
총 3725초
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int h = 0;
    int m = 0;
    int s = 0;

    scanf("%d:%d:%d", &h, &m, &s);
    printf("총 %d초\n", h * 3600 + m * 60 + s);
    return 0;
}
```

1 × 3600 + 2 × 60 + 5 = 3725입니다.

</details>

#### 18. 몫, 나머지, 나눗셈

정수 두 개를 입력받아 몫, 나머지, 실수 나눗셈 결과(소수점 아래 2자리)를 출력하세요. 둘째 수는 0이 아닙니다.

입력:

```text
7 2
```

출력:

```text
몫: 3
나머지: 1
나눗셈: 3.50
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int a = 0;
    int b = 0;

    scanf("%d %d", &a, &b);
    printf("몫: %d\n", a / b);
    printf("나머지: %d\n", a % b);
    printf("나눗셈: %.2f\n", (double)a / b);
    return 0;
}
```

`a / b`는 정수끼리 나누어 소수점이 버려지므로 `(double)`로 형 변환합니다.

</details>

#### 19. 레벨과 직업 코드

레벨(정수)을 입력받은 뒤, 다음 줄에서 직업 코드(문자 하나)를 입력받아 출력하세요.

입력:

```text
15
W
```

출력:

```text
레벨 15, 직업 W
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int level = 0;
    char job = ' ';

    scanf("%d", &level);
    scanf(" %c", &job);
    printf("레벨 %d, 직업 %c\n", level, job);
    return 0;
}
```

`%c` 앞의 공백이 `15` 뒤에 남은 Enter를 건너뜁니다. `"%c"`로 쓰면 `job`에 `'\n'`이 들어갑니다.

</details>

#### 20. 날짜 바꾸기

날짜를 `년-월-일` 모양으로 입력받아 월과 일을 두 자리로 맞춰 출력하세요.

입력:

```text
2027-3-9
```

출력:

```text
2027년 03월 09일
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int y = 0;
    int m = 0;
    int d = 0;

    scanf("%d-%d-%d", &y, &m, &d);
    printf("%d년 %02d월 %02d일\n", y, m, d);
    return 0;
}
```

</details>

#### 21. 성적표

세 과목 점수(정수)를 입력받아 과목별 점수, 합계, 평균(소수점 아래 2자리)을 출력하세요. 숫자는 모두 폭 6칸 오른쪽 정렬입니다.

입력:

```text
90 85 77
```

출력:

```text
국어 :     90
영어 :     85
수학 :     77
합계 :    252
평균 :  84.00
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int kor = 0;
    int eng = 0;
    int math = 0;

    scanf("%d %d %d", &kor, &eng, &math);
    int sum = kor + eng + math;

    printf("국어 : %6d\n", kor);
    printf("영어 : %6d\n", eng);
    printf("수학 : %6d\n", math);
    printf("합계 : %6d\n", sum);
    printf("평균 : %6.2f\n", sum / 3.0);
    return 0;
}
```

`sum / 3.0`은 실수가 섞여 실수 나눗셈이 됩니다. 252 / 3.0 = 84.0이고 `%6.2f`로 ` 84.00`이 됩니다.

</details>

#### 22. 배열 칸의 주소

`int a[3] = {10, 20, 30};`의 각 칸의 값과 주소, `int` 한 칸의 크기를 출력하세요. 주소는 실행마다 다르지만, 이웃한 칸의 주소 차이가 몇인지 출력 결과로 확인하고 이유를 쓰세요.

입력: 없음

출력(한 예):

```text
a[0] = 10, 주소 0000002A4B8FF8A8
a[1] = 20, 주소 0000002A4B8FF8AC
a[2] = 30, 주소 0000002A4B8FF8B0
int 크기: 4
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int a[3] = {10, 20, 30};

    printf("a[0] = %d, 주소 %p\n", a[0], &a[0]);
    printf("a[1] = %d, 주소 %p\n", a[1], &a[1]);
    printf("a[2] = %d, 주소 %p\n", a[2], &a[2]);
    printf("int 크기: %zu\n", sizeof(int));
    return 0;
}
```

이웃한 칸의 주소는 16진수로 4씩 차이 납니다(`...A8` → `...AC` → `...B0`). 배열은 같은 자료형의 칸이 메모리에 빈틈없이 이어져 있고, `int` 한 칸이 4바이트이기 때문입니다.

</details>

### 어려움

#### 23. 영수증

아이템 두 개의 이름(영어, 공백 없음, 9글자 이하), 단가, 개수를 한 줄에 하나씩 입력받아 영수증을 출력하세요. 이름은 폭 10칸 왼쪽 정렬, 단가 7칸, 개수 5칸, 금액 8칸 오른쪽 정렬입니다. 합계 줄은 `Sum`을 이름 열(폭 10칸 왼쪽 정렬)에 쓰고, 두 금액의 합을 폭 20칸 오른쪽 정렬로 이어 씁니다. 구분선은 `=` 30개입니다.

입력:

```text
Sword 1500 2
Potion 300 5
```

출력:

```text
Item        Price  Qty   Total
==============================
Sword        1500    2    3000
Potion        300    5    1500
==============================
Sum                       4500
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char name1[10];
    int price1 = 0;
    int qty1 = 0;
    char name2[10];
    int price2 = 0;
    int qty2 = 0;

    scanf("%9s %d %d", name1, &price1, &qty1);
    scanf("%9s %d %d", name2, &price2, &qty2);

    int total1 = price1 * qty1;
    int total2 = price2 * qty2;

    printf("%-10s%7s%5s%8s\n", "Item", "Price", "Qty", "Total");
    printf("==============================\n");
    printf("%-10s%7d%5d%8d\n", name1, price1, qty1, total1);
    printf("%-10s%7d%5d%8d\n", name2, price2, qty2, total2);
    printf("==============================\n");
    printf("%-10s%20d\n", "Sum", total1 + total2);
    return 0;
}
```

- 이름 배열은 10칸이므로 `%9s`로 최대 9글자만 읽습니다. 이름에는 `&`가 없고 숫자에는 `&`가 있습니다.
- 모든 줄은 10 + 7 + 5 + 8 = 30칸입니다. 합계 줄은 `Sum` 열 10칸 + 나머지 20칸으로 30칸을 맞춥니다.

</details>

#### 24. 초를 날짜와 시각으로

초(정수)를 입력받아 `일 시:분:초` 모양으로 출력하세요. 시, 분, 초는 두 자리로 맞춥니다.

입력:

```text
90061
```

출력:

```text
1일 01:01:01
```

입력:

```text
3725
```

출력:

```text
0일 01:02:05
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    int total = 0;

    scanf("%d", &total);

    int day = total / 86400;
    int hour = total % 86400 / 3600;
    int minute = total % 3600 / 60;
    int second = total % 60;

    printf("%d일 %02d:%02d:%02d\n", day, hour, minute, second);
    return 0;
}
```

- 하루는 24 × 60 × 60 = 86400초, 한 시간은 3600초입니다.
- 90061초: 일 = 90061 / 86400 = 1, 시 = 90061 % 86400 / 3600 = 3661 / 3600 = 1, 분 = 90061 % 3600 / 60 = 61 / 60 = 1, 초 = 90061 % 60 = 1입니다.
- `%`와 `/`는 우선순위가 같아 왼쪽부터 계산하므로 `total % 86400 / 3600`은 `(total % 86400) / 3600`입니다.

</details>

#### 25. 한 글자 암호

대문자 하나와 밀 칸 수(0 이상 25 이하의 정수)를 입력받아, 알파벳을 그 칸 수만큼 뒤로 민 글자를 출력하세요. `Z` 다음은 다시 `A`입니다. 글자 옆에 아스키 코드를 괄호로 붙입니다.

입력:

```text
C 3
```

출력:

```text
C(67) -> F(70)
```

입력:

```text
Y 3
```

출력:

```text
Y(89) -> B(66)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char ch = 'A';
    int k = 0;

    scanf(" %c %d", &ch, &k);

    char result = (ch - 'A' + k) % 26 + 'A';

    printf("%c(%d) -> %c(%d)\n", ch, ch, result, result);
    return 0;
}
```

- `ch - 'A'`는 알파벳 순서 번호입니다(`A`는 0, `Y`는 24).
- 여기에 `k`를 더하고 `% 26`을 하면 26 이상이 된 번호가 다시 0부터 시작합니다. `Y`에 3을 더하면 27이고, 27 % 26 = 1입니다.
- 번호에 `'A'`를 더하면 다시 글자가 됩니다. 1 + 65 = 66은 `B`입니다.

</details>

---

[<< 이전 문서](./05-constants-types.md) / [다음 문서 >>](./07-condition-branch.md)

[상위 문서로 돌아가기](./README.md)
