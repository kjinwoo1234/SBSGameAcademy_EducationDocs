# Unreal Engine 자습 자료

언리얼 엔진 수업의 강의 순서를 따라가는 학습 자료입니다.  
에디터로 레벨을 꾸미고 블루프린트로 게임 규칙을 짜 본 뒤, **언리얼 C++**로 캐릭터·전투·AI·UI를 만들어 FPS 미니 게임을 완성합니다. 멀티플레이는 [언리얼 멀티플레이](../unrealMultiplayer/README.md) 과정에서 따로 다룹니다.  
장 번호는 학습 순서입니다. 앞 장에서 만든 프로젝트와 코드를 뒤 장에서 이어서 쓰므로 순서대로 진행합니다.

## 권장 대상

- 언리얼 엔진을 처음 다루는 학습자
- 블루프린트로 시작해 C++ 게임플레이까지 익히고 싶은 학습자

## 선수지식

- Part 01과 Part 02는 프로그래밍 지식 없이 따라갈 수 있습니다.
- Part 03부터는 C 변수·함수·포인터와 C++ 클래스·상속 기초가 필요합니다. [C](../c/README.md)와 [C++](../cpp/README.md) 과정을 먼저 마치기를 권합니다.

## 완주 후 역량

- 에디터로 레벨과 지형을 꾸미고, 머티리얼 그래프로 시간과 위치에 따라 변하는 색을 만들 수 있다.
- 블루프린트로 게임 규칙을 짜고, 게임모드·폰·컨트롤러가 나누어 맡는 일을 설명할 수 있다.
- 언리얼 C++로 액터와 컴포넌트를 만들고, 리플렉션으로 블루프린트와 함께 쓸 수 있다.
- 애니메이션 블루프린트, 몽타주, 콜리전, 데미지로 근접 전투 캐릭터를 만들 수 있다.
- 비헤이비어 트리와 내비게이션으로 순찰하고 추격하는 적을 만들 수 있다.
- UMG로 체력바와 결과 화면을 만들고, 기획한 범위대로 FPS 미니 게임 한 판을 완성할 수 있다.

## 읽기 전에

- **엔진 버전**: 언리얼 엔진 **5.8**의 **한글 에디터** 기준입니다. 메뉴와 패널 이름은 화면에 보이는 한글 그대로, 블루프린트 노드와 C++ 이름은 영문 그대로 적었습니다. 다른 5.x 버전에서는 메뉴 이름과 템플릿 구성이 조금 다를 수 있습니다.
- **C++ 예제 이름**: Part 03 이후의 C++ 예제는 프로젝트 이름을 `Practice`로, 템플릿 캐릭터 클래스를 `AMyCharacter`로 적습니다. 자신의 프로젝트 이름과 클래스 이름으로 바꿔 읽으세요.
- **그림**: 장을 5.8 화면에 맞춰 다시 다듬으면서 그림을 채워 가고 있습니다. 아직 다듬지 않은 장에는 그림이 비어 있을 수 있습니다.
- 본 과정 문서에는 설치용 공식 주소 외의 외부 사이트 링크를 넣지 않습니다.

## 프로젝트 흐름

과정 동안 프로젝트를 네 번 만듭니다. 장을 시작할 때 어느 프로젝트를 여는지 확인하세요.

| 장 | 프로젝트 | 내용 |
|---|---|---|
| 01 | 1인칭 템플릿 (블루프린트) | 에디터를 둘러보는 연습용 |
| 02~13 | 레벨 연습 (블루프린트, 엔진 기본 도형) | 레벨, 지형, 머티리얼, 워터, 블루프린트를 한 프로젝트에서 연습 |
| 14 | 창고 부수기 (블루프린트) | 블루프린트만으로 게임 한 판을 만드는 실습 |
| 15~29 | `Practice` (C++) | C++ 액터로 시작해 19장에서 3인칭 캐릭터를, 28장에서 1인칭 총을 더해 FPS 미니 게임으로 완성 |
| 멀티플레이 과정 | `Practice` 이어서 | 같은 게임을 여러 사람이 함께 플레이하도록 고침 |

## 목차

### Part 01. 에디터와 월드

- [Chapter 01 언리얼 시작하기](./01-unreal-first-steps.md)
- [Chapter 02 레벨 디자인](./02-level-design.md)
- [Chapter 03 랜드스케이프](./03-landscape.md)
- [Chapter 04 머티리얼 첫걸음과 랜드스케이프 페인트](./04-material-landscape-paint.md)
- [Chapter 05 머티리얼 — 수와 색](./05-material-number-color.md)
- [Chapter 06 머티리얼 — 시간·UV·보간](./06-material-time-uv-lerp.md)
- [Chapter 07 워터 시스템](./07-water-system.md)

### Part 02. 블루프린트

- [Chapter 08 블루프린트 첫 액터](./08-blueprint-first-actor.md)
- [Chapter 09 라이팅 기초](./09-lighting-basics.md)
- [Chapter 10 블루프린트 인터랙션 기초](./10-blueprint-interaction.md)
- [Chapter 11 흐름 제어·함수·배열](./11-blueprint-flow-function-array.md)
- [Chapter 12 게임 프레임워크 — 게임모드·폰·컨트롤러](./12-gameplay-framework.md)
- [Chapter 13 블루프린트 통신](./13-blueprint-communication.md)
- [Chapter 14 실습 — 창고 부수기 게임](./14-practice-warehouse-wrecker.md)

### Part 03. 언리얼 C++ 기초

- [Chapter 15 언리얼 C++ 첫걸음 — 부유하는 큐브](./15-cpp-floating-actor.md)
- [Chapter 16 리플렉션·이름 규칙·컨테이너·어서트](./16-reflection-containers-assert.md)
- [Chapter 17 액터와 컴포넌트](./17-actor-component.md)
- [Chapter 18 로깅과 게임모드](./18-logging-gamemode.md)

### Part 04. 캐릭터와 전투

- [Chapter 19 3인칭 템플릿 분석](./19-third-person-template.md)
- [Chapter 20 애니메이션 블루프린트와 스테이트 머신](./20-anim-blueprint-state-machine.md)
- [Chapter 21 Mixamo와 애니메이션 리타기팅](./21-mixamo-retargeting.md)
- [Chapter 22 애니메이션 몽타주·델리게이트·노티파이](./22-anim-montage-notify.md)
- [Chapter 23 충돌 설정과 공격 판정](./23-collision-damage-trace.md)
- [Chapter 24 데미지와 게임 규칙](./24-damage-playerstate-gamemode.md)
- [Chapter 25 UMG로 UI 만들기](./25-umg-widget-ui.md)

### Part 05. AI

- [Chapter 26 비헤이비어 트리](./26-behavior-tree.md)
- [Chapter 27 내비게이션](./27-navigation.md)

### Part 06. FPS 미니 게임

- [Chapter 28 발사체와 히트스캔](./28-projectile-hitscan.md)
- [Chapter 29 FPS 기획과 시스템 통합](./29-fps-system-integration.md)

멀티플레이는 이 과정을 마친 뒤 [언리얼 멀티플레이](../unrealMultiplayer/README.md) 과정에서 이 프로젝트를 이어서 고칩니다.

### Part 07. 보충

주차표에 넣지 않은 장입니다. 적힌 장까지 마친 뒤 언제든 진행할 수 있고, 뒤 장에서 이 장의 내용을 쓰지 않습니다.

- [Chapter 30 보충 — 머티리얼 도형과 합성](./30-material-shapes-blend.md) — Chapter 06 뒤

---

[상위 문서로 돌아가기](../../README.md)
