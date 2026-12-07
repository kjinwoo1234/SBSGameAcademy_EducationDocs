# Chapter 03 select로 여러 접속 받기

## 학습 목표
- 블로킹 함수만으로는 여러 명을 상대할 수 없는 이유를 설명할 수 있다.
- `fd_set`과 `select`로 "데이터가 온 소켓"만 골라 읽는 서버를 만들 수 있다.
- 접속한 손님을 `vector`로 관리하고, 떠난 손님을 목록에서 지울 수 있다.
- `select` 방식과 스레드 방식의 차이를 표로 비교할 수 있다.

## 본문

Chapter 02의 서버는 한 손님의 `recv`에서 멈춰 있느라 다른 손님을 받지 못했습니다. 이 장에서는 **멈추기 전에 먼저 물어보는** 방법으로 여러 명을 한꺼번에 상대합니다.

### 03-1 먼저 물어보고 읽기

식당 직원 한 명이 손님 열 명을 맡았다고 합시다. 한 테이블 앞에 서서 그 손님이 주문할 때까지 기다리면 다른 테이블은 아무도 돌보지 못합니다. 대신 "주문할 준비가 된 테이블은 손을 들어 주세요"라고 한 번 외치고, **손을 든 테이블에만** 가면 직원 한 명으로 열 테이블을 돌볼 수 있습니다.

`select`가 이 "손 들어 주세요"입니다. 소켓 여러 개를 넘기면, 그중 **지금 읽을 것이 있는** 소켓이 생길 때까지 기다렸다가 그 소켓들만 표시해 돌려줍니다. 표시된 소켓에 `recv`를 부르면 데이터가 이미 와 있으므로 멈추지 않고 바로 읽힙니다.

"읽을 것이 있다"는 경우는 셋입니다.

| 소켓 | 읽을 것이 있다는 뜻 | 이어서 부를 함수 |
|---|---|---|
| 듣는 소켓(`listenSocket`) | 새 손님이 접속해 줄 서 있다 | `accept` |
| 손님 소켓 | 손님이 데이터를 보냈다 | `recv`가 1 이상을 돌려준다 |
| 손님 소켓 | 손님이 떠났다 | `recv`가 0 이하를 돌려준다 |

### 03-2 fd_set과 select

`select`에 소켓 목록을 넘길 때는 **`fd_set`**이라는 소켓 묶음을 씁니다. 묶음을 다루는 매크로는 넷입니다.

| 매크로 | 하는 일 |
|---|---|
| `FD_ZERO(&set)` | 묶음을 비운다 |
| `FD_SET(sock, &set)` | 묶음에 소켓을 넣는다 |
| `FD_ISSET(sock, &set)` | `select`가 끝난 뒤, 그 소켓이 "읽을 것 있음"으로 표시되었는지 확인한다 |
| `FD_CLR(sock, &set)` | 묶음에서 소켓을 뺀다 |

`select(0, &readSet, nullptr, nullptr, nullptr)`의 인자는 이렇습니다.

- 첫 인자 `0`: Windows에서는 쓰지 않는 자리입니다. Linux에서는 "가장 큰 소켓 번호 + 1"을 넣어야 하므로, 다른 운영체제로 옮길 때 고치는 곳입니다.
- 둘째 `&readSet`: 읽을 것이 있는지 볼 소켓 묶음입니다. `select`가 돌아오면 이 묶음에는 **읽을 것이 있는 소켓만** 남습니다. 그래서 반복할 때마다 묶음을 처음부터 다시 채웁니다.
- 셋째, 넷째 `nullptr`: 보낼 수 있는지, 예외가 있는지 볼 묶음입니다. 이 과정에서는 쓰지 않습니다.
- 다섯째 `nullptr`: 얼마나 기다릴지입니다. `nullptr`이면 무언가 생길 때까지 계속 기다립니다. Chapter 06에서 시간을 정해 기다리는 방법을 씁니다.

### 03-3 여러 명을 받는 에코 서버

Chapter 02의 `EchoServer.cpp`를 아래로 바꿉니다. 클라이언트는 Chapter 02의 `EchoClient`를 그대로 씁니다.

```cpp
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iostream>
#include <string>
#include <vector>
#pragma comment(lib, "ws2_32.lib")
using namespace std;

struct Client
{
    SOCKET sock;
    int id;
};

int main()
{
    WSADATA wsaData;
    if (WSAStartup(MAKEWORD(2, 2), &wsaData) != 0)
    {
        return 1;
    }

    SOCKET listenSocket = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    sockaddr_in addr = {};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(7777);
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    if (bind(listenSocket, (sockaddr*)&addr, sizeof(addr)) == SOCKET_ERROR)
    {
        cout << "bind 실패: " << WSAGetLastError() << endl;
        return 1;
    }
    listen(listenSocket, SOMAXCONN);
    cout << "에코 서버 시작 (포트 7777)" << endl;

    vector<Client> clients;
    int nextId = 1;

    while (true)
    {
        fd_set readSet;
        FD_ZERO(&readSet);
        FD_SET(listenSocket, &readSet);
        for (const Client& client : clients)
        {
            FD_SET(client.sock, &readSet);
        }

        if (select(0, &readSet, nullptr, nullptr, nullptr) == SOCKET_ERROR)
        {
            cout << "select 실패: " << WSAGetLastError() << endl;
            break;
        }

        if (FD_ISSET(listenSocket, &readSet))
        {
            SOCKET newSocket = accept(listenSocket, nullptr, nullptr);
            if (newSocket != INVALID_SOCKET)
            {
                clients.push_back({ newSocket, nextId });
                cout << "[" << nextId << "] 접속 (지금 " << clients.size() << "명)" << endl;
                nextId++;
            }
        }

        for (size_t i = 0; i < clients.size(); )
        {
            Client& client = clients[i];
            if (!FD_ISSET(client.sock, &readSet))
            {
                i++;
                continue;
            }

            char buffer[512];
            int received = recv(client.sock, buffer, sizeof(buffer), 0);
            if (received <= 0)
            {
                int id = client.id;
                closesocket(client.sock);
                clients.erase(clients.begin() + i);
                cout << "[" << id << "] 연결 끊김 (지금 " << clients.size() << "명)" << endl;
                continue;
            }

            cout << "[" << client.id << "] 받음: " << string(buffer, received) << endl;
            send(client.sock, buffer, received, 0);
            i++;
        }
    }

    for (const Client& client : clients)
    {
        closesocket(client.sock);
    }
    closesocket(listenSocket);
    WSACleanup();
    return 0;
}
```

**코드 해석**
- `struct Client`: 손님 하나의 소켓과 번호를 묶습니다. 손님이 몇 명일지 모르므로 C++ 과정 Chapter 18의 `vector`에 담습니다.
- 바깥 `while`의 첫 부분: 매번 `readSet`을 비우고, 듣는 소켓과 모든 손님 소켓을 넣습니다. 03-2에서 본 대로 `select`가 묶음을 고쳐 놓기 때문입니다.
- `select(...)`: 이 줄에서 멈춥니다. 하지만 Chapter 02와 달리 **누구든** 무언가 하면 깨어납니다.
- `if (FD_ISSET(listenSocket, &readSet))`: 새 손님이 왔으면 `accept`합니다. 손님이 이미 와 있으므로 `accept`는 멈추지 않습니다. `accept`의 둘째, 셋째 인자를 `nullptr`로 주면 손님 주소를 받지 않습니다.
- 손님 반복: 표시된 손님에게만 `recv`를 부릅니다. 받은 것이 있으면 돌려보내고, 0 이하면 소켓을 닫고 목록에서 지웁니다.
- `for (size_t i = 0; i < clients.size(); )`: 반복 중에 `erase`로 지우면 뒤의 원소가 한 칸씩 당겨집니다. 그래서 지웠을 때는 `i`를 늘리지 않고 `continue`하고, 지우지 않았을 때만 `i++` 합니다. 범위 기반 `for`로 돌면서 지우면 반복이 망가집니다.
- `int id = client.id;`: `erase` 뒤에는 `client` 참조가 가리키던 자리가 다른 손님으로 바뀌므로, 지우기 전에 번호를 꺼내 둡니다.

### 03-4 여러 창으로 시험하기

1. `EchoServer`를 새 인스턴스로 켠다.
2. `EchoClient`를 새 인스턴스로 **두 번** 켜서 창 A와 B를 만든다.
3. A에서 `A1`, B에서 `B1`, 다시 A에서 `A2`를 입력한다.
4. B, A 순서로 빈 줄을 입력해 끝낸다.

**예상 출력** (서버 창)

```text
에코 서버 시작 (포트 7777)
[1] 접속 (지금 1명)
[2] 접속 (지금 2명)
[1] 받음: A1
[2] 받음: B1
[1] 받음: A2
[2] 연결 끊김 (지금 1명)
[1] 연결 끊김 (지금 0명)
```

![콘솔 창 세 개: 1 서버 창의 접속과 받음 줄, 2 클라이언트 A, 3 클라이언트 B가 각각 자기 에코를 받은 모습](./img/03-select-three-windows.png)

이번에는 A가 접속해 있는 동안에도 B가 바로 답을 받습니다. 스레드를 하나도 만들지 않았는데 여러 명을 상대합니다.

### 03-5 select의 한계와 다른 방법

`select`는 여러 명을 받는 가장 쉬운 방법이지만 한계도 있습니다.

- **소켓 수 제한**: Windows의 `fd_set`에는 기본으로 소켓 **64개**까지만 들어갑니다. 듣는 소켓을 빼면 손님 63명입니다. 강의실 실습에는 충분하지만, 수천 명이 접속하는 게임 서버에는 부족합니다.
- **매번 다시 채우기**: 손님이 많아질수록 묶음을 채우고 확인하는 일이 늘어납니다.

그래서 실제 게임 서버는 다른 방법을 씁니다.

| 방법 | 생각 | 쓰는 곳 |
|---|---|---|
| `select` | 읽을 것이 있는 소켓을 물어보고 읽는다 | 이 과정, 작은 서버 |
| 손님마다 스레드 | 손님 하나에 스레드 하나를 붙여 각자 블로킹으로 기다린다 | 손님이 적을 때. 수백 명이면 스레드가 너무 많아진다 |
| IOCP (Windows), epoll (Linux) | 운영체제가 "이 소켓 일이 끝났다"고 알려 준다 | 대규모 온라인 게임 서버 |

IOCP와 epoll은 이 과정의 범위를 넘지만, 생각은 `select`와 같습니다. "기다리는 일은 운영체제에 맡기고, 준비된 소켓만 처리한다"는 것입니다. 이 과정은 끝까지 `select`로 서버를 만듭니다.

이 장에서는 `select`로 여러 명을 한꺼번에 받는 에코 서버까지입니다. 다음 장에서는 소켓을 C++ 클래스로 감싸 닫는 일을 자동으로 하고, 받은 말을 모두에게 전하는 채팅 서버를 만듭니다.

### 연습문제

**문제 1**
- 문제: 서버가 받은 말을 돌려줄 때 앞에 손님 번호를 붙이게 하세요.
- 입력: 1번 손님이 `hi`를 보낸다
- 출력: 1번 손님 창에 `에코: [1] hi`
- 조건: 보낼 `string`을 만들어 `send`할 것

**문제 2**
- 문제: 서버가 손님이 보낸 글자의 **총 바이트 수**를 세어 접속이 끊길 때 출력하게 하세요.
- 입력: 1번 손님이 `abc`, `de`를 보내고 끝낸다
- 출력: `[1] 연결 끊김 (지금 0명, 받은 바이트 5)`
- 조건: `struct Client`에 `int totalBytes`를 더할 것. `push_back({ newSocket, nextId, 0 })`처럼 처음 값을 넣을 것

**문제 3**
- 문제: 손님이 `quit`를 보내면 서버가 `bye`를 보낸 뒤 그 손님의 연결을 먼저 끊게 하세요.
- 입력: 손님이 `quit`를 보낸다
- 출력: 손님 창에 `에코: bye`, 그다음 입력에서 `서버와 연결이 끊겼습니다.`. 서버 창에 `[1] 연결 끊김`
- 조건: 받은 글자를 `string`으로 만들어 비교하고, 끊을 때는 03-3의 끊김 처리와 같은 순서(닫기, 지우기, `continue`)를 따를 것

### 정답 포인트
- 문제 1: `string reply = "[" + to_string(client.id) + "] " + string(buffer, received); send(client.sock, reply.c_str(), (int)reply.size(), 0);`
- 문제 2: `client.totalBytes += received;`를 받을 때마다 하고, 끊김 처리에서 지우기 전에 값을 꺼내 둔다
- 문제 3: `if (string(buffer, received) == "quit") { send(client.sock, "bye", 3, 0); closesocket(client.sock); clients.erase(clients.begin() + i); continue; }`
- 공통: 반복마다 `fd_set`을 다시 채우고, `FD_ISSET`으로 표시된 소켓만 읽는다. 반복 중에 지울 때는 인덱스를 늘리지 않는다

---

[<< 이전 문서](./02-tcp-echo.md) / [다음 문서 >>](./04-raii-chat-server.md)

[상위 문서로 돌아가기](./README.md)
