# Chapter 16 콘솔 미니 로그라이크

## 학습 목표
- Chapter 03부터 15까지 만든 메서드를 한 프로그램에 모아, 역할별 메서드와 게임 상태 필드로 코드를 나눌 수 있다.
- 랜덤 워크 던전, 상태 머신 적, 거리 지도 추적, 가중치 드롭, 계단으로 다음 층을 잇는 턴제 로그라이크를 완성할 수 있다.
- 완성한 게임에 규칙을 하나 더해 보고, 어떤 메서드를 고치면 되는지 설명할 수 있다.

## 본문

### 16-1 만들 게임과 코드 구성

지금까지 장마다 따로 만든 것을 한 게임으로 합칩니다. 들어갈 때마다 모양이 바뀌는 던전을 내려가며 적을 물리치고 금화를 모아, 3층 계단까지 내려가면 탈출하는 게임입니다. 이런 게임을 처음 유행시킨 옛 게임의 이름을 따서 **로그라이크**라고 부릅니다.

먼저 규칙을 표로 정합니다. Chapter 10에서 전이표를 먼저 적었던 것처럼, 규칙을 먼저 적어 두면 코드를 쓰다가 길을 잃지 않습니다.

| 규칙 | 내용 | 쓰는 장 |
|---|---|---|
| 던전 | 가로 40, 세로 14, 바닥 40%를 랜덤 워크로 판다 | Chapter 15 |
| 배치 | 시작 칸, 계단 `>`, 금화 `$` 4개. 적은 시작 칸에서 6걸음 이상 떨어진 곳에 `2 + 층`마리 | Chapter 15, 13 |
| 이동 | 방향키 또는 `WASD`로 한 칸. 다른 키는 제자리에서 한 턴 쉰다 | Chapter 03 |
| 적 | `Patrol`은 아무 데나 한 칸, `Chase`는 거리 지도를 따라 한 칸, `Attack`은 플레이어 HP를 2 깎는다 | Chapter 10, 14 |
| 전투 | 적 칸으로 움직이면 공격. 적 HP 5, 한 번에 3 | 이 장 |
| 드롭 | 적이 쓰러지면 `없음 5, 금화 3, 물약 2` 가중치로 뽑아 그 칸에 `$`나 `!`를 놓는다 | Chapter 09 |
| 줍기 | `$`는 금화 10, `!`는 HP 5 회복. 최대 HP는 20 | 이 장 |
| 끝 | HP가 0 이하면 게임 오버, 3층 계단에 닿으면 탈출 | Chapter 14 |

코드는 **메서드를 역할별로 나눠** 씁니다. 한 `Main`에 모든 것을 넣으면 몇백 줄이 되어 어디를 고칠지 찾기 어렵습니다. 아래 표가 이 장에서 쓰는 메서드 지도입니다. 앞 장에서 그대로 가져오는 메서드가 절반이 넘습니다.

| 역할 | 메서드 | 어디서 왔나 |
|---|---|---|
| 길 찾기 | `IsWalkable`, `Bfs` | Chapter 03, 13 그대로 |
| 던전 | `FillWalls`, `GenerateDungeon`, `FloorCells`, `PlaceRandom` | Chapter 15 그대로 |
| 뽑기 | `PickIndex`, `TakeRandom` | Chapter 09 그대로, Chapter 15에서 나눔 |
| 층 만들기 | `NewFloor`, `DistanceFromPlayer` | 16-2 |
| 그리기 | `SameCell`, `EnemyIndexAt`, `Draw` | Chapter 14를 고침, 16-3 |
| 플레이어 차례 | `PlayerTurn` | 16-3, 16-6 |
| 적 차례 | `NextState`, `IsFreeForEnemy`, `Wander`, `StepTowardPlayer`, `EnemyTurn` | Chapter 10, 14를 고침, 16-4 |
| 전투 | `AttackEnemy` | 16-5 |
| 게임 루프 | `Main` | 16-3 |

메서드가 많아지면 맵, 플레이어 위치, 적 목록, HP를 메서드마다 매개변수로 넘기기가 번거롭습니다. 그래서 게임 전체가 함께 쓰는 값은 C# Chapter 11의 **`static` 필드**로 `Program` 안에 한 번만 둡니다. 이 값들을 **게임 상태**라고 부릅니다. 규칙에 나오는 숫자는 Chapter 10처럼 `const`로 이름을 붙여, 난이도를 바꿀 때 이 부분만 고치면 되게 합니다.

새 프로젝트를 만들고, 파일 맨 위에 `using System;`과 `using System.Collections.Generic;`을 적은 뒤 Chapter 12의 `struct Cell`을 그대로 붙여 넣습니다. 그 아래에 다음 `enum`과 `class Enemy`를 넣습니다.

```csharp
enum MonsterState
{
    Patrol,
    Chase,
    Attack
}

class Enemy
{
    public Cell Pos;
    public int Hp;
    public MonsterState State;

    public Enemy(Cell pos, int hp)
    {
        Pos = pos;
        Hp = hp;
        State = MonsterState.Patrol;
    }
}
```

이어서 `class Program`을 열고 규칙 숫자와 게임 상태를 적습니다. 이 아래에 다음 소절의 메서드들을 차례로 넣어 갑니다.

```csharp
class Program
{
    // 규칙 숫자
    const int Width = 40;
    const int Height = 14;
    const float FloorRatio = 0.4f;
    const int LastFloor = 3;
    const int MaxHp = 20;
    const int PlayerDamage = 3;
    const int EnemyHp = 5;
    const int EnemyDamage = 2;
    const int DetectRange = 6;
    const int LoseRange = 10;
    const int SafeDistance = 6;

    static int[] DirX = { 0, 0, -1, 1 };
    static int[] DirY = { -1, 1, 0, 0 };

    static string[] DropNames = { "없음", "금화", "물약" };
    static int[] DropWeights = { 5, 3, 2 };

    // 게임 상태
    static Random random;
    static char[,] dungeon;
    static Cell player;
    static List<Enemy> enemies;
    static int hp;
    static int gold;
    static int floor;
    static string message;
    static bool cleared;
```

**코드 해석**
- `MonsterState`는 Chapter 10의 네 상태에서 `Idle`을 뺐습니다. 이 게임의 적은 처음부터 돌아다니므로 대기 상태가 필요 없습니다.
- 적은 `struct`가 아니라 `class Enemy`로 만들었습니다. C# Chapter 25에서 본 대로 `List`에 든 `struct`는 꺼낼 때마다 복사본이라 "꺼내서 고치고 다시 넣기"를 해야 합니다. 적은 위치, HP, 상태를 매 턴 고치므로 참조로 다루는 `class`가 편합니다. `e.Hp -= 3;`처럼 고치면 목록 안의 적이 바로 바뀝니다.
- `Enemy`의 생성자는 위치와 HP를 받고, 상태는 늘 `Patrol`에서 시작합니다.
- 맵 필드 이름은 `map`이 아니라 `dungeon`입니다. 앞 장에서 가져온 메서드들이 매개변수 이름으로 `map`을 쓰므로, 같은 이름으로 헷갈리지 않게 했습니다.
- `DropNames`와 `DropWeights`는 Chapter 09의 드롭 테이블입니다. 같은 인덱스끼리 짝입니다.
- `message`는 그 턴에 일어난 일을 화면 아래 한 줄로 보여 주는 문자열이고, `cleared`는 마지막 층 계단에 닿았는지입니다.

### 16-2 던전 생성과 배치

한 층을 만드는 일은 `NewFloor` 하나에 모읍니다. 던전을 만들고, 빈 바닥 목록을 만들고, 플레이어와 계단과 금화를 놓고, 적을 놓습니다. 계단으로 내려갈 때도 이 메서드를 다시 부르기만 하면 새 층이 됩니다.

먼저 앞 장의 메서드를 `Program` 안에 붙여 넣습니다. Chapter 13의 `IsWalkable`, `Bfs`, Chapter 15의 `FillWalls`, `GenerateDungeon`, `FloorCells`, Chapter 09의 `PickIndex`입니다. 내용은 한 글자도 바꾸지 않습니다. Chapter 15의 `PlaceRandom`만은 둘로 나눕니다. 플레이어와 적은 맵에 글자를 적지 않고 좌표만 필요하기 때문입니다. "목록에서 한 칸 뽑아 빼기"를 `TakeRandom`으로 떼어 내고, `PlaceRandom`은 그것을 불러 글자를 적게 고칩니다.

```csharp
    static Cell TakeRandom(List<Cell> freeCells, Random random)
    {
        int index = random.Next(freeCells.Count);
        Cell picked = freeCells[index];
        freeCells.RemoveAt(index);
        return picked;
    }

    static Cell PlaceRandom(char[,] map, List<Cell> freeCells, char c, Random random)
    {
        Cell picked = TakeRandom(freeCells, random);
        map[picked.Y, picked.X] = c;
        return picked;
    }
```

플레이어 위치에서 거리 지도를 만드는 일은 배치와 적 차례 두 곳에서 쓰므로 메서드로 만들어 둡니다.

```csharp
    static int[,] DistanceFromPlayer()
    {
        Cell[,] parent = new Cell[dungeon.GetLength(0), dungeon.GetLength(1)];
        return Bfs(dungeon, player, parent);
    }
```

이제 `NewFloor`입니다. 적을 놓기 전에, 빈 바닥 목록에서 플레이어와 가까운 칸을 뺍니다. 시작하자마자 적이 옆에 붙어 있으면 불공평하기 때문입니다. 지우면서 도는 반복이므로 Chapter 12-3처럼 **뒤에서부터** 돕니다.

```csharp
    static void NewFloor()
    {
        dungeon = GenerateDungeon(Width, Height, FloorRatio, random);
        List<Cell> freeCells = FloorCells(dungeon);

        player = TakeRandom(freeCells, random);
        PlaceRandom(dungeon, freeCells, '>', random);
        for (int i = 0; i < 4; i++)
        {
            PlaceRandom(dungeon, freeCells, '$', random);
        }

        int[,] dist = DistanceFromPlayer();
        for (int i = freeCells.Count - 1; i >= 0; i--)
        {
            Cell c = freeCells[i];
            if (dist[c.Y, c.X] < SafeDistance)
            {
                freeCells.RemoveAt(i);
            }
        }

        enemies = new List<Enemy>();
        int enemyCount = 2 + floor;
        for (int i = 0; i < enemyCount && freeCells.Count > 0; i++)
        {
            enemies.Add(new Enemy(TakeRandom(freeCells, random), EnemyHp));
        }
        message = $"{floor}층에 내려왔다";
    }
```

**코드 해석**
- `GenerateDungeon(Width, Height, FloorRatio, random)`에 게임 상태의 `random`을 넘깁니다. 게임 내내 `Random` 객체 하나를 함께 쓰므로, `Main`에서 시드를 정하면 던전, 배치, 적의 움직임, 드롭까지 모두 재현됩니다.
- `player = TakeRandom(freeCells, random);`은 맵에 `@`를 적지 않고 좌표만 받습니다. Chapter 03 이후의 약속대로 플레이어는 맵 배열 밖에서 따로 그립니다.
- `dist[c.Y, c.X] < SafeDistance`인 칸을 목록에서 뺍니다. 이어진 칸만 남기도록 `-1`인 칸도 이 조건에 걸려 함께 빠집니다. Chapter 15에서 본 대로 이 던전은 끊긴 곳이 없으므로 실제로는 가까운 칸만 빠집니다.
- 적 수는 `2 + floor`라서 1층 3마리, 2층 4마리, 3층 5마리입니다. 반복 조건의 `freeCells.Count > 0`은 놓을 칸이 다 떨어지면 멈추는 안전장치입니다.

### 16-3 그리기와 턴 루프

그리기는 Chapter 14의 `Draw`와 같습니다. 다른 점은 적이 `Cell`이 아니라 `Enemy`라서 `enemies[i].Pos`로 위치를 읽는다는 것과, 맵 아래에 상태 줄과 메시지 줄을 그린다는 것입니다. 메시지는 한 번 보여 준 뒤 빈 문자열로 지웁니다. `SetCursorPosition`과 `CursorVisible`은 C# Chapter 24에서 쓴 그대로입니다. 뒤에 붙인 공백은 앞 턴의 긴 글자를 덮기 위한 것입니다.

```csharp
    static bool SameCell(Cell a, Cell b)
    {
        return a.X == b.X && a.Y == b.Y;
    }

    static int EnemyIndexAt(Cell c)
    {
        for (int i = 0; i < enemies.Count; i++)
        {
            if (SameCell(enemies[i].Pos, c))
            {
                return i;
            }
        }
        return -1;
    }

    static void Draw()
    {
        Console.SetCursorPosition(0, 0);
        for (int y = 0; y < Height; y++)
        {
            for (int x = 0; x < Width; x++)
            {
                Cell c = new Cell(x, y);
                if (SameCell(c, player))
                {
                    Console.Write('@');
                }
                else if (EnemyIndexAt(c) != -1)
                {
                    Console.Write('E');
                }
                else
                {
                    Console.Write(dungeon[y, x]);
                }
            }
            Console.WriteLine();
        }
        Console.WriteLine($"{floor}층  HP {hp}/{MaxHp}  금화 {gold}  적 {enemies.Count}      ");
        Console.WriteLine(message + "                              ");
        message = "";
    }
```

플레이어 차례는 `PlayerTurn`입니다. 키로 방향을 정하고, 가려는 칸에 적이 있으면 공격하고, 벽이 아니면 움직입니다. 도착한 칸이 금화나 물약이면 줍습니다. 계단 처리는 16-6에서 더합니다.

```csharp
    static void PlayerTurn(ConsoleKey key)
    {
        int dx = 0;
        int dy = 0;
        if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
        if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
        if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
        if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }
        if (dx == 0 && dy == 0)
        {
            message = "숨을 고른다";
            return;
        }

        Cell target = new Cell(player.X + dx, player.Y + dy);
        int index = EnemyIndexAt(target);
        if (index != -1)
        {
            AttackEnemy(index);
            return;
        }
        if (!IsWalkable(dungeon, target.X, target.Y))
        {
            return;
        }

        player = target;
        char ground = dungeon[player.Y, player.X];
        if (ground == '$')
        {
            gold += 10;
            dungeon[player.Y, player.X] = '.';
            message = "금화 10개를 주웠다";
        }
        else if (ground == '!')
        {
            hp += 5;
            if (hp > MaxHp) { hp = MaxHp; }
            dungeon[player.Y, player.X] = '.';
            message = "물약을 마셨다. HP +5";
        }
    }
```

마지막으로 게임 루프 `Main`입니다. Chapter 14-5와 같은 모양으로, 한 바퀴가 그리기, 플레이어 차례, 적 차례입니다.

```csharp
    static void Main()
    {
        random = new Random(2026);
        hp = MaxHp;
        gold = 0;
        floor = 1;
        cleared = false;
        NewFloor();

        Console.CursorVisible = false;
        Console.Clear();
        string result = "";

        while (result == "")
        {
            Draw();

            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                result = "그만두었습니다";
                break;
            }

            PlayerTurn(key);
            if (cleared)
            {
                result = $"{LastFloor}층을 모두 내려가 탈출했습니다!";
                break;
            }

            EnemyTurn();
            if (hp <= 0)
            {
                result = "쓰러졌습니다. 게임 오버";
            }
        }

        Draw();
        Console.WriteLine($"{result}  모은 금화 {gold}");
        Console.CursorVisible = true;
    }
```

`AttackEnemy`와 `EnemyTurn`은 다음 소절에서 만듭니다. 지금 실행해 보려면 `Main` 위에 아래 빈 메서드 두 개를 임시로 넣으세요. 실행하면 던전이 그려지고 방향키로 돌아다니며 금화를 주울 수 있습니다. 적은 아직 움직이지 않고, 적 쪽으로 가도 아무 일이 없습니다.

```csharp
    static void AttackEnemy(int index)
    {
    }

    static void EnemyTurn()
    {
    }
```

**예상 출력** — 실행 직후 화면. 시드 `2026`이라 누구나 같은 던전이 나옴

```text
########################################
#####......#######.........#E..#########
#####>........##...E...........#########
####.............##.$....E.###.#########
####....##.##....##....##...##.....#####
#####.#.####.......##...##..#####$.#####
#############...........##..#..##..#####
#############.##........###.......######
##################...######.......######
################.....#######....########
################.$...####.....##########
##############......#####..@..##########
#############..$#..########...##########
########################################
1층  HP 20/20  금화 0  적 3
1층에 내려왔다
```

**코드 해석**
- `PlayerTurn`의 `if (dx == 0 && dy == 0)`은 방향키가 아닌 키입니다. 메시지만 남기고 `return`해서 그 턴을 쉽니다. 적은 그대로 한 턴 움직이므로, 일부러 기다려 적을 끌어들일 때 씁니다.
- 가려는 칸 `target`에 적이 있으면 움직이지 않고 `AttackEnemy`를 부른 뒤 `return`합니다. 로그라이크에서는 적에게 부딪히는 것이 공격입니다.
- 금화나 물약을 주우면 그 칸을 `'.'`으로 바꿔, 다시 밟아도 또 줍지 않게 합니다. 물약은 `MaxHp`를 넘지 않게 자릅니다.
- `Main`은 처음에 게임 상태를 모두 정한 뒤 `NewFloor()`로 1층을 만듭니다. 시드를 바꾸면 다른 던전에서 시작합니다. `new Random()`으로 두면 실행할 때마다 다른 던전이 나옵니다.
- 반복 안의 순서는 Chapter 14-5와 같습니다. 플레이어 차례 뒤에 탈출을 먼저 검사하고, 적 차례 뒤에 HP를 검사합니다.

### 16-4 적 상태 머신과 추적

적 차례에는 적마다 Chapter 10의 상태 머신을 돌립니다. 판단에 쓰는 거리는 Chapter 10의 복도 위 칸 수가 아니라, Chapter 14의 거리 지도에서 읽은 **걸음 수**입니다. 그래서 벽 너머 가까이 있어도 돌아가는 길이 멀면 아직 발견하지 못합니다. 거리 지도는 적 차례마다 한 번만 만들고 모든 적이 함께 씁니다.

| 현재 상태 | 조건 | 다음 상태 |
|---|---|---|
| Patrol | 걸음 수가 `DetectRange` 6 이하 | Chase |
| Chase | 걸음 수가 1, 즉 바로 옆 | Attack |
| Chase | 걸음 수가 `LoseRange` 10 초과이거나 길이 없음 | Patrol |
| Attack | 걸음 수가 1이 아님 | Chase |

상태마다 하는 일은 셋입니다. `Patrol`은 `Wander`로 네 방향 중 하나를 뽑아 한 칸 갑니다. `Chase`는 Chapter 14-4의 `StepTowardPlayer`처럼 거리가 줄어드는 칸으로 갑니다. `Attack`은 플레이어 HP를 깎습니다. 적이 갈 수 있는 칸인지는 `IsFreeForEnemy` 한 곳에서 묻습니다. 벽이 아니고, 다른 적이 없고, 플레이어 칸도 아니어야 합니다. 이 게임에서는 적이 플레이어 칸으로 들어오는 대신 옆에서 공격합니다.

16-3에서 넣은 임시 `EnemyTurn`을 지우고, 아래 메서드들을 넣어 실행해 보세요. 이제 적이 돌아다니다 플레이어를 발견하면 쫓아와 때립니다. 아직 반격할 수 없으므로 HP가 0이 되면 게임 오버입니다.

```csharp
    static MonsterState NextState(MonsterState state, int distance)
    {
        switch (state)
        {
            case MonsterState.Patrol:
                if (distance != -1 && distance <= DetectRange) { return MonsterState.Chase; }
                return MonsterState.Patrol;

            case MonsterState.Chase:
                if (distance == 1) { return MonsterState.Attack; }
                if (distance == -1 || distance > LoseRange) { return MonsterState.Patrol; }
                return MonsterState.Chase;

            case MonsterState.Attack:
                if (distance != 1) { return MonsterState.Chase; }
                return MonsterState.Attack;

            default:
                return state;
        }
    }

    static bool IsFreeForEnemy(Cell c)
    {
        return IsWalkable(dungeon, c.X, c.Y) && EnemyIndexAt(c) == -1 && !SameCell(c, player);
    }

    static void Wander(Enemy e)
    {
        int d = random.Next(4);
        Cell next = new Cell(e.Pos.X + DirX[d], e.Pos.Y + DirY[d]);
        if (IsFreeForEnemy(next))
        {
            e.Pos = next;
        }
    }

    static void StepTowardPlayer(Enemy e, int[,] dist)
    {
        Cell best = e.Pos;
        int bestDist = dist[e.Pos.Y, e.Pos.X];
        for (int d = 0; d < 4; d++)
        {
            Cell n = new Cell(e.Pos.X + DirX[d], e.Pos.Y + DirY[d]);
            if (IsFreeForEnemy(n) && dist[n.Y, n.X] < bestDist)
            {
                best = n;
                bestDist = dist[n.Y, n.X];
            }
        }
        e.Pos = best;
    }

    static void EnemyTurn()
    {
        int[,] dist = DistanceFromPlayer();
        foreach (Enemy e in enemies)
        {
            int distance = dist[e.Pos.Y, e.Pos.X];
            MonsterState next = NextState(e.State, distance);
            if (next != e.State)
            {
                e.State = next;
                if (next == MonsterState.Chase)
                {
                    message = "적이 당신을 발견했다!";
                }
            }

            switch (e.State)
            {
                case MonsterState.Patrol:
                    Wander(e);
                    break;
                case MonsterState.Chase:
                    StepTowardPlayer(e, dist);
                    break;
                case MonsterState.Attack:
                    hp -= EnemyDamage;
                    message = $"적에게 맞았다. HP -{EnemyDamage}";
                    break;
            }
        }
    }
```

**코드 해석**
- `NextState`는 Chapter 10-3과 같은 모양입니다. 거리 `-1`은 길이 없다는 뜻이므로 `Patrol`에서 `distance != -1`을 먼저 확인합니다.
- `foreach (Enemy e in enemies)` 안에서 `e.Pos = next;`처럼 적을 고칠 수 있습니다. `Enemy`가 `class`라서 `e`가 목록 안의 그 적 자체를 가리키기 때문입니다. Chapter 12-2의 `struct Cell` 목록이라면 컴파일 오류가 났을 자리입니다.
- 상태가 `Chase`로 **바뀌는 순간에만** 메시지를 남깁니다. Chapter 10-5의 진입 처리입니다.
- `StepTowardPlayer`는 Chapter 14-4와 같은 생각입니다. 거리 지도가 매개변수로 들어오고, 이동은 `e.Pos = best;`로 바로 고칩니다.
- 앞 적이 먼저 움직이므로 뒤 적은 `IsFreeForEnemy`에서 앞 적의 새 위치를 보고 피합니다.

### 16-5 전투와 가중치 랜덤 드롭

플레이어가 적 칸으로 움직이면 `PlayerTurn`이 `AttackEnemy(index)`를 부릅니다. 적 HP를 `PlayerDamage`만큼 깎고, 0 이하가 되면 목록에서 빼고 드롭을 뽑습니다. 드롭은 Chapter 09의 `PickIndex`에 `DropWeights`를 넘겨 인덱스를 받습니다. `1`이면 금화, `2`면 물약을 적이 쓰러진 칸에 놓습니다. 플레이어가 그 칸으로 가면 16-3의 줍기 코드가 처리합니다.

16-3에서 넣은 임시 `AttackEnemy`를 지우고 아래로 바꿔 실행해 보세요. 이제 적에게 부딪혀 싸울 수 있습니다.

```csharp
    static void AttackEnemy(int index)
    {
        Enemy e = enemies[index];
        e.Hp -= PlayerDamage;
        message = $"적을 때렸다. 적 HP {e.Hp}";
        if (e.Hp > 0)
        {
            return;
        }

        enemies.RemoveAt(index);
        int drop = PickIndex(DropWeights, random);
        message = $"적을 쓰러뜨렸다. 드롭: {DropNames[drop]}";
        if (dungeon[e.Pos.Y, e.Pos.X] == '.')
        {
            if (drop == 1) { dungeon[e.Pos.Y, e.Pos.X] = '$'; }
            if (drop == 2) { dungeon[e.Pos.Y, e.Pos.X] = '!'; }
        }
    }
```

**코드 해석**
- `Enemy e = enemies[index];`로 꺼낸 `e`는 목록 안의 그 적입니다. `e.Hp -= PlayerDamage;`가 바로 목록의 적을 바꿉니다.
- 적 HP가 5, 공격이 3이라 두 번 때려야 쓰러집니다. 그 사이 적도 한 번 반격하므로, 적 한 마리를 잡는 데 HP 2쯤이 듭니다.
- `enemies.RemoveAt(index);`로 빼기 전에 `e`에 담아 두었으므로, 뺀 뒤에도 `e.Pos`로 쓰러진 자리를 알 수 있습니다.
- 쓰러진 칸이 바닥 `'.'`일 때만 드롭을 놓습니다. 적이 금화 칸 위에서 쓰러졌는데 물약을 놓아 금화를 덮어쓰는 일을 막습니다.
- 공격은 `PlayerTurn` 안에서 일어나므로 같은 반복 안의 `EnemyTurn`보다 먼저입니다. 두 번째 공격으로 쓰러진 적은 반격하지 못합니다.

### 16-6 계단으로 다음 층

계단 `>`에 닿으면 `floor`를 1 올리고 `NewFloor()`를 부릅니다. 16-2에서 층 만들기를 한 메서드에 모아 두었기 때문에, 다음 층으로 가는 코드는 이 두 줄이면 끝입니다. HP, 금화, `random`은 게임 상태 필드라서 `NewFloor`가 건드리지 않고 그대로 이어집니다. 마지막 층의 계단이면 새 층을 만들지 않고 `cleared`를 `true`로 바꿉니다. `Main`의 반복이 이것을 보고 탈출로 끝냅니다.

16-3의 `PlayerTurn`에서 물약을 줍는 `else if` 블록 바로 아래, 메서드의 마지막 `}` 앞에 아래 블록을 넣으세요.

```csharp
        else if (ground == '>')
        {
            if (floor == LastFloor)
            {
                cleared = true;
            }
            else
            {
                floor++;
                NewFloor();
            }
        }
```

**코드 해석**
- 계단 칸은 바꾸지 않습니다. 다음 층으로 가면 `dungeon`이 통째로 새 맵이 되기 때문입니다.
- `NewFloor`가 `enemies`를 새 목록으로 만들므로, 앞 층의 적은 따라오지 않습니다. 적 수는 `2 + floor`라 층이 깊을수록 늘어납니다.
- 계단에 닿은 턴에도 `Main`에서 `EnemyTurn()`이 이어서 불립니다. 새 층의 적은 6걸음 이상 떨어져 있으므로 바로 공격당하지는 않습니다.

### 16-7 전체 코드

지금까지 넣은 것을 모두 합친 전체 코드입니다. 소절을 따라 입력했다면 이 코드와 비교해 빠진 곳을 찾으세요. 메서드 위의 주석 줄은 어느 장, 어느 소절에서 온 코드인지 표시합니다.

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

enum MonsterState
{
    Patrol,
    Chase,
    Attack
}

class Enemy
{
    public Cell Pos;
    public int Hp;
    public MonsterState State;

    public Enemy(Cell pos, int hp)
    {
        Pos = pos;
        Hp = hp;
        State = MonsterState.Patrol;
    }
}

class Program
{
    // 규칙 숫자
    const int Width = 40;
    const int Height = 14;
    const float FloorRatio = 0.4f;
    const int LastFloor = 3;
    const int MaxHp = 20;
    const int PlayerDamage = 3;
    const int EnemyHp = 5;
    const int EnemyDamage = 2;
    const int DetectRange = 6;
    const int LoseRange = 10;
    const int SafeDistance = 6;

    static int[] DirX = { 0, 0, -1, 1 };
    static int[] DirY = { -1, 1, 0, 0 };

    static string[] DropNames = { "없음", "금화", "물약" };
    static int[] DropWeights = { 5, 3, 2 };

    // 게임 상태
    static Random random;
    static char[,] dungeon;
    static Cell player;
    static List<Enemy> enemies;
    static int hp;
    static int gold;
    static int floor;
    static string message;
    static bool cleared;

    // ---------- Chapter 13: 길 찾기 ----------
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

    static int[,] DistanceFromPlayer()
    {
        Cell[,] parent = new Cell[dungeon.GetLength(0), dungeon.GetLength(1)];
        return Bfs(dungeon, player, parent);
    }

    // ---------- Chapter 15: 던전 만들기 ----------
    static char[,] FillWalls(int width, int height)
    {
        char[,] map = new char[height, width];
        for (int y = 0; y < height; y++)
        {
            for (int x = 0; x < width; x++)
            {
                map[y, x] = '#';
            }
        }
        return map;
    }

    static char[,] GenerateDungeon(int width, int height, float floorRatio, Random random)
    {
        char[,] map = FillWalls(width, height);
        int target = (int)((width - 2) * (height - 2) * floorRatio);
        int floorCount = 0;
        int steps = 0;

        Cell walker = new Cell(width / 2, height / 2);
        map[walker.Y, walker.X] = '.';
        floorCount++;

        while (floorCount < target && steps < 100000)
        {
            steps++;
            int d = random.Next(4);
            int nx = walker.X + DirX[d];
            int ny = walker.Y + DirY[d];
            if (nx >= 1 && nx <= width - 2 && ny >= 1 && ny <= height - 2)
            {
                walker = new Cell(nx, ny);
                if (map[ny, nx] == '#')
                {
                    map[ny, nx] = '.';
                    floorCount++;
                }
            }
        }
        return map;
    }

    static List<Cell> FloorCells(char[,] map)
    {
        List<Cell> cells = new List<Cell>();
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] == '.')
                {
                    cells.Add(new Cell(x, y));
                }
            }
        }
        return cells;
    }

    static Cell TakeRandom(List<Cell> freeCells, Random random)
    {
        int index = random.Next(freeCells.Count);
        Cell picked = freeCells[index];
        freeCells.RemoveAt(index);
        return picked;
    }

    static Cell PlaceRandom(char[,] map, List<Cell> freeCells, char c, Random random)
    {
        Cell picked = TakeRandom(freeCells, random);
        map[picked.Y, picked.X] = c;
        return picked;
    }

    // ---------- Chapter 09: 가중치 랜덤 ----------
    static int PickIndex(int[] weights, Random random)
    {
        int total = 0;
        for (int i = 0; i < weights.Length; i++)
        {
            total += weights[i];
        }

        int roll = random.Next(total);
        for (int i = 0; i < weights.Length; i++)
        {
            if (roll < weights[i])
            {
                return i;
            }
            roll -= weights[i];
        }
        return weights.Length - 1;
    }

    // ---------- 16-2: 층 만들기 ----------
    static void NewFloor()
    {
        dungeon = GenerateDungeon(Width, Height, FloorRatio, random);
        List<Cell> freeCells = FloorCells(dungeon);

        player = TakeRandom(freeCells, random);
        PlaceRandom(dungeon, freeCells, '>', random);
        for (int i = 0; i < 4; i++)
        {
            PlaceRandom(dungeon, freeCells, '$', random);
        }

        int[,] dist = DistanceFromPlayer();
        for (int i = freeCells.Count - 1; i >= 0; i--)
        {
            Cell c = freeCells[i];
            if (dist[c.Y, c.X] < SafeDistance)
            {
                freeCells.RemoveAt(i);
            }
        }

        enemies = new List<Enemy>();
        int enemyCount = 2 + floor;
        for (int i = 0; i < enemyCount && freeCells.Count > 0; i++)
        {
            enemies.Add(new Enemy(TakeRandom(freeCells, random), EnemyHp));
        }
        message = $"{floor}층에 내려왔다";
    }

    // ---------- 16-3: 그리기 ----------
    static bool SameCell(Cell a, Cell b)
    {
        return a.X == b.X && a.Y == b.Y;
    }

    static int EnemyIndexAt(Cell c)
    {
        for (int i = 0; i < enemies.Count; i++)
        {
            if (SameCell(enemies[i].Pos, c))
            {
                return i;
            }
        }
        return -1;
    }

    static void Draw()
    {
        Console.SetCursorPosition(0, 0);
        for (int y = 0; y < Height; y++)
        {
            for (int x = 0; x < Width; x++)
            {
                Cell c = new Cell(x, y);
                if (SameCell(c, player))
                {
                    Console.Write('@');
                }
                else if (EnemyIndexAt(c) != -1)
                {
                    Console.Write('E');
                }
                else
                {
                    Console.Write(dungeon[y, x]);
                }
            }
            Console.WriteLine();
        }
        Console.WriteLine($"{floor}층  HP {hp}/{MaxHp}  금화 {gold}  적 {enemies.Count}      ");
        Console.WriteLine(message + "                              ");
        message = "";
    }

    // ---------- 16-3, 16-6: 플레이어 차례 ----------
    static void PlayerTurn(ConsoleKey key)
    {
        int dx = 0;
        int dy = 0;
        if (key == ConsoleKey.UpArrow || key == ConsoleKey.W) { dy = -1; }
        if (key == ConsoleKey.DownArrow || key == ConsoleKey.S) { dy = 1; }
        if (key == ConsoleKey.LeftArrow || key == ConsoleKey.A) { dx = -1; }
        if (key == ConsoleKey.RightArrow || key == ConsoleKey.D) { dx = 1; }
        if (dx == 0 && dy == 0)
        {
            message = "숨을 고른다";
            return;
        }

        Cell target = new Cell(player.X + dx, player.Y + dy);
        int index = EnemyIndexAt(target);
        if (index != -1)
        {
            AttackEnemy(index);
            return;
        }
        if (!IsWalkable(dungeon, target.X, target.Y))
        {
            return;
        }

        player = target;
        char ground = dungeon[player.Y, player.X];
        if (ground == '$')
        {
            gold += 10;
            dungeon[player.Y, player.X] = '.';
            message = "금화 10개를 주웠다";
        }
        else if (ground == '!')
        {
            hp += 5;
            if (hp > MaxHp) { hp = MaxHp; }
            dungeon[player.Y, player.X] = '.';
            message = "물약을 마셨다. HP +5";
        }
        else if (ground == '>')
        {
            if (floor == LastFloor)
            {
                cleared = true;
            }
            else
            {
                floor++;
                NewFloor();
            }
        }
    }

    // ---------- 16-5: 전투와 드롭 ----------
    static void AttackEnemy(int index)
    {
        Enemy e = enemies[index];
        e.Hp -= PlayerDamage;
        message = $"적을 때렸다. 적 HP {e.Hp}";
        if (e.Hp > 0)
        {
            return;
        }

        enemies.RemoveAt(index);
        int drop = PickIndex(DropWeights, random);
        message = $"적을 쓰러뜨렸다. 드롭: {DropNames[drop]}";
        if (dungeon[e.Pos.Y, e.Pos.X] == '.')
        {
            if (drop == 1) { dungeon[e.Pos.Y, e.Pos.X] = '$'; }
            if (drop == 2) { dungeon[e.Pos.Y, e.Pos.X] = '!'; }
        }
    }

    // ---------- 16-4: 적 차례 ----------
    static MonsterState NextState(MonsterState state, int distance)
    {
        switch (state)
        {
            case MonsterState.Patrol:
                if (distance != -1 && distance <= DetectRange) { return MonsterState.Chase; }
                return MonsterState.Patrol;

            case MonsterState.Chase:
                if (distance == 1) { return MonsterState.Attack; }
                if (distance == -1 || distance > LoseRange) { return MonsterState.Patrol; }
                return MonsterState.Chase;

            case MonsterState.Attack:
                if (distance != 1) { return MonsterState.Chase; }
                return MonsterState.Attack;

            default:
                return state;
        }
    }

    static bool IsFreeForEnemy(Cell c)
    {
        return IsWalkable(dungeon, c.X, c.Y) && EnemyIndexAt(c) == -1 && !SameCell(c, player);
    }

    static void Wander(Enemy e)
    {
        int d = random.Next(4);
        Cell next = new Cell(e.Pos.X + DirX[d], e.Pos.Y + DirY[d]);
        if (IsFreeForEnemy(next))
        {
            e.Pos = next;
        }
    }

    static void StepTowardPlayer(Enemy e, int[,] dist)
    {
        Cell best = e.Pos;
        int bestDist = dist[e.Pos.Y, e.Pos.X];
        for (int d = 0; d < 4; d++)
        {
            Cell n = new Cell(e.Pos.X + DirX[d], e.Pos.Y + DirY[d]);
            if (IsFreeForEnemy(n) && dist[n.Y, n.X] < bestDist)
            {
                best = n;
                bestDist = dist[n.Y, n.X];
            }
        }
        e.Pos = best;
    }

    static void EnemyTurn()
    {
        int[,] dist = DistanceFromPlayer();
        foreach (Enemy e in enemies)
        {
            int distance = dist[e.Pos.Y, e.Pos.X];
            MonsterState next = NextState(e.State, distance);
            if (next != e.State)
            {
                e.State = next;
                if (next == MonsterState.Chase)
                {
                    message = "적이 당신을 발견했다!";
                }
            }

            switch (e.State)
            {
                case MonsterState.Patrol:
                    Wander(e);
                    break;
                case MonsterState.Chase:
                    StepTowardPlayer(e, dist);
                    break;
                case MonsterState.Attack:
                    hp -= EnemyDamage;
                    message = $"적에게 맞았다. HP -{EnemyDamage}";
                    break;
            }
        }
    }

    // ---------- 16-3: 게임 루프 ----------
    static void Main()
    {
        random = new Random(2026);
        hp = MaxHp;
        gold = 0;
        floor = 1;
        cleared = false;
        NewFloor();

        Console.CursorVisible = false;
        Console.Clear();
        string result = "";

        while (result == "")
        {
            Draw();

            ConsoleKey key = Console.ReadKey(true).Key;
            if (key == ConsoleKey.Escape)
            {
                result = "그만두었습니다";
                break;
            }

            PlayerTurn(key);
            if (cleared)
            {
                result = $"{LastFloor}층을 모두 내려가 탈출했습니다!";
                break;
            }

            EnemyTurn();
            if (hp <= 0)
            {
                result = "쓰러졌습니다. 게임 오버";
            }
        }

        Draw();
        Console.WriteLine($"{result}  모은 금화 {gold}");
        Console.CursorVisible = true;
    }
}
```

**예상 출력** — 3층 계단에 닿아 탈출한 뒤의 마지막 두 줄. HP와 금화는 플레이에 따라 다름

```text
3층  HP 12/20  금화 0  적 4
3층을 모두 내려가 탈출했습니다!  모은 금화 0
```

**코드 해석**
- 파일 맨 위부터 `Cell`, `MonsterState`, `Enemy`, 그리고 `Program`입니다. `Program` 안은 규칙 숫자, 게임 상태, 앞 장에서 가져온 메서드, 이 장에서 만든 메서드, `Main` 순서입니다.
- 실행 흐름은 `Main` → `NewFloor` → 반복 안에서 `Draw` → `PlayerTurn` → `EnemyTurn`입니다. 다른 메서드는 모두 이 넷 중 하나가 부릅니다.
- 위 출력은 시드 `2026`에서 층마다 계단까지 가장 짧은 길로만 가며 길을 막는 적만 때린 한 예입니다. 길이가 같은 길이 여럿이면 어느 길을 고르느냐에 따라 HP와 남은 적 수가 달라집니다. 물약과 금화를 챙기며 적을 하나씩 끌어내 싸우면 더 여유 있게 내려갈 수 있습니다.

| 문제 | 확인할 곳 |
|---|---|
| 화면이 깜빡이거나 글자가 남는다 | `Draw`의 `SetCursorPosition(0, 0)`과 줄 끝 공백 |
| 적이 벽을 뚫는다 | `IsFreeForEnemy`가 `IsWalkable`을 부르는지 |
| 적이 겹친다 | `IsFreeForEnemy`의 `EnemyIndexAt(c) == -1` |
| 적을 때려도 HP가 안 준다 | `AttackEnemy`가 빈 임시 메서드로 남아 있지 않은지 |
| 계단을 밟아도 그대로다 | 16-6 블록을 `PlayerTurn` 안의 맞는 자리에 넣었는지 |
| 같은 던전만 나온다 | `Main`의 `new Random(2026)`. 시드를 바꾸거나 빼기 |

### 16-8 발표용 확장 아이디어

마지막 날에는 이 게임에 자신만의 규칙을 하나 이상 더해 발표합니다. 무엇을 고칠지 정하면, 16-1의 메서드 지도에서 **어느 메서드를 고치면 되는지**를 먼저 찾는 것이 요령입니다. 대부분은 메서드 한두 개와 `const` 몇 줄만 고치면 됩니다.

| 아이디어 | 고칠 곳 | 쓰는 장 |
|---|---|---|
| 적 종류 추가: 빠르지만 약한 박쥐 `b` | `Enemy`에 종류 필드, `Draw`, `EnemyTurn`에서 두 번 움직이기 | Chapter 10 |
| 도망치는 적: HP가 낮으면 `Flee` | `MonsterState`, `NextState`, 거리가 커지는 칸으로 가는 메서드 | Chapter 10 연습문제 |
| 계단을 가장 먼 곳에 | `NewFloor`에서 계단을 `dist`가 가장 큰 칸에 | Chapter 15 연습문제 |
| 층마다 드롭 확률 바꾸기 | `DropWeights`를 층에 따라 다른 배열로 | Chapter 09 |
| 상자 `?`: 열면 셔플한 보상 중 하나 | `PlayerTurn` 줍기, 피셔-예이츠로 섞은 배열 | Chapter 09 |
| 시야: 가까운 칸만 보이기 | `Draw`에서 거리 지도 값이 일정 이하인 칸만 그림 | Chapter 13 |
| 최고 기록 저장 | 게임 끝에 금화 수를 파일에 쓰고 다음 실행에 읽기 | C# Chapter 15 |
| 실시간 모드 | `ReadKey` 대신 `KeyAvailable`과 델타 타임으로, 적은 0.5초마다 움직이기 | C# Chapter 24 |

발표할 때는 세 가지를 보여 줍니다. 무엇을 더했는지 게임 화면으로, 어느 메서드를 어떻게 고쳤는지 코드로, 그리고 시드를 고정해 버그를 어떻게 다시 확인했는지입니다.

> **Unity에서는** 이 장의 구조가 거의 그대로 옮겨 갑니다. 게임 상태 필드는 `GameManager` 같은 `MonoBehaviour`의 필드가 되고, `Draw`는 Tilemap과 스프라이트가 대신합니다. 턴제라면 키 입력이 들어온 프레임에만 `PlayerTurn`과 `EnemyTurn`을 부르면 됩니다. 적의 상태 머신은 적 프리팹에 붙인 스크립트의 `enum` 필드가 되고, 거리 지도 대신 `NavMeshAgent`를 쓸 수도 있습니다.

BFS는 한 걸음의 비용이 모두 같을 때만 최단 경로를 보장합니다. 늪처럼 지나가기 힘든 칸이 있는 맵에서는 Chapter 17에서 본 A*를 씁니다.

## 연습문제

### 1. 쉬운 난이도

규칙 숫자만 바꿔 난이도를 "쉬움"으로 만드세요. 최대 HP 30, 플레이어 공격 5, 적 감지 거리 4로 바꿉니다. 입력은 방향키 또는 `WASD`입니다. `const` 줄 세 개만 고치고, 메서드는 고치지 않습니다. 첫 화면의 상태 줄은 아래와 같아야 합니다.

```text
1층  HP 30/30  금화 0  적 3
```

<details><summary>정답</summary>

16-7 전체 코드의 규칙 숫자에서 세 줄만 바꿉니다.

```csharp
    const int MaxHp = 30;
    const int PlayerDamage = 5;
    const int DetectRange = 4;
```

공격이 5면 HP 5인 적을 한 번에 쓰러뜨려 반격을 받지 않습니다. 숫자를 `const`로 모아 둔 덕분에 메서드는 고칠 필요가 없습니다.

</details>

### 2. 처치 수 세기

적이 쓰러질 때마다 화면 아래 상태 줄에 쓰러뜨린 적의 수를 보여 주세요. 게임이 끝나면 마지막 줄에 `쓰러뜨린 적 ?마리`도 출력합니다. 입력은 방향키 또는 `WASD`입니다. 게임 상태 필드 `kills`를 하나 더하고, `AttackEnemy`, `Draw`, `Main` 세 곳만 고칩니다. 3층 계단으로 탈출하면 마지막 세 줄은 아래처럼 나옵니다. 숫자는 플레이에 따라 다릅니다.

```text
3층  HP 12/20  금화 0  적 4  처치 3
3층을 모두 내려가 탈출했습니다!  모은 금화 0
쓰러뜨린 적 3마리
```

<details><summary>정답</summary>

16-7 전체 코드에서 아래 다섯 곳을 고칩니다.

```csharp
    // 게임 상태 맨 아래에 추가
    static int kills;

    // Main: cleared = false; 다음 줄에 추가
        kills = 0;

    // AttackEnemy: enemies.RemoveAt(index); 다음 줄에 추가
        kills++;

    // Draw: 상태 줄을 바꿈
        Console.WriteLine($"{floor}층  HP {hp}/{MaxHp}  금화 {gold}  적 {enemies.Count}  처치 {kills}      ");

    // Main: 마지막 결과 출력 다음 줄에 추가
        Console.WriteLine($"쓰러뜨린 적 {kills}마리");
```

`kills`는 층이 바뀌어도 이어져야 하므로 `NewFloor`가 아니라 `Main`에서 한 번만 `0`으로 정합니다.

</details>

### 3. 계단을 가장 먼 곳에

16-8의 "계단을 가장 먼 곳에"를 구현하세요. 입력은 방향키 또는 `WASD`, 시드는 `2026`입니다. `NewFloor`에서 플레이어를 놓은 바로 뒤에 `DistanceFromPlayer()`를 부르고, `freeCells` 중 거리가 가장 큰 칸의 인덱스를 찾아 `RemoveAt`한 뒤 그 칸에 `'>'`를 적습니다. 원래의 `PlaceRandom(dungeon, freeCells, '>', random);` 줄은 지웁니다. 1층 첫 화면에서 계단 `>`가 `@`에서 가장 먼 바닥 칸에 그려져야 합니다.

```text
########################################
#####>.....#######.........#.E.#########
#####.$.......##...E...........#########
####.............##..$.....###.#########
####....##.##....##....##...##.....#####
#####.#.####..E....##...##..#####..#####
#############...........##..#..##..#####
#############.##........###.......######
##################...######.......######
################.....#######....########
################..$..####.....##########
##############......#####..@..##########
#############..$#..########...##########
########################################
1층  HP 20/20  금화 0  적 3
1층에 내려왔다
```

<details><summary>정답</summary>

`NewFloor`를 아래로 바꿉니다.

```csharp
    static void NewFloor()
    {
        dungeon = GenerateDungeon(Width, Height, FloorRatio, random);
        List<Cell> freeCells = FloorCells(dungeon);

        player = TakeRandom(freeCells, random);
        int[,] dist = DistanceFromPlayer();
        int best = 0;
        for (int i = 1; i < freeCells.Count; i++)
        {
            Cell c = freeCells[i];
            Cell b = freeCells[best];
            if (dist[c.Y, c.X] > dist[b.Y, b.X])
            {
                best = i;
            }
        }
        Cell stairs = freeCells[best];
        freeCells.RemoveAt(best);
        dungeon[stairs.Y, stairs.X] = '>';

        for (int i = 0; i < 4; i++)
        {
            PlaceRandom(dungeon, freeCells, '$', random);
        }

        for (int i = freeCells.Count - 1; i >= 0; i--)
        {
            Cell c = freeCells[i];
            if (dist[c.Y, c.X] < SafeDistance)
            {
                freeCells.RemoveAt(i);
            }
        }

        enemies = new List<Enemy>();
        int enemyCount = 2 + floor;
        for (int i = 0; i < enemyCount && freeCells.Count > 0; i++)
        {
            enemies.Add(new Enemy(TakeRandom(freeCells, random), EnemyHp));
        }
        message = $"{floor}층에 내려왔다";
    }
```

Chapter 15 연습문제의 "가장 먼 칸 찾기"와 같은 방법입니다. 금화는 벽이 아니므로 금화를 놓기 전에 만든 `dist`를 적 배치의 가까운 칸 빼기에도 그대로 씁니다. 계단을 뽑을 때 `random`을 한 번 덜 쓰므로 금화와 적의 자리는 원래 게임과 달라집니다.

</details>

---

[<< 이전 문서](./11-game-loop-delta-time.md) / [다음 문서 >>](./20-flood-fill.md)

[상위 문서로 돌아가기](./README.md)
