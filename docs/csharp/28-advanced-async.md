# Chapter 28 비동기 심화

## 학습 목표
- 여러 `Task`를 `Task.WhenAll`로 함께 기다리고 결과를 받을 수 있다.
- `Task.WhenAny`로 가장 먼저 끝난 작업을 다룰 수 있다.
- 여러 작업 중 일부가 실패했을 때 예외를 처리할 수 있다.
- `CancellationTokenSource`와 `CancellationToken`으로 작업을 취소할 수 있다.
- 타임아웃을 걸 수 있다.
- 취소와 실패를 구분해 처리할 수 있다.

## 본문

### 28-1 먼저 시작하고 나중에 기다리기 다시 보기

게임을 시작하면 맵, 사운드, 몬스터 정보를 불러와야 합니다. 세 가지는 서로 상관이 없으므로 하나씩 차례로 기다릴 필요가 없습니다. Chapter 20의 20-10처럼 세 비동기 메서드를 먼저 모두 호출해 `Task`를 받아 두고, 그다음에 하나씩 `await`하면 세 기다림이 겹칩니다.

여러 일이 같은 시간대에 함께 진행되는 것을 **동시 실행**이라고 합니다. 동시 실행이라고 해서 컴퓨터가 일을 정확히 같은 순간에 처리한다는 뜻은 아닙니다. 맵을 기다리는 동안 사운드도 기다리는 것처럼, 기다리는 시간이 겹친다는 뜻입니다.

이름과 걸리는 시간을 매개변수로 받는 `LoadAsync` 메서드 하나로 세 가지를 불러옵니다.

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

        Task map = LoadAsync("맵", 400);
        Task sound = LoadAsync("사운드", 300);
        Task monster = LoadAsync("몬스터", 200);
        await map;
        await sound;
        await monster;

        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task LoadAsync(string name, int ms)
    {
        Console.WriteLine($"{name} 로딩 시작");
        await Task.Delay(ms);
        Console.WriteLine($"{name} 로딩 끝");
    }
}
```

**실행 결과**

```text
[먼저 시작하고 나중에 기다리기]
맵 로딩 시작
사운드 로딩 시작
몬스터 로딩 시작
몬스터 로딩 끝
사운드 로딩 끝
맵 로딩 끝
걸린 시간: 약 0.4초
```

- 세 `로딩 시작`이 연달아 나왔습니다. 맵 로딩이 끝나기 전에 사운드와 몬스터 로딩이 이미 시작된 것입니다.
- 가장 짧은 몬스터 로딩이 먼저 끝나고, 가장 긴 맵 로딩이 마지막에 끝납니다.
- 전체 시간은 0.4 + 0.3 + 0.2 = 0.9초가 아니라 가장 긴 맵 로딩의 시간인 약 0.4초입니다.
- 걸린 시간은 Chapter 20의 20-9처럼 0.1초 아래를 버리고 보여 줍니다. 그래야 실행할 때마다 같은 숫자가 나옵니다.

이 방법은 잘 동작하지만 불러올 것이 늘어날수록 코드가 길어집니다. 작업이 3개면 `Task` 변수 3개와 `await` 3줄, 10개면 변수 10개와 `await` 10줄이 필요합니다.

```text
Task map = LoadAsync("맵", 400);         ┐
Task sound = LoadAsync("사운드", 300);   │ 작업마다 변수 하나
Task monster = LoadAsync("몬스터", 200); ┘
await map;                               ┐
await sound;                             │ 작업마다 await 한 줄
await monster;                           ┘
```

하고 싶은 말은 "이 작업들이 모두 끝날 때까지 기다려라" 한 문장입니다. 이것을 한 줄로 쓰는 방법이 `Task.WhenAll`입니다.

### 28-2 `Task.WhenAll`

**`Task.WhenAll`**은 여러 `Task`를 받아서, 그 작업들이 **모두** 끝나면 끝나는 새 `Task`를 하나 돌려주는 메서드입니다. 이 새 `Task`를 `await`하면 모든 작업이 끝날 때까지 기다리게 됩니다.

```text
await Task.WhenAll(작업1, 작업2, 작업3);
      └──────────────┬────────────────┘
          세 작업이 모두 끝나면 끝나는 Task 하나
```

28-1의 프로그램을 `Task.WhenAll`로 바꿉니다. `LoadAsync`를 호출한 결과를 변수에 담지 않고 바로 `Task.WhenAll`의 인자로 넘깁니다.

```csharp
using System;
using System.Diagnostics;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("[Task.WhenAll로 함께 기다리기]");
        Stopwatch sw = Stopwatch.StartNew();

        await Task.WhenAll(LoadAsync("맵", 400), LoadAsync("사운드", 300), LoadAsync("몬스터", 200));

        Console.WriteLine("모든 로딩 완료");
        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task LoadAsync(string name, int ms)
    {
        Console.WriteLine($"{name} 로딩 시작");
        await Task.Delay(ms);
        Console.WriteLine($"{name} 로딩 끝");
    }
}
```

**실행 결과**

```text
[Task.WhenAll로 함께 기다리기]
맵 로딩 시작
사운드 로딩 시작
몬스터 로딩 시작
몬스터 로딩 끝
사운드 로딩 끝
맵 로딩 끝
모든 로딩 완료
걸린 시간: 약 0.4초
```

- 출력 순서와 걸린 시간이 28-1과 같습니다. 변수 3개와 `await` 3줄이 `await Task.WhenAll(...)` 한 줄로 줄었습니다.
- `모든 로딩 완료`는 세 로딩이 모두 끝난 뒤에 나왔습니다. 가장 늦은 맵 로딩이 끝나야 `await Task.WhenAll(...)`이 끝나기 때문입니다.
- 걸린 시간은 가장 긴 작업의 시간인 약 0.4초입니다.

`Task.WhenAll`의 인자를 계산할 때 `LoadAsync`가 왼쪽부터 차례로 호출됩니다. 각 호출은 첫 `await`에서 `Task`를 돌려주고 바로 돌아오므로, 세 로딩은 거의 같은 순간인 0초에 시작합니다.

```text
시간 →   0초         0.2초     0.3초     0.4초
맵       [맵 로딩 ──────────────────────────]
사운드   [사운드 ─────────────────]
몬스터   [몬스터 ──────]
WhenAll  [모두 끝나기를 기다림 ─────────────] → 여기서 await가 끝남
```

이미 `Task` 변수에 담아 둔 작업도 그대로 넘길 수 있습니다. 28-1의 세 `await`는 `await Task.WhenAll(map, sound, monster);` 한 줄로 바꿀 수 있습니다.

`Task.WhenAll`은 작업을 시작하는 메서드가 아니라 기다리는 메서드입니다. 작업은 `LoadAsync(...)`를 호출한 순간 이미 시작되었고, `Task.WhenAll`은 그 작업들이 끝나기를 함께 기다릴 뿐입니다.

### 28-3 결과 받기

`Task<int>`처럼 값을 돌려주는 작업들을 `Task.WhenAll`에 넘기면, `await`의 결과로 **결과 배열**을 받습니다. `Task<int>` 3개를 넘기면 `int[]`가 나오고, `Task<string>` 3개를 넘기면 `string[]`이 나옵니다.

| 넘기는 작업 | `await Task.WhenAll(...)`의 결과 |
|---|---|
| `Task` 여러 개 | 결과 없이 기다리기만 함 |
| `Task<int>` 여러 개 | `int[]` |
| `Task<string>` 여러 개 | `string[]` |

이 배열에서 결과가 들어가는 순서를 확인합니다. 세 몬스터의 수를 세는 작업이 서로 다른 시간에 끝나도록 만들었습니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Task<int> slimes = CountAsync("슬라임", 300, 12);
        Task<int> goblins = CountAsync("고블린", 100, 7);
        Task<int> orcs = CountAsync("오크", 200, 3);

        int[] counts = await Task.WhenAll(slimes, goblins, orcs);

        Console.WriteLine("[결과 배열]");
        Console.WriteLine($"counts[0] = {counts[0]}");
        Console.WriteLine($"counts[1] = {counts[1]}");
        Console.WriteLine($"counts[2] = {counts[2]}");
        Console.WriteLine($"몬스터 합계: {counts[0] + counts[1] + counts[2]}마리");
    }

    static async Task<int> CountAsync(string name, int ms, int count)
    {
        await Task.Delay(ms);
        Console.WriteLine($"{name} 집계 끝: {count}마리");
        return count;
    }
}
```

**실행 결과**

```text
고블린 집계 끝: 7마리
오크 집계 끝: 3마리
슬라임 집계 끝: 12마리
[결과 배열]
counts[0] = 12
counts[1] = 7
counts[2] = 3
몬스터 합계: 22마리
```

- 끝난 순서는 고블린(0.1초), 오크(0.2초), 슬라임(0.3초)입니다.
- 그런데 결과 배열은 슬라임 12, 고블린 7, 오크 3 순서입니다. `Task.WhenAll(slimes, goblins, orcs)`에 넘긴 **인자 순서**와 같습니다.
- 결과 배열의 순서는 끝난 순서와 상관없이 언제나 인자 순서입니다. 그래서 `counts[0]`이 슬라임의 결과라고 믿고 쓸 수 있습니다.

```text
인자 순서    slimes   goblins   orcs
                │        │        │
결과 배열   [   12   ,   7    ,   3   ]
               [0]      [1]      [2]
```

`await Task.WhenAll(...)`이 끝난 뒤에는 각 작업도 이미 끝나 있으므로, `int s = await slimes;`처럼 작업 하나를 다시 `await`해도 기다리지 않고 바로 결과가 나옵니다. 하지만 결과 배열을 쓰면 그럴 필요가 없습니다.

### 28-4 개수가 정해지지 않은 작업

스테이지가 5개라면 스테이지마다 변수를 하나씩 만들 수도 있지만, 스테이지 수가 바뀔 때마다 코드를 고쳐야 합니다. 작업의 수가 정해지지 않았을 때는 반복문으로 작업을 시작하면서 `List<Task<int>>`에 모아 두고, 그 리스트를 `Task.WhenAll`에 통째로 넘깁니다.

`List<T>`의 `T` 자리에 `Task<int>`를 넣었을 뿐이므로, Chapter 16과 25의 `Add`, `Count`, `[i]`를 그대로 씁니다.

```csharp
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("[스테이지 로딩]");
        Stopwatch sw = Stopwatch.StartNew();

        List<Task<int>> tasks = new List<Task<int>>();
        for (int stage = 1; stage <= 5; stage++)
        {
            tasks.Add(LoadStageAsync(stage));
        }
        Console.WriteLine($"시작한 작업: {tasks.Count}개");

        int[] counts = await Task.WhenAll(tasks);

        int total = 0;
        for (int i = 0; i < counts.Length; i++)
        {
            Console.WriteLine($"스테이지 {i + 1}: 몬스터 {counts[i]}마리");
            total += counts[i];
        }
        Console.WriteLine($"전체 몬스터: {total}마리");
        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task<int> LoadStageAsync(int stage)
    {
        await Task.Delay(100 * stage);
        return stage * 3;
    }
}
```

**실행 결과**

```text
[스테이지 로딩]
시작한 작업: 5개
스테이지 1: 몬스터 3마리
스테이지 2: 몬스터 6마리
스테이지 3: 몬스터 9마리
스테이지 4: 몬스터 12마리
스테이지 5: 몬스터 15마리
전체 몬스터: 45마리
걸린 시간: 약 0.5초
```

- 반복문 안에서 `LoadStageAsync(stage)`를 호출하는 순간 그 스테이지의 로딩이 시작되고, 돌려받은 `Task<int>`가 리스트에 들어갑니다. 반복문이 끝나면 5개 작업이 모두 진행 중입니다.
- 스테이지 `n`은 `0.1 × n`초가 걸리므로 각각 0.1\~0.5초가 걸립니다. 다섯 로딩이 겹치므로 전체 시간은 0.1 + 0.2 + 0.3 + 0.4 + 0.5 = 1.5초가 아니라 가장 긴 약 0.5초입니다.
- `Task.WhenAll(tasks)`의 결과 배열도 리스트에 넣은 순서를 따릅니다. 그래서 `counts[i]`는 스테이지 `i + 1`의 결과입니다.

반복문 안에서 `await LoadStageAsync(stage);`라고 쓰면 스테이지 하나가 끝나야 다음 스테이지를 시작하므로 1.5초가 걸립니다. 시작은 반복문에서, 기다리기는 반복문이 끝난 뒤 `Task.WhenAll`에서 하는 것이 요점입니다.

### 28-5 일부가 실패하면

여러 작업 중 하나가 예외를 던지면 어떻게 될까요? Chapter 20의 20-12에서 본 것처럼 비동기 메서드의 예외는 `Task` 안에 담겨 있다가 `await`하는 곳에서 던져집니다. `Task.WhenAll`도 같습니다. 담긴 예외는 `await Task.WhenAll(...)`에서 던져집니다.

중요한 것은 **언제** 던져지는가입니다. 사운드 로딩은 0.1초 만에 실패하고, 맵과 몬스터 로딩은 각각 0.2초, 0.3초 뒤에 성공하도록 만들었습니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Task map = LoadAsync("맵", 200, false);
        Task sound = LoadAsync("사운드", 100, true);
        Task monster = LoadAsync("몬스터", 300, false);

        try
        {
            await Task.WhenAll(map, sound, monster);
            Console.WriteLine("모든 로딩 완료");
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine($"로딩 실패: {ex.Message}");
        }

        Console.WriteLine("[작업별 결과]");
        Task[] tasks = { map, sound, monster };
        string[] names = { "맵", "사운드", "몬스터" };
        for (int i = 0; i < tasks.Length; i++)
        {
            if (tasks[i].IsCompletedSuccessfully)
            {
                Console.WriteLine($"{names[i]}: 성공");
            }
            else if (tasks[i].IsFaulted)
            {
                Console.WriteLine($"{names[i]}: 실패");
            }
        }
    }

    static async Task LoadAsync(string name, int ms, bool broken)
    {
        await Task.Delay(ms);
        if (broken)
        {
            throw new InvalidOperationException($"{name} 파일이 없습니다");
        }
        Console.WriteLine($"{name} 로딩 끝");
    }
}
```

**실행 결과**

```text
맵 로딩 끝
몬스터 로딩 끝
로딩 실패: 사운드 파일이 없습니다
[작업별 결과]
맵: 성공
사운드: 실패
몬스터: 성공
```

- 사운드는 0.1초에 실패했지만 `로딩 실패`는 0.3초에 몬스터 로딩까지 끝난 뒤에 나왔습니다. `Task.WhenAll`은 하나가 실패해도 나머지 작업이 **모두 끝날 때까지** 기다린 다음 예외를 던집니다.
- 맵과 몬스터 로딩은 사운드의 실패와 상관없이 끝까지 진행되어 성공했습니다. 한 작업의 예외가 다른 작업을 멈추지는 않습니다.
- `catch`가 받은 예외는 사운드 로딩이 던진 `InvalidOperationException` 그대로입니다.

`catch`에서는 "무언가 실패했다"는 것만 알 수 있습니다. 어떤 작업이 성공하고 어떤 작업이 실패했는지는 각 `Task`의 상태를 보는 프로퍼티로 확인합니다. `Task[] tasks = { map, sound, monster };`처럼 작업을 배열에 담으면 반복문으로 하나씩 볼 수 있습니다.

| 프로퍼티 | `true`가 되는 때 |
|---|---|
| `IsCompleted` | 성공, 실패, 취소 중 어느 쪽으로든 끝났을 때 |
| `IsCompletedSuccessfully` | 예외 없이 끝났을 때 |
| `IsFaulted` | 예외를 던지고 끝났을 때 |

`IsCompleted`는 Chapter 20의 20-11에서 점을 찍을 때 썼습니다. 실패한 작업도 "끝난" 작업이므로 `IsCompleted`는 `true`입니다. 성공과 실패를 나누려면 `IsCompletedSuccessfully`와 `IsFaulted`를 씁니다.

여러 작업이 실패하면 `await Task.WhenAll(...)`은 그중 가장 먼저 실패한 작업의 예외 하나만 던집니다. 나머지 실패는 `catch`에 오지 않으므로, 실패한 작업을 빠짐없이 알아야 할 때는 위처럼 각 작업의 `IsFaulted`를 확인합니다.

### 28-6 `Task.WhenAny`

`Task.WhenAll`이 "모두 끝날 때까지" 기다린다면, **`Task.WhenAny`**는 "**아무거나 하나** 끝날 때까지" 기다립니다. 여러 작업 중 가장 먼저 끝난 작업이 나오면 바로 끝나고, 그 작업을 알려 줍니다.

같은 게임 서버가 세 곳에 있고, 가장 빨리 응답하는 서버에 접속하려고 합니다. 세 서버에 동시에 접속을 시도하고 가장 먼저 응답한 서버를 고릅니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Task<string> a = ConnectAsync("서버 A", 300);
        Task<string> b = ConnectAsync("서버 B", 100);
        Task<string> c = ConnectAsync("서버 C", 200);

        Task<string> first = await Task.WhenAny(a, b, c);
        string server = await first;

        Console.WriteLine($"가장 빠른 서버: {server}");
        Console.WriteLine($"first와 b는 같은 Task인가: {first == b}");
    }

    static async Task<string> ConnectAsync(string name, int ms)
    {
        await Task.Delay(ms);
        return name;
    }
}
```

**실행 결과**

```text
가장 빠른 서버: 서버 B
first와 b는 같은 Task인가: True
```

- 서버 B가 0.1초로 가장 빠르므로 `await Task.WhenAny(a, b, c)`는 0.1초 뒤에 끝납니다. 서버 A와 C의 응답은 기다리지 않습니다.
- `first == b`가 `True`입니다. `Task.WhenAny`는 새 결과를 만드는 것이 아니라 **가장 먼저 끝난 작업 그 자체**를 돌려줍니다.

`await`가 두 번 나오는 이유는 `Task.WhenAny`가 돌려주는 것이 "작업을 담은 작업"이기 때문입니다.

| 식 | 타입 | 뜻 |
|---|---|---|
| `Task.WhenAny(a, b, c)` | `Task<Task<string>>` | 먼저 끝난 작업을 나중에 알려 줄 `Task` |
| `await Task.WhenAny(a, b, c)` | `Task<string>` | 먼저 끝난 작업, 여기서는 `b` |
| `await first` | `string` | 그 작업의 결과 `"서버 B"` |

첫 번째 `await`는 "어떤 작업이 먼저 끝났는가"를 기다리고, 두 번째 `await`는 그 작업의 결과를 꺼냅니다. `first`는 이미 끝난 작업이므로 두 번째 `await`는 기다리지 않고 바로 결과를 줍니다.

`Task.WhenAll`과 나란히 놓으면 다음과 같습니다.

| | `Task.WhenAll(a, b, c)` | `Task.WhenAny(a, b, c)` |
|---|---|---|
| 끝나는 때 | 모두 끝났을 때 | 하나라도 끝났을 때 |
| `await`의 결과 | 결과 배열 | 가장 먼저 끝난 작업 |
| 걸리는 시간 | 가장 긴 작업의 시간 | 가장 짧은 작업의 시간 |

`Task.WhenAny`는 먼저 끝난 작업을 알려 줄 뿐, 늦은 작업을 멈추지는 않습니다. 이 프로그램에서도 서버 A와 C의 접속 시도는 계속 진행되다가, `Main`이 끝나면서 프로그램과 함께 끝납니다. 타임아웃을 만들 때 이 점이 문제가 됩니다.

### 28-7 `WhenAny`로 타임아웃 만들기

맵 로딩이 너무 오래 걸리면 기다리지 않고 메뉴로 돌아가고 싶습니다. 이처럼 정해 둔 시간 안에 끝나지 않으면 기다리기를 포기하는 것을 **타임아웃**(시간 초과)이라고 합니다.

`Task.Delay(300)`도 0.3초 뒤에 끝나는 `Task`입니다. 로딩 작업과 `Task.Delay(300)`을 `Task.WhenAny`로 경주시키면, 먼저 끝난 쪽으로 타임아웃 여부를 알 수 있습니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Task loading = LoadMapAsync();
        Task timeout = Task.Delay(300);

        Task finished = await Task.WhenAny(loading, timeout);
        if (finished == timeout)
        {
            Console.WriteLine("시간 초과! 로딩을 포기합니다");
        }
        else
        {
            Console.WriteLine("로딩 성공");
        }

        Console.WriteLine("메뉴 화면으로 돌아갑니다");
        await Task.Delay(500);
        Console.WriteLine("프로그램 끝");
    }

    static async Task LoadMapAsync()
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(600);
        Console.WriteLine("맵 로딩 끝");
    }
}
```

**실행 결과**

```text
맵 로딩 시작
시간 초과! 로딩을 포기합니다
메뉴 화면으로 돌아갑니다
맵 로딩 끝
프로그램 끝
```

- 로딩은 0.6초, 타임아웃은 0.3초이므로 `timeout`이 먼저 끝납니다. `finished == timeout`이 참이라 `시간 초과!`가 나왔습니다.
- 그런데 메뉴로 돌아간 뒤에 `맵 로딩 끝`이 나왔습니다. 기다리기는 포기했지만 **로딩 작업 자체는 멈추지 않고** 0.6초까지 계속 진행된 것입니다.

```text
시간 →    0초        0.3초            0.6초       0.8초
loading   [맵 로딩 ─────────────────────] ← 끝까지 계속됨
timeout   [대기 ──────]
Main      [WhenAny ───] 시간 초과, 메뉴 [대기 ─────────────] 프로그램 끝
```

실제 게임이라면 포기한 로딩이 뒤에서 계속 메모리를 쓰고, 다 끝난 뒤에 이미 떠난 화면에 맵을 그리려 할 수도 있습니다. `Task.WhenAny`는 기다리는 쪽만 그만둘 수 있고, 진행 중인 작업에게 "그만해" 하고 알릴 방법은 없습니다. 작업에게 멈추라고 알리는 방법이 취소 토큰입니다.

### 28-8 취소 토큰

진행 중인 작업에게 멈추라고 알리려면 두 쪽이 필요합니다. 멈추라고 **요청하는 쪽**과, 요청이 왔는지 **확인하는 쪽**입니다. .NET은 이 두 쪽을 두 타입으로 나누어 둡니다.

| 타입 | 쓰는 쪽 | 하는 일 |
|---|---|---|
| `CancellationTokenSource` | 요청하는 쪽 | 토큰을 만들고, `Cancel()`로 취소를 요청함 |
| `CancellationToken` | 확인하는 쪽 | `IsCancellationRequested`로 취소 요청이 왔는지 알려 줌 |

`CancellationTokenSource`의 `Token` 프로퍼티가 이 소스에 연결된 **취소 토큰**(`CancellationToken`)입니다. 이 토큰을 작업에게 매개변수로 넘겨주고, 나중에 `Cancel()`을 부르면 그 토큰의 `IsCancellationRequested`가 `true`로 바뀝니다. 두 타입 모두 `System.Threading` 네임스페이스에 있으므로 `using System.Threading;`을 적습니다.

```text
요청하는 쪽: Main                           확인하는 쪽: PatrolAsync
CancellationTokenSource cts                 CancellationToken token
        │                                           │
        │ ── cts.Token을 매개변수로 넘김 ─────────▶  │
        │                                           │
   cts.Cancel() ── "그만해 주세요" ──────────▶  token.IsCancellationRequested
                                                    │ → true가 됨
                                                    │ 확인하고 스스로 멈춤
```

슬라임이 0.2초마다 순찰을 돌다가, 취소 요청이 오면 순찰을 멈추게 합니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        CancellationTokenSource cts = new CancellationTokenSource();
        Task patrol = PatrolAsync(cts.Token);

        await Task.Delay(500);
        Console.WriteLine("취소 요청!");
        cts.Cancel();
        Console.WriteLine($"IsCancellationRequested: {cts.Token.IsCancellationRequested}");

        await patrol;
        Console.WriteLine("Main 끝");
    }

    static async Task PatrolAsync(CancellationToken token)
    {
        int round = 1;
        while (!token.IsCancellationRequested)
        {
            Console.WriteLine($"슬라임 순찰 {round}바퀴");
            round++;
            await Task.Delay(200);
        }
        Console.WriteLine("순찰을 멈춥니다");
    }
}
```

**실행 결과**

```text
슬라임 순찰 1바퀴
슬라임 순찰 2바퀴
슬라임 순찰 3바퀴
취소 요청!
IsCancellationRequested: True
순찰을 멈춥니다
Main 끝
```

- 순찰은 0초, 0.2초, 0.4초에 한 바퀴씩 돌았습니다. 0.5초에 `Main`이 `cts.Cancel()`을 불렀고, 그 즉시 토큰의 `IsCancellationRequested`가 `True`가 되었습니다.
- 0.6초에 `PatrolAsync`가 반복 조건을 확인할 때 `!token.IsCancellationRequested`가 거짓이 되어 반복문을 빠져나왔습니다. 그래서 `순찰을 멈춥니다`가 나왔습니다.
- `await patrol;`은 순찰이 스스로 멈춘 뒤에 끝났고, 마지막으로 `Main 끝`이 나왔습니다.

`cts.Cancel()`이 순찰 코드를 강제로 멈춘 것이 아닙니다. 순찰 코드가 반복할 때마다 토큰을 확인하고 **스스로** 멈췄습니다. 취소 토큰은 "멈춰 달라"는 **요청**일 뿐입니다. `PatrolAsync`가 토큰을 한 번도 확인하지 않는다면 `Cancel()`을 불러도 순찰은 영원히 계속됩니다.

토큰은 몇 번을 넘겨도 모두 같은 `cts`에 연결되어 있습니다. 그래서 `Main`이 `cts.Cancel()`을 한 번 부르면, 그 토큰을 받은 모든 곳에서 `IsCancellationRequested`가 `true`가 됩니다.

### 28-9 `Task.Delay`에 토큰 넘기기

28-8의 순찰은 0.2초를 다 기다린 뒤에야 토큰을 확인했습니다. 기다리는 시간이 3초라면 취소를 요청해도 최대 3초 동안 아무 반응이 없습니다.

`Task.Delay`에는 두 번째 인자로 토큰을 넘길 수 있습니다. `Task.Delay(3000, token)`은 3초를 기다리다가, 그 사이에 취소 요청이 오면 기다리기를 즉시 그만두고 예외를 던집니다. 드래곤이 등장하기를 3초 기다리다가 0.2초 만에 취소해 봅니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        CancellationTokenSource cts = new CancellationTokenSource();
        Task waiting = WaitForBossAsync(cts.Token);

        await Task.Delay(200);
        cts.Cancel();

        await waiting;
        Console.WriteLine("Main 끝");
    }

    static async Task WaitForBossAsync(CancellationToken token)
    {
        Console.WriteLine("드래곤 등장까지 3초 기다립니다");
        await Task.Delay(3000, token);
        Console.WriteLine("드래곤 등장!");
    }
}
```

**실행 결과**

```text
드래곤 등장까지 3초 기다립니다
Unhandled exception. System.Threading.Tasks.TaskCanceledException: A task was canceled.
   at Program.WaitForBossAsync(CancellationToken token) in ...\Program.cs:line 22
   at Program.Main() in ...\Program.cs:line 15
   at Program.<Main>()
```

- 프로그램은 3초가 아니라 0.2초 만에 끝났습니다. `Task.Delay(3000, token)`이 취소 요청을 받고 바로 기다리기를 그만두었습니다.
- 그만두는 방법은 예외입니다. 던져진 예외는 **`TaskCanceledException`**이고, 메시지는 `A task was canceled.`(작업이 취소되었습니다)입니다.
- 예외는 22번째 줄 `await Task.Delay(3000, token);`에서 생겨 `WaitForBossAsync`가 돌려준 `Task`에 담겼다가, 15번째 줄 `await waiting;`에서 `Main`으로 전파되었습니다. 받아 주는 `catch`가 없으므로 프로그램이 멈췄고 `드래곤 등장!`과 `Main 끝`은 나오지 않았습니다.

취소는 예외로 알려지므로 `try-catch`로 받습니다. 이때 `catch`에는 `TaskCanceledException` 대신 그 기반 클래스인 **`OperationCanceledException`**을 씁니다. `OperationCanceledException`은 "취소되어 작업을 그만두었다"는 뜻의 예외이고, `TaskCanceledException`은 그 파생 클래스입니다. 28-10의 `ThrowIfCancellationRequested`도 `OperationCanceledException`을 던지므로, 기반 클래스로 받으면 두 경우를 한 `catch`로 처리할 수 있습니다.

```text
Exception
 └ OperationCanceledException      ← catch는 이것으로
    └ TaskCanceledException        ← Task.Delay(ms, token)이 던지는 것
```

`await waiting;`을 `try-catch`로 감쌉니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        CancellationTokenSource cts = new CancellationTokenSource();
        Task waiting = WaitForBossAsync(cts.Token);

        await Task.Delay(200);
        cts.Cancel();

        try
        {
            await waiting;
        }
        catch (OperationCanceledException ex)
        {
            Console.WriteLine($"취소됨: {ex.Message}");
        }
        Console.WriteLine("Main 끝");
    }

    static async Task WaitForBossAsync(CancellationToken token)
    {
        Console.WriteLine("드래곤 등장까지 3초 기다립니다");
        await Task.Delay(3000, token);
        Console.WriteLine("드래곤 등장!");
    }
}
```

**실행 결과**

```text
드래곤 등장까지 3초 기다립니다
취소됨: A task was canceled.
Main 끝
```

- `catch (OperationCanceledException ex)`가 `TaskCanceledException`을 받았습니다. 파생 클래스의 예외는 기반 클래스의 `catch`로 받을 수 있기 때문입니다.
- 예외를 받았으므로 프로그램은 멈추지 않고 `Main 끝`까지 실행되었습니다.

취소 예외는 프로그램의 잘못을 알리는 예외가 아닙니다. "요청한 대로 그만두었다"는 정상적인 신호이므로, 취소를 요청한 쪽에서 받아서 "취소됨"으로 처리하면 됩니다.

### 28-10 긴 반복에서 취소 확인하기

세이브 파일을 10단계에 나누어 저장한다고 합시다. 한 단계가 0.2초씩 걸리므로 전체는 2초입니다. 저장 도중에 취소 요청이 오면 다음 단계로 넘어가지 않고 멈추게 하려면, 각 단계를 시작하기 전에 토큰을 확인합니다.

토큰을 확인하는 가장 짧은 방법은 **`ThrowIfCancellationRequested()`**입니다. 취소 요청이 와 있으면 `OperationCanceledException`을 던지고, 아니면 아무 일도 하지 않습니다.

```text
token.ThrowIfCancellationRequested();

  취소 요청이 왔는가?
   ├ 아니요 → 아무 일도 없이 다음 줄로
   └ 예     → OperationCanceledException을 던짐
```

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        CancellationTokenSource cts = new CancellationTokenSource();
        Task saving = SaveAsync(cts.Token);

        await Task.Delay(500);
        Console.WriteLine("취소 요청!");
        cts.Cancel();

        try
        {
            await saving;
            Console.WriteLine("저장 완료");
        }
        catch (OperationCanceledException)
        {
            Console.WriteLine("저장이 취소되었습니다");
        }
    }

    static async Task SaveAsync(CancellationToken token)
    {
        for (int step = 1; step <= 10; step++)
        {
            token.ThrowIfCancellationRequested();
            Console.WriteLine($"{step}/10 저장 중");
            await Task.Delay(200);
        }
    }
}
```

**실행 결과**

```text
1/10 저장 중
2/10 저장 중
3/10 저장 중
취소 요청!
저장이 취소되었습니다
```

- 0초, 0.2초, 0.4초에 시작한 1\~3단계는 시작할 때 취소 요청이 없었으므로 그대로 진행되었습니다.
- 0.5초에 취소를 요청했지만 3단계의 `Task.Delay(200)`은 0.6초까지 그대로 기다렸습니다. 이 `Task.Delay`에는 토큰을 넘기지 않았기 때문입니다.
- 0.6초에 4단계를 시작하려고 `ThrowIfCancellationRequested()`를 부르자 예외가 던져져 반복문이 멈췄습니다. `Main`의 `catch`가 받아 `저장이 취소되었습니다`가 나왔습니다.

이 프로그램은 단계와 단계 사이에서만 취소를 확인합니다. 한 단계 안의 기다리기까지 바로 멈추게 하려면 `await Task.Delay(200, token);`처럼 기다리는 곳에도 토큰을 넘깁니다. 두 방법은 함께 쓸 수 있습니다.

예외를 던지는 대신 `IsCancellationRequested`를 확인하고 직접 `return`하는 방법도 있습니다. 멈추기 전에 정리할 일이 있을 때 씁니다.

```csharp
if (token.IsCancellationRequested)
{
    // 쓰다 만 임시 저장 파일을 지우는 정리 코드
    return;
}
```

| 방법 | 멈춘 뒤 `Task`의 상태 | 호출한 쪽이 아는 것 |
|---|---|---|
| `token.ThrowIfCancellationRequested();` | 취소됨 | `await`에서 `OperationCanceledException`이 나므로 취소된 줄 앎 |
| `if (token.IsCancellationRequested) { 정리; return; }` | 성공 | 예외가 없으므로 정상으로 끝난 줄 앎 |

`return`으로 멈추면 호출한 쪽은 저장이 끝까지 된 것인지 중간에 멈춘 것인지 구분할 수 없습니다. 위 프로그램에서 `ThrowIfCancellationRequested()` 대신 `return`을 쓰면 `저장 완료`가 출력됩니다. 그래서 정리를 한 뒤에도 취소를 알려야 한다면 `return` 자리에 `token.ThrowIfCancellationRequested();`를 써서 예외를 던집니다.

### 28-11 `CancelAfter`로 타임아웃

28-9와 28-10에서는 `Main`이 `Task.Delay`로 시간을 잰 뒤 직접 `Cancel()`을 불렀습니다. 타임아웃이 목적이라면 **`CancelAfter(밀리초)`**가 더 간단합니다. `cts.CancelAfter(300)`은 "지금부터 0.3초 뒤에 `Cancel()`을 불러 달라"는 예약입니다.

`CancellationTokenSource`는 `CancelAfter`의 시간을 재기 위해 타이머 같은 자원을 붙잡고 있으므로, 다 쓰면 `Dispose()`로 정리해야 하는 `IDisposable` 타입입니다. 그래서 Chapter 21의 21-11처럼 `using` 문으로 만듭니다.

28-7의 맵 로딩을 취소 토큰으로 다시 만듭니다. 로딩은 0.6초, 타임아웃은 0.3초로 28-7과 같습니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            cts.CancelAfter(300);
            try
            {
                await LoadMapAsync(cts.Token);
                Console.WriteLine("로딩 성공");
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("시간 초과! 로딩을 포기합니다");
            }
        }

        Console.WriteLine("메뉴 화면으로 돌아갑니다");
        await Task.Delay(500);
        Console.WriteLine("프로그램 끝");
    }

    static async Task LoadMapAsync(CancellationToken token)
    {
        Console.WriteLine("맵 로딩 시작");
        await Task.Delay(600, token);
        Console.WriteLine("맵 로딩 끝");
    }
}
```

**실행 결과**

```text
맵 로딩 시작
시간 초과! 로딩을 포기합니다
메뉴 화면으로 돌아갑니다
프로그램 끝
```

- 0.3초에 `CancelAfter`가 예약한 취소가 일어나 `Task.Delay(600, token)`이 예외를 던졌고, `catch`에서 `시간 초과!`가 나왔습니다.
- 28-7과 달리 `맵 로딩 끝`이 나오지 않았습니다. 메뉴로 돌아간 뒤 0.5초를 더 기다렸는데도 나오지 않았으므로, 로딩 작업이 0.3초에 **실제로 멈춘** 것입니다.
- `using` 블록을 빠져나올 때 `cts`가 정리되었습니다.

| | 28-7 `WhenAny` 타임아웃 | 28-11 `CancelAfter` 타임아웃 |
|---|---|---|
| 기다리는 쪽 | 0.3초에 기다리기를 그만둠 | 0.3초에 기다리기를 그만둠 |
| 작업 | 0.6초까지 계속 진행됨 | 0.3초에 멈춤 |
| 작업이 알아야 하는 것 | 없음 | 토큰을 받아서 확인해야 함 |

`WhenAny` 타임아웃은 작업 코드를 고칠 수 없을 때도 쓸 수 있지만 작업을 멈추지 못합니다. 작업이 토큰을 받도록 만들 수 있다면 `CancelAfter`로 작업까지 멈추게 합니다.

### 28-12 `WhenAll`과 취소

토큰 하나를 여러 작업에 함께 넘길 수 있습니다. 취소 요청은 그 토큰을 받은 **모든** 작업에 동시에 전달되므로, 타임아웃 하나로 여러 로딩을 한꺼번에 멈출 수 있습니다.

세 로딩에 같은 토큰을 넘기고 제한 시간을 0.4초로 둡니다. 맵은 0.2초, 사운드는 0.6초, 몬스터는 0.8초가 걸립니다.

```csharp
using System;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("[로딩 제한 시간 0.4초]");
        Stopwatch sw = Stopwatch.StartNew();

        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            cts.CancelAfter(400);
            Task map = LoadAsync("맵", 200, cts.Token);
            Task sound = LoadAsync("사운드", 600, cts.Token);
            Task monster = LoadAsync("몬스터", 800, cts.Token);

            try
            {
                await Task.WhenAll(map, sound, monster);
                Console.WriteLine("모든 로딩 완료");
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("시간 초과로 로딩을 취소했습니다");
            }
            Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");

            Console.WriteLine($"맵     성공: {map.IsCompletedSuccessfully}, 취소: {map.IsCanceled}");
            Console.WriteLine($"사운드 성공: {sound.IsCompletedSuccessfully}, 취소: {sound.IsCanceled}");
            Console.WriteLine($"몬스터 성공: {monster.IsCompletedSuccessfully}, 취소: {monster.IsCanceled}");
        }
    }

    static async Task LoadAsync(string name, int ms, CancellationToken token)
    {
        await Task.Delay(ms, token);
        Console.WriteLine($"{name} 로딩 끝");
    }
}
```

**실행 결과**

```text
[로딩 제한 시간 0.4초]
맵 로딩 끝
시간 초과로 로딩을 취소했습니다
걸린 시간: 약 0.4초
맵     성공: True, 취소: False
사운드 성공: False, 취소: True
몬스터 성공: False, 취소: True
```

- 맵은 0.2초에 제한 시간 안에 끝났으므로 성공했습니다. 취소 요청은 이미 끝난 작업을 되돌리지 않습니다.
- 0.4초에 취소가 일어나자 사운드와 몬스터가 **함께** 멈췄습니다. 둘 다 `로딩 끝`이 나오지 않았고, 걸린 시간도 0.8초가 아니라 약 0.4초입니다.
- 실패한 작업 없이 취소된 작업만 있으면 `await Task.WhenAll(...)`은 `OperationCanceledException`을 던집니다. 실패한 작업이 함께 있으면 실패 쪽의 예외가 던져집니다.

새로 나온 **`IsCanceled`**는 작업이 취소로 끝났을 때 `true`인 프로퍼티입니다. 28-5의 표에 더하면 작업이 끝나는 세 가지 방법이 모두 나옵니다.

| 끝난 방법 | 프로퍼티 | `await`했을 때 |
|---|---|---|
| 성공 | `IsCompletedSuccessfully` | 결과가 나옴 |
| 실패 | `IsFaulted` | 담긴 예외가 던져짐 |
| 취소 | `IsCanceled` | `OperationCanceledException`이 던져짐 |

```text
시간 →   0초      0.2초     0.4초     0.6초     0.8초
맵       [맵 ──────] 성공
사운드   [사운드 ────────────]✕ 취소 (0.6초까지 가지 않음)
몬스터   [몬스터 ────────────]✕ 취소 (0.8초까지 가지 않음)
                             ↑ CancelAfter(400)
```

### 28-13 실패와 취소 구분하기

비동기 작업이 끝나지 못하는 이유는 두 가지입니다. 파일이 깨졌거나 서버가 오류를 돌려주는 **실패**와, 제한 시간이 지났거나 사용자가 그만두라고 한 **취소**입니다. 둘은 처리가 다릅니다. 실패는 원인을 보여 주고 고쳐야 하지만, 취소는 요청한 대로 된 것이므로 조용히 넘어가면 됩니다.

`catch`를 두 개 두어 둘을 나눕니다. `TryLoadAsync`는 로딩 하나를 제한 시간 0.5초로 실행하고 결과를 출력합니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        await TryLoadAsync("맵", 200, false);
        await TryLoadAsync("사운드", 200, true);
        await TryLoadAsync("몬스터", 800, false);
    }

    static async Task TryLoadAsync(string name, int ms, bool broken)
    {
        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            cts.CancelAfter(500);
            try
            {
                await LoadAsync(name, ms, broken, cts.Token);
                Console.WriteLine($"{name}: 완료");
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine($"{name}: 취소됨");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"{name}: 실패: {ex.Message}");
            }
        }
    }

    static async Task LoadAsync(string name, int ms, bool broken, CancellationToken token)
    {
        await Task.Delay(ms, token);
        if (broken)
        {
            throw new InvalidOperationException($"{name} 파일이 손상되었습니다");
        }
    }
}
```

**실행 결과**

```text
맵: 완료
사운드: 실패: 사운드 파일이 손상되었습니다
몬스터: 취소됨
```

- 맵은 0.2초에 문제없이 끝나 `완료`가 나왔습니다.
- 사운드는 0.2초 뒤에 `InvalidOperationException`을 던졌습니다. 이 예외는 `OperationCanceledException`이 아니므로 첫 번째 `catch`를 지나쳐 두 번째 `catch (Exception ex)`가 받았습니다.
- 몬스터는 0.8초가 걸리는데 0.5초에 취소되어 `TaskCanceledException`이 던져졌고, 첫 번째 `catch`가 받았습니다.

`catch`의 순서가 중요합니다. Chapter 14의 14-5처럼 `catch`는 위에서부터 차례로 맞는 것을 찾습니다. `OperationCanceledException`도 `Exception`의 파생 클래스이므로, `catch (Exception ex)`를 위에 두면 취소까지 모두 그쪽으로 가 버립니다. 그래서 순서를 바꾸면 컴파일러가 빌드를 막습니다.

**빌드 오류**

```text
Program.cs(28,20): error CS0160: 이전의 catch 절에서 이 형식이나 상위 형식('Exception')의 예외를 모두 catch합니다.
```

```text
catch (OperationCanceledException)   ← 좁은 것 먼저: 취소
catch (Exception ex)                 ← 넓은 것 나중: 나머지 모든 실패
```

### 28-14 토큰을 끝까지 전달하기

실제 프로그램에서는 메서드가 다른 메서드를 부르고, 그 메서드가 또 다른 메서드를 부릅니다. 취소가 제대로 되려면 토큰이 맨 아래에서 실제로 기다리는 곳까지 **끝까지** 전달되어야 합니다.

```text
Main ──cts.Token──▶ LoadAllAsync(token) ──token──▶ LoadStageAsync(i, token) ──token──▶ Task.Delay(ms, token)
```

이 사슬에서 한 군데만 빠져도 취소는 동작하지 않습니다. 다음 프로그램은 `LoadStageAsync`가 토큰을 받기는 하지만 `Task.Delay`에 넘기지 않습니다. 제한 시간은 0.5초입니다.

```csharp
using System;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Console.WriteLine("[로딩 제한 시간 0.5초]");
        Stopwatch sw = Stopwatch.StartNew();

        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            cts.CancelAfter(500);
            try
            {
                await LoadAllAsync(cts.Token);
                Console.WriteLine("전체 로딩 완료");
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("로딩 취소됨");
            }
        }
        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task LoadAllAsync(CancellationToken token)
    {
        for (int stage = 1; stage <= 5; stage++)
        {
            await LoadStageAsync(stage, token);
        }
    }

    static async Task LoadStageAsync(int stage, CancellationToken token)
    {
        await Task.Delay(200);
        Console.WriteLine($"스테이지 {stage} 로딩 끝");
    }
}
```

**실행 결과**

```text
[로딩 제한 시간 0.5초]
스테이지 1 로딩 끝
스테이지 2 로딩 끝
스테이지 3 로딩 끝
스테이지 4 로딩 끝
스테이지 5 로딩 끝
전체 로딩 완료
걸린 시간: 약 1초
```

- 0.5초에 취소가 요청되었지만 스테이지 5까지 모두 로딩되었고 `전체 로딩 완료`가 나왔습니다. 걸린 시간도 0.2초 × 5 = 약 1초입니다. 계산 결과 1.0은 `1`로 출력됩니다.
- `Main`과 `LoadAllAsync`는 토큰을 잘 넘겼습니다. 하지만 마지막 `Task.Delay(200)`에 토큰이 없어서, 토큰을 확인하는 곳이 한 군데도 없습니다.
- 빌드 오류도 경고도 나지 않습니다. 토큰 매개변수를 받아 놓고 쓰지 않아도 컴파일러는 알려 주지 않으므로, 직접 확인해야 합니다.

`LoadStageAsync`의 한 줄만 고칩니다.

```csharp
await Task.Delay(200, token);
```

**실행 결과**

```text
[로딩 제한 시간 0.5초]
스테이지 1 로딩 끝
스테이지 2 로딩 끝
로딩 취소됨
걸린 시간: 약 0.5초
```

- 스테이지 3을 기다리던 0.5초에 `Task.Delay(200, token)`이 취소 예외를 던졌습니다.
- 예외는 `LoadStageAsync` → `LoadAllAsync` → `Main`으로 전파되었습니다. 중간의 `LoadAllAsync`는 `catch`가 없으므로 반복문이 그 자리에서 끝나고 스테이지 4, 5는 시작하지도 않았습니다.

토큰을 받는 메서드를 만들 때는 두 가지를 지킵니다.

- 토큰은 **마지막 매개변수**로 받습니다. `LoadStageAsync(int stage, CancellationToken token)`처럼 씁니다. .NET의 메서드도 `Task.Delay(ms, token)`처럼 토큰을 맨 뒤에 받으므로 같은 모양으로 맞춥니다.
- 받은 토큰은 안에서 부르는 비동기 메서드에 **모두** 넘기거나, 반복할 때마다 확인합니다. 토큰을 받기만 하고 쓰지 않는 메서드가 하나라도 있으면 그 아래는 취소되지 않습니다.

Unity에서 오브젝트가 파괴될 때 자동으로 취소되는 토큰은 Chapter 33에서 다룹니다.

### 28-15 자주 하는 실수

`Task.WhenAll`, `Task.WhenAny`, 취소 토큰을 쓸 때 자주 하는 실수를 모았습니다.

| 실수 | 일어나는 일 | 고치는 법 |
|---|---|---|
| 토큰을 받고 넘기지 않음 | 취소를 요청해도 작업이 멈추지 않음 | 아래 메서드와 `Task.Delay`에 끝까지 넘김 |
| `await` 없이 `Task.WhenAll` 호출 | 기다리지 않고 바로 다음 줄로 넘어감, 경고 CS4014 | `await Task.WhenAll(...)` |
| `.Result`나 `.Wait()`로 기다림 | 끝날 때까지 프로그램이 멈춰 섬 | `await`로 기다림 |
| 너무 많은 작업을 한꺼번에 시작 | 서버나 파일에 요청이 몰려 실패가 늘어남 | 몇 개씩 나누어 `WhenAll` |

두 번째 실수를 직접 봅니다. `Task.WhenAll`이 돌려준 `Task`를 `await`하지 않았습니다.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Task.WhenAll(LoadAsync("맵", 200), LoadAsync("사운드", 100));
        Console.WriteLine("모든 로딩 완료");

        await Task.Delay(400);
        Console.WriteLine("프로그램 끝");
    }

    static async Task LoadAsync(string name, int ms)
    {
        await Task.Delay(ms);
        Console.WriteLine($"{name} 로딩 끝");
    }
}
```

**빌드 경고**

```text
Program.cs(8,9): warning CS4014: 이 호출이 대기되지 않으므로 호출이 완료되기 전에 현재 메서드가 계속 실행됩니다. 호출 결과에 'await' 연산자를 적용해 보세요.
```

**실행 결과**

```text
모든 로딩 완료
사운드 로딩 끝
맵 로딩 끝
프로그램 끝
```

- 로딩이 하나도 끝나기 전에 `모든 로딩 완료`가 나왔습니다. `Task.WhenAll(...)`은 "모두 끝나면 끝나는 `Task`"를 만들어 돌려줄 뿐이고, 기다리는 것은 `await`입니다.
- Chapter 20의 20-6에서 본 것과 같은 경고 CS4014가 나옵니다. 이 경고는 `await`를 빠뜨렸다는 신호이므로 무시하지 않습니다.

`.Result`와 `.Wait()`는 `Task`가 끝날 때까지 그 자리에서 프로그램을 멈춰 세우는 멤버입니다. `Thread.Sleep`처럼 기다리는 동안 아무 일도 못 하게 되므로 이 과정에서는 쓰지 않고, 항상 `await`로 기다립니다.

작업 수에도 한계가 있습니다. 28-4처럼 반복문으로 작업을 시작하면 1000개도 쉽게 시작할 수 있지만, 서버 하나에 요청 1000개를 동시에 보내면 서버가 요청을 거절하거나 느려집니다. 작업이 많을 때는 10개씩 시작해서 `await Task.WhenAll(...)`로 기다리고, 그다음 10개를 시작하는 식으로 나눕니다.

## 연습문제

### 쉬움

#### 1. 포션 제작과 검 강화

포션 제작(0.3초)과 검 강화(0.2초)를 `Task.WhenAll`로 동시에 진행하고, 끝난 작업마다 `완료`를 출력한 뒤 걸린 시간을 출력하세요. 작업 하나는 이름과 밀리초를 받는 `CraftAsync(string name, int ms)`로 만듭니다.

**입력 예**

없음

**출력 예**

```text
[제작 시작]
검 강화 완료
포션 완료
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
        Console.WriteLine("[제작 시작]");
        Stopwatch sw = Stopwatch.StartNew();

        await Task.WhenAll(CraftAsync("포션", 300), CraftAsync("검 강화", 200));

        Console.WriteLine($"걸린 시간: 약 {sw.ElapsedMilliseconds / 100 / 10.0}초");
    }

    static async Task CraftAsync(string name, int ms)
    {
        await Task.Delay(ms);
        Console.WriteLine($"{name} 완료");
    }
}
```

두 작업이 0초에 함께 시작하므로 짧은 검 강화가 먼저 끝나고, 전체 시간은 더 긴 포션 제작의 0.3초입니다.

</details>

#### 2. 사냥 경험치 합계

슬라임(0.3초, 경험치 10), 고블린(0.1초, 경험치 25), 오크(0.2초, 경험치 40)를 동시에 사냥합니다. `Task<int>`를 돌려주는 `HuntAsync(int ms, int exp)`를 만들고, `Task.WhenAll`의 결과 배열로 몬스터별 경험치를 `슬라임, 고블린, 오크` 순서로 출력한 뒤 합계를 출력하세요.

**입력 예**

없음

**출력 예**

```text
슬라임: 10
고블린: 25
오크: 40
총 경험치: 75
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Task<int> slime = HuntAsync(300, 10);
        Task<int> goblin = HuntAsync(100, 25);
        Task<int> orc = HuntAsync(200, 40);

        int[] exps = await Task.WhenAll(slime, goblin, orc);

        Console.WriteLine($"슬라임: {exps[0]}");
        Console.WriteLine($"고블린: {exps[1]}");
        Console.WriteLine($"오크: {exps[2]}");
        Console.WriteLine($"총 경험치: {exps[0] + exps[1] + exps[2]}");
    }

    static async Task<int> HuntAsync(int ms, int exp)
    {
        await Task.Delay(ms);
        return exp;
    }
}
```

고블린이 가장 먼저 끝나지만 결과 배열은 `Task.WhenAll`에 넘긴 순서를 따르므로 `exps[0]`은 언제나 슬라임의 경험치입니다.

</details>

#### 3. 보물 상자 열기

상자 1\~4를 반복문으로 동시에 엽니다. 상자 `n`은 `0.1 × (5 - n)`초 뒤에 `n × 100` 골드를 줍니다. 작업을 `List<Task<int>>`에 모아 `Task.WhenAll`로 기다린 뒤, 상자 번호 순서로 골드와 합계를 출력하세요.

**입력 예**

없음

**출력 예**

```text
상자 1: 100 골드
상자 2: 200 골드
상자 3: 300 골드
상자 4: 400 골드
합계: 1000 골드
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        List<Task<int>> tasks = new List<Task<int>>();
        for (int box = 1; box <= 4; box++)
        {
            tasks.Add(OpenBoxAsync(box));
        }

        int[] golds = await Task.WhenAll(tasks);

        int total = 0;
        for (int i = 0; i < golds.Length; i++)
        {
            Console.WriteLine($"상자 {i + 1}: {golds[i]} 골드");
            total += golds[i];
        }
        Console.WriteLine($"합계: {total} 골드");
    }

    static async Task<int> OpenBoxAsync(int box)
    {
        await Task.Delay(100 * (5 - box));
        return box * 100;
    }
}
```

상자 4가 가장 먼저 열리지만 결과 배열은 리스트에 넣은 순서이므로 상자 1부터 출력됩니다.

</details>

#### 4. 가장 빠른 몬스터

슬라임(0.4초), 박쥐(0.15초), 고블린(0.25초)이 동시에 달립니다. 도착하면 이름을 돌려주는 `RunAsync(string name, int ms)`를 만들고, `Task.WhenAny`로 가장 먼저 도착한 몬스터의 이름을 출력하세요.

**입력 예**

없음

**출력 예**

```text
가장 먼저 도착: 박쥐
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        Task<string> slime = RunAsync("슬라임", 400);
        Task<string> bat = RunAsync("박쥐", 150);
        Task<string> goblin = RunAsync("고블린", 250);

        Task<string> first = await Task.WhenAny(slime, bat, goblin);
        string winner = await first;

        Console.WriteLine($"가장 먼저 도착: {winner}");
    }

    static async Task<string> RunAsync(string name, int ms)
    {
        await Task.Delay(ms);
        return name;
    }
}
```

첫 번째 `await`는 가장 먼저 끝난 작업 `bat`을 주고, 두 번째 `await`가 그 작업의 결과 `"박쥐"`를 꺼냅니다.

</details>

#### 5. 방패 효과 취소

방패 효과가 1초 동안 지속되도록 `Task.Delay(1000, token)`으로 기다립니다. `CancelAfter(200)`으로 0.2초 뒤에 취소하고, 취소되면 `방패 효과가 취소되었습니다`를 출력하세요. `CancellationTokenSource`는 `using` 문으로 만듭니다.

**입력 예**

없음

**출력 예**

```text
방패 효과 1초 시작
방패 효과가 취소되었습니다
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            cts.CancelAfter(200);
            try
            {
                Console.WriteLine("방패 효과 1초 시작");
                await Task.Delay(1000, cts.Token);
                Console.WriteLine("방패 효과 끝");
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("방패 효과가 취소되었습니다");
            }
        }
    }
}
```

0.2초에 취소가 일어나면 `Task.Delay`가 `TaskCanceledException`을 던지고, 그 기반 클래스인 `OperationCanceledException`의 `catch`가 받습니다. `방패 효과 끝`은 출력되지 않습니다.

</details>

### 보통

#### 6. 실패한 작업 찾기

맵, 사운드, 몬스터, 이펙트 4개를 동시에 불러옵니다. 걸리는 시간은 각각 0.1, 0.2, 0.15, 0.25초이고, 사운드와 이펙트는 끝날 때 `InvalidOperationException("이름 파일이 없습니다")`를 던집니다. 이름, 시간, 실패 여부를 배열에 담고 반복문으로 작업을 `List<Task>`에 모으세요. `Task.WhenAll`이 던진 예외의 메시지를 출력한 뒤, 실패한 작업의 이름을 모두 출력하고 성공과 실패의 개수를 출력하세요.

**입력 예**

없음

**출력 예**

```text
오류: 사운드 파일이 없습니다
실패한 작업: 사운드
실패한 작업: 이펙트
성공 2개, 실패 2개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        string[] names = { "맵", "사운드", "몬스터", "이펙트" };
        int[] times = { 100, 200, 150, 250 };
        bool[] broken = { false, true, false, true };

        List<Task> tasks = new List<Task>();
        for (int i = 0; i < names.Length; i++)
        {
            tasks.Add(LoadAsync(names[i], times[i], broken[i]));
        }

        try
        {
            await Task.WhenAll(tasks);
            Console.WriteLine("모든 로딩 완료");
        }
        catch (InvalidOperationException ex)
        {
            Console.WriteLine($"오류: {ex.Message}");
        }

        int failed = 0;
        for (int i = 0; i < tasks.Count; i++)
        {
            if (tasks[i].IsFaulted)
            {
                Console.WriteLine($"실패한 작업: {names[i]}");
                failed++;
            }
        }
        Console.WriteLine($"성공 {tasks.Count - failed}개, 실패 {failed}개");
    }

    static async Task LoadAsync(string name, int ms, bool broken)
    {
        await Task.Delay(ms);
        if (broken)
        {
            throw new InvalidOperationException($"{name} 파일이 없습니다");
        }
    }
}
```

두 작업이 실패했지만 `catch`에는 먼저 실패한 사운드의 예외 하나만 옵니다. 사운드는 0.2초, 이펙트는 0.25초에 실패하기 때문입니다. 이펙트의 실패는 `IsFaulted`로 각 작업을 확인해야 알 수 있습니다.

</details>

#### 7. 취소할 수 있는 카운트다운

10부터 1까지 0.2초마다 숫자를 출력하고, 끝까지 세면 `발사!`를 출력하는 `CountdownAsync(int from, CancellationToken token)`을 만드세요. 숫자를 출력하기 전에 `ThrowIfCancellationRequested()`로 취소를 확인하고, 기다릴 때도 토큰을 넘깁니다. `Main`에서는 `CancelAfter(500)`을 걸고, 취소되면 `카운트다운 취소`를 출력하세요.

**입력 예**

없음

**출력 예**

```text
10
9
8
카운트다운 취소
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            cts.CancelAfter(500);
            try
            {
                await CountdownAsync(10, cts.Token);
                Console.WriteLine("발사!");
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("카운트다운 취소");
            }
        }
    }

    static async Task CountdownAsync(int from, CancellationToken token)
    {
        for (int i = from; i >= 1; i--)
        {
            token.ThrowIfCancellationRequested();
            Console.WriteLine(i);
            await Task.Delay(200, token);
        }
    }
}
```

숫자는 0초, 0.2초, 0.4초에 출력됩니다. 0.5초에 취소되면 세 번째 `Task.Delay(200, token)`이 기다리던 중에 바로 예외를 던지므로 `7`은 출력되지 않습니다.

</details>

#### 8. 다운로드 재시도

다운로드 한 번의 제한 시간은 0.3초이고, 시간 초과가 나면 한 번만 다시 시도합니다. 첫 번째 시도는 0.6초, 두 번째 시도는 0.2초가 걸린다고 하고, 시도마다 새 `CancellationTokenSource`를 만들어 `CancelAfter(300)`을 거세요. 각 시도의 결과를 출력하고, 성공하면 더 시도하지 않습니다.

**입력 예**

없음

**출력 예**

```text
1번째 시도: 시간 초과
2번째 시도: 다운로드 성공
```

<details><summary>정답</summary>

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        int[] times = { 600, 200 };

        for (int attempt = 1; attempt <= 2; attempt++)
        {
            using (CancellationTokenSource cts = new CancellationTokenSource())
            {
                cts.CancelAfter(300);
                try
                {
                    await DownloadAsync(times[attempt - 1], cts.Token);
                    Console.WriteLine($"{attempt}번째 시도: 다운로드 성공");
                    break;
                }
                catch (OperationCanceledException)
                {
                    Console.WriteLine($"{attempt}번째 시도: 시간 초과");
                }
            }
        }
    }

    static async Task DownloadAsync(int ms, CancellationToken token)
    {
        await Task.Delay(ms, token);
    }
}
```

한 번 취소된 `CancellationTokenSource`는 다시 취소 전으로 돌아가지 않으므로 시도마다 새로 만듭니다. `break`로 `using` 블록을 빠져나가도 `cts`는 정리됩니다.

</details>

### 어려움

#### 9. 로딩 화면

맵(0.15초), 사운드(0.25초), 몬스터(0.9초), 이펙트(0.3초)를 같은 토큰으로 동시에 불러오고, 전체 제한 시간은 0.5초입니다. 이펙트는 끝날 때 `InvalidOperationException("이펙트 파일이 손상되었습니다")`를 던집니다.

- `Task all = Task.WhenAll(tasks);`로 모두 끝나기를 기다리는 `Task`를 먼저 받아 둡니다.
- `all`이 끝나지 않은 동안 0.2초마다 `.`을 찍어 `로딩 중...`처럼 보여 줍니다.
- 반복이 끝나면 `all`을 `await`해서 취소면 `시간 초과`, 그 밖의 예외면 `오류: 메시지`를 출력합니다.
- 마지막으로 작업마다 `성공`, `실패`, `취소` 중 하나를 출력합니다.

**입력 예**

없음

**출력 예**

```text
로딩 중...
오류: 이펙트 파일이 손상되었습니다
맵: 성공
사운드: 성공
몬스터: 취소
이펙트: 실패
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        string[] names = { "맵", "사운드", "몬스터", "이펙트" };
        int[] times = { 150, 250, 900, 300 };
        bool[] broken = { false, false, false, true };

        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            cts.CancelAfter(500);

            List<Task> tasks = new List<Task>();
            for (int i = 0; i < names.Length; i++)
            {
                tasks.Add(LoadAsync(names[i], times[i], broken[i], cts.Token));
            }
            Task all = Task.WhenAll(tasks);

            Console.Write("로딩 중");
            while (!all.IsCompleted)
            {
                Console.Write(".");
                await Task.Delay(200);
            }
            Console.WriteLine();

            try
            {
                await all;
                Console.WriteLine("모든 로딩 완료");
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("시간 초과");
            }
            catch (Exception ex)
            {
                Console.WriteLine($"오류: {ex.Message}");
            }

            for (int i = 0; i < tasks.Count; i++)
            {
                if (tasks[i].IsCompletedSuccessfully)
                {
                    Console.WriteLine($"{names[i]}: 성공");
                }
                else if (tasks[i].IsCanceled)
                {
                    Console.WriteLine($"{names[i]}: 취소");
                }
                else
                {
                    Console.WriteLine($"{names[i]}: 실패");
                }
            }
        }
    }

    static async Task LoadAsync(string name, int ms, bool broken, CancellationToken token)
    {
        await Task.Delay(ms, token);
        if (broken)
        {
            throw new InvalidOperationException($"{name} 파일이 손상되었습니다");
        }
    }
}
```

- 점은 0초, 0.2초, 0.4초에 찍힙니다. 0.5초에 몬스터가 취소되어 모든 작업이 끝나므로, 0.6초에 확인할 때 반복문을 빠져나옵니다.
- 실패한 작업과 취소된 작업이 함께 있으면 `await all`은 실패 쪽의 예외를 던집니다. 그래서 `시간 초과`가 아니라 `오류:`가 출력됩니다. 취소된 작업이 있었다는 것은 작업별 결과의 `IsCanceled`로 알 수 있습니다.

</details>

#### 10. 경주 시뮬레이터

슬라임(0.5초), 고블린(0.2초), 오크(0.3초), 박쥐(0.1초), 드래곤(0.4초)이 같은 토큰을 받아 동시에 달립니다. 도착하면 이름을 돌려주는 `RunAsync(string name, int ms, CancellationToken token)`을 만드세요.

- 달리는 중인 작업을 `List<Task<string>>`에 담고, `Task.WhenAny`로 먼저 도착한 작업을 꺼내 리스트에서 `Remove`하기를 3번 반복해 1\~3등을 출력합니다.
- 3등이 정해지면 `Cancel()`로 남은 선수를 멈추고, 남은 작업을 `Task.WhenAll`로 기다려 취소 예외를 받아 메시지를 출력합니다.
- 마지막으로 선수마다 `완주` 또는 `중단`을 처음 순서대로 출력합니다.

**입력 예**

없음

**출력 예**

```text
1등: 박쥐
2등: 고블린
3등: 오크
남은 선수의 경주를 멈췄습니다
슬라임: 중단
고블린: 완주
오크: 완주
박쥐: 완주
드래곤: 중단
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        string[] names = { "슬라임", "고블린", "오크", "박쥐", "드래곤" };
        int[] times = { 500, 200, 300, 100, 400 };

        using (CancellationTokenSource cts = new CancellationTokenSource())
        {
            List<Task<string>> all = new List<Task<string>>();
            List<Task<string>> racing = new List<Task<string>>();
            for (int i = 0; i < names.Length; i++)
            {
                Task<string> runner = RunAsync(names[i], times[i], cts.Token);
                all.Add(runner);
                racing.Add(runner);
            }

            for (int rank = 1; rank <= 3; rank++)
            {
                Task<string> done = await Task.WhenAny(racing);
                racing.Remove(done);
                string name = await done;
                Console.WriteLine($"{rank}등: {name}");
            }

            cts.Cancel();
            try
            {
                await Task.WhenAll(racing);
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("남은 선수의 경주를 멈췄습니다");
            }

            for (int i = 0; i < all.Count; i++)
            {
                if (all[i].IsCompletedSuccessfully)
                {
                    Console.WriteLine($"{names[i]}: 완주");
                }
                else if (all[i].IsCanceled)
                {
                    Console.WriteLine($"{names[i]}: 중단");
                }
            }
        }
    }

    static async Task<string> RunAsync(string name, int ms, CancellationToken token)
    {
        await Task.Delay(ms, token);
        return name;
    }
}
```

- `Task.WhenAny`에는 리스트도 넘길 수 있습니다. 도착한 작업을 `racing`에서 빼야 다음 `Task.WhenAny`가 이미 끝난 작업을 다시 돌려주지 않습니다.
- `racing`은 반복하면서 줄어들기 때문에, 처음 순서를 기억하는 `all` 리스트를 따로 둡니다. 두 리스트는 같은 `Task` 객체를 가리킵니다.
- 0.3초에 3등이 정해지고 바로 취소하므로, 0.4초와 0.5초에 도착할 드래곤과 슬라임은 중단됩니다.

</details>

---

[<< 이전 문서](./27-test-debug-basics.md) / [다음 문서 >>](./31-attribute.md)

[상위 문서로 돌아가기](./README.md)
