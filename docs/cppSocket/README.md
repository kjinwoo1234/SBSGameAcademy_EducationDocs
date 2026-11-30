# C/C++ 소켓 프로그래밍 자습 자료 (Winsock)

C와 C++ 문법을 익힌 사람이 Windows의 소켓 함수 **Winsock**으로 **컴퓨터끼리 데이터를 주고받는 프로그램**을 직접 만드는 자료입니다.
에코 서버에서 출발해 `select`로 여러 명을 받고, RAII 클래스로 소켓을 감싼 채팅 서버를 만든 뒤, 길이 머리말로 패킷을 나누고, 마지막에 UDP로 캐릭터 위치를 주고받습니다.
장 번호는 배우는 순서입니다. 앞 장에서 만든 프로젝트를 뒤 장에서 이어서 고치므로 순서대로 진행합니다.

> 이 자료는 **C/C++의 Winsock** 기준입니다. 같은 TCP·UDP라도 언어마다 쓰는 함수와 구조가 다릅니다. C#의 `TcpClient`로 만드는 방법은 [C# 소켓 프로그래밍](../csharpSocket/README.md), 언리얼 엔진의 멀티플레이 도구는 [언리얼 멀티플레이](../unrealMultiplayer/README.md)에서 다룹니다.

## 권장 대상

- C·C++ 과정을 마치고 게임 서버가 어떻게 돌아가는지 처음 배우는 학습자
- 언리얼 엔진의 멀티플레이 기능 아래에서 무슨 일이 일어나는지 알고 싶은 학습자

## 선수지식

- [C](../c/README.md) 과정 Chapter 01~28. 구조체(21~22), 포인터, `void` 포인터(19), 파일 입출력(24)을 씁니다.
- [C++](../cpp/README.md) 과정 Chapter 01~24. 특히 `vector`(18), RAII(20), 복사와 이동(22), 헤더 나누기(24)를 많이 씁니다.
- 스레드(`std::thread`, `std::atomic`)는 이 과정 Chapter 04와 06에서 필요한 만큼 처음부터 설명합니다.

## 완주 후 역량

- IP 주소, 포트, TCP와 UDP, 바이트 순서를 설명하고 Winsock을 시작하고 정리할 수 있다.
- `socket`, `bind`, `listen`, `accept`, `connect`, `send`, `recv`로 TCP 서버와 클라이언트를 만들 수 있다.
- `select`로 여러 명을 동시에 받는 서버를 만들고, 소켓을 RAII 클래스로 감쌀 수 있다.
- 길이 머리말로 메시지 경계를 정한 패킷 형식을 설계하고, 나뉘거나 붙어 온 바이트에서 패킷을 꺼낼 수 있다.
- UDP로 위치를 주고받고, 순서 번호로 늦게 온 패킷을 버릴 수 있다.

## 읽기 전에

- **실행 환경**: C++ 과정과 같은 Visual Studio의 C++ 콘솔 앱입니다. 한 솔루션 `SocketStudy`에 서버와 클라이언트 프로젝트를 함께 두고 동시에 실행합니다.
- **운영체제**: Windows 기준입니다. Linux·macOS의 소켓 함수도 이름과 쓰는 법이 거의 같으며, 다른 점은 Chapter 01과 03에서 짚습니다.
- **방화벽**: 서버 프로그램을 처음 실행하면 Windows 방화벽이 허용 여부를 묻습니다. 같은 PC에서만 시험할 때는 허용하지 않아도 되고, 다른 PC에서 접속하려면 개인 네트워크에서 허용합니다.
- 본문의 `![…](./img/….png)`는 **아직 파일이 없는 자리표시**입니다. 캡처를 `docs/cppSocket/img/`에 같은 파일명으로 넣으면 됩니다.
- 본 과정 문서에는 설치용 공식 주소 외의 외부 사이트 링크를 넣지 않습니다.

## 목차

- [Chapter 01 소켓과 Winsock 시작하기](./01-winsock-basics.md)
- [Chapter 02 TCP 에코 서버와 클라이언트](./02-tcp-echo.md)
- [Chapter 03 select로 여러 접속 받기](./03-select-multi-client.md)
- [Chapter 04 RAII로 감싸기와 채팅 서버](./04-raii-chat-server.md)
- [Chapter 05 메시지 경계와 패킷](./05-packet-protocol.md)
- [Chapter 06 UDP로 위치 주고받기](./06-udp-position.md)

다음 과정: [언리얼 멀티플레이](../unrealMultiplayer/README.md)

---

[상위 문서로 돌아가기](../../README.md)
