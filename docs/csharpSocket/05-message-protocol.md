# Chapter 05 메시지 규칙 정하기

## 학습 목표
- 주고받는 줄에 규칙(프로토콜)이 필요한 이유를 설명하고, `명령|인자` 형식의 규칙표를 만들 수 있다.
- 서버에서 받은 줄을 `Split`으로 명령과 인자로 나눠 닉네임 등록, 귓속말, 목록 요청을 처리할 수 있다.
- 규칙에 맞지 않는 메시지가 와도 서버가 멈추지 않고 `ERROR`로 답하게 만들 수 있다.
- TCP에서 줄바꿈이 메시지 경계 역할을 한다는 것을 실행으로 확인할 수 있다.

## 본문

### 05-1 규칙이 필요한 이유

Chapter 04의 서버는 받은 줄을 **전부** 대화로 여겼습니다. 이제 기능을 더하고 싶습니다. 이름을 `철수`로 바꾸고, 영희에게만 귓속말을 하고, 누가 접속해 있는지 보고 싶습니다. 그런데 손님이 `이름 철수`라고 보냈을 때, 서버는 이것이 "이름을 바꿔 달라"는 부탁인지 그냥 "이름 철수"라는 대화인지 알 수 없습니다.

무전기로 일하는 사람들은 이 문제를 **말하는 순서를 정해서** 풉니다. "보내는 사람, 받는 사람, 용건" 순서로 말하기로 미리 약속해 두면, 듣는 쪽은 첫 단어만 듣고도 무슨 말인지 압니다. 서버와 클라이언트도 똑같이, 줄의 **맨 앞에 무슨 일인지 적고** 그 뒤에 필요한 값을 적기로 약속합니다.

이렇게 두 프로그램이 주고받는 데이터의 모양과 뜻을 미리 정해 둔 약속을 **프로토콜**이라고 합니다. Chapter 01의 TCP와 UDP도, 유니티 데이터베이스 과정의 HTTP도 이름 끝의 P가 Protocol입니다. 이번에는 우리 채팅에만 쓰는 작은 프로토콜을 직접 정합니다. 서버와 클라이언트를 만드는 사람이 달라도, 이 규칙만 지키면 서로 대화할 수 있습니다. Chapter 06에서 유니티로 만드는 클라이언트도 이 규칙 하나만 보고 만듭니다.

### 05-2 `명령|인자` 규칙표

한 줄은 **`명령|인자`** 모양으로 씁니다. 맨 앞이 명령 이름이고, 세로선 `|` 뒤가 그 명령에 필요한 값입니다. 값이 둘이면 `|`로 한 번 더 나눕니다. 세로선은 키보드의 `\` 키를 Shift와 함께 누르면 나옵니다. 평소 대화에 잘 안 쓰는 글자라서 칸을 나누는 표시로 골랐습니다.

**클라이언트 → 서버**

| 줄 | 뜻 | 예 |
|---|---|---|
| `CHAT|내용` | 모두에게 말한다 | `CHAT|안녕하세요` |
| `NICK|새이름` | 내 이름을 바꾼다 | `NICK|철수` |
| `WHISPER|받는사람|내용` | 한 사람에게만 말한다 | `WHISPER|영희|내일 보자` |
| `LIST` | 접속한 사람 목록을 달라 | `LIST` |

**서버 → 클라이언트**

| 줄 | 뜻 | 예 |
|---|---|---|
| `CHAT|보낸사람|내용` | 누군가 모두에게 말했다 | `CHAT|철수|안녕하세요` |
| `WHISPER|보낸사람|내용` | 누군가 나에게만 말했다 | `WHISPER|철수|내일 보자` |
| `INFO|알림 문장` | 입장, 퇴장, 이름 변경 같은 알림 | `INFO|영희 님이 들어왔습니다.` |
| `LIST|이름,이름,...` | 접속자 목록. 이름은 쉼표로 구분 | `LIST|철수,영희` |
| `ERROR|이유` | 요청이 잘못되었다 | `ERROR|이미 쓰는 이름입니다.` |

사람이 매번 `CHAT|`이나 `WHISPER|`를 칠 필요는 없습니다. 사람은 `/nick 철수`, `/w 영희 내일 보자`, `/list`처럼 익숙한 명령어를 치고, **클라이언트가** 이것을 규칙표의 줄로 바꿔 보냅니다. 받은 줄도 클라이언트가 `[귓속말] 철수: 내일 보자`처럼 읽기 좋게 바꿔 보여 줍니다. 규칙표는 프로그램끼리의 말이고, 사람이 보는 모양은 클라이언트가 정합니다.

| 사람이 치는 것 | 클라이언트가 보내는 줄 |
|---|---|
| `안녕하세요` | `CHAT|안녕하세요` |
| `/nick 철수` | `NICK|철수` |
| `/w 영희 내일 보자` | `WHISPER|영희|내일 보자` |
| `/list` | `LIST` |

한 가지 눈여겨볼 점이 있습니다. 서버가 보내는 `CHAT` 줄에는 보낸 사람 이름이 들어가지만, 클라이언트가 보내는 `CHAT` 줄에는 이름이 없습니다. 이름은 **서버가** 그 연결이 누구인지 보고 붙입니다. 클라이언트가 이름을 적어 보내게 하면 누구나 남의 이름을 사칭할 수 있기 때문입니다. 이 생각은 유니티 멀티플레이 과정 Chapter 01에서 다시 다룹니다.

### 05-3 한 줄을 명령과 인자로 나누기

받은 줄을 나누는 데는 문자열의 **`Split`** 메서드를 씁니다. C# Chapter 07-15에서 `"10 20 30".Split(' ')`처럼 공백으로 나눌 때 쓴 메서드입니다. `line.Split('|', 2)`는 `line`을 `|` 자리에서 잘라 문자열 배열로 돌려주는데, 둘째 인자 `2`는 "**많아야 두 조각**까지만 나눠라"는 뜻입니다. 첫 `|`에서 한 번만 자르고, 나머지는 `|`가 더 있어도 한 조각으로 남깁니다. 작은따옴표 `'|'`는 글자 하나(`char`)를 뜻합니다.

| `line` | `line.Split('|', 2)` 결과 |
|---|---|
| `"CHAT|안녕"` | `"CHAT"`, `"안녕"` |
| `"CHAT|a|b"` | `"CHAT"`, `"a|b"` (내용 속 `|`가 지켜진다) |
| `"WHISPER|영희|내일 보자"` | `"WHISPER"`, `"영희|내일 보자"` |
| `"LIST"` | `"LIST"` 하나뿐 (배열 길이 1) |

조각 수를 정하지 않으면 대화 내용 속 `|`에서도 잘려 내용이 깨집니다. 그래서 먼저 **명령과 나머지** 둘로만 나누고, 나머지를 더 나눠야 하는 명령만 그 안에서 한 번 더 나눕니다.

같은 솔루션의 `ChatServer`를 고칩니다. Chapter 04의 서버에서 바뀌는 곳은 세 군데입니다. 받은 줄을 바로 `Broadcast`하지 않고 `HandleLine`에 넘기고, 한 사람에게만 보내는 `SendTo`를 더하고, 알림을 규칙표의 `INFO|` 모양으로 바꿉니다. `ChatServer`의 `Program.cs` 전체를 아래로 바꿉니다. `NICK`, `WHISPER`, `LIST`를 처리하는 세 메서드는 05-4, 05-5에서 만들므로, 지금은 `switch`의 세 `case`를 주석으로 막아 두었습니다. 그 장에서 메서드를 더하며 주석을 풉니다.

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

    static void SendTo(ChatUser user, string message)
    {
        lock (usersLock)
        {
            try
            {
                user.Writer.WriteLine(message);
            }
            catch (IOException)
            {
            }
        }
    }

    static void Broadcast(string message)
    {
        Console.WriteLine($"모두에게: {message}");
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
        SendTo(user, $"INFO|환영합니다. 지금 이름은 {name}입니다.");
        Broadcast($"INFO|{name} 님이 들어왔습니다.");

        try
        {
            while (true)
            {
                string? line = await reader.ReadLineAsync();
                if (line == null)
                {
                    break;
                }
                Console.WriteLine($"받음 {user.Name}: {line}");
                HandleLine(user, line);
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
            Broadcast($"INFO|{user.Name} 님이 나갔습니다.");
        }
    }

    static void HandleLine(ChatUser user, string line)
    {
        string[] parts = line.Split('|', 2);
        string command = parts[0];
        string args = "";
        if (parts.Length > 1)
        {
            args = parts[1];
        }

        switch (command)
        {
            case "CHAT":
                if (args == "")
                {
                    SendTo(user, "ERROR|보낼 내용이 없습니다.");
                    return;
                }
                Broadcast($"CHAT|{user.Name}|{args}");
                break;
            // case "NICK":
            //     ChangeName(user, args);
            //     break;
            // case "WHISPER":
            //     Whisper(user, args);
            //     break;
            // case "LIST":
            //     SendList(user);
            //     break;
            default:
                SendTo(user, $"ERROR|알 수 없는 명령입니다: {command}");
                break;
        }
    }
}
```

Chapter 02의 `EchoClient`로 서버에 접속해 규칙대로 직접 쳐 볼 수 있습니다. `CHAT|안녕`, `HELLO`를 차례로 보내 보세요. `EchoClient`는 보낸 뒤 한 줄만 읽으므로, 답이 한 줄씩 늦게 보입니다.

**예상 출력** (`EchoClient` 창)

```text
서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
> CHAT|안녕
INFO|환영합니다. 지금 이름은 손님1입니다.
> HELLO
INFO|손님1 님이 들어왔습니다.
```

`CHAT|안녕`을 보낸 뒤 읽은 줄은 접속하자마자 받아 둔 환영 인사이고, `HELLO`를 보낸 뒤 읽은 줄은 입장 알림입니다. `CHAT|손님1|안녕`과 `ERROR|알 수 없는 명령입니다: HELLO`는 아직 읽지 않은 채 쌓여 있다가, 한 줄씩 더 보낼 때마다 차례로 나옵니다. 05-6에서 받은 줄을 바로 보여 주는 클라이언트로 바꿉니다.

**예상 출력** (서버 창)

```text
채팅 서버 시작 (포트 7777)
모두에게: INFO|손님1 님이 들어왔습니다.
받음 손님1: CHAT|안녕
모두에게: CHAT|손님1|안녕
받음 손님1: HELLO
```

**코드 해석**
- `parts.Length > 1`일 때만 `args`를 채웁니다. `LIST`처럼 `|`가 없는 줄은 조각이 하나뿐이라 `parts[1]`을 읽으면 C# Chapter 07의 범위 밖 예외가 납니다.
- `switch (command)`는 C# Chapter 05의 `switch`로 명령 이름마다 다른 일을 합니다. 규칙표에 없는 명령은 `default`로 가서 `ERROR` 줄을 보낸 사람에게만 보냅니다.
- `SendTo`도 `Broadcast`처럼 `usersLock` 안에서 씁니다. 같은 사람의 `Writer`에 `SendTo`와 `Broadcast`가 동시에 쓰지 않게 **같은 열쇠**를 씁니다.
- `Console.WriteLine($"받음 {user.Name}: {line}")`은 공부용으로 받은 줄을 그대로 찍습니다. 규칙대로 오가는지 서버 창에서 바로 보입니다.
- 퇴장 알림은 `name`이 아니라 `user.Name`을 씁니다. 05-4에서 이름을 바꿀 수 있게 되기 때문입니다.

### 05-4 /nick 닉네임 등록

`NICK|새이름`을 받으면 이름을 바꿉니다. 아무 이름이나 받아 주면 안 됩니다. 빈 이름, 너무 긴 이름, 그리고 **규칙에 쓰는 글자**가 든 이름은 거절합니다. 이름에 `|`가 있으면 `CHAT|철|수|안녕`처럼 칸이 어긋나고, `,`가 있으면 `LIST`의 구분이 깨지고, 공백이 있으면 `/w 이름 내용`에서 이름이 어디서 끝나는지 모릅니다. 문자열에 어떤 글자가 들어 있는지는 C# Chapter 03-13의 **`Contains`**로 검사합니다. 그때는 `Contains("바보")`처럼 문자열을 넣었고, `Contains('|')`처럼 `char` 글자 하나를 넣어도 됩니다. 들어 있으면 `true`입니다.

이미 다른 사람이 쓰는 이름도 거절합니다. 이때 "목록을 돌며 같은 이름이 있나 보기"와 "이름 바꾸기"를 **한 `lock` 안에서** 해야 합니다. 둘을 따로 하면, 두 사람이 동시에 `철수`를 신청했을 때 둘 다 "아직 없다"를 보고 둘 다 `철수`가 될 수 있습니다. Chapter 03-5의 `count++`와 같은 문제입니다.

`Program` 클래스 안, `HandleLine` 아래에 `ChangeName`을 더하고 `switch`의 `case "NICK":` 세 줄의 `//`를 지워 주석을 풉니다.

```csharp
static void ChangeName(ChatUser user, string newName)
{
    if (newName == "" || newName.Length > 10)
    {
        SendTo(user, "ERROR|이름은 1~10글자여야 합니다.");
        return;
    }
    if (newName.Contains('|') || newName.Contains(',') || newName.Contains(' '))
    {
        SendTo(user, "ERROR|이름에는 세로선, 쉼표, 공백을 쓸 수 없습니다.");
        return;
    }

    string oldName = user.Name;
    bool taken = false;
    lock (usersLock)
    {
        foreach (ChatUser other in users)
        {
            if (other.Name == newName)
            {
                taken = true;
            }
        }
        if (!taken)
        {
            user.Name = newName;
        }
    }

    if (taken)
    {
        SendTo(user, $"ERROR|{newName}은(는) 이미 쓰는 이름입니다.");
        return;
    }
    Broadcast($"INFO|{oldName} 님이 {newName}(으)로 이름을 바꿨습니다.");
}
```

**코드 해석**
- `newName.Length`는 글자 수입니다. 한글 한 글자도 1로 셉니다.
- 오류 문장에 `|`를 직접 쓰지 않고 "세로선"이라고 적었습니다. 오류 문장 안의 `|`도 받는 쪽에서 칸 나누기로 오해될 수 있기 때문입니다. 실제로 이 문장을 `ERROR|이름에 | , 공백은...`으로 써 보면, 05-6의 클라이언트가 `[오류] 이름에 `까지만 보여 주는 실수를 하게 됩니다.
- `SendTo`와 `Broadcast`는 `lock` 블록이 끝난 **뒤에** 부릅니다. 두 메서드가 스스로 같은 열쇠를 잡습니다.

### 05-5 /w 귓속말과 /list 목록

`WHISPER|받는사람|내용`은 인자를 한 번 더 나눠야 합니다. `args.Split('|', 2)`로 받는 사람과 내용을 나누고, 목록에서 그 이름의 사람을 찾아 **그 사람에게만** `SendTo`합니다. 찾는 일은 `FindUser`로 떼어 둡니다. 없으면 `null`을 돌려주므로 반환 타입을 C# Chapter 26의 `ChatUser?`로 씁니다.

`LIST`는 접속한 사람 이름을 모아 한 줄로 만듭니다. C# Chapter 07-15의 **`string.Join(",", names)`**는 목록의 문자열들을 첫 인자 `","`를 사이에 끼워 하나로 이어 붙입니다. `철수`, `영희`가 들어 있으면 `"철수,영희"`가 됩니다. `Split`의 반대입니다.

`ChangeName` 아래에 세 메서드를 더하고, `switch`의 남은 두 `case` 주석을 풉니다.

```csharp
static ChatUser? FindUser(string name)
{
    lock (usersLock)
    {
        foreach (ChatUser other in users)
        {
            if (other.Name == name)
            {
                return other;
            }
        }
    }
    return null;
}

static void Whisper(ChatUser from, string args)
{
    string[] parts = args.Split('|', 2);
    if (parts.Length < 2 || parts[1] == "")
    {
        SendTo(from, "ERROR|귓속말은 WHISPER|받는사람|내용 형식입니다.");
        return;
    }

    string targetName = parts[0];
    string text = parts[1];
    ChatUser? target = FindUser(targetName);
    if (target == null)
    {
        SendTo(from, $"ERROR|{targetName} 님은 접속해 있지 않습니다.");
        return;
    }

    SendTo(target, $"WHISPER|{from.Name}|{text}");
    SendTo(from, $"INFO|{targetName} 님에게 귓속말: {text}");
}

static void SendList(ChatUser user)
{
    List<string> names = new List<string>();
    lock (usersLock)
    {
        foreach (ChatUser other in users)
        {
            names.Add(other.Name);
        }
    }
    SendTo(user, "LIST|" + string.Join(",", names));
}
```

**코드 해석**
- `FindUser`의 `return other;`는 `lock` 블록 안에서 메서드를 끝내도 열쇠를 제대로 돌려놓습니다. `lock`은 어떤 방법으로 블록을 나가든 열쇠를 풉니다.
- 귓속말은 받는 사람에게 `WHISPER|`로, 보낸 사람에게는 "보냈다"는 확인을 `INFO|`로 보냅니다. 서버 창에는 `모두에게:` 줄이 찍히지 않습니다. `Broadcast`를 쓰지 않았기 때문입니다.
- `SendList`는 이름을 `lock` 안에서 새 `List<string>`에 옮겨 담고, 이어 붙여 보내는 일은 `lock` 밖에서 합니다. 열쇠는 짧게 쥡니다.
- 서버가 오류 문장에 `WHISPER|받는사람|내용`처럼 `|`를 넣었습니다. `ERROR` 뒤 칸은 하나뿐이라, 받는 쪽이 05-6처럼 **두 조각까지만** 나누면 문장이 깨지지 않습니다.

### 05-6 클라이언트: 명령어를 규칙으로, 받은 줄을 보기 좋게

`ChatConsole`이 두 가지 일을 더 합니다. 사람이 친 줄을 규칙표의 줄로 바꾸는 `ToProtocol`과, 받은 줄을 읽기 좋게 바꾸는 `Show`입니다. 사람이 친 줄이 명령어인지는 **`StartsWith("/")`**로 봅니다. 문자열이 괄호 안의 글자로 시작하면 `true`입니다.

`/w 영희 내일 보자`는 공백으로 나눕니다. `Split(' ', 2)`로 첫 단어 `/w`와 나머지 `영희 내일 보자`로 나누고, 나머지를 다시 `Split(' ', 2)`로 받는 사람 `영희`와 내용 `내일 보자`로 나눕니다. 내용 속 공백은 지켜집니다. 잘못 친 명령어는 `null`을 돌려주어 보내지 않습니다. 그리고 05-7에서 일부러 규칙을 어겨 보려고, 뒤에 쓴 글자를 **그대로** 보내는 `/raw` 명령을 하나 더 둡니다.

`ChatConsole`의 `Program.cs` 전체를 아래로 바꿉니다. Chapter 04-4와 비교해 `Main`의 보내기 부분, `ToProtocol`, `Show`, 그리고 `ReceiveLoopAsync`의 `Show(line);` 한 줄이 바뀌었습니다.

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
            Console.WriteLine("명령: /nick 이름, /w 이름 내용, /list");

            Task receiving = ReceiveLoopAsync(reader);

            while (true)
            {
                string? input = Console.ReadLine();
                if (input == null || input == "")
                {
                    break;
                }

                string? message = ToProtocol(input);
                if (message == null)
                {
                    Console.WriteLine("[안내] 명령을 잘못 썼습니다. 예: /nick 철수, /w 영희 안녕, /list");
                    continue;
                }
                await writer.WriteLineAsync(message);
            }

            client.Close();
            await receiving;
        }
        Console.WriteLine("접속을 끝냈습니다.");
    }

    static string? ToProtocol(string input)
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
            case "/raw":
                return rest;
            default:
                return null;
        }
    }

    static void Show(string line)
    {
        string[] parts = line.Split('|', 2);
        if (parts.Length < 2)
        {
            Console.WriteLine(line);
            return;
        }
        string command = parts[0];
        string args = parts[1];

        switch (command)
        {
            case "CHAT":
                string[] chat = args.Split('|', 2);
                Console.WriteLine($"{chat[0]}: {chat[1]}");
                break;
            case "WHISPER":
                string[] whisper = args.Split('|', 2);
                Console.WriteLine($"[귓속말] {whisper[0]}: {whisper[1]}");
                break;
            case "INFO":
                Console.WriteLine($"[알림] {args}");
                break;
            case "LIST":
                Console.WriteLine($"[접속자] {args}");
                break;
            case "ERROR":
                Console.WriteLine($"[오류] {args}");
                break;
            default:
                Console.WriteLine(line);
                break;
        }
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
                Show(line);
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

서버를 시작하고 `ChatConsole`을 두 개 띄웁니다. 첫째 창에서 `/nick 철수`, `안녕하세요`를 보내고, 둘째 창에서 `반가워요`를 보낸 뒤, 첫째 창에서 `/list`, `/w 손님2 비밀이야`를 보내 보세요.

**예상 출력** (첫째 창. 직접 친 줄은 빼고 받은 줄만 적었습니다)

```text
서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
명령: /nick 이름, /w 이름 내용, /list
[알림] 환영합니다. 지금 이름은 손님1입니다.
[알림] 손님1 님이 들어왔습니다.
[알림] 손님2 님이 들어왔습니다.
[알림] 손님1 님이 철수(으)로 이름을 바꿨습니다.
철수: 안녕하세요
손님2: 반가워요
[접속자] 철수,손님2
[알림] 손님2 님에게 귓속말: 비밀이야
```

**예상 출력** (둘째 창의 마지막 줄)

```text
[귓속말] 철수: 비밀이야
```

**코드 해석**
- `ToProtocol`의 `case "/w":`는 이름과 내용이 둘 다 있어야 합니다. `/w 영희`처럼 내용이 없으면 `null`을 돌려 `[안내]`를 찍고 `continue`로 보내지 않습니다.
- `Show`는 서버의 `HandleLine`과 같은 순서로 나눕니다. 먼저 명령과 나머지 둘로, `CHAT`과 `WHISPER`만 나머지를 다시 이름과 내용 둘로. 그래서 `INFO`나 `ERROR` 문장 속 `|`, 대화 내용 속 `|`가 깨지지 않습니다.
- `Show`의 `default`는 규칙표에 없는 줄을 그대로 찍습니다. 서버를 고쳐 새 명령을 더해도 클라이언트가 멈추지 않습니다.

### 05-7 잘못된 메시지 처리

채팅 서버에는 우리가 만든 클라이언트만 접속하리라는 보장이 없습니다. 다른 사람이 만든 클라이언트, 실수가 있는 옛 클라이언트, 일부러 이상한 줄을 보내는 사람도 들어옵니다. 그래서 서버는 **어떤 줄이 와도 멈추지 않고**, 규칙에 맞지 않으면 `ERROR`로 답만 하고 다음 줄을 기다려야 합니다.

`/raw`로 규칙을 어긴 줄을 직접 보내 확인해 봅시다. 첫째 창에서 아래를 차례로 보내 보세요.

```text
/raw HELLO
/raw CHAT
/raw WHISPER|철수
/nick 손님2
/nick a|b
/w 없는사람 hi
```

**예상 출력** (첫째 창)

```text
[오류] 알 수 없는 명령입니다: HELLO
[오류] 보낼 내용이 없습니다.
[오류] 귓속말은 WHISPER|받는사람|내용 형식입니다.
[오류] 손님2은(는) 이미 쓰는 이름입니다.
[오류] 이름에는 세로선, 쉼표, 공백을 쓸 수 없습니다.
[오류] 없는사람 님은 접속해 있지 않습니다.
```

**코드 해석**
- `HELLO`는 `switch`의 `default`, `CHAT`은 `args == ""` 검사, `WHISPER|철수`는 `parts.Length < 2` 검사에 걸립니다. 서버는 어느 경우에도 예외 없이 `ERROR`를 보내고 계속 돕니다.
- 서버가 남의 입력으로 꺼지지 않게 하는 방법은 하나입니다. **배열 칸을 읽기 전에 길이를 확인하고, 값이 비었는지 확인하는 것**입니다. 05-3의 `parts.Length > 1`, 05-5의 `parts.Length < 2`가 그 일을 합니다.
- 클라이언트도 `/w 혼자`처럼 잘못 친 명령을 걸러 주지만, 그것은 사람을 돕는 친절일 뿐입니다. `/raw`로 그 검사를 건너뛸 수 있듯이, **검사는 반드시 서버에서** 해야 합니다.

### 05-8 메시지 경계: 줄바꿈을 지켜야 하는 이유

규칙표의 모든 줄은 `WriteLine`으로 보내 끝에 줄바꿈이 붙고, 받는 쪽은 `ReadLine`으로 줄바꿈까지 읽습니다. 이 줄바꿈이 "메시지 하나가 여기서 끝난다"는 **경계** 표시입니다. 경계가 따로 필요한 이유는 TCP의 성질 때문입니다. Chapter 01-6에서 TCP는 바이트를 순서대로 빠짐없이 전한다고 했습니다. 하지만 **보낸 횟수**까지 지켜 주지는 않습니다. 한 번에 보낸 것이 두 번에 나눠 도착하기도 하고, 두 번 보낸 것이 한 번에 붙어 도착하기도 합니다. TCP에게 데이터는 끊김 없는 바이트의 강물일 뿐입니다.

정말 그런지 확인해 봅시다. 아래 프로그램은 서버와 클라이언트를 한 프로그램 안에 함께 둡니다. 클라이언트는 메시지 두 개를 **엉뚱한 자리에서 세 조각으로 잘라** 0.3초 간격으로 보내고, 서버는 `ReadLine`으로 받은 줄을 찍습니다. `StreamWriter`의 `Write`는 `WriteLine`과 달리 줄바꿈을 붙이지 않고, 문자열 속 `\n`이 줄바꿈 글자입니다. 이 프로그램도 포트 7777을 쓰므로, 채팅 서버를 끈 뒤 새 콘솔 앱에서 실행해 보세요. 채팅 서버가 켜져 있으면 `listener.Start()`에서 포트가 이미 쓰이고 있다는 `SocketException`이 납니다.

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
        Task server = ReceiveLinesAsync(listener);

        using (TcpClient client = new TcpClient())
        {
            await client.ConnectAsync("127.0.0.1", 7777);
            StreamWriter writer = new StreamWriter(client.GetStream());
            writer.AutoFlush = true;

            Console.WriteLine("보낸 조각: CHAT|안");
            await writer.WriteAsync("CHAT|안");
            await Task.Delay(300);

            Console.WriteLine("보낸 조각: 녕\\nCHAT|잘 ");
            await writer.WriteAsync("녕\nCHAT|잘 ");
            await Task.Delay(300);

            Console.WriteLine("보낸 조각: 가\\n");
            await writer.WriteAsync("가\n");
            await Task.Delay(300);
        }

        await server;
        listener.Stop();
    }

    static async Task ReceiveLinesAsync(TcpListener listener)
    {
        using (TcpClient client = await listener.AcceptTcpClientAsync())
        {
            StreamReader reader = new StreamReader(client.GetStream());
            while (true)
            {
                string? line = await reader.ReadLineAsync();
                if (line == null)
                {
                    break;
                }
                Console.WriteLine($"    받은 한 줄: {line}");
            }
        }
    }
}
```

**예상 출력**

```text
보낸 조각: CHAT|안
보낸 조각: 녕\nCHAT|잘 
    받은 한 줄: CHAT|안녕
보낸 조각: 가\n
    받은 한 줄: CHAT|잘 가
```

**코드 해석**
- 서버 쪽 `ReceiveLinesAsync`는 기다리지 않고 시작만 해 둔 뒤, 같은 프로그램의 클라이언트가 접속합니다. Chapter 04-4의 `Task receiving`과 같은 모양입니다.
- 첫 조각 `CHAT|안`이 도착해도 줄바꿈이 없으니 `ReadLineAsync()`는 아직 돌려주지 않고 기다립니다.
- 둘째 조각이 오자 줄바꿈 앞까지인 `CHAT|안녕`을 한 줄로 돌려주고, 뒤의 `CHAT|잘 `은 다음 줄의 앞부분으로 남겨 둡니다. 셋째 조각의 줄바꿈이 오면 `CHAT|잘 가`가 완성됩니다.
- `Console.WriteLine`의 `"\\n"`은 화면에 `\n` 두 글자를 보여 주려는 것입니다. 실제로 보낸 것은 `WriteAsync` 쪽의 줄바꿈 한 글자입니다.

조각이 어떻게 나뉘어 오든, 줄바꿈을 경계로 삼으면 받는 쪽은 보낸 메시지를 정확히 다시 맞출 수 있습니다. 그러려면 두 가지를 지켜야 합니다. 첫째, 메시지는 반드시 `WriteLine`으로 보내 끝에 줄바꿈을 붙입니다. 둘째, 메시지 **안에는** 줄바꿈이 없어야 합니다. 콘솔의 `ReadLine`과 Chapter 06의 한 줄짜리 입력창은 줄바꿈을 넣을 수 없게 되어 있어 이 약속이 저절로 지켜집니다. 줄바꿈 대신 메시지 앞에 "이 메시지는 몇 바이트다"라는 길이를 먼저 적어 경계를 정하는 방법도 있습니다. 유니티 멀티플레이 과정의 Netcode for GameObjects 같은 도구는 이런 경계 처리를 안에서 대신 해 줍니다.

## 연습문제

### 1. Split 결과 확인

아래 줄들을 `line.Split('|', 2)`로 나눈 결과의 길이와 각 조각을 쓰세요. `"LIST"`, `"CHAT|a|b"`, `"WHISPER|영희|안녕"`, `"CHAT|"`

- 입력: 없음
- 출력: 네 줄. 예: `"LIST" → 1개: LIST`
- 조건: 05-3의 표를 근거로 쓰고, 직접 콘솔 프로그램으로 출력해 확인할 것

<details><summary>정답</summary>

- `"LIST"`: 1개
- `"CHAT|a|b"`: 2개, `CHAT`과 `a|b`
- `"WHISPER|영희|안녕"`: 2개, `WHISPER`와 `영희|안녕`
- `"CHAT|"`: 2개, `CHAT`과 빈 문자열

</details>

### 2. WHO 명령 추가

서버에 `WHO|이름` 명령을 더하세요. 그 이름의 사람이 접속해 있으면 `INFO|이름 님은 접속 중입니다.`, 없으면 `ERROR|이름 님은 접속해 있지 않습니다.`를 요청한 사람에게 보냅니다. 클라이언트에는 `/who 이름`을 더합니다.

- 입력: `/who 철수` (철수가 접속 중), `/who 민수` (없음)
- 출력:
  ```text
  [알림] 철수 님은 접속 중입니다.
  [오류] 민수 님은 접속해 있지 않습니다.
  ```
- 조건: `HandleLine`의 `switch`에 `case "WHO":`를 더하고 `FindUser`를 쓸 것. 클라이언트 `ToProtocol`에 `case "/who":`를 더할 것

<details><summary>정답</summary>

서버입니다.

```csharp
case "WHO":
    ChatUser? who = FindUser(args);
    if (who == null)
        SendTo(user, $"ERROR|{args} 님은 접속해 있지 않습니다.");
    else
        SendTo(user, $"INFO|{args} 님은 접속 중입니다.");
    break;
```

클라이언트입니다.

```csharp
case "/who": return "WHO|" + rest;
```

</details>

### 3. 잘못된 줄의 응답 예상

`/raw`로 아래 세 줄을 보냈을 때 서버가 무엇을 돌려주는지 예상해 적고, 실행해 맞는지 확인하세요. `NICK|`, `WHISPER||안녕`, `chat|소문자`

- 입력: 위 세 줄
- 출력: `[오류] ...` 세 줄
- 조건: 서버 코드의 어느 `if`나 `case`에 걸리는지 함께 적을 것

<details><summary>정답</summary>

- `NICK|`: 이름 길이 검사에 걸려 `이름은 1~10글자여야 합니다.`가 나옵니다.
- `WHISPER||안녕`: 받는 사람 이름이 빈 문자열이라 `FindUser`가 `null`이 되어 ` 님은 접속해 있지 않습니다.`가 나옵니다.
- `chat|소문자`: 명령 이름이 대소문자까지 같아야 하므로 `default`에 걸려 `알 수 없는 명령입니다: chat`이 나옵니다.

공통으로 먼저 명령과 나머지 둘로 나누고, 칸을 읽기 전에 길이를 확인하고, 검사는 서버에서 합니다. 메시지 끝에는 줄바꿈을 붙이고, 메시지 안에는 줄바꿈을 넣지 않습니다.

</details>

---

[<< 이전 문서](./04-chat-server.md) / [다음 문서 >>](./06-unity-chat-client.md)

[상위 문서로 돌아가기](./README.md)
