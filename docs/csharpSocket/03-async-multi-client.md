# Chapter 03 async로 여러 접속 받기

## 학습 목표
- 동기 서버가 한 명만 상대하는 이유를 설명하고, `AcceptTcpClientAsync`·`ReadLineAsync`로 기다리는 부분을 비동기로 바꿀 수 있다.
- 접속마다 `Task`를 하나씩 맡겨 여러 클라이언트와 동시에 주고받는 서버를 만들 수 있다.
- 정상 종료(`null`)와 갑작스러운 끊김(`IOException`)을 모두 처리할 수 있다.
- 여러 `Task`가 함께 쓰는 목록을 `lock`으로 지킬 수 있다.

## 본문

### 03-1 기다리는 동안 아무것도 못 하는 서버

Chapter 02의 서버는 A의 다음 줄을 `ReadLine()`에서 기다리는 동안 B를 받지 못했습니다. 식당으로 치면 점원이 한 명뿐인데, 그 점원이 첫 손님 테이블 옆에 서서 "주문하실 때까지 여기서 기다리겠습니다" 하고 꼼짝하지 않는 셈입니다. 두 번째 손님은 문 앞에서 기다려야 합니다.

좋은 점원은 이렇게 합니다. 첫 손님에게 "정하시면 벨을 눌러 주세요"라고 말하고, 그 사이 문으로 가서 다음 손님을 맞습니다. 벨이 울리면 그 테이블로 가서 이어서 주문을 받습니다. 기다리는 일 자체를 맡겨 두고, 끝났다는 알림이 오면 그 자리부터 이어서 하는 방식입니다.

C# Chapter 23에서 이 방식을 **비동기**라고 배웠습니다. `await`는 "이 일이 끝나면 여기부터 이어서 해 줘"라는 표시였습니다. 네트워크 클래스에는 기다리는 메서드마다 이름 끝에 `Async`가 붙은 비동기 짝이 있습니다.

| 동기 (Chapter 02) | 비동기 (이 장) | 기다리는 것 |
|---|---|---|
| `listener.AcceptTcpClient()` | `await listener.AcceptTcpClientAsync()` | 손님이 접속하기 |
| `reader.ReadLine()` | `await reader.ReadLineAsync()` | 한 줄이 도착하기 |
| `writer.WriteLine(...)` | `await writer.WriteLineAsync(...)` | 한 줄을 다 보내기 |
| `client.Connect(...)` | `await client.ConnectAsync(...)` | 서버가 받아 주기 |

### 03-2 await만 붙여서는 아직 한 명

먼저 Chapter 02-5 서버의 기다리는 곳에 `await`만 붙여 봅니다. `Main`이 `await`를 쓰려면 C# Chapter 23처럼 `static async Task Main()`으로 바꾸고, 파일 위에 `using System.Threading.Tasks;`를 더합니다.

`EchoServer`의 `Program.cs`를 아래처럼 바꾸고, Chapter 02-6처럼 클라이언트 A와 B를 띄워 보세요. 클라이언트는 Chapter 02-5의 `EchoClient`를 그대로 씁니다.

```csharp
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Threading.Tasks;

class Program
{
    static async Task Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("에코 서버 시작 (포트 7777)");

        while (true)
        {
            using (TcpClient client = await listener.AcceptTcpClientAsync())
            {
                Console.WriteLine("클라이언트 접속");
                NetworkStream stream = client.GetStream();
                StreamReader reader = new StreamReader(stream);
                StreamWriter writer = new StreamWriter(stream);
                writer.AutoFlush = true;

                while (true)
                {
                    string? line = await reader.ReadLineAsync();
                    if (line == null)
                    {
                        break;
                    }
                    Console.WriteLine($"받음: {line}");
                    await writer.WriteLineAsync($"에코: {line}");
                }
            }
            Console.WriteLine("클라이언트 연결 끊김");
        }
    }
}
```

**예상 출력** (서버 창. A가 `안녕`을 보낸 뒤 B가 `second`를 보냈지만, A가 끝나기 전에는 B를 받지 못합니다)

```text
에코 서버 시작 (포트 7777)
클라이언트 접속
받음: 안녕
클라이언트 연결 끊김
클라이언트 접속
받음: second
```

**코드 해석**
- `await listener.AcceptTcpClientAsync()`는 접속을 기다리는 동안 스레드를 붙잡고 있지 않습니다. 그래도 `Main`의 **다음 줄**은 접속이 온 뒤에야 실행됩니다.
- 안쪽 반복의 `await reader.ReadLineAsync()`도 마찬가지입니다. A의 다음 줄을 기다리는 동안 `Main`은 그 자리에서 이어질 때를 기다릴 뿐, 바깥 반복의 `AcceptTcpClientAsync()`로 가지 못합니다.
- 결과는 Chapter 02와 같습니다. `await`는 "기다리는 동안 다른 일을 **할 수 있게**" 해 줄 뿐, 다른 일을 **만들어 주지는** 않습니다. 할 일을 따로 나눠 줘야 합니다.

### 03-3 접속마다 Task 하나

해결 아이디어는 03-1의 점원과 같습니다. 문 앞에서 손님을 받는 일과, 테이블마다 주문을 받는 일을 **나눕니다.** `Main`은 접속을 받기만 하고, 한 손님과 주고받는 일은 `HandleClientAsync`라는 `async Task` 메서드에 맡깁니다. 그리고 그 메서드를 **기다리지 않고** 바로 다음 손님을 받으러 돌아갑니다.

`HandleClientAsync(client, id)`를 부르면 메서드는 첫 `await`까지 실행한 뒤 `Task`를 돌려주고 빠져나옵니다. 그 `Task`를 `await`하면 03-2처럼 끝날 때까지 기다리게 되므로, **`_ = HandleClientAsync(client, id);`**로 받아서 버립니다. `_`는 "돌려받은 값을 쓰지 않겠다"고 밝히는 자리입니다. 그냥 `HandleClientAsync(client, id);`라고 써도 실행은 되지만, C# Chapter 23에서 본 경고 CS4014 "이 호출이 대기되지 않으므로..."가 나옵니다. `_ =`는 일부러 안 기다린다는 뜻을 분명히 해 그 경고를 없앱니다.

`EchoServer`를 아래로 바꾸고, 클라이언트를 세 개 띄워 번갈아 입력해 보세요.

```csharp
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Threading.Tasks;

class Program
{
    static int nextId = 1;

    static async Task Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("에코 서버 시작 (포트 7777)");

        while (true)
        {
            TcpClient client = await listener.AcceptTcpClientAsync();
            int id = nextId;
            nextId++;
            Console.WriteLine($"[{id}] 접속");
            _ = HandleClientAsync(client, id);
        }
    }

    static async Task HandleClientAsync(TcpClient client, int id)
    {
        using (client)
        {
            NetworkStream stream = client.GetStream();
            StreamReader reader = new StreamReader(stream);
            StreamWriter writer = new StreamWriter(stream);
            writer.AutoFlush = true;

            while (true)
            {
                string? line = await reader.ReadLineAsync();
                if (line == null)
                {
                    break;
                }
                Console.WriteLine($"[{id}] 받음: {line}");
                await writer.WriteLineAsync($"에코: {line}");
            }
        }
        Console.WriteLine($"[{id}] 연결 끊김");
    }
}
```

**예상 출력** (서버 창. 1번이 `안녕`, 2번이 `second`, 3번이 `third`를 보내고, 3번, 2번, 1번 순서로 끝낸 경우)

```text
에코 서버 시작 (포트 7777)
[1] 접속
[1] 받음: 안녕
[2] 접속
[2] 받음: second
[3] 접속
[3] 받음: third
[3] 연결 끊김
[2] 연결 끊김
[1] 연결 끊김
```

**코드 해석**
- `Main`의 반복은 이제 `AcceptTcpClientAsync()`만 기다립니다. 손님이 오면 번호를 붙이고 `HandleClientAsync`에 넘긴 뒤 곧바로 다음 손님을 기다립니다.
- 손님마다 `HandleClientAsync`가 하나씩 실행 중입니다. 각자 자기 `reader`, `writer`, `id`를 가지므로 서로 섞이지 않습니다.
- `using (client) { ... }`는 이미 만들어진 변수를 `using`에 넣는 모양입니다. 블록을 나가면 그 `client`를 닫습니다.
- `nextId`는 `Main` 한 곳에서만 늘리므로 순서가 꼬이지 않습니다. 반면 `HandleClientAsync`들은 C# Chapter 33-1에서 본 것처럼 `await` 뒤를 스레드 풀의 여러 일꾼이 나눠 이어서 실행합니다. 이 점은 03-5에서 문제가 됩니다.

### 03-4 갑자기 끊긴 연결

이 서버를 켜고 클라이언트 하나를 띄워 한 줄 주고받은 뒤, 빈 줄 대신 **클라이언트 창의 X 버튼**으로 닫아 보세요. 서버 창에는 `[1] 받음: ...`까지만 있고 `[1] 연결 끊김`이 **나오지 않습니다.**

정상적으로 끝낼 때는 클라이언트가 "이제 닫겠다"는 신호를 보내고 서버의 `ReadLineAsync()`가 `null`을 받습니다. 그런데 프로그램이 갑자기 꺼지면 운영체제가 연결을 강제로 끊고, 서버의 `ReadLineAsync()`는 `null` 대신 **`IOException`** 예외를 던집니다. 문제는 이 예외를 아무도 받지 않는다는 점입니다. `_ =`로 버린 `Task` 안에서 난 예외는 조용히 사라지고, 그 아래 "연결 끊김" 줄을 건너뜁니다. `using (client)`는 C# Chapter 24에서 본 것처럼 예외가 나도 연결을 닫아 주지만, 서버는 아무것도 출력하지 않으므로 손님이 끊어졌다는 것을 알 수 없습니다. 서버가 꺼지지는 않습니다.

C# Chapter 16의 `try`·`catch`·`finally`로 고칩니다. 주고받는 반복을 `try`에 두고, `catch (IOException)`으로 갑작스러운 끊김을 받고, `finally`에서 연결을 닫습니다. `finally`는 정상으로 끝나든 예외로 끝나든 늘 실행되므로 정리할 일을 두기에 알맞습니다. `HandleClientAsync`만 아래로 바꿔 보세요.

```csharp
static async Task HandleClientAsync(TcpClient client, int id)
{
    try
    {
        NetworkStream stream = client.GetStream();
        StreamReader reader = new StreamReader(stream);
        StreamWriter writer = new StreamWriter(stream);
        writer.AutoFlush = true;

        while (true)
        {
            string? line = await reader.ReadLineAsync();
            if (line == null)
            {
                break;
            }
            Console.WriteLine($"[{id}] 받음: {line}");
            await writer.WriteLineAsync($"에코: {line}");
        }
    }
    catch (IOException)
    {
        Console.WriteLine($"[{id}] 연결이 갑자기 끊어졌습니다.");
    }
    finally
    {
        client.Close();
        Console.WriteLine($"[{id}] 연결 끊김");
    }
}
```

**예상 출력** (서버 창. 1번은 빈 줄로, 2번은 X 버튼으로 닫은 경우)

```text
에코 서버 시작 (포트 7777)
[1] 접속
[1] 받음: hi
[2] 접속
[2] 받음: hello
[2] 연결이 갑자기 끊어졌습니다.
[2] 연결 끊김
[1] 연결 끊김
```

**코드 해석**
- 정상 종료: `ReadLineAsync()`가 `null` → `break` → `finally`에서 닫고 "연결 끊김".
- 갑작스러운 종료: `ReadLineAsync()`가 `IOException`을 던짐 → `catch`에서 안내 → `finally`에서 닫고 "연결 끊김".
- 03-3의 `using (client)`는 지웠습니다. `finally`의 `client.Close()`가 같은 일을 합니다.

| 끊긴 방법 | 서버의 `ReadLineAsync()` | 처리할 곳 |
|---|---|---|
| 상대가 연결을 닫음 (빈 줄로 종료) | `null`을 돌려준다 | `if (line == null) break;` |
| 상대 프로그램이 갑자기 꺼짐 (X 버튼, 강제 종료) | `IOException`을 던진다 | `catch (IOException)` |
| 둘 다 | 끝나고 나면 | `finally`에서 정리 |

### 03-5 여러 일꾼이 한 값을 고칠 때

이제 서버가 "지금 몇 명 접속해 있는지" 알고 싶습니다. 손님마다 따로 도는 `HandleClientAsync`들이 **하나의 목록**에 넣고 빼야 합니다. 그런데 03-3에서 짚었듯 이 메서드들은 여러 스레드에서 **정말로 동시에** 실행될 수 있습니다. 여러 일꾼이 같은 값을 동시에 고치면 어떻게 되는지, 숫자 하나로 먼저 실험해 봅시다.

C# Chapter 33-1의 `Task.Run`은 메서드를 다른 스레드에서 실행합니다. 아래는 일꾼 넷이 같은 `count`를 각각 10만 번씩 1 늘리는 프로그램입니다. 새 콘솔 앱에서 실행해 보세요.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static int count = 0;

    static void AddMany()
    {
        for (int i = 0; i < 100000; i++)
        {
            count++;
        }
    }

    static async Task Main()
    {
        Task t1 = Task.Run(AddMany);
        Task t2 = Task.Run(AddMany);
        Task t3 = Task.Run(AddMany);
        Task t4 = Task.Run(AddMany);
        await Task.WhenAll(t1, t2, t3, t4);

        Console.WriteLine("기대한 값: 400000");
        Console.WriteLine($"실제 값: {count}");
    }
}
```

**예상 출력** (실제 값은 실행할 때마다 다르고, 대부분 400000보다 작습니다)

```text
기대한 값: 400000
실제 값: 162040
```

**코드 해석**
- `Task.Run(AddMany)`는 `AddMany`를 스레드 풀의 일꾼에게 맡깁니다. 메서드 이름만 넘기는 모양은 C# Chapter 25의 델리게이트와 같고, `Task.Run(() => AddMany())`와 같은 뜻입니다. 넷이 동시에 돌고, C# Chapter 30의 `Task.WhenAll`로 모두 끝나기를 기다립니다.
- `count++`는 한 줄이지만 컴퓨터 안에서는 "값을 읽는다 → 1 더한다 → 써 넣는다" 세 걸음입니다. 일꾼 둘이 동시에 `5`를 읽고, 둘 다 `6`을 써 넣으면 두 번 늘렸는데 한 번만 늘어난 셈이 됩니다.

| 순간 | 일꾼 1 | 일꾼 2 | `count` |
|---|---|---|---|
| 1 | 읽음: 5 | | 5 |
| 2 | | 읽음: 5 | 5 |
| 3 | 6을 써 넣음 | | 6 |
| 4 | | 6을 써 넣음 | 6 (7이어야 함) |

해결 아이디어는 **한 번에 한 일꾼만** 그 값을 고치게 하는 것입니다. 열쇠가 하나뿐인 방을 떠올리면 됩니다. 열쇠를 가진 일꾼만 방에 들어가 값을 고치고, 나머지는 문 앞에서 기다렸다가 열쇠를 넘겨받습니다. C#에서는 **`lock (열쇠) { ... }`**가 이 방입니다. 열쇠로는 아무 객체나 쓸 수 있는데, 이 용도만을 위한 객체를 하나 만들어 둡니다. C# Chapter 15의 `readonly`를 붙여 다른 객체로 바뀌지 않게 합니다.

`AddMany`의 `count++`를 `lock`으로 감싸고 열쇠 필드를 하나 더해 다시 실행해 보세요.

```csharp
using System;
using System.Threading.Tasks;

class Program
{
    static int count = 0;
    static readonly object countLock = new object();

    static void AddMany()
    {
        for (int i = 0; i < 100000; i++)
        {
            lock (countLock)
            {
                count++;
            }
        }
    }

    static async Task Main()
    {
        Task t1 = Task.Run(AddMany);
        Task t2 = Task.Run(AddMany);
        Task t3 = Task.Run(AddMany);
        Task t4 = Task.Run(AddMany);
        await Task.WhenAll(t1, t2, t3, t4);

        Console.WriteLine("기대한 값: 400000");
        Console.WriteLine($"실제 값: {count}");
    }
}
```

**예상 출력** (몇 번을 실행해도 같습니다)

```text
기대한 값: 400000
실제 값: 400000
```

**코드 해석**
- `static readonly object countLock = new object();`는 열쇠로만 쓰는 객체입니다. 안에 든 값은 없고, "이 열쇠를 누가 쥐고 있나"만 의미가 있습니다.
- `lock (countLock) { count++; }`에 들어가려는 일꾼은 열쇠가 비어 있을 때까지 기다립니다. 블록을 나가면 열쇠를 돌려놓습니다.
- 같은 값을 지키는 모든 곳에서 **같은 열쇠**를 써야 합니다. 어떤 곳은 `lock` 없이 고치면 그 틈으로 다시 망가집니다.

### 03-6 접속자 목록을 lock으로 지키기

같은 생각을 서버에 씁니다. C# Chapter 20의 `List<TcpClient>`로 접속한 손님을 모아 둡니다. 접속하면 `Add`로 넣고, 끊기면 **`Remove(값)`**으로 뺍니다. `Remove`는 목록에서 그 값을 찾아 하나 지우는 메서드입니다. `List`도 여러 일꾼이 동시에 넣고 빼면 03-5의 숫자처럼 망가질 수 있으므로, 넣고 빼고 세는 곳을 모두 같은 열쇠로 감쌉니다.

03-4의 서버에 필드 두 개를 더하고, 접속할 때와 끊길 때를 아래처럼 바꿉니다. 파일 위에 `using System.Collections.Generic;`도 더합니다.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Threading.Tasks;

class Program
{
    static int nextId = 1;
    static List<TcpClient> clients = new List<TcpClient>();
    static readonly object clientsLock = new object();

    static async Task Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("에코 서버 시작 (포트 7777)");

        while (true)
        {
            TcpClient client = await listener.AcceptTcpClientAsync();
            int id = nextId;
            nextId++;

            int count;
            lock (clientsLock)
            {
                clients.Add(client);
                count = clients.Count;
            }
            Console.WriteLine($"[{id}] 접속 (현재 {count}명)");
            _ = HandleClientAsync(client, id);
        }
    }

    static async Task HandleClientAsync(TcpClient client, int id)
    {
        try
        {
            NetworkStream stream = client.GetStream();
            StreamReader reader = new StreamReader(stream);
            StreamWriter writer = new StreamWriter(stream);
            writer.AutoFlush = true;

            while (true)
            {
                string? line = await reader.ReadLineAsync();
                if (line == null)
                {
                    break;
                }
                Console.WriteLine($"[{id}] 받음: {line}");
                await writer.WriteLineAsync($"에코: {line}");
            }
        }
        catch (IOException)
        {
            Console.WriteLine($"[{id}] 연결이 갑자기 끊어졌습니다.");
        }
        finally
        {
            int count;
            lock (clientsLock)
            {
                clients.Remove(client);
                count = clients.Count;
            }
            client.Close();
            Console.WriteLine($"[{id}] 연결 끊김 (현재 {count}명)");
        }
    }
}
```

클라이언트 세 개를 띄워 하나씩 보내 보고, 하나는 빈 줄로, 하나는 X 버튼으로, 하나는 다시 빈 줄로 끝내 보세요.

**예상 출력** (서버 창)

```text
에코 서버 시작 (포트 7777)
[1] 접속 (현재 1명)
[1] 받음: hi
[2] 접속 (현재 2명)
[2] 받음: hello
[3] 접속 (현재 3명)
[3] 받음: second
[3] 연결 끊김 (현재 2명)
[2] 연결이 갑자기 끊어졌습니다.
[2] 연결 끊김 (현재 1명)
[1] 연결 끊김 (현재 0명)
```

**코드 해석**
- `Add`와 `Count` 읽기를 한 `lock` 안에 두었습니다. 넣은 직후 다른 일꾼이 끼어들어 수를 바꾸기 전에 그때의 수를 `count`에 담아 둡니다.
- `Console.WriteLine`은 `lock` 밖에 두었습니다. 열쇠는 **꼭 필요한 동안만** 쥐고 빨리 돌려줘야 다른 일꾼이 오래 기다리지 않습니다.
- `finally`의 `Remove`는 정상 종료와 갑작스러운 종료 모두에서 실행됩니다. 03-4에서 `finally`를 만들어 둔 덕분에, 어떻게 끊기든 목록에서 빠집니다.
- 지금 목록은 "몇 명인지" 세는 데만 씁니다. 받은 말을 이 목록의 모두에게 전하는 채팅 서버는 Chapter 04에서 만듭니다.

## 연습문제

### 1. 손님 번호 붙여 돌려주기

03-3 서버를 고쳐, `에코: ` 대신 그 손님의 번호를 `[번호]` 모양으로 앞에 붙여 돌려주게 하세요.

- 입력: 2번 클라이언트가 `hi`를 보낸다
- 출력: 2번 클라이언트 창에 `[2] hi`
- 조건: `HandleClientAsync`의 `WriteLineAsync` 한 줄만 고칠 것

<details><summary>정답</summary>

```csharp
await writer.WriteLineAsync($"[{id}] {line}");
```

</details>

### 2. lock 유무 결과 비교

03-5의 lock 없는 프로그램을 세 번 실행해 실제 값을 적고, `lock`을 넣은 프로그램을 세 번 실행해 실제 값을 적으세요. 그리고 차이가 나는 이유를 한 줄로 쓰세요.

- 입력: 없음
- 출력: 여섯 개의 숫자와 이유 한 줄
- 조건: 이유에 "읽기 → 더하기 → 쓰기"가 겹친다는 내용을 넣을 것

<details><summary>정답</summary>

lock 없음은 매번 값이 다르고 400000보다 작습니다. lock 있음은 늘 400000입니다. 여러 일꾼의 "읽기 → 더하기 → 쓰기"가 겹치면 한쪽이 쓴 값을 다른 쪽이 덮어쓰기 때문입니다.

</details>

### 3. 전체 줄 수 세기

03-6 서버에 지금까지 받은 줄의 **총 개수**를 세는 `static int totalLines`를 더하고, 줄을 받을 때마다 `[전체 N줄]`을 함께 출력하세요.

- 입력: 클라이언트 둘이 번갈아 `a`, `b`, `c`를 보낸다
- 출력: 서버 창 예
  ```text
  [1] 받음: a [전체 1줄]
  [2] 받음: b [전체 2줄]
  [1] 받음: c [전체 3줄]
  ```
- 조건: 여러 `HandleClientAsync`가 함께 고치는 값이므로 `lock`으로 지킬 것. 열쇠는 `clientsLock`을 써도 되고 새로 만들어도 된다

<details><summary>정답</summary>

```csharp
int total;
lock (clientsLock)
{
    totalLines++;
    total = totalLines;
}
Console.WriteLine($"[{id}] 받음: {line} [전체 {total}줄]");
```

공통으로 지킬 점은 다음과 같습니다. `Main`은 받기만 하고 손님마다 `_ = HandleClientAsync(...)`로 넘깁니다. 끊김은 `null`과 `IOException` 둘 다 처리합니다. 함께 쓰는 값은 같은 열쇠의 `lock`으로 지킵니다.

</details>

---

[<< 이전 문서](./02-tcp-echo.md) / [다음 문서 >>](./04-chat-server.md)

[상위 문서로 돌아가기](./README.md)
