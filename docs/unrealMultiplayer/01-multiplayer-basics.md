# Chapter 01 멀티플레이 기초

> 이 장은 언리얼 엔진 과정 Chapter 29를 마친 뒤 합니다. Chapter 29 끝 상태의 `Practice` 프로젝트를 그대로 열어 이어서 고치고, 언리얼 엔진 과정 Chapter 18의 `PLOG` 매크로와 Chapter 22·28에서 입력을 더한 순서(`IA_` 입력 액션 → `IMC_Default` → `BindAction`)를 씁니다.

## 학습 목표

- 클라이언트-서버 모델에서 서버와 클라이언트가 맡는 일을 구분하고, 판정을 서버에 두는 이유를 설명할 수 있다.
- 리슨 서버, 클라이언트, 데디케이티드 서버를 비교하고, 에디터에서 두 창으로 멀티플레이를 시험할 수 있다.
- `bReplicates`, `Replicated`, `GetLifetimeReplicatedProps`로 서버의 값을 클라이언트에 복제할 수 있다.
- Server·Client·NetMulticast RPC가 누가 불러서 어디서 실행되는지 구분하고, Reliable과 Unreliable을 골라 쓸 수 있다.
- 오너십이 없는 액터에서 Server RPC가 버려지는 이유를 설명할 수 있다.

## 본문

> 이 과정에서 "언리얼 엔진 과정 Chapter NN"은 앞 과정의 장을, 그냥 "Chapter NN"은 이 멀티플레이 과정의 장을 가리킵니다.

### 01-1 클라이언트-서버 모델

지금까지 만든 FPS 미니 게임은 컴퓨터 한 대에서 혼자 플레이했습니다. 캐릭터가 어디 있는지, 적의 체력이 얼마인지, 점수가 몇 점인지를 그 컴퓨터 하나만 알면 충분했습니다. 여러 사람이 각자의 컴퓨터로 같은 게임 세상에 들어오면 사정이 달라집니다. 누가 어디에 있고 누구의 체력이 얼마인지를 **모든 컴퓨터가 똑같이** 알아야 합니다.

컴퓨터마다 따로 계산하게 두면 결과가 어긋납니다. 내 화면에서는 적을 맞혔는데 상대 화면에서는 빗나간 일이 생기고, 두 사람이 같은 회복 아이템을 동시에 먹는 일도 생깁니다. 그래서 언리얼은 컴퓨터 한 대를 기준으로 정하는 **클라이언트-서버 모델**(Client-Server Model)을 씁니다. 기준이 되는 한 대가 **서버**(Server), 서버에 접속한 나머지가 **클라이언트**(Client)입니다.

| 역할 | 하는 일 | Practice에서의 예 |
|---|---|---|
| 서버 | 게임이 실제로 진행되는 곳. 모든 판정의 기준이 된다 | 총알이 맞았는지 판정하고, 체력을 줄이고, 점수를 올린다 |
| 클라이언트 | 서버에 접속한 플레이어의 컴퓨터. 입력을 서버에 보내고 서버가 알려 준 결과를 화면에 그린다 | 마우스 클릭을 "쏘고 싶다"는 요청으로 보내고, 줄어든 체력을 체력바에 그린다 |

서버는 화면 영상을 보내 주지 않습니다. "이 캐릭터가 여기 있고 이 변수 값이 얼마다"라는 **정보**만 보내고, 각 클라이언트가 그 정보로 자기 화면에 같은 장면을 그립니다. 그래서 각 컴퓨터에는 같은 캐릭터가 **복사본**(copy)으로 하나씩 있습니다. 두 사람이 플레이하면 서버에 캐릭터 두 개, 클라이언트에도 캐릭터 두 개가 있고, 서버의 것이 진짜, 클라이언트의 것은 진짜를 따라 그리는 복사본입니다.

데미지와 점수처럼 중요한 판정은 서버에서만 합니다. 클라이언트가 "내가 맞혔다", "내 체력은 100이다"라고 정할 수 있게 두면 조작된 프로그램으로 쉽게 속일 수 있습니다. 어떤 액터에 대해 최종 결정을 내릴 권한을 **오소리티**(Authority)라고 하고, 보통 서버가 가집니다.

멀티플레이 코드의 흐름은 대부분 다음 한 줄로 정리됩니다. 이 과정 내내 이 화살표를 기준으로 코드를 나눕니다.

```text
클라이언트 입력 → 서버에 요청(RPC) → 서버가 확인하고 판정 → 결과를 클라이언트에 복제 → 클라이언트가 화면에 반영
```

### 01-2 네트워크 모드 — 리슨 서버, 클라이언트, 데디케이티드 서버

실행 중인 게임 프로그램 하나가 네트워크에서 어떤 자리에 있는지를 **네트워크 모드**(Net Mode)라고 합니다. C++에서는 액터의 `GetNetMode()`가 이 값을 `ENetMode`로 돌려줍니다.

| 모드 | `ENetMode` 값 | 설명 |
|---|---|---|
| 스탠드얼론 | `NM_Standalone` | 혼자 플레이한다. 언리얼 엔진 과정에서 지금까지 쓴 방식 |
| 리슨 서버 | `NM_ListenServer` | 서버이면서 그 컴퓨터의 주인도 플레이어로 참가한다 |
| 클라이언트 | `NM_Client` | 서버에 접속한 참가자 |
| 데디케이티드 서버 | `NM_DedicatedServer` | 서버 역할만 한다. 화면도 플레이어도 없다 |

방을 만든 사람을 **호스트**(Host)라고 부릅니다. 리슨 서버에서는 호스트의 컴퓨터가 서버입니다. 셋을 나란히 놓으면 차이가 분명해집니다.

| 비교 | 리슨 서버 | 클라이언트 | 데디케이티드 서버 |
|---|---|---|---|
| 하는 일 | 서버 + 플레이어 한 명 | 플레이어 한 명 | 서버만 |
| 화면과 입력 | 있다 | 있다 | 없다. 창 없이 실행된다 |
| 판정 권한 | 있다 | 없다. 요청만 보낸다 | 있다 |
| 내 입력이 반영되는 시간 | 바로(지연 없음) | 서버까지 갔다 오는 시간만큼 늦다 | 해당 없음. 모든 플레이어가 클라이언트라 똑같이 늦다 |
| 어울리는 게임 | 친구끼리 방을 만드는 협동·소규모 게임 | 모든 참가자 | 회사가 서버를 운영하는 경쟁 게임 |
| 장점 | 서버 비용이 들지 않는다 | — | 호스트가 없어 공정하고, 누가 나가도 게임이 계속된다 |
| 단점 | 호스트가 나가면 판이 끝나고, 지연이 없는 호스트가 유리하다 | 늘 지연이 있다 | 서버 컴퓨터 운영 비용과 서버용 빌드가 필요하다 |

이 과정은 컴퓨터 한 대로도 시험하기 쉬운 리슨 서버로 실습합니다. 데디케이티드 서버는 Chapter 08에서 다시 다룹니다. 리슨 서버의 호스트는 서버이면서 플레이어이므로, 코드를 짤 때 "서버에서 실행되는 코드"가 호스트의 화면에도 영향을 준다는 점을 기억해 둡니다.

### 01-3 에디터에서 두 창으로 플레이하기

멀티플레이를 시험할 때마다 게임을 패키징해 컴퓨터 두 대에 깔 수는 없습니다. 컴퓨터가 한 대뿐이어도 에디터가 창을 여러 개 띄우고 서로 연결해 멀티플레이를 흉내 내 줍니다. 패키징하지 않고 에디터 안에서 바로 플레이하는 것을 **PIE**(Play In Editor)라고 부르며, 뒤 장에서 이 말을 계속 씁니다.

1. 언리얼 엔진 과정 Chapter 29를 마친 `Practice` 프로젝트를 연다. 플레이하던 레벨이 열려 있는지 확인한다.
2. 툴바의 재생 버튼 옆 점 세 개 메뉴를 연다.
3. **멀티플레이어 옵션**의 **플레이어 수**를 `2`로 바꾼다.
4. **넷 모드**를 **Play As Listen Server**로 바꾼다.
5. 같은 메뉴 위쪽의 **모드** 목록에서 **새 에디터 창(PIE)**을 고른다. 고르는 즉시 플레이가 시작되고, 다음부터는 재생 버튼을 누르면 이 방식으로 실행된다.

![재생 버튼 옆 메뉴의 플레이어 수, 넷 모드, 새 에디터 창(PIE)](./img/01-pie-listen-server-settings.png)

창이 두 개 뜹니다. 하나는 호스트(서버)이고 다른 하나는 클라이언트입니다. 창 제목에 서버 창은 `[NetMode: Server 0]`, 클라이언트 창은 `[NetMode: Client 1]`로 표시되니 먼저 확인해 둡니다. 두 창에 캐릭터가 하나씩 서 있고, 한 창에서 움직이면 다른 창에서도 그 캐릭터가 움직이면 성공입니다.

![서버 창과 클라이언트 창에 함께 보이는 두 캐릭터](./img/01-pie-two-windows.png)

| 설정 | 값 | 뜻 |
|---|---|---|
| 플레이어 수 | `2` | 플레이어 두 명분의 창을 띄운다. 3 이상도 된다 |
| 넷 모드 — Play Standalone | — | 창마다 혼자 플레이한다. 서로 연결되지 않는다. Chapter 06에서 세션을 시험할 때 쓴다 |
| 넷 모드 — Play As Listen Server | 이 과정의 기본 | 첫 창이 리슨 서버(호스트), 나머지 창이 클라이언트로 접속한다 |
| 넷 모드 — Play As Client | — | 보이지 않는 서버를 따로 띄우고 모든 창이 클라이언트로 접속한다. 데디케이티드 서버를 흉내 낼 때 쓴다 |
| 새 에디터 창(PIE) | 이 과정의 기본 | 창마다 따로 뜬다. **선택된 뷰포트**로 두면 첫 플레이어는 레벨 뷰포트 안에서 플레이한다 |

두 창을 오가며 시험할 때는 다음을 알아 두면 편합니다.

- 입력은 마지막으로 클릭한 창에만 들어갑니다. 다른 창을 조작하려면 그 창을 한 번 클릭합니다.
- 마우스가 창에 갇혀 있으면 `Shift + F1`로 풀고 다른 창을 클릭합니다.
- 두 창은 기본으로 에디터와 같은 프로그램 안에서 돌기 때문에 **출력 로그**(Output Log) 하나에 두 창의 로그가 섞여 찍힙니다. 어느 창의 로그인지 구분하는 방법은 01-4에서 만듭니다.
- 두 번째 캐릭터가 보이지 않거나 바닥 아래에 생기면 레벨에 **플레이어 스타트**(Player Start)를 하나 더 놓습니다. 두 플레이어가 같은 자리에 생기려다 겹치는 문제입니다.

#### 두 창에서 무엇이 어긋나는가

이제 언리얼 엔진 과정에서 만든 기능을 하나씩 해 보며, 어느 창에서 한 일이 어느 창에 보이는지 확인합니다. 아래는 클라이언트 창에서 조작했을 때의 결과입니다.

| 클라이언트 창에서 한 일 | 클라이언트 창 | 서버 창 | 이유 |
|---|---|---|---|
| 걷기, 점프 | 움직인다 | 같이 움직인다 | 캐릭터 무브먼트 컴포넌트가 이동 동기화를 이미 갖고 있다(Chapter 05에서 자세히) |
| 근접 공격(왼쪽 버튼) | 칼을 휘두른다 | 가만히 서 있다 | 몽타주 재생과 공격 판정이 누른 컴퓨터에서만 일어난다 |
| 적을 때리거나 쏘기 | 적이 번쩍이지 않는다 | 적이 멀쩡하다 | `ApplyDamage`를 클라이언트의 복사본에 불렀다. 폰은 서버가 아닌 곳에서 데미지를 받지 않으므로 `OnTakeAnyDamage`가 방송되지 않는다. 진짜 적은 서버에 있다 |
| 발사체 쏘기(`Use Hitscan` 끔) | 구체가 날아간다 | 아무것도 없다 | 발사체를 클라이언트에서만 스폰했고, 복제도 켜지 않았다 |
| 적에게 맞기 | 체력바가 그대로다 | — | 체력은 서버의 캐릭터에서 줄었는데 그 값이 클라이언트로 오지 않는다 |
| 적을 쓰러뜨려 점수 얻기 | 점수가 오르지 않는다 | — | 점수를 올리는 게임모드는 서버에만 있다 |

호스트 창에서 하면 결과가 조금 다릅니다. 호스트가 적을 쓰러뜨리면 적은 **두 창에서 함께** 사라집니다. 호스트가 서버이므로 진짜 적을 쓰러뜨렸고, 캐릭터는 복제되는 액터라 서버에서 사라진 것이 클라이언트에도 전해지기 때문입니다. 하지만 칼을 휘두르는 모습과 피격 플래시는 여전히 호스트 창에만 보입니다.

움직임만 맞고 나머지가 다 어긋나는 이유는 하나입니다. 언리얼 엔진 과정에서 만든 코드는 모두 "입력을 받은 컴퓨터에서 직접 처리한다"는 혼자 하는 게임의 방식으로 쓰였습니다. 이 과정은 이 표의 줄을 하나씩 01-1의 화살표 흐름으로 고쳐 나갑니다. 체력은 Chapter 02, 공격과 발사는 Chapter 03, 점수와 UI는 Chapter 07에서 고칩니다.

반대로 이미 멀티플레이에 맞게 동작하는 것도 있습니다. 언리얼 엔진 과정 Chapter 25에서 `AMyPlayerController`의 `BeginPlay`에 넣은 `IsLocalController()` 검사가 그 예입니다. 리슨 서버에는 플레이어 컨트롤러가 두 개 있습니다. 호스트 것과, 클라이언트가 접속하면서 서버에 생긴 클라이언트의 것입니다. 서버에 있는 클라이언트의 컨트롤러에서도 `BeginPlay`가 불리므로, 검사가 없으면 서버가 화면도 없는 남의 컨트롤러로 체력바를 만들려다 출력 로그에 오류를 남깁니다. 검사가 있으므로 각 창에 자기 체력바 하나씩만 뜹니다.

#### 지연을 주고 시험하기

에디터의 두 창은 같은 컴퓨터 안에서 연결되므로 지연이 거의 없습니다. 실제 인터넷에서는 요청이 서버까지 갔다 오는 데 수십~수백 밀리초가 걸리고, 그때 비로소 보이는 버그가 많습니다. 에디터는 일부러 지연과 패킷 손실을 넣는 **네트워크 에뮬레이션**(Network Emulation)을 제공합니다.

1. 재생 버튼 옆 점 세 개 메뉴에서 **고급 세팅**을 연다.
2. 위쪽 검색 칸에 `Emulation`을 입력한다. **멀티플레이어 옵션** 아래 네트워크 에뮬레이션 항목만 남는다.
3. **네트워크 에뮬레이션 활성화**(Enable Network Emulation)를 체크한다.
4. **네트워크 에뮬레이션 프로파일**을 **Bad**로 고르거나, **Custom**으로 두고 지연 값(밀리초)을 직접 넣는다.
5. 시험이 끝나면 체크를 끈다. 켜 둔 채로 다른 작업을 하면 원인 모를 끊김으로 착각하기 쉽다.

![네트워크 에뮬레이션 활성화와 프로파일](./img/01-network-emulation.png)

메뉴를 찾기 어렵다면 플레이 중에 콘솔(`` ` `` 키)에서 `NetEmulation.PktLag 300`을 입력해도 됩니다. 보내는 패킷마다 300밀리초 지연이 붙습니다. `NetEmulation.PktLag 0`으로 되돌립니다. 01-6의 실험에서 지연이 어떤 차이를 만드는지 직접 봅니다.

### 01-4 로그에 넷 모드 찍기

두 창을 띄우고 `PLOG`를 찍으면 출력 로그 하나에 두 창의 줄이 섞여 나옵니다. 같은 `AMyCharacter::BeginPlay` 줄이 여러 번 찍혀도 어느 것이 서버 창이고 어느 것이 클라이언트 창인지 알 수 없습니다. 멀티플레이 버그는 대부분 "서버에서는 되는데 클라이언트에서는 안 된다" 모양이므로, 로그마다 **이 줄을 찍은 프로그램의 넷 모드**를 붙여 두면 원인을 훨씬 빨리 찾습니다.

`MyCharacter.cpp`의 `#include` 줄들 아래에 넷 모드를 글자로 바꾸는 작은 함수를 하나 둡니다.

```cpp
// MyCharacter.cpp — #include 줄들 아래
static const TCHAR* GetNetModeText(ENetMode NetMode)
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

그리고 `AMyCharacter::BeginPlay`의 끝에 한 줄을 더합니다.

```cpp
// AMyCharacter::BeginPlay 끝
PLOG(Warning, TEXT("[%s] %s"), GetNetModeText(GetNetMode()), *GetName());
```

#### 코드 해석

- `GetNetMode()`는 이 액터가 속한 월드, 곧 이 줄을 실행하는 프로그램의 넷 모드를 돌려줍니다. 같은 캐릭터라도 서버 창에서 실행되면 `NM_ListenServer`, 클라이언트 창에서 실행되면 `NM_Client`입니다.
- `GetNetModeText`는 `ENetMode` 값을 `PLOG`에 넣을 글자로 바꿉니다. 클래스 멤버가 아니라 이 `.cpp` 안에서만 쓰는 도우미라서 `static`을 붙였습니다. 헤더는 고치지 않아도 됩니다.
- `default`는 네 값 말고 다른 값이 들어왔을 때를 대비한 줄입니다. 빼도 동작은 같지만 컴파일러가 "처리하지 않은 값이 있다"는 경고를 낼 수 있습니다.
- `PLOG`의 형식 문자열에서 `%s`에 `TCHAR*`는 그대로, `FString`은 앞에 `*`를 붙여 넘깁니다. 언리얼 엔진 과정 Chapter 18에서 본 규칙과 같습니다.

빌드하고 플레이어 수 2, 리슨 서버로 플레이합니다. 출력 로그에 `[ListenServer]`가 붙은 줄과 `[Client]`가 붙은 줄이 함께 찍히면 성공입니다. 줄 수를 세어 보면 플레이어 캐릭터 둘과 레벨의 적(`BP_Enemy`도 `AMyCharacter`의 자식입니다)이 **창마다 한 번씩** 찍혀 있습니다. 01-1에서 말한 "컴퓨터마다 같은 캐릭터의 복사본이 하나씩 있다"는 것을 로그로 확인한 셈입니다. 넷 모드를 **Play As Client**로 바꿔 다시 해 보면 `[Client]` 줄과 함께, 화면은 없지만 뒤에서 도는 서버의 `[DedicatedServer]` 줄이 찍힙니다.

같은 캐릭터가 각 컴퓨터에서 어떤 자격을 갖는지(내가 조종하는 것인지, 남의 것을 따라 그리는 것인지)를 찍는 **롤**(Role) 로그는 Chapter 04에서 만듭니다.

### 01-5 리플리케이션

01-3의 표에서 "체력바가 그대로다"는 서버의 값이 클라이언트로 오지 않아서였습니다. 서버의 상태를 클라이언트에 그대로 재현하는 일을 **리플리케이션**(Replication), 우리말로 **복제**라고 합니다. 복제는 두 단계로 켭니다. 먼저 **액터**를 복제 대상으로 만들고, 그다음 그 액터 안에서 맞춰야 할 **변수**를 고릅니다.

#### 액터 복제 — bReplicates

액터는 기본으로 복제되지 않습니다. 복제를 켜지 않은 액터를 서버에서 스폰하면 서버에만 생기고 클라이언트 화면에는 나타나지 않습니다. 01-3의 표에서 "발사체가 한 창에만 보인다"가 이 경우입니다.

| 켜는 곳 | 방법 |
|---|---|
| C++ | 생성자에서 `bReplicates = true;` |
| 블루프린트 | 클래스 디폴트의 **리플리케이트**(Replicates)에 체크 |

엔진이 만든 게임플레이 클래스 중에는 이미 복제가 켜진 것이 많아서, 무엇을 직접 켜야 하는지 구분해 두면 좋습니다.

| 클래스 | 복제 | Practice에서 |
|---|---|---|
| 캐릭터(`ACharacter`) | 이미 켜져 있다 | `AMyCharacter`, `BP_Enemy`는 따로 켜지 않아도 된다 |
| 플레이어 스테이트, 게임 스테이트 | 이미 켜져 있다 | `AMyPlayerState`의 점수 변수는 변수 복제만 더하면 된다(Chapter 07) |
| 플레이어 컨트롤러 | 서버와 그 플레이어의 클라이언트에만 있다 | 남의 컨트롤러는 내 컴퓨터에 없다(Chapter 04) |
| 게임모드 | 복제되지 않는다. **서버에만 있다** | 클라이언트에서 `GetAuthGameMode()`는 `nullptr`를 돌려준다 |
| 직접 만든 액터(`AActor` 자식) | 꺼져 있다 | `ADamageVolume`은 Chapter 02에서, `AMyProjectile`은 Chapter 03에서 직접 켠다 |

레벨에 미리 놓아 둔 액터는 복제를 켜지 않아도 모든 창에 보입니다. 각 프로그램이 같은 레벨 파일을 읽어 자기 복사본을 만들기 때문입니다. 하지만 서로 연결되어 있지는 않아서, 서버 창에서 `BP_Crate`를 부숴도 클라이언트 창의 상자는 그대로 남을 수 있습니다. "보인다"와 "맞춰진다"는 다른 이야기입니다.

#### 변수 복제 — Replicated와 GetLifetimeReplicatedProps

복제되는 액터라도 변수가 저절로 맞춰지지는 않습니다. 맞춰야 할 변수에 표시를 붙이고, 그 목록을 엔진에 알려야 합니다. 실험용으로 캐릭터에 탄약 수 `Ammo`를 하나 만들어 봅니다. 이 장의 실험 코드는 뒤 장과 겹치지 않으므로 마친 뒤 지워도 되고 남겨 두어도 됩니다.

```cpp
// MyCharacter.h — 클래스 안
public:
	virtual void GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const override;

private:
	UPROPERTY(Replicated)
	int32 Ammo = 3;
```

```cpp
// MyCharacter.cpp
#include "Net/UnrealNetwork.h"

void AMyCharacter::GetLifetimeReplicatedProps(TArray<FLifetimeProperty>& OutLifetimeProps) const
{
	Super::GetLifetimeReplicatedProps(OutLifetimeProps);

	DOREPLIFETIME(AMyCharacter, Ammo);
}
```

#### 코드 해석

- `UPROPERTY(Replicated)`는 이 변수를 복제 대상으로 표시합니다. 표시만으로는 아직 복제되지 않습니다.
- `GetLifetimeReplicatedProps`는 "이 클래스에서 복제할 변수 목록"을 엔진에 알려 주는 함수입니다. 엔진이 액터를 처음 복제할 때 한 번 불러 목록을 받아 갑니다.
- `Super::GetLifetimeReplicatedProps`를 먼저 부르는 줄은 빼면 안 됩니다. 부모인 `ACharacter`도 위치, 회전 같은 자기 변수를 이 목록에 넣기 때문입니다. 빼면 캐릭터 이동까지 맞지 않게 됩니다.
- `DOREPLIFETIME(클래스, 변수)` 한 줄이 변수 하나를 목록에 등록합니다. 복제할 변수가 늘면 이 줄을 하나씩 더합니다. `Replicated` 표시와 이 등록이 **둘 다** 있어야 복제됩니다.
- `DOREPLIFETIME` 매크로는 `Net/UnrealNetwork.h`에 있습니다. 이 `#include`를 빼면 "`DOREPLIFETIME`을 찾을 수 없다"는 컴파일 오류가 납니다.
- 캐릭터는 이미 복제되는 액터이므로 생성자에 `bReplicates = true;`를 쓰지 않았습니다. 직접 만든 `AActor` 자식이라면 생성자에 이 줄이 꼭 있어야 합니다.

복제는 한 방향입니다. 서버에서 `Ammo`를 바꾸면 **얼마 뒤** 모든 클라이언트의 같은 캐릭터에서 `Ammo`가 같은 값이 됩니다. 클라이언트에서 값을 바꾸면 그 클라이언트의 복사본만 바뀌고 서버로는 전달되지 않습니다. 엔진은 매 프레임 모든 변수를 보내지 않고, 액터마다 정해진 간격으로 **바뀐 변수만** 모아 보냅니다. 그래서 "바로"가 아니라 "얼마 뒤"입니다.

```text
서버에서 Ammo 변경 → 엔진이 바뀐 변수를 모아 전송 → 클라이언트의 복사본에 Ammo 덮어쓰기
클라이언트에서 Ammo 변경 → 그 클라이언트의 복사본만 바뀜 (서버는 모름)
```

### 01-6 RPC

복제는 서버에서 클라이언트로만 흐릅니다. 그런데 탄약을 쓰겠다는 결정은 클라이언트의 키보드에서 시작합니다. 클라이언트가 서버에게 "탄약을 쓰고 싶다"고 알릴 방법이 따로 필요합니다. 다른 컴퓨터에 있는 같은 액터의 함수를 실행해 달라고 요청하는 것을 **RPC**(Remote Procedure Call, 원격 프로시저 호출)라고 합니다. 평소의 함수 호출은 내 컴퓨터에서 실행되지만, RPC는 선언에 적은 다른 컴퓨터에서 실행됩니다.

| 종류 | 선언 | 주로 누가 부르나 | 어디서 실행되나 | 예 |
|---|---|---|---|---|
| Server RPC | `UFUNCTION(Server, ...)` | 액터를 소유한 클라이언트 | 서버 | 발사 요청, 상호작용 요청 |
| Client RPC | `UFUNCTION(Client, ...)` | 서버 | 그 액터를 소유한 클라이언트 한 곳 | 그 플레이어만 보는 알림, 결과 화면 |
| NetMulticast RPC | `UFUNCTION(NetMulticast, ...)` | 서버 | 서버와 모든 클라이언트 | 총성, 폭발 이펙트, 공격 몸짓 |

#### 탄약 실험 — 입력에서 Server RPC로

01-5의 `Ammo`를 키 하나로 줄여 봅니다. 언리얼 엔진 과정 Chapter 22에서 `IA_Attack`을 만든 것과 같은 순서입니다.

1. `콘텐츠/ThirdPerson/Input/Actions`에 입력 액션 `IA_UseAmmo`를 만든다. 값 타입은 `Digital (bool)` 그대로 둔다.
2. `IMC_Default`를 열어 매핑을 추가하고 `IA_UseAmmo`에 **T** 키를 연결한 뒤 저장한다.
3. 캐릭터 헤더의 `private:` 구역, 01-5에서 넣은 `Ammo` 아래에 입력 변수와 함수 다섯 개를 추가한다.

```cpp
// MyCharacter.h — private:
	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = Input, meta = (AllowPrivateAccess = "true"))
	UInputAction* UseAmmoAction;

	void UseAmmo();

	UFUNCTION(Server, Reliable)
	void Server_UseAmmo();

	UFUNCTION(NetMulticast, Unreliable)
	void Multicast_AmmoUsed();

	UFUNCTION(Client, Reliable)
	void Client_OutOfAmmo();
```

4. `SetupPlayerInputComponent`의 다른 `BindAction` 아래에 한 줄을 추가한다.

```cpp
// MyCharacter.cpp — SetupPlayerInputComponent
EnhancedInputComponent->BindAction(UseAmmoAction, ETriggerEvent::Started, this, &AMyCharacter::UseAmmo);
```

5. 함수 본문 네 개를 만든다. RPC 세 개는 이름 끝에 `_Implementation`을 붙여 정의한다.

```cpp
// MyCharacter.cpp
void AMyCharacter::UseAmmo()
{
	PLOG(Warning, TEXT("[%s] Ammo = %d"), GetNetModeText(GetNetMode()), Ammo);
	Server_UseAmmo();
}

void AMyCharacter::Server_UseAmmo_Implementation()
{
	if (Ammo <= 0)
	{
		Client_OutOfAmmo();
		return;
	}

	Ammo--;
	PLOG(Warning, TEXT("[%s] Ammo = %d"), GetNetModeText(GetNetMode()), Ammo);
	Multicast_AmmoUsed();
}

void AMyCharacter::Multicast_AmmoUsed_Implementation()
{
	PLOG(Warning, TEXT("[%s] %s"), GetNetModeText(GetNetMode()), *GetName());
}

void AMyCharacter::Client_OutOfAmmo_Implementation()
{
	PLOG(Warning, TEXT("[%s] Out of ammo"), GetNetModeText(GetNetMode()));
}
```

6. 빌드하고 `BP_ThirdPersonCharacter`의 디테일 패널에서 **Use Ammo Action**에 `IA_UseAmmo`를 지정한 뒤 컴파일, 저장한다.

#### 코드 해석

- `UseAmmo`는 입력에서 불리는 평범한 함수라 `T`를 누른 그 컴퓨터에서 실행됩니다. 여기서는 `Ammo`를 직접 줄이지 않고 지금 값을 찍은 뒤 서버에 요청만 보냅니다.
- `UFUNCTION(Server, Reliable)`이 붙은 `Server_UseAmmo`는 어디서 부르든 **서버에서** 실행됩니다. 부르는 쪽은 선언한 이름 `Server_UseAmmo()`를 그대로 쓰고, 실행될 내용은 엔진 규칙에 따라 `Server_UseAmmo_Implementation`이라는 이름의 함수에 적습니다. 엔진이 `Server_UseAmmo` 본문을 대신 만들어 "네트워크로 보내기"를 처리하기 때문에, 우리가 `Server_UseAmmo` 본문을 직접 쓰면 "이미 정의되어 있다"는 오류가 납니다.
- 헤더에는 `_Implementation`을 선언하지 않습니다. 엔진이 생성 코드에서 선언해 줍니다. 반대로 `.cpp`에서 `_Implementation` 이름에 오타가 있으면 "확인할 수 없는 외부 기호"라는 링크 오류가 납니다.
- `Server_UseAmmo_Implementation`은 서버에서 실행되므로 여기서 바꾼 `Ammo`가 진짜 값이고, 01-5의 복제로 모든 클라이언트에 전해집니다. 탄약이 없는지 확인하는 일도 서버가 합니다. 클라이언트가 보낸 요청을 그대로 믿지 않고 서버가 다시 확인하는 것이 멀티플레이 코드의 기본 습관입니다.
- `Multicast_AmmoUsed`는 서버가 부르면 서버와 모든 클라이언트에서 실행됩니다. "탄약을 썼다"는 소리나 이펙트를 모두에게 보여 줄 자리입니다. 한 번쯤 빠져도 게임 결과가 달라지지 않으므로 `Unreliable`로 했습니다.
- `Client_OutOfAmmo`는 서버가 부르면 이 캐릭터를 **소유한** 클라이언트 한 곳에서만 실행됩니다. "탄약이 없다"는 알림은 쏜 사람만 보면 되기 때문입니다.

#### 블루프린트에서 RPC 만들기

블루프린트에서도 같은 일을 할 수 있습니다. 커스텀 이벤트를 만든 뒤 디테일 패널의 **리플리케이트**(Replicates) 칸에서 **서버에서 실행**, **소유 클라이언트에서 실행**, **멀티캐스트** 중 하나를 고르고, **신뢰성**(Reliable) 체크로 Reliable을 정합니다. 이 과정은 C++로 진행하지만, 블루프린트에서 같은 이벤트가 보이면 같은 뜻으로 읽으면 됩니다.

#### 두 창에서 확인하기

플레이어 수 2, 리슨 서버로 플레이하고 **클라이언트 창**을 클릭한 뒤 `T`를 네 번 누릅니다. 출력 로그는 대략 다음 순서로 찍힙니다. 줄 앞의 `AMyCharacter::함수이름(줄번호)`는 생략했습니다.

| 누른 횟수 | 찍히는 줄 | 실행된 곳 |
|---|---|---|
| 1 | `UseAmmo [Client] Ammo = 3` | 클라이언트 |
| | `Server_UseAmmo_Implementation [ListenServer] Ammo = 2` | 서버 |
| | `Multicast_AmmoUsed_Implementation [ListenServer] ...` | 서버 |
| | `Multicast_AmmoUsed_Implementation [Client] ...` | 클라이언트 |
| 2 | `UseAmmo [Client] Ammo = 2` | 클라이언트. 서버가 줄인 값이 복제되어 왔다 |
| 3 | `UseAmmo [Client] Ammo = 1` | 클라이언트 |
| 4 | `UseAmmo [Client] Ammo = 0` | 클라이언트 |
| | `Client_OutOfAmmo_Implementation [Client] Out of ammo` | 소유 클라이언트 한 곳 |

두 번째로 누를 때 클라이언트 창에서 찍힌 값이 `2`이면 성공입니다. 클라이언트는 `Ammo`를 한 번도 직접 줄이지 않았는데 서버가 줄인 값을 받아 왔습니다. 네 번째의 `Out of ammo`가 `[Client]` 한 줄로만 찍히고 `[ListenServer]` 줄이 없으면 Client RPC도 성공입니다.

이번에는 **서버 창**을 클릭해 같은 실험을 합니다. 호스트 캐릭터의 `Ammo`는 따로 `3`에서 시작합니다. `UseAmmo`도 `Server_UseAmmo_Implementation`도 `[ListenServer]`로 찍히고, `Out of ammo`도 `[ListenServer]`로 찍힙니다. 호스트가 서버이므로 Server RPC는 네트워크를 거치지 않고 그 자리에서 실행되고, 호스트 캐릭터를 소유한 것도 호스트 자신이기 때문입니다. 호스트와 클라이언트가 **같은 코드**로 동작하도록 늘 Server RPC를 거쳐 부르는 것이 좋은 이유입니다.

두 가지를 더 바꿔 봅니다.

1. 01-3의 네트워크 에뮬레이션을 켜거나 콘솔에 `NetEmulation.PktLag 300`을 넣고, 클라이언트 창에서 `T`를 빠르게 두 번 누른다. 두 번째 줄에도 같은 값이 찍힐 수 있다. 첫 요청이 서버에 갔다가 줄어든 값이 돌아오기 전에 두 번째로 눌렀기 때문이다. 실험이 끝나면 지연을 0으로 되돌린다.
2. `UseAmmo`의 `Server_UseAmmo();` 줄을 `Ammo--;`로 바꿔 빌드하고 클라이언트 창에서 `T`를 누른다. 클라이언트 창의 로그에서는 값이 줄지만 서버 쪽 줄은 하나도 찍히지 않는다. 클라이언트의 복사본만 바뀌었고 서버는 모른다. 확인했으면 `Server_UseAmmo();`로 되돌린다.

#### 누가 불러서 어디서 실행되나

위 실험에서 본 대로 RPC가 실제로 어디서 실행되는지는 **누가 불렀는지**와 **그 액터를 누가 소유하는지**에 따라 달라집니다. 오너십은 01-8에서 자세히 보고, 우선 표로 정리합니다.

| 부른 곳 | Server RPC | Client RPC | NetMulticast RPC |
|---|---|---|---|
| 서버 | 서버에서 바로 실행(평범한 함수 호출과 같다) | 그 액터를 소유한 클라이언트에서 실행. 소유한 클라이언트가 없으면 서버에서 실행 | 서버와 모든 클라이언트에서 실행 |
| 그 액터를 소유한 클라이언트 | 서버에서 실행 | 부른 클라이언트에서만 실행 | 부른 클라이언트에서만 실행 |
| 소유하지 않은 클라이언트 | **버려진다**. 아무 일도 없다 | 부른 클라이언트에서만 실행 | 부른 클라이언트에서만 실행 |

표에서 두 가지를 기억합니다. 첫째, Client RPC와 NetMulticast RPC는 **서버가 부를 때만** 네트워크를 탑니다. 클라이언트가 부르면 자기 컴퓨터에서만 실행되는 평범한 함수가 됩니다. 둘째, Server RPC는 **자기가 소유한 액터에서만** 서버로 갑니다.

### 01-7 Reliable과 Unreliable, 리플리케이션과 RPC 고르기

RPC를 선언할 때는 `Reliable` 또는 `Unreliable` 중 하나를 반드시 적습니다. 인터넷에서는 보낸 패킷이 가끔 사라집니다. 사라졌을 때 다시 보낼지를 정하는 것이 이 지정자입니다.

| 비교 | Reliable | Unreliable |
|---|---|---|
| 전달 | 도착할 때까지 다시 보내 반드시 전달된다 | 네트워크가 혼잡하거나 패킷이 사라지면 빠질 수 있다 |
| 순서 | 같은 액터의 Reliable RPC끼리는 보낸 순서대로 실행된다 | 순서를 보장하지 않는다 |
| 비용 | 다시 보내기 위해 기록하고 기다리므로 통신량이 늘고, 하나가 늦으면 뒤의 것도 기다린다 | 가볍다 |
| 어울리는 것 | 빠지면 게임 결과가 달라지는 것: 발사 요청, 아이템 사용, 결과 화면 띄우기 | 빠져도 다음 것이 곧 오는 것, 꾸미기: 총성, 이펙트, 자주 보내는 조준 방향 |
| 주의 | `Tick`처럼 매 프레임 부르면 안 된다. 쌓인 Reliable RPC가 한도를 넘으면 그 클라이언트의 연결이 끊긴다 | 꼭 전달되어야 하는 일에 쓰면 가끔 동작하지 않는 버그가 된다 |

탄약 실험에서 `Server_UseAmmo`와 `Client_OutOfAmmo`는 빠지면 안 되므로 `Reliable`, `Multicast_AmmoUsed`는 빠져도 되므로 `Unreliable`로 했습니다. Chapter 03에서 만들 발사 요청 `Server_RequestFire`는 `Reliable`, 총성과 명중 이펙트를 모두에게 보여 주는 Multicast는 `Unreliable`이 됩니다.

리플리케이션과 RPC도 헷갈리기 쉽습니다. 기준은 **계속 같아야 하는 상태인가, 한 번 일어나는 사건인가**입니다.

| 도구 | 성격 | 늦게 들어온 사람은 | 예 |
|---|---|---|---|
| 리플리케이션 | 계속 같아야 하는 **상태** | 지금 값을 받는다 | 체력, 탄약, 점수, 문이 열렸는지 |
| RPC | 한 번 일어나는 **사건** | 이미 지나간 사건은 받지 못한다 | 발사 요청, 폭발 이펙트 재생, "탄약 없음" 알림 |

"문이 열렸다"를 Multicast로 보내면, 그 뒤에 접속한 사람이나 그 순간 멀리 있어 메시지를 받지 못한 사람의 화면에서는 문이 닫혀 있습니다. 문이 열려 있는지는 상태이므로 복제 변수로 두어야 합니다. 반대로 폭발 이펙트를 복제 변수로 두면, 값이 바뀐 것을 클라이언트가 알아챌 방법부터 만들어야 해서 번거롭습니다. 값이 바뀐 것을 알아채는 방법(RepNotify)은 Chapter 02에서 다룹니다.

### 01-8 오너십 — Server RPC가 버려지는 이유

탄약 실험의 Server RPC는 클라이언트 창에서도 서버 창에서도 잘 동작했습니다. 그런데 같은 방법으로 레벨에 놓인 문이나 `BP_Crate`에 `Server_Open` 같은 Server RPC를 만들어 클라이언트에서 부르면 아무 일도 일어나지 않습니다. 오류도 경고도 없이 조용히 사라집니다. 더 헷갈리는 것은 호스트 창에서 부르면 잘 된다는 점입니다. 이 버그는 **클라이언트 창에서만** 보입니다.

원인은 **오너십**(Ownership)입니다. 액터마다 **오너**(Owner)를 정할 수 있고, `GetOwner()`를 따라 올라가 어느 플레이어의 플레이어 컨트롤러에 닿으면 그 액터는 그 플레이어의 **연결**(Net Connection)이 소유한 것이 됩니다. 서버는 클라이언트에서 온 Server RPC를 받을 때 "이 연결이 이 액터의 주인인가"를 확인하고, 주인이 아니면 요청을 버립니다. 남이 내 캐릭터의 RPC를 대신 불러 내 캐릭터를 조종하지 못하게 막는 장치입니다.

```text
AMyProjectile ─Owner→ AMyCharacter ─Owner→ AMyPlayerController → 클라이언트의 연결   (클라이언트 소유)
BP_Crate      ─Owner→ 없음                                                          (아무도 소유하지 않음)
```

캐릭터의 오너는 빙의한 컨트롤러로 엔진이 정해 주고, 언리얼 엔진 과정 Chapter 28의 `FireProjectile`은 `SpawnParams.Owner = this;`로 발사체의 오너를 캐릭터로 정했습니다. 레벨에 놓은 액터는 오너가 없습니다.

| 액터 | 소유한 연결 | 그 클라이언트에서 부른 Server RPC |
|---|---|---|
| 내 `AMyPlayerController` | 나 | 서버로 간다 |
| 내가 빙의한 `AMyCharacter` | 나(컨트롤러를 거쳐) | 서버로 간다 |
| 내 `AMyPlayerState` | 나(컨트롤러를 거쳐) | 서버로 간다 |
| 남이 빙의한 캐릭터 | 다른 플레이어 | 버려진다 |
| `BP_Enemy` | 없음. AI 컨트롤러는 서버에만 있다 | 버려진다 |
| 레벨의 `BP_Crate`, 문, 함정 | 없음 | 버려진다 |

Server RPC가 동작하지 않을 때 가장 먼저 의심할 것이 오너십입니다. 주인 없는 액터와 상호작용하는 방법은 두 가지입니다.

| 방법 | 하는 일 | 어울리는 경우 |
|---|---|---|
| 내 캐릭터의 Server RPC로 요청 | 내 캐릭터에 `Server_Interact(AActor* Target)` 같은 RPC를 두고 "저 문을 열고 싶다"고 대상을 넘긴다. 서버에서 문을 연다 | 문, 상자, 버튼처럼 여럿이 함께 쓰는 액터. 대부분 이 방법을 쓴다 |
| 서버에서 오너를 정해 준다 | 서버가 `SetOwner(플레이어 컨트롤러)`로 그 액터의 주인을 정한다. 그 뒤로는 그 플레이어가 Server RPC를 부를 수 있다 | 주운 무기처럼 한 플레이어가 한동안 가지고 다니는 액터 |

어느 쪽이든 서버는 요청을 그대로 믿지 않고 거리가 너무 멀지 않은지, 이미 열린 문은 아닌지 같은 조건을 다시 확인합니다. 흐름은 01-1의 화살표에 오너십을 더해 기억합니다.

```text
내 입력 → 내 소유 액터의 Server RPC → 서버가 조건을 확인하고 판정 → 결과를 복제 또는 Multicast → 모든 창에 반영
```

#### 자주 하는 실수

| 증상 | 보이는 곳 | 원인 | 고치는 법 |
|---|---|---|---|
| 서버에서 바꾼 값이 클라이언트에서 그대로다 | 클라이언트 창 | `DOREPLIFETIME` 줄이 없거나 `Super::GetLifetimeReplicatedProps`를 부르지 않았다 | `GetLifetimeReplicatedProps`에 두 줄이 다 있는지 확인한다 |
| 서버에서 스폰한 액터가 클라이언트에 없다 | 클라이언트 창 | 액터의 `bReplicates`가 꺼져 있다 | 생성자에 `bReplicates = true;`를 넣는다 |
| 빌드가 링크 오류로 실패한다 | — | `_Implementation` 이름에 오타가 있거나, 선언한 RPC 이름으로 본문을 직접 썼다 | `.cpp`에는 `이름_Implementation`만 정의한다 |
| Server RPC가 호스트에서는 되는데 클라이언트에서는 안 된다 | 클라이언트 창 | 클라이언트가 소유하지 않은 액터에서 불렀다 | 내 캐릭터의 Server RPC를 거치거나 서버에서 `SetOwner`를 한다 |
| Client RPC나 Multicast가 다른 창에서 실행되지 않는다 | 다른 창 | 클라이언트에서 불렀다. 클라이언트가 부르면 자기 컴퓨터에서만 실행된다 | 서버에서 부르도록 Server RPC 안으로 옮긴다 |
| 피해를 서버에서 주도록 고쳤더니 피격 플래시와 체력바가 서버 창에서만 바뀐다 | 클라이언트 창 | `OnTakeAnyDamage`는 `ApplyDamage`가 불린 컴퓨터, 곧 서버에서만 방송된다 | 클라이언트 화면 갱신은 복제 변수의 알림(Chapter 02)이나 Multicast(Chapter 03)로 한다 |

### 01-9 따라하기 — 두 창으로 복제와 RPC 확인

1. 언리얼 엔진 과정 Chapter 29를 마친 `Practice` 프로젝트를 연다.
2. 재생 버튼 옆 점 세 개 메뉴에서 플레이어 수 `2`, 넷 모드 **Play As Listen Server**, **새 에디터 창(PIE)**으로 정하고 플레이한다.
3. 이동은 두 창에 함께 보이고, 클라이언트 창의 근접 공격과 발사는 서버 창에 보이지 않는 것을 확인한다.
4. `MyCharacter.cpp`에 `GetNetModeText`를 만들고 `BeginPlay` 끝에서 넷 모드와 이름을 `PLOG`로 찍는다.
5. 다시 플레이해 `[ListenServer]` 줄과 `[Client]` 줄이 캐릭터마다 한 번씩 찍히는 것을 확인한다.
6. 캐릭터 헤더에 `UPROPERTY(Replicated) int32 Ammo = 3;`과 `GetLifetimeReplicatedProps` 선언을 넣고, `.cpp`에 `Net/UnrealNetwork.h`를 포함해 `DOREPLIFETIME(AMyCharacter, Ammo);`로 등록한다.
7. `IA_UseAmmo`를 만들어 `IMC_Default`에서 **T** 키에 연결하고, 헤더에 `UseAmmoAction`, `UseAmmo`, `Server_UseAmmo`, `Multicast_AmmoUsed`, `Client_OutOfAmmo`를 선언한다.
8. `SetupPlayerInputComponent`에 `UseAmmoAction`을 `Started`로 바인딩하고, 함수 본문과 RPC 세 개의 `_Implementation`을 만든다.
9. 빌드하고 `BP_ThirdPersonCharacter`의 **Use Ammo Action**에 `IA_UseAmmo`를 지정한다.
10. 클라이언트 창에서 `T`를 네 번 눌러, 두 번째 값이 `2`로 찍히고 마지막에 `Out of ammo`가 `[Client]`로만 찍히는지 확인한다.
11. 서버 창에서 같은 실험을 해 모든 줄이 `[ListenServer]`로 찍히는지 확인한다.
12. 콘솔에 `NetEmulation.PktLag 300`을 넣고 클라이언트 창에서 `T`를 빠르게 두 번 눌러 값이 늦게 오는 것을 본 뒤 `NetEmulation.PktLag 0`으로 되돌린다.
13. `UseAmmo`에서 `Server_UseAmmo();`를 `Ammo--;`로 바꿔 서버 쪽 로그가 찍히지 않는 것을 확인하고 되돌린다.

지금은 에디터가 두 창을 자동으로 연결해 주었습니다. Chapter 02부터 Chapter 05까지는 이렇게 에디터의 두 창으로 체력, 전투, 이동을 네트워크에 맞게 고칩니다. 다른 컴퓨터의 친구가 내가 만든 방을 찾아 들어오게 하는 방법은 그다음 Chapter 06에서 세션으로 만듭니다.

## 연습문제

### 1. 클라이언트에서 직접 바꾼 탄약

`UseAmmo`를 `Ammo--;` 한 줄로 바꾸고 클라이언트 창에서 `T`를 한 번 눌렀습니다. 클라이언트 창과 서버 창에서 그 캐릭터의 `Ammo`가 각각 얼마인지 쓰고, 그 뒤 서버에서 이 캐릭터의 `Ammo`가 바뀌면 클라이언트의 값은 어떻게 되는지 한 문장으로 쓰세요. 처음 값은 `3`입니다.

<details>
<summary>정답</summary>

클라이언트 창은 `2`, 서버 창은 `3`입니다. 클라이언트에서 바꾼 값은 서버로 가지 않기 때문입니다. 그 뒤 서버에서 값이 바뀌면 서버의 새 값이 복제되어 클라이언트가 직접 바꾼 값을 덮어씁니다.

</details>

### 2. 문이 열리지 않는 창

레벨에 놓은 문 블루프린트에 Server RPC `Server_Open`을 만들고, 플레이어가 문 앞에서 `E`를 누르면 문의 `Server_Open`을 부르게 했습니다. 호스트 창에서는 문이 열리는데 클라이언트 창에서는 열리지 않습니다. 원인을 오너십으로 한 문장 쓰고, 고치는 방법을 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

레벨에 놓은 문은 오너가 없어 클라이언트의 연결이 소유하지 않으므로, 클라이언트에서 부른 Server RPC를 서버가 버립니다. 호스트에서는 서버가 직접 부르는 것이라 그대로 실행됩니다. 내 캐릭터에 `Server_Interact(AActor* Target)` 같은 Server RPC를 두고 문을 대상으로 넘겨 서버에서 문을 열게 고칩니다.

</details>

### 3. Out of ammo는 어느 창에

탄약 실험에서 이번에는 **호스트**가 서버 창에서 `T`를 네 번 눌렀습니다. 네 번째에 `Client_OutOfAmmo_Implementation` 줄이 몇 번, 어떤 넷 모드로 찍히는지 쓰고 이유를 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

`[ListenServer]`로 한 번 찍힙니다. Client RPC는 그 액터를 소유한 클라이언트에서 실행되는데, 호스트 캐릭터를 소유한 것은 호스트 자신이고 호스트가 곧 서버이기 때문입니다. 클라이언트 창에는 찍히지 않습니다.

</details>

### 4. Reliable 고르기

다음 세 RPC에 `Reliable`과 `Unreliable` 중 무엇을 붙일지 쓰고 이유를 한 줄씩 쓰세요.

- (가) 클라이언트가 서버에 보내는 발사 요청
- (나) 서버가 모두에게 보내는 총성 재생
- (다) 클라이언트가 `Tick`마다 서버에 보내는 조준 방향

<details>
<summary>정답</summary>

- (가) `Reliable`. 빠지면 눌렀는데 총이 나가지 않는 버그가 됩니다.
- (나) `Unreliable`. 한 번 빠져도 게임 결과가 달라지지 않는 꾸미기입니다.
- (다) `Unreliable`. 다음 프레임에 새 값이 곧 오므로 하나 빠져도 괜찮고, 매 프레임 `Reliable`로 보내면 쌓인 요청이 한도를 넘어 연결이 끊길 수 있습니다.

</details>

### 5. 한 창에서만 번쩍이는 캐릭터

Chapter 03을 미리 따라 해 발사를 Server RPC로 옮겼습니다. 호스트가 클라이언트 캐릭터를 쏘면 맞은 캐릭터의 피격 플래시가 서버 창에서는 보이는데 클라이언트 창에서는 보이지 않습니다. 플래시는 언리얼 엔진 과정 Chapter 29처럼 `OnTakeAnyDamage`에 등록한 `HandleHitFlash`에서 켭니다. 왜 서버 창에서만 보이는지 쓰고, 고치려면 리플리케이션과 RPC 중 무엇을 쓰면 좋은지 한 문장으로 쓰세요.

<details>
<summary>정답</summary>

이제 `ApplyDamage`가 서버에서만 불리므로 `OnTakeAnyDamage`도 서버의 캐릭터에서만 방송되고, 클라이언트의 복사본에서는 `HandleHitFlash`가 불리지 않습니다. 맞았다는 것은 한 번 일어나는 사건이므로 서버가 NetMulticast RPC로 모든 창에 플래시를 켜게 합니다. 체력바처럼 계속 맞아야 하는 값은 복제 변수와 그 알림으로 고칩니다(Chapter 02).

</details>

---

... / [다음 문서 >>](./02-health-replication.md)

[상위 문서로 돌아가기](./README.md)
