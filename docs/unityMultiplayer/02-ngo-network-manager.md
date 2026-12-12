# Chapter 02 NetworkManager로 호스트와 클라이언트 접속

## 학습 목표

- 직접 만든 채팅 서버가 하던 일과 Netcode for GameObjects가 대신해 주는 일을 구분해 설명할 수 있다.
- NetworkManager와 Unity Transport를 설정하고, 접속한 사람마다 생기는 플레이어 프리팹을 지정할 수 있다.
- 버튼으로 호스트, 클라이언트, 서버를 시작하고 접속과 끊김을 Console에서 확인할 수 있다.
- 빌드와 에디터, 또는 Multiplayer Play Mode로 한 PC에서 게임을 두 개 띄워 접속을 시험할 수 있다.

## 본문

### 02-1 직접 만든 서버와 Netcode

C# 소켓 과정에서 채팅 서버를 직접 만들었습니다. 접속을 받고, 접속한 사람 목록을 `lock`으로 지키고, `명령|인자` 규칙으로 메시지를 나누고, 받은 줄을 모두에게 보냈습니다. 채팅은 글 한 줄을 가끔 보내면 끝이었습니다.

게임은 훨씬 바쁩니다. 캐릭터 네 명의 위치와 방향을 1초에 수십 번 모두에게 보내야 하고, 누가 어느 캐릭터를 움직일 수 있는지 정해야 하고, 중간에 들어온 사람에게는 지금까지의 상황을 한꺼번에 알려 줘야 합니다. 이것을 소켓과 문자열로 전부 만들면 게임보다 통신 코드가 더 길어집니다.

그래서 이런 공통 일을 대신 해 주는 부품을 씁니다. 개발자는 "이 캐릭터의 위치를 맞춰 줘", "이 함수를 서버에서 실행해 줘"처럼 원하는 것만 적고, 실제로 바이트를 만들어 보내고 받는 일은 부품이 합니다. Unity가 만든 이런 부품이 **Netcode for GameObjects**입니다. 이 과정에서는 줄여서 **NGO**라고 부릅니다.

| 채팅 서버에서 직접 한 일 | NGO에서는 |
|---|---|
| `TcpListener`로 접속 받기, `TcpClient`로 접속하기 | `NetworkManager`의 시작 함수 한 줄 |
| 접속한 사람 목록과 `lock` | NetworkManager가 접속한 사람마다 번호를 붙여 관리 |
| `명령\|인자` 문자열 규칙 | 함수 호출 모양 그대로 보내는 RPC (Chapter 04) |
| 모두에게 보내기 | 위치는 NetworkTransform (Chapter 03), 값은 NetworkVariable (Chapter 05) |
| 수신 스레드에서 메인 스레드로 넘기기 | 받은 메시지를 처음부터 메인 스레드에서 처리 |

실제로 데이터를 실어 나르는 일은 NGO 아래의 **Unity Transport**가 맡습니다. C# 소켓 과정 Chapter 01에서 본 UDP 위에, 순서와 도착을 보장하는 길과 보장하지 않는 빠른 길을 함께 만들어 둔 전송 부품입니다. 위치처럼 금방 낡는 값은 빠른 길로, 체력처럼 꼭 도착해야 하는 값은 보장하는 길로 보냅니다.

NGO는 Chapter 01에서 비교한 구조 중 **서버 권한**과 **호스트**를 기본으로 씁니다. 서버가 정답을 정하고, 플레이어 한 명이 서버를 겸할 수 있습니다.

### 02-2 NetArena 프로젝트와 패키지 설치

이 과정 전체에서 한 프로젝트를 키웁니다. 바닥 위에서 캡슐 캐릭터들이 서로 공격하는 작은 대전 게임 **NetArena**입니다.

1. Unity Hub에서 **Universal 3D** 템플릿으로 `NetArena` 프로젝트를 만든다. 3D 과정 Chapter 01과 같다.
2. `Assets`에 `_NetArena` 폴더를 만들고, 그 안에 `Scenes`, `Scripts`, `Prefabs`, `Input` 폴더를 만든다.
3. **File > New Scene**에서 **Basic (URP)**로 새 씬을 만들고 `_NetArena/Scenes`에 `Arena`로 저장한다.
4. **3D Object > Plane**으로 바닥을 만들고 Position (0, 0, 0), Scale (2, 1, 2)로 둔다. 가로세로 20미터 바닥이 된다.
5. `Main Camera`를 Position (0, 14, -12), Rotation (50, 0, 0)으로 두어 바닥 가운데를 비스듬히 내려다보게 한다.

카메라는 움직이지 않습니다. 모든 플레이어가 같은 경기장을 위에서 보는 방식이라 카메라 추적을 만들 필요가 없습니다.

이제 NGO를 설치합니다.

1. **Window > Package Manager**를 연다.
2. 왼쪽에서 **Unity Registry**를 고르고 검색창에 `Netcode for GameObjects`를 적는다.
3. 패키지를 고르고 **Install**을 누른다.

![Package Manager: 1 Unity Registry, 2 검색창의 Netcode for GameObjects, 3 버전 2.14.0, 4 Install 버튼](./img/02-install-ngo.png)

Netcode for GameObjects는 **2.14.0**을 씁니다. 설치하면 Unity Transport 패키지도 함께 들어옵니다. NGO가 Unity Transport 없이는 동작하지 않도록 정해 두었기 때문입니다. 설치가 끝나면 `Assets` 바로 아래에 `DefaultNetworkPrefabs`라는 파일이 생깁니다. 무엇인지는 02-4에서 봅니다.

### 02-3 NetworkManager와 Unity Transport

**NetworkManager**는 이 게임의 네트워크 전체를 맡는 컴포넌트입니다. 씬에 딱 하나 둡니다.

1. Hierarchy에서 **Create Empty**로 빈 오브젝트를 만들고 이름을 `NetworkManager`로 짓는다.
2. **Add Component > Netcode > Network Manager**를 붙인다.
3. Inspector의 **Network Transport** 칸 아래에 "전송 부품이 없다"는 경고와 고르기 칸이 보인다. 고르기 칸에서 `UnityTransport`를 고른다. 같은 오브젝트에 **Unity Transport** 컴포넌트가 붙고 칸이 채워진다.

![NetworkManager의 Inspector: 1 Network Manager 컴포넌트의 Network Transport 칸에 들어간 UnityTransport, 2 Default Player Prefab 칸, 3 Network Prefabs Lists의 DefaultNetworkPrefabs, 4 Unity Transport 컴포넌트의 Address와 Port, 5 Allow Remote Connections? 체크](./img/02-network-manager.png)

Unity Transport 컴포넌트 아래쪽에 접속 주소 칸이 있습니다. 처음 값 그대로 둡니다.

| 칸 | 처음 값 | 뜻 |
|---|---|---|
| Address | 127.0.0.1 | 클라이언트가 접속할 서버 주소. C# 소켓 과정 Chapter 01에서 본 루프백 주소, 곧 이 컴퓨터 자신 |
| Port | 7777 | 서버가 기다리는 포트 번호 |
| Allow Remote Connections? | 꺼짐 | 다른 컴퓨터에서 오는 접속도 받을지. 꺼져 있으면 이 컴퓨터 안에서 오는 접속만 받는다 |

같은 PC에서 시험할 때는 이대로 충분합니다. 같은 공유기에 연결된 다른 PC에서 접속하려면, 호스트 PC의 **Allow Remote Connections?**를 켜서 다른 컴퓨터에서 오는 접속도 받게 하고, 클라이언트 PC의 Address에 호스트 PC의 사설 IP를 적습니다. 사설 IP는 C# 소켓 과정 Chapter 01처럼 `ipconfig`로 확인합니다. 집 밖의 친구와 인터넷으로 접속하려면 두 공유기 사이를 이어 주는 중계 서비스가 따로 필요합니다. 중계 서비스는 Chapter 08에서 다룹니다.

Network Manager 컴포넌트의 **Run In Background**는 켜 둡니다. 켜져 있으면 창이 뒤로 가도 게임이 멈추지 않습니다. 창 두 개를 번갈아 누르며 시험하므로 꼭 필요합니다.

### 02-4 플레이어 프리팹

접속한 사람마다 캐릭터가 하나씩 생겨야 합니다. 그 캐릭터의 원본 프리팹을 NetworkManager에 알려 줍니다.

1. **3D Object > Capsule**을 만들고 이름을 `Player`로, Position을 (0, 1, 0)으로 둔다. 캡슐의 키가 2미터라 가운데를 1미터 올려야 바닥에 선다.
2. **Add Component > Netcode > Network Object**를 붙인다.
3. `Player`를 `_NetArena/Prefabs` 폴더로 끌어다 놓아 프리팹을 만든다.
4. Hierarchy의 `Player`는 지운다.
5. `NetworkManager`를 고르고, 프리팹 `Player`를 **Default Player Prefab** 칸에 끌어다 놓는다.

**Network Object**는 "이 오브젝트는 네트워크로 모두가 함께 가진다"는 표시입니다. 이것이 붙은 프리팹만 NGO가 다른 컴퓨터에도 만들어 줄 수 있습니다. 자세한 뜻은 Chapter 03에서 다룹니다.

씬에서 `Player`를 지우는 이유는, 플레이어 캐릭터는 누군가 접속할 때 NGO가 그 사람 몫으로 만들어 주기 때문입니다. 씬에 미리 하나 두면 주인이 없는 캡슐이 남습니다.

`DefaultNetworkPrefabs` 파일을 Project 창에서 골라 보면 `Player`가 목록에 들어 있습니다. NGO는 Network Object가 붙은 프리팹을 만들 때마다 이 목록에 자동으로 넣고, NetworkManager의 **Network Prefabs Lists** 칸은 처음부터 이 목록을 가리킵니다. 네트워크로 만들 프리팹은 모든 컴퓨터가 같은 목록을 가지고 있어야 "3번 프리팹을 만들어라" 같은 말이 통합니다.

마지막으로 **File > Build Profiles**의 **Scene List**에 `Arena`를 넣습니다. 2D 과정 Chapter 35에서 한 것처럼 씬을 연 채 **Add Open Scenes**를 누릅니다. 템플릿이 넣어 둔 `SampleScene`이 목록 맨 위에 있으면 빌드한 게임이 그 씬으로 시작하므로, `SampleScene`은 목록에서 지워 `Arena`가 맨 위에 오게 합니다. NGO는 서버와 클라이언트가 같은 씬을 열도록 맞춰 주는데, 그러려면 씬이 목록에 있어야 합니다.

### 02-5 시작 버튼 만들기

NetworkManager는 시작하는 방법이 세 가지입니다.

| 시작 함수 | 하는 일 | 이 컴퓨터에 캐릭터가 생기나 |
|---|---|---|
| `StartHost()` | 서버를 열고, 자신도 플레이어로 들어간다. Chapter 01의 호스트(리슨 서버) | 생긴다 |
| `StartClient()` | Address와 Port의 서버에 접속한다 | 생긴다 |
| `StartServer()` | 서버만 연다. 자신은 플레이어가 아니다. Chapter 01의 전용 서버 | 생기지 않는다 |

버튼 세 개로 고르게 만듭니다. 2D 과정 Chapter 31처럼 Canvas를 만들고 아래처럼 둡니다. 버튼은 **+ > UI > Button - TextMeshPro**로 만듭니다.

| 오브젝트 | 내용 |
|---|---|
| `Canvas` | Screen Space - Overlay |
| └ `StartPanel` | 화면 가운데 세로로 버튼 셋을 담는 빈 패널 |
| &nbsp;&nbsp;└ `HostButton`, `ClientButton`, `ServerButton` | 글자 Host, Client, Server |
| └ `LeaveButton` | 오른쪽 위. 글자 Leave |
| └ `StatusLabel` | 왼쪽 위. Text - TextMeshPro |

버튼 글자는 영어로 적습니다. 새 프로젝트의 기본 글꼴에는 한글이 없어 네모로 보입니다. 한글을 쓰고 싶으면 2D 과정 Chapter 29의 방법으로 한글 폰트 에셋을 만들어 넣습니다.

`_NetArena/Scripts`에 `UI` 폴더를 만들고 `NetworkStartUI` 스크립트를 아래처럼 적습니다.

```csharp
using TMPro;
using Unity.Netcode;
using UnityEngine;
using UnityEngine.UI;

namespace NetArena.UI
{
    /// <summary>호스트, 클라이언트, 서버 시작 버튼과 나가기 버튼.</summary>
    public sealed class NetworkStartUI : MonoBehaviour
    {
        [SerializeField] GameObject startPanel;
        [SerializeField] Button hostButton;
        [SerializeField] Button clientButton;
        [SerializeField] Button serverButton;
        [SerializeField] Button leaveButton;
        [SerializeField] TMP_Text statusLabel;

        void Start()
        {
            hostButton.onClick.AddListener(StartHost);
            clientButton.onClick.AddListener(StartClient);
            serverButton.onClick.AddListener(StartServer);
            leaveButton.onClick.AddListener(Leave);
            NetworkManager.Singleton.OnConnectionEvent += OnConnectionEvent;
            ShowStartPanel(true, "Offline");
        }

        void OnDestroy()
        {
            if (NetworkManager.Singleton != null)
                NetworkManager.Singleton.OnConnectionEvent -= OnConnectionEvent;
        }

        void StartHost()
        {
            if (NetworkManager.Singleton.StartHost())
                ShowStartPanel(false, "Host");
        }

        void StartClient()
        {
            if (NetworkManager.Singleton.StartClient())
                ShowStartPanel(false, "Client: connecting...");
        }

        void StartServer()
        {
            if (NetworkManager.Singleton.StartServer())
                ShowStartPanel(false, "Server");
        }

        void Leave()
        {
            NetworkManager.Singleton.Shutdown();
            ShowStartPanel(true, "Offline");
        }

        void OnConnectionEvent(NetworkManager manager, ConnectionEventData data)
        {
            Debug.Log($"{data.EventType}: Client {data.ClientId}");

            if (data.EventType == ConnectionEvent.ClientConnected && !manager.IsServer)
                statusLabel.text = $"Client {manager.LocalClientId}";

            if (data.EventType == ConnectionEvent.ClientDisconnected && !manager.IsServer)
                ShowStartPanel(true, "Disconnected");
        }

        void ShowStartPanel(bool show, string status)
        {
            startPanel.SetActive(show);
            leaveButton.gameObject.SetActive(!show);
            statusLabel.text = status;
        }
    }
}
```

#### 코드 해석

- `using Unity.Netcode;`: NGO의 기능을 씁니다. `NetworkManager`가 이 안에 있습니다.
- `NetworkManager.Singleton`: 씬에 하나뿐인 NetworkManager를 어디서든 꺼내는 길입니다. NetworkManager가 켜질 때 스스로 여기에 자리 잡습니다. 그래서 `Awake`가 아니라 한 박자 늦은 `Start`에서 꺼냅니다.
- `StartHost()`: 호스트로 시작합니다. 시작에 실패하면 `false`를 돌려주므로, 성공했을 때만 패널을 숨깁니다. 실패하면 Console에 이유가 찍힙니다.
- `StartClient()`: 접속을 **시작**만 합니다. `true`가 나와도 아직 접속된 것은 아닙니다. 서버가 받아 주면 `ClientConnected` 알림이 오고, 서버가 없으면 접속을 계속 다시 시도하다가 포기할 때 `ClientDisconnected` 알림이 옵니다. Unity Transport의 처음 값은 **Connect Timeout MS** 1000(1초)마다 한 번씩 **Max Connect Attempts** 60번 시도하므로, 포기하기까지 1분쯤 걸립니다.
- `Shutdown()`: 호스트, 클라이언트, 서버 무엇이든 끝냅니다. 호스트가 끝내면 접속한 클라이언트도 모두 끊깁니다.
- `OnConnectionEvent`: 누가 접속하거나 끊길 때마다 불리는 이벤트입니다. C# 과정 Chapter 26의 `event`와 같아 `+=`로 구독하고, 오브젝트가 사라질 때 `-=`로 풉니다. 함수는 NetworkManager와 알림 내용 `ConnectionEventData`를 받습니다.
- `data.EventType`: 무슨 일이 생겼는지 알려 주는 `enum`입니다. 서버에서는 누가 들어오고 나갈 때마다 `ClientConnected`, `ClientDisconnected`가 오고, 클라이언트에서는 **자기 자신**이 접속되거나 끊길 때 같은 이름이 옵니다. 다른 사람의 소식은 클라이언트에 `PeerConnected`, `PeerDisconnected`로 옵니다.
- `data.ClientId`: 접속한 사람의 번호입니다. NGO는 접속한 사람마다 `ulong` 번호를 붙입니다. `ulong`은 0과 양수만 담는 64비트 정수 형식으로, `int`보다 훨씬 큰 수까지 담습니다. 서버이자 호스트 자신은 0, 그다음 들어온 사람부터 1, 2, 3입니다.
- `!manager.IsServer`: 이 컴퓨터가 서버가 아니라 클라이언트일 때만 상태 글자를 바꾸고, 끊기면 시작 화면으로 돌아갑니다. 호스트에서는 다른 사람이 나가도 화면을 바꾸지 않습니다.

`Canvas`에 `NetworkStartUI`를 붙이고 칸을 채웁니다. 실행해 **Host**를 누르면 버튼이 사라지고, 바닥 가운데에 캡슐 하나가 생기며 Console에 아래처럼 찍힙니다.

**예상 출력**

```text
ClientConnected: Client 0
```

호스트도 플레이어이므로 자기 자신이 0번 클라이언트로 접속한 것으로 칩니다. 이번에는 Leave를 누르고 **Client**를 눌러 봅니다. 서버가 없으므로 1분쯤 접속을 시도하다가 시작 화면으로 돌아오고, 왼쪽 위에 `Disconnected`가 보입니다.

![호스트로 시작한 Game 뷰: 1 왼쪽 위 Host 글자, 2 오른쪽 위 Leave 버튼, 3 바닥 가운데의 캡슐, 4 Console의 ClientConnected: Client 0](./img/02-host-started.png)

**Server**를 누르면 캡슐이 생기지 않습니다. 서버 자신은 플레이어가 아니기 때문입니다. 이 과정의 NetArena는 호스트 방식으로 시험하고, Server 버튼은 차이를 보기 위해서만 둡니다.

### 02-6 빌드와 에디터로 두 개 실행

접속을 시험하려면 게임이 두 개 떠 있어야 합니다. 가장 확실한 방법은 하나를 빌드해 실행 파일로 띄우고, 하나는 에디터에서 실행하는 것입니다.

창 두 개를 나란히 보려면 빌드한 게임을 창 모드로 만듭니다. **Edit > Project Settings > Player**의 **Resolution and Presentation**에서 아래처럼 둡니다.

| 칸 | 값 |
|---|---|
| Fullscreen Mode | Windowed |
| Default Screen Width / Height | 960 / 540 |
| Resizable Window | 켬 |

그다음 2D 과정 Chapter 35처럼 **File > Build Profiles**에서 Windows로 빌드합니다. 저장 폴더는 프로젝트 안의 `Builds/Windows`로 합니다.

1. 빌드한 `NetArena.exe`를 실행하고 **Host**를 누른다. 처음 실행하면 Windows 방화벽이 허용 여부를 물을 수 있다. 같은 PC에서만 시험할 때는 허용하지 않아도 된다.
2. 에디터에서 실행하고 **Client**를 누른다.
3. 두 창 모두에 캡슐이 **두 개** 생겼는지 본다. 지금은 두 캡슐이 같은 자리에 겹쳐 하나처럼 보인다. Hierarchy에서 `Player(Clone)`이 둘인지 확인한다.
4. 에디터의 Console에 `ClientConnected: Client 1`이 찍히고 왼쪽 위에 `Client 1`이 보인다.
5. 빌드 창에서 Leave를 누르면 에디터가 끊기고 시작 화면으로 돌아온다.

![빌드 창과 에디터를 나란히 띄운 화면: 1 빌드 창의 Host 글자, 2 에디터 Game 뷰의 Client 1 글자, 3 에디터 Hierarchy의 Player(Clone) 두 개](./img/02-build-and-editor.png)

에디터를 호스트로 하고 빌드를 클라이언트로 해도 됩니다. 서버 쪽 로그를 Console에서 바로 보고 싶을 때는 에디터를 호스트로 둡니다. 빌드한 게임의 로그는 2D 과정 Chapter 35에서 본 `Player.log` 파일에 남습니다.

이 방법의 단점은 코드를 고칠 때마다 다시 빌드해야 한다는 것입니다. 빌드한 게임은 빌드한 순간의 코드로 돌기 때문에, 고친 뒤 빌드하지 않으면 두 창의 코드가 서로 달라 이상한 오류가 납니다.

### 02-7 Multiplayer Play Mode로 두 개 실행

빌드를 기다리지 않고 에디터 안에서 플레이어를 여럿 띄우는 패키지가 **Multiplayer Play Mode**입니다. Play를 누르면 에디터가 지금 프로젝트로 **추가 에디터 창**을 몇 개 더 띄워 함께 실행합니다. Unity 6.3 이후 버전용인 3.0을 씁니다.

1. **Window > Package Manager > Unity Registry**에서 `Multiplayer Play Mode`를 찾아 **Install**을 누른다.
2. **Window > Play Mode > Scenarios**를 연다.
3. **+** 버튼으로 시나리오를 만들고 이름을 `TwoPlayers`로 짓는다. **Initial Scene**에 `Arena`를 고른다.
4. **Editor** 체크가 켜져 있는지 보고, **Additional Editor Instances**의 **+**를 한 번 눌러 추가 에디터 하나를 만든다. 이름은 `Player 2`로 둔다.
5. 툴바의 Play 버튼 옆 시나리오 고르기 칸에서 `TwoPlayers`를 고르고 Play를 누른다.

![Play Mode Scenarios 창과 툴바: 1 시나리오 목록의 TwoPlayers, 2 Initial Scene Arena, 3 Editor 체크, 4 Additional Editor Instances의 Player 2와 + 버튼, 5 Play 버튼 옆 시나리오 고르기 칸](./img/02-play-mode-scenario.png)

처음에는 추가 에디터가 뜨는 데 시간이 조금 걸립니다. 창이 뜨면 본래 에디터에서 **Host**, `Player 2` 창에서 **Client**를 누릅니다. 창끼리 앞으로 꺼낼 때는 `Ctrl` + `F9`부터 `Ctrl` + `F12`까지가 1번부터 4번 플레이어 창입니다.

| 방법 | 좋은 점 | 아쉬운 점 |
|---|---|---|
| 빌드 + 에디터 | 실제 배포할 게임과 똑같다 | 고칠 때마다 다시 빌드 |
| Multiplayer Play Mode | Play만 누르면 바로 둘, 넷 | 추가 창에서는 씬과 오브젝트를 고칠 수 없다. 본래 에디터에서 고친다 |

평소에는 Multiplayer Play Mode로 시험하고, 장이 끝날 때 빌드로 한 번 더 확인합니다. 추가 에디터가 잘 뜨지 않는 PC라면 빌드 + 에디터 방법만으로도 이 과정을 끝까지 할 수 있습니다.

### 02-8 따라하기 — 처음 접속

1. Universal 3D로 `NetArena`를 만들고 `Arena` 씬에 바닥과 카메라를 둔다.
2. Netcode for GameObjects 2.14.0을 설치한다.
3. `NetworkManager` 오브젝트에 Network Manager와 Unity Transport를 붙인다.
4. Network Object가 붙은 `Player` 캡슐 프리팹을 Default Player Prefab에 넣고, `Arena`를 Scene List에 넣는다.
5. `NetworkStartUI`와 버튼 넷, 상태 글자를 만든다.
6. 창 모드로 빌드해 빌드를 호스트, 에디터를 클라이언트로 접속하고 두 창에 캡슐이 둘인지 본다.
7. Multiplayer Play Mode로 같은 시험을 한 번 더 한다.

지금은 접속한 사람 수만큼 캐릭터가 생기기만 하고, 누구 캐릭터인지 구분하거나 움직임을 맞추지는 않습니다. 이 일은 Chapter 03에서 다룹니다.

## 연습문제

### 1. 시작 방법과 캐릭터

호스트, 클라이언트, 서버로 시작했을 때 이 컴퓨터에 캐릭터가 생기는지와 그 이유를 쓰세요.

- 입력: 세 시작 함수 `StartHost`, `StartClient`, `StartServer`
- 출력: 각각 생긴다 또는 생기지 않는다, 이유 한 문장

<details><summary>정답</summary>

- `StartHost`: 생긴다. 호스트는 서버이면서 플레이어다.
- `StartClient`: 생긴다. 클라이언트는 서버에 접속한 플레이어다.
- `StartServer`: 생기지 않는다. 서버는 판정만 하고 플레이어가 아니다.

</details>

### 2. 접속이 안 될 때

빌드한 게임을 호스트로 띄우고 에디터에서 Client를 눌렀더니, 한참 뒤 `Disconnected`가 보이며 시작 화면으로 돌아옵니다. 두 창 모두 같은 PC에서 실행했습니다. 의심할 곳 두 가지를 쓰세요.

- 입력: 빌드 창은 Host 글자가 보이는 상태
- 출력: 확인할 곳 두 가지

<details><summary>정답</summary>

1. Unity Transport의 Address와 Port: 에디터의 Address가 `127.0.0.1`인지, 두 창의 Port가 같은지 본다.
2. 빌드 시점: 빌드한 뒤 Port나 코드를 바꿨다면 빌드는 예전 설정으로 돌고 있다. 다시 빌드한다.

같은 PC 안의 `127.0.0.1` 접속은 방화벽이 막지 않으므로 방화벽은 원인이 아니다.

</details>

### 3. 다른 PC에서 접속하기

같은 공유기의 다른 PC에서 접속하려면 두 PC의 Unity Transport 칸을 각각 어떻게 바꿔야 하는지 쓰세요.

- 입력: 호스트 PC의 사설 IP가 `192.168.0.12`, Port는 둘 다 7777
- 출력: 호스트 PC의 Allow Remote Connections?, 클라이언트 PC의 Address

<details><summary>정답</summary>

- 호스트 PC: Allow Remote Connections?를 켜서 다른 컴퓨터에서 오는 접속도 받는다.
- 클라이언트 PC: Address를 `192.168.0.12`로 바꾼다.

다른 PC에서 오는 접속이므로 호스트 PC 방화벽에서 개인 네트워크를 허용해야 한다.

</details>

---

[<< 이전 문서](./01-network-topology.md) / [다음 문서 >>](./03-network-object-transform.md)

[상위 문서로 돌아가기](./README.md)
