# Chapter 11 해시 테이블과 map

## 학습 목표
- 키를 칸 번호로 바꾸는 해시 함수와, 같은 칸에 몰린 키를 연결 리스트로 잇는 해시 테이블의 구조를 그림과 코드로 설명할 수 있다.
- `string` 키와 `int` 값을 담는 해시 테이블 `CountTable`을 직접 만들고, 칸이 차면 늘리는 이유를 설명할 수 있다.
- `Dictionary`로 개수를 세고 같은 키끼리 묶어, 센 결과와 묶은 결과로 문제를 풀 수 있다.

## 본문

### 11-1 이름으로 값을 찾는 데 드는 시간

가방에 든 아이템의 개수를 기억하려고 합니다. 아이템마다 번호가 있다면 배열 하나로 충분합니다. 3번 아이템의 개수는 `counts[3]`으로 바로 읽습니다. 배열은 번호만 알면 그 칸으로 곧장 가므로, 아이템이 몇 종류든 한 번에 읽는 O(1)입니다.

하지만 게임 데이터는 번호보다 이름으로 찾을 때가 많습니다. "포션이 몇 개 있지?"처럼 이름으로 물으면 배열은 곧장 갈 칸을 모릅니다. 이름 배열과 개수 배열을 나란히 두고, 이름 배열을 앞에서부터 하나씩 비교해 자리를 찾아야 합니다.

아래를 실행해 이름 하나를 찾는 데 비교를 몇 번 하는지 세어 보세요.

```csharp
using System;

class Program
{
    static int compareCount;

    static int FindIndex(string[] names, string target)
    {
        for (int i = 0; i < names.Length; i++)
        {
            compareCount++;
            if (names[i] == target)
            {
                return i;
            }
        }
        return -1;
    }

    static void Main()
    {
        string[] names = { "포션", "열쇠", "검", "방패", "활", "화살", "폭탄", "횃불" };
        int[] counts = { 3, 1, 1, 2, 1, 40, 5, 2 };

        string[] targets = { "포션", "횃불", "지도" };
        foreach (string target in targets)
        {
            compareCount = 0;
            int index = FindIndex(names, target);
            if (index >= 0)
            {
                Console.WriteLine($"{target}: {counts[index]}개, 비교 {compareCount}번");
            }
            else
            {
                Console.WriteLine($"{target}: 없음, 비교 {compareCount}번");
            }
        }
    }
}
```

**예상 출력**

```text
포션: 3개, 비교 1번
횃불: 2개, 비교 8번
지도: 없음, 비교 8번
```

**코드 해석**
- `FindIndex`는 `names`를 앞에서부터 보며 `target`과 같은 이름의 자리를 돌려줍니다. 비교할 때마다 `compareCount`를 1 올립니다.
- 맨 앞의 포션은 한 번에 찾았지만 맨 뒤의 횃불은 8번을 비교했습니다. 가방에 없는 지도는 끝까지 다 보고 나서야 없다는 것을 압니다.
- 아이템이 n종류이면 많게는 n번 비교하는 O(n)입니다. 아이템이 1000종류이고 이름으로 찾는 일이 한 프레임에 수백 번 일어난다면 이 비교가 쌓입니다.

이름처럼 번호가 아닌 것으로 값을 찾을 때, 찾는 데 쓰는 것을 **키**라고 하고 키에 짝지어 둔 것을 **값**이라고 합니다. 키와 값을 짝지어 담아 두고 키로 값을 찾는 자료구조를 **map**이라고 부릅니다. 위 프로그램에서는 아이템 이름이 키, 개수가 값입니다.

배열은 번호로 찾을 때만 빠릅니다. 그렇다면 이름을 번호로 바꾸는 계산이 있으면 됩니다. "포션"이라는 이름에서 늘 같은 번호가 계산되어 나온다면, 넣을 때도 그 번호의 칸에 넣고 찾을 때도 그 번호의 칸만 보면 됩니다.

### 11-2 키를 칸 번호로 바꾸는 해시 함수

키를 받아 숫자를 계산해 돌려주는 함수를 **해시 함수**라고 합니다. 해시 함수가 지켜야 할 약속은 하나입니다. **같은 키를 넣으면 언제나 같은 숫자가 나와야 합니다.** 넣을 때 계산한 칸과 찾을 때 계산한 칸이 다르면 넣어 둔 값을 찾을 수 없기 때문입니다.

문자열을 숫자로 바꿀 재료는 글자입니다. C# Chapter 04에서 본 것처럼 문자는 문자 코드라는 번호로 저장되어 있고, `'A'`는 65, `'B'`는 66입니다. 이 장에서 쓸 해시 함수는 글자를 앞에서부터 하나씩 보며 아래 계산을 되풀이합니다.

```text
hash = (hash * 31 + 글자의 문자 코드) % 칸 수
```

칸이 8개일 때 `"AB"`를 손으로 계산하면 이렇습니다.

| 차례 | 글자 | 계산 | `hash` |
|---|---|---|---|
| 시작 | | | 0 |
| 1 | `'A'` 65 | (0 × 31 + 65) % 8 = 65 % 8 | 1 |
| 2 | `'B'` 66 | (1 × 31 + 66) % 8 = 97 % 8 | 1 |

- `% 칸 수`는 결과를 0부터 `칸 수 - 1` 사이로 만듭니다. 칸이 8개이면 0부터 7까지만 나오므로 그대로 배열의 인덱스로 쓸 수 있습니다.
- `hash * 31`은 글자의 순서가 결과에 영향을 주게 합니다. 글자의 문자 코드를 더하기만 하면 `"AB"`와 `"BA"`가 같은 숫자가 됩니다. 앞에서 만든 숫자에 31을 곱한 뒤 다음 글자를 더하면 같은 글자라도 놓인 자리에 따라 결과가 달라집니다.

아래를 실행해 아이템 이름이 몇 번 칸으로 바뀌는지 확인해 보세요. `foreach (char c in key)`는 C# Chapter 07-13에서 배운 문자열 순회입니다.

```csharp
using System;

class Program
{
    static int Hash(string key, int capacity)
    {
        int hash = 0;
        foreach (char c in key)
        {
            hash = (hash * 31 + c) % capacity;
        }
        return hash;
    }

    static void Main()
    {
        Console.WriteLine($"AB -> {Hash("AB", 8)}번 칸, BA -> {Hash("BA", 8)}번 칸");

        string[] names = { "포션", "열쇠", "검", "방패", "활", "화살", "폭탄", "횃불" };
        foreach (string name in names)
        {
            Console.WriteLine($"{name} -> {Hash(name, 8)}번 칸");
        }

        Console.WriteLine($"다시 계산한 방패: {Hash("방패", 8)}번 칸");
        Console.WriteLine($"칸이 16개일 때 방패: {Hash("방패", 16)}번 칸");
    }
}
```

**예상 출력**

```text
AB -> 1번 칸, BA -> 7번 칸
포션 -> 4번 칸
열쇠 -> 4번 칸
검 -> 0번 칸
방패 -> 7번 칸
활 -> 4번 칸
화살 -> 0번 칸
폭탄 -> 7번 칸
횃불 -> 5번 칸
다시 계산한 방패: 7번 칸
칸이 16개일 때 방패: 15번 칸
```

**코드 해석**
- `hash * 31 + c`에서 `char`인 `c`는 문자 코드 숫자로 바뀌어 더해집니다. `"AB"`는 표에서 계산한 대로 1번 칸이 나오고, 글자 순서만 바꾼 `"BA"`는 7번 칸이 나옵니다.
- 방패를 다시 계산해도 7번 칸입니다. 해시 함수 안에는 랜덤이나 시간처럼 실행할 때마다 달라지는 것이 없으므로 같은 키는 늘 같은 칸입니다.
- 칸 수를 16으로 바꾸면 방패는 15번 칸이 됩니다. 칸 번호는 키와 칸 수 두 가지로 정해집니다.
- 포션, 열쇠, 활이 모두 4번 칸입니다. 이름은 얼마든지 많이 만들 수 있지만 칸은 8개뿐이므로, 서로 다른 키가 같은 칸 번호를 받는 일은 피할 수 없습니다. 이것을 **충돌**이라고 합니다.

이름 8개가 0, 4, 5, 7번 네 칸에만 들어갔고 1, 2, 3, 6번 칸은 비어 있습니다. 해시 함수는 키를 여러 칸에 고르게 흩어 놓을수록 좋습니다. 예를 들어 "이름의 글자 수"를 해시 함수로 쓰면 같은 키에 같은 숫자가 나온다는 약속은 지키지만, 두 글자 이름이 전부 2번 칸에 몰립니다.

### 11-3 충돌을 모른 척하면 생기는 일

해시 함수로 얻은 칸 번호에 값을 그대로 넣는 가장 단순한 표를 먼저 만들어 봅니다. 칸 8개짜리 `int` 배열 `slots`에, `Set`은 키의 칸에 값을 넣고 `Get`은 키의 칸에 든 값을 읽습니다.

아래를 실행해 열쇠를 넣기 전과 넣은 뒤의 포션 개수를 비교해 보세요.

```csharp
using System;

class Program
{
    static int[] slots = new int[8];

    static int Hash(string key, int capacity)
    {
        int hash = 0;
        foreach (char c in key)
        {
            hash = (hash * 31 + c) % capacity;
        }
        return hash;
    }

    static void Set(string key, int value)
    {
        slots[Hash(key, slots.Length)] = value;
    }

    static int Get(string key)
    {
        return slots[Hash(key, slots.Length)];
    }

    static void Main()
    {
        Set("포션", 3);
        Set("방패", 2);
        Console.WriteLine($"포션 {Get("포션")}개, 방패 {Get("방패")}개");

        Set("열쇠", 1);
        Console.WriteLine($"열쇠를 넣은 뒤 포션 {Get("포션")}개");
        Console.WriteLine($"넣은 적 없는 활 {Get("활")}개");
    }
}
```

**예상 출력**

```text
포션 3개, 방패 2개
열쇠를 넣은 뒤 포션 1개
넣은 적 없는 활 1개
```

**코드 해석**
- 포션은 4번 칸, 방패는 7번 칸이라 처음에는 둘 다 제대로 읽힙니다. 비교를 한 번도 하지 않고 계산한 칸으로 곧장 갔습니다.
- 열쇠도 4번 칸입니다. `Set("열쇠", 1)`이 4번 칸의 3을 1로 덮어써서 포션이 1개가 되었습니다.
- 활은 넣은 적이 없는데 1개라고 나옵니다. 활도 4번 칸이고, 그 칸에 든 값이 누구의 것인지 표가 모르기 때문입니다.

고쳐야 할 것은 두 가지입니다.

1. 칸에 값만 두면 누구의 값인지 알 수 없습니다. **키도 함께** 넣어 두고, 읽을 때 키가 같은지 확인해야 합니다.
2. 한 칸에 키가 하나만 들어가면 충돌한 키를 둘 곳이 없습니다. **한 칸에 여러 개**를 둘 수 있어야 합니다.

### 11-4 충돌을 연결 리스트로 잇기

한 칸에 몇 개가 몰릴지는 미리 알 수 없습니다. 개수를 미리 정하지 않고 하나씩 이어 붙일 수 있는 자료구조가 Chapter 10의 연결 리스트입니다. 배열의 각 칸을 값이 아니라 **연결 리스트의 첫 노드**로 두고, 같은 칸에 온 키를 그 리스트에 이어 붙입니다. 이 방법을 **체이닝**이라고 합니다.

```text
buckets
[0] ──▶[화살 40 | null]
[1]    null
[2]    null
[3]    null
[4] ──▶[열쇠 1 | ●]──▶[포션 5 | null]
[5]    null
[6]    null
[7] ──▶[방패 2 | null]
```

이렇게 키를 해시 함수로 칸 번호로 바꿔 배열에 담는 자료구조를 **해시 테이블**이라고 하고, 배열의 칸 하나를 **버킷**이라고 합니다. 해시 테이블은 11-1의 map을 만드는 방법 가운데 하나입니다.

노드는 Chapter 10의 `class Node`와 같은 모양에 키를 더한 것입니다. `Key`, `Value`, 다음 노드를 가리키는 `Next`가 있습니다. 해시 테이블 클래스의 이름은 `CountTable`이고, 기능은 넷입니다.

| 메서드 | 하는 일 |
|---|---|
| `Set(키, 값)` | 키가 이미 있으면 값을 바꾸고, 없으면 새로 넣음 |
| `Get(키)` | 키의 값을 돌려줌. 없는 키이면 0 |
| `Contains(키)` | 키가 있으면 `true` |
| `Count()` | 담긴 키의 개수 |

네 기능은 모두 같은 일로 시작합니다. 키의 칸 번호를 계산하고, 그 칸의 리스트를 따라가며 키가 같은 노드를 찾습니다. 이 일을 `FindNode`에 한 번만 적고 나머지가 불러 씁니다.

아래를 실행해 충돌한 포션과 열쇠가 둘 다 살아 있는지 확인해 보세요.

```csharp
using System;

class Node
{
    public string Key;
    public int Value;
    public Node Next;

    public Node(string key, int value)
    {
        Key = key;
        Value = value;
    }
}

class CountTable
{
    Node[] buckets = new Node[8];
    int count;

    static int Hash(string key, int capacity)
    {
        int hash = 0;
        foreach (char c in key)
        {
            hash = (hash * 31 + c) % capacity;
        }
        return hash;
    }

    Node FindNode(string key)
    {
        Node current = buckets[Hash(key, buckets.Length)];
        while (current != null)
        {
            if (current.Key == key)
            {
                return current;
            }
            current = current.Next;
        }
        return null;
    }

    public int Count()
    {
        return count;
    }

    public bool Contains(string key)
    {
        return FindNode(key) != null;
    }

    public int Get(string key)
    {
        Node node = FindNode(key);
        if (node == null)
        {
            return 0;
        }
        return node.Value;
    }

    public void Set(string key, int value)
    {
        Node node = FindNode(key);
        if (node != null)
        {
            node.Value = value;
            return;
        }

        int index = Hash(key, buckets.Length);
        Node newNode = new Node(key, value);
        newNode.Next = buckets[index];
        buckets[index] = newNode;
        count++;
    }

    public void Print()
    {
        for (int i = 0; i < buckets.Length; i++)
        {
            Console.Write($"{i}번 칸:");
            Node current = buckets[i];
            while (current != null)
            {
                Console.Write($" [{current.Key} {current.Value}]");
                current = current.Next;
            }
            Console.WriteLine();
        }
    }
}

class Program
{
    static void Main()
    {
        CountTable bag = new CountTable();
        bag.Set("포션", 3);
        bag.Set("방패", 2);
        bag.Set("열쇠", 1);
        bag.Set("화살", 40);
        bag.Set("포션", 5);
        bag.Print();

        Console.WriteLine($"포션 {bag.Get("포션")}개, 열쇠 {bag.Get("열쇠")}개, 활 {bag.Get("활")}개");
        Console.WriteLine($"활이 있나? {bag.Contains("활")}, 종류 {bag.Count()}가지");
    }
}
```

**예상 출력**

```text
0번 칸: [화살 40]
1번 칸:
2번 칸:
3번 칸:
4번 칸: [열쇠 1] [포션 5]
5번 칸:
6번 칸:
7번 칸: [방패 2]
포션 5개, 열쇠 1개, 활 0개
활이 있나? False, 종류 4가지
```

**코드 해석**
- `Node[] buckets = new Node[8];`은 `Node`를 가리킬 수 있는 칸 8개를 만듭니다. 노드 8개가 만들어지는 것이 아니고, C# Chapter 09-12에서 본 것처럼 모든 칸은 처음에 `null`입니다. `null`인 칸은 빈 리스트입니다.
- `FindNode`는 계산한 칸 하나의 리스트만 따라갑니다. 다른 칸은 보지 않습니다. `current.Key == key`로 키를 확인하므로 같은 칸에 있는 다른 키의 값을 잘못 읽지 않습니다.
- `Set`은 먼저 `FindNode`로 키가 이미 있는지 봅니다. 있으면 그 노드의 `Value`만 바꿉니다. `Set("포션", 5)`가 포션 노드를 하나 더 만들지 않고 3을 5로 바꾼 이유입니다.
- 키가 없으면 새 노드를 그 칸 리스트의 맨 앞에 넣습니다. Chapter 08-3의 「앞에 넣기」 두 줄 그대로이고, `head` 자리에 `buckets[index]`가 있을 뿐입니다. 4번 칸에서 나중에 넣은 열쇠가 포션 앞에 있는 이유입니다.
- 활은 4번 칸의 리스트를 끝까지 따라가도 키가 같은 노드가 없으므로 `FindNode`가 `null`을 돌려주고, `Get`은 0을, `Contains`는 `false`를 돌려줍니다. 11-3의 두 문제가 모두 사라졌습니다.

`Hash` 앞의 `static`은 이 메서드가 객체의 필드를 쓰지 않고 받은 키와 칸 수만으로 계산한다는 뜻입니다. C# Chapter 11에서 배운 정적 메서드입니다.

### 11-5 칸이 차면 늘리기

찾는 데 드는 시간은 칸을 계산하는 시간과 그 칸의 리스트를 따라가는 시간의 합입니다. 칸 계산은 키의 글자 수만큼만 걸리므로, 속도는 **리스트가 얼마나 긴가**에 달려 있습니다. 11-4의 `CountTable`은 칸이 8개로 고정입니다. 여기에 키를 1000개 넣으면 어떻게 될까요?

11-4의 `CountTable`에 가장 긴 리스트의 길이를 세는 `LongestChain`을 넣고, `Program`을 아래처럼 바꿔 실행해 보세요.

```csharp
    public int LongestChain()
    {
        int longest = 0;
        for (int i = 0; i < buckets.Length; i++)
        {
            int length = 0;
            Node current = buckets[i];
            while (current != null)
            {
                length++;
                current = current.Next;
            }
            if (length > longest)
            {
                longest = length;
            }
        }
        return longest;
    }

class Program
{
    static void Main()
    {
        CountTable table = new CountTable();
        for (int i = 1; i <= 1000; i++)
        {
            table.Set("몬스터" + i, i);
            if (i == 8 || i == 100 || i == 1000)
            {
                Console.WriteLine($"키 {table.Count()}개: 가장 긴 줄 {table.LongestChain()}개");
            }
        }
    }
}
```

**예상 출력**

```text
키 8개: 가장 긴 줄 1개
키 100개: 가장 긴 줄 14개
키 1000개: 가장 긴 줄 127개
```

**코드 해석**
- 키가 8개일 때는 리스트가 모두 1개 이하였습니다. 키가 1000개가 되자 가장 긴 리스트가 127개입니다. 칸이 8개뿐이니 한 칸에 평균 125개가 들어갈 수밖에 없습니다.
- 리스트가 이렇게 길어지면 키 하나를 찾을 때마다 노드 100여 개를 따라가야 합니다. 11-1의 배열 훑기보다 8배쯤 나을 뿐, 키가 늘어나는 만큼 느려지는 O(n)입니다.

리스트를 짧게 유지하려면 키가 늘어날 때 칸도 늘려야 합니다. 규칙은 Chapter 07의 동적 배열과 같습니다. **키의 개수가 칸 수보다 많아지면 칸을 두 배로 늘립니다.** 그러면 한 칸에 평균 1개 이하만 들어 있게 됩니다.

늘릴 때 주의할 점이 하나 있습니다. 동적 배열은 옛 배열의 값을 새 배열의 같은 자리로 옮기면 됐지만, 해시 테이블은 그럴 수 없습니다. 칸 번호는 `% 칸 수`로 정해지므로 칸 수가 바뀌면 같은 키의 칸 번호도 바뀝니다. 11-2에서 방패가 칸 8개일 때는 7번, 16개일 때는 15번이었습니다. 그래서 **모든 노드의 칸 번호를 새 칸 수로 다시 계산해** 새 배열에 넣어야 합니다.

아래가 `Resize`를 넣어 완성한 `CountTable`입니다. 실행해 9번째 키를 넣을 때 칸이 늘어나는 모습을 확인해 보세요.

```csharp
using System;

class Node
{
    public string Key;
    public int Value;
    public Node Next;

    public Node(string key, int value)
    {
        Key = key;
        Value = value;
    }
}

class CountTable
{
    Node[] buckets = new Node[8];
    int count;

    static int Hash(string key, int capacity)
    {
        int hash = 0;
        foreach (char c in key)
        {
            hash = (hash * 31 + c) % capacity;
        }
        return hash;
    }

    Node FindNode(string key)
    {
        Node current = buckets[Hash(key, buckets.Length)];
        while (current != null)
        {
            if (current.Key == key)
            {
                return current;
            }
            current = current.Next;
        }
        return null;
    }

    public int Count()
    {
        return count;
    }

    public bool Contains(string key)
    {
        return FindNode(key) != null;
    }

    public int Get(string key)
    {
        Node node = FindNode(key);
        if (node == null)
        {
            return 0;
        }
        return node.Value;
    }

    public void Set(string key, int value)
    {
        Node node = FindNode(key);
        if (node != null)
        {
            node.Value = value;
            return;
        }

        int index = Hash(key, buckets.Length);
        Node newNode = new Node(key, value);
        newNode.Next = buckets[index];
        buckets[index] = newNode;
        count++;

        if (count > buckets.Length)
        {
            Resize();
        }
    }

    void Resize()
    {
        Node[] old = buckets;
        buckets = new Node[old.Length * 2];

        for (int i = 0; i < old.Length; i++)
        {
            Node current = old[i];
            while (current != null)
            {
                Node next = current.Next;
                int index = Hash(current.Key, buckets.Length);
                current.Next = buckets[index];
                buckets[index] = current;
                current = next;
            }
        }
    }

    public int Capacity()
    {
        return buckets.Length;
    }

    public int LongestChain()
    {
        int longest = 0;
        for (int i = 0; i < buckets.Length; i++)
        {
            int length = 0;
            Node current = buckets[i];
            while (current != null)
            {
                length++;
                current = current.Next;
            }
            if (length > longest)
            {
                longest = length;
            }
        }
        return longest;
    }

    public void Print()
    {
        for (int i = 0; i < buckets.Length; i++)
        {
            Console.Write($"{i}번 칸:");
            Node current = buckets[i];
            while (current != null)
            {
                Console.Write($" [{current.Key} {current.Value}]");
                current = current.Next;
            }
            Console.WriteLine();
        }
    }
}

class Program
{
    static void Main()
    {
        CountTable bag = new CountTable();
        string[] names = { "포션", "열쇠", "검", "방패", "활", "화살", "폭탄", "횃불", "반지" };
        for (int i = 0; i < names.Length; i++)
        {
            bag.Set(names[i], i + 1);
            if (i == 7)
            {
                Console.WriteLine($"키 {bag.Count()}개, 칸 {bag.Capacity()}개");
                bag.Print();
            }
        }
        Console.WriteLine($"키 {bag.Count()}개, 칸 {bag.Capacity()}개");
        bag.Print();

        CountTable table = new CountTable();
        for (int i = 1; i <= 1000; i++)
        {
            table.Set("몬스터" + i, i);
            if (i == 8 || i == 100 || i == 1000)
            {
                Console.WriteLine($"키 {table.Count()}개: 칸 {table.Capacity()}개, 가장 긴 줄 {table.LongestChain()}개");
            }
        }
        Console.WriteLine($"몬스터777의 값: {table.Get("몬스터777")}");
    }
}
```

**예상 출력**

```text
키 8개, 칸 8개
0번 칸: [화살 6] [검 3]
1번 칸:
2번 칸:
3번 칸:
4번 칸: [활 5] [열쇠 2] [포션 1]
5번 칸: [횃불 8]
6번 칸:
7번 칸: [폭탄 7] [방패 4]
키 9개, 칸 16개
0번 칸: [검 3] [화살 6]
1번 칸:
2번 칸:
3번 칸:
4번 칸:
5번 칸: [횃불 8]
6번 칸:
7번 칸: [폭탄 7]
8번 칸: [반지 9]
9번 칸:
10번 칸:
11번 칸:
12번 칸: [포션 1] [열쇠 2] [활 5]
13번 칸:
14번 칸:
15번 칸: [방패 4]
키 8개: 칸 8개, 가장 긴 줄 1개
키 100개: 칸 128개, 가장 긴 줄 3개
키 1000개: 칸 1024개, 가장 긴 줄 6개
몬스터777의 값: 777
```

**코드 해석**
- `Set`의 끝에서 `count > buckets.Length`이면 `Resize`를 부릅니다. 8번째 키까지는 칸이 8개이고, 9번째 키 반지를 넣자 칸이 16개가 되었습니다.
- `Resize`는 옛 배열을 `old`에 잡아 두고 두 배 크기의 새 배열을 만든 뒤, 옛 배열의 모든 칸의 모든 노드를 따라가며 새 칸 번호를 계산해 새 배열 리스트의 앞에 넣습니다. 노드를 새로 만들지 않고 `Next`만 바꿔 다시 잇습니다.
- `Node next = current.Next;`로 다음 노드를 먼저 기억해 둡니다. `current.Next`를 새 칸의 리스트로 바꾸고 나면 옛 리스트의 다음 노드로 갈 길이 없어지기 때문입니다.
- 칸이 16개가 되자 7번 칸에 함께 있던 폭탄과 방패가 7번과 15번으로 갈라졌습니다. 포션, 열쇠, 활은 16칸에서도 같은 12번입니다. 칸을 늘리면 충돌이 줄어들 뿐 없어지지는 않습니다. 그래서 체이닝은 칸을 늘린 뒤에도 필요합니다.
- 키 1000개를 넣었을 때 칸은 1024개, 가장 긴 리스트는 6개입니다. 칸이 8개로 고정일 때의 127개와 비교해 보세요. 키가 아무리 늘어도 한 번 찾을 때 따라가는 노드는 몇 개뿐입니다.

`Resize` 한 번은 모든 노드를 옮기므로 O(n)입니다. 하지만 Chapter 07-4에서 따진 것처럼 두 배씩 늘리면 늘리는 일은 가끔만 일어납니다. 해시 테이블의 넣기, 찾기는 평균 O(1)입니다. "평균"이라는 말이 붙는 이유는 운 나쁘게 키가 한 칸에 몰리면 그 칸의 리스트를 다 따라가야 하기 때문입니다.

| | 이름 배열 훑기 | 해시 테이블 |
|---|---|---|
| 키로 값 찾기 | O(n) | 평균 O(1) |
| 새 키 넣기 | 있는지 확인하는 데 O(n) | 평균 O(1) |
| 넣은 순서대로 보기 | 됨 | 안 됨. 칸 번호 순서로 놓임 |

마지막 줄이 빠르게 찾는 대신 내주는 것입니다. 위 출력에서 `Print`가 보여 준 순서는 넣은 순서가 아니라 칸 번호 순서이고, 칸이 늘어나면 그 순서마저 바뀝니다.

### 11-6 직접 만든 것과 `Dictionary` 비교

C# Chapter 20-10의 `Dictionary<TKey, TValue>`가 바로 해시 테이블로 만든 map입니다. `CountTable`은 키가 `string`, 값이 `int`로 고정이지만 `Dictionary`는 C# Chapter 18의 제네릭으로 키와 값의 타입을 고를 수 있습니다.

| `CountTable` | `Dictionary<string, int>` |
|---|---|
| `table.Set("포션", 3)` | `dict["포션"] = 3` |
| `table.Get("포션")` | `dict.TryGetValue("포션", out int count)` |
| `table.Contains("포션")` | `dict.ContainsKey("포션")` |
| `table.Count()` | `dict.Count` |

`Get`과 짝이 되는 것이 인덱서 `dict["포션"]`이 아니라 `TryGetValue`인 점을 눈여겨보세요. `CountTable`의 `Get`은 없는 키에 0을 돌려주지만, `dict["활"]`처럼 없는 키를 인덱서로 읽으면 C# Chapter 20-11에서 본 `KeyNotFoundException`이 납니다. `TryGetValue`는 없는 키일 때 `out` 변수에 `int`의 기본값 0을 담아 주므로 `Get`과 같은 결과가 됩니다.

아래는 11-4의 `Main`을 `Dictionary`로 옮기고, 키를 100개 넣는 동안 `Dictionary` 안의 칸 수가 어떻게 바뀌는지 출력하는 프로그램입니다. `EnsureCapacity(0)`은 지금 마련되어 있는 칸 수를 돌려줍니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> bag = new Dictionary<string, int>();
        bag["포션"] = 3;
        bag["방패"] = 2;
        bag["열쇠"] = 1;
        bag["화살"] = 40;
        bag["포션"] = 5;

        bag.TryGetValue("포션", out int potion);
        bag.TryGetValue("활", out int bow);
        Console.WriteLine($"포션 {potion}개, 활 {bow}개");
        Console.WriteLine($"활이 있나? {bag.ContainsKey("활")}, 종류 {bag.Count}가지");

        Dictionary<string, int> table = new Dictionary<string, int>();
        int lastCapacity = 0;
        for (int i = 1; i <= 100; i++)
        {
            table["몬스터" + i] = i;
            int capacity = table.EnsureCapacity(0);
            if (capacity != lastCapacity)
            {
                Console.WriteLine($"키 {table.Count}개일 때 칸 {capacity}개");
                lastCapacity = capacity;
            }
        }
    }
}
```

**예상 출력**

```text
포션 5개, 활 0개
활이 있나? False, 종류 4가지
키 1개일 때 칸 3개
키 4개일 때 칸 7개
키 8개일 때 칸 17개
키 18개일 때 칸 37개
키 38개일 때 칸 89개
키 90개일 때 칸 197개
```

**코드 해석**
- 앞의 두 줄은 11-4의 `CountTable`이 낸 결과와 같습니다. `bag["포션"] = 5;`는 `Set`처럼 있던 키의 값을 바꿉니다.
- `Dictionary`도 키가 칸 수보다 많아질 때 칸을 늘립니다. 3, 7, 17, 37, 89, 197로 매번 두 배 남짓 커집니다. 정확히 두 배가 아닌 까닭은 `Dictionary`가 칸 수로 소수를 고르기 때문이고, 두 배쯤씩 늘려 늘리는 횟수를 줄인다는 원리는 `CountTable`과 같습니다.

`Dictionary`는 키의 칸 번호를 정할 때 우리가 만든 `Hash` 대신, 모든 C# 타입이 가지고 있는 `GetHashCode()` 메서드를 불러 얻은 숫자를 씁니다. 그래서 `string`뿐 아니라 `int`나 `struct`도 키가 될 수 있습니다. 칸을 찾은 뒤에는 `CountTable`이 `current.Key == key`로 확인하듯 키가 정말 같은지 `Equals`로 확인합니다.

C# Chapter 20-13에서 `Dictionary`를 `foreach`로 돌 때 나오는 순서는 약속되어 있지 않다고 배웠습니다. 그 이유가 11-5의 표 마지막 줄입니다. 해시 테이블에서 키가 놓이는 자리는 넣은 순서가 아니라 해시 함수가 정합니다. 순서가 필요하면 키를 리스트에 옮겨 담아 정렬해야 합니다.

### 11-7 개수 세기

map이 가장 자주 하는 일은 **종류별로 개수 세기**입니다. 전리품 목록에서 아이템마다 몇 개를 주웠는지, 채팅 기록에서 누가 몇 번 말했는지, 한 판에서 어느 몬스터를 몇 마리 잡았는지가 모두 같은 일입니다. 종류가 몇 가지인지, 이름이 무엇인지 미리 몰라도 됩니다. 처음 보는 키는 0에서 시작해 1을 더하고, 본 적 있는 키는 지금 값에 1을 더합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] drops = { "뼛조각", "가죽", "뼛조각", "마석", "가죽", "뼛조각", "깃털", "뼛조각" };

        Dictionary<string, int> counts = new Dictionary<string, int>();
        foreach (string item in drops)
        {
            counts.TryGetValue(item, out int count);
            counts[item] = count + 1;
        }

        foreach (KeyValuePair<string, int> pair in counts)
        {
            Console.WriteLine($"{pair.Key}: {pair.Value}개");
        }
        Console.WriteLine($"종류 {counts.Count}가지, 주운 것 {drops.Length}개");
    }
}
```

**예상 출력**

```text
뼛조각: 4개
가죽: 2개
마석: 1개
깃털: 1개
종류 4가지, 주운 것 8개
```

**코드 해석**
- `counts.TryGetValue(item, out int count);`는 `item`이 있으면 지금 개수를, 없으면 0을 `count`에 담습니다. 그다음 줄이 `count + 1`을 넣으므로 처음 본 아이템은 1, 본 적 있는 아이템은 하나 늘어난 값이 됩니다. C# Chapter 20-12에서 본 방법입니다.
- 전리품 8개를 한 번씩만 보았습니다. 볼 때마다 `Dictionary`에서 찾고 넣는 일이 평균 O(1)이므로 전체가 O(n)입니다. 이름 배열을 훑어 세었다면 전리품 하나마다 지금까지 나온 종류를 다 비교해야 합니다.
- `foreach`로 쌍을 꺼내면 `pair.Key`가 아이템 이름, `pair.Value`가 개수입니다.

센 결과는 그것만으로 답이 되기도 하지만, 다른 계산의 재료가 될 때가 더 많습니다. 용병단에서 파티를 짜는 방법의 수를 세어 봅니다. 규칙은 둘입니다.

- 같은 직업은 한 명까지만 데려갈 수 있습니다.
- 적어도 한 명은 데려가야 합니다.

후보가 전사 가람, 마법사 나리 두 명이면 파티는 「가람」, 「나리」, 「가람과 나리」 세 가지입니다. 후보가 늘어나면 하나씩 적어서 셀 수 없으므로 직업별로 나누어 생각합니다.

- 전사 후보가 3명이면 전사 자리를 정하는 방법은 4가지입니다. 세 명 가운데 한 명을 고르는 3가지에 **전사를 데려가지 않는** 1가지를 더한 것입니다.
- 직업마다 `후보 수 + 1`가지가 있고, 한 직업에서 무엇을 골랐든 다른 직업은 자유롭게 고를 수 있으므로 직업별 가짓수를 모두 **곱합니다**.
- 곱한 결과에는 모든 직업에서 "데려가지 않는다"를 고른 빈 파티 한 가지가 섞여 있습니다. 적어도 한 명은 데려가야 하므로 **1을 뺍니다**.

후보 두 명으로 확인하면 전사 1명, 마법사 1명이므로 (1 + 1) × (1 + 1) - 1 = 3입니다. 위에서 손으로 센 값과 같습니다.

이 계산에 필요한 것은 용병의 이름이 아니라 **직업별 후보 수**뿐입니다. 그래서 먼저 직업을 키로 개수를 세고, 센 값들만 꺼내 곱합니다. 후보 목록은 한 줄이 `{ 이름, 직업 }`인 2차원 배열입니다. 2차원 배열과 `GetLength`는 C# Chapter 07-16, 07-17에서 배웠습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int CountParties(string[,] mercenaries)
    {
        Dictionary<string, int> counts = new Dictionary<string, int>();
        for (int i = 0; i < mercenaries.GetLength(0); i++)
        {
            string job = mercenaries[i, 1];
            counts.TryGetValue(job, out int count);
            counts[job] = count + 1;
        }

        int ways = 1;
        foreach (int count in counts.Values)
        {
            ways *= count + 1;
        }
        return ways - 1;
    }

    static void Main()
    {
        string[,] small =
        {
            { "가람", "전사" },
            { "나리", "마법사" }
        };
        Console.WriteLine($"후보 2명: {CountParties(small)}가지");

        string[,] mercenaries =
        {
            { "가람", "전사" },
            { "나리", "마법사" },
            { "다온", "전사" },
            { "라희", "궁수" },
            { "마루", "마법사" },
            { "바다", "전사" },
            { "사랑", "사제" }
        };
        Console.WriteLine($"후보 7명: {CountParties(mercenaries)}가지");
    }
}
```

**예상 출력**

```text
후보 2명: 3가지
후보 7명: 47가지
```

**코드 해석**
- `mercenaries.GetLength(0)`은 줄 수, 곧 후보 수입니다. `mercenaries[i, 1]`은 i번째 후보의 직업입니다. 이름 `mercenaries[i, 0]`은 한 번도 읽지 않습니다.
- 후보 7명은 전사 3명, 마법사 2명, 궁수 1명, 사제 1명입니다. `counts.Values`로 개수만 꺼내 `count + 1`을 곱하면 4 × 3 × 2 × 2 = 48이고, 빈 파티를 빼 47입니다.
- 47가지를 하나씩 만들어 세지 않았습니다. 무엇을 키로 세면 되는지 찾고 나면 답은 곱셈 몇 번으로 나옵니다.

### 11-8 같은 키끼리 묶기

개수 대신 **누가 그 키에 속하는지**가 필요할 때가 있습니다. 길드별 구성원 명단, 속성별 몬스터 목록, 종류별 아이템 목록이 그렇습니다. 이때는 값 자리에 숫자 하나가 아니라 리스트를 둡니다. C# Chapter 20-14에서 본 `Dictionary<string, List<int>>`처럼 키 하나에 리스트 하나를 짝지으면, 같은 키를 가진 것들이 한 리스트에 모입니다.

플레이어 정보가 이름, 길드, 점수 세 배열에 나뉘어 들어 있습니다. 같은 인덱스가 같은 플레이어입니다. 길드를 키로 묶을 때 리스트에 담는 것은 플레이어의 **인덱스**입니다. 인덱스만 있으면 이름도 점수도 꺼낼 수 있기 때문입니다. 묶으면서 길드별 점수 합계도 함께 구합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] names = { "가람", "나리", "다온", "라희", "마루", "바다", "사랑" };
        string[] guilds = { "늑대", "여우", "늑대", "곰", "여우", "늑대", "곰" };
        int[] scores = { 120, 300, 80, 150, 90, 120, 200 };

        Dictionary<string, List<int>> members = new Dictionary<string, List<int>>();
        Dictionary<string, int> totals = new Dictionary<string, int>();

        for (int i = 0; i < names.Length; i++)
        {
            string guild = guilds[i];
            if (!members.ContainsKey(guild))
            {
                members[guild] = new List<int>();
            }
            members[guild].Add(i);

            totals.TryGetValue(guild, out int total);
            totals[guild] = total + scores[i];
        }

        foreach (KeyValuePair<string, List<int>> pair in members)
        {
            Console.Write($"{pair.Key} 길드(합계 {totals[pair.Key]}):");
            foreach (int i in pair.Value)
            {
                Console.Write($" {names[i]} {scores[i]}");
            }
            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
늑대 길드(합계 320): 가람 120 다온 80 바다 120
여우 길드(합계 390): 나리 300 마루 90
곰 길드(합계 350): 라희 150 사랑 200
```

**코드 해석**
- 묶기에는 개수 세기에 없던 한 단계가 있습니다. 처음 보는 길드이면 `members[guild] = new List<int>();`로 **빈 리스트를 먼저 만들어** 넣습니다. 이 줄이 없으면 `members[guild].Add(i);`가 없는 키를 읽어 `KeyNotFoundException`이 납니다.
- `members[guild].Add(i);`는 그 길드의 리스트를 꺼내 인덱스를 덧붙입니다. 리스트는 `class`이므로 꺼낸 것은 복사본이 아니라 딕셔너리 안의 바로 그 리스트입니다.
- `totals`는 11-7의 개수 세기에서 `+ 1` 자리에 `+ scores[i]`를 넣은 것입니다. 개수 세기는 "키별로 1을 더하기"이고, 합계는 "키별로 값을 더하기"입니다.
- 리스트 안의 순서는 넣은 순서 그대로입니다. 늑대 길드의 가람, 다온, 바다는 인덱스 0, 2, 5 순서로 들어 있습니다.

묶은 결과를 순위표로 보여 주려면 순서를 정해야 합니다.

- 길드는 점수 합계가 큰 길드부터 나옵니다.
- 길드 안에서는 점수가 높은 사람부터 나오고, 점수가 같으면 먼저 등록한 사람이 먼저 나옵니다. 먼저 등록한 사람은 인덱스가 작은 사람입니다.

`Dictionary`에는 순서가 없으므로 정렬할 수 없습니다. 길드 이름을 `List<string>`에 옮겨 담고 그 리스트를 정렬합니다. 정렬은 Chapter 06의 선택 정렬을 쓰고, "누가 앞에 와야 하는가"를 판정하는 줄만 메서드로 빼 둡니다. 길드 이름끼리는 이름만 보아서는 순서를 알 수 없으므로, 판정 메서드가 `totals`를 받아 합계를 찾아 비교합니다.

아래는 위 프로그램에 정렬을 더한 것입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool GuildComesFirst(string a, string b, Dictionary<string, int> totals)
    {
        return totals[a] > totals[b];
    }

    static void SortGuilds(List<string> order, Dictionary<string, int> totals)
    {
        for (int i = 0; i < order.Count - 1; i++)
        {
            int best = i;
            for (int j = i + 1; j < order.Count; j++)
            {
                if (GuildComesFirst(order[j], order[best], totals))
                {
                    best = j;
                }
            }
            string temp = order[i];
            order[i] = order[best];
            order[best] = temp;
        }
    }

    static bool MemberComesFirst(int a, int b, int[] scores)
    {
        if (scores[a] != scores[b])
        {
            return scores[a] > scores[b];
        }
        return a < b;
    }

    static void SortMembers(List<int> list, int[] scores)
    {
        for (int i = 0; i < list.Count - 1; i++)
        {
            int best = i;
            for (int j = i + 1; j < list.Count; j++)
            {
                if (MemberComesFirst(list[j], list[best], scores))
                {
                    best = j;
                }
            }
            int temp = list[i];
            list[i] = list[best];
            list[best] = temp;
        }
    }

    static void Main()
    {
        string[] names = { "가람", "나리", "다온", "라희", "마루", "바다", "사랑" };
        string[] guilds = { "늑대", "여우", "늑대", "곰", "여우", "늑대", "곰" };
        int[] scores = { 120, 300, 80, 150, 90, 120, 200 };

        Dictionary<string, List<int>> members = new Dictionary<string, List<int>>();
        Dictionary<string, int> totals = new Dictionary<string, int>();

        for (int i = 0; i < names.Length; i++)
        {
            string guild = guilds[i];
            if (!members.ContainsKey(guild))
            {
                members[guild] = new List<int>();
            }
            members[guild].Add(i);

            totals.TryGetValue(guild, out int total);
            totals[guild] = total + scores[i];
        }

        List<string> order = new List<string>();
        foreach (string guild in totals.Keys)
        {
            order.Add(guild);
        }
        SortGuilds(order, totals);

        int rank = 1;
        foreach (string guild in order)
        {
            List<int> list = members[guild];
            SortMembers(list, scores);

            Console.Write($"{rank}위 {guild}({totals[guild]}):");
            foreach (int i in list)
            {
                Console.Write($" {names[i]} {scores[i]}");
            }
            Console.WriteLine();
            rank++;
        }
    }
}
```

**예상 출력**

```text
1위 여우(390): 나리 300 마루 90
2위 곰(350): 사랑 200 라희 150
3위 늑대(320): 가람 120 바다 120 다온 80
```

**코드 해석**
- `GuildComesFirst(a, b, totals)`는 길드 `a`의 합계가 `b`의 합계보다 크면 `true`입니다. 정렬하는 대상은 길드 이름이지만 비교하는 값은 `totals`에서 찾아 온 합계입니다.
- `MemberComesFirst(a, b, scores)`는 기준이 둘입니다. 점수가 다르면 점수가 큰 쪽이 앞이고, 점수가 같을 때만 인덱스가 작은 쪽이 앞입니다. 늑대 길드에서 점수가 120으로 같은 가람과 바다 가운데 인덱스 0인 가람이 먼저 나온 이유입니다.
- `SortGuilds`와 `SortMembers`는 리스트의 타입과 판정 메서드만 다른 같은 선택 정렬입니다. `i`번째 자리에 올 것을 뒤쪽에서 찾아 `best`에 기억하고 맞바꿉니다.
- `SortMembers(list, scores)`는 `members[guild]`에서 꺼낸 리스트를 그 자리에서 정렬합니다. 각 길드의 리스트는 서로 다른 리스트이므로 한 길드를 정렬해도 다른 길드에 영향이 없습니다.
- 길드마다 앞의 두 명만 보여 주려면 `foreach` 대신 `for (int k = 0; k < list.Count && k < 2; k++)`로 돕니다. 구성원이 한 명뿐인 길드에서 `list[1]`을 읽지 않도록 `k < list.Count`를 함께 검사합니다.

`List<T>`에 정렬 기준을 넘겨 한 줄로 정렬하는 방법은 Chapter 15에서 다룹니다.

### 11-9 프로그래머스에서 풀어 보기

| 문제 | 주소 | 쓰는 생각 |
|---|---|---|
| 의상 | https://school.programmers.co.kr/learn/courses/30/lessons/42578 | 11-7의 종류별 개수 세기와, 센 개수에 1을 더해 모두 곱한 뒤 1을 빼는 계산 |
| 베스트앨범 | https://school.programmers.co.kr/learn/courses/30/lessons/42579 | 11-8의 키별 합계와 키별 인덱스 리스트, 합계로 키 정렬하기, 기준이 둘인 리스트 정렬과 앞의 두 개만 꺼내기 |

## 연습문제

### 1. `CountTable`에서 키 지우기

11-5의 `CountTable`에 `bool Remove(string key)`를 넣으세요. 키가 있으면 그 노드를 리스트에서 빼고 `true`를, 없으면 `false`를 돌려줍니다. 포션 3, 열쇠 1, 활 1, 방패 2를 넣은 뒤 열쇠와 지도를 지워 아래처럼 출력하세요. 포션, 열쇠, 활은 같은 칸에 있습니다.

**출력 예시**

```text
열쇠 지우기: True
지도 지우기: False
포션 3개, 활 1개, 열쇠가 있나? False
종류 3가지
```

<details><summary>정답</summary>

11-5의 `CountTable`에 아래 메서드를 넣고 `Program`을 바꿉니다.

```csharp
    public bool Remove(string key)
    {
        int index = Hash(key, buckets.Length);
        Node previous = null;
        Node current = buckets[index];

        while (current != null)
        {
            if (current.Key == key)
            {
                if (previous == null)
                {
                    buckets[index] = current.Next;
                }
                else
                {
                    previous.Next = current.Next;
                }
                count--;
                return true;
            }
            previous = current;
            current = current.Next;
        }
        return false;
    }

class Program
{
    static void Main()
    {
        CountTable bag = new CountTable();
        bag.Set("포션", 3);
        bag.Set("열쇠", 1);
        bag.Set("활", 1);
        bag.Set("방패", 2);

        Console.WriteLine($"열쇠 지우기: {bag.Remove("열쇠")}");
        Console.WriteLine($"지도 지우기: {bag.Remove("지도")}");
        Console.WriteLine($"포션 {bag.Get("포션")}개, 활 {bag.Get("활")}개, 열쇠가 있나? {bag.Contains("열쇠")}");
        Console.WriteLine($"종류 {bag.Count()}가지");
    }
}
```

- 칸 하나의 리스트에서 노드를 빼는 일은 Chapter 10의 연결 리스트 지우기와 같습니다. 바로 앞 노드 `previous`를 기억하며 따라가다가, 지울 노드를 만나면 `previous.Next`가 지울 노드의 다음을 가리키게 합니다.
- 지울 노드가 리스트의 첫 노드이면 앞 노드가 없으므로 `buckets[index]`를 바꿉니다.
- 열쇠는 포션과 활 사이에 있었지만, 지운 뒤에도 포션과 활은 그대로 찾을 수 있습니다.

</details>

### 2. 가장 많이 잡은 몬스터

잡은 몬스터 기록 `{ "슬라임", "고블린", "슬라임", "박쥐", "고블린", "슬라임", "고블린", "박쥐" }`에서 가장 많이 잡은 몬스터와 마릿수를 출력하세요. 마릿수가 같은 몬스터가 여럿이면 기록에 먼저 나온 몬스터를 고릅니다.

**출력 예시**

```text
가장 많이 잡은 몬스터: 슬라임 3마리
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] kills = { "슬라임", "고블린", "슬라임", "박쥐", "고블린", "슬라임", "고블린", "박쥐" };

        Dictionary<string, int> counts = new Dictionary<string, int>();
        foreach (string monster in kills)
        {
            counts.TryGetValue(monster, out int count);
            counts[monster] = count + 1;
        }

        string best = "";
        int bestCount = 0;
        foreach (string monster in kills)
        {
            if (counts[monster] > bestCount)
            {
                best = monster;
                bestCount = counts[monster];
            }
        }

        Console.WriteLine($"가장 많이 잡은 몬스터: {best} {bestCount}마리");
    }
}
```

- 슬라임과 고블린이 3마리로 같습니다. 가장 큰 값을 찾을 때 `Dictionary`를 돌면 나오는 순서가 약속되어 있지 않으므로, 순서가 정해진 `kills` 배열을 다시 돌며 `counts`에서 개수를 찾습니다.
- `>`로 비교하므로 같은 마릿수일 때는 먼저 고른 몬스터가 그대로 남습니다.

</details>

### 3. 제작 재료가 충분한가

가방에 `{ "철광석", "나무", "철광석", "가죽", "나무", "철광석" }`이 들어 있고, 제작서가 요구하는 재료는 `{ "철광석", "철광석", "나무", "가죽", "가죽", "마석" }`입니다. 부족한 재료와 부족한 개수를 출력하세요. 부족한 재료가 없으면 `제작할 수 있습니다.`를 출력합니다.

**출력 예시**

```text
가죽 1개 부족
마석 1개 부족
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] bag = { "철광석", "나무", "철광석", "가죽", "나무", "철광석" };
        string[] recipe = { "철광석", "철광석", "나무", "가죽", "가죽", "마석" };

        Dictionary<string, int> counts = new Dictionary<string, int>();
        foreach (string item in bag)
        {
            counts.TryGetValue(item, out int count);
            counts[item] = count + 1;
        }

        foreach (string item in recipe)
        {
            counts.TryGetValue(item, out int count);
            counts[item] = count - 1;
        }

        bool canCraft = true;
        foreach (KeyValuePair<string, int> pair in counts)
        {
            if (pair.Value < 0)
            {
                Console.WriteLine($"{pair.Key} {-pair.Value}개 부족");
                canCraft = false;
            }
        }

        if (canCraft)
        {
            Console.WriteLine("제작할 수 있습니다.");
        }
    }
}
```

- 가방의 재료는 1씩 더해 세고, 제작서의 재료는 같은 딕셔너리에서 1씩 뺍니다. 다 빼고 나서 값이 음수인 키가 부족한 재료이고, 음수의 크기가 부족한 개수입니다.
- 마석은 가방에 없던 키입니다. `TryGetValue`가 0을 주므로 `0 - 1`인 -1이 들어갑니다.
- 가방과 제작서를 한 번씩만 보았습니다. 제작서의 재료마다 가방을 처음부터 훑어 짝을 찾는 방법보다 훨씬 적게 봅니다.

</details>

### 4. 속성별 가장 강한 몬스터

몬스터의 이름, 속성, 공격력이 아래 세 배열에 들어 있습니다. 속성마다 공격력이 가장 높은 몬스터를 한 마리씩 골라, 속성 이름의 사전 순으로 출력하세요. 공격력이 같으면 배열에서 먼저 나온 몬스터를 고릅니다.

```csharp
string[] names = { "불도마뱀", "얼음정령", "화염골렘", "물뱀", "눈늑대", "불새", "서리거인" };
string[] types = { "불", "얼음", "불", "물", "얼음", "불", "얼음" };
int[] attacks = { 30, 45, 70, 25, 45, 70, 40 };
```

**출력 예시**

```text
물: 물뱀 25
불: 화염골렘 70
얼음: 얼음정령 45
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] names = { "불도마뱀", "얼음정령", "화염골렘", "물뱀", "눈늑대", "불새", "서리거인" };
        string[] types = { "불", "얼음", "불", "물", "얼음", "불", "얼음" };
        int[] attacks = { 30, 45, 70, 25, 45, 70, 40 };

        Dictionary<string, int> strongest = new Dictionary<string, int>();
        for (int i = 0; i < names.Length; i++)
        {
            string type = types[i];
            if (!strongest.ContainsKey(type))
            {
                strongest[type] = i;
            }
            else if (attacks[i] > attacks[strongest[type]])
            {
                strongest[type] = i;
            }
        }

        List<string> order = new List<string>();
        foreach (string type in strongest.Keys)
        {
            order.Add(type);
        }
        order.Sort();

        foreach (string type in order)
        {
            int i = strongest[type];
            Console.WriteLine($"{type}: {names[i]} {attacks[i]}");
        }
    }
}
```

- 속성마다 한 마리만 필요하므로 값 자리에 리스트를 두지 않고, 지금까지 본 것 가운데 가장 강한 몬스터의 인덱스 하나만 둡니다. 키마다 무엇을 기억할지는 문제가 묻는 것에 따라 정합니다.
- 처음 보는 속성이면 그 몬스터를 넣고, 이미 있는 속성이면 공격력이 더 높을 때만 바꿉니다. `>`로 비교하므로 공격력이 같으면 먼저 나온 몬스터가 남습니다.
- 속성 이름을 리스트에 옮겨 담고 C# Chapter 20-4의 `Sort()`로 사전 순으로 정렬한 뒤, 그 순서대로 딕셔너리에서 꺼냅니다.

</details>

---

[<< 이전 문서](./10-linked-list.md) / [다음 문서 >>](./12-hash-set.md)

[상위 문서로 돌아가기](./README.md)
