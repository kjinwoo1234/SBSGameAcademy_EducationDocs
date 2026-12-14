# Chapter 17 set

## 학습 목표
- 「이 값이 들어 있는가」만 묻는 자료구조 set이 해시 테이블에서 값을 떼어 낸 구조임을 설명할 수 있다.
- 문자열을 담는 set `StringSet`을 직접 만들고, 중복을 없애거나 서로 다른 것의 개수를 세는 데 쓸 수 있다.
- C#의 `HashSet<T>`를 쓰고, 문자열의 앞부분이나 좌표, 두 점을 잇는 선을 키로 만들어 set에 기록할 수 있다.

## 본문

### 17-1 있는지만 묻는 일

게임에는 값이 **몇 번째에 있는지**, **값이 얼마인지**는 궁금하지 않고 **있는지 없는지**만 궁금한 일이 많습니다.

- 새 닉네임이 이미 쓰이고 있는가
- 이 방에 들어와 본 적이 있는가
- 이 업적을 이미 받았는가

배열로도 답할 수 있습니다. 앞에서부터 하나씩 비교하면 됩니다. 아래는 닉네임 1000개가 든 배열에서 닉네임 세 개를 찾으며 비교한 횟수를 세고, 이어서 닉네임 1000개를 하나씩 등록할 때마다 먼저 등록된 닉네임과 모두 비교하면 비교가 몇 번 일어나는지 셉니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string[] names = new string[1000];
        for (int i = 0; i < names.Length; i++)
        {
            names[i] = "user" + i;
        }

        string[] targets = { "user3", "user999", "guest" };
        foreach (string target in targets)
        {
            int compared = 0;
            bool found = false;
            for (int i = 0; i < names.Length; i++)
            {
                compared++;
                if (names[i] == target)
                {
                    found = true;
                    break;
                }
            }
            Console.WriteLine($"{target}: 있음 {found}, 비교 {compared}번");
        }

        int total = 0;
        for (int i = 0; i < names.Length; i++)
        {
            for (int j = 0; j < i; j++)
            {
                total++;
            }
        }
        Console.WriteLine($"1000개를 등록하며 한 비교: {total}번");
    }
}
```

**실행 결과**

```text
user3: 있음 True, 비교 4번
user999: 있음 True, 비교 1000번
guest: 있음 False, 비교 1000번
1000개를 등록하며 한 비교: 499500번
```

- 앞쪽에 있는 `user3`은 4번 만에 찾았지만, 맨 뒤의 `user999`는 1000번을 비교했습니다.
- **없는 값**이 가장 비쌉니다. `guest`가 없다는 것을 알려면 1000개를 전부 봐야 합니다. 닉네임 중복 검사에서는 대부분의 답이 「없다」이므로 거의 매번 끝까지 봅니다.
- 등록할 때마다 먼저 등록된 것을 모두 보면 비교 횟수는 0 + 1 + 2 + ... + 999 = 499500번입니다. 닉네임이 10배인 10000개가 되면 비교는 약 100배인 4999만 5000번이 됩니다. Chapter 02의 표기로 O(N²)입니다.

Chapter 16의 해시 테이블은 키를 칸 번호로 바꿔 그 칸만 보았습니다. 「있는지」를 묻는 일도 같은 방법으로 빨라집니다. 이 일만 하도록 만든 자료구조가 **set**입니다. set은 **같은 값을 두 번 담지 않고, 어떤 값이 들어 있는지를 빠르게 답하는 자료구조**입니다. 수학의 집합을 뜻하는 영어 단어에서 온 이름이고, 우리말로는 집합이라고도 부릅니다.

### 17-2 값을 떼어 낸 해시 테이블

Chapter 16의 `CountTable`은 `"슬라임"` 같은 **키**에 `3` 같은 **값**을 붙여 저장하는 map이었습니다. 구조는 세 가지로 이루어져 있었습니다.

1. **해시 함수**가 키를 칸 번호로 바꿉니다.
2. 서로 다른 키가 같은 칸에 오면 Chapter 15의 노드처럼 `Next`로 이어 붙입니다.
3. 담긴 개수가 칸 수보다 많아지면 칸을 두 배로 늘리고 모두 다시 넣습니다.

map에서 「이 키가 있는가」를 답하는 `Contains`는 값을 한 번도 읽지 않습니다. 키로 칸을 찾고, 그 칸에 이어진 노드의 키만 비교합니다. 그러니 값을 저장하는 자리를 노드에서 지워도 `Contains`는 그대로 동작합니다. 그렇게 만든 것이 set입니다.

```text
map의 노드                    set의 노드
[ Key | Value | Next ]        [ Key | Next ]
```

해시 함수는 문자열의 글자를 하나씩 읽으며 숫자 하나로 섞습니다. 글자마다 지금까지의 숫자에 31을 곱하고 그 글자의 문자 코드를 더한 뒤, 칸 수로 나눈 나머지를 남깁니다. 나머지이므로 결과는 항상 0부터 `칸 수 - 1` 사이입니다. `key[i]`로 문자열의 글자 하나를 꺼내는 것은 C# 과정 Chapter 07의 07-13, 문자가 숫자인 문자 코드로 저장된다는 것은 C# 과정 Chapter 04에서 다뤘습니다.

아래를 실행해 아이템 이름 여섯 개가 칸 8개 중 몇 번 칸으로 가는지 확인해 보세요.

```csharp
using System;

class Program
{
    static int Hash(string key, int size)
    {
        int hash = 0;
        for (int i = 0; i < key.Length; i++)
        {
            hash = (hash * 31 + key[i]) % size;
        }
        return hash;
    }

    static void Main()
    {
        string[] items = { "검", "활", "방패", "물약", "열쇠", "지도" };
        foreach (string item in items)
        {
            Console.WriteLine($"{item} -> {Hash(item, 8)}번 칸");
        }
    }
}
```

**실행 결과**

```text
검 -> 0번 칸
활 -> 4번 칸
방패 -> 7번 칸
물약 -> 1번 칸
열쇠 -> 4번 칸
지도 -> 4번 칸
```

`활`, `열쇠`, `지도`가 모두 4번 칸으로 갔습니다. 서로 다른 키가 같은 칸에 오는 **충돌**입니다. 충돌한 키는 그 칸에서 노드로 이어 둡니다. 새 노드를 줄의 맨 앞에 넣으면 여섯 개를 차례로 넣은 뒤의 모습은 아래와 같습니다.

```text
칸 번호
  0   [검]
  1   [물약]
  2   null
  3   null
  4   [지도]──▶[열쇠]──▶[활]
  5   null
  6   null
  7   [방패]
```

`"열쇠"`가 있는지 물으면 해시 함수로 4를 얻고, 4번 칸의 줄에서 `지도`, `열쇠` 두 개만 비교하고 답합니다. `"횃불"`이 있는지 물으면 5번 칸으로 가고, 그 칸이 `null`이므로 한 번도 비교하지 않고 「없다」고 답합니다. 배열에서 가장 비쌌던 「없는 값 찾기」가 가장 싼 일이 됩니다.

### 17-3 `StringSet` 만들기

문자열을 담는 set `StringSet`을 만듭니다. 바깥에서 쓰는 것은 세 가지뿐입니다.

| 멤버 | 하는 일 |
|---|---|
| `Add(키)` | 처음 보는 키이면 넣고 `true`, 이미 있으면 넣지 않고 `false` |
| `Contains(키)` | 키가 있으면 `true`, 없으면 `false` |
| `Count` | 담긴 키의 개수 |

`Add`가 `bool`을 돌려주는 것이 map과 다른 점입니다. map의 `Add`는 같은 키가 오면 값을 바꾸거나 더할 수 있었지만, set에는 바꿀 값이 없습니다. 같은 키가 다시 오면 할 일이 없고, 「이미 있었다」는 사실만 알려 줍니다.

`Count`는 C# 과정 Chapter 10의 프로퍼티로 만들어, 바깥에서 읽을 수만 있고 바꿀 수는 없게 합니다.

```csharp
using System;

class SetNode
{
    public string Key;
    public SetNode Next;

    public SetNode(string key)
    {
        Key = key;
    }
}

class StringSet
{
    private SetNode[] buckets = new SetNode[8];
    private int count = 0;

    public int Count
    {
        get { return count; }
    }

    private int Hash(string key, int size)
    {
        int hash = 0;
        for (int i = 0; i < key.Length; i++)
        {
            hash = (hash * 31 + key[i]) % size;
        }
        return hash;
    }

    public bool Contains(string key)
    {
        SetNode current = buckets[Hash(key, buckets.Length)];
        while (current != null)
        {
            if (current.Key == key)
            {
                return true;
            }
            current = current.Next;
        }
        return false;
    }

    public bool Add(string key)
    {
        if (Contains(key))
        {
            return false;
        }

        if (count == buckets.Length)
        {
            Grow();
        }

        int index = Hash(key, buckets.Length);
        SetNode node = new SetNode(key);
        node.Next = buckets[index];
        buckets[index] = node;
        count++;
        return true;
    }

    private void Grow()
    {
        SetNode[] old = buckets;
        buckets = new SetNode[old.Length * 2];

        for (int i = 0; i < old.Length; i++)
        {
            SetNode current = old[i];
            while (current != null)
            {
                SetNode next = current.Next;
                int index = Hash(current.Key, buckets.Length);
                current.Next = buckets[index];
                buckets[index] = current;
                current = next;
            }
        }
    }
}

class Program
{
    static void Main()
    {
        StringSet bag = new StringSet();
        string[] picked = { "검", "활", "방패", "활", "물약", "검", "열쇠", "지도" };

        foreach (string item in picked)
        {
            if (bag.Add(item))
            {
                Console.WriteLine($"{item}: 새로 넣음");
            }
            else
            {
                Console.WriteLine($"{item}: 이미 있음");
            }
        }

        Console.WriteLine($"담긴 종류: {bag.Count}");
        Console.WriteLine($"열쇠가 있나? {bag.Contains("열쇠")}");
        Console.WriteLine($"횃불이 있나? {bag.Contains("횃불")}");
    }
}
```

**실행 결과**

```text
검: 새로 넣음
활: 새로 넣음
방패: 새로 넣음
활: 이미 있음
물약: 새로 넣음
검: 이미 있음
열쇠: 새로 넣음
지도: 새로 넣음
담긴 종류: 6
열쇠가 있나? True
횃불이 있나? False
```

**코드 해석**
- `buckets`는 칸의 배열입니다. 칸마다 그 칸에 이어진 줄의 첫 노드를 가리키고, 비어 있으면 `null`입니다.
- `Contains`는 해시 함수로 칸 하나를 고르고, 그 칸의 줄만 `Next`를 따라가며 키를 비교합니다. 다른 칸은 보지 않습니다.
- `Add`는 먼저 `Contains`로 묻습니다. 이미 있으면 아무것도 바꾸지 않고 `false`를 돌려줍니다. 이 한 줄이 「같은 값을 두 번 담지 않는다」는 set의 성질을 만듭니다.
- 새 노드는 줄의 맨 앞에 넣습니다. `node.Next = buckets[index];`로 새 노드가 지금의 첫 노드를 가리키게 한 뒤, `buckets[index] = node;`로 칸이 새 노드를 가리키게 합니다. Chapter 15의 「앞에 넣기」와 같은 두 줄입니다.
- `Grow`는 칸 수의 두 배인 새 배열을 만들고 노드를 모두 옮깁니다. 칸 수가 바뀌면 나머지도 바뀌므로 노드마다 칸 번호를 **다시 계산**해야 합니다. `current.Next`를 바꾸기 전에 `next`에 담아 두는 것은, 옮기고 나면 원래 줄의 다음 노드로 가는 화살표가 사라지기 때문입니다.
- 여덟 번 `Add`했지만 `활`과 `검`의 두 번째 `Add`는 `false`였습니다. 그래서 `Count`는 6입니다.

Visual Studio에서는 `public SetNode Next;` 줄에 초록 물결선 경고가 보일 수 있습니다. Chapter 15의 `Node`에서 본 것과 같은 안내이고 실행에는 문제가 없습니다.

### 17-4 한 칸에 몇 개가 모이는가

set이 빠르려면 한 칸에 이어진 줄이 짧아야 합니다. 닉네임 1000개를 넣은 뒤 칸이 몇 개가 되었는지, 가장 긴 줄에 노드가 몇 개인지 확인합니다. `StringSet` 클래스 안에 들여다보는 멤버 두 개를 더합니다.

```csharp
    public int BucketCount
    {
        get { return buckets.Length; }
    }

    public int LongestChain()
    {
        int longest = 0;
        for (int i = 0; i < buckets.Length; i++)
        {
            int length = 0;
            SetNode current = buckets[i];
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
```

`Program`은 아래로 바꿉니다. `SetNode`와 `StringSet`은 같은 파일에 그대로 둡니다.

```csharp
class Program
{
    static void Main()
    {
        StringSet names = new StringSet();
        for (int i = 0; i < 1000; i++)
        {
            names.Add("user" + i);
        }

        Console.WriteLine($"담긴 개수: {names.Count}");
        Console.WriteLine($"칸 수: {names.BucketCount}");
        Console.WriteLine($"가장 긴 줄: {names.LongestChain()}");
        Console.WriteLine($"user999가 있나? {names.Contains("user999")}");
        Console.WriteLine($"guest가 있나? {names.Contains("guest")}");
    }
}
```

**실행 결과**

```text
담긴 개수: 1000
칸 수: 1024
가장 긴 줄: 6
user999가 있나? True
guest가 있나? False
```

- 칸은 8개에서 시작해 16, 32, 64, 128, 256, 512, 1024로 일곱 번 늘었습니다. 담긴 개수가 칸 수와 같아진 뒤 하나를 더 넣으려 할 때마다 두 배가 됩니다. Chapter 12의 동적 배열이 꽉 찼을 때 두 배로 늘린 것과 같은 방법입니다.
- 가장 긴 줄의 노드가 6개입니다. 어떤 닉네임을 물어도 `Contains`는 많아야 6번 비교합니다. 17-1의 배열은 `guest`가 없다는 것을 아는 데 1000번을 비교했습니다.
- 칸을 늘리지 않고 8개로 두었다면 1000개가 8칸에 나뉘어 한 줄에 평균 125개가 이어집니다. 그러면 줄을 따라가는 일이 배열을 처음부터 보는 일과 다르지 않습니다. 칸을 늘리는 것은 줄을 짧게 유지하기 위해서입니다.

줄의 길이가 담긴 개수와 상관없이 짧게 유지되므로, set의 `Add`와 `Contains`는 담긴 개수가 늘어도 걸리는 시간이 거의 그대로입니다. Chapter 02의 표기로 평균 O(1)입니다. 닉네임 1000개를 중복 검사하며 등록하는 일이 49만 9500번 비교에서 1000번의 `Add`로 줄어듭니다.

대신 잃는 것이 있습니다. 키가 어느 칸으로 갈지는 해시 함수가 정하므로 **넣은 순서가 남지 않습니다.** 「세 번째로 넣은 것」을 물을 수 없고, 크기순으로 늘어서 있지도 않습니다. 순서가 필요하면 배열이나 리스트를 함께 둡니다.

### 17-5 중복 없애기와 종류 세기

set에 전부 넣고 나면 중복은 저절로 사라집니다. 「서로 다른 것이 몇 가지인가」는 다 넣은 뒤의 `Count`입니다.

전투 기록에 쓰러뜨린 몬스터 이름이 순서대로 적혀 있습니다. 도감에는 처음 만난 몬스터만 한 번씩 올리려고 합니다. `Add`가 `true`를 돌려준 때가 바로 「처음 만난 때」입니다. `SetNode`와 `StringSet`은 그대로 두고 `Program`만 바꿉니다.

```csharp
class Program
{
    static void Main()
    {
        string[] log = { "슬라임", "고블린", "슬라임", "박쥐", "고블린", "슬라임", "해골", "박쥐" };

        StringSet seen = new StringSet();
        string[] book = new string[log.Length];
        int bookCount = 0;

        foreach (string monster in log)
        {
            if (seen.Add(monster))
            {
                book[bookCount] = monster;
                bookCount++;
            }
        }

        Console.WriteLine($"쓰러뜨린 수: {log.Length}");
        Console.WriteLine($"몬스터 종류: {seen.Count}");
        Console.Write("도감에 오른 순서:");
        for (int i = 0; i < bookCount; i++)
        {
            Console.Write(" " + book[i]);
        }
        Console.WriteLine();
    }
}
```

**실행 결과**

```text
쓰러뜨린 수: 8
몬스터 종류: 4
도감에 오른 순서: 슬라임 고블린 박쥐 해골
```

- `seen`은 「지금까지 본 것」을 기억합니다. 기록을 한 번만 훑으면서 몬스터마다 `Add` 한 번으로 「처음인가」를 묻고 동시에 기록했습니다.
- set에는 순서가 없으므로, 처음 만난 순서는 배열 `book`에 따로 담았습니다. set은 「있는지」를 맡고 배열은 순서를 맡습니다.
- 종류의 수만 필요하면 `book` 없이 `seen.Count`만 읽으면 됩니다.

여러 종류 가운데 몇 개를 고를 때도 종류의 수가 먼저 필요합니다. 상자 8개 중 4개를 골라 가질 수 있는데 상자 안의 몬스터 알이 4종류라면 서로 다른 알을 4종류까지 가질 수 있습니다. 알이 3종류뿐이라면 4개를 골라도 3종류가 최대입니다. 가질 수 있는 종류의 최대는 「고를 수 있는 개수」와 「종류의 수」 중 작은 쪽입니다.

### 17-6 `HashSet<T>`

C#에는 set이 `HashSet<T>`라는 이름으로 들어 있습니다. C# 과정 Chapter 20의 20-15에서 쓴 타입입니다. `StringSet`과 구조가 같고, `T` 자리에 타입을 적어 문자열 말고 `int` 같은 다른 타입도 담습니다.

| `StringSet` | `HashSet<T>` | 하는 일 |
|---|---|---|
| `Add(키)` | `Add(값)` | 처음이면 넣고 `true`, 있으면 `false` |
| `Contains(키)` | `Contains(값)` | 있으면 `true` |
| `Count` | `Count` | 담긴 개수 |
| 없음 | `Remove(값)` | 있으면 지우고 `true`, 없으면 `false` |
| 없음 | `new HashSet<T>(배열)` | 배열의 값을 중복 없이 모두 넣은 set을 만듦 |

해시 함수도 직접 쓰지 않습니다. `string`, `int` 같은 C#의 기본 타입은 저마다 자기 해시 함수를 가지고 있고, `HashSet<T>`가 그것을 불러 씁니다.

어제와 오늘 접속한 플레이어 번호가 배열로 있습니다. 오늘 접속한 사람이 몇 명인지, 그중 어제도 접속한 사람이 누구인지 구합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] yesterday = { 104, 215, 104, 330, 512, 215 };
        int[] today = { 512, 777, 104, 512, 901, 777, 104 };

        HashSet<int> todaySet = new HashSet<int>(today);
        Console.WriteLine($"오늘 접속 기록: {today.Length}건");
        Console.WriteLine($"오늘 접속한 사람: {todaySet.Count}명");

        HashSet<int> printed = new HashSet<int>();
        Console.Write("이틀 연속 접속:");
        foreach (int id in yesterday)
        {
            if (todaySet.Contains(id) && printed.Add(id))
            {
                Console.Write(" " + id);
            }
        }
        Console.WriteLine();

        Console.WriteLine($"777을 지움: {todaySet.Remove(777)}");
        Console.WriteLine($"777을 또 지움: {todaySet.Remove(777)}");
        Console.WriteLine($"남은 사람: {todaySet.Count}명");
    }
}
```

**실행 결과**

```text
오늘 접속 기록: 7건
오늘 접속한 사람: 4명
이틀 연속 접속: 104 512
777을 지움: True
777을 또 지움: False
남은 사람: 3명
```

- `new HashSet<int>(today)`는 배열을 돌며 하나씩 `Add`한 것과 같습니다. 기록 7건에서 겹치는 번호가 빠져 4명이 남았습니다.
- 「두 묶음에 모두 있는 것」은 한쪽을 set에 넣고 다른 쪽을 돌며 `Contains`로 묻습니다. 배열 둘을 이중 `for`로 비교하면 6 × 7번을 비교하지만, set을 쓰면 어제 기록 6건마다 한 번씩만 묻습니다.
- `yesterday`에 104와 215가 두 번씩 있으므로, 이미 출력한 번호를 `printed`에 기록해 한 번만 출력했습니다. `&&`는 왼쪽이 `false`이면 오른쪽을 실행하지 않으므로, 오늘 접속하지 않은 번호는 `printed`에 들어가지 않습니다.
- `foreach`로 `HashSet<T>`를 돌 수도 있지만 값이 나오는 순서는 약속되어 있지 않습니다. 그래서 순서가 정해진 배열 `yesterday`를 돌고, set에는 「있는지」만 물었습니다.

### 17-7 문자열 앞부분을 잘라 set에서 찾기

set은 **똑같은 값**이 있는지만 답합니다. 「이 문자열로 **시작하는** 것이 있는가」는 답하지 못합니다. 하지만 질문을 뒤집으면 set으로 풀립니다.

격투 게임의 기술표가 있습니다. 기술마다 눌러야 하는 키가 문자열로 적혀 있습니다. `D`는 아래, `F`는 앞, `B`는 뒤, `P`는 주먹, `K`는 발입니다. 게임은 키가 하나 눌릴 때마다 지금까지 누른 키가 어떤 기술과 똑같은지 보고, 같으면 곧바로 그 기술을 씁니다.

이 방식에는 함정이 있습니다. `DFP`와 `DFPK`가 둘 다 기술표에 있으면, `DFPK`를 누르려고 `DFP`까지 누른 순간 `DFP` 기술이 나갑니다. `DFPK`는 영원히 쓸 수 없습니다. 어떤 기술의 키가 다른 기술의 **앞부분**과 똑같으면 안 됩니다. 기술표에 이런 쌍이 있는지 검사하려고 합니다.

기술을 둘씩 짝지어 「이쪽이 저쪽의 앞부분인가」를 모두 비교하면 기술이 N개일 때 N × N번을 비교합니다. 대신 이렇게 묻습니다. **「내 앞부분 중에 기술표에 있는 것이 있는가.」** `DFPK`의 앞부분은 `D`, `DF`, `DFP` 세 개뿐입니다. 기술을 모두 set에 넣어 두고 이 세 개가 set에 있는지만 물으면 됩니다.

```text
DFPK의 앞부분
  길이 1   D      set에 없음
  길이 2   DF     set에 없음
  길이 3   DFP    set에 있음  → DFPK는 쓸 수 없는 기술
```

앞에서부터 `len`글자를 잘라 내는 것은 C# 과정 Chapter 07의 07-14에서 다룬 `Substring(0, len)`입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] skills = { "DFP", "FDFP", "DBK", "DFPK", "BBP", "DDK", "BB" };

        HashSet<string> table = new HashSet<string>(skills);
        int blocked = 0;

        foreach (string skill in skills)
        {
            for (int len = 1; len < skill.Length; len++)
            {
                string front = skill.Substring(0, len);
                if (table.Contains(front))
                {
                    Console.WriteLine($"{skill}: 앞부분 {front}가 다른 기술입니다.");
                    blocked++;
                    break;
                }
            }
        }

        Console.WriteLine($"쓸 수 없는 기술: {blocked}개");
    }
}
```

**실행 결과**

```text
DFPK: 앞부분 DFP가 다른 기술입니다.
BBP: 앞부분 BB가 다른 기술입니다.
쓸 수 없는 기술: 2개
```

- `len`은 1부터 `skill.Length - 1`까지만 갑니다. `len`이 `skill.Length`이면 잘라 낸 것이 기술 자신이고, 자신은 당연히 set에 있으므로 모든 기술이 걸립니다. 조건이 `len < skill.Length`인 까닭입니다.
- `BB`는 배열에서 `BBP`보다 뒤에 있지만 찾아냈습니다. 검사를 시작하기 전에 기술을 **모두** set에 넣었기 때문입니다. 넣으면서 동시에 검사하면 뒤에 나오는 짧은 기술을 놓칩니다.
- 기술 하나가 set에 묻는 횟수는 자기 글자 수보다 하나 적습니다. 기술이 10만 개이고 길이가 20글자 이하라면 많아야 190만 번 묻습니다. 둘씩 짝짓는 방법은 10만 × 10만으로 100억 번을 비교합니다.

「긴 것 안에 짧은 것이 들어 있는가」를 직접 물을 수 없을 때, 긴 것을 잘라 만든 조각이 set에 **똑같이** 있는지를 묻는 방법입니다. 키로 쓸 조각을 어떻게 만드느냐가 풀이를 정합니다.

### 17-8 좌표를 키로 쓰기

격자 맵에서 플레이어가 밟은 칸을 기록하려고 합니다. 칸은 `x`와 `y` 두 숫자로 정해지는데 set에는 값 하나만 넣을 수 있습니다. 두 숫자를 **문자열 하나로 이어 붙여** 키로 씁니다.

```text
x = 3, y = 5    →    "3,5"
```

가운데 쉼표가 꼭 있어야 합니다. 쉼표 없이 이어 붙이면 서로 다른 칸이 같은 키가 됩니다.

```text
쉼표 없이            쉼표를 넣어
(1, 23) → "123"      (1, 23) → "1,23"
(12, 3) → "123"      (12, 3) → "12,3"
```

키는 **서로 다른 것이 서로 다른 문자열이 되도록** 만들어야 합니다. 같은 것이 항상 같은 문자열이 되어야 한다는 것도 조건입니다. `x`를 먼저 적기로 했으면 끝까지 `x`를 먼저 적습니다.

플레이어가 (0, 0)에서 출발해 이동 명령을 따라 한 칸씩 움직입니다. `R`은 오른쪽, `L`은 왼쪽, `U`는 위, `D`는 아래입니다. 밟은 칸이 모두 몇 칸인지, 이미 밟은 칸을 다시 밟은 것은 몇 번째 이동인지 구합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string moves = "RRUULLDDRR";
        int x = 0;
        int y = 0;

        HashSet<string> visited = new HashSet<string>();
        visited.Add(x + "," + y);

        for (int i = 0; i < moves.Length; i++)
        {
            if (moves[i] == 'R') { x++; }
            else if (moves[i] == 'L') { x--; }
            else if (moves[i] == 'U') { y++; }
            else if (moves[i] == 'D') { y--; }

            string key = x + "," + y;
            if (!visited.Add(key))
            {
                Console.WriteLine($"{i + 1}번째 이동: ({key})는 이미 밟은 칸");
            }
        }

        Console.WriteLine($"밟은 칸: {visited.Count}칸");
    }
}
```

**실행 결과**

```text
8번째 이동: (0,0)는 이미 밟은 칸
9번째 이동: (1,0)는 이미 밟은 칸
10번째 이동: (2,0)는 이미 밟은 칸
밟은 칸: 8칸
```

- 출발 칸 (0, 0)도 밟은 칸이므로 움직이기 전에 먼저 넣었습니다. 이 줄을 빼면 8번째 이동에서 출발 칸으로 돌아온 것을 알아채지 못합니다.
- 플레이어는 정사각형 둘레를 한 바퀴 돌아 출발 칸으로 돌아온 뒤 처음 두 칸을 다시 걸었습니다. 열 번 움직였지만 서로 다른 칸은 8칸입니다.
- 맵의 크기를 몰라도 됩니다. Chapter 03처럼 2차원 `bool` 배열에 방문을 표시하려면 맵의 가로세로 크기를 미리 알아야 하고 좌표가 음수가 되면 안 됩니다. 문자열 키는 `"-3,7"`처럼 음수 좌표도 그대로 담습니다. 맵의 크기가 정해져 있고 좌표가 0 이상이면 2차원 배열이 더 간단하고 빠릅니다.

### 17-9 지나간 선 기록하기

밟은 **칸** 말고 지나간 **길**을 기록해야 할 때가 있습니다. 선을 그으며 움직여 땅을 둘러싸면 그 땅을 차지하는 게임을 생각해 봅니다. 플레이어가 격자점에서 이웃 격자점으로 움직일 때마다 두 점 사이에 선이 그어집니다. 그어진 선으로 사방이 막힌 땅이 몇 곳 생겼는지 세려고 합니다.

선 하나는 두 점으로 정해집니다. 두 점의 키를 `>`로 이어 선의 키를 만듭니다.

```text
(1,0)에서 (2,0)으로 그은 선    →    "1,0>2,0"
```

같은 선을 반대 방향으로 지나면 키가 `"2,0>1,0"`이 되어 다른 선으로 보입니다. 그래서 선을 그을 때 **양쪽 방향의 키를 모두** 넣습니다. 그러면 어느 방향으로 지나든 「이미 그은 선」임을 알 수 있습니다.

땅이 막히는 순간은 언제일까요. 선을 그으며 가다가 **이미 지나간 점에 새 선으로 도착하면** 선이 한 바퀴 이어져 땅 하나가 막힙니다.

```text
(0,1)       (1,1)──(2,1)          (0,1)       (1,1)──(2,1)
              ↓      │                          │      │
(0,0)──(1,0)──(2,0)               (0,0)──(1,0)──(2,0)

(1,1)에서 아래로 새 선을 그어       선이 한 바퀴 이어져
이미 지나간 점 (1,0)에 도착         땅 하나가 막힘
```

조건은 두 가지가 함께 맞아야 합니다.

- **새 선**이어야 합니다. 이미 그은 선을 다시 지나 이미 지나간 점에 도착한 것은 왔던 길을 되짚은 것뿐입니다.
- 도착한 점이 **이미 지나간 점**이어야 합니다. 처음 가는 점에 도착한 것은 선이 뻗어 나간 것뿐입니다.

점을 기록하는 set과 선을 기록하는 set, 두 개를 씁니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string moves = "RRULDLURR";
        int x = 0;
        int y = 0;

        HashSet<string> points = new HashSet<string>();
        HashSet<string> lines = new HashSet<string>();
        points.Add(x + "," + y);

        int lands = 0;

        for (int i = 0; i < moves.Length; i++)
        {
            int nx = x;
            int ny = y;
            if (moves[i] == 'R') { nx++; }
            else if (moves[i] == 'L') { nx--; }
            else if (moves[i] == 'U') { ny++; }
            else if (moves[i] == 'D') { ny--; }

            string from = x + "," + y;
            string to = nx + "," + ny;

            if (lines.Contains(from + ">" + to))
            {
                Console.WriteLine($"{i + 1}번째 이동: {from} → {to} 이미 그은 선");
            }
            else
            {
                if (points.Contains(to))
                {
                    lands++;
                    Console.WriteLine($"{i + 1}번째 이동: {from} → {to} 땅이 막힘");
                }
                lines.Add(from + ">" + to);
                lines.Add(to + ">" + from);
            }

            points.Add(to);
            x = nx;
            y = ny;
        }

        Console.WriteLine($"지나간 점: {points.Count}개");
        Console.WriteLine($"그은 선: {lines.Count / 2}개");
        Console.WriteLine($"막힌 땅: {lands}곳");
    }
}
```

**실행 결과**

```text
5번째 이동: 1,1 → 1,0 땅이 막힘
6번째 이동: 1,0 → 0,0 이미 그은 선
8번째 이동: 0,1 → 1,1 땅이 막힘
9번째 이동: 1,1 → 2,1 이미 그은 선
지나간 점: 6개
그은 선: 7개
막힌 땅: 2곳
```

다 그은 모습은 아래와 같습니다. 정사각형 땅 두 곳이 막혔습니다.

```text
(0,1)──(1,1)──(2,1)
  │      │      │
(0,0)──(1,0)──(2,0)
```

- 6번째 이동은 (1,0)에서 (0,0)으로 갑니다. 첫 이동 때 (0,0)에서 (1,0)으로 그은 선을 반대로 지난 것입니다. 양쪽 방향의 키를 넣어 두었으므로 `"1,0>0,0"`이 set에 있고, 도착한 점이 이미 지나간 점이어도 땅을 세지 않습니다. `lines.Add(to + ">" + from);` 줄을 지우고 실행하면 6번째와 9번째 이동에서 땅이 잘못 세어져 4곳이 나옵니다.
- `points.Contains(to)`는 반드시 `points.Add(to)`보다 **먼저** 묻습니다. 도착한 점을 먼저 넣으면 모든 점이 「이미 지나간 점」이 됩니다.
- `lines`에는 선마다 키가 두 개씩 들어 있으므로 그은 선의 수는 `Count`를 2로 나눈 값입니다.
- 지나갈 때마다 세는 것과 달리, set에 기록하며 세면 같은 선을 여러 번 지나도 한 번만 셉니다.

이 방법은 선이 격자점에서만 만날 때 맞습니다. 대각선으로도 움직이면 두 선이 칸 한가운데에서 엇갈릴 수 있는데, 그 자리는 격자점이 아니어서 `points`에 없습니다. 이런 경우를 다루는 방법은 Chapter 25에 있습니다.

## 연습문제

### 1. `StringSet`에 `Remove` 더하기

17-3의 `StringSet`에 `public bool Remove(string key)`를 더하세요. 키가 있으면 지우고 `true`를, 없으면 `false`를 돌려줍니다. 아래 `Main`으로 확인합니다.

```csharp
class Program
{
    static void Main()
    {
        StringSet bag = new StringSet();
        bag.Add("활");
        bag.Add("열쇠");
        bag.Add("지도");

        Console.WriteLine(bag.Remove("열쇠"));
        Console.WriteLine(bag.Remove("열쇠"));
        Console.WriteLine(bag.Remove("활"));
        Console.WriteLine(bag.Contains("지도"));
        Console.WriteLine(bag.Count);
    }
}
```

**실행 결과**

```text
True
False
True
True
1
```

<details><summary>정답</summary>

`StringSet` 클래스 안에 아래 메서드를 더합니다.

```csharp
    public bool Remove(string key)
    {
        int index = Hash(key, buckets.Length);
        SetNode previous = null;
        SetNode current = buckets[index];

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
```

키가 있을 칸 하나만 봅니다. 그 칸의 줄에서 노드를 지우는 것은 Chapter 15의 「지우기」와 같습니다. 지울 노드가 줄의 첫 노드이면 칸이 다음 노드를 가리키게 하고, 아니면 앞 노드의 `Next`가 지울 노드를 건너뛰게 합니다. `활`, `열쇠`, `지도`는 17-2에서 본 것처럼 모두 4번 칸에 이어져 있으므로, 줄 가운데와 줄 끝의 노드를 지우는 두 경우를 모두 확인합니다.

</details>

### 2. 둘 다 가진 카드

두 플레이어가 가진 카드 이름이 배열로 주어집니다. 같은 카드를 여러 장 가질 수 있습니다. 두 사람이 **모두** 가진 카드의 종류가 몇 가지인지 출력하세요. `HashSet<string>`을 씁니다.

```text
A: 불꽃 얼음 번개 불꽃 바람 대지
B: 번개 물 불꽃 번개 빛
```

**실행 결과**

```text
둘 다 가진 카드: 2종류
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] a = { "불꽃", "얼음", "번개", "불꽃", "바람", "대지" };
        string[] b = { "번개", "물", "불꽃", "번개", "빛" };

        HashSet<string> setA = new HashSet<string>(a);
        HashSet<string> both = new HashSet<string>();

        foreach (string card in b)
        {
            if (setA.Contains(card))
            {
                both.Add(card);
            }
        }

        Console.WriteLine($"둘 다 가진 카드: {both.Count}종류");
    }
}
```

A의 카드를 set에 넣고, B의 카드마다 그 set에 있는지 묻습니다. B에 `번개`가 두 장 있으므로 개수를 그냥 세면 3이 나옵니다. 겹치는 카드를 다시 set `both`에 담아 종류만 셉니다.

</details>

### 3. 금지어로 시작하는 닉네임

금지어 목록과 닉네임 목록이 있습니다. 금지어로 **시작하는** 닉네임과 금지어와 똑같은 닉네임을 모두 출력하세요. 닉네임마다 금지어 전체와 비교하지 말고, 금지어를 set에 넣은 뒤 닉네임의 앞부분을 잘라 물어봅니다.

```text
금지어: GM, 운영자, admin
닉네임: GM철수, 용사GM, 운영자, admin01, adm, 운영팀
```

**실행 결과**

```text
GM철수: 금지어 GM
운영자: 금지어 운영자
admin01: 금지어 admin
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] banned = { "GM", "운영자", "admin" };
        string[] names = { "GM철수", "용사GM", "운영자", "admin01", "adm", "운영팀" };

        HashSet<string> bannedSet = new HashSet<string>(banned);

        foreach (string name in names)
        {
            for (int len = 1; len <= name.Length; len++)
            {
                string front = name.Substring(0, len);
                if (bannedSet.Contains(front))
                {
                    Console.WriteLine($"{name}: 금지어 {front}");
                    break;
                }
            }
        }
    }
}
```

17-7과 달리 set에 든 것은 닉네임이 아니라 금지어이므로, 닉네임 전체가 금지어와 같은 경우도 걸러야 합니다. 그래서 조건이 `len <= name.Length`입니다. `용사GM`은 `GM`이 들어 있지만 앞부분이 아니므로 걸리지 않고, `adm`과 `운영팀`은 금지어의 일부일 뿐 금지어로 시작하지 않습니다.

</details>

### 4. 처음 되돌아온 순간

경비병이 (0, 0)에서 출발해 순찰 경로 `"UURRDDLLUR"`을 따라 한 칸씩 움직입니다. `R`, `L`, `U`, `D`의 뜻은 17-8과 같습니다. 이미 밟은 칸을 **처음으로** 다시 밟는 것이 몇 번째 이동인지와 그 칸을 출력하세요. 끝까지 한 번도 다시 밟지 않으면 `다시 밟은 칸 없음`을 출력합니다.

**실행 결과**

```text
8번째 이동에서 (0,0)을 다시 밟음
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string moves = "UURRDDLLUR";
        int x = 0;
        int y = 0;

        HashSet<string> visited = new HashSet<string>();
        visited.Add(x + "," + y);

        bool found = false;
        for (int i = 0; i < moves.Length; i++)
        {
            if (moves[i] == 'R') { x++; }
            else if (moves[i] == 'L') { x--; }
            else if (moves[i] == 'U') { y++; }
            else if (moves[i] == 'D') { y--; }

            string key = x + "," + y;
            if (!visited.Add(key))
            {
                Console.WriteLine($"{i + 1}번째 이동에서 ({key})을 다시 밟음");
                found = true;
                break;
            }
        }

        if (!found)
        {
            Console.WriteLine("다시 밟은 칸 없음");
        }
    }
}
```

`Add`가 `false`를 돌려준 첫 순간에 `break`로 멈춥니다. 출발 칸을 먼저 넣어 두어야 8번째 이동에서 출발 칸으로 돌아온 것을 잡습니다.

</details>

### 5. 전선 깔기

로봇이 (0, 0)에서 출발해 경로 `"RRULLDRRD"`를 따라 움직이며, 지나가는 격자점 사이에 전선을 깝니다. 한 칸 움직일 때 전선 1m가 들지만, 이미 전선이 깔린 구간은 어느 방향으로 지나든 다시 깔지 않습니다. 움직인 거리와 필요한 전선의 길이를 출력하세요.

**실행 결과**

```text
움직인 거리: 9m
필요한 전선: 7m
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string moves = "RRULLDRRD";
        int x = 0;
        int y = 0;

        HashSet<string> lines = new HashSet<string>();
        int wire = 0;

        for (int i = 0; i < moves.Length; i++)
        {
            int nx = x;
            int ny = y;
            if (moves[i] == 'R') { nx++; }
            else if (moves[i] == 'L') { nx--; }
            else if (moves[i] == 'U') { ny++; }
            else if (moves[i] == 'D') { ny--; }

            string from = x + "," + y;
            string to = nx + "," + ny;

            if (!lines.Contains(from + ">" + to))
            {
                wire++;
                lines.Add(from + ">" + to);
                lines.Add(to + ">" + from);
            }

            x = nx;
            y = ny;
        }

        Console.WriteLine($"움직인 거리: {moves.Length}m");
        Console.WriteLine($"필요한 전선: {wire}m");
    }
}
```

선의 키를 양쪽 방향으로 넣어 두면 반대로 지나는 구간도 「이미 깔린 구간」으로 알아봅니다. 로봇은 7번째와 8번째 이동에서 처음 두 구간을 다시 지나므로 전선은 7m만 듭니다. 점은 기록하지 않아도 되므로 set은 하나면 충분합니다.

</details>

---

[<< 이전 문서](./16-hash-table-map.md) / [다음 문서 >>](./18-tree.md)

[상위 문서로 돌아가기](./README.md)
