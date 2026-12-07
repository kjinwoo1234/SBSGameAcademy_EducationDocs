# Chapter 16 리플렉션·이름 규칙·컨테이너·어서트

> 이 장은 Chapter 15를 마친 뒤 합니다. Chapter 15에서 만든 `AFloatingActor` 클래스와 `BP_FloatingActor` 블루프린트를 그대로 고쳐 씁니다.

## 학습 목표

- 리플렉션 시스템이 왜 필요한지 설명하고 `UCLASS`·`UPROPERTY`·`UFUNCTION`을 구분해 쓸 수 있다.
- `UPROPERTY`·`UFUNCTION` 지정자를 골라 변수와 함수가 에디터와 블루프린트에 보이는 방식을 정할 수 있다.
- 언리얼의 클래스 접두사와 에셋 이름 규칙을 지켜 이름을 지을 수 있다.
- 블루프린트 배열과 `TArray`를 연결해 이해하고 `TArray`·`TMap`·`TSet`의 쓰임을 구분해 쓸 수 있다.
- `check`·`ensure` 어서트와 `if`·`IsValid` 검사를 상황에 맞게 고를 수 있다.

## 본문

### 16-1 리플렉션 시스템

Chapter 15에서 `FloatSpeed` 변수 위에 `UPROPERTY(EditAnywhere, ...)`를 붙였더니 디테일 패널에 **Float Speed** 칸이 생겼습니다. 그런데 보통의 C++ 프로그램은 실행 중에 "이 클래스에 어떤 이름의 변수가 있는지"를 알 방법이 없습니다. 컴파일이 끝나면 변수 이름은 사라지고 메모리 위치만 남기 때문입니다. 에디터는 C++ 컴파일러가 만든 실행 파일만 보고는 `FloatSpeed`라는 칸을 그릴 수 없습니다.

에디터가 변수를 패널에 띄우고, 블루프린트가 C++ 함수를 노드로 보여 주려면 프로그램이 자기 자신의 클래스·변수·함수 정보를 실행 중에 알고 있어야 합니다. 이 기능을 **리플렉션**(Reflection)이라고 합니다. 거울에 자기 모습을 비춰 보듯 프로그램이 자기 구조를 들여다본다는 뜻입니다. 언리얼은 모든 것을 등록하지 않고, 매크로로 표시한 것만 리플렉션에 등록합니다.

| 매크로 | 붙이는 곳 | 역할 |
|---|---|---|
| `UCLASS()` | 클래스 선언 위 | 이 클래스를 엔진에 등록한다 |
| `GENERATED_BODY()` | 클래스 안 첫 줄 | 엔진이 자동으로 만든 코드가 들어갈 자리 |
| `UPROPERTY()` | 멤버 변수 위 | 이 변수를 엔진에 등록한다 |
| `UFUNCTION()` | 멤버 함수 위 | 이 함수를 엔진에 등록한다 |
| `USTRUCT()`, `UENUM()` | 구조체·열거형 위 | 구조체·열거형을 엔진에 등록한다 |

Chapter 15에서 만든 `FloatingActor.h`를 열어 매크로가 붙은 자리를 확인합니다. 아래는 Chapter 15 코드에서 매크로와 관계있는 줄만 남긴 모습입니다.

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

	UPROPERTY(VisibleAnywhere)
	UStaticMeshComponent* VisualMesh;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FloatingActor")
	float FloatSpeed = 20.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FloatingActor")
	float RotationSpeed = 20.0f;

protected:
	virtual void BeginPlay() override;

public:
	virtual void Tick(float DeltaTime) override;
};
```

#### 코드 해석

- `#include "FloatingActor.generated.h"`는 언리얼 헤더 툴이 자동으로 만드는 파일입니다. 반드시 `#include` 목록의 **맨 마지막**에 있어야 합니다. 다른 `#include`를 이 줄 아래에 추가하면 빌드 오류가 납니다.
- `UCLASS()`는 이 클래스를 엔진에 등록합니다. 빼면 에디터의 `C++ 클래스` 폴더에 `FloatingActor`가 나타나지 않고, 블루프린트의 부모로도 고를 수 없습니다.
- `PRACTICE_API`는 이 클래스를 `Practice` 모듈 밖에서도 쓸 수 있게 내보내는 표시입니다. 클래스를 추가할 때 엔진이 프로젝트 이름으로 자동으로 붙여 줍니다.
- `GENERATED_BODY()`는 클래스 안의 첫 줄에 둡니다. 엔진이 만든 등록용 코드가 이 자리에 끼워 넣어집니다. 지우면 빌드 오류가 납니다.
- `UPROPERTY`·`UFUNCTION`이 없는 멤버는 C++ 안에서는 평범하게 쓸 수 있지만, 에디터와 블루프린트에서는 보이지 않습니다.

빌드 버튼을 누르면 C++ 컴파일러보다 먼저 **언리얼 헤더 툴**(Unreal Header Tool, UHT)이 헤더 파일을 훑어 매크로가 붙은 곳을 찾고, 등록에 필요한 코드를 `.generated.h` 파일로 만들어 둡니다. 그래서 매크로 안의 지정자 이름을 틀리게 적으면 C++ 컴파일 단계까지 가지 않고 UHT 단계에서 오류가 납니다. Visual Studio의 오류 목록에 `Unknown variable specifier`처럼 지정자 이름을 문제 삼는 메시지가 보이면 철자부터 확인합니다.

리플렉션에 등록되면 얻는 것은 다음과 같습니다.

| 얻는 것 | 예 |
|---|---|
| 디테일 패널에 변수가 표시된다 | Chapter 15의 **Float Speed**, **Rotation Speed** 칸 |
| 블루프린트에서 변수와 함수를 쓸 수 있다 | 16-3에서 만드는 `Set Speeds` 노드 |
| 블루프린트가 이 클래스를 부모로 삼을 수 있다 | `AFloatingActor`를 부모로 만든 `BP_FloatingActor` |
| 레벨에 저장한 값이 다시 불러와진다 | 인스턴스마다 바꾼 `FloatSpeed` 값이 레벨 저장 후에도 남는다 |
| 엔진이 메모리를 대신 정리해 준다 | 가비지 컬렉션 |

마지막 항목이 특히 중요합니다. C++에서 `new`로 만든 객체는 `delete`로 직접 지워야 하지만, 언리얼은 아무도 쓰지 않는 객체를 엔진이 주기적으로 찾아서 지웁니다. 이것을 **가비지 컬렉션**(Garbage Collection, GC)이라고 합니다. 엔진은 "누가 이 객체를 쓰고 있는가"를 `UPROPERTY`가 붙은 포인터를 따라가며 판단합니다.

| 멤버 포인터 | 가비지 컬렉션이 보는 것 | 결과 |
|---|---|---|
| `UPROPERTY()`가 붙은 포인터 | "이 액터가 그 객체를 쓰고 있다" | 객체가 지워지지 않는다. 객체가 다른 이유로 지워지면 포인터가 자동으로 `nullptr`이 된다 |
| `UPROPERTY()`가 없는 포인터 | 아무도 쓰지 않는 것처럼 보인다 | 쓰고 있는 객체가 지워질 수 있고, 포인터는 지워진 자리를 계속 가리킨다 |

언리얼 객체(`UObject`를 상속한 클래스)를 가리키는 멤버 포인터에 `UPROPERTY`를 빼먹으면, 처음에는 잘 돌다가 몇 분 뒤 가비지 컬렉션이 돈 순간 지워진 객체를 건드려 게임이 멈출 수 있습니다. 증상이 늦게 나타나서 원인을 찾기 가장 어려운 실수 중 하나입니다. 지정자를 하나도 붙일 필요가 없더라도 `UPROPERTY()`만은 적어 둡니다. 엔진 템플릿 코드에서 보이는 `TObjectPtr<UStaticMeshComponent>` 같은 형태도 `UPROPERTY`와 함께 쓰는 언리얼 객체 포인터이며, 이 과정에서는 Chapter 15처럼 `UStaticMeshComponent*`를 씁니다.

### 16-2 UPROPERTY 지정자

`UPROPERTY`만 붙이면 엔진에 등록은 되지만 디테일 패널에도 블루프린트에도 나타나지 않습니다. 어디에 어떻게 보일지는 괄호 안에 적는 단어로 정합니다. 이 단어를 **지정자**(Specifier)라고 합니다.

Chapter 10에서 블루프린트 변수의 **인스턴스 편집가능**에 체크하면 레벨에 놓은 액터마다 값을 따로 정할 수 있었습니다. C++에서는 이런 설정을 체크 상자 대신 지정자로 적습니다. 지정자는 크게 세 갈래입니다.

| 갈래 | 정하는 것 | 지정자 |
|---|---|---|
| 디테일 패널 | 패널에 보일지, 고칠 수 있을지, 어디에서 고칠지 | `VisibleAnywhere`, `EditAnywhere`, `EditDefaultsOnly`, `EditInstanceOnly` 등 |
| 블루프린트 그래프 | 그래프에서 Get·Set 노드를 쓸 수 있을지 | `BlueprintReadOnly`, `BlueprintReadWrite` |
| 정리 | 패널과 노드 목록에서 어느 묶음에 들어갈지 | `Category = "이름"` |

디테일 패널 갈래는 "볼 수만 있나, 고칠 수 있나"와 "어디서 보이나"를 조합한 이름입니다. **기본값**은 블루프린트 에디터의 클래스 디폴트에서 정하는 값이고, **인스턴스**는 레벨에 놓은 액터 하나하나입니다.

| 지정자 | 블루프린트 에디터(기본값) | 레벨에 놓은 액터(인스턴스) | 쓰는 곳 |
|---|---|---|---|
| `EditAnywhere` | 고칠 수 있다 | 고칠 수 있다 | 액터마다 다르게 줄 값. `FloatSpeed` |
| `EditDefaultsOnly` | 고칠 수 있다 | 보이지 않는다 | 클래스 전체에 같은 값. 최대 체력, 무기 종류 |
| `EditInstanceOnly` | 보이지 않는다 | 고칠 수 있다 | 레벨에서만 정하는 값. 이 문이 열릴 열쇠 액터 |
| `VisibleAnywhere` | 볼 수만 있다 | 볼 수만 있다 | 컴포넌트 포인터. `VisualMesh` |
| `VisibleDefaultsOnly` | 볼 수만 있다 | 보이지 않는다 | 거의 쓰지 않는다 |
| `VisibleInstanceOnly` | 보이지 않는다 | 볼 수만 있다 | 플레이 중 바뀌는 상태 확인용 |

블루프린트 그래프 갈래는 Chapter 10의 블루프린트 변수와 같은 Get·Set 노드를 만들어 줍니다.

| 지정자 | Get 노드 | Set 노드 | 함께 알아 둘 점 |
|---|---|---|---|
| (없음) | 없다 | 없다 | 블루프린트 그래프에서 변수를 찾을 수 없다 |
| `BlueprintReadOnly` | 있다 | 없다 | 블루프린트는 읽기만 하고 값은 C++이 관리한다 |
| `BlueprintReadWrite` | 있다 | 있다 | 블루프린트도 값을 바꿀 수 있다 |

`Category`는 빼도 프로젝트 코드는 빌드되지만, 빼면 디테일 패널과 블루프린트 노드 목록에서 기본 묶음에 섞여 찾기 어려워집니다. 디테일 패널이나 블루프린트에 보이는 변수와 함수에는 항상 적습니다. `Category = "FloatingActor|Speed"`처럼 `|`로 나누면 디테일 패널에서 묶음 안에 작은 묶음이 생깁니다.

괄호 안에는 **메타 지정자**(meta)도 적을 수 있습니다. 숫자 칸에 넣을 수 있는 범위를 막는 `ClampMin`·`ClampMax`가 가장 자주 쓰입니다. `FloatSpeed`에 음수를 넣지 못하게 고쳐 봅니다.

```cpp
// FloatingActor.h
UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FloatingActor", meta = (ClampMin = "0.0", ClampMax = "200.0"))
float FloatSpeed = 20.0f;

UPROPERTY(VisibleInstanceOnly, Category = "FloatingActor")
float CurrentHeight = 0.0f;
```

#### 코드 해석

- `meta = (ClampMin = "0.0", ClampMax = "200.0")`는 디테일 패널에서 `FloatSpeed`에 0보다 작거나 200보다 큰 값을 넣으면 자동으로 0이나 200으로 고쳐 줍니다. 값은 숫자라도 큰따옴표로 감싸 문자열로 적습니다.
- 메타 지정자는 에디터 칸에만 적용됩니다. 블루프린트의 Set 노드나 C++ 코드에서 `FloatSpeed = -5.0f;`로 넣는 값은 막지 못합니다. 코드에서 들어오는 잘못된 값은 16-8의 어서트로 잡습니다.
- `CurrentHeight`는 플레이 중의 높이를 보기 위한 변수입니다. `VisibleInstanceOnly`이므로 레벨에 놓은 액터를 선택했을 때만 보이고, 고칠 수는 없습니다. `Tick`에서 `CurrentHeight = NewLocation.Z;`처럼 값을 넣어 주면 플레이 중에 디테일 패널에서 높이가 바뀌는 것을 볼 수 있습니다.

지정자를 바꿔 디테일 패널이 어떻게 달라지는지 직접 확인합니다.

1. Visual Studio에서 `FloatingActor.h`를 열고 `FloatSpeed`의 `EditAnywhere`를 `EditDefaultsOnly`로 바꾼다.
2. 헤더 파일을 고쳤으므로 에디터를 끄고 Visual Studio에서 `Ctrl + Shift + B`로 빌드한 뒤 `F5`로 에디터를 다시 실행한다.
3. 레벨에 놓인 `BP_FloatingActor`를 선택하고 디테일 패널의 **FloatingActor** 묶음을 본다. **Float Speed** 칸이 사라졌고 **Rotation Speed** 칸만 남아 있으면 성공입니다.
4. 콘텐츠 브라우저에서 `BP_FloatingActor`를 더블클릭해 블루프린트 에디터를 열고, 툴바의 **클래스 디폴트**를 누른다. 디테일 패널에 **Float Speed** 칸이 보이고 값을 고칠 수 있으면 성공입니다.
5. 같은 방법으로 `EditInstanceOnly`, `VisibleAnywhere`로 바꿔 보며 위 표와 같은지 확인한 뒤, `EditAnywhere`로 되돌리고 다시 빌드한다.

자주 하는 실수가 두 가지 있습니다.

- **헤더를 고치고 라이브 코딩만 했다**: Chapter 15에서 본 것처럼 라이브 코딩은 헤더 변경을 제대로 반영하지 못할 때가 있습니다. 지정자를 바꿨는데 디테일 패널이 그대로면 에디터를 끄고 빌드합니다.
- **`private:` 아래 변수에 `BlueprintReadWrite`를 붙였다**: 블루프린트에서 private 변수를 읽고 쓰게 할 수 없다는 빌드 오류가 납니다. 블루프린트에 노출할 변수는 `public:`이나 `protected:` 아래에 둡니다.

### 16-3 UFUNCTION 지정자

변수 하나하나를 `BlueprintReadWrite`로 열어 두면 블루프린트가 아무 값이나 마음대로 바꿀 수 있습니다. 두 속도를 한꺼번에 바꾸고, 바꿀 때마다 무언가를 알려야 한다면 그 일을 하는 함수를 만들어 블루프린트에 노출하는 편이 깔끔합니다. Chapter 11에서 블루프린트 안에 함수를 만들어 같은 노드 묶음을 한 곳에 모았던 것과 같은 이유입니다.

`UFUNCTION`의 지정자에 따라 블루프린트에서 함수가 보이는 모습이 달라집니다.

| 지정자 | 누가 내용을 쓰나 | 누가 부르나 | 블루프린트에서 보이는 모습 |
|---|---|---|---|
| `BlueprintCallable` | C++ | 블루프린트 | 실행 핀이 있는 파란 함수 노드 |
| `BlueprintPure` | C++ | 블루프린트 | 실행 핀 없이 값만 나오는 초록 노드 |
| `BlueprintImplementableEvent` | 블루프린트 | C++ | 이벤트 그래프의 빨간 이벤트 노드 |
| `BlueprintNativeEvent` | C++가 기본 내용, 블루프린트가 덮어쓸 수 있음 | C++ | 이벤트 노드. C++ 쪽 내용은 `함수이름_Implementation`에 쓴다 |

앞의 둘은 "C++ 기능을 블루프린트에서 부르기", 뒤의 둘은 "C++에서 블루프린트 쪽 내용을 부르기"입니다. 속도를 바꾸는 함수, 속도를 합쳐 돌려주는 함수, 속도가 바뀌었을 때 블루프린트에 알리는 이벤트를 하나씩 만들어 봅니다.

```cpp
// FloatingActor.h (public: 아래에 추가)
UFUNCTION(BlueprintCallable, Category = "FloatingActor")
void SetSpeeds(float NewFloatSpeed, float NewRotationSpeed);

UFUNCTION(BlueprintPure, Category = "FloatingActor")
float GetTotalSpeed() const;

UFUNCTION(BlueprintImplementableEvent, Category = "FloatingActor")
void OnSpeedsChanged();
```

```cpp
// FloatingActor.cpp
void AFloatingActor::SetSpeeds(float NewFloatSpeed, float NewRotationSpeed)
{
	FloatSpeed = NewFloatSpeed;
	RotationSpeed = NewRotationSpeed;
	OnSpeedsChanged();
}

float AFloatingActor::GetTotalSpeed() const
{
	return FloatSpeed + RotationSpeed;
}
```

#### 코드 해석

- `SetSpeeds`는 `BlueprintCallable`이라 블루프린트에서 **Set Speeds** 노드로 부를 수 있습니다. 블루프린트에서 보이는 이름은 C++ 이름의 단어 사이에 띄어쓰기를 넣은 것입니다.
- `GetTotalSpeed`는 값만 계산해 돌려주고 액터의 상태를 바꾸지 않으므로 `BlueprintPure`로 만들었습니다. 뒤의 `const`는 "이 함수는 멤버 변수를 바꾸지 않는다"는 C++의 약속입니다. `const`가 붙은 `BlueprintCallable` 함수도 블루프린트에서는 Pure 노드로 보입니다.
- `OnSpeedsChanged`는 선언만 있고 `.cpp`에 구현이 **없습니다**. `BlueprintImplementableEvent`의 내용은 블루프린트가 씁니다. `.cpp`에 `AFloatingActor::OnSpeedsChanged()`를 직접 쓰면 이미 정의된 함수라는 빌드 오류가 납니다. 엔진이 `.generated.h` 쪽에 연결 코드를 만들어 두기 때문입니다.
- `SetSpeeds` 마지막 줄의 `OnSpeedsChanged();`가 C++에서 블루프린트 이벤트를 부르는 자리입니다. 블루프린트에서 이벤트를 구현하지 않았으면 아무 일도 일어나지 않을 뿐 오류는 나지 않습니다.

빌드한 뒤 블루프린트에서 세 함수를 연결합니다.

1. 에디터를 끄고 `Ctrl + Shift + B`로 빌드한 뒤 `F5`로 에디터를 다시 실행한다.
2. `BP_FloatingActor`를 열고 이벤트 그래프의 빈 곳에서 우클릭해 `Set Speeds`를 검색해 추가한다.
3. **Event BeginPlay**의 실행 핀을 **Set Speeds**에 잇고, **New Float Speed**에 `50`, **New Rotation Speed**에 `90`을 넣는다.
4. 빈 곳에서 우클릭해 `On Speeds Changed`를 검색해 **Event OnSpeedsChanged**를 추가한다. 함수 노드와 달리 이벤트 노드 이름은 C++ 이름 그대로 띄어쓰기 없이 보인다.
5. 이벤트에 **Print String**을 잇고, 빈 곳에서 `Get Total Speed`를 검색해 추가한 뒤 그 출력 핀을 **Print String**의 **In String**에 잇는다. 숫자를 문자열 핀에 이으면 변환 노드가 자동으로 끼워진다.
6. 컴파일하고 저장한 뒤 플레이한다. 화면 왼쪽 위에 `140.0`이 출력되고 큐브가 전보다 빠르게 오르내리며 돌면 성공입니다.

![1 Event BeginPlay에서 Set Speeds(50, 90)로, 2 Event OnSpeedsChanged에서 Print String으로, 3 실행 핀 없는 초록 노드 Get Total Speed](./img/16-bp-set-speeds-event.png)

`Set Speeds`가 검색되지 않으면 대부분 빌드가 반영되지 않은 것입니다. 에디터를 완전히 끄고 다시 빌드했는지, `UFUNCTION` 괄호 안에 `BlueprintCallable`을 적었는지 확인합니다. 노드 검색은 지금 열린 블루프린트에서 쓸 수 있는 노드 위주로 보여 주므로, 다른 블루프린트가 아니라 `BP_FloatingActor` 안에서 찾고 있는지도 확인합니다.

### 16-4 클래스 이름 접두사와 기본 타입

C++ 코드에는 `AFloatingActor`, `UStaticMeshComponent`, `FVector`처럼 대문자 한 글자로 시작하는 타입이 섞여 있습니다. 이 첫 글자를 **접두사**(Prefix)라고 하며, 이름만 보고 그 타입이 액터인지, 엔진 객체인지, 단순한 값 묶음인지 알 수 있게 해 줍니다. `UCLASS`가 붙은 클래스는 UHT가 접두사를 검사하므로 규칙을 어기면 빌드 오류가 납니다.

| 접두사 | 붙이는 대상 | 예 | 메모리 관리 |
|---|---|---|---|
| `A` | 액터를 상속받은 클래스 | `AActor`, `AFloatingActor`, `AMyCharacter` | 레벨에 놓이고 가비지 컬렉션 대상 |
| `U` | 액터가 아닌 언리얼 객체 클래스 | `UStaticMeshComponent`, `UObject` | 가비지 컬렉션 대상 |
| `F` | 구조체와 일반 C++ 클래스 | `FVector`, `FRotator`, `FString` | 값으로 복사된다. 가비지 컬렉션과 상관없다 |
| `E` | 열거형 | `ECollisionChannel` | 값 |
| `I` | 인터페이스 | `IOnlineSession` | 블루프린트 인터페이스와 같은 역할을 C++로 만들 때 |
| `T` | 템플릿 | `TArray`, `TMap` | 16-6에서 배운다 |

에디터에서는 접두사가 빠진 이름이 보입니다. 코드의 `AFloatingActor`가 콘텐츠 브라우저의 `C++ 클래스/Practice` 폴더에서 `FloatingActor`로 보이는 이유입니다. 반대로 클래스 추가 창에서 이름을 `FloatingActor`로 적으면 엔진이 코드에 `A`를 알아서 붙여 줍니다. 처음부터 `AFloatingActor`로 적으면 `AAFloatingActor`가 되므로 주의합니다.

변수와 함수 이름에도 규칙이 있습니다.

| 대상 | 규칙 | 맞는 예 | 틀린 예 |
|---|---|---|---|
| 변수·함수 | 단어마다 첫 글자를 대문자로 | `FloatSpeed`, `SetSpeeds` | `floatSpeed`, `set_speeds` |
| `bool` 변수 | 소문자 `b`로 시작 | `bCanEverTick`, `bIsDead` | `IsDead`, `canTick` |
| 함수 매개변수 | 멤버 변수와 겹치지 않게 앞에 `New`, `In` 등을 붙인다 | `NewFloatSpeed` | `FloatSpeed` (멤버 변수와 이름이 같아 헷갈린다) |

`bool` 앞의 `b`는 블루프린트에서 보일 때 자동으로 빠집니다. `bIsDead`는 디테일 패널과 노드에서 **Is Dead**로 보입니다.

엔진이 자주 쓰는 기본 타입도 이름이 따로 있습니다. C++의 `int`는 컴퓨터마다 크기가 다를 수 있어서, 언리얼은 크기를 이름에 적은 `int32`를 씁니다. `UPROPERTY`를 붙이는 정수 변수에 `int`를 쓰면 빌드 오류가 날 수 있으므로 처음부터 `int32`로 씁니다.

| 타입 | 담는 값 | 블루프린트 핀 이름 |
|---|---|---|
| `int32` | 정수 | Integer |
| `float` | 실수 | Float |
| `bool` | 참·거짓 | Boolean |
| `FVector` | X, Y, Z 세 실수 | Vector |
| `FString` | 문자열. 자유롭게 고칠 수 있다 | String |
| `FName` | 이름표용 문자열. 비교가 빠르고 대소문자를 가리지 않는다 | Name |
| `FText` | 화면에 보여 줄 글. 번역을 지원한다 | Text |

`FString`·`FName`·`FText`는 셋 다 글자를 담지만 쓰는 곳이 다릅니다. 글자를 붙이고 자르며 고칠 때는 `FString`, 무기 이름·소켓 이름처럼 "이름표"로 비교만 할 때는 `FName`, Chapter 25의 UI처럼 플레이어에게 보여 줄 때는 `FText`를 씁니다. 코드에 문자열을 직접 적을 때는 `TEXT("Rifle")`처럼 `TEXT` 매크로로 감쌉니다. 한글을 포함한 모든 글자를 엔진의 문자 형식으로 맞춰 주기 때문입니다.

### 16-5 에셋 이름 규칙

C++ 타입처럼 콘텐츠 브라우저의 에셋 이름에도 널리 쓰이는 규칙이 있습니다. 이름 앞에 에셋 종류를 나타내는 글자와 밑줄을 붙입니다. 지금까지 `BP_`, `M_`, `SM_`으로 시작하는 이름을 써 온 이유입니다. 콘텐츠 브라우저 검색 창에 `M_`만 쳐도 머티리얼만 골라 볼 수 있고, 블루프린트 노드에서 `BP_FloatingActor`라는 이름을 보면 C++ 클래스 `AFloatingActor`가 아니라 그 자식 블루프린트라는 것을 바로 알 수 있습니다.

| 접두사 | 에셋 종류 | 예 |
|---|---|---|
| `BP_` | 블루프린트 클래스 | `BP_FloatingActor` |
| `SM_` | 스태틱 메시 | `SM_Rock` |
| `SK_` | 스켈레탈 메시 | `SK_Enemy` (언리얼 5 템플릿의 마네킹은 `SKM_Manny`처럼 `SKM_`을 쓴다) |
| `M_` | 머티리얼 | `M_Ground` |
| `MI_` | 머티리얼 인스턴스 | `MI_Ground_Grass` |
| `MF_` | 머티리얼 함수 | `MF_Circle` |
| `T_` | 텍스처 | `T_Ground_D` |
| `ABP_` | 애니메이션 블루프린트 | `ABP_Player` |
| `AM_` | 애니메이션 몽타주 | `AM_Attack` |
| `WBP_` | 위젯 블루프린트 | `WBP_HUD` |
| `BT_` | 비헤이비어 트리 | `BT_Enemy` |
| `BB_` | 블랙보드 | `BB_Enemy` |

C++ 접두사와 달리 에셋 접두사는 엔진이 강제하지 않습니다. 규칙을 어겨도 빌드 오류는 나지 않습니다. 그래도 이름만 보고 종류를 알 수 있고 검색하기 쉬워서 대부분의 팀이 따르며, 팀 프로젝트를 시작할 때 폴더 구조와 함께 가장 먼저 정하는 약속입니다.

에셋 이름을 고칠 때는 콘텐츠 브라우저에서 에셋을 선택하고 `F2`를 누릅니다. 탐색기에서 `.uasset` 파일 이름을 직접 바꾸면 그 에셋을 쓰던 레벨과 블루프린트가 에셋을 찾지 못하므로, 이름은 반드시 에디터 안에서 바꿉니다.

### 16-6 블루프린트 배열에서 TArray로

Chapter 11에서 블루프린트 변수의 타입 옆 아이콘을 배열로 바꿔 값을 여러 개 담고, **For Each Loop**로 하나씩 꺼내 처리했습니다. 순찰 지점 여러 개, 레벨의 적 여러 마리처럼 게임에는 "같은 종류의 값 여러 개"가 늘 나옵니다. 여러 개의 값을 모아 담는 타입을 **컨테이너**(Container)라고 하고, 블루프린트 배열에 해당하는 C++ 컨테이너가 `TArray`입니다.

C++ 표준 라이브러리에도 `std::vector` 같은 컨테이너가 있지만 언리얼 코드에서는 엔진이 제공하는 컨테이너를 씁니다. 리플렉션과 가비지 컬렉션에 맞게 만들어져 있어 `UPROPERTY`를 붙여 디테일 패널과 블루프린트에 보일 수 있기 때문입니다. 블루프린트 배열 변수가 실제로는 `TArray`이므로, 블루프린트 배열 노드와 `TArray` 함수는 거의 일대일로 맞습니다.

| 하는 일 | 블루프린트 배열 노드 (Chapter 11) | `TArray` 함수 |
|---|---|---|
| 끝에 하나 넣기 | **Add** | `Add(값)` |
| 개수 | **Length** | `Num()` |
| N번째 값 꺼내기 | **Get** | `[N]` |
| 들어 있는지 확인 | **Contains** | `Contains(값)` |
| 값 찾아 지우기 | **Remove** | `Remove(값)` |
| N번째 지우기 | **Remove Index** | `RemoveAt(N)` |
| 모두 비우기 | **Clear** | `Empty()` |
| 번호가 유효한지 확인 | **Is Valid Index** | `IsValidIndex(N)` |
| 처음부터 끝까지 하나씩 | **For Each Loop** | `for (타입 이름 : 배열)` |

블루프린트처럼 번호는 `0`부터 셉니다. 값이 3개면 번호는 `0`, `1`, `2`이고 마지막 번호는 `Num() - 1`입니다.

`AFloatingActor`의 `BeginPlay` 안, `Super::BeginPlay();` 아래에 다음 코드를 넣어 봅니다.

```cpp
// FloatingActor.cpp — BeginPlay 안
TArray<int32> Scores;
Scores.Add(10);
Scores.Add(30);
Scores.Add(20);

int32 Total = 0;
for (int32 Score : Scores)
{
	Total += Score;
}
// Total은 60, Scores.Num()은 3

int32 First = Scores[0];      // 10
Scores.RemoveAt(0);           // Scores는 30, 20만 남는다
bool bHasThirty = Scores.Contains(30);   // true
```

#### 코드 해석

- `TArray<int32>`의 꺾쇠괄호 안은 담을 값의 타입입니다. 블루프린트에서 변수 타입을 Integer로 고르고 배열 아이콘을 켠 것과 같습니다.
- `Add`는 배열 끝에 값을 붙입니다. 넣은 순서가 그대로 유지됩니다.
- `for (int32 Score : Scores)`는 **For Each Loop**와 같습니다. `Score`가 블루프린트의 **Array Element** 핀, 중괄호 안이 **Loop Body** 핀에 이어진 노드들입니다. 반복이 끝난 뒤 다음 줄로 넘어가는 것이 **Completed** 핀입니다.
- `Scores[0]`은 **Get** 노드입니다. 없는 번호를 꺼내면 블루프린트는 경고만 남기고 넘어가지만, C++에서는 프로그램이 멈춥니다. 번호가 확실하지 않으면 `if (Scores.IsValidIndex(5))`로 먼저 확인합니다.
- `RemoveAt(0)`으로 맨 앞을 지우면 뒤의 값이 한 칸씩 당겨집니다. 지운 뒤에는 `Scores[0]`이 `30`입니다.
- `for` 반복 안에서 같은 배열에 `Add`나 `Remove`를 하면 안 됩니다. 반복 중에 배열 크기가 바뀌면 잘못된 값을 읽거나 멈출 수 있습니다. 지울 값을 다른 배열에 모아 두었다가 반복이 끝난 뒤 지웁니다.

`TArray`에 `UPROPERTY`를 붙이면 블루프린트 배열 변수처럼 디테일 패널에서 값을 넣을 수 있습니다. 큐브가 돌아다닐 지점 목록을 만든다고 생각해 봅니다.

```cpp
// FloatingActor.h
UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "FloatingActor")
TArray<FVector> PatrolPoints;
```

#### 코드 해석

- `TArray<FVector>`는 위치 여러 개를 담는 배열입니다. 블루프린트에서 Vector 타입 배열 변수를 만든 것과 같습니다.
- `EditAnywhere`라서 레벨에 놓은 액터마다 다른 지점 목록을 줄 수 있습니다. 빌드한 뒤 `BP_FloatingActor`를 선택하면 디테일 패널의 **FloatingActor** 묶음에 **Patrol Points** 칸과 `+` 버튼이 보입니다. `+`를 두 번 눌러 원소가 2개 생기면 성공입니다.
- `BlueprintReadWrite`라서 `BP_FloatingActor`의 그래프에서도 **Patrol Points**를 Get해 **For Each Loop**에 이을 수 있습니다. C++과 블루프린트가 같은 배열을 함께 씁니다.
- 언리얼 객체를 담는 배열은 `TArray<AActor*>`처럼 쓰고, 포인터 멤버와 마찬가지로 반드시 `UPROPERTY()`를 붙여야 배열 안의 객체가 가비지 컬렉션으로 지워지지 않습니다.

### 16-7 TMap과 TSet

배열은 "몇 번째"로 값을 찾습니다. 그런데 "Rifle의 탄약은 몇 발인가"를 배열로 찾으려면 처음부터 끝까지 하나씩 이름을 비교해야 합니다. 이름표로 바로 찾고 싶을 때는 **TMap**을 씁니다. 사전처럼 **키**(Key)로 **값**(Value)을 찾는 컨테이너입니다. 또 "이미 지나간 지점"처럼 같은 값이 두 번 들어가면 안 되는 목록에는 **TSet**을 씁니다.

| 타입 | 역할 | 순서 | 중복 | 찾는 방법 | 예 |
|---|---|---|---|---|---|
| `TArray` | 순서가 있는 목록 | 넣은 순서 유지 | 허용 | 번호 | 적 목록, 순찰 지점 |
| `TMap` | 키와 값의 짝 | 보장하지 않음 | 키는 하나만 | 키 | 무기 이름으로 탄약 수 찾기 |
| `TSet` | 중복 없는 모음 | 보장하지 않음 | 허용 안 함 | 값 자체 | 이미 맞힌 액터, 지나간 지점 기록 |

블루프린트 변수 타입 옆 아이콘에서도 배열 대신 맵이나 세트를 고를 수 있습니다. 같은 컨테이너입니다.

`BeginPlay` 안, 앞의 배열 코드 아래에 이어서 넣습니다.

```cpp
// FloatingActor.cpp — BeginPlay 안 (이어서)
TMap<FName, int32> AmmoByWeapon;
AmmoByWeapon.Add(TEXT("Rifle"), 30);
AmmoByWeapon.Add(TEXT("Pistol"), 12);

if (AmmoByWeapon.Contains(TEXT("Rifle")))
{
	int32 RifleAmmo = AmmoByWeapon[TEXT("Rifle")];
	// RifleAmmo는 30
}

AmmoByWeapon.Add(TEXT("Rifle"), 25);   // 같은 키로 다시 넣으면 값이 25로 바뀐다

int32* FoundAmmo = AmmoByWeapon.Find(TEXT("Shotgun"));
if (FoundAmmo != nullptr)
{
	*FoundAmmo -= 1;
}
// Shotgun은 없으므로 FoundAmmo는 nullptr이고 아무 일도 하지 않는다

TSet<FName> Visited;
Visited.Add(TEXT("Gate"));
Visited.Add(TEXT("Gate"));
// 같은 값을 두 번 넣어도 Visited.Num()은 1
```

#### 코드 해석

- `TMap<FName, int32>`는 꺾쇠괄호 안에 키 타입, 값 타입 순서로 적습니다. 무기 이름(`FName`)으로 탄약 수(`int32`)를 찾습니다. 이름표로 비교만 하므로 16-4에서 본 대로 `FString`이 아니라 `FName`을 키로 씁니다.
- `TMap`의 `Add`는 키와 값을 함께 넣습니다. 이미 있는 키로 다시 `Add`하면 짝이 하나 더 생기지 않고 값만 바뀝니다. 그래서 마지막에 `Rifle`은 `25`, `AmmoByWeapon.Num()`은 `2`입니다.
- `Contains(키)`로 키가 있는지 확인한 뒤 `[키]`로 값을 꺼냅니다. `[키]`로 **없는 키**를 꺼내면 프로그램이 멈추므로 `Contains` 확인을 빼면 안 됩니다.
- `Find(키)`는 확인과 꺼내기를 한 번에 합니다. 키가 있으면 값이 저장된 자리의 포인터를, 없으면 `nullptr`을 돌려줍니다. 돌려받은 포인터로 `*FoundAmmo -= 1;`처럼 맵 안의 값을 직접 고칠 수 있습니다.
- `TSet`은 값만 넣습니다. 같은 값을 두 번 넣어도 하나만 남으므로 "이미 처리했는가"를 `Visited.Contains(TEXT("Gate"))`로 빠르게 물을 수 있습니다.
- `TMap`과 `TSet`은 넣은 순서를 지킨다고 약속하지 않습니다. 순서가 중요하면 `TArray`를 씁니다.

결과 값을 출력 로그에 찍어 확인하는 방법은 Chapter 18에서 배웁니다. Chapter 18의 따라하기에서 여기의 `Total`과 `RifleAmmo`를 로그로 찍으므로 두 변수 이름을 그대로 둡니다. 지금은 다음 방법으로 값을 확인합니다.

1. Visual Studio에서 `int32 Total = 0;` 줄 아래 `for` 줄의 왼쪽 회색 여백을 클릭해 빨간 점(중단점)을 찍는다.
2. 에디터를 끈 상태에서 `F5`로 에디터를 실행하고, `BP_FloatingActor`가 놓인 레벨에서 플레이한다.
3. 실행이 중단점에서 멈추면 `F10`을 몇 번 눌러 한 줄씩 진행하며, 코드의 `Total`과 `RifleAmmo` 위에 마우스를 올린다. 각각 `60`, `30`으로 보이면 성공입니다.
4. `F5`를 눌러 실행을 이어 가고, 확인이 끝나면 중단점을 다시 클릭해 지운다.

### 16-8 어서트

코드를 짜다 보면 "여기서 이 포인터는 절대 비어 있을 리 없다"고 가정하는 곳이 생깁니다. 생성자에서 `CreateDefaultSubobject`로 만든 `VisualMesh`가 그런 예입니다. 가정이 깨졌는데 프로그램이 조용히 계속 실행되면, 한참 뒤 엉뚱한 곳에서 문제가 터져 원인을 찾기 어렵습니다.

**어서트**(Assert)는 가정이 깨진 순간 바로 알려 주는 검사 매크로입니다. "여기서는 반드시 이래야 한다"는 약속을 코드에 적어 두는 것이라 생각하면 됩니다. `if` 문과 로그를 길게 적는 대신 한 줄로 씁니다.

| 매크로 | 조건이 거짓일 때 | 배포용(Shipping) 빌드에서 | 쓰는 곳 |
|---|---|---|---|
| `check(조건)` | 프로그램을 즉시 멈춘다 | 검사가 통째로 빠진다 | 이 가정이 깨지면 더 진행할 의미가 없는 곳 |
| `checkf(조건, TEXT("설명"))` | 설명 글을 남기고 멈춘다 | 검사가 통째로 빠진다 | `check`에 이유를 덧붙이고 싶을 때 |
| `ensure(조건)` | 오류 기록과 호출 경로를 남기고 계속 실행한다 | 검사가 빠지고 조건 값만 돌려준다 | 이상하지만 게임은 계속 돌 수 있는 곳 |
| `ensureMsgf(조건, TEXT("설명"))` | 설명 글과 함께 기록을 남기고 계속 실행한다 | 검사가 빠지고 조건 값만 돌려준다 | `ensure`에 이유를 덧붙이고 싶을 때 |

`AFloatingActor`의 생성자와 `BeginPlay`에 하나씩 넣어 봅니다.

```cpp
// FloatingActor.cpp — 생성자, VisualMesh를 만든 줄 아래
VisualMesh = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Mesh"));
check(VisualMesh != nullptr);
```

```cpp
// FloatingActor.cpp — BeginPlay 안, Super::BeginPlay(); 아래
ensureMsgf(FloatSpeed > 0.0f, TEXT("FloatSpeed should be positive"));

if (ensure(PatrolPoints.Num() > 0))
{
	FVector FirstPoint = PatrolPoints[0];
	// 첫 순찰 지점을 쓰는 코드가 여기에 온다
}
```

#### 코드 해석

- `check(VisualMesh != nullptr);`는 메시 컴포넌트가 없으면 이 액터는 화면에 보일 수도, `Tick`에서 움직일 수도 없으므로 그 자리에서 멈춥니다. 생성자는 에디터가 켜질 때도 실행되므로 이 `check`가 실패하면 에디터가 켜지다 멈춥니다. 그만큼 확실한 가정에만 `check`를 씁니다.
- `ensureMsgf(FloatSpeed > 0.0f, ...)`는 `FloatSpeed`가 `0`이면 큐브가 오르내리지 않을 뿐 게임이 망가지지는 않으므로 기록만 남깁니다. 설명 글은 출력 로그에서 원인을 바로 알 수 있게 짧고 구체적으로 씁니다.
- `ensure`는 조건의 참·거짓을 그대로 돌려주므로 `if (ensure(조건))`처럼 조건문 안에 넣을 수 있습니다. 지점이 하나도 없으면 기록을 남기고 `if` 안을 건너뛰어, 없는 `PatrolPoints[0]`을 꺼내다 멈추는 일을 막습니다. 16-6에서 본 "없는 번호를 꺼내면 멈춘다"를 미리 막는 형태입니다.
- `ensure` 계열은 같은 줄에서 여러 번 실패해도 에디터를 켠 동안 처음 한 번만 기록을 남깁니다. `Tick` 안에 넣어도 로그가 쏟아지지 않지만, 두 번째부터는 알려 주지 않는다는 점을 기억합니다.

어서트가 실제로 동작하는 모습을 확인합니다.

1. `BeginPlay`에 위 `ensureMsgf`와 `if (ensure(...))` 코드를 넣고 에디터를 끈 상태에서 `Ctrl + Shift + B`로 빌드한다.
2. `F5`로 에디터를 실행한다. Visual Studio에서 실행했으므로 어서트가 걸리면 Visual Studio가 그 줄에서 멈춘다.
3. `BP_FloatingActor`의 이벤트 그래프에서 **Event BeginPlay**와 **Set Speeds** 사이의 실행 선을 `Alt`를 누른 채 클릭해 끊고 컴파일한다. `Super::BeginPlay()`가 블루프린트의 **Event BeginPlay**를 먼저 실행하므로, 연결을 남겨 두면 `ensureMsgf`가 검사하기 전에 `FloatSpeed`가 `50`으로 바뀌어 버린다.
4. 레벨의 `BP_FloatingActor`를 선택하고 디테일 패널에서 **Float Speed**를 `0`으로 바꾼다. **Patrol Points**는 비워 둔다.
5. 플레이한다. Visual Studio가 `ensureMsgf` 줄에서 멈추면 성공입니다. `F5`를 눌러 계속 실행하면 이번에는 `if (ensure(...))` 줄에서 한 번 더 멈춘다.
6. 다시 `F5`를 눌러 실행을 이어 간다. 게임은 멈추지 않고 큐브가 오르내리지 않은 채 제자리에서 돌기만 하면 성공입니다.
7. 메뉴 바의 **창 → 출력 로그**를 열어 `FloatSpeed should be positive`가 빨간 글씨로 남아 있는지 확인한다.
8. 확인이 끝나면 **Float Speed**를 `20`으로 되돌리고, **Patrol Points**에 `+`로 원소 하나를 넣고, 끊었던 **Event BeginPlay → Set Speeds** 연결을 다시 이은 뒤 컴파일한다.

Visual Studio 없이 에디터를 바로 실행했다면 `ensure`가 걸려도 멈추지 않고 출력 로그에만 기록이 남습니다. 반면 `check`는 어떻게 실행했든 에디터가 멈추고 크래시 보고 창이 뜹니다.

어서트는 **개발자의 실수**를 빨리 찾는 도구이지 게임 규칙을 처리하는 도구가 아닙니다. 상황에 따라 다음처럼 고릅니다.

| 상황 | 쓰는 것 | 이유 |
|---|---|---|
| 내 코드가 반드시 만든 것이 비어 있다 | `check` | 코드가 틀렸다는 뜻이므로 바로 멈춰 고친다 |
| 에디터에서 넣은 값이 이상하다 | `ensure`, `ensureMsgf` | 기획자가 값을 잘못 넣었을 수 있지만 게임은 계속 돌아야 한다 |
| 플레이 중 정상적으로 일어나는 일 (적이 이미 죽었다, 탄약이 없다) | `if` | 실수가 아니라 게임 규칙이다 |
| 액터 포인터가 아직 살아 있는지 | `if (IsValid(포인터))` | `nullptr`인지와 파괴 중인지를 함께 확인한다 |

자주 하는 실수가 두 가지 있습니다.

- **`check` 괄호 안에서 꼭 필요한 일을 했다**: `check(Scores.RemoveAt(0) ...)`처럼 괄호 안에 실행되어야 하는 코드를 넣으면 배포용 빌드에서 `check`가 통째로 빠지면서 그 코드도 실행되지 않습니다. 개발 중에는 잘 돌다가 배포판에서만 버그가 생깁니다. 괄호 안에는 비교만 넣습니다.
- **플레이 중 일어날 수 있는 일에 `check`를 썼다**: 총알이 맞힌 액터가 이미 파괴되었는지를 `check`로 검사하면, 정상적인 플레이 중에 게임이 꺼집니다. 이런 곳에는 `if (IsValid(포인터))`를 씁니다.

### 16-9 따라하기 — 코드 분석과 이름 정리

1. Visual Studio에서 `FloatingActor.h`를 열어 `#include "FloatingActor.generated.h"`가 마지막 `#include`인지, `UCLASS`, `GENERATED_BODY`, `UPROPERTY`가 어디에 붙어 있는지 확인한다.
2. `FloatSpeed`의 `EditAnywhere`를 `EditDefaultsOnly`, `EditInstanceOnly`, `VisibleAnywhere`로 차례로 바꿔 빌드하고, 레벨의 `BP_FloatingActor`와 블루프린트 에디터의 **클래스 디폴트**에서 **Float Speed** 칸이 어떻게 달라지는지 확인한 뒤 `EditAnywhere`로 되돌린다.
3. `FloatSpeed`에 `meta = (ClampMin = "0.0", ClampMax = "200.0")`을 더하고, 디테일 패널에 `-5`를 넣으면 `0`으로 바뀌는지 확인한다.
4. `SetSpeeds`(`BlueprintCallable`), `GetTotalSpeed`(`BlueprintPure`), `OnSpeedsChanged`(`BlueprintImplementableEvent`)를 선언하고 앞의 둘을 `.cpp`에 구현한다.
5. 에디터를 끄고 빌드한 뒤 `BP_FloatingActor`의 이벤트 그래프에서 **Event BeginPlay → Set Speeds(50, 90)**, **Event OnSpeedsChanged → Print String(Get Total Speed)**를 연결하고, 플레이해 `140.0`이 출력되는지 확인한다.
6. `PatrolPoints`(`TArray<FVector>`)를 추가하고 디테일 패널에서 `+`로 원소를 넣어 본다.
7. `BeginPlay`에 `TArray`, `TMap`, `TSet` 예제 코드를 넣고, 중단점을 찍어 `Total`이 `60`, `RifleAmmo`가 `30`인지 확인한다.
8. 생성자에 `check(VisualMesh != nullptr);`를, `BeginPlay`에 `ensureMsgf`와 `if (ensure(...))`를 넣는다. **Event BeginPlay → Set Speeds** 연결을 잠시 끊고 **Float Speed**를 `0`으로 바꿔 플레이해 Visual Studio가 멈추는지와 출력 로그의 기록을 확인한 뒤 값을 되돌린다.
9. 콘텐츠 브라우저에서 지금까지 만든 에셋의 이름이 16-5의 규칙에 맞는지 확인하고, 맞지 않는 것은 `F2`로 고친다.

Chapter 17에서는 `VisualMesh`처럼 액터에 붙는 컴포넌트를 여러 개 조립해, 리플렉션 지정자가 컴포넌트 포인터에 어떻게 쓰이는지 더 자세히 봅니다.

## 연습문제

### 1. 사라진 메시

어떤 학생이 액터 클래스에 `UStaticMeshComponent* ExtraMesh;`를 `UPROPERTY()` 없이 선언하고, 다른 곳에서 만든 메시 컴포넌트를 가리키게 했습니다. 처음에는 잘 되다가 플레이 몇 분 뒤 게임이 멈춥니다. 원인을 가비지 컬렉션과 연결해 두 문장 이내로 쓰세요.

<details>
<summary>정답</summary>

가비지 컬렉션은 `UPROPERTY`가 붙은 포인터만 "쓰고 있다"고 인식하므로, `ExtraMesh`가 가리키는 객체를 아무도 쓰지 않는 것으로 보고 지웠습니다. 포인터는 지워진 자리를 계속 가리키고 있다가 그 객체를 건드리는 순간 게임이 멈춥니다. 가비지 컬렉션은 주기적으로 돌기 때문에 증상이 몇 분 뒤에 나타납니다.

</details>

### 2. 칸이 사라졌다

`FloatSpeed`의 지정자를 `EditAnywhere`에서 `EditDefaultsOnly`로 바꾸고 빌드했더니 레벨에 놓은 `BP_FloatingActor`의 디테일 패널에서 **Float Speed** 칸이 사라졌습니다. 이 값은 이제 어디에서 바꿀 수 있는지, 그리고 레벨의 액터 세 개에 서로 다른 속도를 주려면 지정자를 무엇으로 해야 하는지 쓰세요.

<details>
<summary>정답</summary>

`BP_FloatingActor` 블루프린트 에디터의 **클래스 디폴트**에서 바꿀 수 있습니다. `EditDefaultsOnly`는 클래스 기본값만 고칠 수 있고 인스턴스에서는 보이지 않습니다. 액터마다 다른 값을 주려면 인스턴스에서 고칠 수 있는 `EditAnywhere`(또는 `EditInstanceOnly`)로 되돌립니다.

</details>

### 3. 이름 짓기

다음 이름을 언리얼 규칙에 맞게 고쳐 쓰세요. 이름만 쓰면 됩니다.

- 액터를 상속받은 클래스 `Enemy`
- 구조체 `ItemData`
- 참·거짓 멤버 변수 `IsDead`
- 적 캐릭터용 애니메이션 블루프린트 애셋 `EnemyAnim`
- 체력 표시용 위젯 블루프린트 애셋 `HealthBar`

<details>
<summary>정답</summary>

`AEnemy`, `FItemData`, `bIsDead`, `ABP_Enemy`, `WBP_HealthBar`. 앞의 셋은 C++ 접두사(액터 `A`, 구조체 `F`, `bool` 변수 `b`)이고 뒤의 둘은 에셋 접두사입니다. C++ 클래스 접두사는 어기면 빌드 오류가 나지만, 에셋 접두사는 팀의 약속이라 어겨도 오류는 나지 않습니다.

</details>

### 4. 탄약 찾기

다음 코드는 가끔 게임을 멈추게 합니다. 원인을 한 문장으로 쓰고, `Find`를 써서 멈추지 않게 고친 코드를 쓰세요.

```cpp
int32 Ammo = AmmoByWeapon[WeaponName];
```

<details>
<summary>정답</summary>

`WeaponName`이 맵에 없는 키일 때 `[키]`로 꺼내면 프로그램이 멈춥니다.

```cpp
int32 Ammo = 0;
if (int32* Found = AmmoByWeapon.Find(WeaponName))
{
	Ammo = *Found;
}
```

`Find`는 키가 없으면 `nullptr`을 돌려주므로 `if`로 걸러 낼 수 있습니다. `Contains`로 먼저 확인한 뒤 `[키]`로 꺼내도 됩니다.

</details>

### 5. check, ensure, if

다음 세 상황에 `check`, `ensure`, `if (IsValid(...))` 중 무엇이 맞는지 하나씩 고르고 이유를 한 문장씩 쓰세요.

1. 생성자에서 `CreateDefaultSubobject`로 방금 만든 `VisualMesh`가 비어 있지 않은지
2. 기획자가 디테일 패널에서 `PatrolPoints`를 하나도 넣지 않았는지
3. 총알이 맞힌 적 액터가 이미 파괴되었는지

<details>
<summary>정답</summary>

1. `check`. 내 코드가 반드시 만든 것이 비어 있다면 코드가 틀린 것이므로 바로 멈춰 고쳐야 합니다.
2. `ensure`. 값을 잘못 넣은 실수이지만 게임은 계속 돌 수 있으므로 기록만 남기고 `if (ensure(...))`로 위험한 줄을 건너뜁니다.
3. `if (IsValid(...))`. 적이 먼저 죽는 것은 플레이 중에 정상적으로 일어나는 일이라 어서트로 멈추면 안 됩니다.

</details>

---

[<< 이전 문서](./15-cpp-floating-actor.md) / [다음 문서 >>](./17-actor-component.md)

[상위 문서로 돌아가기](./README.md)
