# Chapter 17 스택과 큐 직접 만들기

## 학습 목표
- 배열과 개수 변수로 스택을 만들고 `Push`·`Pop`·`Peek`과 빈 스택·가득 찬 스택을 처리할 수 있다.
- 원형 배열로 큐를 만들어, 앞에서 꺼내 생긴 빈자리를 다시 쓸 수 있다.
- 스택으로 괄호 짝 검사와 이동 되돌리기 기능을 만들 수 있다.

## 본문

### 17-1 배열로 스택 만들기

C# Chapter 20에서 `Stack<T>`는 나중에 넣은 값이 먼저 나오고, `Queue<T>`는 먼저 넣은 값이 먼저 나온다고 배웠습니다. Chapter 15와 16에서도 이 둘을 여러 번 썼습니다. 두 자료구조를 **배열로 직접** 만들어 보면 안에서 무슨 일이 일어나는지 보입니다. 원리를 알면 빈 스택에서 `Pop`하면 왜 오류가 나는지, 큐가 왜 빠른지 설명할 수 있습니다.

스택은 접시 더미입니다. 접시는 맨 위에만 올리고 맨 위에서만 꺼냅니다. 배열로 만들 때는 칸을 넉넉히 만들어 두고, 지금 접시가 몇 장인지를 `count`에 적어 둡니다. 그러면 맨 위 접시는 언제나 `items[count - 1]` 칸에 있습니다. 값을 맨 위에 올리는 **Push**는 `items[count]`에 넣고 `count`를 1 늘립니다. 맨 위 값을 꺼내는 **Pop**은 `count`를 1 줄이고 그 칸의 값을 돌려줍니다. 꺼내지 않고 맨 위 값만 보는 것은 **Peek**입니다.

아래를 실행해 마지막에 넣은 30이 먼저 나오는지 확인해 보세요.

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
- `Pop`은 `count--`로 개수를 먼저 줄인 뒤 그 칸 값을 돌려줍니다. 배열에서 값을 지우지는 않지만, `count`보다 뒤쪽 칸은 없는 것으로 봅니다.
- 값 넣기와 꺼내기가 배열 끝에서만 일어나므로 칸이 아무리 많아도 한 번에 끝납니다. O(1)입니다.

### 17-2 빈 스택과 가득 찬 스택

17-1의 스택은 두 가지 상황에서 고장 납니다. 비어 있는데 `Pop`하면 `count`가 `-1`이 되어 `items[-1]`을 읽으려다 `IndexOutOfRangeException`이 납니다. 칸이 모두 찼는데 `Push`하면 `items[5]`처럼 없는 칸에 쓰려다 같은 예외가 납니다. 어느 쪽이든 예외 이름만 보고는 스택을 잘못 썼다는 사실을 알기 어렵습니다.

그래서 꺼내기 전에 비었는지, 넣기 전에 찼는지를 먼저 검사하고, 문제가 있으면 C# Chapter 16의 `throw`로 뜻이 분명한 메시지를 던집니다. C#의 `Stack<T>`도 빈 상태에서 `Pop`하면 예외를 던집니다. 아래를 실행해 두 상황이 메시지로 드러나는지 확인해 보세요.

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

### 17-3 배열로 큐를 만들 때의 문제

큐는 줄 서기입니다. 뒤에 서고 앞에서 나갑니다. 배열로 만들면 넣기는 스택처럼 끝에 붙이면 되는데, 꺼내기가 문제입니다. 맨 앞 0번 칸을 꺼낸 뒤 남은 값을 모두 한 칸씩 앞으로 당기면, 줄이 길수록 당기는 횟수가 늘어 O(n)이 됩니다.

당기지 말고 "맨 앞이 몇 번 칸인지"를 `head`에 적어 두고 꺼낼 때마다 `head`를 1 늘리면 당기기는 사라집니다. 대신 다른 문제가 생깁니다. 칸이 5개인 배열에서 다섯 번 넣고 세 번 꺼내면 아래처럼 됩니다. `_`는 비어 있는 칸입니다.

```text
칸 번호   0  1  2  3  4
값       _  _  _  D  E
               head = 3, 뒤에 넣을 자리 = 5 (없음)
```

앞쪽 0~2번 칸이 비어 있는데도 뒤에 넣을 자리가 배열 끝을 넘어서 더 넣을 수 없습니다. 해결 아이디어는 배열 끝과 앞을 **이어 붙인 고리**로 보는 것입니다. 4번 칸 다음을 0번 칸으로 보면 빈 앞자리를 다시 쓸 수 있습니다. 이렇게 끝과 처음을 이어 쓰는 배열을 **원형 배열**이라고 하고, 원형 배열로 만든 큐를 원형 큐라고 부릅니다.

"4 다음은 0"을 계산하는 방법은 Chapter 04의 나머지입니다. 칸 수가 5이면 `(4 + 1) % 5`가 0입니다. 칸 번호에 1을 더한 뒤 언제나 `% 칸 수`를 하면 끝에서 자연스럽게 처음으로 돌아옵니다.

### 17-4 원형 배열 큐

원형 큐는 맨 앞 칸 번호 `head`와 들어 있는 개수 `count`만 기억합니다. 뒤에 넣을 칸은 `(head + count) % 칸 수`로 계산합니다. **Enqueue**는 그 칸에 넣고 `count`를 늘리고, **Dequeue**는 `head` 칸 값을 꺼낸 뒤 `head`를 `(head + 1) % 칸 수`로 옮기고 `count`를 줄입니다.

배열 안이 실제로 어떻게 바뀌는지 보려고 `Dump` 메서드로 칸 전체를 찍어 봅니다. 아래를 실행해 꺼낸 앞자리에 새 값이 들어가는지 확인해 보세요.

```csharp
using System;

class IntQueue
{
    int[] items;
    int head;
    int count;

    public IntQueue(int capacity)
    {
        items = new int[capacity];
        head = 0;
        count = 0;
    }

    public int Count()
    {
        return count;
    }

    public void Enqueue(int value)
    {
        if (count == items.Length)
        {
            throw new Exception("큐가 가득 찼습니다");
        }
        int tail = (head + count) % items.Length;
        items[tail] = value;
        count++;
    }

    public int Dequeue()
    {
        if (count == 0)
        {
            throw new Exception("큐가 비었습니다");
        }
        int value = items[head];
        head = (head + 1) % items.Length;
        count--;
        return value;
    }

    public void Dump()
    {
        Console.Write("[");
        for (int i = 0; i < items.Length; i++)
        {
            Console.Write($" {items[i]}");
        }
        Console.WriteLine($" ] head={head} count={count}");
    }
}

class Program
{
    static void Main()
    {
        IntQueue queue = new IntQueue(4);
        queue.Enqueue(1);
        queue.Enqueue(2);
        queue.Enqueue(3);
        queue.Enqueue(4);
        queue.Dump();

        Console.WriteLine($"꺼냄: {queue.Dequeue()}");
        Console.WriteLine($"꺼냄: {queue.Dequeue()}");
        queue.Dump();

        queue.Enqueue(5);
        queue.Enqueue(6);
        queue.Dump();

        while (queue.Count() > 0)
        {
            Console.Write($"{queue.Dequeue()} ");
        }
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
[ 1 2 3 4 ] head=0 count=4
꺼냄: 1
꺼냄: 2
[ 1 2 3 4 ] head=2 count=2
[ 5 6 3 4 ] head=2 count=4
3 4 5 6 
```

**코드 해석**
- 두 번 꺼낸 뒤에도 배열에는 1, 2가 남아 있지만 `head`가 2로 옮겨 가서 0, 1번 칸은 빈자리로 봅니다.
- `Enqueue(5)`의 뒤 칸은 `(2 + 2) % 4`로 0번, `Enqueue(6)`은 `(2 + 3) % 4`로 1번입니다. 앞의 빈자리를 다시 썼습니다.
- 마지막 `while`은 `Count()`가 0이 될 때까지 꺼냅니다. 칸 번호는 2, 3, 0, 1 순서로 돌았지만 나온 값은 넣은 순서인 3, 4, 5, 6입니다.
- 넣기와 꺼내기 모두 칸 번호 계산 한 번이므로 O(1)입니다. C#의 `Queue<T>`도 안에서 같은 원리를 씁니다.

### 17-5 스택으로 괄호 검사하기

대화 스크립트나 스킬 수식을 문자열로 적다 보면 `(공격력 + [무기 보너스]) * 2`처럼 괄호가 겹칩니다. 여는 괄호와 닫는 괄호의 짝이 맞는지 검사해 봅시다. 규칙은 세 가지입니다. 닫는 괄호는 **가장 최근에 열린** 괄호와 종류가 같아야 하고, 닫을 때 열린 괄호가 없으면 안 되며, 다 읽은 뒤 열린 채 남은 괄호가 없어야 합니다.

"가장 최근에 열린 것부터 닫힌다"는 나중에 넣은 것이 먼저 나오는 스택과 똑같습니다. 여는 괄호를 만나면 `Push`하고, 닫는 괄호를 만나면 `Pop`해서 짝을 맞춰 봅니다. 글자를 담아야 하므로 17-1의 `IntStack` 대신 같은 원리의 `Stack<char>`를 씁니다. 아래를 실행해 네 문자열의 검사 결과를 확인해 보세요.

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
- `([)]`는 `)`를 만났을 때 가장 최근에 열린 것이 `[`라서 종류가 달라 `false`입니다. 개수만 세는 방법으로는 이 경우를 잡을 수 없습니다.
- `(()`는 끝까지 읽은 뒤 `(`가 하나 남아 `open.Count == 0`이 거짓입니다. `())`는 마지막 `)`에서 스택이 비어 있어 `false`입니다.
- `if` 뒤에 문장이 하나뿐이면 중괄호 없이 한 줄로 쓸 수 있습니다. 세 줄이 모두 같은 모양이라 이렇게 줄였습니다.

### 17-6 스택으로 이동 되돌리기

퍼즐 게임에는 방금 한 이동을 취소하는 **되돌리기** 기능이 있습니다. 여러 번 누르면 최근 이동부터 차례로 취소됩니다. 이것도 나중에 한 일이 먼저 취소되므로 스택입니다. 플레이어가 움직이기 **직전 위치**를 `Stack<Cell>`에 `Push`하고, 되돌리기를 누르면 `Pop`한 위치로 돌아가면 됩니다. 벽에 막혀 움직이지 못한 입력은 기록하지 않습니다.

키 입력 대신 명령 문자열 `"ZRRDRDDZZ"`를 차례로 실행합니다. `R`, `D`, `L`, `U`는 오른쪽, 아래, 왼쪽, 위 이동, `Z`는 되돌리기입니다. 맵과 `IsWalkable`은 Chapter 03의 약속 그대로이고, 플레이어는 `@`가 있는 `(1, 1)`에서 출발합니다. 아래를 실행해 명령마다 위치가 어떻게 바뀌는지 확인해 보세요.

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
- `foreach (char command in "ZRRDRDDZZ")`는 명령 문자열을 한 글자씩 꺼냅니다. 키 입력으로 바꾸려면 이 자리에 Chapter 03의 `Console.ReadKey(true).Key` 루프를 넣으면 됩니다.
- `Cell`은 Chapter 15에서 만든 그대로라 `{player}`처럼 문자열에 넣으면 `ToString`이 `(x, y)` 모양으로 찍어 줍니다.
- 움직이기 전에 `history.Push(player);`로 지금 위치를 적어 둡니다. `Cell`은 `struct`라서 넣는 순간의 값이 복사되어 저장됩니다.
- 네 번째 명령 `D`는 `(3, 2)`가 벽이라 막혔고, 기록에도 남지 않았습니다. 그래서 되돌리기 두 번이 `(4, 2)`, `(4, 1)`로 정확히 돌아옵니다.
- 맨 처음 `Z`는 기록이 비어 있어 `Pop`하지 않고 안내만 합니다. 17-2에서 본 빈 스택 검사와 같은 일입니다.

| 자료구조 | 꺼내는 순서 | 배열로 만들 때 핵심 | 게임에서 |
|---|---|---|---|
| 스택 | 나중에 넣은 것 먼저 | 끝에서만 넣고 빼므로 `count` 하나면 됨 | 되돌리기, 괄호 검사, 깊이 우선 탐색 |
| 큐 | 먼저 넣은 것 먼저 | `head`와 `% 칸 수`로 원형 배열 | 행동 예약, 입력 버퍼, BFS |

> **Unity에서는** 에디터의 `Ctrl+Z`가 바로 되돌리기 스택입니다. 게임 쪽에서는 퍼즐 게임의 되돌리기 버튼을 17-6처럼 `Stack`으로 만들고, 격투 게임의 커맨드 입력이나 대화창에 차례로 띄울 메시지는 `Queue`로 처리합니다. 둘 다 Unity용 C#에 그대로 있는 `Stack<T>`, `Queue<T>`를 쓰면 됩니다.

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

### 2. 가득 찬 원형 큐

17-4의 `IntQueue`를 그대로 쓰고, 칸이 3개인 큐로 아래 순서를 실행하세요. `1, 2, 3` 넣기 → 하나 꺼내기 → `4` 넣기 → `5` 넣기 시도 → 남은 값 모두 꺼내기. `5`를 넣을 때 난 예외는 `try-catch`로 메시지만 출력하고, 마지막 꺼내기는 `while (queue.Count() > 0)`을 씁니다.

```text
꺼냄: 1
큐가 가득 찼습니다
2 3 4
```

<details><summary>정답</summary>

```csharp
using System;

class IntQueue
{
    int[] items;
    int head;
    int count;

    public IntQueue(int capacity)
    {
        items = new int[capacity];
        head = 0;
        count = 0;
    }

    public int Count()
    {
        return count;
    }

    public void Enqueue(int value)
    {
        if (count == items.Length)
        {
            throw new Exception("큐가 가득 찼습니다");
        }
        int tail = (head + count) % items.Length;
        items[tail] = value;
        count++;
    }

    public int Dequeue()
    {
        if (count == 0)
        {
            throw new Exception("큐가 비었습니다");
        }
        int value = items[head];
        head = (head + 1) % items.Length;
        count--;
        return value;
    }
}

class Program
{
    static void Main()
    {
        IntQueue queue = new IntQueue(3);
        queue.Enqueue(1);
        queue.Enqueue(2);
        queue.Enqueue(3);
        Console.WriteLine($"꺼냄: {queue.Dequeue()}");
        queue.Enqueue(4);

        try
        {
            queue.Enqueue(5);
        }
        catch (Exception ex)
        {
            Console.WriteLine(ex.Message);
        }

        while (queue.Count() > 0)
        {
            Console.Write($"{queue.Dequeue()} ");
        }
        Console.WriteLine();
    }
}
```

칸이 3개이므로 `1`을 꺼낸 뒤 `4`는 `(1 + 2) % 3`인 0번 칸에 들어가고, `5`에서는 `count`가 3이라 가득 찹니다.

</details>

### 3. 다시 하기

17-6에 **다시 하기**를 추가하세요. `Y` 명령은 방금 되돌린 이동을 다시 합니다. 되돌릴 때 현재 위치를 `redo` 스택에 넣고, `Y`를 하면 `redo`에서 꺼낸 위치로 가면서 현재 위치를 `history`에 넣습니다. 새로 이동하면 `redo`를 비웁니다. `Stack<Cell> redo`를 하나 더 두고, 새 이동 때 스택을 모두 비우는 `redo.Clear();`를 부릅니다. 명령은 `"RRZZYY"`입니다.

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

---

[<< 이전 문서](./16-bfs-shortest-path.md) / [다음 문서 >>](./18-linked-list.md)

[상위 문서로 돌아가기](./README.md)
