# Chapter 05 캐릭터·이동 리플리케이션

> 이 장은 Chapter 04를 마친 뒤 합니다. Chapter 01에서 캐릭터에 만든 `GetLifetimeReplicatedProps`, Chapter 03의 `CanFire` 간격 검사, Chapter 04의 롤 로그를 쓰고, 입력은 언리얼 엔진 과정 Chapter 19의 Enhanced Input(`IA_`, `IMC_Default`) 방식으로 추가합니다.

## 학습 목표

- 캐릭터 무브먼트가 이동을 예측, 보정, 보간으로 동기화하는 흐름을 그림으로 설명할 수 있다.
- 네트워크 에뮬레이션으로 지연을 주고, 클라이언트에서만 이동 값을 바꿨을 때 생기는 보정 떨림을 재현할 수 있다.
- 달리기 상태를 Server RPC와 복제 변수(OnRep)로 모든 컴퓨터에 맞출 수 있다.
- 위치를 `SetActorLocation`으로 직접 바꾸면 안 되는 이유를 설명할 수 있다.
- 대시처럼 위치를 크게 바꾸는 이동을 서버에서 실행하고 간격을 서버에서 검사할 수 있다.

## 본문

### 05-1 이동은 이미 복제되고 있다

Chapter 01에서 플레이어 수 2로 실행했을 때, 우리가 아무 코드도 쓰지 않았는데 템플릿 캐릭터의 걷기와 점프는 처음부터 두 창에 모두 보였습니다. 체력과 발사는 Chapter 02, 04에서 하나하나 고쳐야 했던 것과 다릅니다. 캐릭터에 붙어 있는 **캐릭터 무브먼트**(Character Movement) 컴포넌트가 이동 동기화를 이미 하고 있기 때문입니다.

이동을 Chapter 03의 발사처럼 처리한다고 생각해 봅니다. `W`를 누르면 서버에 "앞으로 가고 싶다"는 Server RPC를 보내고, 서버가 움직인 위치가 복제되어 돌아온 뒤에야 내 화면의 캐릭터가 움직입니다. 발사는 0.1초 늦어도 크게 거슬리지 않지만, 이동이 0.1초 늦으면 키를 누를 때마다 캐릭터가 굼뜨게 따라와서 게임을 할 수 없습니다.

캐릭터 무브먼트는 이 문제를 세 가지 방법으로 나눠 풉니다.

| 방법 | 영문 | 실행되는 곳 (Chapter 04의 롤) | 하는 일 |
|---|---|---|---|
| **예측** | Client Prediction | 소유 클라이언트 (오토노머스 프록시) | 서버의 답을 기다리지 않고 먼저 움직인다. 움직인 입력과 결과를 기록해 두고 서버에 보낸다 |
| **보정** | Server Correction | 서버 (오소리티) | 받은 입력으로 직접 움직여 보고, 클라이언트의 결과와 차이가 크면 올바른 위치를 돌려보낸다 |
| **보간** | Smoothing | 다른 클라이언트 (시뮬레이티드 프록시) | 띄엄띄엄 도착하는 위치 사이를 부드럽게 이어 그린다 |

한 번의 이동이 컴퓨터 세 대를 지나는 흐름을 글로 그리면 다음과 같습니다.

```text
[소유 클라이언트]                     [서버]                              [다른 클라이언트]
W 입력
 → 먼저 움직인다 (예측)
 → 이번 이동을 기록해 둔다
 → 입력·시간·결과 위치를 보낸다 ───→ 같은 입력으로 직접 움직인다
                                      결과 위치를 비교한다
                                      ├ 거의 같다 → "맞다"고만 답한다
                                      └ 다르다   → 올바른 위치를 보낸다 (보정)
 ← 보정을 받으면 그 위치로 되돌리고,
   그 뒤에 기록해 둔 이동을 다시 실행한다
                                      위치·속도를 복제한다 ──────────────→ 받은 위치 사이를 이어 그린다 (보간)
```

#### 흐름 해석

- 소유 클라이언트는 서버의 답과 상관없이 매 프레임 먼저 움직입니다. 그래서 내 캐릭터는 지연이 있어도 즉시 반응합니다.
- 이동을 기록해 두는 이유는 보정을 받았을 때 쓰기 위해서입니다. 서버의 답은 조금 과거의 위치이므로, 그 위치로 돌아간 뒤 아직 확인받지 못한 이동을 다시 실행해야 지금 위치가 됩니다. 이 기록을 **세이브드 무브**(Saved Move)라고 부르며 05-8에서 다시 나옵니다.
- 서버는 클라이언트가 보낸 결과 위치를 그대로 믿지 않고 직접 계산합니다. 조작된 클라이언트가 "나는 벽 너머에 있다"고 보내도 서버의 계산이 이깁니다. Chapter 02에서 "체력은 서버가 소유한다"고 한 것과 같은 원칙입니다.
- 다른 클라이언트는 입력을 모르므로 예측할 수 없습니다. 서버가 보내 주는 위치만 받아서 부드럽게 따라 그리므로, 내 화면의 상대는 실제보다 조금 늦게 보입니다.

평소에는 클라이언트와 서버가 **같은 입력과 같은 설정**으로 계산하므로 결과가 같고 보정은 일어나지 않습니다. 반대로 말하면, 이동에 영향을 주는 값이 두 컴퓨터에서 다르면 보정이 계속 일어납니다. 05-3에서 그 상황을 일부러 만듭니다.

### 05-2 지연을 주고 두 창 보기

에디터에서 띄운 두 창은 같은 컴퓨터 안에서 통신하므로 지연이 거의 0입니다. 그래서 05-1의 예측과 보정이 일어나도 눈으로는 잘 보이지 않고, 실제 인터넷에서는 바로 드러날 버그가 에디터에서는 숨어 버립니다. 실제 네트워크처럼 일부러 늦게 보내 주는 기능이 **네트워크 에뮬레이션**(Network Emulation)입니다. 이 장의 실험은 모두 지연을 켠 상태에서 합니다.

**에디터 설정으로 켜기**

1. 메뉴 바에서 **편집 → 에디터 개인설정**을 연다.
2. 왼쪽 목록에서 **레벨 에디터 → 플레이**를 고른다.
3. 위쪽 검색 칸에 `Emulation`을 입력한다.
4. **네트워크 에뮬레이션 활성화**(Enable Network Emulation)를 체크한다.
5. **에뮬레이션 타깃**(Emulation Target)을 **Everyone**으로 둔다.
6. **네트워크 에뮬레이션 프로파일**(Network Emulation Profile)을 **Custom**으로 바꾸고, 들어오는 트래픽과 나가는 트래픽의 **최소 지연시간**(Min Latency)과 **최대 지연시간**(Max Latency)을 모두 `100`으로 넣는다. **패킷 손실 퍼센티지**(Packet Loss)는 `0`으로 둔다.

![에뮬레이션 타깃 Everyone, 프로파일 Custom, 지연 100으로 맞춘 설정](./img/05-network-emulation-settings.png)

| 칸 | 넣는 값 | 뜻 |
|---|---|---|
| 에뮬레이션 타깃 | Everyone | 서버와 클라이언트 양쪽에 지연을 준다 |
| 최소·최대 지연시간 | `100` | 패킷을 보내거나 받을 때마다 100밀리초(0.1초)씩 늦춘다. 두 값을 다르게 하면 지연이 들쭉날쭉해진다 |
| 패킷 손실 퍼센티지 | `0` | 일부 패킷을 일부러 버리는 비율. 처음에는 0으로 두어 지연의 효과만 본다 |

지연이 작아서 차이가 잘 안 보이면 값을 `200`까지 올립니다. 이 설정은 에디터 개인설정이라 프로젝트를 다시 열어도 남아 있으므로, 멀티플레이가 아닌 다른 실습을 할 때는 체크를 끕니다.

**콘솔 명령으로 켜기**

메뉴를 찾기 어렵다면 플레이 중에 콘솔 명령으로도 지연을 줄 수 있습니다. 언리얼 엔진 과정 Chapter 08에서 `stat fps`를 입력했던 콘솔 입력 칸을 씁니다.

1. 플레이어 수 2, 리슨 서버로 실행한다.
2. **클라이언트 창**을 클릭하고 `` ` `` 키(숫자 1 왼쪽)를 눌러 콘솔 입력 칸을 연다.
3. `NetEmulation.PktLag 200`을 입력하고 `Enter`를 누른다. 이 창이 보내는 패킷이 0.2초씩 늦어진다.
4. 끌 때는 `NetEmulation.PktLag 0`을 입력한다.

**보정을 눈으로 보기**

보정이 일어났는지 화면에 표시해 주는 디버그 명령도 있습니다. 클라이언트 창의 콘솔에 `p.NetShowCorrections 1`을 입력하면, 서버가 보정을 보낼 때마다 그 자리에 캡슐 모양 선 두 개가 잠깐 그려집니다. 하나는 클라이언트가 있다고 생각한 위치, 다른 하나는 서버가 정한 위치입니다. 끌 때는 `p.NetShowCorrections 0`입니다.

**지연을 켠 채로 확인하기**

1. 지연을 켜고 플레이어 수 2, 리슨 서버로 실행한다.
2. 클라이언트 창에서 `W`로 걷고 점프한다.
3. 호스트 창에서 그 캐릭터를 본다.

| 본 창 | 본 캐릭터 | 보이는 것 | 이유 |
|---|---|---|---|
| 클라이언트 창 | 내 캐릭터 | 지연이 있어도 누르는 즉시 움직인다. 보정 캡슐이 거의 나오지 않는다 | 예측. 서버도 같은 결과를 내므로 보정할 일이 없다 |
| 호스트 창 | 클라이언트의 캐릭터 | 조금 늦게, 그러나 부드럽게 따라 움직인다 | 서버는 입력이 도착해야 움직일 수 있다 |
| 클라이언트 창 | 호스트의 캐릭터 | 조금 늦게 부드럽게 움직인다 | 보간 |

지연이 0.2초인데도 클라이언트 창의 내 캐릭터가 바로 반응하고 보정 캡슐이 거의 나오지 않으면 성공입니다. 이것이 템플릿이 이미 해 주고 있던 일입니다. 이제 이 균형을 일부러 깨 봅니다.

### 05-3 클라이언트에서만 속도를 바꾸면

왼쪽 `Shift`를 누르는 동안 빨리 달리는 기능을 넣습니다. 가장 먼저 떠오르는 방법은 키를 누르면 캐릭터 무브먼트의 `MaxWalkSpeed`(언리얼 엔진 과정 Chapter 19의 걷는 최대 속도)를 올리고, 떼면 되돌리는 것입니다. 혼자 하는 게임이라면 이것으로 끝입니다. 멀티플레이에서는 어떻게 되는지 보려고 일부러 이 방법으로 먼저 만듭니다.

입력은 언리얼 엔진 과정 Chapter 22의 `IA_Attack`, Chapter 28의 `IA_Fire`와 같은 순서로 추가합니다.

1. 콘텐츠 브라우저에서 `콘텐츠/Input/Actions` 폴더를 연다.
2. 빈 곳을 우클릭하고 **입력 → 입력 액션**을 골라 이름을 `IA_Sprint`로 짓는다. 값 타입은 `Digital (bool)` 그대로 둔다.
3. `IMC_Default`를 열어 **매핑** 옆의 **+**를 누르고, 새 칸에 `IA_Sprint`를 고른 뒤 키를 **왼쪽 Shift**로 정하고 저장한다.
4. 캐릭터 헤더에 액션 변수, 함수 두 개, 속도 값 두 개를 추가한다.

```cpp
// MyCharacter.h
private:
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Input, meta = (AllowPrivateAccess = "true"))
	UInputAction* SprintAction;

	void StartSprint();
	void StopSprint();

	UPROPERTY(EditAnywhere, Category = Movement)
	float WalkSpeed = 500.0f;

	UPROPERTY(EditAnywhere, Category = Movement)
	float SprintSpeed = 900.0f;
```

5. `SetupPlayerInputComponent`의 다른 `BindAction` 아래에 두 줄을 추가한다.

```cpp
// MyCharacter.cpp — SetupPlayerInputComponent 안
EnhancedInputComponent->BindAction(SprintAction, ETriggerEvent::Started, this, &AMyCharacter::StartSprint);
EnhancedInputComponent->BindAction(SprintAction, ETriggerEvent::Completed, this, &AMyCharacter::StopSprint);
```

6. 두 함수를 만든다. 어느 컴퓨터에서 실행되었는지 보려고 Chapter 04처럼 롤을 로그에 찍는다.

```cpp
// MyCharacter.cpp
void AMyCharacter::StartSprint()
{
	GetCharacterMovement()->MaxWalkSpeed = SprintSpeed;
	PLOG(Warning, TEXT("%s Role=%s MaxWalkSpeed=%.0f"),
		*GetName(), *UEnum::GetValueAsString(GetLocalRole()), GetCharacterMovement()->MaxWalkSpeed);
}

void AMyCharacter::StopSprint()
{
	GetCharacterMovement()->MaxWalkSpeed = WalkSpeed;
}
```

7. 빌드하고 `BP_ThirdPersonCharacter`의 디테일 패널에서 **Sprint Action**에 `IA_Sprint`를 지정한다.

#### 코드 해석

- `Started`에 `StartSprint`, `Completed`에 `StopSprint`를 연결해 누르고 있는 동안만 달립니다. 언리얼 엔진 과정 Chapter 19의 `Jump`·`StopJumping`과 같은 짝입니다.
- `WalkSpeed`를 `500`으로 둔 것은 Chapter 19의 생성자에서 `MaxWalkSpeed = 500.0f`로 정해 두었기 때문입니다. 두 값이 다르면 달리기를 한 번 하고 나면 걷는 속도가 바뀌어 버립니다.
- `%.0f`는 실수를 소수점 없이 찍으라는 뜻입니다.
- 입력 함수는 **그 키를 누른 컴퓨터에서만** 실행됩니다. 클라이언트가 누르면 클라이언트 컴퓨터의 캐릭터 복사본에서만 `MaxWalkSpeed`가 바뀌고, 서버의 원본은 그대로입니다.

**두 창에서 확인하기**

1. 05-2의 지연을 켜고 플레이어 수 2, 리슨 서버로 실행한다.
2. 클라이언트 창의 콘솔에 `p.NetShowCorrections 1`을 입력한다.
3. 클라이언트 창에서 `W`와 `Shift`를 함께 누르고 달린다. 캡슐은 내 캐릭터 자리에 그려지므로 1인칭 카메라로 앞으로 달리면 카메라 뒤에 있어 잘 보이지 않는다. 캡슐을 보려면 `S`와 `Shift`로 뒤로 달린다.
4. 출력 로그를 본다.
5. 호스트 창에서 `W`와 `Shift`를 함께 누르고 달린다.

| 누른 창 | 그 창에서 보이는 것 | 다른 창에서 보이는 것 |
|---|---|---|
| 클라이언트 | 내 캐릭터가 앞으로 튀어 나갔다가 뒤로 끌려오기를 반복하며 덜컹거린다. 보정 캡슐이 계속 그려진다 | 호스트 창의 그 캐릭터는 평소 걷는 속도로 걷는다 |
| 호스트 | 잘 달린다 | 클라이언트 창에서도 호스트 캐릭터가 빨리 달리는 것으로 보인다 |

로그에는 `Role=ROLE_AutonomousProxy MaxWalkSpeed=900`이 한 줄만 찍히고, `ROLE_Authority` 줄은 찍히지 않습니다. 서버의 그 캐릭터는 속도가 바뀐 적이 없다는 뜻입니다.

![클라이언트 창에서 달릴 때 p.NetShowCorrections 캡슐이 그려진 화면: 1 클라이언트가 예측한 위치의 캡슐, 2 서버가 보정한 위치의 캡슐](./img/05-sprint-corrections.png)

무슨 일이 일어났는지 05-1의 흐름에 대 보면 다음과 같습니다.

```text
클라이언트: MaxWalkSpeed 900으로 예측 → 앞으로 9m/s
         → 입력·결과 위치 전송 ───→ 서버: MaxWalkSpeed 500으로 계산 → 5m/s만큼만 감
                                         위치가 다르다 → 보정 전송
클라이언트: ←──────────────────────── 뒤로 끌려옴 → 다시 900으로 예측 → 또 보정 ...
```

클라이언트는 최대 속도 `900`으로 예측해 앞서 나가고, 서버에 있는 같은 캐릭터의 최대 속도는 여전히 `500`입니다. 같은 입력인데 설정이 다르니 결과가 다르고, 서버는 매번 "네 위치는 틀렸다"며 보정을 보냅니다. 이 떨림을 **보정 떨림**(Correction Jitter, 러버밴딩이라고도 함)이라고 부릅니다.

호스트가 달릴 때 멀쩡한 이유도 같은 표로 설명됩니다. 호스트의 캐릭터는 서버 컴퓨터에 있는 원본이므로 바뀐 속도가 곧 서버의 속도이고, 위치가 복제되어 클라이언트 창에도 빠르게 보입니다. 그래서 **호스트 창에서만 시험하면 이 버그를 놓칩니다.** 멀티플레이 기능은 반드시 클라이언트 창에서 직접 조작해 봅니다.

### 05-4 달리기 상태를 서버에 알리기

05-3의 원인은 "서버가 달리는 중인 줄 모른다"는 것이었습니다. 고치는 방법은 Chapter 03의 발사와 같습니다. 클라이언트가 Server RPC로 "달리기 시작했다"고 알리고, 서버도 같은 속도를 씁니다. 다만 발사와 달리 내 캐릭터의 속도는 서버의 답을 기다리지 않고 **내 컴퓨터에서도 바로** 바꿉니다. 05-1의 예측처럼 누르는 즉시 빨라져야 하기 때문입니다.

다른 클라이언트도 이 캐릭터가 달리는 중인지 알아야 달리기 애니메이션 같은 것을 보여 줄 수 있습니다. 그래서 달리기 상태를 Chapter 02의 체력처럼 **복제 변수**로 두고, 값이 도착하면 `OnRep` 함수에서 속도를 맞춥니다.

전체 흐름은 다음과 같습니다.

```text
클라이언트 Shift → StartSprint: bIsSprinting = true, 내 속도 900 (바로 빨라짐)
                 → Server_SetSprinting(true) ───→ 서버: bIsSprinting = true, 속도 900
                                                   → 복제 ───→ 다른 클라이언트: OnRep_IsSprinting → 속도 900
```

1. 캐릭터 헤더에 Server RPC, OnRep 함수, 속도를 적용하는 함수, 복제 변수를 추가한다. 05-3의 `SprintAction`, `StartSprint`, `StopSprint`, `WalkSpeed`, `SprintSpeed`는 그대로 둔다.

```cpp
// MyCharacter.h
private:
	UFUNCTION(Server, Reliable)
	void Server_SetSprinting(bool bNewSprinting);

	UFUNCTION()
	void OnRep_IsSprinting();

	void ApplySprintSpeed();

	UPROPERTY(ReplicatedUsing = OnRep_IsSprinting)
	bool bIsSprinting = false;
```

2. 05-3의 `StartSprint`, `StopSprint`를 고치고 나머지 함수를 만든다.

```cpp
// MyCharacter.cpp
void AMyCharacter::StartSprint()
{
	bIsSprinting = true;
	ApplySprintSpeed();
	Server_SetSprinting(true);
}

void AMyCharacter::StopSprint()
{
	bIsSprinting = false;
	ApplySprintSpeed();
	Server_SetSprinting(false);
}

void AMyCharacter::Server_SetSprinting_Implementation(bool bNewSprinting)
{
	bIsSprinting = bNewSprinting;
	ApplySprintSpeed();
}

void AMyCharacter::OnRep_IsSprinting()
{
	ApplySprintSpeed();
}

void AMyCharacter::ApplySprintSpeed()
{
	GetCharacterMovement()->MaxWalkSpeed = bIsSprinting ? SprintSpeed : WalkSpeed;
	PLOG(Warning, TEXT("%s Role=%s MaxWalkSpeed=%.0f"),
		*GetName(), *UEnum::GetValueAsString(GetLocalRole()), GetCharacterMovement()->MaxWalkSpeed);
}
```

3. Chapter 01에서 만든 `GetLifetimeReplicatedProps`에 한 줄을 추가한다.

```cpp
// MyCharacter.cpp — GetLifetimeReplicatedProps 안
DOREPLIFETIME_CONDITION(AMyCharacter, bIsSprinting, COND_SkipOwner);
```

#### 코드 해석

- `StartSprint`는 입력을 받은 컴퓨터에서 먼저 `bIsSprinting`과 속도를 바꾸고, 바로 서버에 알립니다. 서버의 답을 기다리지 않으므로 누르는 즉시 빨라집니다. 05-3의 로그 줄은 `ApplySprintSpeed`로 옮겼으므로 지웁니다.
- `Server_SetSprinting_Implementation`은 서버에 있는 같은 캐릭터에 같은 속도를 적용합니다. 이제 클라이언트의 예측과 서버의 계산이 같은 `MaxWalkSpeed`를 씁니다. Chapter 03에서 본 대로 헤더에는 `Server_SetSprinting`만 선언하고 `_Implementation`은 선언하지 않습니다.
- 서버에서도 `ApplySprintSpeed`를 직접 부르는 이유는 C++의 `OnRep` 함수가 **서버에서는 불리지 않기** 때문입니다. Chapter 02의 `OnRep_CurrentHealth`와 같습니다. `OnRep`만 믿고 이 줄을 빼면 서버의 속도가 그대로라 05-3의 떨림이 다시 생깁니다.
- `ApplySprintSpeed`는 `bIsSprinting` 하나만 보고 속도를 정합니다. 속도를 바꾸는 곳을 이 함수 하나로 모았으므로, 입력·RPC·OnRep 세 곳 어디서 불러도 같은 결과가 나옵니다.
- `조건 ? 값1 : 값2`는 조건이 참이면 앞의 값을, 거짓이면 뒤의 값을 고르는 C++의 삼항 연산자입니다.
- `DOREPLIFETIME_CONDITION`의 `COND_SkipOwner`는 "이 캐릭터의 소유 클라이언트에게는 보내지 않는다"는 조건입니다. 소유 클라이언트는 `StartSprint`에서 이미 값을 바꿨으므로 받을 필요가 없습니다. 이 조건이 없으면 `Shift`를 빠르게 눌렀다 뗐을 때, 뗀 뒤에 예전 값(`true`)이 늦게 도착해 잠깐 다시 빨라지는 일이 생길 수 있습니다.

함수마다 어느 컴퓨터에서 실행되는지 정리하면 다음과 같습니다. 클라이언트가 `Shift`를 눌렀을 때입니다.

| 함수 | 서버 (호스트 창) | 소유 클라이언트 (누른 창) | 다른 클라이언트 |
|---|---|---|---|
| `StartSprint`, `StopSprint` | 실행 안 됨 | 실행 | 실행 안 됨 |
| `Server_SetSprinting_Implementation` | 실행 | 실행 안 됨 | 실행 안 됨 |
| `OnRep_IsSprinting` | 실행 안 됨 (C++ OnRep은 서버에서 안 불림) | 실행 안 됨 (`COND_SkipOwner`) | 실행 |
| `ApplySprintSpeed` | RPC에서 실행 | 입력에서 실행 | OnRep에서 실행 |

호스트가 자기 캐릭터로 `Shift`를 누르면 `StartSprint`가 서버에서 실행되고, `Server_SetSprinting`은 네트워크를 거치지 않고 그 자리에서 `_Implementation`이 실행됩니다. 호스트와 클라이언트가 같은 코드 경로를 씁니다.

**두 창에서 확인하기**

1. 빌드하고 05-2의 지연을 켠 채 플레이어 수 2, 리슨 서버로 실행한다.
2. 클라이언트 창의 콘솔에 `p.NetShowCorrections 1`을 입력한다.
3. 클라이언트 창에서 `W`와 `Shift`를 함께 누르고 달린다.
4. 출력 로그를 본다.

로그에 `ROLE_AutonomousProxy`와 `ROLE_Authority` 줄이 모두 `MaxWalkSpeed=900`으로 찍히고, 클라이언트 창에서 떨림 없이 달리며, 호스트 창에서도 그 캐릭터가 빨라진 것이 보이면 성공입니다. 플레이어 수를 3으로 늘리면 세 번째 창(다른 클라이언트)에서 `ROLE_SimulatedProxy` 줄이 `OnRep`을 통해 찍히는 것도 볼 수 있습니다.

지연이 큰 상태에서는 달리기를 **시작하는 순간** 보정 캡슐이 한 번쯤 나올 수 있습니다. Server RPC와 이동 데이터가 따로 가기 때문에, 서버가 속도를 바꾸기 직전의 이동 한두 개는 아직 걷는 속도로 계산되기 때문입니다. 계속 덜컹거리지 않고 한 번 살짝 밀리는 정도면 정상입니다. 이 작은 어긋남까지 없애는 방법은 05-8에서 소개합니다.

**자주 하는 실수**

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 클라이언트 창에서 여전히 덜컹거린다 | `Server_SetSprinting_Implementation`에서 `ApplySprintSpeed`를 빼고 `OnRep`만 믿었다 | 서버에서는 `OnRep`이 안 불리므로 RPC 안에서 직접 부른다 |
| 다른 클라이언트 창의 로그에 `OnRep` 줄이 없다 | `DOREPLIFETIME_CONDITION` 줄을 빠뜨렸다 | `GetLifetimeReplicatedProps`에 추가한다. Chapter 01에서 본 대로 `ReplicatedUsing`만으로는 복제되지 않는다 |
| 빌드 오류 `Server_SetSprinting_Implementation`을 찾을 수 없음 | 함수 이름 끝의 `_Implementation`을 빠뜨렸거나 철자가 다르다 | `.cpp`의 정의 이름을 `Server_SetSprinting_Implementation`으로 맞춘다 |

`bIsSprinting`은 이미 `UPROPERTY`이므로 `BlueprintReadOnly`와 `meta = (AllowPrivateAccess = "true")`를 더하면 언리얼 엔진 과정 Chapter 20의 애니메이션 블루프린트에서 읽어 달리기 동작을 따로 재생할 수 있습니다. 상태가 복제되므로 다른 사람 화면에서도 같은 동작이 나옵니다.

### 05-5 위치를 직접 바꾸면 안 되는 이유

언리얼 엔진 과정 Chapter 15의 부유하는 큐브는 `Tick`에서 `SetActorLocation`으로 위치를 직접 바꿨습니다. 캐릭터도 같은 방법으로 옮기고 싶어질 때가 있습니다. 예를 들어 "앞으로 3m 순간이동"을 `SetActorLocation(GetActorLocation() + GetActorForwardVector() * 300.0f)`로 만드는 식입니다.

혼자 하는 게임에서는 잘 동작하지만, 멀티플레이에서는 이 호출이 05-1의 흐름을 건너뜁니다. 캐릭터 무브먼트는 "어떤 입력으로 얼마나 움직였는가"를 기록하고 서버와 맞춰 보는데, `SetActorLocation`은 입력도 기록도 없이 결과 위치만 바꾸기 때문입니다. 서버 입장에서는 이유 없이 위치가 달라진 것이고, 05-3의 속도 차이와 똑같이 보정 대상이 됩니다.

| 어디서 호출했는가 | 그 창에서 보이는 것 | 다른 창에서 보이는 것 |
|---|---|---|
| 소유 클라이언트에서만 | 순간이동했다가 다음 보정 때 원래 자리로 끌려온다 | 아무 일도 없다. 서버는 캐릭터가 움직인 줄 모른다 |
| 서버에서만 (클라이언트의 캐릭터) | 호스트 창에서는 바로 옮겨진다 | 소유 클라이언트 창에서는 지연만큼 늦게 툭 튀어 이동한다. 그 사이 클라이언트의 예측과 어긋나 보정이 생긴다 |

네트워크에서 캐릭터를 움직일 때는 캐릭터 무브먼트가 알고 있는 길을 씁니다.

| 하고 싶은 것 | 쓰는 함수 | 어디서 부르나 |
|---|---|---|
| 입력으로 걷기 | `AddMovementInput` | 소유 클라이언트(입력 함수). 템플릿의 `Move` |
| 점프 | `Jump`, `StopJumping` | 소유 클라이언트(입력 함수) |
| 순간적으로 밀어내기, 대시, 넉백 | `LaunchCharacter` | 서버 (05-6) |
| 최대 속도 바꾸기 | `MaxWalkSpeed` | 서버와 소유 클라이언트 양쪽 (05-4) |
| 리스폰, 텔레포트 장치 | `SetActorLocation`, `TeleportTo` | 서버에서만 |

마지막 줄처럼 리스폰이나 텔레포트 장치는 **일부러 튀는** 이동이므로 서버에서 위치를 직접 정해도 됩니다. 클라이언트에서는 한 번 툭 튀어 보이지만, 원래 그렇게 보여야 하는 동작입니다. 문제가 되는 것은 매 프레임 조금씩 옮기는 이동이나, 클라이언트에서만 위치를 바꾸는 코드입니다.

### 05-6 대시는 서버에서

`E` 키를 누르면 바라보는 방향으로 순간적으로 튀어 나가는 **대시**를 만듭니다. 대시는 달리기와 성격이 다릅니다. 달리기는 "최대 속도"라는 설정 하나를 바꾸고 이동 자체는 입력으로 하지만, 대시는 한 번에 큰 속도를 주어 위치를 크게 바꿉니다. 05-5의 표처럼 이런 이동은 서버가 `LaunchCharacter`로 실행하고, 클라이언트는 요청만 보냅니다. Chapter 03의 발사와 같은 구조입니다.

```text
클라이언트 E → Dash → Server_Dash() ───→ 서버: 간격·사망 검사 → LaunchCharacter
                                          → 서버에서 캐릭터가 튀어 나감
클라이언트 ←──── 보정(새 위치) ──────────┘
다른 클라이언트 ←── 위치 복제 ── 보간으로 튀어 나가는 모습
```

1. `콘텐츠/Input/Actions`에 입력 액션 `IA_Dash`를 만든다. 값 타입은 `Digital (bool)`이다.
2. `IMC_Default`에 매핑을 추가하고 `IA_Dash`에 `E` 키를 연결한 뒤 저장한다.
3. 캐릭터 헤더에 추가한다.

```cpp
// MyCharacter.h
private:
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Input, meta = (AllowPrivateAccess = "true"))
	UInputAction* DashAction;

	void Dash();

	UFUNCTION(Server, Reliable)
	void Server_Dash();

	bool CanDash() const;

	UPROPERTY(EditAnywhere, Category = Movement)
	float DashPower = 1500.0f;

	UPROPERTY(EditAnywhere, Category = Movement)
	float DashInterval = 1.0f;

	float LastDashTime = -100.0f;
```

4. `SetupPlayerInputComponent`의 다른 `BindAction` 아래에 한 줄을 추가한다.

```cpp
// MyCharacter.cpp — SetupPlayerInputComponent 안
EnhancedInputComponent->BindAction(DashAction, ETriggerEvent::Started, this, &AMyCharacter::Dash);
```

5. 함수를 만든다.

```cpp
// MyCharacter.cpp
void AMyCharacter::Dash()
{
	Server_Dash();
}

bool AMyCharacter::CanDash() const
{
	if (HealthComponent != nullptr && HealthComponent->IsDead())
	{
		return false;
	}

	return GetWorld()->GetTimeSeconds() - LastDashTime >= DashInterval;
}

void AMyCharacter::Server_Dash_Implementation()
{
	if (!CanDash())
	{
		return;
	}

	LastDashTime = GetWorld()->GetTimeSeconds();
	LaunchCharacter(GetActorForwardVector() * DashPower, true, false);
	PLOG(Warning, TEXT("%s Role=%s Dash"), *GetName(), *UEnum::GetValueAsString(GetLocalRole()));
}
```

6. 빌드하고 `BP_ThirdPersonCharacter`의 디테일 패널에서 **Dash Action**에 `IA_Dash`를 지정한다.

#### 코드 해석

- `Dash`는 입력을 받은 컴퓨터에서 실행되며, 직접 움직이지 않고 `Server_Dash()`만 부릅니다. Chapter 03의 `Fire`와 같은 모양입니다.
- `CanDash`는 Chapter 03의 `CanFire`처럼 마지막 대시 뒤 `DashInterval`초가 지났는지 봅니다. 여기에 언리얼 엔진 과정 Chapter 29의 `UHealthComponent::IsDead()` 검사를 더해, 쓰러진 캐릭터가 대시로 미끄러지지 않게 합니다.
- 검사를 `Dash`가 아니라 `Server_Dash_Implementation` 안에 둔 것이 중요합니다. `LastDashTime`은 서버에서만 바뀌므로, 조작된 클라이언트가 `Server_Dash`를 초당 수십 번 보내도 서버가 1초 간격을 지킵니다.
- `LaunchCharacter(속도, 수평 속도 덮어쓰기, 수직 속도 덮어쓰기)`는 캐릭터에 순간적인 속도를 줍니다. 두 번째 값이 `true`라 지금 걷던 속도를 버리고 대시 속도로 바꾸고, 세 번째 값이 `false`라 위아래 속도(점프 중의 낙하 등)는 그대로 둡니다. 캐릭터 무브먼트를 거치므로 벽에 막히고, 바닥에 닿으면 마찰로 곧 느려집니다.
- `GetActorForwardVector()`는 캐릭터가 바라보는 방향의 길이 1 벡터입니다. `DashPower`를 곱해 초속 15m의 속도를 만듭니다. 대시 거리가 짧게 느껴지면 블루프린트의 클래스 디폴트에서 **Dash Power**를 올립니다.
- 서버에서 실행하므로 대시 결과가 05-1의 흐름대로 모든 컴퓨터에 전달됩니다.

**두 창에서 확인하기**

1. 05-2의 지연을 켜고 플레이어 수 2, 리슨 서버로 실행한다.
2. 호스트 창에서 `E`를 누른다.
3. 클라이언트 창에서 `E`를 누른다.
4. 클라이언트 창에서 `E`를 빠르게 연타한다.

| 누른 창 | 그 창에서 보이는 것 | 다른 창에서 보이는 것 |
|---|---|---|
| 호스트 | 누르는 즉시 튀어 나간다 | 조금 늦게 튀어 나가는 모습이 보인다 |
| 클라이언트 | 지연만큼 한 박자 늦게 툭 튀어 나간다 | 호스트 창에서는 서버가 실행한 대로 바로 튀어 나간다 |
| 클라이언트 연타 | 1초에 한 번만 나간다 | 같다 |

두 창에서 대시가 끝난 위치가 같고, 연타해도 1초에 한 번만 나가며, 출력 로그의 `Dash` 줄이 언제나 `ROLE_Authority`로 찍히면 성공입니다.

클라이언트 창에서 한 박자 늦는 것은 요청이 서버에 갔다가 보정으로 돌아오는 시간입니다. 지연을 끄면 거의 느껴지지 않지만, 실제 인터넷에서는 0.05~0.1초 정도 늦습니다. 이 늦음을 없애려고 `Dash`에서 `LaunchCharacter`를 직접 부르면 어떻게 되는지는 05-9의 8번에서 확인합니다. 05-3의 달리기와 같은 이유로 튀어 나갔다가 끌려옵니다. 누르는 순간 반응하면서도 보정이 없게 하려면 05-8의 방법이 필요합니다. 지금은 **결과를 바꾸는 이동은 서버가 실행한다**는 원칙을 지킵니다.

### 05-7 이동이 어긋날 때 확인 순서

이동 문제는 "어느 창에서, 누구의 캐릭터가" 이상한지부터 적으면 원인이 좁혀집니다. 항상 05-2의 지연을 켜고, 클라이언트 창에서 조작해 봅니다.

| 증상 | 어느 창에서 | 의심할 곳 | 고치는 법 |
|---|---|---|---|
| 내 캐릭터가 앞으로 나갔다 끌려오기를 반복한다 | 클라이언트 창 (내 캐릭터) | `MaxWalkSpeed`처럼 이동에 쓰이는 값을 한쪽 컴퓨터에서만 바꾼다 | 05-4처럼 서버와 소유 클라이언트 양쪽에서 같은 값을 쓴다 |
| 내 화면에서만 움직이고 다른 창에서는 제자리다 | 클라이언트 창 | `SetActorLocation`이나 `LaunchCharacter`를 클라이언트에서만 부른다 | 05-5, 05-6처럼 서버에서 실행한다 |
| 다른 사람 캐릭터가 뚝뚝 끊기거나 순간이동하듯 보인다 | 다른 창 | 캐릭터 블루프린트 클래스 디폴트의 **무브먼트 리플리케이트**(Replicate Movement)가 꺼져 있다 | 켠다 |
| 다른 사람의 달리기 애니메이션이 안 나온다 | 다른 창 | `bIsSprinting`의 `DOREPLIFETIME` 누락 | 05-4의 3번 |
| 입력이 남의 캐릭터에 들어간다 | 아무 창 | 입력을 `SetupPlayerInputComponent`의 바인딩이 아닌 곳에서 받는다 | 언리얼 엔진 과정 Chapter 19처럼 `BindAction`으로 받는다 |
| 장애물에 걸려 못 간다 | 모든 창 | 네트워크 문제가 아니다 | 플레이어 수를 1로 줄여 같은 증상이 나는지 먼저 본다 |

### 05-8 더 나아가려면 — 커스텀 이동 플래그와 세이브드 무브

05-4의 방법은 Server RPC와 이동 데이터가 **따로** 서버에 가기 때문에, 지연이 크면 달리기를 시작하는 순간 작은 보정이 한 번 생길 수 있었습니다. 05-6의 대시도 서버가 실행하므로 한 박자 늦습니다. 둘 다 "이동 하나하나에 달리기 상태나 대시 여부가 붙어 있지 않다"는 것이 근본 원인입니다.

캐릭터 무브먼트가 정식으로 제공하는 해법은 05-1에서 본 **세이브드 무브**에 내 상태를 함께 싣는 것입니다. 클라이언트가 이동을 기록할 때 "이 이동은 달리는 중이었다"는 표시(플래그)도 같이 기록해 서버로 보내면, 서버는 그 이동을 계산할 때 같은 플래그로 같은 속도를 씁니다. 보정을 받아 이동을 다시 실행할 때도 기록된 플래그를 쓰므로 결과가 어긋나지 않습니다.

| 만들 것 | 하는 일 |
|---|---|
| `UCharacterMovementComponent`를 상속한 클래스 (예: `UMyCharacterMovementComponent`) | 달리기 플래그를 들고 있고, `GetMaxSpeed()`를 재정의해 플래그가 켜져 있으면 `SprintSpeed`를 돌려준다 |
| `FSavedMove_Character`를 상속한 구조체 | 이동 하나를 기록할 때(`SetMoveFor`) 플래그도 저장하고, 다시 실행할 때(`PrepMoveFor`) 꺼내 쓴다 |
| `GetCompressedFlags`, `UpdateFromCompressedFlags` | 플래그를 이동 데이터의 남는 비트(`FLAG_Custom_0` 등)에 실어 보내고, 서버에서 꺼낸다 |
| `FNetworkPredictionData_Client_Character`를 상속한 클래스 | 새 세이브드 무브 구조체를 쓰라고 캐릭터 무브먼트에 알려 준다 |
| 캐릭터 생성자 | 기본 캐릭터 무브먼트 대신 새 클래스를 쓰도록 바꾼다 |

이렇게 하면 `Server_SetSprinting` RPC가 필요 없어지고, 대시도 같은 방식으로 클라이언트가 먼저 예측해 누르는 순간 튀어 나가면서 보정은 생기지 않게 만들 수 있습니다. 대신 엔진의 이동 코드를 상속해 여러 함수를 함께 재정의해야 해서, 함수 하나만 빠뜨려도 05-3의 떨림이 다시 나옵니다. 이 과정에서는 05-4, 05-6의 방법으로 충분하며, 빠른 대전 게임을 만들 때 위 표의 이름으로 엔진 소스와 공식 문서를 찾아 이어서 공부합니다.

### 05-9 따라하기 — 달리기와 대시

1. 05-2대로 네트워크 에뮬레이션을 켜고 지연을 `100`으로 넣는다.
2. 플레이어 수 2, 리슨 서버로 실행해 두 창에서 서로의 걷기와 점프가 보이는지, 클라이언트 창의 내 캐릭터가 지연이 있어도 바로 반응하는지 확인한다.
3. `IA_Sprint`를 만들어 `IMC_Default`의 왼쪽 Shift에 연결하고, 05-3의 잘못된 달리기를 넣는다. **Sprint Action**에 `IA_Sprint`를 지정한다.
4. 클라이언트 창에서 `p.NetShowCorrections 1`을 켜고 달려 덜컹거림과 보정 캡슐을 직접 본다. 호스트 창에서 달리면 멀쩡한 것도 확인한다.
5. 05-4처럼 `Server_SetSprinting`, `bIsSprinting`, `OnRep_IsSprinting`, `ApplySprintSpeed`를 추가하고 `DOREPLIFETIME_CONDITION`으로 등록한다.
6. 클라이언트 창에서 달려 떨림이 사라지는지, 출력 로그에 `ROLE_Authority` 줄도 `900`으로 찍히는지, 호스트 창에서 그 캐릭터가 빨라 보이는지 확인한다.
7. `IA_Dash`를 만들어 `E` 키에 연결하고 05-6의 `Dash`, `Server_Dash`, `CanDash`를 넣는다. 두 창에서 대시가 같은 위치에서 끝나는지, 연타해도 1초에 한 번만 나가는지 확인한다.
8. `Dash` 안의 `Server_Dash()`를 잠시 `LaunchCharacter(GetActorForwardVector() * DashPower, true, false);`로 바꿔 클라이언트에서만 실행되게 한다. 클라이언트 창에서 튀어 나갔다가 끌려오는 모습과 호스트 창에서 아무 일도 없는 것을 확인한 뒤 되돌린다.
9. 실습이 끝나면 에디터 개인설정의 네트워크 에뮬레이션 체크를 끈다.

이동과 달리기, 대시가 모든 창에서 맞게 보이게 되었습니다. 지금까지는 에디터가 두 창을 자동으로 연결해 주었습니다. 다음 장에서는 세션으로 방을 만들고 찾고 참가해, 다른 컴퓨터의 플레이어와 같은 게임 레벨에 모입니다.

## 연습문제

### 1. 이 버그는 어느 창에서 보이는가

05-3처럼 `StartSprint`에서 `MaxWalkSpeed`만 바꾸고 서버에 알리지 않았습니다. 플레이어 수 2, 리슨 서버로 실행해 **호스트 창에서만** `Shift`를 눌러 시험했더니 아무 문제가 없었습니다. 이 시험으로 버그를 찾지 못한 이유와, 버그를 보려면 어느 창에서 무엇을 해야 하는지 두 문장으로 쓰세요.

<details>
<summary>정답</summary>

호스트의 캐릭터는 서버에 있는 원본이라 호스트가 바꾼 속도가 곧 서버의 속도이므로 예측과 서버 계산이 어긋나지 않습니다. 클라이언트 창에서 `Shift`를 누르고 달려야 클라이언트만 900으로 예측하고 서버는 500으로 계산해 보정 떨림이 보입니다.

</details>

### 2. 덜컹거림의 원인

클라이언트에서만 `MaxWalkSpeed`를 `900`으로 올렸을 때 클라이언트 창의 내 캐릭터가 앞으로 나갔다가 끌려오기를 반복하는 이유를 "예측"과 "보정"이라는 말을 넣어 두 문장으로 쓰세요. 그때 호스트 창에서 그 캐릭터는 어떤 속도로 보이는지도 쓰세요.

<details>
<summary>정답</summary>

클라이언트는 최대 속도 900으로 예측해 앞서 나가지만, 서버는 같은 입력을 최대 속도 500으로 계산하므로 위치가 다르다고 보고 뒤쪽 위치로 보정을 보냅니다. 클라이언트는 보정을 받아 끌려왔다가 다시 900으로 예측하므로 이 일이 계속 반복됩니다. 호스트 창에서는 서버가 계산한 위치가 보이므로 그 캐릭터가 평소 걷는 속도(500)로 보입니다.

</details>

### 3. OnRep만 믿으면

05-4의 코드에서 "어차피 `bIsSprinting`이 바뀌면 `OnRep_IsSprinting`이 `ApplySprintSpeed`를 부른다"고 생각해 `Server_SetSprinting_Implementation` 안의 `ApplySprintSpeed();` 줄을 지웠습니다. 클라이언트 창에서 달리면 어떻게 되는지 결과와 이유를 쓰세요.

<details>
<summary>정답</summary>

05-3과 같은 보정 떨림이 다시 생깁니다. C++의 `OnRep` 함수는 값이 복제되어 도착한 클라이언트에서만 불리고 서버에서는 불리지 않으므로, 서버의 `MaxWalkSpeed`가 500 그대로 남아 클라이언트의 900 예측과 어긋납니다.

</details>

### 4. 클라이언트에서만 대시

`Dash`를 `Server_Dash()` 대신 `LaunchCharacter(GetActorForwardVector() * DashPower, true, false);`로 바꿨습니다. 클라이언트 창과 호스트 창에서 각각 무엇이 보이는지 쓰세요.

<details>
<summary>정답</summary>

클라이언트 창에서는 내 캐릭터가 튀어 나갔다가 서버의 보정을 받아 원래 이동 경로로 끌려옵니다. 호스트 창에서는 그 캐릭터에 아무 일도 일어나지 않습니다. 서버는 대시가 있었는지 모르고 같은 입력을 평소대로 계산하기 때문입니다.

</details>

### 5. 간격 검사를 둘 곳

대시 간격 검사 `CanDash()`와 `LastDashTime`을 바꾸는 줄을 `Server_Dash_Implementation`에서 빼서, 클라이언트에서 실행되는 `Dash` 안에서 `Server_Dash()`를 부르기 전에 두었습니다. 평범하게 플레이할 때는 똑같이 1초에 한 번만 대시됩니다. 그런데도 이 위치가 잘못된 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

검사가 클라이언트에만 있으면 조작된 클라이언트가 검사를 건너뛰고 `Server_Dash`를 연달아 보낼 수 있고, 서버는 그 요청을 모두 실행하므로 간격 제한이 무너집니다. 결과를 바꾸는 검사는 Chapter 03의 `CanFire`처럼 서버에서 합니다.

</details>

---

[<< 이전 문서](./04-network-roles.md) / [다음 문서 >>](./06-online-subsystem-session.md)

[상위 문서로 돌아가기](./README.md)
