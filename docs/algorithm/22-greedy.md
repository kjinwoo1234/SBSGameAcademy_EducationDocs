# Chapter 22 탐욕법

## 학습 목표
- 매 순간 가장 좋아 보이는 것을 고르는 탐욕법이 맞는 답을 내는 경우와 틀린 답을 내는 경우를 구별할 수 있다.
- 작은 입력에서 모든 경우를 해 본 답과 비교해 탐욕법의 반례를 찾을 수 있다.
- 정렬한 뒤 앞에서부터 고르기, 양 끝에서 좁혀 오기, 끝 지점으로 구간 정렬하기로 문제를 풀 수 있다.
- 앞에서 고른 것을 무르거나, 탐욕법이 통하지 않을 때 후보를 모두 시험하는 방법으로 바꿀 수 있다.

## 본문

### 22-1 지금 가장 좋은 것을 고른다

상점 주인이 1280골드를 주화로 내주려고 합니다. 주화는 500골드, 100골드, 50골드, 10골드짜리가 있고, 주화 개수를 가장 적게 쓰고 싶습니다.

사람은 이 문제를 고민 없이 풉니다. 가장 큰 주화를 쓸 수 있는 만큼 쓰고, 남은 금액에 대해 그다음 큰 주화를 쓸 수 있는 만큼 씁니다. 500골드 주화를 한 개 쓸 때마다 금액이 가장 많이 줄어드니, 큰 주화부터 쓰는 것이 개수를 줄이는 길로 보입니다.

이렇게 **매 순간 그때 가장 좋아 보이는 것을 고르고, 한 번 고른 것은 다시 바꾸지 않는 방법**을 **탐욕법**이라고 합니다. 영어로는 greedy라고 부릅니다. Chapter 21의 순열처럼 모든 경우를 만들어 보지 않고 한 번에 한 가지만 고르며 앞으로 나아가므로 매우 빠릅니다.

아래를 실행해 큰 주화부터 쓰면 주화가 몇 개 나오는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] units = { 500, 100, 50, 10 };
        int amount = 1280;
        int total = 0;

        for (int i = 0; i < units.Length; i++)
        {
            int count = amount / units[i];
            amount -= count * units[i];
            total += count;
            Console.WriteLine($"{units[i]}골드 주화 {count}개, 남은 금액 {amount}");
        }

        Console.WriteLine($"주화는 모두 {total}개");
    }
}
```

**예상 출력**

```text
500골드 주화 2개, 남은 금액 280
100골드 주화 2개, 남은 금액 80
50골드 주화 1개, 남은 금액 30
10골드 주화 3개, 남은 금액 0
주화는 모두 8개
```

**코드 해석**
- `units`에는 주화 단위를 큰 것부터 적었습니다. 반복문이 앞에서부터 돌기 때문에 큰 주화를 먼저 씁니다.
- `amount / units[i]`는 정수 나눗셈이므로 그 주화를 쓸 수 있는 최대 개수입니다.
- 반복은 주화 단위의 수인 네 번만 돕니다. 금액이 1280이든 128만이든 반복 횟수는 같습니다.

### 22-2 탐욕법이 틀리는 경우와 반례

탐욕법은 빠르지만 **항상 맞는 답을 내지는 않습니다.** 지금 가장 좋아 보이는 선택이 나중 선택을 나쁘게 만들 수 있기 때문입니다.

다른 왕국에서는 주화가 4골드, 3골드, 1골드짜리라고 합시다. 6골드를 내줄 때 큰 주화부터 쓰면 다음과 같습니다.

```text
큰 주화부터:  4 + 1 + 1   주화 3개
더 좋은 방법: 3 + 3       주화 2개
```

4골드 주화를 먼저 집는 순간 남은 금액이 2골드가 되고, 2골드는 1골드 주화 두 개로만 만들 수 있습니다. 처음 선택이 뒤를 망쳤습니다.

어떤 방법이 틀린 답을 내는 입력 하나를 **반례**라고 합니다. "4, 3, 1골드 주화로 6골드 만들기"는 "큰 주화부터 쓰면 주화 개수가 최소다"라는 생각의 반례입니다. 반례가 하나라도 있으면 그 방법은 그 문제에 쓸 수 없습니다.

반례는 머리로만 찾지 않아도 됩니다. **작은 입력에서 모든 경우를 해 본 답**을 구하는 느리지만 확실한 메서드를 하나 만들고, 탐욕법의 답과 비교하면 됩니다. 모든 경우는 Chapter 05의 갈래가 여럿인 재귀로 만듭니다. `amount`골드를 만드는 최소 개수는 "주화 하나를 쓰고, 남은 금액을 만드는 최소 개수에 1을 더한 값" 가운데 가장 작은 것입니다.

아래를 실행해 두 가지 주화 체계에서 탐욕법의 답과 실제 최소 개수가 어디서 달라지는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int GreedyCount(int[] units, int amount)
    {
        int total = 0;
        for (int i = 0; i < units.Length; i++)
        {
            int count = amount / units[i];
            amount -= count * units[i];
            total += count;
        }
        return total;
    }

    static int BestCount(int[] units, int amount)
    {
        if (amount == 0)
        {
            return 0;
        }

        int best = amount;
        for (int i = 0; i < units.Length; i++)
        {
            if (units[i] <= amount)
            {
                int count = 1 + BestCount(units, amount - units[i]);
                if (count < best)
                {
                    best = count;
                }
            }
        }
        return best;
    }

    static void Compare(int[] units)
    {
        Console.WriteLine($"주화 단위: {string.Join(", ", units)}");
        int wrong = 0;
        for (int amount = 1; amount <= 20; amount++)
        {
            int greedy = GreedyCount(units, amount);
            int best = BestCount(units, amount);
            if (greedy != best)
            {
                Console.WriteLine($"  {amount}골드: 큰 주화부터 {greedy}개, 실제 최소 {best}개");
                wrong++;
            }
        }
        Console.WriteLine($"  1~20골드 가운데 답이 다른 금액 {wrong}개");
    }

    static void Main()
    {
        Compare(new int[] { 5, 2, 1 });
        Compare(new int[] { 4, 3, 1 });
    }
}
```

**예상 출력**

```text
주화 단위: 5, 2, 1
  1~20골드 가운데 답이 다른 금액 0개
주화 단위: 4, 3, 1
  6골드: 큰 주화부터 3개, 실제 최소 2개
  10골드: 큰 주화부터 4개, 실제 최소 3개
  14골드: 큰 주화부터 5개, 실제 최소 4개
  18골드: 큰 주화부터 6개, 실제 최소 5개
  1~20골드 가운데 답이 다른 금액 4개
```

**코드 해석**
- `BestCount`는 쓸 수 있는 주화마다 재귀로 갈라져 모든 경우를 해 봅니다. `best`의 처음 값 `amount`는 1골드 주화만 썼을 때의 개수입니다.
- `BestCount`는 금액이 커지면 갈래가 빠르게 늘어나 느립니다. 그래서 1골드부터 20골드까지 작은 금액만 비교합니다. 반례는 대개 작은 입력에서 이미 나타납니다.
- 5, 2, 1골드 체계에서는 다른 금액이 하나도 없고, 4, 3, 1골드 체계에서는 6골드에서 처음 달라집니다.

비교해서 다른 곳이 없었다고 탐욕법이 맞다고 증명된 것은 아닙니다. 확인한 범위 안에서 반례가 없었다는 뜻입니다. 탐욕법을 믿으려면 **왜 이 선택이 손해가 아닌지**를 말로 설명할 수 있어야 합니다. 22-1의 주화는 큰 주화가 작은 주화의 배수입니다. 100골드 주화 다섯 개를 쓴 답이 있다면 그 다섯 개를 500골드 주화 한 개로 바꿔 개수를 줄일 수 있으므로, 큰 주화를 쓸 수 있는데 안 쓴 답은 최소일 수 없습니다. 4, 3, 1골드 체계에서는 3골드 주화 여러 개를 4골드 주화로 바꿔 줄일 수가 없어서 이 설명이 성립하지 않습니다.

탐욕법으로 문제를 풀 때는 다음 순서를 따릅니다.

| 순서 | 하는 일 |
|---|---|
| 1 | "무엇을 먼저 고를지" 기준을 하나 정한다 |
| 2 | 작은 입력 몇 개를 손이나 모든 경우를 해 보는 코드로 풀어 반례를 찾는다 |
| 3 | 반례가 없으면 그 선택을 다른 선택으로 바꿔도 더 좋아지지 않는 이유를 말로 설명해 본다 |
| 4 | 반례가 나오면 기준을 바꾸거나 탐욕법을 버린다 |

### 22-3 정렬한 뒤 앞에서부터 고르기

탐욕법에서 "가장 좋은 것"을 매번 새로 찾을 필요는 없습니다. 기준에 따라 **한 번 정렬해 두면 앞에서부터 차례로 집는 것**이 곧 가장 좋은 것부터 고르는 일이 됩니다.

800골드로 상점에서 물건을 **가장 많은 가짓수로** 사려고 합니다. 물건마다 하나씩만 살 수 있습니다. 싼 물건부터 사면 됩니다. 정렬은 C# Chapter 07에서 쓴 `Array.Sort`로 합니다.

아래를 실행해 몇 개까지 살 수 있는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] prices = { 450, 120, 300, 80, 700, 200 };
        int gold = 800;

        Array.Sort(prices);

        int count = 0;
        for (int i = 0; i < prices.Length; i++)
        {
            if (prices[i] > gold)
            {
                break;
            }
            gold -= prices[i];
            count++;
            Console.WriteLine($"{prices[i]}골드짜리 구입, 남은 골드 {gold}");
        }

        Console.WriteLine($"살 수 있는 물건은 최대 {count}개");
    }
}
```

**예상 출력**

```text
80골드짜리 구입, 남은 골드 720
120골드짜리 구입, 남은 골드 600
200골드짜리 구입, 남은 골드 400
300골드짜리 구입, 남은 골드 100
살 수 있는 물건은 최대 4개
```

**코드 해석**
- `Array.Sort(prices)` 뒤에는 가격이 80, 120, 200, 300, 450, 700 순서입니다.
- 못 사는 물건을 만나면 `break`로 멈춥니다. 정렬되어 있으므로 그 뒤의 물건은 모두 더 비싸서 살 수 없습니다.

이 선택이 손해가 아닌 이유는 **바꿔치기**로 설명합니다. 어떤 답이 가장 싼 80골드짜리를 사지 않았다고 합시다. 그 답에서 산 물건 하나를 80골드짜리로 바꾸면 개수는 그대로이고 돈은 오히려 남습니다. 그러므로 가장 싼 물건을 사는 답 가운데 가장 좋은 답이 반드시 있습니다. 남은 물건과 남은 골드에 같은 설명을 되풀이하면 끝까지 싼 것부터 사는 답이 가장 좋은 답입니다.

목표가 바뀌면 같은 기준이 틀릴 수 있습니다. 목표가 "가짓수"가 아니라 "남는 골드를 가장 적게"라면, 싼 것부터 사서 100골드를 남긴 위 답은 가장 좋은 답이 아닙니다. 700골드짜리와 80골드짜리를 사면 20골드만 남습니다. 탐욕법이 맞는지는 문제마다 따로 확인합니다.

### 22-4 둘 중 덜 아까운 쪽을 먼저 쓰기

고를 수 있는 것이 둘일 때는 **다른 곳에서 쓸 일이 적은 쪽을 먼저 쓰는 것**이 탐욕법의 기준이 됩니다.

성벽 위에 포탑이 1번부터 6번까지 한 줄로 서 있습니다. 포탑마다 포탄 묶음이 하나씩 있어야 쏠 수 있습니다. 3번과 5번 포탑은 포탄이 떨어졌고, 2번과 4번 포탑은 여분 묶음을 하나씩 더 가지고 있습니다. 포탄은 **바로 옆 포탑**에만 건넬 수 있습니다. 쏠 수 있는 포탑을 가장 많게 하려고 합니다.

```text
포탑 번호   1  2  3  4  5  6
포탄 묶음   1  2  0  2  0  1
```

포탄이 없는 포탑을 번호 순서로 보면서 이웃에게 받는데, 왼쪽 이웃과 오른쪽 이웃 가운데 누구에게 먼저 받을지가 문제입니다.

- 3번이 오른쪽 4번에게 받으면, 5번은 4번에게도 6번에게도 받을 수 없습니다. 쏠 수 있는 포탑은 5대입니다.
- 3번이 왼쪽 2번에게 받으면, 4번의 여분이 남아 5번이 받습니다. 6대 모두 쏠 수 있습니다.

번호 순서로 처리하고 있으므로 `i`번을 볼 때 왼쪽 이웃 `i - 1`번의 여분은 `i`번 말고는 줄 곳이 없습니다. `i - 2`번은 이미 지나갔기 때문입니다. 오른쪽 이웃 `i + 1`번의 여분은 `i + 2`번에게도 줄 수 있습니다. 그래서 **쓸 곳이 더 없는 왼쪽 여분을 먼저** 씁니다.

포탑마다 포탄 묶음의 수를 배열에 적어 두면 상태를 쉽게 다룰 수 있습니다. 처음에 모두 1로 두고, 떨어진 포탑은 1을 빼고, 여분이 있는 포탑은 1을 더합니다. 0이면 받아야 하는 포탑, 2이면 줄 수 있는 포탑입니다.

아래를 실행해 왼쪽부터 받을 때와 오른쪽부터 받을 때의 결과를 비교해 보세요.

```csharp
using System;

class Program
{
    static int CountReady(int n, int[] empty, int[] spare, bool leftFirst)
    {
        int[] ammo = new int[n + 2];
        for (int i = 1; i <= n; i++)
        {
            ammo[i] = 1;
        }
        for (int i = 0; i < empty.Length; i++)
        {
            ammo[empty[i]]--;
        }
        for (int i = 0; i < spare.Length; i++)
        {
            ammo[spare[i]]++;
        }

        for (int i = 1; i <= n; i++)
        {
            if (ammo[i] != 0)
            {
                continue;
            }

            int first = i - 1;
            int second = i + 1;
            if (!leftFirst)
            {
                first = i + 1;
                second = i - 1;
            }

            if (ammo[first] == 2)
            {
                ammo[first]--;
                ammo[i]++;
            }
            else if (ammo[second] == 2)
            {
                ammo[second]--;
                ammo[i]++;
            }
        }

        int ready = 0;
        for (int i = 1; i <= n; i++)
        {
            if (ammo[i] >= 1)
            {
                ready++;
            }
        }
        return ready;
    }

    static void Main()
    {
        int[] empty = { 3, 5 };
        int[] spare = { 2, 4 };

        Console.WriteLine($"왼쪽 이웃부터: {CountReady(6, empty, spare, true)}대");
        Console.WriteLine($"오른쪽 이웃부터: {CountReady(6, empty, spare, false)}대");
    }
}
```

**예상 출력**

```text
왼쪽 이웃부터: 6대
오른쪽 이웃부터: 5대
```

**코드 해석**
- 배열 크기를 `n + 2`로 잡아 0번 칸과 `n + 1`번 칸을 비워 두었습니다. 두 칸의 값은 0이라 여분이 없는 이웃으로 취급되므로, 1번의 왼쪽과 `n`번의 오른쪽을 따로 검사하지 않아도 됩니다.
- 포탄이 떨어졌는데 여분도 있던 포탑은 1에서 1을 빼고 1을 더해 1이 됩니다. 자기 여분을 자기가 쓰고 남에게는 줄 수 없다는 사실이 계산만으로 처리됩니다.
- "오른쪽 이웃부터"는 반례를 보여 주려고 넣은 틀린 기준입니다.

### 22-5 두 줄을 정렬해 짝짓기

카드 대결에서 상대가 낼 카드 다섯 장의 숫자를 미리 알고 있습니다. 내 카드 다섯 장을 상대 카드와 한 장씩 짝지어, 내 숫자가 더 크면 1승입니다. 같으면 승리가 아닙니다. 승수를 가장 많게 하려고 합니다.

센 카드로 약한 카드를 이기면 센 카드가 아깝습니다. **이길 수 있는 가장 약한 카드로 이기는 것**이 좋습니다. 두 줄을 모두 오름차순으로 정렬하면 이 생각을 한 번 훑기로 옮길 수 있습니다.

- 내 가장 약한 카드가 상대의 가장 약한 카드를 이기지 못하면, 이 카드는 상대의 어떤 카드도 이기지 못합니다. 버립니다.
- 이긴다면 그 둘을 짝짓습니다. 상대의 가장 약한 카드를 이기는 데 내 카드 가운데 가장 약한 것을 썼으니 아까울 것이 없습니다.

아래를 실행해 짝이 어떻게 지어지는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] enemy = { 7, 3, 9, 5, 1 };
        int[] mine = { 4, 8, 2, 6, 3 };

        Array.Sort(enemy);
        Array.Sort(mine);

        int wins = 0;
        for (int i = 0; i < mine.Length; i++)
        {
            if (mine[i] > enemy[wins])
            {
                Console.WriteLine($"내 카드 {mine[i]} > 상대 카드 {enemy[wins]}: 승리");
                wins++;
            }
            else
            {
                Console.WriteLine($"내 카드 {mine[i]}: 상대 카드 {enemy[wins]}도 못 이겨서 버림");
            }
        }

        Console.WriteLine($"최대 {wins}승");
    }
}
```

**예상 출력**

```text
내 카드 2 > 상대 카드 1: 승리
내 카드 3: 상대 카드 3도 못 이겨서 버림
내 카드 4 > 상대 카드 3: 승리
내 카드 6 > 상대 카드 5: 승리
내 카드 8 > 상대 카드 7: 승리
최대 4승
```

**코드 해석**
- 정렬 뒤 `enemy`는 1, 3, 5, 7, 9이고 `mine`은 2, 3, 4, 6, 8입니다.
- `wins`는 승수이면서 "다음에 이겨야 할 상대 카드의 위치"입니다. 상대 카드를 약한 것부터 차례로 이기기 때문에 두 값이 항상 같습니다.
- `i`와 `wins`는 둘 다 앞으로만 움직입니다. 정렬을 빼면 반복은 카드 수만큼만 돕니다.
- 두 배열의 길이가 같으므로 마지막 회차 전까지 `wins`는 `enemy.Length`보다 작습니다.

### 22-6 양 끝에서 좁혀 오기

정렬한 배열의 **맨 앞과 맨 뒤에 위치를 하나씩 두고 가운데로 좁혀 오는** 방법도 탐욕법에서 자주 씁니다. 가장 작은 것과 가장 큰 것을 함께 따져야 할 때 씁니다.

광산에서 광석 덩이를 수레로 실어 냅니다. 수레 한 대에는 덩이를 **두 개까지** 실을 수 있고, 무게의 합이 100을 넘으면 안 됩니다. 수레를 가장 적게 쓰려고 합니다.

가장 무거운 덩이부터 생각합니다. 이 덩이는 어차피 수레 한 대가 필요합니다. 남은 자리에 하나를 더 실을 수 있는지는 **가장 가벼운 덩이**와 합쳐 보면 압니다.

- 가장 가벼운 덩이와도 한도를 넘으면 어떤 덩이와도 같이 실을 수 없습니다. 혼자 보냅니다.
- 한도 안이면 둘을 같이 보냅니다. 가장 가벼운 덩이는 누구와도 잘 맞지만, 가장 무거운 덩이와 맞는 덩이는 드뭅니다. 가장 가벼운 덩이를 아껴 두어도 나중에 수레가 줄지 않습니다.

```text
정렬 뒤:  20  30  50  60  70  80  90
          ↑ light               ↑ heavy

20 + 90 = 110  한도 초과 → 90 혼자,  heavy만 왼쪽으로
20 + 80 = 100  가능     → 둘이 함께, light는 오른쪽, heavy는 왼쪽으로
```

아래를 실행해 수레마다 무엇이 실리는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] ores = { 30, 70, 50, 80, 20, 60, 90 };
        int limit = 100;

        Array.Sort(ores);

        int light = 0;
        int heavy = ores.Length - 1;
        int carts = 0;

        while (light <= heavy)
        {
            if (light < heavy && ores[light] + ores[heavy] <= limit)
            {
                Console.WriteLine($"수레 {carts + 1}: {ores[heavy]} + {ores[light]}");
                light++;
            }
            else
            {
                Console.WriteLine($"수레 {carts + 1}: {ores[heavy]}");
            }
            heavy--;
            carts++;
        }

        Console.WriteLine($"수레는 모두 {carts}대");
    }
}
```

**예상 출력**

```text
수레 1: 90
수레 2: 80 + 20
수레 3: 70 + 30
수레 4: 60
수레 5: 50
수레는 모두 5대
```

**코드 해석**
- `heavy`는 회차마다 한 칸 줄어듭니다. 가장 무거운 덩이는 혼자든 둘이든 이번 수레에 반드시 실리기 때문입니다.
- `light`는 같이 실었을 때만 한 칸 늘어납니다.
- `light < heavy`는 덩이가 하나만 남았을 때 자기 자신과 짝짓지 않게 하는 조건입니다.
- 두 위치가 서로 지나치면 모든 덩이를 실은 것이므로 `while (light <= heavy)`로 반복합니다. 정렬을 빼면 반복은 덩이 수 이하로 돕니다.

### 22-7 끝 지점으로 구간 정렬하기

시작과 끝이 있는 **구간** 여러 개 가운데 서로 겹치지 않는 것을 가장 많이 고르는 문제에서는 정렬 기준을 고르는 일이 전부입니다.

레이드 던전이 하나 있고, 여러 팀이 쓰고 싶은 시간을 신청했습니다. 한 번에 한 팀만 들어갈 수 있습니다. 앞 팀이 끝나는 시각에 다음 팀이 바로 시작하는 것은 됩니다. 가장 많은 팀을 받으려고 합니다.

기준으로 떠오르는 것은 세 가지입니다. 둘은 반례가 있습니다.

```text
일찍 시작하는 팀부터 받기
시각   1  2  3  4  5  6  7  8  9  10
A      ■■■■■■■■■■■■■■■■■■■■■■■■■■■■      1시~10시
B         ■■■                            2시~3시
C               ■■■                      4시~5시
→ A를 받으면 B와 C를 못 받는다. 1팀. B와 C를 받으면 2팀.

짧게 쓰는 팀부터 받기
시각   1  2  3  4  5  6  7  8  9
D      ■■■■■■■■■■■■                1시~5시
E               ■■■■■■             4시~6시
F                  ■■■■■■■■■■■■    5시~9시
→ 가장 짧은 E를 받으면 D와 F를 못 받는다. 1팀. D와 F를 받으면 2팀.
```

맞는 기준은 **일찍 끝나는 팀부터 받기**입니다. 가장 일찍 끝나는 팀을 받으면 던전이 가장 빨리 비고, 뒤에 받을 수 있는 시간이 가장 많이 남습니다. 바꿔치기로 설명하면 이렇습니다. 어떤 답의 첫 팀이 가장 일찍 끝나는 팀이 아니라면, 그 첫 팀을 가장 일찍 끝나는 팀으로 바꿔도 뒤의 팀들과 겹치지 않습니다. 더 일찍 끝나기 때문입니다. 팀 수는 그대로이므로 손해가 없습니다.

구간 하나는 시작과 끝 두 값이므로 C# Chapter 15의 `struct`로 묶고, C# Chapter 18의 `List<T>`에 담습니다. 끝 시각 기준 정렬은 Chapter 20에서 쓴 `Sort`와 람다로 합니다. 정렬한 뒤에는 앞에서부터 보면서 **마지막으로 받은 팀의 끝 시각** 하나만 기억하면 됩니다. 시작 시각이 그 값 이상이면 받습니다.

아래를 실행해 일찍 시작하는 순서와 일찍 끝나는 순서의 결과를 비교해 보세요.

```csharp
using System;
using System.Collections.Generic;

struct Slot
{
    public int Start;
    public int End;

    public Slot(int start, int end)
    {
        Start = start;
        End = end;
    }
}

class Program
{
    static int CountPicked(List<Slot> slots, bool show)
    {
        int count = 0;
        int lastEnd = 0;
        for (int i = 0; i < slots.Count; i++)
        {
            if (slots[i].Start >= lastEnd)
            {
                count++;
                lastEnd = slots[i].End;
                if (show)
                {
                    Console.WriteLine($"  {slots[i].Start}시~{slots[i].End}시 받음");
                }
            }
        }
        return count;
    }

    static void Main()
    {
        List<Slot> slots = new List<Slot>
        {
            new Slot(1, 10),
            new Slot(2, 3),
            new Slot(4, 5),
            new Slot(11, 15),
            new Slot(14, 16),
            new Slot(15, 19)
        };

        slots.Sort((a, b) => a.Start.CompareTo(b.Start));
        Console.WriteLine($"일찍 시작하는 순서: {CountPicked(slots, false)}팀");

        slots.Sort((a, b) => a.End.CompareTo(b.End));
        Console.WriteLine("일찍 끝나는 순서:");
        int count = CountPicked(slots, true);
        Console.WriteLine($"  모두 {count}팀");
    }
}
```

**예상 출력**

```text
일찍 시작하는 순서: 3팀
일찍 끝나는 순서:
  2시~3시 받음
  4시~5시 받음
  11시~15시 받음
  15시~19시 받음
  모두 4팀
```

**코드 해석**
- `CountPicked`는 리스트가 이미 정렬되어 있다고 보고 앞에서부터 받을 수 있는 팀을 받습니다. 정렬 기준만 바꿔 같은 메서드를 두 번 부릅니다.
- `slots[i].Start >= lastEnd`에서 `>=`를 쓴 것은 15시에 끝나는 팀 뒤에 15시에 시작하는 팀을 받을 수 있기 때문입니다. 끝과 시작이 같은 것도 겹침으로 치는 문제라면 `>`로 바꿉니다.
- `lastEnd`의 처음 값 0은 어떤 시작 시각보다도 크지 않은 값입니다.

### 22-8 모든 구간을 꿰는 가장 적은 지점

구간 문제의 또 다른 모양은 **모든 구간이 적어도 한 번씩 걸리도록 지점을 가장 적게 찍는 것**입니다. 이것도 끝 지점으로 정렬해서 풉니다.

일직선 복도에 몬스터 무리가 여럿 있고, 무리마다 정해진 구간을 왔다 갔다 순찰합니다. 복도 바닥에 함정을 놓으면 그 위치를 지나는 무리가 모두 걸립니다. 모든 무리가 걸리도록 함정을 가장 적게 놓으려고 합니다.

끝 지점이 가장 앞인 구간을 봅니다. 이 무리를 잡으려면 이 구간 안 어딘가에 함정이 반드시 하나 있어야 합니다. 구간 안에서 **가장 뒤쪽, 곧 끝 지점**에 놓으면 뒤에서 시작하는 다른 구간이 함께 걸릴 가능성이 가장 큽니다. 더 앞에 놓았을 때 걸리는 구간은 끝 지점에 놓아도 모두 걸립니다. 남은 구간들은 끝 지점이 이 구간보다 뒤이므로, 함정보다 앞에서 시작하기만 하면 함정을 지나기 때문입니다.

```text
위치     1  2  3  4  5  6  7  8  9  10 11 12
구간 가  ■■■■■■■■■■                           1~4   → 4에 함정
구간 나           ■■■■                        4~5   4를 지남
구간 다     ■■■■■■■■■■■■■■■■■■■               2~8   4를 지남
구간 라                 ■■■■■■■■■■            6~9   안 걸림 → 9에 함정
```

정렬한 뒤에는 **마지막으로 놓은 함정의 위치** 하나만 기억합니다. 구간의 시작이 그 위치보다 뒤면 걸리지 않은 구간이므로 그 구간의 끝에 새 함정을 놓습니다.

이때 **구간의 끝 지점에 놓인 함정을 밟는 것으로 치는지**를 문제에서 꼭 확인합니다. 위 그림의 구간 나는 4에서 시작합니다. 끝을 밟는 것으로 치면 4에 놓은 함정에 걸리고, 끝에서는 돌아서느라 밟지 않는 것으로 치면 걸리지 않습니다. 끝을 치지 않는 문제에서는 함정을 끝 지점 바로 앞에 놓는다고 생각하면 됩니다. 그러면 시작이 그 끝 지점보다 **작은** 구간만 함께 걸립니다. 코드에서는 비교 연산자 하나가 `<=`에서 `<`로 바뀝니다.

구간 자료가 2차원 배열로 주어질 때가 많습니다. C# Chapter 07의 2차원 배열은 행 단위로 정렬할 수 없으므로, 행마다 `struct`로 옮겨 `List<T>`에 담은 뒤 정렬합니다.

아래를 실행해 끝을 치는 경우와 치지 않는 경우의 함정 수를 비교해 보세요. 위치는 모두 0 이상입니다.

```csharp
using System;
using System.Collections.Generic;

struct Patrol
{
    public int Start;
    public int End;

    public Patrol(int start, int end)
    {
        Start = start;
        End = end;
    }
}

class Program
{
    static int CountTraps(int[,] data, bool edgeCounts)
    {
        List<Patrol> patrols = new List<Patrol>();
        for (int i = 0; i < data.GetLength(0); i++)
        {
            patrols.Add(new Patrol(data[i, 0], data[i, 1]));
        }

        patrols.Sort((a, b) => a.End.CompareTo(b.End));

        int count = 0;
        int trap = -1;
        for (int i = 0; i < patrols.Count; i++)
        {
            bool caught;
            if (edgeCounts)
            {
                caught = patrols[i].Start <= trap;
            }
            else
            {
                caught = patrols[i].Start < trap;
            }

            if (!caught)
            {
                trap = patrols[i].End;
                count++;
            }
        }
        return count;
    }

    static void Main()
    {
        int[,] data =
        {
            { 2, 8 },
            { 10, 12 },
            { 1, 4 },
            { 6, 9 },
            { 4, 5 },
            { 9, 10 }
        };

        Console.WriteLine($"구간 끝에 놓아도 밟는 경우: 함정 {CountTraps(data, true)}개");
        Console.WriteLine($"구간 끝에서는 밟지 않는 경우: 함정 {CountTraps(data, false)}개");
    }
}
```

**예상 출력**

```text
구간 끝에 놓아도 밟는 경우: 함정 3개
구간 끝에서는 밟지 않는 경우: 함정 5개
```

**코드 해석**
- `data.GetLength(0)`은 행의 수, 곧 구간의 수입니다. `data[i, 0]`이 시작, `data[i, 1]`이 끝입니다.
- 끝 지점으로 정렬하면 구간은 1\~4, 4\~5, 2\~8, 6\~9, 9\~10, 10\~12 순서가 됩니다.
- 끝을 치는 경우 함정은 4, 9, 12에 놓입니다. 4\~5 구간은 4에서, 9\~10 구간은 9에서 걸립니다.
- 끝을 치지 않는 경우 `trap`은 "이 값 바로 앞에 함정이 있다"는 뜻입니다. 4\~5, 9\~10, 10\~12 구간은 앞 함정에 걸리지 않아 함정이 두 개 더 필요합니다.
- `trap`의 처음 값 -1은 어떤 구간도 걸리지 않는 위치입니다.

### 22-9 앞에서 고른 것 무르기

탐욕법은 한 번 고른 것을 바꾸지 않는다고 했습니다. 그런데 **더 좋은 것이 나타나면 바로 앞에 고른 것을 무르는** 식으로 살짝 풀어 주면 맞는 답이 나오는 문제가 있습니다. 무를 대상은 항상 가장 최근에 고른 것이므로 Chapter 13의 스택이 잘 맞습니다.

보물 상자에 숫자 일곱 개 `3819274`가 새겨져 있습니다. 이 가운데 세 개를 지우고, 남은 숫자를 **순서를 바꾸지 않고** 이어 읽은 수가 가장 크게 만들어야 상자가 열립니다.

먼저 떠오르는 기준은 "작은 숫자부터 지운다"입니다. 1, 2, 3을 지우면 `8974`가 남습니다. 그런데 3, 8, 1을 지우면 `9274`가 남고 이쪽이 더 큽니다. 수의 크기는 **앞자리**가 정합니다. 뒤에 9가 있다면 그 앞의 8도 지워서 9를 맨 앞으로 보내는 것이 이득입니다.

그래서 기준을 이렇게 바꿉니다. 숫자를 앞에서부터 하나씩 남길 줄에 넣습니다. 넣기 전에, **줄의 마지막 숫자가 새 숫자보다 작으면 그 마지막 숫자를 지웁니다.** 지울 수 있는 횟수가 남아 있는 동안 되풀이합니다.

```text
지울 수 있는 횟수 3

읽은 숫자   한 일                          남길 줄     남은 횟수
3           넣는다                         3           3
8           3 < 8 이므로 3을 지우고 넣는다   8           2
1           넣는다                         8 1         2
9           1, 8을 차례로 지우고 넣는다      9           0
2           횟수가 없다. 넣는다             9 2         0
7           횟수가 없다. 넣는다             9 2 7       0
4           넣는다                         9 2 7 4     0
```

줄의 끝에만 넣고 끝에서만 지우므로 이 줄은 스택입니다. 결과를 앞에서부터 읽어야 하므로 Chapter 13에서 한 것처럼 배열과 개수 변수로 스택을 직접 만듭니다.

숫자가 `8642`처럼 계속 작아지기만 하면 지울 일이 한 번도 생기지 않습니다. 이때는 남은 횟수만큼 **뒤에서** 잘라 냅니다. 앞자리일수록 큰 숫자가 서 있기 때문입니다.

아래를 실행해 두 기준의 결과를 비교해 보세요.

```csharp
using System;

class Program
{
    static string RemoveSmallest(string digits, int k)
    {
        bool[] removed = new bool[digits.Length];
        for (int round = 0; round < k; round++)
        {
            int pick = -1;
            for (int i = 0; i < digits.Length; i++)
            {
                if (!removed[i] && (pick == -1 || digits[i] < digits[pick]))
                {
                    pick = i;
                }
            }
            removed[pick] = true;
        }

        string result = "";
        for (int i = 0; i < digits.Length; i++)
        {
            if (!removed[i])
            {
                result += digits[i];
            }
        }
        return result;
    }

    static string RemoveByUndo(string digits, int k)
    {
        char[] kept = new char[digits.Length];
        int count = 0;

        for (int i = 0; i < digits.Length; i++)
        {
            while (k > 0 && count > 0 && kept[count - 1] < digits[i])
            {
                count--;
                k--;
            }
            kept[count] = digits[i];
            count++;
        }

        count -= k;

        string result = "";
        for (int i = 0; i < count; i++)
        {
            result += kept[i];
        }
        return result;
    }

    static void Main()
    {
        Console.WriteLine($"작은 숫자부터 지우기: {RemoveSmallest("3819274", 3)}");
        Console.WriteLine($"앞 숫자 무르기: {RemoveByUndo("3819274", 3)}");
        Console.WriteLine($"앞 숫자 무르기: {RemoveByUndo("8642", 2)}");
    }
}
```

**예상 출력**

```text
작은 숫자부터 지우기: 8974
앞 숫자 무르기: 9274
앞 숫자 무르기: 86
```

**코드 해석**
- `kept`와 `count`가 스택입니다. `kept[count - 1]`이 맨 위 값이고, `count--`가 꺼내기, `kept[count] = …; count++`가 넣기입니다.
- `'3' < '8'`처럼 숫자 문자끼리 비교하면 문자 코드로 비교됩니다. 숫자 문자의 코드는 `'0'`부터 `'9'`까지 차례로 커지므로 수의 크기 비교와 결과가 같습니다.
- `while`의 세 조건은 "지울 횟수가 남았고, 줄이 비지 않았고, 줄의 마지막이 새 숫자보다 작다"입니다. 하나라도 어긋나면 멈춥니다.
- `count -= k`가 남은 횟수만큼 뒤에서 잘라 내는 줄입니다. `8642`에서는 `k`가 2 그대로 남아 뒤의 두 숫자가 잘립니다.
- 숫자 하나는 줄에 한 번 들어가고 많아야 한 번 지워집니다. `while`이 `for` 안에 있어도 전체 반복은 숫자 수의 두 배를 넘지 않습니다.

### 22-10 탐욕법이 안 통하면 후보를 모두 시험하기

한 문제 안에서도 탐욕법이 통하는 부분과 통하지 않는 부분이 섞여 있을 수 있습니다. 통하는 부분은 탐욕법으로 풀고, 통하지 않는 부분은 **가능한 후보를 모두 계산해 가장 좋은 것을 고릅니다.** 후보가 몇 개 안 되면 이것으로 충분히 빠릅니다.

**자리마다 따로 정해지는 부분**

네 자리 다이얼 자물쇠가 `0000`에 맞춰져 있습니다. 다이얼은 0에서 9까지 있고 둥글게 이어져 있어서, 9에서 한 번 올리면 0이 되고 0에서 한 번 내리면 9가 됩니다. `2907`로 맞추려면 다이얼을 가장 적게 몇 번 돌려야 할까요?

한 자리를 돌리는 일은 다른 자리에 영향을 주지 않습니다. 그러므로 자리마다 올리는 쪽과 내리는 쪽 가운데 **적은 쪽**을 고르면 됩니다. 목표 숫자가 `d`이면 올려서 `d`번, 내려서 `10 - d`번입니다. 칸이 `m`개인 둥근 다이얼이라면 `m - d`번입니다.

아래를 실행해 자리마다 어느 쪽이 적은지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        string target = "2907";
        int total = 0;

        for (int i = 0; i < target.Length; i++)
        {
            int up = target[i] - '0';
            int down = 10 - up;
            int turns = Math.Min(up, down);
            total += turns;
            Console.WriteLine($"{target[i]}: 올리면 {up}번, 내리면 {down}번, 적은 쪽 {turns}번");
        }

        Console.WriteLine($"모두 {total}번");
    }
}
```

**예상 출력**

```text
2: 올리면 2번, 내리면 8번, 적은 쪽 2번
9: 올리면 9번, 내리면 1번, 적은 쪽 1번
0: 올리면 0번, 내리면 10번, 적은 쪽 0번
7: 올리면 7번, 내리면 3번, 적은 쪽 3번
모두 6번
```

**코드 해석**
- `target[i] - '0'`은 문자 코드의 차이입니다. C# Chapter 04에서 본 것처럼 문자는 번호로 저장되므로 `'7' - '0'`은 정수 7입니다. 알파벳이라면 `'C' - 'A'`가 2입니다.
- `Math.Min`은 C# Chapter 04의 것으로 둘 가운데 작은 값을 돌려줍니다.

**탐욕법이 틀리는 부분**

이번에는 움직이는 순서가 문제입니다. 장비 창에 칸이 10개 한 줄로 있고, 양 끝이 이어져 있어 0번 칸에서 왼쪽으로 가면 9번 칸이 됩니다. 커서는 0번 칸에 있습니다. 수리할 장비가 있는 칸을 모두 한 번씩 들러야 할 때 커서를 가장 적게 몇 번 움직여야 할까요?

```text
칸 번호   0  1  2  3  4  5  6  7  8  9
수리      .  X  .  X  .  .  .  .  X  .
          ↑ 커서
```

"가장 가까운 수리 칸부터 간다"는 탐욕법을 써 봅니다. 1번까지 1번, 3번까지 2번을 움직이고, 3번에서 8번까지는 어느 쪽으로 가도 5번이므로 모두 8번입니다. 그런데 왼쪽으로 먼저 가면 8번 칸까지 2번, 되돌아서 0번 칸까지 2번, 이어서 3번 칸까지 3번으로 모두 7번입니다. 가까운 칸부터 가는 방법에는 반례가 있습니다.

가장 좋은 길은 다음 세 가지 모양 가운데 하나입니다. 같은 칸을 두 번 넘게 왔다 갔다 하는 길은 이 셋보다 좋을 수 없습니다.

- 오른쪽으로만 끝까지 갑니다. 칸이 `n`개이면 `n - 1`번입니다.
- 오른쪽으로 `i`번 칸까지 갔다가 되돌아서 0번을 지나 왼쪽으로 갑니다.
- 왼쪽으로 먼저 갔다가 되돌아서 0번을 지나 오른쪽으로 `i`번 칸까지 갑니다.

되돌아서는 이유는 **들를 필요가 없는 칸이 길게 이어진 곳을 건너지 않기 위해서**입니다. `i`번 칸 다음부터 수리할 칸이 없는 곳이 이어지다가 `next`번 칸에서 다시 수리할 칸이 나온다고 합시다. 왼쪽으로는 0번에서 `next`번 칸까지 `n - next`번 움직이면 닿습니다.

```text
칸 번호   0  1  2  3  4  5  6  7  8  9        i = 3, next = 8, n = 10
수리      .  X  .  X  .  .  .  .  X  .
          └─ 오른쪽 i칸 ─┘  건너지 않음  └ 왼쪽 n - next칸 ┘

오른쪽 먼저: i칸 가고, i칸 되돌아오고, 왼쪽으로 n - next칸  →  i × 2 + (n - next)
왼쪽 먼저:   n - next칸 가고, 되돌아오고, 오른쪽으로 i칸    →  (n - next) × 2 + i
```

어느 `i`에서 되돌아서는 것이 좋은지는 미리 알 수 없습니다. 그래서 **모든 `i`를 시험**합니다. `i`는 0부터 `n - 1`까지 `n`가지뿐이므로 전부 계산해도 금방입니다.

아래를 실행해 가까운 칸부터 가는 방법과 모든 `i`를 시험하는 방법의 결과를 비교해 보세요.

```csharp
using System;

class Program
{
    static int NearestFirst(bool[] broken)
    {
        int n = broken.Length;
        bool[] left = new bool[n];
        int remain = 0;
        for (int i = 1; i < n; i++)
        {
            left[i] = broken[i];
            if (broken[i])
            {
                remain++;
            }
        }

        int pos = 0;
        int moves = 0;
        while (remain > 0)
        {
            int right = 1;
            while (!left[(pos + right) % n])
            {
                right++;
            }
            int back = 1;
            while (!left[(pos - back + n) % n])
            {
                back++;
            }

            if (right <= back)
            {
                pos = (pos + right) % n;
                moves += right;
            }
            else
            {
                pos = (pos - back + n) % n;
                moves += back;
            }
            left[pos] = false;
            remain--;
        }
        return moves;
    }

    static int TryAllTurns(bool[] broken)
    {
        int n = broken.Length;
        int best = n - 1;

        for (int i = 0; i < n; i++)
        {
            int next = i + 1;
            while (next < n && !broken[next])
            {
                next++;
            }

            int rightFirst = i * 2 + (n - next);
            int leftFirst = (n - next) * 2 + i;
            best = Math.Min(best, Math.Min(rightFirst, leftFirst));
        }
        return best;
    }

    static void Main()
    {
        bool[] broken = { false, true, false, true, false, false, false, false, true, false };

        Console.WriteLine($"가까운 칸부터: {NearestFirst(broken)}번");
        Console.WriteLine($"되돌아설 곳을 모두 시험: {TryAllTurns(broken)}번");
    }
}
```

**예상 출력**

```text
가까운 칸부터: 8번
되돌아설 곳을 모두 시험: 7번
```

**코드 해석**
- `NearestFirst`는 반례를 보여 주려고 넣은 틀린 방법입니다. `left`는 아직 들르지 않은 수리 칸이고, `(pos + right) % n`과 `(pos - back + n) % n`은 양 끝이 이어진 줄에서 오른쪽과 왼쪽으로 간 칸 번호입니다.
- `TryAllTurns`에서 `best`의 처음 값 `n - 1`은 오른쪽으로만 끝까지 가는 길입니다.
- 안쪽 `while`은 `i`번 칸 다음부터 수리할 필요가 없는 칸을 건너뛰어 `next`를 찾습니다. 뒤쪽에 수리할 칸이 더 없으면 `next`가 `n`이 되고 `n - next`는 0입니다. 이때 `leftFirst`는 오른쪽으로 `i`번 칸까지만 가는 횟수 `i`가 되고, `rightFirst`는 그 두 배라 더 크므로 답에 영향을 주지 않습니다.
- `i`가 3일 때 `next`는 8이고, `leftFirst`는 `(10 - 8) * 2 + 3`으로 7입니다. 이 값이 가장 작습니다.

이 문제 전체가 "자리마다 다이얼 돌리기"와 "커서 옮기기"를 합친 것이라면, 앞부분은 자리마다 적은 쪽을 골라 더하고 뒷부분은 모든 `i`를 시험한 값을 더합니다.

### 22-11 프로그래머스에서 풀어 보기

- 체육복: https://school.programmers.co.kr/learn/courses/30/lessons/42862 22-4의 개수 배열과 "쓸 곳이 더 없는 쪽 이웃에게 먼저 받기"를 씁니다.
- 조이스틱: https://school.programmers.co.kr/learn/courses/30/lessons/42860 22-10의 둥근 다이얼에서 적은 쪽 고르기와 되돌아설 곳을 모두 시험하기를 씁니다.
- 큰 수 만들기: https://school.programmers.co.kr/learn/courses/30/lessons/42883 22-9의 앞에서 고른 것 무르기를 씁니다.
- 요격 시스템: https://school.programmers.co.kr/learn/courses/30/lessons/181188 22-8의 끝 지점으로 정렬해 가장 적은 지점 찍기를 씁니다. 구간의 끝을 치는지부터 확인합니다.
- 숫자 게임: https://school.programmers.co.kr/learn/courses/30/lessons/12987 22-5의 두 줄을 정렬해 짝짓기를 씁니다.

## 연습문제

### 1. 값진 것부터 담기의 반례

배낭에 무게 합 10까지 담을 수 있습니다. 물건마다 무게와 값이 있고, 담은 물건의 값의 합을 가장 크게 하려고 합니다. "값이 큰 물건부터, 들어가면 담는다"는 탐욕법이 틀린 답을 내는 물건 목록을 하나 만들고, 탐욕법의 답과 더 좋은 답을 각각 적어 보세요.

<details><summary>정답</summary>

반례는 여러 가지가 있습니다. 한 가지 예입니다.

| 물건 | 무게 | 값 |
|---|---|---|
| 갑옷 | 10 | 60 |
| 반지 | 5 | 50 |
| 목걸이 | 5 | 40 |

- 값이 큰 것부터 담으면 갑옷을 담고 배낭이 가득 찹니다. 값의 합은 60입니다.
- 반지와 목걸이를 담으면 무게 합이 10이고 값의 합은 90입니다.

값이 가장 큰 물건이 자리를 많이 차지해서 뒤의 선택을 막았습니다. 반례가 있으므로 이 문제에는 "값이 큰 것부터" 기준을 쓸 수 없습니다.

</details>

### 2. 대장간 대기 시간

대장간에 손님 네 명이 왔고 수리에 걸리는 시간은 각각 8분, 3분, 5분, 1분입니다. 대장장이는 한 번에 한 명만 수리합니다. 손님이 **자기 수리가 시작될 때까지 기다린 시간**을 모두 더한 값을, 온 순서대로 수리할 때와 가장 작게 만드는 순서로 수리할 때 각각 출력하세요.

**예상 출력**

```text
온 순서대로: 35분
짧은 수리부터: 14분
```

<details><summary>정답</summary>

앞사람의 수리 시간은 뒤에 선 모든 사람의 대기 시간에 더해집니다. 그러므로 짧은 수리를 앞에 세울수록 합이 작아집니다. 오름차순으로 정렬한 뒤 앞에서부터 처리합니다.

```csharp
using System;

class Program
{
    static int TotalWait(int[] times)
    {
        int total = 0;
        int clock = 0;
        for (int i = 0; i < times.Length; i++)
        {
            total += clock;
            clock += times[i];
        }
        return total;
    }

    static void Main()
    {
        int[] times = { 8, 3, 5, 1 };
        Console.WriteLine($"온 순서대로: {TotalWait(times)}분");

        Array.Sort(times);
        Console.WriteLine($"짧은 수리부터: {TotalWait(times)}분");
    }
}
```

`clock`은 지금 손님의 수리가 시작되는 시각이고, 그 값이 곧 그 손님이 기다린 시간입니다. 이웃한 두 손님 가운데 긴 수리가 앞에 있다면 둘의 자리를 바꿀 때 뒤 손님의 대기 시간이 줄고 다른 손님은 그대로이므로, 긴 수리가 짧은 수리보다 앞에 있는 순서는 가장 좋은 답이 아닙니다.

</details>

### 3. 2인 팀 짜기

용사 여덟 명의 전투력이 `12, 45, 30, 8, 25, 38, 17, 50`입니다. 두 명씩 팀을 짜는데, 두 사람의 전투력 합이 60 이상이어야 던전에 들어갈 수 있습니다. 한 사람은 한 팀에만 들어갑니다. 들어갈 수 있는 팀을 가장 많이 만들고, 팀마다 두 사람의 전투력과 팀 수를 출력하세요.

**예상 출력**

```text
12 + 50
17 + 45
25 + 38
팀은 최대 3개
```

<details><summary>정답</summary>

정렬한 뒤 가장 약한 용사와 가장 강한 용사를 양 끝에서 봅니다. 가장 약한 용사가 가장 강한 용사와 합쳐도 60이 안 되면 누구와도 팀이 될 수 없으므로 뺍니다. 60 이상이면 둘을 팀으로 묶습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] power = { 12, 45, 30, 8, 25, 38, 17, 50 };
        int need = 60;

        Array.Sort(power);

        int weak = 0;
        int strong = power.Length - 1;
        int teams = 0;

        while (weak < strong)
        {
            if (power[weak] + power[strong] >= need)
            {
                Console.WriteLine($"{power[weak]} + {power[strong]}");
                teams++;
                strong--;
            }
            weak++;
        }

        Console.WriteLine($"팀은 최대 {teams}개");
    }
}
```

`weak`는 팀이 되든 빠지든 회차마다 한 칸 움직이고, `strong`은 팀이 되었을 때만 움직입니다. 전투력 8인 용사는 50과 합쳐도 58이라 빠지고, 마지막에 남은 30은 짝이 없습니다.

</details>

### 4. 번개 마법

적 방패병들이 일직선 위에 서 있습니다. 방패병마다 차지하는 폭이 `{왼쪽 끝, 오른쪽 끝}`으로 2차원 배열에 들어 있습니다. 번개 마법은 한 위치에 떨어지고, 그 위치를 폭 안에 품은 방패병을 모두 쓰러뜨립니다. 폭의 양 끝에 떨어져도 쓰러집니다. 모든 방패병을 쓰러뜨리는 데 필요한 번개의 최소 횟수와 떨어뜨릴 위치를 출력하세요. 위치는 모두 0 이상입니다.

```csharp
int[,] data =
{
    { 3, 7 },
    { 1, 4 },
    { 6, 9 },
    { 8, 12 },
    { 2, 5 },
    { 11, 14 }
};
```

**예상 출력**

```text
4 위치에 번개
9 위치에 번개
14 위치에 번개
번개는 최소 3번
```

<details><summary>정답</summary>

오른쪽 끝으로 정렬하고, 마지막 번개 위치보다 왼쪽 끝이 뒤인 방패병을 만날 때마다 그 방패병의 오른쪽 끝에 번개를 떨어뜨립니다. 양 끝에 맞아도 쓰러지므로 왼쪽 끝이 번개 위치와 같으면 이미 쓰러진 것입니다.

```csharp
using System;
using System.Collections.Generic;

struct Shield
{
    public int Left;
    public int Right;

    public Shield(int left, int right)
    {
        Left = left;
        Right = right;
    }
}

class Program
{
    static int CountBolts(int[,] data)
    {
        List<Shield> shields = new List<Shield>();
        for (int i = 0; i < data.GetLength(0); i++)
        {
            shields.Add(new Shield(data[i, 0], data[i, 1]));
        }

        shields.Sort((a, b) => a.Right.CompareTo(b.Right));

        int count = 0;
        int bolt = -1;
        for (int i = 0; i < shields.Count; i++)
        {
            if (shields[i].Left > bolt)
            {
                bolt = shields[i].Right;
                count++;
                Console.WriteLine($"{bolt} 위치에 번개");
            }
        }
        return count;
    }

    static void Main()
    {
        int[,] data =
        {
            { 3, 7 },
            { 1, 4 },
            { 6, 9 },
            { 8, 12 },
            { 2, 5 },
            { 11, 14 }
        };

        Console.WriteLine($"번개는 최소 {CountBolts(data)}번");
    }
}
```

</details>

### 5. 이름 줄이기

영어 소문자로 된 이름에서 글자 `k`개를 지우고, 남은 글자를 순서를 바꾸지 않고 이었을 때 **사전에서 가장 앞에 오는** 이름을 만드는 메서드 `Shorten(string name, int k)`를 작성하세요. `"mbkacfd"`에서 3개, `"abcde"`에서 2개를 지운 결과를 출력하세요.

**예상 출력**

```text
acfd
abc
```

<details><summary>정답</summary>

22-9와 방향만 반대입니다. 사전에서 앞에 오려면 앞자리에 작은 글자가 와야 하므로, 줄의 마지막 글자가 새 글자보다 **크면** 지웁니다.

```csharp
using System;

class Program
{
    static string Shorten(string name, int k)
    {
        char[] kept = new char[name.Length];
        int count = 0;

        for (int i = 0; i < name.Length; i++)
        {
            while (k > 0 && count > 0 && kept[count - 1] > name[i])
            {
                count--;
                k--;
            }
            kept[count] = name[i];
            count++;
        }

        count -= k;

        string result = "";
        for (int i = 0; i < count; i++)
        {
            result += kept[i];
        }
        return result;
    }

    static void Main()
    {
        Console.WriteLine(Shorten("mbkacfd", 3));
        Console.WriteLine(Shorten("abcde", 2));
    }
}
```

`"abcde"`는 글자가 계속 커지기만 해서 지울 일이 생기지 않습니다. 남은 횟수 2만큼 뒤에서 잘라 `abc`가 됩니다.

</details>

---

[<< 이전 문서](./21-permutation-backtracking.md) / [다음 문서 >>](./23-dynamic-programming.md)

[상위 문서로 돌아가기](./README.md)
