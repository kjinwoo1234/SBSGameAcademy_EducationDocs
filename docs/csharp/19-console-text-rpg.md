# Chapter 19 콘솔 텍스트 RPG 만들기

## 학습 목표

- 클래스와 프로퍼티로 캐릭터 상태를 묶고, 상태를 바꾸는 일은 메서드에 맡길 수 있다.
- 상속과 `virtual`/`override`로 몬스터마다 다른 행동을 만들 수 있다.
- 메뉴 입력 → 행동 → 적의 반격 → 판정을 반복하는 턴제 전투 루프를 만들고, 잘못된 입력을 예외 처리로 넘길 수 있다.
- 파일 입출력으로 플레이어 상태를 저장하고 다음 실행에서 불러올 수 있다.

## 본문

### 19-1 텍스트 RPG의 구조

**RPG**는 Role-Playing Game의 약자로, 플레이어가 캐릭터를 키우며 진행하는 장르입니다. **텍스트 RPG**는 그림 없이 글자만으로 상태를 보여 주고, 숫자 메뉴로 행동을 고릅니다. 화면의 원하는 자리에 그리거나 키를 실시간으로 읽을 필요가 없어서, 지금까지 배운 C# 문법만으로 끝까지 만들 수 있습니다.

이 장은 새 문법을 배우지 않습니다. 클래스(09장), 프로퍼티(10장), 정적 메서드(8장), 상속(12장), 다형성(13장), 예외 처리(14장), 파일 입출력(15장), 람다와 LINQ(17~18장)를 **한 프로그램에 모으는 장**입니다.

텍스트 RPG의 전투는 한 턴마다 같은 순서를 반복합니다.

| 단계 | 할 일 |
|---|---|
| 출력 | 플레이어와 적의 체력, 메뉴 표시 |
| 입력 | `Console.ReadLine`으로 메뉴 번호 읽기 |
| 갱신 | 공격·회복 계산, 적의 반격 |
| 판정 | 한쪽 체력이 `0`이 되면 전투 종료 |

| 용어 | 의미 |
|---|---|
| 턴 | 플레이어와 적이 한 번씩 행동하는 단위 |
| 게임 루프 | 출력 → 입력 → 갱신 → 판정을 반복하는 구조 |

기능을 한꺼번에 넣지 않고, 클래스 하나씩 만들어 실행해 본 뒤 다음 단계로 넘어갑니다. 마지막 19-7에서 모두 합친 전체 코드를 한 번에 봅니다.

| 클래스·메서드 | 맡는 일 | 만드는 곳 |
|---|---|---|
| `Character` | 이름·체력·공격력·방어력, 피해 받기, 회복 | 19-2, 19-3 |
| `Player` | 포션 개수, 포션 마시기 | 19-4 |
| `Monster`, `Slime`, `Goblin` | 몬스터마다 다른 공격 | 19-4 |
| `Battle` | 한 판 전투 루프 | 19-5 |
| `SavePlayer`, `LoadPlayer` | 파일 저장과 불러오기 | 19-6 |

### 19-2 캐릭터 클래스

플레이어와 몬스터는 모두 **이름·체력·최대 체력·공격력·방어력**을 가집니다. 같은 모양이므로 `Character` 클래스 하나로 시작합니다.

체력은 전투 중에만 바뀌어야 합니다. 바깥 코드가 `hero.Hp = 999;`처럼 아무 값이나 넣지 못하게 10장의 `private set`을 씁니다. 읽기는 어디서나 되고, 값을 바꾸는 일은 `Character` 안의 코드만 할 수 있습니다.

새 콘솔 프로젝트를 만들고 아래를 그대로 입력해 실행해 보세요. 두 캐릭터의 상태가 한 줄씩 나오면 됩니다.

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

    public bool IsAlive()
    {
        return Hp > 0;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}");
    }
}

class Program
{
    static void Main()
    {
        Character hero = new Character("용사", 30, 30, 8, 2);
        Character slime = new Character("슬라임", 20, 20, 5, 1);

        hero.PrintStatus();
        slime.PrintStatus();
    }
}
```

**예상 출력**

```text
용사 HP 30/30 ATK 8 DEF 2
슬라임 HP 20/20 ATK 5 DEF 1
```

**코드 해석**

- `{ get; private set; }`이라서 `hero.Hp`로 읽을 수는 있지만, `Main`에서 `hero.Hp = 999;`라고 쓰면 컴파일 오류가 납니다.
- 생성자가 현재 체력 `hp`와 최대 체력 `maxHp`를 따로 받습니다. 처음 만들 때는 둘이 같지만, 19-6에서 저장된 캐릭터를 불러올 때는 다를 수 있기 때문입니다.
- `IsAlive()`는 체력이 `0`보다 큰지를 `bool`로 돌려줍니다. 전투 루프의 조건에 그대로 씁니다.
- `PrintStatus()`는 상태를 한 줄로 찍습니다. 출력 모양을 바꾸고 싶으면 이 메서드만 고치면 됩니다.

### 19-3 공격과 회복

공격은 **공격하는 쪽의 공격력에서 맞는 쪽의 방어력을 뺀 값**만큼 체력을 깎는다고 정합니다. 방어력이 더 커도 최소 `1`은 들어가게 하고, 체력은 `0` 아래로 내려가지 않게 막습니다. 회복은 체력을 올리되 최대 체력을 넘지 않게 합니다.

체력은 `private set`이므로 깎고 올리는 일도 `Character` 안의 메서드가 맡습니다. 19-2 코드의 `Character` 클래스에서 `PrintStatus` 메서드 아래에 두 메서드를 추가하세요.

```csharp
    public int TakeDamage(int atk)
    {
        int damage = atk - Def;
        if (damage < 1)
        {
            damage = 1;
        }

        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        return damage;
    }

    public void Heal(int amount)
    {
        Hp += amount;
        if (Hp > MaxHp)
        {
            Hp = MaxHp;
        }
    }
```

이어서 `Main`의 `{ }` 안을 아래처럼 바꿔 실행해 보세요. 용사는 체력이 깎인 상태 `24/30`으로 만들어 회복이 최대 체력에서 멈추는지 확인합니다.

```csharp
        Character hero = new Character("용사", 24, 30, 8, 2);
        Character slime = new Character("슬라임", 20, 20, 5, 1);

        int damage = slime.TakeDamage(hero.Atk);
        Console.WriteLine($"{hero.Name}의 공격! {slime.Name}에게 {damage} 피해");
        slime.PrintStatus();

        hero.Heal(10);
        hero.PrintStatus();
```

**예상 출력**

```text
용사의 공격! 슬라임에게 7 피해
슬라임 HP 13/20 ATK 5 DEF 1
용사 HP 30/30 ATK 8 DEF 2
```

**코드 해석**

- `slime.TakeDamage(hero.Atk)`는 "슬라임이 용사의 공격력만큼 맞는다"는 뜻입니다. 피해는 `8 - 1`로 `7`이고, 슬라임 체력은 `13`이 됩니다.
- `TakeDamage`가 실제 피해량을 돌려주므로 `Main`에서 그 값으로 전투 문장을 찍을 수 있습니다.
- 용사는 `24 + 10 = 34`가 되지만 `Heal` 안의 `if`가 최대 체력 `30`으로 되돌립니다.

### 19-4 플레이어와 몬스터 나누기

플레이어에게만 있는 것이 있습니다. 바로 **포션**입니다. 포션은 마시면 체력을 채워 주는 물약으로, 이 게임에서는 하나에 체력 `10`을 회복합니다. 몬스터에게도 몬스터만의 일이 있습니다. 차례가 오면 플레이어를 공격하는데, 종류마다 공격 방식이 다를 수 있습니다. 공통 부분은 `Character`에 두고, 다른 부분만 12장의 상속으로 나눕니다.

| 클래스 | 기반 | 추가한 것 |
|---|---|---|
| `Player` | `Character` | 포션 개수 `Potions`, 포션 마시기 `UsePotion()` |
| `Monster` | `Character` | 공격 행동 `Act()`. `virtual`이라 바꿀 수 있음 |
| `Slime` | `Monster` | 이름과 능력치만 정함. `Act()`는 그대로 씀 |
| `Goblin` | `Monster` | `Act()`를 `override`해 두 번 연속 공격 |

19-3까지 만든 `Character` 클래스는 그대로 두고, 그 아래에 아래 네 클래스를 추가하세요.

```csharp
class Player : Character
{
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
        Heal(10);
        return true;
    }
}

class Monster : Character
{
    public Monster(string name, int hp, int atk, int def)
        : base(name, hp, hp, atk, def)
    {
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
        : base("슬라임", 20, 5, 1)
    {
    }
}

class Goblin : Monster
{
    public Goblin()
        : base("고블린", 24, 4, 2)
    {
    }

    public override void Act(Character target)
    {
        int first = target.TakeDamage(Atk);
        int second = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 연속 공격! {target.Name}에게 {first} + {second} 피해");
    }
}
```

`Main`의 `{ }` 안은 아래처럼 바꿔 실행해 보세요. 두 몬스터가 같은 `Act` 호출로 서로 다르게 공격하는지 확인합니다.

```csharp
        Player hero = new Player("용사", 30, 30, 8, 2, 1);
        Monster[] monsters = { new Slime(), new Goblin() };

        foreach (Monster monster in monsters)
        {
            monster.Act(hero);
        }
        hero.PrintStatus();
```

**예상 출력**

```text
슬라임의 공격! 용사에게 3 피해
고블린의 연속 공격! 용사에게 2 + 2 피해
용사 HP 23/30 ATK 8 DEF 2
```

**코드 해석**

- `Player`의 생성자는 받은 값 다섯 개를 `base(...)`로 `Character` 생성자에 넘기고, 포션 개수만 직접 넣습니다.
- `Monster`는 처음 만들 때 체력이 가득 차 있으므로 `base(name, hp, hp, atk, def)`처럼 같은 `hp`를 두 번 넘깁니다.
- `Slime`과 `Goblin`은 생성자에서 이름과 능력치를 정해 두었으므로 `new Slime()`처럼 인자 없이 만듭니다.
- `monsters` 배열의 타입은 `Monster[]`이지만, `monster.Act(hero)`는 실제 객체의 `Act`를 부릅니다. 13장의 다형성입니다. 슬라임은 `Monster`의 `Act`를, 고블린은 `override`한 `Act`를 실행합니다.
- `Act`는 `Character target`을 받습니다. `Player`는 `Character`를 상속했으므로 `hero`를 그대로 넘길 수 있습니다.
- `UsePotion`은 포션이 없으면 `false`를 돌려주고, 있으면 하나 줄인 뒤 19-3의 `Heal`을 부릅니다.

### 19-5 전투 루프

이제 메뉴로 행동을 고르는 턴제 전투를 만듭니다. 메뉴는 `1` 공격, `2` 포션, `3` 도망 세 가지입니다. 플레이어가 행동한 뒤 적이 살아 있으면 적이 반격합니다.

메뉴 입력에는 두 가지 실수가 생길 수 있습니다. `x`처럼 숫자가 아닌 글자를 넣으면 `int.Parse`가 14장의 `FormatException`을 냅니다. `9`처럼 없는 번호를 넣으면 오류는 아니지만 할 일이 없습니다. 두 경우 모두 안내만 찍고 `continue`로 같은 턴을 다시 시작합니다. 적의 반격까지 가지 않으므로 잘못 누른 대가로 맞지 않습니다. 다만 `99999999999`처럼 `int`에 담기지 않을 만큼 긴 숫자는 이 장에서 잡지 않는 다른 예외가 나서 멈추므로, 메뉴에는 한 자리 숫자만 넣으세요.

`Battle` 메서드는 전투에서 이기면 `true`, 지거나 도망치면 `false`를 돌려줍니다. 19-7에서 이 값을 보고 다음 몬스터로 갈지 정합니다.

`Program` 클래스 안, `Main` 위에 아래 메서드를 추가하세요.

```csharp
    static bool Battle(Player hero, Monster enemy)
    {
        Console.WriteLine($"적 등장: {enemy.Name}");

        while (hero.IsAlive() && enemy.IsAlive())
        {
            Console.WriteLine($"[{hero.Name} HP {hero.Hp}/{hero.MaxHp} 포션 {hero.Potions}] vs [{enemy.Name} HP {enemy.Hp}/{enemy.MaxHp}]");
            Console.Write("1.공격 2.포션 3.도망 > ");

            int menu = 0;
            try
            {
                menu = int.Parse(Console.ReadLine());
            }
            catch (FormatException)
            {
                Console.WriteLine("숫자로 입력하세요");
                continue;
            }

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
                Console.WriteLine("포션을 마셨다!");
            }
            else if (menu == 3)
            {
                Console.WriteLine("도망쳤다");
                return false;
            }
            else
            {
                Console.WriteLine("없는 메뉴입니다");
                continue;
            }

            if (enemy.IsAlive())
            {
                enemy.Act(hero);
            }
        }

        if (hero.IsAlive())
        {
            Console.WriteLine($"승리! {enemy.Name} 처치");
            return true;
        }

        Console.WriteLine($"패배... {hero.Name}이 쓰러졌다");
        return false;
    }
```

`Main`의 `{ }` 안은 아래 두 줄로 바꿉니다. 실행한 뒤 `1`, `x`, `9`, `1`, `1`을 차례로 입력해 보세요.

```csharp
        Player hero = new Player("용사", 30, 30, 8, 2, 1);
        Battle(hero, new Slime());
```

**예상 출력** (입력 `1`, `x`, `9`, `1`, `1`)

```text
적 등장: 슬라임
[용사 HP 30/30 포션 1] vs [슬라임 HP 20/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 27/30 포션 1] vs [슬라임 HP 13/20]
1.공격 2.포션 3.도망 > x
숫자로 입력하세요
[용사 HP 27/30 포션 1] vs [슬라임 HP 13/20]
1.공격 2.포션 3.도망 > 9
없는 메뉴입니다
[용사 HP 27/30 포션 1] vs [슬라임 HP 13/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
슬라임의 공격! 용사에게 3 피해
[용사 HP 24/30 포션 1] vs [슬라임 HP 6/20]
1.공격 2.포션 3.도망 > 1
용사의 공격! 슬라임에게 7 피해
승리! 슬라임 처치
```

**코드 해석**

- `while` 조건은 "둘 다 살아 있는 동안"입니다. 한 바퀴가 한 턴입니다.
- `int.Parse`는 `try` 안에 있습니다. `x`를 넣으면 `catch (FormatException)`으로 가서 안내를 찍고, `continue`로 `while`의 처음으로 돌아갑니다.
- 메뉴 번호마다 `if`/`else if`로 나눕니다. `9`는 마지막 `else`로 가서 역시 `continue`합니다.
- 포션이 없을 때도 `continue`합니다. 아무 행동도 하지 않았으므로 적도 반격하지 않습니다.
- `return false;`는 `while`이 남아 있어도 메서드를 바로 끝냅니다. 도망은 그 자리에서 전투가 끝납니다.
- 마지막 턴에는 슬라임 체력이 `0`이 되어 `enemy.IsAlive()`가 `false`이므로 반격이 없습니다.
- `Battle`은 `Player`와 `Monster`만 압니다. `Slime` 대신 `new Goblin()`을 넘겨도 이 메서드는 고칠 곳이 없습니다.

### 19-6 저장과 불러오기

전투가 끝난 용사의 상태를 파일로 남기면 다음 실행에서 이어서 할 수 있습니다. 15장처럼 사람이 열어 볼 수 있는 **텍스트 파일**에 저장하고, 값 하나를 한 줄에 씁니다. 이름, 체력, 최대 체력, 공격력, 방어력, 포션 순서로 여섯 줄입니다.

| 메서드 | 하는 일 |
|---|---|
| `SavePlayer` | 여섯 값을 `\n`으로 이어 `File.WriteAllText`로 저장 |
| `LoadPlayer` | `File.ReadAllLines`로 여섯 줄을 읽어 새 `Player`를 만듦 |

쓰는 순서와 읽는 순서를 **똑같이** 맞추는 것이 핵심입니다. 줄 수가 여섯이 아니면 파일이 망가진 것으로 보고 14장의 `throw`로 알립니다.

파일 맨 위에 `using System.IO;`를 추가하고, `Program` 클래스 안에 아래 두 메서드를 추가하세요.

```csharp
    static void SavePlayer(string path, Player hero)
    {
        string text = $"{hero.Name}\n{hero.Hp}\n{hero.MaxHp}\n{hero.Atk}\n{hero.Def}\n{hero.Potions}";
        File.WriteAllText(path, text);
    }

    static Player LoadPlayer(string path)
    {
        string[] lines = File.ReadAllLines(path);
        if (lines.Length != 6)
        {
            throw new Exception("세이브 파일 형식 오류");
        }

        return new Player(lines[0], int.Parse(lines[1]), int.Parse(lines[2]),
            int.Parse(lines[3]), int.Parse(lines[4]), int.Parse(lines[5]));
    }
```

`Main`의 `{ }` 안은 아래처럼 바꿔 실행해 보세요. 저장한 값이 그대로 다시 읽히는지 확인합니다.

```csharp
        string path = "save_test.txt";
        Player hero = new Player("용사", 18, 30, 8, 2, 0);
        SavePlayer(path, hero);
        Console.WriteLine("저장 완료");

        Player loaded = LoadPlayer(path);
        loaded.PrintStatus();
        Console.WriteLine($"포션 {loaded.Potions}개");
```

**예상 출력**

```text
저장 완료
용사 HP 18/30 ATK 8 DEF 2
포션 0개
```

실행한 프로그램이 있는 폴더에 `save_test.txt`가 생깁니다. Visual Studio에서 실행했다면 프로젝트 폴더 안의 `bin\Debug\` 아래, `net`으로 시작하는 폴더입니다. 파일을 메모장으로 열면 아래처럼 보입니다.

```text
용사
18
30
8
2
0
```

**코드 해석**

- `SavePlayer`는 문자열 보간 안에 `\n`을 넣어 여섯 값을 여섯 줄로 만든 뒤 한 번에 씁니다. 같은 이름의 파일이 있으면 덮어씁니다.
- `LoadPlayer`는 `ReadAllLines`가 돌려준 `string[]`에서 `lines[0]`은 이름 그대로, 나머지는 `int.Parse`로 숫자로 바꿔 생성자에 넘깁니다.
- 줄 수가 틀리면 `throw new Exception(...)`으로 멈추고, 숫자 자리에 글자가 있으면 `int.Parse`가 `FormatException`을 냅니다. 어느 쪽이든 부른 쪽의 `try`/`catch`가 받습니다.
- `Player`의 체력과 포션은 `private set`이지만 생성자로 새 객체를 만들면서 넣으므로 문제가 없습니다. 19-2에서 생성자가 현재 체력과 최대 체력을 따로 받게 한 이유가 여기 있습니다.

### 19-7 하나로 합치기

지금까지 만든 조각을 한 판의 게임으로 묶습니다. `Main`이 하는 일은 순서대로 세 가지입니다.

| 순서 | 할 일 |
|---|---|
| 시작 | `save.txt`가 있으면 불러오고, 없거나 망가졌으면 새 용사로 시작 |
| 모험 | 몬스터 배열을 차례로 `Battle`. 지거나 도망치면 중단 |
| 끝 | 처치한 몬스터 수를 세고, 용사가 살아 있으면 저장 |

처치한 몬스터 수는 18장의 LINQ `Count`에 17장의 람다를 넘겨 셉니다. `m => !m.IsAlive()`는 "쓰러진 몬스터"라는 조건입니다. LINQ를 쓰므로 파일 맨 위에 `using System.Linq;`도 추가합니다.

아래가 전체 코드입니다. 새 프로젝트에 그대로 입력하거나, 지금까지 만든 코드의 `using`과 `Main`을 아래와 같이 맞춘 뒤 실행해 보세요.

```csharp
using System;
using System.IO;
using System.Linq;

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

    public bool IsAlive()
    {
        return Hp > 0;
    }

    public void PrintStatus()
    {
        Console.WriteLine($"{Name} HP {Hp}/{MaxHp} ATK {Atk} DEF {Def}");
    }

    public int TakeDamage(int atk)
    {
        int damage = atk - Def;
        if (damage < 1)
        {
            damage = 1;
        }

        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        return damage;
    }

    public void Heal(int amount)
    {
        Hp += amount;
        if (Hp > MaxHp)
        {
            Hp = MaxHp;
        }
    }
}

class Player : Character
{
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
        Heal(10);
        return true;
    }
}

class Monster : Character
{
    public Monster(string name, int hp, int atk, int def)
        : base(name, hp, hp, atk, def)
    {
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
        : base("슬라임", 20, 5, 1)
    {
    }
}

class Goblin : Monster
{
    public Goblin()
        : base("고블린", 24, 4, 2)
    {
    }

    public override void Act(Character target)
    {
        int first = target.TakeDamage(Atk);
        int second = target.TakeDamage(Atk);
        Console.WriteLine($"{Name}의 연속 공격! {target.Name}에게 {first} + {second} 피해");
    }
}

class Program
{
    static bool Battle(Player hero, Monster enemy)
    {
        Console.WriteLine($"적 등장: {enemy.Name}");

        while (hero.IsAlive() && enemy.IsAlive())
        {
            Console.WriteLine($"[{hero.Name} HP {hero.Hp}/{hero.MaxHp} 포션 {hero.Potions}] vs [{enemy.Name} HP {enemy.Hp}/{enemy.MaxHp}]");
            Console.Write("1.공격 2.포션 3.도망 > ");

            int menu = 0;
            try
            {
                menu = int.Parse(Console.ReadLine());
            }
            catch (FormatException)
            {
                Console.WriteLine("숫자로 입력하세요");
                continue;
            }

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
                Console.WriteLine("포션을 마셨다!");
            }
            else if (menu == 3)
            {
                Console.WriteLine("도망쳤다");
                return false;
            }
            else
            {
                Console.WriteLine("없는 메뉴입니다");
                continue;
            }

            if (enemy.IsAlive())
            {
                enemy.Act(hero);
            }
        }

        if (hero.IsAlive())
        {
            Console.WriteLine($"승리! {enemy.Name} 처치");
            return true;
        }

        Console.WriteLine($"패배... {hero.Name}이 쓰러졌다");
        return false;
    }

    static void SavePlayer(string path, Player hero)
    {
        string text = $"{hero.Name}\n{hero.Hp}\n{hero.MaxHp}\n{hero.Atk}\n{hero.Def}\n{hero.Potions}";
        File.WriteAllText(path, text);
    }

    static Player LoadPlayer(string path)
    {
        string[] lines = File.ReadAllLines(path);
        if (lines.Length != 6)
        {
            throw new Exception("세이브 파일 형식 오류");
        }

        return new Player(lines[0], int.Parse(lines[1]), int.Parse(lines[2]),
            int.Parse(lines[3]), int.Parse(lines[4]), int.Parse(lines[5]));
    }

    static void Main()
    {
        string path = "save.txt";
        Player hero;

        if (File.Exists(path))
        {
            try
            {
                hero = LoadPlayer(path);
                Console.WriteLine("저장된 용사를 불러왔습니다");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"불러오기 실패: {ex.Message}");
                hero = new Player("용사", 30, 30, 8, 2, 1);
            }
        }
        else
        {
            hero = new Player("용사", 30, 30, 8, 2, 1);
        }
        hero.PrintStatus();

        Monster[] monsters = { new Slime(), new Goblin() };
        foreach (Monster monster in monsters)
        {
            if (!Battle(hero, monster))
            {
                break;
            }
        }

        int defeated = monsters.Count(m => !m.IsAlive());
        Console.WriteLine($"처치한 몬스터: {defeated}마리");

        if (hero.IsAlive())
        {
            SavePlayer(path, hero);
            Console.WriteLine("저장 완료");
        }
        else
        {
            Console.WriteLine("쓰러져서 저장하지 않습니다");
        }
    }
}
```

**예상 출력** (`save.txt`가 없는 첫 실행. 슬라임에게 `1` 세 번, 고블린에게 `1`, `1`, `2`, `1`, `1`)

```text
용사 HP 30/30 ATK 8 DEF 2
적 등장: 슬라임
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
승리! 슬라임 처치
적 등장: 고블린
[용사 HP 24/30 포션 1] vs [고블린 HP 24/24]
1.공격 2.포션 3.도망 > 1
용사의 공격! 고블린에게 6 피해
고블린의 연속 공격! 용사에게 2 + 2 피해
[용사 HP 20/30 포션 1] vs [고블린 HP 18/24]
1.공격 2.포션 3.도망 > 1
용사의 공격! 고블린에게 6 피해
고블린의 연속 공격! 용사에게 2 + 2 피해
[용사 HP 16/30 포션 1] vs [고블린 HP 12/24]
1.공격 2.포션 3.도망 > 2
포션을 마셨다!
고블린의 연속 공격! 용사에게 2 + 2 피해
[용사 HP 22/30 포션 0] vs [고블린 HP 12/24]
1.공격 2.포션 3.도망 > 1
용사의 공격! 고블린에게 6 피해
고블린의 연속 공격! 용사에게 2 + 2 피해
[용사 HP 18/30 포션 0] vs [고블린 HP 6/24]
1.공격 2.포션 3.도망 > 1
용사의 공격! 고블린에게 6 피해
승리! 고블린 처치
처치한 몬스터: 2마리
저장 완료
```

다시 실행하면 첫 두 줄이 아래처럼 바뀝니다. 앞 판에서 끝난 체력과 포션으로 이어서 시작합니다.

```text
저장된 용사를 불러왔습니다
용사 HP 18/30 ATK 8 DEF 2
```

**코드 해석**

- `Main`의 `hero`는 `if`와 `else`, `try`와 `catch` 어느 길로 가도 반드시 값이 들어갑니다. 불러오기에 실패해도 `catch`에서 새 용사를 만들어 게임은 계속됩니다.
- `foreach`가 몬스터를 차례로 꺼내 `Battle`에 넘깁니다. `Battle`이 `false`를 돌려주면 `break`로 남은 몬스터를 건너뜁니다.
- `monsters.Count(m => !m.IsAlive())`는 배열에서 체력이 `0`인 몬스터만 셉니다. 도망쳐서 중간에 멈춰도 실제로 쓰러뜨린 수만 나옵니다.
- 저장은 용사가 살아 있을 때만 합니다. 쓰러진 상태를 저장하면 다음 실행이 체력 `0`으로 시작해 바로 끝나기 때문입니다.
- 새 몬스터를 넣을 때는 `Monster`를 상속한 클래스를 하나 만들고 `monsters` 배열에 넣기만 하면 됩니다. `Battle`과 `Main`의 나머지는 그대로입니다.

이 장은 메뉴로 턴을 진행하는 텍스트 RPG까지입니다. 화면을 지우고 원하는 자리에 글자를 그리며 키 입력을 실시간으로 받는 콘솔 게임은 Chapter 24에서 만듭니다.

### 연습문제

**문제 1**

- 문제: 전투에서 이기면 포션을 1개 얻게 하세요. `Player`에 포션을 1개 늘리는 `AddPotion()` 메서드를 만들고, 승리 문장 다음에 `포션 1개 획득`을 출력합니다.
- 입력: 19-6에서 본 폴더의 `save.txt`를 지워 새 용사로 시작한 뒤, 전투 메뉴 번호. 슬라임에게 `1`을 세 번
- 출력: 슬라임 전투의 마지막 두 줄
  ```text
  승리! 슬라임 처치
  포션 1개 획득
  ```
  그다음 고블린 전투 첫 상태 줄에 `포션 2`가 보일 것
- 조건: `Potions`의 `private set`은 그대로 둘 것. `Main`에서 `hero.Potions++`처럼 바꾸지 말고 메서드로 늘릴 것

**문제 2**

- 문제: 새 몬스터 `Bat`을 만들어 `monsters` 배열 맨 앞에 넣으세요. 박쥐는 이름 `박쥐`, 체력 `12`, 공격력 `6`, 방어력 `0`입니다. 차례가 오면 공격한 뒤 자기 체력을 `2` 회복합니다.
- 입력: 전투 메뉴 번호. 박쥐에게 `1` 입력
- 출력: 박쥐의 반격 줄
  ```text
  박쥐의 흡혈! 용사에게 4 피해, 박쥐 HP 2 회복
  ```
- 조건: `Monster`를 상속하고 `Act`를 `override`할 것. `Battle` 메서드는 한 글자도 고치지 않을 것

**문제 3**

- 문제: 망가진 세이브 파일을 막으세요. `LoadPlayer`에서 체력이 `1`보다 작거나 최대 체력보다 크면 예외를 던집니다.
- 입력: 한 번 실행해 `save.txt`를 만든 뒤, 메모장으로 둘째 줄 체력을 `99`로 고치고 다시 실행
- 출력: 첫 두 줄
  ```text
  불러오기 실패: 세이브 파일 값 오류
  용사 HP 30/30 ATK 8 DEF 2
  ```
- 조건: 검사는 `LoadPlayer` 안에서 `throw new Exception("세이브 파일 값 오류")`로 할 것. `Main`의 `try`/`catch`는 고치지 않을 것

### 정답 포인트

- 문제 1: `Player` 안에 `public void AddPotion() { Potions++; }`를 두고, `Battle`의 승리 `if` 안에서 `hero.AddPotion();` 다음 `Console.WriteLine("포션 1개 획득");`
- 문제 2: `class Bat : Monster`의 생성자는 `: base("박쥐", 12, 6, 0)`. `Act`에서 `target.TakeDamage(Atk)`로 피해를 주고 `Heal(2)`를 부른 뒤 한 줄로 출력. `Heal`은 `Character`의 `public` 메서드라 그대로 부를 수 있음
- 문제 3: `int hp = int.Parse(lines[1]);`, `int maxHp = int.Parse(lines[2]);`로 먼저 꺼낸 뒤 `if (hp < 1 || hp > maxHp)`이면 `throw`. 예외는 `Main`의 `catch (Exception ex)`가 받아 새 용사로 시작
- 공통: 상태는 클래스와 `private set`으로 지키고, 바꾸는 일은 메서드가 맡음. 몬스터마다 다른 행동은 `override`로 넣고, 전투 규칙은 `Battle` 한 곳에 둠

---

[상위 문서로 돌아가기](./README.md)
