# Chapter 29 enum

## 학습 목표

- 정해진 선택지를 숫자나 문자열 대신 `enum`으로 나타내야 하는 이유를 설명할 수 있다.
- `enum`을 선언하고 변수, 매개변수, 반환형, 프로퍼티의 타입으로 쓸 수 있다.
- `enum` 값을 `==`, `!=`, `switch`로 나눌 수 있다.
- `enum`과 정수, 문자열을 서로 바꾸고, 목록에 없는 값을 `Enum.IsDefined`로 걸러 낼 수 있다.
- `Enum.GetValues`로 `enum`의 모든 값을 순회할 수 있다.
- `enum`을 상태 변수와 `Dictionary`의 키로 쓸 수 있다.
- 멤버를 중간에 끼워 넣으면 저장된 숫자의 뜻이 바뀌는 이유를 설명하고 막을 수 있다.

## 본문

### 29-1 숫자와 문자열로 선택지를 나타내면

게임에는 "정해진 몇 가지 중 하나"인 값이 많습니다. 용사의 상태는 대기, 이동, 공격 중 하나이고, 방향은 위, 아래, 왼쪽, 오른쪽 중 하나입니다. 몬스터 종류, 아이템 등급, 메뉴 항목도 마찬가지입니다.

지금까지 배운 타입만으로 이런 값을 나타내는 방법은 두 가지입니다.

- 숫자로 정하기: `0`은 대기, `1`은 이동, `2`는 공격이라고 약속하고 `int`에 담습니다.
- 문자열로 정하기: `"Idle"`, `"Move"`, `"Attack"`을 `string`에 담습니다.

두 방법 모두 빌드도 되고 실행도 됩니다. 문제는 잘못된 값이 들어갔을 때 드러납니다.

```csharp
using System;

class Program
{
    static void PrintByNumber(int state)
    {
        if (state == 0)
        {
            Console.WriteLine("가만히 서 있다");
        }
        else if (state == 1)
        {
            Console.WriteLine("걷는다");
        }
        else if (state == 2)
        {
            Console.WriteLine("칼을 휘두른다");
        }
        else
        {
            Console.WriteLine($"알 수 없는 상태: {state}");
        }
    }

    static void PrintByText(string state)
    {
        if (state == "Idle")
        {
            Console.WriteLine("가만히 서 있다");
        }
        else if (state == "Move")
        {
            Console.WriteLine("걷는다");
        }
        else if (state == "Attack")
        {
            Console.WriteLine("칼을 휘두른다");
        }
        else
        {
            Console.WriteLine($"알 수 없는 상태: {state}");
        }
    }

    static void Main()
    {
        int numberState = 2;
        PrintByNumber(numberState);
        numberState = 7;
        PrintByNumber(numberState);

        string textState = "Attack";
        PrintByText(textState);
        textState = "Atack";
        PrintByText(textState);
    }
}
```

**실행 결과**

```text
칼을 휘두른다
알 수 없는 상태: 7
칼을 휘두른다
알 수 없는 상태: Atack
```

- 첫 줄은 맞게 나왔지만, `int numberState = 2;`만 보고는 `2`가 공격이라는 것을 알 수 없습니다. 약속을 기억하거나 `PrintByNumber`를 열어 봐야 합니다.
- `numberState = 7;`은 아무 경고 없이 빌드됩니다. `int`에는 어떤 정수든 들어가므로, 컴파일러는 7이 약속에 없는 값이라는 것을 모릅니다.
- 문자열은 읽기 쉽지만 `"Atack"`처럼 한 글자를 빠뜨린 오타도 그대로 빌드됩니다. 실행해서 이상한 결과를 본 뒤에야 오타를 찾게 됩니다.

정리하면, 숫자와 문자열은 "이 변수에는 이 몇 가지만 들어간다"는 약속을 컴파일러에게 알려 줄 방법이 없습니다. 약속은 사람의 기억에만 있고, 어긴 것은 실행해 봐야 드러납니다.

### 29-2 `enum` 선언과 사용

**열거형**은 정해진 선택지 몇 개에 이름을 붙여 만든 새 타입입니다. C#에서는 `enum` 예약어로 선언합니다. 영어 enumeration(하나하나 늘어놓기)을 줄인 말입니다.

```text
enum 타입이름
{
    이름1,
    이름2,
    이름3
}
```

- 중괄호 안의 이름 하나하나를 열거형의 **멤버**라고 합니다. 멤버 사이는 쉼표로 나눕니다.
- 타입 이름과 멤버 이름은 클래스처럼 `PascalCase`로 짓습니다.
- `enum`은 클래스와 같은 자리, 곧 `class Program` 바깥에 선언합니다. 클래스 안에 선언하는 방법은 29-14에서 다룹니다.

선언한 열거형은 `int`, `string`처럼 변수의 타입으로 씁니다. 값은 `타입이름.멤버이름`으로 적습니다.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack
}

class Program
{
    static void Main()
    {
        PlayerState state = PlayerState.Idle;
        Console.WriteLine(state);

        state = PlayerState.Attack;
        Console.WriteLine(state);
        Console.WriteLine($"지금 상태: {state}");
    }
}
```

**실행 결과**

```text
Idle
Attack
지금 상태: Attack
```

- `PlayerState state`는 `PlayerState` 타입 변수입니다. 이 변수에 넣을 수 있는 값은 `PlayerState.Idle`, `PlayerState.Move`, `PlayerState.Attack`입니다.
- `Console.WriteLine(state)`는 멤버 **이름**을 그대로 출력합니다. 문자열 보간 `{state}`에서도 이름이 나옵니다.
- 코드를 읽는 사람도 `PlayerState.Attack`만 보면 무슨 상태인지 바로 압니다.

이제 29-1에서 문제였던 두 실수를 `enum`으로 다시 저질러 봅니다. 먼저 오타입니다.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack
}

class Program
{
    static void Main()
    {
        PlayerState state = PlayerState.Atack;
        Console.WriteLine(state);
    }
}
```

**빌드 오류**

```text
Program.cs(14,41): error CS0117: 'PlayerState'에는 'Atack'에 대한 정의가 포함되어 있지 않습니다.
```

- `PlayerState`에 `Atack`이라는 멤버가 없으므로 빌드가 멈춥니다. 문자열 `"Atack"`은 실행해야 드러났지만, `enum`은 빌드할 때 잡힙니다.
- Visual Studio에서는 `PlayerState.`까지 치면 멤버 목록이 자동 완성으로 뜨므로, 처음부터 오타를 낼 일도 줄어듭니다.

다음은 약속에 없는 숫자를 넣는 실수입니다.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack
}

class Program
{
    static void Main()
    {
        PlayerState state = PlayerState.Idle;
        state = 2;
        Console.WriteLine(state);
    }
}
```

**빌드 오류**

```text
Program.cs(15,17): error CS0266: 암시적으로 'int' 형식을 'PlayerState' 형식으로 변환할 수 없습니다. 명시적 변환이 있습니다. 캐스트가 있는지 확인하세요.
```

- `PlayerState`와 `int`는 서로 다른 타입이므로 정수를 그냥 대입할 수 없습니다. `int numberState = 7;`이 아무 문제 없이 들어가던 것과 다릅니다.
- 메시지 끝의 "명시적 변환이 있습니다"는 캐스트를 쓰면 바꿀 수 있다는 뜻입니다. 정수와 `enum`을 오가는 캐스트는 29-6과 29-8에서 다룹니다.

### 29-3 비교와 `if`

`enum` 값은 `==`와 `!=`로 비교합니다. 비교 결과는 `bool`이므로 `if`의 조건식에 그대로 씁니다. 같은 `enum` 타입끼리만 비교할 수 있습니다.

`enum`으로 배열도 만들 수 있습니다. 아래는 용사가 세 턴 동안 차례로 가질 상태를 배열에 넣어 두고, 상태에 따라 다른 일을 하는 예입니다.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack
}

class Program
{
    static void Main()
    {
        PlayerState[] states = { PlayerState.Idle, PlayerState.Attack, PlayerState.Move };
        int slimeHp = 30;

        foreach (PlayerState state in states)
        {
            Console.WriteLine($"용사 상태: {state}");

            if (state == PlayerState.Attack)
            {
                slimeHp -= 10;
                Console.WriteLine($"  슬라임에게 10 피해, 남은 Hp {slimeHp}");
            }

            if (state != PlayerState.Idle)
            {
                Console.WriteLine("  용사가 움직이는 중");
            }
        }
    }
}
```

**실행 결과**

```text
용사 상태: Idle
용사 상태: Attack
  슬라임에게 10 피해, 남은 Hp 20
  용사가 움직이는 중
용사 상태: Move
  용사가 움직이는 중
```

- 첫 턴은 `Idle`이라 두 `if`가 모두 거짓입니다. 상태 줄만 출력됩니다.
- 둘째 턴은 `Attack`이므로 `== PlayerState.Attack`이 참이 되어 슬라임의 Hp가 줄고, `Idle`이 아니므로 `!=` 쪽도 참입니다.
- 셋째 턴의 `Move`는 공격이 아니지만 `Idle`도 아니므로 둘째 `if`만 실행됩니다.
- `PlayerState[]`는 `int[]`와 같은 방법으로 만들고 `foreach`로 돌립니다. 요소 하나하나가 `PlayerState` 값입니다.

### 29-4 `enum`과 `switch`

선택지가 몇 개로 정해져 있으니 `enum`은 Chapter 05의 `switch`와 잘 맞습니다. `case` 뒤에 `enum` 멤버를 적고, 멤버마다 할 일을 씁니다.

아래 `PlayerState`에는 처음 만든 세 멤버 뒤에 `Jump`를 새로 붙였습니다. 그런데 `PrintAction`의 `switch`에는 `Jump`의 `case`를 깜빡 잊고 넣지 않았습니다.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack,
    Jump
}

class Program
{
    static void PrintAction(PlayerState state)
    {
        switch (state)
        {
            case PlayerState.Idle:
                Console.WriteLine("가만히 서 있다");
                break;
            case PlayerState.Move:
                Console.WriteLine("걷는다");
                break;
            case PlayerState.Attack:
                Console.WriteLine("칼을 휘두른다");
                break;
            default:
                Console.WriteLine($"처리하지 않은 상태: {state}");
                break;
        }
    }

    static void Main()
    {
        PrintAction(PlayerState.Idle);
        PrintAction(PlayerState.Move);
        PrintAction(PlayerState.Attack);
        PrintAction(PlayerState.Jump);
    }
}
```

**실행 결과**

```text
가만히 서 있다
걷는다
칼을 휘두른다
처리하지 않은 상태: Jump
```

- `case PlayerState.Move:`처럼 `case` 뒤에 멤버를 적습니다. 정수 `switch`와 마찬가지로 각 `case`는 `break`로 끝냅니다.
- `Jump`에 해당하는 `case`가 없으므로 `default`로 갔습니다. 컴파일러는 `case`가 빠졌다고 알려 주지 않습니다.
- `default`에서 상태 이름을 출력해 두면, 멤버를 추가하고 `case`를 빠뜨렸을 때 실행 결과에서 바로 눈에 띕니다. `enum`에 멤버를 추가했다면 그 `enum`을 쓰는 `switch`를 모두 찾아 `case`를 채웁니다.

### 29-5 메서드와 클래스에서 쓰기

`enum`은 타입이므로 `int`를 쓸 수 있는 곳이면 어디에나 쓸 수 있습니다. 매개변수, 반환형, 프로퍼티의 타입이 모두 됩니다.

- 매개변수 타입이 `enum`이면 호출하는 쪽은 그 `enum`의 값만 넘길 수 있습니다. `Opposite(2)`나 `Opposite("Up")`은 빌드 오류입니다.
- 반환형이 `enum`이면 메서드가 돌려주는 값도 목록 안의 값입니다.
- 프로퍼티 타입이 `enum`이면 객체의 종류나 상태를 정해진 목록으로 나타낼 수 있습니다.

```csharp
using System;

enum Direction
{
    Up,
    Down,
    Left,
    Right
}

enum MonsterType
{
    Slime,
    Goblin,
    Orc
}

class Monster
{
    public string Name { get; }
    public MonsterType Type { get; }

    public Monster(string name, MonsterType type)
    {
        Name = name;
        Type = type;
    }
}

class Program
{
    static Direction Opposite(Direction d)
    {
        switch (d)
        {
            case Direction.Up:
                return Direction.Down;
            case Direction.Down:
                return Direction.Up;
            case Direction.Left:
                return Direction.Right;
            case Direction.Right:
                return Direction.Left;
            default:
                return d;
        }
    }

    static void Main()
    {
        Direction d = Direction.Left;
        Console.WriteLine($"{d}의 반대: {Opposite(d)}");
        Console.WriteLine($"{Direction.Up}의 반대: {Opposite(Direction.Up)}");

        Monster monster = new Monster("고블린", MonsterType.Goblin);
        Console.WriteLine($"{monster.Name}의 종류: {monster.Type}");

        if (monster.Type == MonsterType.Goblin)
        {
            Console.WriteLine("고블린은 금화를 훔쳐 달아납니다.");
        }
    }
}
```

**실행 결과**

```text
Left의 반대: Right
Up의 반대: Down
고블린의 종류: Goblin
고블린은 금화를 훔쳐 달아납니다.
```

- `Opposite`는 `Direction`을 받아 `Direction`을 돌려줍니다. `case` 안에서 `return`하면 메서드가 끝나므로 `break`가 필요 없습니다.
- 네 방향을 모두 `case`로 적었는데도 `default`가 있습니다. 이것을 빼면 `error CS0161: 'Program.Opposite(Direction)': 코드 경로 중 일부만 값을 반환합니다.`가 납니다. 컴파일러는 `Direction` 변수에 네 멤버가 아닌 값이 들어올 수도 있다고 보기 때문입니다. 그런 값이 어떻게 생기는지는 29-8에서 확인합니다.
- `Monster`의 `Type` 프로퍼티는 `MonsterType` 타입입니다. 생성자에 `MonsterType.Goblin`을 넘겼고, `monster.Type`을 출력하면 `Goblin`이 나옵니다.
- 몬스터 종류를 문자열로 받았다면 `"goblin"`, `"Goblin "`처럼 조금씩 다른 값이 섞일 수 있습니다. `MonsterType`으로 받으면 세 가지 말고는 넘길 수 없습니다.

### 29-6 속은 정수다

`enum`의 멤버는 이름만 있는 것처럼 보이지만, 속에는 정수가 하나씩 들어 있습니다. 따로 정하지 않으면 첫 멤버가 `0`, 다음이 `1`, 그다음이 `2`처럼 0부터 차례로 붙습니다.

이 정수는 `(int)` 캐스트로 꺼냅니다. Chapter 04에서 `(int)3.7`로 실수를 정수로 바꾼 것과 같은 모양입니다. `int n = PlayerState.Move;`처럼 캐스트 없이 대입하면 29-2와 같은 CS0266 오류가 납니다.

속이 정수이므로 `enum` 타입의 필드, 프로퍼티, 배열 요소에는 기본값이 있습니다. `int`의 기본값이 `0`이듯, `enum`의 기본값은 숫자 `0`에 해당하는 멤버입니다.

```csharp
using System;

enum PlayerState
{
    Idle,
    Move,
    Attack
}

enum ItemGrade
{
    Legendary,
    Rare,
    Common
}

class Player
{
    public PlayerState State { get; set; }
}

class Item
{
    public string Name { get; set; } = "";
    public ItemGrade Grade { get; set; }
}

class Program
{
    static void Main()
    {
        Console.WriteLine((int)PlayerState.Idle);
        Console.WriteLine((int)PlayerState.Move);
        Console.WriteLine((int)PlayerState.Attack);

        Player player = new Player();
        Console.WriteLine($"새 용사의 상태: {player.State}");

        Item item = new Item();
        item.Name = "낡은 검";
        Console.WriteLine($"{item.Name}의 등급: {item.Grade}");

        PlayerState[] states = new PlayerState[2];
        Console.WriteLine($"배열 요소: {states[0]}, {states[1]}");
    }
}
```

**실행 결과**

```text
0
1
2
새 용사의 상태: Idle
낡은 검의 등급: Legendary
배열 요소: Idle, Idle
```

- `Idle`, `Move`, `Attack`이 차례로 `0`, `1`, `2`입니다.
- `player.State`에는 아무것도 대입하지 않았는데 `Idle`이 나왔습니다. 기본값 `0`에 해당하는 멤버가 `Idle`이기 때문입니다. 새 용사가 대기 상태로 시작하므로 자연스럽습니다.
- `item.Grade`도 대입하지 않았는데 `Legendary`가 나왔습니다. `ItemGrade`의 첫 멤버가 `Legendary`라서, 등급을 깜빡 잊고 정하지 않은 낡은 검이 전설 등급이 되어 버렸습니다.
- `new PlayerState[2]`로 만든 배열도 요소가 모두 `Idle`로 채워집니다. Chapter 07에서 `new int[5]`가 `0`으로 채워진 것과 같습니다.

그래서 `enum`의 첫 멤버에는 "아직 정하지 않음"이나 "기본 상태"를 뜻하는 것을 둡니다. `ItemGrade`라면 `None, Common, Rare, Legendary`처럼 `None`을 맨 앞에 두면, 등급을 빠뜨린 아이템은 `None`으로 나와 실수가 바로 보입니다.

> 정수 중 `0`만은 예외로 `state = 0;`처럼 캐스트 없이 `enum` 변수에 대입할 수 있습니다. `0`이 언제나 기본값에 해당하기 때문입니다. 그래도 읽는 사람이 뜻을 알 수 없으므로 `state = PlayerState.Idle;`처럼 멤버 이름으로 씁니다.

### 29-7 값 직접 정하기

멤버 뒤에 `= 숫자`를 붙이면 그 멤버의 정수를 직접 정할 수 있습니다. 직접 정하지 않은 멤버는 바로 앞 멤버의 숫자에 1을 더한 값이 됩니다. 일부만 정하고 나머지는 자동으로 붙게 섞어 쓸 수도 있습니다.

```csharp
using System;

enum Rank
{
    Bronze = 1,
    Silver = 5,
    Gold = 10
}

enum Floor
{
    Lobby = 1,
    Shop,
    Arena,
    Roof = 10,
    Sky
}

class Program
{
    static void Main()
    {
        Console.WriteLine($"{Rank.Bronze} = {(int)Rank.Bronze}");
        Console.WriteLine($"{Rank.Silver} = {(int)Rank.Silver}");
        Console.WriteLine($"{Rank.Gold} = {(int)Rank.Gold}");

        Console.WriteLine($"{Floor.Lobby} = {(int)Floor.Lobby}");
        Console.WriteLine($"{Floor.Shop} = {(int)Floor.Shop}");
        Console.WriteLine($"{Floor.Arena} = {(int)Floor.Arena}");
        Console.WriteLine($"{Floor.Roof} = {(int)Floor.Roof}");
        Console.WriteLine($"{Floor.Sky} = {(int)Floor.Sky}");
    }
}
```

**실행 결과**

```text
Bronze = 1
Silver = 5
Gold = 10
Lobby = 1
Shop = 2
Arena = 3
Roof = 10
Sky = 11
```

- `Rank`는 세 멤버 모두 숫자를 직접 정했습니다. 숫자 사이가 떨어져 있어도 됩니다.
- `Floor`는 `Lobby = 1`만 정했으므로 `Shop`과 `Arena`가 이어서 `2`, `3`이 됩니다. `Roof = 10`에서 다시 정했으므로 그 뒤의 `Sky`는 `11`입니다.
- `Floor`처럼 숫자 자체에 뜻이 있을 때 직접 정합니다. 로비가 1층이므로 `(int)Floor.Lobby`를 그대로 층 번호로 쓸 수 있습니다.

숫자를 직접 정하는 더 중요한 이유는 **저장**입니다. 세이브 파일에 `enum`을 숫자로 적어 두면, 나중에 멤버 순서가 바뀌어도 같은 숫자가 같은 멤버를 가리켜야 합니다. 숫자를 직접 정해 두면 순서와 상관없이 숫자가 고정됩니다. 순서가 바뀌면 실제로 무슨 일이 생기는지는 29-14에서 봅니다.

### 29-8 정수를 `enum`으로

반대로 정수를 `enum`으로 바꿀 때는 `(Rank)5`처럼 `enum` 타입으로 캐스트합니다. 세이브 파일에서 읽은 숫자를 다시 등급으로 되돌릴 때 이렇게 씁니다.

그런데 이 캐스트는 숫자가 멤버 목록에 있는지 검사하지 않습니다. 목록에 없는 숫자를 넣어도 오류 없이 바뀌고, 출력하면 이름 대신 숫자가 나옵니다.

숫자가 목록에 있는지는 **`Enum.IsDefined`** 메서드로 확인합니다. `Enum.IsDefined(typeof(Rank), 99)`처럼 첫 인자에 `typeof(타입이름)`을, 둘째 인자에 확인할 값을 넘기면 목록에 있을 때 `true`를 돌려줍니다. `typeof(Rank)`는 `Rank`라는 타입 자체를 가리키는 표현입니다. `typeof`와 어트리뷰트는 Chapter 31에서 다룹니다.

```csharp
using System;

enum Rank
{
    Bronze = 1,
    Silver = 5,
    Gold = 10
}

class Program
{
    static void Main()
    {
        Rank silver = (Rank)5;
        Rank strange = (Rank)99;
        Console.WriteLine($"(Rank)5 -> {silver}");
        Console.WriteLine($"(Rank)99 -> {strange}");

        Console.WriteLine($"5는 목록에 있음: {Enum.IsDefined(typeof(Rank), 5)}");
        Console.WriteLine($"99는 목록에 있음: {Enum.IsDefined(typeof(Rank), 99)}");

        int[] loaded = { 1, 7, 10 };

        foreach (int number in loaded)
        {
            if (Enum.IsDefined(typeof(Rank), number))
            {
                Console.WriteLine($"{number}: {(Rank)number}");
            }
            else
            {
                Console.WriteLine($"{number}: 없는 등급 번호");
            }
        }
    }
}
```

**실행 결과**

```text
(Rank)5 -> Silver
(Rank)99 -> 99
5는 목록에 있음: True
99는 목록에 있음: False
1: Bronze
7: 없는 등급 번호
10: Gold
```

- `(Rank)5`는 숫자 `5`에 해당하는 `Silver`입니다.
- `(Rank)99`는 오류 없이 만들어졌고, 출력하니 이름 대신 `99`가 나왔습니다. `Rank` 타입 변수에 목록에 없는 값이 들어간 것입니다. 29-5의 `switch`에 `default`가 필요했던 이유가 이것입니다.
- `Enum.IsDefined`는 `5`에는 `True`, `99`에는 `False`를 돌려줍니다.
- 아래쪽 반복문은 파일에서 읽어 온 숫자라고 생각하면 됩니다. `IsDefined`로 먼저 확인하고, 목록에 있을 때만 캐스트해서 씁니다. 바깥에서 들어온 숫자는 언제나 이렇게 확인합니다.

### 29-9 문자열과 `enum`

`enum` 값을 문자열로 바꿀 때는 `ToString()`을 부릅니다. 결과는 멤버 이름입니다. 지금까지 `Console.WriteLine(state)`가 이름을 출력한 것도 안에서 `ToString()`을 불렀기 때문입니다.

문자열을 `enum`으로 바꿀 때는 **`Enum.TryParse`**를 씁니다. Chapter 08의 `int.TryParse`와 같은 모양입니다.

```text
Enum.TryParse(문자열, out 타입 변수)          대소문자를 구분
Enum.TryParse(문자열, true, out 타입 변수)    대소문자를 무시
```

- 바꾸기에 성공하면 `true`를 돌려주고 `out` 변수에 결과를 담습니다. 실패하면 `false`를 돌려주고, `out` 변수에는 기본값인 숫자 `0`에 해당하는 값이 들어갑니다. 바꾼 결과가 아니므로 쓰지 않습니다.
- `out Rank rank`처럼 `out` 뒤의 타입을 보고 어떤 `enum`으로 바꿀지 정합니다.
- 둘째 인자 자리에 `true`를 넣으면 `"gold"`, `"GOLD"`도 `Gold`로 바꿉니다. 사용자가 직접 타이핑한 이름을 받을 때 씁니다.

아래는 여러 입력을 세 가지 방법으로 바꿔 보는 예입니다.

```csharp
using System;

enum Rank
{
    Bronze = 1,
    Silver = 5,
    Gold = 10
}

class Program
{
    static string ParseRank(string input, bool ignoreCase)
    {
        if (Enum.TryParse(input, ignoreCase, out Rank rank))
        {
            return rank.ToString();
        }
        return "실패";
    }

    static string ParseRankSafe(string input)
    {
        if (Enum.TryParse(input, true, out Rank rank) && Enum.IsDefined(typeof(Rank), rank))
        {
            return rank.ToString();
        }
        return "실패";
    }

    static void Main()
    {
        string text = Rank.Gold.ToString();
        Console.WriteLine($"ToString: {text}, 글자 수 {text.Length}");

        string[] inputs = { "Gold", "gold", "Diamond", "5", "99" };
        Console.WriteLine("입력 -> 구분 / 무시 / 무시와 IsDefined");

        foreach (string input in inputs)
        {
            Console.WriteLine($"\"{input}\" -> {ParseRank(input, false)} / {ParseRank(input, true)} / {ParseRankSafe(input)}");
        }
    }
}
```

**실행 결과**

```text
ToString: Gold, 글자 수 4
입력 -> 구분 / 무시 / 무시와 IsDefined
"Gold" -> Gold / Gold / Gold
"gold" -> 실패 / Gold / Gold
"Diamond" -> 실패 / 실패 / 실패
"5" -> Silver / Silver / Silver
"99" -> 99 / 99 / 실패
```

- `Rank.Gold.ToString()`은 문자열 `"Gold"`입니다. 문자열이므로 `Length`로 글자 수도 셀 수 있습니다.
- `"gold"`는 대소문자를 구분하면 실패하고, `true`를 넣어 무시하면 `Gold`로 바뀝니다.
- `"Diamond"`는 어느 방법으로도 실패합니다. 멤버 이름에 없기 때문입니다.
- `"5"`, `"99"`처럼 숫자로 된 문자열은 `TryParse`가 **숫자로 읽어서** 성공시킵니다. 그래서 `"99"`도 성공하고 `99`라는 목록 밖의 값이 나옵니다. 29-8의 캐스트와 같은 함정입니다.
- 마지막 방법처럼 `TryParse`가 성공한 뒤 `Enum.IsDefined`로 한 번 더 확인하면 목록 밖의 값을 걸러 낼 수 있습니다. `&&`는 단락 평가를 하므로 `TryParse`가 실패하면 `IsDefined`는 실행되지 않습니다.

사용자에게서 이름을 받을 때도 같은 방법을 씁니다. `string input = Console.ReadLine() ?? "";`로 한 줄을 읽고, `ParseRankSafe`와 같은 조건으로 바꾸면 됩니다. `TryParse`는 입력 앞뒤의 공백도 무시하므로 `" Gold "`도 `Gold`가 됩니다.

### 29-10 모든 값 순회하기

메뉴나 선택지 목록을 출력하려면 `enum`의 멤버를 하나씩 모두 꺼내야 합니다. **`Enum.GetValues(typeof(타입이름))`**은 그 `enum`의 모든 값을 배열로 돌려줍니다. 순서는 정수가 작은 것부터입니다.

`Enum.GetValues`가 돌려주는 배열은 요소의 타입이 `MenuItem`이라고 정해져 있지 않으므로, `foreach (MenuItem item in ...)`처럼 반복 변수의 타입을 직접 적어 하나씩 꺼냅니다.

```csharp
using System;

enum MenuItem
{
    Start = 1,
    Load,
    Option,
    Quit
}

class Program
{
    static void Main()
    {
        Console.WriteLine("=== 메뉴 ===");

        foreach (MenuItem item in Enum.GetValues(typeof(MenuItem)))
        {
            Console.WriteLine($"{(int)item}: {item}");
        }

        Console.WriteLine($"메뉴 수: {Enum.GetValues(typeof(MenuItem)).Length}");
    }
}
```

**실행 결과**

```text
=== 메뉴 ===
1: Start
2: Load
3: Option
4: Quit
메뉴 수: 4
```

- `foreach`가 `Start`부터 `Quit`까지 네 멤버를 차례로 꺼냈습니다. `(int)item`으로 번호를, `item`으로 이름을 출력해 `번호: 이름` 메뉴를 만들었습니다.
- `Enum.GetValues(...)`도 배열이므로 `Length`로 멤버 수를 알 수 있습니다.
- 메뉴 항목을 하나씩 `Console.WriteLine`으로 적지 않았습니다. 그래서 `enum` 맨 뒤에 `Shop`을 추가하면 코드의 다른 곳은 하나도 고치지 않아도 `5: Shop`이 메뉴에 나타납니다.

### 29-11 이미 써 온 `enum`

Chapter 24에서 쓴 `ConsoleColor`와 `ConsoleKey`도 `enum`입니다. .NET이 미리 선언해 둔 열거형입니다.

| 열거형 | 멤버 예 | 쓰던 곳 |
|---|---|---|
| `ConsoleColor` | `Black`, `Red`, `Green`, `Yellow`, `White` | `Console.ForegroundColor = ConsoleColor.Green;` |
| `ConsoleKey` | `UpArrow`, `DownArrow`, `LeftArrow`, `RightArrow`, `Spacebar`, `Escape`, `A`\~`Z` | `Console.ReadKey(true).Key`의 결과 |

그래서 `ConsoleKey`도 `switch`로 나눌 수 있습니다. Chapter 24의 뱀 게임은 방향을 `dx`, `dy` 두 정수로 나타냈습니다. `dx = 0; dy = -1;`이 위쪽이라는 것은 약속일 뿐이고, `dx = 3;` 같은 값도 들어갑니다. 방향을 `enum Direction`으로 바꾸면 방향은 네 가지만 있게 됩니다.

아래 예는 키 입력 대신 배열에 넣어 둔 키를 차례로 써서, 키에 따라 방향을 정하고 그 방향으로 머리를 한 칸 옮깁니다.

```csharp
using System;

enum Direction
{
    Up,
    Down,
    Left,
    Right
}

class Program
{
    static void Move(Direction d, ref int x, ref int y)
    {
        switch (d)
        {
            case Direction.Up:
                y--;
                break;
            case Direction.Down:
                y++;
                break;
            case Direction.Left:
                x--;
                break;
            case Direction.Right:
                x++;
                break;
        }
    }

    static void Main()
    {
        ConsoleColor color = ConsoleColor.Green;
        Console.WriteLine($"{color} = {(int)color}");
        Console.WriteLine($"{ConsoleKey.A} = {(int)ConsoleKey.A}");

        ConsoleKey[] keys = { ConsoleKey.RightArrow, ConsoleKey.DownArrow, ConsoleKey.Spacebar, ConsoleKey.LeftArrow };
        Direction dir = Direction.Right;
        int x = 5;
        int y = 5;

        foreach (ConsoleKey key in keys)
        {
            switch (key)
            {
                case ConsoleKey.UpArrow:
                    dir = Direction.Up;
                    break;
                case ConsoleKey.DownArrow:
                    dir = Direction.Down;
                    break;
                case ConsoleKey.LeftArrow:
                    dir = Direction.Left;
                    break;
                case ConsoleKey.RightArrow:
                    dir = Direction.Right;
                    break;
                default:
                    break;
            }

            Move(dir, ref x, ref y);
            Console.WriteLine($"{key} -> {dir}, 머리 위치 ({x}, {y})");
        }
    }
}
```

**실행 결과**

```text
Green = 10
A = 65
RightArrow -> Right, 머리 위치 (6, 5)
DownArrow -> Down, 머리 위치 (6, 6)
Spacebar -> Down, 머리 위치 (6, 7)
LeftArrow -> Left, 머리 위치 (5, 7)
```

- `ConsoleColor.Green`의 속 정수는 `10`, `ConsoleKey.A`는 `65`입니다. 직접 만든 `enum`과 똑같이 `(int)`로 꺼낼 수 있습니다.
- `switch (key)`는 `ConsoleKey` 값으로 나눕니다. 방향키 넷은 `dir`을 바꾸고, 그 밖의 키는 `default`에서 아무것도 하지 않습니다.
- `Spacebar`를 눌렀을 때는 방향이 그대로 `Down`이라 머리가 계속 아래로 갔습니다. 뱀 게임에서 다른 키를 눌러도 뱀이 하던 대로 움직이는 것과 같습니다.
- `Move`는 `Direction` 하나만 보고 좌표를 바꿉니다. `dx`, `dy` 두 변수를 함께 맞춰 줄 필요가 없습니다.
- 실제 게임에서는 배열 대신 `Console.ReadKey(true).Key`로 받은 키를 같은 `switch`에 넣습니다.

### 29-12 상태 변수

**상태 변수**는 대상이 지금 어떤 상태인지 담아 두는 변수입니다. 상태 변수의 타입을 `enum`으로 하면 가능한 상태가 목록으로 정해지고, `switch`로 상태마다 할 일을 나눌 수 있습니다.

상태 변수를 쓰는 프로그램에는 두 가지 일이 있습니다.

- 지금 상태에 따라 다르게 행동하기: 같은 입력이 들어와도 상태가 다르면 결과가 다릅니다.
- 다음 상태로 넘어가기: 정해진 규칙에 따라 상태 변수의 값을 바꿉니다.

아래 함정은 `Idle → Warning → Active → Idle` 순서로 한 턴에 한 단계씩 상태를 바꿉니다. 용사는 매 턴 같은 함정을 밟지만, 함정의 상태에 따라 결과가 다릅니다.

```text
   ┌──────┐      ┌─────────┐      ┌────────┐
   │ Idle │ ───▶ │ Warning │ ───▶ │ Active │
   └──────┘      └─────────┘      └────────┘
      ▲                               │
      └───────────────────────────────┘
```

```csharp
using System;

enum TrapPhase
{
    Idle,
    Warning,
    Active
}

class Program
{
    static TrapPhase Next(TrapPhase phase)
    {
        switch (phase)
        {
            case TrapPhase.Idle:
                return TrapPhase.Warning;
            case TrapPhase.Warning:
                return TrapPhase.Active;
            default:
                return TrapPhase.Idle;
        }
    }

    static void Main()
    {
        TrapPhase phase = TrapPhase.Idle;
        int hp = 100;

        for (int turn = 1; turn <= 4; turn++)
        {
            Console.Write($"{turn}턴 [{phase}] 용사가 함정을 밟았다: ");

            switch (phase)
            {
                case TrapPhase.Idle:
                    Console.WriteLine("아무 일도 없다");
                    break;
                case TrapPhase.Warning:
                    Console.WriteLine("바닥이 흔들린다");
                    break;
                case TrapPhase.Active:
                    hp -= 30;
                    Console.WriteLine($"불길에 30 피해, Hp {hp}");
                    break;
            }

            phase = Next(phase);
        }
    }
}
```

**실행 결과**

```text
1턴 [Idle] 용사가 함정을 밟았다: 아무 일도 없다
2턴 [Warning] 용사가 함정을 밟았다: 바닥이 흔들린다
3턴 [Active] 용사가 함정을 밟았다: 불길에 30 피해, Hp 70
4턴 [Idle] 용사가 함정을 밟았다: 아무 일도 없다
```

- `phase`가 상태 변수입니다. 매 턴 `switch (phase)`로 지금 상태에 맞는 일을 하고, 턴 끝에서 `phase = Next(phase);`로 다음 상태로 넘어갑니다.
- 네 턴 모두 "용사가 함정을 밟았다"는 같은 일이 일어났지만, 피해를 입은 것은 `Active`였던 3턴뿐입니다.
- `Next`의 `default`는 `Active`에서 `Idle`로 돌아가는 규칙입니다. 그래서 4턴에 다시 `Idle`이 되었습니다.
- 상태를 바꾸는 규칙이 `Next` 한곳에 모여 있으므로, `Warning`을 두 턴으로 늘리거나 새 상태를 넣을 때도 `Next`와 `switch`만 보면 됩니다.

### 29-13 `Dictionary`의 키로 쓰기

Chapter 25의 `Dictionary`는 키의 타입을 정할 수 있습니다. 아이템 개수를 셀 때 키를 `string`으로 하면, 이름에 오타가 나도 빌드 오류 없이 새 키가 하나 더 생깁니다. 키를 `enum`으로 하면 그런 실수가 빌드 단계에서 막힙니다.

```csharp
using System;
using System.Collections.Generic;

enum ItemType
{
    Potion,
    Sword,
    Key
}

class Program
{
    static void Main()
    {
        Dictionary<string, int> textBag = new Dictionary<string, int>();
        textBag["Potion"] = 2;
        textBag["Potoin"] = 1;
        Console.WriteLine($"문자열 키 개수: {textBag.Count}");

        Dictionary<ItemType, int> bag = new Dictionary<ItemType, int>();
        ItemType[] pickedUp = { ItemType.Potion, ItemType.Key, ItemType.Potion, ItemType.Potion };

        foreach (ItemType item in pickedUp)
        {
            if (bag.TryGetValue(item, out int count))
            {
                bag[item] = count + 1;
            }
            else
            {
                bag[item] = 1;
            }
        }

        foreach (KeyValuePair<ItemType, int> pair in bag)
        {
            Console.WriteLine($"{pair.Key} x{pair.Value}");
        }
    }
}
```

**실행 결과**

```text
문자열 키 개수: 2
Potion x3
Key x1
```

- `textBag`에는 포션을 두 번 넣으려 했지만 둘째 이름이 `"Potoin"`이라서 키가 두 개가 되었습니다. 포션 1개는 다른 키로 사라진 셈인데, 빌드도 실행도 아무 문제 없이 지나갑니다.
- `bag`은 키가 `ItemType`입니다. 주운 아이템을 하나씩 보면서 `TryGetValue`로 이미 있으면 1을 더하고, 없으면 1로 새로 넣었습니다.
- `foreach`의 반복 변수는 `KeyValuePair<ItemType, int>`입니다. `pair.Key`는 `ItemType` 값이라 출력하면 이름이 나옵니다.
- `Sword`는 한 번도 줍지 않았으므로 `bag`에 키가 없습니다. 개수가 0인 아이템까지 `enum` 순서대로 출력하려면 `Enum.GetValues`로 멤버를 돌면서 `TryGetValue`로 개수를 찾습니다.

키가 `ItemType`인 `Dictionary`에 문자열을 넣으려 하면 빌드 오류가 납니다.

```csharp
using System;
using System.Collections.Generic;

enum ItemType
{
    Potion,
    Sword,
    Key
}

class Program
{
    static void Main()
    {
        Dictionary<ItemType, int> bag = new Dictionary<ItemType, int>();
        bag["Potion"] = 3;
        Console.WriteLine(bag.Count);
    }
}
```

**빌드 오류**

```text
Program.cs(16,13): error CS1503: 1 인수: 'string'에서 'ItemType'(으)로 변환할 수 없습니다.
```

- 키 자리에는 `ItemType` 값만 올 수 있으므로 `"Potion"`이라는 문자열은 받지 않습니다. `bag[ItemType.Potion] = 3;`으로 고칩니다.
- `bag[ItemType.Potoin]`처럼 멤버 이름에 오타를 내면 29-2에서 본 CS0117 오류가 납니다. 어느 쪽이든 실행 전에 잡힙니다.

### 29-14 클래스 안의 `enum`과 값 추가 주의

`enum`은 클래스 안에도 선언할 수 있습니다. 그 클래스에서만 쓰는 상태라면 클래스 안에 두어 "이 클래스의 상태"라는 것을 드러냅니다.

- 클래스 안에서는 `Phase.Active`처럼 `enum` 이름부터 씁니다.
- 클래스 바깥에서는 `Trap.Phase.Active`처럼 클래스 이름을 앞에 붙입니다. 바깥에서 쓰려면 `enum`에 `public`을 붙여야 합니다.

클래스 안에 두든 바깥에 두든 속이 정수라는 점은 같습니다. 그래서 이미 쓰고 있는 `enum`의 **중간에** 멤버를 끼워 넣으면 위험합니다. 뒤쪽 멤버들의 숫자가 하나씩 밀리기 때문입니다.

아래 예는 같은 함정 클래스의 세 버전을 한 프로그램에 나란히 두었습니다. 옛 버전 `TrapV1`으로 상태를 숫자로 저장한 뒤, 중간에 `Ready`를 끼워 넣은 `TrapV2`와 숫자를 직접 고정한 `TrapV3`로 불러옵니다.

```csharp
using System;
using System.IO;

class TrapV1
{
    public enum Phase
    {
        Idle,
        Warning,
        Active
    }

    public Phase Current { get; set; } = Phase.Active;
}

class TrapV2
{
    public enum Phase
    {
        Idle,
        Ready,
        Warning,
        Active
    }
}

class TrapV3
{
    public enum Phase
    {
        Idle = 0,
        Ready = 3,
        Warning = 1,
        Active = 2
    }
}

class Program
{
    static void Main()
    {
        TrapV1 oldTrap = new TrapV1();
        File.WriteAllText("trap_save.txt", ((int)oldTrap.Current).ToString());
        Console.WriteLine($"저장: {oldTrap.Current} -> 파일 내용 {File.ReadAllText("trap_save.txt")}");
        Console.WriteLine($"바깥에서 비교: {oldTrap.Current == TrapV1.Phase.Active}");

        int loaded = int.Parse(File.ReadAllText("trap_save.txt"));
        TrapV2.Phase inserted = (TrapV2.Phase)loaded;
        TrapV3.Phase fixedNumber = (TrapV3.Phase)loaded;
        Console.WriteLine($"중간에 끼워 넣은 버전: {loaded} -> {inserted}");
        Console.WriteLine($"숫자를 고정한 버전: {loaded} -> {fixedNumber}");
    }
}
```

**실행 결과**

```text
저장: Active -> 파일 내용 2
바깥에서 비교: True
중간에 끼워 넣은 버전: 2 -> Warning
숫자를 고정한 버전: 2 -> Active
```

- `TrapV1` 안에서는 `= Phase.Active`처럼 짧게 썼고, `Main`에서는 `TrapV1.Phase.Active`처럼 클래스 이름을 붙였습니다.
- 옛 버전에서 `Active`는 `2`였으므로 파일에 `2`가 저장되었습니다.
- `TrapV2`는 `Idle` 다음에 `Ready`를 끼워 넣었습니다. `Warning`이 `2`, `Active`가 `3`으로 밀렸으므로 저장된 `2`가 `Warning`으로 읽혔습니다. 빌드 오류도 실행 오류도 없이 세이브 파일의 뜻만 바뀌었습니다.
- `TrapV3`는 각 멤버의 숫자를 직접 적어 두었습니다. `Ready`를 코드의 어디에 적든 `Active`는 계속 `2`이므로 제대로 `Active`로 읽힙니다.

이미 저장에 쓰고 있는 `enum`에 멤버를 추가할 때는 다음 중 하나를 지킵니다.

| 방법 | 예 | 결과 |
|---|---|---|
| 맨 뒤에 추가 | `Idle, Warning, Active, Ready` | 기존 멤버의 숫자가 그대로입니다 |
| 숫자 고정 | `Idle = 0, Ready = 3, Warning = 1, Active = 2` | 적힌 순서와 상관없이 숫자가 그대로입니다 |
| 이름으로 저장 | `ToString()`으로 저장하고 `Enum.TryParse`로 불러오기 | 숫자가 바뀌어도 이름이 같으면 그대로 읽힙니다 |

이름으로 저장하면 멤버 이름을 바꿨을 때 옛 파일을 읽지 못한다는 반대 문제가 생깁니다. 어떤 방법이든 한번 정해 저장에 쓰기 시작한 숫자나 이름은 바꾸지 않습니다.

### 29-15 숫자, 문자열, `enum` 고르기

`enum`이 언제나 답은 아닙니다. 값이 어떤 성질인지에 따라 타입을 고릅니다.

| 값의 성질 | 맞는 타입 | 예 | 이유 |
|---|---|---|---|
| 크기를 비교하거나 계산한다 | `int`, `double` | Hp, 골드, 공격력 | 더하고 빼야 합니다 |
| 미리 정할 수 없는 자유로운 글 | `string` | 닉네임, 대사 | 목록으로 만들 수 없습니다 |
| 정해진 몇 가지 중 하나 | `enum` | 상태, 방향, 몬스터 종류, 등급 | 오타와 없는 값이 빌드 단계에서 막힙니다 |

한 클래스 안에서도 필드마다 다른 타입을 고릅니다.

```csharp
using System;

enum MonsterType
{
    Slime,
    Goblin,
    Orc
}

class Monster
{
    public string Name { get; }
    public MonsterType Type { get; }
    public int Hp { get; set; }

    public Monster(string name, MonsterType type, int hp)
    {
        Name = name;
        Type = type;
        Hp = hp;
    }
}

class Program
{
    static void Main()
    {
        Monster boss = new Monster("초록 대장", MonsterType.Goblin, 80);
        Console.WriteLine($"{boss.Name} [{boss.Type}] Hp {boss.Hp}");

        boss.Hp -= 25;
        Console.WriteLine($"{boss.Name} [{boss.Type}] Hp {boss.Hp}");
    }
}
```

**실행 결과**

```text
초록 대장 [Goblin] Hp 80
초록 대장 [Goblin] Hp 55
```

- `Name`은 플레이어가 지어 줄 수도 있는 자유로운 이름이므로 `string`입니다.
- `Type`은 슬라임, 고블린, 오크 중 하나이므로 `MonsterType`입니다.
- `Hp`는 피해를 받아 줄어드는 값이므로 `int`입니다. `boss.Hp -= 25;`처럼 계산합니다.

> **Unity에서는** 아래 코드는 읽기만 합니다. 클래스 안에 `enum`을 선언하고 그 타입의 필드에 `[SerializeField]`를 붙이면, Inspector에 멤버 이름이 드롭다운 메뉴로 나옵니다. `[SerializeField]` 같은 대괄호 표시는 어트리뷰트라고 하며 Chapter 31에서 다룹니다. Unity 2D 과정 Chapter 26 「함정과 체크포인트」의 함정도 클래스 안에 이 `Phase`를 선언하고, 지금 상태를 `Phase` 타입 프로퍼티에 담아 `Phase.Active`인지 비교하는 상태 변수로 씁니다.
>
> ```csharp
> using UnityEngine;
>
> public class Trap : MonoBehaviour
> {
>     public enum Phase { Idle, Warning, Active, Recover }
>
>     [SerializeField] Phase phase;
> }
> ```
>
> Unity는 Inspector에서 고른 값을 씬 파일에 **숫자로** 저장합니다. 그래서 29-14의 주의가 Unity에서도 그대로 적용됩니다. 멤버를 중간에 끼워 넣으면 이미 Inspector에서 골라 둔 값이 다른 멤버로 바뀝니다.

## 연습문제

입력은 한 줄에 값 하나씩 받습니다. 정답 코드는 입력 안내 문구 없이 결과만 출력하므로, 출력 예는 프로그램이 출력하는 내용 그대로입니다.

### 쉬움

#### 1. 방향 화살표

`Direction` 열거형(`Up`, `Down`, `Left`, `Right`)을 만들고, 방향을 받아 화살표 문자를 돌려주는 메서드 `Arrow`를 `switch`로 작성하세요. `Up`, `Right`, `Down`, `Left` 순서로 `방향: 화살표`를 출력합니다.

**입력 예**

없음

**출력 예**

```text
Up: ↑
Right: →
Down: ↓
Left: ←
```

<details><summary>정답</summary>

```csharp
using System;

enum Direction
{
    Up,
    Down,
    Left,
    Right
}

class Program
{
    static string Arrow(Direction d)
    {
        switch (d)
        {
            case Direction.Up:
                return "↑";
            case Direction.Down:
                return "↓";
            case Direction.Left:
                return "←";
            case Direction.Right:
                return "→";
            default:
                return "?";
        }
    }

    static void Main()
    {
        Direction[] order = { Direction.Up, Direction.Right, Direction.Down, Direction.Left };

        foreach (Direction d in order)
        {
            Console.WriteLine($"{d}: {Arrow(d)}");
        }
    }
}
```

`case`마다 `return`하므로 `break`가 필요 없습니다. 네 멤버를 모두 적었어도 메서드가 모든 경로에서 값을 돌려줘야 하므로 `default`를 둡니다.

</details>

#### 2. 포션 크기

회복량을 속 정수로 갖는 열거형 `PotionSize { Small = 20, Medium = 50, Large = 100 }`을 만드세요. 용사의 `MaxHp`는 150, 지금 Hp는 30입니다. `Medium`, `Large` 포션을 차례로 마시고 마실 때마다 Hp 변화를 출력하세요. Hp는 `MaxHp`를 넘지 않습니다.

**입력 예**

없음

**출력 예**

```text
Medium 포션: Hp 30 -> 80
Large 포션: Hp 80 -> 150
```

<details><summary>정답</summary>

```csharp
using System;

enum PotionSize
{
    Small = 20,
    Medium = 50,
    Large = 100
}

class Program
{
    static void Main()
    {
        const int MaxHp = 150;
        int hp = 30;
        PotionSize[] drinks = { PotionSize.Medium, PotionSize.Large };

        foreach (PotionSize potion in drinks)
        {
            int before = hp;
            hp = Math.Min(hp + (int)potion, MaxHp);
            Console.WriteLine($"{potion} 포션: Hp {before} -> {hp}");
        }
    }
}
```

`(int)potion`으로 멤버에 정한 회복량을 꺼냅니다. `Large`는 80에 100을 더하면 180이지만 `Math.Min`으로 150에서 멈춥니다.

</details>

#### 3. 저장된 등급 번호

`Rank { Bronze = 1, Silver = 5, Gold = 10 }`을 만들고, 정수 하나를 입력받아 등급으로 바꿔 `등급: Silver`처럼 출력하세요. 목록에 없는 번호이면 `없는 등급 번호: 7`처럼 출력합니다.

**입력 예**

```text
5
```

**출력 예**

```text
등급: Silver
```

<details><summary>정답</summary>

```csharp
using System;

enum Rank
{
    Bronze = 1,
    Silver = 5,
    Gold = 10
}

class Program
{
    static void Main()
    {
        int number = int.Parse(Console.ReadLine() ?? "");

        if (Enum.IsDefined(typeof(Rank), number))
        {
            Rank rank = (Rank)number;
            Console.WriteLine($"등급: {rank}");
        }
        else
        {
            Console.WriteLine($"없는 등급 번호: {number}");
        }
    }
}
```

`(Rank)number`는 목록에 없는 숫자도 그대로 받으므로, 캐스트 전에 `Enum.IsDefined`로 확인합니다. `7`을 넣으면 `없는 등급 번호: 7`이 나옵니다.

</details>

#### 4. 난이도 이름

`Difficulty { Easy, Normal, Hard }`를 만들고, 난이도 이름을 한 줄 입력받아 `Hard = 2`처럼 이름과 속 정수를 출력하세요. 대소문자는 구분하지 않습니다. 목록에 없는 입력이면 `잘못된 난이도`를 출력합니다.

**입력 예**

```text
hard
```

**출력 예**

```text
Hard = 2
```

<details><summary>정답</summary>

```csharp
using System;

enum Difficulty
{
    Easy,
    Normal,
    Hard
}

class Program
{
    static void Main()
    {
        string input = Console.ReadLine() ?? "";

        if (Enum.TryParse(input, true, out Difficulty difficulty) && Enum.IsDefined(typeof(Difficulty), difficulty))
        {
            Console.WriteLine($"{difficulty} = {(int)difficulty}");
        }
        else
        {
            Console.WriteLine("잘못된 난이도");
        }
    }
}
```

둘째 인자 `true`로 대소문자를 무시하므로 `hard`가 `Hard`로 바뀝니다. `7` 같은 숫자 입력도 `TryParse`는 성공시키므로 `IsDefined`로 한 번 더 확인합니다.

</details>

#### 5. 키로 메뉴 고르기

`ConsoleKey` 값을 `switch`로 나눠 `D1` 키는 `새 게임`, `D2` 키는 `이어하기`, `Escape` 키는 `종료`, 그 밖의 키는 `없는 메뉴`를 출력하세요. 키 입력 대신 `D1`, `D2`, `A`, `Escape`를 넣은 배열을 차례로 씁니다. `D1`, `D2`는 키보드 윗줄의 숫자 1, 2 키입니다.

**입력 예**

없음

**출력 예**

```text
D1: 새 게임
D2: 이어하기
A: 없는 메뉴
Escape: 종료
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        ConsoleKey[] keys = { ConsoleKey.D1, ConsoleKey.D2, ConsoleKey.A, ConsoleKey.Escape };

        foreach (ConsoleKey key in keys)
        {
            switch (key)
            {
                case ConsoleKey.D1:
                    Console.WriteLine($"{key}: 새 게임");
                    break;
                case ConsoleKey.D2:
                    Console.WriteLine($"{key}: 이어하기");
                    break;
                case ConsoleKey.Escape:
                    Console.WriteLine($"{key}: 종료");
                    break;
                default:
                    Console.WriteLine($"{key}: 없는 메뉴");
                    break;
            }
        }
    }
}
```

`ConsoleKey`는 .NET이 선언해 둔 `enum`이므로 직접 만든 `enum`과 같은 방법으로 `case`에 멤버를 적습니다.

</details>

### 보통

#### 6. 평일과 주말

`Day { Mon, Tue, Wed, Thu, Fri, Sat, Sun }`을 만드세요. `Enum.GetValues`로 모든 요일을 돌면서, `switch`로 평일과 주말을 나눠 상점 할인율과 함께 출력합니다. 평일은 할인 0%, 주말은 20%입니다. 주말 두 요일은 `case`를 겹쳐 써서 한 번에 처리합니다.

**입력 예**

없음

**출력 예**

```text
Mon: 평일, 할인 0%
Tue: 평일, 할인 0%
Wed: 평일, 할인 0%
Thu: 평일, 할인 0%
Fri: 평일, 할인 0%
Sat: 주말, 할인 20%
Sun: 주말, 할인 20%
```

<details><summary>정답</summary>

```csharp
using System;

enum Day
{
    Mon,
    Tue,
    Wed,
    Thu,
    Fri,
    Sat,
    Sun
}

class Program
{
    static int Discount(Day day)
    {
        switch (day)
        {
            case Day.Sat:
            case Day.Sun:
                return 20;
            default:
                return 0;
        }
    }

    static void Main()
    {
        foreach (Day day in Enum.GetValues(typeof(Day)))
        {
            int discount = Discount(day);
            string kind = discount > 0 ? "주말" : "평일";
            Console.WriteLine($"{day}: {kind}, 할인 {discount}%");
        }
    }
}
```

`case Day.Sat:`과 `case Day.Sun:`을 겹쳐 써서 두 요일이 같은 `return 20;`을 실행합니다. 나머지 다섯 요일은 `default`로 갑니다. 요일 목록을 직접 적지 않고 `Enum.GetValues`로 돌았으므로 `enum` 순서대로 출력됩니다.

</details>

#### 7. 아이템 줍기 기록

`ItemType { Potion, Sword, Shield, Key }`를 만드세요. 한 줄에 주운 아이템 이름이 공백으로 나뉘어 들어옵니다. 대소문자를 무시하고 `Dictionary<ItemType, int>`로 개수를 세세요. 목록에 없는 이름은 `모르는 아이템: gem`처럼 바로 출력하고 세지 않습니다. 마지막에 모든 아이템을 `enum` 순서대로 개수와 함께 출력하며, 줍지 않은 아이템은 `x0`으로 출력합니다.

**입력 예**

```text
potion key Potion sword gem POTION
```

**출력 예**

```text
모르는 아이템: gem
Potion x3
Sword x1
Shield x0
Key x1
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

enum ItemType
{
    Potion,
    Sword,
    Shield,
    Key
}

class Program
{
    static void Main()
    {
        string line = Console.ReadLine() ?? "";
        string[] names = line.Split(' ');
        Dictionary<ItemType, int> bag = new Dictionary<ItemType, int>();

        foreach (string name in names)
        {
            if (Enum.TryParse(name, true, out ItemType item) && Enum.IsDefined(typeof(ItemType), item))
            {
                if (bag.TryGetValue(item, out int count))
                {
                    bag[item] = count + 1;
                }
                else
                {
                    bag[item] = 1;
                }
            }
            else
            {
                Console.WriteLine($"모르는 아이템: {name}");
            }
        }

        foreach (ItemType item in Enum.GetValues(typeof(ItemType)))
        {
            int count;
            if (!bag.TryGetValue(item, out count))
            {
                count = 0;
            }
            Console.WriteLine($"{item} x{count}");
        }
    }
}
```

`Dictionary`를 그대로 `foreach`로 돌면 순서가 약속되지 않고 `Shield`처럼 없는 키는 빠집니다. 그래서 출력은 `Enum.GetValues`로 `enum` 순서대로 돌면서 `TryGetValue`로 개수를 찾고, 없으면 0으로 둡니다.

</details>

#### 8. 문 상태 머신

`DoorState { Closed, Opening, Open, Closing }`를 만드세요. 첫 줄에 명령 수 `n`, 다음 `n`줄에 명령 `open`, `close`, `wait` 중 하나가 들어옵니다. 문은 `Closed`에서 시작하고 다음 규칙으로 바뀝니다. 명령마다 `명령: 바뀐 상태`를 출력하세요.

| 지금 상태 | 명령 | 다음 상태 |
|---|---|---|
| `Closed` | `open` | `Opening` |
| `Opening` | 아무 명령 | `Open` |
| `Open` | `close` | `Closing` |
| `Closing` | 아무 명령 | `Closed` |
| 그 밖의 경우 | | 그대로 |

**입력 예**

```text
6
wait
open
close
wait
close
open
```

**출력 예**

```text
wait: Closed
open: Opening
close: Open
wait: Open
close: Closing
open: Closed
```

<details><summary>정답</summary>

```csharp
using System;

enum DoorState
{
    Closed,
    Opening,
    Open,
    Closing
}

class Program
{
    static DoorState Next(DoorState state, string command)
    {
        switch (state)
        {
            case DoorState.Closed:
                if (command == "open")
                {
                    return DoorState.Opening;
                }
                return DoorState.Closed;
            case DoorState.Opening:
                return DoorState.Open;
            case DoorState.Open:
                if (command == "close")
                {
                    return DoorState.Closing;
                }
                return DoorState.Open;
            case DoorState.Closing:
                return DoorState.Closed;
            default:
                return state;
        }
    }

    static void Main()
    {
        int n = int.Parse(Console.ReadLine() ?? "");
        DoorState state = DoorState.Closed;

        for (int i = 0; i < n; i++)
        {
            string command = Console.ReadLine() ?? "";
            state = Next(state, command);
            Console.WriteLine($"{command}: {state}");
        }
    }
}
```

같은 `close` 명령이 셋째 줄에서는 `Open`, 다섯째 줄에서는 `Closing`을 만들었습니다. 셋째 줄에서는 문이 `Opening` 상태라 명령과 상관없이 `Open`이 되기 때문입니다. 결과를 정하는 것은 명령만이 아니라 지금 상태입니다.

</details>

### 어려움

#### 9. 턴제 전투 상태 머신

`BattleState { PlayerTurn, EnemyTurn, Win, Lose }`로 용사와 오크의 전투를 진행하세요.

- 용사: Hp 40, 최대 Hp 40, 공격력 15. 오크: Hp 50, 공격력 13. 전투는 `PlayerTurn`에서 시작합니다.
- `PlayerTurn`: 명령을 한 줄 읽습니다. `attack`이면 오크의 Hp를 공격력만큼 줄이고 `용사 공격: 오크 Hp 35`를 출력합니다. `heal`이면 Hp를 15 회복하되 최대 Hp를 넘지 않게 하고 `용사 회복: 용사 Hp 29`를 출력합니다. 그 밖의 명령이면 `잘못된 명령: run`을 출력하고 다시 `PlayerTurn`입니다. 오크의 Hp가 0 이하가 되면 0으로 맞추고 `Win`, 아니면 `EnemyTurn`이 됩니다.
- `EnemyTurn`: 오크가 공격해 `오크 공격: 용사 Hp 27`을 출력합니다. 용사의 Hp가 0 이하가 되면 0으로 맞추고 `Lose`, 아니면 `PlayerTurn`이 됩니다.
- 상태가 `Win`이나 `Lose`가 되면 반복을 끝내고 `승리!` 또는 `패배...`를 출력합니다.

**입력 예**

```text
attack
attack
run
heal
attack
attack
```

**출력 예**

```text
용사 공격: 오크 Hp 35
오크 공격: 용사 Hp 27
용사 공격: 오크 Hp 20
오크 공격: 용사 Hp 14
잘못된 명령: run
용사 회복: 용사 Hp 29
오크 공격: 용사 Hp 16
용사 공격: 오크 Hp 5
오크 공격: 용사 Hp 3
용사 공격: 오크 Hp 0
승리!
```

<details><summary>정답</summary>

```csharp
using System;

enum BattleState
{
    PlayerTurn,
    EnemyTurn,
    Win,
    Lose
}

class Program
{
    static void Main()
    {
        const int PlayerMaxHp = 40;
        int playerHp = 40;
        int playerAtk = 15;
        int orcHp = 50;
        int orcAtk = 13;
        BattleState state = BattleState.PlayerTurn;

        while (state == BattleState.PlayerTurn || state == BattleState.EnemyTurn)
        {
            switch (state)
            {
                case BattleState.PlayerTurn:
                    string command = Console.ReadLine() ?? "";
                    if (command == "attack")
                    {
                        orcHp = Math.Max(orcHp - playerAtk, 0);
                        Console.WriteLine($"용사 공격: 오크 Hp {orcHp}");
                        state = orcHp == 0 ? BattleState.Win : BattleState.EnemyTurn;
                    }
                    else if (command == "heal")
                    {
                        playerHp = Math.Min(playerHp + 15, PlayerMaxHp);
                        Console.WriteLine($"용사 회복: 용사 Hp {playerHp}");
                        state = BattleState.EnemyTurn;
                    }
                    else
                    {
                        Console.WriteLine($"잘못된 명령: {command}");
                    }
                    break;
                case BattleState.EnemyTurn:
                    playerHp = Math.Max(playerHp - orcAtk, 0);
                    Console.WriteLine($"오크 공격: 용사 Hp {playerHp}");
                    state = playerHp == 0 ? BattleState.Lose : BattleState.PlayerTurn;
                    break;
            }
        }

        if (state == BattleState.Win)
        {
            Console.WriteLine("승리!");
        }
        else
        {
            Console.WriteLine("패배...");
        }
    }
}
```

반복문은 "누구의 차례인가"만 보고 `switch`로 할 일을 고릅니다. 차례를 넘기는 일은 각 `case`가 `state`에 다음 상태를 대입해서 합니다. 잘못된 명령에서는 `state`를 바꾸지 않으므로 다음 반복도 `PlayerTurn`입니다. `Win`이나 `Lose`가 되면 `while`의 조건이 거짓이 되어 전투가 끝납니다.

</details>

#### 10. 자동 메뉴

`MenuItem { Start = 1, Load, Option, Quit }`을 만드세요. 프로그램은 먼저 `Enum.GetValues`로 `번호: 이름` 메뉴를 출력하고, 한 줄씩 선택을 입력받습니다. 선택은 번호나 이름으로 할 수 있고 이름은 대소문자를 무시합니다. 선택한 항목에 따라 `Start`는 `새 게임을 시작합니다`, `Load`는 `저장 파일을 불러옵니다`, `Option`은 `설정 화면을 엽니다`를 출력합니다. `Quit`을 고르면 `게임을 종료합니다`를 출력하고 끝냅니다. 목록에 없는 번호나 이름이면 `잘못된 선택: 0`처럼 출력합니다. `enum`에 멤버를 추가하면 메뉴 출력 코드는 고치지 않아도 메뉴에 나타나야 합니다.

**입력 예**

```text
2
option
0
Shop
quit
```

**출력 예**

```text
1: Start
2: Load
3: Option
4: Quit
저장 파일을 불러옵니다
설정 화면을 엽니다
잘못된 선택: 0
잘못된 선택: Shop
게임을 종료합니다
```

<details><summary>정답</summary>

```csharp
using System;

enum MenuItem
{
    Start = 1,
    Load,
    Option,
    Quit
}

class Program
{
    static void PrintMenu()
    {
        foreach (MenuItem item in Enum.GetValues(typeof(MenuItem)))
        {
            Console.WriteLine($"{(int)item}: {item}");
        }
    }

    static void Main()
    {
        PrintMenu();
        bool running = true;

        while (running)
        {
            string input = Console.ReadLine() ?? "";

            if (!Enum.TryParse(input, true, out MenuItem choice) || !Enum.IsDefined(typeof(MenuItem), choice))
            {
                Console.WriteLine($"잘못된 선택: {input}");
                continue;
            }

            switch (choice)
            {
                case MenuItem.Start:
                    Console.WriteLine("새 게임을 시작합니다");
                    break;
                case MenuItem.Load:
                    Console.WriteLine("저장 파일을 불러옵니다");
                    break;
                case MenuItem.Option:
                    Console.WriteLine("설정 화면을 엽니다");
                    break;
                case MenuItem.Quit:
                    Console.WriteLine("게임을 종료합니다");
                    running = false;
                    break;
            }
        }
    }
}
```

`Enum.TryParse`는 이름과 숫자 문자열을 모두 받으므로 `2`와 `option`이 한 줄로 처리됩니다. `0`은 숫자라서 `TryParse`는 성공하지만 목록에 없으므로 `IsDefined`에서 걸러집니다. `Shop`은 이름이 없어 `TryParse`에서 실패합니다. 메뉴는 `Enum.GetValues`로 출력하므로 `enum` 맨 뒤에 멤버를 추가하면 `5: 새멤버`가 저절로 나타나고, `switch`에 `case`만 더하면 됩니다.

</details>

---

[<< 이전 문서](./28-advanced-async.md) / [다음 문서 >>](./30-struct-value-type.md)

[상위 문서로 돌아가기](./README.md)
