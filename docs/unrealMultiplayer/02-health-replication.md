# Chapter 02 체력 리플리케이션

> 이 장은 Chapter 01을 마친 뒤 합니다. Chapter 01의 `Replicated`, `DOREPLIFETIME`, PIE 설정과 언리얼 엔진 과정 Chapter 29의 `UHealthComponent`, `WBP_HealthBar`, 피격 플래시를 씁니다.

## 학습 목표

- 체력을 서버에서만 바꿔야 하는 이유를 두 창의 어긋남으로 설명할 수 있다.
- 컴포넌트 리플리케이션을 켜고 `HasAuthority` 가드로 체력 변경을 서버에만 둘 수 있다.
- `ReplicatedUsing`과 RepNotify로 복제된 체력을 클라이언트의 체력바와 피격 플래시에 반영할 수 있다.
- 체력 관련 코드가 서버, 소유 클라이언트, 다른 클라이언트 중 어디에서 실행되는지 표로 정리할 수 있다.
- 어떤 값을 복제하고 어떤 값을 복제하지 않을지 기준을 들어 고를 수 있다.

## 본문

### 02-1 두 창에서 체력이 어긋난다

언리얼 엔진 과정 Chapter 29에서 완성한 게임은 혼자 하는 게임으로 만들었습니다. 체력이 줄어드는 길은 `ApplyDamage → OnTakeAnyDamage → HandleTakeAnyDamage → ReduceHealth` 하나뿐이고, 이 길은 피해를 준 코드가 실행된 컴퓨터 안에서만 일어납니다. 컴퓨터가 두 대가 되면 이 길이 어느 컴퓨터에서 실행되는지가 중요해집니다.

먼저 고치기 전의 상태를 눈으로 확인합니다.

1. 툴바의 재생 버튼 옆 점 세 개 메뉴에서 **플레이어 수**를 `2`, **넷 모드**를 **Play As Listen Server**로 한다(Chapter 01의 01-3).
2. 재생 버튼을 누르고, 창 제목에 `Server`가 붙은 창(호스트)과 `Client`가 붙은 창(클라이언트)을 나란히 놓는다.
3. 아래 표의 순서대로 해 보고 두 창을 비교한다.

| 한 일 | 호스트 창 | 클라이언트 창 |
|---|---|---|
| 클라이언트 창에서 `H`를 누른다(Chapter 25의 자기 데미지 키) | 변화 없음 | 변화 없음 |
| 호스트 창에서 클라이언트 캐릭터를 쏜다 | 맞은 캐릭터가 번쩍인다 | 체력바가 그대로이고 번쩍이지도 않는다 |
| 클라이언트 캐릭터가 함정(`BP_Trap`)을 밟는다 | 클라이언트 캐릭터가 번쩍인다 | 체력바가 그대로이고 번쩍이지도 않는다 |
| 클라이언트 창에서 적(`BP_Enemy`)을 두 번 쏜다 | 적이 번쩍이지도 않고 멀쩡하다 | 적이 번쩍이지도 않고 멀쩡하다 |

![1 호스트 창, 2 클라이언트 창, 3 호스트 창에서 번쩍이는 클라이언트 캐릭터, 4 클라이언트 창에서 그대로인 체력바](./img/02-before-fix-two-windows.png)

어긋나는 이유는 컴퓨터마다 같은 캐릭터의 **복사본**이 따로 있고, 체력도 복사본마다 자기 `CurrentHealth`에 따로 들어 있기 때문입니다. 다만 엔진이 한쪽은 이미 막고 있습니다. 캐릭터 같은 폰은 서버가 아닌 컴퓨터에서 `TakeDamage`가 불리면 피해를 받지 않고 바로 `0`을 돌려주므로 `OnTakeAnyDamage`가 방송되지 않습니다. 그래서 클라이언트에서 누른 `H` 키와 클라이언트가 쏜 총은 클라이언트의 복사본에 `ApplyDamage`를 불러도 어느 창에서도 아무 일이 없습니다. 호스트가 쏜 총은 호스트에서 실행되니 호스트의 복사본만 깎이고 번쩍입니다. 함정은 두 컴퓨터 모두에서 오버랩이 일어나지만 피해는 호스트의 복사본에만 들어갑니다. 호스트에서 줄어든 체력이 클라이언트로 전달되지 않으니, 맞은 사람의 창에서는 체력바도 그대로이고 번쩍이지도 않습니다.

값이 어긋나는 것보다 더 큰 문제도 있습니다. 클라이언트가 자기 체력을 마음대로 바꿀 수 있다면, 클라이언트 프로그램을 고쳐 체력이 줄지 않게 하는 것도 가능해집니다. Chapter 01에서 배운 원칙대로 고칩니다.

1. 맞았는지 판정하고 체력을 바꾸는 일은 서버만 한다.
2. 바뀐 체력은 리플리케이션으로 클라이언트에 전달된다.
3. 클라이언트는 전달받은 값을 화면에 보여 주기만 한다.

고친 뒤의 흐름은 아래와 같습니다.

```text
서버: ApplyDamage → OnTakeAnyDamage → ReduceHealth → CurrentHealth 감소 → OnHealthChanged 방송
                                                          │
                                                          └─ 복제 ─→ 클라이언트: OnRep_CurrentHealth → OnHealthChanged 방송
```

### 02-2 서버에서만 체력 바꾸기

먼저 "서버만 체력을 바꾼다"를 코드로 강제합니다. 지금 코드가 서버에서 실행되는지는 `HasAuthority()`로 확인합니다. 이 액터에 대한 최종 권한(**오소리티**, Authority)이 이 컴퓨터에 있으면 참을 돌려줍니다. 서버에서 스폰되어 복제된 액터라면 서버에서만 참입니다.

| 실행되는 곳 | 클라이언트 캐릭터의 `HasAuthority()` | 호스트 캐릭터의 `HasAuthority()` |
|---|---|---|
| 서버(호스트 창) | 참 | 참 |
| 소유 클라이언트(클라이언트 창의 내 캐릭터) | 거짓 | — |
| 다른 클라이언트(클라이언트 창에 보이는 호스트 캐릭터) | — | 거짓 |

리슨 서버의 호스트는 서버이면서 화면이 있는 플레이어이기도 합니다. 그래서 호스트 창에서는 모든 액터가 오소리티입니다. 롤을 로그로 확인하는 방법은 Chapter 04에서 자세히 다룹니다.

`HealthComponent.cpp`의 세 함수를 고칩니다.

```cpp
// HealthComponent.cpp
void UHealthComponent::BeginPlay()
{
	Super::BeginPlay();

	AActor* Owner = GetOwner();
	if (Owner == nullptr || !Owner->HasAuthority())
	{
		return;
	}

	CurrentHealth = MaxHealth;
	Owner->OnTakeAnyDamage.AddDynamic(this, &UHealthComponent::HandleTakeAnyDamage);
}

void UHealthComponent::ReduceHealth(float Amount, AController* DamageInstigator)
{
	if (!GetOwner()->HasAuthority())
	{
		return;
	}

	if (Amount <= 0.0f || IsDead())
	{
		return;
	}

	CurrentHealth = FMath::Clamp(CurrentHealth - Amount, 0.0f, MaxHealth);
	OnHealthChanged.Broadcast(CurrentHealth, MaxHealth);

	if (IsDead())
	{
		OnDeath.Broadcast(DamageInstigator);
	}
}

void UHealthComponent::Heal(float Amount)
{
	if (!GetOwner()->HasAuthority())
	{
		return;
	}

	if (Amount <= 0.0f || IsDead())
	{
		return;
	}

	CurrentHealth = FMath::Clamp(CurrentHealth + Amount, 0.0f, MaxHealth);
	OnHealthChanged.Broadcast(CurrentHealth, MaxHealth);
}
```

#### 코드 해석

- `GetOwner()`는 이 컴포넌트가 붙은 액터입니다. 컴포넌트에는 `HasAuthority`가 없으므로 주인 액터에게 묻습니다. 이렇게 조건을 걸어 잘못된 곳에서 실행되지 않게 막는 코드를 **가드**(Guard)라고 부릅니다.
- `ReduceHealth`와 `Heal`은 Chapter 29에서 체력을 바꾸는 유일한 두 길로 만들었습니다. 두 입구에만 가드를 세우면 누가 어디서 부르든 클라이언트에서는 체력이 바뀌지 않습니다. 함정의 `ApplyDamage`, 회복 아이템의 `Heal`, 앞으로 만들 어떤 코드도 이 가드를 지나야 합니다.
- `BeginPlay`의 가드는 두 가지 일을 서버에만 남깁니다. 하나는 `OnTakeAnyDamage` 등록입니다. 클라이언트는 피해를 처리하지 않으므로 등록할 필요가 없습니다.
- 다른 하나는 `CurrentHealth = MaxHealth`입니다. 이 줄이 클라이언트에서도 실행되면 문제가 생깁니다. 클라이언트에서는 복제된 액터의 처음 값이 `BeginPlay`보다 **먼저** 도착합니다. 체력이 `60`인 호스트 캐릭터가 이미 있는 방에 클라이언트가 참가하면, 서버가 보낸 `60`이 들어온 직후 클라이언트의 `BeginPlay`가 `100`으로 덮어씁니다. 서버의 값은 `60`에서 바뀌지 않았으므로 다시 보내지 않고, 클라이언트는 다음 피해를 받을 때까지 틀린 값을 보여 줍니다.
- `!Owner->HasAuthority()`의 `!`를 빼먹으면 정반대로 서버에서 아무것도 하지 않게 됩니다. 체력이 아무 창에서도 줄지 않으면 가장 먼저 이 줄을 봅니다.

**이 코드를 클라이언트에서 부르면**: 클라이언트 창에서 `H`를 누르면 `ApplyDamage`가 클라이언트에서 실행되지만, 02-1에서 본 것처럼 캐릭터는 클라이언트에서 피해를 받지 않아 `OnTakeAnyDamage`가 방송되지 않습니다. 가드까지 오지도 않습니다. 그래도 가드가 필요한 것은 엔진의 이 검사가 폰에만 있기 때문입니다. 부모가 액터인 `BP_Crate`는 클라이언트에서도 `OnTakeAnyDamage`를 방송하고, 회복 아이템의 `Heal`은 `ApplyDamage`를 거치지 않고 체력을 바꿉니다. 가드가 있으면 이런 길로 누가 `ReduceHealth`나 `Heal`을 불러도 클라이언트에서는 돌아갑니다. 테스트용 `H` 키는 이제 클라이언트 창에서 동작하지 않고 호스트 창에서만 동작합니다. 클라이언트가 서버에 "피해를 받게 해 달라"고 요청하는 방법은 Chapter 03의 Server RPC입니다.

빌드하고 02-1의 표를 다시 해 봅니다. 클라이언트 창에서 `H`를 누르면 전과 같이 아무 일도 없고, 호스트 창에서 `H`를 누르면 호스트의 체력바가 줄어야 합니다. 호스트 창에서도 줄지 않으면 가드의 `!`를 확인합니다. 하지만 아직 서버에서 줄어든 체력이 클라이언트로 가지 않으므로, 호스트가 클라이언트 캐릭터를 쏴도 클라이언트 창의 체력바는 그대로입니다. 02-3과 02-4에서 이 값을 보냅니다.

### 02-3 컴포넌트 복제 켜기

Chapter 01에서 액터는 `bReplicates = true`로 복제를 켰습니다. 컴포넌트도 마찬가지로 기본은 복제되지 않습니다. 컴포넌트 안의 변수를 복제하려면 컴포넌트 자체의 복제를 켜야 합니다.

```cpp
// HealthComponent.cpp
UHealthComponent::UHealthComponent()
{
	PrimaryComponentTick.bCanEverTick = false;
	SetIsReplicatedByDefault(true);
}
```

#### 코드 해석

- `SetIsReplicatedByDefault(true)`는 "이 컴포넌트는 만들어질 때부터 복제한다"는 설정입니다. 생성자에서만 씁니다. 이 줄이 없으면 02-4에서 변수에 복제 표시를 아무리 붙여도 클라이언트로 아무것도 가지 않습니다.
- 게임 도중에 복제를 켜거나 끄려면 `SetIsReplicated(true)`를 씁니다. 생성자에서 `SetIsReplicated`를 부르면 경고가 찍히므로 두 함수를 구분합니다.

| 설정 | 대상 | 쓰는 곳 |
|---|---|---|
| `bReplicates = true` | 액터 | 액터 생성자. 블루프린트는 클래스 디폴트의 **리플리케이트** |
| `SetIsReplicatedByDefault(true)` | 컴포넌트 | 컴포넌트 생성자 |
| `SetIsReplicated(true)` | 컴포넌트 | 게임 도중(`BeginPlay` 등) |

컴포넌트는 주인 액터에 실려 전달됩니다. **주인 액터의 복제가 꺼져 있으면 컴포넌트 복제를 켜도 아무것도 가지 않습니다.** `AMyCharacter`는 부모인 `ACharacter`가 복제를 켜 두었으므로 따로 할 일이 없습니다. 하지만 Chapter 29에서 부모를 **액터**로 만든 `BP_Crate`는 복제가 꺼져 있습니다.

1. `BP_Crate`를 열고 툴바의 **클래스 디폴트**를 누른다.
2. 디테일 패널의 **리플리케이션** 분류에서 **리플리케이트**에 체크한다.
3. 컴파일하고 저장한다.

이 단계를 빠뜨리면 호스트가 상자를 부쉈을 때 호스트 창에서만 상자가 사라지고 클라이언트 창에는 그대로 남습니다. 레벨에 놓아 둔 액터는 각 컴퓨터가 맵을 불러올 때 따로 만들어지므로, 복제가 꺼진 상자는 컴퓨터마다 별개의 물건입니다.

### 02-4 RepNotify로 체력 복제하기

이제 `CurrentHealth`를 복제합니다. Chapter 01의 `Replicated`를 붙이면 값은 전달되지만 문제가 남습니다. 클라이언트의 `CurrentHealth`는 조용히 바뀔 뿐, 바뀌었다고 알려 주는 사람이 없습니다. 체력바는 `OnHealthChanged` 방송을 받아야 움직이는데, 클라이언트에서는 `ReduceHealth`가 실행되지 않으므로 방송하는 사람이 없습니다.

**RepNotify**는 복제된 값이 도착했을 때 지정한 함수를 불러 주는 기능입니다. 지정자를 `Replicated` 대신 `ReplicatedUsing = 함수이름`으로 씁니다. 불리는 함수 이름은 관례로 `OnRep_변수이름`으로 짓습니다.

| 지정자 | 값 전달 | 도착 알림 |
|---|---|---|
| `Replicated` | 된다 | 없다 |
| `ReplicatedUsing = OnRep_함수` | 된다 | 클라이언트에서 `OnRep_함수`가 불린다 |

```cpp
// HealthComponent.h 의 클래스 안
public:
	UHealthComponent();

	virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const override;

private:
	UFUNCTION()
	void OnRep_CurrentHealth();

	UPROPERTY(ReplicatedUsing = OnRep_CurrentHealth, VisibleInstanceOnly, Category = Health)
	float CurrentHealth = 100.0f;
```

```cpp
// HealthComponent.cpp
#include "Net/UnrealNetwork.h"
#include "Practice.h"

void UHealthComponent::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
	Super::GetLifetimeReplicatedProps(OutLifetimeProps);
	DOREPLIFETIME(UHealthComponent, CurrentHealth);
}

void UHealthComponent::OnRep_CurrentHealth()
{
	PLOG(Warning, TEXT("%s OnRep Health = %.0f"), *GetOwner()->GetName(), CurrentHealth);
	OnHealthChanged.Broadcast(CurrentHealth, MaxHealth);
}
```

`ReduceHealth`의 `OnHealthChanged.Broadcast` 바로 위에도 로그를 한 줄 넣습니다.

```cpp
// HealthComponent.cpp 의 ReduceHealth 안
PLOG(Warning, TEXT("%s Server Health = %.0f"), *GetOwner()->GetName(), CurrentHealth);
```

#### 코드 해석

- `ReplicatedUsing = OnRep_CurrentHealth`는 "이 변수를 복제하고, 클라이언트에 새 값이 도착하면 `OnRep_CurrentHealth`를 불러 달라"는 표시입니다. 원래 있던 `VisibleInstanceOnly`, `Category`는 그대로 둡니다.
- `OnRep_CurrentHealth`에는 `UFUNCTION()`이 필요합니다. 엔진이 이름으로 찾아서 부르기 때문입니다. 빠뜨리면 빌드할 때 RepNotify 함수를 찾을 수 없다는 오류가 납니다.
- `GetLifetimeReplicatedProps`는 Chapter 01에서 캐릭터에 쓴 것과 같습니다. `Super::`를 먼저 부르고 `DOREPLIFETIME`으로 변수를 등록합니다. 헤더에 `ReplicatedUsing`만 붙이고 이 등록을 빠뜨리면 빌드는 되지만 아무것도 전달되지 않습니다. 실행 중에 `CurrentHealth`가 등록되지 않았다는 경고가 출력 로그에 찍히니 확인합니다.
- `CurrentHealth`가 `private`이어도 `DOREPLIFETIME`은 같은 클래스 안에서 쓰므로 문제없습니다.
- `OnRep_CurrentHealth` 안에서 `OnHealthChanged`를 방송하면 Chapter 29에서 이 방송에 등록해 둔 체력바가 클라이언트에서도 그대로 반응합니다. 체력바 쪽은 아무것도 고치지 않아도 됩니다.
- `MaxHealth`는 복제하지 않고 클라이언트의 값을 그대로 씁니다. 이유는 02-5에서 따로 다룹니다.
- `PLOG`는 언리얼 엔진 과정 Chapter 18에서 `Practice.h`에 만든 매크로입니다. 이미 포함되어 있다면 `#include`를 다시 넣지 않아도 됩니다.

#### 서버에서는 OnRep이 불리지 않는다

C++의 RepNotify 함수는 **클라이언트에서만** 자동으로 불립니다. 값을 바꾼 서버는 "값이 도착하는" 쪽이 아니기 때문입니다. 그래서 서버는 02-2의 `ReduceHealth`와 `Heal` 안에서 직접 `OnHealthChanged`를 방송합니다. Chapter 29에서 이미 들어 있던 줄이라 지우지 않으면 됩니다.

이 줄을 "이제 OnRep이 방송하니 필요 없다"고 지우면 어떻게 될까요? 데디케이티드 서버라면 화면이 없으니 문제가 드러나지 않습니다. 하지만 리슨 서버의 호스트는 화면이 있는 플레이어입니다. 호스트 창의 체력바가 움직이지 않고, 호스트 창에서는 아무도 번쩍이지 않게 됩니다.

| 방식 | 서버에서 RepNotify 함수 | 클라이언트에서 RepNotify 함수 |
|---|---|---|
| C++ `ReplicatedUsing` | 불리지 않는다. 직접 방송하거나 직접 부른다 | 값이 바뀌어 도착하면 불린다 |
| 블루프린트 변수의 **리플리케이션**을 **RepNotify**로 | `Set` 노드로 값을 바꾸면 서버에서도 불린다 | 값이 바뀌어 도착하면 불린다 |

블루프린트로 복제 변수를 만들 때는 서버에서도 불린다는 점이 C++과 다르니 헷갈리지 않게 표로 기억해 둡니다.

#### 두 창으로 확인하기

빌드하고 플레이어 수 2, 리슨 서버로 실행합니다. 호스트 창에서 클라이언트 캐릭터를 한 번 쏩니다. 출력 로그에 아래처럼 두 줄이 찍히면 성공입니다.

```text
PracticeLog: Warning: UHealthComponent::ReduceHealth(42) BP_ThirdPersonCharacter_C_1 Server Health = 80
PracticeLog: Warning: UHealthComponent::OnRep_CurrentHealth(18) BP_ThirdPersonCharacter_C_1 OnRep Health = 80
```

줄 번호와 캐릭터 이름 끝의 숫자는 프로젝트마다 다릅니다. 두 줄의 체력 값이 같고, `Server` 줄이 먼저, `OnRep` 줄이 나중에 찍혀야 합니다. 이번에는 호스트 캐릭터가 함정을 밟아 봅니다. `Server` 줄과 `OnRep` 줄이 모두 호스트 캐릭터 이름으로 찍힙니다. 호스트 캐릭터의 체력도 클라이언트 창에 있는 복사본으로 복제되기 때문입니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| `Server` 줄만 찍히고 `OnRep` 줄이 없다 | `DOREPLIFETIME` 등록, `SetIsReplicatedByDefault(true)`, 주인 액터의 복제 중 하나가 빠졌습니다 |
| `OnRep` 줄은 찍히는데 클라이언트 창의 체력바가 그대로다 | 체력바가 방송에 등록하지 못했습니다. 02-6에서 고칩니다 |
| 같은 함정을 밟았는데 `Server` 줄이 두 번, 값이 두 배로 깎인다 | Chapter 29에서 지운 캐릭터의 `TakeDamage` 재정의가 남아 있습니다. 방송으로 한 번, `TakeDamage` 안의 `ReduceHealth`로 한 번 깎으므로 재정의를 지웁니다 |

`OnRep` 줄은 값이 **바뀌어서** 도착할 때만 찍힙니다. 아주 짧은 시간에 두 번 맞으면 서버는 `80`, `60`으로 두 번 바꿨어도 클라이언트에는 `60` 한 번만 도착할 수 있습니다. 복제는 "변화의 기록"이 아니라 "지금 상태"를 맞추는 일이기 때문입니다.

### 02-5 MaxHealth도 복제해야 할까

`OnRep_CurrentHealth`는 `MaxHealth`를 함께 방송하는데, `MaxHealth`에는 복제 표시가 없습니다. 그래도 클라이언트의 체력바가 맞게 나오는 이유는 `MaxHealth`가 **게임 도중에 바뀌지 않기** 때문입니다. `BP_ThirdPersonCharacter`든 `BP_Enemy`든 블루프린트 디테일 패널에 정한 값은 모든 컴퓨터가 같은 애셋에서 읽어 옵니다. 처음부터 같고 바뀌지 않는 값은 보낼 필요가 없습니다.

| `MaxHealth`가 | 복제 | 이유 |
|---|---|---|
| 블루프린트에 정한 값 그대로 쓰인다(지금) | 하지 않는다 | 모든 컴퓨터가 같은 값을 애셋에서 읽는다 |
| 아이템이나 레벨업으로 게임 도중 바뀐다 | 한다 | 서버에서 바꾼 값을 클라이언트가 모르면 퍼센트와 숫자가 틀어진다 |

나중에 최대 체력을 바꾸는 기능을 넣는다면 `MaxHealth`에도 `ReplicatedUsing`을 붙이고 `DOREPLIFETIME`에 등록한 뒤, 그 RepNotify에서도 `OnHealthChanged`를 방송합니다. "바뀌는가, 그리고 다른 컴퓨터가 알아야 하는가" 두 질문으로 복제 여부를 정한다고 기억해 둡니다.

### 02-6 클라이언트 체력바가 갱신되는 흐름

`OnRep` 로그는 찍히는데 클라이언트 창의 체력바가 움직이지 않는 경우가 있습니다. 실행 흐름을 따라가 보면 원인이 보입니다.

```text
호스트 창의 체력바:      서버 ReduceHealth → OnHealthChanged 방송 → WBP_HealthBar의 커스텀 이벤트 → Set Percent
클라이언트 창의 체력바:  서버 ReduceHealth → 복제 → 클라이언트 OnRep_CurrentHealth → OnHealthChanged 방송 → WBP_HealthBar → Set Percent
```

두 흐름 모두 마지막에는 `WBP_HealthBar`가 `OnHealthChanged`에 등록되어 있어야 합니다. 체력바는 언리얼 엔진 과정 Chapter 25에서 `AMyPlayerController`의 `BeginPlay`가 `IsLocalController()`일 때만 만들고, Chapter 29에서 **Event Construct** 때 `Get Owning Player Pawn → Cast To MyCharacter → Get Health Component → Bind Event to On Health Changed`로 등록하게 했습니다.

| 컴퓨터 | 체력바가 있는가 | 무엇의 체력을 보여 주는가 |
|---|---|---|
| 서버(호스트 창) | 있다 | 호스트 캐릭터 |
| 소유 클라이언트(클라이언트 창) | 있다 | 클라이언트 캐릭터 |
| 서버에 있는 클라이언트의 컨트롤러 | 없다(`IsLocalController()`가 거짓) | — |

문제는 클라이언트에서 **Event Construct가 실행되는 순간에 내 폰이 아직 도착하지 않았을 수 있다**는 점입니다. 서버는 플레이어 컨트롤러를 만들고 곧이어 캐릭터를 스폰해 빙의시키지만, 클라이언트에는 둘이 따로 복제되어 도착합니다. 컨트롤러가 먼저 도착하면 `BeginPlay`에서 위젯이 만들어지고, 그 순간 `Get Owning Player Pawn`은 아무것도 돌려주지 않습니다. 캐스트가 실패해 등록이 되지 않고, Event Construct는 다시 실행되지 않으므로 체력바는 끝까지 멈춰 있습니다. 혼자 하는 게임과 호스트에서는 캐릭터가 빙의된 뒤에 게임이 시작되므로 이 문제가 드러나지 않았습니다.

폰이 도착할 때까지 잠깐씩 기다리며 다시 시도하게 고칩니다.

1. `WBP_HealthBar`를 열고 그래프 탭으로 간다.
2. **Event Construct** 뒤의 `Cast To MyCharacter`에서 **Cast Failed** 실행 핀을 끌어 `Delay` 노드를 만든다.
3. `Delay`의 **Duration**을 `0.2`로 한다.
4. `Delay`의 **Completed** 핀을 `Cast To MyCharacter`의 입력 실행 핀에 연결한다. 한 입력 핀에 실행 선이 두 개 들어가도 된다.
5. `Bind Event to On Health Changed` 뒤의 `Handle Health Changed` 호출이 `Get Current Health`, `Get Max Health`를 받고 있는지 확인한다. Chapter 29에서 처음 값을 넣으려고 둔 노드이며, 그대로 둔다.
6. **컴파일**하고 저장한다.

![1 Event Construct, 2 Cast To MyCharacter의 Cast Failed 핀, 3 Duration 0.2인 Delay, 4 Completed에서 캐스트 입력으로 되돌아가는 선, 5 Bind 뒤에 처음 값을 넣는 Handle Health Changed 호출](./img/02-healthbar-retry-graph.png)

#### 노드 해석

- `Get Owning Player Pawn`은 실행 핀이 없는 순수 노드라서 캐스트가 실행될 때마다 다시 계산됩니다. 0.2초 뒤 다시 캐스트할 때 그사이 폰이 도착했다면 이번에는 성공합니다.
- 캐스트가 성공하면 **Cast Failed** 쪽으로 가지 않으므로 되풀이가 저절로 끝납니다. 폰이 끝내 오지 않는 위젯(예: 관전 화면)이 있다면 0.2초마다 시도만 계속할 뿐 멈추지는 않습니다.
- `Delay`는 시간을 기다리는 노드라서 이벤트 그래프에서만 쓸 수 있습니다. 바인딩 함수나 일반 함수 안에서는 만들 수 없습니다.
- 5번의 `Handle Health Changed` 호출은 처음 값을 맞추는 줄입니다. 등록하기 전에 이미 체력이 줄어 있었다면 방송을 놓쳤으므로, 캐스트가 성공해 등록한 직후 지금 값을 한 번 직접 읽어 넣습니다. Chapter 25에서 "처음 값은 등록할 때 직접 넣는다"고 한 것과 같은 이유입니다.

클라이언트 창에서 내 캐릭터가 함정을 밟을 때마다 체력바가 줄고, 호스트 창에서 내 캐릭터가 함정을 밟을 때도 호스트 창의 체력바가 줄면 성공입니다.

다른 방법으로, 체력바의 **퍼센트**를 Chapter 25의 25-7처럼 바인딩으로 바꿔 `Get Health Percent`를 읽게 할 수도 있습니다. 바인딩은 화면을 그릴 때마다 다시 읽으므로 폰이 늦게 도착해도 그때부터 값이 나옵니다. 대신 매 프레임 실행되고, 숫자 글자처럼 `Current`, `Max`가 필요한 곳에는 쓰기 어렵습니다. 여기서는 방송을 그대로 쓰기 위해 다시 시도하는 쪽을 골랐습니다.

### 02-7 피격 플래시를 체력 변화로 옮기기

02-1의 표를 다시 봅니다. 호스트가 클라이언트 캐릭터를 쏘면 호스트 창에서만 번쩍이고, 맞은 사람의 창에서는 번쩍이지 않았습니다. 체력은 이제 두 창이 같은데 번쩍임은 여전히 한쪽뿐입니다.

원인은 Chapter 29에서 `HandleHitFlash`를 `OnTakeAnyDamage`에 등록한 데 있습니다. `OnTakeAnyDamage`는 `ApplyDamage`가 실행된 컴퓨터에서만 방송되고, 피해는 이제 서버에서만 처리됩니다. 그래서 `HandleHitFlash`도 서버에서만 불립니다.

| 델리게이트 | 서버 | 소유 클라이언트 | 다른 클라이언트 |
|---|---|---|---|
| `OnTakeAnyDamage` | 방송된다 | 방송되지 않는다 | 방송되지 않는다 |
| `OnHealthChanged` | `ReduceHealth`, `Heal`에서 방송 | `OnRep_CurrentHealth`에서 방송 | `OnRep_CurrentHealth`에서 방송 |

번쩍임을 모든 창에 보이게 하는 방법은 두 가지입니다. 하나는 Chapter 03에서 배울 **Multicast RPC**로 서버가 "번쩍여라"를 모두에게 보내는 것이고, 다른 하나는 이미 모든 컴퓨터에서 방송되는 `OnHealthChanged`에 등록하는 것입니다. 피격 플래시는 "체력이 줄었다"는 사실을 보여 주는 연출이므로, 체력과 함께 오는 `OnHealthChanged`에 다는 쪽이 자연스럽습니다. 메시지를 하나 더 보내지 않아도 되고, 체력과 번쩍임이 어긋날 일도 없습니다. Multicast RPC는 Chapter 03에서 체력과 관계없는 사건(총성, 명중 이펙트)에 씁니다.

`OnHealthChanged`는 회복할 때도 방송됩니다. 회복 아이템을 먹고 번쩍이면 안 되므로, 직전 값과 비교해 **줄었을 때만** 번쩍입니다.

```cpp
// MyCharacter.h 의 클래스 안 private: — Chapter 29의 HandleHitFlash 선언을 바꾼다
	UFUNCTION()
	void HandleHitFlash(float Current, float Max);

	float LastHealthPercent = 1.0f;
```

```cpp
// MyCharacter.cpp 의 BeginPlay 안 — Chapter 29에서 넣은 두 줄 중 OnTakeAnyDamage 줄을 바꾼다
HealthComponent->OnDeath.AddDynamic(this, &AMyCharacter::HandleDeath);
HealthComponent->OnHealthChanged.AddDynamic(this, &AMyCharacter::HandleHitFlash);
LastHealthPercent = HealthComponent->GetHealthPercent();

// MyCharacter.cpp
void AMyCharacter::HandleHitFlash(float Current, float Max)
{
	const float NewPercent = Current / Max;
	if (NewPercent < LastHealthPercent)
	{
		StartHitFlash();
	}
	LastHealthPercent = NewPercent;
}
```

#### 코드 해석

- `OnTakeAnyDamage.AddDynamic(this, &AMyCharacter::HandleHitFlash);` 줄은 반드시 지웁니다. `HandleHitFlash`의 매개변수가 두 개로 바뀌었으므로 남겨 두면 델리게이트 모양이 맞지 않는다는 빌드 오류가 납니다.
- `HandleHitFlash`의 매개변수는 `FOnHealthChangedDelegate`의 `(float Current, float Max)`와 똑같은 모양이어야 등록됩니다. 다이내믹 델리게이트에 등록하는 함수라서 `UFUNCTION()`도 그대로 둡니다.
- `LastHealthPercent`는 직전에 본 체력 비율입니다. 새 비율이 더 작을 때만 `StartHitFlash`를 부르므로 회복할 때는 번쩍이지 않습니다. 체력 값 대신 비율을 기억하는 것은 `BeginPlay`에서 처음 값을 채울 때 컴포넌트에서 꺼낼 수 있는 값이 `GetHealthPercent`뿐이기 때문입니다(`CurrentHealth`는 `private`입니다).
- `BeginPlay`에서 `LastHealthPercent`를 지금 비율로 채웁니다. 클라이언트에서는 02-2에서 본 것처럼 복제된 처음 값이 `BeginPlay`보다 먼저 도착하므로, 이미 다친 캐릭터에도 맞는 비율이 들어갑니다. 액터의 `Super::BeginPlay()` 안에서 컴포넌트의 `BeginPlay`가 먼저 실행되므로 서버에서도 `MaxHealth`로 채워진 뒤의 값입니다.
- 이 함수에는 `HasAuthority` 가드가 없습니다. 번쩍임은 게임 결과를 바꾸지 않는 연출이므로 모든 컴퓨터에서 각자 실행해도 됩니다. **결과를 바꾸는 코드에는 가드, 보여 주기만 하는 코드에는 가드 없음**이 기준입니다.

빌드하고 호스트 창에서 클라이언트 캐릭터를 쏩니다. 호스트 창과 클라이언트 창 양쪽에서 클라이언트 캐릭터가 번쩍이면 성공입니다. 회복 아이템을 먹었을 때는 어느 창에서도 번쩍이지 않아야 합니다.

### 02-8 사망 처리와 회복 아이템

체력이 0이 되었을 때의 흐름도 어느 컴퓨터에서 일어나는지 따라가 봅니다.

```text
서버: ReduceHealth → IsDead → OnDeath 방송 → AMyCharacter::HandleDeath → OnCharacterDead 방송 → 게임모드 점수
                                                                       └→ (적) Destroy → 모든 클라이언트에서 사라짐
클라이언트: OnRep_CurrentHealth → 체력 0 표시 (OnDeath는 방송되지 않음)
```

- `OnDeath`는 서버의 `ReduceHealth` 안에서만 방송됩니다. 그래서 `HandleDeath`도 서버에서만 실행됩니다. 클라이언트의 `HandleDeath`에 가드를 따로 넣지 않아도 되는 이유입니다.
- 적(`BP_Enemy`)은 `HandleDeath`의 끝에서 `Destroy()`됩니다. 복제되는 액터를 서버에서 없애면 모든 클라이언트에서도 함께 사라집니다. 클라이언트가 복제된 액터를 스스로 없애는 것은 허용되지 않으므로, 사라지는 일도 서버의 몫입니다.
- 점수를 올리는 게임모드의 `OnCharacterDead`도 서버에서만 실행됩니다. 게임모드는 서버에만 있습니다. 클라이언트 창에 점수를 보여 주는 일은 Chapter 07에서 다룹니다.
- 클라이언트도 `IsDead()`를 물어볼 수는 있습니다. `CurrentHealth`가 복제되므로 체력이 0이 되면 클라이언트에서도 참이 됩니다. 쓰러진 모습을 보여 주는 정도의 연출은 이 값으로 할 수 있습니다.

Chapter 29의 마지막에서 `HandleDeath`는 플레이어 캐릭터라면 `Destroy` 대신 이동과 입력을 막고 게임모드의 `HandlePlayerDefeated`를 부르게 바뀌었습니다. 이 코드도 서버에서만 실행되므로, 쓰러진 사람이 클라이언트라면 입력을 막는 일과 결과 화면이 그 사람의 창에 제대로 전달되지 않습니다. 여럿이 하는 게임에서 한 사람이 쓰러지면 게임을 끝낼지, 다시 태어나게 할지부터 정해야 하므로 Chapter 08에서 게임 흐름과 함께 고칩니다.

#### 회복 아이템에도 가드 넣기

Chapter 29의 `ADamageVolume`은 오버랩이 일어나면 함정은 `ApplyDamage`, 회복 아이템은 `Heal` 뒤에 `Destroy`를 부릅니다. 오버랩은 서버와 클라이언트 양쪽에서 일어납니다. 피해와 회복은 02-2의 가드가 막아 주지만, `Destroy()`는 클라이언트에서도 실행됩니다. 지금은 `ADamageVolume`의 복제가 꺼져 있어 컴퓨터마다 따로 놓인 아이템이 각자 사라지는데, 이 상태에서는 "아이템이 사라졌다"와 "체력이 찼다"가 서로 다른 컴퓨터의 판단으로 일어납니다.

```cpp
// DamageVolume.cpp
ADamageVolume::ADamageVolume()
{
	PrimaryActorTick.bCanEverTick = false;
	bReplicates = true;

	// Box 만드는 코드는 Chapter 29 그대로
}

void ADamageVolume::OnBeginOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
	UPrimitiveComponent* OtherComp, int32 OtherBodyIndex, bool bFromSweep, const FHitResult& SweepResult)
{
	if (!HasAuthority() || OtherActor == nullptr)
	{
		return;
	}

	// 아래는 Chapter 29 그대로
}
```

#### 코드 해석

- `bReplicates = true`로 아이템을 복제 대상으로 만들면 서버에서 `Destroy`했을 때 모든 창에서 함께 사라집니다. 레벨에 놓아 둔 액터도 이름으로 짝을 맞춰 복제됩니다.
- `!HasAuthority()` 가드로 오버랩 처리 전체를 서버에 둡니다. 아이템을 먹을지, 사라질지를 서버 한 곳에서만 판단합니다.

클라이언트 캐릭터로 회복 아이템을 먹었을 때 두 창에서 아이템이 함께 사라지고 클라이언트 창의 체력바가 차면 성공입니다.

### 02-9 지연을 주고 시험하기

한 컴퓨터에서 띄운 두 창은 통신 시간이 거의 0이라, 복제가 "얼마 뒤에" 도착한다는 사실이 잘 보이지 않습니다. 에디터의 **네트워크 에뮬레이션**(Network Emulation)으로 일부러 지연을 주면 실제 인터넷에서 어떻게 보일지 미리 볼 수 있습니다.

1. 재생 버튼 옆 점 세 개 메뉴에서 **고급 세팅**을 누른다. 에디터 개인설정의 플레이 항목이 열린다.
2. **멀티플레이어 옵션** 분류에서 **네트워크 에뮬레이션 활성화**에 체크한다.
3. 프로필을 지연이 큰 쪽(예: **Bad**)으로 고른다.
4. 플레이어 수 2, 리슨 서버로 플레이하고 호스트 창에서 클라이언트 캐릭터를 쏜다.

![멀티플레이어 옵션의 네트워크 에뮬레이션 설정](./img/02-network-emulation-settings.png)

호스트 창에서는 맞자마자 번쩍이는데, 클라이언트 창에서는 잠깐 뒤에 체력바가 줄고 번쩍입니다. 서버에서 바뀐 값이 도착해야 클라이언트의 `OnRep`이 불리기 때문입니다. 확인이 끝나면 체크를 끕니다. 켜 둔 채로 다른 장을 시험하면 원인 모를 지연에 헷갈립니다.

### 02-10 실행 위치와 복제 대상 정리

체력과 관련된 코드가 어느 컴퓨터에서 실행되는지 정리합니다. 클라이언트 캐릭터가 함정을 밟은 경우입니다.

| 코드 | 서버(호스트 창) | 소유 클라이언트(클라이언트 창) | 다른 클라이언트 |
|---|---|---|---|
| 함정의 `OnBeginOverlap` 처리 | 실행 | 가드에서 돌아감 | 가드에서 돌아감 |
| `HandleTakeAnyDamage`, `ReduceHealth` 본문 | 실행 | 실행 안 됨 | 실행 안 됨 |
| `OnRep_CurrentHealth` | 불리지 않음 | 불림 | 불림 |
| `OnHealthChanged` 방송 | `ReduceHealth`에서 | `OnRep`에서 | `OnRep`에서 |
| `HandleHitFlash`(번쩍임) | 실행 | 실행 | 실행 |
| `WBP_HealthBar` 갱신 | 호스트 캐릭터일 때만 | 내 캐릭터라서 실행 | 남의 캐릭터라 해당 없음 |
| `OnDeath`, `HandleDeath`, `Destroy` | 실행 | 실행 안 됨(결과만 복제) | 실행 안 됨(결과만 복제) |

모든 변수를 복제하지는 않습니다. 복제는 통신량을 쓰고, 서버가 매번 바뀌었는지 비교하는 비용도 듭니다.

| 값 | 복제 | 이유 |
|---|---|---|
| `CurrentHealth` | 한다(`ReplicatedUsing`) | 모든 컴퓨터가 같아야 하고, 바뀌는 순간 체력바와 번쩍임이 반응해야 한다 |
| `MaxHealth` | 하지 않는다(지금) | 게임 도중 바뀌지 않아 모든 컴퓨터가 애셋에서 같은 값을 읽는다 |
| `LastHealthPercent` | 하지 않는다 | 번쩍일지 정하려고 각 컴퓨터가 혼자 기억하는 값이다 |
| `FlashMaterials`, `FlashAmount` | 하지 않는다 | 번쩍임은 각 컴퓨터가 `OnHealthChanged`를 받고 스스로 재생한다 |
| 체력바 위젯 | 하지 않는다 | 한 사람의 화면에만 있는 UI다. 위젯은 복제 대상도 아니다 |
| `bIsAttacking`, `CurrentCombo` | 지금은 하지 않는다 | 공격 동작의 동기화는 Chapter 03에서 다룬다 |

정리하면, **다른 플레이어도 알아야 하고 게임 결과에 영향을 주는 상태**는 서버가 바꾸고 복제합니다. **한 사람의 화면에만 필요하거나 복제된 값에서 다시 만들 수 있는 것**은 복제하지 않고 각 컴퓨터가 만듭니다.

### 02-11 따라하기 — 체력 동기화

1. 플레이어 수 `2`, 넷 모드 **Play As Listen Server**로 실행해 02-1의 표대로 두 창이 어긋나는 것을 확인한다.
2. `UHealthComponent`의 `BeginPlay`, `ReduceHealth`, `Heal`에 `HasAuthority` 가드를 넣는다.
3. 생성자에서 `SetIsReplicatedByDefault(true)`를 부른다.
4. `BP_Crate`의 클래스 디폴트에서 **리플리케이트**에 체크한다.
5. `CurrentHealth`에 `ReplicatedUsing = OnRep_CurrentHealth`를 붙이고, `GetLifetimeReplicatedProps`에서 `DOREPLIFETIME`으로 등록한다.
6. `OnRep_CurrentHealth`에서 `OnHealthChanged`를 방송하고, `ReduceHealth`와 `OnRep_CurrentHealth`에 `PLOG`를 넣는다.
7. 빌드하고 호스트 창에서 클라이언트 캐릭터를 쏴서 `Server` 줄과 `OnRep` 줄이 같은 값으로 찍히는지 확인한다.
8. `WBP_HealthBar`의 **Cast Failed**에 `Delay`(0.2초) 되풀이를 넣고, 등록 뒤 `Handle Health Changed` 호출로 처음 값을 넣는 줄은 그대로 둔다.
9. 캐릭터의 `HandleHitFlash`를 `OnHealthChanged`에 등록하도록 바꾸고 `LastHealthPercent`로 줄었을 때만 번쩍이게 한다.
10. `ADamageVolume`에 `bReplicates = true`와 `HasAuthority` 가드를 넣는다.
11. 클라이언트 캐릭터로 함정을 밟아 두 창에서 함께 번쩍이고 클라이언트 창의 체력바가 줄어드는지, 회복 아이템을 먹으면 두 창에서 아이템이 사라지는지 확인한다.
12. 호스트 창에서 적을 쓰러뜨려 두 창에서 적이 함께 사라지는지 확인한다.
13. 네트워크 에뮬레이션을 켜고 클라이언트 창의 체력바가 조금 늦게 줄어드는 것을 본 뒤 다시 끈다.

체력은 이제 서버 한 곳에서만 바뀌고 모든 창이 같은 값을 보여 줍니다. 하지만 클라이언트 창에서 쏜 총은 아직 서버에 전달되지 않아 상대의 체력을 깎지 못합니다. Chapter 03에서 발사와 근접 공격을 서버에 요청하는 방법으로 고칩니다.

## 연습문제

### 1. 클라이언트 창에서 누른 H 키

이 장을 마친 프로젝트에서 클라이언트 창에서 Chapter 25의 자기 데미지 키 `H`(`Apply Damage`로 자신에게 `10`)를 누릅니다. 클라이언트 창과 호스트 창에서 각각 무엇이 보이는지, 그 이유와 함께 쓰세요.

<details>
<summary>정답</summary>

두 창 모두 아무 변화가 없습니다. 키 입력은 클라이언트에서 처리되므로 `Apply Damage`도 클라이언트의 복사본에 불립니다. 캐릭터 같은 폰은 서버가 아닌 컴퓨터에서 `TakeDamage`가 불리면 피해를 받지 않고 `0`을 돌려주므로 `OnTakeAnyDamage`가 방송되지 않고, `HealthComponent`의 가드까지 가지도 않습니다. 체력이 바뀌지 않으니 `OnHealthChanged`도 방송되지 않아 번쩍이지도 않습니다. 서버는 이 일을 전혀 모릅니다. 클라이언트가 피해를 일으키려면 Chapter 03의 Server RPC로 서버에 요청해야 합니다.

</details>

### 2. 찍히지 않는 OnRep 로그

호스트 창에서 클라이언트 캐릭터를 쏘았더니 출력 로그에 `Server Health = 80`은 찍히는데 `OnRep Health` 줄은 한 번도 찍히지 않습니다. 원인이 될 수 있는 빠뜨린 코드나 설정을 두 가지 쓰세요.

<details>
<summary>정답</summary>

다음 중 두 가지입니다.

- `GetLifetimeReplicatedProps`에서 `DOREPLIFETIME(UHealthComponent, CurrentHealth)`로 등록하지 않았다(또는 `GetLifetimeReplicatedProps` 자체를 쓰지 않았다).
- 컴포넌트 생성자에서 `SetIsReplicatedByDefault(true)`를 부르지 않았다.
- 주인 액터의 복제가 꺼져 있다(캐릭터는 켜져 있으므로 `BP_Crate` 같은 액터에서 생긴다).

`ReplicatedUsing` 표시, 등록, 컴포넌트 복제, 주인 액터 복제가 모두 있어야 값이 전달됩니다.

</details>

### 3. 방송 줄을 지우면

"이제 `OnRep_CurrentHealth`가 방송하니까"라며 `ReduceHealth` 안의 `OnHealthChanged.Broadcast` 줄을 지웠습니다. 그 뒤 호스트 캐릭터가 함정을 밟았습니다. 호스트 창과 클라이언트 창에서 각각 무엇이 달라지는지 쓰세요.

<details>
<summary>정답</summary>

호스트 창에서는 호스트의 체력바가 줄지 않고, 호스트 캐릭터가 번쩍이지도 않습니다. C++의 RepNotify는 서버에서 불리지 않으므로 서버에서는 아무도 방송하지 않기 때문입니다. 클라이언트 창에서는 호스트 캐릭터의 체력이 복제되어 `OnRep_CurrentHealth`가 방송하므로 호스트 캐릭터가 정상적으로 번쩍입니다. 이 버그는 호스트 창에서만 보입니다.

</details>

### 4. 클라이언트 창에만 남은 상자

호스트가 `BP_Crate`를 두 번 쏘아 호스트 창에서는 상자가 사라졌는데, 클라이언트 창에는 상자가 그대로 남아 있습니다. 원인과 고치는 법을 한두 문장으로 쓰세요.

<details>
<summary>정답</summary>

`BP_Crate`는 부모가 액터라 복제가 꺼져 있어, 컴퓨터마다 따로 놓인 별개의 상자입니다. 서버의 `Destroy`가 클라이언트에 전달되지 않고, 컴포넌트 복제를 켜도 주인 액터가 복제되지 않으면 체력도 가지 않습니다. `BP_Crate`의 클래스 디폴트에서 **리플리케이트**에 체크합니다.

</details>

### 5. 최대 체력을 늘리는 아이템

서버에서 `MaxHealth`를 `150`으로 올리고 체력을 가득 채우는 아이템을 만들었습니다. `MaxHealth`는 지금처럼 복제하지 않습니다. 클라이언트 창의 체력바와 숫자가 어떻게 보이는지, 그리고 어떻게 고치는지 쓰세요.

<details>
<summary>정답</summary>

클라이언트에는 `CurrentHealth = 150`만 도착하고 `MaxHealth`는 `100` 그대로이므로, 퍼센트가 `1.5`로 계산되어 막대는 가득 찬 채로 보이고 숫자는 `150 / 100`처럼 틀리게 나옵니다. 게임 도중 바뀌는 값이 되었으므로 `MaxHealth`에도 `ReplicatedUsing`을 붙여 `DOREPLIFETIME`에 등록하고, 그 RepNotify에서도 `OnHealthChanged`를 방송합니다.

</details>

---

[<< 이전 문서](./01-multiplayer-basics.md) / [다음 문서 >>](./03-combat-replication.md)

[상위 문서로 돌아가기](./README.md)
