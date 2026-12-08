# Chapter 19 3인칭 템플릿 분석

> 이 장은 Chapter 18을 마친 뒤 합니다. Chapter 18의 `Practice` 프로젝트, `PLOG` 매크로, 18-9의 `FClassFinder`로 디폴트 폰을 지정하는 방법을 씁니다.

## 학습 목표

- 기존 C++ 프로젝트에 3인칭 템플릿 콘텐츠를 추가하고 빌드할 수 있다.
- 3인칭 템플릿의 게임모드와 캐릭터가 어떻게 연결되어 있는지 설명할 수 있다.
- `Config`, `BlueprintReadOnly`, `meta` 지정자의 쓰임을 구분할 수 있다.
- 캐릭터 생성자의 캡슐·무브먼트·스프링 암·카메라 설정을 읽고 값을 바꿀 수 있다.
- Enhanced Input의 액션과 매핑 컨텍스트가 C++ 함수에 연결되는 흐름을 설명할 수 있다.

## 본문

### 19-1 템플릿을 프로젝트에 추가하기

Chapter 15부터 Chapter 18까지는 부유하는 큐브, 컴포넌트를 붙인 액터, 로그를 찍는 게임모드처럼 작은 클래스를 직접 만들었습니다. 이제 플레이어가 걷고 뛰고 카메라를 돌리는 캐릭터가 필요한데, 이것을 빈 클래스에서 시작하면 캡슐 크기, 이동 속도, 카메라 거리, 입력 연결까지 정할 것이 너무 많습니다.

에픽게임즈는 이 일을 이미 해 둔 **템플릿**(Template)을 제공합니다. Chapter 01에서 1인칭 템플릿으로 프로젝트를 만들었던 것처럼, 3인칭 템플릿에는 바로 조작할 수 있는 캐릭터가 들어 있습니다. 잘 만들어진 코드를 읽는 것은 좋은 공부 방법이므로, 템플릿의 C++ 코드를 한 줄씩 읽으며 캐릭터가 어떻게 만들어지는지 배웁니다.

새 프로젝트를 만들 필요는 없습니다. 이미 있는 프로젝트에 템플릿 콘텐츠를 더하는 **피처 또는 콘텐츠 팩 추가**(Add Feature or Content Pack) 기능을 씁니다. 창에는 탭이 나뉘어 있습니다.

| 탭 | 들어 있는 것 | 고를 것 |
|---|---|---|
| 블루프린트 피처 | 블루프린트로만 만든 템플릿 콘텐츠 | 고르지 않는다 |
| C++ 피처 | C++ 클래스와 그 클래스를 부모로 쓰는 블루프린트, 레벨, 에셋 | **삼인칭** |
| 콘텐츠 팩 | 모형·머티리얼 같은 에셋 묶음 | 고르지 않는다 |

엔진 버전과 설치한 구성 요소에 따라 콘텐츠 팩 탭이 보이지 않을 수 있습니다. 여기서 필요한 것은 C++ 피처 탭뿐이므로 상관없습니다.

1. `Practice` 프로젝트를 연다.
2. 콘텐츠 브라우저 왼쪽 위의 **추가**를 누르고 **피처 또는 콘텐츠 팩 추가**를 누른다.
3. **C++ 피처** 탭에서 **삼인칭**을 고르고 **프로젝트에 추가**를 누른다.
4. 추가가 끝났다는 알림이 뜨면 에디터를 닫는다.
5. Visual Studio에서 `Practice` 솔루션을 열고 **빌드 → 솔루션 빌드**를 누른다.
6. 빌드가 성공하면 `Practice.uproject`를 더블클릭해 에디터를 다시 연다.
7. 콘텐츠 브라우저에서 `콘텐츠/ThirdPerson` 폴더의 `Lvl_ThirdPerson` 레벨을 연다.
8. **플레이**를 누르고 `W`, `A`, `S`, `D`로 움직이고 마우스로 카메라를 돌리고 스페이스 바로 점프해 본다.

캐릭터가 뒤에서 따라오는 카메라와 함께 움직이고 점프하면 성공입니다.

새 C++ 클래스가 생기는 작업이므로 Chapter 15에서 권한 대로 라이브 코딩에 맡기지 말고 에디터를 닫고 빌드합니다. 에디터를 연 채 빌드하면 새 클래스가 에디터에 반영되지 않거나 빌드가 실패할 수 있습니다.

추가가 끝나면 프로젝트에 다음이 생깁니다.

| 위치 | 생기는 것 |
|---|---|
| `Source/Practice` | 캐릭터 클래스, 게임모드 클래스(버전에 따라 플레이어 컨트롤러 클래스도)의 `.h`와 `.cpp` |
| `콘텐츠/ThirdPerson/Blueprints` | C++ 캐릭터를 부모로 쓰는 `BP_ThirdPersonCharacter`, 게임모드 블루프린트 |
| `콘텐츠/Input` | 입력 액션(`IA_`)과 입력 매핑 컨텍스트(`IMC_`) 에셋 |
| `콘텐츠/ThirdPerson` | `Lvl_ThirdPerson` 레벨 |
| `콘텐츠/Characters/Mannequins` | 마네킹 메시와 애니메이션. Chapter 20에서 쓴다 |

추가된 클래스의 이름은 `ATP_ThirdPersonCharacter`, `ATP_ThirdPersonGameMode`처럼 길고, 엔진 버전에 따라 다릅니다. 이 과정에서는 캐릭터 클래스를 줄여서 `AMyCharacter`로 적습니다. 코드를 따라 칠 때는 자신의 프로젝트에 생긴 실제 이름으로 바꿔 적으세요.

빌드가 실패할 때 자주 보는 원인은 두 가지입니다.

- `EnhancedInputComponent.h`를 찾을 수 없다거나 Enhanced Input 함수에서 링크 오류가 난다: `Source/Practice/Practice.Build.cs`의 `PublicDependencyModuleNames` 목록에 `"EnhancedInput"`이 있는지 확인하고, 없으면 추가한 뒤 다시 빌드합니다.
- 추가된 클래스가 찾지 못하는 헤더나 클래스가 있다: 최신 버전의 템플릿은 전투, 플랫포머 같은 변형(Variant) 코드와 그에 필요한 플러그인을 함께 가져올 수 있습니다. 오류 메시지에 나온 파일이 변형 폴더에 있다면 그 폴더는 이 과정에서 쓰지 않으므로, 오류 메시지가 가리키는 모듈이나 플러그인을 추가하거나 해당 변형 폴더를 지우고 다시 빌드합니다.

#### 템플릿 코드의 버전 차이

템플릿 코드는 엔진 버전이 올라가면서 조금씩 정리되었습니다. 이 장의 코드는 오랫동안 쓰인 기본 구조를 따릅니다. 최신 템플릿은 하는 일은 같지만 코드를 두는 자리가 다를 수 있습니다.

| 하는 일 | 이 장의 코드 | 최신 템플릿에서 달라질 수 있는 점 |
|---|---|---|
| 디폴트 폰 지정 | 게임모드 C++ 생성자에서 `FClassFinder`로 지정 | 게임모드 블루프린트의 디테일 패널에서 지정 |
| 매핑 컨텍스트 등록 | 캐릭터의 `BeginPlay` | 플레이어 컨트롤러 클래스 |
| 이동·시점 처리 | `Move`, `Look` 함수가 직접 처리 | `Move`, `Look`이 값을 꺼낸 뒤 블루프린트에서도 부를 수 있는 별도 함수를 다시 호출 |
| 시점 입력 | `IA_Look` 하나 | 마우스용과 게임패드용 액션을 나눔 |

함수 이름이나 위치가 달라도 하는 일은 같습니다. 자신의 프로젝트에서 같은 역할을 하는 코드를 찾아 대조하며 읽습니다. 찾기 어려우면 Visual Studio에서 `Ctrl+Shift+F`로 `AddMappingContext`나 `BindAction`을 검색합니다.

### 19-2 게임모드가 폰을 지정하는 방법

Chapter 12의 12-6에서 월드 세팅의 디폴트 폰 클래스를 바꾸면 주인공이 바뀌는 것을 확인했고, Chapter 18에서는 `MyGameMode` 생성자에서 같은 일을 C++로 했습니다. 템플릿도 같은 방법으로 플레이어에게 캐릭터를 줍니다. 먼저 에디터에서 확인합니다.

1. `Lvl_ThirdPerson`을 연 상태에서 메뉴 바의 **창 → 월드 세팅**을 누른다.
2. **게임 모드** 항목의 **게임 모드 오버라이드**에 템플릿의 게임모드가 지정되어 있는지 본다.
3. 그 아래 **선택된 게임 모드**를 펼쳐 **디폴트 폰 클래스**가 `BP_ThirdPersonCharacter`인지 본다.

| 월드 세팅 항목 | 값 | 뜻 |
|---|---|---|
| 게임 모드 오버라이드 | 템플릿의 게임모드 | 이 레벨은 프로젝트 세팅의 기본 게임모드 대신 이 게임모드를 쓴다(12-7) |
| 디폴트 폰 클래스 | `BP_ThirdPersonCharacter` | 플레이어가 입장하면 이 캐릭터가 생기고 빙의된다 |
| 플레이어 컨트롤러 클래스 | 엔진 기본 또는 템플릿의 컨트롤러 | 입력을 받아 폰에 전달한다 |

템플릿의 게임모드가 C++ 클래스라면 **선택된 게임 모드** 아래 칸이 회색으로 잠겨 있습니다. Chapter 18에서 C++ 게임모드를 직접 지정했을 때와 같습니다. 그렇다면 디폴트 폰 클래스는 C++ 생성자에서 정해진 것입니다. 게임모드의 C++ 코드를 봅니다.

```cpp
ATP_ThirdPersonGameMode::ATP_ThirdPersonGameMode()
{
	static ConstructorHelpers::FClassFinder<APawn> PlayerPawnBPClass(
		TEXT("/Game/ThirdPerson/Blueprints/BP_ThirdPersonCharacter"));

	if (PlayerPawnBPClass.Class != nullptr)
	{
		DefaultPawnClass = PlayerPawnBPClass.Class;
	}
}
```

#### 코드 해석

- Chapter 18의 18-9에서 `BP_MyPawn`을 디폴트 폰으로 지정할 때 쓴 `FClassFinder`와 같은 코드입니다. 경로만 `/Game/Blueprints/BP_MyPawn`에서 `/Game/ThirdPerson/Blueprints/BP_ThirdPersonCharacter`로 바뀌었습니다.
- `<APawn>`은 찾은 클래스가 폰 계열이어야 한다는 조건입니다. 캐릭터는 폰의 자식이므로 통과합니다.
- 18-9에서는 `Succeeded()`로 찾았는지 확인했고, 템플릿은 `.Class`가 `nullptr`이 아닌지 직접 비교합니다. 둘 다 같은 검사입니다. 찾기에 실패하면 `DefaultPawnClass`가 엔진 기본값으로 남습니다.
- 찾은 클래스를 `DefaultPawnClass`에 넣습니다. Chapter 12의 12-6에서 월드 세팅의 디폴트 폰 클래스 드롭다운으로 고르던 값을 코드로 정한 것입니다.

게임모드가 하는 일은 이것뿐입니다. 이 템플릿의 모든 기능은 폰 쪽에 들어 있다는 뜻입니다.

18-9의 비교표에서 본 대로 `FClassFinder`는 경로가 코드에 박혀 있습니다. `BP_ThirdPersonCharacter`의 이름을 바꾸거나 다른 폴더로 옮기면 위 경로가 맞지 않게 됩니다. 플레이했더니 캐릭터 대신 날아다니는 기본 폰이 나온다면 이 경로부터 확인합니다. 최신 템플릿은 이 생성자가 비어 있고, 18-9의 `BP_MyGameMode`처럼 게임모드 블루프린트 자식의 클래스 디폴트에서 디폴트 폰 클래스를 고르기도 합니다. 어느 쪽이든 결과는 같습니다.

콘텐츠 브라우저에서 `BP_ThirdPersonCharacter`를 더블클릭해 열어 보면 오른쪽 위에 부모 클래스가 C++ 캐릭터 클래스로 표시됩니다. 이벤트 그래프에는 이동이나 점프 같은 기능이 없습니다. Chapter 18의 18-9에서 규칙은 C++ 게임모드에 두고 클래스 선택은 블루프린트 자식에서 한 것처럼, 기능은 C++에 두고 블루프린트는 모형과 수치를 정하는 용도로만 쓴 구조입니다.

| 클래스 | 맡은 일 |
|---|---|
| C++ 캐릭터(`AMyCharacter`) | 컴포넌트 구성, 이동·점프·시점 회전 기능, 기본 수치 |
| `BP_ThirdPersonCharacter` | 메시, 애니메이션 블루프린트, 입력 에셋 지정, 수치 조정 |

### 19-3 Config 지정자

이제 캐릭터 코드를 읽습니다. Visual Studio의 솔루션 탐색기에서 `Source/Practice` 아래 캐릭터 헤더(`.h`)를 엽니다. 클래스 선언은 이렇게 시작합니다.

```cpp
UCLASS(config=Game)
class AMyCharacter : public ACharacter
```

#### 코드 해석

- `UCLASS(...)` 괄호 안은 Chapter 16에서 배운 지정자를 넣는 자리입니다. 지금까지는 비워 두었습니다.
- `config=Game`은 이 클래스의 일부 변수 값을 **설정 파일**(Config File)에서 읽어 올 수 있게 한다는 뜻입니다. `Game`은 읽을 파일의 종류로, 프로젝트의 `Config/DefaultGame.ini`를 가리킵니다.
- 엔진 버전에 따라 템플릿 클래스에 이 지정자가 없을 수 있습니다. 없으면 `UCLASS(config=Game)`으로 직접 고친 뒤 따라 합니다.

설정 파일이 왜 필요할까요? 적의 체력이나 무기 공격력을 C++ 생성자에 적어 두면 값을 바꿀 때마다 에디터를 닫고 빌드해야 합니다. 설정 파일에서 읽으면 메모장으로 글자 하나만 고치고 에디터를 다시 여는 것으로 끝납니다. 기획자가 코드를 몰라도 수치를 바꿀 수 있다는 장점도 있습니다.

직접 해 봅니다.

1. 캐릭터 헤더의 `public:` 아래에 변수를 추가한다.

```cpp
UPROPERTY(Config)
int32 MyCustomProperty;
```

2. 에디터를 닫고 빌드한다.
3. 프로젝트 폴더의 `Config/DefaultGame.ini` 파일을 메모장으로 열어 맨 아래에 다음을 추가하고 저장한다.

```ini
[/Script/Practice.MyCharacter]
MyCustomProperty=3
```

4. 캐릭터 `.cpp` 파일 위쪽에 Chapter 18에서 만든 `PLOG`를 쓰기 위한 `#include "Practice.h"`를 추가한다.
5. `BeginPlay`의 `Super::BeginPlay();` 아래에 로그를 추가하고 빌드한다.

```cpp
PLOG(Warning, TEXT("MyCustomProperty = %d"), MyCustomProperty);
```

6. 에디터를 열고 `Lvl_ThirdPerson`에서 플레이한다.

```text
PracticeLog: Warning: AMyCharacter::BeginPlay(52) MyCustomProperty = 3
```

출력 로그에 `MyCustomProperty = 3`이 찍히면 성공입니다. 괄호 안의 줄 번호는 코드 위치에 따라 달라집니다.

#### 코드 해석

- `UPROPERTY(Config)`가 붙은 변수는 설정 파일에서 값을 읽습니다. 클래스에 `config=Game`이 없으면 `DefaultGame.ini`를 읽지 않아 값이 기본값 `0`으로 남습니다.
- 대괄호 안은 **섹션**(Section) 이름이고, 클래스의 주소를 적습니다. `/Script/모듈이름.클래스이름` 형태이고 클래스 이름에서 접두사 `A`는 뺍니다.
- 섹션에는 줄인 이름이 아니라 프로젝트에 있는 실제 클래스 이름을 적어야 합니다. 콘텐츠 브라우저에서 C++ 클래스를 우클릭해 **레퍼런스 복사**한 뒤 작은따옴표 안쪽만 넣으면 틀릴 일이 없습니다.
- 대괄호 아래에 `변수이름=값`을 한 줄씩 적습니다. 변수 이름의 대소문자까지 헤더와 같아야 합니다.
- `PLOG`의 `%d`는 정수를 넣을 자리입니다. Chapter 18의 `Power`처럼 실수였다면 `%f`를 씁니다.

`0`이 찍힌다면 다음을 확인합니다.

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| 값이 `0`으로 찍힌다 | 섹션 이름의 모듈 이름이나 클래스 이름이 틀렸다 | **레퍼런스 복사**로 얻은 이름으로 다시 적는다 |
| ini를 고쳤는데 이전 값이 찍힌다 | 설정 파일은 에디터가 켜질 때 읽는다 | 에디터를 닫았다가 다시 연다 |
| 섹션 이름이 맞는데도 `0`이다 | 클래스에 `config=Game`이 없다 | `UCLASS(config=Game)`으로 고치고 빌드한다 |

코드에서 `SaveConfig();`를 호출하면 반대로 지금 변수 값이 설정 파일에 저장됩니다. 이때 저장되는 위치는 `Saved/Config/WindowsEditor/Game.ini`입니다. 음량이나 마우스 감도처럼 다음 실행 때도 유지되어야 하는 설정에 씁니다.

| 파일 | 누가 쓰나 | 용도 |
|---|---|---|
| `Config/DefaultGame.ini` | 개발자가 직접 | 게임의 기본값. 프로젝트와 함께 배포된다 |
| `Saved/Config/WindowsEditor/Game.ini` | `SaveConfig()`가 자동으로 | 실행 중 바뀐 값. 다음 실행 때 기본값 위에 덮어쓴다 |

### 19-4 블루프린트 노출 지정자

Chapter 16에서 `UPROPERTY` 지정자를 표로 정리했지만, 지정자 여러 개가 한 줄에 붙으면 읽기가 어렵습니다. 템플릿 헤더의 멤버 변수 선언은 지정자를 조합하는 좋은 예입니다.

```cpp
UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = Camera, meta = (AllowPrivateAccess = "true"))
USpringArmComponent* CameraBoom;

UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = Camera, meta = (AllowPrivateAccess = "true"))
UCameraComponent* FollowCamera;

UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Input, meta = (AllowPrivateAccess = "true"))
UInputMappingContext* DefaultMappingContext;

UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Input, meta = (AllowPrivateAccess = "true"))
UInputAction* MoveAction;
```

#### 코드 해석

- 컴포넌트 포인터인 `CameraBoom`, `FollowCamera`는 `VisibleAnywhere`입니다. Chapter 17에서 배운 대로 포인터가 가리키는 대상은 못 바꾸게 하고, 컴포넌트 안의 값은 디테일 패널에서 고칠 수 있게 합니다.
- 입력 에셋을 담을 `DefaultMappingContext`, `MoveAction`은 `EditAnywhere`입니다. 어떤 에셋을 넣을지는 블루프린트 자식의 디테일 패널에서 고릅니다. C++ 코드에 에셋 경로를 적지 않으므로 에셋을 옮겨도 코드를 고칠 필요가 없습니다.
- 네 변수 모두 `BlueprintReadOnly`라 블루프린트 그래프에서 읽을 수는 있지만 다른 값으로 바꿀 수는 없습니다. 실행 중에 카메라 컴포넌트를 다른 것으로 바꿔 끼우면 C++ 코드가 엉뚱한 컴포넌트를 다루게 되기 때문입니다.
- `Category = Camera`, `Category = Input`은 디테일 패널에서 이 변수들이 묶일 분류입니다.
- `meta = (AllowPrivateAccess = "true")`는 아래에서 설명합니다.

| 지정자 | 위치 | 뜻 |
|---|---|---|
| `VisibleAnywhere` / `EditAnywhere` | 디테일 패널 | 보기만 / 고칠 수 있음 |
| `BlueprintReadOnly` / `BlueprintReadWrite` | 블루프린트 그래프 | Get 노드만 / Get과 Set 노드 |
| `Category` | 디테일 패널, 노드 목록 | 묶일 분류 이름 |
| `meta = (...)` | 추가 옵션 | 그 밖의 세부 설정 |

`BlueprintReadOnly`와 `BlueprintReadWrite`의 차이는 직접 비교하면 분명합니다.

1. 캐릭터 헤더의 `public:` 아래에 변수 두 개를 추가한다.

```cpp
UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Test)
int32 ReadOnlyInteger;

UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = Test)
int32 ReadWriteInteger;
```

2. 에디터를 닫고 빌드한 뒤 다시 연다.
3. `BP_ThirdPersonCharacter`를 열고 이벤트 그래프의 빈 곳을 우클릭한다.
4. 검색 칸에 `Integer`를 입력해 나오는 노드를 본다.
5. 검색 칸에 `Set Read`를 입력해 나오는 노드를 본다.

#### 코드 해석

- 두 변수는 `BlueprintReadOnly`와 `BlueprintReadWrite`만 다르고 나머지는 같습니다. 차이를 비교하려고 일부러 하나만 바꾼 것입니다.
- `Category = Test`로 묶었으므로 디테일 패널의 **Test** 분류에 두 칸이 함께 보입니다.

`Integer` 검색에서 `Get Read Only Integer`와 `Get Read Write Integer`가 둘 다 나오고, `Set Read` 검색에서 `Set Read Write Integer`만 나오면 성공입니다.

| 지정자 | Get 노드 | Set 노드 |
|---|---|---|
| `BlueprintReadOnly` | 있다 | 없다 |
| `BlueprintReadWrite` | 있다 | 있다 |

`Category`는 디테일 패널과 노드 목록에서 묶일 분류 이름입니다. `Camera`와 `Input`처럼 엔진이 아는 단어는 한글 에디터에서 카메라, 입력으로 번역되어 보입니다.

`meta = (...)`는 추가 옵션을 넣는 자리입니다. `AllowPrivateAccess = "true"`는 `private` 영역에 선언한 변수도 블루프린트에 노출되게 합니다. C++에서 클래스의 접근 지정자를 적지 않으면 `private`이라 다른 클래스가 접근할 수 없습니다. 다른 C++ 클래스에는 숨기면서 블루프린트 자식에게만 보여 주고 싶을 때 이 옵션을 씁니다.

| 선언 위치 | `AllowPrivateAccess` | 다른 C++ 클래스 | 블루프린트 자식 |
|---|---|---|---|
| `public:` | 필요 없다 | 접근할 수 있다 | 접근할 수 있다 |
| `private:` | 없다 | 접근할 수 없다 | 접근할 수 없다(빌드 오류) |
| `private:` | `"true"` | 접근할 수 없다 | 접근할 수 있다 |

`private:` 영역에 `BlueprintReadOnly` 변수를 선언하면서 이 옵션을 빼면 빌드할 때 오류가 납니다. 블루프린트에 보여 달라는 요청과 숨기라는 요청이 부딪히기 때문입니다.

### 19-5 캡슐과 회전 설정

Chapter 17에서 액터를 만들 때는 `CreateDefaultSubobject`로 컴포넌트를 하나하나 만들어 붙였습니다. 캐릭터는 사람 모양의 폰이라 충돌 범위, 메시, 걷기·뛰기·떨어지기를 처리하는 이동 기능이 늘 필요합니다. 그래서 **캐릭터**(Character, `ACharacter`) 클래스에는 이 세 컴포넌트가 처음부터 붙어 있습니다.

| 컴포넌트 | 가져오는 함수 | 하는 일 |
|---|---|---|
| 캡슐 컴포넌트 | `GetCapsuleComponent()` | 루트. 벽과 바닥에 부딪히는 범위 |
| 스켈레탈 메시 컴포넌트 | `GetMesh()` | 화면에 보이는 마네킹. Chapter 20에서 애니메이션을 붙인다 |
| 캐릭터 무브먼트 컴포넌트 | `GetCharacterMovement()` | 걷기, 점프, 떨어지기, 미끄러지지 않고 계단 오르기 |

`BP_ThirdPersonCharacter`를 열고 왼쪽 **컴포넌트** 패널을 보면 이 세 개가 보입니다. 템플릿의 C++ 생성자가 더한 `CameraBoom`과 `FollowCamera`도 캡슐 아래에 **Camera Boom**, **Follow Camera**로 보입니다. C++에서 만든 컴포넌트라 줄 오른쪽에 **C++에서 편집**이 붙어 있습니다.

![1 캡슐 컴포넌트, 2 메시, 3 캐릭터 무브먼트, 4 Camera Boom, 5 Follow Camera](./img/19-character-components.png)

생성자의 첫 부분입니다.

```cpp
AMyCharacter::AMyCharacter()
{
	GetCapsuleComponent()->InitCapsuleSize(42.0f, 96.0f);

	bUseControllerRotationPitch = false;
	bUseControllerRotationYaw = false;
	bUseControllerRotationRoll = false;
```

#### 코드 해석

- `GetCapsuleComponent()`는 이미 붙어 있는 캡슐을 가져옵니다. 직접 만든 컴포넌트가 아니므로 `CreateDefaultSubobject`를 부르지 않습니다.
- `InitCapsuleSize(반지름, 높이의 절반)`으로 부딪히는 범위의 크기를 정합니다. 높이의 절반이 `96`이므로 캡슐 전체 높이는 `192`, 약 1.9m입니다. 언리얼의 1단위는 1cm입니다.
- 캡슐을 마네킹보다 작게 만들면 몸이 벽을 뚫고 들어가 보이고, 크게 만들면 좁은 통로를 지나가지 못합니다.
- `bUseControllerRotation...` 세 줄은 **컨트롤러**(Controller)의 회전을 캐릭터 몸에 그대로 적용할지 정합니다. 셋 다 `false`이므로 마우스를 움직여도 캐릭터 몸은 돌지 않고 카메라만 돕니다.

`Pitch`는 고개를 끄덕이는 방향, `Yaw`는 좌우로 도는 방향, `Roll`은 옆으로 기울이는 방향의 회전입니다.

| 회전 | 축 | 예 |
|---|---|---|
| `Pitch` | 좌우를 잇는 축(Y) | 위아래를 올려다보고 내려다본다 |
| `Yaw` | 위아래 축(Z) | 왼쪽, 오른쪽으로 돈다 |
| `Roll` | 앞뒤 축(X) | 몸을 옆으로 기울인다 |

컨트롤러는 Chapter 12의 12-3에서 본 컨트롤러이고, Chapter 18에서 `MyPlayerController`로 직접 만들어 본 플레이어 컨트롤러입니다. 마우스를 움직이면 먼저 컨트롤러가 돌고, 폰이 그 회전을 따라갈지는 폰이 정합니다. Chapter 01의 1인칭 템플릿은 `bUseControllerRotationYaw`를 `true`로 두어 마우스 방향으로 몸이 돌았습니다. 3인칭에서는 카메라를 돌려 캐릭터의 얼굴을 볼 수 있어야 하므로 몸이 따라 돌지 않게 합니다.

### 19-6 캐릭터 무브먼트 설정

몸이 컨트롤러를 따라 돌지 않는다면, 캐릭터는 어느 쪽을 보고 걸어야 할까요? 3인칭 게임에서는 보통 "가는 방향을 바라본다"가 답입니다. 이것과 걷는 속도, 점프 높이 같은 조작감은 모두 **캐릭터 무브먼트 컴포넌트**(Character Movement Component)가 정합니다. 생성자의 다음 부분입니다.

```cpp
	GetCharacterMovement()->bOrientRotationToMovement = true;
	GetCharacterMovement()->RotationRate = FRotator(0.0f, 500.0f, 0.0f);

	GetCharacterMovement()->JumpZVelocity = 500.0f;
	GetCharacterMovement()->AirControl = 0.35f;
	GetCharacterMovement()->MaxWalkSpeed = 500.0f;
	GetCharacterMovement()->MinAnalogWalkSpeed = 20.0f;
	GetCharacterMovement()->BrakingDecelerationWalking = 2000.0f;
	GetCharacterMovement()->BrakingDecelerationFalling = 1500.0f;
```

#### 코드 해석

- `GetCharacterMovement()`는 캐릭터에 이미 붙어 있는 캐릭터 무브먼트 컴포넌트를 가져옵니다. 매번 같은 함수를 부르는 것이 길면 `UCharacterMovementComponent* Movement = GetCharacterMovement();`로 한 번 받아 두고 써도 됩니다.
- `bOrientRotationToMovement = true`가 19-5의 `bUseControllerRotationYaw = false`와 짝을 이룹니다. 몸은 마우스를 따르지 않고 가는 방향으로 돕니다. 둘 다 몸을 돌리려고 하면 서로 다투므로 하나만 켭니다.
- `RotationRate`의 가운데 값이 `Yaw`입니다. 1초에 `500`도까지 돌므로 뒤로 돌아서는 데 약 0.36초가 걸립니다. 값을 `100`으로 낮추면 방향을 바꿀 때 큰 원을 그리며 천천히 돕니다.
- 속도 단위는 cm/s입니다. `MaxWalkSpeed = 500`은 초속 5m, 사람이 가볍게 뛰는 정도입니다.
- `AirControl`이 `0.35`이므로 공중에서도 방향을 조금 바꿀 수 있습니다. `0`이면 점프한 순간의 방향으로만 날아갑니다.

| 변수 | 의미 |
|---|---|
| `bOrientRotationToMovement` | 움직이는 방향으로 캐릭터 몸을 돌린다 |
| `RotationRate` | 몸이 도는 빠르기. 1초에 도는 각도 |
| `JumpZVelocity` | 점프할 때 위로 솟는 속도 |
| `AirControl` | 공중에서 방향을 바꿀 수 있는 정도. `0`은 불가, `1`은 땅과 같음 |
| `MaxWalkSpeed` | 걷는 최대 속도 |
| `MinAnalogWalkSpeed` | 게임패드 스틱을 살짝 밀었을 때의 최소 속도 |
| `BrakingDecelerationWalking` | 땅에서 멈출 때 속도가 줄어드는 정도 |
| `BrakingDecelerationFalling` | 공중에서 수평 속도가 줄어드는 정도 |

이 값들은 `BP_ThirdPersonCharacter`에서 캐릭터 무브먼트 컴포넌트를 선택하면 디테일 패널에 그대로 보입니다. 코드에 적힌 값은 기본값이고, 블루프린트에서 덮어쓸 수 있습니다.

![1 컴포넌트 패널의 캐릭터 무브먼트, 2 최대 걷기 속도, 3 점프 Z 속도](./img/19-character-movement-details.png)

C++ 값과 블루프린트 값의 관계를 확인합니다.

1. `BP_ThirdPersonCharacter`를 열고 **컴포넌트** 패널에서 **캐릭터 무브먼트**를 선택한다.
2. 디테일 패널 위쪽 검색 칸에 `Max Walk`를 입력해 **최대 걷기 속도**(Max Walk Speed) 값이 `500`인지 본다.
3. 값을 `200`으로 바꾸고 **컴파일**, **저장**을 누른 뒤 플레이한다. 캐릭터가 느리게 걷는다.
4. 값 오른쪽에 생긴 되돌리기 화살표를 눌러 `500`으로 되돌린다.

블루프린트에서 값을 바꾸면 그 값이 C++ 기본값보다 우선합니다. 되돌리기 화살표는 "부모의 기본값과 다르다"는 표시이므로, 나중에 C++ 생성자에서 값을 바꿨는데 반영되지 않는다면 블루프린트에 이 화살표가 있는지 먼저 봅니다.

### 19-7 스프링 암과 카메라

3인칭 게임에서 캐릭터가 벽 가까이 가면 뒤따라오던 카메라가 벽 속으로 들어가 버립니다. **스프링 암**(Spring Arm)은 캐릭터와 카메라를 잇는 막대 역할의 컴포넌트로, 막대 중간에 벽이 있으면 길이를 줄여 카메라를 벽 앞으로 당겨 줍니다. 용수철처럼 늘었다 줄었다 해서 붙은 이름입니다. 생성자의 마지막 부분입니다.

```cpp
	CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
	CameraBoom->SetupAttachment(RootComponent);
	CameraBoom->TargetArmLength = 400.0f;
	CameraBoom->bUsePawnControlRotation = true;

	FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
	FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
	FollowCamera->bUsePawnControlRotation = false;
}
```

#### 코드 해석

- `CreateDefaultSubobject`와 `SetupAttachment`는 Chapter 17에서 쓴 그대로입니다. 스프링 암은 루트인 캡슐에 붙고, 카메라는 스프링 암에 붙습니다.
- `TargetArmLength`는 막대의 길이입니다. 캐릭터 뒤 `400`만큼(4m) 떨어진 곳에 카메라가 놓입니다. 벽에 막히면 실제 길이는 이보다 짧아지므로 "목표" 길이라는 이름이 붙었습니다.
- `CameraBoom->bUsePawnControlRotation = true`는 컨트롤러의 회전을 막대에 적용합니다. 마우스로 컨트롤러가 돌면 막대가 돌고, 막대 끝에 달린 카메라가 캐릭터 주위를 돕니다. 19-5에서 몸은 컨트롤러를 따르지 않게 했으므로 카메라만 돕니다.
- `SetupAttachment(CameraBoom, USpringArmComponent::SocketName)`의 두 번째 값은 **소켓**(Socket) 이름입니다. 소켓은 컴포넌트에서 다른 것을 붙일 수 있도록 미리 정해 둔 자리이고, 스프링 암은 막대 끝에 소켓을 하나 가지고 있습니다. 두 번째 값을 빼면 카메라가 막대 끝이 아닌 시작점, 곧 캐릭터 몸속에 붙습니다.
- 카메라의 `bUsePawnControlRotation`은 `false`입니다. 막대가 이미 돌고 있으므로 카메라가 따로 돌 필요가 없습니다. 이것을 `true`로 해도 회전이 더해지지는 않습니다. 카메라는 자기 회전을 컨트롤러 회전으로 덮어쓰는데, 막대 끝의 카메라는 이미 그 방향을 보고 있으므로 템플릿에서는 화면이 같습니다. 다만 스프링 암에서 카메라가 늦게 따라 돌게 하는 설정인 **카메라 랙**(Camera Lag)을 켜면, 카메라가 그 지연을 무시하고 곧바로 돌아가 버립니다. 그래서 회전은 막대 한 곳에서만 맡깁니다.

| 컴포넌트 | 붙는 곳 | 컨트롤러 회전을 따르나 | 하는 일 |
|---|---|---|---|
| 캡슐(루트) | 없음 | 따르지 않는다(19-5) | 충돌 범위 |
| `CameraBoom` | 캡슐 | 따른다 | 카메라를 캐릭터 주위로 돌리고 벽 앞으로 당긴다 |
| `FollowCamera` | `CameraBoom`의 끝 소켓 | 따르지 않는다 | 화면을 찍는다 |

스프링 암이 벽 앞으로 당기는 동작은 플레이 중에 캐릭터를 벽에 등지게 세우고 카메라를 벽 쪽으로 돌려 보면 확인할 수 있습니다. 카메라가 벽을 뚫지 않고 캐릭터 쪽으로 다가오면 성공입니다.

에디터에서도 볼 수 있습니다. `BP_ThirdPersonCharacter`를 레벨에 벽을 등지게 놓고 선택하면 스프링 암이 빨간 선으로 그려지고, 오른쪽 아래 작은 창에 그 카메라가 보는 화면이 나옵니다.

![1 캐릭터, 2 줄어든 스프링 암, 3 벽 앞에 멈춘 카메라](./img/19-spring-arm-wall.png)

스프링 암 디테일 패널의 **카메라 콜리전** 분류에 있는 **충돌 테스트 실행**(Do Collision Test)을 끄면 카메라가 벽 속으로 들어갑니다. 벽에 부딪힐 일이 없는 탑뷰 카메라가 아니라면 켜 둡니다.

### 19-8 Enhanced Input 에셋

Chapter 10과 Chapter 14에서는 `Space Bar` 같은 키보드 이벤트 노드로 입력을 받았습니다. 그 방식은 키가 그래프에 고정되어 있습니다. 플레이어가 점프 키를 바꾸고 싶어 하거나 게임패드를 지원해야 하면, 키 이벤트마다 노드를 하나씩 더 만들고 같은 기능을 연결해야 합니다. 이동처럼 `W`, `A`, `S`, `D` 네 키가 한 기능을 나눠 맡으면 더 번거롭습니다.

**Enhanced Input**은 "어떤 키를 눌렀는가"와 "어떤 행동을 하려는가"를 분리하는 입력 시스템입니다. 코드는 "이동하라"는 행동만 알고, 그 행동을 어떤 키로 일으킬지는 에셋에서 정합니다. 에셋 두 종류를 씁니다.

| 에셋 | 영문 이름 | 접두사 | 역할 | 템플릿의 예 |
|---|---|---|---|---|
| 입력 액션 | Input Action | `IA_` | 행동 하나와 그 행동이 전달할 값의 종류를 정한다 | `IA_Move`, `IA_Look`, `IA_Jump` |
| 입력 매핑 컨텍스트 | Input Mapping Context | `IMC_` | 어떤 키가 어떤 액션을 일으키는지 연결한다 | `IMC_Default` |

비유하면 입력 액션은 "점프 버튼"이라는 기능 이름이고, 입력 매핑 컨텍스트는 "점프 버튼은 스페이스 바와 게임패드 A 버튼"이라고 적은 키 배치표입니다. 키 배치표는 상황에 따라 여러 장을 겹쳐 쓸 수 있습니다. 걸어 다닐 때의 배치표와 차량에 탔을 때의 배치표를 따로 만들어 바꿔 끼우는 식입니다.

**입력 액션 살펴보기**

1. 콘텐츠 브라우저에서 `콘텐츠/Input/Actions` 폴더를 연다. 버전에 따라 `콘텐츠/ThirdPerson/Input` 아래에 있을 수 있다.
2. `IA_Jump`를 더블클릭해 열고 **값 타입**(Value Type)을 본다.
3. `IA_Move`를 열고 값 타입을 본다.

입력 액션의 **값 타입**은 액션이 코드에 전달할 값의 모양입니다.

| 값 타입 | C++에서 꺼내는 타입 | 쓰는 곳 | 템플릿의 예 |
|---|---|---|---|
| `Digital (bool)` | `bool` | 눌렀는지만 알면 되는 행동 | `IA_Jump` |
| `Axis1D (float)` | `float` | 값 하나. 줌, 트리거 버튼 세기 | 없음 |
| `Axis2D (Vector2D)` | `FVector2D` | 값 두 개. 앞뒤와 좌우, 마우스의 가로와 세로 | `IA_Move`, `IA_Look` |
| `Axis3D (Vector)` | `FVector` | 값 세 개. 비행처럼 위아래까지 움직일 때 | 없음 |

**입력 매핑 컨텍스트 살펴보기**

1. `콘텐츠/Input` 폴더의 `IMC_Default`를 더블클릭해 연다.
2. **디폴트 키 매핑** 아래 **매핑**(Mappings) 목록을 펼치고 `IA_Jump`, `IA_Move`, `IA_Look` 항목을 펼친다.
3. `IA_Move` 아래 `W` 키 항목을 펼치고, 그 안의 **모디파이어**(Modifiers) 칸을 펼쳐 본다.

`IMC_Default`를 열면 `IA_Move`에 `W`, `A`, `S`, `D`와 방향키, 게임패드 스틱이 함께 연결되어 있습니다.

![1 IA_Move 매핑, 2 W·S·A·D 키, 3 W 키의 스위즐 입력 축 값 모디파이어](./img/19-mapping-context-wasd.png)

| 액션 | 연결된 입력 | 결과 |
|---|---|---|
| `IA_Jump` | 스페이스 바, 게임패드 아래쪽 버튼 | 누르면 점프 |
| `IA_Move` | `W`, `A`, `S`, `D`, 방향키, 게임패드 왼쪽 스틱 | 앞뒤·좌우 이동 |
| `IA_Look` | 게임패드 오른쪽 스틱 | 카메라 회전 |

마우스로 카메라를 돌리는 입력은 같은 폴더의 `IMC_MouseLook`에 따로 있습니다. 이 매핑 컨텍스트는 마우스 움직임을 `IA_MouseLook` 액션에 연결합니다. 19-1의 표에서 본 것처럼 마우스용과 게임패드용 시점 액션이 나뉜 것입니다.

키 하나는 "눌렸다 = 1"이라는 값 하나만 만듭니다. 그런데 `IA_Move`는 `Axis2D`라 값 두 개(X는 좌우, Y는 앞뒤)가 필요합니다. 네 키가 각자 맞는 칸에 맞는 부호로 값을 넣도록 바꿔 주는 것이 **모디파이어**입니다.

| 키 | 모디파이어 | 키가 만드는 값 | 액션에 전달되는 값 | 뜻 |
|---|---|---|---|---|
| `D` | 없음 | X = 1 | (1, 0) | 오른쪽 |
| `A` | `Negate` | X = 1 | (-1, 0) | 왼쪽 |
| `W` | `Swizzle Input Axis Values` | X = 1 | (0, 1) | 앞 |
| `S` | `Swizzle Input Axis Values`, `Negate` | X = 1 | (0, -1) | 뒤 |

- `Negate`는 값의 부호를 뒤집습니다.
- `Swizzle Input Axis Values`는 X 칸과 Y 칸의 값을 바꿉니다. 에디터에는 **스위즐 입력 축 값**으로 표시됩니다. 키 값은 늘 X 칸에 들어오므로, 앞뒤를 맡은 키는 Y 칸으로 옮겨야 합니다.
- 게임패드 스틱은 처음부터 X와 Y 두 값을 만들기 때문에 부호나 칸을 바꿀 필요가 없습니다. 대신 스틱을 놓아도 0이 정확히 안 되는 떨림을 없애는 `Dead Zone`이 붙어 있습니다.

`W`의 `Swizzle Input Axis Values`를 지우면 `W`를 눌렀을 때 앞이 아니라 오른쪽으로 갑니다. 이동 방향이 엉뚱하면 모디파이어부터 확인합니다.

**블루프린트에서 에셋 지정 확인하기**

헤더에서 `EditAnywhere`로 선언된 `DefaultMappingContext`, `MoveAction` 같은 변수에 어떤 에셋을 넣을지는 `BP_ThirdPersonCharacter`의 디테일 패널에서 지정되어 있습니다.

1. `BP_ThirdPersonCharacter`를 열고 **클래스 디폴트**를 누른다.
2. 디테일 패널의 **입력** 분류를 펼친다.
3. 각 칸에 `IMC_Default`, `IA_Jump`, `IA_Move`, `IA_Look`이 들어 있는지 본다.

19-4의 `Category = Input`이 이 **입력** 분류입니다. 최신 템플릿처럼 매핑 컨텍스트 등록이 플레이어 컨트롤러로 옮겨진 버전이라면, 매핑 컨텍스트 칸은 캐릭터가 아닌 플레이어 컨트롤러 블루프린트의 클래스 디폴트에 있습니다.

| 칸 | 넣는 에셋 | 비어 있으면 |
|---|---|---|
| Default Mapping Context | `IMC_Default` | 어떤 키를 눌러도 아무 액션도 일어나지 않는다 |
| Jump Action | `IA_Jump` | 점프만 안 된다 |
| Move Action | `IA_Move` | 이동만 안 된다 |
| Look Action | `IA_Look` | 카메라만 안 돈다 |

### 19-9 매핑 컨텍스트 등록과 액션 바인딩

에셋을 만들고 블루프린트 칸에 넣었다고 바로 동작하지는 않습니다. 키 배치표를 만들어 두기만 하고 플레이어에게 건네지 않은 상태이기 때문입니다. 두 가지 연결이 필요합니다.

| 연결 | 하는 일 | 함수 | 빠지면 |
|---|---|---|---|
| 매핑 컨텍스트 등록 | 키 입력을 액션으로 바꾸기 시작한다 | `AddMappingContext` | 키를 눌러도 어떤 액션도 일어나지 않는다 |
| 액션 바인딩 | 액션이 일어나면 부를 C++ 함수를 정한다 | `BindAction` | 액션은 일어나지만 아무 함수도 불리지 않는다 |

먼저 헤더에서 필요한 선언을 봅니다. 19-4에서 본 `MoveAction` 아래에 같은 모양으로 `JumpAction`, `LookAction`이 있고, 함수 선언은 다음과 같습니다.

```cpp
// 캐릭터 헤더 위쪽
#include "InputActionValue.h"

// 클래스 안
protected:
	virtual void BeginPlay() override;
	virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

	void Move(const FInputActionValue& Value);
	void Look(const FInputActionValue& Value);
```

#### 코드 해석

- `FInputActionValue`는 입력 액션이 전달하는 값을 담는 구조체입니다. 19-8의 값 타입이 `bool`이든 `FVector2D`든 이 구조체 하나에 담겨 오고, 꺼낼 때 타입을 정합니다. 이 구조체를 쓰려고 `InputActionValue.h`를 포함합니다.
- `BeginPlay`와 `SetupPlayerInputComponent`는 부모 클래스에 있는 함수를 다시 정의하므로 `override`를 붙입니다. Chapter 15의 `BeginPlay`, `Tick`과 같습니다.
- `Move`, `Look`은 엔진이 부르는 함수가 아니라 템플릿이 직접 만든 함수입니다. 바인딩으로 액션에 연결해야 불립니다.

캐릭터 `.cpp` 파일 위쪽에는 Enhanced Input 클래스를 쓰기 위한 헤더가 포함되어 있습니다.

```cpp
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
```

#### 코드 해석

- `EnhancedInputComponent.h`에는 `UEnhancedInputComponent`와 `BindAction`이, `EnhancedInputSubsystems.h`에는 `UEnhancedInputLocalPlayerSubsystem`이 들어 있습니다.
- 이 헤더를 빼면 "정의되지 않은 형식" 같은 컴파일 오류가 납니다. 헤더는 있는데 링크 오류가 나면 19-1에서 본 `Practice.Build.cs`의 `"EnhancedInput"` 모듈을 확인합니다.

첫째, 매핑 컨텍스트를 플레이어에게 등록합니다.

```cpp
void AMyCharacter::BeginPlay()
{
	Super::BeginPlay();

	if (APlayerController* PlayerController = Cast<APlayerController>(Controller))
	{
		if (UEnhancedInputLocalPlayerSubsystem* Subsystem =
			ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(PlayerController->GetLocalPlayer()))
		{
			Subsystem->AddMappingContext(DefaultMappingContext, 0);
		}
	}
}
```

#### 코드 해석

- `Super::BeginPlay()`는 부모 클래스의 `BeginPlay`를 먼저 부릅니다. 빼면 부모가 하던 시작 처리가 빠집니다.
- `Controller`는 이 캐릭터에 빙의(Chapter 12의 12-3)한 컨트롤러입니다. `Cast<APlayerController>`는 Chapter 10의 캐스트 노드와 같은 일을 합니다. AI 컨트롤러처럼 플레이어 컨트롤러가 아니면 `nullptr`이 되어 `if` 안으로 들어가지 않습니다. AI가 조종하는 캐릭터에는 키 배치표가 필요 없기 때문입니다.
- `if (타입* 이름 = ...)`은 변수를 만들면서 바로 `nullptr`인지 검사하는 C++ 문법입니다. 만든 변수는 그 `if` 블록 안에서만 쓸 수 있습니다.
- `GetLocalPlayer()`는 이 컴퓨터에서 실제로 조작하는 플레이어를 가져옵니다.
- `UEnhancedInputLocalPlayerSubsystem`은 그 플레이어의 입력을 관리하는 객체입니다. 키 배치표를 건넬 상대입니다.
- `AddMappingContext(매핑 컨텍스트, 우선순위)`로 등록합니다. 이 줄이 실행되어야 키 입력이 액션으로 바뀝니다. 매핑 컨텍스트 여러 개가 같은 키를 쓰면 우선순위 숫자가 큰 쪽이 이깁니다.

`BeginPlay`가 불릴 때 아직 컨트롤러가 빙의하지 않았다면 `Controller`가 `nullptr`이라 등록이 건너뛰어집니다. 그래서 버전에 따라 같은 코드가 `BeginPlay` 대신 컨트롤러가 바뀔 때 불리는 `NotifyControllerChanged`나 플레이어 컨트롤러 클래스에 들어 있습니다. 자신의 템플릿에서 `AddMappingContext`를 검색해 어디서 부르는지 확인합니다.

둘째, 액션이 일어났을 때 호출할 함수를 연결합니다. 이 연결을 **바인딩**(Binding)이라고 합니다.

```cpp
void AMyCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
	if (UEnhancedInputComponent* EnhancedInputComponent = Cast<UEnhancedInputComponent>(PlayerInputComponent))
	{
		EnhancedInputComponent->BindAction(JumpAction, ETriggerEvent::Started, this, &ACharacter::Jump);
		EnhancedInputComponent->BindAction(JumpAction, ETriggerEvent::Completed, this, &ACharacter::StopJumping);

		EnhancedInputComponent->BindAction(MoveAction, ETriggerEvent::Triggered, this, &AMyCharacter::Move);
		EnhancedInputComponent->BindAction(LookAction, ETriggerEvent::Triggered, this, &AMyCharacter::Look);
	}
}
```

#### 코드 해석

- `SetupPlayerInputComponent`는 플레이어 컨트롤러가 빙의할 때 엔진이 호출해 주는 함수입니다. 입력 연결은 여기에 모읍니다.
- 매개변수는 기본 입력 컴포넌트 타입인 `UInputComponent*`로 들어오므로 `Cast<UEnhancedInputComponent>`로 바꿔야 `BindAction`을 쓸 수 있습니다. 프로젝트 세팅에서 기본 입력 컴포넌트가 Enhanced Input이 아니면 캐스트가 실패해 아무것도 바인딩되지 않습니다.
- `BindAction(액션, 시점, 대상 객체, 함수 주소)` 형태입니다. "`MoveAction`이 `Triggered`되면 `this`(이 캐릭터)의 `Move` 함수를 불러라"로 읽습니다.
- `&AMyCharacter::Move`의 `&`는 함수를 부르는 것이 아니라 함수의 주소를 넘긴다는 뜻입니다. `Move()`처럼 괄호를 붙이면 안 됩니다.
- 점프는 `Started`에 `Jump`, `Completed`에 `StopJumping`을 연결합니다. `ACharacter`는 키를 오래 누르면 조금 더 높이 뛰는 기능을 지원하므로, 언제 키를 뗐는지 알려 주어야 합니다.
- `Jump`와 `StopJumping`은 `ACharacter`에 이미 만들어져 있는 함수라 `&ACharacter::`로 적습니다. `Move`, `Look`은 템플릿이 만든 함수라 `&AMyCharacter::`입니다.

두 번째 값인 **트리거 이벤트**(Trigger Event, `ETriggerEvent`)는 액션의 어느 순간에 함수를 부를지 정합니다.

| 값 | 불리는 때 | 템플릿에서 쓰는 곳 |
|---|---|---|
| `Started` | 누르기 시작한 순간 한 번 | 점프 시작 |
| `Triggered` | 조건을 만족하는 동안. 기본 설정이면 누르고 있는 동안 매 프레임 | 이동, 시점 회전 |
| `Ongoing` | 조건을 만족해 가는 중. 길게 누르기 같은 조건이 있을 때 | 쓰지 않는다 |
| `Completed` | 뗀 순간 한 번 | 점프 끝 |
| `Canceled` | 조건을 다 채우기 전에 뗀 순간 | 쓰지 않는다 |

`Move`를 `Started`에 바인딩하면 `W`를 누른 순간 한 프레임만 움직이고 멈춥니다. 이동처럼 누르는 동안 계속 처리해야 하는 행동은 `Triggered`를 씁니다.

캐릭터가 움직이지 않을 때 확인할 순서입니다.

1. `IMC_Default`에 키가 연결되어 있는가 (19-8)
2. 블루프린트의 입력 칸에 에셋이 들어 있는가 (19-8)
3. `AddMappingContext`가 불리는가. 그 줄 위에 `PLOG_S(Warning);`을 넣어 로그가 찍히는지 본다
4. `BindAction`의 액션 변수와 트리거 이벤트가 맞는가

### 19-10 이동과 시점 회전

액션이 함수에 연결되었으니 마지막으로 그 함수가 하는 일을 봅니다. 마우스로 카메라를 돌린 뒤 `W`를 누르면 캐릭터는 월드의 고정된 앞쪽이 아니라 카메라가 보는 쪽으로 걸어야 합니다. 바인딩된 두 함수입니다.

```cpp
void AMyCharacter::Move(const FInputActionValue& Value)
{
	FVector2D MovementVector = Value.Get<FVector2D>();

	if (Controller != nullptr)
	{
		const FRotator Rotation = Controller->GetControlRotation();
		const FRotator YawRotation(0.0f, Rotation.Yaw, 0.0f);

		const FVector ForwardDirection = FRotationMatrix(YawRotation).GetUnitAxis(EAxis::X);
		const FVector RightDirection = FRotationMatrix(YawRotation).GetUnitAxis(EAxis::Y);

		AddMovementInput(ForwardDirection, MovementVector.Y);
		AddMovementInput(RightDirection, MovementVector.X);
	}
}

void AMyCharacter::Look(const FInputActionValue& Value)
{
	FVector2D LookAxisVector = Value.Get<FVector2D>();

	if (Controller != nullptr)
	{
		AddControllerYawInput(LookAxisVector.X);
		AddControllerPitchInput(LookAxisVector.Y);
	}
}
```

#### 코드 해석

- `Value.Get<FVector2D>()`는 액션이 전달한 값 두 개를 꺼냅니다. 19-8의 모디파이어 덕분에 이동이라면 X가 좌우, Y가 앞뒤입니다. 값 타입이 `Axis2D`인 액션이므로 `FVector2D`로 꺼냅니다. 점프처럼 `Digital (bool)` 액션이라면 `Value.Get<bool>()`을 씁니다.
- `if (Controller != nullptr)`는 빙의한 컨트롤러가 없을 때를 막습니다. 컨트롤러가 없으면 바라보는 방향도 없기 때문입니다.
- `GetControlRotation()`은 컨트롤러가 바라보는 방향, 곧 카메라가 보는 방향입니다. 그중 `Yaw`만 남기고 `Pitch`와 `Roll`은 `0`으로 만들어 바닥과 평행한 방향을 만듭니다. 카메라가 땅을 내려다보고 있어도 캐릭터는 바닥을 따라 움직여야 하기 때문입니다. `Rotation`을 그대로 쓰면 카메라가 아래를 볼수록 앞으로 가는 힘이 줄어듭니다.
- `FRotationMatrix(YawRotation).GetUnitAxis(EAxis::X)`는 그 방향을 기준으로 한 앞쪽, `EAxis::Y`는 오른쪽을 가리키는 길이 1의 벡터입니다. 회전값을 방향 벡터로 바꾸는 계산입니다.
- `AddMovementInput(방향, 세기)`는 "이 방향으로 가고 싶다"고 캐릭터 무브먼트에 전달합니다. 세기는 `-1`에서 `1` 사이이고, `S`를 누르면 `MovementVector.Y`가 `-1`이라 앞쪽의 반대로 갑니다. 실제 이동, 가속, 충돌 처리는 19-6의 캐릭터 무브먼트가 합니다.
- `Move`는 매 프레임 불리지만 `DeltaTime`을 곱하지 않습니다. Chapter 15의 `Tick`에서는 직접 위치를 옮겨서 `DeltaTime`을 곱했지만, 여기서는 "가고 싶은 방향"만 알리고 실제 이동 거리는 캐릭터 무브먼트가 프레임 시간을 반영해 계산하기 때문입니다.
- `AddControllerYawInput`과 `AddControllerPitchInput`은 컨트롤러의 바라보는 방향을 돌립니다. 19-7에서 스프링 암이 이 회전을 따라가도록 설정했으므로 카메라가 돕니다. 캐릭터 몸은 19-5의 설정 때문에 돌지 않습니다.

`AddControllerPitchInput(LookAxisVector.Y)`를 `AddControllerPitchInput(-LookAxisVector.Y)`로 바꾸면 마우스를 위로 올릴 때 카메라가 아래를 봅니다. 비행 게임에서 쓰는 "상하 반전" 설정이 이 부호 하나입니다.

키 입력부터 캐릭터가 움직이기까지의 흐름을 정리하면 다음과 같습니다.

| 순서 | 일어나는 일 | 담당 | 절 |
|---|---|---|---|
| 1 | 플레이어가 `W`를 누른다 | 키보드 | |
| 2 | 매핑 컨텍스트가 `W`를 `IA_Move` 액션의 값 (0, 1)로 바꾼다 | `IMC_Default`, 모디파이어 | 19-8 |
| 3 | 등록된 매핑 컨텍스트이므로 액션이 일어난다 | `AddMappingContext` | 19-9 |
| 4 | 바인딩에 따라 `Move` 함수가 호출된다 | `BindAction` | 19-9 |
| 5 | 카메라 기준 앞쪽 방향이 `AddMovementInput`으로 전달된다 | `Move` | 19-10 |
| 6 | 캐릭터 무브먼트가 속도와 충돌을 계산해 캐릭터를 옮기고 가는 쪽으로 몸을 돌린다 | 캐릭터 무브먼트 | 19-6 |

### 19-11 따라하기 — 템플릿 고쳐 보기

장 전체를 처음부터 다시 해 보며 값을 바꿔 결과를 확인합니다. 각 단계에서 값을 바꾼 뒤 확인이 끝나면 원래 값으로 되돌립니다.

1. `Practice` 프로젝트에서 **추가 → 피처 또는 콘텐츠 팩 추가 → C++ 피처 → 삼인칭**을 추가하고, 에디터를 닫고 빌드한다.
2. `Lvl_ThirdPerson`을 열고 플레이해 이동, 점프, 카메라 회전이 되는지 확인한다.
3. **월드 세팅**에서 디폴트 폰 클래스가 `BP_ThirdPersonCharacter`인지 확인한다.
4. 캐릭터 클래스에 `UCLASS(config=Game)`이 있는지 보고, `MyCustomProperty`를 추가해 `DefaultGame.ini`에서 `3`을 읽어 `PLOG`로 찍는다.
5. `ReadOnlyInteger`와 `ReadWriteInteger`를 추가해 `BP_ThirdPersonCharacter`의 이벤트 그래프에서 Set 노드 유무를 확인한다.
6. 생성자에서 `MaxWalkSpeed`를 `1000`, `JumpZVelocity`를 `1200`으로 바꿔 빌드하고 플레이한다. 빨라지고 높이 뛰면 성공이다. 바뀌지 않으면 `BP_ThirdPersonCharacter`의 캐릭터 무브먼트에 되돌리기 화살표가 있는지 본다.
7. `RotationRate`의 `Yaw`를 `100`으로 바꿔 방향을 바꿀 때 큰 원을 그리며 도는지 확인한다.
8. `TargetArmLength`를 `150`과 `800`으로 바꿔 카메라 거리 차이를 확인한다. 캐릭터를 벽에 등지게 세우고 카메라를 벽 쪽으로 돌려 카메라가 벽 앞에서 멈추는지도 본다.
9. `bUseControllerRotationYaw`를 `true`, `bOrientRotationToMovement`를 `false`로 바꿔 마우스 방향으로 몸이 도는 조작감을 확인한다. `A`를 누르면 몸은 앞을 본 채 옆으로 걷는다.
10. `IMC_Default`에서 `IA_Jump`의 스페이스 바를 `E` 키로 바꾸고 저장한 뒤 플레이한다. C++ 코드를 고치지 않았는데 `E`로 점프하면 성공이다.
11. `IMC_Default`에서 `W`의 `Swizzle Input Axis Values` 모디파이어를 지우고 플레이해 `W`가 오른쪽 이동이 되는 것을 확인한 뒤 되돌린다.
12. `Look` 함수의 `AddControllerPitchInput` 값에 `-`를 붙여 상하 반전을 확인한다.

값을 바꿨는데 반영되지 않으면 `BP_ThirdPersonCharacter`가 같은 값을 덮어쓰고 있는지 확인합니다. 블루프린트의 디테일 패널에서 값 옆의 되돌리기 화살표를 누르면 C++ 기본값으로 돌아갑니다.

캐릭터는 이제 움직이지만, 메시가 어떻게 걷고 뛰고 점프하는 동작을 골라 재생하는지는 아직 보지 않았습니다. Chapter 20에서 `BP_ThirdPersonCharacter`의 메시에 붙은 애니메이션 블루프린트와 스테이트 머신을 읽습니다.

## 연습문제

### 1. 클래스 찾기

게임모드 생성자에서 `FClassFinder` 대신 `FObjectFinder<UBlueprint>`로 `BP_ThirdPersonCharacter`를 찾아 `DefaultPawnClass`에 넣으려고 합니다. 이 방법이 맞지 않는 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

`FObjectFinder`는 블루프린트 에셋 자체를 찾고, `DefaultPawnClass`에는 그 블루프린트가 만드는 클래스가 들어가야 하므로 클래스를 찾는 `FClassFinder`를 써야 합니다.

</details>

### 2. 설정 파일 값이 0으로 나온다

`DefaultGame.ini` 맨 아래에 `[/Script/Practice.AMyCharacter]`와 `MyCustomProperty=3`을 적고 에디터를 다시 열어 플레이했더니 로그에 `MyCustomProperty = 0`이 찍혔습니다. 원인을 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

섹션 이름에는 클래스 이름에서 접두사 `A`를 뺀 `MyCharacter`를 적어야 하는데 `AMyCharacter`라고 적어 다른 섹션으로 읽혔기 때문입니다.

</details>

### 3. 마우스로 시점이 돌지 않는다

`CameraBoom->bUsePawnControlRotation`을 `false`로 바꿨더니 마우스를 움직여도 카메라가 캐릭터 주위를 돌지 않습니다. 왜 그런지 이유를 쓰세요.

<details>
<summary>정답</summary>

마우스는 컨트롤러의 회전을 바꾸는데, 이제 스프링 암이 컨트롤러 회전을 따르지 않기 때문입니다. 스프링 암은 부모인 캡슐의 회전만 따르고, 19-5에서 캡슐도 컨트롤러를 따르지 않게 했으므로 막대 끝의 카메라도 돌지 않습니다. 시점을 돌리려면 스프링 암의 `bUsePawnControlRotation`을 다시 `true`로 둡니다.

</details>

### 4. 한 번만 움직인다

`BindAction(MoveAction, ETriggerEvent::Started, this, &AMyCharacter::Move)`로 바꿨더니 `W`를 누르고 있어도 캐릭터가 아주 조금만 움직이고 멈춥니다. 결과의 이유와 고칠 값을 쓰세요.

<details>
<summary>정답</summary>

`Started`는 누르기 시작한 순간 한 번만 불리므로 `Move`가 한 프레임만 실행됩니다. 누르고 있는 동안 매 프레임 불리는 `ETriggerEvent::Triggered`로 되돌립니다.

</details>

### 5. 움직이지 않는 캐릭터

새 입력 액션 `IA_Dash`를 만들고 `IMC_Default`에 `Left Shift`를 연결했습니다. C++에 `DashAction` 변수와 `Dash` 함수도 만들었지만 `Left Shift`를 눌러도 `Dash`가 불리지 않습니다. `AddMappingContext`는 정상적으로 불리고 있습니다. 확인할 곳 두 가지를 쓰세요.

<details>
<summary>정답</summary>

`SetupPlayerInputComponent`에서 `BindAction(DashAction, ...)`으로 `Dash`를 바인딩했는지, `BP_ThirdPersonCharacter`의 클래스 디폴트에서 `DashAction` 칸에 `IA_Dash`를 넣었는지 확인합니다. 둘 중 하나라도 빠지면 액션과 함수가 이어지지 않습니다.

</details>

---

[<< 이전 문서](./18-logging-gamemode.md) / [다음 문서 >>](./20-anim-blueprint-state-machine.md)

[상위 문서로 돌아가기](./README.md)
