# Chapter 17 액터와 컴포넌트

> 이 장은 Chapter 16을 마친 뒤 합니다. Chapter 15의 `Practice` 프로젝트와 `FObjectFinder`, Chapter 16의 `UPROPERTY` 지정자를 씁니다.

## 학습 목표

- 루트 컴포넌트, 씬 컴포넌트, 액터 컴포넌트의 차이를 설명할 수 있다.
- 자동 생성된 액터 클래스 코드의 각 줄이 하는 일을 설명할 수 있다.
- C++로 컴포넌트 여러 개를 만들어 계층으로 붙이고 상대 위치와 크기를 정할 수 있다.
- 객체 유형과 값 유형에 맞는 `UPROPERTY` 지정자를 고를 수 있다.
- 생성자, `BeginPlay`, `Tick`, `EndPlay`에 각각 어떤 코드를 넣어야 하는지 구분할 수 있다.

## 본문

### 17-1 액터가 하는 일

Chapter 15의 `FloatingActor` 생성자에서 `VisualMesh`를 만들고 쓰는 줄을 모두 지우면 어떻게 될까요? 빌드도 되고 레벨에 놓을 수도 있지만, 화면에는 아무것도 보이지 않고 무엇과도 부딪히지 않습니다. 액터 자체에는 "보이는 모양"이나 "부딪히는 몸"이 없기 때문입니다. 만드는 줄만 지우고 `VisualMesh->SetStaticMesh` 같은 줄을 남기면, 비어 있는 포인터를 쓰게 되어 에디터가 시작할 때 멈춥니다.

Chapter 02에서 액터를 "레벨에 놓을 수 있는 모든 물체"라고 했습니다. 액터가 게임에서 하는 일은 크게 세 가지로 나뉩니다.

| 기능 | 내용 |
|---|---|
| 시각 | 플레이어에게 어떻게 보일 것인가 |
| 물리 | 다른 액터와 어떻게 부딪히고 반응할 것인가 |
| 움직임 | 어떻게 이동할 것인가 |

액터 혼자서는 이 일을 하지 못합니다. 각 기능을 담당하는 **컴포넌트**(Component)를 붙여야 합니다. 액터는 컴포넌트를 담는 그릇이고, 실제 일은 컴포넌트가 합니다.

자동차에 빗대면 액터는 차대, 컴포넌트는 엔진·바퀴·전조등 같은 부품입니다. 부품을 바꿔 끼우면 같은 차대로 다른 차를 만들 수 있듯이, 같은 `AActor`라도 어떤 컴포넌트를 붙이느냐에 따라 상자도 되고 문도 되고 적도 됩니다. Chapter 08에서 `BP_RotatingCube`에 큐브 컴포넌트를 추가해 모양을 만든 것이 바로 이 방식이었습니다.

실제 캐릭터가 어떤 부품으로 이루어져 있는지 확인합니다.

1. Chapter 01에서 만든 1인칭 템플릿 프로젝트를 연다.
2. 콘텐츠 브라우저에서 `FirstPerson/Blueprints` 폴더의 `BP_FirstPersonCharacter`를 더블클릭한다.
3. 블루프린트 에디터 왼쪽 위 **컴포넌트** 탭을 본다.
4. 컴포넌트를 하나씩 클릭하며 오른쪽 **디테일** 패널에 어떤 칸이 나오는지 본다.

컴포넌트 탭에 아래 다섯 종류가 보이면 성공입니다. 템플릿 버전에 따라 메시나 카메라가 하나 더 있거나 이름이 조금 다를 수 있지만 구성은 같습니다.

| 컴포넌트 | 담당 | 세 가지 기능 중 |
|---|---|---|
| 캡슐 컴포넌트 | 캐릭터가 부딪히는 범위 | 물리 |
| 화살표 컴포넌트 | 캐릭터의 앞 방향을 에디터에서 표시 | (에디터 전용 표시) |
| 메시 | 캐릭터의 모형 | 시각 |
| 카메라 | 화면을 어디서 볼 것인가 | 시각 |
| 캐릭터 무브먼트 | 걷기, 점프, 낙하 같은 움직임 | 움직임 |

캐릭터라는 액터 하나가 사실은 부품 다섯 개의 묶음이라는 점이 중요합니다. Chapter 19에서 3인칭 템플릿 캐릭터를 분석할 때도 이 다섯 부품을 그대로 다시 만나게 됩니다.

### 17-2 루트 컴포넌트와 씬 컴포넌트

컴포넌트를 여러 개 붙이면 "액터의 위치"는 어느 부품의 위치일까 하는 문제가 생깁니다. 메시는 바닥에, 카메라는 머리 높이에 있는데 액터를 옮기면 둘 다 함께 움직여야 합니다. 언리얼은 이 문제를 부품을 나무 모양으로 매다는 방식으로 풉니다.

컴포넌트 탭은 나무 모양의 계층으로 되어 있습니다. 맨 위에 있는 컴포넌트를 **루트 컴포넌트**(Root Component)라고 합니다. 액터의 위치와 회전은 곧 루트 컴포넌트의 위치와 회전입니다. 빈 액터 블루프린트는 `DefaultSceneRoot`가 루트이고, 캐릭터는 캡슐 컴포넌트가 루트입니다. 그 아래에 붙은 컴포넌트는 부모를 기준으로 한 **상대 트랜스폼**(Relative Transform)을 가집니다. 부모가 움직이면 자식은 상대 위치를 유지한 채 함께 움직입니다.

컴포넌트는 트랜스폼을 가지는지에 따라 두 종류로 나뉩니다.

| 항목 | 씬 컴포넌트 (Scene Component) | 액터 컴포넌트 (Actor Component) |
|---|---|---|
| C++ 부모 클래스 | `USceneComponent` | `UActorComponent` |
| 트랜스폼 (위치·회전·크기) | 있다 | 없다 |
| 계층 | 루트 아래에 붙거나 스스로 루트가 된다 | 계층에 속하지 않는다 |
| 루트가 될 수 있는가 | 된다 | 안 된다 |
| 컴포넌트 탭 위치 | 가로줄 위쪽 나무 안 | 가로줄 아래쪽 목록 |
| C++에서 붙이는 법 | `SetupAttachment` 또는 `RootComponent =` | 만들기만 하면 된다 |
| 예 | 메시, 카메라, 캡슐, 라이트, 스프링 암 | 캐릭터 무브먼트, 체력·인벤토리 같은 직접 만든 기능 |

씬 컴포넌트는 위치가 있어서 화면 어딘가에 놓이는 부품입니다. 액터 컴포넌트는 위치 없이 기능만 제공하는 부품입니다. 캐릭터 무브먼트는 "어떻게 걷고 떨어지는가"를 계산할 뿐 자기 자리가 따로 필요 없으므로 액터 컴포넌트입니다.

![1 가로줄 위 씬 컴포넌트 나무(캡슐·화살표·메시·카메라), 2 가로줄, 3 가로줄 아래 액터 컴포넌트 캐릭터 무브먼트](./img/17-components-tab-scene-vs-actor.png)

캐릭터 블루프린트의 컴포넌트 탭을 다시 보면 캡슐·화살표·메시·카메라는 가로줄 위쪽 나무 안에, 캐릭터 무브먼트는 가로줄 아래쪽에 따로 놓여 있습니다.

사실 `USceneComponent`는 `UActorComponent`를 상속받은 클래스입니다. 그래서 모든 씬 컴포넌트는 액터 컴포넌트이기도 하고, 여기에 트랜스폼과 계층 기능을 더 얹은 것입니다. 메시를 그리는 `UStaticMeshComponent`는 여기서 한 단계 더 내려갑니다.

| 클래스 | 부모 | 더한 기능 |
|---|---|---|
| `UActorComponent` | `UObject` | 액터에 붙어 기능을 제공, `TickComponent` |
| `USceneComponent` | `UActorComponent` | 트랜스폼, 부모·자식 계층 |
| `UPrimitiveComponent` | `USceneComponent` | 화면에 그리기, 충돌 |
| `UStaticMeshComponent` | `UPrimitiveComponent` | 스태틱 메시 애셋 지정 |

화면에 보이거나 부딪히는 컴포넌트는 모두 `UPrimitiveComponent`의 자식입니다. 충돌은 Chapter 23에서 이 클래스를 중심으로 다시 다룹니다.

### 17-3 액터 클래스 코드 해부

Chapter 15에서는 엔진이 자동으로 만들어 준 코드를 뜻을 모른 채 그대로 썼습니다. 그 상태로는 빌드 오류가 났을 때 어느 줄이 문제인지, 어느 줄은 지워도 되는지 판단할 수 없습니다. 새 액터 클래스 `MyActor`를 만들고 헤더와 소스를 한 줄씩 읽습니다. 이 클래스는 Chapter 18에서도 계속 씁니다.

1. `Practice` 프로젝트를 연다.
2. 에디터 메뉴 바에서 **툴 → 새로운 C++ 클래스**를 누른다.
3. 부모 클래스로 **액터**를 고르고 **다음**을 누른다.
4. 이름을 `MyActor`로 짓고 **클래스 생성**을 누른다.
5. Visual Studio에 파일이 바뀌었다는 창이 뜨면 **모두 다시 로드**를 누른다.

`Source/Practice` 폴더에 `MyActor.h`와 `MyActor.cpp`가 생기면 성공입니다. 아래는 자동으로 붙는 영문 주석을 빼고 옮긴 헤더입니다.

```cpp
// MyActor.h
#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "MyActor.generated.h"

UCLASS()
class PRACTICE_API AMyActor : public AActor
{
	GENERATED_BODY()

public:
	AMyActor();

protected:
	virtual void BeginPlay() override;

public:
	virtual void Tick(float DeltaTime) override;
};
```

#### 코드 해석

- `#pragma once`는 같은 헤더가 한 파일에 두 번 포함되지 않게 막습니다. 빼면 여러 파일이 이 헤더를 포함할 때 "클래스가 두 번 정의되었다"는 오류가 날 수 있습니다.
- `CoreMinimal.h`는 언리얼 코드에 꼭 필요한 최소한의 타입을 모아 둔 헤더입니다. `FVector`, `FString`, `TArray` 같은 기본 타입이 여기에 들어 있습니다. 그 밖의 기능은 필요한 헤더를 따로 `#include`해야 합니다.
- `GameFramework/Actor.h`는 부모 클래스 `AActor`가 선언된 헤더입니다. 상속받으려면 부모의 선언을 알아야 하므로 포함합니다.
- `MyActor.generated.h`는 Chapter 16의 리플렉션을 위해 엔진이 자동으로 만드는 헤더입니다. 반드시 `#include` 중 맨 마지막에 와야 합니다. 이 줄 아래에 다른 `#include`를 넣으면 빌드할 때 "generated.h는 마지막에 포함해야 한다"는 오류가 납니다.
- `UCLASS()`는 이 클래스를 리플렉션 시스템에 등록합니다. 이 줄이 없으면 에디터의 C++ 클래스 목록에 나타나지 않고, 레벨에 끌어다 놓을 수도 없습니다.
- `PRACTICE_API`는 프로젝트 이름을 대문자로 쓴 뒤 `_API`를 붙인 매크로입니다. 이 클래스를 다른 모듈에서도 쓸 수 있게 공개한다는 표시입니다. 프로젝트 이름이 다르면 이 부분도 달라지므로, 새로 만든 헤더에 이미 적혀 있는 것을 그대로 둡니다.
- `: public AActor`는 `AActor`를 상속받는다는 뜻입니다. 이름 앞의 `A`는 Chapter 16의 접두사 규칙대로 액터라는 표시입니다.
- `GENERATED_BODY()`는 `generated.h`가 만든 코드를 클래스 안에 끼워 넣는 자리입니다. 클래스 본문의 첫 줄에 둡니다.
- `AMyActor()`는 생성자, `BeginPlay`와 `Tick`은 부모 `AActor`에 이미 있는 함수를 고쳐 쓰는 **재정의**(override)입니다. `virtual`과 `override`는 "부모의 같은 이름 함수 대신 이것을 불러 달라"는 표시이고, 함수 이름을 잘못 적으면 `override` 덕분에 컴파일러가 오류로 알려 줍니다.
- `BeginPlay`가 `protected`인 것은 엔진만 이 함수를 부르게 하려는 뜻입니다. 다른 클래스에서 `BeginPlay`를 직접 부르면 시작 처리가 두 번 일어날 수 있습니다.

여기서 **모듈**(Module)은 코드를 묶어 빌드하는 단위입니다. 프로젝트를 만들면 프로젝트 이름과 같은 모듈 하나가 기본으로 생기고, 우리가 만드는 클래스는 모두 그 안에 들어갑니다.

소스 파일 `MyActor.cpp`도 같은 방식으로 읽습니다.

```cpp
// MyActor.cpp
#include "MyActor.h"

AMyActor::AMyActor()
{
	PrimaryActorTick.bCanEverTick = true;
}

void AMyActor::BeginPlay()
{
	Super::BeginPlay();
}

void AMyActor::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);
}
```

#### 코드 해석

- `#include "MyActor.h"`는 자기 헤더를 가장 먼저 포함합니다. 클래스 선언을 알아야 함수 몸통을 쓸 수 있기 때문입니다.
- `PrimaryActorTick.bCanEverTick = true`는 이 액터가 `Tick`을 받을 수 있게 합니다. `false`로 바꾸면 `Tick` 함수를 아무리 채워도 불리지 않습니다.
- `Super::BeginPlay()`와 `Super::Tick(DeltaTime)`은 부모 `AActor`의 같은 함수를 먼저 부릅니다. `Super`는 언리얼이 만들어 주는 "부모 클래스"의 별명입니다. 이 줄을 지우면 부모가 해야 할 시작 처리가 빠져서, 블루프린트 자식의 `BeginPlay` 이벤트가 실행되지 않는 식의 찾기 어려운 버그가 생깁니다. 재정의한 함수에서는 항상 첫 줄에 `Super::`를 부릅니다.

### 17-4 컴포넌트 두 개 붙이기

블루프린트에서는 컴포넌트 탭의 **추가** 버튼을 누르고, 끌어다 놓아 부모·자식을 정했습니다. C++에서는 같은 일을 생성자의 코드 몇 줄로 합니다. 코드로 만든 계층은 이 클래스를 레벨에 몇 개를 놓든, 블루프린트 자식을 몇 개 만들든 항상 똑같이 만들어진다는 장점이 있습니다.

`MyActor`에 스태틱 메시 컴포넌트 두 개를 붙여 계층을 직접 만듭니다. 먼저 헤더의 클래스 안, 맨 아래 `public:` 아래에 포인터를 선언합니다.

```cpp
// MyActor.h
public:
	UPROPERTY(VisibleAnywhere)
	UStaticMeshComponent* Mesh1;

	UPROPERTY(VisibleAnywhere)
	UStaticMeshComponent* Mesh2;
```

#### 코드 해석

- 선언만 했을 뿐 아직 컴포넌트는 없습니다. 포인터는 "컴포넌트가 생기면 그 주소를 적어 둘 칸"입니다. 실제로 만드는 일은 생성자에서 합니다.
- `UPROPERTY(VisibleAnywhere)`는 Chapter 16에서 본 대로 디테일 패널에서 볼 수 있게 합니다. 컴포넌트 포인터에는 항상 `UPROPERTY`를 붙입니다. 이유는 아래 실험과 17-5에서 확인합니다.
- 엔진 소스나 최신 템플릿에서는 같은 자리에 `TObjectPtr<UStaticMeshComponent> Mesh1;`이라고 쓴 코드를 자주 봅니다. 에디터에서 추적 기능이 더해진 포인터일 뿐 쓰는 법은 같으므로, 이 과정에서는 Chapter 15와 같은 `*` 포인터로 씁니다.

다음으로 생성자에서 만들고 붙입니다. `Mesh2`의 함수를 부르려면 `UStaticMeshComponent`의 선언이 필요하므로 파일 위쪽에 헤더도 하나 포함합니다.

```cpp
// MyActor.cpp
#include "MyActor.h"
#include "Components/StaticMeshComponent.h"

AMyActor::AMyActor()
{
	PrimaryActorTick.bCanEverTick = true;

	Mesh1 = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh1"));
	Mesh2 = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh2"));

	RootComponent = Mesh1;
	Mesh2->SetupAttachment(Mesh1);

	Mesh2->SetRelativeLocation(FVector(0.0f, 0.0f, 100.0f));
}
```

#### 코드 해석

- `#include "Components/StaticMeshComponent.h"`는 `SetupAttachment`, `SetRelativeLocation` 같은 함수가 선언된 헤더입니다. 빌드할 때 "정의되지 않은 형식" 또는 "불완전한 형식" 오류가 나면 이 줄이 빠진 것입니다. 헤더(`.h`)가 아니라 소스(`.cpp`)에 넣어서, `MyActor.h`를 포함하는 다른 파일까지 무거워지지 않게 합니다.
- `CreateDefaultSubobject`는 Chapter 15에서 본 대로 컴포넌트를 만드는 함수입니다. 괄호 안 `TEXT("Mesh1")`은 컴포넌트 탭에 보일 이름이며, 같은 액터 안에서 겹치면 에디터가 시작할 때 멈출 수 있습니다. 복사해 붙여 넣은 뒤 이름 고치는 것을 잊는 실수가 가장 흔합니다.
- `RootComponent = Mesh1`은 `Mesh1`을 이 액터의 루트 컴포넌트로 정합니다. 이제 액터의 위치가 곧 `Mesh1`의 위치입니다. Chapter 15의 `RootComponent = VisualMesh`와 같은 줄입니다. 루트는 하나뿐이므로, 컴포넌트가 둘 이상이면 나머지는 다음 줄의 `SetupAttachment`로 루트 아래에 붙입니다.
- `Mesh2->SetupAttachment(Mesh1)`은 `Mesh2`를 `Mesh1` 아래에 붙입니다. 생성자 안에서는 `SetupAttachment`를 씁니다. 게임 실행 중에 붙일 때는 다른 함수(`AttachToComponent`)를 쓰는데, 생성자에서 그 함수를 쓰면 경고가 나거나 붙지 않습니다.
- `SetRelativeLocation`은 부모를 기준으로 한 위치입니다. `Mesh2`는 `Mesh1`보다 `100`만큼 위에 놓입니다. 언리얼의 거리 단위는 센티미터라서 1미터 위입니다. Z가 위쪽이라는 점도 기억해 둡니다.

빌드를 확인합니다. 헤더에 변수를 새로 선언했으므로 Chapter 15의 표대로 에디터를 끄고 빌드하는 방법을 씁니다.

1. 언리얼 에디터를 닫는다.
2. Visual Studio에서 `Ctrl + Shift + B`로 빌드하고, 출력 창에 실패가 0개인지 본다.
3. `F5`로 에디터를 다시 실행한다.
4. 콘텐츠 브라우저의 `C++ 클래스/Practice` 폴더에서 `MyActor`를 레벨로 끌어다 놓는다.
5. 아웃라이너에서 `MyActor`를 선택하고 디테일 패널 위쪽의 컴포넌트 목록을 본다.
6. `Mesh1`을 선택하고 **스태틱 메시** 칸에서 `Sphere`를 고른다. 목록 위 검색 칸에 `Sphere`를 치면 빨리 찾을 수 있다. 엔진의 기본 도형(`엔진/콘텐츠/BasicShapes` 폴더)이다. `Mesh2`에는 `Cube`를 고른다.

디테일 패널에 `Mesh1` 아래로 `Mesh2`가 들여쓰기되어 달려 있고, 뷰포트에서 구 위로 1미터 떨어진 곳에 큐브가 보이면 성공입니다. 레벨에서 액터를 옮기면 두 모양이 함께 움직입니다.

![1 디테일 패널의 Mesh1 아래 들여쓰기된 Mesh2, 2 Mesh1의 스태틱 메시 칸에 고른 Sphere, 3 뷰포트의 구와 그 위 큐브](./img/17-myactor-two-meshes.png)

`UPROPERTY`가 하는 일도 실험해 봅니다. `Mesh2` 위의 `UPROPERTY(VisibleAnywhere)` 줄만 지우고 다시 빌드한 뒤 디테일 패널에서 `Mesh2`를 선택하면 내용이 비어 보입니다. 컴포넌트는 그대로 만들어졌지만, 리플렉션에 등록되지 않은 변수라 에디터가 그 안을 보여 줄 방법이 없기 때문입니다. 확인한 뒤 다시 붙입니다.

### 17-5 객체 유형과 값 유형

17-4에서 이상한 점이 하나 있었습니다. `Mesh1`, `Mesh2`에는 "볼 수만 있다"는 `VisibleAnywhere`를 붙였는데, 디테일 패널에서 스태틱 메시를 자유롭게 바꿀 수 있었습니다. 이 수수께끼를 풀려면 `UPROPERTY`로 등록하는 변수가 두 종류라는 것을 알아야 합니다.

| 항목 | 객체 유형 (Object Type) | 값 유형 (Value Type) |
|---|---|---|
| 무엇인가 | 언리얼 객체를 가리키는 포인터 | 숫자, 문자열, 구조체 같은 데이터 자체 |
| 예 | `UStaticMeshComponent*`, `UStaticMesh*`, `AActor*` | `int32`, `float`, `bool`, `FString`, `FVector` |
| 변수에 들어 있는 것 | 객체가 있는 곳의 주소 | 값 그 자체 |
| 접두사 (Chapter 16) | `U`, `A` | `F` 또는 기본 타입 |
| `VisibleAnywhere`가 막는 것 | 어느 객체를 가리키는지 바꾸기 | 값 바꾸기 |

값 유형 변수를 두 개 추가해 지정자의 차이를 확인합니다. `MyActor.h`의 `Mesh2` 선언 아래에 넣습니다.

```cpp
// MyActor.h
UPROPERTY(VisibleAnywhere)
int32 Level = 1;

UPROPERTY(EditAnywhere)
float Power = 10.0f;
```

#### 코드 해석

- `int32`는 언리얼이 쓰는 32비트 정수 타입입니다. 그냥 `int`는 컴퓨터마다 크기가 다를 수 있어서, 언리얼 코드에서는 크기가 정해진 `int32`를 씁니다.
- `= 1`, `= 10.0f`처럼 선언하는 자리에서 처음 값을 줄 수 있습니다. 생성자 안에서 `Level = 1;`로 써도 결과는 같습니다.
- `Level`은 `VisibleAnywhere`라서 디테일 패널에 회색으로 보이기만 하고, `Power`는 `EditAnywhere`라서 숫자를 고칠 수 있습니다.

빌드하고 레벨의 `MyActor`를 선택했을 때 디테일 패널에서 `Level`은 회색이라 고칠 수 없고, `Power` 칸에는 다른 숫자를 넣을 수 있으면 성공입니다. 두 칸이 보이지 않으면 라이브 코딩으로 빌드했을 가능성이 큽니다. 헤더에 변수를 새로 넣었으므로 에디터를 끄고 다시 빌드합니다.

이제 수수께끼를 풉니다. 컴포넌트 포인터에 붙은 `VisibleAnywhere`는 "이 포인터가 어떤 컴포넌트를 가리키는지"를 못 바꾸게 할 뿐입니다. 그 컴포넌트가 가진 프로퍼티는 컴포넌트의 것이라 따로 편집됩니다. 스태틱 메시를 고르는 칸은 `AMyActor`의 변수가 아니라 `UStaticMeshComponent` 안에 `EditAnywhere`로 선언된 변수입니다. 집 주소가 적힌 쪽지를 못 고치게 했다고 해서, 그 집 안의 가구까지 못 옮기는 것은 아닌 것과 같습니다.

반대로 컴포넌트 포인터에 `EditAnywhere`를 붙이면 쪽지 자체를 고칠 수 있게 됩니다. 디테일 패널에서 포인터를 비우거나 다른 객체로 바꿀 수 있게 되어, 생성자에서 만든 컴포넌트와 연결이 끊어질 수 있습니다. 의도하지 않은 일이므로 다음 규칙을 따릅니다.

| 변수 | 지정자 | 이유 |
|---|---|---|
| 컴포넌트 포인터 | `VisibleAnywhere` | 컴포넌트 자체는 고정하고 안쪽 설정만 편집하게 한다 |
| 레벨에 놓은 것마다 다르게 조절할 값 | `EditAnywhere` | 문 A는 빠르게, 문 B는 느리게처럼 인스턴스마다 바꾼다 |
| 클래스 전체에 한 번만 정할 값 | `EditDefaultsOnly` | 블루프린트 자식에서만 정하고 레벨에서는 못 바꾼다 |
| 에셋을 가리키는 포인터 (`UStaticMesh*` 등) | `EditAnywhere` 또는 `EditDefaultsOnly` | 컴포넌트와 달리 고르는 것 자체가 목적이다 |

### 17-6 생성자에서 에셋 지정

17-4에서는 레벨에 놓을 때마다 스태틱 메시를 손으로 골라야 했습니다. `MyActor`를 열 개 놓으면 스무 번 골라야 합니다. Chapter 15에서 쓴 `FObjectFinder`로 생성자에서 기본 모형을 정해 두면, 놓자마자 모양이 갖춰집니다.

```cpp
// MyActor.cpp 맨 위 #include 아래에 추가
#include "UObject/ConstructorHelpers.h"

// MyActor.cpp 생성자 끝에 추가
static ConstructorHelpers::FObjectFinder<UStaticMesh> SphereAsset(
	TEXT("/Engine/BasicShapes/Sphere.Sphere"));

if (SphereAsset.Succeeded())
{
	Mesh1->SetStaticMesh(SphereAsset.Object);
	Mesh2->SetStaticMesh(SphereAsset.Object);
}
```

#### 코드 해석

- `UObject/ConstructorHelpers.h`는 `ConstructorHelpers`가 선언된 헤더입니다. 빠졌을 때 "`ConstructorHelpers`: 선언되지 않은 식별자" 오류가 나면 이 줄을 넣습니다.
- `FObjectFinder<UStaticMesh>`의 꺾쇠 안은 찾을 에셋의 타입입니다. 스태틱 메시 에셋은 `UStaticMesh`, 그것을 보여 주는 부품은 `UStaticMeshComponent`로 서로 다른 클래스입니다. 꺾쇠에 컴포넌트 타입을 넣으면 찾기에 실패합니다.
- `static`은 이 찾기를 처음 한 번만 하게 합니다. 생성자는 생각보다 자주 불리므로(17-7), 매번 디스크에서 에셋을 찾지 않게 하는 장치입니다.
- 경로는 Chapter 15에서 배운 대로 콘텐츠 브라우저에서 에셋을 우클릭하고 **레퍼런스 복사**로 얻은 글자의 작은따옴표 안쪽입니다. `/Engine/`으로 시작하는 경로는 엔진이 가진 콘텐츠이고, `/Game/`은 프로젝트의 `콘텐츠` 폴더입니다. 기본 도형은 엔진 쪽의 `BasicShapes` 폴더에 있고, `Sphere`는 지름 100센티미터에 피벗이 중심에 있는 구입니다. 한 글자라도 틀리면 `Succeeded()`가 거짓이 되어 모양이 비고, 출력 로그에 경로를 찾지 못했다는 경고가 남습니다.
- 같은 에셋 하나를 두 컴포넌트가 함께 씁니다. 에셋은 "설계도"라서 여러 컴포넌트가 나눠 써도 복사되지 않습니다.

빌드한 뒤 레벨에 `MyActor`를 새로 놓았을 때 두 컴포넌트 모두 스태틱 메시 칸에 `Sphere`가 들어 있으면 성공입니다. 이미 레벨에 놓여 있던 `MyActor`는 17-4에서 손으로 고른 값이 그대로 남아 있을 수 있습니다. 디테일 패널에서 바꾼 값이 클래스 기본값보다 우선하기 때문입니다. 지우고 새로 놓아 확인합니다.

`FObjectFinder`는 편리하지만 에셋 경로가 코드에 박힌다는 단점이 있습니다. 에셋을 다른 폴더로 옮기거나 이름을 바꾸면 찾지 못하고, 경로를 고치려면 다시 빌드해야 합니다. 그래서 실제 프로젝트에서는 아래처럼 나누는 방식을 더 많이 씁니다.

| 방법 | 에셋을 정하는 곳 | 장점 | 단점 |
|---|---|---|---|
| `FObjectFinder` | C++ 생성자 | 블루프린트 없이 바로 모양이 나온다 | 경로가 코드에 박힌다. 옮기면 깨진다 |
| 블루프린트 자식 클래스 | 블루프린트 에디터의 디테일 패널 | 에셋을 옮겨도 엔진이 참조를 따라 고쳐 준다. 빌드 없이 바꾼다 | 블루프린트 에셋을 하나 더 만들어야 한다 |

블루프린트 자식 방식은 아래처럼 합니다. Chapter 15에서 `BP_FloatingActor`를 만든 것과 같은 순서입니다.

1. 콘텐츠 브라우저의 `C++ 클래스/Practice` 폴더에서 `MyActor`를 우클릭한다.
2. **MyActor 기반 블루프린트 클래스 생성**을 누르고 이름을 `BP_MyActor`로 짓는다.
3. `BP_MyActor`를 열고 컴포넌트 탭에서 `Mesh2`를 선택한다.
4. 디테일 패널의 **스태틱 메시** 칸에서 `Cube`를 고르고 **컴파일**, **저장**을 누른다.

레벨에 `BP_MyActor`를 놓았을 때 `Mesh1`은 C++에서 정한 구, `Mesh2`는 블루프린트에서 고른 큐브로 나오면 성공입니다. C++ 기본값 위에 블루프린트 값이 덮어쓰인 것입니다.

### 17-7 액터의 생애

지금까지 코드를 생성자, `BeginPlay`, `Tick` 세 곳에 나눠 넣었습니다. 그런데 "이 코드는 어디에 넣어야 하나"를 잘못 고르면 빌드는 잘 되는데 값이 이상하게 나오는 버그가 생깁니다. 액터는 만들어져서 사라질 때까지 정해진 순서로 함수가 불리므로, 그 순서를 알아 두면 자리를 바로 고를 수 있습니다.

| 순서 | 시점 | 함수 | 넣을 코드 | 넣으면 안 되는 코드 |
|---|---|---|---|---|
| 1 | 클래스 기본값 준비 | 생성자 | 컴포넌트 생성, 계층 연결, 기본값 설정 | 다른 액터 찾기, 위치 읽기, 게임 규칙 |
| 2 | 컴포넌트 준비 완료 | `PostInitializeComponents` | 컴포넌트끼리 연결하는 초기화 | 다른 액터에 의존하는 일 |
| 3 | 게임 시작 | `BeginPlay` | 시작 위치 기억, 다른 액터 찾기, 타이머 시작 | 컴포넌트 새로 만들기(`CreateDefaultSubobject`) |
| 4 | 매 프레임 | `Tick` | 이동, 회전처럼 계속 갱신할 일 | 무거운 검색, 매번 같은 결과가 나오는 계산 |
| 5 | 사라질 때 | `EndPlay` | 타이머 정리, 저장 | 새 액터 만들기 |

생성자에서 특히 조심해야 하는 이유는 생성자가 "게임이 시작될 때"만 불리는 함수가 아니기 때문입니다. 에디터가 켜질 때 클래스의 기본값을 담은 **클래스 기본 객체**(Class Default Object, CDO)를 만들려고 한 번, 레벨에 끌어다 놓을 때 또 한 번, 블루프린트 자식을 컴파일할 때도 불립니다. 이때는 아직 게임 월드가 돌아가고 있지 않습니다.

아래는 자주 하는 실수입니다.

```cpp
// MyActor.cpp — 잘못된 예
AMyActor::AMyActor()
{
	PrimaryActorTick.bCanEverTick = true;
	// ...컴포넌트 생성 생략...

	StartLocation = GetActorLocation();
}
```

#### 코드 해석

- `StartLocation`은 레벨에 놓인 처음 위치를 기억하려고 헤더에 `FVector StartLocation;`으로 선언했다고 가정한 변수입니다.
- 생성자가 불리는 순간에는 액터가 아직 레벨의 어느 자리에도 놓이지 않았습니다. 그래서 `GetActorLocation()`은 레벨에서 어디에 놓든 항상 `(0, 0, 0)`을 돌려줍니다.
- 빌드 오류도 경고도 없어서 찾기 어렵습니다. "처음 위치로 돌아가기" 같은 기능을 만들었는데 모든 액터가 월드 원점으로 날아간다면 이 실수를 의심합니다.

같은 일을 `BeginPlay`로 옮기면 바르게 동작합니다.

```cpp
// MyActor.cpp — 바른 예
void AMyActor::BeginPlay()
{
	Super::BeginPlay();

	StartLocation = GetActorLocation();
}

void AMyActor::EndPlay(const EEndPlayReason::Type EndPlayReason)
{
	Super::EndPlay(EndPlayReason);
}
```

#### 코드 해석

- `BeginPlay`는 액터가 월드에 놓이고 모든 컴포넌트가 준비된 뒤 플레이가 시작될 때 한 번 불립니다. 이 시점의 `GetActorLocation()`은 레벨에 놓은 실제 위치입니다.
- `Super::BeginPlay()`를 먼저 부르는 이유는 17-3에서 본 것과 같습니다.
- `EndPlay`를 재정의하려면 헤더에도 `virtual void EndPlay(const EEndPlayReason::Type EndPlayReason) override;`를 선언해야 합니다. `EndPlayReason`에는 액터가 파괴되었는지, 레벨이 바뀌었는지, 플레이가 끝났는지 같은 이유가 들어옵니다.
- 지금은 정리할 것이 없어서 `Super::EndPlay`만 부릅니다. 타이머와 소리 같은 정리할 대상은 뒤의 장에서 생깁니다.

`Tick`은 매 프레임 불리므로 액터 수만큼 비용이 듭니다. Chapter 08의 **이벤트 틱**에 단 노드도 마찬가지입니다. 매 프레임 할 일이 없는 액터는 생성자에서 `PrimaryActorTick.bCanEverTick = false;`로 꺼 둡니다. Chapter 18에서 배우는 로그를 각 함수에 하나씩 찍어 보면, 위 표의 순서대로 출력되는 것을 눈으로 확인할 수 있습니다.

### 17-8 액터 컴포넌트 직접 만들기

`FloatingActor`도 회전하고, 눈사람도 회전하고, 나중에 만들 아이템도 회전해야 한다면 액터마다 `Tick`에 같은 회전 코드를 복사해 넣어야 합니다. 회전 속도를 고치는 방법을 바꾸고 싶으면 그 복사본을 모두 찾아 고쳐야 합니다. 이럴 때 회전 기능만 따로 떼어 **액터 컴포넌트**로 만들어 두면, 어느 액터에든 부품처럼 붙이기만 하면 됩니다. 캐릭터 무브먼트가 "움직임" 기능을 떼어 낸 액터 컴포넌트인 것과 같은 생각입니다.

1. 에디터 메뉴 바에서 **툴 → 새로운 C++ 클래스**를 누른다.
2. 부모 클래스로 **액터 컴포넌트**를 고르고 **다음**을 누른다. 위치가 필요 없으므로 씬 컴포넌트가 아니라 액터 컴포넌트를 고른다.
3. 이름을 `SpinComponent`로 짓고 **클래스 생성**을 누른다.
4. Visual Studio에서 **모두 다시 로드**를 누른다.

`SpinComponent.h`를 아래처럼 고칩니다. 자동으로 생긴 `BeginPlay` 선언은 쓰지 않으므로 지웠고, `.cpp`의 `BeginPlay` 몸통도 함께 지웁니다.

```cpp
// SpinComponent.h
#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "SpinComponent.generated.h"

UCLASS(ClassGroup = (Custom), meta = (BlueprintSpawnableComponent))
class PRACTICE_API USpinComponent : public UActorComponent
{
	GENERATED_BODY()

public:
	USpinComponent();

	virtual void TickComponent(float DeltaTime, ELevelTick TickType,
		FActorComponentTickFunction* ThisTickFunction) override;

	UPROPERTY(EditAnywhere, Category = "Spin")
	float SpinSpeed = 90.0f;
};
```

#### 코드 해석

- 부모가 `UActorComponent`이므로 이름 앞에 `U`가 붙어 `USpinComponent`가 됩니다. 액터가 아니라서 `A`가 아닙니다.
- `meta = (BlueprintSpawnableComponent)`는 블루프린트 컴포넌트 탭의 **추가** 목록에 이 컴포넌트가 나오게 합니다. 지우면 C++에서는 쓸 수 있지만 블루프린트에서는 고를 수 없습니다. `ClassGroup = (Custom)`은 그 목록에서 묶일 분류입니다.
- `TickComponent`는 컴포넌트판 `Tick`입니다. 액터의 `Tick(float DeltaTime)`과 달리 매개변수가 세 개인데, 지금 쓸 것은 `DeltaTime` 하나입니다. 매개변수를 하나라도 다르게 적으면 `override` 때문에 컴파일 오류가 나므로 자동 생성된 줄을 그대로 둡니다.
- `SpinSpeed`는 1초에 몇 도 돌지를 정하는 값입니다. 컴포넌트에 둔 `EditAnywhere` 변수는 이 컴포넌트를 붙인 액터의 디테일 패널에서 컴포넌트를 선택하면 나타납니다.

```cpp
// SpinComponent.cpp
#include "SpinComponent.h"

USpinComponent::USpinComponent()
{
	PrimaryComponentTick.bCanEverTick = true;
}

void USpinComponent::TickComponent(float DeltaTime, ELevelTick TickType,
	FActorComponentTickFunction* ThisTickFunction)
{
	Super::TickComponent(DeltaTime, TickType, ThisTickFunction);

	AActor* MyOwner = GetOwner();
	if (MyOwner)
	{
		MyOwner->AddActorLocalRotation(FRotator(0.0f, SpinSpeed * DeltaTime, 0.0f));
	}
}
```

#### 코드 해석

- `PrimaryComponentTick.bCanEverTick = true`는 액터의 `PrimaryActorTick`과 같은 역할입니다. 자동 생성된 코드에 이미 들어 있는 줄이며, `false`로 바꾸면 `TickComponent`가 불리지 않아 아무것도 돌지 않습니다.
- `GetOwner()`는 이 컴포넌트가 붙어 있는 액터를 돌려줍니다. 액터 컴포넌트에는 자기 위치가 없으므로, 돌리고 싶은 것은 주인 액터입니다.
- `if (MyOwner)`는 주인이 없을 때 빈 포인터를 쓰다 에디터가 멈추는 일을 막습니다. Chapter 16의 어서트와 달리, 없을 수도 있는 상황을 조용히 넘기는 방법입니다.
- `FRotator`의 괄호 순서는 피치(Pitch), 요(Yaw), 롤(Roll)입니다. 가운데 요에 값을 넣어야 위에서 봤을 때 제자리에서 돕니다. 첫 칸에 넣으면 앞뒤로 구르는 회전이 됩니다.
- `SpinSpeed * DeltaTime`은 Chapter 08에서 배운 대로 컴퓨터 성능과 관계없이 1초에 `SpinSpeed`도씩 돌게 합니다.

만든 컴포넌트를 블루프린트에 붙여 봅니다.

1. 에디터를 끄고 Visual Studio에서 빌드한 뒤 `F5`로 다시 실행한다.
2. 17-6에서 만든 `BP_MyActor`를 연다.
3. 컴포넌트 탭의 **추가**를 누르고 검색 칸에 `Spin`을 입력해 나온 항목을 고른다.
4. 컴포넌트 탭의 가로줄 아래쪽에 새 컴포넌트가 생겼는지 본다.
5. **컴파일**, **저장**을 누르고 레벨에 `BP_MyActor`를 놓은 뒤 플레이한다.

새 컴포넌트가 `Mesh1` 나무 안이 아니라 가로줄 아래에 따로 놓이고, 플레이하면 액터 전체가 제자리에서 돌면 성공입니다. 디테일 패널의 **Spin Speed** 칸을 `360`으로 바꾸면 1초에 한 바퀴 돕니다. `FloatingActor`나 다른 어떤 액터에 붙여도 같은 코드로 돕니다.

C++에서 붙일 때도 방법은 같지만, 씬 컴포넌트와 달리 `SetupAttachment`를 부르지 않습니다.

| 할 일 | 씬 컴포넌트 (`Mesh1`) | 액터 컴포넌트 (`SpinComponent`) |
|---|---|---|
| 헤더 선언 | `UStaticMeshComponent* Mesh1;` | `USpinComponent* Spin;` |
| 생성자에서 만들기 | `CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh1"))` | `CreateDefaultSubobject<USpinComponent>(TEXT("Spin"))` |
| 붙이기 | `RootComponent =` 또는 `SetupAttachment(...)` | 필요 없다. 만들기만 하면 액터에 속한다 |
| 위치 정하기 | `SetRelativeLocation(...)` | 할 수 없다. 위치가 없다 |

### 17-9 따라하기 — 눈사람 액터

장 전체를 처음부터 다시 하며 `MyActor`를 회전하는 눈사람으로 만듭니다.

1. `Practice` 프로젝트에서 **툴 → 새로운 C++ 클래스**를 누르고 부모를 **액터**, 이름을 `MyActor`로 해서 만든다. 이미 만들었으면 그대로 쓴다.
2. `MyActor.h`의 각 줄을 17-3의 코드 해석과 대조해 읽는다. `generated.h`가 마지막 `#include`인지, `GENERATED_BODY()`가 클래스 첫 줄인지 확인한다.
3. 헤더 맨 아래 `public:` 아래에 아래 선언을 넣는다. 17-4에서 `Mesh1`, `Mesh2`를 이미 선언했으면 같은 변수를 두 번 선언하면 빌드 오류가 나므로 `SpinSpeed` 줄만 더한다.
4. `MyActor.cpp` 위쪽에 `#include "Components/StaticMeshComponent.h"`와 `#include "UObject/ConstructorHelpers.h"`를 넣는다.
5. 생성자와 `Tick`을 아래 코드로 바꾼다.
6. 에디터를 끄고 `Ctrl + Shift + B`로 빌드한 뒤 `F5`로 에디터를 실행한다.
7. `C++ 클래스/Practice`의 `MyActor`를 레벨에 끌어다 놓는다. 17-4나 17-6에서 놓았던 것은 지우고 새로 놓는다.
8. 디테일 패널에서 `Mesh1` 아래에 `Mesh2`가 달려 있는지, 둘 다 구인지 확인한다.
9. 이동 도구로 액터를 옮겨 `Mesh2`가 따라오는지 확인한다.
10. 플레이해서 눈사람이 제자리에서 도는지 확인하고, 디테일 패널의 **My Actor** 묶음에 있는 **Spin Speed** 칸을 바꿔 속도가 달라지는지 본다. 디테일 패널 위쪽 검색 칸에 `Spin`을 치면 바로 보인다.

```cpp
// MyActor.h — public: 아래
UPROPERTY(VisibleAnywhere)
UStaticMeshComponent* Mesh1;

UPROPERTY(VisibleAnywhere)
UStaticMeshComponent* Mesh2;

UPROPERTY(EditAnywhere)
float SpinSpeed = 45.0f;
```

```cpp
// MyActor.cpp
AMyActor::AMyActor()
{
	PrimaryActorTick.bCanEverTick = true;

	Mesh1 = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh1"));
	Mesh2 = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh2"));

	RootComponent = Mesh1;
	Mesh2->SetupAttachment(Mesh1);

	Mesh2->SetRelativeLocation(FVector(0.0f, 0.0f, 80.0f));
	Mesh2->SetRelativeScale3D(FVector(0.6f, 0.6f, 0.6f));

	static ConstructorHelpers::FObjectFinder<UStaticMesh> SphereAsset(
		TEXT("/Engine/BasicShapes/Sphere.Sphere"));

	if (SphereAsset.Succeeded())
	{
		Mesh1->SetStaticMesh(SphereAsset.Object);
		Mesh2->SetStaticMesh(SphereAsset.Object);
	}
}

void AMyActor::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);

	AddActorLocalRotation(FRotator(0.0f, SpinSpeed * DeltaTime, 0.0f));
}
```

#### 코드 해석

- `SpinSpeed`는 레벨에 놓은 눈사람마다 다르게 돌릴 수 있게 `EditAnywhere`로 둡니다. 컴포넌트 포인터 두 개는 17-5의 규칙대로 `VisibleAnywhere`입니다.
- `SetRelativeLocation(FVector(0.0f, 0.0f, 80.0f))`는 머리를 몸통보다 80센티미터 위에 둡니다. 구의 지름이 100이므로 머리와 몸통이 조금 겹쳐 붙어 보입니다.
- `SetRelativeScale3D`는 부모를 기준으로 한 크기입니다. `0.6`이면 몸통의 60퍼센트 크기입니다. 세 값을 다르게 주면 납작하거나 길쭉한 구가 됩니다.
- 위치와 크기를 `Mesh1`이 아니라 `Mesh2`에 주는 이유는 `Mesh1`이 루트이기 때문입니다. 루트의 위치는 곧 레벨에 놓은 액터의 위치이므로 생성자에서 정하지 않습니다.
- `AddActorLocalRotation`은 지금 회전에 값을 더하는 함수입니다. Chapter 15에서 `GetActorRotation`으로 읽고 `Yaw`를 더한 뒤 다시 넣은 세 줄을 한 줄로 줄인 것입니다. 루트인 `Mesh1`이 돌면 그 아래 `Mesh2`도 상대 위치를 유지한 채 함께 돕니다.

레벨에 놓자마자 큰 구 위에 작은 구가 얹힌 눈사람이 보이고, 플레이하면 두 구가 함께 돌면 성공입니다. 머리가 몸통 속에 파묻혀 보이면 `Mesh1`과 `Mesh2`를 바꿔 쓴 것입니다. 머리가 돌지 않고 제자리에 떠 있으면 `SetupAttachment`의 괄호 안을 확인합니다.

![1 레벨 뷰포트의 눈사람(큰 구 위 작은 구), 2 디테일 패널의 Mesh1 아래 Mesh2, 3 My Actor 묶음의 Spin Speed 칸](./img/17-snowman-actor.png)

눈사람은 이제 스스로 돌지만, 실행 중에 무슨 일이 일어나는지 코드 안에서 확인할 방법은 아직 없습니다. Chapter 18에서는 `MyActor`의 `BeginPlay`에 로그를 찍어 실행 순서를 확인하고, 게임의 규칙을 정하는 게임모드를 만듭니다.

## 연습문제

### 1. 씬 컴포넌트와 액터 컴포넌트

씬 컴포넌트와 액터 컴포넌트의 차이를 트랜스폼을 넣어 한 문장으로 쓰세요. 캐릭터 무브먼트가 어느 쪽인지도 쓰세요.

<details>
<summary>정답</summary>

씬 컴포넌트는 트랜스폼이 있어 계층에 붙고 부모를 따라 움직이며, 액터 컴포넌트는 트랜스폼 없이 기능만 제공합니다. 캐릭터 무브먼트는 자기 위치 없이 움직임 계산만 하므로 액터 컴포넌트입니다.

</details>

### 2. 빌드 오류의 원인

`MyActor.h`에서 아래처럼 `#include`를 하나 추가했더니 빌드가 실패했습니다. 원인과 고치는 법을 쓰세요.

```cpp
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "MyActor.generated.h"
#include "Components/StaticMeshComponent.h"
```

<details>
<summary>정답</summary>

`MyActor.generated.h`는 항상 마지막 `#include`여야 하는데 그 아래에 다른 헤더를 넣었기 때문입니다. `Components/StaticMeshComponent.h`를 `generated.h` 위로 옮기거나, 17-4처럼 `MyActor.cpp`에 넣습니다.

</details>

### 3. VisibleAnywhere인데 바뀌는 이유

`Mesh1`에 `UPROPERTY(VisibleAnywhere)`를 붙였는데도 디테일 패널에서 `Mesh1`의 스태틱 메시를 바꿀 수 있습니다. 이유를 쓰고, 이 포인터를 `EditAnywhere`로 바꾸면 어떤 문제가 생길 수 있는지 쓰세요.

<details>
<summary>정답</summary>

`VisibleAnywhere`는 포인터가 어느 컴포넌트를 가리키는지만 못 바꾸게 하고, 스태틱 메시 칸은 `UStaticMeshComponent` 안의 변수라 따로 편집되기 때문입니다. `EditAnywhere`로 바꾸면 포인터 자체를 비우거나 다른 객체로 바꿀 수 있게 되어, 생성자에서 만든 컴포넌트와 연결이 끊어질 수 있습니다.

</details>

### 4. 실행되지 않는 블루프린트 이벤트

`BP_MyActor`의 이벤트 그래프에 **이벤트 BeginPlay**를 달았는데 플레이해도 실행되지 않습니다. C++의 `AMyActor::BeginPlay`는 아래와 같습니다. 원인과 고친 코드를 쓰세요.

```cpp
void AMyActor::BeginPlay()
{
	StartLocation = GetActorLocation();
}
```

<details>
<summary>정답</summary>

`Super::BeginPlay();`가 빠져서 부모 `AActor`의 시작 처리, 그중 블루프린트의 **이벤트 BeginPlay**를 부르는 부분이 실행되지 않았습니다. 함수 첫 줄에 `Super::BeginPlay();`를 넣습니다.

```cpp
void AMyActor::BeginPlay()
{
	Super::BeginPlay();
	StartLocation = GetActorLocation();
}
```

</details>

### 5. 생성자에 넣으면 안 되는 코드

어떤 학생이 "레벨에 놓은 처음 위치로 되돌아가는" 기능을 만들려고 생성자에서 `StartLocation = GetActorLocation();`을 했습니다. 레벨 여기저기에 `MyActor`를 놓고 플레이하면 `StartLocation`은 어떤 값이 되는지, 이 줄을 어느 함수로 옮겨야 하는지 쓰세요.

<details>
<summary>정답</summary>

어디에 놓든 `StartLocation`은 모두 `(0, 0, 0)`이 됩니다. 생성자가 불릴 때는 액터가 아직 레벨에 놓이지 않았기 때문입니다. 액터가 월드에 놓인 뒤 불리는 `BeginPlay`로 옮깁니다.

</details>

---

[<< 이전 문서](./16-reflection-containers-assert.md) / [다음 문서 >>](./18-logging-gamemode.md)

[상위 문서로 돌아가기](./README.md)
