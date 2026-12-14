# Chapter 12 동적 배열

## 학습 목표
- 고정 배열이 꽉 찼을 때 더 큰 배열로 옮겨 담아 칸을 늘리는 과정을 코드로 쓸 수 있다.
- 늘어나는 배열 `IntList`를 직접 만들고, 칸을 한 칸씩이 아니라 두 배씩 늘리는 이유를 복사 횟수로 설명할 수 있다.
- 맨 뒤와 중간에 넣고 뺄 때 드는 비용이 왜 다른지 설명하고, `List<T>`에서 지우면서 돌 때 뒤에서부터 돌 수 있다.

## 본문

### 12-1 고정 배열이 꽉 찼을 때

배열은 만들 때 칸 수가 정해지고, 그 뒤로는 칸 수를 바꿀 수 없습니다. C# Chapter 07에서 본 성질입니다. 그런데 게임에서 다루는 것은 대개 개수가 계속 바뀝니다. 가방 속 아이템, 화면에 나온 몬스터, 날아가는 총알이 모두 그렇습니다.

가방을 아이템 번호를 담는 `int` 배열 `4`칸으로 만들어 봅시다. 배열은 `4`칸이지만 처음에는 아이템이 하나도 없으므로, **지금 몇 개가 들어 있는지**를 `count` 변수에 따로 적어 둡니다. 새 아이템은 `bag[count]`에 넣고 `count`를 `1` 올립니다.

```text
아이템 3개가 든 4칸 가방

칸 번호   [0]   [1]   [2]   [3]
bag       101   205   310    0
                              ↑
                         count = 3, 다음에 넣을 칸
```

아래를 실행해 아이템 다섯 개를 차례로 주워 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] bag = new int[4];
        int count = 0;

        int[] drops = { 101, 205, 310, 102, 407 };
        foreach (int id in drops)
        {
            Console.WriteLine($"아이템 {id} 줍기 전: {count}개 / {bag.Length}칸");
            bag[count] = id;
            count++;
        }
    }
}
```

**예상 출력**

```text
아이템 101 줍기 전: 0개 / 4칸
아이템 205 줍기 전: 1개 / 4칸
아이템 310 줍기 전: 2개 / 4칸
아이템 102 줍기 전: 3개 / 4칸
아이템 407 줍기 전: 4개 / 4칸
Unhandled exception. System.IndexOutOfRangeException: Index was outside the bounds of the array.
   at Program.Main() in ...\Program.cs:line 14
```

**코드 해석**
- `count`는 두 가지 일을 합니다. 들어 있는 개수이면서, 다음에 넣을 칸 번호입니다. `0`개일 때 `bag[0]`에 넣고, `3`개일 때 `bag[3]`에 넣습니다.
- 다섯 번째 아이템을 주울 때 `count`가 `4`이고 칸 수도 `4`입니다. `bag[4]`는 없는 칸이라 C# Chapter 07에서 본 `IndexOutOfRangeException`이 나며 멈춥니다.
- `count == bag.Length`이면 가방이 **꽉 찬** 것입니다. 넣기 전에 이 조건을 검사하면 예외는 막을 수 있지만, 다섯 번째 아이템을 담을 자리는 여전히 없습니다.

처음부터 `1000`칸으로 넉넉하게 만들면 될 것 같지만, 그러면 아이템이 세 개뿐일 때도 `1000`칸을 차지하고, `1001`번째 아이템에서 같은 문제가 다시 생깁니다. 필요한 것은 **꽉 찼을 때 칸을 늘리는 방법**입니다.

### 12-2 더 큰 배열로 옮겨 담기

배열의 칸 수는 바꿀 수 없지만, **더 큰 배열을 새로 만들 수는** 있습니다. 작은 상자가 꽉 차면 큰 상자를 가져와 물건을 옮겨 담고, 작은 상자는 버리는 것과 같습니다. 순서는 세 단계입니다.

1. 지금보다 칸이 많은 새 배열을 만든다.
2. 옛 배열에 든 값을 같은 칸 번호로 하나씩 복사한다.
3. 배열 변수가 새 배열을 가리키게 한다.

```text
1) 새 배열 만들기
bag     → [101][205][310][102]
bigger  → [  0][  0][  0][  0][  0][  0][  0][  0]

2) 하나씩 복사하기
bag     → [101][205][310][102]
            ↓    ↓    ↓    ↓
bigger  → [101][205][310][102][  0][  0][  0][  0]

3) bag = bigger;
bag     → [101][205][310][102][  0][  0][  0][  0]
          옛 4칸 배열은 가리키는 변수가 없어 버려진다
```

3단계가 되는 이유는 C# Chapter 07의 07-12에서 본 대로 배열 변수가 배열 자체가 아니라 **배열이 있는 곳**을 담기 때문입니다. `bag = bigger;`는 값을 복사하지 않고, `bag`이 가리키는 곳만 새 배열로 바꿉니다.

아래를 실행해 꽉 찬 `4`칸 가방을 `8`칸으로 옮겨 담고 다섯 번째 아이템을 넣어 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] bag = { 101, 205, 310, 102 };
        int count = 4;
        Console.WriteLine($"옮기기 전: {count}개 / {bag.Length}칸");

        int[] bigger = new int[8];
        for (int i = 0; i < count; i++)
        {
            bigger[i] = bag[i];
        }
        bag = bigger;
        Console.WriteLine($"옮긴 뒤: {count}개 / {bag.Length}칸");

        bag[count] = 407;
        count++;
        Console.WriteLine($"넣은 뒤: {count}개 / {bag.Length}칸");

        for (int i = 0; i < count; i++)
        {
            Console.Write(bag[i] + " ");
        }
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
옮기기 전: 4개 / 4칸
옮긴 뒤: 4개 / 8칸
넣은 뒤: 5개 / 8칸
101 205 310 102 407 
```

**코드 해석**
- 옮겨 담아도 `count`는 `4` 그대로입니다. 들어 있는 개수는 변하지 않았고 칸 수만 `4`에서 `8`로 늘었습니다.
- 복사하는 반복은 `count`번 돕니다. 든 것이 많을수록 옮기는 데 오래 걸립니다. Chapter 02의 표기로 **O(n)**입니다.
- 마지막 출력 반복의 조건은 `i < bag.Length`가 아니라 `i < count`입니다. `bag[5]`부터 `bag[7]`까지는 칸은 있지만 아직 아무것도 넣지 않은 자리입니다. 그 칸의 `0`은 아이템이 아닙니다.

이렇게 **필요할 때 더 큰 배열로 옮겨 담아 칸이 늘어나는 배열**을 **동적 배열**이라고 합니다. 처음에 정한 칸 수가 끝까지 가는 보통 배열은 이와 견주어 고정 배열이라고 부릅니다.

### 12-3 늘어나는 배열 IntList 만들기

12-2의 방법을 쓸 때마다 배열, `count`, 옮겨 담는 반복을 직접 챙기면 실수하기 쉽습니다. `count`를 올리는 것을 잊거나, 아직 넣지 않은 칸을 읽을 수 있습니다. 배열과 `count`를 한 클래스 안에 넣고, 밖에서는 "넣어라", "몇 번째를 달라"만 말하게 만들면 그런 실수가 사라집니다. C# Chapter 09의 캡슐화입니다.

`int`를 담는 동적 배열 클래스를 만들고 이름을 **`IntList`**라고 붙입니다. 안에 든 것과 밖에 보여 줄 것은 아래와 같습니다.

| 멤버 | 하는 일 |
|---|---|
| `private int[] items` | 값을 실제로 담는 배열 |
| `private int count` | 들어 있는 개수 |
| `Count` | 들어 있는 개수를 읽는 프로퍼티 |
| `Capacity` | 지금 배열의 칸 수를 읽는 프로퍼티 |
| `Add(값)` | 맨 뒤에 넣는다. 꽉 찼으면 먼저 늘린다 |
| `Get(인덱스)` | 그 자리의 값을 돌려준다 |
| `Set(인덱스, 값)` | 그 자리의 값을 바꾼다 |

**개수**(`Count`)와 **용량**(`Capacity`)은 다른 숫자입니다. 용량은 옮겨 담지 않고 담을 수 있는 최대 개수이고, 개수는 그 가운데 실제로 쓴 칸 수입니다. 12-1의 가방에서 `count`와 `bag.Length`가 달랐던 것과 같습니다.

`Count`와 `Capacity`는 C# Chapter 10의 10-9에서 본 `get`만 있는 프로퍼티로 만듭니다. `Get`과 `Set`은 받은 인덱스가 `0` 이상 `count` 미만인지 먼저 검사하고, 아니면 C# Chapter 16의 16-9에서 본 `throw`로 예외를 던집니다.

아래를 실행해 값을 아홉 개 넣는 동안 개수와 용량이 어떻게 변하는지 확인해 보세요.

```csharp
using System;

class IntList
{
    private int[] items = new int[4];
    private int count = 0;

    public int Count
    {
        get { return count; }
    }

    public int Capacity
    {
        get { return items.Length; }
    }

    public void Add(int value)
    {
        if (count == items.Length)
        {
            Grow();
        }
        items[count] = value;
        count++;
    }

    public int Get(int index)
    {
        CheckIndex(index);
        return items[index];
    }

    public void Set(int index, int value)
    {
        CheckIndex(index);
        items[index] = value;
    }

    private void Grow()
    {
        int[] bigger = new int[items.Length * 2];
        for (int i = 0; i < count; i++)
        {
            bigger[i] = items[i];
        }
        items = bigger;
    }

    private void CheckIndex(int index)
    {
        if (index < 0 || index >= count)
        {
            throw new IndexOutOfRangeException($"인덱스 {index}: 0 이상 {count} 미만이어야 합니다.");
        }
    }
}

class Program
{
    static void Main()
    {
        IntList scores = new IntList();
        Console.WriteLine($"처음: 개수 {scores.Count}, 용량 {scores.Capacity}");

        for (int i = 1; i <= 9; i++)
        {
            scores.Add(i * 10);
            Console.WriteLine($"{i * 10} 넣음: 개수 {scores.Count}, 용량 {scores.Capacity}");
        }

        scores.Set(0, 99);
        Console.WriteLine($"0번 {scores.Get(0)}, 8번 {scores.Get(8)}");

        try
        {
            Console.WriteLine(scores.Get(12));
        }
        catch (IndexOutOfRangeException ex)
        {
            Console.WriteLine(ex.Message);
        }
    }
}
```

**예상 출력**

```text
처음: 개수 0, 용량 4
10 넣음: 개수 1, 용량 4
20 넣음: 개수 2, 용량 4
30 넣음: 개수 3, 용량 4
40 넣음: 개수 4, 용량 4
50 넣음: 개수 5, 용량 8
60 넣음: 개수 6, 용량 8
70 넣음: 개수 7, 용량 8
80 넣음: 개수 8, 용량 8
90 넣음: 개수 9, 용량 16
0번 99, 8번 90
인덱스 12: 0 이상 9 미만이어야 합니다.
```

**코드 해석**
- `Add`는 12-1의 `bag[count] = id; count++;`와 같습니다. 다른 점은 그 앞에서 `count == items.Length`인지 보고, 꽉 찼으면 `Grow`를 먼저 부르는 것입니다.
- `Grow`는 12-2의 세 단계 그대로입니다. 새 배열의 칸 수를 지금의 **두 배**로 잡았습니다. 왜 두 배인지는 12-4에서 따집니다.
- 용량은 다섯 번째와 아홉 번째 값을 넣을 때만 바뀌었습니다. 나머지 일곱 번은 빈칸에 넣기만 했습니다.
- `Grow`와 `CheckIndex`는 `private`입니다. `IntList`를 쓰는 쪽은 언제 옮겨 담는지 알 필요가 없고, 직접 부를 수도 없습니다.
- 마지막의 `Get(12)`를 보세요. 용량이 `16`이라 `items[12]`라는 칸은 실제로 있습니다. `CheckIndex`가 없었다면 예외 없이 `0`이 나왔을 것입니다. 넣은 적 없는 값을 조용히 돌려주는 것은 멈추는 것보다 찾기 어려운 버그라서, 개수를 기준으로 검사해 예외를 던집니다. `try`와 `catch`는 C# Chapter 16의 것입니다.

### 12-4 두 배씩 늘리는 이유

`Grow`에서 새 배열을 몇 칸으로 만들지는 정하기 나름입니다. 꼭 필요한 만큼인 **한 칸만** 늘리면 빈칸이 생기지 않아 알뜰해 보입니다. 그런데 이렇게 하면 한 번 꽉 찬 뒤로는 `Add`를 부를 때마다 또 꽉 차 있습니다. 넣을 때마다 전부를 옮겨 담아야 합니다.

```text
한 칸씩 늘릴 때: 넣을 때마다 전부 복사
4칸 꽉 참 → 5칸으로, 4개 복사
5칸 꽉 참 → 6칸으로, 5개 복사
6칸 꽉 참 → 7칸으로, 6개 복사
...

두 배씩 늘릴 때: 복사는 가끔만
4칸 꽉 참 → 8칸으로, 4개 복사      그 뒤 4번은 복사 없음
8칸 꽉 참 → 16칸으로, 8개 복사     그 뒤 8번은 복사 없음
16칸 꽉 참 → 32칸으로, 16개 복사   그 뒤 16번은 복사 없음
...
```

두 배로 늘리면 한 번 옮길 때 드는 일은 점점 커지지만, 그만큼 다음에 옮길 때까지의 간격도 같이 벌어집니다. 실제로 얼마나 차이 나는지 **값을 옮겨 적은 횟수**를 세어 비교해 봅시다. 진짜 배열을 만들 필요 없이 개수와 용량만 숫자로 흉내 내면 됩니다. 한 칸씩 늘릴 때의 복사 횟수는 `int` 범위를 넘으므로 C# Chapter 02의 `long`에 담습니다.

```csharp
using System;

class Program
{
    static long CopiesWhenAdding(int n, int step)
    {
        int capacity = 4;
        int count = 0;
        long copies = 0;

        for (int i = 0; i < n; i++)
        {
            if (count == capacity)
            {
                copies += count;
                capacity += step;
            }
            count++;
        }
        return copies;
    }

    static long CopiesWhenDoubling(int n)
    {
        int capacity = 4;
        int count = 0;
        long copies = 0;

        for (int i = 0; i < n; i++)
        {
            if (count == capacity)
            {
                copies += count;
                capacity *= 2;
            }
            count++;
        }
        return copies;
    }

    static void Main()
    {
        int[] sizes = { 1000, 10000, 100000 };

        foreach (int n in sizes)
        {
            Console.WriteLine($"{n}개 넣기");
            Console.WriteLine($"  1칸씩 늘림: 복사 {CopiesWhenAdding(n, 1)}번");
            Console.WriteLine($"  100칸씩 늘림: 복사 {CopiesWhenAdding(n, 100)}번");
            Console.WriteLine($"  두 배씩 늘림: 복사 {CopiesWhenDoubling(n)}번");
        }
    }
}
```

**예상 출력**

```text
1000개 넣기
  1칸씩 늘림: 복사 499494번
  100칸씩 늘림: 복사 4540번
  두 배씩 늘림: 복사 1020번
10000개 넣기
  1칸씩 늘림: 복사 49994994번
  100칸씩 늘림: 복사 495400번
  두 배씩 늘림: 복사 16380번
100000개 넣기
  1칸씩 늘림: 복사 4999949994번
  100칸씩 늘림: 복사 49954000번
  두 배씩 늘림: 복사 131068번
```

**코드 해석**
- 두 메서드는 `capacity`를 늘리는 한 줄만 다릅니다. 꽉 찼을 때 `copies += count;`로 그때 들어 있던 개수만큼 복사했다고 적습니다.
- 한 칸씩 늘리면 `n`이 `10`배가 될 때 복사가 약 `100`배가 됩니다. `4 + 5 + 6 + ... + (n - 1)`을 더한 값이라 `n`의 제곱에 비례합니다. Chapter 02의 **O(n²)**입니다.
- `100`칸씩 늘려도 복사 횟수가 `100`분의 `1`쯤으로 줄 뿐, `n`이 `10`배일 때 `100`배로 느는 모양은 같습니다. 정해진 칸 수만큼 더하는 방식은 얼마를 더하든 O(n²)입니다.
- 두 배씩 늘리면 `n`이 `10`배일 때 복사도 `10`배 안팎입니다. `4 + 8 + 16 + ...`은 마지막에 더한 수의 두 배를 넘지 못하고, 마지막에 더한 수는 `n`보다 작습니다. 그래서 복사는 다 합쳐도 `2 × n`번보다 적습니다. **O(n)**입니다.

`n`개를 넣는 데 복사가 `2 × n`번보다 적다는 것은, 나누어 보면 `Add` 한 번에 복사가 **평균 두 번도 안 된다**는 뜻입니다. `Add` 하나만 떼어 보면 옮겨 담는 순간에는 O(n)이 걸리지만, 그런 순간이 드물어서 여러 번을 평균 내면 O(1)입니다. 동적 배열의 맨 뒤에 넣기가 빠르다고 말하는 근거가 이것입니다.

대신 치르는 값이 있습니다. 두 배로 늘린 직후에는 칸의 절반이 비어 있습니다. 동적 배열은 **메모리를 조금 더 쓰고 시간을 크게 아끼는** 선택입니다.

| 늘리는 방법 | `n`개를 넣는 동안 복사 | 빈칸 |
|---|---|---|
| 정해진 칸 수만큼 더하기 | O(n²) | 거의 없음 |
| 두 배로 곱하기 | O(n) | 많을 때 절반 |

### 12-5 중간에 넣고 빼는 비용

맨 뒤가 아니라 **중간**에 값을 넣으려면 자리를 만들어야 합니다. 배열의 칸은 순서대로 붙어 있어서 사이에 칸을 끼울 수 없습니다. 넣을 자리부터 뒤에 있는 값을 모두 한 칸씩 뒤로 밀어야 합니다.

```text
InsertAt(1, 15): 1번 자리에 15 넣기

밀기 전   [10][20][30][40][  ]
밀기          └→  └→  └→         뒤에서부터 한 칸씩: 40, 30, 20 순서
민 뒤     [10][20][20][30][40]
넣기      [10][15][20][30][40]
```

미는 순서가 중요합니다. 앞의 `20`부터 옮기면 `30`이 있던 칸을 덮어써서 `30`을 잃어버립니다. **맨 뒤 값부터** 옮겨야 덮어쓰이는 칸이 이미 옮긴 칸입니다.

중간에서 **빼는** 것은 반대입니다. 뺀 자리를 비워 두면 `0`번부터 `count - 1`번까지 빈틈없이 차 있다는 약속이 깨지므로, 뒤에 있는 값을 모두 한 칸씩 앞으로 당깁니다. 이번에는 **앞쪽 값부터** 옮깁니다.

```text
RemoveAt(0): 0번 자리 값 빼기

당기기 전  [10][15][20][30][40]
당기기       ←┘  ←┘  ←┘  ←┘      앞에서부터 한 칸씩: 15, 20, 30, 40 순서
당긴 뒤    [15][20][30][40][40]   count를 1 줄이면 마지막 40은 없는 칸이 된다
```

`IntList`에 `InsertAt`과 `RemoveAt`을 더하면 아래와 같습니다. 이것이 `IntList`의 완성된 모습입니다. 실행해 넣고 뺀 뒤의 순서를 확인해 보세요.

```csharp
using System;

class IntList
{
    private int[] items = new int[4];
    private int count = 0;

    public int Count
    {
        get { return count; }
    }

    public int Capacity
    {
        get { return items.Length; }
    }

    public void Add(int value)
    {
        if (count == items.Length)
        {
            Grow();
        }
        items[count] = value;
        count++;
    }

    public int Get(int index)
    {
        CheckIndex(index);
        return items[index];
    }

    public void Set(int index, int value)
    {
        CheckIndex(index);
        items[index] = value;
    }

    public void InsertAt(int index, int value)
    {
        if (index < 0 || index > count)
        {
            throw new IndexOutOfRangeException($"인덱스 {index}: 0 이상 {count} 이하여야 합니다.");
        }
        if (count == items.Length)
        {
            Grow();
        }
        for (int i = count; i > index; i--)
        {
            items[i] = items[i - 1];
        }
        items[index] = value;
        count++;
    }

    public void RemoveAt(int index)
    {
        CheckIndex(index);
        for (int i = index; i < count - 1; i++)
        {
            items[i] = items[i + 1];
        }
        count--;
    }

    private void Grow()
    {
        int[] bigger = new int[items.Length * 2];
        for (int i = 0; i < count; i++)
        {
            bigger[i] = items[i];
        }
        items = bigger;
    }

    private void CheckIndex(int index)
    {
        if (index < 0 || index >= count)
        {
            throw new IndexOutOfRangeException($"인덱스 {index}: 0 이상 {count} 미만이어야 합니다.");
        }
    }
}

class Program
{
    static void Print(string label, IntList list)
    {
        Console.Write($"{label}: ");
        for (int i = 0; i < list.Count; i++)
        {
            Console.Write(list.Get(i) + " ");
        }
        Console.WriteLine($"(개수 {list.Count}, 용량 {list.Capacity})");
    }

    static void Main()
    {
        IntList list = new IntList();
        list.Add(10);
        list.Add(20);
        list.Add(30);
        list.Add(40);
        Print("처음", list);

        list.InsertAt(1, 15);
        Print("1번에 15 넣음", list);

        list.RemoveAt(0);
        Print("0번 뺌", list);

        list.RemoveAt(list.Count - 1);
        Print("맨 뒤 뺌", list);

        list.InsertAt(list.Count, 50);
        Print("맨 뒤에 50 넣음", list);
    }
}
```

**예상 출력**

```text
처음: 10 20 30 40 (개수 4, 용량 4)
1번에 15 넣음: 10 15 20 30 40 (개수 5, 용량 8)
0번 뺌: 15 20 30 40 (개수 4, 용량 8)
맨 뒤 뺌: 15 20 30 (개수 3, 용량 8)
맨 뒤에 50 넣음: 15 20 30 50 (개수 4, 용량 8)
```

**코드 해석**
- `InsertAt`의 반복은 `i`가 `count`에서 시작해 `index + 1`까지 내려옵니다. `items[i] = items[i - 1];`이 뒤에서부터 한 칸씩 밉니다. 옮기는 횟수는 `count - index`번입니다.
- `InsertAt`은 `index == count`도 받습니다. 맨 뒤 바로 다음 자리에 넣는 것이고, 이때 반복은 한 번도 돌지 않아 `Add`와 같은 일을 합니다. 그래서 검사 조건이 `CheckIndex`와 다르게 `index > count`입니다.
- 꽉 찬 `4`칸에 `InsertAt`을 불렀으므로 먼저 `Grow`가 불려 용량이 `8`이 되었습니다.
- `RemoveAt`의 반복은 `index`에서 시작해 `items[i] = items[i + 1];`로 앞에서부터 당깁니다. 옮기는 횟수는 `count - index - 1`번입니다. 맨 뒤를 뺄 때는 `0`번이라 `count--` 한 줄만 실행됩니다.
- 값을 빼도 용량은 줄지 않습니다. 줄이려면 또 옮겨 담아야 하고, 곧 다시 넣을 수도 있기 때문입니다.

옮기는 횟수를 자리에 따라 정리하면 이렇습니다. `n`은 들어 있는 개수입니다.

| 하는 일 | 옮기는 값의 수 | 시간 복잡도 |
|---|---|---|
| 맨 뒤에 넣기 `Add` | `0`, 가끔 옮겨 담기 | 평균 O(1) |
| 맨 뒤에서 빼기 | `0` | O(1) |
| 맨 앞에 넣기 | `n` | O(n) |
| 맨 앞에서 빼기 | `n - 1` | O(n) |
| 인덱스로 읽고 쓰기 `Get`, `Set` | `0` | O(1) |

맨 앞에 넣기를 되풀이하면 차이가 크게 벌어집니다. 아래 `Program`을 위의 `IntList` 클래스와 함께 실행해, `10`만 개를 맨 뒤에 넣을 때와 맨 앞에 넣을 때 걸리는 시간을 Chapter 02의 `Stopwatch`로 재 보세요. 맨 앞에 넣는 쪽은 몇 초가 걸리고, 숫자는 컴퓨터와 실행마다 다르게 나옵니다.

```csharp
using System;
using System.Diagnostics;

class Program
{
    static void Main()
    {
        int n = 100000;

        IntList back = new IntList();
        Stopwatch watch = Stopwatch.StartNew();
        for (int i = 0; i < n; i++)
        {
            back.Add(i);
        }
        watch.Stop();
        Console.WriteLine($"맨 뒤에 {n}개: {watch.Elapsed.TotalMilliseconds:F1}ms");

        IntList front = new IntList();
        watch = Stopwatch.StartNew();
        for (int i = 0; i < n; i++)
        {
            front.InsertAt(0, i);
        }
        watch.Stop();
        Console.WriteLine($"맨 앞에 {n}개: {watch.Elapsed.TotalMilliseconds:F1}ms");
    }
}
```

**예상 출력**

```text
맨 뒤에 100000개: 0.7ms
맨 앞에 100000개: 7933.8ms
```

**코드 해석**
- 맨 뒤에 넣을 때는 12-4에서 센 대로 복사가 다 합쳐 약 `13`만 번입니다.
- 맨 앞에 넣을 때는 넣을 때마다 그때 든 값을 전부 밉니다. `0 + 1 + 2 + ... + 99999`로 약 `50`억 번을 옮깁니다. 같은 `10`만 개인데 수천 배 넘게 오래 걸립니다.

동적 배열은 **맨 뒤에서 넣고 빼는 일**과 **인덱스로 바로 읽는 일**에 강하고, 앞이나 중간에서 넣고 빼는 일에 약합니다. 앞에서 자주 빼야 하는 일은 Chapter 14의 큐가, 중간에 자주 끼워 넣는 일은 Chapter 15의 연결 리스트가 맡습니다.

### 12-6 직접 만든 IntList와 List&lt;T&gt;

C# Chapter 18의 18-11에서 "넣을 때마다 저절로 늘어나는 배열"이라고 배운 **`List<T>`**가 바로 동적 배열입니다. 안에 배열과 개수를 두고, 꽉 차면 두 배 크기의 배열로 옮겨 담습니다. `IntList`와 속이 같습니다. `List<T>`에도 `Capacity` 프로퍼티가 있어서 눈으로 확인할 수 있습니다.

`IntList`의 멤버와 `List<int>`의 멤버는 아래처럼 짝이 맞습니다.

| 하는 일 | `IntList` | `List<int>` |
|---|---|---|
| 맨 뒤에 넣기 | `list.Add(5)` | `list.Add(5)` |
| 읽기 | `list.Get(2)` | `list[2]` |
| 바꾸기 | `list.Set(2, 7)` | `list[2] = 7` |
| 중간에 넣기 | `list.InsertAt(1, 5)` | `list.Insert(1, 5)` |
| 중간에서 빼기 | `list.RemoveAt(1)` | `list.RemoveAt(1)` |
| 개수 | `list.Count` | `list.Count` |
| 용량 | `list.Capacity` | `list.Capacity` |

아래 `Program`을 12-5의 `IntList` 클래스와 함께 실행해, 두 목록에 똑같은 일을 시키고 결과를 비교해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        IntList mine = new IntList();
        List<int> list = new List<int>();
        Console.WriteLine($"처음 용량: IntList {mine.Capacity}, List {list.Capacity}");

        for (int i = 1; i <= 9; i++)
        {
            mine.Add(i * 10);
            list.Add(i * 10);
            Console.WriteLine($"{i}개: IntList 용량 {mine.Capacity}, List 용량 {list.Capacity}");
        }

        mine.InsertAt(0, 5);
        list.Insert(0, 5);

        mine.RemoveAt(3);
        list.RemoveAt(3);

        mine.Set(1, 11);
        list[1] = 11;

        Console.Write("IntList: ");
        for (int i = 0; i < mine.Count; i++)
        {
            Console.Write(mine.Get(i) + " ");
        }
        Console.WriteLine();

        Console.Write("List:    ");
        for (int i = 0; i < list.Count; i++)
        {
            Console.Write(list[i] + " ");
        }
        Console.WriteLine();

        List<int> big = new List<int>(1000);
        Console.WriteLine($"용량을 정해 만든 List: 개수 {big.Count}, 용량 {big.Capacity}");
    }
}
```

**예상 출력**

```text
처음 용량: IntList 4, List 0
1개: IntList 용량 4, List 용량 4
2개: IntList 용량 4, List 용량 4
3개: IntList 용량 4, List 용량 4
4개: IntList 용량 4, List 용량 4
5개: IntList 용량 8, List 용량 8
6개: IntList 용량 8, List 용량 8
7개: IntList 용량 8, List 용량 8
8개: IntList 용량 8, List 용량 8
9개: IntList 용량 16, List 용량 16
IntList: 5 11 20 40 50 60 70 80 90 
List:    5 11 20 40 50 60 70 80 90 
용량을 정해 만든 List: 개수 0, 용량 1000
```

**코드 해석**
- `List<int>`는 비어 있을 때 용량이 `0`이고, 첫 값을 넣을 때 `4`칸을 만듭니다. 그 뒤로는 `IntList`와 똑같이 `4`, `8`, `16`으로 두 배씩 늘어납니다.
- `Insert(0, 5)`와 `RemoveAt(3)`의 결과도 같습니다. `List<T>`도 뒤의 값을 밀고 당기므로, 12-5의 비용 표가 `List<T>`에 그대로 맞습니다.
- `new List<int>(1000)`처럼 괄호 안에 숫자를 넣으면 처음부터 그 용량으로 만듭니다. 개수는 여전히 `0`입니다. 몬스터가 `1000`마리쯤 나온다는 것을 미리 안다면 이렇게 만들어 옮겨 담기를 한 번도 하지 않게 할 수 있습니다.

`IntList`와 `List<T>`가 다른 점은 두 가지입니다.

- `IntList`는 `int`만 담습니다. `List<T>`는 C# Chapter 18에서 본 제네릭 클래스라 `List<string>`, `List<Monster>`처럼 어떤 타입이든 담습니다.
- `List<T>`는 `list[2]`처럼 대괄호로 읽고 씁니다. 하는 일은 `Get(2)`, `Set(2, 값)`과 같아서, 범위를 벗어나면 `IntList`처럼 예외를 던집니다. 예외 종류는 C# Chapter 18에서 본 `ArgumentOutOfRangeException`입니다.

실제 코드에서는 `List<T>`를 씁니다. `IntList`를 만들어 본 까닭은 `List<T>`의 `Add`가 왜 빠르고 `Insert(0, 값)`이 왜 느린지를 속을 보고 판단하기 위해서입니다.

### 12-7 struct를 담은 List 고치기

`list[i]`가 `Get(i)`와 같은 일을 한다는 것을 알면 설명되는 오류가 하나 있습니다. `Get`은 칸에 든 값을 **복사해서** 돌려줍니다. `int`라면 문제가 없지만, C# Chapter 15의 `struct`를 담았을 때는 돌려받은 것이 목록 안의 원본이 아니라 복사본입니다.

맵 문자열에서 몬스터 `M`이 있는 자리를 모두 찾아 목록에 모아 봅시다. 몬스터가 몇 마리인지는 맵을 다 훑어야 알 수 있으므로 고정 배열로는 칸 수를 정할 수 없고, 찾을 때마다 `Add`하는 동적 배열이 맞습니다. 자리는 정수 `X`, `Y`를 묶은 `struct Spot`으로 나타냅니다. 모은 뒤에는 모든 몬스터를 오른쪽으로 한 칸씩 옮깁니다.

```csharp
using System;
using System.Collections.Generic;

struct Spot
{
    public int X;
    public int Y;

    public Spot(int x, int y)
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
        string[] lines =
        {
            "#########",
            "#  M    #",
            "# M   M #",
            "#########"
        };

        List<Spot> monsters = new List<Spot>();
        for (int y = 0; y < lines.Length; y++)
        {
            for (int x = 0; x < lines[y].Length; x++)
            {
                if (lines[y][x] == 'M')
                {
                    monsters.Add(new Spot(x, y));
                }
            }
        }

        Console.WriteLine($"몬스터 {monsters.Count}마리");
        foreach (Spot s in monsters)
        {
            Console.WriteLine(s);
        }

        for (int i = 0; i < monsters.Count; i++)
        {
            Spot s = monsters[i];
            s.X += 1;
            monsters[i] = s;
        }

        Console.WriteLine("오른쪽으로 한 칸씩 옮긴 뒤");
        foreach (Spot s in monsters)
        {
            Console.WriteLine(s);
        }
    }
}
```

**예상 출력**

```text
몬스터 3마리
(3, 1)
(2, 2)
(6, 2)
오른쪽으로 한 칸씩 옮긴 뒤
(4, 1)
(3, 2)
(7, 2)
```

**코드 해석**
- `lines[y][x]`는 C# Chapter 07의 07-13에서 본 대로 `y`번 줄 문자열의 `x`번 문자입니다. 위 줄부터 훑으므로 `1`번 줄의 `(3, 1)`이 먼저 들어갑니다.
- `Spot s = monsters[i];`로 꺼내고, `s.X += 1;`로 고치고, `monsters[i] = s;`로 다시 넣습니다. C# Chapter 15의 15-7에서 본 "꺼내서 고치고 다시 넣기"입니다. 마지막 줄을 빼면 목록 안의 자리는 바뀌지 않습니다.
- 읽기만 할 때는 `foreach`가 편합니다. 고칠 때는 다시 넣을 인덱스가 필요하므로 인덱스 `for`를 씁니다.

세 줄을 `monsters[i].X += 1;` 한 줄로 줄이면 빌드되지 않고 아래 오류가 납니다.

```text
error CS1612: 'List<Spot>.this[int]'은(는) 변수가 아니므로 해당 반환 값을 수정할 수 없습니다.
```

`monsters[i]`가 돌려준 것은 복사본이라, 그 `X`를 고쳐 봐야 바로 버려집니다. 컴파일러가 그 실수를 막아 주는 것입니다. `class`로 만든 객체를 담은 목록에서는 `monsters[i].Hp -= 10;`이 그대로 됩니다. 꺼낸 것이 복사본이 아니라 같은 객체를 가리키는 참조이기 때문입니다.

### 12-8 지우면서 돌 때는 뒤에서부터

목록에서 조건에 맞는 것만 골라 빼야 할 때가 있습니다. 쓰러진 몬스터, 화면 밖으로 나간 총알을 목록에서 지우는 일입니다. 12-5에서 만든 대로 `RemoveAt`은 뺀 자리 뒤의 값을 모두 **한 칸씩 앞으로 당깁니다**. 이 당김 때문에, 앞에서부터 돌며 지우면 지운 자리로 당겨져 온 값을 검사하지 않고 건너뜁니다.

몬스터 체력 목록 `50, 0, 0, 30, 0`에서 체력이 `0` 이하인 것을 모두 빼 봅시다. 아래를 실행해 두 방법의 결과를 비교해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static List<int> MakeList(int[] values)
    {
        List<int> list = new List<int>();
        foreach (int v in values)
        {
            list.Add(v);
        }
        return list;
    }

    static void Print(string label, List<int> list)
    {
        Console.Write($"{label}: ");
        for (int i = 0; i < list.Count; i++)
        {
            Console.Write(list[i] + " ");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        int[] hps = { 50, 0, 0, 30, 0 };

        List<int> wrong = MakeList(hps);
        for (int i = 0; i < wrong.Count; i++)
        {
            if (wrong[i] <= 0)
            {
                wrong.RemoveAt(i);
            }
        }
        Print("앞에서부터", wrong);

        List<int> right = MakeList(hps);
        for (int i = right.Count - 1; i >= 0; i--)
        {
            if (right[i] <= 0)
            {
                right.RemoveAt(i);
            }
        }
        Print("뒤에서부터", right);
    }
}
```

**예상 출력**

```text
앞에서부터: 50 0 30 
뒤에서부터: 50 30 
```

**코드 해석**
- `MakeList`는 배열의 값을 차례로 `Add`해 `List<int>`를 만듭니다. 같은 값으로 목록을 두 번 만들려고 메서드로 뺐습니다.
- 앞에서부터 돌 때 체력 `0`인 몬스터 하나가 살아남았습니다. 아래 표가 그 과정입니다.

| `i` | 검사 전 목록 | `wrong[i]` | 한 일 | 검사 후 목록 |
|---|---|---|---|---|
| `0` | `50 0 0 30 0` | `50` | 그대로 | `50 0 0 30 0` |
| `1` | `50 0 0 30 0` | `0` | 지움, 뒤가 당겨짐 | `50 0 30 0` |
| `2` | `50 0 30 0` | `30` | 그대로 | `50 0 30 0` |
| `3` | `50 0 30 0` | `0` | 지움 | `50 0 30` |

`i`가 `1`일 때 첫 `0`을 지우자 둘째 `0`이 `1`번으로 당겨져 왔습니다. 그런데 반복은 `i++`로 `2`번으로 넘어갑니다. 둘째 `0`은 한 번도 검사받지 않았습니다.

- 뒤에서부터 돌면 지운 자리 **뒤**의 값만 당겨집니다. 그 값들은 이미 검사를 마쳤으므로 건너뛰는 일이 없습니다. 아직 검사하지 않은 앞쪽 값은 인덱스가 바뀌지 않습니다.

| 방법 | 지운 뒤 당겨지는 값 | 결과 |
|---|---|---|
| 앞에서부터 `i++` | 아직 검사 안 한 값 | 하나씩 건너뛰어 남음 |
| 뒤에서부터 `i--` | 이미 검사한 값 | 빠짐없이 지움 |

`foreach` 안에서 지우면 건너뛰는 것이 아니라 아예 멈춥니다. 아래를 실행해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> hps = new List<int>();
        hps.Add(50);
        hps.Add(0);
        hps.Add(30);

        foreach (int hp in hps)
        {
            Console.WriteLine($"검사: {hp}");
            if (hp <= 0)
            {
                hps.RemoveAt(1);
            }
        }
    }
}
```

**예상 출력**

```text
검사: 50
검사: 0
Unhandled exception. System.InvalidOperationException: Collection was modified; enumeration operation may not execute.
   at System.Collections.Generic.List`1.Enumerator.MoveNext()
   at Program.Main() in ...\Program.cs:line 13
```

**코드 해석**
- 예외 메시지는 "컬렉션이 바뀌었다. 순회를 계속할 수 없다"는 뜻입니다. `foreach`는 도는 중에 목록이 바뀌면 다음 값을 꺼낼 때 `InvalidOperationException`을 던집니다.
- 지우는 순간이 아니라 **그다음 값을 꺼내려는 순간**에 멈춥니다. 둘째 줄의 `MoveNext`가 `foreach`가 다음 값으로 넘어갈 때 부르는 메서드입니다. 그래서 `검사: 30`이 나오지 않습니다.

지우면서 돌 때는 늘 **인덱스 `for`를 뒤에서부터** 씁니다.

## 연습문제

### 1. 값이 있는 자리 찾기

12-5의 `IntList` 클래스는 그대로 두고, `Program`에 `static int IndexOf(IntList list, int value)` 메서드를 만드세요. `list`에서 `value`가 처음 나오는 인덱스를 돌려주고, 없으면 `-1`을 돌려줍니다. `IntList`에 `7, 3, 9, 3, 5`를 차례로 넣고 `3`, `5`, `8`을 찾아 출력하세요.

```text
3의 자리: 1
5의 자리: 4
8의 자리: -1
```

<details><summary>정답</summary>

`Count`와 `Get`만으로 만들 수 있습니다. 앞에서부터 보다가 처음 같은 값을 만난 자리에서 바로 돌려줍니다. 가장 운이 나쁘면 끝까지 보므로 O(n)입니다.

```csharp
using System;

class Program
{
    static int IndexOf(IntList list, int value)
    {
        for (int i = 0; i < list.Count; i++)
        {
            if (list.Get(i) == value)
            {
                return i;
            }
        }
        return -1;
    }

    static void Main()
    {
        IntList list = new IntList();
        list.Add(7);
        list.Add(3);
        list.Add(9);
        list.Add(3);
        list.Add(5);

        Console.WriteLine($"3의 자리: {IndexOf(list, 3)}");
        Console.WriteLine($"5의 자리: {IndexOf(list, 5)}");
        Console.WriteLine($"8의 자리: {IndexOf(list, 8)}");
    }
}
```

</details>

### 2. 용량 예상하기

비어 있는 `List<int>`에 값을 `100`개 `Add`하면 `Capacity`는 얼마가 될까요? 그동안 옮겨 담기는 몇 번 일어나고, 값을 옮겨 적은 횟수는 모두 몇 번일까요? 먼저 종이에 계산한 뒤, 용량이 바뀔 때마다 한 줄씩 출력하는 프로그램으로 확인하세요. 옮겨 적은 횟수는 용량이 바뀌기 직전의 개수를 더해 구합니다.

```text
1개째: 용량 0 → 4
5개째: 용량 4 → 8
9개째: 용량 8 → 16
17개째: 용량 16 → 32
33개째: 용량 32 → 64
65개째: 용량 64 → 128
마지막 용량 128, 옮겨 적은 값 124개
```

<details><summary>정답</summary>

용량은 `4`에서 시작해 `100`을 담을 수 있을 때까지 두 배가 됩니다. `4, 8, 16, 32, 64, 128`이므로 마지막 용량은 `128`입니다. 값이 든 배열을 옮겨 담은 것은 다섯 번이고 `4 + 8 + 16 + 32 + 64 = 124`개를 옮겨 적었습니다. 첫 줄의 `0 → 4`는 옮길 값이 없어 `0`개입니다. `100`개를 넣는 데 `124`번이므로 `Add` 한 번에 평균 두 번이 안 됩니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> list = new List<int>();
        int copies = 0;

        for (int i = 1; i <= 100; i++)
        {
            int before = list.Capacity;
            int countBefore = list.Count;
            list.Add(i);

            if (list.Capacity != before)
            {
                Console.WriteLine($"{i}개째: 용량 {before} → {list.Capacity}");
                copies += countBefore;
            }
        }

        Console.WriteLine($"마지막 용량 {list.Capacity}, 옮겨 적은 값 {copies}개");
    }
}
```

</details>

### 3. 쓰러진 몬스터 빼기

몬스터 체력 목록 `30, 0, 70, 0, 0, 20, 0`에서 체력이 `0`인 것을 모두 빼고, 남은 체력과 뺀 수를 출력하세요. `List<int>`를 쓰고, 인덱스 `for`를 뒤에서부터 돕니다. 지울 때마다 세는 변수를 `1` 올립니다.

```text
남은 체력: 30 70 20 
뺀 몬스터 4마리
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] values = { 30, 0, 70, 0, 0, 20, 0 };
        List<int> hps = new List<int>();
        foreach (int v in values)
        {
            hps.Add(v);
        }

        int removed = 0;
        for (int i = hps.Count - 1; i >= 0; i--)
        {
            if (hps[i] == 0)
            {
                hps.RemoveAt(i);
                removed++;
            }
        }

        Console.Write("남은 체력: ");
        for (int i = 0; i < hps.Count; i++)
        {
            Console.Write(hps[i] + " ");
        }
        Console.WriteLine();
        Console.WriteLine($"뺀 몬스터 {removed}마리");
    }
}
```

</details>

### 4. 순서를 버리고 빨리 빼기

총알 목록처럼 순서가 중요하지 않은 목록에서는 뒤의 값을 전부 당기지 않고도 뺄 수 있습니다. 빼려는 자리에 **맨 뒤 값을 덮어쓰고, 맨 뒤를 빼면** 됩니다. 맨 뒤를 빼는 것은 당길 값이 없어 O(1)입니다.

`static void RemoveFast(List<int> list, int index)` 메서드를 만드세요. `List<int>`에 `1`부터 `6`까지 넣고, `RemoveFast(list, 1)`과 `RemoveFast(list, 0)`을 차례로 부른 뒤 매번 목록을 출력하세요.

```text
처음: 1 2 3 4 5 6 
1번 뺌: 1 6 3 4 5 
0번 뺌: 5 6 3 4 
```

<details><summary>정답</summary>

`RemoveAt(index)`는 `index` 뒤의 값을 모두 당기지만, `RemoveFast`는 값 하나만 옮깁니다. 대신 남은 값의 순서가 바뀝니다. 순서를 지켜야 하는 목록에는 쓸 수 없습니다. 빼려는 자리가 맨 뒤일 때는 자기 자신을 덮어쓴 뒤 빼므로 따로 나눌 필요가 없습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void RemoveFast(List<int> list, int index)
    {
        int last = list.Count - 1;
        list[index] = list[last];
        list.RemoveAt(last);
    }

    static void Print(string label, List<int> list)
    {
        Console.Write($"{label}: ");
        for (int i = 0; i < list.Count; i++)
        {
            Console.Write(list[i] + " ");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        List<int> list = new List<int>();
        for (int i = 1; i <= 6; i++)
        {
            list.Add(i);
        }
        Print("처음", list);

        RemoveFast(list, 1);
        Print("1번 뺌", list);

        RemoveFast(list, 0);
        Print("0번 뺌", list);
    }
}
```

</details>

---

[<< 이전 문서](./11-collision-check.md) / [다음 문서 >>](./13-stack.md)

[상위 문서로 돌아가기](./README.md)
