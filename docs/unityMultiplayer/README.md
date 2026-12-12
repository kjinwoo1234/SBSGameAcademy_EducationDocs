# 유니티 멀티플레이 자습 자료

유니티로 혼자 하는 게임을 만들어 본 사람이 **여럿이 함께 하는 게임**을 만드는 방법을 배우는 자료입니다.
멀티플레이 구조와 서버 권한을 먼저 정리한 뒤, 유니티의 Netcode for GameObjects로 캐릭터와 체력을 맞추고, 서버가 판정하는 작은 멀티플레이 게임 **NetArena**를 완성합니다.
장 번호는 배우는 순서입니다. 앞 장에서 만든 프로젝트를 뒤 장에서 이어서 고치므로 순서대로 진행합니다.

> 이 자료는 **유니티 엔진(C#)의 멀티플레이 도구** 기준입니다. 멀티플레이를 만드는 방법은 엔진마다 다릅니다. 언리얼 엔진은 [언리얼 멀티플레이](../unrealMultiplayer/README.md), 엔진 없이 소켓으로 직접 통신하는 방법은 [C# 소켓 프로그래밍](../csharpSocket/README.md)과 [C/C++ 소켓 프로그래밍](../cppSocket/README.md)에서 다룹니다.

## 권장 대상

- 유니티 2D·3D 과정을 마치고 멀티플레이 게임을 만들어 보고 싶은 학습자
- 온라인 게임에서 서버와 클라이언트가 무슨 일을 나누어 하는지 궁금한 학습자

## 선수지식

- [C# 소켓 프로그래밍](../csharpSocket/README.md) 과정 Chapter 01~05. 직접 만든 채팅 서버와 Netcode가 하는 일을 비교하며 배웁니다.
- [C#](../csharp/README.md) 과정 Chapter 01~33.
- [Unity 2D](../unity2d/README.md) 과정과 [Unity 3D](../unity3d/README.md) 과정. 에디터, Input System, 프리팹, UI, 빌드는 다시 설명하지 않습니다.

## 완주 후 역량

- 전용 서버, 호스트, P2P 구조를 비교하고 서버 권한이 필요한 이유를 설명할 수 있다.
- NetworkManager로 호스트와 클라이언트를 접속시키고, 한 PC에서 게임 두 개를 띄워 시험할 수 있다.
- NetworkTransform, RPC, NetworkVariable로 캐릭터 위치, 체력, 공격을 동기화할 수 있다.
- 공격 판정을 서버에서 하도록 만들고, 서버가 시작과 끝을 정하는 라운드로 미니게임을 완성할 수 있다.
- Relay와 Lobby 세션으로 다른 집의 친구와 참가 코드만으로 접속할 수 있다.
- 이동을 서버 권한으로 바꾸고 클라이언트 예측을 붙여, 속이는 것을 막으면서 조작이 바로 반응하게 만들 수 있다.

## 읽기 전에

- **에디터 버전**: 유니티 과정과 같은 Unity 6(6000.6)의 영어 에디터 기준입니다.
- **실행 환경**: Chapter 01의 짧은 예제만 Visual Studio 콘솔 앱이고, Chapter 02부터는 유니티 프로젝트 `NetArena` 하나를 키웁니다.
- **방화벽**: 서버 프로그램을 처음 실행하면 Windows 방화벽이 허용 여부를 묻습니다. 같은 PC에서만 시험할 때는 허용하지 않아도 되고, 다른 PC에서 접속하려면 개인 네트워크에서 허용합니다.
- 본 과정 문서에는 설치·가입용 공식 주소 외의 외부 사이트 링크를 넣지 않습니다.

## 목차

- [Chapter 01 서버 권한, 호스트, P2P](./01-network-topology.md)
- [Chapter 02 NetworkManager로 호스트와 클라이언트 접속](./02-ngo-network-manager.md)
- [Chapter 03 NetworkObject와 NetworkTransform](./03-network-object-transform.md)
- [Chapter 04 RPC로 요청 보내기](./04-rpc.md)
- [Chapter 05 NetworkVariable로 체력 동기화](./05-network-variable.md)
- [Chapter 06 서버가 판정하는 공격](./06-server-authoritative-attack.md)
- [Chapter 07 멀티플레이 미니게임 완성](./07-multiplayer-minigame.md)
- [Chapter 08 Relay와 Lobby로 원격 접속](./08-relay-session.md)
- [Chapter 09 클라이언트 예측 이동](./09-client-anticipation.md)

---

[상위 문서로 돌아가기](../../README.md)
