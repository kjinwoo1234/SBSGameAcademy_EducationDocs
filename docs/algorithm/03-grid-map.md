# Chapter 03 2차원 배열로 만드는 미로

## 학습 목표
- 글자로 그린 미로를 `char[,]` 2차원 배열로 옮기고, `map[y, x]`로 원하는 칸을 읽고 바꿀 수 있다.
- 맵 글자 약속에 따라 미로를 한 칸에 두 글자 폭으로 화면에 출력하고, 플레이어 `@`를 따로 그릴 수 있다.
- `IsWalkable`로 범위 밖과 벽을 막아, 키 입력으로 `@`를 움직여 도착 칸 `G`까지 갈 수 있다.
- `Console.ReadKey(true).Key`로 키 하나를 읽고, `Console.Clear()`로 화면을 지운 뒤 맵 전체를 다시 그릴 수 있다.

## 본문

### 03-1 맵을 글자로 그리기

미로 찾기처럼 칸으로 된 게임은 맵을 **격자**로 생각합니다. 바둑판처럼 가로줄과 세로줄로 나뉜 칸마다 벽인지, 지나갈 수 있는 길인지, 무엇이 놓였는지가 정해져 있습니다. 이 격자를 코드에 가장 쉽게 적는 방법은 **한 줄을 문자열 하나로** 그리는 것입니다. 문자열 여러 줄을 C# 과정 Chapter 07의 배열에 담으면 `string[]`이 됩니다.

칸마다 무엇을 뜻하는지 글자로 약속합니다. 이 과정의 맵은 끝까지 아래 약속을 씁니다.

| 글자 | 뜻 |
|---|---|
| `#` | 벽. 지나갈 수 없다 |
| 공백 한 칸 | 길 |
| `@` | 플레이어. 미로의 출발 칸에 서 있다 |
| `G` | 도착 |

`@`에서 출발해 벽을 피해 `G`까지 가는 것이 미로 찾기입니다. 아래 코드의 가로 15칸, 세로 9줄짜리 미로를 **기본 미로**라고 부르고, 뒤 장에서도 맵이 필요하면 이 미로를 그대로 씁니다. 아래를 실행해 미로가 그림 그대로 출력되는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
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
###############
#@  #         #
# # # ##### # #
# #   #   # # #
# ##### # # # #
#       # #   #
# ####### ### #
#         #  G#
###############
```

**코드 해석**
- `string[] lines = { … };`는 문자열 아홉 개를 담은 배열입니다. 한 문자열이 미로의 한 줄입니다.
- 줄마다 글자 수를 똑같이 맞춰야 격자가 됩니다. 이 미로는 모든 줄이 15글자입니다. 길은 공백이라 눈에 보이지 않으므로, 줄을 적을 때 공백 수를 세어 15글자를 맞춥니다.
- `foreach`로 한 줄씩 꺼내 `WriteLine`으로 출력합니다.

### 03-2 x와 y로 한 글자 꺼내기

맵의 한 칸을 가리키려면 숫자 두 개가 필요합니다. **x**는 왼쪽에서 몇 번째 **열**인지, **y**는 위에서 몇 번째 **줄**인지입니다. 둘 다 `0`부터 세고, x는 오른쪽으로 갈수록, y는 **아래로** 갈수록 커집니다. 콘솔 화면도 위 줄부터 아래로 출력되므로 y가 아래로 커지는 쪽이 자연스럽습니다.

문자열은 글자가 한 줄로 늘어선 것이라 배열처럼 `[번호]`로 글자 하나를 꺼낼 수 있습니다. `"#@  #"[1]`은 두 번째 글자 `'@'`이고, 꺼낸 값의 자료형은 `char`입니다. `.Length`는 글자 수입니다. 그래서 맵에서 `(x, y)` 칸의 글자는 **y번째 줄을 먼저 고르고, 그 줄에서 x번째 글자**를 꺼내 `lines[y][x]`로 씁니다.

아래를 실행해 좌표마다 어떤 글자가 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        int height = lines.Length;
        int width = lines[0].Length;
        Console.WriteLine($"가로 {width}칸, 세로 {height}줄");

        Console.WriteLine($"(1, 1): {lines[1][1]}");
        Console.WriteLine($"(4, 1): {lines[1][4]}");
        Console.WriteLine($"(13, 7): {lines[7][13]}");
    }
}
```

**예상 출력**

```text
가로 15칸, 세로 9줄
(1, 1): @
(4, 1): #
(13, 7): G
```

**코드 해석**
- `lines.Length`는 배열의 칸 수, 즉 줄 수 `9`입니다. 이것이 맵의 세로 크기입니다.
- `lines[0].Length`는 첫 줄 문자열의 글자 수 `15`입니다. 이것이 가로 크기입니다.
- `lines[7][13]`은 여덟째 줄 `"#         #  G#"`의 열넷째 글자 `G`입니다. 좌표로는 `(13, 7)`입니다. 대괄호 순서가 **y 먼저, x 나중**인 점을 꼭 기억하세요.

### 03-3 2차원 배열로 옮기기

`lines`로 읽기는 되지만 **바꾸기**는 안 됩니다. 막힌 벽을 뚫어 새 길을 내려면 그 칸을 공백으로 바꿔야 하는데, `lines[1][4] = ' ';`라고 쓰면 컴파일 오류 **CS0200**이 납니다. C#의 문자열은 한번 만들면 안의 글자를 고칠 수 없게 정해져 있기 때문입니다.

그래서 맵을 칸마다 고칠 수 있는 **2차원 배열**로 옮깁니다. C# 과정 Chapter 07에서 `int[,]`로 배운 2차원 배열입니다. 이번에는 글자를 담으므로 `char[,]`입니다.

| 사용형 | 뜻 |
|---|---|
| `char[,] map = new char[height, width];` | 세로 `height`줄, 가로 `width`칸짜리 글자 격자를 만든다. 쉼표 하나가 "칸 번호가 두 개"라는 표시 |
| `map[y, x]` | y줄 x칸의 글자. 읽기와 바꾸기 모두 된다 |
| `map.GetLength(0)` | 첫째 번호의 개수, 즉 세로 줄 수 |
| `map.GetLength(1)` | 둘째 번호의 개수, 즉 가로 칸 수 |

2차원 배열에 `.Length`를 쓰면 가로와 세로를 곱한 **전체 칸 수**가 나옵니다. 가로와 세로를 따로 알아야 하므로 `GetLength`를 씁니다.

아래를 실행해 `string[]`을 `char[,]`로 옮긴 뒤, 벽 한 칸을 길로 바꿔 보세요. 공백은 출력해도 보이지 않으므로 글자 양옆에 대괄호를 붙여 출력합니다.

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
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);
        Console.WriteLine($"세로 {map.GetLength(0)}, 가로 {map.GetLength(1)}");

        Console.WriteLine($"바꾸기 전 (4, 1): [{map[1, 4]}]");
        map[1, 4] = ' ';
        Console.WriteLine($"바꾼 뒤 (4, 1): [{map[1, 4]}]");
    }
}
```

**예상 출력**

```text
세로 9, 가로 15
바꾸기 전 (4, 1): [#]
바꾼 뒤 (4, 1): [ ]
```

**코드 해석**
- `LoadMap`은 바깥 `for`로 줄 `y`를, 안쪽 `for`로 칸 `x`를 돌며 `lines[y][x]`를 `map[y, x]`에 한 글자씩 옮깁니다.
- 2차원 배열은 `map[y, x]`처럼 **대괄호 하나 안에 쉼표**로 두 번호를 씁니다. `lines[y][x]`와 모양이 다르지만 순서는 똑같이 y 먼저입니다.
- `map[1, 4] = ' ';`처럼 칸을 바꿀 수 있습니다. `(4, 1)`은 `@` 오른쪽 길을 막고 있던 벽이고, 이 칸이 길이 되면 `@`가 있는 줄이 오른쪽 끝까지 한 줄로 뚫립니다.

### 03-4 플레이어 찾기와 맵 출력

**한 칸을 두 글자 폭으로 그리기**

03-1에서는 문자열을 그대로 출력해 한 칸이 한 글자였습니다. 그런데 콘솔 글자는 가로보다 세로가 깁니다. 한 칸을 한 글자로 찍으면 칸이 세로로 긴 직사각형이 되어 미로 전체가 가로로 찌그러지고, 벽 사이에 낀 좁은 길이 눈에 잘 들어오지 않습니다. 그래서 화면에 그릴 때는 **한 칸을 두 글자 폭**으로 찍습니다. 벽 `#`은 `##`로, 나머지 칸은 그 글자 뒤에 공백 하나를 붙여 찍습니다.

같은 미로를 두 방법으로 찍은 모양입니다. 위가 한 칸에 한 글자, 아래가 한 칸에 두 글자 폭입니다.

```text
###############
#@  #         #
# # # ##### # #
# #   #   # # #
# ##### # # # #
#       # #   #
# ####### ### #
#         #  G#
###############
```

```text
##############################
##@     ##                  ##
##  ##  ##  ##########  ##  ##
##  ##      ##      ##  ##  ##
##  ##########  ##  ##  ##  ##
##              ##  ##      ##
##  ##############  ######  ##
##                  ##    G ##
##############################
```

아래쪽은 칸이 정사각형에 가까워져 벽과 길의 폭이 같아 보이고, 길이 어디로 이어지는지 따라가기 쉽습니다. 맵 배열은 그대로 한 칸에 한 글자를 담고, **화면에 찍을 때만** 두 글자로 늘립니다. 그래서 좌표 `(x, y)`와 `map[y, x]`는 달라지지 않습니다.

이 일을 하는 메서드 `DrawMap`을 만듭니다. 03-3 코드에서 `LoadMap`은 그대로 두고, `DrawMap`을 `Program` 안에 추가한 뒤 `Main`을 바꿔 실행해 보세요.

```csharp
    static void DrawMap(char[,] map)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                char c = map[y, x];
                if (c == '#')
                {
                    Console.Write("##");
                }
                else
                {
                    Console.Write(c);
                    Console.Write(' ');
                }
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);
        DrawMap(map);
    }
```

**예상 출력**

```text
##############################
##@     ##                  ##
##  ##  ##  ##########  ##  ##
##  ##      ##      ##  ##  ##
##  ##########  ##  ##  ##  ##
##              ##  ##      ##
##  ##############  ######  ##
##                  ##    G ##
##############################
```

**코드 해석**
- `DrawMap`은 줄마다 칸을 `Console.Write`로 이어 찍고, 한 줄이 끝나면 `WriteLine()`으로 줄을 바꿉니다.
- 칸의 글자를 `c`에 꺼내, 벽이면 `"##"` 두 글자를 찍습니다. 벽이 아니면 `c`를 찍고 공백 `' '`를 하나 더 찍습니다. 어느 쪽이든 한 칸에 두 글자가 나갑니다.
- 길은 공백이므로 공백 두 개가 찍히고, `@`와 `G`는 `@ `, `G `처럼 뒤에 공백이 붙습니다.
- 가로 15칸이 화면에서는 30글자가 됩니다. 세로 줄 수는 9줄 그대로입니다.

**플레이어를 좌표로 따로 두기**

맵 그림 안의 `@`는 "플레이어가 처음 서 있는 곳", 곧 미로의 출발 칸이라는 표시입니다. 그런데 플레이어는 움직이므로, 맵 배열 안에 `@`를 계속 두면 움직일 때마다 지난 칸을 무엇으로 되돌릴지 따로 기억해야 합니다. 그래서 맵을 읽을 때 `@`를 찾아 **좌표만 변수 `px`, `py`에 적어 두고, 그 칸은 길 `' '`로 바꿉니다**. 맵 배열에는 벽, 길, 도착 칸처럼 미로의 모양만 남고, `@`는 그릴 때 그 좌표에 덧그립니다.

`FindPlayer`를 추가하고, `DrawMap`은 플레이어 좌표 `px`, `py`를 함께 받도록 아래처럼 고친 뒤 `Main`을 바꿔 실행해 보세요.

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
                    map[y, x] = ' ';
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
                char c = map[y, x];
                if (x == px && y == py)
                {
                    c = '@';
                }

                if (c == '#')
                {
                    Console.Write("##");
                }
                else
                {
                    Console.Write(c);
                    Console.Write(' ');
                }
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);

        int px;
        int py;
        FindPlayer(map, out px, out py);
        Console.WriteLine($"플레이어 위치: ({px}, {py}), 그 칸의 글자: [{map[py, px]}]");

        px = 3;
        py = 3;
        DrawMap(map, px, py);
    }
```

**예상 출력**

```text
플레이어 위치: (1, 1), 그 칸의 글자: [ ]
##############################
##      ##                  ##
##  ##  ##  ##########  ##  ##
##  ##@     ##      ##  ##  ##
##  ##########  ##  ##  ##  ##
##              ##  ##      ##
##  ##############  ######  ##
##                  ##    G ##
##############################
```

**코드 해석**
- `FindPlayer`는 C# 과정 Chapter 08의 `out`으로 좌표 두 개를 돌려줍니다. `@`를 찾으면 좌표를 적고 그 칸을 길 `' '`로 바꿉니다. 그래서 `map[py, px]`를 출력하면 대괄호 사이에 공백이 나옵니다.
- 고친 `DrawMap`은 지금 칸이 `(px, py)`면 `c`를 맵 글자 대신 `'@'`로 바꿉니다. 그 뒤 두 글자 폭으로 찍는 부분은 그대로입니다.
- `px = 3; py = 3;`으로 좌표만 바꿨더니 `@`가 `(3, 3)`에 그려지고, 원래 자리 `(1, 1)`은 길로 보입니다. 맵 배열은 전혀 고치지 않았습니다. 이것이 `@`를 좌표로 따로 두는 이유입니다.

### 03-5 갈 수 있는 칸인지 묻기: IsWalkable

`@`를 움직이기 전에 "그 칸으로 가도 되나?"를 먼저 물어야 합니다. 안 되는 경우는 두 가지입니다. 하나는 **벽** `#`이고, 다른 하나는 **맵 밖**입니다. 맵 밖 좌표로 `map[y, x]`를 읽으면 C# 과정 Chapter 07에서 본 `IndexOutOfRangeException`이 나서 프로그램이 멈춥니다. 그래서 범위 검사를 **먼저** 하고, 범위 안일 때만 칸을 읽습니다.

이 질문을 메서드 하나로 만들어 둡니다. 이름은 "걸을 수 있는가"라는 뜻의 `IsWalkable`이고, 뒤 장의 길 찾기도 이 메서드를 그대로 씁니다. 03-4 코드의 `LoadMap` 아래에 추가하고 `Main`을 바꿔 실행해 보세요.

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
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);

        Console.WriteLine($"(2, 1) 길: {IsWalkable(map, 2, 1)}");
        Console.WriteLine($"(0, 1) 벽: {IsWalkable(map, 0, 1)}");
        Console.WriteLine($"(13, 7) 도착: {IsWalkable(map, 13, 7)}");
        Console.WriteLine($"(-1, 3) 왼쪽 밖: {IsWalkable(map, -1, 3)}");
        Console.WriteLine($"(5, 9) 아래쪽 밖: {IsWalkable(map, 5, 9)}");
    }
```

**예상 출력**

```text
(2, 1) 길: True
(0, 1) 벽: False
(13, 7) 도착: True
(-1, 3) 왼쪽 밖: False
(5, 9) 아래쪽 밖: False
```

**코드 해석**
- 첫 `if`는 x가 `0`보다 작거나 가로 칸 수 이상인지, y가 `0`보다 작거나 세로 줄 수 이상인지 봅니다. 하나라도 맞으면 맵 밖이라 `false`입니다.
- C# 과정 Chapter 04의 단락 평가 덕분에, 범위 검사가 `map[y, x]`보다 **앞에** 있으면 맵 밖 좌표로 칸을 읽는 일이 생기지 않습니다.
- 벽이 아니면 모두 `true`입니다. 도착 칸 `G`도 벽이 아니므로 걸어 들어갈 수 있습니다.
- `(5, 9)`는 세로가 9줄이라 y 번호 `0`부터 `8`까지를 넘어서 맵 밖입니다.

### 03-6 키 입력으로 @ 움직이기

이제 키를 눌러 `@`를 옮깁니다. 흐름은 Chapter 01에서 그린 순서도와 같습니다. 화면을 지우고 맵을 그리고, 키를 하나 읽고, 키에 따라 가고 싶은 칸을 계산하고, `IsWalkable`이 `true`일 때만 좌표를 바꿉니다. 그리고 다시 처음으로 돌아가 화면을 지우고 그립니다. `Esc`를 누르면 반복을 끝냅니다.

여기에 필요한 콘솔 기능은 두 가지입니다. 키 하나를 읽는 `Console.ReadKey`와 화면을 지우는 `Console.Clear`입니다. 하나씩 따로 실행해 봅니다.

**키 하나 읽기: `Console.ReadKey(true).Key`**

`Console.ReadLine()`은 사용자가 글자를 치고 `Enter`를 누를 때까지 기다렸다가 친 글자 전체를 문자열로 돌려줍니다. 게임에서 한 칸 움직일 때마다 `Enter`까지 누르게 하면 불편합니다. `Console.ReadKey`는 **키 하나**를 누르는 순간 바로 돌아옵니다. `Enter`가 필요 없고, 방향키처럼 글자가 아닌 키도 읽을 수 있습니다.

- `Console.ReadKey(true)`의 `true`는 누른 키의 글자를 화면에 찍지 말라는 뜻입니다. `false`를 넣거나 비워 두면 누른 글자가 화면에 그대로 찍혀 맵 옆에 남습니다.
- 뒤에 `.Key`를 붙이면 **어떤 키를 눌렀는지**만 꺼냅니다. 그 값의 자료형이 `ConsoleKey`입니다.
- **`ConsoleKey`**는 키보드의 키마다 이름을 붙여 둔 목록입니다. `ConsoleKey.UpArrow`, `ConsoleKey.W`, `ConsoleKey.Escape`처럼 점 뒤에 키 이름을 적어 값 하나를 가리키고, `==`로 비교합니다. 이런 이름 목록을 직접 만드는 문법은 C# 과정 Chapter 14 enum에서 다룹니다.

새 프로젝트에 아래를 넣고 실행한 뒤, 콘솔 창을 클릭하고 `↑`, `W`, 소문자 `a`, `Esc`를 차례로 눌러 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("아무 키나 누르세요. Esc를 누르면 끝납니다.");
        while (true)
        {
            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                break;
            }
            Console.WriteLine($"누른 키: {key}");
        }
        Console.WriteLine("끝");
    }
}
```

**예상 출력**

```text
아무 키나 누르세요. Esc를 누르면 끝납니다.
누른 키: UpArrow
누른 키: W
누른 키: A
끝
```

**코드 해석**
- `Console.ReadKey(true)`는 키를 누를 때까지 기다립니다. 키를 누르지 않으면 프로그램이 그 줄에서 멈춰 있습니다. 그래서 이 장의 게임은 키 하나에 한 턴씩 진행되는 **턴제**입니다.
- `ConsoleKey` 값을 `$"{key}"`로 출력하면 키 이름이 글자로 나옵니다.
- 소문자 `a`를 눌러도 `A`가 나옵니다. `ConsoleKey`는 **어떤 글자**인지가 아니라 **키보드의 어느 키**인지를 알려 주므로, 대소문자를 따로 나누지 않습니다. 그래서 `ConsoleKey.W` 하나로 `w`와 `W`를 모두 잡을 수 있습니다.
- 화면에 `↑`나 `W`가 따로 찍히지 않은 것은 `ReadKey`에 `true`를 넣었기 때문입니다.

**화면 지우기: `Console.Clear()`**

`Console.Clear()`는 콘솔 창에 출력된 글자를 모두 지우고, 다음 출력이 **맨 왼쪽 위**부터 시작되게 합니다. 아래를 실행하고 키 하나를 눌러 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("첫 화면입니다.");
        Console.WriteLine("아무 키나 누르면 지워집니다.");
        Console.ReadKey(true);

        Console.Clear();
        Console.WriteLine("화면을 지우고 새로 썼습니다.");
    }
}
```

**예상 출력** (키를 누른 뒤의 화면)

```text
화면을 지우고 새로 썼습니다.
```

**코드 해석**
- 키를 누르기 전에는 두 줄이 보이다가, 누른 뒤에는 두 줄이 사라지고 새 줄 하나만 맨 위에 남습니다.
- `Console.ReadKey(true);`처럼 결과를 받지 않고 부르면 "아무 키나 누를 때까지 기다리기"로만 씁니다.

`Console.Clear()`가 필요한 이유는 출력이 늘 **아래로 이어지기** 때문입니다. 지우지 않고 맵을 다시 출력하면 새 맵이 이전 맵 아래에 붙어서, 한 번 움직일 때마다 맵이 하나씩 쌓입니다. 그래서 키 하나를 처리할 때마다 **화면을 지우고 맵 전체를 처음부터 다시 출력**합니다.

**맵에서 움직이기**

키마다 x와 y가 얼마나 바뀌는지를 `dx`, `dy`에 담습니다. 위로 가면 줄 번호가 줄어드므로 `dy = -1`입니다.

| 키 | dx | dy |
|---|---|---|
| `↑` 또는 `W` | 0 | -1 |
| `↓` 또는 `S` | 0 | 1 |
| `←` 또는 `A` | -1 | 0 |
| `→` 또는 `D` | 1 | 0 |

03-3부터 03-5까지 만든 `LoadMap`, `FindPlayer`, `DrawMap`, `IsWalkable`을 한 `Program` 안에 모읍니다. `DrawMap`은 좌표를 함께 받는 쪽을 쓰고, 맨 첫 줄에 `Console.Clear();` 한 줄을 넣어, 부를 때마다 화면을 지우고 맵 전체를 다시 그리게 합니다. `Main`은 아래로 바꿔 실행하세요. 실행한 뒤 콘솔 창을 클릭하고 방향키로 움직여 봅니다.

```csharp
    static void DrawMap(char[,] map, int px, int py)
    {
        Console.Clear();
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                char c = map[y, x];
                if (x == px && y == py)
                {
                    c = '@';
                }

                if (c == '#')
                {
                    Console.Write("##");
                }
                else
                {
                    Console.Write(c);
                    Console.Write(' ');
                }
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);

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
    }
```

**예상 출력** (`→` 두 번, `↓` 두 번, `→` 두 번, `↑` 두 번 누른 뒤의 화면)

```text
##############################
##      ##@                 ##
##  ##  ##  ##########  ##  ##
##  ##      ##      ##  ##  ##
##  ##########  ##  ##  ##  ##
##              ##  ##      ##
##  ##############  ######  ##
##                  ##    G ##
##############################
방향키 또는 WASD로 이동, Esc로 끝내기
```

**코드 해석**
- 반복 한 바퀴가 한 턴입니다. 그리기, 키 읽기, 이동 순서로 돌고, 다음 바퀴의 `DrawMap`이 첫 줄의 `Console.Clear()`로 이전 화면을 지운 뒤 맵 전체를 다시 그립니다.
- 키 하나에 `if` 네 개 중 하나만 맞으므로 `dx`, `dy` 중 하나만 바뀝니다. 다른 키를 누르면 둘 다 `0`이라 제자리입니다.
- `nx`, `ny`에 "가고 싶은 칸"을 먼저 계산하고, `IsWalkable`이 `true`일 때만 `px`, `py`에 넣습니다. 벽 쪽 키를 누르면 좌표가 바뀌지 않아 `@`가 그대로 있습니다. 출발 칸에서 바로 `→`를 네 번 누르면 `(3, 1)`에서 벽 `(4, 1)`에 막혀 두 번만 움직입니다.
- `DrawMap`의 `Console.Clear();` 줄을 지우고 실행하면 키를 누를 때마다 맵이 아래로 하나씩 쌓입니다. 직접 지워 보고 차이를 확인해 보세요.

### 03-7 이동 횟수와 발밑 보여 주기

맵 아래에 지금 상태를 한 줄로 보여 주면 게임을 확인하기 쉽습니다. 몇 번 움직였는지, 지금 좌표가 어디인지, 플레이어가 서 있는 칸의 글자가 무엇인지 출력합니다.

발밑 글자는 `map[py, px]`로 읽습니다. 03-4에서 `@`를 맵 배열에서 빼고 길 `' '`로 바꿔 두었으므로, 맵 배열에는 미로의 모양만 들어 있습니다. 그래서 `@`가 길 위에 있으면 `map[py, px]`는 `' '`이고, 도착 칸 위에 있으면 `'G'`입니다. 공백이 보이도록 대괄호 사이에 넣어 출력합니다.

03-6 코드에서 `Main`만 아래로 바꿔 실행해 보세요. `DrawMap`은 03-6에서 `Console.Clear();`를 넣은 것을 그대로 씁니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);

        int moves = 0;
        while (true)
        {
            DrawMap(map, px, py);
            Console.WriteLine($"이동 {moves}번  위치 ({px}, {py})  발밑 [{map[py, px]}]");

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
                moves++;
            }
        }
    }
```

**예상 출력** (03-6과 같은 키를 누른 뒤의 화면)

```text
##############################
##      ##@                 ##
##  ##  ##  ##########  ##  ##
##  ##      ##      ##  ##  ##
##  ##########  ##  ##  ##  ##
##              ##  ##      ##
##  ##############  ######  ##
##                  ##    G ##
##############################
이동 8번  위치 (5, 1)  발밑 [ ]
```

**코드 해석**
- `moves`는 반복 **밖**에서 `0`으로 만들고, 실제로 좌표가 바뀐 때만 1 올립니다. 벽에 막힌 키는 세지 않습니다.
- 상태 줄은 `DrawMap` 바로 뒤에 출력하므로 늘 맵 아래 줄에 나옵니다. `DrawMap`이 화면을 매번 지우고 다시 쓰므로 이전 상태 줄이 남지 않습니다.
- `(13, 7)` 도착 칸으로 가면 상태 줄이 `발밑 [G]`로 바뀝니다. 화면에는 `@`가 덮여 `G`가 보이지 않아도, 맵 배열에는 `G`가 그대로 있다는 뜻입니다.

> **Unity에서는** 칸으로 된 2D 맵을 **Tilemap**으로 만듭니다. 칸 좌표는 `Vector3Int`로 다루고, `tilemap.GetTile(좌표)`로 이 장의 `map[y, x]`처럼 칸을 읽고 `SetTile`로 바꿉니다. 다만 Unity 좌표는 y가 **위로** 갈수록 커져서, 콘솔과 위아래가 반대입니다. 그리기는 Unity가 알아서 해 주므로 03-6의 `DrawMap`처럼 화면을 지우고 직접 다시 출력할 필요는 없습니다.

## 연습문제

### 1. 벽과 길 세기

03-3의 `map`에서 벽 `#`이 몇 칸이고 길 `' '`이 몇 칸인지 세어 출력하고, 마지막 줄에 전체 칸 수를 출력하세요. 입력은 없고 본문의 15×9 미로를 그대로 씁니다. `GetLength(0)`, `GetLength(1)`로 두 겹 `for`를 돌며 칸마다 글자를 비교합니다. 전체 칸 수는 `map.Length`로 구합니다.

```text
벽 78칸
길 55칸
전체 135칸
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
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);

        int wall = 0;
        int road = 0;
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '#')
                {
                    wall++;
                }
                else if (map[y, x] == ' ')
                {
                    road++;
                }
            }
        }

        Console.WriteLine($"벽 {wall}칸");
        Console.WriteLine($"길 {road}칸");
        Console.WriteLine($"전체 {map.Length}칸");
    }
}
```

벽과 길을 더하면 133칸으로 전체보다 2칸 적습니다. 남은 두 칸은 `@`와 `G`입니다. 두 칸도 걸을 수 있는 칸이므로, 걸을 수 있는 칸은 모두 57칸입니다.

</details>

### 2. 도착 칸 찾기

03-4의 `FindPlayer`로 출발 칸을 찾고, 같은 방법으로 도착 칸 `G`의 좌표를 찾아 출력하세요. 마지막 줄에는 도착 칸이 출발 칸에서 가로와 세로로 몇 칸 떨어져 있는지 출력합니다. 입력은 없습니다. `G`는 맵 배열에서 지우지 않습니다.

```text
출발 (1, 1)
도착 (13, 7)
가로로 12칸, 세로로 6칸 떨어져 있습니다
```

<details><summary>정답</summary>

03-4 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);

        int px;
        int py;
        FindPlayer(map, out px, out py);

        int gx = 0;
        int gy = 0;
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == 'G')
                {
                    gx = x;
                    gy = y;
                }
            }
        }

        Console.WriteLine($"출발 ({px}, {py})");
        Console.WriteLine($"도착 ({gx}, {gy})");
        Console.WriteLine($"가로로 {gx - px}칸, 세로로 {gy - py}칸 떨어져 있습니다");
    }
```

`G`를 찾는 두 겹 반복은 `FindPlayer`와 같고, 찾은 칸을 길로 바꾸는 줄만 없습니다. 가로 12칸과 세로 6칸을 더한 18걸음은 벽이 하나도 없을 때의 거리입니다. 미로에서는 벽을 돌아가야 하므로 실제로 걷는 걸음 수는 이보다 많습니다.

</details>

### 3. 지나간 길 표시하기

03-7의 게임에서 `@`가 떠난 칸에 `*`를 남겨, 지나온 길이 화면에 보이게 하세요. 입력은 방향키 또는 WASD이고, 콘솔 창을 클릭한 뒤 누릅니다. 좌표를 바꾸기 **전에** 지금 서 있는 칸 `map[py, px]`가 길 `' '`이면 `'*'`로 바꿉니다. 맵 배열을 바꾸므로 다음 턴에 화면을 다시 그리면 그 칸에 `*`가 나옵니다.

아래는 `→` 두 번, `↓` 두 번, `→` 두 번, `↑` 두 번 누른 뒤의 화면입니다.

```text
##############################
##* * * ##@                 ##
##  ##* ##* ##########  ##  ##
##  ##* * * ##      ##  ##  ##
##  ##########  ##  ##  ##  ##
##              ##  ##      ##
##  ##############  ######  ##
##                  ##    G ##
##############################
이동 8번  위치 (5, 1)  발밑 [ ]
```

<details><summary>정답</summary>

03-7 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);

        int moves = 0;
        while (true)
        {
            DrawMap(map, px, py);
            Console.WriteLine($"이동 {moves}번  위치 ({px}, {py})  발밑 [{map[py, px]}]");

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
                if (map[py, px] == ' ')
                {
                    map[py, px] = '*';
                }

                px = nx;
                py = ny;
                moves++;
            }
        }
    }
```

이동이 허락된 뒤, `px`와 `py`를 바꾸기 전에 떠나는 칸을 `'*'`로 바꿉니다. `*`는 벽이 아니므로 `IsWalkable`은 그대로 `true`를 돌려주고, 지나간 길로 되돌아갈 수 있습니다. 되돌아가 `*` 위에 서면 상태 줄이 `발밑 [*]`로 바뀝니다. 길일 때만 바꾸므로 `G` 칸을 지나가도 `G`는 지워지지 않습니다.

</details>

### 4. 도착하면 끝내기

03-7의 게임에서 `@`가 도착 칸 `G`에 닿으면 반복을 끝내고, 화면을 지운 뒤 마지막 맵과 움직인 횟수를 출력하세요. 입력은 방향키 또는 WASD입니다. `IsWalkable`은 고치지 않고, 이동한 뒤 `map[py, px] == 'G'`이면 `break`합니다. `Esc`로 끝냈을 때는 이 글을 출력하지 않습니다.

아래는 가장 짧은 길로 도착했을 때의 화면입니다. 움직인 횟수는 지나간 길에 따라 다릅니다.

```text
##############################
##      ##                  ##
##  ##  ##  ##########  ##  ##
##  ##      ##      ##  ##  ##
##  ##########  ##  ##  ##  ##
##              ##  ##      ##
##  ##############  ######  ##
##                  ##    @ ##
##############################
22번 움직여 도착했습니다
```

<details><summary>정답</summary>

03-7 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### ### #",
            "#         #  G#",
            "###############"
        };

        char[,] map = LoadMap(lines);
        int px;
        int py;
        FindPlayer(map, out px, out py);

        int moves = 0;
        bool arrived = false;
        while (true)
        {
            DrawMap(map, px, py);
            Console.WriteLine($"이동 {moves}번  위치 ({px}, {py})  발밑 [{map[py, px]}]");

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
                moves++;

                if (map[py, px] == 'G')
                {
                    arrived = true;
                    break;
                }
            }
        }

        if (arrived)
        {
            DrawMap(map, px, py);
            Console.WriteLine($"{moves}번 움직여 도착했습니다");
        }
    }
```

`break`는 반복만 끝내므로, `Esc`로 끝났는지 도착해서 끝났는지를 `bool` 변수 `arrived`에 적어 둡니다. 도착하자마자 반복을 빠져나오면 화면에는 아직 한 칸 전의 맵이 남아 있으므로, 반복 밖에서 `DrawMap`을 한 번 더 불러 화면을 지우고 `@`가 도착 칸 위에 선 맵을 그린 뒤 글을 출력합니다. 가장 짧은 길은 22걸음이고, 그 가운데 하나가 `→` 두 번, `↓` 두 번, `→` 두 번, `↑` 두 번, `→` 여덟 번, `↓` 여섯 번입니다. 출발 칸에서 아래로 내려가는 길은 한 바퀴 돌아 제자리로 이어질 뿐 도착 칸으로는 이어지지 않습니다.

</details>

---

[<< 이전 문서](./02-time-complexity.md) / [다음 문서 >>](./04-math-basics.md)

[상위 문서로 돌아가기](./README.md)
