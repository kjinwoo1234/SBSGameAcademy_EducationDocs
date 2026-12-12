# Chapter 18 제네릭

## 학습 목표

- 타입만 다르고 내용이 같은 메서드들을 제네릭 메서드 하나로 줄일 수 있다.
- 타입 매개변수와 타입 인자를 구분하고, 타입 인자를 생략했을 때 컴파일러가 무엇을 추론하는지 설명할 수 있다.
- 제네릭 클래스를 만들고 `Box<int>`, `Pair<string, int>`처럼 타입 인자를 주어 쓸 수 있다.
- `T`끼리 `>`로 비교할 수 없는 이유와 `where` 제약 조건이 필요한 이유를 설명할 수 있다.
- `IComparable<T>`와 `CompareTo`로 값을 비교하고, 내 클래스에 `IComparable<T>`를 구현해 `Array.Sort`로 정렬할 수 있다.
- `List<T>`를 만들고 요소를 추가, 삽입, 삭제, 순회할 수 있다.
- 배열과 `List<T>` 가운데 상황에 맞는 것을 고를 수 있다.

## 본문

### 18-1 타입만 다른 메서드들

Chapter 08에서 `ref` 매개변수로 두 변수의 값을 바꾸는 메서드를 만들었습니다. 이 메서드를 정수, 문자열, 실수에 모두 쓰고 싶다면 타입마다 하나씩 만들어야 합니다.

```csharp
using System;

class Program
{
    static void SwapInt(ref int a, ref int b)
    {
        int temp = a;
        a = b;
        b = temp;
    }

    static void SwapString(ref string a, ref string b)
    {
        string temp = a;
        a = b;
        b = temp;
    }

    static void SwapDouble(ref double a, ref double b)
    {
        double temp = a;
        a = b;
        b = temp;
    }

    static void Main()
    {
        int hp1 = 100;
        int hp2 = 30;
        SwapInt(ref hp1, ref hp2);
        Console.WriteLine($"{hp1}, {hp2}");

        string name1 = "슬라임";
        string name2 = "고블린";
        SwapString(ref name1, ref name2);
        Console.WriteLine($"{name1}, {name2}");

        double speed1 = 1.5;
        double speed2 = 0.8;
        SwapDouble(ref speed1, ref speed2);
        Console.WriteLine($"{speed1}, {speed2}");
    }
}
```

**실행 결과**

```text
30, 100
고블린, 슬라임
0.8, 1.5
```

- 세 메서드 모두 값을 잘 바꿉니다.
- 세 메서드의 본문을 나란히 놓으면 `int`, `string`, `double`이라는 타입 이름만 다르고 `temp = a; a = b; b = temp;`는 한 글자도 다르지 않습니다.

`bool`, `char`, `Monster`를 바꾸는 메서드가 필요해지면 똑같은 메서드를 또 만들어야 합니다. 본문에 실수가 있으면 모든 복사본을 찾아 고쳐야 합니다.

**`object`로 하나만 만들면?**

Chapter 13에서 모든 타입의 기반 타입인 `object`를 배웠습니다. `object` 변수에는 정수도 문자열도 담을 수 있으니, `object`로 메서드를 하나만 만드는 방법을 생각해 볼 수 있습니다.

```csharp
using System;

class Program
{
    static void Swap(ref object a, ref object b)
    {
        object temp = a;
        a = b;
        b = temp;
    }

    static void Main()
    {
        object hp = 100;
        object name = "슬라임";

        Swap(ref hp, ref name);
        Console.WriteLine("바꾸기 끝");

        int value = (int)hp;
        Console.WriteLine(value + 10);
    }
}
```

**실행 결과**

```text
바꾸기 끝
Unhandled exception. System.InvalidCastException: Unable to cast object of type 'System.String' to type 'System.Int32'.
   at Program.Main() in ...\Program.cs:line 20
```

- 빌드는 성공했습니다. 체력 `100`과 이름 `"슬라임"`처럼 서로 다른 종류의 값을 바꾸는 실수를 컴파일러가 막지 못했습니다. 둘 다 `object`이기 때문입니다.
- 값을 다시 `int`로 쓰려면 `(int)` 캐스트가 필요합니다. 그런데 `hp`에는 이제 문자열이 들어 있어서 20번 줄에서 `InvalidCastException`이 납니다. `String` 타입의 객체를 `Int32`로 바꿀 수 없다는 뜻입니다. `Int32`는 `int`의 정식 이름입니다.

`object` 방식은 메서드가 하나로 줄지만, 타입 검사를 컴파일러에게서 빼앗아 실행 중의 오류로 미룹니다. 메서드를 하나만 만들면서 타입 검사도 지키는 방법이 제네릭입니다.

### 18-2 제네릭 메서드

**제네릭**은 타입을 비워 둔 채 코드를 쓰고, 쓰는 쪽에서 타입을 채워 넣게 하는 문법입니다. 메서드 이름 뒤에 `<T>`를 붙이고, 본문에서 타입이 들어갈 자리에 `T`를 씁니다. 이렇게 만든 메서드를 **제네릭 메서드**라고 합니다.

```csharp
using System;

class Program
{
    static void Swap<T>(ref T a, ref T b)
    {
        T temp = a;
        a = b;
        b = temp;
    }

    static void Main()
    {
        int hp1 = 100;
        int hp2 = 30;
        Swap<int>(ref hp1, ref hp2);
        Console.WriteLine($"{hp1}, {hp2}");

        string name1 = "슬라임";
        string name2 = "고블린";
        Swap<string>(ref name1, ref name2);
        Console.WriteLine($"{name1}, {name2}");

        double speed1 = 1.5;
        double speed2 = 0.8;
        Swap<double>(ref speed1, ref speed2);
        Console.WriteLine($"{speed1}, {speed2}");
    }
}
```

**실행 결과**

```text
30, 100
고블린, 슬라임
0.8, 1.5
```

- 18-1의 세 메서드와 같은 결과가 나왔습니다. 메서드는 `Swap<T>` 하나뿐입니다.
- `Swap<int>(...)`처럼 호출할 때 메서드 이름 뒤 `< >` 안에 실제 타입을 적습니다.

선언의 `T`와 호출의 `int`는 매개변수와 인자의 관계와 같습니다.

| 이름 | 위치 | 예 | 뜻 |
|---|---|---|---|
| **타입 매개변수** | 선언의 `< >` | `Swap<T>`의 `T` | 나중에 채울 타입의 자리 |
| **타입 인자** | 호출의 `< >` | `Swap<int>`의 `int` | 그 자리에 실제로 넣는 타입 |

Chapter 08에서 `Add(int a, int b)`의 `a`가 매개변수, `Add(3, 5)`의 `3`이 인자였습니다. 제네릭은 값 대신 타입을 매개변수로 받습니다.

`Swap<int>`를 호출하면 컴파일러는 `T` 자리에 `int`를 넣은 메서드처럼 다룹니다.

```text
static void Swap<T>(ref T a, ref T b)          선언
{
    T temp = a;  ...
}
        │  Swap<int>(ref hp1, ref hp2)          호출: T = int
        ▼
static void Swap(ref int a, ref int b)          이렇게 동작
{
    int temp = a;  ...
}
```

타입 매개변수 이름은 아무것이나 될 수 있지만, 하나뿐일 때는 Type의 첫 글자인 `T`를 쓰는 것이 관례입니다.

### 18-3 타입 추론

18-2에서는 `Swap<int>`처럼 타입 인자를 직접 적었습니다. 대부분은 `< >`를 생략해도 됩니다. 컴파일러가 인자의 타입을 보고 `T`를 정하기 때문입니다. Chapter 02의 `var`처럼 컴파일러가 타입을 알아서 정하는 것을 **타입 추론**이라고 합니다.

```csharp
using System;

class Program
{
    static void Swap<T>(ref T a, ref T b)
    {
        T temp = a;
        a = b;
        b = temp;
    }

    static void Main()
    {
        int hp1 = 100;
        int hp2 = 30;
        Swap(ref hp1, ref hp2);
        Console.WriteLine($"{hp1}, {hp2}");

        string name1 = "슬라임";
        string name2 = "고블린";
        Swap(ref name1, ref name2);
        Console.WriteLine($"{name1}, {name2}");
    }
}
```

**실행 결과**

```text
30, 100
고블린, 슬라임
```

- `Swap(ref hp1, ref hp2)`에서 두 인자가 `int`이므로 `T`는 `int`입니다.
- `Swap(ref name1, ref name2)`에서는 `T`가 `string`이 됩니다.

추론은 두 인자에서 같은 `T`가 나와야 성공합니다. `int`와 `double`을 섞어 넘겨 보겠습니다.

```csharp
using System;

class Program
{
    static void Swap<T>(ref T a, ref T b)
    {
        T temp = a;
        a = b;
        b = temp;
    }

    static void Main()
    {
        int hp = 100;
        double speed = 1.5;
        Swap(ref hp, ref speed);
        Console.WriteLine($"{hp}, {speed}");
    }
}
```

**빌드 오류**

```text
Program.cs(16,9): error CS0411: 사용 현황에서 'Program.Swap<T>(ref T, ref T)' 메서드의 형식 인수를 유추할 수 없습니다. 형식 인수를 명시적으로 지정하세요.
```

- 오류 메시지의 **형식 인수**는 타입 인자와 같은 말입니다. 첫째 인자는 `T`를 `int`로, 둘째 인자는 `double`로 정하려고 하니 `T`를 하나로 정할 수 없습니다.
- 메시지대로 `Swap<double>(ref hp, ref speed)`라고 적어도 고쳐지지 않습니다. `ref` 인자는 타입이 정확히 같아야 하므로 `error CS1503: 1 인수: 'ref int'에서 'ref double'(으)로 변환할 수 없습니다.`가 납니다.

`int` 체력과 `double` 속도를 맞바꾸는 일은 처음부터 말이 되지 않습니다. 18-1의 `object` 방식은 이 실수를 실행 중에야 드러냈지만, 제네릭은 빌드할 때 막습니다.

### 18-4 제네릭 메서드 더 만들기

`T`는 매개변수뿐 아니라 배열 타입과 반환형에도 쓸 수 있습니다. 배열의 모든 요소를 출력하는 `PrintAll<T>`와 첫 요소를 돌려주는 `First<T>`를 만들어 봅니다.

```csharp
using System;

class Program
{
    static void PrintAll<T>(T[] items)
    {
        for (int i = 0; i < items.Length; i++)
        {
            Console.WriteLine($"[{i}] {items[i]}");
        }
    }

    static T First<T>(T[] items)
    {
        return items[0];
    }

    static void Main()
    {
        int[] scores = { 80, 95, 70 };
        string[] monsters = { "슬라임", "고블린", "오크" };

        PrintAll(scores);
        PrintAll(monsters);

        int firstScore = First(scores);
        string firstMonster = First(monsters);
        Console.WriteLine($"첫 점수: {firstScore}");
        Console.WriteLine($"첫 몬스터: {firstMonster}");
    }
}
```

**실행 결과**

```text
[0] 80
[1] 95
[2] 70
[0] 슬라임
[1] 고블린
[2] 오크
첫 점수: 80
첫 몬스터: 슬라임
```

- `T[] items`는 "`T` 타입의 배열"입니다. `int[]`를 넘기면 `T`는 `int`, `string[]`을 넘기면 `T`는 `string`입니다.
- `First`의 반환형이 `T`이므로 `First(scores)`는 `int`를, `First(monsters)`는 `string`을 돌려줍니다. 그래서 캐스트 없이 `int firstScore`, `string firstMonster`에 바로 담을 수 있습니다.
- `{items[i]}`처럼 `T` 값을 문자열 보간에 넣을 수 있습니다. 모든 타입은 Chapter 13에서 배운 `ToString()`을 갖고 있기 때문입니다.

반환형이 `object`였다면 `int firstScore = (int)First(scores);`처럼 매번 캐스트해야 하고, 잘못 캐스트하면 18-1처럼 실행 중에 예외가 납니다. 반환형에 `T`를 쓰면 호출한 쪽은 넣은 타입 그대로 돌려받습니다.

### 18-5 제네릭 클래스

클래스에도 타입 매개변수를 붙일 수 있습니다. 이런 클래스를 **제네릭 클래스**라고 합니다. 값 하나를 보관하는 상자 `Box<T>`를 만들어 봅니다.

```csharp
using System;

class Box<T>
{
    public T Value { get; set; }

    public Box(T value)
    {
        Value = value;
    }

    public void Show()
    {
        Console.WriteLine($"상자 안: {Value}");
    }
}

class Program
{
    static void Main()
    {
        Box<int> goldBox = new Box<int>(500);
        Box<string> itemBox = new Box<string>("포션");

        goldBox.Show();
        itemBox.Show();

        goldBox.Value = goldBox.Value + 100;
        int gold = goldBox.Value;
        Console.WriteLine($"골드: {gold}");
    }
}
```

**실행 결과**

```text
상자 안: 500
상자 안: 포션
골드: 600
```

- `class Box<T>` 안에서 `T`는 프로퍼티 `Value`의 타입, 생성자 매개변수의 타입으로 쓰였습니다.
- `Box<int>`는 `T`가 `int`인 상자, `Box<string>`은 `T`가 `string`인 상자입니다. 변수 타입과 `new` 뒤에 모두 `<int>`를 적습니다.
- `goldBox.Value`는 `int`이므로 `+ 100` 계산과 `int gold`에 담기가 캐스트 없이 됩니다.

제네릭 클래스는 생성자 인자로 `T`를 추론하지 않습니다. `new Box(500)`이 아니라 `new Box<int>(500)`처럼 타입 인자를 반드시 적습니다.

`Box<int>`에 문자열을 넣으려고 하면 컴파일러가 막습니다.

```csharp
using System;

class Box<T>
{
    public T Value { get; set; }

    public Box(T value)
    {
        Value = value;
    }
}

class Program
{
    static void Main()
    {
        Box<int> goldBox = new Box<int>(500);
        goldBox.Value = "포션";
    }
}
```

**빌드 오류**

```text
Program.cs(18,25): error CS0029: 암시적으로 'string' 형식을 'int' 형식으로 변환할 수 없습니다.
```

`goldBox`의 `Value`는 `int` 프로퍼티이므로 `int age = "Kim";`과 같은 오류가 납니다. `Box<T>` 하나로 여러 타입의 상자를 만들면서도, 상자마다 타입 검사는 그대로 이루어집니다.

### 18-6 타입 매개변수 두 개

타입 매개변수는 쉼표로 나눠 여러 개 둘 수 있습니다. 인벤토리에서 "아이템 이름과 개수"처럼 두 값을 짝지어 다루는 `Pair<TKey, TValue>`를 만들어 봅니다. 타입 매개변수가 여럿이면 `T` 뒤에 역할을 붙여 `TKey`, `TValue`처럼 이름을 짓습니다.

```csharp
using System;

class Pair<TKey, TValue>
{
    public TKey Key { get; set; }
    public TValue Value { get; set; }

    public Pair(TKey key, TValue value)
    {
        Key = key;
        Value = value;
    }
}

class Program
{
    static void Main()
    {
        Pair<string, int> potion = new Pair<string, int>("포션", 3);
        Pair<string, int> key = new Pair<string, int>("열쇠", 1);
        Pair<int, string> rank = new Pair<int, string>(1, "Jinwoo");

        Console.WriteLine($"{potion.Key} x{potion.Value}");
        Console.WriteLine($"{key.Key} x{key.Value}");

        potion.Value = potion.Value - 1;
        Console.WriteLine($"포션을 하나 써서 {potion.Value}개 남음");

        Console.WriteLine($"{rank.Key}위: {rank.Value}");
    }
}
```

**실행 결과**

```text
포션 x3
열쇠 x1
포션을 하나 써서 2개 남음
1위: Jinwoo
```

- `Pair<string, int>`는 `TKey`가 `string`, `TValue`가 `int`입니다. 타입 인자는 선언한 순서대로 짝지어집니다.
- `Pair<int, string>`은 순서를 바꾼 것입니다. 순위 `1`이 `Key`, 닉네임 `"Jinwoo"`가 `Value`가 되었습니다.
- `potion.Value`가 `int`이므로 `- 1` 계산을 바로 할 수 있습니다.

이름으로 값을 찾는 구조는 C#에 `Dictionary<TKey, TValue>`로 준비되어 있고, Chapter 20에서 다룹니다.

### 18-7 `T`로 할 수 없는 일

두 값 가운데 큰 값을 돌려주는 메서드를 제네릭으로 만들어 봅니다. `int`에서 하던 대로 `>`로 비교합니다.

```csharp
using System;

class Program
{
    static T Max<T>(T a, T b)
    {
        if (a > b)
        {
            return a;
        }
        return b;
    }

    static void Main()
    {
        Console.WriteLine(Max(3, 7));
    }
}
```

**빌드 오류**

```text
Program.cs(7,13): error CS0019: '>' 연산자는 'T' 및 'T' 형식의 피연산자에 적용할 수 없습니다.
```

호출하는 쪽은 `Max(3, 7)`로 `int`만 넘겼는데도 오류가 났습니다. 컴파일러는 `Max<T>`의 본문을 호출과 상관없이 한 번만 검사합니다. 그때 `T`는 아직 어떤 타입이든 될 수 있는 자리입니다.

| `T`가 될 수 있는 타입 | `a > b`가 되는가 |
|---|---|
| `int`, `double` | 됨 |
| `string` | 안 됨 |
| `Monster` | 안 됨 |
| `bool` | 안 됨 |

`T`에 `Monster`가 들어올 수도 있으니 `a > b`를 허락할 수 없습니다. 아무 타입이나 올 수 있는 `T`에 대해 컴파일러가 허락하는 일은 `T temp = a;` 같은 대입, 매개변수로 받고 반환하기, 배열에 담기, `ToString()` 같은 `object`의 메서드 부르기처럼 모든 타입이 공통으로 할 수 있는 일뿐입니다.

`T`끼리 비교하려면 "`T`에는 비교할 수 있는 타입만 온다"는 약속이 필요합니다.

### 18-8 제약 조건 `where`와 `IComparable<T>`

C#에는 "비교할 수 있다"는 약속을 나타내는 인터페이스 `IComparable<T>`가 준비되어 있습니다. 이 인터페이스를 구현한 타입은 `CompareTo` 메서드를 갖습니다. `int`, `double`, `string`, `char` 같은 기본 타입은 모두 `IComparable<T>`를 구현합니다.

`a.CompareTo(b)`는 `a`와 `b`를 비교해 정수 하나를 돌려줍니다. 결과를 직접 출력해 봅니다.

```csharp
using System;

class Program
{
    static T Max<T>(T a, T b) where T : IComparable<T>
    {
        if (a.CompareTo(b) > 0)
        {
            return a;
        }
        return b;
    }

    static void Main()
    {
        Console.WriteLine(3.CompareTo(7));
        Console.WriteLine(7.CompareTo(3));
        Console.WriteLine(5.CompareTo(5));
        Console.WriteLine("b".CompareTo("a"));
        Console.WriteLine("a".CompareTo("b"));

        Console.WriteLine(Max(3, 7));
        Console.WriteLine(Max(2.5, 1.5));
        Console.WriteLine(Max("apple", "banana"));
    }
}
```

**실행 결과**

```text
-1
1
0
1
-1
7
2.5
banana
```

| 식 | 결과 | 뜻 |
|---|---|---|
| `3.CompareTo(7)` | `-1` | 음수: `3`이 `7`보다 앞, 곧 작음 |
| `7.CompareTo(3)` | `1` | 양수: `7`이 `3`보다 뒤, 곧 큼 |
| `5.CompareTo(5)` | `0` | 0: 같음 |
| `"b".CompareTo("a")` | `1` | 양수: 사전 순서로 `"b"`가 뒤 |
| `"a".CompareTo("b")` | `-1` | 음수: 사전 순서로 `"a"`가 앞 |

- `CompareTo`의 결과는 값보다 부호가 중요합니다. 음수면 `a`가 작고, 0이면 같고, 양수면 `a`가 큽니다. 타입에 따라 `-1`, `1`이 아닌 다른 음수나 양수가 나올 수도 있으므로 `== 1`이 아니라 `> 0`, `< 0`으로 검사합니다.
- `a > b`는 `a.CompareTo(b) > 0`으로, `a < b`는 `a.CompareTo(b) < 0`으로, `a == b`는 `a.CompareTo(b) == 0`으로 바꿔 쓸 수 있습니다.
- `Max(2.5, 1.5)`, `Max("apple", "banana")`처럼 `double`과 `string`에도 같은 `Max`가 쓰였습니다. 18-7의 `>`로는 문자열을 비교할 수 없었지만 `CompareTo`로는 됩니다.

`Max<T>` 선언 끝의 `where T : IComparable<T>`가 **제약 조건**입니다. "`T`에는 `IComparable<T>`를 구현한 타입만 올 수 있다"는 뜻입니다. 이 약속이 있으니 컴파일러는 본문에서 `a.CompareTo(b)`를 허락합니다. Chapter 13에서 인터페이스 타입 변수로 그 인터페이스의 메서드를 부를 수 있었던 것과 같은 이치입니다.

약속을 지키지 않는 타입을 넘기면 호출하는 줄에서 빌드 오류가 납니다. `IComparable<T>`를 구현하지 않은 `Item` 클래스를 `Max`에 넘겨 봅니다.

```csharp
using System;

class Item
{
    public string Name { get; set; }
    public int Price { get; set; }

    public Item(string name, int price)
    {
        Name = name;
        Price = price;
    }
}

class Program
{
    static T Max<T>(T a, T b) where T : IComparable<T>
    {
        if (a.CompareTo(b) > 0)
        {
            return a;
        }
        return b;
    }

    static void Main()
    {
        Item potion = new Item("포션", 50);
        Item sword = new Item("검", 300);
        Item best = Max(potion, sword);
        Console.WriteLine(best.Name);
    }
}
```

**빌드 오류**

```text
Program.cs(30,21): error CS0311: 'Item' 형식은 제네릭 형식 또는 'Program.Max<T>(T, T)' 메서드에서 'T' 형식 매개 변수로 사용할 수 없습니다. 'Item'에서 'System.IComparable<Item>'(으)로의 암시적 참조 변환이 없습니다.
```

- **형식 매개 변수**는 타입 매개변수와 같은 말입니다. `Item`은 `IComparable<Item>`을 구현하지 않았으므로 `T` 자리에 올 수 없다는 뜻입니다.
- 오류는 `Max` 본문이 아니라 호출한 30번 줄에서 납니다. 제약 조건이 있으면 본문은 약속을 믿고 쓰고, 호출하는 쪽이 약속을 지키는지 검사받습니다.

`Item`이 비교 가능해지려면 가격과 이름 가운데 무엇으로 비교할지 클래스가 스스로 정해야 합니다.

### 18-9 내 클래스를 비교 가능하게 만들기

내 클래스가 `IComparable<T>`를 구현하면 `Max<T>`에도, C#이 준비해 둔 정렬에도 쓸 수 있습니다. `Monster`를 체력 `Hp` 기준으로 비교하도록 만들어 봅니다.

```csharp
using System;

class Monster : IComparable<Monster>
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public int CompareTo(Monster other)
    {
        return Hp.CompareTo(other.Hp);
    }
}

class Program
{
    static T Max<T>(T a, T b) where T : IComparable<T>
    {
        if (a.CompareTo(b) > 0)
        {
            return a;
        }
        return b;
    }

    static void Main()
    {
        Monster slime = new Monster("슬라임", 30);
        Monster goblin = new Monster("고블린", 50);

        Monster stronger = Max(slime, goblin);
        Console.WriteLine($"HP가 더 큰 몬스터: {stronger.Name}");

        Monster[] monsters =
        {
            new Monster("오크", 120),
            slime,
            new Monster("박쥐", 15),
            goblin
        };

        Array.Sort(monsters);
        foreach (Monster m in monsters)
        {
            Console.WriteLine($"{m.Name} {m.Hp}");
        }
    }
}
```

**빌드 경고**

```text
Program.cs(14,16): warning CS8767: 'int Monster.CompareTo(Monster other)'의 'other' 매개 변수 형식에서 참조 형식의 null 허용 여부가 암시적으로 구현된 멤버 'int IComparable<Monster>.CompareTo(Monster? other)'과(와) 일치하지 않습니다(null 허용 여부 특성 때문일 수 있음).
```

**실행 결과**

```text
HP가 더 큰 몬스터: 고블린
박쥐 15
슬라임 30
고블린 50
오크 120
```

- `class Monster : IComparable<Monster>`는 "`Monster`는 다른 `Monster`와 비교할 수 있다"는 선언입니다. 인터페이스를 구현하므로 `public int CompareTo(Monster other)`를 반드시 만들어야 합니다.
- `CompareTo`는 `Hp.CompareTo(other.Hp)`를 그대로 돌려줍니다. `int`의 `CompareTo`가 음수, 0, 양수를 정해 주므로 `Monster`의 비교 결과도 체력 순서를 따릅니다.
- `Max(slime, goblin)`은 이제 빌드됩니다. 체력이 50인 고블린이 나왔습니다.
- `Array.Sort(monsters)`는 Chapter 07에서 숫자와 문자열 배열을 정렬할 때 쓴 메서드입니다. 정렬하면서 요소끼리 `CompareTo`를 불러 순서를 정하므로, 몬스터가 체력이 작은 순서로 늘어섰습니다.
- CS8767 경고는 `CompareTo`에 `null`이 넘어올 수도 있다는 알림이고 실행에는 문제가 없습니다. 뜻은 Chapter 28에서 다룹니다.

`IComparable<Monster>`와 `CompareTo`를 지우고 `Array.Sort(monsters)`를 실행하면 `System.InvalidOperationException: Failed to compare two elements in the array.` 예외가 나며 멈춥니다. 배열의 두 요소를 비교하지 못했다는 뜻입니다. 몬스터끼리 무엇을 기준으로 줄 세울지 알 수 없기 때문입니다.

`CompareTo`의 기준을 바꾸면 정렬 순서도 바뀝니다. `return other.Hp.CompareTo(Hp);`처럼 두 값의 자리를 바꾸면 체력이 큰 몬스터가 앞에 옵니다. 정렬할 때마다 기준을 직접 넘기는 방법은 Chapter 19에서 다룹니다.

### 18-10 다른 제약 조건과 `default`

`where` 뒤에는 인터페이스 말고도 여러 조건을 적을 수 있습니다.

| 제약 조건 | 뜻 | 허락되는 일 |
|---|---|---|
| `where T : IComparable<T>` | 인터페이스를 구현한 타입만 | `CompareTo` 호출 |
| `where T : Character` | `Character`이거나 그 파생 클래스만 | `Character`의 멤버 사용 |
| `where T : class` | `string`, 클래스처럼 `null`을 담을 수 있는 타입만 | `T` 변수에 `null` 대입 |
| `where T : new()` | 매개변수 없는 생성자가 있는 타입만 | 본문에서 `new T()`로 객체 생성 |

여러 조건을 함께 적을 때는 `where T : Character, new()`처럼 쉼표로 잇습니다. 이 가운데 게임 코드에서 자주 쓰는 것은 기반 클래스 제약입니다.

**기반 클래스 제약**

Chapter 12처럼 `Character`를 기반 클래스로 `Monster`를 만듭니다. 배열에서 체력이 가장 낮은 캐릭터를 찾는 메서드를 만들되, 몬스터 배열을 넣으면 `Character`가 아니라 `Monster`를 돌려받고 싶습니다.

```csharp
using System;

class Character
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Character(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }
}

class Monster : Character
{
    public int Gold { get; set; }

    public Monster(string name, int hp, int gold) : base(name, hp)
    {
        Gold = gold;
    }
}

class Program
{
    static T Weakest<T>(T[] list) where T : Character
    {
        T weakest = list[0];
        for (int i = 1; i < list.Length; i++)
        {
            if (list[i].Hp < weakest.Hp)
            {
                weakest = list[i];
            }
        }
        return weakest;
    }

    static void Main()
    {
        Monster[] monsters =
        {
            new Monster("고블린", 50, 30),
            new Monster("박쥐", 15, 5),
            new Monster("오크", 120, 80)
        };

        Monster target = Weakest(monsters);
        Console.WriteLine($"먼저 공격할 몬스터: {target.Name}, 보상 {target.Gold}골드");
    }
}
```

**실행 결과**

```text
먼저 공격할 몬스터: 박쥐, 보상 5골드
```

- `where T : Character` 덕분에 본문에서 `list[i].Hp`, `weakest.Hp`를 쓸 수 있습니다. `T`가 무엇이든 `Character`이거나 그 파생 클래스이므로 `Hp`가 반드시 있습니다.
- 반환형이 `T`이므로 `Weakest(monsters)`는 `Monster`를 돌려줍니다. 그래서 캐스트 없이 `target.Gold`를 읽었습니다. `Player` 배열을 넘기면 같은 메서드가 `Player`를 돌려줍니다.
- 반환형을 `Character`로 만들었다면 `Gold`를 읽기 위해 Chapter 13의 다운캐스팅이 필요했을 것입니다.

**`default(T)`**

제네릭 메서드에서 "값이 없음"을 돌려줘야 할 때가 있습니다. 그런데 `T`가 `int`일지 `string`일지 모르니 `0`이나 `null`을 직접 적을 수 없습니다. 이럴 때 `default(T)`를 씁니다. `default(T)`는 `T` 타입의 기본값으로, Chapter 07에서 본 배열 요소의 기본값과 같습니다.

```csharp
using System;

class Program
{
    static T GetOrDefault<T>(T[] items, int index)
    {
        if (index < 0 || index >= items.Length)
        {
            return default(T);
        }
        return items[index];
    }

    static void Main()
    {
        int[] scores = { 80, 95 };
        double[] speeds = { 1.5, 0.8 };
        string[] names = { "용사", "슬라임" };

        Console.WriteLine(GetOrDefault(scores, 1));
        Console.WriteLine(GetOrDefault(scores, 5));
        Console.WriteLine(GetOrDefault(speeds, 5));
        Console.WriteLine(GetOrDefault(names, 0));
        Console.WriteLine(GetOrDefault(names, 5) == null);
    }
}
```

**빌드 경고**

```text
Program.cs(9,20): warning CS8603: 가능한 null 참조 반환입니다.
```

**실행 결과**

```text
95
0
0
용사
True
```

| `T` | `default(T)` |
|---|---|
| `int`, `long` | `0` |
| `double`, `float` | `0` |
| `bool` | `false` |
| `char` | `'\0'` |
| `string`, 클래스 | `null` |

- 범위 안의 인덱스 `1`, `0`에서는 배열의 값이 나왔습니다.
- 범위 밖 인덱스 `5`에서는 `int`와 `double` 모두 `0`이, `string`에서는 `null`이 나왔습니다. 그래서 `== null` 비교가 `True`입니다.
- CS8603 경고는 `T`가 `string` 같은 참조 형식이면 `null`을 돌려줄 수 있다는 알림이고 실행에는 문제가 없습니다. 뜻은 Chapter 28에서 다룹니다.

### 18-11 `List<T>`: 늘어나는 배열

Chapter 07의 배열은 만들 때 크기가 정해지고 그 뒤로 바꿀 수 없습니다. `new string[5]`로 몬스터 다섯 칸을 만들었다면 여섯 번째 몬스터 `드래곤`은 `monsters[5]`에 넣을 수 없고, 넣으려고 하면 `IndexOutOfRangeException`이 납니다. 게임에서는 몬스터가 나타나고 쓰러지고, 인벤토리에 아이템이 들어오고 빠집니다. 개수가 계속 바뀌는 데이터에는 크기가 고정된 배열이 불편합니다.

여러 값을 모아 담는 객체를 **컬렉션**이라고 합니다. 배열도 컬렉션의 하나입니다. C#이 준비한 컬렉션 가운데 가장 많이 쓰는 것이 **리스트** `List<T>`입니다. 리스트는 요소를 넣을 때마다 저절로 늘어나는 배열입니다. 이름에서 보듯 `List<T>`는 18-5의 `Box<T>`와 같은 제네릭 클래스이고, `T`가 요소의 타입입니다.

`List<T>`는 `System.Collections.Generic` 네임스페이스에 있으므로 맨 위에 `using System.Collections.Generic;`을 적습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> monsters = new List<string>();
        Console.WriteLine($"처음 개수: {monsters.Count}");

        monsters.Add("슬라임");
        monsters.Add("고블린");
        monsters.Add("오크");
        monsters.Add("박쥐");
        monsters.Add("슬라임");
        Console.WriteLine($"다섯 마리 추가 후: {monsters.Count}");

        monsters.Add("드래곤");
        Console.WriteLine($"여섯 번째 추가 후: {monsters.Count}");

        Console.WriteLine($"첫 몬스터: {monsters[0]}");
        Console.WriteLine($"마지막 몬스터: {monsters[monsters.Count - 1]}");

        monsters[4] = "고블린";
        Console.WriteLine($"바꾼 다섯 번째: {monsters[4]}");
    }
}
```

**실행 결과**

```text
처음 개수: 0
다섯 마리 추가 후: 5
여섯 번째 추가 후: 6
첫 몬스터: 슬라임
마지막 몬스터: 드래곤
바꾼 다섯 번째: 고블린
```

- `new List<string>()`으로 만든 리스트는 비어 있습니다. 크기를 적지 않습니다. 요소 개수는 `Count`로 읽고, 처음에는 0입니다.
- `Add`는 요소를 맨 뒤에 붙입니다. 다섯 개를 넣은 뒤에도 `드래곤`을 문제없이 하나 더 넣어 6이 되었습니다.
- 요소는 배열처럼 `monsters[0]`으로 읽고 `monsters[4] = "고블린"`으로 바꿉니다. 인덱스는 0부터 `Count - 1`까지입니다.

`list[i]`로 접근할 때 인덱스는 이미 들어 있는 요소 안에서만 쓸 수 있습니다. 세 개가 든 리스트의 `[3]`을 읽어 봅니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> scores = new List<int>();
        scores.Add(80);
        scores.Add(95);
        scores.Add(70);

        Console.WriteLine($"개수: {scores.Count}");
        Console.WriteLine(scores[3]);
    }
}
```

**실행 결과**

```text
개수: 3
Unhandled exception. System.ArgumentOutOfRangeException: Index was out of range. Must be non-negative and less than the size of the collection. (Parameter 'index')
   at System.Collections.Generic.List`1.get_Item(Int32 index)
   at Program.Main() in ...\Program.cs:line 14
```

- 배열은 `IndexOutOfRangeException`이었지만 리스트는 `ArgumentOutOfRangeException`이 납니다. 메시지는 "인덱스가 범위를 벗어났다. 0 이상이고 컬렉션 크기보다 작아야 한다"는 뜻입니다.
- 둘째 줄의 ``List`1``은 `List<T>`의 내부 이름입니다. 셋째 줄의 `line 14`가 내 코드에서 문제가 생긴 줄입니다.
- 리스트가 늘어나는 것은 `Add`로 넣을 때뿐입니다. `scores[3] = 60;`처럼 없는 칸에 대입해도 같은 예외가 납니다.

### 18-12 `List<T>` 순회와 수정

리스트도 배열처럼 `for`와 `foreach`로 돕니다. `for`의 조건에는 `Length` 대신 `Count`를 씁니다. 리스트는 맨 뒤뿐 아니라 중간에도 넣고 뺄 수 있습니다.

| 메서드 | 하는 일 |
|---|---|
| `Insert(인덱스, 값)` | 그 인덱스에 값을 끼워 넣음, 뒤 요소는 한 칸씩 밀림 |
| `RemoveAt(인덱스)` | 그 인덱스의 요소를 뺌, 뒤 요소는 한 칸씩 당겨짐 |
| `Contains(값)` | 그 값이 있으면 `true`, 없으면 `false` |

가방 리스트에 차례로 적용해 봅니다. 리스트를 출력하는 일은 반복되므로 리스트를 매개변수로 받는 메서드 `PrintBag`으로 만들었습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void PrintBag(List<string> bag)
    {
        for (int i = 0; i < bag.Count; i++)
        {
            Console.Write($"[{i}]{bag[i]} ");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        List<string> bag = new List<string>();
        bag.Add("검");
        bag.Add("방패");
        bag.Add("열쇠");
        PrintBag(bag);

        bag.Insert(0, "포션");
        PrintBag(bag);

        bag.RemoveAt(2);
        PrintBag(bag);

        Console.WriteLine($"방패가 있나? {bag.Contains("방패")}");
        Console.WriteLine($"열쇠가 있나? {bag.Contains("열쇠")}");

        foreach (string item in bag)
        {
            Console.WriteLine($"가방: {item}");
        }
    }
}
```

**실행 결과**

```text
[0]검 [1]방패 [2]열쇠 
[0]포션 [1]검 [2]방패 [3]열쇠 
[0]포션 [1]검 [2]열쇠 
방패가 있나? False
열쇠가 있나? True
가방: 포션
가방: 검
가방: 열쇠
```

- `Insert(0, "포션")` 뒤에 `검`은 0번에서 1번으로, `열쇠`는 2번에서 3번으로 밀렸습니다. 같은 요소라도 인덱스가 바뀝니다.
- `RemoveAt(2)`는 그때 2번에 있던 `방패`를 뺐습니다. 3번이던 `열쇠`가 2번으로 당겨졌습니다.
- `Contains`는 `bool`을 돌려주므로 출력하면 `False`, `True`로 나옵니다.
- `foreach`는 0번부터 차례로 요소를 꺼냅니다.

```text
처음              [0]검   [1]방패  [2]열쇠
                    ↘       ↘        ↘
Insert(0, "포션")  [0]포션 [1]검    [2]방패  [3]열쇠
                                     ✕         ↙
RemoveAt(2)        [0]포션 [1]검    [2]열쇠
```

중간에 넣거나 빼면 뒤쪽 요소가 모두 한 칸씩 움직입니다. 그래서 `RemoveAt`을 부른 뒤에는 이전에 기억해 둔 인덱스가 다른 요소를 가리킬 수 있습니다. 값을 직접 찾아 지우는 `Remove`, 반복하면서 지우는 방법 같은 `List<T>`의 나머지 기능과 `Queue`, `Stack`, `Dictionary`, `HashSet`은 Chapter 20에서 다룹니다.

### 18-13 객체를 담는 리스트

`T` 자리에는 내가 만든 클래스도 들어갑니다. `List<Monster>`는 `Monster` 객체를 담는 리스트입니다. 전투에 나온 몬스터를 리스트에 담고, 쓰러진 몬스터를 빼 봅니다.

```csharp
using System;
using System.Collections.Generic;

class Monster
{
    public string Name { get; set; }
    public int Hp { get; set; }

    public Monster(string name, int hp)
    {
        Name = name;
        Hp = hp;
    }

    public void TakeDamage(int damage)
    {
        Hp = Hp - damage;
        if (Hp < 0)
        {
            Hp = 0;
        }
    }
}

class Program
{
    static void Spawn(List<Monster> monsters, string name, int hp)
    {
        monsters.Add(new Monster(name, hp));
    }

    static void PrintMonsters(List<Monster> monsters)
    {
        Console.WriteLine($"몬스터 {monsters.Count}마리");
        foreach (Monster m in monsters)
        {
            Console.WriteLine($"  {m.Name} HP {m.Hp}");
        }
    }

    static void Main()
    {
        List<Monster> monsters = new List<Monster>();
        Spawn(monsters, "슬라임", 30);
        Spawn(monsters, "고블린", 50);
        Spawn(monsters, "오크", 120);
        PrintMonsters(monsters);

        monsters[1].TakeDamage(60);
        Console.WriteLine($"{monsters[1].Name}에게 60 피해");

        int deadIndex = -1;
        for (int i = 0; i < monsters.Count; i++)
        {
            if (monsters[i].Hp == 0)
            {
                deadIndex = i;
                break;
            }
        }

        if (deadIndex != -1)
        {
            Console.WriteLine($"{monsters[deadIndex].Name} 쓰러짐");
            monsters.RemoveAt(deadIndex);
        }
        PrintMonsters(monsters);
    }
}
```

**실행 결과**

```text
몬스터 3마리
  슬라임 HP 30
  고블린 HP 50
  오크 HP 120
고블린에게 60 피해
고블린 쓰러짐
몬스터 2마리
  슬라임 HP 30
  오크 HP 120
```

- `Spawn`은 받은 리스트에 몬스터를 `Add`합니다. 메서드 안에서 넣었는데 `Main`의 리스트에 세 마리가 들어 있습니다. 리스트는 클래스의 객체이므로 매개변수 `monsters`와 `Main`의 `monsters`가 같은 리스트를 가리킵니다. Chapter 08에서 배열을 메서드에 넘겼을 때와 같습니다.
- `monsters[1]`은 1번 칸에 든 `Monster` 객체입니다. 그래서 `monsters[1].TakeDamage(60)`처럼 바로 메서드를 부르고 `monsters[1].Name`을 읽을 수 있습니다.
- `for`로 `Hp`가 0인 몬스터의 인덱스를 찾은 다음 `RemoveAt`으로 뺐습니다. 고블린이 빠지고 두 마리가 남았습니다.

`deadIndex`를 `-1`로 시작한 것은 "아직 못 찾음"을 나타내기 위해서입니다. 인덱스는 0 이상이므로 -1은 실제 인덱스와 헷갈리지 않습니다. 조건에 맞는 요소를 더 짧게 찾고 지우는 방법은 Chapter 19에서 다룹니다.

### 18-14 배열과 `List<T>` 고르기

리스트가 배열보다 할 수 있는 일이 많지만, 언제나 리스트가 나은 것은 아닙니다. 개수가 처음부터 정해져 바뀌지 않는 데이터는 배열이 더 단순합니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        string[] days = { "월", "화", "수", "목", "금", "토", "일" };

        List<string> party = new List<string>();
        party.Add("Jinwoo");
        party.Add("Kim");
        party.RemoveAt(0);

        Console.WriteLine($"요일 {days.Length}개, 파티 {party.Count}명");
    }
}
```

**실행 결과**

```text
요일 7개, 파티 1명
```

요일은 언제나 7개이므로 배열로 만들고 `{ ... }`로 한 번에 초기화했습니다. 파티원은 들어오고 떠나므로 리스트로 만들고 `Add`, `RemoveAt`으로 바꿨습니다.

| 비교 | 배열 `T[]` | `List<T>` |
|---|---|---|
| 크기 | 만들 때 정해지고 고정 | 넣고 뺄 때마다 바뀜 |
| 개수 | `Length` | `Count` |
| 만들면서 값 넣기 | `{ 1, 2, 3 }` | `Add`로 하나씩, 만들면서 넣는 방법은 Chapter 20 |
| 중간에 넣기, 빼기 | 할 수 없음 | `Insert`, `RemoveAt` |
| 범위 밖 인덱스 | `IndexOutOfRangeException` | `ArgumentOutOfRangeException` |
| 2차원 | `int[,]` | 없음 |
| 어울리는 데이터 | 요일, 맵 타일, 능력치 표 | 몬스터 목록, 인벤토리, 파티 |

- 개수가 고정이거나 2차원 격자라면 배열을 씁니다.
- 실행 중에 개수가 바뀌면 리스트를 씁니다. 몇 개가 들어올지 모르는 입력을 모을 때도 리스트가 편합니다.

`List<T>`는 C#이 미리 만들어 둔 제네릭 클래스입니다. 18-5에서 `Box<int>`, `Box<string>`을 만들었듯이 `List<int>`, `List<string>`, `List<Monster>`가 같은 `List<T>` 하나에서 나옵니다. `List<int>`에 `scores.Add("Kim");`처럼 문자열을 넣으려고 하면 `error CS1503: 1 인수: 'string'에서 'int'(으)로 변환할 수 없습니다.` 빌드 오류가 납니다. `Box<int>`에 문자열을 넣을 때처럼 타입 검사가 그대로 이루어지는 것도 제네릭 덕분입니다.

## 연습문제

### 쉬움

#### 1. 마지막 요소

배열의 마지막 요소를 돌려주는 제네릭 메서드 `Last<T>(T[] items)`를 만들고, 정수 배열 `{ 80, 95, 70 }`과 문자열 배열 `{ "슬라임", "고블린", "오크" }`에 써서 결과를 출력하세요.

**입력 예**

없음

**출력 예**

```text
70
오크
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static T Last<T>(T[] items)
    {
        return items[items.Length - 1];
    }

    static void Main()
    {
        int[] scores = { 80, 95, 70 };
        string[] monsters = { "슬라임", "고블린", "오크" };

        Console.WriteLine(Last(scores));
        Console.WriteLine(Last(monsters));
    }
}
```

- 마지막 인덱스는 `Length - 1`입니다.
- 반환형이 `T`이므로 정수 배열에서는 `int`, 문자열 배열에서는 `string`이 나옵니다.

</details>

#### 2. 작은 값

두 값 가운데 작은 값을 돌려주는 제네릭 메서드 `Min<T>`를 만드세요. `Min(3, 7)`, `Min(2.5, 1.5)`, `Min("banana", "apple")`의 결과를 출력합니다.

**입력 예**

없음

**출력 예**

```text
3
1.5
apple
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static T Min<T>(T a, T b) where T : IComparable<T>
    {
        if (a.CompareTo(b) < 0)
        {
            return a;
        }
        return b;
    }

    static void Main()
    {
        Console.WriteLine(Min(3, 7));
        Console.WriteLine(Min(2.5, 1.5));
        Console.WriteLine(Min("banana", "apple"));
    }
}
```

- `T`끼리 `<`로 비교할 수 없으므로 `where T : IComparable<T>`를 붙이고 `CompareTo`를 씁니다.
- `a.CompareTo(b) < 0`은 `a`가 `b`보다 작다는 뜻입니다.

</details>

#### 3. 이름과 값의 짝

`Key`, `Value` 프로퍼티와 `키: 값`을 출력하는 `Print()` 메서드를 가진 제네릭 클래스 `Pair<TKey, TValue>`를 만드세요. `("검", 300)`을 담은 `Pair<string, int>`와 `("명중률", 0.75)`를 담은 `Pair<string, double>`을 만들어 출력합니다.

**입력 예**

없음

**출력 예**

```text
검: 300
명중률: 0.75
```

<details><summary>정답</summary>

```csharp
using System;

class Pair<TKey, TValue>
{
    public TKey Key { get; set; }
    public TValue Value { get; set; }

    public Pair(TKey key, TValue value)
    {
        Key = key;
        Value = value;
    }

    public void Print()
    {
        Console.WriteLine($"{Key}: {Value}");
    }
}

class Program
{
    static void Main()
    {
        Pair<string, int> sword = new Pair<string, int>("검", 300);
        Pair<string, double> hitRate = new Pair<string, double>("명중률", 0.75);

        sword.Print();
        hitRate.Print();
    }
}
```

- 클래스는 하나지만 `TValue`가 `int`인 객체와 `double`인 객체를 만들었습니다.
- 제네릭 클래스는 `new Pair<string, int>(...)`처럼 타입 인자를 직접 적습니다.

</details>

#### 4. 점수 모으기

점수 세 개를 한 줄에 하나씩 입력받아 `List<int>`에 `Add`하세요. 그다음 리스트의 개수, `foreach`로 구한 합계, 첫 점수를 출력합니다.

**입력 예**

```text
80
95
70
```

**출력 예**

```text
개수: 3
합계: 245
첫 점수: 80
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> scores = new List<int>();

        for (int i = 0; i < 3; i++)
        {
            string line = Console.ReadLine();
            scores.Add(int.Parse(line));
        }

        int sum = 0;
        foreach (int score in scores)
        {
            sum += score;
        }

        Console.WriteLine($"개수: {scores.Count}");
        Console.WriteLine($"합계: {sum}");
        Console.WriteLine($"첫 점수: {scores[0]}");
    }
}
```

- 빈 리스트에서 시작해 입력할 때마다 `Add`로 하나씩 붙입니다.
- 개수는 `Count`, 첫 요소는 `scores[0]`입니다.

</details>

#### 5. 가방 정리

빈 `List<string>`에 `"검"`, `"방패"`를 차례로 `Add`하세요. 그다음 아래 순서로 리스트를 바꾸고 출력합니다.

1. 맨 앞에 `"포션"`을 끼워 넣고 세 요소를 한 줄에 출력합니다.
2. 1번 인덱스의 요소를 빼고 남은 두 요소를 한 줄에 출력합니다.
3. `"검"`이 들어 있는지 출력합니다.
4. 요소 개수를 출력합니다.

**입력 예**

없음

**출력 예**

```text
포션 검 방패
포션 방패
False
2
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<string> bag = new List<string>();
        bag.Add("검");
        bag.Add("방패");

        bag.Insert(0, "포션");
        Console.WriteLine($"{bag[0]} {bag[1]} {bag[2]}");

        bag.RemoveAt(1);
        Console.WriteLine($"{bag[0]} {bag[1]}");

        Console.WriteLine(bag.Contains("검"));
        Console.WriteLine(bag.Count);
    }
}
```

- `Insert(0, "포션")` 뒤에 `검`은 1번, `방패`는 2번으로 밀립니다.
- 그래서 `RemoveAt(1)`이 빼는 요소는 `검`입니다. `Contains("검")`은 `False`가 됩니다.

</details>

### 보통

#### 6. 제네릭 위치 찾기

배열에서 `target`과 같은 요소의 인덱스를 돌려주고, 없으면 `-1`을 돌려주는 제네릭 메서드 `IndexOf<T>(T[] items, T target)`을 만드세요. `==` 대신 `CompareTo`로 같은지 검사합니다. 정수 배열 `{ 80, 95, 70 }`에서 `70`을, 문자열 배열 `{ "슬라임", "고블린", "오크" }`에서 `"고블린"`과 `"드래곤"`을 찾습니다.

**입력 예**

없음

**출력 예**

```text
2
1
-1
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int IndexOf<T>(T[] items, T target) where T : IComparable<T>
    {
        for (int i = 0; i < items.Length; i++)
        {
            if (items[i].CompareTo(target) == 0)
            {
                return i;
            }
        }
        return -1;
    }

    static void Main()
    {
        int[] scores = { 80, 95, 70 };
        string[] monsters = { "슬라임", "고블린", "오크" };

        Console.WriteLine(IndexOf(scores, 70));
        Console.WriteLine(IndexOf(monsters, "고블린"));
        Console.WriteLine(IndexOf(monsters, "드래곤"));
    }
}
```

- `CompareTo`가 0이면 같은 값입니다. 찾자마자 `return i;`로 끝냅니다.
- 반복이 끝날 때까지 못 찾으면 실제 인덱스가 될 수 없는 `-1`을 돌려줍니다.
- 반환형은 인덱스이므로 `T`가 아니라 `int`입니다.

</details>

#### 7. 가격순 상점 목록

`Name`, `Price`를 가진 `Item` 클래스가 `IComparable<Item>`을 구현해 가격으로 비교되게 만드세요. 아이템 네 개 `검 300`, `포션 50`, `방패 200`, `열쇠 10`을 배열에 담아 `Array.Sort`로 정렬한 뒤 출력합니다.

**입력 예**

없음

**출력 예**

```text
열쇠 10골드
포션 50골드
방패 200골드
검 300골드
```

<details><summary>정답</summary>

```csharp
using System;

class Item : IComparable<Item>
{
    public string Name { get; set; }
    public int Price { get; set; }

    public Item(string name, int price)
    {
        Name = name;
        Price = price;
    }

    public int CompareTo(Item other)
    {
        return Price.CompareTo(other.Price);
    }
}

class Program
{
    static void Main()
    {
        Item[] shop =
        {
            new Item("검", 300),
            new Item("포션", 50),
            new Item("방패", 200),
            new Item("열쇠", 10)
        };

        Array.Sort(shop);
        foreach (Item item in shop)
        {
            Console.WriteLine($"{item.Name} {item.Price}골드");
        }
    }
}
```

- `Price.CompareTo(other.Price)`가 비교 기준입니다. `Array.Sort`가 이 결과로 싼 아이템부터 늘어놓습니다.
- 빌드하면 18-9와 같은 CS8767 경고가 나오지만 실행에는 문제가 없습니다.

</details>

#### 8. 피해 기록

공격 피해량을 한 줄에 하나씩 입력받다가 `0`이 들어오면 멈추세요. 입력받은 피해량은 `List<int>`에 모읍니다. 그다음 공격 횟수, 총 피해, 최대 피해를 출력합니다. 처음부터 `0`이 들어오면 `입력 없음`을 출력합니다.

**입력 예**

```text
30
50
20
0
```

**출력 예**

```text
공격 횟수: 3
총 피해: 100
최대 피해: 50
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        List<int> damages = new List<int>();

        while (true)
        {
            string line = Console.ReadLine();
            int damage = int.Parse(line);
            if (damage == 0)
            {
                break;
            }
            damages.Add(damage);
        }

        if (damages.Count == 0)
        {
            Console.WriteLine("입력 없음");
            return;
        }

        int sum = 0;
        int max = damages[0];
        foreach (int d in damages)
        {
            sum += d;
            if (d > max)
            {
                max = d;
            }
        }

        Console.WriteLine($"공격 횟수: {damages.Count}");
        Console.WriteLine($"총 피해: {sum}");
        Console.WriteLine($"최대 피해: {max}");
    }
}
```

- 몇 개가 들어올지 모르므로 배열 대신 리스트에 모읍니다. 끝을 알리는 `0`은 `Add`하기 전에 검사해서 넣지 않습니다.
- 최댓값은 첫 요소로 시작해야 하므로, 리스트가 비었는지 먼저 확인합니다. 빈 리스트의 `damages[0]`은 `ArgumentOutOfRangeException`입니다.

</details>

### 어려움

#### 9. 대기 순번

식당 대기 줄을 `List<string>`으로 만드세요. 명령을 한 줄씩 입력받아 `끝`이 들어올 때까지 처리합니다.

- `일반 이름`: 이름을 줄 맨 뒤에 세웁니다.
- `VIP 이름`: 이름을 줄 맨 앞에 세웁니다.
- `입장`: 맨 앞 사람을 `입장: 이름`으로 출력하고 줄에서 뺍니다. 줄이 비었으면 `입장할 사람 없음`을 출력합니다.

명령을 하나 처리할 때마다 `대기: 이름, 이름`처럼 줄 전체를 출력하고, 줄이 비었으면 `대기: 없음`을 출력합니다. 이름은 Chapter 07의 `Split(' ')`으로 명령과 나누고, 줄 출력에는 `string.Join(", ", 리스트)`를 씁니다. `string.Join`은 배열처럼 리스트도 받습니다.

**입력 예**

```text
일반 Kim
일반 Lee
VIP Park
입장
일반 Choi
입장
입장
입장
입장
끝
```

**출력 예**

```text
대기: Kim
대기: Kim, Lee
대기: Park, Kim, Lee
입장: Park
대기: Kim, Lee
대기: Kim, Lee, Choi
입장: Kim
대기: Lee, Choi
입장: Lee
대기: Choi
입장: Choi
대기: 없음
입장할 사람 없음
대기: 없음
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void PrintLine(List<string> line)
    {
        if (line.Count == 0)
        {
            Console.WriteLine("대기: 없음");
        }
        else
        {
            Console.WriteLine($"대기: {string.Join(", ", line)}");
        }
    }

    static void Main()
    {
        List<string> line = new List<string>();

        while (true)
        {
            string command = Console.ReadLine();
            if (command == "끝")
            {
                break;
            }

            string[] parts = command.Split(' ');
            switch (parts[0])
            {
                case "일반":
                    line.Add(parts[1]);
                    break;
                case "VIP":
                    line.Insert(0, parts[1]);
                    break;
                case "입장":
                    if (line.Count == 0)
                    {
                        Console.WriteLine("입장할 사람 없음");
                    }
                    else
                    {
                        Console.WriteLine($"입장: {line[0]}");
                        line.RemoveAt(0);
                    }
                    break;
                default:
                    Console.WriteLine("알 수 없는 명령");
                    break;
            }
            PrintLine(line);
        }
    }
}
```

- 뒤에 세우기는 `Add`, 앞에 세우기는 `Insert(0, ...)`, 맨 앞 사람 보내기는 `RemoveAt(0)`입니다.
- `입장`은 빼기 전에 `line[0]`을 먼저 출력합니다. 빼고 나면 0번에는 다음 사람이 와 있습니다.
- 빈 줄에서 `line[0]`을 읽으면 예외가 나므로 `Count == 0`을 먼저 검사합니다.

</details>

#### 10. 제네릭 인벤토리

아이템만 담을 수 있는 제네릭 클래스 `Inventory<T>`를 만드세요.

- `Item`은 `Name`, `Price`를 갖고, `Weapon`은 `Item`을 상속하며 `Atk`를 더 갖습니다.
- `Inventory<T>`는 `where T : Item` 제약을 두고, 안에 `List<T>`와 최대 칸 수 `capacity`를 가집니다. 칸 수는 생성자로 받습니다.
- `Add(T item)`: 가득 찼으면 `가득 참: 이름 추가 실패`, 아니면 넣고 `추가: 이름`을 출력합니다.
- `RemoveAt(int index)`: `버림: 이름`을 출력하고 뺍니다.
- `FindMostExpensive()`: 가장 비싼 아이템을 `T`로 돌려줍니다. 인벤토리가 비어 있지 않을 때만 부릅니다.

`Main`에서는 2칸짜리 `Inventory<Weapon>`에 `나무 검 50 5`, `철 검 300 15`, `단검 120 8`을 차례로 넣고, 가장 비싼 무기의 이름과 공격력을 출력합니다. 그다음 1번 칸을 버리고 단검을 다시 넣은 뒤, 가장 비싼 무기를 다시 출력합니다.

**입력 예**

없음

**출력 예**

```text
추가: 나무 검
추가: 철 검
가득 참: 단검 추가 실패
가장 비싼 무기: 철 검, 공격력 15
버림: 철 검
추가: 단검
가장 비싼 무기: 단검, 공격력 8
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Item
{
    public string Name { get; set; }
    public int Price { get; set; }

    public Item(string name, int price)
    {
        Name = name;
        Price = price;
    }
}

class Weapon : Item
{
    public int Atk { get; set; }

    public Weapon(string name, int price, int atk) : base(name, price)
    {
        Atk = atk;
    }
}

class Inventory<T> where T : Item
{
    private List<T> items = new List<T>();
    private int capacity;

    public Inventory(int capacity)
    {
        this.capacity = capacity;
    }

    public void Add(T item)
    {
        if (items.Count >= capacity)
        {
            Console.WriteLine($"가득 참: {item.Name} 추가 실패");
            return;
        }
        items.Add(item);
        Console.WriteLine($"추가: {item.Name}");
    }

    public void RemoveAt(int index)
    {
        Console.WriteLine($"버림: {items[index].Name}");
        items.RemoveAt(index);
    }

    public T FindMostExpensive()
    {
        T best = items[0];
        foreach (T item in items)
        {
            if (item.Price > best.Price)
            {
                best = item;
            }
        }
        return best;
    }
}

class Program
{
    static void Main()
    {
        Inventory<Weapon> weapons = new Inventory<Weapon>(2);
        weapons.Add(new Weapon("나무 검", 50, 5));
        weapons.Add(new Weapon("철 검", 300, 15));
        weapons.Add(new Weapon("단검", 120, 8));

        Weapon best = weapons.FindMostExpensive();
        Console.WriteLine($"가장 비싼 무기: {best.Name}, 공격력 {best.Atk}");

        weapons.RemoveAt(1);
        weapons.Add(new Weapon("단검", 120, 8));

        best = weapons.FindMostExpensive();
        Console.WriteLine($"가장 비싼 무기: {best.Name}, 공격력 {best.Atk}");
    }
}
```

- `where T : Item` 덕분에 `Inventory<T>` 안에서 `item.Name`, `item.Price`를 쓸 수 있습니다.
- 칸 수 검사는 `items.Count >= capacity`입니다. 리스트는 얼마든지 늘어나므로 최대 칸 수는 클래스가 직접 지킵니다.
- `FindMostExpensive`의 반환형이 `T`라서 `Inventory<Weapon>`에서는 `Weapon`이 나옵니다. 캐스트 없이 `best.Atk`를 읽을 수 있는 이유입니다.

</details>

---

[<< 이전 문서](./17-file-io.md) / [다음 문서 >>](./19-lambda.md)

[상위 문서로 돌아가기](./README.md)
