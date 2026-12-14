# Chapter 08 Relay와 Lobby로 원격 접속

## 학습 목표

- 집 밖의 친구가 사설 IP로 접속할 수 없는 이유와, 중계 서버 Relay와 방 목록 Lobby가 하는 일을 설명할 수 있다.
- 유니티 프로젝트를 Unity Cloud 프로젝트에 연결하고 Multiplayer Services 패키지를 설치할 수 있다.
- 익명 로그인 후 Relay를 쓰는 세션을 만들고, 참가 코드로 다른 사람을 들어오게 할 수 있다.
- 같은 PC의 두 창과 빌드한 게임으로 원격 접속을 시험할 수 있다.

## 본문

### 08-1 공유기 너머의 친구

Chapter 07의 NetArena는 같은 공유기에 연결된 PC끼리만 함께 할 수 있습니다. 클라이언트가 Address에 적는 `192.168.0.12` 같은 주소가 **사설 IP**이기 때문입니다. 사설 IP는 C# 소켓 과정 Chapter 01에서 본 것처럼 공유기 안에서만 쓰는 번호입니다. 다른 집의 공유기 안에도 똑같은 `192.168.0.12`가 있을 수 있으므로, 인터넷 너머에서 이 번호로 내 PC를 찾을 수 없습니다.

인터넷에서 내 집을 가리키는 번호는 공유기가 가진 **공인 IP** 하나뿐입니다. 친구가 공인 IP로 접속해도, 공유기는 그 접속을 집 안의 어느 PC로 넘겨야 할지 모릅니다. 공유기 설정에서 특정 포트를 특정 PC로 넘기게 만들 수는 있지만, 친구와 한 판 할 때마다 공유기 설정을 고치게 할 수는 없습니다.

그래서 온라인 게임은 양쪽이 모두 접속할 수 있는 인터넷 위의 서버를 가운데에 둡니다. 호스트와 클라이언트가 둘 다 그 서버로 **나가는** 연결을 만들면, 서버가 두 연결 사이에서 데이터를 옮겨 줍니다. 공유기는 안에서 밖으로 나가는 연결은 막지 않으므로 설정을 고칠 필요가 없습니다.

```text
같은 공유기 (Chapter 07)              인터넷 너머 (Chapter 08)

 호스트 PC ◀──── 클라이언트 PC         호스트 PC ───▶ Relay 서버 ◀─── 클라이언트 PC
 192.168.0.12                          (내 집)        (인터넷 위)      (친구 집)
```

Unity는 이 일을 하는 서비스를 두 가지로 나누어 제공합니다.

| 서비스 | 하는 일 | 식당으로 치면 |
|---|---|---|
| **Relay** | 호스트와 클라이언트 사이에서 게임 데이터를 옮겨 주는 중계 서버 | 손님과 주방 사이를 오가는 종업원 |
| **Lobby** | 방을 만들고, 방에 누가 있는지 기록하고, 참가 코드로 방을 찾아 주는 서비스 | 예약 장부 |

호스트가 방을 만들면 Lobby가 짧은 **참가 코드**를 하나 정해 줍니다. 호스트가 이 코드를 메신저로 친구에게 알려 주고, 친구가 코드를 넣으면 Lobby가 방을 찾아 Relay로 연결해 줍니다. IP 주소는 누구도 알 필요가 없습니다.

Unity는 Relay와 Lobby를 따로 쓰지 않고 한 번에 다루는 **세션**(Session)이라는 묶음을 제공합니다. 세션을 만들면 방 만들기, Relay 자리 잡기, NGO 호스트 시작이 한 번에 일어나고, 세션에 참가하면 방 들어가기, Relay 연결, NGO 클라이언트 시작이 한 번에 일어납니다. 이 장의 코드는 세션만 씁니다.

Relay를 거치면 데이터가 한 번 더 돌아가므로, 같은 공유기에서 직접 연결할 때보다 06-7의 지연이 조금 늘어납니다. 서버 판정 구조는 그대로라서 게임 코드는 바꿀 필요가 없습니다.

### 08-2 Unity Cloud 프로젝트 연결

Relay와 Lobby는 Unity가 인터넷에서 운영하는 서비스이므로, 누가 쓰는지 알 수 있게 유니티 프로젝트를 **Unity Cloud 프로젝트**에 연결해야 합니다. Unity Cloud 프로젝트는 Unity 계정에 만들어 두는 프로젝트 기록이고, 서비스 사용량이 여기에 쌓입니다. 유니티 에디터에 Unity 계정으로 로그인한 상태에서 진행합니다.

1. **Edit > Project Settings**를 열고 왼쪽 목록에서 **Services**를 고른다.
2. 아직 연결된 프로젝트가 없으면 연결 방법을 고르는 화면이 나온다. 처음이면 새 Unity Cloud 프로젝트를 만드는 쪽을 고른다. 이미 만들어 둔 프로젝트가 있으면 **Use an existing Unity project ID**를 고른다.
3. Organization 칸에서 내 조직을 고르고, 기존 프로젝트를 쓸 때는 프로젝트 칸에서 프로젝트를 고른다.
4. **Link project ID**를 누른다. Services 화면에 연결된 프로젝트 이름과 Project ID가 보이면 끝이다.

Unity Hub에서 새 프로젝트를 만들 때 **Connect to Unity Cloud**를 켜 두었다면 처음부터 연결되어 있으므로 Services 화면에서 확인만 합니다.

### 08-3 Multiplayer Services 패키지 설치

세션, Relay, Lobby, 로그인 기능은 **Multiplayer Services** 패키지 하나에 들어 있습니다. 예전에는 Relay와 Lobby 패키지를 따로 설치했지만 지금은 이 패키지로 합쳐졌습니다. 따로 된 Relay, Lobby 패키지가 이미 들어 있는 프로젝트라면 먼저 지웁니다.

1. **Window > Package Manager**를 연다.
2. 왼쪽에서 **Unity Registry**를 고르고 검색창에 `Multiplayer Services`를 적는다.
3. 패키지를 고르고 **Install**을 누른다.

이 자료는 Multiplayer Services **2.5.1**을 기준으로 씁니다. 패키지 이름은 `com.unity.services.multiplayer`이고, 설치하면 로그인을 맡는 Authentication 패키지와 서비스 공통 기능을 맡는 Core 패키지도 함께 들어옵니다.

### 08-4 로그인

Relay와 Lobby는 요청을 보낸 사람이 누구인지 알아야 방의 주인과 참가자를 구분할 수 있습니다. 그래서 세션을 쓰기 전에 두 가지를 먼저 합니다.

| 순서 | 함수 | 하는 일 |
|---|---|---|
| 1 | `UnityServices.InitializeAsync()` | Unity 서비스 기능을 켠다. 연결된 Unity Cloud 프로젝트 정보를 읽는다 |
| 2 | `AuthenticationService.Instance.SignInAnonymouslyAsync()` | 계정 없이 **익명 로그인**을 한다. 서비스가 이 플레이어에게 고유 번호 `PlayerId`를 붙여 준다 |

익명 로그인은 아이디와 비밀번호를 받지 않고, 게임을 실행한 기기에 로그인 기록을 저장해 두는 방식입니다. 따로 설정할 것이 없어 시험하기에 알맞습니다.

두 함수 이름 끝의 `Async`는 인터넷 너머의 서버에 묻고 답을 기다리는 함수라는 뜻입니다. C# 소켓 과정 Chapter 03의 `async`, `await`와 같아서, `await`를 붙이면 답이 올 때까지 기다리는 동안 게임 화면이 멈추지 않습니다.

같은 PC에서 게임을 두 개 띄우면 문제가 하나 생깁니다. 로그인 기록이 PC에 저장되므로 두 창이 같은 기록을 읽어 **같은 플레이어**로 로그인합니다. 서비스가 두 창을 한 사람으로 보아 구분하지 못하므로 참가가 제대로 되지 않습니다. 그래서 로그인 기록을 나누어 담는 **프로필**을 실행할 때마다 다른 이름으로 정합니다.

```csharp
var options = new InitializationOptions();
options.SetProfile("Player" + UnityEngine.Random.Range(0, 100000));
await UnityServices.InitializeAsync(options);
await AuthenticationService.Instance.SignInAnonymouslyAsync();
```

`SetProfile`에 준 이름마다 로그인 기록이 따로 저장되므로, 이름이 다르면 다른 플레이어가 됩니다. 프로필 이름에는 영어 글자, 숫자, `-`, `_`만 쓸 수 있고 30자를 넘을 수 없습니다. 실행할 때마다 새 이름을 쓰므로 매번 새 익명 플레이어로 로그인하게 되는데, 기록을 저장하지 않는 NetArena에서는 문제가 없습니다.

### 08-5 세션 만들기와 참가 코드

02-5의 `StartPanel`에 세션용 칸을 더합니다. 기존 Host, Client, Server 버튼은 같은 공유기에서 시험할 때 쓰도록 그대로 둡니다.

| 오브젝트 | 내용 |
|---|---|
| `Canvas` | |
| └ `StartPanel` | 기존 버튼 셋 아래에 세 칸을 더한다 |
| &nbsp;&nbsp;└ `CreateButton` | 글자 Create |
| &nbsp;&nbsp;└ `CodeInput` | **+ > UI > Input Field - TextMeshPro**. 빈 칸에 흐리게 보이는 글자(Placeholder)는 Code |
| &nbsp;&nbsp;└ `JoinButton` | 글자 Join |

`NetworkStartUI` 스크립트를 아래처럼 고칩니다. 바뀐 곳은 `using` 세 줄, 칸 세 개, `session` 변수, `Start`, 새 함수 `SignIn`, `CreateSession`, `JoinSession`, 그리고 `Leave`와 `OnConnectionEvent`입니다.

```csharp
using System;
using System.Threading.Tasks;
using TMPro;
using Unity.Netcode;
using Unity.Services.Authentication;
using Unity.Services.Core;
using Unity.Services.Multiplayer;
using UnityEngine;
using UnityEngine.UI;

namespace NetArena.UI
{
    /// <summary>시작 버튼, 세션 만들기와 참가, 나가기 버튼.</summary>
    public sealed class NetworkStartUI : MonoBehaviour
    {
        [SerializeField] GameObject startPanel;
        [SerializeField] Button hostButton;
        [SerializeField] Button clientButton;
        [SerializeField] Button serverButton;
        [SerializeField] Button leaveButton;
        [SerializeField] TMP_Text statusLabel;
        [SerializeField] Button createButton;
        [SerializeField] Button joinButton;
        [SerializeField] TMP_InputField codeInput;

        ISession session;

        async void Start()
        {
            hostButton.onClick.AddListener(StartHost);
            clientButton.onClick.AddListener(StartClient);
            serverButton.onClick.AddListener(StartServer);
            leaveButton.onClick.AddListener(Leave);
            createButton.onClick.AddListener(CreateSession);
            joinButton.onClick.AddListener(JoinSession);
            NetworkManager.Singleton.OnConnectionEvent += OnConnectionEvent;
            ShowStartPanel(true, "Signing in...");
            await SignIn();
        }

        async Task SignIn()
        {
            createButton.interactable = false;
            joinButton.interactable = false;
            try
            {
                var options = new InitializationOptions();
                options.SetProfile("Player" + UnityEngine.Random.Range(0, 100000));
                await UnityServices.InitializeAsync(options);
                await AuthenticationService.Instance.SignInAnonymouslyAsync();
                createButton.interactable = true;
                joinButton.interactable = true;
                statusLabel.text = "Offline";
            }
            catch (Exception e)
            {
                Debug.LogException(e);
                statusLabel.text = "Sign in failed";
            }
        }
```

`OnDestroy`, `StartHost`, `StartClient`, `StartServer`는 02-5와 같습니다. 그 아래에 세션 함수 두 개를 더합니다.

```csharp
        async void CreateSession()
        {
            startPanel.SetActive(false);
            statusLabel.text = "Creating...";
            try
            {
                var options = new SessionOptions { MaxPlayers = 4 }.WithRelayNetwork();
                session = await MultiplayerService.Instance.CreateSessionAsync(options);
                ShowStartPanel(false, $"Host  Code: {session.Code}");
            }
            catch (Exception e)
            {
                Debug.LogException(e);
                ShowStartPanel(true, "Create failed");
            }
        }

        async void JoinSession()
        {
            string code = codeInput.text.Trim().ToUpper();
            if (code.Length == 0)
                return;

            ShowStartPanel(false, "Joining...");
            try
            {
                session = await MultiplayerService.Instance.JoinSessionByCodeAsync(code);
            }
            catch (Exception e)
            {
                Debug.LogException(e);
                ShowStartPanel(true, "Join failed");
            }
        }
```

`Leave`와 `OnConnectionEvent`는 아래처럼 바꿉니다. `ShowStartPanel`은 02-5와 같습니다.

```csharp
        async void Leave()
        {
            if (session != null)
            {
                await session.LeaveAsync();
                session = null;
            }
            if (NetworkManager.Singleton.IsListening)
                NetworkManager.Singleton.Shutdown();
            ShowStartPanel(true, "Offline");
        }

        void OnConnectionEvent(NetworkManager manager, ConnectionEventData data)
        {
            Debug.Log($"{data.EventType}: Client {data.ClientId}");

            if (data.EventType == ConnectionEvent.ClientConnected && !manager.IsServer)
                statusLabel.text = $"Client {manager.LocalClientId}";

            if (data.EventType == ConnectionEvent.ClientDisconnected && !manager.IsServer)
            {
                session = null;
                ShowStartPanel(true, "Disconnected");
            }
        }
```

#### 코드 해석

- `using Unity.Services.Core;`, `using Unity.Services.Authentication;`, `using Unity.Services.Multiplayer;`: 서비스 켜기, 로그인, 세션 기능을 씁니다. `using System.Threading.Tasks;`는 `Task`를 쓰기 위해, `using System;`은 `Exception`을 쓰기 위해 적습니다.
- `ISession session`: 지금 들어가 있는 세션입니다. 만들거나 참가하면 채워지고, 나가면 `null`로 비웁니다.
- `async void Start()`: `Start` 안에서 `await`를 쓰려고 `async`를 붙였습니다. 유니티는 `Start`를 부른 뒤 기다리지 않으므로, 로그인을 기다리는 동안에도 게임은 계속 돕니다.
- `async Task SignIn()`: 로그인이 끝날 때까지 Create와 Join 버튼을 누를 수 없게 `interactable`을 `false`로 둡니다. 로그인되기 전에 세션을 만들면 실패하기 때문입니다.
- `try`, `catch`: C# 과정 Chapter 16의 예외 처리입니다. 인터넷이 끊겼거나 프로젝트가 연결되지 않았으면 예외가 나므로, Console에 이유를 찍고 상태 글자로 알려 줍니다.
- `new SessionOptions { MaxPlayers = 4 }`: 세션에 들어올 수 있는 최대 인원입니다. 호스트도 한 명으로 칩니다.
- `.WithRelayNetwork()`: 이 세션의 연결을 Relay로 하겠다는 뜻입니다. 이 한 줄 덕분에 Relay 자리 잡기와 Unity Transport 설정이 자동으로 됩니다.
- `CreateSessionAsync(options)`: 세션을 만들고 나를 호스트로 만듭니다. NGO 호스트도 이 안에서 시작되므로 `StartHost()`를 따로 부르지 않습니다.
- `session.Code`: Lobby가 정해 준 참가 코드입니다. 화면 왼쪽 위에 보여 주어 친구에게 불러 줄 수 있게 합니다.
- `codeInput.text.Trim().ToUpper()`: 입력 칸의 앞뒤 빈칸을 지우고 대문자로 바꿉니다. 코드를 불러 줄 때 대소문자를 섞어 적는 실수를 막습니다. C# 과정 Chapter 03의 `Trim`과 `ToUpper`입니다.
- `ShowStartPanel(false, "Joining...")`: 기다리기 전에 시작 화면을 숨기고 Leave 버튼을 보여 줍니다. `ClientConnected` 알림은 상태 글자만 바꾸므로, 여기서 Leave 버튼을 켜 두지 않으면 참가한 쪽은 나갈 버튼이 없습니다.
- `JoinSessionByCodeAsync(code)`: 코드로 세션을 찾아 들어갑니다. NGO 클라이언트도 이 안에서 시작되므로 `StartClient()`를 부르지 않습니다. 접속이 끝나면 02-5처럼 `ClientConnected` 알림이 와서 상태 글자가 `Client 1`로 바뀝니다.
- `session.LeaveAsync()`: 세션에서 나가고 Relay 연결을 정리합니다. 호스트가 나가면 다른 사람도 끊깁니다. 그 뒤에도 NGO가 켜져 있으면 `Shutdown()`으로 끕니다. Host, Client 버튼으로 시작했을 때는 `session`이 `null`이라 02-5처럼 `Shutdown()`만 합니다.
- `OnConnectionEvent`의 `session = null;`: 호스트가 나가 끊긴 클라이언트는 세션에도 더는 없으므로 비워 둡니다.

`Canvas`의 `NetworkStartUI`에 새 칸 세 개를 채웁니다.

### 08-6 두 창에서 확인

같은 PC에서 Multiplayer Play Mode로 확인합니다. 두 창 모두 인터넷 위의 Relay를 거쳐 연결되므로, 여기서 되면 다른 집의 친구와도 됩니다.

1. Play를 누르면 두 창 모두 왼쪽 위에 `Signing in...`이 잠깐 보였다가 `Offline`으로 바뀐다.
2. 첫 번째 창에서 **Create**를 누른다. 몇 초 뒤 `Host  Code: ` 뒤에 영어와 숫자로 된 참가 코드가 보이고 캡슐이 하나 생긴다.
3. 두 번째 창의 Code 칸에 그 코드를 적고 **Join**을 누른다. 몇 초 뒤 상태 글자가 `Client 1`이 되고 두 창에 캡슐이 둘씩 보인다.
4. 이동, 공격, 라운드가 Chapter 07과 똑같이 되는지 확인한다.
5. 첫 번째 창에서 **Leave**를 누르면 두 번째 창이 `Disconnected`와 함께 시작 화면으로 돌아온다.

**예상 출력** (첫 번째 창 Console)

```text
ClientConnected: Client 0
ClientConnected: Client 1
```

잘 안 될 때는 상태 글자와 Console을 봅니다.

| 상태 글자 | 원인 | 고치는 법 |
|---|---|---|
| `Sign in failed` | 유니티 프로젝트가 Unity Cloud 프로젝트에 연결되지 않았다 | 08-2의 Services 화면에서 연결한다 |
| `Sign in failed` | 인터넷에 연결되어 있지 않다 | 인터넷 연결을 확인하고 다시 실행한다 |
| `Join failed` | 코드를 잘못 적었거나, 호스트가 이미 나갔다 | 호스트 화면의 코드를 다시 확인한다 |
| `Join failed` | 방이 꽉 찼다 | `MaxPlayers`를 늘리거나 한 명이 나간다 |

### 08-7 친구와 한 판

빌드는 07-6과 같습니다. 다른 점은 Address를 고칠 필요가 없다는 것입니다. 세션으로 접속하면 Relay가 연결할 곳을 대신 정해 Unity Transport에 넣어 주므로, 07-6에서 바꾼 Address와 Allow Remote Connections?는 쓰이지 않습니다. 그대로 두어도 되고, 같은 공유기에서 Host, Client 버튼으로 시험할 때는 그 값이 그대로 쓰입니다. 방화벽 허용도 묻지 않습니다. 내 PC가 바깥에서 오는 접속을 받는 것이 아니라 Relay로 나가는 연결만 만들기 때문입니다.

1. Windows로 빌드하고 `BackUpThisFolder` 폴더를 뺀 나머지를 압축해 친구에게 보낸다.
2. 내가 빌드나 에디터에서 **Create**를 누르고, 화면의 참가 코드를 메신저로 친구에게 보낸다.
3. 친구가 Code 칸에 코드를 적고 **Join**을 누른다.

참가 코드는 세션을 만들 때마다 새로 정해집니다. 다음 판에는 새 코드를 다시 알려 줍니다.

### 08-8 무료로 쓸 수 있는 범위

Relay와 Lobby는 사용량이 일정 범위를 넘으면 돈을 내는 서비스입니다. 2026년 12월 기준 Unity 요금 안내에 적힌 무료 범위는 아래와 같습니다.

| 서비스 | 무료 범위 |
|---|---|
| Relay 동시 접속 | 한 달 평균 동시 접속자(CCU) 50명 |
| Relay 데이터 | 동시 접속자 1명당 3GiB, 한 달 최대 150GiB |
| Lobby 데이터 | 한 달 지역 묶음마다 10GiB |

**동시 접속자**(CCU, Concurrent Users)는 같은 순간에 접속해 있는 사람 수입니다. 친구와 연습 삼아 몇 판 하는 정도는 이 범위를 넘지 않습니다. 요금과 무료 범위는 바뀔 수 있으므로, 게임을 여러 사람에게 공개하기 전에 Unity 요금 안내를 다시 확인합니다. 하나의 Relay 세션에는 최대 150명까지 들어올 수 있습니다.

### 08-9 따라하기 — 원격 접속

1. Edit > Project Settings > Services에서 NetArena를 Unity Cloud 프로젝트에 연결한다.
2. Package Manager에서 Multiplayer Services 2.5.1을 설치한다.
3. `StartPanel`에 `CreateButton`, `CodeInput`, `JoinButton`을 더한다.
4. `NetworkStartUI`를 08-5처럼 고치고 새 칸 세 개를 채운다.
5. Multiplayer Play Mode로 08-6의 다섯 단계를 확인한다.
6. 빌드해 다른 집의 친구와 참가 코드로 한 판을 끝까지 해 본다.
7. README의 실행 방법에 Create와 Join 순서를 더한다.

## 연습문제

### 1. 사설 IP와 Relay

아래 설명 중 맞으면 O, 틀리면 X를 쓰세요.

1. 친구 집의 PC에서 내 PC의 사설 IP `192.168.0.12`로 접속할 수 있다.
2. Relay를 쓰면 호스트와 클라이언트 모두 Relay 서버로 나가는 연결을 만든다.
3. 참가 코드는 Lobby가 정해 준다.
4. Relay를 쓰면 같은 공유기에서 직접 연결할 때보다 지연이 줄어든다.

<details><summary>정답</summary>

1. X. 사설 IP는 공유기 안에서만 쓰는 번호라 인터넷 너머에서 찾을 수 없다.
2. O. 안에서 밖으로 나가는 연결이라 공유기 설정을 고치지 않아도 된다.
3. O.
4. X. 데이터가 Relay 서버를 한 번 더 거치므로 지연이 조금 늘어난다.

</details>

### 2. 함수 순서

세션을 만들어 참가 코드를 보여 주기까지 부르는 함수를 순서대로 쓰세요.

- 보기: `CreateSessionAsync`, `SignInAnonymouslyAsync`, `InitializeAsync`
- 조건: 각 함수가 하는 일을 한 줄씩 함께 쓸 것

<details><summary>정답</summary>

1. `UnityServices.InitializeAsync`: Unity 서비스 기능을 켜고 연결된 Unity Cloud 프로젝트 정보를 읽는다.
2. `AuthenticationService.Instance.SignInAnonymouslyAsync`: 익명 로그인을 해 `PlayerId`를 받는다.
3. `MultiplayerService.Instance.CreateSessionAsync`: Relay를 쓰는 세션을 만들고 NGO 호스트를 시작한다. 결과의 `Code`가 참가 코드다.

</details>

### 3. 같은 PC의 두 창

`SignIn`에서 `options.SetProfile(...)` 줄을 지우고 같은 PC에서 두 창을 띄웠더니, 두 번째 창의 Join이 실패했습니다. 이유와 고치는 법을 쓰세요.

- 조건: 프로필이 하는 일을 넣어 설명할 것

<details><summary>정답</summary>

익명 로그인 기록은 PC에 저장되므로, 프로필을 나누지 않으면 두 창이 같은 기록을 읽어 같은 플레이어로 로그인한다. 서비스가 두 창을 한 사람으로 보아 구분하지 못하므로 참가가 제대로 되지 않는다. 프로필은 로그인 기록을 이름별로 나누어 저장하므로, `SetProfile`로 창마다 다른 이름을 주면 서로 다른 플레이어가 되어 참가할 수 있다.

</details>

---

[<< 이전 문서](./07-multiplayer-minigame.md) / [다음 문서 >>](./09-client-anticipation.md)

[상위 문서로 돌아가기](./README.md)
