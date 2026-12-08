# Chapter 04 RAII로 감싸기와 채팅 서버

## 학습 목표
- `WSAStartup`/`WSACleanup`과 `SOCKET`의 닫기를 RAII 클래스로 감싸, 소멸할 때 저절로 정리되게 만들 수 있다.
- 복사를 막고 이동만 허락하는 소켓 클래스를 만들고, `vector`에 이동으로 넣을 수 있다.
- 받은 말을 접속한 모든 사람에게 보내는 채팅 서버를 만들 수 있다.
- `std::thread`로 받기를 따로 돌려, 입력하면서 동시에 남의 말을 받는 클라이언트를 만들 수 있다.

## 본문

### 04-1 닫는 일을 잊지 않게

Chapter 02~03의 코드에는 `closesocket`과 `WSACleanup`이 여기저기 흩어져 있습니다. 실패해서 일찍 `return`하는 곳마다 닫는 줄을 챙겨야 했고, 하나라도 빠뜨리면 소켓이 열린 채 남습니다.

C++ 과정 Chapter 20에서 배운 **RAII**가 이 문제를 풉니다. 자원을 객체가 맡고, 객체가 사라질 때 소멸자가 자원을 정리하게 하는 방법입니다. 어느 `return`으로 빠져나가든 지역 객체의 소멸자는 반드시 불리므로, 닫는 줄을 손으로 챙길 필요가 없어집니다.

감쌀 것은 둘입니다.

| 클래스 | 생성자에서 | 소멸자에서 |
|---|---|---|
| `WinsockScope` | `WSAStartup` | `WSACleanup` |
| `Socket` | 받은 `SOCKET`을 맡는다 | `closesocket` |

### 04-2 서버와 클라이언트가 함께 쓸 헤더

이 클래스는 서버와 클라이언트가 똑같이 씁니다. 두 프로젝트에 같은 코드를 복사해 두면 한쪽만 고치는 실수가 생기므로, 솔루션 폴더에 공용 폴더를 하나 만들어 두 프로젝트가 같은 파일을 포함하게 합니다.

1. 솔루션에 콘솔 앱 프로젝트 `ChatServer`와 `ChatClient`를 추가한다.
2. 파일 탐색기에서 솔루션 폴더(`SocketStudy.sln`이 있는 폴더)를 열고, 그 안에 `Common` 폴더를 만든다.
3. 솔루션 탐색기에서 `ChatServer`의 **헤더 파일**을 오른쪽 클릭하고 **추가 > 새 항목 > 헤더 파일(.h)**을 고른다. 이름은 `Socket.h`, 위치는 2번의 `Common` 폴더로 바꾼다.
4. `ChatClient`의 **헤더 파일**을 오른쪽 클릭하고 **추가 > 기존 항목**으로 같은 `Common\Socket.h`를 넣는다.

![솔루션 탐색기: 1 ChatServer와 2 ChatClient의 헤더 파일 아래에 같은 Socket.h가 보이고, 3 파일 탐색기의 SocketStudy 폴더 안에 Common 폴더가 있는 모습](./img/04-common-header.png)

각 프로젝트 폴더는 솔루션 폴더 바로 아래에 있으므로, cpp 파일에서는 `#include "../Common/Socket.h"`로 포함합니다. C++ 과정 Chapter 24에서 본 것처럼 헤더 맨 위의 `#pragma once`가 같은 헤더를 두 번 포함하는 일을 막습니다.

`Common\Socket.h`를 아래로 채웁니다.

```cpp
#pragma once
#include <winsock2.h>
#include <ws2tcpip.h>
#pragma comment(lib, "ws2_32.lib")

// WSAStartup과 WSACleanup을 객체 수명에 묶는다
class WinsockScope
{
public:
    WinsockScope()
    {
        WSADATA wsaData;
        started = (WSAStartup(MAKEWORD(2, 2), &wsaData) == 0);
    }
    ~WinsockScope()
    {
        if (started)
        {
            WSACleanup();
        }
    }
    bool IsStarted() const { return started; }

    WinsockScope(const WinsockScope&) = delete;
    WinsockScope& operator=(const WinsockScope&) = delete;

private:
    bool started = false;
};

// SOCKET 하나를 맡아 소멸할 때 닫는다. 복사는 막고 이동만 허락한다
class Socket
{
public:
    Socket() = default;
    explicit Socket(SOCKET handle) : handle(handle) {}
    ~Socket() { Close(); }

    Socket(const Socket&) = delete;
    Socket& operator=(const Socket&) = delete;

    Socket(Socket&& other) noexcept : handle(other.handle)
    {
        other.handle = INVALID_SOCKET;
    }
    Socket& operator=(Socket&& other) noexcept
    {
        if (this != &other)
        {
            Close();
            handle = other.handle;
            other.handle = INVALID_SOCKET;
        }
        return *this;
    }

    SOCKET Get() const { return handle; }
    bool IsValid() const { return handle != INVALID_SOCKET; }

    void Close()
    {
        if (handle != INVALID_SOCKET)
        {
            closesocket(handle);
            handle = INVALID_SOCKET;
        }
    }

private:
    SOCKET handle = INVALID_SOCKET;
};
```

**코드 해석**
- `WinsockScope`: `main` 맨 앞에 지역 변수로 하나 만들어 두면, `main`이 어디서 끝나든 `WSACleanup`이 불립니다. 시작에 실패했는지는 `IsStarted()`로 확인합니다.
- `explicit Socket(SOCKET handle)`: `socket()`이나 `accept()`가 돌려준 값을 받아 맡습니다. `explicit`은 `SOCKET` 값이 모르는 사이에 `Socket`으로 바뀌는 일을 막습니다.
- `Socket(const Socket&) = delete;`: **복사를 막습니다.** 복사를 허락하면 같은 소켓 번호를 가진 객체가 둘이 되고, 둘 다 소멸할 때 같은 소켓을 두 번 닫습니다. C++ 과정 Chapter 22의 복사와 이동에서 본 문제입니다.
- `Socket(Socket&& other) noexcept`: **이동은 허락합니다.** 소켓 번호를 가져오고, 원래 객체는 `INVALID_SOCKET`으로 비워 둡니다. 빈 객체는 소멸해도 아무것도 닫지 않습니다.
- `operator=(Socket&& other)`: 이미 소켓을 맡고 있는 객체에 다른 소켓을 옮겨 오면, 원래 맡던 것을 먼저 닫고 가져옵니다.
- `Get()`: Winsock 함수에 넘길 원래 `SOCKET` 값을 꺼냅니다. 맡기기만 하고 닫는 책임은 넘기지 않습니다.
- `#pragma comment(lib, "ws2_32.lib")`도 헤더에 넣었으므로, 이 헤더를 포함하는 프로젝트는 따로 연결 설정을 하지 않아도 됩니다.

### 04-3 채팅 서버

에코 서버는 받은 말을 **보낸 사람에게만** 돌려줬습니다. 채팅 서버는 받은 말을 **모두에게** 보냅니다. 모두에게 보내는 일을 **브로드캐스트**라고 합니다. 들어오고 나갈 때도 알림을 모두에게 보냅니다.

`ChatServer.cpp`를 아래로 채웁니다.

```cpp
#include "../Common/Socket.h"
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct ChatUser
{
    Socket sock;
    int id;
};

void Broadcast(vector<ChatUser>& users, const string& text)
{
    for (ChatUser& user : users)
    {
        send(user.sock.Get(), text.c_str(), (int)text.size(), 0);
    }
}

int main()
{
    WinsockScope winsock;
    if (!winsock.IsStarted())
    {
        cout << "Winsock 시작 실패" << endl;
        return 1;
    }

    Socket listenSocket(socket(AF_INET, SOCK_STREAM, IPPROTO_TCP));
    sockaddr_in addr = {};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(7777);
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    if (bind(listenSocket.Get(), (sockaddr*)&addr, sizeof(addr)) == SOCKET_ERROR)
    {
        cout << "bind 실패: " << WSAGetLastError() << endl;
        return 1;
    }
    listen(listenSocket.Get(), SOMAXCONN);
    cout << "채팅 서버 시작 (포트 7777)" << endl;

    vector<ChatUser> users;
    int nextId = 1;

    while (true)
    {
        fd_set readSet;
        FD_ZERO(&readSet);
        FD_SET(listenSocket.Get(), &readSet);
        for (const ChatUser& user : users)
        {
            FD_SET(user.sock.Get(), &readSet);
        }

        if (select(0, &readSet, nullptr, nullptr, nullptr) == SOCKET_ERROR)
        {
            cout << "select 실패: " << WSAGetLastError() << endl;
            break;
        }

        if (FD_ISSET(listenSocket.Get(), &readSet))
        {
            Socket newSocket(accept(listenSocket.Get(), nullptr, nullptr));
            if (newSocket.IsValid())
            {
                int id = nextId++;
                Broadcast(users, "[알림] " + to_string(id) + "번 님이 들어왔습니다.");
                users.push_back({ move(newSocket), id });
                cout << "[" << id << "] 접속 (지금 " << users.size() << "명)" << endl;
            }
        }

        for (size_t i = 0; i < users.size(); )
        {
            if (!FD_ISSET(users[i].sock.Get(), &readSet))
            {
                i++;
                continue;
            }

            char buffer[512];
            int received = recv(users[i].sock.Get(), buffer, sizeof(buffer), 0);
            if (received <= 0)
            {
                int id = users[i].id;
                users.erase(users.begin() + i);
                cout << "[" << id << "] 연결 끊김 (지금 " << users.size() << "명)" << endl;
                Broadcast(users, "[알림] " + to_string(id) + "번 님이 나갔습니다.");
                continue;
            }

            string text = to_string(users[i].id) + "번: " + string(buffer, received);
            cout << text << endl;
            Broadcast(users, text);
            i++;
        }
    }
    return 0;
}
```

**코드 해석**
- `struct ChatUser { Socket sock; int id; };`: Chapter 03의 `Client`와 같지만 소켓을 `Socket` 객체로 들고 있습니다. `Socket`이 복사를 막았으므로 `ChatUser`도 저절로 복사가 막히고 이동만 됩니다.
- `users.push_back({ move(newSocket), id });`: `newSocket`을 이동으로 넣습니다. `move` 없이 넣으면 복사가 막혀 있어 컴파일 오류가 납니다. 이동한 뒤 `newSocket`은 비어 있으므로, `if` 블록이 끝나 소멸해도 손님 소켓은 닫히지 않습니다.
- `users.erase(users.begin() + i);`: 손님이 떠나면 목록에서 지우기만 합니다. 지워지는 `ChatUser`의 `Socket` 소멸자가 `closesocket`을 불러 줍니다. Chapter 03에 있던 `closesocket` 줄이 사라졌습니다.
- `Broadcast(users, text)`: 목록의 모든 사람에게 보냅니다. 보낸 사람 자신도 받으므로, 내가 한 말이 내 화면에도 찍혀 잘 전해졌는지 알 수 있습니다.
- 새 손님은 알림을 **먼저 보내고** 목록에 넣습니다. 그래서 들어온 본인은 "들어왔습니다" 알림을 받지 않고, 먼저 와 있던 사람만 받습니다.
- `main` 안에 `closesocket`과 `WSACleanup`이 하나도 없습니다. `listenSocket`, `users`, `winsock`이 `main`이 끝날 때 차례로 소멸하며 정리합니다.

### 04-4 입력과 받기를 동시에

채팅 클라이언트는 에코 클라이언트처럼 "보내고 → 답 기다리기"로 만들 수 없습니다. 남의 말은 내가 아무것도 보내지 않아도 아무 때나 오기 때문입니다. 그런데 `getline(cin, line)`은 내가 엔터를 칠 때까지, `recv`는 데이터가 올 때까지 멈춥니다. 한 줄의 흐름에서 둘을 같이 기다릴 수는 없습니다.

그래서 **흐름을 둘로** 나눕니다. 프로그램 안에서 동시에 도는 실행 흐름 하나를 **스레드**라고 합니다. `main`이 도는 흐름이 메인 스레드이고, `std::thread`로 새 스레드를 만들면 함수 하나가 메인 스레드와 동시에 돕니다.

| 스레드 | 하는 일 | 멈추는 곳 |
|---|---|---|
| 메인 스레드 | 키보드 입력을 받아 보낸다 | `getline` |
| 받기 스레드 | 서버가 보낸 것을 받아 찍는다 | `recv` |

`ChatClient.cpp`를 아래로 채웁니다.

```cpp
#include "../Common/Socket.h"
#include <iostream>
#include <string>
#include <thread>
using namespace std;

void ReceiveLoop(SOCKET sock)
{
    char buffer[512];
    while (true)
    {
        int received = recv(sock, buffer, sizeof(buffer), 0);
        if (received <= 0)
        {
            cout << "[서버와 연결이 끊겼습니다]" << endl;
            return;
        }
        cout << string(buffer, received) << endl;
    }
}

int main()
{
    WinsockScope winsock;
    if (!winsock.IsStarted())
    {
        return 1;
    }

    Socket sock(socket(AF_INET, SOCK_STREAM, IPPROTO_TCP));
    sockaddr_in serverAddr = {};
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_port = htons(7777);
    inet_pton(AF_INET, "127.0.0.1", &serverAddr.sin_addr);

    if (connect(sock.Get(), (sockaddr*)&serverAddr, sizeof(serverAddr)) == SOCKET_ERROR)
    {
        cout << "서버에 접속할 수 없습니다: " << WSAGetLastError() << endl;
        return 1;
    }
    cout << "채팅 서버에 접속했습니다. 빈 줄을 입력하면 끝납니다." << endl;

    thread receiver(ReceiveLoop, sock.Get());

    string line;
    while (getline(cin, line))
    {
        if (line.empty())
        {
            break;
        }
        send(sock.Get(), line.c_str(), (int)line.size(), 0);
    }

    shutdown(sock.Get(), SD_BOTH);
    receiver.join();
    return 0;
}
```

**코드 해석**
- `#include <thread>`: `std::thread`가 들어 있는 헤더입니다.
- `thread receiver(ReceiveLoop, sock.Get());`: 새 스레드를 만들어 `ReceiveLoop(sock.Get())`를 돌립니다. 이 줄은 기다리지 않고 바로 다음 줄로 넘어가, 메인 스레드는 입력 반복을 시작합니다. 이제 두 반복이 동시에 돕니다.
- `ReceiveLoop`: `recv`로 받은 것을 그대로 찍고, 0 이하를 받으면 끝납니다.
- `while (getline(cin, line))`: 빈 줄이면 반복을 나옵니다. 콘솔 창을 닫아 입력이 끝나도 `getline`이 실패해 반복을 나옵니다.
- `shutdown(sock.Get(), SD_BOTH);`: 연결을 끊겠다고 알립니다. 받기 스레드는 `recv`에서 멈춰 있는데, `shutdown`을 하면 그 `recv`가 0 이하를 돌려받아 반복을 나옵니다.
- `receiver.join();`: 받기 스레드가 끝날 때까지 기다립니다. `join`하지 않은 스레드 객체가 소멸하면 프로그램이 강제로 꺼지므로, 스레드를 만들었으면 반드시 `join`합니다.
- 내가 끝낼 때도 받기 스레드가 `[서버와 연결이 끊겼습니다]`를 찍습니다. 받기 스레드 입장에서는 이유와 상관없이 연결이 끊긴 것이기 때문입니다.

> 두 스레드가 같은 콘솔에 찍으므로, 글자를 입력하는 도중에 남의 말이 도착하면 입력하던 줄 사이에 끼어 보입니다. 입력한 내용은 그대로 남아 있으니 엔터를 치면 정상으로 보내집니다. 콘솔 프로그램의 한계이고, 화면을 직접 그리는 게임에서는 생기지 않습니다.

### 04-5 여러 창으로 시험하기

1. `ChatServer`를 새 인스턴스로 켠다.
2. `ChatClient`를 새 인스턴스로 두 번 켜서 창 A(1번), B(2번)를 만든다.
3. A에서 `안녕`을 입력하고, B에서 `반가워`를 입력한다.
4. A에서 빈 줄을 입력해 끝낸다.

**예상 출력** (클라이언트 B 창)

```text
채팅 서버에 접속했습니다. 빈 줄을 입력하면 끝납니다.
1번: 안녕
반가워
2번: 반가워
[알림] 1번 님이 나갔습니다.
```

**예상 출력** (서버 창)

```text
채팅 서버 시작 (포트 7777)
[1] 접속 (지금 1명)
[2] 접속 (지금 2명)
1번: 안녕
2번: 반가워
[1] 연결 끊김 (지금 1명)
```

![콘솔 창 세 개: 1 서버 창, 2 클라이언트 A, 3 클라이언트 B에 상대의 말과 나갔다는 알림이 찍힌 모습](./img/04-chat-three-windows.png)

B 창의 `반가워` 줄은 내가 입력한 줄이고, `2번: 반가워`는 서버가 모두에게 돌려준 줄입니다.

### 04-6 recv 한 번은 말 한 마디가 아니다

지금 서버는 `recv`를 한 번 할 때마다 그것을 말 한 마디로 여기고 `1번: `을 붙여 보냅니다. 정말 그래도 되는지 시험해 봅시다. `ChatServer.cpp`의 손님 반복에서 받는 배열 크기를 잠깐 4로 줄입니다.

```cpp
char buffer[4];
```

서버를 다시 켜고 클라이언트 하나에서 `abcdefghij`를 입력합니다.

**예상 출력** (서버 창)

```text
1번: abcd
1번: efgh
1번: ij
```

클라이언트 창은 실행할 때마다 다릅니다. 세 줄로 따로 찍히기도 하고, 아래처럼 뒤의 둘이 한 줄에 붙어 찍히기도 합니다. 세 줄로 따로 찍혔다면 `abcdefghij`를 몇 번 더 입력해 봅니다.

**예상 출력** (클라이언트 창, 붙어 찍힌 경우)

```text
abcdefghij
1번: abcd
1번: efgh1번: ij
```

두 가지 일이 일어납니다.

- **나뉘어 왔다**: 클라이언트는 `send`를 한 번 했는데, 서버는 `recv`를 세 번 해서 받았습니다. 서버는 이것을 세 마디로 여겨 `1번: `을 세 번 붙였습니다.
- **붙어 왔다**: 서버는 `send`를 세 번 했는데, 클라이언트는 `recv` 한 번에 둘을 한꺼번에 받아 한 줄로 찍었습니다. 서버가 보낸 조각이 클라이언트의 `recv`보다 먼저 쌓여 있으면 이렇게 붙습니다.

Chapter 01-3의 표에서 TCP는 "이어진 물줄기"라고 했습니다. TCP는 보낸 **바이트의 순서**는 지키지만, `send`를 몇 번 불렀는지는 기억하지 않습니다. 배열이 512바이트일 때는 짧은 채팅이 대개 한 번에 와서 문제가 안 보였을 뿐, 말이 길어지거나 네트워크가 바쁘면 언제든 나뉘고 붙습니다. 한글은 한 글자가 여러 바이트라서, 나뉜 자리가 글자 한가운데면 깨진 글자가 찍히기도 합니다.

확인했으면 배열 크기를 512로 되돌립니다. 이 문제는 다음 장에서 **메시지 경계**를 정해 해결합니다.

이 장에서는 RAII 소켓 클래스, 모두에게 보내는 채팅 서버, 스레드로 입력과 받기를 동시에 하는 클라이언트까지입니다.

### 연습문제

**문제 1**
- 문제: 서버가 말을 브로드캐스트할 때 **보낸 사람은 빼고** 보내게 하세요.
- 입력: 1번이 `hi`를 보낸다
- 출력: 2번 창에만 `1번: hi`가 찍히고 1번 창에는 찍히지 않는다
- 조건: `Broadcast`에 `int exceptId` 인자를 더하고, 입장·퇴장 알림에는 `0`을 넘길 것

**문제 2**
- 문제: 아래 코드가 왜 컴파일되지 않는지 설명하세요.
  ```cpp
  Socket a(socket(AF_INET, SOCK_STREAM, IPPROTO_TCP));
  Socket b = a;
  ```
- 입력: 없음
- 출력: 한두 문장의 설명
- 조건: 컴파일이 되게 고친 코드도 한 줄 적을 것

**문제 3**
- 문제: 손님이 `/who`를 보내면 서버가 **그 손님에게만** 지금 접속한 사람 수를 알려 주게 하세요.
- 입력: 2명이 접속한 상태에서 1번이 `/who`를 보낸다
- 출력: 1번 창에만 `[알림] 지금 2명 접속 중`
- 조건: `/who`는 다른 사람에게 브로드캐스트하지 말 것

### 정답 포인트
- 문제 1: `void Broadcast(vector<ChatUser>& users, const string& text, int exceptId)` 안에서 `if (user.id == exceptId) continue;`. 채팅은 `Broadcast(users, text, users[i].id)`
- 문제 2: `Socket`의 복사 생성자가 `delete`되어 있어서. 둘이 같은 소켓을 맡으면 두 번 닫히기 때문에 막아 두었다. `Socket b = move(a);`로 이동하면 된다
- 문제 3: 손님 반복에서 `received <= 0` 검사 바로 뒤, `string text = ...` 줄 앞에 `if (string(buffer, received) == "/who") { string reply = "[알림] 지금 " + to_string(users.size()) + "명 접속 중"; send(users[i].sock.Get(), reply.c_str(), (int)reply.size(), 0); i++; continue; }`를 넣는다
- 공통: 자원은 객체에 맡기고 복사는 막고 이동만 한다. 입력과 받기처럼 동시에 기다릴 일은 스레드를 나누고, 만든 스레드는 `join`한다

---

[<< 이전 문서](./03-select-multi-client.md) / [다음 문서 >>](./05-packet-protocol.md)

[상위 문서로 돌아가기](./README.md)
