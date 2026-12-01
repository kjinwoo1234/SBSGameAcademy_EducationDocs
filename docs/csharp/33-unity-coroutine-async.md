# Chapter 33 유니티의 코루틴과 async 미리 보기

## 학습 목표
- Unity 코드가 **메인 스레드** 한 곳에서 프레임 단위로 돈다는 것을 이해하고, 다른 스레드에서 Unity 기능을 쓰면 안 되는 이유를 설명할 수 있다.
- 같은 "기다렸다가 이어서 하기"를 코루틴(`IEnumerator`)과 `async Awaitable` 두 방식으로 읽고 쓸 수 있다.
- Chapter 28의 `CancellationToken`을 오브젝트 파괴와 연결해, 사라진 오브젝트를 건드리는 실수를 막을 수 있다.

## 본문

이 장은 Chapter 20·27의 `async`/`await`와 Chapter 32의 `yield`를 Unity로 이어 주는 **다리**입니다. 33-1만 콘솔에서 실행하고, 나머지 코드는 Unity 스크립트라 지금은 **읽기만** 합니다. 2D 과정 Chapter 21에서 코루틴을 처음 쓸 때 이 장을 다시 펼쳐 보세요. 이 자료의 Unity 코드는 Unity 6 기준입니다.

### 33-1 await 뒤에는 어느 스레드인가

**스레드**는 코드를 실제로 한 줄씩 실행하는 일꾼입니다. 프로그램은 일꾼을 여러 명 둘 수 있습니다. 콘솔 프로그램에서 `await` 뒤의 코드는 **처음과 다른 일꾼**이 이어서 실행할 수 있습니다. 아래를 실행해 `await` 전후의 스레드 번호를 비교해 보세요. 번호 자체는 실행할 때마다 다를 수 있습니다.

```csharp
using System;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        int before = Thread.CurrentThread.ManagedThreadId;
        await Task.Delay(100);
        int after = Thread.CurrentThread.ManagedThreadId;

        Console.WriteLine($"같은 스레드인가: {before == after}");

        int inRun = await Task.Run(() => Thread.CurrentThread.ManagedThreadId);
        Console.WriteLine($"Task.Run 안은 처음 스레드인가: {inRun == before}");
    }
}
```

**예상 출력**

```text
같은 스레드인가: False
Task.Run 안은 처음 스레드인가: False
```

**코드 해석**
- `Thread.CurrentThread.ManagedThreadId`는 지금 코드를 실행 중인 스레드의 번호입니다.
- 콘솔에서는 `await Task.Delay` 뒤를 **스레드 풀**(미리 준비된 일꾼 무리)의 다른 스레드가 이어서 실행합니다.
- `Task.Run(...)`은 람다를 처음부터 다른 스레드에서 실행합니다.

**Unity는 다릅니다.** Unity는 `Start`, `Update`, 충돌 함수 등 우리 스크립트를 모두 **메인 스레드** 하나에서 프레임마다 차례로 부릅니다. 그리고 `Transform`, `GameObject`, `SpriteRenderer` 같은 Unity 기능은 **메인 스레드에서만** 쓸 수 있습니다. 다른 스레드에서 `transform.position`을 건드리면 "메인 스레드에서만 부를 수 있다"는 `UnityException`이 납니다.

| 상황 | 콘솔 | Unity |
|---|---|---|
| `await Task.Delay(...)` 뒤 | 다른 스레드일 수 있음 | 메인 스레드로 돌아옴. Unity 기능 사용 가능 |
| `Task.Run(() => ...)` 안 | 다른 스레드 | 다른 스레드. **Unity 기능 사용 금지** |
| 메인 스레드에서 오래 걸리는 계산 | 그동안 다음 줄이 늦어짐 | 그동안 **화면이 멈춤**(프레임이 안 넘어감) |

### 33-2 코루틴 다시 보기

Chapter 32에서 콘솔로 만든 실행기를 Unity에서는 `StartCoroutine`이 대신합니다. 아래는 맞았을 때 0.12초 동안 붉게 깜빡이는 코드입니다.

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
            StopCoroutine(running);   // 이미 깜빡이는 중이면 멈추고 처음부터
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

- `StartCoroutine(Flash())`는 `Coroutine` 핸들을 돌려줍니다. 이 핸들로 `StopCoroutine`을 부르면 그 코루틴만 멈춥니다.
- `WaitForSeconds`는 게임 시간(`Time.timeScale`의 영향을 받는 시간)으로 기다립니다. 일시정지 중에도 흐르는 실제 시간으로 기다리려면 `WaitForSecondsRealtime`을 씁니다.
- 코루틴은 그것을 시작한 **게임 오브젝트가 비활성화되거나 파괴되면** 자동으로 멈춥니다. 그래서 사라진 오브젝트를 건드릴 걱정이 적습니다.

| `yield return` 뒤에 오는 것 | 기다리는 것 |
|---|---|
| `null` | 다음 프레임 |
| `new WaitForSeconds(초)` | 게임 시간으로 몇 초 |
| `new WaitForSecondsRealtime(초)` | 실제 시간으로 몇 초 |
| `new WaitUntil(() => 조건)` | 람다 조건이 `true`가 될 때까지 |
| 다른 코루틴의 `StartCoroutine(...)` | 그 코루틴이 끝날 때까지 |

### 33-3 async Awaitable

Unity 6에서는 Chapter 20의 `async`/`await`를 Unity 방식으로 쓸 수 있는 **`Awaitable`** 타입을 제공합니다. `Task` 자리에 `Awaitable`을, `Task<T>` 자리에 `Awaitable<T>`를 씁니다. 33-2의 깜빡임을 `async`로 바꾸면 이렇게 됩니다.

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
            // 기다리는 도중 오브젝트가 파괴됨. 아무것도 하지 않는다
        }
    }
}
```

- `async Awaitable`은 Chapter 20의 `async Task`와 같은 자리입니다. 기다린 뒤에도 **메인 스레드**에서 이어지므로 `spriteRenderer`를 써도 됩니다.
- `Awaitable.WaitForSecondsAsync(초, 토큰)`이 `yield return new WaitForSeconds(초)`에 해당합니다.
- **`destroyCancellationToken`**은 모든 `MonoBehaviour`가 가진 `CancellationToken`입니다. 이 컴포넌트가 파괴되면 취소됩니다. Chapter 28처럼 토큰을 넘기면, 기다리는 도중 파괴됐을 때 `OperationCanceledException`이 나고 남은 줄(`Color.white`)을 건너뜁니다.
- 코루틴과 달리 `async` 메서드는 오브젝트가 사라져도 **알아서 멈추지 않습니다.** 토큰을 넘기지 않으면 파괴된 `spriteRenderer`를 건드려 오류(`MissingReferenceException`)가 날 수 있습니다.

자주 쓰는 `Awaitable` 기능은 아래와 같습니다.

| 코드 | 코루틴으로 치면 |
|---|---|
| `await Awaitable.NextFrameAsync(token);` | `yield return null;` |
| `await Awaitable.WaitForSecondsAsync(초, token);` | `yield return new WaitForSeconds(초);` |
| `await Awaitable.FixedUpdateAsync(token);` | `yield return new WaitForFixedUpdate();` |
| `await Awaitable.BackgroundThreadAsync();` | (없음) 이후 줄을 다른 스레드에서 실행 |
| `await Awaitable.MainThreadAsync();` | (없음) 메인 스레드로 돌아옴 |

`async`의 장점은 **결과값을 돌려받기 쉽다**는 점입니다. 코루틴은 값을 돌려줄 수 없지만, `Awaitable<T>`는 `Task<T>`처럼 결과를 `await`로 받습니다. 무거운 계산은 다른 스레드에서 하고, 결과를 화면에 쓸 때만 메인 스레드로 돌아오는 모양은 이렇습니다.

```csharp
async Awaitable<int> CountPathsAsync()
{
    await Awaitable.BackgroundThreadAsync();
    int result = HeavyCalculation();      // 여기서는 Unity 기능 금지
    await Awaitable.MainThreadAsync();
    return result;
}

async Awaitable Start()
{
    int paths = await CountPathsAsync();
    Debug.Log($"경로 수: {paths}");      // 메인 스레드라 Unity 기능 사용 가능
}
```

- `Start`도 `async Awaitable Start()`로 쓸 수 있습니다. 다만 Unity는 이 `Start`가 끝나기를 기다리지 않습니다. `await`에서 멈춰 있는 동안에도 `Update`는 매 프레임 불립니다.
- `HeavyCalculation()`은 순수 C# 계산이라고 가정합니다. 이 구간에서 `transform` 등을 건드리면 33-1의 오류가 납니다.

### 33-4 무엇을 쓸까

| 도구 | 어울리는 일 | 장점 | 주의점 |
|---|---|---|---|
| 코루틴 | 연출, 순서가 있는 짧은 동작(깜빡임, 예고 후 공격) | 오브젝트가 꺼지면 자동으로 멈춤. 2D 과정 전체가 이 방식 | 결과값을 돌려줄 수 없음 |
| `async Awaitable` | 결과가 필요한 대기, 여러 단계의 로딩, 다른 스레드 계산 | `try-catch`, 반환값, Chapter 28 취소를 그대로 씀 | `destroyCancellationToken`을 직접 넘겨야 함 |
| `Task` | Unity와 상관없는 순수 C# 라이브러리 코드 | 일반 .NET 코드와 호환 | `Task.Delay`는 일시정지(`timeScale`)를 모름. Play 모드를 멈춰도 계속 돌 수 있음 |

이 과정의 2D 장은 **코루틴**을 기본으로 씁니다. `Awaitable`은 코루틴이 익숙해진 뒤, 결과값이나 취소가 필요할 때 꺼내는 도구로 생각하면 됩니다.

### 33-5 실수 포인트

- **코루틴을 그냥 부르기**: `Flash();`는 아무 일도 하지 않습니다. `StartCoroutine(Flash());` (Chapter 32)
- **토큰 빼먹기**: `async Awaitable` 안에서 기다릴 때 `destroyCancellationToken`을 넘기지 않으면, 파괴된 뒤에 남은 줄이 실행될 수 있습니다.
- **`async void`**: Chapter 20처럼 호출한 쪽이 기다리거나 예외를 잡을 수 없습니다. Unity에서도 `async Awaitable`로 씁니다.
- **같은 `Awaitable`을 두 번 `await`**: Unity는 `Awaitable` 객체를 재사용하므로, 한 번 `await`한 `Awaitable`을 변수에 담아 두고 다시 `await`하면 안 됩니다. `Task`와 다른 점입니다.
- **다른 스레드에서 Unity 기능 쓰기**: `Task.Run` 안이나 `BackgroundThreadAsync()` 뒤에서는 `transform`, `GetComponent` 같은 Unity 기능을 쓰지 않습니다. (`Debug.Log`는 예외적으로 어느 스레드에서나 쓸 수 있습니다.) 결과를 쓸 때는 메인 스레드로 돌아옵니다.

이 장에서는 코루틴과 `Awaitable`의 기본 사용과 선택 기준까지입니다. `Awaitable`의 완료 소스, 씬 비동기 로딩 같은 내용은 Unity 과정에서 필요할 때 다룹니다.

### 연습문제

**문제 1**
- 문제: 아래 Unity 코드는 실행하면 오류가 납니다. 이유를 한 줄로 쓰고, 고친 코드를 쓰세요.
  ```csharp
  async Awaitable Start()
  {
      await Task.Run(() =>
      {
          transform.position = new Vector3(0, 5, 0);
      });
  }
  ```
- 입력: 없음
- 출력: 이유 한 줄 + 고친 코드
- 조건: 위치 바꾸기는 메인 스레드에서 할 것

**문제 2**
- 문제: 아래 코루틴을 `async Awaitable`로 바꾸세요. 오브젝트가 파괴되면 조용히 끝나야 합니다.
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
- 입력: 없음
- 출력: 바꾼 코드
- 조건: `Awaitable.NextFrameAsync`, `destroyCancellationToken`, `OperationCanceledException` 사용

**문제 3**
- 문제: 다음 세 가지에 코루틴, `async Awaitable`, `Task` 중 무엇이 어울리는지 고르고 이유를 한 줄씩 쓰세요.
  1. 보스가 바닥에 빨간 예고 표시를 1초 띄운 뒤 내려찍는 연출
  2. 저장 파일을 읽어 그 결과(최고 점수)를 받아 타이틀 화면에 표시
  3. 게임과 상관없이 콘솔 프로그램에서도 쓰는 점수 계산 라이브러리
- 입력: 없음
- 출력: 세 줄
- 조건: 33-4 표를 근거로 쓸 것

### 정답 포인트

- 문제 1: `Task.Run` 안은 다른 스레드라 `transform`을 쓸 수 없다. 계산이 필요 없다면 `Task.Run` 없이 `transform.position = ...`을 바로 쓰고, 필요하다면 계산만 `Task.Run`(또는 `BackgroundThreadAsync`)에서 하고 `await` 뒤 메인 스레드에서 위치를 바꾼다
- 문제 2: `async Awaitable FadeOutAsync() { try { for (...) { canvasGroup.alpha = i / 10f; await Awaitable.NextFrameAsync(destroyCancellationToken); } } catch (OperationCanceledException) { } }`
- 문제 3: 1은 코루틴(짧은 연출, 오브젝트와 함께 자동 정지), 2는 `async Awaitable`(결과값을 받아야 함), 3은 `Task`(Unity와 무관한 순수 C#)
- 공통: Unity 기능은 메인 스레드에서만 쓰고, `async`로 기다릴 때는 `destroyCancellationToken`을 넘긴다

---

[상위 문서로 돌아가기](./README.md)
