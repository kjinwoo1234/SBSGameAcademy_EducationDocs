# Chapter 05 메시지 경계와 패킷

## 학습 목표
- TCP에서 메시지 경계를 정하는 두 방법(구분 문자, 길이 머리말)을 비교할 수 있다.
- "크기 + 종류 + 내용"으로 된 패킷 형식을 정하고, 머리말을 네트워크 바이트 순서로 보낼 수 있다.
- 받은 바이트를 모아 두었다가 패킷이 다 찼을 때만 꺼내는 `PacketReader`를 만들 수 있다.
- 서버가 패킷 종류마다 할 일을 나누고, 잘못된 패킷을 보낸 손님을 내보낼 수 있다.

## 본문

Chapter 04-6에서 `send` 한 번이 `recv` 여러 번으로 나뉘고, `send` 여러 번이 `recv` 한 번에 붙어 오는 것을 보았습니다. 받는 쪽이 "어디까지가 한 마디인지" 알 수 있게, 보내는 쪽과 받는 쪽이 **약속**을 정해야 합니다. 이 약속을 **프로토콜**이라고 합니다.

### 05-1 경계를 정하는 두 방법

| 방법 | 생각 | 좋은 점 | 아쉬운 점 |
|---|---|---|---|
| 구분 문자 | 메시지 끝에 줄바꿈 같은 약속한 글자를 붙인다 | 사람이 읽기 쉽다 | 내용 안에 그 글자가 있으면 안 된다. 끝 글자가 나올 때까지 한 글자씩 찾아야 한다 |
| 길이 머리말 | 메시지 앞에 "이 메시지는 몇 바이트다"를 먼저 적는다 | 어떤 바이트든 내용에 넣을 수 있다. 몇 바이트를 더 기다릴지 바로 안다 | 사람이 눈으로 읽기 어렵다 |

C# 소켓 과정은 줄바꿈을 구분 문자로 썼습니다. 이 과정은 게임 서버에서 흔히 쓰는 **길이 머리말**을 씁니다. 위치나 체력 같은 숫자를 그대로 바이트로 보내려면, 내용 안에 어떤 바이트가 와도 괜찮아야 하기 때문입니다.

### 05-2 패킷 형식 정하기

보내는 덩어리 하나를 이 과정에서는 **패킷**이라고 부르겠습니다. 패킷은 4바이트 **머리말**과 그 뒤의 **내용**으로 이루어집니다.

```text
| size (2바이트) | type (2바이트) | body (size - 4 바이트) |
|<------------- 머리말 ------------>|
```

| 칸 | 크기 | 뜻 |
|---|---|---|
| `size` | 2바이트 | 머리말까지 합친 패킷 **전체** 바이트 수. 받는 쪽은 이 숫자만큼 모일 때까지 기다린다 |
| `type` | 2바이트 | 무슨 패킷인지. 아래 표의 번호 |
| `body` | 나머지 | 내용. 이 장에서는 글자 |

| 번호 | 이름 | 방향 | 내용 |
|---|---|---|---|
| 1 | `PACKET_NICK` | 클라이언트 → 서버 | 쓰고 싶은 이름 |
| 2 | `PACKET_CHAT` | 클라이언트 → 서버 | 채팅 한 줄 |
| 3 | `PACKET_MESSAGE` | 서버 → 클라이언트 | 화면에 찍을 글 |

`size`와 `type`은 2바이트 숫자이므로 Chapter 01-7의 약속대로 **`htons`로 바꿔 보내고 `ntohs`로 바꿔 읽습니다.**

패킷 하나의 크기는 최대 1024바이트로 정합니다. `size` 칸으로는 65535까지 적을 수 있지만, 서버가 상한을 정해 두지 않으면 고장 난 클라이언트가 "60000바이트짜리 패킷"이라고 적고 보내지 않아 서버가 끝없이 기다리거나 메모리를 쓰게 됩니다.

### 05-3 Packet.h 만들기

패킷을 보내고 읽는 코드는 서버와 클라이언트가 함께 씁니다. `Common` 폴더에 `Packet.h`를 만들고, Chapter 04-2처럼 `ChatServer`와 `ChatClient` 두 프로젝트의 헤더 파일에 넣습니다. `Packet.h`는 같은 폴더의 `Socket.h`를 포함하므로 `#include "Socket.h"`로 적습니다.

```cpp
#pragma once
#include "Socket.h"
#include <cstdint>
#include <cstring>
#include <string>

enum PacketType : uint16_t
{
    PACKET_NICK = 1,     // 클라이언트 → 서버: 이름 정하기
    PACKET_CHAT = 2,     // 클라이언트 → 서버: 채팅 한 줄
    PACKET_MESSAGE = 3,  // 서버 → 클라이언트: 화면에 찍을 글
};

struct PacketHeader
{
    uint16_t size;  // 머리말까지 합친 패킷 전체 바이트 수
    uint16_t type;  // PacketType
};

const int HEADER_SIZE = sizeof(PacketHeader);
const int MAX_PACKET_SIZE = 1024;

// length 바이트를 다 보낼 때까지 send를 되풀이한다
inline bool SendAll(SOCKET sock, const char* data, int length)
{
    int sent = 0;
    while (sent < length)
    {
        int result = send(sock, data + sent, length - sent, 0);
        if (result == SOCKET_ERROR)
        {
            return false;
        }
        sent += result;
    }
    return true;
}

inline bool SendPacket(SOCKET sock, uint16_t type, const std::string& body)
{
    int totalSize = HEADER_SIZE + (int)body.size();
    if (totalSize > MAX_PACKET_SIZE)
    {
        return false;
    }

    PacketHeader header;
    header.size = htons((uint16_t)totalSize);
    header.type = htons(type);

    std::string packet((const char*)&header, HEADER_SIZE);
    packet += body;
    return SendAll(sock, packet.data(), (int)packet.size());
}

// 받은 바이트를 모아 두었다가 패킷이 다 차면 하나씩 꺼내 준다
class PacketReader
{
public:
    void Append(const char* data, int length)
    {
        buffer.append(data, length);
    }

    // 완성된 패킷이 있으면 type과 body를 채우고 true
    bool TryGet(uint16_t& type, std::string& body)
    {
        if ((int)buffer.size() < HEADER_SIZE)
        {
            return false;
        }

        PacketHeader header;
        memcpy(&header, buffer.data(), HEADER_SIZE);
        int size = ntohs(header.size);
        if (size < HEADER_SIZE || size > MAX_PACKET_SIZE)
        {
            broken = true;
            return false;
        }
        if ((int)buffer.size() < size)
        {
            return false;
        }

        type = ntohs(header.type);
        body = buffer.substr(HEADER_SIZE, size - HEADER_SIZE);
        buffer.erase(0, size);
        return true;
    }

    bool IsBroken() const { return broken; }

private:
    std::string buffer;
    bool broken = false;
};
```

**코드 해석**
- `enum PacketType : uint16_t`: 패킷 번호에 이름을 붙입니다. `: uint16_t`는 이 열거형을 2바이트 정수로 다룬다는 뜻입니다. `uint16_t`, `uint32_t`처럼 크기가 이름에 적힌 정수는 `<cstdint>`에 있고, 컴퓨터가 달라도 크기가 같아 네트워크로 보낼 숫자에 씁니다.
- `struct PacketHeader`: 머리말 4바이트를 구조체로 정합니다. 2바이트 칸 두 개라 구조체 크기도 정확히 4바이트입니다.
- `SendAll`: `send`는 넘긴 바이트를 **다 보내지 못하고** 일부만 보냈다고 돌려줄 수 있습니다. 그래서 보낸 바이트 수를 더해 가며 남은 부분을 다시 보냅니다. 짧은 채팅에서는 거의 생기지 않지만, 보내는 쪽 운영체제가 바쁠 때를 대비한 기본 습관입니다.
- `SendPacket`: 머리말을 채워 내용 앞에 붙이고 `SendAll`로 보냅니다. `string((const char*)&header, HEADER_SIZE)`는 구조체의 메모리 4바이트를 그대로 문자열로 만듭니다. 상한을 넘으면 보내지 않고 `false`를 돌려줍니다.
- `PacketReader::Append`: `recv`로 받은 바이트를 `buffer` 뒤에 이어 붙이기만 합니다. 나뉘어 온 조각이 여기서 다시 이어집니다.
- `PacketReader::TryGet`: 모인 바이트가 4바이트 이상이면 머리말을 `memcpy`로 꺼내 `size`를 읽습니다. 모인 양이 `size`보다 적으면 아직 다 오지 않은 것이니 `false`를 돌려주고 다음 `recv`를 기다립니다. 다 모였으면 내용을 꺼내고, 쓴 만큼 `buffer` 앞에서 지웁니다. 남은 바이트는 다음 패킷의 앞부분입니다.
- `memcpy(&header, buffer.data(), HEADER_SIZE)`: 문자열 안의 바이트를 구조체로 복사합니다. 문자열 주소를 `PacketHeader*`로 바꿔 바로 읽어도 대개 동작하지만, CPU에 따라 주소가 맞지 않아 문제가 생길 수 있어 복사해서 읽습니다.
- `broken`: `size`가 4보다 작거나 상한보다 크면 약속을 어긴 패킷입니다. 더 읽어도 경계를 찾을 수 없으므로 고장 표시를 하고, 받는 쪽이 연결을 끊게 합니다.

`recv` 한 번에 패킷이 몇 개 들어 있을지 모르므로, `TryGet`은 **`while`로 꺼낼 수 있는 만큼** 꺼냅니다.

```cpp
reader.Append(buffer, received);
while (reader.TryGet(type, body))
{
    // 패킷 하나 처리
}
```

| `recv`로 온 것 | `TryGet` 결과 |
|---|---|
| 패킷 반 개 | 0번 꺼냄. 다음 `recv`의 나머지 반과 합쳐진다 |
| 패킷 딱 한 개 | 1번 꺼냄 |
| 패킷 두 개 반 | 2번 꺼냄. 남은 반 개는 `buffer`에 남는다 |

### 05-4 패킷으로 말하는 채팅 서버

`ChatServer.cpp`를 아래로 바꿉니다. 이번에는 손님이 처음에 **이름**을 정하고, 이름을 정한 사람만 채팅할 수 있습니다.

```cpp
#include "../Common/Packet.h"
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct ChatUser
{
    Socket sock;
    int id = 0;
    string name;
    PacketReader reader;
};

void Broadcast(vector<ChatUser>& users, const string& text)
{
    for (ChatUser& user : users)
    {
        if (!user.name.empty())
        {
            SendPacket(user.sock.Get(), PACKET_MESSAGE, text);
        }
    }
}

// 패킷 하나를 처리한다. false를 돌려주면 그 사용자를 내보낸다
bool HandlePacket(vector<ChatUser>& users, ChatUser& user, uint16_t type, const string& body)
{
    switch (type)
    {
    case PACKET_NICK:
        if (!user.name.empty())
        {
            SendPacket(user.sock.Get(), PACKET_MESSAGE, "이름은 한 번만 정할 수 있습니다.");
            return true;
        }
        if (body.empty() || body.size() > 20)
        {
            SendPacket(user.sock.Get(), PACKET_MESSAGE, "이름은 1~20바이트여야 합니다.");
            return true;
        }
        user.name = body;
        cout << "[" << user.id << "] 이름: " << body << endl;
        Broadcast(users, "[알림] " + body + " 님이 들어왔습니다.");
        return true;

    case PACKET_CHAT:
        if (user.name.empty())
        {
            SendPacket(user.sock.Get(), PACKET_MESSAGE, "먼저 이름을 정하세요.");
            return true;
        }
        cout << user.name << ": " << body << endl;
        Broadcast(users, user.name + ": " + body);
        return true;

    default:
        cout << "[" << user.id << "] 알 수 없는 패킷 " << type << endl;
        return false;
    }
}

int main()
{
    WinsockScope winsock;
    if (!winsock.IsStarted())
    {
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
                ChatUser user;
                user.sock = move(newSocket);
                user.id = nextId++;
                cout << "[" << user.id << "] 접속" << endl;
                users.push_back(move(user));
            }
        }

        for (size_t i = 0; i < users.size(); )
        {
            ChatUser& user = users[i];
            if (!FD_ISSET(user.sock.Get(), &readSet))
            {
                i++;
                continue;
            }

            bool keep = true;
            char buffer[512];
            int received = recv(user.sock.Get(), buffer, sizeof(buffer), 0);
            if (received <= 0)
            {
                keep = false;
            }
            else
            {
                user.reader.Append(buffer, received);
                uint16_t type;
                string body;
                while (keep && user.reader.TryGet(type, body))
                {
                    keep = HandlePacket(users, user, type, body);
                }
                if (user.reader.IsBroken())
                {
                    cout << "[" << user.id << "] 잘못된 크기의 패킷" << endl;
                    keep = false;
                }
            }

            if (!keep)
            {
                string name = user.name;
                cout << "[" << user.id << "] 연결 끊김" << endl;
                users.erase(users.begin() + i);
                if (!name.empty())
                {
                    Broadcast(users, "[알림] " + name + " 님이 나갔습니다.");
                }
                continue;
            }
            i++;
        }
    }
    return 0;
}
```

**코드 해석**
- `struct ChatUser`: 이름과 그 손님 전용 `PacketReader`가 늘었습니다. 손님마다 반쯤 받은 패킷이 따로 있으므로 리더도 손님마다 하나씩 둡니다.
- `HandlePacket`: 패킷 종류마다 할 일을 `switch`로 나눕니다. 처리한 뒤 손님을 계속 둘지(`true`), 내보낼지(`false`)를 돌려줍니다.
- `PACKET_NICK`: 이미 이름이 있거나 길이가 맞지 않으면 그 손님에게만 안내를 보냅니다. 길이는 **바이트** 기준입니다. 한글은 한 글자가 2\~3바이트이므로 20바이트면 한글 6\~10글자쯤입니다.
- `PACKET_CHAT`: 이름이 없으면 "먼저 이름을 정하세요"를 보내고, 있으면 `이름: 내용`을 모두에게 보냅니다.
- `default`: 모르는 번호의 패킷은 약속을 어긴 것이므로 내보냅니다. 서버는 **받은 것을 믿지 않고 검사합니다.** 클라이언트 프로그램은 누구든 고쳐서 이상한 패킷을 보낼 수 있기 때문입니다.
- `Broadcast`: 이름을 정한 사람에게만 보냅니다. 이름을 정하기 전의 손님은 아직 대화방에 들어오지 않은 것으로 칩니다.
- 손님 반복: `recv` → `Append` → `while (TryGet)` → `HandlePacket` 순서입니다. `keep`이 `false`가 되면 반복을 멈추고 그 손님을 지웁니다.
- `string name = user.name;`: `erase` 뒤에는 `user` 참조를 쓸 수 없으므로 이름을 먼저 꺼내 둡니다. Chapter 03-3의 `id`와 같은 이유입니다.

### 05-5 패킷으로 말하는 클라이언트

`ChatClient.cpp`를 아래로 바꿉니다.

```cpp
#include "../Common/Packet.h"
#include <iostream>
#include <string>
#include <thread>
using namespace std;

void ReceiveLoop(SOCKET sock)
{
    PacketReader reader;
    char buffer[512];
    while (true)
    {
        int received = recv(sock, buffer, sizeof(buffer), 0);
        if (received <= 0)
        {
            cout << "[서버와 연결이 끊겼습니다]" << endl;
            return;
        }

        reader.Append(buffer, received);
        uint16_t type;
        string body;
        while (reader.TryGet(type, body))
        {
            if (type == PACKET_MESSAGE)
            {
                cout << body << endl;
            }
        }
        if (reader.IsBroken())
        {
            cout << "[서버가 잘못된 패킷을 보냈습니다]" << endl;
            return;
        }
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

    cout << "이름: ";
    string name;
    getline(cin, name);
    SendPacket(sock.Get(), PACKET_NICK, name);
    cout << "빈 줄을 입력하면 끝납니다." << endl;

    thread receiver(ReceiveLoop, sock.Get());

    string line;
    while (getline(cin, line))
    {
        if (line.empty())
        {
            break;
        }
        if (!SendPacket(sock.Get(), PACKET_CHAT, line))
        {
            cout << "[보내지 못했습니다. 너무 길거나 연결이 끊겼습니다]" << endl;
        }
    }

    shutdown(sock.Get(), SD_BOTH);
    receiver.join();
    return 0;
}
```

**코드 해석**
- 접속하자마자 이름을 입력받아 `PACKET_NICK`으로 보냅니다.
- `ReceiveLoop`: 받기 스레드도 `PacketReader`로 패킷을 모아 꺼냅니다. `PACKET_MESSAGE`만 화면에 찍습니다.
- 입력 반복은 `PACKET_CHAT`으로 보냅니다. 1020바이트가 넘는 줄은 `SendPacket`이 `false`를 돌려주므로 안내를 찍습니다.

### 05-6 실행해 보기

1. `ChatServer`를 켜고, `ChatClient`를 두 번 켠다.
2. 첫 창에 이름 `철수`, 둘째 창에 이름 `영희`를 입력한다.
3. 영희 창에서 `hi`, 철수 창에서 `안녕 영희`를 입력한다.

**예상 출력** (영희 창)

```text
이름: 영희
빈 줄을 입력하면 끝납니다.
[알림] 영희 님이 들어왔습니다.
hi
영희: hi
철수: 안녕 영희
```

**예상 출력** (서버 창)

```text
채팅 서버 시작 (포트 7777)
[1] 접속
[2] 접속
[1] 이름: 철수
[2] 이름: 영희
영희: hi
철수: 안녕 영희
```

Chapter 04-6처럼 서버의 받는 배열을 `char buffer[4];`로 줄여 다시 해 보세요. 이번에는 `recv`가 몇 번으로 나뉘든 `철수: 안녕 영희`가 **한 줄로** 정확히 찍힙니다. `PacketReader`가 조각을 모았다가 `size`만큼 찼을 때만 꺼내기 때문입니다. 확인했으면 512로 되돌립니다.

![콘솔 창 세 개: 1 서버 창, 2 철수 창, 3 영희 창에 이름 붙은 채팅이 찍힌 모습](./img/05-packet-chat.png)

### 05-7 글자를 보낼 때 알아 둘 것

이 장의 패킷은 글자를 **바이트 그대로** 보냅니다. 콘솔에서 입력한 한글은 Windows 콘솔의 기본 글자 방식으로 바이트가 만들어지고, 받는 쪽 콘솔도 같은 방식으로 읽기 때문에 같은 PC나 같은 설정의 PC끼리는 문제없이 보입니다. 서로 다른 글자 방식을 쓰는 프로그램끼리 통신하려면 UTF-8처럼 한 가지 방식을 약속해 맞춰야 합니다. 게임 엔진과 웹은 보통 UTF-8을 씁니다.

이 장에서는 길이 머리말로 메시지 경계를 정하고, 패킷 종류마다 할 일을 나누는 채팅까지입니다. 다음 장에서는 연결 없이 보내는 UDP로 캐릭터 위치를 주고받습니다.

### 연습문제

**문제 1**
- 문제: 패킷 종류 `PACKET_WHISPER = 4`를 더해 귓속말을 만드세요. 내용은 `받는사람|할말` 모양입니다.
- 입력: 철수가 `/w 영희|비밀이야`를 입력한다
- 출력: 영희 창에만 `(귓속말) 철수: 비밀이야`, 받는 사람이 없으면 철수 창에 `영희 님은 접속해 있지 않습니다.`
- 조건: 클라이언트는 `/w `로 시작하는 줄을 `PACKET_WHISPER`로 보낸다. 서버는 `body.find('|')`로 나눌 것

**문제 2**
- 문제: 서버의 `PACKET_CHAT` 처리에서, 같은 손님이 1초에 3번보다 많이 말하면 그 말을 버리고 `너무 빠릅니다.`를 보내게 하세요.
- 입력: 한 손님이 1초 안에 4줄을 보낸다
- 출력: 넷째 줄은 브로드캐스트되지 않고 그 손님에게 `너무 빠릅니다.`
- 조건: `ChatUser`에 마지막 1초가 시작된 시각과 그 1초 동안 말한 수를 둘 것. 시각은 아래 세 줄처럼 `<chrono>`로 다룬다. 맨 위에 `#include <chrono>`를 적고, 시각을 담는 변수는 `chrono::steady_clock::time_point` 자료형으로 만들며, 두 시각의 차를 `chrono::seconds(1)`과 비교해 1초가 지났는지 본다
  ```cpp
  chrono::steady_clock::time_point start = chrono::steady_clock::now();
  auto now = chrono::steady_clock::now();
  bool passed = (now - start >= chrono::seconds(1));
  ```

**문제 3**
- 문제: 아래 바이트가 차례로 `Append`되었을 때 `TryGet`이 각각 몇 번 성공하는지 쓰세요. 숫자는 바이트 하나를 10진수로 쓴 것입니다.
  - 1회: `0 6 0 2`
  - 2회: `104 105 0 5`
  - 3회: `0 2 33`
- 입력: 위 세 번의 `Append`
- 출력: 각 회차 뒤 `TryGet`이 성공한 횟수와 꺼낸 내용
- 조건: 머리말의 `size`, `type`이 네트워크 바이트 순서인 것을 생각할 것

### 정답 포인트
- 문제 1: 서버 `case PACKET_WHISPER:`에서 `size_t bar = body.find('|');`로 `target = body.substr(0, bar)`, `text = body.substr(bar + 1)`. `bar == string::npos`이면 형식 안내. 이름이 `target`인 사용자를 찾아 그 사람에게만 `SendPacket`
- 문제 2: `if (now - user.windowStart >= chrono::seconds(1)) { user.windowStart = now; user.count = 0; } if (++user.count > 3) { SendPacket(..., "너무 빠릅니다."); return true; }`
- 문제 3: 1회 0번(4바이트 머리말만 있고 `size`는 6). 2회 1번, `type` 2(채팅) 내용 `hi`(104, 105). 남은 `0 5`는 다음 머리말의 앞 반쪽. 3회 1번, `size` 5 `type` 2 내용 `!`(33)
- 공통: 받은 바이트는 모아 두고, 머리말의 크기만큼 찼을 때만 꺼낸다. 숫자 칸은 `htons`로 보내고 `ntohs`로 읽는다. 서버는 받은 패킷을 검사한다

---

[<< 이전 문서](./04-raii-chat-server.md) / [다음 문서 >>](./06-udp-position.md)

[상위 문서로 돌아가기](./README.md)
