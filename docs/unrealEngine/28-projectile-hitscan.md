# Chapter 28 발사체와 히트스캔

> 이 장은 Chapter 24를 마친 뒤 합니다. Chapter 23의 `Attack` 트레이스 채널(`ECC_Attack`)과 디버그 드로잉, Chapter 24의 `ApplyDamage`와 `TakeDamage`를 그대로 씁니다.

## 학습 목표

- 3인칭 캐릭터를 1인칭 시점으로 바꿀 수 있다.
- 발사체 방식과 히트스캔 방식의 차이를 정확도, 비용, 어울리는 무기로 비교해 설명할 수 있다.
- 라인 트레이스로 조준한 곳의 액터에 데미지를 줄 수 있다.
- 프로젝타일 무브먼트로 발사체 액터를 만들어 스폰하고, 명중하면 데미지를 줄 수 있다.
- 총이 맞지 않을 때 채널, 인스티게이터, 클래스 지정을 차례로 확인해 원인을 찾을 수 있다.

## 본문

### 28-1 1인칭 시점으로 바꾸기

Part 04에서는 검으로 근접 공격하는 3인칭 캐릭터를 만들었습니다. Part 06에서는 같은 `Practice` 프로젝트에 총을 쏘는 기능을 더해 1인칭 슈팅 게임의 뼈대를 만듭니다. 1인칭 슈팅 게임을 줄여서 **FPS**(First-Person Shooter)라고 부릅니다.

3인칭 카메라는 캐릭터 뒤 4m에서 어깨 너머로 봅니다. 이 상태로 총을 쏘면 화면 가운데(조준점)와 캐릭터가 보는 곳이 어긋나서, 조준한 곳과 맞는 곳이 다릅니다. 총을 다루려면 먼저 카메라를 캐릭터의 눈 위치로 옮겨 "보는 곳이 곧 쏘는 곳"이 되게 해야 합니다.

Chapter 19에서 읽은 생성자의 값을 바꿉니다. 카메라를 단 막대(**스프링 암**, `CameraBoom`)의 길이를 0으로 줄이면 카메라가 캐릭터 안으로 들어옵니다.

1. `MyCharacter.cpp`의 생성자를 연다.
2. `CameraBoom`을 만드는 줄 아래, 기존 값 설정을 아래처럼 바꾸거나 추가한다.

```cpp
// MyCharacter.cpp 생성자
bUseControllerRotationYaw = true;
GetCharacterMovement()->bOrientRotationToMovement = false;

CameraBoom->TargetArmLength = 0.0f;
CameraBoom->SetRelativeLocation(FVector(0.0f, 0.0f, 70.0f));

GetMesh()->SetOwnerNoSee(true);
```

#### 코드 해석

- `bUseControllerRotationYaw = true`는 마우스를 좌우로 움직이면 캐릭터 몸이 함께 돌게 합니다. 3인칭에서는 `false`여서 카메라만 캐릭터 주위를 돌았습니다. 1인칭에서 이 값이 `false`이면 시선과 몸이 따로 놀아서, 뒤를 보고 쏠 때 총알이 몸 앞쪽 기준으로 나갑니다.
- `bOrientRotationToMovement = false`는 이동 방향으로 몸이 도는 기능을 끕니다. 옆으로 걸어도 정면을 계속 봅니다. 위의 값과 둘 다 켜 두면 마우스와 이동 방향이 서로 몸을 돌리려고 다퉈 화면이 떨립니다.
- `TargetArmLength`를 `0`으로 하면 카메라가 막대 시작점, 즉 캡슐 중심에 붙습니다. `SetRelativeLocation`으로 Z를 `70`(70cm) 올려 눈높이로 맞춥니다. 언리얼의 거리 단위는 cm입니다.
- Chapter 19에서 `CameraBoom->bUsePawnControlRotation = true`로 해 두었으므로 위아래로 마우스를 움직이면 카메라가 고개를 들고 숙입니다. 이 값은 그대로 둡니다.
- `SetOwnerNoSee(true)`는 메시 컴포넌트의 **소유자 숨김**(Owner No See)을 켭니다. 카메라가 몸 안에 있어서 팔다리가 화면을 가리는데, 이 값을 켜면 조종하는 본인 화면에서만 몸이 사라지고 다른 카메라에서는 보입니다.

3. 빌드하고 에디터를 다시 연다.
4. `BP_ThirdPersonCharacter`를 열어 **클래스 디폴트**의 **Use Controller Rotation Yaw**, 캐릭터 무브먼트 컴포넌트의 **Orient Rotation to Movement**, 메시 컴포넌트의 **소유자 숨김**이 C++에서 정한 값과 같은지 확인한다.
5. 플레이한다.

마우스를 좌우로 움직이면 몸과 시선이 함께 돌고, 위아래로 움직이면 고개만 들고 숙이며, 자기 몸이 보이지 않으면 성공입니다.

자주 하는 실수는 C++ 값을 바꿨는데 화면이 그대로인 경우입니다. 블루프린트 디테일 패널에서 같은 칸을 한 번이라도 바꿨다면 블루프린트 값이 C++ 기본값을 덮어씁니다. 칸 옆의 되돌리기 화살표를 눌러 C++ 기본값으로 돌려놓습니다. 또 카메라가 머리 위나 가슴 높이에 있다면 Z 값 `70`을 캐릭터 모델 키에 맞게 조절합니다.

### 28-2 발사체와 히트스캔

실제 총알은 초속 수백 m로 날아가므로 게임 화면에서는 눈에 보이지 않습니다. 그런데 로켓이나 화살은 날아가는 모습이 보여야 하고, 떨어지는 궤적을 계산해 겨냥하는 재미도 있습니다. 그래서 게임에서 총을 구현하는 방법은 크게 두 가지로 나뉩니다.

- **히트스캔**(Hitscan): 쏘는 순간 총구에서 조준 방향으로 보이지 않는 직선을 긋고, 그 선에 처음 닿은 것을 바로 맞힙니다. Chapter 23의 스윕이 구체를 쓸었다면, 히트스캔은 두께 없는 선을 긋는 **라인 트레이스**(Line Trace)를 씁니다.
- **발사체**(Projectile): 총알 역할을 하는 액터를 실제로 스폰하고, 그 액터가 매 프레임 날아가다 무언가에 부딪히면 그때 맞힙니다. Chapter 14의 쇠구슬이 발사체 방식이었습니다.

| 비교 항목 | 히트스캔 | 발사체 |
|---|---|---|
| 판정 시점 | 쏘는 그 프레임에 바로 정해진다 | 날아가서 부딪히는 순간 정해진다 |
| 정확도 | 조준점에 놓인 대상이 그대로 맞는다. 거리와 상관없다 | 움직이는 적은 앞을 겨냥해야 하고, 중력을 켜면 떨어지는 만큼 위를 겨냥해야 한다 |
| 비용 | 트레이스 한 번. 액터를 만들지 않아 가볍다 | 액터 스폰, 매 프레임 이동과 충돌 검사, 사라질 때 정리. 동시에 많이 쏘면 무겁다 |
| 눈에 보이는 것 | 없다. 궤적을 보이려면 이펙트를 따로 그린다 | 액터 자체가 보인다 |
| 피할 수 있는가 | 없다 | 날아오는 것을 보고 피할 수 있다 |
| 어울리는 무기 | 권총, 소총, 기관총, 레이저, 저격총 | 로켓, 유탄, 화살, 수류탄, 느린 에너지탄 |

어느 쪽이 더 좋다기보다 무기가 주는 느낌에 맞춰 고릅니다. 히트스캔은 "조준만 정확하면 맞는다"는 손맛이, 발사체는 "궤적을 읽고 예측한다"는 손맛이 있습니다. 한 게임 안에서도 소총은 히트스캔, 로켓은 발사체로 섞어 쓰는 경우가 많습니다.

여기서는 두 방식을 모두 만듭니다. 28-3에서 발사 입력을 만들고, 28-4에서 히트스캔, 28-5와 28-6에서 발사체를 만든 뒤, 28-7에서 둘을 골라 쓸 수 있게 합칩니다.

### 28-3 발사 입력

총을 쏘려면 먼저 "쏜다"는 입력이 필요합니다. 근접 공격이 마우스 왼쪽 버튼을 쓰고 있으므로 발사는 오른쪽 버튼에 연결합니다. Chapter 22에서 `IA_Attack`을 만든 것과 같은 순서입니다.

1. 콘텐츠 브라우저에서 `콘텐츠/Input` 폴더를 연다.
2. 빈 곳을 우클릭하고 **입력 → 입력 액션**을 골라 이름을 `IA_Fire`로 짓는다. 값 타입은 `Digital (bool)` 그대로 둔다.
3. `IMC_Default`를 열어 **매핑** 옆의 **+**를 누르고, 새 칸에 `IA_Fire`를 고른 뒤 키를 **오른쪽 마우스 버튼**으로 정한다.
4. 캐릭터 헤더에 액션 변수와 함수 두 개를 추가한다.

```cpp
// MyCharacter.h
UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Input, meta = (AllowPrivateAccess = "true"))
UInputAction* FireAction;

void Fire();
FTransform GetMuzzleTransform() const;
```

#### 코드 해석

- `FireAction`은 Chapter 22의 `AttackAction`과 같은 모양입니다. `EditAnywhere`라서 블루프린트 디테일 패널에서 `IA_Fire` 애셋을 끼워 넣을 수 있습니다.
- `Fire`는 입력이 들어오면 불릴 함수입니다. 히트스캔과 발사체 모두 이 함수 안에서 처리합니다.
- `GetMuzzleTransform`은 총알이 나갈 위치와 방향을 한 묶음으로 돌려줍니다. 히트스캔과 발사체가 같은 출발점을 쓰도록 한곳에 모았습니다. 멤버 값을 바꾸지 않으므로 끝에 `const`를 붙였습니다.

5. `SetupPlayerInputComponent`의 다른 `BindAction` 아래에 한 줄을 추가한다.

```cpp
// MyCharacter.cpp
EnhancedInputComponent->BindAction(FireAction, ETriggerEvent::Started, this, &AMyCharacter::Fire);
```

#### 코드 해석

- `ETriggerEvent::Started`는 버튼을 누른 순간 한 번만 호출됩니다. 누르고 있는 동안 계속 쏘는 연사를 만들려면 `Triggered`로 바꾸는데, 그러면 매 프레임 쏘게 되므로 발사 간격을 따로 재야 합니다. 여기서는 한 번 누르면 한 발 나가는 단발로 만듭니다.

6. 총알이 나갈 위치와 방향을 돌려주는 함수를 만든다.

```cpp
// MyCharacter.cpp
FTransform AMyCharacter::GetMuzzleTransform() const
{
	FVector ViewLocation;
	FRotator ViewRotation;
	GetActorEyesViewPoint(ViewLocation, ViewRotation);

	if (GetController() != nullptr)
	{
		ViewRotation = GetController()->GetControlRotation();
	}

	return FTransform(ViewRotation, ViewLocation + ViewRotation.Vector() * 50.0f);
}
```

#### 코드 해석

- `GetActorEyesViewPoint(위치, 회전)`은 액터의 눈 위치와 바라보는 방향을 두 변수에 채워 줍니다. 결과를 반환값이 아니라 참조로 넘긴 변수에 담는 방식입니다.
- 방향은 컨트롤러의 **컨트롤 회전**(Control Rotation)으로 덮어씁니다. 마우스로 조종하는 것은 컨트롤 회전이고, 카메라도 이 값을 따라 돕니다. 폰의 `GetActorEyesViewPoint`도 컨트롤러가 있으면 같은 값을 주지만, "조준 방향은 컨트롤 회전"이라는 것을 코드에 드러내려고 한 번 더 씁니다. 캐릭터의 `GetActorRotation()`을 쓰면 몸은 위아래로 기울지 않으므로 하늘을 봐도 수평으로 쏘게 됩니다.
- `ViewRotation.Vector()`는 그 회전이 가리키는 방향의 길이 1 벡터입니다. Chapter 23의 `GetActorForwardVector()`처럼 여기에 거리를 곱해 더하면 앞쪽의 한 점이 됩니다. 눈에서 앞으로 `50`(50cm) 나간 곳을 총구로 삼습니다.
- 총 메시가 아직 없으므로 눈 바로 앞을 총구로 씁니다. 눈에서 쏘면 조준점과 맞는 곳이 정확히 일치합니다. 나중에 총 메시를 붙이면 총구 소켓 위치에서 쏘도록 바꿀 수 있습니다.
- `FTransform(회전, 위치)`로 두 값을 한 묶음으로 돌려줍니다. 발사체를 스폰할 때 이 트랜스폼을 그대로 넘깁니다.

7. 입력이 들어오는지 먼저 확인하도록 `Fire`에 로그만 찍어 둔다.

```cpp
// MyCharacter.cpp
void AMyCharacter::Fire()
{
	PLOG_S(Warning);
}
```

8. 빌드하고 `BP_ThirdPersonCharacter`의 디테일 패널에서 **Fire Action**에 `IA_Fire`를 지정한다.
9. 플레이해서 오른쪽 버튼을 누를 때마다 출력 로그에 `Fire` 함수 이름이 찍히는지 확인한다.

누를 때마다 로그가 한 줄씩 찍히면 성공입니다. 아무것도 찍히지 않으면 **Fire Action** 칸이 비어 있는지, `IMC_Default`에 매핑을 추가한 뒤 저장했는지 확인합니다.

### 28-4 히트스캔 — 라인 트레이스

Chapter 23의 근접 공격은 반지름 50cm 구체를 앞으로 2m 쓸었습니다. 칼은 휘두르는 범위가 넓으니 두꺼운 도형이 맞습니다. 총알은 조준점 한 점을 정확히 지나가야 하고 사거리도 훨씬 깁니다. 그래서 히트스캔은 두께 없는 선을 긋는 **라인 트레이스**로 구현합니다. 함수 이름만 `Sweep`에서 `LineTrace`로 바뀌고, 채널·옵션·결과 구조체는 Chapter 23과 똑같이 씁니다.

1. 캐릭터 헤더의 `private:` 아래, Chapter 23의 `AttackRange` 근처에 사거리와 피해량 변수를 추가한다.

```cpp
// MyCharacter.h
UPROPERTY(EditAnywhere, Category = Attack)
float FireRange = 10000.0f;

UPROPERTY(EditAnywhere, Category = Attack)
float FireDamage = 20.0f;
```

#### 코드 해석

- `FireRange`는 사거리입니다. `10000`cm, 즉 100m입니다. 근접 공격의 `AttackRange`(2m)와 이름을 나눠 두어 칼과 총을 따로 조절할 수 있게 합니다.
- `FireDamage`는 한 발의 피해량입니다. Chapter 24에서 체력을 `100`으로 정했으므로 다섯 발에 쓰러집니다.
- 둘 다 `EditAnywhere`라서 빌드 없이 디테일 패널에서 바꿔 가며 맞출 수 있습니다.

2. 28-3에서 로그만 찍던 `Fire` 함수를 아래처럼 바꾼다. `DrawDebugHelpers.h`(Chapter 23)와 `Kismet/GameplayStatics.h`(Chapter 24)는 이미 포함되어 있다.

```cpp
// MyCharacter.cpp
void AMyCharacter::Fire()
{
	const FTransform Muzzle = GetMuzzleTransform();
	const FVector Start = Muzzle.GetLocation();
	const FVector End = Start + Muzzle.GetRotation().Vector() * FireRange;

	FHitResult Hit;
	FCollisionQueryParams Params;
	Params.AddIgnoredActor(this);

	const bool bHit = GetWorld()->LineTraceSingleByChannel(Hit, Start, End, ECC_Attack, Params);

#if ENABLE_DRAW_DEBUG
	DrawDebugLine(GetWorld(), Start, bHit ? Hit.ImpactPoint : End,
		bHit ? FColor::Green : FColor::Red, false, 1.0f);
#endif

	if (bHit && Hit.GetActor() != nullptr)
	{
		UGameplayStatics::ApplyDamage(Hit.GetActor(), FireDamage, GetController(), this, UDamageType::StaticClass());
	}
}
```

#### 코드 해석

`LineTraceSingleByChannel`은 시작점에서 끝점까지 선을 그어 처음 닿은 것 하나를 찾는 함수입니다. 닿은 것이 있으면 참을 돌려줍니다. Chapter 23의 `SweepSingleByChannel`에서 회전과 도형 두 매개변수가 빠진 모양입니다.

| 매개변수 | 넣은 값 | 의미 |
|---|---|---|
| `OutHit` | `Hit` | 닿은 대상의 정보를 담아 올 구조체 |
| `Start` | 총구 위치 | 선의 시작점 |
| `End` | 조준 방향으로 `FireRange`만큼 | 선의 끝점 |
| `TraceChannel` | `ECC_Attack` | 검사에 쓸 트레이스 채널 |
| `Params` | `Params` | 검사 옵션. 여기서는 무시할 액터 |

- `Muzzle.GetRotation()`은 트랜스폼의 회전을 쿼터니언(`FQuat`)으로 돌려줍니다. `FQuat`에도 `Vector()`가 있어서 그 회전이 가리키는 길이 1 방향을 얻습니다.
- `Params.AddIgnoredActor(this)`로 자기 자신을 검사에서 뺍니다. Chapter 23에서 `FCollisionQueryParams(NAME_None, false, this)`로 생성자 세 번째 값에 넣은 것과 같은 일을 함수로 했습니다. 무시할 액터가 여럿이면 이 함수를 여러 번 부릅니다.
- 채널은 Chapter 23에서 만든 `ECC_Attack`을 씁니다. `Attack` 채널의 기본 반응이 무시이므로 `MyCharacter` 프리셋처럼 `Attack`을 블록으로 정한 대상만 맞습니다.
- `Hit.ImpactPoint`는 선이 닿은 지점입니다. 맞았으면 그 지점까지 초록 선을, 빗나갔으면 끝점까지 빨간 선을 1초 동안 그립니다. Chapter 23의 디버그 캡슐과 같은 색 규칙입니다.
- 데미지는 Chapter 24의 `ApplyDamage`로 줍니다. 맞은 쪽의 `TakeDamage`가 호출되어 체력이 깎이고, 세 번째 값 `GetController()`가 `EventInstigator`로 넘어가 처치 점수가 쏜 플레이어에게 올라갑니다.
- 맞은 위치나 방향이 필요하면 Chapter 24에서 소개한 `ApplyPointDamage`를 씁니다. `Hit`를 그대로 넘길 수 있어서 받는 쪽이 맞은 지점을 알 수 있습니다.

3. 빌드한다.
4. Chapter 23처럼 레벨에 `BP_ThirdPersonCharacter`를 하나 놓아 과녁으로 쓴다.
5. 플레이해서 과녁을 조준하고 오른쪽 버튼을 누른다.

![히트스캔 디버그 선: 1 과녁 캐릭터에서 끝난 초록 선, 2 벽 너머로 뻗은 빨간 선, 3 출력 로그의 took damage 20.000000, Health = 80.000000 줄](./img/28-hitscan-debug-line.png)

과녁을 맞히면 초록 선이 과녁 표면에서 끝나고, 출력 로그에 Chapter 24의 `took damage 20.000000, Health = 80.000000` 줄이 찍히면 성공입니다. 다섯 번 맞히면 과녁이 사라집니다.

이때 벽이나 바닥을 쏘면 선이 빨갛게 벽을 뚫고 지나갑니다. 벽은 `Attack` 채널을 무시하기 때문입니다. 벽 뒤의 적이 맞으면 안 되므로 막는 방법을 고릅니다.

| 방법 | 하는 일 | 영향 |
|---|---|---|
| 벽마다 반응 바꾸기 | 벽 액터의 **콜리전 프리셋**을 `Custom`으로 바꾸고 `Attack`을 블록으로 | 고른 벽만 막힌다. 벽이 많으면 번거롭다 |
| 채널 기본 반응 바꾸기 | **프로젝트 세팅 → 엔진 → 콜리전**에서 `Attack`의 기본 반응을 `Block`으로 | 따로 정하지 않은 모든 물체가 막는다. 근접 공격 스윕도 벽에 막힌다 |

벽에 막혀도 `Hit.GetActor()`는 벽 액터를 돌려주므로 벽에도 `ApplyDamage`가 호출됩니다. 벽은 `TakeDamage`를 재정의하지 않았으므로 아무 일도 일어나지 않습니다.

### 28-5 발사체 액터 만들기

이번에는 같은 총을 발사체 방식으로 만듭니다. 발사체는 스스로 날아가다 부딪히면 데미지를 주고 사라지는 액터입니다.

Chapter 14의 쇠구슬은 물리 시뮬레이션을 켜고 **Add Impulse**로 밀어서 날렸습니다. 물리로 날리면 구르고 튕기는 모습은 자연스럽지만, 속도가 질량과 마찰에 따라 달라지고 아주 빠르면 얇은 벽을 뚫고 지나가기도 합니다. 총알처럼 "정해진 속도로 곧게, 또는 정해진 포물선으로" 날아가야 하는 물체에는 엔진이 주는 발사체 전용 이동 컴포넌트인 **프로젝타일 무브먼트**(Projectile Movement Component)를 씁니다. 물리 시뮬레이션 없이 매 프레임 속도만큼 루트 컴포넌트를 옮기고, 옮길 때마다 지나간 길을 스윕해서 부딪힌 것을 찾습니다.

발사체 액터는 세 컴포넌트로 이루어집니다.

| 컴포넌트 | 이름 | 맡는 일 |
|---|---|---|
| 스피어 컴포넌트 | `Collision` | 부딪힘 판정. 루트 |
| 스태틱 메시 컴포넌트 | `Mesh` | 눈에 보이는 모양. 콜리전 없음 |
| 프로젝타일 무브먼트 컴포넌트 | `Movement` | 루트를 날려 보낸다. 위치가 없는 액터 컴포넌트(Chapter 17) |

1. 에디터에서 **툴 → 새로운 C++ 클래스**를 누른다.
2. 부모 클래스로 **액터**를 고르고 **다음**을 누른다.
3. 이름을 `MyProjectile`로 짓고 **클래스 생성**을 누른다.
4. 만들어진 `MyProjectile.h`의 클래스 안을 아래처럼 채운다. 템플릿이 만든 `Tick` 선언은 지운다.

```cpp
// MyProjectile.h 의 클래스 안
public:
	AMyProjectile();

protected:
	virtual void BeginPlay() override;

private:
	UFUNCTION()
	void OnHit(UPrimitiveComponent* HitComponent, AActor* OtherActor,
		UPrimitiveComponent* OtherComp, FVector NormalImpulse, const FHitResult& Hit);

	UPROPERTY(VisibleAnywhere)
	class USphereComponent* Collision;

	UPROPERTY(VisibleAnywhere)
	UStaticMeshComponent* Mesh;

	UPROPERTY(VisibleAnywhere)
	class UProjectileMovementComponent* Movement;

	UPROPERTY(EditAnywhere, Category = Attack)
	float Damage = 20.0f;
```

#### 코드 해석

- `OnHit`은 부딪혔을 때 엔진이 불러 줄 함수입니다. 엔진의 다이내믹 델리게이트에 등록하려면 반드시 `UFUNCTION()`을 붙여야 합니다. 빼면 빌드는 되지만 `AddDynamic`이 함수를 찾지 못해 실행 중에 등록이 실패합니다.
- `OnHit`의 매개변수 다섯 개는 엔진이 정한 순서와 타입 그대로 써야 합니다. 하나라도 다르면 `AddDynamic` 줄에서 빌드 오류가 납니다.
- `class USphereComponent*`처럼 앞에 `class`를 붙이면 헤더에서 `#include` 없이 포인터를 선언할 수 있습니다(전방 선언). 실제 내용은 `.cpp`에서 포함합니다.
- 세 컴포넌트는 `VisibleAnywhere`입니다. 블루프린트에서 컴포넌트 자체를 다른 것으로 바꿀 수는 없지만 속성 값은 고칠 수 있습니다.
- `Damage`는 발사체마다 다르게 정할 수 있도록 발사체 쪽에 둡니다. 로켓과 화살을 같은 클래스에서 만든 블루프린트로 나눠도 피해량을 따로 줄 수 있습니다.

5. `MyProjectile.cpp`를 아래처럼 채운다. 템플릿이 만든 `Tick` 정의도 지운다.

```cpp
// MyProjectile.cpp
#include "MyProjectile.h"
#include "Components/SphereComponent.h"
#include "GameFramework/ProjectileMovementComponent.h"
#include "Kismet/GameplayStatics.h"

AMyProjectile::AMyProjectile()
{
	PrimaryActorTick.bCanEverTick = false;

	Collision = CreateDefaultSubobject<USphereComponent>(TEXT("Collision"));
	Collision->InitSphereRadius(10.0f);
	Collision->SetCollisionProfileName(TEXT("BlockAllDynamic"));
	RootComponent = Collision;

	Mesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh"));
	Mesh->SetupAttachment(Collision);
	Mesh->SetCollisionEnabled(ECollisionEnabled::NoCollision);

	Movement = CreateDefaultSubobject<UProjectileMovementComponent>(TEXT("Movement"));
	Movement->InitialSpeed = 3000.0f;
	Movement->MaxSpeed = 3000.0f;
	Movement->ProjectileGravityScale = 0.0f;

	InitialLifeSpan = 3.0f;
}

void AMyProjectile::BeginPlay()
{
	Super::BeginPlay();

	Collision->OnComponentHit.AddDynamic(this, &AMyProjectile::OnHit);

	if (GetInstigator() != nullptr)
	{
		Collision->IgnoreActorWhenMoving(GetInstigator(), true);
	}
}

void AMyProjectile::OnHit(UPrimitiveComponent* HitComponent, AActor* OtherActor,
	UPrimitiveComponent* OtherComp, FVector NormalImpulse, const FHitResult& Hit)
{
	if (OtherActor != nullptr && OtherActor != this)
	{
		UGameplayStatics::ApplyDamage(OtherActor, Damage, GetInstigatorController(), this, UDamageType::StaticClass());
	}

	Destroy();
}
```

#### 코드 해석

- `USphereComponent`는 구체 모양의 콜리전입니다. `InitSphereRadius(10.0f)`로 반지름을 10cm로 정합니다. 프로젝타일 무브먼트는 **루트 컴포넌트**를 움직이고, 움직일 때 루트의 모양으로 스윕합니다. 그래서 부딪힘을 맡는 구체를 루트로 둡니다. 메시를 루트로 두면 메시 모양으로 판정하게 됩니다.
- `BlockAllDynamic`은 엔진이 제공하는 프리셋으로, 오브젝트 타입이 `WorldDynamic`(움직이는 물체)이면서 모든 채널을 블록합니다. Chapter 23의 `MyCharacter` 프리셋도 `WorldDynamic`을 블록하므로 둘이 만나면 서로 막혀 Hit가 일어납니다.
- 메시는 보이기만 하면 되므로 `NoCollision`으로 콜리전을 끕니다. 켜 두면 메시와 구체가 각자 부딪혀서 판정이 두 번 나거나 엉뚱한 크기로 걸립니다.
- 프로젝타일 무브먼트의 `InitialSpeed`는 처음 속도, `MaxSpeed`는 최고 속도로, 둘 다 cm/초입니다. `3000`이면 초속 30m입니다. `ProjectileGravityScale`은 중력의 영향으로, `0`이면 직선으로 날아가고 `1`이면 실제 중력대로 포물선을 그립니다.
- 날아갈 방향은 따로 정하지 않았습니다. 프로젝타일 무브먼트는 기본으로 액터가 바라보는 앞쪽(X축)으로 `InitialSpeed`만큼 출발합니다. 그래서 스폰할 때 준 회전이 곧 발사 방향이 됩니다.
- `InitialLifeSpan`은 액터의 수명(초)입니다. 아무것도 맞히지 못해도 3초 뒤 스스로 사라집니다. 이 값을 빼면 허공으로 쏜 총알이 영원히 날아가며 레벨에 쌓입니다.
- `PrimaryActorTick.bCanEverTick = false`로 이 액터의 Tick을 끕니다. 이동은 프로젝타일 무브먼트가 알아서 하므로 액터가 Tick할 일이 없습니다. 총알은 한꺼번에 많이 생기므로 Tick을 끄는 것만으로도 비용이 줄어듭니다.
- `OnComponentHit`는 블록 반응으로 부딪혔을 때 방송되는 엔진의 다이내믹 델리게이트입니다. Chapter 23의 반응 표에서 블록이 Hit 이벤트를 일으킨다고 한 것이 이것입니다. 다이내믹 델리게이트이므로 Chapter 22의 표대로 `AddDynamic`으로 등록합니다.
- 등록을 생성자가 아닌 `BeginPlay`에서 하는 이유는, 생성자에서 등록한 다이내믹 델리게이트가 블루프린트에 저장된 값과 엉켜 등록이 빠지는 경우가 있기 때문입니다. 게임이 시작된 뒤에 등록하면 확실합니다.
- **인스티게이터**(Instigator)는 이 액터가 생기게 만든 폰, 여기서는 총을 쏜 캐릭터입니다. 총알은 쏜 사람 몸 근처에서 생기므로 그대로 두면 자기 캡슐에 바로 부딪힙니다. `IgnoreActorWhenMoving(액터, true)`로 날아가는 동안 쏜 사람과는 부딪히지 않게 합니다.
- `OnHit`의 `OtherActor`는 부딪힌 상대입니다. 상대가 있고 자기 자신이 아닐 때만 데미지를 줍니다.
- `GetInstigatorController()`는 쏜 캐릭터의 컨트롤러입니다. Chapter 24에서 `TakeDamage`가 `EventInstigator`로 처치 점수를 올렸으므로, 이 값을 넘겨야 발사체로 쓰러뜨려도 쏜 플레이어의 점수가 오릅니다. 네 번째 값 `this`는 `DamageCauser`, 즉 피해를 직접 입힌 액터로 이번에는 캐릭터가 아니라 발사체입니다.
- `Destroy()`는 맞은 상대가 있든 없든 부딪히면 무조건 호출됩니다. 벽에 맞아도 사라집니다.

프로젝타일 무브먼트에서 자주 바꾸는 값을 정리합니다. 이름은 C++ 변수 이름 기준이며, 블루프린트 디테일 패널에서는 띄어 쓴 이름으로 보입니다.

| 변수 | 기본값 | 의미 | 바꾸면 |
|---|---|---|---|
| `InitialSpeed` | `0` | 스폰 순간의 속도(cm/초) | `0`이면 제자리에 멈춰 있다 |
| `MaxSpeed` | `0` | 최고 속도. `0`은 제한 없음 | 중력으로 떨어지며 빨라지는 것을 막는다 |
| `ProjectileGravityScale` | `1` | 중력 배율 | `0` 직선, `1` 포물선, `0.3` 완만한 낙차 |
| `bRotationFollowsVelocity` | 꺼짐 | 날아가는 방향으로 액터를 돌린다 | 화살이 포물선을 따라 머리를 숙인다 |
| `bShouldBounce` | 꺼짐 | 부딪히면 튕긴다 | 유탄, 수류탄처럼 바닥에서 튄다 |
| `Bounciness` | `0.6` | 튕길 때 남는 속도의 비율 | `bShouldBounce`가 켜졌을 때만 쓰인다 |

6. 빌드하고 에디터를 다시 연다.
7. 콘텐츠 브라우저의 **C++ 클래스 → Practice** 폴더에서 `MyProjectile`을 우클릭하고 **MyProjectile 기반 블루프린트 클래스 생성**을 골라 이름을 `BP_MyProjectile`로 짓는다.
8. `BP_MyProjectile`의 컴포넌트 탭에서 `Mesh`를 고르고 **스태틱 메시**에 엔진 기본 도형 `Sphere`를 지정한다. 목록에서 `엔진/콘텐츠/BasicShapes` 폴더를 열거나 `Sphere`로 검색한다. `엔진` 폴더가 보이지 않으면 콘텐츠 브라우저의 톱니바퀴 **세팅** → **엔진 콘텐츠**를 체크한다.
9. 엔진의 `Sphere`는 지름 100cm에 피벗이 중심이므로, `Mesh`의 **스케일**을 `0.2`로 줄여 지름 20cm로 만들면 `Collision` 구체(반지름 10cm) 크기에 맞는다.
10. 컴파일하고 저장한다.

![BP_MyProjectile 컴포넌트 패널의 Collision 아래 Mesh와 가로줄 아래 Movement](./img/28-projectile-components.png)

컴포넌트 탭에서 `Collision` 아래 `Mesh`가 붙어 있고, 가로줄 아래에 `Movement`가 보이면 성공입니다. C++로 만든 컴포넌트는 `Collision (Collision)`처럼 변수 이름이 괄호로 함께 보이고, 오른쪽에 `C++에서 편집` 링크가 붙습니다. 뷰포트에서 흰 구체 크기와 콜리전 선이 거의 겹쳐야 합니다.

### 28-6 발사체 스폰

발사체 클래스가 생겼으니 캐릭터가 쏠 때마다 하나씩 스폰하면 됩니다. 그런데 C++ 클래스 `AMyProjectile`을 직접 스폰하면 메시가 비어 있어 아무것도 보이지 않습니다. 메시를 지정한 것은 블루프린트 `BP_MyProjectile`이기 때문입니다. 그래서 캐릭터에는 "어떤 클래스를 스폰할지"를 담는 변수를 두고, 블루프린트에서 `BP_MyProjectile`을 골라 넣습니다. Chapter 14에서 **Spawn Actor from Class** 노드의 **Class** 칸에 `BP_Projectile`을 고른 것을 C++ 변수로 만든 셈입니다.

1. 캐릭터 헤더의 `private:` 아래에 변수를 추가한다.

```cpp
// MyCharacter.h
UPROPERTY(EditAnywhere, Category = Attack)
TSubclassOf<class AMyProjectile> ProjectileClass;
```

#### 코드 해석

- `TSubclassOf<AMyProjectile>`는 "`AMyProjectile` 또는 그 자식 클래스" 하나를 담는 변수입니다. 디테일 패널에서는 드롭다운으로 보이고, 목록에 `MyProjectile`과 `BP_MyProjectile`만 나옵니다. 다른 클래스를 잘못 넣을 수 없게 막아 줍니다.
- 객체가 아니라 클래스를 담습니다. 총알 하나가 아니라 "총알 설계도"를 들고 있다가, 쏠 때마다 그 설계도로 새 총알을 찍어 냅니다.
- 앞에 `class`를 붙여 전방 선언했으므로 헤더에 `MyProjectile.h`를 포함하지 않아도 됩니다.

2. `MyCharacter.cpp` 위쪽에 `MyProjectile.h`를 포함하고, `Fire` 함수의 내용을 발사체 스폰으로 바꾼다. 히트스캔 코드는 28-7에서 되살리므로 지우기 전에 메모장에 복사해 둔다.

```cpp
// MyCharacter.cpp
#include "MyProjectile.h"

void AMyCharacter::Fire()
{
	if (ProjectileClass == nullptr)
	{
		return;
	}

	FActorSpawnParameters SpawnParams;
	SpawnParams.Owner = this;
	SpawnParams.Instigator = this;

	GetWorld()->SpawnActor<AMyProjectile>(ProjectileClass, GetMuzzleTransform(), SpawnParams);
}
```

#### 코드 해석

- `ProjectileClass`가 비어 있으면 스폰할 것이 없으므로 바로 돌아갑니다. 이 검사를 빼도 `SpawnActor`가 실패할 뿐 크래시는 나지 않지만, 무엇이 잘못됐는지 알기 어려워집니다. 필요하면 `return` 앞에 `PLOG(Warning, TEXT("ProjectileClass is empty"))`를 넣어 둡니다.
- `SpawnActor<타입>(클래스, 트랜스폼, 옵션)`은 Chapter 14의 **Spawn Actor from Class** 노드와 같은 일을 합니다. `<AMyProjectile>`로 타입을 적었으므로 스폰된 액터를 `AMyProjectile*`로 돌려줍니다. 여기서는 돌려받은 값을 쓰지 않습니다.
- `FActorSpawnParameters`는 스폰 옵션을 담는 구조체입니다. `Owner`는 이 액터의 주인, `Instigator`는 이 액터를 생기게 한 폰입니다. `Instigator`를 넣어야 발사체의 `BeginPlay`에서 `GetInstigator()`로 쏜 사람을 알아 자신과 부딪히지 않고, `OnHit`에서 `GetInstigatorController()`로 처치 점수를 넘길 수 있습니다.
- 위치와 회전은 28-3의 `GetMuzzleTransform()`을 그대로 넘깁니다. 프로젝타일 무브먼트는 액터 앞쪽으로 날아가므로 총구 트랜스폼의 회전, 곧 컨트롤 회전이 발사 방향입니다. 위를 보고 쏘면 위로 날아갑니다.

3. 빌드한다.
4. `BP_ThirdPersonCharacter`의 디테일 패널에서 **Projectile Class**에 `BP_MyProjectile`을 지정하고 컴파일, 저장한다.
5. 플레이해서 과녁 캐릭터를 조준하고 오른쪽 버튼을 누른다.

흰 구체가 조준점 방향으로 날아가고, 과녁에 닿으면 사라지면서 출력 로그에 체력 감소 줄이 찍히면 성공입니다. 허공으로 쏜 구체는 3초 뒤 사라집니다. 플레이 중 **아웃라이너**에서 `BP_MyProjectile` 항목이 생겼다가 사라지는 것도 확인할 수 있습니다.

`BP_MyProjectile`의 `Movement`를 고르고 `ProjectileGravityScale`을 `1`로 바꾸면 구체가 포물선을 그리며 떨어집니다. 30m/초는 느린 편이라 멀리 있는 과녁을 맞히려면 위쪽을 겨냥해야 합니다. 28-2 표에서 발사체의 정확도 칸에 쓴 "앞을, 위를 겨냥해야 한다"가 바로 이것입니다.

![ProjectileGravityScale을 1로 바꾸고 연달아 쏜 구체를 옆에서 본 모습: 1 쏜 캐릭터, 2 멀어질수록 조금씩 낮아지는 구체들](./img/28-projectile-arc-result.png)

### 28-7 두 방식을 골라 쓰기

지금은 `Fire`를 고칠 때마다 히트스캔 코드가 사라졌다가 돌아옵니다. 두 방식을 모두 남겨 두고 디테일 패널의 체크 하나로 바꿀 수 있으면 비교하기도 편하고, Chapter 29에서 무기마다 방식을 다르게 정할 때도 그대로 쓸 수 있습니다. `Fire`는 입력을 받아 어느 쪽을 부를지만 고르고, 실제 발사는 두 함수로 나눕니다.

1. 캐릭터 헤더에 변수 하나와 함수 두 개를 추가한다.

```cpp
// MyCharacter.h
UPROPERTY(EditAnywhere, Category = Attack)
bool bUseHitscan = true;

void FireHitscan();
void FireProjectile();
```

2. `MyCharacter.cpp`의 `Fire`를 세 함수로 나눈다. `FireHitscan`의 내용은 28-4의 `Fire`, `FireProjectile`의 내용은 28-6의 `Fire`를 그대로 옮긴다.

```cpp
// MyCharacter.cpp
void AMyCharacter::Fire()
{
	if (bUseHitscan)
	{
		FireHitscan();
	}
	else
	{
		FireProjectile();
	}
}

void AMyCharacter::FireHitscan()
{
	// 28-4의 Fire 내용 (라인 트레이스, 디버그 선, ApplyDamage)
}

void AMyCharacter::FireProjectile()
{
	// 28-6의 Fire 내용 (ProjectileClass 검사, SpawnActor)
}
```

#### 코드 해석

- `bUseHitscan`처럼 참·거짓 변수 이름은 `b`로 시작하는 것이 언리얼의 규칙입니다. 디테일 패널에서는 앞의 `b`가 빠진 **Use Hitscan** 체크 상자로 보입니다.
- `Fire`는 입력과 묶인 단 하나의 입구입니다. 입력 바인딩(28-3)은 그대로 두고 안쪽만 갈라지므로, 방식을 늘려도 입력 코드는 건드리지 않습니다. Chapter 29에서 발사음을 붙일 때도 이 `Fire` 한 곳에만 넣으면 두 방식 모두 소리가 납니다.
- 두 함수 모두 `GetMuzzleTransform()`을 쓰므로 같은 곳에서 같은 방향으로 나갑니다. 방식을 바꿔도 조준점은 같습니다.

3. 빌드하고 `BP_ThirdPersonCharacter`의 디테일 패널에서 **Use Hitscan**을 켠 채로 한 번, 끈 채로 한 번 플레이해 쏴 본다.

체크가 켜져 있으면 초록·빨강 선이, 꺼져 있으면 흰 구체가 나가면 성공입니다.

### 28-8 안 맞을 때 확인 순서

총이 맞지 않을 때 원인은 대부분 아래 중 하나입니다. 위에서부터 차례로 확인합니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 눌러도 아무 일이 없다 | **Fire Action**이 비어 있거나 `IMC_Default` 매핑이 없다 | 28-3의 로그로 입력부터 확인한다 |
| 히트스캔 선이 과녁을 뚫고 빨갛게 지나간다 | 과녁의 콜리전이 `Attack` 채널을 무시한다 | 과녁 캡슐에 `MyCharacter` 프리셋이 지정됐는지 확인한다(Chapter 23) |
| 선은 초록인데 체력이 그대로다 | 맞은 액터가 `TakeDamage`를 재정의하지 않았다 | 초록 선이 끝난 곳의 액터가 Chapter 24의 `TakeDamage`를 가진 캐릭터인지 확인한다 |
| 발사체가 나오지 않는다 | **Projectile Class**가 비어 있다 | `BP_ThirdPersonCharacter`에서 `BP_MyProjectile`을 지정한다 |
| 발사체가 나오자마자 사라진다 | 쏜 사람 캡슐에 부딪혔다. `Instigator`를 넣지 않았다 | `SpawnParams.Instigator = this`를 확인한다 |
| 발사체가 보이지 않는데 맞기는 한다 | C++ 클래스 `MyProjectile`을 지정해 메시가 없다 | **Projectile Class**를 `BP_MyProjectile`로 바꾼다 |
| 발사체로 쓰러뜨려도 처치 점수가 오르지 않는다 | `ApplyDamage`에 컨트롤러가 넘어가지 않았다 | `GetInstigatorController()`를 넘겼는지, 스폰 때 `Instigator`를 넣었는지 확인한다 |

### 28-9 따라하기 — 두 가지 총

1. `MyCharacter` 생성자에서 `bUseControllerRotationYaw`를 켜고, `bOrientRotationToMovement`를 끄고, `CameraBoom` 길이를 `0`, 높이를 `70`으로 바꾸고, 메시의 소유자 숨김을 켠다.
2. 빌드하고 `BP_ThirdPersonCharacter`의 같은 칸이 C++ 값과 같은지 확인한 뒤 1인칭으로 보이는지 플레이한다.
3. `콘텐츠/Input`에 `IA_Fire`를 만들고 `IMC_Default`에서 오른쪽 마우스 버튼에 연결한다.
4. 헤더에 `FireAction`, `Fire`, `GetMuzzleTransform`을 추가하고 `SetupPlayerInputComponent`에서 `Started`로 바인딩한다.
5. `GetMuzzleTransform`을 만들고 `Fire`에 로그를 찍어, **Fire Action**에 `IA_Fire`를 지정한 뒤 입력을 확인한다.
6. `FireRange`, `FireDamage`를 추가하고 `Fire`를 라인 트레이스로 바꾼다. 과녁을 다섯 번 맞혀 쓰러지는지, 디버그 선 색이 맞는지 확인한다.
7. 액터를 부모로 C++ 클래스 `MyProjectile`을 만들고 `Collision`, `Mesh`, `Movement`, `OnHit`을 채운다.
8. 빌드하고 `BP_MyProjectile`을 만들어 메시에 엔진 기본 도형 `Sphere`(`엔진/콘텐츠/BasicShapes`)를 넣고 스케일을 `0.2`로 줄인다.
9. 캐릭터에 `ProjectileClass`를 추가하고 `Fire`를 발사체 스폰으로 바꾼 뒤, **Projectile Class**에 `BP_MyProjectile`을 지정해 쏴 본다.
10. `BP_MyProjectile`의 `ProjectileGravityScale`을 `1`로 바꿔 포물선으로 날아가는지 본다.
11. `bUseHitscan`, `FireHitscan`, `FireProjectile`을 추가해 `Fire`를 나누고, **Use Hitscan** 체크로 두 방식을 바꿔 가며 쏴 본다.

총은 완성됐지만 아직 소리도 이펙트도 없고, 체력은 캐릭터 안에 묶여 있어 다른 액터가 쓸 수 없습니다. Chapter 29에서는 체력을 컴포넌트로 떼어 내고 발사음과 명중 이펙트를 붙여 한 판짜리 FPS 미니 게임으로 묶습니다.

## 연습문제

### 1. 무기에 맞는 방식 고르기

저격총과 유탄 발사기를 만들려고 합니다. 각각 히트스캔과 발사체 중 어느 방식이 어울리는지 고르고, 이유를 28-2 표의 항목(정확도, 비용, 눈에 보이는 것) 중 하나를 들어 한 문장씩 쓰세요.

<details>
<summary>정답</summary>

저격총은 히트스캔입니다. 조준점에 놓인 대상이 거리와 상관없이 바로 맞아야 저격의 손맛이 나기 때문입니다. 유탄 발사기는 발사체입니다. 포물선으로 날아가 바닥에서 튀는 모습이 보여야 하고, 플레이어가 낙차를 읽고 겨냥해야 하기 때문입니다.

</details>

### 2. 쏘자마자 사라지는 총알

친구가 `AMyProjectile::BeginPlay`에서 `IgnoreActorWhenMoving` 줄을 지웠더니, 정면을 보고 쏠 때 총알이 나오자마자 사라지고 자기 체력이 깎인다고 합니다. 원인을 한두 문장으로 쓰세요.

<details>
<summary>정답</summary>

총알이 눈 앞 50cm에서 생기는데 반지름 10cm 구체가 자기 캡슐과 닿거나 겹쳐, 날아가기 시작하자마자 쏜 사람 캡슐에 부딪힙니다. `OnHit`이 쏜 사람에게 `ApplyDamage`를 호출한 뒤 `Destroy`하므로 자기 체력이 깎이고 총알이 사라집니다.

</details>

### 3. 튕기지 않는 유탄

`BP_MyProjectile`의 `Movement`에서 `bShouldBounce`를 켜고 `ProjectileGravityScale`을 `1`로 바꿨습니다. 그런데 바닥에 닿으면 튕기지 않고 그 자리에서 사라집니다. 원인이 되는 코드 한 줄과 이유를 쓰세요.

<details>
<summary>정답</summary>

`OnHit` 끝의 `Destroy();`입니다. 튕길 때도 블록 반응으로 부딪힌 것이므로 `OnComponentHit`이 방송되고, `OnHit`은 상대가 무엇이든 무조건 `Destroy`를 호출합니다. 바닥이나 벽에서는 사라지지 않게 하려면 데미지를 줄 수 있는 상대일 때만 `Destroy`하도록 조건 안으로 옮깁니다.

</details>

### 4. 벽 너머의 적

히트스캔으로 벽 뒤에 숨은 적을 조준해 쐈더니 선이 벽을 뚫고 지나가 적에게 닿은 초록 선이 그려지고 적의 체력이 깎였습니다. 왜 그런지 쓰고, 고치는 방법 하나를 쓰세요.

<details>
<summary>정답</summary>

Chapter 23에서 `Attack` 트레이스 채널의 기본 반응을 무시로 정했기 때문에, 반응을 따로 정하지 않은 벽은 선을 막지 않습니다. 벽의 콜리전 프리셋을 `Custom`으로 바꿔 `Attack`을 블록으로 정하거나, 프로젝트 세팅에서 `Attack`의 기본 반응을 `Block`으로 바꿉니다. 뒤의 방법은 근접 공격 스윕도 벽에 막히게 만듭니다.

</details>

### 5. 오르지 않는 처치 점수

발사체 `OnHit`의 `ApplyDamage`에서 세 번째 값 `GetInstigatorController()`를 `nullptr`로 바꿨습니다. 과녁은 여전히 쓰러질까요? 처치 점수는 오를까요? 결과와 이유를 쓰세요.

<details>
<summary>정답</summary>

과녁은 여전히 쓰러지지만 처치 점수는 오르지 않습니다. 체력 감소는 `TakeDamage`의 `DamageAmount`만 쓰므로 그대로 일어나지만, Chapter 24에서 처치 점수는 `EventInstigator`의 플레이어 스테이트에 더했기 때문에 컨트롤러가 `nullptr`이면 누구에게 점수를 줄지 알 수 없습니다.

</details>

---

[<< 이전 문서](./27-navigation.md) / [다음 문서 >>](./29-fps-system-integration.md)

[상위 문서로 돌아가기](./README.md)
