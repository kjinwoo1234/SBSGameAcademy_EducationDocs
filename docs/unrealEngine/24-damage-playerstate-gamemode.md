# Chapter 24 데미지와 게임 규칙

> 이 장은 Chapter 23을 마친 뒤 합니다. Chapter 23의 `AttackCheck`, Chapter 22의 델리게이트, Chapter 06의 `Lerp`, Chapter 18의 `MyGameMode`와 `PLOG`를 씁니다.

## 학습 목표

- `ApplyDamage`와 `TakeDamage`로 데미지를 주고받는 흐름을 구현할 수 있다.
- 머티리얼 파라미터와 다이내믹 머티리얼 인스턴스로 맞은 캐릭터를 잠깐 번쩍이게 할 수 있다.
- 위젯 블루프린트로 체력을 화면에 표시할 수 있다.
- `PlayerState`에 처치 점수를 기록할 수 있다.
- `GameMode`에서 목표 점수 도달 시 게임을 다시 시작하는 규칙을 만들 수 있다.

## 본문

### 24-1 데미지 프레임워크

Chapter 23에서 공격이 누구에게 맞았는지 알아냈습니다. 이제 맞은 쪽의 체력을 깎아야 합니다. 맞은 액터의 체력 변수를 공격한 쪽에서 직접 고칠 수도 있지만, 그러면 공격하는 코드가 상대의 클래스와 변수 이름을 전부 알아야 합니다. 상자, 문, 적처럼 맞을 수 있는 대상이 늘어날 때마다 공격 코드를 고쳐야 합니다.

언리얼은 모든 액터에 공통으로 쓰는 데미지 전달 통로를 제공합니다.

| 쪽 | 하는 일 | 함수 |
|---|---|---|
| 주는 쪽 | "이 액터에게 이만큼 피해를 줘"라고 요청한다 | `UGameplayStatics::ApplyDamage` |
| 받는 쪽 | 피해를 받았을 때 할 일을 정한다 | `AActor::TakeDamage`를 재정의 |

주는 쪽은 상대가 무엇인지 몰라도 되고, 받는 쪽은 자기 방식대로 반응하면 됩니다. 상자는 부서지고, 적은 체력이 줄고, 벽은 아무 일도 하지 않습니다. 이렇게 주는 쪽과 받는 쪽이 약속된 함수 하나로만 만나는 구조를 **데미지 프레임워크**(Damage Framework)라고 부릅니다.

### 24-2 데미지 받기

`TakeDamage`는 `AActor`에 선언된 가상 함수(`virtual`)입니다. 모든 액터가 이 함수를 물려받으므로, 자식 클래스에서 재정의(`override`)하기만 하면 "맞았을 때 할 일"을 정할 수 있습니다. Chapter 15에서 `BeginPlay`와 `Tick`을 재정의한 것과 같은 방법입니다.

| 매개변수 | 의미 |
|---|---|
| `DamageAmount` | 받은 피해량 |
| `DamageEvent` | 피해의 종류와 상세 정보를 담은 구조체 |
| `EventInstigator` | 피해를 일으킨 컨트롤러. 누가 공격했는가 |
| `DamageCauser` | 피해를 직접 입힌 액터. 무엇에 맞았는가 |
| 반환값 | 실제로 적용된 피해량 |

캐릭터에 체력을 추가하고 `TakeDamage`를 재정의합니다.

```cpp
// MyCharacter.h
public:
	virtual float TakeDamage(float DamageAmount, struct FDamageEvent const& DamageEvent,
		class AController* EventInstigator, AActor* DamageCauser) override;

private:
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Stat, meta = (AllowPrivateAccess = "true"))
	float MaxHealth = 100.0f;

	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Stat, meta = (AllowPrivateAccess = "true"))
	float Health = 100.0f;
```

#### 코드 해석

- `struct FDamageEvent`, `class AController`처럼 앞에 `struct`, `class`를 붙이면 헤더에서 `#include` 없이 그런 타입이 있다고만 알립니다(전방 선언). 헤더가 다른 헤더를 덜 끌어와서 빌드가 빨라집니다.
- `override`는 부모의 가상 함수를 재정의한다는 표시입니다. 매개변수 하나라도 틀리게 적으면 컴파일러가 오류로 알려 주므로 빼지 않습니다.
- `MaxHealth`는 `EditAnywhere`라서 `BP_ThirdPersonCharacter`의 디테일 패널에서 캐릭터마다 다르게 정할 수 있습니다.
- `Health`는 `VisibleInstanceOnly`라서 플레이 중 레벨에 놓인 캐릭터를 선택하면 값이 보이지만 고칠 수는 없습니다. `BlueprintReadOnly`는 24-6의 위젯에서 이 값을 읽기 위해 붙였습니다.

```cpp
// MyCharacter.cpp
float AMyCharacter::TakeDamage(float DamageAmount, FDamageEvent const& DamageEvent,
	AController* EventInstigator, AActor* DamageCauser)
{
	const float FinalDamage = Super::TakeDamage(DamageAmount, DamageEvent, EventInstigator, DamageCauser);

	Health = FMath::Clamp(Health - FinalDamage, 0.0f, MaxHealth);
	PLOG(Warning, TEXT("%s took damage %f, Health = %f"), *GetName(), FinalDamage, Health);

	if (Health <= 0.0f)
	{
		Destroy();
	}

	return FinalDamage;
}
```

#### 코드 해석

- `Super::TakeDamage`를 먼저 호출해 엔진의 기본 처리를 거친 피해량을 받습니다. 부모의 처리를 건너뛰면 블루프린트의 `Event AnyDamage` 같은 이벤트가 불리지 않으므로 지우지 않습니다.
- `FMath::Clamp(값, 최솟값, 최댓값)`으로 체력이 `0`보다 작아지거나 `MaxHealth`보다 커지지 않게 합니다. 빼면 체력이 `-50`처럼 음수가 되어 화면에 그대로 찍힙니다.
- `PLOG`는 Chapter 18에서 만든 로그 매크로입니다. 체력이 제대로 줄어드는지 출력 로그로 확인합니다.
- `Destroy()`는 액터를 레벨에서 없애는 함수입니다. 쓰러지는 애니메이션은 아직 없으므로 지금은 바로 사라집니다.
- 실제로 적용한 피해량을 돌려줍니다. 방어력으로 피해를 줄이는 게임이라면 줄인 값을 돌려주면 됩니다.

### 24-3 데미지 주기

Chapter 23의 `AttackCheck`에서 로그를 찍던 부분을 데미지 요청으로 바꿉니다.

```cpp
// MyCharacter.cpp
#include "Kismet/GameplayStatics.h"

// AttackCheck 함수 안
if (bResult && HitResult.GetActor() != nullptr)
{
	UGameplayStatics::ApplyDamage(
		HitResult.GetActor(),
		50.0f,
		GetController(),
		this,
		UDamageType::StaticClass());
}
```

#### 코드 해석

- `#include "Kismet/GameplayStatics.h"`는 `UGameplayStatics`가 선언된 헤더입니다. 빼면 `UGameplayStatics`를 찾을 수 없다는 컴파일 오류가 납니다.
- `ApplyDamage(받을 액터, 피해량, 공격한 컨트롤러, 피해를 입힌 액터, 데미지 타입 클래스)` 형태입니다. 받을 액터가 무엇이든 상관없이 그 액터의 `TakeDamage`를 불러 줍니다.
- `HitResult.GetActor() != nullptr` 검사는 Chapter 23에서 본 것처럼 맞은 것이 액터가 아닐 수도 있어서 넣습니다.
- `GetController()`는 이 캐릭터를 조종하는 컨트롤러입니다. 받는 쪽의 `EventInstigator`로 전달되어 "누가 때렸는지"를 알려 줍니다. 24-7에서 점수를 올릴 사람을 찾을 때 씁니다.
- `this`는 받는 쪽의 `DamageCauser`가 됩니다. 칼이나 총알처럼 무기 액터가 따로 있으면 그 액터를 넘깁니다.
- `UDamageType`은 불, 독처럼 피해의 종류를 구분할 때 쓰는 클래스입니다. 구분이 필요 없으면 기본 클래스를 넘깁니다.

빌드하고 레벨에 놓인 캐릭터를 두 번 공격했을 때 출력 로그에 체력이 `50`, `0`으로 찍히고 캐릭터가 사라지면 성공입니다.

로그가 하나도 찍히지 않으면 먼저 Chapter 23의 `Hit Actor` 로그가 찍히는지 확인합니다. 그 로그도 없다면 공격 판정 문제이고, 그 로그는 있는데 체력 로그가 없다면 피해량을 `0`으로 넘기지 않았는지 봅니다. `ApplyDamage`는 피해량이 `0`이면 `TakeDamage`를 아예 부르지 않습니다.

한 점에 주는 피해와 폭발처럼 범위에 주는 피해를 구분하고 싶을 때는 `ApplyDamage` 대신 `ApplyPointDamage`나 `ApplyRadialDamage`를 씁니다. 받는 쪽에서는 `DamageEvent.IsOfType(FPointDamageEvent::ClassID)`로 어떤 종류인지 확인해 맞은 위치 같은 추가 정보를 꺼낼 수 있습니다. 이 타입들을 쓰려면 `#include "Engine/DamageEvents.h"`가 필요합니다.

| 함수 | 피해 방식 | 받는 쪽이 더 알 수 있는 것 | 쓰는 곳 |
|---|---|---|---|
| `ApplyDamage` | 대상 하나에 그냥 피해 | 없음 | 근접 공격, 함정 |
| `ApplyPointDamage` | 한 점에 맞은 피해 | 맞은 위치, 맞은 방향, 맞은 뼈 이름 | 총알, 화살, 머리 맞히기 |
| `ApplyRadialDamage` | 한 점 주변 범위에 피해 | 폭발 중심과 반지름 | 수류탄, 폭발통 |

### 24-4 피격 플래시 — 머티리얼 만들기

지금은 공격이 맞았는지 출력 로그를 봐야만 알 수 있습니다. 플레이어는 로그를 보지 않으므로, 맞은 순간 화면에서 바로 알아챌 표시가 필요합니다. 액션 게임에서 가장 흔한 방법은 맞은 몸이 아주 잠깐 하얗게(또는 빨갛게) 번쩍였다가 원래 색으로 돌아오는 연출입니다. 이것을 **피격 플래시**(Hit Flash)라고 합니다. `0.2`초 정도의 짧은 번쩍임만으로도 "맞았다"는 느낌이 크게 살아납니다.

몸의 색은 머티리얼이 정합니다. 그러니 머티리얼에 "얼마나 번쩍일지"를 정하는 숫자 칸 하나를 만들고, 게임 중에 C++에서 그 숫자를 `1`로 올렸다가 `0`까지 줄이면 됩니다. 0이면 원래 몸, 1이면 완전히 번쩍이는 몸, 0.5면 그 중간입니다. "두 값 사이를 숫자 하나로 섞는다"는 것은 Chapter 06에서 배운 **`Lerp`**(선형 보간)가 하는 일 그대로입니다.

머티리얼 밖에서 값을 바꿀 수 있는 칸을 **머티리얼 파라미터**(Material Parameter)라고 합니다. Chapter 04에서 상수 노드를 **파라미터로 변환**해 `Tiling` 값을 머티리얼 인스턴스에서 바꿨던 것이 바로 파라미터입니다. 피격 플래시에는 파라미터 두 개를 둡니다.

| 파라미터 | 노드 종류 | 기본값 | 뜻 |
|---|---|---|---|
| `FlashAmount` | 스칼라 파라미터(Scalar Parameter) | `0` | 번쩍임의 세기. `0`이면 꺼짐, `1`이면 최대 |
| `FlashColor` | 벡터 파라미터(Vector Parameter) | 흰색 `(1, 1, 1)` | 번쩍일 때의 색 |

번쩍이는 색은 **이미시브 컬러**에 넣습니다. Chapter 06에서 본 것처럼 이미시브 컬러는 물체가 스스로 내는 빛이라서 조명이 어두운 곳에서도 또렷하게 보입니다. 베이스 컬러를 하얗게 바꾸는 방법도 있지만, 베이스 컬러는 조명을 받아야 보이는 색이라 그늘에 서 있는 적은 번쩍여도 잘 보이지 않습니다.

템플릿 마네킹의 머티리얼은 노드가 많아서 처음 다루기에는 복잡합니다. 여기서는 단색 몸 머티리얼을 새로 만들어 마네킹에 입힙니다.

1. 콘텐츠 브라우저에 `Materials` 폴더를 만들고 그 안에서 우클릭해 **머티리얼**을 누른다. 이름은 `M_CharacterBody`로 한다.
2. 더블클릭해 머티리얼 에디터를 연다.
3. `V`를 누른 채 그래프를 클릭해 벡터 파라미터 노드를 만든다. 디테일 패널에서 **파라미터 이름**을 `BodyColor`로, 디폴트 값을 회색 `(0.5, 0.5, 0.5)`로 정하고 결과 노드의 **베이스 컬러**에 연결한다.
4. 다시 `V`를 누른 채 클릭해 벡터 파라미터를 하나 더 만든다. 파라미터 이름을 `FlashColor`로, 디폴트 값을 흰색 `(1, 1, 1)`로 정한다.
5. `S`를 누른 채 클릭해 스칼라 파라미터 노드를 만든다. 파라미터 이름을 `FlashAmount`로, 디폴트 값을 `0`으로 둔다.
6. `3`을 누른 채 클릭해 상수 3 벡터 노드를 만들고 값을 검정 `(0, 0, 0)`으로 둔다.
7. `L`을 누른 채 클릭해 `Lerp` 노드를 만든다. **A**에 검정 상수, **B**에 `FlashColor`, **Alpha**에 `FlashAmount`를 연결한다.
8. `Lerp`의 출력을 결과 노드의 **이미시브 컬러**에 연결한다.
9. 위쪽 **적용**과 **저장**을 누른다.

![M_CharacterBody 머티리얼 그래프: 1 BodyColor에서 베이스 컬러로 가는 선, 2 검정 상수(0,0,0)와 FlashColor, 3 FlashAmount에서 Lerp의 Alpha로 가는 선, 4 Lerp에서 이미시브 컬러로 가는 선](./img/24-hit-flash-material.png)

#### 노드 해석

- `Lerp`의 A는 Alpha가 `0`일 때, B는 Alpha가 `1`일 때의 값입니다. A가 검정이므로 `FlashAmount`가 `0`이면 이미시브가 검정, 곧 스스로 내는 빛이 전혀 없어 원래 몸 그대로 보입니다.
- `FlashAmount`를 `1`로 올리면 이미시브가 `FlashColor`가 되어 몸 전체가 그 색으로 빛납니다. `0.5`면 절반 세기로 빛납니다.
- `FlashAmount`의 기본값을 `0`으로 두는 것이 중요합니다. `1`로 두면 게임을 시작하자마자 모든 캐릭터가 하얗게 빛나는 채로 서 있습니다.
- 파라미터 이름은 C++에서 글자 그대로 찾습니다. `Flash Amount`처럼 띄어 쓰거나 대소문자를 다르게 쓰면 C++에서 값을 바꿔도 아무 일도 일어나지 않고 오류도 나지 않습니다.
- 흰색보다 더 강하게 번쩍이게 하려면 `FlashColor`에 `(5, 5, 5)`처럼 `1`보다 큰 값을 넣습니다. 이미시브는 `1`을 넘는 값을 받을 수 있고, 클수록 더 밝게 빛나 보입니다.

이제 마네킹에 입힙니다.

10. `M_CharacterBody`를 우클릭해 **머티리얼 인스턴스 생성**을 누르고 이름을 `MI_CharacterBody`로 한다.
11. `BP_ThirdPersonCharacter`를 열고 **컴포넌트** 패널에서 **메시**를 선택한다.
12. 디테일 패널의 **머티리얼** 항목에 있는 칸마다 `MI_CharacterBody`를 지정한다. 마네킹은 몸 부위별로 칸이 둘 이상 있으므로 모든 칸을 바꾼다.
13. 컴파일하고 저장한다.

뷰포트의 마네킹이 회색 단색으로 바뀌면 성공입니다. 아직은 `FlashAmount`가 `0`이라 번쩍이지 않습니다. `MI_CharacterBody`를 열어 `FlashAmount`에 체크하고 값을 `1`로 바꾸면 미리보기와 뷰포트의 마네킹이 하얗게 빛나는 것을 볼 수 있습니다. 확인했으면 다시 `0`으로 되돌립니다.

원래 마네킹 겉모습에 번쩍임을 더하고 싶다면, 마네킹 머티리얼 인스턴스의 부모 머티리얼을 복제해 이미시브 컬러로 들어가는 선 앞에 같은 `Lerp`를 끼워 넣으면 됩니다. 이때는 A에 검정 대신 원래 이미시브 컬러에 연결되어 있던 값을 넣습니다.

### 24-5 피격 플래시 — 다이내믹 머티리얼 인스턴스

`MI_CharacterBody`에서 `FlashAmount`를 `1`로 바꾸면 레벨에 놓인 캐릭터가 **모두** 함께 번쩍입니다. 모든 캐릭터가 같은 머티리얼 인스턴스 애셋 하나를 함께 쓰고 있기 때문입니다. 피격 플래시는 맞은 캐릭터 한 명만 번쩍여야 하고, 값은 에디터가 아니라 게임 실행 중에 바뀌어야 합니다.

이럴 때 쓰는 것이 **다이내믹 머티리얼 인스턴스**(Material Instance Dynamic, 줄여서 MID)입니다. 게임이 실행되는 중에 코드로 만드는 머티리얼 인스턴스로, 만든 메시 하나만 씁니다.

| 항목 | 머티리얼 인스턴스(`MI_`) | 다이내믹 머티리얼 인스턴스(MID) |
|---|---|---|
| C++ 클래스 | `UMaterialInstanceConstant` | `UMaterialInstanceDynamic` |
| 만드는 곳 | 콘텐츠 브라우저에서 애셋으로 | 게임 실행 중 C++나 블루프린트에서 |
| 저장 | `.uasset` 파일로 디스크에 남는다 | 메모리에만 있고 게임을 끄면 사라진다 |
| 값을 바꾸는 때 | 에디터에서 편집할 때 | 게임 실행 중 언제든 |
| 함께 쓰는 범위 | 이 애셋을 지정한 모든 메시 | 이 MID를 지정한 메시만(보통 하나) |
| 주로 쓰는 곳 | 빨간 적, 파란 적처럼 값만 다른 변형 애셋 | 피격 플래시, 체력에 따라 바뀌는 색, 사라지는 효과 |

정리하면 MI는 "에디터에서 미리 만들어 두는 변형", MID는 "실행 중에 캐릭터마다 따로 만드는 복사본"입니다. MID도 부모 머티리얼의 파라미터만 바꿀 수 있고 노드 구성은 바꿀 수 없다는 점은 MI와 같습니다.

값을 `1`에서 `0`까지 서서히 줄이는 일에는 **타이머**(Timer)를 씁니다. 타이머는 "이 함수를 몇 초마다 불러 줘"라고 엔진에 맡겨 두는 기능입니다. Chapter 15의 `Tick`으로도 줄일 수 있지만 두 방법은 쓰임이 다릅니다.

| 방법 | 언제 불리나 | 장점 | 단점 |
|---|---|---|---|
| `Tick` | 매 프레임 항상 | 코드가 짧고 `DeltaTime`을 바로 쓸 수 있다 | 번쩍이지 않는 대부분의 시간에도 불린다 |
| 타이머 | 켜 둔 동안 정한 간격마다 | 필요할 때만 돌고 끝나면 끌 수 있다 | 핸들 변수가 필요하고 끄는 것을 잊으면 계속 돈다 |

번쩍임은 맞은 뒤 `0.2`초만 필요하므로 타이머가 더 어울립니다.

캐릭터 헤더에 변수와 함수를 추가합니다.

```cpp
// MyCharacter.h — UCLASS() 위
class UMaterialInstanceDynamic;

// 클래스 안
private:
	void StartHitFlash();
	void UpdateHitFlash();
	void SetFlashAmount(float NewAmount);

	UPROPERTY()
	TArray<UMaterialInstanceDynamic*> FlashMaterials;

	UPROPERTY(EditAnywhere, Category = HitFlash, meta = (AllowPrivateAccess = "true"))
	FLinearColor FlashColor = FLinearColor::White;

	UPROPERTY(EditAnywhere, Category = HitFlash, meta = (AllowPrivateAccess = "true"))
	float FlashDuration = 0.2f;

	float FlashAmount = 0.0f;
	FTimerHandle FlashTimerHandle;
```

#### 코드 해석

- `class UMaterialInstanceDynamic;`은 전방 선언입니다. 헤더에서는 포인터로만 쓰므로 타입 이름만 알리고, 실제 `#include`는 `.cpp`에서 합니다.
- `FlashMaterials`는 메시의 머티리얼 칸마다 하나씩 만든 MID를 담아 두는 배열입니다. 마네킹은 칸이 둘 이상이라 하나만 담으면 몸 일부만 번쩍입니다.
- `UPROPERTY()`를 붙여야 언리얼의 가비지 컬렉션이 이 배열의 MID를 "아직 쓰는 중"으로 압니다. 빼면 MID가 엔진에 의해 지워져 나중에 지워진 객체를 건드리다 크래시가 날 수 있습니다.
- `FlashColor`와 `FlashDuration`은 `EditAnywhere`라서 `BP_ThirdPersonCharacter`의 디테일 패널 **Hit Flash** 항목에서 바꿀 수 있습니다. 적은 빨갛게, 플레이어는 하얗게처럼 블루프린트마다 다르게 정할 수 있습니다.
- `FlashAmount`는 지금 번쩍임 세기를 기억하는 변수입니다. 에디터에서 볼 필요가 없으므로 `UPROPERTY`를 붙이지 않았습니다.
- `FTimerHandle`은 켠 타이머를 가리키는 손잡이입니다. 이 손잡이가 있어야 나중에 같은 타이머를 끌 수 있습니다.

`BeginPlay`에서 MID를 만듭니다. 템플릿 캐릭터의 `BeginPlay`에는 Chapter 19에서 본 입력 매핑 코드가 이미 있으니 그 아래에 추가합니다.

```cpp
// MyCharacter.cpp
#include "Materials/MaterialInstanceDynamic.h"

// BeginPlay 함수 안
for (int32 Index = 0; Index < GetMesh()->GetNumMaterials(); ++Index)
{
	UMaterialInstanceDynamic* FlashMaterial = GetMesh()->CreateDynamicMaterialInstance(Index);
	if (FlashMaterial != nullptr)
	{
		FlashMaterial->SetVectorParameterValue(TEXT("FlashColor"), FlashColor);
		FlashMaterials.Add(FlashMaterial);
	}
}
```

#### 코드 해석

- `GetMesh()->GetNumMaterials()`는 메시의 머티리얼 칸 개수입니다. 칸 수를 직접 `2`처럼 적지 않고 물어보므로 다른 메시로 바꿔도 그대로 동작합니다.
- `CreateDynamicMaterialInstance(칸 번호)`는 그 칸에 지금 들어 있는 머티리얼(`MI_CharacterBody`)을 부모로 하는 MID를 새로 만들고, 그 칸을 MID로 바꿔 끼운 뒤 돌려줍니다. 만들기와 끼우기를 한 번에 해 주는 함수입니다.
- 같은 일을 두 단계로 나누면 `UMaterialInstanceDynamic::Create(부모 머티리얼, 소유 객체)`로 MID를 만들고 `GetMesh()->SetMaterial(칸 번호, MID)`로 끼웁니다. 부모 머티리얼을 칸에 든 것과 다른 것으로 고르고 싶을 때 이 방법을 씁니다.
- `SetVectorParameterValue(TEXT("FlashColor"), FlashColor)`는 블루프린트에서 정한 플래시 색을 머티리얼의 `FlashColor` 파라미터에 넣습니다. 색은 맞을 때마다 바뀌지 않으므로 처음 한 번만 넣습니다.
- `BeginPlay`에서 만드는 이유는 캐릭터마다 하나씩, 게임이 시작될 때 한 번만 만들기 위해서입니다. 맞을 때마다 `CreateDynamicMaterialInstance`를 부르면 그때마다 새 MID가 생겨 메모리를 낭비합니다.
- 블루프린트에서는 `Create Dynamic Material Instance` 노드와 `Set Scalar Parameter Value` 노드로 같은 일을 합니다.

번쩍임을 켜고 줄이는 함수를 만듭니다.

```cpp
// MyCharacter.cpp
static constexpr float FlashInterval = 0.02f;

void AMyCharacter::StartHitFlash()
{
	SetFlashAmount(1.0f);
	GetWorldTimerManager().SetTimer(FlashTimerHandle, this, &AMyCharacter::UpdateHitFlash, FlashInterval, true);
}

void AMyCharacter::UpdateHitFlash()
{
	SetFlashAmount(FlashAmount - FlashInterval / FlashDuration);

	if (FlashAmount <= 0.0f)
	{
		GetWorldTimerManager().ClearTimer(FlashTimerHandle);
	}
}

void AMyCharacter::SetFlashAmount(float NewAmount)
{
	FlashAmount = FMath::Clamp(NewAmount, 0.0f, 1.0f);

	for (UMaterialInstanceDynamic* FlashMaterial : FlashMaterials)
	{
		FlashMaterial->SetScalarParameterValue(TEXT("FlashAmount"), FlashAmount);
	}
}
```

#### 코드 해석

- `FlashInterval`은 타이머가 함수를 부르는 간격(초)입니다. `0.02`초면 1초에 50번 불러서 눈에는 부드럽게 줄어드는 것처럼 보입니다. `0.1`처럼 크게 하면 밝기가 뚝뚝 끊겨 줄어듭니다.
- `StartHitFlash`는 세기를 `1`로 올린 뒤 타이머를 켭니다. `SetTimer(핸들, 객체, 함수, 간격, 반복 여부)` 형태이고, 마지막 `true`는 한 번만이 아니라 계속 반복해서 부르라는 뜻입니다.
- 이미 번쩍이는 중에 또 맞으면 같은 핸들로 `SetTimer`를 다시 부르게 됩니다. 이때는 기존 타이머가 새 타이머로 바뀌고 세기는 다시 `1`부터 시작하므로, 연속으로 맞아도 번쩍임이 자연스럽게 이어집니다.
- `UpdateHitFlash`는 한 번 불릴 때마다 `FlashInterval / FlashDuration`만큼 줄입니다. `0.02 / 0.2 = 0.1`이므로 열 번, 곧 `0.2`초 만에 `0`이 됩니다. `FlashDuration`을 `0.5`로 바꾸면 같은 계산으로 `0.5`초 동안 줄어듭니다.
- `0`이 되면 `ClearTimer`로 타이머를 끕니다. 빼면 세기가 `0`에 머문 채로 타이머가 계속 돌며 쓸데없이 함수를 부릅니다.
- `SetFlashAmount`는 값을 `0`~`1`로 자른 뒤 모든 MID의 `FlashAmount` 파라미터를 바꿉니다. 세 곳에서 같은 일을 하므로 함수 하나로 묶었습니다.
- `SetScalarParameterValue`는 MID에만 있는 함수입니다. `GetMesh()->GetMaterial(0)`로 받은 `MI_CharacterBody` 같은 일반 머티리얼에는 이 함수가 없어서, 실행 중에 값을 바꾸려면 MID가 꼭 필요합니다.
- 캐릭터가 `Destroy`되면 엔진이 그 액터의 타이머를 모두 끄므로 따로 정리하지 않아도 됩니다.

마지막으로 `TakeDamage`에서 부릅니다. 24-2의 `PLOG` 줄 바로 아래에 추가합니다.

```cpp
// MyCharacter.cpp — TakeDamage 함수 안, PLOG 아래
if (FinalDamage > 0.0f)
{
	StartHitFlash();
}
```

#### 코드 해석

- 피해가 실제로 들어갔을 때만 번쩍이게 합니다. 무적 상태처럼 피해를 `0`으로 줄이는 처리를 나중에 넣어도 엉뚱하게 번쩍이지 않습니다.
- 번쩍임을 `ApplyDamage`를 부르는 공격 쪽이 아니라 맞는 쪽의 `TakeDamage`에서 켭니다. 그래서 칼, 총알, 폭발 등 어떤 방법으로 피해를 받아도 똑같이 번쩍입니다. 24-1에서 말한 "받는 쪽은 자기 방식대로 반응한다"의 예입니다.
- 체력이 `0`이 되면 바로 아래에서 `Destroy`되므로 마지막 한 방의 번쩍임은 보이지 않습니다. 나중에 쓰러지는 동작을 넣고 `Destroy`를 그 뒤로 늦추면 마지막 번쩍임도 보입니다.

빌드하고 플레이해서 레벨에 놓인 캐릭터를 공격합니다. 맞은 캐릭터만 하얗게 번쩍였다가 `0.2`초 안에 회색으로 돌아오고, 내 캐릭터는 번쩍이지 않으면 성공입니다. `BP_ThirdPersonCharacter`의 **Flash Color**를 빨강으로 바꾸면 빨갛게 번쩍입니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 전혀 번쩍이지 않는다 | 메시 칸에 아직 마네킹 원래 머티리얼이 들어 있다 | 11~12단계대로 모든 칸을 `MI_CharacterBody`로 바꾼다 |
| 전혀 번쩍이지 않는다 | C++의 파라미터 이름과 머티리얼의 파라미터 이름이 다르다 | 머티리얼 에디터에서 이름을 `FlashAmount`로 정확히 맞춘다 |
| 몸 일부만 번쩍인다 | 칸 하나에만 MID를 만들었거나 칸 하나만 바꿨다 | `GetNumMaterials()`로 모든 칸을 돌고, 모든 칸에 `MI_CharacterBody`를 넣는다 |
| 하얗게 된 채로 돌아오지 않는다 | 머티리얼의 `FlashAmount` 기본값이 `1`이거나 타이머가 켜지지 않았다 | 기본값을 `0`으로 바꾸고 `SetTimer`의 반복 여부가 `true`인지 본다 |

### 24-6 위젯 블루프린트로 체력 표시

피격 플래시로 "맞았다"는 것은 보이지만 "얼마나 남았는지"는 아직 로그로만 알 수 있습니다. 체력을 로그가 아니라 화면에 보여 줍니다. 버튼, 글자, 체력바처럼 화면 위에 그려지는 요소를 통틀어 **UI**(User Interface)라고 합니다. 언리얼에서 UI를 만드는 도구가 **UMG**(Unreal Motion Graphics)이고, UMG로 만든 에셋이 **위젯 블루프린트**(Widget Blueprint)입니다. 위젯은 UI를 이루는 부품 하나하나를 가리킵니다. 여기서는 글자 하나만 띄우고, 체력바처럼 제대로 꾸미는 일은 Chapter 25에서 합니다.

1. 콘텐츠 브라우저를 우클릭해 **유저 인터페이스 → 위젯 블루프린트**를 누른다.
2. 부모 클래스로 **User Widget**을 고르고 이름을 `WBP_HUD`로 짓는다.
3. 더블클릭해 연다.

위젯 블루프린트 에디터는 오른쪽 위에 **디자이너**와 **그래프** 두 탭이 있습니다. 디자이너는 화면 배치를 만드는 곳이고, 그래프는 일반 블루프린트처럼 동작을 만드는 곳입니다.

| 구역 | 탭 | 하는 일 |
|---|---|---|
| 팔레트 | 디자이너 | 텍스트, 이미지, 버튼 같은 위젯 부품 목록. 끌어다 놓아 쓴다 |
| 계층구조 | 디자이너 | 놓은 위젯이 어떤 위젯 안에 들어 있는지 나무 모양으로 보여 준다 |
| 가운데 화면 | 디자이너 | 게임 화면에 보일 모습. 위젯의 위치와 크기를 정한다 |
| 디테일 | 디자이너 | 고른 위젯의 이름, 글자, 색, 크기 같은 설정 |
| 이벤트 그래프 | 그래프 | `Event Tick`, `Event Construct` 같은 이벤트로 동작을 만든다 |

4. 디자이너의 왼쪽 **팔레트**에서 **캔버스 패널**을 가운데로 끌어다 놓는다.
5. **텍스트**를 캔버스 패널 위로 끌어다 놓고 화면 왼쪽 위에 배치한다.
6. 텍스트를 선택하고 디테일 패널 맨 위에서 이름을 `HealthText`로 바꾼 뒤 **변수 여부**에 체크한다.

![WBP_HUD 디자이너: 1 왼쪽 위 팔레트, 2 왼쪽 아래 계층구조의 캔버스 패널과 HealthText, 3 캔버스 왼쪽 위에 놓인 텍스트, 4 디테일 패널 맨 위의 변수 여부 체크](./img/24-widget-designer-health-text.png)

**변수 여부**에 체크해야 그래프에서 이 텍스트를 변수로 꺼내 쓸 수 있습니다.

그래프 탭에서 체력을 읽어 글자로 넣습니다.

7. `Event Tick`의 실행 핀을 드래그해 둔다.
8. `Get Owning Player Pawn` 노드를 만든다.
9. 그 출력을 캐릭터 클래스로 캐스트하는 노드에 연결한다. 템플릿 캐릭터 클래스 이름으로 `Cast To`를 검색한다.
10. 캐스트 결과에서 `Health`를 꺼낸다.
11. 변수 `HealthText`를 그래프로 끌어다 놓고 그 핀에서 `SetText (Text)` 노드를 만든다.
12. `Health`를 `SetText`의 **In Text**에 연결한다. 숫자를 글자로 바꾸는 변환 노드가 자동으로 끼어든다.
13. 실행 핀을 Tick → 캐스트 → SetText 순서로 연결하고 컴파일한다.

#### 노드 해석

- `Event Tick`은 위젯에서도 매 프레임 불립니다. 체력이 언제 바뀔지 모르니 매 프레임 다시 읽어 글자를 바꿉니다. 바뀔 때만 고치는 더 좋은 방법은 Chapter 25에서 델리게이트로 만듭니다.
- `Get Owning Player Pawn`은 이 위젯을 보고 있는 플레이어가 조종하는 폰을 가져옵니다. 반환 타입은 그냥 `Pawn`이라서 `Health`가 보이지 않습니다.
- `Cast To`로 캐릭터 클래스라고 알려 줘야 `Health`를 꺼낼 수 있습니다. `Health`가 `BlueprintReadOnly`로 선언되어 있어서 블루프린트에서 읽을 수 있습니다. `BlueprintReadOnly`를 빼면 검색에 `Health`가 나오지 않습니다.
- 캐스트가 실패하면(예: 조종하는 폰이 다른 클래스이면) **Cast Failed** 쪽으로 실행이 가므로 `SetText`가 불리지 않고 글자가 처음 값 그대로 남습니다.

만든 위젯을 화면에 올립니다. `BP_ThirdPersonCharacter`의 이벤트 그래프에 추가합니다.

14. `Event BeginPlay`에 `Is Locally Controlled` 노드와 `Branch` 노드를 연결한다.
15. `Branch`의 **True**에 `Create Widget` 노드를 연결하고 **Class**를 `WBP_HUD`로 고른다.
16. `Create Widget`의 **Return Value**에서 `Add to Viewport` 노드를 만들어 연결한다.

#### 노드 해석

- `Branch`는 Chapter 11에서 배운 대로 조건이 참인지 거짓인지에 따라 실행을 나누는 노드로 C++의 `if`와 같습니다.
- `Is Locally Controlled`는 이 캐릭터를 이 컴퓨터의 플레이어가 조종하고 있을 때만 참입니다. 레벨에 놓아 둔 다른 `BP_ThirdPersonCharacter`도 같은 `BeginPlay`를 실행하므로, 이 검사를 빼면 캐릭터 수만큼 위젯이 겹쳐 만들어집니다.
- `Create Widget`은 위젯 블루프린트로 실제 위젯 객체를 만들기만 합니다. 만든 위젯은 `Add to Viewport`를 불러야 화면에 나타납니다.

플레이했을 때 화면 왼쪽 위에 내 체력 `100`이 숫자로 보이면 성공입니다. 레벨에 놓은 캐릭터는 아직 공격하지 않으므로 숫자가 줄어드는 모습은 Chapter 25에서 만드는 시험용 데미지 키로 확인합니다. 숫자가 아니라 `텍스트 블록` 같은 글자가 그대로 보이면 `SetText`가 불리지 않은 것이므로, 실행 핀이 Tick → 캐스트 → SetText로 모두 이어졌는지 확인합니다. 위젯을 더 다양하게 꾸미는 방법은 Chapter 25에서 다룹니다.

### 24-7 PlayerState에 처치 점수 기록

적을 처치할 때마다 점수를 올립니다. 점수를 캐릭터에 두면 캐릭터가 죽어 사라질 때 점수도 함께 사라집니다. 게임모드에 두면 플레이어가 여럿일 때 누구 점수인지 따로 관리해야 합니다. Chapter 18에서 배운 대로 플레이어 한 명의 정보는 **플레이어 스테이트**(Player State)에 둡니다. 플레이어 스테이트는 플레이어가 게임에 들어올 때 하나 만들어지고, 그 플레이어의 캐릭터가 죽었다 다시 태어나도 그대로 남아 있습니다.

| 클래스 | 몇 개 | 언제 사라지나 | 담을 정보 |
|---|---|---|---|
| 캐릭터(`AMyCharacter`) | 캐릭터마다 | 쓰러져 `Destroy`될 때 | 지금 체력, 지금 위치 |
| 플레이어 스테이트(`AMyPlayerState`) | 플레이어마다 | 플레이어가 게임을 나갈 때 | 처치 점수, 플레이어 이름 |
| 게임모드(`AMyGameMode`) | 레벨에 하나 | 레벨이 바뀔 때 | 목표 점수 같은 게임 규칙 |

1. **툴 → 새로운 C++ 클래스**에서 부모로 `PlayerState`를 고르고 이름을 `MyPlayerState`로 짓는다.

```cpp
// MyPlayerState.h 의 클래스 안
public:
	void AddKillScore();
	int32 GetKillScore() const { return KillScore; }

	virtual void Reset() override;

private:
	UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Category = Score, meta = (AllowPrivateAccess = "true"))
	int32 KillScore = 0;
```

#### 코드 해석

- `KillScore`를 `private`에 두고 `AddKillScore`와 `GetKillScore`로만 다루게 했습니다. 바깥에서 점수를 마음대로 `100`으로 바꾸지 못하고, 올리는 길은 `AddKillScore` 하나뿐이라 점수가 이상할 때 이 함수만 보면 됩니다.
- `GetKillScore() const`의 `const`는 이 함수가 객체의 값을 바꾸지 않는다는 약속입니다. 헤더에 몸체까지 적은 짧은 함수라 `.cpp`에 따로 쓰지 않습니다.
- `BlueprintReadOnly`는 24-10 따라하기에서 위젯이 `Kill Score`를 읽기 위해 붙였습니다.

```cpp
// MyPlayerState.cpp
void AMyPlayerState::AddKillScore()
{
	KillScore++;
}

void AMyPlayerState::Reset()
{
	Super::Reset();
	KillScore = 0;
}
```

#### 코드 해석

- `AddKillScore`는 점수를 `1` 올립니다. 처치 한 번에 `100`점처럼 점수를 다르게 주고 싶으면 이 함수만 고치면 됩니다.
- `Reset`은 게임이 초기화될 때 엔진이 호출하는 가상 함수입니다. 재정의해서 점수를 `0`으로 되돌립니다.
- `Super::Reset()`을 먼저 불러 부모 클래스가 하던 초기화도 그대로 하게 합니다. 24-2의 `Super::TakeDamage`와 같은 이유입니다.

캐릭터가 쓰러질 때 공격한 플레이어의 점수를 올립니다. `TakeDamage`의 사망 처리 부분을 고칩니다.

```cpp
// MyCharacter.cpp
#include "MyPlayerState.h"

// TakeDamage 함수 안
if (Health <= 0.0f)
{
	if (EventInstigator != nullptr)
	{
		AMyPlayerState* KillerState = EventInstigator->GetPlayerState<AMyPlayerState>();
		if (KillerState != nullptr)
		{
			KillerState->AddKillScore();
		}
	}

	Destroy();
}
```

#### 코드 해석

- `EventInstigator`는 24-3에서 `ApplyDamage`에 넘긴 `GetController()`, 곧 공격한 쪽의 컨트롤러입니다.
- `EventInstigator != nullptr` 검사가 필요한 이유는 떨어지는 바위나 함정처럼 컨트롤러 없이 피해를 주는 경우가 있기 때문입니다. 빼면 그런 피해로 쓰러질 때 크래시가 납니다.
- `GetPlayerState<타입>()`은 그 컨트롤러의 플레이어 스테이트를 원하는 타입으로 캐스트해서 가져옵니다. 게임모드가 다른 플레이어 스테이트 클래스를 쓰고 있으면 `nullptr`이 돌아오므로 다시 검사합니다.
- 점수를 올린 뒤에 `Destroy`합니다. 순서를 바꿔도 이 함수 안에서는 동작하지만, 없어질 액터에서 일을 먼저 끝내고 마지막에 지우는 순서가 읽기 쉽습니다.

마지막으로 게임모드가 이 플레이어 스테이트 클래스를 쓰도록 지정합니다. Chapter 18에서 만든 `MyGameMode`의 생성자에 추가합니다.

```cpp
// MyGameMode.cpp
#include "MyPlayerState.h"

// 생성자 안
PlayerStateClass = AMyPlayerState::StaticClass();
```

#### 코드 해석

- `PlayerStateClass`는 플레이어가 들어올 때 게임모드가 만들어 줄 플레이어 스테이트의 클래스입니다. 기본값은 엔진의 `APlayerState`입니다.
- 이 줄을 빼면 플레이어 스테이트는 만들어지지만 `AMyPlayerState`가 아니어서, 앞의 `GetPlayerState<AMyPlayerState>()`가 언제나 `nullptr`을 돌려주고 점수가 오르지 않습니다. 오류도 나지 않아서 찾기 어려운 실수입니다.
- `StaticClass()`는 Chapter 18에서 `DefaultPawnClass`를 정할 때 본 것처럼 클래스 자체를 가리키는 값을 돌려줍니다.

`MyGameMode`의 `DefaultPawnClass`는 3인칭 캐릭터 블루프린트를 쓰도록 19-2의 `FClassFinder` 코드로 바꾸고, 레벨의 월드 세팅에서 게임모드 오버라이드를 `MyGameMode`로 지정합니다.

빌드하고 플레이한 뒤 레벨에 놓은 캐릭터를 쓰러뜨립니다. 플레이 중 **아웃라이너**에서 `MyPlayerState`를 선택했을 때 디테일 패널의 **Kill Score**가 `1`이 되어 있으면 성공입니다.

### 24-8 GameMode에서 승리 조건 확인

"처치 점수가 10점이 되면 게임을 다시 시작한다"는 규칙을 만듭니다. 누가 이겼는지, 언제 게임이 끝나는지 같은 규칙은 Chapter 18에서 배운 대로 게임모드의 일입니다.

먼저 간단한 방법으로, 매 프레임 모든 플레이어의 점수를 확인합니다.

```cpp
// MyGameMode.h 의 클래스 안
public:
	virtual void Tick(float DeltaTime) override;

private:
	UPROPERTY(EditAnywhere, Category = Rule)
	int32 MaxKillScore = 10;
```

#### 코드 해석

- `Tick`은 액터의 가상 함수라서 게임모드도 재정의할 수 있습니다. 게임모드도 레벨에 놓이는 액터의 한 종류이기 때문입니다.
- `MaxKillScore`를 `EditAnywhere`로 두면 코드를 다시 빌드하지 않고 게임모드 블루프린트나 디테일 패널에서 목표 점수를 바꿀 수 있습니다. 테스트할 때 `2`처럼 낮추기 편합니다.

```cpp
// MyGameMode.cpp
#include "GameFramework/GameStateBase.h"
#include "Kismet/GameplayStatics.h"

// 생성자 안에 추가
PrimaryActorTick.bCanEverTick = true;

void AMyGameMode::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);

	for (APlayerState* PlayerState : GameState->PlayerArray)
	{
		AMyPlayerState* MyPlayerState = Cast<AMyPlayerState>(PlayerState);
		if (MyPlayerState != nullptr && MyPlayerState->GetKillScore() >= MaxKillScore)
		{
			MyPlayerState->Reset();
			UGameplayStatics::OpenLevel(this, FName(*UGameplayStatics::GetCurrentLevelName(this)));
			return;
		}
	}
}
```

#### 코드 해석

- `GameStateBase.h`는 `GameState`의 `PlayerArray`를 쓰기 위해, `GameplayStatics.h`는 `OpenLevel`을 쓰기 위해 포함합니다.
- `PrimaryActorTick.bCanEverTick = true;`는 Chapter 15에서 본 것처럼 `Tick`을 부르게 하는 설정입니다. 게임모드는 기본으로 꺼져 있을 수 있으므로 생성자에서 켭니다. 빼면 `Tick` 안에 쓴 코드가 한 번도 실행되지 않습니다.
- `GameState->PlayerArray`는 게임에 참가한 모든 플레이어의 플레이어 스테이트가 담긴 `TArray`입니다. Chapter 16의 범위 기반 `for`로 하나씩 꺼냅니다.
- `Cast<AMyPlayerState>`로 바꾼 뒤 `nullptr`인지 확인합니다. 배열의 타입은 부모 클래스인 `APlayerState*`라서 `GetKillScore`를 바로 부를 수 없습니다.
- `OpenLevel(기준 객체, 레벨 이름)`은 레벨을 엽니다. 지금 레벨의 이름을 넘기면 같은 레벨을 처음부터 다시 엽니다.
- `return`으로 바로 빠져나옵니다. 레벨을 다시 여는 중에 다른 플레이어를 계속 검사할 필요가 없습니다.

테스트를 위해 `MaxKillScore`를 `2`로 낮추고, 레벨에 캐릭터를 여러 개 놓은 뒤 처치해 봅니다. 두 번째 캐릭터를 쓰러뜨리는 순간 레벨이 처음 상태로 돌아가 쓰러뜨린 캐릭터들이 다시 서 있으면 성공입니다.

### 24-9 델리게이트로 고치기

위 방법은 아무 일이 없어도 매 프레임 점수를 확인합니다. 1초에 60번, 플레이어가 여럿이면 그 곱만큼 같은 검사를 되풀이하지만 점수는 누군가 쓰러질 때만 바뀝니다. 그때만 확인하면 됩니다. 24-5에서 번쩍임을 `Tick` 대신 타이머로 만든 것과 같은 생각입니다. Chapter 22에서 배운 델리게이트로 "캐릭터가 쓰러졌다"는 사실을 게임모드에 알립니다.

캐릭터에 델리게이트를 만듭니다.

```cpp
// MyCharacter.h — UCLASS() 위
DECLARE_MULTICAST_DELEGATE_OneParam(FOnCharacterDeadDelegate, AController* /*Killer*/);

// 클래스 안
public:
	FOnCharacterDeadDelegate OnCharacterDead;
```

#### 코드 해석

- `DECLARE_MULTICAST_DELEGATE_OneParam`은 매개변수 하나를 함께 전달하는 델리게이트 타입을 만듭니다. Chapter 22의 `DECLARE_MULTICAST_DELEGATE`에 `_OneParam`이 붙은 형태이고, 타입 이름 다음에 매개변수의 타입을 적습니다. 두 개면 `_TwoParams`를 씁니다.
- `/*Killer*/`는 주석입니다. 일반 델리게이트는 매개변수 이름을 적지 않아도 되지만, 무엇을 넘기는지 읽는 사람이 알 수 있게 적어 둡니다.
- `OnCharacterDead`를 `public`에 두어야 게임모드가 바깥에서 함수를 등록할 수 있습니다.

`TakeDamage`의 사망 처리에서 방송합니다. 24-7에서 넣었던 점수 올리는 코드 자리를 이 코드로 바꿉니다.

```cpp
// MyCharacter.cpp — TakeDamage 함수 안
if (Health <= 0.0f)
{
	OnCharacterDead.Broadcast(EventInstigator);
	Destroy();
}
```

#### 코드 해석

- `Broadcast(값)`은 등록된 모든 함수를 그 값과 함께 부릅니다. 등록된 함수가 하나도 없으면 아무 일도 하지 않으므로 검사하지 않고 불러도 됩니다.
- 방송을 `Destroy`보다 먼저 합니다. 받는 쪽이 이 캐릭터의 정보를 읽을 수도 있으므로 사라지기 전에 알리는 것이 안전합니다.
- 캐릭터는 누가 이 소식을 받는지 모릅니다. 게임모드가 듣든, 나중에 만들 처치 알림 UI가 듣든 이 코드는 바뀌지 않습니다.

게임모드에 등록 함수와 처리 함수를 만듭니다.

```cpp
// MyGameMode.h 의 클래스 안
public:
	void RegisterCharacter(class AMyCharacter* Character);

private:
	void OnCharacterDead(AController* Killer);
```

#### 코드 해석

- `RegisterCharacter`는 캐릭터가 "나도 지켜봐 줘"라고 부를 함수라서 `public`입니다.
- `OnCharacterDead`는 델리게이트가 부를 함수라서 바깥에서 직접 부를 일이 없으므로 `private`입니다. 매개변수 타입이 델리게이트 선언의 `AController*`와 같아야 등록할 수 있습니다.
- `AddUObject`로 등록할 함수이므로 `UFUNCTION()`은 붙이지 않아도 됩니다. Chapter 22의 표에서 본 일반 델리게이트의 규칙입니다.

```cpp
// MyGameMode.cpp
#include "MyCharacter.h"

void AMyGameMode::RegisterCharacter(AMyCharacter* Character)
{
	if (Character != nullptr)
	{
		Character->OnCharacterDead.AddUObject(this, &AMyGameMode::OnCharacterDead);
	}
}

void AMyGameMode::OnCharacterDead(AController* Killer)
{
	if (Killer == nullptr)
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
		KillerState->Reset();
		UGameplayStatics::OpenLevel(this, FName(*UGameplayStatics::GetCurrentLevelName(this)));
	}
}
```

#### 코드 해석

- `AddUObject(this, &AMyGameMode::OnCharacterDead)`는 "이 캐릭터가 쓰러졌다고 방송하면 이 게임모드의 `OnCharacterDead`를 불러 달라"는 등록입니다. Chapter 23에서 `AttackCheck`를 등록한 것과 같은 방법입니다.
- `OnCharacterDead`의 첫 두 `if`는 공격한 사람이 없거나 `AMyPlayerState`가 아니면 일찍 빠져나오는 검사입니다. 24-7에서 캐릭터에 있던 검사를 그대로 옮겨 왔습니다.
- 점수 올리기와 목표 점수 확인이 한 함수 안에 붙어 있어서, 점수가 바뀐 바로 그 순간에만 검사합니다. 24-8의 `Tick`처럼 매 프레임 돌 필요가 없습니다.

캐릭터는 게임이 시작될 때 게임모드에 자신을 등록합니다.

```cpp
// MyCharacter.cpp
#include "MyGameMode.h"

// BeginPlay 함수 안
AMyGameMode* GameMode = Cast<AMyGameMode>(GetWorld()->GetAuthGameMode());
if (GameMode != nullptr)
{
	GameMode->RegisterCharacter(this);
}
```

#### 코드 해석

- `GetWorld()->GetAuthGameMode()`는 지금 레벨의 게임모드를 가져옵니다. 반환 타입이 부모 클래스인 `AGameModeBase*`라서 `Cast<AMyGameMode>`로 바꿔야 `RegisterCharacter`를 부를 수 있습니다.
- 월드 세팅의 게임모드 오버라이드가 `MyGameMode`가 아니면 캐스트가 실패해 `nullptr`이 됩니다. 이때 검사를 빼면 `nullptr`에 멤버 함수를 부르게 되는데, C++에서 결과가 정해지지 않은 동작이라 크래시가 날 수도 있고 크래시 없이 등록만 조용히 빠질 수도 있습니다. 어느 쪽이든 믿고 쓸 수 없으므로 검사를 둡니다. 검사가 있으면 등록만 건너뛰어 점수가 오르지 않습니다.
- `BeginPlay`에서 등록하므로 플레이 중에 새로 생기는 캐릭터도 자기 `BeginPlay`에서 스스로 등록합니다. 게임모드가 캐릭터를 하나하나 찾아다닐 필요가 없습니다.

이제 게임모드의 `Tick` 함수와 `PrimaryActorTick.bCanEverTick = true;`는 지우고, 캐릭터의 `TakeDamage`에 있던 점수 올리는 코드도 지웁니다. 점수 올리기와 승리 확인이 모두 게임모드의 `OnCharacterDead` 한 곳으로 모였습니다. 캐릭터는 "쓰러졌다"고 알리기만 하고, 그 뒤에 무슨 규칙이 적용되는지는 모릅니다.

| 방법 | 언제 검사하나 | 점수 올리는 코드 위치 | 규칙을 바꿀 때 고칠 곳 |
|---|---|---|---|
| `Tick` (24-8) | 매 프레임 | 캐릭터의 `TakeDamage` | 캐릭터와 게임모드 둘 다 |
| 델리게이트 (24-9) | 캐릭터가 쓰러진 순간 | 게임모드의 `OnCharacterDead` | 게임모드 한 곳 |

빌드하고 `MaxKillScore`를 `2`로 둔 채 캐릭터 둘을 쓰러뜨렸을 때 24-8과 똑같이 레벨이 다시 열리면 성공입니다. 점수가 오르지 않으면 `TakeDamage`에 점수 올리는 코드를 지우기만 하고 `Broadcast`를 넣지 않았는지, 캐릭터의 `BeginPlay`에 등록 코드를 넣었는지 확인합니다.

### 24-10 따라하기 — 처치 점수 게임

1. 캐릭터 헤더에 `MaxHealth`, `Health`와 `TakeDamage` 재정의를 추가하고, `TakeDamage`에서 체력을 깎고 `0`이 되면 `Destroy`한다.
2. `AttackCheck`에서 로그 대신 `UGameplayStatics::ApplyDamage`를 부른다.
3. 빌드하고 레벨에 `BP_ThirdPersonCharacter`를 하나 놓은 뒤 두 번 공격해 로그에 `50`, `0`이 찍히고 캐릭터가 사라지는지 확인한다.
4. `M_CharacterBody`를 만들어 `BodyColor` → 베이스 컬러, `Lerp(검정, FlashColor, FlashAmount)` → 이미시브 컬러로 잇는다. `FlashAmount` 기본값은 `0`으로 둔다.
5. `MI_CharacterBody`를 만들어 `BP_ThirdPersonCharacter` 메시의 모든 머티리얼 칸에 지정한다.
6. 캐릭터에 `FlashMaterials`, `FlashColor`, `FlashDuration`, `FlashAmount`, `FlashTimerHandle`과 `StartHitFlash`, `UpdateHitFlash`, `SetFlashAmount`를 추가한다.
7. `BeginPlay`에서 `CreateDynamicMaterialInstance`로 칸마다 MID를 만들고, `TakeDamage`에서 `StartHitFlash`를 부른다.
8. 빌드하고 공격해 맞은 캐릭터만 `0.2`초 동안 하얗게 번쩍이는지 확인한다. **Flash Color**를 빨강으로 바꿔 다시 확인한다.
9. `WBP_HUD`를 만들어 `HealthText`에 내 체력을 표시하고, `BP_ThirdPersonCharacter`의 `BeginPlay`에서 `Is Locally Controlled`일 때만 화면에 올린다.
10. `MyPlayerState`를 만들어 처치 점수를 기록하고, `MyGameMode`의 생성자에서 `PlayerStateClass`로 지정한다.
11. `MyGameMode`의 `Tick`에서 목표 점수 도달 시 레벨을 다시 열게 하고, `MaxKillScore`를 `2`로 낮춰 확인한다.
12. 승리 확인을 `Tick` 방식에서 델리게이트 방식으로 바꾸고, 같은 결과가 나오는지 확인한다.
13. `WBP_HUD`에 텍스트를 하나 더 추가해 처치 점수를 표시한다. `Get Owning Player`에서 `Player State`를 꺼내 `MyPlayerState`로 캐스트한 뒤 `Kill Score`를 읽는다.

체력과 점수를 글자 하나로 띄워 보았으니, Chapter 25에서는 위젯 블루프린트를 제대로 다루어 체력바를 만들고 체력이 바뀔 때만 갱신되게 합니다.

## 연습문제

### 1. ApplyDamage를 쓰는 이유

공격하는 쪽이 상대의 `Health` 변수를 직접 고치지 않고 `UGameplayStatics::ApplyDamage`를 쓰는 이유를 한 문장으로 쓰세요. 맞는 대상이 상자, 문, 적처럼 여러 종류일 때를 생각하세요.

<details>
<summary>정답</summary>

상대의 클래스와 변수 이름을 몰라도 모든 액터에 같은 방식으로 피해를 줄 수 있고, 어떻게 반응할지는 받는 쪽의 `TakeDamage`가 정하기 때문입니다. 체력을 직접 고치면 맞을 수 있는 대상이 늘 때마다 공격 코드를 고쳐야 합니다.

</details>

### 2. 머티리얼을 함께 쓰면

어떤 학생이 MID를 캐릭터마다 만들면 낭비라고 생각해서, 게임모드에서 MID를 딱 하나만 만들고 레벨의 모든 캐릭터 메시의 칸에 `SetMaterial`로 그 MID를 넣었습니다. 각 캐릭터는 맞으면 그 MID의 `FlashAmount`를 `1`로 올립니다. 레벨에 캐릭터 셋을 놓고 그중 하나를 공격하면 어떤 캐릭터가 번쩍이는지와 그 이유를 쓰세요.

<details>
<summary>정답</summary>

세 캐릭터가 모두 동시에 번쩍입니다. 내 캐릭터도 같은 MID를 쓰고 있다면 함께 번쩍입니다. 파라미터 값은 메시가 아니라 머티리얼 인스턴스 객체에 저장되므로, 한 MID의 `FlashAmount`를 바꾸면 그 MID를 쓰는 모든 메시의 겉모습이 함께 바뀝니다. 맞은 캐릭터만 번쩍이게 하려면 캐릭터마다 자기 `BeginPlay`에서 자기 MID를 만들어야 합니다. 에디터에서 `MI_CharacterBody`의 값을 바꿨을 때 모든 캐릭터가 함께 바뀐 것과 같은 이유입니다.

</details>

### 3. 번쩍이지 않는 버그

빌드도 잘 되고 출력 로그에 체력도 제대로 줄어드는데 캐릭터가 전혀 번쩍이지 않습니다. 머티리얼 에디터를 열어 보니 스칼라 파라미터의 이름이 `Flash Amount`로 되어 있었습니다. 왜 오류 메시지 없이 아무 일도 일어나지 않았는지와 고치는 법을 쓰세요.

<details>
<summary>정답</summary>

`SetScalarParameterValue(TEXT("FlashAmount"), ...)`는 이름이 글자 그대로 같은 파라미터를 찾아 값을 바꾸는데, 그런 이름의 파라미터가 없으면 오류를 내지 않고 그냥 넘어가기 때문입니다. 머티리얼의 파라미터 이름을 띄어 쓰지 않은 `FlashAmount`로 고치고 적용, 저장하면 됩니다.

</details>

### 4. 플래시 시간 계산

`FlashInterval`이 `0.02`, `FlashDuration`이 `0.5`일 때, `UpdateHitFlash`가 한 번 불릴 때마다 `FlashAmount`가 얼마씩 줄어드는지와 `1`에서 `0`이 될 때까지 몇 번 불리는지 쓰세요.

<details>
<summary>정답</summary>

한 번에 `0.02 / 0.5 = 0.04`씩 줄어들고, `1 / 0.04 = 25`번 불립니다. `0.02`초 × 25번 = `0.5`초이므로 `FlashDuration`에 적은 시간과 같습니다.

</details>

### 5. 점수를 어디에 둘까

처치 점수를 캐릭터의 변수가 아니라 플레이어 스테이트에 두는 이유를 한 문장으로 쓰세요. 캐릭터가 `Destroy`되는 상황을 넣어 쓰세요. 그리고 승리 조건을 게임모드의 `Tick`으로 확인하는 방법과 델리게이트로 확인하는 방법의 차이를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

캐릭터는 쓰러져 `Destroy`되면 그 안의 변수도 함께 사라지지만, 플레이어 스테이트는 플레이어가 게임에 있는 동안 남아 있어서 점수를 잃지 않습니다. `Tick` 방식은 점수가 바뀌지 않아도 매 프레임 검사하고, 델리게이트 방식은 캐릭터가 쓰러졌다는 방송을 받은 순간에만 검사합니다.

</details>

---

[<< 이전 문서](./23-collision-damage-trace.md) / [다음 문서 >>](./25-umg-widget-ui.md)

[상위 문서로 돌아가기](./README.md)
