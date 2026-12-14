# Chapter 06 버블·선택·삽입 정렬

## 학습 목표
- 정렬이 필요한 상황을 설명하고, 배열의 두 칸을 맞바꾸는 메서드를 만들 수 있다.
- 버블·선택·삽입 정렬을 각각 구현하고, 단계마다 배열이 어떻게 바뀌는지 출력으로 추적할 수 있다.
- 비교 횟수를 세어 세 정렬을 비교하고, 상황에 맞는 정렬을 고를 수 있다.
- 비교하는 줄을 메서드로 빼서 정렬 기준을 바꾸고, 기준이 둘일 때의 비교를 쓸 수 있다.
- 배열의 한 구간만 복사해 정렬하고, 정렬된 배열의 칸 번호를 순위와 개수로 읽을 수 있다.

## 본문

### 06-1 정렬이 필요한 곳과 두 칸 맞바꾸기

게임이 끝나면 점수가 높은 순서로 랭킹을 보여 줍니다. 턴제 전투에서는 속도가 빠른 캐릭터부터 행동하고, 인벤토리에는 "이름순 정리" 버튼이 있습니다. 모두 값을 정해진 기준에 따라 **순서대로 다시 늘어놓는** 일이고, 이것을 **정렬**이라고 합니다. 작은 값부터 늘어놓으면 **오름차순**, 큰 값부터 늘어놓으면 **내림차순**입니다.

C#에는 정렬 메서드가 이미 들어 있고, Chapter 20에서 그것을 씁니다. 여기서는 정렬 안에서 무슨 일이 일어나는지 이해하려고 정렬을 직접 만듭니다. 세 정렬 모두 바탕이 되는 동작은 하나입니다. 배열의 **두 칸 값을 맞바꾸기**입니다.

`a[i] = a[j]; a[j] = a[i];`처럼 바로 대입하면 첫 줄에서 `a[i]`의 원래 값이 지워져 두 칸이 같은 값이 됩니다. 컵 두 개의 음료를 바꿀 때 빈 컵이 하나 더 필요한 것처럼, 원래 값을 잠깐 담아 둘 변수 `temp`를 씁니다. 아래를 실행해 두 칸이 맞바뀌는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Swap(int[] a, int i, int j)
    {
        int temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }

    static void Print(int[] a)
    {
        foreach (int v in a)
        {
            Console.Write(v + " ");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        int[] scores = { 5, 3, 8, 1, 4 };
        Print(scores);

        Swap(scores, 0, 3);
        Print(scores);
    }
}
```

**예상 출력**

```text
5 3 8 1 4 
1 3 8 5 4 
```

**코드 해석**
- `temp`에 `a[i]`를 먼저 담아 두었기 때문에 `a[i] = a[j];`로 덮어써도 원래 값을 잃지 않습니다.
- 배열을 메서드에 넘기면 메서드 안에서 바꾼 칸이 `Main`의 `scores`에도 그대로 보입니다. 정수 변수를 넘길 때와 다른 점입니다.
- `Print`는 06-2부터 06-4까지의 예제에서 배열 상태를 찍는 데 다시 씁니다.

### 06-2 버블 정렬

첫 번째 방법은 **옆 칸끼리만** 비교하는 것입니다. 왼쪽부터 두 칸씩 보면서 왼쪽이 더 크면 맞바꿉니다. 이렇게 배열 끝까지 한 바퀴 돌면 가장 큰 값이 맨 오른쪽까지 밀려가 자리가 확정됩니다. 물속 거품이 위로 떠오르는 모습과 닮았다고 해서 **버블 정렬**이라고 부릅니다.

한 바퀴를 **패스**라고 부르겠습니다. 패스가 끝날 때마다 오른쪽 끝에 확정된 값이 하나씩 늘어나므로, 다음 패스는 확정된 칸 앞까지만 보면 됩니다. 칸이 `n`개이면 패스를 `n - 1`번 돌면 끝납니다. 아래를 실행해 패스마다 큰 값이 오른쪽으로 쌓이는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Swap(int[] a, int i, int j)
    {
        int temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }

    static void Print(int[] a)
    {
        foreach (int v in a)
        {
            Console.Write(v + " ");
        }
        Console.WriteLine();
    }

    static void BubbleSort(int[] a)
    {
        int n = a.Length;
        for (int pass = 0; pass < n - 1; pass++)
        {
            for (int i = 0; i < n - 1 - pass; i++)
            {
                if (a[i] > a[i + 1])
                {
                    Swap(a, i, i + 1);
                }
            }
            Console.Write($"패스 {pass + 1}: ");
            Print(a);
        }
    }

    static void Main()
    {
        int[] scores = { 5, 3, 8, 1, 4 };
        BubbleSort(scores);
    }
}
```

**예상 출력**

```text
패스 1: 3 5 1 4 8 
패스 2: 3 1 4 5 8 
패스 3: 1 3 4 5 8 
패스 4: 1 3 4 5 8 
```

**코드 해석**
- 안쪽 `for`는 `a[i]`와 바로 옆 `a[i + 1]`을 비교합니다. 왼쪽이 크면 `Swap`으로 바꿉니다.
- 안쪽 `for`의 끝이 `n - 1 - pass`인 이유는 오른쪽 끝 `pass`칸이 이미 확정되었기 때문입니다.
- 패스 1에서 8이, 패스 2에서 5가 자리를 잡았습니다. 패스 4에서는 바뀐 것이 없지만 그래도 비교는 합니다.

### 06-3 선택 정렬

두 번째 방법은 사람이 카드를 정리할 때와 비슷합니다. 남은 카드 중 **가장 작은 것을 골라** 맨 앞자리에 놓고, 그다음 남은 카드 중 가장 작은 것을 둘째 자리에 놓습니다. 매번 하나를 골라서 자리를 정한다고 해서 **선택 정렬**이라고 부릅니다.

`k`번째 단계에서는 `k`번 칸부터 끝까지 훑어 가장 작은 값이 있는 칸 번호 `minIndex`를 찾고, `k`번 칸과 맞바꿉니다. 맞바꾸기는 단계마다 한 번뿐입니다. 아래를 실행해 단계마다 앞자리가 하나씩 확정되는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Swap(int[] a, int i, int j)
    {
        int temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }

    static void Print(int[] a)
    {
        foreach (int v in a)
        {
            Console.Write(v + " ");
        }
        Console.WriteLine();
    }

    static void SelectionSort(int[] a)
    {
        int n = a.Length;
        for (int k = 0; k < n - 1; k++)
        {
            int minIndex = k;
            for (int i = k + 1; i < n; i++)
            {
                if (a[i] < a[minIndex])
                {
                    minIndex = i;
                }
            }
            Swap(a, k, minIndex);
            Console.Write($"단계 {k + 1}: ");
            Print(a);
        }
    }

    static void Main()
    {
        int[] scores = { 5, 3, 8, 1, 4 };
        SelectionSort(scores);
    }
}
```

**예상 출력**

```text
단계 1: 1 3 8 5 4 
단계 2: 1 3 8 5 4 
단계 3: 1 3 4 5 8 
단계 4: 1 3 4 5 8 
```

**코드 해석**
- `minIndex = k`로 시작해 `k + 1`번 칸부터 더 작은 값을 만나면 칸 번호를 바꿉니다. 값이 아니라 **칸 번호**를 기억해야 나중에 맞바꿀 수 있습니다.
- 단계 1에서 가장 작은 1이 0번 칸으로 왔습니다. 단계 2에서는 3이 이미 제자리라 자기 자신과 맞바꾸어 변화가 없습니다.
- 맞바꾸기는 단계마다 한 번이지만, 가장 작은 값을 찾는 비교는 남은 칸 수만큼 매번 합니다.

### 06-4 삽입 정렬

세 번째 방법은 카드를 한 장씩 받아 손에 쥘 때의 방법입니다. 손에 든 카드는 늘 정렬되어 있고, 새 카드를 받으면 알맞은 자리를 찾아 **끼워 넣습니다**. 끼워 넣는다고 해서 **삽입 정렬**이라고 부릅니다.

배열에서는 0번 칸 하나를 "이미 정렬된 손"으로 보고 1번 칸부터 시작합니다. 새 카드 값을 `key`에 담아 두고, 왼쪽으로 가면서 `key`보다 큰 값을 한 칸씩 오른쪽으로 밉니다. `key`보다 크지 않은 값을 만나거나 맨 앞에 닿으면 그 바로 뒤 빈자리에 `key`를 넣습니다. 아래를 실행해 단계마다 왼쪽 부분이 정렬된 채로 길어지는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Print(int[] a)
    {
        foreach (int v in a)
        {
            Console.Write(v + " ");
        }
        Console.WriteLine();
    }

    static void InsertionSort(int[] a)
    {
        for (int i = 1; i < a.Length; i++)
        {
            int key = a[i];
            int j = i - 1;

            while (j >= 0 && a[j] > key)
            {
                a[j + 1] = a[j];
                j--;
            }
            a[j + 1] = key;

            Console.Write($"{key} 넣음: ");
            Print(a);
        }
    }

    static void Main()
    {
        int[] scores = { 5, 3, 8, 1, 4 };
        InsertionSort(scores);
    }
}
```

**예상 출력**

```text
3 넣음: 3 5 8 1 4 
8 넣음: 3 5 8 1 4 
1 넣음: 1 3 5 8 4 
4 넣음: 1 3 4 5 8 
```

**코드 해석**
- `key = a[i]`로 새 카드를 먼저 빼 둡니다. 큰 값을 오른쪽으로 밀면 `a[i]` 자리가 덮이기 때문입니다.
- `while (j >= 0 && a[j] > key)`는 "맨 앞을 넘지 않았고 왼쪽 값이 `key`보다 크면" 계속 밉니다. C# Chapter 04의 단락 평가 덕분에 `j`가 `-1`이 되면 `a[j]`를 읽지 않습니다.
- 8을 넣을 때는 왼쪽 5가 8보다 작아 비교 한 번으로 끝났습니다. 이미 거의 정렬된 배열에서 삽입 정렬이 빠른 이유입니다.
- 이 메서드는 `Swap`을 쓰지 않습니다. 맞바꾸는 대신 밀고 마지막에 한 번 넣습니다.

### 06-5 비교 횟수 세기

세 정렬 중 어느 것이 빠를까요? Chapter 02처럼 반복 횟수를 세어 봅시다. 정렬에서 가장 많이 반복하는 일은 두 값을 **비교**하는 것이므로 비교 횟수를 셉니다. 같은 8개 값을 세 가지 모양으로 준비합니다. 뒤섞인 배열, 이미 정렬된 배열, 거꾸로 정렬된 배열입니다.

각 정렬 메서드가 비교 횟수를 돌려주도록 바꾸고, 단계 출력은 뺍니다. 원본이 바뀌지 않도록 `Copy` 메서드로 배열을 복사해서 넘깁니다. 아래를 실행해 세 정렬의 비교 횟수를 확인해 보세요.

```csharp
using System;

class Program
{
    static int[] Copy(int[] a)
    {
        int[] b = new int[a.Length];
        for (int i = 0; i < a.Length; i++)
        {
            b[i] = a[i];
        }
        return b;
    }

    static void Swap(int[] a, int i, int j)
    {
        int temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }

    static int BubbleSort(int[] a)
    {
        int compares = 0;
        for (int pass = 0; pass < a.Length - 1; pass++)
        {
            for (int i = 0; i < a.Length - 1 - pass; i++)
            {
                compares++;
                if (a[i] > a[i + 1])
                {
                    Swap(a, i, i + 1);
                }
            }
        }
        return compares;
    }

    static int SelectionSort(int[] a)
    {
        int compares = 0;
        for (int k = 0; k < a.Length - 1; k++)
        {
            int minIndex = k;
            for (int i = k + 1; i < a.Length; i++)
            {
                compares++;
                if (a[i] < a[minIndex])
                {
                    minIndex = i;
                }
            }
            Swap(a, k, minIndex);
        }
        return compares;
    }

    static int InsertionSort(int[] a)
    {
        int compares = 0;
        for (int i = 1; i < a.Length; i++)
        {
            int key = a[i];
            int j = i - 1;
            while (j >= 0)
            {
                compares++;
                if (a[j] <= key)
                {
                    break;
                }
                a[j + 1] = a[j];
                j--;
            }
            a[j + 1] = key;
        }
        return compares;
    }

    static void Main()
    {
        int[] mixed = { 5, 2, 7, 1, 8, 3, 6, 4 };
        int[] sorted = { 1, 2, 3, 4, 5, 6, 7, 8 };
        int[] reversed = { 8, 7, 6, 5, 4, 3, 2, 1 };

        Console.WriteLine($"뒤섞임: 버블 {BubbleSort(Copy(mixed))}, 선택 {SelectionSort(Copy(mixed))}, 삽입 {InsertionSort(Copy(mixed))}");
        Console.WriteLine($"정렬됨: 버블 {BubbleSort(Copy(sorted))}, 선택 {SelectionSort(Copy(sorted))}, 삽입 {InsertionSort(Copy(sorted))}");
        Console.WriteLine($"거꾸로: 버블 {BubbleSort(Copy(reversed))}, 선택 {SelectionSort(Copy(reversed))}, 삽입 {InsertionSort(Copy(reversed))}");
    }
}
```

**예상 출력**

```text
뒤섞임: 버블 28, 선택 28, 삽입 18
정렬됨: 버블 28, 선택 28, 삽입 7
거꾸로: 버블 28, 선택 28, 삽입 28
```

**코드 해석**
- 버블과 선택은 비교 횟수가 입력 모양과 상관없이 늘 28번입니다. `7 + 6 + 5 + 4 + 3 + 2 + 1`이고, 칸이 `n`개이면 `n × (n - 1) / 2`번입니다.
- 삽입 정렬의 `while`은 비교 한 번마다 `compares++`를 하고, 왼쪽 값이 `key` 이하이면 `break`로 멈춥니다. 06-4의 `while` 조건을 두 줄로 풀어 쓴 것입니다.
- 삽입 정렬은 이미 정렬된 배열이면 칸마다 한 번씩, 7번만 비교합니다. 거꾸로 된 배열에서는 매번 맨 앞까지 밀어야 해서 버블·선택과 같아집니다.

### 06-6 세 정렬 비교와 랭킹 만들기

06-5의 결과를 표로 정리합니다. 세 정렬 모두 칸 수가 2배가 되면 비교가 약 4배로 늘어나는 O(n²)입니다. 칸이 1만 개이면 약 5천만 번을 비교하므로, 큰 데이터에는 Chapter 20의 `List.Sort`처럼 더 빠른 방법을 씁니다.

| 정렬 | 생각 | 비교 횟수 | 이미 거의 정렬된 경우 | 이럴 때 |
|---|---|---|---|---|
| 버블 | 옆 칸끼리 바꿔 큰 값을 뒤로 | 늘 `n(n-1)/2` | 빨라지지 않음 | 원리를 처음 익힐 때 |
| 선택 | 가장 작은 값을 골라 앞으로 | 늘 `n(n-1)/2` | 빨라지지 않음 | 맞바꾸기를 적게 하고 싶을 때 |
| 삽입 | 정렬된 손에 한 장씩 끼우기 | 최소 `n-1`, 최대 `n(n-1)/2` | 매우 빠름 | 거의 정렬된 목록에 몇 개 추가할 때 |

삽입 정렬에는 장점이 하나 더 있습니다. `a[j] > key`일 때만 밀기 때문에 **같은 값끼리는 원래 순서가 그대로** 남습니다. 이런 성질을 **안정 정렬**이라고 합니다. 랭킹에서 점수가 같으면 먼저 기록한 사람이 위에 남는다는 뜻입니다.

이제 랭킹을 만들어 봅시다. 이름과 점수를 함께 다루므로 C# Chapter 09의 클래스로 묶고, 점수가 **높은 순서**가 되도록 비교 방향을 `<`로 바꿉니다. 아래를 실행해 점수가 같은 두 사람이 입력 순서대로 남는지 확인해 보세요.

```csharp
using System;

class ScoreEntry
{
    public string Name;
    public int Score;

    public ScoreEntry(string name, int score)
    {
        Name = name;
        Score = score;
    }
}

class Program
{
    static void SortByScoreDescending(ScoreEntry[] entries)
    {
        for (int i = 1; i < entries.Length; i++)
        {
            ScoreEntry key = entries[i];
            int j = i - 1;

            while (j >= 0 && entries[j].Score < key.Score)
            {
                entries[j + 1] = entries[j];
                j--;
            }
            entries[j + 1] = key;
        }
    }

    static void Main()
    {
        ScoreEntry[] ranking =
        {
            new ScoreEntry("민준", 820),
            new ScoreEntry("서연", 1250),
            new ScoreEntry("도윤", 970),
            new ScoreEntry("하은", 1250),
            new ScoreEntry("지호", 640)
        };

        SortByScoreDescending(ranking);

        for (int i = 0; i < ranking.Length; i++)
        {
            Console.WriteLine($"{i + 1}위 {ranking[i].Name} {ranking[i].Score}");
        }
    }
}
```

**예상 출력**

```text
1위 서연 1250
2위 하은 1250
3위 도윤 970
4위 민준 820
5위 지호 640
```

**코드 해석**
- `ScoreEntry[]`는 클래스 객체를 담은 배열입니다. `entries[j].Score`처럼 점수 필드로 비교합니다.
- 06-4와 달라진 곳은 비교식 `entries[j].Score < key.Score` 하나입니다. 왼쪽 사람 점수가 더 **낮으면** 밀어서 높은 점수가 앞으로 옵니다.
- 서연과 하은은 둘 다 1250점입니다. `<`는 같은 점수에서 거짓이므로 밀지 않아, 먼저 있던 서연이 위에 남습니다.

> **Unity에서는** 랭킹 UI나 아이템 목록을 정렬할 때 보통 직접 만든 정렬 대신 Chapter 20의 `List.Sort`를 씁니다. 그래도 정렬을 직접 만들며 익힌 감각은 그대로 쓰입니다. 매 프레임 "가까운 적 순서"로 목록을 다시 정렬하는 게임은 지난 프레임과 순서가 거의 같으므로 삽입 정렬이 특히 빠르고, 정렬을 매 프레임 할지 필요할 때만 할지도 비교 횟수로 판단합니다.

### 06-7 비교하는 줄만 메서드로 빼기

06-6의 랭킹 정렬과 06-4의 삽입 정렬은 비교식 한 줄만 다릅니다. 정렬 메서드에서 **칸을 옮기는 부분**은 늘 같고, **누가 앞에 와야 하는지 정하는 부분**만 그때그때 달라집니다. 달라지는 부분을 메서드 하나로 빼 두면, 정렬 메서드는 그대로 두고 그 메서드만 고쳐서 순서를 바꿀 수 있습니다.

빼낸 메서드의 이름은 `IsBefore`로 하고, 약속을 하나 정합니다. `IsBefore(a, b)`는 **`a`가 `b`보다 반드시 앞에 와야 할 때만** `true`를 돌려줍니다. 둘의 순서가 상관없으면 `false`입니다. 이렇게 순서를 정하는 약속을 **정렬 기준**이라고 합니다. 아래를 실행해 06-6과 같은 랭킹이 나오는지 확인해 보세요.

```csharp
using System;

class ScoreEntry
{
    public string Name;
    public int Score;

    public ScoreEntry(string name, int score)
    {
        Name = name;
        Score = score;
    }
}

class Program
{
    static bool IsBefore(ScoreEntry a, ScoreEntry b)
    {
        return a.Score > b.Score;
    }

    static void Sort(ScoreEntry[] entries)
    {
        for (int i = 1; i < entries.Length; i++)
        {
            ScoreEntry key = entries[i];
            int j = i - 1;

            while (j >= 0 && IsBefore(key, entries[j]))
            {
                entries[j + 1] = entries[j];
                j--;
            }
            entries[j + 1] = key;
        }
    }

    static void Main()
    {
        ScoreEntry[] ranking =
        {
            new ScoreEntry("민준", 820),
            new ScoreEntry("서연", 1250),
            new ScoreEntry("도윤", 970),
            new ScoreEntry("하은", 1250),
            new ScoreEntry("지호", 640)
        };

        Sort(ranking);

        for (int i = 0; i < ranking.Length; i++)
        {
            Console.WriteLine($"{i + 1}위 {ranking[i].Name} {ranking[i].Score}");
        }
    }
}
```

**예상 출력**

```text
1위 서연 1250
2위 하은 1250
3위 도윤 970
4위 민준 820
5위 지호 640
```

**코드 해석**
- `Sort` 안에는 `Score`라는 낱말이 없습니다. `Sort`는 `IsBefore(key, entries[j])`에게 "새로 넣을 `key`가 왼쪽 사람보다 앞에 와야 하는가"만 묻고, `true`이면 왼쪽 사람을 한 칸 밉니다.
- `IsBefore`는 `a`의 점수가 더 높을 때만 `true`입니다. 점수가 같으면 `false`라서 밀지 않으므로, 서연이 하은보다 위에 남는 안정 정렬이 그대로 지켜집니다.

이제 `Sort`는 건드리지 않고 `IsBefore`의 `return` 한 줄만 바꿔 봅니다. 점수가 **낮은** 사람이 앞에 오도록 부등호 방향을 뒤집습니다.

```csharp
    static bool IsBefore(ScoreEntry a, ScoreEntry b)
    {
        return a.Score < b.Score;
    }
```

```text
1위 지호 640
2위 민준 820
3위 도윤 970
4위 서연 1250
5위 하은 1250
```

점수가 아닌 다른 값으로 줄을 세울 때도 고칠 곳은 `IsBefore` 하나입니다. 비교할 값이 필드가 아니라 계산해서 나오는 값이어도 됩니다. 예를 들어 `return a.Score % 100 < b.Score % 100;`으로 바꾸면 점수의 마지막 두 자리가 작은 순서로 늘어섭니다.

버블 정렬과 선택 정렬도 비교식을 같은 메서드로 바꿀 수 있습니다. 세 정렬에서 `IsBefore`에 넘기는 두 값의 순서는 아래와 같습니다.

| 정렬 | 원래 비교식 | `IsBefore`로 바꾼 식 | 뜻 |
|---|---|---|---|
| 버블 | `a[i] > a[i + 1]` | `IsBefore(a[i + 1], a[i])` | 오른쪽 값이 앞에 와야 하면 맞바꿈 |
| 선택 | `a[i] < a[minIndex]` | `IsBefore(a[i], a[minIndex])` | 지금 칸이 더 앞에 와야 하면 칸 번호를 바꿈 |
| 삽입 | `a[j] > key` | `IsBefore(key, a[j])` | `key`가 왼쪽 값보다 앞에 와야 하면 밂 |

`IsBefore`가 같은 값끼리 `true`를 돌려주면 안 됩니다. 버블 정렬과 삽입 정렬에서 같은 값끼리 자리를 바꾸게 되어 원래 순서가 뒤집힙니다. 그래서 `>=`나 `<=`가 아니라 `>`나 `<`로 씁니다.

### 06-8 기준이 둘일 때

06-7의 랭킹에서 서연과 하은은 점수가 같아 입력 순서대로 남았습니다. 실제 게임 랭킹은 이럴 때 둘째 기준을 둡니다. "점수가 높은 사람이 위, **점수가 같으면** 클리어 시간이 짧은 사람이 위" 같은 식입니다.

기준이 둘이면 `IsBefore`는 이렇게 생각합니다.

1. 첫째 기준의 값이 서로 **다르면** 첫째 기준만으로 답을 정합니다. 둘째 기준은 보지 않습니다.
2. 첫째 기준의 값이 **같을 때만** 둘째 기준으로 답을 정합니다.

기록에 클리어 시간 `Seconds`를 더하고 `IsBefore`를 이 순서대로 씁니다. 아래를 실행해 점수가 같은 사람끼리 시간이 짧은 순서로 서는지 확인해 보세요.

```csharp
using System;

class RunRecord
{
    public string Name;
    public int Score;
    public int Seconds;

    public RunRecord(string name, int score, int seconds)
    {
        Name = name;
        Score = score;
        Seconds = seconds;
    }
}

class Program
{
    static bool IsBefore(RunRecord a, RunRecord b)
    {
        if (a.Score != b.Score)
        {
            return a.Score > b.Score;
        }
        return a.Seconds < b.Seconds;
    }

    static void Sort(RunRecord[] records)
    {
        for (int i = 1; i < records.Length; i++)
        {
            RunRecord key = records[i];
            int j = i - 1;

            while (j >= 0 && IsBefore(key, records[j]))
            {
                records[j + 1] = records[j];
                j--;
            }
            records[j + 1] = key;
        }
    }

    static void Main()
    {
        RunRecord[] ranking =
        {
            new RunRecord("민준", 820, 95),
            new RunRecord("서연", 1250, 130),
            new RunRecord("도윤", 970, 88),
            new RunRecord("하은", 1250, 112),
            new RunRecord("지호", 820, 80)
        };

        Sort(ranking);

        for (int i = 0; i < ranking.Length; i++)
        {
            Console.WriteLine($"{i + 1}위 {ranking[i].Name} {ranking[i].Score}점 {ranking[i].Seconds}초");
        }
    }
}
```

**예상 출력**

```text
1위 하은 1250점 112초
2위 서연 1250점 130초
3위 도윤 970점 88초
4위 지호 820점 80초
5위 민준 820점 95초
```

**코드 해석**
- `Sort`는 06-7과 한 글자도 다르지 않습니다. 타입 이름만 `RunRecord`로 바뀌었습니다.
- `if (a.Score != b.Score)` 안의 `return`은 점수가 다를 때의 답입니다. 이때는 시간이 아무리 짧아도 점수가 낮으면 뒤로 갑니다. 지호는 80초로 가장 빠르지만 820점이라 4위입니다.
- 마지막 `return a.Seconds < b.Seconds;`는 점수가 같을 때만 실행됩니다. 1250점인 두 사람 중 112초인 하은이 130초인 서연보다 위로 갔습니다.

두 기준을 `&&`로 한 줄에 이으면 될 것처럼 보이지만 그렇지 않습니다. `IsBefore`를 아래처럼 바꾸고 실행해 보세요.

```csharp
    static bool IsBefore(RunRecord a, RunRecord b)
    {
        return a.Score > b.Score && a.Seconds < b.Seconds;
    }
```

```text
1위 민준 820점 95초
2위 서연 1250점 130초
3위 도윤 970점 88초
4위 하은 1250점 112초
5위 지호 820점 80초
```

820점인 민준이 1위에 그대로 있습니다. 이 식은 "점수도 높고 시간도 짧을 때만 앞"이라는 뜻이라서, 서연은 민준보다 점수가 높아도 시간이 길어 앞으로 가지 못했습니다. 첫째 기준이 다르면 둘째 기준을 아예 보지 말아야 하므로 `if`로 나누어 씁니다.

기준이 셋이어도 모양은 같습니다. 첫째가 다르면 첫째로 답하고, 같으면 둘째를 보고, 둘째도 같으면 셋째로 답합니다.

### 06-9 배열 일부만 잘라 정렬하기

스테이지 8개에서 얻은 골드가 차례대로 배열에 들어 있습니다. "3번째 스테이지부터 7번째 스테이지까지 중에서 골드가 2번째로 적었던 판은 몇 골드였나"를 알고 싶습니다. 구간 안에서 몇 번째로 작은 값인지는 그 구간을 정렬하면 바로 나옵니다. 정렬된 배열에서는 **칸 번호가 곧 순위**이기 때문입니다.

원본 배열을 그대로 정렬하면 안 됩니다. 정렬하면 스테이지 순서가 사라져서 "3번째부터 7번째까지"가 어디였는지 알 수 없게 됩니다. 그래서 세 단계로 나눕니다.

1. 구간만큼의 새 배열을 만들어 값을 **복사**합니다.
2. 복사한 배열만 정렬합니다.
3. 정렬된 배열에서 원하는 순위의 칸을 읽습니다.

사람은 "3번째", "2번째로"처럼 1부터 세고 배열은 0부터 셉니다. 사람이 말한 번호에서 1을 빼면 칸 번호가 됩니다. 3번째 스테이지는 2번 칸이고, 2번째로 적은 값은 정렬된 배열의 1번 칸입니다. 아래를 실행해 구간이 잘리고 정렬된 뒤에도 원본이 그대로인지 확인해 보세요.

```csharp
using System;

class Program
{
    static int[] Slice(int[] a, int from, int to)
    {
        int[] part = new int[to - from + 1];
        for (int i = 0; i < part.Length; i++)
        {
            part[i] = a[from - 1 + i];
        }
        return part;
    }

    static void InsertionSort(int[] a)
    {
        for (int i = 1; i < a.Length; i++)
        {
            int key = a[i];
            int j = i - 1;

            while (j >= 0 && a[j] > key)
            {
                a[j + 1] = a[j];
                j--;
            }
            a[j + 1] = key;
        }
    }

    static void Print(int[] a)
    {
        foreach (int v in a)
        {
            Console.Write(v + " ");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        int[] gold = { 40, 15, 70, 25, 90, 10, 55, 30 };

        int[] part = Slice(gold, 3, 7);
        Console.Write("잘라 낸 구간: ");
        Print(part);

        InsertionSort(part);
        Console.Write("정렬한 구간: ");
        Print(part);

        int k = 2;
        Console.WriteLine($"{k}번째로 적은 골드: {part[k - 1]}");

        Console.Write("원본: ");
        Print(gold);
    }
}
```

**예상 출력**

```text
잘라 낸 구간: 70 25 90 10 55 
정렬한 구간: 10 25 55 70 90 
2번째로 적은 골드: 25
원본: 40 15 70 25 90 10 55 30 
```

**코드 해석**
- `Slice`의 `from`과 `to`는 사람이 세는 번호입니다. 3번째부터 7번째까지는 `7 - 3 + 1`로 5칸입니다. 끝 번호에서 시작 번호를 빼기만 하면 한 칸이 모자라므로 1을 더합니다.
- `a[from - 1 + i]`에서 `from - 1`이 구간의 첫 칸 번호입니다. `i`가 0, 1, 2로 늘면서 원본의 2번, 3번, 4번 칸을 새 배열의 0번, 1번, 2번 칸에 옮깁니다.
- `InsertionSort`에는 복사한 `part`만 넘겼습니다. `gold`와 `part`는 서로 다른 배열이라 마지막 줄의 원본은 처음 순서 그대로입니다. 같은 `gold`로 다른 구간을 또 물어볼 수 있습니다.
- `part[k - 1]`은 1부터 센 순위를 칸 번호로 바꾼 것입니다.

구간을 잘라 낸 뒤의 정렬은 어떤 정렬이어도 결과가 같습니다. `InsertionSort(part);` 대신 C# Chapter 07의 07-11에서 쓴 `Array.Sort(part);`를 적어도 같은 출력이 나옵니다.

질문이 여러 개일 때는 질문 하나를 2차원 배열의 한 행에 `{ 시작, 끝, 순위 }`로 적어 두고 행마다 같은 세 단계를 되풀이합니다. 행의 수는 C# Chapter 07의 07-17에서 쓴 `GetLength(0)`으로 구합니다. `Main`만 아래로 바꾸고 실행해 보세요.

```csharp
    static void Main()
    {
        int[] gold = { 40, 15, 70, 25, 90, 10, 55, 30 };
        int[,] questions =
        {
            { 3, 7, 2 },
            { 1, 8, 1 },
            { 6, 6, 1 }
        };

        int[] answers = new int[questions.GetLength(0)];
        for (int q = 0; q < questions.GetLength(0); q++)
        {
            int[] part = Slice(gold, questions[q, 0], questions[q, 1]);
            InsertionSort(part);
            answers[q] = part[questions[q, 2] - 1];
        }

        Print(answers);
    }
```

```text
25 10 10 
```

답을 담을 `answers`는 질문 수만큼의 칸으로 만듭니다. 질문마다 `Slice`가 새 배열을 돌려주므로 앞 질문의 정렬이 뒤 질문에 영향을 주지 않습니다. 둘째 질문은 전체 구간에서 가장 적은 10이고, 셋째 질문은 6번째 스테이지 한 칸짜리 구간이라 그 값 10이 그대로 답입니다.

### 06-10 정렬한 배열에서 칸 번호로 개수 읽기

정렬된 배열의 칸 번호는 순위이면서 **개수**이기도 합니다. 큰 값부터 늘어놓은 배열에서 `i`번 칸을 보면, 0번 칸부터 `i`번 칸까지 `i + 1`개의 값이 있고 모두 `a[i]`보다 크거나 같습니다. 그래서 "`a[i]` 이상인 값이 적어도 `i + 1`개 있다"는 것을 세어 보지 않고도 압니다.

이 성질로 풀리는 질문을 하나 봅시다. 던전은 단계가 높을수록 어렵고, 입장 규칙은 이렇습니다.

- `n`단계 던전에는 **레벨이 `n` 이상인 파티원이 `n`명 이상** 있어야 들어갈 수 있습니다.

파티원 6명의 레벨이 `4, 9, 2, 7, 5, 5`일 때 들어갈 수 있는 가장 높은 단계를 구합니다. 단계마다 조건에 맞는 사람을 처음부터 다시 세면 반복문이 두 겹이 됩니다. 레벨을 내림차순으로 정렬해 두면 한 번만 훑으면 됩니다.

| 칸 번호 `i` | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 레벨 | 9 | 7 | 5 | 5 | 4 | 2 |
| 여기까지 사람 수 `i + 1` | 1 | 2 | 3 | 4 | 5 | 6 |
| 레벨이 `i + 1` 이상인가 | 예 | 예 | 예 | 예 | 아니요 | 아니요 |

3번 칸까지 4명이 있고 그중 가장 낮은 레벨이 5입니다. 4명 모두 레벨 4 이상이므로 4단계에 들어갈 수 있습니다. 4번 칸까지는 5명인데 그 칸의 레벨이 4라서 "레벨 5 이상이 5명"이 되지 않습니다. 뒤로 갈수록 레벨은 낮아지고 필요한 사람 수는 늘어나므로, 한 번 "아니요"가 나오면 그 뒤는 볼 필요가 없습니다. 아래를 실행해 표와 같은 곳에서 멈추는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void SortDescending(int[] a)
    {
        for (int i = 1; i < a.Length; i++)
        {
            int key = a[i];
            int j = i - 1;

            while (j >= 0 && a[j] < key)
            {
                a[j + 1] = a[j];
                j--;
            }
            a[j + 1] = key;
        }
    }

    static int MaxTier(int[] levels)
    {
        SortDescending(levels);

        int tier = 0;
        for (int i = 0; i < levels.Length; i++)
        {
            if (levels[i] < i + 1)
            {
                Console.WriteLine($"{i}번 칸 레벨 {levels[i]}: 레벨 {i + 1} 이상이 {i + 1}명이 안 됨, 멈춤");
                break;
            }
            Console.WriteLine($"{i}번 칸 레벨 {levels[i]}: 레벨 {i + 1} 이상이 {i + 1}명 있음");
            tier = i + 1;
        }
        return tier;
    }

    static void Main()
    {
        int[] levels = { 4, 9, 2, 7, 5, 5 };
        int tier = MaxTier(levels);
        Console.WriteLine($"들어갈 수 있는 가장 높은 단계: {tier}");
    }
}
```

**예상 출력**

```text
0번 칸 레벨 9: 레벨 1 이상이 1명 있음
1번 칸 레벨 7: 레벨 2 이상이 2명 있음
2번 칸 레벨 5: 레벨 3 이상이 3명 있음
3번 칸 레벨 5: 레벨 4 이상이 4명 있음
4번 칸 레벨 4: 레벨 5 이상이 5명이 안 됨, 멈춤
들어갈 수 있는 가장 높은 단계: 4
```

**코드 해석**
- `SortDescending`은 06-4의 삽입 정렬에서 비교식을 `a[j] < key`로 바꾼 내림차순 정렬입니다.
- `levels[i] >= i + 1`이면 `i + 1`단계에 들어갈 수 있습니다. 사람 수를 세는 변수가 따로 없습니다. 칸 번호 `i`에 1을 더한 값이 사람 수입니다.
- `tier = i + 1`은 조건을 통과한 가장 마지막 단계를 기억합니다. 0번 칸부터 통과하지 못하면 `tier`는 0으로 남습니다. 모든 파티원의 레벨이 0인 경우가 그렇습니다.
- `MaxTier`는 넘겨받은 `levels`를 직접 정렬합니다. `Main`의 원래 순서를 남겨야 한다면 06-5의 `Copy`로 복사한 배열을 넘깁니다.

### 06-11 프로그래머스에서 풀어 보기

아래 두 문제는 이 장의 내용으로 풀 수 있습니다. 주소로 들어가 문제를 읽고 C#으로 풀어 보세요.

| 문제 | 주소 | 쓰는 생각 |
|---|---|---|
| K번째수 | https://school.programmers.co.kr/learn/courses/30/lessons/42748 | 06-9: 구간을 새 배열로 복사해 정렬하고, 1부터 센 번호에서 1을 빼서 칸을 읽습니다. 질문 여러 개는 2차원 배열의 행으로 돕니다. |
| H-Index | https://school.programmers.co.kr/learn/courses/30/lessons/42747 | 06-10: 내림차순으로 정렬한 뒤 칸 번호에 1을 더한 값을 개수로 읽으며 조건이 깨지는 곳에서 멈춥니다. |

## 연습문제

### 1. 맞바꾸기가 없으면 멈추는 버블 정렬

버블 정렬에서 한 패스 동안 맞바꾸기가 한 번도 없으면 이미 정렬된 것이므로 멈추도록 고치고, 비교 횟수를 출력하세요. 배열은 코드에 `{ 2, 1, 3, 4, 5 }`와 `{ 1, 2, 3, 4, 5 }`로 둡니다. 패스마다 `bool swapped = false;`로 시작하고, 맞바꾸면 `true`로 바꿉니다. 패스가 끝났을 때 `false`이면 `break`로 멈춥니다.

```text
1 2 3 4 5 / 비교 7번
1 2 3 4 5 / 비교 4번
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Swap(int[] a, int i, int j)
    {
        int temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }

    static int BubbleSort(int[] a)
    {
        int compares = 0;
        for (int pass = 0; pass < a.Length - 1; pass++)
        {
            bool swapped = false;
            for (int i = 0; i < a.Length - 1 - pass; i++)
            {
                compares++;
                if (a[i] > a[i + 1])
                {
                    Swap(a, i, i + 1);
                    swapped = true;
                }
            }
            if (!swapped)
            {
                break;
            }
        }
        return compares;
    }

    static void Run(int[] a)
    {
        int compares = BubbleSort(a);
        foreach (int v in a)
        {
            Console.Write(v + " ");
        }
        Console.WriteLine($"/ 비교 {compares}번");
    }

    static void Main()
    {
        Run(new int[] { 2, 1, 3, 4, 5 });
        Run(new int[] { 1, 2, 3, 4, 5 });
    }
}
```

첫 배열은 패스 1에서 4번 비교하며 2와 1을 맞바꾸고, 패스 2에서 3번 비교하는 동안 맞바꾸기가 없어 멈춥니다. 이미 정렬된 배열은 패스 1의 4번 비교만에 멈춥니다.

</details>

### 2. 내림차순 선택 정렬

선택 정렬을 고쳐 **내림차순**으로 정렬하세요. 남은 칸 중 가장 큰 값을 골라 앞자리로 보냅니다. 배열은 코드에 `{ 5, 3, 8, 1, 4 }`로 둡니다. 변수 이름을 `maxIndex`로 바꾸고 비교식 방향을 바꿉니다.

```text
8 5 4 3 1 
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Swap(int[] a, int i, int j)
    {
        int temp = a[i];
        a[i] = a[j];
        a[j] = temp;
    }

    static void SelectionSortDescending(int[] a)
    {
        int n = a.Length;
        for (int k = 0; k < n - 1; k++)
        {
            int maxIndex = k;
            for (int i = k + 1; i < n; i++)
            {
                if (a[i] > a[maxIndex])
                {
                    maxIndex = i;
                }
            }
            Swap(a, k, maxIndex);
        }
    }

    static void Main()
    {
        int[] scores = { 5, 3, 8, 1, 4 };
        SelectionSortDescending(scores);
        foreach (int v in scores)
        {
            Console.Write(v + " ");
        }
        Console.WriteLine();
    }
}
```

06-3에서 바뀐 곳은 `a[i] > a[maxIndex]` 비교식 하나입니다. 오름차순과 내림차순은 비교식 방향 하나로 바뀝니다.

</details>

### 3. 글자 수 순서로 무기 이름 정렬

무기 이름 배열을 **글자 수가 적은 순서**로 삽입 정렬하세요. 글자 수가 같으면 원래 순서를 지켜야 합니다. 배열은 코드에 `{ "sword", "bow", "axe", "shield", "dagger" }`로 둡니다. `string[]`과 `.Length`로 비교합니다. 비교식에 `>=`를 쓰면 같은 길이의 순서가 뒤집히는지도 확인해 보세요.

```text
bow axe sword shield dagger 
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void SortByLength(string[] words)
    {
        for (int i = 1; i < words.Length; i++)
        {
            string key = words[i];
            int j = i - 1;

            while (j >= 0 && words[j].Length > key.Length)
            {
                words[j + 1] = words[j];
                j--;
            }
            words[j + 1] = key;
        }
    }

    static void Main()
    {
        string[] words = { "sword", "bow", "axe", "shield", "dagger" };
        SortByLength(words);
        foreach (string w in words)
        {
            Console.Write(w + " ");
        }
        Console.WriteLine();
    }
}
```

`>`이면 같은 길이에서 멈추므로 `bow`가 `axe`보다 앞에 남는 안정 정렬이 됩니다. `>=`로 바꾸면 같은 길이에서도 밀기 때문에 `axe bow sword dagger shield`가 되어 같은 길이끼리 순서가 뒤집힙니다.

</details>

### 4. 등급과 가격으로 아이템 정렬

상점 아이템을 **등급이 높은 순서**로, 등급이 같으면 **가격이 낮은 순서**로 정렬해 출력하세요. `Item` 클래스에 `Name`, `Grade`, `Price` 필드를 두고, 06-8처럼 `IsBefore`와 삽입 정렬 `Sort`를 만듭니다. 아이템은 코드에 아래 순서로 둡니다. 가죽 장갑(1등급, 120골드), 은 반지(3등급, 900골드), 철 투구(2등급, 450골드), 마법 망토(3등급, 700골드), 나무 방패(1등급, 80골드), 강철 검(2등급, 450골드).

```text
3등급 700골드 마법 망토
3등급 900골드 은 반지
2등급 450골드 철 투구
2등급 450골드 강철 검
1등급 80골드 나무 방패
1등급 120골드 가죽 장갑
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public string Name;
    public int Grade;
    public int Price;

    public Item(string name, int grade, int price)
    {
        Name = name;
        Grade = grade;
        Price = price;
    }
}

class Program
{
    static bool IsBefore(Item a, Item b)
    {
        if (a.Grade != b.Grade)
        {
            return a.Grade > b.Grade;
        }
        return a.Price < b.Price;
    }

    static void Sort(Item[] items)
    {
        for (int i = 1; i < items.Length; i++)
        {
            Item key = items[i];
            int j = i - 1;

            while (j >= 0 && IsBefore(key, items[j]))
            {
                items[j + 1] = items[j];
                j--;
            }
            items[j + 1] = key;
        }
    }

    static void Main()
    {
        Item[] items =
        {
            new Item("가죽 장갑", 1, 120),
            new Item("은 반지", 3, 900),
            new Item("철 투구", 2, 450),
            new Item("마법 망토", 3, 700),
            new Item("나무 방패", 1, 80),
            new Item("강철 검", 2, 450)
        };

        Sort(items);

        foreach (Item item in items)
        {
            Console.WriteLine($"{item.Grade}등급 {item.Price}골드 {item.Name}");
        }
    }
}
```

등급이 다르면 등급만으로 답하고, 같을 때만 가격을 봅니다. 철 투구와 강철 검은 등급과 가격이 모두 같아 `IsBefore`가 어느 쪽으로도 `false`입니다. 삽입 정렬은 이때 밀지 않으므로 먼저 적은 철 투구가 위에 남습니다.

</details>

### 5. 구간에서 k번째로 빠른 랩 타임

레이싱 게임의 랩 타임 8개가 달린 순서대로 `{ 72, 65, 80, 61, 77, 69, 74, 66 }`에 들어 있습니다. `from`번째 랩부터 `to`번째 랩까지 중에서 `k`번째로 빠른(작은) 기록을 돌려주는 메서드 `KthFastest(int[] laps, int from, int to, int k)`를 만드세요. 번호는 모두 1부터 셉니다. `(1, 4, 1)`, `(3, 8, 3)`, `(5, 5, 1)` 순서로 세 번 불러 결과를 한 줄씩 출력합니다. 세 번 모두 같은 `laps`를 넘겨도 답이 맞아야 합니다.

```text
61
69
77
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int KthFastest(int[] laps, int from, int to, int k)
    {
        int[] part = new int[to - from + 1];
        for (int i = 0; i < part.Length; i++)
        {
            part[i] = laps[from - 1 + i];
        }

        for (int i = 1; i < part.Length; i++)
        {
            int key = part[i];
            int j = i - 1;

            while (j >= 0 && part[j] > key)
            {
                part[j + 1] = part[j];
                j--;
            }
            part[j + 1] = key;
        }

        return part[k - 1];
    }

    static void Main()
    {
        int[] laps = { 72, 65, 80, 61, 77, 69, 74, 66 };

        Console.WriteLine(KthFastest(laps, 1, 4, 1));
        Console.WriteLine(KthFastest(laps, 3, 8, 3));
        Console.WriteLine(KthFastest(laps, 5, 5, 1));
    }
}
```

구간을 `part`에 복사해 그것만 정렬하므로 `laps`는 바뀌지 않고, 다음 호출도 달린 순서 그대로의 배열에서 구간을 자릅니다. 3번째부터 8번째까지는 `80 61 77 69 74 66`이고 정렬하면 `61 66 69 74 77 80`이라 3번째는 69입니다. `(5, 5, 1)`은 한 칸짜리 구간이라 그 값 77이 그대로 답입니다.

</details>

---

[<< 이전 문서](./05-recursion.md) / [다음 문서 >>](./07-vector2-struct.md)

[상위 문서로 돌아가기](./README.md)
