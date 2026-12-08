# Chapter 14 플레이어를 따라오는 적

## 학습 목표
- 플레이어 한 번, 적 한 번씩 번갈아 움직이는 턴제 콘솔 게임의 뼈대를 만들 수 있다.
- Chapter 13의 BFS 경로에서 첫 걸음만 골라 적을 플레이어 쪽으로 한 칸씩 움직일 수 있다.
- 플레이어에서 한 번만 BFS를 돌린 거리 지도로 적 여러 마리를 움직이고, 잡히면 게임 오버를 낼 수 있다.

## 본문

### 14-1 턴제 콘솔 게임 뼈대

Chapter 13에서 맵 위의 최단 경로를 찾았습니다. 그 길 찾기로 플레이어를 쫓아오는 적을 만들어, 계단까지 도망치는 작은 게임을 완성합니다. 플레이어가 한 번 움직이면 적들이 한 번씩 움직이는 **턴제**입니다. Chapter 03처럼 `Console.ReadKey`로 키를 기다리므로, 플레이어가 생각하는 동안 적도 기다립니다.

먼저 적이 아직 움직이지 않는 뼈대를 만듭니다. 플레이어 위치는 Chapter 12의 `Cell` 하나로 두고, 적은 `List<Cell>`로 둡니다. 둘 다 맵에서 찾은 뒤 그 칸을 바닥으로 바꿔, 맵 배열에는 땅 모양만 남깁니다. 그릴 때는 칸마다 "플레이어가 있나, 적이 있나, 아니면 땅 글자"를 차례로 묻습니다. 이를 위해 두 칸이 같은지 묻는 `SameCell`과, 어떤 칸에 적이 있으면 그 적의 번호를, 없으면 `-1`을 돌려주는 `EnemyIndexAt`을 만듭니다.

Chapter 13-6까지의 코드에서 `Cell`, `DirX`, `DirY`, `LoadMap`, `IsWalkable`, `Bfs`, `BuildPath`는 그대로 두고, `FindChar`와 `Main`을 지운 뒤 아래 메서드들과 새 `Main`을 넣어 실행해 보세요. 콘솔 창을 클릭해 두고 방향키나 `WASD`로 움직입니다.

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

    static List<Cell> FindEnemies(char[,] map)
    {
        List<Cell> enemies = new List<Cell>();
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == 'E')
                {
                    enemies.Add(new Cell(x, y));
                    map[y, x] = '.';
                }
            }
        }
        return enemies;
    }

    static bool SameCell(Cell a, Cell b)
    {
        return a.X == b.X && a.Y == b.Y;
    }

    static int EnemyIndexAt(List<Cell> enemies, Cell c)
    {
        for (int i = 0; i < enemies.Count; i++)
        {
            if (SameCell(enemies[i], c))
            {
                return i;
            }
        }
        return -1;
    }

    static void Draw(char[,] map, Cell player, List<Cell> enemies)
    {
        Console.SetCursorPosition(0, 0);
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                Cell c = new Cell(x, y);
                if (SameCell(c, player))
                {
                    Console.Write('@');
                }
                else if (EnemyIndexAt(enemies, c) != -1)
                {
                    Console.Write('E');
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
            "####################",
            "#@.....#...........#",
            "#.####.#.#####.###.#",
            "#.#....#.....#...#.#",
            "#.#.######.#.###.#.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        int turn = 0;

        Console.CursorVisible = false;
        Console.Clear();

        while (true)
        {
            Draw(map, player, enemies);
            Console.WriteLine($"턴 {turn}  적 {enemies.Count}마리  Esc로 끝내기   ");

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

            Cell next = new Cell(player.X + dx, player.Y + dy);
            if (IsWalkable(map, next.X, next.Y))
            {
                player = next;
            }
            turn++;
        }

        Console.CursorVisible = true;
    }
```

**예상 출력** — 실행 직후 화면

```text
####################
#@.....#...........#
#.####.#.#####.###.#
#.#....#.....#...#.#
#.#.######.#.###.#.#
#...#....E.#.....#.#
###.#.####.#####.#.#
#.....#E.........#>#
####################
턴 0  적 2마리  Esc로 끝내기
```

**코드 해석**
- `FindChar`는 Chapter 13-6과 같고, `FindEnemies`는 Chapter 12-2와 같습니다. `@`를 찾은 뒤 `map[player.Y, player.X] = '.';`로 그 칸을 바닥으로 바꿉니다.
- `SameCell`은 Chapter 12-1의 `X`끼리, `Y`끼리 비교를 메서드로 묶은 것입니다. 이 장에서 자주 쓰므로 이름을 붙였습니다.
- `EnemyIndexAt`이 `-1`이 아니면 그 칸에 적이 있다는 뜻입니다. 그리기와, 뒤에서 잡혔는지 검사하는 데 함께 씁니다.
- `Draw`는 Chapter 03의 `DrawMap`처럼 커서를 `(0, 0)`으로 돌려 맵 전체를 덮어 그립니다. 다른 점은 `@` 다음에 적 `E`도 덧그린다는 것입니다.
- 플레이어 이동은 Chapter 03의 `dx`, `dy` 표와 `IsWalkable` 그대로입니다. 좌표 두 개 대신 `Cell next` 하나로 "가고 싶은 칸"을 계산했습니다.

### 14-2 적 한 마리가 BFS로 한 칸씩

적이 플레이어 쪽으로 간다는 것은 "적에서 플레이어까지의 최단 경로를 따라 **한 칸만** 간다"는 뜻입니다. Chapter 13의 `BuildPath`가 돌려주는 경로는 `path[0]`이 시작 칸, `path[1]`이 첫 걸음입니다. 그러니 적 위치에서 BFS를 돌리고 `path[1]`로 옮기면 됩니다. 매 턴 다시 BFS를 돌리므로 플레이어가 움직여도 새 위치를 따라갑니다.

경로가 두 칸보다 짧으면 옮길 곳이 없습니다. 이미 플레이어 칸이거나, 길이 없어 빈 목록인 경우입니다. 그때는 제자리를 돌려줍니다. 이 일을 하는 메서드를 `NextStepToward`라고 부릅니다. "~를 향한 다음 걸음"이라는 뜻입니다.

움직임을 숫자로 확인하기 위해, 키 입력 없이 플레이어는 가만히 두고 적 한 마리만 20턴 동안 움직여 봅니다. 14-1 코드에서 `Main`을 지우고 아래 메서드와 `Main`을 넣어 실행해 보세요.

```csharp
    static Cell NextStepToward(char[,] map, Cell from, Cell to)
    {
        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];
        int[,] dist = Bfs(map, from, parent);
        List<Cell> path = BuildPath(dist, parent, from, to);
        if (path.Count < 2)
        {
            return from;
        }
        return path[1];
    }

    static void Main()
    {
        string[] lines =
        {
            "####################",
            "#@.....#...........#",
            "#.####.#.#####.###.#",
            "#.#....#.....#...#.#",
            "#.#.######.#.###.#.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        Cell enemy = enemies[0];

        for (int turn = 1; turn <= 20; turn++)
        {
            enemy = NextStepToward(map, enemy, player);
            Console.WriteLine($"{turn}턴: 적 {enemy}");
            if (SameCell(enemy, player))
            {
                Console.WriteLine("플레이어를 잡았다!");
                break;
            }
        }
    }
```

**예상 출력**

```text
1턴: 적 (8, 5)
2턴: 적 (7, 5)
3턴: 적 (6, 5)
4턴: 적 (5, 5)
5턴: 적 (5, 6)
6턴: 적 (5, 7)
7턴: 적 (4, 7)
8턴: 적 (3, 7)
9턴: 적 (3, 6)
10턴: 적 (3, 5)
11턴: 적 (2, 5)
12턴: 적 (1, 5)
13턴: 적 (1, 4)
14턴: 적 (1, 3)
15턴: 적 (1, 2)
16턴: 적 (1, 1)
플레이어를 잡았다!
```

**코드 해석**
- `NextStepToward`는 적 칸 `from`에서 BFS를 돌리고, 플레이어 칸 `to`까지 경로를 만들어 `path[1]`을 돌려줍니다.
- `enemy = NextStepToward(map, enemy, player);`로 받아야 적이 움직입니다. `Cell`은 값 복사이기 때문입니다.
- 적이 `(5, 5)`에서 아래로 꺾어 `(5, 7)`을 돌아 올라옵니다. `(4, 5)`가 벽이라 바로 왼쪽으로 갈 수 없기 때문입니다. BFS가 벽을 돌아가는 길을 알아서 찾았습니다.
- 처음 거리가 16걸음이라 16턴째에 플레이어 칸에 닿습니다.

### 14-3 적이 여러 마리면: 거꾸로 한 번만 BFS

적이 한 마리면 14-2로 충분합니다. 그런데 적이 20마리라면 매 턴 BFS를 20번 돌려야 합니다. BFS 한 번은 맵의 걸을 수 있는 칸을 모두 한 번씩 꺼냅니다. 이 장의 맵은 바닥이 78칸이고, 바닥이 100칸쯤인 맵에 적이 20마리면 한 턴에 2000칸을 꺼냅니다. Chapter 02의 말로 하면 "적 수 × 칸 수"만큼 일이 늘어납니다. 맵이 커지고 적이 많아지면 키를 누를 때마다 게임이 멈칫하게 됩니다.

여기서 발상을 뒤집습니다. 이 맵에서는 어느 쪽으로든 한 걸음의 비용이 같으므로, **적에서 플레이어까지의 거리는 플레이어에서 적까지의 거리와 같습니다**. 그러면 적마다 BFS를 돌리는 대신, **플레이어에서 한 번만** BFS를 돌려 거리 배열을 만들어 둡니다. 이 배열에는 맵의 모든 칸마다 "여기서 플레이어까지 몇 걸음"이 적혀 있습니다. 이렇게 한 목표까지의 거리를 맵 전체에 적어 둔 배열을 **거리 지도**라고 부릅니다.

먼저 정말 같은지 확인해 봅시다. 14-1 코드에서 `Main`만 아래로 바꿔 실행해 보세요. 적마다 "적에서 출발한 BFS"와 "플레이어에서 출발한 BFS"의 값을 나란히 찍습니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "####################",
            "#@.....#...........#",
            "#.####.#.#####.###.#",
            "#.#....#.....#...#.#",
            "#.#.######.#.###.#.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];

        int[,] fromPlayer = Bfs(map, player, parent);

        foreach (Cell e in enemies)
        {
            int[,] fromEnemy = Bfs(map, e, parent);
            Console.WriteLine($"적 {e}: 적에서 출발 {fromEnemy[player.Y, player.X]}걸음, 플레이어에서 출발 {fromPlayer[e.Y, e.X]}걸음");
        }
    }
```

**예상 출력**

```text
적 (9, 5): 적에서 출발 16걸음, 플레이어에서 출발 16걸음
적 (7, 7): 적에서 출발 22걸음, 플레이어에서 출발 22걸음
```

**코드 해석**
- `fromPlayer`는 플레이어에서 한 번 돌린 거리 지도입니다. 적이 몇 마리든 이 배열 하나에서 `fromPlayer[e.Y, e.X]`로 읽습니다.
- `fromEnemy`는 비교하려고 적마다 따로 돌린 BFS입니다. 두 값이 모두 같습니다. 그러니 실제 게임에서는 `fromPlayer` 한 번이면 됩니다.
- 부모 배열 `parent`는 이번에는 쓰지 않지만 `Bfs`가 받으므로 하나 만들어 넘깁니다.

| 방법 | 매 턴 BFS 횟수 | 적 20마리, 바닥 100칸일 때 꺼내는 칸 |
|---|---|---|
| 적마다 BFS | 적 수만큼 | 약 2000칸 |
| 플레이어에서 한 번 | 1번 | 약 100칸 |

### 14-4 거리 지도로 여러 마리 움직이기

거리 지도가 있으면 적이 할 일은 간단합니다. 자기 이웃 네 칸의 거리 값을 보고, **지금보다 작은 값 중 가장 작은 칸**으로 한 칸 갑니다. 물이 낮은 곳으로 흐르듯 숫자가 줄어드는 쪽으로 가다 보면 거리 `0`인 플레이어 칸에 닿습니다.

적이 여러 마리면 한 가지를 더 정해야 합니다. 두 적이 같은 칸에 겹치면 화면에 한 마리로 보이고, 둘이 똑같이 움직여 영영 떨어지지 않습니다. 그래서 다른 적이 이미 있는 칸으로는 가지 않습니다. 갈 곳이 없으면 제자리입니다.

이 규칙을 `StepTowardPlayer` 메서드로 만듭니다. 몇 번째 적인지 `index`를 받아, 그 적이 갈 칸을 돌려줍니다. 14-3 코드에서 `Main` 위에 아래 메서드를 넣고 `Main`을 바꿔 실행해 보세요. 플레이어는 가만히 두고 적 두 마리를 4턴 움직입니다.

```csharp
    static Cell StepTowardPlayer(char[,] map, int[,] dist, List<Cell> enemies, int index)
    {
        Cell e = enemies[index];
        Cell best = e;
        int bestDist = dist[e.Y, e.X];

        for (int d = 0; d < 4; d++)
        {
            Cell n = new Cell(e.X + DirX[d], e.Y + DirY[d]);
            if (!IsWalkable(map, n.X, n.Y))
            {
                continue;
            }
            if (EnemyIndexAt(enemies, n) != -1)
            {
                continue;
            }
            if (dist[n.Y, n.X] < bestDist)
            {
                best = n;
                bestDist = dist[n.Y, n.X];
            }
        }
        return best;
    }

    static void Main()
    {
        string[] lines =
        {
            "####################",
            "#@.....#...........#",
            "#.####.#.#####.###.#",
            "#.#....#.....#...#.#",
            "#.#.######.#.###.#.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];

        int[,] dist = Bfs(map, player, parent);

        for (int turn = 1; turn <= 4; turn++)
        {
            for (int i = 0; i < enemies.Count; i++)
            {
                enemies[i] = StepTowardPlayer(map, dist, enemies, i);
            }
            Console.WriteLine($"{turn}턴: 적0 {enemies[0]} 남은 {dist[enemies[0].Y, enemies[0].X]}걸음, 적1 {enemies[1]} 남은 {dist[enemies[1].Y, enemies[1].X]}걸음");
        }
    }
```

**예상 출력**

```text
1턴: 적0 (8, 5) 남은 15걸음, 적1 (8, 7) 남은 21걸음
2턴: 적0 (7, 5) 남은 14걸음, 적1 (9, 7) 남은 20걸음
3턴: 적0 (6, 5) 남은 13걸음, 적1 (10, 7) 남은 19걸음
4턴: 적0 (5, 5) 남은 12걸음, 적1 (10, 6) 남은 18걸음
```

**코드 해석**
- `best`와 `bestDist`는 처음에 적의 지금 칸과 그 거리입니다. 이웃이 이보다 작을 때만 바뀌므로, 더 가까워지는 칸이 없으면 제자리를 돌려줍니다.
- 반복 안의 `continue`는 C# Chapter 06에서 본 대로 그 이웃을 건너뛰고 다음 방향으로 넘어갑니다. 벽이거나 다른 적이 있는 칸을 걸러 냅니다.
- 적이 벽으로 막혀 플레이어와 이어지지 않은 곳에 있으면, 적 칸과 이웃 칸이 모두 `-1`입니다. `-1`보다 작은 칸은 없으므로 적은 제자리에 머뭅니다. 따로 검사하지 않아도 갈 수 없는 적은 움직이지 않습니다.
- `enemies[i] = StepTowardPlayer(...)`로 하나씩 바꿔 넣습니다. 앞 번호 적이 먼저 움직이므로, 뒤 번호 적은 앞 적의 **새** 위치를 보고 피합니다.
- 두 적이 매 턴 남은 걸음이 1씩 줄어듭니다. 거리 지도는 반복 밖에서 한 번만 만들었고, 적마다 BFS를 돌리지 않았습니다. 플레이어가 움직이는 게임에서는 플레이어가 움직인 뒤 매 턴 한 번 다시 만듭니다.

### 14-5 잡히면 게임 오버: 완성

이제 모두 합칩니다. 한 턴은 두 차례로 나뉩니다. **플레이어 차례**에는 키를 읽어 움직이고, **적 차례**에는 플레이어 위치에서 거리 지도를 만들어 적을 한 칸씩 움직입니다. 게임이 끝나는 경우는 셋입니다.

| 언제 | 무엇을 검사 | 결과 |
|---|---|---|
| 플레이어가 움직인 뒤 | 그 칸에 적이 있나 | 적에게 뛰어들어 게임 오버 |
| 플레이어가 움직인 뒤 | 그 칸이 계단 `>`인가 | 탈출 성공 |
| 적이 움직인 뒤 | 플레이어 칸에 적이 있나 | 잡혀서 게임 오버 |

`StepTowardPlayer`는 다른 적이 있는 칸만 피하고 플레이어 칸은 피하지 않습니다. 플레이어 칸의 거리는 `0`으로 가장 작으므로, 바로 옆의 적은 그 칸으로 들어옵니다. 그것이 "잡혔다"입니다. 끝난 이유는 문자열 `result`에 담고, `result`가 빈 문자열 `""`인 동안 반복합니다.

14-4 코드에서 `Main`만 아래로 바꿔 실행해 보세요. 벽 쪽으로 키를 누르면 제자리에서 한 턴을 보내므로, 적을 원하는 쪽으로 끌어낸 뒤 빈길로 계단까지 달릴 수도 있습니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "####################",
            "#@.....#...........#",
            "#.####.#.#####.###.#",
            "#.#....#.....#...#.#",
            "#.#.######.#.###.#.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        int height = map.GetLength(0);
        int turn = 0;
        string result = "";

        Console.CursorVisible = false;
        Console.Clear();

        while (result == "")
        {
            Draw(map, player, enemies);
            Console.WriteLine($"턴 {turn}  방향키 또는 WASD로 이동, Esc로 끝내기   ");

            // 1. 플레이어 차례
            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                result = "그만두었습니다";
                break;
            }

            int dx = 0;
            int dy = 0;
            if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
            if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
            if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
            if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }

            Cell next = new Cell(player.X + dx, player.Y + dy);
            if (IsWalkable(map, next.X, next.Y))
            {
                player = next;
            }
            turn++;

            if (EnemyIndexAt(enemies, player) != -1)
            {
                result = "적에게 뛰어들었습니다. 게임 오버";
                break;
            }
            if (map[player.Y, player.X] == '>')
            {
                result = "계단으로 탈출했습니다!";
                break;
            }

            // 2. 적 차례
            Cell[,] parent = new Cell[height, map.GetLength(1)];
            int[,] dist = Bfs(map, player, parent);
            for (int i = 0; i < enemies.Count; i++)
            {
                enemies[i] = StepTowardPlayer(map, dist, enemies, i);
            }

            if (EnemyIndexAt(enemies, player) != -1)
            {
                result = "적에게 잡혔습니다. 게임 오버";
            }
        }

        Draw(map, player, enemies);
        Console.WriteLine($"턴 {turn}  {result}                    ");
        Console.CursorVisible = true;
    }
```

**예상 출력** — 아래쪽 키를 네 번 누른 뒤 오른쪽 키를 계속 눌러 기다린 경우의 마지막 화면

```text
####################
#......#...........#
#.####.#.#####.###.#
#.#....#.....#...#.#
#.#.######.#.###.#.#
#..@#E.....#.....#.#
###.#.####.#####.#.#
#.....#..........#>#
####################
턴 10  적에게 잡혔습니다. 게임 오버
```

**코드 해석**
- 반복 한 바퀴가 한 턴입니다. 주석 `1. 플레이어 차례`와 `2. 적 차례`로 순서를 나눴습니다. Chapter 11의 입력-갱신-그리기 루프에서 갱신을 둘로 나눈 모양입니다.
- 플레이어가 움직인 **직후**에 적과 계단을 검사합니다. 적 차례 전에 계단에 닿으면 적이 따라오기 전에 탈출합니다.
- 적 차례에서는 매 턴 플레이어의 **새** 위치로 `Bfs`를 한 번 돌리고, 그 `dist` 하나로 모든 적을 움직입니다.
- `Esc`, 탈출, 잡힘 모두 `result`에 문장을 넣고 `break`로 나옵니다. 반복 밖에서 마지막 화면과 `result`를 한 번 더 그립니다.
- 위 출력은 오른쪽이 벽인 칸에서 오른쪽 키를 누르며 기다리다 잡힌 장면입니다. 잡힌 칸에는 `@`가 그려져 적은 보이지 않습니다. `Draw`가 플레이어를 먼저 검사하기 때문입니다.
- 키를 잘 고르면 탈출할 수 있습니다. 곧장 계단으로 달리면 길목에서 적과 마주치지만, 벽 쪽 키로 여러 턴 기다려 적을 끌어들인 뒤 적이 오지 않는 길로 돌아 나가면 계단에 닿을 수 있습니다.

> **Unity에서는** 적에게 `NavMeshAgent` 컴포넌트를 붙이고 `agent.SetDestination(player.position);`을 부르면, 엔진이 길을 찾아 적을 플레이어 쪽으로 움직여 줍니다. 이 장의 `NextStepToward`를 엔진이 대신 해 주는 셈입니다. 적이 수백 마리인 게임에서는 14-4처럼 목표에서 한 번 거리 지도를 만들어 모두가 함께 쓰는 방법을 따로 만들어 쓰기도 하는데, 이것을 흐름 지도라는 뜻의 플로 필드라고 부릅니다.

## 연습문제

### 1. 두 턴에 한 번 움직이는 적

14-2의 적이 매 턴이 아니라 **두 턴에 한 번** 움직이도록 바꾸세요. 짝수 턴에만 움직입니다. `turn % 2 == 0`일 때만 `NextStepToward`를 부르고, 반복 횟수를 `40`으로 늘립니다. 입력은 없습니다.

```text
1턴: 적 (9, 5)
2턴: 적 (8, 5)
3턴: 적 (8, 5)
4턴: 적 (7, 5)
...
31턴: 적 (1, 2)
32턴: 적 (1, 1)
플레이어를 잡았다!
```

<details><summary>정답</summary>

14-2 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "####################",
            "#@.....#...........#",
            "#.####.#.#####.###.#",
            "#.#....#.....#...#.#",
            "#.#.######.#.###.#.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        Cell enemy = enemies[0];

        for (int turn = 1; turn <= 40; turn++)
        {
            if (turn % 2 == 0)
            {
                enemy = NextStepToward(map, enemy, player);
            }
            Console.WriteLine($"{turn}턴: 적 {enemy}");
            if (SameCell(enemy, player))
            {
                Console.WriteLine("플레이어를 잡았다!");
                break;
            }
        }
    }
```

16걸음을 가려면 32턴이 걸립니다. 나머지 연산 `%`는 C# Chapter 04에서 배웠습니다.

</details>

### 2. 가장 가까운 적까지의 걸음 수

14-5의 게임 화면 상태 줄에, 가장 가까운 적까지의 걸음 수를 함께 보여 주세요. 방향키 또는 `WASD`로 움직이고, 상태 줄은 매 턴 바뀝니다. 적 차례에 만든 `dist`에서 `dist[e.Y, e.X]`의 가장 작은 값을 찾습니다. 첫 화면에는 아직 `dist`가 없으므로, 반복에 들어가기 전에 한 번 만들어 둡니다.

아래쪽 키를 누를 때마다 상태 줄이 이렇게 바뀝니다.

```text
턴 0  가장 가까운 적 16걸음
턴 1  가장 가까운 적 14걸음
턴 2  가장 가까운 적 12걸음
턴 3  가장 가까운 적 10걸음
```

<details><summary>정답</summary>

14-5 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "####################",
            "#@.....#...........#",
            "#.####.#.#####.###.#",
            "#.#....#.....#...#.#",
            "#.#.######.#.###.#.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        int height = map.GetLength(0);
        int turn = 0;
        string result = "";
        Cell[,] parent = new Cell[height, map.GetLength(1)];
        int[,] dist = Bfs(map, player, parent);

        Console.CursorVisible = false;
        Console.Clear();

        while (result == "")
        {
            int nearest = -1;
            foreach (Cell e in enemies)
            {
                int d = dist[e.Y, e.X];
                if (d != -1 && (nearest == -1 || d < nearest))
                {
                    nearest = d;
                }
            }

            Draw(map, player, enemies);
            Console.WriteLine($"턴 {turn}  가장 가까운 적 {nearest}걸음   ");

            // 1. 플레이어 차례
            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                result = "그만두었습니다";
                break;
            }

            int dx = 0;
            int dy = 0;
            if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
            if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
            if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
            if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }

            Cell next = new Cell(player.X + dx, player.Y + dy);
            if (IsWalkable(map, next.X, next.Y))
            {
                player = next;
            }
            turn++;

            if (EnemyIndexAt(enemies, player) != -1)
            {
                result = "적에게 뛰어들었습니다. 게임 오버";
                break;
            }
            if (map[player.Y, player.X] == '>')
            {
                result = "계단으로 탈출했습니다!";
                break;
            }

            // 2. 적 차례
            parent = new Cell[height, map.GetLength(1)];
            dist = Bfs(map, player, parent);
            for (int i = 0; i < enemies.Count; i++)
            {
                enemies[i] = StepTowardPlayer(map, dist, enemies, i);
            }

            if (EnemyIndexAt(enemies, player) != -1)
            {
                result = "적에게 잡혔습니다. 게임 오버";
            }
        }

        Draw(map, player, enemies);
        Console.WriteLine($"턴 {turn}  {result}                    ");
        Console.CursorVisible = true;
    }
```

- `parent`와 `dist`를 반복 밖에서 한 번 만들어 두고, 적 차례에는 `Cell[,]`, `int[,]` 없이 새 값만 넣습니다. 그래야 다음 바퀴의 그리기에서 같은 `dist`를 읽습니다.
- 플레이어와 적이 서로 다가가므로 한 턴에 2걸음씩 줄어듭니다.
- `d != -1`은 플레이어와 이어지지 않은 적을 빼는 조건입니다.

</details>

### 3. 갇힌 적

14-4의 맵에 플레이어와 이어지지 않은 작은 방을 만들고, 그 안에 적 하나를 더 두세요. 그 적이 어떻게 움직일지 먼저 예상한 뒤 실행해 확인합니다. 입력은 없습니다. `lines`의 2번, 3번, 4번 줄을 아래처럼 바꿉니다. `(14, 3)`부터 `(16, 3)`까지가 사방이 벽인 방이 되고, 그 가운데에 적이 있습니다.

```text
"#.####.#.#########.#",
"#.#....#.....#.E.#.#",
"#.#.######.#.#####.#",
```

`FindEnemies`는 위 줄부터 찾으므로 방 안 적이 `enemies[0]`이 됩니다. 출력 줄에 세 적의 좌표와 `dist` 값을 함께 찍어, 방 안 적의 값이 `-1`인지 확인합니다.

```text
1턴: (15, 3) -1 (8, 5) 15 (8, 7) 21
2턴: (15, 3) -1 (7, 5) 14 (9, 7) 20
3턴: (15, 3) -1 (6, 5) 13 (10, 7) 19
4턴: (15, 3) -1 (5, 5) 12 (10, 6) 18
```

<details><summary>정답</summary>

14-4 코드에서 `Main`만 아래로 바꿉니다.

```csharp
    static void Main()
    {
        string[] lines =
        {
            "####################",
            "#@.....#...........#",
            "#.####.#.#########.#",
            "#.#....#.....#.E.#.#",
            "#.#.######.#.#####.#",
            "#...#....E.#.....#.#",
            "###.#.####.#####.#.#",
            "#.....#E.........#>#",
            "####################"
        };

        char[,] map = LoadMap(lines);
        Cell player = FindChar(map, '@');
        map[player.Y, player.X] = '.';
        List<Cell> enemies = FindEnemies(map);
        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];

        int[,] dist = Bfs(map, player, parent);

        for (int turn = 1; turn <= 4; turn++)
        {
            for (int i = 0; i < enemies.Count; i++)
            {
                enemies[i] = StepTowardPlayer(map, dist, enemies, i);
            }
            Console.Write($"{turn}턴:");
            foreach (Cell e in enemies)
            {
                Console.Write($" {e} {dist[e.Y, e.X]}");
            }
            Console.WriteLine();
        }
    }
```

닫힌 방의 칸은 플레이어에서 BFS가 닿지 않아 모두 `-1`입니다. 적의 지금 거리 `bestDist`도 `-1`이고, 이웃 중 `-1`보다 작은 값은 없으므로 `StepTowardPlayer`가 제자리를 돌려줍니다. 나머지 두 적은 14-4와 똑같이 움직입니다.

</details>

---

[<< 이전 문서](./13-bfs-shortest-path.md) / [다음 문서 >>](./15-random-walk-dungeon.md)

[상위 문서로 돌아가기](./README.md)
