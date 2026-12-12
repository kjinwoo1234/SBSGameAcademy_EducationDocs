# Chapter 18 LINQ

## 학습 목표

- `Where`, `Select`로 컬렉션을 걸러 내고 바꿀 수 있다.
- `OrderBy` 계열로 정렬하고 `Take`, `Skip`으로 일부만 가져올 수 있다.
- `Count`, `Sum`, `Average`, `Min`, `Max`로 값을 구할 수 있다.
- `First`, `FirstOrDefault`, `Any`, `All`로 요소를 찾고 검사할 수 있다.
- 여러 LINQ 메서드를 이어 붙여 한 번에 조회할 수 있다.
- 지연 실행과 즉시 실행의 차이를 실행 결과로 설명할 수 있다.

## 본문

### 18-1 반복문으로 하던 일

점수 배열에서 "60점 이상인 점수만 골라, 큰 순서로 3개"를 출력한다고 해 봅니다. 지금까지 배운 것으로는 세 단계를 직접 적어야 합니다.

1. 반복문으로 60점 이상인 점수를 골라 임시 리스트에 담습니다.
2. 임시 리스트를 큰 순서로 정렬합니다.
3. 앞에서부터 3개를 꺼내 새 리스트에 담습니다.

아래 프로그램은 이 세 단계를 반복문으로 적은 뒤, 같은 일을 LINQ 한 줄로 한 번 더 합니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 45, 82, 60, 91, 55 };

        // 반복문으로: 60점 이상 고르기 → 큰 순서로 정렬 → 앞에서 3개
        List<int> passed = new List<int>();
        foreach (int s in scores)
        {
            if (s >= 60)
            {
                passed.Add(s);
            }
        }
        passed.Sort((a, b) => b.CompareTo(a));
        List<int> top = new List<int>();
        for (int i = 0; i < passed.Count && i < 3; i++)
        {
            top.Add(passed[i]);
        }
        Console.WriteLine("반복문: " + string.Join(", ", top));

        // LINQ로: 같은 일을 한 줄로
        var linqTop = scores.Where(s => s >= 60).OrderByDescending(s => s).Take(3);
        Console.WriteLine("LINQ  : " + string.Join(", ", linqTop));
    }
}
```

**실행 결과**

```text
반복문: 95, 91, 82
LINQ  : 95, 91, 82
```

- 두 줄의 결과가 같습니다. 반복문 쪽은 임시 리스트 `passed`, 결과 리스트 `top`, 반복 변수 `i`까지 만들어 출력 줄을 빼고도 14줄이 걸렸습니다.
- LINQ 쪽은 한 줄입니다. 왼쪽부터 "`scores`에서 60점 이상만 골라(`Where`), 큰 순서로 정렬하고(`OrderByDescending`), 3개를 가져온다(`Take`)"라고 읽힙니다. 하려는 일이 코드에 그대로 드러납니다.
- `string.Join`은 배열뿐 아니라 리스트와 LINQ 결과도 받아 한 줄로 이어 줍니다.

**LINQ**는 Language Integrated Query의 줄임말로, 배열이나 리스트 같은 데이터 묶음에서 원하는 요소를 고르고, 바꾸고, 정렬하고, 세는 메서드의 모음입니다. 조회(Query)는 "데이터에서 원하는 것을 찾아 꺼내는 일"이라는 뜻입니다. 각 메서드는 "무엇을 고를지", "무엇으로 바꿀지"를 람다로 받습니다.

LINQ 메서드는 `System.Linq` 네임스페이스에 있으므로 파일 맨 위에 `using System.Linq;`를 적습니다. Visual Studio의 새 프로젝트는 이 줄이 없어도 빌드되도록 설정되어 있지만, 어떤 `using`이 필요한지 보이도록 항상 적습니다. `Where` 같은 메서드는 배열과 리스트가 원래 가진 메서드가 아니라, LINQ가 배열과 리스트에 붙여 준 메서드입니다.

자주 쓰는 LINQ 메서드를 하는 일에 따라 묶으면 다음과 같습니다.

| 하는 일 | 메서드 |
|---|---|
| 고르기 | `Where` |
| 바꾸기 | `Select` |
| 정렬하기 | `OrderBy`, `OrderByDescending`, `ThenBy` |
| 값 하나로 계산하기 | `Count`, `Sum`, `Average`, `Min`, `Max` |
| 찾기와 검사하기 | `First`, `FirstOrDefault`, `Any`, `All`, `Contains` |
| 배열과 리스트로 만들기 | `ToArray`, `ToList` |
| 일부만 가져오기 | `Take`, `Skip`, `Distinct` |

### 18-2 `Where`

**`Where`**는 조건에 맞는 요소만 남기는 메서드입니다. 조건은 람다로 넘깁니다. 람다는 요소 하나를 받아 `true`나 `false`를 돌려주고, `Where`는 `true`가 나온 요소만 남깁니다. 람다의 타입으로 말하면 `Where`는 `Func<int, bool>` 같은 "요소를 받아 `bool`을 돌려주는 함수"를 받습니다.

`scores.Where(x => x >= 80)`이 각 요소를 어떻게 처리하는지 표로 보면 다음과 같습니다.

| 요소 `x` | `x >= 80` | 결과에 남는가 |
|---|---|---|
| 70 | `false` | 아니요 |
| 95 | `true` | 예 |
| 82 | `true` | 예 |
| 60 | `false` | 아니요 |
| 88 | `true` | 예 |

`Where`는 배열에도 리스트에도 똑같이 씁니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };
        var high = scores.Where(x => x >= 80);

        Console.WriteLine("80점 이상:");
        foreach (int s in high)
        {
            Console.WriteLine(s);
        }

        List<string> items = new List<string>();
        items.Add("포션");
        items.Add("검");
        items.Add("하이 포션");
        items.Add("방패");
        var potions = items.Where(name => name.Contains("포션"));

        Console.WriteLine("포션 종류:");
        foreach (string name in potions)
        {
            Console.WriteLine(name);
        }
    }
}
```

**실행 결과**

```text
80점 이상:
95
82
88
포션 종류:
포션
하이 포션
```

- 80 이상인 `95`, `82`, `88`만 원래 순서대로 나왔습니다. `Where`는 순서를 바꾸지 않습니다.
- 리스트 `items`에서는 이름에 `"포션"`이 들어 있는 두 개만 남았습니다. 람다 안에서는 `Contains` 같은 문자열 메서드도 그대로 쓸 수 있습니다.

`Where`의 결과는 `IEnumerable<int>`라는 타입입니다. 지금은 "`foreach`로 하나씩 꺼낼 수 있는 것"이라고만 알면 충분합니다. 배열이 아니므로 `int[]` 변수에 담을 수 없고, 타입 이름이 길어서 `var`로 받습니다. `IEnumerable<T>`와 `foreach`의 속은 Chapter 32에서 다룹니다.

### 18-3 `Select`

**`Select`**는 요소 하나하나를 다른 값으로 바꾸는 메서드입니다. 람다는 요소 하나를 받아 새 값을 돌려주고, `Select`는 그 새 값들을 순서대로 모읍니다. 요소의 개수는 그대로이고, 값과 타입이 바뀝니다.

| 원본 요소 | 람다 | 결과 요소 |
|---|---|---|
| `"Kim"` (`string`) | `n => n.Length` | `3` (`int`) |
| `Monster` 객체 | `m => m.Name` | `"슬라임"` (`string`) |
| `Monster` 객체 | `m => $"{m.Name}({m.Hp})"` | `"슬라임(30)"` (`string`) |

다음 프로그램은 이름을 글자 수로, 몬스터 객체를 이름과 문자열로 바꿉니다. `Monster` 클래스는 자동 구현 프로퍼티 세 개와 생성자만 가진 간단한 클래스입니다.

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        string[] names = { "Kim", "Jinwoo", "Lee" };
        var lengths = names.Select(n => n.Length);
        foreach (int len in lengths)
        {
            Console.WriteLine(len);
        }

        Monster[] monsters =
        {
            new Monster("슬라임", 30, 1),
            new Monster("고블린", 50, 3),
            new Monster("오크", 120, 5)
        };

        var monsterNames = monsters.Select(m => m.Name);
        Console.WriteLine(string.Join(", ", monsterNames));

        var labels = monsters.Select(m => $"{m.Name}({m.Hp})");
        Console.WriteLine(string.Join(", ", labels));
    }
}
```

**실행 결과**

```text
3
6
3
슬라임, 고블린, 오크
슬라임(30), 고블린(50), 오크(120)
```

- 이름 3개가 글자 수 3개가 되었습니다. `string` 묶음이 `int` 묶음으로 바뀌었으므로 `foreach`의 변수도 `int len`입니다.
- `m => m.Name`은 몬스터 객체에서 이름만 뽑습니다. 객체 묶음에서 필요한 프로퍼티 하나만 꺼낼 때 자주 씁니다.
- `m => $"{m.Name}({m.Hp})"`처럼 문자열 보간으로 출력용 문자열을 바로 만들 수도 있습니다.

`Where`와 `Select`는 자주 헷갈리므로 차이를 정리해 둡니다.

| | `Where` | `Select` |
|---|---|---|
| 람다가 돌려주는 것 | `bool` | 새 값 |
| 요소 개수 | 줄어들 수 있음 | 그대로 |
| 요소의 값과 타입 | 그대로 | 바뀔 수 있음 |

### 18-4 메서드 체이닝

`Where`와 `Select`의 결과도 `foreach`로 꺼낼 수 있는 묶음이므로, 그 결과에 다시 LINQ 메서드를 붙일 수 있습니다. 이렇게 메서드 호출 뒤에 `.`을 찍고 다음 메서드를 이어 부르는 것을 **메서드 체이닝**이라고 합니다. 체인(chain)은 사슬이라는 뜻입니다.

체인이 길어지면 호출 하나를 한 줄에 적고, 줄 맨 앞에 `.`을 둡니다. 세미콜론은 체인이 끝나는 마지막 줄에만 붙습니다.

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("슬라임", 0, 1),
            new Monster("고블린", 50, 3),
            new Monster("박쥐", 0, 2),
            new Monster("오크", 120, 5)
        };

        var aliveNames = monsters
            .Where(m => m.Hp > 0)
            .Select(m => m.Name);

        foreach (string name in aliveNames)
        {
            Console.WriteLine(name);
        }
    }
}
```

**실행 결과**

```text
고블린
오크
```

체인은 왼쪽에서 오른쪽으로, 위에서 아래로 읽습니다. 데이터가 한 단계를 지날 때마다 모양이 바뀝니다.

```text
monsters              Monster 4개: 슬라임(0) 고블린(50) 박쥐(0) 오크(120)
   │
   │ .Where(m => m.Hp > 0)       Hp가 0보다 큰 것만
   ▼
                      Monster 2개: 고블린(50) 오크(120)
   │
   │ .Select(m => m.Name)        이름만
   ▼
aliveNames            string 2개: "고블린" "오크"
```

- `Hp`가 0인 슬라임과 박쥐가 `Where`에서 빠졌고, 남은 두 몬스터가 `Select`에서 이름으로 바뀌었습니다.
- 순서가 중요합니다. `Select(m => m.Name)`을 먼저 하면 그 뒤의 요소는 `string`이므로 `Where`의 람다에서 `m.Hp`를 쓸 수 없고 빌드 오류가 납니다. 거르는 데 필요한 정보가 남아 있을 때 먼저 거르고, 마지막에 바꿉니다.

### 18-5 `OrderBy`, `OrderByDescending`, `ThenBy`

**`OrderBy`**는 요소를 작은 것부터 큰 것 순서, 곧 오름차순으로 정렬합니다. **`OrderByDescending`**은 큰 것부터 작은 것 순서, 곧 내림차순으로 정렬합니다. 둘 다 "무엇을 기준으로 정렬할지"를 람다로 받습니다. 이 람다가 돌려주는 값을 **정렬 키**라고 합니다. 숫자 배열이면 요소 자체가 키이므로 `x => x`를 넘기고, 몬스터 배열이면 `m => m.Level`처럼 기준이 될 프로퍼티를 넘깁니다.

정렬 키가 같은 요소끼리의 순서를 정하려면 뒤에 **`ThenBy`**를 붙입니다. "레벨 순으로, 레벨이 같으면 이름 순으로"가 `OrderBy(m => m.Level).ThenBy(m => m.Name)`입니다. 두 번째 기준을 내림차순으로 하려면 `ThenByDescending`을 씁니다.

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };
        Console.WriteLine("오름차순: " + string.Join(", ", scores.OrderBy(x => x)));
        Console.WriteLine("내림차순: " + string.Join(", ", scores.OrderByDescending(x => x)));
        Console.WriteLine("원본    : " + string.Join(", ", scores));

        Monster[] monsters =
        {
            new Monster("오크", 120, 5),
            new Monster("슬라임", 30, 1),
            new Monster("고블린", 50, 3),
            new Monster("박쥐", 20, 1),
            new Monster("드래곤", 999, 10)
        };

        var sorted = monsters
            .OrderBy(m => m.Level)
            .ThenBy(m => m.Name);

        Console.WriteLine("레벨 → 이름 순:");
        foreach (Monster m in sorted)
        {
            Console.WriteLine($"Lv.{m.Level} {m.Name}");
        }
    }
}
```

**실행 결과**

```text
오름차순: 60, 70, 82, 88, 95
내림차순: 95, 88, 82, 70, 60
원본    : 70, 95, 82, 60, 88
레벨 → 이름 순:
Lv.1 박쥐
Lv.1 슬라임
Lv.3 고블린
Lv.5 오크
Lv.10 드래곤
```

- 정렬한 뒤에 출력한 `원본` 줄이 처음 순서 그대로입니다. `OrderBy`는 원본을 고치지 않고, 정렬된 순서로 꺼내 주는 새 결과를 만듭니다. `Array.Sort`나 `List<T>.Sort`가 원본 자체를 바꾸는 것과 다른 점입니다.
- 레벨 1인 몬스터가 둘입니다. 원본에서는 슬라임이 박쥐보다 앞에 있었지만, `ThenBy(m => m.Name)` 때문에 이름이 가나다순으로 앞인 박쥐가 먼저 나왔습니다.
- 문자열을 정렬 키로 쓰면 가나다순, 알파벳순으로 정렬됩니다.

| 메서드 | 순서 | 쓰는 자리 |
|---|---|---|
| `OrderBy(키)` | 오름차순 | 첫 기준 |
| `OrderByDescending(키)` | 내림차순 | 첫 기준 |
| `ThenBy(키)` | 오름차순 | 두 번째 이후 기준 |
| `ThenByDescending(키)` | 내림차순 | 두 번째 이후 기준 |

`OrderBy`를 두 번 이어 쓰면 두 번째 `OrderBy`가 새로운 첫 기준이 되어 전체를 다시 정렬하므로, "레벨 순, 같으면 이름 순"이 아니라 "이름 순"이 되어 버립니다. 두 번째 기준은 반드시 `ThenBy`로 붙입니다.

### 18-6 `Count`, `Sum`, `Average`, `Min`, `Max`

지금까지의 메서드는 결과로 또 다른 묶음을 돌려주었습니다. 이번 메서드들은 묶음 전체를 계산해 값 하나를 돌려줍니다.

| 메서드 | 돌려주는 값 | 결과 타입 |
|---|---|---|
| `Count()` | 요소 개수 | `int` |
| `Count(조건)` | 조건을 만족하는 요소 개수 | `int` |
| `Sum()` | 합계 | 요소 타입 |
| `Average()` | 평균 | `double` |
| `Min()`, `Max()` | 최솟값, 최댓값 | 요소 타입 |

`Sum`, `Average`, `Min`, `Max`는 람다를 받을 수도 있습니다. 이 람다는 계산에 쓸 값을 고르는 역할을 하며, 이런 람다를 **선택자**라고 합니다. `monsters.Sum(m => m.Hp)`는 "몬스터마다 `Hp`를 꺼내 모두 더한다"는 뜻입니다.

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };
        Console.WriteLine($"개수: {scores.Count()}");
        Console.WriteLine($"80점 이상 개수: {scores.Count(x => x >= 80)}");
        Console.WriteLine($"합계: {scores.Sum()}");
        Console.WriteLine($"평균: {scores.Average()}");
        Console.WriteLine($"최솟값: {scores.Min()}, 최댓값: {scores.Max()}");

        Monster[] monsters =
        {
            new Monster("슬라임", 30, 1),
            new Monster("고블린", 50, 3),
            new Monster("오크", 120, 5)
        };
        Console.WriteLine($"Hp 합계: {monsters.Sum(m => m.Hp)}");
        Console.WriteLine($"평균 레벨: {monsters.Average(m => m.Level):F1}");
        Console.WriteLine($"가장 높은 Hp: {monsters.Max(m => m.Hp)}");
    }
}
```

**실행 결과**

```text
개수: 5
80점 이상 개수: 3
합계: 395
평균: 79
최솟값: 60, 최댓값: 95
Hp 합계: 200
평균 레벨: 3.0
가장 높은 Hp: 120
```

- `Count(x => x >= 80)`은 `Where(x => x >= 80).Count()`와 같은 결과를 한 번에 구합니다.
- `Average()`는 `int` 배열에서도 `double`을 돌려줍니다. 395를 5로 나눈 79.0이 소수 부분이 없어서 `79`로 출력되었습니다. 자릿수를 맞추려면 `평균 레벨` 줄처럼 `:F1`을 붙입니다.
- `monsters.Max(m => m.Hp)`는 가장 큰 `Hp` 값 `120`을 돌려줍니다. 그 값을 가진 몬스터 객체가 아니라 숫자입니다.
- 배열은 `Length`, 리스트는 `Count` 프로퍼티로 개수를 알 수 있습니다. LINQ의 `Count()`는 괄호가 붙은 메서드이고, `Where` 결과처럼 `Length`도 `Count` 프로퍼티도 없는 묶음의 개수를 셀 때 씁니다.

요소가 하나도 없는 빈 묶음에서는 어떻게 될까요? 개수는 0이고 합계도 0이지만, 평균은 0으로 나누는 셈이라 구할 수 없습니다.

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };
        var perfect = scores.Where(x => x == 100);

        Console.WriteLine($"100점 개수: {perfect.Count()}");
        Console.WriteLine($"100점 평균: {perfect.Average()}");
    }
}
```

**실행 결과**

```text
100점 개수: 0
Unhandled exception. System.InvalidOperationException: Sequence contains no elements
   at System.Linq.ThrowHelper.ThrowNoElementsException()
   at System.Linq.Enumerable.Average(IEnumerable`1 source)
   at Program.Main() in ...\Program.cs:line 12
```

- 100점인 점수가 없어서 `perfect`는 빈 묶음입니다. `Count()`는 `0`을 정상으로 돌려주었습니다.
- `Average()`에서 `InvalidOperationException`이 났습니다. `Sequence contains no elements`는 "요소가 하나도 없다"는 뜻입니다. Invalid Operation은 "지금 상태에서는 할 수 없는 작업"이라는 뜻입니다.
- `Min()`, `Max()`도 빈 `int` 묶음에서 같은 예외를 냅니다. `Sum()`과 `Count()`는 `0`을 돌려줍니다.

빈 묶음일 수 있을 때는 `if (perfect.Count() > 0)`처럼 개수를 먼저 확인하고, 요소가 있을 때만 `Average()`를 부릅니다.

### 18-7 `First`와 `FirstOrDefault`

**`First`**는 묶음의 첫 요소를 돌려줍니다. 조건 람다를 넘기면 조건을 만족하는 요소 가운데 첫 번째를 돌려줍니다. 반복문으로 찾다가 처음 찾은 곳에서 `break`하던 일을 한 번의 호출로 합니다.

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };
        Console.WriteLine($"첫 번째 점수: {scores.First()}");
        Console.WriteLine($"처음 나오는 80점 이상: {scores.First(x => x >= 80)}");
        Console.WriteLine($"처음 나오는 100점: {scores.First(x => x == 100)}");
    }
}
```

**실행 결과**

```text
첫 번째 점수: 70
처음 나오는 80점 이상: 95
Unhandled exception. System.InvalidOperationException: Sequence contains no matching element
   at System.Linq.ThrowHelper.ThrowNoMatchException()
   at System.Linq.Enumerable.First[TSource](IEnumerable`1 source, Func`2 predicate)
   at Program.Main() in ...\Program.cs:line 11
```

- `First()`는 맨 앞의 `70`을, `First(x => x >= 80)`은 앞에서부터 보다가 처음 만난 `95`를 돌려주었습니다. 뒤에 있는 `82`, `88`은 보지 않습니다.
- 100점이 없으므로 세 번째 줄의 `First`는 돌려줄 요소가 없습니다. 이때 `InvalidOperationException`이 나고, 메시지 `Sequence contains no matching element`는 "조건에 맞는 요소가 없다"는 뜻입니다.

`First`는 "반드시 있다"고 확신할 때 씁니다. 없을 수도 있다면 **`FirstOrDefault`**를 씁니다. `FirstOrDefault`는 찾는 요소가 없을 때 예외 대신 그 타입의 **기본값**을 돌려줍니다. 기본값은 Chapter 16의 `default(T)`와 같습니다.

| 요소 타입 | 못 찾았을 때 돌려주는 값 |
|---|---|
| `int`, `double` | `0` |
| `bool` | `false` |
| `string`, 클래스 | `null` |

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };
        int perfect = scores.FirstOrDefault(x => x == 100);
        Console.WriteLine($"처음 나오는 100점: {perfect}");

        Monster[] monsters =
        {
            new Monster("슬라임", 30, 1),
            new Monster("고블린", 50, 3),
            new Monster("오크", 120, 5)
        };

        string[] targets = { "고블린", "드래곤" };
        foreach (string target in targets)
        {
            Monster found = monsters.FirstOrDefault(m => m.Name == target);
            if (found != null)
            {
                Console.WriteLine($"{target}: Hp {found.Hp}");
            }
            else
            {
                Console.WriteLine($"{target}: 없음");
            }
        }
    }
}
```

**빌드 경고**

```text
Program.cs(36,29): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

**실행 결과**

```text
처음 나오는 100점: 0
고블린: Hp 50
드래곤: 없음
```

- `int` 배열에서 못 찾았으므로 `0`이 나왔습니다. 배열에 진짜 `0`점이 있었다면 "찾은 0"과 "못 찾아서 나온 0"을 구별할 수 없다는 점에 주의합니다. 이럴 때는 `Any`로 먼저 있는지 확인합니다.
- 고블린은 찾았으므로 객체가 돌아왔고, 드래곤은 없으므로 `null`이 돌아왔습니다. `null`인 변수로 `found.Hp`를 읽으면 `NullReferenceException`이 나므로 반드시 `found != null`을 먼저 검사합니다.
- CS8600 경고는 `FirstOrDefault`가 `null`을 돌려줄 수 있다는 알림입니다. 실제로 `null`이 올 수 있는 자리이므로 경고는 그대로 두고 `null` 검사로 대비합니다. 이 경고를 없애는 방법은 Chapter 26에서 다룹니다.

### 18-8 `Any`와 `All`

**`Any`**는 조건을 만족하는 요소가 하나라도 있으면 `true`를 돌려줍니다. **`All`**은 모든 요소가 조건을 만족해야 `true`를 돌려줍니다. 둘 다 결과가 `bool`이라 `if`의 조건식에 바로 쓸 수 있습니다. 특정 값이 들어 있는지만 볼 때는 **`Contains(값)`**을 씁니다.

| 메서드 | `true`가 되는 경우 | 비슷한 말 |
|---|---|---|
| `Any(조건)` | 조건을 만족하는 요소가 하나라도 있을 때 | "하나라도" |
| `Any()` | 요소가 하나라도 있을 때 | "비어 있지 않다" |
| `All(조건)` | 모든 요소가 조건을 만족할 때 | "모두" |
| `Contains(값)` | 그 값과 같은 요소가 있을 때 | "들어 있다" |

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("슬라임", 0, 1),
            new Monster("고블린", 50, 3),
            new Monster("오크", 120, 5)
        };

        Console.WriteLine($"쓰러진 몬스터가 있는가: {monsters.Any(m => m.Hp <= 0)}");
        Console.WriteLine($"모두 살아 있는가: {monsters.All(m => m.Hp > 0)}");
        Console.WriteLine($"모두 레벨 10 이하인가: {monsters.All(m => m.Level <= 10)}");

        string[] bag = { "포션", "검", "방패" };
        Console.WriteLine($"가방에 열쇠가 있는가: {bag.Contains("열쇠")}");
        Console.WriteLine($"가방에 검이 있는가: {bag.Contains("검")}");
        Console.WriteLine($"가방이 비어 있지 않은가: {bag.Any()}");
    }
}
```

**실행 결과**

```text
쓰러진 몬스터가 있는가: True
모두 살아 있는가: False
모두 레벨 10 이하인가: True
가방에 열쇠가 있는가: False
가방에 검이 있는가: True
가방이 비어 있지 않은가: True
```

- 슬라임의 `Hp`가 0이므로 `Any(m => m.Hp <= 0)`은 `True`이고, 같은 이유로 `All(m => m.Hp > 0)`은 `False`입니다. "하나라도 쓰러졌다"와 "모두 살아 있다"는 서로 반대입니다.
- `Any`는 조건을 만족하는 요소를 하나 찾는 순간, `All`은 조건을 어기는 요소를 하나 찾는 순간 나머지를 보지 않고 답을 냅니다.
- `bag.Contains("열쇠")`는 `bag.Any(x => x == "열쇠")`와 같은 결과입니다. 값이 같은지만 볼 때는 `Contains`가 더 짧습니다.
- 빈 묶음에서 `Any()`는 `False`이고, `All(조건)`은 어기는 요소가 없으므로 `True`입니다.

### 18-9 `ToArray`와 `ToList`

`Where`의 결과는 배열이 아니므로 인덱스로 요소를 읽을 수 없습니다.

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };
        var high = scores.Where(x => x >= 80);
        Console.WriteLine(high[0]);
    }
}
```

**빌드 오류**

```text
Program.cs(10,27): error CS0021: []을 사용하는 인덱싱을 'IEnumerable<int>' 형식의 식에 적용할 수 없습니다.
```

`IEnumerable<int>`는 `foreach`로 앞에서부터 하나씩 꺼낼 수만 있고, "몇 번째 요소"를 바로 읽는 기능은 없습니다. 인덱스로 읽거나, 개수를 `Length`로 알거나, 요소를 더하고 싶다면 결과를 진짜 배열이나 리스트로 만듭니다.

- **`ToArray()`**는 결과를 새 배열로 만듭니다.
- **`ToList()`**는 결과를 새 `List<T>`로 만듭니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88 };

        int[] highArray = scores.Where(x => x >= 80).ToArray();
        Console.WriteLine($"배열: 개수 {highArray.Length}, 첫 요소 {highArray[0]}, 마지막 요소 {highArray[highArray.Length - 1]}");

        List<int> highList = scores.Where(x => x >= 80).ToList();
        highList.Add(100);
        Console.WriteLine($"리스트: 개수 {highList.Count}, 두 번째 요소 {highList[1]}");
        Console.WriteLine("리스트 전체: " + string.Join(", ", highList));
        Console.WriteLine("원본 배열: " + string.Join(", ", scores));
    }
}
```

**실행 결과**

```text
배열: 개수 3, 첫 요소 95, 마지막 요소 88
리스트: 개수 4, 두 번째 요소 82
리스트 전체: 95, 82, 88, 100
원본 배열: 70, 95, 82, 60, 88
```

- `ToArray()`의 결과는 `int[]`이므로 `var` 대신 `int[]`로 받을 수 있고, `Length`와 `[0]`을 쓸 수 있습니다.
- `ToList()`의 결과는 `List<int>`이므로 `Count`, `[1]`, `Add`를 쓸 수 있습니다. `Add(100)`으로 요소를 하나 더 넣었습니다.
- 리스트에 `100`을 넣었어도 원본 배열은 그대로입니다. `ToArray`와 `ToList`는 결과를 새 배열, 새 리스트에 옮겨 담습니다.

크기를 바꿀 일이 없으면 `ToArray`, 나중에 요소를 넣고 뺄 일이 있으면 `ToList`를 고릅니다.

### 18-10 `Take`, `Skip`, `Distinct`

묶음의 일부만 가져오는 메서드입니다.

- **`Take(n)`**은 앞에서부터 `n`개를 가져옵니다. 요소가 `n`개보다 적으면 있는 만큼만 가져옵니다.
- **`Skip(n)`**은 앞에서부터 `n`개를 건너뛰고 나머지를 가져옵니다.
- **`Distinct()`**는 같은 값이 여러 번 나오면 처음 한 번만 남깁니다.

`Skip`과 `Take`를 이어 쓰면 목록을 쪽 단위로 나눌 수 있습니다. 한 쪽에 3개씩 보여 줄 때 `page`쪽은 앞의 `(page - 1) * 3`개를 건너뛰고 3개를 가져오면 됩니다.

```text
인덱스   0   1   2 │ 3   4   5 │ 6   7
점수    70  95  82 │ 60  88  45 │ 91  77
        ── 1쪽 ──  │ ── 2쪽 ──  │ 3쪽
2쪽: Skip(3) → 3개 건너뜀, Take(3) → 60, 88, 45
```

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 95, 82, 60, 88, 45, 91, 77 };

        var top3 = scores.OrderByDescending(x => x).Take(3);
        Console.WriteLine("상위 3개: " + string.Join(", ", top3));

        int pageSize = 3;
        for (int page = 1; page <= 3; page++)
        {
            var items = scores.Skip((page - 1) * pageSize).Take(pageSize);
            Console.WriteLine($"{page}쪽: " + string.Join(", ", items));
        }

        string[] jobs = { "전사", "마법사", "전사", "궁수", "마법사", "전사" };
        var uniqueJobs = jobs.Distinct();
        Console.WriteLine("직업 종류: " + string.Join(", ", uniqueJobs));
    }
}
```

**실행 결과**

```text
상위 3개: 95, 91, 88
1쪽: 70, 95, 82
2쪽: 60, 88, 45
3쪽: 91, 77
직업 종류: 전사, 마법사, 궁수
```

- 내림차순으로 정렬한 뒤 `Take(3)`을 붙이면 "상위 3개"가 됩니다. 정렬 전에 `Take`를 하면 원본의 앞 3개를 정렬하는 것이 되므로 순서에 주의합니다.
- 3쪽은 요소가 2개밖에 남지 않아 `Take(3)`이 있는 만큼인 2개만 가져왔습니다. 예외는 나지 않습니다.
- `Distinct()`는 처음 나온 순서를 지키며 `전사`, `마법사`, `궁수`를 한 번씩만 남겼습니다.

### 18-11 지연 실행

`var high = scores.Where(x => x >= 60);`을 실행한 순간 `high`에 결과가 계산되어 들어 있을 것 같지만, 실제로는 그렇지 않습니다. `Where`는 "이 배열에서 이 조건으로 고른다"는 조회 방법만 만들어 돌려주고, 실제로 요소를 검사하는 일은 `foreach`가 결과를 꺼낼 때 합니다. 이처럼 결과가 필요해지는 순간까지 계산을 미루는 것을 **지연 실행**이라고 합니다.

람다 안에 `Console.WriteLine`을 넣으면 람다가 언제 실행되는지 눈으로 볼 수 있습니다. 람다 안에 문이 여러 개이므로 Chapter 17의 문 람다 `{ ... }`를 쓰고, 마지막에 `return`으로 `bool`을 돌려줍니다.

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 50, 90, 70 };

        var passed = scores.Where(x =>
        {
            Console.WriteLine($"  검사: {x}");
            return x >= 60;
        });
        Console.WriteLine("Where 호출 끝");

        scores[0] = 100;
        Console.WriteLine("scores[0]을 100으로 바꿈");

        Console.WriteLine("첫 번째 foreach");
        foreach (int s in passed)
        {
            Console.WriteLine($"  결과: {s}");
        }

        Console.WriteLine("두 번째 foreach");
        foreach (int s in passed)
        {
            Console.WriteLine($"  결과: {s}");
        }
    }
}
```

**실행 결과**

```text
Where 호출 끝
scores[0]을 100으로 바꿈
첫 번째 foreach
  검사: 100
  결과: 100
  검사: 90
  결과: 90
  검사: 70
  결과: 70
두 번째 foreach
  검사: 100
  결과: 100
  검사: 90
  결과: 90
  검사: 70
  결과: 70
```

이 출력에서 지연 실행의 세 가지 특징이 보입니다.

1. **호출할 때는 아무것도 검사하지 않습니다.** `Where`를 호출했지만 `검사:` 줄이 하나도 나오지 않고 바로 `Where 호출 끝`이 나왔습니다.
2. **꺼내는 순간의 데이터를 봅니다.** `Where`를 호출할 때 `scores[0]`은 50이었지만, `foreach`가 돌 때는 100으로 바뀌어 있었습니다. 그래서 `검사: 100`이 나오고 100이 결과에 들어갔습니다. 호출 시점에 계산했다면 50은 떨어지고 결과는 `90`, `70`뿐이었을 것입니다.
3. **꺼낼 때마다 다시 계산합니다.** 두 번째 `foreach`에서도 `검사:` 줄이 세 번 다시 나왔습니다. `passed`는 결과를 저장해 두지 않으므로, 꺼낼 때마다 처음부터 조건을 다시 검사합니다.

또 `검사`와 `결과`가 번갈아 나온 것도 눈여겨봅니다. `foreach`가 요소 하나를 달라고 하면 `Where`는 조건을 만족하는 요소를 하나 찾을 때까지만 검사하고 그 요소를 넘깁니다. 체인이 `Where(...).Select(...)`처럼 길어도 같습니다. 요소 하나가 `Where`와 `Select`를 차례로 끝까지 통과한 뒤에 다음 요소가 출발합니다. 다만 `OrderBy`처럼 전체를 봐야 순서를 정할 수 있는 메서드는, `foreach`가 첫 요소를 달라고 하는 순간 앞 단계의 요소를 모두 받아 정렬한 뒤에 하나씩 넘깁니다. 아래 그림은 `{ 50, 90, 70 }`에 `Where(x => x >= 60).Select(...)`를 붙이고 `foreach`로 꺼낼 때의 순서입니다.

```text
foreach가 요소를 하나 달라고 함
  → Where: 50? 아니 → 90? 맞음 ─┐
                                 ▼
                   Select: 90을 바꿈 → foreach 본문 실행
foreach가 다음 요소를 달라고 함
  → Where: 70? 맞음 ─┐
                      ▼
       Select: 70을 바꿈 → foreach 본문 실행
```

지연 실행 덕분에 조회를 미리 만들어 두고 데이터가 바뀔 때마다 최신 결과를 꺼내 볼 수 있습니다. 반대로 결과를 여러 번 꺼내면 그때마다 계산이 반복되고, 그 사이 원본이 바뀌면 결과도 달라집니다. 지연 실행이 내부에서 어떻게 만들어지는지는 Chapter 32에서 다룹니다.

### 18-12 즉시 실행

지연 실행과 반대로, 호출하는 그 자리에서 요소를 모두 검사해 결과를 만드는 것을 **즉시 실행**이라고 합니다. `ToArray`, `ToList`, 그리고 값 하나를 돌려주는 `Count`, `Sum`, `First` 같은 메서드가 즉시 실행됩니다. 값 하나를 돌려주려면 그 자리에서 요소를 세거나 더해 봐야 하기 때문입니다.

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] scores = { 50, 90, 70 };

        int[] snapshot = scores.Where(x =>
        {
            Console.WriteLine($"  검사: {x}");
            return x >= 60;
        }).ToArray();
        Console.WriteLine("ToArray 호출 끝");

        scores[0] = 100;
        Console.WriteLine("scores[0]을 100으로 바꿈");
        Console.WriteLine("snapshot: " + string.Join(", ", snapshot));

        int count = scores.Count(x => x >= 60);
        int sum = scores.Sum();
        int first = scores.First();
        scores[1] = 0;
        Console.WriteLine("scores[1]을 0으로 바꿈");
        Console.WriteLine($"count {count}, sum {sum}, first {first}");
    }
}
```

**실행 결과**

```text
  검사: 50
  검사: 90
  검사: 70
ToArray 호출 끝
scores[0]을 100으로 바꿈
snapshot: 90, 70
scores[1]을 0으로 바꿈
count 3, sum 260, first 100
```

- `검사:` 세 줄이 `ToArray 호출 끝`보다 먼저 나왔습니다. `ToArray()`가 그 자리에서 `Where`를 끝까지 실행해 결과를 배열에 담았습니다.
- 그 뒤 `scores[0]`을 100으로 바꿨지만 `snapshot`은 `90, 70` 그대로입니다. 배열에 담긴 결과는 그 순간의 사진, 곧 **스냅숏**이라서 원본이 바뀌어도 따라 바뀌지 않습니다. 18-11의 `passed`가 100을 포함한 것과 비교해 봅니다.
- `count`, `sum`, `first`는 호출한 순간 `scores`가 `100, 90, 70`일 때 계산한 값입니다. 그 뒤 `scores[1]`을 0으로 바꿨어도 이미 계산된 `int` 변수는 바뀌지 않습니다.

| 구분 | 메서드 | 돌려주는 것 | 계산 시점 |
|---|---|---|---|
| 지연 실행 | `Where`, `Select`, `OrderBy`, `OrderByDescending`, `ThenBy`, `Take`, `Skip`, `Distinct` | 조회 방법 | `foreach` 등으로 꺼낼 때마다 |
| 즉시 실행 | `ToArray`, `ToList` | 새 배열, 새 리스트 | 호출한 순간 한 번 |
| 즉시 실행 | `Count`, `Sum`, `Average`, `Min`, `Max`, `First`, `FirstOrDefault`, `Any`, `All`, `Contains` | 값 하나 | 호출한 순간 한 번 |

구분하는 요령은 돌려주는 것입니다. 묶음을 돌려주는 메서드는 지연 실행이고, 값 하나나 배열, 리스트를 돌려주는 메서드는 즉시 실행입니다. 같은 결과를 여러 번 쓸 때, 결과를 그 순간 상태로 고정해 두고 싶을 때 `ToArray`나 `ToList`를 붙입니다.

### 18-13 LINQ를 쓸 때와 반복문을 쓸 때

LINQ는 데이터를 **조회**하는 도구입니다. 원본에서 골라내고, 바꾼 모양을 만들고, 세는 일을 할 뿐 원본을 고치지 않습니다. 몬스터 모두의 `Hp`를 10씩 올리는 것처럼 원본 객체의 상태를 바꾸는 일은 반복문으로 합니다.

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("슬라임", 30, 1),
            new Monster("고블린", 50, 3),
            new Monster("오크", 120, 5)
        };

        var healed = monsters.Select(m => m.Hp + 10);
        Console.WriteLine("Select 결과: " + string.Join(", ", healed));
        Console.WriteLine("원본 Hp    : " + string.Join(", ", monsters.Select(m => m.Hp)));

        foreach (Monster m in monsters)
        {
            m.Hp += 10;
        }
        Console.WriteLine("foreach 뒤 : " + string.Join(", ", monsters.Select(m => m.Hp)));
    }
}
```

**실행 결과**

```text
Select 결과: 40, 60, 130
원본 Hp    : 30, 50, 120
foreach 뒤 : 40, 60, 130
```

- `Select(m => m.Hp + 10)`은 "Hp에 10을 더한 값"이라는 새 숫자 묶음을 만들었을 뿐, 몬스터의 `Hp`는 `30, 50, 120` 그대로입니다.
- 몬스터의 `Hp`를 실제로 바꾼 것은 `foreach` 안의 `m.Hp += 10;`입니다.
- 람다 안에서 `m.Hp += 10`처럼 상태를 바꾸는 코드를 쓰면 지연 실행 때문에 언제, 몇 번 실행될지 알기 어려워집니다. LINQ의 람다는 값을 읽고 계산하는 데만 씁니다.

| 하려는 일 | 알맞은 도구 | 예 |
|---|---|---|
| 조건에 맞는 것 고르기, 세기, 합계 | LINQ | `monsters.Count(m => m.Hp > 0)` |
| 정렬된 목록, 상위 몇 개 보기 | LINQ | `OrderByDescending(...).Take(3)` |
| 모든 객체의 상태 바꾸기 | `foreach` | `m.Hp += 10;` |
| 단계마다 출력하거나 입력받기 | 반복문 | 전투 턴 진행 |
| 중간에 조건에 따라 멈추거나 건너뛰기가 복잡한 일 | 반복문 | `break`, `continue`가 여러 개인 처리 |

반복문으로 할 수 있는 조회를 LINQ로 바꾸면 코드가 짧아지고 하려는 일이 이름으로 드러납니다. 반면 한 줄 체인이 너무 길어져 읽기 어려우면 중간 결과에 이름을 붙여 두 줄로 나누거나 반복문으로 적는 편이 낫습니다.

### 18-14 랭킹 보드 만들기

지금까지의 메서드를 모아 플레이어 랭킹 보드를 만듭니다. `Player` 클래스는 이름(`Name`), 직업(`Job`), 레벨(`Level`), 점수(`Score`)를 가집니다. 보드에는 네 가지를 출력합니다.

1. 점수 상위 3명. 점수가 같으면 이름 순입니다.
2. 한 직업의 평균 점수.
3. 레벨 10 이상인 플레이어의 이름을 이름 순으로 이은 한 줄.
4. 9000점을 넘는 플레이어가 있는지.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Player
{
    public string Name { get; set; }
    public string Job { get; set; }
    public int Level { get; set; }
    public int Score { get; set; }

    public Player(string name, string job, int level, int score)
    {
        Name = name;
        Job = job;
        Level = level;
        Score = score;
    }
}

class Program
{
    static void Main()
    {
        List<Player> players = new List<Player>();
        players.Add(new Player("Kim", "전사", 12, 8200));
        players.Add(new Player("Jinwoo", "마법사", 15, 9400));
        players.Add(new Player("Lee", "궁수", 9, 6100));
        players.Add(new Player("Park", "전사", 14, 8800));
        players.Add(new Player("Choi", "마법사", 11, 7300));
        players.Add(new Player("Han", "전사", 8, 5600));

        Console.WriteLine("== 상위 3명 ==");
        List<Player> top3 = players
            .OrderByDescending(p => p.Score)
            .ThenBy(p => p.Name)
            .Take(3)
            .ToList();
        for (int i = 0; i < top3.Count; i++)
        {
            Console.WriteLine($"{i + 1}위 {top3[i].Name} ({top3[i].Job}) {top3[i].Score}점");
        }

        string job = "전사";
        double jobAverage = players
            .Where(p => p.Job == job)
            .Average(p => p.Score);
        Console.WriteLine($"== {job} 평균 점수: {jobAverage:F1} ==");

        var highLevelNames = players
            .Where(p => p.Level >= 10)
            .OrderBy(p => p.Name)
            .Select(p => p.Name);
        Console.WriteLine("== 레벨 10 이상: " + string.Join(", ", highLevelNames) + " ==");

        bool over9000 = players.Any(p => p.Score > 9000);
        Console.WriteLine($"== 9000점 넘는 플레이어 있음: {over9000} ==");
    }
}
```

**실행 결과**

```text
== 상위 3명 ==
1위 Jinwoo (마법사) 9400점
2위 Park (전사) 8800점
3위 Kim (전사) 8200점
== 전사 평균 점수: 7533.3 ==
== 레벨 10 이상: Choi, Jinwoo, Kim, Park ==
== 9000점 넘는 플레이어 있음: True ==
```

- 상위 3명: 점수 내림차순으로 정렬하고, 같은 점수는 이름 순으로 정한 뒤 3명을 가져와 `ToList()`로 고정했습니다. 순위 번호를 붙이려고 인덱스 `i`가 필요하므로 리스트로 만들었습니다.
- 전사 평균: `Where`로 전사 3명(8200, 8800, 5600)만 남긴 뒤 `Average(p => p.Score)`로 평균 7533.3을 구했습니다. `Average`는 즉시 실행이므로 결과가 `double` 변수에 바로 들어갑니다.
- 레벨 10 이상: 고르기, 정렬, 이름 뽑기를 차례로 이은 뒤 `string.Join`으로 한 줄을 만들었습니다. 레벨 9인 Lee와 레벨 8인 Han이 빠졌습니다.
- 9000점 확인: Jinwoo가 9400점이므로 `Any`가 `True`를 돌려주었습니다.

같은 보드를 반복문으로 만들면 임시 리스트, 정렬, 합계와 개수 변수, 찾았는지 표시하는 `bool` 변수가 질문마다 필요합니다. LINQ로는 질문 하나가 체인 하나로 적힙니다.

## 연습문제

입력을 받는 정답 프로그램에는 `Console.ReadLine()` 줄과 그 결과를 쓰는 줄에 초록 물결선 경고(CS8600, CS8602, CS8604)가 나옵니다. `FirstOrDefault`의 결과를 클래스 변수에 담는 줄에도 CS8600이 나옵니다. 모두 그대로 둡니다. 숫자를 여러 개 입력하는 문제는 한 줄에 공백 하나로 띄어 입력합니다.

### 쉬움

#### 1. 성인만 고르기

나이 배열 `{ 15, 20, 25, 18, 30 }`에서 20 이상인 나이만 `Where`로 골라 한 줄에 하나씩 출력하세요.

**입력 예**

없음

**출력 예**

```text
20
25
30
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] ages = { 15, 20, 25, 18, 30 };
        var adults = ages.Where(a => a >= 20);
        foreach (int a in adults)
        {
            Console.WriteLine(a);
        }
    }
}
```

`Where`의 람다 `a => a >= 20`이 `true`인 요소만 남고, 원래 순서는 그대로입니다.

</details>

#### 2. 두 배로 바꾸기

정수 여러 개를 한 줄로 입력받아, 각 수를 두 배로 바꾼 결과를 공백으로 이어 출력하세요. `Split`으로 나눈 문자열을 `Select`로 바꿉니다.

**입력 예**

```text
3 7 10 25
```

**출력 예**

```text
수: 3 7 10 25
두 배: 6 14 20 50
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        Console.Write("수: ");
        string line = Console.ReadLine();
        string[] parts = line.Split(' ');

        var doubled = parts.Select(p => int.Parse(p) * 2);
        Console.WriteLine("두 배: " + string.Join(" ", doubled));
    }
}
```

`Select`의 람다 안에서 문자열을 `int.Parse`로 정수로 바꾸고 바로 2를 곱합니다. 문자열 묶음이 정수 묶음으로 바뀝니다.

</details>

#### 3. 높은 점수부터

점수 여러 개를 한 줄로 입력받아 높은 점수부터 쉼표로 이어 출력하세요.

**입력 예**

```text
70 95 82 60 88
```

**출력 예**

```text
점수: 70 95 82 60 88
높은 순: 95, 88, 82, 70, 60
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        Console.Write("점수: ");
        string line = Console.ReadLine();
        var scores = line.Split(' ').Select(p => int.Parse(p));

        var sorted = scores.OrderByDescending(s => s);
        Console.WriteLine("높은 순: " + string.Join(", ", sorted));
    }
}
```

`Split`, `Select`, `OrderByDescending`을 차례로 이었습니다. 정렬 키는 점수 자체이므로 `s => s`입니다.

</details>

#### 4. 점수 통계

점수 여러 개를 한 줄로 입력받아 개수, 합계, 평균, 최고, 최저, 80점 이상인 개수를 출력하세요. 평균은 소수 첫째 자리까지 출력합니다.

**입력 예**

```text
70 95 82 60 88
```

**출력 예**

```text
점수: 70 95 82 60 88
개수: 5
합계: 395
평균: 79.0
최고: 95
최저: 60
80점 이상: 3개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        Console.Write("점수: ");
        string line = Console.ReadLine();
        int[] scores = line.Split(' ').Select(p => int.Parse(p)).ToArray();

        Console.WriteLine($"개수: {scores.Count()}");
        Console.WriteLine($"합계: {scores.Sum()}");
        Console.WriteLine($"평균: {scores.Average():F1}");
        Console.WriteLine($"최고: {scores.Max()}");
        Console.WriteLine($"최저: {scores.Min()}");
        Console.WriteLine($"80점 이상: {scores.Count(s => s >= 80)}개");
    }
}
```

점수를 여러 번 계산에 쓰므로 `ToArray()`로 배열을 한 번 만들어 둡니다. 그러지 않으면 계산할 때마다 문자열을 다시 정수로 바꿉니다.

</details>

#### 5. 몬스터 찾기

아래 네 몬스터 가운데 입력한 이름의 몬스터를 `FirstOrDefault`로 찾아 레벨과 `Hp`를 출력하고, 없으면 `없음`을 출력하세요. 이어서 `Hp`가 0인 몬스터가 있는지, 모든 몬스터가 레벨 5 이하인지 출력하세요.

| 이름 | Hp | Level |
|---|---|---|
| 슬라임 | 30 | 1 |
| 박쥐 | 0 | 2 |
| 고블린 | 50 | 3 |
| 오크 | 120 | 5 |

**입력 예**

```text
드래곤
```

**출력 예**

```text
찾을 몬스터: 드래곤
드래곤: 없음
쓰러진 몬스터 있음: True
모두 레벨 5 이하: True
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("슬라임", 30, 1),
            new Monster("박쥐", 0, 2),
            new Monster("고블린", 50, 3),
            new Monster("오크", 120, 5)
        };

        Console.Write("찾을 몬스터: ");
        string name = Console.ReadLine();

        Monster found = monsters.FirstOrDefault(m => m.Name == name);
        if (found != null)
        {
            Console.WriteLine($"{found.Name}: Lv.{found.Level}, Hp {found.Hp}");
        }
        else
        {
            Console.WriteLine($"{name}: 없음");
        }

        Console.WriteLine($"쓰러진 몬스터 있음: {monsters.Any(m => m.Hp == 0)}");
        Console.WriteLine($"모두 레벨 5 이하: {monsters.All(m => m.Level <= 5)}");
    }
}
```

`고블린`을 입력하면 `고블린: Lv.3, Hp 50`이 출력됩니다. 드래곤은 없으므로 `FirstOrDefault`가 `null`을 돌려주고, `null` 검사로 `없음`을 출력합니다.

</details>

### 보통

#### 6. 쪽 나누어 보기

아이템 10개 `포션, 검, 방패, 열쇠, 하이 포션, 활, 투구, 장화, 반지, 목걸이`를 한 쪽에 3개씩 보여 줍니다. 전체 쪽 수를 계산해 안내하고, 쪽 번호를 입력받아 그 쪽의 아이템을 출력하세요.

**입력 예**

```text
2
```

**출력 예**

```text
쪽 번호(전체 4쪽): 2
[2/4쪽] 열쇠, 하이 포션, 활
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        string[] items = { "포션", "검", "방패", "열쇠", "하이 포션", "활", "투구", "장화", "반지", "목걸이" };
        int pageSize = 3;
        int totalPages = (items.Length + pageSize - 1) / pageSize;

        Console.Write($"쪽 번호(전체 {totalPages}쪽): ");
        int page = int.Parse(Console.ReadLine());

        var pageItems = items.Skip((page - 1) * pageSize).Take(pageSize);
        Console.WriteLine($"[{page}/{totalPages}쪽] " + string.Join(", ", pageItems));
    }
}
```

전체 쪽 수는 `(10 + 3 - 1) / 3 = 4`입니다. 나머지가 있으면 한 쪽이 더 필요하므로 `pageSize - 1`을 더한 뒤 정수 나눗셈을 합니다. 2쪽은 앞의 3개를 `Skip`하고 3개를 `Take`합니다.

</details>

#### 7. 살아 있는 몬스터 정리

아래 몬스터 가운데 `Hp`가 0보다 큰 몬스터의 수를 출력하고, 그 몬스터들을 `Hp`가 작은 순으로 `이름(Hp)` 모양으로 바꿔 ` < `로 이어 출력하세요.

| 이름 | Hp | Level |
|---|---|---|
| 오크 | 120 | 5 |
| 슬라임 | 0 | 1 |
| 고블린 | 50 | 3 |
| 박쥐 | 15 | 2 |
| 드래곤 | 0 | 10 |

**입력 예**

없음

**출력 예**

```text
살아 있는 몬스터 3마리
박쥐(15) < 고블린(50) < 오크(120)
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Level { get; set; }

    public Monster(string name, int hp, int level)
    {
        Name = name;
        Hp = hp;
        Level = level;
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("오크", 120, 5),
            new Monster("슬라임", 0, 1),
            new Monster("고블린", 50, 3),
            new Monster("박쥐", 15, 2),
            new Monster("드래곤", 0, 10)
        };

        var aliveNames = monsters
            .Where(m => m.Hp > 0)
            .OrderBy(m => m.Hp)
            .Select(m => $"{m.Name}({m.Hp})");

        Console.WriteLine($"살아 있는 몬스터 {monsters.Count(m => m.Hp > 0)}마리");
        Console.WriteLine(string.Join(" < ", aliveNames));
    }
}
```

정렬 기준인 `Hp`가 필요하므로 `Select`로 문자열을 만들기 전에 `OrderBy`를 합니다. `Select`를 먼저 하면 요소가 문자열이 되어 `m.Hp`를 쓸 수 없습니다.

</details>

#### 8. 평균보다 높은 점수

점수 여러 개를 한 줄로 입력받아 평균을 구하고, 평균보다 높은 점수와 그 개수, 그 점수들의 평균을 출력하세요. 평균은 소수 첫째 자리까지 출력합니다.

**입력 예**

```text
70 95 82 60 88
```

**출력 예**

```text
점수: 70 95 82 60 88
평균: 79.0
평균보다 높은 점수 3개: 95, 82, 88
그 점수들의 평균: 88.3
```

<details><summary>정답</summary>

```csharp
using System;
using System.Linq;

class Program
{
    static void Main()
    {
        Console.Write("점수: ");
        string line = Console.ReadLine();
        int[] scores = line.Split(' ').Select(p => int.Parse(p)).ToArray();

        double average = scores.Average();
        int[] above = scores.Where(s => s > average).ToArray();

        Console.WriteLine($"평균: {average:F1}");
        Console.WriteLine($"평균보다 높은 점수 {above.Length}개: " + string.Join(", ", above));
        Console.WriteLine($"그 점수들의 평균: {above.Average():F1}");
    }
}
```

`Average()`는 즉시 실행이므로 평균을 먼저 `double` 변수에 담고, 그 값을 `Where`의 람다에서 씁니다. 람다 안에 `scores.Average()`를 직접 쓰면 요소마다 평균을 다시 계산합니다. 모든 점수가 같으면 평균보다 높은 점수가 없어 `above`가 빈 배열이 되고 `above.Average()`에서 예외가 납니다. 그런 입력까지 받으려면 `above.Length > 0`을 먼저 확인합니다.

</details>

### 어려움

#### 9. 성적 처리 한 번에

학생 수를 입력받고, 학생마다 `이름,점수,점수,점수` 모양의 한 줄을 입력받습니다. 학생마다 세 점수의 평균을 구해 평균이 높은 순으로 순위, 이름, 평균, 최고 점수를 출력하세요. 평균이 같으면 이름 순입니다. 마지막에 전체 학생 평균의 평균과, 평균이 60 미만인 학생의 이름을 출력하세요. 그런 학생이 없으면 `없음`을 출력합니다.

`Student` 클래스는 `Name`과 점수 배열 `Scores`를 가지고, 평균을 돌려주는 계산 프로퍼티 `Average`를 둡니다.

**입력 예**

```text
3
Kim,80,90,70
Lee,95,85,90
Park,50,60,55
```

**출력 예**

```text
학생 수: 3
Kim,80,90,70
Lee,95,85,90
Park,50,60,55
== 성적표 ==
1위 Lee 평균 90.0 최고 95
2위 Kim 평균 80.0 최고 90
3위 Park 평균 55.0 최고 60
전체 평균: 75.0
평균 60 미만: Park
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Student
{
    public string Name { get; set; }
    public int[] Scores { get; set; }

    public Student(string name, int[] scores)
    {
        Name = name;
        Scores = scores;
    }

    public double Average => Scores.Average();
}

class Program
{
    static void Main()
    {
        Console.Write("학생 수: ");
        int count = int.Parse(Console.ReadLine());

        List<Student> students = new List<Student>();
        for (int i = 0; i < count; i++)
        {
            string line = Console.ReadLine();
            string[] parts = line.Split(',');
            int[] scores = parts.Skip(1).Select(p => int.Parse(p)).ToArray();
            students.Add(new Student(parts[0], scores));
        }

        List<Student> ranked = students
            .OrderByDescending(s => s.Average)
            .ThenBy(s => s.Name)
            .ToList();

        Console.WriteLine("== 성적표 ==");
        for (int i = 0; i < ranked.Count; i++)
        {
            Student s = ranked[i];
            Console.WriteLine($"{i + 1}위 {s.Name} 평균 {s.Average:F1} 최고 {s.Scores.Max()}");
        }

        Console.WriteLine($"전체 평균: {students.Average(s => s.Average):F1}");

        var low = students.Where(s => s.Average < 60).Select(s => s.Name);
        if (low.Any())
        {
            Console.WriteLine("평균 60 미만: " + string.Join(", ", low));
        }
        else
        {
            Console.WriteLine("평균 60 미만: 없음");
        }
    }
}
```

- `Split(',')`의 결과 `["Kim", "80", "90", "70"]`에서 `Skip(1)`로 이름을 건너뛰고 나머지를 정수 배열로 바꿉니다.
- `Average`는 식 본문 멤버로 만든 프로퍼티라서 읽을 때마다 `Scores.Average()`를 계산합니다. 정렬 키와 출력, 전체 평균에 모두 같은 프로퍼티를 씁니다.
- 순위 번호에 인덱스가 필요하므로 정렬 결과를 `ToList()`로 고정합니다.
- `low.Any()`로 비어 있는지 먼저 확인하고 이름을 잇습니다.

</details>

#### 10. 지연 실행 추적

다음 프로그램을 실행했을 때 출력되는 줄을 순서대로 모두 적으세요. 실행하지 말고 먼저 예측한 뒤, 실행해서 맞춰 봅니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Program
{
    static void Main()
    {
        int[] hp = { 30, 0, 50 };

        var alive = hp
            .Where(x =>
            {
                Console.WriteLine($"W {x}");
                return x > 0;
            })
            .Select(x =>
            {
                Console.WriteLine($"S {x}");
                return x * 2;
            });
        Console.WriteLine("준비 끝");

        foreach (int v in alive)
        {
            Console.WriteLine($"출력 {v}");
        }

        hp[1] = 10;
        List<int> list = alive.ToList();
        Console.WriteLine($"리스트 {list.Count}개");

        hp[2] = 0;
        foreach (int v in alive)
        {
            Console.WriteLine($"출력 {v}");
        }
        Console.WriteLine($"리스트 {list.Count}개");
    }
}
```

**입력 예**

없음

**출력 예**

출력되는 줄 전체를 순서대로 적습니다.

<details><summary>정답</summary>

```text
준비 끝
W 30
S 30
출력 60
W 0
W 50
S 50
출력 100
W 30
S 30
W 10
S 10
W 50
S 50
리스트 3개
W 30
S 30
출력 60
W 10
S 10
출력 20
W 0
리스트 3개
```

- `Where`와 `Select`는 지연 실행이라 체인을 만들 때는 아무것도 출력되지 않고 `준비 끝`이 맨 먼저 나옵니다.
- 첫 번째 `foreach`에서는 요소 하나가 `Where`와 `Select`를 끝까지 통과한 뒤 다음 요소가 출발합니다. 30은 `W`, `S`, `출력`을 거치고, 0은 `W`에서 떨어져 `S`가 없습니다.
- `hp[1]`을 10으로 바꾼 뒤의 `ToList()`는 즉시 실행이라 그 자리에서 세 요소를 모두 검사합니다. 이제 10도 통과하므로 `S 10`이 나오고 리스트는 3개입니다. `ToList()`는 `foreach`가 아니므로 `출력` 줄은 없습니다.
- `hp[2]`를 0으로 바꾼 뒤의 두 번째 `foreach`는 조회를 처음부터 다시 실행합니다. 50이 0이 되어 `W 0`에서 떨어지고, 출력은 60과 20 두 줄입니다.
- 마지막 줄의 `list`는 `ToList()` 순간의 스냅숏이라 `hp[2]`가 바뀌었어도 여전히 3개입니다.

</details>

---

[<< 이전 문서](./25-collections-advanced.md) / [다음 문서 >>](./19-console-text-rpg.md)

[상위 문서로 돌아가기](./README.md)
