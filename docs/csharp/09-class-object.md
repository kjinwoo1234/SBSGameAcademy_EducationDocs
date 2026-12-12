# Chapter 09 클래스와 객체

## 학습 목표

- 클래스와 객체의 관계를 설명하고 `new`로 객체를 만들 수 있다.
- 필드와 메서드로 객체의 상태와 동작을 만들 수 있다.
- 객체 변수가 참조라는 점과 `null`이 무엇인지 설명할 수 있다.
- 생성자와 `this`로 객체의 처음 상태를 정할 수 있다.
- `public`과 `private`으로 접근 범위를 나누고 메서드로 상태를 지킬 수 있다.
- 클래스를 별도 파일로 나누고 `namespace`와 `using`의 뜻을 설명할 수 있다.

## 본문

### 09-1 클래스가 필요한 이유

게임에 슬라임과 고블린이 나온다고 합시다. 지금까지 배운 방법으로는 몬스터마다 이름과 체력을 담을 변수를 따로 만들어야 합니다. 몬스터 두 마리면 변수가 네 개입니다.

```csharp
using System;

class Program
{
    static void PrintStatus(string name, int hp)
    {
        Console.WriteLine($"{name} HP: {hp}");
    }

    static void TakeDamage(string name, ref int hp, int damage)
    {
        hp -= damage;
        Console.WriteLine($"{name}이(가) {damage}의 피해를 입었습니다.");
    }

    static void Main()
    {
        string slimeName = "슬라임";
        int slimeHp = 20;
        string goblinName = "고블린";
        int goblinHp = 30;

        TakeDamage(slimeName, ref slimeHp, 5);
        PrintStatus(slimeName, slimeHp);
        PrintStatus(goblinName, goblinHp);

        TakeDamage(goblinName, ref slimeHp, 7);
        PrintStatus(slimeName, slimeHp);
        PrintStatus(goblinName, goblinHp);
    }
}
```

**실행 결과**

```text
슬라임이(가) 5의 피해를 입었습니다.
슬라임 HP: 15
고블린 HP: 30
고블린이(가) 7의 피해를 입었습니다.
슬라임 HP: 8
고블린 HP: 30
```

- 첫 번째 `TakeDamage`는 슬라임의 이름과 체력을 함께 넘겨서 슬라임의 체력이 15가 되었습니다.
- 두 번째 `TakeDamage`는 고블린을 때리려고 했지만 `ref slimeHp`를 잘못 넘겼습니다. 화면에는 고블린이 맞았다고 나오는데, 실제로 줄어든 것은 슬라임의 체력(8)이고 고블린은 30 그대로입니다.
- 컴파일러는 이 실수를 알려 주지 않습니다. `goblinName`과 `slimeHp`는 각각 `string`과 `int`로 타입이 맞기 때문입니다.

문제는 "슬라임의 이름"과 "슬라임의 체력"이 코드 안에서 서로 아무 관계가 없는 변수라는 점입니다. 둘이 한 몬스터의 값이라는 사실은 프로그래머의 머릿속에만 있습니다. 몬스터에 공격력, 방어력, 레벨이 붙으면 몬스터 한 마리에 변수가 다섯 개가 되고, 메서드를 부를 때마다 다섯 개를 빠짐없이 짝을 맞춰 넘겨야 합니다.

배열로 묶어도 사정은 비슷합니다.

```csharp
string[] names = { "슬라임", "고블린", "오크" };
int[] hps = { 20, 30, 50 };
int[] atks = { 3, 5, 8 };
```

이렇게 같은 인덱스끼리 한 몬스터를 이루는 배열 여러 개를 **평행 배열**이라고 합니다. 오크 한 마리를 지우려면 세 배열에서 같은 칸을 모두 지워야 하고, 하나라도 빠뜨리면 이름과 체력이 서로 다른 몬스터의 것으로 어긋납니다.

필요한 것은 "몬스터 한 마리"라는 덩어리입니다.

```text
따로 노는 변수                      하나로 묶은 몬스터

slimeName   "슬라임"                slime
slimeHp     20             →        ┌──────────────────┐
goblinName  "고블린"                │ Name  "슬라임"   │
goblinHp    30                      │ Hp    20         │
                                    └──────────────────┘
                                    goblin
                                    ┌──────────────────┐
                                    │ Name  "고블린"   │
                                    │ Hp    30         │
                                    └──────────────────┘
```

C#에서는 이런 덩어리의 모양을 **클래스**로 정합니다. 클래스는 관련된 값과 동작을 하나로 묶은 **새 타입의 설계도**입니다. `int`가 정수 하나를 담는 타입이라면, 직접 만든 `Monster` 클래스는 이름과 체력을 함께 담는 타입이 됩니다.

### 09-2 클래스 정의와 객체 만들기

클래스는 `class` 예약어 뒤에 이름을 적고, 중괄호 안에 담을 값을 변수처럼 선언해서 만듭니다.

```csharp
using System;

class Monster
{
    public string Name = "";
    public int Hp;
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster();
        slime.Name = "슬라임";
        slime.Hp = 20;

        Console.WriteLine($"{slime.Name} HP: {slime.Hp}");
    }
}
```

**실행 결과**

```text
슬라임 HP: 20
```

코드를 위에서부터 읽어 봅니다.

| 코드 | 뜻 |
|---|---|
| `class Monster { ... }` | `Monster`라는 새 타입을 정의합니다. `class Program`과 나란히, 그 위에 적습니다. |
| `public string Name = "";` | 몬스터마다 가질 문자열 값 `Name`을 선언하고 처음 값을 빈 문자열로 줍니다. |
| `public int Hp;` | 몬스터마다 가질 정수 값 `Hp`를 선언합니다. |
| `Monster slime` | `Monster` 타입의 변수 `slime`을 선언합니다. `int hp`와 모양이 같습니다. |
| `new Monster()` | `Monster` 설계도로 실제 몬스터 하나를 만듭니다. |
| `slime.Name = "슬라임";` | `slime`이 가리키는 몬스터의 `Name`에 값을 넣습니다. |

클래스 안에 선언한 변수를 **필드**라고 합니다. 필드는 객체가 가지는 상태입니다. 클래스에 들어 있는 필드와 메서드를 통틀어 **멤버**라고 부릅니다.

`new 클래스이름()`으로 만든 실물을 **객체**라고 합니다. 어떤 클래스로 만든 객체라는 점을 강조할 때는 **인스턴스**라고 부릅니다. "`slime`은 `Monster`의 인스턴스입니다"처럼 씁니다.

```text
     설계도 (클래스)                       실물 (객체)
┌───────────────────┐   new Monster()   ┌────────────────────┐
│ class Monster     │ ────────────────▶ │ Name   "슬라임"    │
│   string Name     │                   │ Hp     20          │
│   int    Hp       │                   └────────────────────┘
└───────────────────┘
```

설계도 한 장으로 집을 여러 채 지을 수 있는 것처럼, 클래스 하나로 객체를 몇 개든 만들 수 있습니다. 클래스 자체에는 값이 들어 있지 않습니다. 값은 `new`로 만든 객체마다 들어 있습니다.

- 객체의 멤버는 `객체.멤버` 모양으로 씁니다. 점(`.`)은 "~의"로 읽습니다. `slime.Hp`는 "slime의 Hp"입니다. `Console.WriteLine`, `s.Length`도 같은 점입니다.
- `public`은 이 필드를 클래스 밖, 여기서는 `Main`에서 쓸 수 있게 여는 표시입니다. 자세한 뜻은 09-9에서 다룹니다.
- 클래스 이름과 `public` 필드 이름은 `Monster`, `Hp`처럼 대문자로 시작합니다.
- 문자열 필드에 `= ""`를 붙이지 않으면 처음 값이 비어 있다는 뜻의 `null`이 되고 초록 물결선 경고 `CS8618`이 나옵니다. 이 과정은 문자열 필드에 항상 처음 값을 줍니다. `null`은 09-6에서 다룹니다.

`class Program`도 클래스입니다. 지금까지는 객체를 만들지 않고 `Main`을 담아 두는 상자로만 썼습니다. 그렇게 쓸 수 있는 이유는 `static`과 관련이 있으며 Chapter 11에서 다룹니다.

### 09-3 객체마다 따로 있는 필드

`new`를 부를 때마다 새 객체가 하나씩 생기고, 객체마다 자기 필드를 따로 가집니다. 한 객체의 필드를 바꿔도 다른 객체의 필드는 그대로입니다.

```csharp
using System;

class Monster
{
    public string Name = "";
    public int Hp;
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster();
        slime.Name = "슬라임";
        slime.Hp = 20;

        Monster goblin = new Monster();
        goblin.Name = "고블린";
        goblin.Hp = 30;

        Console.WriteLine($"{slime.Name} HP: {slime.Hp}");
        Console.WriteLine($"{goblin.Name} HP: {goblin.Hp}");

        slime.Hp = 5;
        Console.WriteLine("슬라임의 HP만 5로 바꿈");
        Console.WriteLine($"{slime.Name} HP: {slime.Hp}");
        Console.WriteLine($"{goblin.Name} HP: {goblin.Hp}");

        Monster empty = new Monster();
        Console.WriteLine($"[{empty.Name}] HP: {empty.Hp}");
    }
}
```

**실행 결과**

```text
슬라임 HP: 20
고블린 HP: 30
슬라임의 HP만 5로 바꿈
슬라임 HP: 5
고블린 HP: 30
[] HP: 0
```

- `slime.Hp = 5;`는 슬라임 객체의 `Hp`만 바꿉니다. 고블린의 `Hp`는 30 그대로입니다. 두 객체는 같은 설계도로 만들었지만 서로 다른 물건입니다.
- `empty`는 필드에 아무것도 넣지 않은 객체입니다. `Name`은 선언할 때 준 처음 값 `""`라서 대괄호 사이가 비어 있고, `Hp`는 0입니다.

```text
slime                    goblin                   empty
┌────────────────┐       ┌────────────────┐       ┌────────────────┐
│ Name "슬라임"  │       │ Name "고블린"  │       │ Name ""        │
│ Hp   5         │       │ Hp   30        │       │ Hp   0         │
└────────────────┘       └────────────────┘       └────────────────┘
```

필드에 처음 값을 주지 않으면 타입마다 정해진 **기본값**이 들어갑니다. 배열 요소의 기본값과 같습니다.

| 필드 타입 | 기본값 | 출력 모양 |
|---|---|---|
| `int`, `long` | `0` | `0` |
| `double`, `float` | `0` | `0` |
| `bool` | `false` | `False` |
| `char` | 문자 코드 0 | 보이지 않음 |
| `string`과 클래스 타입 | `null` | 아무것도 출력되지 않음 |

지역 변수는 값을 넣기 전에 읽으면 빌드 오류 CS0165가 나지만, 필드는 객체가 만들어질 때 기본값으로 채워지므로 바로 읽을 수 있습니다.

### 09-4 메서드 넣기

클래스에는 필드뿐 아니라 메서드도 넣을 수 있습니다. 클래스 안의 메서드는 그 클래스 객체가 하는 **동작**입니다. 09-1에서 메서드에 이름과 체력을 따로 넘기던 일을, 몬스터가 스스로 하게 만들어 봅니다.

```csharp
using System;

class Monster
{
    public string Name = "";
    public int Hp;

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP: {Hp}");
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        Console.WriteLine($"{Name}이(가) {damage}의 피해를 입었습니다.");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster();
        slime.Name = "슬라임";
        slime.Hp = 20;

        Monster goblin = new Monster();
        goblin.Name = "고블린";
        goblin.Hp = 30;

        slime.TakeDamage(5);
        goblin.TakeDamage(7);

        slime.PrintStatus();
        goblin.PrintStatus();
    }
}
```

**실행 결과**

```text
슬라임이(가) 5의 피해를 입었습니다.
고블린이(가) 7의 피해를 입었습니다.
슬라임 HP: 15
고블린 HP: 23
```

- `slime.TakeDamage(5)`를 부르면 메서드 안의 `Hp`와 `Name`은 `slime`의 필드입니다. 그래서 슬라임의 체력이 15가 되었습니다.
- 같은 메서드를 `goblin.TakeDamage(7)`로 부르면 이번에는 `goblin`의 필드를 씁니다. 고블린의 체력이 23이 되었습니다.
- 09-1과 달리 이름과 체력을 인자로 넘기지 않습니다. 메서드가 자기 객체의 필드를 직접 쓰므로 다른 몬스터의 체력을 잘못 넘기는 실수가 생길 수 없습니다.

```text
slime.TakeDamage(5)                    goblin.TakeDamage(7)
   │                                       │
   ▼                                       ▼
┌──────────────────┐                   ┌──────────────────┐
│ Name "슬라임"    │                   │ Name "고블린"    │
│ Hp   20 → 15     │                   │ Hp   30 → 23     │
└──────────────────┘                   └──────────────────┘
 메서드 안의 Hp는 이 Hp                  메서드 안의 Hp는 이 Hp
```

`Program`에 만든 메서드에는 `static`을 붙였지만 `Monster`의 메서드에는 붙이지 않았습니다. `static`이 없는 메서드는 객체마다 불리는 메서드입니다. 반드시 `slime.PrintStatus()`처럼 객체를 앞에 적고 부르며, 앞에 적은 객체의 필드를 씁니다. 두 종류의 차이는 Chapter 11에서 다룹니다.

이 `TakeDamage`는 체력이 0보다 작아져도 그대로 뺍니다. 체력이 음수가 되지 않게 막는 방법은 09-10에서 다룹니다.

### 09-5 객체 변수는 참조다

`int` 변수를 다른 변수에 대입하면 값이 복사됩니다. 배열 변수를 대입하면 배열이 복사되지 않고 두 변수가 같은 배열을 가리킵니다. 객체 변수는 배열 변수처럼 동작합니다.

```csharp
using System;

class Monster
{
    public string Name = "";
    public int Hp;
}

class Program
{
    static void Main()
    {
        Monster a = new Monster();
        a.Name = "슬라임";
        a.Hp = 20;

        Monster b = a;
        b.Hp = 1;

        Console.WriteLine($"a.Hp: {a.Hp}");
        Console.WriteLine($"b.Hp: {b.Hp}");
        Console.WriteLine($"a == b: {a == b}");

        Monster c = new Monster();
        c.Name = "슬라임";
        c.Hp = 1;

        Console.WriteLine($"c.Hp: {c.Hp}");
        Console.WriteLine($"a == c: {a == c}");
    }
}
```

**실행 결과**

```text
a.Hp: 1
b.Hp: 1
a == b: True
c.Hp: 1
a == c: False
```

- `b.Hp = 1;`로 `b`만 바꿨는데 `a.Hp`도 1이 되었습니다.
- `a == b`는 `True`, `a == c`는 `False`입니다. `a`와 `c`는 이름도 체력도 같은데 다르다고 나옵니다.

객체 변수에는 객체 자체가 들어 있지 않습니다. 객체는 메모리의 다른 곳에 만들어지고, 변수에는 "그 객체가 어디 있는지"만 들어 있습니다. 이렇게 객체를 가리키는 값을 **참조**라고 합니다.

```text
Monster a = new Monster();      Monster b = a;             Monster c = new Monster();

 a ──┐                           a ──┐                      c ──┐
     ▼                               ▼                          ▼
 ┌──────────────┐                ┌──────────────┐           ┌──────────────┐
 │ Name "슬라임"│                │ Name "슬라임"│           │ Name "슬라임"│
 │ Hp   20      │                │ Hp   1       │           │ Hp   1       │
 └──────────────┘                └──────────────┘           └──────────────┘
                                     ▲                       a, b와는 다른 객체
                                 b ──┘
                                 객체는 하나, 화살표는 둘
```

- `Monster b = a;`는 객체를 복사하지 않고 화살표만 복사합니다. `a`와 `b`는 같은 객체를 부르는 두 이름입니다. 그래서 `b.Hp`를 바꾸면 `a.Hp`로 읽어도 바뀐 값이 나옵니다.
- 객체는 `new`를 부를 때만 새로 생깁니다. 이 프로그램은 `new`를 두 번 불렀으므로 객체도 두 개입니다.
- 객체 변수에 쓴 `==`는 "값이 같은가"가 아니라 "같은 객체를 가리키는가"를 묻습니다. `a`와 `c`는 필드 값이 모두 같지만 서로 다른 객체라서 `False`입니다.

배열을 메서드에 넘기면 메서드 안에서 바꾼 요소가 호출한 쪽에도 보이던 것도 같은 이유입니다. 배열도 참조로 다루어집니다. 값이 복사되는 타입과 참조가 복사되는 타입의 구분은 Chapter 24에서 다룹니다.

### 09-6 `null`

객체 변수는 화살표를 담는 변수입니다. 화살표가 아무 객체도 가리키지 않는 상태도 있는데, 이 상태를 **`null`**이라고 합니다. `null`은 "아직 가리키는 객체가 없다"는 뜻의 값입니다. 숫자 0이나 빈 문자열 `""`과는 다릅니다. 빈 문자열은 글자가 0개인 문자열 객체이지만, `null`은 객체 자체가 없습니다.

`null`인 변수로 멤버를 쓰면 무슨 일이 생기는지 확인해 봅니다.

```csharp
using System;

class Monster
{
    public string Name = "";
    public int Hp;

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP: {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster m = new Monster();
        m.Name = "슬라임";
        m.Hp = 20;
        m.PrintStatus();

        m = null;
        m.PrintStatus();
        Console.WriteLine("끝");
    }
}
```

**빌드 경고**

```text
Program.cs(23,13): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(24,9): warning CS8602: null 가능 참조에 대한 역참조입니다.
```

**실행 결과**

```text
슬라임 HP: 20
Unhandled exception. System.NullReferenceException: Object reference not set to an instance of an object.
   at Program.Main() in ...\Program.cs:line 24
```

- 첫 번째 `m.PrintStatus()`는 정상으로 동작합니다.
- `m = null;` 뒤에는 `m`이 아무 객체도 가리키지 않습니다. 이때 `m.PrintStatus()`를 부르면 프로그램이 **`NullReferenceException`** 예외로 멈춥니다. "객체 참조가 객체의 인스턴스로 설정되지 않았다", 곧 가리키는 객체가 없는데 멤버를 쓰려 했다는 뜻입니다.
- 24번째 줄에서 멈췄으므로 `끝`은 출력되지 않았습니다.
- 빌드 경고 두 개는 Chapter 03의 CS8600과 같은 종류입니다. CS8600은 `null`을 넣는 줄에, CS8602는 `null`일 수 있는 변수로 멤버를 쓰는 줄에 나옵니다. 둘 다 "여기서 `null`이 문제가 될 수 있다"는 알림이며, 이 프로그램에서는 실제로 문제가 되었습니다.

```text
m = null; 이전                       m = null; 이후

 m ──┐                                m  ✕  (가리키는 객체 없음)
     ▼
 ┌──────────────┐                     m.PrintStatus()
 │ Name "슬라임"│                       → 찾아갈 객체가 없음
 │ Hp   20      │                       → NullReferenceException
 └──────────────┘
```

`null`일 수 있는 변수는 멤버를 쓰기 전에 `!= null`로 검사합니다. 아래는 공격할 대상이 아직 정해지지 않은 상태를 `null`로 나타낸 예입니다.

```csharp
using System;

class Monster
{
    public string Name = "";
    public int Hp;

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP: {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster target = null;

        if (target != null)
        {
            target.PrintStatus();
        }
        else
        {
            Console.WriteLine("공격할 대상이 없습니다.");
        }

        target = new Monster();
        target.Name = "고블린";
        target.Hp = 30;

        if (target != null)
        {
            target.PrintStatus();
        }
        else
        {
            Console.WriteLine("공격할 대상이 없습니다.");
        }
    }
}
```

**실행 결과**

```text
공격할 대상이 없습니다.
고블린 HP: 30
```

- 첫 번째 검사에서는 `target`이 `null`이라 `else` 쪽이 실행되었습니다. 예외 없이 안내 문구만 출력합니다.
- 고블린 객체를 만들어 넣은 뒤의 검사에서는 `target.PrintStatus()`가 실행되었습니다.
- 첫 줄 `Monster target = null;`에는 여전히 CS8600 초록 물결선이 나옵니다. 정말로 `null`을 넣는 줄이므로 그대로 둡니다. `null`을 안전하게 다루는 연산자는 Chapter 28에서 다룹니다.

Chapter 07에서 `string` 배열의 칸이 비어 있던 것도 `null`입니다. `string` 배열을 만들면 칸마다 `null`이 들어 있습니다.

### 09-7 생성자

09-3의 `empty`처럼 필드를 채우지 않은 객체는 이름이 비어 있고 체력이 0입니다. 필드에 값을 넣는 줄을 하나라도 빠뜨리면 반쯤 만들어진 몬스터가 게임에 나옵니다. 객체를 만드는 순간 필요한 값을 꼭 받도록 강제하는 방법이 **생성자**입니다.

생성자는 `new`로 객체를 만들 때 자동으로 불리는 특별한 메서드입니다.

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
        Console.WriteLine($"{Name} 생성");
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP: {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 20);
        Monster goblin = new Monster("고블린", 30);

        slime.PrintStatus();
        goblin.PrintStatus();
    }
}
```

**실행 결과**

```text
슬라임 생성
고블린 생성
슬라임 HP: 20
고블린 HP: 30
```

- `Main`에서 생성자를 직접 부르는 줄이 없는데 `슬라임 생성`이 출력되었습니다. `new Monster("슬라임", 20)`이 객체를 만들면서 생성자를 불렀기 때문입니다.
- `new Monster(...)` 괄호 안의 값이 생성자의 매개변수 `name`, `hp`로 들어가고, 생성자가 그 값을 필드에 넣습니다. 객체가 만들어지는 줄 한 줄로 이름과 체력이 모두 정해집니다.
- `Name` 필드의 `= ""`를 뺐습니다. 생성자가 반드시 값을 넣으므로 처음 값이 필요 없습니다.

생성자를 만드는 규칙은 다음과 같습니다.

| 규칙 | 예 |
|---|---|
| 이름은 클래스 이름과 똑같습니다. | `Monster` 클래스의 생성자는 `Monster(...)` |
| 반환형을 적지 않습니다. `void`도 적지 않습니다. | `public Monster(string name, int hp)` |
| 매개변수는 메서드와 같은 방법으로 받습니다. | `new Monster("슬라임", 20)` |
| `new` 한 번에 한 번 자동으로 불립니다. | 직접 `slime.Monster(...)`로 부를 수 없습니다. |

생성자를 만든 뒤에는 09-2처럼 괄호를 비워 두고 객체를 만들 수 없습니다.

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
        Monster slime = new Monster();
        Console.WriteLine(slime.Hp);
    }
}
```

**빌드 오류**

```text
Program.cs(19,29): error CS7036: 'Monster.Monster(string, int)'의 필수 매개 변수 'name'에 해당하는 인수가 없습니다.
```

- 생성자 `Monster(string name, int hp)`는 `name`과 `hp`를 꼭 받아야 하는데 `new Monster()`는 아무것도 넘기지 않았다는 오류입니다.
- 09-2에서 `new Monster()`가 동작한 이유는, 클래스에 생성자를 하나도 적지 않으면 컴파일러가 매개변수 없는 빈 생성자를 대신 만들어 주기 때문입니다. 이 생성자를 **기본 생성자**라고 합니다. 생성자를 하나라도 직접 만들면 기본 생성자는 만들어지지 않습니다.
- 이 오류가 바로 생성자를 쓰는 이유입니다. 이름과 체력 없이 몬스터를 만드는 실수를 컴파일러가 막아 줍니다.

생성자 앞에 습관처럼 `void`를 적으면 생성자가 아니라 클래스와 이름이 같은 메서드가 되어 다음 오류가 나옵니다.

```text
Program.cs(8,17): error CS0542: 'Monster': 멤버 이름은 바깥쪽 형식과 같을 수 없습니다.
```

생성자가 사라졌으므로 `Main`의 `new Monster("슬라임", 20)` 줄에도 인자 두 개를 받는 생성자가 없다는 CS1729 오류가 함께 나옵니다. 두 오류 모두 `void`를 지우면 사라집니다.

### 09-8 `this`와 생성자 오버로딩

`this`는 메서드나 생성자 안에서 **지금 다루고 있는 객체 자신**을 가리키는 예약어입니다. `slime.TakeDamage(5)`로 불렸다면 그 안의 `this`는 `slime`이 가리키는 객체이고, `goblin.TakeDamage(7)`로 불렸다면 `goblin`이 가리키는 객체입니다. 지금까지 쓴 `Hp`는 사실 `this.Hp`를 줄여 쓴 것입니다.

`this`가 꼭 필요한 때는 매개변수와 필드의 이름이 똑같을 때입니다. 지금까지는 필드가 `Hp`, 매개변수가 `hp`라서 대소문자로 구분되었습니다. 그런데 C#은 클래스 안에서만 쓰는 필드를 `hp`처럼 소문자로 시작하는 이름으로 짓습니다. 그런 필드는 09-9에서 다루고, 여기서는 필드 이름을 소문자로 지었을 때 생기는 일을 먼저 봅니다.

```csharp
using System;

class Monster
{
    public string name = "";
    public int hp;

    public Monster(string name, int hp)
    {
        name = name;
        hp = hp;
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 20);
        Console.WriteLine($"[{slime.name}] HP: {slime.hp}");
    }
}
```

**빌드 경고**

```text
Program.cs(10,9): warning CS1717: 같은 변수에 할당했습니다. 다른 요소를 할당하시겠습니까?
Program.cs(11,9): warning CS1717: 같은 변수에 할당했습니다. 다른 요소를 할당하시겠습니까?
Program.cs(6,16): warning CS0649: 'Monster.hp' 필드에는 할당되지 않으므로 항상 0 기본값을 사용합니다.
```

**실행 결과**

```text
[] HP: 0
```

- 생성자에 `"슬라임"`과 20을 넘겼는데 이름은 비어 있고 체력은 0입니다.
- 생성자 안에서 `name`이라고 쓰면 필드가 아니라 매개변수 `name`을 뜻합니다. 이름이 같으면 가까이 있는 매개변수가 이깁니다. 그래서 `name = name;`은 매개변수에 자기 자신을 넣는 문이 되고, 필드에는 아무것도 들어가지 않습니다.
- 컴파일러도 CS1717로 "같은 변수에 할당했다"고 알려 줍니다. CS0649는 필드 `hp`에 값을 넣는 곳이 한 군데도 없다는 경고입니다.

`this.`를 붙이면 "이 객체의 필드"라는 뜻이 되어 매개변수와 구분됩니다. 고친 코드에 생성자를 하나 더 만들어 봅니다. 메서드처럼 생성자도 매개변수가 다르면 여러 개 만들 수 있습니다. 이것을 **생성자 오버로딩**이라고 합니다.

```csharp
using System;

class Monster
{
    public string name;
    public int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public Monster(string name)
    {
        this.name = name;
        this.hp = 10;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{this.name} HP: {this.hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 20);
        Monster bat = new Monster("박쥐");

        slime.PrintStatus();
        bat.PrintStatus();
    }
}
```

**실행 결과**

```text
슬라임 HP: 20
박쥐 HP: 10
```

- `this.name = name;`의 왼쪽은 필드, 오른쪽은 매개변수입니다. 이제 이름과 체력이 제대로 들어갑니다.
- `new Monster("슬라임", 20)`은 인자가 두 개라서 첫 번째 생성자를, `new Monster("박쥐")`는 인자가 하나라서 두 번째 생성자를 부릅니다. 메서드 오버로딩과 같은 규칙으로 고릅니다.
- 두 번째 생성자는 체력을 받지 않고 기본 체력 10을 넣습니다. 체력을 따로 정하지 않는 약한 몬스터를 간단히 만들 수 있습니다.
- `PrintStatus`의 `this.name`처럼 이름이 겹치지 않는 곳에도 `this.`를 붙일 수 있습니다. 붙이지 않아도 뜻은 같습니다.

```text
new Monster("슬라임", 20)

 생성자의 매개변수                                  만들어지는 객체 (this)
 name  "슬라임"   ── this.name = name; ──▶       name  "슬라임"
 hp    20         ── this.hp = hp;     ──▶       hp    20
```

### 09-9 접근 제한자 `public`과 `private`

지금까지는 필드에 `public`을 붙였기 때문에 `Main`에서 필드를 마음대로 바꿀 수 있었습니다. 마음대로 바꿀 수 있다는 것은 말이 안 되는 값도 넣을 수 있다는 뜻입니다.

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

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP: {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 20);
        slime.Hp = -500;
        slime.PrintStatus();
    }
}
```

**실행 결과**

```text
슬라임 HP: -500
```

생성자로 체력 20을 넣었지만 `Main`이 한 줄로 -500을 넣어 버렸습니다. 컴파일러는 아무 경고도 하지 않습니다. 프로그램이 커지면 수백 곳의 코드가 `Hp`를 건드릴 수 있고, 그중 한 곳만 실수해도 체력이 음수인 몬스터가 생깁니다.

멤버를 어디서 쓸 수 있는지 정하는 예약어를 **접근 제한자**라고 합니다. `public`은 어디서나 쓸 수 있게 열고, **`private`**은 같은 클래스 안에서만 쓸 수 있게 닫습니다. 필드를 `private`으로 바꾸고 `Main`에서 건드려 봅니다.

```csharp
using System;

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{name} HP: {hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 20);
        slime.hp = -500;
        slime.PrintStatus();
    }
}
```

**빌드 오류**

```text
Program.cs(25,15): error CS0122: 'Monster.hp'은(는) 보호 수준 때문에 액세스할 수 없습니다.
```

- `hp`는 `private`이라서 `Monster` 클래스 밖인 `Main`에서는 쓸 수 없다는 오류입니다. "보호 수준"은 접근 제한자를 말합니다.
- 같은 클래스 안의 생성자와 `PrintStatus`는 `hp`를 자유롭게 씁니다. `private`은 클래스 밖에서만 막습니다.
- `Main`에서 25번째 줄을 지우면 빌드되고 `슬라임 HP: 20`이 출력됩니다.

`private` 필드는 `name`, `hp`처럼 소문자로 시작하는 이름을 씁니다. 그래서 생성자의 매개변수와 이름이 같아지고, 09-8에서 본 `this.`가 필요합니다.

접근 제한자를 아무것도 적지 않으면 `private`으로 정해집니다. `int hp;`라고만 적어도 `private int hp;`와 같은 오류가 납니다. 그래도 읽는 사람이 바로 알 수 있도록 `private`을 직접 적습니다.

| 접근 제한자 | 클래스 안 | 클래스 밖 | 주로 붙이는 곳 |
|---|---|---|---|
| `public` | 쓸 수 있음 | 쓸 수 있음 | 밖에서 불러야 하는 생성자와 메서드 |
| `private` | 쓸 수 있음 | 쓸 수 없음 | 필드, 클래스 안에서만 쓰는 메서드 |
| 적지 않음 | 쓸 수 있음 | 쓸 수 없음 | `private`과 같음 |

생성자와 메서드도 `public`을 빼면 `private`이 됩니다. 생성자가 `private`이면 `Main`에서 `new Monster("슬라임", 20)`을 쓸 때 같은 CS0122 오류가 나므로, 밖에서 객체를 만들 생성자에는 반드시 `public`을 붙입니다.

### 09-10 캡슐화

필드를 `private`으로 닫으면 밖에서 체력을 읽을 방법도 사라집니다. 그래서 필요한 일만 `public` 메서드로 열어 줍니다.

- 체력을 읽는 메서드 `GetHp()`: 필드 값을 돌려주기만 합니다. 이렇게 값을 읽어 주는 메서드를 **게터**라고 합니다.
- 체력을 정하는 메서드 `SetHp(int hp)`: 값을 검사한 뒤에 필드에 넣습니다. 이렇게 값을 정해 주는 메서드를 **세터**라고 합니다.
- 피해와 회복 메서드 `TakeDamage`, `Heal`: 체력이 0보다 작아지거나 최대 체력보다 커지지 않게 막습니다.

데이터와 그 데이터를 다루는 메서드를 한 클래스에 묶고, 데이터는 `private`으로 숨겨 정해진 메서드로만 바꾸게 하는 방식을 **캡슐화**라고 합니다.

```csharp
using System;

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public string GetName()
    {
        return name;
    }

    public int GetHp()
    {
        return hp;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
        if (hp < 0)
        {
            hp = 0;
        }
    }
}

class Player
{
    private string name;
    private int hp;
    private int maxHp;

    public Player(string name, int maxHp)
    {
        this.name = name;
        this.maxHp = maxHp;
        this.hp = maxHp;
    }

    public void SetHp(int hp)
    {
        if (hp < 0)
        {
            hp = 0;
        }
        if (hp > maxHp)
        {
            hp = maxHp;
        }
        this.hp = hp;
    }

    public void Heal(int amount)
    {
        SetHp(hp + amount);
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{name} HP: {hp}/{maxHp}");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 20);
        slime.TakeDamage(15);
        Console.WriteLine($"{slime.GetName()} HP: {slime.GetHp()}");
        slime.TakeDamage(15);
        Console.WriteLine($"{slime.GetName()} HP: {slime.GetHp()}");

        Player hero = new Player("용사", 100);
        hero.SetHp(30);
        hero.PrintStatus();
        hero.Heal(50);
        hero.PrintStatus();
        hero.Heal(50);
        hero.PrintStatus();
        hero.SetHp(-500);
        hero.PrintStatus();
    }
}
```

**실행 결과**

```text
슬라임 HP: 5
슬라임 HP: 0
용사 HP: 30/100
용사 HP: 80/100
용사 HP: 100/100
용사 HP: 0/100
```

- 슬라임은 두 번째 피해에서 체력이 -10이 될 상황이었지만 0에서 멈췄습니다. `TakeDamage` 안의 검사가 막았습니다.
- 용사는 80에서 50을 회복해도 최대 체력 100을 넘지 않습니다.
- `hero.SetHp(-500)`처럼 `Main`이 말이 안 되는 값을 넣으려 해도 세터가 0으로 바꿉니다. 09-9에서 `slime.Hp = -500;`이 그대로 들어가던 것과 비교해 보면 차이가 분명합니다.
- `Heal`은 직접 `hp`를 고치지 않고 `SetHp`를 부릅니다. 체력의 범위를 검사하는 코드가 `SetHp` 한 곳에만 있습니다.

캡슐화를 하는 이유는 **규칙을 한곳에서 지키기 위해서**입니다. "체력은 0과 최대 체력 사이"라는 규칙이 `Player` 클래스 안에만 있으므로, 이 클래스를 쓰는 코드가 아무리 많아도 체력은 이 범위를 벗어나지 못합니다. 규칙을 바꿀 때도 `SetHp` 한 곳만 고치면 됩니다.

```text
          Main                      Player 객체
                               ┌──────────────────────────┐
  hero.hp = -500;   ──✕──▶     │ private hp, maxHp        │
                               │                          │
  hero.SetHp(-500)  ──────▶    │ public SetHp: 0~max 검사  │
  hero.Heal(50)     ──────▶    │ public Heal → SetHp       │
                               └──────────────────────────┘
       밖에서는 public 메서드로만 들어갈 수 있음
```

게터와 세터 메서드를 짧게 쓰는 문법인 프로퍼티는 Chapter 10에서 다룹니다.

### 09-11 객체를 메서드에 넘기기

객체도 `int`나 배열처럼 메서드의 인자로 넘길 수 있습니다. 매개변수의 타입에 클래스 이름을 적습니다. 메서드가 객체를 만들어 돌려줄 수도 있습니다.

```csharp
using System;

class Player
{
    private string name;
    private int atk;

    public Player(string name, int atk)
    {
        this.name = name;
        this.atk = atk;
    }

    public string GetName()
    {
        return name;
    }

    public int GetAtk()
    {
        return atk;
    }
}

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public string GetName()
    {
        return name;
    }

    public int GetHp()
    {
        return hp;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
        if (hp < 0)
        {
            hp = 0;
        }
    }
}

class Program
{
    static void Attack(Player attacker, Monster target)
    {
        target.TakeDamage(attacker.GetAtk());
        Console.WriteLine($"{attacker.GetName()}의 공격! {target.GetName()} HP: {target.GetHp()}");
    }

    static Monster CreateSlime()
    {
        Monster slime = new Monster("슬라임", 20);
        return slime;
    }

    static void Main()
    {
        Player hero = new Player("용사", 8);
        Monster slime = CreateSlime();

        Attack(hero, slime);
        Attack(hero, slime);
        Attack(hero, slime);

        Console.WriteLine($"Main에서 본 {slime.GetName()} HP: {slime.GetHp()}");
    }
}
```

**실행 결과**

```text
용사의 공격! 슬라임 HP: 12
용사의 공격! 슬라임 HP: 4
용사의 공격! 슬라임 HP: 0
Main에서 본 슬라임 HP: 0
```

- `Attack(hero, slime)`을 부르면 매개변수 `attacker`에는 `hero`의 참조가, `target`에는 `slime`의 참조가 복사됩니다. `target`과 `slime`은 같은 객체를 가리킵니다.
- 그래서 `Attack` 안에서 `target.TakeDamage(...)`로 줄인 체력이 `Main`의 `slime`에도 그대로 보입니다. 마지막 줄의 0이 그 결과입니다.
- `CreateSlime`은 반환형이 `Monster`인 메서드입니다. 메서드 안에서 만든 객체의 참조를 돌려주고, `Main`은 그 참조를 `slime`에 받아 계속 씁니다. 메서드가 끝나도 객체는 사라지지 않습니다.

`int` 매개변수는 값이 복사되어 메서드 안에서 바꿔도 호출한 쪽 변수가 그대로였습니다. 객체 매개변수도 복사되는 것은 같지만, 복사되는 값이 화살표라서 같은 객체에 닿습니다.

```text
Main                           Attack
 hero  ──────┐          ┌────── attacker
             ▼          ▼
        ┌─────────────────┐
        │ 용사, atk 8     │
        └─────────────────┘
 slime ──────┐          ┌────── target
             ▼          ▼
        ┌─────────────────┐
        │ 슬라임, hp 20→12│
        └─────────────────┘
```

### 09-12 객체 배열

몬스터 여러 마리는 `Monster[]` 배열에 담습니다. `int[]`가 정수를 담는 배열이듯 `Monster[]`는 몬스터 객체를 담는 배열입니다. 정확히는 객체를 가리키는 참조를 담습니다.

먼저 `new Monster[3]`으로 칸 세 개짜리 배열을 만들고 첫 칸만 채운 뒤 모두 출력해 봅니다.

```csharp
using System;

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{name} HP: {hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters = new Monster[3];
        monsters[0] = new Monster("슬라임", 20);

        for (int i = 0; i < monsters.Length; i++)
        {
            monsters[i].PrintStatus();
        }
    }
}
```

**실행 결과**

```text
슬라임 HP: 20
Unhandled exception. System.NullReferenceException: Object reference not set to an instance of an object.
   at Program.Main() in ...\Program.cs:line 29
```

- 첫 칸은 출력되었지만 두 번째 칸에서 `NullReferenceException`이 났습니다.
- `new Monster[3]`은 몬스터 세 마리를 만들지 않습니다. 몬스터를 가리킬 칸 세 개를 만들 뿐이고, 칸마다 기본값 `null`이 들어 있습니다. `monsters[1]`은 `null`이므로 `PrintStatus`를 부를 수 없습니다.

```text
Monster[] monsters = new Monster[3];      monsters[0] = new Monster("슬라임", 20);

  [0]    [1]    [2]                        [0]    [1]    [2]
┌──────┬──────┬──────┐                   ┌──────┬──────┬──────┐
│ null │ null │ null │                   │  ●   │ null │ null │
└──────┴──────┴──────┘                   └──┼───┴──────┴──────┘
                                            ▼
                                       ┌───────────────┐
                                       │ 슬라임, hp 20 │
                                       └───────────────┘
```

배열을 쓰기 전에 모든 칸에 객체를 넣어야 합니다. 처음부터 객체를 넣으며 배열을 만들려면 중괄호 안에 `new`를 나열합니다.

```csharp
using System;

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public int GetHp()
    {
        return hp;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
        if (hp < 0)
        {
            hp = 0;
        }
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{name} HP: {hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters = { new Monster("슬라임", 20), new Monster("고블린", 30), new Monster("오크", 50) };

        Console.WriteLine("화염 마법! 모든 몬스터에게 25 피해");
        foreach (Monster m in monsters)
        {
            m.TakeDamage(25);
        }

        int alive = 0;
        foreach (Monster m in monsters)
        {
            m.PrintStatus();
            if (m.GetHp() > 0)
            {
                alive++;
            }
        }
        Console.WriteLine($"살아남은 몬스터: {alive}마리");
    }
}
```

**실행 결과**

```text
화염 마법! 모든 몬스터에게 25 피해
슬라임 HP: 0
고블린 HP: 5
오크 HP: 25
살아남은 몬스터: 2마리
```

- `{ new Monster("슬라임", 20), ... }`는 객체 세 개를 만들어 그 참조를 차례로 배열 칸에 넣습니다. `null`인 칸이 없습니다.
- `foreach (Monster m in monsters)`의 `m`은 칸에 든 참조를 차례로 받습니다. `m.TakeDamage(25)`는 배열 안의 객체를 직접 바꿉니다. 두 번째 `foreach`에서 바뀐 체력이 보이는 것이 그 증거입니다.
- 몬스터마다 이름, 체력, 메서드가 한 객체에 묶여 있으므로 09-1의 평행 배열처럼 짝이 어긋날 일이 없습니다.

`new Monster[3]`으로 만든 배열은 `for`문으로 칸을 하나씩 채운 뒤에 씁니다. 연습문제 8에서 이 방법을 씁니다.

### 09-13 객체가 객체를 가진다

필드의 타입으로 다른 클래스를 쓸 수 있습니다. 용사가 무기를 들고 있다면 `Player` 안에 `Weapon` 타입의 필드를 둡니다.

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
    private string name;
    private int baseAtk;
    public Weapon Weapon;

    public Player(string name, int baseAtk)
    {
        this.name = name;
        this.baseAtk = baseAtk;
        Weapon = new Weapon("맨손", 0);
    }

    public void Equip(Weapon weapon)
    {
        Weapon = weapon;
        Console.WriteLine($"{name}이(가) {weapon.Name}을(를) 장착했습니다.");
    }

    public int GetAtk()
    {
        return baseAtk + Weapon.Atk;
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사", 5);
        Console.WriteLine($"무기: {hero.Weapon.Name}, 공격력: {hero.GetAtk()}");

        Weapon sword = new Weapon("검", 7);
        hero.Equip(sword);
        Console.WriteLine($"무기: {hero.Weapon.Name}, 무기 공격력: {hero.Weapon.Atk}, 공격력: {hero.GetAtk()}");

        sword.Atk += 3;
        Console.WriteLine($"검 강화 후 공격력: {hero.GetAtk()}");
    }
}
```

**실행 결과**

```text
무기: 맨손, 공격력: 5
용사이(가) 검을(를) 장착했습니다.
무기: 검, 무기 공격력: 7, 공격력: 12
검 강화 후 공격력: 15
```

- `hero.Weapon.Atk`는 왼쪽부터 읽습니다. `hero`의 `Weapon` 필드가 가리키는 무기 객체의 `Atk`입니다.
- 생성자에서 `Weapon`에 맨손 무기를 넣어 두었습니다. 넣지 않으면 `Weapon` 필드가 `null`이 되어 `GetAtk`에서 `NullReferenceException`이 납니다. 클래스 타입 필드도 생성자에서 처음 값을 줍니다.
- `hero.Equip(sword)`는 무기 객체의 참조를 `Weapon` 필드에 넣습니다. `sword`와 `hero.Weapon`은 같은 객체를 가리키므로, `sword.Atk += 3;`로 검을 강화하자 용사의 공격력도 15가 되었습니다.
- `public Weapon Weapon;`처럼 필드 이름과 타입 이름이 같아도 됩니다. 앞의 `Weapon`은 타입이고 뒤의 `Weapon`은 필드 이름입니다.

```text
hero                                 sword
 │                                    │
 ▼                                    ▼
┌──────────────────────┐          ┌──────────────┐
│ name     "용사"      │          │ Name "검"    │
│ baseAtk  5           │          │ Atk  7 → 10  │
│ Weapon   ●───────────┼────────▶ └──────────────┘
└──────────────────────┘
```

이렇게 객체가 다른 객체를 필드로 가지는 관계를 "가지고 있다"는 뜻으로 **has-a 관계**라고 부르기도 합니다. 게임의 용사는 무기, 방패, 인벤토리를 가지고, 인벤토리는 아이템 여러 개를 가집니다. 큰 객체를 작은 객체 여러 개로 나누어 만들면 클래스 하나하나가 단순해집니다.

### 09-14 클래스를 파일로 나누기

클래스가 늘어나면 `Program.cs` 하나가 길어집니다. 실제 프로젝트에서는 클래스마다 파일을 하나씩 만듭니다. Chapter 01에서 만든 `HelloCSharp` 프로젝트에 `Monster.cs` 파일을 추가해 봅니다.

1. **솔루션 탐색기**에서 프로젝트 `HelloCSharp`를 마우스 오른쪽 버튼으로 누릅니다. 솔루션이 아니라 그 아래의 프로젝트를 누릅니다.
2. 메뉴에서 **추가 → 클래스**를 누릅니다.
3. **새 항목 추가** 창이 열리고 **클래스**가 선택되어 있습니다. 아래 **이름** 칸에 `Monster.cs`를 입력하고 **추가**를 누릅니다.
4. 솔루션 탐색기의 프로젝트 아래에 `Program.cs`와 `Monster.cs` 두 파일이 보이고, 편집기에 `Monster.cs`가 열립니다.

새로 만든 `Monster.cs`에는 다음과 같은 템플릿이 들어 있습니다.

```csharp
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace HelloCSharp
{
    internal class Monster
    {
    }
}
```

`class Monster` 둘레에 처음 보는 낱말이 두 개 있습니다.

- **`namespace HelloCSharp { ... }`**: 중괄호 안의 클래스들을 `HelloCSharp`라는 이름 주머니에 넣습니다. 이 주머니를 **네임스페이스**라고 합니다. 이름은 프로젝트 이름을 그대로 씁니다.
- **`internal`**: 클래스에 붙는 접근 제한자로, 같은 프로젝트 안에서만 이 클래스를 쓸 수 있다는 뜻입니다. 클래스 앞에 아무것도 적지 않아도 `internal`입니다.

네임스페이스가 필요한 이유는 이름이 겹치기 때문입니다. .NET에는 클래스가 수만 개 있고, 내가 만든 클래스 이름이 그중 하나와 같을 수 있습니다. 클래스를 주머니에 나누어 담으면 `HelloCSharp`의 `Monster`와 다른 주머니의 `Monster`를 구분할 수 있습니다. 주머니 안의 클래스 전체 이름은 `HelloCSharp.Monster`처럼 주머니 이름과 점을 앞에 붙여 씁니다.

템플릿 안에 09-10의 `Monster`를 채우고, `Program.cs`에서 씁니다.

**Monster.cs**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace HelloCSharp
{
    internal class Monster
    {
        private string name;
        private int hp;

        public Monster(string name, int hp)
        {
            this.name = name;
            this.hp = hp;
        }

        public void PrintStatus()
        {
            Console.WriteLine($"{name} HP: {hp}");
        }
    }
}
```

**Program.cs**

```csharp
using System;
using HelloCSharp;

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 20);
        slime.PrintStatus();
    }
}
```

**실행 결과**

```text
슬라임 HP: 20
```

- `Program.cs`에 `Monster`를 정의하지 않았는데도 쓸 수 있습니다. 한 프로젝트 안의 `.cs` 파일은 모두 함께 빌드되기 때문입니다.
- `using HelloCSharp;`는 "`HelloCSharp` 주머니 안의 클래스를 주머니 이름 없이 짧게 쓰겠다"는 뜻입니다. 그래서 `HelloCSharp.Monster` 대신 `Monster`라고 쓸 수 있습니다.
- 이 과정의 `Program.cs`는 Chapter 01에서 `namespace`를 지운 뼈대라서 `HelloCSharp` 주머니 밖에 있습니다. 그래서 `using HelloCSharp;`가 필요합니다.
- Chapter 01의 템플릿에서 함께 지운 `string[] args`는 `Main`이 받는 문자열 배열 매개변수입니다. 프로그램을 실행할 때 명령줄에 적어 넘긴 값이 이 배열에 들어옵니다. 이 과정의 프로그램은 그 값을 쓰지 않으므로 `Main()`의 괄호를 비워 둡니다.

`using HelloCSharp;` 줄을 지우면 `Monster`를 찾지 못합니다.

**빌드 오류**

```text
Program.cs(7,9): error CS0246: 'Monster' 형식 또는 네임스페이스 이름을 찾을 수 없습니다. using 지시문 또는 어셈블리 참조가 있는지 확인하세요.
Program.cs(7,29): error CS0246: 'Monster' 형식 또는 네임스페이스 이름을 찾을 수 없습니다. using 지시문 또는 어셈블리 참조가 있는지 확인하세요.
```

이 오류는 `using HelloCSharp;`를 다시 적거나, `HelloCSharp.Monster slime = new HelloCSharp.Monster("슬라임", 20);`처럼 전체 이름을 적으면 사라집니다.

Chapter 01부터 맨 위에 적어 온 `using System;`도 같은 뜻입니다. `Console`은 `System` 주머니에 든 클래스이고, 전체 이름은 `System.Console`입니다. `using System;`은 `System.Console`을 `Console`로 짧게 쓰겠다는 선언입니다.

```csharp
class Program
{
    static void Main()
    {
        System.Console.WriteLine("전체 이름으로 출력");
        System.Console.WriteLine($"int의 가장 큰 값: {System.Int32.MaxValue}");
    }
}
```

**실행 결과**

```text
전체 이름으로 출력
int의 가장 큰 값: 2147483647
```

- `using System;` 없이 `System.Console`, `System.Int32`처럼 전체 이름을 적어서 출력했습니다.
- `Int32`는 Chapter 03의 예외 메시지에 나왔던 `int`의 다른 이름이며, 역시 `System` 주머니에 들어 있습니다.

새 프로젝트는 `System`처럼 자주 쓰는 네임스페이스를 보이지 않게 미리 `using` 해 둡니다. 이것을 **암시적 using**이라고 합니다. 그래서 `using System;` 줄을 지워도 `Console`이 그대로 동작합니다. 이 과정은 프로그램이 어떤 네임스페이스를 쓰는지 눈으로 확인할 수 있도록 필요한 `using`을 항상 직접 적습니다. 템플릿에 들어 있던 `System.Collections.Generic`, `System.Linq` 같은 나머지 `using` 줄은 아직 쓰지 않으므로 지워도 됩니다.

이 과정의 예제는 읽기 쉽도록 클래스를 `Program.cs` 한 파일에 모아 적고 `namespace`도 적지 않습니다. 파일을 나누어도 클래스의 동작은 똑같습니다.

## 연습문제

입력이 있는 문제의 정답 코드는 안내 문구를 출력하지 않고 값만 읽습니다. `Console.ReadLine()` 줄의 초록 물결선 경고는 그대로 둡니다.

### 쉬움

#### 1. 아이템 클래스

이름 `Name`과 가격 `Price` 필드, 그리고 `이름: 가격골드`를 출력하는 `PrintInfo` 메서드를 가진 `Item` 클래스를 만드세요. `Main`에서 포션(50골드)과 검(300골드) 객체를 만들어 출력하세요.

**입력 예**

없음

**출력 예**

```text
포션: 50골드
검: 300골드
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public string Name = "";
    public int Price;

    public void PrintInfo()
    {
        Console.WriteLine($"{Name}: {Price}골드");
    }
}

class Program
{
    static void Main()
    {
        Item potion = new Item();
        potion.Name = "포션";
        potion.Price = 50;

        Item sword = new Item();
        sword.Name = "검";
        sword.Price = 300;

        potion.PrintInfo();
        sword.PrintInfo();
    }
}
```

- `new Item()`을 두 번 불러 객체 두 개를 만들고, 객체마다 필드를 채웁니다.
- `PrintInfo` 안의 `Name`, `Price`는 메서드를 부른 객체의 필드입니다.

</details>

#### 2. 생성자로 만든 고블린

`private` 필드 `name`, `hp`와 `this`를 쓰는 생성자, `TakeDamage(int damage)`, `PrintStatus()`를 가진 `Monster` 클래스를 만드세요. 고블린(체력 30)을 만들어 상태를 출력하고, 피해량을 입력받아 피해를 준 뒤 다시 출력하세요.

**입력 예**

```text
12
```

**출력 예**

```text
고블린 HP: 30
고블린 HP: 18
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{name} HP: {hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster goblin = new Monster("고블린", 30);
        goblin.PrintStatus();

        int damage = int.Parse(Console.ReadLine());
        goblin.TakeDamage(damage);
        goblin.PrintStatus();
    }
}
```

- 생성자의 매개변수 이름이 필드와 같으므로 `this.name = name;`으로 필드에 넣습니다.
- `int.Parse(Console.ReadLine())` 줄에는 CS8604 초록 물결선이 나오며 그대로 둡니다.

</details>

#### 3. 최대 체력을 넘지 않는 회복

최대 체력을 받는 생성자(처음 체력은 최대 체력), `TakeDamage`, `Heal`, `GetHp`를 가진 `Player` 클래스를 만드세요. 체력은 0보다 작아지지 않고 최대 체력보다 커지지 않아야 합니다. 최대 체력 100인 용사에게 입력받은 피해를 준 뒤, 입력받은 양만큼 회복하고 각각의 체력을 출력하세요.

**입력 예**

```text
40
100
```

**출력 예**

```text
피해 후 HP: 60
회복 후 HP: 100
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    private int hp;
    private int maxHp;

    public Player(int maxHp)
    {
        this.maxHp = maxHp;
        this.hp = maxHp;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
        if (hp < 0)
        {
            hp = 0;
        }
    }

    public void Heal(int amount)
    {
        hp += amount;
        if (hp > maxHp)
        {
            hp = maxHp;
        }
    }

    public int GetHp()
    {
        return hp;
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player(100);

        int damage = int.Parse(Console.ReadLine());
        hero.TakeDamage(damage);
        Console.WriteLine($"피해 후 HP: {hero.GetHp()}");

        int amount = int.Parse(Console.ReadLine());
        hero.Heal(amount);
        Console.WriteLine($"회복 후 HP: {hero.GetHp()}");
    }
}
```

- 60에서 100을 회복하면 160이 되지만 `Heal` 안의 검사가 최대 체력 100으로 낮춥니다.
- 필드가 `private`이므로 `Main`은 `GetHp()`로만 체력을 읽습니다.

</details>

#### 4. 참조 예측하기

다음 프로그램이 출력하는 세 줄을 실행하기 전에 예측해 적고, 그렇게 되는 이유를 설명하세요.

```csharp
using System;

class Monster
{
    public string Name = "";
    public int Hp;
}

class Program
{
    static void Main()
    {
        Monster a = new Monster();
        a.Name = "오크";
        a.Hp = 50;

        Monster b = a;
        Monster c = new Monster();
        c.Name = "오크";
        c.Hp = 50;

        b.Hp -= 20;
        c.Hp -= 5;

        Console.WriteLine($"a.Hp: {a.Hp}, b.Hp: {b.Hp}, c.Hp: {c.Hp}");
        Console.WriteLine($"a == b: {a == b}");
        Console.WriteLine($"a == c: {a == c}");
    }
}
```

**입력 예**

없음

**출력 예**

예측한 세 줄과 이유

<details><summary>정답</summary>

```text
a.Hp: 30, b.Hp: 30, c.Hp: 45
a == b: True
a == c: False
```

- `Monster b = a;`는 객체를 복사하지 않고 참조만 복사합니다. `a`와 `b`는 같은 오크를 가리키므로 `b.Hp -= 20`이 `a.Hp`에도 보여 둘 다 30입니다.
- `c`는 `new`로 따로 만든 객체입니다. `c.Hp -= 5`는 `c`의 오크만 바꿔 45가 됩니다.
- `==`는 같은 객체를 가리키는지 묻습니다. `a`와 `b`는 같은 객체라서 `True`, `a`와 `c`는 처음 값이 같았어도 다른 객체라서 `False`입니다.

</details>

#### 5. 가장 체력이 높은 몬스터

`Monster` 클래스에 `GetName`, `GetHp` 게터를 만들고, 슬라임(20), 고블린(30), 오크(50), 박쥐(15)를 담은 배열에서 체력이 가장 높은 몬스터를 찾아 출력하세요.

**입력 예**

없음

**출력 예**

```text
가장 체력이 높은 몬스터: 오크 HP: 50
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public string GetName()
    {
        return name;
    }

    public int GetHp()
    {
        return hp;
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters = { new Monster("슬라임", 20), new Monster("고블린", 30), new Monster("오크", 50), new Monster("박쥐", 15) };

        Monster strongest = monsters[0];
        foreach (Monster m in monsters)
        {
            if (m.GetHp() > strongest.GetHp())
            {
                strongest = m;
            }
        }

        Console.WriteLine($"가장 체력이 높은 몬스터: {strongest.GetName()} HP: {strongest.GetHp()}");
    }
}
```

- 최댓값 찾기와 같은 방법이지만, 숫자 대신 몬스터의 참조를 `strongest`에 기억합니다.
- 마지막에 `strongest` 하나로 이름과 체력을 함께 출력할 수 있습니다.

</details>

### 보통

#### 6. 골드 지갑

`private` 필드 `gold`를 가진 `Wallet` 클래스를 만드세요. `Spend(int amount)`는 골드가 충분하면 빼고 `true`를, 부족하면 빼지 않고 `false`를 돌려줍니다. 골드 100으로 시작해 구매 가격을 한 줄에 하나씩 입력받고, 0이 입력되면 끝냅니다. 구매에 성공하면 남은 골드를, 실패하면 필요한 골드와 가진 골드를 출력하세요.

**입력 예**

```text
30
80
50
0
```

**출력 예**

```text
30골드 사용, 남은 골드: 70
골드가 부족합니다. 필요: 80, 보유: 70
50골드 사용, 남은 골드: 20
```

<details><summary>정답</summary>

```csharp
using System;

class Wallet
{
    private int gold;

    public Wallet(int gold)
    {
        this.gold = gold;
    }

    public int GetGold()
    {
        return gold;
    }

    public bool Spend(int amount)
    {
        if (amount > gold)
        {
            return false;
        }
        gold -= amount;
        return true;
    }
}

class Program
{
    static void Main()
    {
        Wallet wallet = new Wallet(100);

        while (true)
        {
            int price = int.Parse(Console.ReadLine());
            if (price == 0)
            {
                break;
            }

            if (wallet.Spend(price))
            {
                Console.WriteLine($"{price}골드 사용, 남은 골드: {wallet.GetGold()}");
            }
            else
            {
                Console.WriteLine($"골드가 부족합니다. 필요: {price}, 보유: {wallet.GetGold()}");
            }
        }
    }
}
```

- 골드가 모자라는지 검사하는 규칙이 `Spend` 안에만 있습니다. `Main`은 결과 `true`/`false`만 보고 메시지를 고릅니다.
- `gold`가 `private`이므로 `Main`에서 골드를 음수로 만들 방법이 없습니다.

</details>

#### 7. 레벨 업

레벨 1, 경험치 0으로 시작하는 `Player` 클래스를 만드세요. `GainExp(int amount)`는 경험치를 더하고, 경험치가 `레벨 × 100` 이상인 동안 그만큼 빼고 레벨을 1 올리며 `레벨 업! Lv.N`을 출력합니다. 얻은 경험치를 한 줄에 하나씩 입력받고 0이 입력되면 끝내며, 입력마다 결과를 출력하세요.

**입력 예**

```text
150
250
0
```

**출력 예**

```text
경험치 +150
레벨 업! Lv.2
현재 Lv.2 경험치 50/200
경험치 +250
레벨 업! Lv.3
현재 Lv.3 경험치 100/300
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    private int level;
    private int exp;

    public Player()
    {
        level = 1;
        exp = 0;
    }

    public void GainExp(int amount)
    {
        Console.WriteLine($"경험치 +{amount}");
        exp += amount;
        while (exp >= level * 100)
        {
            exp -= level * 100;
            level++;
            Console.WriteLine($"레벨 업! Lv.{level}");
        }
    }

    public void PrintStatus()
    {
        Console.WriteLine($"현재 Lv.{level} 경험치 {exp}/{level * 100}");
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player();

        while (true)
        {
            int amount = int.Parse(Console.ReadLine());
            if (amount == 0)
            {
                break;
            }
            hero.GainExp(amount);
            hero.PrintStatus();
        }
    }
}
```

- 매개변수가 없는 생성자도 직접 만들 수 있습니다. 여기서는 레벨과 경험치의 처음 값을 정합니다.
- 경험치를 한 번에 많이 얻으면 레벨이 여러 번 오를 수 있으므로 `if`가 아니라 `while`로 검사합니다.

</details>

#### 8. 같은 몬스터가 세 번 들어간 배열

`private` 필드 `name`, `hp`와 생성자, `TakeDamage`, `PrintStatus`를 가진 `Monster` 클래스가 있습니다. 다음 `Main`은 슬라임 세 마리를 만들어 첫 번째 슬라임에게만 15 피해를 주려 했습니다.

```csharp
Monster[] slimes = new Monster[3];
Monster slime = new Monster("슬라임", 20);
for (int i = 0; i < slimes.Length; i++)
{
    slimes[i] = slime;
}

slimes[0].TakeDamage(15);

foreach (Monster m in slimes)
{
    m.PrintStatus();
}
```

그런데 실행하면 세 마리 모두 체력이 줄어 있습니다.

```text
슬라임 HP: 5
슬라임 HP: 5
슬라임 HP: 5
```

원인을 설명하고, 첫 번째 슬라임만 체력이 줄도록 고치세요.

**입력 예**

없음

**출력 예**

```text
슬라임 HP: 5
슬라임 HP: 20
슬라임 HP: 20
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    private string name;
    private int hp;

    public Monster(string name, int hp)
    {
        this.name = name;
        this.hp = hp;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{name} HP: {hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster[] slimes = new Monster[3];
        for (int i = 0; i < slimes.Length; i++)
        {
            slimes[i] = new Monster("슬라임", 20);
        }

        slimes[0].TakeDamage(15);

        foreach (Monster m in slimes)
        {
            m.PrintStatus();
        }
    }
}
```

- 원래 코드는 `new`를 한 번만 불렀으므로 슬라임 객체는 하나뿐입니다. 배열의 세 칸에는 그 한 객체의 참조가 세 번 들어갔고, `slimes[0]`을 때리면 세 칸이 모두 같은 객체라서 함께 바뀌어 보입니다.
- 반복문 안에서 `new`를 부르면 반복할 때마다 새 객체가 생겨 칸마다 다른 슬라임이 들어갑니다.

</details>

### 어려움

#### 9. 1대1 전투 클래스 버전

모든 필드가 `private`인 `Player`와 `Monster` 클래스로 1대1 전투를 만드세요. 용사는 이름을 입력받고 체력 30, 공격력 8입니다. 오크는 체력 25, 공격력 6입니다. 매 턴 용사가 먼저 공격하고, 오크가 살아 있으면 오크가 반격합니다. 체력은 0보다 작아지지 않으며, 어느 한쪽의 체력이 0이 되면 전투를 끝내고 결과를 출력하세요.

**입력 예**

```text
Jinwoo
```

**출력 예**

```text
[1턴]
Jinwoo의 공격! 오크 HP: 17
오크의 공격! Jinwoo HP: 24
[2턴]
Jinwoo의 공격! 오크 HP: 9
오크의 공격! Jinwoo HP: 18
[3턴]
Jinwoo의 공격! 오크 HP: 1
오크의 공격! Jinwoo HP: 12
[4턴]
Jinwoo의 공격! 오크 HP: 0
Jinwoo 승리!
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    private string name;
    private int hp;
    private int atk;

    public Monster(string name, int hp, int atk)
    {
        this.name = name;
        this.hp = hp;
        this.atk = atk;
    }

    public string GetName()
    {
        return name;
    }

    public int GetHp()
    {
        return hp;
    }

    public bool IsDead()
    {
        return hp == 0;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
        if (hp < 0)
        {
            hp = 0;
        }
    }

    public void Attack(Player target)
    {
        target.TakeDamage(atk);
        Console.WriteLine($"{name}의 공격! {target.GetName()} HP: {target.GetHp()}");
    }
}

class Player
{
    private string name;
    private int hp;
    private int atk;

    public Player(string name, int hp, int atk)
    {
        this.name = name;
        this.hp = hp;
        this.atk = atk;
    }

    public string GetName()
    {
        return name;
    }

    public int GetHp()
    {
        return hp;
    }

    public bool IsDead()
    {
        return hp == 0;
    }

    public void TakeDamage(int damage)
    {
        hp -= damage;
        if (hp < 0)
        {
            hp = 0;
        }
    }

    public void Attack(Monster target)
    {
        target.TakeDamage(atk);
        Console.WriteLine($"{name}의 공격! {target.GetName()} HP: {target.GetHp()}");
    }
}

class Program
{
    static void Main()
    {
        string name = Console.ReadLine();
        Player hero = new Player(name, 30, 8);
        Monster orc = new Monster("오크", 25, 6);

        int turn = 1;
        while (true)
        {
            Console.WriteLine($"[{turn}턴]");

            hero.Attack(orc);
            if (orc.IsDead())
            {
                Console.WriteLine($"{hero.GetName()} 승리!");
                break;
            }

            orc.Attack(hero);
            if (hero.IsDead())
            {
                Console.WriteLine($"{orc.GetName()} 승리!");
                break;
            }

            turn++;
        }
    }
}
```

- `Player.Attack`은 `Monster` 객체를, `Monster.Attack`은 `Player` 객체를 매개변수로 받아 상대의 `TakeDamage`를 부릅니다. 상대의 체력 필드를 직접 건드리지 않습니다.
- 체력이 0에서 멈추므로 `IsDead()`는 `hp == 0`으로 검사할 수 있습니다.
- `string name = Console.ReadLine();` 줄의 CS8600과 그 이름을 생성자에 넘기는 줄의 CS8604 경고는 그대로 둡니다.

</details>

#### 10. 인벤토리 클래스

이름과 가격을 가진 `Item` 클래스와, 칸이 3개로 정해진 `Item[]` 배열을 `private` 필드로 가진 `Inventory` 클래스를 만드세요. `Inventory`에는 다음 메서드를 만듭니다.

- `Add(Item item)`: 빈 칸이 있으면 넣고 `true`, 가득 찼으면 넣지 않고 `false`를 돌려줍니다.
- `PrintAll()`: 들어 있는 아이템을 번호와 함께 출력하고 가격의 합계를 출력합니다.

`이름 가격` 모양의 줄을 `끝`이 입력될 때까지 읽어 인벤토리에 넣으세요. 넣을 때마다 결과를 출력하고, 마지막에 `PrintAll()`을 부르세요.

**입력 예**

```text
포션 50
검 300
방패 200
열쇠 10
끝
```

**출력 예**

```text
포션 추가 (1/3)
검 추가 (2/3)
방패 추가 (3/3)
가방이 가득 찼습니다: 열쇠
--- 인벤토리 ---
1. 포션 50골드
2. 검 300골드
3. 방패 200골드
합계: 550골드
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    private string name;
    private int price;

    public Item(string name, int price)
    {
        this.name = name;
        this.price = price;
    }

    public string GetName()
    {
        return name;
    }

    public int GetPrice()
    {
        return price;
    }
}

class Inventory
{
    private Item[] items = new Item[3];
    private int count = 0;

    public int GetCount()
    {
        return count;
    }

    public int GetCapacity()
    {
        return items.Length;
    }

    public bool Add(Item item)
    {
        if (count == items.Length)
        {
            return false;
        }
        items[count] = item;
        count++;
        return true;
    }

    public void PrintAll()
    {
        Console.WriteLine("--- 인벤토리 ---");
        int total = 0;
        for (int i = 0; i < count; i++)
        {
            Console.WriteLine($"{i + 1}. {items[i].GetName()} {items[i].GetPrice()}골드");
            total += items[i].GetPrice();
        }
        Console.WriteLine($"합계: {total}골드");
    }
}

class Program
{
    static void Main()
    {
        Inventory inventory = new Inventory();

        while (true)
        {
            string line = Console.ReadLine();
            if (line == "끝")
            {
                break;
            }

            string[] parts = line.Split(' ');
            Item item = new Item(parts[0], int.Parse(parts[1]));

            if (inventory.Add(item))
            {
                Console.WriteLine($"{item.GetName()} 추가 ({inventory.GetCount()}/{inventory.GetCapacity()})");
            }
            else
            {
                Console.WriteLine($"가방이 가득 찼습니다: {item.GetName()}");
            }
        }

        inventory.PrintAll();
    }
}
```

- `count`는 지금까지 넣은 아이템 수이자 다음에 넣을 칸의 인덱스입니다. `count`가 배열 길이와 같으면 가득 찬 것입니다.
- `PrintAll`은 `items.Length`가 아니라 `count`까지만 돕니다. 비어 있는 칸은 `null`이라서 `GetName()`을 부르면 `NullReferenceException`이 나기 때문입니다.
- 필드 `items`는 선언할 때 `new Item[3]`으로 처음 값을 줍니다. 필드에도 지역 변수처럼 처음 값을 줄 수 있습니다.
- `Console.ReadLine()` 줄의 CS8600과 `line.Split(' ')` 줄의 CS8602 초록 물결선은 그대로 둡니다.

</details>

---

[<< 이전 문서](./08-method.md) / [다음 문서 >>](./10-property.md)

[상위 문서로 돌아가기](./README.md)
