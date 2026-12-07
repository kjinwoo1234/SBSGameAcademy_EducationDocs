# Chapter 15 언리얼 C++ 첫걸음 — 부유하는 큐브

> 이 장은 Chapter 08을 마친 뒤 합니다. Chapter 08의 `Event Tick`과 Delta Seconds로 큐브를 돌린 것을 C++로 다시 만듭니다. C++ 클래스·상속·포인터 기초가 필요합니다.

## 학습 목표

- 블루프린트와 C++를 어떤 기준으로 나눠 쓰는지 설명할 수 있다.
- C++ 프로젝트 `Practice`를 만들고 액터 클래스를 추가해 레벨에 배치할 수 있다.
- 생성자, `BeginPlay`, `Tick`이 각각 언제 호출되는지 블루프린트 이벤트에 빗대어 구분할 수 있다.
- 에디터를 끄고 하는 빌드와 라이브 코딩을 상황에 맞게 고르고, 흔한 빌드 오류를 고칠 수 있다.
- C++ 클래스를 부모로 블루프린트를 만들어 겉모습과 수치를 바꿀 수 있다.

## 본문

### 15-1 왜 C++를 함께 쓰는가

Part 02에서는 블루프린트만으로 액터를 움직였습니다. Chapter 08에서는 `Event Tick`에 노드 세 개를 이어 큐브를 돌렸고, Chapter 14에서는 창고를 부수는 게임 하나를 블루프린트로 완성했습니다. 블루프린트로도 게임을 만들 수 있는데 왜 C++를 배울까요?

블루프린트에서 조건을 검사하는 노드를 네 개만 이어 붙여도 선이 화면 밖으로 뻗어 나갑니다. 로직이 길어질수록 어느 선이 어디로 가는지 읽기 어려워지고, 두 사람이 같은 블루프린트를 고치면 어느 쪽 변경을 남길지 글자처럼 비교해서 합칠 수 없습니다. 계산이 많은 기능은 C++보다 느리기도 합니다.

반대로 C++로 큐브 하나를 액터에 붙이려면 헤더에 변수를 선언하고, 생성자에서 만들고, 붙이고, 모형 파일의 경로를 글자로 적어야 합니다. 블루프린트에서는 **컴포넌트 추가** 버튼 한 번이면 끝나는 일입니다.

그래서 언리얼 개발에서는 두 가지를 나눠 씁니다.

| 맡기는 일 | 도구 | 이유 |
|---|---|---|
| 기능과 규칙, 복잡한 계산 | C++ | 긴 로직을 읽기 쉽고 실행이 빠르다. 텍스트라서 비교·합치기가 쉽다 |
| 겉모습 지정, 수치 조절, 간단한 연결 | 블루프린트 | 눈으로 보며 빠르게 바꿀 수 있다. 빌드를 기다리지 않는다 |

두 도구를 같은 기준으로 놓고 비교하면 아래와 같습니다.

| 비교 | 블루프린트 | C++ |
|---|---|---|
| 작성하는 곳 | 언리얼 에디터의 블루프린트 에디터 | Visual Studio |
| 결과 반영 | **컴파일** 버튼, 몇 초 | **빌드**, 수십 초~몇 분 |
| 메시·머티리얼 지정 | 목록에서 고른다 | 애셋 경로를 글자로 적는다 |
| 긴 로직 읽기 | 선이 얽혀 어렵다 | 위에서 아래로 읽는다 |
| 실수했을 때 | 노드가 빨갛게 표시된다 | 빌드 오류 메시지를 읽어야 한다 |

캐릭터가 할 수 있는 동작은 C++ 클래스에 만들고, 그 클래스를 부모로 블루프린트를 만들어 모형과 수치를 정하는 방식이 가장 흔합니다. 위아래로 떠다니며 도는 큐브 `FloatingActor`로 이 흐름을 처음부터 끝까지 한 번 따라갑니다. 동작은 C++가, 모양과 속도는 블루프린트가 맡습니다.

### 15-2 C++ 프로젝트 만들기

블루프린트는 에디터 안에서 **컴파일** 버튼만 누르면 됐지만, C++ 코드는 에디터 밖의 프로그램에서 작성하고 **빌드**(build)해야 합니다. 빌드는 사람이 쓴 코드를 컴퓨터가 실행할 수 있는 파일로 바꾸는 일입니다. 언리얼은 Windows에서 Visual Studio로 빌드하므로, 먼저 Visual Studio를 준비합니다.

1. Visual Studio Installer를 열고 설치된 Visual Studio의 **수정**을 누른다.
2. 워크로드 목록에서 **C++를 사용한 게임 개발**에 체크한다.
3. **수정**(또는 **설치**)을 눌러 설치를 마친다.

이 워크로드가 없으면 프로젝트를 만들 때 컴파일러를 찾을 수 없다는 오류가 나고 C++ 프로젝트가 열리지 않습니다.

이제 C++ 프로젝트를 만듭니다. Part 02까지 쓴 레벨 연습 프로젝트는 블루프린트 프로젝트였으므로, 새 프로젝트를 만듭니다.

1. 프로젝트 브라우저에서 **게임 → 기본**을 고른다.
2. 프로젝트 디폴트에서 **C++**를 고른다.
3. **프로젝트 위치**와 **프로젝트 이름**을 정하고 **생성**을 누른다. 이 과정의 예제 프로젝트 이름은 `Practice`이다.
4. 처음 한 번은 빌드가 돌아 몇 분 걸린다. 끝나면 Visual Studio와 언리얼 에디터가 함께 열린다.
5. 처음 열린 오픈 월드 예제 레벨 대신 새 레벨을 만든다. **파일 → 새 레벨**에서 **기본**을 고르고 **생성**을 누른다.
6. `Ctrl + S`로 `콘텐츠/Maps` 폴더에 `L_Practice`라는 이름으로 저장한다.
7. **편집 → 프로젝트 세팅 → 맵 & 모드**에서 **에디터 시작 맵**과 **게임 기본 맵**을 모두 `L_Practice`로 정한다.

5~7은 Chapter 02의 02-3에서 한 것과 같습니다. `L_Practice`는 이후 장에서도 `Practice` 프로젝트의 연습 레벨로 씁니다.

에디터가 열리고 뷰포트에 `L_Practice` 레벨이 보이면 성공입니다. 콘텐츠 브라우저 왼쪽의 **C++ 클래스** 폴더는 아직 없습니다. 15-3에서 첫 C++ 클래스를 만들면 생깁니다. 블루프린트 프로젝트에는 이 폴더가 생기지 않습니다.

프로젝트 이름에는 영문과 숫자만 쓰고 띄어쓰기나 한글을 넣지 않습니다. 프로젝트 이름이 그대로 C++ 코드 안의 이름(`PRACTICE_API` 등)으로 쓰이기 때문입니다. 저장 위치의 경로도 한글이 없고 짧은 곳(`D:\Unreal\Practice` 등)이 안전합니다.

탐색기로 프로젝트 폴더를 열면 블루프린트 프로젝트보다 폴더가 많습니다.

| 이름 | 들어 있는 것 | 지워도 되나 |
|---|---|---|
| `Source` | C++ 코드. 직접 작성하는 `.h`, `.cpp` 파일이 모두 여기 들어간다 | 안 된다 |
| `Content` | 애셋(`.uasset`, `.umap`) | 안 된다 |
| `Config` | 프로젝트 설정(`.ini`) | 안 된다 |
| `Binaries` | 빌드 결과물(`.dll` 등) | 된다. 다시 빌드하면 생긴다 |
| `Intermediate` | 빌드 중간 파일, 엔진이 자동으로 만든 코드 | 된다. 다시 빌드하면 생긴다 |
| `Saved` | 로그, 자동 저장 파일 | 된다. 로그는 사라진다 |
| `Practice.uproject` | 프로젝트 파일. 더블클릭하면 에디터가 열린다 | 안 된다 |
| `Practice.sln` | Visual Studio 솔루션 파일. 더블클릭하면 Visual Studio가 열린다 | 된다. 다시 만들 수 있다 |

`Practice.sln`이 없어졌거나 Visual Studio에 새 파일이 안 보일 때는 `Practice.uproject`를 우클릭하고 **Generate Visual Studio project files**를 누르면(Windows 11에서는 **추가 옵션 표시** 안에 있습니다) 다시 만들어집니다. 프로젝트를 다른 컴퓨터로 옮길 때는 지워도 되는 폴더를 빼고 옮기면 크기가 크게 줄어듭니다.

### 15-3 C++ 클래스 추가

Chapter 08에서는 콘텐츠 브라우저를 우클릭해 **블루프린트 클래스**를 누르고 부모로 **액터**를 골라 `BP_RotatingCube`를 만들었습니다. C++ 클래스도 같은 방식으로 부모를 고르고 이름을 붙여 만듭니다. 차이는 결과물이 `.uasset` 하나가 아니라 `.h`(헤더)와 `.cpp`(소스) 두 파일이라는 점입니다.

1. 에디터 메뉴 바에서 **툴 → 새로운 C++ 클래스**를 누른다.

![1 툴 메뉴의 새로운 C++ 클래스](./img/15-new-cpp-class-menu.png)

2. **C++ 클래스 추가** 창의 **일반 클래스** 목록에서 부모 클래스로 **액터**를 고르고 **다음**을 누른다.

![1 일반 클래스 탭, 2 액터, 3 다음 버튼](./img/15-new-cpp-class.png)

3. **이름** 칸에 `FloatingActor`를 적고 **클래스 생성**을 누른다. 아래쪽 헤더 파일과 소스 파일 줄에서 만들어질 `.h`, `.cpp` 파일의 위치를 미리 볼 수 있다.

![1 이름 칸의 FloatingActor, 2 클래스 생성 버튼](./img/15-new-cpp-class-name.png)

4. 에디터가 새 클래스를 빌드하는 동안 기다린다. 오른쪽 아래에 진행 알림이 뜬다.
5. Visual Studio에 파일이 바뀌었다는 창이 뜨면 **모두 다시 로드**를 누른다.

Visual Studio의 솔루션 탐색기에서 `Games/Practice/Source/Practice` 아래에 `FloatingActor.h`와 `FloatingActor.cpp`가 보이면 성공입니다. 에디터의 콘텐츠 브라우저 왼쪽에도 **C++ 클래스** 폴더가 생깁니다. 탐색기로 보면 프로젝트 폴더의 `Source/Practice`에 들어 있습니다.

클래스 이름은 `FloatingActor`로 지었지만 코드 안에서는 `AFloatingActor`로 되어 있습니다. 액터를 상속받는 클래스 이름 앞에는 `A`를 붙이는 것이 언리얼의 규칙이고, 엔진이 자동으로 붙여 줍니다. 이름 규칙은 Chapter 16에서 정리합니다.

헤더 파일 `FloatingActor.h`를 열면 아래와 같습니다(주석 일부는 줄였습니다).

```cpp
// FloatingActor.h
#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "FloatingActor.generated.h"

UCLASS()
class PRACTICE_API AFloatingActor : public AActor
{
	GENERATED_BODY()

public:
	AFloatingActor();

protected:
	virtual void BeginPlay() override;

public:
	virtual void Tick(float DeltaTime) override;
};
```

#### 코드 해석

- `class AFloatingActor : public AActor`는 C++ 과정에서 배운 상속 그대로입니다. 블루프린트를 만들 때 부모로 **액터**를 고른 것과 같습니다.
- `UCLASS()`와 `GENERATED_BODY()`는 이 클래스를 언리얼 에디터가 알아보게 해 주는 표시입니다. 지우면 에디터의 C++ 클래스 목록에 나타나지 않고 빌드도 실패합니다.
- `FloatingActor.generated.h`는 엔진이 빌드할 때 자동으로 만드는 파일입니다. `#include` 줄 가운데 반드시 맨 마지막에 와야 합니다. 다른 `#include`를 이 아래에 추가하면 빌드 오류가 납니다.
- `PRACTICE_API`는 프로젝트 이름을 대문자로 쓴 것으로, 다른 모듈에서 이 클래스를 쓸 수 있게 해 줍니다. 손대지 않습니다.
- `virtual ... override`는 부모 `AActor`가 가진 `BeginPlay`, `Tick`을 이 클래스에서 다시 정의한다는 뜻입니다.

헤더의 각 줄은 Chapter 16과 Chapter 17에서 하나씩 자세히 읽습니다. 지금은 새로 추가하는 변수와 함수를 `GENERATED_BODY()` 아래, 클래스의 중괄호 안에 넣는다는 것만 기억합니다.

### 15-4 자동 생성된 함수 세 개

블루프린트를 새로 만들면 이벤트 그래프에 `Event BeginPlay`와 `Event Tick`이 미리 놓여 있었습니다. C++ 클래스도 마찬가지로, 생성된 `FloatingActor.cpp`에 함수 세 개가 미리 들어 있습니다(주석은 뺐습니다).

```cpp
// FloatingActor.cpp
AFloatingActor::AFloatingActor()
{
	PrimaryActorTick.bCanEverTick = true;
}

void AFloatingActor::BeginPlay()
{
	Super::BeginPlay();
}

void AFloatingActor::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);
}
```

#### 코드 해석

- `AFloatingActor()`는 **생성자**(constructor)입니다. 이 클래스의 기본값을 정하는 곳으로 씁니다. 컴포넌트를 만들어 붙이거나 변수의 처음 값을 넣습니다. 블루프린트 에디터의 **컴포넌트** 탭에서 큐브를 추가하고 디테일 패널에서 값을 정하던 일을 코드로 하는 자리입니다.
- `BeginPlay`는 게임이 시작되어 액터가 레벨에 나타났을 때 한 번 호출됩니다. 블루프린트의 `Event BeginPlay`와 같습니다.
- `Tick`은 매 프레임 호출됩니다. 블루프린트의 `Event Tick`과 같습니다. 매개변수 `DeltaTime`은 이전 프레임부터 지금 프레임까지 걸린 시간(초)이고, Chapter 08의 Delta Seconds 핀과 같은 값입니다.
- `PrimaryActorTick.bCanEverTick = true`는 이 액터의 `Tick`을 호출하겠다는 설정입니다. `false`로 바꾸면 `Tick` 안에 무엇을 적어도 호출되지 않습니다. 매 프레임 할 일이 없는 액터는 `false`로 두어 성능을 아낍니다.
- `Super::`는 부모 클래스의 같은 함수를 먼저 호출한다는 뜻입니다. 지우면 엔진이 해 주던 기본 처리가 빠집니다. 예를 들어 `Super::BeginPlay()`를 지우면 이 액터에 붙은 컴포넌트들의 `BeginPlay`가 불리지 않고, 플레이할 때 엔진이 오류를 내며 멈출 수 있으므로 그대로 둡니다.

세 함수를 블루프린트와 나란히 놓으면 아래와 같습니다.

| C++ | 블루프린트에서 같은 일 | 호출되는 때 |
|---|---|---|
| 생성자 `AFloatingActor()` | 컴포넌트 탭, 클래스 디폴트의 기본값 | 클래스의 기본 객체를 만들 때, 레벨에 놓거나 스폰할 때. 에디터에서도 불린다 |
| `BeginPlay()` | `Event BeginPlay` | 플레이가 시작되거나 게임 중에 스폰되어 레벨에 나타났을 때 한 번 |
| `Tick(float DeltaTime)` | `Event Tick`과 Delta Seconds 핀 | 플레이 중 매 프레임 |

생성자와 `BeginPlay`는 둘 다 "처음에 한 번"이라 헷갈리기 쉽습니다. 생성자는 플레이를 누르지 않아도 에디터가 클래스를 불러올 때나 레벨에 끌어다 놓을 때 호출되는 기본값 설정용입니다. 그래서 생성자에서는 다른 액터를 찾거나 게임 상태를 읽으면 안 됩니다. 아직 게임이 시작되지 않았기 때문입니다. "게임이 시작되면 한 번 할 일"은 `BeginPlay`에 넣습니다.

### 15-5 메시 컴포넌트 붙이기

지금 `FloatingActor`는 레벨에 놓아도 보이는 것이 없습니다. Chapter 08의 `BP_RotatingCube`도 처음에는 모양이 없어서 **컴포넌트** 탭에서 **큐브**를 추가했습니다. C++에서는 같은 일을 세 단계로 합니다. 헤더에 컴포넌트를 담을 변수를 선언하고, 생성자에서 컴포넌트를 만들고, 어떤 모형을 보여 줄지 지정합니다.

먼저 헤더 파일의 클래스 안, 생성자 선언이 있는 `public:` 아래에 컴포넌트를 가리킬 포인터를 선언합니다.

```cpp
// FloatingActor.h
public:
	AFloatingActor();

	UPROPERTY(VisibleAnywhere)
	UStaticMeshComponent* VisualMesh;
```

#### 코드 해석

- `UStaticMeshComponent`는 **스태틱 메시**(static mesh, 움직이는 뼈대가 없는 3D 모형)를 화면에 보여 주는 컴포넌트입니다. 블루프린트에서 큐브 컴포넌트를 추가했을 때 붙던 것과 같은 종류입니다.
- `*`가 붙은 포인터로 선언합니다. 컴포넌트 자체는 엔진이 만들어 관리하고, 액터는 그 위치만 기억합니다.
- 윗줄의 `UPROPERTY(VisibleAnywhere)`는 이 변수를 에디터의 디테일 패널에서 볼 수 있게 해 주는 표시입니다. 빼면 빌드는 되지만 블루프린트 에디터에서 이 컴포넌트를 선택해 모형을 바꿀 수 없고, 엔진이 이 포인터를 추적하지 못합니다. 자세한 의미는 Chapter 16에서 배우고, 지금은 컴포넌트 변수 위에는 항상 적는다고 기억합니다.

다음으로 `.cpp`에서 컴포넌트를 만들고 큐브 모형을 지정합니다. 파일 위쪽 `#include "FloatingActor.h"` 아래에 두 줄을 추가하고, 생성자를 아래처럼 바꿉니다.

```cpp
// FloatingActor.cpp
#include "FloatingActor.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"

AFloatingActor::AFloatingActor()
{
	PrimaryActorTick.bCanEverTick = true;

	VisualMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh"));
	RootComponent = VisualMesh;

	static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeVisualAsset(
		TEXT("/Engine/BasicShapes/Cube.Cube"));

	if (CubeVisualAsset.Succeeded())
	{
		VisualMesh->SetStaticMesh(CubeVisualAsset.Object);
		VisualMesh->SetRelativeLocation(FVector(0.0f, 0.0f, 0.0f));
	}
}
```

#### 코드 해석

- 추가한 두 `#include`는 `UStaticMeshComponent`와 `ConstructorHelpers`가 어떻게 생겼는지 알려 주는 헤더입니다. 헤더에서는 포인터만 선언했으므로 몰라도 되지만, `.cpp`에서 `VisualMesh->SetStaticMesh`처럼 함수를 부르려면 그 클래스의 내용을 알아야 합니다. 빠졌을 때 "정의되지 않은 형식" 같은 오류가 나면 이 줄을 먼저 확인합니다.
- `CreateDefaultSubobject<타입>(TEXT("이름"))`은 컴포넌트를 만드는 함수입니다. 언리얼에서는 `new` 대신 이 함수를 씁니다. 엔진이 메모리를 관리해 주므로 `delete`를 직접 호출하지 않습니다. 괄호 안의 이름은 같은 액터 안에서 겹치면 안 되고, 생성자 안에서만 부를 수 있습니다.
- `TEXT("...")`는 언리얼에서 문자열을 적을 때 감싸는 매크로입니다. 한글 등 여러 나라 글자를 안전하게 다루기 위해 씁니다.
- `RootComponent = VisualMesh`는 이 메시를 액터의 **루트 컴포넌트**(root component), 즉 맨 위 부품으로 정합니다. 액터의 위치와 회전은 루트 컴포넌트의 위치와 회전입니다. 그래서 `Tick`에서 액터를 움직이면 이 메시가 함께 움직입니다. 블루프린트 에디터의 컴포넌트 탭에서 맨 위에 있는 항목이 루트 컴포넌트입니다. 루트 아래에 다른 컴포넌트를 붙이는 `SetupAttachment`는 Chapter 17에서 씁니다.
- `ConstructorHelpers::FObjectFinder<타입>`은 애셋의 경로로 애셋을 찾아오는 도구입니다. 생성자 안에서만 쓸 수 있습니다. 앞의 `static`은 액터가 여러 개 만들어져도 찾기를 한 번만 하라는 뜻입니다.
- `Succeeded()`는 찾기에 성공했는지 알려 줍니다. 성공했을 때만 `SetStaticMesh`로 찾은 모형을 지정합니다. 이 검사를 빼고 경로가 틀리면 빈 값을 지정하게 되어 큐브가 보이지 않습니다.
- `SetRelativeLocation`은 부모를 기준으로 한 컴포넌트의 위치를 정합니다. `FVector`는 X, Y, Z 세 값을 담는 언리얼의 벡터 타입이고, 단위는 센티미터입니다. 루트 컴포넌트는 부모가 없으므로 여기서는 기본값 그대로이고, 메시를 액터 중심에서 띄우고 싶을 때 이 값을 바꿉니다.

경로 문자열은 직접 외워 적지 않습니다. 엔진이 애셋을 찾을 때 쓰는 주소를 복사해 붙여 넣습니다.

1. 콘텐츠 브라우저에서 `엔진/콘텐츠/BasicShapes` 폴더를 연다. `엔진`이 보이지 않으면 콘텐츠 브라우저 오른쪽 위의 톱니바퀴 **세팅** 버튼에서 **엔진 콘텐츠**에 체크한다.
2. `Cube`를 우클릭하고 **레퍼런스 복사**를 누른다.
3. Visual Studio에서 `TEXT("")`의 따옴표 사이에 붙여 넣는다.
4. 붙여 넣은 글자 `StaticMesh'/Engine/BasicShapes/Cube.Cube'`에서 작은따옴표 안쪽만 남기고 앞의 `StaticMesh'`와 끝의 `'`를 지운다.

| 복사 메뉴 | 복사되는 것 | `FObjectFinder`에 쓰나 |
|---|---|---|
| **레퍼런스 복사** | `StaticMesh'/Engine/...'` 엔진 안의 주소 | 쓴다. 작은따옴표 안쪽만 |
| **파일 경로 복사** | `C:\...\Engine\Content\BasicShapes\Cube.uasset` 하드디스크의 파일 위치 | 쓰지 않는다 |

경로의 맨 앞 이름은 애셋이 어느 콘텐츠에 들어 있는지를 가리킵니다.

| 경로 앞부분 | 가리키는 곳 | 콘텐츠 브라우저에서 |
|---|---|---|
| `/Game/` | 프로젝트의 `Content` 폴더 | `콘텐츠` |
| `/Engine/` | 엔진에 들어 있는 콘텐츠 | `엔진/콘텐츠` |

`Cube`는 엔진에 들어 있는 기본 모형이라 어느 프로젝트에서나 같은 경로로 찾을 수 있습니다. 엔진 애셋은 여러 프로젝트가 함께 쓰므로 열어서 고치지 않고, 이렇게 가져다 쓰기만 합니다.

자주 하는 실수는 경로를 손으로 적다가 틀리는 것입니다. `/Engine/` 대신 `/Game/`을 적거나 `BasicShapes`의 철자를 틀리면 찾기가 실패하고, 빌드는 되는데 레벨에 놓은 `FloatingActor`가 보이지 않습니다. 출력 로그에 경로를 찾지 못했다는 메시지가 남습니다. 이때는 **레퍼런스 복사**로 경로를 다시 붙여 넣습니다.

### 15-6 Tick에서 부유와 회전

Chapter 08에서는 `Event Tick`에 `Add Actor World Rotation`을 잇고 Delta Seconds에 90을 곱해 큐브를 돌렸습니다. 같은 일을 C++의 `Tick`에서 합니다. 여기에 위아래로 떠다니는 움직임을 더해, 매 프레임 "지금 위치와 회전을 읽고 → 이번 프레임에 바뀔 만큼 더하고 → 다시 적용"하는 순서로 씁니다.

```cpp
// FloatingActor.cpp
void AFloatingActor::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);

	FVector NewLocation = GetActorLocation();
	FRotator NewRotation = GetActorRotation();

	float RunningTime = GetGameTimeSinceCreation();
	float DeltaHeight = FMath::Sin(RunningTime + DeltaTime) - FMath::Sin(RunningTime);
	NewLocation.Z += DeltaHeight * 20.0f;

	float DeltaRotation = DeltaTime * 20.0f;
	NewRotation.Yaw += DeltaRotation;

	SetActorLocationAndRotation(NewLocation, NewRotation);
}
```

#### 코드 해석

- `GetActorLocation`과 `GetActorRotation`은 액터의 지금 위치와 회전을 가져옵니다. 돌려받은 값은 복사본이라서 `NewLocation`을 바꿔도 액터는 아직 움직이지 않습니다. 마지막 줄에서 적용해야 움직입니다.
- `FRotator`는 회전을 담는 타입이고 `Pitch`, `Yaw`, `Roll` 세 값을 가집니다. `Yaw`는 위에서 내려다봤을 때 도는 방향으로, Chapter 08의 **Delta Rotation Z**와 같은 축입니다.
- `GetGameTimeSinceCreation`은 이 액터가 만들어진 뒤 흐른 시간을 초 단위로 돌려줍니다. 계속 커지는 값입니다.
- `FMath::Sin`은 사인 함수입니다. 넣는 값이 계속 커져도 결과는 `-1`과 `1` 사이를 부드럽게 오르내립니다. 이 성질 덕분에 위아래로 왕복하는 움직임이 만들어집니다. 한 번 왕복하는 데 약 6.28초(2π초)가 걸립니다.
- `DeltaHeight`는 지금 시각의 사인 값과 `DeltaTime`만큼 뒤의 사인 값의 차이입니다. 높이를 통째로 정하지 않고 이번 프레임에 움직일 높이만큼만 더하므로, 레벨에 놓은 높이를 중심으로 떠다닙니다.
- `DeltaHeight * 20.0f`에서 `20.0f`는 속도가 아니라 **흔들리는 폭**입니다. 사인 값이 -1~1 사이를 오가므로 큐브는 처음 높이에서 대략 위아래 20cm 안에서 움직입니다. 40으로 바꾸면 폭이 두 배가 되고, 왕복 시간은 그대로입니다.
- `DeltaTime * 20.0f`는 Chapter 08에서 Delta Seconds에 90을 곱한 것과 같습니다. 컴퓨터 성능과 관계없이 1초에 20도씩 돌게 합니다. `DeltaTime`을 빼고 `NewRotation.Yaw += 20.0f;`라고 쓰면 프레임마다 20도씩 돌아 1초에 60프레임이면 1200도, 120프레임이면 2400도를 돌게 됩니다.
- `f`는 숫자를 `float` 타입으로 적는다는 표시입니다. `DeltaTime`이 `float`이므로 맞춰 씁니다.
- `SetActorLocationAndRotation`은 계산한 위치와 회전을 액터에 한 번에 적용합니다.

블루프린트 노드와 C++ 함수는 이름이 거의 같습니다. 블루프린트에서 쓰던 노드 이름에서 띄어쓰기를 빼면 C++ 함수 이름이 되는 경우가 많습니다.

| 블루프린트 노드 | C++ |
|---|---|
| `Event Tick`의 Delta Seconds 핀 | `Tick(float DeltaTime)`의 `DeltaTime` |
| `Get Actor Location` | `GetActorLocation()` |
| `Get Actor Rotation` | `GetActorRotation()` |
| `Set Actor Location And Rotation` | `SetActorLocationAndRotation()` |
| `Add Actor World Rotation` | `AddActorWorldRotation()` |
| `Sin (Radians)` | `FMath::Sin()` |

그래서 회전만 하려면 Chapter 08과 똑같이 `AddActorWorldRotation(FRotator(0.0f, DeltaTime * 20.0f, 0.0f));` 한 줄로도 됩니다. `FRotator`를 만들 때는 괄호 안 순서가 `Pitch, Yaw, Roll`입니다. 첫 칸에 값을 넣으면 앞뒤로 고개를 숙이듯 돌므로, 위에서 볼 때 돌리려면 가운데 칸에 넣습니다.

### 15-7 빌드하기

블루프린트는 **컴파일** 버튼을 누르면 몇 초 만에 바뀐 동작이 반영됐습니다. C++ 코드는 Visual Studio에서 저장만 해서는 에디터에 아무 변화가 없습니다. 작성한 코드를 실행 가능한 파일(`Binaries` 폴더의 `.dll`)로 바꾸는 **빌드**를 해야 에디터가 새 코드를 알아봅니다.

먼저 Visual Studio 위쪽 도구 모음의 설정이 아래와 같은지 확인합니다. 프로젝트를 만들 때 자동으로 맞춰져 있지만, 실수로 바뀌면 빌드한 결과가 에디터에 반영되지 않습니다.

| 칸 | 값 | 뜻 |
|---|---|---|
| 솔루션 구성 | `Development Editor` | 언리얼 에디터에서 쓸 코드로 빌드한다 |
| 솔루션 플랫폼 | `Win64` | 64비트 Windows용으로 빌드한다 |
| 시작 프로젝트 | `Practice` | `F5`를 눌렀을 때 실행할 프로젝트. 솔루션 탐색기에서 굵게 표시된다 |

빌드하는 방법은 두 가지입니다.

**방법 1. 에디터를 끄고 빌드**

1. 언리얼 에디터에서 **파일 → 모두 저장**을 누르고 에디터를 닫는다.
2. Visual Studio에서 **빌드 → 솔루션 빌드**(`Ctrl + Shift + B`)를 누른다.
3. 아래쪽 **출력** 창 마지막 줄의 `빌드:` 뒤에 `실패 0`이 보이면 빌드 성공이다.
4. `F5`를 눌러 에디터를 다시 연다. `Practice.uproject`를 더블클릭해도 된다.

**방법 2. 라이브 코딩**

**라이브 코딩**(Live Coding)은 에디터를 켠 채로 바뀐 코드만 빌드해 바로 끼워 넣는 기능입니다.

1. Visual Studio에서 `Ctrl + S`로 코드를 저장한다.
2. 언리얼 에디터를 클릭해 앞으로 가져온 뒤 `Ctrl + Alt + F11`을 누른다. 에디터 오른쪽 아래의 라이브 코딩(컴파일) 버튼을 눌러도 된다.
3. **Live Coding** 창이 뜨고 빌드가 진행된다. 마지막에 초록색으로 `Patch creation for module ... successful` 줄이 찍히면 반영된 것이다.

![1 에디터 오른쪽 아래의 라이브 코딩 버튼, 2 Live Coding 창의 초록색 성공 메시지](./img/15-live-coding.png)

Live Coding 창의 글자는 한국어 에디터에서도 영어로 나옵니다.

| 비교 | 에디터를 끄고 빌드 | 라이브 코딩 |
|---|---|---|
| 걸리는 시간 | 에디터를 다시 여는 시간까지 1분 이상 | 몇 초~수십 초 |
| 헤더(`.h`)를 바꿨을 때 | 확실히 반영된다 | 반영이 불완전하거나 에디터가 불안정해질 수 있다 |
| `.cpp`의 계산만 고쳤을 때 | 된다 | 충분하다 |
| 생성자를 고쳤을 때 | 확실히 반영된다 | 이미 놓인 액터에는 반영되지 않을 수 있다 |

헤더 파일에 변수나 함수를 새로 선언했거나 생성자를 고쳤을 때는 에디터를 끄고 빌드합니다. `Tick` 안의 숫자나 계산처럼 `.cpp` 함수 안쪽만 고쳤을 때는 라이브 코딩으로 충분합니다. 헷갈리면 에디터를 끄고 빌드하는 쪽이 안전합니다.

이제 큐브를 확인합니다.

1. 콘텐츠 브라우저 왼쪽에서 `C++ 클래스/Practice` 폴더를 연다.
2. `FloatingActor`를 레벨 뷰포트로 끌어다 놓는다.
3. 툴바의 **플레이**를 누른다.

큐브가 위아래로 천천히 떠다니며 제자리에서 돌면 성공입니다.

![1 콘텐츠 브라우저의 C++ 클래스/Practice 폴더, 2 FloatingActor 클래스, 3 레벨에 놓여 떠 있는 큐브](./img/15-floating-actor-in-level.png)


**빌드 오류 읽기**

빌드가 실패하면 **출력** 창에 `error`가 들어간 줄이 생깁니다. 오류가 여러 개여도 맨 위의 첫 번째 오류부터 고칩니다. 앞의 오류 하나 때문에 뒤에 오류가 줄줄이 생기는 경우가 많기 때문입니다. 오류 줄을 더블클릭하면 해당 코드 줄로 이동합니다.

Visual Studio 코드 창의 빨간 밑줄과 **오류 목록** 창은 **IntelliSense**(코드를 쓰는 동안 미리 검사해 주는 기능)가 표시한 것이라 실제 빌드 결과와 다를 수 있습니다. 언리얼 매크로를 잘 이해하지 못해 멀쩡한 코드에도 빨간 줄을 긋는 일이 흔합니다. **오류 목록** 창 위쪽의 `빌드 + IntelliSense`를 `빌드만`으로 바꾸면 실제 빌드 오류만 보입니다. 빌드가 성공했다면 빨간 밑줄은 무시해도 됩니다.

**자주 하는 실수**

| 증상 | 원인 | 고치는 법 |
|---|---|---|
| Visual Studio 빌드가 라이브 코딩이 켜져 있어 빌드할 수 없다는 메시지로 실패한다 | 에디터가 켜진 상태에서 Visual Studio로 빌드했다 | 에디터를 닫고 다시 빌드하거나, 에디터에서 `Ctrl + Alt + F11`로 라이브 코딩한다 |
| 빌드는 성공했는데 디테일 패널에 새 변수 칸이 없다 | 헤더를 바꾸고 라이브 코딩만 했다 | 에디터를 닫고 Visual Studio에서 빌드한 뒤 다시 연다 |
| `.generated.h` 뒤에 `#include`가 있다는 오류 | 헤더에서 `#include`를 `FloatingActor.generated.h` 아래에 추가했다 | 추가한 `#include`를 `.generated.h` 줄 위로 옮긴다 |
| `Practice.uproject`를 열 때 모듈을 다시 빌드할지 묻는 창이 뜬다 | 코드가 바뀌었는데 빌드된 파일이 없거나 오래됐다 | **예**를 누른다. 다시 빌드에 실패하면 Visual Studio에서 빌드해 오류를 확인한다 |
| 오류가 수십 개 나온다 | 세미콜론(`;`)이나 중괄호 하나가 빠졌다 | 출력 창의 첫 번째 오류 줄과 그 바로 윗줄을 본다 |

### 15-8 속도를 디테일 패널에서 조절하기

코드에 적은 `20.0f`를 바꾸려면 매번 코드를 고치고 다시 빌드해야 합니다. 레벨에 큐브를 세 개 놓고 하나만 빠르게 돌리고 싶어도 방법이 없습니다. Chapter 10에서 블루프린트 변수에 **인스턴스 편집가능**을 켜서 레벨에 놓인 액터마다 값을 따로 정했던 것처럼, 값을 변수로 빼서 에디터에서 조절할 수 있게 만듭니다.

헤더의 `VisualMesh` 아래에 변수 두 개를 추가합니다.

```cpp
// FloatingActor.h
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FloatingActor")
	float FloatSpeed = 20.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FloatingActor")
	float RotationSpeed = 20.0f;
```

`.cpp`의 `Tick`에서 숫자 `20.0f` 두 곳을 변수로 바꿉니다.

```cpp
// FloatingActor.cpp의 Tick 안
	NewLocation.Z += DeltaHeight * FloatSpeed;

	float DeltaRotation = DeltaTime * RotationSpeed;
```

#### 코드 해석

- `float FloatSpeed = 20.0f;`처럼 선언하는 자리에서 기본값을 줄 수 있습니다. 생성자 안에서 `FloatSpeed = 20.0f;`라고 써도 결과는 같습니다.
- `EditAnywhere`는 디테일 패널에서 이 값을 수정할 수 있게 합니다. 레벨에 놓인 액터마다 따로, 그리고 블루프린트의 클래스 디폴트에서도 바꿀 수 있습니다.
- `BlueprintReadWrite`는 블루프린트 그래프에서 이 값을 읽고 쓸 수 있게 합니다. 빼면 디테일 패널에서는 보이지만 이벤트 그래프에서 `Get Float Speed` 노드를 만들 수 없습니다.
- `Category = "FloatingActor"`는 디테일 패널에서 이 값이 표시될 묶음의 이름입니다. 빼면 기본 묶음에 섞여 찾기 어렵습니다.
- `FloatSpeed`는 이름과 달리 15-6에서 본 것처럼 떠다니는 폭을 정합니다. 이름은 Chapter 16 이후 장에서도 그대로 쓰므로 바꾸지 않습니다.

헤더를 바꿨으므로 에디터를 끄고 빌드한 뒤 다시 엽니다. 레벨의 `FloatingActor`를 선택하면 디테일 패널의 **Floating Actor** 묶음에 **Float Speed**와 **Rotation Speed** 칸이 생깁니다. 변수 이름 `FloatSpeed`가 에디터에서는 단어마다 띄어 쓴 **Float Speed**로 보이고, 카테고리 이름 `FloatingActor`도 **Floating Actor**로 띄어 써서 보입니다.

**Rotation Speed**를 `180`으로 바꾸고 플레이했을 때 큐브가 1초에 반 바퀴씩 빠르게 돌면 성공입니다.

| 비교 | 블루프린트 변수 (Chapter 10) | C++ 변수 |
|---|---|---|
| 만드는 곳 | **내 블루프린트** 탭의 변수 **+** | 헤더의 `UPROPERTY` 줄과 변수 선언 |
| 레벨마다 값 바꾸기 | **인스턴스 편집가능** 체크 | `EditAnywhere` |
| 그래프에서 읽고 쓰기 | 기본으로 된다 | `BlueprintReadWrite` |
| 디테일 패널 묶음 | 변수의 **카테고리** | `Category = "..."` |

### 15-9 블루프린트와 연계

큐브 말고 구나 원기둥이 떠다니게 하고 싶다면 어떻게 할까요? 생성자의 경로를 바꾸고 다시 빌드할 수도 있지만, 모양이 바뀔 때마다 코드를 고치는 것은 15-1에서 말한 "겉모습은 블루프린트" 원칙에 맞지 않습니다. 이 C++ 클래스를 부모로 블루프린트를 만들어 모양을 바꿉니다. Chapter 08에서 부모로 **액터**를 골랐던 자리에 직접 만든 `FloatingActor`를 고르는 것과 같습니다.

1. 콘텐츠 브라우저에서 `C++ 클래스/Practice` 폴더의 `FloatingActor`를 우클릭하고 **FloatingActor 기반 블루프린트 클래스 생성**을 누른다.
2. 이름을 `BP_FloatingActor`로 짓고 `콘텐츠` 폴더에 저장한다.
3. 열린 블루프린트 에디터의 **컴포넌트** 탭에서 **Visual Mesh (Mesh)**를 선택한다.
4. 콘텐츠 브라우저의 `엔진/콘텐츠/BasicShapes`에서 다른 모형(예: `Sphere`)을 끌어다 디테일 패널의 **스태틱 메시** 칸에 놓는다.
5. 툴바의 **클래스 디폴트**를 누르고 디테일 패널의 **Floating Actor** 묶음에서 **Rotation Speed**를 `90`으로 바꾼다.
6. **컴파일**과 **저장**을 누르고 `BP_FloatingActor`를 레벨에 놓는다.

![1 컴포넌트 탭의 Visual Mesh, 2 디테일 패널의 스태틱 메시 칸에 들어간 Sphere, 3 툴바의 클래스 디폴트](./img/15-bp-floating-actor-mesh.png)

컴포넌트 탭의 **Visual Mesh (Mesh)**는 앞쪽이 변수 이름 `VisualMesh`를 띄어 쓴 것이고, 괄호 안은 `CreateDefaultSubobject`에 준 이름 `Mesh`입니다. 오른쪽의 **C++에서 편집**은 이 컴포넌트가 C++ 부모 클래스에서 만들어졌다는 표시입니다.


플레이했을 때 바꾼 모형이 `FloatingActor`보다 빠르게 돌며 떠다니면 성공입니다. 이벤트 그래프에는 노드를 하나도 넣지 않았는데 움직이는 것은, 부모인 C++ 클래스의 `Tick`을 그대로 물려받았기 때문입니다.

떠다니고 회전하는 동작은 C++에 있고, 어떤 모형으로 얼마나 빠르게 보일지는 블루프린트에서 정했습니다. 코드에서는 경로를 글자로 적어야 했던 일을 블루프린트에서는 목록에서 고르기만 하면 됩니다. 15-1에서 말한 역할 분담이 이것입니다.

| 정하는 것 | 어디서 | 바꾸면 |
|---|---|---|
| 떠다니고 도는 방법 | `FloatingActor.cpp`의 `Tick` | 빌드가 필요하다. `BP_FloatingActor`에도 자동으로 반영된다 |
| 기본 모형, 기본 속도 | `BP_FloatingActor`의 컴포넌트 탭, 클래스 디폴트 | 컴파일만 하면 된다 |
| 레벨에 놓인 하나의 속도 | 레벨에서 선택한 액터의 디테일 패널 | 그 액터 하나만 바뀐다 |

블루프린트 에디터에서 컴포넌트 탭에 **Visual Mesh**가 안 보이거나 선택해도 디테일 패널이 비어 있다면, 헤더에서 `UPROPERTY(VisibleAnywhere)`를 빼먹었는지 확인합니다. 고친 뒤에는 에디터를 끄고 빌드합니다.

### 15-10 따라하기 — 부유하는 큐브

1. Visual Studio Installer에서 **C++를 사용한 게임 개발** 워크로드가 설치되어 있는지 확인한다.
2. 프로젝트 브라우저에서 **게임 → 기본**, **C++**로 `Practice` 프로젝트를 만든다.
3. **파일 → 새 레벨 → 기본**으로 레벨을 만들어 `콘텐츠/Maps/L_Practice`로 저장하고, 에디터 시작 맵과 게임 기본 맵으로 정한다.
4. **툴 → 새로운 C++ 클래스**에서 부모 **액터**, 이름 `FloatingActor`로 클래스를 만든다.
5. `FloatingActor.h`의 `public:` 아래에 `UPROPERTY(VisibleAnywhere)`와 `UStaticMeshComponent* VisualMesh;`를 선언한다.
6. `FloatingActor.cpp` 위쪽에 `Components/StaticMeshComponent.h`와 `UObject/ConstructorHelpers.h`를 `#include`한다.
7. 생성자에서 `CreateDefaultSubobject`로 `VisualMesh`를 만들고 `RootComponent`로 정한다.
8. `엔진/콘텐츠/BasicShapes`의 `Cube`를 **레퍼런스 복사**해 `FObjectFinder` 경로로 넣고, `Succeeded()`일 때 `SetStaticMesh`로 지정한다.
9. `Tick`에 부유와 회전 코드를 넣는다.
10. 에디터를 닫고 Visual Studio에서 `Ctrl + Shift + B`로 빌드한 뒤 `F5`로 에디터를 연다.
11. `C++ 클래스/Practice`의 `FloatingActor`를 레벨에 놓고 플레이해 떠다니며 도는지 확인한다.
12. `Tick`의 회전 숫자를 `20.0f`에서 `60.0f`로 바꾸고 `Ctrl + Alt + F11`로 라이브 코딩해 더 빨리 도는지 확인한다. 확인한 뒤 `20.0f`로 되돌린다.
13. 헤더에 `FloatSpeed`, `RotationSpeed`를 추가하고 `Tick`의 숫자를 변수로 바꾼 뒤, 에디터를 닫고 빌드한다.
14. 레벨에 `FloatingActor`를 세 개 놓고 디테일 패널에서 **Rotation Speed**를 `20`, `90`, `180`으로 다르게 준다.
15. `FloatingActor`를 부모로 `BP_FloatingActor`를 만들고 `VisualMesh`의 스태틱 메시를 `Sphere`로, 클래스 디폴트의 **Rotation Speed**를 `90`으로 바꾼다.
16. `BP_FloatingActor`를 레벨에 놓고 플레이해 네 액터가 모두 다른 속도로 떠다니면 완성이다.

헤더에 그대로 적은 `UCLASS`, `UPROPERTY`와 이름 앞의 `A`, `U`, `F`가 무엇인지는 Chapter 16에서 배웁니다.

## 연습문제

### 1. 생성자와 BeginPlay

`FloatingActor`의 생성자에 넣어야 할 코드와 `BeginPlay`에 넣어야 할 코드를 고르세요. 각각 기호만 쓰세요.

- (가) `VisualMesh`를 `CreateDefaultSubobject`로 만든다.
- (나) 게임이 시작되면 레벨에 있는 다른 액터를 찾아 기억해 둔다.
- (다) `FObjectFinder`로 큐브 모형을 찾는다.

<details>
<summary>정답</summary>

생성자: (가), (다). `BeginPlay`: (나).

`CreateDefaultSubobject`와 `FObjectFinder`는 생성자 안에서만 쓸 수 있는 기본값 설정용 도구입니다. 생성자는 에디터에서 클래스를 불러올 때도 호출되어 아직 게임이 시작되지 않았으므로, 다른 액터를 찾는 일은 `BeginPlay`에서 합니다.

</details>

### 2. DeltaTime을 빼면

`Tick`의 회전 코드를 `NewRotation.Yaw += RotationSpeed;`로 바꾸고 1초에 60프레임이 나오는 컴퓨터에서 플레이했습니다. **Rotation Speed**가 `20`일 때 1초에 몇 도를 도는지 쓰고, 120프레임이 나오는 컴퓨터에서는 어떻게 되는지 이유와 함께 한두 문장으로 쓰세요.

<details>
<summary>정답</summary>

60프레임에서는 1초에 1200도, 120프레임에서는 2400도를 돌아 두 배 빨라집니다.

`DeltaTime`을 곱하지 않으면 "1초에 20도"가 아니라 "한 프레임에 20도"가 되므로, 프레임이 많이 그려지는 컴퓨터일수록 빨리 돕니다. Chapter 08에서 Delta Seconds를 곱한 이유와 같습니다.

</details>

### 3. 보이지 않는 큐브

빌드는 성공했고 `FloatingActor`를 레벨에 놓아 선택하면 위치 기즈모는 나타나는데, 큐브가 보이지 않습니다. 확인한 결과 생성자의 경로가 `TEXT("/Game/BasicShapes/Cube.Cube")`로 적혀 있었습니다. 큐브가 보이지 않는 이유를 코드의 함수 이름을 넣어 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

`FObjectFinder`가 `/Game/BasicShapes/Cube` 경로에서 애셋을 찾지 못해 `Succeeded()`가 거짓이 되었고, 그래서 `SetStaticMesh`가 호출되지 않아 메시가 비어 있기 때문입니다.

`/Game/`은 프로젝트의 `콘텐츠` 폴더를 가리키는데, `BasicShapes`는 엔진 콘텐츠에 있습니다. `Cube`를 **레퍼런스 복사**해 `/Engine/BasicShapes/Cube.Cube`로 고치면 해결됩니다.

</details>

### 4. 라이브 코딩으로 충분한가

아래 두 경우에 각각 라이브 코딩(`Ctrl + Alt + F11`)과 에디터를 끄고 빌드하기 중 무엇을 고를지 쓰고, 이유를 한 문장씩 쓰세요.

- (가) `Tick` 안의 `20.0f`를 `40.0f`로 바꿨다.
- (나) 헤더에 `UPROPERTY(EditAnywhere) float FloatSpeed = 20.0f;`를 추가했다.

<details>
<summary>정답</summary>

(가) 라이브 코딩. `.cpp` 함수 안쪽의 계산만 바뀌었으므로 에디터를 켠 채로 빠르게 반영할 수 있습니다.

(나) 에디터를 끄고 빌드. 헤더에 변수를 새로 선언하면 라이브 코딩으로는 반영이 불완전해 디테일 패널에 칸이 안 생기거나 에디터가 불안정해질 수 있습니다.

</details>

### 5. FloatSpeed를 두 배로

**Float Speed**를 `20`에서 `40`으로 바꾸면 큐브가 "더 자주" 오르내리는지, "더 높이" 오르내리는지 고르고 이유를 한두 문장으로 쓰세요.

<details>
<summary>정답</summary>

더 높이 오르내립니다. 위아래로 움직이는 폭이 두 배(약 20cm에서 약 40cm)가 되고, 한 번 왕복하는 데 걸리는 시간은 그대로입니다. 같은 시간에 더 먼 거리를 가므로 빨라 보이기는 하지만 왕복 횟수는 늘지 않습니다.

`FloatSpeed`는 `FMath::Sin` 값의 차이에 곱해지는데, 사인 값은 -1~1 사이에서 왕복 시간(약 6.28초)이 정해져 있으므로 곱한 수는 폭만 늘립니다.

</details>

---

[<< 이전 문서](./14-practice-warehouse-wrecker.md) / [다음 문서 >>](./16-reflection-containers-assert.md)

[상위 문서로 돌아가기](./README.md)
