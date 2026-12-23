# Chapter 08 스택

## 학습 목표
- 맨 위에서만 넣고 꺼내는 스택의 성질을 설명하고, 배열과 개수 변수로 `Push`·`Pop`·`Peek`을 직접 만들 수 있다.
- 빈 스택과 가득 찬 스택을 처리하고, 직접 만든 스택과 C#의 `Stack<T>`가 어디가 같고 다른지 말할 수 있다.
- 스택으로 괄호 짝 검사와 이동 되돌리기를 만들 수 있다.
- 아직 답이 정해지지 않은 것을 스택에 쌓아 두었다가, 답이 정해지는 순간 꺼내며 확정하는 방법을 쓸 수 있다.

## 본문

### 08-1 맨 위에서만 넣고 꺼내기

접시를 쌓아 둔 더미를 떠올려 봅시다. 새 접시는 맨 위에 올리고, 꺼낼 때도 맨 위 접시를 집습니다. 가운데나 맨 아래 접시를 빼려면 위에 있는 접시를 먼저 다 내려야 합니다. 이렇게 **한쪽 끝에서만 넣고 꺼내는** 자료구조를 **스택**이라고 합니다.

스택에 하는 일은 세 가지입니다.

| 이름 | 하는 일 |
|---|---|
| **Push** | 값을 맨 위에 올린다 |
| **Pop** | 맨 위 값을 꺼낸다. 꺼낸 값은 스택에서 빠진다 |
| **Peek** | 맨 위 값을 꺼내지 않고 보기만 한다 |

10, 20, 30을 차례로 `Push`한 뒤 `Pop`을 한 번 하고, 40을 `Push`하면 스택은 아래처럼 바뀝니다.

```text
Push(10)   Push(20)   Push(30)   Pop() → 30   Push(40)
                      ┌────┐                  ┌────┐
           ┌────┐     │ 30 │     ┌────┐       │ 40 │
┌────┐     │ 20 │     │ 20 │     │ 20 │       │ 20 │
│ 10 │     │ 10 │     │ 10 │     │ 10 │       │ 10 │
└────┘     └────┘     └────┘     └────┘       └────┘
```

가장 나중에 넣은 30이 가장 먼저 나왔습니다. 처음 넣은 10은 위에 있는 값이 모두 나간 뒤에야 나올 수 있습니다. 스택에서 꼭 기억할 성질은 이것 하나입니다. **나중에 넣은 것이 먼저 나옵니다.**

이 성질은 "가장 최근 것부터 처리해야 하는 일"에 그대로 맞습니다.

- 게임 화면에 인벤토리 창을 열고, 그 위에 아이템 정보 창을 열고, 그 위에 확인 창을 열었습니다. 닫기 키를 누르면 가장 나중에 연 확인 창부터 닫혀야 합니다.
- 퍼즐 게임에서 되돌리기를 누르면 가장 최근에 한 이동부터 취소되어야 합니다.
- Chapter 05의 05-3에서 본 호출 스택도 같습니다. 가장 나중에 부른 메서드가 가장 먼저 끝나고 돌아옵니다.

세 경우 모두 "지금 처리할 것은 맨 위에 있는 하나"입니다. 그래서 스택은 가운데 값을 꺼내는 기능이 없어도 불편하지 않고, 오히려 그 덕분에 아주 단순하게 만들 수 있습니다.

### 08-2 배열로 스택 만들기

스택을 **배열로 직접** 만들어 봅시다. 칸을 넉넉히 만들어 두고, 지금 값이 몇 개 들어 있는지를 `count`에 적어 둡니다. 값은 0번 칸부터 차례로 채우므로 맨 위 값은 언제나 `items[count - 1]` 칸에 있고, 다음 값이 들어갈 자리는 `items[count]`입니다.

```text
칸 번호   0    1    2    3    4
값       10   20   30    _    _
                    ↑    ↑
                 맨 위   다음에 넣을 자리 = count = 3
```

`Push`는 `items[count]`에 넣고 `count`를 1 늘립니다. `Pop`은 `count`를 1 줄이고 그 칸의 값을 돌려줍니다. `Peek`은 `count`를 건드리지 않고 `items[count - 1]`만 돌려줍니다.

배열과 `count`를 한 덩어리로 묶어야 하므로 C# Chapter 09의 클래스로 만듭니다. 아래를 실행해 마지막에 넣은 30이 먼저 나오는지 확인해 보세요.

```csharp
using System;

class IntStack
{
    int[] items;
    int count;

    public IntStack(int capacity)
    {
        items = new int[capacity];
        count = 0;
    }

    public int Count()
    {
        return count;
    }

    public void Push(int value)
    {
        items[count] = value;
        count++;
    }

    public int Pop()
    {
        count--;
        return items[count];
    }

    public int Peek()
    {
        return items[count - 1];
    }
}

class Program
{
    static void Main()
    {
        IntStack stack = new IntStack(5);
        stack.Push(10);
        stack.Push(20);
        stack.Push(30);

        Console.WriteLine($"맨 위: {stack.Peek()}");
        Console.WriteLine($"꺼냄: {stack.Pop()}");
        Console.WriteLine($"꺼냄: {stack.Pop()}");
        Console.WriteLine($"남은 개수: {stack.Count()}");
    }
}
```

**예상 출력**

```text
맨 위: 30
꺼냄: 30
꺼냄: 20
남은 개수: 1
```

**코드 해석**
- `items`는 값을 담을 칸, `count`는 지금 들어 있는 개수입니다. 생성자에서 `capacity`칸짜리 배열을 만듭니다.
- `Push`는 `items[count]`에 넣고 `count++`합니다. 처음 `count`가 0이므로 10은 0번 칸, 20은 1번 칸, 30은 2번 칸에 들어갑니다.
- `Pop`은 `count--`로 개수를 먼저 줄인 뒤 그 칸 값을 돌려줍니다. 배열에서 값을 지우지는 않지만, `count`보다 뒤쪽 칸은 없는 것으로 봅니다. 다음 `Push`가 그 칸을 덮어씁니다.
- 값 넣기와 꺼내기가 배열 끝에서만 일어납니다. Chapter 07에서 배열 중간에 값을 넣거나 빼면 뒤의 값을 모두 한 칸씩 옮겨야 했는데, 끝에서는 옮길 값이 없습니다. 그래서 칸이 아무리 많아도 한 번에 끝납니다. O(1)입니다.

### 08-3 빈 스택과 가득 찬 스택

08-2의 스택은 두 가지 상황에서 고장 납니다. 비어 있는데 `Pop`하면 `count`가 `-1`이 되어 `items[-1]`을 읽으려다 `IndexOutOfRangeException`이 납니다. 칸이 모두 찼는데 `Push`하면 `items[5]`처럼 없는 칸에 쓰려다 같은 예외가 납니다. 어느 쪽이든 예외 이름만 보고는 스택을 잘못 썼다는 사실을 알기 어렵습니다.

그래서 꺼내기 전에 비었는지, 넣기 전에 찼는지를 먼저 검사하고, 문제가 있으면 C# Chapter 16의 `throw`로 뜻이 분명한 메시지를 던집니다. 아래를 실행해 두 상황이 메시지로 드러나는지 확인해 보세요.

```csharp
using System;

class IntStack
{
    int[] items;
    int count;

    public IntStack(int capacity)
    {
        items = new int[capacity];
        count = 0;
    }

    public bool IsEmpty()
    {
        return count == 0;
    }

    public bool IsFull()
    {
        return count == items.Length;
    }

    public void Push(int value)
    {
        if (IsFull())
        {
            throw new Exception("스택이 가득 찼습니다");
        }
        items[count] = value;
        count++;
    }

    public int Pop()
    {
        if (IsEmpty())
        {
            throw new Exception("스택이 비었습니다");
        }
        count--;
        return items[count];
    }
}

class Program
{
    static void Main()
    {
        IntStack stack = new IntStack(2);

        try
        {
            stack.Push(1);
            stack.Push(2);
            stack.Push(3);
        }
        catch (Exception ex)
        {
            Console.WriteLine(ex.Message);
        }

        while (!stack.IsEmpty())
        {
            Console.WriteLine($"꺼냄: {stack.Pop()}");
        }

        try
        {
            stack.Pop();
        }
        catch (Exception ex)
        {
            Console.WriteLine(ex.Message);
        }
    }
}
```

**예상 출력**

```text
스택이 가득 찼습니다
꺼냄: 2
꺼냄: 1
스택이 비었습니다
```

**코드 해석**
- `IsFull()`은 `count`가 배열 칸 수와 같으면 참입니다. 칸이 2개이므로 세 번째 `Push(3)`에서 예외를 던집니다.
- `while (!stack.IsEmpty())`는 "비지 않은 동안" 꺼냅니다. 꺼내기 전에 비었는지 묻는 이 모양을 가장 많이 씁니다.
- 빈 스택에서 `Pop()`을 부르면 우리가 정한 메시지 `스택이 비었습니다`가 나옵니다.

두 문제는 성격이 다릅니다. 가득 찬 스택은 **칸이 모자라서** 생긴 문제이므로, Chapter 07의 동적 배열처럼 두 배 큰 배열로 옮겨 담으면 없앨 수 있습니다. 빈 스택은 **꺼낼 값이 없어서** 생긴 문제라 스택을 어떻게 만들어도 사라지지 않습니다. 스택을 쓰는 쪽이 꺼내기 전에 비었는지 물어야 합니다.

### 08-4 C#이 주는 스택 `Stack<T>`

C#에는 이미 만들어진 스택 `Stack<T>`가 있습니다. C# Chapter 20의 20-8, 20-9에서 다룬 컬렉션입니다. 안에서 하는 일은 `IntStack`과 같습니다. 배열 하나와 개수 하나를 두고 끝에서만 넣고 꺼냅니다. 다른 점은 네 가지입니다.

| | 직접 만든 `IntStack` | `Stack<T>` |
|---|---|---|
| 담는 타입 | `int`만 | `Stack<int>`, `Stack<char>`, `Stack<string>`처럼 `<>` 안에 적은 타입 |
| 칸이 다 찼을 때 | 예외를 던짐 | 더 큰 배열로 옮겨 담고 계속 받음 |
| 개수 | `Count()` 메서드 | `Count` 프로퍼티, 괄호 없이 씀 |
| 빈 스택에서 `Pop`, `Peek` | 우리가 던진 `Exception` | `InvalidOperationException` |

`Push`, `Pop`, `Peek`의 이름과 뜻은 그대로입니다. 타입을 `<>` 안에 적는 것은 C# Chapter 18의 제네릭입니다. 아래를 실행해 칸 수를 정하지 않아도 값이 계속 들어가는지, 빈 스택에서 꺼내면 어떤 예외가 나는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Stack<int> stack = new Stack<int>();
        for (int i = 1; i <= 100; i++)
        {
            stack.Push(i * 10);
        }

        Console.WriteLine($"개수: {stack.Count}");
        Console.WriteLine($"맨 위: {stack.Peek()}");
        Console.WriteLine($"꺼냄: {stack.Pop()}");
        Console.WriteLine($"꺼냄: {stack.Pop()}");
        Console.WriteLine($"개수: {stack.Count}");

        Stack<string> windows = new Stack<string>();
        windows.Push("인벤토리");
        windows.Push("아이템 정보");
        windows.Push("버리기 확인");

        while (windows.Count > 0)
        {
            Console.WriteLine($"닫음: {windows.Pop()}");
        }

        try
        {
            windows.Pop();
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine($"예외: {ex.Message}");
        }
    }
}
```

**예상 출력**

```text
개수: 100
맨 위: 1000
꺼냄: 1000
꺼냄: 990
개수: 98
닫음: 버리기 확인
닫음: 아이템 정보
닫음: 인벤토리
예외: Stack empty.
```

**코드 해석**
- `new Stack<int>()`에는 칸 수를 넘기지 않았습니다. 100개를 넣는 동안 칸이 모자랄 때마다 `Stack<T>`가 스스로 더 큰 배열로 옮겨 담았습니다. Chapter 07의 `IntList`가 `Add`에서 하던 일과 같습니다.
- `Stack<string> windows`는 08-1의 겹친 창입니다. 연 순서는 인벤토리, 아이템 정보, 버리기 확인이고, 닫히는 순서는 그 거꾸로입니다.
- `while (windows.Count > 0)`은 08-3의 `while (!stack.IsEmpty())`와 같은 뜻입니다. `Stack<T>`에는 `IsEmpty`가 없으므로 `Count`를 0과 비교합니다.
- 마지막 `Pop()`은 빈 스택에서 불렀습니다. `Stack<T>`도 `IntStack`처럼 값을 돌려주는 대신 예외를 던집니다. 칸은 알아서 늘려 주지만, 없는 값을 만들어 줄 수는 없기 때문입니다.

`Stack<T>`를 쓸 때 조심할 것은 결국 하나입니다. **`Pop`이나 `Peek` 앞에서는 `Count`가 0인지 먼저 확인합니다.**

### 08-5 스택으로 괄호 검사하기

대화 스크립트나 스킬 수식을 문자열로 적다 보면 `(공격력 + [무기 보너스]) * 2`처럼 괄호가 겹칩니다. 여는 괄호와 닫는 괄호의 짝이 맞는지 검사해 봅시다. 규칙은 세 가지입니다. 닫는 괄호는 **가장 최근에 열린** 괄호와 종류가 같아야 하고, 닫을 때 열린 괄호가 없으면 안 되며, 다 읽은 뒤 열린 채 남은 괄호가 없어야 합니다.

"가장 최근에 열린 것부터 닫힌다"는 나중에 넣은 것이 먼저 나오는 스택과 똑같습니다. 여는 괄호를 만나면 `Push`하고, 닫는 괄호를 만나면 `Pop`해서 짝을 맞춰 봅니다. `([{}])`를 읽는 동안 스택은 이렇게 바뀝니다. 오른쪽이 맨 위입니다.

| 읽은 글자 | 하는 일 | 스택 |
|---|---|---|
| `(` | 넣음 | `(` |
| `[` | 넣음 | `(` `[` |
| `{` | 넣음 | `(` `[` `{` |
| `}` | 꺼낸 `{`와 짝이 맞음 | `(` `[` |
| `]` | 꺼낸 `[`와 짝이 맞음 | `(` |
| `)` | 꺼낸 `(`와 짝이 맞음 | 비어 있음 |

글자를 담아야 하므로 `Stack<char>`를 씁니다. 아래를 실행해 네 문자열의 검사 결과를 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool IsBalanced(string text)
    {
        Stack<char> open = new Stack<char>();

        foreach (char c in text)
        {
            if (c == '(' || c == '[' || c == '{')
            {
                open.Push(c);
            }
            else if (c == ')' || c == ']' || c == '}')
            {
                if (open.Count == 0)
                {
                    return false;
                }

                char last = open.Pop();
                if (c == ')' && last != '(') return false;
                if (c == ']' && last != '[') return false;
                if (c == '}' && last != '{') return false;
            }
        }

        return open.Count == 0;
    }

    static void Main()
    {
        string[] texts = { "(atk + [bonus]) * 2", "([)]", "(()", "())" };

        foreach (string t in texts)
        {
            Console.WriteLine($"{t} -> {IsBalanced(t)}");
        }
    }
}
```

**예상 출력**

```text
(atk + [bonus]) * 2 -> True
([)] -> False
(() -> False
()) -> False
```

**코드 해석**
- 괄호가 아닌 글자는 두 `if`에 모두 걸리지 않아 건너뜁니다.
- `([)]`는 `)`를 만났을 때 가장 최근에 열린 것이 `[`라서 종류가 달라 `false`입니다. 여는 괄호와 닫는 괄호의 개수만 세는 방법으로는 이 경우를 잡을 수 없습니다.
- `(()`는 끝까지 읽은 뒤 `(`가 하나 남아 `open.Count == 0`이 거짓입니다. `())`는 마지막 `)`에서 스택이 비어 있어 `false`입니다.
- `if` 뒤에 문장이 하나뿐이면 중괄호 없이 한 줄로 쓸 수 있습니다. 세 줄이 모두 같은 모양이라 이렇게 줄였습니다.

`false`가 나오는 길이 세 갈래라는 점을 기억해 두세요. 닫을 때 스택이 비어 있거나, 꺼낸 괄호와 종류가 다르거나, 다 읽었는데 스택에 남은 것이 있을 때입니다. 괄호가 `(`와 `)` 한 종류뿐이라면 스택에는 `(`만 쌓이므로 종류를 비교하는 둘째 갈래가 사라집니다. 이때는 스택에 무엇이 들었는지는 중요하지 않고 **몇 개가 들었는지**만 중요합니다.

### 08-6 스택으로 이동 되돌리기

퍼즐 게임에는 방금 한 이동을 취소하는 **되돌리기** 기능이 있습니다. 여러 번 누르면 최근 이동부터 차례로 취소됩니다. 이것도 나중에 한 일이 먼저 취소되므로 스택입니다. 플레이어가 움직이기 **직전 위치**를 스택에 `Push`하고, 되돌리기를 누르면 `Pop`한 위치로 돌아가면 됩니다. 벽에 막혀 움직이지 못한 입력은 기록하지 않습니다.

위치는 x와 y 두 값입니다. 스택 한 칸에 두 값을 함께 넣어야 하므로, C# 과정 Chapter 15에서 실수 두 개를 `struct Vec2`로 묶은 것처럼 칸 번호 정수 두 개를 `struct Cell`로 묶어 `Stack<Cell>`에 담습니다.

키 입력 대신 명령 문자열 `"ZRRDRDDZZ"`를 차례로 실행합니다. `R`, `D`, `L`, `U`는 오른쪽, 아래, 왼쪽, 위 이동, `Z`는 되돌리기입니다. 맵과 `IsWalkable`은 Chapter 04의 약속 그대로이고, 플레이어는 `@`가 있는 `(1, 1)`에서 출발합니다. 아래를 실행해 명령마다 위치가 어떻게 바뀌는지 확인해 보세요.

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

    static void Main()
    {
        string[] lines =
        {
            "#######",
            "#@    #",
            "# ##  #",
            "#  # G#",
            "#######"
        };
        char[,] map = LoadMap(lines);
        Cell player = new Cell(1, 1);
        Stack<Cell> history = new Stack<Cell>();

        foreach (char command in "ZRRDRDDZZ")
        {
            if (command == 'Z')
            {
                if (history.Count == 0)
                {
                    Console.WriteLine($"Z: 되돌릴 기록 없음 {player}");
                    continue;
                }
                player = history.Pop();
                Console.WriteLine($"Z: 되돌림 {player}");
                continue;
            }

            int nx = player.X;
            int ny = player.Y;
            if (command == 'R') nx++;
            if (command == 'L') nx--;
            if (command == 'D') ny++;
            if (command == 'U') ny--;

            if (!IsWalkable(map, nx, ny))
            {
                Console.WriteLine($"{command}: 막힘 {player}");
                continue;
            }

            history.Push(player);
            player = new Cell(nx, ny);
            Console.WriteLine($"{command}: 이동 {player}");
        }

        Console.WriteLine($"남은 기록: {history.Count}개");
    }
}
```

**예상 출력**

```text
Z: 되돌릴 기록 없음 (1, 1)
R: 이동 (2, 1)
R: 이동 (3, 1)
D: 막힘 (3, 1)
R: 이동 (4, 1)
D: 이동 (4, 2)
D: 이동 (4, 3)
Z: 되돌림 (4, 2)
Z: 되돌림 (4, 1)
남은 기록: 3개
```

**코드 해석**
- `foreach (char command in "ZRRDRDDZZ")`는 명령 문자열을 한 글자씩 꺼냅니다. 키 입력으로 바꾸려면 이 자리에 Chapter 04의 `Console.ReadKey(true).Key` 루프를 넣으면 됩니다.
- `Cell`은 C# Chapter 15의 `struct`입니다. `ToString`을 재정의해 두었으므로 `{player}`처럼 문자열에 넣으면 `(x, y)` 모양으로 찍힙니다.
- 움직이기 전에 `history.Push(player);`로 지금 위치를 적어 둡니다. `Cell`은 `struct`라서 넣는 순간의 값이 복사되어 저장됩니다. 그 뒤에 `player`를 바꿔도 스택 안의 기록은 변하지 않습니다.
- 네 번째 명령 `D`는 `(3, 2)`가 벽이라 막혔고, 기록에도 남지 않았습니다. 그래서 되돌리기 두 번이 `(4, 2)`, `(4, 1)`로 정확히 돌아옵니다.
- 맨 처음 `Z`는 기록이 비어 있어 `Pop`하지 않고 안내만 합니다. 08-4에서 말한 `Count` 확인입니다.

### 08-7 뒤에 오는 값을 봐야 답이 정해지는 문제

디펜스 게임에서 웨이브마다 몰려오는 적의 전투력이 배열로 주어집니다.

```text
웨이브 번호   0  1  2  3  4  5  6
전투력       3  7  5  2  6  9  4
```

웨이브마다 "**지금보다 센 웨이브가 처음 오는 것은 몇 웨이브 뒤인가**"를 알려 주려고 합니다. 0번 웨이브(3)는 바로 다음 1번(7)이 더 세므로 답이 1입니다. 1번 웨이브(7)는 5번(9)에 가서야 더 센 웨이브를 만나므로 답이 4입니다. 5번과 6번처럼 뒤에 더 센 웨이브가 없으면 0으로 적습니다.

가장 먼저 떠오르는 방법은 웨이브마다 뒤쪽을 하나씩 훑어보는 것입니다. 아래를 실행해 답을 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] power = { 3, 7, 5, 2, 6, 9, 4 };
        int[] answer = new int[power.Length];

        for (int i = 0; i < power.Length; i++)
        {
            for (int j = i + 1; j < power.Length; j++)
            {
                if (power[j] > power[i])
                {
                    answer[i] = j - i;
                    break;
                }
            }
        }

        Console.WriteLine(string.Join(" ", answer));
    }
}
```

**예상 출력**

```text
1 4 2 1 1 0 0
```

**코드 해석**
- 바깥 `for`의 `i`가 답을 구할 웨이브이고, 안쪽 `for`의 `j`가 그 뒤의 웨이브를 차례로 가리킵니다.
- 더 센 웨이브를 처음 만나면 번호 차이 `j - i`를 적고 `break`로 안쪽 반복을 끝냅니다. 끝까지 못 만나면 `answer[i]`는 배열을 만들 때 들어간 0 그대로입니다.
- `string.Join(" ", answer)`는 C# Chapter 07의 07-15에서 배운 대로 배열의 값을 공백으로 이어 붙입니다.

답은 맞지만 느려질 수 있습니다. 전투력이 `9 8 7 6 5 ...`처럼 계속 내려가기만 하면 어느 웨이브도 더 센 웨이브를 만나지 못해 안쪽 반복이 매번 끝까지 갑니다. 웨이브가 `n`개이면 비교를 약 `n × n / 2`번 합니다. Chapter 02의 O(n²)입니다. 웨이브가 10만 개이면 약 50억 번입니다.

느린 까닭은 **같은 값을 여러 번 다시 보기** 때문입니다. 위 배열에서 4번 웨이브(6)는 1번, 2번, 3번 웨이브의 답을 구할 때마다 한 번씩, 세 번이나 다시 읽힙니다.

거꾸로 생각해 봅시다. 웨이브를 앞에서부터 한 번만 읽어 나가면서, 답을 아직 모르는 웨이브는 "**기다리는 중**"이라고 적어 둡니다. 새 웨이브를 읽을 때마다 기다리는 웨이브들에게 "네가 기다리던 더 센 웨이브가 나냐?" 하고 물어봅니다. 맞으면 그 웨이브의 답이 그 자리에서 정해집니다. 그러면 뒤를 훑으러 갈 필요가 없습니다.

남은 질문은 기다리는 웨이브를 **어디에 적어 두느냐**입니다. 기다리는 웨이브가 여럿일 때 그 전투력을 적은 순서대로 늘어놓고 살펴봅시다. 3번 웨이브까지 읽은 때에 기다리는 것은 1번(7), 2번(5), 3번(2)입니다.

```text
기다리는 웨이브   1번  2번  3번
전투력           7    5    2
```

전투력이 뒤로 갈수록 작아집니다. 우연이 아닙니다. 만약 뒤에 적힌 웨이브가 앞에 적힌 웨이브보다 셌다면, 앞의 웨이브는 그 웨이브를 읽는 순간 답이 정해져 목록에서 빠졌을 것입니다. 그래서 기다리는 목록은 **언제나 뒤로 갈수록 전투력이 작거나 같습니다.**

이 성질 덕분에 새 웨이브가 왔을 때 목록 전체를 볼 필요가 없습니다. **가장 나중에 적은 것**부터 물어보면 됩니다. 가장 나중에 적은 것이 가장 약하므로, 그것조차 새 웨이브보다 약하지 않다면 그 앞의 것들은 물어볼 것도 없이 계속 기다려야 합니다. 가장 나중에 적은 것부터 살펴보고, 답이 정해지면 빼고, 새 웨이브는 다시 맨 뒤에 적습니다. 넣는 곳과 빼는 곳이 같은 끝입니다. 스택입니다.

### 08-8 기다리는 번호를 스택에 쌓기

스택에는 전투력이 아니라 **웨이브 번호**를 넣습니다. 답이 "몇 웨이브 뒤인가"이므로 번호가 있어야 빼기를 할 수 있고, 전투력은 번호만 알면 `power[번호]`로 언제든 다시 읽을 수 있기 때문입니다.

새 웨이브 `i`를 읽을 때마다 하는 일은 두 가지입니다.

1. 스택 맨 위 번호 `j`의 전투력이 `power[i]`보다 작은 동안, `j`를 꺼내고 `answer[j] = i - j`로 답을 확정합니다.
2. `i`를 스택에 넣습니다. `i`의 답은 아직 모르기 때문입니다.

아래를 실행해 어느 웨이브의 답이 언제 정해지는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] power = { 3, 7, 5, 2, 6, 9, 4 };
        int[] answer = new int[power.Length];
        Stack<int> waiting = new Stack<int>();

        for (int i = 0; i < power.Length; i++)
        {
            Console.WriteLine($"{i}번({power[i]}) 읽음");

            while (waiting.Count > 0 && power[waiting.Peek()] < power[i])
            {
                int j = waiting.Pop();
                answer[j] = i - j;
                Console.WriteLine($"  {j}번({power[j]}) 확정: {answer[j]}");
            }

            waiting.Push(i);
        }

        Console.WriteLine($"끝까지 기다린 웨이브: {waiting.Count}개");
        Console.WriteLine(string.Join(" ", answer));
    }
}
```

**예상 출력**

```text
0번(3) 읽음
1번(7) 읽음
  0번(3) 확정: 1
2번(5) 읽음
3번(2) 읽음
4번(6) 읽음
  3번(2) 확정: 1
  2번(5) 확정: 2
5번(9) 읽음
  4번(6) 확정: 1
  1번(7) 확정: 4
6번(4) 읽음
끝까지 기다린 웨이브: 2개
1 4 2 1 1 0 0
```

**코드 해석**
- `waiting.Peek()`은 가장 나중에 넣은 웨이브 번호입니다. `power[waiting.Peek()]`로 그 웨이브의 전투력을 읽어 새 웨이브와 비교합니다.
- `while`의 조건은 `waiting.Count > 0`을 먼저 적었습니다. `&&`는 왼쪽이 거짓이면 오른쪽을 계산하지 않으므로, 스택이 비었을 때 `Peek()`을 부르지 않습니다. 순서를 바꾸면 빈 스택에서 `Peek()`을 불러 예외가 납니다.
- 4번(6)을 읽을 때 3번(2)과 2번(5)이 차례로 확정되고, 그다음 맨 위인 1번(7)은 6보다 약하지 않으므로 `while`이 멈춥니다. 1번 아래에 무엇이 있든 더 볼 필요가 없습니다.
- 반복이 끝났을 때 스택에 남은 5번(9)과 6번(4)은 끝까지 더 센 웨이브를 만나지 못했습니다. `answer`의 칸은 처음부터 0이므로 따로 할 일이 없습니다.

스택이 어떻게 바뀌었는지 표로 따라가 보면 08-7에서 말한 성질이 보입니다. 오른쪽이 맨 위이고, 괄호 안은 전투력입니다.

| 읽은 웨이브 | 꺼내며 확정한 것 | 넣은 뒤 스택 |
|---|---|---|
| 0번(3) | 없음 | 0(3) |
| 1번(7) | 0번 | 1(7) |
| 2번(5) | 없음 | 1(7) 2(5) |
| 3번(2) | 없음 | 1(7) 2(5) 3(2) |
| 4번(6) | 3번, 2번 | 1(7) 4(6) |
| 5번(9) | 4번, 1번 | 5(9) |
| 6번(4) | 없음 | 5(9) 6(4) |

어느 줄에서도 스택의 전투력은 위로 갈수록 작아집니다.

`for` 안에 `while`이 들어 있어 두 겹 반복처럼 보이지만 O(n²)이 아닙니다. 웨이브 번호 하나는 스택에 **한 번 들어가고 많아야 한 번 나옵니다.** 그래서 `Push`는 모두 합쳐 `n`번, `Pop`도 모두 합쳐 `n`번을 넘지 못합니다. 전체 일은 `n`에 비례합니다. O(n)입니다. 웨이브가 10만 개여도 `Push`와 `Pop`을 합쳐 20만 번 안에 끝납니다.

이 방법은 전투력 문제에만 쓰는 것이 아닙니다. 아래 두 가지만 바꾸면 모양이 같은 여러 문제에 쓸 수 있습니다.

| 바꿀 곳 | 이 예제에서는 | 바꾸면 |
|---|---|---|
| `while`의 비교 | `<`, 더 센 것을 기다림 | `>`로 바꾸면 더 약한 것을 기다림 |
| 끝까지 남은 번호 | 0 그대로 둠 | 남은 것을 하나씩 꺼내며 다른 값을 적음. 예를 들어 마지막 번호까지의 거리 `power.Length - 1 - j` |

08-5의 괄호 검사와 08-6의 되돌리기도 다시 보면 같은 일을 하고 있었습니다. 여는 괄호는 **짝이 아직 안 나온 것**이고, 이동 기록은 **아직 되돌리지 않은 것**입니다. 스택은 "아직 끝나지 않은 일을 쌓아 두는 곳"이고, 끝낼 때는 가장 최근 것부터 끝냅니다.

| 쓰임 | 스택에 쌓는 것 | 꺼내는 때 |
|---|---|---|
| 겹친 창 닫기 | 열려 있는 창 | 닫기 키를 눌렀을 때 |
| 괄호 검사 | 짝을 기다리는 여는 괄호 | 닫는 괄호를 만났을 때 |
| 되돌리기 | 움직이기 직전 위치 | 되돌리기를 눌렀을 때 |
| 더 센 웨이브 찾기 | 답을 기다리는 웨이브 번호 | 더 센 웨이브를 읽었을 때 |

> **Unity에서는** 에디터의 `Ctrl+Z`가 바로 되돌리기 스택입니다. 게임 쪽에서는 퍼즐 게임의 되돌리기 버튼을 08-6처럼 만들고, 일시정지 메뉴 위에 옵션 창, 그 위에 확인 창이 겹치는 UI를 08-4의 `windows`처럼 스택에 쌓아 두었다가 닫기 키가 눌릴 때마다 맨 위 창부터 닫습니다. Unity용 C#에도 `Stack<T>`가 그대로 있습니다.

### 08-9 프로그래머스에서 풀어 보기

- [올바른 괄호](https://school.programmers.co.kr/learn/courses/30/lessons/12909): 08-5의 괄호 검사입니다. 괄호가 한 종류뿐이므로 `false`가 되는 세 갈래 가운데 어느 것이 남는지 먼저 생각해 보세요.
- [주식가격](https://school.programmers.co.kr/learn/courses/30/lessons/42584): 08-7, 08-8의 방법입니다. 기다리는 것이 무엇인지, 끝까지 스택에 남은 번호에는 무엇을 적어야 하는지를 08-8의 「바꿀 곳」 표에 맞춰 정하면 됩니다.

## 연습문제

### 1. 문자열 뒤집기

문자열 `"STAGE"`를 `Stack<char>`에 한 글자씩 넣었다가 모두 꺼내 거꾸로 뒤집으세요. `foreach`로 `Push`하고, `while (stack.Count > 0)`으로 `Pop`합니다.

```text
EGATS
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Stack<char> stack = new Stack<char>();
        foreach (char c in "STAGE")
        {
            stack.Push(c);
        }

        string result = "";
        while (stack.Count > 0)
        {
            result += stack.Pop();
        }
        Console.WriteLine(result);
    }
}
```

꺼낸 글자를 `string result = "";`에 `result += stack.Pop();`으로 이어 붙입니다. 마지막에 넣은 `E`가 먼저 나오므로 거꾸로 된 문자열이 됩니다.

</details>

### 2. 가득 차지 않는 스택

08-3의 `IntStack`은 칸이 다 차면 예외를 던집니다. `Push`를 고쳐, 가득 찼을 때 예외를 던지는 대신 **두 배 큰 배열**을 만들어 값을 옮겨 담은 뒤 계속 넣게 하세요. 지금 칸 수를 돌려주는 `Capacity()`도 추가합니다. 칸이 2개인 스택에 1부터 5까지 넣으면서 넣을 때마다 개수와 칸 수를 출력하고, 마지막에 모두 꺼냅니다.

```text
1 넣음: 개수 1, 칸 2
2 넣음: 개수 2, 칸 2
3 넣음: 개수 3, 칸 4
4 넣음: 개수 4, 칸 4
5 넣음: 개수 5, 칸 8
5 4 3 2 1
```

<details><summary>정답</summary>

```csharp
using System;

class IntStack
{
    int[] items;
    int count;

    public IntStack(int capacity)
    {
        items = new int[capacity];
        count = 0;
    }

    public int Count()
    {
        return count;
    }

    public int Capacity()
    {
        return items.Length;
    }

    public bool IsEmpty()
    {
        return count == 0;
    }

    public bool IsFull()
    {
        return count == items.Length;
    }

    public void Push(int value)
    {
        if (IsFull())
        {
            int[] bigger = new int[items.Length * 2];
            for (int i = 0; i < count; i++)
            {
                bigger[i] = items[i];
            }
            items = bigger;
        }
        items[count] = value;
        count++;
    }

    public int Pop()
    {
        if (IsEmpty())
        {
            throw new Exception("스택이 비었습니다");
        }
        count--;
        return items[count];
    }
}

class Program
{
    static void Main()
    {
        IntStack stack = new IntStack(2);
        for (int v = 1; v <= 5; v++)
        {
            stack.Push(v);
            Console.WriteLine($"{v} 넣음: 개수 {stack.Count()}, 칸 {stack.Capacity()}");
        }

        string line = "";
        while (!stack.IsEmpty())
        {
            line += stack.Pop() + " ";
        }
        Console.WriteLine(line.Trim());
    }
}
```

가득 찼을 때 `items.Length * 2`칸짜리 `bigger`를 만들고, 0번 칸부터 `count`개를 같은 칸 번호로 옮긴 뒤 `items = bigger;`로 바꿔 답니다. 칸 번호가 그대로이므로 맨 위는 여전히 `items[count - 1]`입니다. 3을 넣을 때 2칸이 4칸으로, 5를 넣을 때 4칸이 8칸으로 늘었습니다. `Pop`의 빈 스택 검사는 그대로 둡니다.

</details>

### 3. 다시 하기

08-6에 **다시 하기**를 추가하세요. `Y` 명령은 방금 되돌린 이동을 다시 합니다. 되돌릴 때 현재 위치를 `redo` 스택에 넣고, `Y`를 하면 `redo`에서 꺼낸 위치로 가면서 현재 위치를 `history`에 넣습니다. 새로 이동하면 `redo`를 비웁니다. `Stack<Cell> redo`를 하나 더 두고, 새 이동 때 스택을 모두 비우는 `redo.Clear();`를 부릅니다. 명령은 `"RRZZYY"`입니다.

```text
R: 이동 (2, 1)
R: 이동 (3, 1)
Z: 되돌림 (2, 1)
Z: 되돌림 (1, 1)
Y: 다시 (2, 1)
Y: 다시 (3, 1)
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

    static void Main()
    {
        string[] lines =
        {
            "#######",
            "#@    #",
            "# ##  #",
            "#  # G#",
            "#######"
        };
        char[,] map = LoadMap(lines);
        Cell player = new Cell(1, 1);
        Stack<Cell> history = new Stack<Cell>();
        Stack<Cell> redo = new Stack<Cell>();

        foreach (char command in "RRZZYY")
        {
            if (command == 'Z')
            {
                if (history.Count == 0)
                {
                    Console.WriteLine($"Z: 되돌릴 기록 없음 {player}");
                    continue;
                }
                redo.Push(player);
                player = history.Pop();
                Console.WriteLine($"Z: 되돌림 {player}");
                continue;
            }

            if (command == 'Y')
            {
                if (redo.Count == 0)
                {
                    Console.WriteLine($"Y: 다시 할 기록 없음 {player}");
                    continue;
                }
                history.Push(player);
                player = redo.Pop();
                Console.WriteLine($"Y: 다시 {player}");
                continue;
            }

            int nx = player.X;
            int ny = player.Y;
            if (command == 'R') nx++;
            if (command == 'L') nx--;
            if (command == 'D') ny++;
            if (command == 'U') ny--;

            if (!IsWalkable(map, nx, ny))
            {
                Console.WriteLine($"{command}: 막힘 {player}");
                continue;
            }

            history.Push(player);
            redo.Clear();
            player = new Cell(nx, ny);
            Console.WriteLine($"{command}: 이동 {player}");
        }
    }
}
```

`Z`에서는 `redo.Push(player); player = history.Pop();`, `Y`에서는 `history.Push(player); player = redo.Pop();`을 합니다. 둘 다 꺼내기 전에 `Count == 0`을 검사합니다.

</details>

### 4. 망루에서 보이는 거리

망루가 한 줄로 서 있고, 높이가 `{ 4, 2, 3, 5, 1, 1, 3 }`입니다. 망루마다 오른쪽을 바라볼 때 **자기와 높이가 같거나 더 높은 망루**가 처음 나오면 거기서 시야가 막힙니다. 망루마다 시야가 막히는 망루까지 몇 칸인지 출력하세요. 끝까지 막는 망루가 없으면 마지막 망루까지의 칸 수를 적습니다. 08-8처럼 번호를 `Stack<int>`에 쌓아 한 번만 훑어서 구합니다.

```text
3 1 1 3 1 1 0
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] height = { 4, 2, 3, 5, 1, 1, 3 };
        int[] answer = new int[height.Length];
        Stack<int> waiting = new Stack<int>();

        for (int i = 0; i < height.Length; i++)
        {
            while (waiting.Count > 0 && height[waiting.Peek()] <= height[i])
            {
                int j = waiting.Pop();
                answer[j] = i - j;
            }
            waiting.Push(i);
        }

        while (waiting.Count > 0)
        {
            int j = waiting.Pop();
            answer[j] = height.Length - 1 - j;
        }

        Console.WriteLine(string.Join(" ", answer));
    }
}
```

08-8에서 바꾼 곳은 두 군데입니다. 같은 높이도 시야를 막으므로 비교가 `<`에서 `<=`로 바뀌었습니다. 그리고 반복이 끝난 뒤 스택에 남은 번호는 막는 망루를 만나지 못한 것이므로, 하나씩 꺼내며 마지막 망루까지의 거리 `height.Length - 1 - j`를 적습니다. 3번 망루(5)는 뒤에 더 높은 망루가 없어 `6 - 3`인 3이고, 마지막 6번 망루는 `6 - 6`인 0입니다.

</details>

---

[<< 이전 문서](./07-dynamic-array.md) / [다음 문서 >>](./09-queue-simulation.md)

[상위 문서로 돌아가기](./README.md)
