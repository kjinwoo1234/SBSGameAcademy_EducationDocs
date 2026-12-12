# Chapter 02 TCP 에코 서버와 클라이언트

## 학습 목표
- 한 솔루션에 서버와 클라이언트 프로젝트를 만들고, 두 프로그램을 콘솔 창 두 개로 동시에 실행할 수 있다.
- `TcpListener`로 접속을 기다리고 `TcpClient`로 접속할 수 있다.
- `NetworkStream` 위에 `StreamReader`·`StreamWriter`를 얹어 한 줄씩 주고받을 수 있다.
- 동기 방식 서버가 한 번에 한 명만 상대한다는 것을 직접 실행해 확인할 수 있다.

## 본문

### 02-1 에코 서버와 프로그램 두 개

처음 만들 서버는 **에코 서버**입니다. 에코(echo)는 메아리라는 뜻입니다. 클라이언트가 보낸 줄을 그대로 돌려보냅니다. 하는 일은 단순하지만, "접속 → 보내기 → 받기 → 끊기"가 모두 들어 있어 네트워크 프로그램의 뼈대를 익히기에 좋습니다.

서버와 클라이언트는 **서로 다른 프로그램**입니다. 지금까지는 프로젝트 하나에 `Main` 하나였지만, 이번에는 프로젝트 두 개를 한 **솔루션**에 담습니다. 솔루션은 Visual Studio에서 여러 프로젝트를 한 번에 열어 두는 묶음입니다.

1. Visual Studio에서 **새 프로젝트 만들기 > 콘솔 앱**을 고른다. C# Chapter 01과 같은 방법이다.
2. 프로젝트 이름은 `EchoServer`, 솔루션 이름은 `NetworkStudy`로 적는다. 추가 정보 화면에서 **최상위 문 사용 안 함**에 체크한다.
3. 오른쪽 **솔루션 탐색기**에서 맨 위 `솔루션 'NetworkStudy'`를 오른쪽 클릭하고 **추가 > 새 프로젝트**를 고른다.
4. 다시 콘솔 앱을 고르고 이름을 `EchoClient`로 만든다. 2번과 같이 최상위 문 사용 안 함에 체크한다.

![솔루션 탐색기: 1 솔루션 'NetworkStudy' 아래, 2 EchoServer 프로젝트와 3 EchoClient 프로젝트가 나란히 있고 각각 Program.cs를 가진 모습](./img/02-solution-two-projects.png)

두 프로그램을 같이 켜는 방법은 이렇습니다. 솔루션 탐색기에서 **프로젝트 이름을 오른쪽 클릭 > 디버그 > 새 인스턴스 시작**을 누르면 그 프로젝트만 새 콘솔 창으로 실행됩니다. 이미 다른 프로그램이 떠 있어도 하나 더 켜집니다. 이 과정에서는 늘 **서버를 먼저** 켜고, 그다음 클라이언트를 켭니다.

![EchoClient 프로젝트를 오른쪽 클릭한 메뉴: 1 디버그, 2 새 인스턴스 시작](./img/02-start-new-instance.png)

끝낼 때는 콘솔 창을 닫거나 Visual Studio의 빨간 사각형 **디버깅 중지** 버튼을 누릅니다. 디버깅 중지는 켜 둔 창을 모두 한꺼번에 닫습니다.

### 02-2 TcpListener로 접속 기다리기

01-5에서 서버는 포트를 열고 기다리는 프로그램이라고 했습니다. 이 일을 하는 클래스가 **`TcpListener`**입니다. listener는 "귀 기울여 듣는 사람"이라는 뜻입니다. `new TcpListener(주소, 포트)`로 만들고, `Start()`로 포트를 열고, **`AcceptTcpClient()`**로 손님 한 명이 올 때까지 기다립니다. 손님이 오면 그 손님과 이어진 **`TcpClient`** 객체를 돌려줍니다.

이때 운영체제는 연결 하나마다 **소켓**을 하나 만듭니다. 소켓은 프로그램이 네트워크로 데이터를 넣고 빼는 통로의 끝입니다. `TcpListener`와 `TcpClient`는 이 소켓을 대신 다뤄 주는 클래스라서, 우리가 소켓을 직접 만질 일은 거의 없습니다. 두 클래스는 `using System.Net.Sockets;`에 있습니다.

`EchoServer` 프로젝트의 `Program.cs`를 아래처럼 바꾸고, `EchoServer`만 새 인스턴스로 시작해 보세요.

```csharp
using System;
using System.Net;
using System.Net.Sockets;

class Program
{
    static void Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("서버 시작. 접속을 기다립니다...");

        TcpClient client = listener.AcceptTcpClient();
        Console.WriteLine("클라이언트가 접속했습니다.");

        client.Close();
        listener.Stop();
        Console.WriteLine("서버 종료");
    }
}
```

**예상 출력** (아직 클라이언트가 없으므로 첫 줄에서 멈춰 있습니다)

```text
서버 시작. 접속을 기다립니다...
```

**코드 해석**
- `new TcpListener(IPAddress.Loopback, 7777)`은 "이 컴퓨터의 7777번 포트에서 기다리겠다"는 준비입니다. `IPAddress.Loopback`이라서 같은 컴퓨터에서 오는 접속만 받습니다.
- `listener.Start()`를 불러야 실제로 포트가 열립니다.
- `AcceptTcpClient()`는 누군가 접속할 때까지 **다음 줄로 넘어가지 않습니다.** 그래서 창이 멈춘 것처럼 보입니다. 이렇게 일이 끝날 때까지 그 자리에서 기다리는 방식을 C# Chapter 23에서 **동기**라고 불렀습니다.
- `client.Close()`는 그 손님과의 연결을, `listener.Stop()`은 포트를 닫습니다.

### 02-3 TcpClient로 접속하기

이제 손님 쪽입니다. 클라이언트도 **`TcpClient`**를 씁니다. `new TcpClient()`로 만들고 **`Connect("주소", 포트)`**로 서버를 찾아갑니다. 첫 인자는 따옴표로 감싼 주소 문자열, 둘째 인자는 포트 숫자입니다. 서버가 받아 주면 `Connect`가 끝나고 다음 줄로 넘어갑니다.

`EchoClient` 프로젝트의 `Program.cs`를 아래처럼 바꿉니다. 02-2의 서버 창이 떠 있는 상태에서 `EchoClient`를 새 인스턴스로 시작해 보세요.

```csharp
using System;
using System.Net.Sockets;

class Program
{
    static void Main()
    {
        TcpClient client = new TcpClient();
        client.Connect("127.0.0.1", 7777);
        Console.WriteLine("서버에 접속했습니다.");

        client.Close();
        Console.WriteLine("클라이언트 종료");
    }
}
```

**예상 출력** (클라이언트 창)

```text
서버에 접속했습니다.
클라이언트 종료
```

**예상 출력** (서버 창. 멈춰 있던 곳부터 이어집니다)

```text
서버 시작. 접속을 기다립니다...
클라이언트가 접속했습니다.
서버 종료
```

**코드 해석**
- `client.Connect("127.0.0.1", 7777)`이 끝나는 순간, 서버 쪽에서 기다리던 `AcceptTcpClient()`도 끝납니다. 두 프로그램이 연결 하나의 양 끝을 하나씩 잡은 상태입니다.
- 서버 쪽 `TcpClient`와 클라이언트 쪽 `TcpClient`는 같은 클래스지만 다른 객체입니다. 각자 자기 컴퓨터 쪽 끝을 들고 있습니다.

이번에는 일부러 **서버를 켜지 않고** 클라이언트만 실행해 보세요. 약 2초 뒤 `System.Net.Sockets.SocketException` 예외와 함께 "대상 컴퓨터에서 연결을 거부했으므로 연결하지 못했습니다"라는 메시지가 나옵니다. 7777번 포트를 열어 둔 프로그램이 없으니 운영체제가 거절한 것입니다. 이 메시지를 보면 서버를 먼저 켰는지부터 확인합니다.

### 02-4 NetworkStream으로 한 줄 주고받기

연결만 했지 아직 아무것도 주고받지 않았습니다. 연결된 `TcpClient`에서 **`GetStream()`**을 부르면 **`NetworkStream`**을 얻습니다. **스트림**은 바이트가 한 줄로 흘러가는 통로입니다. 한쪽 끝에서 쓰면 다른 쪽 끝에서 같은 순서로 읽힙니다. C# Chapter 24의 `StreamWriter`가 파일이라는 스트림에 글자를 썼던 것처럼, 네트워크 연결도 스트림 하나로 다룹니다.

`NetworkStream`은 바이트만 다룹니다. 글자 한 줄을 쓰고 읽으려면 그 위에 C# Chapter 24에서 본 두 객체를 얹습니다. **`StreamWriter`**는 글자를 바이트로 바꿔 스트림에 쓰고, **`StreamReader`**는 스트림의 바이트를 읽어 글자로 바꿉니다. `new StreamWriter(stream)`처럼 괄호 안에 파일 이름 대신 스트림을 넘기면 됩니다. 한글도 그대로 오갑니다.

한 가지가 더 필요합니다. `StreamWriter`는 쓸 때마다 바로 보내지 않고, 글자를 조금 모아 두었다가 한꺼번에 보냅니다. 이렇게 모아 두는 임시 공간을 **버퍼**라고 합니다. 파일에서는 문제가 없었지만, 채팅에서 한 줄을 써도 상대에게 안 가면 곤란합니다. **`writer.AutoFlush = true;`**로 두면 쓸 때마다 버퍼를 바로 비워 보냅니다.

`EchoServer`의 `Program.cs`를 아래로 바꿉니다. 서버는 한 줄을 받아 앞에 `에코: `를 붙여 돌려줍니다.

```csharp
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;

class Program
{
    static void Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("서버 시작. 접속을 기다립니다...");

        TcpClient client = listener.AcceptTcpClient();
        NetworkStream stream = client.GetStream();
        StreamReader reader = new StreamReader(stream);
        StreamWriter writer = new StreamWriter(stream);
        writer.AutoFlush = true;

        string? line = reader.ReadLine();
        Console.WriteLine($"받음: {line}");
        writer.WriteLine($"에코: {line}");

        client.Close();
        listener.Stop();
    }
}
```

`EchoClient`의 `Program.cs`도 바꿉니다. 클라이언트는 한 줄을 보내고 답 한 줄을 받습니다. 서버를 먼저 시작한 뒤 클라이언트를 시작해 보세요.

```csharp
using System;
using System.IO;
using System.Net.Sockets;

class Program
{
    static void Main()
    {
        TcpClient client = new TcpClient();
        client.Connect("127.0.0.1", 7777);

        NetworkStream stream = client.GetStream();
        StreamReader reader = new StreamReader(stream);
        StreamWriter writer = new StreamWriter(stream);
        writer.AutoFlush = true;

        writer.WriteLine("안녕, 서버");
        string? reply = reader.ReadLine();
        Console.WriteLine($"서버 답: {reply}");

        client.Close();
    }
}
```

**예상 출력** (서버 창)

```text
서버 시작. 접속을 기다립니다...
받음: 안녕, 서버
```

**예상 출력** (클라이언트 창)

```text
서버 답: 에코: 안녕, 서버
```

**코드 해석**
- `client.GetStream()`은 이 연결의 스트림 하나를 돌려줍니다. 읽기와 쓰기를 **같은 스트림**으로 합니다. 전화기 한 대로 말하고 듣는 것과 같습니다.
- `writer.WriteLine("안녕, 서버")`는 글자 뒤에 줄바꿈까지 붙여 보냅니다. 받는 쪽 `reader.ReadLine()`은 줄바꿈이 올 때까지 기다렸다가 그 앞까지를 한 줄로 돌려줍니다. 줄바꿈이 "한 줄이 끝났다"는 표시라는 점은 Chapter 05에서 다시 중요해집니다.
- `string? line`의 `?`는 C# Chapter 28에서 배운 "null일 수 있음" 표시입니다. 상대가 연결을 닫으면 `ReadLine()`이 줄 대신 `null`을 돌려주기 때문입니다. Visual Studio 콘솔 앱은 이 검사를 처음부터 켜 두므로, `?`를 빼면 초록 물결선과 함께 CS8600 경고가 생깁니다.
- `AutoFlush = true`를 빼고 실행해 보세요. 클라이언트의 한 줄이 버퍼에 머물러 서버가 받지 못하고, 둘 다 `ReadLine()`에서 서로를 기다리며 멈춥니다.

### 02-5 계속 주고받는 에코

한 줄로 끝내지 말고, 클라이언트가 그만할 때까지 계속 주고받게 합니다. 서버는 두 겹의 반복이 필요합니다. 안쪽 반복은 **한 손님과** 계속 주고받고, `ReadLine()`이 `null`이면 그 손님이 떠난 것이므로 빠져나옵니다. 바깥 반복은 손님이 떠나면 **다음 손님**을 다시 기다립니다.

연결도 파일처럼 다 쓰면 닫아야 하는 자원입니다. C# Chapter 24의 `using (...) { }`로 감싸 두면 블록을 나갈 때 자동으로 닫힙니다. `TcpClient`를 닫으면 그 스트림도 함께 닫힙니다.

`EchoServer`를 아래로 바꿔 보세요.

```csharp
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;

class Program
{
    static void Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("에코 서버 시작 (포트 7777)");

        while (true)
        {
            Console.WriteLine("접속을 기다립니다...");
            using (TcpClient client = listener.AcceptTcpClient())
            {
                Console.WriteLine("클라이언트 접속");
                NetworkStream stream = client.GetStream();
                StreamReader reader = new StreamReader(stream);
                StreamWriter writer = new StreamWriter(stream);
                writer.AutoFlush = true;

                while (true)
                {
                    string? line = reader.ReadLine();
                    if (line == null)
                    {
                        break;
                    }
                    Console.WriteLine($"받음: {line}");
                    writer.WriteLine($"에코: {line}");
                }
            }
            Console.WriteLine("클라이언트 연결 끊김");
        }
    }
}
```

클라이언트는 키보드로 한 줄씩 입력받아 보내고, 답을 출력합니다. **빈 줄**을 입력하면 끝냅니다. `EchoClient`를 아래로 바꿉니다.

```csharp
using System;
using System.IO;
using System.Net.Sockets;

class Program
{
    static void Main()
    {
        using (TcpClient client = new TcpClient())
        {
            client.Connect("127.0.0.1", 7777);
            Console.WriteLine("서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.");

            NetworkStream stream = client.GetStream();
            StreamReader reader = new StreamReader(stream);
            StreamWriter writer = new StreamWriter(stream);
            writer.AutoFlush = true;

            while (true)
            {
                Console.Write("> ");
                string? input = Console.ReadLine();
                if (input == null || input == "")
                {
                    break;
                }
                writer.WriteLine(input);
                string? reply = reader.ReadLine();
                Console.WriteLine(reply);
            }
        }
        Console.WriteLine("접속을 끝냈습니다.");
    }
}
```

서버, 클라이언트 순서로 시작하고 클라이언트 창에 `안녕`, `hello`를 차례로 입력한 뒤 빈 줄에서 Enter를 눌러 보세요.

**예상 출력** (클라이언트 창. `>` 뒤는 직접 입력한 글자)

```text
서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
> 안녕
에코: 안녕
> hello
에코: hello
>
접속을 끝냈습니다.
```

**예상 출력** (서버 창)

```text
에코 서버 시작 (포트 7777)
접속을 기다립니다...
클라이언트 접속
받음: 안녕
받음: hello
클라이언트 연결 끊김
접속을 기다립니다...
```

**코드 해석**
- 서버의 `using (TcpClient client = listener.AcceptTcpClient())`는 접속을 받고, 블록이 끝나면 그 연결을 닫습니다.
- 클라이언트가 `using` 블록을 나가며 연결을 닫으면 서버의 `reader.ReadLine()`이 `null`을 돌려줍니다. 그래서 안쪽 반복을 빠져나와 "연결 끊김"을 찍고, 바깥 반복으로 돌아가 다음 손님을 기다립니다.
- 서버의 바깥 `while (true)`는 끝나지 않습니다. 서버를 끄려면 창을 닫습니다.
- 클라이언트의 `input == null || input == ""`는 C# Chapter 04의 "또는" 연산자로 두 경우를 함께 검사합니다. `input == ""`는 아무것도 치지 않고 Enter만 누른 경우입니다.

클라이언트는 반드시 **빈 줄로** 끝내세요. 클라이언트 창을 X로 닫아 버리면 서버의 `ReadLine()`이 `IOException` 예외를 던져 서버도 꺼집니다. 이 끊김을 처리하는 방법은 Chapter 03에서 다룹니다.

### 02-6 동기 서버는 한 명만 상대한다

02-5 서버를 켠 채로 클라이언트를 **두 개** 띄워 봅시다. 클라이언트 A를 시작해 `안녕`을 주고받은 뒤 끝내지 말고 그대로 둡니다. 그 상태에서 `EchoClient`를 한 번 더 새 인스턴스로 시작해 클라이언트 B를 띄우고 `second`를 입력합니다.

![콘솔 창 세 개를 나란히 둔 모습: 1 서버 창, 2 응답을 받은 클라이언트 A, 3 second를 입력했지만 답이 오지 않아 멈춰 있는 클라이언트 B](./img/02-two-clients-blocked.png)

**예상 출력** (클라이언트 B 창. 답이 오지 않습니다)

```text
서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
> second
```

B는 "접속했습니다"까지는 나오지만 `second`의 답이 오지 않습니다. 이제 클라이언트 A 창에서 빈 줄로 끝내 보세요. 그 순간 B 창에 `에코: second`가 나타납니다.

**예상 출력** (서버 창. A가 끝난 뒤에야 B를 받습니다)

```text
에코 서버 시작 (포트 7777)
접속을 기다립니다...
클라이언트 접속
받음: 안녕
클라이언트 연결 끊김
접속을 기다립니다...
클라이언트 접속
받음: second
```

**코드 해석**
- 서버는 A와 주고받는 안쪽 반복의 `reader.ReadLine()`에서 멈춰 기다립니다. 그동안에는 바깥 반복의 `AcceptTcpClient()`로 돌아갈 수 없으니 B를 받지 못합니다.
- 그런데 B의 `Connect`는 성공했습니다. 운영체제가 서버 대신 "잠깐 줄 서 계세요" 하고 접속을 대기 줄에 세워 두기 때문입니다. B가 보낸 `second`도 운영체제가 받아 두었다가, 서버가 B를 받는 순간 넘겨줍니다.
- 결국 이 서버는 **한 번에 한 명**만 상대합니다. 채팅방이라면 한 명이 나가야 다음 사람이 말할 수 있는 셈입니다.

| 방식 | 기다리는 동안 | 동시에 상대하는 사람 |
|---|---|---|
| 이 장의 동기 서버 | `AcceptTcpClient`, `ReadLine`에서 프로그램 전체가 멈춘다 | 한 명 |
| 다음 장의 async 서버 | 기다리는 일을 맡겨 두고 다른 손님을 받는다 | 여러 명 |

여러 명을 동시에 받는 서버는 Chapter 03에서 C# Chapter 23의 `async`/`await`로 만듭니다.

## 연습문제

### 1. 두 번 이어 붙인 에코

02-4의 서버를 고쳐, 받은 줄을 **두 번 이어 붙여** 돌려주게 하세요. 클라이언트는 고치지 않고, 서버 쪽 `WriteLine` 한 줄만 고칩니다.

- 입력: 02-4 클라이언트가 `안녕, 서버`를 보낸다
- 출력: 클라이언트 창에 `서버 답: 안녕, 서버안녕, 서버`

<details><summary>정답</summary>

02-4 서버의 `writer.WriteLine($"에코: {line}");` 줄을 아래로 바꿉니다.

```csharp
writer.WriteLine($"{line}{line}");
```

`writer.WriteLine(line + line);`처럼 문자열 `+`로 이어 붙여도 같습니다.

</details>

### 2. 손님 번호 붙이기

02-5 에코 서버가 손님마다 번호를 붙여 출력하게 하세요. 첫 손님은 1번, 그다음 손님은 2번입니다. `int` 변수 하나를 바깥 `while` 앞에 두고 접속마다 1 늘립니다. "접속을 기다립니다..." 줄은 지웁니다.

- 입력: 클라이언트를 두 번 차례로 실행해 각각 `a`, `b`를 보내고 빈 줄로 끝낸다
- 출력: 서버 창

```text
에코 서버 시작 (포트 7777)
1번 손님 접속
1번 받음: a
1번 손님 연결 끊김
2번 손님 접속
2번 받음: b
2번 손님 연결 끊김
```

<details><summary>정답</summary>

```csharp
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;

class Program
{
    static void Main()
    {
        TcpListener listener = new TcpListener(IPAddress.Loopback, 7777);
        listener.Start();
        Console.WriteLine("에코 서버 시작 (포트 7777)");

        int number = 0;
        while (true)
        {
            using (TcpClient client = listener.AcceptTcpClient())
            {
                number++;
                Console.WriteLine($"{number}번 손님 접속");
                NetworkStream stream = client.GetStream();
                StreamReader reader = new StreamReader(stream);
                StreamWriter writer = new StreamWriter(stream);
                writer.AutoFlush = true;

                while (true)
                {
                    string? line = reader.ReadLine();
                    if (line == null)
                    {
                        break;
                    }
                    Console.WriteLine($"{number}번 받음: {line}");
                    writer.WriteLine($"에코: {line}");
                }
            }
            Console.WriteLine($"{number}번 손님 연결 끊김");
        }
    }
}
```

`number`를 바깥 `while` 안에 두면 접속마다 0으로 다시 만들어져 늘 1번이 됩니다. 그래서 반복 앞에 둡니다.

</details>

### 3. 서버가 없을 때 안내하기

서버를 켜지 않고 02-5 클라이언트를 실행하면 프로그램이 `SocketException` 예외로 꺼집니다. C# Chapter 16의 `try`, `catch`로 `client.Connect` 줄을 감싸고 `catch (SocketException)`으로 잡아, 안내 문구를 출력하고 끝나게 하세요.

- 입력: 서버 없이 클라이언트 실행
- 출력: `서버에 접속할 수 없습니다. 서버를 먼저 켰는지 확인하세요.`

<details><summary>정답</summary>

02-5 클라이언트의 `client.Connect("127.0.0.1", 7777);` 줄을 아래로 바꿉니다.

```csharp
try
{
    client.Connect("127.0.0.1", 7777);
}
catch (SocketException)
{
    Console.WriteLine("서버에 접속할 수 없습니다. 서버를 먼저 켰는지 확인하세요.");
    return;
}
```

`return`으로 `Main`을 바로 끝내므로 아래의 주고받는 반복은 실행되지 않습니다. `using` 블록 안에서 `return`해도 `client`는 닫힙니다.

</details>

---

[<< 이전 문서](./01-network-basics.md) / [다음 문서 >>](./03-async-multi-client.md)

[상위 문서로 돌아가기](./README.md)
