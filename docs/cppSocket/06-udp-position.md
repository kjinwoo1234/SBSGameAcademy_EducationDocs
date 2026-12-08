# Chapter 06 UDP로 위치 주고받기

## 학습 목표
- UDP 소켓을 만들고 `sendto`, `recvfrom`으로 연결 없이 주고받을 수 있다.
- 숫자 칸으로 된 고정 크기 패킷을 구조체로 정하고, 4바이트 숫자를 `htonl`/`ntohl`로 바꿔 보낼 수 있다.
- 순서 번호로 늦게 온 패킷을 버리고 빠진 패킷을 알아챌 수 있다.
- `select`의 기다리는 시간을 정해, 받기 스레드가 멈춰 있지 않고 주기적으로 깨어나게 만들 수 있다.

## 본문

Chapter 02~05의 채팅은 TCP였습니다. 이 장에서는 캐릭터 위치를 **UDP**로 보냅니다. 위치는 1초에 수십 번 새로 보내므로, 하나가 빠져도 곧 다음 위치가 옵니다. 빠진 것을 다시 보내느라 다음 위치까지 늦어지는 TCP보다, 빠지면 빠진 대로 두고 최신 위치만 쓰는 UDP가 액션 게임에 맞습니다.

### 06-1 TCP와 다른 점

| | TCP (Chapter 02~05) | UDP (이 장) |
|---|---|---|
| 소켓 만들기 | `SOCK_STREAM`, `IPPROTO_TCP` | `SOCK_DGRAM`, `IPPROTO_UDP` |
| 서버 준비 | `bind` → `listen` → `accept` | `bind`만 |
| 클라이언트 준비 | `connect` | 없음 |
| 보내기 | `send(소켓, ...)` | `sendto(소켓, ..., 받을 주소)` |
| 받기 | `recv(소켓, ...)` | `recvfrom(소켓, ..., 보낸 주소를 적을 곳)` |
| 손님 구분 | 손님마다 소켓이 따로 있다 | 소켓은 하나. **보낸 주소**로 누군지 가린다 |
| 경계 | 없다. 직접 정해야 한다 (Chapter 05) | `sendto` 한 번이 `recvfrom` 한 번으로 온다 |
| 연결 끊김 | `recv`가 0을 돌려준다 | 알 수 없다. 연결이란 것이 없다 |

UDP는 우편과 같습니다. 편지마다 받는 주소를 적어 보내고, 받는 쪽은 편지 봉투의 보낸 주소를 보고 누가 보냈는지 압니다. 편지는 빠질 수도, 늦게 도착할 수도 있지만, 편지 한 통이 찢어져 두 통으로 오거나 두 통이 붙어 오지는 않습니다.

### 06-2 위치 패킷 정하기

UDP는 경계가 있으므로 Chapter 05의 크기 머리말이 필요 없습니다. 대신 패킷 종류마다 크기가 정해진 구조체를 씁니다.

| 패킷 | 방향 | 칸 |
|---|---|---|
| `MovePacket` | 클라이언트 → 서버 | `seq` 순서 번호, `x`, `y` |
| `StatePacket` | 서버 → 클라이언트 | `id` 누구의 위치인지, `x`, `y` |

솔루션에 콘솔 앱 프로젝트 `UdpServer`와 `UdpClient`를 추가하고, `Common` 폴더에 `MovePacket.h`를 만들어 두 프로젝트에 넣습니다. Chapter 04-2와 같은 방법입니다.

```cpp
#pragma once
#include "Socket.h"
#include <cstdint>

// 클라이언트 → 서버: 내 위치
struct MovePacket
{
    uint32_t seq;  // 보낼 때마다 1씩 커지는 번호
    int32_t x;
    int32_t y;
};

// 서버 → 클라이언트: 누군가의 위치
struct StatePacket
{
    uint32_t id;
    int32_t x;
    int32_t y;
};
```

**코드 해석**
- 칸이 모두 4바이트 정수이므로 구조체 크기는 12바이트입니다. 받는 쪽은 받은 바이트 수가 12인지 확인해 엉뚱한 데이터를 거릅니다. 12바이트보다 큰 데이터그램은 바이트 수를 확인하기 전에 `recvfrom`이 `WSAEMSGSIZE` 오류로 실패하므로, 06-3 서버는 이 오류도 따로 건너뜁니다.
- `int32_t`는 음수도 담는 4바이트 정수입니다. 왼쪽, 아래로 가면 좌표가 음수가 됩니다.
- 위치를 `float`가 아니라 정수로 정한 것은 바이트 순서를 바꾸기 쉽게 하기 위해서입니다. 실제 게임에서 소수 위치가 필요하면 `x * 100`처럼 정수로 바꿔 보내고 받는 쪽에서 나누는 방법을 자주 씁니다.
- `seq`는 클라이언트가 보낼 때마다 1씩 늘리는 번호입니다. 06-5에서 씁니다.

### 06-3 UDP 위치 서버

`UdpServer.cpp`를 아래로 채웁니다. 서버는 받은 위치를 **보낸 사람을 뺀 모두에게** 전해 줍니다.

```cpp
#include "../Common/MovePacket.h"
#include <iostream>
#include <vector>
using namespace std;

struct Peer
{
    sockaddr_in addr;
    uint32_t id;
    uint32_t lastSeq;
};

bool SameAddress(const sockaddr_in& a, const sockaddr_in& b)
{
    return a.sin_addr.s_addr == b.sin_addr.s_addr && a.sin_port == b.sin_port;
}

int main()
{
    WinsockScope winsock;
    if (!winsock.IsStarted())
    {
        return 1;
    }

    Socket sock(socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP));
    sockaddr_in addr = {};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(7778);
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    if (bind(sock.Get(), (sockaddr*)&addr, sizeof(addr)) == SOCKET_ERROR)
    {
        cout << "bind 실패: " << WSAGetLastError() << endl;
        return 1;
    }
    cout << "UDP 위치 서버 시작 (포트 7778)" << endl;

    vector<Peer> peers;
    uint32_t nextId = 1;

    while (true)
    {
        MovePacket packet;
        sockaddr_in from = {};
        int fromLength = sizeof(from);
        int received = recvfrom(sock.Get(), (char*)&packet, sizeof(packet), 0, (sockaddr*)&from, &fromLength);
        if (received == SOCKET_ERROR)
        {
            int error = WSAGetLastError();
            if (error == WSAECONNRESET || error == WSAEMSGSIZE)
            {
                continue;
            }
            cout << "recvfrom 실패: " << error << endl;
            break;
        }
        if (received != sizeof(MovePacket))
        {
            continue;
        }

        Peer* sender = nullptr;
        for (Peer& peer : peers)
        {
            if (SameAddress(peer.addr, from))
            {
                sender = &peer;
            }
        }
        if (sender == nullptr)
        {
            peers.push_back({ from, nextId++, 0 });
            sender = &peers.back();
            cout << "[" << sender->id << "] 새 플레이어" << endl;
        }

        uint32_t seq = ntohl(packet.seq);
        int32_t x = (int32_t)ntohl((uint32_t)packet.x);
        int32_t y = (int32_t)ntohl((uint32_t)packet.y);

        if (seq <= sender->lastSeq)
        {
            cout << "[" << sender->id << "] 오래된 패킷 버림 (번호 " << seq << ", 마지막 " << sender->lastSeq << ")" << endl;
            continue;
        }
        if (seq > sender->lastSeq + 1)
        {
            cout << "[" << sender->id << "] 패킷 " << (seq - sender->lastSeq - 1) << "개 빠짐" << endl;
        }
        sender->lastSeq = seq;
        cout << "[" << sender->id << "] 번호 " << seq << " 위치 (" << x << ", " << y << ")" << endl;

        StatePacket state;
        state.id = htonl(sender->id);
        state.x = packet.x;
        state.y = packet.y;
        for (const Peer& peer : peers)
        {
            if (peer.id != sender->id)
            {
                sendto(sock.Get(), (const char*)&state, sizeof(state), 0, (const sockaddr*)&peer.addr, sizeof(peer.addr));
            }
        }
    }
    return 0;
}
```

**코드 해석**
- `socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)`: UDP 소켓입니다. `bind`로 7778 포트를 붙이면 바로 받을 수 있습니다. `listen`과 `accept`는 없습니다.
- `recvfrom(sock, (char*)&packet, sizeof(packet), 0, (sockaddr*)&from, &fromLength)`: 패킷 하나를 받아 `packet`에 담고, 보낸 사람의 주소와 포트를 `from`에 적습니다. 구조체 주소를 `char*`로 바꿔 넘기면 받은 바이트가 구조체 메모리에 그대로 들어갑니다.
- `WSAECONNRESET`이면 `continue`: Windows의 UDP에는 특이한 점이 있습니다. 서버가 이미 꺼진 클라이언트에게 `sendto`하면, 그 뒤의 `recvfrom`이 10054 오류로 실패합니다. 상대 PC가 "그 포트엔 아무도 없다"고 돌려준 알림 때문입니다. UDP에는 연결이 없으니 서버가 멈출 이유가 아니므로 무시하고 다음 패킷을 받습니다.
- `WSAEMSGSIZE`이면 `continue`: 받을 칸 `sizeof(packet)`인 12바이트보다 큰 데이터그램이 오면 `recvfrom`이 10040 오류로 실패하고, 12바이트를 넘는 부분은 버려집니다. 엉뚱한 프로그램이 큰 데이터를 보내도 서버가 꺼지지 않도록 이 패킷도 건너뜁니다. 12바이트보다 작은 데이터그램은 오류 없이 들어오므로 그 아래 `received != sizeof(MovePacket)` 검사가 거릅니다.
- `Peer`: UDP에는 손님마다 소켓이 없으므로, 보낸 주소로 손님을 구분합니다. 처음 보는 주소면 새 번호를 붙여 목록에 넣습니다.
- `SameAddress`: IP 주소와 포트가 둘 다 같아야 같은 손님입니다. 한 PC에서 클라이언트를 두 개 켜면 IP는 같고 포트만 다릅니다.
- `ntohl(packet.seq)`: 받은 4바이트 숫자를 내 순서로 바꿉니다. `x`, `y`는 부호 있는 정수라서 `(uint32_t)`로 바꿔 `ntohl`에 넣고, 결과를 다시 `(int32_t)`로 바꿉니다.
- `state.x = packet.x;`: 다른 사람에게 전할 때는 받은 값을 바꾸지 않고 그대로 넣습니다. 이미 네트워크 순서이기 때문입니다. `id`만 새로 `htonl`로 넣습니다.
- `sendto(..., (const sockaddr*)&peer.addr, sizeof(peer.addr))`: 받을 사람의 주소를 매번 적어 보냅니다.

### 06-4 UDP 위치 클라이언트

`UdpClient.cpp`를 아래로 채웁니다. 키보드로 `w`, `a`, `s`, `d`를 입력하면 한 칸씩 움직이고 위치를 보냅니다.

```cpp
#include "../Common/MovePacket.h"
#include <atomic>
#include <iostream>
#include <string>
#include <thread>
using namespace std;

atomic<bool> running(true);

void ReceiveLoop(SOCKET sock)
{
    while (running)
    {
        fd_set readSet;
        FD_ZERO(&readSet);
        FD_SET(sock, &readSet);
        timeval timeout = { 0, 200000 };  // 0.2초
        int ready = select(0, &readSet, nullptr, nullptr, &timeout);
        if (ready <= 0)
        {
            continue;
        }

        StatePacket state;
        int received = recvfrom(sock, (char*)&state, sizeof(state), 0, nullptr, nullptr);
        if (received != sizeof(StatePacket))
        {
            continue;
        }
        cout << ntohl(state.id) << "번 위치: (" << (int32_t)ntohl((uint32_t)state.x) << ", " << (int32_t)ntohl((uint32_t)state.y) << ")" << endl;
    }
}

bool SendMove(SOCKET sock, const sockaddr_in& server, uint32_t seq, int32_t x, int32_t y)
{
    MovePacket packet;
    packet.seq = htonl(seq);
    packet.x = (int32_t)htonl((uint32_t)x);
    packet.y = (int32_t)htonl((uint32_t)y);
    int sent = sendto(sock, (const char*)&packet, sizeof(packet), 0, (const sockaddr*)&server, sizeof(server));
    return sent == sizeof(packet);
}

int main()
{
    WinsockScope winsock;
    if (!winsock.IsStarted())
    {
        return 1;
    }

    Socket sock(socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP));
    sockaddr_in server = {};
    server.sin_family = AF_INET;
    server.sin_port = htons(7778);
    inet_pton(AF_INET, "127.0.0.1", &server.sin_addr);

    uint32_t seq = 1;
    int32_t x = 0;
    int32_t y = 0;
    SendMove(sock.Get(), server, seq, x, y);

    thread receiver(ReceiveLoop, sock.Get());
    cout << "w a s d로 움직입니다. skip은 번호 하나 건너뛰기, old는 옛 번호로 보내기, 빈 줄이면 끝납니다." << endl;

    string line;
    while (getline(cin, line))
    {
        if (line.empty())
        {
            break;
        }
        if (line == "skip")
        {
            seq++;
            continue;
        }
        if (line == "old")
        {
            SendMove(sock.Get(), server, seq - 1, x, y);
            continue;
        }
        if (line == "w") y++;
        else if (line == "s") y--;
        else if (line == "a") x--;
        else if (line == "d") x++;
        else continue;

        seq++;
        SendMove(sock.Get(), server, seq, x, y);
        cout << "내 위치: (" << x << ", " << y << ")" << endl;
    }

    running = false;
    receiver.join();
    return 0;
}
```

**코드 해석**
- 받기 스레드를 만들기 **전에** `SendMove`로 처음 위치를 한 번 보냅니다. Windows에서는 UDP 소켓이 아직 아무 데도 보내지 않아 포트가 없는 상태로 `recvfrom`을 부르면 실패합니다. 한 번 보내면 운영체제가 빈 포트를 붙여 주고, 그 뒤로는 받을 수 있습니다. 서버도 이 첫 패킷으로 나를 처음 알게 됩니다.
- `atomic<bool> running(true);`: 두 스레드가 함께 보는 변수입니다. 메인 스레드가 `false`로 바꾸면 받기 스레드가 그것을 보고 끝납니다. 여러 스레드가 함께 읽고 쓰는 값은 `<atomic>`의 `atomic`으로 감싸야 바뀐 값이 다른 스레드에 제대로 보입니다.
- 받기 스레드의 `select(0, &readSet, nullptr, nullptr, &timeout)`: Chapter 03에서는 마지막 인자를 `nullptr`로 주어 무언가 올 때까지 기다렸습니다. 이번에는 0.2초를 줍니다. 0.2초 안에 아무것도 오지 않으면 0을 돌려주고, 반복은 `running`을 다시 확인합니다. 그래서 받을 것이 없어도 받기 스레드가 0.2초마다 깨어나 "끝내라"는 신호를 볼 수 있습니다. `timeval`의 두 칸은 초와 마이크로초(100만분의 1초)입니다.
- `recvfrom(sock, ..., nullptr, nullptr)`: 클라이언트는 서버에게서만 받으므로 보낸 주소를 적을 곳을 넘기지 않습니다.
- Chapter 04의 TCP 클라이언트처럼 `shutdown`을 쓰지 않은 이유는, UDP에는 끊을 연결이 없어서 `shutdown`으로 받기 스레드를 깨울 수 없기 때문입니다.
- `skip`과 `old`는 06-5의 시험용 명령입니다.

### 06-5 순서 번호로 낡은 위치 버리기

UDP 패킷은 빠지기도 하고, 늦게 출발한 패킷이 먼저 도착하기도 합니다. 위치 1, 2, 3을 보냈는데 3, 2 순서로 도착하면, 서버가 받은 순서대로 쓰면 캐릭터가 3까지 갔다가 2로 **뒤로 튑니다.**

그래서 보낼 때마다 `seq`를 1씩 늘려 붙이고, 서버는 손님마다 마지막으로 쓴 번호(`lastSeq`)를 기억합니다.

| 받은 번호 | 서버가 하는 일 |
|---|---|
| `lastSeq + 1` | 정상. 위치를 쓰고 `lastSeq`를 바꾼다 |
| `lastSeq + 2` 이상 | 사이의 패킷이 빠졌다. 그래도 최신이므로 쓴다 |
| `lastSeq` 이하 | 이미 더 새로운 위치를 썼다. **버린다** |

같은 PC 안에서는 패킷이 거의 빠지거나 뒤바뀌지 않으므로, 클라이언트의 시험용 명령으로 흉내 냅니다.

- `skip`: 번호만 하나 올리고 보내지 않습니다. 다음 이동 때 서버는 번호가 하나 비었다고 알아챕니다.
- `old`: 지금보다 하나 작은 번호로 보냅니다. 늦게 도착한 옛 패킷을 흉내 냅니다.

### 06-6 실행해 보기

1. `UdpServer`를 켜고, `UdpClient`를 두 번 켜서 창 A(1번), B(2번)를 만든다.
2. A에서 `d`, `skip`, `d`, `old`를 차례로 입력한다.
3. B에서 `a`를 입력한다.

**예상 출력** (서버 창)

```text
UDP 위치 서버 시작 (포트 7778)
[1] 새 플레이어
[1] 번호 1 위치 (0, 0)
[2] 새 플레이어
[2] 번호 1 위치 (0, 0)
[1] 번호 2 위치 (1, 0)
[1] 패킷 1개 빠짐
[1] 번호 4 위치 (2, 0)
[1] 오래된 패킷 버림 (번호 3, 마지막 4)
[2] 번호 2 위치 (-1, 0)
```

**예상 출력** (B 창)

```text
w a s d로 움직입니다. skip은 번호 하나 건너뛰기, old는 옛 번호로 보내기, 빈 줄이면 끝납니다.
1번 위치: (1, 0)
1번 위치: (2, 0)
a
내 위치: (-1, 0)
```

![콘솔 창 세 개: 1 서버 창의 빠짐과 버림 줄, 2 A 창, 3 B 창에 1번 위치가 찍힌 모습](./img/06-udp-position.png)

B 창에는 1번의 `old` 패킷이 오지 않습니다. 서버가 버렸기 때문입니다. 클라이언트를 끝내도 서버 창에는 아무 표시가 없습니다. UDP에는 연결이 없어서 서버는 손님이 떠난 것을 알 수 없습니다. 실제 게임 서버는 "몇 초 동안 패킷이 오지 않으면 떠난 것으로 친다"는 규칙을 따로 둡니다.

### 06-7 엔진의 멀티플레이 도구와 이어 보기

이 과정에서 손으로 만든 것들은 게임 엔진의 멀티플레이 도구 안에 그대로 들어 있습니다.

| 이 과정에서 만든 것 | 엔진 도구가 대신 하는 일 |
|---|---|
| Chapter 02~03의 접속 받기와 손님 목록 | 접속한 플레이어마다 번호를 붙여 관리한다 |
| Chapter 05의 패킷 머리말과 종류 | 함수 호출이나 변수 값을 패킷으로 만들어 보낸다 (RPC, 리플리케이션) |
| Chapter 05의 서버 검사 | 서버가 판정하는 구조를 기본으로 한다 |
| 이 장의 UDP와 순서 번호 | UDP 위에 순서와 도착을 보장하는 길을 직접 만들어, 위치는 빠른 길로, 중요한 값은 보장하는 길로 보낸다 |

언리얼 엔진의 멀티플레이는 [언리얼 멀티플레이](../unrealMultiplayer/README.md) 과정에서 다룹니다. 엔진이 해 주는 일을 볼 때마다 "이건 Chapter 몇에서 손으로 했던 일이구나"를 떠올려 보세요.

이 장으로 C/C++ 소켓 프로그래밍 과정을 마칩니다.

### 연습문제

**문제 1**
- 문제: 클라이언트가 빈 줄로 끝날 때 `MovePacket`과 다른 크기의 "나간다" 패킷을 보내고, 서버는 그것을 받으면 그 손님을 목록에서 지우게 하세요.
- 입력: 1번 클라이언트가 빈 줄을 입력한다
- 출력: 서버 창에 `[1] 나감`
- 조건: `struct LeavePacket { uint32_t magic; };` 4바이트로 정하고 `magic`에 약속한 숫자를 넣을 것. 서버는 받은 바이트 수로 두 패킷을 가릴 것

**문제 2**
- 문제: 서버가 손님마다 마지막으로 패킷을 받은 시각을 기억하고, 5초 넘게 아무것도 보내지 않은 손님을 지우게 하세요.
- 입력: 클라이언트 하나를 켜고 5초 넘게 아무것도 입력하지 않은 뒤, 다른 클라이언트에서 움직인다
- 출력: 서버 창에 `[1] 5초 동안 소식 없음, 목록에서 지움`
- 조건: `Peer`에 `chrono::steady_clock::time_point lastSeen`을 더하고, 패킷을 받을 때마다 목록을 훑어 오래된 손님을 지울 것

**문제 3**
- 문제: 클라이언트를 고쳐 `w`, `a`, `s`, `d` 대신 `run`을 입력하면 `d`를 10번 연달아 보내게 하고, 서버 창에서 빠진 패킷이 있는지 확인하세요. 같은 PC에서는 대부분 빠지지 않습니다. 다른 PC나 Wi-Fi로 접속해 같은 시험을 해 보세요.
- 입력: `run`
- 출력: 서버 창에 번호 2~11의 위치 줄. 빠지면 `패킷 n개 빠짐`
- 조건: 보낼 때마다 `seq`를 1씩 늘릴 것

### 정답 포인트
- 문제 1: 클라이언트는 끝날 때 `LeavePacket leave; leave.magic = htonl(0xB7E0B7E0); sendto(...)`. 서버는 버퍼를 `char buffer[64]`로 받아 `received == sizeof(MovePacket)`이면 `memcpy`로 위치, `received == sizeof(LeavePacket)`이고 `magic`이 맞으면 그 주소의 `Peer`를 `erase`
- 문제 2: 받을 때마다 `sender->lastSeen = chrono::steady_clock::now();`. 그 뒤 `peers`를 인덱스로 돌며 `now - peer.lastSeen > chrono::seconds(5)`이면 출력하고 `erase`, 지웠으면 인덱스를 늘리지 않는다. `sender` 포인터는 지우기 전에 다 쓰고 나서 훑을 것
- 문제 3: `if (line == "run") { for (int i = 0; i < 10; i++) { x++; seq++; SendMove(sock.Get(), server, seq, x, y); } continue; }`
- 공통: UDP는 `sendto`/`recvfrom`과 보낸 주소로 손님을 가린다. 빠짐과 뒤바뀜은 순서 번호로 알아채고, 떠남은 시간으로 판단한다

---

[<< 이전 문서](./05-packet-protocol.md) / ...

[상위 문서로 돌아가기](./README.md)
