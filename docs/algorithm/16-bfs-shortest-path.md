# Chapter 16 BFS로 최단 경로 찾기

## 학습 목표
- 격자에서 한 칸의 이웃 4칸을 방향 배열로 구하고, 방문 표시로 같은 칸을 두 번 넣지 않을 수 있다.
- `Queue`로 시작 칸에서 한 겹씩 퍼지는 BFS를 만들고, 거리 배열에 칸마다 최단 걸음 수를 적을 수 있다.
- 부모 배열로 도착 칸에서 시작 칸까지 경로를 되짚어, 미로의 최단 경로를 맵에 찍을 수 있다.

## 본문

### 16-1 격자에서 이웃 4칸

미로의 출발 칸에서 도착 칸까지 가는 가장 짧은 길을 찾고 싶습니다. 사람은 미로 그림을 보고 "벽을 돌아서 이쪽으로" 하고 한눈에 찾지만, 컴퓨터는 칸 하나씩만 볼 수 있습니다. 그래서 "한 칸에서 한 걸음에 갈 수 있는 칸은 어디인가"부터 정해야 합니다. 이 과정에서는 대각선 없이 위, 아래, 왼쪽, 오른쪽 네 칸으로만 움직입니다. 이 네 칸을 그 칸의 **이웃**이라고 부릅니다.

Chapter 03의 키 입력 표에서 위는 `dy = -1`, 왼쪽은 `dx = -1`이었습니다. 네 방향을 `if` 네 개로 쓰는 대신, `dx` 값 넷과 `dy` 값 넷을 **같은 순서로** 배열 두 개에 담아 두면 반복문 하나로 이웃을 모두 돌 수 있습니다. 이것을 **방향 배열**이라고 합니다. 인덱스 `0`은 위, `1`은 아래, `2`는 왼쪽, `3`은 오른쪽입니다.

| 인덱스 `d` | 방향 | `DirX[d]` | `DirY[d]` |
|---|---|---|---|
| 0 | 위 | 0 | -1 |
| 1 | 아래 | 0 | 1 |
| 2 | 왼쪽 | -1 | 0 |
| 3 | 오른쪽 | 1 | 0 |

방향 배열은 여러 메서드가 함께 쓰므로 `Program` 안, 메서드 밖에 C# Chapter 11의 `static` 필드로 둡니다. `LoadMap`과 `IsWalkable`은 Chapter 03과 같고, `Cell`은 Chapter 15와 같습니다. 아래를 실행해 `(3, 2)` 칸의 이웃 넷 중 갈 수 있는 칸을 확인해 보세요.

```csharp
using System;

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
    static int[] DirX = { 0, 0, -1, 1 };
    static int[] DirY = { -1, 1, 0, 0 };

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
            "#######",
            "#@  # #",
            "# #   #",
            "#   # #",
            "#######"
        };
        char[,] map = LoadMap(lines);

        Cell c = new Cell(3, 2);
        Console.WriteLine($"{c}의 이웃");
        for (int d = 0; d < 4; d++)
        {
            int nx = c.X + DirX[d];
            int ny = c.Y + DirY[d];
            Console.WriteLine($"  ({nx}, {ny}) 갈 수 있나? {IsWalkable(map, nx, ny)}");
        }
    }
}
```

**예상 출력**

```text
(3, 2)의 이웃
  (3, 1) 갈 수 있나? True
  (3, 3) 갈 수 있나? True
  (2, 2) 갈 수 있나? False
  (4, 2) 갈 수 있나? True
```

**코드 해석**
- `static int[] DirX = { 0, 0, -1, 1 };`은 메서드 밖에 있어서 `Program`의 모든 메서드가 쓸 수 있습니다.
- `for (int d = 0; d < 4; d++)`가 네 방향을 돌고, `c.X + DirX[d]`, `c.Y + DirY[d]`가 그 방향 이웃의 좌표입니다.
- 왼쪽 `(2, 2)`는 벽이라 `false`입니다. 이웃을 구한 뒤에는 늘 `IsWalkable`로 걸러 냅니다. 맵 가장자리 칸이라도 `IsWalkable`이 맵 밖을 먼저 막아 주므로 안전합니다.
- 이 장의 작은 미로는 `@` 칸을 길로 바꾸지 않았습니다. `IsWalkable`은 `#`만 막으므로 `@` 칸도 걸을 수 있는 칸으로 봅니다.

### 16-2 방문 표시

Chapter 15-6에서 칸을 꺼낼 때마다 이웃을 큐에 넣었더니 `(1, 1)`이 두 번 들어갔습니다. 걸음 수 제한을 없애면 같은 칸이 계속 다시 들어가 큐가 끝나지 않습니다. 필요한 것은 "이 칸은 이미 큐에 넣었다"는 기록입니다.

맵과 같은 크기의 `bool` 2차원 배열을 하나 만들어, 칸을 큐에 넣을 때 그 칸을 `true`로 바꿉니다. 이 배열을 **방문 표시**라고 합니다. `new bool[height, width]`로 만들면 모든 칸이 `false`에서 시작합니다. 이웃을 넣기 전에 `!visited[y, x]`인지 묻고, 이미 `true`면 넣지 않습니다.

표시는 **큐에 넣는 순간** 합니다. 꺼낼 때 표시하면, 아직 큐 안에서 기다리는 칸을 다른 칸이 또 넣을 수 있기 때문입니다. 아래는 Chapter 15-6의 코드에 방문 표시만 더한 것입니다. 실행해 `(1, 1)`이 한 번만 나오는지 확인해 보세요.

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
    static void Main()
    {
        bool[,] visited = new bool[3, 3];
        Queue<Cell> cells = new Queue<Cell>();
        Queue<int> steps = new Queue<int>();

        cells.Enqueue(new Cell(0, 0));
        steps.Enqueue(0);
        visited[0, 0] = true;

        while (cells.Count > 0)
        {
            Cell c = cells.Dequeue();
            int step = steps.Dequeue();
            Console.WriteLine($"꺼냄 {c} 걸음 {step}");

            if (step < 2)
            {
                Cell right = new Cell(c.X + 1, c.Y);
                if (!visited[right.Y, right.X])
                {
                    visited[right.Y, right.X] = true;
                    cells.Enqueue(right);
                    steps.Enqueue(step + 1);
                }

                Cell down = new Cell(c.X, c.Y + 1);
                if (!visited[down.Y, down.X])
                {
                    visited[down.Y, down.X] = true;
                    cells.Enqueue(down);
                    steps.Enqueue(step + 1);
                }
            }
        }
    }
}
```

**예상 출력**

```text
꺼냄 (0, 0) 걸음 0
꺼냄 (1, 0) 걸음 1
꺼냄 (0, 1) 걸음 1
꺼냄 (2, 0) 걸음 2
꺼냄 (1, 1) 걸음 2
꺼냄 (0, 2) 걸음 2
```

**코드 해석**
- `bool[,] visited = new bool[3, 3];`은 3줄 3칸짜리 표시판입니다. 이 예제는 맵이 없으므로 크기를 직접 정했습니다.
- 시작 칸 `(0, 0)`도 넣는 순간 `visited[0, 0] = true;`로 표시합니다. 빠뜨리면 이웃이 시작 칸을 다시 넣을 수 있습니다.
- `(1, 0)`을 꺼낼 때 아래쪽 `(1, 1)`을 넣고 표시합니다. 이어서 `(0, 1)`을 꺼낼 때 오른쪽도 `(1, 1)`인데, 이미 `true`라서 건너뜁니다.
- 접근 순서는 맵처럼 `visited[y, x]`입니다. `visited[right.Y, right.X]`처럼 Y를 먼저 씁니다.

### 16-3 Queue로 한 겹씩 퍼지기: BFS

이제 걸음 수 제한 없이, 맵의 벽을 피해 네 방향으로 퍼뜨립니다. 규칙은 세 줄입니다. 시작 칸을 큐에 넣고 표시한다. 큐가 빌 때까지 하나 꺼낸다. 꺼낸 칸의 이웃 중 걸을 수 있고 아직 표시 안 된 칸을 표시하고 넣는다.

Chapter 15-6에서 본 대로 큐는 가까운 칸부터 꺼내므로, 이 규칙은 시작 칸에서 1걸음 칸들, 그다음 2걸음 칸들 순서로 **한 겹씩** 넓어집니다. 연못에 돌을 던지면 물결이 동그랗게 퍼지는 것과 같습니다. 이렇게 가까운 곳부터 넓게 훑는 탐색을 **너비 우선 탐색**, 영어 이름의 앞 글자를 따서 **BFS**라고 합니다. Breadth First Search의 줄임말이고, 너비는 "옆으로 넓게"라는 뜻입니다.

16-1 코드의 맨 위에 `using System.Collections.Generic;`을 더하고, `Main`을 아래로 바꿔 실행해 보세요. 걸을 수 있는 12칸이 모두 한 번씩, 시작 칸에서 가까운 순서로 나와야 합니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "#######",
            "#@  # #",
            "# #   #",
            "#   # #",
            "#######"
        };
        char[,] map = LoadMap(lines);
        int height = map.GetLength(0);
        int width = map.GetLength(1);

        bool[,] visited = new bool[height, width];
        Queue<Cell> queue = new Queue<Cell>();

        Cell start = new Cell(1, 1);
        queue.Enqueue(start);
        visited[start.Y, start.X] = true;

        int order = 0;
        while (queue.Count > 0)
        {
            Cell c = queue.Dequeue();
            order++;
            Console.WriteLine($"{order}번째: {c}");

            for (int d = 0; d < 4; d++)
            {
                int nx = c.X + DirX[d];
                int ny = c.Y + DirY[d];
                if (IsWalkable(map, nx, ny) && !visited[ny, nx])
                {
                    visited[ny, nx] = true;
                    queue.Enqueue(new Cell(nx, ny));
                }
            }
        }
    }
```

**예상 출력**

```text
1번째: (1, 1)
2번째: (1, 2)
3번째: (2, 1)
4번째: (1, 3)
5번째: (3, 1)
6번째: (2, 3)
7번째: (3, 2)
8번째: (3, 3)
9번째: (4, 2)
10번째: (5, 2)
11번째: (5, 1)
12번째: (5, 3)
```

**코드 해석**
- `visited`는 맵 크기 `height`, `width`로 만듭니다.
- 이웃 검사 `IsWalkable(map, nx, ny) && !visited[ny, nx]`의 순서가 중요합니다. C# Chapter 04의 단락 평가 덕분에, 맵 밖이면 `IsWalkable`이 `false`로 끝나 `visited[ny, nx]`를 읽지 않습니다. 순서를 바꾸면 맵 밖 좌표로 배열을 읽다가 예외가 납니다.
- 2번째와 3번째는 시작 칸의 이웃이고, 4~5번째는 그 이웃의 이웃입니다. 출력 순서가 시작에서 멀어지는 순서입니다.
- 오른쪽 위 `(5, 1)`은 바로 옆 `(4, 1)`이 벽이라, `(5, 2)`를 거쳐 돌아가야 해서 11번째로 늦게 나옵니다.

### 16-4 거리 배열

순서는 알았지만, 각 칸이 시작에서 **몇 걸음**인지는 아직 모릅니다. Chapter 15-6처럼 걸음 수 큐를 따로 둘 수도 있지만, 더 편한 방법이 있습니다. 맵과 같은 크기의 `int` 2차원 배열에 칸마다 걸음 수를 적는 것입니다. 이 배열을 **거리 배열** `dist`라고 부릅니다.

규칙은 하나입니다. 이웃의 거리는 **지금 꺼낸 칸의 거리 + 1**입니다. 그리고 아직 안 간 칸은 `-1`로 채워 둡니다. 걸음 수는 `0` 이상이므로, `-1`이면 "아직 방문 안 함"이라는 뜻이 됩니다. 그러면 16-3의 `visited` 배열이 따로 필요 없어집니다. `dist[y, x] == -1`이 곧 `!visited[y, x]`입니다.

BFS를 `Bfs` 메서드로 묶고, 거리를 맵 모양으로 찍는 `PrintDistance`도 만듭니다. 넓은 미로에서는 거리가 두 자리 숫자가 되므로, `PrintDistance`는 한 칸을 세 글자 폭으로 찍어 줄을 맞춥니다. 16-3 코드에서 `Main` 위에 아래 두 메서드를 넣고 `Main`을 바꿔 실행해 보세요. 칸마다 찍힌 숫자가 시작 칸에서 손으로 세어 본 걸음 수와 같은지 확인합니다.

```csharp
    static int[,] Bfs(char[,] map, Cell start)
    {
        int height = map.GetLength(0);
        int width = map.GetLength(1);
        int[,] dist = new int[height, width];
        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                dist[y, x] = -1;
            }
        }

        Queue<Cell> queue = new Queue<Cell>();
        queue.Enqueue(start);
        dist[start.Y, start.X] = 0;

        while (queue.Count > 0)
        {
            Cell c = queue.Dequeue();
            for (int d = 0; d < 4; d++)
            {
                int nx = c.X + DirX[d];
                int ny = c.Y + DirY[d];
                if (IsWalkable(map, nx, ny) && dist[ny, nx] == -1)
                {
                    dist[ny, nx] = dist[c.Y, c.X] + 1;
                    queue.Enqueue(new Cell(nx, ny));
                }
            }
        }
        return dist;
    }

    static void PrintDistance(char[,] map, int[,] dist)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '#')
                {
                    Console.Write("###");
                }
                else if (dist[y, x] == -1)
                {
                    Console.Write("?  ");
                }
                else if (dist[y, x] < 10)
                {
                    Console.Write(dist[y, x]);
                    Console.Write("  ");
                }
                else
                {
                    Console.Write(dist[y, x]);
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
            "#######",
            "#@  # #",
            "# #   #",
            "#   # #",
            "#######"
        };
        char[,] map = LoadMap(lines);

        int[,] dist = Bfs(map, new Cell(1, 1));
        PrintDistance(map, dist);
        Console.WriteLine($"(5, 1)까지 {dist[1, 5]}걸음");
    }
```

**예상 출력**

```text
#####################
###0  1  2  ###6  ###
###1  ###3  4  5  ###
###2  3  4  ###6  ###
#####################
(5, 1)까지 6걸음
```

**코드 해석**
- `Bfs`는 처음에 두 겹 반복으로 `dist`의 모든 칸을 `-1`로 채웁니다. `new int[...]`의 기본값 `0`은 "시작 칸과 같은 거리"로 오해되기 때문입니다.
- 시작 칸은 `dist[start.Y, start.X] = 0;`입니다. 이것이 표시이기도 합니다.
- `dist[ny, nx] = dist[c.Y, c.X] + 1;`이 핵심 한 줄입니다. 큐가 가까운 칸부터 꺼내므로, 어떤 칸에 처음 적힌 숫자가 바로 최단 걸음 수입니다. 나중에 더 먼 길로 다시 닿아도 이미 `-1`이 아니라서 덮어쓰지 않습니다.
- `PrintDistance`는 벽은 `###`, 못 간 칸은 `?`, 나머지는 거리 숫자로 찍습니다. 한 자리 숫자 뒤에는 공백 둘, 두 자리 숫자 뒤에는 공백 하나를 붙여 어느 칸이든 세 글자 폭이 됩니다.
- 이 미로에는 `?`가 없습니다. 길이 모두 이어져 있다는 뜻입니다.
- 오른쪽 위 `(5, 1)`이 `6`입니다. 16-3에서 늦게 나온 이유가 숫자로 보입니다.

### 16-5 부모 배열로 경로 되짚기

거리 배열은 "몇 걸음인가"는 알려 주지만 "어느 길로 가는가"는 알려 주지 않습니다. 길을 알려면, 각 칸에 처음 도착했을 때 **어느 칸에서 왔는지**를 적어 두면 됩니다. 이 기록을 **부모**라고 하고, 칸마다 부모 칸을 담는 `Cell` 2차원 배열을 **부모 배열** `parent`라고 합니다.

길은 도착 칸에서 **거꾸로** 따라갑니다. 도착 칸의 부모로 가고, 그 칸의 부모로 가고, 시작 칸에 닿을 때까지 반복합니다. 빵 부스러기를 떨어뜨리며 걸어간 길을 되짚어 오는 것과 같습니다. 거꾸로 따라가며 모은 칸을 C# Chapter 18의 `Insert(0, 값)`으로 목록 **맨 앞**에 넣으면, 다 모았을 때 시작에서 도착 순서가 됩니다.

16-4의 `Bfs`에 매개변수 `Cell[,] parent`를 더하고, 이웃에 거리를 적을 때 부모도 함께 적습니다. 경로를 되짚는 `BuildPath`도 만듭니다. 16-4 코드에서 `Bfs`, `PrintDistance`, `Main`을 지우고 아래로 바꿔 실행해 보세요. 오른쪽 위 `(5, 1)`까지의 길이 나옵니다.

```csharp
    static int[,] Bfs(char[,] map, Cell start, Cell[,] parent)
    {
        int height = map.GetLength(0);
        int width = map.GetLength(1);
        int[,] dist = new int[height, width];
        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                dist[y, x] = -1;
            }
        }

        Queue<Cell> queue = new Queue<Cell>();
        queue.Enqueue(start);
        dist[start.Y, start.X] = 0;
        parent[start.Y, start.X] = start;

        while (queue.Count > 0)
        {
            Cell c = queue.Dequeue();
            for (int d = 0; d < 4; d++)
            {
                int nx = c.X + DirX[d];
                int ny = c.Y + DirY[d];
                if (IsWalkable(map, nx, ny) && dist[ny, nx] == -1)
                {
                    dist[ny, nx] = dist[c.Y, c.X] + 1;
                    parent[ny, nx] = c;
                    queue.Enqueue(new Cell(nx, ny));
                }
            }
        }
        return dist;
    }

    static List<Cell> BuildPath(int[,] dist, Cell[,] parent, Cell start, Cell goal)
    {
        List<Cell> path = new List<Cell>();
        if (dist[goal.Y, goal.X] == -1)
        {
            return path;
        }

        Cell c = goal;
        while (c.X != start.X || c.Y != start.Y)
        {
            path.Insert(0, c);
            c = parent[c.Y, c.X];
        }
        path.Insert(0, start);
        return path;
    }

    static void Main()
    {
        string[] lines =
        {
            "#######",
            "#@  # #",
            "# #   #",
            "#   # #",
            "#######"
        };
        char[,] map = LoadMap(lines);
        Cell start = new Cell(1, 1);
        Cell goal = new Cell(5, 1);

        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];
        int[,] dist = Bfs(map, start, parent);

        Console.WriteLine($"(5, 1)의 부모: {parent[1, 5]}");
        Console.WriteLine($"(5, 2)의 부모: {parent[2, 5]}");

        List<Cell> path = BuildPath(dist, parent, start, goal);
        Console.WriteLine($"경로 {path.Count}칸, {dist[goal.Y, goal.X]}걸음");
        foreach (Cell c in path)
        {
            Console.Write(c + " ");
        }
        Console.WriteLine();
    }
```

**예상 출력**

```text
(5, 1)의 부모: (5, 2)
(5, 2)의 부모: (4, 2)
경로 7칸, 6걸음
(1, 1) (2, 1) (3, 1) (3, 2) (4, 2) (5, 2) (5, 1)
```

**코드 해석**
- `parent`는 `Main`에서 맵 크기로 만들어 `Bfs`에 넘깁니다. 배열은 참조로 넘어가므로 `Bfs`가 채운 내용이 `Main`의 `parent`에 남습니다.
- `parent[ny, nx] = c;`는 "이웃 `(nx, ny)`에는 `c`에서 왔다"는 기록입니다. 시작 칸의 부모는 자기 자신으로 둡니다.
- `(5, 1)`의 부모가 `(5, 2)`, `(5, 2)`의 부모가 `(4, 2)`입니다. 이렇게 거꾸로 따라가면 시작 칸까지 이어집니다.
- `BuildPath`는 먼저 도착 칸의 거리가 `-1`인지 봅니다. 그렇다면 갈 수 없는 칸이므로 빈 목록을 돌려줍니다.
- `while (c.X != start.X || c.Y != start.Y)`는 "아직 시작 칸이 아니면"입니다. X나 Y 중 하나라도 다르면 계속 부모로 갑니다.
- 경로는 시작과 도착을 모두 넣어 7칸이고, 걸음 수는 칸 수보다 하나 적은 `6`입니다.

### 16-6 경로를 맵에 찍기

마지막으로 Chapter 03의 기본 미로에서 출발 칸 `@`부터 도착 칸 `G`까지 최단 경로를 찾아 `*`로 찍습니다. 시작과 도착은 맵 글자에서 찾습니다. 첫 번째로 찾은 칸의 좌표를 `Cell`로 돌려주는 `FindChar`를 만들고, 못 찾으면 맵에 없는 좌표 `(-1, -1)`을 돌려줍니다.

도착 칸으로 가는 길이 아예 없는 미로도 있을 수 있습니다. 그때 `BuildPath`가 빈 목록을 돌려주므로 `path.Count == 0`으로 알아챌 수 있습니다. 길이 열린 미로와 막힌 미로를 모두 시험하도록 찍는 일을 `ShowPath` 메서드로 묶습니다. 맵은 Chapter 03의 `DrawMap`처럼 한 칸을 두 글자 폭으로 찍습니다.

16-5 코드에서 `Main`을 지우고, 아래 세 메서드와 새 `Main`을 넣어 실행해 보세요. 나머지 `Cell`, `DirX`, `DirY`, `LoadMap`, `IsWalkable`, `Bfs`, `BuildPath`는 그대로 둡니다.

```csharp
    static Cell FindChar(char[,] map, char target)
    {
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == target)
                {
                    return new Cell(x, y);
                }
            }
        }
        return new Cell(-1, -1);
    }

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

    static void ShowPath(string[] lines)
    {
        char[,] map = LoadMap(lines);
        Cell start = FindChar(map, '@');
        Cell goal = FindChar(map, 'G');

        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];
        int[,] dist = Bfs(map, start, parent);
        List<Cell> path = BuildPath(dist, parent, start, goal);

        if (path.Count == 0)
        {
            Console.WriteLine("도착 칸까지 가는 길이 없습니다");
            return;
        }

        for (int i = 1; i < path.Count - 1; i++)
        {
            map[path[i].Y, path[i].X] = '*';
        }

        DrawMap(map);
        Console.WriteLine($"도착 칸까지 {dist[goal.Y, goal.X]}걸음");
    }

    static void Main()
    {
        string[] open =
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
        ShowPath(open);
        Console.WriteLine();

        string[] closed =
        {
            "###############",
            "#@  #         #",
            "# # # ##### # #",
            "# #   #   # # #",
            "# ##### # # # #",
            "#       # #   #",
            "# ####### #####",
            "#         #  G#",
            "###############"
        };
        ShowPath(closed);
    }
```

**예상 출력**

```text
##############################
##@ * * ##* * * * * * *     ##
##  ##* ##* ##########* ##  ##
##  ##* * * ##      ##* ##  ##
##  ##########  ##  ##* ##  ##
##              ##  ##* * * ##
##  ##############  ######* ##
##                  ##    G ##
##############################
도착 칸까지 22걸음

도착 칸까지 가는 길이 없습니다
```

**코드 해석**
- 경로의 첫 칸과 마지막 칸은 `@`와 `G`이므로, `for (int i = 1; i < path.Count - 1; i++)`로 그 사이 칸만 `*`로 바꿉니다.
- `DrawMap`은 벽을 `##`로, 나머지 칸은 글자 뒤에 공백 하나를 붙여 찍습니다. 경로 칸도 `* `로 두 글자 폭이 되어 줄이 어긋나지 않습니다.
- 이 예제는 그리기용으로 새로 읽은 `map`을 직접 고칩니다. 게임에서는 맵을 망가뜨리지 않도록 그릴 때만 덧그립니다.
- `*`를 세어 보면 21개이고, 걸음 수는 `22`입니다. `@`와 `G`까지 더한 경로 칸 수는 23이고, 걸음 수는 언제나 경로 칸 수보다 하나 적습니다.
- `(11, 1)`에서 내려가지 않고 `(13, 1)`까지 가서 오른쪽 끝 줄로 내려가는 길도 같은 22걸음입니다. 최단 경로는 여러 개일 수 있고, BFS는 방향 배열 순서에 따라 그중 하나를 고릅니다. `DirX`, `DirY`의 순서를 바꾸면 다른 최단 경로가 찍힐 수 있습니다.
- 두 번째 미로는 기본 미로에서 `G` 바로 위 `(13, 6)` 한 칸만 벽으로 막았습니다. `G`로 들어가는 길은 그 칸뿐이라 `Bfs`가 `G`와 그 왼쪽 두 칸의 거리를 `-1`로 남겨 두고, `BuildPath`가 빈 목록을 돌려줍니다.

BFS는 한 걸음의 비용이 모두 같다고 보고 사방으로 고르게 퍼집니다. 그래서 늪이나 얕은 물처럼 지나가기 힘든 칸이 섞인 맵에서는 가장 빨리 가는 길을 찾지 못하고, 넓은 맵에서는 목표 반대쪽 칸까지 모두 훑느라 느려집니다. 실제 게임은 이럴 때 A*(에이스타)라는 길 찾기 알고리즘을 씁니다. A*는 칸마다 다른 비용을 더해 가면서, 목표까지 남은 거리를 어림해 목표 쪽 칸부터 먼저 살펴봅니다.

> **Unity에서는** 칸으로 된 맵, 예를 들어 Tilemap으로 만든 턴제 전략 게임이나 퍼즐 게임에서 이 장의 BFS를 그대로 씁니다. 칸 좌표는 `Vector2Int`, 방향 배열은 `Vector2Int.up`, `Vector2Int.down`, `Vector2Int.left`, `Vector2Int.right`로 쓸 수 있습니다. 3D 지형처럼 칸이 없는 맵에서는 Unity의 NavMesh가 길을 찾아 주는데, NavMesh도 "가까운 곳부터 넓혀 가며 부모를 기록하고 되짚는다"는 이 장의 뼈대 위에서, 아래에서 말할 A*로 길을 찾습니다.

## 연습문제

### 1. 다른 시작 칸의 거리 배열

16-4의 맵에서 시작 칸을 `(5, 3)`으로 바꿔 거리 배열을 찍으세요. `Bfs`와 `PrintDistance`는 고치지 않고, `Main`의 시작 칸만 바꿉니다.

```text
#####################
###6  5  4  ###2  ###
###7  ###3  2  1  ###
###6  5  4  ###0  ###
#####################
```

<details><summary>정답</summary>

16-4 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "#######",
            "#@  # #",
            "# #   #",
            "#   # #",
            "#######"
        };
        char[,] map = LoadMap(lines);

        int[,] dist = Bfs(map, new Cell(5, 3));
        PrintDistance(map, dist);
    }
```

시작이 바뀌면 거리 배열 전체가 바뀝니다. 가장 먼 칸은 왼쪽 가운데 `(1, 2)`의 `7`입니다.

</details>

### 2. 기본 미로에서 가장 먼 칸

16-6의 기본 미로에서 `@`부터 모든 칸까지의 거리 배열을 찍고, 그 아래에 `@`에서 가장 먼 칸과 그 걸음 수를 출력하세요. 16-6 코드에 16-4의 `PrintDistance`를 다시 넣어 씁니다. `Bfs`는 `@`에서 **한 번만** 부르고, 같은 `dist` 배열을 두 겹 반복으로 훑어 가장 큰 값을 찾습니다.

```text
#############################################
###0  1  2  ###8  9  10 11 12 13 14 15 16 ###
###1  ###3  ###7  ###############15 ###17 ###
###2  ###4  5  6  ###12 13 14 ###16 ###18 ###
###3  ###############11 ###15 ###17 ###19 ###
###4  5  6  7  8  9  10 ###16 ###18 19 20 ###
###5  #####################15 #########21 ###
###6  7  8  9  10 11 12 13 14 ###24 23 22 ###
#############################################
가장 먼 칸 (11, 7), 24걸음
```

<details><summary>정답</summary>

16-6 코드에 16-4의 `PrintDistance`를 넣고, `Main`만 아래로 바꿉니다.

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
        Cell start = FindChar(map, '@');

        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];
        int[,] dist = Bfs(map, start, parent);
        PrintDistance(map, dist);

        Cell far = start;
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (dist[y, x] > dist[far.Y, far.X])
                {
                    far = new Cell(x, y);
                }
            }
        }
        Console.WriteLine($"가장 먼 칸 {far}, {dist[far.Y, far.X]}걸음");
    }
```

BFS 한 번으로 시작 칸에서 **모든 칸**까지의 거리가 나옵니다. 칸마다 BFS를 다시 돌릴 필요가 없습니다. 벽 칸의 거리는 `-1`이라 가장 큰 값을 찾을 때 뽑히지 않습니다. `G` 칸 `(13, 7)`은 `22`이고, 가장 먼 칸은 `G`를 지나 두 칸 더 들어간 `(11, 7)`입니다.

</details>

### 3. 경로를 방향 글자로

16-6의 `ShowPath`를 고쳐, 경로를 찍은 맵 아래에 경로를 따라가는 방향을 글자로 출력하세요. 오른쪽은 `R`, 왼쪽은 `L`, 위는 `U`, 아래는 `D`입니다. `path[i]`와 `path[i + 1]`의 `X`, `Y` 차이로 방향을 정합니다. 첫 번째 미로로 실행합니다.

```text
##############################
##@ * * ##* * * * * * *     ##
##  ##* ##* ##########* ##  ##
##  ##* * * ##      ##* ##  ##
##  ##########  ##  ##* ##  ##
##              ##  ##* * * ##
##  ##############  ######* ##
##                  ##    G ##
##############################
도착 칸까지 22걸음
RRDDRRUURRRRRRDDDDRRDD
```

<details><summary>정답</summary>

`ShowPath`의 마지막 줄 `Console.WriteLine($"도착 칸까지 {dist[goal.Y, goal.X]}걸음");` 아래에 이어서 넣고, `Main`에서는 첫 번째 미로로만 `ShowPath`를 부릅니다.

```csharp
        for (int i = 0; i < path.Count - 1; i++)
        {
            int dx = path[i + 1].X - path[i].X;
            int dy = path[i + 1].Y - path[i].Y;
            if (dx == 1)
            {
                Console.Write('R');
            }
            else if (dx == -1)
            {
                Console.Write('L');
            }
            else if (dy == -1)
            {
                Console.Write('U');
            }
            else if (dy == 1)
            {
                Console.Write('D');
            }
        }
        Console.WriteLine();
```

경로 칸이 23개이므로 이웃한 두 칸의 쌍은 22개이고, 글자도 걸음 수와 같은 22개입니다.

</details>

---

[<< 이전 문서](./15-list-queue.md) / [다음 문서 >>](./17-stack-queue.md)

[상위 문서로 돌아가기](./README.md)
