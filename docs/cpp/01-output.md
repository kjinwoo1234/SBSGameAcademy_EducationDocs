# Chapter 01 출력

## 학습 목표

- C와 C++의 관계를 설명하고, C 코드가 `.cpp` 파일에서도 대부분 그대로 컴파일된다는 것을 확인할 수 있다.
- Visual Studio에서 C++ 콘솔 앱 프로젝트를 만들고 C++ 언어 표준을 C++17로 바꿀 수 있다.
- `#include <iostream>`과 `std::cout`, `<<`로 문자열, 정수, 실수, 문자를 형식 지정자 없이 출력할 수 있다.
- `\n`과 `endl`의 차이, `std::`와 `using namespace std;`의 뜻을 설명할 수 있다.
- `<iomanip>`의 `setw`, `left`, `right`, `setfill`, `fixed`, `setprecision`으로 `printf`의 폭, 정렬, 소수 자릿수 지정을 대신할 수 있다.
- `printf` 형식과 `cout` 조작자를 서로 바꿔 쓸 수 있다.

## 본문

### 01-1 C에서 C++로

C++는 C에 새 기능을 더해 만든 언어입니다. 1980년대 초에 비야네 스트롭스트룹이 C에 클래스라는 기능을 붙여 만들기 시작했고, 처음 이름도 "클래스가 있는 C"였습니다. 이름의 `++`는 C의 증가 연산자입니다. "C에서 한 단계 올라간 언어"라는 뜻입니다.

C에 더해진 것은 크게 네 가지입니다.

| 더해진 것 | 하는 일 |
|---|---|
| 클래스 | 데이터와 그 데이터를 다루는 함수를 한 덩어리로 묶는다 |
| 참조 | 포인터 없이 다른 변수를 가리키는 이름을 만든다 |
| 템플릿 | 자료형만 다른 같은 코드를 한 번만 쓴다 |
| 표준 라이브러리 | 문자열, 늘어나는 배열, 정렬 같은 기능을 미리 만들어 제공한다 |

C에서 배운 변수, 연산자, 조건문, 반복문, 배열, 함수, 포인터, 구조체는 C++에서도 같은 문법으로 씁니다. 달라지는 것은 "같은 일을 더 안전하고 짧게 하는 새 방법"이 생긴다는 점입니다. C에서 쓰던 방법과 C++에서 그 자리를 대신하는 방법을 표로 정리하면 다음과 같습니다. 오른쪽 열은 이 과정에서 그 내용을 다루는 장입니다.

| C에서 쓰던 것 | C++에서 쓰는 것 | 다루는 장 |
|---|---|---|
| `printf` | `cout` | Chapter 01 |
| `scanf` | `cin` | Chapter 02 |
| `#define` 상수 | `const`, `constexpr` | Chapter 02 |
| `char` 배열 문자열, `strcpy`, `strcmp` | `string` | Chapter 02, Chapter 07 |
| `(double)a` | `static_cast<double>(a)` | Chapter 03 |
| 배열 | `vector` | Chapter 06 |
| 포인터 매개변수 | 참조 매개변수 | Chapter 08 |
| `NULL` | `nullptr` | Chapter 09 |
| `malloc`, `free` | `new`, `delete`, 스마트 포인터 | Chapter 10 |
| 구조체와 그 구조체를 받는 함수 | 클래스 | Chapter 11 |
| `FILE *`, `fopen`, `fprintf` | `fstream` | Chapter 12 |

표의 왼쪽 열은 C++에서도 여전히 동작합니다. C++ 컴파일러는 C 코드의 대부분을 그대로 받아들이기 때문입니다. 그래서 C++는 한 번에 전부 바꾸지 않고, 아는 것 위에 새 방법을 하나씩 얹어 가며 익힙니다. 그 첫 번째가 `printf`를 대신하는 화면 출력입니다.

### 01-2 C++ 프로젝트 만들기

C 과정에서는 「빈 프로젝트」를 만들고 `main.c` 파일을 직접 추가했습니다. C++에서는 「콘솔 앱」 템플릿을 씁니다. 이 템플릿은 C++ 소스 파일 하나가 들어 있는 프로젝트를 만들어 줍니다.

**프로젝트 만들기**

1. Visual Studio를 실행하고 시작 화면에서 **새 프로젝트 만들기**를 누릅니다.
2. 위쪽의 언어 목록을 **C++**로 바꾸고, 목록에서 **콘솔 앱**을 고른 뒤 **다음**을 누릅니다.

   ![Visual Studio 새 프로젝트 만들기 창에서 언어를 C++로 두고 콘솔 앱 템플릿을 선택한 화면](./img/01-vs-new-console-app-cpp.png)

3. **프로젝트 이름**에 `CppStudy`를 입력하고 **위치**를 정합니다. 이름과 경로에는 한글과 띄어쓰기를 넣지 않습니다. 예를 들어 `C:\Study\CppStudy`처럼 정합니다.
4. **만들기**를 누릅니다. 프로젝트가 만들어지고 `CppStudy.cpp` 파일이 편집기에 열립니다.

   ![CppStudy.cpp가 편집기에 열리고 솔루션 탐색기에 CppStudy 프로젝트가 보이는 화면](./img/01-project-04-created.png)

5. `Ctrl + F5`를 눌러 디버그하지 않고 시작합니다. 콘솔 창에 `Hello World!`가 보이면 프로젝트가 제대로 만들어진 것입니다.

   ![콘솔 창에 Hello World!가 출력된 화면](./img/01-project-05-run.png)

**만들어진 코드**

`CppStudy.cpp`에는 프로그램이 이미 들어 있습니다. 주석 줄을 빼면 다음과 같습니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "Hello World!\n";
}
```

**실행 결과**

```text
Hello World!
```

`printf`가 있던 자리에 `std::cout <<`이 있습니다. 이 한 줄의 뜻은 01-5부터 차례로 다룹니다. `return 0;`이 없는 것도 눈에 띕니다. `main` 함수는 `return 0;`을 생략해도 0을 반환한 것으로 처리합니다. 이 과정의 예제는 생략하지 않고 적습니다.

이 과정의 예제는 모두 이 파일에 입력합니다. 예제를 실행할 때는 파일의 내용을 전부 지우고 예제 코드를 입력한 뒤 `Ctrl + F5`를 누릅니다. 본문에서는 이 파일을 **소스 파일**이라고 부릅니다.

**C 과정의 프로젝트와 비교**

| | C 과정 | C++ 과정 |
|---|---|---|
| 템플릿 | 빈 프로젝트 | 콘솔 앱 |
| 소스 파일 | 직접 추가한 `main.c` | 자동으로 만들어진 `CppStudy.cpp` |
| 확장자 | `.c` | `.cpp` |
| 컴파일러가 보는 언어 | C | C++ |

Visual Studio는 파일의 확장자를 보고 어떤 언어로 컴파일할지 정합니다. `.c` 파일은 C 문법으로, `.cpp` 파일은 C++ 문법으로 컴파일합니다. 같은 `std::cout` 코드를 `main.c`에 넣으면 C 컴파일러가 알아듣지 못해 오류가 납니다. C++ 코드는 반드시 `.cpp` 파일에 적습니다.

### 01-3 C++17로 설정하기

C++는 몇 년마다 문법과 기능이 더해진 새 **언어 표준**이 나옵니다. 표준은 나온 해를 붙여 C++98, C++11, C++14, C++17, C++20, C++23처럼 부릅니다. 컴파일러는 프로젝트에 설정된 표준까지의 문법만 받아들입니다.

이 과정은 **C++17**을 기준으로 합니다. 뒤의 장에서 C++17에 들어온 문법을 쓰기 때문에, 프로젝트의 언어 표준이 그보다 낮게 설정되어 있으면 그 문법에서 컴파일 오류가 납니다. 프로젝트를 만든 직후에 다음 순서로 설정합니다.

**언어 표준 바꾸기**

1. 솔루션 탐색기에서 프로젝트 이름 `CppStudy`를 한 번 눌러 선택합니다. 맨 위의 「솔루션 'CppStudy'」가 아니라 그 아래의 프로젝트를 고릅니다.
2. 메뉴에서 **프로젝트 → 속성**을 누릅니다. 속성 페이지 창이 열립니다.

   ![프로젝트 메뉴에서 속성을 고르는 화면](./img/01-std-01-project-menu.png)

3. 창 맨 위의 **구성**을 「모든 구성」으로, **플랫폼**을 「x64」로 바꿉니다.
4. 왼쪽 목록에서 **구성 속성 → 일반**을 고릅니다.
5. 오른쪽 목록에서 **C++ 언어 표준** 항목을 누르고, 펼쳐지는 목록에서 「ISO C++17 표준(/std:c++17)」을 고릅니다.

   ![속성 페이지의 C++ 언어 표준에서 ISO C++17 표준을 고른 화면](./img/01-std-02-cpp17.png)

6. **확인**을 눌러 창을 닫습니다.
7. Visual Studio 위쪽 도구 모음의 솔루션 플랫폼 칸이 `x64`인지 확인합니다. `x86`으로 되어 있으면 목록을 펼쳐 `x64`로 바꿉니다.

   ![도구 모음의 솔루션 플랫폼이 x64인 화면](./img/01-std-03-x64.png)

각 설정의 뜻은 다음과 같습니다.

| 설정 | 값 | 이유 |
|---|---|---|
| 구성 | 모든 구성 | Debug와 Release 두 구성에 같은 표준을 적용한다 |
| 플랫폼 | x64 | 이 과정은 64비트 프로그램을 기준으로 한다. 포인터 크기가 8바이트다 |
| C++ 언어 표준 | ISO C++17 표준(/std:c++17) | 뒤의 장에서 C++17 문법을 쓴다 |

괄호 안의 `/std:c++17`은 Visual Studio가 컴파일러에 넘기는 옵션의 이름입니다.

이 설정은 프로젝트마다 따로 저장됩니다. 새 프로젝트를 만들면 그 프로젝트에서 같은 순서로 다시 설정합니다. 설정이 제대로 되었는지 프로그램으로 확인하는 방법은 01-8에 있습니다.

### 01-4 C 코드를 C++로 컴파일하기

C 과정에서 쓰던 코드가 `.cpp` 파일에서도 동작하는지 확인합니다. 소스 파일의 내용을 전부 지우고 다음 C 코드를 그대로 입력한 뒤 실행합니다.

```cpp
#include <stdio.h>

int main(void)
{
    int hp = 120;
    int attack = 15;

    printf("HP: %d\n", hp);
    printf("공격력: %d\n", attack);
    return 0;
}
```

**실행 결과**

```text
HP: 120
공격력: 15
```

한 글자도 고치지 않았는데 빌드되고 실행됩니다. `#include <stdio.h>`, `printf`, `%d`, `\n` 모두 C++ 컴파일러가 그대로 받아들입니다.

**C 헤더의 C++ 이름**

C++에는 C 헤더마다 C++식 이름이 하나씩 더 있습니다. 끝의 `.h`를 떼고 앞에 `c`를 붙인 이름입니다. `stdio.h`는 `cstdio`가 됩니다.

```cpp
#include <cstdio>

int main()
{
    int hp = 120;
    int attack = 15;

    printf("HP: %d\n", hp);
    printf("공격력: %d\n", attack);
    return 0;
}
```

**실행 결과**

```text
HP: 120
공격력: 15
```

결과는 같습니다. 바뀐 곳은 두 군데입니다.

- `#include <stdio.h>`가 `#include <cstdio>`가 되었습니다. 들어 있는 함수는 같습니다.
- `int main(void)`가 `int main()`이 되었습니다. C++에서는 빈 괄호가 "매개변수 없음"을 뜻하므로 `void`를 적지 않습니다. 두 표기의 차이는 Chapter 08에서 다룹니다.

C 과정에서 쓴 헤더의 C++ 이름은 다음과 같습니다.

| C 헤더 | C++ 이름 | 들어 있는 것 |
|---|---|---|
| `<stdio.h>` | `<cstdio>` | `printf`, `scanf`, `fopen` |
| `<stdlib.h>` | `<cstdlib>` | `malloc`, `free`, `rand`, `srand` |
| `<string.h>` | `<cstring>` | `strlen`, `strcpy`, `strcmp` |
| `<math.h>` | `<cmath>` | `sqrt`, `pow` |
| `<time.h>` | `<ctime>` | `time` |

C++ 코드에서는 오른쪽 이름을 씁니다. C++의 헤더 이름에는 `<iostream>`처럼 `.h`가 붙지 않는데, C에서 온 헤더도 같은 모양으로 맞춘 것입니다.

**함수와 반복문, 구조체도 그대로**

출력만 되는 것이 아닙니다. C 과정에서 배운 구조체, 함수, 배열, 반복문을 모두 쓴 프로그램도 그대로 빌드됩니다.

```cpp
#include <cstdio>

struct Monster
{
    const char *name;
    int hp;
    int attack;
};

void PrintMonster(const struct Monster *m)
{
    printf("%-8s HP %3d  공격력 %2d\n", m->name, m->hp, m->attack);
}

int main()
{
    struct Monster monsters[3] = {
        { "Slime", 30, 5 },
        { "Goblin", 45, 8 },
        { "Orc", 80, 12 }
    };

    for (int i = 0; i < 3; i++)
    {
        PrintMonster(&monsters[i]);
    }
    return 0;
}
```

**실행 결과**

```text
Slime    HP  30  공격력  5
Goblin   HP  45  공격력  8
Orc      HP  80  공격력 12
```

구조체 정의, 포인터 매개변수, `->`, 배열 초기화, `for`, `%-8s`와 `%3d`가 C에서와 똑같이 동작합니다.

"대부분"이라고 한 까닭은 드물게 C++에서 막히는 C 코드가 있기 때문입니다. 예를 들어 C++에는 `new`, `class`, `delete` 같은 예약어가 더 있어서 이 단어들은 변수 이름으로 쓸 수 없습니다. 이런 차이는 해당 문법을 다루는 장에서 하나씩 짚습니다.

C에서 익힌 것은 C++에서도 유효합니다. 이 과정은 그 위에서 `printf`를 `cout`으로, `char` 배열을 `string`으로, 하나씩 C++의 방법으로 바꿔 갑니다.

### 01-5 `#include <iostream>`과 `std::cout`

C++의 방법으로 화면에 글자를 출력합니다. 소스 파일의 내용을 지우고 다음 코드를 입력합니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "게임을 시작합니다.";
    return 0;
}
```
**실행 결과**

```text
게임을 시작합니다.
```

![콘솔 창에 게임을 시작합니다.가 출력된 화면](./img/01-first-02-run.png)

C로 쓴 같은 프로그램과 나란히 놓으면 바뀐 곳이 두 줄입니다.

| | C | C++ |
|---|---|---|
| 헤더 | `#include <stdio.h>` | `#include <iostream>` |
| 출력 | `printf("게임을 시작합니다.");` | `std::cout << "게임을 시작합니다.";` |

**`#include <iostream>`**

`<iostream>`은 C++의 입출력 기능이 들어 있는 헤더입니다. 이름은 input/output stream을 줄인 것입니다. `printf`를 쓰려면 `<stdio.h>`를 포함했듯이, `cout`을 쓰려면 `<iostream>`을 포함합니다.

**`cout`**

`cout`은 콘솔 창으로 이어진 **출력 스트림**입니다. **스트림**은 데이터가 한 방향으로 차례차례 흘러가는 통로입니다. `cout`에 값을 넣으면 그 값이 통로를 따라 흘러가 콘솔 창에 글자로 나타납니다. 이름은 console output을 줄인 것이고 "씨아웃"이라고 읽습니다.

`printf`는 함수였지만 `cout`은 함수가 아닙니다. 그래서 뒤에 괄호를 붙여 호출하지 않습니다. `cout`은 `<iostream>`이 미리 만들어 둔 출력 도구의 이름입니다.

**`<<`**

`<<`는 오른쪽의 값을 왼쪽의 스트림에 넣는 연산자입니다. 이름은 **스트림 삽입 연산자**입니다. 기호의 모양이 값이 흘러가는 방향을 보여 줍니다.

```text
std::cout  <<  "게임을 시작합니다."
    ▲                  │
    └──────────────────┘
      오른쪽 값이 왼쪽 스트림으로 들어감
```

값이 화면에 닿기까지의 길은 다음과 같습니다.

```text
"게임을 시작합니다."  ──  <<  ──▶  cout  ──────▶  콘솔 창
       값                        출력 스트림          화면
```

C에서 `<<`는 비트를 왼쪽으로 미는 시프트 연산자였습니다. C++에서도 정수끼리 쓰면 여전히 시프트입니다. 왼쪽에 `cout`이 오면 같은 기호가 "출력"이라는 다른 일을 하도록 `<iostream>`이 정해 두었습니다.

**`std::`**

`std`는 C++ 표준 라이브러리의 이름들이 들어 있는 **네임스페이스**입니다. 네임스페이스는 이름들을 묶어 두는 구역이고, 구역마다 이름이 붙어 있습니다. standard를 줄인 `std`가 표준 라이브러리 구역의 이름입니다.

구역을 나누는 까닭은 이름이 겹치는 것을 막기 위해서입니다. 한 학교에 Arin이 두 명 있으면 "1반 Arin", "2반 Arin"이라고 반 이름을 붙여 부릅니다. 표준 라이브러리에는 이름이 수천 개 있어서, 내가 만든 함수나 변수 이름이 그 가운데 하나와 겹치기 쉽습니다. 표준 라이브러리의 이름을 모두 `std` 구역에 넣어 두면 겹치더라도 서로 구분됩니다.

`::`는 **범위 지정 연산자**입니다. `구역이름::이름`의 모양으로 써서 "이 구역 안의 이 이름"을 가리킵니다.

```text
std :: cout
 │   │   └─ 찾을 이름
 │   └───── 범위 지정 연산자: "~안의"
 └───────── 네임스페이스 이름: 표준 라이브러리 구역
```

`std::cout`은 "`std` 안의 `cout`"이라고 읽습니다. 네임스페이스를 직접 만드는 방법은 Chapter 24에서 다룹니다.

**`std::`를 빼면**

`std::`를 빼고 `cout`만 적으면 컴파일러는 `cout`이라는 이름을 찾지 못합니다.

```cpp
#include <iostream>

int main()
{
    cout << "게임을 시작합니다.";
    return 0;
}
```

빌드하면 오류 목록에 다음 오류가 나옵니다.

```text
error C2065: 'cout': 선언되지 않은 식별자입니다.
```

![오류 목록 창에 C2065 'cout' 오류가 표시된 화면](./img/01-first-01-c2065.png)

"선언되지 않은 식별자"는 "이런 이름을 모른다"는 뜻입니다. `cout`은 `std` 구역 안에 있는데 구역 이름 없이 불렀기 때문에 찾지 못한 것입니다. `std::cout`으로 고치면 해결됩니다.

**`#include <iostream>`을 빼면**

반대로 `std::`는 붙였지만 `#include <iostream>`을 빠뜨리면 다음과 같습니다.

```cpp
int main()
{
    std::cout << "게임을 시작합니다.";
    return 0;
}
```

```text
error C2039: 'cout': 'std'의 멤버가 아닙니다.
error C2065: 'cout': 선언되지 않은 식별자입니다.
```

첫 번째 오류는 "`std` 구역 안에 `cout`이라는 이름이 없다"는 뜻입니다. `cout`을 `std` 구역에 넣어 주는 것이 `<iostream>` 헤더인데, 그 헤더를 포함하지 않았기 때문입니다. 맨 위에 `#include <iostream>`을 적으면 두 오류가 함께 사라집니다.

| 오류 | 원인 | 고치는 법 |
|---|---|---|
| C2065 `'cout': 선언되지 않은 식별자입니다.` | `std::`를 붙이지 않았다 | `std::cout`으로 쓴다 |
| C2039 `'cout': 'std'의 멤버가 아닙니다.` | `#include <iostream>`이 없다 | 맨 위에 `#include <iostream>`을 적는다 |

### 01-6 줄바꿈: `\n`과 `endl`

`cout`은 `printf`처럼 줄을 자동으로 바꾸지 않습니다. 출력문을 두 번 쓰면 두 문장이 한 줄에 붙어 나옵니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "게임을 시작합니다.";
    std::cout << "용사 Arin이 마을에 도착했습니다.";
    return 0;
}
```

**실행 결과**

```text
게임을 시작합니다.용사 Arin이 마을에 도착했습니다.
```

**`\n`으로 줄 바꾸기**

C에서 쓰던 이스케이프 문자 `\n`을 문자열 안에 넣으면 그 자리에서 줄이 바뀝니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "게임을 시작합니다.\n";
    std::cout << "용사 Arin이 마을에 도착했습니다.\n";
    return 0;
}
```

**실행 결과**

```text
게임을 시작합니다.
용사 Arin이 마을에 도착했습니다.
```

`\n`은 문자열 안 어디에나 넣을 수 있으므로 출력문 하나로 여러 줄을 출력할 수 있습니다. `\t`, `\"`, `\\` 같은 다른 이스케이프 문자도 C에서와 똑같이 동작합니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "이름\tArin\n직업\t전사\n";
    std::cout << "Arin: \"출발!\"\n";
    return 0;
}
```

**실행 결과**

```text
이름	Arin
직업	전사
Arin: "출발!"
```

- 첫 출력문에는 `\n`이 두 개 있어서 두 줄이 출력됩니다.
- `\t`는 탭 간격만큼 띄우고, `\"`는 큰따옴표 글자를 출력합니다.

**`endl`로 줄 바꾸기**

C++에는 줄을 바꾸는 방법이 하나 더 있습니다. `cout`에 `std::endl`을 넣는 것입니다. 이름은 end line을 줄인 것입니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "게임을 시작합니다.";
    std::cout << std::endl;
    std::cout << "용사 Arin이 마을에 도착했습니다.";
    std::cout << std::endl;
    return 0;
}
```

**실행 결과**

```text
게임을 시작합니다.
용사 Arin이 마을에 도착했습니다.
```

`std::endl`은 문자열이 아니므로 따옴표 없이 적습니다. `endl`도 `cout`과 마찬가지로 `std` 구역 안의 이름이라서 `std::`를 붙입니다.

`endl`처럼 스트림에 `<<`로 넣어서 스트림에게 어떤 동작을 시키거나 출력 방식을 바꾸는 것을 **조작자**라고 합니다. 문자열이나 숫자는 넣으면 그대로 화면에 나오지만, 조작자는 넣으면 스트림이 정해진 동작을 합니다.

**`\n`과 `endl`의 차이**

`endl`은 두 가지 일을 합니다.

1. 줄바꿈 문자 `\n`을 출력한다.
2. 출력 버퍼를 비운다.

**출력 버퍼**는 화면으로 보낼 글자를 잠시 모아 두는 임시 공간입니다. C 과정에서 `scanf`가 읽기 전에 키보드 입력이 입력 버퍼에 모였던 것처럼, 출력도 글자를 한 자씩 바로 화면에 보내지 않고 버퍼에 모았다가 한꺼번에 보냅니다. 모인 글자를 실제로 화면에 내보내는 것을 "버퍼를 비운다"고 합니다.

```text
"\n"         : 버퍼에 줄바꿈 문자를 넣는다
std::endl    : 버퍼에 줄바꿈 문자를 넣는다 + 버퍼의 내용을 지금 화면으로 내보낸다
```

| | `"\n"` | `std::endl` |
|---|---|---|
| 종류 | 문자열 안의 이스케이프 문자 | 조작자 |
| 줄바꿈 | 한다 | 한다 |
| 버퍼 비우기 | 하지 않는다 | 한다 |
| 쓰는 자리 | 문자열 안 어디든 | `<<` 뒤에 따로 |

프로그램이 정상으로 끝나면 버퍼에 남은 내용은 모두 화면에 나오므로, 지금 만드는 프로그램에서는 화면에 보이는 결과가 같습니다. 차이는 속도에서 납니다. `endl`은 쓸 때마다 버퍼를 비우기 때문에 수만 줄을 출력하는 프로그램에서는 `\n`보다 느립니다. 몇 줄에서 몇백 줄을 출력하는 프로그램에서는 차이를 느낄 수 없습니다.

이 과정의 예제는 다음 규칙으로 씁니다.

- 출력문의 끝에서 줄을 바꿀 때는 `endl`을 쓴다.
- 출력문 하나로 여러 줄을 출력할 때는 문자열 안에 `\n`을 쓴다.

두 방법을 함께 쓴 상태 출력입니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "[상태]\n이름: Arin\nHP: 120\n공격력: 15";
    std::cout << std::endl;
    std::cout << std::endl;
    std::cout << "[장비]\n무기: Sword";
    std::cout << std::endl;
    return 0;
}
```

**실행 결과**

```text
[상태]
이름: Arin
HP: 120
공격력: 15

[장비]
무기: Sword
```

- 첫 출력문은 `\n` 세 개로 네 줄을 출력합니다. 마지막 줄 `공격력: 15` 뒤에는 `\n`이 없습니다.
- 그 뒤의 첫 번째 `std::endl`이 `공격력: 15` 줄을 끝내고, 두 번째 `std::endl`이 빈 줄을 하나 만듭니다.

### 01-7 `<<` 이어 쓰기

01-6의 예제는 문자열을 출력하는 문장과 `endl`을 출력하는 문장을 따로 썼습니다. `<<`는 한 문장 안에서 여러 번 이어 쓸 수 있습니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "게임을 시작합니다." << std::endl;
    std::cout << "HP: " << 120 << std::endl;
    std::cout << "공격력: " << 15 << std::endl;
    return 0;
}
```

**실행 결과**

```text
게임을 시작합니다.
HP: 120
공격력: 15
```

- 첫 줄은 문자열과 `endl`을 한 문장에 이어 썼습니다.
- 둘째 줄은 문자열 `"HP: "`, 정수 `120`, `endl` 세 개를 이어 썼습니다. 숫자는 따옴표 없이 그대로 적습니다.

**왼쪽부터 차례로**

이어 쓴 `<<`는 왼쪽부터 하나씩 실행됩니다. `std::cout << "HP: "`가 문자열을 출력하고 나면 그 식의 결과가 다시 `std::cout`입니다. 그 결과에 다음 `<<`가 이어집니다.

```text
std::cout << "HP: " << 120 << std::endl;

① std::cout << "HP: "     "HP: " 출력, 결과는 std::cout
② std::cout << 120        "120" 출력,  결과는 std::cout
③ std::cout << std::endl  줄바꿈,      결과는 std::cout
```

`1 + 2 + 3`이 `(1 + 2) + 3`으로 계산되는 것과 같습니다. 화면에는 적은 순서대로 왼쪽부터 나옵니다.

**C 대응**

C에서는 문자열 안에 `%d`로 자리를 잡고 값을 뒤에 따로 적었습니다. C++에서는 출력할 것을 나오는 순서대로 `<<`로 잇습니다.

```c
printf("HP: %d\n", 120);
printf("%d / %d\n", 80, 120);
```

```cpp
std::cout << "HP: " << 120 << std::endl;
std::cout << 80 << " / " << 120 << std::endl;
```

| | C | C++ |
|---|---|---|
| 값이 들어갈 자리 | 문자열 안의 `%d` | `<<`와 `<<` 사이 |
| 값을 적는 곳 | 문자열 뒤, 쉼표로 구분 | 출력될 순서 그 자리 |
| 값의 개수와 자리 개수 맞추기 | 직접 세어 맞춘다 | 맞출 것이 없다 |

**띄어쓰기는 넣은 만큼만**

`cout`은 `<<`로 이은 조각 사이에 공백을 넣지 않습니다. 조각들은 빈틈없이 붙어서 나옵니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "HP:" << 120 << std::endl;
    std::cout << 1 << 2 << 3 << std::endl;
    std::cout << 1 << " " << 2 << " " << 3 << std::endl;
    return 0;
}
```

**실행 결과**

```text
HP:120
123
1 2 3
```

- `1 << 2 << 3`은 숫자 세 개를 붙여 `123`으로 출력합니다. 123이라는 수가 아니라 1, 2, 3이 붙은 것입니다.
- 띄우려면 `" "`처럼 공백이 든 문자열을 사이에 넣거나, `"HP: "`처럼 문자열 끝에 공백을 넣습니다.

**여러 줄로 나눠 쓰기**

출력문이 길어지면 `<<` 앞에서 줄을 바꿔 여러 줄로 나눠 씁니다. C++에서도 문장은 `;`에서 끝나므로, `;`가 나올 때까지는 한 문장입니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "이름: " << "Arin" << std::endl
              << "HP: " << 120 << " / " << 120 << std::endl
              << "공격력: " << 15 << std::endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin
HP: 120 / 120
공격력: 15
```

세 줄에 걸쳐 있지만 `;`는 맨 끝에 하나뿐이고 `std::cout`도 맨 앞에 한 번만 나옵니다. 둘째 줄과 셋째 줄은 `<<`로 시작합니다.

**자주 하는 실수: `>>`로 쓰기**

`<<`의 방향을 반대로 적는 실수입니다.

```cpp
#include <iostream>

int main()
{
    std::cout >> "HP: " >> 120 >> std::endl;
    return 0;
}
```

```text
error C2676: 이항 '>>': 'std::ostream'이(가) 이 연산자를 정의하지 않거나 미리 정의된 연산자에 허용되는 형식으로의 변환을 정의하지 않습니다.
```

메시지의 `std::ostream`은 `cout`의 자료형 이름입니다. "`cout`에는 `>>` 연산자가 없다"는 뜻입니다. 이 오류 아래에는 `note:`로 시작하는 긴 줄이 여러 개 따라 나오는데, 맨 위의 `error` 줄만 읽으면 됩니다. 값이 `cout` 쪽으로 들어가도록 `<<`로 고칩니다.

**자주 하는 실수: `<<` 빠뜨리기**

조각 사이의 `<<`를 하나 빠뜨린 경우입니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "HP: " 120 << std::endl;
    return 0;
}
```

```text
error C2143: 구문 오류: ';'이(가) '상수' 앞에 없습니다.
```

컴파일러는 `"HP: "`까지 읽고 문장이 끝날 것으로 보았는데 `;` 없이 상수 `120`이 나왔다고 알립니다. 실제로 빠진 것은 `;`가 아니라 `"HP: "`와 `120` 사이의 `<<`입니다. 이 오류 아래에 C2563, C2568 오류가 따라 나오는데, `<<`를 넣으면 함께 사라집니다.

숫자가 아니라 변수 앞에서 `<<`를 빠뜨리면 오류 번호와 문구가 조금 달라집니다. `std::cout << "HP: " hp << std::endl;`은 다음 오류가 납니다.

```text
error C2146: 구문 오류: ';'이(가) 'hp' 식별자 앞에 없습니다.
```

두 오류 모두 메시지에 나온 것의 바로 앞에 `<<`가 있는지 보면 됩니다.

### 01-8 형식 지정자가 없는 출력

`printf`는 값의 자료형에 맞는 형식 지정자를 직접 골라 적어야 했습니다. `cout`은 `<<` 오른쪽에 온 값의 자료형을 컴파일러가 보고 알맞은 모양으로 출력합니다. 자료형이 달라도 쓰는 방법은 `<<` 하나입니다.

```cpp
#include <iostream>

int main()
{
    const char* name = "Arin";
    int level = 5;
    int hp = 120;
    double critRate = 0.25;
    char grade = 'A';

    std::cout << "이름: " << name << std::endl;
    std::cout << "레벨: " << level << std::endl;
    std::cout << "HP: " << hp << std::endl;
    std::cout << "치명타 확률: " << critRate << std::endl;
    std::cout << "등급: " << grade << std::endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin
레벨: 5
HP: 120
치명타 확률: 0.25
등급: A
```

- `const char*` 변수 `name`은 가리키는 문자열이 출력됩니다. `%s`가 하던 일입니다.
- `int`는 10진수로, `double`은 소수로, `char`는 글자로 출력됩니다.
- 다섯 줄 모두 `<< 변수`의 모양이 같습니다.

`const char* name`은 C 과정에서 `const char *name`으로 쓰던 선언입니다. `*`의 띄어쓰기는 뜻에 영향을 주지 않으며, 이 과정에서는 `*`를 자료형 쪽에 붙여 씁니다.

**C 대응**

같은 출력을 `printf`로 쓰면 줄마다 형식 지정자가 다릅니다.

```c
printf("이름: %s\n", name);
printf("레벨: %d\n", level);
printf("HP: %d\n", hp);
printf("치명타 확률: %f\n", critRate);
printf("등급: %c\n", grade);
```

| 자료형 | `printf` | `cout` |
|---|---|---|
| `int` | `%d` | 적을 것 없음 |
| `unsigned int` | `%u` | 적을 것 없음 |
| `long long` | `%lld` | 적을 것 없음 |
| `double`, `float` | `%f` | 적을 것 없음 |
| `char` | `%c` | 적을 것 없음 |
| 문자열 | `%s` | 적을 것 없음 |

**형식 지정자를 잘못 고르는 실수가 없다**

`printf`에서는 형식 지정자와 값의 자료형이 어긋나면 엉뚱한 값이 나왔습니다.

```cpp
#include <cstdio>

int main()
{
    double rate = 3.5;

    printf("%d\n", rate);
    return 0;
}
```

**실행 결과**

```text
0
```

빌드할 때 다음 경고가 나오지만 프로그램은 만들어지고, 3.5 대신 0이 출력됩니다.

```text
warning C4477: 'printf' : 서식 문자열 '%d'에 'int' 형식의 인수가 필요하지만 variadic 인수 1의 형식이 'double'입니다.
```

`cout`에는 형식 지정자가 없으므로 이 실수를 할 방법이 없습니다.

```cpp
#include <iostream>

int main()
{
    double rate = 3.5;

    std::cout << rate << std::endl;
    return 0;
}
```

**실행 결과**

```text
3.5
```

**자료형이 출력 모양을 정한다**

같은 수 65라도 `int`에 들어 있으면 숫자로, `char`에 들어 있으면 글자로 출력됩니다. C에서는 `%d`와 `%c` 가운데 무엇을 쓰느냐가 모양을 정했고, C++에서는 변수의 자료형이 정합니다.

```cpp
#include <iostream>

int main()
{
    int code = 65;
    char letter = 65;
    long long gold = 9000000000;
    unsigned int count = 4000000000;

    std::cout << code << std::endl;
    std::cout << letter << std::endl;
    std::cout << 'B' << std::endl;
    std::cout << "B" << std::endl;
    std::cout << gold << std::endl;
    std::cout << count << std::endl;
    return 0;
}
```

**실행 결과**

```text
65
A
B
B
9000000000
4000000000
```

- `code`와 `letter`에는 같은 65가 들어 있지만 `int`는 `65`로, `char`는 아스키 코드 65번 글자 `A`로 나옵니다.
- 문자 `'B'`와 문자열 `"B"`는 화면에 똑같이 보입니다.
- `long long`과 `unsigned int`도 `%lld`, `%u` 없이 제 값이 나옵니다.

**실수의 기본 출력 모양**

`printf`의 `%f`는 언제나 소수점 아래 여섯 자리를 출력했습니다. `cout`의 기본 모양은 다릅니다.

```cpp
#include <cstdio>
#include <iostream>

int main()
{
    printf("%f\n", 0.25);
    printf("%f\n", 3.0);
    printf("\n");

    std::cout << 0.25 << std::endl;
    std::cout << 3.0 << std::endl;
    std::cout << 87.5 << std::endl;
    std::cout << 3.14159265 << std::endl;
    std::cout << 1234567.0 << std::endl;
    return 0;
}
```

**실행 결과**

```text
0.250000
3.000000

0.25
3
87.5
3.14159
1.23457e+06
```

`cout`은 실수를 다음 규칙으로 출력합니다.

- 유효 숫자를 여섯 자리까지만 출력합니다. **유효 숫자**는 맨 앞의 0을 빼고 센 숫자의 개수입니다. `3.14159265`는 앞에서 여섯 자리인 `3.14159`까지만 나옵니다.
- 끝에 붙는 쓸모없는 0은 출력하지 않습니다. `0.25`는 `0.250000`이 아니라 `0.25`로, `3.0`은 소수점까지 떼고 `3`으로 나옵니다.
- 여섯 자리로 나타낼 수 없는 큰 수는 지수 표기로 바뀝니다. `1.23457e+06`은 1.23457 × 10⁶, 곧 약 1234570이라는 뜻입니다.

`3.0`이 `3`으로 나오면 정수와 구분되지 않고, 큰 수가 지수 표기로 나오면 읽기 어렵습니다. 소수 자릿수를 원하는 대로 정하는 방법은 01-13에서 다룹니다.

**언어 표준 설정 확인하기**

정수를 출력할 수 있게 되었으므로 01-3의 설정이 적용되었는지 확인할 수 있습니다. C 과정에서 `__FILE__`, `__LINE__`처럼 컴파일러가 미리 정의해 둔 매크로를 썼습니다. Visual Studio의 C++ 컴파일러에는 지금 적용된 언어 표준을 숫자로 알려 주는 매크로 `_MSVC_LANG`이 있습니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "언어 표준: " << _MSVC_LANG << std::endl;
    return 0;
}
```

**실행 결과**

```text
언어 표준: 201703
```

| 출력 | 적용된 언어 표준 |
|---|---|
| `201402` | C++14 |
| `201703` | C++17 |
| `202002` | C++20 |

`201703`이 나오면 C++17로 설정된 것입니다. 다른 숫자가 나오면 01-3의 순서를 다시 따라 하되, 3번에서 구성과 플랫폼을 바르게 골랐는지 확인합니다.

### 01-9 식을 바로 출력하기

`<<` 오른쪽에는 변수나 상수뿐 아니라 식도 올 수 있습니다. 식이 먼저 계산되고 그 결과가 출력됩니다.

```cpp
#include <iostream>

int main()
{
    int a = 7;
    int b = 3;

    std::cout << "a + b = " << a + b << std::endl;
    std::cout << "a - b = " << a - b << std::endl;
    std::cout << "a * b = " << a * b << std::endl;
    std::cout << "a / b = " << a / b << std::endl;
    std::cout << "a % b = " << a % b << std::endl;
    std::cout << "a * 2 + b = " << a * 2 + b << std::endl;
    std::cout << "a / 2.0 = " << a / 2.0 << std::endl;
    return 0;
}
```

**실행 결과**

```text
a + b = 10
a - b = 4
a * b = 21
a / b = 2
a % b = 1
a * 2 + b = 17
a / 2.0 = 3.5
```

- 연산 규칙은 C와 같습니다. 정수끼리 나눈 `a / b`는 몫만 남아 2이고, 실수 `2.0`으로 나눈 `a / 2.0`은 3.5입니다.
- `a / 2.0`의 결과는 `double`이므로 `cout`이 소수 모양으로 출력합니다. 식의 결과 자료형이 출력 모양을 정합니다.
- 산술 연산자 `+`, `-`, `*`, `/`, `%`는 `<<`보다 우선순위가 높습니다. 그래서 괄호 없이 적어도 식이 먼저 계산됩니다.

`printf`에서는 `"%d"`를 적고 뒤에 `a + b`를 따로 적었습니다. `cout`에서는 출력될 자리에 식을 바로 적습니다.

```c
printf("a + b = %d\n", a + b);
```

```cpp
std::cout << "a + b = " << a + b << std::endl;
```

**괄호가 필요한 식**

비교 연산자와 조건 연산자 `? :`는 `<<`보다 우선순위가 낮습니다. 이런 식을 출력할 때는 식 전체를 괄호로 묶습니다.

```cpp
#include <iostream>

int main()
{
    int a = 7;
    int b = 3;

    std::cout << "a > b: " << (a > b) << std::endl;
    std::cout << "a == b: " << (a == b) << std::endl;
    std::cout << "큰 수: " << (a > b ? a : b) << std::endl;
    return 0;
}
```

**실행 결과**

```text
a > b: 1
a == b: 0
큰 수: 7
```

- 비교식은 참이면 1, 거짓이면 0으로 출력됩니다.
- 괄호를 빼고 `std::cout << a > b`라고 쓰면 `std::cout << a`가 먼저 묶이고 그 결과를 `b`와 비교하는 식이 되어 컴파일 오류가 납니다.

| 식의 종류 | 괄호 | 예 |
|---|---|---|
| 산술 `+` `-` `*` `/` `%` | 없어도 된다 | `<< a + b` |
| 비교 `>` `<` `>=` `<=` `==` `!=` | 필요하다 | `<< (a > b)` |
| 조건 `? :` | 필요하다 | `<< (a > b ? a : b)` |

헷갈릴 때는 식을 괄호로 묶으면 언제나 안전합니다. 참과 거짓을 `true`, `false`로 출력하는 방법은 Chapter 02에서, `<<`와 다른 연산자 사이의 우선순위는 Chapter 03에서 다룹니다.

### 01-10 `using namespace std;`

지금까지의 예제는 `cout`과 `endl`을 쓸 때마다 `std::`를 붙였습니다. 출력문 하나에 `std::`가 두 번씩 나오므로 코드가 길어집니다.

`#include` 아래에 다음 한 줄을 적으면 그 아래에서는 `std::`를 생략할 수 있습니다.

```cpp
using namespace std;
```

이 줄은 "`std` 네임스페이스 안의 이름을 구역 이름 없이 쓰겠다"는 선언입니다. 컴파일러는 `cout`이라는 이름을 만나면 `std` 구역 안에서도 찾아봅니다.

같은 프로그램을 두 방법으로 쓰면 다음과 같습니다. 먼저 `std::`를 매번 붙인 모양입니다.

```cpp
#include <iostream>

int main()
{
    int hp = 120;
    int maxHp = 120;

    std::cout << "이름: " << "Arin" << std::endl;
    std::cout << "HP: " << hp << " / " << maxHp << std::endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin
HP: 120 / 120
```

다음은 `using namespace std;`를 쓴 모양입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hp = 120;
    int maxHp = 120;

    cout << "이름: " << "Arin" << endl;
    cout << "HP: " << hp << " / " << maxHp << endl;
    return 0;
}
```

**실행 결과**

```text
이름: Arin
HP: 120 / 120
```

결과는 같고 출력문이 짧아졌습니다.

| | `std::`를 붙인다 | `using namespace std;`를 쓴다 |
|---|---|---|
| 출력문 | `std::cout << hp << std::endl;` | `cout << hp << endl;` |
| 추가로 적는 줄 | 없음 | `#include` 아래에 한 줄 |
| 이름이 어디 것인지 | 코드에 드러난다 | 드러나지 않는다 |

**적는 자리**

`using namespace std;`는 `#include` 줄들 아래, `main` 위에 적습니다. `<iostream>`을 포함해야 `std` 구역에 `cout`이 생기므로 `#include`가 먼저입니다. 이 줄을 적은 뒤에도 `std::cout`이라고 쓰는 것은 여전히 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "std:: 없이 출력" << endl;
    std::cout << "std::를 붙여 출력" << std::endl;
    return 0;
}
```

**실행 결과**

```text
std:: 없이 출력
std::를 붙여 출력
```

**빠뜨리면**

`using namespace std;`를 적지 않고 `std::`도 붙이지 않으면 01-5에서 본 C2065 오류가 이름마다 나옵니다. `cout`에만 `std::`를 붙이고 `endl`에는 잊은 경우에도 마찬가지입니다.

```cpp
#include <iostream>

int main()
{
    std::cout << "HP: " << 120 << endl;
    return 0;
}
```

```text
error C2065: 'endl': 선언되지 않은 식별자입니다.
```

**이 과정의 규칙**

이 과정의 예제는 Chapter 23까지 모든 소스 파일의 `#include` 아래에 `using namespace std;`를 적고 `std::` 없이 씁니다. 예제 프로그램의 기본 틀은 다음과 같습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "Hello" << endl;
    return 0;
}
```

**실행 결과**

```text
Hello
```

`using namespace std;`는 `std` 구역의 이름 수천 개를 한꺼번에 여는 것이라서, 프로그램이 커지면 내가 만든 이름과 겹칠 수 있습니다. 이 줄을 쓰지 말아야 하는 자리와 필요한 이름만 여는 방법은 Chapter 24에서 다룹니다.

### 01-11 폭 맞추기 `setw`

`printf`에서는 `%5d`처럼 형식 지정자에 숫자를 넣어 출력 폭을 정했습니다. `cout`에서는 폭을 정하는 조작자 `setw`를 값 앞에 넣습니다. 이름은 set width를 줄인 것입니다.

`setw`를 쓰려면 헤더 `<iomanip>`을 포함합니다. `<iomanip>`은 input/output manipulator, 곧 입출력 조작자들이 들어 있는 헤더입니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << "[" << 50 << "]" << endl;
    cout << "[" << setw(5) << 50 << "]" << endl;
    cout << "[" << setw(5) << 300 << "]" << endl;
    cout << "[" << setw(5) << 1234567 << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
[50]
[   50]
[  300]
[1234567]
```

- `setw(5)`는 바로 다음에 출력할 값을 다섯 칸에 맞춥니다. 값이 다섯 칸보다 짧으면 남는 칸을 왼쪽에 공백으로 채웁니다. 값은 오른쪽으로 붙습니다.
- `50`은 두 글자이므로 공백 세 칸이 앞에 붙고, `300`은 공백 두 칸이 붙습니다.
- 값이 폭보다 길면 잘리지 않고 전부 출력됩니다. `1234567`은 일곱 글자가 그대로 나옵니다. `%5d`와 같은 동작입니다.

```text
setw(5) << 50

┌───┬───┬───┬───┬───┐
│   │   │   │ 5 │ 0 │
└───┴───┴───┴───┴───┘
  공백 3칸     값 2칸
```

**C 대응**

```c
printf("[%5d]\n", 50);
```

```cpp
cout << "[" << setw(5) << 50 << "]" << endl;
```

**바로 다음 값 하나에만 적용된다**

`setw`의 효과는 바로 다음에 출력하는 값 하나에서 끝납니다. 그다음 값은 원래대로 폭 없이 출력됩니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << setw(5) << 1 << 2 << 3 << endl;
    cout << setw(5) << 1 << setw(5) << 2 << setw(5) << 3 << endl;
    return 0;
}
```

**실행 결과**

```text
    123
    1    2    3
```

- 첫 줄에서 `setw(5)`는 `1`에만 적용됩니다. `2`와 `3`은 폭 없이 바로 붙어 나옵니다.
- 값마다 폭을 주려면 둘째 줄처럼 값마다 `setw`를 앞에 적습니다. `printf("%5d%5d%5d", 1, 2, 3)`에서 `%5d`를 세 번 적는 것과 같습니다.

**정수가 아닌 값에도 쓴다**

`setw`는 문자열, 문자, 실수에도 똑같이 동작합니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << "[" << setw(8) << "Potion" << "]" << endl;
    cout << "[" << setw(8) << 'A' << "]" << endl;
    cout << "[" << setw(8) << 0.25 << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
[  Potion]
[       A]
[    0.25]
```

`setw(8) << "Potion"`은 `printf`의 `%8s`와 같습니다.

**자주 하는 실수: 엉뚱한 조각에 폭이 걸린다**

`setw`는 자료형을 가리지 않고 바로 다음 조각에 적용됩니다. `setw`와 숫자 사이에 문자열이 끼어 있으면 그 문자열이 폭을 가져갑니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << setw(8) << "HP: " << 120 << endl;
    cout << "HP: " << setw(8) << 120 << endl;
    return 0;
}
```

**실행 결과**

```text
    HP: 120
HP:      120
```

- 첫 줄은 `"HP: "`가 여덟 칸에 맞춰져 앞에 공백 네 칸이 붙었고, `120`은 폭 없이 출력되었습니다.
- 숫자의 폭을 맞추려면 둘째 줄처럼 `setw`를 숫자 바로 앞에 둡니다.

**가격 칸 맞추기**

아이템 가격을 여섯 칸에 맞춰 출력합니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << "Potion" << setw(6) << 50 << endl;
    cout << "Elixir" << setw(6) << 200 << endl;
    cout << "Sword" << setw(6) << 300 << endl;
    return 0;
}
```

**실행 결과**

```text
Potion    50
Elixir   200
Sword   300
```

`Potion`과 `Elixir`는 글자 수가 같아서 가격의 끝이 맞지만, 한 글자 짧은 `Sword` 줄은 한 칸 당겨졌습니다. 가격 칸의 폭은 같아도 그 앞의 이름 길이가 다르기 때문입니다. 이름 칸에도 폭을 주고, 이름은 왼쪽으로 붙여야 표가 맞습니다.

### 01-12 정렬과 채움 `left`, `right`, `setfill`

**`left`와 `right`**

`setw`로 폭을 주면 값은 오른쪽에 붙습니다. 조작자 `left`를 넣으면 값이 왼쪽에 붙고 남는 칸이 오른쪽에 채워집니다. `right`는 다시 오른쪽에 붙입니다. 두 조작자는 `<iostream>`에 들어 있습니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << "[" << setw(8) << "Potion" << "]" << endl;
    cout << "[" << left << setw(8) << "Potion" << "]" << endl;
    cout << "[" << setw(8) << "Sword" << "]" << endl;
    cout << "[" << right << setw(8) << "Sword" << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
[  Potion]
[Potion  ]
[Sword   ]
[   Sword]
```

- 첫 줄은 기본 상태인 오른쪽 정렬입니다.
- 둘째 줄에서 `left`를 넣자 `Potion`이 왼쪽에 붙었습니다.
- 셋째 줄에는 `left`를 적지 않았는데도 `Sword`가 왼쪽에 붙었습니다. `left`는 한 번 넣으면 `right`를 넣을 때까지 계속 적용됩니다.
- 넷째 줄에서 `right`를 넣어 오른쪽 정렬로 되돌렸습니다.

`setw`는 다음 값 하나에만 적용되고, `left`와 `right`는 바꿀 때까지 유지됩니다. 폭은 값마다 다시 적고, 정렬은 바뀔 때만 적습니다.

```text
left << setw(8) << "Potion"          right << setw(8) << "Potion"

┌─┬─┬─┬─┬─┬─┬─┬─┐                    ┌─┬─┬─┬─┬─┬─┬─┬─┐
│P│o│t│i│o│n│ │ │                    │ │ │P│o│t│i│o│n│
└─┴─┴─┴─┴─┴─┴─┴─┘                    └─┴─┴─┴─┴─┴─┴─┴─┘
```

**이름은 왼쪽, 숫자는 오른쪽**

표에서 글자는 왼쪽에, 숫자는 오른쪽에 맞추면 읽기 쉽습니다. 01-11의 가격표를 고칩니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << left << setw(8) << "Potion" << right << setw(5) << 50 << endl;
    cout << left << setw(8) << "Elixir" << right << setw(5) << 200 << endl;
    cout << left << setw(8) << "Sword" << right << setw(5) << 300 << endl;
    return 0;
}
```

**실행 결과**

```text
Potion     50
Elixir    200
Sword     300
```

- 이름은 `left`와 `setw(8)`로 여덟 칸의 왼쪽에 붙입니다.
- 가격은 `right`와 `setw(5)`로 다섯 칸의 오른쪽에 붙입니다. 가격의 일의 자리가 한 줄로 맞습니다.
- 한 줄 안에서 `left`를 넣었으므로, 가격 앞에서 `right`로 되돌립니다.

**C 대응**

`printf`에서는 폭 앞에 `-`를 붙이면 왼쪽 정렬이었습니다.

```c
printf("%-8s%5d\n", "Potion", 50);
```

```cpp
cout << left << setw(8) << "Potion" << right << setw(5) << 50 << endl;
```

**`setfill`**

`setw`로 생긴 빈칸은 공백으로 채워집니다. 조작자 `setfill`은 채우는 문자를 바꿉니다. 괄호 안에 채울 문자를 작은따옴표로 적습니다. `setfill`은 `<iomanip>`에 들어 있습니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << setw(3) << 7 << endl;
    cout << setfill('0') << setw(3) << 7 << endl;
    cout << setw(5) << 42 << endl;
    cout << setfill(' ') << setw(5) << 42 << endl;
    return 0;
}
```

**실행 결과**

```text
  7
007
00042
   42
```

- `setfill('0')`을 넣은 뒤 `setw(3) << 7`은 빈 두 칸이 `0`으로 채워져 `007`이 됩니다.
- 셋째 줄에는 `setfill`을 적지 않았는데도 `0`으로 채워졌습니다. `setfill`도 한 번 넣으면 바꿀 때까지 유지됩니다.
- `setfill(' ')`로 채움 문자를 공백으로 되돌립니다. 작은따옴표 사이에 공백 한 칸이 있습니다.

`setfill`은 `setw`와 함께 써야 효과가 보입니다. 폭이 없으면 채울 빈칸이 생기지 않기 때문입니다.

**스테이지 번호와 시간**

자릿수를 맞춘 번호와 시간 표시는 `setfill('0')`을 가장 자주 쓰는 곳입니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int stage = 7;
    int minute = 3;
    int second = 9;

    cout << setfill('0');
    cout << "STAGE " << setw(3) << stage << endl;
    cout << "TIME " << setw(2) << minute << ":" << setw(2) << second << endl;
    cout << setfill(' ');
    return 0;
}
```

**실행 결과**

```text
STAGE 007
TIME 03:09
```

- `cout << setfill('0');`처럼 조작자만 넣는 문장은 아무것도 출력하지 않고 채움 문자만 바꿉니다.
- 채움 문자는 유지되지만 폭은 값마다 사라지므로 `minute`과 `second` 앞에 각각 `setw(2)`를 적습니다.
- 출력이 끝나면 `setfill(' ')`로 되돌려 둡니다. 되돌리지 않으면 그 뒤에 `setw`를 쓰는 모든 출력이 `0`으로 채워집니다.

**C 대응**

```c
printf("STAGE %03d\n", stage);
printf("TIME %02d:%02d\n", minute, second);
```

```cpp
cout << setfill('0');
cout << "STAGE " << setw(3) << stage << endl;
cout << "TIME " << setw(2) << minute << ":" << setw(2) << second << endl;
cout << setfill(' ');
```

`printf`의 `0`은 채움 문자로 `0`만 쓸 수 있었지만 `setfill`에는 어떤 문자든 넣을 수 있습니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << left << setfill('.');
    cout << setw(12) << "Potion" << 50 << endl;
    cout << setw(12) << "Elixir" << 200 << endl;
    cout << setw(12) << "Sword" << 300 << endl;
    cout << right << setfill('*');
    cout << setw(10) << 300 << endl;
    cout << setfill(' ');
    return 0;
}
```

**실행 결과**

```text
Potion......50
Elixir......200
Sword.......300
*******300
```

- 왼쪽 정렬에서는 채움 문자가 값의 오른쪽에 붙습니다. 이름 뒤의 빈칸이 점으로 채워져 메뉴판 모양이 됩니다.
- 오른쪽 정렬에서는 채움 문자가 값의 왼쪽에 붙습니다.

### 01-13 실수 자릿수 `fixed`, `setprecision`

01-8에서 `cout`은 실수를 유효 숫자 여섯 자리까지 출력하고 끝의 0을 뗀다는 것을 확인했습니다. 게임 화면에는 `87.50%`처럼 소수 자릿수를 고정해 출력할 일이 많습니다. `printf`의 `%.2f`가 하던 일을 `cout`에서는 조작자 `fixed`와 `setprecision` 두 개로 합니다.

**`setprecision`만 쓰면 유효 숫자**

`setprecision`은 `<iomanip>`에 들어 있고, 괄호 안에 자릿수를 적습니다. 이것만 쓰면 그 수는 "유효 숫자의 개수"를 뜻합니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    double pi = 3.14159265;

    cout << pi << endl;
    cout << setprecision(2) << pi << endl;
    cout << setprecision(4) << pi << endl;
    cout << setprecision(2) << 1234.5 << endl;
    return 0;
}
```

**실행 결과**

```text
3.14159
3.1
3.142
1.2e+03
```

- 기본 상태는 유효 숫자 여섯 자리라서 `3.14159`입니다.
- `setprecision(2)`는 유효 숫자 두 자리입니다. 소수점 앞의 `3`까지 세므로 `3.1`이 나옵니다. 소수 둘째 자리까지가 아닙니다.
- `setprecision(4)`는 네 자리 `3.142`입니다. 다섯째 숫자 5에서 반올림되었습니다.
- `1234.5`를 유효 숫자 두 자리로 나타내면 `1.2e+03`, 곧 1.2 × 10³이 됩니다. 정수 부분도 잘려 나갑니다.

**`fixed`와 함께 쓰면 소수점 아래 자릿수**

조작자 `fixed`는 실수를 고정 소수점 표기로 출력하게 합니다. `fixed`가 켜져 있으면 `setprecision`의 수가 "소수점 아래 자릿수"를 뜻합니다. `fixed`는 `<iostream>`에 들어 있습니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    double pi = 3.14159265;

    cout << fixed << setprecision(2) << pi << endl;
    cout << setprecision(4) << pi << endl;
    cout << setprecision(0) << pi << endl;
    cout << setprecision(2) << 1234.5 << endl;
    cout << setprecision(2) << 2.71828 << endl;
    return 0;
}
```

**실행 결과**

```text
3.14
3.1416
3
1234.50
2.72
```

- `fixed << setprecision(2)`는 소수점 아래 두 자리입니다. `3.14`가 나옵니다.
- `fixed`는 한 번 넣으면 유지되므로 둘째 줄부터는 `setprecision`만 바꿨습니다.
- `setprecision(0)`은 소수점 아래를 출력하지 않습니다.
- `1234.5`는 `1234.50`으로, 모자라는 자리가 0으로 채워집니다. 지수 표기로 바뀌지 않습니다.
- 잘리는 자리에서는 반올림됩니다. `2.71828`은 `2.72`가 됩니다.

| | `setprecision(2)`만 | `fixed << setprecision(2)` |
|---|---|---|
| `2`의 뜻 | 유효 숫자 2개 | 소수점 아래 2자리 |
| `3.14159265` | `3.1` | `3.14` |
| `1234.5` | `1.2e+03` | `1234.50` |
| `87.5` | `88` | `87.50` |
| `printf` 대응 | 없음 | `%.2f` |

소수 자릿수를 정할 때는 언제나 `fixed`와 `setprecision`을 짝으로 씁니다.

**C 대응**

```c
printf("%.2f\n", pi);
```

```cpp
cout << fixed << setprecision(2) << pi << endl;
```

**한 번 넣으면 계속 적용된다**

`fixed`와 `setprecision`은 둘 다 바꿀 때까지 유지됩니다. 프로그램의 앞에서 한 번 정해 두면 그 뒤의 모든 실수 출력에 적용됩니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    double hitRate = 87.5;
    double critRate = 0.25;
    int hp = 120;

    cout << fixed << setprecision(2);
    cout << "명중률: " << hitRate << "%" << endl;
    cout << "치명타 확률: " << critRate << endl;
    cout << "공격 배율: " << 3.0 << endl;
    cout << "HP: " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
명중률: 87.50%
치명타 확률: 0.25
공격 배율: 3.00
HP: 120
```

- `cout << fixed << setprecision(2);`는 아무것도 출력하지 않고 출력 방식만 정합니다.
- 그 뒤의 `double` 값은 모두 소수 둘째 자리까지 나옵니다. `87.5`는 `87.50`, `3.0`은 `3.00`입니다.
- 정수 `hp`에는 영향이 없습니다. `fixed`와 `setprecision`은 실수 출력에만 적용됩니다.
- `%` 글자는 문자열 `"%"`로 그냥 출력합니다. `printf`처럼 `%%`로 적지 않습니다.

기본 출력 방식으로 되돌리려면 조작자 `defaultfloat`를 넣고 자릿수를 6으로 돌려놓습니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << fixed << setprecision(2) << 3.0 << endl;
    cout << defaultfloat << setprecision(6) << 3.0 << endl;
    return 0;
}
```

**실행 결과**

```text
3.00
3
```

**폭과 함께 쓰기**

`%8.2f`처럼 폭과 소수 자릿수를 함께 주려면 `setw`를 더합니다. 폭에는 소수점과 소수 부분이 모두 들어갑니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << fixed << setprecision(2);
    cout << "[" << setw(8) << 87.5 << "]" << endl;
    cout << "[" << setw(8) << 100.0 << "]" << endl;
    cout << "[" << setw(8) << 0.128 << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
[   87.50]
[  100.00]
[    0.13]
```

`87.50`은 소수점까지 다섯 글자이므로 여덟 칸 가운데 세 칸이 공백입니다. `0.128`은 셋째 자리에서 반올림되어 `0.13`이 됩니다. 소수 자릿수가 같으므로 소수점의 위치가 세로로 맞습니다.

**부호 붙이기 `showpos`**

조작자 `showpos`는 양수 앞에 `+`를 붙입니다. `noshowpos`로 끕니다. 둘 다 `<iostream>`에 들어 있고, `printf`의 `%+d`에 해당합니다. 능력치의 증감을 보여 줄 때 씁니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << showpos << 10 << " " << -3 << " " << 0 << endl;
    cout << noshowpos << 10 << endl;
    cout << "Sword 장착: 공격력 " << showpos << 10 << noshowpos << endl;
    return 0;
}
```

**실행 결과**

```text
+10 -3 +0
10
Sword 장착: 공격력 +10
```

- `showpos`가 켜져 있으면 양수와 0 앞에 `+`가 붙습니다. 음수는 원래대로 `-`가 붙습니다.
- `showpos`도 유지되는 조작자이므로 필요한 값을 출력한 뒤 `noshowpos`로 끕니다.

### 01-14 진법 출력 `hex`, `oct`, `dec`

C에서는 `%x`로 16진수를, `%o`로 8진수를 출력했습니다. `cout`에서는 조작자 `hex`, `oct`, `dec`으로 정수를 출력할 진법을 고릅니다. 세 조작자는 `<iostream>`에 들어 있습니다.

| 조작자 | 진법 | `printf` |
|---|---|---|
| `dec` | 10진수 | `%d` |
| `hex` | 16진수 | `%x` |
| `oct` | 8진수 | `%o` |

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << 255 << endl;
    cout << hex << 255 << endl;
    cout << oct << 255 << endl;
    cout << dec << 255 << endl;
    return 0;
}
```

**실행 결과**

```text
255
ff
377
255
```

같은 값 255가 16진수로는 `ff`, 8진수로는 `377`입니다. 저장된 값은 그대로이고 화면에 보이는 모양만 달라집니다.

**바꿀 때까지 계속 적용된다**

진법 조작자도 한 번 넣으면 유지됩니다. 이것을 잊으면 뒤에 출력하는 수가 엉뚱하게 보입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int flags = 255;
    int gold = 100;

    cout << "flags: " << hex << flags << endl;
    cout << "gold: " << gold << endl;
    return 0;
}
```

**실행 결과**

```text
flags: ff
gold: 64
```

`gold`는 100인데 `64`가 출력되었습니다. 첫 줄의 `hex`가 둘째 줄에도 적용되어 100이 16진수 `64`로 나온 것입니다. 16 × 6 + 4 = 100입니다. 화면만 보면 골드가 64인 것으로 잘못 읽게 됩니다.

16진수 출력이 끝나면 바로 `dec`으로 되돌립니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int flags = 255;
    int gold = 100;

    cout << "flags: " << hex << flags << dec << endl;
    cout << "gold: " << gold << endl;
    return 0;
}
```

**실행 결과**

```text
flags: ff
gold: 100
```

**대문자와 `0x`**

`%X`처럼 대문자로 출력하려면 조작자 `uppercase`를 함께 넣고, `nouppercase`로 끕니다. `0x`는 문자열로 직접 출력합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int flags = 255;

    cout << "0x" << hex << flags << endl;
    cout << "0x" << uppercase << flags << endl;
    cout << nouppercase << dec;
    cout << flags << endl;
    return 0;
}
```

**실행 결과**

```text
0xff
0xFF
255
```

**색상 코드 만들기**

`hex`, `setfill`, `setw`를 함께 쓰면 색상 코드처럼 자릿수가 고정된 16진수를 만들 수 있습니다. 빨강 255, 초록 128, 파랑 0을 두 자리씩 이어 씁니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int red = 255;
    int green = 128;
    int blue = 0;

    cout << "#" << hex << setfill('0')
         << setw(2) << red
         << setw(2) << green
         << setw(2) << blue << endl;
    cout << dec << setfill(' ');
    return 0;
}
```

**실행 결과**

```text
#ff8000
```

- `blue`는 0이라서 `setw(2)`와 `setfill('0')`이 없으면 `0` 한 글자만 나와 `#ff800`이 됩니다. 폭과 채움으로 `00`을 만듭니다.
- `hex`와 `setfill('0')`은 유지되므로 한 번만 적고, `setw(2)`는 값마다 적습니다.

진법 조작자는 정수에만 적용됩니다. 2진수로 출력하는 조작자는 없습니다. C에서 `%d`, `%x`, `%o`만 있고 2진수 형식 지정자가 없었던 것과 같습니다.

### 01-15 `printf`와 `cout` 대응표

C 과정에서 쓴 `printf` 형식과 같은 일을 하는 `cout` 표기를 한 표로 모읍니다. `n`은 출력할 정수, `x`는 실수, `c`는 문자, `s`는 문자열입니다.

| 하는 일 | `printf` | `cout` |
|---|---|---|
| 정수 | `"%d", n` | `<< n` |
| 부호 없는 정수 | `"%u", n` | `<< n` |
| `long long` | `"%lld", n` | `<< n` |
| 실수 | `"%f", x` | `<< x` |
| 문자 | `"%c", c` | `<< c` |
| 문자열 | `"%s", s` | `<< s` |
| 줄바꿈 | `"\n"` | `<< endl` 또는 `"\n"` |
| `%` 글자 | `"%%"` | `<< "%"` |
| 폭 5칸, 오른쪽 정렬 | `"%5d", n` | `<< setw(5) << n` |
| 폭 5칸, 왼쪽 정렬 | `"%-5d", n` | `<< left << setw(5) << n` |
| 문자열 폭 10칸, 왼쪽 정렬 | `"%-10s", s` | `<< left << setw(10) << s` |
| 폭 5칸, 0으로 채움 | `"%05d", n` | `<< setfill('0') << setw(5) << n` |
| 부호 표시 | `"%+d", n` | `<< showpos << n` |
| 소수 둘째 자리 | `"%.2f", x` | `<< fixed << setprecision(2) << x` |
| 폭 8칸, 소수 둘째 자리 | `"%8.2f", x` | `<< fixed << setprecision(2) << setw(8) << x` |
| 16진수 소문자 | `"%x", n` | `<< hex << n` |
| 16진수 대문자 | `"%X", n` | `<< hex << uppercase << n` |
| 8진수 | `"%o", n` | `<< oct << n` |

`printf`의 형식 지정자는 그 값 하나에만 적용되었습니다. `cout`의 조작자는 `setw` 하나만 그렇고, 나머지는 한 번 넣으면 계속 적용됩니다. 이 차이가 `cout`에서 가장 자주 실수하는 곳입니다.

| 조작자 | 헤더 | 적용 범위 | 되돌리는 법 |
|---|---|---|---|
| `setw(n)` | `<iomanip>` | 바로 다음 값 하나 | 되돌릴 필요 없음 |
| `left` | `<iostream>` | 바꿀 때까지 | `right` |
| `right` | `<iostream>` | 바꿀 때까지 | 기본 상태 |
| `setfill(c)` | `<iomanip>` | 바꿀 때까지 | `setfill(' ')` |
| `fixed` | `<iostream>` | 바꿀 때까지 | `defaultfloat` |
| `setprecision(n)` | `<iomanip>` | 바꿀 때까지 | `setprecision(6)` |
| `showpos` | `<iostream>` | 바꿀 때까지 | `noshowpos` |
| `hex`, `oct` | `<iostream>` | 바꿀 때까지 | `dec` |
| `uppercase` | `<iostream>` | 바꿀 때까지 | `nouppercase` |
| `endl` | `<iostream>` | 넣은 자리에서 한 번 동작 | 되돌릴 필요 없음 |

괄호와 값이 붙는 조작자 `setw`, `setfill`, `setprecision`은 `<iomanip>`에 있고, 괄호 없이 이름만 쓰는 조작자는 `<iostream>`에 있습니다.

**같은 출력을 두 방법으로**

`printf` 한 줄과 같은 결과를 내는 `cout` 한 줄을 번갈아 실행해 대응표를 확인합니다. `printf`와 `cout`은 한 프로그램에서 섞어 써도 적은 순서대로 출력됩니다.

```cpp
#include <cstdio>
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int hp = 120;
    double rate = 87.5;
    const char* name = "Arin";

    printf("[%5d]\n", hp);
    cout << "[" << setw(5) << hp << "]" << endl;

    printf("[%-5d]\n", hp);
    cout << "[" << left << setw(5) << hp << right << "]" << endl;

    printf("[%05d]\n", hp);
    cout << "[" << setfill('0') << setw(5) << hp << setfill(' ') << "]" << endl;

    printf("[%8.2f]\n", rate);
    cout << "[" << fixed << setprecision(2) << setw(8) << rate << "]" << endl;

    printf("[%-8s]\n", name);
    cout << "[" << left << setw(8) << name << right << "]" << endl;

    printf("[%x]\n", hp);
    cout << "[" << hex << hp << dec << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
[  120]
[  120]
[120  ]
[120  ]
[00120]
[00120]
[   87.50]
[   87.50]
[Arin    ]
[Arin    ]
[78]
[78]
```

두 줄씩 짝을 이룬 결과가 모두 같습니다. `cout` 쪽은 `left`, `setfill('0')`, `hex`를 쓴 줄마다 끝에서 `right`, `setfill(' ')`, `dec`으로 되돌린 것을 눈여겨봅니다. `printf`에는 필요 없던 일입니다.

`cout`의 표기는 `printf`보다 깁니다. 대신 형식 지정자와 자료형이 어긋나는 실수가 없고, 뒤의 장에서 다루는 `string` 같은 C++의 자료형과 직접 만든 자료형까지 같은 `<<`로 출력할 수 있습니다. 이 과정은 출력에 `cout`을 씁니다.

### 01-16 표 모양 출력

폭, 정렬, 채움, 소수 자릿수를 모두 써서 상점의 물품 목록을 표로 출력합니다. 아이템 이름, 가격, 무게는 배열에 담고 `for`로 한 줄씩 출력합니다. 구분선은 같은 문자를 여러 번 출력하는 함수로 만듭니다.

표의 열은 네 개이고 폭은 다음과 같이 정합니다.

| 열 | 폭 | 정렬 | 내용 |
|---|---|---|---|
| `No` | 4 | 왼쪽 | 두 자리 번호와 공백 두 칸 |
| `Item` | 10 | 왼쪽 | 아이템 이름 |
| `Price` | 6 | 오른쪽 | 가격 |
| `Weight` | 8 | 오른쪽 | 무게, 소수 첫째 자리 |

폭을 모두 더하면 4 + 10 + 6 + 8 = 28이므로 구분선도 28칸으로 그립니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

void PrintLine(char ch, int count)
{
    for (int i = 0; i < count; i++)
    {
        cout << ch;
    }
    cout << endl;
}

int main()
{
    const char* names[3] = { "Potion", "Elixir", "Sword" };
    int prices[3] = { 50, 200, 300 };
    double weights[3] = { 0.5, 0.2, 3.5 };
    int total = 0;

    cout << "[ 상점 물품 목록 ]" << endl;
    PrintLine('=', 28);

    cout << left << setw(4) << "No" << setw(10) << "Item"
         << right << setw(6) << "Price" << setw(8) << "Weight" << endl;
    PrintLine('-', 28);

    cout << fixed << setprecision(1);
    for (int i = 0; i < 3; i++)
    {
        cout << setfill('0') << setw(2) << i + 1 << setfill(' ') << "  "
             << left << setw(10) << names[i]
             << right << setw(6) << prices[i]
             << setw(8) << weights[i] << endl;
        total += prices[i];
    }

    PrintLine('-', 28);
    cout << left << setw(14) << "Total" << right << setw(6) << total << endl;
    PrintLine('=', 28);
    return 0;
}
```

**실행 결과**

```text
[ 상점 물품 목록 ]
============================
No  Item       Price  Weight
----------------------------
01  Potion        50     0.5
02  Elixir       200     0.2
03  Sword        300     3.5
----------------------------
Total            550
============================
```

- `PrintLine`은 문자 `ch`를 `count`번 출력하고 줄을 바꿉니다. `cout << ch`는 `char`를 글자로 출력합니다.
- 머리글 줄은 `left`를 한 번 넣어 `No`와 `Item`을 왼쪽에, `right`를 한 번 넣어 `Price`와 `Weight`를 오른쪽에 맞췄습니다. 정렬은 유지되고 폭은 값마다 적습니다.
- 번호는 `setfill('0') << setw(2)`로 `01`처럼 두 자리를 만들고, 바로 `setfill(' ')`로 되돌립니다. 되돌리지 않으면 그 뒤 이름과 가격의 빈칸까지 `0`으로 채워집니다.
- `fixed << setprecision(1)`은 반복문 앞에서 한 번만 정합니다. `weights[i]`는 `double`이라 소수 첫째 자리까지 나오고, `int`인 `prices[i]`와 `total`에는 영향이 없습니다.
- 합계 줄의 `Total`은 번호 칸과 이름 칸을 합친 14칸에 왼쪽으로 맞춰, 합계가 가격 열 아래에 오게 했습니다.

표를 만들 때는 먼저 열마다 폭과 정렬을 정하고, 머리글 줄과 내용 줄에 같은 폭을 씁니다. 한글은 글자 하나가 화면에서 영문 두 칸을 차지하고 `setw`가 세는 길이도 영문과 달라서, 폭을 맞춰야 하는 열에는 영문과 숫자를 씁니다.

### 01-17 자주 만나는 오류

`cout`을 처음 쓸 때 자주 만나는 오류입니다. Visual Studio의 오류 목록에서 줄을 두 번 누르면 문제가 있는 줄로 이동합니다. 오류가 여러 개 나오면 맨 위의 것부터 고칩니다. 앞의 오류 하나 때문에 뒤의 오류가 따라 나온 경우가 많습니다.

| 오류 | 메시지 | 원인 | 고치는 법 |
|---|---|---|---|
| C2065 | `'cout': 선언되지 않은 식별자입니다.` | `std::`도 `using namespace std;`도 없다. 또는 `Cout`처럼 철자가 틀렸다 | `std::cout`으로 쓰거나 `using namespace std;`를 적는다. 철자를 고친다 |
| C2065 | `'endl': 선언되지 않은 식별자입니다.` | `cout`에만 `std::`를 붙였다 | `std::endl`로 쓴다 |
| C2039 | `'cout': 'std'의 멤버가 아닙니다.` | `#include <iostream>`이 없다 | 맨 위에 `#include <iostream>`을 적는다 |
| C3861 | `'setw': 식별자를 찾을 수 없습니다.` | `#include <iomanip>`이 없다 | `#include <iomanip>`을 적는다 |
| C2143 | `구문 오류: ';'이(가) 'return' 앞에 없습니다.` | 앞 문장 끝에 `;`가 없다 | 메시지에 나온 줄의 윗줄 끝에 `;`를 붙인다 |
| C2143 | `구문 오류: ';'이(가) '상수' 앞에 없습니다.` | 숫자 앞에 `<<`가 빠졌다 | 빠진 `<<`를 넣는다 |
| C2146 | `구문 오류: ';'이(가) 'hp' 식별자 앞에 없습니다.` | 변수 `hp` 앞에 `<<`가 빠졌다. 또는 `hp`로 시작하는 줄의 윗줄 끝에 `;`가 없다 | 빠진 `<<`나 `;`를 넣는다 |
| C2059 | `구문 오류: '<<'` | `<<`로 잇는 중간에 `;`가 있다 | 중간의 `;`를 지운다 |
| C2676 | `이항 '>>': 'std::ostream'이(가) 이 연산자를 정의하지 않거나 …` | `<<`를 `>>`로 썼다 | `<<`로 고친다 |
| C2001 | `문자열 리터럴 내 줄 바꿈` | 문자열을 닫는 `"`가 없다 | 문자열 끝에 `"`를 붙인다 |
| C1075 | `'{': 일치하는 토큰을 찾을 수 없습니다.` | 닫는 `}`가 없다 | `main`의 끝에 `}`를 붙인다 |

01-5, 01-7, 01-10에 나오지 않은 오류를 하나씩 확인합니다.

**`;`를 빠뜨렸을 때**

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "HP: " << 120 << endl
    return 0;
}
```

```text
error C2143: 구문 오류: ';'이(가) 'return' 앞에 없습니다.
```

오류 목록은 `return 0;`이 있는 줄을 가리킵니다. 컴파일러는 `;`가 나올 때까지 한 문장으로 읽기 때문에, 다음 줄의 `return`을 만나고서야 문장이 끝나지 않았다는 것을 압니다. 고칠 곳은 가리킨 줄의 윗줄입니다. C에서 `printf` 뒤의 `;`를 빠뜨렸을 때와 같은 오류입니다.

다음 줄이 `return`이 아니라 `cout`으로 시작하는 출력문이면 같은 실수가 C2146 `구문 오류: ';'이(가) 'cout' 식별자 앞에 없습니다.`로 나옵니다. 이때도 고칠 곳은 윗줄의 끝입니다.

**`<iomanip>`을 빠뜨렸을 때**

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << setw(5) << 120 << endl;
    return 0;
}
```

```text
error C3861: 'setw': 식별자를 찾을 수 없습니다.
```

`setw`, `setfill`, `setprecision`은 `<iomanip>`에 들어 있습니다. `#include <iomanip>`을 적으면 해결됩니다. 이 오류 뒤에 `'operator <<'이(가) 모호합니다.`라는 C2593 오류가 따라 나오는데, `setw`를 찾지 못해 생긴 것이므로 헤더를 포함하면 함께 사라집니다.

**`<<`로 잇는 중간에 `;`를 넣었을 때**

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "HP: "; << 120 << endl;
    return 0;
}
```

```text
error C2059: 구문 오류: '<<'
```

`cout << "HP: ";`에서 문장이 끝났으므로 그다음의 `<< 120 << endl;`은 왼쪽에 스트림이 없는 채로 `<<`부터 시작하는 문장이 됩니다. 중간의 `;`를 지워 한 문장으로 잇거나, 뒤 문장도 `cout`으로 시작하게 고칩니다.

**닫는 큰따옴표를 빠뜨렸을 때**

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "HP: << 120 << endl;
    return 0;
}
```

```text
error C2001: 문자열 리터럴 내 줄 바꿈
error C2143: 구문 오류: ';'이(가) 'return' 앞에 없습니다.
```

`"`가 열린 뒤 닫히지 않아서 그 줄의 끝까지가 모두 문자열이 됩니다. 문자열은 한 줄 안에서 닫혀야 하므로 "문자열 안에서 줄이 바뀌었다"는 오류가 납니다. 줄 끝의 `;`까지 문자열에 들어가 버려서 두 번째 오류가 따라 나옵니다. `"HP: "`로 닫으면 둘 다 사라집니다. 편집기에서 `<< 120 << endl;`이 문자열 색으로 보이면 따옴표가 닫히지 않은 것입니다.

**닫는 중괄호를 빠뜨렸을 때**

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "HP: " << 120 << endl;
    return 0;
```

```text
fatal error C1075: '{': 일치하는 토큰을 찾을 수 없습니다.
```

오류 목록은 여는 `{`가 있는 줄을 가리키며 "이 `{`와 짝이 되는 `}`가 없다"고 알립니다. 파일의 끝에 `}`를 붙입니다.

**오류는 없는데 결과가 이상할 때**

빌드는 되지만 화면이 기대와 다를 때는 다음을 차례로 확인합니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 두 문장이 한 줄에 붙어 나온다 | 줄바꿈이 없다 | `<< endl`이나 `\n`을 넣는다 |
| 글자와 숫자가 붙어 나온다 | 조각 사이에 공백이 없다 | `"HP: "`처럼 문자열에 공백을 넣는다 |
| 폭이 엉뚱한 곳에 적용된다 | `setw`가 맞추려는 값의 바로 앞에 없다 | `setw`를 그 값 바로 앞으로 옮긴다 |
| 둘째 값부터 폭이 안 맞는다 | `setw`는 값 하나에만 적용된다 | 값마다 `setw`를 적는다 |
| 숫자가 `64`, `ff`처럼 나온다 | 앞에서 넣은 `hex`가 남아 있다 | `dec`으로 되돌린다 |
| 빈칸이 `0`으로 채워진다 | 앞에서 넣은 `setfill('0')`이 남아 있다 | `setfill(' ')`로 되돌린다 |
| `3.1`처럼 자릿수가 모자란다 | `fixed` 없이 `setprecision`만 썼다 | `fixed`를 함께 넣는다 |

## 연습문제

정답 코드는 모두 `#include <iostream>`과 `using namespace std;`로 시작하는 기본 틀을 씁니다. 3번만 `using namespace std;` 없이 씁니다. 폭을 맞춘 출력은 공백의 개수까지 출력 예와 같아야 합니다.

### 쉬움

#### 1. 세 줄 출력

출력문 세 개로 다음 세 줄을 출력하세요. 줄바꿈에는 `endl`을 씁니다.

**입력 예**

없음

**출력 예**

```text
게임을 시작합니다.
용사 Arin이 마을에 도착했습니다.
모험을 떠납니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    cout << "게임을 시작합니다." << endl;
    cout << "용사 Arin이 마을에 도착했습니다." << endl;
    cout << "모험을 떠납니다." << endl;
    return 0;
}
```

</details>

#### 2. 문자열과 숫자 잇기

`int level = 7;`, `int gold = 1500;`을 선언하고, 출력문 하나로 다음 한 줄을 출력하세요.

**입력 예**

없음

**출력 예**

```text
레벨 7, 골드 1500
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 7;
    int gold = 1500;

    cout << "레벨 " << level << ", 골드 " << gold << endl;
    return 0;
}
```

`cout`은 조각 사이에 공백을 넣지 않으므로 `"레벨 "`과 `", 골드 "`처럼 문자열 안에 공백을 넣습니다.

</details>

#### 3. `std::` 붙여 쓰기

`using namespace std;`를 쓰지 않고 다음 한 줄을 출력하세요. `int hp = 120;`, `int maxHp = 120;`을 선언해 씁니다.

**입력 예**

없음

**출력 예**

```text
HP: 120 / 120
```

<details><summary>정답</summary>

```cpp
#include <iostream>

int main()
{
    int hp = 120;
    int maxHp = 120;

    std::cout << "HP: " << hp << " / " << maxHp << std::endl;
    return 0;
}
```

`cout`과 `endl` 둘 다 `std` 네임스페이스의 이름이므로 둘 다 `std::`를 붙입니다.

</details>

#### 4. 이름은 왼쪽, 숫자는 오른쪽

몬스터 이름은 여덟 칸의 왼쪽에, HP는 네 칸의 오른쪽에 맞춰 세 줄을 출력하세요. 몬스터는 `Slime` 30, `Goblin` 45, `Orc` 80입니다.

**입력 예**

없음

**출력 예**

```text
Slime     30
Goblin    45
Orc       80
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << left << setw(8) << "Slime" << right << setw(4) << 30 << endl;
    cout << left << setw(8) << "Goblin" << right << setw(4) << 45 << endl;
    cout << left << setw(8) << "Orc" << right << setw(4) << 80 << endl;
    return 0;
}
```

`left`와 `right`는 유지되는 조작자이므로 이름 앞에서 `left`, 숫자 앞에서 `right`로 번갈아 바꿉니다.

</details>

#### 5. 소수 둘째 자리까지

`double hitRate = 92.456;`, `double dodgeRate = 8.5;`를 선언하고, 두 값을 소수 둘째 자리까지 `%`를 붙여 출력하세요.

**입력 예**

없음

**출력 예**

```text
명중률: 92.46%
회피율: 8.50%
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    double hitRate = 92.456;
    double dodgeRate = 8.5;

    cout << fixed << setprecision(2);
    cout << "명중률: " << hitRate << "%" << endl;
    cout << "회피율: " << dodgeRate << "%" << endl;
    return 0;
}
```

`92.456`은 셋째 자리에서 반올림되어 `92.46`이 되고, `8.5`는 모자라는 자리가 0으로 채워져 `8.50`이 됩니다.

</details>

### 보통

#### 6. 영수증

아이템 세 개의 이름, 개수, 단가가 다음 배열에 들어 있습니다.

```cpp
const char* names[3] = { "Potion", "Elixir", "Sword" };
int counts[3] = { 3, 1, 1 };
int prices[3] = { 50, 200, 300 };
```

`for`로 한 줄씩 출력하되, 금액 칸에는 단가 × 개수를 출력하고 마지막에 합계를 출력하세요. 열의 폭은 이름 10칸 왼쪽 정렬, 개수 5칸 오른쪽 정렬, 금액 8칸 오른쪽 정렬입니다. 구분선은 `=` 23개이고 `for`로 출력합니다.

**입력 예**

없음

**출력 예**

```text
Item        Qty   Price
=======================
Potion        3     150
Elixir        1     200
Sword         1     300
=======================
Total               650
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    const char* names[3] = { "Potion", "Elixir", "Sword" };
    int counts[3] = { 3, 1, 1 };
    int prices[3] = { 50, 200, 300 };
    int total = 0;

    cout << left << setw(10) << "Item"
         << right << setw(5) << "Qty" << setw(8) << "Price" << endl;
    for (int i = 0; i < 23; i++)
    {
        cout << "=";
    }
    cout << endl;

    for (int i = 0; i < 3; i++)
    {
        int amount = prices[i] * counts[i];

        cout << left << setw(10) << names[i]
             << right << setw(5) << counts[i] << setw(8) << amount << endl;
        total += amount;
    }

    for (int i = 0; i < 23; i++)
    {
        cout << "=";
    }
    cout << endl;

    cout << left << setw(15) << "Total" << right << setw(8) << total << endl;
    return 0;
}
```

머리글 줄과 내용 줄에 같은 폭 10, 5, 8을 씁니다. 합계 줄의 `Total`은 이름 칸과 개수 칸을 합친 15칸에 맞춥니다.

</details>

#### 7. C 프로그램을 C++로

다음 C 프로그램을 `printf` 없이 `cout`과 조작자로 바꿔 같은 결과를 출력하세요.

```c
#include <stdio.h>

int main(void)
{
    const char *name = "Arin";
    int level = 5;
    int hp = 87;
    int maxHp = 120;
    double expRate = 45.5;
    int stage = 3;

    printf("== STAGE %03d ==\n", stage);
    printf("%-8s Lv.%2d\n", name, level);
    printf("HP  %4d / %4d\n", hp, maxHp);
    printf("EXP %6.1f%%\n", expRate);
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
== STAGE 003 ==
Arin     Lv. 5
HP    87 /  120
EXP   45.5%
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    const char* name = "Arin";
    int level = 5;
    int hp = 87;
    int maxHp = 120;
    double expRate = 45.5;
    int stage = 3;

    cout << "== STAGE " << setfill('0') << setw(3) << stage << setfill(' ') << " ==" << endl;
    cout << left << setw(8) << name << right << " Lv." << setw(2) << level << endl;
    cout << "HP  " << setw(4) << hp << " / " << setw(4) << maxHp << endl;
    cout << "EXP " << fixed << setprecision(1) << setw(6) << expRate << "%" << endl;
    return 0;
}
```

| `printf` | `cout` |
|---|---|
| `%03d` | `setfill('0') << setw(3)`, 출력 뒤 `setfill(' ')` |
| `%-8s` | `left << setw(8)`, 출력 뒤 `right` |
| `%2d`, `%4d` | `setw(2)`, `setw(4)` |
| `%6.1f` | `fixed << setprecision(1) << setw(6)` |
| `%%` | `"%"` |

`left`를 넣은 뒤 `right`로 되돌리지 않으면 `setw(2) << level`이 왼쪽에 붙어 `Lv.5 `가 됩니다.

</details>

#### 8. HP 바

세 캐릭터의 이름, 현재 HP, 최대 HP가 다음 배열에 들어 있습니다.

```cpp
const char* names[3] = { "Arin", "Bora", "Slime" };
int hps[3] = { 120, 45, 9 };
int maxHps[3] = { 120, 90, 30 };
```

캐릭터마다 열 칸짜리 HP 바를 출력하세요. 채워진 칸의 수는 `hp * 10 / maxHp`이고, 채워진 칸은 `#`, 빈 칸은 `-`로 그립니다. 이름은 일곱 칸 왼쪽 정렬, 두 HP는 세 칸 오른쪽 정렬입니다.

**입력 예**

없음

**출력 예**

```text
Arin   [##########] 120 / 120
Bora   [#####-----]  45 /  90
Slime  [###-------]   9 /  30
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    const char* names[3] = { "Arin", "Bora", "Slime" };
    int hps[3] = { 120, 45, 9 };
    int maxHps[3] = { 120, 90, 30 };

    for (int i = 0; i < 3; i++)
    {
        int filled = hps[i] * 10 / maxHps[i];

        cout << left << setw(7) << names[i] << right << "[";
        for (int j = 0; j < 10; j++)
        {
            if (j < filled)
            {
                cout << "#";
            }
            else
            {
                cout << "-";
            }
        }
        cout << "] " << setw(3) << hps[i] << " / " << setw(3) << maxHps[i] << endl;
    }
    return 0;
}
```

`hps[i] * 10 / maxHps[i]`는 정수 나눗셈이라 소수 부분이 버려집니다. `Slime`은 9 × 10 / 30 = 3칸입니다. 곱셈을 먼저 해야 하며, `hps[i] / maxHps[i] * 10`으로 쓰면 나눗셈이 먼저 0이 되어 바가 비어 버립니다.

</details>

### 어려움

#### 9. 테두리가 있는 상태창

다음 변수로 테두리가 있는 상태창을 출력하세요.

```cpp
const char* name = "Arin";
int level = 5;
int hp = 87;
int maxHp = 120;
int attack = 15;
int bonus = 10;
double critRate = 25.0;
```

- 테두리의 가로줄은 `+`, `-` 22개, `+`이고 `for`를 쓰는 함수로 출력합니다.
- 내용 줄은 `| `, 여덟 칸 왼쪽 정렬 항목 이름, 열두 칸 오른쪽 정렬 값, ` |`의 순서입니다.
- `HP` 줄의 값은 `현재 / 최대`, `Attack` 줄의 값은 `공격력 (+보너스)`, `Crit` 줄의 값은 소수 첫째 자리와 `%`입니다. 세 줄 모두 값 전체가 열두 칸의 오른쪽에 붙어야 합니다.

**입력 예**

없음

**출력 예**

```text
+----------------------+
|        STATUS        |
+----------------------+
| Name            Arin |
| Level              5 |
| HP          87 / 120 |
| Attack      15 (+10) |
| Crit           25.0% |
+----------------------+
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

void PrintBorder()
{
    cout << "+";
    for (int i = 0; i < 22; i++)
    {
        cout << "-";
    }
    cout << "+" << endl;
}

int main()
{
    const char* name = "Arin";
    int level = 5;
    int hp = 87;
    int maxHp = 120;
    int attack = 15;
    int bonus = 10;
    double critRate = 25.0;

    PrintBorder();
    cout << "|        STATUS        |" << endl;
    PrintBorder();

    cout << "| " << left << setw(8) << "Name"
         << right << setw(12) << name << " |" << endl;

    cout << "| " << left << setw(8) << "Level"
         << right << setw(12) << level << " |" << endl;

    cout << "| " << left << setw(8) << "HP"
         << right << setw(6) << hp << " / " << setw(3) << maxHp << " |" << endl;

    cout << "| " << left << setw(8) << "Attack"
         << right << setw(6) << attack
         << " (" << showpos << bonus << noshowpos << ")" << " |" << endl;

    cout << "| " << left << setw(8) << "Crit"
         << right << setw(11) << fixed << setprecision(1) << critRate << "%" << " |" << endl;

    PrintBorder();
    return 0;
}
```

값이 여러 조각으로 이루어진 줄은 조각들의 글자 수를 더해 열두 칸이 되도록 첫 조각의 폭을 정합니다.

| 줄 | 조각 | 글자 수 |
|---|---|---|
| `HP` | `setw(6)` 현재 HP, ` / `, `setw(3)` 최대 HP | 6 + 3 + 3 = 12 |
| `Attack` | `setw(6)` 공격력, ` (`, `+10`, `)` | 6 + 2 + 3 + 1 = 12 |
| `Crit` | `setw(11)` 확률, `%` | 11 + 1 = 12 |

제목 줄은 가운데에 맞추는 조작자가 없으므로 `STATUS` 앞뒤에 공백을 여덟 칸씩 넣은 문자열로 출력합니다.

</details>

#### 10. 구구단 표

중첩 `for`로 구구단 2\~9단을 한 표로 출력하세요. 가로로 2단부터 9단까지 놓고, 세로로 곱하는 수 1부터 9까지 내려갑니다. 한 칸은 `단x수=결과` 모양이고 결과는 두 칸 폭에 오른쪽으로 맞춥니다. 칸과 칸 사이는 공백 두 칸이고, 줄 끝에는 공백이 없습니다.

**입력 예**

없음

**출력 예**

```text
2x1= 2  3x1= 3  4x1= 4  5x1= 5  6x1= 6  7x1= 7  8x1= 8  9x1= 9
2x2= 4  3x2= 6  4x2= 8  5x2=10  6x2=12  7x2=14  8x2=16  9x2=18
2x3= 6  3x3= 9  4x3=12  5x3=15  6x3=18  7x3=21  8x3=24  9x3=27
2x4= 8  3x4=12  4x4=16  5x4=20  6x4=24  7x4=28  8x4=32  9x4=36
2x5=10  3x5=15  4x5=20  5x5=25  6x5=30  7x5=35  8x5=40  9x5=45
2x6=12  3x6=18  4x6=24  5x6=30  6x6=36  7x6=42  8x6=48  9x6=54
2x7=14  3x7=21  4x7=28  5x7=35  6x7=42  7x7=49  8x7=56  9x7=63
2x8=16  3x8=24  4x8=32  5x8=40  6x8=48  7x8=56  8x8=64  9x8=72
2x9=18  3x9=27  4x9=36  5x9=45  6x9=54  7x9=63  8x9=72  9x9=81
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    for (int i = 1; i <= 9; i++)
    {
        for (int dan = 2; dan <= 9; dan++)
        {
            cout << dan << "x" << i << "=" << setw(2) << dan * i;
            if (dan < 9)
            {
                cout << "  ";
            }
        }
        cout << endl;
    }
    return 0;
}
```

- 한 줄에 여러 단이 가로로 놓이므로 바깥 반복문이 곱하는 수 `i`이고 안쪽 반복문이 단 `dan`입니다. 단을 바깥에 두면 한 단이 한 줄에 가로로 늘어선 표가 됩니다.
- 결과에 `setw(2)`를 주어야 한 자리 결과와 두 자리 결과가 섞여도 칸의 너비가 여섯 글자로 같아집니다.
- 마지막 단 뒤에는 공백을 출력하지 않도록 `if`로 구분합니다.

</details>

---

... / [다음 문서 >>](./02-variables.md)

[상위 문서로 돌아가기](./README.md)
