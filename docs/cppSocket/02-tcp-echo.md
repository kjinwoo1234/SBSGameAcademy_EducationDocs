# Chapter 02 TCP 에코 서버와 클라이언트

## 학습 목표
- 서버 프로젝트와 클라이언트 프로젝트를 한 솔루션에 만들고, 두 프로그램을 동시에 실행할 수 있다.
- `socket`, `bind`, `listen`, `accept`의 순서로 접속을 기다리는 TCP 서버를 만들 수 있다.
- `connect`로 서버에 접속하고, `send`와 `recv`로 데이터를 주고받을 수 있다.
- `recv`가 돌려주는 값으로 상대가 떠났는지 판단하고, 이 서버가 한 번에 한 명만 상대하는 이유를 설명할 수 있다.

## 본문

### 02-1 에코 서버와 프로그램 두 개

처음 만들 서버는 **에코 서버**입니다. 에코(echo)는 메아리라는 뜻으로, 클라이언트가 보낸 글자를 그대로 돌려보냅니다. 하는 일은 단순하지만 "접속 → 보내기 → 받기 → 끊기"가 모두 들어 있어 네트워크 프로그램의 뼈대를 익히기에 좋습니다.

서버와 클라이언트는 **서로 다른 프로그램**이므로 프로젝트 두 개를 만듭니다.

1. Chapter 01의 `SocketStudy` 솔루션을 연다.
2. 솔루션 탐색기에서 맨 위 `솔루션 'SocketStudy'`를 오른쪽 클릭하고 **추가 > 새 프로젝트 > 콘솔 앱**을 골라 `EchoServer`를 만든다.
3. 같은 방법으로 `EchoClient`를 만든다.

![솔루션 탐색기: 1 솔루션 'SocketStudy' 아래, 2 EchoServer 프로젝트와 3 EchoClient 프로젝트가 나란히 있는 모습](./img/02-solution-two-projects.png)

두 프로그램을 같이 켜는 방법은 이렇습니다. 솔루션 탐색기에서 **프로젝트 이름을 오른쪽 클릭 > 디버그 > 새 인스턴스 시작**을 누르면 그 프로젝트만 새 콘솔 창으로 실행됩니다. 이미 다른 창이 떠 있어도 하나 더 켜집니다. 이 과정에서는 늘 **서버를 먼저** 켜고, 그다음 클라이언트를 켭니다.

![EchoClient 프로젝트를 오른쪽 클릭한 메뉴: 1 디버그, 2 새 인스턴스 시작](./img/02-start-new-instance.png)

끝낼 때는 콘솔 창을 닫거나 Visual Studio의 빨간 사각형 **디버깅 중지** 버튼을 누릅니다. 디버깅 중지는 켜 둔 창을 모두 한꺼번에 닫습니다.

### 02-2 서버가 하는 일의 순서

TCP 서버는 늘 같은 순서로 준비합니다. 가게를 여는 순서에 빗대면 이렇습니다.

| 순서 | 함수 | 하는 일 | 가게에 빗대면 |
|---|---|---|---|
| 1 | `socket` | 소켓을 만든다 | 전화기를 산다 |
| 2 | `bind` | 소켓에 내 주소와 포트를 붙인다 | 전화번호를 개통한다 |
| 3 | `listen` | 접속을 받을 준비를 한다 | 영업 시작 팻말을 건다 |
| 4 | `accept` | 접속한 손님 하나를 받는다 | 걸려 온 전화를 받는다 |
| 5 | `recv`, `send` | 받고 보낸다 | 통화한다 |
| 6 | `closesocket` | 소켓을 닫는다 | 전화를 끊는다 |

여기서 중요한 점이 하나 있습니다. `accept`는 손님과 이야기할 **새 소켓**을 돌려줍니다. 처음 만든 소켓은 계속 "전화 받는 일"만 하고, 실제 대화는 손님마다 새로 생긴 소켓으로 합니다. 그래서 처음 소켓을 `listenSocket`, 손님 소켓을 `clientSocket`이라고 이름을 나눠 부릅니다.

### 02-3 에코 서버

`EchoServer` 프로젝트의 `EchoServer.cpp` 내용을 모두 지우고 아래로 바꿉니다.

```cpp
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iostream>
#include <string>
#pragma comment(lib, "ws2_32.lib")
using namespace std;

int main()
{
    WSADATA wsaData;
    if (WSAStartup(MAKEWORD(2, 2), &wsaData) != 0)
    {
        cout << "Winsock 시작 실패" << endl;
        return 1;
    }

    SOCKET listenSocket = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (listenSocket == INVALID_SOCKET)
    {
        cout << "소켓 만들기 실패: " << WSAGetLastError() << endl;
        WSACleanup();
        return 1;
    }

    sockaddr_in addr = {};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(7777);
    addr.sin_addr.s_addr = htonl(INADDR_ANY);

    if (bind(listenSocket, (sockaddr*)&addr, sizeof(addr)) == SOCKET_ERROR)
    {
        cout << "bind 실패: " << WSAGetLastError() << endl;
        closesocket(listenSocket);
        WSACleanup();
        return 1;
    }

    listen(listenSocket, SOMAXCONN);
    cout << "에코 서버 시작 (포트 7777)" << endl;

    while (true)
    {
        cout << "접속을 기다립니다..." << endl;
        sockaddr_in clientAddr = {};
        int addrLength = sizeof(clientAddr);
        SOCKET clientSocket = accept(listenSocket, (sockaddr*)&clientAddr, &addrLength);
        if (clientSocket == INVALID_SOCKET)
        {
            continue;
        }

        char ip[INET_ADDRSTRLEN];
        inet_ntop(AF_INET, &clientAddr.sin_addr, ip, sizeof(ip));
        cout << "클라이언트 접속: " << ip << ":" << ntohs(clientAddr.sin_port) << endl;

        char buffer[512];
        while (true)
        {
            int received = recv(clientSocket, buffer, sizeof(buffer), 0);
            if (received <= 0)
            {
                break;
            }
            cout << "받음: " << string(buffer, received) << endl;
            send(clientSocket, buffer, received, 0);
        }

        cout << "클라이언트 연결 끊김" << endl;
        closesocket(clientSocket);
    }

    closesocket(listenSocket);
    WSACleanup();
    return 0;
}
```

**코드 해석**
- `socket(AF_INET, SOCK_STREAM, IPPROTO_TCP)`: IPv4(`AF_INET`)로, 이어진 물줄기 방식(`SOCK_STREAM`)인 TCP 소켓을 만듭니다. 돌려받는 `SOCKET`은 운영체제가 붙여 준 소켓 번호입니다. C 과정 Chapter 24의 `FILE*`처럼 이 값을 들고 다니며 함수에 넘깁니다.
- `addr.sin_addr.s_addr = htonl(INADDR_ANY)`: 서버 주소를 `INADDR_ANY`(0.0.0.0)로 둡니다. "이 컴퓨터로 오는 접속이면 어느 주소로 왔든 받는다"는 뜻입니다. 그래야 `127.0.0.1`로도, 사설 IP로도 접속할 수 있습니다.
- `bind(listenSocket, (sockaddr*)&addr, sizeof(addr))`: 소켓에 주소와 포트를 붙입니다. `bind`는 IPv4 말고 다른 주소 종류도 받도록 일반적인 `sockaddr*`를 받기 때문에, `sockaddr_in`의 주소를 `(sockaddr*)`로 바꿔 넘깁니다. 이미 7777을 쓰는 프로그램이 있으면 여기서 10048 오류가 납니다.
- `listen(listenSocket, SOMAXCONN)`: 접속을 받기 시작합니다. `SOMAXCONN`은 "아직 `accept`하지 못한 손님을 운영체제가 최대한 많이 줄 세워 두라"는 뜻입니다.
- `accept(listenSocket, (sockaddr*)&clientAddr, &addrLength)`: 손님이 올 때까지 **이 줄에서 멈춰** 기다립니다. 손님이 오면 대화용 새 소켓을 돌려주고, `clientAddr`에 손님의 주소와 포트를 적어 줍니다.
- `recv(clientSocket, buffer, sizeof(buffer), 0)`: 데이터가 올 때까지 멈춰 기다렸다가, 온 만큼 `buffer`에 담고 **받은 바이트 수**를 돌려줍니다. 0이면 상대가 연결을 정상적으로 끊은 것이고, `SOCKET_ERROR`(-1)이면 갑자기 끊긴 것입니다. 그래서 `received <= 0`이면 대화를 끝냅니다.
- `string(buffer, received)`: 받은 바이트 수만큼만 문자열로 만듭니다. 소켓으로 받은 데이터 끝에는 `'\0'`이 붙어 있지 않으므로, `cout << buffer`처럼 바로 찍으면 뒤의 쓰레기 값까지 찍힙니다.
- `send(clientSocket, buffer, received, 0)`: 받은 바이트를 그대로 돌려보냅니다.

### 02-4 에코 클라이언트

`EchoClient` 프로젝트의 `EchoClient.cpp`를 아래로 바꿉니다. 클라이언트는 `bind`, `listen`, `accept`가 없습니다. 소켓을 만들고 바로 `connect`로 서버에 전화를 겁니다.

```cpp
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iostream>
#include <string>
#pragma comment(lib, "ws2_32.lib")
using namespace std;

int main()
{
    WSADATA wsaData;
    if (WSAStartup(MAKEWORD(2, 2), &wsaData) != 0)
    {
        cout << "Winsock 시작 실패" << endl;
        return 1;
    }

    SOCKET sock = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);

    sockaddr_in serverAddr = {};
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_port = htons(7777);
    inet_pton(AF_INET, "127.0.0.1", &serverAddr.sin_addr);

    if (connect(sock, (sockaddr*)&serverAddr, sizeof(serverAddr)) == SOCKET_ERROR)
    {
        cout << "서버에 접속할 수 없습니다: " << WSAGetLastError() << endl;
        closesocket(sock);
        WSACleanup();
        return 1;
    }
    cout << "서버에 접속했습니다. 빈 줄을 입력하면 끝납니다." << endl;

    string line;
    while (true)
    {
        cout << "> ";
        getline(cin, line);
        if (line.empty())
        {
            break;
        }

        send(sock, line.c_str(), (int)line.size(), 0);

        char buffer[512];
        int received = recv(sock, buffer, sizeof(buffer), 0);
        if (received <= 0)
        {
            cout << "서버와 연결이 끊겼습니다." << endl;
            break;
        }
        cout << "에코: " << string(buffer, received) << endl;
    }

    closesocket(sock);
    WSACleanup();
    return 0;
}
```

**코드 해석**
- `inet_pton(AF_INET, "127.0.0.1", &serverAddr.sin_addr)`: 접속할 서버 주소입니다. 같은 PC의 서버이므로 루프백 주소를 씁니다.
- `connect(sock, (sockaddr*)&serverAddr, sizeof(serverAddr))`: 서버에 접속합니다. 서버가 꺼져 있으면 10061 오류로 실패합니다. 클라이언트 쪽 포트는 운영체제가 빈 번호를 골라 붙여 줍니다. 서버 창에 찍히는 `127.0.0.1:52344` 같은 숫자가 그것입니다.
- `send(sock, line.c_str(), (int)line.size(), 0)`: 입력한 글자를 보냅니다. C++ 과정 Chapter 07의 `c_str()`로 `string` 안의 글자 배열을 꺼내 넘깁니다. 끝의 `'\0'`은 보내지 않고 글자 수만큼만 보냅니다.
- 한 줄 보내고 바로 `recv`로 답을 기다립니다. 에코 서버는 보낸 것을 그대로 돌려주므로 답이 꼭 옵니다.
- 빈 줄을 입력하면 반복을 빠져나와 `closesocket`으로 연결을 끊습니다. 그러면 서버의 `recv`가 0을 돌려받아 "클라이언트 연결 끊김"을 찍습니다.

### 02-5 실행해 보기

1. `EchoServer`를 오른쪽 클릭하고 **디버그 > 새 인스턴스 시작**으로 서버를 켠다.
2. `EchoClient`도 같은 방법으로 켠다.
3. 클라이언트 창에 `안녕`, `hello`를 차례로 입력하고, 마지막에 빈 줄을 입력한다.

**예상 출력** (클라이언트 창)

```text
서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
> 안녕
에코: 안녕
> hello
에코: hello
>
```

**예상 출력** (서버 창. 포트 숫자는 실행할 때마다 다릅니다)

```text
에코 서버 시작 (포트 7777)
접속을 기다립니다...
클라이언트 접속: 127.0.0.1:52344
받음: 안녕
받음: hello
클라이언트 연결 끊김
접속을 기다립니다...
```

![콘솔 창 두 개를 나란히 둔 모습: 1 서버 창의 받음 줄, 2 클라이언트 창의 에코 줄](./img/02-echo-run.png)

서버를 켜지 않고 클라이언트만 켜면 `서버에 접속할 수 없습니다: 10061`이 찍힙니다. 서버를 두 개 켜면 두 번째 서버가 `bind 실패: 10048`을 찍고 끝납니다. 두 오류 모두 Chapter 01-8의 표에서 본 번호입니다.

### 02-6 이 서버는 한 번에 한 명만 상대한다

서버를 켠 채로 클라이언트를 **두 개** 띄워 봅시다. 클라이언트 A에서 `안녕`을 주고받은 뒤 끝내지 말고 그대로 둡니다. 그 상태에서 `EchoClient`를 한 번 더 새 인스턴스로 켜 클라이언트 B에서 `second`를 입력합니다.

**예상 출력** (클라이언트 B 창. 답이 오지 않습니다)

```text
서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
> second
```

B는 "접속했습니다"까지 나오지만 답이 오지 않습니다. 이제 A 창에서 빈 줄을 입력해 끝내 보세요. 그 순간 B 창에 `에코: second`가 나타납니다.

**코드 해석**
- 서버는 A와 이야기하는 안쪽 반복의 `recv`에서 멈춰 A의 다음 말을 기다립니다. 그동안에는 바깥 반복의 `accept`로 돌아갈 수 없으니 B를 받지 못합니다.
- 그런데 B의 `connect`는 성공했습니다. `listen`을 부른 뒤로는 운영체제가 서버 대신 "잠깐 줄 서 계세요" 하고 접속을 줄 세워 두기 때문입니다. B가 보낸 `second`도 운영체제가 받아 두었다가, 서버가 B를 `accept`하는 순간 넘겨줍니다.
- `accept`, `recv`처럼 일이 끝날 때까지 그 줄에서 멈추는 함수를 **블로킹** 함수라고 합니다. 블로킹 함수만으로 만든 서버는 한 번에 한 명만 상대합니다.

| 방식 | 기다리는 동안 | 동시에 상대하는 사람 |
|---|---|---|
| 이 장의 서버 | `accept`, `recv`에서 프로그램 전체가 멈춘다 | 한 명 |
| 다음 장의 `select` 서버 | 데이터가 온 소켓을 먼저 확인하고 그 소켓만 읽는다 | 여러 명 |

이 장에서는 TCP 서버와 클라이언트를 만들어 한 명과 주고받는 데까지입니다. 여러 명을 동시에 받는 서버는 다음 장에서 `select`로 만듭니다.

### 연습문제

**문제 1**
- 문제: 서버가 받은 글자를 **두 번 이어 붙여** 돌려주게 고치세요.
- 입력: 클라이언트가 `야호`를 보낸다
- 출력: 클라이언트 창에 `에코: 야호야호`
- 조건: 서버의 `send` 줄만 고칠 것. `string`을 만들어 보내도 된다

**문제 2**
- 문제: 서버가 손님마다 번호를 붙여 출력하게 하세요. 첫 손님은 1번, 그다음 손님은 2번입니다.
- 입력: 클라이언트를 두 번 차례로 실행해 각각 `a`, `b`를 보내고 빈 줄로 끝낸다
- 출력: 서버 창
  ```text
  1번 손님 접속
  1번 받음: a
  1번 손님 연결 끊김
  2번 손님 접속
  2번 받음: b
  2번 손님 연결 끊김
  ```
- 조건: `int` 변수 하나를 바깥 `while` 앞에 두고 접속마다 1 늘릴 것. "접속을 기다립니다..." 줄은 지워도 된다

**문제 3**
- 문제: 같은 강의실의 다른 PC에서 내 서버에 접속해 보세요.
- 입력: 다른 PC의 클라이언트에서 `hi`를 보낸다
- 출력: 내 서버 창에 `클라이언트 접속: 192.168.x.x:포트`와 `받음: hi`
- 조건: 클라이언트 코드의 주소만 바꿀 것. 내 PC의 사설 IP는 `ipconfig`로 확인하고, 방화벽에서 개인 네트워크를 허용할 것

### 정답 포인트
- 문제 1: `string twice = string(buffer, received) + string(buffer, received); send(clientSocket, twice.c_str(), (int)twice.size(), 0);`
- 문제 2: `int number = 0;`을 바깥 반복 앞에 두고, `accept` 직후 `number++;`, 출력은 `number << "번 받음: "`
- 문제 3: `inet_pton(AF_INET, "192.168.x.x", &serverAddr.sin_addr);`에 서버 PC의 사설 IP를 넣는다. 서버는 `INADDR_ANY`로 열어 두었으므로 고칠 것이 없다
- 공통: 서버는 `socket → bind → listen → accept`, 클라이언트는 `socket → connect`. `recv`가 0 이하면 상대가 떠난 것

---

[<< 이전 문서](./01-winsock-basics.md) / [다음 문서 >>](./03-select-multi-client.md)

[상위 문서로 돌아가기](./README.md)
