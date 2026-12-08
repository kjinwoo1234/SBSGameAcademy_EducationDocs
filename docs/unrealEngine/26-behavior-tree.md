# Chapter 26 비헤이비어 트리

> 이 장은 Chapter 19를 마친 뒤 합니다. Chapter 19의 `BP_ThirdPersonCharacter`를 복제해 적을 만들고, Chapter 18의 `PLOG` 매크로를 씁니다.

## 학습 목표

- 블랙보드, 비헤이비어 트리, AI 컨트롤러가 각각 맡는 일을 구분할 수 있다.
- 컴포짓·데코레이터·서비스·태스크 노드의 역할을 구분하고 상황에 맞는 노드를 고를 수 있다.
- 블루프린트와 C++로 블랙보드 값을 채우는 태스크를 만들 수 있다.
- 추격과 순찰을 오가는 트리를 구성하고, 관찰자 중단으로 행동이 바뀌는 순서를 따라갈 수 있다.
- 실행 중인 트리와 블랙보드 값을 보며 동작하지 않는 지점을 찾을 수 있다.

## 본문

### 26-1 적에게 판단을 넣는 방법

지금 레벨에 놓인 적 캐릭터는 가만히 서서 맞기만 합니다. 적이 플레이어를 보면 쫓아오고, 놓치면 다시 돌아다니게 만들려면 "지금 무엇을 할지" 판단하는 장치가 필요합니다.

가장 먼저 떠오르는 방법은 Chapter 08의 Tick에 조건 검사를 줄줄이 넣는 것입니다. "플레이어가 보이면 쫓아가고, 아니면 순찰 지점으로 가고, 도착했으면 4초 쉬고..." 행동이 두세 개일 때는 이것으로 충분합니다. 그런데 공격, 도망, 엄폐, 소리 듣고 확인하러 가기가 더해지면 "지금 쉬는 중인데 플레이어가 보이면?", "공격하는 도중 체력이 낮아지면?" 같은 조합이 행동 수의 제곱만큼 늘어납니다. Chapter 20의 스테이트 머신도 상태마다 전환 화살표를 그려야 해서 상태가 많아지면 화살표가 엉킵니다.

언리얼은 AI의 판단을 **우선순위가 있는 나무 모양 그래프**로 그리는 도구를 제공합니다. 위에서부터, 왼쪽부터 "이걸 할 수 있나?"를 차례로 물어 처음으로 할 수 있는 행동을 고릅니다. 새 행동을 넣을 때는 우선순위에 맞는 자리에 가지 하나를 꽂으면 되고, 다른 행동과의 전환 화살표를 그릴 필요가 없습니다.

| 방법 | 판단을 적는 곳 | 행동이 늘어날 때 |
|---|---|---|
| Tick 안의 조건문 | 블루프린트 그래프의 Branch 줄 | 조건이 서로 얽혀 어디를 고쳐야 할지 찾기 어렵다 |
| 스테이트 머신 (Chapter 20) | 상태와 전환 화살표 | 상태 쌍마다 화살표가 필요해 그래프가 엉킨다 |
| 비헤이비어 트리 | 왼쪽일수록 우선인 가지 | 우선순위 자리에 가지를 하나 더 꽂으면 된다 |

비헤이비어 트리는 혼자 동작하지 않고 두 가지 에셋이 짝을 이룹니다.

| 에셋 | 역할 | 빗대면 |
|---|---|---|
| **블랙보드** (Blackboard) | AI가 기억하는 값을 이름과 함께 적어 두는 메모판 | 변수 목록 |
| **비헤이비어 트리** (Behavior Tree) | 메모판의 값을 보고 어떤 행동을 어떤 순서로 할지 정하는 그래프 | 이벤트 그래프의 흐름 |

블랙보드에는 "쫓을 대상", "순찰할 위치", "적이 보이는가" 같은 값을 둡니다. 값 하나를 **키**(Key)라고 부릅니다. 비헤이비어 트리는 그 키를 읽어 행동을 고르고, 행동의 결과를 다시 키에 적습니다. 값을 트리 밖에 따로 두기 때문에, 감지 기능처럼 트리와 상관없는 곳에서 키를 바꿔도 트리가 그 변화를 보고 행동을 바꿉니다.

만들 것을 미리 정리합니다.

| 이름 | 종류 | 하는 일 |
|---|---|---|
| `BP_Enemy` | 캐릭터 블루프린트 | 적의 몸. `BP_ThirdPersonCharacter`를 복제한다 |
| `BP_EnemyController` | AI 컨트롤러 블루프린트 | 적을 조종하고, 트리를 실행하고, 플레이어를 감지한다 |
| `BB_Enemy` | 블랙보드 | 적이 기억하는 값 세 개 |
| `BT_Enemy` | 비헤이비어 트리 | 추격과 순찰 중 무엇을 할지 고른다 |
| `BTT_FindRandomPatrol` | 블루프린트 태스크 | 순찰할 위치를 골라 블랙보드에 적는다 |
| `UBTTask_FindRandomPatrol` | C++ 태스크 | 위 태스크를 C++로 만든 것 |

### 26-2 AI 컨트롤러

트리를 누가 실행할지부터 정해야 합니다. 캐릭터 블루프린트에 트리를 직접 붙이면, 같은 몸을 플레이어가 조종할 때도 트리가 돌아 버립니다. 그래서 언리얼은 "몸"과 "머리"를 나눕니다.

Chapter 18에서 폰을 조종하는 주체가 컨트롤러라고 했습니다. 사람이 조종하면 플레이어 컨트롤러, 컴퓨터가 조종하면 **AI 컨트롤러**(AI Controller)입니다. 비헤이비어 트리와 블랙보드는 AI 컨트롤러에 붙어서 실행됩니다.

| 비교 | 플레이어 컨트롤러 | AI 컨트롤러 |
|---|---|---|
| 조종하는 주체 | 키보드·마우스·게임패드를 누르는 사람 | 비헤이비어 트리 |
| 입력을 받는 곳 | 향상된 입력 (Chapter 19) | 블랙보드 값, 감지 컴포넌트 |
| 이동 방법 | `Add Movement Input` | `Move To`처럼 내비 메시를 따라 길을 찾는 이동 |
| 빙의되는 때 | 게임모드가 디폴트 폰을 만들 때 | 폰의 **AI 자동 빙의** 설정에 따라 |

적 캐릭터와 AI 컨트롤러를 준비합니다.

1. 콘텐츠 브라우저에서 `BP_ThirdPersonCharacter`를 우클릭해 **복제**를 누르고 이름을 `BP_Enemy`로 짓는다.
2. 콘텐츠 브라우저 빈 곳을 우클릭해 **블루프린트 클래스**를 누르고, 창 아래 **모든 클래스**에서 `AIController`를 검색해 부모로 고른다. 이름을 `BP_EnemyController`로 짓는다.
3. `BP_Enemy`를 열어 툴바의 **클래스 디폴트**를 누른다.
4. 디테일 패널의 **폰 → AI 컨트롤러 클래스**를 `BP_EnemyController`로 바꾼다.
5. 같은 곳의 **AI 자동 빙의**가 `Placed in World or Spawned`인지 확인하고 컴파일, 저장한다.
6. `BP_Enemy`를 레벨에 하나 끌어다 놓는다.

**AI 자동 빙의**(Auto Possess AI)는 이 폰이 생길 때 **AI 컨트롤러 클래스**에 적힌 컨트롤러를 자동으로 만들어 빙의시키는 설정입니다.

| 값 | AI 컨트롤러가 붙는 때 |
|---|---|
| `Disabled` | 자동으로 붙지 않는다. 직접 `Spawn Default Controller`를 불러야 한다 |
| `Placed in World` | 에디터에서 레벨에 놓은 폰만 |
| `Spawned` | 게임 중 `Spawn Actor`로 만든 폰만 |
| `Placed in World or Spawned` | 둘 다 |

같은 캐릭터 클래스라도 플레이어 컨트롤러가 빙의하면 플레이어가 되고 AI 컨트롤러가 빙의하면 적이 됩니다. `BP_Enemy`는 `BP_ThirdPersonCharacter`를 복제했으므로 부모가 같은 C++ 캐릭터 `AMyCharacter`이고, Chapter 24에서 만든 체력과 `TakeDamage`도 그대로 가집니다.

플레이한 뒤 `Shift + F1`로 마우스를 풀고 아웃라이너를 보면 `BP_EnemyController`로 시작하는 액터가 하나 생겨 있으면 성공입니다. 보이지 않으면 4번의 AI 컨트롤러 클래스를 다시 확인합니다. 나중에 적을 스포너로 만들 계획인데 **AI 자동 빙의**를 `Placed in World`로 두면, 스폰된 적에는 컨트롤러가 없어 트리가 돌지 않는 실수가 자주 납니다.

### 26-3 블랙보드와 비헤이비어 트리 만들기

컨트롤러가 생겼으니 컨트롤러가 기억할 값과 실행할 트리를 만듭니다. 블랙보드를 먼저 만드는 이유는, 트리의 노드들이 "어느 키를 읽을지"를 블랙보드의 키 목록에서 고르기 때문입니다. 키가 없으면 트리에서 고를 것이 없습니다.

1. 콘텐츠 브라우저를 우클릭해 **인공지능 → 블랙보드**를 만들고 이름을 `BB_Enemy`로 짓는다.
2. `BB_Enemy`를 열어 **새 키**로 아래 세 개를 만든다. 키를 고른 뒤 디테일 패널에서 키 타입의 세부 값을 정한다.

| 키 이름 | 키 타입 | 용도 |
|---|---|---|
| `EnemyActor` | Object. 베이스 클래스를 Actor로 | 쫓을 대상 |
| `HasLineOfSight` | Bool | 대상이 보이는가 |
| `PatrolLocation` | Vector | 순찰할 위치 |

블랙보드를 처음 만들면 `SelfActor` 키가 이미 들어 있습니다. 트리를 실행하는 폰 자신을 가리키는 키이므로 지우지 않고 둡니다.

3. **인공지능 → 비헤이비어 트리**를 만들고 이름을 `BT_Enemy`로 짓는다.
4. `BT_Enemy`를 열고 그래프 빈 곳을 누른 뒤 디테일 패널의 **블랙보드 에셋**이 `BB_Enemy`인지 확인한다. 비어 있으면 `BB_Enemy`를 고른다.

비헤이비어 트리 에디터의 구역입니다.

| 구역 | 하는 일 |
|---|---|
| 툴바 | **새 태스크**, **새 데코레이터**, **새 서비스**로 블루프린트 노드를 만든다. 오른쪽 끝의 **비헤이비어 트리**·**블랙보드** 버튼으로 두 에셋 편집 화면을 오간다 |
| 그래프 | Root에서 아래로 노드를 이어 트리를 그린다 |
| 디테일 | 고른 노드의 설정. 어느 블랙보드 키를 쓸지 여기서 고른다 |
| 블랙보드 | 연결된 블랙보드의 키 목록. 플레이 중에는 키의 현재 값이 보인다 |

트리를 컨트롤러에 연결합니다.

5. `BP_EnemyController`를 열어 이벤트 그래프에서 `Event On Possess`를 만든다.
6. 그 실행 핀에서 `Run Behavior Tree` 노드를 꺼내 **BTAsset**을 `BT_Enemy`로 고르고 컴파일, 저장한다.

#### 노드 해석

- `Event On Possess`는 컨트롤러가 폰에 빙의한 순간 실행됩니다. `Event BeginPlay`를 쓰지 않는 이유는, 컨트롤러의 BeginPlay가 빙의보다 먼저 올 수 있어서 그때는 조종할 몸이 아직 없기 때문입니다. 트리의 태스크는 대부분 몸(**Controlled Pawn**)을 쓰므로 빙의 뒤에 시작해야 안전합니다.
- `Run Behavior Tree`는 트리 에셋에 지정된 블랙보드를 컨트롤러에 준비하고 트리를 시작합니다. 블랙보드를 따로 연결하는 노드(`Use Blackboard`)를 부를 필요가 없는 것은 이 노드가 그 일까지 하기 때문입니다.
- **BTAsset**을 비워 두면 컴파일은 되지만 플레이 중 출력 로그에 경고만 남고 트리가 시작되지 않으며, **Return Value**가 거짓이 됩니다. 적이 꼼짝하지 않을 때 가장 먼저 볼 곳입니다.

아직 트리에 아무 노드가 없으므로 플레이해도 적은 그대로 서 있습니다. 컴파일 오류 없이 저장되면 여기까지 성공입니다.

### 26-4 트리의 노드 종류

트리에 노드를 놓기 전에 노드가 몇 종류이고 각각 무엇을 하는지 알아야 합니다. 블루프린트 그래프는 실행 핀을 따라 한 줄로 흐르지만, 비헤이비어 트리는 "누구에게 먼저 물어볼지"를 나무 모양으로 정합니다.

비헤이비어 트리는 맨 위 **Root**에서 시작해 아래로, 같은 높이에서는 왼쪽에서 오른쪽으로 실행됩니다. 에디터는 노드마다 오른쪽 위에 실행 순서 번호를 표시하므로, 노드를 옮긴 뒤에는 번호로 순서를 확인합니다. 노드는 크게 네 종류입니다.

| 종류 | 그래프에서의 모습 | 하는 일 |
|---|---|---|
| **컴포짓** (Composite) | 자식을 가지는 회색 노드 | 자식을 어떤 순서로, 언제까지 실행할지 정한다. 직접 행동하지 않는다 |
| **태스크** (Task) | 자식이 없는 맨 아래 보라색 노드 | 실제 행동. 이동, 대기, 공격, 블랙보드 값 쓰기 |
| **데코레이터** (Decorator) | 노드 위쪽에 붙는 파란 띠 | 조건. 조건이 맞을 때만 붙은 노드가 실행된다 |
| **서비스** (Service) | 노드 아래쪽에 붙는 초록 띠 | 붙은 노드가 실행되는 동안 일정 간격으로 무언가를 갱신한다 |

데코레이터와 서비스는 혼자 놓을 수 없고, 컴포짓이나 태스크를 우클릭해 **데코레이터 추가**, **서비스 추가**로 붙입니다.

모든 노드는 실행이 끝나면 부모에게 결과를 알립니다. 컴포짓은 자식의 결과를 보고 다음 자식으로 갈지 멈출지 정합니다.

| 결과 | 뜻 | 예 |
|---|---|---|
| `Succeeded` | 성공 | `Move To`가 목적지에 도착했다 |
| `Failed` | 실패 | 갈 수 있는 길이 없다, 데코레이터 조건이 거짓이다 |
| `InProgress` | 아직 하는 중 | 걸어가는 중. 끝나면 나중에 성공이나 실패를 알린다 |
| `Aborted` | 중간에 끊겼다 | 더 중요한 행동이 끼어들었다 |

#### 컴포짓

| 노드 | 자식 실행 방식 | 성공하는 때 | 실패하는 때 | 쓰는 곳 |
|---|---|---|---|---|
| **셀렉터** (Selector) | 왼쪽부터 하나씩 시도 | 자식 하나가 성공하면 바로 성공하고 멈춘다 | 모든 자식이 실패하면 | 여러 행동 중 **하나를 고를 때**. 왼쪽일수록 우선 |
| **시퀀스** (Sequence) | 왼쪽부터 차례로 모두 | 모든 자식이 성공하면 | 자식 하나가 실패하면 바로 실패하고 멈춘다 | **순서대로 해야 하는** 행동. 위치 고르기 → 가기 → 쉬기 |
| **Simple Parallel** | 메인 태스크 하나와 보조 트리를 동시에 | 메인 태스크가 끝나면 | 메인 태스크가 실패하면 | 이동하면서 동시에 소리 내기처럼 겹치는 행동 |

셀렉터는 "이 중 되는 것 하나", 시퀀스는 "이것 다"라고 기억하면 됩니다. 셀렉터는 블루프린트의 `Branch`를 여러 개 이어 붙인 것과 비슷합니다. 시퀀스는 블루프린트의 `Sequence` 노드와 이름이 같지만, 블루프린트 쪽은 앞 핀이 어떻게 되든 모든 핀을 실행하고 비헤이비어 트리 쪽은 중간에 실패하면 멈춘다는 점이 다릅니다.

#### 데코레이터

| 노드 | 조건 | 쓰는 곳 |
|---|---|---|
| **Blackboard** | 블랙보드 키가 설정되었는가(`Is Set`), 값이 무엇인가 | 플레이어가 보일 때만 추격 |
| **Compare BBEntries** | 블랙보드 키 두 개가 같은가 | 목표와 현재 대상이 같은지 |
| **Cooldown** | 이 노드가 끝난 뒤 정한 시간이 지났는가 | 공격 후 3초는 다시 공격하지 않기 |
| **Loop** | 붙은 노드를 정한 횟수만큼 되풀이 | 같은 자리를 세 번 왕복 |
| **Time Limit** | 정한 시간이 지나면 실패로 끊는다 | 10초 안에 도착하지 못하면 포기 |
| **Is At Location** | 폰이 블랙보드 위치 근처에 있는가 | 이미 도착했으면 이동 생략 |
| **Does Path Exist** | 두 위치 사이에 길이 있는가 | 갈 수 없는 곳이면 다른 행동 |
| **Force Success** | 결과를 무조건 성공으로 바꾼다 | 실패해도 시퀀스를 계속 이어 가기 |

#### 서비스

| 노드 | 하는 일 | 쓰는 곳 |
|---|---|---|
| **Default Focus** | 블랙보드 키의 대상을 컨트롤러가 바라보게 한다 | 추격 중 플레이어 쪽으로 몸 돌리기 |
| **Run EQS** | 환경 쿼리를 주기적으로 돌려 결과를 키에 적는다 | 엄폐할 곳 찾기 |
| 직접 만든 서비스 | **새 서비스**로 만들고 `Event Receive Tick AI`에 할 일을 적는다 | 플레이어와의 거리를 0.5초마다 키에 적기 |

서비스는 붙은 노드가 실행 중일 때만 돕니다. 순찰 시퀀스에 붙인 서비스는 추격 중에는 멈춥니다. 매 프레임 도는 Tick과 달리 간격(**Interval**)을 정할 수 있어 무거운 계산을 아낄 수 있습니다.

#### 태스크

| 노드 | 하는 일 | 끝나는 때 |
|---|---|---|
| **Move To** | 블랙보드의 위치나 액터까지 내비 메시를 따라 걸어간다 | 도착하면 성공, 길이 없으면 실패 |
| **Wait** | 정한 시간만큼 기다린다 | 시간이 다 되면 성공 |
| **Rotate to face BB entry** | 블랙보드 키의 대상을 향해 돈다 | 다 돌면 성공 |
| **Play Animation** | 애니메이션을 재생한다 | 재생이 끝나면 성공 |
| **Run Behavior** | 다른 비헤이비어 트리를 이 자리에서 실행한다 | 그 트리가 끝나면 |
| **Finish With Result** | 정한 결과를 바로 돌려준다 | 즉시 |
| 직접 만든 태스크 | **새 태스크**나 C++로 만든다. 26-5, 26-6에서 만든다 | `Finish Execute`를 부를 때 |

세 가지 붙임 노드는 하는 때가 다릅니다.

| 비교 | 데코레이터 | 서비스 | 태스크 |
|---|---|---|---|
| 붙는 곳 | 노드 위 | 노드 아래 | 트리의 잎 |
| 실행되는 때 | 노드에 들어가기 전, 그리고 관찰 중인 키가 바뀔 때 | 노드가 실행되는 동안 정한 간격마다 | 차례가 왔을 때 한 번 |
| 하는 일 | 들어갈지 말지 판단 | 값을 갱신 | 행동하고 결과를 알림 |

![Root 아래 셀렉터가 데코레이터를 단 Chase Player 시퀀스와 Patrol 시퀀스로 갈라지는 BT_Enemy 트리: 1 Root, 2 셀렉터, 3 추격 시퀀스와 데코레이터 띠, 4 순찰 시퀀스, 5 실행 순서 번호](./img/26-behavior-tree-layout.png)

### 26-5 순찰 만들기

먼저 아무 곳이나 돌아다니는 순찰부터 만듭니다. 기본 태스크 중 `Move To`는 "블랙보드에 적힌 곳으로 가라"만 할 수 있고, 갈 곳을 정하지는 못합니다. 그래서 갈 위치를 무작위로 골라 블랙보드에 적는 태스크를 직접 만들어야 합니다.

1. 비헤이비어 트리 에디터 툴바의 **새 태스크**를 누르고 `BTTask_BlueprintBase`를 고른다. 이름을 `BTT_FindRandomPatrol`로 짓는다.
2. 내 블루프린트 패널에서 변수 `PatrolLocationKey`를 추가한다. 타입은 **Blackboard Key Selector**이고 **인스턴스 편집가능**에 체크한다.
3. 변수 `Radius`를 추가한다. 타입은 **Float**, 기본값은 `1000`, **인스턴스 편집가능**에 체크한다.
4. 내 블루프린트 패널의 **함수 → 오버라이드**에서 **Receive Execute AI**를 골라 `Event Receive Execute AI`를 만든다.
5. 이벤트의 **Controlled Pawn**에서 `Get Actor Location`을 꺼낸다.
6. `Get Random Reachable Point In Radius` 노드를 만들어 **Origin**에 5번 위치를, **Radius**에 `Radius` 변수를 연결한다.
7. `Set Blackboard Value as Vector` 노드의 **Key**에 `PatrolLocationKey`를, **Value**에 6번의 **Random Location**을 연결한다.
8. 마지막에 `Finish Execute` 노드를 연결하고 **Success**에 체크한 뒤 컴파일, 저장한다.

#### 노드 해석

- `Event Receive Execute AI`는 트리에서 이 태스크 차례가 왔을 때 실행됩니다. 이름에 AI가 없는 `Receive Execute`도 있지만, AI 버전은 **Owner Controller**와 **Controlled Pawn**을 바로 꺼내 주므로 캐스트할 필요가 없습니다.
- `PatrolLocationKey`를 **Blackboard Key Selector** 타입으로 만든 이유는, 키 이름을 태스크 안에 글자로 박아 두지 않고 트리에서 고르게 하려는 것입니다. 같은 태스크를 다른 트리, 다른 키에도 쓸 수 있습니다. **인스턴스 편집가능**을 빼면 트리의 디테일 패널에 항목이 나오지 않아 키를 고를 수 없습니다.
- `Radius`도 같은 이유로 변수로 뺐습니다. 넓은 맵의 적은 `3000`, 좁은 방의 적은 `500`처럼 트리에서 노드마다 다르게 줄 수 있습니다.
- `Get Random Reachable Point In Radius`는 기준 위치 주변에서 **걸어서 갈 수 있는** 임의의 지점을 돌려줍니다. 그냥 무작위 좌표를 만들면 벽 속이나 절벽 아래가 뽑혀 `Move To`가 실패합니다. 내비 메시가 없으면 이 노드는 찾지 못했다는 뜻으로 **Return Value**가 거짓이 됩니다.
- `Finish Execute`는 트리에게 "이 태스크가 끝났다"고 알립니다. 이 노드를 빼면 태스크가 영원히 `InProgress`로 남아 트리가 다음 노드로 넘어가지 않습니다. **Success**를 끄면 `Failed`로 알리게 되어 시퀀스가 거기서 멈춥니다.

트리를 구성합니다.

9. `BT_Enemy`에서 Root 아래쪽 가장자리를 끌어 빈 곳에 놓고, 뜨는 목록에서 **Selector**를 고른다.
10. 셀렉터 아래쪽을 같은 방법으로 끌어 **Sequence**를 만들고, 디테일 패널에서 노드 이름을 `Patrol`로 바꾼다.
11. 시퀀스 아래에 왼쪽부터 `BTT_FindRandomPatrol`, `Move To`, `Wait` 태스크를 만든다.
12. `BTT_FindRandomPatrol`을 선택하고 디테일 패널의 **Patrol Location Key**를 `PatrolLocation`으로 고른다.
13. `Move To`의 **블랙보드 키**를 `PatrolLocation`으로 고른다.
14. `Wait`의 **대기 시간**을 `4`로 한다.

AI가 걸어 다니려면 걸을 수 있는 영역 정보가 필요합니다. 이것을 **내비 메시**(Navigation Mesh)라고 합니다.

15. 액터 배치 패널의 **볼륨**에서 **내비 메시 바운드 볼륨**을 끌어 레벨에 놓는다.
16. 디테일 패널의 스케일을 키워 적이 다닐 바닥 전체를 덮는다.
17. 뷰포트에서 `P`를 눌러 걸을 수 있는 영역이 초록색으로 덮였는지 본다.

내비 메시가 무엇을 기준으로 만들어지는지는 Chapter 27에서 자세히 다룹니다.

플레이하면 적이 임의의 위치로 걸어가 4초 쉬기를 반복하면 성공입니다. 적이 그 자리에서 꼼짝하지 않으면 두 가지를 먼저 봅니다. 바닥에 초록색이 없으면 내비 메시 바운드 볼륨이 바닥을 덮지 않은 것입니다. 초록색은 있는데 블랙보드 패널(26-10)의 `PatrolLocation` 값이 계속 비어 있다면 12번의 **Patrol Location Key**를 고르지 않아 위치가 적히지 않은 것입니다. 이때는 `Move To`가 갈 곳이 없어 곧바로 실패하고, 트리가 처음부터 다시 도는 일만 되풀이합니다.

### 26-6 같은 태스크를 C++로 만들기

블루프린트 태스크는 빨리 만들 수 있지만, 적이 수십 마리가 되고 태스크가 복잡해지면 C++가 더 빠르고 고치기도 쉽습니다. Chapter 15에서 정한 대로 `Practice` 프로젝트는 기능을 C++에 두는 것이 원칙이므로, 26-5의 `BTT_FindRandomPatrol`을 C++로 다시 만들어 봅니다. 트리 쪽에서는 블루프린트 태스크와 똑같이 보이고 똑같이 쓰입니다.

먼저 AI 관련 엔진 모듈을 프로젝트에 추가합니다. `Source/Practice/Practice.Build.cs`를 열어 모듈 목록 끝에 세 이름을 더합니다. 목록에 이미 있는 이름은 다시 적지 않습니다.

```csharp
PublicDependencyModuleNames.AddRange(new string[] {
	"Core", "CoreUObject", "Engine", "InputCore", "EnhancedInput", "UMG",
	"AIModule", "GameplayTasks", "NavigationSystem"
});
```

#### 코드 해석

- `AIModule`에는 AI 컨트롤러, 블랙보드, 비헤이비어 트리 노드의 부모 클래스가 들어 있습니다. 빼면 `BTTask_BlackboardBase.h`를 찾지 못해 빌드가 실패합니다.
- `GameplayTasks`는 비헤이비어 트리 태스크가 내부에서 쓰는 모듈입니다. 코드에서 직접 부르지 않아도, 빼면 링크 단계에서 이름을 찾지 못한다는 오류(`unresolved external symbol`)가 납니다.
- `NavigationSystem`은 내비 메시에서 갈 수 있는 지점을 찾는 `UNavigationSystemV1`이 들어 있는 모듈입니다.
- `UMG`는 Chapter 25에서 추가한 것입니다. `Build.cs`를 고친 뒤에는 에디터를 닫고 빌드합니다.

이제 태스크 클래스를 만듭니다.

1. 에디터를 다시 열고 **툴 → 새로운 C++ 클래스**에서 **모든 클래스** 탭을 눌러 `BTTask_BlackboardBase`를 찾아 부모로 고른다.
2. 이름을 `BTTask_FindRandomPatrol`로 짓고 클래스를 만든다.
3. 만들어진 헤더 파일을 아래처럼 고친다.

```cpp
// BTTask_FindRandomPatrol.h
#pragma once

#include "CoreMinimal.h"
#include "BehaviorTree/Tasks/BTTask_BlackboardBase.h"
#include "BTTask_FindRandomPatrol.generated.h"

UCLASS()
class PRACTICE_API UBTTask_FindRandomPatrol : public UBTTask_BlackboardBase
{
	GENERATED_BODY()

public:
	UBTTask_FindRandomPatrol();

protected:
	virtual EBTNodeResult::Type ExecuteTask(UBehaviorTreeComponent& OwnerComp, uint8* NodeMemory) override;

	UPROPERTY(EditAnywhere, Category = "Patrol")
	float Radius = 1000.0f;
};
```

#### 코드 해석

- 부모를 `UBTTask_BlackboardBase`로 고른 이유는, 이 클래스가 블랙보드 키 하나를 고르는 칸(`BlackboardKey`)을 이미 가지고 있기 때문입니다. 26-5에서 직접 만든 `PatrolLocationKey` 변수가 할 일을 부모가 대신합니다. 키가 필요 없는 태스크라면 `UBTTaskNode`를 부모로 씁니다.
- `ExecuteTask`는 블루프린트의 `Event Receive Execute AI`에 해당합니다. 트리가 이 태스크에 차례를 넘길 때 부릅니다. `OwnerComp`는 이 트리를 돌리는 컴포넌트로, 여기서 컨트롤러와 블랙보드를 꺼냅니다. `NodeMemory`는 노드별 저장 공간인데 이 태스크에서는 쓰지 않습니다.
- 돌려주는 값 `EBTNodeResult::Type`이 26-4 표의 결과입니다. 블루프린트에서는 `Finish Execute`를 따로 불렀지만, C++에서는 함수가 결과를 돌려주는 것으로 끝을 알립니다.
- `Radius`에 `EditAnywhere`를 붙여 트리의 디테일 패널에서 노드마다 값을 바꿀 수 있게 합니다. 블루프린트 변수의 **인스턴스 편집가능**과 같은 역할입니다.

4. `.cpp` 파일을 아래처럼 고친다.

```cpp
// BTTask_FindRandomPatrol.cpp
#include "BTTask_FindRandomPatrol.h"
#include "Practice.h"
#include "AIController.h"
#include "NavigationSystem.h"
#include "BehaviorTree/BlackboardComponent.h"

UBTTask_FindRandomPatrol::UBTTask_FindRandomPatrol()
{
	NodeName = TEXT("Find Random Patrol");
	BlackboardKey.AddVectorFilter(this, GET_MEMBER_NAME_CHECKED(UBTTask_FindRandomPatrol, BlackboardKey));
}

EBTNodeResult::Type UBTTask_FindRandomPatrol::ExecuteTask(UBehaviorTreeComponent& OwnerComp, uint8* NodeMemory)
{
	AAIController* Controller = OwnerComp.GetAIOwner();
	APawn* Pawn = Controller ? Controller->GetPawn() : nullptr;
	if (Pawn == nullptr)
	{
		return EBTNodeResult::Failed;
	}

	UNavigationSystemV1* NavSystem = FNavigationSystem::GetCurrent<UNavigationSystemV1>(Pawn->GetWorld());
	FNavLocation RandomPoint;
	if (NavSystem == nullptr ||
		!NavSystem->GetRandomReachablePointInRadius(Pawn->GetActorLocation(), Radius, RandomPoint))
	{
		PLOG(Warning, TEXT("%s: no reachable point"), *Pawn->GetName());
		return EBTNodeResult::Failed;
	}

	OwnerComp.GetBlackboardComponent()->SetValueAsVector(GetSelectedBlackboardKey(), RandomPoint.Location);
	return EBTNodeResult::Succeeded;
}
```

#### 코드 해석

- `NodeName`은 트리 그래프의 노드에 표시될 이름입니다. 적지 않으면 클래스 이름에서 앞부분을 뗀 이름이 표시됩니다.
- `AddVectorFilter`는 키 고르는 칸에 **Vector 타입 키만** 나오게 합니다. 빼면 `EnemyActor`나 `HasLineOfSight`도 목록에 나와서 잘못 고를 수 있고, 그러면 벡터 값이 저장되지 않습니다. `GET_MEMBER_NAME_CHECKED`는 변수 이름을 글자로 바꿔 주되 오타가 있으면 컴파일 오류를 내 줍니다.
- `OwnerComp.GetAIOwner()`로 컨트롤러를, `GetPawn()`으로 조종 중인 몸을 꺼냅니다. 블루프린트 이벤트가 **Controlled Pawn** 핀으로 바로 주던 것을 C++에서는 이렇게 찾아갑니다. 빙의가 풀린 순간에는 폰이 없을 수 있으므로 `nullptr`을 먼저 확인하고 실패를 돌려줍니다.
- `FNavigationSystem::GetCurrent`로 지금 월드의 내비게이션 시스템을 가져오고, `GetRandomReachablePointInRadius`로 블루프린트의 같은 이름 노드와 똑같은 일을 합니다. 찾은 지점은 `FNavLocation`의 `Location`에 들어 있습니다.
- 찾지 못하면 Chapter 18의 `PLOG`로 출력 로그에 적고 `Failed`를 돌려줍니다. 내비 메시가 없는 레벨에서 적이 꼼짝하지 않을 때 이 로그가 원인을 바로 알려 줍니다.
- `GetSelectedBlackboardKey()`는 트리의 디테일 패널에서 고른 키의 이름입니다. 키 이름을 코드에 `TEXT("PatrolLocation")`처럼 박지 않으므로 블랙보드의 키 이름을 바꿔도 코드를 고칠 필요가 없습니다.
- 마지막 `return EBTNodeResult::Succeeded`가 블루프린트의 `Finish Execute`(**Success** 체크)에 해당합니다.

5. 에디터를 닫고 빌드한 뒤 다시 연다.
6. `BT_Enemy`의 `Patrol` 시퀀스에서 `BTT_FindRandomPatrol`을 지우고 그 자리에 **Find Random Patrol** 태스크를 놓는다.
7. 디테일 패널의 **Blackboard Key**를 `PatrolLocation`으로 고른다. 목록에 Vector 키만 보이는지 확인한다.

플레이해서 26-5와 똑같이 순찰하면 성공입니다. 노드 목록에 **Find Random Patrol**이 없으면 빌드가 실패했거나 에디터를 다시 열지 않은 것이므로 출력 로그의 빌드 오류부터 봅니다.

| 비교 | 블루프린트 태스크 `BTT_FindRandomPatrol` | C++ 태스크 `UBTTask_FindRandomPatrol` |
|---|---|---|
| 만드는 곳 | 트리 에디터의 **새 태스크** | **툴 → 새로운 C++ 클래스** |
| 시작 이벤트 | `Event Receive Execute AI` | `ExecuteTask` 재정의 |
| 끝 알리기 | `Finish Execute` 노드 | 결과 값을 `return` |
| 키 고르는 칸 | **Blackboard Key Selector** 변수를 직접 추가 | 부모가 가진 `BlackboardKey` |
| 고치고 확인하기 | 컴파일만 하면 바로 | 빌드가 필요 |
| 어울리는 곳 | 빠르게 시험해 보는 행동 | 여러 적이 오래 쓰는 기본 행동 |

이후 절은 두 태스크 중 어느 것을 트리에 두어도 똑같이 따라 할 수 있습니다.

### 26-7 플레이어 감지

순찰하는 적은 플레이어가 앞을 지나가도 모른 척합니다. 적이 플레이어를 볼 수 있어야 쫓아갈 수 있습니다. 매 Tick 플레이어와의 거리와 각도를 계산하고 벽에 가렸는지 라인 트레이스로 검사할 수도 있지만, 언리얼에는 이 일을 대신하는 **AI 퍼셉션**(AI Perception) 컴포넌트가 있습니다. AI 컨트롤러에 감각 기관 역할의 컴포넌트를 붙이고, "보았다/놓쳤다"가 바뀔 때만 이벤트로 알려 받습니다.

1. `BP_EnemyController`를 열어 컴포넌트 패널의 **추가**에서 **AIPerception** 컴포넌트를 추가한다.
2. 디테일 패널의 **감각 환경설정**에 `+`로 항목을 추가하고 **AI 시야 환경설정**을 고른다.
3. 추가한 항목을 펼쳐 **소속별 탐지**의 적, 중립, 아군에 모두 체크한다.

시야 설정의 주요 값입니다. 처음에는 기본값으로 두고, 적이 너무 멀리서 알아채거나 너무 늦게 알아채면 조절합니다.

| 항목(영문 이름) | 뜻 | 바꾸면 |
|---|---|---|
| `Sight Radius` | 이 거리 안에 들어와야 보이기 시작한다 | 줄이면 가까이 가야 알아챈다 |
| `Lose Sight Radius` | 이 거리 밖으로 나가야 놓친다. `Sight Radius`보다 크게 둔다 | 같게 두면 경계선에서 보았다 놓쳤다를 반복한다 |
| `Peripheral Vision Half Angle Degrees` | 정면에서 좌우로 몇 도까지 보이는가 | `90`이면 앞쪽 반원 전체, `30`이면 좁은 시야 |
| 소속별 탐지 (`Detection by Affiliation`) | 적·중립·아군 중 무엇을 볼 것인가 | 팀을 정하지 않은 액터는 모두 중립이라, 적만 체크하면 플레이어가 보이지 않는다 |
| `Max Age` | 놓친 뒤 기억이 남는 시간. `0`이면 계속 기억한다 | 감지 기록이 언제 지워질지 정한다 |

3번에서 셋 다 체크하는 이유가 표의 네 번째 줄입니다. 플레이어와 적에게 팀을 따로 정하지 않았으므로 엔진은 플레이어를 "중립"으로 봅니다.

이제 감지 결과를 블랙보드에 적습니다.

4. 컴포넌트 패널에서 AIPerception을 고르고, 디테일 패널 아래 이벤트 항목에서 **On Target Perception Updated** 옆 `+`를 누른다.
5. 이벤트의 **Actor**를 `Cast To BP_ThirdPersonCharacter`로 캐스트한다.
6. 이벤트의 **Stimulus** 핀을 우클릭해 **구조체 핀 분할**을 누르고, 나온 핀 중 **Successfully Sensed**를 쓴다.
7. 캐스트 성공 핀에서 `Get Blackboard` 노드를 만들고, 그 **Return Value**에서 `Set Value as Bool`을 꺼내 **Key Name**에 `HasLineOfSight`를 적고 **Bool Value**에 6번 값을 연결한다.
8. 이어서 `Set Value as Object`를 만들어 **Key Name**에 `EnemyActor`를 적고 **Object Value**에 5번 캐스트 결과를 연결한다.

#### 노드 해석

- `On Target Perception Updated`는 매 프레임 실행되지 않고, 무언가가 시야에 **들어오거나 벗어나는 순간**에만 실행됩니다. Tick으로 매번 검사하는 것보다 훨씬 가볍습니다.
- **Actor**는 감지 상태가 바뀐 대상입니다. 레벨의 모든 폰이 감지 대상이므로 다른 적이 시야에 들어와도 이벤트가 옵니다. 그래서 `BP_ThirdPersonCharacter`로 캐스트해 플레이어일 때만 블랙보드를 고칩니다. 부모 클래스인 `MyCharacter`로 캐스트하면 `BP_Enemy`도 통과해서 적끼리 서로 쫓아다닙니다.
- **Successfully Sensed**가 참이면 방금 보이기 시작한 것이고 거짓이면 방금 놓친 것입니다. 이 값을 그대로 `HasLineOfSight`에 넣으므로 Branch로 나눌 필요가 없습니다.
- `Get Blackboard`는 이 컨트롤러가 쓰고 있는 블랙보드 컴포넌트를 돌려줍니다. 26-3의 `Run Behavior Tree`가 블랙보드를 준비했기 때문에 값이 있습니다.
- **Key Name**은 블랙보드의 키 이름과 철자가 같아야 합니다. 대소문자는 가리지 않지만 `HasLineOfSigt`처럼 글자 하나만 빠져도 오류 없이 아무 값도 바뀌지 않습니다. 키를 잘못 적었을 때 가장 찾기 어려운 버그이므로, 값이 안 바뀌면 이름부터 맞춰 봅니다.
- `EnemyActor`는 놓쳤을 때도 지우지 않습니다. 마지막으로 본 대상을 기억해 두면 나중에 "마지막 위치로 확인하러 가기" 같은 행동을 더할 수 있습니다.

플레이한 뒤 적 앞으로 걸어가 26-10의 방법으로 블랙보드 패널을 보면 `HasLineOfSight`가 참으로, `EnemyActor`가 플레이어 캐릭터 이름으로 바뀌면 성공입니다. 아직 트리에 추격 가지가 없으므로 적의 행동은 그대로입니다.

### 26-8 추격 만들기

블랙보드에 "보인다"가 적히니, 이제 트리가 그 값을 보고 순찰보다 추격을 먼저 고르게 만듭니다. 셀렉터는 왼쪽 자식부터 시도하므로, 더 중요한 행동을 왼쪽에 두는 것이 우선순위를 정하는 방법입니다.

1. `BT_Enemy`의 셀렉터 아래, `Patrol` 시퀀스의 **왼쪽**에 시퀀스를 하나 더 만들고 이름을 `Chase Player`로 바꾼다. 노드 오른쪽 위 번호가 `Patrol`보다 작은지 확인한다.
2. `Chase Player` 시퀀스를 우클릭해 **데코레이터 추가 → Blackboard**를 누른다. 시퀀스 위에 **Blackboard Based Condition**이라는 제목의 노드가 붙는다.
3. 이 데코레이터를 선택하고 **블랙보드 키**를 `HasLineOfSight`, **키 쿼리**를 `Is Set`으로 한다.
4. **관찰자 중단**을 `Both`로 바꾼다.
5. `Chase Player` 아래에 `Move To` 태스크를 만들고 **블랙보드 키**를 `EnemyActor`로 고른다.

Bool 키에서 `Is Set`은 "값이 참이다", `Is Not Set`은 "값이 거짓이다"라는 뜻입니다. 셀렉터는 왼쪽부터 시도하므로, 플레이어가 보이면 추격 시퀀스가 실행되고 보이지 않으면 데코레이터에 막혀 `Chase Player`가 실패하고 오른쪽 순찰 시퀀스로 넘어갑니다.

**관찰자 중단**(Observer Aborts)은 데코레이터가 보고 있는 키가 바뀌었을 때 지금 하던 일을 끊을지 정합니다. 데코레이터는 노드에 들어가기 전에 한 번 검사하는데, 이 설정이 있으면 그 뒤에도 키를 계속 지켜봅니다.

| 값 | 조건이 바뀌었을 때 끊는 것 | 이 트리에서 생기는 일 |
|---|---|---|
| `None` | 끊지 않는다 | 순찰 중 플레이어가 보여도 `Wait` 4초까지 다 끝낸 뒤에야 추격한다. 추격 중 놓쳐도 끝까지 쫓아간다 |
| `Self` | 이 노드와 그 아래 | 추격 중 놓치면 바로 추격을 멈춘다. 순찰 중 보였을 때는 순찰이 끝날 때까지 기다린다 |
| `Lower Priority` | 이 노드보다 오른쪽(우선순위가 낮은) 노드 | 순찰 중 보이는 순간 순찰을 끊고 추격한다. 추격 중 놓치면 끝까지 쫓아간다 |
| `Both` | 위 둘 다 | 보이면 바로 추격, 놓치면 바로 순찰로 돌아간다 |

추격과 순찰처럼 "조건이 바뀌면 즉시 바뀌어야 하는" 행동에는 `Both`가 맞습니다.

플레이해서 적 앞으로 걸어가면 적이 하던 순찰을 멈추고 쫓아오고, 시야 밖으로 멀리 달아나면 다시 순찰하면 성공입니다.

#### 서비스 붙여 보기 — 플레이어 바라보기

추격 시퀀스에 `Wait`를 더해 플레이어에게 닿은 뒤 잠시 멈추게 하면, 적이 플레이어 옆에서 엉뚱한 방향을 보고 서 있습니다. `Move To`가 끝나면 몸을 돌려 줄 것이 없기 때문입니다. 추격하는 동안 계속 플레이어를 바라보게 하는 일은 "붙은 노드가 실행되는 동안 계속" 하는 일이므로 서비스가 맞습니다.

6. `Chase Player`의 `Move To` 오른쪽에 `Wait` 태스크를 만들고 **대기 시간**을 `1`로 한다.
7. `Chase Player` 시퀀스를 우클릭해 **서비스 추가 → Default Focus**를 누르고, 서비스의 **블랙보드 키**를 `EnemyActor`로 고른다.
8. `BP_Enemy`를 열어 컴포넌트 패널의 캐릭터 무브먼트 컴포넌트를 고른다. 디테일 패널 검색창에 `Orient`를 쳐서 `Orient Rotation to Movement`를 끄고, `Desired`를 쳐서 `Use Controller Desired Rotation`을 켠다.

`Default Focus`는 컨트롤러가 바라볼 곳(포커스)을 정합니다. 그런데 Chapter 19에서 본 템플릿 캐릭터는 몸이 컨트롤러 회전이 아니라 이동 방향을 따르도록 되어 있어서, 8번 없이는 포커스를 바꿔도 몸이 돌지 않습니다. 8번은 "몸을 컨트롤러가 원하는 방향으로 부드럽게 돌려라"로 바꾸는 설정입니다. `Move To`는 이동하는 동안 이동 방향을 바라보게 하므로 순찰할 때의 모습은 그대로입니다.

적이 플레이어에게 닿은 뒤 1초 동안 플레이어 쪽을 보고 서 있으면 성공입니다.

### 26-9 트리가 실행되는 순서 따라가기

트리를 다 만들었으면, 노드가 실제로 어떤 순서로 실행되는지 한 장면을 처음부터 따라가 봅니다. 트리가 왜 그렇게 움직이는지 머릿속으로 따라갈 수 있어야 버그를 찾을 수 있습니다. 지금 `BT_Enemy`의 모양은 아래와 같습니다. 괄호 안 숫자는 에디터가 보여 주는 실행 순서 번호와 같은 차례입니다.

- Root
  - Selector (1)
    - `Chase Player` 시퀀스 (2) — 데코레이터 Blackboard(`HasLineOfSight` `Is Set`, 관찰자 중단 `Both`), 서비스 Default Focus(`EnemyActor`)
      - `Move To` → `EnemyActor` (3)
      - `Wait` 1초 (4)
    - `Patrol` 시퀀스 (5)
      - `BTT_FindRandomPatrol` 또는 Find Random Patrol (6)
      - `Move To` → `PatrolLocation` (7)
      - `Wait` 4초 (8)

장면: 적이 순찰하는 도중 플레이어가 시야에 들어왔다가, 잠시 뒤 멀리 달아납니다.

| 차례 | 일어난 일 | 실행되는 노드 | 결과 |
|---|---|---|---|
| 1 | 빙의되며 `Run Behavior Tree`가 트리를 시작한다 | Root → Selector | 첫 자식에게 간다 |
| 2 | 데코레이터가 `HasLineOfSight`를 본다. 거짓이다 | `Chase Player`의 데코레이터 | `Chase Player`는 들어가지도 못하고 실패 |
| 3 | 셀렉터가 다음 자식을 시도한다 | `Patrol` 시퀀스 | 첫 자식에게 간다 |
| 4 | 무작위 위치를 골라 `PatrolLocation`에 적는다 | `BTT_FindRandomPatrol` | `Succeeded` |
| 5 | 그 위치로 걸어간다 | `Move To` (7) | `InProgress` |
| 6 | 플레이어가 시야에 들어와 감지 이벤트가 `HasLineOfSight`를 참으로 바꾼다 | 트리 밖 (`BP_EnemyController`) | 블랙보드 값만 바뀐다 |
| 7 | 키를 지켜보던 데코레이터가 조건이 참이 된 것을 알아챈다. `Both`의 `Lower Priority` 몫으로 오른쪽 가지를 끊는다 | `Move To` (7) | `Aborted`, `Patrol` 시퀀스도 끊김 |
| 8 | 셀렉터가 다시 왼쪽부터 시도한다. 이번에는 조건이 참이다 | `Chase Player` → `Move To` (3) | `InProgress`, 서비스가 플레이어를 바라보게 한다 |
| 9 | 플레이어에게 닿는다 | `Move To` (3) → `Wait` (4) | 둘 다 `Succeeded`, 시퀀스 성공 → 셀렉터 성공 |
| 10 | 트리가 끝까지 갔으므로 Root부터 다시 시작한다. 아직 보이므로 다시 추격 | Selector → `Chase Player` | 8~9를 되풀이 |
| 11 | 플레이어가 `Lose Sight Radius` 밖으로 나가 `HasLineOfSight`가 거짓이 된다 | 트리 밖 | 블랙보드 값만 바뀐다 |
| 12 | 데코레이터가 조건이 거짓이 된 것을 알아챈다. `Both`의 `Self` 몫으로 자기 아래를 끊는다 | `Move To` (3) 또는 `Wait` (4) | `Aborted`, `Chase Player` 실패 |
| 13 | 셀렉터가 다음 자식으로 간다 | `Patrol` 시퀀스 | 4번부터 다시. 새 순찰 위치를 고른다 |

이 표에서 기억할 점이 세 가지입니다.

- 트리는 한 번 실행하고 끝나지 않습니다. Root까지 결과가 올라가면 다시 Root부터 시작하므로, 셀렉터는 매번 왼쪽부터 다시 묻습니다.
- 블랙보드 값을 바꾸는 쪽(감지 이벤트)과 값을 읽는 쪽(데코레이터)이 서로를 모릅니다. 감지 코드는 트리에 어떤 가지가 있는지 몰라도 되고, 나중에 "소리를 들으면 확인하러 간다"를 더해도 감지 코드를 고칠 필요가 없습니다.
- 7번과 12번은 관찰자 중단 덕분에 생깁니다. `None`이었다면 7번이 없으므로 적은 순찰 위치까지 걸어가 4초를 다 쉰 뒤(8번 노드가 끝난 뒤)에야 셀렉터로 돌아와 추격을 시작합니다. 플레이어가 코앞에 있는데 몇 초 동안 모른 척하는 것처럼 보입니다.

### 26-10 실행 중인 트리 확인하기

적이 기대한 대로 움직이지 않을 때 코드를 먼저 의심하기보다, 트리가 지금 어느 노드를 실행하고 있고 블랙보드에 무엇이 적혀 있는지부터 봅니다. 26-9의 표 중 어느 차례에서 멈췄는지 알면 원인이 거의 정해집니다.

1. 플레이를 시작한 뒤 `Shift + F1`로 마우스를 풀고 `BT_Enemy` 에디터 창을 연다.
2. 적이 여러 마리면 툴바의 디버그 대상 목록에서 살펴볼 적을 고른다. 목록에는 적의 이름이 아니라 `AIController_0`처럼 컨트롤러 이름이 나온다.
3. 지금 실행 중인 노드가 강조되고, 선을 따라 흐름이 표시되는 것을 본다.
4. **블랙보드** 패널에서 키의 현재 값을 본다.

![시뮬레이션 중 Patrol의 Move To가 노란색으로 강조되고 블랙보드 패널에 PatrolLocation 값이 보이는 비헤이비어 트리 창: 1 강조된 실행 중 태스크, 2 툴바의 디버그 대상 목록, 3 블랙보드 패널의 키 값](./img/26-bt-debug-active-node.png)

게임 화면 위에서 바로 보고 싶다면 플레이 중 `'`(작은따옴표) 키로 **게임플레이 디버거**(Gameplay Debugger)를 켭니다. 화면 가운데에 가까운 AI를 골라 그 AI의 트리 상태와 블랙보드 값을 화면에 겹쳐 보여 줍니다. 트리 창과 게임 화면을 번갈아 보기 번거로울 때 씁니다.

자주 만나는 문제와 확인할 곳입니다.

| 증상 | 확인할 곳 |
|---|---|
| 트리 창에 아무 노드도 강조되지 않는다 | `BP_Enemy`의 AI 컨트롤러 클래스(26-2), `Run Behavior Tree`의 **BTAsset**(26-3) |
| `BTT_FindRandomPatrol`만 계속 강조된다 | 태스크 끝의 `Finish Execute` 연결 |
| `Move To`가 깜빡이기만 하고 적이 서 있다 | `PatrolLocation` 값이 적히는지, 내비 메시 바운드 볼륨이 바닥을 덮는지(`P`로 확인) |
| 추격 시퀀스로 들어가지 않는다 | 블랙보드의 `HasLineOfSight` 값, 감지 이벤트의 캐스트 대상과 **Key Name** 철자, **소속별 탐지** 체크 |
| 적끼리 서로 쫓아다닌다 | 감지 이벤트에서 `MyCharacter`가 아니라 `BP_ThirdPersonCharacter`로 캐스트했는지 |
| 플레이어가 보여도 몇 초 뒤에야 쫓아온다 | 데코레이터의 **관찰자 중단**이 `None`이나 `Self`인지 |
| 닿은 뒤 엉뚱한 방향을 본다 | Default Focus 서비스의 키, 캐릭터 무브먼트의 회전 설정(26-8) |

### 26-11 따라하기 — 추격하고 순찰하는 적

1. `BP_ThirdPersonCharacter`를 복제해 `BP_Enemy`를 만들고, `AIController`를 부모로 `BP_EnemyController`를 만든다.
2. `BP_Enemy`의 **AI 컨트롤러 클래스**를 `BP_EnemyController`로, **AI 자동 빙의**를 `Placed in World or Spawned`로 하고 레벨에 놓는다.
3. `BB_Enemy`에 `EnemyActor`(Object, Actor), `HasLineOfSight`(Bool), `PatrolLocation`(Vector) 키를 만든다.
4. `BT_Enemy`의 블랙보드 에셋을 `BB_Enemy`로 하고, `BP_EnemyController`의 `Event On Possess`에서 `Run Behavior Tree`로 실행한다.
5. **새 태스크**로 `BTT_FindRandomPatrol`을 만든다. `Get Random Reachable Point In Radius`의 결과를 `PatrolLocationKey`에 적고 `Finish Execute`로 끝낸다.
6. Root → Selector → `Patrol` 시퀀스(`BTT_FindRandomPatrol`, `Move To` `PatrolLocation`, `Wait` 4초)를 만든다.
7. 내비 메시 바운드 볼륨으로 바닥을 덮고 `P`로 확인한 뒤, 적이 돌아다니고 쉬기를 반복하는지 본다.
8. `Practice.Build.cs`에 `AIModule`, `GameplayTasks`, `NavigationSystem`을 추가하고 `UBTTask_FindRandomPatrol`을 만들어 빌드한다. 트리의 순찰 태스크를 **Find Random Patrol**로 바꿔 똑같이 동작하는지 본다.
9. `BP_EnemyController`에 AIPerception과 AI 시야 환경설정을 추가하고, **소속별 탐지**를 셋 다 체크한다.
10. `On Target Perception Updated`에서 `BP_ThirdPersonCharacter`로 캐스트하고 `HasLineOfSight`와 `EnemyActor`를 적는다. 블랙보드 패널에서 값이 바뀌는지 본다.
11. `Patrol` 왼쪽에 `Chase Player` 시퀀스를 만들고 Blackboard 데코레이터(`HasLineOfSight`, `Is Set`, 관찰자 중단 `Both`)를 붙인다. 아래에 `Move To` `EnemyActor`와 `Wait` 1초를 둔다.
12. `Chase Player`에 Default Focus 서비스(`EnemyActor`)를 붙이고, `BP_Enemy`의 `Orient Rotation to Movement`를 끄고 `Use Controller Desired Rotation`을 켠다.
13. 플레이 중 트리 창을 열어 26-9의 표처럼 순찰 → 추격 → 순찰로 노드 강조가 옮겨 가는지 확인한다.
14. 데코레이터의 관찰자 중단을 `None`으로 바꿔 추격이 늦게 시작되는 것을 확인한 뒤 `Both`로 되돌린다.

![플레이어를 발견한 적 세 마리가 경사로를 따라 쫓아오는 플레이 화면: 1 플레이어 캐릭터, 2 추격하는 적](./img/26-enemies-chase-result.png)

지금은 적이 내비 메시 위 아무 곳이나 다니지만, 실제 레벨에는 문, 계단, 물웅덩이처럼 지나가는 방식이 다른 곳이 있습니다. Chapter 27에서 내비 메시가 어떻게 만들어지는지, 일부 구역을 피하거나 뛰어넘게 하는 방법을 다룹니다.

## 연습문제

### 1. 멈춰 버린 순찰

친구가 만든 적이 레벨에 놓인 채 꼼짝하지 않습니다. 플레이 중 트리 창을 보니 `BTT_FindRandomPatrol` 노드만 계속 강조되어 있고, 블랙보드의 `PatrolLocation`에는 값이 제대로 적혀 있습니다. 태스크 블루프린트에서 무엇이 빠졌는지와 이유를 쓰세요.

<details>
<summary>정답</summary>

`Finish Execute` 노드가 빠졌습니다(또는 실행 선이 그 노드까지 이어지지 않았습니다). 블루프린트 태스크는 `Finish Execute`를 불러야 끝났다고 알리므로, 없으면 태스크가 계속 `InProgress`로 남아 시퀀스가 다음 노드인 `Move To`로 넘어가지 못합니다. 값이 적혀 있으니 `Set Blackboard Value as Vector`까지는 실행된 것입니다.

</details>

### 2. 자리를 바꾼 추격 가지

셀렉터 아래에서 `Chase Player`를 `Patrol`의 **오른쪽**으로 옮겼습니다. 다른 설정은 그대로입니다. 플레이어가 적 앞에 서 있으면 어떻게 되는지, 결과와 이유를 쓰세요.

<details>
<summary>정답</summary>

적은 플레이어를 쫓지 않고 순찰만 계속합니다. 셀렉터는 왼쪽부터 시도해 하나가 성공하면 멈추는데, 이제 `Patrol`이 먼저 실행되고 거의 항상 성공하므로 `Chase Player` 차례가 오지 않습니다. 관찰자 중단 `Both`의 `Lower Priority`는 자기보다 오른쪽 노드만 끊으므로 왼쪽에 있는 `Patrol`을 끊지도 못합니다.

</details>

### 3. 늦게 반응하는 적

데코레이터의 **관찰자 중단**을 `Self`로 바꿨습니다. 순찰하러 걸어가던 적의 앞에 플레이어가 나타나면 언제 추격을 시작하는지 쓰고, 26-9의 표에서 어느 차례가 없어지는지 쓰세요.

<details>
<summary>정답</summary>

순찰 위치에 도착해 `Wait` 4초까지 다 끝내고 `Patrol` 시퀀스가 성공한 뒤, 트리가 Root부터 다시 시작할 때 추격을 시작합니다. `Self`는 자기 아래만 끊고 오른쪽(낮은 우선순위) 가지는 끊지 않으므로, 표의 7번 차례(순찰 `Move To`를 끊는 것)가 없어집니다. 추격 중 놓쳤을 때 멈추는 12번은 그대로 일어납니다.

</details>

### 4. 서로 쫓는 적들

적 `BP_Enemy`를 두 마리 놓았더니, 플레이어가 멀리 있는데도 두 적이 서로를 향해 달려갑니다. 감지 이벤트에서 무엇을 잘못 바꿨을 가능성이 큰지와 이유를 쓰세요.

<details>
<summary>정답</summary>

`On Target Perception Updated`의 **Actor**를 `BP_ThirdPersonCharacter`가 아니라 부모 클래스 `MyCharacter`로 캐스트했을 가능성이 큽니다. `BP_Enemy`도 `MyCharacter`의 자식이므로 캐스트가 성공하고, 다른 적이 보이면 `HasLineOfSight`가 참이 되고 `EnemyActor`에 그 적이 적힙니다. 플레이어 블루프린트 클래스로 캐스트해 플레이어만 통과시켜야 합니다.

</details>

### 5. 필터를 뺀 C++ 태스크

`UBTTask_FindRandomPatrol` 생성자에서 `BlackboardKey.AddVectorFilter(...)` 줄을 지우고 빌드했습니다. 트리에서 이 노드의 **Blackboard Key** 목록이 어떻게 달라지는지, 그리고 실수로 `HasLineOfSight`를 고르면 적이 어떻게 되는지 쓰세요.

<details>
<summary>정답</summary>

목록에 Vector 키만이 아니라 `EnemyActor`, `HasLineOfSight`, `SelfActor`처럼 모든 타입의 키가 나옵니다. `HasLineOfSight`를 고르면 Bool 키에 벡터를 넣으려 하므로 `SetValueAsVector`가 값을 저장하지 못하고, `PatrolLocation`이 비어 있어 다음 `Move To`가 갈 곳이 없어 실패합니다. 적은 순찰하지 못하고 제자리에 서 있습니다. 필터는 이런 실수를 트리 편집 단계에서 막아 줍니다.

</details>

---

[<< 이전 문서](./25-umg-widget-ui.md) / [다음 문서 >>](./27-navigation.md)

[상위 문서로 돌아가기](./README.md)
