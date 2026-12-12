# Chapter 20 재귀로 플러드 필

## 학습 목표
- 그림판 채우기 도구가 하는 일을 격자 맵에서 4방향 재귀로 구현할 수 있다.
- 방문 표시로 같은 칸을 두 번 처리하지 않게 만들 수 있다.
- 플러드 필을 되풀이해 연결된 방의 개수와 크기를 셀 수 있다.
- 재귀가 너무 깊어지는 맵에서 `Stack<Cell>`로 같은 일을 하게 바꿀 수 있다.

## 본문

### 20-1 그림판의 채우기 도구

그림판에서 페인트통 도구를 고르고 한 곳을 누르면, 그 자리와 **이어져 있는 같은 색** 영역이 한 번에 새 색으로 바뀝니다. 선으로 막힌 바깥은 그대로입니다. 그림 한 장은 아주 작은 점들이 바둑판처럼 놓인 것이므로, Chapter 03의 격자 맵에서 같은 일을 생각할 수 있습니다.

격자에서 "이어져 있다"는 Chapter 13에서 쓴 **이웃 4칸**, 곧 위·아래·왼쪽·오른쪽으로 붙어 있다는 뜻입니다. 대각선은 이어진 것으로 보지 않습니다. 그러면 채우기 규칙을 이렇게 말할 수 있습니다. "이 칸이 바꿀 색이면 새 색으로 칠하고, 이웃 4칸에게 같은 일을 시킨다." 칸 하나를 처리하는 규칙 안에 같은 규칙이 다시 나오므로 Chapter 19의 재귀로 그대로 옮길 수 있습니다.

이렇게 시작 칸에서 이어진 같은 칸을 물이 번지듯 모두 찾아 처리하는 방법을 **플러드 필**이라고 합니다. 플러드는 물이 넘친다는 뜻이고, 필은 채운다는 뜻입니다. 이 장에서 쓸 맵은 아래와 같습니다. `#`은 벽, `.`은 바닥이고 Chapter 03의 약속 그대로 `map[y, x]`로 읽습니다.

```text
##########
#....#...#
#....#...#
######.###
#..#.....#
##########
```

왼쪽 위 방, 오른쪽에서 아래로 꺾이는 방, 왼쪽 아래 작은 방까지 바닥 덩어리가 세 개입니다. 세 덩어리는 벽으로 갈라져 있어서 한 덩어리를 채워도 다른 덩어리에는 번지지 않아야 합니다.

### 20-2 4방향 재귀로 칠하기

`Fill(map, x, y, from, to)`는 `(x, y)` 칸이 `from` 글자이면 `to` 글자로 바꾸고 이웃 4칸에 자기 자신을 다시 부릅니다. 종료 조건은 두 가지입니다. 맵 밖이면 멈추고, `from` 글자가 아니면 멈춥니다. 벽이거나 이미 칠한 칸이 여기서 걸러집니다.

아래를 실행해 왼쪽 위 방만 `~`로 바뀌는지 확인해 보세요.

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

    static void PrintMap(char[,] map)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                Console.Write(map[y, x]);
            }
            Console.WriteLine();
        }
    }

    static void Fill(char[,] map, int x, int y, char from, char to)
    {
        if (x < 0 || y < 0 || x >= map.GetLength(1) || y >= map.GetLength(0))
        {
            return;
        }
        if (map[y, x] != from)
        {
            return;
        }

        map[y, x] = to;
        Fill(map, x, y - 1, from, to);
        Fill(map, x, y + 1, from, to);
        Fill(map, x - 1, y, from, to);
        Fill(map, x + 1, y, from, to);
    }

    static void Main()
    {
        string[] lines =
        {
            "##########",
            "#....#...#",
            "#....#...#",
            "######.###",
            "#..#.....#",
            "##########"
        };
        char[,] map = LoadMap(lines);

        Fill(map, 1, 1, '.', '~');
        PrintMap(map);
    }
}
```

**예상 출력**

```text
##########
#~~~~#...#
#~~~~#...#
######.###
#..#.....#
##########
```

**코드 해석**
- `LoadMap`은 Chapter 03에서 만든 그대로이고, `PrintMap`은 Chapter 03의 `DrawMap`에서 플레이어를 덧그리는 부분만 뺐습니다. `GetLength(0)`이 세로 줄 수, `GetLength(1)`이 가로 칸 수입니다.
- `Fill`의 첫 `if`는 맵 밖, 둘째 `if`는 `from`이 아닌 칸에서 멈추는 종료 조건입니다.
- `map[y, x] = to;`로 칠한 다음 위, 아래, 왼쪽, 오른쪽 순서로 재귀 호출합니다. 왼쪽 위 방은 벽으로 둘러싸여 있어 다른 방으로 번지지 않았습니다.
- 이웃 순서는 Chapter 13의 방향 배열 `DirX`, `DirY`와 같은 위, 아래, 왼쪽, 오른쪽입니다. 방향 배열과 `for`로 써도 되지만, 재귀 호출이 네 번 일어난다는 것이 잘 보이도록 네 줄로 적었습니다.

### 20-3 방문 표시

이번에는 방의 **크기**만 알고 싶습니다. 게임 맵을 `~`로 바꿔 버리면 안 되므로 글자는 그대로 두고 칸 수만 세려고 합니다. 그런데 `Fill`에서 `map[y, x] = to;` 줄을 빼면 문제가 생깁니다. `(1, 1)`이 오른쪽 `(2, 1)`을 부르고, `(2, 1)`은 다시 왼쪽 `(1, 1)`을 부릅니다. 둘이 서로를 끝없이 부르다가 Chapter 19-8의 스택 오버플로로 끝납니다.

20-2가 무사했던 이유는 칠한 칸이 `from`이 아니게 되어 다시 들어가지 않았기 때문입니다. 칠하기가 "이미 처리했다"는 표시 역할을 한 것입니다. 맵을 건드리지 않으려면 그 표시를 따로 둡니다. 맵과 같은 크기의 `bool[,] visited` 배열을 만들고, 처리한 칸을 `true`로 바꿉니다. 이것을 **방문 표시**라고 하고, Chapter 13의 BFS에서 쓴 방문 표시와 같은 생각입니다.

같은 이유로 20-2의 `Fill`에 `from`과 `to`를 같은 글자로 넘기면 칠해도 `from` 그대로라 끝나지 않습니다. 칠하기로 방문을 표시할 때는 두 글자가 달라야 합니다.

아래를 실행해 두 방의 크기가 나오고 맵은 그대로인지 확인해 보세요.

```csharp
using System;

class Program
{
    static char[,] LoadMap(string[] lines)
    {
        char[,] map = new char[lines.Length, lines[0].Length];
        for (int y = 0; y < lines.Length; y++)
        {
            for (int x = 0; x < lines[0].Length; x++)
            {
                map[y, x] = lines[y][x];
            }
        }
        return map;
    }

    static int CountRoom(char[,] map, bool[,] visited, int x, int y)
    {
        if (x < 0 || y < 0 || x >= map.GetLength(1) || y >= map.GetLength(0))
        {
            return 0;
        }
        if (map[y, x] != '.' || visited[y, x])
        {
            return 0;
        }

        visited[y, x] = true;
        return 1
            + CountRoom(map, visited, x, y - 1)
            + CountRoom(map, visited, x, y + 1)
            + CountRoom(map, visited, x - 1, y)
            + CountRoom(map, visited, x + 1, y);
    }

    static void Main()
    {
        string[] lines =
        {
            "##########",
            "#....#...#",
            "#....#...#",
            "######.###",
            "#..#.....#",
            "##########"
        };
        char[,] map = LoadMap(lines);
        bool[,] visited = new bool[map.GetLength(0), map.GetLength(1)];

        Console.WriteLine($"(1, 1)이 있는 방: {CountRoom(map, visited, 1, 1)}칸");
        Console.WriteLine($"(6, 1)이 있는 방: {CountRoom(map, visited, 6, 1)}칸");
        Console.WriteLine($"맵 (1, 1) 글자: {map[1, 1]}");
    }
}
```

**예상 출력**

```text
(1, 1)이 있는 방: 8칸
(6, 1)이 있는 방: 12칸
맵 (1, 1) 글자: .
```

**코드 해석**
- `new bool[세로, 가로]`의 칸은 처음에 모두 `false`입니다. 아직 아무 칸도 방문하지 않았다는 뜻입니다.
- `visited[y, x]`가 `true`인 칸은 둘째 `if`에서 0을 돌려주고 멈춥니다. 그래서 서로 부르기가 한 번에서 끝납니다.
- `return 1 + …`은 "이 칸 하나 더하기 이웃 네 방향에서 센 칸 수"입니다. 이미 센 칸과 벽은 0을 돌려주므로 합계는 방 크기가 됩니다.
- 맵의 글자는 바꾸지 않았으므로 `map[1, 1]`은 여전히 `.`입니다.

### 20-4 연결된 방 개수 세기

던전을 자동으로 만들면 벽에 막혀 갈 수 없는 방이 생기기도 합니다. 플레이어가 계단까지 갈 수 있는지 확인하려면 바닥 덩어리가 몇 개인지 알아야 합니다. Chapter 15에서는 BFS로 같은 질문에 답했습니다. 이번에는 플러드 필로 답해 봅시다.

방법은 맵의 모든 칸을 차례로 보면서, **아직 방문하지 않은 바닥**을 만나면 방을 하나 새로 찾은 것으로 세고 그 자리에서 `CountRoom`을 부르는 것입니다. `CountRoom`이 그 방의 모든 칸에 방문 표시를 남기므로, 같은 방의 다른 칸은 다시 세지 않습니다. 20-3 코드에서 `Main`만 바뀝니다. 전체를 다시 적었으니 그대로 실행해 보세요.

```csharp
using System;

class Program
{
    static char[,] LoadMap(string[] lines)
    {
        char[,] map = new char[lines.Length, lines[0].Length];
        for (int y = 0; y < lines.Length; y++)
        {
            for (int x = 0; x < lines[0].Length; x++)
            {
                map[y, x] = lines[y][x];
            }
        }
        return map;
    }

    static int CountRoom(char[,] map, bool[,] visited, int x, int y)
    {
        if (x < 0 || y < 0 || x >= map.GetLength(1) || y >= map.GetLength(0))
        {
            return 0;
        }
        if (map[y, x] != '.' || visited[y, x])
        {
            return 0;
        }

        visited[y, x] = true;
        return 1
            + CountRoom(map, visited, x, y - 1)
            + CountRoom(map, visited, x, y + 1)
            + CountRoom(map, visited, x - 1, y)
            + CountRoom(map, visited, x + 1, y);
    }

    static void Main()
    {
        string[] lines =
        {
            "##########",
            "#....#...#",
            "#....#...#",
            "######.###",
            "#..#.....#",
            "##########"
        };
        char[,] map = LoadMap(lines);
        bool[,] visited = new bool[map.GetLength(0), map.GetLength(1)];
        int rooms = 0;

        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '.' && !visited[y, x])
                {
                    rooms++;
                    int size = CountRoom(map, visited, x, y);
                    Console.WriteLine($"방 {rooms}: ({x}, {y})에서 시작, {size}칸");
                }
            }
        }

        Console.WriteLine($"방 개수: {rooms}");
    }
}
```

**예상 출력**

```text
방 1: (1, 1)에서 시작, 8칸
방 2: (6, 1)에서 시작, 12칸
방 3: (1, 4)에서 시작, 2칸
방 개수: 3
```

**코드 해석**
- 바깥 `for`가 `y`, 안쪽 `for`가 `x`이므로 맵을 윗줄부터 왼쪽에서 오른쪽으로 훑습니다.
- `map[y, x] == '.' && !visited[y, x]`는 "바닥인데 아직 어느 방에도 속하지 않은 칸"입니다. 이 칸을 만날 때마다 새 방입니다.
- `(2, 1)`이나 `(7, 2)` 같은 칸은 앞에서 부른 `CountRoom`이 이미 방문 표시를 남겨 다시 세지 않습니다.
- 방 개수가 1이 아니면 서로 갈 수 없는 구역이 있다는 뜻입니다. 던전 생성기는 이때 벽을 뚫거나 맵을 다시 만듭니다.

### 20-5 재귀가 너무 깊을 때

지금까지의 맵은 작았습니다. 벽이 하나도 없는 넓은 들판을 칠하면 어떻게 될까요? `Fill`은 위쪽부터 부르므로 한 방향으로 계속 들어가며 거의 모든 칸이 호출 스택에 쌓입니다. 가로세로 1000칸이면 칸이 100만 개이고, 들판을 지그재그로 한 번에 훑으며 내려가므로 쌓이는 호출도 100만 개에 이릅니다. Chapter 19-8의 `Sum(1000000)`과 같은 상황입니다.

아래를 실행하면 50칸 들판은 칠해지고, 1000칸 들판에서 프로그램이 멈춥니다.

```csharp
using System;

class Program
{
    static int painted = 0;

    static char[,] MakeOpenMap(int size)
    {
        char[,] map = new char[size, size];
        for (int y = 0; y < size; y++)
        {
            for (int x = 0; x < size; x++)
            {
                map[y, x] = '.';
            }
        }
        return map;
    }

    static void Fill(char[,] map, int x, int y, char from, char to)
    {
        if (x < 0 || y < 0 || x >= map.GetLength(1) || y >= map.GetLength(0))
        {
            return;
        }
        if (map[y, x] != from)
        {
            return;
        }

        map[y, x] = to;
        painted++;
        Fill(map, x, y - 1, from, to);
        Fill(map, x, y + 1, from, to);
        Fill(map, x - 1, y, from, to);
        Fill(map, x + 1, y, from, to);
    }

    static void Main()
    {
        Fill(MakeOpenMap(50), 0, 0, '.', '~');
        Console.WriteLine($"50칸 들판: {painted}칸 칠함");

        painted = 0;
        Fill(MakeOpenMap(1000), 0, 0, '.', '~');
        Console.WriteLine($"1000칸 들판: {painted}칸 칠함");
    }
}
```

**예상 출력**

```text
50칸 들판: 2500칸 칠함
Stack overflow.
Repeated 16070 times:
--------------------------------
   at Program.Fill(Char[,], Int32, Int32, Char, Char)
--------------------------------
   at Program.Main()
```

**코드 해석**
- `MakeOpenMap(size)`는 벽 없이 모두 `.`인 정사각형 맵을 만듭니다.
- 50칸 들판은 2500칸이라 호출이 쌓여도 공간이 남습니다.
- 1000칸 들판에서 `Stack overflow.`가 나고 마지막 줄은 찍히지 않습니다. `Repeated` 뒤의 숫자는 PC마다 다릅니다. 맵을 직접 만들어 크기가 정해진 퍼즐은 괜찮지만, 자동으로 만드는 큰 맵에서는 재귀 플러드 필을 믿을 수 없습니다.

### 20-6 재귀를 Stack으로 바꾸기

재귀 플러드 필에서 호출 스택이 맡던 일은 "아직 처리하지 않은 칸 기억하기"입니다. 이 일을 C# Chapter 25의 `Stack`에 직접 맡기면 됩니다. `Stack<Cell>`에 넣은 칸은 호출 스택이 아니라 넉넉한 별도 공간에 저장되므로 칸이 100만 개여도 넘치지 않습니다. 칸 좌표는 Chapter 12에서 만든 `struct Cell`에 담습니다.

순서는 이렇습니다. 시작 칸을 스택에 넣습니다. 스택이 빌 때까지 하나를 꺼내, 맵 밖이거나 `from`이 아니면 건너뛰고, 맞으면 칠한 뒤 이웃 4칸을 스택에 넣습니다. 재귀 호출 한 번이 `Push` 한 번으로, 종료 조건의 `return`이 `continue`로 바뀌었을 뿐입니다. 아래를 실행해 1000칸 들판도 끝까지 칠해지는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

struct Cell
{
    public int X;
    public int Y;

    public Cell(int x, int y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static char[,] MakeOpenMap(int size)
    {
        char[,] map = new char[size, size];
        for (int y = 0; y < size; y++)
        {
            for (int x = 0; x < size; x++)
            {
                map[y, x] = '.';
            }
        }
        return map;
    }

    static int FillWithStack(char[,] map, int startX, int startY, char from, char to)
    {
        int painted = 0;
        Stack<Cell> stack = new Stack<Cell>();
        stack.Push(new Cell(startX, startY));

        while (stack.Count > 0)
        {
            Cell c = stack.Pop();

            if (c.X < 0 || c.Y < 0 || c.X >= map.GetLength(1) || c.Y >= map.GetLength(0))
            {
                continue;
            }
            if (map[c.Y, c.X] != from)
            {
                continue;
            }

            map[c.Y, c.X] = to;
            painted++;
            stack.Push(new Cell(c.X, c.Y - 1));
            stack.Push(new Cell(c.X, c.Y + 1));
            stack.Push(new Cell(c.X - 1, c.Y));
            stack.Push(new Cell(c.X + 1, c.Y));
        }
        return painted;
    }

    static void Main()
    {
        int painted = FillWithStack(MakeOpenMap(1000), 0, 0, '.', '~');
        Console.WriteLine($"1000칸 들판: {painted}칸 칠함");
    }
}
```

**예상 출력**

```text
1000칸 들판: 1000000칸 칠함
```

**코드 해석**
- `stack.Push(new Cell(startX, startY))`로 시작 칸 하나를 넣고 `while`을 시작합니다.
- `Cell c = stack.Pop();`은 가장 나중에 넣은 칸을 꺼냅니다. 맵 밖이거나 `from`이 아니면 `continue`로 다음 칸으로 넘어갑니다.
- 칠한 뒤 이웃 4칸을 `Push`합니다. 이웃이 벽이거나 이미 칠한 칸이어도 일단 넣고, 꺼낼 때 걸러 냅니다.
- 같은 칸이 여러 번 들어갈 수 있지만, 두 번째로 꺼낼 때는 이미 `to`로 바뀌어 있어 `continue`로 넘어갑니다.

이 코드의 `Stack`을 `Queue`로, `Push`를 `Enqueue`로, `Pop`을 `Dequeue`로 바꾸면 Chapter 13의 BFS와 같은 모양이 됩니다. 칠해지는 칸은 똑같고, 퍼지는 **순서**만 다릅니다.

| 방식 | 처리할 칸을 기억하는 곳 | 퍼지는 모양 | 깊이 제한 |
|---|---|---|---|
| 재귀 | 호출 스택 | 한 방향으로 끝까지 갔다가 돌아옴 | 있음. 큰 맵에서 스택 오버플로 |
| `Stack<Cell>` | 직접 만든 스택 | 재귀와 비슷하게 한쪽으로 깊이 들어감 | 사실상 없음 |
| `Queue<Cell>` | 직접 만든 큐 | 시작 칸에서 한 겹씩 고르게 퍼짐 | 사실상 없음 |

> **Unity에서는** 2D 타일맵을 다루는 `Tilemap`에 `FloodFill(위치, 타일)` 메서드가 있어 에디터의 채우기 도구와 같은 일을 합니다. 이 장처럼 직접 만든 플러드 필은 칠하기보다 판정에 더 자주 씁니다. "플레이어와 같은 방에 있는 적을 모두 깨우기", "자동 생성한 던전의 바닥이 모두 이어졌는지 확인하기" 같은 일입니다.

플러드 필에서 칸을 처리하는 순서가 "깊이 먼저"인지 "넓이 먼저"인지는 Chapter 25의 DFS와 BFS에서 다시 정리합니다.

## 연습문제

### 1. 오른쪽 방만 칠하기

아래 맵에서 `(4, 2)` 칸부터 `.`을 `o`로 칠한 맵을 출력하세요. 입력은 없고, 맵은 코드에 `string[]`로 적습니다. 20-2의 `LoadMap`, `PrintMap`, `Fill`을 그대로 사용합니다.

```text
#######
#..#..#
#..#..#
#######
```

```text
#######
#..#oo#
#..#oo#
#######
```

<details><summary>정답</summary>

`Main`에서 `Fill(map, 4, 2, '.', 'o');` 후 `PrintMap(map);`을 부릅니다. 가운데 `#` 줄에 막혀 왼쪽 방은 그대로 남습니다.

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

    static void PrintMap(char[,] map)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                Console.Write(map[y, x]);
            }
            Console.WriteLine();
        }
    }

    static void Fill(char[,] map, int x, int y, char from, char to)
    {
        if (x < 0 || y < 0 || x >= map.GetLength(1) || y >= map.GetLength(0))
        {
            return;
        }
        if (map[y, x] != from)
        {
            return;
        }

        map[y, x] = to;
        Fill(map, x, y - 1, from, to);
        Fill(map, x, y + 1, from, to);
        Fill(map, x - 1, y, from, to);
        Fill(map, x + 1, y, from, to);
    }

    static void Main()
    {
        string[] lines =
        {
            "#######",
            "#..#..#",
            "#..#..#",
            "#######"
        };
        char[,] map = LoadMap(lines);

        Fill(map, 4, 2, '.', 'o');
        PrintMap(map);
    }
}
```

</details>

### 2. 방마다 다른 글자로 칠하기

20-1의 맵에서 바닥 덩어리마다 다른 글자로 칠하세요. 처음 찾은 방은 `A`, 다음은 `B`, 그다음은 `C`입니다. 입력은 없습니다. `char[] labels = { 'A', 'B', 'C' };`를 두고, 20-4처럼 맵을 훑다가 `.`을 만나면 `Fill(map, x, y, '.', labels[rooms])` 후 `rooms++` 합니다. `visited` 배열은 쓰지 않습니다.

```text
##########
#AAAA#BBB#
#AAAA#BBB#
######B###
#CC#BBBBB#
##########
```

<details><summary>정답</summary>

이미 칠한 방은 `.`이 아니므로 다시 만나도 건너뜁니다. 칠하기가 방문 표시를 대신합니다. `LoadMap`, `PrintMap`, `Fill`은 문제 1과 같고 `Main`만 바뀝니다.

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

    static void PrintMap(char[,] map)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                Console.Write(map[y, x]);
            }
            Console.WriteLine();
        }
    }

    static void Fill(char[,] map, int x, int y, char from, char to)
    {
        if (x < 0 || y < 0 || x >= map.GetLength(1) || y >= map.GetLength(0))
        {
            return;
        }
        if (map[y, x] != from)
        {
            return;
        }

        map[y, x] = to;
        Fill(map, x, y - 1, from, to);
        Fill(map, x, y + 1, from, to);
        Fill(map, x - 1, y, from, to);
        Fill(map, x + 1, y, from, to);
    }

    static void Main()
    {
        string[] lines =
        {
            "##########",
            "#....#...#",
            "#....#...#",
            "######.###",
            "#..#.....#",
            "##########"
        };
        char[,] map = LoadMap(lines);
        char[] labels = { 'A', 'B', 'C' };
        int rooms = 0;

        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '.')
                {
                    Fill(map, x, y, '.', labels[rooms]);
                    rooms++;
                }
            }
        }

        PrintMap(map);
    }
}
```

</details>

### 3. 섬 세기

`~`는 바다, `.`는 땅입니다. 아래 맵에서 섬의 개수와 가장 큰 섬의 칸 수를 출력하세요. 입력은 없습니다. 재귀를 쓰지 말고 20-6의 `FillWithStack`으로 칠하며 칸 수를 받습니다. 맵 밖 검사를 빠뜨리지 않습니다.

```text
~~~~~~~~
~..~~~.~
~.~~~...
~~~..~~~
~~~...~.
```

```text
섬 개수: 4
가장 큰 섬: 5칸
```

<details><summary>정답</summary>

땅 `.`을 만날 때마다 섬을 하나 세고, `FillWithStack`으로 그 섬을 `#`으로 칠하며 칸 수를 받습니다. 오른쪽 끝 `(7, 2)`, `(7, 4)` 같은 칸은 이웃이 맵 밖이므로 맵 밖 검사가 꼭 필요합니다.

```csharp
using System;
using System.Collections.Generic;

struct Cell
{
    public int X;
    public int Y;

    public Cell(int x, int y)
    {
        X = x;
        Y = y;
    }
}

class Program
{
    static char[,] LoadMap(string[] lines)
    {
        char[,] map = new char[lines.Length, lines[0].Length];
        for (int y = 0; y < lines.Length; y++)
        {
            for (int x = 0; x < lines[0].Length; x++)
            {
                map[y, x] = lines[y][x];
            }
        }
        return map;
    }

    static int FillWithStack(char[,] map, int startX, int startY, char from, char to)
    {
        int painted = 0;
        Stack<Cell> stack = new Stack<Cell>();
        stack.Push(new Cell(startX, startY));

        while (stack.Count > 0)
        {
            Cell c = stack.Pop();

            if (c.X < 0 || c.Y < 0 || c.X >= map.GetLength(1) || c.Y >= map.GetLength(0))
            {
                continue;
            }
            if (map[c.Y, c.X] != from)
            {
                continue;
            }

            map[c.Y, c.X] = to;
            painted++;
            stack.Push(new Cell(c.X, c.Y - 1));
            stack.Push(new Cell(c.X, c.Y + 1));
            stack.Push(new Cell(c.X - 1, c.Y));
            stack.Push(new Cell(c.X + 1, c.Y));
        }
        return painted;
    }

    static void Main()
    {
        string[] lines =
        {
            "~~~~~~~~",
            "~..~~~.~",
            "~.~~~...",
            "~~~..~~~",
            "~~~...~."
        };
        char[,] map = LoadMap(lines);
        int islands = 0;
        int biggest = 0;

        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '.')
                {
                    islands++;
                    int size = FillWithStack(map, x, y, '.', '#');
                    if (size > biggest)
                    {
                        biggest = size;
                    }
                }
            }
        }

        Console.WriteLine($"섬 개수: {islands}");
        Console.WriteLine($"가장 큰 섬: {biggest}칸");
    }
}
```

</details>

---

[<< 이전 문서](./16-mini-roguelike.md) / [다음 문서 >>](./23-stack-queue.md)

[상위 문서로 돌아가기](./README.md)
