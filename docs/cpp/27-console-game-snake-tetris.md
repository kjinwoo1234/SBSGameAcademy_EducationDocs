# Chapter 27 콘솔 제어로 뱀/테트리스 만들기

## 학습 목표

- 콘솔의 원하는 위치에 원하는 색으로 글자를 찍고 커서를 숨길 수 있다.
- 키 입력을 기다리지 않고 확인하는 방법으로 실시간 입력을 처리할 수 있다.
- 입력, 갱신, 그리기, 대기로 이루어진 게임 루프를 일정한 속도로 돌릴 수 있다.
- 바뀐 칸만 다시 그려 깜빡임 없는 화면을 만들 수 있다.
- `deque`와 난수로 뱀 게임을 완성할 수 있다.
- 2차원 격자와 블록 모양 데이터로 테트리스의 이동, 회전, 충돌, 줄 삭제를 구현할 수 있다.
- 두 게임이 같은 구조를 공유하도록 클래스를 설계할 수 있다.

## 본문

### 27-1 만들 게임과 구조

콘솔 창 하나에서 돌아가는 게임 두 개를 만듭니다. 먼저 콘솔을 다루는 도구와 게임 루프를 만들고, 그 위에 뱀 게임과 테트리스를 차례로 올립니다. 마지막에는 메뉴에서 둘 중 하나를 골라 실행하는 프로그램 하나로 묶습니다.

콘솔의 글자 위치와 색을 바꾸는 기능은 표준 C++에 없습니다. 운영체제가 따로 제공하는 함수를 써야 하므로, 이 프로젝트는 **Windows에서만** 빌드되고 실행됩니다.

완성한 뱀 게임은 이렇게 보입니다. `O`가 머리, `o`가 몸통, `*`가 먹이입니다.

```text
####################
#                  #
#                  #
# Oooooo           #
#              *   #
#                  #
#                  #
#                  #
#                  #
#                  #
#                  #
####################
SCORE 10  BEST 0
```

완성한 테트리스는 이렇게 보입니다. 블록 한 칸을 `[]` 두 글자로 그리고, 빈칸은 ` .`으로 그립니다. 오른쪽에는 다음 블록과 점수가 나옵니다.

```text
######################
# . . . . . . . . . .#  NEXT
# . . . . . . . . . .#
# . . . . .[][] . . .#  [][][][]
# . . . . .[][] . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  SCORE 0
# . . . . . . . . . .#  LINES 0
# . . . . . . . . . .#  LEVEL 1
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  Left/Right: move
# . . . . . . . . . .#  Up: rotate
# . . . . . . . . . .#  Down: soft drop
# . . . . . . . . . .#  Space: hard drop
# . . . . . . . . . .#  ESC: quit
# . . . . . . . . . .#
# . . . . . . . . . .#
# . .[] . . . . . . .#
#[][][] . . . . . . .#
######################
```

테트리스 화면은 가로 40칸, 세로 22줄을 씁니다. 콘솔 창이 적어도 가로 80칸, 세로 25줄이면 두 게임이 모두 들어갑니다. Windows 콘솔 창의 기본 크기는 이보다 크므로 따로 바꿀 필요는 없습니다.

프로젝트는 폴더별로 나눕니다.

```text
ConsoleGames/
├─ CMakeLists.txt
├─ main.cpp                  메뉴와 main 함수
├─ console/
│  ├─ Console.h              콘솔 도구의 선언
│  └─ Console.cpp            Windows 함수를 부르는 곳
├─ core/
│  ├─ Vec2.h                 좌표 구조체와 연산자
│  ├─ IGame.h                게임 인터페이스와 Run 선언
│  └─ IGame.cpp              게임 루프 Run의 정의
├─ snake/
│  ├─ SnakeGame.h
│  └─ SnakeGame.cpp
├─ tetris/
│  ├─ TetrisGame.h
│  └─ TetrisGame.cpp
└─ tests/
   ├─ move_check.cpp         테트리스 규칙 확인 프로그램
   ├─ rotate_check.cpp
   └─ lines_check.cpp
```

새로 배우는 것은 콘솔 함수, 기다리지 않는 키 입력, 시간 재기 세 가지뿐입니다. 나머지는 모두 Chapter 26까지 배운 문법입니다.

| 부분 | 쓰는 문법 | Chapter |
|---|---|---|
| `console`, `snake`, `tetris` 네임스페이스와 헤더 분리 | 네임스페이스, 이름 없는 네임스페이스, `#pragma once` | 11, 24 |
| `Color`, `Key`, `Direction` | `enum class` | 04 |
| `Vec2`의 `+`, `==` | 연산자 오버로딩 | 17 |
| `IGame`과 `Run` | 순수 가상 함수, 인터페이스, 참조 매개변수 | 08, 15 |
| 색과 커서를 되돌리는 `ConsoleGuard` | RAII | 20 |
| `Write`의 문자열 매개변수 | `string_view` | 23 |
| 뱀의 몸통 | `deque` | 18 |
| 먹이 위치, 블록 순서 | `<random>`, `shuffle` | 19 |
| 충돌 검사 | `any_of`, `none_of`, 람다 | 19 |
| 최고 점수 저장 | `ifstream`, `ofstream` | 12 |
| 테트리스 판 | `array`의 `array` | 06 |
| 빌드와 확인 프로그램 | CMake 라이브러리 타깃, CTest | 25, 26 |

### 27-2 콘솔 창 다루기: 커서 이동

`cout`은 글자를 언제나 커서가 있는 자리에 씁니다. 커서는 글자를 쓸 때마다 오른쪽으로 한 칸 가고, 줄바꿈을 만나면 다음 줄 맨 앞으로 갑니다. 게임 화면을 그리려면 이 커서를 원하는 칸으로 직접 옮길 수 있어야 합니다.

Windows는 콘솔을 다루는 함수를 `<windows.h>` 헤더로 제공합니다. 처음 보는 이름이 많으므로 표로 먼저 정리합니다.

| 이름 | 뜻 |
|---|---|
| `HANDLE` | **핸들**. 운영체제가 관리하는 대상(창, 파일 등)을 가리키는 번호표. 함수에 이 번호표를 넘겨 "이 대상에 이 일을 해 달라"고 요청함 |
| `GetStdHandle(STD_OUTPUT_HANDLE)` | 이 프로그램의 표준 출력, 곧 콘솔 화면의 핸들을 돌려줌 |
| `COORD` | 칸 위치를 담는 구조체. 멤버는 `X`(열), `Y`(줄) |
| `SHORT` | Windows가 붙인 `short`의 다른 이름. 2바이트 정수 |
| `WORD` | Windows가 붙인 `unsigned short`의 다른 이름. 2바이트 부호 없는 정수 |
| `SetConsoleCursorPosition(핸들, 위치)` | 콘솔의 커서를 그 위치로 옮김 |

좌표는 왼쪽 위 칸이 `(0, 0)`입니다. `X`는 오른쪽으로 갈수록, `Y`는 아래로 갈수록 커집니다. 수학 시간의 좌표와 달리 `Y`가 아래쪽으로 커진다는 점에 주의합니다.

```text
      X →  0 1 2 3 4 5 6 7 8 9 ...
Y  0       (0, 0)
↓  1
   2                         (10, 2)은 이 줄의 11번째 칸
```

세 위치에 글자를 찍어 봅니다.

```cpp
#include <iostream>
#include <windows.h>
using namespace std;

void MoveTo(int x, int y)
{
    HANDLE handle = GetStdHandle(STD_OUTPUT_HANDLE);
    COORD pos = {static_cast<SHORT>(x), static_cast<SHORT>(y)};
    SetConsoleCursorPosition(handle, pos);
}

int main()
{
    MoveTo(0, 0);
    cout << "(0, 0)" << flush;
    MoveTo(10, 2);
    cout << "(10, 2)" << flush;
    MoveTo(4, 5);
    cout << "(4, 5)" << flush;
    MoveTo(0, 7);
    return 0;
}
```

**실행 결과**

```text
(0, 0)

          (10, 2)


    (4, 5)
```

- 글자를 찍은 순서와 상관없이 각 글자는 `MoveTo`로 옮긴 칸에서 시작합니다. `(10, 2)`는 셋째 줄의 열한 번째 칸부터 찍혔습니다.
- `COORD`의 멤버는 `SHORT`이므로 `int`를 그대로 넣으면 축소 변환이 됩니다. 중괄호 초기화는 축소 변환을 허락하지 않으므로 `static_cast<SHORT>`로 바꿔 넣습니다.
- 마지막의 `MoveTo(0, 7)`은 프로그램이 끝난 뒤 Visual Studio가 찍는 안내 문장이 그림 위에 겹치지 않도록 커서를 그림 아래로 내려 둡니다.

**`flush`를 붙이는 이유**

`cout`은 글자를 곧바로 화면에 보내지 않고 **출력 버퍼**에 모아 두었다가 한꺼번에 내보낼 수 있습니다. 반면 `SetConsoleCursorPosition`은 버퍼를 거치지 않고 커서를 바로 옮깁니다. 먼저 쓴 글자가 버퍼에 남은 채로 커서가 먼저 움직이면, 그 글자는 옮긴 뒤의 자리에 찍힙니다. `flush`는 버퍼에 남은 글자를 지금 바로 내보내는 조작자입니다. 커서를 옮기기 전에 버퍼를 비워 두면 글자가 항상 의도한 칸에 찍힙니다.

`endl`은 `'\n'`을 쓰고 `flush`까지 하는 조작자입니다. 게임 화면에서는 줄을 바꿀 일이 거의 없으므로 `flush`만 씁니다. 여러 줄을 이어서 찍는 확인용 프로그램에서는 줄마다 버퍼를 비울 필요가 없으므로 `'\n'`을 씁니다.

### 27-3 색과 커서 숨기기

**글자 색 바꾸기**

`SetConsoleTextAttribute(핸들, 속성)`은 그 뒤에 찍는 글자의 색을 정합니다. 속성 값은 비트 플래그입니다. 아래 네 비트를 `|`로 섞어 색을 만듭니다.

| 플래그 | 값 | 뜻 |
|---|---|---|
| `FOREGROUND_BLUE` | `0x1` | 파랑 성분 |
| `FOREGROUND_GREEN` | `0x2` | 초록 성분 |
| `FOREGROUND_RED` | `0x4` | 빨강 성분 |
| `FOREGROUND_INTENSITY` | `0x8` | 밝게 |

```text
비트       3      2    1     0
          밝게   빨강  초록  파랑
0x7  =     0      1    1     1     → 회색. 콘솔의 기본 글자색
0xA  =     1      0    1     0     → 밝은 초록
0xE  =     1      1    1     0     → 밝은 노랑. 빨강 + 초록
```

빨강과 초록을 섞으면 노랑, 초록과 파랑을 섞으면 청록, 빨강과 파랑을 섞으면 자홍이 됩니다. 배경색은 `BACKGROUND_RED`처럼 이름이 `BACKGROUND_`로 시작하는 플래그로 같은 방식으로 정합니다.

게임 코드가 매번 플래그를 조합하지 않도록 `enum class Color`를 만들고, 각 값을 속성 값으로 바꾸는 배열을 둡니다. 열거형의 값은 0부터 차례로 매겨지므로 `static_cast<int>(color)`를 배열의 인덱스로 쓸 수 있습니다.

**커서 숨기기**

콘솔은 커서 자리에 밑줄을 깜빡여 보여 줍니다. 게임 화면에서는 이 깜빡임이 방해가 되므로 숨깁니다. 커서 모양은 `CONSOLE_CURSOR_INFO` 구조체에 담겨 있습니다.

| 멤버 | 뜻 |
|---|---|
| `dwSize` | 커서가 칸을 채우는 비율, 1\~100 |
| `bVisible` | 보이면 참, 숨기면 거짓. 자료형 `BOOL`은 Windows가 쓰는 `int` 크기의 참거짓 |

`GetConsoleCursorInfo`로 지금 값을 읽고, `bVisible`만 바꾼 뒤 `SetConsoleCursorInfo`로 돌려줍니다. 다른 멤버를 건드리지 않으려고 먼저 읽습니다.

**끝날 때 되돌리기**

색을 바꾸고 커서를 숨긴 채 프로그램이 끝나면, 그 콘솔 창에서 다음에 실행하는 프로그램도 같은 색과 숨은 커서로 시작합니다. 프로그램이 어떤 경로로 끝나든 원래대로 되돌리도록 RAII 클래스 `ConsoleGuard`를 만듭니다. 생성자에서 커서를 숨기고, 소멸자에서 색을 회색으로 되돌리고 커서를 다시 보입니다. `main` 맨 앞에 지역 변수로 하나 만들어 두면 `main`이 끝날 때 소멸자가 불립니다.

```cpp
#include <iostream>
#include <windows.h>
using namespace std;

enum class Color
{
    Gray, White, Red, Green, Blue, Yellow, Cyan, Magenta
};

const WORD Attributes[] = {
    FOREGROUND_RED | FOREGROUND_GREEN | FOREGROUND_BLUE,
    FOREGROUND_RED | FOREGROUND_GREEN | FOREGROUND_BLUE | FOREGROUND_INTENSITY,
    FOREGROUND_RED | FOREGROUND_INTENSITY,
    FOREGROUND_GREEN | FOREGROUND_INTENSITY,
    FOREGROUND_BLUE | FOREGROUND_INTENSITY,
    FOREGROUND_RED | FOREGROUND_GREEN | FOREGROUND_INTENSITY,
    FOREGROUND_GREEN | FOREGROUND_BLUE | FOREGROUND_INTENSITY,
    FOREGROUND_RED | FOREGROUND_BLUE | FOREGROUND_INTENSITY,
};

void MoveTo(int x, int y)
{
    COORD pos = {static_cast<SHORT>(x), static_cast<SHORT>(y)};
    SetConsoleCursorPosition(GetStdHandle(STD_OUTPUT_HANDLE), pos);
}

void SetColor(Color color)
{
    SetConsoleTextAttribute(GetStdHandle(STD_OUTPUT_HANDLE), Attributes[static_cast<int>(color)]);
}

void SetCursorVisible(bool visible)
{
    CONSOLE_CURSOR_INFO info;
    GetConsoleCursorInfo(GetStdHandle(STD_OUTPUT_HANDLE), &info);
    info.bVisible = visible;
    SetConsoleCursorInfo(GetStdHandle(STD_OUTPUT_HANDLE), &info);
}

class ConsoleGuard
{
public:
    ConsoleGuard()
    {
        SetCursorVisible(false);
    }

    ~ConsoleGuard()
    {
        SetColor(Color::Gray);
        SetCursorVisible(true);
    }
};

int main()
{
    ConsoleGuard guard;

    const char* names[8] = {"Gray", "White", "Red", "Green", "Blue", "Yellow", "Cyan", "Magenta"};
    for (int i = 0; i < 8; i++)
    {
        MoveTo(2 + (i % 4) * 10, 1 + (i / 4) * 2);
        SetColor(static_cast<Color>(i));
        cout << names[i] << flush;
    }

    MoveTo(0, 5);
    return 0;
}
```

**실행 결과**

```text

  Gray      White     Red       Green

  Blue      Yellow    Cyan      Magenta
```

![여덟 색 이름이 각자 그 색으로 찍힌 콘솔 창](./img/27-color-01-eight.png)

화면에서는 각 이름이 그 이름의 색으로 찍힙니다. 콘솔 창이 기억하는 속성 값을 칸마다 읽으면 다음과 같습니다.

| 글자 | 속성 값 | 색 |
|---|---|---|
| `Gray` | `0x7` | 회색 |
| `White` | `0xF` | 밝은 흰색 |
| `Red` | `0xC` | 밝은 빨강 |
| `Green` | `0xA` | 밝은 초록 |
| `Blue` | `0x9` | 밝은 파랑 |
| `Yellow` | `0xE` | 밝은 노랑 |
| `Cyan` | `0xB` | 밝은 청록 |
| `Magenta` | `0xD` | 밝은 자홍 |

- `i % 4`는 열, `i / 4`는 줄을 정합니다. 네 개씩 두 줄로 나뉘어 찍혔습니다.
- 실행하는 동안에는 커서가 보이지 않습니다. 프로그램이 끝나면 `guard`의 소멸자가 색을 회색 `0x7`로, 커서를 보이는 상태로 되돌립니다. 그래서 그 뒤에 찍히는 Visual Studio의 안내 문장은 회색으로 나오고 커서도 다시 깜빡입니다.

### 27-4 `Console` 클래스 정리

지금까지 만든 함수를 게임마다 다시 쓰지 않도록 `console` 네임스페이스 하나에 모아 헤더와 소스로 나눕니다. Windows 함수는 클래스로 감쌀 상태가 없으므로 자유 함수로 둡니다.

```cpp
// console/Console.h
#pragma once
#include <string_view>

namespace console
{
    enum class Color
    {
        Gray, White, Red, Green, Blue, Yellow, Cyan, Magenta
    };

    enum class Key
    {
        None, Up, Down, Left, Right, Space, Enter, Escape, R, Other
    };

    void MoveTo(int x, int y);
    void SetColor(Color color);
    void Put(int x, int y, char c, Color color = Color::Gray);
    void Write(int x, int y, std::string_view text, Color color = Color::Gray);
    void DrawBox(int x, int y, int width, int height, Color color = Color::Gray);
    void Clear();
    void HideCursor();
    void ShowCursor();

    Key ToKey(int code, bool extended);
    Key ReadKey();
    void Wait(int ms);

    class ConsoleGuard
    {
    public:
        ConsoleGuard();
        ~ConsoleGuard();
    };
}
```

| 함수 | 하는 일 |
|---|---|
| `MoveTo(x, y)` | 커서를 `(x, y)`로 옮김 |
| `SetColor(color)` | 다음에 찍을 글자의 색을 정함 |
| `Put(x, y, c, color)` | `(x, y)`에 글자 하나를 그 색으로 찍음 |
| `Write(x, y, text, color)` | `(x, y)`부터 문자열을 그 색으로 찍음 |
| `DrawBox(x, y, w, h, color)` | `#`로 테두리 상자를 그림. 27-7에서 만듦 |
| `Clear()` | 화면 전체를 지움 |
| `HideCursor()`, `ShowCursor()` | 커서를 숨기거나 보임 |
| `ToKey`, `ReadKey`, `Wait` | 키 입력과 대기. 27-5와 27-6에서 만듦 |

`Write`는 `std::string_view`로 받으므로 `"SCORE"` 같은 문자열 리터럴과 `string`을 모두 복사 없이 넘길 수 있습니다. 헤더에는 `using namespace std;`를 쓰지 않으므로 `std::`를 적습니다.

소스 파일입니다. `DrawBox`, `ToKey`, `ReadKey`, `Wait`의 정의는 그 함수를 만드는 절에서 이어서 채웁니다.

```cpp
// console/Console.cpp
#include "console/Console.h"
#include <conio.h>
#include <cstdlib>
#include <iostream>
#include <string>
#include <windows.h>
using namespace std;

namespace console
{
    namespace
    {
        HANDLE Output()
        {
            return GetStdHandle(STD_OUTPUT_HANDLE);
        }

        const WORD Attributes[] = {
            FOREGROUND_RED | FOREGROUND_GREEN | FOREGROUND_BLUE,
            FOREGROUND_RED | FOREGROUND_GREEN | FOREGROUND_BLUE | FOREGROUND_INTENSITY,
            FOREGROUND_RED | FOREGROUND_INTENSITY,
            FOREGROUND_GREEN | FOREGROUND_INTENSITY,
            FOREGROUND_BLUE | FOREGROUND_INTENSITY,
            FOREGROUND_RED | FOREGROUND_GREEN | FOREGROUND_INTENSITY,
            FOREGROUND_GREEN | FOREGROUND_BLUE | FOREGROUND_INTENSITY,
            FOREGROUND_RED | FOREGROUND_BLUE | FOREGROUND_INTENSITY,
        };

        void SetCursorVisible(bool visible)
        {
            CONSOLE_CURSOR_INFO info;
            GetConsoleCursorInfo(Output(), &info);
            info.bVisible = visible;
            SetConsoleCursorInfo(Output(), &info);
        }
    }

    void MoveTo(int x, int y)
    {
        COORD pos = {static_cast<SHORT>(x), static_cast<SHORT>(y)};
        SetConsoleCursorPosition(Output(), pos);
    }

    void SetColor(Color color)
    {
        SetConsoleTextAttribute(Output(), Attributes[static_cast<int>(color)]);
    }

    void Put(int x, int y, char c, Color color)
    {
        MoveTo(x, y);
        SetColor(color);
        cout << c << flush;
    }

    void Write(int x, int y, string_view text, Color color)
    {
        MoveTo(x, y);
        SetColor(color);
        cout << text << flush;
    }

    void Clear()
    {
        SetColor(Color::Gray);
        system("cls");
    }

    void HideCursor()
    {
        SetCursorVisible(false);
    }

    void ShowCursor()
    {
        SetCursorVisible(true);
    }

    ConsoleGuard::ConsoleGuard()
    {
        HideCursor();
    }

    ConsoleGuard::~ConsoleGuard()
    {
        SetColor(Color::Gray);
        ShowCursor();
    }
}
```

- `Output`, `Attributes`, `SetCursorVisible`은 이 파일 안에서만 쓰는 도우미라서 이름 없는 네임스페이스에 넣었습니다. 다른 파일에서는 이 이름이 보이지 않습니다.
- `Clear`는 `system("cls")`로 콘솔의 `cls` 명령을 실행해 화면을 지웁니다. 지우기 전에 색을 회색으로 돌려 두는 이유는, 지운 빈칸도 그 순간의 속성 값으로 채워지기 때문입니다.
- `<windows.h>`는 `Console.cpp`에서만 포함합니다. 이 헤더는 아주 많은 이름과 함께 `min`, `max` 같은 매크로까지 만들어서 `std::max` 같은 코드와 부딪칠 수 있습니다. 게임 코드는 `Console.h`만 보므로 Windows의 이름을 하나도 모른 채로 화면을 다룹니다.
- 키보드 함수가 든 `<conio.h>`는 27-5의 `ReadKey`가 씁니다.

Visual Studio 프로젝트에서 빌드할 때는 솔루션 탐색기에서 폴더 구조대로 파일을 추가하고, 프로젝트 → 속성 → C/C++ → 일반 → 「추가 포함 디렉터리」에 `$(ProjectDir)`를 넣습니다. 24-15에서 `$(ProjectDir)include`를 넣었던 것과 같은 설정이고, 이 프로젝트는 헤더를 `include` 폴더에 따로 모으지 않으므로 프로젝트 폴더 자체를 넣습니다. 그래야 어느 폴더의 파일에서든 `#include "console/Console.h"`처럼 프로젝트 폴더를 기준으로 헤더를 찾습니다. CMake로 빌드할 때의 설정은 27-18에서 만듭니다.

도구를 써 보는 `main.cpp`입니다.

```cpp
// main.cpp
#include "console/Console.h"

int main()
{
    console::ConsoleGuard guard;
    console::Clear();

    console::Write(2, 1, "CONSOLE TOOLKIT", console::Color::White);
    console::Put(2, 3, '@', console::Color::Yellow);
    console::Write(4, 3, "Arin HP 120/120");
    console::Put(2, 4, '*', console::Color::Red);
    console::Write(4, 4, "Slime HP 30/30");

    console::MoveTo(0, 6);
    return 0;
}
```

**실행 결과**

```text

  CONSOLE TOOLKIT

  @ Arin HP 120/120
  * Slime HP 30/30
```

제목은 흰색, `@`는 노랑, `*`는 빨강으로 찍히고 나머지는 회색입니다. 색을 넘기지 않은 `Write`는 기본 인자 `Color::Gray`를 씁니다. 함수마다 위치와 색을 함께 받으므로 직전에 어떤 색을 썼는지 신경 쓰지 않아도 됩니다.

게임 그림은 `#`, `O`, `o`, `*`, `[]`처럼 ASCII 글자만 씁니다. 한글이나 `■` 같은 기호는 글꼴과 설정에 따라 한 칸을 차지하기도 하고 두 칸을 차지하기도 해서, 좌표 계산이 어긋납니다. ASCII 글자는 언제나 한 칸이므로 `x` 좌표와 화면의 열이 정확히 맞습니다.

### 27-5 기다리지 않는 키 입력

`cin >> x`는 사용자가 값을 입력하고 Enter를 누를 때까지 프로그램을 멈춥니다. 게임에서는 키를 누르지 않아도 뱀이 계속 움직여야 하므로 이 방식을 쓸 수 없습니다. 필요한 것은 "지금 눌린 키가 있으면 읽고, 없으면 바로 넘어가는" 입력입니다.

Visual Studio의 `<conio.h>` 헤더가 이런 함수를 제공합니다.

| 함수 | 하는 일 |
|---|---|
| `_kbhit()` | 눌렸지만 아직 읽지 않은 키가 있으면 0이 아닌 값, 없으면 0을 돌려줌. 기다리지 않음 |
| `_getch()` | 키 하나를 읽어 코드를 `int`로 돌려줌. 화면에 글자를 찍지 않고 Enter도 기다리지 않음 |

`_kbhit()`로 먼저 확인하고, 참일 때만 `_getch()`를 부르면 프로그램이 멈추지 않습니다. 눌린 키가 어떤 코드로 들어오는지 찍어 봅니다. 프로그램은 `Sleep(10)`을 200번 하는 동안, 2초 남짓 돌면서 들어온 코드를 모두 찍고 끝납니다.

```cpp
#include <conio.h>
#include <iostream>
#include <windows.h>
using namespace std;

int main()
{
    for (int i = 0; i < 200; i++)
    {
        while (_kbhit())
        {
            cout << _getch() << ' ' << flush;
        }
        Sleep(10);
    }
    return 0;
}
```

`Sleep(ms)`는 `<windows.h>`의 함수로, 주어진 밀리초 동안 프로그램을 멈춥니다. 그사이에 `r`, `↑`, Space, Esc, Enter, `p`를 차례로 눌렀습니다.

**실행 결과(한 예)**

```text
114 224 72 32 27 13 112
```

- 글자 키는 ASCII 코드 하나로 들어옵니다. `r`은 114, Space는 32, Esc는 27, Enter는 13, `p`는 112입니다.
- `↑`는 코드 두 개, `224`와 `72`로 들어왔습니다. 화살표처럼 글자가 없는 키는 먼저 `224`(또는 `0`)를 보내고, 이어서 어떤 키인지 나타내는 코드를 보냅니다.

| 키 | 첫 코드 | 둘째 코드 |
|---|---|---|
| `↑` | 224 | 72 |
| `↓` | 224 | 80 |
| `←` | 224 | 75 |
| `→` | 224 | 77 |

그래서 `224`나 `0`을 읽으면 반드시 한 번 더 읽어 둘째 코드를 봐야 합니다. 그러지 않으면 `72`가 다음 키로 읽혀 대문자 `H`(72)를 누른 것처럼 처리됩니다.

게임 코드가 숫자 코드를 다루지 않도록 `Key` 열거형으로 바꾸는 함수 두 개를 `Console.cpp`에 넣습니다.

```cpp
// console/Console.cpp 에 추가
    Key ToKey(int code, bool extended)
    {
        if (extended)
        {
            switch (code)
            {
            case 72:
                return Key::Up;
            case 80:
                return Key::Down;
            case 75:
                return Key::Left;
            case 77:
                return Key::Right;
            default:
                return Key::Other;
            }
        }

        switch (code)
        {
        case ' ':
            return Key::Space;
        case '\r':
            return Key::Enter;
        case 27:
            return Key::Escape;
        case 'r':
        case 'R':
            return Key::R;
        default:
            return Key::Other;
        }
    }

    Key ReadKey()
    {
        Key last = Key::None;

        while (_kbhit())
        {
            int code = _getch();
            if (code == 0 || code == 224)
            {
                last = ToKey(_getch(), true);
            }
            else
            {
                last = ToKey(code, false);
            }
        }
        return last;
    }
```

- `ToKey`는 코드 하나를 `Key`로 바꿉니다. `extended`가 참이면 화살표의 둘째 코드로 읽습니다. Enter는 `'\r'`(13)로 들어옵니다.
- `ReadKey`는 쌓인 키를 모두 읽고 **마지막 키** 하나를 돌려줍니다. 눌린 키가 없으면 `Key::None`입니다. 키를 꾹 누르고 있으면 같은 키가 빠르게 반복해서 쌓이는데, 하나씩만 꺼내면 손을 뗀 뒤에도 쌓인 키 때문에 한참 더 움직입니다. 한 번에 비우면 이런 밀림이 없습니다.

`@`를 화살표로 움직여 봅니다.

```cpp
// main.cpp
#include "console/Console.h"

int main()
{
    console::ConsoleGuard guard;
    console::Clear();
    console::Write(0, 0, "Arrow keys: move  ESC: quit");

    int x = 10;
    int y = 5;
    console::Put(x, y, '@', console::Color::Yellow);

    while (true)
    {
        console::Key key = console::ReadKey();
        if (key == console::Key::Escape)
        {
            break;
        }

        int nextX = x;
        int nextY = y;
        if (key == console::Key::Left && x > 0)
        {
            nextX--;
        }
        else if (key == console::Key::Right && x < 39)
        {
            nextX++;
        }
        else if (key == console::Key::Up && y > 1)
        {
            nextY--;
        }
        else if (key == console::Key::Down && y < 15)
        {
            nextY++;
        }

        if (nextX != x || nextY != y)
        {
            console::Put(x, y, ' ');
            x = nextX;
            y = nextY;
            console::Put(x, y, '@', console::Color::Yellow);
        }
        console::Wait(10);
    }

    console::MoveTo(0, 17);
    return 0;
}
```

`→`를 세 번, `↓`를 두 번 눌렀을 때의 화면입니다.

**실행 결과(한 예)**

```text
Arrow keys: move  ESC: quit






             @
```

- `@`는 `(10, 5)`에서 시작해 `(13, 7)`로 옮겨졌습니다. 옛 자리에는 공백을 찍어 지웠으므로 `@`가 하나만 남습니다.
- 반복문은 키가 없어도 멈추지 않고 계속 돕니다. `console::Wait(10)`은 한 바퀴마다 10밀리초 쉬어, 할 일이 없을 때 CPU를 100% 쓰지 않게 합니다. `Wait`는 `Sleep`을 감싼 함수입니다.

```cpp
// console/Console.cpp 에 추가
    void Wait(int ms)
    {
        Sleep(ms);
    }
```

### 27-6 게임 루프와 시간

`@` 예제는 키를 눌러야만 움직였습니다. 게임은 키를 누르지 않아도 시간이 흐르면 상태가 바뀝니다. 이렇게 계속 도는 반복문을 **게임 루프**라고 하고, 루프는 한 바퀴마다 네 가지 일을 합니다.

```text
┌─▶ 1. 입력   : 눌린 키가 있으면 읽는다
│   2. 갱신   : 규칙대로 게임 상태를 한 단계 진행한다 (뱀이 한 칸 전진)
│   3. 그리기 : 바뀐 상태를 화면에 반영한다
│   4. 대기   : 너무 빨리 돌지 않도록 잠시 쉰다
└───────────────┘
```

게임 상태를 한 단계 진행하는 한 번을 **틱**이라고 합니다. 뱀이 150밀리초마다 한 칸 움직인다면 틱의 간격이 150밀리초입니다.

**`Sleep`만 쓰는 루프의 문제**

가장 단순한 모양은 한 바퀴의 끝에서 틱 간격만큼 쉬는 것입니다.

```cpp
while (!over)
{
    Key key = ReadKey();   // 1. 입력
    Update(key);           // 2. 갱신
    Render();              // 3. 그리기
    Sleep(150);            // 4. 대기
}
```

이 루프에는 두 가지 문제가 있습니다.

- 키를 150밀리초에 한 번만 확인합니다. 그 사이에 `↑`와 `←`를 빠르게 눌렀다면 `ReadKey`가 마지막 키 `←`만 돌려주므로 `↑`는 사라집니다. 또 키를 누른 뒤 화면이 반응하기까지 최대 150밀리초가 걸립니다.
- 그리기에 걸린 시간만큼 한 바퀴가 길어집니다. 그리기가 오래 걸리는 순간에는 게임이 느려집니다.

해결책은 **입력은 자주, 갱신은 틱마다** 하는 것입니다. 루프는 5밀리초 정도로 짧게 쉬며 빠르게 돌고, 매번 키를 확인합니다. 대신 갱신은 지난 틱에서 정해진 시간이 지났을 때만 합니다. 시간이 얼마나 지났는지 재려면 시계가 필요합니다.

**`<chrono>`로 시간 재기**

`<chrono>` 헤더의 `chrono::steady_clock`은 한 방향으로만 흐르는 시계입니다. 컴퓨터의 시각을 사용자가 바꿔도 뒤로 가지 않으므로 간격을 재는 데 씁니다.

| 코드 | 뜻 |
|---|---|
| `chrono::steady_clock::now()` | 지금 이 순간. 자료형이 길어서 `auto`로 받음 |
| `now - lastTick` | 두 순간 사이의 시간 간격 |
| `chrono::milliseconds(200)` | 200밀리초라는 간격 |
| `간격 >= chrono::milliseconds(200)` | 간격끼리 비교. 단위가 달라도 알아서 맞춰 비교함 |
| `chrono::duration_cast<chrono::milliseconds>(간격).count()` | 간격을 밀리초 단위 정수로 꺼냄 |

200밀리초마다 틱을 세고, 루프가 몇 바퀴 돌았는지도 세어 봅니다.

```cpp
#include <chrono>
#include <conio.h>
#include <iostream>
#include <windows.h>
using namespace std;

int main()
{
    auto start = chrono::steady_clock::now();
    auto lastTick = start;
    int loops = 0;
    int ticks = 0;

    while (ticks < 5)
    {
        loops++;

        if (_kbhit())
        {
            _getch();
        }

        auto now = chrono::steady_clock::now();
        if (now - lastTick >= chrono::milliseconds(200))
        {
            lastTick = now;
            ticks++;

            auto elapsed = chrono::duration_cast<chrono::milliseconds>(now - start);
            cout << "tick " << ticks << ": " << elapsed.count() << "ms" << endl;
        }

        Sleep(10);
    }

    cout << "loops: " << loops << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
tick 1: 204ms
tick 2: 416ms
tick 3: 631ms
tick 4: 843ms
tick 5: 1057ms
loops: 70
```

- 틱은 약 200밀리초마다 한 번씩 일어났습니다. `Sleep(10)`은 10밀리초보다 조금 더 쉬는 경우가 많아서 몇 밀리초씩 늦게 잡힙니다. 정확한 숫자는 실행할 때마다 다릅니다.
- 틱 다섯 번 동안 루프는 70바퀴 돌았습니다. 틱 한 번 사이에 키를 약 14번 확인한 셈이므로, 키를 빠르게 연달아 눌러도 놓치지 않습니다.

**`IGame` 인터페이스와 `Run`**

뱀과 테트리스는 규칙이 다를 뿐 루프의 모양은 같습니다. 그래서 게임이 채워야 할 함수를 인터페이스로 정하고, 루프는 한 번만 만듭니다.

```cpp
// core/IGame.h
#pragma once
#include "console/Console.h"

class IGame
{
public:
    virtual ~IGame() = default;

    virtual void Init() = 0;
    virtual void HandleInput(console::Key key) = 0;
    virtual void Update() = 0;
    virtual void Render() = 0;
    virtual bool IsOver() const = 0;
    virtual int GetTickMs() const = 0;
};

void Run(IGame& game);
```

| 함수 | 루프에서의 역할 |
|---|---|
| `Init()` | 한 판을 처음 상태로 만듦. 다시 시작할 때도 부름 |
| `HandleInput(key)` | 1. 입력. 키가 들어올 때마다 바로 부름 |
| `Update()` | 2. 갱신. 틱마다 한 번 부름 |
| `Render()` | 3. 그리기. 입력이나 갱신으로 바뀐 것이 있을 때 부름 |
| `IsOver()` | 참이면 루프를 끝냄 |
| `GetTickMs()` | 틱 간격. 점수에 따라 빨라질 수 있도록 매번 물어봄 |

```cpp
// core/IGame.cpp
#include "core/IGame.h"
#include <chrono>
using namespace std;

void Run(IGame& game)
{
    game.Init();
    game.Render();
    auto lastTick = chrono::steady_clock::now();

    while (!game.IsOver())
    {
        bool changed = false;

        console::Key key = console::ReadKey();
        if (key != console::Key::None)
        {
            game.HandleInput(key);
            changed = true;
        }

        auto now = chrono::steady_clock::now();
        if (now - lastTick >= chrono::milliseconds(game.GetTickMs()))
        {
            lastTick = now;
            game.Update();
            changed = true;
        }

        if (changed)
        {
            game.Render();
        }
        console::Wait(5);
    }
}
```

- `Run`은 `IGame&`로 받으므로 `IGame`을 구현한 어떤 게임이든 넘길 수 있습니다. 가상 함수이므로 실제로는 넘긴 게임의 `Update`, `Render`가 불립니다.
- 바뀐 것이 없는 바퀴에서는 `Render`를 부르지 않습니다. 대부분의 바퀴는 키도 틱도 없이 5밀리초 쉬고 지나갑니다.
- 갱신 간격을 매 바퀴 `GetTickMs()`로 물어보므로, 게임이 점수에 따라 다른 값을 돌려주기만 하면 속도가 바뀝니다.

### 27-7 깜빡임 없이 그리기

틱마다 화면을 그리는 가장 쉬운 방법은 `Clear()`로 전부 지우고 처음부터 다시 그리는 것입니다. 이렇게 하면 눈에 띄게 깜빡입니다. `cls`가 화면을 빈칸으로 채운 순간과 다시 그린 순간 사이에 빈 화면이 잠깐 보이기 때문입니다. 게다가 `cls`는 별도의 명령을 실행하므로 느립니다.

깜빡임을 없애는 방법은 **한 번 그린 것은 다시 그리지 않는 것**입니다.

- 벽처럼 변하지 않는 부분은 시작할 때 한 번만 그립니다.
- 움직이는 부분은 옛 자리에 공백을 찍어 지우고, 새 자리에만 다시 찍습니다.

벽을 그리는 도구부터 만듭니다.

```cpp
// console/Console.cpp 에 추가
    void DrawBox(int x, int y, int width, int height, Color color)
    {
        string edge(width, '#');
        Write(x, y, edge, color);
        Write(x, y + height - 1, edge, color);

        for (int row = y + 1; row < y + height - 1; row++)
        {
            Put(x, row, '#', color);
            Put(x + width - 1, row, '#', color);
        }
    }
```

윗변과 아랫변은 `#` 문자열 한 줄로, 양옆은 줄마다 `#` 두 개로 그립니다. `string edge(width, '#')`는 `#`를 `width`개 담은 문자열입니다.

두 방법으로 `@`를 30번 움직이며, 그리는 데 걸린 시간을 더해 비교합니다.

```cpp
// main.cpp
#include "console/Console.h"
#include <chrono>
#include <string>
using namespace std;

const int Frames = 30;

long long DrawAllEveryFrame()
{
    chrono::milliseconds total(0);

    for (int frame = 0; frame < Frames; frame++)
    {
        auto start = chrono::steady_clock::now();
        console::Clear();
        console::DrawBox(0, 0, 30, 10);
        console::Put(1 + frame % 28, 4, '@', console::Color::Yellow);
        total += chrono::duration_cast<chrono::milliseconds>(chrono::steady_clock::now() - start);
        console::Wait(30);
    }
    return total.count();
}

long long DrawChangedOnly()
{
    chrono::milliseconds total(0);
    console::Clear();
    console::DrawBox(0, 0, 30, 10);
    int x = 1;
    console::Put(x, 4, '@', console::Color::Yellow);

    for (int frame = 1; frame < Frames; frame++)
    {
        auto start = chrono::steady_clock::now();
        console::Put(x, 4, ' ');
        x = 1 + frame % 28;
        console::Put(x, 4, '@', console::Color::Yellow);
        total += chrono::duration_cast<chrono::milliseconds>(chrono::steady_clock::now() - start);
        console::Wait(30);
    }
    return total.count();
}

int main()
{
    console::ConsoleGuard guard;

    long long all = DrawAllEveryFrame();
    long long changed = DrawChangedOnly();

    console::Write(0, 11, "cls every frame: " + to_string(all) + "ms");
    console::Write(0, 12, "changed cells  : " + to_string(changed) + "ms");
    console::MoveTo(0, 14);
    return 0;
}
```

**실행 결과(한 예)**

```text
##############################
#                            #
#                            #
#                            #
# @                          #
#                            #
#                            #
#                            #
#                            #
##############################

cls every frame: 572ms
changed cells  : 0ms
```

- 매번 지우고 다시 그린 쪽은 30프레임에 572밀리초, 프레임 하나에 약 19밀리초가 걸렸습니다. 실행해 보면 상자 전체가 계속 깜빡입니다.
- 바뀐 칸만 그린 쪽은 프레임마다 글자 두 개만 찍으므로 밀리초 단위로 재면 0이 나옵니다. 상자는 처음 한 번만 그려졌고 깜빡이지 않습니다.
- 숫자는 컴퓨터와 콘솔 창에 따라 다르지만, 두 방법의 차이는 언제나 이만큼 큽니다.

`Clear()`는 게임을 시작하거나 메뉴로 돌아갈 때처럼 화면 전체가 바뀌는 순간에만 씁니다. 그리는 칸이 많아 바뀐 칸을 추적하기 어려워지면, 보이지 않는 화면에 다 그린 뒤 한 번에 바꿔 보여 주는 이중 버퍼링(`CreateConsoleScreenBuffer`)을 쓰는 것이 다음 단계입니다.

### 27-8 뱀 1단계: 머리 이동과 벽

뱀 게임은 네 단계로 만듭니다. 1단계에서는 머리 한 칸만 움직이며 벽에 닿으면 끝나게 합니다.

**좌표와 방향**

칸의 위치는 `core/Vec2.h`의 `Vec2`로 나타냅니다. 위치에 방향을 더해 다음 위치를 구하고, 두 위치가 같은지 비교하기 위해 `+`와 `==`를 오버로딩합니다. 헤더에 정의하는 짧은 함수이므로 `inline`을 붙입니다.

```cpp
// core/Vec2.h
#pragma once

struct Vec2
{
    int x = 0;
    int y = 0;
};

inline Vec2 operator+(Vec2 a, Vec2 b)
{
    return Vec2{a.x + b.x, a.y + b.y};
}

inline bool operator==(Vec2 a, Vec2 b)
{
    return a.x == b.x && a.y == b.y;
}

inline bool operator!=(Vec2 a, Vec2 b)
{
    return !(a == b);
}
```

방향은 `enum class Direction`으로 두고, 각 방향을 한 칸 이동량 `Vec2`로 바꾸는 `ToVec` 함수를 만듭니다. 화면 좌표는 `y`가 아래로 커지므로 위쪽은 `{0, -1}`입니다.

| `Direction` | `ToVec` 결과 |
|---|---|
| `Up` | `{0, -1}` |
| `Down` | `{0, 1}` |
| `Left` | `{-1, 0}` |
| `Right` | `{1, 0}` |

**판과 벽**

판의 크기는 벽을 포함해 가로 20칸, 세로 12칸입니다. 벽은 `x`가 0이나 19인 칸, `y`가 0이나 11인 칸이므로, 뱀이 다닐 수 있는 칸은 `x`가 1\~18, `y`가 1\~10입니다. 다음 칸이 이 범위를 벗어나면 벽에 부딪힌 것입니다.

```text
x:  0 1 2 ...          18 19
y 0 # # # # # # # # # # # #
  1 #  다닐 수 있는 칸    #
  ...
 10 #                     #
 11 # # # # # # # # # # # #
```

**반대 방향 무시**

오른쪽으로 가는 뱀에게 `←`를 누르면 머리가 바로 뒤의 몸통으로 들어갑니다. 뱀 게임에서는 이 입력을 무시합니다. 두 방향의 `ToVec`를 더해 `{0, 0}`이 되면 서로 반대 방향입니다.

방향은 두 변수로 관리합니다. `m_dir`은 지난 틱에 실제로 움직인 방향이고, `m_nextDir`은 다음 틱에 움직일 방향입니다. 키가 들어오면 `m_nextDir`만 바꾸고, `Update`에서 한 칸 움직이기 직전에 `m_dir = m_nextDir`로 확정합니다. 반대 방향인지는 `m_dir`과 비교합니다. 오른쪽으로 가는 중에 한 틱 안에 `↑`, `←`를 연달아 누르면, `↑`는 받아들여지지만 `←`는 실제 방향 `Right`의 반대라서 무시됩니다. `m_nextDir`과 비교했다면 `←`가 받아들여져 다음 틱에 뱀이 제 몸으로 들어갔을 것입니다.

**코드**

```cpp
// snake/SnakeGame.h
#pragma once
#include "core/IGame.h"
#include "core/Vec2.h"

namespace snake
{
    enum class Direction
    {
        Up, Down, Left, Right
    };

    Vec2 ToVec(Direction dir);

    class SnakeGame : public IGame
    {
    public:
        static constexpr int Width = 20;
        static constexpr int Height = 12;

        void Init() override;
        void HandleInput(console::Key key) override;
        void Update() override;
        void Render() override;
        bool IsOver() const override;
        int GetTickMs() const override;

    private:
        void Turn(Direction dir);

        Vec2 m_head;
        Direction m_dir = Direction::Right;
        Direction m_nextDir = Direction::Right;
        bool m_dead = false;
        bool m_quit = false;

        bool m_fullRedraw = true;
        bool m_moved = false;
        Vec2 m_oldHead;
    };
}
```

- `m_dead`는 벽에 부딪혀 한 판이 끝난 상태이고, `m_quit`는 Esc를 눌러 게임을 빠져나가는 상태입니다. 루프는 `m_quit`가 참일 때만 끝나므로, 죽은 뒤에도 화면은 남아 있습니다.
- 아래쪽 세 멤버는 그리기용입니다. `m_fullRedraw`가 참이면 화면 전체를 처음부터 그리고, 아니면 `m_moved`가 참일 때 옛 머리 `m_oldHead`를 지우고 새 머리만 그립니다.

```cpp
// snake/SnakeGame.cpp
#include "snake/SnakeGame.h"
using namespace std;

namespace snake
{
    Vec2 ToVec(Direction dir)
    {
        switch (dir)
        {
        case Direction::Up:
            return Vec2{0, -1};
        case Direction::Down:
            return Vec2{0, 1};
        case Direction::Left:
            return Vec2{-1, 0};
        default:
            return Vec2{1, 0};
        }
    }

    void SnakeGame::Init()
    {
        m_head = Vec2{7, 5};
        m_dir = Direction::Right;
        m_nextDir = Direction::Right;
        m_dead = false;
        m_quit = false;
        m_fullRedraw = true;
        m_moved = false;
    }

    void SnakeGame::HandleInput(console::Key key)
    {
        if (key == console::Key::Escape)
        {
            m_quit = true;
            return;
        }

        if (m_dead)
        {
            return;
        }

        switch (key)
        {
        case console::Key::Up:
            Turn(Direction::Up);
            break;
        case console::Key::Down:
            Turn(Direction::Down);
            break;
        case console::Key::Left:
            Turn(Direction::Left);
            break;
        case console::Key::Right:
            Turn(Direction::Right);
            break;
        default:
            break;
        }
    }

    void SnakeGame::Turn(Direction dir)
    {
        if (ToVec(dir) + ToVec(m_dir) == Vec2{0, 0})
        {
            return;
        }
        m_nextDir = dir;
    }

    void SnakeGame::Update()
    {
        if (m_dead)
        {
            return;
        }

        m_dir = m_nextDir;
        Vec2 next = m_head + ToVec(m_dir);

        if (next.x <= 0 || next.x >= Width - 1 || next.y <= 0 || next.y >= Height - 1)
        {
            m_dead = true;
            return;
        }

        m_oldHead = m_head;
        m_head = next;
        m_moved = true;
    }

    void SnakeGame::Render()
    {
        if (m_fullRedraw)
        {
            console::Clear();
            console::DrawBox(0, 0, Width, Height);
            console::Put(m_head.x, m_head.y, 'O', console::Color::Green);
            m_fullRedraw = false;
        }
        else if (m_moved)
        {
            console::Put(m_oldHead.x, m_oldHead.y, ' ');
            console::Put(m_head.x, m_head.y, 'O', console::Color::Green);
        }
        m_moved = false;

        if (m_dead)
        {
            console::Write(0, Height, "GAME OVER  ESC: quit", console::Color::Red);
        }
    }

    bool SnakeGame::IsOver() const
    {
        return m_quit;
    }

    int SnakeGame::GetTickMs() const
    {
        return 150;
    }
}
```

```cpp
// main.cpp
#include "console/Console.h"
#include "core/IGame.h"
#include "snake/SnakeGame.h"

int main()
{
    console::ConsoleGuard guard;

    snake::SnakeGame game;
    Run(game);

    console::MoveTo(0, snake::SnakeGame::Height + 2);
    return 0;
}
```

시작하자마자 `←`를 누르고, 이어서 `↑`를 누른 뒤 기다렸습니다.

**실행 결과(한 예)**

```text
####################
#         O        #
#                  #
#                  #
#                  #
#                  #
#                  #
#                  #
#                  #
#                  #
#                  #
####################
GAME OVER  ESC: quit
```

- `←`는 오른쪽으로 가는 중이라 무시되었고, 머리는 계속 오른쪽으로 갔습니다.
- `↑`를 받은 뒤 머리는 위로 올라가 `y`가 1인 칸까지 갔습니다. 다음 칸 `y = 0`은 벽이므로 `m_dead`가 참이 되고, 머리는 벽에 들어가지 않은 채 멈췄습니다.
- 매 틱 옛 머리 자리에 공백을 찍었으므로 지나온 자리에 흔적이 남지 않습니다.

### 27-9 뱀 2단계: 몸통

**몸통을 `deque`로**

뱀은 한 틱마다 앞쪽에 새 머리가 생기고 꼬리 한 칸이 사라집니다. 가운데 몸통은 그대로입니다. 앞에 넣고 뒤에서 빼는 일이 매 틱 일어나므로 `deque<Vec2>`가 알맞습니다. `vector`는 맨 앞에 넣을 때 모든 원소를 한 칸씩 옮기지만, `deque`의 `push_front`와 `pop_back`은 원소를 옮기지 않습니다.

```text
틱 전 : front [ (7,5) (6,5) (5,5) (4,5) (3,5) ] back
push_front(8,5) → [ (8,5) (7,5) (6,5) (5,5) (4,5) (3,5) ]
pop_back()      → [ (8,5) (7,5) (6,5) (5,5) (4,5) ]       (3,5)는 지울 칸
```

**화면에서 바뀌는 칸은 세 개뿐**

한 틱에 화면에서 바뀌는 칸은 세 개입니다. 새 머리 칸에 `O`를 찍고, 옛 머리 칸은 몸통이 되었으므로 `o`로 바꾸고, 사라진 꼬리 칸에는 공백을 찍습니다. 몸통이 아무리 길어도 매 틱 그리는 글자는 세 개입니다.

**자기 몸과 부딪힘**

새 머리가 몸통의 어느 칸과 같으면 죽습니다. `any_of`에 "이 칸이 `next`와 같은가"를 묻는 람다를 넘깁니다. 이때 마지막 칸인 꼬리는 검사에서 뺍니다. 이번 틱에 꼬리가 빠지므로 머리가 지금의 꼬리 자리로 들어가는 것은 부딪힌 것이 아닙니다. 그래서 범위를 `m_body.end() - 1`까지로 줍니다.

**바뀌는 코드**

헤더에서 `#include <deque>`를 추가하고, `Vec2 m_head;`를 몸통과 옛 꼬리로 바꿉니다.

```cpp
// snake/SnakeGame.h 의 바뀌는 부분
#include <deque>
        std::deque<Vec2> m_body;      // Vec2 m_head; 대신
        Vec2 m_oldTail;               // m_oldHead 아래에 추가
```

소스에서는 `#include <algorithm>`을 추가하고 `Init`, `Update`, `Render`를 바꿉니다.

```cpp
// snake/SnakeGame.cpp 의 바뀌는 함수
    void SnakeGame::Init()
    {
        m_body = {Vec2{7, 5}, Vec2{6, 5}, Vec2{5, 5}, Vec2{4, 5}, Vec2{3, 5}};
        m_dir = Direction::Right;
        m_nextDir = Direction::Right;
        m_dead = false;
        m_quit = false;
        m_fullRedraw = true;
        m_moved = false;
    }

    void SnakeGame::Update()
    {
        if (m_dead)
        {
            return;
        }

        m_dir = m_nextDir;
        Vec2 head = m_body.front();
        Vec2 next = head + ToVec(m_dir);

        if (next.x <= 0 || next.x >= Width - 1 || next.y <= 0 || next.y >= Height - 1)
        {
            m_dead = true;
            return;
        }

        if (any_of(m_body.begin(), m_body.end() - 1, [next](Vec2 part) { return part == next; }))
        {
            m_dead = true;
            return;
        }

        m_oldHead = head;
        m_body.push_front(next);
        m_oldTail = m_body.back();
        m_body.pop_back();
        m_moved = true;
    }

    void SnakeGame::Render()
    {
        Vec2 head = m_body.front();

        if (m_fullRedraw)
        {
            console::Clear();
            console::DrawBox(0, 0, Width, Height);
            for (Vec2 part : m_body)
            {
                console::Put(part.x, part.y, 'o', console::Color::Green);
            }
            console::Put(head.x, head.y, 'O', console::Color::Green);
            m_fullRedraw = false;
        }
        else if (m_moved)
        {
            console::Put(m_oldTail.x, m_oldTail.y, ' ');
            console::Put(m_oldHead.x, m_oldHead.y, 'o', console::Color::Green);
            console::Put(head.x, head.y, 'O', console::Color::Green);
        }
        m_moved = false;

        if (m_dead)
        {
            console::Write(0, Height, "GAME OVER  ESC: quit", console::Color::Red);
        }
    }
```

- 처음 그릴 때는 몸통 전체를 `o`로 찍고 머리 자리만 `O`로 덮어씁니다.
- 람다 `[next](Vec2 part) { return part == next; }`는 `next`를 값으로 캡처해, 몸통 칸 하나를 받아 `next`와 같은지 돌려줍니다.

`main.cpp`는 1단계와 같습니다. 시작하고 조금 뒤에 `↓`, 이어서 `←`를 눌렀습니다.

**실행 결과(한 예)**

```text
####################
#                  #
#                  #
#                  #
#                  #
#         o        #
#         o        #
#       Ooo        #
#                  #
#                  #
#                  #
####################
```

- 다섯 칸짜리 뱀이 오른쪽으로 가다가 아래로 두 칸 내려오고 왼쪽으로 꺾었습니다. 몸통은 머리가 지나간 길을 그대로 따라옵니다.
- 꼬리가 지나간 칸은 공백으로 지워졌으므로 화면에는 언제나 다섯 칸만 보입니다.

### 27-10 뱀 3단계: 먹이와 점수

**먹이 놓기**

먹이는 뱀이 다닐 수 있는 칸 가운데 무작위 위치에 놓습니다. 난수는 `<random>`의 `mt19937` 엔진과 `uniform_int_distribution`으로 만듭니다. 엔진은 게임 객체가 멤버로 가지고 있고, 시드는 생성자에서 받습니다.

뽑은 칸이 뱀의 몸 위라면 다시 뽑습니다. 판은 180칸이고 뱀은 그보다 훨씬 짧으므로 몇 번 안에 빈칸이 나옵니다.

**먹었을 때**

새 머리가 먹이 칸이면 이번 틱에는 `pop_back`을 하지 않습니다. 머리만 늘고 꼬리는 그대로이므로 뱀이 한 칸 길어집니다. 점수를 10 올리고 새 먹이를 놓습니다. 이 틱에는 꼬리가 빠지지 않으므로, 자기 몸 검사 범위도 꼬리까지 포함해야 합니다.

**속도**

점수 50점마다 틱 간격을 20밀리초씩 줄입니다. 너무 빨라지지 않도록 60밀리초 아래로는 내려가지 않게 `max`로 막습니다.

| 점수 | `m_score / 50` | 틱 간격 |
|---|---|---|
| 0\~40 | 0 | 150ms |
| 50\~90 | 1 | 130ms |
| 100\~140 | 2 | 110ms |
| 250 이상 | 5 이상 | 60ms |

**바뀌는 코드**

헤더에서 `#include <random>`을 추가하고, 생성자와 `PlaceFood`, 멤버를 더합니다.

```cpp
// snake/SnakeGame.h 의 바뀌는 부분
#include <random>
        explicit SnakeGame(unsigned int seed);     // public, Init 위에 추가
        void PlaceFood();                          // private 함수에 추가
        Vec2 m_food;                               // 멤버 변수에 추가
        int m_score = 0;
        std::mt19937 m_rng;
        bool m_tailRemoved = false;                // 그리기용 멤버에 추가
```

```cpp
// snake/SnakeGame.cpp 의 바뀌는 함수와 새 함수
    SnakeGame::SnakeGame(unsigned int seed)
        : m_rng(seed)
    {
    }

    void SnakeGame::Update()
    {
        if (m_dead)
        {
            return;
        }

        m_dir = m_nextDir;
        Vec2 head = m_body.front();
        Vec2 next = head + ToVec(m_dir);
        bool eat = (next == m_food);

        if (next.x <= 0 || next.x >= Width - 1 || next.y <= 0 || next.y >= Height - 1)
        {
            m_dead = true;
            return;
        }

        auto last = eat ? m_body.end() : m_body.end() - 1;
        if (any_of(m_body.begin(), last, [next](Vec2 part) { return part == next; }))
        {
            m_dead = true;
            return;
        }

        m_oldHead = head;
        m_body.push_front(next);
        m_moved = true;

        if (eat)
        {
            m_score += 10;
            PlaceFood();
        }
        else
        {
            m_oldTail = m_body.back();
            m_body.pop_back();
            m_tailRemoved = true;
        }
    }

    void SnakeGame::PlaceFood()
    {
        uniform_int_distribution<int> xDist(1, Width - 2);
        uniform_int_distribution<int> yDist(1, Height - 2);

        while (true)
        {
            Vec2 pos{xDist(m_rng), yDist(m_rng)};
            if (none_of(m_body.begin(), m_body.end(), [pos](Vec2 part) { return part == pos; }))
            {
                m_food = pos;
                return;
            }
        }
    }

    int SnakeGame::GetTickMs() const
    {
        return max(60, 150 - (m_score / 50) * 20);
    }
```

`Init`에는 `m_score = 0;`, `m_tailRemoved = false;`를 더하고, 몸통을 놓은 뒤 `PlaceFood();`를 부릅니다. 먹이는 몸통 위에 놓이면 안 되므로 반드시 몸통을 먼저 놓아야 합니다. `Render`는 꼬리를 지우는 줄을 `if (m_tailRemoved)` 안으로 옮기고, 끝에 먹이와 점수를 그립니다. 게임 오버 줄은 점수 줄 아래로 내립니다.

```cpp
// snake/SnakeGame.cpp 의 Render 에서 바뀌는 부분
        else if (m_moved)
        {
            if (m_tailRemoved)
            {
                console::Put(m_oldTail.x, m_oldTail.y, ' ');
            }
            console::Put(m_oldHead.x, m_oldHead.y, 'o', console::Color::Green);
            console::Put(head.x, head.y, 'O', console::Color::Green);
        }
        m_moved = false;
        m_tailRemoved = false;

        console::Put(m_food.x, m_food.y, '*', console::Color::Yellow);
        console::Write(0, Height, "SCORE " + to_string(m_score) + "  ");

        if (m_dead)
        {
            console::Write(0, Height + 1, "GAME OVER  ESC: quit", console::Color::Red);
        }
```

먹이는 매번 다시 찍습니다. 한 칸이라서 비용이 거의 없고, 이렇게 하면 먹이를 새로 놓은 틱을 따로 기억할 필요가 없습니다. 점수 뒤의 공백 두 칸은 자릿수가 줄어드는 경우에 옛 글자를 덮어 지우는 역할입니다.

`main.cpp`에서는 시드를 넘겨 게임을 만듭니다. `random_device`는 실행할 때마다 다른 시드를 줍니다.

```cpp
// main.cpp 의 바뀌는 부분
#include <random>
using namespace std;

    random_device rd;
    snake::SnakeGame game(rd());
```

먹이를 향해 위로 두 칸, 왼쪽으로 꺾어 먹이를 먹은 직후입니다.

**실행 결과(한 예)**

```text
####################
#                  #
#                  #
# Oooooo           #
#              *   #
#                  #
#                  #
#                  #
#                  #
#                  #
#                  #
####################
SCORE 10
```

- 먹이를 먹은 틱에 꼬리가 빠지지 않아 뱀이 다섯 칸에서 여섯 칸이 되었습니다.
- 점수가 10이 되었고, 새 먹이가 뱀이 없는 칸 `(15, 4)`에 놓였습니다. 시드가 실행마다 다르므로 먹이의 위치도 실행마다 다릅니다.

### 27-11 뱀 4단계: 게임 오버와 다시 시작, 최고 점수

**다시 시작**

죽은 뒤에 `R`을 누르면 새 판을 시작합니다. 한 판의 모든 상태를 처음 값으로 만드는 일은 이미 `Init`이 하므로 `Init()`을 부르기만 하면 됩니다. `Init`이 `m_fullRedraw`를 참으로 만들므로 다음 `Render`에서 화면 전체가 새로 그려집니다.

**최고 점수 파일**

최고 점수는 프로그램을 껐다 켜도 남도록 파일에 저장합니다. 생성자에서 파일을 읽어 `m_best`에 넣고, 죽었을 때 이번 점수가 더 크면 파일에 씁니다. 처음 실행할 때는 파일이 없으므로 `fin >> m_best`가 실패하고 `m_best`는 멤버 초기값 0 그대로입니다. 파일 경로는 생성자 매개변수로 받습니다.

죽는 곳이 벽과 몸 두 군데이므로, `m_dead = true;` 두 곳을 함께 처리하는 `Die` 함수로 바꿉니다.

**바뀌는 코드**

```cpp
// snake/SnakeGame.cpp 의 바뀌는 함수와 새 함수
#include <fstream>

    SnakeGame::SnakeGame(unsigned int seed, const string& bestPath)
        : m_rng(seed), m_bestPath(bestPath)
    {
        ifstream fin(m_bestPath);
        fin >> m_best;
    }

    void SnakeGame::Die()
    {
        m_dead = true;

        if (m_score > m_best)
        {
            m_best = m_score;
            ofstream fout(m_bestPath);
            fout << m_best;
        }
    }
```

- `Update`의 `m_dead = true;` 두 곳을 `Die();`로 바꿉니다.
- `HandleInput`의 `if (m_dead)` 안을 다음처럼 바꿉니다.

```cpp
        if (m_dead)
        {
            if (key == console::Key::R)
            {
                Init();
            }
            return;
        }
```

- `Render`의 두 줄을 다음처럼 바꿉니다.

```cpp
        console::Write(0, Height, "SCORE " + to_string(m_score) + "  BEST " + to_string(m_best) + "  ");
            console::Write(0, Height + 1, "GAME OVER  R: restart  ESC: quit", console::Color::Red);
```

`main.cpp`에서는 `snake::SnakeGame game(rd(), "snake_best.txt");`로 만듭니다. 상대 경로이므로 파일은 실행할 때의 작업 폴더에 생깁니다. Visual Studio에서 `Ctrl + F5`로 실행하면 프로젝트 폴더입니다.

**완성한 헤더**

```cpp
// snake/SnakeGame.h
#pragma once
#include "core/IGame.h"
#include "core/Vec2.h"
#include <deque>
#include <random>
#include <string>

namespace snake
{
    enum class Direction
    {
        Up, Down, Left, Right
    };

    Vec2 ToVec(Direction dir);

    class SnakeGame : public IGame
    {
    public:
        static constexpr int Width = 20;
        static constexpr int Height = 12;

        SnakeGame(unsigned int seed, const std::string& bestPath);

        void Init() override;
        void HandleInput(console::Key key) override;
        void Update() override;
        void Render() override;
        bool IsOver() const override;
        int GetTickMs() const override;

    private:
        void Turn(Direction dir);
        void PlaceFood();
        void Die();

        std::deque<Vec2> m_body;
        Direction m_dir = Direction::Right;
        Direction m_nextDir = Direction::Right;
        Vec2 m_food;
        int m_score = 0;
        int m_best = 0;
        bool m_dead = false;
        bool m_quit = false;
        std::mt19937 m_rng;
        std::string m_bestPath;

        bool m_fullRedraw = true;
        bool m_moved = false;
        bool m_tailRemoved = false;
        Vec2 m_oldHead;
        Vec2 m_oldTail;
    };
}
```

`SnakeGame.cpp`에서 이번 절에 바꾸지 않은 함수는 27-8\~27-10에서 만든 그대로입니다.

최고 점수 파일이 없는 상태에서 먹이를 하나 먹고 벽에 부딪혀 죽은 뒤, `R`로 다시 시작해 위쪽 벽으로 곧장 올라가 한 번 더 죽었습니다.

**실행 결과(한 예)**

```text
####################
#      O           #
#      o           #
#      o           #
#      o           #
#      o           #
#                  #
#                  #
#                  #
#                  #
#       *          #
####################
SCORE 0  BEST 10
GAME OVER  R: restart  ESC: quit
```

`snake_best.txt`의 내용입니다.

```text
10
```

- 첫 판에서 얻은 10점이 `Die`에서 최고 점수가 되어 파일에 저장되었습니다.
- `R`을 누르자 `Init`이 점수를 0으로, 뱀을 처음 자리로 돌렸습니다. 둘째 판에서는 먹이를 못 먹고 죽었으므로 `SCORE 0`이지만 `BEST`는 10으로 남아 있습니다.
- 프로그램을 끝내고 다시 실행하면 생성자가 파일에서 10을 읽으므로 처음부터 `BEST 10`이 보입니다.

### 27-12 테트리스 1단계: 보드와 그리기

테트리스 판은 가로 10칸, 세로 20칸입니다. 칸마다 정수 하나를 둡니다. 0은 빈칸이고, 1\~7은 그 칸에 쌓인 블록의 종류이자 색 번호입니다.

```cpp
// tetris/TetrisGame.h 의 앞부분
#pragma once
#include "core/IGame.h"
#include "core/Vec2.h"
#include <array>
#include <random>
#include <vector>

namespace tetris
{
    constexpr int Width = 10;
    constexpr int Height = 20;
    constexpr int PieceCount = 7;

    using Board = std::array<std::array<int, Width>, Height>;
```

- `Board`는 길이 10인 `array`를 20개 담은 `array`입니다. `board[y]`가 한 줄이고 `board[y][x]`가 한 칸이므로, 줄 번호 `y`를 먼저 씁니다.
- `Board board{};`처럼 빈 중괄호로 만들면 200칸이 모두 0이 됩니다.

**두 글자로 한 칸 그리기**

콘솔의 글자 칸은 세로가 가로보다 두 배쯤 깁니다. 블록 한 칸을 글자 하나로 그리면 블록이 세로로 길쭉해지므로 `[]` 두 글자로 그립니다. 그래서 판의 칸 `(x, y)`는 화면의 `(BoardX + x * 2, BoardY + y)`에서 시작합니다. `BoardX`, `BoardY`는 판의 왼쪽 위 칸이 놓이는 화면 위치이고, 그 바깥 한 칸에 벽을 그립니다.

```text
판의 칸 x :  0   1   2
화면의 열 :  1 2 3 4 5 6 ...       칸 하나 = 화면 두 열
             [ ] [ ]  .
```

빈칸은 ` .`으로 그려 판의 칸이 눈에 보이게 합니다. 색 번호를 `Color`로 바꾸는 `ColorOf`와 칸 하나를 그리는 `DrawCell`을 만들어 판을 그려 봅니다. 이 두 함수와 `BoardX`, `BoardY`는 완성한 게임에서 `TetrisGame.cpp`의 이름 없는 네임스페이스에 들어갑니다.

```cpp
// main.cpp
#include "console/Console.h"
#include <array>
using namespace std;

constexpr int Width = 10;
constexpr int Height = 20;
using Board = array<array<int, Width>, Height>;

const int BoardX = 1;
const int BoardY = 1;

console::Color ColorOf(int cell)
{
    const console::Color colors[8] = {
        console::Color::Gray, console::Color::Cyan, console::Color::Yellow,
        console::Color::Magenta, console::Color::Green, console::Color::Red,
        console::Color::Blue, console::Color::White,
    };
    return colors[cell];
}

void DrawCell(int x, int y, int cell)
{
    int sx = BoardX + x * 2;
    int sy = BoardY + y;
    if (cell == 0)
    {
        console::Write(sx, sy, " .");
    }
    else
    {
        console::Write(sx, sy, "[]", ColorOf(cell));
    }
}

int main()
{
    console::ConsoleGuard guard;
    console::Clear();

    Board board{};
    board[19] = {1, 1, 1, 1, 0, 2, 2, 3, 3, 3};
    board[18][0] = 4;
    board[18][9] = 3;

    console::DrawBox(BoardX - 1, BoardY - 1, Width * 2 + 2, Height + 2);
    for (int y = 0; y < Height; y++)
    {
        for (int x = 0; x < Width; x++)
        {
            DrawCell(x, y, board[y][x]);
        }
    }

    console::MoveTo(0, Height + 3);
    return 0;
}
```

**실행 결과**

```text
######################
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
#[] . . . . . . . .[]#
#[][][][] .[][][][][]#
######################
```

- 판 20줄과 위아래 벽 2줄을 합쳐 22줄, 판 20열과 양옆 벽 2열을 합쳐 22열을 차지합니다. 그래서 `DrawBox`에 `Width * 2 + 2`, `Height + 2`를 넘겼습니다.
- 맨 아랫줄 `board[19]`는 다섯째 칸만 0이라서 그 자리만 ` .`입니다. 화면에서 `[]`는 1번 청록, 2번 노랑, 3번 자홍으로 찍힙니다.
- `board[19] = {1, 1, ...};`처럼 `array`에 중괄호 목록을 대입해 한 줄을 한 번에 채울 수 있습니다.

### 27-13 테트리스 2단계: 블록 모양 데이터

**일곱 가지 블록**

테트리스의 블록은 네 칸으로 이루어진 일곱 가지 모양입니다. 각 모양을 4×4 격자 위의 문자열 네 줄로 적습니다. `#`이 블록이 있는 칸입니다.

```cpp
// tetris/TetrisGame.cpp 의 이름 없는 네임스페이스
        const string Shapes[PieceCount][4] = {
            {"....", "####", "....", "...."},
            {"....", ".##.", ".##.", "...."},
            {".#..", "###.", "....", "...."},
            {".##.", "##..", "....", "...."},
            {"##..", ".##.", "....", "...."},
            {"#...", "###.", "....", "...."},
            {"..#.", "###.", "....", "...."},
        };
```

| 번호 `type` | 이름 | 색 번호 `type + 1` |
|---|---|---|
| 0 | I | 1 청록 |
| 1 | O | 2 노랑 |
| 2 | T | 3 자홍 |
| 3 | S | 4 초록 |
| 4 | Z | 5 빨강 |
| 5 | J | 6 파랑 |
| 6 | L | 7 흰색 |

떨어지고 있는 블록 하나는 종류, 회전 상태, 4×4 격자의 왼쪽 위가 놓인 판의 위치로 나타냅니다.

```cpp
// tetris/TetrisGame.h 에 추가
    struct Piece
    {
        int type = 0;
        int rotation = 0;
        Vec2 pos;
    };
```

블록의 칸 `(x, y)`는 판의 칸 `(pos.x + x, pos.y + y)`에 놓입니다.

**회전을 인덱스 계산으로**

모양마다 네 방향의 그림을 따로 적으면 28개를 적어야 합니다. 대신 기본 모양 하나만 적고, "회전한 모양의 `(x, y)` 칸에는 기본 모양의 어느 칸이 오는가"를 계산합니다. 한 변이 `n`칸인 정사각형을 시계 방향으로 돌리면 다음과 같이 대응합니다.

| `rotation` | 회전한 모양의 `(x, y)`에 오는 기본 모양의 칸 `(sx, sy)` |
|---|---|
| 0 | `(x, y)` |
| 1, 시계 방향 90도 | `(y, n - 1 - x)` |
| 2, 180도 | `(n - 1 - x, n - 1 - y)` |
| 3, 시계 방향 270도 | `(n - 1 - y, x)` |

`n`은 블록을 돌리는 정사각형의 크기입니다. I와 O는 4×4 안에서 돌리고, 나머지 다섯 블록은 왼쪽 위 3×3 안에서 돌립니다. T를 4×4 전체로 돌리면 회전할 때마다 블록이 한 칸씩 옆으로 밀려나므로, 블록을 감싸는 가장 작은 정사각형 안에서 돌려야 제자리에서 돕니다.

T 블록 하나로 네 방향을 찍어 확인합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

const string TShape[3] = {".#.", "###", "..."};

bool CellOfT(int rotation, int x, int y)
{
    const int n = 3;
    int sx = x;
    int sy = y;

    switch (rotation % 4)
    {
    case 1:
        sx = y;
        sy = n - 1 - x;
        break;
    case 2:
        sx = n - 1 - x;
        sy = n - 1 - y;
        break;
    case 3:
        sx = n - 1 - y;
        sy = x;
        break;
    default:
        break;
    }
    return TShape[sy][sx] == '#';
}

int main()
{
    cout << "r=0  r=1  r=2  r=3" << '\n';
    for (int y = 0; y < 3; y++)
    {
        for (int r = 0; r < 4; r++)
        {
            for (int x = 0; x < 3; x++)
            {
                cout << (CellOfT(r, x, y) ? '#' : '.');
            }
            cout << "  ";
        }
        cout << '\n';
    }
    return 0;
}
```

**실행 결과**

```text
r=0  r=1  r=2  r=3
.#.  .#.  ...  .#.
###  .##  ###  ##.
...  .#.  .#.  .#.
```

- 위를 향하던 T가 `r=1`에서 오른쪽, `r=2`에서 아래, `r=3`에서 왼쪽을 향합니다. 한 번에 시계 방향으로 90도씩 돌았습니다.
- 예를 들어 `r=1`의 `(2, 1)` 칸은 표에 따라 기본 모양의 `(1, 0)` 칸을 읽습니다. 기본 모양의 맨 위 가운데 `#`가 오른쪽 가운데로 옮겨진 것입니다.
- 출력 줄마다 맨 끝에 공백 두 칸이 붙습니다. 회전 상태 사이를 띄우는 `"  "`가 마지막 상태 뒤에도 찍히기 때문입니다.

게임에서 쓰는 `CellOf`는 같은 계산을 일곱 블록 모두에 합니다. `n`보다 바깥 칸은 언제나 비어 있으므로 바로 `false`를 돌려줍니다.

```cpp
// tetris/TetrisGame.cpp
    bool CellOf(int type, int rotation, int x, int y)
    {
        int n = (type == 0 || type == 1) ? 4 : 3;
        if (x >= n || y >= n)
        {
            return false;
        }

        int sx = x;
        int sy = y;
        switch (rotation % 4)
        {
        case 1:
            sx = y;
            sy = n - 1 - x;
            break;
        case 2:
            sx = n - 1 - x;
            sy = n - 1 - y;
            break;
        case 3:
            sx = n - 1 - y;
            sy = x;
            break;
        default:
            break;
        }
        return Shapes[type][sy][sx] == '#';
    }
```

### 27-14 테트리스 3단계: 이동과 충돌

**놓을 수 있는가**

블록을 움직이기 전에 "움직인 자리에 놓을 수 있는가"를 먼저 묻습니다. 블록의 네 칸이 모두 판 안에 있고 모두 빈칸이면 놓을 수 있습니다. 위쪽 경계 `by < 0`은 검사하지 않습니다. 블록은 맨 위에서 나오므로 위로 넘어갈 일이 없습니다.

```cpp
// tetris/TetrisGame.cpp
    bool CanPlace(const Board& board, const Piece& piece)
    {
        for (int y = 0; y < 4; y++)
        {
            for (int x = 0; x < 4; x++)
            {
                if (!CellOf(piece.type, piece.rotation, x, y))
                {
                    continue;
                }

                int bx = piece.pos.x + x;
                int by = piece.pos.y + y;
                if (bx < 0 || bx >= Width || by >= Height)
                {
                    return false;
                }
                if (board[by][bx] != 0)
                {
                    return false;
                }
            }
        }
        return true;
    }

    bool TryMove(const Board& board, Piece& piece, int dx, int dy)
    {
        Piece moved = piece;
        moved.pos = moved.pos + Vec2{dx, dy};

        if (!CanPlace(board, moved))
        {
            return false;
        }
        piece = moved;
        return true;
    }
```

- 경계 검사를 먼저 하고 `board[by][bx]`를 나중에 읽습니다. 순서가 바뀌면 판 밖의 칸을 읽게 됩니다.
- `TryMove`는 블록의 복사본을 움직여 보고, 놓을 수 있을 때만 원래 블록에 대입합니다. 놓을 수 없으면 블록은 그대로이고 `false`를 돌려줍니다.
- `x` 좌표 `bx`는 음수가 될 수 있습니다. 4×4 격자의 왼쪽 열이 비어 있는 블록은 `pos.x`가 음수여도 실제 칸은 판 안에 있기 때문입니다.

왼쪽, 오른쪽, 아래 이동은 모두 `TryMove` 한 번으로 끝납니다. 중력도 같습니다. 틱마다 `Update`에서 한 칸 아래로 `TryMove`를 하고, 실패하면 바닥이나 다른 블록에 닿은 것이므로 블록을 고정합니다. 고정은 27-16에서 만듭니다.

```cpp
// tetris/TetrisGame.cpp
    void TetrisGame::Update()
    {
        if (m_gameOver)
        {
            return;
        }

        if (!TryMove(m_board, m_piece, 0, 1))
        {
            LockAndNext();
        }
    }
```

규칙 함수들은 화면 없이도 부를 수 있으므로, 판을 숫자로 찍는 확인 프로그램으로 동작을 봅니다. `PrintWith`는 판의 복사본에 블록을 써 넣고 찍으므로 원래 판은 바뀌지 않습니다. `LockPiece`는 27-16에서 만드는 함수로, 블록의 네 칸에 색 번호를 써 넣습니다.

```cpp
// tests/move_check.cpp
#include "tetris/TetrisGame.h"
#include <iostream>
#include <string>
using namespace std;
using namespace tetris;

void Print(const Board& board, int fromRow, int toRow)
{
    for (int y = fromRow; y <= toRow; y++)
    {
        string line = "|";
        for (int x = 0; x < Width; x++)
        {
            line += (board[y][x] == 0) ? '.' : static_cast<char>('0' + board[y][x]);
        }
        cout << line << "|" << '\n';
    }
}

void PrintWith(const Board& board, const Piece& piece, int fromRow, int toRow)
{
    Board view = board;
    LockPiece(view, piece);
    Print(view, fromRow, toRow);
}

int main()
{
    Board board{};
    board[19] = {7, 7, 7, 7, 7, 0, 0, 7, 7, 7};
    Piece piece{2, 0, Vec2{3, 0}};

    int left = 0;
    while (TryMove(board, piece, -1, 0))
    {
        left++;
    }
    cout << "왼쪽으로 " << left << "칸, x = " << piece.pos.x << '\n';

    int down = 0;
    while (TryMove(board, piece, 0, 1))
    {
        down++;
    }
    cout << "아래로 " << down << "칸, y = " << piece.pos.y << '\n';

    PrintWith(board, piece, 16, 19);
    return (piece.pos.x == 0 && piece.pos.y == 17) ? 0 : 1;
}
```

**실행 결과**

```text
왼쪽으로 3칸, x = 0
아래로 17칸, y = 17
|..........|
|.3........|
|333.......|
|77777..777|
```

- T 블록은 `x = 3`에서 출발해 왼쪽으로 세 칸 갔습니다. 가장 왼쪽 칸이 판의 0열에 닿자 다음 이동이 실패했습니다.
- 아래로는 17칸 내려가 `y = 17`에서 멈췄습니다. 블록의 아랫줄이 18행에 있고 그 밑 19행이 7번 블록으로 차 있기 때문입니다.
- `main`은 결과가 예상과 같으면 0을, 다르면 1을 돌려줍니다. 27-18에서 이 값을 CTest가 성공과 실패로 읽습니다.

### 27-15 테트리스 4단계: 회전

회전도 이동과 같은 방식입니다. `rotation`을 1 늘린 복사본을 만들어 `CanPlace`로 확인하고, 놓을 수 있을 때만 바꿉니다. `% 4`로 3 다음은 0으로 돌아갑니다.

벽에 붙은 블록을 돌리면 돌린 모양이 벽 밖으로 나가는 경우가 많습니다. 이때 그냥 회전을 거부하면 벽 옆에서는 블록을 돌릴 수 없어 답답합니다. 그래서 제자리에서 안 되면 한 칸 왼쪽, 그래도 안 되면 한 칸 오른쪽으로 옮겨 다시 시도합니다. 이렇게 벽에서 밀려나며 도는 것을 **벽 차기**라고 합니다.

```cpp
// tetris/TetrisGame.cpp
    bool TryRotate(const Board& board, Piece& piece)
    {
        const int kicks[3] = {0, -1, 1};

        for (int dx : kicks)
        {
            Piece turned = piece;
            turned.rotation = (piece.rotation + 1) % 4;
            turned.pos = piece.pos + Vec2{dx, 0};

            if (CanPlace(board, turned))
            {
                piece = turned;
                return true;
            }
        }
        return false;
    }
```

세 위치 모두 놓을 수 없으면 블록은 그대로이고 `false`를 돌려줍니다. 오른쪽을 향한 T를 왼쪽 벽에 붙인 뒤 돌려 봅니다. `Print`, `PrintWith`는 `move_check.cpp`와 똑같이 넣고 `main`만 다릅니다.

```cpp
// tests/rotate_check.cpp 의 main
int main()
{
    Board board{};
    Piece piece{2, 1, Vec2{-1, 0}};
    cout << "회전 전: rotation " << piece.rotation << ", x = " << piece.pos.x << '\n';
    PrintWith(board, piece, 0, 3);

    Piece plain = piece;
    plain.rotation = 2;
    cout << "제자리 회전 가능: " << boolalpha << CanPlace(board, plain) << '\n';

    bool ok = TryRotate(board, piece);
    cout << "TryRotate: " << ok << ", rotation " << piece.rotation << ", x = " << piece.pos.x << '\n';
    PrintWith(board, piece, 0, 3);
    return (ok && piece.pos.x == 0) ? 0 : 1;
}
```

**실행 결과**

```text
회전 전: rotation 1, x = -1
|3.........|
|33........|
|3.........|
|..........|
제자리 회전 가능: false
TryRotate: true, rotation 2, x = 0
|..........|
|333.......|
|.3........|
|..........|
```

- 오른쪽을 향한 T는 3×3 격자의 가운데 열과 오른쪽 열만 쓰므로, `pos.x = -1`이어도 실제 칸은 0열과 1열에 있습니다.
- 그 자리에서 아래를 향하게 돌리면 격자의 왼쪽 열까지 쓰므로 `-1`열로 나갑니다. 그래서 제자리 회전은 `false`입니다.
- `TryRotate`는 왼쪽 한 칸 `x = -2`도 실패한 뒤, 오른쪽 한 칸 `x = 0`에서 성공했습니다. 블록이 벽에서 한 칸 밀려나며 돌았습니다.

### 27-16 테트리스 5단계: 고정과 줄 삭제

**고정**

블록이 더 내려갈 수 없으면 판에 블록을 써 넣습니다. 이때부터 그 칸들은 판의 일부입니다.

```cpp
// tetris/TetrisGame.cpp
    void LockPiece(Board& board, const Piece& piece)
    {
        for (int y = 0; y < 4; y++)
        {
            for (int x = 0; x < 4; x++)
            {
                if (CellOf(piece.type, piece.rotation, x, y))
                {
                    board[piece.pos.y + y][piece.pos.x + x] = piece.type + 1;
                }
            }
        }
    }
```

**꽉 찬 줄 지우기**

맨 아랫줄부터 위로 올라가며 검사합니다. 줄에 0이 하나도 없으면 꽉 찬 줄입니다. 그 줄을 지우려면 위의 줄들을 한 칸씩 끌어내리고, 맨 윗줄인 0행을 빈 줄로 만듭니다. 아래 그림은 확인 프로그램에서 블록을 고정한 직후부터 줄이 지워지는 과정입니다.

```text
지우기 전          19행을 지운 뒤      19행을 한 번 더 지운 뒤
16 .........1      16 ..........       16 ..........
17 ....22...1      17 .........1       17 ..........
18 7777777771      18 ....22...1       18 .........1
19 6666666661      19 7777777771       19 ....22...1
```

줄을 내린 뒤에는 같은 줄 번호를 **한 번 더** 검사해야 합니다. 바로 위의 줄이 이 자리로 내려왔고, 그 줄도 꽉 차 있을 수 있기 때문입니다. 그래서 `for` 대신 `while`을 쓰고, 꽉 차지 않은 줄에서만 `row--`를 합니다.

```cpp
// tetris/TetrisGame.cpp
    int ClearFullLines(Board& board)
    {
        int cleared = 0;
        int row = Height - 1;

        while (row >= 0)
        {
            bool full = none_of(board[row].begin(), board[row].end(), [](int cell) { return cell == 0; });
            if (!full)
            {
                row--;
                continue;
            }

            for (int r = row; r > 0; r--)
            {
                board[r] = board[r - 1];
            }
            board[0].fill(0);
            cleared++;
        }
        return cleared;
    }

    int ScoreFor(int lines)
    {
        const int table[5] = {0, 100, 300, 500, 800};
        return table[lines];
    }
```

- `board[r] = board[r - 1];`은 `array` 한 줄 전체를 대입으로 복사합니다.
- `fill(0)`은 `array`의 모든 원소를 0으로 채우는 멤버 함수입니다.
- 블록 하나는 많아야 네 줄을 채우므로 `lines`는 0\~4입니다. 한꺼번에 여러 줄을 지울수록 줄당 점수가 커집니다.

**다음 블록 고르기**

블록 종류를 매번 0\~6 사이 난수로 고르면 같은 블록이 여러 번 이어지거나, 한 블록이 한참 안 나올 수 있습니다. 그래서 일곱 블록을 한 번씩 담은 주머니를 섞어 하나씩 꺼내고, 주머니가 비면 다시 채워 섞습니다. 일곱 개마다 모든 블록이 정확히 한 번씩 나옵니다.

```cpp
// tetris/TetrisGame.cpp
    int TetrisGame::TakeFromBag()
    {
        if (m_bag.empty())
        {
            m_bag = {0, 1, 2, 3, 4, 5, 6};
            shuffle(m_bag.begin(), m_bag.end(), m_rng);
        }

        int type = m_bag.back();
        m_bag.pop_back();
        return type;
    }

    void TetrisGame::Spawn()
    {
        m_piece = Piece{m_next, 0, Vec2{3, 0}};
        m_next = TakeFromBag();

        if (!CanPlace(m_board, m_piece))
        {
            m_gameOver = true;
        }
    }

    void TetrisGame::LockAndNext()
    {
        LockPiece(m_board, m_piece);

        int lines = ClearFullLines(m_board);
        m_score += ScoreFor(lines);
        m_lines += lines;
        m_level = 1 + m_lines / 10;

        Spawn();
    }
```

- `Spawn`은 미리 정해 둔 다음 블록 `m_next`를 판 맨 위 가운데에 놓고, 주머니에서 그다음 블록을 꺼내 둡니다.
- 새 블록이 나올 자리부터 이미 막혀 있으면 더 쌓을 곳이 없으므로 게임 오버입니다.
- `LockAndNext`는 고정, 줄 삭제, 점수, 다음 블록을 차례로 처리합니다. `m_level`은 지운 줄이 10줄 늘 때마다 1씩 오릅니다.

두 줄을 동시에 채우는 경우를 확인합니다. 18행과 19행이 오른쪽 끝 한 칸씩만 비어 있고, 세운 I 블록을 그 열로 떨어뜨립니다. `Print`, `PrintWith`는 `move_check.cpp`와 똑같이 넣습니다.

```cpp
// tests/lines_check.cpp 의 main
int main()
{
    Board board{};
    board[17] = {0, 0, 0, 0, 2, 2, 0, 0, 0, 0};
    board[18] = {7, 7, 7, 7, 7, 7, 7, 7, 7, 0};
    board[19] = {6, 6, 6, 6, 6, 6, 6, 6, 6, 0};
    Piece piece{0, 1, Vec2{7, 0}};

    while (TryMove(board, piece, 0, 1))
    {
    }
    cout << "[고정 직전]" << '\n';
    PrintWith(board, piece, 15, 19);

    LockPiece(board, piece);
    int lines = ClearFullLines(board);
    cout << "[지운 뒤] " << lines << "줄, " << ScoreFor(lines) << "점" << '\n';
    Print(board, 15, 19);
    return (lines == 2) ? 0 : 1;
}
```

**실행 결과**

```text
[고정 직전]
|..........|
|.........1|
|....22...1|
|7777777771|
|6666666661|
[지운 뒤] 2줄, 300점
|..........|
|..........|
|..........|
|.........1|
|....22...1|
```

- 세운 I 블록은 격자의 셋째 열을 쓰므로 `pos.x = 7`이면 판의 9열에 놓입니다. 바닥까지 떨어져 16\~19행의 9열을 채웠습니다.
- 18행과 19행이 꽉 차서 두 줄이 지워지고 300점을 얻었습니다. 19행을 지운 뒤 내려온 18행도 꽉 차 있었는데, 같은 줄 번호를 다시 검사했기 때문에 함께 지워졌습니다.
- 위에 있던 `22`와 I 블록의 윗부분은 두 줄씩 내려왔습니다.

### 27-17 테트리스 6단계: 다음 블록, 빠른 낙하, 속도

**키 처리**

| 키 | 동작 |
|---|---|
| `←`, `→` | 한 칸 옆으로 이동 |
| `↑` | 회전 |
| `↓` | 한 칸 아래로. 틱을 기다리지 않고 내리므로 **소프트 드롭**이라고 함 |
| Space | 갈 수 있는 데까지 한 번에 내리고 바로 고정. **하드 드롭**이라고 함 |
| `R` | 게임 오버 뒤 다시 시작 |
| Esc | 메뉴로 돌아감 |

```cpp
// tetris/TetrisGame.cpp
    void TetrisGame::HandleInput(console::Key key)
    {
        if (key == console::Key::Escape)
        {
            m_quit = true;
            return;
        }

        if (m_gameOver)
        {
            if (key == console::Key::R)
            {
                Init();
            }
            return;
        }

        switch (key)
        {
        case console::Key::Left:
            TryMove(m_board, m_piece, -1, 0);
            break;
        case console::Key::Right:
            TryMove(m_board, m_piece, 1, 0);
            break;
        case console::Key::Up:
            TryRotate(m_board, m_piece);
            break;
        case console::Key::Down:
            TryMove(m_board, m_piece, 0, 1);
            break;
        case console::Key::Space:
            while (TryMove(m_board, m_piece, 0, 1))
            {
            }
            LockAndNext();
            break;
        default:
            break;
        }
    }
```

하드 드롭의 `while`은 본문이 비어 있습니다. 조건식의 `TryMove`가 블록을 한 칸씩 내리는 일을 하고, 더 내려갈 수 없어 `false`가 되면 반복이 끝납니다.

**속도**

레벨이 오를 때마다 틱 간격을 50밀리초씩 줄이고, 100밀리초 아래로는 내려가지 않게 합니다. `Run`이 매 바퀴 `GetTickMs()`를 물어보므로 이 함수만 바꾸면 됩니다.

```cpp
// tetris/TetrisGame.cpp
    int TetrisGame::GetTickMs() const
    {
        return max(100, 500 - (m_level - 1) * 50);
    }
```

**바뀐 칸만 그리기**

`m_drawn`은 지금 화면에 그려져 있는 판의 모습입니다. 매번 판에 떨어지는 블록을 겹친 `frame`을 만들고, `m_drawn`과 칸마다 비교해 다른 칸만 그립니다. 블록이 한 칸 내려가면 바뀌는 칸은 많아야 여덟 칸이고, 줄이 지워질 때만 많은 칸이 바뀝니다.

처음 그릴 때는 `m_drawn`을 판에 나올 수 없는 값 -1로 채웁니다. 그러면 모든 칸이 "다르다"고 판단되어 판 전체가 그려집니다.

판 전체 200칸을 매번 다시 찍어도 `cls`를 쓰지 않는다면 깜빡이지 않습니다. 빈 화면이 보이는 순간이 없기 때문입니다. 다만 칸마다 커서 이동과 출력이 일어나므로 바뀐 칸만 찍는 쪽이 훨씬 빠릅니다.

```cpp
// tetris/TetrisGame.cpp
    void TetrisGame::Render()
    {
        if (m_fullRedraw)
        {
            console::Clear();
            console::DrawBox(BoardX - 1, BoardY - 1, Width * 2 + 2, Height + 2);
            console::Write(PanelX, 12, "Left/Right: move");
            console::Write(PanelX, 13, "Up: rotate");
            console::Write(PanelX, 14, "Down: soft drop");
            console::Write(PanelX, 15, "Space: hard drop");
            console::Write(PanelX, 16, "ESC: quit");
            for (auto& row : m_drawn)
            {
                row.fill(-1);
            }
            m_fullRedraw = false;
        }

        Board frame = m_board;
        if (!m_gameOver)
        {
            for (int y = 0; y < 4; y++)
            {
                for (int x = 0; x < 4; x++)
                {
                    if (CellOf(m_piece.type, m_piece.rotation, x, y))
                    {
                        frame[m_piece.pos.y + y][m_piece.pos.x + x] = m_piece.type + 1;
                    }
                }
            }
        }

        for (int y = 0; y < Height; y++)
        {
            for (int x = 0; x < Width; x++)
            {
                if (frame[y][x] != m_drawn[y][x])
                {
                    DrawCell(x, y, frame[y][x]);
                }
            }
        }
        m_drawn = frame;

        DrawNext();
        console::Write(PanelX, 7, "SCORE " + to_string(m_score));
        console::Write(PanelX, 8, "LINES " + to_string(m_lines));
        console::Write(PanelX, 9, "LEVEL " + to_string(m_level));

        if (m_gameOver)
        {
            console::Write(BoardX + 5, BoardY + 9, "GAME OVER", console::Color::Red);
            console::Write(BoardX + 5, BoardY + 10, "R: restart", console::Color::Red);
        }
    }

    void TetrisGame::DrawNext()
    {
        console::Write(PanelX, 1, "NEXT");
        for (int y = 0; y < 4; y++)
        {
            for (int x = 0; x < 4; x++)
            {
                int sx = PanelX + x * 2;
                if (CellOf(m_next, 0, x, y))
                {
                    console::Write(sx, 2 + y, "[]", ColorOf(m_next + 1));
                }
                else
                {
                    console::Write(sx, 2 + y, "  ");
                }
            }
        }
    }
```

- 오른쪽 패널은 `PanelX` 열부터 그립니다. 이름 없는 네임스페이스에 `const int PanelX = BoardX + Width * 2 + 3;`으로 두어, 판의 오른쪽 벽에서 두 칸 띄웁니다.
- `DrawNext`는 다음 블록을 기본 방향으로 4×4 칸에 그립니다. 빈칸에는 공백 두 개를 찍어 앞 블록의 흔적을 지웁니다.

**나머지 함수와 완성한 헤더**

`Init`은 판과 주머니, 점수를 비우고 첫 블록을 내놓습니다. `Spawn`이 `m_next`를 꺼내 쓰므로, 먼저 `m_next`를 하나 꺼내 둔 뒤 `Spawn`을 부릅니다.

```cpp
// tetris/TetrisGame.cpp
    TetrisGame::TetrisGame(unsigned int seed)
        : m_rng(seed)
    {
    }

    void TetrisGame::Init()
    {
        for (auto& row : m_board)
        {
            row.fill(0);
        }
        m_bag.clear();
        m_score = 0;
        m_lines = 0;
        m_level = 1;
        m_gameOver = false;
        m_quit = false;

        m_next = TakeFromBag();
        Spawn();
        m_fullRedraw = true;
    }

    bool TetrisGame::IsOver() const
    {
        return m_quit;
    }
```

```cpp
// tetris/TetrisGame.h 의 나머지
    struct Piece
    {
        int type = 0;
        int rotation = 0;
        Vec2 pos;
    };

    bool CellOf(int type, int rotation, int x, int y);
    bool CanPlace(const Board& board, const Piece& piece);
    bool TryMove(const Board& board, Piece& piece, int dx, int dy);
    bool TryRotate(const Board& board, Piece& piece);
    void LockPiece(Board& board, const Piece& piece);
    int ClearFullLines(Board& board);
    int ScoreFor(int lines);

    class TetrisGame : public IGame
    {
    public:
        explicit TetrisGame(unsigned int seed);

        void Init() override;
        void HandleInput(console::Key key) override;
        void Update() override;
        void Render() override;
        bool IsOver() const override;
        int GetTickMs() const override;

    private:
        int TakeFromBag();
        void Spawn();
        void LockAndNext();
        void DrawNext();

        Board m_board{};
        Piece m_piece;
        int m_next = 0;
        std::vector<int> m_bag;
        std::mt19937 m_rng;
        int m_score = 0;
        int m_lines = 0;
        int m_level = 1;
        bool m_gameOver = false;
        bool m_quit = false;

        Board m_drawn{};
        bool m_fullRedraw = true;
    };
}
```

규칙 함수를 클래스 밖의 자유 함수로 둔 덕분에 27-14\~27-16의 확인 프로그램이 게임 객체 없이 판과 블록만으로 규칙을 시험할 수 있었습니다.

블록 몇 개를 옮기고 돌려서 떨어뜨린 화면입니다.

**실행 결과(한 예)**

```text
######################
# . . . . . . . . . .#  NEXT
# . . . . . . . . . .#  [][]
# . . .[] . . . . . .#    [][]
# . . .[][][] . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  SCORE 0
# . . . . . . . . . .#  LINES 0
# . . . . . . . . . .#  LEVEL 1
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  Left/Right: move
# . . . . . . . . . .#  Up: rotate
# . . . . . . . . . .#  Down: soft drop
# . . . . . . . . . .#  Space: hard drop
# . . . . . . . . . .#  ESC: quit
# . . .[][] . . .[] .#
# . .[][] . . . .[] .#
# . .[] . .[][] .[] .#
#[][][] . .[][] .[] .#
######################
```

![색이 다른 블록이 쌓인 판과 NEXT, SCORE, LINES, LEVEL 패널이 보이는 테트리스 콘솔 창](./img/27-tetris-01-play.png)

- 아래에 블록 네 개가 고정되어 있습니다. 오른쪽의 세운 I 블록은 `↑`로 돌린 뒤 하드 드롭한 것입니다.
- 맨 위에는 새로 나온 J 블록이 떨어지는 중이고, 패널의 `NEXT`에는 그다음에 나올 Z 블록이 보입니다.
- 아직 꽉 찬 줄이 없으므로 점수와 지운 줄은 0입니다.

### 27-18 두 게임을 하나의 프로그램으로

**메뉴**

`main.cpp`는 메뉴를 보여 주고, 고른 게임 객체를 만들어 `Run`에 넘깁니다. 게임에서 Esc를 누르면 `Run`이 끝나고 다시 메뉴로 돌아옵니다.

```cpp
// main.cpp
#include "console/Console.h"
#include "core/IGame.h"
#include "snake/SnakeGame.h"
#include "tetris/TetrisGame.h"
#include <random>
using namespace std;

int ChooseGame()
{
    const char* names[2] = {"Snake", "Tetris"};
    int selected = 0;
    bool changed = true;

    console::Clear();
    console::Write(4, 2, "CONSOLE GAMES", console::Color::White);
    console::Write(4, 7, "Up/Down: select  Enter: start  ESC: quit");

    while (true)
    {
        if (changed)
        {
            for (int i = 0; i < 2; i++)
            {
                console::Color color = (i == selected) ? console::Color::Yellow : console::Color::Gray;
                console::Write(4, 4 + i, (i == selected) ? "> " : "  ", color);
                console::Write(6, 4 + i, names[i], color);
            }
            changed = false;
        }

        console::Key key = console::ReadKey();
        if (key == console::Key::Up || key == console::Key::Down)
        {
            selected = 1 - selected;
            changed = true;
        }
        else if (key == console::Key::Enter)
        {
            return selected;
        }
        else if (key == console::Key::Escape)
        {
            return -1;
        }
        console::Wait(10);
    }
}

int main()
{
    console::ConsoleGuard guard;
    random_device rd;

    while (true)
    {
        int choice = ChooseGame();
        if (choice == 0)
        {
            snake::SnakeGame game(rd(), "snake_best.txt");
            Run(game);
        }
        else if (choice == 1)
        {
            tetris::TetrisGame game(rd());
            Run(game);
        }
        else
        {
            break;
        }
    }

    console::Clear();
    return 0;
}
```

- 메뉴는 게임 루프가 아니므로 `IGame`을 쓰지 않고, 키를 기다리는 작은 반복문으로 만들었습니다. 항목이 둘뿐이라 `↑`든 `↓`든 `1 - selected`로 선택을 바꿉니다.
- 게임 객체는 `if` 블록 안의 지역 변수입니다. 블록을 나오면 소멸하고, 다음에 고르면 새로 만들어집니다.
- `main`의 반복문은 두 게임을 똑같이 `Run(game)` 한 줄로 실행합니다. 게임을 하나 더 만들어도 `IGame`만 구현하면 이 반복문에 `else if` 하나를 더하는 것으로 끝납니다.

**실행 결과**

```text


    CONSOLE GAMES

    > Snake
      Tetris

    Up/Down: select  Enter: start  ESC: quit
```

선택한 항목은 노랑, 나머지는 회색으로 찍힙니다.

**CMake로 빌드하기**

```cmake
cmake_minimum_required(VERSION 3.20)
project(ConsoleGames LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(engine STATIC
    console/Console.cpp
    core/IGame.cpp
    snake/SnakeGame.cpp
    tetris/TetrisGame.cpp
)
target_include_directories(engine PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})
if (MSVC)
    target_compile_options(engine PUBLIC /source-charset:utf-8)
endif()

add_executable(games main.cpp)
target_link_libraries(games PRIVATE engine)

enable_testing()

add_executable(move_check tests/move_check.cpp)
target_link_libraries(move_check PRIVATE engine)
add_test(NAME move_check COMMAND move_check)

add_executable(rotate_check tests/rotate_check.cpp)
target_link_libraries(rotate_check PRIVATE engine)
add_test(NAME rotate_check COMMAND rotate_check)

add_executable(lines_check tests/lines_check.cpp)
target_link_libraries(lines_check PRIVATE engine)
add_test(NAME lines_check COMMAND lines_check)
```

- 게임 코드를 25-11의 정적 라이브러리 `engine` 하나로 묶고, 게임 실행 파일과 확인 프로그램 세 개가 모두 이 라이브러리에 연결합니다. 같은 소스를 실행 파일마다 다시 적지 않아도 됩니다.
- `target_include_directories`를 25-11처럼 `PUBLIC`으로 주었으므로 `engine`에 연결한 모든 타깃이 프로젝트 폴더를 기준으로 `#include "console/Console.h"`를 찾습니다.
- 확인 프로그램은 한글을 출력하므로 25-5와 25-10에서처럼 `/source-charset:utf-8`을 줍니다. 이 옵션을 빼면 UTF-8로 저장한 소스를 코드 페이지 949로 읽어 경고 C4819가 나고 한글이 깨집니다. `/utf-8`을 쓰지 않는 이유도 25-5와 같습니다. 이 툴킷은 콘솔의 코드 페이지를 바꾸지 않으므로, 실행 파일 안의 문자열은 949 형식이어야 콘솔에 제대로 찍힙니다. 옵션을 `PUBLIC`으로 주었으므로 `engine`에 연결한 타깃에도 함께 적용됩니다.
- `enable_testing`과 `add_test`는 26-17에서 쓴 그대로입니다. 등록한 확인 프로그램은 `main`이 0을 돌려주면 성공, 아니면 실패로 기록됩니다.

「x64 Native Tools Command Prompt for VS」에서 `ConsoleGames` 폴더로 가서 구성, 빌드, 테스트를 차례로 실행합니다. 게임이므로 25-6의 Release 구성으로 빌드하고, 테스트도 `-C Release`로 같은 구성을 고릅니다.

```text
cmake -S . -B build
cmake --build build --config Release
ctest --test-dir build -C Release --output-on-failure
```

**실행 결과**

```text
Test project C:/ConsoleGames/build
    Start 1: move_check
1/3 Test #1: move_check .......................   Passed    0.03 sec
    Start 2: rotate_check
2/3 Test #2: rotate_check .....................   Passed    0.03 sec
    Start 3: lines_check
3/3 Test #3: lines_check ......................   Passed    0.03 sec

100% tests passed, 0 tests failed out of 3

Total Test time (real) =   0.14 sec
```

`ctest`의 출력입니다. 빌드가 끝나면 `build\Release` 폴더에 `games.exe`와 확인 프로그램 세 개가 생깁니다. 규칙 코드를 고친 뒤 `ctest`를 다시 돌리면 이동, 회전, 줄 삭제가 여전히 맞게 동작하는지 바로 알 수 있습니다. 게임은 `build\Release\games.exe`를 실행합니다. 25-14처럼 Visual Studio에서 「파일」 → 「열기」 → 「폴더」로 `ConsoleGames` 폴더를 열어 CMake 프로젝트로 빌드해도 됩니다.

**두 게임이 나눠 쓴 것**

| 부품 | 뱀 | 테트리스 |
|---|---|---|
| `console`의 `Put`, `Write`, `DrawBox`, `Clear` | 머리, 몸통, 꼬리, 벽 | 칸, 테두리, 패널 |
| `ReadKey`와 `Key` | 방향 전환, `R`, Esc | 이동, 회전, 드롭, `R`, Esc |
| `IGame`과 `Run` | 틱마다 한 칸 전진 | 틱마다 한 칸 낙하 |
| `GetTickMs`로 속도 바꾸기 | 50점마다 20ms씩 빠르게 | 레벨마다 50ms씩 빠르게 |
| `Vec2`와 `+`, `==` | 머리 위치, 방향, 충돌 | 블록 위치, 이동량 |
| `<random>` | 먹이 위치 | 블록 주머니 섞기 |
| 바뀐 칸만 그리기 | 세 칸 | `m_drawn`과 비교 |
| `Init`으로 다시 시작 | `R` | `R` |

화면, 입력, 시간, 루프는 한 번만 만들었고, 두 게임은 규칙과 그림만 각자 가집니다.

## 연습문제

모든 문제는 본문에서 완성한 프로젝트를 고치거나 넓힙니다. 정답에는 새로 쓰거나 바꾸는 부분만 싣고, 나머지는 본문 코드 그대로입니다. 화면은 Visual Studio에서 `Ctrl + F5`로 실행했을 때의 모습입니다.

### 쉬움

#### 1. 모서리가 있는 상자

`console`의 함수만 써서 모서리는 `+`, 위아래 변은 `-`, 양옆 변은 `|`로 그리는 함수 `DrawFrame(int x, int y, int width, int height, console::Color color)`를 `main.cpp`에 만드세요. `(4, 2)`에서 시작하는 가로 16칸, 세로 5칸 상자를 청록색으로 그리고, 상자 가운데 줄 `(6, 4)`에 흰색으로 `Arin HP 120`을 쓰세요.

**입력 예**

없음

**출력 예**

```text


    +--------------+
    |              |
    | Arin HP 120  |
    |              |
    +--------------+
```

<details><summary>정답</summary>

```cpp
// main.cpp
#include "console/Console.h"
#include <string>
using namespace std;

void DrawFrame(int x, int y, int width, int height, console::Color color)
{
    string edge = "+" + string(width - 2, '-') + "+";
    console::Write(x, y, edge, color);
    console::Write(x, y + height - 1, edge, color);

    for (int row = y + 1; row < y + height - 1; row++)
    {
        console::Put(x, row, '|', color);
        console::Put(x + width - 1, row, '|', color);
    }
}

int main()
{
    console::ConsoleGuard guard;
    console::Clear();

    DrawFrame(4, 2, 16, 5, console::Color::Cyan);
    console::Write(6, 4, "Arin HP 120", console::Color::White);

    console::MoveTo(0, 8);
    return 0;
}
```

`DrawBox`와 같은 구조입니다. 위아래 변은 양 끝의 `+` 사이에 `-`를 `width - 2`개 넣은 문자열로 한 번에 쓰고, 양옆 변은 줄마다 `|`를 두 개 찍습니다.

</details>

#### 2. 뱀의 길이 표시

뱀 게임의 점수 줄 끝에 `LENGTH`와 지금 뱀의 칸 수를 함께 보이도록 `SnakeGame::Render`를 고치세요.

**입력 예**

```text
게임을 시작하고 아무 키도 누르지 않음
```

**출력 예**

```text
SCORE 0  BEST 0  LENGTH 5
```

<details><summary>정답</summary>

```cpp
// snake/SnakeGame.cpp 의 Render 에서 점수 줄
        console::Write(0, Height, "SCORE " + to_string(m_score) + "  BEST " + to_string(m_best)
                                      + "  LENGTH " + to_string(m_body.size()) + "  ");
```

뱀의 칸 수는 몸통 `deque`의 원소 수이므로 `m_body.size()`입니다. 먹이를 먹은 틱에만 `pop_back`을 하지 않으므로 먹을 때마다 1씩 늘어납니다. 줄 끝의 공백 두 칸은 숫자의 자릿수가 줄어들 때 옛 글자를 지웁니다.

</details>

#### 3. WASD로도 움직이기

`Key`에 `W`, `A`, `S`, `D`를 더하고 `ToKey`가 대문자와 소문자를 모두 바꾸게 하세요. 뱀 게임에서 `W`, `S`, `A`, `D`가 각각 `↑`, `↓`, `←`, `→`와 같은 일을 하게 하세요.

**입력 예**

```text
오른쪽으로 가는 중에 w
```

**출력 예**

```text
뱀이 ↑를 누른 것과 똑같이 위로 꺾는다
```

<details><summary>정답</summary>

```cpp
// console/Console.h
    enum class Key
    {
        None, Up, Down, Left, Right, Space, Enter, Escape, R, W, A, S, D, Other
    };
```

```cpp
// console/Console.cpp 의 ToKey 에서 글자 키 switch 에 추가
        case 'w':
        case 'W':
            return Key::W;
        case 'a':
        case 'A':
            return Key::A;
        case 's':
        case 'S':
            return Key::S;
        case 'd':
        case 'D':
            return Key::D;
```

```cpp
// snake/SnakeGame.cpp 의 HandleInput 에서 방향 switch
        switch (key)
        {
        case console::Key::Up:
        case console::Key::W:
            Turn(Direction::Up);
            break;
        case console::Key::Down:
        case console::Key::S:
            Turn(Direction::Down);
            break;
        case console::Key::Left:
        case console::Key::A:
            Turn(Direction::Left);
            break;
        case console::Key::Right:
        case console::Key::D:
            Turn(Direction::Right);
            break;
        default:
            break;
        }
```

`case` 두 개를 문장 없이 이어 적으면 두 값 모두 아래 문장을 실행합니다. Caps Lock이 켜져 있으면 `_getch`가 대문자 코드를 돌려주므로 `ToKey`는 두 코드를 모두 받습니다.

</details>

#### 4. 일시 정지

뱀 게임에서 `P`를 누르면 멈추고, 한 번 더 누르면 이어서 움직이게 하세요. 멈춘 동안에는 점수 줄 아래에 노란색으로 `PAUSED`를 보이세요.

**입력 예**

```text
게임 중에 p
```

**출력 예**

```text
SCORE 0  BEST 0
PAUSED
```

<details><summary>정답</summary>

`Key` 열거형에 `P`를 더하고 `ToKey`에 `case 'p': case 'P': return Key::P;`를 더합니다. `SnakeGame.h`의 멤버에 `bool m_paused = false;`를 더하고, `Init`에서 `m_paused = false;`로 되돌립니다.

```cpp
// snake/SnakeGame.cpp 의 HandleInput 에서 if (m_dead) 블록 바로 아래
        if (key == console::Key::P)
        {
            m_paused = !m_paused;
            return;
        }
```

```cpp
// snake/SnakeGame.cpp 의 Update 맨 앞
        if (m_dead || m_paused)
        {
            return;
        }
```

```cpp
// snake/SnakeGame.cpp 의 Render 에서 점수 줄 바로 아래
        console::Write(0, Height + 1, m_paused ? "PAUSED" : "      ", console::Color::Yellow);
```

멈춘 동안에도 `Run`은 틱마다 `Update`를 부르지만, `Update`가 바로 돌아가므로 뱀이 움직이지 않습니다. 다시 움직일 때는 `PAUSED`와 같은 길이의 공백을 찍어 글자를 지웁니다. 죽은 뒤에는 `if (m_dead)` 블록에서 먼저 돌아가므로 `P`가 무시되고, 게임 오버 줄과 겹치지 않습니다.

</details>

#### 5. 벽 통과

뱀이 벽에 닿으면 죽지 않고 반대편 벽 안쪽 칸으로 나오게 하세요. 몸에 부딪히면 그대로 죽습니다.

**입력 예**

```text
게임을 시작하자마자 ↑
```

**출력 예**

```text
####################
#      o           #
#      o           #
#                  #
#                  #
#                  #
#                  #
#                  #
#      O           #
#      o           #
#      o           #
####################
```

<details><summary>정답</summary>

```cpp
// snake/SnakeGame.cpp 의 Update 에서 next 를 구한 뒤
        Vec2 next = head + ToVec(m_dir);
        if (next.x <= 0)
        {
            next.x = Width - 2;
        }
        else if (next.x >= Width - 1)
        {
            next.x = 1;
        }
        if (next.y <= 0)
        {
            next.y = Height - 2;
        }
        else if (next.y >= Height - 1)
        {
            next.y = 1;
        }
        bool eat = (next == m_food);
```

벽에 죽는 `if` 문을 지우고 이 코드로 바꿉니다. 위쪽 벽 `y = 0`으로 가려 하면 아래쪽 벽 바로 위 `y = Height - 2`로 옮깁니다. 먹이 검사 `eat`는 위치를 옮긴 뒤에 해야 반대편에서 나오자마자 먹이를 먹는 경우도 맞게 처리됩니다. 출력 예는 위로 올라간 뱀의 머리가 아래쪽에서 다시 나와 올라오는 중인 모습입니다.

</details>

### 보통

#### 6. 장애물이 있는 판

뱀 판을 문자열 12줄로 된 지도로 바꾸고, 지도의 `#`은 바깥 벽이든 안쪽 장애물이든 모두 부딪히면 죽게 하세요. 먹이도 `#` 위에는 놓이지 않아야 합니다.

**입력 예**

```text
게임을 시작하자마자 ↑
```

**출력 예**

```text
####################
#                  #
#                  #
# * ######         #
#      O           #
#   oooo           #
#                  #
#            #     #
#            #     #
#            #     #
#                  #
####################
SCORE 0  BEST 0
GAME OVER  R: restart  ESC: quit
```

<details><summary>정답</summary>

```cpp
// snake/SnakeGame.cpp 의 namespace snake 바로 안
    namespace
    {
        const string Map[SnakeGame::Height] = {
            "####################",
            "#                  #",
            "#                  #",
            "#   ######         #",
            "#                  #",
            "#                  #",
            "#                  #",
            "#            #     #",
            "#            #     #",
            "#            #     #",
            "#                  #",
            "####################",
        };

        bool IsWall(Vec2 pos)
        {
            return Map[pos.y][pos.x] == '#';
        }
    }
```

```cpp
// Update 의 벽 검사
        if (IsWall(next))
        {
            Die();
            return;
        }
```

```cpp
// PlaceFood 의 조건
            if (!IsWall(pos) && none_of(m_body.begin(), m_body.end(), [pos](Vec2 part) { return part == pos; }))
```

```cpp
// Render 의 전체 그리기에서 DrawBox 대신
            for (int y = 0; y < Height; y++)
            {
                console::Write(0, y, Map[y]);
            }
```

지도의 각 줄은 `Width`와 같은 20글자여야 `Map[pos.y][pos.x]`가 판의 칸과 맞습니다. 바깥 벽도 지도에 들어 있으므로 범위 검사 대신 `IsWall` 하나로 모든 벽을 처리합니다. 출력 예에서 뱀은 위로 한 칸 올라간 뒤 장애물 `######`에 부딪혔습니다.

</details>

#### 7. 고스트 블록

테트리스에서 지금 블록을 하드 드롭하면 떨어질 자리를 `::`로 미리 보여 주세요. 블록이 움직이면 고스트도 따라 움직여야 합니다.

**입력 예**

```text
첫 블록을 ← 세 번, Space로 떨어뜨림
```

**출력 예**

```text
######################
# . . . . . . . . . .#  NEXT
# . . . . . . . . . .#
# . . . .[][] . . . .#  [][][][]
# . . . .[][] . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  SCORE 0
# . . . . . . . . . .#  LINES 0
# . . . . . . . . . .#  LEVEL 1
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  Left/Right: move
# . . . . . . . . . .#  Up: rotate
# . . . . . . . . . .#  Down: soft drop
# . . . . . . . . . .#  Space: hard drop
# . . . . . . . . . .#  ESC: quit
# . . . . . . . . . .#
# . . . . . . . . . .#
# . .[] .:::: . . . .#
#[][][] .:::: . . . .#
######################
```

<details><summary>정답</summary>

```cpp
// tetris/TetrisGame.cpp 의 이름 없는 네임스페이스
        const int GhostCell = PieceCount + 1;

        void Stamp(Board& frame, const Piece& piece, int value)
        {
            for (int y = 0; y < 4; y++)
            {
                for (int x = 0; x < 4; x++)
                {
                    if (CellOf(piece.type, piece.rotation, x, y))
                    {
                        frame[piece.pos.y + y][piece.pos.x + x] = value;
                    }
                }
            }
        }
```

```cpp
// DrawCell 의 if (cell == 0) 블록 바로 아래
            else if (cell == GhostCell)
            {
                console::Write(sx, sy, "::");
            }
```

```cpp
// Render 에서 frame 을 만드는 부분
        Board frame = m_board;
        if (!m_gameOver)
        {
            Piece ghost = m_piece;
            while (TryMove(m_board, ghost, 0, 1))
            {
            }
            Stamp(frame, ghost, GhostCell);
            Stamp(frame, m_piece, m_piece.type + 1);
        }
```

고스트는 하드 드롭과 같은 방법으로 복사본을 끝까지 내려 구합니다. 판에 없는 값 8을 고스트 칸으로 정해 `frame`에 먼저 쓰고, 그 위에 진짜 블록을 씁니다. 블록이 바닥 가까이 내려와 고스트와 겹치면 블록이 보입니다. `frame`과 `m_drawn` 비교는 그대로이므로 고스트가 움직일 때도 바뀐 칸만 다시 그려집니다. `ColorOf`의 배열은 0\~7만 있으므로 고스트 칸은 `ColorOf`를 부르기 전에 따로 처리합니다.

</details>

#### 8. 홀드

테트리스에서 `C`를 누르면 지금 블록을 보관하고, 보관한 블록이 있으면 지금 블록과 맞바꾸게 하세요. 블록 하나가 고정될 때까지는 한 번만 쓸 수 있습니다. 보관한 블록은 패널 아래쪽 `HOLD` 칸에 보이세요.

**입력 예**

```text
게임을 시작하자마자 c
```

**출력 예**

```text
######################
# . . . . . . . . . .#  NEXT
# . . . . . . . . . .#
# . . . .[][] . . . .#  [][][][]
# . . . .[][] . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  SCORE 0
# . . . . . . . . . .#  LINES 0
# . . . . . . . . . .#  LEVEL 1
# . . . . . . . . . .#
# . . . . . . . . . .#
# . . . . . . . . . .#  Left/Right: move
# . . . . . . . . . .#  Up: rotate
# . . . . . . . . . .#  Down: soft drop
# . . . . . . . . . .#  Space: hard drop
# . . . . . . . . . .#  ESC: quit
# . . . . . . . . . .#  HOLD
# . . . . . . . . . .#      []
# . . . . . . . . . .#  [][][]
# . . . . . . . . . .#
######################
```

<details><summary>정답</summary>

`Key`에 `C`를, `ToKey`에 `case 'c': case 'C': return Key::C;`를 더합니다. `TetrisGame.h`에서 `DrawNext` 선언을 `void Hold();`와 `void DrawPanel(int top, const char* label, int type);`로 바꾸고, 멤버 `int m_hold = -1;`, `bool m_holdUsed = false;`를 더합니다.

```cpp
// tetris/TetrisGame.cpp
    void TetrisGame::Hold()
    {
        if (m_holdUsed)
        {
            return;
        }

        if (m_hold < 0)
        {
            m_hold = m_piece.type;
            Spawn();
        }
        else
        {
            int type = m_hold;
            m_hold = m_piece.type;
            m_piece = Piece{type, 0, Vec2{3, 0}};
        }
        m_holdUsed = true;
    }

    void TetrisGame::DrawPanel(int top, const char* label, int type)
    {
        console::Write(PanelX, top, label);
        for (int y = 0; y < 4; y++)
        {
            for (int x = 0; x < 4; x++)
            {
                int sx = PanelX + x * 2;
                if (type >= 0 && CellOf(type, 0, x, y))
                {
                    console::Write(sx, top + 1 + y, "[]", ColorOf(type + 1));
                }
                else
                {
                    console::Write(sx, top + 1 + y, "  ");
                }
            }
        }
    }
```

- `Init`에서 `m_hold = -1;`, `m_holdUsed = false;`로 되돌리고, `LockAndNext`에서 `Spawn()` 바로 앞에 `m_holdUsed = false;`를 넣습니다.
- `HandleInput`의 `switch`에 `case console::Key::C: Hold(); break;`를 더합니다.
- `Render`의 `DrawNext();`를 `DrawPanel(1, "NEXT", m_next);`와 `DrawPanel(17, "HOLD", m_hold);`로 바꿉니다.

처음 보관할 때는 맞바꿀 블록이 없으므로 다음 블록을 `Spawn`으로 꺼냅니다. 맞바꿀 때는 꺼낸 블록을 맨 위 가운데에 기본 방향으로 놓습니다. `m_holdUsed`가 없으면 `C`를 계속 눌러 블록을 무한히 바꿀 수 있습니다. `DrawNext`를 위치와 제목을 받는 `DrawPanel`로 바꿔 두 패널이 같은 함수를 씁니다. 출력 예에서는 첫 블록 L이 `HOLD`로 들어가고, 다음 블록이던 O가 판에 나왔습니다.

</details>

### 어려움

#### 9. 세 번째 게임 2048

4×4 칸에 숫자 타일을 밀어 합치는 2048을 `IGame`으로 만들어 메뉴의 세 번째 항목으로 넣으세요. 규칙은 다음과 같습니다.

- 시작할 때 빈칸 두 곳에 타일이 생깁니다. 새 타일은 10번에 한 번 4, 나머지는 2입니다.
- 화살표를 누르면 모든 타일이 그쪽 끝으로 밀리고, 같은 수가 맞닿으면 하나로 합쳐집니다. 한 번 밀 때 한 타일은 한 번만 합쳐집니다. 합쳐서 생긴 수만큼 점수를 얻습니다.
- 밀어서 무엇이든 움직였을 때만 새 타일이 하나 생깁니다. 더 움직일 수 없으면 게임 오버입니다.

**입력 예**

```text
메뉴에서 ↑로 2048을 고르고 Enter, 화살표를 몇 번 누름
```

**출력 예**

```text


    CONSOLE GAMES

      Snake
      Tetris
    > 2048

    Up/Down: select  Enter: start  ESC: quit
```

```text
##########################
#     2     4     2     .#
#                        #
#     8     .     .     .#
#                        #
#     .     .     .     2#
#                        #
#     .     .     .     .#
##########################
SCORE 20
```

<details><summary>정답</summary>

```cpp
// game2048/Game2048.h
#pragma once
#include "core/IGame.h"
#include <array>
#include <random>

namespace game2048
{
    constexpr int Size = 4;
    using Line = std::array<int, Size>;
    using Grid = std::array<Line, Size>;

    bool SlideLeft(Line& line, int& gained);

    class Game2048 : public IGame
    {
    public:
        explicit Game2048(unsigned int seed);

        void Init() override;
        void HandleInput(console::Key key) override;
        void Update() override;
        void Render() override;
        bool IsOver() const override;
        int GetTickMs() const override;

    private:
        bool Move(console::Key key);
        void AddTile();
        bool CanMove() const;

        Grid m_grid{};
        int m_score = 0;
        bool m_gameOver = false;
        bool m_quit = false;
        bool m_fullRedraw = true;
        std::mt19937 m_rng;
    };
}
```

```cpp
// game2048/Game2048.cpp
#include "game2048/Game2048.h"
#include "core/Vec2.h"
#include <string>
#include <vector>
using namespace std;

namespace game2048
{
    namespace
    {
        int& At(Grid& grid, console::Key key, int i, int j)
        {
            switch (key)
            {
            case console::Key::Right:
                return grid[i][Size - 1 - j];
            case console::Key::Up:
                return grid[j][i];
            case console::Key::Down:
                return grid[Size - 1 - j][i];
            default:
                return grid[i][j];
            }
        }
    }

    bool SlideLeft(Line& line, int& gained)
    {
        Line result{};
        int count = 0;
        bool merged = false;

        for (int value : line)
        {
            if (value == 0)
            {
                continue;
            }

            if (count > 0 && result[count - 1] == value && !merged)
            {
                result[count - 1] *= 2;
                gained += result[count - 1];
                merged = true;
            }
            else
            {
                result[count] = value;
                count++;
                merged = false;
            }
        }

        bool changed = (result != line);
        line = result;
        return changed;
    }

    Game2048::Game2048(unsigned int seed)
        : m_rng(seed)
    {
    }

    void Game2048::Init()
    {
        for (auto& row : m_grid)
        {
            row.fill(0);
        }
        m_score = 0;
        m_gameOver = false;
        m_quit = false;
        m_fullRedraw = true;
        AddTile();
        AddTile();
    }

    bool Game2048::Move(console::Key key)
    {
        bool moved = false;

        for (int i = 0; i < Size; i++)
        {
            Line line;
            for (int j = 0; j < Size; j++)
            {
                line[j] = At(m_grid, key, i, j);
            }

            if (SlideLeft(line, m_score))
            {
                moved = true;
            }

            for (int j = 0; j < Size; j++)
            {
                At(m_grid, key, i, j) = line[j];
            }
        }
        return moved;
    }

    void Game2048::AddTile()
    {
        vector<Vec2> empty;
        for (int y = 0; y < Size; y++)
        {
            for (int x = 0; x < Size; x++)
            {
                if (m_grid[y][x] == 0)
                {
                    empty.push_back(Vec2{x, y});
                }
            }
        }
        if (empty.empty())
        {
            return;
        }

        uniform_int_distribution<int> pick(0, static_cast<int>(empty.size()) - 1);
        uniform_int_distribution<int> ten(0, 9);
        Vec2 pos = empty[pick(m_rng)];
        m_grid[pos.y][pos.x] = (ten(m_rng) == 0) ? 4 : 2;
    }

    bool Game2048::CanMove() const
    {
        for (int y = 0; y < Size; y++)
        {
            for (int x = 0; x < Size; x++)
            {
                int value = m_grid[y][x];
                if (value == 0)
                {
                    return true;
                }
                if (x + 1 < Size && m_grid[y][x + 1] == value)
                {
                    return true;
                }
                if (y + 1 < Size && m_grid[y + 1][x] == value)
                {
                    return true;
                }
            }
        }
        return false;
    }

    void Game2048::HandleInput(console::Key key)
    {
        if (key == console::Key::Escape)
        {
            m_quit = true;
            return;
        }

        if (m_gameOver)
        {
            if (key == console::Key::R)
            {
                Init();
            }
            return;
        }

        bool arrow = key == console::Key::Left || key == console::Key::Right ||
                     key == console::Key::Up || key == console::Key::Down;
        if (arrow && Move(key))
        {
            AddTile();
            m_gameOver = !CanMove();
        }
    }

    void Game2048::Update()
    {
    }

    void Game2048::Render()
    {
        if (m_fullRedraw)
        {
            console::Clear();
            console::DrawBox(0, 0, Size * 6 + 2, Size * 2 + 1);
            m_fullRedraw = false;
        }

        for (int y = 0; y < Size; y++)
        {
            for (int x = 0; x < Size; x++)
            {
                int value = m_grid[y][x];
                string text = (value == 0) ? "." : to_string(value);
                text = string(6 - text.size(), ' ') + text;
                console::Write(1 + x * 6, 1 + y * 2, text, value >= 64 ? console::Color::Yellow : console::Color::White);
            }
        }

        console::Write(0, Size * 2 + 1, "SCORE " + to_string(m_score) + "  ");
        if (m_gameOver)
        {
            console::Write(0, Size * 2 + 2, "GAME OVER  R: restart  ESC: quit", console::Color::Red);
        }
    }

    bool Game2048::IsOver() const
    {
        return m_quit;
    }

    int Game2048::GetTickMs() const
    {
        return 1000;
    }
}
```

```cpp
// main.cpp 의 바뀌는 부분
#include "game2048/Game2048.h"

int ChooseGame()
{
    const int Count = 3;
    const char* names[Count] = {"Snake", "Tetris", "2048"};
    int selected = 0;
    bool changed = true;

    console::Clear();
    console::Write(4, 2, "CONSOLE GAMES", console::Color::White);
    console::Write(4, 8, "Up/Down: select  Enter: start  ESC: quit");

    while (true)
    {
        if (changed)
        {
            for (int i = 0; i < Count; i++)
            {
                console::Color color = (i == selected) ? console::Color::Yellow : console::Color::Gray;
                console::Write(4, 4 + i, (i == selected) ? "> " : "  ", color);
                console::Write(6, 4 + i, names[i], color);
            }
            changed = false;
        }

        console::Key key = console::ReadKey();
        if (key == console::Key::Up)
        {
            selected = (selected + Count - 1) % Count;
            changed = true;
        }
        else if (key == console::Key::Down)
        {
            selected = (selected + 1) % Count;
            changed = true;
        }
        else if (key == console::Key::Enter)
        {
            return selected;
        }
        else if (key == console::Key::Escape)
        {
            return -1;
        }
        console::Wait(10);
    }
}

// main 의 반복문에서 else 앞에 추가
        else if (choice == 2)
        {
            game2048::Game2048 game(rd());
            Run(game);
        }
```

- 네 방향을 따로 짜지 않고, 모든 줄을 "왼쪽으로 미는" `SlideLeft` 하나로 처리합니다. `At`은 방향에 따라 `i`번째 줄의 `j`번째 칸을 참조로 돌려줍니다. 오른쪽으로 밀 때는 줄을 오른쪽 끝부터 읽으므로, 그 순서로 꺼낸 줄을 왼쪽으로 미는 것이 곧 오른쪽으로 미는 것입니다.
- `SlideLeft`는 0이 아닌 수를 앞에서부터 옮겨 담으며, 바로 앞에 담은 수와 같고 그 수가 이번에 합쳐진 것이 아닐 때만 합칩니다. `[2, 2, 2, 2]`는 `[4, 4, 0, 0]`이 되고 `[8, 0, 0, 0]`이 되지 않습니다.
- 2048은 시간이 흘러도 바뀌는 것이 없으므로 `Update`는 비워 두고, 키를 누를 때만 상태가 바뀝니다. `Run`은 틱마다 `Render`를 부르지만 16칸만 그리므로 부담이 없습니다.
- `CMakeLists.txt`의 `engine` 소스 목록에 `game2048/Game2048.cpp`를 더합니다. 메뉴의 항목이 셋이 되어 `1 - selected` 대신 나머지 연산으로 위아래를 돌립니다.

</details>

#### 10. 2인용 뱀

한 화면에서 두 사람이 하는 뱀 게임 `DuelGame`을 `IGame`으로 만드세요. 1번 선수는 화살표, 2번 선수는 3번 문제의 `W`, `A`, `S`, `D`로 움직입니다. 판은 벽을 포함해 가로 30칸, 세로 14칸이고 먹이는 없습니다. 벽이나 어느 쪽 몸이든 부딪힌 선수가 지고, 두 머리가 같은 칸으로 들어가거나 둘이 동시에 부딪히면 비깁니다. 끝나면 결과를 보이고 `R`로 다시 시작합니다.

**입력 예**

```text
2번 선수가 w를 눌러 위쪽 벽으로 가고, 1번 선수는 ↓를 누름
```

**출력 예**

```text
##############################
#     O                      #
#     o                      #
#     o                      #
#                            #
#                            #
#                            #
#                   o        #
#                   o        #
#                   O        #
#                            #
#                            #
#                            #
##############################
P1: arrows  P2: WASD  ESC: quit
P1 WINS   R: restart
```

<details><summary>정답</summary>

```cpp
// snake/DuelGame.h
#pragma once
#include "core/IGame.h"
#include "core/Vec2.h"
#include "snake/SnakeGame.h"
#include <deque>

namespace snake
{
    struct Snake
    {
        std::deque<Vec2> body;
        Direction dir = Direction::Right;
        Direction nextDir = Direction::Right;
        console::Color color = console::Color::Green;
        bool dead = false;
        Vec2 oldHead;
        Vec2 oldTail;
    };

    class DuelGame : public IGame
    {
    public:
        static constexpr int Width = 30;
        static constexpr int Height = 14;

        void Init() override;
        void HandleInput(console::Key key) override;
        void Update() override;
        void Render() override;
        bool IsOver() const override;
        int GetTickMs() const override;

    private:
        bool IsBlocked(Vec2 pos) const;

        Snake m_players[2];
        bool m_roundOver = false;
        bool m_quit = false;
        bool m_fullRedraw = true;
        bool m_moved = false;
    };
}
```

```cpp
// snake/DuelGame.cpp
#include "snake/DuelGame.h"
#include <algorithm>
using namespace std;

namespace snake
{
    namespace
    {
        void Turn(Snake& snake, Direction dir)
        {
            if (ToVec(dir) + ToVec(snake.dir) == Vec2{0, 0})
            {
                return;
            }
            snake.nextDir = dir;
        }
    }

    void DuelGame::Init()
    {
        m_players[0] = Snake{};
        m_players[0].body = {Vec2{24, 4}, Vec2{25, 4}, Vec2{26, 4}};
        m_players[0].dir = Direction::Left;
        m_players[0].nextDir = Direction::Left;

        m_players[1] = Snake{};
        m_players[1].body = {Vec2{5, 9}, Vec2{4, 9}, Vec2{3, 9}};
        m_players[1].color = console::Color::Cyan;

        m_roundOver = false;
        m_quit = false;
        m_fullRedraw = true;
        m_moved = false;
    }

    void DuelGame::HandleInput(console::Key key)
    {
        if (key == console::Key::Escape)
        {
            m_quit = true;
            return;
        }

        if (m_roundOver)
        {
            if (key == console::Key::R)
            {
                Init();
            }
            return;
        }

        switch (key)
        {
        case console::Key::Up:
            Turn(m_players[0], Direction::Up);
            break;
        case console::Key::Down:
            Turn(m_players[0], Direction::Down);
            break;
        case console::Key::Left:
            Turn(m_players[0], Direction::Left);
            break;
        case console::Key::Right:
            Turn(m_players[0], Direction::Right);
            break;
        case console::Key::W:
            Turn(m_players[1], Direction::Up);
            break;
        case console::Key::S:
            Turn(m_players[1], Direction::Down);
            break;
        case console::Key::A:
            Turn(m_players[1], Direction::Left);
            break;
        case console::Key::D:
            Turn(m_players[1], Direction::Right);
            break;
        default:
            break;
        }
    }

    bool DuelGame::IsBlocked(Vec2 pos) const
    {
        if (pos.x <= 0 || pos.x >= Width - 1 || pos.y <= 0 || pos.y >= Height - 1)
        {
            return true;
        }

        for (const Snake& snake : m_players)
        {
            if (find(snake.body.begin(), snake.body.end(), pos) != snake.body.end())
            {
                return true;
            }
        }
        return false;
    }

    void DuelGame::Update()
    {
        if (m_roundOver)
        {
            return;
        }

        Vec2 next[2];
        for (int i = 0; i < 2; i++)
        {
            m_players[i].dir = m_players[i].nextDir;
            next[i] = m_players[i].body.front() + ToVec(m_players[i].dir);
            m_players[i].dead = IsBlocked(next[i]);
        }

        if (next[0] == next[1])
        {
            m_players[0].dead = true;
            m_players[1].dead = true;
        }

        if (m_players[0].dead || m_players[1].dead)
        {
            m_roundOver = true;
            return;
        }

        for (int i = 0; i < 2; i++)
        {
            Snake& snake = m_players[i];
            snake.oldHead = snake.body.front();
            snake.body.push_front(next[i]);
            snake.oldTail = snake.body.back();
            snake.body.pop_back();
        }
        m_moved = true;
    }

    void DuelGame::Render()
    {
        if (m_fullRedraw)
        {
            console::Clear();
            console::DrawBox(0, 0, Width, Height);
            console::Write(0, Height, "P1: arrows  P2: WASD  ESC: quit");
            for (const Snake& snake : m_players)
            {
                for (Vec2 part : snake.body)
                {
                    console::Put(part.x, part.y, 'o', snake.color);
                }
                console::Put(snake.body.front().x, snake.body.front().y, 'O', snake.color);
            }
            m_fullRedraw = false;
        }
        else if (m_moved)
        {
            for (const Snake& snake : m_players)
            {
                console::Put(snake.oldTail.x, snake.oldTail.y, ' ');
                console::Put(snake.oldHead.x, snake.oldHead.y, 'o', snake.color);
                console::Put(snake.body.front().x, snake.body.front().y, 'O', snake.color);
            }
        }
        m_moved = false;

        if (m_roundOver)
        {
            const char* result = "DRAW";
            if (!m_players[0].dead)
            {
                result = "P1 WINS";
            }
            else if (!m_players[1].dead)
            {
                result = "P2 WINS";
            }
            console::Write(0, Height + 1, result, console::Color::Yellow);
            console::Write(10, Height + 1, "R: restart", console::Color::Yellow);
        }
    }

    bool DuelGame::IsOver() const
    {
        return m_quit;
    }

    int DuelGame::GetTickMs() const
    {
        return 150;
    }
}
```

```cpp
// main.cpp
#include "console/Console.h"
#include "core/IGame.h"
#include "snake/DuelGame.h"

int main()
{
    console::ConsoleGuard guard;

    snake::DuelGame game;
    Run(game);

    console::Clear();
    return 0;
}
```

- 뱀 한 마리의 상태를 `Snake` 구조체로 묶고 두 개를 배열로 가집니다. 방향과 `ToVec`, 반대 방향을 무시하는 규칙은 `SnakeGame`의 것을 그대로 씁니다.
- 한 틱에 두 머리의 다음 칸을 **먼저 모두 구한 뒤** 판정하고, 아무도 안 죽었을 때만 둘을 함께 움직입니다. 한 마리를 먼저 움직이면 나중에 움직이는 쪽만 상대의 새 머리에 부딪혀, 같은 상황에서 누가 먼저 처리되느냐에 따라 승패가 바뀝니다.
- `IsBlocked`는 꼬리 칸도 막힌 칸으로 봅니다. 두 마리 모두 이번 틱에 꼬리가 빠지긴 하지만, 비교를 단순하게 하려고 꼬리까지 모두 검사합니다.
- `ReadKey`는 쌓인 키 가운데 마지막 하나만 돌려주므로, 두 사람이 5밀리초 안에 동시에 누르면 한 사람의 키가 사라질 수 있습니다. 이 경우까지 다루려면 `ReadKey`가 쌓인 키를 모두 `vector<Key>`로 돌려주게 바꾸면 됩니다.
- 출력 예에서는 2번 선수가 위쪽 벽에 부딪혀 1번 선수가 이겼습니다.

</details>

---

[<< 이전 문서](./26-debug-test-basics.md) / ...

[상위 문서로 돌아가기](./README.md)
