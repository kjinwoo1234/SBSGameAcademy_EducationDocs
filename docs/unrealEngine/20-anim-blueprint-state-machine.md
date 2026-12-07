# Chapter 20 애니메이션 블루프린트와 스테이트 머신

> 이 장은 Chapter 19를 마친 뒤 합니다. Chapter 19의 3인칭 템플릿 캐릭터(`AMyCharacter`, 블루프린트 `BP_ThirdPersonCharacter`)와 캐릭터 무브먼트 설정(`MaxWalkSpeed` = `500`)을 씁니다.

## 학습 목표

- 애님 인스턴스와 애님 그래프의 역할을 구분할 수 있다.
- 애니메이션 블루프린트를 만들어 캐릭터 메시에 적용할 수 있다.
- 스테이트 머신과 트랜지션 룰로 멈춤·이동·점프 동작을 전환할 수 있다.
- 블렌드 스페이스로 속도에 따라 멈춤·걷기·달리기 동작을 섞을 수 있다.
- C++ 애님 인스턴스에서 매 프레임 변수를 계산해 애님 그래프에 넘길 수 있다.

## 본문

### 20-1 애니메이션 블루프린트가 하는 일

Chapter 19의 템플릿 캐릭터는 서 있으면 숨 쉬는 동작을, 움직이면 달리는 동작을, 점프하면 공중 동작을 보여 줍니다. 이 동작들은 저절로 바뀌는 것이 아닙니다. 누군가 캐릭터의 상태를 매 프레임 확인하고 "지금은 이 동작"이라고 골라 줘야 합니다. 캐릭터 클래스의 `Tick`에서 `if`문으로 고르게 할 수도 있지만, 동작이 열 개, 스무 개로 늘어나면 코드가 감당하기 어려워지고 동작 사이를 부드럽게 섞는 일도 직접 해야 합니다.

동작 하나를 담은 에셋을 **애니메이션 시퀀스**(Animation Sequence)라고 합니다. 언리얼은 "지금 어떤 시퀀스를 어떻게 섞어 재생할지"를 전담하는 블루프린트를 따로 둡니다. 이것이 **애니메이션 블루프린트**(Animation Blueprint)입니다. 두 부분으로 이루어져 있습니다.

| 부분 | 역할 | 만드는 방법 | 비유 |
|---|---|---|---|
| **애님 인스턴스**(Anim Instance) | 캐릭터의 정보를 읽어 변수에 담아 둔다 | 블루프린트의 이벤트 그래프 또는 C++ | 계기판 — 속도, 공중 여부를 읽어 둔다 |
| **애님 그래프**(Anim Graph) | 변수 값에 따라 어떤 동작을 낼지 설계한다 | 블루프린트로만 | 운전사 — 계기판을 보고 동작을 고른다 |

애님 인스턴스가 "지금 속도가 얼마다"라는 정보를 준비하면, 애님 그래프가 그 정보를 보고 "그러면 달리기 동작"이라고 정하는 구조입니다. 이벤트 그래프는 Chapter 08에서 쓴 액터 블루프린트의 이벤트 그래프와 같은 방식으로 실행 핀을 따라 흐릅니다. 애님 그래프는 실행 핀이 없고, 왼쪽에서 오른쪽으로 **포즈**(Pose, 한 순간의 뼈 자세)가 흘러가 마지막 노드에서 캐릭터에 적용됩니다.

캐릭터처럼 뼈대가 있어서 동작을 재생할 수 있는 모형을 **스켈레탈 메시**(Skeletal Mesh)라고 하고, 그 뼈대 구조를 담은 에셋을 **스켈레톤**(Skeleton)이라고 합니다. 애니메이션 시퀀스와 애니메이션 블루프린트는 특정 스켈레톤에 맞춰 만들어집니다. 스켈레톤이 다르면 시퀀스를 그대로 쓸 수 없는데, 이 문제는 Chapter 21에서 리타기팅으로 풉니다.

| 에셋 | 접두사 | 예 |
|---|---|---|
| 스켈레탈 메시 | `SK_` | `SKM_Manny` (템플릿은 `SKM_`을 쓴다) |
| 스켈레톤 | `SK_` | `SK_Mannequin` |
| 애니메이션 시퀀스 | 템플릿은 `MM_`(남성 마네킹) | `MM_Idle`, `MM_Run_Fwd` |
| 애니메이션 블루프린트 | `ABP_` | `ABP_MyAnim` |
| 블렌드 스페이스 | `BS_` | `BS_IdleWalkRun` |

### 20-2 애님 인스턴스 클래스와 블루프린트 만들기

애니메이션 블루프린트는 그냥 만들어도 되지만, 이 과정은 Part 04부터 C++로 게임을 만듭니다. Chapter 22에서는 공격 몽타주를 재생하는 함수를, 20-12에서는 매 프레임 속도를 계산하는 코드를 C++ 애님 인스턴스에 넣습니다. Chapter 19에서 `BP_ThirdPersonCharacter`의 부모가 C++ 캐릭터였던 것처럼, 애니메이션 블루프린트도 부모를 C++ 클래스로 두면 블루프린트와 C++이 같은 변수를 함께 쓸 수 있습니다. 그래서 부모가 될 C++ 클래스를 먼저 만듭니다.

1. **툴 → 새로운 C++ 클래스**에서 **모든 클래스** 탭을 눌러 `AnimInstance`를 찾아 부모로 고른다.
2. 이름을 `MyAnimInstance`로 짓고 **클래스 생성**을 누른다.
3. 에디터를 닫고 Visual Studio에서 빌드한 뒤 다시 연다. 새 C++ 클래스를 추가했으므로 Chapter 15에서 권장한 대로 라이브 코딩이 아니라 에디터를 끄고 빌드한다.

C++ 클래스 이름은 `UMyAnimInstance`로 만들어집니다. 에디터와 블루프린트에서는 앞의 `U`를 뺀 `MyAnimInstance`로 보입니다.

애니메이션 블루프린트를 만듭니다.

4. 콘텐츠 브라우저의 빈 곳을 우클릭해 **애니메이션 → 애니메이션 블루프린트**를 누른다.
5. 스켈레톤 선택 창에서 템플릿 캐릭터의 스켈레톤 `SK_Mannequin`을 고른다. 부모 클래스를 고르는 칸이 함께 보이면 `MyAnimInstance`를 고른다.
6. 이름을 `ABP_MyAnim`으로 짓고 연다.
7. 에디터 오른쪽 위의 **부모 클래스**가 `My Anim Instance`인지 확인한다. 에디터는 클래스 이름을 단어마다 띄워 보여 준다. `Anim Instance`로 되어 있으면 위쪽 **클래스 세팅**을 누르고 디테일 패널의 **부모 클래스**를 `MyAnimInstance`로 바꾼다.

![애니메이션 블루프린트 에디터: 왼쪽 위 프리뷰, 왼쪽 아래 내 블루프린트, 가운데 AnimGraph 탭의 Output Pose 노드, 오른쪽 위 디테일, 오른쪽 아래 에셋 브라우저](./img/20-anim-blueprint-editor.png)

애니메이션 블루프린트 에디터는 Chapter 08의 블루프린트 에디터에 프리뷰와 에셋 브라우저가 더해진 모양입니다.

| 구역 | 위치(기본 배치) | 하는 일 |
|---|---|---|
| 프리뷰 뷰포트 | 왼쪽 위 | 컴파일한 결과를 캐릭터가 바로 재생해 보여 준다 |
| 내 블루프린트 | 왼쪽 아래 | 그래프 목록과 변수를 관리한다 |
| 그래프 | 가운데 | **AnimGraph** 탭과 **이벤트 그래프** 탭을 오간다 |
| 디테일 | 오른쪽 위 | 선택한 노드의 설정 |
| 애님 프리뷰 에디터 / 에셋 브라우저 | 오른쪽 아래 | 프리뷰에서 변수 값을 임시로 바꿔 본다 / 이 스켈레톤으로 재생할 수 있는 애니메이션 목록 |

부모 클래스가 `My Anim Instance`로 보이면 성공입니다. 목록에 `MyAnimInstance`가 없다면 빌드가 끝나기 전에 에디터를 열었거나 빌드가 실패한 것입니다. 에디터를 닫고 Visual Studio의 출력 창에서 오류를 확인한 뒤 다시 빌드합니다.

### 20-3 애니메이션 하나 재생하기

새로 만든 애니메이션 블루프린트는 아무 동작도 재생하지 않습니다. 스테이트 머신으로 넘어가기 전에, 동작 하나를 재생해 캐릭터에 붙기까지의 길이 제대로 이어지는지부터 확인합니다. 길이 한 번 확인되면 이후에 동작이 안 나올 때 애님 그래프 안쪽만 의심하면 됩니다.

애니메이션 블루프린트 에디터의 **AnimGraph** 탭에는 **Output Pose** 노드가 하나 있습니다. 이 노드의 **Result** 핀에 연결된 포즈가 최종적으로 캐릭터에 적용됩니다.

1. 에디터 오른쪽 아래 **에셋 브라우저**에서 앞으로 달리는 시퀀스를 찾는다. 5.8 템플릿에서는 `MF_Unarmed_Jog_Fwd`이고, 엔진 버전에 따라 `MM_Run_Fwd` 등으로 이름이 다르다.
2. 시퀀스를 애님 그래프로 끌어다 놓는다.
3. 생긴 노드의 출력 핀을 `Output Pose`의 `Result`에 연결한다.
4. 컴파일한다. 왼쪽 프리뷰의 캐릭터가 달린다.

#### 노드 해석

- 끌어다 놓은 노드는 시퀀스 이름 아래에 **Sequence Player**라고 적힌 **시퀀스 플레이어** 노드입니다. 시퀀스를 시간에 따라 재생해 매 프레임 포즈 하나를 내보냅니다.
- 노드 사이를 잇는 사람 모양 핀은 실행 순서가 아니라 포즈가 흐르는 길입니다. 이벤트 그래프의 흰 실행 핀과 다릅니다.
- `Output Pose`에 아무것도 연결하지 않으면 캐릭터는 팔을 벌린 기본 자세(T 포즈 또는 A 포즈)로 굳습니다. 동작이 안 나올 때 가장 먼저 볼 곳입니다.

캐릭터에 적용합니다.

5. `BP_ThirdPersonCharacter`를 열고 컴포넌트 탭에서 **메시**를 선택한다.
6. 디테일 패널의 **애니메이션 → 애니메이션 모드**가 **Use Animation Blueprint**인지 확인한다.
7. 같은 항목의 **애님 클래스**를 `ABP_MyAnim`으로 바꾼다. 템플릿이 만든 애니메이션 블루프린트가 지정되어 있었다면 그 자리를 바꾸는 것이다.
8. 컴파일하고 저장한 뒤 플레이한다.

캐릭터가 가만히 있어도 달리는 동작을 하다가 한 번 재생이 끝나면 멈춥니다. 애님 그래프에서 시퀀스 노드를 선택하고 디테일 패널의 **애니메이션 루프**에 체크하면 계속 반복됩니다. 플레이했을 때 제자리에서 달리는 동작이 반복되면 성공입니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 에셋 브라우저에 원하는 시퀀스가 없다 | 시퀀스의 스켈레톤이 `ABP_MyAnim`의 스켈레톤과 다르다 | 같은 스켈레톤용 시퀀스를 쓰거나 Chapter 21의 리타기팅으로 변환한다 |
| 프리뷰에서는 달리는데 플레이하면 그대로다 | 메시의 애님 클래스를 바꾸지 않았거나 `BP_ThirdPersonCharacter`를 저장하지 않았다 | 5~8번을 다시 확인한다 |
| 한 번 달리고 멈춘다 | 시퀀스 노드의 애니메이션 루프가 꺼져 있다 | 노드를 선택하고 애니메이션 루프에 체크한다 |

### 20-4 스테이트 머신

가만히 있을 때는 서 있는 동작을, 움직일 때는 달리는 동작을 보여 줘야 합니다. 이것을 `if`문으로 쓰면 "멈춰 있으면 Idle, 아니면 Run"으로 간단하지만, 점프·착지·공격이 끼어들면 "점프 중이 아니고 착지 중도 아니고 움직이면 Run" 같은 조건이 끝없이 길어집니다.

캐릭터가 처할 수 있는 상황을 칸으로 나눠 놓고, 칸 사이에 "이 조건이면 넘어간다"는 화살표를 그리는 도구가 **스테이트 머신**(State Machine)입니다. 지금 칸에서 나가는 화살표만 검사하면 되므로 조건이 짧게 유지됩니다. 신호등이 빨강에서 초록으로, 초록에서 노랑으로만 바뀌고 빨강에서 노랑으로 바로 가지 않는 것과 같습니다.

| 용어 | 영문 | 의미 |
|---|---|---|
| 스테이트 | State | 상황 하나. 스테이트마다 내보낼 포즈가 정해져 있다 |
| 엔트리 | Entry | 스테이트 머신이 처음 시작하는 지점. 화살표 하나로 첫 스테이트를 가리킨다 |
| 트랜지션 | Transition | 한 스테이트에서 다른 스테이트로 넘어가는 화살표. 방향이 있다 |
| 트랜지션 룰 | Transition Rule | 화살표를 넘어가도 되는 조건. 참이면 넘어간다 |

만드는 순서입니다.

1. 애님 그래프에서 기존 시퀀스 노드를 지운다.
2. 우클릭해 **스테이트 머신**을 검색하고 **스테이트 머신 추가**를 고른다. `New State Machine`이라는 노드가 생긴다.
3. 스테이트 머신 노드를 `Output Pose`의 `Result`에 연결한다.
4. 스테이트 머신 노드를 더블클릭해 안으로 들어간다.
5. `엔트리`에서 선을 끌어 빈 곳에 놓고 **스테이트 추가**를 고른다. 이름을 `Idle`로 짓는다.
6. `Idle`의 테두리에서 선을 끌어 스테이트를 하나 더 만들고 이름을 `Run`으로 짓는다.
7. `Run`의 테두리에서 `Idle`로 선을 끌어 반대 방향 화살표도 만든다.
8. `Idle`을 더블클릭해 들어가서 멈춤 시퀀스를 `Output Animation Pose`에 연결하고 애니메이션 루프에 체크한다. 5.8 템플릿의 멈춤 시퀀스는 `MM_Idle`이다.
9. `Run`에도 같은 방법으로 달리기 시퀀스를 연결하고 애니메이션 루프에 체크한다.

![스테이트 머신 그래프: 엔트리에서 Idle로, Idle과 Run 사이의 양방향 화살표, 아래 컴파일러 결과 창의 경고 두 줄](./img/20-state-machine-idle-run.png)

#### 노드 해석

- 스테이트 머신 노드는 안에 그래프를 품은 상자입니다. 바깥 애님 그래프에서는 포즈 하나를 내보내는 노드로 보이고, 더블클릭하면 스테이트와 화살표가 있는 안쪽 그래프가 열립니다. 이름은 노드를 선택하고 F2를 눌러 `MainStates`처럼 바꿀 수 있습니다.
- 스테이트 안에도 그래프가 하나씩 있고, 끝에 `Output Animation Pose` 노드가 있습니다. 애님 그래프의 `Output Pose`와 같은 역할을 스테이트 하나 안에서 합니다.
- `엔트리`에서 나가는 화살표는 조건이 없습니다. 스테이트 머신이 처음 켜질 때 무조건 그 스테이트에서 시작합니다. 그래서 가장 자주 머무는 `Idle`을 첫 스테이트로 둡니다.
- 7번에서 반대 방향 화살표를 그리지 않으면 `Run`에 들어간 뒤 다시는 `Idle`로 돌아오지 못합니다. 화살표는 한쪽 방향만 뜻합니다.

컴파일하면 프리뷰에서 `Idle` 스테이트가 강조되어 보입니다. 스테이트 머신은 엔트리에서 시작해 지금 스테이트를 정하고, 그 스테이트 안에 연결된 포즈를 애님 그래프로 내보냅니다. 아직 트랜지션 룰이 비어 있어서 `Run`으로 넘어가지 못합니다. 아래 **컴파일러 결과** 창에 `Idle -> Run will never be taken`, 곧 "이 트랜지션은 절대 넘어가지 않는다"는 경고가 나오는 것도 룰이 비어 있기 때문입니다.

### 20-5 캐릭터 무브먼트 가져오기

트랜지션 룰에서 캐릭터가 움직이는지 확인하려면 캐릭터의 속도를 알아야 합니다. 그런데 애니메이션 블루프린트는 캐릭터가 아니라 캐릭터의 메시 컴포넌트에 붙어서 돌아갑니다. 캐릭터의 변수를 바로 읽을 수 없으므로, 먼저 "나를 쓰고 있는 캐릭터가 누구인지" 찾아야 합니다. 속도는 Chapter 19에서 본 캐릭터 무브먼트 컴포넌트가 가지고 있으므로, 시작할 때 이 컴포넌트를 한 번 찾아 변수에 담아 둡니다.

애니메이션 블루프린트의 **이벤트 그래프** 탭으로 갑니다.

1. 내 블루프린트 탭에서 변수를 추가하고 이름을 `MovementComponent`로 짓는다. 변수 타입은 **캐릭터 무브먼트 컴포넌트**의 **오브젝트 레퍼런스**로 한다.
2. 그래프에서 우클릭해 **Event BlueprintInitializeAnimation** 이벤트를 만든다.
3. `Get Owning Actor` 노드를 만든다.
4. 그 출력을 `Cast To Character` 노드에 연결하고, 이벤트의 실행 핀도 연결한다.
5. 캐스트 노드의 **As캐릭터** 핀에서 `Character Movement`를 꺼낸다.
6. `Set MovementComponent` 노드에 연결한다.

![애니메이션 블루프린트 이벤트 그래프: Event BlueprintInitializeAnimation에서 Cast To Character와 SET으로 실행이 이어지고, Get Owning Actor가 캐스트의 Object로, As캐릭터에서 꺼낸 Character Movement가 SET의 Movement Component로 들어간다](./img/20-anim-event-graph-movement.png)

#### 노드 해석

| 노드 | 역할 |
|---|---|
| Event BlueprintInitializeAnimation | 애님 인스턴스가 만들어질 때 한 번 실행된다 |
| Get Owning Actor | 이 애니메이션 블루프린트를 쓰고 있는 액터를 가져온다 |
| Cast To Character | 그 액터가 캐릭터인지 확인하고 캐릭터로 바꿔 다룬다 |
| Character Movement | 캐릭터가 가진 캐릭터 무브먼트 컴포넌트를 꺼낸다 |
| Set MovementComponent | 꺼낸 컴포넌트를 변수에 담아 두고 나중에 다시 쓴다 |

- 찾는 일을 Initialize에서 한 번만 하는 이유는 캐릭터와 컴포넌트가 게임 도중에 바뀌지 않기 때문입니다. 매 프레임 캐스트하면 같은 답을 계속 다시 구하는 셈입니다.
- 캐스트는 Chapter 10에서 오버랩한 액터가 `BP_Patrol`인지 확인할 때 쓴 노드와 같습니다. 여기서는 바꿀 타입이 모든 캐릭터의 부모인 `Character`라서 `BP_ThirdPersonCharacter`든 다른 캐릭터든 모두 통과합니다. 특정 캐릭터 블루프린트로 캐스트하면 그 캐릭터 말고는 이 애니메이션 블루프린트를 쓸 수 없게 됩니다.
- 애니메이션 블루프린트 에디터의 프리뷰 캐릭터는 진짜 캐릭터가 아니라 미리보기용 액터라서 캐스트가 실패합니다. 그래서 프리뷰에서는 `MovementComponent`가 비어 있습니다. 비어 있는 변수를 읽으면 생기는 문제는 20-9에서 막습니다.

애니메이션 블루프린트의 이벤트는 엔진이 정해진 때에 불러 주는 함수입니다. C++에서 가상 함수를 재정의하는 것과 같습니다. 매 프레임 실행되는 **Event BlueprintUpdateAnimation**도 있으며, 매 프레임 바뀌는 값을 변수에 담을 때 씁니다. 액터 블루프린트의 `Event BeginPlay`와 `Event Tick`에 해당한다고 보면 됩니다.

| 애니메이션 블루프린트 이벤트 | 액터 블루프린트에서 비슷한 것 | C++ 가상 함수 |
|---|---|---|
| Event BlueprintInitializeAnimation | Event BeginPlay | `NativeInitializeAnimation` |
| Event BlueprintUpdateAnimation | Event Tick | `NativeUpdateAnimation` |

### 20-6 트랜지션 룰

화살표는 그려 두었지만 언제 넘어갈지 정하지 않았습니다. 트랜지션 룰은 화살표마다 하나씩 붙어 있는 작은 그래프로, 매 프레임 지금 스테이트에서 나가는 화살표의 룰만 검사해 참이 나온 쪽으로 넘어갑니다. 이제 조건을 채웁니다.

1. 스테이트 머신으로 돌아가 `Idle`에서 `Run`으로 가는 화살표의 동그란 아이콘을 더블클릭한다.
2. 안에 `Result` 노드가 하나 있다. **Can Enter Transition** 핀에 참이 전달되면 넘어간다.
3. `Get MovementComponent`를 만들고 그 핀에서 `Velocity`를 꺼낸다.
4. `Velocity`를 `Vector Is Nearly Zero` 노드에 연결한다.
5. 그 결과를 `NOT Boolean` 노드에 연결하고 `Result`에 연결한다.

**Velocity**는 캐릭터가 지금 움직이는 방향과 빠르기를 담은 벡터입니다. **Is Nearly Zero**는 벡터의 크기가 거의 `0`이면 참을 돌려줍니다. 정확히 `0`인지 비교하지 않고 **Tolerance**에 적힌 오차 범위 안이면 `0`으로 봅니다.

멈춰 있으면 참, 움직이면 거짓이 나오는데, `Run`으로 넘어가는 조건은 "움직일 때"이므로 **NOT** 노드로 뒤집습니다. NOT은 C++의 `!`와 같습니다.

6. `Run`에서 `Idle`로 가는 화살표에는 같은 노드를 만들되 NOT 없이 `Is Nearly Zero`를 바로 `Result`에 연결한다.

![1 Movement Component 변수, 2 Velocity, 3 Vector Is Nearly Zero, 4 NOT, 5 Result의 Can Enter Transition 핀](./img/20-transition-rule-is-moving.png)

#### 노드 해석

- `Get MovementComponent`는 20-5에서 담아 둔 변수를 읽기만 합니다. 트랜지션 룰 안에서는 변수를 바꾸는 `Set` 노드를 쓸 수 없습니다. 룰은 "넘어가도 되는가"를 묻는 곳이지 값을 고치는 곳이 아니기 때문입니다.
- `Is Nearly Zero`의 **Tolerance** 기본값은 아주 작은 수입니다. 스틱을 살짝 밀어 아주 천천히 움직여도 `Run`으로 넘어갑니다. 이 문제는 20-9에서 속도 기준값으로 바꿔 풉니다.
- 두 화살표의 조건이 서로 정반대라서 어느 순간에도 둘 중 하나만 참입니다. 두 조건이 동시에 참이 될 수 있으면 매 프레임 `Idle`과 `Run`을 오가며 동작이 떨립니다.

| 화살표 | 넘어가는 조건 | 노드 구성 |
|---|---|---|
| `Idle` → `Run` | 움직이고 있다 | `Velocity` → `Is Nearly Zero` → `NOT` → `Result` |
| `Run` → `Idle` | 멈춰 있다 | `Velocity` → `Is Nearly Zero` → `Result` |

컴파일하고 플레이합니다. 가만히 있으면 서 있는 동작, 움직이면 달리는 동작이 재생되면 성공입니다. 동작이 바뀔 때 툭 끊기지 않고 부드럽게 넘어가는 것은 화살표마다 섞는 시간이 있기 때문입니다. 화살표를 선택하면 디테일 패널의 **블렌드 세팅**에서 **경과시간**(Duration)을 볼 수 있고, 기본값은 `0.2`초입니다. `0`으로 바꾸면 동작이 순간적으로 바뀝니다.

프리뷰에서 직접 확인하고 싶다면 오른쪽 아래 **애님 프리뷰 에디터** 탭을 씁니다. 다만 지금은 `MovementComponent`가 프리뷰에서 비어 있어(20-5) 값을 바꿔 볼 수 없습니다. 20-9에서 참·거짓 변수를 만든 뒤에는 그 탭에서 체크박스를 눌러 스테이트가 바뀌는 것을 볼 수 있습니다.

### 20-7 컨듀잇

스테이트가 `Idle`과 `Run`뿐일 때는 화살표를 더블클릭해 조건을 확인하면 됩니다. 스테이트가 늘어나면 어떤 화살표가 무슨 조건인지 하나씩 열어 봐야 알 수 있어 번거로워집니다.

**컨듀잇**(Conduit)은 조건에 이름을 붙여 그래프 위에 보이게 놓는 노드입니다. 안쪽은 트랜지션 룰과 똑같이 생겼습니다. 스테이트와 달리 포즈를 내보내지 않으므로 스테이트 머신이 컨듀잇에 머무는 일은 없고, 지나가는 길목 역할만 합니다. 여러 스테이트가 같은 조건으로 한곳에 모일 때 특히 쓸모가 있습니다.

1. 스테이트 머신 그래프에서 우클릭해 **컨듀잇 추가**를 누르고 이름을 `IsMoving`으로 짓는다.
2. 컨듀잇을 더블클릭해 들어가 20-6의 움직임 조건을 `Result`에 연결한다.
3. `Idle`에서 `IsMoving`으로, `IsMoving`에서 `Run`으로 화살표를 잇는다.
4. `IsMoving`으로 들어가고 나가는 화살표의 트랜지션 룰은 `Result`의 체크박스에 체크해 항상 참으로 둔다.

![Idle에서 IsMoving 컨듀잇을 거쳐 Run으로 가는 화살표와 Run에서 Idle로 돌아오는 화살표](./img/20-conduit.png)

조건 검사는 컨듀잇이 하므로 앞뒤 화살표에는 조건을 따로 넣지 않습니다. 그래프만 봐도 "움직이면 달리기로 간다"는 것이 읽힙니다. 컴파일하고 플레이해 20-6과 똑같이 동작하면 성공입니다.

기존 `Idle` → `Run` 화살표를 지우지 않으면 같은 조건의 길이 두 개가 됩니다. 동작은 같아 보여도 나중에 조건을 하나만 고치면 두 길이 서로 다르게 움직이므로, 컨듀잇으로 옮긴 화살표는 지웁니다.

| 비교 | 트랜지션 룰 | 컨듀잇 |
|---|---|---|
| 그래프에서 보이는 모습 | 화살표 가운데의 작은 아이콘 | 이름이 붙은 노드 |
| 조건 확인 | 화살표마다 열어 봐야 한다 | 이름만 읽으면 된다 |
| 조건 재사용 | 화살표마다 따로 만든다 | 여러 스테이트에서 한 컨듀잇으로 화살표를 모을 수 있다 |

### 20-8 스테이트 에일리어스

스테이트가 여덟 개쯤 되고 서로 오갈 수 있게 화살표를 모두 그리면 그래프가 선으로 뒤덮입니다. 예를 들어 어느 스테이트에서든 사망 스테이트로 갈 수 있어야 한다면, 모든 스테이트에서 사망으로 화살표를 그려야 합니다.

**스테이트 에일리어스**(State Alias)는 다른 스테이트를 대신하는 바로가기입니다. 윈도우의 바로가기 아이콘이 실제 파일은 아니지만 누르면 그 파일이 열리는 것과 같습니다.

1. 스테이트 머신 그래프에서 우클릭해 **스테이트 에일리어스 추가**를 누른다.
2. 에일리어스를 선택하면 디테일 패널에 이 스테이트 머신의 모든 스테이트 목록이 체크박스로 나온다.
3. 대신할 스테이트에 체크한다. 여러 개를 체크할 수 있다.
4. 에일리어스에서 목적지 스테이트로 화살표를 긋는다.

`Idle`과 `Run`에 체크한 에일리어스에서 `Dead` 스테이트로 화살표를 하나 그으면, `Idle`에서 `Dead`로, `Run`에서 `Dead`로 각각 그은 것과 똑같이 동작합니다. 에일리어스는 화살표가 나가는 쪽뿐 아니라 들어오는 쪽으로도 쓸 수 있습니다.

에일리어스는 그래프에 보이지 않는 화살표를 여러 개 만드는 셈입니다. 편한 대신 "이 스테이트에서 어디로 갈 수 있는가"를 그래프만 보고 알기 어려워집니다. 그래서 사망, 피격처럼 거의 모든 스테이트에서 가야 하는 곳에만 쓰고, 두세 개 스테이트 사이의 화살표는 그대로 그립니다.

| 비교 | 화살표를 직접 그리기 | 스테이트 에일리어스 |
|---|---|---|
| 화살표 수 | 출발 스테이트 수만큼 | 하나 |
| 조건 수정 | 화살표마다 고친다 | 한 곳만 고친다 |
| 그래프 읽기 | 어디서 어디로 가는지 바로 보인다 | 에일리어스를 선택해 체크 목록을 봐야 안다 |

`Dead` 스테이트는 에일리어스를 연습하기 위한 예시입니다. 연습이 끝나면 `Dead`와 에일리어스를 지우고 다음 절로 넘어갑니다.

### 20-9 매 프레임 변수 계산하기

지금 트랜지션 룰과 컨듀잇은 각자 `MovementComponent`에서 `Velocity`를 꺼내 `Is Nearly Zero`로 검사합니다. 이 구조에는 세 가지 문제가 있습니다.

- 같은 계산이 화살표와 컨듀잇마다 흩어져 있습니다. 기준을 바꾸려면 모두 찾아 고쳐야 합니다.
- `Velocity`에는 위아래 속도도 들어 있습니다. 제자리에서 점프하면 옆으로 움직이지 않는데도 "움직인다"로 판단해 공중에서 달리기 동작이 나옵니다.
- 프리뷰에서는 `MovementComponent`가 비어 있어(20-5) 값을 꺼낼 수 없습니다. 레벨에 캐릭터가 아닌 액터로 마네킹을 놓고 이 애니메이션 블루프린트를 써도 마찬가지입니다.

그래서 계산은 이벤트 그래프의 `Event BlueprintUpdateAnimation`에서 매 프레임 한 번만 하고, 결과를 변수에 담아 둡니다. 트랜지션 룰과 컨듀잇은 변수만 읽습니다. 20-1의 역할 분담 그대로, 애님 인스턴스(이벤트 그래프)가 계기판을 채우고 애님 그래프가 계기판을 읽는 구조입니다.

1. 내 블루프린트 탭에서 변수 세 개를 추가한다. `Speed`는 **Float**, `bIsMoving`과 `bIsFalling`은 **Boolean** 타입으로 한다.
2. 이벤트 그래프에 `Event BlueprintUpdateAnimation`이 이미 놓여 있으면 그것을 쓰고, 없으면 우클릭해 만든다.
3. `Get MovementComponent`를 놓고 출력 핀을 끌어 `Is Valid` 노드(물음표 아이콘, 실행 핀이 있는 것)를 만든다. 이벤트의 실행 핀을 `Is Valid`의 실행 입력에 연결한다.
4. `MovementComponent`에서 `Velocity`를 꺼내 `Vector Length XY` 노드에 연결하고, 그 결과로 `Set Speed`를 만든다. `Is Valid`의 **Is Valid** 실행 출력을 `Set Speed`에 연결한다.
5. `Set Speed`의 출력 값을 `>` 노드(Greater)의 위쪽 입력에 연결하고 아래쪽에 `3.0`을 적는다. 결과로 `Set bIsMoving`을 만들어 `Set Speed` 뒤에 실행 핀을 잇는다.
6. `MovementComponent`에서 `Is Falling`을 꺼내 `Set bIsFalling`에 연결하고 `Set bIsMoving` 뒤에 잇는다.
7. 스테이트 머신으로 돌아가 컨듀잇 `IsMoving` 안의 노드를 지우고 `Get bIsMoving`을 `Result`에 연결한다.
8. `Run` → `Idle` 화살표의 노드를 지우고 `Get bIsMoving` → `NOT Boolean` → `Result`로 바꾼다.
9. 컴파일한다.

![1 Event BlueprintUpdateAnimation, 2 Is Valid, 3 Vector Length XY에서 SET Speed로, 4 3.0과 비교하는 > 노드에서 SET Is Moving으로, 5 Is Falling에서 SET Is Falling으로](./img/20-anim-event-graph-update.png)

#### 노드 해석

| 변수 | 타입 | 계산 | 쓰는 곳 |
|---|---|---|---|
| `Speed` | Float | `Velocity`의 수평 길이 | 블렌드 스페이스(20-10) |
| `bIsMoving` | Boolean | `Speed > 3.0` | 컨듀잇 `IsMoving`, `Run` → `Idle` |
| `bIsFalling` | Boolean | 캐릭터 무브먼트의 `Is Falling` | 점프 스테이트(20-11) |

- `Is Valid`는 변수에 실제로 무언가 들어 있는지 확인합니다. 비어 있으면 아래쪽 **Is Not Valid**로 빠져 아무것도 계산하지 않고, 변수는 마지막 값을 그대로 유지합니다. 이 검사를 빼면 비어 있는 변수에서 값을 꺼내려 해, 플레이를 끝낼 때 메시지 로그에 `Accessed None` 오류가 쌓입니다.
- `Vector Length XY`는 벡터의 Z(위아래)를 무시하고 바닥과 나란한 길이만 구합니다. 제자리 점프의 위아래 속도가 `Speed`에 섞이지 않습니다. 단위는 언리얼의 거리 단위인 cm/초이므로, `MaxWalkSpeed`가 `500`이면 최고 속도로 달릴 때 `Speed`는 `500` 근처입니다.
- 기준값 `3.0`은 "거의 멈춤"을 뜻하는 작은 여유입니다. 캐릭터가 멈출 때 속도는 `0`으로 바로 떨어지지 않고 잠깐 아주 작은 값을 거칩니다. 기준을 `0`으로 두면 그 순간에 `Run`과 `Idle` 사이에서 머뭇거립니다.
- `Is Falling`은 캐릭터 무브먼트가 공중 상태(점프 중이거나 떨어지는 중)이면 참입니다. 땅을 걷는 중이면 거짓입니다.
- 계산을 변수에 담아 두면 오른쪽 아래 **애님 프리뷰 에디터** 탭에서 변수 값을 직접 바꿔 볼 수 있습니다. 프리뷰에서는 `Is Valid`가 실패해 값이 덮어써지지 않으므로, 여기서 `bIsMoving`에 체크하면 프리뷰 캐릭터가 `Run`으로 넘어갑니다.

플레이해서 20-6과 똑같이 멈춤과 달리기가 바뀌고, 애님 프리뷰 에디터에서 `bIsMoving`을 껐다 켰을 때 프리뷰의 동작이 바뀌면 성공입니다.

### 20-10 블렌드 스페이스

키보드로 움직이면 캐릭터는 곧바로 최고 속도가 되므로 `Idle`과 `Run` 두 스테이트로 충분해 보입니다. 하지만 게임패드 스틱을 살짝 밀어 천천히 움직이면 속도는 `100`인데 동작은 `500`일 때의 전력 질주가 재생됩니다. 발은 빠르게 구르는데 몸은 천천히 나아가, 발이 바닥 위를 미끄러지는 것처럼 보입니다. `Walk` 스테이트를 하나 더 만들어도 `Walk`와 `Run`의 경계 속도에서 동작이 뚝 바뀌는 문제가 남습니다.

**블렌드 스페이스**(Blend Space)는 값 하나(또는 둘)에 따라 여러 시퀀스를 비율로 섞어 주는 에셋입니다. `Speed`가 `0`이면 멈춤, `200`이면 걷기, `500`이면 달리기를 재생하고, `350`처럼 중간 값이면 걷기와 달리기를 반반 섞습니다. 음량 다이얼을 돌리듯 값이 이어서 바뀌면 동작도 이어서 바뀝니다. 축이 하나인 것을 **블렌드 스페이스 1D**라고 합니다.

블렌드 스페이스를 만듭니다.

1. 콘텐츠 브라우저를 우클릭해 **애니메이션 → 레거시 → 블렌드 스페이스 1D**를 누른다. 엔진 버전에 따라 **애니메이션** 바로 아래에 있다. 둘 다 없으면 **블렌드 스페이스**를 만들고 가로 축만 쓴다.
2. 스켈레톤으로 `SK_Mannequin`을 고르고, 이름을 `BS_IdleWalkRun`으로 지어 연다.
3. 왼쪽 **에셋 디테일** 패널의 **Axis Settings** 묶음에서 **가로 축**을 아래 표대로 바꾼다.
4. 오른쪽 아래 에셋 브라우저에서 멈춤, 걷기, 달리기 시퀀스를 아래쪽 그리드에 끌어다 아래 표의 위치에 놓는다. 이름은 엔진 버전에 따라 다르다.
5. 저장한다.

| 축 설정 칸 | 값 | 이유 |
|---|---|---|
| 이름 | `Speed` | 애니메이션 블루프린트에서 이 이름이 노드의 입력 핀 이름이 된다 |
| 최소 축 값 | `0` | 멈춘 상태 |
| 최대 축 값 | `500` | Chapter 19의 `MaxWalkSpeed` |
| 그리드 분할 | `5` | 눈금이 `100` 간격이 되어 샘플을 정확한 자리에 놓기 쉽다 |

| 샘플 | 5.8 템플릿 시퀀스 | `Speed` 위치 |
|---|---|---|
| 멈춤 | `MM_Idle` | `0` |
| 걷기 | `MF_Unarmed_Walk_Fwd` | `200` |
| 달리기 | `MF_Unarmed_Jog_Fwd` | `500` |

![1 가로 축의 이름·최소 축 값·최대 축 값·그리드 분할, 2 200 자리의 걷기 샘플과 양 끝 0·500의 멈춤·달리기 샘플, 3 미리보기 뷰포트](./img/20-blend-space-idle-walk-run.png)

샘플을 놓은 그리드 위로 마우스를 옮기면 그 값에서 섞인 동작이 뷰포트에 미리 보입니다. 걷기 샘플을 놓을 때 `200`이 걷기 시퀀스의 실제 발걸음 속도와 가까울수록 발 미끄러짐이 줄어듭니다. 시퀀스마다 원래 이동 속도가 다르므로, 미끄러짐이 보이면 걷기 샘플의 위치를 `150`~`250` 사이에서 옮겨 맞춥니다.

이제 `Idle`과 `Run` 두 스테이트를 블렌드 스페이스 하나를 쓰는 스테이트로 합칩니다.

6. `ABP_MyAnim`의 스테이트 머신에서 `Idle`, `Run`, 컨듀잇 `IsMoving`을 모두 선택해 지운다.
7. `엔트리`에서 선을 끌어 스테이트를 추가하고 이름을 `Locomotion`으로 짓는다.
8. `Locomotion`을 더블클릭해 들어가 에셋 브라우저에서 `BS_IdleWalkRun`을 끌어다 놓고 `Output Animation Pose`에 연결한다.
9. `Get Speed`를 놓고 블렌드 스페이스 노드의 **Speed** 핀에 연결한다.
10. 컴파일한다.

#### 노드 해석

- 끌어다 놓은 노드는 에셋 이름 아래에 **Blendspace Player**라고 적힌 **블렌드 스페이스 플레이어**입니다. 입력 핀 이름이 3번에서 정한 축 이름 `Speed`입니다. 축 이름을 바꾸면 핀 이름도 바뀝니다.
- 블렌드 스페이스 노드는 스스로 반복 재생합니다. 시퀀스 노드처럼 루프를 따로 켤 필요가 없습니다.
- `Speed`가 축 범위를 넘으면 범위 끝 값으로 잘립니다. `600`이 들어와도 `500`일 때의 동작이 나옵니다.
- `Idle`과 `Run`을 합쳤으므로 `bIsMoving`은 지금 쓰는 곳이 없습니다. 지우지 않고 남겨 두면 다른 동작의 조건으로 다시 쓸 수 있고, 20-12에서 C++로 옮길 때도 함께 옮깁니다.

| 비교 | 스테이트 두 개(`Idle`, `Run`) | 블렌드 스페이스 하나(`Locomotion`) |
|---|---|---|
| 동작 바뀌는 방식 | 조건이 바뀌는 순간 0.2초 동안 섞고 넘어간다 | 값이 변하는 만큼 계속 섞는다 |
| 중간 속도 | 둘 중 하나만 나온다 | 걷기와 달리기를 비율로 섞는다 |
| 트랜지션 룰 | 두 개 필요 | 필요 없다 |
| 맞는 곳 | 성격이 다른 동작(땅과 공중, 공격과 사망) | 값 하나로 이어지는 동작(속도, 방향) |

애님 프리뷰 에디터에서 `Speed`를 `0`, `200`, `500`으로 바꿔 보면 멈춤, 걷기, 달리기가 차례로 나옵니다. 플레이해서 게임패드 스틱을 살짝 밀었을 때 걷기 동작이 나오면 성공입니다. 게임패드가 없으면 `BP_ThirdPersonCharacter`의 캐릭터 무브먼트에서 **Max Walk Speed**를 `200`으로 낮춰 걷기를 확인한 뒤 `500`으로 되돌립니다.

### 20-11 점프 스테이트

스페이스 바로 점프하면 공중에서도 `Locomotion`의 동작이 그대로 나옵니다. 땅과 공중은 성격이 다른 동작이라 블렌드 스페이스로 섞을 수 없고, 스테이트 머신이 맡아야 할 일입니다. 점프는 "뛰어오름 → 공중에 떠 있음 → 착지"의 세 단계로 나눕니다. 떠 있는 시간은 점프 높이와 지형에 따라 매번 다르므로, 떠 있는 동안만 반복 재생하는 스테이트를 가운데에 둡니다.

| 스테이트 | 시퀀스(예) | 애니메이션 루프 | 하는 일 |
|---|---|---|---|
| `JumpStart` | `MM_Jump` | 끔 | 땅을 차고 오르는 동작을 한 번 재생 |
| `FallLoop` | `MM_Fall_Loop` | 켬 | 공중에 있는 동안 반복 |
| `Land` | `MM_Land` | 끔 | 착지 충격 동작을 한 번 재생 |

1. 스테이트 머신에서 `Locomotion`의 테두리에서 선을 끌어 `JumpStart` 스테이트를 만든다.
2. 같은 방법으로 `JumpStart` → `FallLoop` → `Land` → `Locomotion` 순서로 스테이트와 화살표를 만든다.
3. `JumpStart`에서 `Land`로 가는 화살표를 하나 더 긋는다.
4. 스테이트마다 들어가 위 표의 시퀀스를 `Output Animation Pose`에 연결하고, 루프 설정을 표대로 맞춘다.
5. 화살표마다 아래 표의 트랜지션 룰을 만든다.
6. 컴파일한다.

| 화살표 | 넘어가는 조건 | 노드 구성 |
|---|---|---|
| `Locomotion` → `JumpStart` | 공중에 떴다 | `Get bIsFalling` → `Result` |
| `JumpStart` → `FallLoop` | 뛰어오르는 동작이 거의 끝났다 | `Time Remaining (ratio) (MM_Jump)` → `<` `0.1` → `Result` |
| `JumpStart` → `Land` | 뛰어오르는 도중에 이미 착지했다 | `Get bIsFalling` → `NOT Boolean` → `Result` |
| `FallLoop` → `Land` | 땅에 닿았다 | `Get bIsFalling` → `NOT Boolean` → `Result` |
| `Land` → `Locomotion` | 착지 동작이 거의 끝났다 | `Time Remaining (ratio) (MM_Land)` → `<` `0.1` → `Result` |

![1 Locomotion, 2 JumpStart, 3 FallLoop, 4 Land, 5 JumpStart에서 Land로 가는 화살표](./img/20-state-machine-jump.png)

#### 노드 해석

- `Time Remaining (ratio)` 노드는 트랜지션 룰 안에서 우클릭해 검색하면 출발 스테이트에서 재생 중인 시퀀스 이름이 붙어 나옵니다. 남은 재생 시간을 `0`~`1` 비율로 돌려주므로 `0.1`보다 작다는 것은 "마지막 10%에 들어섰다"는 뜻입니다. 동작이 완전히 끝나기 조금 전에 넘어가면 트랜지션의 섞는 시간 동안 두 동작이 자연스럽게 이어집니다.
- 같은 일을 하는 지름길로, 화살표를 선택하고 디테일 패널의 **자동 규칙 기반 트랜지션** 묶음에서 **스테이트의 시퀀스 플레이어에 따른 자동 규칙**에 체크하는 방법도 있습니다. 출발 스테이트의 시퀀스가 끝날 때쯤 저절로 넘어가므로 룰 그래프를 비워 둬도 됩니다.
- `JumpStart`와 `Land`의 루프를 꺼 두는 이유는 남은 시간 비율이 의미를 가지려면 동작에 끝이 있어야 하기 때문입니다. 루프를 켜 두면 끝에 닿는 순간 처음으로 되돌아가, 넘어가는 동안 뛰어오르는 동작이 한 번 더 비칩니다.
- 3번의 `JumpStart` → `Land` 화살표가 없으면 계단 끝처럼 낮은 곳에서 뛰어 금방 착지할 때 문제가 생깁니다. 이미 땅에 서 있는데 `JumpStart`가 끝날 때까지 기다렸다가 `FallLoop`를 거쳐 `Land`로 가므로, 착지 동작이 늦게 나옵니다.
- 화살표가 한 스테이트에서 여러 개 나갈 때는 디테일 패널 **트랜지션** 묶음의 **우선권 순서**(Priority Order) 값이 작은 쪽을 먼저 검사합니다. `JumpStart`에서 나가는 두 화살표는 동시에 참이 되는 일이 거의 없어 기본값 그대로 둬도 됩니다.

플레이하면서 `ABP_MyAnim` 창을 옆에 띄워 두고, 툴바의 디버그 대상 목록에서 플레이 중인 캐릭터를 고르면 지금 스테이트가 강조되어 보입니다. 스페이스 바를 눌렀을 때 `Locomotion` → `JumpStart` → `FallLoop` → `Land` → `Locomotion` 순서로 강조가 옮겨 가면 성공입니다.

달리면서 착지하면 `Land`의 제자리 착지 동작이 끝날 때까지 미끄러지듯 나아가는 것이 보일 수 있습니다. `Land` → `Locomotion` 화살표의 룰을 "착지 동작이 거의 끝났다 **또는** `bIsMoving`이 참"으로 바꾸면(`OR Boolean` 노드), 움직이고 있을 때는 착지 동작을 생략하고 바로 달리기로 돌아갑니다.

### 20-12 C++ 애님 인스턴스로 옮기기

20-9의 계산은 블루프린트로 충분히 동작합니다. 그런데 이 과정의 캐릭터 기능은 Chapter 19부터 C++에 있고, Chapter 22에서는 공격 몽타주 재생 함수를 `MyAnimInstance`에 추가합니다. 계산도 C++에 두면 캐릭터 코드와 애니메이션 코드를 같은 곳에서 고칠 수 있습니다. 또 매 프레임 실행되는 코드는 블루프린트보다 C++이 빠르게 실행되므로, 캐릭터가 많아지는 Part 05의 적 AI에서도 부담이 줄어듭니다.

부모 클래스에 변수를 만들고 블루프린트 변수를 지우는 순서로 옮깁니다. 같은 이름의 변수가 부모(C++)와 자식(블루프린트)에 함께 있으면 이름이 겹쳐 문제가 생기므로, 블루프린트 쪽을 먼저 지웁니다.

1. `ABP_MyAnim`의 이벤트 그래프에서 `Event BlueprintInitializeAnimation`과 `Event BlueprintUpdateAnimation` 뒤에 연결한 노드를 모두 지운다. 이벤트 노드 자체는 남겨 둬도 된다.
2. 내 블루프린트 탭에서 변수 `MovementComponent`, `Speed`, `bIsMoving`, `bIsFalling`을 지운다. 쓰는 곳이 있다는 확인 창이 나오면 그대로 지운다.
3. 저장하고 에디터를 닫는다.
4. Visual Studio에서 `MyAnimInstance.h`와 `MyAnimInstance.cpp`를 아래처럼 고친다.

```cpp
// MyAnimInstance.h
#pragma once

#include "CoreMinimal.h"
#include "Animation/AnimInstance.h"
#include "MyAnimInstance.generated.h"

class ACharacter;
class UCharacterMovementComponent;

UCLASS()
class PRACTICE_API UMyAnimInstance : public UAnimInstance
{
	GENERATED_BODY()

public:
	virtual void NativeInitializeAnimation() override;
	virtual void NativeUpdateAnimation(float DeltaSeconds) override;

private:
	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Character, meta = (AllowPrivateAccess = "true"))
	ACharacter* OwnerCharacter = nullptr;

	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Character, meta = (AllowPrivateAccess = "true"))
	UCharacterMovementComponent* MovementComponent = nullptr;

	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Locomotion, meta = (AllowPrivateAccess = "true"))
	float Speed = 0.0f;

	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Locomotion, meta = (AllowPrivateAccess = "true"))
	bool bIsMoving = false;

	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Locomotion, meta = (AllowPrivateAccess = "true"))
	bool bIsFalling = false;

	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = Locomotion, meta = (AllowPrivateAccess = "true"))
	float MoveThreshold = 3.0f;
};
```

```cpp
// MyAnimInstance.cpp
#include "MyAnimInstance.h"
#include "GameFramework/Character.h"
#include "GameFramework/CharacterMovementComponent.h"

void UMyAnimInstance::NativeInitializeAnimation()
{
	Super::NativeInitializeAnimation();

	OwnerCharacter = Cast<ACharacter>(GetOwningActor());
	if (OwnerCharacter != nullptr)
	{
		MovementComponent = OwnerCharacter->GetCharacterMovement();
	}
}

void UMyAnimInstance::NativeUpdateAnimation(float DeltaSeconds)
{
	Super::NativeUpdateAnimation(DeltaSeconds);

	if (MovementComponent == nullptr)
	{
		return;
	}

	Speed = MovementComponent->Velocity.Size2D();
	bIsMoving = Speed > MoveThreshold;
	bIsFalling = MovementComponent->IsFalling();
}
```

#### 코드 해석

- `class ACharacter;`처럼 이름만 알리는 것을 **전방 선언**(Forward Declaration)이라고 합니다. 헤더에서는 포인터 변수만 선언하므로 "이런 클래스가 있다"는 것만 알면 됩니다. 실제로 함수를 부르는 `.cpp`에서 `Character.h`와 `CharacterMovementComponent.h`를 포함합니다. 헤더에 무거운 `#include`를 줄이면 이 헤더를 포함하는 다른 파일의 빌드가 빨라집니다.
- `NativeInitializeAnimation`과 `NativeUpdateAnimation`은 20-5의 표에서 본 두 이벤트의 C++ 버전입니다. 부모 `UAnimInstance`의 가상 함수를 `override`로 재정의합니다. 엔진은 C++ 함수를 먼저 부른 뒤 블루프린트 이벤트를 부르므로, 블루프린트 이벤트 그래프에서 C++이 계산한 값에 무언가를 더 얹을 수도 있습니다.
- `Super::`로 부모 함수를 먼저 부르는 것은 부모 클래스가 해야 할 준비를 빼먹지 않기 위한 습관입니다. Chapter 15에서 `BeginPlay`와 `Tick`을 재정의할 때와 같습니다.
- `GetOwningActor()`는 블루프린트의 `Get Owning Actor` 노드와 같은 함수입니다. `Cast<ACharacter>`는 `Cast To Character`에 해당하며, 실패하면 `nullptr`을 돌려줍니다.
- `if (MovementComponent == nullptr) return;`은 20-9의 `Is Valid`와 같은 역할입니다. 블루프린트는 빈 변수를 읽으면 오류 로그만 남기지만, C++에서 `nullptr`의 멤버에 접근하면 에디터가 그대로 종료됩니다. 애니메이션 블루프린트 에디터의 프리뷰에서도 이 함수가 매 프레임 실행되므로, 이 검사를 빼면 `ABP_MyAnim`을 여는 순간 에디터가 꺼질 수 있습니다.
- `Velocity.Size2D()`는 X와 Y만으로 길이를 구하는 함수로, `Vector Length XY` 노드와 같습니다. `Velocity.Size()`로 바꾸면 Z가 섞여 제자리 점프에서도 `bIsMoving`이 참이 됩니다.
- 기준값을 코드에 `3.0f`로 박지 않고 `MoveThreshold` 변수로 뺐습니다. `EditDefaultsOnly`라서 `ABP_MyAnim`의 **클래스 디폴트**에서 빌드 없이 값을 바꿀 수 있습니다.
- 상태 변수는 `BlueprintReadOnly`입니다. 애님 그래프는 읽기만 하고, 값은 C++만 바꿉니다. 블루프린트에서 실수로 값을 덮어쓰는 일을 막습니다.

5. 빌드한 뒤 에디터를 열고 `ABP_MyAnim`을 연다.
6. 컴파일하면 2번에서 지운 변수를 읽던 `Get` 노드들에 오류 표시가 남는다. 오류가 난 노드를 지우고, 그 자리에서 우클릭해 `Get Speed`, `Get bIsFalling`처럼 C++ 변수를 검색해 다시 놓는다. 내 블루프린트 탭의 톱니바퀴 메뉴에서 **상속된 변수 표시**를 켜면 C++ 변수도 목록에 보인다.
7. 오류 없이 컴파일되면 플레이한다.

| 비교 | 블루프린트 이벤트 그래프 | C++ 애님 인스턴스 |
|---|---|---|
| 고친 뒤 확인 | 컴파일 버튼만 누르면 된다 | 빌드가 필요하다 |
| 빈 레퍼런스 접근 | 오류 로그가 남는다 | 에디터가 종료된다 |
| 실행 속도 | 상대적으로 느리다 | 빠르다 |
| 이 과정에서 쓰는 곳 | 계산을 처음 만들어 보고 확인할 때 | 최종 구조. Chapter 22에서 몽타주 함수도 여기에 더한다 |

이벤트 그래프에 노드가 하나도 없는데도 플레이했을 때 멈춤·걷기·달리기·점프가 20-11과 똑같이 나오면 성공입니다. 값이 계속 `0`에 머물러 캐릭터가 멈춤 동작만 한다면, `ABP_MyAnim`의 클래스 세팅에서 부모 클래스가 `MyAnimInstance`인지와 `BP_ThirdPersonCharacter` 메시의 애님 클래스가 `ABP_MyAnim`인지 확인합니다.

### 20-13 따라하기 — 멈춤·이동·점프 애니메이션

1. `AnimInstance`를 부모로 하는 C++ 클래스 `MyAnimInstance`를 만들고, 에디터를 닫고 빌드한다.
2. `SK_Mannequin` 스켈레톤으로 `ABP_MyAnim`을 만들고 클래스 세팅에서 부모 클래스를 `MyAnimInstance`로 맞춘다.
3. 애님 그래프에 달리기 시퀀스 하나를 `Output Pose`에 연결하고 루프를 켠다.
4. `BP_ThirdPersonCharacter`의 메시에서 애님 클래스를 `ABP_MyAnim`으로 바꾸고, 플레이해 달리기 동작이 반복되는지 확인한다.
5. 시퀀스 노드를 지우고 스테이트 머신을 만들어 `Output Pose`에 연결한다. 안에 `Idle`과 `Run`을 만들고 양방향 화살표를 긋는다.
6. 이벤트 그래프의 `Event BlueprintInitializeAnimation`에서 `Get Owning Actor` → `Cast To Character` → `Character Movement`로 `MovementComponent` 변수를 채운다.
7. 두 화살표의 트랜지션 룰을 `Velocity` → `Is Nearly Zero`(와 `NOT`)로 채우고 플레이해 멈춤과 달리기가 바뀌는지 확인한다.
8. `Idle` → `Run` 조건을 컨듀잇 `IsMoving`으로 옮기고 원래 화살표를 지운다.
9. 연습용 `Dead` 스테이트와 에일리어스를 만들어 `Idle`·`Run`에서 `Dead`로 가는 화살표를 하나로 그려 본 뒤 지운다.
10. `Speed`, `bIsMoving`, `bIsFalling` 변수를 만들고 `Event BlueprintUpdateAnimation`에서 `Is Valid` 검사 뒤 매 프레임 계산한다. 룰과 컨듀잇이 변수만 읽게 바꾸고, 애님 프리뷰 에디터에서 `bIsMoving`을 바꿔 확인한다.
11. `BS_IdleWalkRun`을 만들고 가로 축 `Speed` `0`~`500`에 멈춤 `0`, 걷기 `200`, 달리기 `500` 샘플을 놓는다.
12. `Idle`, `Run`, `IsMoving`을 지우고 `Locomotion` 스테이트 하나에 `BS_IdleWalkRun`을 넣어 `Speed`를 연결한다.
13. `JumpStart`, `FallLoop`, `Land` 스테이트와 다섯 개 화살표를 20-11의 표대로 만들고, 플레이 중 디버그 대상을 골라 스테이트가 차례로 강조되는지 본다.
14. 블루프린트 변수와 이벤트 그래프 노드를 지우고, 같은 계산을 `UMyAnimInstance`의 `NativeInitializeAnimation`과 `NativeUpdateAnimation`으로 옮겨 빌드한다.
15. 오류가 난 `Get` 노드를 C++ 변수로 다시 놓고 컴파일한 뒤, 14번 전과 똑같이 동작하는지 확인한다.

이제 템플릿 마네킹은 직접 만든 애니메이션 블루프린트로 움직입니다. 다음 장에서는 Mixamo에서 받은 다른 캐릭터의 공격 동작을 이 마네킹이 쓸 수 있게 리타기팅으로 옮겨 옵니다.

## 연습문제

### 1. 어디서 할 일인가

다음 세 가지 일을 애님 인스턴스(이벤트 그래프 또는 C++)와 애님 그래프 중 어디서 하는지 각각 쓰세요.

- (가) 캐릭터의 수평 속도를 구해 `Speed`에 담는다.
- (나) `bIsFalling`이 참이면 `JumpStart`로 넘어간다.
- (다) `Speed` 값으로 멈춤·걷기·달리기를 섞는다.

<details>
<summary>정답</summary>

(가) 애님 인스턴스, (나) 애님 그래프(스테이트 머신의 트랜지션 룰), (다) 애님 그래프(블렌드 스페이스 플레이어). 캐릭터 정보를 읽어 변수에 담는 일은 애님 인스턴스가, 그 변수로 어떤 포즈를 낼지 정하는 일은 애님 그래프가 맡습니다.

</details>

### 2. NOT을 빼먹으면

20-6에서 `Idle` → `Run` 트랜지션 룰에 `NOT` 노드를 빼고 `Is Nearly Zero`를 바로 `Result`에 연결했습니다. 플레이하면 캐릭터의 동작이 어떻게 되는지와 그 이유를 쓰세요.

<details>
<summary>정답</summary>

가만히 서 있을 때 `Run`으로 넘어가고, 움직일 때는 `Idle`에서 넘어가지 못합니다. `Is Nearly Zero`는 멈춰 있을 때 참이므로 조건이 정반대가 됩니다. 게다가 멈춰 있을 때는 `Run` → `Idle` 룰도 참이라 두 스테이트를 계속 오가며 동작이 떨립니다.

</details>

### 3. 모든 스테이트에서 사망으로

스테이트 다섯 개 모두에서 `Dead` 스테이트로 갈 수 있게 하려고 합니다. 화살표를 다섯 개 그리는 대신 무엇을 쓰면 되는지 이름과 설정 방법을 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

스테이트 에일리어스를 하나 만들어 디테일 패널에서 다섯 스테이트에 체크하고, 에일리어스에서 `Dead`로 화살표 하나를 긋습니다. 조건도 이 화살표 하나에만 넣으면 됩니다.

</details>

### 4. 최고 속도를 올렸더니

Chapter 19처럼 `MaxWalkSpeed`를 `1000`으로 올렸습니다. `BS_IdleWalkRun`의 가로 축 최대 값은 `500` 그대로입니다. 최고 속도로 달릴 때 화면에서 보이는 문제와 고치는 법을 쓰세요.

<details>
<summary>정답</summary>

`Speed`가 `1000`이 되어도 블렌드 스페이스는 범위 끝인 `500`으로 잘라 달리기 동작을 원래 빠르기로 재생합니다. 몸은 두 배 빠르게 나아가는데 발은 그대로라 발이 바닥을 미끄러지는 것처럼 보입니다. 가로 축 최대 값을 `1000`으로 늘리고 그 자리에 전력 질주 시퀀스를 놓거나, 달리기 샘플의 재생 속도를 높여 발걸음을 맞춥니다.

</details>

### 5. 프리뷰를 열자마자 꺼지는 에디터

20-12의 `NativeUpdateAnimation`에서 `if (MovementComponent == nullptr) return;` 부분을 지우고 빌드했습니다. 게임을 플레이하면 잘 동작하는데, `ABP_MyAnim`을 여는 순간 에디터가 꺼집니다. 원인을 쓰세요.

<details>
<summary>정답</summary>

애니메이션 블루프린트 에디터의 프리뷰 캐릭터는 `ACharacter`가 아니라서 `NativeInitializeAnimation`의 캐스트가 실패하고 `MovementComponent`가 `nullptr`로 남습니다. 프리뷰에서도 `NativeUpdateAnimation`이 매 프레임 실행되므로 `nullptr`의 `Velocity`에 접근해 에디터가 종료됩니다. 게임에서는 진짜 캐릭터가 주인이라 포인터가 채워져 있어 문제가 드러나지 않습니다.

</details>

---

[<< 이전 문서](./19-third-person-template.md) / [다음 문서 >>](./21-mixamo-retargeting.md)

[상위 문서로 돌아가기](./README.md)
