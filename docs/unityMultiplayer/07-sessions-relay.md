# Chapter 07 Relay와 세션으로 원격 접속

## 학습 목표

- 집 공유기 너머의 친구가 내 사설 IP로 접속할 수 없는 이유와, 중계 서버 Relay가 이 문제를 푸는 방법을 설명할 수 있다.
- Unity Gaming Services에 프로젝트를 연결하고, 서비스 초기화와 익명 로그인을 할 수 있다.
- Multiplayer Services로 Relay를 쓰는 세션을 만들고, 참가 코드로 들어갈 수 있다.
- 세션 목록으로 방을 고르는 로비의 생각을 설명할 수 있다.

## 본문

### 07-1 공유기 너머의 친구

지금까지는 같은 PC나 같은 공유기 안에서만 접속했습니다. C# 소켓 과정 Chapter 01에서 본 것처럼, 공유기 안쪽 컴퓨터는 사설 IP를 받고 바깥 인터넷에는 공유기의 공인 IP 하나만 보입니다. 친구 집에서 내 사설 IP `192.168.0.12`로 찾아오면, 그 주소는 친구네 공유기 안에서 찾는 주소라서 내 컴퓨터에 닿지 않습니다.

그럼 공인 IP로 찾아오면 될까요? 이것도 막힙니다. 공유기는 안쪽 컴퓨터가 **먼저 바깥에 말을 건** 경우에만 그 대답을 안쪽으로 들여보냅니다. 바깥에서 먼저 찾아온 접속은 안쪽의 어느 컴퓨터에 줄지 몰라 버립니다. 공유기가 사설 IP와 공인 IP를 바꿔 주는 이 동작을 **NAT**라고 합니다. 공유기 설정에서 "7777번으로 오는 것은 이 컴퓨터로 보내라"는 규칙을 직접 만들 수도 있지만, 함께 할 친구에게 매번 공유기 설정을 시킬 수는 없습니다.

해결 아이디어는 **둘 다 먼저 말을 거는** 것입니다. 인터넷 어디서나 닿는 공인 IP를 가진 중계 서버를 하나 두고, 호스트와 클라이언트가 모두 그 서버에 먼저 접속합니다. 둘 다 먼저 말을 건 쪽이므로 공유기가 막지 않고, 중계 서버가 둘 사이의 데이터를 넘겨 줍니다.

```text
   친구 집 공유기                     내 집 공유기
 [클라이언트] ──먼저 접속──▶ [Relay 서버] ◀──먼저 접속── [호스트]
                         ◀── 데이터를 넘겨 줌 ──▶
```

Unity가 운영하는 이런 중계 서버가 **Relay**입니다. 게임의 판정은 여전히 호스트가 합니다. Relay는 편지를 받아 그대로 다른 사람에게 전해 주는 우체국일 뿐입니다. Chapter 01의 호스트 구조는 그대로이고, 통로만 바뀝니다.

### 07-2 세션과 참가 코드

Relay를 쓰려면 "누가 같은 판에 있는가"를 정해야 합니다. 호스트가 Relay 서버에 자리를 잡으면, 클라이언트는 **어느 자리**로 가야 할지 알아야 합니다. 이 정보를 담아 두는 것이 **세션**입니다. 세션은 Unity 서버에 기록되는 "한 판의 방"으로, 방에 들어온 사람 목록, 최대 인원, 그리고 Relay 자리 정보를 가집니다.

세션을 만들면 짧은 **참가 코드**가 생깁니다. `K7QZ2M` 같은 글자입니다. 호스트가 이 코드를 친구에게 메신저로 알려 주고, 친구는 코드를 입력해 같은 세션에 들어갑니다. 들어가면 세션에 적힌 Relay 자리로 자동으로 접속됩니다. IP와 포트 대신 코드 하나만 주고받으면 됩니다.

| | 지금까지 | 이 장 |
|---|---|---|
| 친구에게 알려 주는 것 | 내 IP와 포트 | 참가 코드 |
| 데이터가 가는 길 | 내 컴퓨터로 바로 | Relay 서버를 거쳐서 |
| 공유기 설정 | 집 밖과는 불가능 | 필요 없음 |
| 시작하는 코드 | `StartHost()`, `StartClient()` | 세션 만들기, 코드로 참가하기 |

세션, Relay, 그리고 13-8의 방 목록 기능은 **Multiplayer Services**라는 패키지 하나에 들어 있습니다.

### 07-3 Unity Gaming Services 연결

Relay와 세션은 Unity의 인터넷 서비스 묶음인 **Unity Gaming Services**의 일부입니다. 내 게임이 이 서비스를 쓰려면, Unity 웹 사이트에 내 프로젝트 자리를 만들고 에디터 프로젝트와 연결해야 합니다. 이미 Unity Hub에 로그인한 계정을 그대로 씁니다.

1. 에디터에서 **Edit > Project Settings > Services**를 연다.
2. Organization을 고르고, 프로젝트 자리가 아직 없으면 새로 만드는 쪽을, 있으면 **Use an existing Unity project ID**를 골라 목록에서 고른다.
3. **Link project ID**를 누른다.

![Project Settings의 Services: 1 Organization 고르기, 2 Use an existing Unity project ID, 3 프로젝트 고르기, 4 Link project ID 버튼, 5 연결 후 보이는 Project ID](./img/07-link-project.png)

연결된 프로젝트는 Unity Cloud 대시보드 `https://cloud.unity.com`에서 볼 수 있습니다. 대시보드에서 NetArena 프로젝트를 열고 **Products** 목록에서 **Relay**와 **Lobby**가 사용 중인지 확인합니다. 시작하지 않은 상태라면 시작 버튼을 눌러 켭니다. Unity Gaming Services에는 정해진 무료 사용량이 있고, 이 과정의 실습은 그 안에서 충분합니다. 처음 들어갈 때 요금 안내를 한 번 읽어 둡니다.

다음으로 패키지를 설치합니다. **Window > Package Manager > Unity Registry**에서 `Multiplayer Services`를 찾아 **Install**을 누릅니다. 이 자료는 Multiplayer Services **2.5.0**을 기준으로 씁니다. 로그인 기능인 Authentication 패키지 같은 필요한 패키지가 함께 들어옵니다.

### 07-4 서비스 초기화와 익명 로그인

서비스를 쓰기 전에 두 가지를 먼저 합니다.

| 단계 | 하는 일 | 왜 |
|---|---|---|
| 초기화 | 설치된 서비스들을 준비시킨다 | 어느 프로젝트의 게임인지 서비스가 알아야 한다 |
| 로그인 | 이 플레이어에게 번호를 받는다 | 세션은 "누가 들어왔는가"를 플레이어 번호로 적는다 |

로그인이라고 해서 아이디와 비밀번호를 받을 필요는 없습니다. **익명 로그인**은 Unity가 이 컴퓨터에 임시 플레이어 번호를 하나 만들어 주고, 다음에 켤 때도 그 번호를 다시 씁니다. 실습과 시험에 알맞습니다.

UI부터 만듭니다. 08장의 `Canvas`는 Hierarchy에서 체크를 꺼 두고, 같은 방법으로 새 Canvas `SessionCanvas`를 만듭니다. 08장의 버튼은 같은 공유기 시험이 필요할 때 다시 켜서 쓰면 됩니다.

| 오브젝트 | 내용 |
|---|---|
| `SessionCanvas` | Screen Space - Overlay |
| └ `MenuPanel` | 화면 가운데 |
| &nbsp;&nbsp;└ `CreateButton` | 글자 Create |
| &nbsp;&nbsp;└ `CodeInput` | **UI > Input Field - TextMeshPro**. Placeholder 글자 Join code |
| &nbsp;&nbsp;└ `JoinButton` | 글자 Join |
| └ `LeaveButton` | 오른쪽 위. 글자 Leave |
| └ `StatusLabel` | 왼쪽 위. Text - TextMeshPro |

`_NetArena/Scripts`에 `Network` 폴더를 만들고 `SessionMenu`를 적습니다. 이 소절에서는 로그인까지만 넣고, 버튼 기능은 다음 소절부터 더합니다.

```csharp
using System;
using TMPro;
using Unity.Netcode;
using Unity.Services.Authentication;
using Unity.Services.Core;
using Unity.Services.Multiplayer;
using UnityEngine;
using UnityEngine.UI;

namespace NetArena.Network
{
    /// <summary>Unity 서비스에 로그인하고, 세션을 만들거나 참가 코드로 들어간다.</summary>
    public sealed class SessionMenu : MonoBehaviour
    {
        [SerializeField] GameObject menuPanel;
        [SerializeField] Button createButton;
        [SerializeField] TMP_InputField codeInput;
        [SerializeField] Button joinButton;
        [SerializeField] Button leaveButton;
        [SerializeField] TMP_Text statusLabel;
        [SerializeField, Range(2, 8)] int maxPlayers = 4;

        ISession session;

        async void Start()
        {
            ShowMenu(true, "Signing in...");
            SetMenuInteractable(false);

            try
            {
                await UnityServices.InitializeAsync();

                if (!AuthenticationService.Instance.IsSignedIn)
                    await AuthenticationService.Instance.SignInAnonymouslyAsync();

                Debug.Log($"로그인 성공: {AuthenticationService.Instance.PlayerId}");
                statusLabel.text = "Ready";
                SetMenuInteractable(true);
            }
            catch (Exception e)
            {
                statusLabel.text = "Sign-in failed";
                Debug.LogException(e);
            }
        }

        void ShowMenu(bool show, string status)
        {
            menuPanel.SetActive(show);
            leaveButton.gameObject.SetActive(!show);
            statusLabel.text = status;
        }

        void SetMenuInteractable(bool interactable)
        {
            createButton.interactable = interactable;
            joinButton.interactable = interactable;
        }
    }
}
```

`SessionCanvas`에 붙이고 칸을 채운 뒤 실행합니다. 잠시 `Signing in...`이 보이다가 `Ready`로 바뀌고 Console에 플레이어 번호가 찍힙니다.

**예상 출력**

```text
로그인 성공: 6mKq3TfP0aZ1bN8xYc2dEw4vRs7h
```

번호는 사람마다 다르고, 같은 컴퓨터에서 다시 실행하면 같은 번호가 나옵니다.

#### 코드 해석

- `async void Start()`: C# 과정 Chapter 19의 `async`입니다. 로그인은 인터넷 너머 서버의 대답을 기다려야 하므로 `await`로 기다립니다. 기다리는 동안 게임은 멈추지 않고 화면을 계속 그립니다. 유니티 이벤트 함수와 버튼 함수는 돌려줄 곳이 없어 `async void`로 씁니다.
- `await UnityServices.InitializeAsync()`: 설치된 Unity Gaming Services를 준비시킵니다. 13-3에서 연결한 프로젝트 정보를 여기서 씁니다. 다른 서비스 기능보다 먼저 불러야 합니다.
- `AuthenticationService.Instance.IsSignedIn`: 이미 로그인되어 있으면 다시 하지 않습니다.
- `SignInAnonymouslyAsync()`: 익명으로 로그인합니다. 이 컴퓨터에 저장된 번호가 있으면 그것으로, 없으면 새 번호를 만듭니다.
- `try`, `catch (Exception e)`: C# 과정 Chapter 14의 예외 처리입니다. 인터넷이 끊겼거나 13-3의 연결을 하지 않았으면 예외가 납니다. 잡아서 화면에 실패를 알리고, `Debug.LogException`으로 자세한 이유를 Console에 남깁니다.
- `SetMenuInteractable(false)`: 로그인이 끝나기 전에 Create를 누르면 실패하므로, 끝날 때까지 버튼을 눌리지 않게 둡니다.

### 07-5 세션 만들기

호스트가 될 사람은 Create를 눌러 세션을 만듭니다. `SessionMenu`에 아래 함수를 더하고, `Start`의 맨 위에 버튼 연결 한 줄을 넣습니다.

```csharp
            createButton.onClick.AddListener(CreateSession);
```

```csharp
        async void CreateSession()
        {
            SetMenuInteractable(false);
            statusLabel.text = "Creating...";

            try
            {
                SessionOptions options = new SessionOptions { MaxPlayers = maxPlayers }.WithRelayNetwork();
                session = await MultiplayerService.Instance.CreateSessionAsync(options);

                Debug.Log($"세션 만듦: {session.Id}, 참가 코드 {session.Code}");
                ShowMenu(false, $"Host  Code: {session.Code}");
            }
            catch (Exception e)
            {
                statusLabel.text = "Create failed";
                SetMenuInteractable(true);
                Debug.LogException(e);
            }
        }
```

실행해 Create를 누르면 몇 초 뒤 메뉴가 사라지고, 왼쪽 위에 참가 코드가 보이며, 바닥에 내 캡슐이 생깁니다.

**예상 출력**

```text
세션 만듦: 0b2c6e1a-7d4f-4c1e-9a55-3f0e8c1d2b7a, 참가 코드 K7QZ2M
```

세션 번호와 코드는 만들 때마다 다릅니다.

![세션을 만든 호스트 화면: 1 왼쪽 위 Host Code K7QZ2M, 2 오른쪽 위 Leave 버튼, 3 바닥의 내 캡슐](./img/07-session-created.png)

#### 코드 해석

- `new SessionOptions { MaxPlayers = maxPlayers }`: 만들 세션의 설정입니다. `MaxPlayers`는 호스트를 포함한 최대 인원입니다. `{ }` 안에서 속성을 바로 채우는 것은 C# 과정 Chapter 10의 객체 초기화입니다.
- `.WithRelayNetwork()`: 이 세션의 데이터 통로로 Relay를 쓰라고 정합니다. 이 한 줄 때문에 세션을 만들 때 Relay 자리도 함께 잡힙니다.
- `MultiplayerService.Instance.CreateSessionAsync(options)`: 세션을 만들고, 만든 사람을 그 세션의 호스트로 정합니다. 그리고 씬의 NetworkManager를 Relay 통로로 **호스트 시작**까지 해 줍니다. 08장의 `StartHost()`를 직접 부르지 않는 이유입니다. 그래서 씬에는 08장의 NetworkManager와 Unity Transport가 그대로 있어야 합니다.
- `ISession session`: 만든 세션입니다. `session.Code`가 친구에게 알려 줄 참가 코드, `session.Id`는 서비스가 쓰는 긴 번호입니다. 둘은 다른 값입니다.
- 실패하면 버튼을 다시 눌리게 되돌립니다. 13-3의 Relay나 Lobby가 켜져 있지 않으면 여기서 실패합니다.

### 07-6 참가 코드로 들어가기

친구는 코드를 입력하고 Join을 누릅니다. 함수 두 개와 끊김 처리를 더하고, `Start` 맨 위에 연결을 넣습니다.

```csharp
            createButton.onClick.AddListener(CreateSession);
            joinButton.onClick.AddListener(JoinSession);
            leaveButton.onClick.AddListener(LeaveSession);
            NetworkManager.Singleton.OnConnectionEvent += OnConnectionEvent;
```

```csharp
        void OnDestroy()
        {
            if (NetworkManager.Singleton != null)
                NetworkManager.Singleton.OnConnectionEvent -= OnConnectionEvent;
        }

        async void JoinSession()
        {
            string code = codeInput.text.Trim();
            if (code == "") return;

            SetMenuInteractable(false);
            statusLabel.text = "Joining...";

            try
            {
                session = await MultiplayerService.Instance.JoinSessionByCodeAsync(code);
                ShowMenu(false, $"Client  Code: {session.Code}");
            }
            catch (Exception e)
            {
                statusLabel.text = "Join failed";
                SetMenuInteractable(true);
                Debug.LogException(e);
            }
        }

        async void LeaveSession()
        {
            ISession leaving = session;
            session = null;
            ShowMenu(true, "Ready");
            SetMenuInteractable(true);

            if (leaving != null)
            {
                try
                {
                    await leaving.LeaveAsync();
                }
                catch (Exception e)
                {
                    Debug.LogException(e);
                }
            }

            NetworkManager.Singleton.Shutdown();
        }

        void OnConnectionEvent(NetworkManager manager, ConnectionEventData data)
        {
            if (data.EventType == ConnectionEvent.ClientDisconnected && !manager.IsServer && session != null)
                LeaveSession();
        }
```

#### 코드 해석

- `codeInput.text.Trim()`: 입력창의 글자에서 앞뒤 빈칸을 지웁니다. 메신저에서 코드를 복사해 붙이면 빈칸이 딸려 오는 일이 많습니다.
- `JoinSessionByCodeAsync(code)`: 코드에 맞는 세션을 찾아 들어가고, 세션에 적힌 Relay 자리로 NetworkManager를 **클라이언트 시작**까지 해 줍니다. 08장의 `StartClient()`와 Address 칸을 대신합니다. 코드가 틀렸거나 세션이 가득 찼으면 예외가 납니다.
- `session.LeaveAsync()`: 세션에서 나갑니다. 호스트가 나가면 그 세션은 끝나고 다른 사람들의 연결도 끊깁니다.
- `NetworkManager.Singleton.Shutdown()`: 세션을 나가면서 네트워크도 끝낸 것을 한 번 더 확인합니다. 08장 코드를 보면 이미 꺼져 있을 때 부르면 아무 일도 하지 않습니다.
- `LeaveSession` 앞부분에서 `session`을 먼저 `null`로 바꿉니다. 나가는 도중에 끊김 알림이 와서 `LeaveSession`이 또 불리는 일을 막습니다.
- `OnConnectionEvent`: 호스트가 나가 클라이언트의 연결이 끊기면, 클라이언트도 세션을 정리하고 메뉴로 돌아갑니다. 08-5의 `NetworkStartUI`와 같은 검사입니다.

### 07-7 같은 PC에서 먼저 시험하기

친구에게 보내기 전에 같은 PC에서 시험합니다. Relay를 거치므로 같은 PC라도 데이터는 인터넷을 한 바퀴 돌아옵니다.

1. 08-7의 `TwoPlayers` 시나리오로 Play를 누른다.
2. 본래 에디터가 `Ready`가 되면 Create를 누르고 참가 코드를 읽는다.
3. `Player 2` 창의 입력창에 코드를 적고 Join을 누른다.
4. 두 창에 캡슐이 둘 생기고, 걷기, 인사, 공격, 부활이 지금까지처럼 되는지 본다.
5. 호스트에서 Leave를 누르면 `Player 2`가 메뉴로 돌아오는지 본다.

Multiplayer Play Mode의 추가 에디터는 각자 다른 익명 플레이어로 로그인하므로 그대로 시험할 수 있습니다. 빌드와 에디터로 시험해도 됩니다. 빌드한 게임과 에디터는 로그인 정보를 저장하는 곳이 달라 서로 다른 플레이어가 됩니다.

| 증상 | 확인할 것 |
|---|---|
| `Sign-in failed` | 13-3의 Link project ID를 했는지, 인터넷이 되는지 |
| `Create failed` | 대시보드에서 Relay와 Lobby가 켜져 있는지. Console의 예외 글 |
| `Join failed` | 코드를 정확히 적었는지, 세션이 가득 차지 않았는지, 호스트가 아직 세션에 있는지 |
| 같은 PC에서 빌드 두 개로 시험하면 Join이 실패 | 두 빌드가 같은 로그인 정보를 써서 같은 플레이어가 된다. 빌드 + 에디터나 Multiplayer Play Mode로 시험한다 |
| 접속은 되는데 캐릭터가 안 생김 | 08장처럼 NetworkManager의 Default Player Prefab과 Scene List |

### 07-8 방 목록: 로비

참가 코드는 친구끼리 놀 때 편합니다. 모르는 사람과 놀 때는 "지금 열린 방 목록"을 보고 골라 들어가는 화면이 필요합니다. 이것을 보통 **로비**라고 부릅니다. Multiplayer Services는 열려 있는 세션을 찾아 주는 기능을 이미 가지고 있습니다. 아래는 그 흐름을 보여 주는 읽기용 코드입니다.

```csharp
// 세션을 만들 때 목록에 보일 이름을 붙인다.
SessionOptions options = new SessionOptions { Name = "Jiwoo's Arena", MaxPlayers = 4 }.WithRelayNetwork();

// 목록을 받아 온다.
QuerySessionsResults results = await MultiplayerService.Instance.QuerySessionsAsync(new QuerySessionsOptions());
foreach (ISessionInfo info in results.Sessions)
    Debug.Log($"{info.Name}  {info.MaxPlayers - info.AvailableSlots}/{info.MaxPlayers}");

// 고른 세션에 번호로 들어간다.
ISession joined = await MultiplayerService.Instance.JoinSessionByIdAsync(results.Sessions[0].Id);
```

#### 코드 해석

- `Name`: 목록에 보일 방 이름입니다. 13-5에서는 이름을 붙이지 않았습니다.
- `QuerySessionsAsync`: 지금 들어갈 수 있는 공개 세션들을 받아 옵니다. 가득 찬 세션은 나오지 않습니다.
- `ISessionInfo`: 목록의 한 줄입니다. 이름, 빈자리 수 `AvailableSlots`, 최대 인원, 세션 번호 `Id`를 가집니다.
- `JoinSessionByIdAsync(Id)`: 코드 대신 세션 번호로 들어갑니다. 목록에서 고른 줄의 `Id`를 넘깁니다.
- 친구끼리만 놀고 싶은 방은 `SessionOptions`의 `IsPrivate`를 `true`로 둡니다. 목록에는 나오지 않고 참가 코드로만 들어갈 수 있습니다.

이 과정의 NetArena는 참가 코드 방식만 씁니다. 목록 화면은 버튼을 세션 수만큼 만드는 UI 작업이 대부분이라, 연습문제로 남깁니다.

### 07-9 따라하기 — 다른 집 친구와 접속

1. Project Settings > Services에서 프로젝트를 연결하고, 대시보드에서 Relay와 Lobby를 확인한다.
2. Multiplayer Services 2.5.0을 설치한다.
3. 08장 `Canvas`를 끄고 `SessionCanvas`와 `SessionMenu`를 만들어 `Ready`가 뜨는지 본다.
4. Create로 세션을 만들고 참가 코드가 보이는지 본다.
5. Multiplayer Play Mode의 `Player 2`에서 코드로 들어가 지금까지의 기능이 모두 되는지 본다.
6. 빌드해 친구에게 폴더째 압축해 보내고, 내가 Create한 코드를 알려 줘 접속해 본다.

이 장에서는 공유기 너머의 친구와 Relay로 접속하는 데까지 했습니다. 다음 장에서는 서버가 시작과 끝을 정하는 제한 시간 라운드를 만들어 NetArena를 완성합니다.

### 연습문제

1. 문제: 친구 집에서 내 공인 IP와 포트 7777로 바로 접속하면 왜 안 되는지, Relay를 쓰면 왜 되는지 쓰세요.
   - 입력: 나와 친구 모두 집 공유기 안쪽에 있음
   - 출력: 안 되는 이유 한 문장, 되는 이유 한 문장
   - 조건: "먼저 말을 건다"는 표현을 쓸 것
2. 문제: 로그인이 끝나기 전에 Create를 누를 수 있게 두면 어떤 일이 생길지, `SessionMenu`의 어느 줄이 이것을 막는지 쓰세요.
   - 입력: 인터넷이 느려 로그인에 3초가 걸리는 상황
   - 출력: 생기는 일과 막는 줄
   - 조건: 없음
3. 문제: 13-8을 참고해, 방 목록을 버튼으로 보여 주는 화면을 만들려면 무엇이 필요한지 순서대로 쓰세요.
   - 입력: 세션은 `Name`을 붙여 만든다
   - 출력: 목록 받아 오기, 버튼 만들기, 눌렀을 때 할 일 세 단계
   - 조건: 버튼은 프리팹 하나를 세션 수만큼 `Instantiate`한다

### 정답 포인트

1. 공유기는 안쪽 컴퓨터가 먼저 말을 건 대답만 들여보내므로, 바깥에서 먼저 찾아온 친구의 접속을 버린다. Relay를 쓰면 호스트와 친구가 둘 다 Relay 서버에 먼저 말을 걸었으므로 두 공유기 모두 막지 않는다.
2. 서비스가 준비되지 않아 `CreateSessionAsync`가 예외를 내고 `Create failed`가 뜬다. `Start`의 `SetMenuInteractable(false)`가 버튼을 막고, 로그인이 끝난 뒤의 `SetMenuInteractable(true)`가 다시 연다.
3. `QuerySessionsAsync`로 목록을 받는다. `results.Sessions`를 돌며 버튼 프리팹을 `Instantiate`하고 글자에 `info.Name`과 인원을 적는다. 버튼의 `onClick.AddListener`에서 그 줄의 `Id`로 `JoinSessionByIdAsync`를 부른다.

---

[다음 문서: Chapter 08 멀티플레이 미니게임 완성](./08-multiplayer-minigame.md)

[상위 문서로 돌아가기](./README.md)
