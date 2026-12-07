# Chapter 20 async/await

## 학습 목표

- 동기와 비동기의 차이를 실행 결과로 설명할 수 있다.
- `Task`가 무엇인지 설명하고 `await`로 끝나기를 기다릴 수 있다.
- `async Task`, `async Task<T>` 메서드를 만들고 호출할 수 있다.
- `await`를 빠뜨렸을 때 생기는 경고와 동작을 설명할 수 있다.
- 작업을 먼저 시작하고 나중에 기다려 전체 시간을 줄일 수 있다.
- 비동기 메서드의 예외를 처리하고 `async void`를 피해야 하는 이유를 설명할 수 있다.

## 본문

### 20-1 기다리는 동안 멈추는 프로그램

게임을 시작하면 맵을 불러오고, 소리를 불러오고, 세이브 파일을 읽습니다. 이런 일은 계산 한 줄보다 훨씬 오래 걸립니다. 이렇게 오래 걸리는 일을 콘솔에서 흉내 낼 때 `Thread.Sleep`을 씁니다.

**`Thread.Sleep(밀리초)`**는 지정한 시간 동안 프로그램을 그 자리에 세워 두는 메서드입니다. **밀리초**는 1000분의 1초이므로 `Thread.Sleep(500)`은 0.5초 동안 멈춥니다. `Thread`는 `System.Threading` 네임스페이스에 있으므로 맨 위에 `using System.Threading;`을 적습니다.

```csharp
using System;
using System.Threading;

class Program
{
    static void Main()
    {
        Console.WriteLine("맵 로딩 시작");
        Thread.Sleep(500);
        Console.WriteLine("맵 로딩 끝");

        Console.WriteLine("사운드 로딩 시작");
        Thread.Sleep(300);
        Console.WriteLine("사운드 로딩 끝");

        Console.WriteLine("게임 시작");
    }
}
```

**실행 결과**

```text
맵 로딩 시작
맵 로딩 끝
사운드 로딩 시작
사운드 로딩 끝
게임 시작
```

- `맵 로딩 시작`이 나온 뒤 0.5초 동안 아무것도 나오지 않다가 `맵 로딩 끝`이 나옵니다.
- 사운드 로딩은 맵 로딩이 완전히 끝난 다음에야 시작됩니다.
- `게임 시작`은 두 로딩을 합한 약 0.8초 뒤에 나옵니다.

시간 순서로 그리면 다음과 같습니다.

```text
시간 →  0초                0.5초          0.8초
Main    [맵 로딩 ───────────][사운드 ──────]게임 시작
         └ 이 동안 Main은 다음 줄로 가지 못하고 멈춰 있음
```

이렇게 한 일이 끝나야 다음 줄로 넘어가는 실행 방식을 **동기**(synchronous)라고 합니다. 지금까지 만든 프로그램은 모두 동기로 실행되었습니다.

동기 방식은 순서가 분명해서 읽기 쉽습니다. 문제는 기다리는 시간입니다. 실제 게임에서 로딩하는 0.8초 동안 프로그램이 멈추면 화면이 굳고, 키 입력도 받지 못하고, 로딩 표시도 움직이지 않습니다. 기다리는 동안에도 다른 일을 할 수 있게 하는 방식이 **비동기**(asynchronous)입니다. 비동기는 오래 걸리는 일을 시작해 두고, 그 일이 끝나기를 기다리는 동안 다른 줄을 실행할 수 있는 실행 방식입니다.

### 20-2 `Task`: 나중에 끝나는 일

비동기의 출발점은 **`Task`**입니다. `Task`는 "시작했지만 아직 끝나지 않았을 수 있는 일"을 나타내는 객체입니다. 음식점에서 주문하면 음식 대신 번호표를 받는 것과 비슷합니다. 번호표를 받은 사람은 카운터 앞에 서 있지 않고 자리로 돌아가 다른 일을 할 수 있습니다. 번호표를 보면 음식이 나왔는지도 알 수 있습니다.

`Task`는 `System.Threading.Tasks` 네임스페이스에 있으므로 `using System.Threading.Tasks;`를 적습니다.

**`Task.Delay(밀리초)`**는 지정한 시간이 지나면 끝나는 `Task`를 돌려주는 메서드입니다. `Thread.Sleep`과 달리 그 자리에서 멈추지 않고, 번호표에 해당하는 `Task`를 바로 돌려줍니다. `Task`의 **`IsCompleted`** 프로퍼티는 그 일이 끝났으면 `True`, 아직이면 `False`입니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static void Main()
    {
        Task t = Task.Delay(300);
        Console.WriteLine("Task를 받았습니다");
        Console.WriteLine($"끝났나? {t.IsCompleted}");

        Thread.Sleep(600);
        Console.WriteLine($"0.6초 뒤 끝났나? {t.IsCompleted}");
    }
}
```

**실행 결과**

```text
Task를 받았습니다
끝났나? False
0.6초 뒤 끝났나? True
```

- `Task.Delay(300)`은 0.3초를 다 기다리지 않고 바로 돌아옵니다. 그래서 `Task를 받았습니다`가 곧바로 나옵니다.
- 받은 직후에는 0.3초가 지나지 않았으므로 `IsCompleted`가 `False`입니다.
- `Thread.Sleep(600)`으로 0.6초를 보낸 뒤에는 `Task`가 끝나 있으므로 `True`입니다.

| 메서드 | 호출하면 | 돌려주는 것 |
|---|---|---|
| `Thread.Sleep(300)` | 0.3초 동안 그 자리에서 멈춤 | 없음 (`void`) |
| `Task.Delay(300)` | 바로 돌아옴 | 0.3초 뒤에 끝나는 `Task` |

`Task`를 받기만 해서는 끝나기를 기다릴 수 없습니다. 위 예제는 시간이 흐르게 하려고 `Thread.Sleep`을 썼지만, 이렇게 하면 다시 멈추는 프로그램이 됩니다. 멈추지 않고 기다리는 방법이 다음 절의 `await`입니다.

### 20-3 `await`와 `async`

**`await`**는 `Task` 앞에 붙여 "이 일이 끝나면 다음 줄부터 이어서 실행하라"고 지시하는 연산자입니다. `await t;`를 만나면 `t`가 끝날 때까지 그 아래 줄은 실행되지 않고, `t`가 끝나면 바로 아래 줄부터 이어집니다.

`await`를 쓰는 메서드에는 선언 앞에 **`async`**를 붙입니다. `async`는 "이 메서드 안에서 `await`를 쓴다"는 표시입니다. `async`를 붙인 메서드를 **비동기 메서드**라고 합니다. `Main`도 비동기 메서드로 만들 수 있으며, 이때는 `static void Main()` 대신 `static async Task Main()`이라고 씁니다. 반환형이 `void`에서 `Task`로 바뀌는 이유는 20-13에서 설명합니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("맵 로딩 시작");
        Task loading = Task.Delay(300);
        Console.WriteLine($"기다리기 전: {loading.IsCompleted}");

        await loading;
        Console.WriteLine($"기다린 뒤: {loading.IsCompleted}");
        Console.WriteLine("맵 로딩 끝");
    }
}
```

**실행 결과**

```text
맵 로딩 시작
기다리기 전: False
기다린 뒤: True
맵 로딩 끝
```

- `await loading;` 아래 줄은 `loading`이 끝난 뒤에 실행되었습니다. 그래서 `기다린 뒤`에서는 `IsCompleted`가 `True`입니다.
- `Thread.Sleep`을 쓰지 않았는데도 0.3초를 기다린 뒤 다음 줄이 실행되었습니다.

`Task`를 변수에 담지 않고 바로 `await`하는 경우가 더 많습니다. 다음 두 코드는 같은 일을 합니다.

```text
Task loading = Task.Delay(300);        await Task.Delay(300);
await loading;
```

`await Task.Delay(300);`과 `Thread.Sleep(300);`은 출력만 보면 차이가 없습니다. 둘 다 0.3초 뒤에 다음 줄이 실행됩니다. 차이는 기다리는 동안 무슨 일이 일어나느냐입니다. `Thread.Sleep`은 프로그램 전체를 세워 두고, `await`는 "끝나면 이어서 하겠다"고 예약만 해 두고 호출한 쪽으로 돌아갑니다. 그 덕분에 기다리는 동안 다른 코드가 실행될 수 있습니다. 이 차이는 20-8, 20-10, 20-11에서 실행 결과로 확인합니다.

### 20-4 `async` 없이 `await`를 쓰면

`await`는 `async`가 붙은 메서드 안에서만 쓸 수 있습니다. `Main`에 `async`를 붙이지 않고 `await`를 쓰면 빌드 오류가 납니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static void Main()
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(300);
        Console.WriteLine("맵 로딩 끝");
    }
}
```

**빌드 오류**

```text
Program.cs(9,9): error CS4033: await' 연산자는 비동기 메서드 내에서만 사용할 수 있습니다. 'async' 한정자로 이 메서드를 표시하고 해당 반환 형식을 'Task'로 변경하세요.
```

- 오류 메시지가 고치는 방법까지 알려 줍니다. 메서드에 `async`를 붙이고 반환형을 `Task`로 바꿉니다.
- `static void Main()`을 `static async Task Main()`으로 고치면 빌드됩니다.
- `async`만 붙이고 `void`를 그대로 두는 `static async void Main()`은 쓰지 않습니다. 이유는 20-13에서 설명합니다.

반대로 `async`를 붙였는데 안에 `await`가 하나도 없으면 어떻게 될까요?

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("게임 시작");
    }
}
```

**실행 결과**

```text
게임 시작
```

- 오류 없이 빌드되고 실행됩니다. `await`가 없으므로 기다리는 곳도 없고, 보통 메서드처럼 처음부터 끝까지 한 번에 실행됩니다.
- Visual Studio 버전에 따라 이 코드에 경고 CS1998이 표시될 수 있습니다. "`async`를 붙였지만 `await`가 없어서 비동기로 실행되는 부분이 없다"는 알림입니다. .NET 10 SDK는 이 경고를 내지 않습니다.
- `async`는 메서드를 비동기로 만들어 주는 마법이 아닙니다. 기다리는 곳은 `await`가 있는 줄뿐이고, `await`가 없으면 동기 메서드와 똑같이 동작합니다.

### 20-5 비동기 메서드 만들기

로딩처럼 기다림이 들어 있는 일은 메서드로 묶어 두면 여러 곳에서 쓸 수 있습니다. 비동기 메서드를 만드는 규칙은 다음과 같습니다.

| 부분 | 쓰는 방법 | 예 |
|---|---|---|
| 선언 | 반환형 앞에 `async` | `static async Task LoadMapAsync()` |
| 반환형 | 돌려줄 값이 없으면 `Task` | `Task` |
| 이름 | 끝에 `Async` | `LoadMapAsync` |
| 본문 | 기다릴 곳에 `await` | `await Task.Delay(300);` |
| 호출 | 앞에 `await` | `await LoadMapAsync();` |

반환형이 `Task`인 메서드는 `return`에 값을 쓰지 않습니다. `void` 메서드처럼 끝까지 실행되면 끝나고, 중간에 끝내려면 `return;`을 씁니다. 메서드가 끝나면 그 메서드가 돌려준 `Task`의 `IsCompleted`가 `True`가 됩니다.

이름 끝의 `Async`는 문법 규칙이 아니라 약속입니다. 이름만 보고 "이 메서드는 `Task`를 돌려주니 `await`해야 한다"는 것을 알 수 있게 붙입니다. .NET이 제공하는 비동기 메서드도 모두 이 약속을 따릅니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("게임 준비");
        await LoadMapAsync();
        Console.WriteLine("게임 시작");
    }

    static async Task LoadMapAsync()
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(300);
        Console.WriteLine("맵 로딩 끝");
    }
}
```

**실행 결과**

```text
게임 준비
맵 로딩 시작
맵 로딩 끝
게임 시작
```

- `await LoadMapAsync();`는 `LoadMapAsync`를 호출하고, 그 메서드가 돌려준 `Task`가 끝날 때까지 기다립니다.
- `LoadMapAsync` 안에서도 `await Task.Delay(300);`로 기다리므로, `맵 로딩 끝`까지 나온 뒤에야 `게임 시작`이 나옵니다.
- 비동기 메서드를 `await`로 부르면 실행 순서가 동기 메서드를 부를 때와 같습니다. 순서를 지키면서도 기다리는 동안 프로그램을 세우지 않는다는 점이 다릅니다.

### 20-6 `await`를 빠뜨리면

비동기 메서드를 호출할 때 `await`를 빠뜨려도 빌드는 됩니다. 대신 경고가 나오고, 실행 순서가 바뀝니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        LoadMapAsync();
        Console.WriteLine("게임 시작");
        await Task.Delay(600);
        Console.WriteLine("Main 끝");
    }

    static async Task LoadMapAsync()
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(300);
        Console.WriteLine("맵 로딩 끝");
    }
}
```

**빌드 경고**

```text
Program.cs(8,9): warning CS4014: 이 호출이 대기되지 않으므로 호출이 완료되기 전에 현재 메서드가 계속 실행됩니다. 호출 결과에 'await' 연산자를 적용해 보세요.
```

**실행 결과**

```text
맵 로딩 시작
게임 시작
맵 로딩 끝
Main 끝
```

- `LoadMapAsync()`는 `맵 로딩 시작`을 출력하고 `await Task.Delay(300);`에서 호출한 쪽으로 돌아옵니다.
- `Main`은 그 `Task`를 기다리지 않으므로 곧바로 `게임 시작`을 출력합니다. 맵이 다 불러와지기 전에 게임이 시작된 것입니다.
- `맵 로딩 끝`은 0.3초 뒤에 나옵니다. 그때 `Main`은 `await Task.Delay(600);`에서 기다리는 중이었기 때문에 출력될 수 있었습니다.

`Main`이 먼저 끝나 버리면 `맵 로딩 끝`은 아예 나오지 않습니다. `Main`의 기다림을 0.1초로 줄여 봅니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        LoadMapAsync();
        Console.WriteLine("게임 시작");
        await Task.Delay(100);
        Console.WriteLine("Main 끝");
    }

    static async Task LoadMapAsync()
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(300);
        Console.WriteLine("맵 로딩 끝");
    }
}
```

**실행 결과**

```text
맵 로딩 시작
게임 시작
Main 끝
```

- `Main`이 0.1초 만에 끝나면 프로그램이 종료됩니다. 0.3초 뒤에 이어질 예정이던 `LoadMapAsync`의 나머지는 실행될 기회가 없습니다.
- 빌드도 되고 오류 메시지도 없는데 결과가 틀립니다. 그래서 경고 CS4014가 나오면 무시하지 말고 호출 앞에 `await`를 붙입니다. `await LoadMapAsync();`로 고치면 20-5와 같은 순서로 출력됩니다.

### 20-7 값을 돌려주는 `Task<T>`

비동기 메서드가 값을 돌려줘야 할 때도 있습니다. 세이브 파일에서 골드를 읽어 오는 메서드라면 읽은 골드를 돌려줘야 합니다. 이때 반환형은 **`Task<T>`**입니다. `T` 자리에는 돌려줄 값의 타입을 씁니다. `int`를 돌려주면 `Task<int>`, `string`을 돌려주면 `Task<string>`입니다. 꺾쇠 안에 타입을 넣는 표기는 Chapter 16의 `List<int>`와 같습니다.

`Task<int>`는 "끝나면 `int` 값이 나오는 번호표"입니다. 이 번호표를 `await`하면 그 자리에 `int` 값이 나옵니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("세이브에서 골드를 읽는 중");
        int gold = await LoadGoldAsync();
        Console.WriteLine($"골드: {gold}");
    }

    static async Task<int> LoadGoldAsync()
    {
        await Task.Delay(300);
        return 500;
    }
}
```

**실행 결과**

```text
세이브에서 골드를 읽는 중
골드: 500
```

- 메서드 안에서는 `return 500;`처럼 `int` 값을 돌려줍니다. 반환형은 `Task<int>`이지만 `return` 뒤에 `Task`를 만들어 쓰지 않습니다. `async`가 그 값을 `Task<int>`에 담아 줍니다.
- 호출하는 쪽에서는 `await LoadGoldAsync()`가 `int` 값 500이 되어 `gold`에 들어갑니다.

`await`를 빠뜨리고 바로 `int` 변수에 담으면 빌드 오류가 납니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        int gold = LoadGoldAsync();
        Console.WriteLine($"골드: {gold}");
    }

    static async Task<int> LoadGoldAsync()
    {
        await Task.Delay(300);
        return 500;
    }
}
```

**빌드 오류**

```text
Program.cs(8,20): error CS0029: 암시적으로 'System.Threading.Tasks.Task<int>' 형식을 'int' 형식으로 변환할 수 없습니다.
```

- `LoadGoldAsync()`가 돌려주는 것은 번호표인 `Task<int>`이고, 골드 값 자체가 아닙니다. 번호표를 `int` 변수에 넣을 수는 없습니다.
- `await`를 붙여야 번호표가 끝날 때까지 기다렸다가 그 안의 `int` 값을 꺼냅니다.

| 식 | 타입 | 뜻 |
|---|---|---|
| `LoadGoldAsync()` | `Task<int>` | 골드를 읽는 일, 아직 끝나지 않았을 수 있음 |
| `await LoadGoldAsync()` | `int` | 그 일이 끝난 뒤 나온 골드 값 |

### 20-8 실행 흐름 따라가기

`await`를 만난 비동기 메서드는 그 자리에서 **호출한 쪽으로 돌아갑니다**. 그리고 기다리던 일이 끝나면 `await` 다음 줄부터 이어서 실행됩니다. 이 흐름을 번호를 붙인 출력으로 따라가 봅니다. 이번에는 `LoadMapAsync()`를 호출하자마자 `await`하지 않고, 돌려받은 `Task`를 변수에 담아 두었다가 나중에 `await`합니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("1. Main 시작");
        Task loading = LoadMapAsync();
        Console.WriteLine("4. 로딩을 맡겨 두고 Main이 계속 진행");
        await loading;
        Console.WriteLine("6. Main 끝");
    }

    static async Task LoadMapAsync()
    {
        Console.WriteLine("2. LoadMapAsync 시작");
        Console.WriteLine("3. 기다림 시작");
        await Task.Delay(300);
        Console.WriteLine("5. 로딩 끝");
    }
}
```

**실행 결과**

```text
1. Main 시작
2. LoadMapAsync 시작
3. 기다림 시작
4. 로딩을 맡겨 두고 Main이 계속 진행
5. 로딩 끝
6. Main 끝
```

| 순서 | 실행되는 곳 | 일어나는 일 |
|---|---|---|
| 1 | `Main` | `1. Main 시작` 출력 |
| 2\~3 | `LoadMapAsync` | 호출되어 첫 `await` 전까지 실행 |
| 돌아옴 | `LoadMapAsync` → `Main` | `await Task.Delay(300)`에서 아직 안 끝난 `Task`를 돌려주고 `Main`으로 돌아감 |
| 4 | `Main` | `loading`에 `Task`가 담기고 다음 줄 실행 |
| 기다림 | `Main` | `await loading`에서 `loading`이 끝나기를 기다림 |
| 5 | `LoadMapAsync` | 0.3초 뒤 `await` 다음 줄부터 이어서 실행, 메서드가 끝나 `loading`도 끝남 |
| 6 | `Main` | `await loading` 다음 줄부터 이어서 실행 |

- 비동기 메서드도 호출되면 처음에는 보통 메서드처럼 바로 실행됩니다. 그래서 2와 3이 4보다 먼저 나옵니다.
- 첫 `await`에서 기다려야 하면, 메서드는 "아직 안 끝났다"는 `Task`를 돌려주고 호출한 쪽으로 돌아갑니다. 4가 5보다 먼저 나온 이유입니다.
- 기다리던 일이 끝나면 `await` 다음 줄부터 이어집니다. 메서드가 처음부터 다시 실행되는 것이 아닙니다.

정리하면 `await`는 "끝날 때까지 여기 서 있어라"가 아니라 "호출한 쪽으로 돌아갔다가, 끝나면 여기서부터 이어서 하라"는 뜻입니다.

### 20-9 `Stopwatch`로 시간 재기

비동기가 실제로 시간을 아껴 주는지 확인하려면 걸린 시간을 재야 합니다. **`Stopwatch`**는 경과 시간을 재는 클래스로, `System.Diagnostics` 네임스페이스에 있습니다.

| 멤버 | 하는 일 |
|---|---|
| `Stopwatch.StartNew()` | 새 스톱워치를 만들고 바로 재기 시작한 뒤 돌려줌 |
| `sw.ElapsedMilliseconds` | 시작한 뒤 지난 시간을 밀리초로 돌려줌 (`long`) |
| `sw.Restart()` | 0으로 되돌리고 다시 재기 시작 |

맵 로딩 0.4초와 사운드 로딩 0.3초를 하나씩 차례로 `await`하고 전체 시간을 잽니다.

```csharp
using System;
using System.Diagnostics;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("[하나씩 기다리기]");
        Stopwatch sw = Stopwatch.StartNew();

        await LoadMapAsync();
        await LoadSoundAsync();

        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task LoadMapAsync()
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(400);
        Console.WriteLine("맵 로딩 끝");
    }

    static async Task LoadSoundAsync()
    {
        Console.WriteLine("사운드 로딩 시작");
        await Task.Delay(300);
        Console.WriteLine("사운드 로딩 끝");
    }
}
```

**실행 결과**

```text
[하나씩 기다리기]
맵 로딩 시작
맵 로딩 끝
사운드 로딩 시작
사운드 로딩 끝
걸린 시간: 약 0.7초
```

- 사운드 로딩은 맵 로딩이 끝난 뒤에 시작되었습니다. 그래서 전체 시간은 0.4초와 0.3초를 더한 약 0.7초입니다.
- `ElapsedMilliseconds`를 그대로 출력하면 712, 724처럼 실행할 때마다 조금씩 다릅니다. `Task.Delay`는 지정한 시간보다 조금 늦게 끝나고, 출력하는 데도 시간이 들기 때문입니다.
- 그래서 0.1초 아래는 버리고 보여 줍니다. `sw.ElapsedMilliseconds / 100`은 정수 나눗셈이라 712가 7이 되고, 이것을 `10.0`으로 나누면 0.7초가 됩니다.
- `Stopwatch`를 만들기 전에 `[하나씩 기다리기]`를 먼저 출력했습니다. 프로그램에서 처음 하는 출력은 준비하는 데 시간이 조금 더 걸리므로, 재는 구간에 넣지 않으려는 것입니다.

`await`를 썼지만 차례로 기다렸기 때문에 시간은 `Thread.Sleep` 두 번과 같습니다. 각 `await`가 앞의 일이 끝나기를 기다린 다음에 다음 일을 시작하기 때문입니다.

```text
시간 →  0초                  0.4초           0.7초
        [맵 로딩 ─────────────][사운드 ────────]
```

### 20-10 먼저 시작하고 나중에 기다리기

맵 로딩과 사운드 로딩은 서로 상관이 없습니다. 맵을 기다리는 동안 사운드 로딩을 시작해 두면 두 기다림이 겹칩니다. 20-8에서 본 것처럼 비동기 메서드는 호출하면 첫 `await`에서 `Task`를 돌려주고 돌아오므로, 두 메서드를 먼저 모두 호출해 `Task`를 받아 두고 그다음에 `await`하면 됩니다.

```csharp
using System;
using System.Diagnostics;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("[먼저 시작하고 나중에 기다리기]");
        Stopwatch sw = Stopwatch.StartNew();

        Task map = LoadMapAsync();
        Task sound = LoadSoundAsync();
        await map;
        await sound;

        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task LoadMapAsync()
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(400);
        Console.WriteLine("맵 로딩 끝");
    }

    static async Task LoadSoundAsync()
    {
        Console.WriteLine("사운드 로딩 시작");
        await Task.Delay(300);
        Console.WriteLine("사운드 로딩 끝");
    }
}
```

**실행 결과**

```text
[먼저 시작하고 나중에 기다리기]
맵 로딩 시작
사운드 로딩 시작
사운드 로딩 끝
맵 로딩 끝
걸린 시간: 약 0.4초
```

- `맵 로딩 시작` 바로 다음에 `사운드 로딩 시작`이 나왔습니다. 맵 로딩이 끝나기 전에 사운드 로딩이 시작된 것입니다.
- 사운드는 0.3초, 맵은 0.4초가 걸리므로 `사운드 로딩 끝`이 먼저 나옵니다.
- 전체 시간은 둘 중 더 오래 걸리는 맵 로딩의 시간인 약 0.4초입니다. 20-9의 0.7초보다 줄었습니다.

```text
시간 →  0초                  0.3초  0.4초
맵      [맵 로딩 ───────────────────]
사운드  [사운드 ─────────────]
        └ 둘 다 0초에 시작했으므로 기다림이 겹침
```

`await map;`에서 0.4초를 기다리는 동안 사운드 로딩도 함께 진행되어 이미 끝났습니다. 그래서 `await sound;`는 기다릴 것이 없어 바로 다음 줄로 넘어갑니다. 이미 끝난 `Task`를 `await`하면 기다리지 않고 바로 이어집니다.

| 방식 | 코드 | 걸린 시간 |
|---|---|---|
| 하나씩 기다리기 | `await LoadMapAsync();` `await LoadSoundAsync();` | 0.4 + 0.3 = 약 0.7초 |
| 먼저 시작하고 나중에 기다리기 | `Task map = ...;` `Task sound = ...;` `await map;` `await sound;` | 더 긴 쪽 = 약 0.4초 |

먼저 시작하는 방식은 두 일이 서로 상관없을 때만 씁니다. 사운드 로딩에 맵 정보가 필요하다면 맵이 끝난 뒤에 시작해야 합니다. 여러 작업을 한꺼번에 기다리는 `Task.WhenAll`과 취소는 Chapter 28에서 다룹니다.

### 20-11 기다리는 동안 다른 일 하기

`Task`를 받아 두면 그 일이 끝나기 전까지 `IsCompleted`를 확인하며 다른 일을 할 수 있습니다. 로딩하는 동안 화면에 점을 하나씩 찍어 "로딩 중"임을 보여 줍니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.Write("맵 로딩 중");
        Task loading = LoadMapAsync();

        while (!loading.IsCompleted)
        {
            Console.Write(".");
            await Task.Delay(200);
        }
        Console.WriteLine();
        Console.WriteLine("맵 로딩 완료");
    }

    static async Task LoadMapAsync()
    {
        await Task.Delay(500);
    }
}
```

**실행 결과**

```text
맵 로딩 중...
맵 로딩 완료
```

- 맵 로딩은 0.5초, 점은 0.2초마다 하나씩 찍힙니다. 0초, 0.2초, 0.4초에 확인할 때는 아직 로딩 중이라 점이 찍히고, 0.6초에 확인할 때는 끝나 있어 반복문을 빠져나옵니다. 그래서 점이 3개입니다.
- 점을 찍는 동안에도 맵 로딩은 진행되었습니다. 반복문 안에서 `Thread.Sleep(200)` 대신 `await Task.Delay(200)`을 썼기 때문에 기다리는 동안 프로그램이 멈추지 않습니다.
- 점 대신 키 입력을 받거나 화면을 다시 그리는 코드를 넣으면, 게임의 로딩 화면처럼 "기다리는 동안에도 반응하는 프로그램"이 됩니다.

반복 조건 `!loading.IsCompleted`는 "아직 끝나지 않았으면"입니다. 반복문을 빠져나온 뒤에는 로딩이 끝나 있으므로 `await loading;`을 따로 쓰지 않았습니다.

### 20-12 비동기 메서드의 예외

비동기 메서드 안에서 예외가 던져지면 그 예외는 메서드가 돌려준 `Task`에 담깁니다. 그리고 그 `Task`를 `await`하는 곳에서 다시 던져집니다. 그래서 Chapter 14에서 배운 `try-catch`를 `await`를 감싸는 자리에 두면 비동기 메서드의 예외를 잡을 수 있습니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        try
        {
            await LoadSaveAsync();
            Console.WriteLine("불러오기 성공");
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine($"불러오기 실패: {ex.Message}");
        }
        Console.WriteLine("게임은 계속됩니다");
    }

    static async Task LoadSaveAsync()
    {
        Console.WriteLine("세이브 파일 확인 중");
        await Task.Delay(200);
        throw new InvalidOperationException("세이브 파일이 망가졌습니다");
    }
}
```

**실행 결과**

```text
세이브 파일 확인 중
불러오기 실패: 세이브 파일이 망가졌습니다
게임은 계속됩니다
```

- `throw`는 `await Task.Delay(200);` 다음 줄, 곧 `LoadSaveAsync`가 이미 `Main`으로 한 번 돌아간 뒤에 실행됩니다. 그런데도 `Main`의 `catch`가 예외를 잡았습니다.
- 예외는 `LoadSaveAsync`가 돌려준 `Task`에 담겨 있다가 `await LoadSaveAsync()`에서 던져집니다. 그래서 `불러오기 성공`은 출력되지 않고 `catch`로 넘어갑니다.
- 예외를 잡았으므로 프로그램은 끝나지 않고 `게임은 계속됩니다`까지 실행됩니다.

`await`를 빠뜨리면 예외를 받을 곳이 없어집니다. 같은 코드에서 `await`만 빼고, `Main`이 끝나기 전에 시간을 충분히 기다려 봅니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        try
        {
            LoadSaveAsync();
            Console.WriteLine("불러오기 성공");
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine($"불러오기 실패: {ex.Message}");
        }
        await Task.Delay(500);
        Console.WriteLine("게임은 계속됩니다");
    }

    static async Task LoadSaveAsync()
    {
        Console.WriteLine("세이브 파일 확인 중");
        await Task.Delay(200);
        throw new InvalidOperationException("세이브 파일이 망가졌습니다");
    }
}
```

**실행 결과**

```text
세이브 파일 확인 중
불러오기 성공
게임은 계속됩니다
```

- 세이브 파일이 망가졌는데 `불러오기 성공`이 출력되었습니다. `LoadSaveAsync()`가 `await Task.Delay(200);`에서 돌아오자마자 다음 줄이 실행되었기 때문입니다.
- 0.2초 뒤에 던져진 예외는 아무도 `await`하지 않는 `Task` 안에 담긴 채 버려집니다. 오류 메시지도 나오지 않습니다.
- 이 코드에도 경고 CS4014가 나옵니다. 예외를 놓치지 않으려면 비동기 메서드는 반드시 `await`합니다.

### 20-13 `async void`를 피하는 이유

비동기 메서드의 반환형으로 `Task` 대신 `void`를 쓸 수도 있습니다. 이런 메서드를 **`async void` 메서드**라고 합니다. 하지만 `async void` 메서드는 번호표를 돌려주지 않습니다. 번호표가 없으니 호출한 쪽에서 끝나기를 기다릴 수 없습니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        await SaveAsync();
        Console.WriteLine("Main 끝");
    }

    static async void SaveAsync()
    {
        await Task.Delay(200);
        Console.WriteLine("저장 끝");
    }
}
```

**빌드 오류**

```text
Program.cs(8,9): error CS4008: void'에 대해 'void'를 사용할 수 없습니다.
```

- `SaveAsync()`의 반환형이 `void`라서 `await`할 대상이 없습니다. 메시지의 뜻은 "`void`는 `await`할 수 없다"입니다.
- `await`를 빼면 빌드는 되지만 20-6처럼 저장이 끝나기 전에 다음 줄이 실행됩니다.

더 큰 문제는 예외입니다. `async void` 메서드에서 난 예외는 담아 둘 `Task`가 없으므로 호출한 쪽의 `try-catch`로 잡을 수 없습니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        try
        {
            LoadSaveAsync();
            Console.WriteLine("호출 끝");
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine($"잡았다: {ex.Message}");
        }
        await Task.Delay(500);
    }

    static async void LoadSaveAsync()
    {
        await Task.Delay(200);
        throw new InvalidOperationException("세이브 파일이 망가졌습니다");
    }
}
```

**실행 결과**

```text
호출 끝
Unhandled exception. System.InvalidOperationException: 세이브 파일이 망가졌습니다
   at Program.LoadSaveAsync() in ...\Program.cs:line 23
```

- `LoadSaveAsync()`는 첫 `await`에서 돌아오므로 `try` 블록은 아무 일 없이 끝나고 `호출 끝`이 출력됩니다.
- 0.2초 뒤에 예외가 던져질 때는 이미 `try` 블록을 빠져나온 뒤입니다. 그래서 `잡았다`는 출력되지 않습니다.
- 담아 둘 `Task`도 없으므로 이 예외는 **처리되지 않은 예외**가 됩니다. Chapter 14에서 본 것처럼 처리되지 않은 예외는 프로그램을 비정상으로 끝냅니다. `in` 뒤의 경로는 프로젝트가 있는 폴더에 따라 다르게 나옵니다.

`static async void Main()`을 쓰지 않는 이유도 같습니다. `Main`이 번호표를 돌려주지 않으면 프로그램을 실행하는 쪽이 `Main`의 비동기 작업이 끝나기를 기다릴 수 없습니다. 그래서 비동기 `Main`은 `static async Task Main()`으로 씁니다.

| 반환형 | `await` 가능 | 예외 | 쓰는 곳 |
|---|---|---|---|
| `async Task` | 가능 | `await`하는 곳의 `try-catch`로 잡힘 | 돌려줄 값이 없는 비동기 메서드 |
| `async Task<T>` | 가능, 결과는 `T` 값 | `await`하는 곳의 `try-catch`로 잡힘 | 값을 돌려주는 비동기 메서드 |
| `async void` | 불가능 | 호출한 쪽에서 잡을 수 없음 | 쓰지 않음 |

반환형을 바꿀 수 없는 특별한 자리에서만 `async void`를 쓰는 경우가 있습니다. 이 과정의 비동기 메서드는 모두 `async Task` 또는 `async Task<T>`로 만듭니다.

### 20-14 파일을 비동기로 읽고 쓰기

파일을 읽고 쓰는 일도 디스크를 기다리는 일이라 시간이 걸립니다. Chapter 15의 `File.WriteAllText`, `File.ReadAllText`에는 비동기 짝이 있습니다. 이름 끝에 `Async`가 붙고, `Task`를 돌려주므로 `await`해서 씁니다.

| 동기 메서드 | 비동기 메서드 | 비동기 메서드의 반환형 |
|---|---|---|
| `File.WriteAllText(path, text)` | `File.WriteAllTextAsync(path, text)` | `Task` |
| `File.ReadAllText(path)` | `File.ReadAllTextAsync(path)` | `Task<string>` |

```csharp
using System;
using System.IO;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        string path = "save.txt";

        await File.WriteAllTextAsync(path, "Hp=100\nGold=500");
        Console.WriteLine("저장 끝");

        string text = await File.ReadAllTextAsync(path);
        Console.WriteLine("불러온 내용:");
        Console.WriteLine(text);
    }
}
```

**실행 결과**

```text
저장 끝
불러온 내용:
Hp=100
Gold=500
```

- `await File.WriteAllTextAsync(...)`는 파일 쓰기가 끝날 때까지 기다린 뒤 `저장 끝`을 출력합니다. 그래서 바로 아래에서 파일을 읽어도 내용이 다 들어 있습니다.
- `File.ReadAllTextAsync`는 `Task<string>`을 돌려주므로 `await`하면 `string`이 나옵니다. 20-7의 `Task<int>`와 같은 규칙입니다.
- 파일이 없거나 폴더가 없을 때 나는 예외도 동기 메서드와 같습니다. `FileNotFoundException`, `DirectoryNotFoundException`이 `await`하는 곳에서 던져지므로 `try-catch`로 `await`를 감싸 처리합니다.

이 예제의 파일은 작아서 동기 메서드와 걸리는 시간이 거의 같습니다. 큰 세이브 파일을 읽거나 게임 도중에 자동 저장할 때 비동기 메서드를 쓰면, 저장하는 동안에도 게임 화면이 멈추지 않습니다.

### 20-15 `Thread.Sleep`과 `Task.Delay`

`Thread.Sleep`과 `Task.Delay`는 둘 다 "잠시 기다리기"에 쓰이지만 하는 일이 다릅니다. 비동기 메서드 안에서 `Thread.Sleep`을 쓰면 어떻게 되는지 20-11의 로딩 점 예제로 확인해 봅니다. `LoadMapAsync` 안의 `await Task.Delay(500);`만 `Thread.Sleep(500);`으로 바꿨습니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.Write("맵 로딩 중");
        Task loading = LoadMapAsync();

        while (!loading.IsCompleted)
        {
            Console.Write(".");
            await Task.Delay(200);
        }
        Console.WriteLine();
        Console.WriteLine("맵 로딩 완료");
    }

    static async Task LoadMapAsync()
    {
        Thread.Sleep(500);
    }
}
```

**실행 결과**

```text
맵 로딩 중
맵 로딩 완료
```

- 점이 하나도 찍히지 않았습니다. 실행해 보면 `맵 로딩 중`이 나온 뒤 0.5초 동안 멈춰 있다가 점 없이 `맵 로딩 완료`가 나옵니다.
- `LoadMapAsync`에는 `await`가 없습니다. 20-4에서 본 것처럼 `await`가 없는 비동기 메서드는 보통 메서드처럼 끝까지 실행됩니다. `Thread.Sleep(500)`이 0.5초 동안 프로그램을 세워 두었다가, 다 끝난 `Task`를 돌려줍니다.
- `Main`이 `Task`를 받았을 때는 이미 `IsCompleted`가 `True`이므로 반복문이 한 번도 실행되지 않습니다.

| | `Thread.Sleep(500)` | `await Task.Delay(500)` |
|---|---|---|
| 기다리는 방식 | 그 자리에서 멈춤 | 호출한 쪽으로 돌아갔다가 끝나면 이어짐 |
| 기다리는 동안 다른 코드 | 실행되지 않음 | 실행될 수 있음 |
| 쓸 수 있는 곳 | 어디서나 | `async` 메서드 안 |
| 필요한 `using` | `System.Threading` | `System.Threading.Tasks` |
| 쓰는 때 | 일부러 프로그램 전체를 잠시 세울 때 | 기다리는 동안 다른 일도 해야 할 때 |

`Thread.Sleep`이 나쁜 메서드인 것은 아닙니다. Chapter 24의 콘솔 게임은 화면을 그리고, 입력을 확인하고, 잠깐 쉬는 일을 반복합니다. 쉬는 동안 할 다른 일이 없으므로 일부러 `Thread.Sleep`으로 한 바퀴마다 잠시 멈춥니다. 반대로 기다리는 동안 다른 일이 진행되어야 하는 곳, 곧 비동기 메서드 안에서는 `await Task.Delay`를 씁니다.

`await` 뒤의 코드를 누가 실행하는지와 Unity에서 다른 점은 Chapter 33에서 다룹니다.

## 연습문제

모든 정답 코드는 `static async Task Main()`으로 시작합니다.

### 쉬움

#### 1. 전투 카운트다운

3, 2, 1을 0.2초 간격으로 한 줄씩 출력한 뒤 `전투 시작!`을 출력하세요. 기다릴 때는 `await Task.Delay(200);`을 쓰세요.

**입력 예**

없음

**출력 예**

```text
3
2
1
전투 시작!
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        for (int i = 3; i >= 1; i--)
        {
            Console.WriteLine(i);
            await Task.Delay(200);
        }
        Console.WriteLine("전투 시작!");
    }
}
```

- `for` 반복문 안에서 `await`를 써도 됩니다. 한 회차의 기다림이 끝나야 다음 회차로 넘어갑니다.

</details>

#### 2. 플레이어 정보 불러오기

0.2초 뒤 `"Jinwoo"`를 돌려주는 `LoadNameAsync`와 0.1초 뒤 `5`를 돌려주는 `LoadLevelAsync`를 만드세요. `Main`에서 두 값을 `await`로 받아 출력하세요.

**입력 예**

없음

**출력 예**

```text
플레이어: Jinwoo (Lv.5)
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        string name = await LoadNameAsync();
        int level = await LoadLevelAsync();
        Console.WriteLine($"플레이어: {name} (Lv.{level})");
    }

    static async Task<string> LoadNameAsync()
    {
        await Task.Delay(200);
        return "Jinwoo";
    }

    static async Task<int> LoadLevelAsync()
    {
        await Task.Delay(100);
        return 5;
    }
}
```

- `string`을 돌려주므로 `Task<string>`, `int`를 돌려주므로 `Task<int>`입니다.
- `await`한 결과는 각각 `string`, `int` 값이라 보통 변수에 담을 수 있습니다.

</details>

#### 3. 빌드 오류 고치기

다음 코드는 빌드되지 않습니다. 오류 번호를 쓰고, 출력 예처럼 실행되도록 고치세요.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static void Main()
    {
        Console.WriteLine("상점 문을 엽니다");
        await Task.Delay(300);
        Console.WriteLine("어서 오세요");
    }
}
```

**입력 예**

없음

**출력 예**

```text
상점 문을 엽니다
어서 오세요
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("상점 문을 엽니다");
        await Task.Delay(300);
        Console.WriteLine("어서 오세요");
    }
}
```

- 오류는 CS4033입니다. `async`가 없는 메서드에서 `await`를 썼기 때문입니다.
- `Main`에 `async`를 붙이고 반환형을 `void`에서 `Task`로 바꿉니다.

</details>

#### 4. 저장 순서 바로잡기

다음 코드는 저장이 끝나기 전에 `게임 종료`를 출력합니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        SaveGameAsync();
        Console.WriteLine("게임 종료");
        await Task.Delay(500);
    }

    static async Task SaveGameAsync()
    {
        Console.WriteLine("저장 시작");
        await Task.Delay(200);
        Console.WriteLine("저장 끝");
    }
}
```

지금 실행 결과는 다음과 같습니다.

```text
저장 시작
게임 종료
저장 끝
```

저장이 끝난 뒤에 `게임 종료`가 나오도록 고치세요. `Main`의 마지막 `await Task.Delay(500);`은 필요 없으면 지우세요.

**입력 예**

없음

**출력 예**

```text
저장 시작
저장 끝
게임 종료
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        await SaveGameAsync();
        Console.WriteLine("게임 종료");
    }

    static async Task SaveGameAsync()
    {
        Console.WriteLine("저장 시작");
        await Task.Delay(200);
        Console.WriteLine("저장 끝");
    }
}
```

- 원래 코드에는 경고 CS4014가 나옵니다. `SaveGameAsync()`를 `await`하지 않아 저장이 끝나기를 기다리지 않았습니다.
- `await SaveGameAsync();`로 고치면 저장이 끝난 뒤에 다음 줄로 갑니다. 이제 `Main`이 저장보다 먼저 끝날 일이 없으므로 마지막 `Task.Delay`는 필요 없습니다.

</details>

#### 5. 포션 구매 실패 처리

`BuyPotionAsync(int gold)`는 0.1초 기다린 뒤 골드가 300 미만이면 `InvalidOperationException`을 던지고, 아니면 `골드 500: 포션을 샀습니다`처럼 출력합니다. `Main`에서 골드 500과 100으로 차례로 호출하고, 예외가 나면 `구매 실패:` 뒤에 예외 메시지를 출력하세요.

**입력 예**

없음

**출력 예**

```text
골드 500: 포션을 샀습니다
구매 실패: 골드가 부족합니다 (보유 100)
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        int[] golds = { 500, 100 };
        foreach (int gold in golds)
        {
            try
            {
                await BuyPotionAsync(gold);
            }
            catch (InvalidOperationException ex)
            {
                Console.WriteLine($"구매 실패: {ex.Message}");
            }
        }
    }

    static async Task BuyPotionAsync(int gold)
    {
        await Task.Delay(100);
        if (gold < 300)
        {
            throw new InvalidOperationException($"골드가 부족합니다 (보유 {gold})");
        }
        Console.WriteLine($"골드 {gold}: 포션을 샀습니다");
    }
}
```

- 예외는 `BuyPotionAsync`가 돌려준 `Task`에 담겼다가 `await BuyPotionAsync(gold)`에서 던져집니다.
- `try-catch`가 반복문 안에 있으므로 한 번 실패해도 다음 골드로 계속 진행합니다.

</details>

### 보통

#### 6. 타자기 효과

문자열을 받아 한 글자씩 0.05초 간격으로 출력하고 마지막에 줄을 바꾸는 `TypeAsync(string text)`를 만드세요. `Main`에서 두 문장을 차례로 출력하세요.

**입력 예**

없음

**출력 예**

```text
슬라임이 나타났다!
용사의 공격! 슬라임에게 12의 피해
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        await TypeAsync("슬라임이 나타났다!");
        await TypeAsync("용사의 공격! 슬라임에게 12의 피해");
    }

    static async Task TypeAsync(string text)
    {
        foreach (char c in text)
        {
            Console.Write(c);
            await Task.Delay(50);
        }
        Console.WriteLine();
    }
}
```

- `foreach (char c in text)`로 문자열을 한 글자씩 꺼내 `Console.Write`로 줄을 바꾸지 않고 출력합니다.
- 두 호출을 모두 `await`하므로 첫 문장이 다 찍힌 뒤에 두 번째 문장이 시작됩니다.

</details>

#### 7. 서버 접속 재시도

`ConnectAsync(int attempt)`는 0.1초 기다린 뒤 접속에 성공하면 `true`, 실패하면 `false`를 돌려줍니다. 서버는 세 번째 시도부터 응답한다고 하고, `attempt`가 3 이상이면 성공으로 만드세요. `Main`에서 최대 3번까지 시도하며 결과를 출력하고, 성공하면 바로 멈추세요. 3번 모두 실패하면 `접속하지 못했습니다`를 출력하세요.

**입력 예**

없음

**출력 예**

```text
1번째 시도: 실패
2번째 시도: 실패
3번째 시도: 성공
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        bool connected = false;
        for (int attempt = 1; attempt <= 3; attempt++)
        {
            connected = await ConnectAsync(attempt);
            if (connected)
            {
                Console.WriteLine($"{attempt}번째 시도: 성공");
                break;
            }
            Console.WriteLine($"{attempt}번째 시도: 실패");
        }

        if (!connected)
        {
            Console.WriteLine("접속하지 못했습니다");
        }
    }

    static async Task<bool> ConnectAsync(int attempt)
    {
        await Task.Delay(100);
        return attempt >= 3;
    }
}
```

- `Task<bool>`을 `await`하면 `bool` 값이 나오므로 바로 `if` 조건에 쓸 수 있습니다.
- `connected`를 반복문 밖에 선언해야 반복문이 끝난 뒤에도 성공 여부를 확인할 수 있습니다. `ConnectAsync`의 조건을 `attempt >= 4`로 바꾸면 세 번 모두 실패하고 `접속하지 못했습니다`가 출력됩니다.

</details>

#### 8. 턴마다 자동 저장

용사의 Hp가 100에서 시작해 턴마다 15씩 줄어듭니다. 3턴 동안 턴이 끝날 때마다 `AutoSaveAsync(int turn, int hp)`를 `await`해서 `autosave.txt`에 `턴=1,Hp=85`처럼 저장하고 `턴 1 자동 저장`을 출력하세요. 3턴이 끝나면 파일을 비동기로 읽어 마지막 저장 내용을 출력하세요.

**입력 예**

없음

**출력 예**

```text
턴 1 자동 저장
턴 2 자동 저장
턴 3 자동 저장
마지막 저장 내용: 턴=3,Hp=55
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        int hp = 100;
        for (int turn = 1; turn <= 3; turn++)
        {
            hp -= 15;
            await AutoSaveAsync(turn, hp);
        }

        string saved = await File.ReadAllTextAsync("autosave.txt");
        Console.WriteLine($"마지막 저장 내용: {saved}");
    }

    static async Task AutoSaveAsync(int turn, int hp)
    {
        await File.WriteAllTextAsync("autosave.txt", $"턴={turn},Hp={hp}");
        Console.WriteLine($"턴 {turn} 자동 저장");
    }
}
```

- `File.WriteAllTextAsync`는 파일 내용을 통째로 바꾸므로 마지막 턴의 내용만 남습니다.
- 저장을 `await`했기 때문에 마지막에 파일을 읽을 때 3턴의 저장이 이미 끝나 있습니다.

</details>

### 어려움

#### 9. 요리 시뮬레이터

수프는 0.3초, 고기는 0.2초, 샐러드는 0.1초 걸립니다. 요리 이름과 걸리는 밀리초를 받아 `수프 시작`, `수프 완성`을 출력하는 `CookAsync(string name, int ms)`를 만드세요. 먼저 세 요리를 하나씩 차례로 만들고 걸린 시간을, 다음에는 세 요리를 모두 먼저 시작한 뒤 기다려 걸린 시간을 `Stopwatch`로 재어 20-9처럼 0.1초 아래는 버리고 출력하세요.

**입력 예**

없음

**출력 예**

```text
[하나씩 요리]
수프 시작
수프 완성
고기 시작
고기 완성
샐러드 시작
샐러드 완성
걸린 시간: 약 0.6초
[한꺼번에 요리]
수프 시작
고기 시작
샐러드 시작
샐러드 완성
고기 완성
수프 완성
걸린 시간: 약 0.3초
```

<details><summary>정답</summary>

```csharp
using System;
using System.Diagnostics;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("[하나씩 요리]");
        Stopwatch sw = Stopwatch.StartNew();
        await CookAsync("수프", 300);
        await CookAsync("고기", 200);
        await CookAsync("샐러드", 100);
        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");

        Console.WriteLine("[한꺼번에 요리]");
        sw.Restart();
        Task soup = CookAsync("수프", 300);
        Task meat = CookAsync("고기", 200);
        Task salad = CookAsync("샐러드", 100);
        await soup;
        await meat;
        await salad;
        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task CookAsync(string name, int ms)
    {
        Console.WriteLine($"{name} 시작");
        await Task.Delay(ms);
        Console.WriteLine($"{name} 완성");
    }
}
```

- 하나씩 요리하면 0.3 + 0.2 + 0.1 = 약 0.6초가 걸립니다.
- 한꺼번에 요리하면 세 요리가 0초에 함께 시작하므로 가장 오래 걸리는 수프의 시간인 약 0.3초가 걸립니다. 완성 순서는 걸리는 시간이 짧은 샐러드, 고기, 수프 순입니다.
- `await soup;`에서 0.3초를 기다리는 동안 고기와 샐러드는 이미 끝나므로 `await meat;`와 `await salad;`는 바로 지나갑니다.

```text
시간 →  0초      0.1초    0.2초    0.3초
수프    [────────────────────────────]
고기    [──────────────────]
샐러드  [────────]
```

</details>

#### 10. 비동기 세이브와 로드

다음 두 메서드를 만드세요.

- `SaveAsync(string path, int gold)`: 파일에 `Gold=500`처럼 저장하고 `Task<bool>`을 돌려줍니다. 성공하면 `저장 성공: save.txt`를 출력하고 `true`, 폴더가 없어 `DirectoryNotFoundException`이 나면 `저장 실패: 폴더가 없습니다`를 출력하고 `false`를 돌려줍니다.
- `LoadAsync(string path)`: 파일을 읽어 `=` 뒤의 골드를 `int`로 바꿔 `불러오기 성공: 골드 500`을 출력하고 `true`를 돌려줍니다. 파일이 없으면 `불러오기 실패: 파일이 없습니다`, 골드가 숫자가 아니면 `불러오기 실패: 내용이 잘못되었습니다`를 출력하고 `false`를 돌려줍니다.

`Main`에서 `save.txt`와 `nofolder` 폴더 안의 `save.txt`에 저장해 보고, `broken.txt`에 `Gold=abc`를 써 둔 뒤 `save.txt`, `missing.txt`, `broken.txt`를 차례로 불러오세요. 마지막에 다섯 결과를 한 줄에 출력하세요. `nofolder` 폴더와 `missing.txt` 파일은 없다고 가정합니다.

**입력 예**

없음

**출력 예**

```text
저장 성공: save.txt
저장 실패: 폴더가 없습니다
불러오기 성공: 골드 500
불러오기 실패: 파일이 없습니다
불러오기 실패: 내용이 잘못되었습니다
결과: True False True False False
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        bool saved = await SaveAsync("save.txt", 500);
        bool savedNoFolder = await SaveAsync(Path.Combine("nofolder", "save.txt"), 500);

        await File.WriteAllTextAsync("broken.txt", "Gold=abc");
        bool loaded = await LoadAsync("save.txt");
        bool loadedMissing = await LoadAsync("missing.txt");
        bool loadedBroken = await LoadAsync("broken.txt");

        Console.WriteLine($"결과: {saved} {savedNoFolder} {loaded} {loadedMissing} {loadedBroken}");
    }

    static async Task<bool> SaveAsync(string path, int gold)
    {
        try
        {
            await File.WriteAllTextAsync(path, $"Gold={gold}");
            Console.WriteLine($"저장 성공: {path}");
            return true;
        }
        catch (DirectoryNotFoundException)
        {
            Console.WriteLine("저장 실패: 폴더가 없습니다");
            return false;
        }
    }

    static async Task<bool> LoadAsync(string path)
    {
        try
        {
            string text = await File.ReadAllTextAsync(path);
            string[] parts = text.Split('=');
            int gold = int.Parse(parts[1]);
            Console.WriteLine($"불러오기 성공: 골드 {gold}");
            return true;
        }
        catch (FileNotFoundException)
        {
            Console.WriteLine("불러오기 실패: 파일이 없습니다");
            return false;
        }
        catch (FormatException)
        {
            Console.WriteLine("불러오기 실패: 내용이 잘못되었습니다");
            return false;
        }
    }
}
```

- `try` 블록 안에서 `await`하므로 파일 메서드가 던진 예외가 바로 그 자리의 `catch`로 갑니다.
- 각 `catch`에서 `false`를 돌려주므로 호출한 쪽은 예외를 다루지 않고 `bool` 값만 보고 성공 여부를 알 수 있습니다.
- `Gold=abc`는 `Split('=')`으로 나눈 뒤 `int.Parse("abc")`에서 `FormatException`이 나서 두 번째 `catch`로 갑니다.

</details>

---

[<< 이전 문서](./19-console-text-rpg.md) / [다음 문서 >>](./21-memory-management.md)

[상위 문서로 돌아가기](./README.md)
