# Chapter 15 List와 Queue로 할 일 관리하기

## 학습 목표
- 격자 칸 좌표를 `struct Cell`로 묶고, `List<Cell>`로 미로의 갈림길 목록을 만들고 고칠 수 있다.
- `List`에서 원소를 지우며 돌 때 뒤에서부터 돌아야 하는 이유를 출력으로 보일 수 있다.
- `Queue`로 행동 예약과 입력 버퍼를 만들고, 먼저 넣은 것이 먼저 나오는 성질이 길 찾기에 왜 필요한지 설명할 수 있다.

## 본문

### 15-1 칸 좌표를 묶는 struct Cell

Chapter 03에서 플레이어 위치를 `px`, `py` 두 변수로 따로 두었습니다. 플레이어 하나라면 괜찮지만, 도착 칸과 갈림길 여러 곳까지 좌표로 다루려면 `gx`, `gy`, `x1`, `y1`, `x2`, `y2`처럼 변수가 끝없이 늘어납니다. 메서드에 좌표를 넘길 때도 늘 둘씩 넘겨야 하고, x와 y 순서를 헷갈리기도 쉽습니다.

Chapter 08에서 실수 두 개를 `struct Vec2`로 묶었던 것처럼, 칸 좌표 두 개도 하나로 묶으면 됩니다. 다만 격자 칸 번호는 `2.5`번 칸 같은 것이 없는 **정수**입니다. 그래서 정수 `X`, `Y`를 담는 `struct`를 따로 만들고 이름을 **`Cell`**이라고 붙입니다. 칸이라는 뜻입니다. 이 장에서 만든 `Cell`을 Chapter 16부터 그대로 씁니다.

아래를 실행해 `Cell`을 만들고, 복사하고, 비교해 보세요. 좌표는 Chapter 03 미로의 출발 칸 `(1, 1)`과 도착 칸 `(13, 7)`입니다.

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
    static void Main()
    {
        Cell player = new Cell(1, 1);
        Cell goal = new Cell(13, 7);
        Console.WriteLine($"플레이어 {player}, 도착 {goal}");

        Cell next = player;
        next.X += 1;
        Console.WriteLine($"한 칸 오른쪽 {next}, 원래 자리 {player}");

        bool same = player.X == goal.X && player.Y == goal.Y;
        Console.WriteLine($"도착 칸인가? {same}");
    }
}
```

**예상 출력**

```text
플레이어 (1, 1), 도착 (13, 7)
한 칸 오른쪽 (2, 1), 원래 자리 (1, 1)
도착 칸인가? False
```

**코드 해석**
- 생성자 `Cell(int x, int y)`와 `ToString`은 Chapter 08의 `Vec2`와 모양이 같고, 필드 타입만 `int`입니다.
- `Cell next = player;`는 값 복사입니다. C# Chapter 15에서 본 대로 `next.X`를 바꿔도 `player`는 그대로입니다. "한 칸 옆이 어디인가"를 원래 위치를 망가뜨리지 않고 계산할 수 있습니다.
- 두 칸이 같은지는 `X`끼리, `Y`끼리 비교해 `&&`로 묶습니다. 이 모양을 뒤 장에서 자주 씁니다.

### 15-2 List로 갈림길 목록 관리하기

미로에서 길이 세 방향 이상으로 갈라지는 칸을 **갈림길**이라고 합니다. 벽이 아닌 칸 가운데, 위아래와 왼쪽 오른쪽 네 이웃 중 갈 수 있는 칸이 `3`개 이상인 칸입니다. 갈림길이 몇 개일지는 미로마다 다릅니다. 배열은 만들 때 칸 수를 정해야 하지만, C# Chapter 20의 **`List`**는 `Add`로 얼마든지 늘릴 수 있습니다. 미로를 한 칸씩 훑으며 갈림길을 찾을 때마다 `List<Cell>`에 그 좌표를 넣으면 갈림길 목록이 됩니다.

목록 안의 좌표를 고칠 때는 주의할 점이 하나 있습니다. C# Chapter 20에서 본 대로 `List`의 `junctions[i]`는 **복사본**을 돌려주므로 `junctions[i].X += 1;`은 컴파일 오류 CS1612가 납니다. "꺼내서, 고치고, 다시 넣기"로 씁니다.

아래 코드에서 미로와 `LoadMap`, `IsWalkable`은 Chapter 03과 같습니다. `CountExits`는 한 칸의 네 이웃 중 갈 수 있는 칸을 셉니다. 실행해 갈림길 세 곳을 찾고, 오른쪽이 벽이 아닌 갈림길만 오른쪽 길로 한 칸 들어간 좌표로 바뀌는지 확인해 보세요.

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

    static int CountExits(char[,] map, int x, int y)
    {
        int count = 0;
        if (IsWalkable(map, x + 1, y))
        {
            count++;
        }
        if (IsWalkable(map, x - 1, y))
        {
            count++;
        }
        if (IsWalkable(map, x, y + 1))
        {
            count++;
        }
        if (IsWalkable(map, x, y - 1))
        {
            count++;
        }
        return count;
    }

    static List<Cell> FindJunctions(char[,] map)
    {
        List<Cell> junctions = new List<Cell>();
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (IsWalkable(map, x, y) && CountExits(map, x, y) >= 3)
                {
                    junctions.Add(new Cell(x, y));
                }
            }
        }
        return junctions;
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
        List<Cell> junctions = FindJunctions(map);

        Console.WriteLine($"갈림길 {junctions.Count}개");
        for (int i = 0; i < junctions.Count; i++)
        {
            Console.WriteLine($"{i}번 갈림길: {junctions[i]}");
        }

        for (int i = 0; i < junctions.Count; i++)
        {
            Cell c = junctions[i];
            if (IsWalkable(map, c.X + 1, c.Y))
            {
                c.X += 1;
                junctions[i] = c;
            }
        }

        Console.WriteLine("오른쪽으로 한 칸씩 들어간 뒤");
        foreach (Cell c in junctions)
        {
            Console.WriteLine(c);
        }
    }
}
```

**예상 출력**

```text
갈림길 3개
0번 갈림길: (11, 1)
1번 갈림길: (1, 5)
2번 갈림길: (13, 5)
오른쪽으로 한 칸씩 들어간 뒤
(12, 1)
(2, 5)
(13, 5)
```

**코드 해석**
- `FindJunctions`는 Chapter 03의 `FindPlayer`와 같은 두 겹 반복입니다. 다른 점은 찾은 좌표를 `out`이 아니라 `List<Cell>`에 모아 돌려준다는 것과, 여러 개를 찾는다는 것입니다.
- `IsWalkable(map, x, y) && CountExits(map, x, y) >= 3`은 벽이 아니면서 갈 수 있는 이웃이 `3`개 이상인 칸만 고릅니다. `(11, 1)`은 왼쪽, 오른쪽, 아래쪽으로 갈 수 있어 갈림길입니다.
- 위 줄부터 찾으므로 1번 줄의 `(11, 1)`이 0번 갈림길이 됩니다.
- `Cell c = junctions[i];`로 꺼내고, `c.X += 1;`로 고치고, `junctions[i] = c;`로 다시 넣습니다. 마지막 줄을 빼면 목록 안의 좌표는 바뀌지 않습니다.
- 2번 갈림길 `(13, 5)`는 오른쪽이 벽이라 `IsWalkable`이 `false`여서 그대로입니다.
- 읽기만 할 때는 `foreach`가 편합니다. `foreach`의 `c`도 복사본이라 `c.X += 1;`이 컴파일 오류가 나므로, 고칠 때는 인덱스 `for`를 씁니다.

### 15-3 지우면서 돌 때는 뒤에서부터

목록에서 조건에 맞는 원소만 골라 빼야 할 때가 있습니다. C# Chapter 20에서 본 `RemoveAt(인덱스)`가 그 자리의 원소를 빼고, 뒤의 원소들을 한 칸씩 앞으로 당깁니다. 이 "당긴다"가 함정입니다. 앞에서부터 돌며 지우면, 지운 자리로 당겨진 다음 원소를 검사하지 않고 건너뜁니다.

숫자 목록 `{ 5, 0, 0, 3, 0 }`에서 `0` 이하인 숫자를 모두 빼 봅시다. 아래를 실행해 두 방법의 결과를 비교해 보세요. 한 줄로 보려고 Chapter 14의 `string.Join`을 씁니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> wrong = new List<int> { 5, 0, 0, 3, 0 };
        for (int i = 0; i < wrong.Count; i++)
        {
            if (wrong[i] <= 0)
            {
                wrong.RemoveAt(i);
            }
        }
        Console.WriteLine("앞에서부터: " + string.Join(", ", wrong));

        List<int> right = new List<int> { 5, 0, 0, 3, 0 };
        for (int i = right.Count - 1; i >= 0; i--)
        {
            if (right[i] <= 0)
            {
                right.RemoveAt(i);
            }
        }
        Console.WriteLine("뒤에서부터: " + string.Join(", ", right));
    }
}
```

**예상 출력**

```text
앞에서부터: 5, 0, 3
뒤에서부터: 5, 3
```

**코드 해석**
- `new List<int> { 5, 0, 0, 3, 0 }`은 C# Chapter 20에서 본 것처럼 만들면서 값을 채우는 모양입니다.
- 앞에서부터 돌 때 `i`가 `1`이면 첫 `0`을 지웁니다. 그러면 둘째 `0`이 인덱스 `1`로 당겨지는데, 반복은 `i++`로 `2`로 넘어가 버립니다. 그래서 둘째 `0`이 살아남습니다.
- 뒤에서부터 돌면 지운 자리 **뒤**의 원소만 당겨집니다. 그 원소들은 이미 검사를 마쳤으므로 건너뛰는 일이 없습니다.

| 방법 | 지운 뒤 당겨지는 원소 | 결과 |
|---|---|---|
| 앞에서부터 `i++` | 아직 검사 안 한 원소 | 하나씩 건너뛰어 남음 |
| 뒤에서부터 `i--` | 이미 검사한 원소 | 빠짐없이 지움 |

`foreach` 안에서 `Remove`나 `RemoveAt`을 부르면 아예 `InvalidOperationException` 예외가 나며 멈춥니다. 목록을 도는 중에 목록이 바뀌었다는 뜻입니다. 지우면서 돌 때는 늘 **인덱스 `for`를 뒤에서부터** 씁니다.

### 15-4 Queue로 행동 예약하기

미로에서 "오른쪽으로 두 칸, 아래로 두 칸"처럼 이동 명령을 미리 여러 개 넣어 두면, 플레이어가 한 턴에 하나씩 차례로 움직입니다. 이때 명령은 **넣은 순서대로** 꺼내야 합니다. 순서가 바뀌면 벽에 막히거나 엉뚱한 칸에 도착합니다.

C# Chapter 20의 **`Queue`**가 바로 이 일을 합니다. `Enqueue`로 뒤에 넣고 `Dequeue`로 앞에서 꺼내는, 먼저 넣은 것이 먼저 나오는 대기열입니다. 여기에 **`Peek()`**을 하나 더 씁니다. 맨 앞의 값을 **꺼내지 않고 보기만** 합니다. 다음 할 일을 화면에 미리 보여 줄 때 씁니다.

아래를 실행해 예약한 네 이동이 넣은 순서대로 한 턴에 하나씩 실행되는지 확인해 보세요. 네 이동은 Chapter 03 미로의 출발 칸 `(1, 1)`에서 `(3, 3)`까지 가는 길입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<string> plan = new Queue<string>();
        plan.Enqueue("오른쪽");
        plan.Enqueue("오른쪽");
        plan.Enqueue("아래");
        plan.Enqueue("아래");

        Console.WriteLine($"예약된 이동 {plan.Count}개, 첫 이동: {plan.Peek()}");

        int turn = 1;
        while (plan.Count > 0)
        {
            string action = plan.Dequeue();
            Console.WriteLine($"{turn}턴: {action} (남은 예약 {plan.Count}개)");
            turn++;
        }
    }
}
```

**예상 출력**

```text
예약된 이동 4개, 첫 이동: 오른쪽
1턴: 오른쪽 (남은 예약 3개)
2턴: 오른쪽 (남은 예약 2개)
3턴: 아래 (남은 예약 1개)
4턴: 아래 (남은 예약 0개)
```

**코드 해석**
- `plan.Peek()`는 맨 앞 값을 돌려주지만 큐에서 빼지 않습니다. 그래서 바로 뒤의 `Count`가 여전히 `4`입니다.
- `while (plan.Count > 0)`는 큐가 빌 때까지 돕니다. 빈 큐에서 `Dequeue`나 `Peek`을 부르면 예외가 나므로, 꺼내기 전에 늘 `Count`를 확인합니다.
- `Dequeue()`를 부를 때마다 하나씩 빠져서 남은 예약 수가 줄어듭니다.

### 15-5 Queue로 입력 버퍼 만들기

액션 게임에서 공격 동작은 몇 프레임 동안 이어집니다. 그 사이에 플레이어가 다음 공격 키를 미리 누르면 어떻게 할까요? 무시하면 "분명 눌렀는데 안 나갔다"는 불만이 생깁니다. 그래서 동작 중에 누른 키를 잠시 모아 두었다가, 동작이 끝나면 하나씩 꺼내 씁니다. 이렇게 키를 모아 두는 큐를 **입력 버퍼**라고 합니다. 버퍼는 잠깐 담아 두는 곳이라는 뜻입니다.

다만 끝없이 모으면, 버튼을 연타한 뒤 손을 떼도 캐릭터가 한참 동안 공격을 이어 갑니다. 그래서 버퍼에는 최대 개수를 두고, 가득 차면 새 키를 버립니다.

실제 게임은 플레이어가 누른 키를 그때그때 받지만, 여기서는 키 입력 없이 누구나 같은 결과를 보도록 프레임마다 누른 키를 문자열 `input`에 미리 적었습니다. 글자 하나가 한 프레임이고, `.`은 아무 키도 누르지 않은 프레임입니다. 동작 하나는 3프레임 걸리고, 버퍼는 2개까지 담습니다. 아래를 실행해 출력의 프레임 번호를 따라가 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int MaxBuffer = 2;
    const int ActionFrames = 3;

    static void Main()
    {
        string input = "J.KLJK.........";
        Queue<char> buffer = new Queue<char>();
        int busyFrames = 0;

        for (int frame = 0; frame < input.Length; frame++)
        {
            char key = input[frame];
            if (key != '.')
            {
                if (buffer.Count < MaxBuffer)
                {
                    buffer.Enqueue(key);
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼에 넣음 (버퍼 {buffer.Count}개)");
                }
                else
                {
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼가 가득 차서 버림");
                }
            }

            if (busyFrames > 0)
            {
                busyFrames--;
            }
            else if (buffer.Count > 0)
            {
                char action = buffer.Dequeue();
                busyFrames = ActionFrames - 1;
                Console.WriteLine($"{frame}프레임:     {action} 동작 시작");
            }
        }
    }
}
```

**예상 출력**

```text
0프레임: J 입력 → 버퍼에 넣음 (버퍼 1개)
0프레임:     J 동작 시작
2프레임: K 입력 → 버퍼에 넣음 (버퍼 1개)
3프레임: L 입력 → 버퍼에 넣음 (버퍼 2개)
3프레임:     K 동작 시작
4프레임: J 입력 → 버퍼에 넣음 (버퍼 2개)
5프레임: K 입력 → 버퍼가 가득 차서 버림
6프레임:     L 동작 시작
9프레임:     J 동작 시작
```

**코드 해석**
- `Queue<char>`는 글자를 담는 큐입니다. `input[frame]`으로 그 프레임의 글자를 꺼냅니다.
- 한 프레임은 두 단계입니다. 먼저 키가 있으면 버퍼에 넣고, 그다음 캐릭터가 한가하면 버퍼에서 하나 꺼내 동작을 시작합니다.
- `busyFrames`는 지금 동작이 끝날 때까지 남은 프레임 수입니다. 동작을 시작한 프레임도 한 프레임으로 치므로 `ActionFrames - 1`인 `2`를 넣습니다. `0`프레임에 시작한 `J`는 `1`, `2`프레임까지 이어지고, `3`프레임에 다음 동작 `K`가 시작됩니다.
- `2`프레임에 누른 `K`는 `J` 동작 중이었지만 버려지지 않고, `J`가 끝나자마자 나갑니다. 이것이 입력 버퍼의 목적입니다.
- `5`프레임의 `K`는 버퍼에 이미 `L`, `J` 두 개가 있어 버려집니다. 넣은 순서 `J K L J`대로 동작했다는 점도 확인하세요.

### 15-6 먼저 넣은 것 먼저: 길 찾기를 위한 준비

큐의 "먼저 넣은 것이 먼저 나온다"는 성질은 다음 장의 길 찾기에서 핵심 역할을 합니다. 미리 맛을 봅시다. 시작 칸 `(0, 0)`에서 출발해, 칸을 하나 꺼낼 때마다 그 칸의 오른쪽 칸과 아래쪽 칸을 큐에 넣습니다. 시작에서 몇 걸음 떨어졌는지도 함께 기억해야 하므로, 칸을 담는 `Queue<Cell>`과 걸음 수를 담는 `Queue<int>`를 나란히 두고 항상 같이 넣고 같이 꺼냅니다. 끝없이 퍼지지 않도록 2걸음까지만 넣습니다.

아래를 실행해 꺼내는 순서에서 걸음 수가 어떻게 늘어나는지 확인해 보세요.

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
        Queue<Cell> cells = new Queue<Cell>();
        Queue<int> steps = new Queue<int>();

        cells.Enqueue(new Cell(0, 0));
        steps.Enqueue(0);

        while (cells.Count > 0)
        {
            Cell c = cells.Dequeue();
            int step = steps.Dequeue();
            Console.WriteLine($"꺼냄 {c} 걸음 {step}");

            if (step < 2)
            {
                cells.Enqueue(new Cell(c.X + 1, c.Y));
                steps.Enqueue(step + 1);
                cells.Enqueue(new Cell(c.X, c.Y + 1));
                steps.Enqueue(step + 1);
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
꺼냄 (1, 1) 걸음 2
꺼냄 (0, 2) 걸음 2
```

**코드 해석**
- 걸음 수가 `0`, `1, 1`, `2, 2, 2, 2`처럼 **작은 것부터 차례로** 나옵니다. 1걸음 칸들을 모두 꺼낸 뒤에야 2걸음 칸이 나옵니다. 1걸음 칸들이 큐에 먼저 들어갔기 때문입니다.
- 이 성질 덕분에, 어떤 칸이 처음 꺼내질 때의 걸음 수가 곧 시작에서 그 칸까지의 **가장 짧은** 걸음 수가 됩니다. 다음 장의 최단 경로가 이 생각 하나로 만들어집니다.
- `(1, 1)`이 두 번 나왔습니다. `(1, 0)`의 아래쪽과 `(0, 1)`의 오른쪽이 같은 칸이기 때문입니다. 걸음 수 제한이 없다면 같은 칸이 계속 불어나 큐가 끝나지 않습니다. 이미 넣은 칸을 다시 넣지 않는 방법은 다음 장에서 만듭니다.

같은 코드에서 `Queue`를 C# Chapter 20의 `Stack`으로 바꾸면 결과가 완전히 달라집니다. 스택은 **나중에 넣은 것이 먼저** 나오므로, 방금 넣은 아래쪽 칸을 바로 꺼내고, 또 그 아래쪽을 꺼내는 식으로 한 방향으로 끝까지 파고든 뒤에야 돌아옵니다. 그러면 처음 꺼낸 순간의 걸음 수가 가장 짧다는 보장이 사라집니다. 정리하면, 가까운 곳부터 한 겹씩 넓혀 가야 하는 일에는 큐를, 한 길로 끝까지 가 보고 되돌아오는 일에는 스택을 씁니다.

| 자료구조 | 꺼내는 순서 | 퍼지는 모양 | 어울리는 일 |
|---|---|---|---|
| `Queue` | 먼저 넣은 것 먼저 | 가까운 곳부터 한 겹씩 | 최단 거리, 행동 예약, 입력 버퍼 |
| `Stack` | 나중에 넣은 것 먼저 | 한 방향으로 깊이 | 되돌리기, 미로를 한 길로 끝까지 가 보기 |

> **Unity에서는** 장면 안의 적들을 `List<GameObject>`나 `List<Enemy>`에 모아 관리합니다. 적이 죽으면 목록에서 빼야 하므로 15-3의 "뒤에서부터 지우기"를 그대로 씁니다. 격투 게임이나 액션 게임의 선입력도 15-5와 같은 `Queue` 입력 버퍼로 만들고, 칸 좌표는 Unity가 제공하는 `struct`인 `Vector2Int`가 이 장의 `Cell`과 같은 역할을 합니다.

## 연습문제

### 1. 막다른 칸 목록 만들기

아래 미로에서 막다른 칸을 모두 찾아 `List<Cell>`에 담고, 개수와 좌표를 출력하세요. 막다른 칸은 벽이 아닌 칸 가운데 갈 수 있는 이웃이 `1`개뿐인 칸입니다. `FindJunctions`와 같은 모양의 `FindDeadEnds` 메서드를 만들고, 출력은 `foreach`로 합니다.

```csharp
string[] lines =
{
    "#########",
    "#@  #   #",
    "# # # # #",
    "# #   # #",
    "# ##### #",
    "#   #  G#",
    "#########"
};
```

```text
막다른 칸 2개
(3, 5)
(5, 5)
```

<details><summary>정답</summary>

`FindJunctions`의 `>= 3`을 `== 1`로 바꾸면 `FindDeadEnds`가 됩니다.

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

    static int CountExits(char[,] map, int x, int y)
    {
        int count = 0;
        if (IsWalkable(map, x + 1, y))
        {
            count++;
        }
        if (IsWalkable(map, x - 1, y))
        {
            count++;
        }
        if (IsWalkable(map, x, y + 1))
        {
            count++;
        }
        if (IsWalkable(map, x, y - 1))
        {
            count++;
        }
        return count;
    }

    static List<Cell> FindDeadEnds(char[,] map)
    {
        List<Cell> deadEnds = new List<Cell>();
        for (int y = 0; y < map.GetLength(0); y++)
        {
            for (int x = 0; x < map.GetLength(1); x++)
            {
                if (IsWalkable(map, x, y) && CountExits(map, x, y) == 1)
                {
                    deadEnds.Add(new Cell(x, y));
                }
            }
        }
        return deadEnds;
    }

    static void Main()
    {
        string[] lines =
        {
            "#########",
            "#@  #   #",
            "# # # # #",
            "# #   # #",
            "# ##### #",
            "#   #  G#",
            "#########"
        };

        char[,] map = LoadMap(lines);
        List<Cell> deadEnds = FindDeadEnds(map);

        Console.WriteLine($"막다른 칸 {deadEnds.Count}개");
        foreach (Cell c in deadEnds)
        {
            Console.WriteLine(c);
        }
    }
}
```

</details>

### 2. 0 빼기

숫자 목록 `{ 3, 0, 7, 0, 0, 2, 0 }`에서 `0`을 모두 빼고, 남은 숫자와 뺀 개수를 출력하세요. 인덱스 `for`를 뒤에서부터 돌고, 지울 때마다 세는 변수를 1 올립니다.

```text
남은 숫자: 3, 7, 2
뺀 숫자 4개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> numbers = new List<int> { 3, 0, 7, 0, 0, 2, 0 };
        int removed = 0;

        for (int i = numbers.Count - 1; i >= 0; i--)
        {
            if (numbers[i] == 0)
            {
                numbers.RemoveAt(i);
                removed++;
            }
        }

        Console.WriteLine("남은 숫자: " + string.Join(", ", numbers));
        Console.WriteLine($"뺀 숫자 {removed}개");
    }
}
```

</details>

### 3. 버퍼를 1칸으로 줄이기

15-5의 입력 버퍼에서 `MaxBuffer`를 `1`로 바꾸고 같은 `input` `"J.KLJK........."`로 실행하세요. 코드에서 `MaxBuffer` 한 줄만 바꿉니다. 어떤 키가 버려지는지 예상한 뒤 실행 결과와 비교합니다. 버려지는 키가 있는 프레임마다 `버퍼가 가득 차서 버림` 줄이 나오고, 동작 시작 줄은 세 번입니다.

```text
3프레임: L 입력 → 버퍼가 가득 차서 버림
```

<details><summary>정답</summary>

키를 넣는 일이 꺼내는 일보다 **먼저**라서, `3`프레임에는 `K`가 아직 버퍼에 있는 상태로 `L`이 들어오려다 버려집니다. 그 뒤 `K`가 꺼내지고, `4`프레임의 `J`는 빈 버퍼에 들어가며, `5`프레임의 `K`는 다시 버려집니다. 동작은 `J`, `K`, `J` 순서입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int MaxBuffer = 1;
    const int ActionFrames = 3;

    static void Main()
    {
        string input = "J.KLJK.........";
        Queue<char> buffer = new Queue<char>();
        int busyFrames = 0;

        for (int frame = 0; frame < input.Length; frame++)
        {
            char key = input[frame];
            if (key != '.')
            {
                if (buffer.Count < MaxBuffer)
                {
                    buffer.Enqueue(key);
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼에 넣음 (버퍼 {buffer.Count}개)");
                }
                else
                {
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼가 가득 차서 버림");
                }
            }

            if (busyFrames > 0)
            {
                busyFrames--;
            }
            else if (buffer.Count > 0)
            {
                char action = buffer.Dequeue();
                busyFrames = ActionFrames - 1;
                Console.WriteLine($"{frame}프레임:     {action} 동작 시작");
            }
        }
    }
}
```

```text
0프레임: J 입력 → 버퍼에 넣음 (버퍼 1개)
0프레임:     J 동작 시작
2프레임: K 입력 → 버퍼에 넣음 (버퍼 1개)
3프레임: L 입력 → 버퍼가 가득 차서 버림
3프레임:     K 동작 시작
4프레임: J 입력 → 버퍼에 넣음 (버퍼 1개)
5프레임: K 입력 → 버퍼가 가득 차서 버림
6프레임:     J 동작 시작
```

</details>

---

[<< 이전 문서](./14-weighted-random-shuffle.md) / [다음 문서 >>](./16-bfs-shortest-path.md)

[상위 문서로 돌아가기](./README.md)
