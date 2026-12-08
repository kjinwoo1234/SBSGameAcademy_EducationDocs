# Chapter 07 네트워크 UI·점수

> 이 장은 Chapter 06을 마친 뒤 합니다. Chapter 06의 `UMyGameInstance` 세션 함수와 `WBP_Lobby`, Chapter 02의 체력 복제, Chapter 04의 `AMyGameState`와 남은 시간, 언리얼 엔진 과정 Chapter 25의 `AMyPlayerController`와 `WBP_HealthBar`를 씁니다.

## 학습 목표

- 세션 요청의 진행 상황과 방 목록을 완료 델리게이트로 로비 위젯에 표시할 수 있다.
- 처치 점수를 RepNotify로 복제하고, 점수를 바꾸는 코드가 서버에서만 실행되게 할 수 있다.
- 폰과 플레이어 스테이트가 위젯보다 늦게 도착하는 문제를 바인딩이나 다시 시도로 해결할 수 있다.
- 게임 스테이트의 `PlayerArray`로 모든 플레이어의 점수판과 남은 시간을 표시할 수 있다.
- 내 화면에만 필요한 UI와 모두가 같은 값을 보는 UI를 구분해 데이터를 읽을 클래스를 고를 수 있다.

## 본문

### 07-1 UI는 요청하고, 결과는 나중에 온다

Chapter 06의 로비를 넷 모드 **Play Standalone**, 플레이어 수 `2`, 실행 방식 **독립형 게임**으로 실행해 봅니다. 왼쪽 창에서 **방 만들기**를 누르면 몇 초 동안 아무 변화가 없다가 갑자기 게임 레벨로 넘어갑니다. 오른쪽 창에서 **새로고침**을 눌러도 화면은 그대로이고, 방이 몇 개 찾아졌는지는 출력 로그를 열어야 알 수 있습니다. 실패해도 마찬가지입니다. 플레이어는 출력 로그를 볼 수 없으므로 버튼이 고장 났다고 생각하고 여러 번 누르게 됩니다.

Chapter 06에서 본 대로 세션 함수는 **요청**과 **완료**가 따로입니다. `Host`는 "방을 만들어 달라"고 부탁만 하고 바로 돌아오며, 결과는 온라인 서비스가 일을 마친 뒤 `OnCreateSessionComplete`로 따로 옵니다. 이런 방식을 **비동기**(Asynchronous) 호출이라고 합니다. UI도 같은 구조를 따릅니다.

1. 버튼을 누르면 게임 인스턴스에 요청만 한다.
2. 게임 인스턴스는 요청을 보낸 순간과 완료 델리게이트가 호출된 순간에 "상태가 바뀌었다"고 방송한다.
3. 위젯은 그 방송을 듣고 글자를 바꾼다.

```text
[방 만들기] On Clicked → UMyGameInstance::Host → "Host: creating session" 방송 → StatusText 갱신
                              ↓ (온라인 서비스가 일하는 동안 게임은 계속 돈다)
              OnCreateSessionComplete → 성공·실패 문구 방송 → StatusText 갱신
```

위젯이 매 프레임 "끝났어?"라고 묻지 않습니다. 언리얼 엔진 과정 Chapter 25의 25-8에서 체력이 바뀔 때만 체력바를 갱신한 것과 같은 방식입니다. 결과는 언제 올지 모르지만 한 번만 오므로, 그 순간에만 화면을 바꾸면 됩니다.

로비 UI와 게임 레벨의 UI는 네트워크에서 하는 일이 다릅니다.

| 구분 | 로비 UI(07-2, 07-3) | 게임 HUD(07-4~07-7) |
|---|---|---|
| 실행되는 곳 | 각 프로그램 혼자. 아직 아무 서버에도 접속하지 않았다 | 서버와 클라이언트가 연결된 게임 레벨 |
| 데이터를 주는 쪽 | 온라인 서비스(세션 검색 결과) | 서버(리플리케이션으로 복제된 값) |
| 데이터를 들고 있는 객체 | 게임 인스턴스. 복제되지 않는다 | 폰, 플레이어 스테이트, 게임 스테이트 |
| 늦게 오는 것 | 세션 요청의 결과 | 복제되는 액터와 값 |

두 경우 모두 "값이 나중에 도착한다"는 점은 같습니다. 로비 문구부터 점수판까지, 아래에서 만드는 UI는 모두 이 한 가지 문제를 어떻게 다루느냐로 정리됩니다.

### 07-2 로비 상태 문구

게임 인스턴스에 블루프린트가 들을 수 있는 델리게이트를 추가합니다. 위젯 블루프린트가 등록해야 하므로 언리얼 엔진 과정 Chapter 25에서 배운 **다이내믹 멀티캐스트 델리게이트**로 만듭니다.

1. 에디터를 닫는다.
2. `MyGameInstance.h`에 아래 선언을 추가한다.

```cpp
// MyGameInstance.h — #include 아래, UCLASS() 위
DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FOnLobbyStatusChangedSignature, const FString&, Message);

// 클래스 안
public:
	UPROPERTY(BlueprintAssignable, Category = Lobby)
	FOnLobbyStatusChangedSignature OnLobbyStatusChanged;
```

#### 코드 해석

- `_OneParam`이므로 방송할 때 값 하나를 함께 보냅니다. `const FString&, Message`의 `Message`가 블루프린트 커스텀 이벤트의 핀 이름이 됩니다.
- `BlueprintAssignable`이 있어야 위젯 그래프에 `Bind Event to On Lobby Status Changed` 노드가 나타납니다. 빼면 C++에서는 쓸 수 있지만 블루프린트에서는 등록할 수 없습니다.
- 델리게이트를 게임 인스턴스에 두는 이유는 Chapter 06의 06-3과 같습니다. 세션 함수와 완료 델리게이트가 모두 게임 인스턴스에 있으므로, 결과를 아는 객체가 직접 방송합니다.

어디서 방송할지 정합니다. Chapter 06에서 세션의 단계마다, 곧 요청을 보낼 때와 완료 함수에서 성공하거나 실패했을 때마다 `PrintSessionLog`를 부르게 해 두었습니다. `Host: creating session`, `Host: CreateSession failed`, `Join: searching sessions`, `Join: traveling to ...` 같은 문구입니다. 이 함수 한 곳에서 방송하면 모든 단계의 문구가 위젯으로 갑니다.

3. `MyGameInstance.cpp`의 `PrintSessionLog`에 방송 한 줄을 더한다.

```cpp
// MyGameInstance.cpp
void UMyGameInstance::PrintSessionLog(const FString& Message)
{
	PLOG(Warning, TEXT("%s"), *Message);

	if (GEngine != nullptr)
	{
		GEngine->AddOnScreenDebugMessage(-1, 5.0f, FColor::Yellow, Message);
	}

	OnLobbyStatusChanged.Broadcast(Message);
}
```

#### 코드 해석

- 함수마다 방송 줄을 따로 넣지 않고 `PrintSessionLog`에 한 번만 넣었습니다. 단계 문구를 남기는 길이 하나뿐이므로, 나중에 단계를 하나 더 만들어도 `PrintSessionLog`만 부르면 화면에도 저절로 나옵니다.
- 요청 함수에서 부른 문구는 "시작했다", 완료 함수에서 부른 문구는 "결과가 나왔다"는 뜻입니다. 위젯은 둘을 구분하지 않고 마지막에 받은 문구를 보여 줍니다.
- Chapter 06의 `OnCreateSessionComplete`는 `ServerTravel`보다 **먼저** `PrintSessionLog`를 부릅니다. 레벨이 바뀌면 로비 위젯이 사라지므로, 순서가 바뀌면 그 문구를 볼 위젯이 없습니다.
- 화면 메시지(`AddOnScreenDebugMessage`)는 개발용이라 출시용 빌드에서는 보이지 않지만, 방송은 출시용 빌드에서도 위젯에 닿습니다. 개발 중에는 화면 왼쪽 위의 노란 글과 위젯 글이 같은 문구인지 비교해 확인할 수 있습니다.
- 문구가 영문인 이유는 소스 파일의 저장 방식에 따라 한글 문자열이 깨질 수 있기 때문입니다. 한글로 보여 주고 싶다면 위젯 쪽에서 문구를 바꿔 표시합니다.

4. 빌드하고 에디터를 연다.

헤더에 델리게이트를 새로 넣었으므로 라이브 코딩이 아니라 에디터를 닫고 빌드합니다. 라이브 코딩으로만 빌드하면 위젯 그래프에서 `Bind Event to On Lobby Status Changed`가 검색되지 않을 수 있습니다.

이제 위젯에서 받습니다.

5. `WBP_Lobby`의 디자이너에서 버튼 아래에 **텍스트**를 하나 추가하고 이름을 `StatusText`로 바꾼 뒤 **변수 여부**에 체크한다. 기본 글자는 `Ready`로 둔다.
6. 그래프 탭에서 **Event Construct**를 찾는다. 없으면 우클릭해 만든다.
7. `Get Game Instance` 노드를 만들어 `Cast To MyGameInstance`에 연결하고, **Event Construct**의 실행 핀을 캐스트에 잇는다.
8. 캐스트의 **As My Game Instance** 핀을 끌어 `Bind Event to On Lobby Status Changed` 노드를 만들고 실행 핀을 잇는다.
9. 노드의 빨간 **Event** 핀을 끌어 **커스텀 이벤트 추가**를 고른다. `Message` 핀이 달린 이벤트가 만들어진다. 이름을 `HandleLobbyStatus`로 바꾼다.
10. 변수 `StatusText`에서 `SetText (Text)` 노드를 만들고 `HandleLobbyStatus`의 실행 핀을 잇는다. `Message`를 **In Text**에 연결하면 문자열을 텍스트로 바꾸는 변환 노드가 저절로 끼어든다.
11. 컴파일하고 저장한다.

![로비 상태 문구 그래프: 1 Event Construct, 2 Cast To MyGameInstance, 3 Bind Event to On Lobby Status Changed, 4 HandleLobbyStatus, 5 StatusText SetText. 오른쪽 끝은 07-3에서 붙이는 ServerListText](./img/07-lobby-status-graph.png)

#### 노드 해석

- `Get Game Instance`는 이 프로그램의 게임 인스턴스를 돌려줍니다. 타입이 `GameInstance`라서 `OnLobbyStatusChanged`가 보이지 않으므로 `MyGameInstance`로 캐스트합니다. 캐스트가 실패한다면 Chapter 06의 **프로젝트 세팅 → 맵 & 모드 → 게임 인스턴스 클래스**가 `MyGameInstance`가 아닌 것입니다.
- 등록은 위젯이 만들어질 때 한 번만 하면 되므로 **Event Construct**에 둡니다. 게임 인스턴스는 프로그램이 켜질 때 이미 만들어져 있으므로 이 캐스트는 실패할 일이 없습니다. 07-5에서 볼 게임 레벨의 폰이나 플레이어 스테이트와 다른 점입니다.
- 커스텀 이벤트는 반드시 **Event** 핀을 끌어서 만듭니다. 그래야 핀 이름과 타입이 델리게이트 선언과 정확히 맞습니다.

넷 모드 **Play Standalone**, 플레이어 수 `2`, 실행 방식 **독립형 게임**으로 실행합니다. 한 창에서 **방 만들기**를 누르면 `StatusText`가 `Host: creating session ...`으로 바뀌었다가 `Host: session created, opening game level`로 바뀐 뒤 게임 레벨로 넘어가면 성공입니다. 서브시스템 설정 때문에 방 만들기가 실패하면 `Host: CreateSession failed`가 남아야 합니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 그래프에서 `Bind Event to On Lobby Status Changed`가 검색되지 않는다 | `BlueprintAssignable`을 빼먹었거나 라이브 코딩으로만 빌드했다. 지정자를 확인하고 에디터를 닫은 채 빌드한다 |
| 버튼을 눌러도 `Ready`에서 바뀌지 않는다 | **Event Construct**의 실행 핀이 캐스트에 이어지지 않았거나, `Bind Event` 노드의 실행 핀이 끊겨 있다 |
| 문구가 한 번 바뀐 뒤 그대로다 | 완료 함수에 방송을 넣지 않았다. 요청 함수에만 넣으면 "시작했다"만 보이고 결과는 보이지 않는다 |

### 07-3 방 목록 보여 주기

상태 문구만으로는 어느 방에 들어갈지 고를 수 없습니다. Chapter 06의 06-8에서는 **참가** 버튼이 언제나 `Join(0)`, 곧 목록의 첫 번째 방에 들어갔습니다. 방이 둘 이상이면 원하는 방을 고를 수 없고, 목록도 개발용 화면 메시지로 잠깐 떴다가 사라집니다.

검색 결과는 게임 인스턴스의 `SessionSearch` 안에 있습니다. 위젯이 `FOnlineSessionSearchResult`를 직접 다루려면 블루프린트에서 보이지 않는 C++ 타입을 많이 꺼내야 하므로, 게임 인스턴스가 목록을 **글자 한 덩어리**로 만들어 두고 위젯은 그 글자만 읽게 합니다. Chapter 06에서 `PLOG`로 찍던 줄을 그대로 글자로 모으는 셈입니다.

1. 에디터를 닫고 `MyGameInstance.h`에 아래를 추가한다.

```cpp
// MyGameInstance.h 의 클래스 안
public:
	UFUNCTION(BlueprintPure, Category = Lobby)
	FString GetServerListText() const { return ServerListText; }

private:
	FString ServerListText;
```

2. `MyGameInstance.cpp`의 `RefreshServerList`와 `OnFindSessionsComplete`를 아래처럼 고친다.

```cpp
// MyGameInstance.cpp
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

	ServerListText.Empty();
	PrintSessionLog(TEXT("Join: searching sessions"));
	SessionInterface->FindSessions(0, SessionSearch.ToSharedRef());
}

void UMyGameInstance::OnFindSessionsComplete(bool bSuccess)
{
	ServerListText.Empty();

	if (!bSuccess || !SessionSearch.IsValid())
	{
		PrintSessionLog(TEXT("Join: search failed"));
		return;
	}

	for (int32 Index = 0; Index < SessionSearch->SearchResults.Num(); ++Index)
	{
		const FOnlineSessionSearchResult& Result = SessionSearch->SearchResults[Index];

		FString ServerName;
		Result.Session.SessionSettings.Get(FName(TEXT("ServerName")), ServerName);

		const int32 MaxPlayers = Result.Session.SessionSettings.NumPublicConnections;
		const int32 CurrentPlayers = MaxPlayers - Result.Session.NumOpenPublicConnections;

		ServerListText += FString::Printf(TEXT("[%d] %s (%d/%d)\n"),
			Index, *ServerName, CurrentPlayers, MaxPlayers);
	}

	PrintSessionLog(FString::Printf(TEXT("Join: found %d session(s)"), SessionSearch->SearchResults.Num()));
}
```

#### 코드 해석

- Chapter 06에서 방마다 `PrintSessionLog`로 한 줄씩 찍던 부분을 `ServerListText`에 모으는 것으로 바꿨습니다. 방 줄까지 `PrintSessionLog`로 보내면 07-2의 방송이 줄마다 일어나 `StatusText`에는 마지막 방 한 줄만 남습니다. 단계 문구는 `PrintSessionLog`로, 목록은 `ServerListText`로 길을 나눕니다.
- `ServerListText`는 방 한 개를 한 줄로 적어 이어 붙인 글자입니다. `+=`로 `FString` 뒤에 글자를 덧붙이고, 줄 끝의 `\n`이 줄을 바꿉니다.
- 줄 맨 앞의 `[%d]`가 방 번호입니다. 이 번호가 `SearchResults` 배열의 인덱스와 같으므로, 플레이어가 고른 번호를 그대로 `Join`에 넘기면 됩니다.
- `RefreshServerList`에서 `PrintSessionLog`보다 먼저 `Empty()`로 비웁니다. 비우지 않으면 새 검색이 도는 몇 초 동안 지난번 목록이 남아 있어, 이미 사라진 방을 고를 수 있습니다. 완료 함수 맨 앞의 `Empty()`는 실패했을 때도 빈 목록이 되게 합니다.
- `Join: found ...`는 목록을 다 만든 **뒤에** 찍습니다. 그 방송을 들은 위젯이 `GetServerListText`를 읽으면 항상 완성된 목록을 얻습니다. Chapter 06처럼 `for` 앞에 두면 위젯은 빈 목록을 읽습니다.
- `GetServerListText`는 값을 읽기만 하므로 `BlueprintPure`로 노출합니다. 실행 핀 없는 노드가 됩니다.

3. 빌드하고 에디터를 연다.

위젯에 목록과 방 번호 입력을 붙입니다. 목록은 07-2의 상태 문구가 바뀔 때마다 함께 다시 읽습니다. 따로 델리게이트를 만들지 않아도 "검색 시작"과 "검색 완료" 두 순간에 모두 방송이 오기 때문입니다.

4. `WBP_Lobby`의 디자이너에 **텍스트** `ServerListText`를 추가하고 **변수 여부**에 체크한다. 기본 글자는 비워 둔다.
5. 그래프의 `HandleLobbyStatus` 끝, `StatusText`의 `SetText (Text)` 뒤에 `ServerListText`의 `SetText (Text)`를 하나 더 잇는다.
6. **Event Construct** 쪽 캐스트의 **As My Game Instance** 핀을 우클릭해 **변수로 승격**을 누르고 이름을 `LobbyGameInstance`로 짓는다. 캐스트와 `Bind Event` 사이에 `Set` 노드가 끼어든다.
7. `LobbyGameInstance`를 `HandleLobbyStatus` 쪽으로 끌어와 **Get**으로 놓고, 그 핀에서 `Get Server List Text`를 꺼내 5번 노드의 **In Text**에 연결한다.
8. 팔레트에서 **스핀 박스**를 추가하고 이름을 `RoomIndex`로 바꾼다. 디테일 패널에서 **최솟값**을 `0`, **델타**를 `1`로 정한다.
9. **참가** 버튼의 **On Clicked**에서 `Join`의 **Index**에 넣었던 `0`을 지운다. `RoomIndex`의 `Get Value`를 `Truncate` 노드에 연결하고, 그 결과를 **Index**에 연결한다.
10. 컴파일하고 저장한다.

#### 노드 해석

- `LobbyGameInstance` 변수는 캐스트 결과를 보관해 두는 자리입니다. `HandleLobbyStatus`는 **Event Construct**와 다른 때에 실행되므로, 캐스트 결과 핀을 그대로 끌어다 쓰기보다 변수에 담아 두는 것이 분명합니다.
- 목록을 상태 문구와 같은 이벤트에서 갱신하므로, `Join: searching sessions` 때는 비워진 목록이, `Join: found N session(s)` 때는 완성된 목록이 보입니다.

**스핀 박스**(Spin Box)는 숫자를 입력하거나 마우스로 끌어서 바꾸는 위젯입니다. 값이 실수라서 `Truncate`로 소수점 아래를 버려 정수로 만듭니다. `Join`은 Chapter 06의 06-6에서 `IsValidIndex`로 범위를 확인하므로, 없는 번호를 넣어도 멈추지 않고 아무 일도 일어나지 않습니다.

![로비 플레이 화면: 1 StatusText(Join: found 1 session(s)), 2 ServerListText((0) My Room (1/4)), 3 RoomIndex 스핀 박스, 4 참가 버튼 을 표시]()

`LobbyMap`을 열고 넷 모드 **Play Standalone**, 플레이어 수 `2`, 실행 방식 **독립형 게임**으로 실행합니다.

1. 왼쪽 창에서 **방 만들기**를 눌러 `Lvl_ThirdPerson`으로 넘어가게 한다.
2. 오른쪽 창에서 **새로고침**을 누른다. `Join: searching sessions`가 보이고 목록이 비는지 본다.
3. 몇 초 뒤 `Join: found 1 session(s)`와 `[0] My Room (1/4)`가 보이는지 본다. 괄호 안 인원은 Chapter 06에서 본 대로 `0/4`로 나올 수도 있다.
4. `RoomIndex`를 `0`으로 두고 **참가**를 누른다. `Join: joining session 0`, `Join: traveling to ...`가 차례로 보인 뒤 왼쪽 창과 같은 `Lvl_ThirdPerson`으로 들어가면 성공입니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 언제나 `Join: found 0 session(s)` | 방을 만든 창이 아직 게임 레벨로 넘어가지 않았거나 방 만들기가 실패했다. 왼쪽 창의 문구부터 확인한다. 스팀 서브시스템을 켠 채 한 컴퓨터의 두 창으로 시험하면 같은 스팀 계정이라 서로 찾지 못하므로 Chapter 06의 `NULL` 서브시스템으로 시험한다 |
| **방 만들기**를 누르면 두 창이 함께 게임 레벨로 넘어가고, 검색하면 언제나 0개다 | 실행 방식이 **독립형 게임**이 아니다. 에디터 프로세스 하나 안의 두 창은 온라인 서브시스템 하나를 같이 써서, 방 만들기 완료 방송을 두 창이 함께 받고 자기 방은 검색에 잡히지 않는다 |
| 목록은 보이는데 **참가**를 눌러도 반응이 없다 | `RoomIndex`의 값이 목록 범위를 벗어났다. `Join`이 `IsValidIndex`에서 조용히 돌아간 것이다 |
| 목록이 보였다가 바로 빈 칸이 된다 | 5번에서 `ServerListText`가 아닌 `StatusText`에 목록을 넣었거나, `Get Server List Text`를 방송보다 먼저 읽는 다른 곳이 있다 |

목록의 줄마다 버튼을 따로 만들면 번호를 입력하지 않아도 됩니다. 줄 하나를 별도의 위젯 블루프린트(`WBP_RoomRow`)로 만들고 검색 결과 수만큼 생성해 세로 박스에 넣는 방법으로, 따라하기를 마친 뒤 도전해 봅니다.

### 07-4 처치 점수 복제하기

이제 게임 레벨로 넘어갑니다. 여기서부터는 Chapter 01처럼 넷 모드 **Play As Listen Server**, 플레이어 수 `2`로 시험합니다. 로비를 거치지 않아도 두 창이 바로 연결되어 빠르게 확인할 수 있습니다.

먼저 무엇이 어긋나는지 봅니다. 언리얼 엔진 과정 Chapter 24에서 만든 `KillScore`는 아직 복제되지 않습니다. Chapter 04의 04-6에서 남은 시간을 확인할 때처럼 캐릭터의 `Tick`에 임시 로그를 넣습니다. 캐릭터 소스 파일 위쪽에 `#include "MyPlayerState.h"`가 있는지 확인합니다.

```cpp
// MyCharacter.cpp 의 Tick 안 — 확인 후 지운다
const AMyPlayerState* MyState = GetPlayerState<AMyPlayerState>();
if (MyState != nullptr && IsLocallyControlled())
{
	PLOG(Warning, TEXT("KillScore = %d"), MyState->GetKillScore());
}
```

`MaxKillScore`는 언리얼 엔진 과정의 기본값 `10`으로 둡니다. 낮춰 두면 시험 도중 결과 화면이 뜨는데, 결과 화면을 네트워크에 맞게 띄우는 일은 Chapter 08에서 합니다.

1. 리슨 서버로 실행한다.
2. **클라이언트 창**에서 레벨에 놓인 적(언리얼 엔진 과정 Chapter 26의 AI 적)을 쓰러뜨린다.
3. 출력 로그에서 창마다 찍힌 값을 본다.

| 창 | 찍히는 값 | 이유 |
|---|---|---|
| 서버 창 | `KillScore = 0`. 호스트는 처치하지 않았으므로 맞는 값이다 | 서버에 있는 클라이언트 몫 플레이어 스테이트는 `1`이 되어 있다 |
| 클라이언트 창 | `KillScore = 0`에서 바뀌지 않는다 | 서버에서 오른 값이 클라이언트로 오지 않는다 |

로그는 `IsLocallyControlled()`인 캐릭터만 찍으므로 창마다 그 창 플레이어의 점수만 나옵니다. 서버에 있는 클라이언트 몫 값까지 보고 싶다면 플레이 중 **아웃라이너**에서 서버 월드의 `MyPlayerState`를 골라 디테일 패널의 **Kill Score**를 봅니다. 서버에서는 `1`, 클라이언트에서는 `0`. 같은 플레이어의 점수가 컴퓨터마다 다릅니다.

Chapter 02에서 체력을 고친 방법을 점수에도 씁니다. 다만 점수는 체력바처럼 HUD가 바뀐 순간을 알아야 하므로 `Replicated`가 아니라 **RepNotify**, 곧 `ReplicatedUsing`으로 복제합니다.

4. 에디터를 닫고 `MyPlayerState.h`를 아래처럼 고친다.

```cpp
// MyPlayerState.h — #include 아래, UCLASS() 위
DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FOnKillScoreChangedSignature, int32, NewScore);

// 클래스 안
public:
	void AddKillScore();
	int32 GetKillScore() const { return KillScore; }

	virtual void Reset() override;
	virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const override;

	UPROPERTY(BlueprintAssignable, Category = Score)
	FOnKillScoreChangedSignature OnKillScoreChanged;

private:
	UFUNCTION()
	void OnRep_KillScore();

	UPROPERTY(ReplicatedUsing = OnRep_KillScore, VisibleInstanceOnly, BlueprintReadOnly, Category = Score, meta = (AllowPrivateAccess = "true"))
	int32 KillScore = 0;
```

5. `MyPlayerState.cpp`를 아래처럼 고친다.

```cpp
// MyPlayerState.cpp
#include "MyPlayerState.h"
#include "Net/UnrealNetwork.h"

void AMyPlayerState::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
	Super::GetLifetimeReplicatedProps(OutLifetimeProps);
	DOREPLIFETIME(AMyPlayerState, KillScore);
}

void AMyPlayerState::AddKillScore()
{
	if (!HasAuthority())
	{
		return;
	}

	KillScore++;
	ForceNetUpdate();
	OnKillScoreChanged.Broadcast(KillScore);
}

void AMyPlayerState::Reset()
{
	Super::Reset();

	if (HasAuthority())
	{
		KillScore = 0;
		OnKillScoreChanged.Broadcast(KillScore);
	}
}

void AMyPlayerState::OnRep_KillScore()
{
	OnKillScoreChanged.Broadcast(KillScore);
}
```

6. 빌드하고 에디터를 연다.

#### 코드 해석

- `FOnKillScoreChangedSignature`는 점수가 바뀌었다는 방송입니다. 07-6에서 HUD가 여기에 등록합니다. 받는 쪽이 플레이어 스테이트를 다시 읽지 않도록 새 점수 `NewScore`를 함께 보냅니다.
- `ReplicatedUsing = OnRep_KillScore`는 Chapter 02의 `OnRep_CurrentHealth`와 같은 구조입니다. 새 값이 클라이언트에 도착하면 `OnRep_KillScore`가 불리고, 그 안에서 방송합니다. RepNotify 함수에는 `UFUNCTION()`이 꼭 있어야 합니다. 빼면 빌드는 되어도 함수가 불리지 않습니다.
- `GetLifetimeReplicatedProps`와 `DOREPLIFETIME`을 빼먹으면 지정자를 붙여도 값이 가지 않습니다. 오류도 나지 않으므로 클라이언트 창의 점수가 `0`에 멈춰 있으면 이 두 곳부터 봅니다. 플레이어 스테이트 액터는 엔진이 처음부터 `bReplicates`를 켜 두었으므로 액터 쪽은 건드리지 않습니다.
- `AddKillScore` 맨 앞의 `HasAuthority()` 검사는 Chapter 02의 02-2에서 `ReduceHealth`에 넣은 가드와 같습니다. 지금은 서버에만 있는 게임모드만 이 함수를 부르므로 검사가 없어도 결과는 같습니다. 하지만 나중에 누군가 위젯이나 캐릭터 코드에서 이 함수를 부르면, 그 클라이언트 창에서만 점수가 오른 가짜 상태가 생깁니다. 가드를 두면 "점수는 서버만 바꾼다"는 규칙을 함수 스스로 지킵니다.
- `ForceNetUpdate()`는 "이 액터를 다음 네트워크 갱신 때 바로 보내 달라"는 요청입니다. 플레이어 스테이트는 자주 바뀌지 않는 액터라 엔진이 갱신 빈도를 낮게 잡아 둡니다. 이 줄이 없어도 점수는 결국 도착하지만, 처치한 뒤 1초 가까이 늦게 바뀔 수 있습니다.
- `AddKillScore` 안의 `Broadcast`는 서버 몫입니다. RepNotify는 **클라이언트에서만** 불리므로, 리슨 서버의 호스트 HUD는 이 방송이 없으면 자기 점수가 바뀐 것을 모릅니다. Chapter 02에서 `ReduceHealth`가 직접 `OnHealthChanged`를 방송한 것과 같은 이유입니다.
- `Reset`도 서버에서만 점수를 `0`으로 돌리고 방송합니다. 서버의 값이 `0`이 되면 복제를 통해 클라이언트에서도 `OnRep_KillScore`가 불립니다.

코드가 어느 컴퓨터에서 실행되는지 정리하면 다음과 같습니다.

| 코드 | 서버(호스트) | 소유 클라이언트 | 다른 클라이언트 |
|---|---|---|---|
| `AMyGameMode::OnCharacterDead` | 실행된다 | 게임모드가 없다 | 게임모드가 없다 |
| `AddKillScore` | 점수를 올리고 방송한다 | 가드에 막혀 돌아간다 | 가드에 막혀 돌아간다 |
| `OnRep_KillScore` | 불리지 않는다 | 값이 도착하면 불린다 | 값이 도착하면 불린다 |
| `OnKillScoreChanged` 방송 | `AddKillScore` 안에서 | `OnRep_KillScore` 안에서 | `OnRep_KillScore` 안에서 |

다른 클라이언트도 `OnRep_KillScore`가 불리는 이유는 Chapter 04의 04-4 표대로 플레이어 스테이트가 **모든 컴퓨터에 모두** 있기 때문입니다. 클라이언트 B의 컴퓨터에도 클라이언트 A의 플레이어 스테이트가 있고, 그 점수가 바뀌면 B의 컴퓨터에서도 RepNotify가 불립니다. 07-7의 점수판이 이 덕분에 동작합니다.

클라이언트 창에서 적을 쓰러뜨렸을 때 점수가 오르는 흐름은 다음과 같습니다.

```text
클라이언트 공격 입력 → Server RPC(Chapter 03) → 서버에서 ApplyDamage
→ UHealthComponent::ReduceHealth → OnDeath → AMyCharacter::HandleDeath → OnCharacterDead 방송
→ AMyGameMode::OnCharacterDead → AMyPlayerState::AddKillScore (서버에서 KillScore 1, 호스트용 방송)
→ 복제 → 각 클라이언트에서 OnRep_KillScore → OnKillScoreChanged 방송
```

7. 리슨 서버로 실행하고 클라이언트 창에서 적을 쓰러뜨린다. 클라이언트 창의 로그가 `KillScore = 1`로 바뀌면 성공입니다.
8. 확인이 끝나면 캐릭터 `Tick`의 임시 로그를 지운다.

네트워크가 느릴 때도 확인해 봅니다. 재생 버튼 옆 점 세 개 메뉴의 **고급 세팅**을 열고, 멀티플레이어 옵션에서 네트워크 에뮬레이션을 켠 뒤 지연 시간을 `200`ms 정도로 줍니다. 메뉴를 찾기 어렵다면 플레이 중 클라이언트 창에서 `~` 키로 콘솔을 열고 `Net PktLag=200`을 입력해도 됩니다. 클라이언트 창에서 처치한 순간과 점수가 바뀌는 순간 사이에 잠깐 틈이 생기면 정상입니다. 서버가 판정한 결과가 네트워크를 건너오는 시간입니다.

### 07-5 내 HUD는 왜 늦게 채워지는가

점수를 HUD에 표시하기 전에, 내 HUD가 무엇을 언제 읽는지 정리합니다. Chapter 02의 02-6에서 클라이언트 창의 체력바가 움직이지 않는 문제를 이미 한 번 만났습니다. 원인은 방송이 아니라 **등록**이었습니다. `WBP_HealthBar`가 **Event Construct**에서 `Get Owning Player Pawn` → `Cast To MyCharacter`로 내 폰을 찾는 순간, 클라이언트에는 아직 폰이 도착하지 않아 캐스트가 실패했습니다.

클라이언트 컴퓨터에서는 복제되는 액터가 서버에서 만들어진 뒤 네트워크를 건너 **따로따로** 도착합니다.

```text
클라이언트 컴퓨터에서 일어나는 순서(예)
1. 서버 접속 → 내 플레이어 컨트롤러 도착 → BeginPlay → HudWidget 생성 → Event Construct
       (아직 내 폰도, 내 플레이어 스테이트도 없을 수 있다 → 캐스트 실패)
2. 내 폰 도착 → 컨트롤러와 연결
3. 내 플레이어 스테이트 도착 (갱신 빈도가 낮아 폰보다 늦는 일이 흔하다)
```

도착 순서와 간격은 네트워크 상태에 따라 매번 다릅니다. 07-4의 네트워크 에뮬레이션으로 지연을 늘리면 증상이 더 자주 나타납니다. 서버 창에서는 이 문제가 생기지 않습니다. 호스트의 폰과 플레이어 스테이트는 그 컴퓨터에서 직접 만들어지므로 위젯보다 먼저 준비됩니다. 그래서 이런 버그는 **클라이언트 창에서만** 보이고, 혼자 시험할 때는 드러나지 않습니다.

| HUD 항목 | 읽는 객체 | 클라이언트에서 늦게 올 수 있나 | 대처 |
|---|---|---|---|
| 체력바 | 내 폰의 `HealthComponent` | 그렇다 | Chapter 02의 02-6. **Cast Failed** → `Delay 0.2` → 캐스트 다시 시도, 등록 뒤 `Set Percent(Get Health Percent)`로 처음 값 |
| 처치 점수 | 내 `AMyPlayerState` | 그렇다. 폰보다 늦는 일이 많다 | 07-6. 같은 다시 시도 방식 |
| 점수판, 남은 시간 | 게임 스테이트 | 아주 잠깐 | 07-7. 바인딩 |

늦게 오는 값을 다루는 방법은 세 가지입니다.

| 방법 | 동작 | 장점 | 단점 |
|---|---|---|---|
| **다시 시도**(Chapter 02의 02-6) | 등록이 실패하면 잠시 뒤 다시 등록한다 | 등록된 뒤에는 바뀔 때만 갱신한다 | 노드가 몇 개 늘어난다 |
| **바인딩**(언리얼 엔진 과정 25-7) | 화면을 그릴 때마다 다시 읽는다 | 늦게 와도, 폰이 바뀌어도 저절로 맞는다 | 값이 그대로여도 매 프레임 계산한다 |
| **C++ 알림** | 도착하는 순간 엔진이 부르는 함수(`OnRep_PlayerState`, `OnRep_Pawn` 등)를 재정의한다 | 가장 정확하다 | C++ 코드와 위젯 사이에 연결이 하나 더 필요하다 |

체력바는 Chapter 02에서 다시 시도 방식으로 고쳤습니다. 체력 퍼센트는 언리얼 엔진 과정 Chapter 29의 29-3에서 `BlueprintPure`로 만든 `UHealthComponent::GetHealthPercent`로 읽고, 바뀔 때는 `OnHealthChanged` 방송(클라이언트에서는 Chapter 02의 `OnRep_CurrentHealth`가 방송)을 받습니다. 처치 점수도 같은 모양으로 맞춥니다. 한 위젯 안에서 같은 문제를 같은 방법으로 풀어 두면, 나중에 탄약이나 팀 표시를 더할 때도 그대로 따라 만들 수 있습니다.

리슨 서버로 실행해 서로 때렸을 때 **서버 창과 클라이언트 창 양쪽에서** 맞은 사람의 체력바만 줄어드는지 먼저 확인합니다. 클라이언트 창의 체력바가 멈춰 있다면 Chapter 02의 02-6을 다시 따라 합니다.

### 07-6 내 점수 — 플레이어 스테이트가 늦게 올 때

이제 내 점수를 HUD에 띄웁니다. 점수는 처치할 때만 바뀌므로 07-4에서 만든 `OnKillScoreChanged` 방송을 받아 바뀔 때만 갱신합니다. 문제는 07-5에서 본 도착 순서입니다. 클라이언트에서는 내 플레이어 스테이트가 위젯보다, 그리고 흔히 폰보다도 늦게 옵니다. **Event Construct**에서 한 번만 등록을 시도하면 클라이언트 창에서는 캐스트가 실패하고, **Event Construct**는 다시 실행되지 않으므로 점수가 `0`에 멈춥니다.

그래서 Chapter 02의 02-6에서 체력바에 쓴 **다시 시도**를 그대로 씁니다. 캐스트가 실패하면 `0.2`초 기다렸다가 같은 캐스트로 되돌아가고, 성공할 때까지 반복합니다.

체력바의 다시 시도와 점수의 다시 시도가 서로를 기다리지 않도록 먼저 **Event Construct** 뒤를 둘로 나눕니다.

1. `WBP_HealthBar`의 그래프에서 **Event Construct**와 `Cast To MyCharacter` 사이의 실행 선을 끊고, 그 사이에 `Sequence` 노드를 넣는다. **Then 0**을 `Cast To MyCharacter`에 잇는다.

**Sequence**는 출력 실행 핀을 위에서부터 차례로 실행하는 노드입니다. **Then 0** 쪽에서 `Delay`를 만나 기다리는 동안에도 **Then 1** 쪽은 바로 실행되므로, 폰이 늦게 와도 점수 등록이 막히지 않습니다.

이제 점수 쪽을 만듭니다.

2. 디자이너에서 체력바 아래에 **텍스트**를 추가하고 이름을 `ScoreText`로 바꾼 뒤 **변수 여부**에 체크한다. 기본 글자는 `처치 0`으로 둔다.
3. 그래프에서 `Get Owning Player`를 만들고, 그 핀에서 `Player State`(Get)를 꺼낸다.
4. `Player State`를 `Cast To MyPlayerState`에 연결하고, `Sequence`의 **Then 1**을 캐스트의 입력 실행 핀에 잇는다.
5. 캐스트의 **As My Player State** 핀에서 `Bind Event to On Kill Score Changed`를 꺼내 성공 실행 핀에 잇는다.
6. 그 노드의 빨간 **Event** 핀을 끌어 **커스텀 이벤트 추가**를 고르고 이름을 `HandleKillScoreChanged`로 짓는다. `New Score` 핀이 달려 있다.
7. `Format Text` 노드를 만들고 **Format**에 `처치 {Score}`를 적는다. `HandleKillScoreChanged`의 `New Score`를 **Score** 핀에 연결한다.
8. 변수 `ScoreText`에서 `SetText (Text)`를 만들어 `HandleKillScoreChanged`의 실행 핀을 잇고, `Format Text`의 결과를 **In Text**에 연결한다.
9. `Bind Event` 노드 뒤에 `HandleKillScoreChanged` 호출 노드를 잇고, 캐스트 결과에서 `Kill Score`를 꺼내 **New Score**에 연결한다. 처음 값을 한 번 그리는 줄이다.
10. 캐스트의 **Cast Failed** 실행 핀을 끌어 `Delay` 노드를 만들고 **Duration**을 `0.2`로 한다.
11. `Delay`의 **Completed** 핀을 `Cast To MyPlayerState`의 입력 실행 핀에 연결한다. **Then 1**에서 오는 선과 함께 실행 선 두 개가 들어간다.
12. 컴파일하고 저장한다.

![처치 점수 그래프: 1 Sequence, 2 Then 1에서 Cast To MyPlayerState, 3 Bind Event와 처음 값 호출, 4 Cast Failed에서 Delay 0.2, 5 Completed에서 캐스트로 되돌아가는 선, 6 HandleKillScoreChanged에서 Format Text와 SetText](./img/07-killscore-graph.png)

#### 노드 해석

- `Get Owning Player`는 위젯을 만든 컨트롤러, 곧 `AMyPlayerController`입니다. 그 컨트롤러의 `Player State`가 **내** 플레이어 스테이트입니다. 컨트롤러는 위젯을 만든 주인이므로 이미 있고, 늦게 오는 것은 `Player State` 쪽입니다.
- `Player State`와 `Get Owning Player`는 실행 핀이 없는 순수 노드라서 캐스트가 실행될 때마다 다시 계산됩니다. 0.2초 뒤 다시 캐스트할 때 그사이 플레이어 스테이트가 도착했다면 이번에는 성공합니다. Chapter 02의 02-6과 같은 원리입니다.
- 캐스트가 성공하면 **Cast Failed** 쪽으로 가지 않으므로 되풀이가 저절로 끝나고, 등록도 한 번만 일어납니다.
- 9번의 직접 호출은 Chapter 02의 02-6에서 `Set Percent`로 처음 값을 넣은 것과 같은 이유입니다. 방송은 점수가 **바뀔 때만** 오므로, 등록하기 전에 이미 오른 점수는 직접 그려야 합니다. 빼면 처치하기 전까지 디자이너의 기본 글자가 그대로 남습니다.
- `Kill Score`는 언리얼 엔진 과정 Chapter 24에서 `BlueprintReadOnly`로 열어 둔 변수를 읽는 노드입니다.
- `Sequence`를 쓰지 않고 체력 쪽 `Set Percent` 뒤에 점수 캐스트를 이어도 동작은 합니다. 다만 그러면 폰이 올 때까지 점수 등록도 기다리게 되어, 두 문제가 섞여 원인을 찾기 어려워집니다.

| 창 | 위젯이 만들어질 때 | 이후 |
|---|---|---|
| 서버 창 | 내 플레이어 스테이트가 이미 있다. 첫 시도에 등록 | `AddKillScore` 안의 방송으로 갱신 |
| 클라이언트 창 | 대개 아직 없다. 0.2초마다 다시 시도 | 도착한 뒤 등록, `OnRep_KillScore`의 방송으로 갱신 |

리슨 서버로 실행합니다. 두 창 모두 시작한 직후 `처치 0`이 보이고, 클라이언트 창에서 적을 쓰러뜨리면 **클라이언트 창의** `ScoreText`만 `처치 1`로 바뀌고 서버 창은 `처치 0` 그대로면 성공입니다. 서버 창에서 처치하면 반대로 서버 창만 바뀌어야 합니다. 내 HUD에는 내 점수만 나와야 하기 때문입니다. 07-4처럼 지연을 준 뒤에도 클라이언트 창의 점수가 잠깐 늦게라도 맞게 나오는지 확인합니다.

| 증상 | 원인과 고치는 법 |
|---|---|
| 서버 창은 바뀌는데 클라이언트 창은 `처치 0`에 멈춘다 | **Cast Failed**에 `Delay`를 잇지 않아 한 번 실패한 뒤 다시 시도하지 않는다. 또는 07-4의 `DOREPLIFETIME`이 빠졌다 |
| 클라이언트 창은 바뀌는데 서버 창이 멈춘다 | `AddKillScore`에서 `Broadcast`를 빼먹었다. 서버에서는 `OnRep_KillScore`가 불리지 않는다 |
| 클라이언트 창에 상대(호스트)의 점수가 나온다 | `Get Owning Player` 대신 전역 함수 `Get Player State`(**Player State Index** `0`)를 썼다. 이 함수는 게임 스테이트의 `PlayerArray`에서 그 번호의 플레이어 스테이트를 꺼내므로, 클라이언트 창에서 `0`번이 나라는 보장이 없다 |
| 체력바가 움직이기 시작해야 점수가 나온다 | 1번의 `Sequence` 없이 점수 캐스트를 체력 쪽 뒤에 이었다. 폰을 기다리는 동안 점수 등록이 밀린다 |

### 07-7 모두의 점수판

내 점수뿐 아니라 모든 플레이어의 점수를 한눈에 보여 주는 점수판을 만듭니다. 처음 떠오르는 방법은 게임모드에 점수판 함수를 두는 것입니다. 언리얼 엔진 과정 Chapter 24의 24-8에서 게임모드가 `PlayerArray`를 돌며 점수를 확인했기 때문입니다. 그런데 이렇게 만들면 서버 창에서는 점수판이 나오고 클라이언트 창에서는 비어 있습니다. Chapter 04의 04-4 표대로 게임모드는 **서버에만** 있어서, 클라이언트에서 `Get Game Mode`는 `None`을 돌려주기 때문입니다.

같은 표에서 플레이어 스테이트는 모든 컴퓨터에 모두 있고, 게임 스테이트는 그 목록을 `PlayerArray`로 들고 있습니다. 다른 사람의 컨트롤러는 내 컴퓨터에 없지만 플레이어 스테이트는 있습니다. 점수판은 게임 스테이트에서 읽습니다.

1. 에디터를 닫고 Chapter 04에서 만든 `MyGameState`에 함수를 추가한다.

```cpp
// MyGameState.h 의 클래스 안
public:
	UFUNCTION(BlueprintPure, Category = Score)
	FString GetScoreboardText() const;
```

```cpp
// MyGameState.cpp
#include "MyPlayerState.h"

FString AMyGameState::GetScoreboardText() const
{
	TArray<const AMyPlayerState*> SortedStates;

	for (APlayerState* PlayerState : PlayerArray)
	{
		const AMyPlayerState* MyPlayerState = Cast<AMyPlayerState>(PlayerState);
		if (MyPlayerState != nullptr)
		{
			SortedStates.Add(MyPlayerState);
		}
	}

	SortedStates.Sort([](const AMyPlayerState& A, const AMyPlayerState& B)
	{
		return A.GetKillScore() > B.GetKillScore();
	});

	FString Result;
	for (const AMyPlayerState* MyPlayerState : SortedStates)
	{
		Result += FString::Printf(TEXT("%s : %d\n"),
			*MyPlayerState->GetPlayerName(), MyPlayerState->GetKillScore());
	}

	return Result;
}
```

2. 빌드하고 에디터를 연다.

#### 코드 해석

- `PlayerArray`는 언리얼 엔진 과정 Chapter 24의 게임모드에서 쓴 것과 같은 배열입니다. 서버에서는 플레이어가 들어올 때, 클라이언트에서는 각 플레이어 스테이트가 복제되어 도착할 때 이 배열에 들어옵니다. 그래서 클라이언트에서도 읽을 수 있고, 늦게 들어온 플레이어도 도착하는 대로 목록에 나타납니다.
- 이 함수는 **복제되지 않습니다**. 각 컴퓨터가 자기에게 복제되어 있는 플레이어 스테이트를 읽어 자기 화면용 글자를 만듭니다. 서버가 점수판 글자를 만들어 보내는 것이 아니라 점수만 보내고, 글자는 받는 쪽에서 만듭니다. 글자보다 숫자가 훨씬 작으므로 통신량이 적습니다.
- 먼저 `AMyPlayerState`만 골라 `SortedStates`에 모은 뒤 `Sort`로 점수가 높은 순서로 줄 세웁니다. 포인터 배열이지만 `TArray::Sort`는 비교 함수에 포인터가 아닌 **참조**(`const AMyPlayerState&`)를 넘깁니다. 비교 함수의 매개변수를 포인터로 적으면 컴파일 오류가 납니다.
- `>`를 `<`로 바꾸면 점수가 낮은 사람이 위로 옵니다.
- `GetPlayerName()`은 플레이어 스테이트에 들어 있는 플레이어 이름입니다. 엔진이 처음부터 복제하는 값입니다. `NULL` 서브시스템에서는 컴퓨터 이름 뒤에 숫자가 붙은 긴 이름이, 스팀 서브시스템에서는 스팀 닉네임이 들어옵니다.

점수판은 여러 사람의 값을 모은 것이라 "누구 점수가 바뀌었다"는 방송 하나로 다루기 어렵습니다. 플레이어가 들어오고 나갈 때도 바뀝니다. 그래서 바인딩으로 매 프레임 다시 읽습니다. 남은 시간도 원래 1초마다 바뀌는 값이라 바인딩이 어울립니다.

3. `WBP_HealthBar`의 디자이너에서 오른쪽 위에 **텍스트** `ScoreboardText`를 추가하고, 앵커를 오른쪽 위로, **정렬**을 오른쪽으로 정한다.
4. 디테일 패널의 **텍스트** 옆 **바인드** 드롭다운에서 **바인딩 생성**을 고르고 함수 이름을 `GetScoreboard`로 바꾼다.
5. 함수 안에서 `Get Game State`를 `Cast To MyGameState`에 잇고, **As My Game State**에서 `Get Scoreboard Text`를 꺼내 **Return Value**에 연결한다. 캐스트 성공 실행 핀을 Return Node에 잇는다.
6. **Cast Failed** 쪽에는 Return Node를 하나 더 잇고 **Return Value**를 비워 둔다.
7. 화면 위쪽 가운데에 **텍스트** `TimeText`를 추가하고, 같은 방법으로 바인딩 함수 `GetTimeText`를 만든다. 5~6번처럼 `Cast To MyGameState`까지 잇고, **As My Game State**에서 Chapter 04의 `Get Remaining Seconds`를 꺼내 **Return Value**에 연결한다. 숫자를 글자로 바꾸는 변환 노드가 저절로 끼어든다.
8. 컴파일하고 저장한다.

![클라이언트가 적을 쓰러뜨린 뒤의 두 창: 1 왼쪽 위 처치 점수, 2 오른쪽 위 점수판, 3 위쪽 가운데 남은 시간](./img/07-score-hud-two-windows.png)

#### 노드 해석

- `Get Game State`는 이 컴퓨터의 게임 스테이트를 돌려줍니다. 게임 스테이트는 Chapter 04의 04-4 표대로 서버와 모든 클라이언트에 있습니다. 클라이언트에서도 복제되어 도착하기 전 아주 잠깐은 없을 수 있으므로 **Cast Failed** 쪽 Return Node를 둡니다. 바인딩이라 도착한 다음 프레임부터는 저절로 나옵니다.
- `Get Remaining Seconds`는 Chapter 04에서 `BlueprintPure`로 노출한 함수입니다. 값을 줄이는 일은 서버의 게임모드가 하고, 위젯은 복제된 값을 읽기만 합니다.
- 점수판을 바인딩으로 만들면 매 프레임 `GetScoreboardText`가 돌며 배열을 정렬합니다. 플레이어가 몇 명뿐이라 부담은 없지만, 수십 명이 되면 07-6처럼 바뀔 때만 다시 만드는 방식으로 바꿉니다.

리슨 서버로 실행해 확인합니다.

1. 두 창의 오른쪽 위에 이름 두 줄과 `0`점이 보이는지 본다.
2. 클라이언트 창에서 적을 쓰러뜨린다.
3. **서버 창과 클라이언트 창 양쪽의** 점수판에서 클라이언트 플레이어의 점수가 `1`이 되고 맨 위로 올라오면 성공입니다.
4. 두 창의 남은 시간이 같은 숫자로 함께 줄어드는지 본다.

### 07-8 로컬 UI와 공유 UI

지금까지 만든 HUD를 데이터가 어디서 오는지로 나누면 두 종류입니다. 내 화면에만 의미가 있는 **로컬 UI**와, 모든 플레이어가 같은 값을 보는 **공유 UI**입니다.

| 구분 | UI | 위젯이 읽는 곳 | 읽는 노드 | 값을 바꾸는 곳 | 갱신 방법 |
|---|---|---|---|---|---|
| 로컬 | 내 체력바 | 내 폰의 `HealthComponent` | `Get Owning Player Pawn` | 서버의 `ReduceHealth`, `Heal` | 델리게이트 + 다시 시도(Chapter 02의 02-6) |
| 로컬 | 내 처치 점수 | 내 `AMyPlayerState` | `Get Owning Player` → `Player State` | 서버의 `AddKillScore` | 델리게이트 + 다시 시도(07-6) |
| 공유 | 점수판 | 게임 스테이트의 `PlayerArray` | `Get Game State` | 서버의 `AddKillScore` | 바인딩(07-7) |
| 공유 | 남은 시간 | `AMyGameState` | `Get Game State` | 서버 게임모드의 타이머 | 바인딩(07-7) |
| 로비 | 상태 문구, 방 목록 | `UMyGameInstance` | `Get Game Instance` | 세션 완료 델리게이트 | 델리게이트(07-2, 07-3) |

표에서 두 가지 규칙이 보입니다.

- **값을 바꾸는 곳은 모두 서버입니다.** 위젯은 어느 컴퓨터에서든 읽기만 합니다. 위젯에서 점수나 체력을 바꾸는 노드를 부르면 그 창에서만 값이 바뀐 가짜 상태가 생깁니다.
- **로컬 UI는 "Owning"이 붙은 노드로 읽습니다.** 위젯의 소유 플레이어를 거쳐야 그 컴퓨터의 **내** 값이 나옵니다. 전역 함수 `Get Player State`나 `Get Player Pawn`에 번호를 넣어 읽으면 창마다 다른 사람의 값이 나올 수 있습니다.

UI를 새로 만들 때는 "이 값을 누가 알아야 하는가"를 먼저 정하고, Chapter 04의 04-7 표에서 그 값이 있어야 할 클래스를 고른 다음, 위젯이 그 클래스에서 읽게 합니다. 위젯이 게임모드에서 직접 읽게 만들면 서버 창에서만 동작합니다.

위젯을 띄우는 코드도 다시 봅니다. 언리얼 엔진 과정 Chapter 25의 25-6에서 `AMyPlayerController::BeginPlay`에 넣은 확인입니다.

```cpp
// MyPlayerController.cpp 의 BeginPlay 안 — 언리얼 엔진 과정 Chapter 25 그대로
if (IsLocalController() && HudClass != nullptr)
{
	HudWidget = CreateWidget<UUserWidget>(this, HudClass);
	if (HudWidget != nullptr)
	{
		HudWidget->AddToViewport();
	}
}
```

플레이어 컨트롤러가 어느 컴퓨터에 있는지는 Chapter 04의 04-4 표대로입니다. 리슨 서버에는 호스트의 컨트롤러와 클라이언트 몫의 컨트롤러가 **둘 다** 있고, 둘 다 `BeginPlay`가 실행됩니다.

| `BeginPlay`가 실행되는 컨트롤러 | 컴퓨터 | `IsLocalController()` | HUD를 만드나 |
|---|---|---|---|
| 호스트의 컨트롤러 | 서버 | 참 | 만든다 |
| 클라이언트 몫의 컨트롤러 | 서버 | 거짓 | 만들지 않는다 |
| 클라이언트의 컨트롤러 | 클라이언트 | 참 | 만든다 |

`IsLocalController()` 확인을 빼면 서버가 클라이언트 몫의 컨트롤러로도 위젯을 만들려고 합니다. 그 컨트롤러는 서버 컴퓨터에 화면이 없는 플레이어라 엔진이 위젯 만들기를 거부하고 출력 로그에 오류를 남기며, 플레이어가 들어올 때마다 오류가 쌓입니다. 반대로 Chapter 04의 04-3에서 본 대로 `HasAuthority()`로 바꾸면 클라이언트 창에는 HUD가 아예 뜨지 않습니다. "내 화면"을 묻는 확인은 `IsLocalController()`입니다.

### 07-9 따라하기 — 로비와 점수 UI

처음부터 다시 만들며 순서를 익힙니다.

1. `MyGameInstance.h`에 `FOnLobbyStatusChangedSignature`와 `OnLobbyStatusChanged`(`BlueprintAssignable`)를 추가한다.
2. Chapter 06의 `PrintSessionLog` 끝에 `OnLobbyStatusChanged.Broadcast(Message);`를 넣는다.
3. `ServerListText`와 `GetServerListText`를 추가하고, `RefreshServerList`에서 목록을 비운 뒤, `OnFindSessionsComplete`에서 방마다 `[번호] 이름 (현재/최대)` 한 줄을 모은 다음 `Join: found N session(s)`를 `PrintSessionLog`로 남긴다.
4. 에디터를 닫고 빌드한다.
5. `WBP_Lobby`에 `StatusText`, `ServerListText`, 스핀 박스 `RoomIndex`를 추가한다.
6. **Event Construct**에서 게임 인스턴스를 캐스트해 `LobbyGameInstance`로 승격하고, `Bind Event to On Lobby Status Changed`에 `HandleLobbyStatus`를 등록해 두 글자를 갱신한다.
7. **참가** 버튼이 `RoomIndex` 값을 `Truncate`해 `Join`에 넘기게 한다.
8. 넷 모드 **Play Standalone**, 플레이어 수 `2`, 실행 방식 **독립형 게임**으로 방을 만들고, 다른 창에서 목록을 보고 번호를 골라 참가한다.
9. `AMyPlayerState`의 `KillScore`를 `ReplicatedUsing = OnRep_KillScore`로 바꾸고 `GetLifetimeReplicatedProps`에 등록한다.
10. `OnKillScoreChanged`를 추가하고, `AddKillScore`에 `HasAuthority()` 가드, `ForceNetUpdate()`, 방송을 넣는다. `OnRep_KillScore`와 `Reset`에서도 방송한다.
11. 넷 모드 **Play As Listen Server**로 바꾸고, 클라이언트 창에서 적을 쓰러뜨려 임시 로그의 `KillScore`가 두 창에서 맞는지 본 뒤 로그를 지운다.
12. 리슨 서버로 서로 때려 두 창의 체력바가 맞게 줄어드는지 본다. 클라이언트 창이 멈춰 있으면 Chapter 02의 02-6대로 **Cast Failed** → `Delay 0.2` → 캐스트 다시 시도를 넣는다.
13. **Event Construct** 뒤에 `Sequence`를 넣고, **Then 1**에서 `Get Owning Player` → `Player State` → `Cast To MyPlayerState` → `Bind Event to On Kill Score Changed` → 처음 값 호출을 잇는다. **Cast Failed**는 `Delay 0.2`를 거쳐 캐스트로 되돌린다. `HandleKillScoreChanged`에서 `ScoreText`에 `처치 {Score}`를 쓴다.
14. `AMyGameState`에 `GetScoreboardText`를 추가하고, `ScoreboardText`와 `TimeText`를 바인딩으로 연결한다.
15. 플레이어 수 `2`로 실행해 확인한다. 내 체력바와 `ScoreText`는 그 창 플레이어의 값만, 점수판과 남은 시간은 두 창에서 같은 값을 보여야 한다.
16. 네트워크 에뮬레이션이나 `Net PktLag=200`으로 지연을 준 뒤 15번을 다시 확인한다. 클라이언트 창의 점수와 체력바가 잠깐 늦게라도 결국 맞는 값을 보이면 완성입니다.

Chapter 08에서는 이 UI 위에 한 판의 시작과 끝을 얹어, 승자를 게임 스테이트로 알리고 모두의 화면에 결과를 띄웁니다.

## 연습문제

### 1. 클라이언트에서 점수 올리기

어떤 학생이 테스트를 위해 `WBP_HealthBar`에 버튼을 만들고, 누르면 내 `AMyPlayerState`의 `AddKillScore`를 부르게 했습니다(블루프린트에서 부를 수 있게 `UFUNCTION(BlueprintCallable)`을 붙였다고 합시다). 리슨 서버의 **클라이언트 창**에서 이 버튼을 누르면 서버 창과 클라이언트 창의 `ScoreText`가 각각 어떻게 되는지 쓰세요. 07-4의 `HasAuthority()` 가드가 있을 때와 없을 때를 나눠 쓰세요.

<details>
<summary>정답</summary>

가드가 있으면 두 창 모두 그대로입니다. 클라이언트에서는 `HasAuthority()`가 거짓이라 함수가 바로 돌아갑니다.

가드가 없으면 클라이언트 창의 `ScoreText`만 `처치 1`이 되고 서버 창은 그대로입니다. 클라이언트가 자기 복사본의 값을 바꾸고 방송했을 뿐 서버의 값은 그대로이기 때문입니다. 이 가짜 값은 서버의 점수가 실제로 바뀌어 새 값이 복제될 때 덮어써집니다. 점수를 바꾸려면 Chapter 03처럼 Server RPC로 서버에 요청해야 합니다.

</details>

### 2. 클라이언트 창에서만 멈춘 점수

**Cast Failed** 쪽의 `Delay` 되풀이를 만들지 않고, **Event Construct**에서 곧바로 `Get Owning Player` → `Player State` → `Cast To MyPlayerState` → `Bind Event to On Kill Score Changed`를 한 번만 실행하게 했습니다. 이 버그는 서버 창과 클라이언트 창 중 어느 창에서 보이는지, 그 이유와 함께 한두 문장으로 쓰세요.

<details>
<summary>정답</summary>

클라이언트 창에서만 보입니다. 클라이언트에서는 위젯이 만들어질 때 내 플레이어 스테이트가 아직 복제되어 도착하지 않아 캐스트가 실패하고, 다시 시도하지 않으므로 끝까지 등록되지 않습니다. 서버 창에서는 플레이어 스테이트가 그 컴퓨터에서 직접 만들어져 이미 있으므로 문제가 드러나지 않습니다.

</details>

### 3. 상대 점수가 보이는 HUD

`ScoreText`의 값을 `Get Owning Player` 대신 전역 함수 `Get Player State`(**Player State Index** `0`)로 읽게 했더니, 서버 창은 맞는데 클라이언트 창에 호스트의 점수가 나왔습니다. 원인을 한 문장으로 쓰고, 어떻게 고칠지 쓰세요.

<details>
<summary>정답</summary>

`Get Player State`는 게임 스테이트의 `PlayerArray`에서 그 번호의 플레이어 스테이트를 꺼내는데, `PlayerArray`에는 모든 플레이어가 들어 있고 클라이언트 컴퓨터에서 `0`번이 그 창의 플레이어라는 보장이 없습니다. 위젯의 소유 플레이어를 거치는 `Get Owning Player` → `Player State`로 읽어 그 창의 플레이어 스테이트를 얻습니다.

</details>

### 4. 호스트 점수만 멈추는 버그

`AddKillScore`를 아래처럼 고쳤더니 클라이언트 창의 점수는 잘 바뀌는데, 호스트가 적을 쓰러뜨렸을 때 **서버 창의** `ScoreText`만 바뀌지 않습니다. 원인을 한 문장으로 쓰세요.

```cpp
void AMyPlayerState::AddKillScore()
{
	if (!HasAuthority())
	{
		return;
	}

	KillScore++;
	ForceNetUpdate();
}
```

<details>
<summary>정답</summary>

`OnKillScoreChanged.Broadcast`를 뺐기 때문입니다. 클라이언트에서는 `OnRep_KillScore`가 방송해 주지만 RepNotify는 서버에서 불리지 않으므로, 호스트의 HUD에는 아무도 점수가 바뀌었다고 알려 주지 않습니다. 점수판은 바인딩이라 서버 창에서도 바뀌므로 `ScoreText`만 틀린 값을 보입니다.

</details>

### 5. 점수판을 어디에 둘까

다음 두 방법으로 점수판을 만들었을 때, 클라이언트 창의 점수판이 각각 어떻게 보이는지와 그 이유를 쓰세요.

- 가: `AMyGameMode`에 `GetScoreboardText`를 만들고 위젯에서 `Get Game Mode`를 캐스트해 읽는다.
- 나: `AMyGameState`에 `GetScoreboardText`를 만들고 위젯에서 `Get Game State`를 캐스트해 읽는다.

<details>
<summary>정답</summary>

가는 클라이언트 창에서 빈 점수판이 됩니다. 게임모드는 서버에만 있어 클라이언트에서 `Get Game Mode`가 `None`을 돌려주고 캐스트가 실패합니다. 서버 창에서만 동작합니다.

나는 두 창 모두 같은 점수판이 나옵니다. 게임 스테이트는 모든 컴퓨터에 복제되고, 그 `PlayerArray`에는 모든 플레이어의 플레이어 스테이트가 들어 있으며, `KillScore`도 복제되기 때문입니다.

</details>

---

[<< 이전 문서](./06-online-subsystem-session.md) / [다음 문서 >>](./08-server-model-gameflow.md)

[상위 문서로 돌아가기](./README.md)
