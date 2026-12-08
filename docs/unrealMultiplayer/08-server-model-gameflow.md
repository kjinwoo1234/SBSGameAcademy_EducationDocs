# Chapter 08 서버 모델·게임 플로우

> 이 장은 Chapter 07을 마친 뒤 합니다. 언리얼 엔진 과정 Chapter 29의 `EndGame`, `HandlePlayerDefeated`, `ShowResult`, `WBP_Result`와 Chapter 04의 `MyGameState`, 남은 시간 타이머, Chapter 07의 `KillScore` 복제를 씁니다.

## 학습 목표

- 리슨 서버와 데디케이티드 서버의 차이를 표로 비교하고, 코드에서 무엇을 조심해야 하는지 설명할 수 있다.
- 경기 결과를 게임 스테이트 복제와 Client RPC 중 알맞은 쪽으로 각 플레이어에게 알릴 수 있다.
- 처치 점수와 남은 시간으로 경기를 끝내고, 결과 화면을 모든 플레이어의 창에 띄울 수 있다.
- `ServerTravel`로 호스트와 참가자가 함께 새 판을 시작하게 만들 수 있다.
- 접속부터 다시 시작까지의 흐름을 담당 클래스와 함께 정리하고, 리슨 서버로 한 판을 점검할 수 있다.

## 본문

### 08-1 지금까지 만든 것 한눈에 보기

과정의 마지막 장입니다. 언리얼 엔진 과정 Chapter 29에서 혼자 하는 FPS 미니 게임을 완성했고, Chapter 01~07에서 그 게임을 조각조각 네트워크에 맞게 고쳤습니다. 이동, 체력, 공격, 점수는 이제 두 창에서 같게 보입니다. 하지만 **한 판의 시작과 끝**, 곧 결과 화면과 다시 시작은 아직 Chapter 29의 혼자 하는 코드 그대로입니다.

먼저 지금까지 만든 시스템을 모아 보고, 이 장에서 마지막으로 손볼 곳을 정리합니다.

| 시스템 | 만든 장 | 핵심 이름 | 이 장에서 고칠 점 |
|---|---|---|---|
| 여러 창 시험, 복제와 RPC 기초 | Chapter 01 | 넷 모드, `Replicated`, Server·Client·Multicast RPC | 없음. 08-10의 점검에 그대로 쓴다 |
| 체력 | Chapter 02 | `UHealthComponent`의 `CurrentHealth`, `OnRep_CurrentHealth`, 서버에서만 도는 `HandleDeath` | 쓰러진 플레이어에게만 패배를 알리고, 입력은 그 사람 컴퓨터에서 막는다(Client RPC) |
| 발사와 근접 공격 | Chapter 03 | `Server_RequestFire`, `CanFire`, `Server_Attack`, `Multicast_PlayFireFX` | 쓰러진 뒤나 경기가 끝난 뒤의 요청을 서버가 거절한다 |
| 롤과 남은 시간 | Chapter 04 | `MyGameState`의 `RemainingSeconds`, 게임모드의 `TickMatchTime` | 시간이 다 되면 로그 대신 경기를 끝낸다 |
| 이동과 달리기 | Chapter 05 | `Server_SetSprinting`, `bIsSprinting`, 대시 | 없음. 결과 화면의 UI 전용 입력이 막아 준다 |
| 방 만들기와 참가 | Chapter 06 | `MyGameInstance`, `ServerTravel("/Game/ThirdPerson/Lvl_ThirdPerson?listen")` | 다시 시작도 같은 `ServerTravel`로 한다 |
| 로비와 점수 UI | Chapter 07 | `KillScore` 복제, `GetScoreboardText`, `WBP_HealthBar` | 점수로 우승자를 정한다 |
| 한 판의 흐름 | 언리얼 엔진 과정 Chapter 29 | `EndGame`, `HandlePlayerDefeated`, `bGameOver`, `ShowResult`, `WBP_Result` | 결과를 각 창에 알리고, 다시 시작을 `ServerTravel`로 바꾼다 |

마지막 줄이 이 장의 본론입니다. 그 전에 서버를 어디에 두는지부터 정리합니다. 결과를 알리는 코드가 서버 모델에 따라 조금 다르게 동작하기 때문입니다.

### 08-2 리슨 서버와 데디케이티드 서버

Chapter 01에서 네트워크 모드 네 가지를 배웠습니다. 그중 서버가 되는 두 모드, **리슨 서버**(Listen Server)와 **데디케이티드 서버**(Dedicated Server)는 게임을 운영하는 방식 자체가 다릅니다. 이 과정은 리슨 서버로 실습했지만, 어떤 차이가 있는지 알아야 나중에 데디케이티드 서버로 옮길 때 고칠 곳을 찾을 수 있습니다.

| 항목 | 리슨 서버 | 데디케이티드 서버 |
|---|---|---|
| 서버를 맡는 곳 | 플레이어 중 한 명(호스트)의 게임 | 화면 없이 서버 일만 하는 별도 프로그램 |
| 서버 컴퓨터에 로컬 플레이어 | 있다(호스트) | 없다 |
| 호스트의 지연 | 없다. 호스트의 입력은 네트워크를 거치지 않는다 | 모든 플레이어가 같은 조건이다 |
| 서버가 사라지는 때 | 호스트가 나가면 방이 끝난다 | 플레이어가 모두 나가도 서버는 남는다 |
| 운영 비용 | 들지 않는다 | 서버 컴퓨터를 계속 켜 두어야 한다 |
| 빌드 | 게임 하나로 충분하다 | 서버용 프로그램을 따로 빌드한다 |
| 잘 맞는 게임 | 친구끼리 방을 만드는 소규모 게임 | 경쟁 게임, 인원이 많은 게임 |
| 에디터에서 시험 | 넷 모드 **Play As Listen Server** | 넷 모드 **Play As Client** |
| 코드에서 조심할 점 | RepNotify가 호스트에서는 불리지 않으므로 서버에서 직접 부른다(Chapter 02) | 서버에 화면이 없으므로 위젯·소리 코드가 서버에서 실행되지 않게 한다 |

두 모델의 게임 코드는 거의 같습니다. 이 과정에서 지킨 원칙인 "결과를 바꾸는 일은 서버에서, 보이는 일은 각자의 컴퓨터에서"는 어느 모델에서나 그대로 통합니다. 달라지는 것은 서버 컴퓨터에 **화면과 로컬 플레이어가 있느냐** 하나입니다.

리슨 서버의 호스트는 서버이면서 플레이어이므로, 서버 코드 안에서 "호스트 화면에 무엇을 띄우는" 일이 함께 일어납니다. 데디케이티드 서버에서는 그 일을 할 화면이 없습니다. 08-6에서 결과 화면을 띄울 때 `IsLocalController()`를 확인하는 이유가 이것입니다.

지금 게임이 어느 모드로 돌고 있는지는 `GetNetMode()`로 알 수 있습니다. 언리얼 엔진 과정 Chapter 18에서 게임모드의 `PostLogin`에 넣은 로그에 한 줄을 더해 확인해 봅니다.

```cpp
// MyGameMode.cpp 의 PostLogin — Super::PostLogin 뒤에 추가
PLOG(Warning, TEXT("NetMode = %d, Players = %d"), static_cast<int32>(GetNetMode()), GetNumPlayers());
```

#### 코드 해석

- `GetNetMode()`는 `NM_Standalone`(0), `NM_DedicatedServer`(1), `NM_ListenServer`(2), `NM_Client`(3) 가운데 하나를 돌려줍니다. 열거형이라 `%d`로 찍으려면 `int32`로 바꿉니다.
- `GetNumPlayers()`는 지금 접속해 있는 플레이어 수입니다. 참가자가 들어올 때마다 하나씩 늘어납니다.
- 게임모드는 서버에만 있으므로 이 로그는 서버에서만 찍힙니다. 클라이언트 창의 로그에는 나오지 않습니다.

플레이어 수 2, **Play As Listen Server**로 실행해 `NetMode = 2, Players = 1`과 `NetMode = 2, Players = 2`가 차례로 찍히면 성공입니다. 넷 모드를 **Play As Client**로 바꾸면 에디터가 보이지 않는 데디케이티드 서버를 뒤에서 띄우고 두 창을 모두 클라이언트로 접속시킵니다. 이때는 `NetMode = 1`이 찍힙니다.

### 08-3 한 판의 흐름이 두 창에서 어긋나는 곳

언리얼 엔진 과정 Chapter 29의 한 판 흐름은 이랬습니다. 게임모드의 `OnCharacterDead`가 점수를 올리다 `MaxKillScore`에 닿으면 `EndGame(Killer, true)`를 부르고, 플레이어가 쓰러지면 캐릭터의 `HandleDeath`가 `HandlePlayerDefeated`를 거쳐 `EndGame(PlayerController, false)`를 부릅니다. `EndGame`은 `bGameOver`를 켜고 그 컨트롤러의 `ShowResult(bWin)`을 불러 `WBP_Result`를 띄우고 게임을 일시 정지합니다.

혼자 할 때는 맞는 흐름입니다. 테스트를 위해 `BP_MyGameMode`의 **Max Kill Score**를 `2`로 낮추고, 플레이어 수 2, **Play As Listen Server**로 실행해 경우마다 두 창을 비교해 봅니다.

| 일어난 일 | 서버 창(호스트) | 클라이언트 창 |
|---|---|---|
| 호스트가 목표 점수에 닿는다 | "YOU WIN"이 뜨고 게임이 멈춘다 | 결과 화면 없이 모든 것이 멈춘다 |
| 클라이언트가 목표 점수에 닿는다 | 아무 화면도 없다 | 아무 화면도 없다. 그 뒤로 누구를 쓰러뜨려도 점수가 오르지 않는다 |
| 클라이언트가 쓰러진다 | 아무 화면도 없다. 경기가 끝난 것으로 처리된다 | 캐릭터만 멈추고 결과 화면은 없다 |
| 호스트가 결과 화면에서 **다시 시작**을 누른다 | 호스트 혼자 레벨을 다시 연다 | 서버와의 연결이 끊긴다 |

원인은 네 가지입니다.

1. **위젯을 서버에서 만든다.** `EndGame`과 `ShowResult`는 게임모드에서 불리므로 서버에서 실행됩니다. 서버에 있는 클라이언트의 플레이어 컨트롤러는 화면이 없는 복사본이라 `CreateWidget`이 실패합니다. 클라이언트가 이겨도, 져도 그 사람의 창에는 아무것도 뜨지 않습니다.
2. **한 사람에게만 알린다.** `EndGame`은 이긴 사람 또는 진 사람 한 명의 컨트롤러만 부릅니다. 경기가 끝났다는 사실은 모두가 알아야 합니다.
3. **한 사람이 쓰러지면 경기 전체가 끝난다.** 혼자 하는 게임에서는 내가 쓰러지면 끝이었지만, 여럿이 하는 게임에서 한 사람이 쓰러졌다고 나머지 사람의 경기까지 끝나면 안 됩니다.
4. **다시 시작이 혼자 간다.** `Open Level`은 부른 컴퓨터 혼자 레벨을 옮깁니다. 호스트가 부르면 `?listen` 없이 레벨을 열어 혼자 하는 게임이 되고, 참가자는 연결이 끊깁니다.

`SetGamePaused`도 멀티플레이에서는 뜻이 달라집니다. 일시 정지는 서버만 걸 수 있고, 서버가 걸면 접속한 모두의 게임이 함께 멈춥니다. 클라이언트에서 부르면 아무 일도 일어나지 않습니다. 첫 줄에서 클라이언트 창이 영문도 모른 채 멈춘 것은 이 때문입니다. 이 장에서 일시 정지는 빼고, 경기가 끝난 뒤의 행동은 08-7에서 서버가 거절하게 합니다.

규칙을 다시 정합니다.

| 일어난 일 | 바뀐 규칙 | 결과를 보는 사람 |
|---|---|---|
| 누군가 처치 점수 `MaxKillScore`에 닿는다 | 경기가 끝나고 그 사람이 우승한다 | 모두 |
| 남은 시간이 0이 된다 | 경기가 끝나고 점수가 가장 높은 사람이 우승한다. 같으면 무승부 | 모두 |
| 플레이어 한 명이 쓰러진다 | 그 사람만 탈락한다. 경기는 계속된다 | 쓰러진 사람 |
| 플레이어가 모두 쓰러진다 | 경기가 끝나고 우승자는 없다 | 모두 |
| 경기가 끝난 뒤 호스트가 **다시 시작**을 누른다 | 모두 함께 새 판을 시작한다 | 모두 |

"모두"가 보는 결과와 "한 사람"만 보는 결과가 섞여 있습니다. 둘은 알리는 방법이 다릅니다.

### 08-4 결과를 알리는 두 길 — 게임 스테이트 복제와 Client RPC

서버에서 정한 결과를 클라이언트 화면까지 보내는 길은 두 가지입니다.

- **게임 스테이트 복제**: Chapter 04에서 남은 시간을 `MyGameState`에 둔 것처럼, "경기가 끝났다, 우승자는 누구다"를 게임 스테이트의 복제 변수에 적습니다. 값이 도착하면 각 클라이언트의 RepNotify가 결과 화면을 띄웁니다.
- **Client RPC**: Chapter 01에서 배운 **Client RPC**(`UFUNCTION(Client, Reliable)`)는 서버가 부르면 그 액터를 소유한 클라이언트 한 곳에서만 실행되는 함수입니다. 플레이어 컨트롤러는 그 플레이어가 소유하므로, 서버가 어떤 플레이어의 컨트롤러에서 Client RPC를 부르면 그 사람의 컴퓨터에서만 실행됩니다.

| 비교 | 게임 스테이트 복제(RepNotify) | Client RPC |
|---|---|---|
| 받는 곳 | 접속한 모든 컴퓨터 | 그 컨트롤러를 가진 플레이어 한 명 |
| 보내는 것 | 상태. 값이 계속 남아 있다 | 사건. 한 번 전달하고 끝난다 |
| 늦게 들어온 사람 | 들어오자마자 지금 값을 받는다 | 그때 없었으면 알 수 없다 |
| 위젯 바인딩에서 읽기 | 된다. `Get Game State`로 언제든 읽는다 | 안 된다. 값으로 따로 저장해 두어야 한다 |
| 호스트 화면 | RepNotify가 서버에서 불리지 않으므로 직접 불러야 한다 | 호스트의 컨트롤러에서 부르면 서버에서 바로 실행된다 |
| 잘 맞는 정보 | 모두가 알아야 하는 경기 상태: 경기 끝, 우승자 | 한 사람에게만 해당하는 사건: "당신은 쓰러졌습니다" |
| 이 장에서 | `bMatchOver`, `WinnerState` | `Client_ShowResult(false)` |

고르는 기준은 Chapter 04의 책임 표와 같습니다. "이 정보를 누가 알아야 하는가?"를 묻고, 모두라면 게임 스테이트, 한 사람이라면 그 사람의 컨트롤러로 보냅니다. 경기 종료를 Client RPC로 모든 컨트롤러에 하나씩 보내도 화면은 뜨지만, 경기가 끝난 뒤 들어온 사람이나 우승자 이름을 표시하려는 위젯은 그 사실을 알 길이 없습니다. 반대로 한 사람의 탈락을 게임 스테이트에 적으려면 "누가 탈락했는지" 목록을 복제해야 해서 일이 커집니다.

### 08-5 결과 화면을 각자의 창에 띄우기

먼저 결과 화면을 띄우는 쪽을 고칩니다. 언리얼 엔진 과정 Chapter 29의 `ShowResult`는 그대로 쓰되, 멀티플레이에 맞게 세 가지를 바꾸고 Client RPC 하나를 더합니다.

```cpp
// MyPlayerController.h 의 클래스 안
public:
	void ShowResult(bool bWin);

	UFUNCTION(Client, Reliable)
	void Client_ShowResult(bool bWin);

private:
	UPROPERTY(EditDefaultsOnly, Category = UI)
	TSubclassOf<class UUserWidget> ResultWidgetClass;

	UPROPERTY()
	class UUserWidget* ResultWidget;
```

```cpp
// MyPlayerController.cpp
void AMyPlayerController::ShowResult(bool bWin)
{
	if (!IsLocalController() || ResultWidgetClass == nullptr)
	{
		return;
	}

	if (ResultWidget == nullptr)
	{
		ResultWidget = CreateWidget<UUserWidget>(this, ResultWidgetClass);
		if (ResultWidget == nullptr)
		{
			return;
		}
		ResultWidget->AddToViewport();
	}

	UTextBlock* ResultText = Cast<UTextBlock>(ResultWidget->GetWidgetFromName(TEXT("ResultText")));
	if (ResultText != nullptr)
	{
		ResultText->SetText(FText::FromString(bWin ? TEXT("YOU WIN") : TEXT("GAME OVER")));
	}

	SetShowMouseCursor(true);
	SetInputMode(FInputModeUIOnly());
}

void AMyPlayerController::Client_ShowResult_Implementation(bool bWin)
{
	APawn* MyPawn = GetPawn();
	if (MyPawn != nullptr)
	{
		MyPawn->DisableInput(this);
	}

	ShowResult(bWin);
}
```

#### 코드 해석

- `IsLocalController()` 확인을 맨 앞에 넣었습니다. 언리얼 엔진 과정 Chapter 25의 HUD 생성과 같은 확인입니다. 이 함수가 서버에 있는 다른 사람의 컨트롤러 복사본에서 불려도 위젯을 만들려 하지 않고 돌아갑니다. 데디케이티드 서버에서는 모든 컨트롤러가 복사본이므로 늘 여기서 돌아갑니다.
- `ResultWidget`을 지역 변수에서 멤버 변수로 바꿨습니다. 쓰러져서 "GAME OVER"를 본 플레이어에게 경기 종료 결과가 한 번 더 올 수 있습니다. 이미 위젯이 있으면 새로 만들지 않고 문구만 바꿔, 결과 화면이 두 겹으로 쌓이지 않게 합니다. `UPROPERTY()`는 Chapter 25의 `HudWidget`처럼 가비지 컬렉션에 지워지지 않게 붙잡아 둡니다.
- `UGameplayStatics::SetGamePaused` 줄을 지웠습니다. 08-3에서 본 대로 서버가 부르면 모두가 멈추고, 클라이언트가 부르면 아무 일도 없습니다. 이 줄이 남아 있으면 호스트가 쓰러지는 순간 경기 중인 참가자의 게임까지 멈춥니다.
- `Client_ShowResult`는 Client RPC입니다. 헤더에는 `Client_ShowResult`로 선언하고, 본문은 Chapter 01에서 배운 대로 `_Implementation`을 붙인 이름으로 씁니다. 서버가 `Client_ShowResult`를 부르면 엔진이 그 컨트롤러의 주인 컴퓨터로 요청을 보내고, 거기서 `_Implementation`이 실행됩니다.
- `Reliable`은 반드시 도착하게 하는 지정입니다. 결과 화면은 빠지면 안 되는 사건이므로 `Unreliable`을 쓰지 않습니다.
- `_Implementation` 안의 `DisableInput`은 그 플레이어의 컴퓨터에서 폰의 입력을 끊습니다. 입력은 키보드와 마우스가 있는 소유 클라이언트에서 처리되므로, 입력을 막는 일도 거기서 해야 효과가 있습니다. 08-7에서 이 함수를 쓰러진 플레이어에게 부릅니다.

`Client_ShowResult`를 부를 때 코드가 어느 컴퓨터에서 실행되는지 정리하면 이렇습니다.

| 서버가 이 컨트롤러에서 `Client_ShowResult`를 부르면 | `_Implementation`이 실행되는 곳 | 결과 |
|---|---|---|
| 호스트의 컨트롤러 | 서버(호스트 컴퓨터)에서 바로 | 호스트 창에 결과가 뜬다 |
| 클라이언트 A의 컨트롤러 | 클라이언트 A의 컴퓨터 | A의 창에만 결과가 뜬다 |
| 클라이언트에서 직접 부르면 | 그 클라이언트에서 그냥 실행된다 | 서버를 거치지 않으므로 다른 창에는 아무 일도 없다 |

빌드한 뒤 `BP_MyPlayerController`의 **Result Widget Class**가 Chapter 29에서처럼 `WBP_Result`로 지정되어 있는지 확인합니다.

#### 자주 하는 실수

- **`Client_ShowResult` 본문을 `_Implementation` 없이 썼다**: 엔진이 만든 함수와 이름이 겹쳐 빌드 오류가 납니다. 본문 이름은 반드시 `Client_ShowResult_Implementation`입니다.
- **`IsLocalController()` 확인을 뺐다**: 리슨 서버에서는 여전히 동작하는 것처럼 보이지만, 서버 로그에 위젯 생성 실패 메시지가 쌓이고 데디케이티드 서버에서는 쓸데없는 작업을 합니다. 확인을 넣어 두면 어느 서버 모델에서도 안전합니다.

### 08-6 경기 결과를 게임 스테이트에 두기

"경기가 끝났고 누가 이겼다"는 모두가 알아야 하는 경기 상태입니다. Chapter 04의 `MyGameState`에 두 값을 더합니다.

```cpp
// MyGameState.h 의 클래스 안
public:
	void SetMatchResult(APlayerState* NewWinner);

	UFUNCTION(BlueprintPure, Category = Match)
	bool IsMatchOver() const { return bMatchOver; }

	UFUNCTION(BlueprintPure, Category = Match)
	APlayerState* GetWinnerState() const { return WinnerState; }

private:
	UFUNCTION()
	void OnRep_MatchOver();

	UPROPERTY(ReplicatedUsing = OnRep_MatchOver)
	bool bMatchOver = false;

	UPROPERTY(Replicated)
	APlayerState* WinnerState = nullptr;
```

```cpp
// MyGameState.cpp
#include "MyPlayerController.h"

// GetLifetimeReplicatedProps 안, RemainingSeconds 아래에 추가
DOREPLIFETIME(AMyGameState, bMatchOver);
DOREPLIFETIME(AMyGameState, WinnerState);

void AMyGameState::SetMatchResult(APlayerState* NewWinner)
{
	WinnerState = NewWinner;
	bMatchOver = true;

	// RepNotify는 서버에서 불리지 않으므로 호스트 화면을 위해 직접 부른다
	OnRep_MatchOver();
}

void AMyGameState::OnRep_MatchOver()
{
	AMyPlayerController* MyController = Cast<AMyPlayerController>(GetWorld()->GetFirstPlayerController());
	if (MyController == nullptr || !MyController->IsLocalController())
	{
		return;
	}

	const bool bWin = WinnerState != nullptr && WinnerState == MyController->PlayerState;
	MyController->ShowResult(bWin);
}
```

#### 코드 해석

- `bMatchOver`는 경기가 끝났는지, `WinnerState`는 우승한 플레이어의 플레이어 스테이트입니다. 무승부이거나 모두 쓰러져 우승자가 없으면 `nullptr`입니다.
- 우승자를 이름 문자열이 아니라 플레이어 스테이트로 복제합니다. 플레이어 스테이트는 모든 컴퓨터에 있으므로(Chapter 04의 표) 포인터가 클라이언트에서도 같은 플레이어를 가리킵니다. 각 컴퓨터는 `WinnerState == MyController->PlayerState`로 "내가 우승자인가"를 바로 판단합니다. 이름으로 비교하면 같은 이름의 플레이어가 둘일 때 둘 다 이겼다고 나옵니다.
- `SetMatchResult`는 서버의 게임모드만 부릅니다. Chapter 02에서 본 대로 RepNotify는 클라이언트에서만 자동으로 불리므로, 서버에서는 `OnRep_MatchOver`를 직접 불러 호스트 창에도 결과가 뜨게 합니다.
- `WinnerState`를 먼저 적고 `bMatchOver`를 나중에 적었습니다. 한 액터에서 같은 프레임에 바뀐 복제 변수는 같은 갱신에 함께 실려 오고, RepNotify는 그 값들이 모두 적용된 뒤에 불립니다. 그래서 클라이언트의 `OnRep_MatchOver` 안에서 `WinnerState`는 이미 새 값입니다.
- `GetFirstPlayerController()`는 이 컴퓨터에서 첫 번째 플레이어 컨트롤러를 돌려줍니다. 클라이언트에는 자기 컨트롤러 하나뿐이고, 리슨 서버에서는 호스트의 컨트롤러가 가장 먼저 만들어집니다. 데디케이티드 서버에서는 첫 번째 참가자의 복사본이 돌아오므로 `IsLocalController()`가 거짓이 되어 아무것도 하지 않습니다.

실행 흐름을 화살표로 그리면 이렇습니다.

```text
[서버]   게임모드 EndGame → AMyGameState::SetMatchResult
         ├─ bMatchOver, WinnerState 값 바꿈 ──(복제)──→ [클라이언트] OnRep_MatchOver → ShowResult(bWin) → WBP_Result
         └─ OnRep_MatchOver 직접 호출 → 호스트 컨트롤러 ShowResult(bWin) → WBP_Result
```

`WBP_Result`에 우승자 이름도 표시해 봅니다. 값이 게임 스테이트에 남아 있으므로 위젯이 언제든 읽을 수 있습니다.

1. `WBP_Result`를 열고 `ResultText` 아래에 텍스트를 하나 더 놓고 이름을 `WinnerText`로 바꾼다.
2. 디테일 패널의 **텍스트** 옆 **바인드** 드롭다운에서 **바인딩 생성**을 고른다.
3. 만들어진 함수 안에서 `Get Game State`를 `MyGameState`로 캐스트하고, 결과에서 `Get Winner State`를 꺼낸다.
4. `Get Winner State`를 `Is Valid` 노드에 연결한다. 참이면 `Get Player Name`을 **Return Value**에 연결하고, 거짓이면 `DRAW`를 적은 Return Node를 연결한다.
5. 캐스트가 실패했을 때도 빈 글자를 돌려주는 Return Node를 연결한다.

#### 노드 해석

- Chapter 07의 점수판과 같은 바인딩 방식입니다. 바인딩은 화면을 그릴 때마다 다시 읽으므로, 결과 화면이 뜬 직후 값이 아직 덜 왔더라도 곧 맞는 이름이 나옵니다.
- `Is Valid`를 빼면 무승부일 때 `nullptr`에서 이름을 꺼내려다 경고가 쌓입니다.

### 08-7 게임모드에서 경기 끝내기

이제 규칙을 고칩니다. 언리얼 엔진 과정 Chapter 29의 함수 이름 `EndGame`, `HandlePlayerDefeated`, `bGameOver`는 그대로 두고 안을 바꿉니다. 경기를 끝내는 길은 셋입니다. 누군가 `MaxKillScore`에 닿거나, Chapter 04의 남은 시간이 0이 되거나, 플레이어가 모두 쓰러지는 것입니다. 세 길이 모두 `EndGame` 하나를 부르게 만듭니다.

```cpp
// MyGameMode.h 의 클래스 안
public:
	void HandlePlayerDefeated(APlayerController* PlayerController);

private:
	void EndGame(AController* Controller, bool bWin);
	AController* FindTopScorer() const;
	bool IsAnyPlayerAlive() const;

	bool bGameOver = false;
```

```cpp
// MyGameMode.cpp
#include "MyPlayerController.h"

void AMyGameMode::EndGame(AController* Controller, bool bWin)
{
	if (bGameOver)
	{
		return;
	}

	bGameOver = true;
	GetWorldTimerManager().ClearTimer(MatchTimerHandle);

	APlayerState* Winner = nullptr;
	if (bWin && Controller != nullptr)
	{
		Winner = Controller->PlayerState;
	}

	AMyGameState* MyGameState = GetGameState<AMyGameState>();
	if (MyGameState != nullptr)
	{
		MyGameState->SetMatchResult(Winner);
	}
}

void AMyGameMode::HandlePlayerDefeated(APlayerController* PlayerController)
{
	if (bGameOver || PlayerController == nullptr)
	{
		return;
	}

	AMyPlayerController* MyController = Cast<AMyPlayerController>(PlayerController);
	if (MyController != nullptr)
	{
		MyController->Client_ShowResult(false);
	}

	if (!IsAnyPlayerAlive())
	{
		EndGame(nullptr, false);
	}
}
```

#### 코드 해석

- `EndGame(Controller, bWin)`의 뜻이 조금 바뀌었습니다. `bWin`이 참이면 `Controller`가 우승자이고, 거짓이면 우승자 없이 끝납니다. 예전처럼 그 컨트롤러 하나에 화면을 띄우지 않고, 게임 스테이트에 결과를 적기만 합니다. 화면은 08-6의 `OnRep_MatchOver`가 컴퓨터마다 띄웁니다.
- `bGameOver` 검사를 `EndGame` 맨 앞으로 옮겼습니다. 목표 점수 도달과 시간 종료가 거의 같은 순간에 일어나도 먼저 온 쪽만 처리됩니다.
- `bGameOver`(게임모드)와 `bMatchOver`(게임 스테이트)는 같은 뜻인데 둘 다 둡니다. 게임모드는 서버에만 있어서 클라이언트가 `bGameOver`를 읽을 수 없고, 서버 규칙 안에서는 게임모드 자신의 변수를 보는 편이 간단하기 때문입니다.
- `ClearTimer(MatchTimerHandle)`로 Chapter 04의 남은 시간 타이머를 멈춥니다. 빼면 결과 화면 뒤에서 시간이 계속 줄고, 0이 되는 순간 `EndGame`이 또 불립니다(`bGameOver` 검사가 막아 주기는 합니다).
- `HandlePlayerDefeated`는 더 이상 경기를 끝내지 않습니다. 쓰러진 사람의 컨트롤러에서 `Client_ShowResult(false)`를 불러 그 사람에게만 "GAME OVER"를 보여 주고, 남은 플레이어가 없을 때만 `EndGame(nullptr, false)`로 경기를 끝냅니다.

#### 쓰러진 플레이어의 입력은 그 사람 컴퓨터에서 막는다

Chapter 02에서 본 대로 `OnDeath`는 서버에서만 방송되므로, 언리얼 엔진 과정 Chapter 29에서 고친 캐릭터의 `HandleDeath`도 서버에서만 실행됩니다. 플레이어 캐릭터라면 `HandleDeath`는 `Destroy` 대신 `DisableMovement()`, `DisableInput(PlayerController)`, `HandlePlayerDefeated(PlayerController)`를 부릅니다. 이 세 줄이 어느 컴퓨터에 효과를 내는지 나눠 보면 이렇습니다.

| `HandleDeath`의 줄(서버에서 실행) | 쓰러진 사람이 호스트일 때 | 쓰러진 사람이 클라이언트일 때 |
|---|---|---|
| `GetCharacterMovement()->DisableMovement()` | 캐릭터가 멈춘다 | 서버의 캐릭터가 멈춰, 클라이언트가 움직이려 해도 서버가 위치를 되돌린다 |
| `DisableInput(PlayerController)` | 키 입력이 막힌다 | 효과가 없다. 입력은 클라이언트 컴퓨터에서 처리되는데 서버의 복사본에서 막았기 때문이다 |
| `HandlePlayerDefeated(PlayerController)` | 서버의 게임모드에서 규칙을 처리한다 | 같다. 게임모드는 서버에만 있다 |

그래서 둘째 줄만으로는 클라이언트가 쓰러진 뒤에도 키를 누르고 발사 요청을 보낼 수 있습니다. 입력은 08-5의 `Client_ShowResult_Implementation`이 그 사람의 컴퓨터에서 `DisableInput`과 UI 전용 입력 모드로 막고, 그래도 들어오는 요청은 아래의 `CanFire`가 서버에서 거절합니다. `HandleDeath`는 Chapter 29 그대로 두어도 됩니다. 서버의 `DisableInput`은 호스트가 쓰러졌을 때 효과가 있고, 클라이언트일 때는 해가 없습니다.

```text
[서버]       ReduceHealth → OnDeath → HandleDeath → HandlePlayerDefeated → Client_ShowResult(false)
                                                                                 ↓ (Client RPC)
[쓰러진 사람] Client_ShowResult_Implementation → DisableInput + ShowResult(false) → GAME OVER, 입력 막힘
[다른 사람]  아무 일도 없다. 경기를 계속한다
```

`OnCharacterDead`는 Chapter 29 그대로 둡니다. 맨 앞의 `bGameOver` 검사와 마지막의 `EndGame(Killer, true)`가 이미 새 규칙에 맞습니다. 남은 두 함수를 채웁니다.

```cpp
// MyGameMode.cpp
AController* AMyGameMode::FindTopScorer() const
{
	AController* TopController = nullptr;
	int32 TopScore = 0;
	bool bTie = false;

	for (FConstPlayerControllerIterator It = GetWorld()->GetPlayerControllerIterator(); It; ++It)
	{
		APlayerController* PlayerController = It->Get();
		const AMyPlayerState* MyPlayerState = PlayerController != nullptr ? PlayerController->GetPlayerState<AMyPlayerState>() : nullptr;
		if (MyPlayerState == nullptr)
		{
			continue;
		}

		const int32 Score = MyPlayerState->GetKillScore();
		if (Score > TopScore)
		{
			TopScore = Score;
			TopController = PlayerController;
			bTie = false;
		}
		else if (Score == TopScore && Score > 0)
		{
			bTie = true;
		}
	}

	return bTie ? nullptr : TopController;
}

bool AMyGameMode::IsAnyPlayerAlive() const
{
	for (FConstPlayerControllerIterator It = GetWorld()->GetPlayerControllerIterator(); It; ++It)
	{
		const APlayerController* PlayerController = It->Get();
		const AMyCharacter* MyCharacter = PlayerController != nullptr ? Cast<AMyCharacter>(PlayerController->GetPawn()) : nullptr;
		if (MyCharacter != nullptr && !MyCharacter->GetHealthComponent()->IsDead())
		{
			return true;
		}
	}

	return false;
}
```

```cpp
// TickMatchTime 함수 — 시간이 다 됐을 때의 ClearTimer와 로그를 교체
if (Remaining <= 0)
{
	AController* TopScorer = FindTopScorer();
	EndGame(TopScorer, TopScorer != nullptr);
}
```

#### 코드 해석

- `GetPlayerControllerIterator()`는 서버에 있는 모든 플레이어 컨트롤러를 차례로 돌려줍니다. 호스트의 것과 참가자 복사본이 모두 들어 있습니다. 서버에서만 의미 있는 목록이라 게임모드에서 쓰기 알맞습니다. AI 컨트롤러는 들어 있지 않으므로 적은 저절로 빠집니다.
- `FindTopScorer`는 점수가 가장 높은 플레이어의 컨트롤러를 돌려줍니다. 아무도 점수를 내지 못했거나 1등이 둘 이상이면 `nullptr`을 돌려주고, `EndGame(nullptr, false)`가 무승부로 끝냅니다.
- `IsAnyPlayerAlive`는 쓰러지지 않은 플레이어가 한 명이라도 있는지 봅니다. Chapter 29의 `HandleDeath`가 플레이어 캐릭터를 `Destroy`하지 않고 멈추기만 하므로, 쓰러진 플레이어의 폰도 남아 있어 `IsDead()`로 구분합니다. `MyCharacter.h`는 언리얼 엔진 과정 Chapter 24에서 이미 포함했습니다. `MyCharacter.h`는 체력 컴포넌트를 앞선 선언으로만 알려 주므로, `IsDead()`를 부르려면 `MyGameMode.cpp` 위쪽에 `#include "HealthComponent.h"`를 더합니다. 빠뜨리면 정의되지 않은 형식 `UHealthComponent`를 썼다는 빌드 오류가 납니다.
- `TickMatchTime` 안의 `ClearTimer`는 `EndGame`이 대신 하므로 지웁니다.

#### 끝난 경기의 요청은 서버가 거절한다

결과 화면이 뜨면 `FInputModeUIOnly`가 그 창의 게임 입력을 막습니다. 하지만 Chapter 03에서 배운 대로 서버는 클라이언트를 믿지 않습니다. 결과 화면이 도착하기 전에 보낸 요청이나, 프로그램을 변조한 클라이언트가 보낸 요청은 서버에서 걸러야 합니다. Chapter 03의 `CanFire`에 두 가지 확인을 더합니다.

```cpp
// MyCharacter.cpp
bool AMyCharacter::CanFire() const
{
	if (HealthComponent->IsDead())
	{
		return false;
	}

	const AMyGameState* MyGameState = GetWorld()->GetGameState<AMyGameState>();
	if (MyGameState != nullptr && MyGameState->IsMatchOver())
	{
		return false;
	}

	return GetWorld()->GetTimeSeconds() - LastFireTime >= FireInterval;
}
```

- `CanFire`는 `Server_RequestFire_Implementation` 안에서 불리므로 서버에서 실행됩니다. 쓰러진 플레이어나 끝난 경기의 발사 요청은 여기서 버려집니다.
- `MyCharacter.cpp`에서 게임 스테이트를 읽으려면 맨 위에 `#include "MyGameState.h"`를 넣습니다. Chapter 04에서는 이 파일에 넣지 않았습니다.
- Chapter 03의 `Server_Attack_Implementation` 맨 앞에도 같은 두 확인을 넣어 근접 공격을 막습니다.

빌드하고 **Max Kill Score**가 `2`인 상태로 플레이어 수 2, **Play As Listen Server**를 실행합니다. 클라이언트 창의 플레이어가 적 둘을 쓰러뜨렸을 때 클라이언트 창에 "YOU WIN", 서버 창에 "GAME OVER"가 뜨고 두 창의 `WinnerText`에 같은 이름이 보이면 성공입니다. 이어서 `BP_MyGameMode`의 **Match Seconds**를 `20`으로 줄이고 아무도 처치하지 않은 채 기다려, 두 창 모두 "GAME OVER"와 `DRAW`가 뜨면 시간 종료도 성공입니다. 확인한 뒤 두 값을 되돌립니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 서버 창에만 결과가 뜨고 클라이언트 창에는 안 뜬다 | `DOREPLIFETIME(AMyGameState, bMatchOver)`가 빠졌거나 `GetLifetimeReplicatedProps`에 `Super` 호출이 없습니다 |
| 클라이언트 창에만 결과가 뜨고 서버 창에는 안 뜬다 | `SetMatchResult`에서 `OnRep_MatchOver()`를 직접 부르는 줄이 빠졌습니다 |
| 클라이언트가 이겼는데 클라이언트 창에도 "GAME OVER"가 뜨고 `WinnerText`가 `DRAW`다 | `DOREPLIFETIME(AMyGameState, WinnerState)`가 빠져 클라이언트에서 `WinnerState`가 `nullptr`입니다 |
| 한 사람이 쓰러지자 두 창 모두 결과가 뜬다 | `HandlePlayerDefeated`가 아직 Chapter 29처럼 `EndGame`을 바로 부릅니다 |

### 08-8 다시 시작하기 — ServerTravel

언리얼 엔진 과정 Chapter 29의 **다시 시작** 버튼은 `Open Level`로 레벨을 다시 열었습니다. 08-3에서 본 대로 멀티플레이에서는 부른 컴퓨터 혼자 이동합니다. 모두 함께 이동하려면 Chapter 06에서 방을 만든 뒤 게임 레벨로 갈 때 쓴 `ServerTravel`을 서버가 불러야 합니다.

| 함수 | 부르는 곳 | 이동하는 사람 |
|---|---|---|
| `Open Level` | 아무 컴퓨터 | 부른 컴퓨터 혼자. 서버와의 연결은 끊긴다 |
| `ServerTravel` | 서버 | 서버와 접속한 모든 클라이언트 |

```cpp
// MyPlayerController.h 의 클래스 안
public:
	UFUNCTION(BlueprintCallable, Category = Match)
	void RequestRestart();
```

```cpp
// MyPlayerController.cpp
#include "MyGameState.h"

void AMyPlayerController::RequestRestart()
{
	if (!HasAuthority())
	{
		return;
	}

	const AMyGameState* MyGameState = GetWorld()->GetGameState<AMyGameState>();
	if (MyGameState == nullptr || !MyGameState->IsMatchOver())
	{
		return;
	}

	GetWorld()->ServerTravel(TEXT("/Game/ThirdPerson/Lvl_ThirdPerson?listen"));
}
```

#### 코드 해석

- 주소는 Chapter 06의 `OnCreateSessionComplete`에서 쓴 것과 같습니다. 같은 게임 레벨을 처음부터 다시 열고, 끝의 `?listen`으로 다시 리슨 서버가 되어 참가자를 받습니다. 레벨 경로가 다르면 자신의 경로로 바꿉니다.
- `HasAuthority()`는 호스트의 컨트롤러에서만 참입니다. 클라이언트의 컨트롤러는 그 클라이언트에서 `HasAuthority()`가 거짓이므로 아무 일도 일어나지 않습니다. 이 확인 없이 클라이언트에서 `ServerTravel`이 불리면 그 클라이언트 혼자 레벨을 옮겨 연결이 끊길 수 있습니다.
- `IsMatchOver()` 확인은 경기 중에 쓰러져 "GAME OVER" 화면을 보고 있는 호스트가 다시 시작을 눌러, 아직 싸우고 있는 참가자를 끌고 가는 일을 막습니다.
- 레벨이 다시 열리면 게임모드, 게임 스테이트, 플레이어 스테이트, 캐릭터가 모두 새로 만들어집니다. `bGameOver`, `bMatchOver`, `KillScore`, 체력, 남은 시간이 저절로 처음 값으로 돌아갑니다.
- 플레이어 컨트롤러도 새로 만들어져 `BeginPlay`가 다시 실행됩니다. Chapter 29에서 `BeginPlay`에 넣은 `SetInputMode(FInputModeGameOnly())`가 결과 화면의 UI 전용 입력을 되돌립니다. 그 줄이 없으면 다시 시작한 뒤 시점을 돌릴 수 없습니다.

`WBP_Result`의 버튼을 고칩니다.

1. `WBP_Result`의 그래프에서 `RestartButton`의 **On Clicked** 이벤트에 연결된 `Open Level (by Name)`과 `Get Current Level Name` 노드를 지운다.
2. **On Clicked**에 `Get Owning Player` → `Cast To MyPlayerController` → `Request Restart` 순서로 연결한다.
3. 디자이너에서 `RestartButton`을 선택하고, 디테일 패널의 **가시성**(Visibility) 옆 **바인드** 드롭다운에서 **바인딩 생성**을 고른다.
4. 만들어진 함수에서 `Get Owning Player`의 `Has Authority`와, `Get Game State`를 `MyGameState`로 캐스트한 결과의 `Is Match Over`를 `AND` 노드로 묶는다.
5. `AND` 결과를 `Select` 노드에 연결해 참이면 **Visible**, 거짓이면 **Collapsed**를 **Return Value**로 돌려준다.

#### 노드 해석

- `Has Authority`는 C++의 `HasAuthority()`와 같습니다. 호스트의 위젯에서만 참이므로 참가자에게는 버튼이 보이지 않습니다. 눌러도 반응 없는 버튼을 보여 주지 않기 위해서입니다.
- `Is Match Over`를 함께 보는 이유는 C++의 확인과 같습니다. 쓰러져서 결과 화면을 먼저 본 호스트에게는 경기가 끝날 때까지 버튼이 숨어 있다가, 경기가 끝나는 순간 바인딩이 다시 읽혀 나타납니다.
- **Collapsed**는 보이지 않을 뿐 아니라 자리도 차지하지 않습니다. **Hidden**은 자리는 남깁니다.

로비 레벨은 마우스 커서가 보여야 합니다. Chapter 06에서 나눈 대로 `LobbyMap`은 월드 세팅에서 게임모드를 `BP_LobbyGameMode`로 오버라이드해 두었으므로 `BP_MyPlayerController`의 입력 모드 설정이 로비에 끼어들지 않습니다.

#### 리슨 서버에서 트래블할 때 주의할 점

`ServerTravel`에는 두 방식이 있습니다. 게임모드의 **Use Seamless Travel**(`bUseSeamlessTravel`) 설정이 고릅니다.

| 비교 | 기본(심리스 끔) | 심리스 트래블(Seamless Travel) |
|---|---|---|
| 클라이언트 연결 | 잠깐 끊고 새 레벨로 다시 접속한다 | 끊지 않고 중간 레벨을 거쳐 함께 이동한다 |
| 새 레벨에서 | 모든 액터가 새로 만들어지고, 참가자마다 `PostLogin`이 다시 불린다 | 플레이어 컨트롤러, 플레이어 스테이트 같은 일부 액터가 새 레벨로 넘어갈 수 있다 |
| 초기화 | `BeginPlay`가 다시 돌아 저절로 처음 상태가 된다 | 넘어간 액터는 `BeginPlay`가 다시 돌지 않으므로, 점수·결과 화면·입력 모드를 직접 되돌려야 한다 |
| 에디터 플레이(PIE) | 대체로 되지만 클라이언트가 따라오지 못할 때가 있다 | 제대로 동작하지 않을 수 있어 스탠드얼론이나 패키징한 게임으로 시험한다 |

이 과정은 기본값(심리스 끔)으로 둡니다. 다시 시작하는 순간 참가자의 창이 잠깐 로딩 화면처럼 멈췄다가 새 판으로 들어오는 것은 정상입니다. 심리스 트래블은 큰 레벨에서 로딩 동안 연결이 끊기지 않게 할 때 쓰는 기능이며, 08-11의 다음 주제로 남깁니다.

호스트가 결과 화면에서 **다시 시작**을 누르고 잠시 뒤 두 창이 모두 새 판에서 체력 100, 점수 0, 남은 시간이 처음 값으로 시작하면 성공입니다.

### 08-9 접속부터 다시 시작까지의 흐름

과정에서 만든 조각을 순서대로 이으면 한 판의 흐름이 됩니다. 각 단계가 **어느 컴퓨터에서** 일어나는지 함께 적었습니다.

```text
[호스트]      로비에서 방 만들기 → CreateSession → ServerTravel("/Game/ThirdPerson/Lvl_ThirdPerson?listen")   (Chapter 06)
[참가자]      방 찾기 → JoinSession → 호스트에게 접속                                          (Chapter 06, 07)
                 ↓
[서버]        AMyGameMode::PostLogin → 폰 생성·빙의, 플레이어 스테이트 생성                  (언리얼 엔진 과정 Chapter 18)
                 ↓ (복제)
[모든 컴퓨터] 캐릭터·플레이어 스테이트가 나타나고, 각자의 컨트롤러가 HUD를 띄운다            (Chapter 07, 언리얼 엔진 과정 Chapter 25)
                 ↓
[경기]        입력 → Server RPC → 서버 판정 → 체력·점수 복제 → 각자의 OnRep·바인딩이 UI 갱신  (Chapter 02, 04, 06, 07)
              서버 타이머 → RemainingSeconds 복제 → 남은 시간 표시                             (Chapter 04)
                 ↓
[서버]        한 명 쓰러짐 → HandlePlayerDefeated → Client_ShowResult(false) → 그 사람 창만 GAME OVER
                 ↓
[서버]        MaxKillScore 도달 / 남은 시간 0 / 모두 쓰러짐 → EndGame → SetMatchResult
                 ↓ (복제)
[모든 컴퓨터] OnRep_MatchOver(호스트는 직접 호출) → ShowResult(bWin) → WBP_Result
                 ↓
[호스트]      다시 시작 → RequestRestart → ServerTravel → 참가자 다시 접속 → PostLogin부터 반복
```

표로 다시 정리하면 이렇습니다.

| 순서 | 일어나는 일 | 실행되는 곳 | 담당 | 배운 곳 |
|---|---|---|---|---|
| 1 | 호스트가 방을 만들고 게임 레벨을 리슨 서버로 연다 | 호스트 | 게임 인스턴스 | Chapter 06 |
| 2 | 참가자가 방을 찾아 접속한다 | 참가자 | 게임 인스턴스 | Chapter 06, 07 |
| 3 | 접속한 플레이어마다 폰과 플레이어 스테이트가 준비된다 | 서버 | 게임모드 `PostLogin` | 언리얼 엔진 과정 Chapter 18 |
| 4 | 각자의 화면에 HUD가 뜬다 | 각 컴퓨터 | 플레이어 컨트롤러 | 언리얼 엔진 과정 Chapter 25 |
| 5 | 입력이 서버로 가고 서버가 판정한다 | 소유 클라이언트 → 서버 | 캐릭터 | Chapter 03, 06 |
| 6 | 체력과 점수, 남은 시간이 복제된다 | 서버 → 모든 컴퓨터 | 체력 컴포넌트, 플레이어 스테이트, 게임 스테이트 | Chapter 02, 05, 07 |
| 7 | 쓰러진 사람에게 탈락을 알린다 | 서버 → 그 사람 | 게임모드, 플레이어 컨트롤러 | 08-5, 08-7 |
| 8 | 경기가 끝나고 결과가 모두에게 뜬다 | 서버 → 모든 컴퓨터 | 게임모드, 게임 스테이트 | 08-6, 08-7 |
| 9 | 호스트가 다시 시작한다 | 서버 | 플레이어 컨트롤러 | 08-8 |

어느 단계에서 문제가 생기면 이 표의 "실행되는 곳"을 먼저 봅니다. 서버에서 일어나야 할 일이 클라이언트에서 일어나고 있거나, 각 컴퓨터에서 일어나야 할 일이 서버에서만 일어나고 있으면 그곳이 원인입니다.

### 08-10 리슨 서버로 한 판 점검하기

빠른 확인은 플레이어 수 2, **Play As Listen Server**로 합니다. 방 만들기와 참가까지 포함한 전체 흐름은 Chapter 06처럼 넷 모드를 **Play Standalone**으로 두고 창 두 개로 확인합니다.

![플레이어 수 2, Play As Listen Server로 띄운 서버 창과 클라이언트 창](./img/08-pie-listen-server-checklist.png)

1. `BP_MyGameMode`의 **Max Kill Score**를 `2`로, **Match Seconds**를 `60`으로 낮춘다.
2. 툴바의 재생 버튼 옆 점 세 개 메뉴에서 **플레이어 수** `2`, **넷 모드** **Play As Listen Server**로 정하고 실행한다.
3. 두 창을 나란히 놓고, 아래 표를 **클라이언트 창을 기준으로** 위에서부터 하나씩 확인한다. 클라이언트에서 맞으면 호스트에서도 대부분 맞지만, 반대는 그렇지 않다.
4. 방 만들기와 참가(1, 2번)는 넷 모드를 **Play Standalone**으로 바꿔 따로 확인한다.
5. 통과한 뒤 1번에서 바꾼 값을 되돌린다.

| 번호 | 확인할 것 | 어긋나면 볼 곳 |
|---|---|---|
| 1 | 방을 만들면 게임 레벨로 이동하고, 서버 로그에 `NetMode = 2`가 찍힌다 | Chapter 06의 `OnCreateSessionComplete`, 08-2의 로그 |
| 2 | 다른 창에서 방이 목록에 보이고 참가된다. 서버 로그의 `Players`가 2가 된다 | Chapter 06의 검색 조건, Chapter 07의 목록 |
| 3 | 서로의 이동과 달리기가 보인다 | Chapter 05 |
| 4 | 발사와 근접 공격이 양쪽에 보인다 | Chapter 03의 Server RPC와 Multicast |
| 5 | 맞은 쪽의 체력바가 양쪽에서 같이 줄어든다 | Chapter 02의 RepNotify |
| 6 | 처치하면 양쪽 점수판이 같은 값으로 바뀐다 | Chapter 07의 `KillScore` 복제 |
| 7 | 남은 시간이 양쪽에서 같다 | Chapter 04의 게임 스테이트 |
| 8 | 한 사람이 쓰러지면 그 사람 창에만 "GAME OVER"가 뜨고, 다른 창은 경기를 계속한다 | 08-5의 `Client_ShowResult`, 08-7의 `HandlePlayerDefeated` |
| 9 | 쓰러진 사람이 마우스를 눌러도 총알이 나가지 않는다 | 08-7의 `CanFire` |
| 10 | 목표 점수에 닿으면 이긴 창에 "YOU WIN", 다른 창에 "GAME OVER"가 뜨고 `WinnerText`가 같다 | 08-6의 `OnRep_MatchOver`, `WinnerState` |
| 11 | 시간이 다 되면 점수가 높은 사람이 이기고, 같으면 `DRAW`가 뜬다 | 08-7의 `FindTopScorer` |
| 12 | 다시 시작 버튼은 경기가 끝난 뒤 호스트 창에만 보인다 | 08-8의 Visibility 바인딩 |
| 13 | 호스트가 다시 시작하면 둘 다 새 판으로 가고, 체력·점수·시간이 처음 값이다 | 08-8의 `RequestRestart` |

에디터 안에서 여러 창으로 플레이할 때 `ServerTravel`이 클라이언트를 데려가지 못하는 경우가 있습니다. 13번은 스탠드얼론 창이나 패키징한 실행 파일로 확인하는 것이 확실합니다.

#### 데디케이티드 서버와 지연에서도 확인하기

표를 모두 통과했다면 두 가지 조건을 바꿔 한 번 더 돌려 봅니다.

- **넷 모드 Play As Client**: 두 창이 모두 클라이언트가 됩니다. 결과 화면이 두 창 모두에 뜨면 08-6의 `OnRep_MatchOver`가 복제만으로 동작한다는 뜻입니다. 호스트가 없으므로 다시 시작 버튼은 아무 창에도 보이지 않는 것이 맞습니다.
- **지연 주기**: 에디터 환경설정의 플레이 항목에 있는 **네트워크 에뮬레이션**을 켜고 지연을 100ms 정도로 정합니다. 결과 화면이 클라이언트 창에 조금 늦게 뜨는 것은 정상입니다. 늦게 뜬 사이에 쏜 총알이 점수를 올린다면 서버 쪽 확인(`CanFire`)이 빠진 것입니다.

### 08-11 여기서 더 나아가려면

이 과정에서 다루지 않은 주제입니다. 포트폴리오에서 멀티플레이를 더 깊이 보여 주고 싶을 때 이어서 공부합니다. 무엇을 하는 기능인지만 소개합니다.

| 주제 | 무엇을 하는가 | 이 과정과 이어지는 곳 |
|---|---|---|
| 데디케이티드 서버 빌드 | 화면 없는 서버용 프로그램을 따로 빌드해 실행한다. 서버용 빌드는 런처에서 받은 엔진으로는 만들 수 없어 소스 코드로 빌드한 엔진이 필요하다 | 08-2의 표, 08-10의 클라이언트로 플레이 |
| 심리스 트래블 | 레벨을 옮길 때 연결을 끊지 않고 플레이어 정보를 들고 간다 | 08-8의 주의할 점 |
| 매치 상태 | 게임모드의 `AGameMode`(`AGameModeBase`의 자식)가 제공하는 대기·경기 중·경기 끝 같은 단계를 써서 한 판을 관리한다 | 08-7의 `bGameOver`, `bMatchOver` |
| 지연 보상 | 지연이 큰 플레이어가 쏜 총을 서버가 그 순간의 과거 위치로 되돌려 판정한다 | Chapter 03의 히트스캔 |
| 캐릭터 무브먼트 확장 | 대시 같은 특수 이동을 클라이언트에서 미리 예측하게 만든다 | Chapter 05의 대시 |
| 관련성과 갱신 빈도 | 멀리 있는 액터의 복제를 줄여 통신량을 아낀다 | Chapter 02의 복제할 것과 하지 않을 것 |

### 08-12 따라하기 — 네트워크 FPS 한 판

1. 게임모드의 `PostLogin`에 `NetMode`와 `Players` 로그를 넣고, Play As Listen Server와 Play As Client에서 숫자가 어떻게 다른지 확인한다.
2. `BP_MyGameMode`의 **Max Kill Score**를 `2`로 낮추고 Chapter 29의 코드 그대로 리슨 서버로 실행해, 08-3의 표처럼 클라이언트 창에 결과가 뜨지 않는 것을 확인한다.
3. `MyPlayerController`의 `ShowResult`에 `IsLocalController()` 확인을 넣고, `ResultWidget`을 멤버 변수로 바꾸고, `SetGamePaused` 줄을 지운다.
4. Client RPC `Client_ShowResult`를 선언하고 `_Implementation`에서 `ShowResult`를 부른다.
5. `MyGameState`에 `bMatchOver`(RepNotify)와 `WinnerState`(복제)를 더하고 `DOREPLIFETIME`에 등록한다. `SetMatchResult`에서 `OnRep_MatchOver`를 직접 부른다.
6. `WBP_Result`에 `WinnerText`를 놓고 `Get Winner State`의 이름을 바인딩한다.
7. 게임모드의 `EndGame`이 게임 스테이트에 결과를 적게 바꾸고, `HandlePlayerDefeated`가 `Client_ShowResult(false)`를 부른 뒤 남은 플레이어가 없을 때만 경기를 끝내게 한다.
8. `FindTopScorer`와 `IsAnyPlayerAlive`를 만들고, `TickMatchTime`이 시간이 다 되면 `EndGame`을 부르게 한다.
9. `CanFire`와 `Server_Attack_Implementation`에 쓰러짐과 경기 종료 확인을 넣는다.
10. `RequestRestart`를 만들어 `ServerTravel`을 부르고, `WBP_Result`의 다시 시작 버튼을 연결한 뒤 경기가 끝난 호스트에게만 보이게 한다.
11. 08-10의 순서대로 표의 열세 항목을 통과시킨다. 통과하지 못한 항목은 오른쪽 칸에 적힌 곳으로 돌아가 고친다.
12. 넷 모드 **Play As Client**와 네트워크 에뮬레이션으로 한 번 더 확인한 뒤, 테스트로 바꾼 값을 되돌린다.

두 창에서 한 판을 시작해 끝내고 함께 다시 시작할 수 있으면 언리얼 멀티플레이 과정을 마친 것입니다. 이어서 08-11의 주제 가운데 하나를 골라 자신의 프로젝트에 붙여 보세요.

## 연습문제

### 1. 클라이언트가 이겼는데

08-5와 08-6을 하기 전, 언리얼 엔진 과정 Chapter 29의 코드 그대로 리슨 서버에서 클라이언트 쪽 플레이어가 목표 점수에 닿았습니다. 서버 창과 클라이언트 창에 각각 무엇이 보이는지와 그 이유를 쓰세요.

<details>
<summary>정답</summary>

두 창 모두 결과 화면이 뜨지 않습니다. 게임모드의 `EndGame`은 서버에서 실행되므로 `ShowResult`도 서버에 있는 클라이언트 컨트롤러의 복사본에서 불립니다. 그 복사본에는 화면이 없어 위젯 생성이 실패하고, 서버 창은 애초에 알림 대상이 아닙니다. `bGameOver`는 켜졌으므로 그 뒤로는 점수도 오르지 않습니다.

</details>

### 2. 직접 호출을 지우면

`AMyGameState::SetMatchResult`에서 `OnRep_MatchOver();` 줄을 지우고 리슨 서버로 경기를 끝냈습니다. 어느 창에서 결과 화면이 뜨지 않는지, 넷 모드를 **Play As Client**로 바꾸면 어떻게 되는지 이유와 함께 쓰세요.

<details>
<summary>정답</summary>

리슨 서버에서는 서버 창(호스트)에만 결과가 뜨지 않습니다. RepNotify는 값이 복제되어 도착한 클라이언트에서만 자동으로 불리고, 값을 바꾼 서버에서는 불리지 않기 때문입니다. 클라이언트로 플레이에서는 두 창이 모두 클라이언트라 두 창 모두 결과가 뜹니다. 데디케이티드 서버에는 화면이 없으므로 직접 호출이 없어도 보이는 차이가 없습니다.

</details>

### 3. 탈락은 어느 길로

한 플레이어가 쓰러졌을 때 그 사람에게만 "GAME OVER"를 보여 주려고 합니다. 게임 스테이트 복제와 Client RPC 중 무엇을 쓰는 것이 알맞은지 고르고, 다른 쪽을 쓰면 무엇이 불편한지 한 문장씩 쓰세요.

<details>
<summary>정답</summary>

Client RPC가 알맞습니다. 쓰러진 사람의 컨트롤러에서 `Client_ShowResult(false)`를 부르면 그 사람의 컴퓨터에서만 실행됩니다. 게임 스테이트로 하려면 모든 컴퓨터에 "누가 탈락했는지" 목록을 복제하고 각 컴퓨터가 자기가 그 목록에 있는지 찾아야 해서, 한 사람에게만 필요한 사건에 비해 일이 커집니다.

</details>

### 4. 참가자가 누른 다시 시작

`WBP_Result`의 Visibility 바인딩을 지워 다시 시작 버튼이 모두에게 보이게 했습니다. 경기가 끝난 뒤 참가자(클라이언트)가 **다시 시작**을 누르면 어떻게 되는지 쓰세요. Chapter 29처럼 버튼이 `Open Level`을 불렀다면 어떻게 되는지도 쓰세요.

<details>
<summary>정답</summary>

아무 일도 일어나지 않습니다. 버튼은 참가자 컴퓨터에 있는 참가자 자신의 컨트롤러에서 `RequestRestart`를 부르는데, 그 컴퓨터에서 `HasAuthority()`는 거짓이라 바로 돌아갑니다. 모두를 옮길 수 있는 것은 서버뿐입니다. `Open Level`이었다면 그 참가자 혼자 레벨을 새로 열어 서버와의 연결이 끊기고 혼자 하는 게임이 됩니다. 호스트와 다른 참가자는 그대로 남습니다.

</details>

### 5. 늦게 들어온 참가자

경기 종료를 게임 스테이트 대신 `EndGame`에서 모든 플레이어 컨트롤러에 `Client_ShowResult`를 하나씩 불러 알리게 바꿨습니다. 경기가 끝난 직후 새 참가자가 방에 들어오면 그 사람 화면에 무엇이 보이는지, 게임 스테이트로 알릴 때와 비교해 쓰세요.

<details>
<summary>정답</summary>

결과 화면이 뜨지 않고 경기 중인 것처럼 보입니다. Client RPC는 부르는 순간 있던 사람에게 한 번만 전달되므로 나중에 들어온 사람은 받지 못합니다. 게임 스테이트의 `bMatchOver`는 값으로 남아 있어, 새 참가자가 게임 스테이트를 처음 받을 때 `true`가 함께 도착하고 `OnRep_MatchOver`가 불려 결과 화면이 뜹니다.

</details>

---

[<< 이전 문서](./07-network-ui-score.md) / ...

[상위 문서로 돌아가기](./README.md)
