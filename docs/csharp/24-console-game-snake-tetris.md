# Chapter 24 콘솔 제어로 뱀/테트리스 만들기

## 학습 목표

- 커서 위치, 색, 화면 지우기로 콘솔 화면의 원하는 칸에 글자를 그릴 수 있다.
- 키를 기다리지 않고 읽어 실시간으로 움직이는 프로그램을 만들 수 있다.
- 입력, 갱신, 출력, 대기를 반복하는 게임 루프를 만들 수 있다.
- `Random`으로 난수를 만들 수 있다.
- 리스트로 뱀의 몸통을 다루어 뱀 게임을 완성할 수 있다.
- 2차원 배열 보드에서 꽉 찬 줄을 지우고 블록을 떨어뜨릴 수 있다.

## 본문

### 24-1 실시간 게임의 구조

Chapter 19의 텍스트 RPG는 플레이어가 메뉴 번호를 입력하고 Enter를 눌러야 다음 일이 일어났습니다. `Console.ReadLine()`이 입력을 받을 때까지 프로그램 전체가 멈춰 기다리기 때문입니다. 뱀 게임이나 테트리스는 다릅니다. 키를 누르지 않아도 뱀은 계속 앞으로 가고 블록은 계속 떨어집니다. 이렇게 플레이어의 입력과 상관없이 시간이 흐르면 세상이 저절로 움직이는 게임을 **실시간 게임**이라고 합니다.

실시간 게임은 다음 네 단계를 아주 짧은 간격으로 끝없이 되풀이합니다. 이 되풀이 구조를 **게임 루프**라고 합니다.

| 단계 | 하는 일 | 뱀 게임의 예 |
|---|---|---|
| ① 입력 | 눌린 키가 있으면 읽는다. 없으면 그냥 넘어간다 | 방향키로 방향을 바꾼다 |
| ② 갱신 | 게임 규칙대로 상태를 바꾼다 | 머리를 한 칸 옮기고 벽에 닿았는지 본다 |
| ③ 출력 | 바뀐 상태를 화면에 그린다 | 새 머리 칸에 `O`를 찍는다 |
| ④ 대기 | 정해진 시간만큼 쉰다 | 0.15초 쉰다 |

```text
① 입력 → ② 갱신 → ③ 출력 → ④ 대기
   ↑                              │
   └──────────────────────────────┘
          이 한 바퀴가 1틱
```

루프가 한 바퀴 도는 것을 **틱**(tick)이라고 합니다. 시계 초침이 똑딱 하고 한 칸 움직이는 것처럼, 게임 세상도 한 틱마다 한 걸음씩 움직입니다. 대기 시간이 0.15초라면 1초에 약 6\~7틱이 돌고, 뱀도 1초에 6\~7칸을 갑니다.

| | Chapter 19 텍스트 RPG | 실시간 게임 |
|---|---|---|
| 입력 | `Console.ReadLine()`으로 Enter까지 기다린다 | 눌린 키가 있을 때만 읽고, 없으면 기다리지 않는다 |
| 진행 단위 | 턴: 플레이어가 입력해야 한 턴이 진행된다 | 틱: 정해진 시간마다 저절로 진행된다 |
| 화면 | 새 줄을 계속 아래에 출력한다 | 같은 자리의 칸을 고쳐 그린다 |
| 쉬는 방법 | 입력을 기다리는 동안 멈춘다 | `Thread.Sleep`으로 정해진 시간만 쉰다 |

입력 없이 틱마다 저절로 움직이는 모습을 먼저 봅니다. 슬라임이 0.5초마다 오른쪽으로 2칸씩 갑니다. 대기에는 Chapter 20의 `Thread.Sleep(밀리초)`를 씁니다. 그 시간 동안 프로그램을 멈추는 메서드이고 `using System.Threading;`이 필요합니다.

```csharp
using System;
using System.Threading;

class Program
{
    static void Main()
    {
        int slimeX = 0;

        for (int tick = 1; tick <= 5; tick++)
        {
            slimeX = slimeX + 2;
            Console.WriteLine($"틱 {tick}: 슬라임 위치 {slimeX}");
            Thread.Sleep(500);
        }
        Console.WriteLine("끝");
    }
}
```

**실행 결과**

```text
틱 1: 슬라임 위치 2
틱 2: 슬라임 위치 4
틱 3: 슬라임 위치 6
틱 4: 슬라임 위치 8
틱 5: 슬라임 위치 10
끝
```

- 아무것도 입력하지 않았는데 0.5초마다 한 줄씩 나타납니다. `for`의 한 회차가 한 틱입니다.
- 매 틱 `slimeX`를 바꾸는 줄이 갱신, `Console.WriteLine`이 출력, `Thread.Sleep(500)`이 대기입니다. 아직 입력 단계가 없고, 화면도 같은 자리를 고치지 않고 줄을 계속 늘립니다. 24-2부터 24-5까지 이 두 가지를 하나씩 바꿉니다.

### 24-2 원하는 칸에 그리기

지금까지 `Console.Write`는 커서가 있는 자리에 글자를 쓰고 커서를 오른쪽으로 옮겼습니다. 줄을 바꾸면 커서는 다음 줄 맨 앞으로 갑니다. 그래서 글자는 항상 위에서 아래로, 왼쪽에서 오른쪽으로만 쌓였습니다.

**`Console.SetCursorPosition(x, y)`**는 커서를 원하는 칸으로 옮깁니다. 그다음 `Console.Write`로 쓰는 글자는 그 칸에 찍힙니다. 콘솔 창은 글자 한 개가 들어가는 칸이 바둑판처럼 놓인 판이라고 생각하면 됩니다.

```text
       x →  0 1 2 3 4 5 6 7 8
  y   0     A . . . . . . . B
  ↓   1     . . . . @ . . . .
      2     . . . . . . . . .
      3     C . . . . . . . *
```

- 왼쪽 위 칸이 `(0, 0)`입니다.
- `x`는 몇 번째 **열**인지, 곧 왼쪽에서 오른쪽으로 몇 칸 갔는지입니다.
- `y`는 몇 번째 **행**인지, 곧 위에서 아래로 몇 칸 내려갔는지입니다. 수학의 좌표와 달리 `y`가 커질수록 **아래**입니다.
- 위 그림의 `@`는 `(4, 1)`, `*`는 `(8, 3)`에 있습니다.

칸 하나에 글자 하나를 찍는 일은 게임에서 수백 번 일어나므로 메서드로 묶어 둡니다.

```text
static void Put(int x, int y, char c)    (x, y) 칸에 글자 c를 하나 찍는다
```

다음 프로그램은 위 그림의 다섯 글자를 찍습니다. 찍는 순서를 일부러 뒤섞었습니다.

```csharp
using System;

class Program
{
    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void Main()
    {
        Console.CursorVisible = false;

        Put(8, 3, '*');
        Put(0, 0, 'A');
        Put(8, 0, 'B');
        Put(0, 3, 'C');
        Put(4, 1, '@');

        Console.SetCursorPosition(0, 5);
        Console.CursorVisible = true;
    }
}
```

**화면 예**

```text
A       B
    @

C       *

```

- `*`를 가장 먼저 찍었지만 화면에서는 `(8, 3)` 자리에 있습니다. 출력 순서와 상관없이 글자가 지정한 칸에 들어갑니다.
- **`Console.CursorVisible = false;`**는 깜빡이는 커서를 숨깁니다. 커서가 그림 위를 돌아다니며 깜빡이면 보기 싫기 때문입니다. 프로그램을 끝내기 전에 `true`로 되돌려 둡니다.
- 마지막 `Console.SetCursorPosition(0, 5);`는 커서를 그림 아래로 내립니다. 이 줄이 없으면 Visual Studio가 프로그램 끝에 출력하는 안내 문구가 커서 자리부터 써져 그림을 덮습니다.

`x`나 `y`가 음수이거나 창의 칸 수보다 크면 `SetCursorPosition`은 `ArgumentOutOfRangeException`을 던지고, 처리하지 않으면 프로그램이 멈춥니다. 메시지는 `The value must be greater than or equal to zero and less than the console's buffer size in that dimension.`로 시작합니다. 콘솔 창을 너무 작게 줄여도 같은 예외가 나므로, 게임 판은 창보다 작게 만듭니다.

이 프로그램처럼 커서를 옮기는 프로그램은 Visual Studio에서 `Ctrl + F5`로 실행해 콘솔 창에서 봅니다. 출력을 파일로 보내는 실행 방식에서는 칸이라는 것이 없어 `SetCursorPosition`이 `IOException`을 던집니다. 그래서 이런 프로그램의 결과는 "실행 결과" 대신 콘솔 창에 보이는 모습인 "화면 예"로 보입니다.

### 24-3 색과 지우기

**`Console.ForegroundColor`**에 색을 넣으면 그 뒤로 쓰는 글자의 색이 바뀝니다. **`Console.BackgroundColor`**는 글자 뒤 바탕의 색입니다. **`Console.ResetColor()`**는 두 색을 원래 색으로 되돌립니다. **`Console.Clear()`**는 화면을 모두 지우고 커서를 `(0, 0)`으로 옮깁니다.

| 쓰는 법 | 뜻 |
|---|---|
| `Console.ForegroundColor = ConsoleColor.Green;` | 글자 색을 초록으로 |
| `Console.BackgroundColor = ConsoleColor.DarkBlue;` | 바탕 색을 짙은 파랑으로 |
| `Console.ResetColor();` | 글자 색과 바탕 색을 원래대로 |
| `Console.Clear();` | 화면 전체를 지우고 커서를 `(0, 0)`으로 |

`ConsoleColor.Green`처럼 `타입이름.이름`으로 쓰는 값은 Chapter 29의 `enum`입니다. 지금은 정해진 색 이름 가운데 하나를 고르는 값이라고 보면 됩니다. 자주 쓰는 색은 다음과 같습니다.

| 이름 | 색 | 이름 | 색 |
|---|---|---|---|
| `Black` | 검정 | `DarkGray` | 짙은 회색 |
| `White` | 흰색 | `Gray` | 회색 |
| `Red` | 빨강 | `DarkRed` | 짙은 빨강 |
| `Green` | 초록 | `DarkGreen` | 짙은 초록 |
| `Blue` | 파랑 | `DarkBlue` | 짙은 파랑 |
| `Yellow` | 노랑 | `DarkYellow` | 짙은 노랑 |
| `Cyan` | 청록 | `Magenta` | 자홍 |

```csharp
using System;
using System.Threading;

class Program
{
    static void Main()
    {
        Console.WriteLine("1초 뒤에 화면이 지워집니다.");
        Thread.Sleep(1000);
        Console.Clear();

        Console.ForegroundColor = ConsoleColor.Green;
        Console.WriteLine("용사 HP 100/100");

        Console.ForegroundColor = ConsoleColor.Red;
        Console.WriteLine("슬라임이 나타났다!");

        Console.ForegroundColor = ConsoleColor.Yellow;
        Console.BackgroundColor = ConsoleColor.DarkBlue;
        Console.WriteLine(" 골드 +30 ");

        Console.ResetColor();
        Console.WriteLine("기본 색으로 돌아왔습니다.");
    }
}
```

**화면 예**

```text
용사 HP 100/100
슬라임이 나타났다!
 골드 +30
기본 색으로 돌아왔습니다.
```

- 첫 문장이 1초 동안 보이다가 `Console.Clear()`로 사라지고, 나머지 네 줄이 화면 맨 위부터 나옵니다.
- 실제 창에서는 첫 줄이 초록, 둘째 줄이 빨강, 셋째 줄이 짙은 파랑 바탕에 노란 글자입니다.
- 색은 한 번 정하면 바꿀 때까지 계속 쓰입니다. 그래서 셋째 줄의 파란 바탕이 넷째 줄로 번지지 않도록 `ResetColor()`를 먼저 불렀습니다.
- `Clear()`는 그 순간의 바탕 색으로 화면을 칠합니다. 바탕 색을 바꾼 채로 지우면 화면 전체가 그 색이 됩니다.

`Clear()`는 화면 전체를 다시 그리게 하므로 게임에서 매 틱 부르면 화면이 깜빡입니다. 게임을 시작할 때 한 번만 부르고, 그 뒤로는 `SetCursorPosition`으로 바뀐 칸만 고칩니다. 깜빡임은 24-6에서 직접 비교합니다.

### 24-4 키 하나 읽기

**`Console.ReadKey(true)`**는 키보드의 키 하나를 읽습니다. `Console.ReadLine()`과 달리 Enter를 기다리지 않고, 키 하나가 눌리는 순간 돌아옵니다. 방향키나 Esc처럼 글자가 아닌 키도 읽을 수 있습니다.

```text
ConsoleKey key = Console.ReadKey(true).Key;
                 └─────────┬─────────┘ └┬┘
                           │            └─ 그 정보 가운데 "어떤 키인가"
                           └─ 키 하나를 읽어 누른 키의 정보를 돌려준다
```

- 괄호 안의 `true`는 누른 키를 화면에 쓰지 않게 합니다. `false`로 주거나 비워 두면 `a`를 눌렀을 때 화면에 `a`가 찍힙니다. 게임에서는 누른 글자가 화면에 찍히면 그림이 망가지므로 늘 `true`를 씁니다.
- `ReadKey`는 누른 키의 여러 정보를 묶은 값을 돌려줍니다. 그 가운데 `.Key`가 어떤 키인지를 나타내는 **`ConsoleKey`** 타입의 값입니다.
- `ConsoleKey`도 `ConsoleColor`처럼 이름이 정해진 값입니다. `ConsoleKey.LeftArrow`, `ConsoleKey.RightArrow`, `ConsoleKey.UpArrow`, `ConsoleKey.DownArrow`, `ConsoleKey.Escape`, `ConsoleKey.Spacebar`, `ConsoleKey.Enter`, 글자 키 `ConsoleKey.A`\~`ConsoleKey.Z`처럼 씁니다. `==`로 비교하고, `Console.WriteLine`으로 출력하면 `LeftArrow` 같은 이름이 나옵니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("방향키를 누르세요. Esc를 누르면 끝납니다.");

        while (true)
        {
            ConsoleKey key = Console.ReadKey(true).Key;

            if (key == ConsoleKey.Escape)
            {
                break;
            }

            if (key == ConsoleKey.LeftArrow)
            {
                Console.WriteLine("왼쪽");
            }
            else if (key == ConsoleKey.RightArrow)
            {
                Console.WriteLine("오른쪽");
            }
            else if (key == ConsoleKey.UpArrow)
            {
                Console.WriteLine("위");
            }
            else if (key == ConsoleKey.DownArrow)
            {
                Console.WriteLine("아래");
            }
            else
            {
                Console.WriteLine($"다른 키: {key}");
            }
        }

        Console.WriteLine("끝");
    }
}
```

**화면 예** (←, →, ↑, A, Esc를 차례로 누름)

```text
방향키를 누르세요. Esc를 누르면 끝납니다.
왼쪽
오른쪽
위
다른 키: A
끝
```

- 키를 누를 때마다 한 줄이 바로 나옵니다. Enter를 누를 필요가 없습니다.
- 누른 키 자체는 화면에 찍히지 않습니다. `ReadKey(true)`의 `true` 때문입니다.
- 실행하면 콘솔 창이 열립니다. 키를 누르기 전에 콘솔 창을 한 번 클릭해 포커스를 준 뒤 조작합니다. Visual Studio 창이 앞에 있으면 키가 콘솔로 가지 않습니다.

`ReadKey`는 키가 눌릴 때까지 **기다립니다**. 키를 누르지 않는 동안 프로그램 전체가 멈춰 있으므로, 이것만으로는 뱀이 저절로 움직이게 만들 수 없습니다.

### 24-5 기다리지 않고 읽기

**`Console.KeyAvailable`**은 지금 읽을 수 있는 키가 있는지를 알려 주는 `bool` 프로퍼티입니다. 키가 눌려 쌓여 있으면 `true`, 아무 키도 없으면 `false`이고, 기다리지 않고 바로 답합니다. 그래서 다음처럼 쓰면 키가 있을 때만 읽고 없을 때는 그냥 지나갈 수 있습니다.

```text
if (Console.KeyAvailable)          ← 눌린 키가 있나? 바로 답한다
{
    ConsoleKey key = Console.ReadKey(true).Key;   ← 키가 있으므로 기다리지 않고 읽는다
    ...
}
```

다음 프로그램은 0.5초마다 틱 번호와 현재 방향을 출력합니다. 방향키를 누르면 다음 틱부터 방향 글자가 바뀝니다.

```csharp
using System;
using System.Threading;

class Program
{
    static void Main()
    {
        string direction = "오른쪽";
        int tick = 0;

        while (true)
        {
            if (Console.KeyAvailable)
            {
                ConsoleKey key = Console.ReadKey(true).Key;

                if (key == ConsoleKey.Escape)
                {
                    break;
                }
                else if (key == ConsoleKey.LeftArrow)
                {
                    direction = "왼쪽";
                }
                else if (key == ConsoleKey.RightArrow)
                {
                    direction = "오른쪽";
                }
                else if (key == ConsoleKey.UpArrow)
                {
                    direction = "위";
                }
                else if (key == ConsoleKey.DownArrow)
                {
                    direction = "아래";
                }
            }

            tick++;
            Console.WriteLine($"틱 {tick}: {direction}");
            Thread.Sleep(500);
        }

        Console.WriteLine("끝");
    }
}
```

**화면 예** (틱 3이 지난 뒤 ↑, 틱 5가 지난 뒤 Esc를 누름)

```text
틱 1: 오른쪽
틱 2: 오른쪽
틱 3: 오른쪽
틱 4: 위
틱 5: 위
끝
```

- 키를 누르지 않아도 틱 번호가 계속 올라갑니다. `KeyAvailable`이 `false`이면 `if` 안으로 들어가지 않으므로 `ReadKey`에서 멈추지 않습니다.
- 키를 누른 틱에만 `direction`이 바뀌고, 그 뒤로는 바뀐 방향이 유지됩니다. 뱀 게임에서 방향키를 한 번 누르면 그 방향으로 계속 가는 것과 같습니다.
- 이 루프에 게임 루프의 네 단계가 모두 들어 있습니다. `if (Console.KeyAvailable)` 부분이 입력, `tick++`가 갱신, `Console.WriteLine`이 출력, `Thread.Sleep(500)`이 대기입니다.

한 틱에 키를 하나만 읽으므로, 한 틱 사이에 키를 여러 번 누르면 나머지는 다음 틱들에서 차례로 읽힙니다.

### 24-6 틱과 속도

글자 `@`가 화면에서 오른쪽으로 달려가게 만들어 봅니다. 매 틱 `x`를 1 늘리고 `(x, 2)`에 `@`를 찍으면 됩니다. 문제는 이전 틱에 찍은 `@`를 어떻게 없애느냐입니다. 두 가지 방법을 비교합니다.

**버전 A: 매 틱 화면 전체를 지우고 다시 그리기**

```csharp
using System;
using System.Threading;

class Program
{
    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void Main()
    {
        Console.CursorVisible = false;

        for (int x = 0; x < 30; x++)
        {
            Console.Clear();
            Put(x, 2, '@');
            Thread.Sleep(100);
        }

        Console.SetCursorPosition(0, 4);
        Console.CursorVisible = true;
    }
}
```

**버전 B: 이전 칸만 지우고 새 칸만 그리기**

```csharp
using System;
using System.Threading;

class Program
{
    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void Main()
    {
        Console.CursorVisible = false;
        Console.Clear();

        for (int x = 0; x < 30; x++)
        {
            if (x > 0)
            {
                Put(x - 1, 2, ' ');
            }
            Put(x, 2, '@');
            Thread.Sleep(100);
        }

        Console.SetCursorPosition(0, 4);
        Console.CursorVisible = true;
    }
}
```

**화면 예** (두 버전 모두 3초 동안 `@`가 오른쪽으로 30칸 이동한 뒤)

```text


                             @

```

- 두 버전의 결과는 같지만 움직이는 동안의 모습이 다릅니다. 버전 A는 `Console.Clear()`가 매 틱 창 전체를 지웠다가 다시 그리므로 화면이 깜빡입니다. 그리는 칸이 많아질수록 더 심해집니다.
- 버전 B는 이전 칸 `(x - 1, 2)`에 공백을 찍어 `@`를 지우고 새 칸에 `@`를 찍습니다. 한 틱에 칸 두 개만 바뀌므로 깜빡이지 않습니다. 게임은 늘 이 방법을 씁니다. 처음에 한 번 전체를 그리고, 그 뒤로는 **바뀐 칸만** 고쳐 그립니다.
- 첫 틱 `x = 0`에는 지울 이전 칸이 없으므로 `if (x > 0)`으로 건너뜁니다.

`Thread.Sleep`에 주는 값이 한 틱의 길이이고, 곧 게임의 속도입니다. 값이 작을수록 빨라집니다.

| `Thread.Sleep` 값 | 1초에 도는 틱 수 | `@`가 30칸 가는 시간 |
|---|---|---|
| `300` | 약 3 | 약 9초 |
| `150` | 약 7 | 약 4.5초 |
| `100` | 약 10 | 약 3초 |
| `50` | 약 20 | 약 1.5초 |

틱마다 그리는 시간도 조금 걸리므로 실제로는 표보다 약간 느립니다. 속도를 바꾸고 싶으면 이 숫자 하나만 바꾸면 되므로, 게임에서는 이 값을 상수나 변수로 두는 것이 좋습니다.

### 24-7 난수

뱀 게임의 먹이는 매번 다른 자리에 나타나야 하고, 테트리스의 블록은 매번 다른 열에서 나와야 합니다. 이렇게 미리 알 수 없게 뽑은 수를 **난수**라고 합니다. C#에서는 **`Random`** 클래스의 객체를 만들고 **`Next`** 메서드로 난수를 받습니다.

| 쓰는 법 | 결과 |
|---|---|
| `Random random = new Random();` | 난수를 만들어 주는 객체를 만든다 |
| `random.Next(n)` | `0` 이상 `n` 미만의 정수 하나 |
| `random.Next(a, b)` | `a` 이상 `b` 미만의 정수 하나. `b`는 나오지 않는다 |
| `Random random = new Random(7);` | 정해진 수 `7`로 시작하는 객체. 실행할 때마다 같은 순서로 수가 나온다 |

주사위는 1부터 6까지이므로 `Next(1, 7)`입니다. 두 번째 수는 "여기까지는 안 됨"이라는 경계라서 하나 더 크게 씁니다. 배열에서 칸을 하나 고를 때는 `Next(배열.Length)`를 쓰면 `0`부터 마지막 인덱스까지가 나옵니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Random random = new Random();

        Console.Write("주사위 10번: ");
        for (int i = 0; i < 10; i++)
        {
            Console.Write(random.Next(1, 7) + " ");
        }
        Console.WriteLine();

        Random fixedRandom = new Random(7);

        Console.Write("씨앗 7    : ");
        for (int i = 0; i < 10; i++)
        {
            Console.Write(fixedRandom.Next(1, 7) + " ");
        }
        Console.WriteLine();
    }
}
```

**실행 결과** (한 예)

```text
주사위 10번: 2 1 3 1 3 3 3 1 3 4
씨앗 7    : 3 6 4 1 3 5 1 6 6 6
```

한 번 더 실행하면 다음처럼 나옵니다.

```text
주사위 10번: 4 6 4 1 6 4 1 6 5 6
씨앗 7    : 3 6 4 1 3 5 1 6 6 6
```

- 첫 줄은 실행할 때마다 달라집니다. 1부터 6까지만 나오고 7은 나오지 않습니다.
- 둘째 줄은 몇 번을 실행해도 같습니다. `new Random(7)`의 `7`을 **씨앗**(seed)이라고 하며, 씨앗이 같으면 나오는 수의 순서가 같습니다. 게임에서는 씨앗 없이 만들고, 규칙이 맞는지 시험할 때는 결과가 늘 같도록 씨앗을 줍니다.
- `Random` 객체는 프로그램에서 하나만 만들어 두고 `Next`를 여러 번 부릅니다. 난수가 필요할 때마다 `new Random()`을 새로 만들 이유가 없고, 예전 .NET Framework에서는 짧은 사이에 새로 만든 객체들이 같은 수를 내기도 했습니다.

### 24-8 뱀 게임 설계

여기부터 뱀 게임을 네 단계로 만듭니다. 먼저 규칙과 데이터를 정합니다.

| 규칙 | 내용 |
|---|---|
| 판 | 가로 20칸, 세로 10칸. 가장자리는 벽 `#` |
| 이동 | 뱀은 매 틱 지금 방향으로 한 칸 간다. 처음 방향은 오른쪽 |
| 방향 | 방향키로 바꾼다. 지금 방향의 반대쪽으로는 바로 돌 수 없다 |
| 벽 | 머리가 벽에 닿으면 게임 오버 |
| 몸통 | 머리가 자기 몸통에 닿으면 게임 오버 |
| 먹이 | 판 안의 빈칸에 `*`가 하나 있다. 머리가 먹이 칸에 가면 한 칸 길어진다 |
| 점수 | 먹이 하나에 10점. 판 아래에 표시한다 |

```text
x →  0123456789...      19
y 0  ####################
↓ 1  #                  #
  2  #                  #
  3  #         *        #     먹이 (10, 3)
  4  #                  #
  5  #  ooO             #     머리 (5, 5), 몸통 (4, 5), (3, 5)
  6  #                  #
  7  #                  #
  8  #                  #
  9  ####################
     점수: 0
```

이 규칙을 담을 데이터는 다음과 같습니다.

| 데이터 | 선언 | 뜻 |
|---|---|---|
| 칸 하나의 위치 | `class Point { public int X; public int Y; }` | 좌표 한 쌍을 묶는다 |
| 뱀의 몸 | `List<Point> snake` | 머리가 `snake[0]`, 꼬리가 `snake[snake.Count - 1]` |
| 방향 | `int dx`, `int dy` | 한 틱에 머리가 `x`, `y`로 움직이는 칸 수 |
| 먹이 | `Point food` | 먹이의 위치 |
| 점수 | `int score` | 지금까지 얻은 점수 |
| 판 크기 | `const int Width = 20;`, `const int Height = 10;` | `Program` 안의 상수 |

뱀의 길이는 먹이를 먹을 때마다 늘어나므로 길이가 고정된 배열보다 Chapter 16의 `List<Point>`가 알맞습니다. 방향은 "오른쪽", "왼쪽" 같은 문자열 대신 `dx`, `dy` 두 수로 나타냅니다. 오른쪽은 `dx = 1, dy = 0`, 위쪽은 `dx = 0, dy = -1`입니다. 그러면 다음 머리 위치를 `x + dx`, `y + dy` 한 번의 덧셈으로 구할 수 있습니다. 방향이나 칸의 종류처럼 정해진 값에 이름을 붙이는 `enum`은 Chapter 29에서 다룹니다.

```csharp
using System;
using System.Collections.Generic;

class Point
{
    public int X;
    public int Y;

    public Point(int x, int y)
    {
        X = x;
        Y = y;
    }
}

class Program
{
    const int Width = 20;
    const int Height = 10;

    static void Main()
    {
        List<Point> snake = new List<Point>();
        snake.Add(new Point(5, 5));
        snake.Add(new Point(4, 5));
        snake.Add(new Point(3, 5));

        Point food = new Point(10, 3);
        int dx = 1;
        int dy = 0;

        Point head = snake[0];
        Point tail = snake[snake.Count - 1];

        Console.WriteLine($"판 크기: {Width} x {Height}");
        Console.WriteLine($"머리: ({head.X}, {head.Y})");
        Console.WriteLine($"꼬리: ({tail.X}, {tail.Y})");
        Console.WriteLine($"길이: {snake.Count}");
        Console.WriteLine($"방향: dx={dx}, dy={dy}");
        Console.WriteLine($"먹이: ({food.X}, {food.Y})");
    }
}
```

**실행 결과**

```text
판 크기: 20 x 10
머리: (5, 5)
꼬리: (3, 5)
길이: 3
방향: dx=1, dy=0
먹이: (10, 3)
```

- `snake.Add`로 머리부터 차례로 넣었으므로 `snake[0]`이 머리, 마지막 요소가 꼬리입니다.
- `Point`는 클래스이므로 `Point head = snake[0];`은 리스트 안의 그 객체를 함께 가리킵니다. Chapter 09의 참조와 같습니다.

**규칙과 화면 나누기**

실시간 게임은 키를 누르는 때가 매번 달라서 같은 결과를 두 번 보기 어렵습니다. 그래서 메서드를 두 종류로 나눕니다.

| 종류 | 하는 일 | 콘솔 사용 | 메서드 |
|---|---|---|---|
| 화면 담당 | 칸에 글자를 찍는다 | `SetCursorPosition`, `Write` | `Put`, `DrawWalls`, `DrawScore` |
| 규칙 담당 | 상태를 받아 계산하고 바꾼다 | 쓰지 않는다 | `Turn`, `HitsWall`, `IsOnSnake`, `CanMoveTo`, `MoveSnake`, `MakeFood` |

규칙 메서드는 키와 상태를 인자로 받을 뿐 콘솔에 직접 손대지 않습니다. 그러면 정해진 키 배열을 차례로 넘기는 **시험 프로그램**으로 규칙을 돌려 볼 수 있고, 결과가 매번 같으므로 맞는지 확인하기 쉽습니다. 24-9부터 24-12까지 각 단계마다 게임에 넣을 규칙을 시험 프로그램으로 먼저 확인합니다.

### 24-9 벽과 머리 움직이기

첫 단계는 벽을 그리고 머리 하나만 움직이는 것입니다. 몸통은 아직 없습니다.

- **`DrawWalls()`**: 판의 가장자리에 `#`을 찍습니다. 게임을 시작할 때 한 번만 부릅니다.
- **`Turn(key, ref dx, ref dy)`**: 누른 방향키에 맞게 `dx`, `dy`를 바꿉니다. 방향키가 아니면 아무것도 바꾸지 않습니다. 두 값을 바꿔야 하므로 Chapter 08의 `ref` 매개변수를 씁니다.
- **`HitsWall(x, y)`**: `(x, y)`가 벽 칸이면 `true`를 돌려줍니다. 벽은 `x`가 `0`이나 `Width - 1`, `y`가 `0`이나 `Height - 1`인 칸입니다.

| 누른 키 | `dx` | `dy` | 머리가 가는 쪽 |
|---|---|---|---|
| `ConsoleKey.RightArrow` | `1` | `0` | 오른쪽 |
| `ConsoleKey.LeftArrow` | `-1` | `0` | 왼쪽 |
| `ConsoleKey.UpArrow` | `0` | `-1` | 위 |
| `ConsoleKey.DownArrow` | `0` | `1` | 아래 |

게임 루프는 다음 머리 위치 `nextX`, `nextY`를 먼저 계산하고, 그 칸이 벽이면 루프를 끝냅니다. 벽이 아니면 이전 머리 칸을 공백으로 지우고 새 칸에 `O`를 찍습니다.

```csharp
using System;
using System.Threading;

class Program
{
    const int Width = 20;
    const int Height = 10;

    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void DrawWalls()
    {
        for (int x = 0; x < Width; x++)
        {
            Put(x, 0, '#');
            Put(x, Height - 1, '#');
        }
        for (int y = 0; y < Height; y++)
        {
            Put(0, y, '#');
            Put(Width - 1, y, '#');
        }
    }

    static void Turn(ConsoleKey key, ref int dx, ref int dy)
    {
        if (key == ConsoleKey.LeftArrow)
        {
            dx = -1;
            dy = 0;
        }
        else if (key == ConsoleKey.RightArrow)
        {
            dx = 1;
            dy = 0;
        }
        else if (key == ConsoleKey.UpArrow)
        {
            dx = 0;
            dy = -1;
        }
        else if (key == ConsoleKey.DownArrow)
        {
            dx = 0;
            dy = 1;
        }
    }

    static bool HitsWall(int x, int y)
    {
        return x <= 0 || x >= Width - 1 || y <= 0 || y >= Height - 1;
    }

    static void Main()
    {
        int x = 5;
        int y = 5;
        int dx = 1;
        int dy = 0;

        Console.CursorVisible = false;
        Console.Clear();
        DrawWalls();
        Put(x, y, 'O');

        while (true)
        {
            if (Console.KeyAvailable)
            {
                Turn(Console.ReadKey(true).Key, ref dx, ref dy);
            }

            int nextX = x + dx;
            int nextY = y + dy;
            if (HitsWall(nextX, nextY))
            {
                break;
            }

            Put(x, y, ' ');
            x = nextX;
            y = nextY;
            Put(x, y, 'O');

            Thread.Sleep(150);
        }

        Console.SetCursorPosition(0, Height);
        Console.WriteLine("게임 오버");
        Console.CursorVisible = true;
    }
}
```

**화면 예** (→ 방향으로 몇 틱 간 뒤)

```text
####################
#                  #
#                  #
#                  #
#                  #
#         O        #
#                  #
#                  #
#                  #
####################
```

- 키를 누르지 않으면 `O`가 오른쪽으로 계속 가다가 오른쪽 벽 바로 앞에서 멈추고 판 아래에 `게임 오버`가 나옵니다.
- 방향키를 누르면 다음 틱부터 그쪽으로 갑니다.
- 벽은 처음에 한 번만 그렸고, 매 틱 바뀌는 칸은 이전 머리 칸과 새 머리 칸 두 개뿐입니다.

**규칙 시험**

`Turn`과 `HitsWall`만 가져와 키 배열로 돌려 봅니다. 한 틱에 키 하나를 넘깁니다. 지금 방향과 같은 키를 넘기면 방향이 그대로이므로, 키를 누르지 않은 틱과 같습니다.

```csharp
using System;

class Program
{
    const int Width = 20;
    const int Height = 10;

    static void Turn(ConsoleKey key, ref int dx, ref int dy)
    {
        if (key == ConsoleKey.LeftArrow)
        {
            dx = -1;
            dy = 0;
        }
        else if (key == ConsoleKey.RightArrow)
        {
            dx = 1;
            dy = 0;
        }
        else if (key == ConsoleKey.UpArrow)
        {
            dx = 0;
            dy = -1;
        }
        else if (key == ConsoleKey.DownArrow)
        {
            dx = 0;
            dy = 1;
        }
    }

    static bool HitsWall(int x, int y)
    {
        return x <= 0 || x >= Width - 1 || y <= 0 || y >= Height - 1;
    }

    static void Main()
    {
        ConsoleKey[] keys =
        {
            ConsoleKey.RightArrow, ConsoleKey.RightArrow, ConsoleKey.UpArrow,
            ConsoleKey.UpArrow, ConsoleKey.UpArrow, ConsoleKey.UpArrow, ConsoleKey.UpArrow
        };
        int x = 5;
        int y = 5;
        int dx = 1;
        int dy = 0;

        for (int tick = 1; tick <= keys.Length; tick++)
        {
            Turn(keys[tick - 1], ref dx, ref dy);
            int nextX = x + dx;
            int nextY = y + dy;
            if (HitsWall(nextX, nextY))
            {
                Console.WriteLine($"틱 {tick}: {keys[tick - 1]} → ({nextX}, {nextY}) 칸은 벽, 게임 오버");
                break;
            }
            x = nextX;
            y = nextY;
            Console.WriteLine($"틱 {tick}: {keys[tick - 1]} → 머리 ({x}, {y})");
        }
    }
}
```

**실행 결과**

```text
틱 1: RightArrow → 머리 (6, 5)
틱 2: RightArrow → 머리 (7, 5)
틱 3: UpArrow → 머리 (7, 4)
틱 4: UpArrow → 머리 (7, 3)
틱 5: UpArrow → 머리 (7, 2)
틱 6: UpArrow → 머리 (7, 1)
틱 7: UpArrow → (7, 0) 칸은 벽, 게임 오버
```

- 틱 3에 `UpArrow`를 받자 `dx = 0, dy = -1`이 되어 `y`가 1씩 줄어듭니다. 화면에서는 위로 올라가는 것입니다.
- `y = 1`은 벽 바로 아래 칸이라 갈 수 있고, `y = 0`은 벽이므로 틱 7에 게임이 끝납니다. `HitsWall`이 경계를 정확히 나누고 있습니다.

### 24-10 몸통이 따라오게 하기

몸통이 있는 뱀이 한 칸 갈 때 모든 칸을 하나씩 옮길 필요는 없습니다. 머리 앞에 새 칸을 하나 붙이고 꼬리 칸을 하나 떼면, 가운데 칸들은 그대로 두어도 몸통 전체가 한 칸 따라온 모양이 됩니다.

```text
이동 전   [ (5,5) (4,5) (3,5) ]          머리 → 오른쪽

Insert    [ (6,5) (5,5) (4,5) (3,5) ]    맨 앞에 새 머리
RemoveAt  [ (6,5) (5,5) (4,5) ]          맨 뒤 꼬리를 뺀다
```

Chapter 16의 `List<T>` 메서드 두 개로 이것을 합니다.

| 쓰는 법 | 뜻 |
|---|---|
| `snake.Insert(0, newHead);` | 인덱스 `0`, 곧 맨 앞에 새 머리를 넣는다. 나머지 요소는 인덱스가 하나씩 밀린다 |
| `snake.RemoveAt(snake.Count - 1);` | 마지막 요소, 곧 꼬리를 뺀다 |

화면에서도 세 칸만 고치면 됩니다. 새 머리 칸에 `O`, 이전 머리 칸에 `o`, 빠진 꼬리 칸에 공백입니다. 다음 프로그램은 이 규칙을 `MoveSnake`로 만들고, 오른쪽, 아래, 아래로 세 틱 움직입니다.

```csharp
using System;
using System.Collections.Generic;

class Point
{
    public int X;
    public int Y;

    public Point(int x, int y)
    {
        X = x;
        Y = y;
    }
}

class Program
{
    static void MoveSnake(List<Point> snake, int dx, int dy)
    {
        Point head = snake[0];
        snake.Insert(0, new Point(head.X + dx, head.Y + dy));
        snake.RemoveAt(snake.Count - 1);
    }

    static void PrintSnake(string title, List<Point> snake)
    {
        Console.Write(title + ":");
        foreach (Point part in snake)
        {
            Console.Write($" ({part.X}, {part.Y})");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        List<Point> snake = new List<Point>();
        snake.Add(new Point(5, 5));
        snake.Add(new Point(4, 5));
        snake.Add(new Point(3, 5));
        PrintSnake("시작", snake);

        MoveSnake(snake, 1, 0);
        PrintSnake("틱 1", snake);
        MoveSnake(snake, 0, 1);
        PrintSnake("틱 2", snake);
        MoveSnake(snake, 0, 1);
        PrintSnake("틱 3", snake);
    }
}
```

**실행 결과**

```text
시작: (5, 5) (4, 5) (3, 5)
틱 1: (6, 5) (5, 5) (4, 5)
틱 2: (6, 6) (6, 5) (5, 5)
틱 3: (6, 7) (6, 6) (6, 5)
```

| 틱 | 새 머리 `O` | 이전 머리 `o` | 지운 꼬리 | 화면 모양 |
|---|---|---|---|---|
| 1 | `(6, 5)` | `(5, 5)` | `(3, 5)` | `ooO` 가로 |
| 2 | `(6, 6)` | `(6, 5)` | `(4, 5)` | 꺾인 `ㄱ` 모양 |
| 3 | `(6, 7)` | `(6, 6)` | `(5, 5)` | 세로 한 줄 |

- 길이는 계속 3입니다. 한 틱에 하나를 넣고 하나를 빼기 때문입니다.
- 틱 2에서 머리는 아래로 꺾었지만 몸통 `(5, 5)`는 아직 가로줄에 남아 있습니다. 몸통은 머리가 지나간 자리를 그대로 따라갑니다.

게임 루프의 갱신과 출력 부분은 다음처럼 바뀝니다. 머리 하나만 있을 때의 `x`, `y` 변수 대신 `snake`를 씁니다.

```csharp
            Point oldHead = snake[0];
            Point tail = snake[snake.Count - 1];
            int nextX = oldHead.X + dx;
            int nextY = oldHead.Y + dy;
            if (HitsWall(nextX, nextY))
            {
                break;
            }

            MoveSnake(snake, dx, dy);

            Put(oldHead.X, oldHead.Y, 'o');
            Put(nextX, nextY, 'O');
            Put(tail.X, tail.Y, ' ');
```

`tail`은 `MoveSnake`가 꼬리를 리스트에서 빼기 전에 받아 둡니다. 리스트에서 빠진 뒤에도 `tail` 변수가 그 `Point` 객체를 가리키고 있으므로, 지울 칸의 좌표를 읽을 수 있습니다.

### 24-11 먹이와 성장, 점수

먹이는 두 가지 규칙으로 다룹니다.

- **먹이 놓기**: 벽 안쪽 칸에서 난수로 좌표를 뽑되, 뱀의 몸 위면 다시 뽑습니다. `IsOnSnake(snake, x, y)`는 `(x, y)`가 뱀의 몸 가운데 한 칸이면 `true`를 돌려주고, `MakeFood`는 `IsOnSnake`가 `false`인 좌표가 나올 때까지 `while (true)`로 다시 뽑습니다.
- **먹고 자라기**: 새 머리가 먹이 칸이면 그 틱에는 꼬리를 빼지 않습니다. 하나를 넣고 하나도 빼지 않았으므로 길이가 1 늘어납니다. `MoveSnake`가 먹었는지를 `bool`로 돌려주게 바꿉니다.

벽 안쪽 칸은 `x`가 `1`부터 `Width - 2`까지, `y`가 `1`부터 `Height - 2`까지입니다. 그래서 `random.Next(1, Width - 1)`, `random.Next(1, Height - 1)`로 뽑습니다. 상한은 나오지 않는 경계이기 때문입니다.

다음 시험 프로그램은 먹이를 `(7, 5)`에 직접 놓고, 뱀을 오른쪽으로 세 틱 움직입니다. 새 먹이 위치가 늘 같도록 `Random`에 씨앗 `7`을 줍니다.

```csharp
using System;
using System.Collections.Generic;

class Point
{
    public int X;
    public int Y;

    public Point(int x, int y)
    {
        X = x;
        Y = y;
    }
}

class Program
{
    const int Width = 20;
    const int Height = 10;

    static bool IsOnSnake(List<Point> snake, int x, int y)
    {
        foreach (Point part in snake)
        {
            if (part.X == x && part.Y == y)
            {
                return true;
            }
        }
        return false;
    }

    static Point MakeFood(Random random, List<Point> snake)
    {
        while (true)
        {
            int x = random.Next(1, Width - 1);
            int y = random.Next(1, Height - 1);
            if (!IsOnSnake(snake, x, y))
            {
                return new Point(x, y);
            }
        }
    }

    static bool MoveSnake(List<Point> snake, int dx, int dy, Point food)
    {
        Point head = snake[0];
        Point newHead = new Point(head.X + dx, head.Y + dy);
        snake.Insert(0, newHead);

        if (newHead.X == food.X && newHead.Y == food.Y)
        {
            return true;
        }

        snake.RemoveAt(snake.Count - 1);
        return false;
    }

    static void Main()
    {
        List<Point> snake = new List<Point>();
        snake.Add(new Point(5, 5));
        snake.Add(new Point(4, 5));
        snake.Add(new Point(3, 5));

        Random random = new Random(7);
        Point food = new Point(7, 5);
        int score = 0;

        for (int tick = 1; tick <= 3; tick++)
        {
            bool ate = MoveSnake(snake, 1, 0, food);
            if (ate)
            {
                score = score + 10;
                food = MakeFood(random, snake);
            }

            Point head = snake[0];
            Console.WriteLine($"틱 {tick}: 머리 ({head.X}, {head.Y}) 길이 {snake.Count} 점수 {score} 먹이 ({food.X}, {food.Y})");
        }
    }
}
```

**실행 결과**

```text
틱 1: 머리 (6, 5) 길이 3 점수 0 먹이 (7, 5)
틱 2: 머리 (7, 5) 길이 4 점수 10 먹이 (7, 7)
틱 3: 머리 (8, 5) 길이 4 점수 10 먹이 (7, 7)
```

- 틱 2에 머리가 먹이 칸 `(7, 5)`에 들어가자 길이가 4로 늘고 점수가 10 올랐습니다. 그 틱에는 `RemoveAt`이 실행되지 않았습니다.
- 먹은 즉시 `MakeFood`가 새 먹이 `(7, 7)`을 뽑았습니다. 이 칸은 뱀의 몸 위가 아닙니다.
- 틱 3은 먹이가 없는 칸이므로 다시 하나 넣고 하나 빼서 길이 4가 유지됩니다.

게임 루프의 갱신과 출력 부분은 다음처럼 바뀝니다. 먹은 틱에는 꼬리를 지우지 않고, 새 먹이와 점수를 그립니다. 점수는 판 바로 아래 `(0, Height)` 칸에 `점수: 10`처럼 쓰는 `DrawScore(score)` 메서드로 그립니다.

```csharp
            bool ate = MoveSnake(snake, dx, dy, food);
            if (ate)
            {
                score = score + 10;
                food = MakeFood(random, snake);
            }

            Put(oldHead.X, oldHead.Y, 'o');
            Put(nextX, nextY, 'O');
            if (ate)
            {
                Put(food.X, food.Y, '*');
                DrawScore(score);
            }
            else
            {
                Put(tail.X, tail.Y, ' ');
            }
```

### 24-12 충돌과 게임 오버

남은 규칙은 두 가지입니다.

**몸통 충돌**: 새 머리 칸이 벽이거나 뱀의 몸 위면 게임 오버입니다. 두 검사를 `CanMoveTo` 하나로 묶습니다.

```text
CanMoveTo(snake, x, y) = 벽이 아니다(!HitsWall) 그리고 몸 위가 아니다(!IsOnSnake)
```

이 규칙에서는 지금 꼬리가 있는 칸으로 들어가는 것도 충돌로 칩니다. 그 틱에 꼬리가 비켜 주기는 하지만, 규칙을 단순하게 두기 위해서입니다.

**반대 방향 금지**: 오른쪽으로 가던 뱀이 왼쪽 키를 받아 바로 왼쪽으로 돌면, 새 머리 칸이 바로 뒤의 몸통 칸이 되어 곧바로 게임 오버입니다. 그래서 지금 방향의 반대 키는 무시합니다. `Turn`의 각 조건에 "지금 반대쪽으로 가고 있지 않다"를 `&&`로 더합니다.

| 누른 키 | 받아들이는 조건 | 무시되는 경우 |
|---|---|---|
| ← | `dx != 1` | 오른쪽으로 가는 중 |
| → | `dx != -1` | 왼쪽으로 가는 중 |
| ↑ | `dy != 1` | 아래로 가는 중 |
| ↓ | `dy != -1` | 위로 가는 중 |

다음 시험 프로그램은 길이 5인 뱀을 오른쪽으로 보내면서 ←, ↓, ←, ↑를 차례로 넘깁니다.

```csharp
using System;
using System.Collections.Generic;

class Point
{
    public int X;
    public int Y;

    public Point(int x, int y)
    {
        X = x;
        Y = y;
    }
}

class Program
{
    const int Width = 20;
    const int Height = 10;

    static void Turn(ConsoleKey key, ref int dx, ref int dy)
    {
        if (key == ConsoleKey.LeftArrow && dx != 1)
        {
            dx = -1;
            dy = 0;
        }
        else if (key == ConsoleKey.RightArrow && dx != -1)
        {
            dx = 1;
            dy = 0;
        }
        else if (key == ConsoleKey.UpArrow && dy != 1)
        {
            dx = 0;
            dy = -1;
        }
        else if (key == ConsoleKey.DownArrow && dy != -1)
        {
            dx = 0;
            dy = 1;
        }
    }

    static bool HitsWall(int x, int y)
    {
        return x <= 0 || x >= Width - 1 || y <= 0 || y >= Height - 1;
    }

    static bool IsOnSnake(List<Point> snake, int x, int y)
    {
        foreach (Point part in snake)
        {
            if (part.X == x && part.Y == y)
            {
                return true;
            }
        }
        return false;
    }

    static bool CanMoveTo(List<Point> snake, int x, int y)
    {
        return !HitsWall(x, y) && !IsOnSnake(snake, x, y);
    }

    static void Main()
    {
        List<Point> snake = new List<Point>();
        for (int x = 7; x >= 3; x--)
        {
            snake.Add(new Point(x, 5));
        }

        ConsoleKey[] keys = { ConsoleKey.LeftArrow, ConsoleKey.DownArrow, ConsoleKey.LeftArrow, ConsoleKey.UpArrow };
        int dx = 1;
        int dy = 0;

        for (int tick = 1; tick <= keys.Length; tick++)
        {
            Turn(keys[tick - 1], ref dx, ref dy);
            Point head = snake[0];
            int nextX = head.X + dx;
            int nextY = head.Y + dy;

            if (!CanMoveTo(snake, nextX, nextY))
            {
                Console.WriteLine($"틱 {tick}: {keys[tick - 1]} → ({nextX}, {nextY}) 칸에 몸통이 있어 게임 오버");
                break;
            }

            snake.Insert(0, new Point(nextX, nextY));
            snake.RemoveAt(snake.Count - 1);
            Console.WriteLine($"틱 {tick}: {keys[tick - 1]} → 머리 ({nextX}, {nextY})");
        }
    }
}
```

**실행 결과**

```text
틱 1: LeftArrow → 머리 (8, 5)
틱 2: DownArrow → 머리 (8, 6)
틱 3: LeftArrow → 머리 (7, 6)
틱 4: UpArrow → (7, 5) 칸에 몸통이 있어 게임 오버
```

- 틱 1의 ←는 오른쪽으로 가는 중이라 무시되었고, 머리는 그대로 오른쪽 `(8, 5)`로 갔습니다.
- 틱 3의 ←는 아래로 가는 중이라 받아들여졌습니다. 반대 방향만 막고 옆으로 꺾는 것은 허용합니다.
- 틱 4에 ↑로 꺾자 새 머리 칸 `(7, 5)`가 몸통이었으므로 `CanMoveTo`가 `false`를 돌려주었습니다.

게임 오버가 되면 루프를 `break`로 빠져나와 판 아래에 `게임 오버`를 쓰고, 숨겼던 커서를 `Console.CursorVisible = true;`로 되돌립니다. 커서를 되돌리지 않으면 프로그램이 끝난 뒤에도 콘솔 창에 커서가 보이지 않습니다.

### 24-13 뱀 게임 전체 코드

네 단계의 규칙을 모두 합친 전체 프로그램입니다. 메서드는 화면 담당과 규칙 담당으로 나누어 두었고, `Main`의 게임 루프에는 네 단계를 주석으로 표시했습니다.

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

class Point
{
    public int X;
    public int Y;

    public Point(int x, int y)
    {
        X = x;
        Y = y;
    }
}

class Program
{
    const int Width = 20;
    const int Height = 10;

    // ===== 화면 =====

    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void DrawWalls()
    {
        for (int x = 0; x < Width; x++)
        {
            Put(x, 0, '#');
            Put(x, Height - 1, '#');
        }
        for (int y = 0; y < Height; y++)
        {
            Put(0, y, '#');
            Put(Width - 1, y, '#');
        }
    }

    static void DrawScore(int score)
    {
        Console.SetCursorPosition(0, Height);
        Console.Write($"점수: {score}");
    }

    // ===== 규칙 =====

    static void Turn(ConsoleKey key, ref int dx, ref int dy)
    {
        if (key == ConsoleKey.LeftArrow && dx != 1)
        {
            dx = -1;
            dy = 0;
        }
        else if (key == ConsoleKey.RightArrow && dx != -1)
        {
            dx = 1;
            dy = 0;
        }
        else if (key == ConsoleKey.UpArrow && dy != 1)
        {
            dx = 0;
            dy = -1;
        }
        else if (key == ConsoleKey.DownArrow && dy != -1)
        {
            dx = 0;
            dy = 1;
        }
    }

    static bool HitsWall(int x, int y)
    {
        return x <= 0 || x >= Width - 1 || y <= 0 || y >= Height - 1;
    }

    static bool IsOnSnake(List<Point> snake, int x, int y)
    {
        foreach (Point part in snake)
        {
            if (part.X == x && part.Y == y)
            {
                return true;
            }
        }
        return false;
    }

    static bool CanMoveTo(List<Point> snake, int x, int y)
    {
        return !HitsWall(x, y) && !IsOnSnake(snake, x, y);
    }

    static bool MoveSnake(List<Point> snake, int dx, int dy, Point food)
    {
        Point head = snake[0];
        Point newHead = new Point(head.X + dx, head.Y + dy);
        snake.Insert(0, newHead);

        if (newHead.X == food.X && newHead.Y == food.Y)
        {
            return true;
        }

        snake.RemoveAt(snake.Count - 1);
        return false;
    }

    static Point MakeFood(Random random, List<Point> snake)
    {
        while (true)
        {
            int x = random.Next(1, Width - 1);
            int y = random.Next(1, Height - 1);
            if (!IsOnSnake(snake, x, y))
            {
                return new Point(x, y);
            }
        }
    }

    // ===== 게임 루프 =====

    static void Main()
    {
        List<Point> snake = new List<Point>();
        snake.Add(new Point(5, 5));
        snake.Add(new Point(4, 5));
        snake.Add(new Point(3, 5));

        Random random = new Random();
        Point food = MakeFood(random, snake);
        int dx = 1;
        int dy = 0;
        int score = 0;

        Console.CursorVisible = false;
        Console.Clear();
        DrawWalls();
        Put(snake[0].X, snake[0].Y, 'O');
        for (int i = 1; i < snake.Count; i++)
        {
            Put(snake[i].X, snake[i].Y, 'o');
        }
        Put(food.X, food.Y, '*');
        DrawScore(score);

        while (true)
        {
            // 1. 입력
            if (Console.KeyAvailable)
            {
                Turn(Console.ReadKey(true).Key, ref dx, ref dy);
            }

            // 2. 갱신
            Point oldHead = snake[0];
            Point tail = snake[snake.Count - 1];
            int nextX = oldHead.X + dx;
            int nextY = oldHead.Y + dy;
            if (!CanMoveTo(snake, nextX, nextY))
            {
                break;
            }

            bool ate = MoveSnake(snake, dx, dy, food);
            if (ate)
            {
                score = score + 10;
                food = MakeFood(random, snake);
            }

            // 3. 출력
            Put(oldHead.X, oldHead.Y, 'o');
            Put(nextX, nextY, 'O');
            if (ate)
            {
                Put(food.X, food.Y, '*');
                DrawScore(score);
            }
            else
            {
                Put(tail.X, tail.Y, ' ');
            }

            // 4. 대기
            Thread.Sleep(150);
        }

        Console.SetCursorPosition(0, Height + 1);
        Console.WriteLine("게임 오버");
        Console.CursorVisible = true;
    }
}
```

**화면 예** (먹이를 세 개 먹은 뒤)

```text
####################
#                  #
#           *      #
#                  #
#    ooooO         #
#    o             #
#                  #
#                  #
#                  #
####################
점수: 30
```

**화면 예** (벽에 부딪힌 뒤)

```text
####################
#                  #
#           *      #
#                  #
#            oooooO#
#                  #
#                  #
#                  #
#                  #
####################
점수: 30
게임 오버
```

- 시작할 때 `Console.Clear()`로 화면을 비우고 벽, 뱀, 먹이, 점수를 한 번 그립니다. 그 뒤 매 틱 고쳐 그리는 곳은 새 머리와 이전 머리, 그리고 꼬리 칸이나 새 먹이와 점수 줄뿐입니다.
- 키를 누르지 않은 틱에는 `Turn`이 불리지 않으므로 `dx`, `dy`가 그대로이고, 뱀은 하던 방향으로 계속 갑니다.
- 게임 오버 판정은 `MoveSnake`보다 먼저 합니다. 움직인 뒤에 검사하면 이미 벽 칸에 머리를 그린 다음이 됩니다.
- 속도를 바꾸려면 `Thread.Sleep(150)`의 값을, 판 크기를 바꾸려면 `Width`, `Height`를 고칩니다. 판을 키우면 콘솔 창도 그만큼 커야 합니다.

| 단계 | 뱀 게임에서 하는 일 | 쓰는 메서드 |
|---|---|---|
| 준비 | 화면을 지우고 벽, 뱀, 먹이, 점수를 그린다 | `Clear`, `DrawWalls`, `Put`, `MakeFood`, `DrawScore` |
| ① 입력 | 키가 있으면 방향을 바꾼다 | `KeyAvailable`, `ReadKey`, `Turn` |
| ② 갱신 | 막혔으면 끝, 아니면 이동하고 먹었으면 점수와 새 먹이 | `CanMoveTo`, `MoveSnake`, `MakeFood` |
| ③ 출력 | 바뀐 칸만 그린다 | `Put`, `DrawScore` |
| ④ 대기 | 0.15초 쉰다 | `Thread.Sleep` |

### 24-14 테트리스 보드

테트리스는 위에서 떨어진 블록이 바닥에 쌓이고, 가로 한 줄이 꽉 차면 그 줄이 사라지는 게임입니다. 뱀 게임은 움직이는 칸들의 목록을 리스트로 다루었지만, 테트리스는 판의 모든 칸이 "비었다" 아니면 "블록이 있다" 둘 중 하나입니다. 그래서 Chapter 07의 2차원 배열 하나로 판 전체를 나타냅니다.

```text
int[,] board = new int[Rows, Cols];     Rows행 Cols열, 모든 칸이 0으로 시작

board[r, c] == 0   r행 c열이 빈칸
board[r, c] == 1   r행 c열에 블록이 쌓여 있음
```

행 번호 `r`은 위에서부터 `0`, `1`, `2`, …이고 맨 아래 행이 `Rows - 1`입니다. 화면의 `y`처럼 아래로 갈수록 커집니다.

보드를 글자로 보여 주는 `PrintBoard`를 만듭니다. 칸마다 블록이면 `#`, 빈칸이면 `.`을 쓰고, 양옆에 벽 `|`, 아래에 바닥 `+--------+`를 붙입니다. `Console.Write`와 `Console.WriteLine`만 쓰므로 그대로 실행해 결과를 볼 수 있습니다.

```csharp
using System;

class Program
{
    const int Rows = 6;
    const int Cols = 8;

    static void PrintBoard(int[,] board)
    {
        for (int r = 0; r < board.GetLength(0); r++)
        {
            Console.Write('|');
            for (int c = 0; c < board.GetLength(1); c++)
            {
                Console.Write(board[r, c] == 1 ? '#' : '.');
            }
            Console.WriteLine('|');
        }

        Console.Write('+');
        for (int c = 0; c < board.GetLength(1); c++)
        {
            Console.Write('-');
        }
        Console.WriteLine('+');
    }

    static void Main()
    {
        int[,] board = new int[Rows, Cols];

        for (int c = 0; c < Cols; c++)
        {
            board[Rows - 1, c] = 1;
        }
        board[Rows - 2, 0] = 1;
        board[Rows - 2, 1] = 1;
        board[Rows - 2, 5] = 1;

        PrintBoard(board);
        Console.WriteLine($"행 {board.GetLength(0)}개, 열 {board.GetLength(1)}개");
    }
}
```

**실행 결과**

```text
|........|
|........|
|........|
|........|
|##...#..|
|########|
+--------+
행 6개, 열 8개
```

- 맨 아래 5번 행은 8칸이 모두 `1`이라 `########`로 꽉 찼습니다. 4번 행에는 `0`, `1`, `5`열에만 블록이 있습니다.
- `board.GetLength(0)`은 행의 개수, `board.GetLength(1)`은 열의 개수입니다. `PrintBoard`는 상수 대신 이 값을 쓰므로 크기가 다른 보드도 출력할 수 있습니다.
- `board[r, c] == 1 ? '#' : '.'`는 Chapter 05의 조건 연산자입니다.

게임 화면에서는 같은 그림을 창의 맨 위에 그리면 됩니다. 커서를 `(0, 0)`으로 옮긴 뒤 `PrintBoard`를 부르면 이전 그림 위에 새 그림이 그대로 덮어씌워집니다. 이때 배열과 화면의 좌표 순서가 다르다는 것에 주의합니다.

| | 배열 | 화면 |
|---|---|---|
| 쓰는 법 | `board[row, col]` | `Put(x, y, c)` |
| 순서 | 행이 먼저, 열이 나중 | 열이 먼저, 행이 나중 |
| 같은 칸 | `board[row, col]` | `Put(col + 1, row, c)` |

화면의 `x`가 `col + 1`인 것은 왼쪽 벽 `|`가 `x = 0` 칸을 차지하기 때문입니다.

### 24-15 꽉 찬 줄 지우기

블록이 쌓여 어떤 행의 모든 칸이 `1`이 되면 그 행을 지우고, 그 위의 행들을 한 칸씩 내립니다. 한 번에 여러 줄이 찰 수도 있으므로 지운 줄의 수를 돌려주는 `ClearFullLines(int[,] board)`를 만듭니다.

1. 맨 아래 행부터 위로 올라가며 한 행씩 검사합니다.
2. 그 행에 `0`이 하나라도 있으면 꽉 차지 않은 것입니다. 다음 행으로 갑니다.
3. 꽉 찼으면 그 행부터 1번 행까지, 각 행에 바로 위 행을 복사합니다. 위의 모든 행이 한 칸씩 내려옵니다.
4. 맨 위 0번 행은 복사해 올 행이 없으므로 모두 `0`으로 비웁니다.
5. 같은 행 번호를 한 번 더 검사합니다. 위에서 내려온 행도 꽉 차 있을 수 있기 때문입니다.

```text
       지우기 전          지운 뒤
0행    |.....|            |.....|   ← 새로 비운 줄
1행    |...#.|            |.....|   ← 0행이 내려옴
2행    |#..#.|            |...#.|   ← 1행이 내려옴
3행    |#####|  꽉 참     |#..#.|   ← 2행이 내려옴
```

5번은 반복문에서 `r++`로 합니다. `for`의 `r--`가 바로 이어 실행되므로 `r`이 제자리로 돌아와 같은 행을 다시 봅니다. 3행과 2행이 함께 꽉 차 있었다면, 3행을 지운 뒤 꽉 찬 2행이 3행으로 내려옵니다. 이때 3행을 다시 보지 않고 2행으로 넘어가면 내려온 줄을 놓칩니다.

```csharp
using System;

class Program
{
    static void PrintBoard(int[,] board)
    {
        for (int r = 0; r < board.GetLength(0); r++)
        {
            Console.Write('|');
            for (int c = 0; c < board.GetLength(1); c++)
            {
                Console.Write(board[r, c] == 1 ? '#' : '.');
            }
            Console.WriteLine('|');
        }

        Console.Write('+');
        for (int c = 0; c < board.GetLength(1); c++)
        {
            Console.Write('-');
        }
        Console.WriteLine('+');
    }

    static int ClearFullLines(int[,] board)
    {
        int rows = board.GetLength(0);
        int cols = board.GetLength(1);
        int cleared = 0;

        for (int r = rows - 1; r >= 0; r--)
        {
            bool full = true;
            for (int c = 0; c < cols; c++)
            {
                if (board[r, c] == 0)
                {
                    full = false;
                    break;
                }
            }

            if (full)
            {
                cleared++;
                for (int move = r; move > 0; move--)
                {
                    for (int c = 0; c < cols; c++)
                    {
                        board[move, c] = board[move - 1, c];
                    }
                }
                for (int c = 0; c < cols; c++)
                {
                    board[0, c] = 0;
                }
                r++;
            }
        }

        return cleared;
    }

    static void Main()
    {
        int[,] board = new int[4, 5];
        for (int c = 0; c < 5; c++)
        {
            board[3, c] = 1;
        }
        board[2, 0] = 1;
        board[2, 3] = 1;
        board[1, 3] = 1;

        Console.WriteLine("지우기 전");
        PrintBoard(board);

        int n = ClearFullLines(board);

        Console.WriteLine($"cleared={n}");
        Console.WriteLine("지운 뒤");
        PrintBoard(board);
    }
}
```

**실행 결과**

```text
지우기 전
|.....|
|...#.|
|#..#.|
|#####|
+-----+
cleared=1
지운 뒤
|.....|
|.....|
|...#.|
|#..#.|
+-----+
```

- 꽉 찬 3행이 사라지고 `cleared=1`이 나왔습니다.
- 위에 있던 블록 세 개가 모두 한 칸씩 내려왔습니다. 1행의 `#`은 2행으로, 2행의 `#` 두 개는 3행으로 갔습니다.
- 맨 위 0행은 새로 비운 줄입니다.
- 꽉 찬 행을 찾는 안쪽 `for`는 `0`을 만나면 `break`로 바로 멈춥니다. 한 칸만 비어도 꽉 찬 줄이 아니므로 나머지를 볼 필요가 없습니다.

### 24-16 떨어지는 블록

이제 블록을 떨어뜨려 작은 테트리스, "미니 테트리스"를 완성합니다. 진짜 테트리스의 블록은 네 칸짜리이지만, 여기서는 한 칸짜리 블록 `@`를 씁니다. 규칙은 다음과 같습니다.

| 규칙 | 내용 |
|---|---|
| 등장 | 새 블록은 맨 위 0행의 난수로 고른 열에 나타난다 |
| 낙하 | 매 틱 한 칸 내려간다 |
| 고정 | 바로 아래가 바닥이거나 블록이면 내려가지 않고 그 자리에 쌓인다. 보드의 그 칸이 `1`이 된다 |
| 줄 지우기 | 고정된 뒤 `ClearFullLines`로 꽉 찬 줄을 지운다. 한 줄에 100점 |
| 좌우 이동 | ←, → 키로 옮긴다. 옮길 칸이 벽이거나 블록이면 움직이지 않는다 |
| 게임 오버 | 새 블록이 나올 칸에 이미 블록이 있으면 끝난다 |

규칙 메서드는 세 개입니다.

- **`IsFree(board, row, col)`**: 그 칸이 보드 안이고 비어 있으면 `true`입니다. 보드 밖도 "막힌 칸"으로 보므로 벽과 바닥 검사를 따로 하지 않아도 됩니다.
- **`MoveSide(key, board, row, ref col)`**: ←, → 키에 따라 옆 칸이 비었을 때만 `col`을 바꿉니다.
- **`FallOrLock(board, ref row, col)`**: 아래 칸이 비었으면 `row`를 1 늘리고 `false`, 막혔으면 보드에 블록을 고정하고 `true`를 돌려줍니다.

블록이 고정되면 줄이 지워지면서 여러 행이 바뀔 수 있으므로 보드 전체를 다시 그립니다. 고정되지 않은 틱에는 이전 블록 칸에 `.`을, 새 칸에 `@`를 찍습니다.

```csharp
using System;
using System.Threading;

class Program
{
    const int Rows = 12;
    const int Cols = 8;

    // ===== 화면 =====

    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void PrintBoard(int[,] board)
    {
        for (int r = 0; r < board.GetLength(0); r++)
        {
            Console.Write('|');
            for (int c = 0; c < board.GetLength(1); c++)
            {
                Console.Write(board[r, c] == 1 ? '#' : '.');
            }
            Console.WriteLine('|');
        }

        Console.Write('+');
        for (int c = 0; c < board.GetLength(1); c++)
        {
            Console.Write('-');
        }
        Console.WriteLine('+');
    }

    static void DrawBoard(int[,] board, int score)
    {
        Console.SetCursorPosition(0, 0);
        PrintBoard(board);
        Console.Write($"점수: {score}");
    }

    // ===== 규칙 =====

    static bool IsFree(int[,] board, int row, int col)
    {
        if (row < 0 || row >= board.GetLength(0) || col < 0 || col >= board.GetLength(1))
        {
            return false;
        }
        return board[row, col] == 0;
    }

    static void MoveSide(ConsoleKey key, int[,] board, int row, ref int col)
    {
        if (key == ConsoleKey.LeftArrow && IsFree(board, row, col - 1))
        {
            col--;
        }
        else if (key == ConsoleKey.RightArrow && IsFree(board, row, col + 1))
        {
            col++;
        }
    }

    static bool FallOrLock(int[,] board, ref int row, int col)
    {
        if (IsFree(board, row + 1, col))
        {
            row++;
            return false;
        }

        board[row, col] = 1;
        return true;
    }

    static int ClearFullLines(int[,] board)
    {
        int rows = board.GetLength(0);
        int cols = board.GetLength(1);
        int cleared = 0;

        for (int r = rows - 1; r >= 0; r--)
        {
            bool full = true;
            for (int c = 0; c < cols; c++)
            {
                if (board[r, c] == 0)
                {
                    full = false;
                    break;
                }
            }

            if (full)
            {
                cleared++;
                for (int move = r; move > 0; move--)
                {
                    for (int c = 0; c < cols; c++)
                    {
                        board[move, c] = board[move - 1, c];
                    }
                }
                for (int c = 0; c < cols; c++)
                {
                    board[0, c] = 0;
                }
                r++;
            }
        }

        return cleared;
    }

    // ===== 게임 루프 =====

    static void Main()
    {
        int[,] board = new int[Rows, Cols];
        Random random = new Random();
        int row = 0;
        int col = random.Next(Cols);
        int score = 0;

        Console.CursorVisible = false;
        Console.Clear();
        DrawBoard(board, score);
        Put(col + 1, row, '@');

        while (true)
        {
            // 1. 입력
            int oldRow = row;
            int oldCol = col;
            if (Console.KeyAvailable)
            {
                MoveSide(Console.ReadKey(true).Key, board, row, ref col);
            }

            // 2. 갱신
            bool locked = FallOrLock(board, ref row, col);
            bool over = false;
            if (locked)
            {
                score = score + ClearFullLines(board) * 100;
                row = 0;
                col = random.Next(Cols);
                over = !IsFree(board, row, col);
            }

            // 3. 출력
            if (locked)
            {
                DrawBoard(board, score);
            }
            else
            {
                Put(oldCol + 1, oldRow, '.');
            }
            if (over)
            {
                break;
            }
            Put(col + 1, row, '@');

            // 4. 대기
            Thread.Sleep(300);
        }
        Console.SetCursorPosition(0, Rows + 2);
        Console.WriteLine("게임 오버");
        Console.CursorVisible = true;
    }
}
```

**화면 예** (몇 블록이 쌓인 뒤)

```text
|........|
|.....@..|
|........|
|........|
|........|
|........|
|........|
|........|
|........|
|........|
|.#...#..|
|##.####.|
+--------+
점수: 100
```

- 맨 위 화면은 `DrawBoard`가 그린 보드이고, 그 위에 떨어지는 블록 `@` 하나만 따로 찍힙니다. `@`는 보드 배열에 들어 있지 않고 `row`, `col` 변수로만 있다가, 고정될 때 비로소 `board[row, col] = 1`이 됩니다.
- 맨 아래 줄이 꽉 차면 그 줄이 사라지고 점수가 100 오릅니다.
- 블록은 0.3초마다 한 칸씩 내려옵니다. 키를 누른 틱에는 옆으로 한 칸 옮긴 뒤 내려갑니다.

**규칙 시험**

`IsFree`, `MoveSide`, `FallOrLock`을 가져와, 블록 하나가 정해진 열에서 나와 정해진 키를 받으며 떨어지게 하는 `PlayBlock`으로 돌려 봅니다. 키 배열이 틱 수보다 짧으면 남은 틱에는 키를 누르지 않은 것으로 봅니다. 4행 4열 보드에 블록 네 개를 떨어뜨립니다.

```csharp
using System;

class Program
{
    static void PrintBoard(int[,] board)
    {
        for (int r = 0; r < board.GetLength(0); r++)
        {
            Console.Write('|');
            for (int c = 0; c < board.GetLength(1); c++)
            {
                Console.Write(board[r, c] == 1 ? '#' : '.');
            }
            Console.WriteLine('|');
        }

        Console.Write('+');
        for (int c = 0; c < board.GetLength(1); c++)
        {
            Console.Write('-');
        }
        Console.WriteLine('+');
    }

    static bool IsFree(int[,] board, int row, int col)
    {
        if (row < 0 || row >= board.GetLength(0) || col < 0 || col >= board.GetLength(1))
        {
            return false;
        }
        return board[row, col] == 0;
    }

    static void MoveSide(ConsoleKey key, int[,] board, int row, ref int col)
    {
        if (key == ConsoleKey.LeftArrow && IsFree(board, row, col - 1))
        {
            col--;
        }
        else if (key == ConsoleKey.RightArrow && IsFree(board, row, col + 1))
        {
            col++;
        }
    }

    static bool FallOrLock(int[,] board, ref int row, int col)
    {
        if (IsFree(board, row + 1, col))
        {
            row++;
            return false;
        }

        board[row, col] = 1;
        return true;
    }

    static void PlayBlock(int[,] board, int col, ConsoleKey[] keys)
    {
        int row = 0;
        int tick = 0;
        while (true)
        {
            if (tick < keys.Length)
            {
                MoveSide(keys[tick], board, row, ref col);
            }
            tick++;

            if (FallOrLock(board, ref row, col))
            {
                Console.WriteLine($"블록이 {tick}틱 만에 ({row}, {col})에 멈춤");
                return;
            }
        }
    }

    static void Main()
    {
        int[,] board = new int[4, 4];
        ConsoleKey[] none = { };

        PlayBlock(board, 1, none);
        PlayBlock(board, 2, none);
        PlayBlock(board, 2, new ConsoleKey[] { ConsoleKey.RightArrow, ConsoleKey.RightArrow, ConsoleKey.RightArrow });
        PlayBlock(board, 1, new ConsoleKey[] { ConsoleKey.LeftArrow });
        PrintBoard(board);
    }
}
```

**실행 결과**

```text
블록이 4틱 만에 (3, 1)에 멈춤
블록이 4틱 만에 (3, 2)에 멈춤
블록이 4틱 만에 (3, 3)에 멈춤
블록이 4틱 만에 (3, 0)에 멈춤
|....|
|....|
|....|
|####|
+----+
```

- 첫 블록은 1열에서 나와 0, 1, 2, 3행을 지나 바닥에 닿았습니다. 3번 내려가고 4번째 틱에 고정되었습니다.
- 셋째 블록은 2열에서 → 키를 세 번 받았습니다. 첫 번째에 3열로 갔고, 나머지 두 번은 오른쪽이 보드 밖이라 `IsFree`가 `false`여서 무시되었습니다.
- 넷째 블록은 ← 한 번으로 0열에 가서 바닥 줄을 채웠습니다. 게임에서는 이 순간 `ClearFullLines`가 이 줄을 지우고 100점을 줍니다.

### 24-17 두 게임의 같은 뼈대

두 게임은 겉모습이 다르지만 게임 루프의 뼈대는 같습니다. 달라지는 것은 각 단계에서 부르는 규칙뿐입니다.

| 단계 | 뱀 게임 | 미니 테트리스 |
|---|---|---|
| 상태 | `List<Point> snake`, `dx`, `dy`, `food`, `score` | `int[,] board`, `row`, `col`, `score` |
| ① 입력 | 방향키로 `Turn` | ←, →로 `MoveSide` |
| ② 갱신 | `CanMoveTo` 검사 후 `MoveSnake`, 먹으면 `MakeFood` | `FallOrLock`, 고정되면 `ClearFullLines`와 새 블록 |
| ③ 출력 | 새 머리, 이전 머리, 꼬리, 먹이 칸만 `Put` | 블록 칸만 `Put`, 고정되면 `DrawBoard` |
| ④ 대기 | `Thread.Sleep(150)` | `Thread.Sleep(300)` |
| 끝나는 조건 | 벽이나 몸통에 닿음 | 새 블록 자리가 막힘 |

미니 테트리스를 진짜 테트리스에 가깝게 만들려면 블록이 여러 칸이 되어야 합니다. 그때 바뀌는 것은 규칙 메서드입니다.

- 블록 하나가 차지하는 칸이 넷이 되므로, `IsFree` 대신 네 칸이 모두 비었는지 보는 검사가 필요합니다.
- 고정할 때 네 칸 모두 보드에 `1`로 적습니다.
- 회전은 블록이 차지하는 칸의 모양을 바꾸는 것이므로, 회전한 모양의 네 칸이 모두 비었을 때만 허용합니다.

게임 루프 자체는 그대로 둔 채 규칙 메서드만 바꾸면 됩니다. 연습문제 9번과 10번에서 가로 네 칸 막대 블록과 그 회전을 만듭니다.

## 연습문제

입력을 받는 정답의 `Console.ReadLine()` 줄에 나오는 초록 물결선 경고(CS8604, CS8602)는 그대로 둡니다. 실시간으로 움직이는 부분은 24-9의 규칙 시험처럼 규칙 메서드를 만들고 정해진 키나 값으로 확인합니다.

### 쉬움

#### 1. 색으로 보여 주는 HP

HP를 정수로 입력받아 `HP 25/100 위험`처럼 출력하세요. HP가 30 이하이면 빨간 글자와 `위험`, 60 이하이면 노란 글자와 `주의`, 그보다 크면 초록 글자와 `양호`를 씁니다. 그다음 색을 원래대로 되돌리고 `상태 확인 끝`을 출력합니다.

**입력 예**

```text
25
```

**출력 예**

```text
HP 25/100 위험
상태 확인 끝
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int hp = int.Parse(Console.ReadLine());

        if (hp <= 30)
        {
            Console.ForegroundColor = ConsoleColor.Red;
            Console.WriteLine($"HP {hp}/100 위험");
        }
        else if (hp <= 60)
        {
            Console.ForegroundColor = ConsoleColor.Yellow;
            Console.WriteLine($"HP {hp}/100 주의");
        }
        else
        {
            Console.ForegroundColor = ConsoleColor.Green;
            Console.WriteLine($"HP {hp}/100 양호");
        }

        Console.ResetColor();
        Console.WriteLine("상태 확인 끝");
    }
}
```

- 조건에 따라 `ForegroundColor`만 바꾸고 같은 모양의 줄을 출력합니다. 콘솔 창에서는 첫 줄이 빨갛게 보입니다.
- `ResetColor()`를 부른 뒤의 `상태 확인 끝`은 원래 색입니다.

</details>

#### 2. 상자 테두리

`Put`을 써서 왼쪽 위가 `(2, 1)`이고 가로 12칸, 세로 5칸인 상자 테두리를 그리고, 상자 가운데 `(7, 3)`에 `@`를 찍으세요. 모서리는 `+`, 위아래 변은 `-`, 양옆 변은 `|`입니다. 커서를 상자 아래로 내린 뒤 끝냅니다.

**입력 예**

없음

**출력 예** (화면 예)

```text

  +----------+
  |          |
  |    @     |
  |          |
  +----------+

```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void DrawBox(int left, int top, int width, int height)
    {
        int right = left + width - 1;
        int bottom = top + height - 1;

        for (int x = left; x <= right; x++)
        {
            Put(x, top, '-');
            Put(x, bottom, '-');
        }
        for (int y = top; y <= bottom; y++)
        {
            Put(left, y, '|');
            Put(right, y, '|');
        }
        Put(left, top, '+');
        Put(right, top, '+');
        Put(left, bottom, '+');
        Put(right, bottom, '+');
    }

    static void Main()
    {
        Console.Clear();
        DrawBox(2, 1, 12, 5);
        Put(7, 3, '@');
        Console.SetCursorPosition(0, 7);
    }
}
```

- 오른쪽 변의 `x`는 `left + width - 1`, 아래 변의 `y`는 `top + height - 1`입니다. 가로 12칸이면 `x`가 2부터 13까지입니다.
- 네 변을 먼저 그린 뒤 모서리 네 칸을 `+`로 덮어씁니다. 같은 칸에 다시 찍으면 마지막 글자가 남습니다.

</details>

#### 3. 몬스터 뽑기

씨앗을 정수로 입력받아 `new Random(씨앗)`을 만들고, 배열 `{ "슬라임", "고블린", "오크", "박쥐" }`에서 몬스터 다섯 마리를 난수로 뽑아 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
1번째 몬스터: 고블린
2번째 몬스터: 박쥐
3번째 몬스터: 오크
4번째 몬스터: 슬라임
5번째 몬스터: 고블린
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int seed = int.Parse(Console.ReadLine());
        Random random = new Random(seed);
        string[] names = { "슬라임", "고블린", "오크", "박쥐" };

        for (int i = 1; i <= 5; i++)
        {
            int index = random.Next(names.Length);
            Console.WriteLine($"{i}번째 몬스터: {names[index]}");
        }
    }
}
```

- `random.Next(names.Length)`는 `0`부터 `3`까지의 인덱스를 줍니다. 배열 길이를 쓰면 몬스터를 더해도 이 줄을 고칠 필요가 없습니다.
- 씨앗이 같으면 몇 번을 실행해도 같은 다섯 마리가 나옵니다. 게임에서는 `new Random()`으로 만들어 매번 다르게 합니다.

</details>

#### 4. 길이를 정해 뱀 만들기

길이를 정수로 입력받아, 머리가 `(8, 5)`이고 몸통이 왼쪽으로 이어지는 뱀을 `List<Point>`로 만드는 `MakeSnake(int length)`를 작성하세요. 길이, 머리, 모든 칸의 좌표를 출력합니다.

**입력 예**

```text
5
```

**출력 예**

```text
길이 5
머리 (8, 5)
(8, 5) (7, 5) (6, 5) (5, 5) (4, 5)
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Point
{
    public int X;
    public int Y;

    public Point(int x, int y)
    {
        X = x;
        Y = y;
    }
}

class Program
{
    static List<Point> MakeSnake(int length)
    {
        List<Point> snake = new List<Point>();
        for (int i = 0; i < length; i++)
        {
            snake.Add(new Point(8 - i, 5));
        }
        return snake;
    }

    static void Main()
    {
        int length = int.Parse(Console.ReadLine());
        List<Point> snake = MakeSnake(length);

        Console.WriteLine($"길이 {snake.Count}");
        Console.WriteLine($"머리 ({snake[0].X}, {snake[0].Y})");
        foreach (Point part in snake)
        {
            Console.Write($"({part.X}, {part.Y}) ");
        }
        Console.WriteLine();
    }
}
```

- `i`번째 칸의 `x`는 `8 - i`입니다. 머리부터 차례로 `Add`하므로 `snake[0]`이 머리가 됩니다.
- 뱀 게임의 `Main`에서 `Add` 세 줄 대신 `List<Point> snake = MakeSnake(5);`를 쓰면 길이 5로 시작합니다.

</details>

#### 5. 꽉 찬 줄 세기

2차원 배열 보드에서 모든 칸이 `1`인 행의 수를 돌려주는 `CountFullRows(int[,] board)`를 작성하세요. 다음 보드로 확인합니다.

```text
{ 0, 0, 0, 0, 0 }
{ 1, 1, 1, 1, 1 }
{ 1, 0, 1, 1, 0 }
{ 1, 1, 1, 1, 1 }
```

**입력 예**

없음

**출력 예**

```text
꽉 찬 줄: 2
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int CountFullRows(int[,] board)
    {
        int count = 0;
        for (int r = 0; r < board.GetLength(0); r++)
        {
            bool full = true;
            for (int c = 0; c < board.GetLength(1); c++)
            {
                if (board[r, c] == 0)
                {
                    full = false;
                }
            }
            if (full)
            {
                count++;
            }
        }
        return count;
    }

    static void Main()
    {
        int[,] board =
        {
            { 0, 0, 0, 0, 0 },
            { 1, 1, 1, 1, 1 },
            { 1, 0, 1, 1, 0 },
            { 1, 1, 1, 1, 1 }
        };

        Console.WriteLine($"꽉 찬 줄: {CountFullRows(board)}");
    }
}
```

- 행마다 `full`을 `true`로 두고, `0`인 칸을 하나라도 만나면 `false`로 바꿉니다.
- 1행과 3행이 꽉 차 있어 2가 나옵니다. 0행은 모두 `0`, 2행은 `0`이 두 칸 있습니다.

</details>

### 보통

#### 6. 벽을 지나 반대편으로

뱀 게임의 벽 규칙을 바꿔, 머리가 벽 칸에 들어가면 반대편 벽 안쪽 칸으로 나오게 하세요. `Width = 20`, `Height = 10`인 판에서 `Wrap(ref int x, ref int y)`를 작성하고, 머리 `(17, 2)`에서 오른쪽으로 3틱, 그다음 위로 3틱 움직인 위치를 출력합니다.

**입력 예**

없음

**출력 예**

```text
틱 1: 머리 (18, 2)
틱 2: 머리 (1, 2)
틱 3: 머리 (2, 2)
틱 4: 머리 (2, 1)
틱 5: 머리 (2, 8)
틱 6: 머리 (2, 7)
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    const int Width = 20;
    const int Height = 10;

    static void Wrap(ref int x, ref int y)
    {
        if (x <= 0)
        {
            x = Width - 2;
        }
        else if (x >= Width - 1)
        {
            x = 1;
        }

        if (y <= 0)
        {
            y = Height - 2;
        }
        else if (y >= Height - 1)
        {
            y = 1;
        }
    }

    static void Main()
    {
        int x = 17;
        int y = 2;
        int dx = 1;
        int dy = 0;

        for (int tick = 1; tick <= 6; tick++)
        {
            if (tick == 4)
            {
                dx = 0;
                dy = -1;
            }
            x = x + dx;
            y = y + dy;
            Wrap(ref x, ref y);
            Console.WriteLine($"틱 {tick}: 머리 ({x}, {y})");
        }
    }
}
```

- 오른쪽 벽 `x = 19`에 들어가면 왼쪽 벽 안쪽 `x = 1`로, 위쪽 벽 `y = 0`에 들어가면 아래쪽 벽 안쪽 `y = 8`로 옮깁니다.
- 게임에 넣을 때는 `nextX`, `nextY`를 계산한 바로 뒤에 `Wrap(ref nextX, ref nextY);`를 부르고, `CanMoveTo` 대신 `IsOnSnake`만 검사합니다. `MoveSnake`도 `head.X + dx` 대신 `Wrap`을 거친 좌표로 새 머리를 만들어야 합니다.

</details>

#### 7. 50점마다 빨라지기

점수에 따라 한 틱의 길이를 돌려주는 `GetDelay(int score)`를 작성하세요. 처음에는 150밀리초이고, 50점을 얻을 때마다 20밀리초씩 줄어들되 50밀리초보다 짧아지지는 않습니다. 공백으로 나눈 점수 여러 개를 한 줄로 입력받아 각각의 틱 길이를 출력합니다.

**입력 예**

```text
0 40 50 120 300 600
```

**출력 예**

```text
점수 0 → 틱 150ms
점수 40 → 틱 150ms
점수 50 → 틱 130ms
점수 120 → 틱 110ms
점수 300 → 틱 50ms
점수 600 → 틱 50ms
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int GetDelay(int score)
    {
        int delay = 150 - score / 50 * 20;
        return Math.Max(delay, 50);
    }

    static void Main()
    {
        string[] parts = Console.ReadLine().Split(' ');
        foreach (string part in parts)
        {
            int score = int.Parse(part);
            Console.WriteLine($"점수 {score} → 틱 {GetDelay(score)}ms");
        }
    }
}
```

- `score / 50`은 정수 나눗셈이므로 0\~49점은 0, 50\~99점은 1입니다. 그 수에 20을 곱해 150에서 뺍니다.
- `Math.Max(delay, 50)`이 가장 짧은 틱을 50으로 막습니다. 300점이면 계산값이 30이지만 50이 나옵니다.
- 뱀 게임에서는 `Thread.Sleep(150);`을 `Thread.Sleep(GetDelay(score));`로 바꿉니다.

</details>

#### 8. 최고 점수 저장

게임이 끝날 때 점수가 파일 `highscore.txt`에 저장된 최고 점수보다 크면 새 최고 점수로 저장하는 `EndGame(int score)`를 작성하세요. 파일이 없으면 최고 점수는 0입니다. 확인하는 `Main`은 먼저 파일을 지운 뒤, 한 줄로 입력받은 여러 판의 점수로 차례로 `EndGame`을 부르고, 마지막에 파일에 남은 최고 점수를 출력합니다.

**입력 예**

```text
30 80 50 120
```

**출력 예**

```text
점수 30, 새 최고 점수!
점수 80, 새 최고 점수!
점수 50, 최고 점수 80
점수 120, 새 최고 점수!
파일에 남은 최고 점수: 120
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Program
{
    const string SaveFile = "highscore.txt";

    static int LoadHighScore()
    {
        if (!File.Exists(SaveFile))
        {
            return 0;
        }
        return int.Parse(File.ReadAllText(SaveFile));
    }

    static void SaveHighScore(int score)
    {
        File.WriteAllText(SaveFile, score.ToString());
    }

    static void EndGame(int score)
    {
        int best = LoadHighScore();
        if (score > best)
        {
            SaveHighScore(score);
            Console.WriteLine($"점수 {score}, 새 최고 점수!");
        }
        else
        {
            Console.WriteLine($"점수 {score}, 최고 점수 {best}");
        }
    }

    static void Main()
    {
        File.Delete(SaveFile);

        string[] parts = Console.ReadLine().Split(' ');
        foreach (string part in parts)
        {
            EndGame(int.Parse(part));
        }
        Console.WriteLine($"파일에 남은 최고 점수: {LoadHighScore()}");
    }
}
```

- 최고 점수는 Chapter 15의 `File.ReadAllText`, `File.WriteAllText`로 읽고 씁니다. 파일 내용이 숫자 하나뿐이므로 `int.Parse`로 바로 바꿉니다.
- `File.Delete`는 시험을 늘 같은 상태에서 시작하려고 넣은 줄입니다. 게임에서는 이 줄 없이 `EndGame(score);`를 `게임 오버` 출력 뒤에 부르면 실행할 때마다 기록이 이어집니다.

</details>

### 어려움

#### 9. 4칸 막대 블록

미니 테트리스의 블록을 가로 네 칸 막대로 바꾸는 규칙 메서드를 작성하세요. 막대의 위치 `(row, col)`은 가장 왼쪽 칸이고, 막대는 `col`부터 `col + 3`열까지 차지합니다.

- `CanPlaceBar(board, row, col)`: 네 칸이 모두 보드 안이고 비었으면 `true`
- `MoveSideBar(key, board, row, ref col)`: ←, →로 옮길 자리가 비었을 때만 옮긴다
- `FallOrLockBar(board, ref row, col)`: 내려갈 수 있으면 내려가고 `false`, 아니면 네 칸을 고정하고 `true`

4행 8열 보드의 `(3, 1)`에 블록 하나를 미리 놓고, 막대 하나를 2열에서 →를 세 번 누르며, 또 하나를 0열에서 키 없이 떨어뜨린 뒤 보드를 출력하세요.

**입력 예**

없음

**출력 예**

```text
막대가 (3, 4)부터 7열까지 멈춤
막대가 (2, 0)부터 3열까지 멈춤
|........|
|........|
|####....|
|.#..####|
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    const int BarLength = 4;

    static void PrintBoard(int[,] board)
    {
        for (int r = 0; r < board.GetLength(0); r++)
        {
            Console.Write('|');
            for (int c = 0; c < board.GetLength(1); c++)
            {
                Console.Write(board[r, c] == 1 ? '#' : '.');
            }
            Console.WriteLine('|');
        }
    }

    static bool IsFree(int[,] board, int row, int col)
    {
        if (row < 0 || row >= board.GetLength(0) || col < 0 || col >= board.GetLength(1))
        {
            return false;
        }
        return board[row, col] == 0;
    }

    static bool CanPlaceBar(int[,] board, int row, int col)
    {
        for (int i = 0; i < BarLength; i++)
        {
            if (!IsFree(board, row, col + i))
            {
                return false;
            }
        }
        return true;
    }

    static void MoveSideBar(ConsoleKey key, int[,] board, int row, ref int col)
    {
        if (key == ConsoleKey.LeftArrow && CanPlaceBar(board, row, col - 1))
        {
            col--;
        }
        else if (key == ConsoleKey.RightArrow && CanPlaceBar(board, row, col + 1))
        {
            col++;
        }
    }

    static bool FallOrLockBar(int[,] board, ref int row, int col)
    {
        if (CanPlaceBar(board, row + 1, col))
        {
            row++;
            return false;
        }

        for (int i = 0; i < BarLength; i++)
        {
            board[row, col + i] = 1;
        }
        return true;
    }

    static void PlayBar(int[,] board, int col, ConsoleKey[] keys)
    {
        int row = 0;
        int tick = 0;
        while (true)
        {
            if (tick < keys.Length)
            {
                MoveSideBar(keys[tick], board, row, ref col);
            }
            tick++;

            if (FallOrLockBar(board, ref row, col))
            {
                Console.WriteLine($"막대가 ({row}, {col})부터 {col + BarLength - 1}열까지 멈춤");
                return;
            }
        }
    }

    static void Main()
    {
        int[,] board = new int[4, 8];
        board[3, 1] = 1;

        PlayBar(board, 2, new ConsoleKey[] { ConsoleKey.RightArrow, ConsoleKey.RightArrow, ConsoleKey.RightArrow });
        PlayBar(board, 0, new ConsoleKey[] { });
        PrintBoard(board);
    }
}
```

- 첫 막대는 → 두 번으로 4열까지 갔고, 세 번째 →는 8열이 보드 밖이라 무시되었습니다.
- 둘째 막대는 3행으로 내려가려 할 때 `(3, 1)`의 블록에 걸려 2행에 멈췄습니다. 네 칸 중 한 칸만 막혀도 내려갈 수 없습니다.
- 게임에 넣을 때는 블록을 그리고 지우는 `Put`도 네 칸에 대해 반복하고, 등장 열은 `random.Next(Cols - 3)`으로 뽑아 막대가 보드 밖으로 나가지 않게 합니다.

</details>

#### 10. 블록 회전

9번의 막대가 가로와 세로를 오갈 수 있게 하세요. `bool vertical`이 `true`이면 막대는 `(row, col)`부터 아래로 네 칸, `false`이면 오른쪽으로 네 칸을 차지합니다.

- `CanPlaceBar(board, row, col, vertical)`: 그 모양의 네 칸이 모두 보드 안이고 비었으면 `true`
- `Rotate(board, row, col, ref vertical)`: 반대 모양이 들어갈 수 있으면 `vertical`을 바꾸고 `세로로 회전` 또는 `가로로 회전`을, 아니면 `회전할 자리가 없어 그대로 둠`을 출력

6행 6열 보드의 `(2, 2)`에 블록을 하나 놓고, 다음 네 경우를 확인하세요.

**입력 예**

없음

**출력 예**

```text
1) (0, 1) 가로 막대 회전: 세로로 회전
2) (0, 1) 세로 막대 회전: 가로로 회전
3) (0, 2) 가로 막대 회전: 회전할 자리가 없어 그대로 둠
4) (0, 5) 세로 막대 회전: 회전할 자리가 없어 그대로 둠
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    const int BarLength = 4;

    static bool IsFree(int[,] board, int row, int col)
    {
        if (row < 0 || row >= board.GetLength(0) || col < 0 || col >= board.GetLength(1))
        {
            return false;
        }
        return board[row, col] == 0;
    }

    static bool CanPlaceBar(int[,] board, int row, int col, bool vertical)
    {
        for (int i = 0; i < BarLength; i++)
        {
            int r = vertical ? row + i : row;
            int c = vertical ? col : col + i;
            if (!IsFree(board, r, c))
            {
                return false;
            }
        }
        return true;
    }

    static void Rotate(int[,] board, int row, int col, ref bool vertical)
    {
        if (CanPlaceBar(board, row, col, !vertical))
        {
            vertical = !vertical;
            Console.WriteLine(vertical ? "세로로 회전" : "가로로 회전");
        }
        else
        {
            Console.WriteLine("회전할 자리가 없어 그대로 둠");
        }
    }

    static void Main()
    {
        int[,] board = new int[6, 6];
        board[2, 2] = 1;
        bool vertical = false;

        Console.Write("1) (0, 1) 가로 막대 회전: ");
        Rotate(board, 0, 1, ref vertical);
        Console.Write("2) (0, 1) 세로 막대 회전: ");
        Rotate(board, 0, 1, ref vertical);
        Console.Write("3) (0, 2) 가로 막대 회전: ");
        Rotate(board, 0, 2, ref vertical);

        vertical = true;
        Console.Write("4) (0, 5) 세로 막대 회전: ");
        Rotate(board, 0, 5, ref vertical);
    }
}
```

- `i`번째 칸은 세로이면 `(row + i, col)`, 가로이면 `(row, col + i)`입니다. 조건 연산자로 두 경우를 한 반복문에서 계산합니다.
- 3번은 세로 막대가 `(0, 2)`부터 `(3, 2)`까지인데 `(2, 2)`에 블록이 있어 막혔습니다. 4번은 가로 막대가 5열부터 8열까지라 보드 밖으로 나가 막혔습니다.
- 게임에서는 ↑ 키를 받았을 때 `Rotate`를 부르고, `FallOrLockBar`와 `MoveSideBar`도 `vertical`을 받아 `CanPlaceBar(board, row, col, vertical)`로 검사하게 바꿉니다.

</details>

---

[<< 이전 문서](./23-event.md) / [다음 문서 >>](./25-collections-advanced.md)

[상위 문서로 돌아가기](./README.md)
