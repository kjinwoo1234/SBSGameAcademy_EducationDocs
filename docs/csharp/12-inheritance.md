# Chapter 12 상속

## 학습 목표

- 상속으로 여러 클래스의 공통 멤버를 기반 클래스 하나에 모을 수 있다.
- 파생 클래스에 그 클래스에만 필요한 필드, 프로퍼티, 메서드를 추가할 수 있다.
- 파생 객체를 만들 때 생성자가 불리는 순서를 설명하고, `base(...)`로 기반 생성자에 값을 넘길 수 있다.
- `private`, `protected`, `public`의 차이를 같은 클래스, 파생 클래스, 클래스 밖으로 나누어 설명할 수 있다.
- 여러 단계로 이어진 상속에서 멤버를 찾는 순서를 설명할 수 있다.
- 기반 타입 변수와 기반 타입 배열에 파생 객체를 담고, 그 변수로 쓸 수 있는 멤버를 구분할 수 있다.
- "A는 B다"가 맞는 관계와 "A는 B를 가진다"가 맞는 관계를 구분해 상속과 필드 중 하나를 고를 수 있다.

## 본문

### 12-1 중복되는 클래스

RPG에는 용사와 몬스터가 나옵니다. 둘 다 이름, 체력, 최대 체력, 공격력, 방어력이 있고, 공격을 받으면 체력이 줄고, 체력이 0이 되면 쓰러집니다. 지금까지 배운 방법으로 만들면 `Player`와 `Monster` 두 클래스에 같은 멤버를 각각 적어야 합니다.

```csharp
using System;

class Player
{
    public string Name { get; set; } = "";
    public int Hp { get; set; }
    public int MaxHp { get; set; }
    public int Atk { get; set; }
    public int Def { get; set; }

    public bool IsAlive
    {
        get { return Hp > 0; }
    }

    public void TakeDamage(int amount)
    {
        int damage = amount - Def;
        if (damage < 1)
        {
            damage = 1;
        }
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        Console.WriteLine($"{Name}: {damage} 피해, HP {Hp}/{MaxHp}");
    }
}

class Monster
{
    public string Name { get; set; } = "";
    public int Hp { get; set; }
    public int MaxHp { get; set; }
    public int Atk { get; set; }
    public int Def { get; set; }

    public bool IsAlive
    {
        get { return Hp > 0; }
    }

    public void TakeDamage(int amount)
    {
        int damage = amount - Def;
        if (damage < 1)
        {
            damage = 1;
        }
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        Console.WriteLine($"{Name}: {damage} 피해, HP {Hp}/{MaxHp}");
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player { Name = "용사", Hp = 100, MaxHp = 100, Atk = 15, Def = 5 };
        Monster slime = new Monster { Name = "슬라임", Hp = 20, MaxHp = 20, Atk = 5, Def = 1 };

        slime.TakeDamage(hero.Atk);
        hero.TakeDamage(slime.Atk);
        slime.TakeDamage(hero.Atk);

        Console.WriteLine($"용사 생존: {hero.IsAlive}");
        Console.WriteLine($"슬라임 생존: {slime.IsAlive}");
    }
}
```

**실행 결과**

```text
슬라임: 14 피해, HP 6/20
용사: 1 피해, HP 99/100
슬라임: 14 피해, HP 0/20
용사 생존: True
슬라임 생존: False
```

- 슬라임은 용사의 공격력 15에서 자기 방어력 1을 뺀 14의 피해를 입습니다.
- 용사는 슬라임의 공격력 5에서 방어력 5를 빼면 0이지만, `TakeDamage`가 최소 피해를 1로 정해 두었으므로 1의 피해를 입습니다.
- 두 번째 공격에서 슬라임의 체력은 6에서 14를 빼 음수가 되지만, 0으로 맞춰지고 `IsAlive`가 `False`가 됩니다.

프로그램은 잘 동작합니다. 문제는 두 클래스를 나란히 놓으면 보입니다.

| 멤버 | `Player` | `Monster` |
|---|---|---|
| `Name`, `Hp`, `MaxHp`, `Atk`, `Def` | 있음 | 똑같이 있음 |
| `IsAlive` | 있음 | 똑같이 있음 |
| `TakeDamage` | 있음 | 한 글자도 다르지 않게 있음 |

같은 코드가 두 번 적혀 있으면 고칠 때도 두 번 고쳐야 합니다. 최소 피해를 1에서 2로 바꾸기로 했다면 `Player`의 `TakeDamage`와 `Monster`의 `TakeDamage`를 모두 찾아 고쳐야 합니다. 한쪽만 고치면 용사와 몬스터가 서로 다른 규칙으로 싸우는데, 빌드 오류도 나지 않아 알아채기 어렵습니다. 나중에 NPC나 소환수처럼 체력이 있는 것이 늘어날수록 같은 코드도, 고칠 곳도 늘어납니다.

공통 부분을 한 곳에만 적고, 각 클래스는 그것을 물려받아 쓰게 하는 방법이 상속입니다.

### 12-2 상속 문법

**상속**은 이미 있는 클래스의 멤버를 새 클래스가 그대로 물려받게 하는 기능입니다. 멤버를 물려주는 클래스를 **기반 클래스**, 물려받는 클래스를 **파생 클래스**라고 합니다. 부모 클래스와 자식 클래스라고 부르기도 합니다.

파생 클래스는 클래스 이름 뒤에 `:`와 기반 클래스 이름을 적어 만듭니다.

```text
class 파생클래스 : 기반클래스
{
    파생 클래스에만 있는 멤버
}
```

용사와 몬스터의 공통 멤버를 `Character` 클래스에 모으고, `Player`와 `Monster`는 `Character`를 상속받게 합니다. 두 파생 클래스의 중괄호 안은 비어 있습니다.

```csharp
using System;

class Character
{
    public string Name { get; set; } = "";
    public int Hp { get; set; }
    public int MaxHp { get; set; }
    public int Atk { get; set; }
    public int Def { get; set; }

    public bool IsAlive
    {
        get { return Hp > 0; }
    }

    public void TakeDamage(int amount)
    {
        int damage = amount - Def;
        if (damage < 1)
        {
            damage = 1;
        }
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        Console.WriteLine($"{Name}: {damage} 피해, HP {Hp}/{MaxHp}");
    }
}

class Player : Character
{
}

class Monster : Character
{
}

class Program
{
    static void Main()
    {
        Player hero = new Player { Name = "용사", Hp = 100, MaxHp = 100, Atk = 15, Def = 5 };
        Monster slime = new Monster { Name = "슬라임", Hp = 20, MaxHp = 20, Atk = 5, Def = 1 };

        slime.TakeDamage(hero.Atk);
        hero.TakeDamage(slime.Atk);
        slime.TakeDamage(hero.Atk);

        Console.WriteLine($"용사 생존: {hero.IsAlive}");
        Console.WriteLine($"슬라임 생존: {slime.IsAlive}");
    }
}
```

**실행 결과**

```text
슬라임: 14 피해, HP 6/20
용사: 1 피해, HP 99/100
슬라임: 14 피해, HP 0/20
용사 생존: True
슬라임 생존: False
```

- 결과가 12-1과 한 줄도 다르지 않습니다. `Main`도 그대로입니다.
- `Monster` 클래스에는 `TakeDamage`를 적은 적이 없는데 `slime.TakeDamage(hero.Atk)`가 동작합니다. `Monster`가 `Character`의 `TakeDamage`를 물려받았기 때문입니다.
- 객체 이니셜라이저의 `Name`, `Hp`, `Atk` 같은 프로퍼티도 모두 `Character`에서 물려받은 것입니다.
- 이제 최소 피해 규칙을 바꾸려면 `Character`의 `TakeDamage` 한 곳만 고치면 되고, 용사와 몬스터에 똑같이 적용됩니다.

두 클래스의 관계를 그림으로 그리면 다음과 같습니다. 화살표는 파생 클래스에서 기반 클래스 쪽을 가리키게 그리는 것이 보통입니다.

```text
              ┌─────────────────────────┐
              │        Character        │  기반 클래스
              │ Name Hp MaxHp Atk Def   │
              │ IsAlive  TakeDamage()   │
              └─────────────────────────┘
                   ▲               ▲
                   │               │
          ┌────────┴──┐       ┌────┴───────┐
          │  Player   │       │  Monster   │  파생 클래스
          └───────────┘       └────────────┘
```

`new Player { ... }`로 만든 객체 안에는 `Character`에 적힌 멤버가 모두 들어 있습니다. 코드는 한 번만 적었지만, `Player` 객체와 `Monster` 객체는 각자 자기 `Name`, `Hp` 값을 따로 가집니다. 용사가 피해를 입어도 슬라임의 `Hp`는 바뀌지 않습니다.

### 12-3 파생 클래스에 멤버 추가하기

파생 클래스의 중괄호 안에는 그 클래스에만 필요한 멤버를 적습니다. 용사는 포션을 가지고 다니며 마실 수 있고, 몬스터는 쓰러뜨렸을 때 줄 보상 골드가 있습니다. 이런 멤버는 `Character`가 아니라 각 파생 클래스에 둡니다.

```csharp
using System;

class Character
{
    public string Name { get; set; } = "";
    public int Hp { get; set; }
    public int MaxHp { get; set; }
    public int Atk { get; set; }
    public int Def { get; set; }

    public bool IsAlive
    {
        get { return Hp > 0; }
    }

    public void TakeDamage(int amount)
    {
        int damage = amount - Def;
        if (damage < 1)
        {
            damage = 1;
        }
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        Console.WriteLine($"{Name}: {damage} 피해, HP {Hp}/{MaxHp}");
    }
}

class Player : Character
{
    public int Potions { get; set; }

    public void UsePotion()
    {
        if (Potions == 0)
        {
            Console.WriteLine("포션이 없습니다.");
            return;
        }
        Potions--;
        Hp += 30;
        if (Hp > MaxHp)
        {
            Hp = MaxHp;
        }
        Console.WriteLine($"{Name}: 포션 사용, HP {Hp}/{MaxHp}, 남은 포션 {Potions}");
    }
}

class Monster : Character
{
    public int RewardGold { get; set; }
}

class Program
{
    static void Main()
    {
        Player hero = new Player { Name = "용사", Hp = 100, MaxHp = 100, Atk = 15, Def = 5, Potions = 1 };
        Monster orc = new Monster { Name = "오크", Hp = 80, MaxHp = 80, Atk = 45, Def = 5, RewardGold = 40 };

        hero.TakeDamage(orc.Atk);
        hero.UsePotion();
        hero.UsePotion();

        Console.WriteLine($"{orc.Name}을(를) 쓰러뜨리면 {orc.RewardGold} 골드를 받습니다.");
    }
}
```

**실행 결과**

```text
용사: 40 피해, HP 60/100
용사: 포션 사용, HP 90/100, 남은 포션 0
포션이 없습니다.
오크을(를) 쓰러뜨리면 40 골드를 받습니다.
```

- `hero`는 `Character`에서 물려받은 `TakeDamage`와 `Player`에 추가한 `UsePotion`을 모두 쓸 수 있습니다.
- `UsePotion` 안에서 `Hp`, `MaxHp`, `Name`을 그냥 이름으로 씁니다. 물려받은 멤버는 파생 클래스 안에서 자기 멤버처럼 쓸 수 있습니다.
- 포션이 1개뿐이므로 두 번째 `UsePotion`은 "포션이 없습니다."를 출력하고 끝납니다.
- `orc`의 `RewardGold`는 `Monster`에만 있는 프로퍼티입니다.

멤버가 어느 클래스에 있는지 정리하면 다음과 같습니다.

| 멤버 | `Character` 객체 | `Player` 객체 | `Monster` 객체 |
|---|---|---|---|
| `Name`, `Hp`, `MaxHp`, `Atk`, `Def`, `IsAlive`, `TakeDamage` | 있음 | 있음 | 있음 |
| `Potions`, `UsePotion` | 없음 | 있음 | 없음 |
| `RewardGold` | 없음 | 없음 | 있음 |

상속은 한 방향으로만 물려줍니다. 파생 클래스는 기반 클래스의 멤버를 받지만, 기반 클래스는 파생 클래스에 추가한 멤버를 받지 않습니다. `Character` 객체로 포션을 쓰려고 하면 빌드 오류가 납니다.

```csharp
using System;

class Character
{
    public string Name { get; set; } = "";
    public int Hp { get; set; }
}

class Player : Character
{
    public int Potions { get; set; }

    public void UsePotion()
    {
        Potions--;
        Hp += 30;
    }
}

class Program
{
    static void Main()
    {
        Character villager = new Character { Name = "마을 사람", Hp = 50 };
        villager.UsePotion();
        Console.WriteLine(villager.Potions);
    }
}
```

**빌드 오류**

```text
Program.cs(25,18): error CS1061: 'Character'에는 'UsePotion'에 대한 정의가 포함되어 있지 않고, 'Character' 형식의 첫 번째 인수를 허용하는 액세스 가능한 확장 메서드 'UsePotion'이(가) 없습니다. using 지시문 또는 어셈블리 참조가 있는지 확인하세요.
Program.cs(26,36): error CS1061: 'Character'에는 'Potions'에 대한 정의가 포함되어 있지 않고, 'Character' 형식의 첫 번째 인수를 허용하는 액세스 가능한 확장 메서드 'Potions'이(가) 없습니다. using 지시문 또는 어셈블리 참조가 있는지 확인하세요.
```

- CS1061은 "그 타입에 그런 이름의 멤버가 없다"는 오류입니다. 메시지의 뒷부분인 확장 메서드 이야기는 이 과정에서 쓰지 않는 기능이므로 앞부분만 읽으면 됩니다.
- `UsePotion`과 `Potions`는 `Player`에만 있으므로 `Character` 객체에는 없습니다.

어떤 멤버를 기반 클래스에 두고 어떤 멤버를 파생 클래스에 둘지는 "모든 파생 클래스에 필요한가"로 정합니다. 모두에게 필요하면 기반 클래스, 일부에게만 필요하면 그 파생 클래스에 둡니다.

### 12-4 생성자 호출 순서

파생 객체 안에는 기반 클래스의 멤버와 파생 클래스의 멤버가 함께 들어 있습니다. 그래서 파생 객체를 만들 때는 기반 클래스의 생성자와 파생 클래스의 생성자가 모두 실행됩니다. 순서는 항상 **기반 클래스의 생성자가 먼저**입니다.

세 단계로 이어진 클래스에서 각 생성자가 언제 실행되는지 출력해 봅니다. `Slime`은 `Monster`를 상속받고, `Monster`는 `Character`를 상속받습니다.

```csharp
using System;

class Character
{
    public Character()
    {
        Console.WriteLine("1. Character 생성자");
    }
}

class Monster : Character
{
    public Monster()
    {
        Console.WriteLine("2. Monster 생성자");
    }
}

class Slime : Monster
{
    public Slime()
    {
        Console.WriteLine("3. Slime 생성자");
    }
}

class Program
{
    static void Main()
    {
        Console.WriteLine("new Slime() 시작");
        Slime slime = new Slime();
        Console.WriteLine("new Slime() 끝");
    }
}
```

**실행 결과**

```text
new Slime() 시작
1. Character 생성자
2. Monster 생성자
3. Slime 생성자
new Slime() 끝
```

- `Main`은 `Slime`의 생성자만 불렀는데 세 생성자가 모두 실행되었습니다.
- 출력 순서는 가장 위의 기반 클래스인 `Character`부터 `Slime`까지 내려오는 순서입니다.

실제로 일어나는 일은 다음과 같습니다.

```text
new Slime()
 └▶ Slime() 호출 ─ 본문을 실행하기 전에 기반 생성자부터 부름
     └▶ Monster() 호출 ─ 본문을 실행하기 전에 기반 생성자부터 부름
         └▶ Character() 호출 ─ 본문 실행: "1. Character 생성자"
     Monster() 본문 실행: "2. Monster 생성자"
 Slime() 본문 실행: "3. Slime 생성자"
```

호출은 `Slime`에서 시작하지만, 각 생성자는 자기 본문을 실행하기 전에 기반 클래스의 생성자를 먼저 부릅니다. 그래서 본문은 `Character`부터 실행됩니다.

기반 클래스가 먼저 준비되어야 하는 이유는 파생 클래스가 기반 클래스의 멤버를 쓰기 때문입니다. 건물을 지을 때 1층을 먼저 지어야 그 위에 2층을 올릴 수 있는 것과 같습니다. `Slime`의 생성자 본문이 실행되는 순간에는 `Character`와 `Monster` 부분이 이미 준비되어 있으므로, `Slime` 생성자 안에서 물려받은 멤버를 안심하고 쓸 수 있습니다.

### 12-5 `base(...)`로 기반 생성자에 값 넘기기

지금까지 `Character`의 값은 객체 이니셜라이저로 넣었습니다. 객체 이니셜라이저는 편하지만, `Atk`를 빠뜨려도 빌드 오류가 나지 않고, 모든 프로퍼티가 `public set`이라 밖에서 아무 때나 체력을 바꿀 수 있습니다. 그래서 `Character`도 Chapter 09처럼 생성자로 값을 받고, 프로퍼티는 `private set`으로 막습니다.

```text
public Character(string name, int hp, int atk, int def)
```

이 생성자 하나만 있는 `Character`를 상속받으면, 파생 클래스를 지금까지처럼 적었을 때 빌드 오류가 납니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        Atk = atk;
        Def = def;
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }
}

class Program
{
    static void Main()
    {
        Monster slime = new Monster();
        Console.WriteLine(slime.Name);
    }
}
```

**빌드 오류**

```text
Program.cs(19,7): error CS7036: 'Character.Character(string, int, int, int)'의 필수 매개 변수 'name'에 해당하는 인수가 없습니다.
```

- 오류 위치 19번 줄은 `class Monster : Character`입니다.
- `Monster`에 생성자를 적지 않았으므로 컴파일러가 기본 생성자 `public Monster()`를 대신 만들어 줍니다. 파생 클래스의 생성자는 본문보다 먼저 `Character`의 생성자를 부르는데, 아무 인자 없이 부릅니다.
- `Character`에는 인자 없이 부를 수 있는 생성자가 없습니다. 이름, 체력, 공격력, 방어력을 받는 생성자뿐이므로 "필수 매개 변수 `name`에 해당하는 인수가 없다"는 오류가 납니다.

기반 생성자에 넘길 값은 파생 클래스의 생성자 뒤에 `: base(인자들)`을 붙여 적습니다. **`base`**는 기반 클래스를 가리키는 키워드이고, `base(...)`는 "본문을 실행하기 전에 기반 클래스의 생성자를 이 인자로 불러라"는 뜻입니다.

```text
public Monster(string name, int hp, int atk, int def, int rewardGold) : base(name, hp, atk, def)
{
    RewardGold = rewardGold;
}
```

`Monster`의 생성자는 다섯 값을 받아서 앞의 네 값은 `base(...)`로 `Character`에 넘기고, 남은 `rewardGold`만 자기 프로퍼티에 넣습니다. 받은 값을 그대로 기반 생성자로 넘겨주므로 이런 생성자를 흔히 값을 통과시킨다고 말합니다.

슬라임처럼 이름과 능력치가 정해진 몬스터는 생성자가 값을 받을 필요가 없습니다. `base(...)`에 고정된 값을 직접 적으면 `new Slime()`만으로 슬라임이 만들어집니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        Atk = atk;
        Def = def;
        Console.WriteLine($"Character 생성자: {Name} HP {Hp} 공격 {Atk} 방어 {Def}");
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold) : base(name, hp, atk, def)
    {
        RewardGold = rewardGold;
        Console.WriteLine($"Monster 생성자: 보상 {RewardGold} 골드");
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 20, 5, 1, 10)
    {
        Console.WriteLine("Slime 생성자");
    }
}

class Program
{
    static void Main()
    {
        Monster orc = new Monster("오크", 80, 15, 5, 40);
        Console.WriteLine();
        Slime slime = new Slime();
        Console.WriteLine();
        Console.WriteLine($"{slime.Name}: HP {slime.Hp}, 보상 {slime.RewardGold} 골드");
    }
}
```

**실행 결과**

```text
Character 생성자: 오크 HP 80 공격 15 방어 5
Monster 생성자: 보상 40 골드

Character 생성자: 슬라임 HP 20 공격 5 방어 1
Monster 생성자: 보상 10 골드
Slime 생성자

슬라임: HP 20, 보상 10 골드
```

- `new Monster("오크", 80, 15, 5, 40)`에서 앞의 네 값은 `base(name, hp, atk, def)`를 거쳐 `Character` 생성자에 도착합니다. `Character` 생성자가 먼저 출력하고, 그다음 `Monster` 생성자가 출력합니다.
- `new Slime()`에는 인자가 하나도 없지만, `Slime`의 `base("슬라임", 20, 5, 1, 10)`이 `Monster`에 값을 넘기고, `Monster`가 그중 네 값을 다시 `Character`에 넘깁니다.
- `slime.Name`이 `슬라임`인 것은 `Slime` 생성자에 적힌 고정 값이 두 단계를 거쳐 `Character`의 `Name`에 들어갔기 때문입니다.

`new Slime()`의 값이 전달되는 길을 그리면 다음과 같습니다.

```text
new Slime()
 └▶ Slime() : base("슬라임", 20, 5, 1, 10)
     └▶ Monster("슬라임", 20, 5, 1, 10) : base("슬라임", 20, 5, 1)
         └▶ Character("슬라임", 20, 5, 1)   Name, Hp, Atk, Def 저장
         Monster 본문: RewardGold = 10
     Slime 본문
```

`base(...)` 안에는 파생 생성자의 매개변수나 리터럴을 적을 수 있습니다. 기반 클래스에 생성자가 여러 개라면 `base(...)`에 넘긴 인자의 개수와 타입에 맞는 생성자가 불립니다. 생성자 오버로딩에서 인자에 맞는 생성자가 골라지는 것과 같은 규칙입니다.

### 12-6 `private`은 물려받아도 못 쓴다

파생 객체 안에는 기반 클래스의 모든 필드가 들어 있습니다. 하지만 `private` 멤버는 그 멤버를 선언한 클래스 안에서만 쓸 수 있습니다. 파생 클래스도 "선언한 클래스"가 아니므로 기반 클래스의 `private` 멤버를 이름으로 쓸 수 없습니다.

`Character`가 체력을 `private` 필드 `hp`에 담고, 읽기만 되는 프로퍼티 `Hp`로 공개한다고 합시다. 슬라임이 체력을 조금씩 회복하도록 `Slime`에 `Regenerate` 메서드를 만들고 `hp`를 바꾸려 하면 빌드 오류가 납니다.

```csharp
using System;

class Character
{
    private int hp;

    public int Hp
    {
        get { return hp; }
    }

    public Character(int hp)
    {
        this.hp = hp;
    }
}

class Slime : Character
{
    public Slime() : base(20)
    {
    }

    public void Regenerate()
    {
        hp += 2;
    }
}

class Program
{
    static void Main()
    {
        Slime slime = new Slime();
        slime.Regenerate();
        Console.WriteLine(slime.Hp);
    }
}
```

**빌드 오류**

```text
Program.cs(26,9): error CS0122: '보호 수준 때문에 'Character.hp'에 액세스할 수 없습니다.
```

- 26번 줄은 `Slime`의 `hp += 2;`입니다.
- **보호 수준**은 접근 제한자를 말합니다. `hp`는 `private`이므로 `Character` 밖에서는 쓸 수 없고, `Slime`도 `Character` 밖입니다.

이름으로 쓸 수 없다고 해서 값이 없는 것은 아닙니다. `Slime` 객체 안에도 `hp` 칸이 있고, `Character` 생성자가 넣은 20이 들어 있습니다. `Character`가 공개한 `public` 프로퍼티 `Hp`를 거치면 그 값을 읽을 수 있습니다.

```csharp
using System;

class Character
{
    private int hp;

    public int Hp
    {
        get { return hp; }
    }

    public Character(int hp)
    {
        this.hp = hp;
    }
}

class Slime : Character
{
    public Slime() : base(20)
    {
    }

    public void PrintHp()
    {
        Console.WriteLine($"슬라임의 HP: {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Slime slime = new Slime();
        slime.PrintHp();
        Console.WriteLine($"밖에서 읽은 HP: {slime.Hp}");
    }
}
```

**실행 결과**

```text
슬라임의 HP: 20
밖에서 읽은 HP: 20
```

- `Slime`의 `PrintHp`는 `hp` 대신 `Hp`를 읽어 20을 출력합니다. `Hp`는 `public`이므로 파생 클래스에서도, `Main`에서도 쓸 수 있습니다.
- `Hp`의 `get`은 `Character` 안에 있는 코드이므로 `private` 필드 `hp`를 읽을 수 있습니다. 파생 클래스는 기반 클래스가 열어 둔 문으로만 `private` 값에 닿습니다.

```text
Slime 객체
┌─────────────────────────────┐
│ Character 부분              │
│   hp = 20      (private)    │ ← Slime의 코드가 이름으로 못 씀
│   Hp  get                   │ ← 누구나 읽을 수 있음
├─────────────────────────────┤
│ Slime 부분                  │
│   PrintHp()                 │
└─────────────────────────────┘
```

`{ get; private set; }`으로 만든 자동 구현 프로퍼티도 같습니다. `set`이 `private`이면 파생 클래스에서 그 프로퍼티에 값을 대입할 수 없고, 이때는 CS0272 오류가 납니다.

### 12-7 `protected`

`private`은 너무 닫혀 있고 `public`은 너무 열려 있을 때가 있습니다. 슬라임의 회복처럼 파생 클래스는 체력을 바꿀 수 있어야 하지만, `Main` 같은 클래스 밖의 코드가 체력을 999로 바꾸는 것은 막고 싶습니다.

**`protected`**는 선언한 클래스와 그 클래스의 파생 클래스에서만 쓸 수 있게 하는 접근 제한자입니다. 프로퍼티의 `set`에만 붙여 `public int Hp { get; protected set; }`처럼 쓰면, 읽기는 어디서나 되고 쓰기는 `Character`와 파생 클래스에서만 됩니다. 메서드에 붙이면 파생 클래스만 부를 수 있는 도우미 메서드가 됩니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }
    public int MaxHp { get; private set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
        MaxHp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        PrintHp();
    }

    protected void PrintHp()
    {
        Console.WriteLine($"{Name} HP {Hp}/{MaxHp}");
    }
}

class Slime : Character
{
    public Slime() : base("슬라임", 20)
    {
    }

    public void Regenerate()
    {
        Hp += 5;
        if (Hp > MaxHp)
        {
            Hp = MaxHp;
        }
        PrintHp();
    }
}

class Program
{
    static void Main()
    {
        Slime slime = new Slime();
        slime.TakeDamage(8);
        slime.Regenerate();
        slime.Regenerate();
        Console.WriteLine($"밖에서 읽은 HP: {slime.Hp}");
    }
}
```

**실행 결과**

```text
슬라임 HP 12/20
슬라임 HP 17/20
슬라임 HP 20/20
밖에서 읽은 HP: 20
```

- `Slime`의 `Regenerate`가 `Hp += 5;`로 체력을 바꿀 수 있습니다. `Hp`의 `set`이 `protected`이고 `Slime`은 `Character`의 파생 클래스이기 때문입니다.
- 두 번째 회복에서는 17에 5를 더하면 22가 되지만, `MaxHp`인 20으로 맞춰집니다.
- `Regenerate`는 `Character`의 `protected` 메서드 `PrintHp`도 부를 수 있습니다.
- `Main`에서 `slime.Hp`를 읽는 것은 됩니다. `get`은 `public`입니다.

같은 `Character`와 `Slime`을 두고 `Main`에서 체력을 바꾸거나 `PrintHp`를 부르면 빌드 오류가 납니다.

```csharp
using System;

class Character
{
    public int Hp { get; protected set; }

    public Character(int hp)
    {
        Hp = hp;
    }

    protected void PrintHp()
    {
        Console.WriteLine($"HP {Hp}");
    }
}

class Slime : Character
{
    public Slime() : base(20)
    {
    }
}

class Program
{
    static void Main()
    {
        Slime slime = new Slime();
        slime.Hp = 999;
        slime.PrintHp();
    }
}
```

**빌드 오류**

```text
Program.cs(30,9): error CS0272: set 접근자에 액세스할 수 없으므로 'Character.Hp' 속성 또는 인덱서는 이 컨텍스트에서 사용할 수 없습니다.
Program.cs(31,15): error CS0122: '보호 수준 때문에 'Character.PrintHp()'에 액세스할 수 없습니다.
```

- CS0272는 프로퍼티의 `set`을 쓸 수 없는 곳에서 값을 대입했다는 오류입니다. `Program`은 `Character`의 파생 클래스가 아니므로 `protected set`을 쓸 수 없습니다. 메시지의 "속성"은 프로퍼티를 말합니다.
- CS0122는 12-6과 같은 오류입니다. `protected` 메서드도 클래스 밖에서는 보호 수준에 막힙니다.

세 접근 제한자를 어디서 쓸 수 있는지 표로 정리하면 다음과 같습니다.

| 접근 제한자 | 같은 클래스 | 파생 클래스 | 클래스 밖 |
|---|---|---|---|
| `private` | O | X | X |
| `protected` | O | O | X |
| `public` | O | O | O |

고르는 기준은 다음과 같습니다.

- 필드는 지금까지처럼 `private`으로 둡니다.
- 파생 클래스가 값을 바꿔야 하는 프로퍼티는 `{ get; protected set; }`으로 엽니다.
- 파생 클래스만 쓰는 도우미 메서드는 `protected`로 둡니다.
- 아무 데서나 써도 되는 것만 `public`으로 둡니다.

모든 것을 `protected`로 열어 두면 파생 클래스가 늘어날 때 어디서 값이 바뀌는지 찾기 어려워집니다. 꼭 필요한 것만 엽니다.

### 12-8 여러 단계 상속

파생 클래스도 다시 기반 클래스가 될 수 있습니다. `Character`에서 `Monster`를 파생하고, `Monster`에서 다시 `Goblin`을 파생하면 `Goblin`은 `Monster`의 멤버와 `Character`의 멤버를 모두 물려받습니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        Console.WriteLine($"{Name}: {damage} 피해, HP {Hp}");
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }

    public Monster(string name, int hp, int rewardGold) : base(name, hp)
    {
        RewardGold = rewardGold;
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 50, 25)
    {
    }

    public void Steal()
    {
        Console.WriteLine($"{Name}이(가) 골드를 훔쳤습니다! 쓰러뜨리면 {RewardGold} 골드를 되찾습니다.");
    }
}

class Program
{
    static void Main()
    {
        Goblin goblin = new Goblin();
        goblin.TakeDamage(12);
        Console.WriteLine($"보상: {goblin.RewardGold} 골드");
        goblin.Steal();
    }
}
```

**실행 결과**

```text
고블린: 12 피해, HP 38
보상: 25 골드
고블린이(가) 골드를 훔쳤습니다! 쓰러뜨리면 25 골드를 되찾습니다.
```

- `goblin.TakeDamage`는 두 단계 위의 `Character`에 있는 메서드입니다.
- `goblin.RewardGold`는 한 단계 위의 `Monster`에 있는 프로퍼티입니다.
- `Steal` 안에서 `Name`과 `RewardGold`를 함께 씁니다. 어느 단계에서 물려받았든 파생 클래스 안에서는 자기 멤버처럼 쓸 수 있습니다.

`goblin.TakeDamage(12)`를 만나면 컴파일러는 `Goblin`부터 위로 올라가며 `TakeDamage`를 찾습니다.

```text
Goblin     Steal()                         TakeDamage? 없음 → 위로
  │
Monster    RewardGold                      TakeDamage? 없음 → 위로
  │
Character  Name Hp TakeDamage()            TakeDamage? 있음 → 이것을 호출
```

| 멤버 | 찾은 클래스 |
|---|---|
| `Steal` | `Goblin` |
| `RewardGold` | `Monster` |
| `Name`, `Hp`, `TakeDamage` | `Character` |

끝까지 올라가도 없으면 12-3의 CS1061 오류가 납니다.

C#의 클래스는 기반 클래스를 **하나만** 가질 수 있습니다. 위로 올라가는 길이 한 줄이어야 멤버를 찾는 순서가 분명하기 때문입니다. 박쥐에게 `Monster`와 `Character`를 둘 다 기반 클래스로 주려고 하면 빌드 오류가 납니다.

```csharp
using System;

class Character
{
    public string Name { get; set; } = "";
}

class Monster
{
    public int RewardGold { get; set; }
}

class Bat : Monster, Character
{
}

class Program
{
    static void Main()
    {
        Bat bat = new Bat();
        Console.WriteLine(bat.RewardGold);
    }
}
```

**빌드 오류**

```text
Program.cs(13,22): error CS1721: 'Bat' 클래스는 기본 클래스('Monster', 'Character')를 여러 개 포함할 수 없습니다.
```

- 메시지의 "기본 클래스"는 기반 클래스와 같은 말입니다.
- 이 예제의 `Monster`는 `Character`를 상속받지 않습니다. 박쥐가 둘 다의 멤버를 가져야 한다면 `Monster : Character`, `Bat : Monster`처럼 한 줄로 잇습니다.

여러 종류의 기능을 한 클래스에 붙여야 할 때 쓰는 인터페이스는 Chapter 13에서 다룹니다.

### 12-9 기반 타입 변수에 파생 객체 담기

슬라임은 몬스터이고, 몬스터는 캐릭터입니다. 그래서 `Slime` 객체는 `Character` 타입 변수에 담을 수 있습니다.

```text
Character c = new Slime();
```

이때 변수 `c`의 타입은 `Character`이고, `c`가 가리키는 객체는 여전히 `Slime` 객체입니다. 변수의 타입은 그 변수로 **어떤 멤버를 쓸 수 있는지**를 정합니다. `c`로는 `Character`에 있는 멤버만 쓸 수 있습니다.

이 성질 덕분에 용사와 여러 몬스터를 `Character[]` 배열 하나에 함께 담고 반복문으로 처리할 수 있습니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }
    public int MaxHp { get; private set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
        MaxHp = hp;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP {Hp}/{MaxHp}");
    }
}

class Player : Character
{
    public int Potions { get; private set; }

    public Player(string name) : base(name, 100)
    {
        Potions = 2;
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }

    public Monster(string name, int hp, int rewardGold) : base(name, hp)
    {
        RewardGold = rewardGold;
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 20, 10)
    {
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 50, 25)
    {
    }
}

class Program
{
    static void Main()
    {
        Character c = new Slime();
        Console.WriteLine($"c에 담긴 객체의 이름: {c.Name}");
        Console.WriteLine();

        Character[] party = new Character[4];
        party[0] = new Player("용사");
        party[1] = new Slime();
        party[2] = new Goblin();
        party[3] = new Monster("오크", 80, 40);

        for (int i = 0; i < party.Length; i++)
        {
            party[i].PrintStatus();
        }
    }
}
```

**실행 결과**

```text
c에 담긴 객체의 이름: 슬라임

용사 HP 100/100
슬라임 HP 20/20
고블린 HP 50/50
오크 HP 80/80
```

- `c`는 `Character` 변수지만 담긴 객체는 `Slime` 생성자로 만든 슬라임이므로 이름이 `슬라임`입니다.
- `party` 배열의 요소 타입은 `Character`입니다. `Player`, `Slime`, `Goblin`, `Monster`가 모두 `Character`의 파생 클래스이므로 한 배열에 담깁니다.
- 반복문은 요소가 무엇인지 따지지 않고 `PrintStatus`를 부릅니다. `PrintStatus`는 `Character`에 있으므로 어느 요소로도 부를 수 있습니다.

반대로 `Character` 변수로는 파생 클래스에만 있는 멤버를 쓸 수 없습니다. 담긴 객체가 실제로 `Monster`여도 마찬가지입니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }

    public Character(string name)
    {
        Name = name;
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }

    public Monster(string name, int rewardGold) : base(name)
    {
        RewardGold = rewardGold;
    }
}

class Program
{
    static void Main()
    {
        Character c = new Monster("슬라임", 10);
        Console.WriteLine(c.Name);
        Console.WriteLine(c.RewardGold);
    }
}
```

**빌드 오류**

```text
Program.cs(29,29): error CS1061: 'Character'에는 'RewardGold'에 대한 정의가 포함되어 있지 않고, 'Character' 형식의 첫 번째 인수를 허용하는 액세스 가능한 확장 메서드 'RewardGold'이(가) 없습니다. using 지시문 또는 어셈블리 참조가 있는지 확인하세요.
```

- 28번 줄의 `c.Name`은 문제없습니다. `Name`은 `Character`에 있습니다.
- 29번 줄의 `c.RewardGold`는 오류입니다. 컴파일러는 빌드할 때 변수의 타입 `Character`만 보고 멤버를 찾습니다. `c`에 무엇이 담길지는 실행해 봐야 알 수 있으므로, 빌드할 때는 `Character`에 있는 멤버만 허락합니다.

```text
변수 c                  객체
타입: Character         실제: Monster
┌──────────┐            ┌──────────────────────┐
│ 참조 ────┼──────────▶ │ Name                 │ ← c로 쓸 수 있음
└──────────┘            │ RewardGold           │ ← c로는 쓸 수 없음
                        └──────────────────────┘
```

`Character` 변수에 담은 객체가 실제로 무엇인지 확인하고 원래 타입으로 꺼내는 방법은 Chapter 13에서 다룹니다. 같은 호출이 객체마다 다르게 동작하게 만드는 `virtual`도 Chapter 13에서 다룹니다.

### 12-10 is-a 관계

상속은 코드를 줄이는 도구이기 전에 두 클래스의 관계를 나타냅니다. 파생 클래스의 객체는 기반 클래스의 객체로도 쓰입니다. 12-9에서 슬라임을 `Character` 변수에 담을 수 있었던 것이 그 뜻입니다. 그래서 상속은 "파생은 기반이다"라는 문장이 자연스러울 때만 씁니다. 이런 관계를 영어 문장 "A is a B"에서 따와 **is-a 관계**라고 합니다.

| 문장 | 맞는가 | 코드 |
|---|---|---|
| 슬라임은 몬스터다 | O | `class Slime : Monster` |
| 몬스터는 캐릭터다 | O | `class Monster : Character` |
| 검은 아이템이다 | O | `class Weapon : Item` |
| 플레이어는 인벤토리다 | X | 플레이어는 인벤토리를 **가진다** |
| 몬스터는 검이다 | X | 몬스터는 검을 **가질 수 있다** |

"A는 B를 가진다"가 자연스러운 관계는 **has-a 관계**라고 하며, 상속이 아니라 필드나 프로퍼티로 만듭니다. 09-13에서 객체를 다른 객체의 필드로 넣었던 방법입니다.

`Player : Inventory`로 만들면 인벤토리의 `Add`, `Print` 메서드가 플레이어의 메서드가 되어 `hero.Add("포션")`처럼 어색한 코드가 생기고, 플레이어가 인벤토리를 두 개 가지는 것도 불가능해집니다. 플레이어가 인벤토리를 프로퍼티로 가지게 하면 관계가 그대로 코드에 드러납니다.

```csharp
using System;

class Inventory
{
    private string[] items = new string[5];
    private int count = 0;

    public void Add(string item)
    {
        if (count == items.Length)
        {
            Console.WriteLine("인벤토리가 가득 찼습니다.");
            return;
        }
        items[count] = item;
        count++;
    }

    public void Print()
    {
        Console.Write("인벤토리:");
        for (int i = 0; i < count; i++)
        {
            Console.Write($" {items[i]}");
        }
        Console.WriteLine();
    }
}

class Character
{
    public string Name { get; private set; }

    public Character(string name)
    {
        Name = name;
    }
}

class Player : Character
{
    public Inventory Bag { get; private set; }

    public Player(string name) : base(name)
    {
        Bag = new Inventory();
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사");
        hero.Bag.Add("포션");
        hero.Bag.Add("검");
        hero.Bag.Add("열쇠");

        Console.WriteLine($"{hero.Name}의 가방");
        hero.Bag.Print();
    }
}
```

**실행 결과**

```text
용사의 가방
인벤토리: 포션 검 열쇠
```

- `Player`는 `Character`를 상속받습니다. 플레이어는 캐릭터이기 때문입니다.
- `Player`는 `Inventory`를 `Bag` 프로퍼티로 가집니다. 플레이어는 인벤토리를 가지기 때문입니다.
- `hero.Bag.Add("포션")`은 "용사의 가방에 포션을 넣는다"로 읽힙니다. 문장과 코드가 같은 모양입니다.

상속을 쓰기 전에 다음을 확인합니다.

- "파생은 기반이다"라는 문장이 어색하지 않은가.
- 기반 클래스의 `public` 멤버가 파생 클래스에서도 모두 말이 되는가. 몬스터가 `Inventory`를 상속받으면 몬스터에게 `Print`가 생기는데, 그것이 몬스터의 동작으로 말이 되는지 봅니다.
- 파생 객체를 기반 타입 변수에 담아 기반 클래스처럼 써도 문제가 없는가.
- 공통 코드를 함께 쓰는 것이 목적일 뿐이라면, 상속보다 그 기능을 가진 객체를 필드로 가지는 쪽이 맞지 않은가.

반대로 어떤 클래스는 더 이상 파생 클래스를 만들지 못하게 막고 싶을 때가 있습니다. 클래스 앞에 **`sealed`**를 붙이면 그 클래스는 기반 클래스가 될 수 없습니다. `sealed`는 "봉인된"이라는 뜻입니다. 슬라임을 봉인한 뒤 왕 슬라임을 슬라임에서 파생하려고 하면 빌드 오류가 납니다.

```csharp
using System;

class Monster
{
}

sealed class Slime : Monster
{
}

class KingSlime : Slime
{
}

class Program
{
    static void Main()
    {
        KingSlime king = new KingSlime();
        Console.WriteLine("왕 슬라임");
    }
}
```

**빌드 오류**

```text
Program.cs(11,19): error CS0509: 'KingSlime': sealed 형식 'Slime'에서 파생될 수 없습니다.
```

- 11번 줄의 `class KingSlime : Slime`에서 `Slime`이 `sealed`이므로 오류가 납니다.
- `sealed`가 붙은 `Slime`도 `Monster`를 상속받는 것은 그대로 됩니다. `sealed`는 "나를 상속받지 못한다"는 뜻이지 "내가 상속받지 못한다"는 뜻이 아닙니다.
- 왕 슬라임이 정말 슬라임의 한 종류라면 `Slime`에서 `sealed`를 지우고, 슬라임과 별개의 몬스터라면 `class KingSlime : Monster`로 만듭니다.

### 12-11 상속으로 정리한 전투

지금까지의 내용을 모아 전투 프로그램을 만듭니다. 공통 능력치와 피해 계산은 `Character`에, 포션과 골드는 `Player`에, 보상은 `Monster`에 두고, 슬라임과 고블린은 고정 값을 가진 `Monster`의 파생 클래스로 만듭니다.

공격하는 쪽과 맞는 쪽을 받는 `Attack` 메서드는 매개변수를 `Character` 타입으로 받습니다. 그래서 용사가 몬스터를 공격할 때도, 몬스터가 용사를 공격할 때도 같은 메서드 하나를 씁니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public bool IsAlive
    {
        get { return Hp > 0; }
    }

    public Character(string name, int hp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = hp;
        Atk = atk;
        Def = def;
    }

    public void TakeDamage(int amount)
    {
        int damage = amount - Def;
        if (damage < 1)
        {
            damage = 1;
        }
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        Console.WriteLine($"  {Name}: {damage} 피해, HP {Hp}/{MaxHp}");
    }
}

class Player : Character
{
    public int Potions { get; private set; }
    public int Gold { get; private set; }

    public Player(string name) : base(name, 100, 15, 5)
    {
        Potions = 1;
        Gold = 0;
    }

    public void UsePotion()
    {
        if (Potions == 0)
        {
            Console.WriteLine("  포션이 없습니다.");
            return;
        }
        Potions--;
        Hp += 30;
        if (Hp > MaxHp)
        {
            Hp = MaxHp;
        }
        Console.WriteLine($"  {Name}: 포션 사용, HP {Hp}/{MaxHp}");
    }

    public void AddGold(int amount)
    {
        Gold += amount;
        Console.WriteLine($"  {Name}: {amount} 골드 획득, 소지금 {Gold}");
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold) : base(name, hp, atk, def)
    {
        RewardGold = rewardGold;
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 30, 8, 1, 10)
    {
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 45, 20, 3, 25)
    {
    }
}

class Program
{
    static void Attack(Character attacker, Character target)
    {
        Console.WriteLine($"{attacker.Name}의 공격!");
        target.TakeDamage(attacker.Atk);
    }

    static void Main()
    {
        Player hero = new Player("용사");
        Monster[] monsters = { new Slime(), new Goblin() };

        foreach (Monster monster in monsters)
        {
            Console.WriteLine($"== {monster.Name} 등장 ==");
            while (hero.IsAlive && monster.IsAlive)
            {
                Attack(hero, monster);
                if (monster.IsAlive)
                {
                    Attack(monster, hero);
                    if (hero.Hp < 60)
                    {
                        hero.UsePotion();
                    }
                }
            }

            if (!hero.IsAlive)
            {
                Console.WriteLine("용사가 쓰러졌습니다.");
                break;
            }
            Console.WriteLine($"{monster.Name}을(를) 쓰러뜨렸습니다.");
            hero.AddGold(monster.RewardGold);
        }

        Console.WriteLine($"최종: HP {hero.Hp}/{hero.MaxHp}, 포션 {hero.Potions}, 골드 {hero.Gold}");
    }
}
```

**실행 결과**

```text
== 슬라임 등장 ==
용사의 공격!
  슬라임: 14 피해, HP 16/30
슬라임의 공격!
  용사: 3 피해, HP 97/100
용사의 공격!
  슬라임: 14 피해, HP 2/30
슬라임의 공격!
  용사: 3 피해, HP 94/100
용사의 공격!
  슬라임: 14 피해, HP 0/30
슬라임을(를) 쓰러뜨렸습니다.
  용사: 10 골드 획득, 소지금 10
== 고블린 등장 ==
용사의 공격!
  고블린: 12 피해, HP 33/45
고블린의 공격!
  용사: 15 피해, HP 79/100
용사의 공격!
  고블린: 12 피해, HP 21/45
고블린의 공격!
  용사: 15 피해, HP 64/100
용사의 공격!
  고블린: 12 피해, HP 9/45
고블린의 공격!
  용사: 15 피해, HP 49/100
  용사: 포션 사용, HP 79/100
용사의 공격!
  고블린: 12 피해, HP 0/45
고블린을(를) 쓰러뜨렸습니다.
  용사: 25 골드 획득, 소지금 35
최종: HP 79/100, 포션 0, 골드 35
```

- `Attack(hero, monster)`에서는 `Player` 객체가 `attacker`로, `Attack(monster, hero)`에서는 `Monster` 객체가 `attacker`로 들어갑니다. 매개변수가 `Character` 타입이므로 둘 다 받을 수 있습니다.
- `Attack` 안에서는 `Name`, `Atk`, `TakeDamage`처럼 `Character`에 있는 멤버만 씁니다. 그래서 어떤 조합이 들어와도 동작합니다.
- `monsters` 배열은 `Monster[]`이므로 `Slime`과 `Goblin`을 함께 담고, 반복문에서 `RewardGold`까지 쓸 수 있습니다.
- 고블린과 싸우다 용사의 체력이 49가 되자 `Player`에만 있는 `UsePotion`이 실행되어 79가 되었습니다. `UsePotion`이 `Hp`를 바꿀 수 있는 것은 `Hp`의 `set`이 `protected`이기 때문입니다.

각 멤버가 놓인 자리를 정리하면 다음과 같습니다.

| 클래스 | 멤버 | 놓인 이유 |
|---|---|---|
| `Character` | `Name`, `Hp`, `MaxHp`, `Atk`, `Def`, `IsAlive`, `TakeDamage` | 싸우는 모든 것에 필요함 |
| `Player` | `Potions`, `Gold`, `UsePotion`, `AddGold` | 용사에게만 필요함 |
| `Monster` | `RewardGold` | 몬스터에게만 필요함 |
| `Slime`, `Goblin` | 생성자 | 종류마다 능력치가 정해져 있음 |

새 몬스터 오크를 추가하려면 `class Orc : Monster`와 `base("오크", ...)`를 적은 생성자만 만들면 됩니다. `Attack`, `TakeDamage`, 전투 반복문은 한 줄도 고치지 않습니다. 파생 클래스가 기반 메서드의 동작을 바꾸는 `override`는 Chapter 13에서 다룹니다.

## 연습문제

### 쉬움

#### 1. 물려받은 메서드 부르기

`Character` 클래스에 `Name` 프로퍼티와, `저는 {Name}입니다.`를 출력하는 `Introduce` 메서드를 만드세요. `Player`와 `Monster`는 `Character`를 상속받고 중괄호 안을 비워 둡니다. 객체 이니셜라이저로 이름이 `Jinwoo`인 플레이어와 `슬라임`인 몬스터를 만들어 각각 `Introduce`를 부르세요.

**입력 예**

없음

**출력 예**

```text
저는 Jinwoo입니다.
저는 슬라임입니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; set; } = "";

    public void Introduce()
    {
        Console.WriteLine($"저는 {Name}입니다.");
    }
}

class Player : Character
{
}

class Monster : Character
{
}

class Program
{
    static void Main()
    {
        Player hero = new Player { Name = "Jinwoo" };
        Monster slime = new Monster { Name = "슬라임" };

        hero.Introduce();
        slime.Introduce();
    }
}
```

`Player`와 `Monster`에는 아무 멤버도 없지만 `Character`의 `Name`과 `Introduce`를 물려받으므로 둘 다 부를 수 있습니다.

</details>

#### 2. 파생 클래스에 레벨 추가하기

`Character`에는 `Name`, `Hp`, `MaxHp` 프로퍼티가 있습니다. `Player`에 `Level` 프로퍼티와 두 메서드를 추가하세요.

- `LevelUp()`: `Level`을 1 올리고, `MaxHp`를 10 올리고, `Hp`를 `MaxHp`로 채운 뒤 `레벨 업!`을 출력합니다.
- `PrintStatus()`: `{Name} Lv.{Level} HP {Hp}/{MaxHp}`를 출력합니다.

이름 `Kim`, HP 70, 최대 HP 100, 레벨 1로 만들어 상태 출력, 레벨 업, 상태 출력을 차례로 하세요.

**입력 예**

없음

**출력 예**

```text
Kim Lv.1 HP 70/100
레벨 업!
Kim Lv.2 HP 110/110
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; set; } = "";
    public int Hp { get; set; }
    public int MaxHp { get; set; }
}

class Player : Character
{
    public int Level { get; set; }

    public void LevelUp()
    {
        Level++;
        MaxHp += 10;
        Hp = MaxHp;
        Console.WriteLine("레벨 업!");
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} Lv.{Level} HP {Hp}/{MaxHp}");
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player { Name = "Kim", Hp = 70, MaxHp = 100, Level = 1 };
        hero.PrintStatus();
        hero.LevelUp();
        hero.PrintStatus();
    }
}
```

`Level`은 플레이어에게만 필요하므로 `Player`에 둡니다. `LevelUp` 안에서 물려받은 `MaxHp`와 `Hp`를 자기 멤버처럼 바꿀 수 있습니다.

</details>

#### 3. CS7036 고치기

다음 프로그램은 빌드되지 않습니다. `Bat` 클래스만 고쳐서 `new Bat()`으로 이름이 `박쥐`, HP가 15인 박쥐가 만들어지게 하세요.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Bat : Character
{
    public Bat()
    {
    }
}

class Program
{
    static void Main()
    {
        Bat bat = new Bat();
        Console.WriteLine($"{bat.Name} HP {bat.Hp}");
    }
}
```

**빌드 오류**

```text
Program.cs(17,12): error CS7036: 'Character.Character(string, int)'의 필수 매개 변수 'name'에 해당하는 인수가 없습니다.
```

**입력 예**

없음

**출력 예**

```text
박쥐 HP 15
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Bat : Character
{
    public Bat() : base("박쥐", 15)
    {
    }
}

class Program
{
    static void Main()
    {
        Bat bat = new Bat();
        Console.WriteLine($"{bat.Name} HP {bat.Hp}");
    }
}
```

`base(...)`가 없으면 `Bat()`은 `Character`의 생성자를 인자 없이 부르려 하는데, 그런 생성자가 없어서 오류가 났습니다. `: base("박쥐", 15)`로 기반 생성자에 넘길 값을 적으면 됩니다.

</details>

#### 4. 입력받은 값으로 몬스터 만들기

`Character(string name, int hp)` 생성자만 있는 `Character`를 상속받아 `Monster`를 만드세요. `Monster(string name, int hp, int rewardGold)` 생성자는 이름과 HP를 `base(...)`로 넘기고, 보상 골드는 `RewardGold` 프로퍼티에 넣습니다. 몬스터 이름, HP, 보상 골드를 한 줄씩 입력받아 몬스터를 만들고 정보를 출력하세요.

**입력 예**

```text
오크
80
40
```

**출력 예**

```text
오크 HP 80, 보상 40 골드
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }

    public Monster(string name, int hp, int rewardGold) : base(name, hp)
    {
        RewardGold = rewardGold;
    }
}

class Program
{
    static void Main()
    {
        string name = Console.ReadLine();
        int hp = int.Parse(Console.ReadLine());
        int gold = int.Parse(Console.ReadLine());

        Monster monster = new Monster(name, hp, gold);
        Console.WriteLine($"{monster.Name} HP {monster.Hp}, 보상 {monster.RewardGold} 골드");
    }
}
```

`Monster` 생성자가 받은 세 값 가운데 `name`과 `hp`는 `base(name, hp)`로 `Character`에 넘어가고, `rewardGold`만 `Monster`가 직접 저장합니다.

</details>

#### 5. `protected set`으로 휴식하기

다음 프로그램은 `Player`의 `Rest` 메서드에서 빌드 오류가 납니다. `Character`의 한 단어만 바꿔서 `Rest`가 체력을 최대로 채우게 하세요. `Main`에서 `hero.Hp = 100;`처럼 밖에서 체력을 바꾸는 것은 여전히 막혀 있어야 합니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; private set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
        MaxHp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
    }
}

class Player : Character
{
    public Player(string name) : base(name, 100)
    {
    }

    public void Rest()
    {
        Hp = MaxHp;
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사");
        hero.TakeDamage(60);
        Console.WriteLine($"{hero.Name} HP {hero.Hp}/{hero.MaxHp}");
        hero.Rest();
        Console.WriteLine($"휴식 후 HP {hero.Hp}/{hero.MaxHp}");
    }
}
```

**빌드 오류**

```text
Program.cs(30,9): error CS0272: set 접근자에 액세스할 수 없으므로 'Character.Hp' 속성 또는 인덱서는 이 컨텍스트에서 사용할 수 없습니다.
```

**입력 예**

없음

**출력 예**

```text
용사 HP 40/100
휴식 후 HP 100/100
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }
    public int MaxHp { get; private set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
        MaxHp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
    }
}

class Player : Character
{
    public Player(string name) : base(name, 100)
    {
    }

    public void Rest()
    {
        Hp = MaxHp;
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사");
        hero.TakeDamage(60);
        Console.WriteLine($"{hero.Name} HP {hero.Hp}/{hero.MaxHp}");
        hero.Rest();
        Console.WriteLine($"휴식 후 HP {hero.Hp}/{hero.MaxHp}");
    }
}
```

`Hp`의 `private set`을 `protected set`으로 바꿉니다. 이제 파생 클래스 `Player`는 `Hp`에 대입할 수 있고, `Main`이 있는 `Program`은 파생 클래스가 아니므로 여전히 대입할 수 없습니다. `public set`으로 바꾸면 오류는 사라지지만 밖에서도 체력을 바꿀 수 있게 되어 문제의 조건에 맞지 않습니다.

</details>

### 보통

#### 6. 아이템과 무기, 포션

`Item` 클래스는 `Name`, `Price` 프로퍼티와 `{Name}: {Price} 골드`를 출력하는 `PrintInfo` 메서드를 가집니다. 생성자는 `Item(string name, int price)` 하나입니다. `Item`을 상속받는 두 클래스를 만드세요.

- `Weapon`: 공격력 `Atk`을 더 가지고, `PrintDetail()`은 `PrintInfo()`를 부른 뒤 `  공격력 +{Atk}`를 출력합니다.
- `Potion`: 회복량 `HealAmount`를 더 가지고, `PrintDetail()`은 `PrintInfo()`를 부른 뒤 `  회복량 {HealAmount}`를 출력합니다.

300골드짜리 공격력 12의 `검`과 50골드짜리 회복량 30의 `포션`을 만들어 정보를 출력하고, 두 가격의 합계를 출력하세요.

**입력 예**

없음

**출력 예**

```text
검: 300 골드
  공격력 +12
포션: 50 골드
  회복량 30
합계: 350 골드
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public string Name { get; private set; }
    public int Price { get; private set; }

    public Item(string name, int price)
    {
        Name = name;
        Price = price;
    }

    public void PrintInfo()
    {
        Console.WriteLine($"{Name}: {Price} 골드");
    }
}

class Weapon : Item
{
    public int Atk { get; private set; }

    public Weapon(string name, int price, int atk) : base(name, price)
    {
        Atk = atk;
    }

    public void PrintDetail()
    {
        PrintInfo();
        Console.WriteLine($"  공격력 +{Atk}");
    }
}

class Potion : Item
{
    public int HealAmount { get; private set; }

    public Potion(string name, int price, int healAmount) : base(name, price)
    {
        HealAmount = healAmount;
    }

    public void PrintDetail()
    {
        PrintInfo();
        Console.WriteLine($"  회복량 {HealAmount}");
    }
}

class Program
{
    static void Main()
    {
        Weapon sword = new Weapon("검", 300, 12);
        Potion potion = new Potion("포션", 50, 30);

        sword.PrintDetail();
        potion.PrintDetail();
        Console.WriteLine($"합계: {sword.Price + potion.Price} 골드");
    }
}
```

이름과 가격은 모든 아이템에 있으므로 `Item`에, 공격력과 회복량은 각 파생 클래스에 둡니다. `PrintDetail`은 물려받은 `PrintInfo`를 불러 공통 부분을 출력하고 자기 줄만 덧붙입니다.

</details>

#### 7. 모두에게 같은 피해 주기

`Character`는 `Name`, `Hp`와 `TakeDamage(int damage)`를 가지며, 체력이 0 밑으로 내려가면 0으로 맞춥니다. `Player`는 HP 100으로 시작하고, `Monster`를 상속받은 `Slime`, `Goblin`, `Bat`은 각각 HP 20, 50, 15로 시작합니다.

피해량을 입력받아 용사, 슬라임, 고블린, 박쥐를 담은 `Character[]` 배열의 모든 요소에 그 피해를 주고, 각자의 HP와 HP 합계, 살아 있는 수를 출력하세요.

**입력 예**

```text
30
```

**출력 예**

```text
용사 HP 70
슬라임 HP 0
고블린 HP 20
박쥐 HP 0
HP 합계: 90
살아 있는 수: 2
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }

    public Character(string name, int hp)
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
    }
}

class Player : Character
{
    public Player(string name) : base(name, 100)
    {
    }
}

class Monster : Character
{
    public Monster(string name, int hp) : base(name, hp)
    {
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 20)
    {
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 50)
    {
    }
}

class Bat : Monster
{
    public Bat() : base("박쥐", 15)
    {
    }
}

class Program
{
    static void Main()
    {
        int damage = int.Parse(Console.ReadLine());

        Character[] all = { new Player("용사"), new Slime(), new Goblin(), new Bat() };
        int totalHp = 0;
        int aliveCount = 0;

        foreach (Character c in all)
        {
            c.TakeDamage(damage);
            Console.WriteLine($"{c.Name} HP {c.Hp}");
            totalHp += c.Hp;
            if (c.Hp > 0)
            {
                aliveCount++;
            }
        }

        Console.WriteLine($"HP 합계: {totalHp}");
        Console.WriteLine($"살아 있는 수: {aliveCount}");
    }
}
```

배열의 요소 타입이 `Character`이므로 플레이어와 세 종류의 몬스터를 한 배열에 담을 수 있습니다. 반복문 안에서는 `Character`에 있는 `TakeDamage`, `Name`, `Hp`만 씁니다.

</details>

#### 8. 중복된 NPC 클래스 정리하기

다음 프로그램의 `Merchant`와 `Guard`에는 같은 코드가 두 번 적혀 있습니다. 공통 부분을 `Npc` 기반 클래스로 옮기고, `Merchant`와 `Guard`는 `Npc`를 상속받게 고치세요. `Npc`의 생성자는 이름과 인사말을 받습니다. 출력은 바뀌지 않아야 합니다.

```csharp
using System;

class Merchant
{
    public string Name { get; private set; }
    public string Greeting { get; private set; }
    private string[] stock;

    public Merchant(string name, string[] stock)
    {
        Name = name;
        Greeting = "어서 오세요!";
        this.stock = stock;
    }

    public void Talk()
    {
        Console.WriteLine($"{Name}: {Greeting}");
    }

    public void ShowStock()
    {
        for (int i = 0; i < stock.Length; i++)
        {
            Console.WriteLine($"  {i + 1}. {stock[i]}");
        }
    }
}

class Guard
{
    public string Name { get; private set; }
    public string Greeting { get; private set; }

    public Guard(string name)
    {
        Name = name;
        Greeting = "마을 밖은 위험합니다.";
    }

    public void Talk()
    {
        Console.WriteLine($"{Name}: {Greeting}");
    }

    public void Patrol()
    {
        Console.WriteLine($"{Name}이(가) 성문을 순찰합니다.");
    }
}

class Program
{
    static void Main()
    {
        Merchant merchant = new Merchant("상인", new string[] { "포션", "검", "방패" });
        Guard guard = new Guard("경비병");

        merchant.Talk();
        merchant.ShowStock();
        guard.Talk();
        guard.Patrol();
    }
}
```

**입력 예**

없음

**출력 예**

```text
상인: 어서 오세요!
  1. 포션
  2. 검
  3. 방패
경비병: 마을 밖은 위험합니다.
경비병이(가) 성문을 순찰합니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Npc
{
    public string Name { get; private set; }
    public string Greeting { get; private set; }

    public Npc(string name, string greeting)
    {
        Name = name;
        Greeting = greeting;
    }

    public void Talk()
    {
        Console.WriteLine($"{Name}: {Greeting}");
    }
}

class Merchant : Npc
{
    private string[] stock;

    public Merchant(string name, string[] stock) : base(name, "어서 오세요!")
    {
        this.stock = stock;
    }

    public void ShowStock()
    {
        for (int i = 0; i < stock.Length; i++)
        {
            Console.WriteLine($"  {i + 1}. {stock[i]}");
        }
    }
}

class Guard : Npc
{
    public Guard(string name) : base(name, "마을 밖은 위험합니다.")
    {
    }

    public void Patrol()
    {
        Console.WriteLine($"{Name}이(가) 성문을 순찰합니다.");
    }
}

class Program
{
    static void Main()
    {
        Merchant merchant = new Merchant("상인", new string[] { "포션", "검", "방패" });
        Guard guard = new Guard("경비병");

        merchant.Talk();
        merchant.ShowStock();
        guard.Talk();
        guard.Patrol();
    }
}
```

- 두 클래스에 똑같이 있던 `Name`, `Greeting`, `Talk`를 `Npc`로 옮겼습니다.
- 인사말은 NPC 종류마다 정해져 있으므로 각 파생 생성자가 `base(name, "어서 오세요!")`처럼 고정 값으로 넘깁니다.
- 상인에게만 있는 `stock`과 `ShowStock`, 경비병에게만 있는 `Patrol`은 각 파생 클래스에 남깁니다. `Main`은 한 줄도 바뀌지 않았습니다.

</details>

### 어려움

#### 9. 직업 클래스

`Character`는 `Name`, `Hp`, `MaxHp`, `Atk`, `Def`와 12-11과 같은 `TakeDamage`를 가집니다. `Character`에서 `Player`와 `Monster`를 파생하고, `Player`에서 다시 세 직업을 파생하세요. 각 직업은 자기만의 자원과 기술 메서드를 가집니다.

| 직업 | 능력치 HP, 공격, 방어 | 자원 | 기술 | 기술 효과 |
|---|---|---|---|---|
| `Warrior` | 120, 15, 8 | `Stamina` 20 | `PowerStrike(Character target)` | 기력 10을 쓰고 `Atk * 2`의 공격 |
| `Mage` | 70, 6, 2 | `Mp` 30 | `Fireball(Character target)` | MP 15를 쓰고 40의 공격 |
| `Archer` | 90, 12, 4 | `Arrows` 2 | `Shoot(Character target)` | 화살 1개를 쓰고 `Atk + 5`의 공격 |

자원이 모자라면 기술을 쓰지 않고 부족하다는 메시지만 출력합니다. 전사, 마법사, 궁수가 HP 200, 공격 15, 방어 5인 오크를 3턴 동안 차례로 공격하게 하세요.

**입력 예**

없음

**출력 예**

```text
[1턴]
전사의 강타! (기력 10)
  오크: 25 피해, HP 175/200
마법사의 파이어볼! (MP 15)
  오크: 35 피해, HP 140/200
궁수의 사격! (화살 1)
  오크: 12 피해, HP 128/200
[2턴]
전사의 강타! (기력 0)
  오크: 25 피해, HP 103/200
마법사의 파이어볼! (MP 0)
  오크: 35 피해, HP 68/200
궁수의 사격! (화살 0)
  오크: 12 피해, HP 56/200
[3턴]
전사: 기력이 부족합니다. (기력 0)
마법사: MP가 부족합니다. (MP 0)
궁수: 화살이 없습니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = hp;
        Atk = atk;
        Def = def;
    }

    public void TakeDamage(int amount)
    {
        int damage = amount - Def;
        if (damage < 1)
        {
            damage = 1;
        }
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        Console.WriteLine($"  {Name}: {damage} 피해, HP {Hp}/{MaxHp}");
    }
}

class Player : Character
{
    public Player(string name, int hp, int atk, int def) : base(name, hp, atk, def)
    {
    }
}

class Warrior : Player
{
    public int Stamina { get; private set; }

    public Warrior(string name) : base(name, 120, 15, 8)
    {
        Stamina = 20;
    }

    public void PowerStrike(Character target)
    {
        if (Stamina < 10)
        {
            Console.WriteLine($"{Name}: 기력이 부족합니다. (기력 {Stamina})");
            return;
        }
        Stamina -= 10;
        Console.WriteLine($"{Name}의 강타! (기력 {Stamina})");
        target.TakeDamage(Atk * 2);
    }
}

class Mage : Player
{
    public int Mp { get; private set; }

    public Mage(string name) : base(name, 70, 6, 2)
    {
        Mp = 30;
    }

    public void Fireball(Character target)
    {
        if (Mp < 15)
        {
            Console.WriteLine($"{Name}: MP가 부족합니다. (MP {Mp})");
            return;
        }
        Mp -= 15;
        Console.WriteLine($"{Name}의 파이어볼! (MP {Mp})");
        target.TakeDamage(40);
    }
}

class Archer : Player
{
    public int Arrows { get; private set; }

    public Archer(string name) : base(name, 90, 12, 4)
    {
        Arrows = 2;
    }

    public void Shoot(Character target)
    {
        if (Arrows == 0)
        {
            Console.WriteLine($"{Name}: 화살이 없습니다.");
            return;
        }
        Arrows--;
        Console.WriteLine($"{Name}의 사격! (화살 {Arrows})");
        target.TakeDamage(Atk + 5);
    }
}

class Monster : Character
{
    public Monster(string name, int hp, int atk, int def) : base(name, hp, atk, def)
    {
    }
}

class Program
{
    static void Main()
    {
        Warrior warrior = new Warrior("전사");
        Mage mage = new Mage("마법사");
        Archer archer = new Archer("궁수");
        Monster orc = new Monster("오크", 200, 15, 5);

        for (int turn = 1; turn <= 3; turn++)
        {
            Console.WriteLine($"[{turn}턴]");
            warrior.PowerStrike(orc);
            mage.Fireball(orc);
            archer.Shoot(orc);
        }
    }
}
```

- 상속 구조는 `Character` → `Player` → `Warrior`, `Mage`, `Archer`와 `Character` → `Monster`입니다. 직업 클래스는 세 단계 상속이므로 생성자 값이 `Warrior` → `Player` → `Character` 순서로 전달됩니다.
- 자원은 직업마다 다르므로 각 직업 클래스에 둡니다. `private set`이라 밖에서는 바꿀 수 없고 기술 메서드만 줄입니다.
- 기술 메서드의 매개변수를 `Character`로 받았으므로 몬스터뿐 아니라 어떤 캐릭터도 공격 대상이 될 수 있습니다.
- 전사의 강타는 `15 * 2 - 5 = 25`, 파이어볼은 `40 - 5 = 35`, 사격은 `12 + 5 - 5 = 12`의 피해를 줍니다.

</details>

#### 10. 상속 구조 설계

다음 여섯 가지를 클래스로 만드세요: 용사, 슬라임, 고블린, 포션, 검, 인벤토리. 먼저 각각이 무엇"이다"인지, 무엇을 "가진다"인지 정해 상속 구조를 그리고, 그다음 코드로 옮깁니다.

- 용사, 슬라임, 고블린은 이름과 HP가 있습니다. 용사는 HP 100, 슬라임은 HP 20에 보상 10골드, 고블린은 HP 50에 보상 25골드입니다.
- 포션과 검은 이름이 있습니다. 포션은 회복량 30, 검은 공격력 12를 가집니다.
- 인벤토리는 아이템을 최대 10개 담고, 넣을 때 `가방에 {이름}을(를) 넣었습니다.`를 출력하며, `Print`로 담긴 아이템 이름을 한 줄로 출력합니다.

`Main`에서는 용사, 슬라임, 고블린을 `Character[]` 배열에 담아 이름과 HP를 출력하고, 용사의 인벤토리에 포션과 검을 넣은 뒤 인벤토리를 출력하고, 포션의 회복량과 검의 공격력을 출력합니다.

**입력 예**

없음

**출력 예**

```text
용사 HP 100
슬라임 HP 20
고블린 HP 50
가방에 포션을(를) 넣었습니다.
가방에 검을(를) 넣었습니다.
가방: 포션 검
포션 회복량 30, 검 공격력 +12
```

<details><summary>정답</summary>

먼저 문장으로 관계를 확인합니다.

| 문장 | 관계 | 코드 |
|---|---|---|
| 용사는 캐릭터다 | is-a | `Player : Character` |
| 슬라임과 고블린은 몬스터다, 몬스터는 캐릭터다 | is-a | `Slime : Monster`, `Goblin : Monster`, `Monster : Character` |
| 포션과 검은 아이템이다 | is-a | `Potion : Item`, `Weapon : Item` |
| 용사는 인벤토리를 가진다 | has-a | `Player`의 `Bag` 프로퍼티 |
| 인벤토리는 아이템을 가진다 | has-a | `Inventory`의 `Item[]` 필드 |

```text
Character                 Item              Inventory
 ├─ Player ── Bag ──────────────────────▶   items: Item[]
 └─ Monster                ├─ Potion
     ├─ Slime              └─ Weapon
     └─ Goblin
```

```csharp
using System;

class Item
{
    public string Name { get; private set; }

    public Item(string name)
    {
        Name = name;
    }
}

class Potion : Item
{
    public int HealAmount { get; private set; }

    public Potion() : base("포션")
    {
        HealAmount = 30;
    }
}

class Weapon : Item
{
    public int Atk { get; private set; }

    public Weapon() : base("검")
    {
        Atk = 12;
    }
}

class Inventory
{
    private Item[] items = new Item[10];
    private int count = 0;

    public void Add(Item item)
    {
        if (count == items.Length)
        {
            Console.WriteLine("가방이 가득 찼습니다.");
            return;
        }
        items[count] = item;
        count++;
        Console.WriteLine($"가방에 {item.Name}을(를) 넣었습니다.");
    }

    public void Print()
    {
        Console.Write("가방:");
        for (int i = 0; i < count; i++)
        {
            Console.Write($" {items[i].Name}");
        }
        Console.WriteLine();
    }
}

class Character
{
    public string Name { get; private set; }
    public int Hp { get; protected set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Player : Character
{
    public Inventory Bag { get; private set; }

    public Player(string name) : base(name, 100)
    {
        Bag = new Inventory();
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }

    public Monster(string name, int hp, int rewardGold) : base(name, hp)
    {
        RewardGold = rewardGold;
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 20, 10)
    {
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 50, 25)
    {
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사");
        Character[] characters = { hero, new Slime(), new Goblin() };

        foreach (Character c in characters)
        {
            Console.WriteLine($"{c.Name} HP {c.Hp}");
        }

        Potion potion = new Potion();
        Weapon sword = new Weapon();
        hero.Bag.Add(potion);
        hero.Bag.Add(sword);
        hero.Bag.Print();
        Console.WriteLine($"포션 회복량 {potion.HealAmount}, 검 공격력 +{sword.Atk}");
    }
}
```

- 인벤토리는 캐릭터도 아이템도 아니므로 아무 클래스도 상속받지 않고, `Player`가 프로퍼티로 가집니다.
- `Inventory.Add`의 매개변수가 `Item` 타입이므로 `Potion`과 `Weapon`을 모두 넣을 수 있고, 배열도 `Item[]` 하나로 충분합니다.
- 배열 칸이 10개이므로 `count`가 `items.Length`와 같으면 더 넣지 않고 메시지만 출력합니다. 이 검사가 없으면 11번째 아이템을 넣을 때 배열 범위를 벗어나 프로그램이 멈춥니다.
- 인벤토리 안에서는 `Item`에 있는 `Name`만 쓰므로 회복량과 공격력은 `potion`, `sword` 변수로 읽습니다.

</details>

---

[<< 이전 문서](./11-static.md) / [다음 문서 >>](./13-polymorphism.md)

[상위 문서로 돌아가기](./README.md)
