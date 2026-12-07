# Chapter 10 프로퍼티

## 학습 목표

- 프로퍼티가 필드와 메서드 사이에서 하는 일을 설명할 수 있다.
- `get`과 `set`, `value`로 값을 검사하는 프로퍼티를 만들 수 있다.
- 자동 구현 프로퍼티를 쓰고 처음 값을 줄 수 있다.
- `private set`과 읽기 전용 프로퍼티로 쓰기를 막을 수 있다.
- 다른 값에서 계산되는 프로퍼티를 만들 수 있다.
- 객체 이니셜라이저로 객체를 만들 수 있다.

## 본문

### 10-1 Get/Set 메서드의 불편함

Chapter 09에서는 체력 같은 상태를 `private` 필드에 숨기고, 밖에서는 메서드로만 읽고 쓰게 했습니다. 읽는 메서드를 `GetHp`, 쓰는 메서드를 `SetHp`라고 이름 붙이면 `SetHp` 안에서 잘못된 값을 걸러 낼 수 있습니다. 상태를 숨기고 정해진 길로만 바꾸게 하는 것이 **캡슐화**입니다.

아래 프로그램은 체력이 0 아래로 내려가지 않게 `SetHp`에서 검사합니다.

```csharp
using System;

class Player
{
    private int hp = 100;

    public int GetHp()
    {
        return hp;
    }

    public void SetHp(int newHp)
    {
        if (newHp < 0)
        {
            newHp = 0;
        }
        hp = newHp;
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player();

        player.SetHp(player.GetHp() - 10);
        Console.WriteLine($"10 피해 뒤 체력: {player.GetHp()}");

        player.SetHp(player.GetHp() - 200);
        Console.WriteLine($"200 피해 뒤 체력: {player.GetHp()}");
    }
}
```

**실행 결과**

```text
10 피해 뒤 체력: 90
200 피해 뒤 체력: 0
```

- 첫 줄은 100에서 10을 뺀 90입니다. `SetHp`가 90을 그대로 받아 넣었습니다.
- 둘째 줄은 90에서 200을 뺀 -110이 `SetHp`로 들어갔지만, 검사에 걸려 0이 저장되었습니다. 밖에서 어떤 값을 넣어도 체력은 음수가 되지 않습니다.

규칙은 잘 지켜지지만, 체력을 10 줄이는 한 줄이 이렇게 깁니다.

```text
player.SetHp(player.GetHp() - 10);   ← 메서드 방식: 읽기 호출 + 쓰기 호출
player.hp -= 10;                     ← 필드를 공개했다면: 짧지만 검사가 없음
player.Hp -= 10;                     ← 바라는 모양: 짧고, 검사도 됨
```

| 방식 | 코드 모양 | 값 검사 |
|---|---|---|
| 공개 필드 | `player.hp -= 10;` | 할 수 없음 |
| Get/Set 메서드 | `player.SetHp(player.GetHp() - 10);` | 할 수 있음 |
| 바라는 것 | `player.Hp -= 10;` | 할 수 있음 |

필드처럼 짧게 쓰면서 메서드처럼 검사도 하는 세 번째 줄을 가능하게 하는 문법이 프로퍼티입니다.

### 10-2 프로퍼티의 모양

**프로퍼티**는 밖에서 보면 필드처럼 `p.Level`로 읽고 쓰지만, 안에서는 메서드처럼 코드가 실행되는 멤버입니다. 모양은 다음과 같습니다.

```text
private int level;              ← 값을 실제로 담는 필드: 백킹 필드

public int Level                ← 프로퍼티: 접근 제한자, 타입, 이름
{
    get { return level; }       ← 읽을 때 실행되는 get 접근자
    set { level = value; }      ← 쓸 때 실행되는 set 접근자
}
```

- **접근자**는 프로퍼티 안에서 읽기와 쓰기를 맡는 두 블록입니다. 읽을 때 실행되는 쪽이 **`get` 접근자**, 쓸 때 실행되는 쪽이 **`set` 접근자**입니다.
- `get`은 반환형이 프로퍼티 타입인 메서드처럼 동작합니다. 반드시 `return`으로 값을 돌려줍니다.
- `set` 안에서는 **`value`**라는 이름을 씁니다. `value`는 대입 연산자 오른쪽에 있던 값이고, 타입은 프로퍼티 타입과 같습니다. `p.Level = 5;`라면 `value`는 5입니다.
- **백킹 필드**는 프로퍼티가 값을 실제로 담아 두는 `private` 필드입니다. 프로퍼티 자신은 값을 담는 칸이 없고, 백킹 필드를 읽고 쓰는 코드만 있습니다.
- 이름은 백킹 필드를 `camelCase`(`level`), 프로퍼티를 `PascalCase`(`Level`)로 짓습니다. 둘은 첫 글자의 대소문자만 다릅니다.

```csharp
using System;

class Player
{
    private int level = 1;

    public int Level
    {
        get { return level; }
        set { level = value; }
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        Console.WriteLine($"처음 레벨: {p.Level}");

        p.Level = 5;
        Console.WriteLine($"5를 넣은 뒤 레벨: {p.Level}");
    }
}
```

**실행 결과**

```text
처음 레벨: 1
5를 넣은 뒤 레벨: 5
```

- `Main`에는 `p.Level`만 있고 `level`은 한 번도 나오지 않습니다. 밖에서 보면 `Level`은 공개 필드와 똑같이 쓰입니다.
- 처음 줄의 1은 `get`이 백킹 필드 `level`의 처음 값을 돌려준 것입니다.
- `p.Level = 5;`는 `set`을 실행하고, `value`에 5가 들어가 `level = 5`가 됩니다.

프로퍼티는 속으로는 메서드입니다. `get` 안에서 백킹 필드 `level` 대신 실수로 프로퍼티 `Level`을 돌려주면 그 사실이 드러납니다.

```text
get { return Level; }   ← level이 아니라 Level: get이 자기 자신을 다시 부름
```

이 코드는 빌드되지만, 실행하면 `get`이 `get`을 끝없이 부르다가 프로그램이 멈춥니다.

```text
Stack overflow.
Repeated 24118 times:
--------------------------------
   at Player.get_Level()
--------------------------------
   at Program.Main()
```

`Repeated` 뒤의 숫자는 실행마다 다를 수 있습니다. `get_Level`은 컴파일러가 `get` 접근자로 만든 메서드의 이름입니다. 프로퍼티 안에서 값을 담고 꺼낼 때는 소문자로 시작하는 백킹 필드를 씁니다.

### 10-3 `get`과 `set`이 실행되는 때

프로퍼티를 쓰는 코드는 필드를 쓰는 코드처럼 보이지만, 실제로는 접근자 호출입니다. 어느 코드에서 어느 접근자가 실행되는지 두 접근자 안에 출력을 넣어 확인합니다.

```csharp
using System;

class Player
{
    private int level = 1;

    public int Level
    {
        get
        {
            Console.WriteLine($"   [get] {level} 반환");
            return level;
        }
        set
        {
            Console.WriteLine($"   [set] value = {value}");
            level = value;
        }
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();

        Console.WriteLine("1) p.Level = 3;");
        p.Level = 3;

        Console.WriteLine("2) int x = p.Level;");
        int x = p.Level;
        Console.WriteLine($"   x = {x}");

        Console.WriteLine("3) p.Level += 1;");
        p.Level += 1;

        Console.WriteLine("4) 문자열 보간");
        Console.WriteLine($"   지금 레벨: {p.Level}");
    }
}
```

**실행 결과**

```text
1) p.Level = 3;
   [set] value = 3
2) int x = p.Level;
   [get] 3 반환
   x = 3
3) p.Level += 1;
   [get] 3 반환
   [set] value = 4
4) 문자열 보간
   [get] 4 반환
   지금 레벨: 4
```

- 1)은 `=` 왼쪽에 프로퍼티가 있으므로 `set`만 실행됩니다.
- 2)는 값을 꺼내 `x`에 담으므로 `get`만 실행됩니다.
- 3)의 `p.Level += 1;`은 `p.Level = p.Level + 1;`과 같습니다. 오른쪽을 계산하려고 `get`이 먼저 3을 돌려주고, 그 결과 4를 `set`이 받습니다. 접근자가 두 번 실행됩니다.
- 4)는 `get`의 출력이 `지금 레벨` 줄보다 먼저 나옵니다. 문자열 보간이 완성된 문자열을 만들려면 먼저 `p.Level`의 값을 읽어야 하기 때문입니다.

| 코드 | 실행되는 접근자 |
|---|---|
| `p.Level = 3;` | `set` |
| `int x = p.Level;` | `get` |
| `Console.WriteLine(p.Level);`, `$"{p.Level}"` | `get` |
| `p.Level += 1;`, `p.Level -= 2;` | `get` 다음 `set` |
| `p.Level++;`, `p.Level--;` | `get` 다음 `set` |

### 10-4 `set`에서 값 검사하기

`set` 안에는 어떤 문이든 쓸 수 있습니다. 그래서 백킹 필드에 넣기 전에 `value`를 검사할 수 있습니다. 잘못된 값을 다루는 방법은 두 가지입니다.

| 방법 | 하는 일 | 어울리는 값 |
|---|---|---|
| 거부 | 대입을 무시하고 원래 값을 그대로 둠 | 레벨처럼 틀린 값이 들어오면 안 되는 값 |
| 범위에 맞춤 | 범위를 넘으면 가장 가까운 끝 값으로 바꿔 넣음 | 체력처럼 0과 최대치 사이에 머무르는 값 |

아래 `Level`은 1보다 작은 값을 거부하고, `Hp`는 0 이상 최대 체력 이하로 맞춥니다. 최대 체력은 `maxHp` 필드에 둡니다.

```csharp
using System;

class Player
{
    private int level = 1;
    private int hp = 100;
    private int maxHp = 100;

    public int Level
    {
        get { return level; }
        set
        {
            if (value < 1)
            {
                Console.WriteLine($"   레벨 {value}은(는) 넣을 수 없습니다.");
                return;
            }
            level = value;
        }
    }

    public int Hp
    {
        get { return hp; }
        set
        {
            if (value < 0)
            {
                hp = 0;
            }
            else if (value > maxHp)
            {
                hp = maxHp;
            }
            else
            {
                hp = value;
            }
        }
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();

        p.Hp = -5;
        Console.WriteLine($"Hp에 -5 대입: {p.Hp}");
        p.Hp = 50;
        Console.WriteLine($"Hp에 50 대입: {p.Hp}");
        p.Hp = 999;
        Console.WriteLine($"Hp에 999 대입: {p.Hp}");

        p.Level = 0;
        Console.WriteLine($"Level에 0 대입: {p.Level}");
        p.Level = 7;
        Console.WriteLine($"Level에 7 대입: {p.Level}");
    }
}
```

**실행 결과**

```text
Hp에 -5 대입: 0
Hp에 50 대입: 50
Hp에 999 대입: 100
   레벨 0은(는) 넣을 수 없습니다.
Level에 0 대입: 1
Level에 7 대입: 7
```

- -5는 0보다 작아서 0이, 999는 최대 체력보다 커서 100이 들어갔습니다. 범위 안의 50만 그대로 들어갔습니다.
- `Level`에 0을 넣으면 `set`이 메시지를 출력하고 `return`으로 끝납니다. `level = value;`까지 가지 않았으므로 레벨은 처음 값 1 그대로입니다.
- `set`의 `return`은 `void` 메서드의 `return;`처럼 값 없이 씁니다. `set`은 값을 돌려주지 않습니다.
- `Main`의 코드는 공개 필드에 대입하는 코드와 모양이 같습니다. 검사는 전부 `Player` 안에 있으므로, `Hp`를 바꾸는 코드가 어디에 몇 줄 있든 같은 규칙이 적용됩니다.

### 10-5 자동 구현 프로퍼티

이름이나 골드처럼 검사 없이 담아 두기만 하는 값도 많습니다. 이런 값마다 백킹 필드와 `get { return ...; }`, `set { ... = value; }`를 적으면 같은 모양이 반복됩니다. 이때는 접근자의 본문을 비우고 `{ get; set; }`만 적습니다. 이것이 **자동 구현 프로퍼티**입니다.

```text
public string Name { get; set; } = "";

컴파일러가 대신 만드는 모양
private string 이름없는필드 = "";
public string Name
{
    get { return 이름없는필드; }
    set { 이름없는필드 = value; }
}
```

- 백킹 필드는 컴파일러가 만들고, 이름은 코드에서 부를 수 없습니다. 값은 언제나 `Name`으로 읽고 씁니다.
- `= ""`처럼 끝에 `=`와 값을 붙이면 처음 값이 됩니다. 붙이지 않으면 타입의 기본값으로 시작합니다. `int`는 0, `bool`은 `false`입니다.
- `string` 프로퍼티는 처음 값을 주지 않으면 아무 문자열도 가리키지 않는 `null`로 시작합니다. 아래 예제에서 `Name`의 `= ""`를 지우면 다음 경고가 나옵니다. 그래서 이 과정은 `string` 프로퍼티에 `= ""`를 붙이거나 생성자에서 값을 넣습니다. 경고의 뜻은 Chapter 26에서 다룹니다.

```text
Program.cs(5,19): warning CS8618: null을 허용하지 않는 속성 'Name'은(는) 생성자를 종료할 때 null이 아닌 값을 포함해야 합니다. 'required' 한정자를 추가하거나 속성을(를) nullable로 선언하는 것이 좋습니다.
```

```csharp
using System;

class Player
{
    public string Name { get; set; } = "";
    public int Level { get; set; } = 1;
    public int Gold { get; set; }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        Console.WriteLine($"이름: [{p.Name}] 레벨: {p.Level} 골드: {p.Gold}");

        p.Name = "Kim";
        p.Level++;
        p.Gold += 300;
        Console.WriteLine($"이름: [{p.Name}] 레벨: {p.Level} 골드: {p.Gold}");
    }
}
```

**실행 결과**

```text
이름: [] 레벨: 1 골드: 0
이름: [Kim] 레벨: 2 골드: 300
```

- 처음 줄의 `[]`는 빈 문자열 `""`입니다. 대괄호를 붙여 출력했기 때문에 비어 있다는 것이 보입니다.
- `Level`은 처음 값 1로, `Gold`는 처음 값이 없어 `int`의 기본값 0으로 시작했습니다.
- `++`와 `+=`도 직접 만든 프로퍼티와 똑같이 `get` 다음 `set`으로 동작합니다.

자동 구현 프로퍼티로 시작한 값에 나중에 검사가 필요해지면, 그 프로퍼티만 백킹 필드와 접근자 본문이 있는 모양으로 바꿉니다. `p.Gold += 300;`처럼 프로퍼티를 쓰는 코드는 한 글자도 바꿀 필요가 없습니다.

### 10-6 처음 값과 생성자

프로퍼티에 처음 값을 주는 길은 두 가지입니다. 프로퍼티 선언 끝에 `= 100`을 붙이는 방법과, 생성자에서 대입하는 방법입니다. 두 가지를 함께 쓰면 어느 쪽이 먼저 실행되는지 출력으로 확인합니다.

```csharp
using System;

class Player
{
    public string Name { get; set; } = "이름 없음";
    public int Hp { get; set; } = 100;

    public Player(string name)
    {
        Console.WriteLine($"생성자 시작: Name={Name}, Hp={Hp}");
        Name = name;
        Console.WriteLine($"생성자 끝: Name={Name}, Hp={Hp}");
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player("Kim");
        Console.WriteLine($"Main: Name={p.Name}, Hp={p.Hp}");
    }
}
```

**실행 결과**

```text
생성자 시작: Name=이름 없음, Hp=100
생성자 끝: Name=Kim, Hp=100
Main: Name=Kim, Hp=100
```

- 생성자의 첫 줄에서 이미 `Name`이 `"이름 없음"`, `Hp`가 100입니다. 처음 값은 생성자 본문보다 먼저 들어갑니다.
- 생성자가 `Name`에 `"Kim"`을 대입하자 처음 값이 덮어써졌습니다. 둘 다 있으면 나중에 실행되는 생성자의 값이 남습니다.
- 생성자가 손대지 않은 `Hp`는 처음 값 100이 그대로 남았습니다.

`new Player("Kim")`이 실행되는 순서는 다음과 같습니다.

```text
new Player("Kim")
 ① 프로퍼티의 처음 값 대입      Name = "이름 없음", Hp = 100
 ② 생성자 본문 실행             Name = "Kim"
 ③ 완성된 객체의 참조를 p에 대입
```

| 상황 | 쓰는 곳 | 예 |
|---|---|---|
| 모든 객체가 같은 값으로 시작 | 선언 끝의 처음 값 | `public int Hp { get; set; } = 100;` |
| 객체마다 다른 값으로 시작 | 생성자 매개변수 | `public Player(string name) { Name = name; }` |

### 10-7 `private set`

체력은 밖에서 읽을 수는 있어야 하지만, 밖에서 마음대로 바꾸면 안 됩니다. 이럴 때는 `set` 앞에만 접근 제한자를 붙입니다.

```text
public int Hp { get; private set; }
       │         │    └─ set은 private: 클래스 안에서만 쓰기
       │         └─ get은 프로퍼티와 같은 public: 어디서나 읽기
       └─ 프로퍼티 전체의 접근 제한자
```

접근자 앞에 붙이는 제한자는 프로퍼티 전체보다 좁아야 합니다. `public` 프로퍼티의 `set`을 `private`으로 좁히는 모양을 주로 씁니다.

`Main`에서 `Hp`에 대입하면 빌드 오류가 납니다.

```csharp
using System;

class Player
{
    public int Hp { get; private set; } = 100;
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        p.Hp = 50;
        Console.WriteLine(p.Hp);
    }
}
```

**빌드 오류**

```text
Program.cs(13,9): error CS0272: set 접근자에 액세스할 수 없으므로 'Player.Hp' 속성 또는 인덱서는 이 컨텍스트에서 사용할 수 없습니다.
```

- 13번째 줄 `p.Hp = 50;`에서 오류가 났습니다. 메시지의 **속성**은 프로퍼티를 가리키는 다른 번역어입니다.
- 같은 파일 14번째 줄의 `p.Hp` 읽기는 오류가 아닙니다. `get`은 `public`이기 때문입니다.
- `p.Hp -= 10;`이나 `p.Hp++;`도 `set`을 실행하므로 같은 CS0272 오류가 납니다.

체력을 바꾸는 일은 클래스 안의 메서드가 맡습니다. 메서드는 클래스 안의 코드이므로 `private set`을 쓸 수 있습니다.

```csharp
using System;

class Player
{
    public int Hp { get; private set; } = 100;
    public int MaxHp { get; private set; } = 100;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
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

class Program
{
    static void Main()
    {
        Player p = new Player();

        p.TakeDamage(30);
        Console.WriteLine($"30 피해: {p.Hp}/{p.MaxHp}");

        p.Heal(50);
        Console.WriteLine($"50 회복: {p.Hp}/{p.MaxHp}");

        p.TakeDamage(150);
        Console.WriteLine($"150 피해: {p.Hp}/{p.MaxHp}");
    }
}
```

**실행 결과**

```text
30 피해: 70/100
50 회복: 100/100
150 피해: 0/100
```

- 70에 50을 더하면 120이지만 `Heal`이 최대 체력 100으로 맞췄습니다.
- 150 피해는 -80이 되지만 `TakeDamage`가 0으로 맞췄습니다.
- `Main`은 `Hp`를 읽기만 하고, 바꾸는 일은 `TakeDamage`와 `Heal`에 맡깁니다. 체력이 바뀌는 길이 두 메서드뿐이므로, 체력에 문제가 생기면 이 두 메서드만 살펴보면 됩니다.

`private set`은 자동 구현 프로퍼티에만 쓰는 것이 아닙니다. 백킹 필드가 있는 프로퍼티에서도 `private set { ... }`처럼 `set` 앞에 붙입니다.

### 10-8 읽기 전용 프로퍼티 `{ get; }`

플레이어의 이름처럼 한 번 정하면 끝까지 바뀌지 않는 값도 있습니다. 이런 값은 `set`을 아예 적지 않고 `{ get; }`만 적습니다. 이것이 **읽기 전용 프로퍼티**입니다. 값을 넣을 수 있는 곳은 선언 끝의 처음 값과 생성자뿐입니다.

생성자가 끝난 뒤에 대입하면 빌드 오류가 납니다.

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

class Program
{
    static void Main()
    {
        Player p = new Player("Kim");
        p.Name = "Lee";
        Console.WriteLine(p.Name);
    }
}
```

**빌드 오류**

```text
Program.cs(18,9): error CS0200: 'Player.Name' 속성 또는 인덱서는 읽기 전용이므로 할당할 수 없습니다.
```

- 18번째 줄 `p.Name = "Lee";`가 오류입니다. 9번째 줄의 생성자 안 `Name = name;`은 허용됩니다.
- 같은 클래스 안이라도 생성자가 아닌 메서드에서 `Name = newName;`처럼 대입하면 같은 CS0200 오류가 납니다. `private set`은 클래스 안의 메서드에서 바꿀 수 있다는 점이 다릅니다.

```csharp
using System;

class Player
{
    public string Name { get; }
    public int MaxHp { get; }

    public Player(string name, int maxHp)
    {
        Name = name;
        MaxHp = maxHp;
    }
}

class Program
{
    static void Main()
    {
        Player a = new Player("Kim", 120);
        Player b = new Player("Lee", 80);

        Console.WriteLine($"{a.Name} 최대 체력 {a.MaxHp}");
        Console.WriteLine($"{b.Name} 최대 체력 {b.MaxHp}");
    }
}
```

**실행 결과**

```text
Kim 최대 체력 120
Lee 최대 체력 80
```

- 두 객체는 생성자에 넘긴 값으로 서로 다른 이름과 최대 체력을 가졌습니다.
- 생성자가 끝나면 두 값을 바꾸는 길이 없습니다. 프로그램의 다른 곳에서 이름을 실수로 바꾸는 일이 빌드 단계에서 막힙니다.

| 선언 | 밖에서 읽기 | 밖에서 쓰기 | 클래스 안 메서드에서 쓰기 | 생성자에서 쓰기 |
|---|---|---|---|---|
| `{ get; set; }` | 됨 | 됨 | 됨 | 됨 |
| `{ get; private set; }` | 됨 | CS0272 | 됨 | 됨 |
| `{ get; }` | 됨 | CS0200 | CS0200 | 됨 |

### 10-9 계산되는 프로퍼티

`get`은 백킹 필드를 돌려주지 않아도 됩니다. 다른 프로퍼티로 값을 계산해 돌려줄 수 있습니다. 이런 프로퍼티를 **계산되는 프로퍼티**라고 합니다. 값을 담는 필드가 없고, 읽을 때마다 `get`이 새로 계산합니다.

```csharp
using System;

class Player
{
    public int Hp { get; private set; }
    public int MaxHp { get; }

    public bool IsAlive
    {
        get { return Hp > 0; }
    }

    public double HpRatio
    {
        get { return (double)Hp / MaxHp; }
    }

    public Player(int maxHp)
    {
        MaxHp = maxHp;
        Hp = maxHp;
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

class Program
{
    static void Main()
    {
        Player p = new Player(100);

        for (int i = 0; i < 3; i++)
        {
            p.TakeDamage(40);
            Console.WriteLine($"체력 {p.Hp}/{p.MaxHp} 비율 {p.HpRatio:F2} 생존 {p.IsAlive}");
        }
    }
}
```

**실행 결과**

```text
체력 60/100 비율 0.60 생존 True
체력 20/100 비율 0.20 생존 True
체력 0/100 비율 0.00 생존 False
```

- `IsAlive`와 `HpRatio`에는 대입하는 코드가 하나도 없는데, `Hp`가 바뀔 때마다 결과가 따라 바뀌었습니다. 읽는 순간 `get`이 지금의 `Hp`로 계산하기 때문입니다.
- `HpRatio`는 `Hp`를 `(double)`로 바꾼 뒤 나눕니다. 정수끼리 나누면 60 / 100이 0이 됩니다.
- `bool` 값은 `True`, `False`로 출력됩니다.

생존 여부를 `bool isAlive` 필드에 따로 담아 두면, 체력을 바꾸는 모든 곳에서 그 필드도 함께 고쳐야 합니다. 한 곳이라도 빠뜨리면 체력은 0인데 살아 있는 플레이어가 생깁니다. 계산되는 프로퍼티는 담아 둔 값이 없으므로 이런 어긋남이 생길 수 없습니다.

계산되는 프로퍼티는 `set`이 없으므로 `p.IsAlive = false;`처럼 대입하면 CS0200 오류가 납니다. `public bool IsAlive => Hp > 0;`처럼 화살표로 줄여 쓰는 문법은 Chapter 17에서 다룹니다.

### 10-10 객체 이니셜라이저

객체를 만든 바로 다음 줄에서 프로퍼티 몇 개에 값을 넣는 일이 많습니다. **객체 이니셜라이저**는 `new` 식 뒤의 중괄호 안에 `프로퍼티 = 값`을 쉼표로 나열해 이 일을 한 식으로 씁니다.

```text
Player a = new Player { Name = "Kim", Level = 3 };

같은 일을 하는 코드
Player a = new Player();
a.Name = "Kim";
a.Level = 3;
```

- `new Player { ... }`처럼 괄호를 생략하면 매개변수 없는 생성자를 부릅니다. 매개변수가 있는 생성자는 `new Player("Lee") { ... }`처럼 괄호 뒤에 중괄호를 붙입니다.
- 실행 순서는 생성자가 먼저이고, 그다음 중괄호 안의 대입이 왼쪽부터 실행됩니다.
- 중괄호 안의 대입은 밖에서 하는 대입과 같습니다. 그래서 `set`이 열린 프로퍼티만 쓸 수 있습니다. `private set` 프로퍼티는 CS0272, `{ get; }` 프로퍼티는 CS0200 오류가 납니다.

```csharp
using System;

class Player
{
    public string Name { get; set; } = "";
    public int Level { get; set; } = 1;
    public int Gold { get; set; }

    public Player()
    {
    }

    public Player(string name)
    {
        Name = name;
    }

    public void PrintInfo()
    {
        Console.WriteLine($"{Name} Lv.{Level} 골드 {Gold}");
    }
}

class Program
{
    static void Main()
    {
        Player a = new Player { Name = "Kim", Level = 3 };
        Player b = new Player("Lee") { Gold = 500 };
        Player c = new Player("Park") { Name = "Choi" };

        a.PrintInfo();
        b.PrintInfo();
        c.PrintInfo();
    }
}
```

**실행 결과**

```text
Kim Lv.3 골드 0
Lee Lv.1 골드 500
Choi Lv.1 골드 0
```

- `Player(string name)`을 직접 만들었으므로 기본 생성자는 만들어지지 않습니다. 그래서 `new Player { ... }`를 쓰려고 빈 `public Player()`를 함께 적었습니다. 이 생성자를 지우면 `a` 줄에서 빌드 오류 CS7036이 납니다.
- `a`는 매개변수 없는 생성자로 만든 뒤 `Name`과 `Level`을 넣었습니다. 이니셜라이저에 없는 `Gold`는 기본값 0입니다.
- `b`는 생성자가 이름을 넣고, 이니셜라이저가 `Gold`만 넣었습니다. 생성자와 이니셜라이저를 함께 쓸 수 있습니다.
- `c`는 생성자가 `Name`에 `"Park"`을 넣은 뒤 이니셜라이저가 `"Choi"`로 덮어썼습니다. 생성자가 먼저 실행된다는 증거입니다.

### 10-11 필드를 공개할까 프로퍼티를 공개할까

공개 필드도 밖에서 짧게 읽고 쓸 수 있습니다. 같은 -50을 공개 필드와 프로퍼티에 넣어 차이를 봅니다.

```csharp
using System;

class Monster
{
    public int Hp;
}

class Player
{
    private int hp = 100;

    public int Hp
    {
        get { return hp; }
        set
        {
            if (value < 0)
            {
                hp = 0;
            }
            else
            {
                hp = value;
            }
        }
    }
}

class Program
{
    static void Main()
    {
        Monster m = new Monster();
        Player p = new Player();

        m.Hp = -50;
        p.Hp = -50;

        Console.WriteLine($"공개 필드 Monster.Hp: {m.Hp}");
        Console.WriteLine($"프로퍼티 Player.Hp: {p.Hp}");
    }
}
```

**실행 결과**

```text
공개 필드 Monster.Hp: -50
프로퍼티 Player.Hp: 0
```

- `Main`의 두 대입 `m.Hp = -50;`과 `p.Hp = -50;`은 모양이 똑같습니다.
- 공개 필드는 들어온 값을 그대로 담아 -50이 되었습니다. 프로퍼티는 `set`의 검사를 거쳐 0이 되었습니다.
- 공개 필드에 나중에 검사를 넣으려면 필드를 프로퍼티로 바꿔야 합니다. 처음부터 프로퍼티로 공개해 두면 자동 구현 프로퍼티를 본문 있는 프로퍼티로 바꾸기만 하면 됩니다.

세 가지 공개 방법을 비교하면 다음과 같습니다.

| 비교 | 공개 필드 | Get/Set 메서드 | 프로퍼티 |
|---|---|---|---|
| 밖에서 쓰는 모양 | `m.Hp -= 10;` | `p.SetHp(p.GetHp() - 10);` | `p.Hp -= 10;` |
| 값 검사 | 할 수 없음 | `SetHp` 안에서 | `set` 안에서 |
| 읽기만 허용 | 할 수 없음 | `SetHp`를 만들지 않음 | `private set` 또는 `{ get; }` |
| 다른 값에서 계산 | 할 수 없음 | `GetHp` 안에서 계산 | `get` 안에서 계산 |
| 나중에 규칙을 넣을 때 | 쓰는 쪽 코드도 바꿈 | 메서드 안만 바꿈 | 프로퍼티 안만 바꿈 |

프로퍼티는 짧게 쓰는 공개 필드의 장점과 규칙을 지키는 메서드의 장점을 함께 가집니다. 그래서 이 과정은 이제부터 다음 규칙을 따릅니다.

- 객체의 상태를 밖에 보여 줄 때는 프로퍼티로 공개합니다.
- 필드는 `private`으로 두고 `camelCase`로 이름 짓습니다.
- 밖에서 바꾸면 안 되는 값은 `private set`이나 `{ get; }`으로 막고, 바꾸는 일은 `TakeDamage` 같은 메서드가 맡습니다.

### 10-12 `Player` 다시 만들기

지금까지의 규칙을 모두 쓴 `Player`입니다.

| 멤버 | 선언 | 규칙 |
|---|---|---|
| `Name` | `{ get; }` | 생성자에서 정한 뒤 바뀌지 않음 |
| `MaxHp` | `{ get; }` | 생성자에서 정한 뒤 바뀌지 않음 |
| `Hp` | `{ get; private set; }` | `TakeDamage`, `Heal`로만 바뀜, 0 이상 `MaxHp` 이하 |
| `Level` | 백킹 필드와 `set` 검사 | 1보다 작은 값은 거부 |
| `IsAlive` | `get`만 있는 계산 | `Hp > 0` |

```csharp
using System;

class Player
{
    private int level = 1;

    public string Name { get; }
    public int MaxHp { get; }
    public int Hp { get; private set; }

    public int Level
    {
        get { return level; }
        set
        {
            if (value < 1)
            {
                Console.WriteLine($"레벨은 1 이상이어야 합니다: {value}");
                return;
            }
            level = value;
        }
    }

    public bool IsAlive
    {
        get { return Hp > 0; }
    }

    public Player(string name, int maxHp)
    {
        Name = name;
        MaxHp = maxHp;
        Hp = maxHp;
    }

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
        Console.WriteLine($"{Name}이(가) {damage} 피해를 받았습니다. 체력 {Hp}/{MaxHp}");
    }

    public void Heal(int amount)
    {
        if (!IsAlive)
        {
            Console.WriteLine("쓰러진 상태에서는 회복할 수 없습니다.");
            return;
        }
        Hp += amount;
        if (Hp > MaxHp)
        {
            Hp = MaxHp;
        }
        Console.WriteLine($"{Name}이(가) {amount} 회복했습니다. 체력 {Hp}/{MaxHp}");
    }

    public void PrintStatus()
    {
        Console.WriteLine($"[{Name}] Lv.{Level} 체력 {Hp}/{MaxHp} 생존 {IsAlive}");
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player("Jinwoo", 120) { Level = 3 };
        p.PrintStatus();

        p.Level = 0;
        p.Level += 1;

        p.TakeDamage(50);
        p.Heal(100);
        p.TakeDamage(200);
        p.Heal(30);

        // p.Name = "Kim";   CS0200: 읽기 전용
        // p.Hp = 999;       CS0272: set이 private
        // p.IsAlive = true; CS0200: set이 없음

        p.PrintStatus();
    }
}
```

**실행 결과**

```text
[Jinwoo] Lv.3 체력 120/120 생존 True
레벨은 1 이상이어야 합니다: 0
Jinwoo이(가) 50 피해를 받았습니다. 체력 70/120
Jinwoo이(가) 100 회복했습니다. 체력 120/120
Jinwoo이(가) 200 피해를 받았습니다. 체력 0/120
쓰러진 상태에서는 회복할 수 없습니다.
[Jinwoo] Lv.4 체력 0/120 생존 False
```

- 첫 줄: 생성자가 `Name`, `MaxHp`, `Hp`를 정하고, 객체 이니셜라이저가 `Level`에 3을 넣었습니다. `Level`의 `set` 검사도 이니셜라이저에서 그대로 실행됩니다.
- `p.Level = 0;`은 거부되어 메시지만 나왔고, `p.Level += 1;`은 3을 읽어 4를 넣었습니다. 마지막 줄의 `Lv.4`가 그 결과입니다.
- 70에 100을 회복해도 `MaxHp` 120을 넘지 않았고, 200 피해 뒤 체력은 0에서 멈췄습니다.
- 체력이 0이 되자 `IsAlive`가 `False`가 되었고, `Heal`은 `IsAlive`를 보고 회복을 거절했습니다. 클래스 안의 메서드도 자기 프로퍼티를 읽어 판단에 씁니다.
- 주석으로 막아 둔 세 줄은 주석을 풀면 빌드 오류가 납니다. 바뀌면 안 되는 값은 실행하기 전에 컴파일러가 지켜 줍니다.

## 연습문제

입력을 받는 정답 코드에는 `Console.ReadLine()`으로 받은 문자열을 쓰는 줄에 CS8600, CS8604, CS8602 같은 초록 물결선 경고가 나옵니다. 입력이 없을 수도 있다는 알림이고 실행에는 문제가 없습니다.

### 쉬움

#### 1. 레벨 검사

`Player`에 백킹 필드 `level`과 프로퍼티 `Level`을 만드세요. `Level`의 처음 값은 1이고, `set`은 1보다 작은 값을 거부하며 `1 이상만 넣을 수 있습니다: 값`을 출력합니다. 정수 하나를 입력받아 `Level`에 대입한 뒤 `레벨: 값`을 출력하세요.

**입력 예**

```text
0
```

**출력 예**

```text
1 이상만 넣을 수 있습니다: 0
레벨: 1
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    private int level = 1;

    public int Level
    {
        get { return level; }
        set
        {
            if (value < 1)
            {
                Console.WriteLine($"1 이상만 넣을 수 있습니다: {value}");
                return;
            }
            level = value;
        }
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        string text = Console.ReadLine();
        int input = int.Parse(text);

        p.Level = input;
        Console.WriteLine($"레벨: {p.Level}");
    }
}
```

`set`이 `return`으로 끝나면 `level = value;`가 실행되지 않으므로 레벨은 처음 값 1로 남습니다. 5를 입력하면 메시지 없이 `레벨: 5`가 나옵니다.

</details>

#### 2. 몬스터의 처음 값

`Monster` 클래스에 자동 구현 프로퍼티 `Name`, `Hp`, `Atk`를 만들고 처음 값을 각각 `"슬라임"`, 30, 5로 주세요. 몬스터 두 마리를 만든 뒤 두 번째 몬스터만 `Name`을 `"고블린"`, `Hp`를 50으로 바꾸고 `Atk`를 3 늘리세요. 두 마리의 정보를 출력하세요.

**입력 예**

없음

**출력 예**

```text
슬라임 체력 30 공격력 5
고블린 체력 50 공격력 8
```

<details><summary>정답</summary>

```csharp
using System;

class Monster
{
    public string Name { get; set; } = "슬라임";
    public int Hp { get; set; } = 30;
    public int Atk { get; set; } = 5;
}

class Program
{
    static void Main()
    {
        Monster first = new Monster();
        Monster second = new Monster();

        second.Name = "고블린";
        second.Hp = 50;
        second.Atk += 3;

        Console.WriteLine($"{first.Name} 체력 {first.Hp} 공격력 {first.Atk}");
        Console.WriteLine($"{second.Name} 체력 {second.Hp} 공격력 {second.Atk}");
    }
}
```

두 객체는 처음 값을 따로 받습니다. 두 번째 몬스터를 바꿔도 첫 번째 몬스터는 처음 값 그대로입니다.

</details>

#### 3. Get/Set 메서드를 프로퍼티로 바꾸기

아래 프로그램의 `GetGold`와 `SetGold`를 `Gold` 프로퍼티 하나로 바꾸세요. 골드는 0보다 작아지지 않는 규칙을 그대로 지키고, `Main`은 `p.Gold += 300;`처럼 프로퍼티로 고쳐 같은 결과를 출력하세요.

```csharp
using System;

class Player
{
    private int gold;

    public int GetGold()
    {
        return gold;
    }

    public void SetGold(int newGold)
    {
        if (newGold < 0)
        {
            newGold = 0;
        }
        gold = newGold;
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        p.SetGold(p.GetGold() + 300);
        p.SetGold(p.GetGold() - 120);
        Console.WriteLine(p.GetGold());
        p.SetGold(p.GetGold() - 500);
        Console.WriteLine(p.GetGold());
    }
}
```

**입력 예**

없음

**출력 예**

```text
180
0
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    private int gold;

    public int Gold
    {
        get { return gold; }
        set
        {
            if (value < 0)
            {
                gold = 0;
            }
            else
            {
                gold = value;
            }
        }
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        p.Gold += 300;
        p.Gold -= 120;
        Console.WriteLine(p.Gold);
        p.Gold -= 500;
        Console.WriteLine(p.Gold);
    }
}
```

`GetGold`의 본문은 `get`으로, `SetGold`의 본문은 `set`으로 옮기고 매개변수 `newGold` 대신 `value`를 씁니다. `p.Gold -= 500;`은 `get`으로 180을 읽고 -320을 `set`에 넘기며, `set`이 0으로 맞춥니다.

</details>

#### 4. 레벨에 따른 칭호

`Player`에 자동 구현 프로퍼티 `Level`을 만들고 처음 값을 1로 주세요. 계산되는 프로퍼티 `Title`은 레벨이 30 이상이면 `"영웅"`, 10 이상이면 `"숙련자"`, 그 밖에는 `"초보자"`를 돌려줍니다. 레벨을 입력받아 대입하고 `Lv.레벨 칭호`를 출력한 뒤, 레벨을 20 올려 다시 출력하세요.

**입력 예**

```text
12
```

**출력 예**

```text
Lv.12 숙련자
Lv.32 영웅
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public int Level { get; set; } = 1;

    public string Title
    {
        get
        {
            if (Level >= 30)
            {
                return "영웅";
            }
            else if (Level >= 10)
            {
                return "숙련자";
            }
            return "초보자";
        }
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        string text = Console.ReadLine();
        p.Level = int.Parse(text);
        Console.WriteLine($"Lv.{p.Level} {p.Title}");

        p.Level += 20;
        Console.WriteLine($"Lv.{p.Level} {p.Title}");
    }
}
```

`Title`에는 대입하는 코드가 없지만, 읽을 때마다 지금의 `Level`로 계산하므로 레벨을 올리면 칭호도 바뀝니다.

</details>

#### 5. 객체 이니셜라이저로 아이템 만들기

`Item` 클래스에 자동 구현 프로퍼티 `Name`(처음 값 `""`), `Price`, `Count`(처음 값 1)를 만드세요. 객체 이니셜라이저로 포션 50골드 3개, 검 300골드, 방패 200골드 2개를 만들고, 배열에 담아 차례로 출력하세요. 검은 `Count`를 적지 않습니다.

**입력 예**

없음

**출력 예**

```text
포션 50골드 x3
검 300골드 x1
방패 200골드 x2
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    public string Name { get; set; } = "";
    public int Price { get; set; }
    public int Count { get; set; } = 1;
}

class Program
{
    static void Main()
    {
        Item potion = new Item { Name = "포션", Price = 50, Count = 3 };
        Item sword = new Item { Name = "검", Price = 300 };
        Item shield = new Item { Name = "방패", Price = 200, Count = 2 };

        Item[] items = { potion, sword, shield };
        foreach (Item item in items)
        {
            Console.WriteLine($"{item.Name} {item.Price}골드 x{item.Count}");
        }
    }
}
```

검은 이니셜라이저에 `Count`가 없으므로 처음 값 1이 남습니다.

</details>

### 보통

#### 6. 가격 검사가 있는 아이템

`Item` 클래스를 만드세요.

- `Name`: 읽기 전용, 생성자에서 정합니다.
- `Price`: 백킹 필드가 있고, 0보다 작은 값은 거부하며 `가격은 0 이상이어야 합니다: 값`을 출력합니다.
- `Count`: 자동 구현 프로퍼티입니다.
- `TotalPrice`: `Price * Count`를 돌려주는 계산되는 프로퍼티입니다.

이름, 가격, 개수, 새 가격을 차례로 입력받습니다. 아이템을 만들어 출력하고, 새 가격을 대입한 뒤 출력하고, 개수를 2 늘린 뒤 다시 출력하세요.

**입력 예**

```text
포션
50
4
-10
```

**출력 예**

```text
포션 50골드 x4 = 200골드
가격은 0 이상이어야 합니다: -10
포션 50골드 x4 = 200골드
포션 50골드 x6 = 300골드
```

<details><summary>정답</summary>

```csharp
using System;

class Item
{
    private int price;

    public string Name { get; }
    public int Count { get; set; }

    public int Price
    {
        get { return price; }
        set
        {
            if (value < 0)
            {
                Console.WriteLine($"가격은 0 이상이어야 합니다: {value}");
                return;
            }
            price = value;
        }
    }

    public int TotalPrice
    {
        get { return Price * Count; }
    }

    public Item(string name, int price, int count)
    {
        Name = name;
        Price = price;
        Count = count;
    }

    public void Print()
    {
        Console.WriteLine($"{Name} {Price}골드 x{Count} = {TotalPrice}골드");
    }
}

class Program
{
    static void Main()
    {
        string name = Console.ReadLine();
        string priceText = Console.ReadLine();
        string countText = Console.ReadLine();
        string newPriceText = Console.ReadLine();

        Item item = new Item(name, int.Parse(priceText), int.Parse(countText));
        item.Print();

        item.Price = int.Parse(newPriceText);
        item.Print();

        item.Count += 2;
        item.Print();
    }
}
```

생성자도 `price` 필드가 아니라 `Price` 프로퍼티에 대입하므로, 처음 가격에 음수를 넣어도 같은 검사를 거칩니다. `TotalPrice`는 개수가 바뀐 뒤 다시 읽을 때 새로 계산되어 300이 됩니다.

</details>

#### 7. 포션 주머니

`Player`에 다음 프로퍼티를 만드세요.

- `Hp`: `{ get; private set; }`, 처음 값 100
- `MaxHp`: `{ get; }`, 처음 값 100
- `Potions`: `{ get; private set; }`, 처음 값 3

`TakeDamage(int damage)`는 체력을 줄이되 0 아래로 내려가지 않게 합니다. `UsePotion()`은 포션이 없으면 `포션이 없습니다.`를 출력하고, 있으면 포션을 1개 쓰고 체력을 30 회복한 뒤 결과를 출력합니다. 체력은 `MaxHp`를 넘지 않습니다. 피해량과 포션 사용 횟수를 입력받아 실행하세요.

**입력 예**

```text
80
4
```

**출력 예**

```text
피해 80: 체력 20/100
포션 사용: 체력 50/100, 남은 포션 2개
포션 사용: 체력 80/100, 남은 포션 1개
포션 사용: 체력 100/100, 남은 포션 0개
포션이 없습니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    public int Hp { get; private set; } = 100;
    public int MaxHp { get; } = 100;
    public int Potions { get; private set; } = 3;

    public void TakeDamage(int damage)
    {
        Hp -= damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
    }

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
        Console.WriteLine($"포션 사용: 체력 {Hp}/{MaxHp}, 남은 포션 {Potions}개");
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        string damageText = Console.ReadLine();
        string usesText = Console.ReadLine();
        int damage = int.Parse(damageText);
        int uses = int.Parse(usesText);

        p.TakeDamage(damage);
        Console.WriteLine($"피해 {damage}: 체력 {p.Hp}/{p.MaxHp}");

        for (int i = 0; i < uses; i++)
        {
            p.UsePotion();
        }
    }
}
```

`Potions`는 `private set`이므로 `Main`에서 `p.Potions = 99;`로 포션을 늘릴 수 없습니다. 포션 개수가 바뀌는 길은 `UsePotion`뿐입니다. 세 번째 사용에서 체력이 110이 되려다 100으로 맞춰졌습니다.

</details>

#### 8. 경험치와 레벨 업

`Player`에 `Level`(`{ get; private set; }`, 처음 값 1)과 백킹 필드가 있는 `Exp` 프로퍼티를 만드세요. `Exp`의 `set`은 값을 넣은 뒤, 경험치가 100 이상인 동안 100을 빼고 레벨을 1 올리며 `레벨 업! Lv.레벨`을 출력합니다. 한 줄에 공백으로 나눈 경험치들을 입력받아 하나씩 `p.Exp += 값;`으로 더하고, 더할 때마다 상태를 출력하세요.

**입력 예**

```text
30 80 250
```

**출력 예**

```text
+30: Lv.1 경험치 30/100
레벨 업! Lv.2
+80: Lv.2 경험치 10/100
레벨 업! Lv.3
레벨 업! Lv.4
+250: Lv.4 경험치 60/100
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    private int exp;

    public int Level { get; private set; } = 1;

    public int Exp
    {
        get { return exp; }
        set
        {
            exp = value;
            while (exp >= 100)
            {
                exp -= 100;
                Level++;
                Console.WriteLine($"레벨 업! Lv.{Level}");
            }
        }
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        string line = Console.ReadLine();
        string[] parts = line.Split(' ');

        foreach (string part in parts)
        {
            int amount = int.Parse(part);
            p.Exp += amount;
            Console.WriteLine($"+{amount}: Lv.{p.Level} 경험치 {p.Exp}/100");
        }
    }
}
```

`p.Exp += amount;`는 `get`으로 지금 경험치를 읽고 더한 값을 `set`에 넘깁니다. 레벨 업은 `set` 안에서 일어나므로 `레벨 업!` 줄이 상태 줄보다 먼저 나옵니다. 250을 더하면 260이 되어 `while`이 두 번 돌고 레벨이 2 오릅니다.

</details>

### 어려움

#### 9. 스탯 포인트 분배

`Player`는 남은 포인트 `Points`(`{ get; private set; }`, 처음 값 10)와 힘 `Str`, 민첩 `Dex`를 가집니다. `Str`과 `Dex`는 백킹 필드가 있는 프로퍼티이고 처음 값은 0입니다. 새 값을 대입하면 늘어난 만큼 포인트를 쓰고, 줄어든 만큼 포인트를 돌려받습니다.

- 새 값이 0보다 작으면 거부하고 `0보다 작게 할 수 없습니다: 값`을 출력합니다.
- 필요한 포인트가 남은 포인트보다 많으면 거부하고 `포인트가 부족합니다: 필요 N, 남은 M`을 출력합니다.

첫 줄에 명령 개수, 다음 줄부터 `Str 4`처럼 스탯 이름과 새 값을 입력받습니다. 명령마다 대입한 뒤 상태를 출력하세요. 두 프로퍼티가 같은 검사를 하므로 검사는 `private` 메서드 하나에 모으세요.

**입력 예**

```text
6
Str 4
Dex 5
Str 8
Str 2
Dex 7
Dex -1
```

**출력 예**

```text
Str 4 Dex 0 남은 포인트 6
Str 4 Dex 5 남은 포인트 1
포인트가 부족합니다: 필요 4, 남은 1
Str 4 Dex 5 남은 포인트 1
Str 2 Dex 5 남은 포인트 3
Str 2 Dex 7 남은 포인트 1
0보다 작게 할 수 없습니다: -1
Str 2 Dex 7 남은 포인트 1
```

<details><summary>정답</summary>

```csharp
using System;

class Player
{
    private int str;
    private int dex;

    public int Points { get; private set; } = 10;

    public int Str
    {
        get { return str; }
        set
        {
            if (TrySpend(str, value))
            {
                str = value;
            }
        }
    }

    public int Dex
    {
        get { return dex; }
        set
        {
            if (TrySpend(dex, value))
            {
                dex = value;
            }
        }
    }

    private bool TrySpend(int current, int next)
    {
        if (next < 0)
        {
            Console.WriteLine($"0보다 작게 할 수 없습니다: {next}");
            return false;
        }
        int need = next - current;
        if (need > Points)
        {
            Console.WriteLine($"포인트가 부족합니다: 필요 {need}, 남은 {Points}");
            return false;
        }
        Points -= need;
        return true;
    }
}

class Program
{
    static void Main()
    {
        Player p = new Player();
        string countText = Console.ReadLine();
        int count = int.Parse(countText);

        for (int i = 0; i < count; i++)
        {
            string line = Console.ReadLine();
            string[] parts = line.Split(' ');
            int amount = int.Parse(parts[1]);

            if (parts[0] == "Str")
            {
                p.Str = amount;
            }
            else if (parts[0] == "Dex")
            {
                p.Dex = amount;
            }
            Console.WriteLine($"Str {p.Str} Dex {p.Dex} 남은 포인트 {p.Points}");
        }
    }
}
```

`need`는 새 값에서 지금 값을 뺀 차이입니다. `Str`을 4에서 2로 줄이면 `need`가 -2가 되고, `Points -= need;`가 포인트를 2 늘립니다. 쓰는 경우와 돌려받는 경우를 같은 식 하나가 처리합니다. `TrySpend`는 `private`이므로 밖에서 불러 포인트를 바꿀 수 없습니다.

</details>

#### 10. 장비 장착

`Weapon` 클래스는 읽기 전용 프로퍼티 `Name`과 `Atk`를 가지고 생성자에서 둘을 정합니다. `Player`는 다음을 가집니다.

- `BaseAtk`: `{ get; }`, 처음 값 10
- `EquippedWeapon`: 백킹 필드가 있는 `Weapon` 타입 프로퍼티입니다. 생성자에서 `맨손`(공격력 0)으로 시작합니다. `set`은 지금 무기와 이름이 같으면 `이미 장착한 무기입니다: 이름`을 출력하고 거부하며, 아니면 `지금무기 해제, 새무기 장착`을 출력하고 바꿉니다.
- `TotalAtk`: `BaseAtk`와 장착한 무기의 `Atk`를 더한 계산되는 프로퍼티입니다.

가방 배열에는 목검 3, 철검 8, 대검 15가 들어 있습니다. 처음 공격력을 출력하고, 한 줄에 공백으로 나눈 가방 번호(1부터)를 입력받아 차례로 장착하며 그때마다 공격력을 출력하세요.

**입력 예**

```text
1 3 3 2
```

**출력 예**

```text
공격력: 10
맨손 해제, 목검 장착
공격력: 13
목검 해제, 대검 장착
공격력: 25
이미 장착한 무기입니다: 대검
공격력: 25
대검 해제, 철검 장착
공격력: 18
```

<details><summary>정답</summary>

```csharp
using System;

class Weapon
{
    public string Name { get; }
    public int Atk { get; }

    public Weapon(string name, int atk)
    {
        Name = name;
        Atk = atk;
    }
}

class Player
{
    private Weapon equippedWeapon;

    public int BaseAtk { get; } = 10;

    public Weapon EquippedWeapon
    {
        get { return equippedWeapon; }
        set
        {
            if (value.Name == equippedWeapon.Name)
            {
                Console.WriteLine($"이미 장착한 무기입니다: {value.Name}");
                return;
            }
            Console.WriteLine($"{equippedWeapon.Name} 해제, {value.Name} 장착");
            equippedWeapon = value;
        }
    }

    public int TotalAtk
    {
        get { return BaseAtk + equippedWeapon.Atk; }
    }

    public Player()
    {
        equippedWeapon = new Weapon("맨손", 0);
    }
}

class Program
{
    static void Main()
    {
        Weapon[] bag = { new Weapon("목검", 3), new Weapon("철검", 8), new Weapon("대검", 15) };
        Player p = new Player();
        Console.WriteLine($"공격력: {p.TotalAtk}");

        string line = Console.ReadLine();
        string[] parts = line.Split(' ');
        foreach (string part in parts)
        {
            int number = int.Parse(part);
            p.EquippedWeapon = bag[number - 1];
            Console.WriteLine($"공격력: {p.TotalAtk}");
        }
    }
}
```

프로퍼티의 타입은 `int`나 `string`이 아닌 클래스여도 됩니다. 생성자가 백킹 필드에 맨손을 넣어 두므로 `set`과 `TotalAtk`는 `equippedWeapon`이 언제나 무기를 가리킨다고 믿고 `.Name`, `.Atk`를 읽습니다. 공격력을 따로 담아 두지 않고 계산하므로, 무기를 바꾸면 `TotalAtk`가 바로 따라 바뀝니다. 가방 번호는 1부터 세므로 배열 인덱스는 `number - 1`입니다.

</details>

---

[<< 이전 문서](./09-class-object.md) / [다음 문서 >>](./11-static.md)

[상위 문서로 돌아가기](./README.md)
