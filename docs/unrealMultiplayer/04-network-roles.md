# Chapter 04 네트워크 역할·권한

> 이 장은 Chapter 03을 마친 뒤 합니다. 언리얼 엔진 과정 Chapter 18의 `PLOG` 매크로와 `AMyGameMode`, Chapter 25의 `AMyPlayerController`를 씁니다.

## 학습 목표

- 로컬 롤과 리모트 롤을 로그로 찍어 `ROLE_Authority`, `ROLE_AutonomousProxy`, `ROLE_SimulatedProxy`가 창마다 어떻게 나뉘는지 설명할 수 있다.
- `HasAuthority`, `IsLocallyControlled`, `IsLocalController`, `GetNetMode`가 각각 무엇을 묻는지 구분해 골라 쓸 수 있다.
- 게임모드, 게임 스테이트, 플레이어 스테이트, 플레이어 컨트롤러, HUD 위젯이 어느 컴퓨터에 있는지 표로 설명할 수 있다.
- 남은 시간을 게임 스테이트에 두고 게임모드의 타이머로 줄여, 모든 창에 같은 값이 보이게 할 수 있다.

## 본문

### 04-1 같은 캐릭터가 컴퓨터마다 다르다

Chapter 02와 04에서 `HasAuthority()`로 서버에서만 체력을 바꾸고, 언리얼 엔진 과정 Chapter 25에서는 `IsLocalController()`로 내 화면에만 체력바를 띄웠습니다. 두 확인은 이름이 비슷해서 바꿔 써도 될 것 같지만, 바꿔 쓰면 한쪽 창에서만 생기는 버그가 됩니다. 플레이어 수 2, **Play As Listen Server**로 실행했을 때 실제로 이렇게 어긋납니다.

| 잘못 쓴 코드 | 호스트 창 | 클라이언트 창 |
|---|---|---|
| 플레이어 컨트롤러가 체력바를 만드는 조건에 `HasAuthority()`를 쓴다 | 체력바가 뜬다. 클라이언트 몫의 컨트롤러로도 위젯을 만들려다 실패해 오류가 기록된다 | 체력바가 뜨지 않는다 |
| 캐릭터가 `GetAuthGameMode()`로 게임모드의 `MaxKillScore`를 읽어 화면에 띄운다 | 목표 점수가 보인다 | `nullptr`이라 아무것도 안 보이거나, 검사가 없으면 크래시가 난다 |

호스트 창에서는 둘 다 멀쩡합니다. 호스트는 서버이면서 플레이어이기도 해서 "서버인가"와 "내가 조종하는가"가 둘 다 참이기 때문입니다. 그래서 이런 버그는 호스트 창에서만 시험하면 보이지 않습니다. 각 확인이 정확히 무엇을 묻는지 알려면 먼저 "같은 캐릭터가 컴퓨터마다 따로 있다"는 사실부터 봐야 합니다.

두 명이 플레이하면 캐릭터는 두 명이지만 캐릭터 **객체**는 네 개입니다. 호스트의 컴퓨터에 두 개, 클라이언트의 컴퓨터에 두 개가 따로 있습니다.

```text
호스트 컴퓨터 (서버)                           클라이언트 컴퓨터
  호스트 캐릭터       (원본) ── 복제 ──▶  호스트 캐릭터       (복사본, 보기만 한다)
  클라이언트 캐릭터   (원본) ── 복제 ──▶  클라이언트 캐릭터   (복사본, 내가 조종한다)
```

같은 캐릭터라도 어느 컴퓨터에 있는 객체냐에 따라 해도 되는 일이 다릅니다. Chapter 01과 03에서 이미 두 가지 기준을 썼습니다.

| 용어 | 묻는 것 | 확인하는 방법 |
|---|---|---|
| **오소리티**(Authority) | 이 액터의 최종 권한이 이 컴퓨터에 있는가 | `HasAuthority()` |
| **오너**(Owner) | 이 액터를 어느 플레이어의 연결이 소유하는가 | Server RPC가 전달되는지로 드러난다 |

여기에 세 번째 기준인 **롤**(Role)을 더합니다. 롤은 "이 컴퓨터에서 이 액터가 맡은 역할"이며, 열거형 `ENetRole`의 값 하나로 나타냅니다.

| 롤 | 뜻 | 예 |
|---|---|---|
| `ROLE_Authority` | 최종 권한을 가진 원본 | 서버에 있는 모든 캐릭터 |
| `ROLE_AutonomousProxy` | 내가 직접 조종하는 복사본 | 클라이언트 화면의 내 캐릭터 |
| `ROLE_SimulatedProxy` | 서버가 알려 준 대로 따라 그리는 복사본 | 클라이언트 화면의 다른 사람 캐릭터 |
| `ROLE_None` | 네트워크와 상관없음 | 복제하지 않는 액터의 건너편 롤 |

**프록시**(Proxy)는 대리인이라는 뜻입니다. 클라이언트에 있는 복제 액터는 모두 서버에 있는 원본의 대리인입니다. 그중 **오토노머스**(Autonomous, 스스로 움직이는) 프록시는 입력을 받아 먼저 움직여 보는 대리인이고, **시뮬레이티드**(Simulated, 흉내 내는) 프록시는 서버가 보내 주는 위치를 따라 그리기만 하는 대리인입니다.

롤은 액터마다 두 개씩 있습니다.

- **로컬 롤**(Local Role): 이 컴퓨터에서의 롤. `GetLocalRole()`로 읽는다.
- **리모트 롤**(Remote Role): 연결 건너편 컴퓨터에서의 롤. `GetRemoteRole()`로 읽는다.

서버에서 클라이언트 캐릭터의 리모트 롤이 `ROLE_AutonomousProxy`라는 것은 "건너편 클라이언트에서 이 캐릭터는 그 사람이 조종하는 복사본"이라는 뜻입니다. 롤은 서버가 정해 주며, 클라이언트가 스스로 자기 캐릭터를 `ROLE_Authority`로 바꿀 수는 없습니다.

### 04-2 롤을 로그로 확인하기

롤 표를 외우는 것보다 직접 찍어 보는 편이 확실합니다. Chapter 01에서 본 것처럼 에디터에서 창 두 개로 플레이하면 두 창의 로그가 **출력 로그 하나에 섞여** 찍히므로, 로그마다 지금 프로그램의 **넷 모드**(Net Mode)를 함께 찍습니다. `GetNetMode()`가 돌려주는 `ENetMode` 값을 다시 정리하면 이렇습니다.

| `ENetMode` 값 | 뜻 | 에디터에서 이 값이 나오는 창 |
|---|---|---|
| `NM_Standalone` | 혼자 플레이 | 플레이어 수 1, Play Standalone |
| `NM_ListenServer` | 서버이면서 플레이어 | Play As Listen Server의 첫 창(호스트) |
| `NM_DedicatedServer` | 화면 없는 서버 | Play As Client를 고르면 뒤에서 도는 서버 |
| `NM_Client` | 서버에 접속한 참가자 | 호스트가 아닌 나머지 창 |

Chapter 01에서 넷 모드를 글자로 바꾸는 `GetNetModeText`를 `MyCharacter.cpp` 안에 `static`으로 만들었습니다. 04-4에서는 플레이어 컨트롤러에서도 넷 모드를 찍어야 하는데, `static` 함수는 그 `.cpp` 안에서만 보이므로 `MyPlayerController.cpp`에서는 부를 수 없습니다. 그래서 이 함수를 모든 파일이 포함하는 언리얼 엔진 과정 Chapter 18의 `Practice.h`로 옮깁니다.

1. `MyCharacter.cpp`에서 Chapter 01의 `static const TCHAR* GetNetModeText(...)` 함수를 통째로 지운다.
2. `Practice.h`에 아래 두 부분을 추가한다. 함수 본문은 Chapter 01과 같고, 앞의 `static`이 `inline`으로 바뀐다.

```cpp
// Practice.h — #include "CoreMinimal.h" 아래에 추가
#include "Engine/EngineBaseTypes.h"
```

```cpp
// Practice.h — PLOG 매크로 아래에 추가
inline const TCHAR* GetNetModeText(ENetMode NetMode)
{
	switch (NetMode)
	{
	case NM_Standalone:
		return TEXT("Standalone");
	case NM_DedicatedServer:
		return TEXT("DedicatedServer");
	case NM_ListenServer:
		return TEXT("ListenServer");
	case NM_Client:
		return TEXT("Client");
	default:
		return TEXT("Unknown");
	}
}
```

#### 코드 해석

- 이름을 Chapter 01과 같은 `GetNetModeText`로 두었으므로, Chapter 01에서 `MyCharacter.cpp`에 쓴 `PLOG` 줄들은 고치지 않아도 그대로 빌드됩니다.
- 1번에서 `MyCharacter.cpp`의 `static` 함수를 지우지 않으면 같은 이름의 함수가 두 번 정의되어 "이미 본문이 있다"는 컴파일 오류가 납니다.
- `Engine/EngineBaseTypes.h`에 `ENetMode`가 선언되어 있습니다. `Practice.h`는 `CoreMinimal.h`만 포함하므로, 이 줄을 빼면 `Practice.h`를 먼저 포함한 파일에서 `ENetMode`를 모른다는 컴파일 오류가 날 수 있습니다.
- `inline`은 헤더에 함수 본문을 두어도 되게 해 줍니다. `static`이나 `inline` 없이 헤더에 두면 `Practice.h`를 포함한 `.cpp`마다 같은 함수가 생겨, Chapter 18의 `DEFINE_LOG_CATEGORY`를 헤더에 적었을 때처럼 `LNK2005` 링크 오류가 납니다.
- 롤(`ENetRole`)은 `UENUM`이라 엔진이 글자로 바꿔 주므로 따로 도우미 함수를 만들지 않습니다. 아래 `LogNetInfo`의 `UEnum::GetValueAsString`이 그 일을 합니다.

이제 캐릭터에 롤을 찍는 함수를 만듭니다.

```cpp
// MyCharacter.h 의 클래스 안
private:
	void LogNetInfo();
```

```cpp
// MyCharacter.cpp — BeginPlay 맨 끝에 추가
FTimerHandle NetInfoTimerHandle;
GetWorldTimerManager().SetTimer(NetInfoTimerHandle, this, &AMyCharacter::LogNetInfo, 2.0f, false);
```

```cpp
// MyCharacter.cpp — 새 함수
void AMyCharacter::LogNetInfo()
{
	PLOG(Warning, TEXT("[%s] %s Local=%s Remote=%s Authority=%s LocallyControlled=%s"),
		GetNetModeText(GetNetMode()),
		*GetName(),
		*UEnum::GetValueAsString(GetLocalRole()),
		*UEnum::GetValueAsString(GetRemoteRole()),
		HasAuthority() ? TEXT("true") : TEXT("false"),
		IsLocallyControlled() ? TEXT("true") : TEXT("false"));
}
```

#### 코드 해석

- `GetLocalRole()`은 이 컴퓨터에서의 롤, `GetRemoteRole()`은 연결 건너편 컴퓨터에서의 롤입니다.
- `UEnum::GetValueAsString`은 `UENUM`으로 선언된 열거형 값을 `ROLE_Authority` 같은 글자로 바꿔 줍니다. `ENetRole`은 `UENUM`이라 되지만 `ENetMode`는 아니어서 넷 모드는 `GetNetModeText`로 바꿉니다.
- `HasAuthority()`와 `IsLocallyControlled()`는 `bool`이라 `? TEXT("true") : TEXT("false")`로 글자를 골라 `%s`에 넣습니다. 04-3에서 두 값을 롤과 나란히 비교합니다.
- `BeginPlay`에서 바로 찍지 않고 타이머로 2초 뒤에 찍습니다. 서버에서는 접속한 클라이언트의 캐릭터가 스폰되는 순간 `BeginPlay`가 불리고, 컨트롤러가 빙의하는 것은 그 뒤입니다. 클라이언트에서도 캐릭터가 먼저 도착하고 컨트롤러 정보가 조금 늦게 올 수 있습니다. 그래서 `BeginPlay`에서 바로 찍으면 몇 줄이 아래 표와 다르게 나올 수 있습니다. 2초는 빙의와 복제가 끝나기를 넉넉히 기다리는 시간입니다.
- 타이머는 언리얼 엔진 과정 Chapter 24의 `FlashTimerHandle`과 같은 `SetTimer`입니다. 마지막 값이 `false`라서 한 번만 부릅니다. 한 번만 부르고 다시 멈출 일이 없으므로 핸들을 멤버 변수로 두지 않고 지역 변수로 썼습니다.

빌드한 뒤 확인합니다.

1. 툴바 재생 버튼 옆 점 세 개 메뉴에서 **플레이어 수**를 `2`, **넷 모드**를 **Play As Listen Server**로 바꾼다.
2. 재생 버튼을 누르고 2초 기다린다.
3. 출력 로그의 검색 칸에 `LogNetInfo`를 입력해 이 함수가 찍은 줄만 남긴다.

캐릭터마다 창마다 한 줄씩, 플레이어 캐릭터에 대해 네 줄이 찍힙니다.

| 넷 모드 (찍힌 창) | 캐릭터 | Local | Remote | Authority | LocallyControlled |
|---|---|---|---|---|---|
| `ListenServer` (호스트) | 호스트의 캐릭터 | `ROLE_Authority` | `ROLE_SimulatedProxy` | true | true |
| `ListenServer` (호스트) | 클라이언트의 캐릭터 | `ROLE_Authority` | `ROLE_AutonomousProxy` | true | false |
| `Client` (클라이언트) | 클라이언트의 캐릭터 | `ROLE_AutonomousProxy` | `ROLE_Authority` | false | true |
| `Client` (클라이언트) | 호스트의 캐릭터 | `ROLE_SimulatedProxy` | `ROLE_Authority` | false | false |

![출력 로그를 LogNetInfo로 거른 화면: 1 [ListenServer] 줄, 2 [Client] 줄, 3 Local=ROLE_AutonomousProxy가 찍힌 줄](./img/04-lognetinfo-output.png)

표와 같은 네 줄이 나오면 성공입니다. 캐릭터 이름 끝의 번호는 창마다 다르게 붙을 수 있으니 이름보다 넷 모드와 `LocallyControlled`로 누구의 캐릭터인지 구분합니다.

- 호스트 창에서는 모든 캐릭터가 `ROLE_Authority`입니다. 모든 원본이 서버에 있기 때문입니다.
- 클라이언트 창에서는 내 캐릭터만 `ROLE_AutonomousProxy`이고 남의 캐릭터는 `ROLE_SimulatedProxy`입니다.
- 서버 줄의 Remote 칸은 "건너편 클라이언트에서 이 캐릭터가 무엇인가"입니다. 호스트의 캐릭터는 클라이언트 창에서 보기만 하는 캐릭터라 `ROLE_SimulatedProxy`입니다.
- `HasAuthority()`는 `GetLocalRole() == ROLE_Authority`를 줄여 쓴 함수라서 Authority 칸과 Local 칸이 늘 함께 움직입니다.

레벨에 언리얼 엔진 과정 Chapter 26의 `BP_Enemy`가 있으면 적 한 마리마다 두 줄씩 더 찍힙니다. 위 그림은 적 세 마리가 있는 레벨이라 열 줄입니다. 적은 서버의 AI 컨트롤러가 조종하므로 `[ListenServer]` 줄에서 `LocallyControlled=true`, `[Client]` 줄에서는 `ROLE_SimulatedProxy`로 나옵니다. "로컬에서 조종한다"는 사람에게만 해당하는 말이 아니라는 점을 기억해 둡니다.

| 자주 하는 실수 | 고치는 법 |
|---|---|
| 줄이 두 개만 찍힌다 | 넷 모드가 **Play Standalone**이거나 플레이어 수가 1이다. 플레이 메뉴를 다시 확인한다 |
| `[ListenServer]` 줄에서 클라이언트 캐릭터의 Remote가 `ROLE_SimulatedProxy`로 나오거나 `LocallyControlled`가 표와 다르다 | 빙의되기 전인 `BeginPlay`에서 바로 찍었다. 타이머로 늦춰 찍는다 |
| `GetNetModeText`를 찾을 수 없다거나 이미 본문이 있다는 오류 | `MyCharacter.cpp` 위쪽에 `#include "Practice.h"`가 있는지, Chapter 01의 `static` 함수를 지웠는지 본다 |

### 04-3 어떤 확인을 언제 쓰는가

04-2의 표에서 Authority 칸과 LocallyControlled 칸은 서로 다르게 움직였습니다. 둘은 서로 다른 질문이기 때문입니다. 코드에서 자주 쓰는 확인 네 가지를 한 표로 비교합니다.

| 확인 | 부르는 대상 | 묻는 것 | 참이 되는 곳 | 주로 쓰는 곳 |
|---|---|---|---|---|
| `HasAuthority()` | 모든 액터 | 이 액터의 원본이 이 컴퓨터에 있는가 | 복제 액터는 서버. 한 컴퓨터에서만 스폰한 복제 안 되는 액터는 그 컴퓨터 | 체력, 점수, 스폰처럼 결과를 바꾸는 코드 |
| `IsLocallyControlled()` | 폰 | 이 폰을 이 컴퓨터의 컨트롤러가 조종하는가 | 그 폰을 조종하는 플레이어의 컴퓨터. AI가 조종하는 폰은 서버 | 입력, 카메라, 내 캐릭터에만 붙이는 효과 |
| `IsLocalController()` | 컨트롤러 | 이 컨트롤러가 이 컴퓨터의 플레이어 것인가 | 그 플레이어의 컴퓨터. 호스트의 컨트롤러는 서버 | 위젯과 HUD 만들기 |
| `GetNetMode()` | 모든 액터, 월드 | 이 프로그램이 서버인가 클라이언트인가 | 액터와 상관없이 프로그램 전체가 같은 값 | "이 프로그램이 클라이언트면" 같은 전체 판단 |

블루프린트에서는 `Has Authority`, `Switch Has Authority`(Authority 핀과 Remote 핀으로 갈라진다), `Is Locally Controlled`, `Is Local Controller`, `Is Server` 노드가 같은 일을 합니다.

#### 표 해석

- `IsLocallyControlled()`는 폰에 붙은 컨트롤러에게 `IsLocalController()`를 물어보는 함수입니다. 그래서 둘은 같은 질문을 폰에서 하느냐, 컨트롤러에서 하느냐의 차이입니다. 언리얼 엔진 과정 Chapter 25의 `AMyPlayerController::BeginPlay`는 컨트롤러 안이라 `IsLocalController()`를 썼고, 캐릭터 안이라면 `IsLocallyControlled()`를 씁니다.
- 컨트롤러가 없는 폰(아직 빙의되지 않았거나 레벨에 놓기만 한 폰)은 어느 컴퓨터에서든 `IsLocallyControlled()`가 거짓입니다.
- `HasAuthority()`는 "서버인가"와 거의 같지만 똑같지는 않습니다. 클라이언트가 자기 컴퓨터에서만 `SpawnActor`로 만든 복제 안 되는 액터(눈에만 보이는 효과 액터 등)는 그 클라이언트가 원본을 가지므로 거기서 `HasAuthority()`가 참입니다. "이 프로그램이 서버인가"를 묻고 싶으면 `GetNetMode() != NM_Client`처럼 넷 모드를 봅니다.
- 데디케이티드 서버(`NM_DedicatedServer`)에는 플레이어가 없으므로 `IsLocalController()`가 참인 플레이어 컨트롤러가 하나도 없습니다. 리슨 서버와 데디케이티드 서버의 차이는 Chapter 08에서 다룹니다.

둘을 함께 쓰면 "누구의 캐릭터가 어느 컴퓨터에 있는가"를 정확히 골라낼 수 있습니다.

| 골라내고 싶은 것 | 조건 |
|---|---|
| 결과를 바꾸는 코드 (어느 캐릭터든 서버에서) | `HasAuthority()` |
| 조종하는 사람의 화면에서만 할 일 | `IsLocallyControlled()` |
| 호스트 자신의 캐릭터, 서버에서 | `HasAuthority() && IsLocallyControlled()` |
| 다른 사람이 조종하는 캐릭터의 원본, 서버에서 | `HasAuthority() && !IsLocallyControlled()` |
| 클라이언트 화면의 남의 캐릭터 | `GetLocalRole() == ROLE_SimulatedProxy` |

"한쪽 창에서만 동작하는" 버그는 대부분 이 둘을 섞어 쓴 데서 나옵니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 체력바가 호스트 창에만 뜬다 | 위젯을 만드는 조건이 `HasAuthority()` | 컨트롤러에서는 `IsLocalController()`, 폰에서는 `IsLocallyControlled()`로 바꾼다 |
| 클라이언트 창에서 쏘면 상대 체력이 줄지 않는다 | 데미지 코드가 `IsLocallyControlled()` 안에만 있어 클라이언트에서 실행되고, 서버로 가는 길이 없다 | Chapter 03처럼 Server RPC로 요청하고, 서버에서 `HasAuthority()` 아래에서 처리한다 |
| 호스트 창에서 다른 사람 캐릭터의 카메라나 입력 설정이 바뀐다 | 입력·카메라 설정 코드를 `HasAuthority()`로 감쌌다 | `IsLocallyControlled()`로 바꾼다 |

어느 확인을 쓸지 헷갈리면 "이 코드는 결과를 바꾸는가, 화면을 바꾸는가"를 먼저 묻습니다. 결과를 바꾸면 `HasAuthority()`, 그 사람의 화면만 바꾸면 `IsLocallyControlled()`나 `IsLocalController()`입니다.

### 04-4 게임 프레임워크 클래스가 있는 곳

캐릭터만 컴퓨터마다 따로 있는 것이 아닙니다. 언리얼 엔진 과정 Chapter 12와 18에서 배운 게임 프레임워크 클래스들도 컴퓨터마다 있는 것과 없는 것이 다릅니다. 혼자 하는 게임에서는 모든 클래스가 한 컴퓨터에 다 있었으므로 이 차이를 신경 쓸 일이 없었습니다. 멀티플레이에서는 "이 클래스가 지금 이 컴퓨터에 있는가"를 모르고 코드를 쓰면 04-1의 `GetAuthGameMode()` 같은 버그가 납니다.

플레이어 한 명(아래 표의 "그 플레이어")을 기준으로 보면 이렇습니다. 리슨 서버에서는 호스트의 컴퓨터가 곧 서버이므로, 호스트에게는 "서버" 칸과 "그 플레이어의 컴퓨터" 칸이 같은 곳입니다.

| 클래스 | 서버 | 그 플레이어의 컴퓨터 | 다른 플레이어의 컴퓨터 | 담는 것 |
|---|---|---|---|---|
| 게임모드 `AMyGameMode` | 있다 (하나) | 없다 | 없다 | 규칙, 스폰, 승패 판정 |
| 게임 스테이트 `AMyGameState` | 있다 (하나) | 있다 (복사본) | 있다 (복사본) | 모두가 알아야 하는 경기 상태 |
| 플레이어 스테이트 `AMyPlayerState` | 있다 | 있다 (복사본) | 있다 (복사본) | 플레이어별 이름과 점수 |
| 플레이어 컨트롤러 `AMyPlayerController` | 있다 | 있다 (자기 것만) | 없다 | 입력, 그 플레이어의 화면 |
| 폰 `AMyCharacter` | 있다 | 있다 (오토노머스 프록시) | 있다 (시뮬레이티드 프록시) | 몸과 움직임 |
| HUD 위젯 `WBP_HealthBar` | 호스트 것만 | 있다 (자기 것만) | 없다 | 그 플레이어의 화면에 그리는 것 |

#### 표 해석

- 게임모드는 서버에만 있습니다. 클라이언트에서 `GetWorld()->GetAuthGameMode()`를 부르면 `nullptr`이 돌아옵니다. 함수 이름의 `Auth`가 "오소리티가 있는 곳에서만"이라는 뜻입니다. 언리얼 엔진 과정 Chapter 24에서 캐릭터가 게임모드에 자신을 등록할 때 `nullptr` 확인을 넣어 둔 덕분에 클라이언트에서는 등록만 건너뛰고 오류가 나지 않습니다.
- 게임 스테이트와 플레이어 스테이트는 모든 컴퓨터에 있습니다. 서버의 원본이 복제되어 오기 때문입니다. 클라이언트에서 `GetWorld()->GetGameState()`는 `nullptr`이 아닙니다(아직 도착하기 전인 시작 직후만 빼고).
- 플레이어 컨트롤러는 서버와 그 플레이어의 컴퓨터, 두 곳에만 있습니다. 서버에는 모든 플레이어의 컨트롤러가 있지만 클라이언트에는 자기 것 하나뿐입니다. 그래서 클라이언트에서 다른 플레이어의 정보를 읽으려면 컨트롤러가 아니라 플레이어 스테이트나 폰을 봅니다.
- HUD와 위젯은 복제되지 않습니다. 각 컴퓨터가 자기 플레이어의 것만 직접 만듭니다. 서버에는 호스트의 위젯만 있고, 클라이언트 몫의 위젯은 서버에 없습니다.

클라이언트가 규칙에 관한 값을 읽어야 할 때는 게임모드가 그 값을 **게임 스테이트**(Game State)에 적어 두고, 게임 스테이트가 복제해 줍니다. 게임모드는 규칙을 집행하는 심판이고, 게임 스테이트는 모두가 볼 수 있게 걸어 둔 전광판입니다.

```text
서버: 게임모드가 규칙대로 값을 바꾼다 → 게임 스테이트에 적는다
      → 복제 → 모든 클라이언트의 게임 스테이트 복사본 → 각자의 위젯이 읽는다
```

표가 맞는지 컨트롤러 로그로 확인합니다. 언리얼 엔진 과정 Chapter 25의 `AMyPlayerController::BeginPlay`에 한 줄을 넣습니다.

```cpp
// MyPlayerController.cpp — BeginPlay 안, Super::BeginPlay() 아래
PLOG(Warning, TEXT("[%s] %s IsLocalController=%s"),
	GetNetModeText(GetNetMode()),
	*GetName(),
	IsLocalController() ? TEXT("true") : TEXT("false"));
```

#### 코드 해석

- `MyPlayerController.cpp`는 Chapter 18에서 이미 `Practice.h`를 포함했으므로 `GetNetModeText`를 바로 쓸 수 있습니다.
- 컨트롤러의 `BeginPlay`는 컨트롤러가 있는 컴퓨터에서만 불립니다. 그래서 줄 수를 세면 컨트롤러가 어디에 몇 개 있는지 알 수 있습니다.

플레이어 수 2, 리슨 서버로 플레이로 실행하고 출력 로그 검색 칸에 `IsLocalController`를 입력합니다.

| 넷 모드 | 컨트롤러 | IsLocalController |
|---|---|---|
| `ListenServer` | 호스트의 컨트롤러 | true |
| `ListenServer` | 클라이언트의 컨트롤러 | false |
| `Client` | 클라이언트의 컨트롤러 | true |

`[ListenServer]` 두 줄, `[Client]` 한 줄이 찍히면 성공입니다. 클라이언트 창에는 호스트의 컨트롤러가 없으므로 `[Client]` 줄은 하나뿐입니다. 서버의 클라이언트 컨트롤러가 `false`이기 때문에 Chapter 25의 HUD 코드가 서버에서 클라이언트 몫의 위젯을 만들지 않습니다.

`UGameplayStatics::GetPlayerController(this, 0)`도 같은 이유로 조심해서 씁니다. 이 함수는 "이 컴퓨터의 첫 번째 플레이어 컨트롤러"를 돌려주므로, 호스트 창에서는 호스트의 것, 클라이언트 창에서는 그 클라이언트의 것입니다. 서버에서 "맞은 사람의 컨트롤러"를 찾을 때 이 함수를 쓰면 언제나 호스트의 컨트롤러가 나옵니다. 그럴 때는 폰의 `GetController()`를 씁니다.

### 04-5 게임 스테이트에 남은 시간 두기

04-4의 기준을 경기 남은 시간에 적용해 봅니다. 남은 시간을 게임모드의 변수로만 두면 서버에서는 잘 줄어들지만 클라이언트에는 게임모드가 없으므로 클라이언트 창의 화면에 띄울 방법이 없습니다. 시간을 줄이는 것은 규칙이므로 게임모드가 하고, 값은 모두가 봐야 하므로 게임 스테이트에 둡니다.

| 할 일 | 맡는 클래스 | 실행되는 곳 |
|---|---|---|
| 1초마다 남은 시간을 1 줄인다 | 게임모드 `AMyGameMode` | 서버 |
| 남은 시간 값을 가지고 복제한다 | 게임 스테이트 `AMyGameState` | 서버(원본), 모든 클라이언트(복사본) |
| 남은 시간을 화면에 그린다 (Chapter 07) | 위젯 | 각 플레이어의 컴퓨터 |

1. 에디터 메뉴에서 **툴 → 새 C++ 클래스**를 누른다.
2. 부모 클래스 목록에서 **Game State Base**를 고르고 **다음**을 누른다.
3. 이름을 `MyGameState`로 짓고 **클래스 생성**을 누른다.

부모로 **Game State Base**를 골라야 합니다. 목록에는 **Game State**도 있을 수 있는데, 그것은 `AGameMode`와 짝을 이루는 클래스입니다. 언리얼 엔진 과정 Chapter 18에서 `AMyGameMode`를 `AGameModeBase`로 만들었으므로 게임 스테이트도 `AGameStateBase`를 상속해야 합니다. 둘을 섞으면 플레이할 때 출력 로그에 함께 쓸 수 없다는 오류가 찍히고 게임 흐름이 제대로 돌지 않습니다.

```cpp
// MyGameState.h 의 클래스 안
public:
	virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const override;

	void SetRemainingSeconds(int32 NewSeconds) { RemainingSeconds = NewSeconds; }

	UFUNCTION(BlueprintPure, Category = Match)
	int32 GetRemainingSeconds() const { return RemainingSeconds; }

private:
	UPROPERTY(Replicated)
	int32 RemainingSeconds = 0;
```

```cpp
// MyGameState.cpp
#include "MyGameState.h"
#include "Net/UnrealNetwork.h"

void AMyGameState::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
	Super::GetLifetimeReplicatedProps(OutLifetimeProps);
	DOREPLIFETIME(AMyGameState, RemainingSeconds);
}
```

#### 코드 해석

- 게임 스테이트 액터는 처음부터 복제가 켜져 있습니다. 그래서 Chapter 01의 액터처럼 생성자에서 `bReplicates = true`를 따로 쓰지 않아도 됩니다. 변수에 `Replicated`를 붙이고 `DOREPLIFETIME`으로 등록하기만 하면 됩니다.
- `GetLifetimeReplicatedProps`를 헤더에 선언하고 `.cpp`에 정의해야 `DOREPLIFETIME`을 쓸 자리가 생깁니다. `DOREPLIFETIME` 줄을 빼면 빌드는 되지만 값이 클라이언트로 가지 않아, 서버 창에서만 숫자가 줄고 클라이언트 창은 `0`에 머뭅니다.
- `Net/UnrealNetwork.h`는 `DOREPLIFETIME` 매크로가 선언된 헤더입니다. Chapter 02에서 체력 컴포넌트에 넣은 것과 같습니다.
- `RemainingSeconds`는 `private`에 두고 함수로만 읽고 쓰게 했습니다. 바깥에서 값을 직접 바꾸는 코드가 여기저기 생기는 것을 막습니다.
- `BlueprintPure`는 값을 읽기만 하는 함수를 블루프린트에 노출하는 지정자입니다. 실행 핀 없이 값 핀만 있는 노드가 됩니다. Chapter 07에서 위젯이 이 함수로 남은 시간을 읽습니다.
- `SetRemainingSeconds`는 서버의 게임모드만 호출합니다. 클라이언트가 이 함수를 부르면 자기 복사본만 바뀌고, 서버 값이 다음에 바뀌어 복제될 때 덮어써집니다. 값의 주인은 언제나 서버입니다.

게임모드가 이 클래스를 쓰도록 생성자에 한 줄을 추가합니다.

```cpp
// MyGameMode.cpp
#include "MyGameState.h"

// 생성자 안
GameStateClass = AMyGameState::StaticClass();
```

#### 코드 해석

- `GameStateClass`는 언리얼 엔진 과정 Chapter 18의 표에 있던 **게임 스테이트 클래스** 칸입니다. Chapter 24에서 `PlayerStateClass`를 지정한 것과 같은 방법입니다.
- 이 줄을 빼면 엔진 기본 `AGameStateBase`가 만들어지므로, 뒤에서 `GetGameState<AMyGameState>()`가 `nullptr`을 돌려줍니다.

빌드한 뒤 `BP_MyGameMode`를 열어 디테일 패널의 **게임 스테이트 클래스**가 `MyGameState`로 보이면 성공입니다. 예전에 블루프린트에서 이 칸을 직접 바꾼 적이 있으면 C++ 값 대신 그 값이 남아 있으므로, 그때는 칸 옆의 되돌리기 화살표를 눌러 C++ 기본값으로 돌립니다.

### 04-6 타이머로 1초마다 줄이기

1초마다 값을 줄이려면 `Tick`에서 `DeltaTime`을 더해 가며 1초가 됐는지 직접 세는 방법도 있지만, 엔진의 **타이머**(Timer)를 쓰면 더 간단합니다. 타이머는 "몇 초 뒤에 이 함수를 불러 줘"라고 엔진에 맡겨 두는 기능입니다. 언리얼 엔진 과정 Chapter 24에서 피격 플래시를 `Tick` 대신 `FlashTimerHandle` 타이머로 만든 것과 같은 생각입니다. 1초에 한 번만 할 일을 1초에 60번 확인할 필요가 없습니다.

`AMyGameMode`에는 아직 `BeginPlay`가 없으므로 새로 재정의합니다. `MaxKillScore`, `OnCharacterDead` 같은 Chapter 24와 29의 코드는 그대로 두고 아래 내용만 더합니다.

```cpp
// MyGameMode.h 의 클래스 안
protected:
	virtual void BeginPlay() override;

private:
	void TickMatchTime();

	FTimerHandle MatchTimerHandle;

	UPROPERTY(EditAnywhere, Category = Rule)
	int32 MatchSeconds = 120;
```

```cpp
// MyGameMode.cpp
void AMyGameMode::BeginPlay()
{
	Super::BeginPlay();

	AMyGameState* MyGameState = GetGameState<AMyGameState>();
	if (MyGameState != nullptr)
	{
		MyGameState->SetRemainingSeconds(MatchSeconds);
	}

	GetWorldTimerManager().SetTimer(MatchTimerHandle, this, &AMyGameMode::TickMatchTime, 1.0f, true);
}

void AMyGameMode::TickMatchTime()
{
	AMyGameState* MyGameState = GetGameState<AMyGameState>();
	if (MyGameState == nullptr)
	{
		return;
	}

	const int32 Remaining = MyGameState->GetRemainingSeconds() - 1;
	MyGameState->SetRemainingSeconds(Remaining);

	if (Remaining <= 0)
	{
		GetWorldTimerManager().ClearTimer(MatchTimerHandle);
		PLOG(Warning, TEXT("Time over"));
	}
}
```

#### 코드 해석

- `MatchSeconds`는 한 판의 길이입니다. `EditAnywhere`라서 `BP_MyGameMode`의 디테일 패널에서 바꿀 수 있습니다. Chapter 24의 `MaxKillScore`와 같은 `Rule` 카테고리에 두어 규칙 값끼리 모아 보이게 했습니다.
- `MatchTimerHandle`은 맡겨 둔 타이머를 가리키는 표입니다. 나중에 멈출 때 이 표를 내밀어야 하므로 04-2의 지역 변수와 달리 멤버 변수로 둡니다.
- `GetGameState<타입>()`은 게임모드가 가진 게임 스테이트를 원하는 타입으로 가져옵니다. 게임 스테이트는 게임모드가 `BeginPlay`보다 먼저 만들어 두므로 여기서 읽을 수 있습니다. `GameStateClass`를 지정하지 않았으면 타입이 맞지 않아 `nullptr`이 되므로 검사합니다.
- `SetTimer(핸들, 대상 객체, 함수 주소, 간격, 반복 여부)` 형태입니다. 마지막 `true`로 1초마다 `TickMatchTime`을 계속 부릅니다.
- `TickMatchTime`은 게임 스테이트의 값을 읽어 1을 빼고 다시 적습니다. 값의 원본이 게임 스테이트 한 곳에만 있어서, 게임모드와 게임 스테이트의 숫자가 서로 달라질 일이 없습니다.
- `ClearTimer(핸들)`로 타이머를 멈춥니다. 빼면 `0` 다음에 `-1`, `-2`로 계속 내려갑니다.
- 시간이 다 됐을 때 경기를 끝내는 처리는 Chapter 08에서 넣습니다. 지금은 `Time over` 로그만 남깁니다.

게임모드의 `BeginPlay`는 서버에서만 실행됩니다. 게임모드가 서버에만 있기 때문에 `HasAuthority()` 가드를 따로 쓰지 않아도 됩니다. 남은 시간이 클라이언트까지 가는 흐름은 이렇습니다.

```text
서버: 타이머 1초 → AMyGameMode::TickMatchTime → AMyGameState::RemainingSeconds = 119
      → 복제 → 클라이언트: AMyGameState 복사본의 RemainingSeconds = 119 → 위젯이 읽는다 (Chapter 07)
```

아직 위젯이 없으므로 콘솔 명령으로 두 창의 값을 직접 봅니다. `DisplayAll`은 지정한 클래스의 변수 값을 그 창 화면 위에 계속 띄워 주는 명령입니다.

1. 플레이어 수 2, **Play As Listen Server**로 실행한다.
2. 호스트 창을 클릭하고 `` ` `` 키(숫자 `1` 왼쪽)를 눌러 콘솔을 연 뒤 `DisplayAll MyGameState RemainingSeconds`를 입력하고 `Enter`를 누른다.
3. 클라이언트 창을 클릭하고 같은 명령을 입력한다.

![호스트 창과 클라이언트 창 위쪽에 RemainingSeconds 값이 같은 숫자로 떠 있는 화면: 1 호스트 창의 값, 2 클라이언트 창의 값](./img/04-remaining-seconds-two-windows.png)

두 창 화면에 `RemainingSeconds` 값이 같은 숫자로 1초마다 줄어들면 성공입니다. 값이 `0`이 되면 숫자가 멈추고, 출력 로그에 `Time over`가 한 번 찍힙니다. 이 로그 줄을 보면 함수 이름이 `AMyGameMode::TickMatchTime`이므로 서버에서만 찍혔다는 것을 알 수 있습니다. 끝까지 기다리기 지루하면 `BP_MyGameMode`의 **Match Seconds**를 `5`로 낮춰 시험한 뒤 `120`으로 되돌립니다.

지연이 있을 때의 모습도 보고 싶으면 네트워크 에뮬레이션을 켭니다. 재생 버튼 옆 점 세 개 메뉴의 **고급 세팅**에서 멀티플레이어 옵션의 **네트워크 에뮬레이션 활성화**(Enable Network Emulation)를 켜고 프로필을 **Bad**로 고른 뒤 다시 실행합니다. 클라이언트 창의 숫자가 호스트 창보다 조금 늦게 바뀌지만, 건너뛰거나 거꾸로 가지 않고 같은 순서로 줄어들면 정상입니다. 클라이언트는 스스로 시간을 세지 않고 서버가 보낸 값을 받아 보여 주기만 하기 때문입니다. 확인한 뒤에는 다시 꺼 둡니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 호스트 창 숫자는 줄지만 클라이언트 창은 `0`에 머문다 | `DOREPLIFETIME` 줄이 없거나 `GetLifetimeReplicatedProps`를 선언하지 않았다 | 04-5의 `MyGameState.cpp`와 헤더를 다시 본다 |
| 두 창 모두 `DisplayAll`에 아무것도 뜨지 않는다 | 게임 스테이트가 `AMyGameState`가 아니다 | `GameStateClass` 줄과 `BP_MyGameMode`의 **게임 스테이트 클래스** 칸, 월드 세팅의 게임 모드 오버라이드를 본다 |
| 두 창 모두 `120`에서 줄지 않는다 | 타이머가 켜지지 않았다 | `BeginPlay`에 `SetTimer` 줄이 있는지, 마지막 값이 `true`인지 본다 |

### 04-7 책임을 어디에 둘지 정하는 기준

남은 시간을 넣으면서 쓴 판단을 정리하면, 기능을 새로 넣을 때마다 세 가지를 차례로 묻게 됩니다.

1. 이 값을 **바꾸는** 것은 결과에 영향을 주는가? 그렇다면 서버에서만 바꾼다(게임모드, 또는 `HasAuthority()` 아래의 코드).
2. 이 값을 **누가 봐야** 하는가? 모두가 같은 값을 봐야 하면 게임 스테이트, 플레이어마다 따로 있고 남도 봐야 하면 플레이어 스테이트, 몸에 붙은 값이면 폰이나 폰의 컴포넌트.
3. 이 값을 **어디에 그리는가**? 그 플레이어의 화면이면 그 컴퓨터의 플레이어 컨트롤러가 띄운 위젯이 2번의 클래스에서 읽는다.

| 넣으려는 것 | 둘 곳 | 실행되는 곳 | 이유 |
|---|---|---|---|
| 점수 올리기, 승패 판정, 남은 시간 줄이기 | 게임모드 `AMyGameMode` | 서버 | 규칙은 서버만 집행한다 |
| 남은 시간, 경기가 끝났는지 | 게임 스테이트 `AMyGameState` | 서버(원본) → 모든 클라이언트(복사본) | 모두가 같은 값을 봐야 한다 |
| 처치 점수, 플레이어 이름 | 플레이어 스테이트 `AMyPlayerState` | 서버(원본) → 모든 클라이언트(복사본) | 플레이어마다 있고 남도 봐야 한다 |
| 체력 | 폰의 컴포넌트 `UHealthComponent` | 서버(원본) → 모든 클라이언트(복사본) | 몸에 붙은 값이다 |
| 입력, 카메라 | 폰 `AMyCharacter`, `IsLocallyControlled()` 아래 | 조종하는 사람의 컴퓨터 | 그 사람만 조작한다 |
| 체력바, 결과 화면 | 플레이어 컨트롤러가 띄우는 위젯 | 그 플레이어의 컴퓨터 | 그 플레이어의 화면에만 필요하다 |

위젯이 게임모드에서 직접 값을 읽게 만들면 호스트 창에서만 동작합니다. 위젯은 언제나 2번 줄의 복제되는 클래스(게임 스테이트, 플레이어 스테이트, 폰)에서 읽습니다.

### 04-8 따라하기 — 역할별 책임 분리

1. 툴바 재생 버튼 옆 점 세 개 메뉴에서 **플레이어 수**를 `2`, **넷 모드**를 **Play As Listen Server**로 바꾼다.
2. Chapter 01의 `GetNetModeText`를 `MyCharacter.cpp`에서 지우고, `#include "Engine/EngineBaseTypes.h"`와 함께 `Practice.h`에 `inline` 함수로 옮긴다.
3. `AMyCharacter`에 `LogNetInfo`를 만들고, `BeginPlay` 끝에서 2초 뒤 한 번 부르는 타이머를 건다.
4. 빌드하고 실행해 출력 로그 검색 칸에 `LogNetInfo`를 넣는다. 네 줄을 04-2의 표와 비교한다.
5. `AMyPlayerController::BeginPlay`에 `IsLocalController` 로그를 넣고, `[ListenServer]` 두 줄과 `[Client]` 한 줄이 찍히는지 확인한다.
6. **툴 → 새 C++ 클래스**에서 **Game State Base**를 부모로 `MyGameState`를 만들고, `RemainingSeconds`를 복제하도록 작성한다.
7. `AMyGameMode` 생성자에 `GameStateClass = AMyGameState::StaticClass();`를 넣고, `BP_MyGameMode`의 **게임 스테이트 클래스**가 `MyGameState`인지 확인한다.
8. `AMyGameMode`에 `BeginPlay`, `TickMatchTime`, `MatchTimerHandle`, `MatchSeconds`를 추가한다.
9. 실행한 뒤 두 창 각각에서 콘솔에 `DisplayAll MyGameState RemainingSeconds`를 입력해 같은 숫자가 1초마다 줄어드는지 확인한다.
10. `BP_MyGameMode`의 **Match Seconds**를 `5`로 낮춰 `0`에서 멈추고 `Time over`가 한 번만 찍히는지 확인한 뒤 `120`으로 되돌린다.
11. 확인이 끝나면 캐릭터의 롤 로그 타이머와 컨트롤러 로그를 지운다. `Practice.h`로 옮긴 `GetNetModeText`는 뒤 장에서 로그를 찍을 때도 쓸 수 있으므로 남겨 둔다.
12. 프로젝트 코드에서 `GetAuthGameMode`를 검색해, 호출하는 곳마다 `nullptr` 확인이 있는지 점검한다.
13. 지금까지 만든 기능을 04-7의 표에 맞춰 분류하고, 자리가 맞지 않는 것이 있으면 적어 둔다.

롤 로그 네 줄이 표와 같고 두 창의 남은 시간이 함께 줄어들면 이 장을 마친 것입니다. Chapter 05에서는 롤 표의 오토노머스 프록시와 시뮬레이티드 프록시가 캐릭터 이동을 어떻게 나누어 맡는지 보고, 달리기와 대시를 서버와 맞춥니다.

## 연습문제

### 1. 클라이언트 창의 롤

04-2의 롤 로그에서 `[Client]` 넷 모드로 찍힌 호스트 캐릭터의 줄을 떠올리세요. Local과 Remote에 각각 어떤 롤이 찍히는지 쓰고, 클라이언트가 이 캐릭터를 직접 움직이지 않는 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

Local은 `ROLE_SimulatedProxy`, Remote는 `ROLE_Authority`입니다. 클라이언트에 있는 호스트 캐릭터는 서버가 보내 주는 위치를 따라 그리기만 하는 복사본이고, 이 캐릭터의 원본과 조종 권한은 서버(호스트)에 있기 때문입니다.

</details>

### 2. 이 코드를 클라이언트에서 부르면

언리얼 엔진 과정 Chapter 24에서 캐릭터의 `BeginPlay`에 넣은 등록 코드에서 `nullptr` 검사를 지워 아래처럼 만들고, 플레이어 수 2, 리슨 서버로 실행했습니다. 어느 창에서 무슨 일이 생기는지 쓰고, 클라이언트에서는 등록을 건너뛰어도 점수 계산에 문제가 없는 이유를 한 문장으로 쓰세요.

```cpp
AMyGameMode* GameMode = Cast<AMyGameMode>(GetWorld()->GetAuthGameMode());
GameMode->RegisterCharacter(this);
```

<details>
<summary>정답</summary>

호스트 창에서는 게임모드가 있으므로 정상으로 등록됩니다. 클라이언트에는 게임모드가 없어 `GetAuthGameMode()`가 `nullptr`을 돌려주고, 검사 없이 `nullptr`에 멤버 함수 `RegisterCharacter`를 부르게 됩니다. 이것은 C++에서 결과가 정해지지 않은 동작이라 클라이언트 창이 크래시가 날 수도 있고, 지금 코드처럼 함수가 게임모드의 멤버를 읽지 않으면 크래시 없이 등록만 조용히 빠질 수도 있습니다. 어느 쪽이든 믿고 쓸 수 없는 코드이므로 `nullptr` 검사를 지우면 안 됩니다. 사망 방송을 받아 점수를 올리는 일은 서버의 게임모드가 서버의 캐릭터 원본에서만 하므로, 클라이언트의 복사본은 등록할 필요가 없습니다.

</details>

### 3. 호스트 창에만 뜨는 체력바

언리얼 엔진 과정 Chapter 25의 `AMyPlayerController::BeginPlay`에서 조건을 `if (HasAuthority() && HudClass != nullptr)`로 바꿨습니다. 호스트 창과 클라이언트 창에서 각각 체력바가 어떻게 되는지 쓰고, 원래 조건 `IsLocalController()`가 맞는 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

호스트 창에는 체력바가 뜨고, 클라이언트 창에는 뜨지 않습니다. 서버에서는 호스트와 클라이언트의 컨트롤러가 모두 `HasAuthority()`가 참이라 클라이언트 몫의 컨트롤러로도 위젯을 만들려 하다 실패하고, 클라이언트에서는 자기 컨트롤러가 `HasAuthority()` 거짓이라 아무것도 만들지 않습니다. 위젯은 "이 컴퓨터의 플레이어 것인가"를 물어야 하므로 `IsLocalController()`가 맞습니다.

</details>

### 4. 타이머를 게임 스테이트로 옮기면

04-6의 타이머 코드를 게임모드가 아니라 `AMyGameState::BeginPlay`로 옮기고, `HasAuthority()` 가드 없이 1초마다 `RemainingSeconds`를 1씩 줄이게 했습니다. 클라이언트 창에서 남은 시간이 어떻게 보일지 결과와 이유를 쓰세요.

<details>
<summary>정답</summary>

게임 스테이트는 모든 컴퓨터에 있으므로 클라이언트에서도 타이머가 돌아 자기 복사본을 따로 줄입니다. 서버 값이 바뀌어 복제될 때마다 클라이언트 값이 서버 값으로 덮였다가 다시 혼자 줄어들기 때문에, 숫자가 1씩 튀거나 호스트 창과 잠깐씩 어긋납니다. 게임 스테이트에 둔다면 `HasAuthority()`일 때만 타이머를 켜야 하고, 규칙이므로 게임모드에 두는 편이 더 분명합니다.

</details>

### 5. 클라이언트에서 만든 액터의 오소리티

클라이언트가 자기 컴퓨터에서만 `SpawnActor`로 복제하지 않는 효과 액터를 만들었습니다. 그 액터 안에서 `HasAuthority()`는 클라이언트 창에서 참과 거짓 중 무엇을 돌려주는지 쓰고, "이 프로그램이 서버인가"를 확인하려면 무엇을 써야 하는지 쓰세요.

<details>
<summary>정답</summary>

참을 돌려줍니다. 그 액터의 원본이 그 클라이언트에만 있으므로 클라이언트에서 로컬 롤이 `ROLE_Authority`입니다. 프로그램이 서버인지 확인하려면 `GetNetMode() != NM_Client`처럼 넷 모드를 봅니다.

</details>

---

[<< 이전 문서](./03-combat-replication.md) / [다음 문서 >>](./05-character-movement-replication.md)

[상위 문서로 돌아가기](./README.md)
