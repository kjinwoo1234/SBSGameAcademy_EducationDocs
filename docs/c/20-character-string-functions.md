# Chapter 20 문자/문자열 관련 함수

## 학습 목표

- `putchar`와 `getchar`로 문자 하나를 출력하고 입력받으며, `getchar`가 `int`를 돌려주는 이유와 `EOF`를 설명한다.
- `scanf("%s")`가 띄어쓰기에서 멈추는 이유를 입력 버퍼로 설명하고, `fgets`로 공백이 섞인 한 줄을 입력받는다.
- `fgets`가 남긴 줄 끝의 `'\n'`을 지우고, `scanf` 다음에 `fgets`를 쓸 때 남은 줄바꿈을 비운다.
- `puts`로 문자열을 출력한다.
- `string.h`의 `strlen`, `strcpy`, `strcat`, `strcmp`, `strncpy`를 각각 사용하고, 같은 일을 하는 함수를 직접 만든다.

## 본문

### 20-1 문자와 문자열 다시 보기

**문자**는 글자 하나이고, C에서는 `char` 자료형에 아스키 코드 번호로 저장됩니다. `'A'`는 사실 정수 65입니다(Chapter 05).

**문자열**은 글자 여러 개를 담은 `char` 배열이고, 마지막 글자 다음 칸에 끝을 알리는 널 문자 `'\0'`이 들어 있습니다. 문자열은 배열 이름, 곧 첫 칸의 주소로 다룹니다(Chapter 06, 13).

```text
char name[8] = "Kim";

인덱스   [0]   [1]   [2]   [3]   [4]   [5]   [6]   [7]
name     'K'   'i'   'm'   '\0'  '\0'  '\0'  '\0'  '\0'
         ▲
         name = &name[0]
```

문자열 리터럴은 `const char *` 포인터로 가리킬 수 있고(Chapter 13), 문자열을 함수에 넘기면 첫 칸의 주소가 전달됩니다(Chapter 14). 함수가 문자열을 읽기만 할 때는 매개변수를 `const char *`로 씁니다.

C는 문자와 문자열을 다루는 함수를 미리 만들어 제공합니다. 이렇게 C와 함께 제공되는 함수 모음을 **표준 라이브러리**라고 하며, `printf`와 `scanf`도 그중 하나입니다. 문자와 문자열을 다루는 대표 함수는 아래와 같습니다.

| 단위 | 입력 | 출력 | 들어 있는 곳 |
|---|---|---|---|
| 문자 하나 | `getchar` | `putchar` | `stdio.h` |
| 한 줄 문자열 | `fgets` | `puts` | `stdio.h` |
| 문자열 다루기 | `strlen`, `strcpy`, `strcat`, `strcmp`, `strncpy` | | `string.h` |

### 20-2 문자 하나 출력: `putchar`

**`putchar`**는 문자 하나를 화면에 출력하는 함수입니다. 괄호 안에 출력할 문자를 넣습니다. `printf("%c", ch)`와 같은 일을 더 짧게 합니다.

```c
#include <stdio.h>

int main(void)
{
    putchar('H');
    putchar('i');
    putchar('!');
    putchar('\n');
    putchar(65);
    putchar('A' + 2);
    putchar('\n');
    return 0;
}
```

**출력**

```text
Hi!
AC
```

**코드 해석**

- `putchar('H')`, `putchar('i')`, `putchar('!')`가 차례로 한 글자씩 출력해서 `Hi!`가 됩니다. 줄바꿈도 문자 하나이므로 `putchar('\n')`으로 줄을 바꿉니다.
- `putchar(65)`는 `A`를 출력합니다. 문자는 아스키 코드 번호이고, 65는 `'A'`의 번호입니다.
- `'A' + 2`는 `65 + 2 = 67`이고 67은 `'C'`입니다. 계산 결과도 문자로 출력됩니다.

`putchar`를 반복문과 함께 쓰면 문자열을 한 글자씩 출력할 수 있습니다. `'\0'`이 나올 때까지 도는 모양은 Chapter 09와 같습니다.

```c
#include <stdio.h>

int main(void)
{
    char word[] = "Dragon";
    int i;

    for (i = 0; word[i] != '\0'; i++)
    {
        putchar(word[i]);
        putchar(' ');
    }
    putchar('\n');
    return 0;
}
```

**출력**

```text
D r a g o n 
```

**코드 해석**

- `i`가 0부터 5까지 돌며 `word[i]`를 출력하고 그 뒤에 공백 하나를 출력합니다.
- `i`가 6이 되면 `word[6]`이 `'\0'`이라 반복이 끝나고, 마지막에 `putchar('\n')`으로 줄을 바꿉니다.

Chapter 13에서 배운 포인터로 돌아도 같은 결과가 나옵니다. 포인터 `p`가 가리키는 글자를 출력하고, `p++`로 다음 칸으로 옮깁니다.

```c
#include <stdio.h>

int main(void)
{
    const char *p = "Dragon";

    while (*p != '\0')
    {
        putchar(*p);
        putchar(' ');
        p++;
    }
    putchar('\n');
    return 0;
}
```

**출력**

```text
D r a g o n 
```

### 20-3 문자 하나 입력: `getchar`

**`getchar`**는 입력 버퍼에서 문자 하나를 꺼내 돌려주는 함수입니다. 괄호 안에는 아무것도 넣지 않고, 돌려받은 값을 `int` 변수에 담습니다. `int`에 담는 이유는 20-4에서 설명합니다.

```c
#include <stdio.h>

int main(void)
{
    int ch;

    ch = getchar();
    printf("읽은 글자: %c\n", ch);
    printf("아스키 코드: %d\n", ch);
    return 0;
}
```

**입력 1**

```text
A
```

**출력 1**

```text
읽은 글자: A
아스키 코드: 65
```

**입력 2**

```text
apple
```

**출력 2**

```text
읽은 글자: a
아스키 코드: 97
```

**코드 해석**

- `getchar()`는 입력 버퍼가 비어 있으면 키보드 입력을 기다립니다. `A`를 치고 Enter를 누르면 버퍼에 `'A'`와 `'\n'`이 들어가고, 그중 첫 글자 `'A'`를 꺼내 `ch`에 담습니다.
- 입력 2처럼 `apple`을 쳐도 `getchar`는 한 번에 한 글자만 꺼냅니다. 첫 글자 `'a'`만 읽고, 나머지 `pple`과 Enter는 버퍼에 남은 채 프로그램이 끝납니다.

#### 버퍼에 남은 글자를 차례로 꺼내기

`getchar`를 여러 번 부르면 버퍼에 남은 글자를 앞에서부터 하나씩 꺼냅니다. Chapter 06에서 본 것처럼 Enter도 줄바꿈 문자 `'\n'`으로 버퍼에 들어 있습니다.

```c
#include <stdio.h>

int main(void)
{
    int a, b, c;

    a = getchar();
    b = getchar();
    c = getchar();
    printf("%d %d %d\n", a, b, c);
    return 0;
}
```

**입력**

```text
Hi
```

**출력**

```text
72 105 10
```

**코드 해석**

```text
Hi 입력 후 Enter     버퍼: [ 'H' ][ 'i' ][ '\n' ]
a = getchar();      'H'를 꺼냄 → a = 72    버퍼: [ 'i' ][ '\n' ]
b = getchar();      'i'를 꺼냄 → b = 105   버퍼: [ '\n' ]
c = getchar();      '\n'을 꺼냄 → c = 10   버퍼: 비어 있음
```

- 키보드 입력을 기다리는 것은 첫 번째 `getchar`뿐입니다. 두 번째와 세 번째는 버퍼에 글자가 남아 있으므로 기다리지 않고 바로 꺼냅니다.
- 세 번째 값 10은 줄바꿈 문자 `'\n'`의 아스키 코드입니다. Enter도 글자 하나로 읽힌다는 것을 숫자로 확인할 수 있습니다.

### 20-4 `getchar`가 `int`를 돌려주는 이유: `EOF`

입력이 더 이상 없을 때 `getchar`는 "읽을 글자가 없다"는 것을 알려야 합니다. 이때 어떤 글자의 코드와도 겹치지 않는 특별한 값을 돌려주는데, 이 값의 이름이 **`EOF`**(End Of File, 입력의 끝)입니다. `EOF`는 `stdio.h`에 들어 있는 이름이고 값은 `-1`입니다.

`char` 한 칸에 담기는 문자 코드 256가지와 `EOF`까지 모두 구별하려면 `char`보다 넓은 자료형이 필요합니다. 그래서 `getchar`는 `int`를 돌려주고, 받는 변수도 `int`로 만듭니다.

| `getchar`가 돌려주는 값 | 뜻 |
|---|---|
| 0 이상 | 읽은 글자의 코드 |
| `EOF`(-1) | 더 읽을 입력이 없음 |

키보드로 "입력 끝"을 보내려면 Windows 콘솔 창에서 **줄 맨 앞에서 Ctrl+Z를 누른 뒤 Enter**를 누릅니다. 화면에는 `^Z`가 표시됩니다.

```c
#include <stdio.h>

int main(void)
{
    int ch;
    int count = 0;

    ch = getchar();
    while (ch != EOF)
    {
        putchar(ch);
        count++;
        ch = getchar();
    }
    printf("글자 수: %d\n", count);
    printf("EOF = %d\n", EOF);
    return 0;
}
```

**실행 화면** (`cat` Enter, `ox` Enter, Ctrl+Z Enter)

```text
cat
cat
ox
ox
^Z
글자 수: 7
EOF = -1
```

**코드 해석**

- `cat`을 치고 Enter를 누르면 버퍼에 `c`, `a`, `t`, `'\n'`이 들어갑니다. 반복문이 네 글자를 하나씩 꺼내 `putchar`로 그대로 출력하므로 같은 줄이 한 번 더 나옵니다. 그다음 `getchar`는 버퍼가 비어 다시 입력을 기다립니다.
- `ox` Enter도 같은 방식으로 세 글자(`o`, `x`, `'\n'`)가 출력됩니다.
- Ctrl+Z와 Enter를 누르면 `getchar`가 `EOF`를 돌려주어 `ch != EOF`가 거짓이 되고 반복이 끝납니다.
- 글자 수 7은 `c a t \n` 4개와 `o x \n` 3개를 더한 값입니다. Enter도 글자로 셉니다.

#### 대입과 비교를 한 줄에 쓰기

위 예제는 `ch = getchar();`를 반복문 앞과 안에 두 번 썼습니다. C 프로그램에서는 이것을 조건 안에 한 번만 쓰는 모양을 아주 많이 씁니다.

```c
while ((ch = getchar()) != '\n')
```

대입식 `ch = getchar()`는 대입을 한 뒤 **대입한 값 자체**를 결과로 남깁니다. 그래서 이 조건은 아래 순서로 계산됩니다.

| 순서 | 계산 | 예: 버퍼에 `'H'`가 있을 때 |
|---|---|---|
| 1 | `getchar()`가 글자를 꺼냄 | 72 |
| 2 | `ch = 72`로 대입, 식의 값은 72 | `ch`는 72 |
| 3 | `72 != '\n'`을 비교 | 참 → 본문 실행 |

괄호가 꼭 필요합니다. `ch = getchar() != '\n'`처럼 쓰면 `!=`가 `=`보다 먼저 계산되어, `ch`에 글자가 아니라 비교 결과 1이나 0이 들어갑니다. 아래 프로그램은 이 모양으로 Enter가 나올 때까지 한 줄의 글자 수를 셉니다.

```c
#include <stdio.h>

int main(void)
{
    int ch;
    int count = 0;

    while ((ch = getchar()) != '\n')
    {
        count++;
    }
    printf("글자 수: %d\n", count);
    return 0;
}
```

**입력**

```text
Hello World
```

**출력**

```text
글자 수: 11
```

**코드 해석**

- `H`부터 `d`까지 11글자(공백 포함)를 꺼낼 때마다 `count`가 1씩 늘어납니다.
- 12번째로 꺼낸 글자는 `'\n'`이라 조건이 거짓이 되고 반복이 끝납니다. 이 줄바꿈은 세지 않습니다.

### 20-5 `scanf("%s")`가 띄어쓰기에서 멈추는 이유

Chapter 06에서 `scanf("%s", name)`에 `Kim Minsu`를 입력하면 `Kim`만 저장되었습니다. `%s`는 공백, 탭, Enter가 나오기 **전까지만** 읽기 때문입니다. 읽지 않은 나머지는 사라지지 않고 입력 버퍼에 남습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int main(void)
{
    char first[20];
    char second[20];

    scanf("%19s", first);
    printf("첫 번째: %s\n", first);
    scanf("%19s", second);
    printf("두 번째: %s\n", second);
    return 0;
}
```

**실행 화면** (`Kim Minsu`를 한 번 입력하고 Enter)

```text
Kim Minsu
첫 번째: Kim
두 번째: Minsu
```

**코드 해석**

```text
입력 후 버퍼             [K][i][m][ ][M][i][n][s][u][\n]
scanf("%19s", first)    K i m을 읽고 공백 앞에서 멈춤 → first = "Kim"
남은 버퍼               [ ][M][i][n][s][u][\n]
scanf("%19s", second)   앞 공백을 건너뛰고 M i n s u를 읽음 → second = "Minsu"
남은 버퍼               [\n]
```

- 입력은 한 번만 했는데 두 번째 `scanf`가 기다리지 않고 바로 `Minsu`를 읽었습니다. 첫 번째 `scanf`가 남긴 글자가 버퍼에 있었기 때문입니다.
- `%s`에게 공백은 "단어가 끝났다"는 표시입니다. 그래서 `%s`로는 띄어쓰기가 들어간 이름이나 문장을 한 변수에 받을 수 없습니다. 한 줄 전체를 받으려면 `fgets`를 씁니다.

### 20-6 한 줄 입력: `fgets`

**`fgets`**는 Enter가 나올 때까지 한 줄을 통째로 읽어 `char` 배열에 저장하는 함수입니다. 공백도 다른 글자와 똑같이 저장합니다.

```c
fgets(배열, 배열의 크기, stdin);
```

| 인자 | 뜻 |
|---|---|
| 배열 | 읽은 글자를 저장할 `char` 배열(첫 칸의 주소) |
| 배열의 크기 | 보통 `sizeof(배열)`. `fgets`는 `'\0'` 자리 1칸을 남기고 최대 (크기 - 1)글자까지만 읽음 |
| `stdin` | 어디서 읽을지. **`stdin`**(표준 입력)은 키보드 입력을 뜻하는 이름이며 `stdio.h`에 들어 있음. 키보드 대신 파일에서 읽는 방법은 Chapter 24 |

`fgets`는 아래 둘 중 먼저 일어나는 때에 읽기를 멈추고, 읽은 글자 뒤에 `'\0'`을 붙입니다.

1. 줄바꿈 `'\n'`을 읽었을 때. 이때 `'\n'`도 배열에 **함께 저장**합니다.
2. (크기 - 1)글자를 채웠을 때.

```c
#include <stdio.h>

int main(void)
{
    char line[20];

    fgets(line, sizeof(line), stdin);
    printf("[%s]\n", line);
    return 0;
}
```

**입력**

```text
Kim Minsu
```

**출력**

```text
[Kim Minsu
]
```

**코드 해석**

```text
인덱스  [0] [1] [2] [3] [4] [5] [6] [7] [8] [9]  [10] ... [19]
line    'K' 'i' 'm' ' ' 'M' 'i' 'n' 's' 'u' '\n' '\0' ...
```

- 공백을 포함한 `Kim Minsu` 9글자가 모두 저장되었습니다. `%s`와 달리 공백에서 멈추지 않습니다.
- 대괄호를 붙여 출력해 보면 `]`가 다음 줄에 찍힙니다. Enter로 들어온 `'\n'`이 9번 칸에 함께 저장되어, `%s`가 그 줄바꿈까지 출력했기 때문입니다. 이 `'\n'`을 지우는 방법은 20-8에서 다룹니다.
- `fgets`는 배열 크기를 함께 받아 범위 밖에 쓰지 않으므로 Visual Studio가 C4996 오류를 내지 않습니다. `scanf`를 쓰지 않는 이 프로그램은 `#define _CRT_SECURE_NO_WARNINGS` 없이도 빌드됩니다.

#### 배열보다 긴 줄을 입력하면

`fgets`는 (크기 - 1)글자를 채우면 줄이 끝나지 않았어도 멈춥니다. 읽지 못한 나머지는 입력 버퍼에 남고, 다음 `fgets`가 이어서 읽습니다.

```c
#include <stdio.h>

int main(void)
{
    char a[5];
    char b[5];

    fgets(a, sizeof(a), stdin);
    fgets(b, sizeof(b), stdin);
    printf("[%s]\n", a);
    printf("[%s]\n", b);
    return 0;
}
```

**입력**

```text
Archer
```

**출력**

```text
[Arch]
[er
]
```

**코드 해석**

```text
입력 후 버퍼     [A][r][c][h][e][r][\n]
첫 번째 fgets    4글자를 채워 멈춤 → a = "Arch"     남은 버퍼 [e][r][\n]
두 번째 fgets    '\n'까지 읽음    → b = "er\n"     남은 버퍼 비어 있음
```

- `a`는 5칸이라 `'\0'` 자리를 남기고 4글자 `Arch`만 저장했습니다. 배열 밖을 덮어쓰지 않습니다.
- 두 번째 `fgets`는 키보드 입력을 기다리지 않고 버퍼에 남은 `er`과 `'\n'`을 읽었습니다.
- `a`에는 `'\n'`이 없고 `b`에는 있습니다. `'\n'`이 저장되어 있다는 것은 "줄 전체를 다 읽었다"는 뜻입니다.

#### `fgets`의 반환값

`fgets`는 읽기에 성공하면 넘겨받은 배열의 주소를 돌려주고, 더 읽을 입력이 없으면(Ctrl+Z) `NULL`을 돌려줍니다. 그래서 `fgets(...) != NULL`을 반복 조건으로 쓰면 입력이 끝날 때까지 한 줄씩 처리할 수 있습니다.

```c
#include <stdio.h>

int main(void)
{
    char line[100];

    while (fgets(line, sizeof(line), stdin) != NULL)
    {
        printf("> %s", line);
    }
    printf("끝\n");
    return 0;
}
```

**실행 화면** (`hello` Enter, `bye` Enter, Ctrl+Z Enter)

```text
hello
> hello
bye
> bye
^Z
끝
```

**코드 해석**

- `line`에 `'\n'`까지 들어 있으므로 `printf("> %s", line)`의 형식 문자열에는 `\n`을 붙이지 않았습니다. 붙이면 줄마다 빈 줄이 하나씩 더 생깁니다.
- Ctrl+Z와 Enter를 누르면 `fgets`가 `NULL`을 돌려주어 반복이 끝나고 `끝`이 출력됩니다.

### 20-7 문자열 출력: `puts`

**`puts`**는 문자열을 출력한 뒤 줄바꿈을 **자동으로 하나 붙이는** 함수입니다. `printf("%s\n", 문자열)`과 같은 일을 합니다.

```c
#include <stdio.h>

int main(void)
{
    char name[] = "Archer";

    puts("Hello");
    puts(name);
    printf("%s\n", name);
    printf("%s", name);
    printf("|\n");
    return 0;
}
```

**출력**

```text
Hello
Archer
Archer
Archer|
```

**코드 해석**

- `puts("Hello")`와 `puts(name)`은 문자열 뒤에 줄을 바꿉니다. 괄호 안에 `\n`을 적지 않았습니다.
- 셋째 줄 `printf("%s\n", name)`은 `puts(name)`과 출력이 똑같습니다.
- `printf("%s", name)`은 줄을 바꾸지 않으므로 바로 뒤의 `|`가 같은 줄에 붙습니다.
- `puts`에는 `%d` 같은 형식 지정자를 쓸 수 없습니다. 문자열 하나를 그대로 출력할 때만 씁니다.

#### `fgets`로 읽은 줄을 `puts`로 출력하면

`fgets`가 저장한 줄 끝에는 `'\n'`이 있고, `puts`는 줄바꿈을 하나 더 붙입니다. 그래서 빈 줄이 생깁니다.

```c
#include <stdio.h>

int main(void)
{
    char line[20];

    fgets(line, sizeof(line), stdin);
    puts(line);
    puts("끝");
    return 0;
}
```

**입력**

```text
hello
```

**출력**

```text
hello

끝
```

**코드 해석**

- `line`은 `"hello\n"`입니다. `puts`가 `hello`와 저장된 `'\n'`을 출력하고, 자기가 붙이는 줄바꿈을 하나 더 출력합니다. 줄바꿈이 두 번이라 `hello`와 `끝` 사이에 빈 줄이 생깁니다.
- 입력받은 줄을 출력하거나, 길이를 세거나, 다른 문자열과 비교하기 전에는 이 `'\n'`을 지워야 합니다.

### 20-8 줄 끝의 `'\n'` 지우기

`'\n'`을 지우는 방법은 `'\n'`이 있는 칸에 `'\0'`을 넣는 것입니다. 문자열은 첫 번째 `'\0'`에서 끝나므로(Chapter 05), `'\n'` 자리에서 문자열이 끝나게 됩니다.

```text
지우기 전   'K' 'i' 'm' '\n' '\0'
지운 뒤     'K' 'i' 'm' '\0' '\0'
                        ▲ '\n' 자리에 '\0'
```

`'\0'`이 나올 때까지 돌면서 `'\n'`을 찾으면 `'\0'`으로 바꾸고 멈춥니다. 여러 번 쓸 것이므로 함수로 만듭니다. Chapter 14에서 본 것처럼 배열을 넘기면 첫 칸의 주소가 전달되므로, 함수 안에서 바꾼 칸은 원래 배열에 그대로 남습니다.

```c
#include <stdio.h>

void remove_newline(char *s)
{
    int i = 0;

    while (s[i] != '\0')
    {
        if (s[i] == '\n')
        {
            s[i] = '\0';
            break;
        }
        i++;
    }
}

int main(void)
{
    char line[20];

    fgets(line, sizeof(line), stdin);
    remove_newline(line);
    printf("[%s]\n", line);
    puts(line);
    puts("끝");
    return 0;
}
```

**입력**

```text
Kim Minsu
```

**출력**

```text
[Kim Minsu]
Kim Minsu
끝
```

**코드 해석**

- `remove_newline`은 9번 칸에서 `'\n'`을 찾아 `'\0'`으로 바꿉니다. 이제 `line`은 `"Kim Minsu"`이므로 `]`가 같은 줄에 붙고, `puts`도 빈 줄을 만들지 않습니다.
- 매개변수가 `const char *`가 아니라 `char *`인 이유는 함수가 문자열의 칸을 바꾸기 때문입니다.
- 입력이 배열보다 길어 `'\n'`이 저장되지 않았다면, `'\0'`까지 돌아도 `'\n'`을 만나지 않으므로 아무것도 바꾸지 않습니다.

### 20-9 `scanf` 다음에 `fgets`를 쓸 때

`scanf("%d")`로 숫자를 받은 다음 `fgets`로 한 줄을 받으면 `fgets`가 입력을 기다리지 않고 바로 끝납니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void remove_newline(char *s)
{
    int i = 0;

    while (s[i] != '\0')
    {
        if (s[i] == '\n')
        {
            s[i] = '\0';
            break;
        }
        i++;
    }
}

int main(void)
{
    int level;
    char name[20];

    printf("레벨: ");
    scanf("%d", &level);
    printf("이름: ");
    fgets(name, sizeof(name), stdin);
    remove_newline(name);
    printf("[%s] 레벨 %d\n", name, level);
    return 0;
}
```

**실행 화면** (`7`을 입력하고 Enter)

```text
레벨: 7
이름: [] 레벨 7
```

**코드 해석**

```text
① 7 입력 후 Enter           버퍼: [ '7' ][ '\n' ]
② scanf("%d", &level)       '7'을 꺼내 level = 7       버퍼: [ '\n' ]
③ fgets(name, ...)          버퍼의 '\n'을 읽자마자 멈춤 → name = "\n"
④ remove_newline(name)       name = ""  (빈 문자열)
```

- Chapter 06의 `%c`와 같은 문제입니다. `%d`는 숫자 뒤의 `'\n'`을 버퍼에 남기고, `fgets`는 `'\n'`을 만나면 한 줄이 끝났다고 보고 멈춥니다.
- `%c`는 `" %c"`로 해결했지만 `fgets`에는 형식 문자열이 없어서 그 방법을 쓸 수 없습니다.

해결 방법은 `scanf` 바로 뒤에서 `getchar`로 버퍼에 남은 글자를 `'\n'`까지 꺼내 버리는 것입니다.

```c
while (getchar() != '\n')
{
}
```

`getchar()`가 꺼낸 글자가 `'\n'`이 아니면 본문(비어 있음)을 실행하고 다시 꺼냅니다. `'\n'`을 꺼내면 조건이 거짓이 되어 끝납니다. 꺼낸 글자는 어디에도 저장하지 않으므로 그대로 버려집니다. 본문에 할 일이 없으므로 중괄호를 비워 둡니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

void remove_newline(char *s)
{
    int i = 0;

    while (s[i] != '\0')
    {
        if (s[i] == '\n')
        {
            s[i] = '\0';
            break;
        }
        i++;
    }
}

int main(void)
{
    int level;
    char name[20];

    printf("레벨: ");
    scanf("%d", &level);
    while (getchar() != '\n')
    {
    }
    printf("이름: ");
    fgets(name, sizeof(name), stdin);
    remove_newline(name);
    printf("[%s] 레벨 %d\n", name, level);
    return 0;
}
```

**실행 화면** (`7` Enter, `Kim Minsu` Enter)

```text
레벨: 7
이름: Kim Minsu
[Kim Minsu] 레벨 7
```

**코드 해석**

```text
② scanf("%d", &level)       level = 7                  버퍼: [ '\n' ]
③ while (getchar() != '\n') '\n'을 꺼내 버리고 끝      버퍼: 비어 있음
④ fgets(name, ...)          버퍼가 비어 입력을 기다림 → Kim Minsu Enter
```

- 버퍼가 비었으므로 `fgets`가 키보드 입력을 기다립니다.
- 레벨 자리에 `7 abc`처럼 숫자 뒤에 다른 글자를 더 쳐도, 이 반복문이 ` abc`와 `'\n'`을 모두 버리므로 이름 입력에 섞이지 않습니다.
- `scanf` 다음에 `fgets`가 올 때는 항상 이 반복문을 사이에 넣습니다.

### 20-10 문자열 함수와 `string.h`

정수는 `=`로 대입하고 `==`로 비교합니다. 문자열은 그렇게 할 수 없습니다. 배열 이름에는 대입할 수 없어서 `b = a;`는 오류 C2106이 나고(Chapter 09), `a == b`는 내용이 아니라 두 배열의 **주소**를 비교합니다.

```c
#include <stdio.h>

int main(void)
{
    char a[10] = "abc";
    char b[10] = "abc";

    if (a == b)
    {
        printf("같음\n");
    }
    else
    {
        printf("다름\n");
    }
    printf("a: %p\n", a);
    printf("b: %p\n", b);
    return 0;
}
```

**출력 (한 예)**

```text
다름
a: 000000A3D4AFF7F8
b: 000000A3D4AFF818
```

**코드 해석**

- 두 배열에 같은 글자 `abc`가 들어 있지만 `다름`이 출력됩니다. `a`와 `b`는 각각 첫 칸의 주소이고, 두 배열은 메모리의 서로 다른 곳에 있으므로 주소가 다릅니다.
- 주소 값은 실행할 때마다 달라질 수 있지만, 두 주소가 서로 다르다는 점은 언제나 같습니다.

문자열의 길이 재기, 복사, 이어 붙이기, 비교는 글자를 하나씩 다루는 반복문으로 해야 합니다. 이런 일을 하는 함수가 표준 라이브러리에 준비되어 있고, 이 함수들을 쓰려면 맨 위에 `#include <string.h>`를 적습니다. `printf`를 쓰려고 `#include <stdio.h>`를 적는 것과 같은 이유이며, `#include`의 자세한 뜻은 Chapter 26에서 다룹니다.

| 함수 | 하는 일 | 쓰는 모양 | 돌려주는 값 |
|---|---|---|---|
| `strlen` | 길이 구하기 | `strlen(s)` | `'\0'` 앞까지의 글자 수 |
| `strcpy` | 복사 | `strcpy(dest, src)` | `dest` |
| `strcat` | 뒤에 이어 붙이기 | `strcat(dest, src)` | `dest` |
| `strcmp` | 비교 | `strcmp(a, b)` | 같으면 0, `a`가 사전 순서로 앞이면 음수, 뒤면 양수 |
| `strncpy` | 최대 n글자 복사 | `strncpy(dest, src, n)` | `dest` |

- 이름은 string(문자열)의 `str`에 length(길이), copy(복사), concatenate(잇기), compare(비교)의 줄임말을 붙인 것입니다.
- `dest`(destination, 목적지)는 결과를 받을 배열, `src`(source, 원본)는 읽어 올 문자열입니다. 결과가 왼쪽 인자에 들어가는 것은 대입 `dest = src`의 방향과 같습니다.
- `strcpy`, `strcat`, `strncpy`가 돌려주는 `dest`는 보통 쓰지 않습니다.

### 20-11 길이 구하기: `strlen`

**`strlen`**은 문자열의 첫 글자부터 `'\0'` 바로 앞까지의 글자 수를 돌려줍니다. `'\0'`은 세지 않습니다.

`strlen`이 돌려주는 값의 자료형은 **`size_t`**입니다. `size_t`는 크기와 개수를 담기 위한 부호 없는 정수 자료형이고, `sizeof`의 결과도 이 자료형입니다. 그래서 `sizeof`처럼 `%zu`로 출력합니다.

```c
#include <stdio.h>
#include <string.h>

int main(void)
{
    char word[20] = "Hello";
    char empty[10] = "";
    const char *title = "Dragon Quest";

    printf("%zu\n", strlen(word));
    printf("%zu\n", sizeof(word));
    printf("%zu\n", strlen(empty));
    printf("%zu\n", strlen(title));
    printf("%zu\n", sizeof(title));
    return 0;
}
```

**출력**

```text
5
20
0
12
8
```

**코드 해석**

| 식 | 결과 | 이유 |
|---|---|---|
| `strlen(word)` | 5 | `H e l l o` 다섯 글자 뒤에 `'\0'` |
| `sizeof(word)` | 20 | 배열 전체 칸 수. 글자 수와 관계없음 |
| `strlen(empty)` | 0 | `""`는 0번 칸이 바로 `'\0'`인 **빈 문자열** |
| `strlen(title)` | 12 | `Dragon` 6 + 공백 1 + `Quest` 5 |
| `sizeof(title)` | 8 | `title`은 포인터 변수라서 포인터 크기 8바이트(Chapter 12) |

- 글자 수가 필요할 때는 `sizeof`가 아니라 `strlen`을 씁니다. 특히 포인터로 가리키는 문자열은 `sizeof`로 길이를 알 수 없습니다.

#### `strlen`으로 `'\n'` 지우기

`strlen`을 쓰면 20-8의 `remove_newline`을 더 짧게 쓸 수 있습니다. `fgets`가 저장한 `'\n'`은 있다면 언제나 마지막 글자, 곧 `len - 1`번 칸에 있습니다.

`strlen`의 결과를 `int` 변수에 담을 때는 Chapter 09의 `sizeof`처럼 `(int)`로 형 변환합니다.

```c
#include <stdio.h>
#include <string.h>

int main(void)
{
    char line[20];
    int len;

    fgets(line, sizeof(line), stdin);
    len = (int)strlen(line);
    printf("지우기 전 길이: %d\n", len);

    if (len > 0 && line[len - 1] == '\n')
    {
        line[len - 1] = '\0';
    }
    printf("지운 뒤 길이: %d\n", (int)strlen(line));
    printf("[%s]\n", line);
    return 0;
}
```

**입력**

```text
Kim
```

**출력**

```text
지우기 전 길이: 4
지운 뒤 길이: 3
[Kim]
```

**코드 해석**

- `fgets` 직후 `line`은 `"Kim\n"`이라 길이가 4입니다. `'\n'`도 글자 하나로 셉니다.
- 마지막 칸 `line[3]`이 `'\n'`이므로 그 자리에 `'\0'`을 넣으면 길이가 3이 됩니다.
- `len > 0`을 먼저 검사하는 이유: 빈 문자열이면 `len - 1`이 `-1`이라 `line[-1]`은 범위 밖 접근입니다. `&&`는 왼쪽이 거짓이면 오른쪽을 계산하지 않으므로(Chapter 07의 단락 평가) `line[-1]`을 읽지 않습니다.

#### 직접 만들기: `my_strlen`

`strlen`이 하는 일은 Chapter 09에서 반복문으로 길이를 센 것과 같습니다. 함수로 만들면 아래와 같습니다. 이 함수는 문자열을 읽기만 하므로 매개변수를 `const char *`로 씁니다.

```c
#include <stdio.h>
#include <string.h>

int my_strlen(const char *s)
{
    int len = 0;

    while (s[len] != '\0')
    {
        len++;
    }
    return len;
}

int main(void)
{
    char word[20] = "Hello";

    printf("my_strlen: %d\n", my_strlen(word));
    printf("strlen  : %d\n", (int)strlen(word));
    printf("my_strlen: %d\n", my_strlen("Dragon Quest"));
    printf("my_strlen: %d\n", my_strlen(""));
    return 0;
}
```

**출력**

```text
my_strlen: 5
strlen  : 5
my_strlen: 12
my_strlen: 0
```

**코드 해석**

- `len`은 인덱스이면서 지나온 글자 수입니다. `s[len]`이 `'\0'`이 되는 순간의 `len`이 길이입니다.
- 빈 문자열은 `s[0]`이 바로 `'\0'`이라 반복을 한 번도 돌지 않고 0을 돌려줍니다.
- 진짜 `strlen`은 `size_t`를 돌려주지만, 하는 일은 이 함수와 같습니다.

### 20-12 복사: `strcpy`

**`strcpy(dest, src)`**는 `src` 문자열을 `'\0'`까지 `dest` 배열에 복사합니다. 배열에 문자열을 "대입"하고 싶을 때 씁니다.

`strcpy`, `strcat`, `strncpy`는 `scanf`처럼 받는 배열의 크기를 모른 채 쓰기 때문에, Visual Studio에서 그대로 빌드하면 오류가 납니다.

```text
오류 C4996 'strcpy': This function or variable may be unsafe. Consider using strcpy_s instead. To disable deprecation, use _CRT_SECURE_NO_WARNINGS. See online help for details.
```

해결 방법은 Chapter 06과 같습니다. 파일 맨 첫 줄, `#include`보다 위에 `#define _CRT_SECURE_NO_WARNINGS`를 적거나, 프로젝트 속성의 전처리기 정의에 `_CRT_SECURE_NO_WARNINGS`를 추가합니다. 아래 예제들은 첫 줄에 적는 방법을 씁니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char job[10];

    strcpy(job, "Archer");
    printf("%s\n", job);
    strcpy(job, "Mage");
    printf("%s\n", job);
    return 0;
}
```

**출력**

```text
Archer
Mage
```

**코드 해석**

```text
인덱스                    [0] [1] [2] [3] [4]  [5]  [6]  [7] [8] [9]
strcpy(job, "Archer") 뒤  'A' 'r' 'c' 'h' 'e'  'r'  '\0'  ?   ?   ?
strcpy(job, "Mage") 뒤    'M' 'a' 'g' 'e' '\0' 'r'  '\0'  ?   ?   ?
```

- 첫 번째 `strcpy`는 `Archer` 6글자와 `'\0'`, 모두 7칸을 씁니다. `job`을 초기화하지 않았지만 복사로 문자열이 만들어집니다.
- 두 번째 `strcpy`는 `Mage`와 `'\0'`, 5칸만 덮어씁니다. 5번 칸의 `'r'`은 남아 있지만, 4번 칸의 `'\0'`에서 문자열이 끝나므로 `Mage`만 출력됩니다.
- `?` 칸은 초기화하지 않은 쓰레기값이며, `'\0'` 뒤에 있어 출력에 나오지 않습니다.

**받는 배열의 크기.** `dest`에는 `strlen(src) + 1`칸 이상이 있어야 합니다. `char small[4];`에 `strcpy(small, "Archer");`를 하면 7칸을 써서 배열 밖 3칸을 덮어씁니다. 컴파일은 되지만 Chapter 09의 범위 밖 쓰기와 같아서, Visual Studio 디버그 빌드에서는 프로그램이 끝날 때 `Run-Time Check Failure #2 - Stack around the variable 'small' was corrupted.` 창이 뜹니다. 길이를 알 수 없는 문자열을 복사할 때는 20-15의 `strncpy`를 씁니다.

#### 직접 만들기: `my_strcpy`

`src`의 글자를 같은 인덱스의 `dest` 칸에 하나씩 옮기고, 마지막에 `'\0'`을 넣습니다. `dest`는 바뀌므로 `char *`, `src`는 읽기만 하므로 `const char *`입니다.

```c
#include <stdio.h>

void my_strcpy(char *dest, const char *src)
{
    int i = 0;

    while (src[i] != '\0')
    {
        dest[i] = src[i];
        i++;
    }
    dest[i] = '\0';
}

int main(void)
{
    char name[20] = "Kim";
    char copy[10] = "XXXXXXXXX";

    my_strcpy(copy, name);
    copy[0] = 'J';
    printf("name: %s\n", name);
    printf("copy: %s\n", copy);
    return 0;
}
```

**출력**

```text
name: Kim
copy: Jim
```

**코드 해석**

| `i` | `src[i]` | 동작 | `copy` |
|---|---|---|---|
| 시작 | | | `XXXXXXXXX` |
| 0 | `'K'` | `dest[0] = 'K'` | `KXXXXXXXX` |
| 1 | `'i'` | `dest[1] = 'i'` | `KiXXXXXXX` |
| 2 | `'m'` | `dest[2] = 'm'` | `KimXXXXXX` |
| 3 | `'\0'` | 반복 끝, `dest[3] = '\0'` | `Kim` |

- `copy`를 `X`로 채워 두면 `'\0'`을 넣는 마지막 줄의 역할이 잘 보입니다. 3번 칸에 `'\0'`이 들어가야 `X`들이 문자열에서 빠집니다.
- 복사한 뒤 `copy[0]`을 바꿔도 `name`은 그대로입니다. 두 배열은 메모리의 다른 칸들입니다.

마지막 줄 `dest[i] = '\0';`을 빠뜨리면 어떻게 되는지 확인합니다.

```c
#include <stdio.h>

void bad_strcpy(char *dest, const char *src)
{
    int i = 0;

    while (src[i] != '\0')
    {
        dest[i] = src[i];
        i++;
    }
}

int main(void)
{
    char copy[10] = "XXXXXXXXX";

    bad_strcpy(copy, "Kim");
    printf("copy: %s\n", copy);
    return 0;
}
```

**출력**

```text
copy: KimXXXXXX
```

**코드 해석**

- 앞 세 칸만 `Kim`으로 바뀌고 3번 칸에는 원래의 `'X'`가 남습니다. `%s`는 9번 칸의 `'\0'`까지 출력하므로 `X` 여섯 개가 붙어 나옵니다.
- 배열이 쓰레기값으로 차 있었다면 알 수 없는 글자가 붙거나 배열 밖까지 출력됩니다. 문자열을 만드는 코드는 마지막에 반드시 `'\0'`을 넣습니다.

### 20-13 이어 붙이기: `strcat`

**`strcat(dest, src)`**는 `dest` 문자열의 끝, 곧 `'\0'`이 있는 칸부터 `src`를 복사해서 이어 붙입니다. 붙인 뒤에는 끝에 `'\0'`을 새로 넣습니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char msg[30] = "Hello";

    strcat(msg, ", ");
    strcat(msg, "World");
    printf("%s\n", msg);
    printf("%zu\n", strlen(msg));
    return 0;
}
```

**출력**

```text
Hello, World
12
```

**코드 해석**

```text
인덱스                [0] [1] [2] [3] [4] [5]  [6]  [7]  [8]  [9]  [10] [11] [12]
처음                  'H' 'e' 'l' 'l' 'o' '\0'
strcat(msg, ", ") 뒤  'H' 'e' 'l' 'l' 'o' ','  ' '  '\0'
strcat(msg, "World")  'H' 'e' 'l' 'l' 'o' ','  ' '  'W'  'o'  'r'  'l'  'd'  '\0'
```

- 첫 번째 `strcat`은 5번 칸의 `'\0'`을 찾아 그 자리부터 `,`와 공백을 쓰고 7번 칸에 `'\0'`을 넣습니다.
- 두 번째 `strcat`은 7번 칸의 `'\0'` 자리부터 `World`를 씁니다.
- 길이는 `5 + 2 + 5 = 12`입니다. `msg`는 30칸이라 `'\0'`까지 13칸이 넉넉히 들어갑니다. `dest`에는 `strlen(dest) + strlen(src) + 1`칸 이상이 있어야 합니다.

#### `strcpy`로 시작하고 `strcat`으로 붙이기

여러 조각으로 문자열을 만들 때는 첫 조각을 `strcpy`로 넣고 나머지를 `strcat`으로 붙입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char name[20] = "Kim";
    char title[40];

    strcpy(title, "[Hero] ");
    strcat(title, name);
    strcat(title, "!");
    printf("%s\n", title);
    return 0;
}
```

**출력**

```text
[Hero] Kim!
```

**코드 해석**

- `title`은 초기화하지 않았으므로 어디에 `'\0'`이 있는지 알 수 없습니다. 여기에 바로 `strcat`을 하면 쓰레기값 중 처음 나오는 0의 자리부터 붙이게 되어 앞에 알 수 없는 글자가 붙거나 배열 밖에 씁니다.
- 그래서 첫 조각은 `strcpy`로 넣습니다. `strcpy`는 `title`의 원래 내용과 관계없이 0번 칸부터 씁니다.
- 처음부터 `strcat`만 쓰고 싶다면 `char title[40] = "";`처럼 빈 문자열로 초기화해 0번 칸에 `'\0'`을 둡니다.

#### 직접 만들기: `my_strcat`

먼저 `dest`의 `'\0'` 위치를 찾고, 그 자리부터 `src`를 복사합니다. `i`는 `dest`에 쓸 위치, `j`는 `src`에서 읽을 위치입니다.

```c
#include <stdio.h>

void my_strcat(char *dest, const char *src)
{
    int i = 0;
    int j = 0;

    while (dest[i] != '\0')
    {
        i++;
    }
    while (src[j] != '\0')
    {
        dest[i] = src[j];
        i++;
        j++;
    }
    dest[i] = '\0';
}

int main(void)
{
    char spell[30] = "Fire";

    my_strcat(spell, "ball");
    printf("%s\n", spell);
    return 0;
}
```

**출력**

```text
Fireball
```

**코드 해석**

| 단계 | `i` | `j` | 동작 |
|---|---|---|---|
| 첫 반복 끝 | 4 | 0 | `dest[4]`가 `'\0'`, 여기부터 씀 |
| 둘째 반복 | 4 | 0 | `dest[4] = 'b'` |
| | 5 | 1 | `dest[5] = 'a'` |
| | 6 | 2 | `dest[6] = 'l'` |
| | 7 | 3 | `dest[7] = 'l'` |
| 끝 | 8 | 4 | `src[4]`가 `'\0'`, `dest[8] = '\0'` |

- 첫 번째 `while`은 `my_strlen`과 같은 일을 합니다. 끝난 뒤 `i`는 `dest`의 길이 4입니다.
- 두 번째 `while`은 `my_strcpy`와 같지만, 0번 칸이 아니라 `dest`의 끝에서부터 씁니다.

### 20-14 비교: `strcmp`

**`strcmp(a, b)`**는 두 문자열의 내용을 비교합니다. 내용이 같으면 0을 돌려주고, 다르면 사전 순서로 `a`가 앞이면 음수, 뒤면 양수를 돌려줍니다.

비교는 0번 칸부터 한 글자씩 아스키 코드로 합니다. 처음으로 다른 글자가 나온 곳에서 코드가 작은 쪽이 앞입니다. 한쪽 문자열이 먼저 끝나면 그 자리의 `'\0'`(코드 0)이 어떤 글자보다 작으므로, 짧은 쪽이 앞입니다.

```c
#include <stdio.h>
#include <string.h>

int main(void)
{
    printf("%d\n", strcmp("apple", "apple"));
    printf("%d\n", strcmp("apple", "banana"));
    printf("%d\n", strcmp("banana", "apple"));
    printf("%d\n", strcmp("app", "apple"));
    printf("%d\n", strcmp("Apple", "apple"));
    return 0;
}
```

**출력 (Visual Studio)**

```text
0
-1
1
-1
-1
```

**코드 해석**

| 비교 | 처음 다른 칸 | 코드 비교 | 결과 |
|---|---|---|---|
| `"apple"`, `"apple"` | 없음 | 모든 칸이 같음 | 0 |
| `"apple"`, `"banana"` | 0번 | `'a'`(97) < `'b'`(98) | 음수, `apple`이 앞 |
| `"banana"`, `"apple"` | 0번 | `'b'`(98) > `'a'`(97) | 양수, `banana`가 뒤 |
| `"app"`, `"apple"` | 3번 | `'\0'`(0) < `'l'`(108) | 음수, 짧은 `app`이 앞 |
| `"Apple"`, `"apple"` | 0번 | `'A'`(65) < `'a'`(97) | 음수, 대문자가 앞 |

- Visual Studio의 `strcmp`는 음수일 때 -1, 양수일 때 1을 돌려줍니다. C 표준은 "음수, 0, 양수"라는 부호만 정해 두었으므로, 다른 컴파일러에서는 -32 같은 다른 값이 나올 수 있습니다. 그래서 결과는 `== -1`이 아니라 `< 0`, `> 0`, `== 0`으로 검사합니다.
- 아스키 코드에서 대문자(65부터 90)가 소문자(97부터 122)보다 작으므로 `Apple`은 `apple`보다 앞입니다. `strcmp`는 대소문자를 다른 글자로 봅니다.

#### 같은지 검사하기

`strcmp`를 가장 많이 쓰는 곳은 입력이 정해진 단어와 같은지 검사하는 조건입니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char cmd[20];

    scanf("%19s", cmd);
    if (strcmp(cmd, "attack") == 0)
    {
        printf("공격합니다!\n");
    }
    else if (strcmp(cmd, "run") == 0)
    {
        printf("도망칩니다!\n");
    }
    else
    {
        printf("알 수 없는 명령: %s\n", cmd);
    }
    return 0;
}
```

**입력 1**

```text
attack
```

**출력 1**

```text
공격합니다!
```

**입력 2**

```text
jump
```

**출력 2**

```text
알 수 없는 명령: jump
```

**코드 해석**

- 입력 1: `cmd`가 `"attack"`과 같아 `strcmp`가 0이므로 첫 번째 조건이 참입니다.
- 입력 2: `"attack"`, `"run"` 어느 것과도 같지 않아 `else`로 갑니다.
- `if (strcmp(cmd, "attack"))`처럼 `== 0`을 빼면 뜻이 거꾸로 됩니다. 같을 때 0(거짓)이 되고 다를 때 0이 아닌 값(참)이 되기 때문입니다. 같은지 검사할 때는 항상 `== 0`을 적습니다.

#### 직접 만들기: `my_strcmp`

두 문자열의 글자가 같은 동안 다음 칸으로 넘어가다가, 다른 글자나 `a`의 끝을 만나면 그 칸의 코드 차이를 돌려줍니다.

```c
#include <stdio.h>

int my_strcmp(const char *a, const char *b)
{
    int i = 0;

    while (a[i] != '\0' && a[i] == b[i])
    {
        i++;
    }
    return a[i] - b[i];
}

int main(void)
{
    printf("%d\n", my_strcmp("apple", "apple"));
    printf("%d\n", my_strcmp("apple", "banana"));
    printf("%d\n", my_strcmp("banana", "apple"));
    printf("%d\n", my_strcmp("app", "apple"));
    printf("%d\n", my_strcmp("Apple", "apple"));
    return 0;
}
```

**출력**

```text
0
-1
1
-108
-32
```

**코드 해석**

| 비교 | 멈춘 칸 `i` | `a[i] - b[i]` |
|---|---|---|
| `"apple"`, `"apple"` | 5 (`a[5]`가 `'\0'`) | `0 - 0 = 0` |
| `"apple"`, `"banana"` | 0 | `97 - 98 = -1` |
| `"banana"`, `"apple"` | 0 | `98 - 97 = 1` |
| `"app"`, `"apple"` | 3 (`a[3]`이 `'\0'`) | `0 - 108 = -108` |
| `"Apple"`, `"apple"` | 0 | `65 - 97 = -32` |

- 값은 Visual Studio의 `strcmp`와 다르지만 부호(음수, 0, 양수)는 모두 같습니다. 그래서 `my_strcmp(...) < 0`, `== 0`, `> 0`으로 검사하면 `strcmp`와 똑같이 쓸 수 있습니다.
- 반복 조건에 `b[i] != '\0'`이 없어도 됩니다. `a[i] == b[i]`이고 `a[i]`가 `'\0'`이 아니면 `b[i]`도 `'\0'`이 아니기 때문입니다.

### 20-15 길이를 제한한 복사: `strncpy`

**`strncpy(dest, src, n)`**은 `src`에서 **최대 `n`글자**만 `dest`에 복사합니다. 받는 배열보다 긴 문자열이 들어와도 `n`으로 쓰는 칸 수를 제한할 수 있습니다. 다만 `'\0'`을 다루는 규칙이 `strcpy`와 다르므로 두 경우를 나눠서 봅니다.

| 경우 | 동작 |
|---|---|
| `src`가 `n`글자보다 짧음 | `src`를 복사하고, `n`칸이 찰 때까지 남은 칸을 `'\0'`으로 채움 |
| `src`가 `n`글자 이상 | 앞 `n`글자만 복사하고 **`'\0'`을 붙이지 않음** |

#### `src`가 짧은 경우

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char d[10] = "XXXXXXXXX";
    int i;

    strncpy(d, "Hi", 5);
    printf("%s\n", d);
    for (i = 0; i < 10; i++)
    {
        printf("%d ", d[i]);
    }
    printf("\n");
    return 0;
}
```

**출력**

```text
Hi
72 105 0 0 0 88 88 88 88 0 
```

**코드 해석**

```text
인덱스   [0]  [1]  [2]   [3]   [4]   [5] [6] [7] [8] [9]
d        'H'  'i'  '\0'  '\0'  '\0'  'X' 'X' 'X' 'X' '\0'
         └──────── n = 5칸 ────────┘
```

- `Hi` 두 글자를 복사한 뒤, 5칸이 찰 때까지 2, 3, 4번 칸을 `'\0'`(0)으로 채웠습니다. 5번 칸부터는 건드리지 않아 `'X'`(88)가 남아 있습니다.
- 2번 칸에 `'\0'`이 있으므로 `%s`는 `Hi`만 출력합니다.

#### `src`가 긴 경우

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char d[10] = "XXXXXXXXX";

    strncpy(d, "Archer", 3);
    printf("%s\n", d);
    return 0;
}
```

**출력**

```text
ArcXXXXXX
```

**코드 해석**

```text
인덱스   [0]  [1]  [2]  [3] [4] [5] [6] [7] [8] [9]
d        'A'  'r'  'c'  'X' 'X' 'X' 'X' 'X' 'X' '\0'
```

- `Archer`의 앞 3글자 `Arc`만 복사하고 `'\0'`을 붙이지 않았습니다. 그래서 `%s`가 3번 칸의 `'X'`부터 9번 칸의 `'\0'`까지 이어서 출력합니다.
- `d`가 쓰레기값으로 차 있었다면 알 수 없는 글자가 붙어 나오거나 배열 밖까지 출력됩니다. `strncpy`만으로는 문자열이 완성되지 않을 수 있습니다.

#### 안전하게 복사하는 모양

받는 배열의 크기가 `sizeof(dest)`일 때, `n`을 `sizeof(dest) - 1`로 주고 마지막 칸에 `'\0'`을 직접 넣습니다. 원본이 아무리 길어도 배열 밖에 쓰지 않고, 언제나 `'\0'`으로 끝나는 문자열이 됩니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char name[5];
    const char *input = "Archer";

    strncpy(name, input, sizeof(name) - 1);
    name[sizeof(name) - 1] = '\0';
    printf("%s\n", name);

    strncpy(name, "Bo", sizeof(name) - 1);
    name[sizeof(name) - 1] = '\0';
    printf("%s\n", name);
    return 0;
}
```

**출력**

```text
Arch
Bo
```

**코드 해석**

- `name`은 5칸이므로 `n`은 4입니다. `Archer`에서 `Arch` 4글자만 0번부터 3번 칸에 복사하고, 4번 칸에 직접 `'\0'`을 넣었습니다. `strcpy`였다면 7칸을 써서 배열 밖을 덮어썼을 것입니다.
- `Bo`처럼 짧은 원본은 `strncpy`가 2, 3번 칸을 `'\0'`으로 채우므로 `Bo`가 됩니다. 4번 칸의 `'\0'`은 한 번 더 넣는 것이라 결과에 영향이 없습니다.
- 길이를 알 수 없는 입력을 정해진 크기의 배열에 옮길 때는 이 두 줄을 한 묶음으로 씁니다.

#### 직접 만들기: `my_strncpy`

`n`칸까지, `src`가 끝나기 전까지 복사하고, 남은 칸이 있으면 `'\0'`으로 채웁니다.

```c
#include <stdio.h>

void my_strncpy(char *dest, const char *src, int n)
{
    int i = 0;

    while (i < n && src[i] != '\0')
    {
        dest[i] = src[i];
        i++;
    }
    while (i < n)
    {
        dest[i] = '\0';
        i++;
    }
}

int main(void)
{
    char d1[10] = "XXXXXXXXX";
    char d2[10] = "XXXXXXXXX";

    my_strncpy(d1, "Hi", 5);
    my_strncpy(d2, "Archer", 3);
    printf("%s\n", d1);
    printf("%s\n", d2);
    return 0;
}
```

**출력**

```text
Hi
ArcXXXXXX
```

**코드 해석**

- `d1`: 첫 번째 `while`이 `H`, `i`를 복사하고 `src[2]`가 `'\0'`이라 멈춥니다(`i`는 2). 두 번째 `while`이 2, 3, 4번 칸을 `'\0'`으로 채웁니다.
- `d2`: 첫 번째 `while`이 `i < 3` 때문에 `A`, `r`, `c`까지만 복사하고 멈춥니다(`i`는 3). 두 번째 `while`은 `3 < 3`이 거짓이라 한 번도 돌지 않으므로 `'\0'`이 들어가지 않습니다. `strncpy`와 같은 결과입니다.

### 20-16 함께 쓰기: 플레이어 이름 등록

`fgets`, `puts`, `strlen`, `strcpy`, `strcat`, `strcmp`를 함께 써서 이름을 입력받아 환영 문구를 만드는 프로그램입니다. 빈 줄을 입력하면 기본 이름 `Nameless`를 쓰고, 이름이 `admin`이면 관리자 문구를 추가로 출력합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

void remove_newline(char *s)
{
    int len = (int)strlen(s);

    if (len > 0 && s[len - 1] == '\n')
    {
        s[len - 1] = '\0';
    }
}

int main(void)
{
    char name[20];
    char message[50];

    printf("이름: ");
    fgets(name, sizeof(name), stdin);
    remove_newline(name);

    if (strlen(name) == 0)
    {
        strcpy(name, "Nameless");
    }

    strcpy(message, "Welcome, ");
    strcat(message, name);
    strcat(message, "!");
    puts(message);

    if (strcmp(name, "admin") == 0)
    {
        puts("관리자 모드입니다.");
    }
    printf("이름 길이: %d\n", (int)strlen(name));
    return 0;
}
```

**실행 화면 1** (`Kim Minsu` 입력)

```text
이름: Kim Minsu
Welcome, Kim Minsu!
이름 길이: 9
```

**실행 화면 2** (아무것도 치지 않고 Enter)

```text
이름: 
Welcome, Nameless!
이름 길이: 8
```

**실행 화면 3** (`admin` 입력)

```text
이름: admin
Welcome, admin!
관리자 모드입니다.
이름 길이: 5
```

**코드 해석**

| 단계 | 쓰는 함수 | 하는 일 |
|---|---|---|
| 입력 | `fgets` | 공백이 들어간 이름도 한 줄로 받음 |
| 정리 | `strlen` | 줄 끝 `'\n'`을 지움 |
| 빈 이름 처리 | `strlen`, `strcpy` | 길이가 0이면 `Nameless`를 넣음 |
| 문구 만들기 | `strcpy`, `strcat` | `Welcome, ` + 이름 + `!` |
| 출력 | `puts` | 문구를 출력하고 줄바꿈 |
| 비교 | `strcmp` | 이름이 `admin`인지 검사 |

- 실행 화면 2: Enter만 누르면 `name`은 `"\n"`이고, `'\n'`을 지우면 빈 문자열이 되어 길이가 0입니다.
- `message`의 크기: `Welcome, ` 9글자 + 이름 최대 19글자(`name`이 20칸이라 `fgets`가 19글자까지 읽으므로) + `!` 1글자 + `'\0'` 1칸 = 30칸이므로 50칸이면 충분합니다.

## 연습문제

`scanf`, `strcpy`, `strcat`, `strncpy`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다.

### 쉬움

#### 1. `putchar`로 출력

`printf`를 쓰지 않고 `putchar`만으로 `OK!`를 출력하고 줄을 바꾸세요.

**입력 예**: 없음

**출력 예**

```text
OK!
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    putchar('O');
    putchar('K');
    putchar('!');
    putchar('\n');
    return 0;
}
```

</details>

#### 2. 세로로 출력

`char word[] = "Sword";`의 글자를 `putchar`와 반복문으로 한 줄에 한 글자씩 출력하세요.

**입력 예**: 없음

**출력 예**

```text
S
w
o
r
d
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char word[] = "Sword";
    int i;

    for (i = 0; word[i] != '\0'; i++)
    {
        putchar(word[i]);
        putchar('\n');
    }
    return 0;
}
```

</details>

#### 3. 글자와 코드

`getchar`로 글자 하나를 입력받아 그 글자와 아스키 코드를 공백으로 구분해 출력하세요.

**입력 예**

```text
B
```

**출력 예**

```text
B 66
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int ch;

    ch = getchar();
    printf("%c %d\n", ch, ch);
    return 0;
}
```

</details>

#### 4. 대문자로 바꿔 출력

`getchar`로 글자 하나를 입력받아, 소문자이면 대문자로 바꿔 `putchar`로 출력하세요. 소문자가 아니면 그대로 출력합니다.

**입력 예 1**

```text
g
```

**출력 예 1**

```text
G
```

**입력 예 2**

```text
7
```

**출력 예 2**

```text
7
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int ch;

    ch = getchar();
    if (ch >= 'a' && ch <= 'z')
    {
        ch = ch - 'a' + 'A';
    }
    putchar(ch);
    putchar('\n');
    return 0;
}
```

</details>

#### 5. 한 줄 그대로 출력

`fgets`로 공백이 들어간 한 줄을 입력받아 그대로 출력하세요. 배열은 100칸으로 만드세요.

**입력 예**

```text
I love C
```

**출력 예**

```text
I love C
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char line[100];

    fgets(line, sizeof(line), stdin);
    printf("%s", line);
    return 0;
}
```

`line`에 Enter의 `'\n'`이 함께 저장되어 있으므로 형식 문자열에 `\n`을 붙이지 않아도 줄이 바뀝니다.

</details>

#### 6. 메뉴 출력

`puts`만으로 아래 세 줄을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
=== MENU ===
1. Start
2. Quit
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    puts("=== MENU ===");
    puts("1. Start");
    puts("2. Quit");
    return 0;
}
```

</details>

#### 7. 대괄호로 감싸기

`fgets`로 한 줄을 입력받아 줄 끝의 `'\n'`을 지운 뒤 `[`와 `]`로 감싸 출력하세요.

**입력 예**

```text
Kim Minsu
```

**출력 예**

```text
[Kim Minsu]
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void remove_newline(char *s)
{
    int i = 0;

    while (s[i] != '\0')
    {
        if (s[i] == '\n')
        {
            s[i] = '\0';
            break;
        }
        i++;
    }
}

int main(void)
{
    char line[100];

    fgets(line, sizeof(line), stdin);
    remove_newline(line);
    printf("[%s]\n", line);
    return 0;
}
```

</details>

#### 8. 단어의 길이

띄어쓰기 없는 영어 단어 하나를 `scanf`로 입력받아 `strlen`으로 길이를 출력하세요.

**입력 예**

```text
dragon
```

**출력 예**

```text
6
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char word[100];

    scanf("%99s", word);
    printf("%zu\n", strlen(word));
    return 0;
}
```

</details>

#### 9. 문장의 길이

공백이 들어간 문장 한 줄을 입력받아 공백을 포함한 글자 수를 출력하세요. 줄 끝의 `'\n'`은 세지 않습니다.

**입력 예**

```text
I am a hero
```

**출력 예**

```text
11
```

<details><summary>정답</summary>

```c
#include <stdio.h>
#include <string.h>

int main(void)
{
    char line[100];
    int len;

    fgets(line, sizeof(line), stdin);
    len = (int)strlen(line);
    if (len > 0 && line[len - 1] == '\n')
    {
        line[len - 1] = '\0';
        len--;
    }
    printf("%d\n", len);
    return 0;
}
```

</details>

#### 10. 직업 정하기

`char job[20];`을 선언하고 `strcpy`로 `Warrior`를 넣은 뒤 출력하세요.

**입력 예**: 없음

**출력 예**

```text
직업: Warrior
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char job[20];

    strcpy(job, "Warrior");
    printf("직업: %s\n", job);
    return 0;
}
```

</details>

#### 11. 마법 이름 만들기

`char spell[30];`에 `strcpy`로 `Fire`를 넣고 `strcat`으로 `ball`을 붙여 출력하세요.

**입력 예**: 없음

**출력 예**

```text
Fireball
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char spell[30];

    strcpy(spell, "Fire");
    strcat(spell, "ball");
    printf("%s\n", spell);
    return 0;
}
```

</details>

#### 12. 같은 단어인가

띄어쓰기 없는 단어 두 개를 입력받아 내용이 같으면 `같음`, 다르면 `다름`을 출력하세요. 대문자와 소문자는 다른 글자로 봅니다.

**입력 예 1**

```text
apple apple
```

**출력 예 1**

```text
같음
```

**입력 예 2**

```text
apple Apple
```

**출력 예 2**

```text
다름
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char a[50];
    char b[50];

    scanf("%49s %49s", a, b);
    if (strcmp(a, b) == 0)
    {
        printf("같음\n");
    }
    else
    {
        printf("다름\n");
    }
    return 0;
}
```

</details>

#### 13. 사전에서 먼저 나오는 단어

소문자로 된 단어 두 개를 입력받아 사전 순서로 앞에 오는 단어를 출력하세요. 두 단어가 같으면 그 단어를 출력합니다.

**입력 예**

```text
banana apple
```

**출력 예**

```text
apple
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char a[50];
    char b[50];

    scanf("%49s %49s", a, b);
    if (strcmp(a, b) <= 0)
    {
        printf("%s\n", a);
    }
    else
    {
        printf("%s\n", b);
    }
    return 0;
}
```

</details>

#### 14. 앞 세 글자

세 글자 이상인 영어 단어를 입력받아 앞 세 글자만 `char head[4];`에 `strncpy`로 복사해 출력하세요.

**입력 예**

```text
Archer
```

**출력 예**

```text
Arc
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char word[100];
    char head[4];

    scanf("%99s", word);
    strncpy(head, word, 3);
    head[3] = '\0';
    printf("%s\n", head);
    return 0;
}
```

`strncpy`는 원본이 3글자 이상이면 `'\0'`을 붙이지 않으므로 `head[3]`에 직접 넣습니다.

</details>

#### 15. 암호 문

단어 하나를 입력받아 `open`이면 `문이 열렸습니다`, 아니면 `암호가 틀렸습니다`를 출력하세요.

**입력 예 1**

```text
open
```

**출력 예 1**

```text
문이 열렸습니다
```

**입력 예 2**

```text
close
```

**출력 예 2**

```text
암호가 틀렸습니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char word[50];

    scanf("%49s", word);
    if (strcmp(word, "open") == 0)
    {
        printf("문이 열렸습니다\n");
    }
    else
    {
        printf("암호가 틀렸습니다\n");
    }
    return 0;
}
```

</details>

### 보통

#### 16. 글자와 공백 세기

`getchar`로 Enter가 나올 때까지 한 줄을 읽으며, 전체 글자 수(공백 포함, 줄바꿈 제외)와 공백 수를 출력하세요. 배열은 쓰지 마세요.

**입력 예**

```text
Hello World C
```

**출력 예**

```text
글자 13개, 공백 2개
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int ch;
    int count = 0;
    int spaces = 0;

    while ((ch = getchar()) != '\n')
    {
        count++;
        if (ch == ' ')
        {
            spaces++;
        }
    }
    printf("글자 %d개, 공백 %d개\n", count, spaces);
    return 0;
}
```

`Hello`(5) + 공백 + `World`(5) + 공백 + `C`(1)로 13글자이고, 공백은 2개입니다.

</details>

#### 17. 단어 세기

단어 사이에 공백이 하나씩 있는 문장 한 줄을 `fgets`로 입력받아 단어 수를 출력하세요. 문장의 앞뒤에는 공백이 없고, 단어는 하나 이상입니다.

**입력 예**

```text
I like C language
```

**출력 예**

```text
단어 4개
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char line[200];
    int spaces = 0;
    int i;

    fgets(line, sizeof(line), stdin);
    for (i = 0; line[i] != '\0'; i++)
    {
        if (line[i] == ' ')
        {
            spaces++;
        }
    }
    printf("단어 %d개\n", spaces + 1);
    return 0;
}
```

단어 사이마다 공백이 하나이므로 단어 수는 공백 수보다 1 큽니다. 줄 끝의 `'\n'`은 공백이 아니라 세지 않으므로 지우지 않아도 됩니다.

</details>

#### 18. 레벨과 이름

첫 줄에 레벨(정수), 둘째 줄에 공백이 들어갈 수 있는 이름을 입력받아 `이름 (Lv.레벨)` 모양으로 출력하세요. 레벨은 `scanf`, 이름은 `fgets`로 받으세요.

**입력 예**

```text
7
Kim Minsu
```

**출력 예**

```text
Kim Minsu (Lv.7)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

void remove_newline(char *s)
{
    int len = (int)strlen(s);

    if (len > 0 && s[len - 1] == '\n')
    {
        s[len - 1] = '\0';
    }
}

int main(void)
{
    int level;
    char name[50];

    scanf("%d", &level);
    while (getchar() != '\n')
    {
    }
    fgets(name, sizeof(name), stdin);
    remove_newline(name);
    printf("%s (Lv.%d)\n", name, level);
    return 0;
}
```

`scanf`가 남긴 `'\n'`을 `getchar` 반복문으로 버리지 않으면 `fgets`가 그 `'\n'`만 읽어 이름이 빈 문자열이 됩니다.

</details>

#### 19. 직접 만든 `strlen`

`string.h`를 쓰지 않고 `int my_strlen(const char *s)`를 만드세요. `fgets`로 한 줄을 입력받아 `'\n'`을 지운 뒤, `my_strlen`으로 구한 길이를 출력하세요.

**입력 예**

```text
Hello World
```

**출력 예**

```text
11
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void remove_newline(char *s)
{
    int i = 0;

    while (s[i] != '\0')
    {
        if (s[i] == '\n')
        {
            s[i] = '\0';
            break;
        }
        i++;
    }
}

int my_strlen(const char *s)
{
    int len = 0;

    while (s[len] != '\0')
    {
        len++;
    }
    return len;
}

int main(void)
{
    char line[100];

    fgets(line, sizeof(line), stdin);
    remove_newline(line);
    printf("%d\n", my_strlen(line));
    return 0;
}
```

</details>

#### 20. 직접 만든 `strcpy`와 `strcat`

`string.h`를 쓰지 않고 `void my_strcpy(char *dest, const char *src)`와 `void my_strcat(char *dest, const char *src)`를 만드세요. `char buf[30];`에 `Ice`를 복사하고 `Storm`을 붙여 출력한 뒤, 다시 `Fire`를 복사해 출력하세요.

**입력 예**: 없음

**출력 예**

```text
IceStorm
Fire
```

<details><summary>정답</summary>

```c
#include <stdio.h>

void my_strcpy(char *dest, const char *src)
{
    int i = 0;

    while (src[i] != '\0')
    {
        dest[i] = src[i];
        i++;
    }
    dest[i] = '\0';
}

void my_strcat(char *dest, const char *src)
{
    int i = 0;
    int j = 0;

    while (dest[i] != '\0')
    {
        i++;
    }
    while (src[j] != '\0')
    {
        dest[i] = src[j];
        i++;
        j++;
    }
    dest[i] = '\0';
}

int main(void)
{
    char buf[30];

    my_strcpy(buf, "Ice");
    my_strcat(buf, "Storm");
    printf("%s\n", buf);
    my_strcpy(buf, "Fire");
    printf("%s\n", buf);
    return 0;
}
```

`my_strcpy(buf, "Fire")`는 0번 칸부터 덮어쓰고 4번 칸에 `'\0'`을 넣으므로, 뒤에 남은 `Storm`의 글자는 출력되지 않습니다.

</details>

#### 21. 세 단어 정렬

소문자로 된 단어 세 개를 입력받아 사전 순서로 정렬해 출력하세요. 두 문자열의 내용을 맞바꾸는 함수 `void swap_words(char *x, char *y)`를 `strcpy`로 만들어 쓰세요. 단어는 19글자 이하입니다.

**입력 예**

```text
cherry apple banana
```

**출력 예**

```text
apple banana cherry
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

void swap_words(char *x, char *y)
{
    char temp[20];

    strcpy(temp, x);
    strcpy(x, y);
    strcpy(y, temp);
}

int main(void)
{
    char a[20];
    char b[20];
    char c[20];

    scanf("%19s %19s %19s", a, b, c);

    if (strcmp(a, b) > 0)
    {
        swap_words(a, b);
    }
    if (strcmp(b, c) > 0)
    {
        swap_words(b, c);
    }
    if (strcmp(a, b) > 0)
    {
        swap_words(a, b);
    }
    printf("%s %s %s\n", a, b, c);
    return 0;
}
```

| 단계 | `a` | `b` | `c` |
|---|---|---|---|
| 입력 | cherry | apple | banana |
| `a`와 `b` 비교 후 | apple | cherry | banana |
| `b`와 `c` 비교 후 | apple | banana | cherry |
| `a`와 `b` 다시 비교 후 | apple | banana | cherry |

두 번째 비교로 가장 뒤에 오는 단어가 `c`에 자리 잡고, 세 번째 비교로 앞의 두 단어가 정리됩니다. Chapter 09의 `temp`로 값을 바꾸는 방법을 문자열에서는 `strcpy`로 합니다.

</details>

#### 22. 이름표 만들기

첫 줄에 이름, 둘째 줄에 성을 입력받아 `성 이름` 모양의 문자열을 만들어 출력하고, 다음 줄에 그 문자열의 글자 수(공백 포함)를 출력하세요. 각각 `fgets`로 받고, 결과 문자열은 `strcpy`와 `strcat`으로 만드세요.

**입력 예**

```text
Minsu
Kim
```

**출력 예**

```text
Kim Minsu
9글자
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

void remove_newline(char *s)
{
    int len = (int)strlen(s);

    if (len > 0 && s[len - 1] == '\n')
    {
        s[len - 1] = '\0';
    }
}

int main(void)
{
    char first[30];
    char last[30];
    char full[70];

    fgets(first, sizeof(first), stdin);
    fgets(last, sizeof(last), stdin);
    remove_newline(first);
    remove_newline(last);

    strcpy(full, last);
    strcat(full, " ");
    strcat(full, first);
    puts(full);
    printf("%d글자\n", (int)strlen(full));
    return 0;
}
```

`full`은 `last` 최대 29글자 + 공백 1 + `first` 최대 29글자 + `'\0'` 1칸 = 60칸이면 충분하므로 70칸으로 만들었습니다.

</details>

### 어려움

#### 23. 직접 만든 `strcmp`

`string.h`를 쓰지 않고 `int my_strcmp(const char *a, const char *b)`를 만드세요. 단어 두 개를 입력받아 `my_strcmp`의 결과가 음수이면 `a < b`, 0이면 `a = b`, 양수이면 `a > b` 모양으로 출력하세요(`a`, `b` 자리에 단어).

**입력 예 1**

```text
banana apple
```

**출력 예 1**

```text
banana > apple
```

**입력 예 2**

```text
app apple
```

**출력 예 2**

```text
app < apple
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int my_strcmp(const char *a, const char *b)
{
    int i = 0;

    while (a[i] != '\0' && a[i] == b[i])
    {
        i++;
    }
    return a[i] - b[i];
}

int main(void)
{
    char a[50];
    char b[50];
    int result;

    scanf("%49s %49s", a, b);
    result = my_strcmp(a, b);

    if (result < 0)
    {
        printf("%s < %s\n", a, b);
    }
    else if (result > 0)
    {
        printf("%s > %s\n", a, b);
    }
    else
    {
        printf("%s = %s\n", a, b);
    }
    return 0;
}
```

입력 2에서 `app`과 `apple`은 0번부터 2번 칸까지 같고, 3번 칸에서 `a[3]`이 `'\0'`이라 반복이 멈춥니다. `0 - 'l'`은 -108로 음수이므로 `app < apple`입니다.

</details>

#### 24. 가장 긴 단어

공백으로 단어를 구분한 문장 한 줄을 `fgets`로 입력받아, 가장 긴 단어와 그 길이를 출력하세요. 단어 사이의 공백은 여러 개일 수도 있습니다. 길이가 같은 단어가 여러 개면 먼저 나온 단어를 출력합니다.

**입력 예**

```text
I love programming in C
```

**출력 예**

```text
programming (11)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

int main(void)
{
    char line[200];
    char word[200];
    char best[200] = "";
    int bestLen = 0;
    int k = 0;
    int i;

    fgets(line, sizeof(line), stdin);

    for (i = 0; line[i] != '\0'; i++)
    {
        if (line[i] == ' ' || line[i] == '\n')
        {
            if (k > bestLen)
            {
                word[k] = '\0';
                strcpy(best, word);
                bestLen = k;
            }
            k = 0;
        }
        else
        {
            word[k] = line[i];
            k++;
        }
    }

    if (k > bestLen)
    {
        word[k] = '\0';
        strcpy(best, word);
        bestLen = k;
    }

    printf("%s (%d)\n", best, bestLen);
    return 0;
}
```

- 공백이 아닌 글자는 `word`의 `k`번 칸에 모으고, 공백이나 `'\n'`을 만나면 단어 하나가 끝난 것으로 봅니다. 그때 `k`가 그 단어의 길이입니다.
- 지금까지의 최고 길이보다 길면 `word` 끝에 `'\0'`을 넣어 문자열로 만든 뒤 `best`에 복사합니다. 공백이 연달아 나오면 `k`가 0이라 아무 일도 하지 않습니다.
- 줄이 배열보다 길어 `'\n'` 없이 끝났을 때를 위해, 반복이 끝난 뒤 남은 단어를 한 번 더 검사합니다.
- `>`로 비교하므로 길이가 같은 단어가 뒤에 나와도 바뀌지 않아 먼저 나온 단어가 남습니다.

| 끝난 단어 | `k` | `k > bestLen` | `best` (`bestLen`) |
|---|---|---|---|
| `I` | 1 | 1 > 0 참 | I (1) |
| `love` | 4 | 4 > 1 참 | love (4) |
| `programming` | 11 | 11 > 4 참 | programming (11) |
| `in` | 2 | 거짓 | programming (11) |
| `C` | 1 | 거짓 | programming (11) |

</details>

#### 25. 명령어 처리기

입력이 끝날 때까지 한 줄씩 명령을 읽어 처리하는 프로그램을 만드세요. 플레이어의 이름은 `Hero`, HP는 50으로 시작합니다.

| 명령 | 동작 | 출력 |
|---|---|---|
| `status` | 없음 | `이름: 이름, HP: HP` |
| `heal` | HP를 10 올림(최대 100) | `HP: HP` |
| `rename` | 다음 줄 전체를 새 이름으로 함. 이름 배열은 20칸이며 19글자를 넘으면 앞 19글자만 씀 | `이름 변경: 새 이름` |
| `quit` | 프로그램 종료 | `종료합니다` |
| 그 밖의 줄 | 없음 | `알 수 없는 명령: 입력한 줄` |

**입력 예**

```text
status
heal
rename
Kim Minsu
status
jump
quit
```

**출력 예**

```text
이름: Hero, HP: 50
HP: 60
이름 변경: Kim Minsu
이름: Kim Minsu, HP: 60
알 수 없는 명령: jump
종료합니다
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

void remove_newline(char *s)
{
    int len = (int)strlen(s);

    if (len > 0 && s[len - 1] == '\n')
    {
        s[len - 1] = '\0';
    }
}

int main(void)
{
    char line[100];
    char name[20] = "Hero";
    int hp = 50;

    while (fgets(line, sizeof(line), stdin) != NULL)
    {
        remove_newline(line);

        if (strcmp(line, "quit") == 0)
        {
            printf("종료합니다\n");
            break;
        }
        else if (strcmp(line, "status") == 0)
        {
            printf("이름: %s, HP: %d\n", name, hp);
        }
        else if (strcmp(line, "heal") == 0)
        {
            hp += 10;
            if (hp > 100)
            {
                hp = 100;
            }
            printf("HP: %d\n", hp);
        }
        else if (strcmp(line, "rename") == 0)
        {
            if (fgets(line, sizeof(line), stdin) != NULL)
            {
                remove_newline(line);
                strncpy(name, line, sizeof(name) - 1);
                name[sizeof(name) - 1] = '\0';
                printf("이름 변경: %s\n", name);
            }
        }
        else
        {
            printf("알 수 없는 명령: %s\n", line);
        }
    }
    return 0;
}
```

- 명령은 `'\n'`을 지운 뒤 `strcmp`로 비교합니다. 지우지 않으면 `line`이 `"quit\n"`이라 `"quit"`과 같지 않습니다.
- `rename`을 읽으면 같은 `line` 배열에 다음 줄을 한 번 더 읽고, 20-15의 안전한 `strncpy` 모양으로 `name`에 옮깁니다. `line`은 100칸이라 19글자보다 긴 이름이 들어올 수 있기 때문입니다.
- `quit`이 없어도 Ctrl+Z로 입력이 끝나면 `fgets`가 `NULL`을 돌려주어 반복이 끝납니다.

</details>

---

[<< 이전 문서](./19-function-void-pointer.md) / [다음 문서 >>](./21-struct-user-type-1.md)

[상위 문서로 돌아가기](./README.md)
