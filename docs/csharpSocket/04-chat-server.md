# Chapter 04 콘솔 채팅 서버

## 학습 목표
- 접속한 사람마다 보낼 통로를 목록에 모아, 받은 줄을 모두에게 보내는 브로드캐스트를 만들 수 있다.
- 입장·퇴장할 때 모두에게 알림을 보낼 수 있다.
- 클라이언트에서 키보드 입력과 서버 메시지 받기를 동시에 처리할 수 있다.
- 콘솔 창 여러 개로 채팅을 시험하고, 같은 공유기의 다른 컴퓨터에서도 접속할 수 있다.

## 본문

### 04-1 에코에서 채팅으로

에코 서버는 받은 줄을 **보낸 사람에게만** 돌려보냈습니다. 채팅은 받은 줄을 **접속한 모든 사람에게** 보내야 합니다. 철수가 "안녕"이라고 보내면 영희와 민수 창에도 `철수: 안녕`이 떠야 합니다. 이렇게 한 사람이 보낸 것을 모두에게 퍼뜨리는 일을 **브로드캐스트**라고 합니다. 방송국이 한 번 내보낸 방송을 모든 집의 TV가 받는 모습에서 온 말입니다.

브로드캐스트를 하려면, 줄을 받은 `HandleClientAsync`가 **다른 사람들의** `writer`에 쓸 수 있어야 합니다. 그런데 Chapter 03에서 `writer`는 손님마다 `HandleClientAsync` 안의 지역 변수였습니다. 그래서 접속한 사람의 이름과 `writer`를 묶은 작은 클래스를 만들고, Chapter 03-6의 목록에 `TcpClient` 대신 이 객체를 넣습니다. 먼저 아래 클래스를 읽어 두세요. 04-2에서 서버 파일 맨 위에 그대로 넣습니다.

```csharp
class ChatUser
{
    public string Name;
    public StreamWriter Writer;

    public ChatUser(string name, StreamWriter writer)
    {
        Name = name;
        Writer = writer;
    }
}
```

**코드 해석**
- `Name`은 채팅에 표시할 이름입니다. 지금은 서버가 `손님1`, `손님2`처럼 붙여 줍니다. 직접 이름을 정하는 기능은 Chapter 05에서 만듭니다.
- `Writer`는 이 사람에게 보내는 통로입니다. 다른 사람의 `HandleClientAsync`도 목록에서 이 객체를 꺼내 `Writer`에 쓰면 이 사람에게 보낼 수 있습니다.
- C# Chapter 09의 클래스와 생성자 그대로입니다. `Program` 클래스 **바깥**, 같은 파일 위쪽에 둡니다.

### 04-2 받은 줄을 모두에게 보내기

같은 `NetworkStudy` 솔루션에 콘솔 앱 프로젝트 `ChatServer`를 하나 더 만듭니다. Chapter 02-1의 3~4번과 같은 방법입니다.

모두에게 보내는 `Broadcast` 메서드를 만들 때 지켜야 할 것이 두 가지 있습니다. 첫째, 목록을 돌며 쓰는 동안 다른 일꾼이 목록에 넣거나 빼면 안 되므로 `lock`으로 감쌉니다. 둘째, 두 사람이 동시에 말해 `Broadcast`가 동시에 두 번 불리면, 같은 사람의 `Writer`에 두 일꾼이 동시에 쓰게 됩니다. 그러면 두 줄의 글자가 뒤섞이거나 예외가 납니다. 쓰는 일까지 `lock` 안에서 하면 한 번에 한 줄씩만 나갑니다.

그런데 `lock` 블록 안에서는 `await`를 쓸 수 없습니다. 써 보면 `CS1996` 오류가 납니다. lock 문의 본문에서는 `await`를 쓸 수 없다는 오류입니다. 열쇠를 쥔 채로 언제 끝날지 모르는 일을 기다리면 다른 일꾼이 모두 멈추기 때문입니다. 그래서 `Broadcast` 안에서는 `WriteLineAsync` 대신 동기 `WriteLine`을 씁니다. 한 줄 보내기는 운영체제에 넘기기만 하면 되므로 거의 바로 끝납니다.

`ChatServer`의 `Program.cs`를 아래처럼 만듭니다. 맨 위 `ChatUser`는 04-1의 클래스 그대로입니다.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Threading.Tasks;

class ChatUser
{
    public string Name;
    public StreamWriter Writer;

    public ChatUser(string name, StreamWriter writer)
    {
        Name = name;
        Writer = writer;
    }
}

class Program
{
    static int nextId = 1;
    static List<ChatUser> users = new List<ChatUser>();
    static readonly object usersLock = new object();

    static async Task Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("채팅 서버 시작 (포트 7777)");

        while (true)
        {
            TcpClient client = await listener.AcceptTcpClientAsync();
            string name = $"손님{nextId}";
            nextId++;
            _ = HandleClientAsync(client, name);
        }
    }

    static void Broadcast(string message)
    {
        Console.WriteLine(message);
        lock (usersLock)
        {
            foreach (ChatUser user in users)
            {
                try
                {
                    user.Writer.WriteLine(message);
                }
                catch (IOException)
                {
                    // 이미 끊어진 사람입니다. 그 사람의 받기 쪽에서 곧 목록에서 빠집니다.
                }
            }
        }
    }

    static async Task HandleClientAsync(TcpClient client, string name)
    {
        NetworkStream stream = client.GetStream();
        StreamReader reader = new StreamReader(stream);
        StreamWriter writer = new StreamWriter(stream);
        writer.AutoFlush = true;
        ChatUser user = new ChatUser(name, writer);

        lock (usersLock)
        {
            users.Add(user);
        }

        try
        {
            while (true)
            {
                string? line = await reader.ReadLineAsync();
                if (line == null)
                {
                    break;
                }
                Broadcast($"{name}: {line}");
            }
        }
        catch (IOException)
        {
        }
        finally
        {
            lock (usersLock)
            {
                users.Remove(user);
            }
            client.Close();
        }
    }
}
```

Chapter 02-5의 `EchoClient`로 시험해 볼 수 있습니다. `ChatServer`를 시작하고 `EchoClient`를 두 개 띄워, 첫째 창에 `안녕`을 입력해 보세요.

**예상 출력** (서버 창)

```text
채팅 서버 시작 (포트 7777)
손님1: 안녕
```

**코드 해석**
- `Broadcast`는 서버 창에도 한 줄 찍고, 목록의 모든 사람에게 같은 줄을 보냅니다. 보낸 사람 자신도 목록에 있으므로 자기 말도 돌려받습니다.
- `catch (IOException)` 안이 비어 있는 이유: 이미 끊어진 사람의 `Writer`에 쓰면 예외가 납니다. 그 사람의 `HandleClientAsync`가 곧 `finally`에서 목록에서 빼 줄 것이므로, 여기서는 건너뛰고 다음 사람에게 계속 보냅니다. 한 사람 때문에 나머지가 못 받으면 안 됩니다.
- 끊긴 사람을 목록에서 빼는 일과 `client.Close()`는 Chapter 03-6의 `finally`와 같습니다. 목록에서 **먼저 빼고 나서** 닫기 때문에, 닫힌 `Writer`에 쓰는 일이 생기지 않습니다.

`EchoClient`의 둘째 창에는 `손님1: 안녕`이 바로 나타나지 않습니다. `EchoClient`는 한 줄을 보낸 뒤에만 `ReadLine()`으로 한 줄을 읽기 때문입니다. 둘째 창에서 아무 글자나 보내야 그제야 쌓여 있던 `손님1: 안녕`을 읽습니다. 채팅에는 맞지 않는 클라이언트입니다. 04-4에서 채팅용 클라이언트를 따로 만듭니다.

### 04-3 입장·퇴장 알림

누가 들어오고 나갔는지 모두가 알면 좋습니다. 목록에 넣은 직후와 목록에서 뺀 직후에 `Broadcast`를 한 번씩 부르면 됩니다. 채팅과 구분되게 앞에 `[알림]`을 붙입니다. `HandleClientAsync`를 아래처럼 바꿉니다. 바뀐 곳은 `Broadcast` 두 줄입니다.

```csharp
static async Task HandleClientAsync(TcpClient client, string name)
{
    NetworkStream stream = client.GetStream();
    StreamReader reader = new StreamReader(stream);
    StreamWriter writer = new StreamWriter(stream);
    writer.AutoFlush = true;
    ChatUser user = new ChatUser(name, writer);

    lock (usersLock)
    {
        users.Add(user);
    }
    Broadcast($"[알림] {name} 님이 들어왔습니다.");

    try
    {
        while (true)
        {
            string? line = await reader.ReadLineAsync();
            if (line == null)
            {
                break;
            }
            Broadcast($"{name}: {line}");
        }
    }
    catch (IOException)
    {
    }
    finally
    {
        lock (usersLock)
        {
            users.Remove(user);
        }
        client.Close();
        Broadcast($"[알림] {name} 님이 나갔습니다.");
    }
}
```

**코드 해석**
- 입장 알림은 `users.Add` **뒤에** 보냅니다. 그래서 들어온 사람 자신도 자기 입장 알림을 받습니다.
- 퇴장 알림은 `users.Remove` **뒤에** 보냅니다. 나간 사람에게는 보내지 않고, 남은 사람에게만 갑니다.
- 퇴장 알림이 `finally`에 있으므로 빈 줄로 나가든 X로 닫든 똑같이 알림이 갑니다.
- `Broadcast`는 `lock`을 스스로 잡으므로, `lock (usersLock) { ... }` 블록 **밖에서** 부릅니다.

### 04-4 콘솔 클라이언트: 입력과 받기를 동시에

채팅 클라이언트는 **두 가지 일을 동시에** 해야 합니다. 키보드 입력을 기다리는 일과, 서버가 아무 때나 보내는 줄을 기다리는 일입니다. `Console.ReadLine()`은 Enter를 누를 때까지 그 자리에서 멈추므로, 한 흐름 안에서 둘을 차례로 기다리면 한쪽이 막힙니다.

해결은 Chapter 03-3의 서버와 같습니다. 받는 일을 `ReceiveLoopAsync`라는 `async Task` 메서드로 떼어 따로 돌리고, `Main`은 키보드 입력만 맡습니다. 받는 쪽은 `await` 뒤를 스레드 풀 일꾼이 이어 받으므로, `Main`이 `Console.ReadLine()`에서 멈춰 있어도 받은 줄을 바로 찍을 수 있습니다.

같은 솔루션에 콘솔 앱 프로젝트 `ChatConsole`을 만들고 `Program.cs`를 아래처럼 바꿉니다.

```csharp
using System;
using System.IO;
using System.Net.Sockets;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        using (TcpClient client = new TcpClient())
        {
            await client.ConnectAsync("127.0.0.1", 7777);
            NetworkStream stream = client.GetStream();
            StreamReader reader = new StreamReader(stream);
            StreamWriter writer = new StreamWriter(stream);
            writer.AutoFlush = true;
            Console.WriteLine("서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.");

            Task receiving = ReceiveLoopAsync(reader);

            while (true)
            {
                string? input = Console.ReadLine();
                if (input == null || input == "")
                {
                    break;
                }
                await writer.WriteLineAsync(input);
            }

            client.Close();
            await receiving;
        }
        Console.WriteLine("접속을 끝냈습니다.");
    }

    static async Task ReceiveLoopAsync(StreamReader reader)
    {
        try
        {
            while (true)
            {
                string? line = await reader.ReadLineAsync();
                if (line == null)
                {
                    break;
                }
                Console.WriteLine(line);
            }
        }
        catch (IOException)
        {
        }
        catch (ObjectDisposedException)
        {
        }
        Console.WriteLine("[연결이 끊어졌습니다]");
    }
}
```

**코드 해석**
- `Task receiving = ReceiveLoopAsync(reader);`는 받기 반복을 시작만 해 두고 기다리지 않습니다. 여기서는 03-3의 `_ =`과 달리 `Task`를 변수에 담아 두었습니다. 끝날 때 한 번 기다리기 위해서입니다.
- `Main`의 `while`은 키보드 한 줄을 읽어 서버에 보내기만 합니다. 받은 줄을 찍는 일은 `ReceiveLoopAsync`가 합니다.
- 빈 줄로 끝내면 `client.Close()`로 연결을 먼저 닫습니다. 그러면 `ReceiveLoopAsync`에서 기다리던 `ReadLineAsync()`가 예외로 깨어나 반복을 빠져나오고, `ReceiveLoopAsync`는 `[연결이 끊어졌습니다]`를 찍고 끝나고, `await receiving;`이 그 끝을 기다린 뒤 "접속을 끝냈습니다"를 찍습니다. 그래서 빈 줄로 끝낸 창에는 이 두 줄이 차례로 찍힙니다.
- 우리가 닫은 연결을 읽으려 하면 `IOException` 대신 **`ObjectDisposedException`**이 날 수 있습니다. 이미 정리(Dispose)된 객체를 썼다는 예외입니다. 둘 다 "연결이 끝났다"는 뜻이므로 같은 곳으로 보냅니다.
- 서버가 먼저 꺼지면 `ReadLineAsync()`가 `null`이나 `IOException`으로 끝나 `[연결이 끊어졌습니다]`가 찍힙니다. 이때는 빈 줄을 한 번 입력해 프로그램을 끝냅니다.

### 04-5 여러 창으로 시험하기

`ChatServer`를 먼저 시작하고, `ChatConsole`을 새 인스턴스로 **세 번** 시작합니다. 창을 화면에 나란히 놓고, 첫째 창에서 `안녕하세요`, 둘째 창에서 `반가워요`를 보낸 뒤 셋째 창을 X로 닫고, 첫째 창을 빈 줄로 끝내 봅니다.

![콘솔 창 네 개를 바둑판처럼 놓은 모습: 1 서버 창, 2~4 ChatConsole 창 세 개에 같은 대화가 똑같이 찍힌 모습](./img/04-four-windows.png)

**예상 출력** (서버 창)

```text
채팅 서버 시작 (포트 7777)
[알림] 손님1 님이 들어왔습니다.
[알림] 손님2 님이 들어왔습니다.
[알림] 손님3 님이 들어왔습니다.
손님1: 안녕하세요
손님2: 반가워요
[알림] 손님3 님이 나갔습니다.
[알림] 손님1 님이 나갔습니다.
```

**예상 출력** (둘째 창. 손님2 자신)

```text
서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
[알림] 손님2 님이 들어왔습니다.
[알림] 손님3 님이 들어왔습니다.
손님1: 안녕하세요
반가워요
손님2: 반가워요
[알림] 손님3 님이 나갔습니다.
[알림] 손님1 님이 나갔습니다.
```

**코드 해석**
- 둘째 창의 `반가워요` 한 줄은 키보드로 친 글자가 그대로 보이는 것이고, 그 아래 `손님2: 반가워요`는 서버가 돌려준 브로드캐스트입니다.
- 손님2는 손님1보다 늦게 들어왔으므로 손님1의 입장 알림은 받지 못합니다. 서버는 **접속한 그 순간부터** 목록에 넣고 보내기 때문입니다.
- 남의 말이 도착하는 순간 내가 치던 글자 사이에 끼어 찍힐 수 있습니다. 콘솔 창은 입력하는 줄과 출력하는 줄이 같은 화면이라 생기는 일이고, 채팅 기능에는 문제가 없습니다. Chapter 06의 유니티 화면에서는 입력창과 대화 목록이 따로 있어 이 문제가 없습니다.

**다른 컴퓨터에서 접속하기.** 같은 강의실, 같은 공유기에 있는 친구가 내 서버에 들어오게 해 봅시다. 바꿀 곳은 두 군데입니다.

1. 서버의 `IPAddress.Loopback`을 **`IPAddress.Any`**로 바꾼다. Loopback은 이 컴퓨터 안에서 오는 접속만 받고, Any는 이 컴퓨터의 모든 네트워크 장치로 오는 접속을 받는다.
2. 친구의 `ChatConsole`에서 `"127.0.0.1"`을 서버 컴퓨터의 사설 IP로 바꾼다. 서버 컴퓨터에서 Chapter 01-2의 `ipconfig`로 확인한 IPv4 주소다.

```csharp
TcpListener listener = new TcpListener(IPAddress.Any, 7777);
```

```csharp
await client.ConnectAsync("192.168.0.15", 7777);
```

`IPAddress.Any`로 처음 실행하면 **Windows 보안 경고** 창이 뜹니다. Windows 방화벽이 "이 프로그램이 바깥에서 오는 접속을 받으려 한다"고 묻는 것입니다. 방화벽은 허락하지 않은 바깥 접속을 막아 주는 Windows의 보호 기능입니다. **개인 네트워크**에만 체크하고 **허용**을 누릅니다. 공용 네트워크까지 열면 카페 같은 곳에서도 낯선 사람이 접속할 수 있습니다. 실습이 끝나면 다시 `IPAddress.Loopback`으로 돌려 둡니다.

![Windows 보안 경고 창: 1 개인 네트워크 체크 상자(체크), 2 공용 네트워크 체크 상자(해제), 3 액세스 허용 버튼](./img/04-firewall.png)

지금 서버는 모든 줄을 그냥 대화로 처리하므로 이름 바꾸기나 귓속말을 할 수 없습니다. 주고받는 줄에 규칙을 정해 이런 기능을 만드는 일은 Chapter 05에서 다룹니다.

## 연습문제

### 1. 채팅 줄 순서 번호

`Broadcast`가 보내는 채팅 줄 앞에 받은 순서 번호를 붙이세요.

- 입력: 손님1이 `a`, 손님2가 `b`를 보낸다
- 출력: 모든 창에
  ```text
  #1 손님1: a
  #2 손님2: b
  ```
- 조건: 번호를 늘리고 읽는 일은 여러 일꾼이 하므로 `usersLock` 안에서 할 것. 입장과 퇴장 알림에는 번호를 붙이지 않는다

<details><summary>정답</summary>

`static int chatCount = 0;`을 두고 채팅 줄에만 쓰는 `BroadcastChat(string message)`를 따로 만듭니다. 그 안의 `lock (usersLock)`에서 `chatCount++;` 후 `$"#{chatCount} {message}"`를 모두의 `Writer`에 씁니다. `Broadcast` 자체에서 번호를 늘리면 입장과 퇴장 알림에도 번호가 붙으므로, 알림은 기존 `Broadcast`로 보냅니다.

</details>

### 2. 접속자 수 한 명에게 알리기

입장할 때, 들어온 사람 **한 명에게만** `[알림] 지금 접속한 사람은 N명입니다.`를 보내세요.

- 입력: 손님 셋이 차례로 접속
- 출력: 셋째 손님 창에 `[알림] 지금 접속한 사람은 3명입니다.`
- 조건: 그 사람의 `writer`에만 쓸 것. 쓸 때 `usersLock`으로 감쌀 것

<details><summary>정답</summary>

`int count;`를 선언하고 `users.Add(user)`와 같은 `lock`에서 `count = users.Count;`를 담은 뒤, 다음처럼 보냅니다.

```csharp
lock (usersLock)
{
    writer.WriteLine($"[알림] 지금 접속한 사람은 {count}명입니다.");
}
```

</details>

### 3. 보낸 사람 빼고 보내기

서버가 자기 말은 돌려보내지 않게, `Broadcast(string message, ChatUser except)`를 만들어 보낸 사람을 빼고 보내세요.

- 입력: 손님1이 `안녕`을 보낸다
- 출력: 손님1 창에는 `손님1: 안녕`이 나오지 않고, 다른 창에는 나온다
- 조건: `foreach` 안에서 `user == except`이면 `continue`. 입장과 퇴장 알림은 지금처럼 모두에게

<details><summary>정답</summary>

`foreach (ChatUser user in users) { if (user == except) continue; ... }`로 만듭니다. 채팅 줄은 `Broadcast($"{name}: {line}", user)`로 보내고, 알림은 기존 `Broadcast(message)`를 그대로 씁니다.

보내는 통로(`Writer`)를 목록에 모아 `lock` 안에서 동기 `WriteLine`으로 돌립니다. 클라이언트는 받기를 따로 돌려 입력과 받기를 동시에 합니다.

</details>

---

[<< 이전 문서](./03-async-multi-client.md) / [다음 문서 >>](./05-message-protocol.md)

[상위 문서로 돌아가기](./README.md)
