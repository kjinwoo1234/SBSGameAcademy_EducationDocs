# Chapter 11 게임 루프와 델타 타임

## 학습 목표
- 입력-갱신-그리기 순서로 도는 게임 루프를 만들고, `Console.KeyAvailable`로 키를 기다리지 않는 입력을 처리할 수 있다.
- `Stopwatch`로 프레임 사이 시간을 재고, 속도 × 시간으로 움직여 프레임 속도가 달라도 같은 거리를 가게 만들 수 있다.
- `Thread.Sleep`으로 프레임 시간을 맞추는 고정 프레임 방식과 그 한계를 설명할 수 있다.

## 본문

### 11-1 입력-갱신-그리기 루프

Chapter 10의 몬스터는 배열 한 칸마다 한 턴씩 움직였습니다. 키를 한 번 누를 때마다 한 턴이 지나는 게임이라면 `Console.ReadKey`로 키를 기다려도 됩니다. 하지만 액션 게임에서는 플레이어가 아무것도 누르지 않아도 적은 움직이고, 타이머는 줄어들고, 총알은 날아가야 합니다. 키를 기다리는 동안 세상이 멈추면 안 됩니다.

그래서 실시간 게임은 키와 상관없이 **계속 도는 반복문** 하나를 중심에 둡니다. 한 바퀴마다 키가 눌렸는지 보고, 게임 안의 값들을 바꾸고, 화면을 다시 그립니다. 이 반복문을 **게임 루프**라고 합니다. C# Chapter 24의 뱀 게임이 바로 이 구조였습니다. Chapter 06에서 화면을 한 번 그리는 것을 **프레임**이라고 했는데, 게임 루프에서는 반복문 한 바퀴가 한 프레임입니다.

| 단계 | 하는 일 | 예 |
|---|---|---|
| 입력 | 키가 눌렸는지 확인 | 방향키로 방향 바꾸기 |
| 갱신 | 게임 안의 값 바꾸기 | 위치, 체력, 타이머 |
| 그리기 | 바뀐 값을 화면에 보여 주기 | `@`를 새 자리에 찍기 |

먼저 입력 없이 루프 모양만 봅시다. 아래를 실행해 다섯 프레임 동안 `x`가 하나씩 늘어나는지 확인해 보세요.

```csharp
using System;
using System.Threading;

class Program
{
    static void Main()
    {
        int x = 0;

        for (int frame = 1; frame <= 5; frame++)
        {
            // 1. 입력: 아직 없음

            // 2. 갱신
            x = x + 1;

            // 3. 그리기
            Console.WriteLine($"{frame}프레임: x={x}");

            Thread.Sleep(100);
        }
    }
}
```

**예상 출력** — 0.1초 간격으로 한 줄씩 나타남

```text
1프레임: x=1
2프레임: x=2
3프레임: x=3
4프레임: x=4
5프레임: x=5
```

**코드 해석**
- 반복문 한 바퀴가 한 프레임입니다. 안쪽을 입력, 갱신, 그리기 세 부분으로 나눠 주석을 달았습니다. 앞으로 모든 게임 루프를 이 순서로 씁니다.
- 갱신과 그리기를 섞지 않는 것이 요령입니다. 값을 먼저 다 바꾼 뒤 한꺼번에 그려야 화면에 반쯤 바뀐 상태가 보이지 않습니다.
- `Thread.Sleep(100)`은 C# Chapter 24에서 본 대로 0.1초 쉽니다. 쉬지 않으면 루프가 너무 빨라서 눈으로 볼 수 없습니다.

### 11-2 멈추지 않는 입력: Console.KeyAvailable

루프 안에서 `Console.ReadKey(true)`를 바로 부르면, 키를 누를 때까지 그 줄에서 멈춥니다. 갱신도 그리기도 다음 프레임도 모두 멈춥니다. 필요한 것은 "키가 눌려 있으면 읽고, 아니면 그냥 지나가기"입니다.

C# Chapter 24에서 쓴 **`Console.KeyAvailable`**이 그 질문에 답합니다. 눌러 놓고 아직 읽지 않은 키가 있으면 `true`, 없으면 `false`이고, 기다리지 않고 바로 답합니다. 그래서 `if (Console.KeyAvailable)` 안에서만 `ReadKey`를 부르면 루프가 멈추지 않습니다. 이것을 기다리지 않는 입력이라고 부르겠습니다.

아래를 실행하고, 콘솔 창을 클릭해 둔 뒤 키를 눌러 보세요. 아무것도 누르지 않아도 `frame` 숫자가 계속 올라가고, 방향키나 `A`, `D`를 누르면 `x`가 바뀝니다. `Esc`를 누르면 끝납니다.

```csharp
using System;
using System.Threading;

class Program
{
    static void Main()
    {
        Console.CursorVisible = false;
        Console.Clear();
        int frame = 0;
        int x = 10;
        bool running = true;

        while (running)
        {
            if (Console.KeyAvailable)
            {
                ConsoleKey key = Console.ReadKey(true).Key;
                if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { x--; }
                if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { x++; }
                if (key == ConsoleKey.Escape) { running = false; }
            }

            frame++;

            Console.SetCursorPosition(0, 0);
            Console.Write($"frame={frame} x={x}    ");
            Thread.Sleep(50);
        }

        Console.SetCursorPosition(0, 2);
        Console.WriteLine("종료");
        Console.CursorVisible = true;
    }
}
```

**예상 출력** — `frame`은 계속 오르고, `x`는 누른 키에 따라 다름. `Esc` 후 화면

```text
frame=137 x=12
종료
```

**코드 해석**
- `while (running)`은 `running`이 `true`인 동안 돕니다. `Esc`를 누르면 `running = false;`가 되어 그 바퀴를 마치고 나옵니다.
- 키를 누르지 않은 프레임에는 `if (Console.KeyAvailable)`을 건너뛰고 곧바로 `frame++`로 갑니다. 이것이 "멈추지 않는 입력"입니다.
- `key == ConsoleKey.LeftArrow || key == ConsoleKey.A`처럼 방향키와 `WASD` 두 가지를 함께 받습니다. 이 과정의 키 입력은 모두 이 약속을 따릅니다.
- 그리기는 C# Chapter 24처럼 `Console.SetCursorPosition(0, 0)`으로 같은 자리에 덮어씁니다. 뒤에 붙인 공백 네 칸은 숫자 자리수가 줄었을 때 남는 옛 글자를 지웁니다.

### 11-3 Stopwatch로 프레임 사이 시간 재기

11-2에서는 키를 한 번 누를 때마다 `x`가 1씩 바뀌었습니다. 이번에는 키를 누르고 있는 동안이 아니라, **시간이 흐르는 만큼** 움직이게 하고 싶습니다. 그러려면 먼저 "지난 프레임에서 이번 프레임까지 몇 초가 지났나"를 알아야 합니다. `Thread.Sleep(100)`이라고 썼으니 0.1초라고 생각하기 쉽지만, 실제로 재 보면 조금씩 다릅니다.

Chapter 02에서 코드 실행 시간을 잴 때 쓴 **`Stopwatch`**로 잽니다. Chapter 02에서는 `Stopwatch.StartNew()`로 만든 뒤 `Elapsed.TotalMilliseconds`로 밀리초를 읽었습니다. 이번에는 **`Elapsed.TotalSeconds`**를 읽습니다. 시작한 뒤 지난 시간을 초 단위 `double`로 줍니다. 예를 들어 1.5초가 지났으면 `1.5`입니다. 이번 프레임의 시각에서 지난 프레임의 시각을 빼면 그 사이 시간이 나오고, 이 값을 **델타 타임(delta time)**이라고 합니다. 델타는 "차이"라는 뜻입니다.

아래를 실행해 프레임마다 델타 타임이 얼마로 찍히는지 확인해 보세요.

```csharp
using System;
using System.Diagnostics;
using System.Threading;

class Program
{
    static void Main()
    {
        Stopwatch stopwatch = Stopwatch.StartNew();
        double lastTime = stopwatch.Elapsed.TotalSeconds;

        for (int frame = 1; frame <= 5; frame++)
        {
            Thread.Sleep(100);

            double now = stopwatch.Elapsed.TotalSeconds;
            double deltaTime = now - lastTime;
            lastTime = now;

            Console.WriteLine($"{frame}프레임: deltaTime={deltaTime:F3}초, 지금까지 {now:F3}초");
        }
    }
}
```

**예상 출력** — 숫자는 실행할 때마다, PC마다 다름

```text
1프레임: deltaTime=0.105초, 지금까지 0.105초
2프레임: deltaTime=0.123초, 지금까지 0.228초
3프레임: deltaTime=0.107초, 지금까지 0.335초
4프레임: deltaTime=0.106초, 지금까지 0.441초
5프레임: deltaTime=0.107초, 지금까지 0.548초
```

**코드 해석**
- `using System.Diagnostics;`는 Chapter 02와 같이 `Stopwatch`를 쓰려고 적습니다. 초시계는 반복문 **밖**에서 한 번만 `StartNew()`로 만들고 계속 읽기만 합니다.
- `lastTime`에 지난 프레임의 시각을 기억해 두고, 매 프레임 `now - lastTime`으로 델타 타임을 구한 뒤 `lastTime = now;`로 바꿔 둡니다. 이 세 줄은 앞으로 모든 실시간 루프에 그대로 들어갑니다.
- `Sleep(100)`인데도 `0.105`, `0.123`처럼 조금씩 깁니다. 운영체제가 정확히 그 순간에 프로그램을 깨워 주지 않기 때문입니다. 다른 프로그램이 바쁘면 더 길어지기도 합니다.
- `{deltaTime:F3}`은 Chapter 02에서 본 대로 소수 셋째 자리까지 보여 줍니다.

### 11-4 프레임마다 같은 만큼 움직이면 생기는 문제

가장 쉬운 이동은 "한 프레임에 0.1칸씩"입니다. 그런데 컴퓨터마다 1초에 도는 프레임 수가 다릅니다. 1초에 도는 프레임 수를 **FPS**라고 합니다. Frames Per Second의 줄임말이고, 60 FPS는 1초에 60바퀴라는 뜻입니다. 빠른 PC가 60 FPS, 느린 PC가 20 FPS로 돈다면 1초 동안 몇 칸을 갈까요?

실제로 PC 두 대를 준비하기는 어려우니, 1초 동안의 프레임 수만큼 반복문을 돌려 흉내 냅니다. 아래를 실행해 두 PC의 결과를 비교해 보세요.

```csharp
using System;

class Program
{
    static float MoveOneSecond(int fps)
    {
        float x = 0;
        for (int frame = 0; frame < fps; frame++)
        {
            x += 0.1f;
        }
        return x;
    }

    static void Main()
    {
        Console.WriteLine($"빠른 PC  60 FPS: 1초 뒤 x={MoveOneSecond(60):F2}");
        Console.WriteLine($"느린 PC  20 FPS: 1초 뒤 x={MoveOneSecond(20):F2}");
    }
}
```

**예상 출력**

```text
빠른 PC  60 FPS: 1초 뒤 x=6.00
느린 PC  20 FPS: 1초 뒤 x=2.00
```

**코드 해석**
- `MoveOneSecond(60)`은 1초 동안 60프레임이 도는 상황입니다. 매 프레임 `0.1f`씩 더하니 `6`칸입니다.
- 같은 게임인데 빠른 PC에서는 캐릭터가 세 배 빨리 달립니다. 온라인 게임이라면 좋은 PC를 가진 사람이 유리해집니다.
- 옛날 게임 중에는 실제로 이 문제 때문에 새 컴퓨터에서 너무 빨라 할 수 없게 된 것들이 있습니다.

### 11-5 속도 × 시간으로 움직이기

해결 아이디어는 학교에서 배운 "거리 = 속력 × 시간"입니다. 움직이는 양을 프레임 기준이 아니라 **초 기준 속도**로 정해 두고, 매 프레임 그 프레임이 걸린 시간만큼만 움직입니다. 식으로 쓰면 `x += speed * deltaTime;`입니다. `speed`가 `3`이면 "1초에 3칸"입니다.

프레임이 빨리 돌면 델타 타임이 작아서 한 번에 조금 가고, 느리게 돌면 델타 타임이 커서 한 번에 많이 갑니다. 합치면 1초 동안 간 거리가 같아집니다. 60 FPS의 델타 타임은 `1 / 60`초, 20 FPS는 `1 / 20`초입니다. 아래를 실행해 세 가지 FPS에서 1초 뒤 위치를 비교해 보세요.

```csharp
using System;

class Program
{
    static float MoveOneSecond(int fps, float speed)
    {
        float deltaTime = 1f / fps;
        float x = 0;
        for (int frame = 0; frame < fps; frame++)
        {
            x += speed * deltaTime;
        }
        return x;
    }

    static void Main()
    {
        float speed = 3f;
        Console.WriteLine($"60 FPS: 1초 뒤 x={MoveOneSecond(60, speed):F2}");
        Console.WriteLine($"20 FPS: 1초 뒤 x={MoveOneSecond(20, speed):F2}");
        Console.WriteLine($" 7 FPS: 1초 뒤 x={MoveOneSecond(7, speed):F2}");
    }
}
```

**예상 출력**

```text
60 FPS: 1초 뒤 x=3.00
20 FPS: 1초 뒤 x=3.00
 7 FPS: 1초 뒤 x=3.00
```

**코드 해석**
- `1f / fps`에서 `1f`처럼 `f`를 붙여 실수로 나눕니다. `1 / fps`라고 쓰면 C# Chapter 04의 정수 나눗셈이 되어 `0`이 됩니다.
- 60 FPS는 한 프레임에 `0.05`칸씩 60번, 7 FPS는 약 `0.43`칸씩 7번 가서 모두 `3`칸입니다.
- 이제 게임 속도는 `speed` 숫자 하나로 정해지고, 컴퓨터 성능과 상관이 없어집니다.
- Chapter 06의 원운동에서 `deltaTime`을 `0.25`초로 고정해 두었던 자리에, 이제 11-3에서 잰 실제 값을 넣으면 됩니다. Chapter 07에서 남겨 둔 "PC가 빠를수록 더 빨리 따라가는" 문제도 이동량에 `deltaTime`을 곱하는 같은 생각으로 풉니다.
- Chapter 04의 `Vec2`로 위치를 두어도 똑같습니다. `position += velocity * deltaTime;`이 되고, `Vec2`의 `* float` 연산자가 그대로 쓰입니다.

| 방식 | 코드 | 1초 동안 간 거리 |
|---|---|---|
| 프레임마다 같은 양 | `x += 0.1f;` | FPS에 따라 다름 |
| 속도 × 델타 타임 | `x += speed * deltaTime;` | 항상 `speed`칸 |

### 11-6 고정 프레임: Thread.Sleep으로 프레임 시간 맞추기

델타 타임을 쓰면 거리는 맞지만, 루프를 쉬지 않고 돌리면 CPU가 쓸데없이 바빠집니다. 콘솔 화면은 1초에 수십 번만 다시 그려도 충분합니다. 그래서 "한 프레임은 50밀리초"처럼 프레임 시간을 정해 두고, 일이 일찍 끝나면 남은 시간만큼 쉬는 방법을 씁니다. 1밀리초는 1000분의 1초입니다. 이렇게 프레임 길이를 일정하게 맞추는 것을 **고정 프레임**이라고 합니다.

방법은 프레임을 시작할 때 시각을 적어 두고, 일을 마친 뒤 "얼마나 썼나"를 재서 `목표 시간 - 쓴 시간`만큼 `Thread.Sleep`하는 것입니다. 밀리초 단위로 계산하므로 Chapter 02의 `Elapsed.TotalMilliseconds`를 씁니다.

아래는 프레임마다 일하는 시간을 `frame * 8`밀리초로 일부러 늘려 가며, 한 프레임을 50밀리초로 맞춰 봅니다. 실행해 "한 프레임" 시간이 일한 시간과 상관없이 비슷한지 확인해 보세요.

```csharp
using System;
using System.Diagnostics;
using System.Threading;

class Program
{
    const int FrameMs = 50;

    static void Main()
    {
        Stopwatch stopwatch = Stopwatch.StartNew();
        double lastMs = stopwatch.Elapsed.TotalMilliseconds;

        for (int frame = 1; frame <= 5; frame++)
        {
            double frameStart = stopwatch.Elapsed.TotalMilliseconds;

            Thread.Sleep(frame * 8);

            double used = stopwatch.Elapsed.TotalMilliseconds - frameStart;
            if (used < FrameMs)
            {
                Thread.Sleep((int)(FrameMs - used));
            }

            double now = stopwatch.Elapsed.TotalMilliseconds;
            Console.WriteLine($"{frame}프레임: 일한 시간 {used:F0}ms, 한 프레임 {now - lastMs:F0}ms");
            lastMs = now;
        }
    }
}
```

**예상 출력** — 숫자는 실행할 때마다, PC마다 다름

```text
1프레임: 일한 시간 17ms, 한 프레임 63ms
2프레임: 일한 시간 22ms, 한 프레임 60ms
3프레임: 일한 시간 30ms, 한 프레임 62ms
4프레임: 일한 시간 45ms, 한 프레임 59ms
5프레임: 일한 시간 45ms, 한 프레임 60ms
```

**코드 해석**
- `Thread.Sleep(frame * 8)`은 게임의 갱신과 그리기가 시간을 쓰는 것을 흉내 낸 줄입니다. 실제 게임에서는 이 자리에 입력·갱신·그리기가 들어갑니다.
- `used < FrameMs`일 때만 남은 시간을 쉽니다. 일이 목표보다 오래 걸렸으면 쉬지 않고 바로 다음 프레임으로 갑니다.
- `Thread.Sleep`은 정수 `int`를 받으므로 `double` 계산 결과를 `(int)`로 캐스트합니다. 소수 부분은 버려집니다.
- `{used:F0}`은 소수점 아래를 보이지 않게 반올림해 정수처럼 보여 줍니다.
- 일한 시간은 17에서 45밀리초까지 달라도 한 프레임은 모두 60밀리초 안팎으로 비슷합니다. 다만 목표인 50보다 깁니다. Windows는 보통 약 15밀리초 단위로 쉬었다 깨어나서, `Sleep(8)`도 실제로는 15밀리초 넘게 걸리기 때문입니다.

이 마지막 줄이 중요합니다. 고정 프레임으로 맞춰도 프레임 길이는 **정확히 같지 않습니다**. 그래서 실제 게임은 고정 프레임으로 대략 속도를 맞추고, 움직임은 11-5의 델타 타임으로 계산하는 두 가지를 **함께** 씁니다.

| 방식 | 하는 일 | 좋은 점 | 한계 |
|---|---|---|---|
| 델타 타임 | 걸린 시간만큼 움직임 | FPS가 달라도 같은 거리 | 루프가 쉬지 않으면 CPU를 많이 씀 |
| 고정 프레임 | 남은 시간만큼 쉼 | CPU를 아끼고 속도가 대략 일정 | `Sleep`이 정확하지 않음 |

### 11-7 실시간으로 움직이는 @

이 장의 내용을 모두 합칩니다. `@`가 1초에 `speed`칸씩 좌우로 움직이고, 방향키나 `A`, `D`로 방향을, `W`, `S`로 속도를 바꿉니다. 위치 `x`는 `float`로 두어 한 프레임에 0.16칸처럼 작은 양도 쌓이게 하고, 화면에 찍을 때만 `(int)x`로 칸 번호를 구합니다. 칸 번호가 바뀌었을 때만 옛 자리를 지워 깜빡임을 줄입니다.

아래 전체 코드를 실행해 보세요. 콘솔 창을 클릭해 둔 뒤 조작하고, `Esc`로 끝냅니다.

```csharp
using System;
using System.Diagnostics;
using System.Threading;

class Program
{
    const int Width = 40;
    const int FrameMs = 16;

    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void Main()
    {
        Console.CursorVisible = false;
        Console.Clear();
        for (int i = 0; i < Width; i++)
        {
            Put(i, 0, '-');
            Put(i, 2, '-');
        }

        float x = 0;
        float speed = 10f;
        int dir = 1;
        int drawnX = 0;
        bool running = true;

        Stopwatch stopwatch = Stopwatch.StartNew();
        double lastTime = stopwatch.Elapsed.TotalSeconds;

        while (running)
        {
            // 1. 입력
            if (Console.KeyAvailable)
            {
                ConsoleKey key = Console.ReadKey(true).Key;
                if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dir = -1; }
                if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dir = 1; }
                if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { speed += 5f; }
                if ((key == ConsoleKey.DownArrow || key == ConsoleKey.S) && speed > 5f) { speed -= 5f; }
                if (key == ConsoleKey.Escape) { running = false; }
            }

            // 2. 시간 재기
            double now = stopwatch.Elapsed.TotalSeconds;
            float deltaTime = (float)(now - lastTime);
            lastTime = now;

            // 3. 갱신
            x += dir * speed * deltaTime;
            if (x < 0) { x = 0; }
            if (x > Width - 1) { x = Width - 1; }

            // 4. 그리기
            int newX = (int)x;
            if (newX != drawnX)
            {
                Put(drawnX, 1, ' ');
                drawnX = newX;
            }
            Put(drawnX, 1, '@');

            Console.SetCursorPosition(0, 3);
            Console.Write($"speed={speed}칸/초  deltaTime={deltaTime * 1000:F1}ms    ");

            Thread.Sleep(FrameMs);
        }

        Console.SetCursorPosition(0, 5);
        Console.CursorVisible = true;
    }
}
```

**예상 출력** — 실행 중 화면 한 장면. `@` 위치와 숫자는 조작과 PC에 따라 다름

```text
----------------------------------------
             @
----------------------------------------
speed=10칸/초  deltaTime=31.2ms
```

**코드 해석**
- 루프 안이 입력, 시간 재기, 갱신, 그리기 네 부분입니다. 11-1의 세 단계 사이에 11-3의 델타 타임 계산이 끼었습니다.
- `x += dir * speed * deltaTime;`에서 `dir`이 `1`이면 오른쪽, `-1`이면 왼쪽입니다. 오른쪽 끝까지 약 4초 걸리고, `W`를 두 번 눌러 `speed`가 `20`이 되면 약 2초로 줄어듭니다.
- `float deltaTime = (float)(now - lastTime);`은 `double`인 시간 차이를 `float`로 캐스트합니다. 위치 `x`와 `speed`가 `float`이기 때문입니다.
- `Thread.Sleep(FrameMs)`는 11-6처럼 남은 시간을 계산하지 않고 매번 16밀리초를 쉬는 단순한 고정 프레임입니다. 11-6에서 본 대로 `Sleep`은 정확하지 않아서, Windows에서는 `Sleep(16)`이 30밀리초 가까이 걸리기도 합니다. 그래서 1초에 그리는 횟수는 PC에 따라 30번에서 60번 사이입니다. 그래도 움직임은 델타 타임이 맞춰 주므로 속도가 일정합니다.
- 상태 줄의 `deltaTime * 1000`은 초를 밀리초로 바꿔 보여 줍니다. `16`보다 큰 값이 찍히고, 위 화면처럼 `31` 안팎이 찍히는 PC도 있습니다.

> **Unity에서는** 게임 루프를 엔진이 대신 돌립니다. 여러분이 쓰는 `Update` 메서드가 이 장 루프의 "갱신" 칸이고, 매 프레임 한 번씩 불립니다. 델타 타임은 `Time.deltaTime`으로 이미 계산되어 있어서 `transform.position += direction * speed * Time.deltaTime;`처럼 씁니다. 프레임 수를 맞추고 싶으면 `Application.targetFrameRate = 60;`을 쓰고, 물리 계산처럼 정확히 같은 간격이 필요한 일은 고정 간격으로 불리는 `FixedUpdate`에 둡니다.

## 연습문제

### 1. 2초 동안 간 거리

11-5의 `MoveOneSecond`를 고쳐, 30 FPS에서 속도 `4`칸/초로 **2초** 동안 움직인 거리를 출력하세요. 반복 횟수는 `fps * 초`로 계산하고, 이동은 `speed * deltaTime`으로 합니다.

```text
30 FPS, 2초: x=8.00
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static float Move(int fps, float speed, int seconds)
    {
        float deltaTime = 1f / fps;
        int frames = fps * seconds;
        float x = 0;
        for (int frame = 0; frame < frames; frame++)
        {
            x += speed * deltaTime;
        }
        return x;
    }

    static void Main()
    {
        Console.WriteLine($"30 FPS, 2초: x={Move(30, 4f, 2):F2}");
    }
}
```

```text
30 FPS, 2초: x=8.00
```

한 프레임에 `4 × (1 / 30)`칸씩 `30 × 2 = 60`번 가므로 `4 × 2 = 8`칸입니다.

</details>

### 2. 줄어드는 타이머

키를 누르지 않아도 줄어드는 10초 타이머를 만드세요. 화면 맨 위에 남은 시간을 표시하고, `Space`를 누르면 3초가 늘어나며, 0초가 되면 `시간 종료`를 출력하고 끝냅니다. 콘솔 창을 클릭해 둔 뒤 누릅니다. `Console.KeyAvailable`, `Stopwatch`의 델타 타임, `Thread.Sleep(16)`을 쓰고, 남은 시간은 `remaining -= deltaTime;`으로 줄입니다.

실행 중에는 `남은 시간: 7.4초`처럼 한 줄이 계속 바뀌고, 끝나면 아래가 출력됩니다.

```text
남은 시간: 0.0초
시간 종료
```

<details><summary>정답</summary>

```csharp
using System;
using System.Diagnostics;
using System.Threading;

class Program
{
    static void Main()
    {
        Console.CursorVisible = false;
        Console.Clear();
        float remaining = 10f;
        bool running = true;

        Stopwatch stopwatch = Stopwatch.StartNew();
        double lastTime = stopwatch.Elapsed.TotalSeconds;

        while (running)
        {
            // 1. 입력
            if (Console.KeyAvailable)
            {
                ConsoleKey key = Console.ReadKey(true).Key;
                if (key == ConsoleKey.Spacebar) { remaining += 3f; }
            }

            // 2. 시간 재기
            double now = stopwatch.Elapsed.TotalSeconds;
            float deltaTime = (float)(now - lastTime);
            lastTime = now;

            // 3. 갱신
            remaining -= deltaTime;
            if (remaining <= 0)
            {
                remaining = 0;
                running = false;
            }

            // 4. 그리기
            Console.SetCursorPosition(0, 0);
            Console.Write($"남은 시간: {remaining:F1}초    ");

            Thread.Sleep(16);
        }

        Console.SetCursorPosition(0, 2);
        Console.WriteLine("시간 종료");
        Console.CursorVisible = true;
    }
}
```

11-7의 뼈대에서 위치 대신 `remaining`을 두었습니다. `ConsoleKey.Spacebar`는 C# Chapter 24에서 본 `Space` 키 이름입니다. `remaining`이 `0`보다 작아지면 `0`으로 맞춰 `-0.0초`처럼 찍히지 않게 합니다.

</details>

### 3. 두 방식 비교 실험

11-7의 코드에서 `x += dir * speed * deltaTime;`을 `x += dir * 0.2f;`로 바꾼 뒤, `FrameMs`를 `16`과 `100`으로 각각 실행해 오른쪽 끝까지 걸리는 시간을 비교하세요. 다시 델타 타임 방식으로 되돌려 같은 비교를 하세요. 시작하자마자 손을 떼고 지켜보고, 휴대폰 초시계 정도로 재면 충분합니다. 네 경우의 대략적인 시간을 표로 적습니다.

```text
0.2f 방식, 16ms: 약 6초
```

<details><summary>정답</summary>

| 방식 | `FrameMs` 16 | `FrameMs` 100 |
|---|---|---|
| `x += dir * 0.2f;` | 약 3초에서 6초 | 약 20초 |
| `x += dir * speed * deltaTime;` | 약 4초 | 약 4초 |

`0.2f` 방식은 39칸을 가는 데 `39 / 0.2 = 195`프레임이 필요하므로 걸리는 시간이 `195 × 한 프레임 시간`입니다. 16밀리초 쪽은 PC의 `Sleep` 정확도에 따라 3초에서 6초쯤 걸리고, 100밀리초 쪽은 20초 가까이 걸려 몇 배나 느려집니다. 델타 타임 방식은 `39 / 10`이므로 두 경우 모두 약 4초입니다. 100밀리초 쪽은 움직임이 뚝뚝 끊겨 보이지만 도착 시간은 같습니다.

</details>

---

[<< 이전 문서](./17-astar-preview.md) / [다음 문서 >>](./16-mini-roguelike.md)

[상위 문서로 돌아가기](./README.md)
