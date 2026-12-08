# Chapter 11 static

## 학습 목표

- 인스턴스 멤버와 정적 멤버의 차이를 설명할 수 있다.
- 정적 필드로 모든 객체가 함께 쓰는 값을 만들 수 있다.
- 정적 메서드를 만들고 클래스 이름으로 호출할 수 있다.
- 정적 메서드에서 인스턴스 멤버를 바로 쓸 수 없는 이유를 설명할 수 있다.
- 정적 클래스로 유틸 클래스를 만들 수 있다.
- 프로그램에 하나뿐인 객체를 정적 프로퍼티로 꺼내 쓸 수 있다.

## 본문

### 11-1 객체마다 가진 값과 함께 쓰는 값

클래스는 설계도이고, `new`로 만든 객체는 설계도대로 만든 물건입니다. 객체를 하나 만들 때마다 필드와 프로퍼티도 새로 하나씩 생깁니다. 슬라임의 `Hp`와 고블린의 `Hp`가 따로 있기 때문에 슬라임이 맞아도 고블린의 `Hp`는 그대로입니다.

그런데 "몬스터가 지금까지 몇 마리 만들어졌나"는 어느 한 몬스터의 값이 아닙니다. 이 수를 몬스터 객체 안에 두면 어떻게 되는지 직접 확인해 봅니다. 생성자에서 `Count`를 1씩 늘리고, 몬스터 세 마리를 만든 뒤 각자의 `Count`를 출력합니다.

```csharp
using System;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }
    public int Count;

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 30);
        Monster goblin = new Monster("고블린", 50);
        Monster orc = new Monster("오크", 80);

        Console.WriteLine($"{slime.Name}: Hp {slime.Hp}, Count {slime.Count}");
        Console.WriteLine($"{goblin.Name}: Hp {goblin.Hp}, Count {goblin.Count}");
        Console.WriteLine($"{orc.Name}: Hp {orc.Hp}, Count {orc.Count}");
    }
}
```

**실행 결과**

```text
슬라임: Hp 30, Count 1
고블린: Hp 50, Count 1
오크: Hp 80, Count 1
```

- 세 마리를 만들었는데 셋 다 `Count`가 1입니다.
- `new Monster(...)`가 실행될 때마다 새 객체가 생기고, 그 객체 안에 새 `Count`가 0으로 생깁니다. 생성자의 `Count++`는 방금 만든 객체의 `Count`만 1로 올립니다.
- 그래서 어느 객체의 `Count`를 봐도 "자기 자신 1마리"만 셉니다.

메모리에 생긴 모습을 그리면 다음과 같습니다. `Count`가 객체마다 하나씩 따로 있습니다.

```text
slime 객체         goblin 객체        orc 객체
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│ Name 슬라임 │   │ Name 고블린 │   │ Name 오크   │
│ Hp   30     │   │ Hp   50     │   │ Hp   80     │
│ Count 1     │   │ Count 1     │   │ Count 1     │
└─────────────┘   └─────────────┘   └─────────────┘
```

필요한 것은 다음 그림처럼 `Count`가 객체 바깥, 클래스에 딱 하나만 있고 모든 몬스터가 그 하나를 함께 늘리는 모습입니다.

```text
Monster 클래스
┌─────────────┐
│ Count 3     │  ← 클래스에 하나, 모든 몬스터가 함께 씀
└─────────────┘

slime 객체         goblin 객체        orc 객체
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│ Name 슬라임 │   │ Name 고블린 │   │ Name 오크   │
│ Hp   30     │   │ Hp   50     │   │ Hp   80     │
└─────────────┘   └─────────────┘   └─────────────┘
```

이렇게 값을 두 종류로 나눌 수 있습니다.

| 종류 | 뜻 | 예 |
|---|---|---|
| 객체마다 가진 값 | 객체 하나하나가 따로 가지는 값 | 이름, `Hp`, 공격력 |
| 함께 쓰는 값 | 그 클래스의 객체 모두가 하나를 같이 보는 값 | 만든 몬스터 수, 최대 레벨 |

C#에서는 함께 쓰는 값에 `static`이라는 예약어를 붙입니다.

### 11-2 정적 필드

필드 선언 앞에 `static`을 붙이면 그 필드는 객체가 아니라 클래스에 하나만 생깁니다. 이런 필드를 **정적 필드**라고 합니다. `static`은 "고정된"이라는 뜻으로, 객체를 몇 개 만들든 그 자리에 하나로 고정되어 있다는 의미입니다.

반대로 지금까지 써 온 `static` 없는 필드, 프로퍼티, 메서드는 객체마다 따로 있다고 해서 **인스턴스 멤버**라고 부릅니다. Chapter 09에서 `new`로 만든 객체를 인스턴스라고 했던 그 말입니다. `static`이 붙은 멤버는 **정적 멤버**입니다.

```csharp
public static int Count;
```

- `public`: 클래스 바깥에서도 읽고 쓸 수 있습니다.
- `static`: 객체마다 생기지 않고 `Monster` 클래스에 하나만 생깁니다.
- `int Count`: 타입과 이름은 보통 필드와 같습니다. 처음 값을 주지 않으면 보통 필드처럼 0으로 시작합니다.

11-1의 프로그램에서 `Count` 앞에 `static`만 붙이고, 객체를 만들 때마다 `Monster.Count`를 출력해 봅니다.

```csharp
using System;

class Monster
{
    public static int Count;

    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Console.WriteLine($"처음 Monster.Count: {Monster.Count}");

        Monster slime = new Monster("슬라임", 30);
        Console.WriteLine($"{slime.Name} 생성 뒤: {Monster.Count}");

        Monster goblin = new Monster("고블린", 50);
        Console.WriteLine($"{goblin.Name} 생성 뒤: {Monster.Count}");

        Monster orc = new Monster("오크", 80);
        Console.WriteLine($"{orc.Name} 생성 뒤: {Monster.Count}");

        Console.WriteLine($"Hp: {slime.Hp}, {goblin.Hp}, {orc.Hp}");
    }
}
```

**실행 결과**

```text
처음 Monster.Count: 0
슬라임 생성 뒤: 1
고블린 생성 뒤: 2
오크 생성 뒤: 3
Hp: 30, 50, 80
```

- 첫 줄은 몬스터를 하나도 만들기 전에 출력했는데도 0이 나옵니다. 정적 필드는 객체가 없어도 처음부터 클래스에 붙어 있습니다.
- 생성자는 객체마다 실행되지만, 세 번의 `Count++`가 모두 같은 `Count` 하나를 늘립니다. 그래서 1, 2, 3으로 쌓입니다.
- `Hp`는 여전히 인스턴스 프로퍼티라서 30, 50, 80으로 객체마다 다릅니다.
- 생성자 안에서는 `Count`라고만 써도 됩니다. 같은 클래스 안이므로 `Monster.Count`를 줄여 쓴 것입니다.

### 11-3 클래스 이름으로 접근한다

정적 필드는 어느 객체의 것도 아니므로 `클래스이름.멤버` 꼴로 씁니다. 객체 변수에 점을 찍어 `slime.Count`로 읽으면 어떻게 되는지 빌드해 봅니다.

```csharp
using System;

class Monster
{
    public static int Count;

    public string Name { get; set; }

    public Monster(string name)
    {
        Name = name;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임");
        Console.WriteLine(slime.Count);
    }
}
```

**빌드 오류**

```text
Program.cs(21,27): error CS0176: 'Monster.Count' 멤버는 인스턴스 참조를 사용하여 액세스할 수 없습니다. 대신 형식 이름을 사용하여 한정하세요.
```

- 21번째 줄의 `slime.Count`가 문제입니다. 메시지의 "인스턴스 참조"는 `slime` 같은 객체 변수를, "형식 이름"은 `Monster` 같은 클래스 이름을 말합니다.
- `slime.Count`라고 쓰면 슬라임만의 `Count`가 있는 것처럼 읽히지만 그런 값은 없습니다. 그래서 C#은 정적 멤버를 객체로 읽는 코드를 빌드 오류로 막습니다.
- `Console.WriteLine(Monster.Count);`로 고치면 빌드되고 1이 출력됩니다.

반대로 인스턴스 멤버는 클래스 이름으로 읽을 수 없습니다. `Monster.Hp`라고 쓰면 "어느 몬스터의 `Hp`인지" 알 수 없기 때문입니다. 이때는 CS0120 빌드 오류가 납니다.

| 멤버 | 종류 | 맞는 접근 | 틀린 접근 |
|---|---|---|---|
| `Hp` | 인스턴스 | `slime.Hp` | `Monster.Hp` |
| `Name` | 인스턴스 | `goblin.Name` | `Monster.Name` |
| `Count` | 정적 | `Monster.Count` | `slime.Count` |

### 11-4 정적 메서드

메서드 앞에도 `static`을 붙일 수 있습니다. 이런 메서드를 **정적 메서드**라고 하며, 정적 필드처럼 클래스에 붙어 있으므로 객체 없이 `클래스이름.메서드()`로 호출합니다.

몬스터 수를 출력하는 일은 어느 한 몬스터가 할 일이 아니라 `Monster` 클래스 전체에 대한 일입니다. 그래서 아래 `PrintCount`는 `public static void PrintCount()`로 선언한 정적 메서드입니다.

```csharp
using System;

class Monster
{
    public static int Count;

    public string Name { get; set; }

    public Monster(string name)
    {
        Name = name;
        Count++;
    }

    public static void PrintCount()
    {
        Console.WriteLine($"지금까지 만든 몬스터: {Count}마리");
    }
}

class Program
{
    static void Main()
    {
        Monster.PrintCount();

        Monster slime = new Monster("슬라임");
        Monster goblin = new Monster("고블린");
        Console.WriteLine($"{slime.Name}, {goblin.Name} 생성");
        Monster.PrintCount();

        int bigger = Math.Max(30, 50);
        int gold = int.Parse("120");
        Console.WriteLine($"Math.Max(30, 50): {bigger}");
        Console.WriteLine($"int.Parse(\"120\"): {gold}");
    }
}
```

**실행 결과**

```text
지금까지 만든 몬스터: 0마리
슬라임, 고블린 생성
지금까지 만든 몬스터: 2마리
Math.Max(30, 50): 50
int.Parse("120"): 120
```

- 첫 번째 `Monster.PrintCount()`는 몬스터를 하나도 만들기 전에 불렀는데도 실행됩니다. 정적 메서드는 객체가 필요 없습니다.
- 두 몬스터를 만든 뒤에는 2마리가 출력됩니다. 정적 메서드 안의 `Count`는 클래스에 하나 있는 정적 필드입니다.
- 마지막 두 줄의 `Math.Max`와 `int.Parse`도 정적 메서드입니다. Chapter 04와 Chapter 03에서 `new Math()`나 `new int()` 없이 바로 불렀던 이유가 이것입니다.

지금까지 써 온 메서드 가운데 정적 메서드는 다음과 같습니다. 모두 `타입이름.메서드` 꼴입니다. `Console`, `Math`, `Array`는 클래스이고, `int`는 클래스와 비슷하게 쓰는 타입입니다. 둘의 차이는 Chapter 30에서 다룹니다.

| 호출 | 타입 | 하는 일 |
|---|---|---|
| `Console.WriteLine("...")` | `Console` | 콘솔에 한 줄 출력 |
| `Console.ReadLine()` | `Console` | 콘솔에서 한 줄 입력 |
| `Math.Max(a, b)` | `Math` | 큰 값 반환 |
| `int.Parse("120")` | `int` | 문자열을 정수로 변환 |
| `int.TryParse(s, out n)` | `int` | 변환에 성공했는지 반환 |
| `Array.Sort(arr)` | `Array` | 배열 정렬 |

반면 `name.ToUpper()`, `text.Trim()`, `arr.Length`처럼 변수 이름 뒤에 점을 찍어 쓰던 것은 그 문자열이나 배열 하나에 대한 인스턴스 멤버입니다.

### 11-5 정적 메서드 안에서 쓸 수 없는 것

정적 메서드는 객체 없이 호출됩니다. 그러면 정적 메서드 안에서 `Hp`를 읽으면 누구의 `Hp`를 읽어야 할까요? `PrintCount` 안에 `Hp` 출력을 넣고 빌드해 봅니다.

```csharp
using System;

class Monster
{
    public static int Count;

    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
        Count++;
    }

    public static void PrintCount()
    {
        Console.WriteLine($"몬스터 수: {Count}");
        Console.WriteLine($"Hp: {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 30);
        Monster.PrintCount();
    }
}
```

**빌드 오류**

```text
Program.cs(20,34): error CS0120: static이 아닌 필드, 메서드 또는 속성 'Monster.Hp'에 개체 참조가 필요합니다.
```

- 20번째 줄의 `{Hp}`가 문제입니다. 메시지의 "개체 참조"는 `slime` 같은 객체 변수를 말합니다. `Hp`는 몬스터마다 있는데, `Monster.PrintCount()`는 어느 몬스터와도 연결되지 않은 채 호출되므로 읽을 `Hp`를 정할 수 없습니다.
- 19번째 줄의 `{Count}`는 오류가 없습니다. `Count`는 클래스에 하나뿐이라 누구의 것인지 물을 필요가 없습니다.
- 같은 이유로 정적 메서드 안에서는 `this`도 쓸 수 없습니다. `this`는 "이 메서드를 부른 그 객체"인데, 정적 메서드를 부른 객체는 없기 때문입니다. `this.Name`이라고 쓰면 `error CS0026: 정적 속성, 정적 메서드 또는 정적 필드 이니셜라이저에는 'this' 키워드를 사용할 수 없습니다.`가 납니다.

반대 방향은 문제가 없습니다. 인스턴스 메서드는 어떤 객체를 통해 호출되므로 그 객체의 인스턴스 멤버도, 클래스에 하나 있는 정적 멤버도 모두 쓸 수 있습니다. 정적 메서드가 특정 객체의 값을 꼭 써야 한다면 그 객체를 매개변수로 받으면 됩니다.

```csharp
using System;

class Monster
{
    public static int Count;

    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
        Count++;
    }

    public void ShowInfo()
    {
        Console.WriteLine($"{Name}: Hp {Hp}, 전체 몬스터 {Count}마리");
    }

    public static void PrintHp(Monster monster)
    {
        Console.WriteLine($"{monster.Name}의 Hp는 {monster.Hp}");
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임", 30);
        Monster goblin = new Monster("고블린", 50);

        slime.ShowInfo();
        goblin.ShowInfo();
        Monster.PrintHp(goblin);
    }
}
```

**실행 결과**

```text
슬라임: Hp 30, 전체 몬스터 2마리
고블린: Hp 50, 전체 몬스터 2마리
고블린의 Hp는 50
```

- `ShowInfo`는 인스턴스 메서드입니다. `slime.ShowInfo()`로 부르면 안의 `Name`, `Hp`는 슬라임의 값이 되고, `Count`는 함께 쓰는 값 2가 됩니다.
- `PrintHp`는 정적 메서드지만 `Monster` 객체를 매개변수로 받았습니다. `monster.Hp`처럼 "어느 몬스터의 `Hp`인지"를 코드에 적었으므로 오류가 없습니다.

| 위치 | 인스턴스 멤버 `Hp` | 정적 멤버 `Count` |
|---|---|---|
| 인스턴스 메서드 안 | 쓸 수 있음 | 쓸 수 있음 |
| 정적 메서드 안 | 바로는 못 씀, `monster.Hp`처럼 객체를 거쳐야 함 | 쓸 수 있음 |

### 11-6 `Main`이 `static`인 이유

Chapter 01부터 `static void Main()`을 써 왔고, Chapter 08에서는 `Main`에서 부를 메서드에 `static`을 그대로 붙이라고만 했습니다. 이제 그 이유를 설명할 수 있습니다.

프로그램이 막 시작한 순간에는 객체가 하나도 없습니다. `Program` 객체도 없습니다. 실행을 시작하는 쪽은 객체를 만들지 않고 `Program.Main()`을 바로 부릅니다. 그래서 `Main`은 객체 없이 부를 수 있는 정적 메서드여야 합니다.

`Main`이 정적 메서드이므로 11-5의 규칙이 그대로 적용됩니다. `Main` 안에서는 `static`이 없는 메서드를 바로 부를 수 없습니다. `PrintTitle`에서 `static`을 빼고 빌드해 봅니다.

```csharp
using System;

class Program
{
    void PrintTitle()
    {
        Console.WriteLine("=== 용사의 모험 ===");
    }

    static void Main()
    {
        PrintTitle();
    }
}
```

**빌드 오류**

```text
Program.cs(12,9): error CS0120: static이 아닌 필드, 메서드 또는 속성 'Program.PrintTitle()'에 개체 참조가 필요합니다.
```

- 11-5에서 본 것과 같은 CS0120입니다. `PrintTitle`은 `Program` 객체마다 있는 인스턴스 메서드인데, 정적 메서드 `Main`에는 `Program` 객체가 없습니다.

고치는 방법은 두 가지입니다. 메서드에 `static`을 붙이거나, `Program` 객체를 만들어 그 객체로 부릅니다. 아래 프로그램에 두 방법을 모두 적었습니다.

```csharp
using System;

class Program
{
    static void PrintTitle()
    {
        Console.WriteLine("=== 용사의 모험 ===");
    }

    void PrintMenu()
    {
        Console.WriteLine("1. 싸운다  2. 도망친다");
    }

    static void Main()
    {
        PrintTitle();

        Program program = new Program();
        program.PrintMenu();
    }
}
```

**실행 결과**

```text
=== 용사의 모험 ===
1. 싸운다  2. 도망친다
```

- `PrintTitle`은 `static`을 붙였으므로 `Main`에서 바로 부릅니다. Chapter 08에서 써 온 방법입니다.
- `PrintMenu`는 인스턴스 메서드로 두고, `new Program()`으로 객체를 만든 뒤 `program.PrintMenu()`로 불렀습니다. 문법으로는 맞지만 `Program` 객체에는 담아 둘 값이 없으므로 굳이 만들 이유가 없습니다.
- `Program` 클래스에 두는 도우미 메서드는 보통 `static`을 붙이는 쪽이 간단합니다. 값을 가지고 동작하는 메서드는 `Monster`, `Player`처럼 그 값을 가진 클래스의 인스턴스 메서드로 만듭니다.

### 11-7 정적 필드로 공용 값 두기

정적 필드는 개수를 세는 데만 쓰지 않습니다. 모든 객체가 같은 기준으로 따라야 하는 값, 예를 들어 "플레이어의 최대 레벨"도 정적 필드에 둡니다. 플레이어마다 최대 레벨을 따로 저장하면 같은 값이 여러 벌 생기고, 바꿀 때 모두 고쳐야 합니다.

```csharp
public static int MaxLevel = 99;
```

정적 필드도 선언할 때 처음 값을 줄 수 있습니다. 이 값은 객체가 하나도 없을 때부터 들어 있습니다.

비슷하게 Chapter 02의 `const`로도 모두가 같이 보는 값을 만들 수 있습니다. 클래스 안에 `public const int StartLevel = 1;`처럼 적은 **상수**는 객체마다 생기지 않고 클래스에 붙으므로, 정적 필드처럼 `Player.StartLevel`로 읽습니다. 둘의 차이는 값을 바꿀 수 있느냐입니다.

```csharp
using System;

class Player
{
    public const int StartLevel = 1;
    public static int MaxLevel = 99;

    public string Name { get; set; }
    public int Level { get; private set; }

    public Player(string name)
    {
        Name = name;
        Level = StartLevel;
    }

    public void LevelUp(int amount)
    {
        Level += amount;
        if (Level > MaxLevel)
        {
            Level = MaxLevel;
        }
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim");
        Player lee = new Player("Lee");
        Console.WriteLine($"시작 레벨: {Player.StartLevel}, 최대 레벨: {Player.MaxLevel}");

        kim.LevelUp(150);
        Console.WriteLine($"{kim.Name}: Lv {kim.Level}");

        Player.MaxLevel = 120;
        Console.WriteLine($"최대 레벨 변경: {Player.MaxLevel}");

        kim.LevelUp(150);
        lee.LevelUp(150);
        Console.WriteLine($"{kim.Name}: Lv {kim.Level}");
        Console.WriteLine($"{lee.Name}: Lv {lee.Level}");
    }
}
```

**실행 결과**

```text
시작 레벨: 1, 최대 레벨: 99
Kim: Lv 99
최대 레벨 변경: 120
Kim: Lv 120
Lee: Lv 120
```

- 처음에는 `MaxLevel`이 99라서 Kim의 레벨이 1 + 150 = 151이 아니라 99에서 멈춥니다.
- `Player.MaxLevel = 120;` 한 줄로 최대 레벨을 바꾸자, 이미 만들어 둔 Kim과 Lee 모두 새 최대 레벨 120을 따릅니다. 두 객체가 같은 `MaxLevel` 하나를 보기 때문입니다.
- `StartLevel`은 상수라서 `Player.StartLevel = 5;`처럼 값을 넣으면 `error CS0131: 할당식의 왼쪽은 변수, 속성 또는 인덱서여야 합니다.`가 납니다.

| 비교 | `const` 상수 | `static` 필드 |
|---|---|---|
| 값을 정하는 때 | 코드를 쓸 때 정하고 빌드할 때 고정 | 실행 중에도 바꿀 수 있음 |
| 값 바꾸기 | 불가, 빌드 오류 | 가능 |
| 접근 | `Player.StartLevel` | `Player.MaxLevel` |
| 쓸 수 있는 타입 | 숫자, `bool`, `char`, `string` 같은 단순한 값 | 모든 타입 |
| 알맞은 값 | 절대 바뀌지 않는 값: 시작 레벨, 한 줄 글자 수 | 게임 중 바뀔 수 있는 공용 값: 최대 레벨, 난이도 |

`Program` 클래스에도 정적 필드를 둘 수 있습니다. Chapter 08까지는 `Main`과 도우미 메서드가 값을 주고받으려면 매개변수와 반환값을 써야 했습니다. 점수처럼 여러 메서드가 계속 함께 고치는 값은 `Program`의 정적 필드에 두면 모든 정적 메서드가 바로 읽고 쓸 수 있습니다.

```csharp
using System;

class Program
{
    static int score = 0;
    static int mapWidth = 10;

    static void AddScore(int amount)
    {
        score += amount;
        Console.WriteLine($"+{amount}점, 합계 {score}점");
    }

    static void DrawMap()
    {
        for (int i = 0; i < mapWidth; i++)
        {
            Console.Write("#");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        DrawMap();
        AddScore(10);
        AddScore(25);
        Console.WriteLine($"Main에서 읽은 점수: {score}");

        mapWidth = 5;
        DrawMap();
    }
}
```

**실행 결과**

```text
##########
+10점, 합계 10점
+25점, 합계 35점
Main에서 읽은 점수: 35
#####
```

- `score`와 `mapWidth`는 메서드 밖, `Program` 클래스 안에 있는 정적 필드입니다. 지역 변수와 달리 어느 한 메서드에 속하지 않습니다.
- `AddScore`가 늘린 `score`를 `Main`이 그대로 읽어 35가 나옵니다.
- `Main`에서 `mapWidth`를 5로 바꾸자 `DrawMap`이 `#`를 5개만 그립니다.
- `Program` 바깥에서 쓸 일이 없으므로 `public`을 붙이지 않았고, 이름은 지역 변수처럼 `camelCase`로 적었습니다. `public`을 적지 않은 멤버는 `private`입니다.

### 11-8 정적 프로퍼티와 ID 발급

정적 필드와 인스턴스 프로퍼티를 함께 쓰면 몬스터마다 겹치지 않는 번호를 붙일 수 있습니다. "다음에 줄 번호"는 클래스에 하나만 있어야 하므로 정적 필드로 두고, 생성자에서 그 번호를 자기 `Id`에 복사한 뒤 1을 늘립니다.

`public static int Count;`처럼 정적 필드를 `public`으로 열어 두면 바깥에서 `Monster.Count = 100;`처럼 마음대로 바꿀 수 있습니다. Chapter 10의 `private set`은 정적 프로퍼티에도 똑같이 쓸 수 있습니다. 프로퍼티에 `static`을 붙이면 **정적 프로퍼티**가 됩니다.

```csharp
using System;

class Monster
{
    private static int nextId = 1;

    public static int Count { get; private set; }

    public int Id { get; private set; }
    public string Name { get; set; }

    public Monster(string name)
    {
        Id = nextId;
        nextId++;
        Name = name;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster("슬라임");
        Monster goblin = new Monster("고블린");
        Monster bat = new Monster("박쥐");

        Console.WriteLine($"{slime.Id}번 {slime.Name}");
        Console.WriteLine($"{goblin.Id}번 {goblin.Name}");
        Console.WriteLine($"{bat.Id}번 {bat.Name}");
        Console.WriteLine($"몬스터 수: {Monster.Count}");
    }
}
```

**실행 결과**

```text
1번 슬라임
2번 고블린
3번 박쥐
몬스터 수: 3
```

- `nextId`는 `private static` 필드입니다. 클래스에 하나만 있고, `Monster` 바깥에서는 보이지 않습니다. 이름은 `private` 필드 규칙대로 `camelCase`입니다.
- 생성자가 실행될 때마다 `Id = nextId;`로 지금 번호를 자기 `Id`에 복사하고, `nextId++`로 다음 번호를 준비합니다. 슬라임은 1, 고블린은 2, 박쥐는 3을 받습니다.
- `Id`는 인스턴스 프로퍼티라 객체마다 따로 남습니다. `nextId`가 4로 바뀐 뒤에도 슬라임의 `Id`는 1 그대로입니다.
- `Count`는 정적 자동 구현 프로퍼티입니다. 읽기는 `Monster.Count`로 어디서나 되지만 `set`이 `private`이라 생성자 같은 `Monster` 안의 코드만 바꿀 수 있습니다. 바깥에서 `Monster.Count = 10;`이라고 쓰면 `error CS0272: set 접근자에 액세스할 수 없으므로 'Monster.Count' 속성 또는 인덱서는 이 컨텍스트에서 사용할 수 없습니다.`가 납니다.

번호가 매겨지는 순서를 표로 보면 다음과 같습니다.

| 실행한 코드 | 받은 `Id` | 실행 뒤 `nextId` | 실행 뒤 `Count` |
|---|---|---|---|
| 시작 | 없음 | 1 | 0 |
| `new Monster("슬라임")` | 1 | 2 | 1 |
| `new Monster("고블린")` | 2 | 3 | 2 |
| `new Monster("박쥐")` | 3 | 4 | 3 |

### 11-9 정적 클래스

Hp를 0과 최대값 사이로 맞추는 일, 공격력과 방어력으로 피해를 계산하는 일은 객체가 기억할 값이 없습니다. 값을 받아 결과만 돌려주는 정적 메서드면 충분합니다. 이런 정적 메서드만 모아 두는 클래스에는 `class` 앞에 `static`을 붙여 **정적 클래스**로 만듭니다.

정적 클래스에는 두 가지 규칙이 있습니다.

- 객체를 만들 수 없습니다. `new GameMath()`는 빌드 오류입니다.
- 안의 멤버는 모두 `static`이어야 합니다.

`Clamp`는 값이 `min`보다 작으면 `min`, `max`보다 크면 `max`, 그 사이면 값 그대로를 돌려줍니다. 값을 범위 안에 "눌러 담는다"는 뜻입니다. `CalcDamage`는 공격력에서 방어력을 빼되 `Clamp`로 최소 1을 보장합니다.

```csharp
using System;

static class GameMath
{
    public static int Clamp(int value, int min, int max)
    {
        if (value < min)
        {
            return min;
        }
        if (value > max)
        {
            return max;
        }
        return value;
    }

    public static int CalcDamage(int atk, int def)
    {
        int damage = atk - def;
        return Clamp(damage, 1, 999);
    }
}

class Program
{
    static void Main()
    {
        int hp = 100;
        hp = GameMath.Clamp(hp + 50, 0, 100);
        Console.WriteLine($"포션 사용 뒤 Hp: {hp}");

        Console.WriteLine($"용사 → 슬라임 피해: {GameMath.CalcDamage(15, 2)}");
        Console.WriteLine($"용사 → 드래곤 피해: {GameMath.CalcDamage(15, 40)}");
    }
}
```

**실행 결과**

```text
포션 사용 뒤 Hp: 100
용사 → 슬라임 피해: 13
용사 → 드래곤 피해: 1
```

- Hp 100에서 50을 회복하면 150이지만 `Clamp(150, 0, 100)`이 100을 돌려줍니다.
- 슬라임은 방어력 2라서 15 - 2 = 13 피해를 받습니다.
- 드래곤은 방어력 40이라 15 - 40 = -25가 되지만 `Clamp(-25, 1, 999)`가 1을 돌려줍니다. 피해가 음수가 되어 Hp가 오히려 늘어나는 일을 막습니다.
- `CalcDamage` 안에서는 같은 클래스의 `Clamp`를 `GameMath.` 없이 불렀습니다.

정적 클래스의 두 규칙을 어기면 다음 빌드 오류가 납니다.

- `Main`에 `GameMath math = new GameMath();`를 적으면 오류가 두 개 납니다. 정적 클래스 타입의 변수를 선언해서 `error CS0723: 'GameMath' 정적 형식의 변수를 선언할 수 없습니다.`, `new`로 객체를 만들려 해서 `error CS0712: 'GameMath' 정적 클래스의 인스턴스를 만들 수 없습니다.`가 납니다. 정적 클래스는 담을 값이 없으므로 객체도, 그 객체를 담을 변수도 필요 없습니다.
- 정적 클래스 안에 `public int LastResult;`처럼 `static`이 없는 멤버를 적으면 `error CS0708: 'GameMath.LastResult': 정적 클래스에 인스턴스 멤버를 선언할 수 없습니다.`가 납니다.

자주 써 온 `Console`과 `Math`도 정적 클래스입니다. 그래서 `new Console()` 없이 `Console.WriteLine`을 바로 부를 수 있었습니다.

| 구분 | 보통 클래스 `Monster` | 정적 클래스 `GameMath` |
|---|---|---|
| 선언 | `class Monster` | `static class GameMath` |
| `new`로 객체 만들기 | 가능 | 불가, CS0712 |
| 인스턴스 멤버 | 가능 | 불가, CS0708 |
| 정적 멤버 | 가능 | 가능, 모든 멤버가 정적 |
| 쓰는 곳 | 값을 가진 물건: 몬스터, 플레이어 | 값 없이 계산만 하는 도구 모음 |

### 11-10 유틸 클래스 설계

**유틸 클래스**는 여러 곳에서 되풀이되는 작은 일을 정적 메서드로 모아 둔 정적 클래스입니다. "유틸"은 쓸모 있는 도구라는 뜻의 utility를 줄인 말입니다. 11-9의 `GameMath`가 유틸 클래스입니다.

유틸 클래스에 넣을 메서드는 다음 조건을 갖춥니다.

- 필요한 값을 객체의 필드가 아니라 매개변수로 받고, 결과를 반환값으로 돌려줍니다.
- 메서드가 끝난 뒤 기억해 둘 값이 없습니다. 그래서 몇 번을 부르든 앞선 호출이 다음 호출의 결과를 바꾸지 않습니다.
- 특정 몬스터나 플레이어 하나에 속한 일이 아닙니다.

| 메서드 | 유틸에 맞나 | 이유 |
|---|---|---|
| `Clamp(value, min, max)` | 맞음 | 세 값만으로 결과가 정해짐 |
| `CalcDamage(atk, def)` | 맞음 | 두 값만으로 결과가 정해짐 |
| `ReadInt(prompt, min, max)` | 맞음 | 결과는 입력에 따라 다르지만, 어느 객체의 값도 쓰지 않고 기억할 값도 없음 |
| `TakeDamage(damage)` | 맞지 않음 | 몬스터 한 마리의 `Hp`를 바꾸므로 `Monster`의 인스턴스 메서드 |
| `LevelUp(amount)` | 맞지 않음 | 플레이어 한 명의 `Level`을 바꾸므로 `Player`의 인스턴스 메서드 |

입력 처리는 유틸로 빼기 좋은 대표적인 코드입니다. Chapter 06과 Chapter 08에서 숫자를 제대로 입력할 때까지 다시 묻는 반복문을 `int.TryParse`로 만들었습니다. 이 반복문을 숫자가 필요한 곳마다 다시 적는 대신 `InputHelper.ReadInt` 하나로 만듭니다.

```csharp
using System;

static class InputHelper
{
    public static int ReadInt(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();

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
        int level = InputHelper.ReadInt("레벨(1-99): ", 1, 99);
        int potions = InputHelper.ReadInt("포션 개수(0-10): ", 0, 10);
        Console.WriteLine($"레벨 {level}, 포션 {potions}개로 시작합니다.");
    }
}
```

**실행 결과** (입력: abc, 150, 7, 3)

```text
레벨(1-99): abc
숫자를 입력하세요.
레벨(1-99): 150
1부터 99까지만 입력할 수 있습니다.
레벨(1-99): 7
포션 개수(0-10): 3
레벨 7, 포션 3개로 시작합니다.
```

- `abc`는 `int.TryParse`가 실패해서 "숫자를 입력하세요."를 출력하고 다시 묻습니다.
- `150`은 숫자지만 1부터 99 범위를 벗어나서 다시 묻습니다.
- `7`이 들어오자 `return number;`가 반복문과 메서드를 한꺼번에 끝내고 7을 돌려줍니다.
- 두 번째 호출은 질문 문구와 범위만 바꿔 같은 메서드를 다시 씁니다. 입력 검사 코드는 `ReadInt` 안에 한 번만 있습니다.
- 질문 문구, 최소값, 최대값을 모두 매개변수로 받으므로 `InputHelper`는 아무것도 기억하지 않습니다.
- `string text = Console.ReadLine();` 줄의 CS8600 경고는 Chapter 03에서 설명한 대로 그대로 둡니다.

### 11-11 하나뿐인 객체

게임에는 점수, 진행 단계처럼 게임 전체에 하나만 있어야 하는 정보가 있습니다. 이런 정보는 정적 필드 여러 개로 흩어 두기보다 `GameManager` 같은 관리 객체 하나에 모아 두는 편이 정리하기 좋습니다. 문제는 `Player`, `Quest`처럼 여러 클래스가 모두 같은 `GameManager` 객체를 써야 한다는 점입니다. 각 클래스가 `new GameManager()`를 하면 점수가 객체마다 따로 쌓입니다.

이때 정적 프로퍼티를 씁니다. `GameManager` 클래스 안에 자기 자신의 객체를 하나 만들어 정적 프로퍼티 `Instance`에 담아 두면, 어느 클래스에서든 `GameManager.Instance`로 그 하나뿐인 객체를 꺼낼 수 있습니다.

```csharp
public static GameManager Instance { get; } = new GameManager();
private GameManager() { }
```

- `public static GameManager Instance { get; }`: `GameManager` 타입의 정적 프로퍼티입니다. 클래스에 하나만 있고, `get`만 있으므로 바깥에서 다른 객체로 바꿔 넣을 수 없습니다.
- `= new GameManager();`: Chapter 10의 프로퍼티 처음 값입니다. 프로그램이 `GameManager`를 처음 쓰기 전에 객체가 딱 한 번 만들어져 `Instance`에 들어갑니다.
- `private GameManager() { }`: 생성자를 `private`으로 만들었습니다. 생성자도 메서드처럼 접근 제한자를 붙일 수 있으며, `private` 생성자는 클래스 안에서만 부를 수 있습니다. 그래서 바깥에서는 두 번째 `GameManager`를 만들 수 없습니다.

```csharp
using System;

class GameManager
{
    public static GameManager Instance { get; } = new GameManager();

    public int Score { get; private set; }

    private GameManager()
    {
    }

    public void AddScore(int amount)
    {
        Score += amount;
        Console.WriteLine($"점수 +{amount} → {Score}");
    }
}

class Player
{
    public string Name { get; set; }

    public Player(string name)
    {
        Name = name;
    }

    public void Defeat(string monsterName, int score)
    {
        Console.WriteLine($"{Name}: {monsterName} 처치");
        GameManager.Instance.AddScore(score);
    }
}

class Quest
{
    public string Title { get; set; }

    public Quest(string title)
    {
        Title = title;
    }

    public void Complete()
    {
        Console.WriteLine($"퀘스트 완료: {Title}");
        GameManager.Instance.AddScore(50);
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim");
        Quest quest = new Quest("슬라임 퇴치");

        kim.Defeat("슬라임", 10);
        kim.Defeat("고블린", 20);
        quest.Complete();

        Console.WriteLine($"최종 점수: {GameManager.Instance.Score}");
        Console.WriteLine($"같은 객체인가: {GameManager.Instance == GameManager.Instance}");
    }
}
```

**실행 결과**

```text
Kim: 슬라임 처치
점수 +10 → 10
Kim: 고블린 처치
점수 +20 → 30
퀘스트 완료: 슬라임 퇴치
점수 +50 → 80
최종 점수: 80
같은 객체인가: True
```

- `Player`와 `Quest`는 서로 모르는 클래스인데, 둘 다 `GameManager.Instance.AddScore`를 불러 같은 점수에 더합니다. 그래서 10, 30, 80으로 이어서 쌓입니다.
- `Main`에서 읽은 `GameManager.Instance.Score`도 같은 객체의 점수라서 80입니다.
- 마지막 줄처럼 클래스 타입 변수끼리 `==`로 비교하면 두 변수가 같은 객체를 가리키는지 봅니다. `Instance`를 몇 번 읽어도 같은 객체이므로 `True`가 나옵니다.
- `Score`와 `AddScore`는 `static`이 아닌 인스턴스 멤버입니다. 정적인 것은 객체를 꺼내는 통로 `Instance` 하나뿐이고, 점수는 그 객체 안에 있습니다.

바깥에서 `GameManager another = new GameManager();`처럼 객체를 하나 더 만들려고 하면 `private` 생성자 때문에 `error CS0122: '보호 수준 때문에 'GameManager.GameManager()'에 액세스할 수 없습니다.`가 납니다. 이렇게 객체를 하나만 만들고 정적 프로퍼티로 꺼내 쓰는 모양을 **싱글턴**이라고 부르며, Unity 스크립트에서도 `GameManager.Instance`처럼 하나뿐인 관리 객체를 꺼내 쓰는 코드를 자주 봅니다.

### 11-12 `static`을 남용하면

정적 멤버는 객체를 만들지 않아도 어디서나 `클래스이름.멤버`로 쓸 수 있어 편리합니다. 그래서 모든 것을 `static`으로 만들고 싶어지기 쉽습니다. 플레이어의 이름과 Hp까지 정적 필드로 만들면 어떻게 되는지 봅니다. 1P Kim의 값을 넣은 뒤 2P Lee의 값을 넣고, 다시 1P를 출력합니다.

```csharp
using System;

class Player
{
    public static string Name = "";
    public static int Hp;

    public static void ShowStatus()
    {
        Console.WriteLine($"{Name}: Hp {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Player.Name = "Kim";
        Player.Hp = 100;
        Console.Write("1P ");
        Player.ShowStatus();

        Player.Name = "Lee";
        Player.Hp = 80;
        Console.Write("2P ");
        Player.ShowStatus();

        Console.Write("다시 1P ");
        Player.ShowStatus();
    }
}
```

**실행 결과**

```text
1P Kim: Hp 100
2P Lee: Hp 80
다시 1P Lee: Hp 80
```

- 2P 값을 넣는 순간 1P Kim의 이름과 Hp가 사라졌습니다. `Player.Name`과 `Player.Hp`는 프로그램 전체에 하나뿐이라 두 번째 플레이어를 담을 자리가 없습니다.
- 모든 멤버가 `static`인 클래스는 사실상 이름만 붙인 **전역 변수**, 곧 프로그램 어디서나 읽고 쓸 수 있는 변수 묶음이 됩니다. 어느 코드가 값을 바꿨는지 찾기 어렵고, 같은 것을 두 개 이상 만들 수 없습니다.
- 바로잡으려면 `Name`, `Hp`, `ShowStatus`에서 `static`을 빼고 `new Player(...)`로 객체를 두 개 만들면 됩니다.

멤버를 만들 때 다음 질문으로 `static`을 붙일지 정합니다.

| 질문 | 답이 "예"이면 | 예 |
|---|---|---|
| 객체마다 값이 달라야 하나? | 인스턴스 멤버 | `Name`, `Hp`, `Level`, `Id` |
| 그 클래스의 모든 객체가 같은 값 하나를 함께 보나? | 정적 필드나 정적 프로퍼티 | `Monster.Count`, `Player.MaxLevel` |
| 절대 바뀌지 않는 단순한 값인가? | `const` | `Player.StartLevel` |
| 객체의 값을 쓰지 않고 매개변수만 받으며 기억할 값이 없나? | 정적 메서드, 모아서 정적 클래스 | `GameMath.Clamp`, `InputHelper.ReadInt` |
| 게임 전체에 딱 하나만 있어야 하는 관리 객체인가? | 정적 프로퍼티 `Instance` | `GameManager.Instance` |

어느 질문에도 확실히 "예"라고 답할 수 없다면 `static`을 붙이지 않고 인스턴스 멤버로 시작합니다.

## 연습문제

정답 프로그램의 `Console.ReadLine()` 줄에 나오는 초록 물결선 경고(CS8600, CS8602, CS8604)는 그대로 둡니다.

### 쉬움

#### 1. 몬스터 수 세기

만들 슬라임 수를 입력받아 그 수만큼 `Monster` 객체를 만드세요. 하나를 만들 때마다 지금까지 만든 수를 출력하고, 마지막에 전체 수를 출력합니다. 수는 `Monster`의 정적 필드 `Count`에 셉니다.

**입력 예**

```text
3
```

**출력 예**

```text
몇 마리를 만들까요? 3
슬라임 생성, 지금 1마리
슬라임 생성, 지금 2마리
슬라임 생성, 지금 3마리
만든 몬스터: 3마리
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public static int Count;

    public string Name { get; set; }

    public Monster(string name)
    {
        Name = name;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Console.Write("몇 마리를 만들까요? ");
        int n = int.Parse(Console.ReadLine());

        for (int i = 0; i < n; i++)
        {
            Monster slime = new Monster("슬라임");
            Console.WriteLine($"{slime.Name} 생성, 지금 {Monster.Count}마리");
        }

        Console.WriteLine($"만든 몬스터: {Monster.Count}마리");
    }
}
```

- `slime` 변수는 반복할 때마다 새 객체를 받지만 `Count`는 클래스에 하나라서 1, 2, 3으로 쌓입니다.
- 반복문이 끝난 뒤에도 `Monster.Count`는 그대로 남아 있어 전체 수를 출력할 수 있습니다.

</details>

#### 2. 클래스 이름으로 읽기

다음 프로그램은 빌드 오류 CS0176이 납니다. 오류를 고쳐 출력 예처럼 나오게 하세요.

```csharp
using System;

class Item
{
    public static int Count;

    public string Name { get; set; }

    public Item(string name)
    {
        Name = name;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Item potion = new Item("포션");
        Item sword = new Item("검");
        Console.WriteLine($"{potion.Name}, {sword.Name}");
        Console.WriteLine($"아이템 수: {potion.Count}");
    }
}
```

**입력 예**

없음

**출력 예**

```text
포션, 검
아이템 수: 2
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public static int Count;

    public string Name { get; set; }

    public Item(string name)
    {
        Name = name;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Item potion = new Item("포션");
        Item sword = new Item("검");
        Console.WriteLine($"{potion.Name}, {sword.Name}");
        Console.WriteLine($"아이템 수: {Item.Count}");
    }
}
```

- `Count`는 정적 필드라 객체 변수 `potion`으로 읽을 수 없습니다. 클래스 이름 `Item`으로 읽습니다.
- `Name`은 인스턴스 프로퍼티라 `potion.Name`으로 읽는 것이 맞습니다.

</details>

#### 3. Main에서 부를 수 있게 고치기

다음 프로그램은 빌드 오류 CS0120이 납니다. 슬라임 한 마리는 5골드, 고블린 한 마리는 12골드입니다. 오류를 고쳐 출력 예처럼 나오게 하세요.

```csharp
using System;

class Program
{
    int CalcGold(int slimes, int goblins)
    {
        return slimes * 5 + goblins * 12;
    }

    static void Main()
    {
        Console.Write("슬라임 수: ");
        int slimes = int.Parse(Console.ReadLine());
        Console.Write("고블린 수: ");
        int goblins = int.Parse(Console.ReadLine());

        Console.WriteLine($"획득 골드: {CalcGold(slimes, goblins)}");
    }
}
```

**입력 예**

```text
3
2
```

**출력 예**

```text
슬라임 수: 3
고블린 수: 2
획득 골드: 39
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int CalcGold(int slimes, int goblins)
    {
        return slimes * 5 + goblins * 12;
    }

    static void Main()
    {
        Console.Write("슬라임 수: ");
        int slimes = int.Parse(Console.ReadLine());
        Console.Write("고블린 수: ");
        int goblins = int.Parse(Console.ReadLine());

        Console.WriteLine($"획득 골드: {CalcGold(slimes, goblins)}");
    }
}
```

- `Main`은 정적 메서드라서 객체 없이 실행됩니다. `static`이 없는 `CalcGold`는 `Program` 객체가 있어야 부를 수 있으므로 CS0120이 납니다.
- `CalcGold`는 매개변수만으로 결과가 정해지므로 `static`을 붙이는 것이 알맞습니다. 3 × 5 + 2 × 12 = 39입니다.

</details>

#### 4. 아이템 번호 붙이기

아이템 이름 세 개를 입력받아 `Item` 객체 세 개를 만드세요. 만든 순서대로 1번부터 번호를 붙이고, 마지막에 아이템 수를 출력합니다. 다음 번호는 `private static` 필드로, 아이템 수는 `private set`인 정적 프로퍼티로 만듭니다.

**입력 예**

```text
포션
검
방패
```

**출력 예**

```text
아이템 이름: 포션
아이템 이름: 검
아이템 이름: 방패
1번 포션
2번 검
3번 방패
아이템 수: 3
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    private static int nextId = 1;

    public static int Count { get; private set; }

    public int Id { get; private set; }
    public string Name { get; set; }

    public Item(string name)
    {
        Id = nextId;
        nextId++;
        Name = name;
        Count++;
    }
}

class Program
{
    static void Main()
    {
        Item[] items = new Item[3];
        for (int i = 0; i < items.Length; i++)
        {
            Console.Write("아이템 이름: ");
            string name = Console.ReadLine();
            items[i] = new Item(name);
        }

        foreach (Item item in items)
        {
            Console.WriteLine($"{item.Id}번 {item.Name}");
        }
        Console.WriteLine($"아이템 수: {Item.Count}");
    }
}
```

- 생성자가 `nextId`를 자기 `Id`에 복사한 뒤 1 늘리므로 포션 1, 검 2, 방패 3을 받습니다.
- `Count`는 `private set`이라 바깥에서는 읽기만 할 수 있습니다.

</details>

#### 5. Hp를 범위 안에 맞추기

정적 클래스 `GameMath`에 `Clamp(value, min, max)`를 만드세요. 현재 Hp, 회복량, 받은 피해를 입력받아 회복한 뒤의 Hp와 피해를 받은 뒤의 Hp를 출력합니다. Hp는 언제나 0부터 100 사이로 맞춥니다.

**입력 예**

```text
70
50
130
```

**출력 예**

```text
현재 Hp: 70
회복량: 50
받은 피해: 130
회복 뒤 Hp: 100
피해 뒤 Hp: 0
```

<details><summary>정답</summary>

```csharp
using System;

static class GameMath
{
    public static int Clamp(int value, int min, int max)
    {
        if (value < min)
        {
            return min;
        }
        if (value > max)
        {
            return max;
        }
        return value;
    }
}

class Program
{
    static void Main()
    {
        Console.Write("현재 Hp: ");
        int hp = int.Parse(Console.ReadLine());
        Console.Write("회복량: ");
        int heal = int.Parse(Console.ReadLine());
        Console.Write("받은 피해: ");
        int damage = int.Parse(Console.ReadLine());

        hp = GameMath.Clamp(hp + heal, 0, 100);
        Console.WriteLine($"회복 뒤 Hp: {hp}");

        hp = GameMath.Clamp(hp - damage, 0, 100);
        Console.WriteLine($"피해 뒤 Hp: {hp}");
    }
}
```

- 70 + 50 = 120은 최대 100을 넘으므로 100이 됩니다.
- 100 - 130 = -30은 최소 0보다 작으므로 0이 됩니다.
- `GameMath`는 정적 클래스라 `new` 없이 `GameMath.Clamp`로 부릅니다.

</details>

### 보통

#### 6. 살아 있는 몬스터 수

슬라임, 고블린, 오크를 배열에 만들고, 처치할 몬스터 번호를 0이 나올 때까지 입력받으세요. `Monster`에는 정적 프로퍼티 `AliveCount`를 두어 생성자에서 1 늘리고, 인스턴스 메서드 `Die()`에서 1 줄입니다. 이미 쓰러진 몬스터를 다시 처치하면 수를 줄이지 않고 알림만 출력합니다.

**입력 예**

```text
2
2
1
0
```

**출력 예**

```text
처치할 번호(0은 종료): 2
고블린 처치, 남은 몬스터 2마리
처치할 번호(0은 종료): 2
고블린: 이미 쓰러졌습니다.
처치할 번호(0은 종료): 1
슬라임 처치, 남은 몬스터 1마리
처치할 번호(0은 종료): 0
남은 몬스터: 1마리
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public static int AliveCount { get; private set; }

    public string Name { get; set; }
    public bool IsAlive { get; private set; }

    public Monster(string name)
    {
        Name = name;
        IsAlive = true;
        AliveCount++;
    }

    public void Die()
    {
        if (!IsAlive)
        {
            Console.WriteLine($"{Name}: 이미 쓰러졌습니다.");
            return;
        }
        IsAlive = false;
        AliveCount--;
        Console.WriteLine($"{Name} 처치, 남은 몬스터 {AliveCount}마리");
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters = new Monster[3];
        monsters[0] = new Monster("슬라임");
        monsters[1] = new Monster("고블린");
        monsters[2] = new Monster("오크");

        while (true)
        {
            Console.Write("처치할 번호(0은 종료): ");
            int number = int.Parse(Console.ReadLine());
            if (number == 0)
            {
                break;
            }
            monsters[number - 1].Die();
        }

        Console.WriteLine($"남은 몬스터: {Monster.AliveCount}마리");
    }
}
```

- 살아 있는지는 몬스터마다 다르므로 인스턴스 프로퍼티 `IsAlive`, 살아 있는 수는 모두가 함께 보는 값이므로 정적 프로퍼티 `AliveCount`입니다.
- `Die()`는 인스턴스 메서드라 자기 `IsAlive`와 정적인 `AliveCount`를 모두 쓸 수 있습니다.
- 두 번째로 고블린을 고르면 `IsAlive`가 이미 `false`라 `return`으로 끝나고 수가 줄지 않습니다.

</details>

#### 7. 두 클래스가 함께 쓰는 점수

`GameManager.Instance`로 하나뿐인 점수 관리 객체를 만드세요. `Player`의 `DefeatSlime()`은 10점, `Quest`의 `Complete()`는 50점을 `GameManager.Instance`에 더합니다. 처치한 슬라임 수와 완료한 퀘스트 수를 입력받아 그만큼 호출한 뒤 최종 점수를 출력합니다.

**입력 예**

```text
3
1
```

**출력 예**

```text
처치한 슬라임 수: 3
완료한 퀘스트 수: 1
최종 점수: 80
```

<details><summary>정답</summary>

```csharp
using System;

class GameManager
{
    public static GameManager Instance { get; } = new GameManager();

    public int Score { get; private set; }

    private GameManager()
    {
    }

    public void AddScore(int amount)
    {
        Score += amount;
    }
}

class Player
{
    public void DefeatSlime()
    {
        GameManager.Instance.AddScore(10);
    }
}

class Quest
{
    public void Complete()
    {
        GameManager.Instance.AddScore(50);
    }
}

class Program
{
    static void Main()
    {
        Console.Write("처치한 슬라임 수: ");
        int slimes = int.Parse(Console.ReadLine());
        Console.Write("완료한 퀘스트 수: ");
        int quests = int.Parse(Console.ReadLine());

        Player player = new Player();
        for (int i = 0; i < slimes; i++)
        {
            player.DefeatSlime();
        }

        Quest quest = new Quest();
        for (int i = 0; i < quests; i++)
        {
            quest.Complete();
        }

        Console.WriteLine($"최종 점수: {GameManager.Instance.Score}");
    }
}
```

- `Player`와 `Quest`는 `GameManager` 객체를 따로 받지 않았지만 `GameManager.Instance`로 같은 객체에 점수를 더합니다. 3 × 10 + 1 × 50 = 80입니다.
- 생성자가 `private`이라 바깥에서 `new GameManager()`로 두 번째 객체를 만들 수 없습니다.

</details>

#### 8. 모두 static인 Player 고치기

11-12의 `Player`처럼 `Name`, `Hp`, `TakeDamage(int damage)`, `ShowStatus()`가 모두 `static`인 클래스는 플레이어를 한 명밖에 다룰 수 없습니다. `Player`를 인스턴스 멤버로 바꿔 Hp 100인 Kim과 Hp 80인 Lee를 따로 만드세요. 두 사람이 받은 피해를 차례로 입력받아 각자의 상태를 출력하고, 만든 플레이어 수도 출력합니다. 플레이어 수만 정적 프로퍼티로 둡니다.

**입력 예**

```text
30
15
```

**출력 예**

```text
Kim 피해: 30
Lee 피해: 15
Kim: Hp 70
Lee: Hp 65
플레이어 수: 2
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public static int Count { get; private set; }

    public string Name { get; set; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
        Count++;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
    }

    public void ShowStatus()
    {
        Console.WriteLine($"{Name}: Hp {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Player kim = new Player("Kim", 100);
        Player lee = new Player("Lee", 80);

        Console.Write("Kim 피해: ");
        kim.TakeDamage(int.Parse(Console.ReadLine()));
        Console.Write("Lee 피해: ");
        lee.TakeDamage(int.Parse(Console.ReadLine()));

        kim.ShowStatus();
        lee.ShowStatus();
        Console.WriteLine($"플레이어 수: {Player.Count}");
    }
}
```

- `Name`, `Hp`, `TakeDamage`, `ShowStatus`에서 `static`을 빼서 객체마다 따로 갖게 했습니다. 처음 값은 생성자에서 넣습니다.
- `Player.Name = "Kim";` 대신 `new Player("Kim", 100)`으로 객체를 만들고, `kim.TakeDamage(...)`처럼 객체 변수로 부릅니다.
- 플레이어 수는 모든 플레이어가 함께 보는 값이므로 `static`으로 남겼습니다.

</details>

### 어려움

#### 9. 스테이지 통계

슬라임(Hp 30), 고블린(Hp 50), 오크(Hp 80)가 나오는 스테이지를 만드세요. 한 줄에 "몬스터 번호 피해"를 입력받아 공격하고, `0`이 들어오면 통계를 출력합니다.

- `Monster`의 인스턴스 메서드 `TakeDamage(int damage)`가 Hp를 줄입니다. Hp는 0 아래로 내려가지 않고, 실제로 줄어든 만큼만 준 피해로 셉니다.
- Hp가 0이 되면 처치 메시지를 출력합니다. 이미 Hp가 0인 몬스터는 공격해도 아무것도 바뀌지 않습니다.
- 등장한 몬스터 수, 쓰러뜨린 몬스터 수, 준 피해 합계는 `private set`인 정적 프로퍼티에 모으고, 정적 메서드 `PrintReport()`로 출력합니다.

**입력 예**

```text
1 20
1 20
1 5
2 45
3 30
0
```

**출력 예**

```text
번호와 피해(0은 종료): 1 20
슬라임에게 20 피해, 남은 Hp 10
번호와 피해(0은 종료): 1 20
슬라임에게 10 피해, 남은 Hp 0
슬라임 처치!
번호와 피해(0은 종료): 1 5
슬라임: 이미 쓰러졌습니다.
번호와 피해(0은 종료): 2 45
고블린에게 45 피해, 남은 Hp 5
번호와 피해(0은 종료): 3 30
오크에게 30 피해, 남은 Hp 50
번호와 피해(0은 종료): 0
=== 스테이지 통계 ===
등장한 몬스터: 3마리
쓰러뜨린 몬스터: 1마리
준 피해 합계: 105
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public static int SpawnCount { get; private set; }
    public static int DefeatCount { get; private set; }
    public static int TotalDamage { get; private set; }

    public string Name { get; set; }
    public int Hp { get; private set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
        SpawnCount++;
    }

    public void TakeDamage(int damage)
    {
        if (Hp == 0)
        {
            Console.WriteLine($"{Name}: 이미 쓰러졌습니다.");
            return;
        }

        int dealt = Math.Min(damage, Hp);
        Hp -= dealt;
        TotalDamage += dealt;
        Console.WriteLine($"{Name}에게 {dealt} 피해, 남은 Hp {Hp}");

        if (Hp == 0)
        {
            DefeatCount++;
            Console.WriteLine($"{Name} 처치!");
        }
    }

    public static void PrintReport()
    {
        Console.WriteLine("=== 스테이지 통계 ===");
        Console.WriteLine($"등장한 몬스터: {SpawnCount}마리");
        Console.WriteLine($"쓰러뜨린 몬스터: {DefeatCount}마리");
        Console.WriteLine($"준 피해 합계: {TotalDamage}");
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters = new Monster[3];
        monsters[0] = new Monster("슬라임", 30);
        monsters[1] = new Monster("고블린", 50);
        monsters[2] = new Monster("오크", 80);

        while (true)
        {
            Console.Write("번호와 피해(0은 종료): ");
            string line = Console.ReadLine();
            if (line == "0")
            {
                break;
            }

            string[] parts = line.Split(' ');
            int number = int.Parse(parts[0]);
            int damage = int.Parse(parts[1]);
            monsters[number - 1].TakeDamage(damage);
        }

        Monster.PrintReport();
    }
}
```

- `Math.Min(damage, Hp)`로 실제로 줄어들 양을 구합니다. 두 번째 공격은 20을 입력했지만 남은 Hp가 10이라 10만 셉니다. 합계는 20 + 10 + 45 + 30 = 105입니다.
- 통계 세 개는 몬스터 한 마리가 아니라 스테이지 전체의 값이므로 정적 프로퍼티입니다. 인스턴스 메서드 `TakeDamage`가 정적 프로퍼티를 고치는 것은 허용됩니다.
- `PrintReport`는 정적 멤버만 쓰므로 정적 메서드로 만들고 `Monster.PrintReport()`로 부릅니다.

</details>

#### 10. 유틸 클래스로 정리하기

다음 프로그램은 같은 입력 검사 반복문을 세 번 적었고, Hp를 범위 안에 맞추는 `if`도 두 번 적었습니다. 정적 클래스 `InputHelper`의 `ReadInt(prompt, min, max)`와 정적 클래스 `GameMath`의 `Clamp(value, min, max)`를 만들어 `Main`을 짧게 고치세요. 출력은 고치기 전과 같아야 합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int level;
        while (true)
        {
            Console.Write("레벨(1-99): ");
            string text = Console.ReadLine();
            if (int.TryParse(text, out level) && level >= 1 && level <= 99)
            {
                break;
            }
            Console.WriteLine("다시 입력하세요.");
        }

        int potions;
        while (true)
        {
            Console.Write("포션(0-10): ");
            string text = Console.ReadLine();
            if (int.TryParse(text, out potions) && potions >= 0 && potions <= 10)
            {
                break;
            }
            Console.WriteLine("다시 입력하세요.");
        }

        int damage;
        while (true)
        {
            Console.Write("받은 피해(0-999): ");
            string text = Console.ReadLine();
            if (int.TryParse(text, out damage) && damage >= 0 && damage <= 999)
            {
                break;
            }
            Console.WriteLine("다시 입력하세요.");
        }

        int maxHp = 50 + level * 10;
        int hp = maxHp - damage;
        if (hp < 0)
        {
            hp = 0;
        }
        hp = hp + potions * 30;
        if (hp > maxHp)
        {
            hp = maxHp;
        }

        Console.WriteLine($"최대 Hp {maxHp}, 현재 Hp {hp}");
    }
}
```

**입력 예**

```text
abc
5
15
3
200
```

**출력 예**

```text
레벨(1-99): abc
다시 입력하세요.
레벨(1-99): 5
포션(0-10): 15
다시 입력하세요.
포션(0-10): 3
받은 피해(0-999): 200
최대 Hp 100, 현재 Hp 90
```

<details><summary>정답</summary>

```csharp
using System;

static class InputHelper
{
    public static int ReadInt(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();

            int number;
            if (int.TryParse(text, out number) && number >= min && number <= max)
            {
                return number;
            }
            Console.WriteLine("다시 입력하세요.");
        }
    }
}

static class GameMath
{
    public static int Clamp(int value, int min, int max)
    {
        if (value < min)
        {
            return min;
        }
        if (value > max)
        {
            return max;
        }
        return value;
    }
}

class Program
{
    static void Main()
    {
        int level = InputHelper.ReadInt("레벨(1-99): ", 1, 99);
        int potions = InputHelper.ReadInt("포션(0-10): ", 0, 10);
        int damage = InputHelper.ReadInt("받은 피해(0-999): ", 0, 999);

        int maxHp = 50 + level * 10;
        int hp = GameMath.Clamp(maxHp - damage, 0, maxHp);
        hp = GameMath.Clamp(hp + potions * 30, 0, maxHp);

        Console.WriteLine($"최대 Hp {maxHp}, 현재 Hp {hp}");
    }
}
```

- 세 반복문은 질문 문구와 범위만 달랐으므로 그 셋을 매개변수로 받는 `ReadInt` 하나로 합쳤습니다. 조건을 통과하면 `break` 대신 `return number;`로 값을 돌려줍니다.
- Hp를 맞추던 두 `if`는 하한만 쓰는지 상한만 쓰는지가 달랐을 뿐이므로 `Clamp(값, 0, maxHp)` 두 번으로 바꿨습니다.
- 두 클래스 모두 기억할 값 없이 매개변수만으로 일하므로 정적 클래스가 알맞습니다. 레벨 5면 최대 Hp 100, 100 - 200은 0으로 맞춰지고, 포션 3개로 90을 회복해 90이 됩니다.

</details>

---

[<< 이전 문서](./10-property.md) / [다음 문서 >>](./12-inheritance.md)

[상위 문서로 돌아가기](./README.md)
