# Chapter 10 UnityWebRequest로 랭킹 올리고 받기

## 학습 목표

- `UnityWebRequest.Get`으로 서버에 GET 요청을 보내고, 코루틴과 `Awaitable` 두 방식으로 응답을 기다릴 수 있다.
- `UnityWebRequest.Post`로 JSON 본문을 보내 점수를 올리고, 응답 JSON을 `JsonUtility`로 읽을 수 있다.
- 서버가 꺼져 있거나 요청을 거절했을 때를 `result`와 `responseCode`로 구별해 알맞은 안내를 띄울 수 있다.
- 받은 랭킹을 UI에 목록으로 보여 주고, 클라이언트가 보낸 점수를 믿으면 안 되는 이유를 설명할 수 있다.

## 본문

이 장을 하는 동안에는 Chapter 09의 `RankingServer`를 Visual Studio에서 실행해 켜 둡니다. 서버 창을 닫으면 Unity는 서버에 연결하지 못합니다.

### 10-1 유니티에서 서버에 요청 보내기

Chapter 09에서는 브라우저와 `curl`이 클라이언트였습니다. 이제 Lantern이 클라이언트가 됩니다. Unity에서 HTTP 요청을 보내는 도구가 **`UnityWebRequest`**입니다. 요청 객체를 만들고, 보내고, 응답이 올 때까지 기다린 뒤 결과를 읽습니다.

요청을 보내고 응답이 오기까지는 짧아도 몇십 밀리초, 서버가 멀거나 느리면 몇 초가 걸립니다. 그동안 게임이 멈춰 있으면 안 되므로, C# 과정 Chapter 33에서 배운 **코루틴**이나 **`Awaitable`**로 기다립니다. 기다리는 동안에도 다른 스크립트의 `Update`는 계속 돌아 화면이 움직입니다.

Unity 6은 보안 때문에 기본으로 `https://`가 아닌 `http://` 주소로 요청하지 못하게 막아 둡니다. 우리 서버는 같은 PC의 시험용 `http://` 서버이므로 허용해 줍니다.

1. **Edit > Project Settings > Player**를 연다.
2. **Other Settings**의 **Configuration** 묶음에서 **Allow downloads over HTTP\***를 `Always allowed`로 바꾼다.

![Player Settings: 1 Other Settings의 Configuration 묶음, 2 Allow downloads over HTTP* 목록에서 고른 Always allowed](./img/10-allow-http.png)

실제로 출시하는 게임의 서버는 주고받는 내용을 암호로 감싸는 `https://`를 써야 하고, 그때는 이 설정을 다시 `Not allowed`로 돌려 둡니다.

### 10-2 응답 모양 맞추기

서버가 보내는 JSON을 `JsonUtility`로 읽으려면, 같은 모양의 저장용 클래스가 Unity 쪽에도 있어야 합니다. Chapter 09의 서버 클래스는 속성으로 만들었지만, `JsonUtility`는 Chapter 02처럼 **public 필드**만 읽습니다. 그래서 이름은 똑같이, 모양은 필드로 다시 적습니다.

`Assets/_Lantern/Scripts`에 `Ranking` 폴더를 만들고 `RankingData` 스크립트를 만듭니다.

```csharp
using System.Collections.Generic;

namespace Lantern.Ranking
{
    /// <summary>랭킹 한 줄. 서버의 ScoreEntry와 키 이름이 같아야 한다.</summary>
    [System.Serializable]
    public class ScoreEntry
    {
        public string Name;
        public int Score;
    }

    /// <summary>GET /scores 응답. {"Entries":[...]}</summary>
    [System.Serializable]
    public class ScoreList
    {
        public List<ScoreEntry> Entries = new List<ScoreEntry>();
    }

    /// <summary>POST /scores 응답. {"Rank":2}</summary>
    [System.Serializable]
    public class SubmitResult
    {
        public int Rank;
    }

    /// <summary>서버가 거절할 때의 응답. {"Error":"..."}</summary>
    [System.Serializable]
    public class ErrorBody
    {
        public string Error;
    }
}
```

#### 코드 해석

- `Name`, `Score`, `Entries`, `Rank`, `Error`: Chapter 09의 서버가 쓰는 JSON 키와 대소문자까지 같습니다. 하나라도 다르면 Chapter 02의 02-4처럼 오류 없이 빈 값으로 남아, 원인을 찾기 어렵습니다.
- `ScoreList`가 `List`를 감싼 이유: `JsonUtility`는 맨 바깥이 `{ }` 객체여야 읽을 수 있습니다. 서버도 그래서 `{"Entries":[…]}` 모양으로 보냈습니다.
- 한 파일에 클래스 넷을 두었습니다. 모두 서버와 주고받는 모양이라 함께 보는 것이 편합니다.

### 10-3 UnityWebRequest.Get을 코루틴으로

먼저 2D 과정 내내 쓴 코루틴으로 랭킹을 받아 Console에 찍어 봅니다. **`UnityWebRequest.Get(주소)`**는 GET 요청 객체를 만듭니다. **`SendWebRequest()`**로 보내고, 그 결과를 `yield return`하면 응답이 올 때까지 코루틴이 멈췄다가 이어집니다.

`Scripts/Ranking`에 `RankingClient`를 만듭니다. 새 씬 `Ranking`을 만들어 `Assets/_Lantern/Scenes`에 저장하고, 빈 오브젝트 `RankingClient`를 만들어 붙인 뒤 실행합니다.

```csharp
using System.Collections;
using UnityEngine;
using UnityEngine.Networking;

namespace Lantern.Ranking
{
    /// <summary>랭킹 서버와 주고받는다.</summary>
    public sealed class RankingClient : MonoBehaviour
    {
        [SerializeField] string serverAddress = "http://localhost:5000";

        void Start() => StartCoroutine(LoadTopRoutine(3));

        IEnumerator LoadTopRoutine(int limit)
        {
            using (UnityWebRequest request = UnityWebRequest.Get($"{serverAddress}/scores?limit={limit}"))
            {
                yield return request.SendWebRequest();

                if (request.result != UnityWebRequest.Result.Success)
                {
                    Debug.LogWarning($"랭킹을 받지 못했습니다: {request.error}");
                    yield break;
                }

                ScoreList list = JsonUtility.FromJson<ScoreList>(request.downloadHandler.text);
                for (int i = 0; i < list.Entries.Count; i++)
                {
                    Debug.Log($"{i + 1}. {list.Entries[i].Name} {list.Entries[i].Score}");
                }
            }
        }
    }
}
```

**예상 출력** (Console 창, Chapter 09의 09-7에서 넷을 올린 서버)

```text
1. Seoa 1500
2. Arin 1200
3. Hajun 1200
```

#### 코드 해석

- `using UnityEngine.Networking;`: `UnityWebRequest`가 들어 있는 이름 공간입니다.
- `serverAddress`: 서버 주소를 Inspector 칸으로 둡니다. 서버를 다른 PC로 옮기거나 포트를 바꿔도 코드를 고치지 않습니다.
- `using (UnityWebRequest request = …)`: 요청 객체도 내부에서 연결과 메모리를 붙잡으므로 다 쓰면 닫습니다. C# 과정 Chapter 24의 `using`입니다.
- `yield return request.SendWebRequest();`: 요청을 보내고, 응답이 오거나 실패할 때까지 기다립니다. 기다리는 동안 게임은 계속 움직입니다.
- `request.result`: 결과 종류입니다. `UnityWebRequest.Result.Success`면 2로 시작하는 상태 코드를 받았다는 뜻입니다. 다른 경우는 10-6에서 봅니다.
- `request.error`: 실패했을 때 무엇이 잘못됐는지 알려 주는 영어 문장입니다.
- `request.downloadHandler.text`: 응답 본문을 글자로 꺼냅니다. 이것을 `JsonUtility.FromJson`에 넘깁니다.
- `yield break`: C# 과정 Chapter 32에서 배운, 코루틴을 여기서 끝내는 문입니다.

서버 창에도 `GET /scores`가 한 줄 찍힙니다. 서버를 끄고 다시 실행해 보면 `랭킹을 받지 못했습니다: Cannot connect to destination host` 같은 경고가 나옵니다.

### 10-4 Awaitable로 바꾸기

코루틴은 결과값을 돌려줄 수 없습니다. 그래서 10-3은 받은 랭킹을 코루틴 안에서 바로 찍었습니다. 하지만 랭킹을 받는 일과 화면에 그리는 일은 다른 스크립트가 맡는 편이 좋습니다. C# 과정 Chapter 33에서 본 것처럼 **`async Awaitable<T>`**는 기다린 뒤 결과를 돌려줄 수 있습니다. 결과가 필요한 서버 요청에 잘 맞습니다.

`SendWebRequest()`를 `await`할 때는 **`Awaitable.FromAsyncOperation(작업, 토큰)`**으로 감쌉니다. 토큰으로 C# 과정 Chapter 33의 `destroyCancellationToken`을 넘기면, 응답을 기다리는 도중 씬이 바뀌어 이 컴포넌트가 사라졌을 때 기다림이 취소됩니다.

`RankingClient`를 아래로 바꿉니다. 받기에 실패하면 `null`을 돌려주고, 무엇이 잘못됐는지는 `LastError`에 적어 둡니다.

```csharp
using System;
using UnityEngine;
using UnityEngine.Networking;

namespace Lantern.Ranking
{
    /// <summary>랭킹 서버와 주고받는다. 실패하면 null을 돌려주고 LastError에 이유를 남긴다.</summary>
    public sealed class RankingClient : MonoBehaviour
    {
        [SerializeField] string serverAddress = "http://localhost:5000";
        [Tooltip("이 시간(초) 안에 응답이 없으면 실패로 본다")]
        [SerializeField, Min(1)] int timeoutSeconds = 5;

        public string LastError { get; private set; } = "";

        public async Awaitable<ScoreList> GetTopAsync(int limit)
        {
            using (UnityWebRequest request = UnityWebRequest.Get($"{serverAddress}/scores?limit={limit}"))
            {
                request.timeout = timeoutSeconds;
                await Awaitable.FromAsyncOperation(request.SendWebRequest(), destroyCancellationToken);

                if (request.result != UnityWebRequest.Result.Success)
                {
                    LastError = $"서버에 연결하지 못했습니다: {request.error}";
                    return null;
                }
                return Parse<ScoreList>(request);
            }
        }

        T Parse<T>(UnityWebRequest request) where T : class
        {
            try
            {
                return JsonUtility.FromJson<T>(request.downloadHandler.text);
            }
            catch (Exception)
            {
                LastError = "서버의 응답을 읽지 못했습니다";
                return null;
            }
        }
    }
}
```

시험용으로 `Start`를 하나 더해 실행해 봅니다. 시험이 끝나면 지웁니다.

```csharp
async Awaitable Start()
{
    ScoreList list = await GetTopAsync(3);
    if (list == null)
    {
        Debug.LogWarning(LastError);
        return;
    }
    Debug.Log($"받은 줄 수: {list.Entries.Count}, 1등: {list.Entries[0].Name}");
}
```

**예상 출력** (Console 창)

```text
받은 줄 수: 3, 1등: Seoa
```

#### 코드 해석

- `async Awaitable<ScoreList> GetTopAsync(int limit)`: 기다렸다가 `ScoreList`를 돌려주는 함수입니다. 부르는 쪽은 `await GetTopAsync(3)`으로 결과를 받습니다. C# 과정 Chapter 23의 `async Task<T>`와 같은 자리입니다.
- `request.timeout = timeoutSeconds;`: 서버가 켜져 있지만 대답이 없을 때 끝없이 기다리지 않도록, 5초가 지나면 실패로 끝냅니다.
- `Awaitable.FromAsyncOperation(…, destroyCancellationToken)`: 기다리는 도중 이 컴포넌트가 파괴되면 `OperationCanceledException`이 나서, 사라진 오브젝트를 건드리는 줄로 넘어가지 않습니다. 이 예외는 부르는 쪽에서 잡습니다. 10-7에서 봅니다.
- `Parse<T>`: Chapter 02의 `SaveFiles.Read`처럼 JSON 해석 실패를 `try-catch`로 잡아 `null`로 바꿉니다. 서버가 JSON이 아닌 글을 보내도 게임이 멈추지 않습니다.
- `async Awaitable Start()`: C# 과정 Chapter 33에서 본 것처럼 `Start`도 기다릴 수 있습니다.

| 방법 | 결과 돌려주기 | 오브젝트가 사라질 때 | 이 장에서 |
|---|---|---|---|
| 코루틴 `IEnumerator` | 못 한다. 코루틴 안에서 바로 써야 한다 | 저절로 멈춘다 | 10-3에서 동작 확인 |
| `async Awaitable<T>` | `await`로 받는다 | 토큰을 넘겨야 멈춘다 | 10-4부터 계속 사용 |

### 10-5 UnityWebRequest.Post로 점수 올리기

점수를 올릴 때는 **`UnityWebRequest.Post(주소, 본문, 본문 형식)`**을 씁니다. 본문에 `JsonUtility.ToJson`으로 만든 JSON을 넣고, 본문 형식에는 Chapter 09의 `curl`에서 `-H`로 붙인 것과 같은 `"application/json"`을 적습니다.

`RankingClient`에 함수를 하나 더합니다.

```csharp
public async Awaitable<SubmitResult> SubmitAsync(string playerName, int score)
{
    ScoreEntry entry = new ScoreEntry { Name = playerName, Score = score };
    string json = JsonUtility.ToJson(entry);

    using (UnityWebRequest request = UnityWebRequest.Post($"{serverAddress}/scores", json, "application/json"))
    {
        request.timeout = timeoutSeconds;
        await Awaitable.FromAsyncOperation(request.SendWebRequest(), destroyCancellationToken);

        if (request.result != UnityWebRequest.Result.Success)
        {
            LastError = $"서버에 연결하지 못했습니다: {request.error}";
            return null;
        }
        return Parse<SubmitResult>(request);
    }
}
```

10-4의 시험용 `Start`를 아래로 바꿔 실행해 봅니다.

```csharp
async Awaitable Start()
{
    SubmitResult result = await SubmitAsync("Yerin", 1300);
    if (result == null)
    {
        Debug.LogWarning(LastError);
        return;
    }
    Debug.Log($"{result.Rank}등으로 올라갔습니다");
}
```

**예상 출력** (Console 창, 09-7의 넷이 있는 서버에 처음 올린 경우)

```text
2등으로 올라갔습니다
```

#### 코드 해석

- `JsonUtility.ToJson(entry)`: `{"Name":"Yerin","Score":1300}`을 만듭니다. Chapter 09에서 `curl`의 `-d`에 손으로 적은 것과 같은 글입니다.
- `UnityWebRequest.Post(주소, json, "application/json")`: 메서드가 POST이고 본문이 `json`인 요청을 만듭니다. 세 번째 값이 `Content-Type` 헤더가 됩니다.
- 서버는 1500점 Seoa 다음이므로 2등이라고 대답합니다. 서버 창에는 `저장: Yerin 1300 → 2등`이 찍힙니다.
- 실행할 때마다 Yerin이 하나씩 더 올라가므로, 확인이 끝나면 시험용 `Start`를 지웁니다.

### 10-6 실패 처리

서버와 주고받는 일은 내 PC 안에서 끝나는 일보다 실패할 곳이 많습니다. 서버가 꺼져 있을 수도, 인터넷이 끊겼을 수도, 서버가 요청을 거절할 수도 있습니다. 플레이어에게 "실패"라고만 보여 주면 무엇을 해야 할지 모릅니다. `request.result`로 실패를 나눠 알맞은 안내를 띄웁니다.

| `request.result` | 뜻 | 예 | 플레이어에게 |
|---|---|---|---|
| `Success` | 2로 시작하는 응답을 받았다 | 200, 201 | 결과를 보여 준다 |
| `ConnectionError` | 서버에 닿지 못했다 | 서버가 꺼짐, 인터넷 끊김, `timeout` 초과 | "서버에 연결할 수 없습니다. 잠시 뒤 다시 시도하세요" |
| `ProtocolError` | 서버가 4나 5로 시작하는 코드로 대답했다 | 400, 404, 500 | 서버가 보낸 이유를 보여 준다 |
| `DataProcessingError` | 받은 데이터를 처리하다 실패했다 | 받은 데이터가 깨졌거나 형식이 맞지 않음 | "응답을 처리하지 못했습니다" |

`ProtocolError`일 때 Chapter 09의 서버는 본문에 `{"Error":"이름이나 점수가 올바르지 않습니다"}`처럼 이유를 적어 보냅니다. 상태 코드는 **`request.responseCode`**로 읽습니다. `RankingClient`에 실패 이유를 만드는 함수를 더하고, `GetTopAsync`와 `SubmitAsync`의 `LastError = …` 줄을 `LastError = ReadError(request);`로 바꿉니다.

```csharp
string ReadError(UnityWebRequest request)
{
    if (request.result == UnityWebRequest.Result.ProtocolError)
    {
        ErrorBody body = null;
        try
        {
            body = JsonUtility.FromJson<ErrorBody>(request.downloadHandler.text);
        }
        catch (Exception)
        {
        }

        if (body != null && body.Error != null && body.Error.Length > 0)
            return $"{body.Error} ({request.responseCode})";
        return $"서버가 요청을 거절했습니다 ({request.responseCode})";
    }

    if (request.result == UnityWebRequest.Result.ConnectionError)
        return "서버에 연결할 수 없습니다. 잠시 뒤 다시 시도하세요";

    return "서버의 응답을 처리하지 못했습니다";
}
```

시험용 `Start`에서 이름을 빈 글자 `""`로 바꿔 실행하고, 이어서 서버를 끄고 한 번 더 실행합니다.

**예상 출력** (Console 창, 두 번 실행한 결과)

```text
이름이나 점수가 올바르지 않습니다 (400)
서버에 연결할 수 없습니다. 잠시 뒤 다시 시도하세요
```

#### 코드 해석

- `request.responseCode`: 서버가 보낸 상태 코드입니다. `long` 타입이라 글자에 그대로 넣어 씁니다. 서버에 닿지 못했으면 0입니다.
- 빈 `catch`: 거절 응답의 본문이 JSON이 아닐 때도 있습니다. 이때는 이유를 읽지 못한 채로 아래의 일반 문장을 씁니다.
- `body.Error != null && body.Error.Length > 0`: 본문을 읽었더라도 `Error` 키가 없으면 `null`이므로 확인합니다.
- 화면에 보여 줄 문장을 한곳에서 만들기 때문에, 안내 문구를 바꿀 때 이 함수만 고치면 됩니다.

서버가 거절한 요청을 똑같이 다시 보내면 또 거절됩니다. 그래서 `ProtocolError`의 400은 다시 시도하라고 하지 않고, `ConnectionError`만 "잠시 뒤 다시 시도"하라고 안내합니다.

### 10-7 랭킹 UI

이제 화면을 만듭니다. 이름과 점수를 적는 칸, 올리기와 새로고침 버튼, 랭킹 목록, 지금 상태를 알리는 글이 필요합니다. 이름과 점수를 적는 칸은 **Input Field**입니다. 클릭하면 키보드로 글을 적을 수 있는 UI이고, 적은 글은 `text`로 읽습니다.

`Ranking` 씬에 아래처럼 만듭니다. 글자는 모두 TextMeshPro이고, 3D 과정 Chapter 22처럼 2D 과정 Chapter 29의 한글 폰트 에셋을 넣습니다.

| 오브젝트 | 만드는 메뉴 | 설정 |
|---|---|---|
| `Canvas` | **UI > Canvas** | Canvas Scaler를 Scale With Screen Size, 1920 × 1080 |
| └ `NameInput` | **UI > Input Field - TextMeshPro** | 가운데 위쪽, 400 × 60. 안의 `Placeholder` 글을 `이름` |
| └ `ScoreInput` | **UI > Input Field - TextMeshPro** | 그 아래, 400 × 60. **Content Type**을 `Integer Number`, `Placeholder` 글을 `점수` |
| └ `SubmitButton` | **UI > Button - TextMeshPro** | 글 `올리기` |
| └ `RefreshButton` | **UI > Button - TextMeshPro** | 글 `새로고침` |
| └ `ListText` | **UI > Text - TextMeshPro** | 오른쪽, 600 × 700, 위 왼쪽 정렬, 글자 크기 36 |
| └ `StatusText` | **UI > Text - TextMeshPro** | 아래 가운데, 1200 × 60, 노란색 |

**Content Type**을 `Integer Number`로 두면 그 칸에는 숫자만 적힙니다. 그래도 빈 칸일 수 있으므로 코드에서 다시 확인합니다.

`Scripts/Ranking`에 `RankingView`를 만들어 `Canvas`에 붙입니다.

```csharp
using System;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Lantern.Ranking
{
    /// <summary>점수 올리기와 랭킹 목록 화면.</summary>
    public sealed class RankingView : MonoBehaviour
    {
        [SerializeField] RankingClient client;
        [SerializeField] TMP_InputField nameInput;
        [SerializeField] TMP_InputField scoreInput;
        [SerializeField] Button submitButton;
        [SerializeField] Button refreshButton;
        [SerializeField] TMP_Text listText;
        [SerializeField] TMP_Text statusText;
        [SerializeField, Min(1)] int showCount = 10;

        void Awake()
        {
            submitButton.onClick.AddListener(OnSubmitClicked);
            refreshButton.onClick.AddListener(OnRefreshClicked);
        }

        void Start() => OnRefreshClicked();

        void OnRefreshClicked() => RefreshListAsync();

        void OnSubmitClicked() => SubmitAndRefreshAsync();

        async Awaitable RefreshListAsync()
        {
            SetBusy(true, "랭킹을 불러오는 중...");
            ScoreList list;
            try
            {
                list = await client.GetTopAsync(showCount);
            }
            catch (OperationCanceledException)
            {
                return;
            }

            if (list == null)
            {
                SetBusy(false, client.LastError);
                return;
            }

            string text = "";
            for (int i = 0; i < list.Entries.Count; i++)
            {
                text += $"{i + 1}. {list.Entries[i].Name}  {list.Entries[i].Score}\n";
            }
            listText.text = text.Length > 0 ? text : "아직 기록이 없습니다";
            SetBusy(false, "");
        }

        async Awaitable SubmitAndRefreshAsync()
        {
            string playerName = nameInput.text.Trim();
            if (!int.TryParse(scoreInput.text, out int score))
            {
                statusText.text = "점수는 숫자로 적으세요";
                return;
            }

            SetBusy(true, "점수를 올리는 중...");
            SubmitResult result;
            try
            {
                result = await client.SubmitAsync(playerName, score);
            }
            catch (OperationCanceledException)
            {
                return;
            }

            if (result == null)
            {
                SetBusy(false, client.LastError);
                return;
            }

            await RefreshListAsync();
            statusText.text = $"{result.Rank}등으로 올라갔습니다";
        }

        void SetBusy(bool busy, string message)
        {
            submitButton.interactable = !busy;
            refreshButton.interactable = !busy;
            statusText.text = message;
        }
    }
}
```

`RankingView`의 칸에 같은 이름의 오브젝트를 넣고, **Client**에는 `RankingClient` 오브젝트를 넣습니다. `RankingClient`에 시험용 `Start`가 남아 있으면 지웁니다.

#### 코드 해석

- `TMP_InputField`, `TMP_Text`: TextMeshPro의 입력 칸과 글입니다. `using TMPro;`가 필요합니다. `nameInput.text`로 적은 글을 읽습니다.
- `onClick.AddListener(OnSubmitClicked)`: 2D 과정 Chapter 31의 타이틀 버튼과 같습니다. 버튼에 거는 함수는 결과가 없는 `void`여야 합니다.
- `void OnRefreshClicked() => RefreshListAsync();`: `async Awaitable` 함수를 **부르기만 하고 기다리지 않습니다**. 버튼은 기다릴 수 없기 때문입니다. 대신 그 함수 안에서 생길 수 있는 예외를 모두 처리해 두었습니다. C# 과정 Chapter 33에서 피하라고 한 `async void`를 쓰지 않는 방법입니다.
- `catch (OperationCanceledException) { return; }`: 기다리는 도중 씬이 바뀌어 화면이 사라졌다면 아무것도 하지 않고 끝냅니다. 사라진 `statusText`를 건드리지 않습니다.
- `SetBusy(true, …)`: 기다리는 동안 버튼을 눌리지 않게 합니다. 응답을 기다리는 사이 올리기를 여러 번 눌러 같은 점수가 여러 번 올라가는 일을 막습니다.
- `text += …\n`: 순위마다 한 줄씩 이어 붙입니다. 목록이 길지 않으므로 Text 하나에 여러 줄로 보여 줍니다.
- `await RefreshListAsync();`: 점수를 올린 뒤 목록을 새로 받아 내 기록이 들어간 모습을 보여 줍니다. 목록을 받은 뒤 상태 글을 등수 안내로 바꿉니다.

![Ranking 씬을 실행한 화면: 1 이름 칸 Yerin과 점수 칸 1300, 2 올리기와 새로고침 버튼, 3 1. Seoa 1500으로 시작하는 랭킹 목록, 4 아래쪽 노란 글 2등으로 올라갔습니다](./img/10-ranking-ui.png)

### 10-8 점수 조작 문제

지금의 랭킹은 누구나 1등을 할 수 있습니다. 점수 칸에 `999999`를 적고 올리기를 누르면 됩니다. 이것은 화면을 이렇게 만들어서가 아닙니다. 점수를 정하는 것이 **클라이언트**이기 때문입니다. 점수 칸을 없애고 게임 안에서 계산한 점수만 보내게 바꿔도, Chapter 09의 `curl` 한 줄이면 서버에 아무 숫자나 보낼 수 있습니다. 게임 실행 파일이나 메모리를 고쳐 점수를 바꾸는 프로그램도 흔합니다. 플레이어의 PC에서 돌아가는 것은 무엇이든 플레이어가 바꿀 수 있다고 생각해야 합니다.

서버가 할 수 있는 일은 **받은 값을 믿지 않고 검사하는 것**입니다. 09-6에서 음수와 빈 이름을 막은 것처럼, 보스를 3초 만에 잡는 것처럼 나올 수 없는 점수는 거절합니다. 한 사람이 1초에 수십 번 올리는 것도 막습니다. 더 확실한 방법은 점수를 클라이언트가 아니라 **서버가 직접 계산**하는 것입니다. 플레이어의 행동을 서버가 받아 판정하고, 서버가 정한 결과만 기록합니다. 온라인 게임이 전투 판정을 서버에서 하는 이유가 이것이고, 유니티 멀티플레이 과정에서 이 구조를 자세히 다룹니다.

### 10-9 따라하기 — 랭킹 화면

1. Chapter 09의 `RankingServer`를 실행해 둔다.
2. 10-1대로 **Allow downloads over HTTP\***를 `Always allowed`로 바꾼다.
3. `Scripts/Ranking`에 `RankingData`를 만들고, 새 씬 `Ranking`에 `RankingClient`를 10-3의 코루틴판으로 만들어 Console에 랭킹이 찍히는지 확인한다.
4. `RankingClient`를 10-4의 `Awaitable`판으로 바꾸고, 시험용 `Start`로 받은 줄 수를 확인한다.
5. 10-5의 `SubmitAsync`를 더해 점수 하나를 올리고, 서버 창에 `저장:` 줄이 찍히는지 확인한다.
6. 10-6의 `ReadError`를 더하고, 빈 이름과 서버 꺼짐 두 경우의 안내 문구를 확인한다. 시험용 `Start`는 지운다.
7. 10-7의 화면을 만들고 `RankingView`를 연결한다. 실행해 점수를 올리면 등수가 나오고 목록이 새로 그려지는지, 서버를 끄고 새로고침하면 안내 문구가 나오는지 확인한다.

## 연습문제

### 1. 요청 결과와 응답 코드

아래 세 경우에 `request.result`와 `request.responseCode`가 각각 무엇인지 쓰세요. (가) 서버가 랭킹을 잘 돌려줌, (나) 주소를 `/scorez`로 잘못 적음, (다) 서버 창을 닫아 둠
- 입력: 10-6의 표와 Chapter 09의 서버
- 출력: 세 줄. 예 `(가) Success, 200`
- 조건: 서버에 닿지 못하면 `responseCode`가 0이라는 점을 쓸 것

<details><summary>정답</summary>

(가) `Success`, 200. (나) 서버가 404로 대답하므로 `ProtocolError`, 404. (다) 서버에 닿지 못해 `ConnectionError`, 0입니다.

</details>

### 2. 1등 줄에 별 붙이기

랭킹 목록에서 1등 줄만 앞에 `★ `를 붙여 보여 주세요.
- 입력: 10-7의 화면, 랭킹이 셋 이상인 서버
- 출력: 목록 첫 줄이 `★ 1. Seoa  1500`
- 조건: `RefreshListAsync`의 `for` 안에서 `i == 0`으로 나눌 것

<details><summary>정답</summary>

```csharp
string mark = i == 0 ? "★ " : "";
text += $"{mark}{i + 1}. {list.Entries[i].Name}  {list.Entries[i].Score}\n";
```

</details>

### 3. 보스 클리어 기록 올리기

Lantern의 `Stage01`에서 보스 골렘을 쓰러뜨리면 걸린 시간으로 점수를 계산해 서버에 올리는 `BossClearReporter`를 만드세요. 점수는 `10000 - 걸린 초 × 10`이고, 0보다 작으면 0입니다. 이름은 Inspector 칸으로 받습니다.
- 입력: 3D 과정 Chapter 21의 `GolemController`, 이 장의 `RankingClient`
- 출력: 보스를 쓰러뜨리면 Console에 `보스 기록 N등`
- 조건: 3D 과정 Chapter 21의 `BossArena`처럼 `golem.Health.Died`를 `Start`에서 구독, `OnDestroy`에서 해지. 걸린 시간은 씬이 시작된 뒤 흐른 초인 `Time.timeSinceLevelLoad`를 쓸 것. `Stage01`에도 `RankingClient` 오브젝트를 하나 둘 것

<details><summary>정답</summary>

```csharp
[SerializeField] GolemController golem;
[SerializeField] RankingClient client;
[SerializeField] string playerName = "Arin";

void Start() => golem.Health.Died += OnBossDied;
void OnDestroy() => golem.Health.Died -= OnBossDied;
void OnBossDied() => ReportAsync();

async Awaitable ReportAsync()
{
    int score = Mathf.Max(0, 10000 - (int)Time.timeSinceLevelLoad * 10);
    try
    {
        SubmitResult result = await client.SubmitAsync(playerName, score);
        Debug.Log(result != null ? $"보스 기록 {result.Rank}등" : client.LastError);
    }
    catch (OperationCanceledException) { }
}
```

`OnEnable`에서 구독하면 골렘의 `Awake`보다 먼저 불려 `golem.Health`가 아직 비어 있을 수 있으므로 `Start`에서 구독합니다. `OperationCanceledException`을 쓰려면 맨 위에 `using System;`이 필요합니다. 이 점수도 클라이언트가 계산했으므로 10-8의 조작 문제는 그대로 남습니다.

공통으로, 요청은 `using`으로 닫고, `Awaitable`로 기다린 뒤 `result`를 먼저 확인합니다. 서버와 클라이언트의 JSON 키 이름은 대소문자까지 같게 맞춥니다.

</details>

---

[<< 이전 문서](./09-web-api-server.md) / [다음 문서 >>](./11-lantern-save-load.md)

[상위 문서로 돌아가기](./README.md)
