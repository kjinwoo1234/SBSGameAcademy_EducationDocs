# Chapter 22 애니메이션 몽타주·델리게이트·노티파이

> 이 장은 Chapter 21을 마친 뒤 합니다. Chapter 20의 `MyAnimInstance`·`ABP_MyAnim`과 Chapter 21에서 마네킹용으로 익스포트한 공격 시퀀스 `AS_Attack1`~`AS_Attack4`를 씁니다.

## 학습 목표

- 애니메이션 몽타주를 만들고 슬롯 노드를 거쳐 C++에서 재생할 수 있다.
- 싱글캐스트·멀티캐스트·다이내믹 델리게이트의 차이를 설명하고 상황에 맞는 것을 고를 수 있다.
- 델리게이트에 함수를 등록해 몽타주가 끝나는 시점을 전달받을 수 있다.
- 애니메이션 노티파이로 동작 중 특정 순간에 C++ 함수를 호출할 수 있다.
- 몽타주 섹션과 노티파이를 이용해 콤보 공격을 구현할 수 있다.

## 본문

### 22-1 애니메이션 몽타주

마우스를 클릭할 때마다 캐릭터가 검을 휘두르게 만들려고 합니다. 공격 동작은 네 개이고, 연달아 클릭하면 네 동작이 순서대로 이어지는 콤보 공격이 되어야 합니다. 클릭이 늦으면 콤보가 끊기고 처음부터 다시 시작합니다.

Chapter 20의 스테이트 머신으로도 만들 수 있습니다. 공격 스테이트 네 개를 추가하고 서로 화살표로 이으면 됩니다. 하지만 동작이 추가될 때마다 스테이트와 화살표가 늘어나 스테이트 머신이 금방 복잡해집니다. 게다가 스테이트 머신은 "속도가 0보다 크면 달리기"처럼 **상태를 보고 스스로 판단**하는 구조입니다. 공격은 상태가 아니라 "지금 클릭했다"는 **사건**이라서 이 구조와 잘 맞지 않습니다. 공격 중인지 나타내는 변수를 만들고, 트랜지션 룰에서 그 변수를 보고, 공격이 끝나면 다시 변수를 끄는 일을 모두 손으로 해야 합니다.

**애니메이션 몽타주**(Animation Montage)는 스테이트 머신과 따로, 코드에서 "지금 이 동작을 재생해"라고 명령해서 끼워 넣는 애니메이션 애셋입니다. 몽타주는 영화에서 여러 장면을 잘라 붙여 새 장면을 만드는 기법의 이름입니다. 애니메이션 몽타주도 여러 시퀀스를 잘라 붙여 하나로 묶습니다.

| 비교 | 스테이트 머신 (Chapter 20) | 애니메이션 몽타주 |
|---|---|---|
| 재생을 결정하는 쪽 | 애님 그래프가 트랜지션 룰을 보고 스스로 | C++나 블루프린트가 명령할 때 |
| 어울리는 동작 | 멈춤, 걷기, 달리기, 점프처럼 계속 이어지는 상태 | 공격, 구르기, 피격, 재장전처럼 한 번 하고 끝나는 동작 |
| 동작이 늘어날 때 | 스테이트와 화살표가 함께 늘어난다 | 몽타주 안에 구간을 더하면 된다 |
| 끝났는지 알기 | 변수를 직접 관리해야 한다 | 끝날 때 엔진이 알려 준다 (22-7) |

두 가지는 함께 씁니다. 스테이트 머신이 평소 움직임을 맡고, 몽타주는 필요할 때만 그 위에 잠깐 덮어씌워집니다.

### 22-2 몽타주 애셋 만들기

몽타주는 특정 스켈레톤용 애셋입니다. Chapter 21에서 공격 동작을 마네킹 스켈레톤용으로 익스포트해 둔 것도 이 때문입니다. 팔라딘 스켈레톤용 원본 시퀀스는 마네킹 몽타주에 넣을 수 없습니다.

1. 콘텐츠 브라우저를 우클릭해 **애니메이션 → 애니메이션 몽타주**를 누른다.
2. 스켈레톤으로 `SK_Mannequin`을 고르고 이름을 `AM_Attack`으로 짓는다.
3. 더블클릭해 몽타주 에디터를 연다.
4. 타임라인 위쪽 **몽타주** 트랙에 `Default`라는 **섹션**이 하나 있다. 클릭하면 디테일 패널에 **섹션 이름** 칸이 나온다. 이름을 `Attack1`로 바꾼다.
5. 애셋 브라우저에서 Chapter 21에서 익스포트한 공격 시퀀스 `Paladin/Retargeted/AS_Attack1`~`AS_Attack4` 네 개를 번호 순서대로 타임라인으로 끌어다 놓는다.

![몽타주 에디터: 몽타주 트랙의 Attack1 섹션, 슬롯 트랙에 지그재그로 놓인 AS_Attack1부터 AS_Attack4, 아래쪽 노티파이 트랙](./img/22-montage-editor.png)

몽타주 에디터는 애니메이션 시퀀스 에디터와 비슷하지만 타임라인에 트랙이 더 있습니다.

| 구역 | 하는 일 |
|---|---|
| 몽타주 트랙 (맨 위) | 섹션 이름표가 붙는 곳. 섹션을 추가하고 이름을 바꾼다 |
| 슬롯 트랙 | 끌어다 놓은 시퀀스가 놓이는 곳. 트랙 이름은 기본으로 `DefaultGroup.DefaultSlot`이다 |
| 타이밍 트랙 | 섹션 시작과 노티파이가 놓인 시점을 번호 표시로 보여 준다 |
| 노티파이 트랙 | 동작 중 특정 시점에 신호를 보낼 표시(노티파이)를 꽂는 곳. 트랙 이름은 `1`, `2`로 붙는다 (22-8) |
| 애셋 브라우저 | 이 스켈레톤으로 재생할 수 있는 시퀀스 목록 |
| 몽타주 섹션 탭 | 섹션끼리 다음 섹션으로 이어지는지 연결을 보고 고치는 곳 (22-9) |

**섹션**(Section)은 몽타주 안에서 이름을 붙여 구분한 구간입니다. 지금은 `Attack1` 섹션 하나에 동작 네 개가 모두 들어 있어서, 재생 버튼을 누르면 네 동작이 처음부터 끝까지 이어서 재생됩니다. 프리뷰의 마네킹이 검을 네 번 휘두르면 성공입니다.

애셋 브라우저에 공격 시퀀스가 보이지 않으면 몽타주의 스켈레톤이 시퀀스의 스켈레톤과 다른 것입니다. Chapter 21의 IK 리타기터로 익스포트한 시퀀스인지, 몽타주를 만들 때 `SK_Mannequin`을 골랐는지 확인합니다.

### 22-3 공격 입력 만들기

공격은 클릭으로 시작합니다. Chapter 19에서 점프 입력이 `IA_Jump` → `IMC_Default` → `BindAction` 순서로 연결되어 있던 것을 보았습니다. 공격도 같은 세 단계로 추가합니다.

1. `콘텐츠/Input`에 입력 액션 `IA_Attack`을 만든다. 값 타입은 `Digital (bool)`이다.
2. `IMC_Default`를 열어 매핑을 추가하고 `IA_Attack`에 **왼쪽 마우스 버튼**을 연결한다.
3. 캐릭터 헤더에 액션 변수와 함수를 추가한다.

```cpp
// MyCharacter.h
UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Input, meta = (AllowPrivateAccess = "true"))
UInputAction* AttackAction;

void Attack();
```

#### 코드 해석

- `AttackAction`은 Chapter 19의 `JumpAction`, `MoveAction`과 같은 모양입니다. 어떤 입력 액션 애셋을 쓸지는 코드에 적지 않고 블루프린트 디테일 패널에서 고르게 `EditAnywhere`를 붙였습니다.
- `AllowPrivateAccess`는 `private` 구역에 둔 변수라도 블루프린트에서 읽게 허락하는 표시입니다. 템플릿의 다른 액션 변수와 같은 구역에 두면 됩니다.
- `Attack`은 입력에서만 호출하는 함수라 `UFUNCTION()`이 없어도 됩니다. `BindAction`은 함수 주소를 직접 받기 때문입니다.

4. `SetupPlayerInputComponent`의 다른 `BindAction` 아래에 한 줄을 추가한다.

```cpp
// MyCharacter.cpp
EnhancedInputComponent->BindAction(AttackAction, ETriggerEvent::Started, this, &AMyCharacter::Attack);
```

#### 코드 해석

- 시점을 `Started`로 했으므로 버튼을 누른 순간 한 번만 `Attack`이 호출됩니다.
- `Triggered`로 바꾸면 누르고 있는 동안 매 프레임 호출됩니다. 버튼을 꾹 누르고 있기만 해도 콤보가 이어지는 다른 게임이 됩니다.

5. 함수 본문을 만들고 우선 로그만 찍는다.

```cpp
void AMyCharacter::Attack()
{
	PLOG_S(Warning);
}
```

#### 코드 해석

- `PLOG_S`는 Chapter 18에서 `Practice.h`에 만든 매크로로, 호출된 함수 이름과 줄 번호를 출력 로그에 찍습니다. `MyCharacter.cpp` 위쪽에 `#include "Practice.h"`가 있어야 합니다.
- 재생 코드를 넣기 전에 입력부터 확인하는 단계입니다. 나중에 동작이 안 나올 때 입력 문제인지 애니메이션 문제인지 나눠서 찾을 수 있습니다.

6. 빌드하고 `BP_ThirdPersonCharacter`의 디테일 패널에서 **Attack Action**에 `IA_Attack`을 지정한다.
7. 플레이해서 클릭할 때마다 출력 로그에 `AMyCharacter::Attack` 로그가 한 줄씩 찍히면 성공입니다.

로그가 찍히지 않으면 6번의 **Attack Action** 칸이 비어 있지 않은지, `IMC_Default`에 매핑을 추가한 뒤 저장했는지 확인합니다.

### 22-4 몽타주 재생 함수

몽타주를 재생하는 함수는 캐릭터가 아니라 애님 인스턴스에 있습니다. 메시가 지금 어떤 포즈를 낼지 계산하는 것이 애님 인스턴스의 일이고, 몽타주도 그 계산에 끼어드는 동작이기 때문입니다. Chapter 20에서 만든 `MyAnimInstance`에 재생 함수를 추가합니다.

```cpp
// MyAnimInstance.h 의 클래스 안
public:
	void PlayAttackMontage();

private:
	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = Attack, meta = (AllowPrivateAccess = "true"))
	UAnimMontage* AttackMontage;
```

#### 코드 해석

- `AttackMontage`에 어떤 몽타주를 넣을지는 `ABP_MyAnim`에서 고릅니다. 코드에 애셋 경로를 적지 않아도 되고, 몽타주를 바꿀 때 다시 빌드하지 않아도 됩니다.
- `EditDefaultsOnly`는 클래스 디폴트에서만 고칠 수 있게 합니다. 애님 인스턴스는 레벨에 놓는 물건이 아니므로 `EditAnywhere`일 필요가 없습니다.
- `PlayAttackMontage`는 캐릭터가 불러야 하므로 `public`에 둡니다.

```cpp
// MyAnimInstance.cpp
void UMyAnimInstance::PlayAttackMontage()
{
	if (AttackMontage == nullptr)
	{
		return;
	}

	if (Montage_IsPlaying(AttackMontage))
	{
		return;
	}

	Montage_Play(AttackMontage, 1.0f);
}
```

#### 코드 해석

- 첫 번째 `if`는 몽타주가 지정되지 않았을 때 재생을 시도하지 않게 막습니다. 이 검사가 없어도 엔진이 멈추지는 않지만, 몽타주를 지정하지 않은 실수를 찾기 어려워집니다.
- `Montage_IsPlaying(몽타주)`는 그 몽타주가 재생 중이면 참을 돌려줍니다. 재생 중에 또 재생하면 동작이 처음으로 튀므로 막습니다. 이 `if`를 빼고 연타하면 첫 동작의 앞부분만 계속 반복됩니다.
- `Montage_Play(몽타주, 재생 속도)`가 실제 재생 명령입니다. 속도를 `1.5f`로 바꾸면 1.5배 빠르게 휘두릅니다. 재생에 성공하면 몽타주 길이(초)를, 실패하면 `0`을 돌려줍니다.

빌드한 뒤 `ABP_MyAnim`을 열고 툴바의 **클래스 디폴트**를 눌러 디테일 패널의 **Attack** 분류에서 **Attack Montage**에 `AM_Attack`을 지정합니다.

### 22-5 슬롯 노드

재생 명령을 내려도 애님 그래프가 몽타주를 받아 줄 자리가 없으면 화면에 나타나지 않습니다. 애님 그래프의 마지막 `Output Pose`로 들어가는 포즈는 지금 스테이트 머신이 만든 것 하나뿐이기 때문입니다. 몽타주가 끼어들 자리를 **슬롯**(Slot)이라고 합니다. 22-2 표의 슬롯 트랙 이름 `DefaultSlot`이 바로 이 자리의 이름입니다.

1. `ABP_MyAnim`의 애님 그래프에서 스테이트 머신과 `Output Pose` 사이의 선을 끊는다.
2. 우클릭해 `slot`을 검색하고 **Slot 'DefaultSlot'** 노드를 만든다.
3. 스테이트 머신 → 슬롯 → `Output Pose` 순서로 연결하고 컴파일한다.

![스테이트 머신, Slot 'DefaultSlot', Output Pose가 순서대로 연결된 ABP_MyAnim 애님 그래프](./img/22-slot-node.png)

#### 노드 해석

- 슬롯 노드는 평소에는 왼쪽에서 들어온 동작을 그대로 통과시키고, 몽타주가 재생되는 동안에는 몽타주 동작으로 바꿔 내보냅니다.
- 스테이트 머신 뒤에 두었으므로 서 있든 달리든 어떤 상황에서도 공격 동작이 나옵니다. 몽타주가 끝나면 다시 스테이트 머신의 동작으로 자연스럽게 섞여 돌아갑니다.
- 슬롯 이름이 몽타주의 슬롯 트랙 이름과 같아야 합니다. 몽타주의 슬롯 트랙을 다른 이름으로 바꿨다면 슬롯 노드의 디테일 패널에서도 같은 이름을 골라야 합니다.

이제 캐릭터의 `Attack`에서 재생 함수를 호출합니다.

```cpp
// MyCharacter.cpp
#include "MyAnimInstance.h"

void AMyCharacter::Attack()
{
	UMyAnimInstance* AnimInstance = Cast<UMyAnimInstance>(GetMesh()->GetAnimInstance());
	if (AnimInstance != nullptr)
	{
		AnimInstance->PlayAttackMontage();
	}
}
```

#### 코드 해석

- `GetMesh()`는 캐릭터의 스켈레탈 메시 컴포넌트를, `GetAnimInstance()`는 그 메시가 쓰는 애님 인스턴스를 가져옵니다.
- `GetAnimInstance()`가 돌려주는 타입은 엔진의 `UAnimInstance*`입니다. 우리가 만든 `PlayAttackMontage`를 부르려면 `Cast<UMyAnimInstance>`로 바꿔야 합니다. 메시의 애님 클래스가 `ABP_MyAnim`이 아니면 캐스트 결과가 `nullptr`이 되어 아무 일도 하지 않습니다.
- `#include "MyAnimInstance.h"`가 없으면 `UMyAnimInstance`를 모른다는 컴파일 오류가 납니다.

빌드하고 플레이해서 클릭하면 공격 동작 네 개가 이어서 재생되면 성공입니다. 달리면서 클릭해도 공격 동작이 나옵니다. 다만 몸 전체가 몽타주로 바뀌므로 달리던 다리도 멈춘 채 미끄러져 갑니다. 상체만 따로 섞는 방법은 이 과정에서 다루지 않습니다.

클릭해도 아무 동작이 없으면 다음 순서로 찾습니다.

| 확인할 것 | 증상 | 고치는 법 |
|---|---|---|
| 출력 로그 | 22-3의 로그도 안 찍힌다 | 입력 연결 문제. 22-3을 다시 본다 |
| `ABP_MyAnim` 클래스 디폴트 | **Attack Montage** 칸이 비어 있다 | `AM_Attack`을 지정한다 |
| 애님 그래프 | 슬롯 노드가 없거나 `Output Pose`와 이어져 있지 않다 | 스테이트 머신 → 슬롯 → `Output Pose`로 잇고 컴파일한다 |
| `BP_ThirdPersonCharacter`의 메시 | **애님 클래스**가 `ABP_MyAnim`이 아니다 | Chapter 20처럼 `ABP_MyAnim`을 지정한다 |

### 22-6 델리게이트

지금은 애님 인스턴스가 "재생 중이면 무시"를 판단합니다. 그런데 공격 중인지는 캐릭터도 알아야 합니다. 공격 중에는 이동을 막거나 다른 행동을 못 하게 해야 하기 때문입니다. 캐릭터가 Chapter 15의 `Tick`처럼 매 프레임 "아직 재생 중이야?"라고 물어볼 수도 있지만, 대부분의 프레임에서 대답은 "아니"이거나 "아직"입니다. 몽타주가 끝났을 때 애님 인스턴스가 캐릭터에게 알려 주는 편이 낫습니다.

같은 문제를 Chapter 13에서 블루프린트로 풀었습니다. **이벤트 디스패처**(Event Dispatcher)를 만들어 두고, 소식을 듣고 싶은 블루프린트가 자기 이벤트를 **바인드**(Bind)하면, 일이 일어났을 때 디스패처를 **호출**(Call)하는 것만으로 바인드한 이벤트가 모두 실행되었습니다. 호출하는 쪽은 누가 바인드했는지 몰랐습니다.

C++에서 같은 일을 하는 도구가 **델리게이트**(Delegate)입니다. 델리게이트는 "이 일이 일어나면 불러 줄 함수"를 등록해 두는 목록입니다. 사실 블루프린트의 이벤트 디스패처도 내부에서는 델리게이트로 만들어져 있습니다.

| 하는 일 | 블루프린트 이벤트 디스패처 (Chapter 13) | C++ 델리게이트 |
|---|---|---|
| 만들기 | 내 블루프린트 패널에서 **이벤트 디스패처** 추가 | `DECLARE_..._DELEGATE` 매크로로 타입을 만들고 변수 선언 |
| 듣기 등록 | `Bind Event to ...` 노드에 커스텀 이벤트 연결 | `AddDynamic`, `AddUObject`, `AddLambda` 같은 함수 |
| 알리기 | `Call ...` 노드 | `Broadcast()` (싱글캐스트는 `Execute()`) |
| 등록 해제 | `Unbind Event from ...` 노드 | `RemoveDynamic`, `Remove` 같은 함수 |

순서는 디스패처와 똑같습니다.

1. 캐릭터가 애님 인스턴스의 델리게이트에 자기 함수를 등록한다.
2. 몽타주가 끝나면 애님 인스턴스가 델리게이트를 실행한다.
3. 등록되어 있던 캐릭터의 함수가 호출된다.

언리얼 C++의 델리게이트는 "함수를 몇 개 등록할 수 있는가"와 "블루프린트에서 쓸 수 있는가"에 따라 종류가 나뉩니다.

| 종류 | 선언 매크로 | 등록할 수 있는 함수 수 | 실행 | 블루프린트에서 | 쓰는 곳 |
|---|---|---|---|---|---|
| **싱글캐스트**(Single-cast) | `DECLARE_DELEGATE` | 하나. 새로 등록하면 앞의 것이 지워진다 | `Execute()`, `ExecuteIfBound()` | 못 쓴다 | 결과를 받을 함수가 하나뿐인 콜백. 반환값도 받을 수 있다 |
| **멀티캐스트**(Multicast) | `DECLARE_MULTICAST_DELEGATE` | 여러 개 | `Broadcast()` | 못 쓴다 | C++ 클래스끼리 소식을 알릴 때 |
| **다이내믹**(Dynamic) | `DECLARE_DYNAMIC_DELEGATE`, `DECLARE_DYNAMIC_MULTICAST_DELEGATE` | 앞의 둘과 같다 (이름에 `MULTICAST`가 있으면 여러 개) | `Execute()` / `Broadcast()` | 쓸 수 있다. 멀티캐스트는 `UPROPERTY(BlueprintAssignable)`을 붙이면 이벤트 디스패처처럼 바인드할 수 있다 | 블루프린트에도 알려야 할 때 |

다이내믹 델리게이트는 함수를 주소가 아니라 **이름**으로 기억합니다. 그래서 블루프린트에서도 쓸 수 있고 저장도 되지만, 등록할 함수에 반드시 `UFUNCTION()`이 붙어 있어야 하고 실행이 조금 느립니다. 블루프린트가 알 필요 없는 소식은 일반(다이내믹이 아닌) 델리게이트로 충분합니다.

매개변수가 있으면 매크로 이름 뒤에 `_OneParam`, `_TwoParams`처럼 개수를 붙입니다. 세 종류를 선언해 보면 차이가 보입니다.

```cpp
// 예시 — 이 장의 프로젝트에 넣지 않아도 된다
DECLARE_DELEGATE_RetVal(bool, FCanAttackDelegate);
DECLARE_MULTICAST_DELEGATE_OneParam(FOnComboChangedDelegate, int32);
DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FOnHPChangedDelegate, float, NewHP);

UPROPERTY(BlueprintAssignable)
FOnHPChangedDelegate OnHPChanged;
```

#### 코드 해석

- 첫 줄은 `bool`을 돌려주는 싱글캐스트 델리게이트 타입 `FCanAttackDelegate`를 만듭니다. 함수가 하나뿐이니 "공격해도 되는가?"처럼 대답 하나를 받는 데 쓸 수 있습니다. 멀티캐스트는 함수가 여러 개라 누구의 대답을 쓸지 정할 수 없으므로 반환값을 가질 수 없습니다.
- 둘째 줄은 `int32` 하나를 넘기는 멀티캐스트 타입입니다. 일반 델리게이트는 매개변수의 **타입만** 씁니다.
- 셋째 줄의 다이내믹 델리게이트는 타입과 함께 **이름**(`NewHP`)도 씁니다. 블루프린트 노드의 핀 이름으로 쓰이기 때문입니다. 이름을 빼면 컴파일 오류가 납니다.
- `UPROPERTY(BlueprintAssignable)`을 붙인 다이내믹 멀티캐스트 변수는 블루프린트에서 Chapter 13의 이벤트 디스패처와 똑같이 `Bind Event to OnHPChanged` 노드로 바인드할 수 있습니다. Chapter 25에서 체력바 위젯이 체력 변화를 들을 때 이 모양을 씁니다.
- 타입 이름은 언리얼 규칙대로 `F`로 시작하고, 관례상 `Delegate`나 `Signature`로 끝냅니다.

### 22-7 몽타주가 끝나면 알려 받기

애님 인스턴스에는 몽타주가 끝나면 실행되는 `OnMontageEnded` 델리게이트가 이미 있습니다. 엔진 헤더 `AnimInstance.h`에서 이 델리게이트는 다음과 같이 선언되어 있습니다.

```cpp
// AnimInstance.h (엔진 코드, 고치지 않는다)
DECLARE_DYNAMIC_MULTICAST_DELEGATE_TwoParams(FOnMontageEndedMCDelegate, UAnimMontage*, Montage, bool, bInterrupted);

UPROPERTY(BlueprintAssignable)
FOnMontageEndedMCDelegate OnMontageEnded;
```

#### 코드 해석

- 22-6 표의 다이내믹 멀티캐스트입니다. 블루프린트의 애님 그래프에서도 이 소식을 받을 수 있도록 엔진이 다이내믹으로 만들어 두었습니다.
- 매개변수가 `UAnimMontage*`와 `bool` 두 개입니다. 여기에 등록할 함수도 똑같이 이 두 매개변수를 받아야 합니다. 개수나 타입이 다르면 등록하는 줄에서 컴파일 오류가 납니다.
- 다이내믹이므로 등록할 함수에는 `UFUNCTION()`이 필요하고, 등록은 `AddDynamic`으로 합니다.

캐릭터 헤더에 추가합니다.

```cpp
// MyCharacter.h
public:
	virtual void PostInitializeComponents() override;

private:
	UFUNCTION()
	void OnAttackMontageEnded(UAnimMontage* Montage, bool bInterrupted);

	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Attack, meta = (AllowPrivateAccess = "true"))
	bool bIsAttacking = false;

	UPROPERTY()
	class UMyAnimInstance* MyAnim;
```

#### 코드 해석

- `OnAttackMontageEnded`의 매개변수는 22-7의 `FOnMontageEndedMCDelegate` 선언과 똑같이 맞췄습니다. 이름은 자유롭게 지어도 되지만 타입과 순서는 같아야 합니다.
- `UFUNCTION()`은 다이내믹 델리게이트에 등록하기 위해 붙였습니다. 빼면 빌드는 되어도 플레이할 때 함수를 이름으로 찾지 못해 등록이 실패하고, 출력 로그에 오류가 찍힙니다.
- `VisibleInstanceOnly`는 레벨에 놓인 인스턴스의 디테일 패널에서만 보이게 하는 지정자입니다. 플레이 중 값이 바뀌는 것을 확인할 때 씁니다.
- `class UMyAnimInstance*`의 `class`는 헤더를 포함하지 않고 "이런 클래스가 있다"고만 알리는 표기입니다. 헤더끼리 서로 포함하는 일을 줄여 줍니다. 실제로 함수를 부르는 `.cpp`에서는 22-5에서 넣은 `#include "MyAnimInstance.h"`가 필요합니다.
- `MyAnim`에 `UPROPERTY()`를 붙이면 엔진이 이 포인터를 추적합니다. 언리얼 객체를 가리키는 멤버 포인터에는 습관처럼 붙입니다.

```cpp
// MyCharacter.cpp
void AMyCharacter::PostInitializeComponents()
{
	Super::PostInitializeComponents();

	MyAnim = Cast<UMyAnimInstance>(GetMesh()->GetAnimInstance());
	if (MyAnim != nullptr)
	{
		MyAnim->OnMontageEnded.AddDynamic(this, &AMyCharacter::OnAttackMontageEnded);
	}
}

void AMyCharacter::Attack()
{
	if (bIsAttacking || MyAnim == nullptr)
	{
		return;
	}

	MyAnim->PlayAttackMontage();
	bIsAttacking = true;
}

void AMyCharacter::OnAttackMontageEnded(UAnimMontage* Montage, bool bInterrupted)
{
	bIsAttacking = false;
}
```

#### 코드 해석

- `PostInitializeComponents`는 Chapter 17의 표에서 본 대로 컴포넌트 준비가 끝난 뒤 호출됩니다. 메시 컴포넌트가 애님 인스턴스를 만든 뒤이므로 애님 인스턴스를 변수에 담아 두고 델리게이트에 등록하기 좋은 시점입니다. 생성자에서 하면 애님 인스턴스가 아직 없어 `nullptr`이 됩니다.
- `AddDynamic(대상 객체, 함수 주소)`가 등록입니다. Chapter 13의 `Bind Event to ...` 노드에 커스텀 이벤트를 연결한 것과 같습니다. `this`는 "이 캐릭터의 함수를 불러 달라"는 뜻입니다.
- `MyAnim`을 멤버 변수에 담아 두었으므로 `Attack`에서 매번 `GetMesh()->GetAnimInstance()`와 캐스트를 반복하지 않아도 됩니다. 22-5의 `Attack`을 이 코드로 바꿉니다.
- `bInterrupted`는 몽타주가 끝까지 재생되지 않고 중간에 끊겼을 때 참입니다. 지금은 끝났든 끊겼든 공격 상태를 풀면 되므로 쓰지 않습니다.
- `Attack`의 첫 `if`가 공격 중 클릭을 무시합니다. 이제 캐릭터가 공격 상태를 직접 알고 있으므로 같은 판단을 애님 인스턴스에 묻지 않아도 됩니다.
- `OnMontageEnded`는 이 애님 인스턴스에서 재생한 **모든** 몽타주가 끝날 때 방송됩니다. 지금은 몽타주가 `AM_Attack` 하나뿐이라 괜찮지만, 피격 몽타주 같은 것을 더하면 `Montage` 매개변수로 어떤 몽타주가 끝났는지 구분해야 합니다.

빌드하고 플레이한 뒤 다음 순서로 확인합니다.

1. 키보드 `F8`을 눌러 캐릭터에서 빠져나온 뒤 아웃라이너에서 플레이 중인 캐릭터를 선택한다.
2. 디테일 패널에서 **Is Attacking**을 찾는다.
3. 클릭하면 체크가 켜지고, 공격 동작 네 개가 끝나면 꺼지면 성공입니다. 공격 중에 연타해도 동작이 처음으로 튀지 않습니다.

체크가 켜진 채 꺼지지 않으면 등록이 실패한 것입니다. `OnAttackMontageEnded` 위에 `UFUNCTION()`이 있는지, 출력 로그에 델리게이트 바인딩 오류가 없는지 확인합니다.

### 22-8 애니메이션 노티파이

검을 휘두르는 동작에서 실제로 적이 맞는 순간은 검이 앞을 지나가는 때입니다. 클릭한 순간도, 몽타주가 끝난 순간도 아닙니다. 클릭 뒤 몇 초가 지나면 판정하도록 타이머를 쓸 수도 있지만, 재생 속도를 바꾸거나 동작을 다른 것으로 바꾸면 시간을 다시 재야 합니다. 시간이 아니라 **동작 위의 위치**에 표시를 해 두어야 합니다.

**애니메이션 노티파이**(Anim Notify)는 애니메이션 타임라인 위에 꽂아 두는 표시입니다. 재생이 그 지점을 지나가면 애님 인스턴스에 신호가 갑니다. 재생 속도를 두 배로 해도 표시는 동작의 같은 자리에 있으므로 신호도 검이 앞을 지나는 순간에 옵니다.

노티파이는 만드는 방법에 따라 세 가지가 있습니다.

| 종류 | 만드는 법 | 받는 쪽 | 쓰는 곳 |
|---|---|---|---|
| 새 노티파이 (이름만 있는 노티파이) | **노티파이 추가 → 새 노티파이** | 애님 인스턴스의 `AnimNotify_이름` 함수, 애님 블루프린트의 같은 이름 이벤트 | 게임 코드에 "지금"을 알릴 때. 아래에서 쓰는 방식 |
| 노티파이 클래스 | `UAnimNotify`를 상속한 클래스. 엔진에 소리 재생(`UAnimNotify_PlaySound`) 같은 것이 들어 있다 | 노티파이 클래스 자신 | 발소리, 이펙트처럼 어느 캐릭터에나 똑같이 할 일 |
| 노티파이 스테이트 | `UAnimNotifyState`를 상속한 클래스 | 노티파이 스테이트 자신 (시작·매 프레임·끝) | 검 궤적처럼 한 순간이 아니라 구간이 필요한 일 |

1. `AM_Attack`을 열고 아래쪽 **노티파이** 트랙에서 첫 번째 공격의 검이 앞을 지나는 지점을 우클릭한다. 프리뷰를 멈추고 타임라인을 끌어 가며 검이 몸 앞에 오는 프레임을 찾으면 된다.
2. **노티파이 추가 → 새 노티파이**를 누르고 이름을 `AttackHitCheck`로 짓는다.
3. 나머지 세 공격에도 같은 이름의 노티파이를 꽂는다. 두 번째부터는 목록에서 `AttackHitCheck`를 고르면 된다.

![AttackHitCheck 노티파이: 1 노티파이 트랙, 2 첫 공격에서 팔을 앞으로 뻗은 프레임에 꽂힌 AttackHitCheck, 3 나머지 공격의 AttackHitCheck 세 개](./img/22-notify-attackhitcheck.png)

엔진은 노티파이를 지날 때 애님 인스턴스에서 `AnimNotify_노티파이이름`이라는 함수를 찾아 호출합니다. 다이내믹 델리게이트처럼 **이름으로** 찾기 때문에 반드시 `UFUNCTION()`이 붙어 있어야 합니다.

```cpp
// MyAnimInstance.h 의 클래스 안
private:
	UFUNCTION()
	void AnimNotify_AttackHitCheck();
```

#### 코드 해석

- 함수 이름은 `AnimNotify_` 뒤에 노티파이 이름을 **글자 그대로** 붙입니다. `AnimNotify_AttackHitChek`처럼 글자 하나만 빠져도 호출되지 않고, 오류도 나지 않습니다. 대소문자는 가리지 않습니다.
- `UFUNCTION()`을 빼면 함수가 리플렉션 정보에 등록되지 않아 엔진이 이름으로 찾지 못합니다. 역시 오류 없이 조용히 호출되지 않습니다.
- 매개변수는 없습니다. 엔진은 매개변수 없는 함수를 부르도록 정해져 있습니다.
- 엔진이 리플렉션으로 부르므로 `private`에 두어도 됩니다. 다른 클래스가 직접 부를 일이 없으니 감춰 둡니다.

```cpp
// MyAnimInstance.cpp
#include "Practice.h"

void UMyAnimInstance::AnimNotify_AttackHitCheck()
{
	PLOG_S(Warning);
}
```

#### 코드 해석

- 아직 판정은 하지 않고 노티파이가 제때 오는지만 로그로 확인합니다. 실제 판정은 Chapter 23에서 이 자리에 연결합니다.
- `PLOG_S`를 쓰려면 Chapter 18의 `Practice.h`를 포함해야 합니다.

빌드하고 공격하면 동작 하나마다 로그가 한 줄씩, 검이 앞을 지나는 순간마다 모두 네 줄 찍히면 성공입니다. 로그가 하나도 찍히지 않으면 함수 이름의 철자와 `UFUNCTION()`을 먼저 확인합니다.

같은 신호는 블루프린트로도 받을 수 있습니다. `ABP_MyAnim`의 이벤트 그래프에서 우클릭해 `AttackHitCheck`를 검색하면 **AnimNotify_AttackHitCheck** 이벤트 노드가 나옵니다. C++ 함수와 블루프린트 이벤트를 둘 다 만들면 둘 다 호출됩니다. 이 과정에서는 C++ 쪽만 씁니다.

### 22-9 섹션 나누기

지금은 `Attack1` 섹션 하나에 동작 네 개가 들어 있어서, 한 번 클릭하면 네 동작이 끝까지 재생됩니다. 콤보를 만들려면 공격 하나하나를 따로 재생하고, 다음 공격으로 넘어갈지를 그때그때 정할 수 있어야 합니다. 그래서 동작마다 섹션을 나눕니다.

1. `AM_Attack`의 몽타주 트랙에서 두 번째 공격이 시작되는 지점을 우클릭해 **새 몽타주 섹션**을 누르고 이름을 `Attack2`로 짓는다.
2. 같은 방법으로 `Attack3`, `Attack4`를 만든다.
3. 에디터 오른쪽 아래 **몽타주 섹션** 탭을 연다. 섹션들이 서로 이어져 있다.
4. **지우기**를 눌러 모든 연결을 끊는다. 끊으면 섹션마다 `프리뷰 [Attack1]`처럼 한 줄씩 따로 놓인다.

![몽타주 트랙의 Attack1부터 Attack4 섹션과, 오른쪽 몽타주 섹션 탭에 서로 이어지지 않고 한 줄씩 따로 놓인 Attack1부터 Attack4](./img/22-montage-sections-unlinked.png)

섹션이 이어져 있으면 한 섹션이 끝난 뒤 다음 섹션으로 자동으로 넘어갑니다. 연결을 끊으면 섹션 하나가 끝나는 순간 몽타주가 끝납니다. 다음 섹션으로 갈지는 이제 코드가 정합니다.

| 섹션 연결 | 한 번 클릭했을 때 | 콤보 코드가 하는 일 |
|---|---|---|
| 이어져 있다 (기본) | 네 동작이 모두 재생된다 | 할 일이 없다. 클릭과 상관없이 끝까지 간다 |
| 끊었다 | 첫 동작만 재생되고 몽타주가 끝난다 | 예약이 있을 때만 다음 섹션으로 옮긴다 |

섹션 이름은 코드에서 `"Attack" + 숫자`로 만들어 찾습니다. `Attack 2`처럼 띄어 쓰거나 `Atack2`처럼 철자가 다르면 코드가 섹션을 찾지 못하고 콤보가 넘어가지 않습니다. 대소문자는 가리지 않아 `attack2`는 찾습니다.

다음 공격으로 넘어갈지 판단할 시점도 노티파이로 표시합니다.

5. 노티파이 트랙 이름 옆 메뉴에서 **노티파이 트랙 추가**를 눌러 두 번째 트랙을 만든다. 판정용과 콤보용 노티파이가 한 줄에 섞이지 않게 나누는 것이다.
6. 새 트랙에서 첫 번째 공격의 휘두르기가 끝나갈 무렵을 우클릭해 `NextAttackCheck` 노티파이를 꽂는다.
7. 두 번째, 세 번째 공격에도 꽂는다. 네 번째 공격은 다음 콤보가 없으므로 꽂지 않는다.
8. `NextAttackCheck` 노티파이를 하나씩 선택하고 디테일 패널의 **카테고리 → 이벤트**를 펼치고 **몽타주 틱 타입**을 `Branching Point`로 바꾼다. 이벤트는 처음에 접혀 있다. 바꾸면 노티파이 앞에 화살표 아이콘이 붙는다.

![콤보 노티파이 트랙: 1 AttackHitCheck가 있는 노티파이 트랙 1, 2 NextAttackCheck 세 개가 있는 노티파이 트랙 2, 3 디테일 패널의 몽타주 틱 타입 Branching Point](./img/22-notify-tracks-combo.png)

| 몽타주 틱 타입 | 신호를 받는 방식 | 쓰는 곳 |
|---|---|---|
| `Queued` | 조금 늦게 전달될 수 있다 | 소리, 이펙트처럼 약간 늦어도 되는 것 |
| `Branching Point` | 정확히 그 프레임에 전달된다 | 섹션을 바꾸는 것처럼 타이밍이 중요한 것 |

`Queued`로 두면 신호가 애니메이션 갱신이 끝난 뒤 모아서 전달됩니다. 그 사이에 섹션이 이미 끝나 버리면 다음 섹션으로 옮기는 명령이 늦어, 콤보가 가끔 끊기거나 동작이 한 프레임 튀어 보입니다. 섹션을 옮기는 노티파이는 `Branching Point`로 둡니다.

노티파이를 꽂는 위치가 곧 "콤보 입력을 받아 주는 마감 시간"입니다. 동작 앞쪽에 꽂으면 빨리 클릭해야 하고, 끝쪽에 꽂으면 여유가 생깁니다. 손맛을 조절하는 값이므로 플레이해 보며 옮겨 봅니다.

### 22-10 콤보 공격 구현

콤보의 규칙을 정리합니다.

- 공격 중에 클릭하면 "다음 공격 예약"으로 기록해 둔다.
- `NextAttackCheck` 시점에 예약이 있으면 다음 섹션으로 넘어간다.
- 예약이 없으면 섹션이 끝나며 몽타주가 끝나고 콤보가 초기화된다.

이 규칙에서 노티파이 신호를 받는 것은 애님 인스턴스지만, 콤보 번호와 예약을 아는 것은 캐릭터입니다. 애님 인스턴스가 캐릭터 함수를 직접 부르게 만들면 애님 인스턴스가 `AMyCharacter`를 알아야 해서, 같은 `ABP_MyAnim`을 다른 캐릭터에 쓸 수 없게 됩니다. 그래서 애님 인스턴스는 22-6의 델리게이트로 "신호가 왔다"고 방송만 하고, 캐릭터가 그 방송을 듣게 합니다. Chapter 13에서 디스패처를 호출하는 블루프린트가 듣는 쪽을 몰랐던 것과 같습니다.

애님 인스턴스에 섹션 이동 함수와 직접 만든 델리게이트를 추가합니다.

```cpp
// MyAnimInstance.h — UCLASS() 위
DECLARE_MULTICAST_DELEGATE(FOnNextAttackCheckDelegate);
DECLARE_MULTICAST_DELEGATE(FOnAttackHitCheckDelegate);
```

#### 코드 해석

- `DECLARE_MULTICAST_DELEGATE(타입이름)`은 매개변수 없는 멀티캐스트 델리게이트 타입을 만드는 매크로입니다. 22-6 표의 둘째 줄입니다.
- 블루프린트가 들을 일이 없는 C++끼리의 소식이므로 다이내믹이 아닌 일반 델리게이트를 골랐습니다. 등록할 함수에 `UFUNCTION()`이 없어도 되고 람다도 등록할 수 있습니다.
- 멀티캐스트로 만든 이유는 나중에 듣는 쪽이 늘어날 수 있어서입니다. 예를 들어 `OnAttackHitCheck`는 Chapter 23에서 캐릭터의 판정 함수가 듣는데, 나중에 효과음을 내는 컴포넌트도 함께 들을 수 있습니다.
- 매크로는 타입을 만드는 것이라 클래스 바깥, `UCLASS()` 위에 씁니다. 변수는 다음 블록처럼 클래스 안에 선언합니다.

```cpp
// MyAnimInstance.h 의 클래스 안
public:
	void JumpToAttackMontageSection(int32 NewSection);

	FOnNextAttackCheckDelegate OnNextAttackCheck;
	FOnAttackHitCheckDelegate OnAttackHitCheck;

private:
	UFUNCTION()
	void AnimNotify_NextAttackCheck();

	FName GetAttackMontageSectionName(int32 Section);
```

#### 코드 해석

- `OnNextAttackCheck`와 `OnAttackHitCheck`는 캐릭터가 등록해야 하므로 `public`에 둡니다. Chapter 13에서 다른 블루프린트가 바인드하려면 디스패처가 보여야 했던 것과 같습니다.
- 일반 델리게이트 변수에는 `UPROPERTY()`를 붙이지 않습니다. 리플렉션에 등록되지 않는 타입이라 붙이면 컴파일 오류가 납니다.
- `AnimNotify_NextAttackCheck`는 22-9에서 꽂은 노티파이 이름과 글자가 같아야 하고, `AnimNotify_AttackHitCheck`처럼 `UFUNCTION()`이 필요합니다.
- `GetAttackMontageSectionName`은 클래스 안에서만 쓰는 도우미 함수라 `private`에 둡니다.

```cpp
// MyAnimInstance.cpp
void UMyAnimInstance::PlayAttackMontage()
{
	if (AttackMontage != nullptr)
	{
		Montage_Play(AttackMontage, 1.0f);
	}
}

void UMyAnimInstance::JumpToAttackMontageSection(int32 NewSection)
{
	Montage_JumpToSection(GetAttackMontageSectionName(NewSection), AttackMontage);
}

void UMyAnimInstance::AnimNotify_AttackHitCheck()
{
	OnAttackHitCheck.Broadcast();
}

void UMyAnimInstance::AnimNotify_NextAttackCheck()
{
	OnNextAttackCheck.Broadcast();
}

FName UMyAnimInstance::GetAttackMontageSectionName(int32 Section)
{
	return FName(*FString::Printf(TEXT("Attack%d"), Section));
}
```

#### 코드 해석

- `PlayAttackMontage`에서 22-4의 `Montage_IsPlaying` 검사를 뺐습니다. 공격 중인지는 이제 캐릭터의 `bIsAttacking`이 판단하므로, 애님 인스턴스는 명령받으면 재생만 합니다. 판단하는 곳이 두 군데면 둘이 어긋날 때 원인을 찾기 어렵습니다.
- `Montage_JumpToSection(섹션 이름, 몽타주)`는 재생 위치를 그 섹션의 시작으로 옮깁니다. 같은 몽타주 안에서 옮기는 것이라 몽타주가 끝난 것으로 치지 않고, `OnMontageEnded`도 방송되지 않습니다. 이름이 맞는 섹션이 없으면 아무 일도 하지 않습니다.
- `AnimNotify_AttackHitCheck`는 22-8의 로그 대신 `OnAttackHitCheck`를 방송하도록 바꿨습니다. 판정은 Chapter 23에서 캐릭터가 이 방송을 듣고 합니다.
- `Broadcast()`는 델리게이트에 등록된 함수를 모두 호출합니다. Chapter 13의 `Call` 노드와 같고, 방송국이 여러 텔레비전에 한꺼번에 영상을 내보내는 것과 같습니다. 아무도 등록하지 않았으면 아무 일도 일어나지 않을 뿐 오류는 나지 않습니다.
- `GetAttackMontageSectionName`은 숫자 `2`를 받으면 `Attack2`라는 이름을 만들어 돌려줍니다. `FString::Printf`로 글자를 만들고 `FName`으로 바꿉니다. 섹션 이름은 `FName`으로 찾기 때문입니다.
- 애님 인스턴스는 노티파이가 왔다는 사실을 방송할 뿐, 누가 듣고 무엇을 하는지는 모릅니다. 캐릭터 클래스를 전혀 몰라도 되므로 두 클래스가 서로 얽히지 않습니다.

캐릭터에 콤보 상태 변수와 함수를 추가합니다.

```cpp
// MyCharacter.h
private:
	void AttackStartComboState();
	void AttackEndComboState();

	bool bCanNextCombo = false;
	bool bIsComboInputOn = false;
	int32 CurrentCombo = 0;
	int32 MaxCombo = 4;
```

#### 코드 해석

- 콤보 하나를 변수 네 개로 나타냅니다.

| 변수 | 뜻 | 참이 되는 때 / 바뀌는 때 |
|---|---|---|
| `bCanNextCombo` | 지금 다음 공격 예약을 받아도 되는가 | 섹션이 시작될 때 참, `NextAttackCheck`에서 거짓 |
| `bIsComboInputOn` | 다음 공격이 예약되었는가 | 예약을 받을 수 있을 때 클릭하면 참 |
| `CurrentCombo` | 지금 몇 번째 공격인가 | 0은 공격 안 함, 1~4는 섹션 번호 |
| `MaxCombo` | 섹션 수 | `AM_Attack`의 섹션 수와 같게 4 |

- 화면에서 확인할 일이 없어 `UPROPERTY()`를 붙이지 않았습니다. 플레이 중 값을 보고 싶으면 `bIsAttacking`처럼 `UPROPERTY(VisibleInstanceOnly)`를 붙입니다.

```cpp
// MyCharacter.cpp
void AMyCharacter::PostInitializeComponents()
{
	Super::PostInitializeComponents();

	MyAnim = Cast<UMyAnimInstance>(GetMesh()->GetAnimInstance());
	if (MyAnim == nullptr)
	{
		return;
	}

	MyAnim->OnMontageEnded.AddDynamic(this, &AMyCharacter::OnAttackMontageEnded);

	MyAnim->OnNextAttackCheck.AddLambda([this]()
	{
		bCanNextCombo = false;

		if (bIsComboInputOn)
		{
			AttackStartComboState();
			MyAnim->JumpToAttackMontageSection(CurrentCombo);
		}
	});
}

void AMyCharacter::Attack()
{
	if (MyAnim == nullptr)
	{
		return;
	}

	if (bIsAttacking)
	{
		if (bCanNextCombo)
		{
			bIsComboInputOn = true;
		}
	}
	else
	{
		AttackStartComboState();
		MyAnim->PlayAttackMontage();
		MyAnim->JumpToAttackMontageSection(CurrentCombo);
		bIsAttacking = true;
	}
}

void AMyCharacter::OnAttackMontageEnded(UAnimMontage* Montage, bool bInterrupted)
{
	bIsAttacking = false;
	AttackEndComboState();
}

void AMyCharacter::AttackStartComboState()
{
	bCanNextCombo = true;
	bIsComboInputOn = false;
	CurrentCombo = FMath::Clamp(CurrentCombo + 1, 1, MaxCombo);
}

void AMyCharacter::AttackEndComboState()
{
	bIsComboInputOn = false;
	bCanNextCombo = false;
	CurrentCombo = 0;
}
```

#### 코드 해석

- `PostInitializeComponents`는 22-7의 것에 `OnNextAttackCheck` 등록을 더한 것입니다. `MyAnim`이 없으면 등록할 곳이 없으므로 먼저 `return`합니다.
- `AddLambda`는 이름 없는 함수인 **람다**(Lambda)를 델리게이트에 등록합니다. 따로 멤버 함수를 만들 만큼 길지 않은 처리를 그 자리에 바로 씁니다. `[this]`는 람다 안에서 이 캐릭터의 멤버 변수와 함수를 쓰겠다는 표시이고, 빼면 `bCanNextCombo` 같은 멤버를 쓸 수 없어 컴파일 오류가 납니다.
- `OnNextAttackCheck`는 일반 멀티캐스트 델리게이트라 `AddLambda`를 쓸 수 있습니다. 다이내믹 델리게이트인 `OnMontageEnded`에는 람다를 등록할 수 없습니다. 람다에는 이름이 없어 이름으로 찾을 수 없기 때문입니다.
- 람다는 `NextAttackCheck` 시점에 먼저 `bCanNextCombo`를 거짓으로 만들어 예약 접수를 닫습니다. 예약이 있으면 콤보 번호를 올리고 그 번호의 섹션으로 넘어갑니다. 예약이 없으면 아무것도 하지 않고, 섹션이 끝나면서 `OnAttackMontageEnded`가 호출되어 콤보가 초기화됩니다.
- `Attack`은 공격 중이 아니면 콤보 1번을 시작하고, 공격 중이면 다음 공격을 예약합니다. 예약은 `bCanNextCombo`가 참일 때만 받으므로 `NextAttackCheck`가 지난 늦은 클릭은 무시됩니다.
- 처음 공격할 때 `JumpToAttackMontageSection(1)`을 부르는 것은 `Attack1`이 몽타주의 맨 앞이라 없어도 같은 결과지만, "몇 번 섹션을 재생하는가"를 코드에 분명히 적어 둔 것입니다.
- `AttackStartComboState`는 콤보 번호를 하나 올리고 다음 예약을 받을 준비를 합니다. `FMath::Clamp(값, 최소, 최대)`는 값을 범위 안으로 가둡니다. 혹시 4번 다음에 또 올리려 해도 `Attack5`처럼 없는 섹션 번호가 되지 않게 막습니다.
- `AttackEndComboState`는 모든 콤보 변수를 처음 상태로 되돌립니다. 몽타주가 끝날 때 한 곳에서만 부르므로 초기화가 빠질 일이 없습니다.

두 번 클릭해 2타에서 멈추는 경우를 순서대로 따라가면 변수는 다음처럼 바뀝니다.

| 순간 | `CurrentCombo` | `bCanNextCombo` | `bIsComboInputOn` | 일어나는 일 |
|---|---|---|---|---|
| 첫 클릭 | 1 | 참 | 거짓 | `Attack1` 재생 시작 |
| `Attack1` 중 두 번째 클릭 | 1 | 참 | 참 | 다음 공격 예약 |
| `Attack1`의 `NextAttackCheck` | 2 | 참 | 거짓 | 예약이 있으므로 `Attack2`로 이동 |
| `Attack2`의 `NextAttackCheck` | 2 | 거짓 | 거짓 | 예약이 없으므로 아무것도 안 함 |
| `Attack2` 섹션 끝 | 0 | 거짓 | 거짓 | 몽타주 끝, `OnAttackMontageEnded`가 초기화 |

빌드하고 플레이합니다. 한 번 클릭하면 첫 공격만, 타이밍에 맞춰 연달아 클릭하면 네 번째 공격까지 이어지면 성공입니다. 네 번째 공격이 끝난 뒤 다시 클릭하면 첫 공격부터 시작합니다.

자주 하는 실수는 다음과 같습니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 한 번 클릭했는데 네 동작이 모두 나온다 | 몽타주 섹션 링크가 남아 있다 | 22-9의 **지우기**를 다시 한다 |
| 연타해도 첫 공격만 나온다 | `AnimNotify_NextAttackCheck`의 철자가 노티파이 이름과 다르거나 `UFUNCTION()`이 없다 | 노티파이 이름과 함수 이름을 맞춘다 |
| 연타하면 같은 동작이 다시 처음부터 나온다 | 섹션 이름이 `Attack2`가 아니어서 `Montage_JumpToSection`이 실패했다 | 섹션 이름을 띄어쓰기·철자까지 맞춘다 |
| 콤보가 가끔 끊긴다 | `NextAttackCheck`의 몽타주 틱 타입이 `Queued`다 | `Branching Point`로 바꾼다 |

### 22-11 델리게이트 등록 방법 정리

등록 함수는 델리게이트 종류와 등록하려는 것에 따라 고릅니다. 22-7과 22-10에서 앞의 두 가지를 썼습니다.

| 등록 함수 | 등록하는 것 | 조건 | 해제 |
|---|---|---|---|
| `AddDynamic(객체, &클래스::함수)` | 멤버 함수 | 다이내믹 델리게이트 전용. 함수에 `UFUNCTION()` 필요 | `RemoveDynamic(객체, &클래스::함수)` |
| `AddLambda([this]() { ... })` | 람다 | 일반 델리게이트 전용 | 등록할 때 돌려받은 핸들로 `Remove(핸들)` |
| `AddUObject(객체, &클래스::함수)` | 멤버 함수 | 일반 델리게이트 전용. `UFUNCTION()` 없어도 된다 | `RemoveAll(객체)` 또는 `Remove(핸들)` |

싱글캐스트 델리게이트는 `Add` 대신 `Bind`로 시작하는 같은 이름의 함수(`BindUObject`, `BindLambda`, 다이내믹은 `BindDynamic`)를 씁니다. 함수가 하나뿐이므로 해제는 `Unbind()` 하나입니다.

**다이내믹 델리게이트**는 블루프린트에서도 쓸 수 있도록 리플렉션에 등록되는 델리게이트이고, 엔진의 `OnMontageEnded`가 여기에 해당합니다. 우리가 `DECLARE_MULTICAST_DELEGATE`로 만든 것은 C++에서만 쓰는 일반 델리게이트입니다. `AddUObject`는 Chapter 23에서 `OnAttackHitCheck`에 판정 함수를 등록할 때 씁니다.

`AddUObject`와 `AddDynamic`은 등록한 객체가 사라지면 엔진이 알아채고 호출하지 않습니다. `AddLambda`에 `[this]`를 넘긴 람다는 그렇지 않아서, 캐릭터가 먼저 사라지고 방송이 오면 없는 객체를 건드려 엔진이 멈출 수 있습니다. 지금은 애님 인스턴스가 캐릭터의 메시 안에 있어 둘이 함께 사라지므로 괜찮습니다. 서로 수명이 다른 객체 사이에서는 `AddUObject`를 쓰거나, 객체를 함께 넘기는 `AddWeakLambda(this, [this]() { ... })`를 씁니다.

### 22-12 따라하기 — 콤보 공격

1. `SK_Mannequin` 스켈레톤으로 `AM_Attack` 몽타주를 만들고 `AS_Attack1`~`AS_Attack4` 네 개를 순서대로 넣는다. 첫 섹션 이름을 `Attack1`로 바꾼다.
2. `IA_Attack` 입력 액션을 만들어 `IMC_Default`에 왼쪽 마우스 버튼으로 매핑하고, `BindAction`으로 `Attack` 함수에 연결한다. 클릭할 때 로그가 찍히는지 확인한다.
3. `MyAnimInstance`에 `AttackMontage` 변수와 `PlayAttackMontage`를 추가하고, `ABP_MyAnim` 클래스 디폴트에 `AM_Attack`을 지정한다.
4. `ABP_MyAnim`의 애님 그래프에 **Slot 'DefaultSlot'** 노드를 스테이트 머신과 `Output Pose` 사이에 넣는다. 클릭하면 공격이 재생되는지 확인한다.
5. 캐릭터의 `PostInitializeComponents`에서 `OnMontageEnded`에 `OnAttackMontageEnded`를 `AddDynamic`으로 등록하고 `bIsAttacking`을 관리한다.
6. 플레이 중 `F8`로 빠져나와 캐릭터를 선택하고, 디테일 패널의 **Is Attacking**이 공격 동안만 켜지는지 본다.
7. 첫 번째 노티파이 트랙에 `AttackHitCheck` 노티파이 네 개를 꽂고 `AnimNotify_AttackHitCheck`의 로그가 네 번 찍히는지 확인한다.
8. 몽타주 트랙에 `Attack2`~`Attack4` 섹션을 만들고 **몽타주 섹션** 탭에서 **지우기**를 누른다.
9. 두 번째 노티파이 트랙에 `NextAttackCheck` 노티파이 세 개를 꽂고 몽타주 틱 타입을 `Branching Point`로 바꾼다.
10. `MyAnimInstance`에 `OnNextAttackCheck`, `OnAttackHitCheck` 델리게이트와 섹션 이동 함수를 추가한다.
11. 캐릭터에 콤보 변수 네 개와 `AttackStartComboState`, `AttackEndComboState`를 추가하고 `OnNextAttackCheck`에 람다를 등록한다.
12. 한 번 클릭하면 1타만, 박자에 맞춰 연타하면 4타까지 이어지는지 확인한다.

`AttackHitCheck` 시점에 방송되는 `OnAttackHitCheck`를 받아 실제로 적이 맞았는지 판정하는 방법은 Chapter 23에서 콜리전과 함께 다룹니다.

## 연습문제

### 1. 공격 동작이 안 나온다

클릭하면 출력 로그에 `PlayAttackMontage`까지 호출된 것이 확인되는데 캐릭터는 공격 동작을 하지 않습니다. `ABP_MyAnim`의 애님 그래프에서 무엇을 확인해야 하는지 노드 이름과 이유를 한두 문장으로 쓰세요.

<details>
<summary>정답</summary>

**Slot 'DefaultSlot'** 노드가 스테이트 머신과 `Output Pose` 사이에 연결되어 있는지 확인합니다. 몽타주는 슬롯 노드를 통해서만 최종 포즈에 끼어들 수 있어서, 슬롯 노드가 없으면 재생 명령이 성공해도 화면에는 스테이트 머신의 동작만 나옵니다.

</details>

### 2. 조용히 호출되지 않는 노티파이

`AnimNotify_AttackHitCheck` 함수 위의 `UFUNCTION()`을 지우고 빌드했습니다. 빌드는 성공합니다. 공격하면 어떻게 되는지와 그 이유를, 엔진이 함수를 찾는 방식을 넣어 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

로그가 하나도 찍히지 않습니다. 엔진은 노티파이를 지날 때 `AnimNotify_노티파이이름` 함수를 **이름으로** 찾는데, `UFUNCTION()`이 없으면 리플렉션에 등록되지 않아 찾지 못하기 때문입니다. 오류도 나지 않으므로 노티파이가 안 오면 철자와 `UFUNCTION()`부터 확인합니다.

</details>

### 3. 늦은 클릭

3타를 휘두르는 중, `NextAttackCheck` 노티파이가 이미 지난 뒤에 클릭했습니다. 어떤 일이 일어나는지 `bCanNextCombo`와 `CurrentCombo`의 값을 넣어 설명하세요.

<details>
<summary>정답</summary>

`NextAttackCheck` 람다가 `bCanNextCombo`를 거짓으로 바꿔 두었으므로 `Attack`은 `bIsComboInputOn`을 켜지 않고 클릭을 무시합니다. 예약이 없으니 `Attack3` 섹션이 끝나면서 몽타주가 끝나고, `OnAttackMontageEnded` → `AttackEndComboState`가 `CurrentCombo`를 0으로 되돌립니다. 다음 클릭은 1타부터 시작합니다.

</details>

### 4. 4타에도 노티파이를 꽂으면

실수로 네 번째 공격에도 `NextAttackCheck` 노티파이를 꽂았습니다. 4타 중에도 계속 박자에 맞춰 연타하면 어떻게 되는지 결과와 이유를 쓰세요.

<details>
<summary>정답</summary>

4타가 끝날 무렵 다시 예약이 처리되어 4타가 처음부터 또 재생되고, 연타하는 동안 4타가 계속 반복됩니다. `AttackStartComboState`의 `FMath::Clamp`가 `CurrentCombo`를 `MaxCombo`인 4에 가두므로 `JumpToAttackMontageSection(4)`가 다시 불리기 때문입니다. 없는 `Attack5`로 가지는 않지만 콤보가 끝나지 않습니다.

</details>

### 5. 어떤 델리게이트를 쓸까

캐릭터의 체력이 바뀔 때 블루프린트로 만든 체력바 위젯이 Chapter 13의 이벤트 디스패처처럼 `Bind Event to ...` 노드로 소식을 받게 하려고 합니다. 새 체력 값 하나를 넘길 때, 델리게이트 선언 매크로 이름과 변수에 붙일 지정자를 쓰고, 일반 멀티캐스트 델리게이트로는 왜 안 되는지 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

`DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam`으로 선언하고 변수에 `UPROPERTY(BlueprintAssignable)`을 붙입니다. 일반 멀티캐스트 델리게이트는 리플렉션에 등록되지 않아 `UPROPERTY`를 붙일 수 없고 블루프린트에서 보이지 않기 때문입니다.

</details>

---

[<< 이전 문서](./21-mixamo-retargeting.md) / [다음 문서 >>](./23-collision-damage-trace.md)

[상위 문서로 돌아가기](./README.md)
