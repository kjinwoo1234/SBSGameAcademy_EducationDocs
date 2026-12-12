# Chapter 33 유니티의 코루틴과 async 미리 보기

## 학습 목표

- 스레드가 무엇인지 설명하고 콘솔에서 `await` 뒤의 스레드가 바뀔 수 있음을 확인할 수 있다.
- Unity 코드가 메인 스레드에서 프레임마다 실행된다는 것과 다른 스레드에서 Unity 기능을 쓰면 안 되는 이유를 설명할 수 있다.
- 같은 "기다렸다가 이어서 하기"를 코루틴과 `async Awaitable`로 읽고 쓸 수 있다.
- `destroyCancellationToken`으로 파괴된 오브젝트를 건드리는 실수를 막을 수 있다.
- 코루틴, `Awaitable`, `Task` 중 상황에 맞는 것을 고를 수 있다.

## 본문

### 33-1 await 뒤에는 어느 스레드인가

**스레드**(thread)는 코드를 한 줄씩 실제로 실행하는 일꾼입니다. 지금까지 만든 프로그램에서는 `Main`의 첫 줄부터 마지막 줄까지 일꾼 하나가 차례로 실행한다고 생각해도 충분했습니다. 하지만 프로그램은 일꾼을 여러 명 둘 수 있고, 여러 일꾼이 서로 다른 코드를 동시에 실행할 수도 있습니다.

.NET은 일꾼을 필요할 때마다 새로 뽑지 않고, 미리 몇 명을 준비해 둔 무리에서 빌려 씁니다. 이 무리를 **스레드 풀**(thread pool)이라고 합니다. 일을 맡기면 쉬고 있는 일꾼 하나가 그 일을 하고, 끝나면 다시 무리로 돌아갑니다.

```text
메인 스레드      Main을 시작한 일꾼
스레드 풀        ┌────┐ ┌────┐ ┌────┐ ┌────┐
                 │ 1  │ │ 2  │ │ 3  │ │ 4  │   쉬고 있다가 일이 오면 하나가 맡음
                 └────┘ └────┘ └────┘ └────┘
```

지금 코드를 실행하는 스레드가 누구인지는 `Thread.CurrentThread.ManagedThreadId`로 알 수 있습니다. `Thread.CurrentThread`는 "지금 이 줄을 실행하는 스레드"이고, `ManagedThreadId`는 그 스레드의 번호입니다. `Thread`는 Chapter 23의 `Thread.Sleep`과 같은 `System.Threading`에 있습니다.

일을 처음부터 스레드 풀의 일꾼에게 맡기는 방법은 **`Task.Run`**입니다. `Task.Run(() => { ... })`은 람다(Chapter 19)를 스레드 풀의 스레드에서 실행하고, 람다가 값을 돌려주면 그 값을 담은 `Task<T>`(Chapter 23)를 돌려줍니다. 그래서 `await Task.Run(...)`으로 결과를 받을 수 있습니다.

아래를 실행해 `await` 뒤와 `Task.Run` 안의 스레드가 `Main`을 시작한 스레드와 같은지 확인해 보세요. 스레드 번호 자체는 실행할 때마다 달라질 수 있으므로 번호 대신 "같은가"만 출력합니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        int mainId = Thread.CurrentThread.ManagedThreadId;

        await Task.Delay(100);
        int afterId = Thread.CurrentThread.ManagedThreadId;
        Console.WriteLine($"await 뒤 같은 스레드인가: {afterId == mainId}");

        int runId = 0;
        int sum = await Task.Run(() =>
        {
            runId = Thread.CurrentThread.ManagedThreadId;
            int total = 0;
            for (int i = 1; i <= 100; i++)
            {
                total += i;
            }
            return total;
        });
        Console.WriteLine($"Task.Run 결과: {sum}");
        Console.WriteLine($"Task.Run 안은 Main을 시작한 스레드인가: {runId == mainId}");
    }
}
```

**실행 결과**

```text
await 뒤 같은 스레드인가: False
Task.Run 결과: 5050
Task.Run 안은 Main을 시작한 스레드인가: False
```

- 첫 줄이 `False`입니다. `await Task.Delay(100)`에서 `Main`이 멈추면, `Main`을 시작한 스레드는 `Main` 전체가 끝나기를 기다리며 쉬고 있습니다. 0.1초가 지나 `await` 다음 줄을 이어서 실행한 것은 스레드 풀의 다른 일꾼입니다.
- `Task.Run` 안의 람다는 1부터 100까지 더해 5050을 돌려주었고, `await`가 그 값을 `sum`에 넣었습니다. Chapter 23의 `Task<int>`를 `await`할 때와 같습니다.
- 마지막 줄도 `False`입니다. `Task.Run`은 람다를 처음부터 스레드 풀의 스레드에서 실행합니다.
- 콘솔 프로그램에는 "`await`가 끝나면 원래 스레드로 돌아간다"는 규칙이 없습니다. 쉬고 있는 아무 일꾼이나 다음 줄을 이어서 실행합니다.

**Unity는 다릅니다.** Unity 게임은 **메인 스레드** 하나가 프레임마다 정해진 순서로 우리 스크립트를 부릅니다. **프레임**은 Chapter 32에서 본 것처럼 화면을 한 번 새로 그리는 단위입니다.

```text
메인 스레드 하나가 매 프레임 반복
프레임 1: 입력 확인 → 모든 스크립트의 Update → 코루틴 이어 가기 → 화면 그리기
프레임 2: 입력 확인 → 모든 스크립트의 Update → 코루틴 이어 가기 → 화면 그리기
프레임 3: ...
```

- 처음 한 번 불리는 `Start`, 매 프레임 불리는 `Update`, 부딪혔을 때 불리는 충돌 함수가 모두 이 메인 스레드에서 불립니다. 이런 함수는 Unity가 이름을 보고 알아서 부르는 메서드입니다.
- `transform`(위치·회전·크기), `GameObject`(장면에 놓인 물체), `SpriteRenderer`(그림을 그리는 부품) 같은 Unity 기능은 **메인 스레드에서만** 쓸 수 있습니다. 다른 스레드에서 쓰면 Unity가 `UnityException: get_transform can only be called from the main thread.` 같은 오류를 냅니다.
- Unity에서 `await`한 뒤에는 다음 줄이 **메인 스레드로 돌아와서** 실행됩니다. Unity가 "기다림이 끝나면 메인 스레드의 다음 프레임에 이어 붙이는" 장치를 미리 넣어 두었기 때문입니다.
- 메인 스레드에서 오래 걸리는 계산을 하면 그동안 `Update`도 그리기도 멈춥니다. 화면이 굳는 것입니다. 그래서 무거운 계산만 `Task.Run`으로 다른 스레드에 맡기고, 그 결과를 화면에 쓰는 일은 메인 스레드에서 합니다.

| 상황 | 콘솔 | Unity |
|---|---|---|
| `await Task.Delay(...)` 뒤 | 스레드 풀의 다른 스레드일 수 있음 | 메인 스레드로 돌아옴. Unity 기능 사용 가능 |
| `Task.Run(() => ...)` 안 | 스레드 풀의 스레드 | 스레드 풀의 스레드. Unity 기능 사용 금지 |
| 메인 스레드에서 오래 걸리는 계산 | 그동안 다음 줄이 늦어짐 | 그동안 프레임이 넘어가지 않아 화면이 멈춤 |

### 33-2 코루틴 다시 보기

**코루틴**은 Chapter 32에서 만든 것처럼 `yield return`에서 멈췄다가 다음에 이어 가는 메서드입니다. Chapter 32에서는 매 프레임 `MoveNext()`를 불러 주는 실행기를 직접 만들었습니다. Unity에서는 그 실행기를 엔진이 갖고 있고, 코루틴을 실행기에 넘기는 메서드가 **`StartCoroutine`**입니다.

아래는 적에게 맞았을 때 0.12초 동안 붉게 깜빡이는 Unity 스크립트입니다. Unity 스크립트는 Unity 편집기 안에서만 실행되므로, 이 절부터 나오는 Unity 코드는 읽기만 합니다. 모두 Unity 6 기준입니다.

**Unity 스크립트** `HitFlash.cs`

```csharp
using System.Collections;
using UnityEngine;

public class HitFlash : MonoBehaviour
{
    [SerializeField] SpriteRenderer spriteRenderer;
    Coroutine running;

    public void Play()
    {
        if (running != null)
        {
            StopCoroutine(running);
        }
        running = StartCoroutine(Flash());
    }

    IEnumerator Flash()
    {
        spriteRenderer.color = Color.red;
        yield return new WaitForSeconds(0.12f);
        spriteRenderer.color = Color.white;
        running = null;
    }
}
```

처음 보는 Unity 이름부터 정리합니다.

- `using UnityEngine;`은 Unity 기능이 들어 있는 네임스페이스입니다(Chapter 09). `IEnumerator`는 Chapter 32처럼 `System.Collections`에 있습니다.
- `MonoBehaviour`는 Unity 스크립트가 상속하는 기반 클래스입니다(Chapter 12). `StartCoroutine`, `StopCoroutine`, `transform` 같은 멤버를 물려줍니다.
- `[SerializeField]`는 Chapter 31의 어트리뷰트로, `private` 필드를 Unity 편집기 창에 보여 주어 거기서 `SpriteRenderer`를 연결하게 합니다.
- `spriteRenderer.color`는 그림의 색입니다. `Color.red`, `Color.white`는 빨강과 흰색입니다.

이제 코루틴과 관련된 부분입니다.

- `StartCoroutine(Flash())`는 `Flash()`가 만든 열거자를 Unity의 실행기에 넘깁니다. 실행기는 첫 `yield return`까지 바로 실행하고(빨강), 0.12초 뒤 다음 줄부터 이어 갑니다(흰색).
- `StartCoroutine`은 실행 중인 코루틴을 가리키는 **`Coroutine` 핸들**을 돌려줍니다. 이 핸들을 필드 `running`에 담아 두면, 나중에 `StopCoroutine(running)`으로 그 코루틴만 멈출 수 있습니다. 모든 코루틴을 한꺼번에 멈추려면 `StopAllCoroutines()`를 부릅니다.
- `Play`는 이미 깜빡이는 중이면 그 코루틴을 멈추고 새로 시작합니다. 이렇게 하지 않으면 빠르게 두 번 맞았을 때 첫 번째 코루틴이 두 번째 깜빡임 도중에 색을 흰색으로 되돌립니다.
- `WaitForSeconds`는 **게임 시간**으로 기다립니다. 게임 시간은 `Time.timeScale`(게임 속도 배율)을 따르므로, 일시정지로 `timeScale`을 0으로 두면 `WaitForSeconds`도 끝나지 않습니다. 일시정지 중에도 흐르는 실제 시간으로 기다리려면 `WaitForSecondsRealtime`을 씁니다.
- 코루틴은 그것을 시작한 **게임 오브젝트가 비활성화되거나 파괴되면 자동으로 멈춥니다.** Unity가 실행기 목록에서 그 오브젝트의 코루틴을 빼기 때문입니다. 그래서 사라진 오브젝트를 건드릴 걱정이 적습니다. 스크립트 하나만 꺼 두는 것(`enabled = false`)으로는 멈추지 않습니다.

Chapter 32의 콘솔 실행기와 줄마다 맞대어 보면 다음과 같습니다.

| Unity | Chapter 32 콘솔 실행기 |
|---|---|
| `IEnumerator Flash()` | 똑같은 `IEnumerator` 이터레이터 메서드 |
| `StartCoroutine(Flash())` | `IEnumerator routine = Flash();`를 실행기 반복문에 넘김 |
| 엔진이 매 프레임 이어 감 | 반복문 한 바퀴마다 `routine.MoveNext()` 호출 |
| `yield return new WaitForSeconds(0.12f);` | `Current`로 받은 대기 객체를 보고 실행기가 몇 프레임 건너뜀 |
| `Coroutine` 핸들 `running` | 실행기가 들고 있는 `routine` 변수 |
| `StopCoroutine(running)` | 그 `routine`의 `MoveNext()`를 더는 부르지 않음 |
| 오브젝트 파괴로 자동 정지 | 실행기가 그 루틴을 목록에서 뺌 |

`yield return` 뒤에 무엇을 내어 주느냐에 따라 Unity 실행기가 기다리는 것이 달라집니다.

| `yield return` 뒤에 오는 것 | 기다리는 것 |
|---|---|
| `null` | 다음 프레임 |
| `new WaitForSeconds(초)` | 게임 시간으로 몇 초 |
| `new WaitForSecondsRealtime(초)` | 실제 시간으로 몇 초 |
| `new WaitUntil(() => 조건)` | 람다 조건이 `true`가 될 때까지. 매 프레임 람다를 불러 확인 |
| `new WaitForFixedUpdate()` | 다음 물리 계산 시점 |
| `StartCoroutine(다른코루틴())` | 그 코루틴이 끝날 때까지 |

`WaitUntil`의 조건은 Chapter 19의 람다이고, 람다 안에서 바깥 변수를 읽는 것은 Chapter 19의 캡처입니다. 예를 들어 `yield return new WaitUntil(() => hp <= 0);`은 매 프레임 `hp <= 0`을 확인해 참이 되는 프레임에 다음 줄로 넘어갑니다.

### 33-3 async Awaitable

Unity 6은 Chapter 23의 `async`/`await`를 Unity 방식으로 쓰게 해 주는 **`Awaitable`** 타입을 제공합니다. `async Task` 자리에 `async Awaitable`을, `async Task<T>` 자리에 `async Awaitable<T>`를 씁니다. 기다리는 동안 메인 스레드를 막지 않고, 기다림이 끝나면 메인 스레드에서 이어 갑니다.

33-2의 깜빡임을 `async Awaitable`로 바꾸면 이렇게 됩니다.

**Unity 스크립트** `HitFlashAsync.cs`

```csharp
using System;
using UnityEngine;

public class HitFlashAsync : MonoBehaviour
{
    [SerializeField] SpriteRenderer spriteRenderer;

    public async Awaitable FlashAsync()
    {
        try
        {
            spriteRenderer.color = Color.red;
            await Awaitable.WaitForSecondsAsync(0.12f, destroyCancellationToken);
            spriteRenderer.color = Color.white;
        }
        catch (OperationCanceledException)
        {
            // 기다리는 도중 이 오브젝트가 파괴됨. 남은 일을 하지 않고 끝낸다
        }
    }
}
```

- `async Awaitable FlashAsync()`는 Chapter 23의 `async Task FlashAsync()`와 같은 자리입니다. 메서드 이름은 이 과정의 규칙대로 `Async`로 끝냅니다.
- `await Awaitable.WaitForSecondsAsync(0.12f, ...)`가 코루틴의 `yield return new WaitForSeconds(0.12f);`에 해당합니다. 기다린 뒤 다음 줄은 메인 스레드에서 실행되므로 `spriteRenderer`를 써도 됩니다.
- **`destroyCancellationToken`**은 모든 `MonoBehaviour`가 가진 `CancellationToken`입니다(Chapter 30). 이 컴포넌트가 파괴되면 Unity가 이 토큰을 취소합니다.
- 토큰을 넘겼으므로, 기다리는 도중 오브젝트가 파괴되면 `await` 자리에서 `OperationCanceledException`이 납니다. 남은 줄(`Color.white`)은 실행되지 않고 `catch`로 가서 조용히 끝납니다. Chapter 30에서 `Task.Delay(ms, token)`이 취소될 때와 같은 흐름입니다.
- 코루틴과 달리 `async` 메서드는 오브젝트가 사라져도 **알아서 멈추지 않습니다.** 토큰이 그 일을 대신합니다. 토큰을 빼먹으면 어떻게 되는지는 33-8에서 확인합니다.

코루틴의 대기 객체와 `Awaitable`의 기다리기 메서드는 다음처럼 짝이 맞습니다. `token` 자리에는 보통 `destroyCancellationToken`을 넘깁니다.

| `Awaitable` 코드 | 코루틴으로 치면 |
|---|---|
| `await Awaitable.NextFrameAsync(token);` | `yield return null;` |
| `await Awaitable.WaitForSecondsAsync(초, token);` | `yield return new WaitForSeconds(초);` |
| `await Awaitable.FixedUpdateAsync(token);` | `yield return new WaitForFixedUpdate();` |
| `await Awaitable.BackgroundThreadAsync();` | 해당 없음. 다음 줄부터 스레드 풀의 스레드에서 실행 |
| `await Awaitable.MainThreadAsync();` | 해당 없음. 다음 줄부터 메인 스레드에서 실행 |

`async`의 큰 장점은 **결과값을 돌려받기 쉽다**는 점입니다. 코루틴은 `IEnumerator`를 돌려주므로 계산 결과를 돌려줄 자리가 없습니다. `Awaitable<T>`는 `Task<T>`처럼 결과를 `await`로 받습니다. 아래는 무거운 계산을 스레드 풀에서 하고, 결과를 쓰기 전에 메인 스레드로 돌아오는 모양입니다.

**Unity 스크립트** `PathCounter.cs`

```csharp
using UnityEngine;

public class PathCounter : MonoBehaviour
{
    async Awaitable Start()
    {
        Debug.Log("경로 계산 시작");
        int paths = await CountPathsAsync();
        Debug.Log($"경로 수: {paths}");
    }

    async Awaitable<int> CountPathsAsync()
    {
        await Awaitable.BackgroundThreadAsync();
        int result = CountPaths(12);
        await Awaitable.MainThreadAsync();
        return result;
    }

    int CountPaths(int size)
    {
        int count = 0;
        for (int x = 0; x < size; x++)
        {
            for (int y = 0; y < size; y++)
            {
                count += x * y;
            }
        }
        return count;
    }
}
```

- `Debug.Log`는 Unity의 콘솔 창에 한 줄을 남기는 메서드입니다. 콘솔 프로그램의 `Console.WriteLine` 자리입니다.
- `CountPathsAsync`는 `Awaitable<int>`를 돌려주므로 `int paths = await CountPathsAsync();`로 결과를 받습니다. `Task<int>`와 같은 모양입니다.
- `await Awaitable.BackgroundThreadAsync();` 다음 줄인 `CountPaths(12)`는 스레드 풀의 스레드에서 실행됩니다. 이 구간에서는 `transform` 같은 Unity 기능을 쓰면 안 됩니다. `CountPaths`는 Unity 기능을 쓰지 않는 순수 C# 계산입니다.
- `await Awaitable.MainThreadAsync();`로 메인 스레드에 돌아온 뒤 결과를 돌려줍니다. 그래서 `Start`의 `Debug.Log` 줄과 그 뒤의 코드는 메인 스레드에서 실행됩니다.
- `Start`도 `async Awaitable Start()`로 쓸 수 있습니다. 다만 Unity는 이 `Start`가 끝나기를 **기다리지 않습니다.** `Start`가 `await`에서 멈춰 있는 동안에도 다음 프레임은 오고 `Update`도 매 프레임 불립니다. `Start`가 끝나야 준비되는 값을 `Update`에서 쓴다면, 그 값이 아직 준비되지 않았을 수 있습니다.

### 33-4 무엇을 쓸까

"기다렸다가 이어서 하기"는 코루틴, `async Awaitable`, `Task` 세 가지로 쓸 수 있습니다. 셋 다 동작하지만 어울리는 일이 다릅니다.

| 도구 | 어울리는 일 | 장점 | 주의점 |
|---|---|---|---|
| 코루틴 | 연출, 순서가 있는 짧은 동작: 깜빡임, 예고 후 공격, 페이드 | 오브젝트가 꺼지거나 파괴되면 자동으로 멈춤. Unity 2D 과정 전체가 이 방식 | 결과값을 돌려줄 수 없음. `try`/`catch`로 `yield return`을 감쌀 수 없음 |
| `async Awaitable` | 결과가 필요한 기다림, 여러 단계의 로딩, 스레드 풀에서 하는 계산 | 반환값, `try`/`catch`, Chapter 30의 취소를 그대로 씀. 메인 스레드로 돌아옴 | `destroyCancellationToken`을 직접 넘겨야 함. 같은 `Awaitable`을 두 번 `await`하면 안 됨 |
| `Task` | Unity와 상관없는 순수 C# 코드: 콘솔과 함께 쓰는 계산 라이브러리, 파일·네트워크 라이브러리 | 일반 .NET 코드와 그대로 호환 | `Task.Delay`는 게임 시간을 모름. Unity 편집기에서 플레이를 멈춰도 계속 돌 수 있음 |

고르는 순서는 간단합니다.

1. Unity 기능을 전혀 쓰지 않고 콘솔에서도 쓸 코드라면 `Task`입니다.
2. Unity 안에서 결과값을 받아야 하거나, 계산을 스레드 풀로 보내야 하거나, 취소를 섬세하게 다뤄야 하면 `async Awaitable`입니다.
3. 나머지 연출과 짧은 순서 동작은 코루틴입니다.

Unity 2D 과정은 코루틴을 기본으로 씁니다. 그 과정의 Chapter 23 23-4의 피격 깜빡임, Chapter 27의 파티클 멈추기, Chapter 14의 사망 후 다시 시작이 모두 코루틴입니다. `Awaitable`은 코루틴이 익숙해진 뒤 결과값이나 취소가 필요할 때 꺼내는 도구로 생각하면 됩니다.

### 33-5 실수 포인트

**1. 코루틴을 그냥 부르기**

```csharp
Flash();                   // 아무 일도 일어나지 않음
StartCoroutine(Flash());   // 올바른 호출
```

`Flash()`는 Chapter 32처럼 열거자만 만들고 첫 줄도 실행하지 않습니다. `MoveNext()`를 불러 줄 실행기가 없으니 아무 일도 일어나지 않고, 오류도 나지 않아 찾기 어렵습니다.

**2. 토큰 빼먹기**

```csharp
await Awaitable.WaitForSecondsAsync(1f);                            // 파괴돼도 계속 기다림
await Awaitable.WaitForSecondsAsync(1f, destroyCancellationToken);  // 파괴되면 취소
```

토큰을 넘기지 않으면 오브젝트가 파괴된 뒤에도 기다림이 끝나고 남은 줄이 실행됩니다. 그 줄이 파괴된 부품을 건드리면 오류가 납니다.

**3. `async void`**

```csharp
async void Start()        // 피함
async Awaitable Start()   // 이렇게 씀
```

Chapter 23에서 본 것처럼 `async void`는 호출한 쪽이 기다릴 수도, 예외를 잡을 수도 없습니다. Unity에서도 `async` 메서드는 `Awaitable`이나 `Awaitable<T>`를 돌려주게 씁니다.

**4. 같은 `Awaitable`을 두 번 `await`하기**

```csharp
Awaitable wait = Awaitable.WaitForSecondsAsync(1f, destroyCancellationToken);
await wait;
await wait;   // 잘못: 이미 끝난 Awaitable을 다시 기다림
```

Unity는 메모리를 아끼려고 끝난 `Awaitable` 객체를 모아 두었다가 다른 기다림에 다시 씁니다. 그래서 한 번 `await`한 `Awaitable`을 변수에 두고 또 `await`하면 엉뚱한 기다림을 기다릴 수 있습니다. `Task`는 여러 번 `await`해도 되지만 `Awaitable`은 안 된다는 점이 다릅니다. 기다릴 때마다 `WaitForSecondsAsync(...)`처럼 메서드를 새로 불러 새 `Awaitable`을 받습니다.

**5. 다른 스레드에서 Unity 기능 쓰기**

```csharp
await Awaitable.BackgroundThreadAsync();
int result = CountPaths(12);               // 순수 계산은 괜찮음
transform.position = new Vector3(0, 1, 0); // 잘못: 메인 스레드가 아님
await Awaitable.MainThreadAsync();
transform.position = new Vector3(0, 1, 0); // 메인 스레드라 괜찮음
```

`Task.Run` 안이나 `BackgroundThreadAsync()` 뒤에서는 `transform`, `GetComponent`, `SpriteRenderer` 같은 Unity 기능을 쓰지 않습니다. 결과를 쓰기 전에 메인 스레드로 돌아옵니다. `Debug.Log`만은 어느 스레드에서 불러도 되도록 만들어져 있습니다. `Vector3`는 x, y, z 세 값을 묶은 Unity의 구조체(Chapter 15)입니다.

| 실수 | 증상 | 고치는 법 |
|---|---|---|
| 코루틴을 그냥 부름 | 아무 일도 안 일어나고 오류도 없음 | `StartCoroutine(...)`으로 시작 |
| 토큰을 빼먹음 | 파괴 뒤에 `MissingReferenceException` | `destroyCancellationToken`을 넘기고 `OperationCanceledException`을 잡음 |
| `async void` | 기다릴 수 없고 예외를 잡을 수 없음 | `async Awaitable`로 씀 |
| 같은 `Awaitable`을 두 번 기다림 | 엉뚱한 때에 이어지거나 멈춤 | 기다릴 때마다 새로 부름 |
| 다른 스레드에서 Unity 기능 | `UnityException: ... can only be called from the main thread` | 계산만 다른 스레드에서, 적용은 메인 스레드에서 |

### 33-6 콘솔로 확인하는 메인 스레드 규칙

Unity의 메인 스레드 규칙은 콘솔로 흉내 낼 수 있습니다. 필요한 것은 두 가지입니다.

1. 자기를 만든 스레드를 기억했다가, 다른 스레드에서 불리면 예외를 던지는 "Unity 오브젝트 흉내" 클래스
2. 다른 스레드가 맡긴 일을 메인 스레드에서 프레임마다 꺼내 실행하는 "메인 루프"

메인 루프는 Chapter 20의 큐로 만듭니다. 다른 스레드는 "메인 스레드에서 해 줄 일"을 `Action`(Chapter 19) 람다로 큐에 넣고, 메인 스레드는 프레임마다 큐를 비우며 그 람다를 실행합니다. 여러 스레드가 한 큐를 동시에 쓰므로 `Queue<T>` 대신 **`ConcurrentQueue<T>`**를 씁니다. `System.Collections.Concurrent`에 있는, 여러 스레드가 함께 써도 안전한 큐입니다. 쓰는 법은 `Queue<T>`와 같아서 `Enqueue`로 넣고 `TryDequeue`로 꺼냅니다.

```csharp
using System;
using System.Collections.Concurrent;
using System.Threading;
using System.Threading.Tasks;

class GameObjectSim
{
    public string Name;
    int ownerThreadId;
    int position;

    public GameObjectSim(string name)
    {
        Name = name;
        ownerThreadId = Thread.CurrentThread.ManagedThreadId;
    }

    public void SetPosition(int x)
    {
        if (Thread.CurrentThread.ManagedThreadId != ownerThreadId)
        {
            throw new InvalidOperationException("메인 스레드에서만 부를 수 있습니다");
        }
        position = x;
        Console.WriteLine($"{Name} 위치: {position}");
    }
}

class Program
{
    static ConcurrentQueue<Action> mainQueue = new ConcurrentQueue<Action>();

    static void Main()
    {
        GameObjectSim door = new GameObjectSim("문");

        Console.WriteLine("[1] Task.Run 안에서 바로 옮기기");
        Task.Run(() =>
        {
            try
            {
                door.SetPosition(5);
            }
            catch (InvalidOperationException ex)
            {
                Console.WriteLine($"실패: {ex.Message}");
            }
        });
        RunFrames(3);

        Console.WriteLine("[2] 계산은 Task.Run, 적용은 메인 루프");
        Task.Run(() =>
        {
            int target = 0;
            for (int i = 1; i <= 10; i++)
            {
                target += i;
            }
            mainQueue.Enqueue(() => door.SetPosition(target));
        });
        RunFrames(3);
    }

    static void RunFrames(int count)
    {
        for (int frame = 1; frame <= count; frame++)
        {
            while (mainQueue.TryDequeue(out Action? action))
            {
                action();
            }
            Thread.Sleep(100);
        }
    }
}
```

**실행 결과**

```text
[1] Task.Run 안에서 바로 옮기기
실패: 메인 스레드에서만 부를 수 있습니다
[2] 계산은 Task.Run, 적용은 메인 루프
문 위치: 55
```

- `GameObjectSim`은 생성자에서 자기를 만든 스레드 번호를 `ownerThreadId`에 적어 둡니다. `Main`에서 만들었으므로 메인 스레드의 번호입니다. Unity 오브젝트가 메인 스레드에 묶여 있는 것과 같은 모양입니다.
- [1]에서는 `Task.Run`의 람다가 스레드 풀의 스레드에서 `SetPosition(5)`를 불렀습니다. 번호가 달라 예외가 났고, 람다 안의 `catch`가 그 메시지를 출력했습니다. 위치는 바뀌지 않았습니다. Unity에서 `Task.Run` 안에서 `transform.position`을 바꿀 때 나는 `UnityException`도 같은 종류의 오류입니다.
- [2]에서는 `Task.Run`이 1부터 10까지의 합 55만 계산하고, "문을 55로 옮기기"라는 일을 람다로 큐에 넣었습니다. 람다 안의 `target`은 Chapter 19의 캡처입니다.
- `RunFrames`가 메인 루프입니다. `for` 한 바퀴가 한 프레임이고, 프레임마다 큐에 들어온 일을 모두 꺼내 실행한 뒤 0.1초 쉽니다. 큐에서 꺼낸 람다를 메인 스레드가 실행했으므로 `SetPosition(55)`는 성공했습니다.
- `TryDequeue`는 큐가 비어 있으면 `false`를 돌려주고 꺼낸 값이 없으므로, 받는 변수를 Chapter 28처럼 `Action?`으로 씁니다. `true`일 때는 값이 들어 있으므로 `action()`을 불러도 경고가 나지 않습니다.

```text
스레드 풀의 스레드                     메인 스레드
  합계 55 계산                          프레임 n: 큐 확인 → 비어 있음
  큐에 "문을 55로" 넣기  ──────▶        프레임 n+1: 큐 확인 → 꺼내 실행 → 문 위치: 55
                                        프레임 n+2: 큐 확인 → 비어 있음
```

이것이 Unity에서 다른 스레드의 결과를 쓰는 기본 모양인 "계산은 다른 스레드에서, 결과만 메인 스레드로 가져오기"입니다. Unity에서는 이 큐와 메인 루프를 엔진이 갖고 있어서, `await` 뒤나 `MainThreadAsync()` 뒤의 코드가 자동으로 메인 스레드의 큐에 들어갑니다.

### 33-7 같은 연출 세 가지로 읽기

"문이 1초에 걸쳐 2칸 위로 올라간다"를 세 가지로 써 봅니다. 먼저 Chapter 32의 방식대로 콘솔에서 이터레이터와 실행기로 만듭니다. 한 프레임을 0.25초로 정해 두고, 매 프레임 지난 시간 `t`를 늘려 높이를 `2 × t`로 계산합니다.

```csharp
using System;
using System.Collections;

class Program
{
    const float FrameTime = 0.25f;

    static IEnumerator OpenDoor()
    {
        Console.WriteLine("  문 열기 시작");
        float t = 0f;
        while (t < 1f)
        {
            t += FrameTime;
            float y = 2f * Math.Min(t, 1f);
            Console.WriteLine($"  문 높이: {y}");
            yield return null;
        }
        Console.WriteLine("  문 열림");
    }

    static void Main()
    {
        IEnumerator routine = OpenDoor();
        bool running = true;

        for (int frame = 1; frame <= 6; frame++)
        {
            Console.WriteLine($"프레임 {frame}");
            if (running)
            {
                running = routine.MoveNext();
            }
        }
    }
}
```

**실행 결과**

```text
프레임 1
  문 열기 시작
  문 높이: 0.5
프레임 2
  문 높이: 1
프레임 3
  문 높이: 1.5
프레임 4
  문 높이: 2
프레임 5
  문 열림
프레임 6
```

- 프레임 1의 `MoveNext()`가 첫 `yield return null;`까지 실행해 높이 0.5를 출력했습니다. 프레임마다 `while` 한 바퀴씩 이어 가서 프레임 4에 높이 2가 되었습니다.
- 프레임 4에서 `t`가 1이 되었으므로 프레임 5에서 `while` 조건이 거짓이 되어 빠져나오고 "문 열림"을 출력한 뒤 메서드가 끝났습니다. `MoveNext()`가 `false`를 돌려주어 `running`이 `false`가 되었습니다.
- 프레임 6에서는 `running`이 `false`라 더 부르지 않습니다.
- `Math.Min(t, 1f)`는 `t`가 1을 넘어도 높이가 2를 넘지 않게 막습니다.

같은 연출을 Unity 코루틴으로 쓰면 다음과 같습니다. 실제 게임은 프레임 사이 시간이 매번 조금씩 다르므로, 고정된 0.25 대신 Unity가 알려 주는 **`Time.deltaTime`**(지난 프레임에서 지금까지 흐른 게임 시간, 초)을 더합니다.

**Unity 스크립트** `DoorCoroutine.cs`

```csharp
using System.Collections;
using UnityEngine;

public class DoorCoroutine : MonoBehaviour
{
    Vector3 closedPos;
    Vector3 openPos;

    void Start()
    {
        closedPos = transform.position;
        openPos = closedPos + new Vector3(0f, 2f, 0f);
        StartCoroutine(OpenDoor());
    }

    IEnumerator OpenDoor()
    {
        float t = 0f;
        while (t < 1f)
        {
            t += Time.deltaTime;
            transform.position = Vector3.Lerp(closedPos, openPos, t);
            yield return null;
        }
        Debug.Log("문 열림");
    }
}
```

`Vector3.Lerp(a, b, t)`는 `a`에서 `b`까지 `t`만큼 간 위치를 돌려줍니다. `t`가 0이면 `a`, 0.5면 중간, 1이면 `b`이고, 1보다 크면 `b`에서 멈춥니다. 콘솔의 `2f * Math.Min(t, 1f)`와 같은 일입니다.

같은 연출을 `async Awaitable`로 쓰면 다음과 같습니다.

**Unity 스크립트** `DoorAsync.cs`

```csharp
using System;
using UnityEngine;

public class DoorAsync : MonoBehaviour
{
    Vector3 closedPos;
    Vector3 openPos;

    async Awaitable Start()
    {
        closedPos = transform.position;
        openPos = closedPos + new Vector3(0f, 2f, 0f);
        await OpenDoorAsync();
    }

    async Awaitable OpenDoorAsync()
    {
        try
        {
            float t = 0f;
            while (t < 1f)
            {
                t += Time.deltaTime;
                transform.position = Vector3.Lerp(closedPos, openPos, t);
                await Awaitable.NextFrameAsync(destroyCancellationToken);
            }
            Debug.Log("문 열림");
        }
        catch (OperationCanceledException)
        {
            // 문이 열리는 도중 파괴됨
        }
    }
}
```

세 코드를 줄마다 맞대어 보면 다른 곳은 몇 줄뿐입니다.

| 하는 일 | 콘솔 이터레이터 | Unity 코루틴 | `async Awaitable` |
|---|---|---|---|
| 메서드 선언 | `static IEnumerator OpenDoor()` | `IEnumerator OpenDoor()` | `async Awaitable OpenDoorAsync()` |
| 시작 | 실행기 `for` + `MoveNext()` | `StartCoroutine(OpenDoor());` | `await OpenDoorAsync();` |
| 한 프레임 동안 흐른 시간 | `FrameTime` 고정값 0.25 | `Time.deltaTime` | `Time.deltaTime` |
| 위치 계산 | `2f * Math.Min(t, 1f)` | `Vector3.Lerp(closedPos, openPos, t)` | `Vector3.Lerp(closedPos, openPos, t)` |
| 다음 프레임까지 기다림 | `yield return null;` | `yield return null;` | `await Awaitable.NextFrameAsync(destroyCancellationToken);` |
| 파괴되면 | 실행기가 더 부르지 않음 | 자동으로 멈춤 | 토큰 취소 → `catch`에서 끝 |

`while` 반복문과 시간 누적, 위치 계산은 세 코드가 똑같습니다. 바뀌는 것은 "누가 다음 프레임에 이어 주는가"뿐입니다. 콘솔에서는 우리가 만든 실행기가, 코루틴에서는 Unity의 코루틴 실행기가, `async Awaitable`에서는 `await`와 Unity의 메인 스레드 큐가 그 일을 합니다.

### 33-8 파괴된 오브젝트와 취소

게임에서는 기다리는 도중에 오브젝트가 사라지는 일이 흔합니다. 깜빡이는 도중 적이 죽어 파괴되거나, 문이 열리는 도중 다른 장면으로 넘어갑니다. 33-2와 33-3의 깜빡임이 0.12초를 기다리는 도중, 0.05초 시점에 오브젝트가 파괴되는 경우를 세 방식으로 나란히 보면 다음과 같습니다.

| 시각 | 코루틴 | `async`, 토큰 없음 | `async`, `destroyCancellationToken` |
|---|---|---|---|
| 0초 | 빨강으로 칠함 | 빨강으로 칠함 | 빨강으로 칠함 |
| 0.05초 오브젝트 파괴 | 코루틴도 함께 멈춤 | 기다림은 계속됨 | 토큰이 취소됨 → `await`에서 `OperationCanceledException` |
| 0.12초 | 실행되지 않음 | `spriteRenderer.color = Color.white;` 실행 → `MissingReferenceException` | 남은 줄을 건너뛰고 `catch`에서 조용히 끝남 |

가운데 열의 `MissingReferenceException`은 Unity가 "이미 파괴된 오브젝트를 쓰려 했다"는 뜻으로 내는 예외입니다. 메시지는 `The object of type 'SpriteRenderer' has been destroyed but you are still trying to access it.`로 시작합니다.

이 흐름을 콘솔로 흉내 내 봅니다. `SpriteSim`의 `Destroyed`가 `true`가 되면 파괴된 것으로 보고, 그 뒤 색을 바꾸려 하면 예외를 던집니다. `CancellationTokenSource destroyCts`가 Unity의 `destroyCancellationToken`을 만들어 주는 쪽 역할입니다. `CancellationToken.None`은 "절대 취소되지 않는 토큰"으로, 토큰을 넘기지 않은 것과 같습니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class SpriteSim
{
    public bool Destroyed;

    public void SetColor(string color)
    {
        if (Destroyed)
        {
            throw new InvalidOperationException("파괴된 오브젝트를 건드렸습니다");
        }
        Console.WriteLine($"  색: {color}");
    }
}

class Program
{
    static async Task FlashAsync(SpriteSim sprite, CancellationToken token)
    {
        sprite.SetColor("빨강");
        await Task.Delay(300, token);
        sprite.SetColor("흰색");
    }

    static async Task PlayAsync(string title, bool passToken)
    {
        Console.WriteLine(title);
        SpriteSim sprite = new SpriteSim();
        using (CancellationTokenSource destroyCts = new CancellationTokenSource())
        {
            CancellationToken token = passToken ? destroyCts.Token : CancellationToken.None;
            Task flash = FlashAsync(sprite, token);

            await Task.Delay(100);
            sprite.Destroyed = true;
            destroyCts.Cancel();
            Console.WriteLine("  100ms: 오브젝트 파괴");

            try
            {
                await flash;
            }
            catch (OperationCanceledException)
            {
                Console.WriteLine("  기다리던 중 취소되어 조용히 끝남");
            }
            catch (InvalidOperationException ex)
            {
                Console.WriteLine($"  오류: {ex.Message}");
            }
        }
    }

    static async Task Main()
    {
        await PlayAsync("[토큰 없이 기다림]", false);
        await PlayAsync("[파괴 토큰을 넘김]", true);
    }
}
```

**실행 결과**

```text
[토큰 없이 기다림]
  색: 빨강
  100ms: 오브젝트 파괴
  오류: 파괴된 오브젝트를 건드렸습니다
[파괴 토큰을 넘김]
  색: 빨강
  100ms: 오브젝트 파괴
  기다리던 중 취소되어 조용히 끝남
```

- 두 경우 모두 `FlashAsync`가 빨강으로 칠하고 0.3초 기다리기 시작합니다. `Task flash = FlashAsync(...)`로 시작만 해 두고 바로 기다리지 않는 것은 Chapter 23에서 본 "먼저 시작하고 나중에 `await`" 모양입니다.
- 0.1초 뒤 `PlayAsync`가 오브젝트를 파괴하고 `destroyCts.Cancel()`로 취소 신호를 보냅니다.
- 토큰 없이 기다린 첫 번째는 취소 신호를 받지 못했습니다. 0.3초가 다 지난 뒤 파괴된 `sprite`의 색을 바꾸려다 예외가 났습니다. Unity라면 `MissingReferenceException`이 나는 자리입니다.
- 토큰을 넘긴 두 번째는 `Task.Delay(300, token)`이 0.1초에 바로 취소되어 `OperationCanceledException`이 났습니다. `SetColor("흰색")` 줄은 실행되지 않았고 `catch`에서 조용히 끝났습니다.

Unity에서는 `destroyCts`를 만들고 `Cancel()`을 부르는 일을 엔진이 대신합니다. 우리가 할 일은 `await`하는 곳마다 `destroyCancellationToken`을 넘기고 `OperationCanceledException`을 잡는 것입니다.

### 33-9 Unity 과정에서 만날 코드 읽기

Unity 코드도 결국 이 과정에서 배운 C#으로 되어 있습니다. 아래 두 스크립트를 읽고, 줄마다 어느 장에서 배운 문법인지 확인해 봅니다.

첫 번째는 보스가 바닥에 예고 표시를 띄우고 1초 뒤 내려찍은 다음 2초 쉬기를 반복하는 코루틴입니다.

**Unity 스크립트** `BossSlam.cs`

```csharp
using System.Collections;
using UnityEngine;

public class BossSlam : MonoBehaviour
{
    [SerializeField] GameObject warningMark;
    [SerializeField] float warnTime = 1f;
    [SerializeField] float restTime = 2f;

    public int SlamCount { get; private set; }

    void Start()
    {
        StartCoroutine(SlamLoop());
    }

    IEnumerator SlamLoop()
    {
        while (true)
        {
            warningMark.SetActive(true);
            yield return new WaitForSeconds(warnTime);

            warningMark.SetActive(false);
            SlamCount++;
            Debug.Log($"내려찍기 {SlamCount}회");

            yield return new WaitForSeconds(restTime);
        }
    }
}
```

| 코드 | 배운 곳 |
|---|---|
| `public class BossSlam : MonoBehaviour` | 클래스 Chapter 09, 상속 Chapter 12 |
| `[SerializeField] GameObject warningMark;` | 어트리뷰트 Chapter 31, `private` 필드 Chapter 09 |
| `float warnTime = 1f;` | `float` 리터럴 Chapter 02, 필드 Chapter 09 |
| `public int SlamCount { get; private set; }` | 자동 구현 프로퍼티와 `private set` Chapter 10 |
| `IEnumerator SlamLoop()`, `yield return` | 이터레이터 Chapter 32 |
| `StartCoroutine(SlamLoop())` | 코루틴 실행기 Chapter 32, 33-2 |
| `while (true)` | 무한 루프 Chapter 06 |
| `$"내려찍기 {SlamCount}회"` | 문자열 보간 Chapter 02 |

- `warningMark.SetActive(true)`는 예고 표시 오브젝트를 켜고, `false`는 끕니다.
- `while (true)`가 있어도 게임이 멈추지 않습니다. 매 바퀴 `yield return`에서 멈추고 메인 스레드를 Unity에 돌려주기 때문입니다. `yield return`이 없는 `while (true)`였다면 첫 프레임에서 영원히 빠져나오지 못해 화면이 멈춥니다.
- 보스 오브젝트가 파괴되면 코루틴도 멈추므로 무한 루프를 따로 끝낼 필요가 없습니다.

두 번째는 세이브 파일에서 최고 점수를 읽어 돌려주는 `async` 로딩입니다.

**Unity 스크립트** `BestScoreLoader.cs`

```csharp
using System;
using System.IO;
using System.Threading;
using UnityEngine;

public class BestScoreLoader : MonoBehaviour
{
    async Awaitable Start()
    {
        try
        {
            int best = await LoadBestScoreAsync();
            Debug.Log($"최고 점수: {best}");
        }
        catch (OperationCanceledException)
        {
            // 읽는 도중 이 오브젝트가 파괴됨
        }
    }

    async Awaitable<int> LoadBestScoreAsync()
    {
        CancellationToken token = destroyCancellationToken;
        string path = Path.Combine(Application.persistentDataPath, "best.txt");

        await Awaitable.BackgroundThreadAsync();
        int best = 0;
        if (File.Exists(path))
        {
            string text = File.ReadAllText(path);
            int.TryParse(text, out best);
        }

        await Awaitable.MainThreadAsync();
        token.ThrowIfCancellationRequested();
        return best;
    }
}
```

| 코드 | 배운 곳 |
|---|---|
| `async Awaitable Start()`, `await` | `async`/`await` Chapter 23, 33-3 |
| `async Awaitable<int>`, `return best;` | `Task<T>`처럼 결과를 돌려줌 Chapter 23, 33-3 |
| `try` / `catch (OperationCanceledException)` | 예외 처리 Chapter 16, 취소 Chapter 30 |
| `CancellationToken token = destroyCancellationToken;` | 취소 토큰 Chapter 30, 33-3 |
| `Path.Combine`, `File.Exists`, `File.ReadAllText` | 파일 입출력 Chapter 17 |
| `int.TryParse(text, out best)` | `TryParse`와 `out` Chapter 08 |
| `BackgroundThreadAsync`, `MainThreadAsync` | 스레드 33-1, 메인 스레드 규칙 33-6 |
| `token.ThrowIfCancellationRequested()` | 취소 확인 Chapter 30 |

- `Application.persistentDataPath`는 Unity가 정해 주는 저장 폴더 경로이고, Unity 기능이라 메인 스레드에서 읽습니다. 그래서 `BackgroundThreadAsync()`보다 먼저 경로를 만들어 둡니다.
- `destroyCancellationToken`도 `MonoBehaviour`의 멤버이므로 메인 스레드에 있을 때 `token` 변수에 받아 둡니다. 스레드 풀에서는 이 지역 변수만 씁니다.
- 파일 읽기는 스레드 풀의 스레드에서 합니다. 이미 메인 스레드 밖에 있으므로 `ReadAllTextAsync` 대신 기다리는 `ReadAllText`를 써도 화면이 멈추지 않습니다. `File`과 `int.TryParse`는 Unity 기능이 아닌 순수 C#이라 어느 스레드에서 불러도 됩니다.
- 메인 스레드로 돌아온 뒤 `ThrowIfCancellationRequested()`로 그사이 파괴되지 않았는지 확인합니다. 파괴되었다면 `OperationCanceledException`이 `Start`의 `catch`까지 전파되어 조용히 끝납니다.

Unity 2D 과정에서 만나는 코드는 대부분 첫 번째 스크립트 같은 코루틴입니다. 두 번째 스크립트처럼 결과를 돌려받아야 할 때 `Awaitable`을 씁니다. 두 스크립트 어디에도 이 과정에서 배우지 않은 C# 문법은 없고, 새로운 것은 `SetActive`, `Debug.Log`, `Application.persistentDataPath` 같은 Unity의 클래스와 메서드 이름뿐입니다.

## 연습문제

Unity 코드를 쓰는 문제는 콘솔에서 실행할 수 없으므로 정답 코드를 읽고 비교합니다. 콘솔 문제는 직접 실행해 출력 예와 같은지 확인합니다.

### 쉬움

#### 1. Task.Run으로 제곱 구하기

정수 `n`을 입력받아 `Task.Run` 안에서 `n * n`을 계산하고, `await`로 결과를 받아 출력하세요. 이어서 `Task.Run` 안의 스레드가 `Main`을 시작한 스레드와 같은지 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
결과: 49
Task.Run 안은 처음 스레드인가: False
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
        int n = int.Parse(Console.ReadLine() ?? "");
        int mainId = Thread.CurrentThread.ManagedThreadId;

        int runId = 0;
        int square = await Task.Run(() =>
        {
            runId = Thread.CurrentThread.ManagedThreadId;
            return n * n;
        });

        Console.WriteLine($"결과: {square}");
        Console.WriteLine($"Task.Run 안은 처음 스레드인가: {runId == mainId}");
    }
}
```

- `Task.Run`의 람다가 `n * n`을 돌려주므로 `Task.Run`은 `Task<int>`를 돌려주고, `await`가 49를 꺼냅니다.
- `Task.Run`의 람다는 스레드 풀의 스레드에서 실행되므로 `Main`을 시작한 스레드와 번호가 다릅니다.
- `Console.ReadLine()`은 `string?`을 돌려주므로 Chapter 28처럼 `?? ""`로 `null`을 막습니다.

</details>

#### 2. 메인 스레드 규칙 OX

다음 문장이 맞으면 O, 틀리면 X를 고르세요.

1. Unity는 `Update`를 프레임마다 스레드 풀의 다른 스레드에서 부른다.
2. `Task.Run` 안에서 `transform.position`을 바꿔도 된다.
3. Unity에서 `await Awaitable.WaitForSecondsAsync(...)` 다음 줄은 메인 스레드에서 실행된다.
4. `Debug.Log`는 `Task.Run` 안에서 불러도 된다.
5. 콘솔 프로그램에서 `await Task.Delay(...)` 다음 줄은 항상 `Main`을 시작한 스레드에서 실행된다.

<details><summary>정답</summary>

1. X. `Start`, `Update`, 충돌 함수는 모두 메인 스레드 하나에서 불립니다.
2. X. `transform`은 Unity 기능이라 메인 스레드에서만 쓸 수 있습니다. `UnityException`이 납니다.
3. O. `Awaitable`은 기다림이 끝나면 메인 스레드에서 이어 갑니다.
4. O. `Debug.Log`는 어느 스레드에서 불러도 되도록 만들어져 있습니다.
5. X. 콘솔에는 원래 스레드로 돌아가는 장치가 없어서 스레드 풀의 다른 스레드가 이어서 실행할 수 있습니다. 33-1의 실행 결과에서 `False`가 나왔습니다.

</details>

#### 3. 기다리기 표 채우기

빈칸 (가)\~(마)를 채우세요.

| 기다리는 것 | 코루틴 | `Awaitable` |
|---|---|---|
| 다음 프레임 | (가) | `await Awaitable.NextFrameAsync(destroyCancellationToken);` |
| 게임 시간 0.5초 | `yield return new WaitForSeconds(0.5f);` | (나) |
| `hp`가 0 이하가 될 때까지 | (다) | 해당 메서드 없음 |
| (라) | `yield return new WaitForSecondsRealtime(1f);` | 해당 메서드 없음 |
| 다음 물리 계산 시점 | (마) | `await Awaitable.FixedUpdateAsync(destroyCancellationToken);` |

<details><summary>정답</summary>

- (가) `yield return null;`
- (나) `await Awaitable.WaitForSecondsAsync(0.5f, destroyCancellationToken);`
- (다) `yield return new WaitUntil(() => hp <= 0);`
- (라) 실제 시간 1초. `Time.timeScale`이 0이어도 흐르는 시간입니다.
- (마) `yield return new WaitForFixedUpdate();`

</details>

#### 4. 깜빡이지 않는 함정

플레이어가 함정을 밟으면 함정이 0.5초 동안 빨갛게 변해야 합니다. 그런데 밟아도 색이 바뀌지 않고 오류도 나지 않습니다. 원인을 한 문장으로 쓰고 고치세요. `OnTriggerEnter2D`는 무엇이 함정 영역에 들어왔을 때 Unity가 부르는 메서드이고, `Collider2D other`는 들어온 상대입니다.

```csharp
using System.Collections;
using UnityEngine;

public class Trap : MonoBehaviour
{
    [SerializeField] SpriteRenderer spriteRenderer;

    void OnTriggerEnter2D(Collider2D other)
    {
        Blink();
    }

    IEnumerator Blink()
    {
        spriteRenderer.color = Color.red;
        yield return new WaitForSeconds(0.5f);
        spriteRenderer.color = Color.white;
    }
}
```

<details><summary>정답</summary>

원인: `Blink()`는 열거자를 만들기만 하고 `MoveNext()`를 불러 줄 실행기에 넘기지 않았으므로 첫 줄도 실행되지 않습니다.

```csharp
using System.Collections;
using UnityEngine;

public class Trap : MonoBehaviour
{
    [SerializeField] SpriteRenderer spriteRenderer;

    void OnTriggerEnter2D(Collider2D other)
    {
        StartCoroutine(Blink());
    }

    IEnumerator Blink()
    {
        spriteRenderer.color = Color.red;
        yield return new WaitForSeconds(0.5f);
        spriteRenderer.color = Color.white;
    }
}
```

- Chapter 32에서 이터레이터 메서드를 부르기만 하면 본문이 한 줄도 실행되지 않는 것을 보았습니다. Unity에서도 같습니다.
- `StartCoroutine(Blink())`로 Unity의 실행기에 넘기면 첫 `yield return`까지 바로 실행되고 0.5초 뒤 나머지가 실행됩니다.

</details>

#### 5. 도구 고르기

다음 세 가지에 코루틴, `async Awaitable`, `Task` 중 무엇이 어울리는지 고르고 이유를 한 줄씩 쓰세요.

1. 보스가 바닥에 빨간 예고 표시를 1초 띄운 뒤 내려찍는 연출
2. 세이브 파일을 읽어 그 결과인 최고 점수를 받아 타이틀 화면에 표시
3. 게임과 상관없이 콘솔 프로그램에서도 쓰는 점수 계산 라이브러리

<details><summary>정답</summary>

1. 코루틴. 결과값이 필요 없는 짧은 연출이고, 보스가 파괴되면 저절로 멈춥니다.
2. `async Awaitable`. 최고 점수라는 결과값을 `Awaitable<int>`로 돌려받아야 하고, 파일 읽기를 스레드 풀로 보낼 수 있습니다.
3. `Task`. Unity 기능을 쓰지 않는 순수 C# 코드라 콘솔과 Unity 어디서나 그대로 쓸 수 있습니다.

</details>

### 보통

#### 6. Task.Run 안의 transform 고치기

아래 Unity 코드는 실행하면 `UnityException`이 납니다. 이유를 한 문장으로 쓰고, 계산은 계속 `Task.Run`에서 하되 위치 바꾸기는 메인 스레드에서 하도록 고치세요. `CountSteps()`는 Unity 기능을 쓰지 않는 오래 걸리는 계산입니다.

```csharp
using System.Threading.Tasks;
using UnityEngine;

public class Tower : MonoBehaviour
{
    async Awaitable Start()
    {
        await Task.Run(() =>
        {
            int height = CountSteps();
            transform.position = new Vector3(0, height, 0);
        });
    }

    int CountSteps()
    {
        int steps = 0;
        for (int i = 0; i < 1000000; i++)
        {
            steps = (steps + i) % 10;
        }
        return steps;
    }
}
```

<details><summary>정답</summary>

이유: `Task.Run`의 람다는 스레드 풀의 스레드에서 실행되는데, `transform`은 메인 스레드에서만 쓸 수 있습니다.

```csharp
using System.Threading.Tasks;
using UnityEngine;

public class Tower : MonoBehaviour
{
    async Awaitable Start()
    {
        int height = await Task.Run(() => CountSteps());
        transform.position = new Vector3(0, height, 0);
    }

    int CountSteps()
    {
        int steps = 0;
        for (int i = 0; i < 1000000; i++)
        {
            steps = (steps + i) % 10;
        }
        return steps;
    }
}
```

- `Task.Run`은 계산 결과만 `Task<int>`로 돌려줍니다. 람다 안에는 Unity 기능이 없습니다.
- Unity에서는 `await` 뒤의 줄이 메인 스레드로 돌아와 실행되므로 `transform.position`을 바꿔도 됩니다.
- `Task.Run` 대신 `await Awaitable.BackgroundThreadAsync();`로 계산하고 `await Awaitable.MainThreadAsync();` 뒤에 위치를 바꿔도 같습니다.

</details>

#### 7. 페이드 아웃을 async로

아래 코루틴은 화면 요소를 11프레임에 걸쳐 투명하게 만듭니다. `canvasGroup.alpha`는 0이면 투명, 1이면 불투명한 값입니다. 이 코루틴을 `async Awaitable FadeOutAsync()`로 바꾸세요. 오브젝트가 도중에 파괴되면 조용히 끝나야 합니다. `Awaitable.NextFrameAsync`, `destroyCancellationToken`, `OperationCanceledException`을 쓰세요.

```csharp
IEnumerator FadeOut()
{
    for (int i = 10; i >= 0; i--)
    {
        canvasGroup.alpha = i / 10f;
        yield return null;
    }
}
```

<details><summary>정답</summary>

```csharp
using System;
using UnityEngine;

public class Fader : MonoBehaviour
{
    [SerializeField] CanvasGroup canvasGroup;

    public async Awaitable FadeOutAsync()
    {
        try
        {
            for (int i = 10; i >= 0; i--)
            {
                canvasGroup.alpha = i / 10f;
                await Awaitable.NextFrameAsync(destroyCancellationToken);
            }
        }
        catch (OperationCanceledException)
        {
            // 페이드 도중 파괴됨
        }
    }
}
```

- `yield return null;`이 `await Awaitable.NextFrameAsync(destroyCancellationToken);`으로 바뀌었습니다. 둘 다 다음 프레임까지 기다립니다.
- 반환형이 `IEnumerator`에서 `async Awaitable`로, 이름은 `Async`로 끝나게 바뀌었습니다.
- 토큰을 넘겼으므로 파괴되면 `await`에서 `OperationCanceledException`이 나고, `catch`가 받아 조용히 끝납니다.
- `i / 10f`는 `10f`가 `float`이라 실수 나눗셈이 됩니다(Chapter 04).

</details>

#### 8. 무거운 합계는 다른 스레드에서

정수 `n`을 입력받아 1부터 `n`까지의 합을 `Task.Run` 안에서 계산하세요. 결과 출력은 33-6처럼 큐에 넣고, 메인 스레드의 반복문이 큐에서 꺼내 실행해야 합니다. 계산한 스레드와 출력한 스레드가 메인 스레드인지도 함께 출력하세요. 메인 반복문은 출력이 끝나면 멈춥니다.

**입력 예**

```text
100
```

**출력 예**

```text
계산한 스레드가 메인인가: False
출력한 스레드가 메인인가: True
합계: 5050
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Concurrent;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static void Main()
    {
        int n = int.Parse(Console.ReadLine() ?? "");
        int mainId = Thread.CurrentThread.ManagedThreadId;
        ConcurrentQueue<Action> mainQueue = new ConcurrentQueue<Action>();
        bool done = false;

        Task.Run(() =>
        {
            long sum = 0;
            for (int i = 1; i <= n; i++)
            {
                sum += i;
            }
            bool computedOnMain = Thread.CurrentThread.ManagedThreadId == mainId;

            mainQueue.Enqueue(() =>
            {
                Console.WriteLine($"계산한 스레드가 메인인가: {computedOnMain}");
                Console.WriteLine($"출력한 스레드가 메인인가: {Thread.CurrentThread.ManagedThreadId == mainId}");
                Console.WriteLine($"합계: {sum}");
                done = true;
            });
        });

        while (!done)
        {
            while (mainQueue.TryDequeue(out Action? action))
            {
                action();
            }
            Thread.Sleep(16);
        }
    }
}
```

- 바깥 람다는 스레드 풀에서 실행되어 합계를 구하고, 안쪽 람다를 큐에 넣기만 합니다. 안쪽 람다는 아직 실행되지 않습니다.
- 메인 스레드의 `while (!done)`이 큐에서 안쪽 람다를 꺼내 실행하므로 "출력한 스레드"는 메인 스레드입니다.
- `done = true`도 안쪽 람다 안, 곧 메인 스레드에서 바뀌므로 메인 반복문이 바로 다음 검사에서 멈춥니다.
- `Thread.Sleep(16)`은 한 프레임을 약 16ms로 흉내 낸 것입니다. 합계는 큰 `n`을 대비해 `long`으로 구합니다.

</details>

### 어려움

#### 9. 콘솔 메인 스레드 디스패처

33-6의 메인 루프를 넓혀, 여러 작업의 결과를 프레임 번호와 함께 적용하는 프로그램을 만드세요.

- 메인 루프는 6프레임을 돌고, 프레임마다 `프레임 N`을 출력한 뒤 큐에 들어온 일을 모두 실행하고 200ms 쉽니다.
- 프레임 1에서 작업 두 개를 `Task.Run`으로 시작합니다.
  - 골드 작업: 300ms 걸리는 계산으로 흉내 내고(`Thread.Sleep(300)`), 처치 보상 `{ 120, 80, 250 }`의 합을 구합니다.
  - 경험치 작업: 700ms 걸리는 계산으로 흉내 내고, 처치 수 `{ 3, 5, 4 }`에 각각 100을 곱해 더합니다.
- 두 작업은 결과를 직접 출력하지 않고 `Post(Action)` 메서드로 큐에 "적용하기"를 넣습니다. 적용하는 메서드는 값과 함께 지금이 메인 스레드인지 출력합니다.

**입력 예**

없음

**출력 예**

```text
프레임 1
프레임 2
프레임 3
  골드 적용: 450 (메인 스레드: True)
프레임 4
프레임 5
  경험치 적용: 1200 (메인 스레드: True)
프레임 6
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Concurrent;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static ConcurrentQueue<Action> mainQueue = new ConcurrentQueue<Action>();
    static int mainId;

    static void Post(Action action)
    {
        mainQueue.Enqueue(action);
    }

    static void Apply(string label, int value)
    {
        bool onMain = Thread.CurrentThread.ManagedThreadId == mainId;
        Console.WriteLine($"  {label} 적용: {value} (메인 스레드: {onMain})");
    }

    static void Main()
    {
        mainId = Thread.CurrentThread.ManagedThreadId;
        int[] drops = { 120, 80, 250 };
        int[] kills = { 3, 5, 4 };

        for (int frame = 1; frame <= 6; frame++)
        {
            Console.WriteLine($"프레임 {frame}");

            if (frame == 1)
            {
                Task.Run(() =>
                {
                    Thread.Sleep(300);
                    int gold = 0;
                    foreach (int drop in drops)
                    {
                        gold += drop;
                    }
                    Post(() => Apply("골드", gold));
                });
                Task.Run(() =>
                {
                    Thread.Sleep(700);
                    int exp = 0;
                    foreach (int kill in kills)
                    {
                        exp += kill * 100;
                    }
                    Post(() => Apply("경험치", exp));
                });
            }

            while (mainQueue.TryDequeue(out Action? action))
            {
                action();
            }
            Thread.Sleep(200);
        }
    }
}
```

- 프레임은 약 0ms, 200ms, 400ms, 600ms, 800ms, 1000ms에 시작합니다. 골드 작업은 300ms쯤 끝나 큐에 넣으므로 400ms에 시작하는 프레임 3에서 적용됩니다.
- 경험치 작업은 700ms쯤 끝나므로 800ms에 시작하는 프레임 5에서 적용됩니다.
- `Post`는 큐에 넣기만 하고, 실제 `Apply`는 언제나 메인 루프가 부릅니다. 그래서 두 줄 모두 `메인 스레드: True`입니다.
- 작업 시간과 프레임 시작 시각 사이에 100ms씩 여유를 두었으므로, 컴퓨터가 조금 느려도 적용되는 프레임이 바뀌지 않습니다.
- Unity의 `MainThreadAsync()`와 `await` 뒤의 이어 가기가 이 `Post`와 메인 루프를 엔진 안에서 대신 해 줍니다.

</details>

#### 10. 보스 패턴 두 방식으로

보스가 "예고 표시 켜기 → `warnTime`초 기다림 → 예고 끄고 내려찍기 로그 → `restTime`초 쉬기"를 반복합니다. 이 동작을 `BossPatternCoroutine`에는 코루틴으로, `BossPatternAsync`에는 `async Awaitable Start()`로 쓰세요. `async` 쪽은 보스가 파괴되면 조용히 끝나야 합니다. 그리고 보스 오브젝트를 `SetActive(false)`로 꺼 두었을 때 두 방식이 어떻게 다르게 동작하는지 설명하세요.

<details><summary>정답</summary>

```csharp
using System.Collections;
using UnityEngine;

public class BossPatternCoroutine : MonoBehaviour
{
    [SerializeField] GameObject warningMark;
    [SerializeField] float warnTime = 1f;
    [SerializeField] float restTime = 2f;

    void Start()
    {
        StartCoroutine(PatternLoop());
    }

    IEnumerator PatternLoop()
    {
        while (true)
        {
            warningMark.SetActive(true);
            yield return new WaitForSeconds(warnTime);

            warningMark.SetActive(false);
            Debug.Log("내려찍기!");

            yield return new WaitForSeconds(restTime);
        }
    }
}
```

```csharp
using System;
using UnityEngine;

public class BossPatternAsync : MonoBehaviour
{
    [SerializeField] GameObject warningMark;
    [SerializeField] float warnTime = 1f;
    [SerializeField] float restTime = 2f;

    async Awaitable Start()
    {
        try
        {
            while (true)
            {
                warningMark.SetActive(true);
                await Awaitable.WaitForSecondsAsync(warnTime, destroyCancellationToken);

                warningMark.SetActive(false);
                Debug.Log("내려찍기!");

                await Awaitable.WaitForSecondsAsync(restTime, destroyCancellationToken);
            }
        }
        catch (OperationCanceledException)
        {
            // 보스가 파괴됨
        }
    }
}
```

- 두 코드의 `while (true)` 본문은 같고, `yield return new WaitForSeconds(...)`가 `await Awaitable.WaitForSecondsAsync(..., destroyCancellationToken)`으로 바뀌었을 뿐입니다.
- 코루틴은 보스가 파괴되면 자동으로 멈춥니다. `async` 쪽은 `destroyCancellationToken`이 취소되어 `await`에서 `OperationCanceledException`이 나고 `catch`에서 끝납니다. 토큰을 빼면 보스가 파괴된 뒤에도 `while (true)`가 계속 돕니다. 예고 표시가 보스와 함께 파괴되었다면 `warningMark.SetActive`에서 `MissingReferenceException`이 납니다.
- `SetActive(false)`로 보스를 끄면 코루틴은 멈추고, 다시 켜도 저절로 이어지지 않습니다. 다시 시작하려면 `StartCoroutine`을 또 불러야 합니다.
- `async` 쪽은 오브젝트를 꺼도 파괴가 아니므로 토큰이 취소되지 않습니다. 보스가 꺼져 있는 동안에도 기다림이 계속되고 예고 표시를 켜고 끄며 로그를 남깁니다. 꺼진 동안 멈춰야 한다면 코루틴이 더 어울리고, `async`로 쓰려면 반복할 때마다 오브젝트가 켜져 있는지 직접 확인해야 합니다.

</details>

---

[<< 이전 문서](./32-ienumerator-yield.md) / ...

[상위 문서로 돌아가기](./README.md)
