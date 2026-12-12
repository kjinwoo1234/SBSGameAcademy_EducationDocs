# Chapter 29 테스트/디버깅 기초

## 학습 목표

- 재현, 관찰, 가설, 수정, 검증 순서로 버그를 찾을 수 있다.
- 버그가 나는 입력을 입력 / 기대 / 실제 세 줄로 기록하고, 가장 작은 입력으로 줄일 수 있다.
- 예외 메시지와 로그로 문제가 생긴 위치를 좁힐 수 있다.
- Visual Studio 디버거로 중단점을 걸고 한 줄씩 실행하며 지역 창과 조사식 창으로 값을 볼 수 있다.
- 조건부 중단점과 호출 스택 창을 쓸 수 있다.
- `Debug.Assert`와 직접 만든 테스트 메서드로 메서드를 검증할 수 있다.
- 정상, 경계값, 잘못된 값으로 테스트 케이스를 고를 수 있다.
- 고친 버그의 케이스를 테스트에 더해 회귀를 막을 수 있다.
- 계산과 콘솔 입출력을 나눠 테스트하기 쉬운 코드로 바꿀 수 있다.

## 본문

### 29-1 버그와 디버깅 절차

프로그램이 빌드도 되고 실행도 되는데 결과가 틀릴 때가 있습니다. 이렇게 프로그램이 의도와 다르게 동작하게 만드는 코드의 잘못을 **버그**라고 하고, 버그의 원인을 찾아 고치는 일을 **디버깅**이라고 합니다.

빌드 오류는 컴파일러가 줄 번호까지 알려 줍니다. 버그는 그렇지 않습니다. 컴파일러가 보기에는 문법이 맞는 코드이므로 아무 말도 하지 않습니다. 틀린 결과를 보고 원인이 있는 줄을 직접 찾아가야 합니다. 이때 코드를 이곳저곳 바꿔 보며 운에 맡기면 시간이 오래 걸리고, 고쳤다고 생각한 곳에서 새 버그가 생기기도 합니다. 그래서 디버깅은 다음 다섯 단계로 합니다.

| 단계 | 하는 일 | 결과물 |
|---|---|---|
| 1. 재현 | 버그가 매번 나는 입력을 찾습니다. | 입력 / 기대 / 실제 기록 |
| 2. 관찰 | 예외 메시지, 로그, 디버거로 실행 중의 값을 봅니다. | 값이 처음 틀어지는 줄 |
| 3. 가설 | 관찰한 사실로 원인 하나를 정합니다. | "이 조건이 틀렸다" 한 문장 |
| 4. 수정 | 가설에 맞는 곳 한 군데만 고칩니다. | 바뀐 한두 줄 |
| 5. 검증 | 1단계에서 기록한 입력으로 다시 실행합니다. | 기대와 같은 실제 |

순서가 중요합니다. 재현이 안 되면 고쳤는지 확인할 방법이 없습니다. 관찰 없이 세운 가설은 짐작일 뿐입니다. 한 번에 여러 곳을 고치면 어느 수정이 효과가 있었는지 알 수 없습니다.

다음 프로그램에는 버그가 두 개 들어 있습니다. 디버거 실습도 이 프로그램으로 합니다.

- `GetLevel(int exp)`는 경험치로 레벨을 계산합니다. 레벨 1에서 시작하고 경험치 100마다 레벨이 하나 오릅니다. 경험치 0\~99는 레벨 1, 100\~199는 레벨 2, 300\~399는 레벨 4입니다.
- `Shop.Buy(int number, int gold, List<string> items)`는 상점 메뉴 번호로 아이템을 삽니다. 메뉴 번호는 1번 포션, 2번 검, 3번 방패처럼 1부터 셉니다. 골드가 가격 이상이면 사서 가방(`items`)에 넣고 남은 골드를 돌려주고, 모자라면 골드를 그대로 돌려줍니다.

```csharp
using System;
using System.Collections.Generic;

class Shop
{
    private string[] names = { "포션", "검", "방패" };
    private int[] prices = { 30, 120, 80 };

    public int Buy(int number, int gold, List<string> items)
    {
        int index = number;
        if (gold < prices[index])
        {
            Console.WriteLine($"{names[index]}: 골드가 부족합니다.");
            return gold;
        }
        items.Add(names[index]);
        Console.WriteLine($"{names[index]} 구입, 남은 골드 {gold - prices[index]}");
        return gold - prices[index];
    }
}

class Program
{
    static int GetLevel(int exp)
    {
        int level = 1;
        int need = 100;
        while (exp > need)
        {
            level++;
            need += 100;
        }
        return level;
    }

    static void Main()
    {
        Console.WriteLine($"경험치 50: 레벨 {GetLevel(50)}");
        Console.WriteLine($"경험치 250: 레벨 {GetLevel(250)}");
        Console.WriteLine($"경험치 300: 레벨 {GetLevel(300)}");

        Shop shop = new Shop();
        List<string> items = new List<string>();
        int gold = 100;
        gold = shop.Buy(1, gold, items);
        gold = shop.Buy(3, gold, items);
        Console.WriteLine($"가방 {items.Count}개, 골드 {gold}");
    }
}
```

**실행 결과**

```text
경험치 50: 레벨 1
경험치 250: 레벨 3
경험치 300: 레벨 3
검: 골드가 부족합니다.
Unhandled exception. System.IndexOutOfRangeException: Index was outside the bounds of the array.
   at Shop.Buy(Int32 number, Int32 gold, List`1 items) in ...\Program.cs:line 12
   at Program.Main() in ...\Program.cs:line 47
```

`GetLevel`은 `need`에 다음 레벨까지 필요한 경험치를 두고, 경험치가 그보다 많으면 레벨을 올리고 `need`를 100 늘립니다. 출력에서 기대와 다른 곳은 세 군데입니다.

| 줄 | 기대 | 실제 |
|---|---|---|
| 경험치 300 | `레벨 4` | `레벨 3` |
| 1번 구입 | `포션 구입, 남은 골드 70` | `검: 골드가 부족합니다.` |
| 3번 구입 | `방패: 골드가 부족합니다.` | `IndexOutOfRangeException`으로 프로그램이 멈춤 |

- 경험치 50과 250은 맞게 나옵니다. 몇 개의 값이 맞는다고 코드가 맞는 것은 아닙니다.
- 1번을 샀는데 검이 나왔습니다. 2번 상품이 나온 것입니다.
- 마지막 줄 `가방 ...`은 출력되지 않았습니다. 예외로 프로그램이 중간에 끝났기 때문입니다.

### 29-2 재현하기

**재현**은 버그가 나는 상황을 다시 만들어 내는 일입니다. "가끔 레벨이 이상하다"는 말로는 고칠 수 없습니다. 어떤 입력에서 무엇을 기대했고 실제로 무엇이 나왔는지 세 줄로 적어 둡니다. 이 세 줄을 **재현 기록**이라고 부르겠습니다.

```text
입력: GetLevel(300)
기대: 4
실제: 3
```

재현 기록을 적을 때 지킬 점은 다음과 같습니다.

- 입력은 다른 사람이 그대로 따라 할 수 있게 정확한 값으로 적습니다. "300쯤"이 아니라 `300`입니다.
- 기대는 규칙에서 계산한 값입니다. 경험치 300\~399는 레벨 4라는 규칙에서 4가 나옵니다.
- 실제는 화면에 나온 값을 그대로 옮깁니다. 예외가 났다면 예외 타입과 메시지를 적습니다.

처음 받은 버그 보고는 대개 큽니다. "30분 동안 사냥하고 경험치 300을 모았는데 레벨이 3이다" 같은 식입니다. 이것을 그대로 재현하려면 30분이 걸립니다. 그래서 버그가 사라지지 않는 범위에서 입력을 최대한 줄입니다. 사냥 전체가 아니라 `GetLevel(300)` 한 번의 호출로 줄이면 실행 한 번에 1초도 걸리지 않습니다.

입력을 줄였다면 주변 값을 함께 넣어 보며 어떤 입력에서 틀리는지 모양을 봅니다. 다음 프로그램은 기대값을 직접 적은 배열과 실제 결과를 나란히 출력합니다.

```csharp
using System;

class Program
{
    static int GetLevel(int exp)
    {
        int level = 1;
        int need = 100;
        while (exp > need)
        {
            level++;
            need += 100;
        }
        return level;
    }

    static void Main()
    {
        int[] exps = { 99, 100, 101, 199, 200, 201, 299, 300, 301 };
        int[] expected = { 1, 2, 2, 2, 3, 3, 3, 4, 4 };

        for (int i = 0; i < exps.Length; i++)
        {
            int actual = GetLevel(exps[i]);
            string mark = actual == expected[i] ? "" : "  <- 다름";
            Console.WriteLine($"입력 {exps[i]}, 기대 {expected[i]}, 실제 {actual}{mark}");
        }
    }
}
```

**실행 결과**

```text
입력 99, 기대 1, 실제 1
입력 100, 기대 2, 실제 1  <- 다름
입력 101, 기대 2, 실제 2
입력 199, 기대 2, 실제 2
입력 200, 기대 3, 실제 2  <- 다름
입력 201, 기대 3, 실제 3
입력 299, 기대 3, 실제 3
입력 300, 기대 4, 실제 3  <- 다름
입력 301, 기대 4, 실제 4
```

- 99, 101, 299, 301처럼 100의 배수가 아닌 값은 모두 맞습니다.
- 100, 200, 300처럼 정확히 100의 배수인 값에서만 레벨이 하나 모자랍니다.
- 그러니 문제는 "경험치가 레벨업에 필요한 값과 정확히 같을 때"에 있습니다. 아직 원인을 확정한 것은 아니지만 어디를 볼지는 정해졌습니다.

상점 버그도 같은 방법으로 기록합니다.

```text
입력: 골드 100으로 Buy(1)
기대: 포션 구입, 남은 골드 70
실제: 검: 골드가 부족합니다.

입력: Buy(3)
기대: 방패를 사거나 골드가 부족하다는 메시지
실제: IndexOutOfRangeException
```

### 29-3 예외 메시지에서 시작하기

버그가 예외를 일으키면 관찰이 훨씬 쉽습니다. 예외 메시지가 무엇이 잘못됐고 어느 줄에서 생겼는지 알려 주기 때문입니다. 읽는 방법은 Chapter 16의 16-2와 같습니다. 예외 타입, 메시지, 처음 나오는 우리 코드의 `at` 줄을 차례로 읽습니다.

29-1의 실행 결과 마지막 세 줄이 예외 메시지입니다.

```text
Unhandled exception. System.IndexOutOfRangeException: Index was outside the bounds of the array.
   at Shop.Buy(Int32 number, Int32 gold, List`1 items) in ...\Program.cs:line 12
   at Program.Main() in ...\Program.cs:line 47
```

| 읽을 곳 | 내용 | 알게 된 것 |
|---|---|---|
| 예외 타입 | `System.IndexOutOfRangeException` | 배열의 범위 밖 인덱스를 썼습니다. |
| 메시지 | `Index was outside the bounds of the array.` | 같은 뜻입니다. 인덱스가 배열 범위를 벗어났습니다. |
| 첫 `at` 줄 | `Shop.Buy(...)`, `line 12` | 12번 줄 `if (gold < prices[index])`에서 났습니다. |
| 다음 `at` 줄 | `Program.Main()`, `line 47` | 47번 줄 `gold = shop.Buy(3, gold, items);`가 불렀습니다. |

- ``List`1``은 `List<string>`이 출력에서 보이는 모양입니다. `Int32`는 `int`입니다.
- 12번 줄에서 배열은 `prices` 하나뿐입니다. 그러므로 `index`가 `prices`의 범위 0\~2를 벗어났다는 뜻입니다.
- `index`는 11번 줄에서 `number`를 그대로 받았고, `number`는 47번 줄에서 넘긴 3입니다. 인덱스 3은 길이 3인 배열에 없습니다.
- 46번 줄의 `Buy(1)`은 예외 없이 검을 골랐습니다. 같은 11번 줄이 1번에서는 틀린 상품을, 3번에서는 예외를 만든 것입니다.

예외가 난 줄은 대개 증상이 드러난 곳이고, 잘못된 값이 만들어진 곳은 그보다 앞일 수 있습니다. 여기서도 예외는 12번 줄에서 났지만 잘못된 값은 11번 줄에서 만들어졌습니다. 그래서 예외가 난 줄에 들어간 값을 하나씩 거꾸로 따라가며 처음 틀어진 곳을 찾습니다.

### 29-4 로그로 관찰하기

`GetLevel(300)`은 예외 없이 틀린 값을 돌려줍니다. 예외 메시지가 없으니 실행 중의 값을 직접 봐야 합니다. 가장 간단한 방법은 `Console.WriteLine`으로 중간 값을 출력하는 것입니다. 이렇게 프로그램의 진행 상황을 남기는 출력을 **로그**라고 합니다.

로그는 아무 데나 넣지 않고 다음 세 곳에 넣습니다.

| 위치 | 남기는 것 | 알 수 있는 것 |
|---|---|---|
| 입력 | 메서드가 받은 매개변수 | 잘못된 값이 들어왔는지 |
| 분기 | 조건식의 값, 반복이 몇 번 돌았는지 | 어느 길로 갔는지 |
| 결과 | 돌려줄 값 | 계산이 어디서 틀어졌는지 |

로그 앞에는 `[DEBUG]`를 붙입니다. 원래 출력과 구별되고, 나중에 지울 때 `[DEBUG]`로 검색하면 빠짐없이 찾을 수 있습니다.

```csharp
using System;

class Program
{
    static int GetLevel(int exp)
    {
        Console.WriteLine($"[DEBUG] GetLevel 입력: exp={exp}");
        int level = 1;
        int need = 100;
        while (exp > need)
        {
            level++;
            need += 100;
            Console.WriteLine($"[DEBUG] 반복 안: level={level}, need={need}");
        }
        Console.WriteLine($"[DEBUG] 반복 끝: exp={exp}, need={need}, exp > need는 {exp > need}");
        Console.WriteLine($"[DEBUG] GetLevel 결과: {level}");
        return level;
    }

    static void Main()
    {
        Console.WriteLine($"경험치 300: 레벨 {GetLevel(300)}");
    }
}
```

**실행 결과**

```text
[DEBUG] GetLevel 입력: exp=300
[DEBUG] 반복 안: level=2, need=200
[DEBUG] 반복 안: level=3, need=300
[DEBUG] 반복 끝: exp=300, need=300, exp > need는 False
[DEBUG] GetLevel 결과: 3
경험치 300: 레벨 3
```

- 입력은 `exp=300`으로 맞게 들어왔습니다. 잘못된 값이 들어온 것은 아닙니다.
- 반복은 두 번 돌았고, 끝났을 때 `need`가 300입니다. 경험치 300이면 레벨 4 구간에 들어섰으므로 한 번 더 돌아야 합니다.
- 반복이 멈춘 이유가 마지막 로그에 있습니다. `exp > need`가 `300 > 300`이라 `False`입니다.
- 로그가 `GetLevel`의 결과를 출력하는 줄보다 먼저 나왔습니다. `$"..."` 안의 `GetLevel(300)`이 먼저 계산되고, 그 뒤에 `Console.WriteLine`이 완성된 문자열을 출력하기 때문입니다.

로그를 쓸 때 주의할 점이 있습니다.

- 로그가 너무 많으면 답이 묻힙니다. `GetLevel(9999)`에 반복 안 로그를 남기면 100줄이 출력되고, 필요한 마지막 줄은 맨 아래에 숨습니다. 반복 안의 로그는 반복이 적은 입력으로 재현할 때만 씁니다.
- 로그 자체가 틀릴 수 있습니다. 변수 이름을 잘못 적으면 엉뚱한 값을 보고 엉뚱한 결론을 내립니다. 로그에는 `exp={exp}`처럼 이름과 값을 함께 적습니다.
- 원인을 찾았으면 `[DEBUG]` 로그는 모두 지웁니다. 남겨 두면 실제 사용자에게 보이는 출력이 지저분해집니다.

로그는 코드를 고치고 다시 빌드해야 볼 수 있습니다. 실행을 멈추고 그 자리에서 아무 값이나 볼 수 있는 도구가 디버거입니다.

### 29-5 중단점과 디버그 실행

**디버거**는 실행 중인 프로그램을 원하는 곳에서 멈추고, 그 순간의 변수 값을 보여 주는 도구입니다. Visual Studio에 들어 있으므로 따로 설치할 것은 없습니다. 디버거가 멈출 줄에 붙이는 표시를 **중단점**이라고 합니다.

지금까지는 `Ctrl + F5`(디버그하지 않고 시작)로 실행했습니다. 이 방법은 디버거 없이 실행하므로 중단점이 있어도 멈추지 않습니다. 디버거와 함께 실행하려면 `F5`(디버깅 시작)를 씁니다.

| 실행 방법 | 단축키 | 메뉴 | 중단점 |
|---|---|---|---|
| 디버그하지 않고 시작 | `Ctrl + F5` | 디버그 > 디버깅하지 않고 시작 | 무시합니다. |
| 디버깅 시작 | `F5` | 디버그 > 디버깅 시작 | 그 줄에서 멈춥니다. |

29-1의 프로그램을 `Program.cs`에 그대로 입력하고 다음 순서로 따라 합니다. 줄 번호는 `using System;`을 1번 줄로 셉니다.

1. 41번 줄 `Console.WriteLine($"경험치 300: 레벨 {GetLevel(300)}");`을 찾습니다.
2. 41번 줄 번호 왼쪽의 회색 여백을 마우스로 클릭합니다. 여백에 빨간 점이 생기고 줄 배경이 붉게 바뀝니다. 이것이 중단점입니다. 41번 줄에 커서를 두고 `F9`를 눌러도 됩니다. 메뉴로는 디버그 > 중단점 설정/해제입니다.
3. `F5`를 누릅니다. 빌드가 끝나면 콘솔 창이 열리고, 콘솔에 `경험치 50: 레벨 1`과 `경험치 250: 레벨 3`이 출력된 뒤 프로그램이 멈춥니다.
4. Visual Studio 편집기를 봅니다. 41번 줄의 빨간 점 위에 노란 화살표가 있고 줄이 노랗게 칠해져 있습니다.
5. 위쪽 도구 모음에 디버그 도구 모음이 나타난 것을 확인합니다. 계속, 디버깅 중지, 다시 시작, 한 줄씩 실행 단추가 모여 있습니다.
6. `Shift + F5`(디버그 > 디버깅 중지)를 누릅니다. 프로그램이 끝나고 편집기가 원래 모습으로 돌아옵니다. 41번 줄 이후는 실행되지 않았으므로 콘솔에 세 번째 줄은 출력되지 않습니다.
7. 41번 줄의 빨간 점을 다시 클릭하거나 `F9`를 누르면 중단점이 지워집니다.

노란 화살표가 가리키는 줄은 **다음에 실행할 줄**입니다. 이미 실행한 줄이 아닙니다. 그래서 41번 줄에서 멈춘 순간에는 `GetLevel(300)`이 아직 호출되지 않았고, 콘솔에도 두 줄만 있습니다.

| 표시 | 위치 | 뜻 |
|---|---|---|
| 빨간 점 | 줄 번호 왼쪽 여백 | 중단점. `F5`로 실행하면 이 줄을 실행하기 직전에 멈춥니다. |
| 노란 화살표 | 빨간 점 위나 여백 | 다음에 실행할 줄 |
| 디버그 도구 모음 | 메뉴 아래 | 디버깅 중에만 보이는 실행 조절 단추 |

중단점은 한 프로그램에 여러 개 걸 수 있습니다. `F5`로 실행하면 실행 순서상 처음 만나는 중단점에서 멈춥니다. 중단점이 없는 프로그램을 `F5`로 실행하면 `Ctrl + F5`와 같이 끝까지 실행됩니다.

`F5`로 실행한 프로그램이 끝나면 콘솔 창에 프로그램이 끝났다는 문장과 아무 키나 눌러 창을 닫으라는 안내가 나옵니다. 아무 키나 누르면 창이 닫히고 Visual Studio가 디버그 모드를 끝냅니다.

### 29-6 한 줄씩 실행하기

멈춘 뒤에는 프로그램을 한 줄씩 실행하며 흐름을 따라갈 수 있습니다. 이것을 **단계 실행**이라고 합니다. 단축키는 네 개입니다.

| 단축키 | 메뉴 이름 | 하는 일 |
|---|---|---|
| `F10` | 프로시저 단위 실행 | 노란 줄을 실행하고 다음 줄에서 멈춥니다. 줄 안에 메서드 호출이 있어도 그 메서드를 통째로 실행합니다. |
| `F11` | 한 단계씩 코드 실행 | 노란 줄에 우리가 만든 메서드 호출이 있으면 그 메서드 안으로 들어가 첫 줄에서 멈춥니다. 없으면 `F10`과 같습니다. |
| `Shift + F11` | 프로시저 나가기 | 지금 메서드의 남은 줄을 모두 실행하고, 이 메서드를 부른 줄로 돌아가 멈춥니다. |
| `F5` | 계속 | 다음 중단점까지 실행합니다. 중단점이 더 없으면 끝까지 실행합니다. |

`F10`과 `F11`은 메서드 호출이 있는 줄에서만 차이가 납니다. 41번 줄에는 `GetLevel(300)` 호출이 있으므로 두 키의 결과가 다릅니다.

```text
41번 줄에서 멈춘 상태

F10  →  GetLevel(300)과 Console.WriteLine을 모두 실행
        콘솔에 "경험치 300: 레벨 3" 출력, 43번 줄에서 멈춤

F11  →  GetLevel 안으로 들어감
        26번 줄 { 에서 멈춤, 콘솔에는 아직 출력 없음
```

다음 순서로 `GetLevel(300)` 안을 따라갑니다.

1. 41번 줄에 중단점을 걸고 `F5`로 실행합니다. 41번 줄에서 멈춥니다.
2. `F11`을 누릅니다. 노란 화살표가 `GetLevel`의 여는 중괄호 26번 줄로 옮겨 갑니다. 메서드 안으로 들어왔습니다.
3. `F10`을 한 번씩 누르며 노란 화살표를 따라갑니다. 27번 줄 `int level = 1;`, 28번 줄 `int need = 100;`, 29번 줄 `while (exp > need)` 순서로 내려갑니다. 중괄호 `{` 줄에서도 한 번씩 멈출 수 있습니다.
4. 계속 `F10`을 누르면 31번 줄 `level++;`, 32번 줄 `need += 100;`을 거쳐 29번 줄로 돌아옵니다. 반복문이 도는 모습이 화살표의 움직임으로 보입니다.
5. 29번 줄에 세 번째로 멈췄을 때 `F10`을 누르면 화살표가 31번 줄이 아니라 34번 줄 `return level;`로 갑니다. 반복이 여기서 끝났습니다.
6. `Shift + F11`을 누릅니다. 남은 줄이 실행되고 41번 줄로 돌아와 멈춥니다. 콘솔에는 아직 세 번째 줄이 없습니다. `GetLevel`은 끝났지만 `Console.WriteLine`은 아직 실행되지 않았기 때문입니다.
7. `F10`을 누릅니다. 콘솔에 `경험치 300: 레벨 3`이 출력되고 43번 줄에서 멈춥니다.
8. `F5`를 누릅니다. 다른 중단점이 없으므로 끝까지 실행되고, 29-1과 같이 예외가 나며 멈춥니다. 예외가 난 자리에서 멈추는 모습은 29-10에서 다룹니다. 지금은 `Shift + F5`로 끝냅니다.

5번에서 반복이 두 번만 돌고 끝난 것이 보입니다. 경험치 300이면 세 번 돌아야 레벨 4가 됩니다. 하지만 화살표만으로는 왜 멈췄는지 모릅니다. 그 순간의 값을 보는 방법이 29-7입니다.

`F11`은 우리가 만든 메서드 안으로만 들어갑니다. `Console.WriteLine`처럼 .NET이 제공하는 메서드는 들어가지 않고 `F10`처럼 통째로 실행합니다. 실수로 들어가고 싶지 않은 메서드에 들어갔다면 `Shift + F11`로 바로 빠져나옵니다.

### 29-7 값 보기

멈춘 상태에서는 변수 값을 세 가지 방법으로 볼 수 있습니다.

| 방법 | 여는 방법 | 보이는 것 |
|---|---|---|
| 마우스 올리기 | 편집기에서 변수 이름 위에 마우스를 올립니다. | 그 변수 하나의 값 |
| 지역 창 | 디버그 > 창 > 지역 | 지금 메서드의 매개변수와 지역 변수 전부 |
| 조사식 창 | 디버그 > 창 > 조사식 > 조사식 1 | 직접 입력한 변수나 식의 값 |

**지역 창**은 지금 멈춘 메서드의 지역 변수를 자동으로 모두 보여 줍니다. **조사식**은 보고 싶은 변수나 식을 직접 적어 두고 그 값을 계속 지켜보는 기능입니다. 조사식에는 변수 이름뿐 아니라 `exp / 100`, `exp > need`, `items.Count`처럼 식도 적을 수 있습니다.

다음 순서로 `GetLevel(300)`의 반복이 멈춘 이유를 찾습니다.

1. 41번 줄에 중단점을 걸고 `F5`, 41번 줄에서 `F11`을 눌러 `GetLevel` 안으로 들어갑니다.
2. 디버그 > 창 > 지역을 엽니다. 표에 `exp`, `level`, `need`가 이름, 값, 형식 열로 나옵니다. 처음에는 `exp`가 300이고 `level`과 `need`는 아직 대입 전이라 0입니다.
3. 디버그 > 창 > 조사식 > 조사식 1을 엽니다. 이름 열의 빈 칸을 클릭하고 `exp > need`를 입력한 뒤 `Enter`를 누릅니다. 같은 방법으로 `exp / 100`도 추가합니다. `exp / 100`의 값은 3입니다.
4. `F10`을 누르며 29번 줄을 지날 때마다 지역 창과 조사식 창을 봅니다. 값이 바뀐 칸은 빨간 글자로 보입니다.
5. `need`가 300이 된 뒤 29번 줄에 멈췄을 때 조사식 창의 `exp > need`를 봅니다. 값이 `false`입니다. 경험치와 필요 경험치가 같을 때 조건이 거짓이 되어 반복이 끝납니다.
6. 편집기에서 29번 줄의 `need` 위에 마우스를 올립니다. 작은 상자에 `need`와 300이 보입니다.

조사식 창에서 본 사실은 다음과 같이 정리됩니다.

| 29번 줄에 멈춘 회차 | `level` | `need` | `exp > need` |
|---|---|---|---|
| 1 | 1 | 100 | `true` |
| 2 | 2 | 200 | `true` |
| 3 | 3 | 300 | `false` |

멈춘 상태에서는 변수 값을 바꿀 수도 있습니다. 코드를 고치기 전에 "이 값이 이랬다면 결과가 맞았을까"를 바로 시험할 수 있습니다.

1. 위 5번처럼 `need`가 300인 채로 29번 줄에 멈춥니다.
2. 지역 창에서 `need`의 값 칸 300을 더블클릭합니다. 칸이 입력 상자로 바뀝니다.
3. `299`를 입력하고 `Enter`를 누릅니다. 조사식 창의 `exp > need`가 `true`로 바뀝니다.
4. `Shift + F11`로 `GetLevel`을 빠져나온 뒤 `F10`을 누릅니다. 콘솔에 `경험치 300: 레벨 4`가 출력됩니다.
5. `Shift + F5`로 끝냅니다.

이 실험은 "필요 경험치와 같을 때도 반복해야 한다"는 생각이 맞는지 확인해 줍니다. 값을 바꾼 것은 이번 실행에만 적용되고 코드는 그대로입니다. 실제로 고치는 일은 29-11에서 합니다.

조사식 창에 적은 식은 디버깅을 끝내도 남아 있어서 다음 디버깅 때 그대로 쓸 수 있습니다. 지금 멈춘 메서드에 없는 변수를 적으면 값 칸에 그 이름이 없다는 오류가 나옵니다. 예를 들어 `GetLevel` 안에서 `items.Count`를 보면 오류가 나고, `Main`의 48번 줄에서 보면 가방에 든 아이템 수가 나옵니다.

### 29-8 호출 스택 창

메서드는 여러 곳에서 불릴 수 있습니다. 29-1의 `Shop.Buy`는 46번 줄과 47번 줄에서 두 번 불립니다. `Buy` 안에서 멈췄을 때 지금이 어느 호출인지 알려 주는 것이 **호출 스택 창**입니다. Chapter 16의 16-2에서 예외 메시지의 `at` 줄로 본 호출 스택을 실행 중에 보여 주는 창입니다.

1. 11번 줄 `int index = number;`에 중단점을 겁니다. 41번 줄에 중단점이 남아 있으면 지웁니다.
2. `F5`로 실행합니다. 콘솔에 레벨 세 줄이 출력된 뒤 11번 줄에서 멈춥니다.
3. 디버그 > 창 > 호출 스택을 엽니다. 맨 위 행은 `Shop.Buy`와 11번 줄, 그 아래 행은 `Program.Main`과 46번 줄입니다. 맨 위 행 왼쪽에 노란 화살표가 있습니다.
4. 호출 스택 창에서 `Program.Main` 행을 더블클릭합니다. 편집기가 46번 줄 `gold = shop.Buy(1, gold, items);`을 보여 주고, 지역 창에 `Main`의 변수 `shop`, `items`, `gold`가 나옵니다. `gold`는 100입니다.
5. 호출 스택 창의 `Shop.Buy` 행을 더블클릭하면 다시 `Buy`의 변수로 돌아옵니다. 지역 창의 `number`는 1입니다.
6. `F5`를 누릅니다. 다시 11번 줄에서 멈춥니다. 이번에는 호출 스택 창의 `Program.Main` 행이 47번 줄을 가리키고, 지역 창의 `number`는 3입니다.
7. `Shift + F5`로 끝냅니다.

실제 창에는 메서드 이름 앞에 프로젝트 이름과 `.dll!`이 붙고, 맨 아래에 `[외부 코드]` 같은 .NET 내부 행이 보이기도 합니다. 읽는 방법은 예외 메시지의 `at` 줄과 같습니다.

```text
호출 스택 창 (6번에서 멈춘 상태)
┌────────────────────────────────────────────┬────────┐
│ 이름                                        │        │
├────────────────────────────────────────────┼────────┤
│ ▶ Shop.Buy(int number, int gold, ...)      │ 줄 11  │ ← 지금 멈춘 곳
│   Program.Main()                           │ 줄 47  │ ← Buy를 부른 곳
└────────────────────────────────────────────┴────────┘
```

- 맨 위가 지금 실행 중인 메서드이고, 아래로 갈수록 그 메서드를 부른 쪽입니다.
- 4번처럼 아래 행을 더블클릭하면 그 메서드가 호출을 기다리고 있는 줄과 그 순간의 변수를 볼 수 있습니다. 실행 위치가 바뀌는 것은 아니고, 보는 위치만 바뀝니다.
- 잘못된 인자가 어디서 왔는지 찾을 때 씁니다. `Buy` 안에서 `number`가 이상하면 `Main` 행을 더블클릭해 어떤 값을 넘겼는지 봅니다.

### 29-9 조건부 중단점

반복문 안에 중단점을 걸면 반복할 때마다 멈춥니다. 1000번 도는 반복문의 `i`가 733인 회차를 보려면 `F5`를 733번 눌러야 합니다. 이럴 때는 조건식이 참일 때만 멈추는 **조건부 중단점**을 씁니다.

다음 프로그램은 몬스터 1000마리의 체력을 계산하다 체력이 0 이하인 몬스터를 만나면 번호를 출력합니다. 몬스터는 번호가 클수록 약해지지만 체력이 0 이하가 되면 안 됩니다.

```csharp
using System;

class Program
{
    static int GetMonsterHp(int number)
    {
        int baseHp = 2199;
        int minus = number * 3;
        return baseHp - minus;
    }

    static void Main()
    {
        for (int i = 0; i < 1000; i++)
        {
            int hp = GetMonsterHp(i);
            if (hp <= 0)
            {
                Console.WriteLine($"{i}번 몬스터의 체력이 {hp}입니다.");
                break;
            }
        }
        Console.WriteLine("검사 끝");
    }
}
```

**실행 결과**

```text
733번 몬스터의 체력이 0입니다.
검사 끝
```

출력으로 733번이 문제라는 것은 알았습니다. 이제 `GetMonsterHp(733)` 안의 값을 봅니다.

1. 16번 줄 `int hp = GetMonsterHp(i);`의 여백을 클릭해 중단점을 겁니다.
2. 빨간 점을 마우스 오른쪽 단추로 클릭하고 메뉴에서 조건을 고릅니다. 편집기의 16번 줄 아래에 중단점 설정 창이 열립니다.
3. 조건 칸의 왼쪽 목록이 조건식, 가운데 목록이 true인 경우인지 확인합니다.
4. 오른쪽 입력 칸에 `i == 733`을 입력하고 `Enter`를 누른 뒤 창의 닫기를 누릅니다. 빨간 점 안에 흰 `+` 표시가 생깁니다. 조건이 붙은 중단점이라는 뜻입니다.
5. `F5`로 실행합니다. 콘솔에는 아무것도 출력되지 않은 채 16번 줄에서 멈춥니다. 지역 창의 `i`는 733입니다. 0\~732번 회차에서는 멈추지 않았습니다.
6. `F11`로 `GetMonsterHp` 안에 들어가 `F10`으로 9번 줄까지 갑니다. 지역 창에 `number` 733, `baseHp` 2199, `minus` 2199가 보입니다. 빼는 값이 기본 체력과 같아졌습니다.
7. `Shift + F5`로 끝냅니다.

조건 칸에는 `bool` 값이 나오는 식이면 무엇이든 적을 수 있습니다. 문제 번호를 모를 때는 17번 줄에 중단점을 걸고 조건을 `hp <= 0`으로 주면 처음으로 체력이 0 이하가 되는 회차에서 멈춥니다.

| 조건 예 | 멈추는 때 |
|---|---|
| `i == 733` | `i`가 733인 회차 |
| `hp <= 0` | 체력이 0 이하인 회차 |
| `exp == 300` | `GetLevel`에 300이 들어온 호출 |

조건식을 잘못 적으면 디버거가 실행을 멈추고 조건을 계산할 수 없다는 메시지를 보여 줍니다. 조건을 지우려면 빨간 점을 오른쪽 클릭해 다시 조건 창을 열고 입력 칸을 비웁니다.

### 29-10 예외가 난 자리에서 멈추기

`Ctrl + F5`로 실행하다 예외가 나면 예외 메시지만 남고 프로그램은 끝납니다. 그 순간의 변수 값은 사라집니다. `F5`로 실행하면 다릅니다. 처리되지 않은 예외가 나는 순간 디버거가 그 줄에서 멈추고 **예외 도우미**라는 작은 창을 띄웁니다. 멈춘 상태이므로 지역 창, 조사식 창, 호출 스택 창을 모두 쓸 수 있습니다.

29-1의 프로그램으로 따라 합니다.

1. 중단점을 모두 지웁니다. 디버그 > 모든 중단점 삭제를 쓰면 한 번에 지워집니다.
2. `F5`로 실행합니다. 콘솔에 네 줄이 출력된 뒤 프로그램이 멈춥니다.
3. 편집기를 봅니다. 12번 줄 `if (gold < prices[index])`가 칠해져 있고 그 옆에 예외 도우미 창이 떠 있습니다. 창 맨 위에는 예외가 처리되지 않았다는 제목이, 그 아래에 `System.IndexOutOfRangeException`과 `Index was outside the bounds of the array.`가 보입니다.
4. 12번 줄의 `index` 위에 마우스를 올립니다. 값이 3입니다.
5. 조사식 창에 `prices.Length`를 추가합니다. 값이 3입니다. 길이가 3인 배열의 인덱스는 0\~2이므로 3은 범위 밖입니다.
6. 호출 스택 창을 봅니다. `Program.Main` 행이 47번 줄을 가리킵니다. 더블클릭하면 `shop.Buy(3, gold, items)`가 3을 넘긴 것이 보입니다.
7. `Shift + F5`로 끝냅니다.

| 실행 방법 | 예외가 나면 |
|---|---|
| `Ctrl + F5` | 콘솔에 `Unhandled exception.`과 호출 스택이 출력되고 프로그램이 끝납니다. |
| `F5` | 예외가 난 줄에서 멈추고 예외 도우미가 뜹니다. 그 순간의 값을 볼 수 있습니다. |

예외 도우미는 `try`/`catch`로 잡지 않은 예외에서 뜹니다. `catch`로 처리하는 예외는 프로그램이 정상적으로 계속되므로 멈추지 않습니다.

멈춘 상태에서 `F5`를 누르면 예외가 그대로 진행되어 프로그램이 끝납니다. 예외는 고치지 않으면 사라지지 않으므로, 값을 다 봤으면 `Shift + F5`로 끝내고 코드를 고칩니다.

### 29-11 가설을 세우고 고친 뒤 검증하기

관찰이 끝나면 가설을 세웁니다. **가설**은 관찰한 사실로 만든 원인 한 문장입니다. 가설 하나에 수정 하나를 하고, 재현 기록의 입력으로 다시 실행해 검증합니다.

첫 번째 버그는 경험치 300의 레벨입니다.

| 단계 | 내용 |
|---|---|
| 재현 | 입력 `GetLevel(300)`, 기대 4, 실제 3. 100의 배수에서만 틀림 |
| 관찰 | 반복이 끝날 때 `need`가 300, `exp > need`가 `false`. `need`를 299로 바꾸면 4가 나옴 |
| 가설 | 경험치가 `need`와 같을 때도 레벨이 올라야 하는데 조건이 `>`라서 반복이 멈춘다. |
| 수정 | 29번 줄 `while (exp > need)`를 `while (exp >= need)`로 바꿉니다. |
| 검증 | 29-2의 표 프로그램을 다시 실행해 `<- 다름`이 하나도 없는지 확인 |

두 번째 버그는 상점입니다. 1번에 검이 나온 것과 3번에서 예외가 난 것은 증상은 다르지만 원인은 하나입니다.

| 단계 | 내용 |
|---|---|
| 재현 | 입력 `Buy(1)`, 기대 포션, 실제 검. 입력 `Buy(3)`, 실제 `IndexOutOfRangeException` |
| 관찰 | 12번 줄에서 `index` 3, `prices.Length` 3. `index`는 11번 줄에서 `number`를 그대로 받음 |
| 가설 | 메뉴 번호는 1부터, 배열 인덱스는 0부터인데 1을 빼지 않았다. |
| 수정 | 11번 줄 `int index = number;`를 `int index = number - 1;`로 바꿉니다. |
| 검증 | 29-1의 프로그램을 다시 실행해 1번이 포션, 3번이 방패인지 확인 |

수정은 하나씩 합니다. 먼저 29번 줄만 고쳐 실행하면 세 번째 줄만 `경험치 300: 레벨 4`로 바뀌고 상점 부분은 그대로입니다. 첫 수정이 맞았다는 것을 확인한 뒤 11번 줄을 고칩니다. 29-1의 프로그램에서 바뀐 줄은 이 두 줄뿐입니다.

```text
29번 줄   while (exp > need)        →   while (exp >= need)
11번 줄   int index = number;       →   int index = number - 1;
```

두 줄을 고친 프로그램을 `Ctrl + F5`로 실행합니다.

**실행 결과**

```text
경험치 50: 레벨 1
경험치 250: 레벨 3
경험치 300: 레벨 4
포션 구입, 남은 골드 70
방패: 골드가 부족합니다.
가방 1개, 골드 70
```

- 경험치 300이 레벨 4가 되었습니다. 29-2의 표 프로그램에서 `>`를 `>=`로 바꿔 실행하면 아홉 줄 모두 기대와 같습니다.
- 1번 구입이 포션이 되었고 남은 골드가 70입니다.
- 3번 방패는 80골드인데 70골드뿐이므로 살 수 없다는 메시지가 나옵니다. 예외 없이 끝까지 실행되어 마지막 줄 `가방 1개, 골드 70`까지 출력됩니다.

가설이 틀릴 때도 있습니다. 고친 뒤 재현 기록의 입력으로 실행했는데 실제가 기대와 다르면, 그 수정은 되돌리고 관찰로 돌아갑니다. 틀린 수정을 남겨 둔 채 다음 수정을 더하면 버그가 두 겹이 됩니다.

### 29-12 `Debug.Assert`

검증할 때마다 출력을 눈으로 비교하는 것은 번거롭고 놓치기 쉽습니다. 기대가 맞는지 프로그램이 스스로 확인하게 할 수 있습니다. `Debug.Assert`는 조건이 참인지 확인하고, 거짓이면 그 자리에서 프로그램을 멈추는 메서드입니다. 맨 위에 `using System.Diagnostics;`를 적어야 쓸 수 있습니다.

```text
Debug.Assert(반드시 참이어야 하는 조건);
Debug.Assert(반드시 참이어야 하는 조건, "거짓일 때 보여 줄 메시지");
```

다음 프로그램은 고치기 전의 `GetLevel`로 두 가지를 확인합니다.

```csharp
using System;
using System.Diagnostics;

class Program
{
    static int GetLevel(int exp)
    {
        int level = 1;
        int need = 100;
        while (exp > need)
        {
            level++;
            need += 100;
        }
        return level;
    }

    static void Main()
    {
        Console.WriteLine("검사 시작");
        Debug.Assert(GetLevel(250) == 3);
        Console.WriteLine("250 통과");
        Debug.Assert(GetLevel(300) == 4);
        Console.WriteLine("300 통과");
    }
}
```

**실행 결과**

```text
검사 시작
250 통과
Process terminated.
Assertion failed.
GetLevel(300) == 4
   at Program.Main() in ...\Program.cs:line 23
```

- `GetLevel(250) == 3`은 참이므로 아무 일도 일어나지 않고 다음 줄로 갑니다.
- `GetLevel(300) == 4`는 거짓입니다. `Assertion failed.`는 확인이 실패했다는 뜻이고, 그 아래에 실패한 조건식이 그대로 나옵니다. 조건식 줄은 .NET 9부터 나오고, .NET 8에서는 `Process terminated. Assertion failed.` 한 줄 바로 아래에 `at` 줄이 나옵니다. 마지막 줄은 실패한 `Debug.Assert`가 있는 23번 줄입니다.
- 첫 줄 `Process terminated.`가 말하듯 프로그램이 바로 끝납니다. `300 통과`는 출력되지 않았습니다. `Debug.Assert`의 실패는 `try`/`catch`로 잡을 수 있는 예외가 아닙니다.
- 두 번째 형태처럼 메시지를 주면 조건식 대신 그 메시지가 나옵니다.
- `F5`로 실행했다면 프로그램이 끝나지 않고 디버거가 실행을 멈춥니다. 호출 스택 창에서 `Program.Main` 행이 23번 줄을 가리키고, 29-7의 방법으로 그 순간의 값을 볼 수 있습니다.

`Debug.Assert`에는 중요한 성질이 하나 있습니다. **Debug 구성**으로 빌드할 때만 동작하고, **Release 구성**으로 빌드하면 그 줄이 통째로 빠집니다. 구성은 Visual Studio 위쪽 도구 모음의 `Debug`라고 적힌 목록에서 고릅니다. 지금까지는 늘 Debug였습니다. Debug는 개발하면서 디버거로 살펴보기 좋게 만드는 구성이고, Release는 사용자에게 줄 완성본을 더 빠르게 만드는 구성입니다.

목록에서 Release를 고르고 같은 프로그램을 `Ctrl + F5`로 실행하면 다음과 같이 나옵니다.

```text
검사 시작
250 통과
300 통과
```

`GetLevel(300) == 4`가 거짓인데도 `300 통과`가 출력되었습니다. Release에서는 `Debug.Assert` 줄이 없는 것과 같기 때문입니다. 그래서 `Debug.Assert`는 개발 중에 "여기서는 절대 이럴 리 없다"를 확인하는 장치로만 씁니다. 사용자의 잘못된 입력처럼 실제 실행에서 일어날 수 있는 상황은 `if`와 예외(Chapter 16)로 처리합니다. 확인이 끝나면 목록을 다시 Debug로 돌려 둡니다.

| 구분 | `Debug.Assert` | `if` + `throw` |
|---|---|---|
| Release 빌드에서 | 사라집니다. | 그대로 남습니다. |
| 실패하면 | 프로그램이 바로 끝나거나 디버거가 멈춥니다. | 예외가 나고 `catch`로 처리할 수 있습니다. |
| 쓰는 곳 | 코드가 맞다면 절대 거짓일 리 없는 조건 | 사용자 입력이나 파일처럼 틀릴 수 있는 값 |

### 29-13 테스트 메서드 직접 만들기

`Debug.Assert`는 첫 실패에서 프로그램이 끝납니다. 확인할 것이 여러 개일 때는 몇 개가 통과하고 몇 개가 실패했는지 한 번에 보고 싶습니다. 이런 일을 하는 작은 클래스를 직접 만듭니다.

메서드 하나처럼 작은 단위가 기대대로 동작하는지 확인하는 코드를 **단위 테스트**라고 합니다. 테스트 하나는 "이 입력이면 이 결과"라는 확인 하나입니다. 이것을 **테스트 케이스**라고 합니다.

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Program
{
    static int GetLevel(int exp)
    {
        int level = 1;
        int need = 100;
        while (exp > need)
        {
            level++;
            need += 100;
        }
        return level;
    }

    static void TestGetLevel()
    {
        Test.Check("경험치 0 -> 레벨 1", GetLevel(0) == 1);
        Test.Check("경험치 50 -> 레벨 1", GetLevel(50) == 1);
        Test.Check("경험치 99 -> 레벨 1", GetLevel(99) == 1);
        Test.Check("경험치 150 -> 레벨 2", GetLevel(150) == 2);
        Test.Check("경험치 250 -> 레벨 3", GetLevel(250) == 3);
        Test.Check("경험치 300 -> 레벨 4", GetLevel(300) == 4);
        Test.Check("경험치 450 -> 레벨 5", GetLevel(450) == 5);
        Test.Check("경험치 999 -> 레벨 10", GetLevel(999) == 10);
    }

    static void Main()
    {
        TestGetLevel();
        Test.Summary();
    }
}
```

**실행 결과**

```text
[통과] 경험치 0 -> 레벨 1
[통과] 경험치 50 -> 레벨 1
[통과] 경험치 99 -> 레벨 1
[통과] 경험치 150 -> 레벨 2
[통과] 경험치 250 -> 레벨 3
[실패] 경험치 300 -> 레벨 4
[통과] 경험치 450 -> 레벨 5
[통과] 경험치 999 -> 레벨 10
8개 중 7개 통과
```

- `Test`는 Chapter 11의 정적 클래스입니다. 객체를 만들지 않고 `Test.Check(...)`로 부르고, `total`과 `passed`는 프로그램 전체에서 하나씩만 있는 정적 필드라서 모든 호출의 결과가 쌓입니다.
- `Check`의 두 번째 인자는 `bool`입니다. `GetLevel(0) == 1`이 먼저 계산되어 `true`나 `false`가 넘어갑니다. 그래서 `Check`는 무엇을 검사하는지 몰라도 됩니다.
- 첫 번째 인자인 이름에 입력과 기대를 적어 두면, 실패한 줄만 읽고도 무엇이 틀렸는지 압니다. `[실패] 경험치 300 -> 레벨 4`는 29-2의 재현 기록과 같은 내용입니다.
- 실패가 있어도 멈추지 않고 나머지 테스트를 모두 실행합니다. 마지막 요약으로 전체 상태를 한눈에 봅니다.
- 이 프로그램은 고치기 전의 `GetLevel`로 실행했습니다. 29-11처럼 `>=`로 고치고 다시 실행하면 `8개 중 8개 통과`가 나옵니다.

테스트 메서드는 `TestGetLevel`처럼 검사할 메서드마다 하나씩 만들고, `Main`에서 차례로 부른 뒤 `Test.Summary()`를 부릅니다. 테스트를 만들어 두면 29-1\~29-11에서 오래 걸려 찾은 버그를 다음부터는 실행 한 번으로 찾습니다.

### 29-14 테스트 케이스 고르기

입력이 될 수 있는 값을 모두 테스트할 수는 없습니다. 그래서 버그가 숨기 쉬운 값을 골라 테스트합니다. 케이스는 세 종류로 고릅니다.

| 종류 | 뜻 | `GetLevel`의 예 |
|---|---|---|
| 정상 | 흔히 들어오는 평범한 값 | 50, 250 |
| 경계값 | 결과가 바뀌는 경계와 그 바로 앞뒤 값, 허용 범위의 양 끝 | 0, 99, 100, 101 |
| 잘못된 값 | 들어오면 안 되는 값. 정해진 방식으로 거부되는지 확인 | -1 |

**경계값**은 결과가 달라지는 경계에 있는 값입니다. 버그는 경계에 많이 숨습니다. 29-1의 두 버그도 `>`와 `>=`, 0부터와 1부터처럼 경계를 하나 잘못 둔 것이었습니다. 레벨이 99와 100 사이에서 바뀌므로 99, 100, 101을 모두 넣습니다. 허용 범위의 맨 끝인 0도 넣습니다. 29-13의 테스트는 300 덕분에 버그를 잡았지만 100은 빠져 있습니다. 100은 레벨이 바뀌는 경계 그 자체이므로 가장 먼저 넣어야 할 값입니다.

잘못된 값은 처리 방법을 먼저 정해야 테스트할 수 있습니다. 경험치는 음수일 수 없으므로 `GetLevel`이 음수를 받으면 `ArgumentException`을 던지기로 정합니다. 그러면 "예외가 나는지"를 확인하는 테스트가 필요합니다. 예외가 나는 코드를 그냥 부르면 테스트 프로그램 자체가 멈추므로, 검사할 코드를 `Action`(Chapter 19)으로 받아 `try` 안에서 실행합니다.

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void CheckThrows(string name, Action action)
    {
        try
        {
            action();
            Check(name, false);
        }
        catch (ArgumentException)
        {
            Check(name, true);
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Program
{
    static int GetLevel(int exp)
    {
        if (exp < 0)
        {
            throw new ArgumentException("경험치는 0 이상이어야 합니다.");
        }
        int level = 1;
        int need = 100;
        while (exp >= need)
        {
            level++;
            need += 100;
        }
        return level;
    }

    static void TestGetLevel()
    {
        Test.Check("정상: 경험치 50 -> 레벨 1", GetLevel(50) == 1);
        Test.Check("정상: 경험치 250 -> 레벨 3", GetLevel(250) == 3);
        Test.Check("경계: 경험치 0 -> 레벨 1", GetLevel(0) == 1);
        Test.Check("경계: 경험치 99 -> 레벨 1", GetLevel(99) == 1);
        Test.Check("경계: 경험치 100 -> 레벨 2", GetLevel(100) == 2);
        Test.Check("경계: 경험치 101 -> 레벨 2", GetLevel(101) == 2);
        Test.CheckThrows("잘못된 값: 경험치 -1 -> ArgumentException", () => GetLevel(-1));
    }

    static void Main()
    {
        TestGetLevel();
        Test.Summary();
    }
}
```

**실행 결과**

```text
[통과] 정상: 경험치 50 -> 레벨 1
[통과] 정상: 경험치 250 -> 레벨 3
[통과] 경계: 경험치 0 -> 레벨 1
[통과] 경계: 경험치 99 -> 레벨 1
[통과] 경계: 경험치 100 -> 레벨 2
[통과] 경계: 경험치 101 -> 레벨 2
[통과] 잘못된 값: 경험치 -1 -> ArgumentException
7개 중 7개 통과
```

`CheckThrows`의 흐름은 다음과 같습니다.

```text
CheckThrows("...", () => GetLevel(-1))
  try
    action()  →  GetLevel(-1) 실행
      ├─ 예외가 남        → catch로 이동 → Check(name, true)  → [통과]
      └─ 예외 없이 끝남   → 다음 줄       → Check(name, false) → [실패]
```

- `() => GetLevel(-1)`은 매개변수가 없는 람다 식입니다. `GetLevel(-1)`을 지금 부르는 것이 아니라 "부르는 방법"을 `Action`으로 넘깁니다. 실제 호출은 `CheckThrows` 안의 `action()`에서 `try`로 감싼 채 일어납니다.
- 예외가 나면 `action()` 다음 줄 `Check(name, false)`는 건너뛰고 `catch`로 갑니다.
- `GetLevel`에서 `if (exp < 0)` 검사를 지우고 실행하면 `GetLevel(-1)`이 레벨 1을 돌려주며 예외 없이 끝나므로 `[실패] 잘못된 값: 경험치 -1 -> ArgumentException`이 나옵니다.
- `catch (ArgumentException)`은 `ArgumentException`과 그 파생 클래스만 잡습니다. 다른 종류의 예외가 나면 잡지 않고 프로그램이 멈추므로, 엉뚱한 예외를 통과로 세지 않습니다.

### 29-15 회귀를 막는 습관

잘 되던 기능이 다른 곳을 고친 뒤에 다시 고장 나는 것을 **회귀**라고 합니다. 회귀는 고친 사람이 그 기능을 다시 확인하지 않아서 생깁니다. 막는 방법은 간단합니다.

1. 버그를 하나 고치면 그 버그의 재현 기록을 테스트 케이스로 하나 더합니다.
2. 코드를 고칠 때마다 테스트를 하나만이 아니라 전부 다시 실행합니다.

29-11에서 고친 버그의 재현 기록 `GetLevel(300)`은 기대 4였으므로 `Test.Check("경험치 300 -> 레벨 4", GetLevel(300) == 4);`를 테스트에 더해 둡니다. 이제 이 버그가 다시 생기면 테스트가 바로 알려 줍니다.

시간이 지나 "최대 레벨은 10이다"라는 새 규칙이 생겼다고 합니다. 경험치가 아무리 많아도 레벨 10에서 멈춰야 합니다. 이 기능을 넣는 사람이 29-11에서 고치기 전에 복사해 둔 `GetLevel`에 조건을 덧붙였습니다. 새 규칙을 위한 케이스 950과 5000도 테스트에 더하고 전부 실행합니다.

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void CheckThrows(string name, Action action)
    {
        try
        {
            action();
            Check(name, false);
        }
        catch (ArgumentException)
        {
            Check(name, true);
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Program
{
    static int GetLevel(int exp)
    {
        if (exp < 0)
        {
            throw new ArgumentException("경험치는 0 이상이어야 합니다.");
        }
        int level = 1;
        int need = 100;
        while (exp > need && level < 10)
        {
            level++;
            need += 100;
        }
        return level;
    }

    static void TestGetLevel()
    {
        Test.Check("경험치 0 -> 레벨 1", GetLevel(0) == 1);
        Test.Check("경험치 99 -> 레벨 1", GetLevel(99) == 1);
        Test.Check("경험치 100 -> 레벨 2", GetLevel(100) == 2);
        Test.Check("경험치 250 -> 레벨 3", GetLevel(250) == 3);
        Test.Check("경험치 300 -> 레벨 4", GetLevel(300) == 4);
        Test.CheckThrows("경험치 -1 -> ArgumentException", () => GetLevel(-1));
        Test.Check("경험치 950 -> 레벨 10", GetLevel(950) == 10);
        Test.Check("경험치 5000 -> 레벨 10", GetLevel(5000) == 10);
    }

    static void Main()
    {
        TestGetLevel();
        Test.Summary();
    }
}
```

**실행 결과**

```text
[통과] 경험치 0 -> 레벨 1
[통과] 경험치 99 -> 레벨 1
[실패] 경험치 100 -> 레벨 2
[통과] 경험치 250 -> 레벨 3
[실패] 경험치 300 -> 레벨 4
[통과] 경험치 -1 -> ArgumentException
[통과] 경험치 950 -> 레벨 10
[통과] 경험치 5000 -> 레벨 10
8개 중 6개 통과
```

- 새 규칙의 케이스 950과 5000은 통과합니다. 새 기능만 확인했다면 "다 됐다"고 생각했을 것입니다.
- 예전에 고친 케이스 100과 300이 실패합니다. 복사해 둔 옛 코드의 `>`가 되살아났기 때문입니다. 이것이 회귀입니다.
- 테스트를 전부 다시 실행했기 때문에 새 기능을 넣은 그 자리에서 회귀를 찾았습니다. 사용자가 발견하기 전에 고칠 수 있습니다.

조건을 `while (exp >= need && level < 10)`으로 고치고 다시 실행하면 `8개 중 8개 통과`가 나옵니다. 테스트 목록은 버그를 고칠 때마다 늘어나고, 한 번 고친 버그가 다시 생기지 않았다는 증거가 됩니다.

### 29-16 테스트하기 쉬운 코드

테스트하기 쉬운 메서드와 어려운 메서드가 있습니다. 다음 프로그램은 경험치를 입력받아 레벨과 다음 레벨까지 남은 경험치를 출력합니다. 입력, 계산, 출력이 모두 `Main` 안에 있습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("경험치: ");
        int exp = int.Parse(Console.ReadLine() ?? "");
        int level = exp / 100 + 1;
        int remain = level * 100 - exp;
        Console.WriteLine($"레벨 {level}, 다음 레벨까지 {remain}");
    }
}
```

**실행 결과** (입력: 250)

```text
경험치: 250
레벨 3, 다음 레벨까지 50
```

이 계산이 맞는지 확인하려면 실행할 때마다 키보드로 값을 입력하고 출력을 눈으로 읽어야 합니다. 경계값 0, 99, 100을 확인하려면 세 번 실행해야 합니다. 계산이 `Console.ReadLine`과 `Console.WriteLine` 사이에 묶여 있어서 `Test.Check`로 부를 방법이 없습니다.

계산을 값을 받아 값을 돌려주는 메서드로 떼어 내면 테스트할 수 있습니다. `Main`에는 입력과 출력만 남깁니다.

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Program
{
    static int GetLevel(int exp)
    {
        return exp / 100 + 1;
    }

    static int GetExpToNext(int exp)
    {
        return GetLevel(exp) * 100 - exp;
    }

    static void RunTests()
    {
        Test.Check("경험치 0 -> 남은 100", GetExpToNext(0) == 100);
        Test.Check("경험치 99 -> 남은 1", GetExpToNext(99) == 1);
        Test.Check("경험치 100 -> 남은 100", GetExpToNext(100) == 100);
        Test.Check("경험치 250 -> 남은 50", GetExpToNext(250) == 50);
        Test.Summary();
    }

    static void Main()
    {
        RunTests();

        Console.Write("경험치: ");
        int exp = int.Parse(Console.ReadLine() ?? "");
        Console.WriteLine($"레벨 {GetLevel(exp)}, 다음 레벨까지 {GetExpToNext(exp)}");
    }
}
```

**실행 결과** (입력: 250)

```text
[통과] 경험치 0 -> 남은 100
[통과] 경험치 99 -> 남은 1
[통과] 경험치 100 -> 남은 100
[통과] 경험치 250 -> 남은 50
4개 중 4개 통과
경험치: 250
레벨 3, 다음 레벨까지 50
```

- `GetLevel`과 `GetExpToNext`는 `Console`을 쓰지 않습니다. 같은 입력에는 언제나 같은 값을 돌려주므로 `Test.Check` 한 줄로 확인됩니다.
- 경계값 네 개를 실행 한 번에 확인했습니다. 키보드 입력은 실제 사용자가 쓰는 마지막 한 번뿐입니다.
- `GetLevel`은 반복문 대신 나눗셈 한 줄로 썼습니다. 경험치 0 이상에서는 29-11의 `GetLevel`과 결과가 같습니다. 계산을 이렇게 바꿔도 테스트가 그대로 통과하면 바꾼 계산이 맞다는 근거가 됩니다.
- 실제로 배포할 때는 `Main`의 `RunTests();` 줄을 지웁니다. 테스트 메서드는 남겨 두고 고칠 때마다 다시 부릅니다.

테스트하기 쉬운 메서드의 조건은 다음과 같습니다.

| 테스트하기 쉬운 메서드 | 테스트하기 어려운 메서드 |
|---|---|
| 필요한 값을 매개변수로 받습니다. | 메서드 안에서 `Console.ReadLine`으로 값을 읽습니다. |
| 결과를 반환값으로 돌려줍니다. | 결과를 `Console.WriteLine`으로 출력만 합니다. |
| 같은 입력이면 늘 같은 결과입니다. | 실행할 때마다 결과가 달라질 수 있습니다. |

29-1의 `Shop.Buy`는 결과를 반환하면서 동시에 `Console.WriteLine`으로 메시지를 출력합니다. 남은 골드는 테스트할 수 있지만 메시지는 테스트하기 어렵습니다. 메시지까지 확인하고 싶다면 구입할 수 있는지를 `bool`로 돌려주는 메서드와 출력하는 코드를 나눕니다.

테스트를 모으고 실행하고 결과를 세는 일을 대신해 주는 **테스트 프레임워크**(xUnit 등)가 있습니다. 이 과정에서는 설치하지 않고, `Test` 클래스처럼 직접 만든 방법으로 같은 일을 합니다.

## 연습문제

정답의 테스트 코드는 29-13과 29-14의 `Test` 클래스를 그대로 씁니다. 예외 메시지의 `...` 자리에는 프로젝트 폴더의 전체 경로가 나옵니다.

### 쉬움

#### 1. 디버깅 순서

다음은 디버깅 다섯 단계를 섞어 놓은 것입니다. 올바른 순서로 기호를 나열하세요.

```text
(가) 원인이라고 생각한 곳 한 군데만 고친다.
(나) 버그가 매번 나는 입력을 찾아 입력 / 기대 / 실제를 적는다.
(다) 처음에 적은 입력으로 다시 실행해 기대와 같은지 본다.
(라) 로그나 디버거로 실행 중의 값을 본다.
(마) 본 사실로 원인 한 문장을 정한다.
```

**출력 예**

```text
(나) → ? → ? → ? → ?
```

<details><summary>정답</summary>

```text
(나) → (라) → (마) → (가) → (다)
```

재현(나), 관찰(라), 가설(마), 수정(가), 검증(다) 순서입니다. 재현을 먼저 해야 검증 때 같은 입력을 다시 쓸 수 있고, 관찰 없이 고치면 짐작으로 고치는 것이 됩니다.

</details>

#### 2. 예외 메시지에서 줄 찾기

평균을 출력하는 프로그램을 실행했더니 다음이 출력되었습니다. 물음에 답하세요.

```text
Unhandled exception. System.DivideByZeroException: Attempted to divide by zero.
   at Program.GetAverage(Int32[] scores) in ...\Program.cs:line 12
   at Program.PrintReport(Int32[] scores) in ...\Program.cs:line 17
   at Program.Main() in ...\Program.cs:line 23
```

1. 어떤 종류의 예외입니까?
2. 가장 먼저 열어 볼 줄은 어느 메서드의 몇 번 줄입니까?
3. 그 메서드를 부른 곳은 어느 메서드의 몇 번 줄입니까?
4. 프로그램을 시작한 메서드는 무엇입니까?

<details><summary>정답</summary>

```text
1. DivideByZeroException, 0으로 나누었습니다.
2. GetAverage의 12번 줄
3. PrintReport의 17번 줄
4. Main
```

첫 `at` 줄이 예외가 난 곳이고 아래로 갈수록 그 메서드를 부른 곳입니다. 12번 줄에서 나눗셈의 오른쪽 값이 0이었으므로, 다음으로는 그 값이 어디서 왔는지 17번 줄과 23번 줄을 따라가 봅니다. 예를 들어 23번 줄에서 길이 0인 배열을 넘겼다면 12번 줄의 `total / scores.Length`가 0으로 나누게 됩니다.

</details>

#### 3. 디버거 단축키

왼쪽의 하는 일에 맞는 단축키를 오른쪽에서 고르세요. 그리고 마지막 물음에 답하세요.

```text
① 중단점을 걸거나 지운다             A. F5
② 디버거와 함께 실행을 시작한다      B. Shift + F5
③ 메서드 안으로 들어가며 한 줄 실행   C. F9
④ 메서드 호출을 통째로 실행하며 한 줄 실행   D. F10
⑤ 지금 메서드를 끝까지 실행하고 돌아간다   E. F11
⑥ 디버깅을 멈춘다                    F. Shift + F11
```

물음: 노란 화살표가 `int total = Sum(scores);` 줄에 있습니다. `Sum`은 직접 만든 메서드입니다. `F10`을 누를 때와 `F11`을 누를 때 노란 화살표는 각각 어디로 갑니까?

<details><summary>정답</summary>

```text
① C  ② A  ③ E  ④ D  ⑤ F  ⑥ B
```

`F10`을 누르면 `Sum`이 통째로 실행되어 `total`에 결과가 들어가고 노란 화살표는 그 다음 줄로 갑니다. `F11`을 누르면 `Sum` 안으로 들어가 `Sum`의 첫 줄(여는 중괄호)에서 멈춥니다. 노란 화살표는 다음에 실행할 줄을 가리키므로, 화살표가 있는 줄은 아직 실행되지 않은 줄입니다.

</details>

#### 4. 합격 기준의 경계값

60점 이상이면 합격인 `static bool IsPass(int score)`를 만들고, `Test.Check`로 경계값 59, 60, 61과 범위의 양 끝 0, 100을 검사하세요. 테스트 이름은 출력 예와 같게 합니다.

**입력 예**

없음

**출력 예**

```text
[통과] 0점 불합격
[통과] 59점 불합격
[통과] 60점 합격
[통과] 61점 합격
[통과] 100점 합격
5개 중 5개 통과
```

<details><summary>정답</summary>

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Program
{
    static bool IsPass(int score)
    {
        return score >= 60;
    }

    static void Main()
    {
        Test.Check("0점 불합격", IsPass(0) == false);
        Test.Check("59점 불합격", IsPass(59) == false);
        Test.Check("60점 합격", IsPass(60) == true);
        Test.Check("61점 합격", IsPass(61) == true);
        Test.Check("100점 합격", IsPass(100) == true);
        Test.Summary();
    }
}
```

결과가 바뀌는 경계는 59와 60 사이입니다. `IsPass`를 `score > 60`으로 잘못 쓰면 60점 케이스가 `[실패]`로 나와 바로 드러납니다.

</details>

#### 5. 읽어서 버그 찾기

다음 프로그램은 점수 세 개의 합계를 출력해야 하는데 `합계: 170`이 나옵니다. 재현 기록을 적고, 버그를 고친 프로그램을 작성하세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 80, 90 };
        int total = 0;

        for (int i = 1; i < scores.Length; i++)
        {
            total += scores[i];
        }
        Console.WriteLine($"합계: {total}");
    }
}
```

**입력 예**

없음

**출력 예**

```text
합계: 240
```

<details><summary>정답</summary>

```text
입력: scores = { 70, 80, 90 }
기대: 240
실제: 170
```

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] scores = { 70, 80, 90 };
        int total = 0;

        for (int i = 0; i < scores.Length; i++)
        {
            total += scores[i];
        }
        Console.WriteLine($"합계: {total}");
    }
}
```

240 - 170 = 70이므로 첫 요소 70이 빠졌습니다. 배열 인덱스는 0부터인데 반복 변수가 1에서 시작했습니다. 경계를 하나 잘못 둔 버그입니다.

</details>

### 보통

#### 6. 틀린 평균

다음 프로그램은 점수 세 개를 입력받아 평균을 소수 둘째 자리까지 출력합니다. 90, 85, 84를 넣으면 `평균: 86.33`이 나와야 하는데 `평균: 86.00`이 나옵니다. 재현 기록, 가설 한 문장, 고친 프로그램을 작성하세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = int.Parse(Console.ReadLine() ?? "");
        int b = int.Parse(Console.ReadLine() ?? "");
        int c = int.Parse(Console.ReadLine() ?? "");

        double average = (a + b + c) / 3;
        Console.WriteLine($"평균: {average:F2}");
    }
}
```

**입력 예**

```text
90
85
84
```

**출력 예**

```text
평균: 86.33
```

<details><summary>정답</summary>

```text
입력: 90, 85, 84
기대: 평균: 86.33
실제: 평균: 86.00
가설: (a + b + c) / 3이 정수끼리의 나눗셈이라 소수점 아래가 버려진 뒤 double에 들어간다.
```

```csharp
using System;

class Program
{
    static void Main()
    {
        int a = int.Parse(Console.ReadLine() ?? "");
        int b = int.Parse(Console.ReadLine() ?? "");
        int c = int.Parse(Console.ReadLine() ?? "");

        double average = (a + b + c) / 3.0;
        Console.WriteLine($"평균: {average:F2}");
    }
}
```

관찰하려면 `average` 줄에 중단점을 걸고 조사식에 `a + b + c`와 `(a + b + c) / 3`을 넣어 봅니다. 259와 86이 나와 나눗셈에서 소수점이 사라진 것이 보입니다. `3.0`으로 나누면 실수 나눗셈이 되어 86.333...이 되고, `F2`가 86.33으로 출력합니다. 합계가 3의 배수인 입력(예: 90, 90, 90)으로는 이 버그가 재현되지 않습니다.

</details>

#### 7. 등급 함수의 테스트

90점 이상 `"A"`, 60점 이상 `"B"`, 나머지는 `"C"`를 돌려주는 `static string GetGrade(int score)`를 만들고, 양 끝 0과 100, 경계값 59, 60, 89, 90을 `Test.Check`로 검사하세요.

**입력 예**

없음

**출력 예**

```text
[통과] 0점 -> C
[통과] 59점 -> C
[통과] 60점 -> B
[통과] 89점 -> B
[통과] 90점 -> A
[통과] 100점 -> A
6개 중 6개 통과
```

<details><summary>정답</summary>

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Program
{
    static string GetGrade(int score)
    {
        if (score >= 90)
        {
            return "A";
        }
        else if (score >= 60)
        {
            return "B";
        }
        return "C";
    }

    static void Main()
    {
        Test.Check("0점 -> C", GetGrade(0) == "C");
        Test.Check("59점 -> C", GetGrade(59) == "C");
        Test.Check("60점 -> B", GetGrade(60) == "B");
        Test.Check("89점 -> B", GetGrade(89) == "B");
        Test.Check("90점 -> A", GetGrade(90) == "A");
        Test.Check("100점 -> A", GetGrade(100) == "A");
        Test.Summary();
    }
}
```

경계가 두 곳(59와 60 사이, 89와 90 사이)이므로 경계마다 양쪽 값을 하나씩 넣습니다. 문자열은 `==`로 내용을 비교할 수 있습니다.

</details>

#### 8. 프로퍼티 검사의 테스트

`Player` 클래스의 `Hp` 프로퍼티는 0 이상 `MaxHp` 이하의 값만 받고, 범위 밖의 값이 들어오면 `ArgumentException`을 던져야 합니다. `Player`를 만들고, `Test.Check`와 `Test.CheckThrows`로 다음을 검사하세요. `MaxHp`는 100입니다.

- `Hp = 0`과 `Hp = 100`은 받아들인다.
- `Hp = -1`과 `Hp = 101`은 예외를 던진다.
- 거부된 뒤에도 `Hp`는 직전 값 100을 그대로 가진다.

**입력 예**

없음

**출력 예**

```text
[통과] Hp = 0 허용
[통과] Hp = 100 허용
[통과] Hp = -1 거부
[통과] Hp = 101 거부
[통과] 거부된 뒤에도 Hp는 100
5개 중 5개 통과
```

<details><summary>정답</summary>

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void CheckThrows(string name, Action action)
    {
        try
        {
            action();
            Check(name, false);
        }
        catch (ArgumentException)
        {
            Check(name, true);
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Player
{
    private int hp;

    public int MaxHp { get; private set; }

    public int Hp
    {
        get { return hp; }
        set
        {
            if (value < 0 || value > MaxHp)
            {
                throw new ArgumentException("체력은 0 이상 MaxHp 이하여야 합니다.");
            }
            hp = value;
        }
    }

    public Player(int maxHp)
    {
        MaxHp = maxHp;
        hp = maxHp;
    }
}

class Program
{
    static void Main()
    {
        Player player = new Player(100);

        player.Hp = 0;
        Test.Check("Hp = 0 허용", player.Hp == 0);
        player.Hp = 100;
        Test.Check("Hp = 100 허용", player.Hp == 100);
        Test.CheckThrows("Hp = -1 거부", () => { player.Hp = -1; });
        Test.CheckThrows("Hp = 101 거부", () => { player.Hp = 101; });
        Test.Check("거부된 뒤에도 Hp는 100", player.Hp == 100);
        Test.Summary();
    }
}
```

`CheckThrows`는 반환값이 없는 `Action`을 받으므로 대입 한 줄을 `() => { player.Hp = -1; }`처럼 문 람다로 넘깁니다. 마지막 검사는 예외를 던질 때 `hp = value;`가 실행되지 않아 값이 그대로인지 확인합니다. 검사 순서를 `hp = value;` 뒤로 옮기는 실수를 하면 이 케이스가 `[실패]`로 나옵니다.

</details>

### 어려움

#### 9. 버그 세 개 든 상점

다음 상점 프로그램에는 버그가 세 개 있습니다. 규칙은 이렇습니다.

- 메뉴 번호는 1부터 셉니다. 1번 포션 30골드, 2번 검 120골드, 3번 방패 80골드, 4번 열쇠 50골드입니다.
- 가진 골드가 가격 이상이면 살 수 있습니다.
- `GetTotal`은 장바구니에 든 번호의 가격을 모두 더합니다.

```csharp
using System;

class Shop
{
    private string[] names = { "포션", "검", "방패", "열쇠" };
    private int[] prices = { 30, 120, 80, 50 };

    public string GetName(int number)
    {
        return names[number - 1];
    }

    public int GetPrice(int number)
    {
        return prices[number];
    }

    public bool CanBuy(int gold, int number)
    {
        return gold > GetPrice(number);
    }

    public int GetTotal(int[] numbers)
    {
        int total = 0;
        for (int i = 0; i < numbers.Length - 1; i++)
        {
            total += GetPrice(numbers[i]);
        }
        return total;
    }
}

class Program
{
    static void Main()
    {
        Shop shop = new Shop();
        Console.WriteLine($"1번 {shop.GetName(1)}: {shop.GetPrice(1)}골드");
        Console.WriteLine($"골드 30으로 1번 구입 가능: {shop.CanBuy(30, 1)}");
        int[] cart = { 1, 3 };
        Console.WriteLine($"1번과 3번 합계: {shop.GetTotal(cart)}골드");
    }
}
```

지금은 다음이 출력됩니다.

```text
1번 포션: 120골드
골드 30으로 1번 구입 가능: False
1번과 3번 합계: 120골드
```

버그마다 재현 기록과 위치를 적고, 버그 하나에 테스트 하나씩 `Test.Check`로 만든 뒤, 세 버그를 모두 고친 `Shop`으로 테스트를 실행하세요. `Main`은 테스트만 실행합니다.

**입력 예**

없음

**출력 예**

```text
[통과] 1번 포션 가격은 30
[통과] 골드 30이면 30짜리를 살 수 있다
[통과] 1번과 3번 합계는 110
3개 중 3개 통과
```

<details><summary>정답</summary>

```text
버그 1
입력: GetPrice(1)
기대: 30
실제: 120
위치: GetPrice의 prices[number]. 번호에서 1을 빼지 않아 다음 상품의 가격이 나온다.

버그 2
입력: CanBuy(30, 1)
기대: True
실제: False (버그 1을 고친 뒤에도 False)
위치: CanBuy의 gold > GetPrice(number). 가격과 같은 골드로도 살 수 있어야 하므로 >=이다.

버그 3
입력: GetTotal({ 1, 3 })
기대: 110
실제: 120 (버그 1을 고친 뒤에는 30)
위치: GetTotal의 i < numbers.Length - 1. 마지막 번호를 더하지 않는다.
```

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Shop
{
    private string[] names = { "포션", "검", "방패", "열쇠" };
    private int[] prices = { 30, 120, 80, 50 };

    public string GetName(int number)
    {
        return names[number - 1];
    }

    public int GetPrice(int number)
    {
        return prices[number - 1];
    }

    public bool CanBuy(int gold, int number)
    {
        return gold >= GetPrice(number);
    }

    public int GetTotal(int[] numbers)
    {
        int total = 0;
        for (int i = 0; i < numbers.Length; i++)
        {
            total += GetPrice(numbers[i]);
        }
        return total;
    }
}

class Program
{
    static void Main()
    {
        Shop shop = new Shop();
        Test.Check("1번 포션 가격은 30", shop.GetPrice(1) == 30);
        Test.Check("골드 30이면 30짜리를 살 수 있다", shop.CanBuy(30, 1));
        Test.Check("1번과 3번 합계는 110", shop.GetTotal(new int[] { 1, 3 }) == 110);
        Test.Summary();
    }
}
```

고치기 전의 `Shop`으로 같은 테스트를 실행하면 `3개 중 0개 통과`가 나옵니다. 버그 1이 다른 두 버그를 가리고 있어서, 버그 1만 고치면 실제 값이 바뀌지만 테스트 2와 3은 여전히 실패합니다. 그래서 하나를 고칠 때마다 테스트를 전부 다시 실행해 통과 수가 하나씩 늘어나는지 확인합니다. 버그 1은 번호와 인덱스의 경계, 버그 2는 같을 때의 경계, 버그 3은 반복의 마지막 경계입니다. 세 테스트 모두 경계값으로 만들었습니다.

</details>

#### 10. 테스트 먼저 쓰기

다음 규칙을 따르는 `static int CalcDamage(int atk, int def, bool isCritical)`를 만들려고 합니다.

- 피해는 공격력 `atk`에서 방어력 `def`를 뺀 값입니다.
- 치명타(`isCritical`가 `true`)이면 뺀 값을 2배로 합니다.
- 그 결과가 1보다 작으면 피해는 1입니다.
- `atk`나 `def`가 음수이면 `ArgumentException`을 던집니다.

먼저 `CalcDamage`를 `return 0;` 한 줄로만 만들어 두고, 아래 출력 예의 여덟 가지 테스트를 작성해 모두 실패하는 것을 확인하세요. 그다음 테스트가 모두 통과할 때까지 `CalcDamage`를 구현하세요.

**입력 예**

없음

**출력 예**

```text
[통과] 공격 10, 방어 3 -> 7
[통과] 공격 10, 방어 3, 치명타 -> 14
[통과] 공격 5, 방어 5 -> 1
[통과] 공격 3, 방어 10 -> 1
[통과] 공격 3, 방어 10, 치명타 -> 1
[통과] 공격 0, 방어 0 -> 1
[통과] 공격 -1 -> ArgumentException
[통과] 방어 -1 -> ArgumentException
8개 중 8개 통과
```

<details><summary>정답</summary>

```csharp
using System;

static class Test
{
    private static int total = 0;
    private static int passed = 0;

    public static void Check(string name, bool ok)
    {
        total++;
        if (ok)
        {
            passed++;
            Console.WriteLine($"[통과] {name}");
        }
        else
        {
            Console.WriteLine($"[실패] {name}");
        }
    }

    public static void CheckThrows(string name, Action action)
    {
        try
        {
            action();
            Check(name, false);
        }
        catch (ArgumentException)
        {
            Check(name, true);
        }
    }

    public static void Summary()
    {
        Console.WriteLine($"{total}개 중 {passed}개 통과");
    }
}

class Program
{
    static int CalcDamage(int atk, int def, bool isCritical)
    {
        if (atk < 0 || def < 0)
        {
            throw new ArgumentException("공격력과 방어력은 0 이상이어야 합니다.");
        }
        int damage = atk - def;
        if (isCritical)
        {
            damage = damage * 2;
        }
        if (damage < 1)
        {
            damage = 1;
        }
        return damage;
    }

    static void Main()
    {
        Test.Check("공격 10, 방어 3 -> 7", CalcDamage(10, 3, false) == 7);
        Test.Check("공격 10, 방어 3, 치명타 -> 14", CalcDamage(10, 3, true) == 14);
        Test.Check("공격 5, 방어 5 -> 1", CalcDamage(5, 5, false) == 1);
        Test.Check("공격 3, 방어 10 -> 1", CalcDamage(3, 10, false) == 1);
        Test.Check("공격 3, 방어 10, 치명타 -> 1", CalcDamage(3, 10, true) == 1);
        Test.Check("공격 0, 방어 0 -> 1", CalcDamage(0, 0, false) == 1);
        Test.CheckThrows("공격 -1 -> ArgumentException", () => CalcDamage(-1, 0, false));
        Test.CheckThrows("방어 -1 -> ArgumentException", () => CalcDamage(0, -1, false));
        Test.Summary();
    }
}
```

`CalcDamage`가 `return 0;`뿐일 때 실행하면 여덟 줄이 모두 `[실패]`이고 `8개 중 0개 통과`가 나옵니다. 0을 돌려주므로 값 검사는 모두 틀리고, 예외를 던지지 않으므로 예외 검사도 실패합니다. 이 상태에서 규칙을 하나씩 구현할 때마다 통과 수가 늘어납니다. 뺄셈만 넣으면 `7`과 같은 정상 케이스가, 치명타를 넣으면 `14`가, 최소 1을 넣으면 1이 나와야 하는 네 케이스가, 음수 검사를 넣으면 마지막 두 케이스가 통과합니다. 테스트를 먼저 쓰면 규칙의 경계(같을 때, 음수일 때, 치명타와 최소값이 겹칠 때)를 구현 전에 정리하게 됩니다.

</details>

---

[<< 이전 문서](./28-null-safety.md) / [다음 문서 >>](./30-advanced-async.md)

[상위 문서로 돌아가기](./README.md)
