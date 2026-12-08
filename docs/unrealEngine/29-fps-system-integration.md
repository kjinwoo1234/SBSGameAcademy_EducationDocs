# Chapter 29 FPS 기획과 시스템 통합

> 이 장은 Chapter 28을 마친 뒤 합니다. Chapter 19~28에서 만든 `Practice` 프로젝트의 캐릭터, 게임모드, 체력바, 적 AI, 총을 그대로 이어서 씁니다.

## 학습 목표

- 만들 게임의 조작·규칙·피드백을 한 장짜리 기획으로 정리하고, 기능을 Must·Should·Could로 나누어 구현 순서를 정할 수 있다.
- Chapter 19~28에서 만든 시스템이 어디서 이어지고 어디를 고쳐야 하는지 표로 정리할 수 있다.
- 체력을 액터 컴포넌트로 분리해 플레이어, 적, 부서지는 상자가 같은 코드를 쓰게 만들 수 있다.
- 함정, 회복 아이템, 적의 공격, 사운드와 이펙트를 전투 흐름에 붙일 수 있다.
- 시작부터 결과 화면, 다시 시작까지 한 판의 흐름을 완성하고 체크리스트로 점검할 수 있다.

## 본문

### 29-1 한 장짜리 기획과 범위 정하기

지금 프로젝트에는 이동, 근접 콤보, 총, 데미지, 처치 점수, 적 AI, 체력바가 들어 있습니다. 기능은 많지만 아직 "게임"은 아닙니다. 무엇을 하면 이기는지, 언제 지는지, 끝난 뒤 무엇을 하는지가 정해지지 않았습니다. 이 상태로 코드를 더 쓰면 하고 싶은 기능이 계속 늘어나기만 하고 한 판이 끝나지 않습니다. 그래서 코드를 쓰기 전에 만들 내용을 글로 먼저 정리합니다. 이 일을 **기획**(game design)이라고 하고, 그 결과를 한 장에 담은 문서를 **기획서**(design document)라고 합니다.

기획서는 길 필요가 없습니다. 아래 여섯 칸만 채우면 무엇을 만들지가 분명해집니다. 오른쪽 열은 이 과정에서 만들 예제 게임 "처치 10점 FPS"를 채운 예입니다.

| 항목 | 적을 내용 | 예제 게임의 답 |
|---|---|---|
| 플레이어 조작 | 이동, 조준, 발사, 근접 공격, 재장전 여부 | WASD 이동, 마우스 조준, 오른쪽 버튼 발사, 왼쪽 버튼 근접 콤보. 재장전 없음 |
| 게임 규칙 | 이기는 조건, 지는 조건, 제한 시간 | 적 10마리 처치하면 승리, 체력 0이면 패배. 제한 시간 없음 |
| 게임플레이 | 적 종류 수, 적이 나타나는 방식, 맵 오브젝트 | 적 한 종류를 미리 배치. 함정, 회복 아이템, 부서지는 상자 |
| UI | 화면에 늘 보이는 것, 끝났을 때 보이는 것 | 체력바. 끝나면 승리·패배 문구와 다시 시작 버튼 |
| 사운드 | 어느 순간에 어떤 소리 | 발사음, 명중음 |
| 이펙트 | 어느 순간에 어떤 시각 효과 | 명중 지점 불꽃 |

적은 것을 한 번에 다 만들 수는 없으므로 항목마다 등급을 붙입니다. 이 방식을 머리글자를 따서 **MoSCoW 분류**라고도 합니다.

| 등급 | 의미 | 예제 게임에서 |
|---|---|---|
| Must | 없으면 게임이 성립하지 않는다 | 적 처치와 점수, 승리·패배 조건, 체력 표시, 결과 화면과 다시 시작 |
| Should | 없어도 돌아가지만 있으면 훨씬 좋아진다 | 적의 공격, 함정과 회복 아이템, 발사음, 명중 이펙트 |
| Could | 시간이 남으면 넣는다 | 부서지는 상자, 총구 화염, 두 번째 무기, 적 종류 추가 |

Must 항목에는 구현 순서대로 번호를 붙입니다. 순서의 기준은 **각 단계가 끝날 때마다 플레이할 수 있는 상태가 남는가**입니다. 예제 게임은 아래 순서로 만듭니다.

1. 체력을 컴포넌트로 옮긴다. 끝나도 Chapter 25까지와 똑같이 플레이된다.
2. 승리하면 결과 화면을 띄우고 다시 시작한다. 이 단계만 끝나도 이기는 게임이 된다.
3. 플레이어가 쓰러지면 패배 화면을 띄운다. 이제 지는 게임도 된다.
4. Should 항목을 하나씩 넣고, 넣을 때마다 플레이해 본다.

반대로 "UI를 전부 만든 뒤 규칙을 넣는다" 같은 순서는 마지막 단계 전까지 실행해 볼 수 없어 문제를 늦게 발견합니다. 구현하다 떠오른 아이디어는 코드에 바로 넣지 말고 Could 목록에 적어 둡니다. 범위를 지키는 것이 한 판을 끝까지 완성하는 가장 확실한 방법입니다.

#### 자주 하는 실수

- **Must에 모든 것을 넣는다**: "발사음이 없으면 재미없으니 Must"처럼 생각하면 Must가 끝나지 않습니다. "이것이 없으면 이기거나 질 수 없는가"만 물어서 아니면 Should로 내립니다.
- **조건을 숫자 없이 적는다**: "적을 많이 잡으면 승리"는 코드로 옮길 수 없습니다. "10마리"처럼 숫자로 적어야 Chapter 24의 `MaxKillScore`에 그대로 넣을 수 있습니다.

### 29-2 지금까지 만든 시스템 한눈에 보기

Chapter 19부터 장마다 시스템을 하나씩 만들었습니다. 각 장에서는 그 시스템만 보고 만들었으므로, 하나의 게임으로 묶으려면 이음새를 고쳐야 할 곳이 생깁니다. 예를 들어 Chapter 24의 체력은 캐릭터 클래스 안에 있어서 부서지는 상자에는 쓸 수 없고, 승리하면 결과를 보여 주지 않고 바로 레벨을 다시 엽니다. 고칠 곳을 먼저 표로 정리해 두면 무엇을 왜 고치는지 놓치지 않습니다.

| 시스템 | 만든 장 | 주요 클래스·애셋 | 이 장에서 고칠 점 |
|---|---|---|---|
| 이동·카메라·입력 | Chapter 19, 28 | `AMyCharacter`, `IMC_Default` | 그대로 쓴다. 쓰러지면 움직이지 않게 막는다(29-8) |
| 애니메이션 | Chapter 20, 21 | `ABP_MyAnim` | 그대로 쓴다 |
| 근접 콤보 | Chapter 22 | `AM_Attack`, `IA_Attack` | 그대로 쓴다 |
| 콜리전·공격 판정 | Chapter 23 | `ECC_Attack`, `MyCharacter` 프리셋 | 새로 맞아야 하는 물체(상자)는 `Attack` 반응을 블록으로 한다(29-5) |
| 체력·데미지 | Chapter 24 | `AMyCharacter`의 `Health`, `TakeDamage` | 체력을 `HealthComponent`로 옮긴다(29-3, 29-4) |
| 점수·승리 | Chapter 24 | `AMyPlayerState`, `AMyGameMode` | 승리하면 바로 다시 열지 않고 결과 화면을 띄운다. 패배 조건을 더한다(29-8) |
| 체력바 HUD | Chapter 25 | `AMyPlayerController`, `WBP_HealthBar` | 캐릭터 대신 `HealthComponent`의 방송을 받는다(29-4) |
| 적 AI | Chapter 26, 27 | `BP_Enemy`, `BP_EnemyController`, `BT_Enemy`, `BB_Enemy` | 쫓아오기만 하는 적에 공격 태스크를 더한다(29-6) |
| 총 | Chapter 28 | `Fire`, `FireHitscan`, `FireProjectile`, `AMyProjectile`, `IA_Fire` | 발사음은 `Fire`에, 명중음과 명중 이펙트는 `FireHitscan`에 붙인다(29-7) |

표의 오른쪽 열을 보면 고칠 점이 대부분 **체력**에서 시작합니다. 체력이 캐릭터 안에 묶여 있으면 상자나 함정처럼 캐릭터가 아닌 대상과 이어지지 않기 때문입니다. Chapter 17에서 본 **액터 컴포넌트**(Actor Component)는 위치 없이 기능만 제공하는 부품이었습니다. 캐릭터 무브먼트가 어느 캐릭터에 붙든 같은 이동 기능을 주듯, 체력도 액터 컴포넌트로 떼어 내면 어느 액터에 붙이든 같은 체력 기능을 줍니다.

| 컴포넌트 | 맡는 일 | 붙일 수 있는 액터 |
|---|---|---|
| `HealthComponent` (이번에 만든다) | 체력 값, 피해와 회복, 체력 변화와 사망 알림 | 플레이어, 적, 부서지는 상자 |
| 무기 컴포넌트 (Could) | 발사, 탄약, 재장전 | 플레이어, 포탑 |

무기 컴포넌트도 같은 방식으로 떼어 낼 수 있지만, 예제 게임에는 총을 쓰는 액터가 플레이어 하나뿐이라 Could로 남겨 둡니다. 나눌지 말지는 "이 기능을 두 종류 이상의 액터가 쓰는가"로 정합니다.

### 29-3 체력 컴포넌트

Chapter 24에서는 체력을 캐릭터 클래스에 넣고 `TakeDamage`를 재정의해 깎았습니다. 이 방식은 `TakeDamage`를 재정의한 클래스만 체력을 가질 수 있다는 한계가 있습니다. 부서지는 상자를 만들려면 상자 클래스에도 같은 체력 변수와 `TakeDamage`를 또 써야 합니다. 체력을 컴포넌트로 옮기면 상자에는 컴포넌트를 붙이기만 하면 됩니다.

컴포넌트가 데미지를 직접 받으려면 데미지가 들어오는 순간을 알아야 합니다. 모든 액터는 피해를 받으면 **OnTakeAnyDamage**라는 델리게이트를 방송합니다. Chapter 24에서 `ApplyDamage`를 부르면 받는 쪽의 `TakeDamage`가 실행된다고 배웠는데, 엔진의 기본 `TakeDamage`가 그 안에서 이 델리게이트를 방송합니다. 컴포넌트가 주인 액터의 `OnTakeAnyDamage`에 등록해 두면, 주인이 캐릭터든 상자든 `TakeDamage`를 따로 쓰지 않아도 피해를 받을 수 있습니다.

1. **툴 → 새로운 C++ 클래스**를 누른다.
2. 부모 클래스로 **액터 컴포넌트**를 고르고 **다음**을 누른다.
3. 이름을 `HealthComponent`로 짓고 **클래스 생성**을 누른다.

만들어진 헤더의 `UCLASS` 줄에는 `meta = (BlueprintSpawnableComponent)`가 들어 있습니다. 이 지정자가 있어야 블루프린트의 **추가** 버튼 목록에 컴포넌트가 나타납니다. 지우지 않습니다.

```cpp
// HealthComponent.h — #include 아래, UCLASS() 위
class AController;

DECLARE_DYNAMIC_MULTICAST_DELEGATE_TwoParams(FOnHealthChangedDelegate, float, Current, float, Max);
DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FOnDeathDelegate, AController*, Killer);

// 클래스 안 (마법사가 만든 생성자 선언은 그대로 둔다)
public:
	void ReduceHealth(float Amount, AController* DamageInstigator);
	void Heal(float Amount);

	UFUNCTION(BlueprintPure, Category = Health)
	float GetHealthPercent() const { return CurrentHealth / MaxHealth; }

	UFUNCTION(BlueprintPure, Category = Health)
	float GetCurrentHealth() const { return CurrentHealth; }

	UFUNCTION(BlueprintPure, Category = Health)
	float GetMaxHealth() const { return MaxHealth; }

	bool IsDead() const { return CurrentHealth <= 0.0f; }

	UPROPERTY(BlueprintAssignable, Category = Health)
	FOnHealthChangedDelegate OnHealthChanged;

	UPROPERTY(BlueprintAssignable, Category = Health)
	FOnDeathDelegate OnDeath;

protected:
	virtual void BeginPlay() override;

private:
	UFUNCTION()
	void HandleTakeAnyDamage(AActor* DamagedActor, float Damage, const class UDamageType* DamageType,
		AController* InstigatedBy, AActor* DamageCauser);

	UPROPERTY(EditAnywhere, Category = Health, meta = (ClampMin = "1.0"))
	float MaxHealth = 100.0f;

	UPROPERTY(VisibleInstanceOnly, Category = Health)
	float CurrentHealth = 100.0f;
```

#### 코드 해석

- `class AController;`는 **전방 선언**입니다. 델리게이트 선언이 `AController*`를 쓰는데 헤더를 통째로 포함하지 않고 "이런 클래스가 있다"고만 알립니다. 빼면 델리게이트 줄에서 모르는 형식이라는 오류가 납니다.
- `FOnHealthChangedDelegate`는 Chapter 25에서 캐릭터에 만들었던 것과 같은 이름, 같은 모양입니다. 이름을 그대로 쓰므로 체력바 쪽 커스텀 이벤트의 `Current`, `Max` 핀도 그대로 맞습니다. 대신 캐릭터 헤더의 옛 선언은 29-4에서 반드시 지웁니다.
- `FOnDeathDelegate`는 쓰러뜨린 컨트롤러 `Killer`를 함께 전달합니다. Chapter 24의 `OnCharacterDead`가 `Killer`를 받으므로 그대로 넘겨줄 수 있습니다.
- `ReduceHealth`와 `Heal`이 체력을 바꾸는 유일한 길입니다. 길이 두 개뿐이라 체력이 바뀔 때 방송을 빠뜨릴 일이 없습니다.
- `GetHealthPercent`, `GetCurrentHealth`, `GetMaxHealth`에 `BlueprintPure`를 붙여 위젯 블루프린트에서 실행 핀 없이 값을 꺼낼 수 있게 했습니다. 변수 자체는 `private`이라 블루프린트가 직접 바꿀 수 없고, 읽는 길만 열어 둡니다. `ClampMin = "1.0"`은 디테일 패널에서 `MaxHealth`를 `0`으로 넣지 못하게 막아 나누기 오류를 예방합니다.
- `HandleTakeAnyDamage`는 `OnTakeAnyDamage`에 등록할 함수라 매개변수 다섯 개를 엔진이 정한 순서 그대로 적고 `UFUNCTION()`을 붙입니다. 다이내믹 델리게이트에 등록하는 함수는 `UFUNCTION()`이 없으면 등록되지 않습니다.

```cpp
// HealthComponent.cpp
#include "HealthComponent.h"

UHealthComponent::UHealthComponent()
{
	PrimaryComponentTick.bCanEverTick = false;
}

void UHealthComponent::BeginPlay()
{
	Super::BeginPlay();
	CurrentHealth = MaxHealth;

	AActor* Owner = GetOwner();
	if (Owner != nullptr)
	{
		Owner->OnTakeAnyDamage.AddDynamic(this, &UHealthComponent::HandleTakeAnyDamage);
	}
}

void UHealthComponent::HandleTakeAnyDamage(AActor* DamagedActor, float Damage, const UDamageType* DamageType,
	AController* InstigatedBy, AActor* DamageCauser)
{
	ReduceHealth(Damage, InstigatedBy);
}

void UHealthComponent::ReduceHealth(float Amount, AController* DamageInstigator)
{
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
	if (Amount <= 0.0f || IsDead())
	{
		return;
	}

	CurrentHealth = FMath::Clamp(CurrentHealth + Amount, 0.0f, MaxHealth);
	OnHealthChanged.Broadcast(CurrentHealth, MaxHealth);
}
```

#### 코드 해석

- 생성자에서 `bCanEverTick`을 `false`로 바꿉니다. 체력은 피해나 회복이 있을 때만 바뀌므로 매 프레임 실행할 일이 없습니다. 마법사가 만든 `TickComponent` 함수는 선언과 정의 모두 지워도 됩니다.
- `BeginPlay`에서 `CurrentHealth`를 `MaxHealth`로 채웁니다. 블루프린트에서 `MaxHealth`를 `40`으로 바꿨다면 시작 체력도 `40`이 됩니다. 이 줄을 빼면 최대 체력은 `40`인데 현재 체력은 `100`인 이상한 상태로 시작합니다.
- `GetOwner()`는 이 컴포넌트가 붙은 액터입니다. 그 액터의 `OnTakeAnyDamage`에 등록하므로 주인이 무엇이든 상관없습니다.
- `HandleTakeAnyDamage`는 받은 피해량과 공격한 컨트롤러를 `ReduceHealth`에 그대로 넘기기만 합니다. 피해를 받는 길과 체력을 깎는 길을 나눠 두면, 나중에 독 장판처럼 컨트롤러 없이 체력을 깎을 때도 `ReduceHealth`를 바로 부를 수 있습니다.
- `ReduceHealth`의 첫 `if`는 잘못된 값과 이미 쓰러진 상태를 걸러 냅니다. 이 검사가 없으면 쓰러진 적을 한 번 더 쏠 때 `OnDeath`가 다시 방송되어 점수가 두 번 오릅니다.
- 체력이 `0`이 되면 `OnDeath`를 방송합니다. 쓰러졌을 때 무엇을 할지는 컴포넌트가 아니라 이 컴포넌트를 가진 액터가 정합니다. 캐릭터는 점수를 알리고, 상자는 그냥 사라지는 식입니다.
- `Heal`도 쓰러진 뒤에는 동작하지 않습니다. 쓰러진 캐릭터가 회복 아이템에 닿아 되살아나는 일을 막습니다.

빌드해서 오류가 없으면 성공입니다. 아직 아무 액터에도 붙이지 않았으므로 플레이 결과는 그대로입니다.

### 29-4 캐릭터와 체력바를 컴포넌트에 연결

이제 캐릭터가 자기 체력 대신 컴포넌트를 쓰게 합니다. 핵심은 **지우는 것**입니다. 캐릭터에 체력이 남아 있으면 체력이 두 군데서 따로 깎여 어느 쪽이 진짜인지 알 수 없게 됩니다.

먼저 `MyCharacter.h`와 `MyCharacter.cpp`에서 아래를 지운다.

1. Chapter 24에서 넣은 `MaxHealth`, `Health` 변수.
2. Chapter 24에서 넣은 `TakeDamage` 선언과 정의 전체.
3. Chapter 25에서 넣은 `FOnHealthChangedDelegate` 선언 줄과 `OnHealthChanged` 변수.

`TakeDamage`를 지워도 데미지는 그대로 들어옵니다. 부모 클래스의 `TakeDamage`가 실행되며 `OnTakeAnyDamage`를 방송하고, 그 방송을 `HealthComponent`가 받기 때문입니다. 다만 Chapter 24의 24-5에서 `TakeDamage` 안에 넣은 `StartHitFlash()` 호출도 함께 사라지므로, 같은 방송을 캐릭터도 받아 번쩍이게 옮깁니다. 피격 플래시 변수와 함수(`FlashMaterials`, `StartHitFlash` 등)는 지우지 않습니다. 그다음 컴포넌트를 붙입니다.

```cpp
// MyCharacter.h 의 클래스 안
public:
	class UHealthComponent* GetHealthComponent() const { return HealthComponent; }

private:
	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = Stat, meta = (AllowPrivateAccess = "true"))
	class UHealthComponent* HealthComponent;

	UFUNCTION()
	void HandleDeath(AController* Killer);

	UFUNCTION()
	void HandleHitFlash(AActor* DamagedActor, float Damage, const class UDamageType* DamageType,
		AController* InstigatedBy, AActor* DamageCauser);
```

```cpp
// MyCharacter.cpp
#include "HealthComponent.h"

// 생성자 안
HealthComponent = CreateDefaultSubobject<UHealthComponent>(TEXT("HealthComponent"));

// BeginPlay 안, Chapter 24의 게임모드 등록 코드 아래
HealthComponent->OnDeath.AddDynamic(this, &AMyCharacter::HandleDeath);
OnTakeAnyDamage.AddDynamic(this, &AMyCharacter::HandleHitFlash);

void AMyCharacter::HandleDeath(AController* Killer)
{
	OnCharacterDead.Broadcast(Killer);
	Destroy();
}

void AMyCharacter::HandleHitFlash(AActor* DamagedActor, float Damage, const UDamageType* DamageType,
	AController* InstigatedBy, AActor* DamageCauser)
{
	StartHitFlash();
}
```

#### 코드 해석

- `CreateDefaultSubobject`는 Chapter 17에서 컴포넌트를 붙일 때 쓴 함수와 같습니다. 생성자에서 만들어야 블루프린트 컴포넌트 패널에 보이고 디테일 패널에서 값을 고칠 수 있습니다.
- `VisibleAnywhere`라서 블루프린트에서 컴포넌트 자체를 다른 것으로 바꿀 수는 없지만, 선택해서 `MaxHealth` 같은 안쪽 값은 고칠 수 있습니다.
- `OnDeath.AddDynamic`으로 "체력이 0이 되면 `HandleDeath`를 불러 달라"고 등록합니다. 생성자가 아니라 `BeginPlay`에서 등록하는 것은 Chapter 22에서 델리게이트를 등록했을 때와 같은 이유입니다. 게임이 시작된 실제 객체에 등록해야 합니다.
- `HandleDeath`는 Chapter 24에서 `TakeDamage` 안에 있던 사망 처리를 그대로 옮긴 것입니다. `OnCharacterDead`를 방송해 게임모드에 알리고 사라집니다. 점수 계산은 여전히 게임모드의 `OnCharacterDead` 한 곳에서 합니다.
- `HandleHitFlash`는 `HealthComponent`가 등록한 것과 같은 `OnTakeAnyDamage` 방송에 캐릭터도 등록한 함수입니다. 다이내믹 멀티캐스트 델리게이트라서 여러 함수가 함께 등록될 수 있습니다. 체력은 컴포넌트가 깎고, 번쩍이는 연출은 캐릭터가 맡습니다. 이 등록을 빠뜨리면 체력은 줄어드는데 맞아도 번쩍이지 않습니다.
- `GetHealthComponent`는 다른 클래스가 캐릭터의 체력을 확인해야 할 때 쓰는 통로입니다. 변수는 `private`으로 두고 꺼내는 함수만 공개합니다.

빌드한 뒤 체력바 위젯이 캐릭터 대신 컴포넌트의 방송을 받도록 고칩니다. 캐릭터의 `OnHealthChanged`를 지웠으므로 이대로 열면 `WBP_HealthBar`의 `Bind Event to On Health Changed` 노드에 오류 표시가 붙어 있습니다.

1. `WBP_HealthBar`를 열고 그래프 탭으로 간다.
2. 오류가 난 `Bind Event to On Health Changed` 노드를 지운다. 커스텀 이벤트는 남긴다.
3. **Event Construct** 뒤 캐릭터 캐스트 결과 핀에서 `Health Component` 변수를 꺼낸다.
4. `Health Component`의 결과 핀에서 `Bind Event to On Health Changed`를 꺼낸다.
5. 남겨 둔 커스텀 이벤트의 빨간 델리게이트 핀을 새 노드의 **Event** 핀에 연결한다.
6. 캐스트의 실행 핀을 새 `Bind Event` 노드에 연결한다.
7. Chapter 25의 25-8에서 처음 값을 넣으려고 캐릭터에서 꺼낸 `Health`, `Max Health` 노드도 오류가 나 있다. 둘을 지우고, 3번의 `Health Component` 결과에서 `Get Current Health`와 `Get Max Health`를 꺼내 `Handle Health Changed` 호출 노드의 **Current**와 **Max**에 연결한 뒤 **컴파일**을 누른다.

![Event Construct에서 캐스트 결과의 Health Component로 On Health Changed에 HandleHealthChanged를 등록하는 그래프: 1 Health Component, 2 Bind Event to On Health Changed, 3 HandleHealthChanged 커스텀 이벤트](./img/29-widget-bind-health-component.png)

#### 노드 해석

- 캐스트까지는 Chapter 25와 같습니다. 화면을 가진 플레이어의 폰을 캐릭터 클래스로 바꿔야 그 안의 컴포넌트를 꺼낼 수 있습니다.
- `Health Component` 노드는 C++에 만든 `GetHealthComponent` 함수가 아니라 `BlueprintReadOnly`로 공개한 `HealthComponent` 변수를 읽는 노드입니다.
- 델리게이트 이름과 매개변수 모양이 Chapter 25와 같아서 기존 커스텀 이벤트를 그대로 이어 붙일 수 있습니다. 이벤트 안의 `Current ÷ Max → Set Percent`는 고치지 않습니다.

플레이해서 Chapter 25에서 임시로 넣은 자기 데미지 키로 피해를 받았을 때 체력바가 줄어들면 성공입니다. 근접 공격(피해 `50`)으로 적을 두 번 맞히면 Chapter 24처럼 적이 사라지고 점수가 올라야 합니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 빌드할 때 `FOnHealthChangedDelegate` 형식이 다시 정의되었다는 오류 | 캐릭터 헤더의 옛 선언을 지우지 않았습니다. `MyCharacter.cpp`가 두 헤더를 모두 포함하므로 같은 이름이 두 번 선언됩니다. 캐릭터 헤더 쪽을 지웁니다 |
| 한 번 맞았는데 체력이 두 배로 깎인다 | 캐릭터의 `TakeDamage` 재정의를 남겨 두고 그 안에서도 체력을 깎고 있습니다. `TakeDamage`를 지웁니다 |
| 맞아도 체력바가 움직이지 않는다 | `Bind Event` 노드의 실행 핀이 이어져 있지 않거나, 컴포넌트가 아닌 다른 대상에서 꺼냈습니다. 6번 단계를 확인합니다 |
| 위젯 컴파일 오류가 남고 시작할 때 체력 글자가 비어 있다 | 처음 값을 넣는 호출이 아직 캐릭터의 지운 `Health`, `Max Health`를 읽고 있습니다. 7번 단계대로 컴포넌트의 getter로 바꿉니다 |

### 29-5 함정, 회복 아이템, 부서지는 상자

체력이 컴포넌트가 되었으니 레벨에 놓는 오브젝트와 쉽게 이어집니다. 밟으면 피해를 주는 함정과 먹으면 체력이 차는 회복 아이템을 만듭니다. 둘 다 "무언가 닿으면 그 대상의 체력을 바꾼다"는 같은 일을 하므로 클래스 하나로 만들고 값만 다르게 씁니다. Chapter 10에서 블루프린트로 만든 오버랩 감지를 C++로 옮긴 것입니다.

1. **툴 → 새로운 C++ 클래스**로 부모가 **액터**인 클래스를 만들고 이름을 `DamageVolume`으로 짓는다.
2. 마법사가 만든 생성자와 `BeginPlay` 선언은 그대로 두고, `Tick` 선언과 정의는 지운다.
3. 아래 코드를 헤더의 클래스 안에 추가한다.

```cpp
// DamageVolume.h 의 클래스 안
private:
	UFUNCTION()
	void OnBeginOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
		UPrimitiveComponent* OtherComp, int32 OtherBodyIndex, bool bFromSweep, const FHitResult& SweepResult);

	UPROPERTY(VisibleAnywhere)
	class UBoxComponent* Box;

	UPROPERTY(EditAnywhere, Category = Damage)
	float Amount = 30.0f;

	UPROPERTY(EditAnywhere, Category = Damage)
	bool bIsHeal = false;
```

```cpp
// DamageVolume.cpp
#include "Components/BoxComponent.h"
#include "HealthComponent.h"
#include "Kismet/GameplayStatics.h"

ADamageVolume::ADamageVolume()
{
	PrimaryActorTick.bCanEverTick = false;

	Box = CreateDefaultSubobject<UBoxComponent>(TEXT("Box"));
	Box->SetBoxExtent(FVector(100.0f, 100.0f, 50.0f));
	Box->SetCollisionProfileName(TEXT("OverlapAllDynamic"));
	Box->SetCollisionResponseToAllChannels(ECR_Overlap);
	RootComponent = Box;
}

void ADamageVolume::BeginPlay()
{
	Super::BeginPlay();
	Box->OnComponentBeginOverlap.AddDynamic(this, &ADamageVolume::OnBeginOverlap);
}

void ADamageVolume::OnBeginOverlap(UPrimitiveComponent* OverlappedComponent, AActor* OtherActor,
	UPrimitiveComponent* OtherComp, int32 OtherBodyIndex, bool bFromSweep, const FHitResult& SweepResult)
{
	if (OtherActor == nullptr)
	{
		return;
	}

	if (bIsHeal)
	{
		UHealthComponent* Health = OtherActor->FindComponentByClass<UHealthComponent>();
		if (Health != nullptr && !Health->IsDead() && Health->GetHealthPercent() < 1.0f)
		{
			Health->Heal(Amount);
			Destroy();
		}
	}
	else
	{
		UGameplayStatics::ApplyDamage(OtherActor, Amount, nullptr, this, UDamageType::StaticClass());
	}
}
```

#### 코드 해석

- `OnComponentBeginOverlap`은 블루프린트의 **On Component Begin Overlap** 이벤트와 같은 델리게이트입니다. 등록하는 함수의 매개변수 여섯 개는 엔진이 정한 형태 그대로 적고 `UFUNCTION()`을 붙입니다.
- `OverlapAllDynamic`은 엔진 채널 모두와 오버랩으로 반응하는 프리셋입니다. 그런데 Chapter 23에서 직접 만든 `MyCharacter` 오브젝트 채널은 기본 반응을 블록으로 정했으므로, 프리셋만 지정하면 캐릭터와 막힘으로 반응해 함정이 보이지 않는 벽처럼 될 수 있습니다. `SetCollisionResponseToAllChannels(ECR_Overlap)`으로 직접 만든 채널까지 모두 오버랩으로 한 번 더 정합니다.
- `SetBoxExtent`는 상자의 절반 크기입니다. `(100, 100, 50)`이면 가로세로 2m, 높이 1m인 영역입니다. 블루프린트에서 다시 바꿀 수 있습니다.
- 함정은 `ApplyDamage`로 피해를 요청하기만 합니다. 받는 쪽에 `HealthComponent`가 있으면 29-3에서 등록한 `HandleTakeAnyDamage`가 알아서 체력을 깎습니다. 공격한 컨트롤러 자리에 `nullptr`을 넣었으므로 함정에 쓰러진 적은 누구의 점수도 올리지 않습니다.
- 회복 아이템은 `FindComponentByClass<타입>()`으로 상대의 체력 컴포넌트를 직접 찾습니다. 상대가 캐릭터인지 상자인지 몰라도 체력 컴포넌트만 있으면 회복시킬 수 있습니다. 피해는 데미지 프레임워크라는 정해진 길이 있지만 회복은 없기 때문에 컴포넌트 함수를 직접 부릅니다.
- `GetHealthPercent() < 1.0f` 검사는 체력이 가득 찬 상태에서 아이템을 밟았을 때 아이템이 헛되이 사라지지 않게 합니다. 회복 아이템은 쓰였을 때만 `Destroy`로 사라지고, 함정은 남아서 다시 밟으면 또 피해를 줍니다.

이 클래스는 플레이어의 입력이나 캐릭터 코드와 섞이지 않습니다. 맵에 놓이는 오브젝트의 책임은 그 오브젝트 안에 둡니다. 빌드한 뒤 블루프린트 두 개를 만들어 함정과 회복 아이템으로 씁니다.

4. `DamageVolume`을 부모로 블루프린트 클래스 `BP_Trap`을 만든다. 디테일 패널의 **Damage** 분류에서 **Amount**를 `30`, **Is Heal**은 끈 채로 둔다.
5. 같은 부모로 `BP_HealPickup`을 만든다. **Amount**를 `40`, **Is Heal**에 체크한다.
6. 두 블루프린트에 **추가 → 스태틱 메시**로 모양을 붙인다. 메시의 **콜리전 프리셋**은 `NoCollision`으로 해서 모양이 판정에 끼어들지 않게 한다.
7. 레벨에 하나씩 놓고 플레이한다.

함정을 밟으면 체력바가 30%만큼 줄고, 그 뒤 회복 아이템을 밟으면 체력이 차고 아이템이 사라지면 성공입니다. 체력이 가득 찬 상태에서 회복 아이템을 밟으면 아이템이 그대로 남아야 합니다.

#### 부서지는 상자 (Could)

컴포넌트로 나눈 효과를 가장 잘 보여 주는 예가 부서지는 상자입니다. C++ 코드를 한 줄도 더 쓰지 않습니다.

1. 콘텐츠 브라우저에서 부모가 **액터**인 블루프린트 클래스 `BP_Crate`를 만든다.
2. **추가 → 큐브**로 스태틱 메시를 붙인다.
3. **추가** 버튼 검색 칸에 `Health`를 입력해 `HealthComponent`를 붙인다. 디테일 패널에서 **Max Health**를 `40`으로 한다.
4. 큐브를 선택하고 **콜리전 프리셋**을 `Custom`으로 바꾼 뒤, 트레이스 반응의 `Attack`을 **블록**으로 바꾼다.
5. 컴포넌트 패널에서 `HealthComponent`를 선택하고 디테일 패널 아래 **이벤트**의 **On Death** 옆 `+`를 누른다.
6. 만들어진 이벤트에 `Destroy Actor` 노드를 연결하고 컴파일한다.

#### 노드 해석

- **On Death** 이벤트는 C++에서 `BlueprintAssignable`로 공개한 `OnDeath` 델리게이트입니다. 컴포넌트 이벤트로 바로 만들 수 있어 `Bind Event` 노드가 따로 필요 없습니다.
- 4번이 빠지면 상자가 총알을 맞지 않습니다. Chapter 23에서 `Attack` 채널의 기본 반응을 무시로 정했으므로, 맞아야 하는 물체는 직접 블록으로 바꿔야 Chapter 28의 라인 트레이스와 근접 판정에 걸립니다.
- `BP_Crate`는 캐릭터가 아니라서 `OnCharacterDead`를 방송하지 않습니다. 상자를 부숴도 점수는 오르지 않습니다.

**Use Hitscan**을 켠 상태에서 Chapter 28의 히트스캔 총(`FireDamage` 기본값 `20`)으로 상자를 두 번 맞혀 상자가 사라지면 성공입니다. 상자가 적의 길을 막고 있었다면, 사라진 뒤 적이 그 자리로 지나가게 하려면 Chapter 27의 게임 중 내비 메시 갱신 설정이 필요합니다.

### 29-6 적의 공격

Chapter 26의 적은 플레이어를 보면 쫓아오기만 하고 공격하지 않습니다. 그래서 플레이어는 질 수가 없습니다. 패배 조건을 의미 있게 만들려면 적이 플레이어에게 닿았을 때 피해를 주어야 합니다. 비헤이비어 트리에 공격 태스크를 하나 더합니다. Chapter 26의 `BTT_FindRandomPatrol`과 같은 방식으로 만듭니다.

1. 비헤이비어 트리 에디터 위쪽 **새 태스크**를 누르고 `BTTask_BlueprintBase`를 고른다. 이름을 `BTT_AttackTarget`으로 짓는다.
2. 변수 `TargetKey`를 추가한다. 타입은 **Blackboard Key Selector**, **인스턴스 편집가능**에 체크한다.
3. 변수 `Damage`를 추가한다. 타입은 **Float**, 기본값 `10`, **인스턴스 편집가능**에 체크한다.
4. 이벤트 그래프에 **Event Receive Execute AI**를 만든다.
5. `Get Blackboard Value as Actor` 노드의 **Key**에 `TargetKey`를 연결한다.
6. `Apply Damage` 노드를 만들어 **Damaged Actor**에 5번 결과, **Base Damage**에 `Damage`, **Event Instigator**에 이벤트의 **Owner Controller**, **Damage Causer**에 **Controlled Pawn**을 연결한다.
7. 마지막에 `Finish Execute`를 연결하고 **Success**에 체크한다.

트리에 붙입니다.

8. `BT_Enemy`의 `Chase Player` 시퀀스 아래, 기존 `Move To`의 오른쪽에 `BTT_AttackTarget`을 놓는다. **Target Key**를 `EnemyActor`로 고른다.
9. 그 오른쪽에 `Wait`를 놓고 **대기 시간**을 `1`로 한다.

![BT_Enemy의 Chase Player 시퀀스 아래 Move To, BTT_AttackTarget, Wait를 둔 비헤이비어 트리: 1 Chase Player, 2 Move To, 3 BTT_AttackTarget, 4 Wait 1초](./img/29-bt-chase-attack.png)

#### 노드 해석

- 시퀀스는 자식을 왼쪽부터 하나씩 실행하고 하나라도 실패하면 멈춥니다. `Move To`가 성공했다는 것은 플레이어 곁에 도착했다는 뜻이므로, 그다음 공격 태스크는 닿은 상태에서만 실행됩니다.
- `Apply Damage`는 C++의 `UGameplayStatics::ApplyDamage`와 같은 함수입니다. 플레이어의 `HealthComponent`가 방송을 받아 체력을 깎고 체력바도 함께 줄어듭니다.
- **Event Instigator**에 적의 컨트롤러를 넣었지만, AI 컨트롤러에는 플레이어 스테이트가 없으므로 Chapter 24의 게임모드는 적에게 점수를 주지 않고 넘어갑니다.
- `Wait 1`이 공격 간격입니다. 빼면 붙어 있는 동안 매 순간 공격해 순식간에 쓰러집니다.
- `BP_Enemy`는 Chapter 26에서 `BP_ThirdPersonCharacter`를 복제해 만들었으므로 부모가 `AMyCharacter`이고, 29-4에서 붙인 `HealthComponent`를 이미 갖고 있습니다. 적을 더 약하게 하려면 `BP_Enemy`의 `HealthComponent`에서 **Max Health**를 낮춥니다.

플레이해서 적에게 잡히면 1초마다 체력바가 10%씩 줄면 성공입니다. 줄지 않으면 Chapter 26의 트리 디버깅 방법으로 `BTT_AttackTarget`까지 실행이 내려오는지 먼저 확인합니다.

### 29-7 사운드와 이펙트

지금 총은 쏘아도 아무 소리가 나지 않고, 맞았는지는 디버그 선 색으로만 알 수 있습니다. 플레이어는 디버그 선을 보지 못하므로 "맞혔다"는 느낌이 없습니다. 이렇게 행동의 결과를 소리와 화면으로 돌려주는 것을 **피드백**(feedback)이라고 합니다. 피드백은 기능이 아니라 **사건이 일어난 순간**에 붙입니다. 그래서 먼저 사건과 그 사건이 일어나는 코드 위치를 짝지어 둡니다.

| 사건 | 피드백 예 | 붙일 곳 | 등급 |
|---|---|---|---|
| 발사 | 총성 | `AMyCharacter::Fire` 시작 부분 | Should |
| 명중 | 명중음, 불꽃 | `FireHitscan`의 라인 트레이스가 맞은 직후 | Should |
| 피격 | 피격음, 화면 깜빡임 | `HealthComponent`의 **On Health Changed** 이벤트 | Could |
| 처치 | 짧은 효과음 | `AMyGameMode::OnCharacterDead` | Could |
| 승리·패배 | 결과 화면, 입력 정지 | 29-8의 결과 화면 | Must |

![1인칭 화면에서 상자를 맞힌 자리에서 불꽃이 튀는 모습: 1 명중 지점에서 바깥쪽으로 튄 불꽃, 2 화면 가운데 조준점](./img/29-muzzle-impact-fx.png)

**나이아가라**(Niagara)는 언리얼의 파티클 이펙트 시스템입니다. 불꽃, 연기, 먼지처럼 작은 입자 여러 개로 이루어진 효과를 만들고 재생합니다. C++에서 나이아가라 함수를 쓰려면 모듈을 추가해야 합니다. Chapter 25에서 `"UMG"`를 추가한 것과 같은 방법입니다.

1. `Practice.Build.cs`의 `PublicDependencyModuleNames` 목록에 `"Niagara"`를 추가한다.
2. 에디터를 닫고 빌드한다.
3. 캐릭터 헤더에 에셋을 지정할 변수를 추가한다.

```cpp
// MyCharacter.h 의 클래스 안
private:
	UPROPERTY(EditAnywhere, Category = Feedback)
	class USoundBase* FireSound;

	UPROPERTY(EditAnywhere, Category = Feedback)
	class USoundBase* ImpactSound;

	UPROPERTY(EditAnywhere, Category = Feedback)
	class UNiagaraSystem* ImpactFX;
```

4. Chapter 28에서 나눈 세 함수 중 발사음은 입구인 `Fire`에, 명중 피드백은 라인 트레이스가 있는 `FireHitscan`에 넣는다.

```cpp
// MyCharacter.cpp
#include "NiagaraFunctionLibrary.h"

void AMyCharacter::Fire()
{
	if (FireSound != nullptr)
	{
		UGameplayStatics::PlaySoundAtLocation(this, FireSound, GetActorLocation());
	}

	if (bUseHitscan)
	{
		FireHitscan();
	}
	else
	{
		FireProjectile();
	}
}

// FireHitscan 함수 안, LineTraceSingleByChannel 다음 줄
if (bHit)
{
	if (ImpactSound != nullptr)
	{
		UGameplayStatics::PlaySoundAtLocation(this, ImpactSound, Hit.ImpactPoint);
	}

	if (ImpactFX != nullptr)
	{
		UNiagaraFunctionLibrary::SpawnSystemAtLocation(
			GetWorld(), ImpactFX, Hit.ImpactPoint, Hit.ImpactNormal.Rotation());
	}
}
```

#### 코드 해석

- 변수 타입을 `class USoundBase*`, `class UNiagaraSystem*`처럼 앞에 `class`를 붙여 적었습니다. 헤더에서 전방 선언을 겸하므로 헤더에 `#include`를 늘리지 않아도 됩니다. 실제 함수를 부르는 `.cpp`에서만 `NiagaraFunctionLibrary.h`를 포함합니다.
- `USoundBase`는 사운드 웨이브와 사운드 큐를 모두 담을 수 있는 부모 타입입니다. 어느 쪽 애셋이든 지정할 수 있습니다.
- 모든 재생 앞에 `!= nullptr` 검사를 둡니다. 블루프린트에서 애셋을 지정하지 않았을 때 그냥 소리 없이 넘어가게 합니다. 검사를 빼면 지정하지 않은 상태에서 쏘는 순간 엔진이 멈출 수 있습니다.
- 발사음을 `Fire`에 두면 **Use Hitscan**을 켜든 끄든 쏠 때마다 소리가 납니다. 명중 피드백은 맞은 지점(`Hit`)을 아는 `FireHitscan`에서만 낼 수 있으므로 거기에 둡니다. 발사체 방식의 명중 피드백은 발사체가 부딪히는 `AMyProjectile::OnHit`에 같은 코드를 넣으면 됩니다(Could).
- `PlaySoundAtLocation(기준 객체, 사운드, 위치)`는 그 위치에서 소리를 한 번 재생합니다. 발사음은 캐릭터 위치에서, 명중음은 맞은 지점에서 재생하므로 멀리 있는 적을 맞히면 명중음이 작게 들립니다. 거리에 따라 소리가 줄어드는 것은 사운드 애셋의 감쇠 설정에 따릅니다.
- `SpawnSystemAtLocation(월드, 이펙트, 위치, 회전)`은 이펙트를 한 번 재생하고 끝나면 스스로 사라집니다. 재생한 이펙트를 따로 지울 필요가 없습니다.
- `Hit.ImpactNormal`은 맞은 면이 바라보는 방향입니다. `.Rotation()`으로 회전으로 바꿔 넘기면 불꽃이 벽 안쪽이 아니라 바깥쪽으로 튑니다.
- 명중 피드백은 `bHit` 안에만 둡니다. 허공을 쏘았을 때도 명중음이 나면 플레이어가 맞혔다고 착각합니다.

5. 빌드한 뒤 `BP_ThirdPersonCharacter`의 디테일 패널 **Feedback** 분류에서 세 칸에 애셋을 지정한다.

사운드와 이펙트 애셋은 Fab의 무료 애셋을 받아 씁니다(Chapter 02의 02-8). 중요한 것은 어떤 애셋이냐가 아니라 **사건이 일어난 시점**에 재생을 호출하는 것입니다. 쏠 때 총성이 나고, 적이나 상자를 맞힌 자리에 불꽃이 튀며 명중음이 들리면 성공입니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 빌드할 때 `UNiagaraFunctionLibrary`를 찾을 수 없다는 링크 오류 | `Practice.Build.cs`에 `"Niagara"`를 넣지 않았거나, 넣은 뒤 에디터를 닫지 않고 라이브 코딩으로만 빌드했습니다. 에디터를 닫고 다시 빌드합니다 |
| 벽을 쏘면 불꽃이 나지 않는다 | Chapter 28에서 본 것처럼 벽은 `Attack` 채널을 무시하므로 `bHit`가 거짓입니다. 벽에도 불꽃을 내려면 벽 콜리전의 `Attack` 반응을 블록으로 바꿉니다 |

### 29-8 한 판의 흐름 — 결과 화면과 다시 시작

Chapter 24의 게임모드는 목표 점수에 도달하면 아무 안내 없이 바로 레벨을 다시 열었습니다. 플레이어 입장에서는 이겼는지도 모른 채 갑자기 처음으로 돌아갑니다. 또 지금은 플레이어가 쓰러지면 캐릭터가 `Destroy`되어 화면만 멈춰 있고 아무 일도 일어나지 않습니다. 한 판이 끝나려면 세 가지가 있어야 합니다.

| 요소 | 예제 게임에서 | 맡는 클래스 |
|---|---|---|
| 종료 조건 | 10점 도달은 승리, 플레이어 체력 0은 패배 | `AMyGameMode` — 규칙은 게임모드의 일(Chapter 24) |
| 결과 알림 | 승리·패배 문구가 있는 결과 화면 | `AMyPlayerController` — 화면은 플레이어 컨트롤러의 일(Chapter 25) |
| 다시 시작 | 결과 화면의 **다시 시작** 버튼 | `WBP_Result` |

게임모드가 "끝났다, 이 플레이어가 이겼다"를 정하면, 플레이어 컨트롤러가 그 플레이어의 화면에 결과를 띄웁니다. Chapter 25에서 체력바를 게임모드가 아니라 플레이어 컨트롤러에서 띄운 것과 같은 나눔입니다.

#### 결과 위젯 만들기

1. 콘텐츠 브라우저에서 **유저 인터페이스 → 위젯 블루프린트**를 만들고 이름을 `WBP_Result`로 짓는다.
2. 캔버스 패널을 놓고, 화면 가운데에 **텍스트**를 놓는다. 이름을 `ResultText`로 바꾸고 디테일 패널 위쪽 **변수 여부**에 체크되어 있는지 확인한다.
3. 텍스트 아래에 **버튼**을 놓고 이름을 `RestartButton`으로 바꾼다. 버튼 안에 텍스트를 넣어 `다시 시작`이라고 적는다.
4. `RestartButton`을 선택하고 디테일 패널 아래 **이벤트**의 **On Clicked** 옆 `+`를 누른다.
5. 만들어진 이벤트에 `Open Level (by Name)` 노드를 연결하고, **Level Name** 핀에 `Get Current Level Name` 노드를 연결한다.

#### 노드 해석

- `Get Current Level Name`은 지금 레벨의 이름을 돌려줍니다. 그 이름으로 `Open Level`을 부르면 같은 레벨을 처음부터 다시 엽니다. Chapter 24의 C++ `OpenLevel`과 같은 일입니다.
- 레벨을 다시 열면 캐릭터, 적, 플레이어 스테이트가 모두 새로 만들어지므로 점수와 체력이 처음 값으로 돌아갑니다. Chapter 24에서 `Reset`을 따로 부른 것과 같은 효과가 저절로 납니다.
- 2번에서 이름을 `ResultText`로 정확히 적어야 합니다. 아래 C++ 코드가 이 이름으로 텍스트를 찾습니다.

#### 플레이어 컨트롤러에 결과 띄우기

```cpp
// MyPlayerController.h 의 클래스 안
public:
	void ShowResult(bool bWin);

private:
	UPROPERTY(EditDefaultsOnly, Category = UI)
	TSubclassOf<class UUserWidget> ResultWidgetClass;
```

```cpp
// MyPlayerController.cpp
#include "Components/TextBlock.h"
#include "Kismet/GameplayStatics.h"

// BeginPlay 안, HUD를 띄우는 코드 위
SetInputMode(FInputModeGameOnly());

void AMyPlayerController::ShowResult(bool bWin)
{
	if (ResultWidgetClass == nullptr)
	{
		return;
	}

	UUserWidget* ResultWidget = CreateWidget<UUserWidget>(this, ResultWidgetClass);
	if (ResultWidget == nullptr)
	{
		return;
	}

	UTextBlock* ResultText = Cast<UTextBlock>(ResultWidget->GetWidgetFromName(TEXT("ResultText")));
	if (ResultText != nullptr)
	{
		ResultText->SetText(FText::FromString(bWin ? TEXT("YOU WIN") : TEXT("GAME OVER")));
	}

	ResultWidget->AddToViewport();

	SetShowMouseCursor(true);
	SetInputMode(FInputModeUIOnly());
	UGameplayStatics::SetGamePaused(this, true);
}
```

#### 코드 해석

- `ResultWidgetClass`는 Chapter 25의 `HudClass`와 같은 방식으로 선언합니다. 디테일 패널에서 `WBP_Result`를 고를 수 있습니다.
- `GetWidgetFromName(TEXT("ResultText"))`는 위젯 안에서 그 이름의 위젯을 찾아 돌려줍니다. 돌려주는 타입이 일반 위젯이라 `UTextBlock`으로 캐스트해야 `SetText`를 부를 수 있습니다. 위젯 디자이너에서 이름이 다르면 `nullptr`이 돌아오고 문구만 바뀌지 않습니다.
- 위젯 하나를 승리와 패배에 함께 쓰고 문구만 바꿉니다. 화면을 두 개 만들면 버튼 연결도 두 번 해야 하고, 고칠 때마다 두 곳을 고쳐야 합니다.
- 문구를 영어로 적은 것은 C++ 소스의 한글 문자열이 파일 인코딩 설정에 따라 깨질 수 있기 때문입니다. 한글 문구를 쓰고 싶다면 `WBP_Result`에서 기본 문구를 적고 C++에서는 바꾸지 않는 방법도 있습니다.
- `SetShowMouseCursor(true)`로 마우스 커서를 보이게 해야 버튼을 누를 수 있습니다.
- `SetInputMode(FInputModeUIOnly())`는 입력을 UI에만 보내 캐릭터가 더 움직이거나 쏘지 않게 합니다.
- `SetGamePaused(this, true)`는 게임 세계의 시간을 멈춥니다. 적의 비헤이비어 트리도 멈추므로, 승리 화면이 떠 있는 동안 적이 플레이어를 쓰러뜨려 패배 화면이 겹쳐 뜨는 일을 막습니다. 버튼 클릭은 세계의 시간과 따로 처리되므로 멈춘 상태에서도 눌립니다. 레벨을 다시 열면 일시 정지도 풀립니다.
- `BeginPlay`의 `SetInputMode(FInputModeGameOnly())`는 다시 시작한 뒤를 위한 줄입니다. UI 전용 입력 모드는 레벨을 다시 열어도 남아 있을 수 있어서, 이 줄이 없으면 다시 시작한 뒤 마우스로 시점을 돌릴 수 없는 경우가 생깁니다.

빌드한 뒤 `BP_MyPlayerController`의 디테일 패널에서 **Result Widget Class**를 `WBP_Result`로 지정합니다.

#### 게임모드에서 승리와 패배 정하기

Chapter 24의 `OnCharacterDead`에서 `OpenLevel`을 부르던 승리 처리를 결과 화면으로 바꾸고, 패배를 알리는 함수를 더합니다.

```cpp
// MyGameMode.h 의 클래스 안
public:
	void HandlePlayerDefeated(APlayerController* PlayerController);

private:
	void EndGame(AController* Controller, bool bWin);

	bool bGameOver = false;
```

```cpp
// MyGameMode.cpp
#include "MyPlayerController.h"

void AMyGameMode::OnCharacterDead(AController* Killer)
{
	if (bGameOver || Killer == nullptr)
	{
		return;
	}

	AMyPlayerState* KillerState = Killer->GetPlayerState<AMyPlayerState>();
	if (KillerState == nullptr)
	{
		return;
	}

	KillerState->AddKillScore();

	if (KillerState->GetKillScore() >= MaxKillScore)
	{
		EndGame(Killer, true);
	}
}

void AMyGameMode::HandlePlayerDefeated(APlayerController* PlayerController)
{
	if (bGameOver)
	{
		return;
	}

	EndGame(PlayerController, false);
}

void AMyGameMode::EndGame(AController* Controller, bool bWin)
{
	bGameOver = true;

	AMyPlayerController* MyController = Cast<AMyPlayerController>(Controller);
	if (MyController != nullptr)
	{
		MyController->ShowResult(bWin);
	}
}
```

#### 코드 해석

- `OnCharacterDead`의 마지막 `if`만 바뀌었습니다. `KillerState->Reset()`과 `OpenLevel` 대신 `EndGame(Killer, true)`를 부릅니다. 다시 여는 일은 이제 결과 화면의 버튼이 맡습니다.
- `bGameOver`는 한 판에 결과를 한 번만 내기 위한 표시입니다. 이 검사가 없으면 승리 직후 다른 적이 함정에 쓰러지는 것만으로도 결과 화면이 또 뜰 수 있습니다. 레벨을 다시 열면 게임모드도 새로 만들어지므로 `false`로 돌아갑니다.
- `EndGame`이 승리와 패배를 한 곳에서 처리합니다. 나중에 "끝나면 배경음을 멈춘다" 같은 일을 더할 때 이 함수 하나만 고치면 됩니다.
- `Cast<AMyPlayerController>`가 실패하는 경우는 `Killer`가 플레이어가 아닐 때입니다. 그런 경우는 앞에서 `KillerState` 검사로 이미 걸러지지만, 캐스트 검사를 남겨 두면 게임모드에 다른 플레이어 컨트롤러 클래스를 지정했을 때도 멈추지 않습니다.

#### 플레이어가 쓰러지면 패배 알리기

마지막으로 29-4의 `HandleDeath`를 고칩니다. 지금은 플레이어든 적이든 쓰러지면 `Destroy`됩니다. 플레이어 캐릭터가 사라지면 카메라를 가진 액터가 없어져 화면이 엉뚱한 곳을 비출 수 있습니다. 플레이어는 사라지지 않고 멈추게 하고, 게임모드에 패배를 알립니다.

```cpp
// MyCharacter.cpp
#include "GameFramework/CharacterMovementComponent.h"

void AMyCharacter::HandleDeath(AController* Killer)
{
	OnCharacterDead.Broadcast(Killer);

	APlayerController* PlayerController = Cast<APlayerController>(GetController());
	if (PlayerController != nullptr)
	{
		GetCharacterMovement()->DisableMovement();
		DisableInput(PlayerController);

		AMyGameMode* GameMode = Cast<AMyGameMode>(GetWorld()->GetAuthGameMode());
		if (GameMode != nullptr)
		{
			GameMode->HandlePlayerDefeated(PlayerController);
		}
		return;
	}

	Destroy();
}
```

#### 코드 해석

- `OnCharacterDead`는 지금까지처럼 먼저 방송합니다. 플레이어를 쓰러뜨린 것은 적의 AI 컨트롤러이므로 게임모드는 점수를 올리지 않고 넘어갑니다.
- `Cast<APlayerController>(GetController())`가 성공하면 사람이 조종하는 캐릭터, 실패하면 AI가 조종하는 적입니다. 같은 `AMyCharacter` 클래스를 플레이어와 적이 함께 쓰므로 이렇게 구분합니다.
- `DisableMovement()`는 캐릭터 무브먼트를 멈춰 미끄러지거나 떨어지지 않게 하고, `DisableInput`은 이 캐릭터가 입력을 더 받지 않게 합니다. 결과 화면의 UI 전용 입력 모드와 겹치지만, 위젯을 지정하지 않아 결과 화면이 뜨지 않은 경우에도 쓰러진 캐릭터가 움직이지 않게 지켜 줍니다.
- 플레이어는 `return`으로 빠져나가 `Destroy`되지 않습니다. 적만 지금처럼 사라집니다.
- `MyGameMode.h`는 Chapter 24에서 게임모드 등록을 위해 이미 포함했으므로 다시 넣지 않아도 됩니다.

빌드하고 두 가지를 확인합니다. 테스트를 위해 `BP_MyGameMode`의 **Max Kill Score**를 `2`로 낮추고 적 두 마리를 쓰러뜨렸을 때 "YOU WIN" 화면이 뜨고 적이 멈추면 승리 흐름 성공입니다. 적에게 맞아 체력이 0이 되었을 때 "GAME OVER" 화면이 뜨고, **다시 시작**을 눌러 체력과 점수가 처음 값으로 돌아오면 패배 흐름도 성공입니다.

![목표 점수에 도달해 게임이 멈추고 결과 화면이 뜬 모습: 1 ResultText의 YOU WIN, 2 RestartButton의 다시 시작](./img/29-result-you-win.png)

| 증상 | 원인과 고치는 법 |
|---|---|
| 목표 점수에 도달해도 아무 화면이 뜨지 않는다 | `BP_MyPlayerController`의 **Result Widget Class**가 비어 있거나, 게임모드의 **플레이어 컨트롤러 클래스**가 `BP_MyPlayerController`가 아닙니다 |
| 결과 화면은 뜨는데 문구가 바뀌지 않는다 | 위젯의 텍스트 이름이 `ResultText`가 아닙니다. 대소문자까지 같아야 합니다 |
| 다시 시작 버튼이 눌리지 않는다 | 마우스 커서가 보이지 않거나, 버튼 위를 다른 위젯이 덮고 있습니다. `SetShowMouseCursor(true)`와 위젯 배치 순서를 확인합니다 |

### 29-9 완성 체크리스트

기능이 다 들어간 뒤 거친 부분을 다듬는 일을 **폴리싱**(polishing)이라고 합니다. 만든 사람은 어디를 눌러야 잘 되는지 알기 때문에 문제를 놓치기 쉽습니다. 그래서 확인할 것을 목록으로 정해 두고 하나씩 직접 플레이하며 지웁니다. **Max Kill Score**를 테스트용 `2`로 낮췄다면 마지막에 `10`으로 되돌린 뒤 한 번 더 확인합니다.

| 번호 | 확인할 것 | 확인 방법 | 안 되면 볼 곳 |
|---|---|---|---|
| 1 | 이동, 조준, 발사, 근접 공격이 끊김 없이 동작한다 | 레벨을 한 바퀴 돌며 쏘고 휘두른다 | Chapter 19 입력 매핑, Chapter 22 몽타주 |
| 2 | 맞힌 적의 체력이 줄고 쓰러지면 사라진다 | 적을 쏘아 두 번에 걸쳐 쓰러뜨린다 | 29-3 `OnTakeAnyDamage` 등록, Chapter 23 `Attack` 채널 |
| 3 | 적이 쓰러질 때마다 점수가 1씩 오르고 목표에서 승리 화면이 뜬다 | 적을 하나씩 쓰러뜨리며 개수를 센다 | 29-8 `OnCharacterDead`, Chapter 24 게임모드 등록 |
| 4 | 적에게 잡히면 체력바가 일정 간격으로 줄어든다 | 적 앞에 가만히 서 있는다 | 29-6 `BTT_AttackTarget`, 29-4 위젯 바인딩 |
| 5 | 체력이 0이 되면 캐릭터가 멈추고 패배 화면이 뜬다. 카메라가 이상한 곳을 비추지 않는다 | 함정과 적에게 일부러 맞는다 | 29-8 `HandleDeath`, `HandlePlayerDefeated` |
| 6 | 결과 화면이 한 번만 뜨고, 떠 있는 동안 적이 멈춘다 | 승리 직후 적 곁에 서 있어 본다 | 29-8 `bGameOver`, `SetGamePaused` |
| 7 | 다시 시작한 뒤 점수와 체력이 처음 값이고 마우스로 시점을 돌릴 수 있다 | **다시 시작**을 누르고 바로 움직여 본다 | 29-8 `WBP_Result`, `SetInputMode(FInputModeGameOnly())` |
| 8 | 함정은 남고, 회복 아이템은 체력이 줄었을 때만 쓰이고 사라진다 | 체력이 가득할 때와 줄었을 때 아이템을 밟는다 | 29-5 `DamageVolume` |
| 9 | 발사, 명중에 소리와 이펙트가 붙어 있다 | 적과 허공을 번갈아 쏜다 | 29-7 `Fire`, `FireHitscan`, 애셋 지정 |
| 10 | 출력 로그에 빨간 오류가 없다 | 한 판을 끝까지 한 뒤 **출력 로그**를 확인한다 | 로그에 적힌 클래스와 줄 |

열 항목을 모두 통과하면 Must가 완성된 것입니다. 남은 시간에는 29-1에서 Should와 Could로 적어 둔 항목을 하나씩 넣고, 넣을 때마다 체크리스트를 처음부터 다시 돌립니다. 새 기능이 예전 기능을 망가뜨리지 않았는지 확인하는 습관입니다.

### 29-10 따라하기 — FPS 미니 게임 완성

1. 29-1의 기획서 표를 자신의 게임 내용으로 채우고 항목마다 Must, Should, Could를 붙인다. Must 항목에는 구현 순서 번호를 붙인다.
2. 29-2의 시스템 표를 보며 Chapter 19~28의 클래스와 애셋 이름이 자기 프로젝트에 모두 있는지 확인한다.
3. `HealthComponent`를 만들고 `OnTakeAnyDamage`에 등록해 피해를 받게 한다.
4. 캐릭터에서 `Health`, `MaxHealth`, `TakeDamage`, 옛 `OnHealthChanged`를 지우고 `HealthComponent`를 붙인다. 피격 플래시는 `HandleHitFlash`로 옮긴다. 근접 공격으로 적을 쓰러뜨려 점수가 오르는지 확인한다.
5. `WBP_HealthBar`가 `HealthComponent`의 **On Health Changed**를 받도록 고친다.
6. `DamageVolume`을 만들고 `BP_Trap`, `BP_HealPickup`을 레벨에 놓는다. 여유가 있으면 `BP_Crate`도 만든다.
7. `BTT_AttackTarget`을 만들어 `BT_Enemy`의 `Chase Player` 시퀀스에 붙이고, 적을 여러 마리 놓는다.
8. `Practice.Build.cs`에 `"Niagara"`를 넣고, 발사음은 `Fire`에, 명중음과 명중 이펙트는 `FireHitscan`에 붙인다.
9. `WBP_Result`를 만들고 `ShowResult`, `EndGame`, `HandlePlayerDefeated`로 승리와 패배 화면을 띄운다. `HandleDeath`에서 플레이어는 멈추고 적만 사라지게 한다.
10. 29-9의 체크리스트 열 항목을 통과시키고, 남은 시간에 Should와 Could 항목을 넣는다.

이것으로 혼자 플레이하는 FPS 미니 게임이 시작부터 결과 화면, 다시 시작까지 한 바퀴 돕니다. 같은 게임을 여러 사람이 함께 플레이하도록 고치는 일은 언리얼 멀티플레이 과정에서 이 `Practice` 프로젝트를 이어서 합니다.

## 연습문제

### 1. 구현 순서 고르기

남은 Must 항목이 "결과 화면과 다시 시작", "승리 조건", "체력바 디자인 다듬기" 세 개입니다. 무엇을 가장 먼저 만들어야 하는지 고르고, 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

승리 조건. 이것만 끝나도 이기는 게임이 되어 바로 플레이해 볼 수 있습니다. 결과 화면은 승리 조건이 있어야 띄울 시점이 생기고, 체력바 디자인은 게임이 성립하는 것과 관계가 없습니다.

</details>

### 2. 체력이 두 배로 깎이는 버그

`HealthComponent`를 붙인 뒤 Chapter 24의 `TakeDamage` 재정의를 지우지 않고 그 안에서 `HealthComponent->ReduceHealth(FinalDamage, EventInstigator);`를 부르게 고쳤더니, 한 번 맞을 때 체력이 두 배로 깎였습니다. 원인을 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

`Super::TakeDamage`가 `OnTakeAnyDamage`를 방송해 컴포넌트의 `HandleTakeAnyDamage`가 이미 한 번 깎았는데, `TakeDamage` 안에서 `ReduceHealth`를 또 불렀기 때문입니다. 컴포넌트가 피해를 받는 길이 이미 있으므로 캐릭터의 `TakeDamage` 재정의를 지웁니다.

</details>

### 3. 보이지 않는 벽이 된 함정

`DamageVolume` 생성자에서 `SetCollisionResponseToAllChannels(ECR_Overlap);` 줄을 빼고 빌드했더니, 플레이어가 함정 안으로 들어가지 못하고 막혔습니다. 원인을 쓰세요.

<details>
<summary>정답</summary>

Chapter 23에서 만든 `MyCharacter` 오브젝트 채널의 기본 반응이 블록이라, `OverlapAllDynamic` 프리셋만 쓴 함정은 캐릭터 캡슐에 블록으로 반응합니다. 캐릭터 쪽도 블록이므로 서로 막힙니다. 모든 채널을 오버랩으로 다시 정하는 그 줄이 직접 만든 채널까지 오버랩으로 바꿔 줍니다.

</details>

### 4. 총알이 통과하는 상자

`BP_Crate`에 `HealthComponent`를 붙이고 **On Death**에 `Destroy Actor`까지 연결했는데, 히트스캔 총으로 쏘면 디버그 선이 상자를 지나 빨간색으로 그려지고 상자는 멀쩡합니다. 원인과 고치는 법을 쓰세요.

<details>
<summary>정답</summary>

라인 트레이스는 `ECC_Attack` 채널로 검사하는데, Chapter 23에서 `Attack`의 기본 반응을 무시로 정했으므로 상자가 이 선에 걸리지 않습니다. 상자 메시의 콜리전 프리셋을 `Custom`으로 바꾸고 `Attack` 반응을 블록으로 바꿉니다.

</details>

### 5. 일시 정지를 빼면

`ShowResult`에서 `UGameplayStatics::SetGamePaused(this, true);` 줄을 지우고 승리했습니다. 승리 화면이 떠 있는 동안 어떤 일이 생길 수 있는지, 그때 `bGameOver` 검사가 무엇을 막아 주는지 쓰세요.

<details>
<summary>정답</summary>

적의 비헤이비어 트리가 계속 돌아 적이 다가와 플레이어를 공격하고, 체력이 0이 되면 `HandleDeath`가 실행됩니다. 이때 `bGameOver`가 이미 참이라 `HandlePlayerDefeated`가 바로 돌아가므로 패배 화면이 승리 화면 위에 겹쳐 뜨지는 않습니다. 다만 승리 화면 뒤에서 체력바가 줄어드는 어색한 모습은 남으므로 일시 정지를 함께 씁니다.

</details>

---

[<< 이전 문서](./28-projectile-hitscan.md) / [다음 문서 >>](./30-material-shapes-blend.md)

[상위 문서로 돌아가기](./README.md)
