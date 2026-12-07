# Chapter 06 유니티 채팅 클라이언트

## 학습 목표
- 새 유니티 프로젝트 `ChatClient`에 uGUI 입력창, 보내기 버튼, 스크롤되는 대화 목록을 만들 수 있다.
- 유니티 기능은 메인 스레드에서만 쓸 수 있다는 점을 들어, 받기를 다른 스레드에 맡기는 이유를 설명할 수 있다.
- `ConcurrentQueue`로 받은 줄을 메인 스레드에 넘기고 `Update`에서 꺼내 화면에 붙일 수 있다.
- Chapter 05의 메시지 규칙대로 보내고 받으며, Play를 멈추면 연결을 닫을 수 있다.

## 본문

Chapter 05의 `ChatServer`에 접속하는 클라이언트를 콘솔 대신 유니티 화면으로 만듭니다. 서버는 **한 줄도 고치지 않습니다.** 규칙표만 지키면 어떤 클라이언트든 대화에 낄 수 있습니다. 유니티 쪽 내용은 2D 과정을 마친 상태를 기준으로 합니다.

### 06-1 새 프로젝트 ChatClient

Unity Hub에서 2D 과정 Chapter 01과 같은 방법으로 **Universal 2D** 템플릿의 새 프로젝트를 만들고, 이름을 `ChatClient`로 적습니다. 채팅 화면에는 게임 오브젝트가 필요 없으므로 2D든 3D든 상관없지만, 가장 익숙한 템플릿을 씁니다.

에디터가 열리면 글자를 쓰기 위한 준비를 먼저 합니다.

1. **Window > TextMeshPro > Import TMP Essential Resources**를 눌러 TextMeshPro 기본 파일을 들여온다.
2. 2D 과정 Chapter 29-2, 29-3처럼 `Galmuri11.ttf`와 `LICENSE.txt`를 `Assets/ThirdParty/Galmuri`에 넣고 `Galmuri11 Pixel` 폰트 에셋을 만든다.
3. **Edit > Project Settings > TextMesh Pro > Settings**의 **Default Font Asset**에 `Galmuri11 Pixel`을 넣는다. 이렇게 해 두면 이제부터 만드는 글자, 입력창, 버튼이 모두 한글을 보여 준다.

마지막으로 **Edit > Project Settings > Player > Resolution and Presentation**의 **Run In Background**에 체크되어 있는지 확인합니다. 이 칸이 꺼져 있으면, 콘솔 창에 글자를 치느라 유니티 에디터에서 포커스가 빠진 동안 게임이 멈춰 **받은 줄이 화면에 붙지 않습니다.** 서버 창, 콘솔 클라이언트 창, 유니티를 번갈아 쓸 때는 꼭 켜 둡니다.

![Project Settings의 Player 화면: 1 Resolution and Presentation 접기 메뉴, 2 Run In Background 체크 상자에 체크된 모습](./img/06-run-in-background.png)

### 06-2 채팅 화면 만들기

화면은 위쪽의 넓은 대화 목록과 아래쪽의 입력창, 보내기 버튼으로 이루어집니다. Hierarchy의 **+** 메뉴에서 만듭니다. 이 버전의 유니티는 UI 메뉴 이름이 **UI (Canvas)**로 보입니다. 앞 과정에서 `UI`로 보던 것과 같은 메뉴입니다.

| 오브젝트 | 만드는 메뉴 | 설정 |
|---|---|---|
| `Canvas` | + > UI (Canvas) > Canvas | Canvas Scaler를 2D 과정 Chapter 28처럼 Scale With Screen Size, 1920×1080, Match 0.5. `EventSystem`이 함께 생긴다 |
| └ `ChatScroll` | + > UI (Canvas) > Scroll View | Rect Transform 늘림(stretch), Left 40, Right 40, Top 40, Bottom 140 |
| └ `MessageInput` | + > UI (Canvas) > Input Field - TextMeshPro | 아래쪽 가로 늘림, Left 40, Right 260, Pos Y 80, Height 80 |
| └ `SendButton` | + > UI (Canvas) > Button - TextMeshPro | 오른쪽 아래 고정, Width 200, Height 80, 자식 글자는 `보내기` |
| `Chat` | + > Create Empty | 06-7에서 스크립트 세 개를 붙인다 |

`ChatScroll`의 **Scroll Rect** 컴포넌트에서 **Horizontal**의 체크를 끄고, **Movement Type**을 `Clamped`로 바꿉니다. 대화는 위아래로만 움직이면 되고, Clamped는 끝에서 튕기지 않고 멈춥니다. 자식 중 `Scrollbar Horizontal` 오브젝트는 지웁니다.

`ChatScroll > Viewport > Content`가 대화 줄들이 쌓일 곳입니다. `Content`에 컴포넌트 두 개를 붙입니다.

| 컴포넌트 | 칸 | 값 | 뜻 |
|---|---|---|---|
| Vertical Layout Group | Padding | 16 | 목록 가장자리 여백 |
| | Spacing | 8 | 줄 사이 간격 |
| | Control Child Size | Width, Height 둘 다 체크 | 줄마다 글자 양에 맞는 높이를 갖게 한다 |
| | Child Force Expand | Width만 체크 | 줄이 목록 폭을 꽉 채운다 |
| Content Size Fitter | Vertical Fit | Preferred Size | 줄이 늘어나면 Content 높이도 늘어나 스크롤이 생긴다 |

**Vertical Layout Group**은 자식들을 위에서 아래로 차례로 쌓아 주는 컴포넌트이고, **Content Size Fitter**는 자기 크기를 안에 든 것의 크기에 맞춰 늘리는 컴포넌트입니다. 둘을 함께 쓰면 줄을 붙일 때마다 목록이 아래로 자랍니다.

대화 한 줄로 쓸 프리팹도 만듭니다. `Content` 아래에 **+ > UI (Canvas) > Text - TextMeshPro**로 `MessageLine`을 만들고, Font Size를 36으로 둡니다. 그리고 TextMeshPro 컴포넌트의 **Extra Settings**를 펼쳐 **Rich Text**의 체크를 끕니다. Rich Text는 `<color=red>` 같은 표시를 글자 꾸미기로 해석하는 기능인데, 채팅에서는 다른 사람이 보낸 글에 그런 표시를 넣어 화면을 망가뜨릴 수 있습니다. 남이 보낸 글자는 **글자 그대로** 보여 줍니다. 다 됐으면 Project 창에 `Assets/Prefabs` 폴더를 만들고, `MessageLine`을 그 폴더로 끌어 프리팹으로 만든 뒤, Hierarchy의 것은 지웁니다.

`MessageInput`의 **TMP_Input Field** 컴포넌트에서 **Character Limit**를 200으로 둡니다. 자식 `Placeholder`의 글자는 `메시지 또는 /nick 이름`으로 바꿉니다. Line Type은 기본값 `Single Line`을 그대로 둡니다. 한 줄 입력창이라 Enter가 줄바꿈 대신 "다 썼다"는 뜻이 되므로, Chapter 05-8의 "메시지 안에 줄바꿈 금지" 약속이 저절로 지켜집니다.

![완성한 채팅 화면의 Game 뷰와 Hierarchy: 1 Canvas 아래 ChatScroll, MessageInput, SendButton, 2 ChatScroll의 Viewport > Content, 3 위쪽 넓은 대화 목록, 4 아래쪽 입력창과 보내기 버튼](./img/06-chat-layout.png)

### 06-3 ChatLog: 목록에 한 줄 붙이기

대화 목록에 줄을 붙이는 일만 맡는 컴포넌트를 먼저 만듭니다. `Assets/Scripts` 폴더에 `ChatLog.cs`를 만듭니다.

```csharp
using System.Collections.Generic;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Chat
{
    /// <summary>대화 목록. 한 줄씩 붙이고, 오래된 줄은 지우고, 맨 아래로 내린다.</summary>
    public sealed class ChatLog : MonoBehaviour
    {
        [SerializeField] ScrollRect scrollRect;
        [SerializeField] TMP_Text linePrefab;
        [SerializeField, Min(1)] int maxLines = 100;

        readonly Queue<TMP_Text> lines = new Queue<TMP_Text>();

        public void AddLine(string text, Color color)
        {
            TMP_Text line = Instantiate(linePrefab, scrollRect.content);
            line.text = text;
            line.color = color;
            lines.Enqueue(line);

            if (lines.Count > maxLines)
            {
                Destroy(lines.Dequeue().gameObject);
            }

            Canvas.ForceUpdateCanvases();
            scrollRect.verticalNormalizedPosition = 0f;
        }
    }
}
```

#### 코드 해석

- `Instantiate(linePrefab, scrollRect.content)`: 프리팹을 복제해 `Content`의 자식으로 넣습니다. 2D 과정 Chapter 23에서 투사체를 만들 때 쓴 `Instantiate(프리팹, 위치, 회전)` 대신, 둘째 인자로 부모를 정하는 `Instantiate(프리팹, 부모)` 모양입니다. 프리팹을 `TMP_Text` 타입 칸으로 받았으므로 돌려받는 것도 `TMP_Text`입니다. `scrollRect.content`는 Scroll Rect의 **Content** 칸에 연결된 바로 그 `Content`입니다.
- `Queue<TMP_Text> lines`: C# Chapter 25의 큐에 붙인 순서대로 줄을 모아 둡니다. 100줄을 넘으면 가장 먼저 붙인 줄을 `Dequeue()`로 꺼내 지웁니다. 줄이 끝없이 쌓이면 화면이 점점 무거워지기 때문입니다.
- `Canvas.ForceUpdateCanvases()`: 방금 붙인 줄까지 포함해 Layout Group과 Content Size Fitter의 계산을 지금 바로 끝내게 합니다. 이 계산이 끝나야 늘어난 목록 높이를 기준으로 스크롤할 수 있습니다.
- `verticalNormalizedPosition = 0f`: 세로 스크롤 위치를 0~1로 정합니다. 1이 맨 위, 0이 맨 아래입니다. 새 줄이 붙으면 맨 아래로 내려 최신 대화가 보이게 합니다.
- 줄 색은 `AddLine`을 부르는 쪽이 정합니다. 06-6에서 채팅, 귓속말, 알림, 오류를 서로 다른 색으로 보여 줍니다.

### 06-4 받기는 다른 스레드에서

콘솔 클라이언트의 `ReceiveLoopAsync`를 유니티로 옮기기 전에, 유니티라서 달라지는 점을 짚습니다. C# Chapter 33-1에서 배웠듯이 유니티는 `Start`, `Update` 등 우리 스크립트를 모두 **메인 스레드** 하나에서 프레임마다 차례로 부르고, `Instantiate`, `TMP_Text` 같은 유니티 기능은 **메인 스레드에서만** 쓸 수 있습니다.

그러면 받기를 어디서 해야 할까요. 메인 스레드에서 `reader.ReadLine()`을 부르면 줄이 올 때까지 그 자리에서 멈추고, 그동안 프레임이 넘어가지 않아 **화면 전체가 굳습니다.** 그래서 받기는 C# Chapter 33-1의 `Task.Run`으로 **다른 스레드**에 맡깁니다. 다른 스레드는 줄이 올 때까지 마음껏 멈춰 있어도 화면에 영향이 없습니다.

그런데 이번에는 받은 줄을 화면에 붙일 수가 없습니다. 다른 스레드에서 `ChatLog.AddLine`을 부르면 `Instantiate`가 "메인 스레드에서만 부를 수 있다"는 뜻의 `UnityException`을 냅니다. 해결 아이디어는 **우편함**입니다. 받는 스레드는 받은 줄을 우편함에 넣기만 하고, 메인 스레드는 매 프레임 `Update`에서 우편함을 열어 쌓인 줄을 꺼내 화면에 붙입니다.

우편함으로는 C# Chapter 25의 `Queue<T>`를 쓰면 될 것 같지만, 두 스레드가 동시에 넣고 꺼내면 Chapter 03-5의 `count++`처럼 망가질 수 있습니다. `lock`으로 지켜도 되지만, .NET에는 처음부터 여러 스레드가 함께 써도 안전하게 만든 **`ConcurrentQueue<T>`**가 있습니다. Concurrent는 "동시에"라는 뜻이고, `using System.Collections.Concurrent;`에 있습니다.

| 메서드 | 뜻 | `Queue<T>`와 다른 점 |
|---|---|---|
| `inbox.Enqueue(값)` | 끝에 넣는다 | 여러 스레드가 동시에 불러도 안전하다 |
| `inbox.TryDequeue(out 변수)` | 앞에서 하나 꺼내 `out` 변수에 담고 `true`. 비어 있으면 `false` | 빈 큐에서 예외 대신 `false`를 돌려준다 |

`TryDequeue`는 C# Chapter 25의 `TryGetValue`와 같은 모양입니다. 꺼내기 전에 "비었나?"를 따로 묻는 사이에 다른 스레드가 값을 가져갈 수 있으므로, 묻기와 꺼내기를 한 번에 합니다.

유니티에 넣기 전에 이 흐름만 콘솔에서 먼저 확인해 봅시다. 받는 스레드 흉내는 0.1초마다 한 줄씩 넣고, `Main`의 반복은 16밀리초마다 한 번 도는 "프레임"이 되어 쌓인 줄을 꺼냅니다. 새 콘솔 앱에서 실행해 보세요.

```csharp
using System;
using System.Collections.Concurrent;
using System.Threading;
using System.Threading.Tasks;

class Program
{
    static ConcurrentQueue<string> inbox = new ConcurrentQueue<string>();
    static int receiveThreadId;

    static void ReceiveLoop()
    {
        receiveThreadId = Thread.CurrentThread.ManagedThreadId;
        for (int i = 1; i <= 3; i++)
        {
            Thread.Sleep(100);
            inbox.Enqueue($"CHAT|손님{i}|안녕");
        }
        inbox.Enqueue("END");
    }

    static void Main()
    {
        int mainThreadId = Thread.CurrentThread.ManagedThreadId;
        _ = Task.Run(ReceiveLoop);

        bool running = true;
        while (running)
        {
            while (inbox.TryDequeue(out string? line))
            {
                if (line == "END")
                {
                    running = false;
                    break;
                }
                Console.WriteLine($"메인 스레드에서 꺼냄: {line}");
            }
            Thread.Sleep(16);
        }

        Console.WriteLine($"받기 스레드와 메인 스레드가 다른가: {receiveThreadId != mainThreadId}");
    }
}
```

**예상 출력**

```text
메인 스레드에서 꺼냄: CHAT|손님1|안녕
메인 스레드에서 꺼냄: CHAT|손님2|안녕
메인 스레드에서 꺼냄: CHAT|손님3|안녕
받기 스레드와 메인 스레드가 다른가: True
```

**코드 해석**
- `ReceiveLoop`는 `Task.Run`으로 다른 스레드에서 돕니다. `Thread.Sleep(100)`은 C# Chapter 24에서 쓴 "잠시 멈추기"로, 서버에서 줄이 오기를 기다리는 시간을 흉내 냅니다.
- `Main`의 바깥 `while`은 유니티의 프레임 반복, 안쪽 `while (inbox.TryDequeue(...))`는 `Update` 한 번에서 쌓인 줄을 **모두** 꺼내는 부분입니다. 한 프레임 사이에 줄이 여러 개 와도 한꺼번에 처리합니다.
- 넣는 스레드와 꺼내는 스레드가 다르다는 것을 마지막 줄의 `True`로 확인합니다. 출력은 모두 `Main` 쪽, 곧 메인 스레드에서 했습니다.

### 06-5 ChatConnection: 연결, 보내기, 받기

이제 서버와의 연결을 맡는 컴포넌트를 만듭니다. `Assets/Scripts/ChatConnection.cs`입니다. 콘솔 클라이언트의 `Main`과 `ReceiveLoopAsync`에서 화면 출력을 빼고, 06-4의 우편함을 넣은 모양입니다.

```csharp
using System;
using System.Collections.Concurrent;
using System.IO;
using System.Net.Sockets;
using System.Threading.Tasks;
using UnityEngine;

namespace Chat
{
    /// <summary>
    /// 채팅 서버와의 연결. 받기는 다른 스레드에서 하고,
    /// 받은 줄은 우편함(inbox)에 넣어 메인 스레드가 꺼내 가게 한다.
    /// </summary>
    public sealed class ChatConnection : MonoBehaviour
    {
        [SerializeField] string host = "127.0.0.1";
        [SerializeField] int port = 7777;

        TcpClient client;
        StreamWriter writer;
        readonly ConcurrentQueue<string> inbox = new ConcurrentQueue<string>();

        public async Awaitable<bool> ConnectAsync()
        {
            client = new TcpClient();
            try
            {
                await client.ConnectAsync(host, port);
            }
            catch (Exception)
            {
                client.Close();
                client = null;
                return false;
            }

            NetworkStream stream = client.GetStream();
            StreamReader reader = new StreamReader(stream);
            writer = new StreamWriter(stream);
            writer.AutoFlush = true;

            _ = Task.Run(() => ReceiveLoop(reader));
            return true;
        }

        // 다른 스레드에서 돈다. 유니티 기능은 쓰지 않고 우편함에 넣기만 한다.
        void ReceiveLoop(StreamReader reader)
        {
            try
            {
                while (true)
                {
                    string line = reader.ReadLine();
                    if (line == null)
                    {
                        break;
                    }
                    inbox.Enqueue(line);
                }
            }
            catch (IOException)
            {
            }
            catch (ObjectDisposedException)
            {
            }
            inbox.Enqueue("INFO|서버와 연결이 끊어졌습니다.");
        }

        public bool TryReceive(out string line)
        {
            return inbox.TryDequeue(out line);
        }

        public void Send(string message)
        {
            if (writer == null)
            {
                return;
            }
            try
            {
                writer.WriteLine(message);
            }
            catch (IOException)
            {
                inbox.Enqueue("ERROR|보내지 못했습니다. 연결이 끊어졌습니다.");
            }
            catch (ObjectDisposedException)
            {
                inbox.Enqueue("ERROR|보내지 못했습니다. 연결이 끊어졌습니다.");
            }
        }

        void OnDestroy()
        {
            if (client != null)
            {
                client.Close();
            }
        }
    }
}
```

#### 코드 해석

- `async Awaitable<bool> ConnectAsync()`: C# Chapter 33-3의 `Awaitable<T>`로 접속 성공 여부를 돌려줍니다. 안에서 `await`한 `client.ConnectAsync`는 `Task`지만, 유니티는 `await` 뒤를 **메인 스레드로 돌려서** 이어 줍니다. 그래서 접속 뒤의 줄들은 메인 스레드에서 실행됩니다.
- `catch (Exception)`: 서버가 꺼져 있으면 Chapter 02-3의 `SocketException`이, 접속하는 도중 Play를 멈추면 다른 예외가 납니다. 어느 쪽이든 "접속 못 함"이므로 하나로 받아 `false`를 돌려줍니다.
- `_ = Task.Run(() => ReceiveLoop(reader))`: 받기 반복을 다른 스레드에 맡기고 기다리지 않습니다. Chapter 03-3의 `_ =`과 같은 뜻입니다. 다른 스레드라서 동기 `ReadLine()`으로 마음 놓고 기다립니다.
- `ReceiveLoop`: 줄을 받으면 우편함에 넣기만 합니다. 연결이 끝나면 규칙표 모양의 `INFO|` 줄을 하나 넣어, 화면에 "끊어졌다"는 알림이 뜨게 합니다. 이 메서드 안에서는 어떤 유니티 기능도 쓰지 않습니다.
- `TryReceive`: 메인 스레드가 부르는 꺼내기 창구입니다. 우편함 자체는 `private`으로 숨겨 두었습니다.
- `Send`: 메인 스레드에서만 부릅니다. 한 줄 쓰기는 거의 바로 끝나므로 기다리지 않는 동기 `WriteLine`을 씁니다. 실패하면 `ERROR|` 줄을 우편함에 넣어 화면에 알립니다.
- `OnDestroy`: **연결을 닫는 곳**입니다. Play를 멈추면 씬의 오브젝트가 모두 파괴되며 `OnDestroy`가 불립니다. 연결을 닫으면 다른 스레드에서 기다리던 `ReadLine()`이 예외로 깨어나 받기 반복도 끝납니다. 이 줄이 없으면 Play를 멈춘 뒤에도 연결과 받기 스레드가 살아 있어, 서버는 그 사람이 아직 접속해 있다고 여기고 퇴장 알림도 보내지 않습니다.
- 이 파일은 nullable 표시를 켜지 않은 유니티 스크립트라서 콘솔 때와 달리 `string?`가 아니라 `string`으로 씁니다. `ReadLine()`이 `null`을 돌려줄 수 있다는 점은 똑같습니다.

### 06-6 ChatWindow: 입력을 보내고, 받은 줄을 보여 주기

마지막은 화면과 연결을 이어 주는 `Assets/Scripts/ChatWindow.cs`입니다. `ToProtocol`과 `Show`는 Chapter 05-6 콘솔 클라이언트의 두 메서드를 그대로 옮기고, `Console.WriteLine` 자리만 `log.AddLine`으로 바꿨습니다.

```csharp
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace Chat
{
    /// <summary>입력창과 보내기 버튼을 연결하고, 받은 줄을 규칙대로 해석해 목록에 붙인다.</summary>
    public sealed class ChatWindow : MonoBehaviour
    {
        [SerializeField] ChatConnection connection;
        [SerializeField] ChatLog log;
        [SerializeField] TMP_InputField input;
        [SerializeField] Button sendButton;

        static readonly Color ChatColor = Color.white;
        static readonly Color WhisperColor = new Color(0.85f, 0.6f, 1f);
        static readonly Color InfoColor = new Color(0.65f, 0.65f, 0.65f);
        static readonly Color ErrorColor = new Color(1f, 0.45f, 0.45f);

        async Awaitable Start()
        {
            input.onSubmit.AddListener(Submit);
            sendButton.onClick.AddListener(() => Submit(input.text));

            log.AddLine("서버에 접속하는 중...", InfoColor);
            bool connected = await connection.ConnectAsync();
            if (!connected)
            {
                log.AddLine("서버에 접속하지 못했습니다. 서버를 먼저 켰는지 확인하세요.", ErrorColor);
                return;
            }
            input.ActivateInputField();
        }

        void Update()
        {
            while (connection.TryReceive(out string line))
            {
                Show(line);
            }
        }

        void Submit(string text)
        {
            input.text = "";
            input.ActivateInputField();
            if (text == "")
            {
                return;
            }

            string message = ToProtocol(text);
            if (message == null)
            {
                log.AddLine("[안내] 명령을 잘못 썼습니다. 예: /nick 철수, /w 영희 안녕, /list", InfoColor);
                return;
            }
            connection.Send(message);
        }

        static string ToProtocol(string input)
        {
            if (!input.StartsWith("/"))
            {
                return "CHAT|" + input;
            }

            string[] words = input.Split(' ', 2);
            string rest = "";
            if (words.Length > 1)
            {
                rest = words[1];
            }

            switch (words[0])
            {
                case "/nick":
                    return "NICK|" + rest;
                case "/list":
                    return "LIST";
                case "/w":
                    string[] target = rest.Split(' ', 2);
                    if (target.Length < 2)
                    {
                        return null;
                    }
                    return "WHISPER|" + target[0] + "|" + target[1];
                default:
                    return null;
            }
        }

        void Show(string line)
        {
            string[] parts = line.Split('|', 2);
            if (parts.Length < 2)
            {
                log.AddLine(line, ChatColor);
                return;
            }
            string command = parts[0];
            string args = parts[1];

            switch (command)
            {
                case "CHAT":
                    string[] chat = args.Split('|', 2);
                    log.AddLine($"{chat[0]}: {chat[1]}", ChatColor);
                    break;
                case "WHISPER":
                    string[] whisper = args.Split('|', 2);
                    log.AddLine($"[귓속말] {whisper[0]}: {whisper[1]}", WhisperColor);
                    break;
                case "INFO":
                    log.AddLine($"[알림] {args}", InfoColor);
                    break;
                case "LIST":
                    log.AddLine($"[접속자] {args}", InfoColor);
                    break;
                case "ERROR":
                    log.AddLine($"[오류] {args}", ErrorColor);
                    break;
                default:
                    log.AddLine(line, ChatColor);
                    break;
            }
        }
    }
}
```

#### 코드 해석

- `async Awaitable Start()`: C# Chapter 33-3처럼 `Start`에서 접속을 기다립니다. 접속하는 1~2초 동안에도 `Update`는 계속 불려 화면이 굳지 않습니다.
- `input.onSubmit.AddListener(Submit)`: 입력창에서 Enter를 누르면 입력한 글자를 인자로 `Submit`을 부릅니다. 2D 과정 Chapter 31의 `onClick.AddListener`와 같은 생각이고, `onSubmit`은 글자 하나를 넘겨 주는 이벤트라서 `string`을 받는 메서드를 등록합니다.
- `sendButton.onClick.AddListener(() => Submit(input.text))`: 버튼은 글자를 넘겨 주지 않으므로, 람다로 지금 입력창의 글자를 꺼내 `Submit`에 넘깁니다.
- `Submit`의 `input.ActivateInputField()`: Enter를 누르면 입력창에서 커서가 빠집니다. 다시 커서를 넣어 두어 이어서 바로 칠 수 있게 합니다. 실제로 커서가 들어가는 것은 다음 프레임입니다.
- `Update`의 `while (connection.TryReceive(out string line))`: 06-4 콘솔 예제의 안쪽 반복과 같습니다. 이번 프레임까지 쌓인 줄을 모두 꺼내 `Show`합니다. `Update`는 메인 스레드이므로 여기서 부르는 `log.AddLine`은 안전합니다.
- `ToProtocol`은 콘솔 때와 같지만 `/raw`는 뺐습니다. 일부러 규칙을 어기는 실험용 명령은 콘솔 클라이언트에만 둡니다.

### 06-7 연결하고 시험하기

`Chat` 오브젝트에 세 스크립트를 붙이고 칸을 채웁니다.

| 컴포넌트 | 칸 | 넣을 것 |
|---|---|---|
| Chat Connection | Host, Port | `127.0.0.1`, `7777` (기본값 그대로) |
| Chat Log | Scroll Rect | Hierarchy의 `ChatScroll` |
| | Line Prefab | Project의 `MessageLine` 프리팹 |
| | Max Lines | 100 |
| Chat Window | Connection, Log | 같은 `Chat` 오브젝트 (스스로를 끌어 넣는다) |
| | Input | `MessageInput` |
| | Send Button | `SendButton` |

![Chat 오브젝트의 Inspector: 1 Chat Connection의 Host 127.0.0.1과 Port 7777, 2 Chat Log의 Scroll Rect와 Line Prefab, 3 Chat Window의 네 칸이 모두 채워진 모습](./img/06-chat-inspector.png)

시험 순서는 Chapter 04-5와 같습니다. **서버 먼저**입니다.

1. Visual Studio에서 Chapter 05의 `ChatServer`를 새 인스턴스로 시작한다.
2. `ChatConsole`을 하나 시작한다. 이 창이 손님1이 된다.
3. 유니티에서 Play를 누른다. 유니티가 손님2가 된다.
4. 유니티 입력창에 `/nick 유니티`, `안녕하세요`를 차례로 보낸다.
5. 콘솔 창에서 `/w 유니티 콘솔에서 보낸 귓속말`을 보낸다.
6. 유니티에서 `/list`를 보낸 뒤 Play를 멈춘다.

**예상 결과** (유니티 대화 목록)

```text
서버에 접속하는 중...
[알림] 환영합니다. 지금 이름은 손님2입니다.
[알림] 손님2 님이 들어왔습니다.
[알림] 손님2 님이 유니티(으)로 이름을 바꿨습니다.
유니티: 안녕하세요
[귓속말] 손님1: 콘솔에서 보낸 귓속말
[접속자] 손님1,유니티
```

**예상 출력** (콘솔 창의 마지막 줄. Play를 멈춘 직후)

```text
[알림] 유니티 님이 나갔습니다.
```

![채팅 시험 화면: 1 왼쪽 서버 콘솔 창, 2 가운데 ChatConsole 창, 3 오른쪽 유니티 Game 뷰에 흰색 채팅, 보라색 귓속말, 회색 알림이 섞여 쌓인 대화 목록](./img/06-chat-test.png)

Play를 멈추자마자 콘솔 창에 퇴장 알림이 뜨면 06-5의 `OnDestroy`가 제대로 연결을 닫은 것입니다. 거꾸로 서버를 먼저 꺼 보면, 유니티 목록에 `[알림] 서버와 연결이 끊어졌습니다.`가 붙고, 그 뒤에 보내면 `[오류] 보내지 못했습니다. 연결이 끊어졌습니다.`가 붙습니다. 서버를 켜지 않고 Play를 누르면 1~2초 뒤 접속하지 못했다는 빨간 줄이 붙습니다.

| 증상 | 원인 | 고칠 곳 |
|---|---|---|
| 한글이 네모로 보인다 | Default Font Asset이 기본 폰트 | 06-1의 3번 |
| 콘솔에서 친 말이 유니티에 늦게 붙는다 | Run In Background가 꺼져 있다 | 06-1의 Run In Background |
| 받은 줄이 하나도 붙지 않고, Console에 아무것도 뜨지 않거나 `UnityException ... main thread`가 뜬다 | `ReceiveLoop` 안에서 유니티 기능을 불렀다. 예외가 다른 스레드에서 나서 그 스레드만 조용히 끝난다 | 우편함에 넣기만 하고 `Update`에서 꺼낸다 |
| Play를 멈춰도 서버에 퇴장 알림이 없다 | `OnDestroy`에서 연결을 닫지 않았다 | 06-5의 `OnDestroy` |
| 목록이 맨 아래로 내려가지 않는다 | Content Size Fitter가 없거나 Vertical Fit이 Unconstrained | 06-2의 `Content` 표 |

## 연습문제

### 1. /clear 명령으로 목록 비우기

유니티 입력창에서 `/clear`를 보내면 서버에 보내지 않고 대화 목록만 비우게 하세요.

- 입력: 대화가 몇 줄 쌓인 상태에서 `/clear`
- 출력: 대화 목록이 비고, 서버 창에는 아무 줄도 찍히지 않는다
- 조건: `ChatLog`에 `public void Clear()`를 더해 큐에서 하나씩 꺼내 `Destroy`할 것. `ChatWindow.Submit`에서 `ToProtocol`보다 먼저 `/clear`를 검사할 것

<details><summary>정답</summary>

`ChatLog`에 `public void Clear() { while (lines.Count > 0) Destroy(lines.Dequeue().gameObject); }`를 더합니다. `Submit`에서 `if (text == "/clear") { log.Clear(); return; }`를 `ToProtocol` 앞에 둡니다.

</details>

### 2. 접속 전 보내기 막기

접속에 성공하기 전에는 보내기 버튼과 입력창을 누를 수 없게 하세요.

- 입력: 서버를 켜지 않고 Play
- 출력: 버튼이 회색으로 눌리지 않고, 접속 실패 줄만 보인다. 서버를 켜고 다시 Play하면 버튼이 눌린다
- 조건: 2D 과정 Chapter 31의 Interactable을 코드로 쓸 것. `Start` 처음에 `sendButton.interactable = false;`, `input.interactable = false;`, 접속 성공 뒤 둘 다 `true`

<details><summary>정답</summary>

`Start` 첫 줄에서 둘의 `interactable`을 `false`로 두고, `connected`가 `true`가 된 뒤 `true`로 바꿉니다.

</details>

### 3. Show를 직접 부르면 생기는 일

친구가 이 코드를 "더 간단하게" 고친다며 `ChatWindow`의 `Show`를 `public`으로 바꾸고, `ReceiveLoop`의 `inbox.Enqueue(line);`을 `GetComponent<ChatWindow>().Show(line);`으로 바꾸려 합니다. 무슨 일이 생기는지, 왜 지금 구조가 필요한지 두 줄로 설명하세요.

- 입력: 없음
- 출력: 두 줄
- 조건: "메인 스레드"와 "우편함(ConcurrentQueue)"이라는 말을 넣을 것

<details><summary>정답</summary>

`ReceiveLoop`는 `Task.Run`이 맡긴 다른 스레드라서 `GetComponent`나 `Instantiate` 같은 유니티 기능을 부르면 메인 스레드에서만 부를 수 있다는 `UnityException`이 납니다. 그래서 받는 스레드는 우편함(`ConcurrentQueue`)에 넣기만 하고, 메인 스레드의 `Update`가 꺼내 화면에 붙입니다.

정리하면 받기는 다른 스레드, 유니티 기능은 메인 스레드, 둘 사이는 `ConcurrentQueue`입니다. 서버와 같은 규칙표로 보내고 해석하며, `OnDestroy`에서 연결을 닫습니다.

</details>

---

[<< 이전 문서](./05-message-protocol.md) / ...

[상위 문서로 돌아가기](./README.md)
