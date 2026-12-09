# Chapter 03 2차원 배열로 만드는 콘솔 맵

## 학습 목표
- 글자로 그린 맵을 `char[,]` 2차원 배열로 옮기고, `map[y, x]`로 원하는 칸을 읽고 바꿀 수 있다.
- 맵 글자 약속에 따라 맵을 화면에 출력하고, 플레이어 `@`를 따로 그릴 수 있다.
- `IsWalkable`로 범위 밖과 벽을 막아, 키 입력으로 `@`를 움직일 수 있다.
- 화면 전체를 다시 그리는 방법과 바뀐 칸만 다시 그리는 방법을 구분해 쓸 수 있다.

## 본문

### 03-1 맵을 글자로 그리기

로그라이크처럼 칸으로 된 게임은 맵을 **격자**로 생각합니다. 바둑판처럼 가로줄과 세로줄로 나뉜 칸마다 벽인지, 바닥인지, 무엇이 놓였는지가 정해져 있습니다. 이 격자를 코드에 가장 쉽게 적는 방법은 **한 줄을 문자열 하나로** 그리는 것입니다. 문자열 여러 줄을 C# 과정 Chapter 07의 배열에 담으면 `string[]`이 됩니다.

칸마다 무엇을 뜻하는지 글자로 약속합니다. 이 과정의 맵은 끝까지 아래 약속을 씁니다.

| 글자 | 뜻 |
|---|---|
| `#` | 벽. 지나갈 수 없다 |
| `.` | 바닥 |
| `@` | 플레이어 |
| `E` | 적 |
| `>` | 다음 층으로 내려가는 계단 |
| `$` | 금화 |

아래를 실행해 맵이 그림 그대로 출력되는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        foreach (string line in lines)
        {
            Console.WriteLine(line);
        }
    }
}
```

**예상 출력**

```text
############
#@.....#...#
#.###..#.$.#
#...#..E...#
#.$.#....#>#
############
```

**코드 해석**
- `string[] lines = { … };`는 문자열 여섯 개를 담은 배열입니다. 한 문자열이 맵의 한 줄입니다.
- 줄마다 글자 수를 똑같이 맞춰야 격자가 됩니다. 이 맵은 모든 줄이 12글자입니다.
- `foreach`로 한 줄씩 꺼내 `WriteLine`으로 출력합니다.

### 03-2 x와 y로 한 글자 꺼내기

맵의 한 칸을 가리키려면 숫자 두 개가 필요합니다. **x**는 왼쪽에서 몇 번째 **열**인지, **y**는 위에서 몇 번째 **줄**인지입니다. 둘 다 `0`부터 세고, x는 오른쪽으로 갈수록, y는 **아래로** 갈수록 커집니다. C# 과정 Chapter 24의 `Console.SetCursorPosition(x, y)`와 같은 방향입니다.

문자열은 글자가 한 줄로 늘어선 것이라 배열처럼 `[번호]`로 글자 하나를 꺼낼 수 있습니다. `"#@..."[1]`은 두 번째 글자 `'@'`이고, 꺼낸 값의 자료형은 `char`입니다. `.Length`는 글자 수입니다. 그래서 맵에서 `(x, y)` 칸의 글자는 **y번째 줄을 먼저 고르고, 그 줄에서 x번째 글자**를 꺼내 `lines[y][x]`로 씁니다.

아래를 실행해 좌표마다 어떤 글자가 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        int height = lines.Length;
        int width = lines[0].Length;
        Console.WriteLine($"가로 {width}칸, 세로 {height}줄");

        Console.WriteLine($"(1, 1): {lines[1][1]}");
        Console.WriteLine($"(7, 3): {lines[3][7]}");
        Console.WriteLine($"(10, 4): {lines[4][10]}");
    }
}
```

**예상 출력**

```text
가로 12칸, 세로 6줄
(1, 1): @
(7, 3): E
(10, 4): >
```

**코드 해석**
- `lines.Length`는 배열의 칸 수, 즉 줄 수 `6`입니다. 이것이 맵의 세로 크기입니다.
- `lines[0].Length`는 첫 줄 문자열의 글자 수 `12`입니다. 이것이 가로 크기입니다.
- `lines[3][7]`은 넷째 줄 `"#...#..E...#"`의 여덟째 글자 `E`입니다. 좌표로는 `(7, 3)`입니다. 대괄호 순서가 **y 먼저, x 나중**인 점을 꼭 기억하세요.

### 03-3 2차원 배열로 옮기기

`lines`로 읽기는 되지만 **바꾸기**는 안 됩니다. 플레이어가 금화를 주우면 그 칸을 `.`으로 바꿔야 하는데, `lines[2][9] = '.';`라고 쓰면 컴파일 오류 **CS0200**이 납니다. C#의 문자열은 한번 만들면 안의 글자를 고칠 수 없게 정해져 있기 때문입니다.

그래서 맵을 칸마다 고칠 수 있는 **2차원 배열**로 옮깁니다. C# 과정 Chapter 07에서 `int[,]`로 배운 2차원 배열입니다. 이번에는 글자를 담으므로 `char[,]`입니다.

| 사용형 | 뜻 |
|---|---|
| `char[,] map = new char[height, width];` | 세로 `height`줄, 가로 `width`칸짜리 글자 격자를 만든다. 쉼표 하나가 "칸 번호가 두 개"라는 표시 |
| `map[y, x]` | y줄 x칸의 글자. 읽기와 바꾸기 모두 된다 |
| `map.GetLength(0)` | 첫째 번호의 개수, 즉 세로 줄 수 |
| `map.GetLength(1)` | 둘째 번호의 개수, 즉 가로 칸 수 |

2차원 배열에 `.Length`를 쓰면 가로와 세로를 곱한 **전체 칸 수**가 나옵니다. 가로·세로를 따로 알아야 하므로 `GetLength`를 씁니다.

아래를 실행해 `string[]`을 `char[,]`로 옮긴 뒤, 금화 칸을 바닥으로 바꿔 보세요.

```csharp
using System;

class Program
{
    static char[,] LoadMap(string[] lines)
    {
        int height = lines.Length;
        int width = lines[0].Length;
        char[,] map = new char[height, width];

        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                map[y, x] = lines[y][x];
            }
        }
        return map;
    }

    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);
        Console.WriteLine($"세로 {map.GetLength(0)}, 가로 {map.GetLength(1)}");

        Console.WriteLine($"바꾸기 전 (9, 2): {map[2, 9]}");
        map[2, 9] = '.';
        Console.WriteLine($"바꾼 뒤 (9, 2): {map[2, 9]}");
    }
}
```

**예상 출력**

```text
세로 6, 가로 12
바꾸기 전 (9, 2): $
바꾼 뒤 (9, 2): .
```

**코드 해석**
- `LoadMap`은 바깥 `for`로 줄 `y`를, 안쪽 `for`로 칸 `x`를 돌며 `lines[y][x]`를 `map[y, x]`에 한 글자씩 옮깁니다.
- 2차원 배열은 `map[y, x]`처럼 **대괄호 하나 안에 쉼표**로 두 번호를 씁니다. `lines[y][x]`와 모양이 다르지만 순서는 똑같이 y 먼저입니다.
- `map[2, 9] = '.';`처럼 칸을 바꿀 수 있습니다. 금화를 주웠을 때 이렇게 지웁니다.

### 03-4 플레이어 찾기와 맵 출력

맵 그림 안의 `@`는 "플레이어가 처음 서 있는 곳"이라는 표시입니다. 그런데 플레이어는 움직이므로, 맵 배열 안에 `@`를 계속 두면 움직일 때마다 지난 칸을 무엇으로 되돌릴지 따로 기억해야 합니다. 그래서 맵을 읽을 때 `@`를 찾아 **좌표만 변수 `px`, `py`에 적어 두고, 그 칸은 바닥 `.`으로 바꿉니다**. 맵 배열에는 벽·바닥·계단처럼 땅 모양만 남고, `@`는 그릴 때 그 좌표에 덧그립니다.

03-3 코드에서 `LoadMap`은 그대로 두고, 아래 두 메서드를 `Program` 안에 추가한 뒤 `Main`을 바꿔 실행해 보세요.

```csharp
    static void FindPlayer(char[,] map, out int px, out int py)
    {
        px = 0;
        py = 0;
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '@')
                {
                    px = x;
                    py = y;
                    map[y, x] = '.';
                }
            }
        }
    }

    static void DrawMap(char[,] map, int px, int py)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (x == px && y == py)
                {
                    Console.Write('@');
                }
                else
                {
                    Console.Write(map[y, x]);
                }
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);

        int px;
        int py;
        FindPlayer(map, out px, out py);
        Console.WriteLine($"플레이어 위치: ({px}, {py}), 그 칸의 지형: {map[py, px]}");

        px = 3;
        py = 3;
        DrawMap(map, px, py);
    }
```

**예상 출력**

```text
플레이어 위치: (1, 1), 그 칸의 지형: .
############
#......#...#
#.###..#.$.#
#..@#..E...#
#.$.#....#>#
############
```

**코드 해석**
- `FindPlayer`는 C# 과정 Chapter 08의 `out`으로 좌표 두 개를 돌려줍니다. `@`를 찾으면 좌표를 적고 그 칸을 `'.'`으로 바꿉니다.
- `DrawMap`은 줄마다 칸을 `Console.Write`로 이어 찍고, 한 줄이 끝나면 `WriteLine()`으로 줄을 바꿉니다. 지금 칸이 `(px, py)`면 맵 글자 대신 `'@'`를 찍습니다.
- `px = 3; py = 3;`으로 좌표만 바꿨더니 `@`가 `(3, 3)`에 그려지고, 원래 자리 `(1, 1)`은 바닥으로 보입니다. 맵 배열은 전혀 고치지 않았습니다. 이것이 `@`를 좌표로 따로 두는 이유입니다.

### 03-5 갈 수 있는 칸인지 묻기: IsWalkable

`@`를 움직이기 전에 "그 칸으로 가도 되나?"를 먼저 물어야 합니다. 안 되는 경우는 두 가지입니다. 하나는 **벽** `#`이고, 다른 하나는 **맵 밖**입니다. 맵 밖 좌표로 `map[y, x]`를 읽으면 C# 과정 Chapter 07에서 본 `IndexOutOfRangeException`이 나서 프로그램이 멈춥니다. 그래서 범위 검사를 **먼저** 하고, 범위 안일 때만 칸을 읽습니다.

이 질문을 메서드 하나로 만들어 둡니다. 이름은 "걸을 수 있는가"라는 뜻의 `IsWalkable`이고, 뒤 장의 적 이동과 길 찾기도 이 메서드를 그대로 씁니다. 03-3 코드의 `LoadMap` 아래에 추가하고 `Main`을 바꿔 실행해 보세요.

```csharp
    static bool IsWalkable(char[,] map, int x, int y)
    {
        if (x < 0 || y < 0 || y >= map.GetLength(0) || x >= map.GetLength(1))
        {
            return false;
        }
        if (map[y, x] == '#')
        {
            return false;
        }
        return true;
    }

    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);

        Console.WriteLine($"(2, 1) 바닥: {IsWalkable(map, 2, 1)}");
        Console.WriteLine($"(0, 1) 벽: {IsWalkable(map, 0, 1)}");
        Console.WriteLine($"(9, 2) 금화: {IsWalkable(map, 9, 2)}");
        Console.WriteLine($"(-1, 3) 왼쪽 밖: {IsWalkable(map, -1, 3)}");
        Console.WriteLine($"(5, 6) 아래쪽 밖: {IsWalkable(map, 5, 6)}");
    }
```

**예상 출력**

```text
(2, 1) 바닥: True
(0, 1) 벽: False
(9, 2) 금화: True
(-1, 3) 왼쪽 밖: False
(5, 6) 아래쪽 밖: False
```

**코드 해석**
- 첫 `if`는 x가 `0`보다 작거나 가로 칸 수 이상인지, y가 `0`보다 작거나 세로 줄 수 이상인지 봅니다. 하나라도 맞으면 맵 밖이라 `false`입니다.
- C# 과정 Chapter 04의 단락 평가 덕분에, 범위 검사가 `map[y, x]`보다 **앞에** 있으면 맵 밖 좌표로 칸을 읽는 일이 생기지 않습니다.
- 벽이 아니면 모두 `true`입니다. 금화 `$`, 계단 `>`, 적 `E` 칸도 땅으로는 걸을 수 있는 칸입니다. 적과 부딪치는 일은 적을 움직이는 뒤 장에서 따로 다룹니다.
- `(5, 6)`은 세로가 6줄이라 y 번호 `0`~`5`를 넘어서 맵 밖입니다.

### 03-6 키 입력으로 @ 움직이기

이제 키를 눌러 `@`를 옮깁니다. 흐름은 Chapter 01에서 그린 순서도와 같습니다. 맵을 그리고, 키를 하나 읽고, 키에 따라 가고 싶은 칸을 계산하고, `IsWalkable`이 `true`일 때만 좌표를 바꾼 뒤 다시 그립니다. `Esc`를 누르면 반복을 끝냅니다.

키 하나는 C# 과정 Chapter 24의 `Console.ReadKey(true).Key`로 읽고, 결과는 `ConsoleKey` 값으로 비교합니다. 화살표는 `ConsoleKey.UpArrow` 같은 이름이고, 글자 키는 `ConsoleKey.W`처럼 글자 이름 그대로입니다. 키마다 x와 y가 얼마나 바뀌는지를 `dx`, `dy`에 담습니다. 위로 가면 줄 번호가 줄어드므로 `dy = -1`입니다.

| 키 | dx | dy |
|---|---|---|
| `↑` 또는 `W` | 0 | -1 |
| `↓` 또는 `S` | 0 | 1 |
| `←` 또는 `A` | -1 | 0 |
| `→` 또는 `D` | 1 | 0 |

그릴 때마다 `Console.Clear()`로 화면을 지우면 빈 화면이 잠깐씩 보여 깜빡입니다. 대신 `Console.SetCursorPosition(0, 0)`으로 커서를 왼쪽 위로 돌려 놓고 **같은 자리에 덮어** 그립니다. 맵 크기가 늘 같으므로 이전 그림이 빈틈없이 덮입니다.

03-4와 03-5에서 만든 `LoadMap`, `FindPlayer`, `DrawMap`, `IsWalkable`을 한 `Program` 안에 모읍니다. `DrawMap`에는 맨 첫 줄에 `Console.SetCursorPosition(0, 0);` 한 줄을 넣고, `Main`을 아래로 바꿔 실행하세요. 실행한 뒤 콘솔 창을 클릭하고 방향키로 움직여 봅니다.

```csharp
    static void DrawMap(char[,] map, int px, int py)
    {
        Console.SetCursorPosition(0, 0);
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (x == px && y == py)
                {
                    Console.Write('@');
                }
                else
                {
                    Console.Write(map[y, x]);
                }
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);

        Console.CursorVisible = false;
        Console.Clear();

        while (true)
        {
            DrawMap(map, px, py);
            Console.WriteLine("방향키 또는 WASD로 이동, Esc로 끝내기");

            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                break;
            }

            int dx = 0;
            int dy = 0;
            if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
            if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
            if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
            if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }

            int nx = px + dx;
            int ny = py + dy;
            if (IsWalkable(map, nx, ny))
            {
                px = nx;
                py = ny;
            }
        }

        Console.CursorVisible = true;
    }
```

**예상 출력** (`→` 다섯 번, `↓` 두 번, `←` 한 번 누른 뒤의 화면)

```text
############
#......#...#
#.###..#.$.#
#...#@.E...#
#.$.#....#>#
############
방향키 또는 WASD로 이동, Esc로 끝내기
```

**코드 해석**
- `Console.ReadKey(true)`는 키를 누를 때까지 기다립니다. 키를 누르지 않으면 화면이 그대로 멈춰 있는 **턴제** 방식입니다.
- 키 하나에 `if` 네 개 중 하나만 맞으므로 `dx`, `dy` 중 하나만 바뀝니다. 다른 키를 누르면 둘 다 `0`이라 제자리입니다.
- `nx`, `ny`에 "가고 싶은 칸"을 먼저 계산하고, `IsWalkable`이 `true`일 때만 `px`, `py`에 넣습니다. 벽 쪽 키를 누르면 좌표가 바뀌지 않아 `@`가 그대로 있습니다.
- `DrawMap` 첫 줄의 `SetCursorPosition(0, 0)` 덕분에 매번 같은 자리에 덮어 그립니다. `Console.CursorVisible = false`로 깜빡이는 커서를 숨기고, 끝날 때 되돌립니다.

### 03-7 바뀐 칸만 다시 그리기

03-6은 한 칸 움직일 때마다 72칸 전부를 다시 찍습니다. 맵이 가로 80칸, 세로 25줄이면 2000칸입니다. 그런데 실제로 바뀐 칸은 **떠난 칸**과 **도착한 칸** 두 개뿐입니다. C# 과정 Chapter 24의 뱀 게임처럼 맵은 처음에 한 번만 그리고, 이후에는 두 칸만 다시 찍으면 일이 훨씬 줄어듭니다. Chapter 02의 말로 하면, 칸 수에 비례하던 O(n) 그리기가 늘 두 칸인 O(1) 그리기가 됩니다.

떠난 칸에는 `map[py, px]`의 지형 글자를 다시 찍습니다. 맵 배열에는 땅 모양만 들어 있으므로, 플레이어가 지나간 자리가 바닥이든 금화든 원래 글자로 돌아옵니다. 03-4에서 `@`를 맵에서 빼 둔 덕분입니다.

03-6 코드에서 `LoadMap`, `FindPlayer`, `IsWalkable`은 그대로 두고, `DrawMap`을 지운 뒤 아래 두 메서드와 `Main`으로 바꿔 실행해 보세요.

```csharp
    static void Put(int x, int y, char c)
    {
        Console.SetCursorPosition(x, y);
        Console.Write(c);
    }

    static void DrawAll(char[,] map)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                Put(x, y, map[y, x]);
            }
        }
    }

    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);
        int height = map.GetLength(0);

        Console.CursorVisible = false;
        Console.Clear();
        DrawAll(map);
        Put(px, py, '@');

        int moves = 0;
        while (true)
        {
            Console.SetCursorPosition(0, height);
            Console.Write($"이동 {moves}번  위치 ({px}, {py})  발밑 {map[py, px]}   ");

            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                break;
            }

            int dx = 0;
            int dy = 0;
            if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
            if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
            if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
            if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }

            int nx = px + dx;
            int ny = py + dy;
            if (IsWalkable(map, nx, ny))
            {
                Put(px, py, map[py, px]);
                px = nx;
                py = ny;
                Put(px, py, '@');
                moves++;
            }
        }

        Console.SetCursorPosition(0, height + 1);
        Console.CursorVisible = true;
    }
```

**예상 출력** (03-6과 같은 키를 누른 뒤의 화면)

```text
############
#......#...#
#.###..#.$.#
#...#@.E...#
#.$.#....#>#
############
이동 8번  위치 (5, 3)  발밑 .
```

**코드 해석**
- `Put`은 C# 과정 Chapter 24에서 쓴 것과 같은 메서드입니다. 커서를 `(x, y)`로 옮기고 글자 하나를 찍습니다.
- `DrawAll`은 반복 **밖**에서 한 번만 부릅니다. 반복 안에서는 `Put`을 두 번만 부릅니다.
- `Put(px, py, map[py, px]);`가 떠난 칸을 지형으로 되돌리고, 좌표를 바꾼 뒤 `Put(px, py, '@');`가 새 칸에 `@`를 찍습니다. 순서를 바꾸면 새 칸에 `@`를 찍었다가 바로 지형으로 덮어 버립니다.
- 맵 아래 `height`번째 줄에 상태를 출력합니다. 글자 수가 줄어들 때 앞 글자가 남지 않도록 끝에 공백을 몇 칸 붙였습니다.

두 방법을 비교하면 다음과 같습니다.

| 방법 | 한 번 움직일 때 찍는 칸 | 장점 | 주의할 점 |
|---|---|---|---|
| 전체 다시 그리기 | 맵 전체 | 코드가 단순하고, 무엇이 바뀌든 화면이 맞다 | 맵이 크면 느리다. `Clear`를 쓰면 깜빡인다 |
| 바뀐 칸만 그리기 | 2칸 | 맵이 커도 빠르다 | 바뀐 칸을 빠뜨리면 화면에 흔적이 남는다 |

> **Unity에서는** 칸으로 된 2D 맵을 **Tilemap**으로 만듭니다. 칸 좌표는 `Vector3Int`로 다루고, `tilemap.GetTile(좌표)`로 이 장의 `map[y, x]`처럼 칸을 읽고 `SetTile`로 바꿉니다. 다만 Unity 좌표는 y가 **위로** 갈수록 커져서, 콘솔과 위아래가 반대입니다. 그리기는 Unity가 알아서 해 주므로 03-7처럼 바뀐 칸을 직접 다시 찍을 필요는 없습니다.

## 연습문제

### 1. 금화 세기

03-3의 `map`에서 금화 `$`가 몇 개인지 세고, 각 금화의 좌표를 출력하세요. 입력은 없고 본문의 12×6 맵을 그대로 씁니다. `GetLength(0)`, `GetLength(1)`로 두 겹 `for`를 돌고, `map[y, x] == '$'`로 판정합니다. y 줄을 바깥 반복에 둡니다.

```text
금화 (9, 2)
금화 (2, 4)
모두 2개
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static char[,] LoadMap(string[] lines)
    {
        int height = lines.Length;
        int width = lines[0].Length;
        char[,] map = new char[height, width];

        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                map[y, x] = lines[y][x];
            }
        }
        return map;
    }

    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);

        int count = 0;
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '$')
                {
                    Console.WriteLine($"금화 ({x}, {y})");
                    count++;
                }
            }
        }
        Console.WriteLine($"모두 {count}개");
    }
}
```

y를 바깥 반복에 두면 위 줄부터 찾으므로 `(9, 2)`가 먼저 나옵니다.

</details>

### 2. 금화 줍기

03-7의 게임에 금화 줍기를 더하세요. `@`가 `$` 칸에 도착하면 그 칸을 `.`으로 바꾸고 금화 수를 1 올려 상태 줄에 함께 보여 줍니다. 입력은 방향키 또는 WASD이고, 콘솔 창을 클릭한 뒤 누릅니다. 좌표를 바꾼 **뒤** `map[py, px] == '$'`를 검사합니다. 맵 배열을 바꾸므로 떠날 때 다시 찍는 글자도 자연히 `.`이 됩니다.

아래는 가장 짧은 길로 두 금화를 모두 주운 뒤의 상태 줄입니다. 이동 횟수는 지나간 길에 따라 다릅니다.

```text
이동 26번  위치 (2, 4)  발밑 .  금화 2
```

<details><summary>정답</summary>

03-7 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);
        int height = map.GetLength(0);

        Console.CursorVisible = false;
        Console.Clear();
        DrawAll(map);
        Put(px, py, '@');

        int moves = 0;
        int gold = 0;
        while (true)
        {
            Console.SetCursorPosition(0, height);
            Console.Write($"이동 {moves}번  위치 ({px}, {py})  발밑 {map[py, px]}  금화 {gold}   ");

            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                break;
            }

            int dx = 0;
            int dy = 0;
            if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
            if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
            if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
            if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }

            int nx = px + dx;
            int ny = py + dy;
            if (IsWalkable(map, nx, ny))
            {
                Put(px, py, map[py, px]);
                px = nx;
                py = ny;
                Put(px, py, '@');
                moves++;

                if (map[py, px] == '$')
                {
                    map[py, px] = '.';
                    gold++;
                }
            }
        }

        Console.SetCursorPosition(0, height + 1);
        Console.CursorVisible = true;
    }
```

`gold`를 반복 밖에서 `0`으로 만들고, 이동한 뒤 발밑이 `$`면 맵 칸을 `.`으로 바꾸고 `gold`를 1 올립니다. 상태 줄 끝에 `금화 {gold}`를 덧붙였습니다.

</details>

### 3. 계단에 도착하면 끝내기

03-7의 게임에서 `@`가 계단 `>`에 도착하면 반복을 끝내고 맵 아래에 `계단에 도착했습니다`를 출력하세요. 입력은 방향키 또는 WASD입니다. `IsWalkable`은 고치지 않고, 이동한 뒤 `map[py, px] == '>'`이면 `break`합니다. `Esc`로 끝냈을 때는 이 글을 출력하지 않습니다.

```text
계단에 도착했습니다
```

<details><summary>정답</summary>

03-7 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "############",
            "#@.....#...#",
            "#.###..#.$.#",
            "#...#..E...#",
            "#.$.#....#>#",
            "############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);
        int height = map.GetLength(0);

        Console.CursorVisible = false;
        Console.Clear();
        DrawAll(map);
        Put(px, py, '@');

        int moves = 0;
        bool arrived = false;
        while (true)
        {
            Console.SetCursorPosition(0, height);
            Console.Write($"이동 {moves}번  위치 ({px}, {py})  발밑 {map[py, px]}   ");

            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                break;
            }

            int dx = 0;
            int dy = 0;
            if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
            if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
            if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
            if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }

            int nx = px + dx;
            int ny = py + dy;
            if (IsWalkable(map, nx, ny))
            {
                Put(px, py, map[py, px]);
                px = nx;
                py = ny;
                Put(px, py, '@');
                moves++;

                if (map[py, px] == '>')
                {
                    arrived = true;
                    break;
                }
            }
        }

        Console.SetCursorPosition(0, height + 1);
        if (arrived)
        {
            Console.WriteLine("계단에 도착했습니다");
        }
        Console.CursorVisible = true;
    }
```

`break`는 반복만 끝내므로, `Esc`로 끝났는지 계단에 도착해 끝났는지를 `bool` 변수 `arrived`에 적어 둡니다. 반복 밖에서 커서를 맵 아래로 옮긴 뒤 `arrived`가 `true`일 때만 출력합니다.

</details>

---

[<< 이전 문서](./22-binary-search-sort.md) / [다음 문서 >>](./04-vector2-struct.md)

[상위 문서로 돌아가기](./README.md)
