# Chapter 19 힙과 우선순위 큐

## 학습 목표
- 「가장 작은 것 꺼내기」를 되풀이할 때 배열 훑기와 정렬해 두기가 왜 느린지 반복 횟수로 설명할 수 있다.
- 배열에 담은 힙에서 값을 넣을 때 위로 올리고 꺼낼 때 아래로 내리는 과정을 직접 구현할 수 있다.
- 비교 메서드 하나를 바꿔 최대 힙과 기준이 여럿인 힙을 만들고, C#의 `PriorityQueue<TElement, TPriority>`를 쓸 수 있다.

## 본문

### 19-1 「가장 작은 것 꺼내기」가 느린 이유

사냥터에서 몬스터가 죽으면 게임은 「몇 초 뒤에 다시 나타난다」는 예약을 적어 둡니다. 예약은 계속 새로 들어오고, 게임은 그중 **시각이 가장 이른 것**부터 꺼내 처리합니다. 턴제 전투에서 다음에 행동할 유닛을 고를 때도, 길 찾기에서 지금까지 든 비용이 가장 적은 칸을 고를 때도 같은 일이 벌어집니다. 값이 계속 들어오는 중에 가장 작은 것을 꺼내는 일을 되풀이하는 것입니다.

가장 먼저 떠오르는 방법은 배열을 처음부터 끝까지 훑어 가장 작은 값을 찾는 것입니다. 아래 코드는 예약 시각 7개를 가장 이른 것부터 하나씩 꺼내면서 비교를 몇 번 했는지 셉니다. `compares`는 `Program` 클래스에 하나만 있는 정적 필드입니다(C# 과정 Chapter 11의 11-2 「정적 필드」).

```csharp
using System;

class Program
{
    static int compares = 0;

    static int FindMinIndex(int[] a, int count)
    {
        int min = 0;
        for (int i = 1; i < count; i++)
        {
            compares++;
            if (a[i] < a[min])
            {
                min = i;
            }
        }
        return min;
    }

    static void Main()
    {
        int[] times = { 50, 20, 70, 10, 40, 30, 60 };
        int count = times.Length;

        while (count > 0)
        {
            int min = FindMinIndex(times, count);
            Console.Write(times[min] + " ");
            times[min] = times[count - 1];
            count--;
        }
        Console.WriteLine();
        Console.WriteLine($"비교 횟수: {compares}");
    }
}
```

**예상 출력**

```text
10 20 30 40 50 60 70 
비교 횟수: 21
```

**코드 해석**
- `FindMinIndex`는 앞에서부터 `count`칸을 훑어 가장 작은 값의 인덱스를 돌려줍니다. 칸이 `count`개이면 비교를 `count - 1`번 합니다.
- 꺼낸 자리에는 맨 끝 값을 옮겨 넣고 `count`를 하나 줄입니다. 순서를 지킬 필요가 없으므로 뒤 칸들을 당기지 않아도 됩니다.
- 7개를 모두 꺼내는 데 6 + 5 + 4 + 3 + 2 + 1 = 21번 비교했습니다.

하나를 꺼낼 때마다 남은 값을 전부 봐야 하므로 꺼내기 한 번이 O(n)입니다. 예약이 1,000개이면 하나 꺼내는 데 999번, 전부 꺼내는 데는 약 50만 번을 비교합니다.

그러면 배열을 항상 정렬해 두면 어떨까요. 가장 작은 값이 늘 정해진 자리에 있으니 꺼내기는 한 번에 끝납니다. 대신 새 값이 들어올 때마다 정렬된 순서가 깨지지 않도록 자리를 찾아 끼워 넣어야 하고, 그 자리 뒤의 값들을 한 칸씩 밀어야 합니다. 이번에는 넣기 한 번이 O(n)입니다.

| 방법 | 넣기 | 가장 작은 것 꺼내기 |
|---|---|---|
| 순서 없이 배열에 담기 | 맨 끝에 한 번 | 전부 훑기, O(n) |
| 항상 정렬해 두기 | 자리 찾아 밀기, O(n) | 한 번 |
| 힙 | 층 수만큼 | 층 수만큼 |

두 방법 모두 한쪽이 느립니다. 「가장 작은 것 하나」만 알면 되는데 정렬은 나머지 값의 순서까지 전부 맞추느라 일을 너무 많이 합니다. **힙**은 가장 작은 값이 어디 있는지만 보장하고 나머지는 느슨하게 두어서, 넣기와 꺼내기를 둘 다 빠르게 만든 자료구조입니다. 값이 1,000개일 때 힙의 층 수는 10입니다.

### 19-2 힙의 규칙

**힙**은 아래 두 규칙을 지키는 이진 트리입니다.

1. **모양 규칙**: 위층부터, 같은 층에서는 왼쪽부터 빈칸 없이 채웁니다. 그래서 Chapter 18의 18-4처럼 번호를 붙여 배열 하나에 담을 수 있습니다.
2. **순서 규칙**: 모든 부모는 자기 자식보다 작거나 같습니다.

순서 규칙이 「부모가 더 작다」인 힙을 **최소 힙**이라고 부릅니다. 아래는 예약 시각 7개를 담은 최소 힙입니다.

```text
            10                 번호   0   1   2   3   4   5   6
          /    \               값    10  20  30  50  40  70  60
        20      30
       /  \    /  \
     50    40 70   60
```

배열 번호로 부모와 자식을 찾는 식은 Chapter 18과 같습니다.

| 찾는 것 | 식 |
|---|---|
| `i`번의 왼쪽 자식 | `2 * i + 1` |
| `i`번의 오른쪽 자식 | `2 * i + 2` |
| `i`번의 부모 | `(i - 1) / 2` |

이 트리에서 두 가지를 읽을 수 있습니다.

- **맨 위(0번)가 항상 가장 작습니다.** 어느 노드에서 출발하든 부모를 따라 올라가면 값이 같거나 작아지고, 끝에는 0번에 닿습니다. 그러니 0번보다 작은 값은 있을 수 없습니다.
- **배열 전체가 정렬된 것은 아닙니다.** 3번 칸의 50이 4번 칸의 40보다 앞에 있고, 왼쪽 자식 50이 오른쪽 형제 쪽의 30보다 큽니다. 힙은 부모와 자식 사이만 따지고 형제끼리나 사촌끼리는 따지지 않습니다.

정렬보다 약한 약속만 지키기 때문에 값을 넣고 뺄 때 고칠 곳이 적습니다. 아래 코드는 배열이 최소 힙의 순서 규칙을 지키는지 검사합니다. 자식마다 자기 부모와 비교하면 됩니다.

```csharp
using System;

class Program
{
    static bool IsMinHeap(int[] a)
    {
        for (int i = 1; i < a.Length; i++)
        {
            int parent = (i - 1) / 2;
            if (a[parent] > a[i])
            {
                Console.WriteLine($"  {parent}번 값 {a[parent]}이(가) 자식 {i}번 값 {a[i]}보다 큽니다.");
                return false;
            }
        }
        return true;
    }

    static void Main()
    {
        int[] first = { 10, 20, 30, 50, 40, 70, 60 };
        int[] second = { 10, 20, 30, 15, 40, 70, 60 };

        Console.WriteLine("첫 번째 배열");
        Console.WriteLine($"  최소 힙인가: {IsMinHeap(first)}");
        Console.WriteLine("두 번째 배열");
        Console.WriteLine($"  최소 힙인가: {IsMinHeap(second)}");
    }
}
```

**예상 출력**

```text
첫 번째 배열
  최소 힙인가: True
두 번째 배열
  1번 값 20이(가) 자식 3번 값 15보다 큽니다.
  최소 힙인가: False
```

**코드 해석**
- 0번은 부모가 없으므로 1번부터 검사합니다.
- 두 번째 배열은 3번 칸이 15입니다. 3번의 부모는 `(3 - 1) / 2`로 1번이고, 1번 값 20이 15보다 커서 순서 규칙이 깨졌습니다.
- 배열에 담겨 있으므로 모양 규칙은 저절로 지켜집니다. 0번부터 빈칸 없이 채운 배열은 위층부터 왼쪽부터 채운 트리와 같습니다.

### 19-3 넣기: 맨 끝에 놓고 위로 올리기

새 값을 넣을 때도 두 규칙을 모두 지켜야 합니다. 모양 규칙부터 지킵니다. 위층부터 왼쪽부터 채우는 트리에서 다음에 채울 자리는 하나뿐이고, 배열로는 **맨 끝 칸**입니다. 그다음 순서 규칙을 고칩니다. 새 값이 부모보다 작으면 부모와 맞바꾸고, 올라간 자리에서 다시 부모와 비교합니다. 부모가 더 작거나 같아지면, 또는 0번까지 올라가면 멈춥니다.

위 힙에 15를 넣는 과정입니다.

```text
1) 맨 끝 7번에 놓는다        2) 부모 3번(50)과 맞바꿈      3) 부모 1번(20)과 맞바꿈

            10                          10                          10
          /    \                      /    \                      /    \
        20      30                  20      30                 [15]     30
       /  \    /  \                /  \    /  \                /  \    /  \
     50    40 70   60           [15]   40 70   60            20    40 70   60
     /                           /                           /
  [15]                         50                          50

                                                           부모 0번(10)이 더 작으므로 멈춤
```

맞바꿀 때 다른 가지를 살피지 않아도 되는 이유가 있습니다. 2)에서 15가 3번으로 올라갔을 때, 3번의 다른 자식이 있었다면 그 값은 원래 부모였던 50보다 크거나 같았습니다. 15는 50보다 작으므로 그 자식보다도 작습니다. 올라온 값은 늘 원래 부모보다 작으니, 새로 생긴 부모 자식 관계는 위쪽 하나만 확인하면 됩니다.

아래는 `Push`까지 만든 `MinHeap` 클래스입니다. 클래스와 `private` 필드는 C# 과정 Chapter 09, 읽기만 되는 `Count` 프로퍼티는 Chapter 09의 10-2 「프로퍼티의 모양」에서 다룬 문법입니다.

```csharp
using System;

class MinHeap
{
    private int[] data = new int[8];
    private int count = 0;

    public int Count
    {
        get { return count; }
    }

    private void Swap(int i, int j)
    {
        int temp = data[i];
        data[i] = data[j];
        data[j] = temp;
    }

    public void Push(int value)
    {
        if (count == data.Length)
        {
            int[] bigger = new int[data.Length * 2];
            for (int k = 0; k < count; k++)
            {
                bigger[k] = data[k];
            }
            data = bigger;
        }

        int i = count;
        data[i] = value;
        count++;

        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (data[parent] <= data[i])
            {
                break;
            }
            Swap(i, parent);
            i = parent;
        }
    }

    public int Peek()
    {
        return data[0];
    }

    public void Print()
    {
        for (int i = 0; i < count; i++)
        {
            Console.Write(data[i] + " ");
        }
        Console.WriteLine();
    }
}

class Program
{
    static void Main()
    {
        int[] times = { 50, 20, 70, 10, 40, 30, 60, 15 };
        MinHeap heap = new MinHeap();

        foreach (int t in times)
        {
            heap.Push(t);
            Console.Write($"{t} 넣음: ");
            heap.Print();
        }
        Console.WriteLine($"가장 이른 시각: {heap.Peek()}, 개수: {heap.Count}");
    }
}
```

**예상 출력**

```text
50 넣음: 50 
20 넣음: 20 50 
70 넣음: 20 50 70 
10 넣음: 10 20 70 50 
40 넣음: 10 20 70 50 40 
30 넣음: 10 20 30 50 40 70 
60 넣음: 10 20 30 50 40 70 60 
15 넣음: 10 15 30 20 40 70 60 50 
가장 이른 시각: 10, 개수: 8
```

**코드 해석**
- `Push`의 첫 부분은 배열이 꽉 찼을 때 두 배 크기의 배열로 옮겨 담습니다. Chapter 12의 동적 배열과 같은 방법입니다.
- `while`은 `i`가 0이 되거나 부모가 더 작거나 같을 때 끝납니다. 한 번 돌 때마다 한 층 올라가므로, 아무리 많이 돌아도 층 수를 넘지 않습니다.
- 10을 넣을 때 10은 3번에 놓였다가 1번의 50, 0번의 20과 차례로 맞바뀌어 맨 위까지 올라갔습니다. 40은 4번에 놓였고 부모인 1번의 20이 더 작아서 한 번도 올라가지 않았습니다.
- 마지막 줄의 배열은 위 그림 3)과 같습니다. 0번부터 읽으면 10, 15, 30, 20, 40, 70, 60, 50입니다.
- `Peek`은 0번 칸을 돌려주기만 합니다. 가장 작은 값을 보는 데는 비교가 한 번도 필요 없습니다.

### 19-4 꺼내기: 맨 끝을 맨 위로 옮기고 아래로 내리기

꺼낼 값은 0번 칸에 있습니다. 문제는 0번을 비운 뒤입니다. 0번 자리를 그냥 비워 두면 모양 규칙이 깨집니다. 모양 규칙을 지키면서 없앨 수 있는 칸은 **맨 끝 칸**뿐이므로, 맨 끝 값을 0번으로 옮기고 개수를 하나 줄입니다. 이제 모양은 맞고 순서만 틀렸습니다. 맨 위에 올라온 값을 두 자식 중 **더 작은 쪽**과 맞바꾸며 내려보냅니다. 두 자식보다 작거나 같아지면, 또는 자식이 없는 칸에 닿으면 멈춥니다.

```text
1) 10을 꺼내고 맨 끝 60을      2) 자식 20, 30 중 더 작은       3) 자식 50, 40 중 더 작은
   0번으로 옮긴다                 20과 맞바꿈                     40과 맞바꿈

           [60]                         20                          20
          /    \                      /    \                      /    \
        20      30                 [60]     30                  40      30
       /  \    /                   /  \    /                   /  \    /
     50    40 70                 50    40 70                 50   [60] 70

                                                             자식이 없으므로 멈춤
```

더 작은 자식과 바꾸는 이유는 올라온 자식이 다른 자식의 부모가 되기 때문입니다. 2)에서 60을 30과 바꿨다면 30이 20의 부모가 되어 순서 규칙이 다시 깨집니다. 둘 중 작은 20을 올려야 20이 30의 부모가 되어도 문제가 없습니다.

`Pop`을 더한 `MinHeap` 전체입니다.

```csharp
using System;

class MinHeap
{
    private int[] data = new int[8];
    private int count = 0;

    public int Count
    {
        get { return count; }
    }

    private void Swap(int i, int j)
    {
        int temp = data[i];
        data[i] = data[j];
        data[j] = temp;
    }

    public void Push(int value)
    {
        if (count == data.Length)
        {
            int[] bigger = new int[data.Length * 2];
            for (int k = 0; k < count; k++)
            {
                bigger[k] = data[k];
            }
            data = bigger;
        }

        int i = count;
        data[i] = value;
        count++;

        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (data[parent] <= data[i])
            {
                break;
            }
            Swap(i, parent);
            i = parent;
        }
    }

    public int Peek()
    {
        return data[0];
    }

    public int Pop()
    {
        int top = data[0];
        count--;
        data[0] = data[count];

        int i = 0;
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int smallest = i;

            if (left < count && data[left] < data[smallest])
            {
                smallest = left;
            }
            if (right < count && data[right] < data[smallest])
            {
                smallest = right;
            }
            if (smallest == i)
            {
                break;
            }
            Swap(i, smallest);
            i = smallest;
        }
        return top;
    }

    public void Print()
    {
        for (int i = 0; i < count; i++)
        {
            Console.Write(data[i] + " ");
        }
        Console.WriteLine();
    }
}

class Program
{
    static void Main()
    {
        int[] times = { 50, 20, 70, 10, 40, 30, 60 };
        MinHeap heap = new MinHeap();
        foreach (int t in times)
        {
            heap.Push(t);
        }

        while (heap.Count > 0)
        {
            int t = heap.Pop();
            Console.Write($"{t} 꺼냄, 남은 배열: ");
            heap.Print();
        }
    }
}
```

**예상 출력**

```text
10 꺼냄, 남은 배열: 20 40 30 50 60 70 
20 꺼냄, 남은 배열: 30 40 70 50 60 
30 꺼냄, 남은 배열: 40 50 70 60 
40 꺼냄, 남은 배열: 50 60 70 
50 꺼냄, 남은 배열: 60 70 
60 꺼냄, 남은 배열: 70 
70 꺼냄, 남은 배열: 
```

**코드 해석**
- `smallest`는 `i`번과 두 자식, 이렇게 세 칸 중 가장 작은 값이 있는 번호입니다. `left < count`와 `right < count`는 그 자식이 실제로 있는지 확인합니다.
- `smallest`가 `i` 그대로이면 두 자식보다 작거나 같다는 뜻이므로 멈춥니다. 자식이 하나도 없을 때도 여기서 멈춥니다.
- 첫 줄의 남은 배열 20, 40, 30, 50, 60, 70은 위 그림 3)과 같습니다.
- 넣은 순서와 상관없이 작은 값부터 나왔습니다. 꺼낼 때마다 남은 배열의 0번에는 그다음으로 작은 값이 올라와 있습니다.
- 비어 있는 힙에 `Pop`이나 `Peek`을 부르면 의미 없는 값이 나옵니다. 부르기 전에 `Count`가 0보다 큰지 확인합니다.

### 19-5 힙이 빠른 이유는 층 수에 있다

`Push`는 한 번 맞바꿀 때마다 한 층 올라가고, `Pop`은 한 번 맞바꿀 때마다 한 층 내려갑니다. 그래서 두 메서드의 반복 횟수는 값의 개수가 아니라 **트리의 층 수**로 정해집니다.

꽉 채운 이진 트리는 층이 하나 늘 때마다 그 층의 칸 수가 두 배가 됩니다. 1층에 1칸, 2층에 2칸, 3층에 4칸, 4층에 8칸입니다. 아래 코드는 값이 `n`개일 때 층이 몇 개 필요한지 셉니다.

```csharp
using System;

class Program
{
    static int Levels(int n)
    {
        int levels = 0;
        int filled = 0;
        int width = 1;
        while (filled < n)
        {
            filled += width;
            width *= 2;
            levels++;
        }
        return levels;
    }

    static void Main()
    {
        int[] sizes = { 7, 8, 1000, 2000, 1000000 };
        foreach (int n in sizes)
        {
            Console.WriteLine($"값 {n}개: {Levels(n)}층");
        }
    }
}
```

**예상 출력**

```text
값 7개: 3층
값 8개: 4층
값 1000개: 10층
값 2000개: 11층
값 1000000개: 20층
```

**코드 해석**
- `width`는 이번 층의 칸 수, `filled`는 지금까지 채운 칸 수입니다. 층을 하나 더할 때마다 `width`가 두 배가 됩니다.
- 값이 1,000개에서 2,000개로 두 배가 되어도 층은 하나만 늘었습니다. 100만 개여도 20층입니다.

값이 1,000개인 힙에서 `Pop`은 맨 위에서 맨 아래까지 많아야 9번 내려가고, 한 번 내려갈 때 자식 둘과 비교하므로 비교는 많아야 18번입니다. 배열을 훑는 방법의 999번과 비교하면 50배 넘게 적습니다.

이렇게 `n`이 두 배가 될 때 반복이 한 번만 늘어나는 증가를 **O(log n)** 이라고 씁니다. `log n`은 「1을 몇 번 두 배 해야 `n`이 되는가」를 뜻하는 수입니다. 힙의 `Push`와 `Pop`은 O(log n), `Peek`은 O(1)입니다.

| 방법 | 넣기 | 가장 작은 것 꺼내기 | 값 1,000개를 모두 넣고 모두 꺼낼 때 |
|---|---|---|---|
| 순서 없이 배열에 담기 | O(1) | O(n) | 꺼내는 데 약 50만 번 비교 |
| 힙 | O(log n) | O(log n) | 넣고 꺼내는 데 합쳐 3만 번 이하 비교 |

### 19-6 최대 힙: 비교하는 줄만 바꾸기

보스에게 가장 큰 피해를 준 순서로 보상을 주려면 반대로 **가장 큰 값**부터 꺼내야 합니다. 순서 규칙을 「모든 부모는 자식보다 크거나 같다」로 뒤집은 힙을 **최대 힙**이라고 부릅니다. 모양 규칙과 번호 식, 올리고 내리는 방법은 그대로입니다.

`MinHeap`에서 값의 크기를 비교하는 곳은 `Push`에 한 곳, `Pop`에 두 곳입니다. 세 곳 모두 「이 값이 저 값보다 위에 있어야 하는가」를 묻습니다. 이 질문을 `Before`라는 메서드 하나로 뽑아내면, 힙의 성격은 `Before` 안의 한 줄이 정합니다.

```csharp
using System;

class MaxHeap
{
    private int[] data = new int[8];
    private int count = 0;

    public int Count
    {
        get { return count; }
    }

    // a가 b보다 위에 있어야 하면 true
    private bool Before(int a, int b)
    {
        return a > b;
    }

    private void Swap(int i, int j)
    {
        int temp = data[i];
        data[i] = data[j];
        data[j] = temp;
    }

    public void Push(int value)
    {
        if (count == data.Length)
        {
            int[] bigger = new int[data.Length * 2];
            for (int k = 0; k < count; k++)
            {
                bigger[k] = data[k];
            }
            data = bigger;
        }

        int i = count;
        data[i] = value;
        count++;

        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (!Before(data[i], data[parent]))
            {
                break;
            }
            Swap(i, parent);
            i = parent;
        }
    }

    public int Peek()
    {
        return data[0];
    }

    public int Pop()
    {
        int top = data[0];
        count--;
        data[0] = data[count];

        int i = 0;
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int best = i;

            if (left < count && Before(data[left], data[best]))
            {
                best = left;
            }
            if (right < count && Before(data[right], data[best]))
            {
                best = right;
            }
            if (best == i)
            {
                break;
            }
            Swap(i, best);
            i = best;
        }
        return top;
    }
}

class Program
{
    static void Main()
    {
        int[] damages = { 1200, 4500, 800, 3000, 4500, 150 };
        MaxHeap heap = new MaxHeap();
        foreach (int d in damages)
        {
            heap.Push(d);
        }

        Console.WriteLine($"가장 큰 피해: {heap.Peek()}");
        for (int rank = 1; rank <= 3; rank++)
        {
            Console.WriteLine($"{rank}등: {heap.Pop()}");
        }
        Console.WriteLine($"남은 개수: {heap.Count}");
    }
}
```

**예상 출력**

```text
가장 큰 피해: 4500
1등: 4500
2등: 4500
3등: 3000
남은 개수: 3
```

**코드 해석**
- `Before(a, b)`가 `a > b`를 돌려주므로 큰 값이 위로 올라갑니다. 이 줄을 `a < b`로 바꾸면 클래스 전체가 최소 힙으로 동작합니다.
- `Push`는 「새 값이 부모보다 위에 있어야 하면」 올리고, `Pop`은 「자식이 지금 칸보다 위에 있어야 하면」 그 자식을 고릅니다. `Pop`의 변수 이름도 `smallest`에서 `best`로 바꿨습니다.
- 같은 값 4500이 두 번 들어 있어도 문제없습니다. 한 번 꺼낼 때 하나만 나옵니다.
- 6개 중 3개만 필요할 때 전체를 정렬하지 않고 세 번만 꺼냈습니다.

### 19-7 기준이 여럿인 우선순위

대장간에 주문이 쌓여 있고, 대장장이는 **만드는 시간이 가장 짧은 주문**부터 만듭니다. 만드는 시간이 같으면 **먼저 들어온 주문**을, 그것도 같으면 **번호가 작은 주문**을 먼저 만듭니다. 기준이 셋이라 숫자 하나의 크기만으로는 순서를 정할 수 없습니다.

| 주문 번호 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 들어온 시각(분) | 4 | 0 | 30 | 2 | 1 | 5 |
| 만드는 시간(분) | 4 | 6 | 3 | 2 | 4 | 2 |

`Before`가 있으면 이 문제는 어렵지 않습니다. 힙에는 **주문 번호**만 담고, `Before`가 두 번호를 받아 표에서 값을 찾아 비교하면 됩니다. 기준은 위에서부터 차례로 봅니다. 첫째 기준에서 차이가 나면 거기서 답을 내고, 같을 때만 다음 기준으로 내려갑니다.

```csharp
using System;

class OrderHeap
{
    private int[] craft;
    private int[] arrive;
    private int[] data;
    private int count = 0;

    public OrderHeap(int[] craft, int[] arrive)
    {
        this.craft = craft;
        this.arrive = arrive;
        data = new int[craft.Length];
    }

    public int Count
    {
        get { return count; }
    }

    // 주문 a가 주문 b보다 먼저이면 true
    private bool Before(int a, int b)
    {
        if (craft[a] != craft[b])
        {
            return craft[a] < craft[b];
        }
        if (arrive[a] != arrive[b])
        {
            return arrive[a] < arrive[b];
        }
        return a < b;
    }

    private void Swap(int i, int j)
    {
        int temp = data[i];
        data[i] = data[j];
        data[j] = temp;
    }

    public void Push(int order)
    {
        int i = count;
        data[i] = order;
        count++;

        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (!Before(data[i], data[parent]))
            {
                break;
            }
            Swap(i, parent);
            i = parent;
        }
    }

    public int Pop()
    {
        int top = data[0];
        count--;
        data[0] = data[count];

        int i = 0;
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int best = i;

            if (left < count && Before(data[left], data[best]))
            {
                best = left;
            }
            if (right < count && Before(data[right], data[best]))
            {
                best = right;
            }
            if (best == i)
            {
                break;
            }
            Swap(i, best);
            i = best;
        }
        return top;
    }
}

class Program
{
    static void Main()
    {
        int[] arrive = { 4, 0, 30, 2, 1, 5 };
        int[] craft = { 4, 6, 3, 2, 4, 2 };

        OrderHeap heap = new OrderHeap(craft, arrive);
        for (int order = 0; order < craft.Length; order++)
        {
            heap.Push(order);
        }

        while (heap.Count > 0)
        {
            int order = heap.Pop();
            Console.WriteLine($"주문 {order}: 만드는 시간 {craft[order]}분, 들어온 시각 {arrive[order]}분");
        }
    }
}
```

**예상 출력**

```text
주문 3: 만드는 시간 2분, 들어온 시각 2분
주문 5: 만드는 시간 2분, 들어온 시각 5분
주문 2: 만드는 시간 3분, 들어온 시각 30분
주문 4: 만드는 시간 4분, 들어온 시각 1분
주문 0: 만드는 시간 4분, 들어온 시각 4분
주문 1: 만드는 시간 6분, 들어온 시각 0분
```

**코드 해석**
- `data`에 들어 있는 것은 주문 번호입니다. 만드는 시간과 들어온 시각은 생성자로 받은 두 배열에 그대로 있고, `Before`가 번호로 찾아봅니다. `this.craft = craft`는 C# 과정 Chapter 09의 09-8 「`this`와 생성자 오버로딩」에서 다룬 모양입니다.
- 주문 3과 5는 만드는 시간이 2분으로 같아서 둘째 기준으로 내려갔고, 먼저 들어온 3이 앞에 나왔습니다. 주문 4와 0도 같은 이유로 4가 먼저입니다.
- `Before`의 마지막 줄 `return a < b`는 앞의 두 기준이 모두 같을 때만 실행됩니다. 번호는 서로 다르므로 어떤 두 주문을 넣어도 순서가 하나로 정해집니다.
- 주문은 한 번씩만 들어가므로 `data`의 길이를 주문 수로 잡았습니다. 그래서 배열을 늘리는 부분이 없습니다.
- 기준을 바꾸고 싶으면 `Before`만 고칩니다. `Push`와 `Pop`은 손대지 않습니다.

### 19-8 시간이 흐르는 동안 들어오는 일 처리하기

19-7은 모든 주문이 처음부터 쌓여 있다고 보았습니다. 실제로는 주문이 서로 다른 시각에 들어옵니다. 대장장이는 한 번에 하나만 만들 수 있고, 하나를 끝낼 때마다 **그때까지 들어와 있는 주문 중에서** 만드는 시간이 가장 짧은 것을 고릅니다. 아직 들어오지 않은 주문은 고를 수 없습니다.

이 상황은 두 가지를 번갈아 하면 흉내 낼 수 있습니다.

1. 지금 시각까지 들어온 주문을 전부 힙에 넣는다.
2. 힙에서 하나를 꺼내 만들고, 만드는 시간만큼 시각을 앞으로 보낸다.

1번을 쉽게 하려면 주문을 **들어온 시각 순서로** 미리 줄 세워 둡니다. 그러면 「다음에 들어올 주문」을 가리키는 번호 하나만 앞으로 옮기면 됩니다. 힙이 비었는데 아직 들어오지 않은 주문이 남아 있으면, 대장장이는 쉬고 있는 것입니다. 이때는 시각을 다음 주문이 들어오는 때로 바로 건너뜁니다.

아래 `Program` 클래스는 19-7의 `OrderHeap` 클래스와 함께 실행합니다. `OrderHeap`은 19-7과 한 글자도 다르지 않습니다.

```csharp
using System;

class OrderHeap
{
    private int[] craft;
    private int[] arrive;
    private int[] data;
    private int count = 0;

    public OrderHeap(int[] craft, int[] arrive)
    {
        this.craft = craft;
        this.arrive = arrive;
        data = new int[craft.Length];
    }

    public int Count
    {
        get { return count; }
    }

    // 주문 a가 주문 b보다 먼저이면 true
    private bool Before(int a, int b)
    {
        if (craft[a] != craft[b])
        {
            return craft[a] < craft[b];
        }
        if (arrive[a] != arrive[b])
        {
            return arrive[a] < arrive[b];
        }
        return a < b;
    }

    private void Swap(int i, int j)
    {
        int temp = data[i];
        data[i] = data[j];
        data[j] = temp;
    }

    public void Push(int order)
    {
        int i = count;
        data[i] = order;
        count++;

        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (!Before(data[i], data[parent]))
            {
                break;
            }
            Swap(i, parent);
            i = parent;
        }
    }

    public int Pop()
    {
        int top = data[0];
        count--;
        data[0] = data[count];

        int i = 0;
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int best = i;

            if (left < count && Before(data[left], data[best]))
            {
                best = left;
            }
            if (right < count && Before(data[right], data[best]))
            {
                best = right;
            }
            if (best == i)
            {
                break;
            }
            Swap(i, best);
            i = best;
        }
        return top;
    }
}

class Program
{
    // 주문 번호를 들어온 시각이 이른 순서로 줄 세운다
    static void SortByArrive(int[] line, int[] arrive)
    {
        for (int i = 1; i < line.Length; i++)
        {
            int pick = line[i];
            int j = i - 1;
            while (j >= 0 && arrive[line[j]] > arrive[pick])
            {
                line[j + 1] = line[j];
                j--;
            }
            line[j + 1] = pick;
        }
    }

    static void Main()
    {
        int[] arrive = { 4, 0, 30, 2, 1, 5 };
        int[] craft = { 4, 6, 3, 2, 4, 2 };
        int n = arrive.Length;

        int[] line = new int[n];
        for (int i = 0; i < n; i++)
        {
            line[i] = i;
        }
        SortByArrive(line, arrive);

        OrderHeap waiting = new OrderHeap(craft, arrive);
        int time = 0;
        int next = 0;
        int done = 0;
        int total = 0;

        while (done < n)
        {
            while (next < n && arrive[line[next]] <= time)
            {
                waiting.Push(line[next]);
                next++;
            }

            if (waiting.Count == 0)
            {
                time = arrive[line[next]];
                Console.WriteLine($"기다리는 주문이 없어 {time}분으로 건너뜀");
                continue;
            }

            int order = waiting.Pop();
            time += craft[order];
            int spent = time - arrive[order];
            total += spent;
            done++;
            Console.WriteLine($"{time}분: 주문 {order} 완성, 들어온 지 {spent}분");
        }

        Console.WriteLine($"합계 {total}분, 평균 {total / n}분");
    }
}
```

**예상 출력**

```text
6분: 주문 1 완성, 들어온 지 6분
8분: 주문 3 완성, 들어온 지 6분
10분: 주문 5 완성, 들어온 지 5분
14분: 주문 4 완성, 들어온 지 13분
18분: 주문 0 완성, 들어온 지 14분
기다리는 주문이 없어 30분으로 건너뜀
33분: 주문 2 완성, 들어온 지 3분
합계 47분, 평균 7분
```

**코드 해석**
- `line`에는 주문 번호 0부터 5가 들어 있고, `SortByArrive`가 이를 들어온 시각 순서인 1, 4, 3, 0, 5, 2로 바꿉니다. Chapter 06의 삽입 정렬에서 비교하는 줄만 `arrive[line[j]] > arrive[pick]`으로 바꾼 것입니다. `arrive`와 `craft` 배열 자체는 건드리지 않으므로 주문 번호가 그대로 유지됩니다.
- 안쪽 `while`은 `line`에서 아직 힙에 넣지 않은 주문 중 들어온 시각이 `time` 이하인 것을 모두 넣습니다. `next`는 뒤로 돌아가지 않으므로 주문 하나는 한 번만 들어갑니다.
- 0분에는 주문 1만 들어와 있어서 만드는 시간이 6분으로 가장 긴데도 먼저 만들었습니다. 6분이 되자 주문 4, 3, 0, 5가 한꺼번에 힙에 들어갔고, 그중 만드는 시간이 짧은 3과 5가 먼저 나왔습니다.
- 18분에 주문 0을 끝냈을 때 힙은 비었고 주문 2는 30분에 들어옵니다. `time`을 1씩 올리며 기다리지 않고 30으로 바로 옮긴 뒤 `continue`로 바깥 `while`의 처음으로 돌아가 주문 2를 힙에 넣습니다.
- 「들어온 지 몇 분」은 완성 시각에서 들어온 시각을 뺀 값입니다. 기다린 시간과 만드는 시간이 모두 들어 있습니다.
- `total / n`은 `int`끼리의 나눗셈이라 소수점 아래를 버립니다. 47 / 6은 7입니다.

같은 주문을 들어온 순서대로만 만들면 합계는 53분입니다. 짧은 것부터 만들면 뒤에서 기다리는 주문 여러 개의 대기 시간이 함께 줄어들기 때문에 합계가 작아집니다.

### 19-9 `PriorityQueue<TElement, TPriority>`

C#에는 힙으로 만든 컬렉션 `PriorityQueue<TElement, TPriority>`가 들어 있습니다. **우선순위 큐**는 「넣은 순서와 상관없이 우선순위가 가장 앞선 것이 먼저 나오는 큐」를 가리키는 이름이고, 힙은 그것을 만드는 방법입니다.

꺾쇠 안에 타입이 둘입니다(타입 매개변수가 둘인 제네릭은 C# 과정 Chapter 18의 18-6 「타입 매개변수 두 개」).

- `TElement`: 담아 둘 **요소**의 타입입니다. 꺼낼 때 돌려받는 것이 이것입니다.
- `TPriority`: 순서를 정하는 **우선순위**의 타입입니다. 이 값이 **가장 작은** 요소가 먼저 나옵니다.

직접 만든 `MinHeap`은 값 자체가 곧 순서였습니다. `PriorityQueue`는 요소와 우선순위를 따로 받으므로, 「몬스터 이름」을 담으면서 「리스폰 시각」으로 순서를 정할 수 있습니다.

| 멤버 | 하는 일 | `MinHeap`에서 |
|---|---|---|
| `Enqueue(요소, 우선순위)` | 요소를 우선순위와 함께 넣는다 | `Push` |
| `Dequeue()` | 우선순위가 가장 작은 요소를 꺼내 돌려준다 | `Pop` |
| `Peek()` | 우선순위가 가장 작은 요소를 꺼내지 않고 돌려준다 | `Peek` |
| `Count` | 들어 있는 요소의 개수 | `Count` |
| `TryDequeue(out 요소, out 우선순위)` | 꺼낼 것이 있으면 요소와 우선순위를 둘 다 담고 `true`, 비어 있으면 `false` | 없음 |

`PriorityQueue`는 `System.Collections.Generic`에 들어 있습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        PriorityQueue<string, int> respawn = new PriorityQueue<string, int>();
        respawn.Enqueue("슬라임", 30);
        respawn.Enqueue("고블린", 10);
        respawn.Enqueue("박쥐", 20);
        respawn.Enqueue("오크", 15);

        Console.WriteLine($"예약 {respawn.Count}건, 가장 먼저 나올 몬스터: {respawn.Peek()}");

        string first = respawn.Dequeue();
        Console.WriteLine($"{first} 리스폰");

        while (respawn.TryDequeue(out string name, out int time))
        {
            Console.WriteLine($"{time}초: {name} 리스폰");
        }
        Console.WriteLine($"남은 예약: {respawn.Count}건");
    }
}
```

**예상 출력**

```text
예약 4건, 가장 먼저 나올 몬스터: 고블린
고블린 리스폰
15초: 오크 리스폰
20초: 박쥐 리스폰
30초: 슬라임 리스폰
남은 예약: 0건
```

**코드 해석**
- 넣은 순서는 슬라임, 고블린, 박쥐, 오크이지만 우선순위 10, 15, 20, 30 순서로 나왔습니다.
- `Dequeue`와 `Peek`은 요소만 돌려줍니다. 우선순위로 넣은 시각까지 알고 싶으면 `TryDequeue`를 씁니다. `out` 매개변수 두 개에 요소와 우선순위가 담깁니다(`out`은 C# 과정 Chapter 08의 08-12, `Queue<T>`의 `TryDequeue`는 Chapter 18의 20-7).
- `TryDequeue`는 비어 있으면 `false`를 돌려주므로 `while`의 조건으로 쓰면 빌 때까지 꺼냅니다. 비어 있는 큐에 `Dequeue`나 `Peek`을 부르면 `InvalidOperationException`이 발생합니다.

숫자 자체를 크기순으로 꺼내고 싶으면 요소와 우선순위에 같은 값을 넣습니다. **큰 값부터** 꺼내고 싶으면 우선순위에 부호를 뒤집은 값을 넣습니다. 4500의 우선순위를 -4500으로 주면 가장 큰 값이 가장 작은 우선순위를 갖게 됩니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] damages = { 1200, 4500, 800, 3000 };

        PriorityQueue<int, int> small = new PriorityQueue<int, int>();
        PriorityQueue<int, int> big = new PriorityQueue<int, int>();
        foreach (int d in damages)
        {
            small.Enqueue(d, d);
            big.Enqueue(d, -d);
        }

        Console.Write("작은 것부터: ");
        while (small.Count > 0)
        {
            Console.Write(small.Dequeue() + " ");
        }
        Console.WriteLine();

        Console.Write("큰 것부터: ");
        while (big.Count > 0)
        {
            Console.Write(big.Dequeue() + " ");
        }
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
작은 것부터: 800 1200 3000 4500 
큰 것부터: 4500 3000 1200 800 
```

**코드 해석**
- `small`은 19-4의 `MinHeap`, `big`은 19-6의 `MaxHeap`과 같은 일을 합니다.
- `big`에서 꺼낸 값은 요소이므로 부호가 뒤집히지 않은 원래 값입니다. 부호를 뒤집은 것은 우선순위뿐입니다.

`PriorityQueue`를 쓸 때 알아 둘 점이 둘 있습니다.

첫째, **우선순위가 같은 요소끼리는 넣은 순서대로 나온다는 보장이 없습니다.** 아래 코드는 우선순위가 모두 1인 요소 여섯 개를 A부터 F까지 차례로 넣고 꺼냅니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] names = { "A", "B", "C", "D", "E", "F" };
        PriorityQueue<string, int> queue = new PriorityQueue<string, int>();
        foreach (string name in names)
        {
            queue.Enqueue(name, 1);
        }

        while (queue.Count > 0)
        {
            Console.Write(queue.Dequeue() + " ");
        }
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
A F E D C B 
```

**코드 해석**
- 넣은 순서 A, B, C, D, E, F와 다르게 나왔습니다. 힙은 맨 끝 값을 맨 위로 옮겼다가 내리므로, 우선순위가 같은 요소들의 순서가 섞입니다.
- 「같으면 먼저 들어온 것부터」가 필요하면 그것도 기준으로 넣어야 합니다.

둘째, 우선순위는 **크기를 비교할 수 있는 값 하나**입니다. 19-7처럼 기준이 셋이고 차례로 따져야 하면, 직접 만든 힙의 `Before`에 기준을 적는 편이 뜻이 분명합니다. 기준이 하나로 충분할 때는 `PriorityQueue`를, 기준을 직접 정해야 할 때는 직접 만든 힙을 씁니다.

### 19-10 가장 작은 것과 가장 큰 것을 함께 꺼내기

투기장 대기실에 전투력 숫자가 계속 들어옵니다. 운영자는 때로는 **가장 약한 참가자**를, 때로는 **가장 강한 참가자**를 내보냅니다. 최소 힙은 가장 작은 값만, 최대 힙은 가장 큰 값만 빠르게 줍니다. 힙의 맨 아래층 어딘가에 있는 반대쪽 끝 값을 찾으려면 결국 배열을 훑어야 합니다.

그래서 **같은 값들을 최소 힙과 최대 힙 양쪽에 모두** 넣어 둡니다. 가장 작은 값은 최소 힙에서, 가장 큰 값은 최대 힙에서 꺼냅니다. 그런데 이렇게만 하면 문제가 생깁니다. 30, 10, 50을 넣고 가장 작은 10을 최소 힙에서 꺼내도, 최대 힙에는 10이 그대로 남아 있습니다.

```text
넣기 30, 10, 50          최소 힙: 10 30 50        최대 힙: 50 30 10
가장 작은 값 꺼내기       최소 힙: 30 50           최대 힙: 50 30 10   ← 10이 남아 있음
```

최대 힙 한가운데 있는 10을 찾아 지우는 것은 느립니다. 대신 **지우지 않고 표시만** 해 둡니다. 값마다 「실제로 남아 있는 개수」를 `Dictionary<int, int>`에 적어 두고(C# 과정 Chapter 20의 20-10, 20-11), 힙의 맨 위를 쓰기 직전에 그 값의 남은 개수가 0이면 이미 나간 값이므로 버리고 다음 것을 봅니다. 나간 값은 힙의 맨 위에 올라왔을 때 비로소 치워집니다.

```csharp
using System;
using System.Collections.Generic;

class MinMaxQueue
{
    private PriorityQueue<int, int> small = new PriorityQueue<int, int>();
    private PriorityQueue<int, int> big = new PriorityQueue<int, int>();
    private Dictionary<int, int> alive = new Dictionary<int, int>();
    private int count = 0;

    public int Count
    {
        get { return count; }
    }

    public void Add(int value)
    {
        small.Enqueue(value, value);
        big.Enqueue(value, -value);

        if (alive.ContainsKey(value))
        {
            alive[value]++;
        }
        else
        {
            alive[value] = 1;
        }
        count++;
    }

    // 맨 위에 이미 나간 값이 있으면 버린다
    private void Clean(PriorityQueue<int, int> heap)
    {
        while (heap.Count > 0 && alive[heap.Peek()] == 0)
        {
            heap.Dequeue();
        }
    }

    public int PeekMin()
    {
        Clean(small);
        return small.Peek();
    }

    public int PeekMax()
    {
        Clean(big);
        return big.Peek();
    }

    public int PopMin()
    {
        Clean(small);
        int value = small.Dequeue();
        alive[value]--;
        count--;
        return value;
    }

    public int PopMax()
    {
        Clean(big);
        int value = big.Dequeue();
        alive[value]--;
        count--;
        return value;
    }
}

class Program
{
    static void Main()
    {
        MinMaxQueue room = new MinMaxQueue();
        room.Add(30);
        room.Add(10);
        room.Add(50);
        room.Add(30);
        room.Add(20);

        Console.WriteLine($"가장 강한 참가자 내보냄: {room.PopMax()}");
        Console.WriteLine($"가장 약한 참가자 내보냄: {room.PopMin()}");
        room.Add(40);
        Console.WriteLine($"남은 {room.Count}명 중 최약 {room.PeekMin()}, 최강 {room.PeekMax()}");

        Console.WriteLine($"가장 약한 참가자 내보냄: {room.PopMin()}");
        Console.WriteLine($"가장 강한 참가자 내보냄: {room.PopMax()}");
        Console.WriteLine($"가장 강한 참가자 내보냄: {room.PopMax()}");
        Console.WriteLine($"가장 강한 참가자 내보냄: {room.PopMax()}");
        Console.WriteLine($"남은 인원: {room.Count}명");

        room.Add(5);
        Console.WriteLine($"남은 {room.Count}명 중 최약 {room.PeekMin()}, 최강 {room.PeekMax()}");
    }
}
```

**예상 출력**

```text
가장 강한 참가자 내보냄: 50
가장 약한 참가자 내보냄: 10
남은 4명 중 최약 20, 최강 40
가장 약한 참가자 내보냄: 20
가장 강한 참가자 내보냄: 40
가장 강한 참가자 내보냄: 30
가장 강한 참가자 내보냄: 30
남은 인원: 0명
남은 1명 중 최약 5, 최강 5
```

**코드 해석**
- `Add`는 두 힙에 모두 넣고 `alive`의 개수를 1 올립니다. 처음 보는 값이면 키가 없으므로 `ContainsKey`로 확인하고 1로 시작합니다.
- `PopMax`는 `big`에서 꺼내고 `alive`의 개수를 1 내립니다. `small`에는 손대지 않습니다. 그 값은 `small` 안에 그대로 남지만, 나중에 `small`의 맨 위까지 올라오면 `Clean`이 버립니다.
- 남은 개수를 `bool`이 아니라 숫자로 적는 이유는 같은 값이 여러 번 들어올 수 있기 때문입니다. 30이 두 번 들어왔고, 두 번 모두 나간 뒤에야 `alive[30]`이 0이 됩니다.
- 실제 인원은 두 힙의 `Count`가 아니라 따로 세는 `count`가 알고 있습니다. 힙에는 이미 나간 값이 섞여 있어서 힙의 `Count`는 실제보다 클 수 있습니다.
- 모두 내보내 `count`가 0이 된 시점에도 두 힙에는 나간 값이 남아 있습니다. 그 뒤 5를 넣고 `PeekMax`를 부르면 `big`의 맨 위에는 예전에 `small` 쪽에서 나간 20이 있고, `Clean`이 20과 10을 버린 뒤에야 5가 나옵니다.
- 비어 있을 때 `PopMin`, `PopMax`, `PeekMin`, `PeekMax`를 부르면 안 됩니다. 부르기 전에 `Count`를 확인합니다.

값 하나는 힙마다 한 번 들어가고 많아야 한 번 버려지므로, 표시만 해 두고 나중에 치워도 전체 일의 양은 늘지 않습니다.

### 19-11 프로그래머스에서 풀어 보기

| 문제 | 주소 | 쓰는 생각 |
|---|---|---|
| 디스크 컨트롤러 | https://school.programmers.co.kr/learn/courses/30/lessons/42627 | 19-7의 기준이 여럿인 `Before`와 19-8의 「지금까지 들어온 것을 힙에 넣고 하나 꺼내 시각 보내기」 |
| 이중우선순위큐 | https://school.programmers.co.kr/learn/courses/30/lessons/42628 | 19-10의 최소 힙과 최대 힙을 함께 두고 나간 값을 개수 표로 표시하기 |

## 연습문제

### 1. 최소 힙 고르기

아래 세 배열 중 최소 힙의 순서 규칙을 지키는 것을 모두 고르고, 지키지 않는 배열은 어느 부모와 자식이 규칙을 깨는지 적어 보세요.

```text
가) 5 9 7 12 10 8
나) 5 9 7 8 10 6
다) 3 3 4 3 5
```

<details><summary>정답</summary>

가)와 다)가 최소 힙입니다.

- 가) 0번 5의 자식은 9와 7, 1번 9의 자식은 12와 10, 2번 7의 자식은 8입니다. 모든 부모가 자식보다 작습니다. 9가 7보다 앞에 있지만 둘은 형제라서 상관없습니다.
- 나) 3번 값 8의 부모는 `(3 - 1) / 2`로 1번이고 값은 9입니다. 부모 9가 자식 8보다 큽니다. 5번 값 6의 부모인 2번 값 7도 자식보다 큽니다.
- 다) 0번 3의 자식은 3과 4, 1번 3의 자식은 3과 5입니다. 순서 규칙은 「작거나 같다」이므로 부모와 자식이 같은 값이어도 됩니다.

</details>

### 2. 슬라임 합치기

크기가 서로 다른 슬라임이 여러 마리 있습니다. 가장 작은 두 마리를 골라 합치면 두 크기를 더한 크기의 슬라임 한 마리가 되고, 합칠 때마다 새 슬라임의 크기만큼 마나가 듭니다. 한 마리만 남을 때까지 되풀이할 때 든 마나의 합을 출력하세요. `PriorityQueue<int, int>`를 씁니다.

```text
입력: 4 3 2 6
출력:
2 + 3 = 5
4 + 5 = 9
6 + 9 = 15
마나 합계: 29
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] sizes = { 4, 3, 2, 6 };
        PriorityQueue<int, int> heap = new PriorityQueue<int, int>();
        foreach (int s in sizes)
        {
            heap.Enqueue(s, s);
        }

        int mana = 0;
        while (heap.Count >= 2)
        {
            int a = heap.Dequeue();
            int b = heap.Dequeue();
            int merged = a + b;
            Console.WriteLine($"{a} + {b} = {merged}");
            mana += merged;
            heap.Enqueue(merged, merged);
        }
        Console.WriteLine($"마나 합계: {mana}");
    }
}
```

합쳐서 생긴 슬라임을 다시 넣어야 하므로 처음에 한 번 정렬해 두는 것으로는 풀 수 없습니다. 새 값이 들어올 때마다 가장 작은 둘이 달라지기 때문입니다. 5가 생긴 뒤에는 4와 5가 가장 작은 둘이고, 9가 생긴 뒤에는 6과 9가 남습니다.

</details>

### 3. 상위 3개 점수만 들고 있기

점수가 하나씩 들어옵니다. 지금까지 들어온 점수 중 **가장 높은 3개**만 남기고 나머지는 버리려고 합니다. 점수를 전부 저장하지 않고, 크기가 3을 넘지 않는 최소 힙 하나로 풀어 보세요. 점수가 들어올 때마다 그때의 3등 점수를 출력하고(3개가 안 되면 출력하지 않습니다), 마지막에 남은 3개를 낮은 것부터 출력합니다.

```text
입력: 70 95 60 88 99 40 91
출력:
60 들어옴, 3등 점수: 60
88 들어옴, 3등 점수: 70
99 들어옴, 3등 점수: 88
40 들어옴, 3등 점수: 88
91 들어옴, 3등 점수: 91
남은 점수: 91 95 99 
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 60, 88, 99, 40, 91 };
        PriorityQueue<int, int> top = new PriorityQueue<int, int>();

        foreach (int s in scores)
        {
            if (top.Count < 3)
            {
                top.Enqueue(s, s);
            }
            else if (s > top.Peek())
            {
                top.Dequeue();
                top.Enqueue(s, s);
            }

            if (top.Count == 3)
            {
                Console.WriteLine($"{s} 들어옴, 3등 점수: {top.Peek()}");
            }
        }

        Console.Write("남은 점수: ");
        while (top.Count > 0)
        {
            Console.Write(top.Dequeue() + " ");
        }
        Console.WriteLine();
    }
}
```

가장 높은 점수들을 남기는데 최대 힙이 아니라 **최소 힙**을 씁니다. 남긴 3개 중 가장 낮은 점수, 곧 3등이 맨 위에 있어야 새 점수와 바로 비교하고 밀어낼 수 있기 때문입니다. 새 점수가 3등보다 높으면 3등을 꺼내고 새 점수를 넣습니다. 40처럼 3등보다 낮은 점수는 힙에 들어가지 않습니다.

</details>

### 4. 치료 순서 정하기

치유사가 파티원을 한 명씩 치료합니다. **체력이 가장 낮은** 파티원부터, 체력이 같으면 **방어력이 낮은** 파티원부터, 그것도 같으면 **번호가 작은** 파티원부터 치료합니다. 19-7의 `OrderHeap`을 고쳐 `HealHeap`을 만들고 치료 순서를 출력하세요.

```text
체력:   40 15 40 15 80
방어력:  5  9  3  9  1
출력: 1 3 2 0 4 
```

<details><summary>정답</summary>

```csharp
using System;

class HealHeap
{
    private int[] hp;
    private int[] defense;
    private int[] data;
    private int count = 0;

    public HealHeap(int[] hp, int[] defense)
    {
        this.hp = hp;
        this.defense = defense;
        data = new int[hp.Length];
    }

    public int Count
    {
        get { return count; }
    }

    // 파티원 a가 파티원 b보다 먼저이면 true
    private bool Before(int a, int b)
    {
        if (hp[a] != hp[b])
        {
            return hp[a] < hp[b];
        }
        if (defense[a] != defense[b])
        {
            return defense[a] < defense[b];
        }
        return a < b;
    }

    private void Swap(int i, int j)
    {
        int temp = data[i];
        data[i] = data[j];
        data[j] = temp;
    }

    public void Push(int member)
    {
        int i = count;
        data[i] = member;
        count++;

        while (i > 0)
        {
            int parent = (i - 1) / 2;
            if (!Before(data[i], data[parent]))
            {
                break;
            }
            Swap(i, parent);
            i = parent;
        }
    }

    public int Pop()
    {
        int top = data[0];
        count--;
        data[0] = data[count];

        int i = 0;
        while (true)
        {
            int left = 2 * i + 1;
            int right = 2 * i + 2;
            int best = i;

            if (left < count && Before(data[left], data[best]))
            {
                best = left;
            }
            if (right < count && Before(data[right], data[best]))
            {
                best = right;
            }
            if (best == i)
            {
                break;
            }
            Swap(i, best);
            i = best;
        }
        return top;
    }
}

class Program
{
    static void Main()
    {
        int[] hp = { 40, 15, 40, 15, 80 };
        int[] defense = { 5, 9, 3, 9, 1 };

        HealHeap heap = new HealHeap(hp, defense);
        for (int member = 0; member < hp.Length; member++)
        {
            heap.Push(member);
        }

        while (heap.Count > 0)
        {
            Console.Write(heap.Pop() + " ");
        }
        Console.WriteLine();
    }
}
```

`OrderHeap`에서 달라진 곳은 필드 이름과 `Before`뿐이고 `Push`와 `Pop`은 그대로입니다. 1번과 3번은 체력 15, 방어력 9로 두 기준이 모두 같아서 마지막 줄 `a < b`가 순서를 정했습니다. 2번과 0번은 체력이 40으로 같고 방어력이 3과 5로 달라 2번이 먼저입니다.

</details>

---

[<< 이전 문서](./18-tree.md) / [다음 문서 >>](./20-binary-search-sort.md)

[상위 문서로 돌아가기](./README.md)
