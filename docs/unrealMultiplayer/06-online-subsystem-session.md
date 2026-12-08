# Chapter 06 온라인 서브시스템과 세션

> 이 장은 Chapter 05를 마친 뒤 합니다. 언리얼 엔진 과정 Chapter 18의 `PLOG` 매크로와 월드 세팅의 게임모드 오버라이드, Chapter 22의 `AddUObject`, Chapter 25의 `Build.cs` 모듈 추가를 씁니다.

## 학습 목표

- 온라인 서브시스템이 왜 필요한지 설명하고, NULL과 스팀 서브시스템의 차이를 구분할 수 있다.
- 게임 인스턴스에 세션 인터페이스를 준비하고 완료 델리게이트를 등록할 수 있다.
- 세션 생성·검색·참가·소멸을 "요청 → 완료 델리게이트 → 결과" 순서로 구현할 수 있다.
- `ServerTravel`과 `ClientTravel`로 호스트와 참가자를 같은 게임 레벨에 모을 수 있다.
- 로비 위젯의 버튼에 세션 함수를 연결하고 창 두 개로 방 만들기와 참가를 시험할 수 있다.

## 본문

### 06-1 온라인 서비스와 온라인 서브시스템

Chapter 01에서는 넷 모드를 **Play As Listen Server**로 두기만 하면 에디터가 창 두 개를 자동으로 연결해 주었습니다. 두 번째 창은 처음부터 첫 번째 창의 주소를 알고 있었던 셈입니다. 실제 게임은 그렇지 않습니다. 다른 집에 있는 친구는 내 컴퓨터의 주소를 모르고, 지금 방이 열려 있는지도 모릅니다. 누군가 "지금 열려 있는 방 목록"을 보관하고, 원하는 방의 주소를 알려 주어야 합니다.

이 일은 인터넷 어딘가에 있는 **온라인 서비스**(Online Service)가 합니다. 방 목록 보관 말고도 로그인, 친구 목록, 초대, 업적, 순위표 같은 일을 맡습니다.

온라인 서비스는 여러 회사가 제공합니다. 스팀, 에픽 온라인 서비스, 콘솔 회사들의 서비스가 있고, 서비스마다 함수 이름과 쓰는 방법이 다릅니다. 게임을 스팀과 콘솔에 함께 내려면 서비스마다 코드를 따로 써야 하는 문제가 생깁니다.

**온라인 서브시스템**(Online Subsystem)은 서로 다른 온라인 서비스를 같은 방법으로 쓸 수 있게 감싸 둔 언리얼의 공통 창구입니다. Enhanced Input의 입력 액션이 키보드와 게임패드를 같은 이름으로 감싸 주듯이, 코드는 온라인 서브시스템의 함수만 호출합니다. 실제로 어느 서비스가 쓰일지는 설정 파일 한 줄로 고릅니다.

```text
게임 코드 (UMyGameInstance)
   │  CreateSession, FindSessions, JoinSession ...
   ▼
온라인 서브시스템 (공통 창구, IOnlineSession)
   │  설정 파일의 DefaultPlatformService 값으로 고름
   ├──▶ NULL  : 같은 공유기 안에서 방송으로 방을 찾음
   ├──▶ Steam : 스팀 서버에 방을 등록하고 찾음
   └──▶ EOS 등 다른 서비스
```

기능은 **인터페이스**(Interface) 단위로 나뉘어 있습니다.

| 인터페이스 | 담당 |
|---|---|
| `IOnlineIdentity` | 로그인과 계정 정보 |
| `IOnlineSession` | 방 만들기, 검색, 참가, 종료 |
| `IOnlineFriends` | 친구 목록 |
| `IOnlineAchievements` | 업적 |
| `IOnlineLeaderboards` | 순위표 |

아무 서비스도 설정하지 않으면 `NULL`이라는 기본 서브시스템이 쓰입니다. 인터넷 서비스 없이, 같은 공유기에 연결된 컴퓨터끼리 "방 있어요?" 하고 방송해서 서로를 찾습니다. 이런 근거리 연결을 **LAN**(Local Area Network)이라고 합니다. 한 컴퓨터에서 창 두 개를 띄우는 실습도 같은 컴퓨터 안의 LAN으로 취급되므로 `NULL`로 충분합니다. 실습은 `NULL` 서브시스템으로 먼저 성공시킨 뒤 06-9에서 스팀으로 바꾸는 순서로 진행합니다.

공통 창구가 있어도 서비스마다 세부 동작은 조금씩 다릅니다. 예를 들어 스팀은 에디터 안에서는 동작하지 않고, 한 계정으로 자기 방에 참가할 수 없습니다. 문제가 생겼을 때는 쓰고 있는 서비스의 특성을 따로 확인해야 합니다.

### 06-2 세션과 비동기 요청

함께 플레이할 사람들이 모이는 방 하나를 **세션**(Session)이라고 합니다. 세션은 게임 레벨 그 자체가 아니라, 온라인 서비스에 등록된 "이 주소에 이런 방이 열려 있다"는 기록입니다. 세션에 참가했다고 해서 바로 호스트의 레벨에 들어가는 것이 아니라, 세션 기록에서 주소를 받아 그 주소로 따로 이동해야 합니다. 세션 참가와 레벨 접속을 구분하는 것이 세션을 이해하는 핵심입니다.

| 단계 | 누가 | 하는 일 | 요청 함수 |
|---|---|---|---|
| 생성 | 호스트 | 방 이름, 최대 인원, 공개 여부를 정해 방을 등록한다 | `CreateSession` |
| 검색 | 참가자 | 등록된 방 목록을 요청한다 | `FindSessions` |
| 참가 | 참가자 | 목록에서 방을 골라 참가하고 호스트 주소를 받는다 | `JoinSession` |
| 소멸 | 호스트 | 등록한 방을 지운다 | `DestroySession` |

세션 함수는 호출하자마자 결과가 나오지 않습니다. 인터넷 너머의 서비스에 요청을 보내고 답을 기다려야 하기 때문입니다. 답을 기다리는 동안 게임을 멈추면 화면이 몇 초씩 얼어 버리므로, 언리얼은 요청만 보내고 바로 다음 줄로 넘어갑니다. 이렇게 결과를 나중에 받는 호출을 **비동기 호출**(Asynchronous Call)이라고 합니다. 결과는 미리 등록해 둔 **완료 델리게이트**(Complete Delegate)로 옵니다. 언리얼 엔진 과정 Chapter 22에서 몽타주가 끝나면 `OnMontageEnded`가 불리던 것과 같은 방식입니다.

| 요청 함수 | 완료 델리게이트 | 결과로 받는 값 |
|---|---|---|
| `CreateSession` | `OnCreateSessionCompleteDelegates` | 세션 이름, 성공 여부 |
| `FindSessions` | `OnFindSessionsCompleteDelegates` | 성공 여부(결과 목록은 검색 객체 안에) |
| `JoinSession` | `OnJoinSessionCompleteDelegates` | 세션 이름, 결과 코드 |
| `DestroySession` | `OnDestroySessionCompleteDelegates` | 세션 이름, 성공 여부 |

세 단계 흐름을 그림으로 그리면 다음과 같습니다.

```text
① 요청          CreateSession(...) 호출 → 함수는 바로 돌아옴 (true = "요청을 받았다"일 뿐)
                     │
                     │  게임은 계속 진행 (몇 프레임 ~ 몇 초)
                     ▼
② 완료 델리게이트  서비스가 답을 보냄 → 엔진이 OnCreateSessionComplete(이름, bSuccess) 호출
                     │
                     ▼
③ 결과 처리      bSuccess가 참이면 ServerTravel, 거짓이면 오류 표시
```

`CreateSession`이 돌려주는 `bool`은 "요청을 보낼 수 있었다"는 뜻이지 "방이 만들어졌다"는 뜻이 아닙니다. 방이 정말 만들어졌는지는 ②에서만 알 수 있으므로, 방이 있어야 할 수 있는 일(레벨 이동, 목록 표시)은 반드시 ③에 둡니다.

세션 코드는 **각 컴퓨터에서 따로** 실행됩니다. Chapter 01의 리플리케이션과 달리 세션 함수는 네트워크로 복제되지 않습니다. 아직 서로 연결되기 전이기 때문입니다.

| 함수 | 호스트 컴퓨터 | 참가자 컴퓨터 |
|---|---|---|
| `Host` → `CreateSession` | 실행한다 | 실행하지 않는다 |
| `RefreshServerList` → `FindSessions` | 실행하지 않는다 | 실행한다 |
| `Join` → `JoinSession` → `ClientTravel` | 실행하지 않는다 | 실행한다 |
| `ServerTravel` | 실행한다(방 생성 완료 뒤) | 실행하지 않는다 |

방이 만들어지기 전에는 "서버"와 "클라이언트"도 없습니다. 두 창 모두 혼자 도는 스탠드얼론 게임이고, 호스트가 `ServerTravel`로 게임 레벨을 `?listen`으로 여는 순간 리슨 서버가 되며, 참가자가 `ClientTravel`로 접속하는 순간 클라이언트가 됩니다.

### 06-3 게임 인스턴스

세션 코드는 어디에 두어야 할까요? 언리얼 엔진 과정에서 만든 클래스 가운데 먼저 떠오르는 것은 게임모드와 캐릭터지만, 둘 다 맞지 않습니다.

- 게임모드와 캐릭터는 레벨이 바뀌면 사라지고 새로 만들어집니다. 방을 만든 뒤 로비 레벨에서 게임 레벨로 이동하면, 세션 정보와 완료 델리게이트 등록을 들고 있던 객체가 없어져 버립니다. 이동 중에 완료 델리게이트가 오면 받을 객체가 없습니다.
- 게임모드는 서버에만 있습니다(Chapter 01). 참가자 컴퓨터에는 게임모드가 없으므로 참가자의 `FindSessions`, `JoinSession`을 둘 수 없습니다.

**게임 인스턴스**(Game Instance)는 게임 프로그램이 켜질 때 만들어져 꺼질 때까지 유지되는 객체입니다. 레벨이 바뀌어도 사라지지 않고, 서버든 클라이언트든 **실행 중인 프로그램마다 하나씩** 있습니다. 네트워크로 복제되지도 않습니다. 호스트의 게임 인스턴스와 참가자의 게임 인스턴스는 이름만 같은 서로 다른 객체입니다.

| 객체 | 얼마나 사는가 | 어느 컴퓨터에 있는가 | 세션 코드를 두기에 |
|---|---|---|---|
| 게임 인스턴스 | 프로그램 시작부터 끝까지 | 모든 컴퓨터에 하나씩 | 알맞다 |
| 게임모드 | 레벨 하나 동안 | 서버에만 | 레벨 이동 때 사라지고 참가자에게 없다 |
| 플레이어 컨트롤러 | 레벨 하나 동안 | 서버와 소유 클라이언트 | 레벨 이동 때 사라진다 |
| 캐릭터 | 스폰부터 파괴까지 | 서버와 모든 클라이언트 | 죽으면 사라진다 |

게임 인스턴스가 주로 맡는 일은 다음과 같습니다.

| 역할 | 예 |
|---|---|
| 레벨이 바뀌어도 남아야 하는 데이터 보관 | 플레이어 닉네임, 옵션 값, 고른 캐릭터 |
| 네트워크 초기화와 세션 관리 | 온라인 서브시스템 준비, 방 만들기·찾기·참가 |
| 프로그램 시작과 종료 처리 | `Init`, `Shutdown` |

**온라인 모듈 추가하기**

세션 함수는 `OnlineSubsystem` 모듈에 있습니다. 언리얼 엔진 과정 Chapter 25에서 `UMG`를 추가했던 것처럼 `Build.cs`에 적어야 링크 오류가 나지 않습니다.

1. **편집 → 플러그인**에서 `Online Subsystem`을 검색해 **Online Subsystem**과 **Online Subsystem NULL**이 켜져 있는지 확인한다. 꺼져 있으면 켜고 에디터를 다시 시작한다.
2. 에디터를 닫는다.
3. `Source/Practice/Practice.Build.cs`를 열고 모듈 목록 끝에 `"OnlineSubsystem"`과 `"OnlineSubsystemUtils"`를 추가한다.

```csharp
// Practice.Build.cs
PublicDependencyModuleNames.AddRange(new string[] {
	"Core", "CoreUObject", "Engine", "InputCore", "EnhancedInput",
	"UMG",
	"OnlineSubsystem", "OnlineSubsystemUtils"
});
```

`OnlineSubsystem`에는 세션 인터페이스가, `OnlineSubsystemUtils`에는 온라인 기능을 돕는 함수와 LAN 접속용 넷 드라이버가 들어 있습니다. 앞쪽 이름들은 이미 있던 것이니 지우지 말고 끝에 추가만 합니다.

**게임 인스턴스 클래스 만들기**

1. 에디터를 다시 열고 **툴 → 새 C++ 클래스**를 누른다.
2. **모든 클래스**에서 `GameInstance`를 검색해 부모로 고르고 **다음**을 누른다.
3. 이름을 `MyGameInstance`로 하고 **클래스 생성**을 누른다.
4. 만들어진 헤더와 소스를 아래처럼 고친다.

```cpp
// MyGameInstance.h
#pragma once

#include "CoreMinimal.h"
#include "Engine/GameInstance.h"
#include "Interfaces/OnlineSessionInterface.h"
#include "MyGameInstance.generated.h"

UCLASS()
class PRACTICE_API UMyGameInstance : public UGameInstance
{
	GENERATED_BODY()

public:
	virtual void Init() override;

	UFUNCTION(BlueprintCallable, Category = Session)
	void Host();

	UFUNCTION(BlueprintCallable, Category = Session)
	void RefreshServerList();

	UFUNCTION(BlueprintCallable, Category = Session)
	void Join(int32 Index);

private:
	void CreateSession();
	void PrintSessionLog(const FString& Message);

	void OnCreateSessionComplete(FName SessionName, bool bSuccess);
	void OnDestroySessionComplete(FName SessionName, bool bSuccess);
	void OnFindSessionsComplete(bool bSuccess);
	void OnJoinSessionComplete(FName SessionName, EOnJoinSessionCompleteResult::Type Result);

	IOnlineSessionPtr SessionInterface;
	TSharedPtr<class FOnlineSessionSearch> SessionSearch;
};
```

```cpp
// MyGameInstance.cpp
#include "MyGameInstance.h"
#include "Practice.h"
#include "OnlineSubsystem.h"
#include "OnlineSessionSettings.h"
#include "Online/OnlineSessionNames.h"

void UMyGameInstance::Init()
{
	Super::Init();

	IOnlineSubsystem* Subsystem = IOnlineSubsystem::Get();
	if (Subsystem == nullptr)
	{
		PLOG(Error, TEXT("No online subsystem"));
		return;
	}

	PLOG(Warning, TEXT("Subsystem : %s"), *Subsystem->GetSubsystemName().ToString());

	SessionInterface = Subsystem->GetSessionInterface();
	if (SessionInterface.IsValid())
	{
		SessionInterface->OnCreateSessionCompleteDelegates.AddUObject(this, &UMyGameInstance::OnCreateSessionComplete);
		SessionInterface->OnDestroySessionCompleteDelegates.AddUObject(this, &UMyGameInstance::OnDestroySessionComplete);
		SessionInterface->OnFindSessionsCompleteDelegates.AddUObject(this, &UMyGameInstance::OnFindSessionsComplete);
		SessionInterface->OnJoinSessionCompleteDelegates.AddUObject(this, &UMyGameInstance::OnJoinSessionComplete);
	}
}

void UMyGameInstance::PrintSessionLog(const FString& Message)
{
	PLOG(Warning, TEXT("%s"), *Message);

	if (GEngine != nullptr)
	{
		GEngine->AddOnScreenDebugMessage(-1, 5.0f, FColor::Yellow, Message);
	}
}
```

#### 코드 해석

- `Interfaces/OnlineSessionInterface.h`를 헤더에 넣는 이유는 `IOnlineSessionPtr`과 `EOnJoinSessionCompleteResult`를 멤버 선언에 쓰기 때문입니다. 빼면 헤더에서 "정의되지 않은 형식" 오류가 납니다.
- `Init`은 게임 인스턴스가 만들어진 직후, 첫 레벨이 열리기 전에 한 번 호출됩니다. 생성자에서 하지 않는 이유는 생성자가 에디터가 켜질 때 기본값을 만들려고도 불리기 때문입니다(언리얼 엔진 과정 Chapter 17). 온라인 서브시스템은 게임이 실제로 실행될 때 준비해야 합니다.
- `IOnlineSubsystem::Get()`은 설정 파일에서 고른 온라인 서브시스템을 가져옵니다. 이름을 로그로 찍어 지금 `NULL`인지 `STEAM`인지 확인합니다. 스팀으로 바꿨는데 `NULL`이 찍히면 스팀 설정이 적용되지 않은 것입니다(06-9).
- `GetSessionInterface()`로 세션 인터페이스를 얻습니다. `IOnlineSessionPtr`은 이 인터페이스를 가리키는 스마트 포인터 타입이고, `IsValid()`로 비어 있지 않은지 확인합니다. 이후 모든 세션 함수는 이 포인터로 부릅니다.
- 네 개의 완료 델리게이트에 함수를 미리 한 번만 등록해 둡니다. 언리얼 엔진 과정 Chapter 22에서 본 `AddUObject`입니다. 콜백 함수는 블루프린트에서 부를 일이 없으므로 `UFUNCTION()`이 필요 없습니다. `Host`를 누를 때마다 등록하면 같은 함수가 여러 번 등록되어 완료 한 번에 콜백이 두세 번 불립니다.
- `PrintSessionLog`는 출력 로그와 게임 화면 왼쪽 위에 같은 글을 띄웁니다. 06-8에서 창 두 개를 따로 띄워 시험하는데, 그때 각 창에서 무슨 일이 일어났는지 바로 보려는 것입니다. `PLOG`의 호출 위치는 `PrintSessionLog`로 찍히므로, 메시지 글 안에 무슨 단계인지 적습니다. 화면 메시지는 개발용이라 출시용으로 패키징하면 보이지 않습니다. 플레이어에게 보여 줄 상태 문구는 Chapter 07에서 위젯으로 만듭니다.
- `Online/OnlineSessionNames.h`는 06-5에서 쓸 검색 키 `SEARCH_LOBBIES`가 들어 있는 헤더입니다.

**게임 인스턴스 지정하기**

게임 인스턴스는 레벨마다가 아니라 프로젝트에 하나만 지정합니다. 게임모드처럼 월드 세팅에서 고르는 칸이 없습니다.

1. 컴파일한다.
2. **편집 → 프로젝트 세팅 → 맵 & 모드**를 연다.
3. **게임 인스턴스 클래스**를 `MyGameInstance`로 바꾼다.
4. 플레이 버튼을 누르고 출력 로그를 본다.

출력 로그에 `Subsystem : NULL`이 찍히면 성공입니다. 아무것도 찍히지 않으면 3번을 확인합니다. 게임 인스턴스 클래스가 기본값인 `GameInstance`로 남아 있으면 `UMyGameInstance::Init`이 불리지 않습니다.

### 06-4 세션 생성

호스트가 할 일은 두 가지입니다. 온라인 서비스에 방을 등록하고, 등록이 끝나면 게임 레벨을 다른 사람이 들어올 수 있는 상태로 엽니다. 이 두 일은 순서가 정해져 있습니다. 등록에 실패했는데 레벨부터 열면 아무도 찾을 수 없는 방에 혼자 남습니다.

```text
[호스트 창]
방 만들기 버튼 → Host()
   ├─ 이전 세션이 남아 있다 → DestroySession 요청 → OnDestroySessionComplete → CreateSession()
   └─ 남아 있지 않다 ─────────────────────────────────────────────▶ CreateSession()
CreateSession() → 설정을 채워 CreateSession 요청
   → (기다림) → OnCreateSessionComplete(bSuccess)
   → 성공: ServerTravel("/Game/ThirdPerson/Lvl_ThirdPerson?listen") → 호스트가 리슨 서버가 됨
   → 실패: 화면에 실패 메시지
```

`MyGameInstance.cpp`에 아래 함수들을 추가합니다.

```cpp
void UMyGameInstance::Host()
{
	if (!SessionInterface.IsValid())
	{
		return;
	}

	if (SessionInterface->GetNamedSession(NAME_GameSession) != nullptr)
	{
		PrintSessionLog(TEXT("Host: destroying old session"));
		SessionInterface->DestroySession(NAME_GameSession);
	}
	else
	{
		CreateSession();
	}
}

void UMyGameInstance::CreateSession()
{
	const bool bIsLan = (IOnlineSubsystem::Get()->GetSubsystemName() == TEXT("NULL"));

	FOnlineSessionSettings Settings;
	Settings.bIsLANMatch = bIsLan;
	Settings.NumPublicConnections = 4;
	Settings.bShouldAdvertise = true;
	Settings.bUsesPresence = true;
	Settings.bUseLobbiesIfAvailable = true;
	Settings.bAllowJoinInProgress = true;
	Settings.bAllowJoinViaPresence = true;
	Settings.Set(FName(TEXT("ServerName")), FString(TEXT("My Room")),
		EOnlineDataAdvertisementType::ViaOnlineServiceAndPing);

	PrintSessionLog(FString::Printf(TEXT("Host: creating session (LAN=%d)"), bIsLan));
	SessionInterface->CreateSession(0, NAME_GameSession, Settings);
}

void UMyGameInstance::OnDestroySessionComplete(FName SessionName, bool bSuccess)
{
	if (bSuccess)
	{
		CreateSession();
	}
}

void UMyGameInstance::OnCreateSessionComplete(FName SessionName, bool bSuccess)
{
	if (!bSuccess)
	{
		PrintSessionLog(TEXT("Host: CreateSession failed"));
		return;
	}

	PrintSessionLog(TEXT("Host: session created, opening game level"));
	GetWorld()->ServerTravel(TEXT("/Game/ThirdPerson/Lvl_ThirdPerson?listen"));
}
```

#### 코드 해석

`FOnlineSessionSettings`가 방의 설정입니다. 다음 표는 지금 쓰는 값과 그 뜻입니다.

| 변수 | 지금 값 | 의미 | 바꾸거나 빼면 |
|---|---|---|---|
| `bIsLANMatch` | `NULL`이면 참 | 근거리 연결용 방인가 | `NULL`에서는 거짓이어도 `bShouldAdvertise`와 `bAllowJoinViaPresence`가 참이면 LAN으로 방송되어 검색된다. 스팀에서 참이면 인터넷 검색에 안 나온다 |
| `NumPublicConnections` | `4` | 검색으로 들어올 수 있는 최대 인원(호스트 포함) | 다 차면 검색 결과의 남은 자리가 0이 되고 참가가 실패한다 |
| `bShouldAdvertise` | 참 | 검색 목록에 공개할 것인가 | 거짓이면 초대로만 들어올 수 있는 비공개 방이 된다 |
| `bUsesPresence` | 참 | 내 상태(어느 방에 있는지)를 친구에게 보여 줄 것인가 | 스팀 로비는 이 값이 참이어야 만들어진다 |
| `bUseLobbiesIfAvailable` | 참 | 서비스가 로비 기능을 지원하면 로비로 만들 것인가 | 스팀에서 거짓이면 로비가 아닌 게임 서버 방식으로 등록되어, 06-5의 로비 검색에 안 나온다 |
| `bAllowJoinInProgress` | 참 | 게임이 시작된 뒤에도 참가를 받을 것인가 | 거짓이면 세션이 시작 상태가 된 뒤 참가가 거절된다 |
| `bAllowJoinViaPresence` | 참 | 친구 목록에서 "게임 참가"로 들어올 수 있는가 | 거짓이면 스팀 친구 목록으로 참가할 수 없다 |

- `bIsLANMatch`는 서브시스템 이름으로 정합니다. `NULL`은 LAN만 할 수 있으므로 참, 스팀은 인터넷으로 찾아야 하므로 거짓입니다. 이렇게 이름으로 고르면 06-9에서 스팀으로 바꿀 때 코드를 고치지 않아도 됩니다.
- `Settings.Set(키, 값, 공개 범위)`는 방에 직접 정한 정보를 붙입니다. 여기서는 `ServerName`이라는 키로 방 이름을 붙였습니다. 세 번째 값 `ViaOnlineServiceAndPing`은 온라인 서비스 검색과 LAN 검색 양쪽 결과에 이 값을 함께 실어 보내라는 뜻입니다. `DontAdvertise`로 두면 검색하는 쪽에서 방 이름을 꺼낼 수 없습니다.
- `CreateSession(플레이어 번호, 세션 이름, 설정)`으로 생성을 요청합니다. 첫 번째 `0`은 이 컴퓨터의 첫 번째 플레이어(로컬 플레이어 번호)입니다. `NAME_GameSession`은 엔진이 정해 둔 기본 세션 이름으로, 게임모드와 게임 세션 클래스도 이 이름으로 세션을 찾습니다. 다른 이름을 쓰면 접속한 플레이어를 세션에 등록하는 엔진 기능이 이 세션을 찾지 못합니다.
- 같은 이름의 세션이 남아 있으면 새로 만들 수 없고 `OnCreateSessionComplete`가 실패로 옵니다. 방을 만들었다가 로비로 돌아와 다시 만들 때 생기는 일입니다. `Host`는 먼저 `GetNamedSession`으로 확인해, 있으면 없앤 뒤 소멸 완료 델리게이트에서 다시 만듭니다. `DestroySession` 바로 다음 줄에서 `CreateSession`을 부르면 아직 소멸이 끝나지 않아 실패합니다. 06-2의 비동기 규칙 그대로입니다.
- 레벨 이동은 `OnCreateSessionComplete`에서 성공했을 때만 합니다. `ServerTravel`의 뜻과 `?listen`은 06-7에서 따로 설명합니다.

레벨 주소 `/Game/ThirdPerson/Lvl_ThirdPerson`은 언리얼 엔진 과정 Chapter 19부터 써 온 게임 레벨입니다. 다른 레벨을 쓴다면 콘텐츠 브라우저에서 레벨을 우클릭해 **레퍼런스 복사**를 누르고, 작은따옴표 안쪽에서 점(`.`) 앞까지만 씁니다. 경로가 틀리면 방은 만들어졌는데 레벨이 바뀌지 않고, 출력 로그에 패키지를 찾지 못했다는 오류가 찍힙니다.

방 만들기를 누른 창 화면 왼쪽 위에 `Host: creating session (LAN=1)`과 `Host: session created, opening game level`이 차례로 뜨고 `Lvl_ThirdPerson`으로 이동하면 성공입니다.

### 06-5 세션 검색

참가자 창은 호스트의 주소를 모릅니다. 그래서 먼저 "지금 열린 방 목록"을 요청하고, 목록이 도착하면 그중 하나를 고릅니다. 검색도 생성처럼 비동기라 버튼을 누른 순간에는 목록이 비어 있고, 완료 델리게이트가 온 뒤에야 결과를 읽을 수 있습니다.

```text
[참가자 창]
새로고침 버튼 → RefreshServerList()
   → 검색 조건을 담은 FOnlineSessionSearch를 새로 만듦
   → FindSessions 요청 → (기다림, LAN은 1~2초)
   → OnFindSessionsComplete(bSuccess)
   → SessionSearch->SearchResults 배열을 읽어 방 이름·인원 표시
```

```cpp
void UMyGameInstance::RefreshServerList()
{
	if (!SessionInterface.IsValid())
	{
		return;
	}

	SessionSearch = MakeShareable(new FOnlineSessionSearch());
	SessionSearch->bIsLanQuery = (IOnlineSubsystem::Get()->GetSubsystemName() == TEXT("NULL"));
	SessionSearch->MaxSearchResults = 100;
	SessionSearch->QuerySettings.Set(SEARCH_LOBBIES, true, EOnlineComparisonOp::Equals);

	PrintSessionLog(TEXT("Join: searching sessions"));
	SessionInterface->FindSessions(0, SessionSearch.ToSharedRef());
}

void UMyGameInstance::OnFindSessionsComplete(bool bSuccess)
{
	if (!bSuccess || !SessionSearch.IsValid())
	{
		PrintSessionLog(TEXT("Join: search failed"));
		return;
	}

	PrintSessionLog(FString::Printf(TEXT("Join: found %d session(s)"), SessionSearch->SearchResults.Num()));

	for (int32 Index = 0; Index < SessionSearch->SearchResults.Num(); ++Index)
	{
		const FOnlineSessionSearchResult& Result = SessionSearch->SearchResults[Index];

		FString ServerName;
		Result.Session.SessionSettings.Get(FName(TEXT("ServerName")), ServerName);

		const int32 MaxPlayers = Result.Session.SessionSettings.NumPublicConnections;
		const int32 CurrentPlayers = MaxPlayers - Result.Session.NumOpenPublicConnections;

		PrintSessionLog(FString::Printf(TEXT("[%d] %s (%d/%d) host: %s"),
			Index, *ServerName, CurrentPlayers, MaxPlayers, *Result.Session.OwningUserName));
	}
}
```

#### 코드 해석

- `FOnlineSessionSearch`는 검색 조건을 담는 객체이고, 검색이 끝나면 결과도 이 객체의 `SearchResults`에 담깁니다. 요청할 때 넘긴 객체에 결과가 채워지는 구조라서, 완료 델리게이트에서 읽으려면 멤버 변수 `SessionSearch`로 들고 있어야 합니다. 지역 변수로 만들면 함수가 끝날 때 사라져 결과를 읽을 곳이 없습니다.
- `MakeShareable(new ...)`는 새로 만든 객체를 `TSharedPtr`에 넣어 줍니다. `TSharedPtr`은 가리키는 곳이 하나도 없어지면 스스로 메모리를 정리하는 스마트 포인터입니다. `FOnlineSessionSearch`는 `UObject`가 아니어서 가비지 컬렉션 대상이 아니므로 `UPROPERTY` 대신 이 방식으로 관리합니다. 새로고침할 때마다 새 객체를 만들어 넣으면 이전 검색 객체는 자동으로 정리됩니다.
- `bIsLanQuery`는 06-4의 `bIsLANMatch`와 짝입니다. `NULL`의 `FindSessions`는 이 값을 읽지 않고 늘 LAN 검색을 합니다. 스팀에서는 이 값이 검색 방식을 정하므로, 호스트가 인터넷 방(`bIsLANMatch` 거짓)으로 만들었는데 참가자가 LAN 검색을 하면 방은 있는데 검색 결과가 0개로 나옵니다. 그래서 06-4와 같은 규칙으로 서브시스템 이름을 보고 정해 둡니다.
- `MaxSearchResults`는 받아 올 결과 수의 상한입니다. 스팀 테스트 번호 480은 전 세계 개발자가 함께 쓰므로 남의 방이 많이 섞여 나옵니다. 너무 작게 두면 내 방이 목록에 들지 못할 수 있습니다.
- `QuerySettings.Set(SEARCH_LOBBIES, true, ...)`는 "로비로 만든 방만 찾아라"는 조건입니다. 06-4에서 `bUseLobbiesIfAvailable`을 참으로 두었으므로 짝을 맞춥니다. 예전 자료(UE4)에는 같은 자리에 `SEARCH_PRESENCE`가 나오는데, 5.x에서는 `SEARCH_LOBBIES`를 씁니다. `NULL` 서브시스템의 LAN 검색은 이 조건과 관계없이 같은 공유기의 방을 모두 돌려줍니다.
- `FindSessions(플레이어 번호, 검색 객체)`로 검색을 요청합니다. `ToSharedRef()`는 비어 있지 않은 공유 참조로 바꿔 넘기는 변환입니다.
- 완료되면 `SearchResults` 배열을 돕니다. 06-4에서 붙인 `ServerName`을 `SessionSettings.Get`으로 꺼냅니다. 호스트가 `Set`할 때 쓴 키 글자와 한 글자라도 다르면 빈 문자열이 나옵니다.
- `NumOpenPublicConnections`는 남은 자리 수입니다. 최대 인원에서 빼면 현재 인원이 됩니다.
- `OwningUserName`은 방을 만든 사람의 이름입니다. `NULL`에서는 컴퓨터 이름, 스팀에서는 스팀 닉네임이 나옵니다.

호스트 창에서 방을 만든 뒤 참가자 창에서 새로고침을 눌러, 참가자 창 화면에 `Join: found 1 session(s)`와 `[0] My Room`으로 시작하는 줄이 뜨면 성공입니다. 괄호 안 인원 수는 서브시스템이 호스트를 언제 인원에 세느냐에 따라 `0/4`나 `1/4`로 다르게 나올 수 있습니다. 결과가 0개라면 호스트 창이 정말 `Lvl_ThirdPerson`으로 이동했는지, 두 창의 `LAN` 값이 같은지 확인합니다. 지금은 결과를 화면 메시지로만 보여 줍니다. 방 목록을 위젯에 그리는 일은 Chapter 07에서 합니다.

### 06-6 세션 참가

목록에서 방을 골랐다고 끝이 아닙니다. 06-2에서 말했듯 세션 참가는 "이 방의 일원이 되겠다"는 등록일 뿐이고, 참가자 창은 여전히 로비 레벨에 혼자 있습니다. 참가가 완료되면 세션 기록에서 호스트의 접속 주소를 꺼내, 그 주소로 직접 이동해야 비로소 호스트의 게임 레벨에 들어갑니다.

```text
[참가자 창]
참가 버튼 → Join(0)
   → JoinSession 요청 (SearchResults[0]을 넘김)
   → (기다림) → OnJoinSessionComplete(Result)
   → Result가 Success가 아니면 실패 메시지
   → GetResolvedConnectString → "192.168.0.5:7777" 같은 주소
   → ClientTravel(주소) → 호스트의 리슨 서버에 접속
[호스트 창]
   → 접속 요청을 받음 → 게임모드가 참가자의 플레이어 컨트롤러와 캐릭터를 만듦
```

```cpp
void UMyGameInstance::Join(int32 Index)
{
	if (!SessionInterface.IsValid() || !SessionSearch.IsValid())
	{
		return;
	}

	if (!SessionSearch->SearchResults.IsValidIndex(Index))
	{
		return;
	}

	PrintSessionLog(FString::Printf(TEXT("Join: joining session %d"), Index));
	SessionInterface->JoinSession(0, NAME_GameSession, SessionSearch->SearchResults[Index]);
}

void UMyGameInstance::OnJoinSessionComplete(FName SessionName, EOnJoinSessionCompleteResult::Type Result)
{
	if (!SessionInterface.IsValid())
	{
		return;
	}

	if (Result != EOnJoinSessionCompleteResult::Success)
	{
		PrintSessionLog(FString::Printf(TEXT("Join: JoinSession failed (%d)"), static_cast<int32>(Result)));
		return;
	}

	FString Address;
	if (!SessionInterface->GetResolvedConnectString(SessionName, Address))
	{
		PrintSessionLog(TEXT("Join: could not get connect string"));
		return;
	}

	PrintSessionLog(FString::Printf(TEXT("Join: traveling to %s"), *Address));

	APlayerController* PlayerController = GetFirstLocalPlayerController();
	if (PlayerController != nullptr)
	{
		PlayerController->ClientTravel(Address, ETravelType::TRAVEL_Absolute);
	}
}
```

#### 코드 해석

- `IsValidIndex`로 목록 범위를 벗어난 번호를 걸러 냅니다. 검색하지 않고 참가 버튼부터 누르면 `SessionSearch`가 비어 있고, 검색 결과가 0개인데 `0`번을 고르면 범위를 벗어납니다. 이 검사를 빼면 배열 범위 밖을 읽어 엔진이 멈춥니다.
- `JoinSession(플레이어 번호, 세션 이름, 검색 결과)`로 참가를 요청합니다. 두 번째 값은 참가한 세션을 내 컴퓨터에서 부를 이름입니다. 호스트와 같은 `NAME_GameSession`을 써야 엔진의 게임 세션 기능이 이 세션을 찾습니다.
- `Result`는 성공 말고도 방이 꽉 참(`SessionIsFull`), 방이 없어짐(`SessionDoesNotExist`), 이미 같은 이름의 세션에 있음(`AlreadyInSession`) 같은 값을 돌려줍니다. 실패인데 그대로 진행하면 다음 줄의 주소 얻기가 실패해 원인을 알기 어려워지므로, 먼저 결과 코드를 확인해 화면에 찍습니다.
- `GetResolvedConnectString(세션 이름, 주소)`는 참가한 세션 기록에서 호스트의 접속 주소를 글자로 꺼내 줍니다. `NULL`에서는 `192.168.0.5:7777` 같은 IP와 포트, 스팀에서는 `steam.` 으로 시작하는 스팀 주소가 나옵니다.
- `GetFirstLocalPlayerController()`는 이 컴퓨터의 첫 번째 플레이어 컨트롤러입니다. 게임 인스턴스는 레벨에 속하지 않으므로, 레벨을 옮기는 일은 지금 레벨의 플레이어 컨트롤러에게 시킵니다.
- `ClientTravel(주소, 이동 방식)`은 이 클라이언트 한 명만 그 주소의 서버로 이동하는 함수입니다. `TRAVEL_Absolute`는 지금 레벨의 옵션을 이어받지 않고 주소를 처음부터 새로 해석하라는 뜻입니다.

방을 만든 창이 아닌 다른 창에서 참가를 눌렀을 때, 그 창 화면에 `Join: traveling to ...`가 뜨고 호스트와 같은 `Lvl_ThirdPerson`으로 바뀌면 성공입니다. 이때 호스트 창에도 새 캐릭터가 하나 나타납니다.

### 06-7 ServerTravel과 ClientTravel

레벨을 옮기는 함수는 언리얼 엔진 과정 Chapter 24에서 쓴 `OpenLevel`도 있습니다. 혼자 하는 게임에서는 그것으로 충분했지만, 멀티플레이에서는 "누가 옮기고 누가 따라오는가"가 중요해서 함수를 나눠 씁니다.

| 함수 | 누가 호출 | 누가 이동 | 연결은 |
|---|---|---|---|
| `ServerTravel` | 서버(또는 서버가 될 호스트) | 서버와 접속해 있는 모든 클라이언트 | 유지된다. 클라이언트가 서버를 따라온다 |
| `ClientTravel` | 클라이언트 | 그 클라이언트 혼자 | 주소가 서버면 접속하고, 레벨 이름이면 지금 서버와 끊긴다 |
| `OpenLevel` | 아무 컴퓨터 | 호출한 컴퓨터 혼자 | 서버와 끊긴다 |

**`?listen` 옵션**

레벨 주소 뒤에 `?`로 시작하는 글자를 붙이면 레벨을 여는 방법을 정하는 **URL 옵션**(URL Option)이 됩니다. `?listen`은 "이 레벨을 열면서 접속을 기다려라", 즉 리슨 서버로 열라는 뜻입니다. Chapter 01에서 넷 모드를 **Play As Listen Server**로 고르면 에디터가 대신 붙여 주던 옵션입니다.

```text
호스트(스탠드얼론) ── ServerTravel("…/Lvl_ThirdPerson?listen") ──▶ 호스트(리슨 서버, 포트 7777에서 접속 대기)
                                                                         ▲
참가자(스탠드얼론) ── ClientTravel("192.168.0.5:7777") ─────────────────┘ 접속
                                                                  → 참가자(클라이언트)
```

`?listen`을 빼먹으면 호스트는 게임 레벨로 이동하지만 혼자 노는 스탠드얼론 상태입니다. 세션은 등록되어 있어서 참가자의 검색과 참가까지는 성공하는데, `ClientTravel`로 접속하는 순간 받아 줄 서버가 없어 연결에 실패하고 참가자 창은 잠시 뒤 원래 레벨로 돌아갑니다. 참가자 창에서만 문제가 보이므로 원인을 호스트 쪽에서 찾아야 하는 대표적인 실수입니다.

**호스트 창과 참가자 창에서 실행되는 것**

| 단계 | 호스트 창 | 참가자 창 |
|---|---|---|
| 방 만들기 전 | 스탠드얼론, 로비 레벨 | 스탠드얼론, 로비 레벨 |
| `ServerTravel(?listen)` 뒤 | 리슨 서버, 게임 레벨 | 변화 없음 |
| `ClientTravel(주소)` 뒤 | 새 플레이어 접속, 캐릭터 하나 더 생김 | 클라이언트, 게임 레벨 |
| 이후 `ServerTravel`을 또 부르면 | 다음 레벨로 이동 | 서버를 따라 함께 이동 |

방이 열린 뒤에 서버가 `ServerTravel`을 부르면 접속한 클라이언트도 함께 따라옵니다. Chapter 08에서 판을 다시 시작할 때 이 성질을 씁니다. 레벨을 옮기는 동안 연결을 끊지 않고 이어 가는 **심리스 트래블**(Seamless Travel)이라는 방식도 있지만, 에디터 안 플레이에서는 제대로 동작하지 않아 이 과정에서는 기본 방식만 씁니다.

### 06-8 로비 레벨과 버튼 연결

지금까지 만든 `Host`, `RefreshServerList`, `Join`을 누를 화면이 필요합니다. 게임을 켜면 바로 전투 레벨이 아니라 방을 만들거나 찾는 대기 화면이 나와야 하므로, 대기용 **로비 레벨**(Lobby Level)을 따로 만듭니다. 대기 공간과 플레이 공간을 다른 레벨로 나누면 게임모드와 규칙도 각각 다르게 줄 수 있습니다. 로비에서는 캐릭터가 필요 없고 마우스 커서가 보여야 합니다.

세 함수에 `UFUNCTION(BlueprintCallable)`을 붙였으므로 위젯 블루프린트의 버튼에서 바로 부를 수 있습니다. 여기서는 버튼 세 개를 연결하는 데까지만 합니다. 상태 문구와 방 목록 표시는 Chapter 07에서 같은 위젯에 더합니다.

**로비 레벨과 로비 게임모드**

1. **파일 → 새 레벨**에서 **기본**을 골라 레벨을 만들고, `콘텐츠/ThirdPerson` 폴더에 `LobbyMap`으로 저장한다.
2. 콘텐츠 브라우저에서 우클릭 → **블루프린트 클래스**를 누르고 부모로 **Game Mode Base**를 골라 `BP_LobbyGameMode`를 만든다.
3. `BP_LobbyGameMode`를 열어 **디폴트 폰 클래스**를 `없음`으로 바꾸고 컴파일·저장한다.
4. `LobbyMap`을 연 상태에서 **창 → 월드 세팅**을 열고 **게임모드 오버라이드**를 `BP_LobbyGameMode`로 바꾼다.

언리얼 엔진 과정 Chapter 18의 18-7에서 레벨 하나에만 게임모드를 지정했던 방법과 같습니다. 로비 레벨에서 `AMyGameMode`를 쓰면 캐릭터가 스폰되고, Chapter 25에서 만든 `BP_MyPlayerController`가 체력바 HUD를 띄웁니다. 로비 게임모드를 따로 두는 이유입니다.

**로비 위젯**

1. 콘텐츠 브라우저에서 우클릭 → **유저 인터페이스 → 위젯 블루프린트**를 눌러 `WBP_Lobby`를 만든다.
2. 디자이너 탭에서 **Canvas Panel**에 **Vertical Box**를 놓고, 그 안에 **Button** 세 개를 넣는다.
3. 버튼 이름을 `HostButton`, `RefreshButton`, `JoinButton`으로 바꾸고, 각 버튼 안에 **Text**를 넣어 `방 만들기`, `새로고침`, `참가`로 쓴다.
4. 그래프 탭으로 가서 `HostButton`을 고르고 디테일 패널 아래 **On Clicked**의 **+** 버튼을 누른다. 나머지 두 버튼도 같은 방법으로 이벤트를 만든다.
5. 세 이벤트를 아래 노드 구성처럼 잇는다.

<!-- 그림 필요: 06-lobby-session-ui.png — 로비 위젯 디자이너 화면. 번호 1 방 만들기 버튼, 2 새로고침 버튼, 3 참가 버튼이 Vertical Box 안에 세로로 놓인 모습을 표시 -->

```text
On Clicked (HostButton)    → Get Game Instance → Cast To MyGameInstance → Host
On Clicked (RefreshButton) → Get Game Instance → Cast To MyGameInstance → Refresh Server List
On Clicked (JoinButton)    → Get Game Instance → Cast To MyGameInstance → Join (Index = 0)
```

#### 노드 해석

- `Get Game Instance`는 어느 블루프린트에서나 이 컴퓨터의 게임 인스턴스를 돌려줍니다. 돌려주는 형식은 부모인 `GameInstance`라서 `Host` 같은 우리 함수가 보이지 않으므로 `Cast To MyGameInstance`로 바꿉니다.
- 캐스트가 실패하면 06-3에서 프로젝트 세팅의 게임 인스턴스 클래스를 바꾸지 않은 것입니다. 버튼을 눌러도 아무 일이 없다면 캐스트의 **Cast Failed** 핀에 `Print String`을 이어 확인합니다.
- `Join`의 **Index**에는 우선 `0`을 넣어 검색 결과의 첫 번째 방에 참가합니다. 목록에서 방을 골라 그 번호를 넘기는 일은 Chapter 07에서 합니다.
- 세 노드의 이름이 `Refresh Server List`처럼 띄어 써서 보이는 것은 블루프린트가 C++ 함수 이름을 읽기 좋게 바꿔 보여 주기 때문입니다.

**로비 화면 띄우기**

1. `LobbyMap`을 연 상태에서 툴바의 블루프린트 아이콘 → **레벨 블루프린트 열기**를 누른다.
2. **Event BeginPlay**에 `Create Widget`을 잇고 **Class**를 `WBP_Lobby`로 고른 뒤, 반환값을 `Add to Viewport`에 잇는다.
3. `Get Player Controller`를 놓고 그 출력에서 `Set Show Mouse Cursor`(체크)와 `Set Input Mode UI Only`를 차례로 잇는다.
4. **편집 → 프로젝트 세팅 → 맵 & 모드**에서 **게임 기본 맵**을 `LobbyMap`으로 바꾼다. 패키징한 게임이나 스탠드얼론 실행이 로비에서 시작하게 하는 설정이다.

`LobbyMap`에서 플레이해 버튼 세 개가 보이고, 마우스로 누를 수 있으면 성공입니다.

**창 두 개로 시험하기**

Chapter 01처럼 **Play As Listen Server**로 두면 에디터가 두 창을 미리 연결해 버려서 세션 시험이 되지 않습니다. 서로 연결되지 않은 창 두 개가 필요합니다.

1. `LobbyMap`을 연다.
2. 툴바의 재생 버튼 옆 점 세 개 메뉴에서 **플레이어 수**를 `2`, **넷 모드**를 **Play Standalone**으로 둔다.
3. 같은 메뉴 위쪽의 **모드** 목록에서 **독립형 게임**을 고른다. 고르는 즉시 실행된다. 창 두 개가 각각 별도 프로그램으로 뜬다.
4. 첫 번째 창에서 **방 만들기**를 누른다.
5. 두 번째 창에서 **새로고침**을 누르고, 결과가 화면에 뜨면 **참가**를 누른다.

![플레이어 수 2, Play Standalone, 독립형 게임](./img/06-standalone-play-settings.png)

| 순서 | 창 1(호스트) 화면 | 창 2(참가자) 화면 |
|---|---|---|
| 4 | `Host: creating session` → `Host: session created...` → `Lvl_ThirdPerson`으로 바뀜 | 로비 그대로 |
| 5 새로고침 | 변화 없음 | `Join: searching sessions` → `Join: found 1 session(s)` → `[0] My Room ...` |
| 5 참가 | 캐릭터가 하나 더 나타남 | `Join: traveling to ...` → `Lvl_ThirdPerson`으로 바뀌고 호스트 캐릭터가 보임 |

참가 뒤 호스트 창과 참가자 창 양쪽에서 상대 캐릭터가 움직이는 것이 보이면 성공입니다. 이제 두 창의 관계는 Chapter 01의 리슨 서버 플레이와 같습니다.

독립형 게임 창의 로그는 에디터의 출력 로그에 나오지 않습니다. 화면 메시지를 놓쳤다면 프로젝트 폴더의 `Saved/Logs`에 있는 로그 파일에서 `PrintSessionLog`가 남긴 줄을 찾습니다.

**자주 하는 실수**

| 증상 | 어느 창에서 보이는가 | 원인과 고치는 법 |
|---|---|---|
| 버튼을 눌러도 아무 메시지가 없다 | 누른 창 | 게임 인스턴스 클래스가 `MyGameInstance`가 아니다. 프로젝트 세팅을 확인한다 |
| 검색 결과가 0개다 | 참가자 창 | 호스트가 아직 방을 만들지 않았거나, `?listen`으로 이동하기 전이다. 스팀이라면 `bIsLANMatch`와 `bIsLanQuery`가 어긋났을 수 있다 |
| 참가했는데 잠시 뒤 로비로 돌아온다 | 참가자 창 | 호스트의 `ServerTravel` 주소에 `?listen`이 없다. 원인은 호스트 쪽 코드다 |
| 방을 두 번째로 만들 때 실패한다 | 호스트 창 | 이전 세션이 남아 있다. `Host`의 `GetNamedSession` 검사와 `OnDestroySessionComplete` 등록을 확인한다 |
| 완료 메시지가 두 번씩 뜬다 | 누른 창 | 델리게이트를 `Init`이 아닌 곳에서 여러 번 등록했다 |
| 방은 만들어졌는데 레벨이 안 바뀐다 | 호스트 창 | `ServerTravel` 레벨 경로가 틀렸다. 레퍼런스 복사로 경로를 다시 확인한다 |

### 06-9 스팀 온라인 서브시스템 켜기

여기까지는 `NULL` 서브시스템이라 같은 공유기 안에서만 방이 보입니다. 다른 집의 친구와 하려면 인터넷에서 방을 찾을 수 있는 서비스가 필요합니다. 스팀으로 바꾸면 스팀 서버가 방 목록을 보관하고 스팀 친구를 초대할 수 있습니다. 06-4와 06-5에서 서브시스템 이름으로 LAN 여부를 고르게 해 두었으므로 코드는 그대로 두고 설정만 바꿉니다.

| 비교 | `NULL` | 스팀 |
|---|---|---|
| `GetSubsystemName()` 로그 | `NULL` | `STEAM` |
| 방을 찾는 범위 | 같은 공유기(LAN) | 인터넷 전체 |
| 방 목록을 보관하는 곳 | 없음. 호스트가 LAN에 방송한다 | 스팀 서버 |
| `bIsLANMatch` / `bIsLanQuery` | 참 | 거짓 |
| 접속 주소 모양 | `192.168.0.5:7777` 같은 IP와 포트 | `steam.` 으로 시작하는 스팀 주소 |
| 친구 초대, 오버레이 | 없음 | 있음(Shift+Tab) |
| 필요한 것 | 없음 | 스팀 프로그램 실행과 로그인, 앱 번호 |
| 에디터 안 플레이(PIE) | 동작한다 | 동작하지 않는다. `NULL`로 바뀐다 |
| 한 컴퓨터에서 시험 | 창 두 개로 가능 | 불가능. 컴퓨터 두 대와 계정 두 개 |

1. **편집 → 플러그인**에서 **Online Subsystem Steam**을 켜고 에디터를 다시 시작한다.
2. `Practice.Build.cs`의 모듈 목록에 `"OnlineSubsystemSteam"`을 추가한다. 코드에서 스팀 전용 함수를 직접 부르지 않으면 없어도 동작하지만, 나중에 스팀 기능을 쓸 때를 위해 흔히 함께 넣는다.
3. `Config/DefaultEngine.ini`에 아래 내용을 추가한다.

```ini
[/Script/Engine.GameEngine]
+NetDriverDefinitions=(DefName="GameNetDriver",DriverClassName="OnlineSubsystemSteam.SteamNetDriver",DriverClassNameFallback="OnlineSubsystemUtils.IpNetDriver")

[OnlineSubsystem]
DefaultPlatformService=Steam

[OnlineSubsystemSteam]
bEnabled=true
SteamDevAppId=480
bInitServerOnClient=true

[/Script/OnlineSubsystemSteam.SteamNetDriver]
NetConnectionClassName="OnlineSubsystemSteam.SteamNetConnection"
```

| 항목 | 의미 | 빼거나 틀리면 |
|---|---|---|
| `NetDriverDefinitions` | 게임 접속에 쓸 통신 담당(넷 드라이버). 스팀 넷 드라이버를 쓰고, 안 되면 보통의 IP 넷 드라이버를 쓴다 | 스팀 주소(`steam.`)로 `ClientTravel`해도 접속하지 못한다 |
| `DefaultPlatformService` | 사용할 온라인 서비스. 지정하지 않으면 `NULL` | 로그에 계속 `NULL`이 찍힌다 |
| `bEnabled` | 스팀 서브시스템을 켠다 | 거짓이면 `NULL`로 돌아간다 |
| `SteamDevAppId` | 스팀이 게임마다 부여하는 번호 | 없으면 스팀 초기화가 실패한다 |
| `bInitServerOnClient` | 리슨 서버를 여는 클라이언트에서도 스팀 서버 기능을 준비한다 | 호스트가 방을 만든 뒤 참가가 실패할 수 있다 |

`480`은 스팀이 개발 테스트용으로 열어 둔 번호(Spacewar)입니다. 전 세계 개발자가 같은 번호를 쓰므로 검색하면 남의 방도 섞여 나옵니다. 06-5에서 붙인 `ServerName` 값으로 내 방을 구분합니다. 실제로 출시할 게임은 스팀의 개발자 사이트인 스팀웍스에 게임을 등록하고 받은 번호로 바꿔야 합니다. 에픽 온라인 서비스를 쓴다면 해당 플러그인을 켜고 `DefaultPlatformService`를 그 서비스 이름으로 바꾸는 식으로 같은 흐름을 따릅니다.

**스팀으로 시험하기**

스팀 서브시스템은 에디터 안에서 플레이할 때는 동작하지 않습니다.

1. 스팀 프로그램을 켜고 로그인한다.
2. 06-8처럼 **독립형 게임**으로 실행하거나, 패키징한 실행 파일을 실행한다.
3. 화면 오른쪽 아래에 스팀 오버레이 알림이 뜨는지, 로그에 `Subsystem : STEAM`이 찍히는지 본다.
4. 다른 컴퓨터, 다른 스팀 계정에서 같은 방법으로 실행해 **새로고침**과 **참가**를 누른다.

스팀 오버레이 알림이 뜨고 `Subsystem : STEAM`이 찍히면 스팀 설정은 성공입니다. 두 컴퓨터가 같은 `Lvl_ThirdPerson`에서 서로의 캐릭터를 보면 인터넷 참가까지 성공입니다. 스팀 계정 하나로는 한 컴퓨터에서 방을 만들고 스스로 참가하는 시험을 할 수 없으므로, 컴퓨터 두 대와 계정 두 개가 필요합니다. 컴퓨터가 한 대뿐이라면 `DefaultPlatformService=Null`로 바꿔 06-8의 LAN 시험으로 돌아갑니다.

| 증상 | 원인 |
|---|---|
| 로그에 `NULL`이 찍힌다 | 에디터 안에서 플레이했거나, 스팀 프로그램이 꺼져 있거나, 플러그인이나 `DefaultEngine.ini` 설정이 빠졌다 |
| 스팀은 켜졌는데 검색 결과에 내 방이 없다 | 두 컴퓨터의 스팀 다운로드 지역이 다르면 480 번호에서 서로 안 보이는 일이 있다. 스팀 설정의 다운로드 지역을 같게 맞춘다 |
| 같은 계정으로 참가하면 실패한다 | 스팀은 같은 계정끼리 참가할 수 없다. 계정 두 개가 필요하다 |

### 06-10 따라하기 — 세션 생성과 참가

1. **편집 → 플러그인**에서 **Online Subsystem**과 **Online Subsystem NULL**이 켜져 있는지 확인하고, `Practice.Build.cs`에 `"OnlineSubsystem"`, `"OnlineSubsystemUtils"`를 추가한다.
2. **툴 → 새 C++ 클래스**로 부모가 `GameInstance`인 `MyGameInstance`를 만들고, `Init`에서 세션 인터페이스를 얻어 완료 델리게이트 네 개를 등록한다. `PrintSessionLog`도 만든다.
3. **프로젝트 세팅 → 맵 & 모드 → 게임 인스턴스 클래스**를 `MyGameInstance`로 바꾸고, 플레이해 출력 로그에 `Subsystem : NULL`이 찍히는지 확인한다.
4. `Host`, `CreateSession`, `OnDestroySessionComplete`, `OnCreateSessionComplete`를 구현한다. 방 만들기에 성공하면 `ServerTravel("/Game/ThirdPerson/Lvl_ThirdPerson?listen")`으로 이동한다.
5. `RefreshServerList`, `OnFindSessionsComplete`를 구현한다. `bIsLanQuery`와 `SEARCH_LOBBIES` 조건을 호스트 설정과 맞춘다.
6. `Join`, `OnJoinSessionComplete`를 구현한다. 결과 코드를 확인하고 `GetResolvedConnectString`으로 받은 주소로 `ClientTravel`한다.
7. `LobbyMap` 레벨과 디폴트 폰이 없는 `BP_LobbyGameMode`를 만들어 월드 세팅의 게임모드 오버라이드에 지정한다.
8. `WBP_Lobby`에 방 만들기·새로고침·참가 버튼을 놓고 **On Clicked**에서 `Get Game Instance` → `Cast To MyGameInstance` → `Host` / `Refresh Server List` / `Join(0)`을 부른다.
9. `LobbyMap`의 레벨 블루프린트 **Event BeginPlay**에서 `WBP_Lobby`를 화면에 올리고 마우스 커서를 보이게 한다. **게임 기본 맵**을 `LobbyMap`으로 바꾼다.
10. 플레이어 수 `2`, 넷 모드 **Play Standalone**, 실행 방식 **독립형 게임**으로 실행한다. 창 1에서 방 만들기, 창 2에서 새로고침과 참가를 누른다.
11. 호스트 창과 참가자 창 양쪽에서 상대 캐릭터가 보이는지 확인한다.
12. 컴퓨터 두 대와 스팀 계정 두 개가 있으면 `DefaultEngine.ini`에 스팀 설정을 추가하고 스탠드얼론으로 실행해 로그가 `Subsystem : STEAM`으로 바뀌는지 확인한다.

호스트와 참가자가 같은 게임 레벨에 모였습니다. Chapter 02부터 Chapter 05까지 고친 체력, 전투, 이동은 세션으로 모인 창에서도 그대로 맞게 보입니다. 다음 장에서는 로비 화면에 세션 진행 상황과 방 목록을 띄우고, 처치 점수를 모든 창에 똑같이 보이게 합니다.

## 연습문제

### 1. 세션 코드를 둘 곳

친구가 세션 코드를 `AMyGameMode`에 옮기자고 합니다. 이렇게 하면 문제가 되는 이유 두 가지를 쓰세요. 하나는 레벨 이동, 하나는 참가자 컴퓨터와 관련된 이유입니다.

<details>
<summary>정답</summary>

첫째, 게임모드는 레벨이 바뀌면 사라지고 새로 만들어지므로, `ServerTravel`로 게임 레벨에 가는 동안 세션 정보와 델리게이트 등록이 함께 사라집니다. 둘째, 게임모드는 서버에만 있으므로 참가자 컴퓨터에는 게임모드가 없어 `FindSessions`와 `JoinSession`을 부를 곳이 없습니다. 게임 인스턴스는 모든 컴퓨터에 하나씩, 프로그램이 꺼질 때까지 있습니다.

</details>

### 2. 바로 이동하면

`CreateSession`을 부른 바로 다음 줄에서 `ServerTravel`을 부르도록 고쳤습니다. 스팀 프로그램이 꺼져 있어 방 등록이 실패하는 상황에서 호스트 창과 참가자 창에 각각 무엇이 보이는지 쓰고, 완료 델리게이트에서 이동해야 하는 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

호스트 창은 방 등록 결과와 관계없이 게임 레벨로 이동하므로 겉보기에는 정상이고, 실패 메시지도 뜨지 않습니다. 참가자 창은 새로고침해도 방이 검색되지 않습니다. 호스트는 아무도 찾을 수 없는 방에서 혼자 기다리게 됩니다. `CreateSession`은 요청만 보내고 바로 돌아오므로, 방이 정말 만들어졌는지는 `OnCreateSessionComplete`의 `bSuccess`로만 알 수 있어 거기서 이동해야 합니다.

</details>

### 3. 어느 창의 버그인가

참가자 창에서 **참가**를 누르면 `Join: traveling to 192.168.0.5:7777`이 뜨고 잠시 뒤 로비로 돌아옵니다. 호스트 창은 게임 레벨로 잘 이동해 있습니다. 어느 컴퓨터의 어떤 코드를 먼저 확인해야 하는지와 그 이유를 쓰세요.

<details>
<summary>정답</summary>

호스트 컴퓨터의 `OnCreateSessionComplete`에 있는 `ServerTravel` 주소에 `?listen`이 붙어 있는지 확인합니다. 참가자는 세션 참가와 주소 얻기까지 성공했으므로 참가자 코드는 제 역할을 했습니다. `?listen` 없이 열린 호스트 레벨은 접속을 받지 않는 스탠드얼론 상태라서 `ClientTravel`이 연결에 실패합니다. 증상은 참가자 창에서 보이지만 원인은 호스트 쪽에 있습니다.

</details>

### 4. LAN 검색을 끄면

호스트 컴퓨터는 `NULL` 서브시스템인데, 참가자 코드의 `bIsLanQuery`를 실수로 `false`로 고정했습니다. 참가자 창에서 새로고침하면 어떻게 되는지와 이유를 쓰세요.

<details>
<summary>정답</summary>

그대로 `Join: found 1 session(s)`가 뜨고 방이 검색됩니다. `NULL`에는 온라인 목록이 없어서 `FindSessions`가 `bIsLanQuery`를 읽지 않고 늘 같은 공유기의 LAN 방송을 찾기 때문입니다. 이 값이 검색 결과를 바꾸는 것은 스팀처럼 온라인 목록이 있는 서브시스템이고, 그때는 호스트의 `bIsLANMatch`와 짝이 맞아야 합니다.

</details>

### 5. ServerTravel과 ClientTravel

리슨 서버로 두 사람이 게임 중일 때, (가) 서버가 `ServerTravel(TEXT("/Game/ThirdPerson/LobbyMap"))`을 부르는 경우와 (나) 참가자가 자기 플레이어 컨트롤러로 `ClientTravel(TEXT("/Game/ThirdPerson/LobbyMap"), TRAVEL_Absolute)`를 부르는 경우 각각 누가 어디로 가는지 쓰세요.

<details>
<summary>정답</summary>

(가) 서버와 접속한 참가자가 함께 `LobbyMap`으로 이동하고 연결은 유지됩니다. (나) 참가자 혼자 자기 컴퓨터에서 `LobbyMap`을 열고 서버와의 연결이 끊깁니다. 서버 창에서는 참가자의 캐릭터가 사라집니다.

</details>

---

[<< 이전 문서](./05-character-movement-replication.md) / [다음 문서 >>](./07-network-ui-score.md)

[상위 문서로 돌아가기](./README.md)
