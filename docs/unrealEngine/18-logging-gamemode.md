# Chapter 18 로깅과 게임모드

> 이 장은 Chapter 17을 마친 뒤 합니다. Chapter 17의 `MyActor`(`Level`, `Power` 변수)와 Chapter 12에서 블루프린트로 배운 게임모드·폰·컨트롤러 개념을 씁니다.

## 학습 목표

- `UE_LOG`로 출력 로그에 값을 찍고 상세도를 구분해 쓸 수 있다.
- 프로젝트 전용 로그 카테고리와 호출 위치를 찍는 매크로를 만들 수 있다.
- `AGameModeBase`를 상속한 C++ 게임모드를 만들고 생성자에서 디폴트 폰과 플레이어 컨트롤러 클래스를 지정할 수 있다.
- `PostLogin`과 `OnPossess`에 로그를 찍어 플레이어가 입장하는 순서를 확인할 수 있다.
- 게임모드가 쓸 클래스를 `StaticClass`, `FClassFinder`, 블루프린트 자식 중 알맞은 방법으로 지정할 수 있다.

## 본문

### 18-1 출력 로그와 UE_LOG

블루프린트에서는 `Print String` 노드로 값을 화면에 띄워 확인했습니다. C++ 코드는 눈에 보이는 노드가 없어서, 함수가 정말 호출되는지, 변수에 어떤 값이 들어 있는지 알기가 더 어렵습니다. 그래서 C++에서는 실행 중에 글로 기록을 남기고 그 기록을 읽어 문제를 찾습니다. 프로그램이 실행 중에 남기는 기록을 **로그**(Log)라고 합니다.

언리얼의 로그는 **출력 로그**(Output Log) 창에서 봅니다. 에디터 아래쪽의 **출력 로그** 탭을 누르거나 메뉴 바의 **창 → 출력 로그**로 엽니다.

| 구역 | 하는 일 |
|---|---|
| 검색 칸 | 입력한 글자가 들어 있는 줄만 남긴다 |
| **필터** 버튼 | 상세도(오류·경고 등)나 카테고리별로 골라 본다 |
| 로그 목록 | 엔진과 코드가 남긴 로그가 시간 순서로 쌓인다 |
| 아래쪽 콘솔 입력 칸 | 콘솔 명령을 입력한다. 18-3에서 상세도를 바꿀 때 쓴다 |

로그를 남기는 매크로는 `UE_LOG`입니다. Chapter 17에서 만든 `MyActor`의 `BeginPlay`에 아래 코드를 넣고 빌드한 뒤 플레이합니다.

```cpp
void AMyActor::BeginPlay()
{
	Super::BeginPlay();

	UE_LOG(LogTemp, Warning, TEXT("MyActor BeginPlay"));
	UE_LOG(LogTemp, Warning, TEXT("Power = %f, Level = %d"), Power, Level);
	UE_LOG(LogTemp, Warning, TEXT("Name = %s"), *GetName());
}
```

```text
LogTemp: Warning: MyActor BeginPlay
LogTemp: Warning: Power = 10.000000, Level = 1
LogTemp: Warning: Name = MyActor_0
```

#### 코드 해석

- `UE_LOG(카테고리, 상세도, TEXT("내용"), 값...)` 형태로 씁니다. 앞의 세 칸은 꼭 있어야 하고, 내용에 값 자리를 넣었으면 그 수만큼 뒤에 값을 붙입니다.
- `LogTemp`는 임시 확인용으로 누구나 쓸 수 있는 카테고리입니다. 18-3에서 프로젝트 전용 카테고리로 바꿉니다.
- `Warning`은 상세도입니다. 출력 로그에 노란색으로 표시되어 눈에 잘 띕니다.
- `TEXT("...")`는 글자를 언리얼이 쓰는 문자 형식(`TCHAR`)으로 바꿔 줍니다. `UE_LOG`의 내용 칸에서 빼면 컴파일 오류가 납니다.
- `%d`는 정수, `%f`는 실수, `%s`는 문자열이 들어갈 자리입니다. C 언어의 `printf`와 같은 방식입니다. `Power`는 `float`라 `%f`, `Level`은 `int32`라 `%d`입니다. 둘을 바꿔 쓰면 컴파일은 되지만 엉뚱한 숫자가 찍힙니다.
- `%s`에 `FString`을 넣을 때는 앞에 `*`를 붙입니다. `*`는 `FString` 안의 글자 배열을 꺼내 줍니다. `GetName()`은 액터의 이름을 `FString`으로 돌려줍니다.

출력 로그에 노란 줄 세 개가 찍히면 성공입니다. 레벨에 `MyActor`를 두 개 놓았다면 줄이 두 번씩, 이름 끝 숫자만 다르게 찍힙니다.

자주 하는 실수는 두 가지입니다.

- **`*` 없이 `FString`을 넘김**: `TEXT("Name = %s"), GetName()`처럼 쓰면 컴파일 오류가 납니다. `*GetName()`으로 고칩니다.
- **로그가 아예 안 보임**: 레벨에 `MyActor`를 놓지 않았거나, 빌드 없이 플레이한 경우입니다. 레벨에 액터가 있는지 확인하고 다시 빌드합니다.

로그는 출력 로그 창에만 남습니다. 블루프린트의 `Print String`처럼 게임 화면 왼쪽 위에 글자를 띄우고 싶으면 `GEngine->AddOnScreenDebugMessage`를 씁니다.

```cpp
#include "Engine/Engine.h"

if (GEngine != nullptr)
{
	GEngine->AddOnScreenDebugMessage(-1, 3.0f, FColor::Yellow, TEXT("MyActor BeginPlay"));
}
```

#### 코드 해석

- `GEngine`은 엔진 전체를 가리키는 전역 포인터입니다. 엔진이 준비되기 전에는 비어 있을 수 있어 `nullptr`인지 먼저 확인합니다.
- 첫 값 `-1`은 "새 줄로 추가한다"는 뜻입니다. 0 이상의 번호를 주면 같은 번호의 메시지를 덮어씁니다.
- `3.0f`는 화면에 남아 있는 초, `FColor::Yellow`는 글자 색입니다.

| 방법 | 보이는 곳 | 쓰임 |
|---|---|---|
| `Print String` 노드 | 게임 화면과 출력 로그 | 블루프린트에서 빠르게 확인 |
| `UE_LOG` | 출력 로그와 로그 파일 | C++에서 기록을 남기고 검색·필터로 찾기 |
| `AddOnScreenDebugMessage` | 게임 화면 | C++에서 플레이 중에 바로 눈으로 확인 |

화면 메시지는 금방 사라지고 검색할 수 없으므로, 이후 장에서는 주로 `UE_LOG`를 씁니다.

### 18-2 카테고리와 상세도

플레이 한 번에 엔진이 남기는 로그만 수백 줄입니다. 그 사이에서 내가 남긴 줄을 찾고, 중요한 줄만 골라 보려면 로그마다 이름표와 중요도가 붙어 있어야 합니다.

출력 로그의 각 줄은 `LogTemp: Warning: 내용` 형태입니다. 맨 앞 단어가 **카테고리**(Category)이고, 로그를 주제별로 나누는 이름표입니다. 엔진이 남기는 로그는 `LogEditor`, `LogBlueprint`처럼 기능마다 카테고리가 다릅니다. 출력 로그 창의 **필터** 버튼으로 특정 카테고리만 골라 볼 수 있습니다.

두 번째 단어는 **상세도**(Verbosity)이고, 로그가 얼마나 중요한지를 나타냅니다.

| 상세도 | 의미 | 표시 |
|---|---|---|
| `Fatal` | 더 진행할 수 없는 오류. 프로그램이 종료된다 | 빨간색 |
| `Error` | 오류 | 빨간색 |
| `Warning` | 경고 | 노란색 |
| `Display` | 일반 정보 | 흰색 |
| `Log` | 일반 정보. 파일에 기록된다 | 흰색 |
| `Verbose` | 자세한 정보. 평소에는 보이지 않는다 | |
| `VeryVerbose` | 매우 자세한 정보. 평소에는 보이지 않는다 | |

표의 위쪽일수록 중요합니다. 개발 중 임시로 확인하는 로그는 눈에 띄는 `Warning`을 자주 쓰고, 실제 문제 상황에는 `Error`를 씁니다. `Fatal`은 그 줄에서 에디터가 멈추므로 확인용으로 쓰면 안 됩니다.

출력 로그에서 경고와 오류만 보는 방법입니다.

1. 출력 로그 창의 **필터** 버튼을 누른다.
2. **상세 정보** 묶음의 **메시지** 줄에서 **없음**을 누른다. **경고**와 **오류** 줄은 **필터링됨** 그대로 둔다.
3. 플레이해서 노란 줄과 빨간 줄만 남는지 확인한다.

목록에서 `LogTemp: Warning` 줄만 남으면 성공입니다. 확인이 끝나면 **메시지** 줄을 다시 **필터링됨**으로 돌려 둡니다. 필터를 켜 둔 것을 잊으면 "로그가 안 찍힌다"고 착각하기 쉽습니다.

![1 출력 로그의 필터 버튼, 2 메시지 줄을 없음으로 바꾼 상세 정보 묶음, 3 남은 LogTemp Warning 세 줄](./img/18-output-log-filter.png)

### 18-3 프로젝트 전용 카테고리 만들기

`LogTemp`는 엔진 플러그인이나 다른 사람이 만든 코드도 함께 씁니다. 로그가 많아지면 `LogTemp`로 필터를 걸어도 내가 남긴 것만 골라 내기 어렵습니다. 그래서 프로젝트 전용 카테고리를 만들어 둡니다. 그러면 검색 칸에 카테고리 이름 하나만 넣어 내 로그만 볼 수 있습니다.

`Source/Practice` 폴더에는 프로젝트 이름과 같은 `Practice.h`와 `Practice.cpp`가 있습니다. Visual Studio의 솔루션 탐색기에서 `Games/Practice/Source/Practice` 아래에 보입니다. 이 두 파일에 한 줄씩 추가합니다.

```cpp
// Practice.h
#pragma once

#include "CoreMinimal.h"

DECLARE_LOG_CATEGORY_EXTERN(PracticeLog, Log, All);
```

```cpp
// Practice.cpp 의 #include 아래
DEFINE_LOG_CATEGORY(PracticeLog);
```

#### 코드 해석

- `DECLARE_LOG_CATEGORY_EXTERN`은 카테고리를 선언합니다. "이런 이름의 카테고리가 어딘가에 있다"고 알리는 줄이라 헤더에 둡니다. 괄호 안은 순서대로 카테고리 이름, 실행 중 기본 상세도, 컴파일에 포함할 최대 상세도입니다.
- 두 번째 값 `Log`는 `Log`와 그보다 중요한 로그만 기본으로 보이게 한다는 뜻입니다. `Verbose` 이하는 따로 켜야 보입니다.
- 세 번째 값 `All`은 모든 상세도의 로그를 빌드 결과에 넣는다는 뜻입니다. 여기를 `Warning`으로 바꾸면 `Log`, `Verbose` 줄은 아예 컴파일되지 않아 나중에 켤 수도 없습니다.
- `DEFINE_LOG_CATEGORY`는 선언한 카테고리의 실체를 만듭니다. `.cpp` 파일 한 곳에만 적습니다. 헤더에 적으면 그 헤더를 포함한 `.cpp`마다 실체가 생겨 "이미 정의되어 있다"는 링크 오류(`LNK2005`)가 납니다.

카테고리를 쓰려는 파일에서 `#include "Practice.h"`를 추가하면 `UE_LOG(PracticeLog, Warning, TEXT("..."))`처럼 쓸 수 있습니다. 18-1의 `MyActor` 코드에서 `LogTemp`를 `PracticeLog`로 바꾸고 플레이해, 줄 맨 앞이 `PracticeLog:`로 바뀌면 성공입니다.

평소에 숨겨 둔 `Verbose` 로그는 필요할 때만 켭니다. 출력 로그 아래쪽 콘솔 입력 칸에 다음 명령을 입력하고 `Enter`를 누릅니다.

```text
Log PracticeLog Verbose
```

#### 코드 해석

- `Log 카테고리 상세도` 형식의 콘솔 명령입니다. 지금 실행 중인 동안만 `PracticeLog`의 기본 상세도를 `Verbose`로 낮춥니다.
- 다시 숨기려면 `Log PracticeLog Log`를 입력합니다. 에디터를 다시 켜면 헤더에 적은 기본값 `Log`로 돌아갑니다.

### 18-4 호출 위치를 찍는 로그 매크로

로그가 많아지면 "이 줄은 어느 함수에서 찍힌 것인가"를 알기 어려워집니다. 로그 문장마다 `TEXT("AMyActor::BeginPlay ...")`처럼 함수 이름을 손으로 적으면 함수 이름을 바꿀 때 로그 글자도 일일이 고쳐야 합니다. 그래서 함수 이름과 줄 번호를 자동으로 붙여 주는 **매크로**(Macro)를 만들어 둡니다. 매크로는 컴파일 직전에 이름을 정해 둔 코드 조각으로 바꿔 넣는 기능입니다. `Practice.h`의 카테고리 선언 아래에 추가합니다.

```cpp
// Practice.h
#define PLOG_CALLINFO (FString(__FUNCTION__) + TEXT("(") + FString::FromInt(__LINE__) + TEXT(")"))

#define PLOG_S(Verbosity) UE_LOG(PracticeLog, Verbosity, TEXT("%s"), *PLOG_CALLINFO)

#define PLOG(Verbosity, Format, ...) UE_LOG(PracticeLog, Verbosity, TEXT("%s %s"), *PLOG_CALLINFO, *FString::Printf(Format, ##__VA_ARGS__))
```

#### 코드 해석

- `__FUNCTION__`과 `__LINE__`은 컴파일러가 채워 주는 현재 함수 이름과 줄 번호입니다. 매크로는 쓰인 자리에 그대로 펼쳐지므로, `PLOG_CALLINFO`가 정의된 `Practice.h`가 아니라 `PLOG`를 쓴 함수의 이름과 줄이 들어갑니다.
- `PLOG_CALLINFO`는 `함수이름(줄번호)` 모양의 `FString`을 만듭니다. `FString::FromInt`는 정수를 글자로 바꿉니다.
- `PLOG_S`는 위치만 찍습니다. 이 함수가 호출되는지만 확인할 때 씁니다. 이름 끝의 `S`는 짧다(Short)는 뜻으로 붙였습니다.
- `PLOG`는 위치와 함께 내용을 찍습니다. `...`는 값을 몇 개든 받겠다는 뜻이고, 받은 값은 `__VA_ARGS__` 자리에 들어갑니다. 앞의 `##`는 값을 하나도 주지 않았을 때 남는 쉼표를 지워 줍니다.
- `FString::Printf`는 화면에 출력하지 않고 형식에 맞춘 문자열을 만들어 돌려주는 함수입니다. 그 결과를 `*`로 꺼내 `UE_LOG`의 두 번째 `%s` 자리에 넣습니다.
- `#define` 한 줄은 줄바꿈 없이 이어 써야 합니다. 중간에서 `Enter`를 치면 매크로가 거기서 끝나 컴파일 오류가 납니다.

`MyActor.cpp`에서 써 봅니다.

```cpp
#include "Practice.h"

void AMyActor::BeginPlay()
{
	Super::BeginPlay();

	PLOG_S(Warning);
	PLOG(Warning, TEXT("Power = %f"), Power);
}
```

```text
PracticeLog: Warning: AMyActor::BeginPlay(18)
PracticeLog: Warning: AMyActor::BeginPlay(19) Power = 10.000000
```

#### 코드 해석

- 맨 위 `#include "Practice.h"`가 있어야 `PLOG` 매크로와 `PracticeLog` 카테고리를 쓸 수 있습니다. 빼면 "`PLOG`를 찾을 수 없다"는 컴파일 오류가 납니다.
- `PLOG_S(Warning);`은 위치만 찍으므로 첫 줄에는 `AMyActor::BeginPlay(18)`처럼 함수 이름과 줄 번호만 나옵니다.
- `PLOG(Warning, TEXT("Power = %f"), Power);`는 `UE_LOG`와 같은 방식으로 내용과 값을 받습니다. 다른 점은 카테고리를 적지 않아도 된다는 것과 앞에 위치가 붙는다는 것입니다.

출력 로그 줄 앞에 `AMyActor::BeginPlay`와 괄호 속 줄 번호가 붙어 찍히면 성공입니다. 괄호 안의 줄 번호는 코드 위치에 따라 달라집니다. `PLOG`라는 이름은 원하는 이름으로 바꿔도 되지만, 이후 장에서 디버깅할 때 이 이름 그대로 계속 쓰므로 바꾸지 않기를 권합니다.

### 18-5 게임모드 복습 — C++에서 보는 게임모드

Chapter 12의 12-4에서 본 것처럼 **게임모드**(Game Mode)는 레벨에 규칙을 부여하는 액터입니다. 플레이어가 어떻게 입장하고 어떤 폰을 받는지, 승리와 패배를 어떻게 판정하는지를 정합니다. Chapter 12에서는 블루프린트로 `BP_PracticeGameMode`, `BP_PracticePlayerController`, `BP_BallPawn`을 만들어 디폴트 폰을 바꾸고(12-6), 폰·컨트롤러·빙의가 무엇인지 확인했습니다(12-3). 여기서는 같은 일을 C++로 합니다. 블루프린트 게임모드로도 충분했는데 C++로 다시 만드는 이유는, Chapter 24에서 데미지와 점수를 집계하는 규칙처럼 복잡한 계산은 C++에 두는 편이 읽고 고치기 쉽기 때문입니다.

먼저 Chapter 12의 용어를 짧게 되짚습니다.

| 용어 | 한 줄 복습 |
|---|---|
| **폰**(Pawn) | 컨트롤러가 조종할 수 있는 액터. 사람처럼 걷는 폰은 **캐릭터**(Character) |
| **컨트롤러**(Controller) | 폰을 조종하는 주체. 사람이면 플레이어 컨트롤러, 컴퓨터면 AI 컨트롤러 |
| **빙의**(Possess) | 컨트롤러가 폰을 조종할 수 있는 상태가 되는 것. 컨트롤러 하나는 폰 하나만 조종한다 |
| **게임 스테이트** | 남은 시간, 팀 점수처럼 모두에게 같은 정보 |
| **플레이어 스테이트** | 내 처치 수처럼 플레이어마다 다른 정보 |

월드 세팅의 **선택된 게임 모드**를 펼치면 게임모드가 지정하는 클래스 목록이 보입니다. Chapter 12의 12-4에서는 이 칸들을 `BP_PracticeGameMode`의 디테일 패널 드롭다운으로 골랐습니다. C++에서는 이 칸 하나하나가 `AGameModeBase`의 변수입니다.

![1 게임 모드 오버라이드, 2 디폴트 폰 클래스, 3 HUD 클래스, 4 플레이어 컨트롤러 클래스, 5 게임 스테이트 클래스, 6 플레이어 스테이트 클래스, 7 관전자 클래스](./img/18-gamemode-classes.png)

| 월드 세팅 칸 | C++ 변수 | 변수의 자료형 |
|---|---|---|
| 디폴트 폰 클래스 | `DefaultPawnClass` | `TSubclassOf<APawn>` |
| HUD 클래스 | `HUDClass` | `TSubclassOf<AHUD>` |
| 플레이어 컨트롤러 클래스 | `PlayerControllerClass` | `TSubclassOf<APlayerController>` |
| 게임 스테이트 클래스 | `GameStateClass` | `TSubclassOf<AGameStateBase>` |
| 플레이어 스테이트 클래스 | `PlayerStateClass` | `TSubclassOf<APlayerState>` |
| 관전자 클래스 | `SpectatorClass` | `TSubclassOf<ASpectatorPawn>` |

**`TSubclassOf<T>`**는 "`T`이거나 `T`를 상속한 클래스"만 담을 수 있는 변수입니다. 객체가 아니라 클래스 자체를 담습니다. `DefaultPawnClass`는 `TSubclassOf<APawn>`이므로 폰 계열 클래스만 넣을 수 있고, `AMyActor`처럼 폰이 아닌 클래스를 넣으면 컴파일 오류가 납니다. 월드 세팅 드롭다운에 폰 계열만 보였던 이유도 이것입니다. HUD 클래스는 예전 방식의 UI라 이 과정에서는 쓰지 않고, UI는 Chapter 25에서 위젯 블루프린트로 만듭니다.

C++ 게임모드의 부모 클래스는 두 가지입니다.

| 클래스 | 특징 |
|---|---|
| `AGameModeBase` | 가장 기본이 되는 게임모드. 대부분의 게임에 쓴다 |
| `AGameMode` | `AGameModeBase`를 상속받아 대기·진행·종료 같은 경기 상태 관리를 더한 것. 대전 게임에 쓴다 |

이 과정은 `AGameModeBase`를 상속합니다. 경기 상태 관리가 필요하지 않은데 `AGameMode`를 고르면, 경기가 시작 상태가 되기 전에는 플레이어 폰이 만들어지지 않는 등 신경 쓸 것이 늘어납니다.

### 18-6 C++ 게임모드와 플레이어 컨트롤러 만들기

Chapter 12에서 `BP_PracticeGameMode`의 디폴트 폰 칸을 드롭다운으로 골랐다면, C++ 게임모드는 생성자에서 변수에 클래스를 넣어 같은 일을 합니다. 입장 순서를 확인하려면 플레이어 컨트롤러 쪽에서도 로그를 찍어야 하므로, 플레이어 컨트롤러 클래스도 함께 만듭니다.

1. 에디터에서 **툴 → 새로운 C++ 클래스**를 누른다.
2. 부모 클래스 목록에서 **Game Mode Base**를 고르고 **다음**을 누른다. 이름을 `MyGameMode`로 짓고 **클래스 생성**을 누른다.
3. 다시 **툴 → 새로운 C++ 클래스**를 누르고 **Player Controller**를 골라 이름을 `MyPlayerController`로 짓는다.
4. 에디터를 닫고 아래 코드를 넣는다.

```cpp
// MyPlayerController.h 의 클래스 안
public:
	virtual void PostInitializeComponents() override;

protected:
	virtual void OnPossess(APawn* InPawn) override;
```

```cpp
// MyPlayerController.cpp
#include "MyPlayerController.h"
#include "Practice.h"

void AMyPlayerController::PostInitializeComponents()
{
	Super::PostInitializeComponents();
	PLOG_S(Warning);
}

void AMyPlayerController::OnPossess(APawn* InPawn)
{
	PLOG(Warning, TEXT("Possess %s"), *InPawn->GetName());
	Super::OnPossess(InPawn);
}
```

#### 코드 해석

- `PostInitializeComponents`는 Chapter 17의 액터 생애 표에 있던 함수입니다. 플레이어 컨트롤러도 액터이므로, 이 함수가 찍히는 때가 곧 컨트롤러가 만들어진 때입니다.
- `OnPossess`는 컨트롤러가 폰에 빙의할 때 호출됩니다. 매개변수 `InPawn`이 빙의할 폰입니다. 엔진의 `AController`에서 `protected`로 선언되어 있어 자식에서도 `protected`에 둡니다.
- 두 함수 모두 `Super::`로 부모 함수를 꼭 부릅니다. `Super::OnPossess`를 빼면 로그는 찍히지만 실제 빙의가 일어나지 않아, 플레이해도 폰을 움직일 수 없습니다.
- `virtual`과 `override`는 C++ 과정에서 배운 가상 함수 재정의입니다. `override`를 붙이면 이름이나 매개변수를 잘못 적었을 때 컴파일러가 알려 줍니다.

```cpp
// MyGameMode.h 의 클래스 안
public:
	AMyGameMode();

	virtual void PostLogin(APlayerController* NewPlayer) override;
```

```cpp
// MyGameMode.cpp
#include "MyGameMode.h"
#include "Practice.h"
#include "MyPlayerController.h"
#include "GameFramework/DefaultPawn.h"

AMyGameMode::AMyGameMode()
{
	DefaultPawnClass = ADefaultPawn::StaticClass();
	PlayerControllerClass = AMyPlayerController::StaticClass();
}

void AMyGameMode::PostLogin(APlayerController* NewPlayer)
{
	PLOG(Warning, TEXT("PostLogin Begin"));
	Super::PostLogin(NewPlayer);

	APawn* Pawn = NewPlayer->GetPawn();
	PLOG(Warning, TEXT("PostLogin End : %s"), Pawn != nullptr ? *Pawn->GetName() : TEXT("No Pawn"));
}
```

#### 코드 해석

- 생성자는 Chapter 17에서처럼 클래스의 기본값을 정하는 곳입니다. 월드 세팅의 칸에 보이는 값이 바로 이 기본값입니다.
- `DefaultPawnClass`가 디폴트 폰 클래스 칸, `PlayerControllerClass`가 플레이어 컨트롤러 클래스 칸에 해당합니다.
- `클래스이름::StaticClass()`는 그 클래스 자체를 가리키는 정보를 돌려줍니다. 객체를 만드는 것이 아니라 "이 클래스로 만들어라"고 알려 주는 것입니다. 실제 폰과 컨트롤러는 플레이할 때 게임모드가 이 정보로 만듭니다.
- `ADefaultPawn`은 엔진이 제공하는 기본 폰입니다. 모형이 보이지 않는 카메라처럼 `W`·`A`·`S`·`D`와 마우스로 날아다니는 폰이라 따로 입력 설정 없이 바로 확인할 수 있습니다. 쓰려면 `GameFramework/DefaultPawn.h`를 포함해야 합니다.
- `PostLogin`은 플레이어 입장 처리가 끝날 때 게임모드가 호출하는 함수입니다. `Super::PostLogin` 안에서 폰 생성과 빙의가 일어나므로, 그 앞뒤에 로그를 찍으면 입장 과정이 그 사이에 끼어 찍힙니다.
- `GetPawn()`은 컨트롤러가 지금 조종하는 폰을 돌려줍니다. 폰을 만들지 못했으면 `nullptr`이므로 바로 `->GetName()`을 부르지 않고 먼저 확인합니다. 확인 없이 부르면 폰이 없을 때 에디터가 멈춥니다.
- `조건 ? A : B`는 조건이 참이면 `A`, 거짓이면 `B`를 고르는 삼항 연산자입니다. 두 값 모두 `%s`에 넣을 수 있는 글자 배열입니다.

5. Visual Studio에서 빌드하고 에디터를 다시 연다.

콘텐츠 브라우저의 `C++ 클래스/Practice` 폴더에 `MyGameMode`와 `MyPlayerController`가 보이면 성공입니다. 생성자를 고친 뒤에는 라이브 코딩보다 에디터를 끄고 빌드하는 방법이 확실합니다. Chapter 15에서처럼 라이브 코딩은 헤더나 생성자 기본값을 바꿨을 때 반영이 불완전할 수 있습니다.

### 18-7 게임모드를 레벨에 적용하기

클래스를 만들었다고 바로 쓰이지는 않습니다. 레벨이나 프로젝트에 "이 게임모드를 써라"고 지정해야 합니다. Chapter 12의 12-7에서 `BP_PracticeGameMode`를 지정한 곳과 같습니다.

| 위치 | 적용 범위 |
|---|---|
| **편집 → 프로젝트 세팅 → 맵 & 모드 → 기본 게임 모드** | 프로젝트의 모든 레벨 |
| **월드 세팅 → 게임 모드 오버라이드** | 지금 연 레벨만 |

월드 세팅에 값이 있으면 그 레벨에서는 프로젝트 세팅의 값보다 우선합니다. 연습 중에는 레벨 하나에만 적용하는 월드 세팅을 씁니다.

1. Chapter 15에서 만든 `L_Practice` 레벨을 연다.
2. 메뉴 바에서 **창 → 월드 세팅**을 누른다.
3. **게임 모드** 항목의 **게임 모드 오버라이드** 드롭다운에서 `MyGameMode`를 고른다.
4. **선택된 게임 모드**를 펼쳐 디폴트 폰 클래스가 `DefaultPawn`, 플레이어 컨트롤러 클래스가 `MyPlayerController`인지 확인한다. 두 칸은 회색으로 잠겨 있다.
5. 플레이한다.

플레이어 스타트 위치에서 화면이 시작되고 `W`·`A`·`S`·`D`와 마우스로 날아다닐 수 있으면 성공입니다. 레벨에 폰을 따로 배치하지 않았는데 폰이 생긴 것은, Chapter 12의 12-5에서 본 대로 게임모드가 입장 과정에서 디폴트 폰 클래스로 폰을 만들어 빙의시켰기 때문입니다.

4번에서 칸이 잠겨 있는 이유는 C++ 클래스의 기본값은 코드로만 바꿀 수 있기 때문입니다. 에디터에서 고르고 싶으면 18-9의 블루프린트 자식을 씁니다.

자주 하는 실수입니다.

- **드롭다운에 `MyGameMode`가 없음**: 빌드가 실패했거나 에디터를 다시 열지 않은 경우입니다. Visual Studio의 오류 목록을 확인하고 다시 빌드합니다.
- **폰이 여전히 예전 것**: 게임 모드 오버라이드를 다른 레벨에 지정한 경우입니다. 지금 연 레벨의 월드 세팅인지 확인합니다.

### 18-8 입장 순서를 로그로 확인하기

Chapter 12의 12-5에서는 플레이어가 입장할 때 게임모드가 컨트롤러를 만들고, 나타날 위치를 정하고, 폰을 만들어 빙의시킨다는 순서를 배웠습니다. 블루프린트에서는 이 순서를 눈으로 보기 어렵지만, C++에서는 각 단계의 함수를 재정의해 로그를 찍으면 실제 호출 순서를 그대로 확인할 수 있습니다. 18-6에서 이미 로그를 넣어 두었으므로 플레이하고 출력 로그를 봅니다.

```text
PracticeLog: Warning: AMyPlayerController::PostInitializeComponents(9)
PracticeLog: Warning: AMyGameMode::PostLogin(14) PostLogin Begin
PracticeLog: Warning: AMyPlayerController::OnPossess(14) Possess DefaultPawn_0
PracticeLog: Warning: AMyGameMode::PostLogin(18) PostLogin End : DefaultPawn_0
```

#### 코드 해석

- 첫 줄: 게임모드가 플레이어 컨트롤러를 만들었습니다. `PostLogin`보다 먼저 찍힙니다. 입장 처리는 컨트롤러를 만드는 데서 시작한다는 뜻입니다.
- 둘째 줄: 컨트롤러가 준비된 뒤 게임모드의 `PostLogin`이 시작됩니다.
- 셋째 줄: `Super::PostLogin` 안에서 폰이 만들어지고 컨트롤러가 빙의했습니다. `Begin`과 `End` 사이에 끼어 있는 것이 그 증거입니다.
- 넷째 줄: 입장 처리가 끝나 `GetPawn()`이 방금 빙의한 폰을 돌려줍니다. 셋째 줄과 같은 이름입니다.
- 폰 이름 끝 숫자와 괄호 속 줄 번호는 환경과 코드 위치에 따라 다를 수 있습니다. 순서가 같으면 됩니다.

네 줄이 이 순서로 찍히면 성공입니다. 12-5의 입장 순서를 함수 이름에 맞춰 정리하면 다음과 같습니다.

| 입장 단계 | 게임모드·컨트롤러의 함수 |
|---|---|
| 1 플레이어 컨트롤러를 만든다 | 게임모드 `Login` → 컨트롤러 `PostInitializeComponents` |
| 2 입장 마무리를 시작한다 | 게임모드 `PostLogin` |
| 3 나타날 위치를 정한다 | 게임모드 `ChoosePlayerStart` (레벨의 플레이어 스타트를 고른다) |
| 4 디폴트 폰 클래스로 폰을 만든다 | 게임모드 `SpawnDefaultPawnFor` |
| 5 폰에 빙의한다 | 컨트롤러 `Possess` → `OnPossess` |
| 6 입장 처리를 마친다 | 게임모드 `PostLogin`이 끝난다 |

3~5단계는 모두 `Super::PostLogin` 안에서 일어납니다. 그래서 입장한 플레이어에게 무언가를 해 주는 코드(환영 메시지, 시작 무기 지급 등)는 `PostLogin`에서 `Super::PostLogin`을 부른 **뒤**에 둡니다. 앞에 두면 아직 폰이 없습니다.

자주 하는 실수입니다.

- **`PostLogin End : No Pawn`이 찍힘**: 디폴트 폰 클래스가 비어 있거나, 폰을 만들 자리가 다른 물체와 겹쳐 생성에 실패한 경우입니다. 생성자의 `DefaultPawnClass` 줄과 플레이어 스타트 위치를 확인합니다.
- **컨트롤러 로그가 안 찍힘**: 생성자에 `PlayerControllerClass` 줄을 빠뜨려 엔진 기본 컨트롤러가 쓰인 경우입니다. 월드 세팅의 플레이어 컨트롤러 클래스 칸이 `MyPlayerController`인지 확인합니다.

### 18-9 블루프린트 클래스를 지정하는 두 방법

`StaticClass()`는 C++ 클래스에만 쓸 수 있습니다. 실제 게임에서는 C++ 캐릭터를 부모로 만든 블루프린트(메시와 애니메이션을 지정한 것)를 디폴트 폰으로 쓰는 경우가 대부분입니다. 블루프린트 클래스는 C++ 코드가 이름을 모르므로 다른 방법이 필요합니다. 방법은 두 가지입니다.

먼저 연습용 블루프린트 폰을 만듭니다.

1. 콘텐츠 브라우저에서 `Blueprints` 폴더를 만들고 연다.
2. 빈 곳을 우클릭해 **블루프린트 클래스**를 누른다.
3. 부모 클래스 선택 창의 **모든 클래스**에서 `DefaultPawn`을 찾아 고르고, 이름을 `BP_MyPawn`으로 짓는다.
4. `BP_MyPawn`을 열고 **컴포넌트** 패널에서 무브먼트 컴포넌트(`FloatingPawnMovement` 형식)를 고른 뒤, **디테일** 패널의 **최대 속도**(Max Speed)를 `300`으로 낮추고 컴파일·저장한다.

속도를 낮춘 것은 기본 `DefaultPawn`과 플레이 중에 구별하기 위해서입니다. `DefaultPawn`의 메시는 조종하는 본인에게는 보이지 않게 설정되어 있어서, 모양을 바꿔도 내 화면에서는 차이가 보이지 않습니다.

**방법 1 — 생성자에서 경로로 찾기**

Chapter 17에서 `FObjectFinder`로 에셋을 경로로 찾았습니다. 클래스를 경로로 찾을 때는 **`FClassFinder`**를 씁니다. `MyGameMode` 생성자의 `DefaultPawnClass` 줄을 아래처럼 바꿉니다.

```cpp
// MyGameMode.cpp 위쪽
#include "UObject/ConstructorHelpers.h"

// MyGameMode.cpp 생성자 안
static ConstructorHelpers::FClassFinder<APawn> PawnClassFinder(
	TEXT("/Game/Blueprints/BP_MyPawn"));

if (PawnClassFinder.Succeeded())
{
	DefaultPawnClass = PawnClassFinder.Class;
}
```

#### 코드 해석

- `FClassFinder<APawn>`은 경로에 있는 블루프린트 클래스를 찾아 `APawn` 계열인지 확인한 뒤 가져옵니다. 폰이 아닌 블루프린트 경로를 주면 찾지 못합니다.
- 경로의 `/Game`은 콘텐츠 브라우저의 `콘텐츠` 폴더입니다. 경로 끝에 `.uasset` 같은 확장자는 붙이지 않습니다.
- `static`은 Chapter 17의 `FObjectFinder`와 같은 이유로 붙입니다. 생성자가 여러 번 불려도 찾는 일은 한 번만 합니다.
- `Succeeded()`로 찾았는지 확인한 뒤 `.Class`를 넣습니다. 찾지 못했으면 `DefaultPawnClass`가 18-6의 `ADefaultPawn`으로 남아 있어 게임은 그대로 돌아갑니다.

빌드하고 플레이해 날아다니는 속도가 눈에 띄게 느려지고 `PostLogin End : BP_MyPawn_C_0`처럼 찍히면 성공입니다. 이름 끝의 `_C`는 블루프린트로 만든 클래스에 엔진이 붙이는 표시입니다.

`FClassFinder`에서 가장 흔한 실수는 경로입니다. 콘텐츠 브라우저에서 `BP_MyPawn`을 우클릭해 **레퍼런스 복사**로 얻은 글자는 `/Script/Engine.Blueprint'/Game/Blueprints/BP_MyPawn.BP_MyPawn'` 모양입니다. 이것을 그대로 넣으면 클래스가 아니라 블루프린트 에셋을 찾게 되어 실패합니다. 작은따옴표 안의 `/Game/Blueprints/BP_MyPawn`까지만 남기거나, 끝을 `BP_MyPawn.BP_MyPawn_C`로 고칩니다. 실패하면 플레이할 때가 아니라 에디터를 켤 때 출력 로그에 `CDO Constructor` 오류가 찍힙니다.

**방법 2 — 블루프린트 자식 게임모드에서 고르기**

`FClassFinder`는 경로가 코드에 박혀 있어서, Chapter 17에서 말한 대로 에셋을 옮기면 찾지 못합니다. 그래서 규칙은 C++ 게임모드에 두고, 어떤 클래스를 쓸지는 그 게임모드를 부모로 한 블루프린트에서 고르는 방법을 더 많이 씁니다.

1. 콘텐츠 브라우저의 `C++ 클래스/Practice` 폴더에서 `MyGameMode`를 우클릭하고 **MyGameMode 기반 블루프린트 클래스 생성**을 누른다.
2. 경로를 `Blueprints`로, 이름을 `BP_MyGameMode`로 짓는다.
3. `BP_MyGameMode`를 열고 **클래스 디폴트**를 누른다. **디테일** 패널의 **디폴트 폰 클래스**를 `SpectatorPawn`으로 바꾸고 컴파일·저장한다.
4. 월드 세팅의 **게임 모드 오버라이드**를 `BP_MyGameMode`로 바꾼다.
5. 플레이해 `PostLogin End` 로그에 `SpectatorPawn_0`처럼 다른 폰 이름이 찍히는지 확인한다.

이번에는 월드 세팅의 **선택된 게임 모드** 칸이 잠겨 있지 않아 드롭다운으로 바로 바꿀 수도 있습니다. 블루프린트 게임모드라서 에디터에서 기본값을 고칠 수 있기 때문입니다. 3번의 값은 C++ 생성자에서 정한 값을 덮어씁니다. `PostLogin`의 로그는 그대로 찍히므로, 규칙(C++)과 클래스 선택(블루프린트)이 나뉘어 있다는 것을 확인할 수 있습니다.

| 비교 | `StaticClass()` | `FClassFinder` | 블루프린트 자식 |
|---|---|---|---|
| 지정할 수 있는 클래스 | C++ 클래스만 | 블루프린트 클래스 | C++·블루프린트 모두 |
| 바꾸는 곳 | C++ 생성자 | C++ 생성자(경로 글자) | 에디터 디테일 패널 |
| 에셋을 옮기면 | 상관없음 | 찾지 못함 | 엔진이 참조를 고쳐 줌 |
| 기획자가 직접 바꾸기 | 어려움 | 어려움 | 쉬움 |

Chapter 19의 3인칭 템플릿 게임모드는 방법 1을 씁니다. 이 과정의 프로젝트에서는 두 방법을 모두 보게 되므로 둘 다 읽을 수 있어야 합니다.

### 18-10 따라하기 — 로그와 게임모드

1. `MyActor`의 `BeginPlay`에 `UE_LOG(LogTemp, Warning, ...)`로 `Level`(정수), `Power`(실수), `GetName()`(문자열)을 찍는다.
2. 출력 로그의 **필터**로 경고만 남겨 세 줄이 보이는지 확인하고 필터를 되돌린다.
3. `Practice.h`에 `DECLARE_LOG_CATEGORY_EXTERN(PracticeLog, Log, All);`, `Practice.cpp`에 `DEFINE_LOG_CATEGORY(PracticeLog);`를 추가한다.
4. `Practice.h`에 `PLOG_CALLINFO`, `PLOG_S`, `PLOG` 매크로를 추가한다.
5. `FloatingActor`의 `BeginPlay`에 `PLOG_S(Warning);`을 넣어 `AFloatingActor::BeginPlay(줄번호)`가 찍히는지 확인한다.
6. Chapter 16의 컨테이너 예제에서 `Total`과 `RifleAmmo` 값을 `PLOG`로 찍어 `60`과 `30`이 나오는지 확인한다.
7. **툴 → 새로운 C++ 클래스**로 `MyGameMode`(Game Mode Base)와 `MyPlayerController`(Player Controller)를 만든다.
8. `MyPlayerController`에 `PostInitializeComponents`와 `OnPossess`를 재정의해 `PLOG`를 넣는다.
9. `MyGameMode` 생성자에서 `DefaultPawnClass`를 `ADefaultPawn::StaticClass()`, `PlayerControllerClass`를 `AMyPlayerController::StaticClass()`로 정하고, `PostLogin` 앞뒤에 `PLOG`를 넣는다.
10. 에디터를 끄고 빌드한 뒤, `L_Practice` 레벨의 월드 세팅에서 게임 모드 오버라이드를 `MyGameMode`로 정한다.
11. 플레이해 `PostInitializeComponents` → `PostLogin Begin` → `Possess` → `PostLogin End` 순서로 찍히는지 확인한다.
12. `DefaultPawn`을 부모로 `BP_MyPawn`을 만들어 최대 속도를 `300`으로 낮추고, `FClassFinder`로 디폴트 폰을 `BP_MyPawn`으로 바꿔 느리게 날아다니는지와 `BP_MyPawn_C_0` 로그를 확인한다.
13. `MyGameMode`를 부모로 `BP_MyGameMode`를 만들어 디폴트 폰 클래스를 `SpectatorPawn`으로 바꾸고, 월드 세팅에 지정해 `PostLogin End`의 폰 이름이 달라지는지 확인한다.

여기까지 하면 C++ 코드가 언제 어떤 순서로 불리는지 로그로 확인하고, 게임모드로 플레이어가 받을 폰을 정할 수 있습니다. 다음 장에서는 이 지식을 바탕으로 에픽게임즈의 3인칭 템플릿이 게임모드와 캐릭터를 어떻게 연결했는지 코드로 읽습니다.

## 연습문제

### 1. 로그 한 줄 쓰기

`FString` 변수 `Name`과 정수 변수 `Count`를 한 줄에 찍는 `UE_LOG` 문장을 쓰세요. 카테고리는 `LogTemp`, 상세도는 `Warning`입니다.

<details>
<summary>정답</summary>

`UE_LOG(LogTemp, Warning, TEXT("%s %d"), *Name, Count);`

`FString`은 `%s` 자리에 넣을 때 앞에 `*`를 붙여야 하고, 정수는 `%d`를 씁니다. 내용 글자는 `TEXT()`로 감쌉니다.

</details>

### 2. 링크 오류의 원인

한 학생이 `DEFINE_LOG_CATEGORY(PracticeLog);`를 `Practice.cpp`가 아니라 `Practice.h`에 적었더니, 빌드할 때 `LNK2005` "이미 정의되어 있습니다" 오류가 났습니다. 원인을 한두 문장으로 쓰세요.

<details>
<summary>정답</summary>

`Practice.h`를 포함한 `.cpp` 파일마다 `PracticeLog`의 실체가 하나씩 만들어져, 링크할 때 같은 이름이 여러 번 정의되었기 때문입니다. `DEFINE_LOG_CATEGORY`는 `.cpp` 한 곳에만, 헤더에는 `DECLARE_LOG_CATEGORY_EXTERN`만 둡니다.

</details>

### 3. 로그 순서 예측

`MyGameMode::PostLogin`을 아래처럼 고쳐 `Super::PostLogin`보다 먼저 폰 이름을 찍게 했습니다. 플레이하면 어떤 결과가 나오는지, 그 이유와 함께 쓰세요.

```cpp
void AMyGameMode::PostLogin(APlayerController* NewPlayer)
{
	APawn* Pawn = NewPlayer->GetPawn();
	PLOG(Warning, TEXT("Pawn : %s"), Pawn != nullptr ? *Pawn->GetName() : TEXT("No Pawn"));
	Super::PostLogin(NewPlayer);
}
```

<details>
<summary>정답</summary>

`Pawn : No Pawn`이 찍힙니다. 디폴트 폰을 만들고 빙의시키는 일은 `Super::PostLogin` 안에서 일어나므로, 그 전에는 컨트롤러에 아직 폰이 없어 `GetPawn()`이 `nullptr`을 돌려줍니다. `nullptr` 확인이 없었다면 에디터가 멈췄을 것입니다.

</details>

### 4. 정보를 둘 클래스

플레이어 한 명의 처치 수와 경기의 남은 시간은 각각 어느 클래스에 두는 것이 맞는지 클래스 이름만 쓰세요.

<details>
<summary>정답</summary>

처치 수는 플레이어 스테이트, 남은 시간은 게임 스테이트입니다. 플레이어마다 다른 정보는 플레이어 스테이트에, 모두에게 같은 정보는 게임 스테이트에 둡니다.

</details>

### 5. 지정 방법 고르기

기획자가 에디터에서 디폴트 폰을 여러 블루프린트 캐릭터로 바꿔 가며 시험해 보고 싶어 합니다. `StaticClass()`, `FClassFinder`, 블루프린트 자식 게임모드 중 어느 방법이 알맞은지 고르고 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

블루프린트 자식 게임모드입니다. `StaticClass()`는 블루프린트 클래스를 지정할 수 없고, `FClassFinder`는 바꿀 때마다 C++ 경로를 고치고 빌드해야 하지만, 블루프린트 자식은 에디터의 디테일 패널에서 드롭다운으로 바로 바꿀 수 있습니다.

</details>

---

[<< 이전 문서](./17-actor-component.md) / [다음 문서 >>](./19-third-person-template.md)

[상위 문서로 돌아가기](./README.md)
