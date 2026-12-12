# Chapter 20 컬렉션 심화

## 학습 목표

- `List<T>`를 컬렉션 이니셜라이저로 만들고, 요소를 찾고 지우고 정렬할 수 있다.
- `foreach`로 순회하면서 요소를 지울 때 생기는 예외를 설명하고, 뒤에서부터 도는 `for`나 `RemoveAll`로 피할 수 있다.
- `Queue<T>`와 `Stack<T>`에서 요소가 나오는 순서를 그림으로 설명하고, 비어 있을 때 생기는 예외를 피해 쓸 수 있다.
- `Dictionary<TKey, TValue>`로 키에 값을 저장하고, `ContainsKey`와 `TryGetValue`로 없는 키를 안전하게 조회할 수 있다.
- `Dictionary`에 값을 추가하는 `Add`와 인덱서의 차이를 설명하고, 개수를 세는 패턴을 쓸 수 있다.
- `HashSet<T>`로 중복을 없애고 포함 여부를 확인할 수 있다.
- `List<T>`에 담은 `struct`를 "꺼내서 고치고 다시 넣기"로 바꿀 수 있다.
- 하려는 일에 맞는 컬렉션을 고를 수 있다.

## 본문

### 23-1 컬렉션 다섯 가지 한눈에

Chapter 18에서 여러 값을 모아 담는 객체를 **컬렉션**이라고 했고, 가장 많이 쓰는 컬렉션으로 `List<T>`를 만났습니다. C#에는 `List<T>` 말고도 쓰임이 다른 컬렉션이 여럿 준비되어 있습니다. 게임에서 자주 쓰는 다섯 가지는 다음과 같습니다.

| 컬렉션 | 담는 방식 | 꺼내는 방법 | 게임에서 쓰는 곳 |
|---|---|---|---|
| `List<T>` | 넣은 순서대로 줄을 세워 담음 | 인덱스 `list[i]` | 몬스터 목록, 파티원 |
| `Queue<T>` | 먼저 넣은 것이 먼저 나옴 | `Dequeue()` | 메시지 대기열, 턴 순서 |
| `Stack<T>` | 나중에 넣은 것이 먼저 나옴 | `Pop()` | 되돌리기 기록 |
| `Dictionary<TKey, TValue>` | 키 하나에 값 하나를 짝지어 담음 | 키 `dict["포션"]` | 아이템 이름별 개수, 몬스터 도감 |
| `HashSet<T>` | 같은 값을 두 번 담지 않음 | 꺼내지 않고 `Contains`로 확인 | 방문한 방, 닉네임 중복 검사 |

다섯 가지 모두 `List<T>`처럼 제네릭 클래스이고, 모두 `System.Collections.Generic` 네임스페이스에 있습니다. 그래서 이 컬렉션들을 쓰는 프로그램은 맨 위에 `using System.Collections.Generic;`을 적습니다.

나머지 네 가지는 `List<T>`와 견주어 보면 이해가 쉽습니다. 먼저 `List<T>`의 기본을 다시 확인합니다. 리스트는 `Add`로 넣을 때마다 늘어나므로 몇 개가 들어올지 미리 알 필요가 없습니다. 몬스터 1000마리를 잡을 때마다 얻은 골드를 기록해 봅니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> goldLog = new List<int>();
        Console.WriteLine($"처음 개수: {goldLog.Count}");

        for (int i = 1; i <= 1000; i++)
        {
            goldLog.Add(i * 10);
        }

        Console.WriteLine($"1000번 Add 후 개수: {goldLog.Count}");
        Console.WriteLine($"첫 요소: {goldLog[0]}");
        Console.WriteLine($"마지막 요소: {goldLog[goldLog.Count - 1]}");
    }
}
```

**실행 결과**

```text
처음 개수: 0
1000번 Add 후 개수: 1000
첫 요소: 10
마지막 요소: 10000
```

- 빈 리스트로 시작해 `Add`를 1000번 불렀더니 `Count`가 1000이 되었습니다. 배열처럼 크기를 정해 두지 않았는데도 모두 들어갔습니다.
- 요소는 넣은 순서대로 0번부터 자리를 잡습니다. 0번은 처음 넣은 10이고, 마지막 999번은 마지막에 넣은 10000입니다.
- 마지막 요소의 인덱스는 `Count - 1`입니다.

### 23-2 컬렉션 이니셜라이저

지금까지는 빈 리스트를 만든 뒤 `Add`를 여러 번 불러 값을 넣었습니다. 처음부터 들어갈 값을 알고 있다면 리스트를 만들면서 바로 넣을 수 있습니다. `List<int> scores = new List<int> { 80, 95, 70 };`처럼 `new List<int>` 뒤에 중괄호를 열고 값을 쉼표로 나열합니다.

이렇게 만들면서 요소를 넣는 문법을 **컬렉션 이니셜라이저**라고 합니다. 컴파일러는 이 한 줄을 빈 리스트를 만들고 `Add(80)`, `Add(95)`, `Add(70)`을 차례로 부르는 코드로 바꿉니다. 그래서 결과는 `Add`를 세 번 쓴 것과 같습니다. 배열의 `int[] scores = { 80, 95, 70 };`과 모양이 비슷하지만 `new List<int>`를 생략할 수는 없습니다.

중괄호 안에는 값을 만드는 식이라면 무엇이든 쓸 수 있습니다. `List<Monster>`라면 `new Monster(...)`를 나열합니다. 이미 있는 리스트에 여러 요소를 한꺼번에 붙일 때는 **`AddRange`**를 씁니다. 괄호 안에 배열이나 다른 리스트를 넘기면 그 요소들이 순서대로 맨 뒤에 붙습니다.

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        List<int> scores = new List<int> { 80, 95, 70 };
        Console.WriteLine($"점수 {scores.Count}개, 첫 점수 {scores[0]}");

        List<Monster> monsters = new List<Monster>
        {
            new Monster("슬라임", 30),
            new Monster("고블린", 50),
            new Monster("오크", 120)
        };
        foreach (Monster m in monsters)
        {
            Console.WriteLine($"{m.Name} HP {m.Hp}");
        }

        List<string> bag = new List<string> { "포션", "검" };
        string[] chest = { "방패", "열쇠" };
        bag.AddRange(chest);
        Console.WriteLine($"상자를 연 뒤 {bag.Count}개: {string.Join(", ", bag)}");

        List<string> loot = new List<string> { "포션", "포션" };
        bag.AddRange(loot);
        Console.WriteLine($"전리품을 넣은 뒤 {bag.Count}개: {string.Join(", ", bag)}");
    }
}
```

**실행 결과**

```text
점수 3개, 첫 점수 80
슬라임 HP 30
고블린 HP 50
오크 HP 120
상자를 연 뒤 4개: 포션, 검, 방패, 열쇠
전리품을 넣은 뒤 6개: 포션, 검, 방패, 열쇠, 포션, 포션
```

- `scores`는 만들어지자마자 요소 3개를 가지고 있습니다. 첫 요소는 중괄호 안에 처음 적은 80입니다.
- `monsters`는 중괄호 안에서 `new Monster(...)`로 만든 객체 세 개를 담았습니다. 요소가 길 때는 한 줄에 하나씩 적고, 마지막 요소 뒤에는 쉼표를 적지 않습니다.
- `AddRange(chest)`는 배열 `chest`의 요소 `방패`, `열쇠`를 차례로 맨 뒤에 붙였습니다. `AddRange(loot)`처럼 리스트를 넘겨도 됩니다.
- Chapter 07의 `string.Join`은 배열뿐 아니라 리스트도 받아 요소를 구분 문자로 이어 줍니다. 리스트 내용을 한 줄로 확인할 때 편합니다.

### 23-3 찾고 지우기

리스트에 든 값을 찾고 지우는 메서드는 다음과 같습니다. Chapter 18의 `Contains`, `RemoveAt`과 함께 쓰면 리스트의 거의 모든 수정을 할 수 있습니다.

| 메서드 | 하는 일 | 돌려주는 값 |
|---|---|---|
| `IndexOf(값)` | 그 값이 처음 나오는 인덱스를 찾음 | 인덱스, 없으면 `-1` |
| `Remove(값)` | 그 값을 앞에서부터 찾아 처음 하나만 지움 | 지웠으면 `true`, 없으면 `false` |
| `Clear()` | 요소를 모두 지움 | 없음 |

`RemoveAt`은 "몇 번째"를 알 때, `Remove`는 "어떤 값"을 알 때 씁니다. `Remove`가 `bool`을 돌려주므로 정말 지워졌는지 확인할 수 있습니다.

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        List<string> bag = new List<string> { "포션", "검", "포션", "열쇠" };
        Console.WriteLine($"가방: {string.Join(", ", bag)}");
        Console.WriteLine($"포션 위치: {bag.IndexOf("포션")}");
        Console.WriteLine($"방패 위치: {bag.IndexOf("방패")}");

        bool removed = bag.Remove("포션");
        Console.WriteLine($"포션 지움: {removed}, 가방: {string.Join(", ", bag)}");
        removed = bag.Remove("방패");
        Console.WriteLine($"방패 지움: {removed}, 가방: {string.Join(", ", bag)}");

        bag.Clear();
        Console.WriteLine($"Clear 후 개수: {bag.Count}");

        Monster slime = new Monster("슬라임", 30);
        List<Monster> monsters = new List<Monster> { slime, new Monster("고블린", 50) };
        Console.WriteLine($"내용이 같은 새 객체로 지움: {monsters.Remove(new Monster("슬라임", 30))}");
        Console.WriteLine($"slime 변수로 지움: {monsters.Remove(slime)}");
        Console.WriteLine($"남은 몬스터: {monsters.Count}마리");
    }
}
```

**실행 결과**

```text
가방: 포션, 검, 포션, 열쇠
포션 위치: 0
방패 위치: -1
포션 지움: True, 가방: 검, 포션, 열쇠
방패 지움: False, 가방: 검, 포션, 열쇠
Clear 후 개수: 0
내용이 같은 새 객체로 지움: False
slime 변수로 지움: True
남은 몬스터: 1마리
```

- `포션`은 0번과 2번에 있지만 `IndexOf`는 처음 나온 0을 돌려줍니다. 없는 `방패`는 -1입니다. 인덱스는 0 이상이므로 -1은 "못 찾음"으로 읽습니다.
- `Remove("포션")`은 앞쪽 포션 하나만 지웠습니다. 두 번째 포션은 남아 있습니다. 같은 값을 모두 지우려면 Chapter 19의 `RemoveAll(x => x == "포션")`을 씁니다.
- 없는 값을 `Remove`해도 예외는 나지 않고 `false`만 돌아옵니다.
- `Clear` 뒤에는 리스트가 비어 `Count`가 0입니다. 리스트 객체는 그대로 있으므로 다시 `Add`할 수 있습니다.

마지막 세 줄이 중요합니다. `Monster`는 클래스이므로 참조 형식입니다. `Remove`와 `IndexOf`는 Chapter 17-12에서 본 클래스의 `==`처럼 같은 객체를 가리키는지를 비교합니다. `new Monster("슬라임", 30)`은 이름과 HP가 같아도 리스트에 든 객체와 다른 새 객체이므로 찾지 못해 `False`가 나왔습니다. 리스트에 넣었던 바로 그 객체를 가리키는 `slime`으로 지워야 `True`가 됩니다. 객체를 이름으로 찾아 지우고 싶다면 `RemoveAll(m => m.Name == "슬라임")`처럼 조건을 넘깁니다.

### 23-4 정렬과 변환

리스트를 정렬하고 뒤집고 배열로 바꾸는 메서드입니다.

| 메서드 | 하는 일 |
|---|---|
| `Sort()` | 요소를 작은 것부터 정렬함, 리스트 자신이 바뀜 |
| `Reverse()` | 요소의 순서를 거꾸로 뒤집음, 리스트 자신이 바뀜 |
| `ToArray()` | 같은 요소를 담은 새 배열을 만들어 돌려줌 |

Chapter 07의 `Array.Sort(arr)`, `Array.Reverse(arr)`는 배열을 인자로 넘겼지만 리스트는 `scores.Sort()`처럼 리스트 뒤에 점을 찍고 부릅니다. 인자 없는 `Sort()`는 숫자는 작은 수부터, 문자열은 사전 순으로 정렬합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> scores = new List<int> { 80, 95, 70, 88 };
        scores.Sort();
        Console.WriteLine($"Sort 후: {string.Join(" ", scores)}");
        scores.Reverse();
        Console.WriteLine($"Reverse 후: {string.Join(" ", scores)}");

        List<string> names = new List<string> { "오크", "고블린", "슬라임", "박쥐" };
        names.Sort();
        Console.WriteLine($"이름 순: {string.Join(" ", names)}");

        int[] copy = scores.ToArray();
        copy[0] = 0;
        Console.WriteLine($"배열 {copy.Length}칸, copy[0] = {copy[0]}, scores[0] = {scores[0]}");
    }
}
```

**실행 결과**

```text
Sort 후: 70 80 88 95
Reverse 후: 95 88 80 70
이름 순: 고블린 박쥐 슬라임 오크
배열 4칸, copy[0] = 0, scores[0] = 95
```

- `Sort()` 뒤에 점수가 작은 것부터 놓였고, `Reverse()`로 뒤집어 큰 것부터 놓였습니다. 큰 것부터 정렬할 때는 이렇게 `Sort()` 다음에 `Reverse()`를 부릅니다.
- 문자열은 가나다순으로 정렬되었습니다.
- `ToArray()`가 만든 `copy`는 리스트와 따로 있는 새 배열입니다. `copy[0]`을 0으로 바꿔도 `scores[0]`은 95 그대로입니다. 배열을 받는 메서드에 리스트의 내용을 넘길 때 씁니다.

`Sort()`가 정렬하려면 두 요소 가운데 어느 쪽이 작은지 알아야 합니다. `int`와 `string`은 Chapter 21-8의 `IComparable<T>`을 구현하고 있어 비교 방법을 압니다. 내가 만든 `Monster`는 비교 방법이 없습니다. 이런 리스트에 `Sort()`를 부르면 어떻게 되는지 확인합니다.

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        List<Monster> monsters = new List<Monster>
        {
            new Monster("오크", 120),
            new Monster("슬라임", 30),
            new Monster("고블린", 50)
        };

        monsters.Sort();

        foreach (Monster m in monsters)
        {
            Console.WriteLine($"{m.Name} HP {m.Hp}");
        }
    }
}
```

**실행 결과**

```text
Unhandled exception. System.InvalidOperationException: Failed to compare two elements in the array.
 ---> System.ArgumentException: At least one object must implement IComparable.
```

- 빌드는 되지만 실행하면 `InvalidOperationException`이 납니다. 메시지는 "배열의 두 요소를 비교하지 못했다"는 뜻입니다.
- 둘째 줄의 `--->` 뒤는 이 예외의 원인이 된 예외입니다. "적어도 한 객체는 `IComparable`을 구현해야 한다"는 뜻으로, `Monster`에 비교 방법이 없다는 것이 진짜 원인입니다.

고치는 방법은 두 가지입니다. 하나는 Chapter 21-9처럼 `Monster`가 `IComparable<Monster>`를 구현해 `CompareTo`를 정의하는 것입니다. 그러면 인자 없는 `Sort()`가 그 `CompareTo`로 정렬합니다. 다른 하나는 Chapter 22-10처럼 비교 방법을 람다로 넘기는 것입니다. 위 프로그램의 `monsters.Sort();`를 `monsters.Sort((a, b) => a.Hp.CompareTo(b.Hp));`로 바꾸면 HP가 낮은 몬스터부터 정렬됩니다.

```text
슬라임 HP 30
고블린 HP 50
오크 HP 120
```

정렬 기준이 하나로 정해져 있으면 `IComparable<T>`을 구현하고, 상황마다 기준이 달라지면 람다를 넘깁니다.

### 23-5 순회 중에 지우면

전투가 끝나면 쓰러진 몬스터를 리스트에서 지워야 합니다. 몬스터들의 HP를 담은 리스트에서 HP가 0인 요소를 지운다고 합시다. 가장 먼저 떠오르는 방법은 `foreach`로 돌면서 0인 요소를 `Remove`하는 것입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> hps = new List<int> { 30, 0, 0, 50 };

        foreach (int hp in hps)
        {
            if (hp <= 0)
            {
                Console.WriteLine("HP가 0인 몬스터 제거");
                hps.Remove(hp);
            }
        }

        Console.WriteLine($"남은 몬스터: {hps.Count}마리");
    }
}
```

**실행 결과**

```text
HP가 0인 몬스터 제거
Unhandled exception. System.InvalidOperationException: Collection was modified; enumeration operation may not execute.
   at System.Collections.Generic.List`1.Enumerator.MoveNext()
   at Program.Main() in ...\Program.cs:line 10
```

- 첫 번째 0을 지운 다음 `foreach`가 다음 요소로 넘어가려는 순간 `InvalidOperationException`이 났습니다. 메시지는 "컬렉션이 수정되었다. 열거 작업을 계속할 수 없다"는 뜻입니다.
- 셋째 줄의 `MoveNext`는 `foreach`가 다음 요소로 넘어갈 때 부르는 메서드이고, 10번 줄은 `foreach` 줄입니다. `Remove`한 줄이 아니라 그 다음 회차를 시작하는 `foreach`에서 예외가 납니다.

`foreach`는 리스트의 몇 번째 요소까지 꺼냈는지 기억하면서 돕니다. 도는 도중에 요소가 빠지면 뒤 요소가 한 칸씩 당겨져 기억해 둔 위치가 엉뚱한 요소를 가리킵니다. 그래서 리스트는 `foreach` 도중에 요소가 늘거나 줄면 예외를 던져 잘못된 결과를 막습니다. `foreach` 안에서는 그 리스트에 `Add`, `Remove`, `RemoveAt`, `Clear`를 하지 않습니다.

지우면서 돌아야 할 때는 다음 두 방법을 씁니다.

- 인덱스를 쓰는 `for`로 **뒤에서부터** 돕니다. 뒤쪽 요소를 지우면 당겨지는 요소는 이미 검사한 것들뿐이라 건너뛰는 요소가 없습니다.
- Chapter 19의 `RemoveAll(조건)`을 씁니다. 리스트가 알아서 조건에 맞는 요소를 모두 지우고, 지운 개수를 돌려줍니다.

`for`를 앞에서부터 돌면 예외는 나지 않지만 요소를 건너뛸 수 있습니다. 세 방법을 같은 HP 목록에 적용해 비교합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> a = new List<int> { 30, 0, 0, 50 };
        for (int i = 0; i < a.Count; i++)
        {
            if (a[i] <= 0)
            {
                a.RemoveAt(i);
            }
        }
        Console.WriteLine($"앞에서부터 for: {string.Join(" ", a)}");

        List<int> b = new List<int> { 30, 0, 0, 50 };
        for (int i = b.Count - 1; i >= 0; i--)
        {
            if (b[i] <= 0)
            {
                b.RemoveAt(i);
            }
        }
        Console.WriteLine($"뒤에서부터 for: {string.Join(" ", b)}");

        List<int> c = new List<int> { 30, 0, 0, 50 };
        int removed = c.RemoveAll(hp => hp <= 0);
        Console.WriteLine($"RemoveAll, {removed}개 지움: {string.Join(" ", c)}");
    }
}
```

**실행 결과**

```text
앞에서부터 for: 30 0 50
뒤에서부터 for: 30 50
RemoveAll, 2개 지움: 30 50
```

- 앞에서부터 돈 `for`는 0 하나를 남겼습니다.
- 뒤에서부터 돈 `for`와 `RemoveAll`은 0 두 개를 모두 지웠습니다.

앞에서부터 돌 때 0이 남은 까닭은 다음 그림과 같습니다.

```text
i = 1 검사   [0]30 [1]0 [2]0 [3]50     1번이 0 → RemoveAt(1)
지운 뒤      [0]30 [1]0 [2]50          2번에 있던 0이 1번으로 당겨짐
i = 2 검사   [0]30 [1]0 [2]50          1번의 0은 검사하지 않고 지나감
```

뒤에서부터 돌면 3번, 2번, 1번 순서로 검사합니다. 2번을 지우면 당겨지는 것은 이미 검사한 3번의 50뿐이고, 다음에 검사할 1번의 자리는 그대로입니다. 조건만으로 지울 수 있다면 `RemoveAll`이 가장 짧고, 지우면서 다른 일도 해야 한다면 뒤에서부터 도는 `for`를 씁니다. `List<Monster>`라면 Chapter 22-10처럼 `monsters.RemoveAll(m => m.Hp <= 0)`으로 씁니다.

### 23-6 `Queue<T>`

상점 앞에 손님이 줄을 섰습니다. 먼저 온 손님이 먼저 들어가고, 새로 온 손님은 줄 맨 뒤에 섭니다. 이런 줄을 프로그램으로 옮긴 컬렉션이 **큐**(queue) `Queue<T>`입니다.

| 메서드 | 하는 일 |
|---|---|
| `Enqueue(값)` | 값을 줄 맨 뒤에 넣음 |
| `Dequeue()` | 줄 맨 앞의 값을 꺼내 돌려줌, 꺼낸 값은 큐에서 빠짐 |
| `Count` | 줄에 선 요소 개수 |

먼저 넣은 것이 먼저 나온다는 뜻으로 영어 첫 글자를 따서 **FIFO**(First In, First Out)라고 부릅니다. 큐는 리스트와 달리 `queue[1]`처럼 중간 요소를 인덱스로 꺼낼 수 없습니다. 맨 앞에서만 꺼낼 수 있다는 제한이 있어서, 순서를 지켜야 하는 일에 쓰면 실수로 순서를 어길 수가 없습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<string> line = new Queue<string>();
        line.Enqueue("Jinwoo");
        line.Enqueue("Kim");
        line.Enqueue("Lee");
        Console.WriteLine($"줄 선 손님: {line.Count}명");

        Console.WriteLine($"{line.Dequeue()} 입장");
        Console.WriteLine($"{line.Dequeue()} 입장");

        line.Enqueue("Park");
        Console.WriteLine("Park이 줄 맨 뒤에 섬");

        Console.WriteLine($"{line.Dequeue()} 입장");
        Console.WriteLine($"{line.Dequeue()} 입장");
        Console.WriteLine($"남은 손님: {line.Count}명");
    }
}
```

**실행 결과**

```text
줄 선 손님: 3명
Jinwoo 입장
Kim 입장
Park이 줄 맨 뒤에 섬
Lee 입장
Park 입장
남은 손님: 0명
```

- 넣은 순서 `Jinwoo`, `Kim`, `Lee` 그대로 `Dequeue`되었습니다.
- 중간에 들어온 `Park`은 아직 남아 있던 `Lee` 뒤에 섰으므로 `Lee` 다음에 나왔습니다.
- `Dequeue`는 값을 돌려주면서 큐에서 빼므로 네 번 꺼낸 뒤 `Count`가 0입니다.

큐 안의 모습을 그림으로 보면 다음과 같습니다. 왼쪽이 맨 앞, 오른쪽이 맨 뒤입니다.

```text
                     맨 앞               맨 뒤
Enqueue 3번          [Jinwoo] [Kim] [Lee]          ← 뒤로 들어옴
Dequeue 2번          [Lee]                         → Jinwoo, Kim 순서로 앞에서 나감
Enqueue("Park")      [Lee] [Park]
Dequeue 2번          (비어 있음)                   → Lee, Park
```

### 23-7 `Queue<T>` 더 쓰기

게임 화면 아래쪽에 메시지를 한 줄씩 띄운다고 합시다. 전투 중에 메시지가 한꺼번에 여러 개 생기면 큐에 넣어 두고, 하나씩 꺼내 보여 줍니다. 이때 쓰는 기능이 더 있습니다.

| 기능 | 하는 일 |
|---|---|
| `Peek()` | 맨 앞의 값을 돌려주지만 꺼내지는 않음 |
| `while (queue.Count > 0)` | 큐가 빌 때까지 하나씩 꺼내는 반복 |
| `TryDequeue(out T item)` | 꺼낼 값이 있으면 `item`에 담고 `true`, 비어 있으면 `false` |

`TryDequeue`는 Chapter 08의 `int.TryParse`와 같은 모양입니다. 성공했는지는 `bool`로 돌려주고, 꺼낸 값은 `out` 매개변수로 넘겨 줍니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<string> messages = new Queue<string>();
        messages.Enqueue("슬라임이 나타났다!");
        messages.Enqueue("용사의 공격! 12 피해");
        messages.Enqueue("슬라임을 쓰러뜨렸다!");

        Console.WriteLine($"다음 메시지: {messages.Peek()}");
        Console.WriteLine($"Peek 후 개수: {messages.Count}");

        while (messages.Count > 0)
        {
            string message = messages.Dequeue();
            Console.WriteLine($"[메시지] {message}");
        }
        Console.WriteLine($"다 꺼낸 뒤 개수: {messages.Count}");

        if (messages.TryDequeue(out string next))
        {
            Console.WriteLine($"꺼냄: {next}");
        }
        else
        {
            Console.WriteLine("대기열이 비었습니다.");
        }
    }
}
```

**빌드 경고**

```text
Program.cs(23,37): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

**실행 결과**

```text
다음 메시지: 슬라임이 나타났다!
Peek 후 개수: 3
[메시지] 슬라임이 나타났다!
[메시지] 용사의 공격! 12 피해
[메시지] 슬라임을 쓰러뜨렸다!
다 꺼낸 뒤 개수: 0
대기열이 비었습니다.
```

- `Peek`으로 맨 앞 메시지를 미리 보았지만 `Count`는 3 그대로입니다. 다음 차례가 누구인지 확인만 할 때 씁니다.
- `while (messages.Count > 0)`은 큐가 빌 때까지 돌면서 넣은 순서대로 메시지를 꺼냈습니다. 큐를 모두 처리하는 가장 흔한 모양입니다.
- 빈 큐에 `TryDequeue`를 불렀더니 `false`가 돌아와 `else`로 갔습니다. 예외는 나지 않습니다.
- 경고 CS8600은 `out string next` 자리에 나옵니다. Chapter 03-3에서 본 `ReadLine`의 경고와 같은 종류로, 큐가 비어 꺼낼 것이 없으면 `next`에 `null`이 들어갈 수 있다는 알림입니다. 실행에는 문제가 없습니다. 이 경고를 없애는 방법은 Chapter 28에서 다룹니다.

`Count`를 확인하지 않고 빈 큐에서 `Dequeue`나 `Peek`을 부르면 예외가 납니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<string> messages = new Queue<string>();
        messages.Enqueue("슬라임이 나타났다!");

        Console.WriteLine(messages.Dequeue());
        Console.WriteLine(messages.Dequeue());
    }
}
```

**실행 결과**

```text
슬라임이 나타났다!
Unhandled exception. System.InvalidOperationException: Queue empty.
   at System.Collections.Generic.Queue`1.ThrowForEmptyQueue()
   at System.Collections.Generic.Queue`1.Dequeue()
   at Program.Main() in ...\Program.cs:line 12
```

- 메시지 하나를 꺼낸 뒤 두 번째 `Dequeue`에서 `InvalidOperationException`이 났습니다. 메시지 `Queue empty.`는 "큐가 비었다"는 뜻입니다.
- 꺼내기 전에 `Count > 0`을 확인하거나 `TryDequeue`를 쓰면 이 예외를 피할 수 있습니다.

큐는 턴 순서에도 씁니다. 차례가 된 캐릭터를 `Dequeue`로 꺼내 행동시키고, 행동이 끝나면 다시 `Enqueue`로 맨 뒤에 세우면 용사, 슬라임, 고블린이 돌아가며 차례를 가집니다.

### 23-8 `Stack<T>`

접시를 쌓을 때는 맨 위에 올리고, 꺼낼 때도 맨 위에서 꺼냅니다. 가장 나중에 올린 접시가 가장 먼저 나옵니다. 이 모양을 프로그램으로 옮긴 컬렉션이 **스택**, `Stack<T>`입니다.

| 메서드 | 하는 일 |
|---|---|
| `Push(값)` | 값을 맨 위에 올림 |
| `Pop()` | 맨 위의 값을 꺼내 돌려줌, 꺼낸 값은 스택에서 빠짐 |
| `Count` | 쌓인 요소 개수 |

나중에 넣은 것이 먼저 나온다는 뜻으로 **LIFO**(Last In, First Out)라고 부릅니다. 스택도 큐처럼 인덱스로 중간 요소를 꺼낼 수 없고, 맨 위에서만 넣고 뺍니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Stack<string> plates = new Stack<string>();
        plates.Push("빨간 접시");
        plates.Push("파란 접시");
        plates.Push("노란 접시");
        Console.WriteLine($"쌓인 접시: {plates.Count}개");

        Console.WriteLine($"{plates.Pop()} 꺼냄");

        plates.Push("초록 접시");
        Console.WriteLine("초록 접시를 맨 위에 올림");

        Console.WriteLine($"{plates.Pop()} 꺼냄");
        Console.WriteLine($"{plates.Pop()} 꺼냄");
        Console.WriteLine($"{plates.Pop()} 꺼냄");
        Console.WriteLine($"남은 접시: {plates.Count}개");
    }
}
```

**실행 결과**

```text
쌓인 접시: 3개
노란 접시 꺼냄
초록 접시를 맨 위에 올림
초록 접시 꺼냄
파란 접시 꺼냄
빨간 접시 꺼냄
남은 접시: 0개
```

- 마지막에 올린 `노란 접시`가 가장 먼저 나왔습니다.
- 그 뒤에 올린 `초록 접시`는 맨 위에 놓였으므로 바로 다음에 나왔습니다.
- 처음 올린 `빨간 접시`는 맨 아래에 깔려 있다가 가장 나중에 나왔습니다.

```text
Push 3번           Pop 1번            Push(초록)         Pop 3번
┌──────────┐                         ┌──────────┐
│ 노란 접시 │ ← 위  → 노란 접시        │ 초록 접시 │ ← 위   → 초록, 파란, 빨간
├──────────┤      ┌──────────┐       ├──────────┤
│ 파란 접시 │      │ 파란 접시 │ ← 위  │ 파란 접시 │
├──────────┤      ├──────────┤       ├──────────┤
│ 빨간 접시 │      │ 빨간 접시 │       │ 빨간 접시 │       (비어 있음)
└──────────┘      └──────────┘       └──────────┘
```

큐는 들어온 쪽의 반대편에서 나가고, 스택은 들어온 쪽으로 다시 나갑니다. 같은 값을 같은 순서로 넣어도 큐는 넣은 순서대로, 스택은 넣은 순서의 거꾸로 나옵니다.

### 23-9 `Stack<T>` 더 쓰기

스택에도 큐와 같은 이름의 기능이 있습니다.

| 기능 | 하는 일 |
|---|---|
| `Peek()` | 맨 위의 값을 돌려주지만 꺼내지는 않음 |
| 빈 스택에서 `Pop()`, `Peek()` | 큐와 같은 `InvalidOperationException`, 메시지는 `Stack empty.` |
| `TryPop(out T item)` | 꺼낼 값이 있으면 `item`에 담고 `true`, 비어 있으면 `false` |

빈 스택의 예외는 큐와 마찬가지로 꺼내기 전에 `Count`를 확인하거나 `TryPop`을 써서 피합니다.

스택을 가장 많이 쓰는 곳은 **되돌리기**입니다. 일직선 길 위에서 용사가 움직일 때마다 움직이기 전 위치를 스택에 `Push`해 둡니다. 되돌리기를 하면 `Pop`으로 가장 최근 위치를 꺼내 돌아갑니다. 가장 나중에 한 일을 가장 먼저 되돌려야 하므로 스택이 딱 맞습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int position = 0;
        Stack<int> history = new Stack<int>();
        int[] moves = { 3, 2, -1 };

        foreach (int move in moves)
        {
            history.Push(position);
            position = position + move;
            Console.WriteLine($"{move}칸 이동 → 위치 {position}");
        }

        Console.WriteLine($"되돌릴 수 있는 횟수: {history.Count}, 바로 전 위치: {history.Peek()}");

        for (int i = 0; i < 4; i++)
        {
            if (history.Count == 0)
            {
                Console.WriteLine("더 되돌릴 수 없습니다.");
            }
            else
            {
                position = history.Pop();
                Console.WriteLine($"되돌리기 → 위치 {position}");
            }
        }
    }
}
```

**실행 결과**

```text
3칸 이동 → 위치 3
2칸 이동 → 위치 5
-1칸 이동 → 위치 4
되돌릴 수 있는 횟수: 3, 바로 전 위치: 5
되돌리기 → 위치 5
되돌리기 → 위치 3
되돌리기 → 위치 0
더 되돌릴 수 없습니다.
```

- 세 번 움직이는 동안 이동 전 위치 0, 3, 5가 차례로 쌓였습니다. 맨 위는 마지막에 넣은 5이므로 `Peek`이 5를 돌려주었습니다.
- 되돌리기는 5, 3, 0 순서로 위치를 꺼냈습니다. 움직인 순서의 거꾸로 돌아갑니다.
- 네 번째 되돌리기에서는 `Count`가 0이라 `Pop`을 부르지 않고 안내만 했습니다.

```text
이동         스택 안, 오른쪽이 맨 위       현재 위치
3칸          [0]                           3
2칸          [0] [3]                       5
-1칸         [0] [3] [5]                   4
되돌리기     [0] [3]          ← 5를 꺼냄   5
되돌리기     [0]              ← 3을 꺼냄   3
되돌리기     비어 있음        ← 0을 꺼냄   0
```

같은 원리로 문자열을 뒤집을 수도 있습니다. 문자를 앞에서부터 하나씩 `Push`한 뒤 모두 `Pop`하면 마지막 문자부터 나오므로 거꾸로 된 문자열이 됩니다.

### 23-10 `Dictionary<TKey, TValue>`

인벤토리에 포션이 몇 개 있는지 알고 싶습니다. 아이템 이름과 개수를 리스트 두 개에 나누어 담으면 `포션`의 인덱스를 먼저 찾고, 그 인덱스로 개수 리스트를 읽어야 합니다. 이름만 대면 바로 개수가 나오는 편이 훨씬 편합니다.

**딕셔너리** `Dictionary<TKey, TValue>`는 **키**와 **값**을 한 쌍으로 담는 컬렉션입니다. 키는 값을 찾을 때 쓰는 이름표이고, 값은 그 이름표에 붙은 데이터입니다. 국어사전에서 단어로 뜻을 찾듯이 키로 값을 찾습니다. 타입 매개변수는 두 개로, `TKey`는 키의 타입, `TValue`는 값의 타입입니다. 아이템 이름으로 개수를 찾는 인벤토리는 `Dictionary<string, int>`입니다.

```text
Dictionary<string, int> inventory

  키 string        값 int
┌──────────┐     ┌──────┐
│  "포션"   │ ──→ │  3   │
├──────────┤     ├──────┤
│  "열쇠"   │ ──→ │  1   │
└──────────┘     └──────┘
```

값을 넣고 읽을 때는 배열의 인덱스 자리에 키를 씁니다. 이렇게 대괄호로 요소에 접근하는 문법을 **인덱서**라고 합니다.

| 쓰는 법 | 하는 일 |
|---|---|
| `inventory["포션"] = 3;` | 키 `"포션"`에 값 3을 넣음 |
| `inventory["포션"]` | 키 `"포션"`의 값을 읽음 |
| `inventory.Count` | 담긴 키와 값 쌍의 개수 |

딕셔너리도 컬렉션 이니셜라이저로 만들 수 있습니다. 쌍 하나를 `{ 키, 값 }`으로 묶어 나열합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> inventory = new Dictionary<string, int>();
        inventory["포션"] = 3;
        inventory["열쇠"] = 1;

        Console.WriteLine($"포션 {inventory["포션"]}개");
        Console.WriteLine($"열쇠 {inventory["열쇠"]}개");

        inventory["포션"] = inventory["포션"] - 1;
        Console.WriteLine($"포션 하나 사용 → {inventory["포션"]}개");
        Console.WriteLine($"아이템 종류: {inventory.Count}가지");

        Dictionary<string, int> prices = new Dictionary<string, int>
        {
            { "포션", 50 },
            { "검", 300 },
            { "방패", 200 }
        };
        Console.WriteLine($"검 가격: {prices["검"]}골드");
    }
}
```

**실행 결과**

```text
포션 3개
열쇠 1개
포션 하나 사용 → 2개
아이템 종류: 2가지
검 가격: 300골드
```

- `inventory["포션"] = 3;`으로 키 `포션`에 값 3이 들어갔고, `inventory["포션"]`으로 다시 읽었습니다. 인덱스를 찾는 과정 없이 이름으로 바로 읽습니다.
- `inventory["포션"] = inventory["포션"] - 1;`은 오른쪽에서 지금 값 3을 읽고 왼쪽 키에 2를 넣습니다. 변수처럼 값을 바꿀 수 있습니다.
- `Count`는 키 개수입니다. 포션이 2개라도 키는 하나이므로 종류 2가지로 나옵니다.
- `prices`는 이니셜라이저로 쌍 세 개를 넣고 만들었습니다.

딕셔너리에서 키는 겹칠 수 없고, 값은 겹쳐도 됩니다. 포션과 열쇠가 모두 1개일 수는 있지만 `"포션"` 키가 두 개일 수는 없습니다. 키로 문자열을 쓰면 `"포숀"`처럼 오타를 내도 빌드 오류가 나지 않고, 실행해서 그 줄에 닿아야 문제가 드러납니다. 키 타입 자리에 Chapter 14의 `enum`을 넣으면 키는 멤버 몇 개로 정해지고, 오타는 빌드할 때 잡힙니다.

```csharp
using System;
using System.Collections.Generic;

enum Item
{
    Potion,
    Key,
    Sword
}

class Program
{
    static void Main()
    {
        Dictionary<Item, int> inventory = new Dictionary<Item, int>
        {
            { Item.Potion, 3 },
            { Item.Key, 1 }
        };

        inventory[Item.Potion] = inventory[Item.Potion] - 1;
        Console.WriteLine($"{Item.Potion} {inventory[Item.Potion]}개");
        Console.WriteLine($"{Item.Key} {inventory[Item.Key]}개");
        // Console.WriteLine(inventory[Item.Potoin]);
    }
}
```

**실행 결과**

```text
Potion 2개
Key 1개
```

- `Dictionary<Item, int>`는 키가 `Item` 타입이라 `Item.Potion`, `Item.Key`, `Item.Sword` 말고는 키로 넣을 수 없습니다.
- 인덱서와 이니셜라이저는 문자열 키일 때와 똑같이 쓰고, 키 자리에 `"포션"` 대신 `Item.Potion`을 적습니다.

주석으로 막아 둔 마지막 줄을 풀면 `Potion`을 `Potoin`으로 잘못 적은 것이 빌드할 때 오류로 나옵니다.

```text
Program.cs(24,42): error CS0117: 'Item'에는 'Potoin'에 대한 정의가 포함되어 있지 않습니다.
```

문자열 키의 `"포숀"`은 빌드를 통과하지만, `enum` 키의 `Item.Potoin`은 실행하기 전에 막힙니다. 아이템 종류처럼 키가 정해져 있으면 `enum`을 키로 씁니다.

### 23-11 없는 키

리스트에서 없는 인덱스를 읽으면 예외가 났듯이, 딕셔너리에서 없는 키를 인덱서로 읽어도 예외가 납니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> inventory = new Dictionary<string, int>
        {
            { "포션", 3 },
            { "열쇠", 1 }
        };

        Console.WriteLine($"포션 {inventory["포션"]}개");
        Console.WriteLine($"방패 {inventory["방패"]}개");
    }
}
```

**실행 결과**

```text
포션 3개
Unhandled exception. System.Collections.Generic.KeyNotFoundException: The given key '방패' was not present in the dictionary.
   at System.Collections.Generic.Dictionary`2.get_Item(TKey key)
   at Program.Main() in ...\Program.cs:line 15
```

- `방패` 키를 읽는 15번 줄에서 `KeyNotFoundException`이 났습니다. 메시지는 "주어진 키 '방패'가 딕셔너리에 없다"는 뜻이고, 어떤 키가 문제였는지 알려 줍니다.
- ``Dictionary`2``는 타입 매개변수가 두 개인 `Dictionary<TKey, TValue>`의 내부 이름입니다. `get_Item`은 인덱서로 값을 읽는 부분입니다.

없을 수도 있는 키를 읽을 때는 먼저 확인합니다. 방법은 두 가지입니다.

| 메서드 | 하는 일 |
|---|---|
| `ContainsKey(키)` | 그 키가 있으면 `true`, 없으면 `false` |
| `TryGetValue(키, out TValue value)` | 키가 있으면 값을 `value`에 담고 `true`, 없으면 `value`에 기본값을 담고 `false` |

`TryGetValue`도 `int.TryParse`, `TryDequeue`와 같은 모양입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> inventory = new Dictionary<string, int>
        {
            { "포션", 3 },
            { "열쇠", 1 }
        };
        string[] wanted = { "포션", "방패" };

        foreach (string name in wanted)
        {
            if (inventory.ContainsKey(name))
            {
                Console.WriteLine($"ContainsKey: {name} {inventory[name]}개");
            }
            else
            {
                Console.WriteLine($"ContainsKey: {name} 없음");
            }
        }

        foreach (string name in wanted)
        {
            if (inventory.TryGetValue(name, out int count))
            {
                Console.WriteLine($"TryGetValue: {name} {count}개");
            }
            else
            {
                Console.WriteLine($"TryGetValue: {name} 없음, count = {count}");
            }
        }
    }
}
```

**실행 결과**

```text
ContainsKey: 포션 3개
ContainsKey: 방패 없음
TryGetValue: 포션 3개
TryGetValue: 방패 없음, count = 0
```

- 두 방법 모두 `방패`가 없을 때 예외 없이 `없음`을 출력했습니다.
- `ContainsKey`는 키가 있는지만 알려 주므로, 값은 `inventory[name]`으로 한 번 더 읽어야 합니다. 딕셔너리에서 키를 두 번 찾는 셈입니다.
- `TryGetValue`는 키를 한 번 찾아 있는지 확인하는 일과 값을 꺼내는 일을 함께 합니다. 없을 때 `count`에는 `int`의 기본값 0이 들어 있습니다.

값이 필요할 때는 `TryGetValue`를 씁니다. 찾는 일을 한 번만 하고, 확인과 읽기가 한 줄에 붙어 있어 확인을 빠뜨린 채 읽는 실수가 생기지 않습니다. 키가 있는지만 알면 될 때는 `ContainsKey`가 더 짧습니다.

### 23-12 추가와 덮어쓰기

딕셔너리에 쌍을 넣는 방법은 두 가지입니다. 인덱서 `inventory["포션"] = 3;` 말고도 `Add(키, 값)` 메서드가 있습니다. 둘은 이미 있는 키를 만났을 때 다르게 움직입니다. 먼저 `Add`로 같은 키를 두 번 넣어 봅니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> inventory = new Dictionary<string, int>();
        inventory.Add("포션", 3);
        Console.WriteLine("포션 3개 추가");

        inventory.Add("포션", 2);
        Console.WriteLine("포션 2개 추가");
    }
}
```

**실행 결과**

```text
포션 3개 추가
Unhandled exception. System.ArgumentException: An item with the same key has already been added. Key: 포션
   at System.Collections.Generic.Dictionary`2.TryInsert(TKey key, TValue value, InsertionBehavior behavior)
   at System.Collections.Generic.Dictionary`2.Add(TKey key, TValue value)
   at Program.Main() in ...\Program.cs:line 12
```

- 두 번째 `Add`에서 `ArgumentException`이 났습니다. 메시지는 "같은 키를 가진 항목이 이미 추가되었다. 키: 포션"이라는 뜻입니다.
- 포션 2개가 더해지지 않습니다. `Add`는 새 키를 넣을 때만 씁니다.

| 넣는 법 | 키가 없을 때 | 키가 이미 있을 때 |
|---|---|---|
| `dict.Add(키, 값)` | 새 쌍을 넣음 | `ArgumentException` |
| `dict[키] = 값` | 새 쌍을 넣음 | 기존 값을 새 값으로 덮어씀 |

인덱서는 키가 있든 없든 예외가 나지 않지만, 있던 값을 지워 버립니다. 포션 3개가 있는데 `inventory["포션"] = 2;`라고 쓰면 5개가 아니라 2개가 됩니다. 개수를 늘리려면 지금 값을 읽어 더한 값을 넣어야 합니다. 아이템을 주울 때마다 개수를 세는 패턴은 `TryGetValue`로 짧게 쓸 수 있습니다. 키가 없으면 `count`가 0이 되므로 `count + 1`은 처음 주운 아이템에도 맞습니다.

쌍을 지울 때는 `Remove(키)`를 씁니다. 리스트의 `Remove`처럼 지웠으면 `true`, 그 키가 없었으면 `false`를 돌려줍니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> inventory = new Dictionary<string, int>();
        inventory["포션"] = 3;
        inventory["포션"] = 5;
        Console.WriteLine($"인덱서로 두 번 넣은 포션: {inventory["포션"]}개, 종류 {inventory.Count}가지");

        Dictionary<string, int> bag = new Dictionary<string, int>();
        string[] pickups = { "포션", "열쇠", "포션", "검", "포션" };
        foreach (string item in pickups)
        {
            bag.TryGetValue(item, out int count);
            bag[item] = count + 1;
            Console.WriteLine($"{item} 주움 → {item} {bag[item]}개");
        }

        Console.WriteLine($"열쇠 지움: {bag.Remove("열쇠")}");
        Console.WriteLine($"방패 지움: {bag.Remove("방패")}");
        Console.WriteLine($"열쇠가 있나? {bag.ContainsKey("열쇠")}, 종류 {bag.Count}가지");
    }
}
```

**실행 결과**

```text
인덱서로 두 번 넣은 포션: 5개, 종류 1가지
포션 주움 → 포션 1개
열쇠 주움 → 열쇠 1개
포션 주움 → 포션 2개
검 주움 → 검 1개
포션 주움 → 포션 3개
열쇠 지움: True
방패 지움: False
열쇠가 있나? False, 종류 2가지
```

- 인덱서로 3을 넣은 뒤 5를 넣었더니 값은 5가 되고 종류는 1가지입니다. 두 번째 대입은 같은 키의 값을 덮어썼습니다.
- `TryGetValue(item, out int count)`는 여기서 `if` 없이 썼습니다. 돌려주는 `bool`은 쓰지 않고, 있으면 지금 개수, 없으면 0을 `count`로 받는 용도입니다.
- 포션은 세 번 주워 3개, 열쇠와 검은 1개씩이 되었습니다.
- `Remove("열쇠")`는 `True`, 없는 `방패`는 `False`입니다. 열쇠 키가 사라져 종류가 2가지로 줄었습니다.

### 23-13 `Dictionary` 순회

인벤토리 전체를 보여 주려면 딕셔너리를 돌아야 합니다. 딕셔너리를 `foreach`로 돌면 요소 하나가 키와 값 한 쌍이고, 그 타입은 **`KeyValuePair<TKey, TValue>`**입니다. 쌍의 키는 `Key`, 값은 `Value` 프로퍼티로 읽습니다.

| 멤버 | 하는 일 |
|---|---|
| `foreach (KeyValuePair<string, int> pair in dict)` | 쌍을 하나씩 꺼냄 |
| `dict.Keys` | 키만 모은 컬렉션 |
| `dict.Values` | 값만 모은 컬렉션 |
| `dict.Count` | 쌍의 개수 |

딕셔너리는 키로 빠르게 찾도록 만든 컬렉션이라 순서는 약속하지 않습니다. 넣은 순서대로 나올 때가 많지만, 쌍을 지우고 넣다 보면 순서가 바뀝니다. 정해진 순서로 보여 주려면 키를 리스트에 옮겨 20-4의 `Sort()`로 정렬한 뒤, 그 순서대로 딕셔너리에서 값을 읽습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> inventory = new Dictionary<string, int>
        {
            { "포션", 3 },
            { "검", 1 },
            { "열쇠", 2 }
        };

        foreach (KeyValuePair<string, int> pair in inventory)
        {
            Console.WriteLine($"{pair.Key}: {pair.Value}개");
        }

        Console.WriteLine($"종류: {inventory.Count}가지");
        Console.WriteLine($"키 모음: {string.Join(", ", inventory.Keys)}");

        int total = 0;
        foreach (int count in inventory.Values)
        {
            total += count;
        }
        Console.WriteLine($"전체 개수: {total}");

        inventory.Remove("검");
        inventory["방패"] = 1;
        Console.WriteLine("검을 지우고 방패를 넣은 뒤:");
        foreach (KeyValuePair<string, int> pair in inventory)
        {
            Console.WriteLine($"{pair.Key}: {pair.Value}개");
        }

        List<string> names = new List<string>();
        foreach (string name in inventory.Keys)
        {
            names.Add(name);
        }
        names.Sort();
        Console.WriteLine("이름 순:");
        foreach (string name in names)
        {
            Console.WriteLine($"{name}: {inventory[name]}개");
        }
    }
}
```

**실행 결과**

```text
포션: 3개
검: 1개
열쇠: 2개
종류: 3가지
키 모음: 포션, 검, 열쇠
전체 개수: 6
검을 지우고 방패를 넣은 뒤:
포션: 3개
방패: 1개
열쇠: 2개
이름 순:
방패: 1개
열쇠: 2개
포션: 3개
```

- 처음 `foreach`는 쌍마다 `pair.Key`와 `pair.Value`를 출력했습니다.
- `Keys`는 키만 모은 것이라 `string.Join`으로 이어 볼 수 있고, `Values`는 값만 모은 것이라 `foreach`로 더해 전체 개수 6을 구했습니다.
- `방패`는 가장 나중에 넣었는데 맨 뒤가 아니라 지워진 `검`이 있던 자리에 나왔습니다. 딕셔너리는 비어 있는 자리를 다시 쓰기 때문입니다. 출력 순서를 믿고 코드를 짜면 안 되는 이유입니다.
- 키를 `names` 리스트에 옮겨 `Sort()`로 가나다순 정렬한 뒤, `inventory[name]`으로 값을 읽어 이름 순으로 출력했습니다. 딕셔너리 자체의 순서는 그대로이고, 정렬된 것은 리스트입니다.

### 23-14 객체를 값으로 담기

딕셔너리의 값 자리에는 어떤 타입이든 올 수 있습니다. 몬스터 이름을 키로, `Monster` 객체를 값으로 담으면 이름만으로 몬스터의 정보를 꺼내는 몬스터 도감이 됩니다. 키도 문자열일 필요는 없습니다. 아이템마다 번호를 붙여 두었다면 `Dictionary<int, Item>`으로 번호로 아이템을 찾습니다. `Dictionary<string, List<string>>`처럼 값 자리에 리스트를 두면 키 하나에 여러 값을 묶어 둘 수도 있습니다.

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Atk { get; set; }

    public Monster(string name, int hp, int atk)
    {
        Name = name;
        Hp = hp;
        Atk = atk;
    }
}

class Item
{
    public int Id { get; set; }
    public string Name { get; set; }
    public int Price { get; set; }

    public Item(int id, string name, int price)
    {
        Id = id;
        Name = name;
        Price = price;
    }
}

class Program
{
    static void Main()
    {
        Dictionary<string, Monster> monsterTable = new Dictionary<string, Monster>
        {
            { "슬라임", new Monster("슬라임", 30, 5) },
            { "고블린", new Monster("고블린", 50, 8) },
            { "오크", new Monster("오크", 120, 15) }
        };

        if (monsterTable.TryGetValue("고블린", out Monster goblin))
        {
            Console.WriteLine($"{goblin.Name}: HP {goblin.Hp}, 공격력 {goblin.Atk}");
            goblin.Hp = goblin.Hp - 20;
        }
        Console.WriteLine($"표에 든 고블린 HP: {monsterTable["고블린"].Hp}");

        Item[] allItems =
        {
            new Item(101, "포션", 50),
            new Item(201, "검", 300),
            new Item(202, "방패", 200)
        };
        Dictionary<int, Item> itemTable = new Dictionary<int, Item>();
        foreach (Item item in allItems)
        {
            itemTable.Add(item.Id, item);
        }

        int[] ids = { 201, 101, 999 };
        foreach (int id in ids)
        {
            if (itemTable.TryGetValue(id, out Item found))
            {
                Console.WriteLine($"{id}번: {found.Name}, {found.Price}골드");
            }
            else
            {
                Console.WriteLine($"{id}번: 없는 아이템");
            }
        }
    }
}
```

**빌드 경고**

```text
Program.cs(43,49): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(65,47): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

**실행 결과**

```text
고블린: HP 50, 공격력 8
표에 든 고블린 HP: 30
201번: 검, 300골드
101번: 포션, 50골드
999번: 없는 아이템
```

- `monsterTable.TryGetValue("고블린", out Monster goblin)`으로 고블린 객체를 꺼내 HP와 공격력을 출력했습니다.
- `goblin.Hp`를 20 줄였더니 딕셔너리로 다시 읽은 고블린의 HP도 30입니다. 딕셔너리에 든 것은 객체의 참조이고, `goblin`은 그 참조를 복사해 받았으므로 둘이 같은 객체를 가리킵니다. Chapter 17-1에서 본 참조 형식의 성질 그대로입니다.
- `itemTable`은 배열의 아이템을 `Add(item.Id, item)`으로 하나씩 넣어 만들었습니다. 번호 201과 101은 찾았고, 없는 999는 `else`로 갔습니다.
- 두 경고는 20-7과 같은 CS8600입니다. 키가 없으면 `out` 변수에 `null`이 들어가기 때문이고, `TryGetValue`가 `true`일 때만 변수를 쓰므로 실행에는 문제가 없습니다. `out int`처럼 값 형식에는 `null`이 들어갈 수 없어 경고가 나오지 않습니다.

`Dictionary<string, Monster>`에서 키 `"고블린"`과 객체의 `Name` `"고블린"`은 따로 저장된 값입니다. 객체의 `Name`을 바꿔도 키는 바뀌지 않으므로, 키로 쓰는 값은 바꾸지 않을 값으로 고릅니다. 이름이 바뀔 수 있는 대상이라면 번호를 키로 쓰는 편이 안전합니다.

### 23-15 `HashSet<T>`

던전에서 어느 방을 가 보았는지 기록하려고 합니다. 같은 방에 열 번 들어가도 기록은 한 번이면 되고, 궁금한 것은 "이 방에 가 본 적이 있는가"뿐입니다. 이런 데이터에는 **해시셋** `HashSet<T>`을 씁니다. 해시셋은 같은 값을 두 번 담지 않는 컬렉션입니다.

| 멤버 | 하는 일 |
|---|---|
| `Add(값)` | 새 값이면 넣고 `true`, 이미 있으면 넣지 않고 `false` |
| `Contains(값)` | 그 값이 있으면 `true`, 없으면 `false` |
| `Remove(값)` | 그 값을 지우고 `true`, 없으면 `false` |
| `Count` | 담긴 값의 개수 |
| `new HashSet<T>(리스트)` | 리스트나 배열의 값을 중복 없이 담은 해시셋을 만듦 |

리스트의 `Contains`는 요소를 앞에서부터 하나씩 비교하므로 요소가 많을수록 느려집니다. 해시셋은 값으로 자리를 계산해 바로 찾아가므로 요소가 많아도 `Contains`가 빠릅니다. 대신 해시셋에는 순서가 없어 `set[0]`처럼 인덱스로 꺼낼 수 없습니다. 인덱스를 쓰면 `error CS0021: []을 사용하는 인덱싱을 'HashSet<string>' 형식의 식에 적용할 수 없습니다.` 빌드 오류가 납니다. 값을 모두 보려면 `foreach`로 돌지만, 나오는 순서는 딕셔너리처럼 약속되지 않습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        HashSet<string> visited = new HashSet<string>();
        string[] path = { "입구", "복도", "보물방", "복도", "입구", "보스방" };

        foreach (string room in path)
        {
            if (visited.Add(room))
            {
                Console.WriteLine($"{room}: 처음 방문");
            }
            else
            {
                Console.WriteLine($"{room}: 이미 방문함");
            }
        }

        Console.WriteLine($"방문한 방: {visited.Count}곳");
        Console.WriteLine($"보물방에 갔나? {visited.Contains("보물방")}");
        Console.WriteLine($"비밀방에 갔나? {visited.Contains("비밀방")}");

        List<string> nicknames = new List<string> { "Jinwoo", "Kim", "Jinwoo", "Lee", "Kim" };
        HashSet<string> unique = new HashSet<string>(nicknames);
        Console.WriteLine($"닉네임 {nicknames.Count}개 중 서로 다른 것: {unique.Count}개");
    }
}
```

**실행 결과**

```text
입구: 처음 방문
복도: 처음 방문
보물방: 처음 방문
복도: 이미 방문함
입구: 이미 방문함
보스방: 처음 방문
방문한 방: 4곳
보물방에 갔나? True
비밀방에 갔나? False
닉네임 5개 중 서로 다른 것: 3개
```

- 여섯 번 이동했지만 `복도`와 `입구`의 두 번째 `Add`는 `false`를 돌려주어 들어가지 않았습니다. 그래서 `Count`는 4입니다.
- `Add`의 반환값 하나로 "처음인지 확인"과 "기록"을 한꺼번에 했습니다. `Contains`로 확인한 뒤 `Add`하는 두 단계를 한 번에 줄인 것입니다.
- `new HashSet<string>(nicknames)`는 닉네임 다섯 개에서 겹치는 `Jinwoo`, `Kim`을 하나씩만 남겨 3개를 담았습니다. 리스트의 중복을 없앨 때 쓰는 가장 짧은 방법입니다.

새 닉네임을 등록할 때 이미 쓰는 이름인지 검사하는 일도 해시셋이 맞습니다. 등록된 닉네임을 해시셋에 담아 두고 `Add`가 `false`를 돌려주면 "이미 사용 중인 닉네임입니다"를 출력합니다.

### 23-16 `List<T>`에 담은 `struct`

Chapter 15에서 `struct`를 배열에 담으면 `arr[0].X = 7;`로 배열 안의 값을 바로 바꿀 수 있었습니다. 배열과 `List<T>`는 둘 다 `[인덱스]`로 요소를 꺼내지만, `struct`를 담았을 때는 다르게 동작합니다.

- 배열의 요소 `arr[0]`은 배열 안의 칸, 곧 변수 그 자체입니다. `arr[0].X = 7;`은 배열 안의 값을 바로 바꿉니다.
- `List<T>`의 `list[0]`은 **인덱서**라는 특별한 프로퍼티를 부르는 것입니다. 프로퍼티처럼 `get`이 복사본을 돌려주므로 `list[0].X = 7;`은 CS1612 오류가 납니다.

```csharp
using System;
using System.Collections.Generic;

struct Vec2
{
    public float X;
    public float Y;

    public Vec2(float x, float y)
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
        Vec2[] arr = new Vec2[1];
        arr[0].X = 7;
        Console.WriteLine($"배열 arr[0]: {arr[0]}");

        List<Vec2> list = new List<Vec2> { new Vec2(0, 0) };
        // list[0].X = 7;

        Vec2 item = list[0];
        item.X = 7;
        Console.WriteLine($"꺼내서 고친 뒤 list[0]: {list[0]}");

        list[0] = item;
        Console.WriteLine($"다시 넣은 뒤 list[0]: {list[0]}");
    }
}
```

**실행 결과**

```text
배열 arr[0]: (7, 0)
꺼내서 고친 뒤 list[0]: (0, 0)
다시 넣은 뒤 list[0]: (7, 0)
```

- `arr[0].X = 7;`로 배열 안의 칸이 바로 `(7, 0)`이 되었습니다.
- `list[0]`을 `item`에 꺼내 고쳐도 리스트 안의 값은 `(0, 0)`입니다.
- `list[0] = item;`으로 인덱서의 `set`을 불러 다시 넣어야 `(7, 0)`이 됩니다. Chapter 15의 "꺼내서 고치고 다시 넣기"와 같은 방법입니다.

주석으로 막아 둔 `list[0].X = 7;`을 풀면 다음 빌드 오류가 납니다.

**빌드 오류**

```text
Program.cs(30,9): error CS1612: 'List<Vec2>.this[int]'은(는) 변수가 아니므로 해당 반환 값을 수정할 수 없습니다.
```

`this[int]`는 `List<Vec2>`의 인덱서를 가리키는 이름입니다. Chapter 15의 `mover.Position.X = 7;`과 같은 이유로 막힌 것입니다.

| 코드 | 결과 | 이유 |
|---|---|---|
| `arr[0].X = 7;` | 배열 안의 값이 바뀜 | 배열 요소는 변수 그 자체 |
| `list[0].X = 7;` | CS1612 빌드 오류 | 인덱서가 복사본을 돌려줌 |
| `Vec2 item = list[0]; item.X = 7; list[0] = item;` | 리스트 안의 값이 바뀜 | 고친 값을 통째로 다시 넣음 |

담긴 것이 `class` 객체라면 이런 일이 없습니다. `List<Player>`의 `list[0]`이 돌려주는 것은 참조의 복사본이고, 그 참조가 가리키는 객체는 하나뿐이므로 `list[0].Hp = 50;`이 객체를 바로 바꿉니다. `Queue<T>`, `Stack<T>`, `Dictionary<TKey, TValue>`에 담은 `struct`도 꺼낼 때마다 복사본이 나옵니다. 복사본 문제는 `struct`를 담았을 때만 생깁니다.

### 23-17 컬렉션 고르기

같은 일을 여러 컬렉션으로 할 수 있지만, 하려는 일에 맞는 것을 고르면 코드가 짧아지고 실수가 줄어듭니다. 고르는 기준은 데이터를 **어떻게 꺼내 쓰는가**입니다.

| 하려는 일 | 고를 컬렉션 | 자주 하는 실수 |
|---|---|---|
| 순서대로 모아 두고 번호로 꺼냄, 정렬 | `List<T>` | `foreach` 안에서 `Remove`, 이름으로 찾으려고 매번 리스트 전체를 돎 |
| 들어온 순서대로 하나씩 처리 | `Queue<T>` | 빈 큐에서 `Dequeue`, 중간 요소를 꺼내려 함 |
| 가장 최근 것부터 되돌림 | `Stack<T>` | 빈 스택에서 `Pop`, 큐와 꺼내는 순서를 헷갈림 |
| 이름이나 번호로 값을 찾음 | `Dictionary<TKey, TValue>` | 없는 키를 인덱서로 읽음, 있는 키에 `Add`, 순회 순서를 믿음 |
| 중복 없이 모으고 있는지 확인 | `HashSet<T>` | 인덱스나 순서를 기대함 |

RPG에서 흔히 만나는 일을 컬렉션에 짝지어 보면 다음과 같습니다.

| 게임의 일 | 컬렉션 | 이유 |
|---|---|---|
| 인벤토리 아이템 개수 | `Dictionary<string, int>` | 아이템 이름으로 개수를 바로 찾음 |
| 세이브 파일 저장 대기열 | `Queue<string>` | 저장 요청을 들어온 순서대로 처리 |
| 이동 되돌리기 | `Stack<int>` | 가장 최근 이동부터 되돌림 |
| 닉네임 중복 검사 | `HashSet<string>` | 이미 있는지만 빠르게 확인 |
| 화면에 나온 몬스터 | `List<Monster>` | 순서대로 그리고, 쓰러지면 지움 |

배열이 여전히 맞는 곳도 있습니다. 요일 7개, 능력치 표, 맵 타일처럼 개수가 처음부터 정해져 바뀌지 않거나 Chapter 07의 `int[,]` 같은 2차원 격자라면 배열이 가장 단순합니다.

컬렉션을 잘못 고르면 결과는 같아도 속도가 크게 달라질 수 있습니다. 회원 번호 20000개를 리스트와 해시셋에 똑같이 넣고, 번호 20000개가 들어 있는지 `Contains`로 확인하는 데 걸린 시간을 재어 봅니다. `Stopwatch`는 `using System.Diagnostics;`를 적으면 쓸 수 있는 초시계로, `Stopwatch.StartNew()`로 재기 시작하고 `Stop()`으로 멈춘 뒤 `ElapsedMilliseconds`로 걸린 밀리초를 읽습니다.

```csharp
using System;
using System.Collections.Generic;
using System.Diagnostics;

class Program
{
    static void Main()
    {
        List<int> idList = new List<int>();
        HashSet<int> idSet = new HashSet<int>();
        for (int i = 0; i < 20000; i++)
        {
            idList.Add(i);
            idSet.Add(i);
        }

        Stopwatch watch = Stopwatch.StartNew();
        int found = 0;
        for (int i = 0; i < 20000; i++)
        {
            if (idList.Contains(i))
            {
                found++;
            }
        }
        watch.Stop();
        Console.WriteLine($"List.Contains 20000번: {found}개 찾음, {watch.ElapsedMilliseconds}ms");

        watch = Stopwatch.StartNew();
        found = 0;
        for (int i = 0; i < 20000; i++)
        {
            if (idSet.Contains(i))
            {
                found++;
            }
        }
        watch.Stop();
        Console.WriteLine($"HashSet.Contains 20000번: {found}개 찾음, {watch.ElapsedMilliseconds}ms");
    }
}
```

**실행 결과** (한 예)

```text
List.Contains 20000번: 20000개 찾음, 30ms
HashSet.Contains 20000번: 20000개 찾음, 0ms
```

- 두 컬렉션 모두 20000개를 다 찾아 결과는 같습니다.
- 걸린 시간은 컴퓨터마다, 실행할 때마다 다르지만 차이는 늘 큽니다. 리스트는 번호 하나를 찾을 때마다 앞에서부터 비교하므로, 뒤쪽 번호일수록 오래 걸립니다. 해시셋은 번호로 자리를 바로 계산하므로 1ms도 걸리지 않았습니다.
- 개수가 몇십 개라면 차이를 느낄 수 없습니다. 개수가 많고 "있는가"를 자주 묻는다면 해시셋이나 딕셔너리를 고릅니다.

## 연습문제

### 쉬움

#### 1. 점수 정렬

점수 `72, 95, 60, 88, 95`를 컬렉션 이니셜라이저로 리스트에 넣으세요. 작은 순으로 정렬해 출력하고, 뒤집어 큰 순으로 출력한 다음, 큰 순에서 88점이 몇 번째인지 출력하세요.

**입력 예**

없음

**출력 예**

```text
오름차순: 60 72 88 95 95
내림차순: 95 95 88 72 60
88점은 3번째
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> scores = new List<int> { 72, 95, 60, 88, 95 };

        scores.Sort();
        Console.WriteLine($"오름차순: {string.Join(" ", scores)}");

        scores.Reverse();
        Console.WriteLine($"내림차순: {string.Join(" ", scores)}");
        Console.WriteLine($"88점은 {scores.IndexOf(88) + 1}번째");
    }
}
```

- `Sort()` 다음에 `Reverse()`를 부르면 큰 순이 됩니다.
- `IndexOf`는 0부터 세므로 몇 번째인지 말할 때는 1을 더합니다.

</details>

#### 2. 턴 순서

`Queue<string>`에 `용사`, `슬라임`, `고블린`을 넣으세요. 5턴 동안 매 턴 맨 앞 캐릭터를 꺼내 출력하고, 행동이 끝난 캐릭터를 다시 줄 맨 뒤에 넣습니다. 마지막에 다음 차례 캐릭터를 꺼내지 않고 출력하세요.

**입력 예**

없음

**출력 예**

```text
1턴: 용사
2턴: 슬라임
3턴: 고블린
4턴: 용사
5턴: 슬라임
다음 차례: 고블린
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<string> turns = new Queue<string>();
        turns.Enqueue("용사");
        turns.Enqueue("슬라임");
        turns.Enqueue("고블린");

        for (int turn = 1; turn <= 5; turn++)
        {
            string actor = turns.Dequeue();
            Console.WriteLine($"{turn}턴: {actor}");
            turns.Enqueue(actor);
        }

        Console.WriteLine($"다음 차례: {turns.Peek()}");
    }
}
```

- `Dequeue`로 꺼낸 캐릭터를 바로 `Enqueue`하면 세 캐릭터가 돌아가며 차례를 가집니다.
- 꺼내지 않고 보기만 할 때는 `Peek`을 씁니다.

</details>

#### 3. 단어 뒤집기

단어 하나를 입력받아 `Stack<char>`로 뒤집어 출력하세요.

**입력 예**

```text
Dragon
```

**출력 예**

```text
단어: Dragon
뒤집은 단어: nogarD
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Console.Write("단어: ");
        string word = Console.ReadLine();

        Stack<char> stack = new Stack<char>();
        foreach (char c in word)
        {
            stack.Push(c);
        }

        string reversed = "";
        while (stack.Count > 0)
        {
            reversed += stack.Pop();
        }

        Console.WriteLine($"뒤집은 단어: {reversed}");
    }
}
```

- 문자를 앞에서부터 `Push`하면 마지막 문자가 맨 위에 놓입니다.
- 스택이 빌 때까지 `Pop`하면 마지막 문자부터 나오므로 거꾸로 된 문자열이 만들어집니다.

</details>

#### 4. 아이템 개수 조회

인벤토리 `포션 3개, 열쇠 1개, 검 1개`를 `Dictionary<string, int>`로 만드세요. 아이템 이름을 두 번 입력받아, 있으면 개수를, 없으면 `가방에 없습니다.`를 출력합니다. `TryGetValue`를 쓰세요.

**입력 예**

```text
포션
방패
```

**출력 예**

```text
아이템 이름: 포션
포션: 3개
아이템 이름: 방패
방패: 가방에 없습니다.
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, int> inventory = new Dictionary<string, int>
        {
            { "포션", 3 },
            { "열쇠", 1 },
            { "검", 1 }
        };

        for (int i = 0; i < 2; i++)
        {
            Console.Write("아이템 이름: ");
            string name = Console.ReadLine();

            if (inventory.TryGetValue(name, out int count))
            {
                Console.WriteLine($"{name}: {count}개");
            }
            else
            {
                Console.WriteLine($"{name}: 가방에 없습니다.");
            }
        }
    }
}
```

- `inventory[name]`으로 바로 읽으면 `방패`에서 `KeyNotFoundException`이 납니다.
- `TryGetValue`는 키가 있을 때만 `true`를 돌려주고 `count`에 개수를 담습니다.

</details>

#### 5. 서로 다른 닉네임

닉네임 목록 `Jinwoo, Kim, jinwoo, Kim, Lee`를 리스트로 만들고, `HashSet<string>`으로 서로 다른 닉네임의 개수를 구하세요. `Kim`과 `Park`이 있는지도 출력합니다.

**입력 예**

없음

**출력 예**

```text
등록 시도: 5개
서로 다른 닉네임: 4개
Kim 있음: True
Park 있음: False
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> nicknames = new List<string> { "Jinwoo", "Kim", "jinwoo", "Kim", "Lee" };
        HashSet<string> unique = new HashSet<string>(nicknames);

        Console.WriteLine($"등록 시도: {nicknames.Count}개");
        Console.WriteLine($"서로 다른 닉네임: {unique.Count}개");
        Console.WriteLine($"Kim 있음: {unique.Contains("Kim")}");
        Console.WriteLine($"Park 있음: {unique.Contains("Park")}");
    }
}
```

- 겹치는 `Kim`은 하나만 남습니다.
- `Jinwoo`와 `jinwoo`는 대소문자가 달라 다른 문자열이므로 둘 다 남습니다. 그래서 3개가 아니라 4개입니다.

</details>

### 보통

#### 6. 몬스터 처치 횟수

쓰러뜨린 몬스터 이름을 한 줄에 공백으로 구분해 입력받으세요. 몬스터마다 처치 횟수를 세어 이름 가나다순으로 출력하고, 몬스터 종류의 수를 출력합니다.

**입력 예**

```text
슬라임 고블린 슬라임 오크 슬라임 고블린
```

**출력 예**

```text
처치 기록: 슬라임 고블린 슬라임 오크 슬라임 고블린
고블린: 2마리
슬라임: 3마리
오크: 1마리
종류: 3가지
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Console.Write("처치 기록: ");
        string line = Console.ReadLine();
        string[] names = line.Split(' ');

        Dictionary<string, int> kills = new Dictionary<string, int>();
        foreach (string name in names)
        {
            kills.TryGetValue(name, out int count);
            kills[name] = count + 1;
        }

        List<string> kinds = new List<string>();
        foreach (string name in kills.Keys)
        {
            kinds.Add(name);
        }
        kinds.Sort();
        foreach (string name in kinds)
        {
            Console.WriteLine($"{name}: {kills[name]}마리");
        }
        Console.WriteLine($"종류: {kills.Count}가지");
    }
}
```

- `Split(' ')`로 이름을 나눈 뒤 20-12의 개수 세기 패턴으로 셉니다. 처음 나온 이름은 `count`가 0이라 1이 됩니다.
- 딕셔너리의 순서는 약속되지 않으므로 20-13처럼 키를 리스트에 옮겨 `Sort()`로 정렬한 뒤 출력합니다.

</details>

#### 7. 괄호 짝 검사

식을 한 줄씩 입력받아 괄호 `( )`, `[ ]`, `{ }`의 짝이 맞는지 출력하세요. `끝`을 입력하면 끝냅니다. 여는 괄호는 스택에 넣고, 닫는 괄호를 만나면 스택에서 꺼낸 여는 괄호와 종류가 같은지 확인합니다. 괄호가 아닌 문자는 건너뜁니다.

**입력 예**

```text
(hp + 10) * [atk - {def / 2}]
([)]
((a)
a)
끝
```

**출력 예**

```text
식: (hp + 10) * [atk - {def / 2}]
짝이 맞습니다.
식: ([)]
짝이 맞지 않습니다.
식: ((a)
짝이 맞지 않습니다.
식: a)
짝이 맞지 않습니다.
식: 끝
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool IsBalanced(string text)
    {
        string opens = "([{";
        string closes = ")]}";
        Stack<char> stack = new Stack<char>();

        foreach (char c in text)
        {
            if (opens.IndexOf(c) >= 0)
            {
                stack.Push(c);
            }
            else if (closes.IndexOf(c) >= 0)
            {
                if (stack.Count == 0)
                {
                    return false;
                }
                char open = stack.Pop();
                if (opens.IndexOf(open) != closes.IndexOf(c))
                {
                    return false;
                }
            }
        }

        return stack.Count == 0;
    }

    static void Main()
    {
        while (true)
        {
            Console.Write("식: ");
            string text = Console.ReadLine();
            if (text == "끝")
            {
                break;
            }

            if (IsBalanced(text))
            {
                Console.WriteLine("짝이 맞습니다.");
            }
            else
            {
                Console.WriteLine("짝이 맞지 않습니다.");
            }
        }
    }
}
```

- `opens`와 `closes`는 같은 인덱스에 짝이 되는 괄호를 두었습니다. 꺼낸 여는 괄호와 닫는 괄호의 인덱스가 같으면 짝입니다.
- 가장 나중에 연 괄호가 가장 먼저 닫혀야 하므로 스택이 맞습니다. `([)]`는 `[`가 닫히기 전에 `)`가 나와 틀립니다.
- `a)`는 닫는 괄호를 만났을 때 스택이 비어 있어 틀리고, `((a)`는 다 읽은 뒤 스택에 `(`가 남아 틀립니다.

</details>

#### 8. 닉네임 등록

닉네임을 `끝`이 나올 때까지 입력받아 등록하세요. 2글자보다 짧거나 8글자보다 길면 안내를 출력하고, 이미 등록된 닉네임이면 `이미 사용 중인 닉네임입니다.`를 출력합니다. 중복 검사는 `HashSet<string>`으로 하고, 끝나면 등록된 닉네임을 등록한 순서대로 출력하세요.

**입력 예**

```text
Jinwoo
Kim
A
Jinwoo
SuperDragonKnight
Lee
Kim
끝
```

**출력 예**

```text
닉네임: Jinwoo
Jinwoo 등록 완료
닉네임: Kim
Kim 등록 완료
닉네임: A
닉네임은 2글자 이상 8글자 이하로 정하세요.
닉네임: Jinwoo
Jinwoo: 이미 사용 중인 닉네임입니다.
닉네임: SuperDragonKnight
닉네임은 2글자 이상 8글자 이하로 정하세요.
닉네임: Lee
Lee 등록 완료
닉네임: Kim
Kim: 이미 사용 중인 닉네임입니다.
닉네임: 끝
등록된 닉네임 3개: Jinwoo, Kim, Lee
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        HashSet<string> used = new HashSet<string>();
        List<string> order = new List<string>();

        while (true)
        {
            Console.Write("닉네임: ");
            string name = Console.ReadLine();
            if (name == "끝")
            {
                break;
            }

            if (name.Length < 2 || name.Length > 8)
            {
                Console.WriteLine("닉네임은 2글자 이상 8글자 이하로 정하세요.");
            }
            else if (used.Add(name))
            {
                order.Add(name);
                Console.WriteLine($"{name} 등록 완료");
            }
            else
            {
                Console.WriteLine($"{name}: 이미 사용 중인 닉네임입니다.");
            }
        }

        Console.WriteLine($"등록된 닉네임 {order.Count}개: {string.Join(", ", order)}");
    }
}
```

- `used.Add`가 `true`면 처음 보는 닉네임이므로 등록하고, `false`면 이미 있는 닉네임입니다.
- 해시셋은 순서를 약속하지 않으므로 등록한 순서는 리스트 `order`에 따로 담습니다. 검사는 해시셋, 순서는 리스트로 역할을 나눈 것입니다.

</details>

### 어려움

#### 9. 상점과 인벤토리

`Dictionary<string, int>` 세 개로 상점을 만드세요. 가격표는 `포션 50, 검 300, 방패 200`, 상점 재고는 `포션 5, 검 1, 방패 2`, 가방은 `포션 1`이고 처음 골드는 500입니다. `구매 이름 개수`, `판매 이름 개수` 명령을 `끝`이 나올 때까지 처리합니다.

- 구매: 가격표에 없으면 `팔지 않는 물건`, 재고보다 많으면 `재고 부족`, 골드가 모자라면 `골드 부족`을 출력합니다. 성공하면 재고를 줄이고 가방을 늘리고 골드를 뺍니다.
- 판매: 가격표에 없으면 `사지 않는 물건`, 가방의 개수보다 많으면 `가방에 부족`을 출력합니다. 성공하면 가격의 절반씩 골드를 받고, 가방을 줄이고 재고를 늘립니다. 가방에서 0개가 된 아이템은 지웁니다.
- 명령이 세 부분이 아니거나 개수가 1 이상의 정수가 아니면 사용법을 출력합니다.

끝나면 남은 골드와 가방의 아이템을 이름 순으로 출력하세요.

**입력 예**

```text
구매 포션 2
구매 검 2
구매 검 1
구매 방패 1
구매 엘릭서 1
판매 방패 1
판매 열쇠 1
판매 포션 3
끝
```

**출력 예**

```text
명령: 구매 포션 2
포션 2개 구매, 남은 골드 400
명령: 구매 검 2
검: 재고가 부족합니다. 남은 재고 1개
명령: 구매 검 1
검 1개 구매, 남은 골드 100
명령: 구매 방패 1
방패: 골드가 부족합니다. 필요 200, 보유 100
명령: 구매 엘릭서 1
엘릭서: 상점에서 팔지 않는 물건입니다.
명령: 판매 방패 1
방패: 가방에 부족합니다. 보유 0개
명령: 판매 열쇠 1
열쇠: 상점에서 사지 않는 물건입니다.
명령: 판매 포션 3
포션 3개 판매, 75골드 받음, 남은 골드 175
명령: 끝
남은 골드: 175
가방: 검 1개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static Dictionary<string, int> prices = new Dictionary<string, int>
    {
        { "포션", 50 },
        { "검", 300 },
        { "방패", 200 }
    };

    static Dictionary<string, int> stock = new Dictionary<string, int>
    {
        { "포션", 5 },
        { "검", 1 },
        { "방패", 2 }
    };

    static Dictionary<string, int> bag = new Dictionary<string, int>
    {
        { "포션", 1 }
    };

    static int gold = 500;

    static void Buy(string name, int count)
    {
        if (!prices.TryGetValue(name, out int price))
        {
            Console.WriteLine($"{name}: 상점에서 팔지 않는 물건입니다.");
            return;
        }

        int left = stock[name];
        if (left < count)
        {
            Console.WriteLine($"{name}: 재고가 부족합니다. 남은 재고 {left}개");
            return;
        }

        int cost = price * count;
        if (gold < cost)
        {
            Console.WriteLine($"{name}: 골드가 부족합니다. 필요 {cost}, 보유 {gold}");
            return;
        }

        stock[name] = left - count;
        bag.TryGetValue(name, out int have);
        bag[name] = have + count;
        gold -= cost;
        Console.WriteLine($"{name} {count}개 구매, 남은 골드 {gold}");
    }

    static void Sell(string name, int count)
    {
        if (!prices.TryGetValue(name, out int price))
        {
            Console.WriteLine($"{name}: 상점에서 사지 않는 물건입니다.");
            return;
        }

        bag.TryGetValue(name, out int have);
        if (have < count)
        {
            Console.WriteLine($"{name}: 가방에 부족합니다. 보유 {have}개");
            return;
        }

        if (have == count)
        {
            bag.Remove(name);
        }
        else
        {
            bag[name] = have - count;
        }
        stock[name] = stock[name] + count;

        int earn = price / 2 * count;
        gold += earn;
        Console.WriteLine($"{name} {count}개 판매, {earn}골드 받음, 남은 골드 {gold}");
    }

    static void Main()
    {
        while (true)
        {
            Console.Write("명령: ");
            string line = Console.ReadLine();
            if (line == "끝")
            {
                break;
            }

            string[] parts = line.Split(' ');
            if (parts.Length != 3 || !int.TryParse(parts[2], out int count) || count <= 0)
            {
                Console.WriteLine("구매 이름 개수 또는 판매 이름 개수로 입력하세요.");
                continue;
            }

            if (parts[0] == "구매")
            {
                Buy(parts[1], count);
            }
            else if (parts[0] == "판매")
            {
                Sell(parts[1], count);
            }
            else
            {
                Console.WriteLine("구매 이름 개수 또는 판매 이름 개수로 입력하세요.");
            }
        }

        Console.WriteLine($"남은 골드: {gold}");
        List<string> bagNames = new List<string>();
        foreach (string name in bag.Keys)
        {
            bagNames.Add(name);
        }
        bagNames.Sort();
        foreach (string name in bagNames)
        {
            Console.WriteLine($"가방: {name} {bag[name]}개");
        }
    }
}
```

- 세 딕셔너리와 골드를 Chapter 11의 정적 필드로 두어 `Buy`, `Sell`, `Main`이 함께 씁니다.
- 실패 조건은 하나씩 검사하고 걸리면 `return`합니다. 모든 검사를 통과한 뒤에만 재고, 가방, 골드를 고치므로 실패한 거래가 값을 반쯤 바꿔 놓는 일이 없습니다.
- 가격표에 있는 이름은 재고에도 있으므로 `stock[name]`은 인덱서로 바로 읽습니다. 가방에는 없을 수 있으므로 `TryGetValue`로 읽어 없으면 0개로 다룹니다.
- `int.TryParse`가 `false`면 `||` 뒤의 `count <= 0`은 계산하지 않습니다. Chapter 04의 단락 평가입니다.

</details>

#### 10. 방 탐험 기록

던전 지도를 `Dictionary<string, List<string>>`로 만드세요. 키는 방 이름, 값은 그 방에서 갈 수 있는 방들입니다.

```text
입구 ─ 복도 ─ 창고 ─ 비밀방
        │
       보물방 ─ 보스방
```

`입구`에서 시작해 방 이름을 입력하면 그 방으로 가고, `뒤로`를 입력하면 바로 전 방으로 돌아가며, `끝`을 입력하면 탐험을 마칩니다.

- 이웃이 아닌 방이면 갈 수 있는 곳을 알려 주고 움직이지 않습니다.
- 지나온 방은 `Stack<string>`에 쌓아 `뒤로`에 씁니다. 돌아갈 곳이 없으면 그렇게 알려 줍니다.
- 가 본 방은 `HashSet<string>`에 기록해, 처음 온 방인지 와 본 방인지 출력합니다.

끝나면 방문한 방의 수와 전체 방의 수, 가 보지 않은 방을 이름 순으로 출력하세요.

**입력 예**

```text
보물방
복도
창고
뒤로
창고
뒤로
뒤로
뒤로
끝
```

**출력 예**

```text
[입구] 이동: 보물방
보물방: 갈 수 없습니다. 갈 수 있는 곳: 복도
[입구] 이동: 복도
복도: 처음 왔습니다.
[복도] 이동: 창고
창고: 처음 왔습니다.
[창고] 이동: 뒤로
복도에 돌아왔습니다.
[복도] 이동: 창고
창고: 와 본 곳입니다.
[창고] 이동: 뒤로
복도에 돌아왔습니다.
[복도] 이동: 뒤로
입구에 돌아왔습니다.
[입구] 이동: 뒤로
더 돌아갈 곳이 없습니다.
[입구] 이동: 끝
방문한 방: 3/6곳
가 보지 않은 방: 보물방, 보스방, 비밀방
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Dictionary<string, List<string>> map = new Dictionary<string, List<string>>
        {
            { "입구", new List<string> { "복도" } },
            { "복도", new List<string> { "입구", "창고", "보물방" } },
            { "창고", new List<string> { "복도", "비밀방" } },
            { "비밀방", new List<string> { "창고" } },
            { "보물방", new List<string> { "복도", "보스방" } },
            { "보스방", new List<string> { "보물방" } }
        };

        string current = "입구";
        HashSet<string> visited = new HashSet<string> { current };
        Stack<string> path = new Stack<string>();

        while (true)
        {
            Console.Write($"[{current}] 이동: ");
            string input = Console.ReadLine();
            if (input == "끝")
            {
                break;
            }

            if (input == "뒤로")
            {
                if (path.Count == 0)
                {
                    Console.WriteLine("더 돌아갈 곳이 없습니다.");
                }
                else
                {
                    current = path.Pop();
                    Console.WriteLine($"{current}에 돌아왔습니다.");
                }
                continue;
            }

            List<string> exits = map[current];
            if (!exits.Contains(input))
            {
                Console.WriteLine($"{input}: 갈 수 없습니다. 갈 수 있는 곳: {string.Join(", ", exits)}");
                continue;
            }

            path.Push(current);
            current = input;
            if (visited.Add(current))
            {
                Console.WriteLine($"{current}: 처음 왔습니다.");
            }
            else
            {
                Console.WriteLine($"{current}: 와 본 곳입니다.");
            }
        }

        Console.WriteLine($"방문한 방: {visited.Count}/{map.Count}곳");
        List<string> notVisited = new List<string>();
        foreach (string room in map.Keys)
        {
            if (!visited.Contains(room))
            {
                notVisited.Add(room);
            }
        }
        notVisited.Sort();
        Console.WriteLine($"가 보지 않은 방: {string.Join(", ", notVisited)}");
    }
}
```

- `map[current]`는 지금 방에서 갈 수 있는 방의 리스트입니다. `current`는 언제나 지도에 있는 방이므로 인덱서로 바로 읽습니다.
- 다른 방으로 가기 전에 지금 방을 `path`에 `Push`하고, `뒤로`에서는 `Pop`으로 가장 최근 방에 돌아갑니다. `뒤로`로 돌아갈 때는 `Push`하지 않아야 한 칸씩 거꾸로 거슬러 갑니다.
- `visited.Add`의 반환값으로 처음 온 방인지 판단합니다.
- 가 보지 않은 방은 지도의 `Keys`를 돌며 `visited`에 없는 방을 모은 뒤 `Sort`로 정렬했습니다.

</details>

---

[<< 이전 문서](./19-lambda.md) / [다음 문서 >>](./21-linq.md)

[상위 문서로 돌아가기](./README.md)
