# Chapter 23 충돌 설정과 공격 판정

> 이 장은 Chapter 22를 마친 뒤 합니다. Chapter 22의 `AttackHitCheck` 노티파이와 `OnAttackHitCheck` 델리게이트를 씁니다.

## 학습 목표

- 콜리전 채널과 세 가지 반응의 의미를 설명하고, 두 물체의 반응 조합으로 결과를 예측할 수 있다.
- 오브젝트 채널과 트레이스 채널을 구분하고 프로젝트에 새 채널과 프리셋을 추가할 수 있다.
- 라인·스윕·오버랩 검사의 차이를 설명하고 상황에 맞는 함수를 고를 수 있다.
- `SweepSingleByChannel`로 공격 범위 안의 액터를 감지할 수 있다.
- 디버그 드로잉으로 판정 범위를 화면에 그려 확인할 수 있다.

## 본문

### 23-1 콜리전

Chapter 22에서 칼을 휘두르는 순간 `AttackHitCheck` 노티파이가 `OnAttackHitCheck` 델리게이트를 방송하도록 만들었습니다. 그런데 신호를 받아도 "지금 칼 앞에 누가 있는가"를 알아낼 방법이 아직 없습니다. 캐릭터 메시의 폴리곤 수만 개를 하나하나 겹쳐 보는 것은 너무 느리므로, 엔진은 단순한 도형으로 된 충돌 영역을 따로 두고 그것으로 판단합니다.

게임 세상에는 가상의 물리 법칙이 있습니다. 캐릭터는 벽을 뚫지 못하고, 던진 물체는 바닥에 떨어집니다. 이런 일을 계산하는 엔진의 부분을 **물리 엔진**(Physics Engine)이라고 합니다.

물리 엔진은 모형의 겉모습이 아니라 **콜리전**(Collision)이라는 충돌 영역을 보고 부딪힘을 계산합니다. 눈에 보이는 메시와 부딪히는 콜리전은 서로 다른 것입니다. 메시가 아무리 복잡해도 콜리전은 상자 몇 개나 캡슐 하나일 수 있습니다. 콜리전을 만드는 방법은 세 가지입니다.

| 방법 | 내용 | 쓰는 곳 |
|---|---|---|
| 스태틱 메시 에셋에 넣기 | 모형 에셋 안에 단순한 충돌 모양을 심어 둔다 | 벽, 바닥, 소품 |
| 기본 도형 컴포넌트 | 구체, 박스, 캡슐 컴포넌트를 액터에 붙인다 | 캐릭터의 캡슐, 감지 영역 |
| 피직스 에셋 | 캐릭터의 부위마다 도형을 붙여 연결한다 | 쓰러질 때 몸이 축 늘어지는 표현 |

Chapter 10의 박스 콜리전은 두 번째 방법이었고, Chapter 19의 19-5에서 크기를 정한 캐릭터 캡슐도 두 번째 방법입니다.

콜리전은 평소에 보이지 않으므로 직접 켜서 확인해 봅니다.

1. `Practice` 프로젝트에서 `Lvl_ThirdPerson`을 열고 플레이를 누른다.
2. 물결표(`~`) 키를 눌러 콘솔 창을 열고 `show collision`을 입력한 뒤 Enter를 누른다.
3. 같은 명령을 한 번 더 입력해 원래대로 끈다.

벽과 바닥, 캐릭터 둘레에 선으로 된 도형이 겹쳐 보이면 성공입니다. 캐릭터 몸을 감싼 알약 모양이 캡슐 콜리전이고, 공격 판정도 결국 이 캡슐에 닿았는지를 보게 됩니다.

![show collision 명령으로 캐릭터 캡슐과 벽의 박스 콜리전이 선으로 보이는 뷰포트: 1 콘솔 창에 입력한 show collision, 2 캐릭터를 감싼 캡슐 콜리전, 3 벽의 박스 콜리전](./img/23-show-collision.png)

### 23-2 콜리전 채널과 반응

콜리전이 있다고 해서 모든 것이 서로 막히지는 않습니다. 플레이어는 벽에 막혀야 하지만 Chapter 10의 감지 영역은 통과해야 합니다. 칼 판정은 적에게는 닿아야 하지만 벽이나 바닥에는 닿지 않아야 합니다. 물체마다 "누구와는 부딪히고 누구와는 지나칠지"를 정해 주어야 합니다. 이것을 정하기 위해 콜리전마다 두 가지를 설정합니다.

첫째는 **콜리전 채널**(Collision Channel)로, "나는 어떤 종류의 물체인가"를 나타냅니다. 콜리전에 지정된 채널을 **오브젝트 타입**(Object Type)이라고도 부릅니다. 엔진이 기본으로 제공하는 채널은 다음과 같습니다.

| 채널 | 쓰는 대상 |
|---|---|
| WorldStatic | 움직이지 않는 배경. 레벨에 놓인 스태틱 메시 |
| WorldDynamic | 움직이는 물체. 블루프린트 안의 스태틱 메시 |
| Pawn | 플레이어가 조종하는 물체. 캐릭터의 캡슐 |
| PhysicsBody | 물리 시뮬레이션으로 움직이는 물체 |
| Vehicle | 탈것 |
| Destructible | 부서지는 물체 |
| Visibility | 눈에 보이는지 검사할 때 쓰는 채널 |
| Camera | 카메라와 대상 사이에 장애물이 있는지 검사할 때 쓰는 채널 |

둘째는 **콜리전 반응**(Collision Response)으로, "상대 채널에 대해 어떻게 행동할 것인가"입니다. 콜리전 하나는 채널마다 반응을 하나씩 가지고 있습니다. "WorldStatic에는 블록, Pawn에는 오버랩"처럼 상대의 종류에 따라 다르게 행동할 수 있습니다.

| 반응 | 영문 | 동작 | 발생하는 이벤트 |
|---|---|---|---|
| 무시 | Ignore | 없는 것처럼 통과한다 | 없음 |
| 오버랩 | Overlap | 통과하지만 겹쳤다는 것을 알린다 | BeginOverlap, EndOverlap |
| 블록 | Block | 통과하지 못하게 막는다 | Hit |

#### 두 물체의 반응 조합

두 물체 A와 B가 만나면 각자 상대의 오브젝트 타입에 대한 반응을 꺼냅니다. A는 "B의 채널에 대한 내 반응"을, B는 "A의 채널에 대한 내 반응"을 봅니다. 실제 결과는 두 반응 중 **약한 쪽**을 따릅니다. 세기는 블록 > 오버랩 > 무시 순입니다.

| A의 반응 \ B의 반응 | 블록 | 오버랩 | 무시 |
|---|---|---|---|
| 블록 | 막힘 (Hit 이벤트) | 통과, 오버랩 이벤트 | 그냥 통과 |
| 오버랩 | 통과, 오버랩 이벤트 | 통과, 오버랩 이벤트 | 그냥 통과 |
| 무시 | 그냥 통과 | 그냥 통과 | 그냥 통과 |

한쪽이 블록이어도 다른 쪽이 무시이면 통과합니다. 막히려면 **양쪽 모두** 블록이어야 합니다.

Chapter 10의 박스 콜리전으로 확인해 봅니다. 박스 콜리전의 기본 프리셋은 `OverlapAllDynamic`이라 오브젝트 타입은 WorldDynamic이고 모든 채널에 오버랩입니다. 캐릭터 캡슐은 Pawn 타입이고 WorldDynamic에 블록입니다. 캡슐 쪽은 블록, 박스 쪽은 오버랩이므로 약한 쪽인 오버랩이 결과가 되어, 캐릭터는 상자를 통과하면서 오버랩 이벤트를 일으킵니다.

반응이 정해져도 이벤트가 오려면 조건이 더 있습니다.

| 결과 | 블루프린트 이벤트 | 추가 조건 |
|---|---|---|
| 오버랩 | `On Component Begin Overlap`, `On Component End Overlap` | 두 컴포넌트 모두 **오버랩 이벤트 생성**(Generate Overlap Events)이 켜져 있어야 한다 |
| 블록 | `On Component Hit` | 한쪽이 움직이다 부딪혀야 한다. 물리 시뮬레이션으로 움직이는 물체는 히트 이벤트를 만드는 옵션도 켜야 한다 |

#### 콜리전 켜짐

반응 말고도 콜리전이 어떤 계산에 참여할지를 **콜리전 켜짐**(Collision Enabled) 칸에서 정합니다. 엔진은 충돌 계산을 두 종류로 나눕니다. 트레이스·오버랩 검사·캐릭터 이동처럼 "여기에 무엇이 있나"를 묻는 계산을 **쿼리**(Query), 물리 시뮬레이션으로 굴러가는 물체끼리 밀어내는 계산을 **피직스**(Physics)라고 합니다.

| 값 | 쿼리 | 피직스 | 쓰는 곳 |
|---|---|---|---|
| `No Collision` | X | X | 장식, 충돌이 필요 없는 소품 |
| `Query Only` | O | X | 감지 영역, 트리거 |
| `Physics Only` | X | O | 판정에는 쓰지 않는 파편 |
| `Collision Enabled` | O | O | 캐릭터 캡슐, 벽, 바닥 |

공격 판정은 트레이스이므로 쿼리입니다. 맞아야 하는 대상의 콜리전 켜짐이 `No Collision`이나 `Physics Only`면 반응을 블록으로 해 두어도 판정에 걸리지 않습니다.

#### 프리셋과 Custom

채널마다 반응을 일일이 고르는 일은 번거롭기 때문에, 자주 쓰는 조합에 이름을 붙여 둔 **콜리전 프리셋**(Collision Preset)을 고릅니다. 엔진에 들어 있는 대표 프리셋은 다음과 같습니다.

| 프리셋 | 오브젝트 타입 | 반응 | 쓰는 곳 |
|---|---|---|---|
| `BlockAll` | WorldStatic | 모두 블록 | 벽, 바닥 |
| `BlockAllDynamic` | WorldDynamic | 모두 블록 | 움직이는 문, 엘리베이터 |
| `OverlapAllDynamic` | WorldDynamic | 모두 오버랩 | 감지 영역 (박스 콜리전 기본값) |
| `Pawn` | Pawn | Visibility는 무시, 나머지 대부분 블록 | 캐릭터 캡슐 |
| `NoCollision` | — | 충돌 없음 | 장식 |

목록에 맞는 것이 없으면 직접 고릅니다.

1. 컴포넌트를 선택하고 디테일 패널의 **콜리전** 항목을 펼친다.
2. **콜리전 프리셋**을 `Custom...`으로 바꾼다.
3. **오브젝트 타입**을 고르고, 채널마다 **무시**·**오버랩**·**블록** 중 한 칸에 체크한다.

![콜리전 프리셋을 Custom으로 바꾼 디테일 패널의 오브젝트 타입 칸과 채널별 무시, 오버랩, 블록 체크박스: 1 콜리전 프리셋 칸, 2 오브젝트 타입 칸, 3 채널별 무시, 오버랩, 블록 체크박스 열](./img/23-collision-preset-custom.png)

채널 이름 옆의 체크박스가 회색으로 잠겨 있으면 프리셋이 아직 `Custom...`이 아닌 것입니다. 오버랩 이벤트가 오지 않을 때는 먼저 두 컴포넌트의 **오버랩 이벤트 생성**이 모두 켜져 있는지 확인합니다. 한쪽만 켜져 있으면 반응 조합이 오버랩이어도 이벤트가 오지 않습니다.

### 23-3 오브젝트 채널과 트레이스 채널

23-2의 채널 표에서 Visibility와 Camera는 물체의 종류가 아닙니다. 어떤 물체도 오브젝트 타입이 Visibility인 경우는 없습니다. 채널은 용도에 따라 두 가지로 나뉩니다.

| 종류 | 영문 | 질문 | 용도 |
|---|---|---|---|
| 오브젝트 채널 | Object Channel | 나는 누구인가 | 콜리전의 오브젝트 타입으로 지정해 물체의 종류를 정한다 |
| 트레이스 채널 | Trace Channel | 나는 누구를 감지할 것인가 | 코드에서 "이 선에 닿는 것이 있는가"를 검사할 때 쓴다 |

**트레이스**(Trace)는 보이지 않는 선이나 도형을 쏘아 무엇에 닿는지 알아보는 검사입니다. 총을 쏠 때 조준점 방향으로 선을 그어 적이 있는지 확인하는 것이 대표적입니다. 선 대신 구체나 박스를 한 방향으로 쓸고 지나가며 검사할 수도 있고, 이것을 **스윕**(Sweep)이라고 합니다. 움직이지 않고 한 자리에 도형을 놓아 지금 겹친 것을 모두 찾는 검사는 **오버랩 검사**(Overlap Test)라고 합니다.

트레이스 채널에서 헷갈리기 쉬운 점은 **반응이 맞는 쪽에 적혀 있다**는 것입니다. 쏘는 코드는 "Visibility 채널로 검사한다"고만 말합니다. 맞는 쪽 벽의 콜리전 설정에 "Visibility에 블록"이라고 적혀 있으면 벽에 걸리고, "Visibility에 무시"라고 적혀 있으면 선이 벽을 그냥 지나갑니다. 23-2의 Pawn 프리셋이 Visibility를 무시하므로, Visibility 트레이스는 캐릭터를 뚫고 지나갑니다.

Chapter 19의 19-7에서 본 스프링 암이 Camera 트레이스 채널을 씁니다. 캐릭터에서 카메라 방향으로 트레이스를 해서 벽에 닿으면 카메라를 그 앞으로 당깁니다.

#### 세 가지 검사 비교

| 검사 | 모양 | 알려 주는 것 | C++ 함수 (채널 기준) | 블루프린트 노드 | 쓰는 곳 |
|---|---|---|---|---|---|
| 라인 트레이스 | 두께 없는 선 | 선이 처음 막힌 대상과 지점 | `LineTraceSingleByChannel` | `Line Trace By Channel` | 히트스캔 총알, 조준점 아래 물체 |
| 스윕 트레이스 | 구체·박스·캡슐을 이동 | 도형이 지나가며 처음 막힌 대상과 지점 | `SweepSingleByChannel` | `Sphere Trace By Channel` 등 | 근접 공격, 굵은 레이저 |
| 오버랩 검사 | 한 자리에 놓은 도형 | 지금 겹쳐 있는 대상 목록 (충돌 지점·방향 없음) | `OverlapMultiByChannel` | `Sphere Overlap Actors` | 폭발 범위, 주변 적 찾기 |

라인 트레이스가 가장 싸고, 스윕은 도형만큼 비용이 더 들며, 오버랩 검사는 겹친 것을 모두 모으므로 범위가 넓을수록 비쌉니다. 칼처럼 두께가 있는 공격은 선 하나로 검사하면 적의 옆구리를 살짝 스칠 때 빗나가 버리므로 스윕을 씁니다.

![적에 막힌 라인 트레이스, 구체가 쓸고 지나간 캡슐 모양 스윕, 적 둘을 감싼 오버랩 구체를 나란히 그린 뷰포트: 1 라인 트레이스, 2 스윕 트레이스, 3 오버랩 검사](./img/23-trace-compare.png)

함수 이름은 세 부분을 이어 붙인 것입니다. `Sweep` + `Single` + `ByChannel`은 "도형을 쓸어서, 하나만, 트레이스 채널로 찾는다"는 뜻입니다.

| 부분 | 값 | 의미 |
|---|---|---|
| 개수 | `Single` | 처음 막힌 하나만 `FHitResult`에 담는다. 오버랩 반응인 대상은 건너뛴다 |
| 개수 | `Multi` | 처음 막힌 것까지 지나간 대상을 차례로 `TArray<FHitResult>`에 담는다. 오버랩 반응인 대상도 넣는다 |
| 기준 | `ByChannel` | 트레이스 채널 하나를 주고, 그 채널에 블록(또는 오버랩)으로 반응하는 대상을 찾는다 |
| 기준 | `ByObjectType` | 오브젝트 타입 목록을 주고, 그 타입인 대상을 찾는다. 상대의 반응 설정은 보지 않는다 |
| 기준 | `ByProfile` | 프리셋 이름을 주고, 그 프리셋이 블록하는 대상을 찾는다 |

### 23-4 채널과 프리셋 추가

공격 판정에 기본 채널인 Visibility를 그대로 쓰면 어떻게 될까요? 벽, 바닥, 소품이 거의 모두 Visibility에 블록이므로 칼 앞에 놓인 상자나 벽이 먼저 걸립니다. 반대로 Pawn 프리셋은 Visibility를 무시하므로 정작 적 캐릭터는 걸리지 않습니다. 판정 대상을 우리가 직접 고를 수 있도록 공격 판정 전용 트레이스 채널을 만듭니다. 캐릭터도 다른 폰과 따로 반응을 정할 수 있도록 전용 오브젝트 채널을 하나 만듭니다.

1. **편집 → 프로젝트 세팅**을 누르고 왼쪽 목록에서 **엔진 → 콜리전**을 고른다.
2. **Object Channels** 항목에서 **새 오브젝트 채널**을 누른다.
3. 이름에 `MyCharacter`, 기본 반응에 `블록`을 넣고 **수락**을 누른다.
4. **채널 트레이스** 항목에서 **새 트레이스 채널**을 누른다.
5. 이름에 `Attack`, 기본 반응에 `무시`를 넣고 **수락**을 누른다.

**기본 반응**은 이미 있는 프리셋과 컴포넌트가 새 채널에 대해 갖게 될 반응입니다. 두 채널의 기본 반응을 다르게 고른 이유는 다음과 같습니다.

| 채널 | 기본 반응 | 이유 |
|---|---|---|
| `MyCharacter` (오브젝트) | `Block` | 벽·바닥 같은 기존 물체가 캐릭터를 계속 막아야 한다. 무시로 두면 캐릭터가 바닥을 뚫고 떨어진다 |
| `Attack` (트레이스) | `Ignore` | 따로 설정하지 않은 물체는 공격 판정에 걸리지 않는다. 맞아야 하는 대상만 블록으로 바꿔 준다 |

기본 반응이 `Block`이라는 것은 감지 영역처럼 오버랩용으로 만든 콜리전도 새 `MyCharacter` 채널에는 블록이 될 수 있다는 뜻입니다. 나중에 캐릭터가 감지 영역을 통과하지 못하고 막히면, 그 콜리전의 `MyCharacter` 반응을 확인해 오버랩으로 바꿉니다.

채널과 반응 설정을 묶어 이름 붙인 것이 23-2의 **프리셋**입니다. 엔진 프리셋처럼 캐릭터용 프리셋을 직접 만듭니다.

6. 같은 창의 **프리셋** 항목을 펼치고 **새 프로파일...**을 누른다. **새 프로파일** 창이 열린다.
7. 콜리전 켜짐의 기본값은 `No Collision`이므로 반드시 바꿔야 한다. 아래 표대로 칸을 채우고 **수락**을 누른다.

| 칸 | 값 | 이유 |
|---|---|---|
| 이름 | `MyCharacter` | 코드에서 이 이름으로 프리셋을 지정한다 |
| 콜리전 켜짐 | `Collision Enabled (Query and Physics)` | 이동할 때 막혀야 하고(쿼리), 트레이스에도 걸려야 한다 |
| 오브젝트 타입 | `MyCharacter` | 2~3단계에서 만든 오브젝트 채널 |
| Visibility 반응 | 무시 | 엔진의 Pawn 프리셋과 같게 둔다 |
| Attack 반응 | 블록 | 공격 판정에 걸리게 하는 핵심 설정 |
| 나머지 채널 반응 | 블록 | 벽, 바닥, 다른 캐릭터에 막힌다 |

![프로젝트 세팅 콜리전 화면의 MyCharacter 오브젝트 채널, Attack 트레이스 채널, 프리셋 목록 맨 아래 MyCharacter와 오른쪽의 새 프로파일 창: 1 MyCharacter 오브젝트 채널, 2 Attack 트레이스 채널, 3 프리셋 목록의 MyCharacter, 4 새 프로파일 창의 Attack 블록 체크](./img/23-project-settings-collision.png)

프리셋 목록 맨 아래에 `MyCharacter`가 보이면 성공입니다.

만든 프리셋을 캐릭터의 캡슐에 지정합니다. `AMyCharacter` 생성자에서 Chapter 19의 19-5에서 본 `InitCapsuleSize` 줄 바로 아래에 한 줄을 추가합니다.

```cpp
// MyCharacter.cpp — 생성자 안
GetCapsuleComponent()->InitCapsuleSize(42.0f, 96.0f);
GetCapsuleComponent()->SetCollisionProfileName(TEXT("MyCharacter"));
```

#### 코드 해석

- 첫 줄은 이미 있던 줄입니다. 위치를 알려 주려고 같이 적었습니다.
- `SetCollisionProfileName`은 콜리전 프리셋을 이름으로 지정합니다. 블루프린트에서 캡슐 컴포넌트를 선택하고 **콜리전 프리셋**을 `MyCharacter`로 고르는 것과 같은 일입니다.
- 이름은 문자열로 찾으므로 프리셋 이름과 대소문자까지 똑같아야 합니다. 틀리면 컴파일 오류 없이 프리셋만 적용되지 않습니다.
- 생성자에 둔 값은 이 클래스의 기본값입니다. 부모가 `AMyCharacter`인 `BP_ThirdPersonCharacter`도 이 값을 물려받습니다.

빌드하고 에디터에서 `BP_ThirdPersonCharacter`를 연 뒤, 컴포넌트 탭에서 캡슐 컴포넌트를 선택합니다. 디테일 패널의 **콜리전 프리셋**이 `MyCharacter`로 보이면 성공입니다. 다른 프리셋이 보이면 블루프린트에서 값을 덮어쓴 것입니다. Chapter 19에서처럼 값 옆의 되돌리기 화살표를 눌러 C++ 기본값으로 되돌립니다.

### 23-5 C++에서 채널 이름 찾기

에디터에서는 `Attack`이라는 이름으로 보이지만, C++ 코드에는 `ECC_Attack` 같은 이름이 미리 있지 않습니다. 기본 채널은 `ECC_Visibility`, `ECC_Pawn`처럼 이름이 정해져 있지만, 프로젝트가 추가한 채널은 빈자리 번호로 저장되기 때문입니다.

엔진은 채널을 모두 32개까지 다루고, 그중 프로젝트가 추가할 수 있는 것은 18개입니다. 추가한 채널에는 `ECC_GameTraceChannel1`부터 `ECC_GameTraceChannel18`까지의 이름이 만든 순서대로 배정됩니다. 이름에 Trace가 들어 있지만 오브젝트 채널과 트레이스 채널이 같은 번호 줄을 나눠 씁니다.

| 만든 순서 | 에디터 이름 | 종류 | 내부 이름 |
|---|---|---|---|
| 1 | `MyCharacter` | 오브젝트 채널 | `ECC_GameTraceChannel1` |
| 2 | `Attack` | 트레이스 채널 | `ECC_GameTraceChannel2` |

어떤 이름이 배정됐는지는 프로젝트 폴더의 `Config/DefaultEngine.ini`에서 확인합니다. 메모장이나 Visual Studio로 열고 `DefaultChannelResponses`를 검색합니다.

```ini
+DefaultChannelResponses=(Channel=ECC_GameTraceChannel1,DefaultResponse=ECR_Block,bTraceType=False,bStaticObject=False,Name="MyCharacter")
+DefaultChannelResponses=(Channel=ECC_GameTraceChannel2,DefaultResponse=ECR_Ignore,bTraceType=True,bStaticObject=False,Name="Attack")
```

#### 코드 해석

- 한 줄이 채널 하나입니다. 23-4에서 프로젝트 세팅에 입력한 내용이 이 파일에 저장된 것입니다.
- `Channel`은 배정된 내부 이름, `Name`은 에디터에 보이는 이름입니다. 이 둘을 짝지어 읽습니다.
- `DefaultResponse`는 기본 반응입니다. `ECR_Block`은 블록, `ECR_Ignore`는 무시입니다.
- `bTraceType=True`이면 트레이스 채널, `False`이면 오브젝트 채널입니다.

`Attack` 채널은 `ECC_GameTraceChannel2`입니다. 숫자가 그대로 코드에 흩어져 있으면 읽기 어려우므로 `Practice.h`에 이름을 붙여 둡니다.

```cpp
// Practice.h — PLOG 매크로 아래
#define ECC_Attack ECC_GameTraceChannel2
```

#### 코드 해석

- `#define`은 컴파일 전에 `ECC_Attack`이라는 글자를 `ECC_GameTraceChannel2`로 바꿔 넣으라는 지시입니다. 코드에서는 뜻이 보이는 `ECC_Attack`만 씁니다.
- `Practice.h`는 Chapter 18에서 `PLOG` 매크로를 둔 프로젝트 공용 헤더입니다. 이 헤더를 포함한 파일이면 어디서나 `ECC_Attack`을 쓸 수 있고, Chapter 28의 히트스캔도 같은 이름을 씁니다.
- 번호가 바뀌면 이 한 줄만 고치면 됩니다. `ECC_GameTraceChannel2`를 여러 파일에 직접 적었다면 모두 찾아 고쳐야 합니다.

채널을 만든 순서가 다르면 번호가 다를 수 있습니다. 반드시 자신의 `DefaultEngine.ini`를 확인하고 적으세요. 번호를 잘못 적으면 컴파일은 되지만 다른 채널로 검사하게 되어, 23-6의 판정이 아무것도 맞히지 못하거나 엉뚱한 것을 맞힙니다.

### 23-6 공격 판정 함수

채널이 준비됐으니 실제로 칼 앞을 검사합니다. Chapter 22에서 `AttackHitCheck` 노티파이가 `OnAttackHitCheck` 델리게이트를 방송하게 만들었습니다. 칼이 앞을 지나가는 그 한 프레임에만 방송이 오므로, 캐릭터가 이 방송을 받아 그 순간에 판정하면 됩니다. Chapter 08의 Tick처럼 매 프레임 검사할 필요가 없습니다.

판정 방법은 반지름 50cm의 구체를 캐릭터 위치에서 앞으로 2m 쓸어 보는 것입니다. 23-3의 비교표에서 근접 공격에 스윕을 고른 이유 그대로입니다.

캐릭터 헤더에 추가합니다.

```cpp
// MyCharacter.h
private:
	void AttackCheck();

	UPROPERTY(EditAnywhere, Category = Attack)
	float AttackRange = 200.0f;

	UPROPERTY(EditAnywhere, Category = Attack)
	float AttackRadius = 50.0f;
```

#### 코드 해석

- `AttackCheck`는 판정 함수입니다. 델리게이트에서만 부르므로 `private`에 둡니다.
- `AttackRange`는 구체를 쓸어 갈 거리, `AttackRadius`는 구체의 반지름입니다. 단위는 언리얼 단위로 1이 1cm입니다.
- `EditAnywhere`를 붙였으므로 `BP_ThirdPersonCharacter`나 레벨에 놓인 캐릭터의 디테일 패널 **Attack** 항목에서 값을 바꿀 수 있습니다. 23-7에서 범위를 눈으로 보며 맞출 때 씁니다.

`PostInitializeComponents`에서 `MyAnim->OnMontageEnded.AddDynamic(...)` 줄 아래에 한 줄을 추가합니다.

```cpp
// MyCharacter.cpp — PostInitializeComponents 안
MyAnim->OnAttackHitCheck.AddUObject(this, &AMyCharacter::AttackCheck);
```

#### 코드 해석

- `OnAttackHitCheck`는 Chapter 22에서 `DECLARE_MULTICAST_DELEGATE`로 만든 일반 델리게이트입니다. `AddUObject`는 Chapter 22의 표에서 본 대로 일반 델리게이트에 `UObject`의 멤버 함수를 등록합니다.
- `AddDynamic`이 아닌 이유는 이 델리게이트가 다이내믹 델리게이트가 아니기 때문입니다. 그래서 `AttackCheck`에 `UFUNCTION()`을 붙이지 않아도 됩니다.
- 이 줄은 `MyAnim == nullptr`이면 `return`하는 검사보다 아래에 있어야 합니다. 위에 두면 애님 인스턴스가 없을 때 빈 포인터를 건드려 에디터가 멈춥니다.

판정 함수를 만듭니다.

```cpp
// MyCharacter.cpp
#include "Practice.h"

void AMyCharacter::AttackCheck()
{
	FHitResult HitResult;
	FCollisionQueryParams Params(NAME_None, false, this);

	const FVector Start = GetActorLocation();
	const FVector End = Start + GetActorForwardVector() * AttackRange;

	const bool bResult = GetWorld()->SweepSingleByChannel(
		HitResult,
		Start,
		End,
		FQuat::Identity,
		ECC_Attack,
		FCollisionShape::MakeSphere(AttackRadius),
		Params);

	if (bResult && HitResult.GetActor() != nullptr)
	{
		PLOG(Warning, TEXT("Hit Actor : %s"), *HitResult.GetActor()->GetName());
	}
}
```

#### 코드 해석

`SweepSingleByChannel`은 도형을 시작점에서 끝점까지 쓸어 처음 막힌 것 하나를 찾는 함수입니다. 닿은 것이 있으면 참을 돌려줍니다.

| 매개변수 | 넣은 값 | 의미 |
|---|---|---|
| `HitResult` | `HitResult` | 닿은 대상의 정보를 담아 올 구조체 |
| `Start` | 캐릭터 위치 | 쓸기 시작하는 위치 |
| `End` | 앞으로 `AttackRange`만큼 | 쓸기 끝나는 위치 |
| `Rot` | `FQuat::Identity` | 도형의 회전. 회전 없음 |
| `TraceChannel` | `ECC_Attack` | 검사에 쓸 트레이스 채널 |
| `CollisionShape` | 반지름 `AttackRadius`인 구체 | 쓸 도형 |
| `Params` | `Params` | 검사 옵션 |

- `#include "Practice.h"`는 23-5의 `ECC_Attack`과 Chapter 18의 `PLOG`를 쓰기 위한 것입니다. Chapter 19에서 이미 넣었다면 다시 넣지 않습니다.
- `FHitResult`는 결과를 담아 올 빈 구조체입니다. 함수가 참을 돌려주면 그 안에 맞은 액터, 맞은 지점(`ImpactPoint`), 맞은 면의 방향(`ImpactNormal`)이 채워집니다.
- `FCollisionQueryParams`의 세 값은 차례로 검사 이름표(`NAME_None`은 이름 없음), 복잡한 콜리전 사용 여부, 검사에서 제외할 액터입니다.
- 두 번째 값 `false`는 메시의 폴리곤 모양이 아니라 단순한 콜리전 도형으로 검사하라는 뜻입니다. 23-1에서 본 이유대로 훨씬 빠릅니다.
- 세 번째 값 `this`는 자기 자신을 빼라는 뜻입니다. 시작점이 내 캡슐 한가운데이고 내 캡슐도 `MyCharacter` 프리셋이라 `Attack`에 블록이므로, 빼지 않으면 자기 자신의 캡슐이 가장 먼저 닿아 버립니다.
- `GetActorForwardVector()`는 액터가 바라보는 방향을 가리키는 길이 1의 벡터입니다. 여기에 거리를 곱해 시작점에 더하면 앞쪽의 한 지점이 됩니다.
- `ECC_Attack` 자리에 `ECC_Visibility`를 넣으면 23-4 첫 문단에서 말한 대로 벽과 상자가 걸리고 캐릭터는 빠집니다.
- `Single`이므로 적이 둘 나란히 서 있어도 처음 막힌 하나만 맞습니다. 함수만 `SweepMultiByChannel`로 바꾸어도 결과는 같습니다. 지금 설정에서는 적이 `Attack`에 블록이라 `Multi`도 처음 막힌 적에서 멈추기 때문입니다. 여러 명을 한 번에 베려면 `SweepMultiByChannel`과 `TArray<FHitResult>`를 쓰고, `MyCharacter` 프리셋의 `Attack` 반응을 오버랩으로 바꿉니다.
- `HitResult.GetActor()`는 닿은 액터를 돌려줍니다. `bResult`가 참이어도 액터가 없는 콜리전에 닿을 수 있으므로 `nullptr`인지 함께 확인합니다.

테스트하려면 맞을 상대가 필요합니다.

1. 빌드하고 에디터로 돌아간다.
2. 콘텐츠 브라우저의 `ThirdPerson/Blueprints` 폴더에서 `BP_ThirdPersonCharacter`를 레벨에 하나 끌어다 놓는다.
3. 플레이해서 놓은 캐릭터 바로 앞에서 공격한다.
4. 허공을 향해, 벽을 향해 한 번씩 더 공격한다.

캐릭터 앞에서 공격했을 때 출력 로그에 `Hit Actor : BP_ThirdPersonCharacter_C_0`처럼 찍히고, 허공이나 벽을 칠 때는 찍히지 않으면 성공입니다. 벽은 `Attack` 채널에 대한 기본 반응이 무시이기 때문입니다.

로그가 전혀 찍히지 않을 때 확인할 곳은 다음과 같습니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 어디를 쳐도 로그가 없다 | `AttackCheck`가 불리지 않는다 | 함수 맨 위에 `PLOG_S(Warning);`을 넣어 본다. 안 찍히면 노티파이 이름(`AttackHitCheck`)과 `AddUObject` 등록을 확인한다 |
| 함수는 불리는데 맞지 않는다 | 상대 캡슐이 `Attack`을 무시한다 | 레벨에 놓은 캐릭터의 캡슐 프리셋이 `MyCharacter`인지 확인한다 |
| 함수는 불리는데 맞지 않는다 | `ECC_Attack` 번호가 틀렸다 | 23-5대로 `DefaultEngine.ini`의 번호와 대조한다 |
| 공격할 때마다 내 이름이 찍힌다 | 자기 자신이 판정에 걸린다 | `FCollisionQueryParams`의 세 번째 값에 `this`를 넣었는지 확인한다 |

### 23-7 디버그 드로잉

판정 범위가 눈에 보이지 않아서, 맞았는지 확인하려면 매번 로그 창을 봐야 합니다. 더 큰 문제는 빗나갔을 때 "범위가 짧아서인지, 방향이 틀려서인지, 채널 설정이 틀려서인지"를 로그만으로는 알 수 없다는 것입니다. 엔진은 개발 중에 선이나 도형을 화면에 임시로 그려 주는 **디버그 드로잉**(Debug Drawing) 기능을 제공합니다.

| 함수 | 그리는 것 | 쓰는 곳 |
|---|---|---|
| `DrawDebugLine` | 두 점을 잇는 선 | 라인 트레이스 (Chapter 28) |
| `DrawDebugSphere` | 구체 | 오버랩 검사 범위, 폭발 반경 |
| `DrawDebugCapsule` | 캡슐 | 스윕 범위, 캐릭터 크기 |
| `DrawDebugPoint` | 점 | 맞은 지점(`ImpactPoint`) |

구체가 앞으로 쓸고 지나간 자리는 양 끝이 둥근 막대, 곧 캡슐 모양입니다. 그래서 `DrawDebugCapsule`로 그립니다.

`MyCharacter.cpp` 위쪽에 헤더를 포함합니다.

```cpp
// MyCharacter.cpp — 위쪽 include 목록
#include "DrawDebugHelpers.h"
```

#### 코드 해석

- 디버그 드로잉 함수들이 선언된 헤더입니다. 빠뜨리면 `DrawDebugCapsule`을 찾을 수 없다는 컴파일 오류가 납니다.

`AttackCheck` 함수의 `SweepSingleByChannel` 호출 바로 아래, `if (bResult ...)` 위에 추가합니다.

```cpp
#if ENABLE_DRAW_DEBUG
	const FVector TraceVec = GetActorForwardVector() * AttackRange;
	const FVector Center = Start + TraceVec * 0.5f;
	const float HalfHeight = AttackRange * 0.5f + AttackRadius;
	const FQuat CapsuleRot = FRotationMatrix::MakeFromZ(TraceVec).ToQuat();
	const FColor DrawColor = bResult ? FColor::Green : FColor::Red;
	const float DebugLifeTime = 2.0f;

	DrawDebugCapsule(GetWorld(), Center, HalfHeight, AttackRadius, CapsuleRot, DrawColor, false, DebugLifeTime);
#endif
```

#### 코드 해석

- `#if ENABLE_DRAW_DEBUG`와 `#endif` 사이의 코드는 개발용 빌드에서만 포함됩니다. 배포용(Shipping) 빌드에서는 자동으로 빠지므로, 플레이어에게 판정 캡슐이 보일 일이 없습니다.
- `TraceVec`은 시작점에서 끝점까지의 벡터입니다. `End - Start`와 같은 값입니다.
- `Center`는 캡슐의 중심으로, 시작점과 끝점의 가운데입니다.
- `HalfHeight`는 캡슐 길이의 절반입니다. 쓴 거리의 절반에 구체 반지름을 더합니다. 반지름을 더하지 않으면 양 끝의 둥근 부분만큼 캡슐이 실제 판정보다 짧게 그려집니다.
- 캡슐은 기본적으로 세로로 서 있습니다. `FRotationMatrix::MakeFromZ(TraceVec)`는 캡슐의 세로 방향(Z축)이 공격 방향을 향하도록 눕히는 회전을 만듭니다. 이 회전을 빼면 캡슐이 캐릭터 앞에 똑바로 선 채로 그려집니다.
- `조건 ? A : B`는 조건이 참이면 A, 거짓이면 B를 고릅니다. 맞았으면 초록, 아니면 빨강으로 그립니다.
- `DrawDebugCapsule`의 마지막 두 값은 계속 남길지와 화면에 남아 있을 시간(초)입니다. `false`, `2.0f`이므로 2초 뒤에 사라집니다. `true`로 바꾸면 계속 쌓여 화면이 금방 지저분해집니다.

![앞에 선 캐릭터를 감싼 초록 디버그 캡슐과 허공으로 뻗은 빨간 디버그 캡슐: 1 상대 캐릭터를 맞혔을 때의 초록 캡슐, 2 허공을 쳤을 때의 빨간 캡슐](./img/23-debug-capsule.png)

플레이해서 공격합니다. 놓아 둔 캐릭터 앞에서 휘두르면 초록 캡슐이, 허공에 휘두르면 빨간 캡슐이 2초 동안 보이면 성공입니다.

범위를 조절해 봅니다.

1. 플레이를 끄고 `BP_ThirdPersonCharacter`를 연다.
2. 디테일 패널의 **Attack** 항목에서 `Attack Range`를 `300`, `Attack Radius`를 `80`으로 바꾸고 컴파일한다.
3. 다시 플레이해서 공격한다.

캡슐이 눈에 띄게 길고 굵어지면 성공입니다. 확인한 뒤 원래 값 `200`, `50`으로 되돌립니다. 캡슐이 캐릭터 발밑이나 머리 위에 그려진다면 `Start`가 캡슐 중심인 `GetActorLocation()`인지 확인합니다.

### 23-8 따라하기 — 공격 판정

1. `Lvl_ThirdPerson`에서 플레이하고 콘솔에 `show collision`을 입력해 캐릭터 캡슐과 벽의 콜리전을 확인한 뒤 끈다.
2. **편집 → 프로젝트 세팅 → 엔진 → 콜리전**을 연다.
3. 새 오브젝트 채널 `MyCharacter`(기본 반응 `Block`)를 만든다.
4. 새 트레이스 채널 `Attack`(기본 반응 `Ignore`)을 만든다.
5. 새 프리셋 `MyCharacter`를 만든다. 콜리전 켜짐 `Collision Enabled`, 오브젝트 타입 `MyCharacter`, Visibility는 무시, `Attack`을 포함한 나머지는 블록으로 한다.
6. `AMyCharacter` 생성자에 `SetCollisionProfileName(TEXT("MyCharacter"))`를 추가한다.
7. `Config/DefaultEngine.ini`에서 `Attack`의 내부 이름을 확인하고 `Practice.h`에 `#define ECC_Attack ...`을 적는다.
8. `MyCharacter.h`에 `AttackCheck`, `AttackRange`, `AttackRadius`를 선언한다.
9. `PostInitializeComponents`에서 `OnAttackHitCheck`에 `AttackCheck`를 `AddUObject`로 등록한다.
10. `AttackCheck`에서 `SweepSingleByChannel`로 앞쪽을 검사하고, 맞으면 `PLOG`로 액터 이름을 찍는다.
11. 빌드하고 `BP_ThirdPersonCharacter`의 캡슐 프리셋이 `MyCharacter`인지 확인한다.
12. 레벨에 `BP_ThirdPersonCharacter`를 하나 더 놓고, 그 앞·허공·벽을 각각 공격해 로그가 캐릭터 앞에서만 찍히는지 확인한다.
13. `DrawDebugHelpers.h`를 포함하고 `#if ENABLE_DRAW_DEBUG` 안에 `DrawDebugCapsule`을 추가한다.
14. 다시 공격해 맞았을 때 초록, 빗나갔을 때 빨강 캡슐이 보이는지 확인한다.
15. 프리셋 `MyCharacter`의 `Attack` 반응을 무시로 바꿔 같은 자리에서 공격해 보고, 캡슐이 빨강으로 바뀌는 것을 확인한 뒤 블록으로 되돌린다.

이제 칼에 누가 맞았는지 알 수 있으니, Chapter 24에서 맞은 액터의 체력을 깎고 쓰러뜨리는 데미지 처리와 게임 규칙을 만듭니다.

## 연습문제

### 1. 감지 영역과 캐릭터

캐릭터 캡슐(`MyCharacter` 프리셋, WorldDynamic에 블록)이 박스 콜리전(프리셋 `Custom`, 오브젝트 타입 WorldDynamic, MyCharacter 채널에 오버랩)으로 걸어 들어갑니다. 두 컴포넌트 모두 오버랩 이벤트 생성이 켜져 있습니다. 캐릭터가 막히는지 통과하는지, 어떤 이벤트가 오는지 23-2의 규칙을 근거로 쓰세요.

<details>
<summary>정답</summary>

통과하면서 BeginOverlap 이벤트가 옵니다. 캡슐 쪽 반응은 블록, 박스 쪽 반응은 오버랩이고, 결과는 약한 쪽인 오버랩을 따르기 때문입니다.

</details>

### 2. 벽이 맞는 버그

같은 팀원이 `Attack` 트레이스 채널을 만들 때 기본 반응을 `Block`으로 두었습니다. 그 뒤로 벽을 칠 때도 `Hit Actor` 로그가 찍히고, 벽 앞에 선 적은 맞지 않는 경우가 생겼습니다. 원인을 두 문장 이내로 쓰세요.

<details>
<summary>정답</summary>

기본 반응이 블록이라 벽·바닥 같은 기존 물체가 모두 `Attack`에 블록하게 되었습니다. `Single` 스윕은 처음 막힌 하나만 돌려주므로 적보다 가까운 벽이 먼저 걸립니다. 기본 반응을 `Ignore`로 바꾸고 맞아야 하는 대상만 블록으로 지정합니다.

</details>

### 3. this를 뺐을 때

`AttackCheck`에서 `FCollisionQueryParams Params(NAME_None, false, this);`를 `FCollisionQueryParams Params;`로 바꾸면 공격할 때 어떤 일이 생기는지 결과와 이유를 쓰세요.

<details>
<summary>정답</summary>

공격할 때마다 자기 자신의 이름이 로그에 찍힙니다. 스윕이 내 캡슐 한가운데에서 시작하고, 내 캡슐도 `MyCharacter` 프리셋이라 `Attack`에 블록이므로 가장 먼저 자기 자신에게 걸리기 때문입니다.

</details>

### 4. 두 명을 한 번에

적 두 명이 캐릭터 앞에 나란히 서 있는데 한 번 휘두를 때 한 명만 맞습니다. 이유를 한 문장으로 쓰고, 두 명 모두 맞히려면 어떤 함수로 바꿔야 하는지 이름만 쓰세요.

<details>
<summary>정답</summary>

`SweepSingleByChannel`은 처음 막힌 대상 하나만 돌려주기 때문입니다. `SweepMultiByChannel`로 바꾸고 결과를 `TArray<FHitResult>`로 받습니다. 이때 `Multi`도 처음 블록된 대상에서 멈추므로, 뒤쪽 적까지 받으려면 적의 `Attack` 반응을 오버랩으로 두는 방법도 함께 생각해야 합니다.

</details>

### 5. 라인 트레이스로 바꾸면

칼 판정의 `SweepSingleByChannel`을 같은 시작점과 끝점의 `LineTraceSingleByChannel`로 바꾸었습니다. 어떤 상황에서 맞아야 할 공격이 빗나가는지 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

적이 정면이 아니라 조금 옆에 서 있거나 칼끝에 옆구리만 걸칠 때 빗나갑니다. 선은 두께가 없어 정확히 선 위에 있는 것만 맞히지만, 반지름 50의 구체 스윕은 선 둘레 50cm 안을 모두 검사합니다.

</details>

---

[<< 이전 문서](./22-anim-montage-notify.md) / [다음 문서 >>](./24-damage-playerstate-gamemode.md)

[상위 문서로 돌아가기](./README.md)
