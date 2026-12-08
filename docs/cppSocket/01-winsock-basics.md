# Chapter 01 소켓과 Winsock 시작하기

## 학습 목표
- 소켓, IP 주소, 포트, TCP와 UDP가 각각 무엇인지 한 문장으로 설명할 수 있다.
- Visual Studio C++ 콘솔 프로젝트에 Winsock을 연결하고, `WSAStartup`과 `WSACleanup`으로 시작과 정리를 할 수 있다.
- `sockaddr_in`에 주소와 포트를 담고, `inet_pton`과 `inet_ntop`으로 글자 주소와 숫자 주소를 오갈 수 있다.
- 바이트 순서가 무엇인지 설명하고, `htons`, `ntohs`, `htonl`, `ntohl`을 언제 쓰는지 구분할 수 있다.

## 본문

이 과정은 C와 C++로 **컴퓨터끼리 데이터를 주고받는 프로그램**을 직접 만듭니다. 게임 엔진의 멀티플레이 기능도, 온라인 게임 서버도 맨 아래에서는 이 장부터 배우는 소켓 함수를 부릅니다. 엔진이 대신 해 주던 일을 손으로 해 보면, 나중에 어떤 엔진을 쓰든 "지금 무슨 일이 일어나는지"를 알 수 있습니다.

이 장은 코드를 많이 쓰기보다 **준비하는 장**입니다. 다음 장부터 쓰는 단어와 함수를 여기서 정리합니다.

### 01-1 소켓과 Winsock

두 사람이 전화로 이야기하려면 각자 **전화기**가 있어야 합니다. 프로그램이 네트워크로 이야기할 때 쓰는 전화기가 **소켓**(socket)입니다. 프로그램은 운영체제에 "소켓 하나 만들어 줘"라고 부탁해 받은 소켓으로 데이터를 보내고 받습니다. 실제로 선을 타고 데이터를 나르는 일은 운영체제가 합니다.

소켓을 다루는 함수 모음은 운영체제가 제공합니다. Windows에서는 이 함수 모음을 **Winsock**(Windows Sockets)이라고 부릅니다. Linux나 macOS의 소켓 함수와 이름과 모양이 거의 같아서, 이 과정에서 익힌 내용은 다른 운영체제의 서버를 만들 때도 그대로 통합니다.

| 단어 | 뜻 | 비유 |
|---|---|---|
| 소켓 | 프로그램이 네트워크로 데이터를 주고받는 창구 | 전화기 |
| IP 주소 | 네트워크에서 컴퓨터 한 대를 찾는 주소 | 집 주소 |
| 포트 | 한 컴퓨터 안에서 프로그램 하나를 찾는 번호 | 집 안의 방 번호 |
| 서버 | 먼저 켜져서 접속을 기다리는 프로그램 | 전화를 받는 가게 |
| 클라이언트 | 서버에 접속하는 프로그램 | 가게에 전화를 거는 손님 |

### 01-2 IP 주소와 포트

**IP 주소**는 `192.168.0.15`처럼 0~255 사이 숫자 네 개를 점으로 이은 모양입니다. 이 과정에서 쓰는 주소는 두 가지입니다.

| 주소 | 뜻 | 쓰는 곳 |
|---|---|---|
| `127.0.0.1` | **루프백** 주소. 언제나 "이 컴퓨터 자신" | 서버와 클라이언트를 한 PC에서 같이 켤 때 |
| `192.168.x.x`, `10.x.x.x` 등 | **사설 IP**. 같은 공유기에 연결된 컴퓨터끼리만 통하는 주소 | 같은 강의실의 다른 PC와 이어 볼 때 |

내 PC의 사설 IP는 명령 프롬프트(`cmd`)에서 `ipconfig`를 입력해 **IPv4 주소** 줄에서 확인합니다.

![명령 프롬프트에서 ipconfig를 실행한 화면: 1 이더넷 또는 Wi-Fi 어댑터 이름, 2 IPv4 주소 줄](./img/01-ipconfig.png)

한 컴퓨터에서는 게임, 메신저, 브라우저가 동시에 네트워크를 씁니다. 도착한 데이터를 어느 프로그램에 줄지 가리는 번호가 **포트**입니다. 0\~65535 사이 숫자이고, 0\~1023은 웹(80, 443)처럼 이미 정해진 용도가 많아 피합니다. 이 과정은 TCP 서버에 **7777**, UDP 서버에 **7778**을 씁니다.

### 01-3 TCP와 UDP

데이터를 나르는 방식은 크게 둘입니다.

| | TCP | UDP |
|---|---|---|
| 연결 | 먼저 연결을 맺고 주고받는다 | 연결 없이 주소만 적어 바로 보낸다 |
| 도착 보장 | 빠지면 다시 보내서 **반드시** 도착한다 | 빠질 수 있다 |
| 순서 보장 | 보낸 순서대로 도착한다 | 순서가 바뀔 수 있다 |
| 경계 | 데이터가 **이어진 물줄기**처럼 온다. 어디서 끊어 읽을지는 받는 쪽이 정한다 | 보낸 덩어리 하나가 그대로 한 덩어리로 온다 |
| 속도 | 확인하고 다시 보내느라 느릴 수 있다 | 빠르다 |
| 게임 예 | 채팅, 로그인, 상점 구매, 턴제 게임 | 액션 게임의 위치, 음성 대화 |

Chapter 02~05는 채팅을 만들기 때문에 **TCP**를 씁니다. 채팅 글자는 빠지거나 순서가 바뀌면 안 되기 때문입니다. Chapter 06에서는 캐릭터 위치를 **UDP**로 보냅니다. 위치는 1초에 수십 번 새로 보내므로, 하나쯤 빠져도 다음 위치가 곧 오기 때문입니다.

### 01-4 프로젝트 만들기와 Winsock 연결

C++ 과정 Chapter 01과 같은 방법으로 Visual Studio에서 **새 프로젝트 만들기 > 콘솔 앱**(C++)을 고릅니다. 프로젝트 이름은 `WinsockHello`, 솔루션 이름은 `SocketStudy`로 적습니다. 이 과정의 프로젝트는 모두 이 솔루션에 추가합니다.

![Visual Studio 새 프로젝트 구성 화면: 1 프로젝트 이름 WinsockHello, 2 솔루션 이름 SocketStudy](./img/01-new-project.png)

Winsock 함수는 Windows에 들어 있는 `ws2_32.lib` 라이브러리에 있습니다. 함수를 쓰려면 헤더를 포함하고, 그 라이브러리를 프로그램에 **연결**(링크)해야 합니다. 파일 맨 위에 아래 세 줄을 씁니다.

```cpp
#include <winsock2.h>
#include <ws2tcpip.h>
#pragma comment(lib, "ws2_32.lib")
```

**코드 해석**
- `winsock2.h`: 소켓을 만들고 보내고 받는 기본 함수가 들어 있습니다.
- `ws2tcpip.h`: 주소를 글자와 숫자로 바꾸는 `inet_pton`, `inet_ntop` 같은 함수가 들어 있습니다.
- `#pragma comment(lib, "ws2_32.lib")`: "이 라이브러리를 연결해 달라"고 Visual Studio에 알리는 줄입니다. 이 줄이 없으면 컴파일은 되지만 빌드 마지막에 `LNK2019 확인할 수 없는 외부 기호` 오류가 납니다. 프로젝트 속성의 링커 설정에 넣는 방법도 있지만, 이 과정은 코드 한 줄로 해결합니다.

> `windows.h`를 함께 쓸 때는 **`winsock2.h`를 먼저** 포함합니다. 순서가 바뀌면 옛날 버전의 Winsock 선언과 부딪혀 재정의 오류가 수십 줄 쏟아집니다.

### 01-5 WSAStartup과 WSACleanup

Winsock은 쓰기 전에 **시작**하고, 다 쓰면 **정리**해야 합니다. 시작은 `WSAStartup`, 정리는 `WSACleanup`입니다. C 과정 Chapter 24에서 파일을 `fopen`으로 열고 `fclose`로 닫은 것과 같은 짝입니다.

```cpp
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iostream>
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
    cout << "Winsock 시작 (버전 " << (int)LOBYTE(wsaData.wVersion) << "." << (int)HIBYTE(wsaData.wVersion) << ")" << endl;

    sockaddr_in addr = {};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(7777);
    inet_pton(AF_INET, "127.0.0.1", &addr.sin_addr);

    char text[INET_ADDRSTRLEN];
    inet_ntop(AF_INET, &addr.sin_addr, text, sizeof(text));
    cout << "주소: " << text << endl;
    cout << "포트(ntohs로 읽기): " << ntohs(addr.sin_port) << endl;
    cout << "포트(그대로 읽기): " << addr.sin_port << endl;

    WSACleanup();
    return 0;
}
```

**예상 출력**

```text
Winsock 시작 (버전 2.2)
주소: 127.0.0.1
포트(ntohs로 읽기): 7777
포트(그대로 읽기): 24862
```

**코드 해석**
- `WSADATA wsaData`: Winsock이 시작하면서 자기 정보를 적어 주는 구조체입니다. 버전 확인 말고는 거의 쓰지 않습니다.
- `WSAStartup(MAKEWORD(2, 2), &wsaData)`: Winsock 2.2 버전으로 시작합니다. `MAKEWORD(2, 2)`는 숫자 두 개를 "2.2 버전"이라는 값 하나로 묶습니다. 성공하면 0을 돌려줍니다.
- `WSACleanup()`: 프로그램이 끝나기 전에 한 번 부릅니다. `WSAStartup`을 부르지 않고 소켓 함수를 쓰면 오류 번호 10093(`WSANOTINITIALISED`)이 납니다.
- 마지막 줄의 `24862`는 잘못 찍힌 값이 아닙니다. 다음 절에서 이유를 봅니다.

### 01-6 주소를 담는 sockaddr_in

소켓 함수에 "이 주소, 이 포트"를 알려 줄 때는 **`sockaddr_in`** 구조체를 씁니다. C 과정 Chapter 21의 구조체 그대로이며, 우리가 채울 칸은 셋입니다.

| 칸 | 넣는 값 | 뜻 |
|---|---|---|
| `sin_family` | `AF_INET` | IPv4 주소를 쓴다 |
| `sin_port` | `htons(7777)` | 포트 번호 |
| `sin_addr` | `inet_pton`으로 채운다 | IP 주소 |

`sockaddr_in addr = {};`처럼 `{}`로 만들면 모든 칸이 0으로 채워집니다. 쓰지 않는 칸에 쓰레기 값이 남으면 함수가 실패할 수 있으므로 늘 이렇게 만듭니다.

- `inet_pton(AF_INET, "127.0.0.1", &addr.sin_addr)`: 사람이 읽는 글자 주소를 컴퓨터가 쓰는 4바이트 숫자로 바꿔 `sin_addr`에 넣습니다. p는 printable(글자), n은 numeric(숫자)입니다.
- `inet_ntop(AF_INET, &addr.sin_addr, text, sizeof(text))`: 반대로 숫자를 글자로 바꿉니다. `INET_ADDRSTRLEN`은 IPv4 주소 글자를 담기에 충분한 배열 크기입니다.

### 01-7 바이트 순서

`7777`처럼 2바이트가 넘는 수를 메모리에 둘 때, 어느 바이트를 앞에 둘지는 CPU마다 다릅니다. 우리 PC의 CPU(Intel, AMD)는 **작은 자리 바이트를 앞에** 둡니다. 그런데 네트워크는 오래전부터 **큰 자리 바이트를 앞에** 두기로 약속했습니다. 이 약속을 **네트워크 바이트 순서**라고 합니다.

직접 확인해 봅시다. 새 프로젝트 `ByteOrder`를 솔루션에 추가합니다. 솔루션 탐색기에서 `솔루션 'SocketStudy'`를 오른쪽 클릭하고 **추가 > 새 프로젝트 > 콘솔 앱**을 고릅니다. 새로 생긴 `ByteOrder.cpp`의 내용을 지우고 아래 코드를 입력합니다.

솔루션에 프로젝트가 둘 이상이면 `Ctrl + F5`는 **시작 프로젝트**만 실행합니다. 시작 프로젝트는 솔루션 탐색기에서 이름이 굵게 보이는 프로젝트이고, 처음에는 먼저 만든 `WinsockHello`입니다. 솔루션 탐색기에서 `ByteOrder`를 오른쪽 클릭하고 **시작 프로젝트로 설정**을 고른 뒤 `Ctrl + F5`를 누릅니다.

```cpp
#include <winsock2.h>
#include <iostream>
#include <cstdint>
#pragma comment(lib, "ws2_32.lib")
using namespace std;

void PrintBytes(const char* label, const void* data, int size)
{
    const unsigned char* bytes = (const unsigned char*)data;
    cout << label;
    for (int i = 0; i < size; i++)
    {
        cout << (int)bytes[i] << " ";
    }
    cout << endl;
}

int main()
{
    uint16_t port = 7777;
    uint16_t networkPort = htons(port);

    PrintBytes("내 컴퓨터 순서: ", &port, sizeof(port));
    PrintBytes("네트워크 순서: ", &networkPort, sizeof(networkPort));
    return 0;
}
```

**예상 출력**

```text
내 컴퓨터 순서: 97 30
네트워크 순서: 30 97
```

**코드 해석**
- `7777`을 16진수로 쓰면 `0x1E61`입니다. `0x1E`는 30, `0x61`은 97입니다. 내 컴퓨터는 작은 자리 `97`을 앞에, 네트워크 순서는 큰 자리 `30`을 앞에 둡니다.
- `PrintBytes`는 변수의 메모리를 `unsigned char` 포인터로 한 바이트씩 읽어 숫자로 찍습니다. C 과정 Chapter 19의 `void` 포인터를 받아 바이트 포인터로 바꿔 읽는 방법입니다.
- 01-5에서 `addr.sin_port`를 그대로 읽었을 때 `24862`가 나온 이유가 이것입니다. 네트워크 순서로 담긴 `30 97`을 내 컴퓨터는 자기 버릇대로 앞 바이트를 작은 자리로 읽습니다. 그래서 `30 + 97×256` = 24862가 됩니다.

그래서 **보낼 때는 내 순서를 네트워크 순서로, 받을 때는 네트워크 순서를 내 순서로** 바꿉니다. 바꾸는 함수는 넷입니다.

| 함수 | 뜻 | 쓰는 곳 |
|---|---|---|
| `htons` | host to network, short(2바이트) | 포트 번호, 2바이트 값을 보낼 때 |
| `ntohs` | network to host, short | 받은 2바이트 값을 읽을 때 |
| `htonl` | host to network, long(4바이트) | 4바이트 값을 보낼 때 |
| `ntohl` | network to host, long | 받은 4바이트 값을 읽을 때 |

포트는 늘 `htons`로 넣고 `ntohs`로 꺼냅니다. Chapter 05와 06에서는 우리가 직접 만든 숫자(패킷 크기, 위치)도 이 함수로 바꿔 보냅니다. 글자(`char`)는 1바이트라 바꿀 필요가 없습니다.

### 01-8 오류 번호 확인하기

Winsock 함수가 실패하면 대부분 `SOCKET_ERROR`(-1)나 `INVALID_SOCKET`을 돌려줍니다. **왜** 실패했는지는 바로 다음 줄에서 `WSAGetLastError()`를 불러 번호로 확인합니다. 이 과정에서 자주 만날 번호는 아래와 같습니다.

| 번호 | 이름 | 흔한 원인 |
|---|---|---|
| 10048 | `WSAEADDRINUSE` | 같은 포트를 쓰는 서버가 이미 켜져 있다. 서버를 두 번 켰는지 확인한다 |
| 10061 | `WSAECONNREFUSED` | 접속하려는 주소와 포트에 서버가 없다. 서버를 먼저 켰는지 확인한다 |
| 10054 | `WSAECONNRESET` | 상대가 연결을 갑자기 끊었다 |
| 10093 | `WSANOTINITIALISED` | `WSAStartup`을 부르지 않았다 |

> **방화벽**: 서버 프로그램을 처음 실행하면 Windows 방화벽이 허용할지 묻습니다. 한 PC에서만 시험할 때는 허용하지 않아도 되고, 다른 PC에서 접속하려면 **개인 네트워크**에서 허용합니다.

이 장에서는 Winsock을 시작하고 정리하는 법, 주소 구조체, 바이트 순서까지입니다. 다음 장에서 소켓을 실제로 만들어 서버와 클라이언트를 잇습니다.

### 연습문제

**문제 1**
- 문제: 01-5의 코드를 고쳐 주소 `192.168.0.15`, 포트 `9000`을 담고 출력하세요.
- 입력: 없음
- 출력: `주소: 192.168.0.15`, `포트(ntohs로 읽기): 9000`
- 조건: `inet_pton`과 `htons`를 쓸 것

**문제 2**
- 문제: `ByteOrder` 프로젝트에 4바이트 정수 `uint32_t score = 1000;`을 더해, 내 순서와 네트워크 순서의 바이트를 각각 찍으세요.
- 입력: 없음
- 출력: `내 컴퓨터 순서: 232 3 0 0`, `네트워크 순서: 0 0 3 232`
- 조건: 4바이트이므로 `htons`가 아니라 다른 함수를 쓸 것

**문제 3**
- 문제: 01-5 코드에서 `WSAStartup` 부분을 지우고 `socket(AF_INET, SOCK_STREAM, IPPROTO_TCP)`을 불러 보세요. 돌려받은 값이 `INVALID_SOCKET`이면 `WSAGetLastError()`를 찍으세요.
- 입력: 없음
- 출력: `소켓 만들기 실패: 10093`
- 조건: 확인한 뒤에는 `WSAStartup`을 다시 넣어 둘 것

### 정답 포인트
- 문제 1: `addr.sin_port = htons(9000);`, `inet_pton(AF_INET, "192.168.0.15", &addr.sin_addr);`
- 문제 2: `uint32_t networkScore = htonl(score);` 뒤에 `PrintBytes(..., &score, sizeof(score))`와 `PrintBytes(..., &networkScore, sizeof(networkScore))`. 1000은 `0x000003E8`이고 `0xE8` = 232
- 문제 3: `SOCKET s = socket(...); if (s == INVALID_SOCKET) cout << "소켓 만들기 실패: " << WSAGetLastError() << endl;`
- 공통: 시작은 `WSAStartup`, 끝은 `WSACleanup`. 2바이트는 `htons`/`ntohs`, 4바이트는 `htonl`/`ntohl`. 실패하면 바로 `WSAGetLastError()`

---

... / [다음 문서 >>](./02-tcp-echo.md)

[상위 문서로 돌아가기](./README.md)
