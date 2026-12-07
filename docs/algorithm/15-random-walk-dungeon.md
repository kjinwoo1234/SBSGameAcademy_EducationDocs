# Chapter 15 랜덤 워크로 던전 만들기

## 학습 목표
- 맵 전체를 벽으로 채운 뒤 걸어 다니는 칸을 파내는 랜덤 워크로 던전을 만들 수 있다.
- 목표 바닥 비율로 던전 크기를 조절하고, 시드를 고정해 같은 던전을 다시 만들 수 있다.
- 빈 바닥 목록에서 겹치지 않게 시작 칸·계단·금화를 놓고, BFS로 모든 바닥이 이어졌는지 확인할 수 있다.

## 본문

### 15-1 전부 벽으로 채우고 파기

지금까지는 맵을 `string[] lines`에 손으로 그렸습니다. 손으로 그린 맵은 몇 번 하면 길을 외워 버립니다. 로그라이크 게임은 들어갈 때마다 던전 모양이 바뀌어서 매번 새롭습니다. 이렇게 사람이 아니라 프로그램이 규칙에 따라 맵을 만들어 내는 것을 **절차적 생성**이라고 합니다. 정해 둔 절차대로 만든다는 뜻입니다.

절차적 생성에는 여러 방법이 있습니다. 가장 쉬운 방법은 이렇습니다. 먼저 맵 **전체를 벽으로 채웁니다**. 그다음 땅굴을 파듯 일부 칸을 바닥으로 바꿉니다. 벽 사이에 방을 그려 넣는 것보다, 꽉 찬 벽에서 파내는 쪽이 맵 밖으로 새는 구멍이나 바깥 테두리를 신경 쓰지 않아도 되어 간단합니다.

벽으로 채우는 `FillWalls`와 맵을 찍는 `PrintMap`을 만들고, 십자 모양을 손으로 파 봅니다. 아래를 실행해 보세요.

```csharp
using System;

class Program
{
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

    static void Main()
    {
        char[,] map = FillWalls(12, 5);

        for (int x = 2; x <= 9; x++)
        {
            map[2, x] = '.';
        }
        map[1, 5] = '.';
        map[3, 5] = '.';

        PrintMap(map);
    }
}
```

**예상 출력**

```text
############
#####.######
##........##
#####.######
############
```

**코드 해석**
- `FillWalls(12, 5)`는 가로 `12`칸, 세로 `5`줄짜리 `char[,]`를 만들고 모든 칸을 `'#'`로 채웁니다. Chapter 03의 약속대로 `new char[height, width]`처럼 세로가 먼저입니다.
- `map[2, x] = '.';`로 2번 줄의 가로 한 줄을, `map[1, 5]`와 `map[3, 5]`로 세로 두 칸을 팠습니다.
- 바깥 테두리 줄은 건드리지 않았습니다. 파는 칸을 테두리 안쪽으로만 정해 두면 맵 가장자리는 늘 벽으로 남습니다.

### 15-2 랜덤 워크

손 대신 프로그램이 파게 합니다. 가장 쉬운 규칙은 이렇습니다. 맵 가운데에 땅굴 파는 일꾼을 하나 세워 둡니다. 매 걸음 네 방향 중 하나를 무작위로 골라 한 칸 가고, 도착한 칸을 바닥으로 바꿉니다. 이것을 정해진 횟수만큼 반복합니다. 술에 취한 사람이 비틀비틀 걷는 모양과 같다고 해서, 이렇게 무작위로 한 걸음씩 걷는 것을 **랜덤 워크**라고 합니다.

방향은 Chapter 13의 방향 배열 `DirX`, `DirY`에서 `random.Next(4)`로 인덱스 하나를 뽑아 정합니다. 다만 테두리를 지키기 위해, 다음 칸이 테두리 **안쪽**인 `1`부터 `width - 2`, `1`부터 `height - 2` 사이일 때만 움직입니다. 밖으로 나가려는 걸음은 그냥 버립니다.

15-1 코드의 `class Program` 위에 Chapter 12의 `Cell`을 붙이고, `Program` 맨 위에 `DirX`, `DirY`를 넣은 뒤 `Main`을 아래로 바꿔 실행해 보세요. 150걸음을 걷습니다.

```csharp
    static void Main()
    {
        int width = 30;
        int height = 10;
        char[,] map = FillWalls(width, height);
        Random random = new Random(1);

        Cell walker = new Cell(width / 2, height / 2);
        map[walker.Y, walker.X] = '.';

        for (int step = 0; step < 150; step++)
        {
            int d = random.Next(4);
            int nx = walker.X + DirX[d];
            int ny = walker.Y + DirY[d];
            if (nx >= 1 && nx <= width - 2 && ny >= 1 && ny <= height - 2)
            {
                walker = new Cell(nx, ny);
                map[ny, nx] = '.';
            }
        }

        PrintMap(map);
    }
```

**예상 출력**

```text
##############################
#############.#######.....####
###########.#....####.....####
##########.......##...########
##########.......#....########
###########......#.....#######
##########...##.........######
##########.#####.##..#########
##############################
##############################
```

**코드 해석**
- 일꾼 `walker`는 `Cell` 하나입니다. 처음에는 `(width / 2, height / 2)`, 즉 맵 한가운데에 서고, 그 칸부터 바닥으로 팝니다.
- `random.Next(4)`가 `0`부터 `3`까지 하나를 뽑아 위, 아래, 왼쪽, 오른쪽 중 하나가 됩니다. 시드 `1`을 넣어 책과 같은 모양이 나오게 했습니다.
- `if`의 네 조건이 모두 맞을 때만 `walker`를 옮기고 그 칸을 팝니다. 맨 바깥 줄과 칸은 한 번도 파이지 않습니다.
- 150걸음인데 바닥은 그보다 훨씬 적습니다. 이미 판 칸을 다시 밟는 걸음이 많고, 테두리에 막혀 버린 걸음도 있기 때문입니다.
- 이 던전은 가운데에 몰려 있고 왼쪽이 텅 비어 있습니다. 걸음 수만 정해서는 던전이 얼마나 넓을지 알 수 없습니다.

### 15-3 목표 바닥 비율

걸음 수 대신 "바닥이 몇 칸이 되면 멈춘다"로 정하는 편이 원하는 크기를 얻기 쉽습니다. 칸 수를 직접 적으면 맵 크기를 바꿀 때마다 다시 계산해야 하므로, 테두리 안쪽 칸 수에 대한 **비율**로 정합니다. 예를 들어 비율 `0.4`는 안쪽 칸의 40%를 바닥으로 만든다는 뜻입니다. 이것을 **목표 바닥 비율**이라고 부르겠습니다.

그러려면 바닥 칸 수 `floorCount`를 세어야 합니다. 일꾼이 도착한 칸이 아직 벽 `'#'`일 때만 파고 1을 더합니다. 이미 바닥인 칸을 다시 밟으면 세지 않습니다. 그리고 반복을 `for` 대신 `while (floorCount < target)`으로 바꿉니다.

`while`에는 안전장치를 하나 둡니다. 실수로 목표를 안쪽 칸 수보다 크게 잡으면 영원히 목표에 닿지 못해 프로그램이 멈추지 않습니다. 그래서 걸음 수 `steps`가 아주 커지면 그냥 멈추게 합니다. 15-2 코드에서 `Main`만 아래로 바꿔 실행해 보세요.

```csharp
    static void Main()
    {
        int width = 30;
        int height = 10;
        float floorRatio = 0.4f;
        char[,] map = FillWalls(width, height);
        Random random = new Random(1);

        int inside = (width - 2) * (height - 2);
        int target = (int)(inside * floorRatio);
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

        PrintMap(map);
        Console.WriteLine($"안쪽 {inside}칸 중 바닥 {floorCount}칸, 걸음 {steps}번");
    }
```

**예상 출력**

```text
##############################
#############.###.........####
###########.#.......#......###
##########............###..###
##########.......#....###..###
###########......#.....##.####
##########...##...........####
##########.#####.##.......####
####################...#######
##############################
안쪽 224칸 중 바닥 89칸, 걸음 219번
```

**코드 해석**
- `inside`는 테두리를 뺀 안쪽 칸 수 `28 × 8 = 224`이고, `target`은 그 40%인 `89`입니다. `(int)`는 C# Chapter 04의 캐스트로, `89.6`에서 소수 부분을 버립니다.
- `map[ny, nx] == '#'`일 때만 바닥으로 바꾸고 `floorCount++`합니다. 같은 칸을 여러 번 밟아도 바닥 수는 정확합니다.
- 반복 조건 `floorCount < target && steps < 100000`은 "목표에 못 닿았고, 아직 10만 걸음 전이면"입니다. 둘 중 하나라도 거짓이 되면 멈춥니다.
- 시드가 같아서 15-2의 처음 150걸음과 같은 길을 걷고, 그 뒤로 조금 더 걸어 89칸을 채웠습니다. 비율을 `0.6`으로 바꾸면 던전이 맵을 거의 다 채웁니다.

### 15-4 시드 고정 재현

Chapter 09-2에서 시드가 같으면 난수 순서가 같다는 것을 보았습니다. 던전은 난수로만 만들어지므로, **시드가 같으면 던전도 똑같습니다**. 그래서 로그라이크 게임은 던전 대신 시드 숫자 하나만 저장하거나 친구에게 알려 주면 같은 던전을 다시 만들 수 있습니다. 버그가 난 던전을 다시 보기에도 좋습니다.

이제 던전 만들기를 `GenerateDungeon` 메서드로 묶습니다. 크기, 비율, 그리고 `Random` 객체를 받습니다. `Random`을 메서드 안에서 만들지 않고 받아 오는 이유는, 부르는 쪽이 시드를 정할 수 있게 하기 위해서입니다. 두 던전이 칸마다 같은지 비교하는 `SameMap`도 만듭니다.

15-3 코드에서 `Main` 위에 아래 두 메서드를 넣고 `Main`을 바꿔 실행해 보세요.

```csharp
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

    static bool SameMap(char[,] a, char[,] b)
    {
        for (int y = 0; y < a.GetLength(0); y++)
        {
            for (int x = 0; x < a.GetLength(1); x++)
            {
                if (a[y, x] != b[y, x])
                {
                    return false;
                }
            }
        }
        return true;
    }

    static void Main()
    {
        char[,] first = GenerateDungeon(20, 7, 0.45f, new Random(7));
        char[,] again = GenerateDungeon(20, 7, 0.45f, new Random(7));
        char[,] other = GenerateDungeon(20, 7, 0.45f, new Random(8));

        Console.WriteLine("시드 7");
        PrintMap(first);
        Console.WriteLine("시드 8");
        PrintMap(other);

        Console.WriteLine($"시드 7과 시드 7: {SameMap(first, again)}");
        Console.WriteLine($"시드 7과 시드 8: {SameMap(first, other)}");
    }
```

**예상 출력**

```text
시드 7
####################
###########........#
###########........#
#########....#.....#
#########..........#
#############.....##
####################
시드 8
####################
####...##....#######
####...#.......#####
####...........#####
####.###.#.....#####
####.###.#...#######
####################
시드 7과 시드 7: True
시드 7과 시드 8: False
```

**코드 해석**
- `GenerateDungeon`의 몸통은 15-3의 `Main`과 같습니다. 출력 대신 `return map;`으로 맵을 돌려줍니다.
- `new Random(7)`을 두 번 따로 만들어 넘겼는데도 `first`와 `again`이 칸마다 같아서 `True`입니다.
- 시드 `8`은 완전히 다른 모양입니다. 시드가 1 차이라고 던전이 비슷해지지는 않습니다.
- `SameMap`은 다른 칸을 하나라도 찾으면 바로 `false`를 돌려주고, 끝까지 같으면 `true`입니다.

> **주의:** 같은 `Random` 객체로 던전을 만든 뒤 다른 일에도 난수를 쓰면, 그 순서까지 같아야 똑같이 재현됩니다. 예를 들어 던전을 만들기 전에 `random.Next`를 한 번 더 부르는 코드를 끼워 넣으면 같은 시드라도 다른 던전이 나옵니다.

### 15-5 계단·금화 배치

던전에 시작 칸 `@`, 계단 `>`, 금화 `$`를 놓습니다. 아무 좌표나 뽑으면 벽 속에 놓일 수 있고, 두 물건이 같은 칸에 겹칠 수도 있습니다. 바닥 칸을 뽑을 때까지 다시 뽑는 방법도 있지만, 더 깔끔한 방법이 있습니다.

먼저 바닥 칸의 좌표를 모두 `List<Cell>`에 모아 **빈 바닥 목록**을 만듭니다. 물건을 놓을 때는 이 목록에서 무작위 인덱스로 한 칸을 고르고, 고른 칸은 `RemoveAt`으로 목록에서 뺍니다. 목록에는 늘 아무것도 없는 바닥만 남으므로, 다음 물건이 같은 칸에 놓일 일이 없습니다. 카드 더미에서 한 장씩 뽑아 가는 것과 같습니다.

15-4 코드의 맨 위에 `using System.Collections.Generic;`을 더하고, `Main` 위에 아래 두 메서드를 넣은 뒤 `Main`을 바꿔 실행해 보세요.

```csharp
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

    static Cell PlaceRandom(char[,] map, List<Cell> freeCells, char c, Random random)
    {
        int index = random.Next(freeCells.Count);
        Cell picked = freeCells[index];
        freeCells.RemoveAt(index);
        map[picked.Y, picked.X] = c;
        return picked;
    }

    static void Main()
    {
        Random random = new Random(2026);
        char[,] map = GenerateDungeon(30, 10, 0.4f, random);

        List<Cell> freeCells = FloorCells(map);
        Console.WriteLine($"빈 바닥 {freeCells.Count}칸");

        Cell start = PlaceRandom(map, freeCells, '@', random);
        Cell stairs = PlaceRandom(map, freeCells, '>', random);
        for (int i = 0; i < 5; i++)
        {
            PlaceRandom(map, freeCells, '$', random);
        }

        PrintMap(map);
        Console.WriteLine($"시작 {start}, 계단 {stairs}, 남은 빈 바닥 {freeCells.Count}칸");
    }
```

**예상 출력**

```text
빈 바닥 89칸
##############################
############..........#...####
##########.$$.............####
#########..##..@......###.####
##########.##..$..$##..##....#
###############....###..>##..#
###################..........#
###################.........##
#####################...$...##
##############################
시작 (15, 3), 계단 (24, 5), 남은 빈 바닥 82칸
```

**코드 해석**
- `FloorCells`는 `'.'`인 칸을 모두 모읍니다. Chapter 12의 `FindEnemies`와 같은 두 겹 반복입니다.
- `PlaceRandom`은 `random.Next(freeCells.Count)`로 목록 인덱스를 뽑고, 그 칸을 목록에서 빼고, 맵에 글자를 적고, 좌표를 돌려줍니다.
- 처음 빈 바닥 89칸에서 7개를 놓아 82칸이 남았습니다. 시작, 계단, 금화 다섯 개가 서로 겹치지 않았습니다.
- 던전 만들기와 배치에 같은 `random`을 이어서 썼으므로, 시드 `2026`이면 배치까지 늘 똑같습니다.
- 시작 칸과 계단이 아주 가까울 수도 있습니다. 계단을 멀리 두고 싶다면 시작 칸에서 BFS를 돌려 거리가 가장 큰 칸을 고르면 됩니다. 연습문제 3에서 해 봅니다.

### 15-6 BFS로 모든 바닥 연결 확인

던전에서 가장 나쁜 버그는 계단이 벽으로 막힌 구역에 놓여 영영 갈 수 없는 것입니다. 랜덤 워크는 일꾼이 한 칸씩 이어서 걸으며 팠으므로, 판 칸은 모두 일꾼이 지나온 길로 이어져 있습니다. 그래서 이 장의 던전은 원래 끊기지 않습니다. 하지만 나중에 방을 따로 그려 넣거나, 벽을 덧칠하는 규칙을 더하면 끊길 수 있습니다. 그래서 만든 뒤에 **검사**하는 습관을 들입니다.

검사는 Chapter 13의 `Bfs`로 합니다. 시작 칸에서 BFS를 한 번 돌리면, 이어진 칸은 모두 거리가 `-1`이 아닌 값이 됩니다. 걸을 수 있는 칸 수와, 그중 거리가 `-1`이 아닌 칸 수가 같으면 모두 이어져 있습니다. 금화와 계단 칸도 걸을 수 있는 칸이므로 `'#'`가 아닌 칸을 모두 셉니다.

15-5 코드의 `Program` 안에 Chapter 13의 `IsWalkable`과 `Bfs`를 붙여 넣고, 아래 메서드를 넣은 뒤 `Main`을 바꿔 실행해 보세요. 두 번째 맵은 일부러 가운데를 막아 둘로 나눈 맵입니다.

```csharp
    static bool AllFloorConnected(char[,] map, Cell start)
    {
        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];
        int[,] dist = Bfs(map, start, parent);

        int walkable = 0;
        int reached = 0;
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (map[y, x] != '#')
                {
                    walkable++;
                    if (dist[y, x] != -1)
                    {
                        reached++;
                    }
                }
            }
        }
        Console.WriteLine($"걸을 수 있는 {walkable}칸 중 {reached}칸에 닿음");
        return walkable == reached;
    }

    static void Main()
    {
        Random random = new Random(2026);
        char[,] map = GenerateDungeon(30, 10, 0.4f, random);
        List<Cell> freeCells = FloorCells(map);
        Cell start = PlaceRandom(map, freeCells, '@', random);
        PlaceRandom(map, freeCells, '>', random);
        for (int i = 0; i < 5; i++)
        {
            PlaceRandom(map, freeCells, '$', random);
        }

        Console.WriteLine($"만든 던전 연결됨: {AllFloorConnected(map, start)}");

        char[,] broken = FillWalls(12, 5);
        for (int x = 1; x <= 4; x++)
        {
            broken[2, x] = '.';
        }
        for (int x = 7; x <= 10; x++)
        {
            broken[2, x] = '.';
        }
        PrintMap(broken);
        Console.WriteLine($"끊긴 맵 연결됨: {AllFloorConnected(broken, new Cell(1, 2))}");
    }
```

**예상 출력**

```text
걸을 수 있는 89칸 중 89칸에 닿음
만든 던전 연결됨: True
############
############
#....##....#
############
############
걸을 수 있는 8칸 중 4칸에 닿음
끊긴 맵 연결됨: False
```

**코드 해석**
- `AllFloorConnected`는 걸을 수 있는 칸 `walkable`과 BFS가 닿은 칸 `reached`를 세어 같은지 돌려줍니다. 결과를 보기 쉽게 두 숫자도 출력합니다.
- 출력에서 `걸을 수 있는…` 줄이 `만든 던전 연결됨…` 줄보다 먼저 나옵니다. 문자열 보간 안의 `AllFloorConnected(...)`가 먼저 실행되고, 그 결과로 바깥 문장이 완성되기 때문입니다.
- 만든 던전은 89칸 모두에 닿아 `True`입니다. 15-5와 같은 시드라 같은 던전과 같은 배치입니다.
- 끊긴 맵은 왼쪽 네 칸에서 출발해 오른쪽 네 칸에 닿지 못하므로 `False`입니다. 게임에서는 이럴 때 시드를 바꿔 다시 만들거나, 끊긴 구역 사이에 길을 파서 고칩니다.

| 확인 방법 | 하는 일 | 알 수 있는 것 |
|---|---|---|
| 걸을 수 있는 칸 세기 | `'#'`가 아닌 칸 수 | 던전 전체 크기 |
| 시작에서 BFS | 거리가 `-1`이 아닌 칸 수 | 시작에서 갈 수 있는 크기 |
| 두 수 비교 | 같으면 `true` | 끊긴 구역이 있는지 |

> **Unity에서는** 2D 과정에서 쓴 Tilemap에 이 장의 맵을 그대로 옮겨 그릴 수 있습니다. `map[y, x]`가 `'#'`이면 벽 타일, `'.'`이면 바닥 타일을 `tilemap.SetTile(new Vector3Int(x, -y, 0), tile)`처럼 놓습니다. y에 `-`를 붙인 것은 Unity의 y가 위로 갈수록 커지기 때문입니다. 시드는 `new System.Random(seed)`처럼 C#의 `Random`을 그대로 쓰거나 `UnityEngine.Random.InitState(seed)`로 정합니다.

## 연습문제

### 1. 큰 던전의 바닥 수

15-4의 `GenerateDungeon`으로 가로 `40`, 세로 `12`, 비율 `0.5`인 던전을 시드 `100`으로 만들어 찍고, 던전 그림 아래에 바닥 칸 수를 출력하세요. 바닥 수는 15-5의 `FloorCells(map).Count`로 셉니다.

```text
########################################
#######....#....#.......################
####..............#......###############
####..........#...#......###############
#####....................###############
#####....................###############
#####...................################
#####..##.................##############
#####..##.................##############
######....##.................###########
########.###.................###########
########################################
바닥 190칸
```

<details><summary>정답</summary>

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

    static void Main()
    {
        char[,] map = GenerateDungeon(40, 12, 0.5f, new Random(100));
        PrintMap(map);
        Console.WriteLine($"바닥 {FloorCells(map).Count}칸");
    }
}
```

목표는 `38 × 10 × 0.5 = 190`칸이므로 시드를 바꿔도 바닥은 늘 `190`칸입니다.

</details>

### 2. 직전 방향 유지하기

15-3의 랜덤 워크에서, 일꾼이 매 걸음 방향을 새로 뽑지 않고 **70% 확률로 직전 방향을 유지**하도록 바꾸세요. 그러면 긴 복도가 생깁니다. 방향 인덱스 `d`를 반복 밖에 두고, Chapter 09-3처럼 `random.Next(100) < 70`이 아닐 때만 `d = random.Next(4);`로 새로 뽑습니다. 시드는 자유입니다. 아래는 시드 `1`일 때의 출력입니다.

```text
##############################
#.................############
#.###.#...........############
#.###.####......##############
#..##.#.....##..##############
#...............##############
#..#.............#############
#..#...####.##.###############
#..########.##.###############
##############################
안쪽 224칸 중 바닥 89칸, 걸음 187번
```

<details><summary>정답</summary>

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

    static void Main()
    {
        int width = 30;
        int height = 10;
        float floorRatio = 0.4f;
        char[,] map = FillWalls(width, height);
        Random random = new Random(1);

        int inside = (width - 2) * (height - 2);
        int target = (int)(inside * floorRatio);
        int floorCount = 0;
        int steps = 0;

        Cell walker = new Cell(width / 2, height / 2);
        map[walker.Y, walker.X] = '.';
        floorCount++;

        int d = random.Next(4);
        while (floorCount < target && steps < 100000)
        {
            steps++;
            if (random.Next(100) >= 70)
            {
                d = random.Next(4);
            }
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

        PrintMap(map);
        Console.WriteLine($"안쪽 {inside}칸 중 바닥 {floorCount}칸, 걸음 {steps}번");
    }
}
```

`int d = random.Next(4);`를 `while` 앞으로 옮기고, 반복 안에서는 `random.Next(100) >= 70`일 때만 새 방향을 뽑습니다. 15-3보다 가로, 세로로 길게 뻗은 통로가 많아집니다. `70`을 `90`으로 올리면 복도가 더 길어집니다.

</details>

### 3. 가장 먼 칸에 계단 놓기

15-5에서 계단을 무작위로 놓지 말고, 시작 칸에서 **가장 먼** 바닥 칸에 놓으세요. 시드는 `2026`입니다. 시작 칸을 놓은 뒤 `Bfs`를 돌리고, `freeCells` 중 `dist`가 가장 큰 칸을 찾아 그 인덱스로 `RemoveAt`하고 `'>'`를 적습니다. 던전 그림과 `계단까지 ?걸음` 한 줄을 출력합니다.

```text
##############################
############..........#...####
##########................####
#########..##..@......###.####
##########.##......##..##....#
###############....###...##.>#
###################..........#
###################.........##
#####################.......##
##############################
계단까지 17걸음
```

<details><summary>정답</summary>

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

    static Cell PlaceRandom(char[,] map, List<Cell> freeCells, char c, Random random)
    {
        int index = random.Next(freeCells.Count);
        Cell picked = freeCells[index];
        freeCells.RemoveAt(index);
        map[picked.Y, picked.X] = c;
        return picked;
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

    static void Main()
    {
        Random random = new Random(2026);
        char[,] map = GenerateDungeon(30, 10, 0.4f, random);
        List<Cell> freeCells = FloorCells(map);
        Cell start = PlaceRandom(map, freeCells, '@', random);

        Cell[,] parent = new Cell[map.GetLength(0), map.GetLength(1)];
        int[,] dist = Bfs(map, start, parent);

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
        map[stairs.Y, stairs.X] = '>';

        PrintMap(map);
        Console.WriteLine($"계단까지 {dist[stairs.Y, stairs.X]}걸음");
    }
}
```

`best`는 지금까지 찾은 가장 먼 칸의 인덱스입니다. 더 먼 칸을 만날 때마다 `best`를 바꾸고, 끝나면 그 칸을 목록에서 빼고 `'>'`를 적습니다. 15-5에서 `(24, 5)`에 있던 계단이 오른쪽 끝 `(28, 5)`로 옮겨졌습니다.

</details>

---

[<< 이전 문서](./14-chasing-enemy.md) / [다음 문서 >>](./16-mini-roguelike.md)

[상위 문서로 돌아가기](./README.md)
