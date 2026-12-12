# Chapter 22 콘솔 텍스트 RPG 만들기

## 학습 목표

- 클래스와 프로퍼티로 캐릭터의 상태를 묶고 상태를 바꾸는 일을 메서드에 맡길 수 있다.
- 상속과 `override`로 몬스터마다 다른 행동을 만들 수 있다.
- 메뉴 입력, 행동, 반격, 판정을 반복하는 턴제 전투 루프를 만들 수 있다.
- 리스트와 람다, LINQ로 여러 몬스터와 전투 기록을 다룰 수 있다.
- 파일로 플레이어 상태를 저장하고 다음 실행에서 불러올 수 있다.
- 잘못된 입력과 망가진 세이브 파일을 처리할 수 있다.

## 본문

### 22-1 만들 게임과 구조

**RPG**는 Role-Playing Game의 줄임말로, 플레이어가 캐릭터 하나를 맡아 싸우고 성장시키며 진행하는 게임입니다. **텍스트 RPG**는 그림 없이 글자만으로 상태를 보여 주고, 플레이어가 숫자 메뉴를 골라 행동하는 RPG입니다. 화면의 원하는 자리에 그리거나 키를 실시간으로 읽을 필요가 없으므로 Chapter 21까지 배운 문법만으로 끝까지 만들 수 있습니다.

새 문법은 나오지 않습니다. 대신 클래스, 프로퍼티, 상속, 다형성, 예외 처리, 파일, 리스트, 람다, LINQ를 한 프로그램 안에서 함께 씁니다. 만들 게임의 규칙은 다음과 같습니다.

- 용사는 HP 30, ATK 8, DEF 2, 포션 1개로 시작합니다.
- 슬라임, 박쥐, 고블린과 차례로 싸웁니다.
- 매 턴 `1` 공격, `2` 포션, `3` 도망 가운데 하나를 고릅니다.
- 공격의 피해는 공격하는 쪽의 ATK에서 맞는 쪽의 DEF를 뺀 값이고, 최소 1입니다.
- 이기면 골드와 경험치를 받고, 경험치가 모이면 레벨이 오릅니다.
- 끝나면 용사의 상태를 파일에 저장하고, 다음 실행에서 이어서 시작합니다.

**턴**은 플레이어와 적이 한 번씩 행동하는 단위입니다. 게임은 한 턴마다 같은 네 단계를 되풀이합니다. 이렇게 출력, 입력, 갱신, 판정을 반복하는 구조를 **게임 루프**라고 합니다.

| 단계 | 할 일 | 이 게임에서 |
|---|---|---|
| 출력 | 지금 상태를 보여 준다 | `[용사 HP 27/30 포션 1] vs [슬라임 HP 13/20]` |
| 입력 | 플레이어의 선택을 읽는다 | 메뉴 번호 `1`\~`3` |
| 갱신 | 선택에 따라 값을 바꾼다 | 용사의 공격, 적의 반격 |
| 판정 | 끝났는지 검사한다 | 둘 다 살아 있으면 다시 출력부터, 한쪽 HP가 0이면 전투 종료 |

게임을 한 덩어리로 짜지 않고, 일을 나눠 맡을 클래스와 메서드를 정한 뒤 아래 순서로 하나씩 만듭니다. 단계마다 그때까지 만든 부분만으로 완성된 프로그램을 실행해 결과를 확인하고 다음 단계로 넘어갑니다.

| 단계 | 만드는 클래스·메서드 | 맡는 일 | 쓰는 문법 |
|---|---|---|---|
| 22-2 | `Character` | 이름과 능력치, 상태 줄 | 클래스 Chapter 09, 프로퍼티 Chapter 10, `ToString` 재정의 Chapter 13 |
| 22-3 | `TakeDamage`, `Heal` | 피해 받기, 회복 | `Math.Max`·`Math.Min` Chapter 04, 메서드 Chapter 08 |
| 22-4 | `Player`, `Monster` | 포션, 처치 보상 | 상속과 `base` Chapter 12 |
| 22-5 | `Slime`, `Goblin`, `Bat` | 몬스터마다 다른 행동 | `virtual`·`override` Chapter 13 |
| 22-6 | `InputHelper.ReadMenu` | 올바른 메뉴 번호가 들어올 때까지 다시 묻기 | `int.TryParse` Chapter 08, 정적 클래스 Chapter 11 |
| 22-7 | `Battle` | 한 몬스터와 싸우는 전투 루프 | 조건문 Chapter 05, 반복문 Chapter 06 |
| 22-8 | `AddGold`, `GainExp` | 골드, 경험치, 레벨 업 | `protected` Chapter 12 |
| 22-9 | `PrintSummary` | 연속 전투, 처치 수, 전투 기록 | `List<T>` Chapter 18, 람다 Chapter 19, LINQ Chapter 21 |
| 22-10 | `SavePlayer`, `LoadPlayer` | 파일 저장과 불러오기 | 예외 Chapter 16, 파일 Chapter 17 |
| 22-11 | `Main` | 전체를 한 판의 게임으로 묶기 | |

모든 클래스는 `Program.cs` 한 파일에 둡니다. Chapter 09처럼 클래스마다 파일을 나눠도 동작은 같습니다. 단계마다 새 콘솔 프로젝트를 만들거나, 한 프로젝트의 `Program.cs` 내용을 단계별 코드로 바꿔 가며 실행합니다.

### 22-2 `Character` 클래스

플레이어와 몬스터는 모두 이름 `Name`, 현재 HP `Hp`, 최대 HP `MaxHp`, 공격력 `Atk`, 방어력 `Def`를 가집니다. 같은 모양의 값 묶음이므로 `Character` 클래스 하나로 시작하고, 살아 있는지 알려 주는 `IsAlive`와 상태를 한 줄 글자로 만드는 `ToString()`을 더합니다.

다섯 값은 모두 Chapter 10의 `{ get; private set; }` 프로퍼티로 만듭니다. 어디서나 읽을 수 있지만 값을 바꾸는 코드는 `Character` 안에만 둘 수 있습니다. 게임 규칙을 거치지 않고 `hero.Hp = 999;`처럼 HP를 바꾸는 코드가 생기지 않게 하려는 것입니다.

생성자는 현재 HP와 최대 HP를 따로 받습니다. 새로 만드는 캐릭터는 둘이 같지만, 22-10에서 저장해 둔 용사를 불러올 때는 `18/30`처럼 다를 수 있기 때문입니다.

`IsAlive`는 Chapter 10의 계산되는 프로퍼티입니다. 값을 따로 저장하지 않고 읽을 때마다 `Hp > 0`을 계산하므로 HP가 바뀌면 저절로 따라 바뀝니다. 계산식 하나뿐이라 `get { return Hp > 0; }` 대신 Chapter 19의 식 본문 멤버로 `=> Hp > 0`이라고 썼습니다. 한 줄로 끝나는 `ToString()`과 이후의 짧은 메서드도 같은 모양으로 씁니다. `ToString()`은 Chapter 13에서 본 것처럼 `object`의 메서드를 재정의한 것입니다. `Console.WriteLine(hero)`처럼 객체를 그대로 출력하면 이 메서드가 돌려준 글자가 찍힙니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Program
{
    static void Main()
    {
        Character hero = new Character("용사", 30, 30, 8, 2);
        Character slime = new Character("슬라임", 20, 20, 5, 1);
        Character goblin = new Character("고블린", 0, 24, 4, 2);

        Console.WriteLine(hero);
        Console.WriteLine(slime);
        Console.WriteLine(goblin);
        Console.WriteLine($"{hero.Name} 생존: {hero.IsAlive}");
        Console.WriteLine($"{goblin.Name} 생존: {goblin.IsAlive}");
    }
}
```

**실행 결과**

```text
용사 HP 30/30 ATK 8 DEF 2
슬라임 HP 20/20 ATK 5 DEF 1
고블린 HP 0/24 ATK 4 DEF 2
용사 생존: True
고블린 생존: False
```

- 앞의 세 줄은 `Console.WriteLine`에 객체를 넘긴 결과입니다. 세 객체 모두 재정의한 `ToString()`의 모양으로 찍혔습니다.
- 고블린은 현재 HP `0`, 최대 HP `24`로 만들었습니다. 생성자가 두 값을 따로 받으므로 이런 상태도 만들 수 있습니다.
- `IsAlive`는 `bool`이라서 `True`, `False`로 찍힙니다. HP가 0인 고블린만 `False`입니다.

`Main`의 `Console.WriteLine(hero);` 바로 위에 `hero.Hp = 999;`를 넣고 빌드하면 아래 오류가 납니다. `set`이 `private`이므로 `Character` 바깥인 `Main`에서는 값을 넣을 수 없습니다.

**빌드 오류**

```text
Program.cs(33,9): error CS0272: set 접근자에 액세스할 수 없으므로 'Character.Hp' 속성 또는 인덱서는 이 컨텍스트에서 사용할 수 없습니다.
```

### 22-3 피해와 회복

HP는 바깥에서 바꿀 수 없으므로, HP를 깎고 채우는 일도 `Character` 안의 메서드가 맡습니다. 규칙은 두 가지입니다.

| 메서드 | 규칙 | 돌려주는 값 |
|---|---|---|
| `TakeDamage(int atk)` | 피해 = `atk - Def`, 최소 1. HP는 0 아래로 내려가지 않음 | 실제로 계산된 피해 |
| `Heal(int amount)` | HP에 `amount`를 더하되 `MaxHp`를 넘지 않음 | 없음 |

"최소 1"과 "0 아래로 내려가지 않음"은 둘 다 Chapter 04의 `Math.Max`로 씁니다. `Math.Max(a, b)`는 둘 중 큰 값이므로 `Math.Max(atk - Def, 1)`은 `atk - Def`가 1보다 작을 때 1이 됩니다. 반대로 "넘지 않음"은 작은 값을 고르는 `Math.Min`입니다.

```text
Math.Max(8 - 1, 1)   →  Math.Max(7, 1)    → 7     방어력보다 공격력이 클 때
Math.Max(1 - 2, 1)   →  Math.Max(-1, 1)   → 1     방어력이 더 클 때
Math.Max(13 - 99, 0) →  Math.Max(-86, 0)  → 0     HP가 0 아래로 내려갈 때
Math.Min(23 + 10, 30) → Math.Min(33, 30)  → 30    회복이 최대 HP를 넘을 때
```

`TakeDamage`의 이름은 "맞는 쪽"을 기준으로 붙였습니다. `slime.TakeDamage(hero.Atk)`는 "슬라임이 용사의 공격력으로 맞는다"는 뜻입니다. 피해량을 돌려주므로 부른 쪽에서 그 값으로 전투 문장을 찍을 수 있습니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Program
{
    static void Main()
    {
        Character hero = new Character("용사", 24, 30, 8, 2);
        Character slime = new Character("슬라임", 20, 20, 5, 1);

        int damage = slime.TakeDamage(hero.Atk);
        Console.WriteLine($"{hero.Name}의 공격! {slime.Name}에게 {damage} 피해");
        Console.WriteLine(slime);

        damage = hero.TakeDamage(1);
        Console.WriteLine($"공격력 1로 {hero.Name}에게 {damage} 피해");

        damage = slime.TakeDamage(100);
        Console.WriteLine($"공격력 100으로 {slime.Name}에게 {damage} 피해");
        Console.WriteLine($"{slime} 생존: {slime.IsAlive}");

        hero.Heal(10);
        Console.WriteLine($"10 회복 뒤 {hero}");
    }
}
```

**실행 결과**

```text
용사의 공격! 슬라임에게 7 피해
슬라임 HP 13/20 ATK 5 DEF 1
공격력 1로 용사에게 1 피해
공격력 100으로 슬라임에게 99 피해
슬라임 HP 0/20 ATK 5 DEF 1 생존: False
10 회복 뒤 용사 HP 30/30 ATK 8 DEF 2
```

- 첫 공격의 피해는 `8 - 1 = 7`이고 슬라임 HP는 `20 - 7 = 13`이 됩니다.
- 공격력 1은 용사의 방어력 2보다 작아 `1 - 2 = -1`이지만, 피해는 최소값 1이 되었습니다. 용사 HP는 `24`에서 `23`이 됩니다.
- 공격력 100의 피해는 99로 계산되지만, 슬라임 HP는 13에서 0으로 멈췄습니다. 그래서 `IsAlive`가 `False`입니다.
- 회복은 `23 + 10 = 33`이지만 최대 HP 30에서 멈췄습니다.

### 22-4 `Player`와 `Monster` 나누기

용사와 몬스터는 `Character`의 다섯 값을 똑같이 가지지만, 각자에게만 있는 것도 있습니다. 용사는 **포션**을 들고 다니며 마시면 HP를 10 회복합니다. 몬스터는 쓰러뜨렸을 때 주는 **처치 보상**인 골드와 경험치를 가집니다. 공통 부분은 `Character`에 두고, 다른 부분만 Chapter 12의 상속으로 덧붙입니다.

| 클래스 | 기반 클래스 | 더한 것 |
|---|---|---|
| `Player` | `Character` | `Potions`, `UsePotion()`, 회복량 상수 `PotionHeal` |
| `Monster` | `Character` | `RewardGold`, `RewardExp` |

파생 클래스의 생성자는 `: base(...)`로 `Character`의 생성자에 공통 값을 넘기고, 자기에게만 있는 값만 직접 넣습니다. 몬스터는 늘 HP가 가득 찬 채로 등장하므로 `Monster` 생성자는 HP를 하나만 받아 `base(name, hp, hp, atk, def)`처럼 현재 HP와 최대 HP 자리에 같은 값을 넘깁니다.

`UsePotion()`은 포션이 없으면 아무것도 하지 않고 `false`를 돌려줍니다. 포션이 있으면 하나 줄이고 `Heal`을 부른 뒤 `true`를 돌려줍니다. `Heal`은 `Character`의 `public` 메서드이므로 `Player` 안에서 그대로 부를 수 있습니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    const int PotionHeal = 10;

    public int Potions { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def, int potions)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
    }

    public bool UsePotion()
    {
        if (Potions == 0)
        {
            return false;
        }

        Potions--;
        Heal(PotionHeal);
        return true;
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사", 25, 30, 8, 2, 1);
        Monster goblin = new Monster("고블린", 24, 4, 2, 10, 10);

        Console.WriteLine($"{hero} 포션 {hero.Potions}");
        bool used = hero.UsePotion();
        Console.WriteLine($"포션 사용 {used}: {hero} 포션 {hero.Potions}");
        used = hero.UsePotion();
        Console.WriteLine($"포션 사용 {used}: {hero} 포션 {hero.Potions}");

        Console.WriteLine(goblin);
        Console.WriteLine($"처치 보상: 골드 {goblin.RewardGold} 경험치 {goblin.RewardExp}");
    }
}
```

**실행 결과**

```text
용사 HP 25/30 ATK 8 DEF 2 포션 1
포션 사용 True: 용사 HP 30/30 ATK 8 DEF 2 포션 0
포션 사용 False: 용사 HP 30/30 ATK 8 DEF 2 포션 0
고블린 HP 24/24 ATK 4 DEF 2
처치 보상: 골드 10 경험치 10
```

- 첫 `UsePotion()`은 `true`를 돌려주고 포션이 0개가 됩니다. HP는 `25 + 10 = 35`가 아니라 `Heal`의 규칙대로 30에서 멈췄습니다.
- 둘째 `UsePotion()`은 포션이 없어 `false`를 돌려주고 HP와 포션 수가 그대로입니다.
- `Player`와 `Monster`에는 `ToString()`이 없지만 `Character`에게 물려받은 것이 불려 상태 줄이 찍혔습니다.
- 고블린은 HP를 `24` 하나만 넘겼는데 `24/24`로 나옵니다. `Monster` 생성자가 같은 값을 두 자리에 넘겼기 때문입니다.

### 22-5 몬스터마다 다른 행동

몬스터는 자기 차례가 오면 행동합니다. 행동 방법은 종류마다 다르게 정합니다.

| 클래스 | 능력치 | 처치 보상 | 행동 |
|---|---|---|---|
| `Slime` | HP 20, ATK 5, DEF 1 | 골드 5, 경험치 6 | 한 번 공격 |
| `Goblin` | HP 24, ATK 4, DEF 2 | 골드 10, 경험치 10 | 두 번 연속 공격 |
| `Bat` | HP 12, ATK 6, DEF 0 | 골드 3, 경험치 4 | 한 번 공격한 뒤 자기 HP 2 회복 |

`Monster`에 기본 행동 `Act(Character target)`을 `virtual`로 만들고, 다르게 행동할 몬스터만 Chapter 13의 `override`로 바꿉니다. `Slime`은 기본 행동 그대로이므로 생성자만 있습니다. `Bat`은 기본 공격에 회복을 덧붙이므로 `base.Act(target)`로 `Monster`의 공격을 먼저 부르고 이어서 `Heal(2)`를 부릅니다.

`Act`는 `Character`를 받습니다. 용사는 `Player`이고 `Player`는 `Character`를 상속하므로 용사를 그대로 넘길 수 있습니다. 행동을 받는 쪽이 누구든 `TakeDamage`만 있으면 되기 때문입니다.

세 몬스터를 `Monster[]` 배열에 담고 같은 `monster.Act(hero)`를 부르면, 실제 객체의 종류에 맞는 `Act`가 실행됩니다. 박쥐의 회복이 보이도록 행동 전에 용사가 한 대씩 때립니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }

    public virtual void Act(Character target)
    {
        int damage = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 공격! {target.Name}에게 {damage} 피해");
    }
}

class Slime : Monster
{
    public Slime()
        : base("슬라임", 20, 5, 1, 5, 6)
    {
    }
}

class Goblin : Monster
{
    public Goblin()
        : base("고블린", 24, 4, 2, 10, 10)
    {
    }

    public override void Act(Character target)
    {
        int first = target.TakeDamage(Atk);
        int second = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 연속 공격! {target.Name}에게 {first} + {second} 피해");
    }
}

class Bat : Monster
{
    public Bat()
        : base("박쥐", 12, 6, 0, 3, 4)
    {
    }

    public override void Act(Character target)
    {
        base.Act(target);
        Heal(2);
        Console.WriteLine($"{Name}의 흡혈! {Name} HP {Hp}/{MaxHp}");
    }
}

class Program
{
    static void Main()
    {
        Character hero = new Character("용사", 30, 30, 8, 2);
        Monster[] monsters = { new Slime(), new Goblin(), new Bat() };

        foreach (Monster monster in monsters)
        {
            monster.TakeDamage(hero.Atk);
            monster.Act(hero);
        }
        Console.WriteLine(hero);
    }
}
```

**실행 결과**

```text
슬라임의 공격! 용사에게 3 피해
고블린의 연속 공격! 용사에게 2 + 2 피해
박쥐의 공격! 용사에게 4 피해
박쥐의 흡혈! 박쥐 HP 6/12
용사 HP 19/30 ATK 8 DEF 2
```

- `foreach` 안의 코드는 `monster.Act(hero)` 한 줄인데 세 줄의 행동이 모두 다르게 나왔습니다. 변수의 타입은 `Monster`이지만 실행되는 `Act`는 객체가 실제로 무엇인지로 정해지는 다형성입니다.
- 슬라임은 `override`가 없으므로 `Monster`의 `Act`가 실행되었습니다. 피해는 `5 - 2 = 3`입니다.
- 고블린은 `TakeDamage`를 두 번 불러 `4 - 2 = 2`씩 두 번 피해를 줍니다.
- 박쥐는 `base.Act`가 찍은 공격 줄 다음에 흡혈 줄이 나옵니다. 용사에게 맞아 `12 - 8 = 4`였던 HP가 2 회복되어 6이 되었습니다.
- 용사 HP는 `30 - 3 - 2 - 2 - 4 = 19`입니다.

### 22-6 입력 유틸

전투에서는 메뉴 번호를 여러 번 읽습니다. 플레이어는 `x`처럼 숫자가 아닌 글자나 `9`처럼 없는 번호를 넣을 수 있습니다. `int.Parse`를 쓰면 `x`에서 `FormatException`으로 프로그램이 멈추므로, 실패를 `bool`로 알려 주는 Chapter 08의 `int.TryParse`를 씁니다.

올바른 번호가 들어올 때까지 다시 묻는 일을 메서드 하나로 묶어 두면, 메뉴가 몇 개든 같은 메서드를 부르기만 하면 됩니다. 객체 없이 부르는 도우미 메서드이므로 Chapter 11의 정적 클래스 `InputHelper`에 둡니다.

| 매개변수 | 뜻 |
|---|---|
| `prompt` | 입력 전에 보여 줄 안내 글자 |
| `min`, `max` | 허용하는 번호의 범위 |

메서드는 `while (true)`로 계속 묻다가 숫자이면서 범위 안인 값이 들어오면 `return`으로 그 값을 돌려주며 끝납니다. 조건이 `int.TryParse(...) && value >= min && value <= max`이므로 숫자 변환에 실패하면 Chapter 04의 단락 평가로 뒤의 범위 검사는 하지 않습니다.

```csharp
using System;

static class InputHelper
{
    public static int ReadMenu(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();
            if (int.TryParse(text, out int value) && value >= min && value <= max)
            {
                return value;
            }
            Console.WriteLine($"{min}부터 {max}까지의 숫자를 입력하세요");
        }
    }
}

class Program
{
    static void Main()
    {
        int menu = InputHelper.ReadMenu("1.공격 2.포션 3.도망 > ", 1, 3);
        Console.WriteLine($"고른 메뉴: {menu}");
    }
}
```

**실행 결과** (입력: `abc`, `0`, `7`, `2`)

```text
1.공격 2.포션 3.도망 > abc
1부터 3까지의 숫자를 입력하세요
1.공격 2.포션 3.도망 > 0
1부터 3까지의 숫자를 입력하세요
1.공격 2.포션 3.도망 > 7
1부터 3까지의 숫자를 입력하세요
1.공격 2.포션 3.도망 > 2
고른 메뉴: 2
```

- `abc`는 숫자가 아니어서, `0`과 `7`은 범위 밖이어서 다시 물었습니다. 세 경우 모두 프로그램이 멈추지 않습니다.
- `2`가 들어오자 `ReadMenu`가 2를 돌려주고 `Main`이 그 값을 출력했습니다. `Main`은 잘못된 입력을 전혀 신경 쓰지 않습니다.
- `string text = Console.ReadLine();` 줄에는 빌드 경고 CS8600이 표시됩니다. Chapter 03에서 본 것처럼 입력이 없을 수도 있다는 알림이고 실행에는 문제가 없습니다.

### 22-7 전투 루프

이제 용사와 몬스터 하나가 싸우는 `Battle` 메서드를 만듭니다. `Main`처럼 `Program` 클래스 안의 `static` 메서드입니다. 이기면 `true`, 지거나 도망치면 `false`를 돌려주어, 다음 몬스터와 싸울지 부른 쪽이 정하게 합니다.

한 턴의 순서는 22-1의 게임 루프 그대로입니다.

1. 상태 줄을 출력합니다.
2. `InputHelper.ReadMenu`로 1\~3 가운데 하나를 읽습니다.
3. `1`이면 몬스터를 공격하고, `2`이면 포션을 마시고, `3`이면 그 자리에서 `return false;`로 전투를 끝냅니다.
4. 몬스터가 아직 살아 있으면 `enemy.Act(hero)`로 반격합니다.
5. `while`의 조건으로 돌아가 둘 다 살아 있으면 다음 턴을 진행합니다.

포션이 없는데 `2`를 고르면 아무 행동도 하지 않은 것이므로 턴을 쓰지 않아야 합니다. 이때는 Chapter 06의 `continue`로 반격을 건너뛰고 `while`의 처음으로 돌아갑니다. 잘못된 번호는 `ReadMenu` 안에서 다시 물으므로 `Battle`까지 오지 않습니다.

`while`이 끝났다면 둘 중 하나가 쓰러진 것입니다. 용사가 살아 있으면 승리, 아니면 패배입니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; private set; }
    public int Atk { get; private set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    const int PotionHeal = 10;

    public int Potions { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def, int potions)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
    }

    public bool UsePotion()
    {
        if (Potions == 0)
        {
            return false;
        }

        Potions--;
        Heal(PotionHeal);
        return true;
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }

    public virtual void Act(Character target)
    {
        int damage = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 공격! {target.Name}에게 {damage} 피해");
    }
}

class Slime : Monster
{
    public Slime()
        : base("슬라임", 20, 5, 1, 5, 6)
    {
    }
}

static class InputHelper
{
    public static int ReadMenu(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();
            if (int.TryParse(text, out int value) && value >= min && value <= max)
            {
                return value;
            }
            Console.WriteLine($"{min}부터 {max}까지의 숫자를 입력하세요");
        }
    }
}

class Program
{
    static bool Battle(Player hero, Monster enemy)
    {
        Console.WriteLine($"{enemy.Name} 등장!");

        while (hero.IsAlive && enemy.IsAlive)
        {
            Console.WriteLine($"[{hero.Name} HP {hero.Hp}/{hero.MaxHp} 포션 {hero.Potions}] vs [{enemy.Name} HP {enemy.Hp}/{enemy.MaxHp}]");
            int menu = InputHelper.ReadMenu("1.공격 2.포션 3.도망 > ", 1, 3);

            if (menu == 1)
            {
                int damage = enemy.TakeDamage(hero.Atk);
                Console.WriteLine($"{hero.Name}의 공격! {enemy.Name}에게 {damage} 피해");
            }
            else if (menu == 2)
            {
                if (!hero.UsePotion())
                {
                    Console.WriteLine("포션이 없습니다");
                    continue;
                }
                Console.WriteLine($"포션을 마셨다! HP {hero.Hp}/{hero.MaxHp}");
            }
            else
            {
                Console.WriteLine("도망쳤다");
                return false;
            }

            if (enemy.IsAlive)
            {
                enemy.Act(hero);
            }
        }

        if (hero.IsAlive)
        {
            Console.WriteLine($"승리! {enemy.Name} 처치");
            return true;
        }

        Console.WriteLine($"패배... {hero.Name} 쓰러짐");
        return false;
    }

    static void Main()
    {
        Player hero = new Player("용사", 30, 30, 8, 2, 1);
        bool won = Battle(hero, new Slime());
        Console.WriteLine($"Battle의 반환값: {won}");
    }
}
```

**실행 결과** (입력: `1`, `x`, `9`, `1`, `1`)

```text
슬라임 등장!
[용사 HP 30/30 포션 1] vs [슬라임 HP 20/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 27/30 포션 1] vs [슬라임 HP 13/20]
1.공격 2.포션 3.도망 > x
1부터 3까지의 숫자를 입력하세요
1.공격 2.포션 3.도망 > 9
1부터 3까지의 숫자를 입력하세요
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 24/30 포션 1] vs [슬라임 HP 6/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
승리! 슬라임 처치
Battle의 반환값: True
```

- `[ ... ] vs [ ... ]` 줄이 세 번 나왔으므로 턴은 세 번 진행되었습니다. 한 번의 `while` 반복이 한 턴입니다.
- `x`와 `9`는 `ReadMenu` 안에서 다시 물었습니다. 상태 줄이 새로 찍히지 않았고 슬라임도 반격하지 않았으므로 턴을 쓰지 않은 것입니다.
- 마지막 공격으로 슬라임 HP가 0이 되어 `enemy.IsAlive`가 `false`이므로 반격이 없습니다. `while` 조건도 거짓이 되어 반복이 끝나고 승리 줄이 찍혔습니다.
- `Battle`은 `Player`와 `Monster`만 압니다. `new Slime()` 대신 `new Goblin()`을 넘겨도 `Battle`은 고칠 곳이 없습니다.

### 22-8 보상과 성장

몬스터를 쓰러뜨리면 용사가 골드와 경험치를 받고, 경험치가 모이면 **레벨**이 오릅니다. `Player`에 세 값을 더합니다.

| 멤버 | 하는 일 |
|---|---|
| `Gold`, `Exp`, `Level` | 가진 골드, 모은 경험치, 레벨 |
| `AddGold(int amount)` | 골드를 늘림 |
| `GainExp(int amount)` | 경험치를 늘리고, 레벨 업 조건을 넘으면 레벨을 올림 |

레벨 업 규칙은 "경험치가 `Level * 10` 이상이 되면 그만큼 빼고 레벨 1 증가, 최대 HP 5 증가, 공격력 2 증가, HP 모두 회복"으로 정합니다. 한 번에 경험치를 많이 받으면 레벨이 여러 번 오를 수 있으므로 `if`가 아니라 `while`로 검사합니다.

레벨 업은 `Player`가 `MaxHp`와 `Atk`를 바꿔야 합니다. 그런데 두 값은 `Character`에서 `private set`이므로 파생 클래스인 `Player`에서도 바꿀 수 없고, 바꾸려 하면 22-2와 같은 CS0272 오류가 납니다. 그래서 두 프로퍼티의 `set`을 Chapter 12의 `protected`로 바꿉니다. 바깥에서는 여전히 바꿀 수 없고 파생 클래스 안에서만 바꿀 수 있습니다. `Hp`는 `Heal(MaxHp)`로 채우면 되므로 `private set`을 그대로 둡니다.

`Player`의 생성자는 저장한 용사를 불러올 때를 위해 골드, 경험치, 레벨도 받습니다. `ToString()`도 `Player`에서 다시 재정의해 `base.ToString()`이 만든 줄 뒤에 레벨, 경험치, 골드, 포션을 붙입니다.

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    const int PotionHeal = 10;

    public int Potions { get; private set; }
    public int Gold { get; private set; }
    public int Exp { get; private set; }
    public int Level { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def,
        int potions, int gold, int exp, int level)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
        Gold = gold;
        Exp = exp;
        Level = level;
    }

    public bool UsePotion()
    {
        if (Potions == 0)
        {
            return false;
        }

        Potions--;
        Heal(PotionHeal);
        return true;
    }

    public void AddGold(int amount) => Gold += amount;

    public void GainExp(int amount)
    {
        Exp += amount;
        while (Exp >= Level * 10)
        {
            Exp -= Level * 10;
            Level++;
            MaxHp += 5;
            Atk += 2;
            Heal(MaxHp);
            Console.WriteLine($"레벨 업! Lv {Level} 최대 HP {MaxHp} ATK {Atk}");
        }
    }

    public override string ToString()
    {
        return $"{base.ToString()} Lv {Level} EXP {Exp}/{Level * 10} 골드 {Gold} 포션 {Potions}";
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사", 20, 30, 8, 2, 1, 0, 0, 1);
        Console.WriteLine(hero);

        hero.AddGold(5);
        hero.GainExp(6);
        Console.WriteLine(hero);

        hero.AddGold(3);
        hero.GainExp(4);
        Console.WriteLine(hero);

        hero.GainExp(50);
        Console.WriteLine(hero);
    }
}
```

**실행 결과**

```text
용사 HP 20/30 ATK 8 DEF 2 Lv 1 EXP 0/10 골드 0 포션 1
용사 HP 20/30 ATK 8 DEF 2 Lv 1 EXP 6/10 골드 5 포션 1
레벨 업! Lv 2 최대 HP 35 ATK 10
용사 HP 35/35 ATK 10 DEF 2 Lv 2 EXP 0/20 골드 8 포션 1
레벨 업! Lv 3 최대 HP 40 ATK 12
레벨 업! Lv 4 최대 HP 45 ATK 14
용사 HP 45/45 ATK 14 DEF 2 Lv 4 EXP 0/40 골드 8 포션 1
```

- 상태 줄 앞부분은 `Character`의 `ToString()`이, `Lv`부터는 `Player`가 덧붙인 부분입니다.
- 경험치 6은 레벨 1의 기준 10에 못 미쳐 그대로 쌓였습니다. 4를 더 받아 10이 되자 레벨 2가 되고, 기준만큼 빠져 `0/20`이 되었습니다. HP도 최대 HP 35까지 모두 찼습니다.
- 경험치 50을 한 번에 받자 `while`이 두 번 돌았습니다. 레벨 2의 기준 20을 빼서 30이 남고, 레벨 3의 기준 30을 빼서 0이 되었습니다.

### 22-9 여러 몬스터와 연속 전투

이제 몬스터 여러 마리를 차례로 상대합니다. 한 판에 만날 몬스터를 **스테이지**라고 부르고, Chapter 18의 `List<Monster>`에 `Add`로 담습니다. 배열과 달리 개수를 미리 정하지 않아도 되므로 몬스터를 늘리거나 줄이기 쉽습니다. `foreach`로 하나씩 꺼내 `Battle`을 부르다가 `false`가 오면 `break`로 멈춥니다.

`Battle`에는 두 가지가 더해집니다. 이기면 `hero.AddGold`와 `hero.GainExp`로 보상을 주고, 전투 결과를 한 줄씩 남길 `List<string> log`를 매개변수로 받아 `log.Add`로 기록합니다.

스테이지가 끝나면 `PrintSummary`가 정리해 출력합니다. 쓰는 것은 Chapter 19의 람다와 Chapter 21의 LINQ입니다.

| 코드 | 결과 |
|---|---|
| `stage.Count(m => !m.IsAlive)` | 쓰러진 몬스터 수. 괄호 안 조건을 받는 LINQ의 `Count` 메서드이며, 리스트의 `Count` 프로퍼티와 다름 |
| `stage.Where(m => !m.IsAlive).OrderByDescending(m => m.Atk).FirstOrDefault()` | 쓰러진 몬스터를 공격력이 높은 순으로 세운 뒤 첫 번째. 하나도 없으면 `null` |
| `log.ForEach(line => Console.WriteLine(line))` | 기록을 한 줄씩 출력 |

한 마리도 쓰러뜨리지 못하면 `FirstOrDefault`가 `null`을 돌려주므로, 결과를 쓰기 전에 `strongest != null`을 검사합니다. 빌드하면 22-6의 `ReadLine` 줄에 더해 `FirstOrDefault` 줄에도 같은 CS8600 경고가 붙습니다. `null`이 올 수 있는 값을 `Monster` 변수에 담는다는 알림이며, 바로 아래에서 `null`을 검사하므로 실행에는 문제가 없습니다. 이 경고를 없애는 방법은 Chapter 28에서 다룹니다.

**빌드 경고**

```text
Program.cs(153,27): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
Program.cs(225,29): warning CS8600: null 리터럴 또는 가능한 null 값을 null을 허용하지 않는 형식으로 변환하는 중입니다.
```

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    const int PotionHeal = 10;

    public int Potions { get; private set; }
    public int Gold { get; private set; }
    public int Exp { get; private set; }
    public int Level { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def,
        int potions, int gold, int exp, int level)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
        Gold = gold;
        Exp = exp;
        Level = level;
    }

    public bool UsePotion()
    {
        if (Potions == 0)
        {
            return false;
        }

        Potions--;
        Heal(PotionHeal);
        return true;
    }

    public void AddGold(int amount) => Gold += amount;

    public void GainExp(int amount)
    {
        Exp += amount;
        while (Exp >= Level * 10)
        {
            Exp -= Level * 10;
            Level++;
            MaxHp += 5;
            Atk += 2;
            Heal(MaxHp);
            Console.WriteLine($"레벨 업! Lv {Level} 최대 HP {MaxHp} ATK {Atk}");
        }
    }

    public override string ToString()
    {
        return $"{base.ToString()} Lv {Level} EXP {Exp}/{Level * 10} 골드 {Gold} 포션 {Potions}";
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }

    public virtual void Act(Character target)
    {
        int damage = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 공격! {target.Name}에게 {damage} 피해");
    }
}

class Slime : Monster
{
    public Slime()
        : base("슬라임", 20, 5, 1, 5, 6)
    {
    }
}

class Goblin : Monster
{
    public Goblin()
        : base("고블린", 24, 4, 2, 10, 10)
    {
    }

    public override void Act(Character target)
    {
        int first = target.TakeDamage(Atk);
        int second = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 연속 공격! {target.Name}에게 {first} + {second} 피해");
    }
}

class Bat : Monster
{
    public Bat()
        : base("박쥐", 12, 6, 0, 3, 4)
    {
    }

    public override void Act(Character target)
    {
        base.Act(target);
        Heal(2);
        Console.WriteLine($"{Name}의 흡혈! {Name} HP {Hp}/{MaxHp}");
    }
}

static class InputHelper
{
    public static int ReadMenu(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();
            if (int.TryParse(text, out int value) && value >= min && value <= max)
            {
                return value;
            }
            Console.WriteLine($"{min}부터 {max}까지의 숫자를 입력하세요");
        }
    }
}

class Program
{
    static Player NewHero()
    {
        return new Player("용사", 30, 30, 8, 2, 1, 0, 0, 1);
    }

    static bool Battle(Player hero, Monster enemy, List<string> log)
    {
        Console.WriteLine($"{enemy.Name} 등장!");

        while (hero.IsAlive && enemy.IsAlive)
        {
            Console.WriteLine($"[{hero.Name} HP {hero.Hp}/{hero.MaxHp} 포션 {hero.Potions}] vs [{enemy.Name} HP {enemy.Hp}/{enemy.MaxHp}]");
            int menu = InputHelper.ReadMenu("1.공격 2.포션 3.도망 > ", 1, 3);

            if (menu == 1)
            {
                int damage = enemy.TakeDamage(hero.Atk);
                Console.WriteLine($"{hero.Name}의 공격! {enemy.Name}에게 {damage} 피해");
            }
            else if (menu == 2)
            {
                if (!hero.UsePotion())
                {
                    Console.WriteLine("포션이 없습니다");
                    continue;
                }
                Console.WriteLine($"포션을 마셨다! HP {hero.Hp}/{hero.MaxHp}");
            }
            else
            {
                Console.WriteLine("도망쳤다");
                log.Add($"{enemy.Name}에게서 도망");
                return false;
            }

            if (enemy.IsAlive)
            {
                enemy.Act(hero);
            }
        }

        if (hero.IsAlive)
        {
            Console.WriteLine($"승리! {enemy.Name} 처치, 골드 {enemy.RewardGold} 경험치 {enemy.RewardExp}");
            hero.AddGold(enemy.RewardGold);
            hero.GainExp(enemy.RewardExp);
            log.Add($"{enemy.Name} 처치");
            return true;
        }

        Console.WriteLine($"패배... {hero.Name} 쓰러짐");
        log.Add($"{enemy.Name}에게 패배");
        return false;
    }

    static void PrintSummary(List<Monster> stage, List<string> log)
    {
        int defeated = stage.Count(m => !m.IsAlive);
        Console.WriteLine($"처치한 몬스터: {defeated}마리");

        Monster strongest = stage.Where(m => !m.IsAlive).OrderByDescending(m => m.Atk).FirstOrDefault();
        if (strongest != null)
        {
            Console.WriteLine($"가장 강한 상대: {strongest.Name} ATK {strongest.Atk}");
        }

        Console.WriteLine("[전투 기록]");
        log.ForEach(line => Console.WriteLine(line));
    }

    static void Main()
    {
        Player hero = NewHero();
        Console.WriteLine(hero);

        List<Monster> stage = new List<Monster>();
        stage.Add(new Slime());
        stage.Add(new Bat());
        stage.Add(new Goblin());

        List<string> log = new List<string>();
        foreach (Monster monster in stage)
        {
            if (!Battle(hero, monster, log))
            {
                break;
            }
        }

        PrintSummary(stage, log);
    }
}
```

**실행 결과** (입력: `1`, `1`, `1`, `1`, `1`, `3`)

```text
용사 HP 30/30 ATK 8 DEF 2 Lv 1 EXP 0/10 골드 0 포션 1
슬라임 등장!
[용사 HP 30/30 포션 1] vs [슬라임 HP 20/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 27/30 포션 1] vs [슬라임 HP 13/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 24/30 포션 1] vs [슬라임 HP 6/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
승리! 슬라임 처치, 골드 5 경험치 6
박쥐 등장!
[용사 HP 24/30 포션 1] vs [박쥐 HP 12/12]
1.공격 2.포션 3.도망 > 1
용사의 공격! 박쥐에게 8 피해
박쥐의 공격! 용사에게 4 피해
박쥐의 흡혈! 박쥐 HP 6/12
[용사 HP 20/30 포션 1] vs [박쥐 HP 6/12]
1.공격 2.포션 3.도망 > 1
용사의 공격! 박쥐에게 8 피해
승리! 박쥐 처치, 골드 3 경험치 4
레벨 업! Lv 2 최대 HP 35 ATK 10
고블린 등장!
[용사 HP 35/35 포션 1] vs [고블린 HP 24/24]
1.공격 2.포션 3.도망 > 3
도망쳤다
처치한 몬스터: 2마리
가장 강한 상대: 박쥐 ATK 6
[전투 기록]
슬라임 처치
박쥐 처치
고블린에게서 도망
```

- 슬라임과 박쥐를 이긴 뒤 보상이 쌓였고, 경험치가 `6 + 4 = 10`이 되어 고블린을 만나기 전에 레벨 2가 되었습니다. 고블린 전투의 상태 줄이 `35/35`인 이유입니다.
- 고블린에게서 도망치자 `Battle`이 `false`를 돌려주고 `foreach`가 `break`로 끝났습니다.
- 처치 수는 2입니다. 도망친 고블린은 HP가 남아 있으므로 `!m.IsAlive`에 걸리지 않습니다.
- 쓰러진 몬스터는 ATK 5인 슬라임과 ATK 6인 박쥐이고, 공격력이 높은 박쥐가 가장 강한 상대로 나왔습니다.
- 전투 기록은 `log`에 넣은 순서대로 찍혔습니다.

### 22-10 저장과 불러오기

게임을 끝내도 용사의 성장이 남으려면 상태를 파일에 저장해야 합니다. 저장 형식은 Chapter 17의 `키=값` 줄입니다. 값마다 이름이 붙어 있어 메모장으로 열어도 무엇인지 알 수 있고, 줄의 순서가 바뀌어도 키로 찾으므로 문제가 없습니다.

| 메서드 | 하는 일 |
|---|---|
| `SavePlayer(path, hero)` | 아홉 값을 `Name=용사` 같은 줄로 만들어 `File.WriteAllLines`로 저장 |
| `ReadValue(lines, key)` | 각 줄을 `Split('=')`로 나눠 키가 같은 줄의 값을 돌려줌. 없으면 예외 |
| `ReadNumber(lines, key)` | `ReadValue`로 찾은 값을 `int.TryParse`로 바꿈. 숫자가 아니면 예외 |
| `LoadPlayer(path)` | `File.ReadAllLines`로 읽고 위 두 메서드로 값을 꺼내 새 `Player`를 만듦 |
| `LoadOrCreate(path)` | 파일이 없거나 불러오기에 실패하면 새 용사를 돌려줌 |

세이브 파일은 사람이 메모장으로 고칠 수도 있으므로 망가져 있을 수 있습니다. 키가 빠졌거나 숫자 자리에 글자가 있으면 `ReadValue`와 `ReadNumber`가 Chapter 16의 `throw new Exception("세이브 파일 형식 오류")`로 알립니다. 예외는 `LoadPlayer`를 거쳐 `LoadOrCreate`까지 전파되고, 그곳의 `try`/`catch`가 받아 메시지를 출력한 뒤 새 용사로 시작합니다. 파일이 아예 없는 것은 처음 실행하면 늘 그런 정상 상황이므로 예외를 기다리지 않고 `File.Exists`로 먼저 검사합니다.

`Player`의 프로퍼티는 물려받은 것까지 모두 `set`이 `private`이나 `protected`라서 바깥에서 값을 넣을 수 없지만, 불러올 때는 생성자로 새 객체를 만들면서 값을 넣으므로 문제가 없습니다. 22-2에서 생성자가 현재 HP와 최대 HP를 따로 받게 한 것이 여기서 쓰입니다.

아래 프로그램은 저장한 파일의 내용을 출력하고 다시 불러옵니다. 이어서 `Hp=abc`처럼 망가진 `broken.txt`를 직접 만들어 불러오기 실패도 확인합니다.

```csharp
using System;
using System.IO;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    const int PotionHeal = 10;

    public int Potions { get; private set; }
    public int Gold { get; private set; }
    public int Exp { get; private set; }
    public int Level { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def,
        int potions, int gold, int exp, int level)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
        Gold = gold;
        Exp = exp;
        Level = level;
    }

    public bool UsePotion()
    {
        if (Potions == 0)
        {
            return false;
        }

        Potions--;
        Heal(PotionHeal);
        return true;
    }

    public void AddGold(int amount) => Gold += amount;

    public void GainExp(int amount)
    {
        Exp += amount;
        while (Exp >= Level * 10)
        {
            Exp -= Level * 10;
            Level++;
            MaxHp += 5;
            Atk += 2;
            Heal(MaxHp);
            Console.WriteLine($"레벨 업! Lv {Level} 최대 HP {MaxHp} ATK {Atk}");
        }
    }

    public override string ToString()
    {
        return $"{base.ToString()} Lv {Level} EXP {Exp}/{Level * 10} 골드 {Gold} 포션 {Potions}";
    }
}

class Program
{
    static Player NewHero()
    {
        return new Player("용사", 30, 30, 8, 2, 1, 0, 0, 1);
    }

    static void SavePlayer(string path, Player hero)
    {
        string[] lines =
        {
            $"Name={hero.Name}",
            $"Hp={hero.Hp}",
            $"MaxHp={hero.MaxHp}",
            $"Atk={hero.Atk}",
            $"Def={hero.Def}",
            $"Potions={hero.Potions}",
            $"Gold={hero.Gold}",
            $"Exp={hero.Exp}",
            $"Level={hero.Level}"
        };
        File.WriteAllLines(path, lines);
    }

    static string ReadValue(string[] lines, string key)
    {
        foreach (string line in lines)
        {
            string[] parts = line.Split('=');
            if (parts.Length == 2 && parts[0] == key)
            {
                return parts[1];
            }
        }
        throw new Exception("세이브 파일 형식 오류");
    }

    static int ReadNumber(string[] lines, string key)
    {
        if (!int.TryParse(ReadValue(lines, key), out int value))
        {
            throw new Exception("세이브 파일 형식 오류");
        }
        return value;
    }

    static Player LoadPlayer(string path)
    {
        string[] lines = File.ReadAllLines(path);
        return new Player(ReadValue(lines, "Name"),
            ReadNumber(lines, "Hp"), ReadNumber(lines, "MaxHp"),
            ReadNumber(lines, "Atk"), ReadNumber(lines, "Def"),
            ReadNumber(lines, "Potions"), ReadNumber(lines, "Gold"),
            ReadNumber(lines, "Exp"), ReadNumber(lines, "Level"));
    }

    static Player LoadOrCreate(string path)
    {
        if (!File.Exists(path))
        {
            Console.WriteLine("세이브 파일이 없어 새 용사로 시작합니다");
            return NewHero();
        }

        try
        {
            Player hero = LoadPlayer(path);
            Console.WriteLine("저장된 용사를 불러왔습니다");
            return hero;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"불러오기 실패: {ex.Message}");
            Console.WriteLine("새 용사로 시작합니다");
            return NewHero();
        }
    }

    static void Main()
    {
        Player hero = new Player("용사", 18, 35, 10, 2, 0, 18, 10, 2);
        SavePlayer("save.txt", hero);
        Console.WriteLine(File.ReadAllText("save.txt"));

        Player loaded = LoadOrCreate("save.txt");
        Console.WriteLine(loaded);

        File.WriteAllText("broken.txt", "Name=용사\nHp=abc\n");
        Player fresh = LoadOrCreate("broken.txt");
        Console.WriteLine(fresh);
    }
}
```

**실행 결과**

```text
Name=용사
Hp=18
MaxHp=35
Atk=10
Def=2
Potions=0
Gold=18
Exp=10
Level=2

저장된 용사를 불러왔습니다
용사 HP 18/35 ATK 10 DEF 2 Lv 2 EXP 10/20 골드 18 포션 0
불러오기 실패: 세이브 파일 형식 오류
새 용사로 시작합니다
용사 HP 30/30 ATK 8 DEF 2 Lv 1 EXP 0/10 골드 0 포션 1
```

- 처음 아홉 줄은 `save.txt`의 내용입니다. `WriteAllLines`가 줄마다 줄바꿈을 붙이므로 마지막에 빈 줄이 하나 더 찍혔습니다.
- `save.txt`에서 불러온 용사는 저장한 값과 똑같습니다. 특히 HP가 `18/35`로, 현재 HP와 최대 HP가 다른 상태도 그대로 돌아왔습니다.
- `broken.txt`는 `Name`은 찾았지만 `Hp`의 값 `abc`를 숫자로 바꾸지 못해 예외가 났습니다. `catch`가 메시지를 찍고 새 용사를 돌려주었으므로 프로그램은 멈추지 않았습니다.

Visual Studio에서 실행했다면 Chapter 17에서 본 것처럼 파일은 작업 폴더인 실행 파일 폴더에 생깁니다. 메모장으로 열어 확인하는 순서는 다음과 같습니다.

1. **솔루션 탐색기**에서 프로젝트 이름을 오른쪽 클릭하고 **파일 탐색기에서 폴더 열기**를 누릅니다.
2. 열린 프로젝트 폴더에서 `bin` → `Debug` → `net`으로 시작하는 폴더 순서로 들어갑니다. `save.txt`와 `broken.txt`가 실행 파일 옆에 있습니다.
3. `save.txt`를 오른쪽 클릭하고 **연결 프로그램** → **메모장**을 고릅니다. 실행 결과의 처음 아홉 줄과 같은 내용이 보입니다.

위 프로그램은 실행할 때마다 `save.txt`를 새로 쓰므로, 세이브 파일을 손으로 고쳐 보는 것은 22-11의 완성 프로그램으로 합니다. 완성 프로그램을 한 번 실행해 `save.txt`를 만든 뒤 메모장에서 `Hp=31`을 `Hp=abc`로 고쳐 저장하고 다시 실행하면, `불러오기 실패: 세이브 파일 형식 오류`가 찍히고 새 용사로 시작합니다.

### 22-11 하나로 합치기

지금까지 만든 부분을 모두 모아 완성된 게임을 만듭니다. `Main`이 하는 일은 네 가지입니다.

| 순서 | 할 일 | 쓰는 메서드 |
|---|---|---|
| 시작 | `save.txt`가 있으면 불러오고, 없거나 망가졌으면 새 용사 | `LoadOrCreate` |
| 모험 | 스테이지의 몬스터와 차례로 전투, 지거나 도망치면 중단 | `Battle` |
| 정리 | 처치 수, 가장 강한 상대, 전투 기록 출력 | `PrintSummary` |
| 끝 | 용사가 살아 있으면 저장 | `SavePlayer` |

쓰러진 용사는 저장하지 않습니다. HP 0인 상태를 저장하면 다음 실행이 시작하자마자 끝나기 때문입니다. 이때 `save.txt`에는 앞 판을 끝냈을 때의 상태가 남아 있으므로 다음 실행은 그 상태에서 다시 시작합니다. 파일 이름은 여러 곳에서 쓰므로 상수 `SavePath`로 한 번만 적습니다.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    const int PotionHeal = 10;

    public int Potions { get; private set; }
    public int Gold { get; private set; }
    public int Exp { get; private set; }
    public int Level { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def,
        int potions, int gold, int exp, int level)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
        Gold = gold;
        Exp = exp;
        Level = level;
    }

    public bool UsePotion()
    {
        if (Potions == 0)
        {
            return false;
        }

        Potions--;
        Heal(PotionHeal);
        return true;
    }

    public void AddGold(int amount) => Gold += amount;

    public void GainExp(int amount)
    {
        Exp += amount;
        while (Exp >= Level * 10)
        {
            Exp -= Level * 10;
            Level++;
            MaxHp += 5;
            Atk += 2;
            Heal(MaxHp);
            Console.WriteLine($"레벨 업! Lv {Level} 최대 HP {MaxHp} ATK {Atk}");
        }
    }

    public override string ToString()
    {
        return $"{base.ToString()} Lv {Level} EXP {Exp}/{Level * 10} 골드 {Gold} 포션 {Potions}";
    }
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }

    public virtual void Act(Character target)
    {
        int damage = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 공격! {target.Name}에게 {damage} 피해");
    }
}

class Slime : Monster
{
    public Slime()
        : base("슬라임", 20, 5, 1, 5, 6)
    {
    }
}

class Goblin : Monster
{
    public Goblin()
        : base("고블린", 24, 4, 2, 10, 10)
    {
    }

    public override void Act(Character target)
    {
        int first = target.TakeDamage(Atk);
        int second = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 연속 공격! {target.Name}에게 {first} + {second} 피해");
    }
}

class Bat : Monster
{
    public Bat()
        : base("박쥐", 12, 6, 0, 3, 4)
    {
    }

    public override void Act(Character target)
    {
        base.Act(target);
        Heal(2);
        Console.WriteLine($"{Name}의 흡혈! {Name} HP {Hp}/{MaxHp}");
    }
}

static class InputHelper
{
    public static int ReadMenu(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();
            if (int.TryParse(text, out int value) && value >= min && value <= max)
            {
                return value;
            }
            Console.WriteLine($"{min}부터 {max}까지의 숫자를 입력하세요");
        }
    }
}

class Program
{
    const string SavePath = "save.txt";

    static Player NewHero()
    {
        return new Player("용사", 30, 30, 8, 2, 1, 0, 0, 1);
    }

    static bool Battle(Player hero, Monster enemy, List<string> log)
    {
        Console.WriteLine($"{enemy.Name} 등장!");

        while (hero.IsAlive && enemy.IsAlive)
        {
            Console.WriteLine($"[{hero.Name} HP {hero.Hp}/{hero.MaxHp} 포션 {hero.Potions}] vs [{enemy.Name} HP {enemy.Hp}/{enemy.MaxHp}]");
            int menu = InputHelper.ReadMenu("1.공격 2.포션 3.도망 > ", 1, 3);

            if (menu == 1)
            {
                int damage = enemy.TakeDamage(hero.Atk);
                Console.WriteLine($"{hero.Name}의 공격! {enemy.Name}에게 {damage} 피해");
            }
            else if (menu == 2)
            {
                if (!hero.UsePotion())
                {
                    Console.WriteLine("포션이 없습니다");
                    continue;
                }
                Console.WriteLine($"포션을 마셨다! HP {hero.Hp}/{hero.MaxHp}");
            }
            else
            {
                Console.WriteLine("도망쳤다");
                log.Add($"{enemy.Name}에게서 도망");
                return false;
            }

            if (enemy.IsAlive)
            {
                enemy.Act(hero);
            }
        }

        if (hero.IsAlive)
        {
            Console.WriteLine($"승리! {enemy.Name} 처치, 골드 {enemy.RewardGold} 경험치 {enemy.RewardExp}");
            hero.AddGold(enemy.RewardGold);
            hero.GainExp(enemy.RewardExp);
            log.Add($"{enemy.Name} 처치");
            return true;
        }

        Console.WriteLine($"패배... {hero.Name} 쓰러짐");
        log.Add($"{enemy.Name}에게 패배");
        return false;
    }

    static void PrintSummary(List<Monster> stage, List<string> log)
    {
        int defeated = stage.Count(m => !m.IsAlive);
        Console.WriteLine($"처치한 몬스터: {defeated}마리");

        Monster strongest = stage.Where(m => !m.IsAlive).OrderByDescending(m => m.Atk).FirstOrDefault();
        if (strongest != null)
        {
            Console.WriteLine($"가장 강한 상대: {strongest.Name} ATK {strongest.Atk}");
        }

        Console.WriteLine("[전투 기록]");
        log.ForEach(line => Console.WriteLine(line));
    }

    static void SavePlayer(string path, Player hero)
    {
        string[] lines =
        {
            $"Name={hero.Name}",
            $"Hp={hero.Hp}",
            $"MaxHp={hero.MaxHp}",
            $"Atk={hero.Atk}",
            $"Def={hero.Def}",
            $"Potions={hero.Potions}",
            $"Gold={hero.Gold}",
            $"Exp={hero.Exp}",
            $"Level={hero.Level}"
        };
        File.WriteAllLines(path, lines);
    }

    static string ReadValue(string[] lines, string key)
    {
        foreach (string line in lines)
        {
            string[] parts = line.Split('=');
            if (parts.Length == 2 && parts[0] == key)
            {
                return parts[1];
            }
        }
        throw new Exception("세이브 파일 형식 오류");
    }

    static int ReadNumber(string[] lines, string key)
    {
        if (!int.TryParse(ReadValue(lines, key), out int value))
        {
            throw new Exception("세이브 파일 형식 오류");
        }
        return value;
    }

    static Player LoadPlayer(string path)
    {
        string[] lines = File.ReadAllLines(path);
        return new Player(ReadValue(lines, "Name"),
            ReadNumber(lines, "Hp"), ReadNumber(lines, "MaxHp"),
            ReadNumber(lines, "Atk"), ReadNumber(lines, "Def"),
            ReadNumber(lines, "Potions"), ReadNumber(lines, "Gold"),
            ReadNumber(lines, "Exp"), ReadNumber(lines, "Level"));
    }

    static Player LoadOrCreate(string path)
    {
        if (!File.Exists(path))
        {
            Console.WriteLine("세이브 파일이 없어 새 용사로 시작합니다");
            return NewHero();
        }

        try
        {
            Player hero = LoadPlayer(path);
            Console.WriteLine("저장된 용사를 불러왔습니다");
            return hero;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"불러오기 실패: {ex.Message}");
            Console.WriteLine("새 용사로 시작합니다");
            return NewHero();
        }
    }

    static void Main()
    {
        Player hero = LoadOrCreate(SavePath);
        Console.WriteLine(hero);

        List<Monster> stage = new List<Monster>();
        stage.Add(new Slime());
        stage.Add(new Bat());
        stage.Add(new Goblin());

        List<string> log = new List<string>();
        foreach (Monster monster in stage)
        {
            if (!Battle(hero, monster, log))
            {
                break;
            }
        }

        PrintSummary(stage, log);

        if (hero.IsAlive)
        {
            SavePlayer(SavePath, hero);
            Console.WriteLine($"저장 완료: {hero}");
        }
        else
        {
            Console.WriteLine("쓰러져서 저장하지 않습니다");
        }
    }
}
```

**실행 결과** (첫 실행, 입력: `1`, `1`, `1`, `1`, `1`, `1`, `1`, `2`, `1`)

```text
세이브 파일이 없어 새 용사로 시작합니다
용사 HP 30/30 ATK 8 DEF 2 Lv 1 EXP 0/10 골드 0 포션 1
슬라임 등장!
[용사 HP 30/30 포션 1] vs [슬라임 HP 20/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 27/30 포션 1] vs [슬라임 HP 13/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 24/30 포션 1] vs [슬라임 HP 6/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
승리! 슬라임 처치, 골드 5 경험치 6
박쥐 등장!
[용사 HP 24/30 포션 1] vs [박쥐 HP 12/12]
1.공격 2.포션 3.도망 > 1
용사의 공격! 박쥐에게 8 피해
박쥐의 공격! 용사에게 4 피해
박쥐의 흡혈! 박쥐 HP 6/12
[용사 HP 20/30 포션 1] vs [박쥐 HP 6/12]
1.공격 2.포션 3.도망 > 1
용사의 공격! 박쥐에게 8 피해
승리! 박쥐 처치, 골드 3 경험치 4
레벨 업! Lv 2 최대 HP 35 ATK 10
고블린 등장!
[용사 HP 35/35 포션 1] vs [고블린 HP 24/24]
1.공격 2.포션 3.도망 > 1
용사의 공격! 고블린에게 8 피해
고블린의 연속 공격! 용사에게 2 + 2 피해
[용사 HP 31/35 포션 1] vs [고블린 HP 16/24]
1.공격 2.포션 3.도망 > 1
용사의 공격! 고블린에게 8 피해
고블린의 연속 공격! 용사에게 2 + 2 피해
[용사 HP 27/35 포션 1] vs [고블린 HP 8/24]
1.공격 2.포션 3.도망 > 2
포션을 마셨다! HP 35/35
고블린의 연속 공격! 용사에게 2 + 2 피해
[용사 HP 31/35 포션 0] vs [고블린 HP 8/24]
1.공격 2.포션 3.도망 > 1
용사의 공격! 고블린에게 8 피해
승리! 고블린 처치, 골드 10 경험치 10
처치한 몬스터: 3마리
가장 강한 상대: 박쥐 ATK 6
[전투 기록]
슬라임 처치
박쥐 처치
고블린 처치
저장 완료: 용사 HP 31/35 ATK 10 DEF 2 Lv 2 EXP 10/20 골드 18 포션 0
```

- 첫 실행에는 `save.txt`가 없으므로 `File.Exists`에서 걸러져 새 용사로 시작했습니다.
- 레벨 2가 되어 ATK가 10으로 오른 뒤라서 고블린에게는 `10 - 2 = 8` 피해가 들어갑니다. 슬라임 전투의 7보다 큽니다.
- HP 27에서 포션을 마시면 37이 되어야 하지만 최대 HP 35에서 멈췄습니다.
- 세 마리를 모두 이겨 용사가 살아 있으므로 마지막에 저장했습니다.

같은 폴더에서 다시 실행하면 앞 판의 상태를 불러와 시작합니다. 아래는 두 번째 실행의 처음 부분입니다.

```text
저장된 용사를 불러왔습니다
용사 HP 31/35 ATK 10 DEF 2 Lv 2 EXP 10/20 골드 18 포션 0
슬라임 등장!
[용사 HP 31/35 포션 0] vs [슬라임 HP 20/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 9 피해
```

- 레벨, 경험치, 골드, 포션 수와 줄어든 HP까지 첫 실행이 끝났을 때와 같습니다.
- 몬스터는 프로그램이 시작할 때마다 `new`로 새로 만들므로 다시 HP가 가득 찬 채로 등장합니다.
- 슬라임에게 주는 피해가 `10 - 1 = 9`로, 성장한 공격력이 이어졌습니다.

### 22-12 코드 돌아보기

완성한 게임에 기능을 더할 때 고칠 곳은 다음과 같습니다.

| 하고 싶은 일 | 고칠 곳 | 고칠 곳이 적은 이유 |
|---|---|---|
| 새 몬스터 넣기 | `Monster`를 상속한 클래스 하나 만들고 `Main`의 `stage.Add` 한 줄 추가 | `Battle`은 `Monster`의 `Act`만 부르므로 실제 종류를 모릅니다. 상속과 다형성 Chapter 12, 13 |
| 새 행동 방식 만들기 | 그 몬스터 클래스의 `override Act` | 다른 몬스터의 코드는 그대로입니다. `virtual`/`override` Chapter 13 |
| 메뉴 늘리기 | `Battle`의 안내 글자, `ReadMenu`의 최댓값, `if`/`else if` 한 갈래 | 입력 검사는 `InputHelper` 한 곳에 있습니다. 정적 클래스 Chapter 11, `TryParse` Chapter 08 |
| 능력치 규칙 바꾸기 | `Character`의 `TakeDamage`나 `Heal` | HP는 `private set`이라 이 두 메서드로만 바뀝니다. 캡슐화 Chapter 09, 10 |
| 저장 항목 늘리기 | `SavePlayer`에 한 줄, `LoadPlayer`에 `ReadNumber` 하나, `Player` 생성자 | `키=값` 형식이라 줄 순서를 맞출 필요가 없습니다. 파일 Chapter 17 |
| 정리 내용 늘리기 | `PrintSummary`에 LINQ 한 줄 | 몬스터와 기록이 리스트에 모여 있습니다. 람다와 LINQ Chapter 19, 21 |

이 게임은 메뉴 번호를 읽고 결과를 글자로 이어서 찍는 방식입니다. 화면의 원하는 자리에 그리고 키를 실시간으로 읽는 콘솔 게임은 Chapter 27에서 만듭니다.

## 연습문제

각 문제는 22-11의 완성 프로그램에 기능을 더합니다. 정답에는 문제와 관계있는 클래스와 멤버만 남기고, 그 기능을 확인하는 `Main`을 붙인 프로그램을 싣습니다. 게임에 넣을 때는 정답에서 새로 만든 멤버를 완성 프로그램의 같은 클래스에 더합니다.

### 쉬움

#### 1. 오크 추가

`Monster`를 상속한 `Orc` 클래스를 만드세요. 이름 `오크`, HP 30, ATK 7, DEF 3, 처치 보상 골드 12와 경험치 15이고 행동은 기본 공격입니다. 게임에서는 `Main`의 스테이지 끝에 `stage.Add(new Orc());`를 넣습니다. 확인용 `Main`에서는 용사 `Character`(HP 30, ATK 8, DEF 2)와 오크를 만들고, 오크를 출력한 뒤 오크가 용사에게 한 번 행동하게 하고, 용사와 처치 보상을 출력합니다.

**입력 예**

없음

**출력 예**

```text
오크 HP 30/30 ATK 7 DEF 3
오크의 공격! 용사에게 5 피해
용사 HP 25/30 ATK 8 DEF 2
보상: 골드 12 경험치 15
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }

    public virtual void Act(Character target)
    {
        int damage = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 공격! {target.Name}에게 {damage} 피해");
    }
}

class Orc : Monster
{
    public Orc()
        : base("오크", 30, 7, 3, 12, 15)
    {
    }
}

class Program
{
    static void Main()
    {
        Character hero = new Character("용사", 30, 30, 8, 2);
        Monster orc = new Orc();

        Console.WriteLine(orc);
        orc.Act(hero);
        Console.WriteLine(hero);
        Console.WriteLine($"보상: 골드 {orc.RewardGold} 경험치 {orc.RewardExp}");
    }
}
```

- `Orc`는 생성자에서 능력치와 보상을 `base(...)`로 넘기기만 합니다. `Act`를 재정의하지 않았으므로 `Monster`의 기본 공격이 실행됩니다.
- 피해는 `7 - 2 = 5`입니다.

</details>

#### 2. 포션 최대 개수

전투에서 이기면 포션을 1개 얻게 하되, 3개를 넘게 가질 수는 없게 하세요. `Player`에 상수 `MaxPotions`와, 포션을 하나 늘리고 성공하면 `true`, 이미 가득 찼으면 `false`를 돌려주는 `AddPotion()`을 만듭니다. 게임에서는 `Battle`의 승리 부분에서 `AddPotion()`을 부르고 결과에 따라 안내를 찍습니다. 확인용 `Main`은 포션 2개를 가진 용사로 `AddPotion()`을 두 번 부릅니다.

**입력 예**

없음

**출력 예**

```text
포션 2개
포션 1개 획득, 포션 3개
포션이 가득 찼습니다, 포션 3개
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }
}

class Player : Character
{
    const int MaxPotions = 3;

    public int Potions { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def, int potions)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
    }

    public bool AddPotion()
    {
        if (Potions >= MaxPotions)
        {
            return false;
        }

        Potions++;
        return true;
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사", 30, 30, 8, 2, 2);
        Console.WriteLine($"포션 {hero.Potions}개");

        for (int i = 0; i < 2; i++)
        {
            if (hero.AddPotion())
            {
                Console.WriteLine($"포션 1개 획득, 포션 {hero.Potions}개");
            }
            else
            {
                Console.WriteLine($"포션이 가득 찼습니다, 포션 {hero.Potions}개");
            }
        }
    }
}
```

- `Potions`의 `set`은 `private`이므로 `Main`에서 `hero.Potions++`처럼 바꿀 수 없습니다. 늘리는 일도 `Player`의 메서드가 맡습니다.
- 개수가 이미 `MaxPotions` 이상이면 바꾸지 않고 `false`를 돌려주므로, 부른 쪽은 반환값으로 안내 문장을 고릅니다.

</details>

#### 3. HP 막대

`Character`의 `ToString()`이 HP를 `#`과 `-` 10칸짜리 막대로 보여 주게 바꾸세요. 칸 수는 `Hp * 10 / MaxHp`이고 나머지는 버립니다. 확인용 `Main`은 HP가 30/30, 24/30, 3/20, 0/24인 캐릭터 넷을 출력합니다.

**입력 예**

없음

**출력 예**

```text
용사 [##########] 30/30 ATK 8 DEF 2
용사 [########--] 24/30 ATK 8 DEF 2
슬라임 [#---------] 3/20 ATK 5 DEF 1
고블린 [----------] 0/24 ATK 4 DEF 2
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public override string ToString()
    {
        int filled = Hp * 10 / MaxHp;
        string bar = "";
        for (int i = 0; i < 10; i++)
        {
            if (i < filled)
            {
                bar += "#";
            }
            else
            {
                bar += "-";
            }
        }
        return $"{Name} [{bar}] {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
    }
}

class Program
{
    static void Main()
    {
        Console.WriteLine(new Character("용사", 30, 30, 8, 2));
        Console.WriteLine(new Character("용사", 24, 30, 8, 2));
        Console.WriteLine(new Character("슬라임", 3, 20, 5, 1));
        Console.WriteLine(new Character("고블린", 0, 24, 4, 2));
    }
}
```

- `3 * 10 / 20`은 정수 나눗셈이라 1.5가 아니라 1이 되어 한 칸만 채워집니다.
- 상태 줄을 만드는 곳이 `ToString()` 하나뿐이므로 이 메서드만 고치면 게임의 모든 상태 출력이 바뀝니다.

</details>

#### 4. 잘못된 값 거부

`LoadPlayer`가 값까지 검사하게 하세요. 숫자로는 읽혔더라도 HP가 1보다 작거나 최대 HP보다 크거나, 포션 수가 음수이면 `throw new Exception("세이브 파일 값 오류")`로 알립니다. 확인용 `Main`은 올바른 `good.txt`와 `Hp=99`인 `bad.txt`를 만들어 차례로 불러옵니다.

**입력 예**

없음

**출력 예**

```text
good.txt: 용사 HP 18/30 ATK 8 DEF 2
bad.txt: 세이브 파일 값 오류
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    public int Potions { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def, int potions)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
    }
}

class Program
{
    static string ReadValue(string[] lines, string key)
    {
        foreach (string line in lines)
        {
            string[] parts = line.Split('=');
            if (parts.Length == 2 && parts[0] == key)
            {
                return parts[1];
            }
        }
        throw new Exception("세이브 파일 형식 오류");
    }

    static int ReadNumber(string[] lines, string key)
    {
        if (!int.TryParse(ReadValue(lines, key), out int value))
        {
            throw new Exception("세이브 파일 형식 오류");
        }
        return value;
    }

    static Player LoadPlayer(string path)
    {
        string[] lines = File.ReadAllLines(path);
        int hp = ReadNumber(lines, "Hp");
        int maxHp = ReadNumber(lines, "MaxHp");
        int potions = ReadNumber(lines, "Potions");
        if (hp < 1 || hp > maxHp || potions < 0)
        {
            throw new Exception("세이브 파일 값 오류");
        }

        return new Player(ReadValue(lines, "Name"), hp, maxHp,
            ReadNumber(lines, "Atk"), ReadNumber(lines, "Def"), potions);
    }

    static void Main()
    {
        File.WriteAllText("good.txt", "Name=용사\nHp=18\nMaxHp=30\nAtk=8\nDef=2\nPotions=1\n");
        File.WriteAllText("bad.txt", "Name=용사\nHp=99\nMaxHp=30\nAtk=8\nDef=2\nPotions=1\n");

        string[] paths = { "good.txt", "bad.txt" };
        foreach (string path in paths)
        {
            try
            {
                Console.WriteLine($"{path}: {LoadPlayer(path)}");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"{path}: {ex.Message}");
            }
        }
    }
}
```

- 검사할 세 값을 먼저 변수에 꺼내 두고, 조건 하나라도 맞으면 `throw`합니다.
- 예외는 부른 쪽의 `catch`가 받습니다. 게임에서는 `LoadOrCreate`의 `catch`가 받아 새 용사로 시작하므로 `Main`은 고칠 곳이 없습니다.

</details>

#### 5. 다음 레벨까지 남은 경험치

`Player`에 다음 레벨까지 남은 경험치를 돌려주는 계산 프로퍼티 `ExpToNext`를 만들고, `GainExp`의 끝에서 `다음 레벨까지 경험치 N`을 출력하세요. 확인용 `Main`은 레벨 1, 경험치 0인 용사에게 경험치 6, 4, 15를 차례로 줍니다.

**입력 예**

없음

**출력 예**

```text
다음 레벨까지 경험치 4
레벨 업! Lv 2 최대 HP 35 ATK 10
다음 레벨까지 경험치 20
다음 레벨까지 경험치 5
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);
}

class Player : Character
{
    public int Exp { get; private set; }
    public int Level { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def, int exp, int level)
        : base(name, hp, maxHp, atk, def)
    {
        Exp = exp;
        Level = level;
    }

    public int ExpToNext => Level * 10 - Exp;

    public void GainExp(int amount)
    {
        Exp += amount;
        while (Exp >= Level * 10)
        {
            Exp -= Level * 10;
            Level++;
            MaxHp += 5;
            Atk += 2;
            Heal(MaxHp);
            Console.WriteLine($"레벨 업! Lv {Level} 최대 HP {MaxHp} ATK {Atk}");
        }
        Console.WriteLine($"다음 레벨까지 경험치 {ExpToNext}");
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사", 30, 30, 8, 2, 0, 1);
        hero.GainExp(6);
        hero.GainExp(4);
        hero.GainExp(15);
    }
}
```

- `ExpToNext`는 값을 저장하지 않고 읽을 때마다 `Level * 10 - Exp`를 계산합니다. 레벨이 오르면 기준이 20으로 바뀌므로 남은 값도 함께 바뀝니다.
- 출력은 `while` 뒤에 두어 레벨 업을 모두 마친 다음의 값을 찍습니다.

</details>

### 보통

#### 6. 세 번째 공격마다 치명타

용사의 공격이 세 번째, 여섯 번째처럼 3의 배수 번째일 때마다 공격력 두 배로 때리는 치명타를 넣으세요. `Player`에 공격 횟수를 세는 `private` 필드와, 대상에게 피해를 주고 피해량을 돌려주는 `Attack(Character target)`을 만듭니다. 게임에서는 `Battle`의 `enemy.TakeDamage(hero.Atk)`를 `hero.Attack(enemy)`로 바꿉니다. 확인용 `Main`은 ATK 8인 용사가 `Character` 오크(HP 60, DEF 3)를 네 번 공격합니다.

**입력 예**

없음

**출력 예**

```text
용사의 공격! 오크에게 5 피해
용사의 공격! 오크에게 5 피해
치명타!
용사의 공격! 오크에게 13 피해
용사의 공격! 오크에게 5 피해
오크 HP 32/60 ATK 7 DEF 3
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    private int attackCount = 0;

    public Player(string name, int hp, int maxHp, int atk, int def)
        : base(name, hp, maxHp, atk, def)
    {
    }

    public int Attack(Character target)
    {
        attackCount++;
        int power = Atk;
        if (attackCount % 3 == 0)
        {
            power = Atk * 2;
            Console.WriteLine("치명타!");
        }
        return target.TakeDamage(power);
    }
}

class Program
{
    static void Main()
    {
        Player hero = new Player("용사", 30, 30, 8, 2);
        Character orc = new Character("오크", 60, 60, 7, 3);

        for (int i = 0; i < 4; i++)
        {
            int damage = hero.Attack(orc);
            Console.WriteLine($"{hero.Name}의 공격! {orc.Name}에게 {damage} 피해");
        }
        Console.WriteLine(orc);
    }
}
```

- 횟수를 1 늘린 뒤 `attackCount % 3 == 0`을 검사하므로 3, 6, 9번째 공격이 치명타입니다.
- 치명타의 피해는 `8 * 2 - 3 = 13`이고, 오크 HP는 `60 - 5 - 5 - 13 - 5 = 32`입니다.
- 횟수는 용사마다 따로 세야 하므로 `static`이 아닌 인스턴스 필드에 둡니다.

</details>

#### 7. 포션 상점

전투 사이에 들르는 상점을 만드세요. `Player`에 골드가 충분하면 골드를 빼고 포션을 하나 늘린 뒤 `true`를 돌려주는 `BuyPotion(int price)`를 만들고, `Program`에 메뉴 `1.포션 사기(10골드) 2.나가기`를 `2`를 고를 때까지 반복하는 `static void Shop(Player hero)`를 만듭니다. 게임에서는 `Main`의 `foreach` 안에서 전투에 이긴 뒤 `Shop(hero)`를 부릅니다. 확인용 `Main`은 골드 25, 포션 0개인 용사로 상점에 들어갑니다.

**입력 예**

```text
1
1
1
2
```

**출력 예**

```text
[상점] 골드 25 포션 0
1.포션 사기(10골드) 2.나가기 > 1
포션을 샀습니다
[상점] 골드 15 포션 1
1.포션 사기(10골드) 2.나가기 > 1
포션을 샀습니다
[상점] 골드 5 포션 2
1.포션 사기(10골드) 2.나가기 > 1
골드가 부족합니다
[상점] 골드 5 포션 2
1.포션 사기(10골드) 2.나가기 > 2
상점을 나갑니다
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }
}

class Player : Character
{
    public int Potions { get; private set; }
    public int Gold { get; private set; }

    public Player(string name, int hp, int maxHp, int atk, int def, int potions, int gold)
        : base(name, hp, maxHp, atk, def)
    {
        Potions = potions;
        Gold = gold;
    }

    public bool BuyPotion(int price)
    {
        if (Gold < price)
        {
            return false;
        }

        Gold -= price;
        Potions++;
        return true;
    }
}

static class InputHelper
{
    public static int ReadMenu(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();
            if (int.TryParse(text, out int value) && value >= min && value <= max)
            {
                return value;
            }
            Console.WriteLine($"{min}부터 {max}까지의 숫자를 입력하세요");
        }
    }
}

class Program
{
    const int PotionPrice = 10;

    static void Shop(Player hero)
    {
        while (true)
        {
            Console.WriteLine($"[상점] 골드 {hero.Gold} 포션 {hero.Potions}");
            int menu = InputHelper.ReadMenu($"1.포션 사기({PotionPrice}골드) 2.나가기 > ", 1, 2);
            if (menu == 2)
            {
                Console.WriteLine("상점을 나갑니다");
                return;
            }

            if (hero.BuyPotion(PotionPrice))
            {
                Console.WriteLine("포션을 샀습니다");
            }
            else
            {
                Console.WriteLine("골드가 부족합니다");
            }
        }
    }

    static void Main()
    {
        Player hero = new Player("용사", 30, 30, 8, 2, 0, 25);
        Shop(hero);
    }
}
```

- 골드가 모자란지 판단하고 값을 바꾸는 일은 `Player.BuyPotion`이, 메뉴를 보여 주고 결과를 출력하는 일은 `Shop`이 맡습니다.
- 메뉴 입력은 `InputHelper.ReadMenu`를 그대로 쓰므로 잘못된 번호를 따로 처리할 필요가 없습니다.
- 가격을 상수 `PotionPrice`로 두어 안내 문장과 계산이 같은 값을 씁니다.

</details>

#### 8. 분노하는 오크

1번 문제의 `Orc`가 두 번째 행동마다 공격력을 2 올린 뒤 공격하게 바꾸세요. `Act`를 재정의하고, 행동 횟수는 `private` 필드로 셉니다. 확인용 `Main`은 HP 50, DEF 2인 용사 `Character`에게 오크가 네 번 행동합니다.

**입력 예**

없음

**출력 예**

```text
오크의 공격! 용사에게 5 피해
오크의 분노! ATK 9
오크의 공격! 용사에게 7 피해
오크의 공격! 용사에게 7 피해
오크의 분노! ATK 11
오크의 공격! 용사에게 9 피해
용사 HP 22/50 ATK 8 DEF 2
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }

    public virtual void Act(Character target)
    {
        int damage = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 공격! {target.Name}에게 {damage} 피해");
    }
}

class Orc : Monster
{
    private int actCount = 0;

    public Orc()
        : base("오크", 30, 7, 3, 12, 15)
    {
    }

    public override void Act(Character target)
    {
        actCount++;
        if (actCount % 2 == 0)
        {
            Atk += 2;
            Console.WriteLine($"{Name}의 분노! ATK {Atk}");
        }
        base.Act(target);
    }
}

class Program
{
    static void Main()
    {
        Character hero = new Character("용사", 50, 50, 8, 2);
        Monster orc = new Orc();

        for (int i = 0; i < 4; i++)
        {
            orc.Act(hero);
        }
        Console.WriteLine(hero);
    }
}
```

- `Atk`의 `set`이 `Character`에서 `protected`이므로 파생 클래스인 `Orc` 안에서 `Atk += 2;`를 쓸 수 있습니다.
- 공격력을 올린 뒤 `base.Act(target)`로 기본 공격을 부르므로, 올린 공격력이 바로 그 공격에 쓰입니다.

</details>

### 어려움

#### 9. 보스 드래곤

보스 `Dragon`을 만드세요. 이름 `드래곤`, HP 60, ATK 9, DEF 4, 보상 골드 100과 경험치 50입니다. HP가 최대 HP의 절반 이상이면 기본 공격을 하고, 절반 아래로 떨어지면 공격력에 6을 더한 불꽃 숨결로 공격합니다. 처음 불꽃 숨결을 쓰는 턴에만 `드래곤의 분노! 이제 불꽃을 뿜는다`를 먼저 출력합니다. 확인용 `Main`은 용사 `Character`(HP 80, ATK 20, DEF 2)와 드래곤이 어느 한쪽이 쓰러질 때까지 번갈아 행동하게 합니다.

**입력 예**

없음

**출력 예**

```text
용사의 공격! 드래곤에게 16 피해, 드래곤 HP 44/60
드래곤의 공격! 용사에게 7 피해
용사의 공격! 드래곤에게 16 피해, 드래곤 HP 28/60
드래곤의 분노! 이제 불꽃을 뿜는다
드래곤의 불꽃 숨결! 용사에게 13 피해
용사의 공격! 드래곤에게 16 피해, 드래곤 HP 12/60
드래곤의 불꽃 숨결! 용사에게 13 피해
용사의 공격! 드래곤에게 16 피해, 드래곤 HP 0/60
용사 HP 47/80 ATK 20 DEF 2
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public bool IsAlive => Hp > 0;

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Monster : Character
{
    public int RewardGold { get; private set; }
    public int RewardExp { get; private set; }

    public Monster(string name, int hp, int atk, int def, int rewardGold, int rewardExp)
        : base(name, hp, hp, atk, def)
    {
        RewardGold = rewardGold;
        RewardExp = rewardExp;
    }

    public virtual void Act(Character target)
    {
        int damage = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 공격! {target.Name}에게 {damage} 피해");
    }
}

class Dragon : Monster
{
    private bool enraged = false;

    public Dragon()
        : base("드래곤", 60, 9, 4, 100, 50)
    {
    }

    public override void Act(Character target)
    {
        if (Hp * 2 >= MaxHp)
        {
            base.Act(target);
            return;
        }

        if (!enraged)
        {
            enraged = true;
            Console.WriteLine($"{Name}의 분노! 이제 불꽃을 뿜는다");
        }
        int damage = target.TakeDamage(Atk + 6);
        Console.WriteLine($"{Name}의 불꽃 숨결! {target.Name}에게 {damage} 피해");
    }
}

class Program
{
    static void Main()
    {
        Character hero = new Character("용사", 80, 80, 20, 2);
        Monster dragon = new Dragon();

        while (hero.IsAlive && dragon.IsAlive)
        {
            int damage = dragon.TakeDamage(hero.Atk);
            Console.WriteLine($"{hero.Name}의 공격! {dragon.Name}에게 {damage} 피해, {dragon.Name} HP {dragon.Hp}/{dragon.MaxHp}");
            if (dragon.IsAlive)
            {
                dragon.Act(hero);
            }
        }
        Console.WriteLine(hero);
    }
}
```

- "절반 이상"을 `Hp * 2 >= MaxHp`로 썼습니다. `Hp >= MaxHp / 2`로 쓰면 `MaxHp`가 홀수일 때 정수 나눗셈으로 기준이 내려갑니다.
- 분노 안내를 한 번만 찍으려고 `bool` 필드 `enraged`에 이미 찍었는지 기억합니다.
- HP 28은 60의 절반 30보다 작으므로 두 번째 반격부터 불꽃 숨결입니다. 피해는 `9 + 6 - 2 = 13`입니다.
- 게임에서는 스테이지 마지막에 `stage.Add(new Dragon());`를 넣으면 `Battle`을 고치지 않고 보스전이 됩니다.

</details>

#### 10. 직업 선택

게임을 시작할 때 직업을 고르게 하세요. `Player`에 `virtual void UseSkill(Character target)`을 만들고, `Warrior : Player`(이름 `전사`, HP 35, ATK 9, DEF 3)는 공격력 두 배로 때리는 강타로, `Mage : Player`(이름 `마법사`, HP 25, ATK 7, DEF 1)는 자기 HP를 12 회복하는 치유로 재정의합니다. 전투 메뉴에는 `스킬`을 넣어 `hero.UseSkill(enemy)`를 부릅니다. 확인용 `Main`은 `직업 1.전사 2.마법사 > `로 직업을 고르고 용사를 출력한 뒤, `Character` 슬라임(HP 20, ATK 5, DEF 1)에게 스킬을 한 번 쓰고 슬라임을 출력합니다.

**입력 예**

```text
1
```

**출력 예**

```text
직업 1.전사 2.마법사 > 1
전사 HP 35/35 ATK 9 DEF 3
전사의 강타! 슬라임에게 17 피해
슬라임 HP 3/20 ATK 5 DEF 1
```

<details><summary>정답</summary>

```csharp
using System;

class Character
{
    public string Name { get; private set; }
    public int Hp { get; private set; }
    public int MaxHp { get; protected set; }
    public int Atk { get; protected set; }
    public int Def { get; private set; }

    public Character(string name, int hp, int maxHp, int atk, int def)
    {
        Name = name;
        Hp = hp;
        MaxHp = maxHp;
        Atk = atk;
        Def = def;
    }

    public int TakeDamage(int atk)
    {
        int damage = Math.Max(atk - Def, 1);
        Hp = Math.Max(Hp - damage, 0);
        return damage;
    }

    public void Heal(int amount) => Hp = Math.Min(Hp + amount, MaxHp);

    public override string ToString() => $"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}";
}

class Player : Character
{
    public Player(string name, int hp, int maxHp, int atk, int def)
        : base(name, hp, maxHp, atk, def)
    {
    }

    public virtual void UseSkill(Character target)
    {
        Console.WriteLine("쓸 수 있는 스킬이 없습니다");
    }
}

class Warrior : Player
{
    public Warrior()
        : base("전사", 35, 35, 9, 3)
    {
    }

    public override void UseSkill(Character target)
    {
        int damage = target.TakeDamage(Atk * 2);
        Console.WriteLine($"{Name}의 강타! {target.Name}에게 {damage} 피해");
    }
}

class Mage : Player
{
    public Mage()
        : base("마법사", 25, 25, 7, 1)
    {
    }

    public override void UseSkill(Character target)
    {
        Heal(12);
        Console.WriteLine($"{Name}의 치유! {Name} HP {Hp}/{MaxHp}");
    }
}

static class InputHelper
{
    public static int ReadMenu(string prompt, int min, int max)
    {
        while (true)
        {
            Console.Write(prompt);
            string text = Console.ReadLine();
            if (int.TryParse(text, out int value) && value >= min && value <= max)
            {
                return value;
            }
            Console.WriteLine($"{min}부터 {max}까지의 숫자를 입력하세요");
        }
    }
}

class Program
{
    static void Main()
    {
        Player hero;
        int job = InputHelper.ReadMenu("직업 1.전사 2.마법사 > ", 1, 2);
        if (job == 1)
        {
            hero = new Warrior();
        }
        else
        {
            hero = new Mage();
        }
        Console.WriteLine(hero);

        Character slime = new Character("슬라임", 20, 20, 5, 1);
        hero.UseSkill(slime);
        Console.WriteLine(slime);
    }
}
```

- `hero`의 타입은 `Player`이므로 직업이 무엇이든 같은 변수에 담기고, `hero.UseSkill(slime)` 한 줄이 실제 객체에 맞는 스킬을 실행합니다. 입력이 `2`였다면 같은 코드가 마법사의 치유를 실행해 `마법사의 치유! 마법사 HP 25/25`가 찍힙니다.
- 강타의 피해는 `9 * 2 - 1 = 17`입니다.
- `Player`의 `UseSkill`은 스킬이 없는 직업을 위한 기본 동작입니다. 게임에 넣을 때 `Player`를 직접 만드는 곳이 남아 있어도 프로그램이 멈추지 않습니다.
- 게임에서는 `NewHero`가 직업을 묻고 `Warrior`나 `Mage`를 돌려주게 바꾸고, `Battle`의 메뉴를 `ReadMenu("1.공격 2.포션 3.스킬 4.도망 > ", 1, 4)`로 늘립니다. 저장 파일에 직업을 남기려면 `Job=1` 같은 줄을 하나 더 씁니다.

</details>

---

[<< 이전 문서](./21-linq.md) / [다음 문서 >>](./23-async-await.md)

[상위 문서로 돌아가기](./README.md)
