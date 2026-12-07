# Chapter 13 다형성과 인터페이스

## 학습 목표
- `virtual`과 `override`로 파생 클래스마다 다른 동작을 만들 수 있다.
- 기반 타입 변수로 호출해도 실제 객체의 메서드가 실행되는 것을 설명할 수 있다.
- `base.메서드()`로 기반 동작을 이어 쓸 수 있다.
- `ToString()`을 재정의하고 `is`, `as`로 타입을 확인할 수 있다.
- 추상 클래스와 추상 메서드를 만들 수 있다.
- 인터페이스를 정의하고 여러 클래스에서 구현할 수 있다.
- 추상 클래스와 인터페이스 중 맞는 것을 고를 수 있다.

## 본문

### 13-1 타입마다 `if`로 나누는 코드

몬스터 세 마리가 차례로 용사를 공격하는 장면을 만들어 봅니다. 슬라임은 한 번 때리고, 고블린은 두 번 찌르고, 오크는 두 배 힘으로 내려칩니다. 지금까지 배운 것만으로 만들면 몬스터마다 다른 공격을 `if`로 나눌 수밖에 없습니다. 몬스터를 구분할 방법이 이름뿐이므로 `m.Name == "고블린"`처럼 이름을 비교합니다.

```csharp
using System;

class Player
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Monster
{
    public string Name { get; }
    public int Atk { get; }

    public Monster(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 100);
        Monster[] monsters =
        {
            new Monster("슬라임", 3),
            new Monster("고블린", 5),
            new Monster("오크", 8)
        };

        foreach (Monster m in monsters)
        {
            if (m.Name == "고블린")
            {
                Console.WriteLine($"{m.Name}의 연속 공격!");
                player.TakeDamage(m.Atk);
                player.TakeDamage(m.Atk);
            }
            else if (m.Name == "오크")
            {
                Console.WriteLine($"{m.Name}의 강타!");
                player.TakeDamage(m.Atk * 2);
            }
            else
            {
                Console.WriteLine($"{m.Name}의 공격!");
                player.TakeDamage(m.Atk);
            }
        }
    }
}
```

**실행 결과**

```text
슬라임의 공격!
  용사 HP 97
고블린의 연속 공격!
  용사 HP 92
  용사 HP 87
오크의 강타!
  용사 HP 71
```

- 몬스터마다 공격 방식이 달라서 결과는 원하는 대로 나왔습니다.
- 공격 방식은 몬스터가 가진 성질인데, 그 내용이 `Monster` 클래스가 아니라 `Main`의 반복문 안에 들어 있습니다.

이 코드는 지금은 돌아가지만 몬스터가 늘어날수록 문제가 커집니다.

| 하고 싶은 일 | 고쳐야 하는 곳 |
|---|---|
| 박쥐를 새로 추가 | 반복문 안에 `else if (m.Name == "박쥐")` 블록 추가 |
| 고블린 공격을 세 번으로 변경 | 반복문 안의 고블린 블록 |
| 다른 곳에도 몬스터 공격이 필요함 | 같은 `if` 사슬을 그곳에 또 복사 |
| 이름을 `"고블린 대장"`으로 바꿈 | 문자열 비교가 틀려도 빌드 오류가 없어 그냥 일반 공격이 나감 |

몬스터 종류를 추가할 때마다 몬스터를 쓰는 코드를 찾아다니며 고쳐야 합니다. 바라는 모습은 반대입니다. 반복문은 `m.Act(player);` 한 줄로 두고, 어떻게 공격할지는 몬스터 쪽에서 정하는 것입니다. 이것을 가능하게 하는 문법이 `virtual`과 `override`입니다.

### 13-2 `virtual`과 `override`

**가상 메서드**는 파생 클래스가 내용을 바꿔도 된다고 표시한 메서드입니다. 기반 클래스에서 메서드 앞에 `virtual`을 붙입니다. 파생 클래스에서 같은 이름, 같은 매개변수, 같은 반환형으로 메서드를 다시 만들고 `override`를 붙이면 그 클래스의 객체는 새 내용으로 동작합니다. 이것을 **재정의**라고 합니다.

| 키워드 | 붙이는 곳 | 뜻 |
|---|---|---|
| `virtual` | 기반 클래스의 메서드 | 파생 클래스가 이 메서드를 바꿔도 됩니다 |
| `override` | 파생 클래스의 메서드 | 기반 클래스의 같은 메서드를 이 내용으로 바꿉니다 |

`Monster`에 공격 동작 `Act`를 메서드로 넣고 `virtual`로 만듭니다. `Goblin`은 `Monster`를 상속하고 `Act`를 두 번 찌르는 내용으로 재정의합니다.

```csharp
using System;

class Player
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Monster
{
    public string Name { get; }
    public int Atk { get; }

    public Monster(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }

    public virtual void Act(Player target)
    {
        Console.WriteLine($"{Name}의 공격!");
        target.TakeDamage(Atk);
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 5)
    {
    }

    public override void Act(Player target)
    {
        Console.WriteLine($"{Name}의 연속 공격!");
        target.TakeDamage(Atk);
        target.TakeDamage(Atk);
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 100);
        Monster slime = new Monster("슬라임", 3);
        Goblin goblin = new Goblin();

        slime.Act(player);
        goblin.Act(player);
    }
}
```

**실행 결과**

```text
슬라임의 공격!
  용사 HP 97
고블린의 연속 공격!
  용사 HP 92
  용사 HP 87
```

- `slime`은 `Monster` 객체라서 `Monster`의 `Act`가 실행되어 한 번 공격했습니다.
- `goblin`은 `Goblin` 객체라서 재정의한 `Act`가 실행되어 두 번 공격했습니다.
- `Goblin` 클래스에는 `Name`과 `Atk`를 다시 적지 않았습니다. 상속받은 멤버는 그대로 쓰고 다른 부분인 `Act`만 바꿨습니다.
- 공격 방식이 각 클래스 안으로 들어갔기 때문에 `Main`에는 `if`가 없습니다.

재정의할 때는 시그니처가 기반 메서드와 같아야 합니다. `Act(Player target)`를 `Act(Monster target)`처럼 매개변수 타입을 바꾸면 재정의가 아니라 다른 메서드가 되고, `override`를 붙였다면 재정의할 메서드가 없다는 빌드 오류가 납니다. 접근 제한자도 기반 메서드와 같은 `public`으로 적습니다.

### 13-3 다형성

기반 타입 변수에는 파생 객체를 담을 수 있습니다. `Monster m = new Goblin();`처럼 담은 뒤 `m.Act(player)`를 부르면 `Monster`의 `Act`와 `Goblin`의 `Act` 중 어느 쪽이 실행될까요? 답은 `Goblin`의 `Act`입니다. `virtual` 메서드는 변수의 타입이 아니라 **실제 객체의 타입**을 보고 실행할 메서드를 고릅니다.

같은 호출이 실제 객체에 따라 다른 동작을 하는 성질을 **다형성**이라고 합니다. 다형성 덕분에 여러 종류의 몬스터를 `Monster[]` 배열 하나에 담고 반복문에서 `Act`만 불러도 몬스터마다 자기 방식으로 공격합니다.

```csharp
using System;

class Player
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Monster
{
    public string Name { get; }
    public int Atk { get; }

    public Monster(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }

    public virtual void Act(Player target)
    {
        Console.WriteLine($"{Name}의 공격!");
        target.TakeDamage(Atk);
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 3)
    {
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 5)
    {
    }

    public override void Act(Player target)
    {
        Console.WriteLine($"{Name}의 연속 공격!");
        target.TakeDamage(Atk);
        target.TakeDamage(Atk);
    }
}

class Orc : Monster
{
    public Orc() : base("오크", 8)
    {
    }

    public override void Act(Player target)
    {
        Console.WriteLine($"{Name}의 강타!");
        target.TakeDamage(Atk * 2);
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 100);

        Monster m = new Goblin();
        m.Act(player);

        Console.WriteLine("--- 몬스터 턴 ---");
        Monster[] monsters = { new Slime(), new Goblin(), new Orc() };
        foreach (Monster monster in monsters)
        {
            monster.Act(player);
        }
    }
}
```

**실행 결과**

```text
고블린의 연속 공격!
  용사 HP 95
  용사 HP 90
--- 몬스터 턴 ---
슬라임의 공격!
  용사 HP 87
고블린의 연속 공격!
  용사 HP 82
  용사 HP 77
오크의 강타!
  용사 HP 61
```

- `Monster m = new Goblin();`의 `m.Act(player)`는 연속 공격을 했습니다. 변수 타입은 `Monster`지만 실제 객체는 `Goblin`이기 때문입니다.
- `Slime`은 `Act`를 재정의하지 않았으므로 `Monster`의 `Act`가 그대로 실행되어 일반 공격을 했습니다.
- 반복문 안에는 `monster.Act(player);` 한 줄뿐인데 세 몬스터가 모두 다르게 공격했습니다.
- 13-1과 같은 공격이 나왔지만, 이제 박쥐를 추가하려면 `Bat` 클래스를 만들어 배열에 넣기만 하면 됩니다. 반복문은 고치지 않습니다.

변수와 객체의 관계를 그림으로 보면 다음과 같습니다.

```text
 변수 m                          실제 객체
 타입: Monster                   타입: Goblin
┌────────────┐                ┌──────────────────────────┐
│   참조  ───┼──────────────▶ │ Name = "고블린"           │
└────────────┘                │ Atk  = 5                 │
                              │ Act  → Goblin의 Act 실행  │
                              └──────────────────────────┘

 m.Act(player)
   ① 빌드할 때: Monster 타입에 Act가 있는가?   → 있음, 통과
   ② 실행할 때: m이 가리키는 객체의 타입은?   → Goblin
   ③ Act는 virtual이므로 Goblin의 Act를 실행
```

변수의 타입과 실제 객체의 타입은 각자 맡은 일이 다릅니다.

| 무엇이 | 결정하는 것 |
|---|---|
| 변수의 타입 `Monster` | 이 변수로 부를 수 있는 멤버의 목록, 빌드할 때 검사 |
| 실제 객체의 타입 `Goblin` | `virtual` 메서드를 부를 때 실행되는 내용, 실행할 때 결정 |

변수의 타입이 부를 수 있는 멤버를 정한다는 것은 다음 코드에서 확인할 수 있습니다. `Goblin`에만 있는 `Steal` 메서드를 `Monster` 변수로 부르면 빌드 오류가 납니다. 실제 객체가 `Goblin`이어도 컴파일러는 변수 타입 `Monster`만 보고 검사하기 때문입니다.

```csharp
Monster m = new Goblin();
m.Steal();
```

**빌드 오류**

```text
error CS1061: 'Monster'에는 'Steal'에 대한 정의가 포함되어 있지 않고, 'Monster' 형식의 첫 번째 인수를 허용하는 액세스 가능한 확장 메서드 'Steal'이(가) 없습니다. using 지시문 또는 어셈블리 참조가 있는지 확인하세요.
```

`Monster` 변수로 `Goblin`만의 멤버를 쓰는 방법은 13-8과 13-9에서 다룹니다.

### 13-4 `override`를 빠뜨리면

파생 클래스에서 기반과 같은 이름의 메서드를 만들면서 `override`를 빠뜨리는 실수는 자주 나옵니다. 이 코드는 빌드는 되지만 경고가 나오고, 기반 타입 변수로 부를 때 엉뚱한 메서드가 실행됩니다.

```csharp
using System;

class Monster
{
    public string Name { get; }

    public Monster(string name)
    {
        Name = name;
    }

    public virtual void Act()
    {
        Console.WriteLine($"{Name}의 공격!");
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린")
    {
    }

    public void Act()
    {
        Console.WriteLine($"{Name}의 연속 공격!");
    }
}

class Program
{
    static void Main()
    {
        Goblin goblin = new Goblin();
        Monster m = goblin;

        goblin.Act();
        m.Act();
    }
}
```

**빌드 경고**

```text
Program.cs(24,17): warning CS0114: 'Goblin.Act()'은(는) 상속된 'Monster.Act()' 멤버를 숨깁니다. 현재 멤버가 해당 구현을 재정의하도록 하려면 override 키워드를 추가하세요. 그렇지 않으면 new 키워드를 추가하세요.
```

**실행 결과**

```text
고블린의 연속 공격!
고블린의 공격!
```

- `goblin.Act()`는 `Goblin` 변수로 불렀으므로 `Goblin`의 `Act`가 실행되었습니다.
- `m.Act()`는 같은 객체인데도 `Monster`의 `Act`가 실행되었습니다. `override`가 없으면 `Goblin`의 `Act`는 재정의가 아니라 이름만 같은 별개의 메서드가 되어, 기반 메서드를 **숨기기**만 합니다.
- 경고 메시지가 해결 방법을 알려 줍니다. `public void Act()`를 `public override void Act()`로 고치면 두 줄 모두 `고블린의 연속 공격!`이 나옵니다. 메시지에 나오는 `new` 키워드는 숨기기를 일부러 한다고 표시하는 방법인데, 이 과정에서는 쓰지 않습니다.

반대로 기반 메서드에 `virtual`을 빠뜨리고 파생 클래스에만 `override`를 붙이면 빌드 오류가 납니다. 바꿔도 된다고 허락하지 않은 메서드는 재정의할 수 없습니다.

```csharp
class Monster
{
    public void Act()
    {
    }
}

class Goblin : Monster
{
    public override void Act()
    {
    }
}
```

**빌드 오류**

```text
error CS0506: 'Goblin.Act()': 상속된 'Monster.Act()' 멤버는 virtual, abstract 또는 override로 표시되지 않았으므로 재정의할 수 없습니다.
```

`Monster`의 `Act`에 `virtual`을 붙이면 오류가 사라집니다. 네 가지 경우를 정리하면 다음과 같습니다.

| 기반 메서드 | 파생 메서드 | 결과 | 기반 타입 변수로 부르면 |
|---|---|---|---|
| `virtual` | `override` | 재정의, 정상 | 파생 메서드 실행 |
| `virtual` | 키워드 없음 | 경고 CS0114, 숨기기 | 기반 메서드 실행 |
| 키워드 없음 | `override` | 오류 CS0506 | 빌드 안 됨 |
| 키워드 없음 | 키워드 없음 | 경고 CS0108, 숨기기 | 기반 메서드 실행 |

빌드 경고는 실행을 막지 않기 때문에 그냥 넘어가기 쉽습니다. 오류 목록에 CS0114나 CS0108이 보이면 `override`를 빠뜨리지 않았는지 먼저 확인합니다.

### 13-5 `base.메서드()`

재정의한 메서드에서 기반 클래스의 동작을 그대로 쓰고 무언가를 덧붙이고 싶을 때가 있습니다. 박쥐는 일반 공격을 한 뒤 피를 빨아 자기 HP를 회복합니다. 일반 공격 코드를 `Bat`에 다시 적을 수도 있지만, 그러면 `Monster`의 공격 방식이 바뀔 때 두 곳을 고쳐야 합니다.

`base.메서드()`는 재정의하기 전의 기반 클래스 메서드를 부릅니다. Chapter 12의 `base(...)`가 기반 생성자를 부르는 것과 같은 `base`입니다. 아래 예제의 `Monster`에는 HP를 나타내는 `Hp` 프로퍼티를 추가했습니다.

```csharp
using System;

class Player
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Monster
{
    public string Name { get; }
    public int Hp { get; set; }
    public int Atk { get; }

    public Monster(string name, int hp, int atk)
    {
        Name = name;
        Hp = hp;
        Atk = atk;
    }

    public virtual void Act(Player target)
    {
        Console.WriteLine($"{Name}의 공격!");
        target.TakeDamage(Atk);
    }
}

class Bat : Monster
{
    public Bat() : base("박쥐", 15, 4)
    {
    }

    public override void Act(Player target)
    {
        base.Act(target);
        Hp += 3;
        Console.WriteLine($"{Name}가 피를 빨아 HP를 3 회복합니다. {Name} HP {Hp}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 100);
        Monster bat = new Bat();

        bat.Hp -= 6;
        Console.WriteLine($"용사의 공격! {bat.Name} HP {bat.Hp}");
        bat.Act(player);
    }
}
```

**실행 결과**

```text
용사의 공격! 박쥐 HP 9
박쥐의 공격!
  용사 HP 96
박쥐가 피를 빨아 HP를 3 회복합니다. 박쥐 HP 12
```

- `base.Act(target);`가 `Monster`의 `Act`를 실행해 `박쥐의 공격!`과 용사의 HP 줄이 나왔습니다.
- 그 뒤에 `Bat`이 덧붙인 회복 동작이 실행되어 박쥐의 HP가 9에서 12가 되었습니다. 일반 공격 코드는 `Monster`에만 있습니다.
- `bat` 변수의 타입은 `Monster`지만 실제 객체가 `Bat`이므로 `Bat`의 `Act`가 실행되었습니다.

`base.Act(target);`는 메서드 안 어디에나 둘 수 있습니다. 맨 앞에 두면 기반 동작 뒤에 덧붙이고, 맨 뒤에 두면 기반 동작 앞에 준비 동작을 넣습니다. `base.`를 빼고 `Act(target);`라고 적으면 자기 자신인 `Bat`의 `Act`를 다시 부르게 되어 끝없이 반복되므로 주의합니다.

### 13-6 프로퍼티도 재정의할 수 있다

`virtual`과 `override`는 프로퍼티에도 붙일 수 있습니다. 몬스터 목록을 출력할 때 일반 몬스터는 `[몬스터]`, 보스는 `[보스]`를 이름 앞에 붙여 봅니다. `Monster`에 `virtual` 프로퍼티 `Title`을 만들고, `BossMonster`에서 재정의합니다. Chapter 10의 계산되는 프로퍼티처럼 `get`에서 값을 돌려줍니다.

```csharp
using System;

class Monster
{
    public string Name { get; }
    public int Hp { get; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public virtual string Title
    {
        get
        {
            return "몬스터";
        }
    }
}

class BossMonster : Monster
{
    public BossMonster(string name, int hp) : base(name, hp)
    {
    }

    public override string Title
    {
        get
        {
            return "보스";
        }
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("슬라임", 20),
            new Monster("고블린", 30),
            new BossMonster("드래곤", 300)
        };

        foreach (Monster m in monsters)
        {
            Console.WriteLine($"[{m.Title}] {m.Name} HP {m.Hp}");
        }
    }
}
```

**실행 결과**

```text
[몬스터] 슬라임 HP 20
[몬스터] 고블린 HP 30
[보스] 드래곤 HP 300
```

- 배열은 `Monster[]`이고 출력 코드도 하나지만, 드래곤만 `[보스]`가 붙었습니다.
- `m.Title`을 읽을 때도 메서드처럼 실제 객체의 타입을 보고 `get`이 실행됩니다.
- 보스를 여러 종류 만들 때도 `BossMonster`를 상속하면 `Title`을 다시 적지 않아도 `[보스]`가 붙습니다.

### 13-7 모든 클래스의 기반 `object`와 `ToString()`

C#의 모든 클래스는 `object`라는 클래스를 상속합니다. `class Monster`처럼 `:`을 적지 않아도 자동으로 `object`의 파생 클래스가 됩니다. `object`에는 모든 객체가 갖는 메서드가 몇 개 있는데, 가장 많이 쓰는 것이 객체를 문자열로 바꾸는 `ToString()`입니다.

`ToString()`은 `object`에 `virtual`로 정의되어 있고, 기본 내용은 클래스 이름을 돌려주는 것입니다. `Console.WriteLine`에 객체를 넘기면 내부에서 `ToString()`을 불러 그 결과를 출력합니다. 문자열 보간 `$"{slime}"`도 마찬가지입니다. 그래서 `ToString()`을 재정의하면 객체를 바로 출력할 수 있습니다.

```csharp
using System;

class Player
{
    public string Name { get; }

    public Player(string name)
    {
        Name = name;
    }
}

class Monster
{
    public string Name { get; }
    public int Hp { get; }
    public int MaxHp { get; }

    public Monster(string name, int maxHp)
    {
        Name = name;
        MaxHp = maxHp;
        Hp = maxHp;
    }

    public override string ToString()
    {
        return $"{Name} HP {Hp}/{MaxHp}";
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사");
        Monster slime = new Monster("슬라임", 20);

        Console.WriteLine(player);
        Console.WriteLine(slime);
        Console.WriteLine($"전투 시작: {slime}");

        object[] things = { 100, "포션", slime };
        foreach (object thing in things)
        {
            Console.WriteLine(thing.ToString());
        }
    }
}
```

**실행 결과**

```text
Player
슬라임 HP 20/20
전투 시작: 슬라임 HP 20/20
100
포션
슬라임 HP 20/20
```

- `Player`는 `ToString()`을 재정의하지 않아서 `object`의 기본 동작대로 클래스 이름 `Player`가 출력되었습니다. 클래스가 `namespace HelloCSharp` 안에 있으면 `HelloCSharp.Player`처럼 네임스페이스 이름이 앞에 붙습니다.
- `Monster`는 `ToString()`을 재정의했으므로 `Console.WriteLine(slime)`이 `슬라임 HP 20/20`을 출력했습니다.
- 문자열 보간 안의 `{slime}`도 같은 `ToString()`을 불렀습니다.
- `object`는 모든 타입의 기반이라서 `object[]` 배열에 정수, 문자열, `Monster` 객체를 함께 담을 수 있습니다. `thing.ToString()`은 실제 객체의 `ToString()`을 실행하므로 각자 알맞은 문자열이 나왔습니다.

`ToString()`을 재정의할 때는 반드시 `public override string ToString()`으로 적습니다. `override`를 빠뜨리면 13-4와 같은 CS0114 경고가 나오고, `Console.WriteLine`은 여전히 클래스 이름을 출력합니다.

### 13-8 `is`로 타입 확인하기

기반 타입 변수에 어떤 파생 객체가 들어 있는지 알아야 할 때가 있습니다. `Character[]` 배열에 플레이어와 몬스터가 섞여 있고, 몬스터에게서만 보상 골드 `RewardGold`를 모으는 경우입니다. `RewardGold`는 `Monster`에만 있으므로 `Character` 변수로는 읽을 수 없습니다.

`is` 연산자는 객체가 어떤 타입인지 검사해 `true` 또는 `false`를 돌려줍니다. 파생 클래스의 객체는 기반 타입으로도 검사를 통과합니다. `c is Player`는 `c`가 가리키는 객체가 `Player`이거나 `Player`의 파생 클래스이면 `true`입니다.

`c is Monster m`처럼 뒤에 변수 이름을 붙이면 검사에 성공했을 때 그 객체를 `Monster` 타입 변수 `m`에 담아 줍니다. 검사와 꺼내기를 한 번에 하는 방법입니다.

```csharp
using System;

class Character
{
    public string Name { get; }

    public Character(string name)
    {
        Name = name;
    }
}

class Player : Character
{
    public int Level { get; }

    public Player(string name, int level) : base(name)
    {
        Level = level;
    }
}

class Monster : Character
{
    public int RewardGold { get; }

    public Monster(string name, int rewardGold) : base(name)
    {
        RewardGold = rewardGold;
    }
}

class Program
{
    static void Main()
    {
        Character[] characters =
        {
            new Player("용사", 5),
            new Monster("슬라임", 10),
            new Monster("고블린", 25)
        };

        int totalGold = 0;
        foreach (Character c in characters)
        {
            if (c is Player)
            {
                Console.WriteLine($"{c.Name}: 플레이어");
            }
            else if (c is Monster m)
            {
                Console.WriteLine($"{c.Name}: 몬스터, 보상 {m.RewardGold}G");
                totalGold += m.RewardGold;
            }
        }
        Console.WriteLine($"보상 합계: {totalGold}G");
    }
}
```

**실행 결과**

```text
용사: 플레이어
슬라임: 몬스터, 보상 10G
고블린: 몬스터, 보상 25G
보상 합계: 35G
```

- 첫 번째 요소는 `c is Player`가 `true`라서 `용사: 플레이어`가 나왔습니다.
- 나머지 두 요소는 `c is Monster m`이 `true`가 되어 `m`에 담겼고, `m.RewardGold`로 보상 골드를 읽었습니다.
- `m`은 `if` 블록 안에서만 쓸 수 있습니다. 검사에 실패하면 `m`에는 아무것도 담기지 않기 때문입니다.

`is`는 편리하지만 남용하면 13-1의 `if` 사슬로 돌아갑니다. "몬스터 종류마다 다르게 행동한다"는 `is Goblin`, `is Orc`로 나누지 말고 `Act`를 재정의해 다형성으로 풉니다. `is`는 보상 골드처럼 그 타입에만 있는 데이터를 꺼낼 때 씁니다.

### 13-9 캐스트와 `as`

파생 타입 객체를 기반 타입 변수에 담는 것을 **업캐스팅**이라고 합니다. `Character c = new Player(...);`처럼 언제나 안전하므로 따로 적을 것이 없습니다. 반대로 기반 타입 변수에 든 객체를 파생 타입 변수로 꺼내는 것을 **다운캐스팅**이라고 합니다. 안에 든 객체가 그 타입이 아닐 수 있으므로 직접 요청해야 합니다. 방법은 13-8의 `is` 말고도 두 가지가 더 있습니다.

- **캐스트** `(Monster)c`: Chapter 04에서 `(int)3.7`처럼 쓰던 문법과 같습니다. 객체가 `Monster`가 아니면 `InvalidCastException` 예외가 나고 프로그램이 멈춥니다.
- **`as`** `c as Monster`: 객체가 `Monster`이면 그 객체를, 아니면 `null`을 돌려줍니다. 결과를 쓰기 전에 `null`인지 검사합니다.

```csharp
using System;

class Character
{
    public string Name { get; }

    public Character(string name)
    {
        Name = name;
    }
}

class Player : Character
{
    public Player(string name) : base(name)
    {
    }
}

class Monster : Character
{
    public int RewardGold { get; }

    public Monster(string name, int rewardGold) : base(name)
    {
        RewardGold = rewardGold;
    }
}

class Program
{
    static void Main()
    {
        Character[] characters = { new Monster("슬라임", 10), new Player("용사") };

        foreach (Character c in characters)
        {
            Monster m = c as Monster;
            if (m != null)
            {
                Console.WriteLine($"{m.Name}: 보상 {m.RewardGold}G");
            }
            else
            {
                Console.WriteLine($"{c.Name}: Monster가 아닙니다.");
            }
        }

        Monster first = (Monster)characters[0];
        Console.WriteLine($"캐스트 성공: {first.Name}");

        Monster second = (Monster)characters[1];
        Console.WriteLine($"캐스트 성공: {second.Name}");
    }
}
```

**빌드 경고**

```text
Program.cs(38,25): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

**실행 결과**

```text
슬라임: 보상 10G
용사: Monster가 아닙니다.
캐스트 성공: 슬라임
Unhandled exception. System.InvalidCastException: Unable to cast object of type 'Player' to type 'Monster'.
   at Program.Main() in ...\Program.cs:line 52
```

- 반복문에서 슬라임은 `as`가 객체를 돌려주어 보상이 출력되었고, 용사는 `as`가 `null`을 돌려주어 `else` 쪽이 실행되었습니다.
- `(Monster)characters[0]`은 안에 든 객체가 `Monster`라서 성공했습니다.
- `(Monster)characters[1]`은 안에 든 객체가 `Player`라서 `InvalidCastException`이 나고 프로그램이 멈췄습니다. 메시지는 `'Player'` 타입 객체를 `'Monster'` 타입으로 바꿀 수 없다는 뜻이고, 마지막 줄의 `Program.cs:line 52`가 예외가 난 52번째 줄입니다.
- 38번째 줄의 CS8600 경고는 `as`의 결과가 `null`일 수 있다는 알림입니다. 바로 다음 줄에서 `null`인지 검사하므로 실행에는 문제가 없습니다. 이 경고를 없애는 방법은 Chapter 26에서 다룹니다.

세 방법을 비교하면 다음과 같습니다.

| 방법 | 객체가 그 타입일 때 | 객체가 그 타입이 아닐 때 | 쓰는 곳 |
|---|---|---|---|
| `c is Monster m` | `true`, `m`에 담김 | `false` | 확인과 꺼내기를 함께 할 때 |
| `(Monster)c` | 바뀐 참조 | `InvalidCastException` | 반드시 그 타입이라고 확신할 때 |
| `c as Monster` | 바뀐 참조 | `null` | 결과를 받아 `null` 검사를 할 때 |

예외를 처리하는 방법은 Chapter 14에서 다룹니다. 확신이 없을 때는 캐스트 대신 `is`나 `as`를 씁니다.

### 13-10 추상 클래스와 추상 메서드

지금까지의 `Monster`는 `new Monster("슬라임", 3)`처럼 직접 만들 수 있었습니다. 하지만 게임에 나오는 것은 언제나 슬라임, 고블린 같은 구체적인 몬스터이고 "그냥 몬스터"는 없습니다. 또 `Monster`의 `Act`에 기본 공격을 적어 두면, 새 몬스터를 만들면서 `Act` 재정의를 잊어도 빌드가 되어 실수를 알아채기 어렵습니다.

**추상 클래스**는 직접 객체를 만들 수 없고 상속해서만 쓰는 클래스입니다. `class` 앞에 `abstract`를 붙입니다. 추상 클래스 안에는 **추상 메서드**를 둘 수 있습니다. 추상 메서드는 `abstract`를 붙이고 본문 `{ }` 없이 `;`로 끝나는 메서드로, 파생 클래스가 반드시 `override`로 내용을 채워야 합니다. 필드, 프로퍼티, 생성자, 일반 메서드도 보통 클래스처럼 가질 수 있습니다.

```csharp
using System;

class Player
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

abstract class Monster
{
    public string Name { get; }
    public int Atk { get; }

    public Monster(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }

    public abstract void Act(Player target);
}

class Slime : Monster
{
    public Slime() : base("슬라임", 3)
    {
    }

    public override void Act(Player target)
    {
        Console.WriteLine($"{Name}의 몸통 박치기!");
        target.TakeDamage(Atk);
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 5)
    {
    }

    public override void Act(Player target)
    {
        Console.WriteLine($"{Name}의 연속 공격!");
        target.TakeDamage(Atk);
        target.TakeDamage(Atk);
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 100);
        Monster[] monsters = { new Slime(), new Goblin() };

        foreach (Monster m in monsters)
        {
            m.Act(player);
        }
    }
}
```

**실행 결과**

```text
슬라임의 몸통 박치기!
  용사 HP 97
고블린의 연속 공격!
  용사 HP 92
  용사 HP 87
```

- `Monster`는 `Name`, `Atk`, 생성자 같은 공통 코드를 가지면서 `Act`의 내용은 비워 두었습니다.
- `Slime`과 `Goblin`이 각자 `Act`를 채웠고, `Monster[]` 반복문에서 다형성이 그대로 동작했습니다.
- 추상 메서드는 자동으로 가상 메서드이므로 `virtual`을 따로 적지 않습니다.

추상 클래스로 `new`를 하면 빌드 오류 CS0144가 납니다.

```csharp
Monster m = new Monster("슬라임", 3);
```

**빌드 오류**

```text
error CS0144: 추상 형식 또는 인터페이스 'Monster'의 인스턴스를 만들 수 없습니다.
```

파생 클래스가 추상 메서드를 재정의하지 않으면 빌드 오류 CS0534가 납니다. 새 몬스터를 만들면서 `Act`를 잊으면 컴파일러가 바로 알려 주는 것입니다.

```csharp
class Slime : Monster
{
    public Slime() : base("슬라임", 3)
    {
    }
}
```

**빌드 오류**

```text
error CS0534: 'Slime'은(는) 상속된 추상 멤버 'Monster.Act(Player)'을(를) 구현하지 않습니다.
```

| 메서드 종류 | 본문 | 파생 클래스에서 |
|---|---|---|
| 일반 메서드 | 있음 | 재정의할 수 없음 |
| `virtual` 메서드 | 있음 | 재정의해도 되고 안 해도 됨 |
| `abstract` 메서드 | 없음 | 반드시 재정의해야 함 |

### 13-11 인터페이스

용사의 공격은 몬스터뿐 아니라 나무 상자에도 맞을 수 있습니다. 상자는 피해를 받아 부서지지만 이름도, 공격력도, 행동도 없으므로 `Player`나 `Monster`를 상속하는 것은 맞지 않습니다. 상자는 캐릭터가 아니기 때문입니다. 그래도 "피해를 받을 수 있다"는 점은 용사와 같아서, 공격하는 코드가 둘을 똑같이 다룰 수 있으면 좋겠습니다.

**인터페이스**는 클래스가 갖춰야 할 멤버의 목록입니다. "이 인터페이스를 따르는 클래스는 이 메서드를 반드시 가진다"는 약속이라고 생각하면 됩니다. `interface` 키워드로 정의하고 이름은 `I`로 시작합니다. 메서드는 본문 없이 반환형, 이름, 매개변수만 적고, 접근 제한자도 적지 않습니다.

클래스가 인터페이스를 따르겠다고 선언하고 그 멤버를 모두 만드는 것을 **구현**이라고 합니다. 상속과 같은 `:` 문법을 쓰고, 구현하는 메서드는 `public`이어야 합니다. `override`는 붙이지 않습니다.

```csharp
using System;

interface IDamageable
{
    void TakeDamage(int amount);
}

class Player : IDamageable
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Crate : IDamageable
{
    public int Durability { get; private set; }

    public Crate(int durability)
    {
        Durability = durability;
    }

    public void TakeDamage(int amount)
    {
        Durability = Math.Max(Durability - amount, 0);
        Console.WriteLine($"  상자 내구도 {Durability}");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 100);
        Crate crate = new Crate(10);

        player.TakeDamage(12);
        crate.TakeDamage(4);

        IDamageable target = crate;
        target.TakeDamage(7);
    }
}
```

**실행 결과**

```text
  용사 HP 88
  상자 내구도 6
  상자 내구도 0
```

- `Player`와 `Crate`는 서로 상속 관계가 없지만 둘 다 `IDamageable`을 구현해 `TakeDamage`를 가졌습니다.
- `IDamageable target = crate;`처럼 인터페이스 타입 변수에 그 인터페이스를 구현한 객체를 담을 수 있습니다. `target.TakeDamage(7)`은 실제 객체인 상자의 `TakeDamage`를 실행해 내구도가 0이 되었습니다.

인터페이스에 적은 멤버 중 하나라도 만들지 않으면 빌드 오류 CS0535가 납니다.

```csharp
class Crate : IDamageable
{
    public int Durability { get; private set; }
}
```

**빌드 오류**

```text
error CS0535: 'Crate'은(는) 'IDamageable.TakeDamage(int)' 인터페이스 멤버를 구현하지 않습니다.
```

인터페이스는 목록일 뿐이라서 `new IDamageable()`처럼 객체를 만들 수 없습니다. 시도하면 추상 클래스와 같은 CS0144 오류가 납니다.

### 13-12 인터페이스 타입으로 다루기

인터페이스도 타입이므로 배열의 요소 타입이나 메서드의 매개변수 타입으로 쓸 수 있습니다. `IDamageable[]` 배열에는 몬스터와 상자를 함께 담을 수 있고, `IDamageable[]`을 받는 메서드는 둘을 구분하지 않고 처리합니다. 폭탄이 터져 주변의 모든 대상에게 15의 피해를 주는 `Explode` 메서드를 만들어 봅니다.

```csharp
using System;

interface IDamageable
{
    void TakeDamage(int amount);
}

class Monster : IDamageable
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Crate : IDamageable
{
    public int Durability { get; private set; }

    public Crate(int durability)
    {
        Durability = durability;
    }

    public void TakeDamage(int amount)
    {
        Durability = Math.Max(Durability - amount, 0);
        Console.WriteLine($"  상자 내구도 {Durability}");
    }
}

class Program
{
    static void Explode(IDamageable[] targets)
    {
        Console.WriteLine("폭탄이 터졌습니다!");
        foreach (IDamageable target in targets)
        {
            target.TakeDamage(15);
        }
    }

    static void Main()
    {
        IDamageable[] targets =
        {
            new Monster("슬라임", 20),
            new Crate(10),
            new Monster("오크", 50),
            new Crate(30)
        };

        Explode(targets);
    }
}
```

**실행 결과**

```text
폭탄이 터졌습니다!
  슬라임 HP 5
  상자 내구도 0
  오크 HP 35
  상자 내구도 15
```

- `Explode`는 `IDamageable`이 무엇인지만 알고 `Monster`나 `Crate`는 모릅니다. 그래도 몬스터는 HP가 줄고 상자는 내구도가 줄었습니다.
- 내구도 10인 상자는 0이 되었고, 내구도 30인 상자는 15가 남았습니다. 각 객체가 자기 `TakeDamage`를 실행했기 때문입니다.
- 나중에 함정이나 바위처럼 피해를 받는 새 물체가 생겨도 `IDamageable`만 구현하면 `Explode`를 고치지 않고 그대로 쓸 수 있습니다.

### 13-13 여러 인터페이스 구현하기

클래스는 기반 클래스를 하나만 가질 수 있지만 인터페이스는 여러 개를 구현할 수 있습니다. 쉼표로 이어 적되, 기반 클래스가 있으면 반드시 맨 앞에 적습니다. `class Goblin : ILootable, Monster`처럼 순서를 바꾸면 `error CS1722: 기본 클래스 'Monster'은(는) 다른 모든 인터페이스보다 앞에 와야 합니다.` 오류가 납니다.

쓰러뜨리면 전리품을 주는 대상을 나타내는 `ILootable`을 추가합니다. 고블린은 `Monster`를 상속하면서 `ILootable`을 구현하고, 상자는 `IDamageable`과 `ILootable` 두 인터페이스를 구현합니다. 슬라임은 전리품이 없습니다.

```csharp
using System;

interface IDamageable
{
    void TakeDamage(int amount);
}

interface ILootable
{
    string GetLoot();
}

class Monster : IDamageable
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Goblin : Monster, ILootable
{
    public Goblin() : base("고블린", 30)
    {
    }

    public string GetLoot()
    {
        return "단검";
    }
}

class Crate : IDamageable, ILootable
{
    public int Durability { get; private set; }

    public Crate(int durability)
    {
        Durability = durability;
    }

    public void TakeDamage(int amount)
    {
        Durability = Math.Max(Durability - amount, 0);
        Console.WriteLine($"  상자 내구도 {Durability}");
    }

    public string GetLoot()
    {
        return "포션";
    }
}

class Program
{
    static void Main()
    {
        IDamageable[] targets = { new Monster("슬라임", 20), new Goblin(), new Crate(10) };

        foreach (IDamageable target in targets)
        {
            target.TakeDamage(30);
            if (target is ILootable loot)
            {
                Console.WriteLine($"  획득: {loot.GetLoot()}");
            }
        }
    }
}
```

**실행 결과**

```text
  슬라임 HP 0
  고블린 HP 0
  획득: 단검
  상자 내구도 0
  획득: 포션
```

- 세 대상 모두 `IDamageable`이라서 같은 배열에 담겨 피해를 받았습니다. `Goblin`은 `IDamageable`을 직접 적지 않았지만 기반 클래스 `Monster`가 구현했으므로 함께 물려받았습니다.
- `target is ILootable loot`는 객체가 `ILootable`을 구현했는지 검사합니다. 고블린과 상자만 통과해 전리품이 출력되었고, 슬라임은 건너뛰었습니다.
- `is`는 클래스뿐 아니라 인터페이스 타입에도 쓸 수 있습니다. "이 객체가 이 기능을 가졌는가"를 묻는 데 알맞습니다.

### 13-14 추상 클래스와 인터페이스 고르기

추상 클래스와 인터페이스는 둘 다 직접 객체를 만들 수 없고, 파생 클래스나 구현 클래스에 멤버를 강제하며, 그 타입의 변수로 여러 객체를 함께 다룰 수 있습니다. 차이는 다음과 같습니다.

| 기준 | 추상 클래스 | 인터페이스 |
|---|---|---|
| 공통 코드 | 필드, 생성자, 본문 있는 메서드를 가질 수 있음 | 멤버의 목록만 적음 |
| 한 클래스가 가질 수 있는 수 | 기반 클래스는 하나뿐 | 여러 개 구현 가능 |
| 나타내는 관계 | "~이다": 고블린은 몬스터이다 | "~할 수 있다": 상자는 피해를 받을 수 있다 |
| 묶는 대상 | 같은 종류의 클래스들 | 종류가 달라도 같은 기능을 가진 클래스들 |

고르는 기준은 다음과 같습니다.

- 같은 종류의 클래스들이 필드와 코드를 공유하면 추상 클래스로 만듭니다. `Monster`, `Item`이 그렇습니다.
- 종류가 다른 클래스들이 같은 기능을 가지면 인터페이스로 만듭니다. `IDamageable`, `ILootable`이 그렇습니다.
- 둘을 함께 쓰는 경우가 많습니다. 공통 뼈대는 추상 클래스에서 상속하고, 일부 클래스만 가진 기능은 인터페이스로 덧붙입니다.

상점 아이템으로 함께 쓰는 예를 봅니다. 모든 아이템은 이름과 가격, 정보 출력 기능을 공유하므로 추상 클래스 `Item`에 둡니다. 사용할 수 있는 아이템은 포션과 열쇠뿐이므로 `IUsable` 인터페이스로 표시합니다.

```csharp
using System;

interface IUsable
{
    void Use();
}

abstract class Item
{
    public string Name { get; }
    public int Price { get; }

    public Item(string name, int price)
    {
        Name = name;
        Price = price;
    }

    public void ShowInfo()
    {
        Console.WriteLine($"{Name} - {Price}G");
    }
}

class Potion : Item, IUsable
{
    public Potion() : base("포션", 50)
    {
    }

    public void Use()
    {
        Console.WriteLine("  HP를 30 회복합니다.");
    }
}

class Sword : Item
{
    public Sword() : base("검", 300)
    {
    }
}

class Key : Item, IUsable
{
    public Key() : base("열쇠", 100)
    {
    }

    public void Use()
    {
        Console.WriteLine("  잠긴 문을 엽니다.");
    }
}

class Program
{
    static void Main()
    {
        Item[] items = { new Potion(), new Sword(), new Key() };

        foreach (Item item in items)
        {
            item.ShowInfo();
            if (item is IUsable usable)
            {
                usable.Use();
            }
            else
            {
                Console.WriteLine("  사용할 수 없는 아이템입니다.");
            }
        }
    }
}
```

**실행 결과**

```text
포션 - 50G
  HP를 30 회복합니다.
검 - 300G
  사용할 수 없는 아이템입니다.
열쇠 - 100G
  잠긴 문을 엽니다.
```

- `ShowInfo`는 `Item`에 한 번만 적었는데 세 아이템이 모두 썼습니다. 추상 클래스가 공통 코드를 맡았습니다.
- 검은 `IUsable`을 구현하지 않아서 `is IUsable` 검사를 통과하지 못했습니다. 인터페이스가 "사용할 수 있다"는 기능을 표시했습니다.
- `Item`은 추상 메서드가 없어도 `abstract`를 붙일 수 있습니다. "그냥 아이템"을 `new`로 만들지 못하게 막는 효과가 있습니다.

.NET에도 미리 만들어진 인터페이스가 많습니다. 그중 `IComparable<T>`는 두 객체의 크기를 비교하는 메서드를 약속하는 인터페이스로, 정렬할 때 쓰입니다. `IComparable<T>`로 값을 비교하는 방법은 Chapter 16에서 다룹니다. 인터페이스 메서드에 본문을 적는 기능도 있지만 이 과정에서는 쓰지 않습니다.

## 연습문제

### 쉬움

#### 1. 울음소리 재정의

`Monster` 클래스에 이름 `Name`과 `virtual` 메서드 `Cry()`를 만드세요. 기본 울음소리는 `이름: 크르르...`입니다. `Slime`과 `Bat`은 `Monster`를 상속하고 `Cry()`를 재정의해 각각 `말랑말랑!`, `끼익끼익!`을 출력합니다. `Monster[]` 배열에 오크, 슬라임, 박쥐를 담고 반복문으로 `Cry()`를 부르세요.

**입력 예**

없음

**출력 예**

```text
오크: 크르르...
슬라임: 말랑말랑!
박쥐: 끼익끼익!
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public string Name { get; }

    public Monster(string name)
    {
        Name = name;
    }

    public virtual void Cry()
    {
        Console.WriteLine($"{Name}: 크르르...");
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임")
    {
    }

    public override void Cry()
    {
        Console.WriteLine($"{Name}: 말랑말랑!");
    }
}

class Bat : Monster
{
    public Bat() : base("박쥐")
    {
    }

    public override void Cry()
    {
        Console.WriteLine($"{Name}: 끼익끼익!");
    }
}

class Program
{
    static void Main()
    {
        Monster[] monsters = { new Monster("오크"), new Slime(), new Bat() };
        foreach (Monster m in monsters)
        {
            m.Cry();
        }
    }
}
```

오크는 `Monster` 객체라서 기본 `Cry`가, 슬라임과 박쥐는 재정의한 `Cry`가 실행됩니다. 반복문은 변수 타입이 `Monster`여도 실제 객체의 메서드를 부릅니다.

</details>

#### 2. 상태 출력에 덧붙이기

`Character`의 `virtual` 메서드 `ShowStatus()`는 이름과 HP를 한 줄씩 출력합니다. `Player`는 `Character`를 상속하고 레벨 `Level`을 더 가집니다. `Player`에서 `ShowStatus()`를 재정의하되, `base.ShowStatus()`로 이름과 HP를 출력한 뒤 레벨 줄을 덧붙이세요. 슬라임 캐릭터와 레벨 5 용사를 `Character[]`에 담아 출력합니다.

**입력 예**

없음

**출력 예**

```text
이름: 슬라임
HP: 20
이름: 용사
HP: 100
레벨: 5
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; }
    public int Hp { get; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public virtual void ShowStatus()
    {
        Console.WriteLine($"이름: {Name}");
        Console.WriteLine($"HP: {Hp}");
    }
}

class Player : Character
{
    public int Level { get; }

    public Player(string name, int hp, int level) : base(name, hp)
    {
        Level = level;
    }

    public override void ShowStatus()
    {
        base.ShowStatus();
        Console.WriteLine($"레벨: {Level}");
    }
}

class Program
{
    static void Main()
    {
        Character[] characters = { new Character("슬라임", 20), new Player("용사", 100, 5) };
        foreach (Character c in characters)
        {
            c.ShowStatus();
        }
    }
}
```

`base.ShowStatus()`가 `Character`의 내용을 실행하므로 이름과 HP 출력 코드를 `Player`에 다시 적지 않아도 됩니다.

</details>

#### 3. 아이템 바로 출력하기

이름 `Name`과 가격 `Price`를 가진 `Item` 클래스를 만들고 `ToString()`을 재정의해 `포션 50G` 형태의 문자열을 돌려주세요. 아이템 세 개를 배열에 담아 `Console.WriteLine(item)`으로 출력하고, 마지막에 문자열 보간으로 첫 번째 아이템을 출력합니다.

**입력 예**

없음

**출력 예**

```text
포션 50G
검 300G
방패 200G
첫 번째 아이템: 포션 50G
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public string Name { get; }
    public int Price { get; }

    public Item(string name, int price)
    {
        Name = name;
        Price = price;
    }

    public override string ToString()
    {
        return $"{Name} {Price}G";
    }
}

class Program
{
    static void Main()
    {
        Item[] items = { new Item("포션", 50), new Item("검", 300), new Item("방패", 200) };
        foreach (Item item in items)
        {
            Console.WriteLine(item);
        }
        Console.WriteLine($"첫 번째 아이템: {items[0]}");
    }
}
```

`Console.WriteLine(item)`과 `$"{items[0]}"` 모두 내부에서 `ToString()`을 부릅니다. `override`를 빠뜨리면 `Item`이라는 클래스 이름만 출력됩니다.

</details>

#### 4. 무기 공격력 합계

`Item`은 이름 `Name`만 가지고, `Weapon`은 `Item`을 상속해 공격력 `Atk`를 더 가집니다. 인벤토리 `Item[]`에 포션, 검, 열쇠, 도끼를 담고, `is`와 변수 이름을 함께 써서 무기이면 공격력을, 아니면 `무기가 아닙니다.`를 출력한 뒤 무기 공격력 합계를 출력하세요. 검의 공격력은 10, 도끼는 15입니다.

**입력 예**

없음

**출력 예**

```text
포션: 무기가 아닙니다.
검: 공격력 10
열쇠: 무기가 아닙니다.
도끼: 공격력 15
무기 공격력 합계: 25
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public string Name { get; }

    public Item(string name)
    {
        Name = name;
    }
}

class Weapon : Item
{
    public int Atk { get; }

    public Weapon(string name, int atk) : base(name)
    {
        Atk = atk;
    }
}

class Program
{
    static void Main()
    {
        Item[] inventory =
        {
            new Item("포션"),
            new Weapon("검", 10),
            new Item("열쇠"),
            new Weapon("도끼", 15)
        };

        int totalAtk = 0;
        foreach (Item item in inventory)
        {
            if (item is Weapon w)
            {
                Console.WriteLine($"{w.Name}: 공격력 {w.Atk}");
                totalAtk += w.Atk;
            }
            else
            {
                Console.WriteLine($"{item.Name}: 무기가 아닙니다.");
            }
        }
        Console.WriteLine($"무기 공격력 합계: {totalAtk}");
    }
}
```

`item is Weapon w`가 `true`이면 `w`로 `Atk`를 읽을 수 있습니다. `item.Atk`로는 읽을 수 없습니다. `item`의 타입이 `Item`이고 `Item`에는 `Atk`가 없기 때문입니다.

</details>

#### 5. 상호작용하는 물체

`Interact()` 메서드 하나를 가진 인터페이스 `IInteractable`을 만들고, 문 `Door`, 상자 `Chest`, 표지판 `Sign`이 구현하게 하세요. 표지판은 생성자로 받은 글을 보여 줍니다. `IInteractable[]` 배열에 세 물체를 담고 반복문으로 `Interact()`를 부르세요.

**입력 예**

없음

**출력 예**

```text
문이 열립니다.
상자에서 포션이 나왔습니다.
표지판: 마을 입구
```

<details><summary>정답</summary>

```csharp
using System;

interface IInteractable
{
    void Interact();
}

class Door : IInteractable
{
    public void Interact()
    {
        Console.WriteLine("문이 열립니다.");
    }
}

class Chest : IInteractable
{
    public void Interact()
    {
        Console.WriteLine("상자에서 포션이 나왔습니다.");
    }
}

class Sign : IInteractable
{
    public string Text { get; }

    public Sign(string text)
    {
        Text = text;
    }

    public void Interact()
    {
        Console.WriteLine($"표지판: {Text}");
    }
}

class Program
{
    static void Main()
    {
        IInteractable[] objects = { new Door(), new Chest(), new Sign("마을 입구") };
        foreach (IInteractable obj in objects)
        {
            obj.Interact();
        }
    }
}
```

세 클래스는 상속 관계가 없지만 같은 인터페이스를 구현했으므로 `IInteractable[]` 배열 하나에 담을 수 있습니다. 구현하는 `Interact`는 `public`이어야 합니다.

</details>

### 보통

#### 6. 도형 넓이

추상 클래스 `Shape`에 이름 `Name`과 추상 메서드 `double Area()`를 두고, 원 `Circle`과 직사각형 `Rectangle`이 상속해 넓이를 계산하게 하세요. 첫 줄에 원의 반지름, 둘째 줄에 직사각형의 가로와 세로를 입력받습니다. 두 도형을 `Shape[]`에 담아 넓이를 소수 둘째 자리까지 출력하고 합계도 출력하세요. 원주율은 `Math.PI`를 씁니다. `Math.PI`는 원주율 3.14159...를 담은 상수입니다.

**입력 예**

```text
3
4 5
```

**출력 예**

```text
원 넓이: 28.27
직사각형 넓이: 20.00
넓이 합계: 48.27
```

<details><summary>정답</summary>

```csharp
using System;

abstract class Shape
{
    public string Name { get; }

    public Shape(string name)
    {
        Name = name;
    }

    public abstract double Area();
}

class Circle : Shape
{
    public double Radius { get; }

    public Circle(double radius) : base("원")
    {
        Radius = radius;
    }

    public override double Area()
    {
        return Math.PI * Radius * Radius;
    }
}

class Rectangle : Shape
{
    public double Width { get; }
    public double Height { get; }

    public Rectangle(double width, double height) : base("직사각형")
    {
        Width = width;
        Height = height;
    }

    public override double Area()
    {
        return Width * Height;
    }
}

class Program
{
    static void Main()
    {
        string line1 = Console.ReadLine();
        string line2 = Console.ReadLine();
        double radius = double.Parse(line1);
        string[] rect = line2.Split(' ');

        Shape[] shapes =
        {
            new Circle(radius),
            new Rectangle(double.Parse(rect[0]), double.Parse(rect[1]))
        };

        double total = 0;
        foreach (Shape s in shapes)
        {
            double area = s.Area();
            Console.WriteLine($"{s.Name} 넓이: {area:F2}");
            total += area;
        }
        Console.WriteLine($"넓이 합계: {total:F2}");
    }
}
```

`Shape`는 넓이 계산 방법을 모르므로 `Area`를 추상 메서드로 두고, 각 도형이 자기 공식으로 채웁니다. 반복문은 도형 종류를 묻지 않고 `s.Area()`만 부릅니다.

</details>

#### 7. 스킬 사용하기

`Player`는 이름, HP, 최대 HP, MP를 가집니다. 인터페이스 `ISkill`에 `void Use(Player player)`를 두고 세 스킬을 구현하세요.

- 1번 `FireBall`: MP 10을 쓰고 `파이어볼! 적에게 30의 피해를 줍니다.`를 출력합니다.
- 2번 `HealSkill`: MP 5를 쓰고 HP를 20 회복하되 최대 HP를 넘지 않습니다. `힐! HP를 20 회복합니다.`를 출력합니다.
- 3번 `Guard`: MP를 쓰지 않고 `방어 자세를 취합니다.`를 출력합니다.

MP가 모자라면 `MP가 부족합니다.`만 출력합니다. 용사는 HP 60/100, MP 25로 시작합니다. 한 줄에 공백으로 구분된 스킬 번호를 입력받아 차례로 사용하고, 사용할 때마다 HP와 MP를 출력하세요.

**입력 예**

```text
1 2 1 1 3
```

**출력 예**

```text
파이어볼! 적에게 30의 피해를 줍니다.
  HP 60/100, MP 15
힐! HP를 20 회복합니다.
  HP 80/100, MP 10
파이어볼! 적에게 30의 피해를 줍니다.
  HP 80/100, MP 0
MP가 부족합니다.
  HP 80/100, MP 0
방어 자세를 취합니다.
  HP 80/100, MP 0
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public string Name { get; }
    public int Hp { get; set; }
    public int MaxHp { get; }
    public int Mp { get; set; }

    public Player(string name, int hp, int maxHp, int mp)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Mp = mp;
    }
}

interface ISkill
{
    void Use(Player player);
}

class FireBall : ISkill
{
    public void Use(Player player)
    {
        if (player.Mp < 10)
        {
            Console.WriteLine("MP가 부족합니다.");
            return;
        }
        player.Mp -= 10;
        Console.WriteLine("파이어볼! 적에게 30의 피해를 줍니다.");
    }
}

class HealSkill : ISkill
{
    public void Use(Player player)
    {
        if (player.Mp < 5)
        {
            Console.WriteLine("MP가 부족합니다.");
            return;
        }
        player.Mp -= 5;
        player.Hp = Math.Min(player.Hp + 20, player.MaxHp);
        Console.WriteLine("힐! HP를 20 회복합니다.");
    }
}

class Guard : ISkill
{
    public void Use(Player player)
    {
        Console.WriteLine("방어 자세를 취합니다.");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 60, 100, 25);
        ISkill[] skills = { new FireBall(), new HealSkill(), new Guard() };

        string input = Console.ReadLine();
        string[] parts = input.Split(' ');
        foreach (string part in parts)
        {
            int number = int.Parse(part);
            skills[number - 1].Use(player);
            Console.WriteLine($"  HP {player.Hp}/{player.MaxHp}, MP {player.Mp}");
        }
    }
}
```

`ISkill[]` 배열의 0, 1, 2번 칸에 스킬을 넣어 두면 입력한 번호에서 1을 뺀 인덱스로 스킬을 바로 찾을 수 있습니다. 어떤 스킬인지 `if`로 나누지 않아도 각 객체의 `Use`가 실행됩니다.

</details>

#### 8. `if` 사슬 없애기

13-1의 프로그램을 다형성으로 고치세요. `Monster`에 `virtual` 메서드 `Act(Player target)`를 두고 `Slime`, `Goblin`, `Orc` 클래스를 만들어 13-1과 같은 공격을 하게 합니다. 반복문 안에는 `m.Act(player);` 한 줄만 둡니다. 그다음 반복문을 고치지 않고 박쥐 `Bat`을 추가하세요. 박쥐는 공격력 4이고, 일반 공격 뒤 `박쥐가 천장으로 날아올라 숨습니다.`를 출력합니다.

**입력 예**

없음

**출력 예**

```text
슬라임의 공격!
  용사 HP 97
고블린의 연속 공격!
  용사 HP 92
  용사 HP 87
오크의 강타!
  용사 HP 71
박쥐의 공격!
  용사 HP 67
박쥐가 천장으로 날아올라 숨습니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public string Name { get; }
    public int Hp { get; private set; }

    public Player(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
        Console.WriteLine($"  {Name} HP {Hp}");
    }
}

class Monster
{
    public string Name { get; }
    public int Atk { get; }

    public Monster(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }

    public virtual void Act(Player target)
    {
        Console.WriteLine($"{Name}의 공격!");
        target.TakeDamage(Atk);
    }
}

class Slime : Monster
{
    public Slime() : base("슬라임", 3)
    {
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 5)
    {
    }

    public override void Act(Player target)
    {
        Console.WriteLine($"{Name}의 연속 공격!");
        target.TakeDamage(Atk);
        target.TakeDamage(Atk);
    }
}

class Orc : Monster
{
    public Orc() : base("오크", 8)
    {
    }

    public override void Act(Player target)
    {
        Console.WriteLine($"{Name}의 강타!");
        target.TakeDamage(Atk * 2);
    }
}

class Bat : Monster
{
    public Bat() : base("박쥐", 4)
    {
    }

    public override void Act(Player target)
    {
        base.Act(target);
        Console.WriteLine($"{Name}가 천장으로 날아올라 숨습니다.");
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player("용사", 100);
        Monster[] monsters = { new Slime(), new Goblin(), new Orc(), new Bat() };

        foreach (Monster m in monsters)
        {
            m.Act(player);
        }
    }
}
```

`Slime`은 일반 공격이라 재정의하지 않고, `Bat`은 `base.Act(target)`로 일반 공격을 한 뒤 한 줄을 덧붙입니다. 박쥐를 추가하면서 바꾼 것은 `Bat` 클래스와 배열의 `new Bat()`뿐입니다.

</details>

### 어려움

#### 9. 턴제 전투 다형성 버전

용사 한 명과 몬스터 세 마리가 싸우는 턴제 전투를 만드세요.

- `Character`는 이름, HP, 최대 HP, 공격력을 가지고, 피해를 받는 `TakeDamage`, 회복하는 `Heal`, HP가 0인지 알려 주는 프로퍼티 `IsDead`를 가집니다.
- 추상 클래스 `Monster`는 추상 메서드 `Act(Player target)`를 가집니다.
- 슬라임은 HP 20, 공격력 3으로 한 번 공격합니다. 고블린은 HP 30, 공격력 4로 두 번 공격합니다. 박쥐는 HP 20, 공격력 3으로 한 번 공격한 뒤 자기 HP를 2 회복합니다.
- 용사는 HP 60, 공격력 15입니다.
- 한 턴마다 공격할 몬스터 번호 1\~3을 입력받아 용사가 공격하고, 살아 있는 몬스터가 모두 한 번씩 행동합니다. 이미 쓰러진 몬스터를 고르면 `이미 쓰러진 몬스터입니다.`를 출력하고 턴을 넘기지 않고 다시 입력받습니다.
- 용사가 쓰러지면 `패배...`, 몬스터가 모두 쓰러지면 `승리!`를 출력합니다.
- 전투 반복문 안에서 몬스터의 종류를 검사하지 않습니다.

**입력 예**

```text
3
3
3
1
1
2
2
```

**출력 예**

```text
=== 1턴 ===
공격할 몬스터 번호: 3
용사의 공격! 박쥐 HP 5
슬라임의 몸통 박치기! 용사 HP 57
고블린의 연속 공격! 용사 HP 49
박쥐의 흡혈! 용사 HP 46, 박쥐 HP 7
=== 2턴 ===
공격할 몬스터 번호: 3
용사의 공격! 박쥐 HP 0
슬라임의 몸통 박치기! 용사 HP 43
고블린의 연속 공격! 용사 HP 35
=== 3턴 ===
공격할 몬스터 번호: 3
이미 쓰러진 몬스터입니다.
=== 3턴 ===
공격할 몬스터 번호: 1
용사의 공격! 슬라임 HP 5
슬라임의 몸통 박치기! 용사 HP 32
고블린의 연속 공격! 용사 HP 24
=== 4턴 ===
공격할 몬스터 번호: 1
용사의 공격! 슬라임 HP 0
고블린의 연속 공격! 용사 HP 16
=== 5턴 ===
공격할 몬스터 번호: 2
용사의 공격! 고블린 HP 15
고블린의 연속 공격! 용사 HP 8
=== 6턴 ===
공격할 몬스터 번호: 2
용사의 공격! 고블린 HP 0
승리!
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; }
    public int Hp { get; private set; }
    public int MaxHp { get; }
    public int Atk { get; }

    public Character(string name, int maxHp, int atk)
    {
        Name = name;
        MaxHp = maxHp;
        Hp = maxHp;
        Atk = atk;
    }

    public bool IsDead
    {
        get
        {
            return Hp == 0;
        }
    }

    public void TakeDamage(int amount)
    {
        Hp = Math.Max(Hp - amount, 0);
    }

    public void Heal(int amount)
    {
        Hp = Math.Min(Hp + amount, MaxHp);
    }
}

class Player : Character
{
    public Player(string name, int maxHp, int atk) : base(name, maxHp, atk)
    {
    }
}

abstract class Monster : Character
{
    public Monster(string name, int maxHp, int atk) : base(name, maxHp, atk)
    {
    }

    public abstract void Act(Player target);
}

class Slime : Monster
{
    public Slime() : base("슬라임", 20, 3)
    {
    }

    public override void Act(Player target)
    {
        target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 몸통 박치기! {target.Name} HP {target.Hp}");
    }
}

class Goblin : Monster
{
    public Goblin() : base("고블린", 30, 4)
    {
    }

    public override void Act(Player target)
    {
        target.TakeDamage(Atk);
        target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 연속 공격! {target.Name} HP {target.Hp}");
    }
}

class Bat : Monster
{
    public Bat() : base("박쥐", 20, 3)
    {
    }

    public override void Act(Player target)
    {
        target.TakeDamage(Atk);
        Heal(2);
        Console.WriteLine($"{Name}의 흡혈! {target.Name} HP {target.Hp}, {Name} HP {Hp}");
    }
}

class Program
{
    static bool AllDead(Monster[] monsters)
    {
        foreach (Monster m in monsters)
        {
            if (!m.IsDead)
            {
                return false;
            }
        }
        return true;
    }

    static void Main()
    {
        Player player = new Player("용사", 60, 15);
        Monster[] monsters = { new Slime(), new Goblin(), new Bat() };

        int turn = 1;
        while (!player.IsDead && !AllDead(monsters))
        {
            Console.WriteLine($"=== {turn}턴 ===");
            Console.Write("공격할 몬스터 번호: ");
            string input = Console.ReadLine();
            Monster target = monsters[int.Parse(input) - 1];
            if (target.IsDead)
            {
                Console.WriteLine("이미 쓰러진 몬스터입니다.");
                continue;
            }

            target.TakeDamage(player.Atk);
            Console.WriteLine($"{player.Name}의 공격! {target.Name} HP {target.Hp}");

            foreach (Monster m in monsters)
            {
                if (!m.IsDead)
                {
                    m.Act(player);
                }
            }
            turn++;
        }

        if (player.IsDead)
        {
            Console.WriteLine("패배...");
        }
        else
        {
            Console.WriteLine("승리!");
        }
    }
}
```

몬스터의 행동은 각 클래스의 `Act`에만 있고, 전투 반복문은 `m.Act(player)`를 부를 뿐입니다. 박쥐의 회복도 `Bat` 안에서 처리하므로 반복문은 박쥐가 회복한다는 것을 모릅니다. `IsDead`는 Chapter 10의 계산되는 프로퍼티이고, `AllDead`는 몬스터가 하나라도 살아 있으면 바로 `false`를 돌려줍니다. 이미 쓰러진 몬스터를 고르면 `continue`로 `turn++`을 건너뛰므로 턴 번호가 그대로 다시 나옵니다.

</details>

#### 10. 호출 결과 추적하기

다음 프로그램의 실행 결과를 예측해 적으세요. 각 줄이 어느 클래스의 메서드에서 나왔는지도 설명하세요.

```csharp
using System;

class Monster
{
    public virtual void Act()
    {
        Console.WriteLine("Monster.Act");
        Cry();
    }

    public virtual void Cry()
    {
        Console.WriteLine("Monster.Cry");
    }

    public void Roar()
    {
        Console.WriteLine("Monster.Roar");
    }
}

class Goblin : Monster
{
    public override void Act()
    {
        Console.WriteLine("Goblin.Act");
        base.Act();
    }

    public override void Cry()
    {
        Console.WriteLine("Goblin.Cry");
    }
}

class BossGoblin : Goblin
{
    public override void Cry()
    {
        base.Cry();
        Console.WriteLine("BossGoblin.Cry");
    }
}

class Program
{
    static void Main()
    {
        Monster a = new Goblin();
        Goblin b = new BossGoblin();
        Monster c = new Monster();

        a.Act();
        Console.WriteLine("--- 1");
        b.Act();
        Console.WriteLine("--- 2");
        c.Act();
        Console.WriteLine("--- 3");
        a.Roar();
        ((Monster)b).Cry();
    }
}
```

**입력 예**

없음

**출력 예**

`--- 1`, `--- 2`, `--- 3` 줄 사이에 나오는 줄을 모두 적습니다.

<details><summary>정답</summary>

```text
Goblin.Act
Monster.Act
Goblin.Cry
--- 1
Goblin.Act
Monster.Act
Goblin.Cry
BossGoblin.Cry
--- 2
Monster.Act
Monster.Cry
--- 3
Monster.Roar
Goblin.Cry
BossGoblin.Cry
```

- `a.Act()`: `a`의 실제 객체는 `Goblin`이므로 `Goblin.Act`가 실행됩니다. 그 안의 `base.Act()`가 `Monster.Act`를 부르고, `Monster.Act` 안의 `Cry()`는 `virtual`이라 실제 객체 `Goblin`의 `Cry`가 실행됩니다. 기반 클래스의 코드 안에서 부른 가상 메서드도 실제 객체를 따라갑니다.
- `b.Act()`: 실제 객체는 `BossGoblin`입니다. `BossGoblin`은 `Act`를 재정의하지 않았으므로 물려받은 `Goblin.Act`가 실행되고, `Monster.Act`를 거쳐 `Cry()`를 부르면 `BossGoblin.Cry`가 실행됩니다. `BossGoblin.Cry`는 `base.Cry()`로 `Goblin.Cry`를 먼저 부른 뒤 자기 줄을 출력합니다.
- `c.Act()`: 실제 객체가 `Monster`이므로 `Monster.Act`와 `Monster.Cry`가 실행됩니다.
- `a.Roar()`: `Roar`는 `virtual`이 아니고 재정의한 클래스도 없으므로 `Monster.Roar`가 실행됩니다.
- `((Monster)b).Cry()`: `Monster` 타입으로 캐스트해도 객체는 그대로 `BossGoblin`이므로 `b.Cry()`와 같은 결과가 나옵니다. 캐스트는 변수의 타입만 바꾸고 객체를 바꾸지 않습니다.

</details>

---

[<< 이전 문서](./12-inheritance.md) / [다음 문서 >>](./14-exception-handling.md)

[상위 문서로 돌아가기](./README.md)
