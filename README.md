# SBS게임아카데미 교육 자료
김진우 강사 강의 교육 자료

## 처음 시작하는 사람 추천 순서
1. 프로그래밍이 처음이면 `C -> C++ -> C#` 순서로 기초 문법을 학습
2. `Git` 학습으로 여럿이서 개발하는 방법 습득
3. Windows에서 창·메시지가 어떻게 돌아가는지 보고 싶으면 `Win32 API`로 원리만 짧게 익힌다
4. 게임 엔진 입문은 `Unity` 또는 `Unreal Engine` 중 1개를 먼저 선택
5. 엔진 1개 완주 후 나머지 엔진을 비교 학습

위 순서는 혼자 공부할 때의 권장 순서입니다. 학원 수업은 [커리큘럼](./curriculum.md)의 주차표를 따릅니다.

## 학습자료
프로그래밍 언어
- [C](./docs/c/README.md)
- [C++](./docs/cpp/README.md)
- [C#](./docs/csharp/README.md)

알고리즘
- [게임 알고리즘과 문제 해결](./docs/algorithm/README.md)

버전관리툴, 문서 작성
- [Git](./docs/git/README.md)
- [마크다운](./docs/markdown/README.md)

Windows 프로그래밍
- [Win32 API](./docs/windowsApi/README.md)

네트워크 프로그래밍
- [C# 소켓 프로그래밍](./docs/csharpSocket/README.md)
- [C/C++ 소켓 프로그래밍](./docs/cppSocket/README.md)

게임 엔진: 유니티
- [유니티 2D](./docs/unity2d/README.md)
- [유니티 3D](./docs/unity3d/README.md)
- [유니티 데이터베이스](./docs/unityDatabase/README.md)
- [유니티 멀티플레이](./docs/unityMultiplayer/README.md)

게임 엔진: 언리얼
- [언리얼 엔진](./docs/unrealEngine/README.md)
- [언리얼 멀티플레이](./docs/unrealMultiplayer/README.md)

커리큘럼 · 포트폴리오
- [언리얼 엔진 + C/C++ 6개월 커리큘럼](./curriculum.md)
- [포트폴리오](./docs/porfolio/README.md)

## 유니티 과정 장 순서

과목 안에서는 장 번호 순서대로 배웁니다. 아래 그림과 표는 다른 과목의 장을 먼저 끝내야 하는 자리만 모은 것입니다. 실선은 장 본문에서 그 장을 가리키는 경우이고, 점선은 과목 README의 선수지식에만 적힌 경우입니다.

```mermaid
flowchart LR
  subgraph cs["C#"]
    direction TB
    cs12["12 상속"]
    cs16["16 제네릭"]
    cs23["23 event"]
    cs24["24 콘솔 제어로 뱀/테트리스 만들기"]
    cs26["26 Null 안전성"]
    cs29["29 enum"]
    cs30["30 struct와 값 형식"]
    cs33["33 유니티의 코루틴과 async 미리 보기"]
    cs12 ~~~ cs16
    cs16 ~~~ cs23
    cs23 ~~~ cs24
    cs24 ~~~ cs26
    cs26 ~~~ cs29
    cs29 ~~~ cs30
    cs30 ~~~ cs33
  end
  subgraph gi["Git"]
    direction TB
    gi0["00 빠른 실습으로 Git, GitHub 감 익히기"]
    gi2["02 혼자서 Git으로 버전 관리하기"]
    gi0 ~~~ gi2
  end
  subgraph md["마크다운"]
    direction TB
    md2["02 README와 학습노트"]
  end
  subgraph al["알고리즘"]
    direction TB
    al1["01 알고리즘과 순서도·의사코드"]
    al3["03 2차원 배열로 만드는 콘솔 맵"]
    al4["04 struct로 만드는 Vector2"]
    al1 ~~~ al3
    al3 ~~~ al4
  end
  subgraph so["C# 소켓"]
    direction TB
    so1["01 IP와 포트, TCP와 UDP"]
    so3["03 async로 여러 접속 받기"]
    so6["06 유니티 채팅 클라이언트"]
    so1 ~~~ so3
    so3 ~~~ so6
  end
  subgraph u2["유니티 2D"]
    direction TB
    u23["03 컴포넌트와 첫 스크립트"]
    u26["06 입력 시스템"]
    u217["17 상태 머신과 구르기"]
    u218["18 공격 판정과 콤보"]
    u231["31 타이틀 화면과 씬 전환"]
    u235["35 빌드와 포트폴리오"]
    u23 ~~~ u26
    u26 ~~~ u217
    u217 ~~~ u218
    u218 ~~~ u231
    u231 ~~~ u235
  end
  subgraph u3["유니티 3D"]
    direction TB
    u31["01 3D 프로젝트와 Scene 뷰"]
    u35["05 Character Controller로 걷기"]
    u322["22 월드 공간 UI"]
    u325["25 URP 구조와 렌더링 순서"]
    u329["29 인벤토리와 드래그 앤 드롭"]
    u31 ~~~ u35
    u35 ~~~ u322
    u322 ~~~ u325
    u325 ~~~ u329
  end
  subgraph mp["유니티 멀티플레이"]
    direction TB
    mp1["01 서버 권한, 호스트, P2P"]
    mp2["02 NetworkManager로 호스트와 클라이언트 접속"]
    mp3["03 NetworkObject와 NetworkTransform"]
    mp4["04 RPC로 요청 보내기"]
    mp6["06 서버가 판정하는 공격"]
    mp1 ~~~ mp2
    mp2 ~~~ mp3
    mp3 ~~~ mp4
    mp4 ~~~ mp6
  end
  subgraph db["유니티 데이터베이스"]
    direction TB
    db1["01 저장이 필요한 이유와 파일 저장"]
  end
  gi0 --> md2
  cs16 -.-> al1
  cs24 --> al3
  cs30 --> al4
  cs12 --> u23
  cs23 --> u26
  cs26 --> u217
  cs30 --> u218
  gi2 --> u235
  u235 -.-> u31
  cs33 -.-> db1
  u329 --> db1
  cs29 --> so1
  cs33 --> so3
  u231 --> so6
  so6 --> mp1
  u31 --> mp2
  u35 --> mp3
  u322 --> mp4
  u325 --> mp6
```

| 배울 장 | 먼저 끝낼 장 | 근거 |
|---|---|---|
| [마크다운 02 README와 학습노트](./docs/markdown/02-readme-study-note.md) | [Git 00 빠른 실습으로 Git, GitHub 감 익히기](./docs/git/00-quickstart.md) | 장 본문 |
| [알고리즘 01 알고리즘과 순서도·의사코드](./docs/algorithm/01-algorithm-flowchart.md) | [C# 16 제네릭](./docs/csharp/16-generics.md) | README 선수지식 |
| [알고리즘 03 2차원 배열로 만드는 콘솔 맵](./docs/algorithm/03-grid-map.md) | [C# 24 콘솔 제어로 뱀/테트리스 만들기](./docs/csharp/24-console-game-snake-tetris.md) | 장 본문 |
| [알고리즘 04 struct로 만드는 Vector2](./docs/algorithm/04-vector2-struct.md) | [C# 30 struct와 값 형식](./docs/csharp/30-struct-value-type.md) | 장 본문 |
| [C# 소켓 01 IP와 포트, TCP와 UDP](./docs/csharpSocket/01-network-basics.md) | [C# 29 enum](./docs/csharp/29-enum.md) | 장 본문 |
| [C# 소켓 03 async로 여러 접속 받기](./docs/csharpSocket/03-async-multi-client.md) | [C# 33 유니티의 코루틴과 async 미리 보기](./docs/csharp/33-unity-coroutine-async.md) | 장 본문 |
| [C# 소켓 06 유니티 채팅 클라이언트](./docs/csharpSocket/06-unity-chat-client.md) | [유니티 2D 31 타이틀 화면과 씬 전환](./docs/unity2d/31-title-scene.md) | 장 본문 |
| [유니티 2D 03 컴포넌트와 첫 스크립트](./docs/unity2d/03-component-first-script.md) | [C# 12 상속](./docs/csharp/12-inheritance.md) | 장 본문 |
| [유니티 2D 06 입력 시스템](./docs/unity2d/06-input-system.md) | [C# 23 event](./docs/csharp/23-event.md) | 장 본문 |
| [유니티 2D 17 상태 머신과 구르기](./docs/unity2d/17-state-machine-roll.md) | [C# 26 Null 안전성](./docs/csharp/26-null-safety.md) | 장 본문 |
| [유니티 2D 18 공격 판정과 콤보](./docs/unity2d/18-attack-combo.md) | [C# 30 struct와 값 형식](./docs/csharp/30-struct-value-type.md) | 장 본문 |
| [유니티 2D 35 빌드와 포트폴리오](./docs/unity2d/35-build-portfolio.md) | [Git 02 혼자서 Git으로 버전 관리하기](./docs/git/02-solo-sourcetree.md) | 장 본문 |
| [유니티 3D 01 3D 프로젝트와 Scene 뷰](./docs/unity3d/01-3d-project-scene-view.md) | [유니티 2D 35 빌드와 포트폴리오](./docs/unity2d/35-build-portfolio.md) | README 선수지식 |
| [유니티 멀티플레이 01 서버 권한, 호스트, P2P](./docs/unityMultiplayer/01-network-topology.md) | [C# 소켓 06 유니티 채팅 클라이언트](./docs/csharpSocket/06-unity-chat-client.md) | 장 본문 |
| [유니티 멀티플레이 02 NetworkManager로 호스트와 클라이언트 접속](./docs/unityMultiplayer/02-ngo-network-manager.md) | [유니티 3D 01 3D 프로젝트와 Scene 뷰](./docs/unity3d/01-3d-project-scene-view.md) | 장 본문 |
| [유니티 멀티플레이 03 NetworkObject와 NetworkTransform](./docs/unityMultiplayer/03-network-object-transform.md) | [유니티 3D 05 Character Controller로 걷기](./docs/unity3d/05-character-controller.md) | 장 본문 |
| [유니티 멀티플레이 04 RPC로 요청 보내기](./docs/unityMultiplayer/04-rpc.md) | [유니티 3D 22 월드 공간 UI](./docs/unity3d/22-world-space-ui.md) | 장 본문 |
| [유니티 멀티플레이 06 서버가 판정하는 공격](./docs/unityMultiplayer/06-server-authoritative-attack.md) | [유니티 3D 25 URP 구조와 렌더링 순서](./docs/unity3d/25-urp-rendering-overview.md) | 장 본문 |
| [유니티 데이터베이스 01 저장이 필요한 이유와 파일 저장](./docs/unityDatabase/01-save-file-basics.md) | [C# 33 유니티의 코루틴과 async 미리 보기](./docs/csharp/33-unity-coroutine-async.md) | README 선수지식 |
| [유니티 데이터베이스 01 저장이 필요한 이유와 파일 저장](./docs/unityDatabase/01-save-file-basics.md) | [유니티 3D 29 인벤토리와 드래그 앤 드롭](./docs/unity3d/29-inventory-drag-drop.md) | 장 본문 |
