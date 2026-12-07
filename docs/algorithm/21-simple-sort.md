# Chapter 21 버블·선택·삽입 정렬

## 학습 목표
- 정렬이 필요한 상황을 설명하고, 배열의 두 칸을 맞바꾸는 메서드를 만들 수 있다.
- 버블·선택·삽입 정렬을 각각 구현하고, 단계마다 배열이 어떻게 바뀌는지 출력으로 추적할 수 있다.
- 비교 횟수를 세어 세 정렬을 비교하고, 상황에 맞는 정렬을 고를 수 있다.

## 본문

### 21-1 정렬이 필요한 곳과 두 칸 맞바꾸기

게임이 끝나면 점수가 높은 순서로 랭킹을 보여 줍니다. 턴제 전투에서는 속도가 빠른 캐릭터부터 행동하고, 인벤토리에는 "이름순 정리" 버튼이 있습니다. 모두 값을 정해진 기준에 따라 **순서대로 다시 늘어놓는** 일이고, 이것을 **정렬**이라고 합니다. 작은 값부터 늘어놓으면 **오름차순**, 큰 값부터 늘어놓으면 **내림차순**입니다.

C#에는 정렬 메서드가 이미 들어 있고, Chapter 22에서 그것을 씁니다. 여기서는 정렬 안에서 무슨 일이 일어나는지 이해하려고 정렬을 직접 만듭니다. 세 정렬 모두 바탕이 되는 동작은 하나입니다. 배열의 **두 칸 값을 맞바꾸기**입니다.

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
- `Print`는 21-2부터 21-4까지의 예제에서 배열 상태를 찍는 데 다시 씁니다.

### 21-2 버블 정렬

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

### 21-3 선택 정렬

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

### 21-4 삽입 정렬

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

### 21-5 비교 횟수 세기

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
- 삽입 정렬의 `while`은 비교 한 번마다 `compares++`를 하고, 왼쪽 값이 `key` 이하이면 `break`로 멈춥니다. 21-4의 `while` 조건을 두 줄로 풀어 쓴 것입니다.
- 삽입 정렬은 이미 정렬된 배열이면 칸마다 한 번씩, 7번만 비교합니다. 거꾸로 된 배열에서는 매번 맨 앞까지 밀어야 해서 버블·선택과 같아집니다.

### 21-6 세 정렬 비교와 랭킹 만들기

21-5의 결과를 표로 정리합니다. 세 정렬 모두 칸 수가 2배가 되면 비교가 약 4배로 늘어나는 O(n²)입니다. 칸이 1만 개이면 약 5천만 번을 비교하므로, 큰 데이터에는 Chapter 22의 `List.Sort`처럼 더 빠른 방법을 씁니다.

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
- 21-4와 달라진 곳은 비교식 `entries[j].Score < key.Score` 하나입니다. 왼쪽 사람 점수가 더 **낮으면** 밀어서 높은 점수가 앞으로 옵니다.
- 서연과 하은은 둘 다 1250점입니다. `<`는 같은 점수에서 거짓이므로 밀지 않아, 먼저 있던 서연이 위에 남습니다.

> **Unity에서는** 랭킹 UI나 아이템 목록을 정렬할 때 보통 직접 만든 정렬 대신 Chapter 22의 `List.Sort`를 씁니다. 그래도 정렬을 직접 만들며 익힌 감각은 그대로 쓰입니다. 매 프레임 "가까운 적 순서"로 목록을 다시 정렬하는 게임은 지난 프레임과 순서가 거의 같으므로 삽입 정렬이 특히 빠르고, 정렬을 매 프레임 할지 필요할 때만 할지도 비교 횟수로 판단합니다.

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

21-3에서 바뀐 곳은 `a[i] > a[maxIndex]` 비교식 하나입니다. 오름차순과 내림차순은 비교식 방향 하나로 바뀝니다.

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

---

[<< 이전 문서](./20-flood-fill.md) / [다음 문서 >>](./22-binary-search-sort.md)

[상위 문서로 돌아가기](./README.md)
