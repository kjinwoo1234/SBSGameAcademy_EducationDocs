# Chapter 20 BFS로 최단 경로 찾기

## 학습 목표
- 격자에서 한 칸의 이웃 4칸을 방향 배열로 구하고, 방문 표시로 같은 칸을 두 번 넣지 않을 수 있다.
- `Queue`로 시작 칸에서 한 겹씩 퍼지는 BFS를 만들고, 거리 배열에 칸마다 최단 걸음 수를 적을 수 있다.
- 부모 배열로 도착 칸에서 시작 칸까지 경로를 되짚어, 미로의 최단 경로를 맵에 찍을 수 있다.
- 인접 리스트 그래프와, 이웃이 규칙으로 정해지는 그래프에서 BFS로 거리를 구할 수 있다.
- 격자에서 이어진 칸 묶음을 뽑아 모양을 비교하고, 좌표를 두 배로 늘려 선을 칸에 옮겨 그릴 수 있다.

## 본문

### 20-1 격자에서 이웃 4칸

미로의 출발 칸에서 도착 칸까지 가는 가장 짧은 길을 찾고 싶습니다. 사람은 미로 그림을 보고 "벽을 돌아서 이쪽으로" 하고 한눈에 찾지만, 컴퓨터는 칸 하나씩만 볼 수 있습니다. 그래서 "한 칸에서 한 걸음에 갈 수 있는 칸은 어디인가"부터 정해야 합니다. 이 과정에서는 대각선 없이 위, 아래, 왼쪽, 오른쪽 네 칸으로만 움직입니다. 이 네 칸을 그 칸의 **이웃**이라고 부릅니다.

Chapter 03의 키 입력 표에서 위는 `dy = -1`, 왼쪽은 `dx = -1`이었습니다. 네 방향을 `if` 네 개로 쓰는 대신, `dx` 값 넷과 `dy` 값 넷을 **같은 순서로** 배열 두 개에 담아 두면 반복문 하나로 이웃을 모두 돌 수 있습니다. 이것을 **방향 배열**이라고 합니다. 인덱스 `0`은 위, `1`은 아래, `2`는 왼쪽, `3`은 오른쪽입니다.

| 인덱스 `d` | 방향 | `DirX[d]` | `DirY[d]` |
|---|---|---|---|
| 0 | 위 | 0 | -1 |
| 1 | 아래 | 0 | 1 |
| 2 | 왼쪽 | -1 | 0 |
| 3 | 오른쪽 | 1 | 0 |

방향 배열은 여러 메서드가 함께 쓰므로 `Program` 안, 메서드 밖에 C# Chapter 11의 `static` 필드로 둡니다. `LoadMap`과 `IsWalkable`은 Chapter 03과 같고, `Cell`은 Chapter 09에서 만든 것과 같습니다. 아래를 실행해 `(3, 2)` 칸의 이웃 넷 중 갈 수 있는 칸을 확인해 보세요.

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

### 20-2 방문 표시

시작 칸에서 퍼져 나가려면 갈 칸을 어딘가에 담아 두어야 합니다. Chapter 09의 `Queue<T>`에 시작 칸 `(0, 0)`을 넣고, 칸을 꺼낼 때마다 그 칸의 오른쪽과 아래 이웃을 큐에 넣는다고 해 봅니다. `(1, 0)`의 아래도 `(1, 1)`이고 `(0, 1)`의 오른쪽도 `(1, 1)`이라, `(1, 1)`이 큐에 두 번 들어갑니다. 네 방향으로 퍼뜨리면 방금 지나온 칸까지 다시 들어가 큐가 끝나지 않습니다. 필요한 것은 "이 칸은 이미 큐에 넣었다"는 기록입니다.

맵과 같은 크기의 `bool` 2차원 배열을 하나 만들어, 칸을 큐에 넣을 때 그 칸을 `true`로 바꿉니다. 이 배열을 **방문 표시**라고 합니다. `new bool[height, width]`로 만들면 모든 칸이 `false`에서 시작합니다. 이웃을 넣기 전에 `!visited[y, x]`인지 묻고, 이미 `true`면 넣지 않습니다.

표시는 **큐에 넣는 순간** 합니다. 꺼낼 때 표시하면, 아직 큐 안에서 기다리는 칸을 다른 칸이 또 넣을 수 있기 때문입니다. 아래는 오른쪽과 아래로 두 걸음까지만 퍼지는 코드에 방문 표시를 넣은 것입니다. 칸은 `cells` 큐에, 그 칸까지의 걸음 수는 `steps` 큐에 같은 순서로 넣습니다. 실행해 `(1, 1)`이 한 번만 나오는지 확인해 보세요.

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

### 20-3 Queue로 한 겹씩 퍼지기: BFS

이제 걸음 수 제한 없이, 맵의 벽을 피해 네 방향으로 퍼뜨립니다. 규칙은 세 줄입니다. 시작 칸을 큐에 넣고 표시한다. 큐가 빌 때까지 하나 꺼낸다. 꺼낸 칸의 이웃 중 걸을 수 있고 아직 표시 안 된 칸을 표시하고 넣는다.

큐는 먼저 넣은 것을 먼저 꺼냅니다. 20-2의 출력에서도 걸음 0, 걸음 1, 걸음 2 순서로 나왔습니다. 그래서 이 규칙은 시작 칸에서 1걸음 칸들, 그다음 2걸음 칸들 순서로 **한 겹씩** 넓어집니다. 연못에 돌을 던지면 물결이 동그랗게 퍼지는 것과 같습니다. 이렇게 가까운 곳부터 넓게 훑는 탐색을 **너비 우선 탐색**, 영어 이름의 앞 글자를 따서 **BFS**라고 합니다. Breadth First Search의 줄임말이고, 너비는 "옆으로 넓게"라는 뜻입니다.

20-1 코드의 맨 위에 `using System.Collections.Generic;`을 더하고, `Main`을 아래로 바꿔 실행해 보세요. 걸을 수 있는 12칸이 모두 한 번씩, 시작 칸에서 가까운 순서로 나와야 합니다.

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

### 20-4 거리 배열

순서는 알았지만, 각 칸이 시작에서 **몇 걸음**인지는 아직 모릅니다. 20-2처럼 걸음 수 큐를 따로 둘 수도 있지만, 더 편한 방법이 있습니다. 맵과 같은 크기의 `int` 2차원 배열에 칸마다 걸음 수를 적는 것입니다. 이 배열을 **거리 배열** `dist`라고 부릅니다.

규칙은 하나입니다. 이웃의 거리는 **지금 꺼낸 칸의 거리 + 1**입니다. 그리고 아직 안 간 칸은 `-1`로 채워 둡니다. 걸음 수는 `0` 이상이므로, `-1`이면 "아직 방문 안 함"이라는 뜻이 됩니다. 그러면 20-3의 `visited` 배열이 따로 필요 없어집니다. `dist[y, x] == -1`이 곧 `!visited[y, x]`입니다.

BFS를 `Bfs` 메서드로 묶고, 거리를 맵 모양으로 찍는 `PrintDistance`도 만듭니다. 넓은 미로에서는 거리가 두 자리 숫자가 되므로, `PrintDistance`는 한 칸을 세 글자 폭으로 찍어 줄을 맞춥니다. 20-3 코드에서 `Main` 위에 아래 두 메서드를 넣고 `Main`을 바꿔 실행해 보세요. 칸마다 찍힌 숫자가 시작 칸에서 손으로 세어 본 걸음 수와 같은지 확인합니다.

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
- 오른쪽 위 `(5, 1)`이 `6`입니다. 20-3에서 늦게 나온 이유가 숫자로 보입니다.

### 20-5 부모 배열로 경로 되짚기

거리 배열은 "몇 걸음인가"는 알려 주지만 "어느 길로 가는가"는 알려 주지 않습니다. 길을 알려면, 각 칸에 처음 도착했을 때 **어느 칸에서 왔는지**를 적어 두면 됩니다. 이 기록을 **부모**라고 하고, 칸마다 부모 칸을 담는 `Cell` 2차원 배열을 **부모 배열** `parent`라고 합니다.

길은 도착 칸에서 **거꾸로** 따라갑니다. 도착 칸의 부모로 가고, 그 칸의 부모로 가고, 시작 칸에 닿을 때까지 반복합니다. 빵 부스러기를 떨어뜨리며 걸어간 길을 되짚어 오는 것과 같습니다. 거꾸로 따라가며 모은 칸을 C# Chapter 18의 `Insert(0, 값)`으로 목록 **맨 앞**에 넣으면, 다 모았을 때 시작에서 도착 순서가 됩니다.

20-4의 `Bfs`에 매개변수 `Cell[,] parent`를 더하고, 이웃에 거리를 적을 때 부모도 함께 적습니다. 경로를 되짚는 `BuildPath`도 만듭니다. 20-4 코드에서 `Bfs`, `PrintDistance`, `Main`을 지우고 아래로 바꿔 실행해 보세요. 오른쪽 위 `(5, 1)`까지의 길이 나옵니다.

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

### 20-6 경로를 맵에 찍기

마지막으로 Chapter 03의 기본 미로에서 출발 칸 `@`부터 도착 칸 `G`까지 최단 경로를 찾아 `*`로 찍습니다. 시작과 도착은 맵 글자에서 찾습니다. 첫 번째로 찾은 칸의 좌표를 `Cell`로 돌려주는 `FindChar`를 만들고, 못 찾으면 맵에 없는 좌표 `(-1, -1)`을 돌려줍니다.

도착 칸으로 가는 길이 아예 없는 미로도 있을 수 있습니다. 그때 `BuildPath`가 빈 목록을 돌려주므로 `path.Count == 0`으로 알아챌 수 있습니다. 길이 열린 미로와 막힌 미로를 모두 시험하도록 찍는 일을 `ShowPath` 메서드로 묶습니다. 맵은 Chapter 03의 `DrawMap`처럼 한 칸을 두 글자 폭으로 찍습니다.

20-5 코드에서 `Main`을 지우고, 아래 세 메서드와 새 `Main`을 넣어 실행해 보세요. 나머지 `Cell`, `DirX`, `DirY`, `LoadMap`, `IsWalkable`, `Bfs`, `BuildPath`는 그대로 둡니다.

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

> **Unity에서는** 칸으로 된 맵, 예를 들어 Tilemap으로 만든 턴제 전략 게임이나 퍼즐 게임에서 이 장의 BFS를 그대로 씁니다. 칸 좌표는 `Vector2Int`, 방향 배열은 `Vector2Int.up`, `Vector2Int.down`, `Vector2Int.left`, `Vector2Int.right`로 쓸 수 있습니다. 3D 지형처럼 칸이 없는 맵에서는 Unity의 NavMesh가 길을 찾아 주는데, NavMesh도 "가까운 곳부터 넓혀 가며 부모를 기록하고 되짚는다"는 이 장의 뼈대 위에서 A*로 길을 찾습니다.

### 20-7 그래프에서 BFS와 거리

격자의 BFS는 칸에서만 쓰는 방법이 아닙니다. BFS가 묻는 것은 "지금 꺼낸 것의 이웃은 무엇인가" 하나뿐입니다. 격자에서는 이웃을 방향 배열로 계산했습니다. Chapter 19의 그래프에서는 이웃을 **인접 리스트**에서 꺼내면 됩니다. 격자도 칸 하나가 정점이고 이웃 4칸으로 이어진 것이 간선인 그래프입니다.

방이 여덟 개인 던전입니다. 방은 정점, 통로는 간선입니다.

```text
 [0 입구] ───── [1 복도] ───── [3 연못] ───── [7 제단]
     │                            │
 [2 창고] ───── [4 보물방] ──── [5 보스방]
                    │
                [6 감옥]
```

바뀌는 곳은 세 군데입니다. 정점은 번호 하나이므로 큐는 `Queue<int>`가 되고, 거리 배열은 1차원 `int[]`가 되고, 이웃을 도는 `for (int d = 0; d < 4; d++)`가 `foreach (int next in graph[room])`이 됩니다. `-1`로 채워 두고 큐에 넣는 순간 거리를 적는 약속은 20-4와 같습니다.

통로는 `{ 방, 방 }` 쌍을 모은 2차원 배열 `edges`로 적어 두고, Chapter 19에서 한 대로 인접 리스트 `List<int>[]`로 바꿉니다. 아래를 실행해 방을 꺼내는 순서와 입구에서 각 방까지 지나는 통로 수를 확인해 보세요. 마지막 줄은 입구에서 가장 먼 방이 몇 곳인지 셉니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방", "감옥", "제단" };

    static List<int>[] BuildGraph(int count, int[,] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < count; i++)
        {
            graph[i] = new List<int>();
        }
        for (int i = 0; i < edges.GetLength(0); i++)
        {
            int a = edges[i, 0];
            int b = edges[i, 1];
            graph[a].Add(b);
            graph[b].Add(a);
        }
        return graph;
    }

    static int[] Bfs(List<int>[] graph, int start)
    {
        int[] dist = new int[graph.Length];
        for (int i = 0; i < dist.Length; i++)
        {
            dist[i] = -1;
        }

        Queue<int> queue = new Queue<int>();
        queue.Enqueue(start);
        dist[start] = 0;

        while (queue.Count > 0)
        {
            int room = queue.Dequeue();
            Console.Write(names[room] + " ");

            foreach (int next in graph[room])
            {
                if (dist[next] == -1)
                {
                    dist[next] = dist[room] + 1;
                    queue.Enqueue(next);
                }
            }
        }
        Console.WriteLine();
        return dist;
    }

    static void Main()
    {
        int[,] edges =
        {
            { 0, 1 }, { 0, 2 }, { 1, 3 }, { 2, 4 },
            { 3, 5 }, { 4, 5 }, { 4, 6 }, { 3, 7 }
        };
        List<int>[] graph = BuildGraph(names.Length, edges);

        int[] dist = Bfs(graph, 0);
        for (int i = 0; i < dist.Length; i++)
        {
            Console.WriteLine($"{names[i]}: 통로 {dist[i]}개");
        }

        int max = 0;
        for (int i = 0; i < dist.Length; i++)
        {
            if (dist[i] > max)
            {
                max = dist[i];
            }
        }

        int count = 0;
        for (int i = 0; i < dist.Length; i++)
        {
            if (dist[i] == max)
            {
                count++;
            }
        }
        Console.WriteLine($"가장 먼 방은 통로 {max}개 거리, {count}곳");
    }
}
```

**예상 출력**

```text
입구 복도 창고 연못 보물방 보스방 제단 감옥 
입구: 통로 0개
복도: 통로 1개
창고: 통로 1개
연못: 통로 2개
보물방: 통로 2개
보스방: 통로 3개
감옥: 통로 3개
제단: 통로 3개
가장 먼 방은 통로 3개 거리, 3곳
```

**코드 해석**
- `BuildGraph`는 `edges`의 한 줄 `{ a, b }`마다 `graph[a]`에 `b`를, `graph[b]`에 `a`를 넣습니다. 통로는 양쪽으로 다닐 수 있기 때문입니다.
- 꺼낸 순서가 입구, 통로 1개짜리 복도와 창고, 2개짜리 연못과 보물방, 3개짜리 보스방, 제단, 감옥입니다. 격자에서처럼 가까운 방부터 한 겹씩 나옵니다.
- 보스방은 연못에서도, 보물방에서도 갈 수 있습니다. 먼저 꺼낸 연못이 `dist[5]`를 `3`으로 적었고, 나중에 보물방이 볼 때는 이미 `-1`이 아니라서 건드리지 않습니다.
- 가장 먼 방을 세는 일은 두 번에 나눕니다. 먼저 `dist`에서 가장 큰 값 `max`를 찾고, 다시 돌면서 `dist[i] == max`인 방을 셉니다. BFS는 한 번만 돌았습니다.
- 통로마다 길이가 다르다면 이 방법은 쓸 수 없습니다. BFS의 거리는 **지나간 간선의 개수**입니다.

### 20-8 규칙으로 정해지는 그래프

간선 목록이 주어지지 않는 그래프도 있습니다. 늪에 징검돌이 여덟 개 떠 있고, 캐릭터는 가로 칸 수와 세로 칸 수를 더해 3칸 이하인 돌로만 뛸 수 있습니다. 0번 돌에서 각 돌까지 최소 몇 번 뛰어야 하는지 구하려고 합니다.

어느 돌과 어느 돌이 이어지는지는 아무도 적어 주지 않았습니다. 하지만 "두 돌 사이가 3칸 이하인가"라는 **규칙**이 있으므로, 돌 둘을 주면 이어졌는지 답할 수 있습니다. 그러면 그래프로 볼 수 있습니다. 돌이 정점이고, 규칙을 만족하는 돌 쌍이 간선입니다.

인접 리스트를 미리 만들지 않아도 됩니다. 돌 하나를 꺼냈을 때 **모든 돌을 훑으며 규칙을 물어보면**, 그때 통과한 돌들이 이웃입니다. 규칙은 `bool`을 돌려주는 메서드 `CanJump`로 뺍니다. 큐에는 돌의 좌표가 아니라 돌의 **번호**를 넣습니다. 번호가 있어야 `dist[번호]`에 거리를 적을 수 있습니다. 두 수의 차이를 부호 없이 구할 때는 C# 04-16의 `Math.Abs`를 씁니다.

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
    static bool CanJump(Cell a, Cell b)
    {
        int gap = Math.Abs(a.X - b.X) + Math.Abs(a.Y - b.Y);
        return gap <= 3;
    }

    static int[] Bfs(Cell[] stones, int start)
    {
        int[] dist = new int[stones.Length];
        for (int i = 0; i < dist.Length; i++)
        {
            dist[i] = -1;
        }

        Queue<int> queue = new Queue<int>();
        queue.Enqueue(start);
        dist[start] = 0;

        while (queue.Count > 0)
        {
            int cur = queue.Dequeue();
            for (int next = 0; next < stones.Length; next++)
            {
                if (dist[next] == -1 && CanJump(stones[cur], stones[next]))
                {
                    dist[next] = dist[cur] + 1;
                    queue.Enqueue(next);
                }
            }
        }
        return dist;
    }

    static void Main()
    {
        Cell[] stones =
        {
            new Cell(0, 0), new Cell(2, 1), new Cell(1, 3), new Cell(4, 2),
            new Cell(5, 4), new Cell(3, 5), new Cell(9, 9), new Cell(7, 5)
        };

        int[] dist = Bfs(stones, 0);
        for (int i = 0; i < stones.Length; i++)
        {
            Console.WriteLine($"{i}번 돌 {stones[i]}: 점프 {dist[i]}번");
        }
    }
}
```

**예상 출력**

```text
0번 돌 (0, 0): 점프 0번
1번 돌 (2, 1): 점프 1번
2번 돌 (1, 3): 점프 2번
3번 돌 (4, 2): 점프 2번
4번 돌 (5, 4): 점프 3번
5번 돌 (3, 5): 점프 4번
6번 돌 (9, 9): 점프 -1번
7번 돌 (7, 5): 점프 4번
```

**코드 해석**
- 20-7의 `foreach (int next in graph[room])`이 `for (int next = 0; next < stones.Length; next++)`와 `CanJump` 검사로 바뀌었습니다. 나머지는 그대로입니다.
- `dist[next] == -1`을 먼저 묻습니다. 이미 거리가 정해진 돌은 규칙을 계산할 필요가 없습니다. 자기 자신도 거리가 정해져 있으므로 여기서 걸러집니다.
- 0번 `(0, 0)`에서 1번 `(2, 1)`까지는 `2 + 1 = 3`칸이라 뛸 수 있고, 2번 `(1, 3)`까지는 `1 + 3 = 4`칸이라 못 뜁니다. 2번은 1번을 거쳐 두 번 만에 갑니다.
- 6번 돌 `(9, 9)`는 어느 돌에서도 3칸 안에 들지 않아 `-1`로 남았습니다. 갈 수 없다는 뜻입니다.
- 돌 하나를 꺼낼 때마다 모든 돌을 훑으므로, 돌이 `n`개면 규칙을 약 `n × n`번 묻습니다. Chapter 02의 표기로 O(n²)입니다. 돌이 수백 개일 때까지는 충분히 빠릅니다.

규칙은 무엇이든 될 수 있습니다. "두 문자열에서 글자가 한 곳만 다른가", "두 퍼즐 판이 한 번 밀어서 같아지는가"도 모두 `bool`을 돌려주는 메서드로 쓸 수 있고, 그 메서드만 갈아 끼우면 같은 BFS가 "최소 몇 번 만에 바꿀 수 있는가"를 답합니다. 문제를 보고 **무엇이 정점이고 무엇이 간선인지** 먼저 정하는 것이 시작입니다.

### 20-9 이어진 칸 묶음 뽑기

같은 색 블록이 4칸 이상 이어지면 터지는 퍼즐 게임을 만든다고 해 봅니다. 판에서 "이어진 같은 색 칸"을 한 묶음씩 찾아내야 합니다.

BFS는 시작 칸에서 갈 수 있는 칸을 **빠짐없이** 꺼냅니다. 그러니 "같은 색 칸으로만 간다"는 조건으로 BFS를 돌리며 꺼낸 칸을 `List<Cell>`에 모으면, 그 목록이 시작 칸이 속한 묶음입니다. 거리는 필요 없으므로 20-2의 `bool` 방문 표시를 씁니다.

묶음을 **모두** 찾으려면 판의 모든 칸을 왼쪽 위부터 훑습니다. 아직 표시 안 된 칸을 만나면 그 칸에서 BFS를 시작합니다. 방문 표시 배열은 **하나를 끝까지 함께 씁니다**. 한 묶음을 뽑으며 표시한 칸은 다음에 훑을 때 건너뛰므로, 같은 묶음을 두 번 뽑지 않습니다.

묶음 하나가 `List<Cell>`이므로 묶음 여러 개는 `List<List<Cell>>`에 담습니다. 리스트를 담는 리스트입니다. 아래를 실행해 묶음이 몇 개이고 어느 묶음이 터지는지 확인해 보세요. `R`, `G`, `B`, `Y`는 블록의 색입니다.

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

    static List<Cell> Collect(char[,] map, bool[,] visited, Cell start)
    {
        int height = map.GetLength(0);
        int width = map.GetLength(1);
        char color = map[start.Y, start.X];

        List<Cell> group = new List<Cell>();
        Queue<Cell> queue = new Queue<Cell>();
        queue.Enqueue(start);
        visited[start.Y, start.X] = true;

        while (queue.Count > 0)
        {
            Cell c = queue.Dequeue();
            group.Add(c);

            for (int d = 0; d < 4; d++)
            {
                int nx = c.X + DirX[d];
                int ny = c.Y + DirY[d];
                if (nx < 0 || ny < 0 || ny >= height || nx >= width)
                {
                    continue;
                }
                if (visited[ny, nx] || map[ny, nx] != color)
                {
                    continue;
                }
                visited[ny, nx] = true;
                queue.Enqueue(new Cell(nx, ny));
            }
        }
        return group;
    }

    static void Main()
    {
        string[] lines =
        {
            "RRGBB",
            "RGGBY",
            "YGRRY",
            "YYRBB"
        };
        char[,] map = LoadMap(lines);
        int height = map.GetLength(0);
        int width = map.GetLength(1);

        bool[,] visited = new bool[height, width];
        List<List<Cell>> groups = new List<List<Cell>>();

        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                if (!visited[y, x])
                {
                    groups.Add(Collect(map, visited, new Cell(x, y)));
                }
            }
        }

        Console.WriteLine($"묶음 {groups.Count}개");
        foreach (List<Cell> group in groups)
        {
            Cell first = group[0];
            Console.Write($"{map[first.Y, first.X]} {group.Count}칸:");
            foreach (Cell c in group)
            {
                Console.Write($" {c}");
            }
            if (group.Count >= 4)
            {
                Console.Write(" 터짐");
            }
            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
묶음 7개
R 3칸: (0, 0) (0, 1) (1, 0)
G 4칸: (2, 0) (2, 1) (1, 1) (1, 2) 터짐
B 3칸: (3, 0) (3, 1) (4, 0)
Y 2칸: (4, 1) (4, 2)
Y 3칸: (0, 2) (0, 3) (1, 3)
R 3칸: (2, 2) (2, 3) (3, 2)
B 2칸: (3, 3) (4, 3)
```

**코드 해석**
- `Collect`는 시작 칸의 글자를 `color`에 담아 두고, 이웃이 맵 안이고 표시가 없고 글자가 `color`와 같을 때만 큐에 넣습니다. 조건에 안 맞는 이웃은 C# 06-11의 `continue`로 건너뜁니다.
- 큐에서 꺼낼 때마다 `group.Add(c)`로 모읍니다. 큐가 비면 `group`에 묶음의 모든 칸이 들어 있습니다.
- `Main`의 두 겹 반복은 `visited[y, x]`가 `false`인 칸에서만 `Collect`를 부릅니다. `(0, 0)`에서 `R` 3칸을 뽑고 나면 `(1, 0)`은 이미 표시되어 건너뛰고, `(2, 0)`에서 `G` 묶음을 새로 뽑습니다.
- `Y`와 `R`, `B`는 묶음이 두 개씩입니다. 색이 같아도 떨어져 있으면 다른 묶음입니다. 대각선으로만 닿은 칸도 이웃이 아니므로 다른 묶음입니다.
- 4칸 이상인 묶음은 `G` 하나뿐입니다.
- 모든 칸은 한 번만 표시되고 한 번만 큐에 들어갑니다. BFS를 여러 번 부르지만 일의 양은 판 전체를 한 번 훑는 만큼입니다.

### 20-10 묶음의 모양 비교하기

뽑은 묶음 둘이 **같은 모양**인지 알고 싶을 때가 있습니다. 블록 조각이 판의 빈 자리에 꼭 맞는지, 바닥에 떨어진 조각이 도안과 같은 조각인지 같은 물음입니다. 칸 목록을 그대로 비교하면 안 됩니다. 모양이 같아도 놓인 자리가 다르면 좌표가 모두 다르고, 조각을 돌려 놓았다면 또 달라집니다.

자리 차이는 **왼쪽 위로 당기기**로 없앱니다. 묶음에서 가장 작은 `X`와 가장 작은 `Y`를 찾아 모든 칸에서 빼면, 묶음이 `(0, 0)` 구석에 붙습니다. 어디에 놓여 있었든 같은 모양이면 같은 좌표들이 됩니다.

돌린 차이는 **직접 돌려 보기**로 없앱니다. 칸 `(x, y)`를 `(-y, x)`로 바꾸면 시계 방향으로 90도 돈 자리입니다. 오른쪽을 가리키던 `(1, 0)`이 아래쪽 `(0, 1)`이 되는 것으로 확인할 수 있습니다. 돌리면 음수 좌표가 생기므로 다시 왼쪽 위로 당깁니다. 90도씩 네 번 돌리면 제자리이므로, 돌리지 않은 것까지 네 가지만 비교하면 됩니다.

당긴 두 묶음이 같은지는 "칸 수가 같고, 한쪽의 모든 칸이 다른 쪽에도 있는가"로 판정합니다. 칸이 목록에 담긴 순서가 달라도 됩니다. 아래에서 `A`는 `(4, 2)` 근처에 세로로 놓인 ㄴ자 조각이고, `B`는 `(7, 7)` 근처에 놓인 조각입니다. 실행해 `A`를 몇 번 돌려야 `B`와 같아지는지 확인해 보세요. 가장 작은 값과 큰 값은 C# 04-16의 `Math.Min`, `Math.Max`로 고릅니다.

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
    static List<Cell> Normalize(List<Cell> cells)
    {
        int minX = cells[0].X;
        int minY = cells[0].Y;
        foreach (Cell c in cells)
        {
            minX = Math.Min(minX, c.X);
            minY = Math.Min(minY, c.Y);
        }

        List<Cell> moved = new List<Cell>();
        foreach (Cell c in cells)
        {
            moved.Add(new Cell(c.X - minX, c.Y - minY));
        }
        return moved;
    }

    static List<Cell> Rotate(List<Cell> cells)
    {
        List<Cell> turned = new List<Cell>();
        foreach (Cell c in cells)
        {
            turned.Add(new Cell(-c.Y, c.X));
        }
        return Normalize(turned);
    }

    static bool Has(List<Cell> cells, Cell target)
    {
        foreach (Cell c in cells)
        {
            if (c.X == target.X && c.Y == target.Y)
            {
                return true;
            }
        }
        return false;
    }

    static bool SameShape(List<Cell> a, List<Cell> b)
    {
        if (a.Count != b.Count)
        {
            return false;
        }
        foreach (Cell c in a)
        {
            if (!Has(b, c))
            {
                return false;
            }
        }
        return true;
    }

    static void PrintShape(List<Cell> cells)
    {
        int maxX = 0;
        int maxY = 0;
        foreach (Cell c in cells)
        {
            maxX = Math.Max(maxX, c.X);
            maxY = Math.Max(maxY, c.Y);
        }

        for (int y = 0; y <= maxY; y++)
        {
            for (int x = 0; x <= maxX; x++)
            {
                if (Has(cells, new Cell(x, y)))
                {
                    Console.Write("[]");
                }
                else
                {
                    Console.Write("  ");
                }
            }
            Console.WriteLine();
        }
    }

    static void Main()
    {
        List<Cell> a = new List<Cell>
        {
            new Cell(4, 2), new Cell(4, 3), new Cell(4, 4), new Cell(5, 4)
        };
        List<Cell> b = new List<Cell>
        {
            new Cell(9, 7), new Cell(7, 8), new Cell(8, 8), new Cell(9, 8)
        };

        a = Normalize(a);
        b = Normalize(b);
        Console.WriteLine("A를 왼쪽 위로 당김");
        PrintShape(a);
        Console.WriteLine("B를 왼쪽 위로 당김");
        PrintShape(b);
        Console.WriteLine($"그대로 비교: {SameShape(a, b)}");

        List<Cell> turned = a;
        for (int turn = 1; turn <= 3; turn++)
        {
            turned = Rotate(turned);
            Console.WriteLine($"A를 {turn}번 돌림");
            PrintShape(turned);
            Console.WriteLine($"B와 비교: {SameShape(turned, b)}");
        }
    }
}
```

**예상 출력**

```text
A를 왼쪽 위로 당김
[]  
[]  
[][]
B를 왼쪽 위로 당김
    []
[][][]
그대로 비교: False
A를 1번 돌림
[][][]
[]    
B와 비교: False
A를 2번 돌림
[][]
  []
  []
B와 비교: False
A를 3번 돌림
    []
[][][]
B와 비교: True
```

**코드 해석**
- `Normalize`는 원래 목록을 고치지 않고 당긴 칸을 새 목록에 담아 돌려줍니다. `A`의 `(4, 2)`, `(4, 3)`, `(4, 4)`, `(5, 4)`는 `(0, 0)`, `(0, 1)`, `(0, 2)`, `(1, 2)`가 됩니다.
- `Rotate`는 모든 칸을 `(-c.Y, c.X)`로 바꾼 뒤 `Normalize`를 불러 다시 구석에 붙입니다.
- `Has`는 목록을 처음부터 훑어 좌표가 같은 칸이 있는지 봅니다. `SameShape`는 칸 수가 다르면 바로 `false`이고, `a`의 칸 중 `b`에 없는 것이 하나라도 있으면 `false`입니다. 두 목록에는 같은 칸이 두 번 들어 있지 않으므로, 칸 수가 같고 `a`의 칸이 모두 `b`에 있으면 두 목록은 같은 칸들입니다.
- `A`를 세 번 돌렸을 때 `B`와 같아졌습니다. 돌려서 같아지는 경우가 한 번이라도 있으면 같은 조각입니다.
- 뒤집어야 같아지는 조각은 네 번을 다 돌려도 `false`입니다. 거울에 비친 모양까지 같은 조각으로 치려면 `(x, y)`를 `(-x, y)`로 바꿔 뒤집은 것도 네 번 돌려 봅니다.

20-9의 `Collect`가 돌려주는 `List<Cell>`을 그대로 `Normalize`에 넣을 수 있습니다. 판에서 조각과 빈 자리를 뽑고, 당기고, 돌려 가며 비교하면 어느 조각이 어느 빈 자리에 맞는지 알 수 있습니다.

### 20-11 좌표를 두 배로 늘려 그리기

성벽 **위**를 걷는 경비병이 있습니다. 성벽은 직사각형 건물들의 바깥 테두리이고, 건물이 겹친 곳은 안쪽이 되어 걸을 수 없습니다. 건물 하나는 왼쪽 위 꼭짓점과 오른쪽 아래 꼭짓점의 좌표 `{ x1, y1, x2, y2 }`로 주어집니다. 경비병이 테두리를 따라 한 지점에서 다른 지점까지 가는 가장 짧은 길이를 구하려고 합니다.

테두리를 격자에 그려 놓고 BFS를 돌리면 될 것 같습니다. 그리는 방법은 두 단계입니다. 먼저 모든 건물의 테두리와 안쪽을 통째로 `true`로 칠합니다. 그다음 모든 건물의 **안쪽만** `false`로 지웁니다. 어느 건물의 안쪽에도 들지 않은 테두리만 남습니다.

그런데 이번에는 **선**을 **칸**에 옮긴다는 점이 문제를 만듭니다. 세로 선 `x = 3`과 `x = 4`는 실제로 1만큼 떨어져 있고 그 사이는 빈 땅입니다. 칸으로 옮기면 3번 칸과 4번 칸은 바로 붙은 이웃이라, BFS가 빈 땅을 건너뜁니다.

해결은 모든 좌표에 **2를 곱해서** 그리는 것입니다. `x = 3`은 6번 칸, `x = 4`는 8번 칸이 되고, 사이에 7번 칸이 빈 칸으로 생깁니다. 떨어진 선은 떨어진 칸이 됩니다. 길이도 두 배가 되므로 BFS가 구한 걸음 수를 2로 나누면 실제 길이입니다.

아래 성은 탑 두 채를 위쪽 건물 하나가 잇는 모양입니다. 두 탑 사이에는 폭 1짜리 틈이 있습니다. 왼쪽 탑의 `(3, 6)`에서 오른쪽 탑의 `(4, 6)`까지 가려면 틈을 따라 올라갔다 내려와야 합니다. 실행해 그대로 그렸을 때와 두 배로 그렸을 때를 비교해 보세요.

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
    static int[] DirX = { 0, 0, -1, 1 };
    static int[] DirY = { -1, 1, 0, 0 };

    static bool[,] DrawOutline(int[,] rects, int scale, int size)
    {
        bool[,] line = new bool[size, size];

        for (int i = 0; i < rects.GetLength(0); i++)
        {
            for (int y = rects[i, 1] * scale; y <= rects[i, 3] * scale; y++)
            {
                for (int x = rects[i, 0] * scale; x <= rects[i, 2] * scale; x++)
                {
                    line[y, x] = true;
                }
            }
        }

        for (int i = 0; i < rects.GetLength(0); i++)
        {
            for (int y = rects[i, 1] * scale + 1; y < rects[i, 3] * scale; y++)
            {
                for (int x = rects[i, 0] * scale + 1; x < rects[i, 2] * scale; x++)
                {
                    line[y, x] = false;
                }
            }
        }
        return line;
    }

    static void PrintOutline(bool[,] line)
    {
        for (int y = 0; y < line.GetLength(0); y++)
        {
            for (int x = 0; x < line.GetLength(1); x++)
            {
                if (line[y, x])
                {
                    Console.Write('#');
                }
                else
                {
                    Console.Write('.');
                }
            }
            Console.WriteLine();
        }
    }

    static int Walk(bool[,] line, Cell start, Cell goal)
    {
        int size = line.GetLength(0);
        int[,] dist = new int[size, size];
        for (int y = 0; y < size; y++)
        {
            for (int x = 0; x < size; x++)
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
            if (c.X == goal.X && c.Y == goal.Y)
            {
                return dist[c.Y, c.X];
            }

            for (int d = 0; d < 4; d++)
            {
                int nx = c.X + DirX[d];
                int ny = c.Y + DirY[d];
                if (nx < 0 || ny < 0 || ny >= size || nx >= size)
                {
                    continue;
                }
                if (!line[ny, nx] || dist[ny, nx] != -1)
                {
                    continue;
                }
                dist[ny, nx] = dist[c.Y, c.X] + 1;
                queue.Enqueue(new Cell(nx, ny));
            }
        }
        return -1;
    }

    static void Main()
    {
        int[,] rects =
        {
            { 1, 1, 3, 6 },
            { 4, 1, 6, 6 },
            { 1, 1, 6, 2 }
        };
        Cell start = new Cell(3, 6);
        Cell goal = new Cell(4, 6);

        bool[,] small = DrawOutline(rects, 1, 8);
        Console.WriteLine("그대로 그린 테두리");
        PrintOutline(small);
        Console.WriteLine($"걸음 수: {Walk(small, start, goal)}");
        Console.WriteLine();

        bool[,] big = DrawOutline(rects, 2, 14);
        Console.WriteLine("두 배로 그린 테두리");
        PrintOutline(big);
        int steps = Walk(big, new Cell(start.X * 2, start.Y * 2), new Cell(goal.X * 2, goal.Y * 2));
        Console.WriteLine($"걸음 수: {steps} / 2 = {steps / 2}");
    }
}
```

**예상 출력**

```text
그대로 그린 테두리
........
.######.
.#.##.#.
.#.##.#.
.#.##.#.
.#.##.#.
.######.
........
걸음 수: 1

두 배로 그린 테두리
..............
..............
..###########.
..#.........#.
..#...###...#.
..#...#.#...#.
..#...#.#...#.
..#...#.#...#.
..#...#.#...#.
..#...#.#...#.
..#...#.#...#.
..#...#.#...#.
..#####.#####.
..............
걸음 수: 18 / 2 = 9
```

**코드 해석**
- `DrawOutline`의 첫 반복은 `x1 * scale`부터 `x2 * scale`까지 **양 끝을 넣어** 칠하고, 둘째 반복은 `x1 * scale + 1`부터 `x2 * scale`보다 작을 때까지 **양 끝을 빼고** 지웁니다. 양 끝이 테두리이고 그 사이가 안쪽입니다.
- 칠하기를 모두 끝낸 뒤에 지우기를 시작합니다. 건물 하나씩 칠하고 지우면, 나중에 칠한 건물이 먼저 지운 안쪽을 다시 칠해 버립니다.
- 그대로 그린 그림에서는 3번 열과 4번 열이 붙어 틈이 보이지 않습니다. BFS는 옆 칸으로 바로 건너가 `1`을 답합니다. 틀린 답입니다.
- 두 배로 그린 그림에서는 6번 열과 8번 열 사이에 `.` 한 줄이 생겨 틈이 보입니다. BFS는 틈을 따라 8칸 올라가고, 2칸 건너고, 8칸 내려와 `18`을 답합니다. 2로 나눈 `9`가 실제 길이입니다.
- 시작점과 도착점도 `start.X * 2`처럼 두 배로 바꿔 넘깁니다. 격자의 크기도 가장 큰 좌표의 두 배가 들어가도록 잡습니다.
- `Walk`는 도착 칸을 꺼내는 순간 거리를 돌려주고 끝냅니다. 한 지점까지의 거리만 필요할 때는 나머지 칸을 마저 볼 필요가 없습니다.

### 20-12 대각선이 엇갈릴 때: 반 칸씩 움직이기

두 배로 늘리는 생각은 대각선에서도 쓰입니다. 캐릭터가 격자점 위를 여덟 방향으로 움직이며 지나간 자리에 선을 긋는 땅따먹기 게임입니다. 선으로 둘러싸여 닫힌 구역이 몇 곳인지 세려고 합니다.

세는 규칙부터 정합니다. 선은 한 붓으로 이어져 있습니다. 그러니 **이미 지나간 점에 새 선을 그으며 도착하면** 고리 하나가 닫히고, 구역이 하나 늘어납니다. 이미 그은 선 위를 다시 지나가는 것은 새 고리가 아니므로 세지 않습니다. 기록할 것은 지나간 **점**과 그은 **선** 두 가지입니다. Chapter 12에서 좌표를 문자열 키로 만들어 C# 20-15의 `HashSet<T>`에 넣었던 것처럼, 점은 `"x,y"`로, 선은 `"출발점>도착점"`으로 적어 둡니다. 선은 어느 쪽에서 지나가도 같은 선이므로 양쪽 방향을 모두 넣습니다.

대각선이 문제를 만듭니다. `(0, 0)`에서 `(1, 1)`로 가는 선과 `(1, 0)`에서 `(0, 1)`로 가는 선은 칸 한가운데 `(0.5, 0.5)`에서 엇갈립니다. 그곳은 격자점이 아니라서 "이미 지나간 점"으로 기록된 적이 없고, 엇갈리며 생긴 구역을 놓칩니다.

한 번의 이동을 **같은 방향으로 두 번**으로 나누면, 좌표를 두 배로 늘린 것과 같습니다. 한가운데였던 곳이 격자점 `(1, 1)`이 되어 기록에 남습니다. 아래는 모래시계 모양으로 움직인 경로입니다. 오른쪽 아래 대각선, 위, 왼쪽 아래 대각선, 위 순서로 움직여 제자리로 돌아옵니다. 삼각형 두 개가 생겨야 합니다.

```text
(0,0)   (1,0)
  │ ╲   ╱ │
  │   ╳   │
  │ ╱   ╲ │
(0,1)   (1,1)
```

방향 번호는 위가 `0`이고 시계 방향으로 `7`까지입니다. 실행해 한 칸씩 움직일 때와 반 칸씩 두 번 움직일 때의 결과를 비교해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int[] DirX = { 0, 1, 1, 1, 0, -1, -1, -1 };
    static int[] DirY = { -1, -1, 0, 1, 1, 1, 0, -1 };

    static int CountAreas(int[] moves, int parts)
    {
        HashSet<string> points = new HashSet<string>();
        HashSet<string> lines = new HashSet<string>();

        int x = 0;
        int y = 0;
        points.Add(x + "," + y);
        int areas = 0;

        foreach (int dir in moves)
        {
            for (int part = 0; part < parts; part++)
            {
                int nx = x + DirX[dir];
                int ny = y + DirY[dir];
                string from = x + "," + y;
                string to = nx + "," + ny;

                if (!lines.Contains(from + ">" + to))
                {
                    if (points.Contains(to))
                    {
                        areas++;
                    }
                    lines.Add(from + ">" + to);
                    lines.Add(to + ">" + from);
                }
                points.Add(to);
                x = nx;
                y = ny;
            }
        }
        return areas;
    }

    static void Main()
    {
        int[] hourglass = { 3, 0, 5, 0 };
        Console.WriteLine($"한 칸씩: {CountAreas(hourglass, 1)}곳");
        Console.WriteLine($"반 칸씩 두 번: {CountAreas(hourglass, 2)}곳");

        int[] twice = { 2, 4, 6, 0, 2, 4, 6, 0 };
        Console.WriteLine($"같은 네모를 두 바퀴: {CountAreas(twice, 2)}곳");
    }
}
```

**예상 출력**

```text
한 칸씩: 1곳
반 칸씩 두 번: 2곳
같은 네모를 두 바퀴: 1곳
```

**코드 해석**
- `DirX`, `DirY`는 여덟 방향입니다. 20-1의 네 방향 사이에 대각선 넷을 끼워 넣었습니다.
- `parts`가 `1`이면 한 번에 한 칸, `2`이면 같은 방향으로 두 번 움직입니다. 두 번으로 나누면 원래 격자점은 모두 짝수 좌표가 되고, 그 사이 홀수 좌표가 "반 칸" 지점입니다.
- `lines.Contains(from + ">" + to)`가 `false`일 때만, 곧 처음 긋는 선일 때만 도착점을 확인합니다. 도착점이 `points`에 이미 있으면 구역을 하나 셉니다.
- 선을 넣을 때 `from + ">" + to`와 `to + ">" + from`을 함께 넣습니다. 반대 방향으로 되짚어 가도 이미 그은 선으로 알아봅니다.
- 한 칸씩 움직이면 마지막에 `(0, 0)`으로 돌아올 때 한 번만 세어 `1`입니다. 반 칸씩 움직이면 두 대각선이 만나는 한가운데 점에 두 번째로 도착할 때 한 번, 마지막에 돌아올 때 한 번 세어 `2`입니다.
- 같은 네모를 두 바퀴 돌면 둘째 바퀴는 모두 이미 그은 선이라 세지 않습니다. 구역은 `1`곳입니다.
- 엇갈리는 대각선은 길이가 같으므로 언제나 정확히 한가운데에서 만납니다. 그래서 세 배, 네 배가 아니라 두 배면 충분합니다.

### 20-13 프로그래머스에서 풀어 보기

- [게임 맵 최단거리](https://school.programmers.co.kr/learn/courses/30/lessons/1844): 20-4의 거리 배열로 격자의 최단 거리를 구합니다. 걸음 수가 아니라 지나는 칸 수를 물으며, 20-5에서 본 대로 칸 수는 걸음 수보다 하나 많습니다.
- [가장 먼 노드](https://school.programmers.co.kr/learn/courses/30/lessons/49189): 20-7처럼 간선 목록을 인접 리스트로 바꿔 BFS를 한 번 돌리고, 가장 큰 거리와 같은 정점을 셉니다.
- [단어 변환](https://school.programmers.co.kr/learn/courses/30/lessons/43163): 20-8처럼 이웃을 규칙 메서드로 정하는 BFS입니다.
- [아이템 줍기](https://school.programmers.co.kr/learn/courses/30/lessons/87694): 20-11처럼 좌표를 두 배로 늘려 테두리를 그리고 그 위에서 BFS를 돌립니다.
- [퍼즐 조각 채우기](https://school.programmers.co.kr/learn/courses/30/lessons/84021): 20-9로 이어진 칸 묶음을 뽑고, 20-10으로 당기고 돌려 가며 모양을 비교합니다.
- [방의 개수](https://school.programmers.co.kr/learn/courses/30/lessons/49190): 20-12처럼 지나간 점과 선을 기록하고, 한 번의 이동을 반 칸씩 두 번으로 나눕니다.

## 연습문제

### 1. 다른 시작 칸의 거리 배열

20-4의 맵에서 시작 칸을 `(5, 3)`으로 바꿔 거리 배열을 찍으세요. `Bfs`와 `PrintDistance`는 고치지 않고, `Main`의 시작 칸만 바꿉니다.

```text
#####################
###6  5  4  ###2  ###
###7  ###3  2  1  ###
###6  5  4  ###0  ###
#####################
```

<details><summary>정답</summary>

20-4 코드에서 `Main`만 아래로 바꿉니다.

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

20-6의 기본 미로에서 `@`부터 모든 칸까지의 거리 배열을 찍고, 그 아래에 `@`에서 가장 먼 칸과 그 걸음 수를 출력하세요. 20-6 코드에 20-4의 `PrintDistance`를 다시 넣어 씁니다. `Bfs`는 `@`에서 **한 번만** 부르고, 같은 `dist` 배열을 두 겹 반복으로 훑어 가장 큰 값을 찾습니다.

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

20-6 코드에 20-4의 `PrintDistance`를 넣고, `Main`만 아래로 바꿉니다.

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

20-6의 `ShowPath`를 고쳐, 경로를 찍은 맵 아래에 경로를 따라가는 방향을 글자로 출력하세요. 오른쪽은 `R`, 왼쪽은 `L`, 위는 `U`, 아래는 `D`입니다. `path[i]`와 `path[i + 1]`의 `X`, `Y` 차이로 방향을 정합니다. 첫 번째 미로로 실행합니다.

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

### 4. 감옥까지 가장 짧은 길

20-7의 던전에서 입구부터 감옥까지 가장 짧은 길을 방 이름으로 출력하세요. 20-5의 부모 배열을 그래프에 옮깁니다. 방은 번호 하나이므로 부모 배열은 `int[] parent`이고, `dist[next]`를 적을 때 `parent[next] = room;`을 함께 적습니다. 감옥에서 `parent`를 따라 입구까지 거슬러 올라가며 목록 맨 앞에 넣습니다.

```text
입구 → 창고 → 보물방 → 감옥
통로 3개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방", "감옥", "제단" };

    static List<int>[] BuildGraph(int count, int[,] edges)
    {
        List<int>[] graph = new List<int>[count];
        for (int i = 0; i < count; i++)
        {
            graph[i] = new List<int>();
        }
        for (int i = 0; i < edges.GetLength(0); i++)
        {
            int a = edges[i, 0];
            int b = edges[i, 1];
            graph[a].Add(b);
            graph[b].Add(a);
        }
        return graph;
    }

    static int[] Bfs(List<int>[] graph, int start, int[] parent)
    {
        int[] dist = new int[graph.Length];
        for (int i = 0; i < dist.Length; i++)
        {
            dist[i] = -1;
        }

        Queue<int> queue = new Queue<int>();
        queue.Enqueue(start);
        dist[start] = 0;
        parent[start] = start;

        while (queue.Count > 0)
        {
            int room = queue.Dequeue();
            foreach (int next in graph[room])
            {
                if (dist[next] == -1)
                {
                    dist[next] = dist[room] + 1;
                    parent[next] = room;
                    queue.Enqueue(next);
                }
            }
        }
        return dist;
    }

    static void Main()
    {
        int[,] edges =
        {
            { 0, 1 }, { 0, 2 }, { 1, 3 }, { 2, 4 },
            { 3, 5 }, { 4, 5 }, { 4, 6 }, { 3, 7 }
        };
        List<int>[] graph = BuildGraph(names.Length, edges);

        int start = 0;
        int goal = 6;
        int[] parent = new int[names.Length];
        int[] dist = Bfs(graph, start, parent);

        List<int> path = new List<int>();
        int room = goal;
        while (room != start)
        {
            path.Insert(0, room);
            room = parent[room];
        }
        path.Insert(0, start);

        for (int i = 0; i < path.Count; i++)
        {
            if (i > 0)
            {
                Console.Write(" → ");
            }
            Console.Write(names[path[i]]);
        }
        Console.WriteLine();
        Console.WriteLine($"통로 {dist[goal]}개");
    }
}
```

20-5와 뼈대가 같습니다. `Cell[,] parent`가 `int[] parent`로, `parent[ny, nx] = c;`가 `parent[next] = room;`으로 바뀌었을 뿐입니다. 감옥의 부모는 보물방, 보물방의 부모는 창고, 창고의 부모는 입구입니다.

</details>

### 5. 보석 자물쇠

문에 보석 세 개를 끼우는 자물쇠가 있습니다. 보석 배치는 `"RRR"`처럼 색 글자 세 개로 적습니다. 한 번에 보석 **하나만** 다른 색으로 갈아 끼울 수 있고, 갈아 끼운 뒤의 배치는 안전한 배치 목록 `safe`에 있어야 합니다. 목록에 없는 배치가 되면 함정이 작동합니다. 처음 배치 `"RRR"`에서 목표 배치까지 최소 몇 번 갈아 끼워야 하는지 출력하고, 만들 수 없으면 `-1`을 출력하세요.

안전한 배치는 `"RRB"`, `"RGR"`, `"RGB"`, `"BRB"`, `"BGB"`, `"GGG"`, `"YYB"`입니다. 목표가 `"BGB"`, `"GGG"`, `"BBB"`일 때를 차례로 출력합니다. 20-8처럼 배치를 정점으로, "글자가 한 곳만 다르다"를 간선의 규칙으로 봅니다. 처음 배치는 목록에 없으므로, 처음 배치와 안전한 배치를 한 목록에 모아 번호를 붙입니다.

```text
RRR → BGB: 3번
RRR → GGG: -1번
RRR → BBB: -1번
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool OneGemDiffers(string a, string b)
    {
        int diff = 0;
        for (int i = 0; i < a.Length; i++)
        {
            if (a[i] != b[i])
            {
                diff++;
            }
        }
        return diff == 1;
    }

    static int CountSwaps(string start, string goal, string[] safe)
    {
        List<string> nodes = new List<string>();
        nodes.Add(start);
        foreach (string s in safe)
        {
            nodes.Add(s);
        }

        int[] dist = new int[nodes.Count];
        for (int i = 0; i < dist.Length; i++)
        {
            dist[i] = -1;
        }

        Queue<int> queue = new Queue<int>();
        queue.Enqueue(0);
        dist[0] = 0;

        while (queue.Count > 0)
        {
            int cur = queue.Dequeue();
            if (nodes[cur] == goal)
            {
                return dist[cur];
            }

            for (int next = 0; next < nodes.Count; next++)
            {
                if (dist[next] == -1 && OneGemDiffers(nodes[cur], nodes[next]))
                {
                    dist[next] = dist[cur] + 1;
                    queue.Enqueue(next);
                }
            }
        }
        return -1;
    }

    static void Main()
    {
        string[] safe = { "RRB", "RGR", "RGB", "BRB", "BGB", "GGG", "YYB" };

        Console.WriteLine($"RRR → BGB: {CountSwaps("RRR", "BGB", safe)}번");
        Console.WriteLine($"RRR → GGG: {CountSwaps("RRR", "GGG", safe)}번");
        Console.WriteLine($"RRR → BBB: {CountSwaps("RRR", "BBB", safe)}번");
    }
}
```

`nodes`의 0번이 처음 배치이고 1번부터가 안전한 배치입니다. `OneGemDiffers`는 같은 자리의 글자를 하나씩 비교해 다른 곳을 세고, 정확히 한 곳일 때만 `true`입니다. `"GGG"`는 목록에 있지만 한 글자만 다른 배치가 목록에 없어서 닿을 수 없습니다. `"BBB"`는 목록에 없어서 큐에서 꺼낼 일이 없고, 큐가 비면 `-1`을 돌려줍니다.

</details>

---

[<< 이전 문서](./19-graph-dfs.md) / [다음 문서 >>](./21-union-find.md)

[상위 문서로 돌아가기](./README.md)
