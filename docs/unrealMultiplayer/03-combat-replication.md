# Chapter 03 전투 리플리케이션

> 이 장은 Chapter 02를 마친 뒤 합니다. Chapter 02에서 복제한 `HealthComponent`의 체력, 언리얼 엔진 과정 Chapter 22·23의 콤보 공격(`Attack`, `AttackCheck`), Chapter 28의 `Fire`·`FireHitscan`·`FireProjectile`·`AMyProjectile`, Chapter 29의 `FireSound`·`ImpactSound`·`ImpactFX`를 씁니다.

## 학습 목표

- 발사와 공격 요청을 Server RPC로 보내고, 판정과 데미지를 서버에서만 하도록 나눌 수 있다.
- 발사체를 서버에서 스폰하고 액터 복제로 모든 창에 보이게 할 수 있다.
- 소리, 이펙트, 공격 몽타주처럼 보이기만 하는 처리를 Multicast RPC로 모든 컴퓨터에서 재생할 수 있다.
- 입력한 플레이어의 화면에서는 공격 동작을 바로 재생하고, Multicast로 한 번 더 재생되는 것을 막을 수 있다.
- 클라이언트 예측 없이 서버가 판정할 때 생기는 지연을 네트워크 에뮬레이션으로 확인하고 그 한계를 설명할 수 있다.

## 본문

### 03-1 지금 무엇이 어긋나는가

Chapter 02에서 체력은 서버만 줄이고, 줄어든 값은 RepNotify로 모든 창에 전달하도록 고쳤습니다. 그런데 체력을 줄여 달라는 쪽, 곧 발사와 공격은 아직 언리얼 엔진 과정 Chapter 29 그대로입니다. 입력을 받은 컴퓨터에서 `Fire`와 `Attack`이 실행되고, 그 안의 라인 트레이스, 발사체 스폰, 소리, 몽타주도 모두 그 컴퓨터 한 곳에서만 일어납니다.

플레이어 수 `2`, 넷 모드 **Play As Listen Server**로 실행하고(Chapter 01) 두 창을 나란히 놓습니다. 먼저 **클라이언트 창**에서 서버 쪽 캐릭터를 공격해 봅니다.

| 클라이언트 창에서 한 일 | 클라이언트 창 | 서버 창 |
|---|---|---|
| 히트스캔으로 쏜다 | 디버그 선, 총성, 불꽃이 보인다. 상대 체력바는 그대로다 | 아무 일도 없다. 총성도 들리지 않는다 |
| 발사체로 쏜다 | 구체가 날아가 맞는다. 체력바는 그대로다 | 구체가 없다 |
| 근접 공격을 한다 | 내 캐릭터가 칼을 휘두른다. 맞혀도 체력바는 그대로다 | 그 캐릭터가 가만히 서 있다 |

이번에는 **서버 창**에서 클라이언트 쪽 캐릭터를 공격합니다.

| 서버 창에서 한 일 | 서버 창 | 클라이언트 창 |
|---|---|---|
| 히트스캔으로 쏜다 | 정상. 상대 체력이 준다 | 체력바는 함께 줄지만 총성과 불꽃이 없다 |
| 발사체로 쏜다 | 정상 | 구체는 보이지 않는데 체력이 준다 |
| 근접 공격을 한다 | 정상 | 서버 캐릭터는 가만히 서 있는데 내 체력이 준다 |

원인은 모두 같습니다. `Fire`와 `Attack`이 **입력을 받은 컴퓨터에서만** 실행되기 때문입니다.

- 클라이언트가 부른 `ApplyDamage`는 `HealthComponent`까지 가지도 않습니다. Chapter 02에서 본 것처럼 캐릭터 같은 폰은 서버가 아닌 컴퓨터에서 `TakeDamage`가 불리면 피해를 받지 않고 `0`을 돌려주므로 `OnTakeAnyDamage`가 방송되지 않습니다. 클라이언트가 체력을 깎지 못하는 것은 맞는 동작이고, 빠진 것은 "서버에게 대신 해 달라고 요청하는 길"입니다.
- 서버 창에서 공격하면 데미지가 들어갑니다. 호스트는 플레이어이면서 서버이기도 하기 때문입니다. 줄어든 체력은 Chapter 02의 복제로 클라이언트 창에도 보입니다. 결과(체력)는 이미 맞는데, 그 결과를 만든 사건(총성, 구체, 칼 휘두르기)만 빠진 상태입니다.

한쪽 창에서만 되는 기능은 대부분 이 차이에서 나옵니다. 호스트 창에서 잘 되면 "된다"고 착각하기 쉬우므로, 멀티플레이 기능은 항상 **클라이언트 창에서 먼저** 확인합니다.

### 03-2 누가 어디서 실행하는가

코드를 고치기 전에 처리마다 어느 컴퓨터에서 실행해야 하는지 먼저 정합니다. Chapter 01의 기준 그대로입니다. **결과에 영향을 주는 일**은 서버 한 곳에서, **보이고 들리기만 하는 일**은 모든 컴퓨터에서 합니다. 컴퓨터는 캐릭터 하나를 기준으로 세 가지로 나눕니다.

| 이름 | 뜻 |
|---|---|
| 서버 | 판정과 데미지를 결정하는 컴퓨터. 리슨 서버에서는 호스트의 컴퓨터 |
| 소유 클라이언트 | 그 캐릭터를 조종하는 플레이어의 컴퓨터. 호스트의 캐릭터라면 서버가 곧 소유 클라이언트다 |
| 다른 클라이언트 | 그 캐릭터를 화면으로 보기만 하는 컴퓨터 |

전투에 들어 있는 처리를 이 세 곳에 나누면 다음과 같습니다.

| 처리 | 서버 | 소유 클라이언트 | 다른 클라이언트 | 전달 방법 |
|---|---|---|---|---|
| 발사·공격 입력 받기 | 호스트 캐릭터일 때만 | 실행 | - | 입력 바인딩 |
| 쏠 수 있는지 판단 | 실행 | - | - | Server RPC로 요청받는다 |
| 히트스캔 라인 트레이스와 데미지 | 실행 | - | - | Server RPC 안에서 |
| 발사체 스폰과 충돌 데미지 | 실행 | - | - | Server RPC 안에서 |
| 발사체가 날아가는 모습 | 실행 | 실행 | 실행 | 액터 복제 |
| 체력 감소 결과 | 실행 | 실행 | 실행 | Chapter 02의 RepNotify |
| 총성, 명중음, 불꽃 | 실행 | 실행 | 실행 | Multicast RPC |
| 공격 몽타주 재생 | 실행 | 실행(바로) | 실행 | 직접 재생 + Multicast RPC |
| 근접 판정(`AttackCheck`) | 실행 | - | - | `HasAuthority` 가드 |

세 가지 공격의 흐름을 화살표로 적으면 다음과 같습니다. 이 장의 나머지 절은 이 흐름을 한 줄씩 코드로 옮기는 일입니다.

```text
히트스캔
클라이언트 Fire → Server_RequestFire (Server RPC) → 서버: 발사 간격 검사 → FireHitscan
  → 라인 트레이스, ApplyDamage → 서버에서 체력 감소 → 복제 → 클라이언트 OnRep_CurrentHealth
  → Multicast_PlayFireFX → 서버와 모든 클라이언트에서 총성, 불꽃

발사체
클라이언트 Fire → Server_RequestFire → 서버: FireProjectile (SpawnActor)
  → 액터 복제 → 모든 클라이언트에 구체가 생긴다
  → 서버의 구체만 OnHit에서 ApplyDamage → 체력 복제

근접 공격
클라이언트 Attack → 내 화면에서 콤보 몽타주 바로 재생 + Server_Attack (Server RPC)
  → 서버: Multicast_Attack → 서버와 다른 클라이언트에서 몽타주 재생 (입력한 컴퓨터는 건너뜀)
  → 서버의 몽타주에서만 AttackCheck 판정 → ApplyDamage → 체력 복제
```

RPC에는 **Reliable**과 **Unreliable** 중 하나를 붙입니다. 전투에서는 이렇게 고릅니다.

| 지정자 | 뜻 | 이 장에서 쓰는 곳 |
|---|---|---|
| `Reliable` | 도착과 순서를 보장한다. 빠지면 엔진이 다시 보낸다 | 발사 요청, 공격 요청, 공격 몽타주. 빠지면 결과나 콤보가 달라진다 |
| `Unreliable` | 빠질 수 있다. 대신 가볍다 | 총성, 불꽃. 하나 빠져도 게임 결과는 같다 |

`Reliable`은 보장하는 만큼 비쌉니다. 매 프레임처럼 아주 자주 보내는 RPC를 `Reliable`로 두면 보낼 대기열이 넘쳐 연결이 끊길 수 있습니다. 클릭할 때 한 번 보내는 요청에만 `Reliable`을 씁니다.

### 03-3 발사 요청을 Server RPC로 보내기

클라이언트가 직접 라인 트레이스를 하고 데미지를 주면, 조작된 클라이언트는 벽 너머의 적을 맞혔다고 우길 수도 있고 초당 수백 발을 쏠 수도 있습니다. 그래서 클라이언트는 "쏘고 싶다"는 **요청만** 보내고, 쏠 수 있는지 판단하고 실제로 쏘는 일은 서버가 합니다. Chapter 01에서 이름만 소개한 `Server_RequestFire`를 여기서 선언하고 구현합니다. 모양은 Chapter 01의 시험용 `Server_UseAmmo`(T 키)와 같습니다. 그때는 탄약 수를 줄였고, 이번에는 실제로 쏩니다.

언리얼 엔진 과정 Chapter 29의 `Fire`는 발사음을 재생한 뒤 `bUseHitscan`에 따라 `FireHitscan` 또는 `FireProjectile`을 불렀습니다. 이 내용을 통째로 서버에서 실행되는 함수로 옮기고, `Fire`에는 요청 한 줄만 남깁니다.

1. `MyCharacter.h`의 클래스 안에 아래를 추가한다. `bUseHitscan`, `FireHitscan`, `FireProjectile`은 Chapter 28에서 만든 그대로 둔다.

```cpp
// MyCharacter.h 의 클래스 안
private:
	UFUNCTION(Server, Reliable)
	void Server_RequestFire();

	bool CanFire() const;

	UPROPERTY(EditAnywhere, Category = Attack)
	float FireInterval = 0.2f;

	float LastFireTime = -100.0f;
```

2. `MyCharacter.cpp`의 `Fire`를 아래처럼 바꾸고, 함수 두 개를 새로 만든다.

```cpp
// MyCharacter.cpp
void AMyCharacter::Fire()
{
	Server_RequestFire();
}

bool AMyCharacter::CanFire() const
{
	return GetWorld()->GetTimeSeconds() - LastFireTime >= FireInterval;
}

void AMyCharacter::Server_RequestFire_Implementation()
{
	if (!CanFire())
	{
		return;
	}

	LastFireTime = GetWorld()->GetTimeSeconds();

	PLOG(Warning, TEXT("%s fire on %s"), *GetName(),
		GetNetMode() == NM_Client ? TEXT("Client") : TEXT("Server"));

	// Chapter 29의 Fire에서 옮겨 온 발사음. 03-5에서 Multicast로 옮긴다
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
```

#### 코드 해석

- `UFUNCTION(Server, Reliable)`은 "이 함수를 부르면 서버에서 실행해 달라"는 표시입니다. 클라이언트가 `Server_RequestFire()`를 부르면 요청이 네트워크로 나가고, 서버에서 같은 캐릭터의 `Server_RequestFire_Implementation`이 실행됩니다.
- 부르는 이름은 `Server_RequestFire`, 내용을 적는 이름은 `Server_RequestFire_Implementation`입니다. `Server_RequestFire` 자체의 몸통은 언리얼 헤더 툴이 자동으로 만들어 줍니다. 헤더에는 `Server_RequestFire`만 선언합니다.
- `Fire`는 입력을 받은 컴퓨터에서 실행됩니다. 이제 직접 쏘지 않고 요청만 보냅니다. 입력 바인딩(Chapter 28)은 그대로입니다.
- `CanFire`는 마지막 발사 뒤 `FireInterval`초가 지났는지 봅니다. `GetWorld()->GetTimeSeconds()`는 레벨이 시작된 뒤 흐른 시간입니다. 이 검사가 **서버 쪽 함수 안에** 있으므로, 조작된 클라이언트가 요청을 초당 수백 번 보내도 서버는 0.2초에 한 발만 쏩니다.
- `LastFireTime`은 서버에서만 바뀌고 복제하지 않습니다. 판단에만 쓰는 값이라 클라이언트가 알 필요가 없습니다.
- `PLOG`에 `GetNetMode()`를 함께 찍었습니다. PIE의 창들은 한 프로그램 안에서 돌기 때문에 로그가 출력 로그 하나에 섞여 나옵니다. 리슨 서버에서는 `NM_ListenServer`, 클라이언트에서는 `NM_Client`이므로 어느 쪽에서 찍혔는지 글자로 구분할 수 있습니다. 롤까지 찍는 방법은 Chapter 04에서 다룹니다.
- 호스트가 `Server_RequestFire()`를 부르면 네트워크를 거치지 않고 그 자리에서 `_Implementation`이 실행됩니다. 그래서 호스트와 클라이언트가 같은 코드 경로를 탑니다.
- 옛 자료에는 `UFUNCTION(Server, Reliable, WithValidation)`과 `_Validate` 함수가 함께 나옵니다. 지금 엔진에서는 필수가 아니며, 이 과정은 검사를 `_Implementation` 안에 직접 씁니다.

함수마다 어디서 실행되는지 정리하면 다음과 같습니다.

| 함수 | 서버 | 소유 클라이언트 | 다른 클라이언트 |
|---|---|---|---|
| `Fire` | 호스트 캐릭터일 때만 | 실행 | - |
| `Server_RequestFire_Implementation` | 실행 | - | - |
| `FireHitscan`, `FireProjectile` | 실행 (`_Implementation` 안에서만 불린다) | - | - |
| `GetMuzzleTransform` | 실행 | - | - |

`FireHitscan`이 서버에서 실행되므로 조준 방향도 서버가 계산합니다. `GetMuzzleTransform`은 컨트롤러의 컨트롤 회전을 쓰는데, 캐릭터 무브먼트가 이동 정보를 보낼 때 이 회전도 함께 서버로 보내고 있어서 클라이언트가 보는 방향과 거의 같습니다. `ApplyDamage`에 넘기는 `GetController()`도 서버에서만 제대로 나옵니다. 클라이언트에는 다른 플레이어의 컨트롤러가 없어서, 클라이언트에서 다른 캐릭터의 `GetController()`를 부르면 `nullptr`입니다.

3. 빌드하고 플레이어 수 2, 리슨 서버로 실행한다.
4. 클라이언트 창에서 히트스캔으로 서버 쪽 캐릭터를 쏜다.

출력 로그에 `fire on Server`가 찍히고, 서버 창과 클라이언트 창 양쪽에서 맞은 캐릭터의 체력바가 함께 줄면 성공입니다. 디버그 선은 서버에서 그려지므로 서버 창에만 보입니다. 총성도 지금은 서버 창에서만 들리는데, 03-5에서 고칩니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 빌드할 때 `Server_RequestFire`가 이미 정의되어 있다는 오류 | `.cpp`에 `_Implementation`을 빼고 `Server_RequestFire`라는 이름으로 몸통을 적었습니다. 엔진이 만든 몸통과 겹칩니다. 이름 끝에 `_Implementation`을 붙입니다 |
| `Server_RequestFire_Implementation`을 찾을 수 없다는 링크 오류 | `_Implementation` 함수를 정의하지 않았거나 철자가 다릅니다 |
| 클라이언트 창에서 쏴도 로그가 없다 | `Fire`가 `Server_RequestFire()`를 부르는지 봅니다. Chapter 01에서 본 대로 Server RPC는 그 클라이언트가 소유한 액터에서만 서버로 갑니다. 문이나 상자처럼 소유자가 없는 액터에서 부르면 요청이 버려집니다 |

#### 시험용 H 키도 서버에 요청하기

Chapter 02를 마친 뒤로 언리얼 엔진 과정 Chapter 25의 시험용 자기 데미지 키 `H`는 서버 창에서만 동작합니다. `BP_ThirdPersonCharacter`의 `H` 이벤트가 입력한 컴퓨터에서 `Apply Damage`를 부르기 때문에, 클라이언트 창에서 누르면 클라이언트의 캐릭터가 피해를 받지 않아 아무 일도 없습니다. 발사와 똑같은 문제이므로 같은 방법으로 고칩니다. 블루프린트에서도 커스텀 이벤트를 Server RPC로 만들 수 있습니다.

1. `BP_ThirdPersonCharacter`의 이벤트 그래프에서 우클릭해 **커스텀 이벤트 추가**를 누르고 이름을 `Server_SelfDamage`로 짓는다.
2. 이벤트 노드를 고르고 디테일 패널의 **리플리케이트**(Replicates) 칸을 **서버에서 실행**(Run on Server)으로 바꾼 뒤, **신뢰성**(Reliable)에 체크한다.
3. 원래 `H`의 **Pressed**에 붙어 있던 `Apply Damage`(Damaged Actor `Self`, Base Damage `10`)를 떼어 `Server_SelfDamage` 뒤에 연결한다.
4. `H`의 **Pressed**에는 `Server_SelfDamage` 호출 노드를 연결한다.

![1 H 키 Pressed에서 Server_SelfDamage 호출, 2 Server_SelfDamage 이벤트 뒤의 Apply Damage, 3 디테일 패널의 리플리케이트 서버에서 실행과 신뢰성 체크](./img/03-server-selfdamage-event.png)

#### 노드 해석

- 리플리케이트를 **서버에서 실행**으로 둔 커스텀 이벤트는 C++의 `UFUNCTION(Server, Reliable)`과 같습니다. 호출 노드는 입력한 컴퓨터에서, 이벤트 뒤의 노드들은 서버에서 실행됩니다. 이벤트 노드 오른쪽 위에 서버에서 실행된다는 표시가 붙습니다.
- `Apply Damage`가 서버에서 불리므로 `HealthComponent`가 피해를 받고, 줄어든 체력은 Chapter 02의 복제로 두 창에 전달됩니다.
- 블루프린트에는 `_Implementation`이 따로 없습니다. 이벤트 하나가 C++의 선언과 `_Implementation`을 함께 맡습니다.

클라이언트 창에서 `H`를 누를 때마다 서버 창과 클라이언트 창 양쪽에서 내 체력바가 10%씩 줄면 성공입니다.

### 03-4 발사체 복제하기

`BP_ThirdPersonCharacter`의 **Use Hitscan** 체크를 끄고 클라이언트 창에서 쏴 봅니다. 이번에는 **서버 창에만** 구체가 날아가고, 클라이언트 창에서는 아무것도 보이지 않는데 맞은 캐릭터의 체력만 줄어듭니다. 서버에서 스폰한 것은 맞지만, `AMyProjectile`이 **복제되지 않는 액터**이기 때문입니다. 캐릭터는 엔진의 `ACharacter`가 복제를 켜 두었지만, 액터를 부모로 새로 만든 클래스는 기본값이 꺼져 있습니다. Chapter 01에서 본 대로 액터 복제를 켭니다.

1. `MyProjectile.cpp`의 생성자 끝에 두 줄을 추가한다.

```cpp
// MyProjectile.cpp 의 생성자 끝
bReplicates = true;
SetReplicateMovement(true);
```

2. 부딪혔을 때의 처리를 서버에서만 하도록 `OnHit` 맨 앞에 가드를 넣는다.

```cpp
void AMyProjectile::OnHit(UPrimitiveComponent* HitComponent, AActor* OtherActor,
	UPrimitiveComponent* OtherComp, FVector NormalImpulse, const FHitResult& Hit)
{
	if (!HasAuthority())
	{
		return;
	}

	if (OtherActor != nullptr && OtherActor != this)
	{
		UGameplayStatics::ApplyDamage(OtherActor, Damage, GetInstigatorController(), this, UDamageType::StaticClass());
	}

	Destroy();
}
```

#### 코드 해석

- `bReplicates = true`는 이 액터를 **복제되는 액터**로 만듭니다. 서버에서 스폰하면 엔진이 모든 클라이언트에 같은 액터를 만들어 줍니다. 생성자에서 켜야 스폰되는 순간부터 복제됩니다.
- `SetReplicateMovement(true)`는 서버의 위치, 회전, 속도도 계속 보내게 합니다. 클라이언트의 구체도 자기 프로젝타일 무브먼트로 날아가지만, 서버 값으로 계속 맞춰지므로 서버와 같은 길을 갑니다. 이 줄을 빼면 처음 스폰된 자리만 전달되어, 구체가 클라이언트마다 조금씩 다른 길로 가거나 서버에서는 이미 사라졌는데 클라이언트에서는 계속 날아갑니다.
- 클라이언트에 생긴 구체에도 `BeginPlay`가 실행되어 `OnHit`이 등록되므로, 부딪히면 **컴퓨터마다** `OnHit`이 불립니다. 가드가 없으면 클라이언트의 구체도 `ApplyDamage`를 부릅니다. 맞은 것이 캐릭터면 클라이언트에서는 피해를 받지 않고, `BP_Crate` 같은 액터면 방송은 되지만 Chapter 02의 `ReduceHealth` 가드에서 멈춥니다. 체력은 두 번 깎이지 않지만, 판정은 서버 한 곳에서만 한다는 원칙이 깨지고 같은 일이 창 수만큼 일어납니다.
- `HasAuthority()`는 서버에서 스폰한 이 구체가 서버에서만 참입니다(Chapter 02). 서버의 구체가 `Destroy`하면 복제가 끝나면서 클라이언트의 구체도 함께 사라집니다. 클라이언트는 복제된 액터를 스스로 없앨 권한이 없으므로, 가드 없이 클라이언트에서 `Destroy`를 불러도 지워지지 않습니다.

스폰하는 쪽인 `FireProjectile`은 고칠 것이 없습니다. 03-3에서 이미 서버에서만 불리게 했기 때문입니다. 반대로 클라이언트가 직접 스폰하면 그 구체는 그 창에만 있는 가짜가 되어, 다른 사람에게 보이지 않고 맞아도 데미지가 없습니다.

| 일 | 서버의 구체 | 클라이언트의 구체 |
|---|---|---|
| 생기기 | `FireProjectile`의 `SpawnActor` | 복제로 생긴다 |
| 날아가기 | 프로젝타일 무브먼트 | 프로젝타일 무브먼트 + 서버 위치로 보정 |
| 부딪힘(`OnHit`) | `ApplyDamage` 뒤 `Destroy` | 가드에서 바로 돌아간다 |
| 사라지기 | `Destroy` | 서버의 구체가 사라지면 함께 사라진다 |

3. 빌드하고 **Use Hitscan**을 끈 채로 클라이언트 창에서 서버 쪽 캐릭터를 쏜다.

서버 창과 클라이언트 창 양쪽에서 구체가 같은 길로 날아가고, 맞는 순간 두 창에서 함께 사라지며 체력바가 줄면 성공입니다. 클라이언트 창에서 쏘면 구체가 아주 조금 늦게, 총구보다 약간 앞에서 나타나는 것처럼 보일 수 있습니다. 요청이 서버까지 갔다가 복제로 돌아오는 시간 때문이며, 03-7에서 자세히 봅니다.

구체가 여전히 서버 창에만 보이면 `BP_MyProjectile`을 열어 **클래스 디폴트**의 리플리케이션 분류에서 **Replicates** 체크가 꺼져 있지 않은지 확인합니다. 블루프린트에서 값을 바꿔 두었다면 C++ 생성자의 값보다 블루프린트 값이 우선합니다.

### 03-5 소리와 이펙트는 Multicast로

03-3에서 발사음을 서버 쪽 함수로 옮겼으므로, 이제 총성은 **서버 창에서만** 들립니다. 명중음과 불꽃도 서버에서 실행되는 `FireHitscan` 안에 있으므로 서버 창에서만 보입니다. Chapter 03을 시작하기 전에는 거꾸로 쏜 사람 창에서만 났습니다. 둘 다 틀렸습니다. 총성은 그 자리에 있는 모든 플레이어가 들어야 합니다.

체력처럼 리플리케이션으로 보내면 안 될까요? Chapter 01에서 나눈 대로 리플리케이션은 계속 유지되는 **상태**를 맞추는 도구입니다. 총성은 한 번 일어나고 끝나는 **사건**이므로, 서버가 "지금 이 일이 일어났다"고 모든 컴퓨터에 알리는 **Multicast RPC**를 씁니다. Chapter 01의 시험용 `Multicast_AmmoUsed`와 같은 모양입니다.

1. `MyCharacter.h`의 클래스 안에 Multicast RPC를 선언한다.

```cpp
// MyCharacter.h 의 클래스 안
private:
	UFUNCTION(NetMulticast, Unreliable)
	void Multicast_PlayFireFX(bool bHit, FVector ImpactPoint, FVector ImpactNormal);
```

2. `MyCharacter.cpp`에 내용을 적는다. Chapter 29에서 `Fire`와 `FireHitscan`에 나눠 넣었던 재생 코드를 이 함수 하나로 모은 것이다.

```cpp
// MyCharacter.cpp
void AMyCharacter::Multicast_PlayFireFX_Implementation(bool bHit, FVector ImpactPoint, FVector ImpactNormal)
{
	if (FireSound != nullptr)
	{
		UGameplayStatics::PlaySoundAtLocation(this, FireSound, GetActorLocation());
	}

	if (!bHit)
	{
		return;
	}

	if (ImpactSound != nullptr)
	{
		UGameplayStatics::PlaySoundAtLocation(this, ImpactSound, ImpactPoint);
	}

	if (ImpactFX != nullptr)
	{
		UNiagaraFunctionLibrary::SpawnSystemAtLocation(
			GetWorld(), ImpactFX, ImpactPoint, ImpactNormal.Rotation());
	}
}
```

3. `Server_RequestFire_Implementation`에서 03-3에 옮겨 둔 `FireSound` 재생 코드를 지운다.
4. `FireHitscan`에서 Chapter 29의 명중음·불꽃 코드(`if (bHit) { ... }` 묶음)를 지우고, 함수 끝에 Multicast 호출을 넣는다. 다 고친 `FireHitscan`은 다음과 같다.

```cpp
// MyCharacter.cpp
void AMyCharacter::FireHitscan()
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

	Multicast_PlayFireFX(bHit, Hit.ImpactPoint, Hit.ImpactNormal);
}
```

5. `FireProjectile`의 `SpawnActor` 다음 줄에 `Multicast_PlayFireFX(false, FVector::ZeroVector, FVector::ZeroVector);`를 넣어 총성만 재생한다.

#### 코드 해석

- `UFUNCTION(NetMulticast, Unreliable)`은 **서버에서 부르면** 서버와 모든 클라이언트에서 `_Implementation`이 실행되는 RPC입니다. 리슨 서버의 호스트도 서버에서 실행되는 몫으로 소리를 듣습니다.
- 클라이언트에서 Multicast를 부르면 다른 컴퓨터로 퍼지지 않고 그 클라이언트에서만 실행됩니다. 오류도 나지 않으므로, Multicast는 반드시 서버에서 실행되는 코드(여기서는 `FireHitscan`, `FireProjectile`) 안에서 부릅니다.
- RPC는 매개변수를 함께 보냅니다. 클라이언트는 라인 트레이스를 하지 않으므로 맞은 위치를 모릅니다. 서버가 계산한 `bHit`, 맞은 위치, 맞은 면의 방향을 그대로 넘겨서 모든 창의 같은 자리에 불꽃이 튀게 합니다.
- `Unreliable`로 두었습니다. 총성 한 번이 빠져도 게임 결과는 같고, 연사할 때 요청이 많아도 가볍습니다.
- `FVector` 대신 엔진의 `FVector_NetQuantize`(위치용), `FVector_NetQuantizeNormal`(방향용)을 쓰면 소수점을 줄여 더 적은 바이트로 보냅니다. 처음에는 `FVector`로 충분합니다.
- 발사체는 명중 위치를 쏘는 순간 알 수 없으므로 총성만 재생합니다. 발사체의 명중 피드백은 Chapter 29에서 Could로 남겨 둔 일이라 이 장에서도 다루지 않습니다.

| 함수 | 서버 | 소유 클라이언트 | 다른 클라이언트 |
|---|---|---|---|
| `FireHitscan`(트레이스, 데미지, Multicast 호출) | 실행 | - | - |
| `Multicast_PlayFireFX_Implementation`(소리, 불꽃) | 실행 | 실행 | 실행 |

6. 빌드하고 클라이언트 창에서 히트스캔으로 쏜 뒤, 서버 창에서도 쏜다.

어느 창에서 쏘든 서버 창과 클라이언트 창 양쪽에서 총성이 들리고, 맞힌 자리에 같은 불꽃이 튀면 성공입니다.

맞은 쪽의 반응도 같은 이유로 조심해야 합니다. 체력 컴포넌트가 듣는 `OnTakeAnyDamage`는 `ApplyDamage`를 처리한 서버에서만 방송됩니다. 여기에 화면 효과를 붙이면 서버 창에서만 보입니다. 맞은 반응을 모든 창에 보이게 하는 방법은 Chapter 02에서 다뤘습니다.

### 03-6 근접 공격 — 판정은 서버, 몽타주는 Multicast

언리얼 엔진 과정 Chapter 22의 콤보 공격은 `Attack`이 몽타주를 재생하고, 몽타주의 `AttackHitCheck` 노티파이가 `OnAttackHitCheck`를 방송하면 Chapter 23의 `AttackCheck`가 스윕으로 판정했습니다. 지금은 이 모든 일이 입력한 컴퓨터 한 곳에서만 일어나므로, 다른 창에서는 그 캐릭터가 가만히 서 있습니다. 발사와 같은 원칙으로 나눕니다. **칼을 휘두르는 모습**은 모든 컴퓨터에서 보여야 하고, **맞았는지 판정과 데미지**는 서버에서만 일어나야 합니다.

가장 단순한 방법은 `Attack`이 Server RPC를 보내고, 서버가 Multicast로 모든 컴퓨터에 몽타주를 재생시키는 것입니다. 그런데 이러면 입력한 플레이어 자신도 서버를 한 바퀴 돌아온 뒤에야 칼을 휘두릅니다. 지연이 100ms면 클릭하고 0.1초 뒤에 움직이니 조작이 굼뜨게 느껴집니다. 그래서 **입력한 컴퓨터는 바로 재생**하고, 서버에 알린 뒤 **나머지 컴퓨터만** Multicast로 재생합니다. 이때 Multicast는 입력한 컴퓨터에도 도착하므로, 거기서는 건너뛰어야 두 번 재생되지 않습니다.

1. Chapter 22에서 `Attack` 안에 적었던 콤보 로직을 새 함수 `ComboAttack`으로 옮긴다. `Attack`은 입력을 받는 입구로만 남긴다.
2. `MyCharacter.h`의 클래스 안에 아래를 추가한다.

```cpp
// MyCharacter.h 의 클래스 안
private:
	void ComboAttack();

	UFUNCTION(Server, Reliable)
	void Server_Attack();

	UFUNCTION(NetMulticast, Reliable)
	void Multicast_Attack();
```

3. `MyCharacter.cpp`의 `Attack`을 바꾸고 함수 세 개를 만든다.

```cpp
// MyCharacter.cpp
void AMyCharacter::Attack()
{
	ComboAttack();     // 1) 내 화면에서 바로 재생
	Server_Attack();   // 2) 서버에 알린다
}

void AMyCharacter::Server_Attack_Implementation()
{
	Multicast_Attack();
}

void AMyCharacter::Multicast_Attack_Implementation()
{
	if (IsLocallyControlled())
	{
		return;        // 입력한 컴퓨터는 1)에서 이미 재생했다
	}

	ComboAttack();
}

void AMyCharacter::ComboAttack()
{
	// Chapter 22의 Attack 내용 그대로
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
```

#### 코드 해석

- `Attack`은 Chapter 22의 입력 바인딩 그대로 입력한 컴퓨터에서 실행됩니다. 먼저 `ComboAttack`으로 자기 화면에서 바로 몽타주를 재생하고, 그다음 `Server_Attack`으로 서버에 알립니다.
- `Server_Attack_Implementation`은 서버에서 실행되며 `Multicast_Attack`을 부르기만 합니다. 서버에서 불렀으므로 서버와 모든 클라이언트에서 `Multicast_Attack_Implementation`이 실행됩니다.
- `IsLocallyControlled()`는 이 캐릭터를 **이 컴퓨터의 플레이어가** 조종하고 있으면 참입니다. 입력한 컴퓨터에서만 참이므로, 거기서는 이미 재생한 몽타주를 다시 시작하지 않고 돌아갑니다. 자세한 롤 구분은 Chapter 04에서 다룹니다.
- 콤보 상태(`bIsAttacking`, `bCanNextCombo`, `bIsComboInputOn`, `CurrentCombo`)는 복제하지 않습니다. 컴퓨터마다 자기 `ComboAttack`이 같은 입력을 같은 순서로 받으므로 거의 같은 상태가 됩니다. 서버도 같은 규칙으로 판단하므로, 조작된 클라이언트가 `Server_Attack`을 연달아 보내도 몽타주보다 빨리 공격할 수는 없습니다.
- 두 RPC 모두 `Reliable`입니다. 클릭 하나가 빠지면 어떤 창에서는 2타까지, 어떤 창에서는 1타에서 멈춰 동작이 어긋나기 때문입니다.

클라이언트가 공격할 때와 호스트가 공격할 때 각 컴퓨터에서 일어나는 일은 다음과 같습니다.

| 공격한 사람 | 컴퓨터 | `IsLocallyControlled` | 몽타주를 재생하는 곳 |
|---|---|---|---|
| 클라이언트 | 그 클라이언트 | 참 | `Attack`의 `ComboAttack`(바로). Multicast는 건너뛴다 |
| 클라이언트 | 서버 | 거짓 | `Multicast_Attack`(요청이 도착한 뒤) |
| 클라이언트 | 다른 클라이언트 | 거짓 | `Multicast_Attack` |
| 호스트 | 서버(호스트) | 참 | `Attack`의 `ComboAttack`(바로). `Server_Attack`은 그 자리에서 실행되고 Multicast는 건너뛴다 |
| 호스트 | 클라이언트 | 거짓 | `Multicast_Attack` |

어느 경우든 컴퓨터마다 정확히 한 번씩 재생됩니다.

4. 판정 함수 `AttackCheck` 맨 앞에 가드를 넣는다.

```cpp
// MyCharacter.cpp
void AMyCharacter::AttackCheck()
{
	if (!HasAuthority())
	{
		return;
	}

	// Chapter 23의 SweepSingleByChannel과 Chapter 24의 ApplyDamage는 그대로 둔다
}
```

#### 코드 해석

- 몽타주가 모든 컴퓨터에서 재생되므로 `AttackHitCheck` 노티파이도 모든 컴퓨터에서 지나가고, `OnAttackHitCheck`에 등록한 `AttackCheck`도 컴퓨터마다 불립니다.
- 가드가 없으면 컴퓨터마다 따로 스윕합니다. 컴퓨터마다 캐릭터 위치가 조금씩 달라서 어느 창에서는 맞고 어느 창에서는 빗나가는 결과가 나옵니다. 클라이언트가 부른 `ApplyDamage`로는 체력이 깎이지 않지만, 쓸모없는 스윕과 디버그 캡슐이 창마다 생겨 디버깅할 때 헷갈립니다.
- 가드가 있으면 서버의 몽타주에서만 스윕과 데미지가 일어나고, 줄어든 체력은 Chapter 02의 RepNotify로 모든 창에 전달됩니다.

| 함수 | 서버 | 소유 클라이언트 | 다른 클라이언트 |
|---|---|---|---|
| `Attack`(입력) | 호스트 캐릭터일 때만 | 실행 | - |
| `Server_Attack_Implementation` | 실행 | - | - |
| `Multicast_Attack_Implementation` | 실행 | 실행(바로 돌아감) | 실행 |
| `ComboAttack`(몽타주) | 실행 | 실행 | 실행 |
| `AttackCheck`(스윕, 데미지) | 실행 | 가드에서 돌아감 | 가드에서 돌아감 |

5. 빌드하고 클라이언트 창에서 서버 쪽 캐릭터 앞에 서서 빠르게 네 번 클릭한다.

클라이언트 창에서 클릭하자마자 칼을 휘두르고, 서버 창에서도 그 캐릭터가 같은 4타 콤보를 휘두르며, 맞은 캐릭터의 체력바가 두 창에서 함께 줄면 성공입니다. `AttackCheck`의 가드 아래에 `PLOG_S(Warning);`을 넣어 보면, 몽타주는 두 창에서 재생되는데 로그는 한 타마다 한 줄씩만 찍힙니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 한 번 클릭했는데 2타까지 휘두른다 | `Multicast_Attack_Implementation`의 `IsLocallyControlled` 검사가 빠졌습니다. 입력한 컴퓨터에서 `ComboAttack`이 두 번 불려, 두 번째 호출이 다음 공격 예약으로 처리됩니다 |
| 다른 창에서 공격 동작이 보이지 않는다 | `Server_Attack_Implementation`에서 `Multicast_Attack`을 부르는지, `Attack`에서 `Server_Attack`을 부르는지 확인합니다 |
| 공격 동작은 보이는데 체력이 줄지 않는다 | 가드 조건이 거꾸로(`if (HasAuthority()) return;`) 되어 있지 않은지 봅니다 |
| 화면 밖에 있는 캐릭터의 공격이 판정되지 않는다 | 캐릭터 블루프린트에서 메시 컴포넌트의 **비저빌리티 기반 애님 틱 옵션**이 화면에 보일 때만 갱신하는 값으로 바뀌지 않았는지 봅니다. 노티파이가 오려면 **Always Tick Pose** 이상이어야 합니다 |

### 03-7 지연 체감과 그 한계

PIE의 두 창은 한 컴퓨터 안에서 통신하므로 지연이 거의 0입니다. 그래서 지금까지는 모든 것이 바로 일어나는 것처럼 보였습니다. 실제 인터넷에서는 요청이 서버까지 가는 데 수십 ms, 결과가 돌아오는 데 또 수십 ms가 걸립니다. 요청이 서버에 갔다가 돌아오기까지 걸리는 시간을 **왕복 지연 시간**(RTT, Round Trip Time) 또는 **핑**(ping)이라고 부릅니다. 지연을 일부러 만들어서 클라이언트 창에서 무엇이 달라지는지 봅니다.

1. 툴바의 플레이 버튼 옆 메뉴에서 **고급 세팅**을 연다.
2. 위쪽 검색 칸에 `Emulation`을 입력한다.
3. 멀티플레이어 옵션의 **Enable Network Emulation**(네트워크 에뮬레이션 활성화)에 체크한다.
4. 프로필을 **Bad**로 고르거나, 지연 칸에 `100`~`150` 정도를 넣는다.
5. 플레이어 수 2, 리슨 서버로 실행하고 클라이언트 창에서 히트스캔, 발사체, 근접 공격을 차례로 해 본다.

![검색 칸에 Emulation을 넣어 찾은 네트워크 에뮬레이션 설정](./img/03-network-emulation-settings.png)

설정 화면을 찾기 어려우면 플레이 중에 클라이언트 창에서 `` ` `` 키로 콘솔을 열고 `NetEmulation.PktLag 150`을 입력해도 됩니다. 보내는 패킷을 150ms씩 늦춥니다. 시험이 끝나면 `NetEmulation.PktLag 0`으로 되돌리거나 체크를 끕니다. 켜 둔 채로 다른 장을 하면 버그가 아닌데 버그처럼 보입니다.

클라이언트 창에서 쏘았을 때 시간 순서는 다음과 같습니다. 한쪽 방향에 75ms가 걸린다고 하면 왕복은 150ms입니다.

```text
0ms     클라이언트: 클릭 → Server_RequestFire 보냄
75ms    서버: 요청 도착 → 라인 트레이스 → 체력 감소, Multicast_PlayFireFX 보냄
150ms   클라이언트: 체력 복제 도착(OnRep), 총성·불꽃 재생
```

| 클라이언트 창에서 한 일 | 지연을 걸었을 때 느껴지는 것 |
|---|---|
| 히트스캔으로 쏜다 | 클릭하고 한 박자 뒤에 총성, 불꽃, 체력 감소가 함께 온다 |
| 발사체로 쏜다 | 구체가 늦게 나타나고, 그사이 내가 앞으로 걸었다면 내 몸보다 뒤에서 나타난다 |
| 근접 공격을 한다 | 칼은 바로 휘두른다. 맞은 상대의 체력은 한 박자 늦게 준다 |
| 움직이는 상대를 히트스캔으로 쏜다 | 내 화면에서는 정확히 겨눴는데 빗나갈 때가 있다 |

마지막 줄이 가장 큰 문제입니다. 내 화면의 상대는 서버가 조금 전에 보낸 위치입니다. 내 요청이 서버에 도착할 때쯤 상대는 그만큼 더 움직여 있으므로, 서버의 라인 트레이스는 상대가 **지금 있는 곳**을 기준으로 빗나갑니다. 이 장의 방식은 판정을 전부 서버에 맡기고 클라이언트는 결과만 기다리는 구조라서 생기는 일입니다.

상용 게임은 이를 두 가지 기술로 줄입니다.

| 기술 | 하는 일 | 이 과정에서 |
|---|---|---|
| **클라이언트 예측**(Client-side Prediction) | 서버 답을 기다리지 않고 내 화면에서 결과를 먼저 보여 준 뒤, 서버 답이 오면 맞춘다 | 캐릭터 무브먼트가 이동에 이미 쓰고 있다(Chapter 05). 이 장은 근접 공격 몽타주만 먼저 재생했다 |
| **지연 보상**(Lag Compensation) | 서버가 요청이 출발한 시각만큼 상대 위치를 되돌려 놓고 판정한다 | 다루지 않는다 |

이 장에서 한 "내 몽타주만 먼저 재생"은 보이는 것만 먼저 보여 주는 가장 가벼운 예측입니다. 판정은 여전히 서버 답을 기다리므로 한계도 분명합니다.

- 판정 결과(체력 감소, 명중 불꽃)는 언제나 왕복 지연만큼 늦게 보입니다.
- 빠르게 움직이는 상대는 히트스캔으로 맞히기 어렵습니다.
- 콤보 예약 시간 끝에 아슬아슬하게 클릭하면, 내 화면에서는 2타로 넘어갔는데 지연이 흔들려 늦게 도착한 서버에서는 예약 시간이 지나 1타에서 끝날 수 있습니다. 이때 데미지는 서버 기준이므로 내 화면의 2타는 맞혀도 체력이 줄지 않습니다.

친구끼리 하는 협동 게임이나 지연이 작은 랜 환경이라면 이 정도로 충분합니다. 지연에 민감한 경쟁 슈팅 게임은 판정까지 예측하고 지연 보상을 넣어야 하며, 이 과정의 범위를 넘습니다.

### 03-8 한쪽 창에만 보일 때 확인 순서

한쪽 창에만 보이는 것이 있으면 아래 순서로 찾습니다. 먼저 **어느 창에서** 했을 때 **어느 창에** 안 보이는지 적어 두면 원인이 좁혀집니다.

| 증상 | 먼저 볼 곳 |
|---|---|
| 클라이언트가 쏴도 `fire on Server` 로그가 없다 | `Fire`가 `Server_RequestFire()`를 부르는가. 부르는 액터가 그 클라이언트 소유인가(Chapter 01) |
| 호스트 창에서는 되는데 클라이언트 창에서만 안 된다 | 서버에서 해야 할 일을 입력한 컴퓨터에서 직접 하고 있지 않은가. Server RPC를 거치는지 본다 |
| 발사체가 서버 창에만 보인다 | 발사체 생성자의 `bReplicates`, `BP_MyProjectile`의 **Replicates** |
| 발사체가 클라이언트 창에서 엉뚱한 길로 가거나 늦게 사라진다 | `SetReplicateMovement(true)` |
| 소리와 이펙트가 한 창에만 있다 | 재생 코드가 Multicast 안에 있는가. Multicast를 서버에서 실행되는 함수에서 부르는가 |
| 멀리 있는 플레이어의 총성이 들리지 않는다 | Multicast는 그 캐릭터가 보일 만큼 가까운(관련 있는) 클라이언트에만 갑니다. 아주 먼 거리라면 정상입니다 |
| 체력이 한쪽 창에서만 줄어든다 | Chapter 02의 `GetLifetimeReplicatedProps`, `DOREPLIFETIME`, `OnRep_CurrentHealth` |
| 맞은 반응이 서버 창에서만 보인다 | `OnTakeAnyDamage`는 서버에서만 방송된다. Chapter 02의 방법을 쓴다 |
| 한 번 클릭했는데 2타까지 나간다 | `Multicast_Attack_Implementation`의 `IsLocallyControlled` 검사 |

### 03-9 따라하기 — 발사·공격 동기화

1. 플레이어 수 2, 리슨 서버로 실행해 클라이언트 창과 서버 창에서 각각 히트스캔, 발사체, 근접 공격을 해 보고 03-1의 두 표와 같은 증상을 확인한다.
2. `MyCharacter.h`에 `Server_RequestFire`, `CanFire`, `FireInterval`, `LastFireTime`을 추가한다.
3. Chapter 29의 `Fire` 내용(발사음, `bUseHitscan` 분기)을 `Server_RequestFire_Implementation`으로 옮기고 `CanFire` 검사와 `PLOG`를 넣는다. `Fire`에는 `Server_RequestFire()` 한 줄만 남긴다.
4. 클라이언트 창에서 히트스캔으로 쏴서 출력 로그에 `fire on Server`가 찍히고 두 창의 체력바가 함께 주는지 확인한다.
5. `BP_ThirdPersonCharacter`에 서버에서 실행되는 커스텀 이벤트 `Server_SelfDamage`를 만들어 `H` 키의 `Apply Damage`를 그 뒤로 옮기고, 클라이언트 창에서 `H`가 다시 동작하는지 확인한다.
6. `AMyProjectile` 생성자에 `bReplicates = true;`와 `SetReplicateMovement(true);`를 넣고, `OnHit` 맨 앞에 `HasAuthority` 가드를 넣는다.
7. **Use Hitscan**을 끄고 클라이언트 창에서 쏴서 구체가 두 창에서 같은 길로 날아가는지 확인한다.
8. `Multicast_PlayFireFX`를 만들고 발사음, 명중음, 불꽃을 그 안으로 모은다. `FireHitscan` 끝과 `FireProjectile`의 스폰 다음 줄에서 부른다.
9. 어느 창에서 쏘든 두 창에서 총성과 불꽃이 나는지 확인한다.
10. Chapter 22의 `Attack` 내용을 `ComboAttack`으로 옮기고, `Attack`이 `ComboAttack`과 `Server_Attack`을 차례로 부르게 한다.
11. `Server_Attack_Implementation`에서 `Multicast_Attack`을 부르고, `Multicast_Attack_Implementation`은 `IsLocallyControlled()`이면 돌아가고 아니면 `ComboAttack`을 부르게 한다.
12. `AttackCheck` 맨 앞에 `HasAuthority` 가드를 넣는다.
13. 클라이언트 창에서 4타 콤보를 해서 서버 창에서도 같은 콤보가 보이고, 한 번 클릭에 한 타만 나가며, 체력바가 두 창에서 함께 주는지 확인한다.
14. `FireInterval`을 `1.0`으로 바꾸고 클라이언트 창에서 연타해도 1초에 한 발만 나가는지 확인한 뒤 `0.2`로 되돌린다.
15. 네트워크 에뮬레이션으로 지연을 150ms쯤 걸고 03-7의 표처럼 느껴지는지 확인한 뒤 끈다.

![클라이언트가 호스트를 쏜 두 번째 발사체: 1 서버 창의 발사체, 2 클라이언트 창의 같은 발사체, 3 첫 발에 맞아 줄어든 호스트 체력바](./img/03-projectile-two-windows.png)

공격과 발사가 어느 컴퓨터에서 실행되는지를 `HasAuthority`와 `IsLocallyControlled`로 나눴습니다. Chapter 04에서는 이 구분의 바탕인 네트워크 롤을 로그로 직접 확인하고, 게임 규칙을 어느 클래스에 둘지 정합니다.

## 연습문제

### 1. 한 번 눌렀는데 두 번 휘두르는 칼

`Multicast_Attack_Implementation`에서 `IsLocallyControlled` 검사를 지웠습니다. PIE(지연 거의 0)에서 클라이언트 창에서 한 번만 클릭하면, 클라이언트 창과 서버 창에서 그 캐릭터는 각각 몇 타까지 휘두를까요? 결과와 이유를 쓰세요.

<details>
<summary>정답</summary>

클라이언트 창에서는 2타까지, 서버 창에서는 1타만 휘두릅니다. 클라이언트에서는 `Attack`의 `ComboAttack`으로 1타가 시작된 직후 Multicast가 도착해 `ComboAttack`이 한 번 더 불립니다. 이때는 `bIsAttacking`과 `bCanNextCombo`가 참이라 다음 공격 예약으로 처리되어 2타로 넘어갑니다. 서버의 캐릭터는 조종하는 플레이어가 그 컴퓨터에 없으므로 Multicast로 한 번만 재생합니다. 판정은 서버에서만 하므로 클라이언트 창의 2타는 맞혀도 체력이 줄지 않습니다.

</details>

### 2. 복제를 켜지 않은 발사체

`AMyProjectile` 생성자에서 `bReplicates = true;`를 빠뜨렸습니다. (가) 서버 창에서 쏠 때와 (나) 클라이언트 창에서 쏠 때, 구체는 각각 어느 창에 보이고 맞은 캐릭터의 체력은 줄어드는지 쓰세요.

<details>
<summary>정답</summary>

두 경우 모두 구체는 서버 창에만 보입니다. 발사체는 언제나 서버의 `FireProjectile`에서 스폰되는데 복제되지 않으니 클라이언트에는 만들어지지 않습니다. 체력은 두 경우 모두 두 창에서 함께 줄어듭니다. 서버의 구체가 `ApplyDamage`를 부르고, 체력은 Chapter 02의 복제로 전달되기 때문입니다. 그래서 클라이언트 플레이어는 보이지 않는 무언가에 맞는 것처럼 느낍니다.

</details>

### 3. 총성을 빨리 들으려다

총성이 늦게 들리는 것이 싫어서 `Fire`의 `Server_RequestFire()` 앞에 `Multicast_PlayFireFX(false, FVector::ZeroVector, FVector::ZeroVector);`를 넣었습니다. 히트스캔 상태로 클라이언트 창에서 한 번 쏘면, 총성은 클라이언트 창과 서버 창에서 각각 몇 번 들릴까요? 결과와 이유를 쓰고, 03-6의 방법으로 고치는 방향을 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

클라이언트 창에서 두 번, 서버 창에서 한 번 들립니다. 클라이언트에서 부른 Multicast는 다른 컴퓨터로 퍼지지 않고 그 클라이언트에서만 한 번 실행됩니다. 그 뒤 서버의 `FireHitscan`이 부른 Multicast가 서버와 모든 클라이언트에서 실행되어 클라이언트는 한 번 더 듣습니다. 고치려면 근접 공격처럼 `Fire`에서는 Multicast가 아닌 일반 재생으로 총성만 바로 내고, `Multicast_PlayFireFX_Implementation`에서는 `IsLocallyControlled()`일 때 총성을 건너뜁니다.

</details>

### 4. 클라이언트로 옮긴 발사 간격 검사

`CanFire` 검사를 `Server_RequestFire_Implementation`에서 빼고 `Fire`의 맨 앞으로 옮겼습니다. 정상적인 플레이어에게는 달라지는 것이 있을까요? 무엇이 문제인지 쓰세요.

<details>
<summary>정답</summary>

정상적인 플레이어도 달라집니다. `LastFireTime`을 바꾸는 줄은 그대로 `Server_RequestFire_Implementation`에 남아 서버의 캐릭터에서만 바뀝니다. 클라이언트에 있는 내 캐릭터의 `LastFireTime`은 처음 값 `-100`에 머물러 `CanFire`가 늘 참이고, 서버도 더 이상 검사하지 않습니다. 그래서 클라이언트 쪽 플레이어는 버튼을 빨리 누르는 만큼 0.2초 간격을 넘어 쏩니다. 호스트는 `Fire`와 `_Implementation`이 같은 캐릭터에서 실행되어 간격이 지켜지므로, 호스트와 클라이언트의 연사 속도가 달라집니다.

`LastFireTime`을 바꾸는 줄까지 `Fire`로 함께 옮기면 정상 플레이어는 간격이 지켜지지만, 조작된 클라이언트가 남습니다. 클라이언트의 검사는 프로그램을 고치면 건너뛸 수 있고, 서버는 받은 요청을 검사 없이 모두 쏘므로 초당 수백 발이 나갑니다. 쏠 수 있는지는 서버가 확인해야 합니다. 클라이언트에도 검사를 두는 것은 쓸데없는 요청을 줄이는 용도일 뿐이고 서버 검사를 대신하지 못합니다.

</details>

### 5. 겨눴는데 빗나가는 총알

네트워크 에뮬레이션으로 지연을 150ms 걸었습니다. 클라이언트 창에서 옆으로 달리는 상대의 몸 한가운데를 겨눠 히트스캔으로 쐈는데, 서버 창의 디버그 선은 상대의 뒤쪽 허공을 지나갔습니다. 이유를 쓰고, 상용 게임이 이 문제를 줄이려고 서버에서 쓰는 기술의 이름을 쓰세요.

<details>
<summary>정답</summary>

클라이언트 화면의 상대는 서버가 조금 전에 보낸 위치이고, 내 요청이 서버에 도착하는 동안 상대는 더 앞으로 달려갔습니다. 서버는 요청이 도착한 순간의 위치로 라인 트레이스를 하므로 선이 상대가 지나간 뒤쪽을 지납니다. 서버가 요청이 출발한 시각만큼 상대 위치를 되돌려 판정하는 **지연 보상**(Lag Compensation)으로 줄입니다. 이 과정의 방식은 판정을 모두 서버에 맡기고 지연 보상을 하지 않으므로 이 한계가 남습니다.

</details>

---

[<< 이전 문서](./02-health-replication.md) / [다음 문서 >>](./04-network-roles.md)

[상위 문서로 돌아가기](./README.md)
