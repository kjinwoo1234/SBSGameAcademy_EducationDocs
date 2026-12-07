# Chapter 27 파일 분할과 헤더파일 디자인

## 학습 목표

- Visual Studio 프로젝트에 `.c` 파일과 `.h` 파일을 추가하고, 소스 파일 여러 개로 된 프로그램을 빌드할 수 있다.
- 각 `.c` 파일이 따로 컴파일되어 목적 파일이 되고, 링크 단계에서 하나의 실행 파일로 이어진다는 것을 그림으로 설명할 수 있다.
- 링크 오류 LNK2019와 LNK2005가 왜 나는지 설명하고 고칠 수 있다.
- 함수 원형, 구조체, 열거형, `#define` 상수 같은 선언을 헤더 파일에 모으고 `#include "..."`로 가져다 쓸 수 있다.
- include guard와 `#pragma once`로 같은 헤더가 두 번 포함되는 문제를 막을 수 있다.
- `extern`으로 다른 파일의 전역 변수를 쓰고, 파일 범위 `static`으로 함수와 전역 변수를 그 파일 안에 숨길 수 있다.
- 헤더 하나와 소스 하나를 짝으로 하는 모듈을 설계하고, 헤더 설계 습관에 맞게 정리할 수 있다.

## 본문

### 27-1 한 파일에 모든 코드를 넣으면

지금까지 만든 프로그램은 모두 `main.c` 파일 하나에 들어 있었습니다. 아래 프로그램도 계산 함수 두 개, 출력 함수 하나, `main`이 한 파일에 있습니다.

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int multiply(int a, int b)
{
    return a * b;
}

void print_line(int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("-");
    }
    printf("\n");
}

int main(void)
{
    print_line(12);
    printf("3 + 4 = %d\n", add(3, 4));
    printf("3 * 4 = %d\n", multiply(3, 4));
    print_line(12);
    return 0;
}
```

**실행 결과**

```text
------------
3 + 4 = 7
3 * 4 = 12
------------
```

함수가 세 개뿐이라 한 파일로도 충분합니다. 하지만 실제 게임은 플레이어, 몬스터, 아이템, 저장, 화면 출력을 맡는 함수가 수백 개이고 코드는 수만 줄입니다. 이것을 한 파일에 넣으면 다음 문제가 생깁니다.

| 문제 | 내용 |
|---|---|
| 찾기 어려움 | 몬스터 공격 함수를 고치려면 수만 줄을 뒤져야 합니다. |
| 함께 일하기 어려움 | 여러 사람이 같은 파일을 동시에 고치면 서로의 수정이 부딪힙니다. |
| 빌드가 느림 | 한 줄만 고쳐도 수만 줄 전체를 다시 컴파일합니다. |
| 다시 쓰기 어려움 | 계산 함수만 다른 프로그램에 가져가고 싶어도 필요한 부분만 떼어 내기 어렵습니다. |

그래서 C 프로그램은 하는 일에 따라 코드를 여러 파일로 나눕니다. 위 프로그램을 나누면 다음과 같습니다.

| 파일 | 담는 것 |
|---|---|
| `main.c` | `main` 함수. 프로그램 전체 흐름 |
| `calc.c` | 계산 함수 `add`, `multiply`의 정의 |
| `calc.h` | 계산 함수의 원형. 다른 파일이 계산 함수를 쓸 때 가져다 쓰는 목록 |

`.c`로 끝나는 파일은 **소스 파일**, `.h`로 끝나는 파일은 **헤더 파일**입니다. 헤더 파일은 Chapter 26에서 `#include <stdio.h>`의 `stdio.h`로 만났습니다. `stdio.h`에는 `printf`, `scanf` 같은 함수의 원형이 들어 있었습니다. 우리도 같은 방식으로 직접 헤더 파일을 만듭니다.

서로 관련된 함수들을 모은 소스 파일 하나와 헤더 파일 하나의 묶음을 **모듈**이라고 부릅니다. `calc.c`와 `calc.h`는 "계산 모듈"입니다.

### 27-2 Visual Studio에서 소스 파일 추가하기

Chapter 02에서 만든 것처럼 빈 프로젝트에 `main.c`가 들어 있는 상태에서 시작합니다. 여기에 `calc.c`를 추가합니다.

**1단계. 「소스 파일」에서 새 항목 추가 창 열기**

솔루션 탐색기에서 「소스 파일」을 마우스 오른쪽 버튼으로 클릭하고 「추가(D) → 새 항목(W)...」을 누릅니다. `main.c`를 만들 때와 같은 메뉴입니다. 키보드 `Ctrl + Shift + A`로도 같은 창이 열립니다.

**2단계. 이름을 `calc.c`로 정하기**

「새 항목 추가」 창에서 다음 순서로 진행합니다.

1. 가운데 목록에서 「C++ 파일(.cpp)」을 고릅니다.
2. 아래 「이름(N)」 칸의 `소스.cpp`를 지우고 `calc.c`라고 적습니다.
3. 「추가(A)」를 누릅니다.

확장자를 `.c`로 적어야 C로 컴파일된다는 점은 `main.c` 때와 같습니다.

**3단계. 추가된 파일 확인하기**

솔루션 탐색기의 「소스 파일」 아래에 `calc.c`와 `main.c`가 함께 보입니다. 코드 창 위쪽에는 파일 이름이 적힌 탭이 생겨서, 탭을 눌러 두 파일을 오갈 수 있습니다. 탭을 닫았다면 솔루션 탐색기에서 파일 이름을 더블클릭하면 다시 열립니다.

솔루션 탐색기의 「소스 파일」과 「헤더 파일」은 보기 좋게 나눈 분류일 뿐, 실제 폴더가 아닙니다. 파일은 모두 `main.c`와 같은 프로젝트 폴더에 저장됩니다. 솔루션 탐색기에서 파일을 오른쪽 클릭하고 「파일 탐색기에서 폴더 열기」를 누르면 그 폴더가 열리고, `main.c`와 `calc.c`가 나란히 있는 것을 볼 수 있습니다.

**두 파일에 코드 적기**

`calc.c`에는 계산 함수의 정의만 적습니다.

**calc.c**

```c
int add(int a, int b)
{
    return a + b;
}

int multiply(int a, int b)
{
    return a * b;
}
```

`main.c`에는 `main` 함수와, 쓸 함수의 원형을 적습니다.

**main.c**

```c
#include <stdio.h>

int add(int a, int b);
int multiply(int a, int b);

int main(void)
{
    printf("3 + 4 = %d\n", add(3, 4));
    printf("3 * 4 = %d\n", multiply(3, 4));
    return 0;
}
```

`Ctrl + F5`로 실행합니다.

**실행 결과**

```text
3 + 4 = 7
3 * 4 = 12
```

`main`은 다른 파일에 있는 `add`와 `multiply`를 문제없이 호출했습니다. 이 코드에서 볼 점은 세 가지입니다.

- `calc.c`에는 `#include <stdio.h>`가 없습니다. `calc.c`는 `printf`를 쓰지 않으므로 `stdio.h`가 필요 없습니다. `#include`는 그 파일에서 쓰는 것만 적습니다.
- `main.c`의 두 원형은 Chapter 10의 함수 원형과 같은 역할을 합니다. 컴파일러는 `main.c`를 읽을 때 `calc.c`의 내용을 전혀 보지 않습니다. 그래서 원형으로 "`add`는 정수 두 개를 받아 정수를 돌려주는 함수이고, 정의는 다른 곳에 있다"고 알려 줍니다.
- `Ctrl + F5`를 누르면 Visual Studio가 「소스 파일」에 들어 있는 `.c` 파일을 모두 빌드합니다. `calc.c`를 따로 실행하거나 지정할 필요가 없습니다.

원형을 빠뜨리면 Chapter 10에서 본 경고 C4013이 나옵니다. "`add`가 정의되지 않았으므로 `int`를 돌려주는 함수라고 짐작하겠다"는 뜻입니다. 이 프로그램은 반환형이 마침 `int`라서 실행은 되지만, 짐작에 기대는 코드이므로 원형을 꼭 적습니다.

**이미 있는 파일 넣기**

다른 프로젝트에서 만든 `calc.c`를 가져다 쓰고 싶을 때는 새로 만들지 않고 기존 파일을 넣습니다.

1. 파일 탐색기에서 `calc.c`를 이 프로젝트 폴더(`main.c`가 있는 폴더)에 복사합니다.
2. 솔루션 탐색기에서 「소스 파일」을 오른쪽 클릭하고 「추가(D) → 기존 항목(G)...」을 누릅니다.
3. 열린 창에서 `calc.c`를 고르고 「추가(A)」를 누릅니다.

폴더에 파일을 복사하기만 하고 2, 3단계를 하지 않으면 솔루션 탐색기에 보이지 않고 빌드에도 들어가지 않습니다. 프로젝트에 등록된 `.c` 파일만 빌드됩니다.

### 27-3 컴파일과 링크

Chapter 01에서 빌드는 컴파일과 링크 두 단계라고 했습니다. 파일이 여러 개가 되면 이 두 단계가 눈에 보입니다.

- **컴파일**은 `.c` 파일을 **하나씩 따로** 기계어로 번역합니다. 번역 결과는 `.obj`로 끝나는 **목적 파일**입니다. `main.c`는 `main.obj`가 되고 `calc.c`는 `calc.obj`가 됩니다. 컴파일러는 `main.c`를 번역하는 동안 `calc.c`를 보지 않습니다.
- **링크**는 목적 파일들과 `printf` 같은 미리 만들어진 기능을 이어 붙여 실행 파일 하나를 만듭니다. 이 일을 하는 프로그램을 **링커**라고 합니다.

```text
main.c ──컴파일──▶ main.obj ──┐
                              ├──링크──▶ Project1.exe
calc.c ──컴파일──▶ calc.obj ──┘
                              ▲
        printf 같은 표준 기능 ─┘
```

**출력 창에서 확인하기**

메뉴 「빌드(B) → 솔루션 다시 빌드(R)」를 누릅니다. 「다시 빌드」는 이미 만들어 둔 목적 파일을 버리고 모든 파일을 처음부터 빌드합니다. 아래쪽 「출력」 창이 보이지 않으면 메뉴 「보기(V) → 출력(O)」을 누릅니다. 출력 창에는 다음과 비슷한 줄이 보입니다. 파일 순서는 다를 수 있습니다.

```text
1>calc.c
1>main.c
1>Project1.vcxproj -> C:\...\x64\Debug\Project1.exe
```

파일 이름이 한 줄씩 나오는 것이 각 파일의 컴파일입니다. 마지막 줄의 `-> ...Project1.exe`가 링크가 끝나 실행 파일이 만들어졌다는 뜻입니다. 목적 파일 `main.obj`와 `calc.obj`는 프로젝트 폴더 안의 `x64\Debug` 폴더에 생깁니다.

**목적 파일에 들어 있는 것**

`main.c`를 컴파일할 때 컴파일러는 원형 덕분에 `add`를 올바르게 호출하는 기계어를 만들 수 있습니다. 하지만 `add`의 본문이 어디 있는지는 모릅니다. 그래서 `main.obj`에는 "여기서 `add`를 부른다. `add`는 다른 곳에서 찾아 달라"는 표시가 남습니다. 링커는 모든 목적 파일을 모아 이 표시를 실제 정의와 이어 줍니다.

| 목적 파일 | 가진 것(정의) | 다른 곳에서 찾아야 하는 것 |
|---|---|---|
| `main.obj` | `main` | `add`, `multiply`, `printf` |
| `calc.obj` | `add`, `multiply` | 없음 |

링커는 `main.obj`가 찾는 `add`와 `multiply`를 `calc.obj`에서, `printf`를 표준 기능에서 찾아 연결합니다. 찾아야 하는 이름이 모두 연결되어야 실행 파일이 만들어집니다.

**실험 1. 파일 하나만 컴파일하기**

`main.c` 탭을 연 상태에서 메뉴 「빌드(B) → 컴파일(M)」(`Ctrl + F7`)을 누릅니다. 지금 열려 있는 파일 하나만 컴파일하는 메뉴입니다. 출력 창에는 `1>main.c`만 나오고 `.exe` 줄은 나오지 않습니다. 링크는 하지 않았기 때문입니다. `main.c`는 `add`의 정의 없이 원형만으로 컴파일에 성공했습니다. 컴파일에 필요한 것은 선언뿐이라는 뜻입니다.

**실험 2. 정의가 없을 때: LNK2019**

`calc.c`를 빌드에서 빼 봅니다. 솔루션 탐색기에서 `calc.c`를 오른쪽 클릭하고 「프로젝트에서 제외(J)」를 누릅니다. 파일은 폴더에 그대로 남고 프로젝트 목록에서만 빠집니다. 이 상태에서 `Ctrl + F5`를 누르면 빌드 오류 창이 뜹니다. 「아니요」를 누르고 오류 목록을 보면 다음 오류가 있습니다.

```text
LNK2019  확인할 수 없는 외부 기호 add이(가) main 함수에서 참조되었습니다.
LNK2019  확인할 수 없는 외부 기호 multiply이(가) main 함수에서 참조되었습니다.
LNK1120  2개의 확인할 수 없는 외부 참조입니다.
```

**외부 기호**는 다른 목적 파일에서 찾아야 하는 이름입니다. 오류 코드가 `C`가 아니라 `LNK`로 시작하는 것은 링커가 낸 오류라는 뜻입니다. `main.c`의 컴파일은 성공했지만, 링커가 `add`와 `multiply`의 정의를 어느 목적 파일에서도 찾지 못했습니다.

```text
main.obj: "add를 찾아 주세요"  ──▶  링커: calc.obj가 없음 → add를 못 찾음 → LNK2019
```

원형만 적고 정의를 어디에도 만들지 않았을 때, 정의의 이름을 `ad`처럼 잘못 적었을 때도 같은 오류가 납니다. 확인이 끝나면 「소스 파일」을 오른쪽 클릭하고 「추가(D) → 기존 항목(G)...」으로 `calc.c`를 다시 넣습니다.

**실험 3. 정의가 두 개일 때: LNK2005**

이번에는 `main.c`에도 `add`의 정의를 하나 더 적어 봅니다.

**main.c**

```c
#include <stdio.h>

int add(int a, int b)
{
    return a + b;
}

int multiply(int a, int b);

int main(void)
{
    printf("3 + 4 = %d\n", add(3, 4));
    printf("3 * 4 = %d\n", multiply(3, 4));
    return 0;
}
```

`calc.c`는 그대로 두고 빌드하면 다음 오류가 납니다.

```text
LNK2005  add이(가) calc.obj에 이미 정의되어 있습니다.
LNK1169  여러 번 정의된 기호가 있습니다.
```

`main.c`와 `calc.c`는 각각 따로 컴파일되므로 컴파일은 둘 다 성공합니다. 그런데 링크할 때 `main.obj`도 `add`를 가지고 있고 `calc.obj`도 `add`를 가지고 있어서, 링커는 어느 쪽을 써야 할지 정할 수 없습니다. 오류 메시지의 목적 파일 이름은 빌드 순서에 따라 `main.obj`로 나올 수도 있습니다. 확인이 끝나면 `main.c`의 `add` 정의를 지우고 원형으로 되돌립니다.

C 프로그램 전체에서 함수 하나의 정의는 정확히 한 번 있어야 합니다.

| 정의의 개수 | 결과 |
|---|---|
| 0개 | LNK2019 확인할 수 없는 외부 기호 |
| 1개 | 정상 |
| 2개 이상 | LNK2005 이미 정의되어 있음 |

**두 종류의 오류 구분하기**

| 오류 코드 | 누가 냈나 | 무엇을 보고 냈나 | 예 |
|---|---|---|---|
| `C`로 시작 (C2065, C4013 등) | 컴파일러 | 파일 하나 안의 문법과 선언 | 선언하지 않은 이름, 세미콜론 빠짐 |
| `LNK`로 시작 (LNK2019, LNK2005 등) | 링커 | 파일들 사이의 이름 연결 | 정의가 없음, 정의가 두 개 |

`LNK` 오류가 나면 코드 한 줄을 보지 말고 "이 이름의 정의가 어느 파일에 몇 개 있는가"를 확인합니다.

**고친 파일만 다시 컴파일하기**

파일을 나누면 빌드가 빨라집니다. `calc.c`의 `multiply` 안에 빈 줄 하나를 넣고 저장한 뒤 `Ctrl + F5`를 누르면, 출력 창에는 `1>calc.c`만 나옵니다. Visual Studio는 바뀌지 않은 `main.c`를 다시 컴파일하지 않고 전에 만든 `main.obj`를 그대로 링크에 씁니다. 파일이 수백 개인 게임에서도 고친 파일만 다시 컴파일하면 되므로 빌드 시간이 크게 줄어듭니다.

### 27-4 헤더 파일 만들기

`calc.c`의 함수를 쓰는 파일이 `main.c` 하나뿐이면 원형을 `main.c`에 적어도 됩니다. 하지만 `battle.c`, `shop.c`, `ui.c`도 계산 함수를 쓴다면, 네 파일 모두에 같은 원형을 복사해 넣어야 합니다.

```text
main.c    int add(int a, int b);  int multiply(int a, int b);
battle.c  int add(int a, int b);  int multiply(int a, int b);
shop.c    int add(int a, int b);  int multiply(int a, int b);
ui.c      int add(int a, int b);  int multiply(int a, int b);
```

나중에 `multiply`를 `double`을 돌려주게 바꾸면 네 곳을 모두 고쳐야 합니다. 한 곳이라도 빠뜨리면 큰 문제가 됩니다. 각 파일은 따로 컴파일되므로 컴파일러는 원형이 실제 정의와 다르다는 것을 알 수 없습니다. 링커는 이름만 보고 연결합니다. 그래서 빌드는 성공하는데 실행하면 엉뚱한 값이 나옵니다.

해결 방법은 원형을 **한 파일에만** 적고, 필요한 파일이 그 파일을 가져다 쓰게 하는 것입니다. 그 한 파일이 헤더 파일 `calc.h`입니다.

**1단계. 「헤더 파일」에서 새 항목 추가 창 열기**

솔루션 탐색기에서 「헤더 파일」을 마우스 오른쪽 버튼으로 클릭하고 「추가(D) → 새 항목(W)...」을 누릅니다.

**2단계. 「헤더 파일(.h)」 고르기**

1. 가운데 목록에서 「헤더 파일(.h)」을 고릅니다.
2. 「이름(N)」 칸에 `calc.h`라고 적습니다.
3. 「추가(A)」를 누릅니다.

**3단계. 처음 들어 있는 줄 확인하기**

솔루션 탐색기의 「헤더 파일」 아래에 `calc.h`가 생기고 코드 창에 열립니다. 새 헤더 파일에는 Visual Studio가 미리 적어 둔 `#pragma once` 한 줄이 있습니다. 이 줄이 없으면 어떤 일이 생기는지 27-6에서 직접 확인하기 위해, 지금은 이 줄을 지우고 빈 파일에서 시작합니다.

**세 파일 작성하기**

`calc.h`에는 원형만 적습니다.

**calc.h**

```c
int add(int a, int b);
int multiply(int a, int b);
```

`calc.c`와 `main.c`는 원형 대신 `#include "calc.h"`를 적습니다.

**calc.c**

```c
#include "calc.h"

int add(int a, int b)
{
    return a + b;
}

int multiply(int a, int b)
{
    return a * b;
}
```

**main.c**

```c
#include <stdio.h>
#include "calc.h"

int main(void)
{
    printf("3 + 4 = %d\n", add(3, 4));
    printf("3 * 4 = %d\n", multiply(3, 4));
    return 0;
}
```

**실행 결과**

```text
3 + 4 = 7
3 * 4 = 12
```

결과는 원형을 직접 적었을 때와 같습니다. 이제 원형은 `calc.h` 한 곳에만 있습니다.

**`#include "calc.h"`가 하는 일**

Chapter 26에서 본 것처럼 `#include`는 전처리기가 그 줄을 지정한 파일의 내용으로 바꿔 넣는 명령입니다. 컴파일러가 실제로 읽는 `main.c`는 다음과 같습니다.

```text
(stdio.h의 내용: printf, scanf 등의 원형 수백 줄)
int add(int a, int b);            ┐ calc.h의 내용이
int multiply(int a, int b);       ┘ 이 자리에 복사됨

int main(void)
{
    printf("3 + 4 = %d\n", add(3, 4));
    ...
}
```

원형을 손으로 적었을 때와 똑같은 모습입니다. 헤더 파일은 "원형을 대신 복사해 주는 파일"인 셈입니다. 원형을 바꿀 일이 생기면 `calc.h` 한 곳만 고치면, 다음 빌드 때 이 헤더를 포함하는 모든 파일에 바뀐 내용이 들어갑니다.

헤더 파일은 그 자체로 컴파일되지 않습니다. 출력 창에 `calc.h` 줄이 나오지 않는 것도 그래서입니다. 헤더 파일은 `.c` 파일 안에 복사되어 그 `.c` 파일과 함께 컴파일됩니다.

**`"..."`와 `<...>`**

Chapter 26에서 본 두 가지 모양을 다시 정리하면 다음과 같습니다.

| 모양 | 찾는 곳 | 쓰는 때 |
|---|---|---|
| `#include "calc.h"` | 이 `#include`를 적은 파일이 있는 폴더를 먼저, 없으면 표준 헤더 폴더 | 직접 만든 헤더 |
| `#include <stdio.h>` | 표준 헤더 폴더만 | C가 제공하는 표준 헤더 |

`calc.h`를 `#include <calc.h>`로 적으면 표준 헤더 폴더에서만 찾으므로 다음 오류가 납니다. 이름을 `#include "cal.h"`처럼 잘못 적었을 때도 같은 오류가 납니다.

```text
C1083  포함 파일을 열 수 없습니다. 'calc.h': No such file or directory
```

**`calc.c`도 자기 헤더를 포함하는 이유**

`calc.c`는 `add`와 `multiply`를 직접 정의하므로 원형이 없어도 됩니다. 그래도 `#include "calc.h"`를 적는 이유는, 컴파일러가 헤더의 원형과 실제 정의가 같은지 검사하게 하기 위해서입니다. `calc.c`의 `multiply`를 실수로 `double`을 돌려주게 바꿔 봅니다.

**calc.c**

```c
#include "calc.h"

int add(int a, int b)
{
    return a + b;
}

double multiply(int a, int b)
{
    return a * b;
}
```

빌드하면 `calc.c`를 컴파일할 때 오류가 납니다.

```text
C2371  'multiply': 재정의. 기본 형식이 다릅니다.
```

컴파일러는 `calc.c`의 맨 위에 복사된 원형 `int multiply(int a, int b);`를 먼저 읽었는데, 아래에서 `double`을 돌려주는 `multiply`가 나왔으니 둘이 다르다고 알려 줍니다. `#include "calc.h"`가 없었다면 이 오류는 나지 않고, `main`은 `int`라고 믿고 결과를 받아 엉뚱한 값을 출력했을 것입니다. 자기 헤더를 포함하면 원형과 정의가 어긋나는 실수를 빌드할 때 바로 찾을 수 있습니다. 확인이 끝나면 `double`을 `int`로 되돌립니다.

### 27-5 헤더에 넣는 것과 넣지 않는 것

헤더 파일은 여러 `.c` 파일에 복사됩니다. 그래서 여러 번 복사되어도 문제가 없는 것만 넣어야 합니다. 이것을 가르는 기준이 선언과 정의입니다.

- **선언**은 "이런 이름이 있고, 모양은 이렇다"고 알려 주기만 합니다. 기계어도 메모리 칸도 만들지 않습니다. 함수 원형이 선언입니다. 같은 선언은 여러 파일에 있어도 됩니다.
- **정의**는 실제로 무언가를 만듭니다. 함수 정의는 함수 본문의 기계어를, 전역 변수 정의 `int gold = 0;`은 메모리 칸을 만듭니다. 정의는 프로그램 전체에서 한 번만 있어야 합니다.

| 헤더에 넣는 것 | 예 | 넣어도 되는 이유 |
|---|---|---|
| 함수 원형 | `int add(int a, int b);` | 선언이라 아무것도 만들지 않음 |
| 구조체 형식, `typedef` | `typedef struct { ... } Monster;` | 형식은 설계도일 뿐, 메모리를 만들지 않음 |
| 열거형 | `enum State { IDLE, ATTACK };` | 이름 붙은 정수 상수 목록일 뿐 |
| `#define` 상수 | `#define MAX_HP 100` | 전처리기가 글자를 바꿀 뿐 |
| `extern` 변수 선언 | `extern int gold;` | 선언이라 칸을 만들지 않음 (27-8) |

| 헤더에 넣지 않는 것 | 예 | 넣으면 생기는 일 |
|---|---|---|
| 함수 정의 | `int add(int a, int b) { return a + b; }` | 포함한 `.c`마다 정의가 생겨 LNK2005 |
| 전역 변수 정의 | `int gold = 0;` | 포함한 `.c`마다 칸이 생겨 LNK2005 |

**구조체는 헤더에 둔다**

구조체 형식은 헤더에 두어야 하는 대표적인 선언입니다. 몬스터 모듈을 만들어 봅니다.

**monster.h**

```c
typedef struct
{
    char name[20];
    int hp;
    int attack;
} Monster;

void monster_print(const Monster *m);
void monster_take_damage(Monster *m, int damage);
```

**monster.c**

```c
#include "monster.h"
#include <stdio.h>

void monster_print(const Monster *m)
{
    printf("%s HP: %d\n", m->name, m->hp);
}

void monster_take_damage(Monster *m, int damage)
{
    m->hp -= damage;
    if (m->hp < 0)
    {
        m->hp = 0;
    }
}
```

**main.c**

```c
#include <stdio.h>
#include "monster.h"

int main(void)
{
    Monster slime = { "슬라임", 30, 5 };

    monster_print(&slime);
    monster_take_damage(&slime, 12);
    monster_print(&slime);
    monster_take_damage(&slime, 25);
    monster_print(&slime);
    return 0;
}
```

**실행 결과**

```text
슬라임 HP: 30
슬라임 HP: 18
슬라임 HP: 0
```

`main.c`는 `Monster` 변수 `slime`을 만들고 멤버에 값을 넣습니다. 그러려면 `Monster`에 어떤 멤버가 어떤 순서로 있는지 알아야 합니다. `monster.c`도 `m->hp`를 쓰려면 같은 정보가 필요합니다. 두 파일은 따로 컴파일되므로, 둘 다 `monster.h`를 포함해서 같은 구조체 형식을 받아 갑니다. `Monster` 형식을 `monster.c` 안에만 적었다면 `main.c`를 컴파일할 때 `Monster`가 무엇인지 몰라 오류가 납니다.

두 번째 공격에서 HP는 18 - 25 = -7이 되지만, `monster_take_damage`가 0보다 작으면 0으로 맞추므로 0이 출력됩니다.

**함수 정의를 헤더에 넣으면**

`calc.h`에 원형 대신 함수 정의를 적으면 어떻게 될까요?

**calc.h**

```c
int add(int a, int b)
{
    return a + b;
}

int multiply(int a, int b);
```

**calc.c**

```c
#include "calc.h"

int multiply(int a, int b)
{
    return a * b;
}
```

`main.c`는 27-4와 같습니다. 빌드하면 다음 오류가 납니다.

```text
LNK2005  add이(가) calc.obj에 이미 정의되어 있습니다.
LNK1169  여러 번 정의된 기호가 있습니다.
```

전처리기가 `calc.h`의 내용을 `main.c`와 `calc.c`에 각각 복사하므로, 두 파일 모두 `add`의 정의를 갖게 됩니다.

```text
main.c  = stdio.h 내용 + [add 정의] + multiply 원형 + main 정의   →  main.obj: add, main
calc.c  = [add 정의] + multiply 원형 + multiply 정의              →  calc.obj: add, multiply
                                                                  →  add가 두 개: LNK2005
```

27-3의 실험 3과 같은 상황입니다. 함수 정의는 `.c` 파일에, 원형은 `.h` 파일에 둡니다.

### 27-6 헤더가 두 번 포함될 때: include guard

헤더 파일 안에서 다른 헤더를 포함할 수도 있습니다. 점을 나타내는 `point.h`와, 점을 이용해 사각형을 나타내는 `rect.h`를 만듭니다.

**point.h**

```c
struct Point
{
    int x;
    int y;
};
```

**rect.h**

```c
#include "point.h"

struct Rect
{
    struct Point top_left;
    int width;
    int height;
};

int rect_area(struct Rect r);
```

`rect.h`는 `struct Point`를 멤버로 쓰므로 `point.h`를 포함합니다. 이제 `main.c`가 점과 사각형을 모두 쓰려고 두 헤더를 포함합니다.

**main.c**

```c
#include <stdio.h>
#include "point.h"
#include "rect.h"

int main(void)
{
    struct Point p = { 2, 3 };
    struct Rect r = { { 0, 0 }, 4, 5 };

    printf("점: (%d, %d)\n", p.x, p.y);
    printf("사각형 넓이: %d\n", rect_area(r));
    return 0;
}
```

빌드하면 `main.c`를 컴파일할 때 오류가 납니다.

```text
C2011  'Point': 'struct' 형식 재정의
```

전처리가 끝난 `main.c`를 펼쳐 보면 이유가 보입니다.

```text
#include "point.h"  →  struct Point { int x; int y; };     ← 첫 번째
#include "rect.h"   →  #include "point.h"
                         →  struct Point { int x; int y; };  ← 두 번째
                       struct Rect { ... };
                       int rect_area(struct Rect r);
```

`main.c`가 직접 포함한 `point.h`와, `rect.h`를 통해 들어온 `point.h` 때문에 `struct Point`가 한 파일 안에 두 번 나옵니다. 같은 구조체 형식을 한 파일 안에서 두 번 만들 수는 없으므로 C2011 오류가 납니다. 함수 원형은 두 번 나와도 괜찮지만 구조체와 열거형의 정의는 한 파일 안에서 두 번 나오면 오류입니다. `typedef struct { ... } Monster;`처럼 `typedef`로 이름을 붙인 구조체도 마찬가지입니다.

`main.c`에서 `#include "point.h"`를 지우면 이 오류는 사라집니다. 하지만 헤더가 수십 개가 되면 어떤 헤더가 어떤 헤더를 포함하는지 모두 기억할 수 없습니다. 그래서 헤더 쪽에서 "나는 한 번만 들어간다"를 스스로 지키게 만듭니다. 이 장치가 **include guard**입니다.

**include guard 만들기**

include guard는 Chapter 26의 조건부 컴파일 `#ifndef`, `#define`, `#endif`를 이용합니다. 헤더 내용 전체를 다음처럼 감쌉니다.

**point.h**

```c
#ifndef POINT_H
#define POINT_H

struct Point
{
    int x;
    int y;
};

#endif
```

**rect.h**

```c
#ifndef RECT_H
#define RECT_H

#include "point.h"

struct Rect
{
    struct Point top_left;
    int width;
    int height;
};

int rect_area(struct Rect r);

#endif
```

사각형 넓이를 계산하는 `rect.c`를 추가합니다.

**rect.c**

```c
#include "rect.h"

int rect_area(struct Rect r)
{
    return r.width * r.height;
}
```

`main.c`는 그대로 두고 빌드합니다.

**실행 결과**

```text
점: (2, 3)
사각형 넓이: 20
```

이번에는 `main.c`가 `point.h`를 두 번 포함하는데도 오류가 나지 않습니다. 전처리기가 `main.c`를 처리하는 순서대로 따라가 봅니다.

| 순서 | 만난 줄 | `POINT_H`가 정의되어 있나 | 전처리기가 하는 일 |
|---|---|---|---|
| 1 | `main.c`의 `#include "point.h"` → `#ifndef POINT_H` | 아니요 | 안쪽을 남김. `#define POINT_H`로 이름을 정의하고 `struct Point`를 넣음 |
| 2 | `main.c`의 `#include "rect.h"` → `#ifndef RECT_H` | (`RECT_H`도 아직 없음) | 안쪽을 남김. `#define RECT_H` |
| 3 | `rect.h` 안의 `#include "point.h"` → `#ifndef POINT_H` | 예 (1에서 정의함) | `#endif`까지 모두 건너뜀 |
| 4 | `rect.h`의 나머지 | | `struct Rect`, `rect_area` 원형을 넣음 |

전처리가 끝난 `main.c`에는 `struct Point`가 한 번만 들어 있습니다.

```text
struct Point { int x; int y; };          ← 첫 번째 포함에서만 들어감
                                         ← 두 번째 포함은 #ifndef에서 걸러짐
struct Rect { struct Point top_left; int width; int height; };
int rect_area(struct Rect r);
int main(void) { ... }
```

`POINT_H` 같은 이름은 "이 헤더가 이미 들어왔다"는 표시 역할만 합니다. 값은 필요 없어서 `#define POINT_H` 뒤에 아무것도 적지 않습니다.

**가드 이름 짓기**

가드 이름은 헤더 파일 이름을 모두 대문자로 바꾸고 `.`을 `_`로 바꿔서 짓습니다. `point.h`는 `POINT_H`, `game_state.h`는 `GAME_STATE_H`입니다. 프로젝트 안의 헤더마다 이름이 달라야 합니다.

`point.h`를 복사해서 `size.h`를 만들고 가드 이름을 `POINT_H` 그대로 두면 문제가 생깁니다. `point.h`가 먼저 포함된 파일에서는 `POINT_H`가 이미 정의되어 있으므로, `size.h`의 내용 전체가 건너뛰어집니다. 그러면 `size.h`에 적은 구조체가 "정의되지 않았다"는 오류가 나는데, 헤더에 분명히 적어 두었기 때문에 원인을 찾기 어렵습니다. 헤더를 복사해서 만들 때는 가드 이름부터 바꿉니다.

**include guard가 막지 못하는 것**

include guard는 **한 `.c` 파일을 컴파일하는 동안** 같은 헤더가 두 번 들어가는 것을 막습니다. `main.c`의 컴파일이 끝나고 `calc.c`의 컴파일이 시작되면 `#define`으로 정의한 이름은 모두 사라지고 처음부터 다시 시작합니다. 각 `.c` 파일은 따로 전처리되고 따로 컴파일되기 때문입니다.

```text
main.c 컴파일: POINT_H 없음 → point.h 내용 넣음 → POINT_H 정의 → (main.c 끝, 정의한 이름 모두 사라짐)
calc.c 컴파일: POINT_H 없음 → point.h 내용 넣음 → POINT_H 정의 → (calc.c 끝)
```

그래서 27-5의 "헤더에 함수 정의를 넣어서 생긴 LNK2005"는 include guard로 고칠 수 없습니다. 두 `.c` 파일이 각각 한 번씩 `add`의 정의를 받아 가는 것은 정상 동작이기 때문입니다. include guard는 한 파일 안의 중복 포함을 막고, 헤더에 정의를 넣지 않는 규칙은 파일 사이의 중복 정의를 막습니다. 둘 다 지켜야 합니다.

### 27-7 #pragma once

**`#pragma`**는 컴파일러에게 특별한 동작을 지시하는 전처리 명령입니다. 어떤 지시를 알아듣는지는 컴파일러마다 다릅니다. 그중 **`#pragma once`**는 "이 헤더 파일은 한 `.c` 파일 안에서 한 번만 포함하라"는 지시입니다. include guard 세 줄이 하는 일을 한 줄로 합니다.

**point.h**

```c
#pragma once

struct Point
{
    int x;
    int y;
};
```

**rect.h**

```c
#pragma once

#include "point.h"

struct Rect
{
    struct Point top_left;
    int width;
    int height;
};

int rect_area(struct Rect r);
```

`rect.c`와 `main.c`는 27-6과 같습니다.

**실행 결과**

```text
점: (2, 3)
사각형 넓이: 20
```

include guard를 쓴 결과와 같습니다. 전처리기는 `point.h`를 처음 포함할 때 이 파일을 기억해 두었다가, 같은 `.c` 파일 안에서 다시 포함하라는 줄을 만나면 건너뜁니다. 27-4에서 새 헤더 파일을 만들 때 Visual Studio가 처음부터 적어 둔 줄이 바로 이것입니다.

| | include guard | `#pragma once` |
|---|---|---|
| 모양 | `#ifndef 이름` / `#define 이름` / ... / `#endif` | 맨 위에 `#pragma once` 한 줄 |
| C 표준인가 | 예. 모든 C 컴파일러에서 동작 | 아니요. 하지만 Visual Studio와 널리 쓰는 컴파일러 대부분이 지원 |
| 이름 충돌 | 가드 이름이 겹치면 헤더가 사라지는 실수가 생길 수 있음 | 이름이 없으므로 그런 실수가 없음 |
| `#endif` 빠뜨림 | 빠뜨리면 오류 | 해당 없음 |

어느 쪽을 써도 됩니다. 한 헤더에는 둘 중 하나만 쓰고, 한 프로젝트 안에서는 한 가지로 통일합니다. Visual Studio가 새 헤더에 `#pragma once`를 자동으로 넣어 주므로, 이후의 예제 헤더는 모두 `#pragma once`로 시작합니다.

### 27-8 여러 파일이 함께 쓰는 전역 변수: extern

Chapter 10의 전역 변수 `gold`는 한 파일 안의 모든 함수가 함께 쓰는 칸이었습니다. 파일을 나누면, `game.c`에 정의한 전역 변수를 `main.c`에서도 쓰고 싶은 경우가 생깁니다.

**game.c**

```c
#include <stdio.h>

int gold = 100;

void earn(int amount)
{
    gold += amount;
    printf("%d골드 획득\n", amount);
}
```

`main.c`에서 `gold`를 그냥 쓰면, `main.c`를 컴파일할 때 `gold`가 무엇인지 몰라 오류 C2065 "`gold`: 선언되지 않은 식별자"가 납니다. 컴파일러는 `main.c`를 읽는 동안 `game.c`를 보지 않기 때문입니다.

그렇다고 `main.c`에도 `int gold = 100;`을 적으면, `gold`의 정의가 두 개가 되어 링크할 때 LNK2005 "`gold`이(가) game.obj에 이미 정의되어 있습니다"가 납니다. 함수와 똑같습니다. 전역 변수의 정의도 프로그램 전체에서 한 번만 있어야 합니다.

필요한 것은 함수 원형처럼 "이런 변수가 다른 곳에 정의되어 있다"고 알려 주기만 하는 **선언**입니다. 변수에서는 이 선언을 `extern`으로 적습니다.

```c
extern int gold;
```

**`extern`**은 "이 변수는 다른 곳에 정의되어 있다. 여기서는 칸을 만들지 말라"는 뜻의 예약어입니다. `extern` 선언은 메모리 칸을 만들지 않으므로 여러 파일에 있어도 되고, 헤더에 넣어도 됩니다.

**game.h**

```c
#pragma once

extern int gold;

void earn(int amount);
void spend(int amount);
```

**game.c**

```c
#include "game.h"
#include <stdio.h>

int gold = 100;

void earn(int amount)
{
    gold += amount;
    printf("%d골드 획득\n", amount);
}

void spend(int amount)
{
    gold -= amount;
    printf("%d골드 사용\n", amount);
}
```

**main.c**

```c
#include <stdio.h>
#include "game.h"

int main(void)
{
    printf("시작: %d골드\n", gold);
    earn(50);
    spend(30);
    gold += 5;
    printf("현재: %d골드\n", gold);
    return 0;
}
```

**실행 결과**

```text
시작: 100골드
50골드 획득
30골드 사용
현재: 125골드
```

`main.c`는 `game.h`의 `extern int gold;` 덕분에 `gold`를 쓸 수 있습니다. 실제 칸은 `game.c`의 `int gold = 100;`이 만든 하나뿐입니다. `earn`, `spend`, `main`이 모두 이 한 칸을 읽고 씁니다. 100에서 50을 더하고 30을 빼고 `main`이 직접 5를 더해 125가 되었습니다.

```text
   main.c                        game.c
   extern int gold;  (선언)      int gold = 100;  (정의)
        │                             │
        │      링커가 같은 이름을 연결     │
        └──────────────┐   ┌──────────┘
                       ▼   ▼
                   +------+-----+
                   | gold | 125 |   ← 프로그램 전체에 하나뿐인 칸
                   +------+-----+
```

| 코드 | 종류 | 메모리 칸 | 프로그램 전체에서 |
|---|---|---|---|
| `int gold = 100;` | 정의 | 만듦 | 한 번만 |
| `extern int gold;` | 선언 | 만들지 않음 | 여러 번 가능 (보통 헤더에 한 번) |

`game.h`를 `game.c`도 포함하므로, `game.c` 안에는 `extern int gold;`와 `int gold = 100;`이 둘 다 있습니다. 선언 다음에 정의가 나오는 것은 함수 원형 다음에 함수 정의가 나오는 것과 같아서 문제가 없습니다. 오히려 컴파일러가 둘의 자료형이 같은지 검사해 줍니다.

`extern` 선언만 있고 어느 파일에도 정의가 없으면, 함수와 똑같이 링크할 때 LNK2019 "확인할 수 없는 외부 기호 `gold`"가 납니다.

함수 원형도 사실 "정의는 다른 곳에 있다"는 뜻이라서, `extern int add(int a, int b);`라고 적어도 `int add(int a, int b);`와 같습니다. 함수 원형에는 보통 `extern`을 붙이지 않습니다.

여러 파일이 함께 쓰는 전역 변수는 한 파일의 전역 변수보다 더 위험합니다. 값이 이상해졌을 때 모든 파일을 뒤져야 하기 때문입니다. 그래서 다른 파일이 변수를 직접 건드리지 못하게 하고 함수로만 바꾸게 하는 방법을 더 자주 씁니다. 그 방법이 다음의 파일 범위 `static`입니다.

### 27-9 파일 범위 static: 파일 안에 숨기기

Chapter 10에서 함수 안의 지역 변수 앞에 붙인 `static`은 "함수가 끝나도 값을 간직한다"는 뜻이었습니다. 같은 `static`을 함수 **밖**, 곧 파일 범위의 함수나 전역 변수 앞에 붙이면 뜻이 달라집니다. "이 이름은 이 `.c` 파일 안에서만 쓴다. 다른 파일에는 보여 주지 않는다"는 뜻입니다. 링커는 `static`이 붙은 이름을 다른 목적 파일과 연결하지 않습니다.

**static 함수**

체력 모듈과 경험치 모듈이 각자 값을 범위 안으로 맞추는 도우미 함수 `clamp`를 가지고 있다고 합시다. 이 함수는 모듈 안에서만 쓰고 다른 파일에 공개할 필요가 없습니다.

**hp.h**

```c
#pragma once

int heal(int hp, int amount);
```

**hp.c**

```c
#include "hp.h"

static int clamp(int value, int min, int max)
{
    if (value < min)
    {
        return min;
    }
    if (value > max)
    {
        return max;
    }
    return value;
}

int heal(int hp, int amount)
{
    return clamp(hp + amount, 0, 100);
}
```

**exp.h**

```c
#pragma once

int gain_exp(int exp, int amount);
```

**exp.c**

```c
#include "exp.h"

static int clamp(int value, int min, int max)
{
    if (value < min)
    {
        return min;
    }
    if (value > max)
    {
        return max;
    }
    return value;
}

int gain_exp(int exp, int amount)
{
    return clamp(exp + amount, 0, 999);
}
```

**main.c**

```c
#include <stdio.h>
#include "hp.h"
#include "exp.h"

int main(void)
{
    printf("HP: %d\n", heal(90, 30));
    printf("HP: %d\n", heal(40, 30));
    printf("경험치: %d\n", gain_exp(950, 80));
    return 0;
}
```

**실행 결과**

```text
HP: 100
HP: 70
경험치: 999
```

`heal(90, 30)`은 120을 최대 100으로 맞춰 100, `heal(40, 30)`은 범위 안이라 70, `gain_exp(950, 80)`은 1030을 최대 999로 맞춰 999입니다.

`hp.c`와 `exp.c`에 이름이 똑같은 `clamp`가 두 개 있는데도 링크 오류가 나지 않았습니다. 두 `clamp`가 모두 `static`이라서 각자 자기 파일 안에만 있는 이름이기 때문입니다. 두 파일에서 `static`을 지우고 빌드하면 27-3의 실험 3처럼 다음 오류가 납니다.

```text
LNK2005  clamp이(가) exp.obj에 이미 정의되어 있습니다.
LNK1169  여러 번 정의된 기호가 있습니다.
```

반대로 `main.c`에서 `int clamp(int value, int min, int max);` 원형을 적고 `clamp`를 호출하면, 컴파일은 되지만 링크할 때 LNK2019 "확인할 수 없는 외부 기호 `clamp`"가 납니다. `static` 함수는 다른 파일에서 찾을 수 없기 때문입니다.

**static 전역 변수**

전역 변수 앞에 `static`을 붙이면, 그 변수는 프로그램이 끝날 때까지 살아 있는 전역 변수이면서 그 파일 안의 함수만 쓸 수 있습니다.

**counter.h**

```c
#pragma once

void counter_add(void);
int counter_get(void);
```

**counter.c**

```c
#include "counter.h"

static int count = 0;

void counter_add(void)
{
    count++;
}

int counter_get(void)
{
    return count;
}
```

**main.c**

```c
#include <stdio.h>
#include "counter.h"

int main(void)
{
    counter_add();
    counter_add();
    counter_add();
    printf("count: %d\n", counter_get());
    return 0;
}
```

**실행 결과**

```text
count: 3
```

`count`는 `counter.c` 안에만 있는 전역 변수입니다. `main.c`는 `count`를 직접 읽거나 바꿀 수 없고, 헤더에 공개된 `counter_add`와 `counter_get`으로만 다룰 수 있습니다. `main.c`에 `extern int count;`를 적고 `count = 100;`으로 바꾸려 하면 링크할 때 LNK2019 "확인할 수 없는 외부 기호 `count`"가 납니다.

27-8의 `gold`는 어느 파일에서든 `gold = -999;`처럼 값을 바꿀 수 있었습니다. `count`는 1씩 늘리는 것 말고는 바꿀 방법이 없습니다. 값이 이상해지면 `counter.c` 한 파일만 보면 됩니다. 모듈 안의 데이터를 숨기고 함수로만 다루게 하면 프로그램이 커져도 고치기 쉽습니다.

**static의 세 가지 쓰임**

| 위치 | 예 | 뜻 |
|---|---|---|
| 함수 안의 지역 변수 앞 | `static int count = 0;` (함수 안) | 함수가 끝나도 값을 간직함. 그 함수 안에서만 씀 (Chapter 10) |
| 함수 밖의 전역 변수 앞 | `static int count = 0;` (함수 밖) | 프로그램 끝까지 살아 있음. 그 `.c` 파일 안에서만 씀 |
| 함수 정의 앞 | `static int clamp(...)` | 그 `.c` 파일 안에서만 호출할 수 있음 |

`static`이 붙지 않은 파일 범위의 함수와 전역 변수는 다른 파일에서 원형이나 `extern` 선언으로 가져다 쓸 수 있습니다. 공개할 것은 헤더에 선언하고, 공개하지 않을 것은 `.c` 안에서 `static`으로 숨깁니다.

### 27-10 _CRT_SECURE_NO_WARNINGS는 파일마다

Chapter 06에서 `scanf`를 쓰려면 소스 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 적었습니다. 파일을 나누면 이 줄을 어디에 적어야 하는지 주의해야 합니다. 입력 모듈을 만들어 봅니다.

**input.h**

```c
#pragma once

int read_int(const char *prompt);
```

**input.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "input.h"
#include <stdio.h>

int read_int(const char *prompt)
{
    int n;
    printf("%s", prompt);
    scanf("%d", &n);
    return n;
}
```

**main.c**

```c
#include <stdio.h>
#include "input.h"

int main(void)
{
    int a = read_int("첫 번째 수: ");
    int b = read_int("두 번째 수: ");
    printf("합: %d\n", a + b);
    return 0;
}
```

**실행 결과** (3과 4를 차례로 입력한 경우)

```text
첫 번째 수: 3
두 번째 수: 4
합: 7
```

`scanf`를 호출하는 파일은 `input.c`이므로 `#define _CRT_SECURE_NO_WARNINGS`는 `input.c`의 맨 위에 있어야 합니다. `main.c`는 `scanf`를 직접 부르지 않으므로 이 줄이 없어도 됩니다.

반대로 이 줄을 `main.c`에만 적고 `input.c`에서 빼면, `input.c`를 컴파일할 때 오류 C4996이 납니다. `#define`은 그 줄이 있는 `.c` 파일을 전처리하는 동안에만 효과가 있고, 다른 `.c` 파일에는 전혀 전해지지 않기 때문입니다. include guard의 이름이 파일마다 새로 시작하는 것과 같은 이유입니다.

정리하면 `scanf`, `fopen`, `strcpy`처럼 C4996이 나는 함수를 부르는 `.c` 파일마다 맨 위에 이 줄을 적습니다. Chapter 06의 다른 방법인 프로젝트 속성 「C/C++ → 전처리기 → 전처리기 정의」에 `_CRT_SECURE_NO_WARNINGS`를 추가하면 프로젝트의 모든 `.c` 파일에 한꺼번에 적용됩니다.

### 27-11 헤더 설계 습관

파일을 나눌 때 지키면 좋은 습관은 다음과 같습니다.

| 습관 | 이유 |
|---|---|
| 1. 모듈은 `이름.h`와 `이름.c` 한 쌍 | 선언과 정의가 어디 있는지 이름만 보고 찾을 수 있음 |
| 2. 헤더에는 다른 파일이 쓸 것만 | 공개한 것만 바깥에서 쓰므로 고칠 범위가 좁아짐 |
| 3. 모든 헤더는 `#pragma once`(또는 include guard)로 시작 | 한 파일 안의 중복 포함을 막음 |
| 4. 헤더에는 정의를 넣지 않음 | 파일 사이의 중복 정의(LNK2005)를 막음 |
| 5. 헤더는 자기에게 필요한 헤더를 직접 포함 | 어느 파일이 포함해도 혼자서 컴파일됨 |
| 6. `.c` 파일은 자기 헤더를 가장 먼저 포함 | 원형과 정의가 같은지, 헤더가 혼자 서는지 바로 검사됨 |
| 7. 두 헤더가 서로 포함하지 않게 함 | 포함 순서가 꼬여 형식을 찾지 못하는 오류를 막음 |

1과 4는 27-4부터, 3은 27-7부터의 예제에 이미 적용되어 있습니다.

**2. 헤더에는 다른 파일이 쓸 것만**

27-9의 `hp.h`에는 `heal`만 있고 `clamp`는 없습니다. `clamp`는 `hp.c` 안에서 `static`으로 숨겼습니다. 헤더는 모듈의 "바깥에서 쓸 수 있는 목록"이므로, 헤더만 읽어도 이 모듈로 무엇을 할 수 있는지 알 수 있어야 합니다. 헤더에 적지 않은 함수는 나중에 마음대로 고치거나 지워도 다른 파일에 영향이 없습니다.

**5. 헤더는 자기에게 필요한 헤더를 직접 포함**

27-6의 `rect.h`에서 `#include "point.h"`를 지웠다고 합시다. `main.c`가 `point.h`를 먼저 포함하고 `rect.h`를 포함하면 문제가 없습니다. 하지만 `main.c`가 `rect.h`만 포함하면, `struct Rect` 안의 `struct Point top_left;`를 만났을 때 `struct Point`가 아직 나오지 않았으므로 다음 오류가 납니다.

```text
C2079  'top_left'은(는) 정의되지 않은 struct 'Point'을(를) 사용합니다.
```

헤더를 쓰는 사람이 "이 헤더 앞에 무엇을 먼저 포함해야 하는지" 외워야 한다면 잘못 만든 헤더입니다. `rect.h`처럼 자기가 쓰는 형식이 있는 헤더를 직접 포함하면, 어느 파일에서 어떤 순서로 포함해도 됩니다. 헤더 안에서 `FILE`을 쓰면 그 헤더가 `#include <stdio.h>`를 포함하는 것도 같은 습관입니다.

**6. `.c` 파일은 자기 헤더를 가장 먼저 포함**

`rect.c`가 `#include "rect.h"`를 가장 먼저 적으면, `rect.h`가 필요한 헤더를 빠뜨렸을 때 `rect.c`를 컴파일하는 순간 위의 C2079 같은 오류가 납니다. 다른 헤더가 앞에서 빈자리를 대신 채워 주지 않기 때문입니다. 또 27-4에서 본 것처럼 원형과 정의가 다르면 C2371로 바로 알 수 있습니다. 단, `#define _CRT_SECURE_NO_WARNINGS`는 모든 `#include`보다 위에 있어야 하므로 그 줄만 자기 헤더보다 먼저 적습니다.

```c
#define _CRT_SECURE_NO_WARNINGS    /* 필요한 파일만, 맨 위 */
#include "player.h"                /* 자기 헤더 */
#include <stdio.h>                 /* 그다음 표준 헤더 */
#include <string.h>
```

**7. 두 헤더가 서로 포함하지 않게 함: 전방 선언**

플레이어와 몬스터가 서로를 공격하는 프로그램을 생각해 봅니다. `player.h`는 몬스터를 공격하는 함수 때문에 `struct Monster`가 필요하고, `monster.h`는 플레이어를 공격하는 함수 때문에 `struct Player`가 필요합니다. 두 헤더가 서로를 `#include`하면, `#pragma once` 때문에 한쪽 헤더가 다른 쪽보다 먼저 끝까지 읽히지 못하고 건너뛰어집니다. 그 결과 어느 순서로 포함하든 한쪽 형식이 아직 나오지 않은 상태에서 쓰이게 됩니다. 포인터로만 쓸 때는 Visual Studio가 그대로 넘어가기도 하지만, 그 형식을 구조체의 멤버로 넣으면 C2079 오류가 납니다. 어느 헤더를 먼저 포함했는지에 따라 빌드가 되기도 하고 안 되기도 하는 코드가 됩니다.

```text
main.c → monster.h 시작 → player.h 포함 → player.h가 monster.h 포함 (이미 시작했으므로 건너뜀)
                                         → player.h에서 struct Monster를 쓰려는데 아직 안 나옴
```

이 고리는 **전방 선언**으로 끊습니다. 전방 선언은 `struct Player;`처럼 멤버 없이 "`struct Player`라는 구조체가 있다"고 이름만 미리 알리는 선언입니다. 멤버를 모르면 그 구조체 변수를 만들거나 멤버에 접근할 수는 없습니다. 하지만 포인터는 만들 수 있습니다. 포인터는 어떤 구조체를 가리키든 크기가 8바이트로 같아서, 컴파일러가 멤버를 몰라도 되기 때문입니다.

**monster.h**

```c
#pragma once

struct Player;

struct Monster
{
    int hp;
    int attack;
};

void monster_attack(const struct Monster *m, struct Player *target);
```

**player.h**

```c
#pragma once

#include "monster.h"

struct Player
{
    int hp;
    int attack;
};

void player_attack(const struct Player *p, struct Monster *target);
```

**monster.c**

```c
#include "monster.h"
#include "player.h"

void monster_attack(const struct Monster *m, struct Player *target)
{
    target->hp -= m->attack;
}
```

**player.c**

```c
#include "player.h"

void player_attack(const struct Player *p, struct Monster *target)
{
    target->hp -= p->attack;
}
```

**main.c**

```c
#include <stdio.h>
#include "monster.h"
#include "player.h"

int main(void)
{
    struct Player hero = { 50, 8 };
    struct Monster wolf = { 30, 6 };

    player_attack(&hero, &wolf);
    monster_attack(&wolf, &hero);
    printf("용사 HP: %d\n", hero.hp);
    printf("늑대 HP: %d\n", wolf.hp);
    return 0;
}
```

**실행 결과**

```text
용사 HP: 44
늑대 HP: 22
```

용사가 공격력 8로 늑대의 HP를 30에서 22로, 늑대가 공격력 6으로 용사의 HP를 50에서 44로 줄였습니다.

각 파일이 포함하는 헤더를 정리하면 다음과 같습니다.

| 파일 | 포함하는 헤더 |
|---|---|
| `monster.h` | 없음 (`struct Player;` 전방 선언만) |
| `player.h` | `monster.h` |
| `monster.c` | `monster.h`, `player.h` |
| `player.c` | `player.h` |
| `main.c` | `monster.h`, `player.h` |

헤더끼리의 포함은 `player.h → monster.h` 한 방향뿐이라서 고리가 없습니다.

- `monster.h`는 `struct Player *` 포인터만 쓰므로 `player.h`를 포함하지 않고 전방 선언 한 줄로 충분합니다.
- `monster.c`는 `target->hp`처럼 플레이어의 멤버에 접근하므로 `struct Player`의 전체 모양이 필요합니다. 그래서 `.c` 파일에서 `player.h`를 포함합니다. `.c` 파일은 다른 파일이 포함하지 않으므로 고리가 생기지 않습니다.
- `player.h`는 `struct Monster *` 포인터만 쓰므로 `monster.h` 대신 `struct Monster;` 전방 선언으로 바꿔도 됩니다. 어느 쪽이든 두 헤더가 서로를 포함하지만 않으면 됩니다.

헤더에서 다른 구조체를 포인터로만 쓸 때는 `#include`보다 전방 선언을 먼저 떠올립니다. 헤더가 포함하는 헤더가 적을수록 고리가 생길 일도 줄고, 헤더 하나를 고쳤을 때 다시 컴파일해야 하는 파일도 줄어듭니다.

## 연습문제

모든 문제는 Visual Studio 프로젝트 하나에 문제가 말하는 파일들을 추가해서 풉니다. 헤더는 「헤더 파일」에, `.c` 파일은 「소스 파일」에 추가합니다. 입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다.

### 쉬움

#### 1. 함수를 다른 파일로 옮기기

정수의 제곱을 돌려주는 `int square(int n)`을 `mymath.c`에 정의하세요. `main.c`에는 `square`의 원형을 직접 적고, 정수 하나를 입력받아 제곱을 출력합니다. 헤더 파일은 만들지 않습니다.

입력 예:

```text
7
```

출력 예:

```text
49
```

<details><summary>정답</summary>

**mymath.c**

```c
int square(int n)
{
    return n * n;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

int square(int n);

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("%d\n", square(n));
    return 0;
}
```

`main.c`를 컴파일할 때는 원형만 있으면 되고, `square`의 정의는 링크할 때 `mymath.obj`에서 찾습니다.

</details>

#### 2. 첫 헤더 파일

`mymath.h`에 `int square(int n);`과 `int cube(int n);`의 원형을 적고, `mymath.c`에 두 함수를 정의하세요. `main.c`는 `mymath.h`를 포함하고, 정수 하나를 입력받아 제곱과 세제곱을 출력합니다.

입력 예:

```text
3
```

출력 예:

```text
제곱: 9
세제곱: 27
```

<details><summary>정답</summary>

**mymath.h**

```c
#pragma once

int square(int n);
int cube(int n);
```

**mymath.c**

```c
#include "mymath.h"

int square(int n)
{
    return n * n;
}

int cube(int n)
{
    return n * n * n;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "mymath.h"

int main(void)
{
    int n;
    scanf("%d", &n);
    printf("제곱: %d\n", square(n));
    printf("세제곱: %d\n", cube(n));
    return 0;
}
```

`mymath.c`도 자기 헤더를 포함해서, 원형과 정의가 다르면 컴파일할 때 바로 알 수 있게 합니다.

</details>

#### 3. include guard 직접 쓰기

`shape.h`를 `#pragma once` 대신 include guard로 감싸고, 그 안에 `int rect_area(int w, int h);`와 `int rect_perimeter(int w, int h);`의 원형을 적으세요. `shape.c`에 두 함수를 정의하고, `main.c`에서 가로와 세로를 입력받아 넓이와 둘레를 출력합니다.

입력 예:

```text
4 6
```

출력 예:

```text
넓이: 24
둘레: 20
```

<details><summary>정답</summary>

**shape.h**

```c
#ifndef SHAPE_H
#define SHAPE_H

int rect_area(int w, int h);
int rect_perimeter(int w, int h);

#endif
```

**shape.c**

```c
#include "shape.h"

int rect_area(int w, int h)
{
    return w * h;
}

int rect_perimeter(int w, int h)
{
    return 2 * (w + h);
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "shape.h"

int main(void)
{
    int w, h;
    scanf("%d %d", &w, &h);
    printf("넓이: %d\n", rect_area(w, h));
    printf("둘레: %d\n", rect_perimeter(w, h));
    return 0;
}
```

가드 이름은 파일 이름 `shape.h`를 대문자로 바꾸고 `.`을 `_`로 바꾼 `SHAPE_H`입니다. 둘레는 2 × (4 + 6) = 20입니다.

</details>

#### 4. 헤더의 #define 상수

`circle.h`에 `#pragma once`, `#define PI 3.14`, `double circle_area(double r);`, `double circle_length(double r);`을 적으세요. `circle.c`에 넓이(PI × r × r)와 둘레(2 × PI × r)를 계산하는 두 함수를 정의합니다. `main.c`는 반지름을 입력받아 PI 값과 넓이, 둘레를 소수 둘째 자리까지 출력합니다.

입력 예:

```text
3
```

출력 예:

```text
PI = 3.14
넓이: 28.26
둘레: 18.84
```

<details><summary>정답</summary>

**circle.h**

```c
#pragma once

#define PI 3.14

double circle_area(double r);
double circle_length(double r);
```

**circle.c**

```c
#include "circle.h"

double circle_area(double r)
{
    return PI * r * r;
}

double circle_length(double r)
{
    return 2 * PI * r;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "circle.h"

int main(void)
{
    double r;
    scanf("%lf", &r);
    printf("PI = %.2f\n", PI);
    printf("넓이: %.2f\n", circle_area(r));
    printf("둘레: %.2f\n", circle_length(r));
    return 0;
}
```

`#define` 상수는 헤더에 두면 헤더를 포함한 모든 파일에서 같은 값으로 쓸 수 있습니다. `circle.c`와 `main.c` 모두 `PI`를 썼습니다.

</details>

#### 5. 출력 모듈

`draw.h`와 `draw.c`에 문자 c를 n번 출력하고 줄을 바꾸는 `void print_line(char c, int n)`을 만드세요. `main.c`는 이 함수를 이용해 아래 모양을 출력합니다.

입력: 없음

출력 예:

```text
==========
 MENU
**********
```

<details><summary>정답</summary>

**draw.h**

```c
#pragma once

void print_line(char c, int n);
```

**draw.c**

```c
#include "draw.h"
#include <stdio.h>

void print_line(char c, int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        printf("%c", c);
    }
    printf("\n");
}
```

**main.c**

```c
#include <stdio.h>
#include "draw.h"

int main(void)
{
    print_line('=', 10);
    printf(" MENU\n");
    print_line('*', 10);
    return 0;
}
```

`draw.c`는 `printf`를 쓰므로 `stdio.h`를 포함합니다. `draw.h`에는 `printf`가 나오지 않으므로 `stdio.h`를 포함하지 않아도 됩니다.

</details>

#### 6. 구조체를 헤더에

`point.h`에 `typedef struct { int x; int y; } Point;`와 두 함수의 원형을 적으세요.

- `void point_print(Point p)`: `(x, y)` 모양으로 출력하고 줄을 바꿉니다.
- `Point point_move(Point p, int dx, int dy)`: x에 dx, y에 dy를 더한 점을 돌려줍니다.

`main.c`는 x와 y를 입력받아 점을 출력하고, (1, -2)만큼 옮긴 점을 출력합니다.

입력 예:

```text
3 5
```

출력 예:

```text
(3, 5)
(4, 3)
```

<details><summary>정답</summary>

**point.h**

```c
#pragma once

typedef struct
{
    int x;
    int y;
} Point;

void point_print(Point p);
Point point_move(Point p, int dx, int dy);
```

**point.c**

```c
#include "point.h"
#include <stdio.h>

void point_print(Point p)
{
    printf("(%d, %d)\n", p.x, p.y);
}

Point point_move(Point p, int dx, int dy)
{
    p.x += dx;
    p.y += dy;
    return p;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "point.h"

int main(void)
{
    Point p;
    scanf("%d %d", &p.x, &p.y);
    point_print(p);
    p = point_move(p, 1, -2);
    point_print(p);
    return 0;
}
```

`main.c`와 `point.c`가 모두 `Point`의 멤버를 써야 하므로 구조체 형식은 헤더에 있어야 합니다.

</details>

#### 7. 열거형을 헤더에

`weapon.h`에 `enum Weapon { SWORD, BOW, STAFF };`와 `const char *weapon_name(enum Weapon w);`를 적으세요. `weapon_name`은 `SWORD`면 `"검"`, `BOW`면 `"활"`, `STAFF`면 `"지팡이"`, 그 밖에는 `"?"`를 돌려줍니다. `main.c`는 0부터 2까지 번호와 이름을 출력합니다.

입력: 없음

출력 예:

```text
0: 검
1: 활
2: 지팡이
```

<details><summary>정답</summary>

**weapon.h**

```c
#pragma once

enum Weapon { SWORD, BOW, STAFF };

const char *weapon_name(enum Weapon w);
```

**weapon.c**

```c
#include "weapon.h"

const char *weapon_name(enum Weapon w)
{
    switch (w)
    {
    case SWORD:
        return "검";
    case BOW:
        return "활";
    case STAFF:
        return "지팡이";
    default:
        return "?";
    }
}
```

**main.c**

```c
#include <stdio.h>
#include "weapon.h"

int main(void)
{
    int i;
    for (i = SWORD; i <= STAFF; i++)
    {
        printf("%d: %s\n", i, weapon_name(i));
    }
    return 0;
}
```

열거형의 값은 0부터 차례로 `SWORD`가 0, `BOW`가 1, `STAFF`가 2입니다. `weapon_name`은 `return`으로 바로 끝나므로 `case`마다 `break`가 필요 없습니다.

</details>

#### 8. 설정 헤더

`config.h`에 `#define MAX_LEVEL 99`만 적으세요. `level.h`와 `level.c`에 레벨을 1 올려 돌려주되 `MAX_LEVEL`을 넘지 않게 하는 `int level_up(int level)`을 만듭니다. `main.c`는 최대 레벨을 출력하고, 레벨을 입력받아 `level_up`을 두 번 적용하며 매번 레벨을 출력합니다.

입력 예:

```text
98
```

출력 예:

```text
최대 레벨: 99
레벨: 99
레벨: 99
```

<details><summary>정답</summary>

**config.h**

```c
#pragma once

#define MAX_LEVEL 99
```

**level.h**

```c
#pragma once

int level_up(int level);
```

**level.c**

```c
#include "level.h"
#include "config.h"

int level_up(int level)
{
    if (level >= MAX_LEVEL)
    {
        return MAX_LEVEL;
    }
    return level + 1;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "config.h"
#include "level.h"

int main(void)
{
    int level;
    scanf("%d", &level);
    printf("최대 레벨: %d\n", MAX_LEVEL);
    level = level_up(level);
    printf("레벨: %d\n", level);
    level = level_up(level);
    printf("레벨: %d\n", level);
    return 0;
}
```

98에서 한 번 올리면 99, 다시 올리려 하면 이미 99라서 99 그대로입니다. 최대 레벨을 바꾸고 싶으면 `config.h` 한 줄만 고치면 됩니다.

</details>

#### 9. extern 전역 변수

`score.h`에 `extern int score;`와 `void add_score(int points);`를 적고, `score.c`에 `int score = 0;`과 `add_score`를 정의하세요. `main.c`는 `add_score(10)`, `add_score(25)`를 호출한 뒤 점수를 출력하고, `score`를 직접 두 배로 만들어 다시 출력합니다.

입력: 없음

출력 예:

```text
점수: 35
두 배 보너스: 70
```

<details><summary>정답</summary>

**score.h**

```c
#pragma once

extern int score;

void add_score(int points);
```

**score.c**

```c
#include "score.h"

int score = 0;

void add_score(int points)
{
    score += points;
}
```

**main.c**

```c
#include <stdio.h>
#include "score.h"

int main(void)
{
    add_score(10);
    add_score(25);
    printf("점수: %d\n", score);
    score = score * 2;
    printf("두 배 보너스: %d\n", score);
    return 0;
}
```

`score`의 칸은 `score.c`의 정의 한 줄이 만든 하나뿐이고, `main.c`는 헤더의 `extern` 선언으로 같은 칸을 씁니다.

</details>

#### 10. static 도우미 함수

`grade.h`에 `char get_grade(int score);`를 적으세요. `grade.c`에는 점수가 0 이상 100 이하인지 검사하는 `static int is_valid(int score)`를 두고, `get_grade`는 올바르지 않은 점수면 `'?'`, 90 이상이면 `'A'`, 80 이상이면 `'B'`, 70 이상이면 `'C'`, 그 밖에는 `'F'`를 돌려줍니다. `is_valid`는 헤더에 적지 않습니다.

입력 예:

```text
85
```

출력 예:

```text
B
```

<details><summary>정답</summary>

**grade.h**

```c
#pragma once

char get_grade(int score);
```

**grade.c**

```c
#include "grade.h"

static int is_valid(int score)
{
    return score >= 0 && score <= 100;
}

char get_grade(int score)
{
    if (!is_valid(score))
    {
        return '?';
    }
    if (score >= 90)
    {
        return 'A';
    }
    if (score >= 80)
    {
        return 'B';
    }
    if (score >= 70)
    {
        return 'C';
    }
    return 'F';
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "grade.h"

int main(void)
{
    int score;
    scanf("%d", &score);
    printf("%c\n", get_grade(score));
    return 0;
}
```

`is_valid`는 `grade.c` 안에서만 쓰는 도우미라서 `static`으로 숨겼습니다. `main.c`에서는 호출할 수 없습니다.

</details>

#### 11. LNK2019 고치기

아래 프로젝트를 빌드하면 `LNK2019 확인할 수 없는 외부 기호 subtract이(가) main 함수에서 참조되었습니다.`가 납니다. 원인을 찾아 고쳐서 출력 예가 나오게 하세요.

**calc.h**

```c
#pragma once

int subtract(int a, int b);
```

**calc.c**

```c
int substract(int a, int b)
{
    return a - b;
}
```

**main.c**

```c
#include <stdio.h>
#include "calc.h"

int main(void)
{
    printf("10 - 3 = %d\n", subtract(10, 3));
    return 0;
}
```

입력: 없음

출력 예:

```text
10 - 3 = 7
```

<details><summary>정답</summary>

**calc.c**

```c
#include "calc.h"

int subtract(int a, int b)
{
    return a - b;
}
```

`calc.c`의 함수 이름이 `substract`로 잘못 적혀 있어서, 링커가 `subtract`의 정의를 찾지 못했습니다. 이름을 `subtract`로 고칩니다. `calc.c`가 자기 헤더를 포함하도록 `#include "calc.h"`도 추가하면, 원형과 정의의 반환형이나 매개변수가 다를 때 컴파일러가 알려 줍니다. `calc.h`와 `main.c`는 그대로입니다.

</details>

#### 12. LNK2005 고치기

아래 프로젝트를 빌드하면 `LNK2005 twice이(가) ... 이미 정의되어 있습니다.`가 납니다. 고쳐서 출력 예가 나오게 하세요.

**util.h**

```c
#pragma once

int twice(int n)
{
    return n * 2;
}

int triple(int n);
```

**util.c**

```c
#include "util.h"

int triple(int n)
{
    return n * 3;
}
```

**main.c**

```c
#include <stdio.h>
#include "util.h"

int main(void)
{
    printf("twice(5) = %d\n", twice(5));
    printf("triple(5) = %d\n", triple(5));
    return 0;
}
```

입력: 없음

출력 예:

```text
twice(5) = 10
triple(5) = 15
```

<details><summary>정답</summary>

**util.h**

```c
#pragma once

int twice(int n);
int triple(int n);
```

**util.c**

```c
#include "util.h"

int twice(int n)
{
    return n * 2;
}

int triple(int n)
{
    return n * 3;
}
```

`main.c`는 그대로입니다. `util.h`의 `twice` 정의가 `main.c`와 `util.c`에 각각 복사되어 정의가 두 개가 되었습니다. `#pragma once`는 한 `.c` 파일 안의 중복 포함만 막으므로 이 오류를 막지 못합니다. 헤더에는 원형만 두고 정의는 `util.c`로 옮깁니다.

</details>

#### 13. C2011 고치기

아래 프로젝트를 빌드하면 `main.c`에서 `C2011 'Color': 'struct' 형식 재정의`가 납니다. 헤더만 고쳐서 출력 예가 나오게 하세요.

**color.h**

```c
struct Color
{
    int r;
    int g;
    int b;
};
```

**palette.h**

```c
#include "color.h"

struct Color palette_get(int index);
```

**palette.c**

```c
#include "palette.h"

struct Color palette_get(int index)
{
    struct Color colors[3] = { { 255, 0, 0 }, { 0, 255, 0 }, { 0, 0, 255 } };
    return colors[index];
}
```

**main.c**

```c
#include <stdio.h>
#include "color.h"
#include "palette.h"

int main(void)
{
    struct Color c = palette_get(1);
    printf("(%d, %d, %d)\n", c.r, c.g, c.b);
    return 0;
}
```

입력: 없음

출력 예:

```text
(0, 255, 0)
```

<details><summary>정답</summary>

**color.h**

```c
#pragma once

struct Color
{
    int r;
    int g;
    int b;
};
```

**palette.h**

```c
#pragma once

#include "color.h"

struct Color palette_get(int index);
```

`main.c`는 `color.h`를 직접 한 번, `palette.h`를 통해 또 한 번 포함해서 `struct Color`가 두 번 나왔습니다. `color.h`에 `#pragma once`를 넣으면 두 번째 포함이 건너뛰어집니다. `palette.h`에도 넣어 두면 나중에 같은 문제가 생기지 않습니다. 인덱스 1은 두 번째 색 `{ 0, 255, 0 }`입니다.

</details>

#### 14. C1083 고치기

아래 `main.c`를 빌드하면 `C1083 포함 파일을 열 수 없습니다. 'calc.h': No such file or directory`가 납니다. `calc.h`와 `calc.c`는 `main.c`와 같은 프로젝트 폴더에 올바르게 있습니다. `main.c`를 고쳐서 출력 예가 나오게 하세요.

**calc.h**

```c
#pragma once

int multiply(int a, int b);
```

**calc.c**

```c
#include "calc.h"

int multiply(int a, int b)
{
    return a * b;
}
```

**main.c**

```c
#include <stdio.h>
#include <calc.h>

int main(void)
{
    printf("2 * 8 = %d\n", multiply(2, 8));
    return 0;
}
```

입력: 없음

출력 예:

```text
2 * 8 = 16
```

<details><summary>정답</summary>

**main.c**

```c
#include <stdio.h>
#include "calc.h"

int main(void)
{
    printf("2 * 8 = %d\n", multiply(2, 8));
    return 0;
}
```

`<calc.h>`는 표준 헤더 폴더에서만 찾으므로 프로젝트 폴더의 `calc.h`를 찾지 못합니다. 직접 만든 헤더는 큰따옴표로 포함합니다.

</details>

#### 15. 입력 모듈

`input.h`와 `input.c`에 정수 하나를 입력받아 돌려주는 `int read_int(void)`를 만드세요. `main.c`는 `read_int`를 세 번 호출해 받은 세 수의 합을 출력합니다. `main.c`에서는 `scanf`를 직접 호출하지 않습니다.

입력 예:

```text
1 2 3
```

출력 예:

```text
합: 6
```

<details><summary>정답</summary>

**input.h**

```c
#pragma once

int read_int(void);
```

**input.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "input.h"
#include <stdio.h>

int read_int(void)
{
    int n;
    scanf("%d", &n);
    return n;
}
```

**main.c**

```c
#include <stdio.h>
#include "input.h"

int main(void)
{
    int a = read_int();
    int b = read_int();
    int c = read_int();
    printf("합: %d\n", a + b + c);
    return 0;
}
```

`scanf`를 부르는 파일은 `input.c`이므로 `#define _CRT_SECURE_NO_WARNINGS`는 `input.c`에 적습니다. `main.c`에는 필요 없습니다.

</details>

### 보통

#### 16. 배열 도구 모듈

`arrutil.h`와 `arrutil.c`에 다음 세 함수를 만드세요. 배열은 바꾸지 않으므로 `const int *`로 받습니다.

- `void arr_print(const int *a, int n)`: 원소를 공백으로 구분해 한 줄에 출력합니다. 마지막 원소 뒤에는 공백 없이 줄을 바꿉니다.
- `int arr_sum(const int *a, int n)`: 합을 돌려줍니다.
- `int arr_max(const int *a, int n)`: 최댓값을 돌려줍니다.

`main.c`는 정수 5개를 입력받아 세 함수의 결과를 출력합니다.

입력 예:

```text
3 9 2 7 5
```

출력 예:

```text
3 9 2 7 5
합: 26
최댓값: 9
```

<details><summary>정답</summary>

**arrutil.h**

```c
#pragma once

void arr_print(const int *a, int n);
int arr_sum(const int *a, int n);
int arr_max(const int *a, int n);
```

**arrutil.c**

```c
#include "arrutil.h"
#include <stdio.h>

void arr_print(const int *a, int n)
{
    int i;
    for (i = 0; i < n; i++)
    {
        if (i > 0)
        {
            printf(" ");
        }
        printf("%d", a[i]);
    }
    printf("\n");
}

int arr_sum(const int *a, int n)
{
    int i;
    int sum = 0;
    for (i = 0; i < n; i++)
    {
        sum += a[i];
    }
    return sum;
}

int arr_max(const int *a, int n)
{
    int i;
    int max = a[0];
    for (i = 1; i < n; i++)
    {
        if (a[i] > max)
        {
            max = a[i];
        }
    }
    return max;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "arrutil.h"

int main(void)
{
    int a[5];
    int i;
    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }
    arr_print(a, 5);
    printf("합: %d\n", arr_sum(a, 5));
    printf("최댓값: %d\n", arr_max(a, 5));
    return 0;
}
```

함수는 배열의 길이를 알 수 없으므로 `n`으로 함께 받습니다. 3 + 9 + 2 + 7 + 5 = 26입니다.

</details>

#### 17. 문자열 도구 모듈

`strutil.h`와 `strutil.c`에 다음 세 함수를 만드세요. `string.h`의 함수는 쓰지 않습니다.

- `int str_length(const char *s)`: 문자열의 길이를 돌려줍니다.
- `int str_count(const char *s, char c)`: 문자 c가 몇 번 나오는지 돌려줍니다.
- `void str_upper(char *s)`: 소문자를 모두 대문자로 바꿉니다.

`main.c`는 단어 하나를 입력받아 길이, `a`의 개수, 대문자로 바꾼 단어를 출력합니다.

입력 예:

```text
banana
```

출력 예:

```text
길이: 6
a 개수: 3
대문자: BANANA
```

<details><summary>정답</summary>

**strutil.h**

```c
#pragma once

int str_length(const char *s);
int str_count(const char *s, char c);
void str_upper(char *s);
```

**strutil.c**

```c
#include "strutil.h"

int str_length(const char *s)
{
    int len = 0;
    while (s[len] != '\0')
    {
        len++;
    }
    return len;
}

int str_count(const char *s, char c)
{
    int count = 0;
    int i;
    for (i = 0; s[i] != '\0'; i++)
    {
        if (s[i] == c)
        {
            count++;
        }
    }
    return count;
}

void str_upper(char *s)
{
    int i;
    for (i = 0; s[i] != '\0'; i++)
    {
        if (s[i] >= 'a' && s[i] <= 'z')
        {
            s[i] = s[i] - 'a' + 'A';
        }
    }
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "strutil.h"

int main(void)
{
    char word[100];
    scanf("%s", word);
    printf("길이: %d\n", str_length(word));
    printf("a 개수: %d\n", str_count(word, 'a'));
    str_upper(word);
    printf("대문자: %s\n", word);
    return 0;
}
```

`str_upper`는 문자열을 바꾸므로 `const` 없이 `char *`로 받고, 나머지 두 함수는 읽기만 하므로 `const char *`로 받습니다. `a`의 개수는 대문자로 바꾸기 전에 세야 3이 나옵니다.

</details>

#### 18. 숨긴 합계 모듈

`counter.h`에 `void counter_add(int value);`, `int counter_get(void);`, `void counter_reset(void);`를 적으세요. `counter.c`에는 합계를 담는 `static int total = 0;`을 두고 세 함수를 정의합니다. `main.c`는 개수 n과 정수 n개를 입력받아 모두 `counter_add`로 더한 뒤 합계를 출력하고, `counter_reset` 뒤에 다시 합계를 출력합니다.

입력 예:

```text
4
10 20 30 40
```

출력 예:

```text
합계: 100
초기화 후: 0
```

<details><summary>정답</summary>

**counter.h**

```c
#pragma once

void counter_add(int value);
int counter_get(void);
void counter_reset(void);
```

**counter.c**

```c
#include "counter.h"

static int total = 0;

void counter_add(int value)
{
    total += value;
}

int counter_get(void)
{
    return total;
}

void counter_reset(void)
{
    total = 0;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "counter.h"

int main(void)
{
    int n, i, value;
    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &value);
        counter_add(value);
    }
    printf("합계: %d\n", counter_get());
    counter_reset();
    printf("초기화 후: %d\n", counter_get());
    return 0;
}
```

`total`은 `static` 전역 변수라서 `main.c`에서 직접 바꿀 수 없고, 헤더에 공개된 세 함수로만 다룹니다.

</details>

#### 19. 플레이어 모듈

`player.h`에 다음 구조체와 네 함수의 원형을 적고 `player.c`에 정의하세요.

```c
typedef struct
{
    char name[20];
    int hp;
    int max_hp;
} Player;
```

- `void player_init(Player *p, const char *name, int max_hp)`: 이름을 복사하고, hp와 max_hp를 max_hp로 정합니다.
- `void player_damage(Player *p, int damage)`: hp를 줄이되 0보다 작아지지 않게 합니다.
- `void player_heal(Player *p, int amount)`: hp를 늘리되 max_hp를 넘지 않게 합니다.
- `void player_print(const Player *p)`: `이름 HP 현재/최대`를 출력합니다.

`main.c`는 이름이 `용사`이고 최대 HP가 100인 플레이어를 만들어 출력하고, 35 피해, 20 회복, 120 피해를 차례로 주며 매번 출력합니다.

입력: 없음

출력 예:

```text
용사 HP 100/100
용사 HP 65/100
용사 HP 85/100
용사 HP 0/100
```

<details><summary>정답</summary>

**player.h**

```c
#pragma once

typedef struct
{
    char name[20];
    int hp;
    int max_hp;
} Player;

void player_init(Player *p, const char *name, int max_hp);
void player_damage(Player *p, int damage);
void player_heal(Player *p, int amount);
void player_print(const Player *p);
```

**player.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "player.h"
#include <stdio.h>
#include <string.h>

void player_init(Player *p, const char *name, int max_hp)
{
    strcpy(p->name, name);
    p->hp = max_hp;
    p->max_hp = max_hp;
}

void player_damage(Player *p, int damage)
{
    p->hp -= damage;
    if (p->hp < 0)
    {
        p->hp = 0;
    }
}

void player_heal(Player *p, int amount)
{
    p->hp += amount;
    if (p->hp > p->max_hp)
    {
        p->hp = p->max_hp;
    }
}

void player_print(const Player *p)
{
    printf("%s HP %d/%d\n", p->name, p->hp, p->max_hp);
}
```

**main.c**

```c
#include "player.h"

int main(void)
{
    Player hero;
    player_init(&hero, "용사", 100);
    player_print(&hero);
    player_damage(&hero, 35);
    player_print(&hero);
    player_heal(&hero, 20);
    player_print(&hero);
    player_damage(&hero, 120);
    player_print(&hero);
    return 0;
}
```

`strcpy`는 C4996이 나는 함수이므로 `player.c` 맨 위에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다. `main.c`는 `printf`도 직접 부르지 않으므로 `stdio.h`가 필요 없습니다. HP는 100 → 65 → 85 → -35가 되려다 0으로 맞춰집니다.

</details>

#### 20. 헤더가 헤더를 포함하기

`vec.h`와 `vec.c`, `body.h`와 `body.c`를 만드세요.

- `vec.h`: `struct Vec2 { int x; int y; };`와 두 벡터를 더해 돌려주는 `struct Vec2 vec_add(struct Vec2 a, struct Vec2 b);`
- `body.h`: 위치와 속도를 가진 `struct Body { struct Vec2 pos; struct Vec2 vel; };`, 위치에 속도를 더하는 `void body_step(struct Body *b);`, 위치를 `(x, y)`로 출력하는 `void body_print(const struct Body *b);`

`main.c`는 `body.h` 하나만 포함합니다. 위치 x, y와 속도 x, y를 입력받아, `body_step`과 `body_print`를 세 번 반복합니다.

입력 예:

```text
0 0 2 -1
```

출력 예:

```text
(2, -1)
(4, -2)
(6, -3)
```

<details><summary>정답</summary>

**vec.h**

```c
#pragma once

struct Vec2
{
    int x;
    int y;
};

struct Vec2 vec_add(struct Vec2 a, struct Vec2 b);
```

**vec.c**

```c
#include "vec.h"

struct Vec2 vec_add(struct Vec2 a, struct Vec2 b)
{
    struct Vec2 result;
    result.x = a.x + b.x;
    result.y = a.y + b.y;
    return result;
}
```

**body.h**

```c
#pragma once

#include "vec.h"

struct Body
{
    struct Vec2 pos;
    struct Vec2 vel;
};

void body_step(struct Body *b);
void body_print(const struct Body *b);
```

**body.c**

```c
#include "body.h"
#include <stdio.h>

void body_step(struct Body *b)
{
    b->pos = vec_add(b->pos, b->vel);
}

void body_print(const struct Body *b)
{
    printf("(%d, %d)\n", b->pos.x, b->pos.y);
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "body.h"

int main(void)
{
    struct Body b;
    int i;
    scanf("%d %d %d %d", &b.pos.x, &b.pos.y, &b.vel.x, &b.vel.y);
    for (i = 0; i < 3; i++)
    {
        body_step(&b);
        body_print(&b);
    }
    return 0;
}
```

`body.h`가 `struct Vec2`를 멤버로 쓰므로 `vec.h`를 직접 포함합니다. 그래서 `main.c`는 `vec.h`를 몰라도 `body.h` 하나로 `b.pos.x`까지 쓸 수 있습니다.

</details>

#### 21. 인벤토리 모듈

`inventory.h`에 `int inventory_add(const char *name);`과 `void inventory_print(void);`를 적으세요. `inventory.c`는 아이템 이름을 담는 `static char items[5][20];`과 개수 `static int count = 0;`을 두고 두 함수를 정의합니다.

- `inventory_add`: 자리가 있으면 이름을 복사해 넣고 1을, 5개가 이미 차 있으면 넣지 않고 0을 돌려줍니다.
- `inventory_print`: `번호. 이름` 모양으로 1번부터 출력합니다.

`main.c`는 아이템 이름 6개를 입력받아 차례로 넣고, 넣지 못한 아이템은 `가득 참: 이름`을 출력합니다. 마지막에 인벤토리를 출력합니다.

입력 예:

```text
검 방패 물약 활 갑옷 반지
```

출력 예:

```text
가득 참: 반지
1. 검
2. 방패
3. 물약
4. 활
5. 갑옷
```

<details><summary>정답</summary>

**inventory.h**

```c
#pragma once

int inventory_add(const char *name);
void inventory_print(void);
```

**inventory.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "inventory.h"
#include <stdio.h>
#include <string.h>

static char items[5][20];
static int count = 0;

int inventory_add(const char *name)
{
    if (count >= 5)
    {
        return 0;
    }
    strcpy(items[count], name);
    count++;
    return 1;
}

void inventory_print(void)
{
    int i;
    for (i = 0; i < count; i++)
    {
        printf("%d. %s\n", i + 1, items[i]);
    }
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "inventory.h"

int main(void)
{
    char name[20];
    int i;
    for (i = 0; i < 6; i++)
    {
        scanf("%s", name);
        if (!inventory_add(name))
        {
            printf("가득 참: %s\n", name);
        }
    }
    inventory_print();
    return 0;
}
```

`items`와 `count`는 `static`이라 `main.c`는 인벤토리 칸을 직접 건드릴 수 없습니다. 아이템은 `inventory_add`로만 들어가므로 5개를 넘게 넣는 실수가 생기지 않습니다. `strcpy`와 `scanf`를 쓰는 두 파일 모두 맨 위에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다.

</details>

#### 22. 한 파일 프로그램 나누기

아래는 한 파일로 된 성적 프로그램입니다. 계산 함수를 `score.h`와 `score.c`로 옮기고, `main.c`에는 `main`만 남기세요. 실행 결과는 같아야 합니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

double average3(int a, int b, int c)
{
    return (a + b + c) / 3.0;
}

char grade_of(double avg)
{
    if (avg >= 90)
    {
        return 'A';
    }
    if (avg >= 80)
    {
        return 'B';
    }
    if (avg >= 70)
    {
        return 'C';
    }
    return 'F';
}

int main(void)
{
    int a, b, c;
    double avg;
    scanf("%d %d %d", &a, &b, &c);
    avg = average3(a, b, c);
    printf("평균: %.2f\n", avg);
    printf("등급: %c\n", grade_of(avg));
    return 0;
}
```

입력 예:

```text
90 80 70
```

출력 예:

```text
평균: 80.00
등급: B
```

<details><summary>정답</summary>

**score.h**

```c
#pragma once

double average3(int a, int b, int c);
char grade_of(double avg);
```

**score.c**

```c
#include "score.h"

double average3(int a, int b, int c)
{
    return (a + b + c) / 3.0;
}

char grade_of(double avg)
{
    if (avg >= 90)
    {
        return 'A';
    }
    if (avg >= 80)
    {
        return 'B';
    }
    if (avg >= 70)
    {
        return 'C';
    }
    return 'F';
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "score.h"

int main(void)
{
    int a, b, c;
    double avg;
    scanf("%d %d %d", &a, &b, &c);
    avg = average3(a, b, c);
    printf("평균: %.2f\n", avg);
    printf("등급: %c\n", grade_of(avg));
    return 0;
}
```

나누는 순서는 다음과 같습니다. 함수 정의를 `score.c`로 옮기고, 그 머리에 세미콜론을 붙인 원형을 `score.h`에 적고, 두 `.c` 파일에 `#include "score.h"`를 넣습니다. `score.c`는 `scanf`와 `printf`를 쓰지 않으므로 `#define _CRT_SECURE_NO_WARNINGS`와 `stdio.h`가 필요 없습니다.

</details>

### 어려움

#### 23. 스택 모듈

나중에 넣은 값을 먼저 꺼내는 저장 공간을 **스택**이라고 합니다. 접시를 쌓고 맨 위부터 꺼내는 것과 같습니다. 다음 스택 모듈을 만드세요.

- `stack.h`: `int stack_push(int value);`, `int stack_pop(int *out);`
- `stack.c`: 값을 담는 `static int data[10];`과 들어 있는 개수 `static int top = 0;`
- `stack_push`: 자리가 있으면 맨 위에 넣고 1을, 10개가 차 있으면 0을 돌려줍니다.
- `stack_pop`: 비어 있지 않으면 맨 위 값을 꺼내 `*out`에 넣고 1을, 비어 있으면 0을 돌려줍니다.

`main.c`는 `quit`이 나올 때까지 명령을 입력받습니다. `push 값`이면 값을 넣고 실패하면 `가득 참`을 출력합니다. `pop`이면 꺼낸 값을 출력하고, 비어 있으면 `비어 있음`을 출력합니다.

입력 예:

```text
push 10
push 20
pop
push 30
pop
pop
pop
quit
```

출력 예:

```text
20
30
10
비어 있음
```

<details><summary>정답</summary>

**stack.h**

```c
#pragma once

int stack_push(int value);
int stack_pop(int *out);
```

**stack.c**

```c
#include "stack.h"

static int data[10];
static int top = 0;

int stack_push(int value)
{
    if (top >= 10)
    {
        return 0;
    }
    data[top] = value;
    top++;
    return 1;
}

int stack_pop(int *out)
{
    if (top == 0)
    {
        return 0;
    }
    top--;
    *out = data[top];
    return 1;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>
#include "stack.h"

int main(void)
{
    char cmd[10];
    int value;

    while (1)
    {
        scanf("%s", cmd);
        if (strcmp(cmd, "quit") == 0)
        {
            break;
        }
        if (strcmp(cmd, "push") == 0)
        {
            scanf("%d", &value);
            if (!stack_push(value))
            {
                printf("가득 참\n");
            }
        }
        else if (strcmp(cmd, "pop") == 0)
        {
            if (stack_pop(&value))
            {
                printf("%d\n", value);
            }
            else
            {
                printf("비어 있음\n");
            }
        }
    }
    return 0;
}
```

스택의 변화는 다음과 같습니다.

| 명령 | 스택(왼쪽이 바닥) | 출력 |
|---|---|---|
| `push 10` | 10 | |
| `push 20` | 10 20 | |
| `pop` | 10 | 20 |
| `push 30` | 10 30 | |
| `pop` | 10 | 30 |
| `pop` | (빔) | 10 |
| `pop` | (빔) | 비어 있음 |

`stack_pop`은 꺼낸 값과 성공 여부 두 가지를 알려 줘야 하므로, 값은 포인터 `out`으로 돌려주고 성공 여부는 `return`으로 돌려줍니다. `data`와 `top`은 `static`이라 `main.c`가 `top`을 엉뚱하게 바꿀 수 없습니다.

</details>

#### 24. 전투 모듈

다음 두 모듈과 `main.c`로 턴제 전투를 만드세요.

- `unit.h`: 이름(`char name[20]`), `hp`, `attack`을 가진 `typedef` 구조체 `Unit`, `void unit_init(Unit *u, const char *name, int hp, int attack);`, `int unit_attack(const Unit *attacker, Unit *target);`
- `unit_attack`: target의 hp를 attacker의 attack만큼 줄이고(0 아래로는 내려가지 않음) `이름의 공격! 상대 HP 이전 -> 이후`를 출력합니다. target의 hp가 0이 되면 1, 아니면 0을 돌려줍니다.
- `battle.h`: `unit.h`를 포함하고 `void battle_run(Unit *first, Unit *second);`를 선언합니다. `battle_run`은 first와 second가 번갈아 공격하다가 한쪽 hp가 0이 되면 `이름 승리!`를 출력하고 끝냅니다. first가 먼저 공격합니다.

`main.c`는 `battle.h`만 포함합니다. 용사의 hp와 공격력, 슬라임의 hp와 공격력을 입력받아 이름이 `용사`, `슬라임`인 두 유닛을 만들고 전투를 실행합니다.

입력 예:

```text
40 8 30 6
```

출력 예:

```text
용사의 공격! 슬라임 HP 30 -> 22
슬라임의 공격! 용사 HP 40 -> 34
용사의 공격! 슬라임 HP 22 -> 14
슬라임의 공격! 용사 HP 34 -> 28
용사의 공격! 슬라임 HP 14 -> 6
슬라임의 공격! 용사 HP 28 -> 22
용사의 공격! 슬라임 HP 6 -> 0
용사 승리!
```

<details><summary>정답</summary>

**unit.h**

```c
#pragma once

typedef struct
{
    char name[20];
    int hp;
    int attack;
} Unit;

void unit_init(Unit *u, const char *name, int hp, int attack);
int unit_attack(const Unit *attacker, Unit *target);
```

**unit.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "unit.h"
#include <stdio.h>
#include <string.h>

void unit_init(Unit *u, const char *name, int hp, int attack)
{
    strcpy(u->name, name);
    u->hp = hp;
    u->attack = attack;
}

int unit_attack(const Unit *attacker, Unit *target)
{
    int before = target->hp;
    target->hp -= attacker->attack;
    if (target->hp < 0)
    {
        target->hp = 0;
    }
    printf("%s의 공격! %s HP %d -> %d\n", attacker->name, target->name, before, target->hp);
    return target->hp == 0;
}
```

**battle.h**

```c
#pragma once

#include "unit.h"

void battle_run(Unit *first, Unit *second);
```

**battle.c**

```c
#include "battle.h"
#include <stdio.h>

void battle_run(Unit *first, Unit *second)
{
    while (1)
    {
        if (unit_attack(first, second))
        {
            printf("%s 승리!\n", first->name);
            return;
        }
        if (unit_attack(second, first))
        {
            printf("%s 승리!\n", second->name);
            return;
        }
    }
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "battle.h"

int main(void)
{
    Unit hero, slime;
    int hp1, atk1, hp2, atk2;
    scanf("%d %d %d %d", &hp1, &atk1, &hp2, &atk2);
    unit_init(&hero, "용사", hp1, atk1);
    unit_init(&slime, "슬라임", hp2, atk2);
    battle_run(&hero, &slime);
    return 0;
}
```

포함 관계는 `main.c → battle.h → unit.h` 한 방향입니다. `battle.h`가 `Unit`을 쓰므로 `unit.h`를 직접 포함하고, 그래서 `main.c`는 `battle.h` 하나로 `Unit`까지 쓸 수 있습니다. 슬라임의 HP는 8씩 30 → 22 → 14 → 6 → 0, 용사의 HP는 6씩 40 → 34 → 28 → 22로 줄어서, 용사의 네 번째 공격에서 전투가 끝납니다.

</details>

#### 25. 저장 모듈

다음 파일로 플레이어 정보를 파일에 저장하고 다시 불러오는 프로그램을 만드세요.

- `player.h`: 이름(`char name[20]`), `level`, `gold`를 가진 `typedef` 구조체 `Player`
- `save.h`: `player.h`를 포함하고 `int save_player(const char *path, const Player *p);`, `int load_player(const char *path, Player *p);`를 선언합니다.
- `save.c`: `save_player`는 파일을 `"w"`로 열어 `이름 레벨 골드`를 한 줄로 쓰고, `load_player`는 파일을 `"r"`로 열어 세 값을 읽습니다. 둘 다 파일을 열지 못하면 0, 성공하면 1을 돌려줍니다.

`main.c`는 이름(띄어쓰기 없는 영어), 레벨, 골드를 입력받아 `save.txt`에 저장하고 `저장 완료`를 출력합니다. 그다음 새 `Player` 변수에 `save.txt`를 불러와 내용을 출력합니다.

입력 예:

```text
Hero 5 300
```

출력 예:

```text
저장 완료
불러온 정보: Hero 레벨 5 골드 300
```

<details><summary>정답</summary>

**player.h**

```c
#pragma once

typedef struct
{
    char name[20];
    int level;
    int gold;
} Player;
```

**save.h**

```c
#pragma once

#include "player.h"

int save_player(const char *path, const Player *p);
int load_player(const char *path, Player *p);
```

**save.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include "save.h"
#include <stdio.h>

int save_player(const char *path, const Player *p)
{
    FILE *fp = fopen(path, "w");
    if (fp == NULL)
    {
        return 0;
    }
    fprintf(fp, "%s %d %d\n", p->name, p->level, p->gold);
    fclose(fp);
    return 1;
}

int load_player(const char *path, Player *p)
{
    FILE *fp = fopen(path, "r");
    if (fp == NULL)
    {
        return 0;
    }
    fscanf(fp, "%s %d %d", p->name, &p->level, &p->gold);
    fclose(fp);
    return 1;
}
```

**main.c**

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include "save.h"

int main(void)
{
    Player hero;
    Player loaded;

    scanf("%s %d %d", hero.name, &hero.level, &hero.gold);
    if (save_player("save.txt", &hero))
    {
        printf("저장 완료\n");
    }
    if (load_player("save.txt", &loaded))
    {
        printf("불러온 정보: %s 레벨 %d 골드 %d\n", loaded.name, loaded.level, loaded.gold);
    }
    return 0;
}
```

Visual Studio에서 실행하면 `save.txt`는 프로젝트 폴더에 생기고, 내용은 `Hero 5 300` 한 줄입니다. `fopen`, `fprintf`, `fscanf`는 모두 `save.c`에만 있으므로 파일을 다루는 방법을 바꾸고 싶을 때 `save.c`만 고치면 됩니다. `main.c`는 `save.h`를 포함하면서 `player.h`의 `Player`도 함께 받아 씁니다. `save.c`와 `main.c` 모두 C4996이 나는 함수(`fopen`, `fscanf`, `scanf`)를 부르므로 두 파일 모두 맨 위에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다.

</details>

---

[<< 이전 문서](./26-macro-preprocessor.md) / [다음 문서 >>](./28-console-text-rpg.md)

[상위 문서로 돌아가기](./README.md)
