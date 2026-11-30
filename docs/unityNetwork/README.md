# 유니티 멀티플레이 자습 자료 (C# · Netcode for GameObjects)

유니티로 혼자 하는 게임을 만들어 본 사람이 **여럿이 함께 하는 게임**을 만드는 방법을 배우는 자료입니다.
Part 01에서는 C# 소켓으로 채팅 서버와 클라이언트를 직접 만들며 컴퓨터끼리 데이터를 주고받는 원리를 익힙니다.
Part 02에서는 유니티의 Netcode for GameObjects로 캐릭터와 체력을 맞추고, 서버가 판정하는 작은 멀티플레이 게임 **NetArena**를 완성합니다.
장 번호는 배우는 순서입니다. 앞 장에서 만든 서버와 프로젝트를 뒤 장에서 이어서 고치므로 순서대로 진행합니다.

> 이 자료는 **C#과 유니티 전용**입니다. 멀티플레이를 만드는 방법은 언어와 엔진마다 다릅니다. 언리얼 엔진(C++)의 멀티플레이는 [언리얼 엔진 과정](../unrealEngine/README.md) Chapter 30~37에서 리플리케이션으로 다룹니다.

## 권장 대상

- 유니티 2D·3D 과정을 마치고 멀티플레이 게임을 만들어 보고 싶은 학습자
- 온라인 게임에서 서버와 클라이언트가 무슨 일을 나누어 하는지 궁금한 학습자

## 선수지식

- [C#](../csharp/README.md) 과정 Chapter 01~32. 특히 Chapter 19 async/await와 Chapter 27 비동기 심화를 많이 씁니다.
- [Unity 2D](../unity/README.md) 과정과 [Unity 3D](../unity3d/README.md) 과정. 에디터, Input System, 프리팹, UI, 빌드는 다시 설명하지 않습니다.
- [유니티 데이터베이스](../unityDatabase/README.md) 과정 Chapter 09~10. 클라이언트와 서버, 요청과 응답이라는 말을 그 장에서 처음 배웁니다.

## 완주 후 역량

- IP 주소와 포트, TCP와 UDP의 차이를 설명하고, C# 소켓으로 여러 명이 접속하는 채팅 서버를 만들 수 있다.
- 메시지 규칙을 정하고, 유니티 클라이언트를 직접 만든 서버에 연결할 수 있다.
- 전용 서버, 호스트, P2P 구조를 비교하고 서버 권한이 필요한 이유를 설명할 수 있다.
- Netcode for GameObjects로 캐릭터 위치, 체력, 공격을 동기화하고, Relay로 다른 집의 친구와 접속할 수 있다.

## 읽기 전에

- **실행 환경**: Part 01의 서버와 클라이언트는 C# 과정과 같은 Visual Studio 콘솔 앱입니다. 서버와 클라이언트를 동시에 띄워야 하므로 콘솔 창을 여러 개 엽니다.
- **에디터 버전**: Part 02는 유니티 과정과 같은 Unity 6(6000.6)의 영어 에디터 기준입니다.
- **방화벽**: 서버 프로그램을 처음 실행하면 Windows 방화벽이 허용 여부를 묻습니다. 같은 PC에서만 시험할 때는 허용하지 않아도 되고, 다른 PC에서 접속하려면 개인 네트워크에서 허용합니다.
- 본 과정 문서에는 설치·가입용 공식 주소 외의 외부 사이트 링크를 넣지 않습니다.

## 목차

### Part 01. 소켓으로 직접 통신하기

- [Chapter 01 IP와 포트, TCP와 UDP](./01-network-basics.md)
- [Chapter 02 TCP 에코 서버와 클라이언트](./02-tcp-echo.md)
- [Chapter 03 async로 여러 접속 받기](./03-async-multi-client.md)
- [Chapter 04 콘솔 채팅 서버](./04-chat-server.md)
- [Chapter 05 메시지 규칙 정하기](./05-message-protocol.md)
- [Chapter 06 유니티 채팅 클라이언트](./06-unity-chat-client.md)
- [Chapter 07 서버 권한, 호스트, P2P](./07-network-topology.md)

### Part 02. Netcode for GameObjects

- [Chapter 08 NetworkManager로 호스트와 클라이언트 접속](./08-ngo-network-manager.md)
- [Chapter 09 NetworkObject와 NetworkTransform](./09-network-object-transform.md)
- [Chapter 10 RPC로 요청 보내기](./10-rpc.md)
- [Chapter 11 NetworkVariable로 체력 동기화](./11-network-variable.md)
- [Chapter 12 서버가 판정하는 공격](./12-server-authoritative-attack.md)
- [Chapter 13 Relay와 세션으로 원격 접속](./13-sessions-relay.md)
- [Chapter 14 멀티플레이 미니게임 완성](./14-multiplayer-minigame.md)

---

[상위 문서로 돌아가기](../../README.md)
