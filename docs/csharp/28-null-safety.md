# Chapter 28 Null 안전성

## 학습 목표

- `null`이 생기는 곳을 알고 `NullReferenceException`이 난 줄에서 `null`인 값을 찾을 수 있다.
- `if`와 `is null`, `is not null`로 `null`을 먼저 검사하고 조기 반환할 수 있다.
- nullable 참조 형식에서 `string`과 `string?`의 뜻을 구분할 수 있다.
- `Console.ReadLine()`이 내는 CS8600, CS8604, CS8602 경고와 클래스의 CS8618 경고를 읽고 고칠 수 있다.
- `?.`, `?[]`, `??`, `??=`로 `null`을 안전하게 다룰 수 있다.
- `string input = Console.ReadLine() ?? "";`로 경고 없이 입력을 받을 수 있다.
- `!`가 경고만 끄고 검사는 하지 않는다는 것을 설명할 수 있다.
- `int?` 같은 null 허용 값 형식을 `HasValue`, `Value`, `??`로 쓸 수 있다.
- 이벤트를 `?.Invoke`로 안전하게 발생시킬 수 있다.
- "못 찾음"을 `null`, `Try` 메서드, 빈 컬렉션 가운데 알맞은 방법으로 돌려줄 수 있다.
- 프로젝트 파일의 `<Nullable>` 설정과 `#nullable` 지시문의 역할을 설명할 수 있다.

## 본문

### 30-1 `null`이 생기는 곳

**`null`**은 참조 형식 변수가 "아무 객체도 가리키지 않음"을 나타내는 값입니다. Chapter 09에서 처음 보았고, Chapter 24에서 참조 형식 변수에는 객체 자체가 아니라 힙에 있는 객체의 위치가 들어 있다는 것을 보았습니다. `null`은 그 위치 자리가 비어 있다는 표시입니다.

`null`은 코드에 `null`이라고 직접 적을 때만 생기지 않습니다. 지금까지 쓴 기능 가운데 여러 곳이 조용히 `null`을 만들어 냅니다.

| 생기는 곳 | 한 줄 예 | 언제 `null`인가 |
|---|---|---|
| 기본값 | `Monster[] slots = new Monster[3];` | 배열을 만들면 참조 형식 칸은 모두 `null`로 시작합니다 |
| 못 찾음 | `Array.Find(monsters, m => m.Name == "드래곤")` | 조건에 맞는 요소가 없으면 `null`을 돌려줍니다 |
| 못 찾음 | `list.FirstOrDefault(m => m.Hp >= 100)` | 맞는 요소가 없으면 참조 형식의 기본값 `null`을 돌려줍니다 |
| 못 찾음 | `goblin as Slime` | 변환할 수 없는 객체면 예외 대신 `null`이 됩니다 |
| 입력 끝 | `Console.ReadLine()` | 더 읽을 입력이 없으면 `null`을 돌려줍니다 |
| 직접 대입 | `target = null;` | 프로그래머가 "지금은 없음"을 나타내려고 넣습니다 |

`Console.ReadLine()`의 "입력 끝"은 28-10에서 직접 만들어 봅니다. 나머지를 한 프로그램에서 확인합니다. 결과를 변수에 담지 않고 `== null`로 바로 비교해서 출력합니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Monster
{
    public string Name;
    public int Hp;

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 20)
    {
    }
}

class Program
{
    static void Main()
    {
        Monster[] slots = new Monster[3];
        Console.WriteLine("new Monster[3]의 0번 칸이 null? " + (slots[0] == null));

        Monster[] monsters = { new Slime(), new Monster("고블린", 30) };
        Console.WriteLine("Array.Find로 드래곤 찾기가 null? " + (Array.Find(monsters, m => m.Name == "드래곤") == null));

        List<Monster> list = new List<Monster> { new Slime(), new Monster("오크", 50) };
        Console.WriteLine("FirstOrDefault로 Hp 100 이상 찾기가 null? " + (list.FirstOrDefault(m => m.Hp >= 100) == null));

        Monster goblin = monsters[1];
        Console.WriteLine("고블린 as Slime이 null? " + ((goblin as Slime) == null));
    }
}
```

**실행 결과**

```text
new Monster[3]의 0번 칸이 null? True
Array.Find로 드래곤 찾기가 null? True
FirstOrDefault로 Hp 100 이상 찾기가 null? True
고블린 as Slime이 null? True
```

- 배열 `slots`는 `new`로 만들기만 했으므로 세 칸 모두 `null`입니다. 칸은 생겼지만 그 칸이 가리킬 몬스터 객체는 아직 하나도 없습니다.
- `Array.Find`와 `FirstOrDefault`는 찾는 것이 없을 때 예외를 던지지 않고 `null`을 돌려줍니다. "없다"는 결과를 `null`로 알려 주는 방식입니다.
- `goblin`이 가리키는 객체는 `Slime`이 아니므로 `as Slime`의 결과는 `null`입니다. Chapter 13에서 본 대로 `as`는 실패하면 `null`이 됩니다.

정리하면 `null`은 "아직 없음", "찾지 못함", "더 없음"을 나타낼 때 생깁니다. 이런 값은 어딘가에서 반드시 `null`인지 확인한 뒤에 써야 합니다.

### 30-2 `NullReferenceException` 다시 보기

`null`인 변수 자체는 문제가 아닙니다. 문제는 `null`에 점(`.`)을 찍어 멤버를 쓰려 할 때 생깁니다. `monsters[0].Name`은 "0번 칸이 가리키는 객체로 가서 `Name`을 읽어라"라는 뜻인데, 가리키는 객체가 없으면 찾아갈 곳이 없습니다. 이때 **`NullReferenceException`**이 발생합니다.

```csharp
using System;

class Monster
{
    public string Name;
    public int Hp;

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
        Monster[] monsters = new Monster[3];
        monsters[1] = new Monster("고블린", 30);

        Console.WriteLine("1번 칸: " + monsters[1].Name);
        Console.WriteLine("0번 칸: " + monsters[0].Name);
        Console.WriteLine("끝");
    }
}
```

**실행 결과**

```text
1번 칸: 고블린
Unhandled exception. System.NullReferenceException: Object reference not set to an instance of an object.
   at Program.Main() in ...\Program.cs:line 23
```

- 1번 칸에는 고블린 객체를 넣었으므로 `monsters[1].Name`은 정상으로 읽힙니다.
- 0번 칸은 `new Monster[3]`이 만든 그대로 `null`입니다. 23번째 줄 `monsters[0].Name`에서 프로그램이 멈췄고 `끝`은 출력되지 않았습니다.
- 메시지 `Object reference not set to an instance of an object.`는 "객체 참조가 객체 인스턴스로 설정되지 않았다", 곧 점 앞의 값이 `null`이었다는 뜻입니다.
- 이 프로그램은 빌드 경고가 하나도 없습니다. 컴파일러는 `Monster[]` 배열의 칸이 모두 채워져 있다고 보고, 칸마다 `null`인지는 따라가지 않습니다. 경고가 없다고 해서 `null`이 없다는 뜻은 아닙니다.

```text
monsters ──▶ ┌──────┬──────┬──────┐
             │ null │  ●   │ null │
             └──────┴──┬───┴──────┘
               [0]     │ [1]   [2]
                       ▼
                 ┌──────────────┐
                 │ Name "고블린"│
                 │ Hp   30      │
                 └──────────────┘

monsters[1].Name → 화살표를 따라가 "고블린"을 읽음
monsters[0].Name → 따라갈 화살표가 없음 → NullReferenceException
```

예외가 난 줄에 점이 여러 개 있으면 점 하나하나의 왼쪽을 의심합니다. `monsters[0].Name`에서 점 왼쪽은 `monsters[0]`이고, `monsters` 자체는 배열 객체를 가리키고 있으므로 `null`인 것은 0번 칸입니다. Chapter 16에서 본 대로 호출 스택의 `line 23`이 시작점입니다.

### 30-3 `if`로 막기

`null`일 수 있는 값은 점을 찍기 전에 `null`인지 검사합니다. Chapter 09에서 쓴 `!= null` 말고도 같은 뜻의 `is null`, `is not null`이 있습니다.

| 하고 싶은 일 | 비교 연산자 | 패턴 |
|---|---|---|
| `null`인지 | `x == null` | `x is null` |
| `null`이 아닌지 | `x != null` | `x is not null` |

`is null`은 "x는 null이다"처럼 문장으로 읽혀서 뜻이 바로 보입니다. 두 형태는 이 과정의 클래스에서 같은 결과를 내므로 읽기 쉬운 쪽을 쓰면 됩니다.

메서드 안에서는 `null`을 맨 처음에 검사하고 바로 `return`하는 **조기 반환**이 읽기 쉽습니다. 나머지 코드는 "여기부터는 `null`이 아니다"라는 전제로 씁니다.

```csharp
using System;

class Monster
{
    public string Name;
    public int Hp;

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static void PrintSlot(int index, Monster monster)
    {
        if (monster is null)
        {
            Console.WriteLine($"{index}번 칸: 비어 있음");
            return;
        }

        Console.WriteLine($"{index}번 칸: {monster.Name} HP {monster.Hp}");
    }

    static void Main()
    {
        Monster[] monsters = new Monster[4];
        monsters[0] = new Monster("슬라임", 20);
        monsters[2] = new Monster("오크", 50);

        for (int i = 0; i < monsters.Length; i++)
        {
            PrintSlot(i, monsters[i]);
        }

        int count = 0;
        foreach (Monster m in monsters)
        {
            if (m is not null)
            {
                count++;
            }
        }
        Console.WriteLine($"살아 있는 몬스터: {count}마리");
    }
}
```

**실행 결과**

```text
0번 칸: 슬라임 HP 20
1번 칸: 비어 있음
2번 칸: 오크 HP 50
3번 칸: 비어 있음
살아 있는 몬스터: 2마리
```

- `PrintSlot`은 첫 줄에서 `monster is null`을 검사합니다. 빈 칸이면 안내를 출력하고 바로 `return`하므로 아래의 `monster.Name`까지 가지 않습니다.
- 검사를 통과한 뒤의 코드는 `else`로 감싸지 않아도 됩니다. `null`인 경우는 이미 메서드를 빠져나갔기 때문입니다.
- `foreach` 안의 `m is not null`은 실제로 몬스터가 들어 있는 칸만 셉니다. 4칸 가운데 2칸만 채웠으므로 2마리입니다.

### 30-4 nullable 참조 형식

검사를 깜빡하는 실수를 빌드할 때 미리 알려 주는 기능이 **nullable 참조 형식**입니다. 이 기능이 켜져 있으면 참조 형식의 이름만 쓴 타입과 뒤에 `?`를 붙인 타입이 서로 다른 약속이 됩니다.

| 선언 | 뜻 |
|---|---|
| `string name` | 이 변수에는 `null`을 넣지 않겠다 |
| `string? name` | 이 변수는 `null`일 수 있다 |
| `Monster target` | 항상 몬스터 객체를 가리킨다 |
| `Monster? target` | 몬스터가 없을 수도 있다 |

Visual Studio로 새로 만든 콘솔 프로젝트는 이 기능이 처음부터 켜져 있습니다. Chapter 03부터 `Console.ReadLine()` 줄에서 보아 온 초록 물결선 경고가 이 기능에서 나온 것입니다. 켜고 끄는 설정은 28-15에서 봅니다.

컴파일러는 변수마다 "`null`이 아님"인지 "`null`일 수 있음"인지를 코드 순서대로 따라갑니다. `null`을 넣은 직후에는 "`null`일 수 있음", 새 객체를 넣거나 `null` 검사를 통과한 뒤에는 "`null`이 아님"으로 바꿔 기억합니다.

```csharp
using System;

class Monster
{
    public string Name;
    public int Hp;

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
        string title = "용사";
        Monster? target = null;

        if (target == null)
        {
            Console.WriteLine($"{title}: 공격할 대상이 없습니다.");
        }

        target = new Monster("고블린", 30);
        Console.WriteLine($"{title}: {target.Name}을(를) 공격합니다.");

        target = null;
        Console.WriteLine($"{title}: 대상이 사라졌습니다. 대상 있음? {target != null}");
    }
}
```

**실행 결과**

```text
용사: 공격할 대상이 없습니다.
용사: 고블린을(를) 공격합니다.
용사: 대상이 사라졌습니다. 대상 있음? False
```

- `Monster? target = null;`은 "대상이 없을 수도 있다"고 선언했으므로 `null`을 넣어도 경고가 없습니다.
- 28번째 줄의 `target.Name`에도 경고가 없습니다. 바로 위에서 `new Monster(...)`를 넣었으므로 컴파일러는 이 시점의 `target`이 "`null`이 아님"이라는 것을 압니다.
- `string title`은 `?`가 없으므로 항상 문자열이 들어 있다는 약속입니다. `"용사"`로 초기화했으니 약속을 지킵니다.

컴파일러가 따라간 `target`의 상태는 다음과 같습니다.

| 줄 | 코드 | `target`의 상태 |
|---|---|---|
| 20 | `Monster? target = null;` | `null`일 수 있음 |
| 22 | `if (target == null)` | 검사만 하고 상태는 그대로 |
| 27 | `target = new Monster("고블린", 30);` | `null`이 아님 |
| 28 | `target.Name` | `null`이 아니므로 경고 없음 |
| 30 | `target = null;` | `null`일 수 있음 |

20번째 줄의 `?`를 빼고 `Monster target = null;`로 쓰면 `null`을 넣는 두 줄에 경고가 나옵니다. "`null`을 넣지 않겠다"고 약속한 변수에 `null`을 넣었기 때문입니다.

**빌드 경고**

```text
Program.cs(20,26): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(30,18): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

참조 형식에 붙인 `?`는 컴파일러에게 주는 표시일 뿐이고, 실행할 때의 타입은 바뀌지 않습니다. `Monster?` 변수도 `Monster` 객체를 가리키는 보통 참조입니다. 값 형식에 붙이는 `int?`는 이와 달리 실제로 다른 타입이 되며 28-12에서 다룹니다.

### 30-5 CS8600, CS8604, CS8602

Chapter 03부터 `Console.ReadLine()`을 쓰는 줄에는 초록 물결선이 있었습니다. 이유는 `ReadLine`의 선언에 있습니다. Visual Studio에서 `ReadLine`에 마우스를 올리면 다음 선언이 보입니다.

```text
string? Console.ReadLine()
```

반환형이 `string?`입니다. 입력이 끝나면 `null`을 돌려줄 수 있다는 뜻입니다. 이 값을 쓰는 방법에 따라 경고 번호가 달라집니다. 다음은 Chapter 20까지 써 온 모양 그대로 이름, 레벨, 가방 목록을 입력받는 프로그램입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름: ");
        string name = Console.ReadLine();
        Console.Write("레벨: ");
        int level = int.Parse(Console.ReadLine());
        Console.Write("가방(공백으로 구분): ");
        string line = Console.ReadLine();
        string[] items = line.Split(' ');

        Console.WriteLine($"{name}({name.Length}글자) Lv.{level}, 아이템 {items.Length}개");
    }
}
```

**빌드 경고**

```text
Program.cs(8,23): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(10,31): warning CS8604: 'int int.Parse(string s)'의 매개 변수 's'에 대한 가능한 null 참조 인수입니다.
Program.cs(12,23): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(13,26): warning CS8602: null 가능 참조에 대한 역참조입니다.
Program.cs(15,37): warning CS8602: null 가능 참조에 대한 역참조입니다.
```

**실행 결과** (입력: Kim, 7, 포션 검 방패)

```text
이름: Kim
레벨: 7
가방(공백으로 구분): 포션 검 방패
Kim(3글자) Lv.7, 아이템 3개
```

경고 다섯 줄은 세 종류입니다.

| 경고 | 나오는 곳 | 뜻 |
|---|---|---|
| CS8600 | 8, 12번째 줄 `string name = Console.ReadLine();` | `null`일 수 있는 값을 `null`을 넣지 않겠다고 한 `string` 변수에 담는다 |
| CS8604 | 10번째 줄 `int.Parse(Console.ReadLine())` | `null`일 수 있는 값을 `null`을 받지 않는 매개변수에 넘긴다 |
| CS8602 | 13번째 줄 `line.Split`, 15번째 줄 `name.Length` | `null`일 수 있는 값에 점을 찍어 멤버를 쓴다 |

- CS8604 메시지에 `int.Parse(string s)`의 선언이 그대로 나옵니다. 매개변수 `s`가 `string?`가 아니라 `string`이라서 `null`을 받지 않는다는 뜻입니다. `new Player(name)`처럼 `string` 매개변수를 가진 생성자에 넘겨도 같은 CS8604가 `'Player.Player(string name)'의 매개 변수 'name'에 대한 가능한 null 참조 인수입니다.`로 나옵니다.
- CS8602의 "역참조"는 참조를 따라가 객체의 멤버를 쓰는 것, 곧 점을 찍는 것입니다. 28-2의 `NullReferenceException`이 나는 바로 그 동작입니다.
- 8번째 줄에서 CS8600이 났는데 15번째 줄 `name.Length`에서 CS8602가 또 나옵니다. 경고가 난 줄을 지나도 `name`은 여전히 `null`일 수 있기 때문입니다.

고치는 방법은 두 단계입니다. 먼저 `ReadLine`의 결과를 `string?` 변수에 받습니다. 타입이 맞으므로 CS8600은 사라집니다. 하지만 `null`일 수 있다는 사실은 그대로이므로, 그 값을 `int.Parse`에 넘기는 곳의 CS8604와 점을 찍는 곳의 CS8602는 남습니다. 경고가 위치만 옮겨 갑니다.

그래서 세 값을 쓰기 전에 `null`인지 검사하고, 하나라도 `null`이면 조기 반환합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름: ");
        string? name = Console.ReadLine();
        Console.Write("레벨: ");
        string? levelText = Console.ReadLine();
        Console.Write("가방(공백으로 구분): ");
        string? line = Console.ReadLine();

        if (name == null || levelText == null || line == null)
        {
            Console.WriteLine();
            Console.WriteLine("입력이 중간에 끝났습니다.");
            return;
        }

        int level = int.Parse(levelText);
        string[] items = line.Split(' ');

        Console.WriteLine($"{name}({name.Length}글자) Lv.{level}, 아이템 {items.Length}개");
    }
}
```

**실행 결과** (입력: Kim, 7, 포션 검 방패)

```text
이름: Kim
레벨: 7
가방(공백으로 구분): 포션 검 방패
Kim(3글자) Lv.7, 아이템 3개
```

- 빌드 경고가 0개입니다. 14번째 줄의 `if`를 통과한 뒤로는 컴파일러가 세 변수를 모두 "`null`이 아님"으로 압니다. 그래서 21번째 줄의 `int.Parse(levelText)`, 22번째 줄의 `line.Split`, 24번째 줄의 `name.Length`에 경고가 없습니다.
- 입력이 중간에 끝나면 `if` 안으로 들어가 `입력이 중간에 끝났습니다.`를 출력하고 끝납니다. 입력을 끝내는 방법은 28-10에서 봅니다.

Visual Studio에서는 다음 순서로 확인합니다.

1. 고치기 전 코드의 13번째 줄 `line.Split`에서 `line` 아래 초록 물결선에 마우스를 올립니다. 설명 상자에 `CS8602`와 함께 `line`이 여기에서 `null`일 수 있다는 설명이 뜹니다.
2. 고친 코드의 22번째 줄 `line`에는 물결선이 없습니다. 마우스를 올리면 `line`이 여기에서 `null`이 아니라는 설명이 뜹니다.

### 30-6 CS8618

클래스의 `string` 필드나 프로퍼티는 `null`을 넣지 않겠다는 약속입니다. 그런데 처음 값을 주지 않으면 객체를 만든 순간 그 값은 `null`이므로 약속이 처음부터 깨집니다. 컴파일러는 이것을 **CS8618**로 알려 줍니다.

```csharp
using System;

class Player
{
    public string Name { get; set; }
    public string Title { get; set; }
    public string Guild { get; set; }
    public int Level { get; set; }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        Console.WriteLine(p.Name.Length);
    }
}
```

**빌드 경고**

```text
Program.cs(5,19): warning CS8618: null을 허용하지 않는 속성 'Name'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 속성을(를) nullable로 선언하는 것이 좋습니다.
Program.cs(6,19): warning CS8618: null을 허용하지 않는 속성 'Title'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 속성을(를) nullable로 선언하는 것이 좋습니다.
Program.cs(7,19): warning CS8618: null을 허용하지 않는 속성 'Guild'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 속성을(를) nullable로 선언하는 것이 좋습니다.
```

**실행 결과**

```text
Unhandled exception. System.NullReferenceException: Object reference not set to an instance of an object.
   at Program.Main() in ...\Program.cs:line 16
```

- 경고는 프로퍼티를 선언한 줄에 나옵니다. "생성자가 끝날 때까지 `null`이 아닌 값을 넣어야 한다"는 뜻입니다. `Level`은 `int`라서 처음 값이 0이므로 경고가 없습니다.
- 16번째 줄 `p.Name.Length`에는 CS8602가 없습니다. `Name`이 `string`으로 선언되어 있어 컴파일러는 `null`이 아니라고 믿습니다. 선언한 줄의 경고를 무시하면 이렇게 경고 없는 줄에서 예외가 납니다.
- 메시지의 `required` 한정자는 이 과정에서 쓰지 않습니다.

고치는 방법은 세 가지이고, 값의 성격에 따라 고릅니다.

| 방법 | 코드 | 알맞은 경우 |
|---|---|---|
| 생성자에서 넣기 | `public Player(string name) { Name = name; }` | 객체마다 반드시 있어야 하고 값이 객체마다 다르다 |
| 처음 값 주기 | `public string Title { get; set; } = "";` | 비어 있는 문자열로 시작해도 의미가 통한다 |
| `string?`로 선언 | `public string? Guild { get; set; }` | 정말로 "없음"이 있을 수 있고 그것을 구분해야 한다 |

세 방법을 한 클래스에 모두 써 봅니다. 이름은 반드시 있어야 하므로 생성자에서, 칭호는 빈 문자열로 시작해도 되므로 `= ""`로, 길드는 가입하지 않은 상태가 있으므로 `string?`로 선언합니다.

```csharp
using System;

class Player
{
    public string Name { get; set; }
    public string Title { get; set; } = "";
    public string? Guild { get; set; }
    public int Level { get; set; } = 1;

    public Player(string name)
    {
        Name = name;
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player("Kim");
        Console.WriteLine($"이름: {p.Name} ({p.Name.Length}글자)");
        Console.WriteLine($"칭호: [{p.Title}] ({p.Title.Length}글자)");

        if (p.Guild == null)
        {
            Console.WriteLine("길드: 없음");
        }
        else
        {
            Console.WriteLine($"길드: {p.Guild}");
        }

        p.Title = "초보 용사";
        p.Guild = "새벽";
        Console.WriteLine($"{p.Title} {p.Name}, 길드 {p.Guild}");
    }
}
```

**실행 결과**

```text
이름: Kim (3글자)
칭호: [] (0글자)
길드: 없음
초보 용사 Kim, 길드 새벽
```

- `Name`은 생성자 매개변수로 받으므로 `new Player()`처럼 이름 없이 만드는 코드는 빌드 오류가 됩니다. 이름 없는 플레이어가 생길 수 없습니다.
- `Title`은 빈 문자열이라 `Length`가 0입니다. `null`이 아니므로 바로 점을 찍어도 됩니다.
- `Guild`는 `string?`이므로 쓰기 전에 `null`을 검사했습니다. 검사 없이 `p.Guild.Length`를 쓰면 CS8602가 나옵니다.

Chapter 09부터 `string` 필드에 `= ""`를 붙이거나 생성자에서 값을 넣은 것은 이 경고를 피하기 위해서였습니다. Chapter 25, 26에서 본 델리게이트 필드와 이벤트의 CS8618은 28-13에서 고칩니다.

지금까지 나온 nullable 경고를 모으면 다음과 같습니다. 모두 "여기서 `null`이 문제가 될 수 있다"는 같은 뿌리에서 나옵니다.

| 경고 | 메시지 | 고치는 방법 |
|---|---|---|
| CS8600 | null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다. | 받는 변수를 `string?`처럼 선언하거나 `??`로 기본값을 준다 |
| CS8601 | 가능한 null 참조 할당입니다. | 필드나 프로퍼티에 넣기 전에 검사하거나 `??`를 쓴다. 델리게이트에서 `-=`로 메서드를 빼면 결과가 `null`일 수 있으므로 변수를 `LogHandler?`처럼 선언한다 |
| CS8602 | null 가능 참조에 대한 역참조입니다. | 점을 찍거나 델리게이트를 부르기 전에 검사하거나 `?.`를 쓴다 |
| CS8603 | 가능한 null 참조 반환입니다. | 반환형을 `Monster?`, `T?`처럼 선언한다 |
| CS8604 | '…'의 매개 변수 '…'에 대한 가능한 null 참조 인수입니다. | 넘기기 전에 검사하거나 `??`로 기본값을 준다 |
| CS8618 | null을 허용하지 않는 속성 '…'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. | 생성자, `= ""`, `?` 가운데 하나 |
| CS8767 | '…'의 'other' 매개 변수 형식에서 참조 형식의 null 허용 여부가 … 일치하지 않습니다 | `CompareTo(Player? other)`로 선언하고 `other`가 `null`이면 1을 돌려준다 |

### 30-7 `?.` null 조건 연산자

`if`로 검사하는 코드는 안전하지만 길어집니다. **null 조건 연산자** `?.`는 "왼쪽이 `null`이면 멈추고 `null`을 결과로 내고, 아니면 점을 찍는다"를 한 번에 씁니다.

| 식 | 왼쪽이 객체일 때 | 왼쪽이 `null`일 때 |
|---|---|---|
| `player.Name` | `Name` 값 | `NullReferenceException` |
| `player?.Name` | `Name` 값 | `null` |
| `player?.Weapon?.Name` | 무기가 있으면 무기 이름 | `player`나 `Weapon` 가운데 하나라도 `null`이면 `null` |
| `names?[0]` | 0번 요소 | `null` |

배열이나 리스트의 인덱스 앞에 붙이는 `?[]`도 같은 일을 합니다. 왼쪽 배열이 `null`이면 인덱스를 읽지 않고 `null`을 냅니다.

아래 파티는 세 자리이고, Kim은 검을 들었고 Lee는 맨손이며 마지막 자리는 비어 있습니다. 무기는 없을 수 있으므로 `Weapon?`로 선언했고, 파티 배열의 칸도 비어 있을 수 있으므로 `Player?[]`로 선언했습니다.

```csharp
using System;

class Weapon
{
    public string Name;
    public int Atk;

    public Weapon(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }
}

class Player
{
    public string Name;
    public Weapon? Weapon;

    public Player(string name)
    {
        Name = name;
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim");
        kim.Weapon = new Weapon("검", 10);
        Player lee = new Player("Lee");
        Player?[] party = { kim, lee, null };

        for (int i = 0; i < party.Length; i++)
        {
            Player? p = party[i];
            string? name = p?.Name;
            string? weaponName = p?.Weapon?.Name;
            Console.WriteLine($"{i}번 자리: 이름 [{name}], 무기 [{weaponName}], 무기가 null? {weaponName == null}");
        }

        string[]? names = null;
        string? first = names?[0];
        Console.WriteLine($"names?[0]: [{first}], null? {first == null}");
    }
}
```

**실행 결과**

```text
0번 자리: 이름 [Kim], 무기 [검], 무기가 null? False
1번 자리: 이름 [Lee], 무기 [], 무기가 null? True
2번 자리: 이름 [], 무기 [], 무기가 null? True
names?[0]: [], null? True
```

- 0번 자리는 플레이어도 무기도 있으므로 `p?.Weapon?.Name`이 `"검"`입니다.
- 1번 자리는 `p`는 있지만 `Weapon`이 `null`입니다. 두 번째 `?.`에서 멈추고 결과가 `null`이 되었습니다. 문자열 보간에서 `null`은 아무것도 출력하지 않으므로 `[]`로 보입니다.
- 2번 자리는 `p` 자체가 `null`이라 첫 번째 `?.`에서 멈췄습니다. 예외가 나지 않았습니다.
- `names?[0]`은 `names`가 `null`이므로 0번 칸을 읽지 않고 `null`을 냈습니다.

`?.`의 결과는 언제나 `null`일 수 있으므로 받는 변수도 `string?`이어야 합니다. `string name = p?.Name;`으로 쓰면 CS8600이 나옵니다. 끝의 멤버가 `int`처럼 값 형식이면 `p?.Weapon?.Atk`의 결과는 `int?`가 되며, 이 타입은 28-12에서 다룹니다.

### 30-8 `??` null 병합 연산자

`?.`로 얻은 `null`을 화면에 그대로 내보내면 28-7처럼 빈칸이 됩니다. **null 병합 연산자** `??`는 "왼쪽이 `null`이 아니면 왼쪽, `null`이면 오른쪽"을 냅니다.

```text
name ?? "이름 없음"
 │         │
 │         └─ name이 null일 때 쓸 값
 └─ null이 아니면 이 값을 그대로 씀
```

`??`의 결과는 오른쪽에 `null`이 아닌 값을 주면 `null`일 수 없습니다. 그래서 `string?`인 값을 `string` 변수에 경고 없이 담을 수 있습니다. 오른쪽 식은 왼쪽이 `null`일 때만 계산됩니다.

```csharp
using System;

class Weapon
{
    public string Name;
    public int Atk;

    public Weapon(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }
}

class Player
{
    public string Name;
    public Weapon? Weapon;

    public Player(string name)
    {
        Name = name;
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim");
        kim.Weapon = new Weapon("검", 10);
        Player lee = new Player("Lee");
        Player?[] party = { kim, lee, null };

        for (int i = 0; i < party.Length; i++)
        {
            Player? p = party[i];
            string name = p?.Name ?? "빈 자리";
            string weaponName = p?.Weapon?.Name ?? "맨손";
            int atk = 5 + (p?.Weapon?.Atk ?? 0);
            Console.WriteLine($"{i}번 자리: {name}, 무기 {weaponName}, 공격력 {atk}");
        }

        string? nickname = null;
        Console.WriteLine("닉네임: " + (nickname ?? "이름 없음"));
        nickname = "Jinwoo";
        Console.WriteLine("닉네임: " + (nickname ?? "이름 없음"));
    }
}
```

**실행 결과**

```text
0번 자리: Kim, 무기 검, 공격력 15
1번 자리: Lee, 무기 맨손, 공격력 5
2번 자리: 빈 자리, 무기 맨손, 공격력 5
닉네임: 이름 없음
닉네임: Jinwoo
```

- `p?.Weapon?.Name ?? "맨손"`은 `?.`와 `??`를 이은 모양입니다. 사슬 중간 어디에서든 `null`이 나오면 `"맨손"`이 됩니다.
- `p?.Name ?? "빈 자리"`의 결과는 `string`입니다. 받는 변수 `name`을 `string?`로 선언하지 않아도 경고가 없습니다.
- `p?.Weapon?.Atk ?? 0`은 무기가 없으면 0을 씁니다. 기본 공격력 5에 더해서 Kim은 15, 나머지는 5입니다. `??`가 `+`보다 나중에 계산되므로 괄호로 묶었습니다.
- `nickname`이 `null`일 때는 `"이름 없음"`, 값을 넣은 뒤에는 그 값이 출력되었습니다.

### 30-9 `??=`

`??=`는 "왼쪽이 `null`일 때만 오른쪽 값을 대입한다"입니다. `x ??= 값;`은 다음 `if`문을 줄여 쓴 것입니다.

```text
x ??= 값;        if (x == null)
                 {
                     x = 값;
                 }
```

자주 쓰는 곳은 **필요할 때 만들기**입니다. 아이템을 한 번도 넣지 않은 가방은 리스트를 만들 필요가 없습니다. 리스트 필드를 `null`로 두었다가 처음 넣을 때 `??=`로 만듭니다.

```csharp
using System;
using System.Collections.Generic;

class Inventory
{
    private List<string>? items;

    public void Add(string item)
    {
        if (items == null)
        {
            Console.WriteLine("(목록을 처음 만듭니다)");
        }
        items ??= new List<string>();
        items.Add(item);
    }

    public void Print()
    {
        if (items == null)
        {
            Console.WriteLine("가방: 비어 있음");
            return;
        }
        Console.WriteLine($"가방: {string.Join(", ", items)} ({items.Count}개)");
    }
}

class Program
{
    static void Main()
    {
        Inventory bag = new Inventory();
        bag.Print();

        bag.Add("포션");
        bag.Add("검");
        bag.Add("열쇠");
        bag.Print();

        string? title = "초보 용사";
        title ??= "칭호 없음";
        Console.WriteLine($"칭호: {title}");
    }
}
```

**실행 결과**

```text
가방: 비어 있음
(목록을 처음 만듭니다)
가방: 포션, 검, 열쇠 (3개)
칭호: 초보 용사
```

- 처음 `Print`를 부를 때는 `items`가 `null`이라 `가방: 비어 있음`이 나옵니다.
- 첫 번째 `Add`에서 `items`가 `null`이므로 `??=`가 리스트를 만들었습니다. 두 번째, 세 번째 `Add`에서는 이미 리스트가 있으므로 `??=`가 아무것도 하지 않았고, `(목록을 처음 만듭니다)`도 한 번만 나왔습니다.
- `items ??= new List<string>();` 다음 줄의 `items.Add`에는 경고가 없습니다. 컴파일러는 `??=`를 지난 `items`가 `null`이 아니라는 것을 압니다.
- `title`에는 이미 `"초보 용사"`가 있어서 `??=`가 값을 바꾸지 않았습니다.

### 30-10 입력을 안전하게 받기

`Console.ReadLine()`이 `null`을 돌려주는 것은 더 읽을 입력이 없을 때입니다. 콘솔 창에서는 줄 맨 앞에서 `Ctrl + Z`를 누른 뒤 Enter를 치면 입력이 끝납니다. 화면에는 `^Z`로 보입니다.

빈 줄과 입력 끝을 구분할 필요가 없다면 `??`로 한 줄에 처리합니다. 이 과정은 지금부터 입력을 이 모양으로 받습니다.

```csharp
string input = Console.ReadLine() ?? "";
```

입력이 끝났으면 빈 문자열이 되므로 `input`은 언제나 `string`입니다. 이후 `input.Trim()`, `input.Split(' ')`, `int.Parse(input)`에 경고가 나지 않습니다. 빈 문자열을 `int.Parse`에 넘기면 Chapter 03에서 본 `FormatException`이 나므로, 숫자는 `int.TryParse`로 검사합니다. `int.TryParse`의 매개변수는 `string?`이라서 `null`도 그대로 받고, `null`이면 `false`를 돌려줍니다.

입력 끝을 따로 처리해야 할 때는 `string?`로 받아 검사합니다. Chapter 11의 `InputHelper`에 두 방법을 모두 넣습니다. 이름은 비어 있으면 기본 이름을 쓰면 되므로 `??`로, 숫자는 입력이 끝났는데 계속 다시 물으면 끝나지 않는 반복이 되므로 `null`을 검사해 최소값을 돌려줍니다.

```csharp
using System;

static class InputHelper
{
    public static string ReadText(string prompt)
    {
        Console.Write(prompt);
        string input = Console.ReadLine() ?? "";
        return input.Trim();
    }

    public static int ReadInt(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string? text = Console.ReadLine();
            if (text == null)
            {
                Console.WriteLine($"입력이 끝나 {min}을(를) 씁니다.");
                return min;
            }

            int number;
            if (!int.TryParse(text, out number))
            {
                Console.WriteLine("숫자를 입력하세요.");
                continue;
            }
            if (number < min || number > max)
            {
                Console.WriteLine($"{min}부터 {max}까지만 입력할 수 있습니다.");
                continue;
            }
            return number;
        }
    }
}

class Program
{
    static void Main()
    {
        string name = InputHelper.ReadText("이름: ");
        if (name == "")
        {
            name = "용사";
        }
        int level = InputHelper.ReadInt("레벨(1-99): ", 1, 99);
        Console.WriteLine($"{name}, 레벨 {level}로 시작합니다.");
    }
}
```

**실행 결과** (입력: Kim, abc, 7)

```text
이름: Kim
레벨(1-99): abc
숫자를 입력하세요.
레벨(1-99): 7
Kim, 레벨 7로 시작합니다.
```

**실행 결과** (입력: Enter, Ctrl+Z 뒤 Enter)

```text
이름: 
레벨(1-99): ^Z
입력이 끝나 1을(를) 씁니다.
용사, 레벨 1로 시작합니다.
```

- 첫 번째 실행은 Chapter 11의 `ReadInt`와 같이 동작합니다.
- 두 번째 실행에서 이름 자리에 Enter만 치면 `ReadLine`은 `null`이 아니라 빈 문자열 `""`을 돌려줍니다. `Main`이 빈 이름을 `"용사"`로 바꿨습니다.
- 레벨 자리에서 `Ctrl + Z`, Enter를 치면 `ReadLine`이 `null`을 돌려주고, `ReadInt`는 1을 돌려주고 끝납니다. 이 검사가 없으면 `null`을 숫자로 바꾸지 못해 "숫자를 입력하세요."를 출력하고 다시 묻기만 하므로, 입력이 끝난 뒤에도 레벨을 정하지 못합니다.
- 빌드 경고는 0개입니다. `ReadText`는 `?? ""`로, `ReadInt`는 `string?`와 검사로 경고를 없앴습니다.

| 받는 방법 | 입력 끝일 때 | 쓰는 곳 |
|---|---|---|
| `string input = Console.ReadLine() ?? "";` | 빈 문자열과 같게 처리 | 대부분의 입력 |
| `string? input = Console.ReadLine();` 뒤 `if (input == null)` | 따로 처리 | 끝까지 읽는 반복, 입력 끝에 할 일이 있을 때 |

### 30-11 `!` null 용서 연산자

값 뒤에 붙이는 `!`는 **null 용서 연산자**입니다. "이 값은 `null`이 아니다"라고 컴파일러에게 단언해서 경고를 끕니다. 검사는 하지 않습니다. 실제로 `null`이면 그대로 `NullReferenceException`이 납니다.

```csharp
using System;

class Monster
{
    public string Name;
    public int Hp;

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
        Monster[] monsters = { new Monster("슬라임", 20), new Monster("고블린", 30) };

        Monster goblin = Array.Find(monsters, m => m.Name == "고블린")!;
        Console.WriteLine($"찾음: {goblin.Name} HP {goblin.Hp}");

        Monster boss = Array.Find(monsters, m => m.Name == "드래곤")!;
        Console.WriteLine($"찾음: {boss.Name} HP {boss.Hp}");
    }
}
```

**실행 결과**

```text
찾음: 고블린 HP 30
Unhandled exception. System.NullReferenceException: Object reference not set to an instance of an object.
   at Program.Main() in ...\Program.cs:line 25
```

- `Array.Find`의 결과는 `Monster?`입니다. 뒤에 `!`를 붙였기 때문에 `Monster` 변수에 담아도 경고가 없습니다.
- 고블린은 실제로 있으므로 첫 번째는 정상입니다.
- 드래곤은 없으므로 `boss`에는 `null`이 들어갔고, 25번째 줄 `boss.Name`에서 예외가 났습니다. 빌드할 때는 경고가 하나도 없었습니다.

두 `!`를 지우면 21, 24번째 줄에 CS8600이, 22, 25번째 줄에 CS8602가 나옵니다. 경고는 정확했고, `!`는 그 경고를 덮었을 뿐입니다.

`!`는 컴파일러가 알 수 없는 사실을 프로그래머가 확실히 알 때만 씁니다. 28-14의 `TryFind`처럼 "`true`를 돌려주면 결과는 `null`이 아니다"라는 메서드의 약속이 그런 경우입니다. 확신이 없으면 `!` 대신 `if`, `?.`, `??`로 처리합니다.

| 쓰는 것 | 하는 일 | `null`일 때 |
|---|---|---|
| `if (x != null)` | 검사하고 나눔 | 다른 길로 감 |
| `x?.Name` | 검사하고 멈춤 | 결과가 `null` |
| `x ?? 기본값` | 검사하고 바꿈 | 기본값 |
| `x!.Name` | 검사하지 않음 | `NullReferenceException` |

### 30-12 null 허용 값 형식 `int?`

`int`, `double`, `bool` 같은 값 형식에는 `null`을 넣을 수 없습니다. 그런데 "기록 없음"처럼 숫자가 아직 없는 상태가 필요할 때가 있습니다. 최고 기록을 `int bestTime = 0;`으로 시작하면 0초가 진짜 기록인지 기록이 없다는 뜻인지 구분할 수 없습니다.

값 형식 뒤에 `?`를 붙인 **null 허용 값 형식**은 원래 타입의 값에 `null`을 하나 더 담을 수 있는 타입입니다. `int?`는 정수 또는 `null`을 담습니다.

| 멤버, 연산자 | 뜻 | `null`일 때 |
|---|---|---|
| `x.HasValue` | 값이 있는지 | `false` |
| `x.Value` | 들어 있는 값 | `InvalidOperationException` |
| `x ?? 0` | 값, 없으면 0 | 0 |
| `x.GetValueOrDefault()` | 값, 없으면 그 타입의 기본값 | 0 |
| `x == null` | `null`인지 | `true` |

```csharp
using System;

class Program
{
    static void PrintBest(int? bestTime)
    {
        if (bestTime.HasValue)
        {
            Console.WriteLine($"최고 기록: {bestTime.Value}초");
        }
        else
        {
            Console.WriteLine("최고 기록: 기록 없음");
        }
    }

    static void Main()
    {
        int? bestTime = null;
        PrintBest(bestTime);
        Console.WriteLine($"bestTime ?? 0: {bestTime ?? 0}, GetValueOrDefault(): {bestTime.GetValueOrDefault()}");

        int[] clearTimes = { 95, 72, 88 };
        foreach (int time in clearTimes)
        {
            if (bestTime == null || time < bestTime.Value)
            {
                bestTime = time;
                Console.WriteLine($"{time}초 클리어: 새 기록!");
            }
            else
            {
                Console.WriteLine($"{time}초 클리어");
            }
        }
        PrintBest(bestTime);
    }
}
```

**실행 결과**

```text
최고 기록: 기록 없음
bestTime ?? 0: 0, GetValueOrDefault(): 0
95초 클리어: 새 기록!
72초 클리어: 새 기록!
88초 클리어
최고 기록: 72초
```

- 처음에는 `bestTime`이 `null`이라 `HasValue`가 `false`이고 `기록 없음`이 나왔습니다. 0초라는 기록과 다르게 표시됩니다.
- `?? 0`과 `GetValueOrDefault()`는 둘 다 0을 냈습니다. 계산에 넣을 숫자가 필요할 때 씁니다.
- 첫 번째 95초는 기록이 없던 상태라 `bestTime == null`이 참이 되어 새 기록이 되었습니다. `||`의 단락 평가 덕분에 `bestTime`이 `null`일 때는 `bestTime.Value`를 읽지 않습니다.
- `PrintBest`의 매개변수도 `int?`라서 "기록 없음"을 그대로 넘길 수 있습니다.

값이 없는데 `Value`를 읽으면 예외가 납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int? bestTime = null;
        Console.WriteLine("기록을 읽습니다.");
        int seconds = bestTime.Value;
        Console.WriteLine($"{seconds}초");
    }
}
```

**빌드 경고**

```text
Program.cs(9,23): warning CS8629: Nullable 값 형식이 null일 수 있습니다.
```

**실행 결과**

```text
기록을 읽습니다.
Unhandled exception. System.InvalidOperationException: Nullable object must have a value.
   at System.Nullable`1.get_Value()
   at Program.Main() in ...\Program.cs:line 9
```

- 컴파일러는 CS8629로 미리 알려 줍니다. `HasValue`나 `== null`로 검사한 뒤에 `Value`를 읽으면 이 경고가 사라집니다.
- 메시지는 "nullable 객체에 값이 있어야 한다"는 뜻입니다. `NullReferenceException`이 아니라 `InvalidOperationException`인 것은 `int?` 변수 자체는 값 형식이라서 점을 찍을 대상은 늘 있고, 그 안에 값이 없는 것이기 때문입니다.

`string?`의 `?`는 컴파일러에게 주는 표시였지만 `int?`는 실제로 `int`와 다른 타입입니다. `int? a = 5; int b = a;`는 경고가 아니라 빌드 오류가 되므로 `a ?? 0`이나 `a.Value`로 꺼내 씁니다.

### 30-13 이벤트와 `?.Invoke`

Chapter 26에서 이벤트를 발생시킬 때는 구독자가 하나도 없으면 이벤트가 `null`이므로 먼저 `if (OnHpChanged != null)`로 확인했습니다. 이 검사와 호출을 `?.Invoke`로 한 줄에 씁니다.

```csharp
if (OnHpChanged != null)
{
    OnHpChanged(Hp);
}
```

위 코드는 아래 한 줄과 같습니다.

```csharp
OnHpChanged?.Invoke(Hp);
```

이벤트 선언에는 타입 뒤에 `?`를 붙입니다. 구독자가 없을 때는 정말로 `null`이므로 `Action<int>?`가 맞는 선언입니다. Chapter 26에서 이벤트 선언에 나오던 CS8618이 이것으로 사라집니다.

```csharp
using System;

class Player
{
    public string Name;
    public int Hp;
    public event Action<int>? OnHpChanged;
    public event Action? OnDied;

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        OnHpChanged?.Invoke(Hp);
        if (Hp == 0)
        {
            OnDied?.Invoke();
        }
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim", 30);
        kim.TakeDamage(10);
        Console.WriteLine($"구독자 없이 맞은 뒤 HP: {kim.Hp}");

        kim.OnHpChanged += hp => Console.WriteLine($"[HUD] HP {hp}");
        kim.TakeDamage(15);
        kim.TakeDamage(15);
        Console.WriteLine("OnDied에는 구독자가 없어서 아무 일도 일어나지 않았습니다.");
    }
}
```

**실행 결과**

```text
구독자 없이 맞은 뒤 HP: 20
[HUD] HP 5
[HUD] HP 0
OnDied에는 구독자가 없어서 아무 일도 일어나지 않았습니다.
```

- 첫 번째 `TakeDamage`에서는 구독자가 없어 `OnHpChanged`가 `null`입니다. `?.Invoke`가 호출을 건너뛰었고 예외가 나지 않았습니다.
- 람다를 구독한 뒤에는 HP가 바뀔 때마다 `[HUD]` 줄이 출력되었습니다.
- HP가 0이 되었지만 `OnDied`에는 아무도 구독하지 않았으므로 `OnDied?.Invoke()`도 조용히 건너뛰었습니다.

두 이벤트 선언에서 `?`를 빼면 생성자 줄에 다음 경고가 나옵니다. 이벤트도 생성자가 끝날 때 `null`이 아닌 값을 가져야 한다는 CS8618입니다.

**빌드 경고**

```text
Program.cs(10,12): warning CS8618: null을 허용하지 않는 이벤트 'OnHpChanged'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 이벤트을(를) nullable로 선언하는 것이 좋습니다.
Program.cs(10,12): warning CS8618: null을 허용하지 않는 이벤트 'OnDied'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 이벤트을(를) nullable로 선언하는 것이 좋습니다.
```

Chapter 25의 델리게이트 필드도 같습니다. `public Action<string>? OnLog;`로 선언하고 `OnLog?.Invoke(text);`로 부릅니다.

### 30-14 `null`을 돌려줄까

"찾지 못함"을 알려 주는 메서드는 몇 가지로 만들 수 있습니다. 어느 쪽이든 부르는 쪽이 "없을 수도 있다"는 것을 놓치지 않게 하는 것이 목표입니다.

| 방법 | 선언 | 부르는 쪽 | 알맞은 경우 |
|---|---|---|---|
| `null` 반환 | `Monster? Find(string name)` | `?.`, `??`, `is null`로 처리 | 결과가 하나이고 없을 수 있다 |
| `Try` 메서드 | `bool TryFind(string name, out Monster? found)` | `if (TryFind(...))`로 나눔 | 찾았는지에 따라 할 일이 확실히 갈린다 |
| 빈 컬렉션 반환 | `List<Monster> FindStrong(int minHp)` | 그대로 `foreach` | 결과가 여러 개일 수 있다 |

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name;
    public int Hp;

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class MonsterBook
{
    private List<Monster> monsters = new List<Monster>();

    public void Add(Monster monster)
    {
        monsters.Add(monster);
    }

    public Monster? Find(string name)
    {
        foreach (Monster m in monsters)
        {
            if (m.Name == name)
            {
                return m;
            }
        }
        return null;
    }

    public bool TryFind(string name, out Monster? found)
    {
        found = Find(name);
        return found != null;
    }

    public List<Monster> FindStrong(int minHp)
    {
        List<Monster> result = new List<Monster>();
        foreach (Monster m in monsters)
        {
            if (m.Hp >= minHp)
            {
                result.Add(m);
            }
        }
        return result;
    }
}

class Program
{
    static void Main()
    {
        MonsterBook book = new MonsterBook();
        book.Add(new Monster("슬라임", 20));
        book.Add(new Monster("오크", 50));

        Monster? orc = book.Find("오크");
        Monster? dragon = book.Find("드래곤");
        Console.WriteLine("Find(오크): " + (orc?.Name ?? "없음"));
        Console.WriteLine("Find(드래곤): " + (dragon?.Name ?? "없음"));

        if (book.TryFind("슬라임", out Monster? slime))
        {
            Console.WriteLine($"TryFind(슬라임): {slime!.Name} HP {slime.Hp}");
        }
        if (!book.TryFind("드래곤", out Monster? boss))
        {
            Console.WriteLine("TryFind(드래곤): 없음");
        }

        List<Monster> strong = book.FindStrong(100);
        Console.WriteLine($"FindStrong(100): {strong.Count}마리");
        foreach (Monster m in strong)
        {
            Console.WriteLine(m.Name);
        }
    }
}
```

**실행 결과**

```text
Find(오크): 오크
Find(드래곤): 없음
TryFind(슬라임): 슬라임 HP 20
TryFind(드래곤): 없음
FindStrong(100): 0마리
```

- `Find`는 반환형이 `Monster?`라서 부르는 쪽이 `Monster?` 변수에 받아야 합니다. 받은 값에 바로 점을 찍으면 CS8602가 나오므로 `?.`와 `??`로 처리했습니다. 반환형의 `?`가 "없을 수 있다"는 설명서 역할을 합니다.
- `TryFind`는 `int.TryParse`, `Dictionary`의 `TryGetValue`와 같은 모양입니다. 결과는 `bool`로, 찾은 몬스터는 `out` 매개변수로 받습니다.
- `TryFind`가 `true`를 돌려주면 `slime`은 `null`이 아니지만 컴파일러는 이 약속을 모릅니다. 그래서 `slime!.Name`에 `!`를 붙였고, 한 번 `!`를 붙인 뒤의 `slime.Hp`에는 경고가 없습니다. `Dictionary`의 `TryGetValue`는 이 약속이 컴파일러에게 알려져 있어 `!` 없이 씁니다. 그 표시를 직접 붙이는 방법은 이 과정에서 쓰지 않습니다.
- `FindStrong`은 찾은 것이 없으면 `null` 대신 빈 리스트를 돌려줍니다. 부르는 쪽은 검사 없이 `Count`를 읽고 `foreach`를 돌릴 수 있으며, `foreach`는 한 번도 돌지 않습니다.

리스트나 배열을 돌려주는 메서드는 `null`을 돌려주지 않는 것이 원칙입니다. "없음"과 "0개"는 같은 뜻이므로 빈 컬렉션 하나로 충분하고, 부르는 쪽의 검사가 모두 사라집니다.

### 30-15 프로젝트의 nullable 설정

nullable 참조 형식은 프로젝트 파일의 설정 한 줄로 켜져 있습니다. Visual Studio에서 다음 순서로 확인합니다.

1. **솔루션 탐색기**에서 프로젝트 이름을 두 번 클릭합니다. 아래는 프로젝트 이름이 `NullStudy`일 때입니다.
2. 편집기에 `NullStudy.csproj` 파일이 열립니다. 프로젝트의 설정을 적어 둔 파일입니다.
3. `<Nullable>enable</Nullable>` 줄을 찾습니다.

```xml
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net8.0</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
  </PropertyGroup>

</Project>
```

| 줄 | 뜻 |
|---|---|
| `<OutputType>Exe</OutputType>` | 실행 파일을 만든다 |
| `<TargetFramework>net8.0</TargetFramework>` | .NET 8용으로 빌드한다. `bin\Debug\net8.0` 폴더 이름이 여기서 나온다 |
| `<ImplicitUsings>enable</ImplicitUsings>` | 자주 쓰는 `using`을 자동으로 넣는다. 이 과정은 `using`을 직접 적는다 |
| `<Nullable>enable</Nullable>` | nullable 참조 형식을 켠다 |

`enable`을 `disable`로 바꾸면 프로젝트 전체에서 nullable 경고가 사라집니다. 파일 하나만 바꾸려면 파일 맨 위에 `#nullable disable` 또는 `#nullable enable`을 적습니다. 이 줄은 그 아래 코드에만 적용됩니다.

```csharp
#nullable disable
using System;

class Program
{
    static void Main()
    {
        string title = null;
        Console.WriteLine("경고 없이 빌드되었습니다.");
        Console.WriteLine(title.Length);
    }
}
```

**실행 결과**

```text
경고 없이 빌드되었습니다.
Unhandled exception. System.NullReferenceException: Object reference not set to an instance of an object.
   at Program.Main() in ...\Program.cs:line 10
```

- `#nullable disable` 아래에서는 `string title = null;`에도 `title.Length`에도 경고가 없습니다.
- 경고만 없어졌고 `null`은 그대로라서 10번째 줄에서 예외가 났습니다. 설정을 끄는 것은 위험을 없애는 방법이 아닙니다.
- 기능이 꺼진 곳에서 `string?`를 쓰면 `warning CS8632: nullable 참조 형식에 대한 주석은 코드에서 '#nullable' 주석 컨텍스트 내에만 사용되어야 합니다.`가 나옵니다. `?` 표시를 읽어 줄 기능이 꺼져 있다는 뜻입니다.

새 코드는 설정을 켠 채로 경고를 0개로 만듭니다. 오래된 코드를 옮겨 올 때 경고가 너무 많으면 그 파일에만 `#nullable disable`을 붙여 두고 하나씩 고친 뒤 지웁니다. Unity 프로젝트는 이 설정이 기본으로 꺼져 있어서, Unity 스크립트에서는 nullable 경고가 나오지 않습니다.

## 연습문제

정답 프로그램은 모두 빌드 경고 0개입니다. 입력 예의 `^Z`는 줄 맨 앞에서 `Ctrl + Z`를 누르고 Enter를 친 것이며, 입력이 끝났다는 뜻입니다.

### 쉬움

#### 1. 빈 칸 세기

`Monster[] slots = new Monster[5];`를 만들고 1번 칸에 슬라임, 3번 칸에 박쥐를 넣으세요. 칸마다 `is null`로 검사해 이름이나 `빈 칸`을 출력하고, `is not null`로 몬스터 수를 세어 마지막 줄에 출력하세요.

**입력 예**

없음

**출력 예**

```text
0번: 빈 칸
1번: 슬라임
2번: 빈 칸
3번: 박쥐
4번: 빈 칸
몬스터 2마리, 빈 칸 3개
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public string Name;

    public Monster(string name)
    {
        Name = name;
    }
}

class Program
{
    static void Main()
    {
        Monster[] slots = new Monster[5];
        slots[1] = new Monster("슬라임");
        slots[3] = new Monster("박쥐");

        int count = 0;
        for (int i = 0; i < slots.Length; i++)
        {
            if (slots[i] is null)
            {
                Console.WriteLine($"{i}번: 빈 칸");
            }
            else
            {
                Console.WriteLine($"{i}번: {slots[i].Name}");
            }

            if (slots[i] is not null)
            {
                count++;
            }
        }
        Console.WriteLine($"몬스터 {count}마리, 빈 칸 {slots.Length - count}개");
    }
}
```

빈 칸에서는 `slots[i].Name`을 읽지 않도록 `is null`을 먼저 검사합니다. 빈 칸 수는 전체 칸 수에서 몬스터 수를 빼서 구합니다.

</details>

#### 2. 경고 없는 입력

다음 프로그램은 빌드 경고 3개가 나옵니다. `Console.ReadLine() ?? ""`를 써서 출력은 그대로 두고 경고를 0개로 만드세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름: ");
        string name = Console.ReadLine();
        Console.Write("레벨: ");
        int level = int.Parse(Console.ReadLine());
        Console.WriteLine($"{name}({name.Length}글자) 레벨 {level}");
    }
}
```

```text
Program.cs(8,23): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(10,31): warning CS8604: 'int int.Parse(string s)'의 매개 변수 's'에 대한 가능한 null 참조 인수입니다.
Program.cs(11,37): warning CS8602: null 가능 참조에 대한 역참조입니다.
```

**입력 예**

```text
Kim
7
```

**출력 예**

```text
이름: Kim
레벨: 7
Kim(3글자) 레벨 7
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("이름: ");
        string name = Console.ReadLine() ?? "";
        Console.Write("레벨: ");
        int level = int.Parse(Console.ReadLine() ?? "");
        Console.WriteLine($"{name}({name.Length}글자) 레벨 {level}");
    }
}
```

- `?? ""`를 붙이면 결과가 `string`이 되므로 CS8600이 사라지고, 그 변수에 점을 찍는 11번째 줄의 CS8602도 함께 사라집니다.
- `int.Parse`에 넘기는 값도 `?? ""`로 `string`이 되어 CS8604가 사라집니다. 입력이 끝나 빈 문자열이 넘어가면 `FormatException`이 나는 것은 숫자가 아닌 글자를 입력했을 때와 같습니다.

</details>

#### 3. 무기 표시

`Player?[] party`에 검을 든 Kim, 맨손인 Lee, 빈 자리(`null`)를 넣으세요. 자리마다 `이름 - 무기`를 출력하되, 빈 자리는 이름 대신 `빈 자리`, 무기가 없으면 `맨손`을 출력하세요. `if` 없이 `?.`와 `??`만 쓰세요.

**입력 예**

없음

**출력 예**

```text
Kim - 검
Lee - 맨손
빈 자리 - 맨손
```

<details><summary>정답</summary>

```csharp
using System;

class Weapon
{
    public string Name;

    public Weapon(string name)
    {
        Name = name;
    }
}

class Player
{
    public string Name;
    public Weapon? Weapon;

    public Player(string name)
    {
        Name = name;
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim");
        kim.Weapon = new Weapon("검");
        Player lee = new Player("Lee");
        Player?[] party = { kim, lee, null };

        foreach (Player? p in party)
        {
            string name = p?.Name ?? "빈 자리";
            string weapon = p?.Weapon?.Name ?? "맨손";
            Console.WriteLine($"{name} - {weapon}");
        }
    }
}
```

`p?.Weapon?.Name`은 `p`나 `Weapon` 가운데 하나라도 `null`이면 `null`이 되고, `?? "맨손"`이 그 자리를 채웁니다.

</details>

#### 4. CS8618 세 가지로 고치기

다음 `Item` 클래스는 프로퍼티 세 줄에 모두 CS8618이 나옵니다. 이름은 반드시 있어야 하고, 설명은 비어 있어도 되며, 주인은 없을 수 있습니다. 세 프로퍼티를 각각 알맞은 방법으로 고치고, 포션(설명 없음, 주인 없음)과 검(설명 `날카로운 검`, 주인 `Kim`)을 만들어 출력하세요. 주인이 없으면 `없음`을 출력합니다.

```csharp
class Item
{
    public string Name { get; set; }
    public string Description { get; set; }
    public string Owner { get; set; }
}
```

**입력 예**

없음

**출력 예**

```text
포션: [] 주인 없음
검: [날카로운 검] 주인 Kim
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public string Name { get; set; }
    public string Description { get; set; } = "";
    public string? Owner { get; set; }

    public Item(string name)
    {
        Name = name;
    }
}

class Program
{
    static void Main()
    {
        Item potion = new Item("포션");
        Item sword = new Item("검");
        sword.Description = "날카로운 검";
        sword.Owner = "Kim";

        Item[] items = { potion, sword };
        foreach (Item item in items)
        {
            Console.WriteLine($"{item.Name}: [{item.Description}] 주인 {item.Owner ?? "없음"}");
        }
    }
}
```

| 프로퍼티 | 방법 | 이유 |
|---|---|---|
| `Name` | 생성자에서 넣기 | 이름 없는 아이템은 만들 수 없게 한다 |
| `Description` | `= ""` | 설명이 없으면 빈 문자열로 충분하다 |
| `Owner` | `string?` | 주인 없음을 구분해서 `없음`으로 출력해야 한다 |

</details>

#### 5. 최고 점수

점수를 한 줄에 하나씩 입력이 끝날 때까지 받아 가장 높은 점수를 출력하세요. 점수를 하나도 입력하지 않았으면 `최고 점수: 기록 없음`을 출력합니다. 최고 점수는 `int?` 변수에 담으세요.

**입력 예**

```text
70
95
82
^Z
```

**출력 예**

```text
최고 점수: 95
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int? best = null;
        while (true)
        {
            string? line = Console.ReadLine();
            if (line == null)
            {
                break;
            }

            int score = int.Parse(line);
            if (best == null || score > best.Value)
            {
                best = score;
            }
        }

        if (best.HasValue)
        {
            Console.WriteLine($"최고 점수: {best.Value}");
        }
        else
        {
            Console.WriteLine("최고 점수: 기록 없음");
        }
    }
}
```

- 입력이 끝나면 `ReadLine`이 `null`을 돌려주므로 `break`로 반복을 끝냅니다.
- `best`가 `null`인 동안은 첫 점수가 그대로 최고 점수가 됩니다. 처음부터 `^Z`를 입력하면 `best`가 `null`로 남아 `기록 없음`이 출력됩니다. `int best = 0;`으로 시작하면 이 경우를 0점과 구분할 수 없습니다.

</details>

### 보통

#### 6. 이름으로 몬스터 찾기

슬라임(HP 20), 고블린(HP 30), 오크(HP 50)가 든 배열에서 이름으로 몬스터를 찾는 `static Monster? FindMonster(Monster[] monsters, string name)`를 만드세요. 찾지 못하면 `null`을 돌려줍니다. 이름을 두 번 입력받아 찾은 몬스터의 HP나 `이름은(는) 없습니다.`를 출력하세요.

**입력 예**

```text
고블린
드래곤
```

**출력 예**

```text
찾을 이름: 고블린
고블린 HP 30
찾을 이름: 드래곤
드래곤은(는) 없습니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public string Name;
    public int Hp;

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Program
{
    static Monster? FindMonster(Monster[] monsters, string name)
    {
        foreach (Monster m in monsters)
        {
            if (m.Name == name)
            {
                return m;
            }
        }
        return null;
    }

    static void Main()
    {
        Monster[] monsters = { new Monster("슬라임", 20), new Monster("고블린", 30), new Monster("오크", 50) };

        for (int i = 0; i < 2; i++)
        {
            Console.Write("찾을 이름: ");
            string name = Console.ReadLine() ?? "";
            Monster? found = FindMonster(monsters, name);
            if (found is null)
            {
                Console.WriteLine($"{name}은(는) 없습니다.");
            }
            else
            {
                Console.WriteLine($"{found.Name} HP {found.Hp}");
            }
        }
    }
}
```

- 반환형 `Monster?`가 "못 찾으면 `null`"이라는 약속을 드러냅니다. 받는 변수도 `Monster?`로 선언합니다.
- `found is null` 검사를 통과한 `else` 안에서는 컴파일러가 `found`를 `null`이 아니라고 알기 때문에 `found.Name`에 경고가 없습니다.

</details>

#### 7. 체력 HUD

`Player`에 `event Action<int, int>? OnHpChanged`(현재 HP, 최대 HP)와 `event Action<string>? OnDied`(이름)를 만들고 `TakeDamage`에서 `?.Invoke`로 발생시키세요. HP는 0 아래로 내려가지 않고, 이미 0이면 아무것도 하지 않습니다. 최대 HP 50인 Kim과 Lee를 만들고 Kim의 두 이벤트에만 HUD 출력을 구독하세요. 입력이 끝날 때까지 피해량을 받아 두 사람에게 똑같이 주고, 마지막에 Lee의 HP를 출력하세요.

**입력 예**

```text
20
15
20
^Z
```

**출력 예**

```text
[HUD] Kim HP 30/50
[HUD] Kim HP 15/50
[HUD] Kim HP 0/50
[HUD] Kim이(가) 쓰러졌습니다.
구독자가 없는 Lee의 HP: 0
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public string Name;
    public int Hp;
    public int MaxHp;
    public event Action<int, int>? OnHpChanged;
    public event Action<string>? OnDied;

    public Player(string name, int maxHp)
    {
        Name = name;
        MaxHp = maxHp;
        Hp = maxHp;
    }

    public void TakeDamage(int damage)
    {
        if (Hp == 0)
        {
            return;
        }
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        OnHpChanged?.Invoke(Hp, MaxHp);
        if (Hp == 0)
        {
            OnDied?.Invoke(Name);
        }
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim", 50);
        Player lee = new Player("Lee", 50);
        kim.OnHpChanged += (hp, maxHp) => Console.WriteLine($"[HUD] Kim HP {hp}/{maxHp}");
        kim.OnDied += name => Console.WriteLine($"[HUD] {name}이(가) 쓰러졌습니다.");

        while (true)
        {
            string? line = Console.ReadLine();
            if (line == null)
            {
                break;
            }
            int damage = int.Parse(line);
            kim.TakeDamage(damage);
            lee.TakeDamage(damage);
        }
        Console.WriteLine($"구독자가 없는 Lee의 HP: {lee.Hp}");
    }
}
```

- 이벤트 선언의 `?` 덕분에 CS8618이 없고, `?.Invoke` 덕분에 구독자가 없는 Lee도 예외 없이 피해를 받습니다.
- 두 매개변수를 받는 이벤트는 람다도 `(hp, maxHp) =>`처럼 매개변수 두 개로 씁니다.

</details>

#### 8. 설정 불러오기

`키=값` 모양의 줄을 입력이 끝날 때까지 받아 `Dictionary<string, string>`에 저장하세요. 키로 값을 찾아 없으면 `null`을 돌려주는 `static string? GetSetting(Dictionary<string, string> settings, string key)`를 만들고, `name`(기본 `용사`), `volume`(기본 50, 숫자가 아니어도 50), `difficulty`(기본 `보통`)를 출력하세요.

**입력 예**

```text
name=Kim
volume=80
^Z
```

**출력 예**

```text
이름: Kim
음량: 80
난이도: 보통
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string? GetSetting(Dictionary<string, string> settings, string key)
    {
        if (settings.TryGetValue(key, out string? value))
        {
            return value;
        }
        return null;
    }

    static void Main()
    {
        Dictionary<string, string> settings = new Dictionary<string, string>();
        while (true)
        {
            string? line = Console.ReadLine();
            if (line == null)
            {
                break;
            }
            string[] parts = line.Split('=');
            if (parts.Length == 2)
            {
                settings[parts[0].Trim()] = parts[1].Trim();
            }
        }

        string name = GetSetting(settings, "name") ?? "용사";
        string difficulty = GetSetting(settings, "difficulty") ?? "보통";
        int volume;
        if (!int.TryParse(GetSetting(settings, "volume"), out volume))
        {
            volume = 50;
        }

        Console.WriteLine($"이름: {name}");
        Console.WriteLine($"음량: {volume}");
        Console.WriteLine($"난이도: {difficulty}");
    }
}
```

- 문자열 설정은 `GetSetting(...) ?? "기본값"` 한 줄로 기본값을 채웁니다.
- `int.TryParse`는 `string?`를 받으므로 `GetSetting`의 결과를 바로 넘길 수 있습니다. 키가 없어 `null`이 넘어가도, 숫자가 아니어도 `false`가 되어 50을 씁니다.

</details>

### 어려움

#### 9. 경고 0개 만들기

다음 프로그램은 빌드 경고 6개가 나오고, 고블린을 고르면 `NullReferenceException`으로 멈춥니다. `!`를 쓰지 않고 경고를 0개로 만드세요. 드롭 아이템이 없는 몬스터는 `드롭: 없음`을 출력하고, 나머지 출력은 그대로 둡니다.

```csharp
using System;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public string Drop { get; set; }
    public event Action<string> OnKilled;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Hp <= 0)
        {
            Hp = 0;
            if (OnKilled != null)
            {
                OnKilled.Invoke(Name);
            }
        }
    }
}

class Program
{
    static Monster FindMonster(Monster[] monsters, string name)
    {
        return Array.Find(monsters, m => m.Name == name);
    }

    static void Main()
    {
        Monster[] monsters = new Monster[2];
        monsters[0] = new Monster();
        monsters[0].Name = "슬라임";
        monsters[0].Hp = 20;
        monsters[0].Drop = "포션";
        monsters[1] = new Monster();
        monsters[1].Name = "고블린";
        monsters[1].Hp = 30;

        Console.Write("공격할 몬스터: ");
        string name = Console.ReadLine();
        Monster target = FindMonster(monsters, name);
        if (target == null)
        {
            Console.WriteLine($"{name}은(는) 없습니다.");
            return;
        }

        target.OnKilled += n => Console.WriteLine($"{n} 처치!");
        target.TakeDamage(50);
        string drop = target.Drop;
        Console.WriteLine($"드롭: {drop.Length}글자 아이템 {drop}");
    }
}
```

```text
Program.cs(28,16): warning CS8603: 가능한 null 참조 반환입니다.
Program.cs(5,19): warning CS8618: null을 허용하지 않는 속성 'Name'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 속성을(를) nullable로 선언하는 것이 좋습니다.
Program.cs(7,19): warning CS8618: null을 허용하지 않는 속성 'Drop'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 속성을(를) nullable로 선언하는 것이 좋습니다.
Program.cs(8,33): warning CS8618: null을 허용하지 않는 이벤트 'OnKilled'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 이벤트을(를) nullable로 선언하는 것이 좋습니다.
Program.cs(43,23): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(44,48): warning CS8604: 'Monster Program.FindMonster(Monster[] monsters, string name)'의 매개 변수 'name'에 대한 가능한 null 참조 인수입니다.
```

**입력 예**

```text
고블린
```

**출력 예**

```text
공격할 몬스터: 고블린
고블린 처치!
드롭: 없음
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public string? Drop { get; set; }
    public event Action<string>? OnKilled;

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Hp <= 0)
        {
            Hp = 0;
            OnKilled?.Invoke(Name);
        }
    }
}

class Program
{
    static Monster? FindMonster(Monster[] monsters, string name)
    {
        return Array.Find(monsters, m => m.Name == name);
    }

    static void Main()
    {
        Monster[] monsters = new Monster[2];
        monsters[0] = new Monster("슬라임", 20);
        monsters[0].Drop = "포션";
        monsters[1] = new Monster("고블린", 30);

        Console.Write("공격할 몬스터: ");
        string name = Console.ReadLine() ?? "";
        Monster? target = FindMonster(monsters, name);
        if (target is null)
        {
            Console.WriteLine($"{name}은(는) 없습니다.");
            return;
        }

        target.OnKilled += n => Console.WriteLine($"{n} 처치!");
        target.TakeDamage(50);
        string? drop = target.Drop;
        if (drop is null)
        {
            Console.WriteLine("드롭: 없음");
        }
        else
        {
            Console.WriteLine($"드롭: {drop.Length}글자 아이템 {drop}");
        }
    }
}
```

| 경고 | 고친 방법 |
|---|---|
| CS8618 `Name` | 몬스터마다 반드시 있으므로 생성자 `Monster(string name, int hp)`에서 넣는다 |
| CS8618 `Drop` | 드롭이 없는 몬스터가 있으므로 `string?`로 선언하고, 쓰는 곳에서 `is null`로 검사한다 |
| CS8618 `OnKilled` | 구독자가 없을 수 있으므로 `Action<string>?`로 선언하고 `?.Invoke`로 부른다 |
| CS8603 | `Array.Find`는 못 찾으면 `null`이므로 반환형을 `Monster?`로 바꾼다 |
| CS8600, CS8604 | `Console.ReadLine() ?? ""`로 받는다 |

- 반환형을 `Monster?`로 바꾸면 결과를 받는 `Monster target`에 새 CS8600이 나오므로 `Monster? target`으로 바꿉니다. 바로 아래의 `is null` 검사가 이미 있으므로 그 뒤의 `target.OnKilled`, `target.TakeDamage`에는 경고가 없습니다.
- `Drop`을 `string?`로 바꾸면 고블린이 멈추던 `drop.Length`에 CS8602가 나타납니다. 경고가 예외 날 자리를 알려 준 것이고, 검사를 넣어 `드롭: 없음`을 출력합니다.
- 슬라임을 입력하면 `슬라임 처치!`, `드롭: 2글자 아이템 포션`, 드래곤을 입력하면 `드래곤은(는) 없습니다.`가 고치기 전과 똑같이 나옵니다.

</details>

#### 10. 선택 장비 시스템

`Weapon`(이름, 공격력)과 `Armor`(이름, 방어력)를 만들고, `Player`에 `Weapon? Weapon`과 `Armor? Armor`를 두세요. 기본 공격력 5, 기본 방어력 2에 장비 수치를 더하는 계산 프로퍼티 `Atk`, `Def`와 상태 문자열을 돌려주는 `Describe()`를 `?.`와 `??`로 만드세요. 검(10), 도끼(15), 방패(5), 갑옷(8)을 `Dictionary`에 두고, 입력이 끝날 때까지 `장착 이름`, `해제 무기`, `해제 방어구` 명령을 받아 처리한 뒤 상태를 출력하세요. 없는 장비는 `이름: 없는 장비입니다.`를 출력합니다. 시작할 때 상태를 한 번 출력합니다.

**입력 예**

```text
장착 검
장착 방패
장착 활
장착 도끼
해제 무기
^Z
```

**출력 예**

```text
Kim 공격력 5 방어력 2 (무기 없음, 방어구 없음)
Kim 공격력 15 방어력 2 (무기 검, 방어구 없음)
Kim 공격력 15 방어력 7 (무기 검, 방어구 방패)
활: 없는 장비입니다.
Kim 공격력 20 방어력 7 (무기 도끼, 방어구 방패)
Kim 공격력 5 방어력 7 (무기 없음, 방어구 방패)
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Weapon
{
    public string Name;
    public int Atk;

    public Weapon(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }
}

class Armor
{
    public string Name;
    public int Def;

    public Armor(string name, int def)
    {
        Name = name;
        Def = def;
    }
}

class Player
{
    public string Name;
    public int BaseAtk = 5;
    public int BaseDef = 2;
    public Weapon? Weapon;
    public Armor? Armor;

    public Player(string name)
    {
        Name = name;
    }

    public int Atk => BaseAtk + (Weapon?.Atk ?? 0);
    public int Def => BaseDef + (Armor?.Def ?? 0);

    public string Describe()
    {
        return $"{Name} 공격력 {Atk} 방어력 {Def} (무기 {Weapon?.Name ?? "없음"}, 방어구 {Armor?.Name ?? "없음"})";
    }
}

class Program
{
    static void Main()
    {
        Dictionary<string, Weapon> weapons = new Dictionary<string, Weapon>();
        weapons["검"] = new Weapon("검", 10);
        weapons["도끼"] = new Weapon("도끼", 15);
        Dictionary<string, Armor> armors = new Dictionary<string, Armor>();
        armors["방패"] = new Armor("방패", 5);
        armors["갑옷"] = new Armor("갑옷", 8);

        Player kim = new Player("Kim");
        Console.WriteLine(kim.Describe());

        while (true)
        {
            string? line = Console.ReadLine();
            if (line == null)
            {
                break;
            }
            string[] parts = line.Split(' ');
            string command = parts[0];
            string target = parts.Length > 1 ? parts[1] : "";

            if (command == "장착")
            {
                if (weapons.TryGetValue(target, out Weapon? weapon))
                {
                    kim.Weapon = weapon;
                }
                else if (armors.TryGetValue(target, out Armor? armor))
                {
                    kim.Armor = armor;
                }
                else
                {
                    Console.WriteLine($"{target}: 없는 장비입니다.");
                    continue;
                }
            }
            else if (command == "해제" && target == "무기")
            {
                kim.Weapon = null;
            }
            else if (command == "해제" && target == "방어구")
            {
                kim.Armor = null;
            }
            else
            {
                Console.WriteLine("알 수 없는 명령입니다.");
                continue;
            }
            Console.WriteLine(kim.Describe());
        }
    }
}
```

- `Atk`는 `BaseAtk + (Weapon?.Atk ?? 0)`입니다. 무기가 없으면 `Weapon?.Atk`가 `null`이 되고 `?? 0`이 0으로 바꿉니다. 장비를 해제할 때는 `null`을 넣기만 하면 계산이 저절로 맞습니다.
- 장착할 장비는 `TryGetValue`로 찾습니다. `Weapon? weapon`으로 받아도 `if` 안에서는 컴파일러가 `null`이 아니라고 알기 때문에 경고 없이 `kim.Weapon`에 넣을 수 있습니다.
- `Player`에 장비가 없을 수 있다는 것이 `Weapon?`, `Armor?` 선언에 드러나므로, 이 둘을 쓰는 곳마다 컴파일러가 처리를 요구합니다.

</details>

---

[<< 이전 문서](./27-console-game-snake-tetris.md) / [다음 문서 >>](./29-test-debug-basics.md)

[상위 문서로 돌아가기](./README.md)
