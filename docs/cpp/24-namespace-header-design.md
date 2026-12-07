# Chapter 24 네임스페이스와 헤더 설계

## 학습 목표

- 네임스페이스를 정의해 이름 충돌을 막고 `::`로 이름을 지정해 쓸 수 있다.
- `using` 선언과 `using namespace`의 차이를 설명하고 헤더에 `using namespace`를 쓰면 안 되는 이유를 예제로 보일 수 있다.
- 중첩 네임스페이스와 네임스페이스 별칭으로 긴 이름을 정리할 수 있다.
- 이름 없는 네임스페이스로 한 파일 안에서만 쓰는 이름을 숨길 수 있다.
- 헤더에 넣어도 되는 것과 안 되는 것을 단일 정의 규칙으로 설명할 수 있다.
- `inline` 함수와 `inline` 변수를 헤더에 정의할 수 있다.
- 스스로 컴파일되는 헤더를 만들고 전방 선언으로 헤더 사이의 순환 포함을 풀 수 있다.
- 추가 포함 디렉터리를 설정해 헤더를 폴더로 나눌 수 있다.
- 컴파일 오류와 링크 오류(LNK2019, LNK2005)를 구분해 원인을 찾을 수 있다.

## 본문

### 24-1 이름이 겹치는 문제

프로그램이 커지면 소리를 맡는 코드와 화면을 맡는 코드를 다른 파일에 나누어 씁니다. 두 파일을 다른 사람이 만들면 같은 이름이 생기기 쉽습니다. 둘 다 시작할 때 부르는 함수에 `Init`이라는 이름을 붙이는 식입니다.

`Audio.cpp`와 `Render.cpp`가 각각 `void Init()`을 정의한 프로젝트를 빌드해 봅니다. 코드 블록 첫 줄의 주석이 파일 이름입니다.

```cpp
// Audio.cpp
#include <iostream>
using namespace std;

void Init()
{
    cout << "소리 장치 준비" << endl;
}
```

```cpp
// Render.cpp
#include <iostream>
using namespace std;

void Init()
{
    cout << "화면 준비" << endl;
}
```

```cpp
// main.cpp
void Init();

int main()
{
    Init();
    return 0;
}
```

**빌드 결과**

```text
Render.obj : error LNK2005: "void __cdecl Init(void)" (?Init@@YAXXZ)이(가) Audio.obj에 이미 정의되어 있습니다.
CppStudy.exe : fatal error LNK1169: 여러 번 정의된 기호가 있습니다.
```

- 세 `.cpp` 파일은 따로 컴파일되므로 컴파일은 모두 성공합니다.
- 링크할 때 `Audio.obj`와 `Render.obj`가 둘 다 `Init`의 정의를 가지고 있습니다. C에서 본 LNK2005 "이미 정의되어 있습니다"입니다. 링커는 `main`이 부른 `Init`을 어느 쪽과 이어야 할지 정할 수 없습니다.
- 링크가 된다 해도 `Init();` 한 줄만 보고는 소리 쪽인지 화면 쪽인지 사람도 알 수 없습니다.

두 헤더가 같은 이름의 구조체 `struct Config`를 정의해도 마찬가지입니다. 두 헤더를 함께 포함하는 `.cpp`에서 컴파일 오류 C2011 "형식 재정의"가 납니다.

C에는 이름을 묶는 문법이 없어서 이름 앞에 모듈 이름을 붙였습니다.

```c
void audio_init(void);
void render_init(void);
```

| 접두사 방식의 문제 | 예 |
|---|---|
| 모듈 안에서 자기 함수를 부를 때도 접두사를 매번 적는다 | `audio_init` 안에서 `audio_play` |
| 규칙을 지키는지는 사람이 확인해야 한다 | 한 사람이 `snd_play`라고 쓰면 깨진다 |
| 이름이 길어진다 | `game_ui_draw_hp_bar` |

C++은 이름을 묶는 일을 문법으로 해결합니다. 그것이 네임스페이스입니다.

### 24-2 네임스페이스 만들기

**네임스페이스**는 이름을 담는 구역입니다. `namespace 이름 { ... }` 블록 안에 선언한 함수, 변수, 클래스는 그 구역에 속합니다. 구역이 다르면 같은 이름이 있어도 충돌하지 않습니다. 구역 밖에서는 `구역이름::이름`으로 부릅니다. `::`는 Chapter 01에서 `std::cout`을 쓸 때 본 범위 지정 연산자입니다.

```text
namespace audio      ← 구역 이름
{
    void Init();     ← audio 구역에 속한 Init, 밖에서는 audio::Init
}
```

네임스페이스 블록은 여러 번 열 수 있습니다. 같은 이름의 블록을 다시 열면 같은 구역에 이름이 더해집니다. 그래서 헤더에서 `namespace audio { ... }`로 선언하고, 소스 파일에서 같은 구역을 다시 열어 정의를 적습니다. 24-1의 프로젝트를 이렇게 고칩니다.

```cpp
// Audio.h
#pragma once
#include <string>

namespace audio
{
    void Init();
    void Play(const std::string& sound);
}
```

```cpp
// Audio.cpp
#include "Audio.h"
#include <iostream>
using namespace std;

namespace audio
{
    void Init()
    {
        cout << "소리 장치 준비" << endl;
        Play("Startup");
    }

    void Play(const string& sound)
    {
        cout << sound << " 재생" << endl;
    }
}
```

```cpp
// Render.h
#pragma once

namespace render
{
    struct Config
    {
        int width;
        int height;
    };

    void Init(const Config& config);
}
```

```cpp
// Render.cpp
#include "Render.h"
#include <iostream>
using namespace std;

void render::Init(const Config& config)
{
    cout << "화면 준비 " << config.width << "x" << config.height << endl;
}
```

```cpp
// main.cpp
#include "Audio.h"
#include "Render.h"

int main()
{
    render::Config screen{ 1280, 720 };

    audio::Init();
    render::Init(screen);
    audio::Play("BGM_Town");
    return 0;
}
```

**실행 결과**

```text
소리 장치 준비
Startup 재생
화면 준비 1280x720
BGM_Town 재생
```

- `audio::Init`과 `render::Init`은 이름이 같아도 다른 함수입니다. 컴파일러와 링커는 구역 이름까지 합친 전체 이름으로 함수를 구분하므로 LNK2005가 사라졌습니다.
- 같은 구역 안의 코드는 구역 이름 없이 서로를 부릅니다. `audio::Init` 안의 `Play("Startup")`이 그렇습니다.
- 구조체도 구역에 넣을 수 있습니다. 밖에서 타입을 적을 때도 `render::Config`처럼 구역 이름을 붙입니다. 함수, 변수, 상수, 클래스, `enum class`, 타입 별칭을 모두 넣을 수 있습니다.
- 네임스페이스 블록의 닫는 중괄호 뒤에는 세미콜론을 붙이지 않습니다. 이 과정은 블록 안의 코드를 한 단계 들여 씁니다.

소스 파일에서 정의를 적는 모양은 두 가지입니다.

| 정의 모양 | 예 | 특징 |
|---|---|---|
| 블록을 다시 열어 정의 | `namespace audio { void Init() { ... } }` | 여러 함수를 한 블록에 모은다 |
| 한정된 이름으로 정의 | `void render::Init(const Config& config) { ... }` | Chapter 11의 `Player::TakeDamage`와 같은 모양 |

`render::Init`처럼 구역 이름을 붙인 이름을 **한정된 이름**이라고 합니다. 한정된 이름으로 정의한 함수의 본문은 구역 안으로 취급되므로, 매개변수의 `Config`를 `render::` 없이 적었습니다. 이 모양은 구역 안에 선언된 이름만 정의할 수 있어서, `void render::Inti(...)`처럼 이름을 잘못 적으면 컴파일 오류 C2039 "'Inti': 'render'의 멤버가 아닙니다"로 바로 알려 줍니다.

### 24-3 `std`의 정체

Chapter 01부터 써 온 `std::cout`의 `std`도 네임스페이스입니다. C++ 표준 라이브러리는 모든 이름을 `std`라는 구역 안에 정의합니다. `cout`, `endl`, `string`, `vector`, `sort`, `unique_ptr`이 전부 `std` 구역의 이름입니다. 표준 라이브러리는 `max`, `count` 같은 흔한 이름을 많이 쓰므로, 프로그래머가 만든 이름과 겹치지 않게 한 구역에 모아 둔 것입니다.

`using namespace std;` 없이 모든 이름에 `std::`를 붙여 쓰면 다음과 같습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

int main()
{
    std::vector<std::string> party = { "Bora", "Arin", "Dain" };

    std::sort(party.begin(), party.end());

    for (const std::string& name : party)
    {
        std::cout << name << std::endl;
    }
    std::cout << "큰 공격력: " << std::max(15, 22) << std::endl;
    return 0;
}
```

**실행 결과**

```text
Arin
Bora
Dain
큰 공격력: 22
```

- `std::vector<std::string>`처럼 템플릿 인자로 쓰는 타입에도 `std::`가 붙습니다.
- `party.begin()`처럼 객체의 멤버 함수는 객체 이름으로 부르므로 `std::`를 붙이지 않습니다.
- `#include <vector>`는 `std` 구역에 `vector`를 선언한 헤더를 가져옵니다. 헤더를 포함해야 구역 안에 그 이름이 생깁니다.

Chapter 01의 `using namespace std;`는 이 `std::`를 생략하게 해 주는 줄이었습니다.

### 24-4 `using` 선언과 `using namespace`

구역 이름을 생략하는 방법은 두 가지입니다.

| 문법 | 이름 | 하는 일 |
|---|---|---|
| `using std::cout;` | **`using` 선언** | 이름 하나를 구역 이름 없이 쓰게 한다 |
| `using namespace std;` | **`using` 지시문** | 구역 안의 모든 이름을 구역 이름 없이 쓰게 한다 |

`using` 지시문은 흔히 "`using namespace`"라고 부릅니다. 모든 이름을 들여오면 그 가운데 하나가 내가 만든 이름과 겹칠 수 있습니다. 처치한 몬스터 수를 세는 전역 변수에 `count`라는 이름을 붙여 봅니다. 표준 라이브러리에는 개수를 세는 함수 `std::count`가 있습니다.

```cpp
#include <iostream>
using namespace std;

int count = 0;

int main()
{
    count++;
    cout << "처치 수: " << count << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(8): error C2872: 'count': 모호한 기호입니다.
main.cpp(4): note: 'int count'일 수 있습니다.
main.cpp(8): note: 또는       'count'
main.cpp(9): error C2872: 'count': 모호한 기호입니다.
main.cpp(4): note: 'int count'일 수 있습니다.
main.cpp(9): note: 또는       'count'
```

- C2872 "모호한 기호입니다"는 `count`라는 이름이 두 개 보여서 어느 것인지 정할 수 없다는 뜻입니다. `note` 줄이 두 후보를 알려 줍니다.
- `<iostream>`만 포함했는데도 `std::count`가 보입니다. 표준 헤더는 안에서 다른 표준 헤더를 포함하기도 해서, 어떤 이름이 딸려 오는지 미리 알기 어렵습니다.

고치는 방법은 세 가지입니다.

| 방법 | 코드 |
|---|---|
| 전역 구역의 이름이라고 밝힌다 | `::count++;` |
| `using namespace std;` 대신 필요한 이름만 선언한다 | `using std::cout;` `using std::endl;` |
| 겹치지 않는 이름으로 바꾼다 | `int killCount = 0;` |

앞에 아무것도 없는 `::count`는 어느 네임스페이스에도 속하지 않은 이름을 뜻합니다. 네임스페이스 밖에 선언한 이름은 이름 없는 **전역 네임스페이스**에 속합니다. 두 번째 방법으로 고친 프로그램입니다.

```cpp
#include <iostream>
#include <string>
using std::cout;
using std::endl;

int count = 0;

int main()
{
    std::string name = "Arin";

    count++;
    cout << name << " 처치 수: " << count << endl;
    return 0;
}
```

**실행 결과**

```text
Arin 처치 수: 1
```

`cout`과 `endl`만 들여왔으므로 `std::count`는 보이지 않고 충돌도 없습니다. 선언하지 않은 `string`은 여전히 `std::string`으로 적습니다.

두 문법 모두 적은 자리의 범위에만 적용됩니다. 함수 본문 안에 `using namespace std;`를 적으면 그 함수 안에서만 `std::` 없이 쓸 수 있고, 다른 함수에는 영향이 없습니다.

| | `using std::cout;` | `using namespace std;` |
|---|---|---|
| 들여오는 이름 | 적은 이름 하나 | 구역 안의 모든 이름 |
| 충돌 가능성 | 적은 이름만 확인하면 된다 | 표준 라이브러리 전체와 겹칠 수 있다 |
| 효과 범위 | 적은 자리의 범위 | 적은 자리의 범위 |

### 24-5 헤더에서 `using namespace`를 쓰면

`#include`는 헤더의 내용을 그 자리에 그대로 붙여 넣습니다. 헤더에 `using namespace std;`가 있으면 그 줄도 함께 붙여 넣어집니다. 다른 사람이 만든 `GameText.h`를 가져와 제목을 출력하려고 합니다. 이 헤더에는 `using namespace std;`가 들어 있습니다. `main.cpp`는 `std::`를 꼬박꼬박 붙여 쓰고 전역 변수 `count`를 씁니다.

```cpp
// GameText.h
#pragma once
#include <iostream>
#include <string>
using namespace std;

void PrintTitle(const string& title);
```

```cpp
// GameText.cpp
#include "GameText.h"

void PrintTitle(const string& title)
{
    cout << "=== " << title << " ===" << endl;
}
```

```cpp
// main.cpp
#include <iostream>
#include "GameText.h"

int count = 0;

int main()
{
    PrintTitle("Dungeon");
    count++;
    std::cout << "처치 수: " << count << std::endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(10): error C2872: 'count': 모호한 기호입니다.
main.cpp(5): note: 'int count'일 수 있습니다.
main.cpp(10): note: 또는       'count'
main.cpp(11): error C2872: 'count': 모호한 기호입니다.
main.cpp(5): note: 'int count'일 수 있습니다.
main.cpp(11): note: 또는       'count'
```

`main.cpp` 어디에도 `using namespace std;`가 없는데 24-4와 같은 C2872가 납니다. 컴파일러가 실제로 읽는 `main.cpp`는 헤더를 펼친 다음 모양이기 때문입니다.

```text
main.cpp를 펼친 모양
... <iostream>, <string>의 내용 ...
using namespace std;                    ← GameText.h에서 옴
void PrintTitle(const string& title);
int count = 0;
int main() { ... count++; ... }         ← std::count와 충돌
```

- 헤더를 쓰는 사람은 헤더 안에 무엇이 있는지 모르고 포함하는 경우가 많습니다. 자기 코드에는 잘못이 없는데 오류가 나므로 원인을 찾기 어렵습니다.
- `using` 지시문을 취소하는 문법은 없습니다. 헤더 하나가 수십 개의 `.cpp`에 포함되면 영향이 프로젝트 전체로 퍼집니다.

헤더에서는 `std::`를 그대로 적고, `using namespace std;`는 `.cpp`로 옮깁니다. `main.cpp`는 그대로 둡니다.

```cpp
// GameText.h
#pragma once
#include <string>

void PrintTitle(const std::string& title);
```

```cpp
// GameText.cpp
#include "GameText.h"
#include <iostream>
using namespace std;

void PrintTitle(const string& title)
{
    cout << "=== " << title << " ===" << endl;
}
```

**실행 결과**

```text
=== Dungeon ===
처치 수: 1
```

- `GameText.h`는 출력을 하지 않으므로 `<iostream>`도 `.cpp`로 옮겼습니다. 헤더에는 그 헤더의 선언에 필요한 것만 포함합니다.
- `.cpp`의 `using namespace std;`는 모든 `#include` 줄 아래에 적습니다. 위에 적으면 그 아래에 포함되는 헤더의 내용에도 적용됩니다.

이 과정은 지금부터 다음 규칙을 따릅니다.

| 파일 | `using namespace std;` | 표준 라이브러리 이름 |
|---|---|---|
| 헤더 `.h` | 쓰지 않는다 | `std::string`, `std::vector<int>`처럼 `std::`를 붙인다 |
| 소스 `.cpp` | 모든 `#include` 아래에 써도 된다 | `string`, `vector<int>`처럼 쓸 수 있다 |

### 24-6 중첩 네임스페이스와 별칭

네임스페이스 안에 네임스페이스를 둘 수 있습니다. 게임 전체를 `game`으로 묶고, 그 안에서 화면 표시를 맡는 코드를 `ui`로 다시 묶는 식입니다. 밖에서는 `game::ui::DrawHpBar`처럼 바깥 구역부터 차례로 적습니다.

`namespace game::ui { ... }`라고 한 줄로 쓰면 `namespace game { namespace ui { ... } }`와 같은 뜻입니다. 이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

구역 이름이 길면 **네임스페이스 별칭**으로 짧은 이름을 붙입니다. Chapter 12에서 적은 `namespace fs = std::filesystem;`이 이 문법입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

namespace game
{
    const int BarWidth = 10;

    namespace ui
    {
        void DrawHpBar(const string& name, int hp, int maxHp)
        {
            int filled = hp * BarWidth / maxHp;

            cout << name << " [" << string(filled, '#') << string(BarWidth - filled, '-') << "] ";
            cout << hp << "/" << maxHp << endl;
        }
    }
}

namespace game::ui
{
    void PrintTitle(const string& title)
    {
        cout << "=== " << title << " ===" << endl;
    }
}

int main()
{
    namespace ui = game::ui;

    ui::PrintTitle("Battle");
    game::ui::DrawHpBar("Arin", 120, 120);
    ui::DrawHpBar("Bora", 45, 90);
    return 0;
}
```

**실행 결과**

```text
=== Battle ===
Arin [##########] 120/120
Bora [#####-----] 45/90
```

- `game::ui::DrawHpBar`는 "`game` 안의 `ui` 안의 `DrawHpBar`"입니다. `string(filled, '#')`는 `'#'`를 `filled`개 이어 붙인 문자열을 만듭니다.
- 안쪽 구역 `ui`의 코드는 바깥 구역의 `BarWidth`를 구역 이름 없이 씁니다. 블록 안에서 바깥 블록의 변수가 보이는 것과 같습니다.
- `namespace game::ui { ... }`는 이미 있는 `game::ui` 구역을 다시 열어 `PrintTitle`을 더했습니다.
- 별칭 `ui`는 새 구역이 아니라 `game::ui`에 붙인 다른 이름입니다. `main` 안에 적었으므로 `main` 안에서만 쓸 수 있습니다.

| 문법 | 뜻 |
|---|---|
| `namespace a { namespace b { } }` | `a` 안에 `b`를 만든다 |
| `namespace a::b { }` | 위와 같다, C++17 |
| `namespace 별칭 = a::b;` | `a::b`에 짧은 이름을 붙인다 |

### 24-7 이름 없는 네임스페이스

`.cpp` 파일 안에서만 쓰는 작은 도우미 함수도 이름이 겹칠 수 있습니다. 상점과 여관을 맡은 두 파일이 각자 구분선을 그리는 `PrintLine`을 만들면, 헤더에 적지 않았어도 두 정의가 링크에서 만나 LNK2005가 납니다. `.cpp`에 정의한 함수는 다른 파일과 이어질 수 있는 이름이기 때문입니다.

이름 없이 `namespace { ... }`라고 쓴 블록을 **이름 없는 네임스페이스**라고 합니다. 이 안에 둔 이름은 그 `.cpp` 파일 안에서만 보이고 다른 파일과 연결되지 않습니다.

```cpp
// Shop.cpp
#include <iostream>
using namespace std;

namespace
{
    int s_visitCount = 0;

    void PrintLine()
    {
        cout << "==========" << endl;
    }
}

void OpenShop()
{
    s_visitCount++;
    PrintLine();
    cout << "상점 방문 " << s_visitCount << "번째: Potion 50골드" << endl;
}
```

```cpp
// Inn.cpp
#include <iostream>
using namespace std;

namespace
{
    void PrintLine()
    {
        cout << "**********" << endl;
    }
}

void OpenInn()
{
    PrintLine();
    cout << "여관: 하룻밤 30골드" << endl;
}
```

```cpp
// main.cpp
void OpenShop();
void OpenInn();

int main()
{
    OpenShop();
    OpenInn();
    OpenShop();
    return 0;
}
```

**실행 결과**

```text
==========
상점 방문 1번째: Potion 50골드
**********
여관: 하룻밤 30골드
==========
상점 방문 2번째: Potion 50골드
```

- 이름 없는 네임스페이스는 컴파일러가 파일마다 다른 숨은 이름을 붙인 구역처럼 동작합니다. 두 `PrintLine`은 서로 다른 구역에 있으므로 충돌하지 않습니다.
- 같은 파일 안에서는 `PrintLine()`처럼 이름만으로 부릅니다. 다른 파일에서는 부를 방법이 없습니다.
- `s_visitCount`도 `Shop.cpp` 밖에서는 보이지 않습니다. 다른 파일에서 `extern int s_visitCount;`로 가져오려 하면 링커가 정의를 찾지 못해 LNK2019가 납니다. 방문 횟수는 `OpenShop()`으로만 늘어납니다. 이 과정은 파일 안에서만 쓰는 변수 이름 앞에 `s_`를 붙입니다.

C에서는 같은 일을 파일 범위 `static`으로 했고, C++에서도 그대로 동작합니다. 차이는 숨길 수 있는 대상입니다.

| | C의 파일 범위 `static` | 이름 없는 네임스페이스 |
|---|---|---|
| 모양 | `static void PrintLine() { }` | `namespace { void PrintLine() { } }` |
| 숨길 수 있는 것 | 함수, 변수 | 함수, 변수, 구조체, 클래스, 상수 모두 |
| 여러 이름을 한꺼번에 | 이름마다 `static` | 블록 하나에 모아서 |

이름 없는 네임스페이스는 `.cpp` 파일에만 씁니다. 헤더에 쓰면 그 헤더를 포함한 `.cpp`마다 따로 숨은 사본이 생깁니다.

### 24-8 선언과 정의, 단일 정의 규칙

헤더에 무엇을 넣어도 되는지는 빌드 과정을 알아야 판단할 수 있습니다. C에서 배운 그림을 다시 봅니다.

```text
           Item.h          (헤더는 따로 컴파일되지 않는다)
          ╱       ╲
   #include         #include
        ▼             ▼
   Shop.cpp        main.cpp
      │ 컴파일          │ 컴파일      ← .cpp 하나씩 따로, 서로를 보지 않는다
      ▼                ▼
   Shop.obj        main.obj
        ╲             ╱
           링크                     ← 목적 파일을 모아 이름을 연결한다
            ▼
       CppStudy.exe
```

**선언**은 "이런 이름이 있다"고 알리는 것이고, **정의**는 그 이름의 실체를 만드는 것입니다. 정의는 선언을 겸합니다.

| 종류 | 선언 | 정의 |
|---|---|---|
| 함수 | `int TotalPrice(const Item& item, int count);` | `int TotalPrice(...) { ... }` |
| 전역 변수 | `extern int g_score;` | `int g_score = 0;` |
| 클래스 | `class Guild;` | `class Guild { ... };` |
| 네임스페이스 안의 함수 | `namespace audio { void Init(); }` | `void audio::Init() { ... }` |

C++은 정의가 몇 번 나와도 되는지를 규칙으로 정해 두었습니다. 이 규칙을 **단일 정의 규칙**이라고 하고, 영어 이름 One Definition Rule을 줄여 ODR이라고도 부릅니다.

| 대상 | 규칙 | 어기면 |
|---|---|---|
| 함수, 전역 변수 | 프로그램 전체에서 정의가 정확히 하나 | 0개: LNK2019, 2개 이상: LNK2005 |
| 클래스, 구조체, `enum class` | `.cpp` 하나 안에서 정의가 하나. 여러 `.cpp`에 있어도 되지만 내용이 똑같아야 한다 | 한 `.cpp`에 두 번: C2011 |

함수와 전역 변수는 링커가 이름으로 연결하므로 프로그램 전체에 하나만 있어야 합니다. 클래스는 다릅니다. `main.cpp`에서 `Item` 객체를 만들려면 `main.cpp`를 컴파일하는 동안 `Item`의 크기와 멤버를 알아야 하므로, `Item`을 쓰는 `.cpp`마다 정의가 있어야 합니다. 그래서 클래스 정의는 헤더에 두고 필요한 `.cpp`마다 포함합니다. 모두 같은 헤더에서 가져오므로 내용이 똑같다는 조건도 저절로 지켜집니다.

```cpp
// Item.h
#pragma once
#include <string>

struct Item
{
    std::string name;
    int price;
};

int TotalPrice(const Item& item, int count);
```

```cpp
// Item.cpp
#include "Item.h"

int TotalPrice(const Item& item, int count)
{
    return item.price * count;
}
```

```cpp
// main.cpp
#include <iostream>
#include "Item.h"
using namespace std;

int main()
{
    Item potion{ "Potion", 50 };

    cout << potion.name << " 3개: " << TotalPrice(potion, 3) << "골드" << endl;
    return 0;
}
```

**실행 결과**

```text
Potion 3개: 150골드
```

- `struct Item`의 정의는 `Item.cpp`와 `main.cpp` 양쪽에 들어갔습니다. 같은 헤더에서 가져왔으므로 규칙에 맞습니다.
- `TotalPrice`는 헤더에 선언만 있고 정의는 `Item.cpp`에 하나만 있습니다.

헤더에는 여러 `.cpp`에 들어가도 되는 것만 넣습니다. 함수의 본문이나 전역 변수의 정의를 헤더에 넣으면 정의가 `.cpp`마다 하나씩 생깁니다.

### 24-9 헤더에 함수 정의를 넣으면

값을 범위 안으로 맞추는 작은 함수 `Clamp`를 여러 파일에서 쓰려고 헤더에 본문까지 적었습니다.

```cpp
// MathUtil.h
#pragma once

int Clamp(int value, int lo, int hi)
{
    if (value < lo)
    {
        return lo;
    }
    if (value > hi)
    {
        return hi;
    }
    return value;
}
```

```cpp
// Player.cpp
#include "MathUtil.h"

int HealHp(int hp, int amount)
{
    return Clamp(hp + amount, 0, 120);
}
```

```cpp
// main.cpp
#include <iostream>
#include "MathUtil.h"
using namespace std;

int HealHp(int hp, int amount);

int main()
{
    cout << Clamp(150, 0, 120) << endl;
    cout << HealHp(100, 50) << endl;
    return 0;
}
```

**빌드 결과**

```text
main.obj : error LNK2005: "int __cdecl Clamp(int,int,int)" (?Clamp@@YAHHHH@Z)이(가) Player.obj에 이미 정의되어 있습니다.
CppStudy.exe : fatal error LNK1169: 여러 번 정의된 기호가 있습니다.
```

`MathUtil.h`를 포함한 `.cpp`가 두 개이므로 `Clamp`의 정의도 두 벌 생겼습니다.

```text
Player.cpp + MathUtil.h → Player.obj : Clamp 정의 ①
main.cpp   + MathUtil.h → main.obj   : Clamp 정의 ②   → 링크: 정의가 두 개, LNK2005
```

고치는 방법은 두 가지입니다. 하나는 헤더에 선언만 남기고 본문을 `MathUtil.cpp` 한 곳으로 옮기는 것입니다. 함수를 여러 파일에서 쓰는 기본 방법입니다. 다른 하나는 정의 앞에 **`inline`**을 붙이는 것입니다. `inline` 함수는 여러 `.cpp`에 정의가 있어도 됩니다. 링커는 같은 이름의 `inline` 함수 정의를 여러 개 만나면 같은 것으로 보고 하나만 남깁니다. 모든 정의가 똑같아야 한다는 조건은 한 헤더에서 가져오므로 저절로 지켜집니다. `MathUtil.h`만 고칩니다.

```cpp
// MathUtil.h
#pragma once

inline int Clamp(int value, int lo, int hi)
{
    if (value < lo)
    {
        return lo;
    }
    if (value > hi)
    {
        return hi;
    }
    return value;
}
```

**실행 결과**

```text
120
120
```

`inline`은 원래 "호출하는 자리에 본문을 펼쳐 넣어 달라"는 요청으로 만들어진 단어입니다. 지금은 펼칠지 말지를 컴파일러가 스스로 정하므로, `inline`을 붙이는 실제 이유는 "헤더에 정의해도 된다"는 쪽입니다.

Chapter 11부터 짧은 멤버 함수는 클래스 정의 안에 본문까지 적었고, 그 헤더를 여러 `.cpp`에서 포함해도 LNK2005가 나지 않았습니다. 클래스 정의 안에 본문을 적은 멤버 함수는 `inline`을 적지 않아도 저절로 `inline`이기 때문입니다. Chapter 17의 템플릿도 여러 `.cpp`에 같은 정의가 들어가는 것이 허용되므로 헤더에 둡니다.

| 헤더에 둔 함수 정의 | 여러 `.cpp`가 포함하면 |
|---|---|
| 보통 함수 `int Clamp(...) { ... }` | LNK2005 |
| `inline int Clamp(...) { ... }` | 정상 |
| 클래스 정의 안에 본문을 적은 멤버 함수 | 정상, 저절로 `inline` |
| 클래스 밖에 `int Monster::GetHp() const { ... }`로 적은 멤버 함수 | LNK2005, `inline`을 붙이면 정상 |
| 함수 템플릿, 클래스 템플릿의 멤버 함수 | 정상 |

헤더를 고치면 그 헤더를 포함한 `.cpp`가 모두 다시 컴파일됩니다. 그래서 한두 줄짜리 getter나 `Clamp` 같은 작은 도우미만 헤더에 `inline`으로 두고, 그보다 긴 함수나 자주 고치는 함수는 `.cpp`에 둡니다.

### 24-10 헤더의 상수와 전역 변수

여러 파일이 함께 쓰는 상수와 점수 변수를 헤더 하나에 정의해 봅니다.

```cpp
// GameConfig.h
#pragma once

constexpr int MaxParty = 4;
int g_score = 0;
```

```cpp
// Party.cpp
#include "GameConfig.h"

bool CanJoin(int partySize)
{
    g_score += 10;
    return partySize < MaxParty;
}
```

```cpp
// main.cpp
#include <iostream>
#include "GameConfig.h"
using namespace std;

bool CanJoin(int partySize);

int main()
{
    cout << boolalpha;
    cout << "최대 인원 " << MaxParty << endl;
    cout << "3명일 때 합류: " << CanJoin(3) << endl;
    cout << "4명일 때 합류: " << CanJoin(4) << endl;
    cout << "점수: " << g_score << endl;
    return 0;
}
```

**빌드 결과**

```text
main.obj : error LNK2005: "int g_score" (?g_score@@3HA)이(가) Party.obj에 이미 정의되어 있습니다.
CppStudy.exe : fatal error LNK1169: 여러 번 정의된 기호가 있습니다.
```

- 오류는 `g_score` 하나에서만 났습니다. 함수 정의를 헤더에 넣었을 때와 같은 LNK2005입니다.
- `MaxParty`도 `Party.cpp`와 `main.cpp`에 정의가 하나씩 들어갔지만 오류가 없습니다. 함수 밖에 정의한 `const` 변수와 `constexpr` 변수는 이름 없는 네임스페이스에 넣은 것처럼 그 `.cpp` 안에서만 보이기 때문입니다. `.cpp`마다 자기 사본을 가지므로 링커가 연결할 것이 없습니다.

`g_score`는 프로그램 전체가 함께 쓰는 변수 하나여야 합니다. C에서 배운 방법은 헤더에 `extern int g_score;` 선언만 두고 `.cpp` 한 곳에 `int g_score = 0;`을 정의하는 것이었고, C++에서도 그대로 씁니다. C++17에서는 변수에도 `inline`을 붙일 수 있습니다. **`inline` 변수**는 여러 `.cpp`에 정의가 있어도 프로그램 전체에서 하나의 변수로 취급됩니다. 이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

```cpp
// GameConfig.h
#pragma once

constexpr int MaxParty = 4;
inline int g_score = 0;
```

**실행 결과**

```text
최대 인원 4
3명일 때 합류: true
4명일 때 합류: false
점수: 20
```

`Party.cpp`의 `CanJoin`이 두 번 더한 점수 20을 `main.cpp`가 그대로 읽었습니다. 두 파일이 같은 변수 하나를 씁니다.

| 방법 | 헤더 | `.cpp` |
|---|---|---|
| C와 같은 방법 | `extern int g_score;` | 한 곳에 `int g_score = 0;` |
| C++17 `inline` 변수 | `inline int g_score = 0;` | 적지 않는다 |

상수도 프로그램 전체에 정말 하나만 있게 하려면 `inline constexpr int MaxLevel = 99;`처럼 씁니다. 값만 읽는 상수는 `constexpr`과 결과가 같습니다. Chapter 23에서 클래스 안에 만든 `static constexpr` 멤버는 C++17에서 저절로 `inline`이므로 헤더에 두어도 됩니다.

| 헤더에 넣는 것 | 넣어도 되는가 | 이유 |
|---|---|---|
| 함수 선언, `extern` 변수 선언 | 된다 | 선언은 몇 번이고 반복할 수 있다 |
| 클래스, 구조체, `enum class` 정의 | 된다 | 쓰는 `.cpp`마다 필요하다 |
| 클래스 안에 본문을 적은 멤버 함수, `inline` 함수, 템플릿 | 된다 | 여러 정의가 하나로 합쳐진다 |
| `const`, `constexpr` 상수 | 된다 | `.cpp`마다 따로 가진다 |
| `inline` 변수, `inline constexpr` 상수 | 된다 | 프로그램 전체에 하나 |
| 보통 함수의 정의, 클래스 밖에 적은 멤버 함수 정의 | 안 된다 | LNK2005 |
| 전역 변수 정의 `int g_score = 0;` | 안 된다 | LNK2005 |
| `using namespace std;` | 안 된다 | 포함한 모든 파일로 퍼진다 |
| 이름 없는 네임스페이스 | 안 된다 | `.cpp`마다 따로 사본이 생긴다 |

### 24-11 `#pragma once`와 include guard

헤더가 다른 헤더를 포함하면 한 `.cpp` 안에 같은 헤더가 두 번 들어오는 일이 생깁니다. `main.cpp`가 `Item.h`를 직접 한 번, `Inventory.h`를 거쳐 또 한 번 포함하는 경우입니다. 아무 장치가 없으면 `struct Item`의 정의가 한 `.cpp`에 두 번 나와 C2011 "형식 재정의"가 납니다. C에서 배운 두 장치가 이것을 막습니다.

- **`#pragma once`**: 헤더 첫 줄에 적으면, 컴파일러는 `.cpp` 하나를 컴파일하는 동안 그 헤더를 한 번만 읽습니다.
- **include guard**: `#ifndef`, `#define`, `#endif`로 같은 일을 하는 표준 전처리 문법입니다. 오래된 코드나 다른 사람의 라이브러리에서 자주 보입니다.

```cpp
// Item.h
#ifndef ITEM_H
#define ITEM_H

#include <string>

struct Item
{
    std::string name;
    int price;
};

#endif
```

```cpp
// Inventory.h
#pragma once
#include <vector>
#include "Item.h"

struct Inventory
{
    std::vector<Item> items;
};
```

```cpp
// main.cpp
#include <iostream>
#include "Item.h"
#include "Inventory.h"
using namespace std;

int main()
{
    Inventory bag;

    bag.items.push_back(Item{ "Potion", 50 });
    cout << "가방: " << bag.items.size() << "개" << endl;
    return 0;
}
```

**실행 결과**

```text
가방: 1개
```

- `Item.h`를 처음 읽을 때는 `ITEM_H`가 정의되어 있지 않으므로 안으로 들어가 `ITEM_H`를 정의하고 내용을 읽습니다. `Inventory.h`를 거쳐 두 번째로 읽을 때는 `#endif`까지 통째로 건너뜁니다.
- include guard의 매크로 이름은 파일마다 달라야 합니다. 이 과정은 모든 헤더의 첫 줄에 `#pragma once`를 쓰고, include guard는 읽을 수만 있으면 됩니다.

헷갈리기 쉬운 점이 있습니다. 24-9의 `MathUtil.h`에는 `#pragma once`가 있었는데도 LNK2005가 났습니다. `#pragma once`의 "한 번"은 `.cpp` 하나를 컴파일하는 동안 한 번이라는 뜻입니다. 다음 `.cpp`를 컴파일할 때는 처음부터 다시 셉니다.

```text
Player.cpp 컴파일: MathUtil.h를 1번 읽음 → Player.obj에 Clamp 정의
main.cpp   컴파일: MathUtil.h를 1번 읽음 → main.obj에   Clamp 정의
                                          ↓
                         링크: Clamp 정의가 두 개 → LNK2005
```

| 문제 | 생기는 곳 | 오류 | 고치는 방법 |
|---|---|---|---|
| 한 `.cpp`가 같은 헤더를 두 번 읽음 | 컴파일, `.cpp` 하나 안 | C2011 형식 재정의 | `#pragma once` |
| 여러 `.cpp`가 같은 함수나 변수의 정의를 가짐 | 링크, 프로그램 전체 | LNK2005 이미 정의되어 있음 | 정의를 `.cpp` 한 곳으로, 또는 `inline` |

### 24-12 include 규칙

헤더가 많아지면 `#include`를 어디에 어떻게 적느냐가 빌드의 안정성을 좌우합니다. 이 과정은 다음 네 가지 규칙을 따릅니다.

| 번호 | 규칙 |
|---|---|
| 1 | 헤더는 자기가 쓰는 것을 스스로 포함한다. 그 헤더 하나만 포함해도 컴파일되어야 한다 |
| 2 | `.cpp`는 자기 헤더를 맨 먼저 포함한다 |
| 3 | 표준 라이브러리는 `<>`, 프로젝트의 헤더는 `""`로 포함한다 |
| 4 | 다른 헤더를 거쳐 딸려 온 것에 기대지 않는다. 쓰는 것은 직접 포함한다 |

`Item.h`가 `std::string`을 쓰면서 `<string>`을 포함하지 않았습니다. `Item.cpp`는 규칙 2대로 자기 헤더를 맨 먼저 포함합니다.

```cpp
// Item.h
#pragma once

struct Item
{
    std::string name;
    int price;
};

int TotalPrice(const Item& item, int count);
```

```cpp
// Item.cpp
#include "Item.h"

int TotalPrice(const Item& item, int count)
{
    return item.price * count;
}
```

```cpp
// main.cpp
#include <iostream>
#include <string>
#include "Item.h"
using namespace std;

int main()
{
    Item potion{ "Potion", 50 };

    cout << potion.name << " 3개: " << TotalPrice(potion, 3) << "골드" << endl;
    return 0;
}
```

**빌드 결과**

```text
Item.h(6): error C2039: 'string': 'std'의 멤버가 아닙니다.
Item.h(6): error C3646: 'name': 알 수 없는 재정의 지정자입니다.
Item.h(6): error C4430: 형식 지정자가 없습니다. int로 가정합니다. 참고: C++에서는 기본 int를 지원하지 않습니다.
```

- 오류는 모두 `Item.cpp`를 컴파일할 때 났습니다. `Item.h`를 읽는 순간 `std::string`이 아직 선언되지 않았기 때문입니다. C2039는 "`std` 구역에 `string`이 없다"는 뜻이고, 뒤의 오류는 그 때문에 `name` 줄을 해석하지 못해 이어진 것입니다. 오류가 여러 개면 맨 위부터 고칩니다.
- `main.cpp`는 `<string>`을 먼저 포함한 뒤 `Item.h`를 포함하므로 우연히 컴파일됩니다. 포함 순서가 바뀌거나 새 파일이 `Item.h`를 먼저 포함하면 그때 오류가 납니다.

`.cpp`가 자기 헤더를 맨 먼저 포함하면, 그 헤더가 혼자서 컴파일되는지가 빌드할 때마다 검사됩니다. 규칙 2가 규칙 1을 지키는 장치입니다. 고칠 곳은 `Item.h` 한 곳입니다.

```cpp
// Item.h
#pragma once
#include <string>

struct Item
{
    std::string name;
    int price;
};

int TotalPrice(const Item& item, int count);
```

**실행 결과**

```text
Potion 3개: 150골드
```

규칙 4는 반대 방향의 문제입니다. `Inventory.h`가 `<vector>`를 포함하고 있으면, `main.cpp`는 `<vector>` 없이도 `vector<string>`을 쓸 수 있습니다. 나중에 `Inventory`를 만든 사람이 내부를 `map`으로 바꾸며 `<vector>`를 빼면, 한 글자도 바꾸지 않은 `main.cpp`에서 C2065 "'vector': 선언되지 않은 식별자입니다"가 납니다. 쓰는 것을 직접 포함하면 다른 헤더가 어떻게 바뀌어도 영향을 받지 않습니다.

이 과정의 `.cpp` 파일은 다음 순서로 포함합니다. `main.cpp`처럼 자기 헤더가 없는 파일은 2번부터 시작합니다.

```cpp
// Player.cpp의 맨 위
#include "Player.h"      // 1. 자기 헤더
#include <iostream>      // 2. 표준 라이브러리 헤더
#include <string>
#include "Guild.h"       // 3. 프로젝트의 다른 헤더
using namespace std;     // 4. 모든 #include 아래
```

### 24-13 전방 선언

길드에 가입하는 `Player`를 만듭니다. `Player`는 자기가 속한 길드를 가리키는 `Guild* m_guild`를 멤버로 가집니다. 포인터는 가리키는 타입과 상관없이 8바이트이므로, 컴파일러가 `Player`의 크기를 정하는 데 `Guild`의 내용은 필요 없습니다. "`Guild`라는 클래스가 있다"는 사실만 알면 됩니다.

클래스의 정의 없이 이름만 알리는 선언 `class Guild;`를 **전방 선언**이라고 합니다. 전방 선언만 본 상태의 클래스를 **불완전한 타입**이라고 합니다. 이름은 알지만 크기와 멤버는 모르는 타입입니다. 한 파일 안에서 먼저 확인합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Guild;

class Player
{
public:
    explicit Player(const string& name)
        : m_name(name)
    {
    }

    void Join(Guild& guild);
    void PrintStatus() const;

private:
    string m_name;
    Guild* m_guild = nullptr;
};

class Guild
{
public:
    explicit Guild(const string& name)
        : m_name(name)
    {
    }

    const string& GetName() const
    {
        return m_name;
    }

private:
    string m_name;
};

void Player::Join(Guild& guild)
{
    m_guild = &guild;
}

void Player::PrintStatus() const
{
    if (m_guild == nullptr)
    {
        cout << m_name << " 소속: 없음" << endl;
    }
    else
    {
        cout << m_name << " 소속: " << m_guild->GetName() << endl;
    }
}

int main()
{
    Guild dawn("Dawn");
    Player arin("Arin");
    Player bora("Bora");

    arin.Join(dawn);
    arin.PrintStatus();
    bora.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin 소속: Dawn
Bora 소속: 없음
```

- `class Player`를 정의하는 시점에는 `Guild`가 불완전한 타입이지만, `Guild*` 멤버와 `Guild&` 매개변수는 선언할 수 있습니다.
- `m_guild->GetName()`을 부르는 `PrintStatus`의 본문은 `class Guild` 정의 아래에 적었습니다. 멤버를 쓰려면 정의가 보여야 합니다.

| 전방 선언만으로 되는 것 | 정의가 있어야 하는 것 |
|---|---|
| `Guild*`, `Guild&` 멤버 변수와 매개변수, 반환형 | `Guild` 객체 만들기, `Guild` 타입 멤버 변수 |
| `std::vector<Guild*>` 멤버 | `guild.GetName()`, `p->GetName()` 같은 멤버 사용 |
| 함수 선언에서 `Guild`를 값으로 받거나 돌려주는 것 | `class Mage : public Guild`처럼 상속하기 |

정의 없이 `Guild dawn;`처럼 객체를 만들면 C2079 "'dawn'은(는) 정의되지 않은 class 'Guild'을(를) 사용합니다", 멤버를 부르면 C2027 "정의되지 않은 형식 'Guild'을(를) 사용했습니다"가 납니다.

파일을 나누면 이 원리가 `#include`를 줄이는 데 쓰입니다. `Player.h`에는 `#include "Guild.h"` 대신 `class Guild;`를 적고, 멤버를 실제로 쓰는 `Player.cpp`에서 `Guild.h`를 포함합니다. 헤더를 고치면 그 헤더를 포함한 `.cpp`가 모두 다시 컴파일되므로, 헤더의 `#include`가 줄면 다시 컴파일되는 파일도 줄어듭니다.

| `Player.h`가 | `Guild.h`를 고치면 다시 컴파일되는 `.cpp` |
|---|---|
| `#include "Guild.h"` | `Guild.h`를 포함한 파일과 `Player.h`를 포함한 모든 파일 |
| `class Guild;` | `Guild.h`를 직접 포함한 파일만 |

표준 라이브러리의 타입은 전방 선언하지 않고 `#include <string>`처럼 포함합니다.

### 24-14 순환 포함 풀기

`Guild`가 소속 플레이어 목록을 갖도록 키웁니다. 이제 `Player`는 `Guild`를, `Guild`는 `Player`를 압니다. 두 헤더가 서로를 포함하게 만들어 봅니다.

```cpp
// Player.h
#pragma once
#include <string>
#include "Guild.h"

class Player
{
public:
    explicit Player(const std::string& name);
    void Join(Guild& guild);

private:
    std::string m_name;
    Guild* m_guild = nullptr;
};
```

```cpp
// Guild.h
#pragma once
#include <string>
#include <vector>
#include "Player.h"

class Guild
{
public:
    explicit Guild(const std::string& name);
    void AddMember(Player& player);

private:
    std::string m_name;
    std::vector<Player*> m_members;
};
```

```cpp
// main.cpp
#include "Player.h"

int main()
{
    return 0;
}
```

**빌드 결과**

```text
Guild.h(11): error C2061: 구문 오류: 식별자 'Player'
Guild.h(15): error C2065: 'Player': 선언되지 않은 식별자입니다.
Guild.h(15): error C2059: 구문 오류: '>'
```

두 헤더 모두 `#pragma once`가 있으니 문제가 없을 것 같지만 오류가 납니다. `main.cpp`를 컴파일할 때 헤더가 펼쳐지는 순서를 따라가 봅니다.

```text
main.cpp
└─ #include "Player.h"           Player.h 읽기 시작
   ├─ #include <string>
   └─ #include "Guild.h"         Guild.h 읽기 시작
      ├─ #include <vector>
      ├─ #include "Player.h"     이미 읽는 중 → 건너뜀
      └─ class Guild { ... AddMember(Player& player); ... }
                                  ↑ Player는 아직 한 줄도 나오지 않았다
   class Player { ... }          Guild.h가 끝난 뒤에야 Player가 정의된다
```

- `class Guild` 정의가 `class Player` 정의보다 먼저 펼쳐지므로, `Guild` 안에서 `Player`를 쓰는 순간 컴파일러는 `Player`를 모릅니다.
- C2061 "구문 오류: 식별자 'Player'"는 `AddMember(Player& player)` 줄에서, C2065는 `std::vector<Player*>` 줄에서 났습니다. 그 뒤는 이어서 생긴 오류입니다.
- `Guild.h`를 먼저 포함하는 `.cpp`에서는 순서가 뒤집혀 `Player.h`에서 `Guild`를 모른다는 오류가 납니다. 포함 순서에 따라 오류 위치가 달라지는 것이 순환 포함의 특징입니다.

`#pragma once`는 끝없이 포함되는 것을 막을 뿐, 서로가 서로보다 먼저 정의되어야 하는 모순은 풀지 못합니다. 두 헤더 모두 상대를 포인터나 참조로만 쓰므로 `#include` 대신 전방 선언을 적고, 상대의 멤버를 쓰는 `.cpp`에서 상대 헤더를 포함합니다.

```text
고치기 전                       고친 뒤
Player.h ◀──▶ Guild.h           Player.h      Guild.h       서로 포함하지 않음
                                    ▲  ╲      ╱  ▲
                                    │    ╲  ╱    │
                                    │    ╱  ╲    │
                               Player.cpp    Guild.cpp      .cpp가 둘 다 포함
```

```cpp
// Player.h
#pragma once
#include <string>

class Guild;

class Player
{
public:
    explicit Player(const std::string& name);

    const std::string& GetName() const;
    void Join(Guild& guild);

private:
    std::string m_name;
    Guild* m_guild = nullptr;
};
```

```cpp
// Guild.h
#pragma once
#include <string>
#include <vector>

class Player;

class Guild
{
public:
    explicit Guild(const std::string& name);

    void AddMember(Player& player);
    void PrintMembers() const;

private:
    std::string m_name;
    std::vector<Player*> m_members;
};
```

```cpp
// Player.cpp
#include "Player.h"
#include "Guild.h"
using namespace std;

Player::Player(const string& name)
    : m_name(name)
{
}

const string& Player::GetName() const
{
    return m_name;
}

void Player::Join(Guild& guild)
{
    m_guild = &guild;
    guild.AddMember(*this);
}
```

```cpp
// Guild.cpp
#include "Guild.h"
#include <iostream>
#include "Player.h"
using namespace std;

Guild::Guild(const string& name)
    : m_name(name)
{
}

void Guild::AddMember(Player& player)
{
    m_members.push_back(&player);
}

void Guild::PrintMembers() const
{
    cout << m_name << " 길드원 " << m_members.size() << "명:";
    for (const Player* member : m_members)
    {
        cout << " " << member->GetName();
    }
    cout << endl;
}
```

```cpp
// main.cpp
#include "Guild.h"
#include "Player.h"

int main()
{
    Guild dawn("Dawn");
    Player arin("Arin");
    Player bora("Bora");

    arin.Join(dawn);
    bora.Join(dawn);
    dawn.PrintMembers();
    return 0;
}
```

**실행 결과**

```text
Dawn 길드원 2명: Arin Bora
```

- `Player::Join`은 `guild.AddMember(*this)`로 `Guild`의 멤버를 부르므로 `Player.cpp`가 `Guild.h`를 포함합니다. `Guild::PrintMembers`는 `member->GetName()`을 부르므로 `Guild.cpp`가 `Player.h`를 포함합니다.
- 이제 어느 헤더를 먼저 포함해도 결과가 같습니다.

순환 포함은 다음 순서로 풉니다.

1. 서로 포함하는 두 헤더에서 상대 타입을 어떻게 쓰는지 확인합니다.
2. 포인터, 참조, 함수 선언에만 쓰면 `#include`를 지우고 `class 상대;`로 바꿉니다.
3. 상대의 멤버를 쓰는 함수의 본문을 `.cpp`로 옮기고, 그 `.cpp`에서 상대 헤더를 포함합니다.
4. 상대 타입의 객체를 멤버로 가지거나 상속해야 한다면 그쪽만 `#include`를 남깁니다. 두 클래스가 서로를 객체로 품는 것은 크기가 끝없이 커지므로 불가능합니다.

### 24-15 폴더로 나누기

파일이 수십 개가 되면 한 폴더에 모두 두기 어렵습니다. 흔히 공개할 헤더는 `include` 폴더에, 소스는 `src` 폴더에 두고, 그 안을 다시 모듈 이름으로 나눕니다.

```text
CppStudy/                  ← 프로젝트 폴더, $(ProjectDir)
├─ include/
│  └─ game/
│     └─ Player.h
└─ src/
   ├─ game/
   │  └─ Player.cpp
   └─ main.cpp
```

`#include "game/Player.h"`라고 적으면, 컴파일러는 지금 파일의 폴더와 **추가 포함 디렉터리**로 등록한 폴더에서 `game/Player.h`를 찾습니다. `include` 폴더를 등록해 두면 `src/main.cpp`에서도 `src/game/Player.cpp`에서도 같은 줄로 포함할 수 있습니다. 경로 구분은 `/`로 적습니다.

Visual Studio의 솔루션 탐색기는 기본으로 **필터**를 보여 줍니다. 「헤더 파일」, 「소스 파일」 같은 필터는 화면에서 묶어 보여 주는 가상의 폴더일 뿐, 디스크의 실제 폴더가 아닙니다. 실제 폴더를 만들고 보려면 다음 순서를 따릅니다.

1. 솔루션 탐색기 위쪽 도구 모음의 「모든 파일 표시」 단추를 누릅니다. 필터 대신 디스크의 실제 폴더와 파일이 보입니다.
2. 프로젝트 이름을 오른쪽 클릭 → 추가 → 새 폴더로 `include`를 만들고, 그 안에 `game`을 만듭니다. 같은 방법으로 `src`와 `src/game`을 만듭니다.
3. `include/game` 폴더를 오른쪽 클릭 → 추가 → 새 항목 → 「헤더 파일(.h)」을 고르고 이름을 `Player.h`로 적습니다. `.cpp` 파일도 같은 방법으로 `src` 아래 폴더에 만듭니다. 이미 만든 파일은 끌어다 옮길 수 있습니다.
4. 프로젝트 → 속성을 엽니다. 위쪽에서 구성: 「모든 구성」, 플랫폼: 「x64」를 고릅니다.
5. 구성 속성 → C/C++ → 일반 → 「추가 포함 디렉터리」에 `$(ProjectDir)include`를 적고 확인을 누릅니다. `$(ProjectDir)`은 프로젝트 폴더의 경로로 바뀌는 매크로입니다.

```cpp
// include/game/Player.h
#pragma once
#include <string>

namespace game
{
    class Player
    {
    public:
        Player(const std::string& name, int hp);
        void PrintStatus() const;

    private:
        std::string m_name;
        int m_hp;
        int m_maxHp;
    };
}
```

```cpp
// src/game/Player.cpp
#include "game/Player.h"
#include <iostream>
using namespace std;

namespace game
{
    Player::Player(const string& name, int hp)
        : m_name(name), m_hp(hp), m_maxHp(hp)
    {
    }

    void Player::PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
}
```

```cpp
// src/main.cpp
#include "game/Player.h"

int main()
{
    game::Player arin("Arin", 120);

    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120
```

5번 단계를 빠뜨리면 `#include "game/Player.h"` 줄에서 C1083 "포함 파일을 열 수 없습니다"가 납니다. `src/main.cpp`의 폴더에는 `game/Player.h`가 없기 때문입니다. `#include "../../include/game/Player.h"`처럼 상대 경로를 적어도 되지만, 파일을 옮길 때마다 고쳐야 하므로 추가 포함 디렉터리를 씁니다.

### 24-16 컴파일 오류와 링크 오류 읽기

빌드 오류는 어느 단계에서 났는지부터 봅니다. 코드가 `C`로 시작하면 컴파일 오류이고 `파일(줄 번호)`가 함께 나옵니다. `LNK`로 시작하면 링크 오류이고 `.obj` 파일 이름이 나옵니다. 링크 오류에는 줄 번호가 없으므로 메시지 속 기호 이름이 단서입니다.

| 오류 | 뜻 | 흔한 원인 |
|---|---|---|
| C2065, C3861 | 선언이 보이지 않는다 | `#include` 빠짐, 네임스페이스 이름 빠짐, 철자 틀림 |
| C2872 | 이름이 모호하다 | `using namespace`로 들여온 이름과 겹침 |
| C2061, C2027, C2079 | 타입을 모르거나 정의가 없다 | 순환 포함, 전방 선언만으로 객체를 만들거나 멤버를 씀 |
| LNK2019, LNK2001 | 선언은 있는데 정의를 못 찾았다 | `.cpp`가 프로젝트에 없음, 선언과 정의의 매개변수가 다름, 템플릿 본문을 `.cpp`에 둠, 네임스페이스 밖에 정의 |
| LNK2005 | 정의가 두 개 이상이다 | 헤더에 함수나 전역 변수 정의 |
| LNK1120, LNK1169 | 앞의 링크 오류 개수를 세는 마지막 줄 | 위의 LNK 오류를 고치면 사라진다 |

컴파일 오류의 예입니다. `Init`은 `audio` 구역 안에 있고, `cout`은 `<iostream>`을 포함했지만 `std::`가 빠졌습니다.

```cpp
#include <iostream>

namespace audio
{
    void Init()
    {
        std::cout << "소리 장치 준비" << std::endl;
    }
}

int main()
{
    Init();
    cout << "시작" << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(13): error C3861: 'Init': 식별자를 찾을 수 없습니다.
main.cpp(14): error C2065: 'cout': 선언되지 않은 식별자입니다.
main.cpp(14): error C2065: 'endl': 선언되지 않은 식별자입니다.
```

![오류 목록 창에 컴파일 오류 C3861과 C2065가 표시된 화면](./img/24-link-01-compile.png)

C3861은 함수 호출에서, C2065는 그 밖의 이름에서 납니다. 둘 다 "이 이름을 본 적이 없다"는 뜻이므로 `audio::Init()`, `std::cout`처럼 구역 이름을 붙이거나 빠진 `#include`를 더합니다.

링크 오류의 예입니다. 헤더는 `audio` 구역 안에 `Init`을 선언했는데, `Audio.cpp`가 블록을 열지 않고 `void Init()`으로 정의했습니다.

```cpp
// Audio.h
#pragma once

namespace audio
{
    void Init();
}
```

```cpp
// Audio.cpp
#include "Audio.h"
#include <iostream>
using namespace std;

void Init()
{
    cout << "소리 장치 준비" << endl;
}
```

```cpp
// main.cpp
#include "Audio.h"

int main()
{
    audio::Init();
    return 0;
}
```

**빌드 결과**

```text
main.obj : error LNK2019: "void __cdecl audio::Init(void)" (?Init@audio@@YAXXZ)main 함수에서 참조되는 확인할 수 없는 외부 기호
CppStudy.exe : fatal error LNK1120: 1개의 확인할 수 없는 외부 참조입니다.
```

![오류 목록 창에 LNK2019와 LNK1120이 main.obj, CppStudy.exe와 함께 표시된 화면](./img/24-link-02-lnk2019.png)

- 컴파일은 모두 성공했습니다. `Audio.cpp`의 `void Init()`은 전역 구역의 새 함수로 정의되었을 뿐 문법은 맞습니다.
- LNK2019 메시지 속 기호 `"void __cdecl audio::Init(void)"`가 단서입니다. 링커는 `audio::Init`을 찾는데 정의된 것은 `::Init`입니다. 정의를 `namespace audio { ... }` 안으로 옮기거나 `void audio::Init()`으로 적으면 고쳐집니다. 한정된 이름으로 정의하는 습관을 들이면 이름이나 구역이 어긋났을 때 링크까지 가지 않고 컴파일 오류 C2039로 드러납니다.
- `Audio.cpp`를 프로젝트에 추가하지 않았을 때, 헤더와 `.cpp`의 매개변수 타입이 다를 때, 템플릿 본문을 `.cpp`에 두었을 때도 같은 LNK2019가 납니다. 어느 경우든 기호 이름과 실제 정의를 비교합니다.

Visual Studio에서는 이 오류들이 「오류 목록」 창에 코드, 설명, 파일, 줄 번호와 함께 나옵니다. 「출력」 창에는 빌드 순서대로 모든 줄이 나오므로, 오류 목록에서 원인을 찾기 어렵다면 출력 창에서 맨 처음 오류를 봅니다.

### 24-17 종합: 작은 엔진 구조

지금까지의 규칙을 모두 지키는 작은 프로젝트를 만듭니다. 파티를 꾸리고 오크의 공격을 받는 장면입니다.

```text
CppStudy/
├─ include/
│  ├─ util/Util.h            util: 상수, 난수, Clamp를 inline으로
│  └─ game/
│     ├─ Player.h            game::Player, class Party; 전방 선언
│     ├─ Party.h             game::Party, class Player; 전방 선언
│     └─ ui/Console.h        game::ui: PrintBox, DrawHpBar
└─ src/
   ├─ game/Player.cpp        Party.h를 포함
   ├─ game/Party.cpp         Player.h를 포함
   ├─ game/ui/Console.cpp    이름 없는 네임스페이스의 도우미
   └─ main.cpp
```

24-15의 순서대로 폴더를 만들고 추가 포함 디렉터리에 `$(ProjectDir)include`를 등록합니다.

```cpp
// include/util/Util.h
#pragma once
#include <random>

namespace util
{
    inline constexpr int MaxParty = 3;

    inline std::mt19937 g_rng{ 7 };

    inline int RandomInt(int lo, int hi)
    {
        std::uniform_int_distribution<int> dist(lo, hi);
        return dist(g_rng);
    }

    inline int Clamp(int value, int lo, int hi)
    {
        if (value < lo)
        {
            return lo;
        }
        if (value > hi)
        {
            return hi;
        }
        return value;
    }
}
```

```cpp
// include/game/Player.h
#pragma once
#include <string>

namespace game
{
    class Party;

    class Player
    {
    public:
        Player(const std::string& name, int hp);

        const std::string& GetName() const
        {
            return m_name;
        }

        void JoinParty(Party& party);
        void TakeDamage(int amount);
        void PrintStatus() const;

    private:
        std::string m_name;
        int m_hp;
        int m_maxHp;
    };
}
```

```cpp
// include/game/Party.h
#pragma once
#include <string>
#include <vector>

namespace game
{
    class Player;

    class Party
    {
    public:
        explicit Party(const std::string& name);

        const std::string& GetName() const
        {
            return m_name;
        }

        bool Add(Player& player);
        Player& PickRandom() const;
        void PrintStatus() const;

    private:
        std::string m_name;
        std::vector<Player*> m_members;
    };
}
```

```cpp
// include/game/ui/Console.h
#pragma once
#include <string>

namespace game::ui
{
    void PrintBox(const std::string& text);
    void DrawHpBar(const std::string& name, int hp, int maxHp);
}
```

```cpp
// src/game/Player.cpp
#include "game/Player.h"
#include <iostream>
#include "game/Party.h"
#include "game/ui/Console.h"
#include "util/Util.h"
using namespace std;

namespace game
{
    Player::Player(const string& name, int hp)
        : m_name(name), m_hp(hp), m_maxHp(hp)
    {
    }

    void Player::JoinParty(Party& party)
    {
        if (party.Add(*this))
        {
            cout << m_name << ": " << party.GetName() << " 파티 합류" << endl;
        }
        else
        {
            cout << m_name << ": 파티가 가득 찼습니다" << endl;
        }
    }

    void Player::TakeDamage(int amount)
    {
        m_hp = util::Clamp(m_hp - amount, 0, m_maxHp);
    }

    void Player::PrintStatus() const
    {
        ui::DrawHpBar(m_name, m_hp, m_maxHp);
    }
}
```

```cpp
// src/game/Party.cpp
#include "game/Party.h"
#include <iostream>
#include "game/Player.h"
#include "util/Util.h"
using namespace std;

namespace game
{
    Party::Party(const string& name)
        : m_name(name)
    {
    }

    bool Party::Add(Player& player)
    {
        if (static_cast<int>(m_members.size()) >= util::MaxParty)
        {
            return false;
        }
        m_members.push_back(&player);
        return true;
    }

    Player& Party::PickRandom() const
    {
        int last = static_cast<int>(m_members.size()) - 1;
        return *m_members[util::RandomInt(0, last)];
    }

    void Party::PrintStatus() const
    {
        cout << "[" << m_name << "]" << endl;
        for (const Player* member : m_members)
        {
            member->PrintStatus();
        }
    }
}
```

```cpp
// src/game/ui/Console.cpp
#include "game/ui/Console.h"
#include <iostream>
using namespace std;

namespace
{
    const int BarWidth = 10;

    void PrintEdge(int width)
    {
        cout << "+" << string(width, '-') << "+" << endl;
    }
}

namespace game::ui
{
    void PrintBox(const string& text)
    {
        int width = static_cast<int>(text.size()) + 2;

        PrintEdge(width);
        cout << "| " << text << " |" << endl;
        PrintEdge(width);
    }

    void DrawHpBar(const string& name, int hp, int maxHp)
    {
        int filled = hp * BarWidth / maxHp;

        cout << name << " [" << string(filled, '#') << string(BarWidth - filled, '-') << "] ";
        cout << hp << "/" << maxHp << endl;
    }
}
```

```cpp
// src/main.cpp
#include <iostream>
#include "game/Party.h"
#include "game/Player.h"
#include "game/ui/Console.h"
#include "util/Util.h"
using namespace std;

int main()
{
    namespace ui = game::ui;

    game::Party party("Dawn");
    game::Player arin("Arin", 120);
    game::Player bora("Bora", 90);
    game::Player dain("Dain", 100);
    game::Player eun("Eun", 80);

    arin.JoinParty(party);
    bora.JoinParty(party);
    dain.JoinParty(party);
    eun.JoinParty(party);

    ui::PrintBox("Orc appears!");
    for (int turn = 0; turn < 4; turn++)
    {
        game::Player& target = party.PickRandom();
        int damage = util::RandomInt(10, 14);

        target.TakeDamage(damage);
        cout << "Orc의 공격! " << target.GetName() << "에게 " << damage << " 피해" << endl;
    }
    party.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin: Dawn 파티 합류
Bora: Dawn 파티 합류
Dain: Dawn 파티 합류
Eun: 파티가 가득 찼습니다
+--------------+
| Orc appears! |
+--------------+
Orc의 공격! Arin에게 11 피해
Orc의 공격! Dain에게 11 피해
Orc의 공격! Bora에게 14 피해
Orc의 공격! Dain에게 12 피해
[Dawn]
Arin [#########-] 109/120
Bora [########--] 76/90
Dain [#######---] 77/100
```

| 위치 | 쓰인 내용 |
|---|---|
| `util`, `game`, `game::ui` | 모듈마다 네임스페이스, 중첩 네임스페이스는 `namespace game::ui`로 |
| `main`의 `namespace ui = game::ui;` | 네임스페이스 별칭 |
| `Util.h`의 `MaxParty`, `g_rng`, `RandomInt`, `Clamp` | `inline constexpr` 상수, `inline` 변수, `inline` 함수라서 여러 `.cpp`가 포함해도 정의가 하나 |
| `Player.h`와 `Party.h` | 서로 참조와 포인터로만 쓰므로 전방 선언, 상대 헤더는 `.cpp`에서 포함 |
| `Console.cpp`의 `BarWidth`, `PrintEdge` | 이름 없는 네임스페이스로 파일 안에 숨김 |
| 모든 헤더 | `#pragma once`, 쓰는 표준 헤더를 스스로 포함, `using namespace std;` 없음 |
| 모든 `.cpp` | 자기 헤더를 맨 먼저 포함, `using namespace std;`는 `#include` 아래 |

- `Eun`은 `util::MaxParty`가 3이라 합류하지 못했습니다.
- `util::g_rng`는 `inline` 변수라서 `Party.cpp`와 `main.cpp`가 같은 난수 생성기 하나를 씁니다. 시드를 7로 고정했으므로 실행할 때마다 같은 결과가 나옵니다.

Visual Studio 프로젝트 파일 없이 이 구조를 빌드하는 CMake는 Chapter 25에서 다룹니다.

## 연습문제

여러 파일로 된 문제는 코드 블록 첫 줄의 주석이 파일 이름입니다.

### 쉬움

#### 1. 두 모듈의 Open

`shop`과 `inn` 두 네임스페이스에 각각 `void Open()`을 정의하고, `main`에서 두 함수를 차례로 부르세요. `shop::Open`은 `상점: Potion 50골드`, `inn::Open`은 `여관: 하룻밤 30골드`를 출력합니다.

**입력 예**

없음

**출력 예**

```text
상점: Potion 50골드
여관: 하룻밤 30골드
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

namespace shop
{
    void Open()
    {
        cout << "상점: Potion 50골드" << endl;
    }
}

namespace inn
{
    void Open()
    {
        cout << "여관: 하룻밤 30골드" << endl;
    }
}

int main()
{
    shop::Open();
    inn::Open();
    return 0;
}
```

이름이 같은 `Open`이 서로 다른 구역에 있으므로 충돌하지 않습니다. 밖에서는 구역 이름을 붙여 부릅니다.

</details>

#### 2. 모호한 이름 고치기

다음 프로그램은 C2872 "'count': 모호한 기호입니다"로 빌드되지 않습니다. 변수 이름 `count`는 그대로 두고, `using namespace std;`를 `using` 선언으로 바꿔 고치세요.

```cpp
#include <iostream>
using namespace std;

int count = 0;

int main()
{
    count += 3;
    cout << "처치 수: " << count << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
처치 수: 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using std::cout;
using std::endl;

int count = 0;

int main()
{
    count += 3;
    cout << "처치 수: " << count << endl;
    return 0;
}
```

`using namespace std;`는 `std::count`까지 들여와 전역 변수 `count`와 겹치게 합니다. 쓰는 이름 `cout`, `endl`만 선언하면 `std::count`는 보이지 않습니다.

</details>

#### 3. 중첩 네임스페이스와 별칭

`namespace game::data` 안에 아이템 이름을 받아 가격을 돌려주는 `int GetPrice(const string& name)`을 정의하세요. 가격은 `Potion` 50, `Elixir` 200, `Sword` 300이고 나머지는 0입니다. `main`에서는 별칭 `data`를 만들어 `data::GetPrice`로 부르고, 입력이 끝날 때까지 이름을 읽어 가격을 출력합니다.

**입력 예**

```text
Potion Sword Shield
```

**출력 예**

```text
Potion 50
Sword 300
Shield 0
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

namespace game::data
{
    int GetPrice(const string& name)
    {
        if (name == "Potion")
        {
            return 50;
        }
        if (name == "Elixir")
        {
            return 200;
        }
        if (name == "Sword")
        {
            return 300;
        }
        return 0;
    }
}

int main()
{
    namespace data = game::data;

    string name;
    while (cin >> name)
    {
        cout << name << " " << data::GetPrice(name) << endl;
    }
    return 0;
}
```

`namespace game::data`는 `game` 안에 `data`를 만든 것과 같습니다. 별칭 `data`는 `main` 안에서만 쓸 수 있습니다.

</details>

#### 4. LNK2005 고치기

다음 프로젝트는 링크에서 LNK2005 "이미 정의되어 있습니다"로 실패합니다. `Percent.h` 한 파일만 고쳐서 빌드되게 하세요.

```cpp
// Percent.h
#pragma once

int Percent(int value, int maxValue)
{
    return value * 100 / maxValue;
}
```

```cpp
// Hud.cpp
#include "Percent.h"
#include <iostream>
#include <string>
using namespace std;

void PrintHp(const string& name, int hp, int maxHp)
{
    cout << name << " HP " << Percent(hp, maxHp) << "%" << endl;
}
```

```cpp
// main.cpp
#include <iostream>
#include <string>
#include "Percent.h"
using namespace std;

void PrintHp(const string& name, int hp, int maxHp);

int main()
{
    PrintHp("Bora", 45, 90);
    cout << "Orc HP " << Percent(20, 80) << "%" << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Bora HP 50%
Orc HP 25%
```

<details><summary>정답</summary>

```cpp
// Percent.h
#pragma once

inline int Percent(int value, int maxValue)
{
    return value * 100 / maxValue;
}
```

**실행 결과**

```text
Bora HP 50%
Orc HP 25%
```

`Hud.cpp`와 `main.cpp`가 모두 `Percent.h`를 포함하므로 `Percent`의 정의가 두 개 생겼습니다. `inline`을 붙이면 여러 정의가 하나로 취급됩니다. 본문을 `Percent.cpp`로 옮기고 헤더에 선언만 남겨도 됩니다.

</details>

#### 5. 헤더에 넣어도 되는가

여러 `.cpp`가 포함하는 헤더에 다음 줄을 넣으려고 합니다. 넣어도 되면 O, 안 되면 X로 답하세요.

1. `int Add(int a, int b);`
2. `int g_turn = 0;`
3. `constexpr int MaxLevel = 99;`
4. `inline int g_turn = 0;`
5. `using namespace std;`
6. `class Item { public: int price = 0; };`
7. `void Heal(int& hp) { hp += 30; }`
8. `template <typename T> T Larger(T a, T b) { return a > b ? a : b; }`
9. `namespace { int s_count = 0; }`
10. `extern int g_turn;`

<details><summary>정답</summary>

| 번호 | 답 | 이유 |
|---|---|---|
| 1 | O | 함수 선언 |
| 2 | X | 전역 변수 정의, LNK2005 |
| 3 | O | `constexpr` 상수는 `.cpp`마다 따로 가진다 |
| 4 | O | `inline` 변수는 프로그램 전체에 하나 |
| 5 | X | 포함한 모든 파일로 퍼진다 |
| 6 | O | 클래스 정의 |
| 7 | X | 보통 함수의 정의, LNK2005. `inline`을 붙이면 O |
| 8 | O | 템플릿은 헤더에 둔다 |
| 9 | X | `.cpp`마다 다른 `s_count`가 생긴다 |
| 10 | O | `extern` 선언 |

</details>

### 보통

#### 6. 상점 모듈로 나누기

다음 한 파일 프로그램을 `Shop.h`, `Shop.cpp`, `main.cpp`로 나누세요. `GetPrice`는 `shop` 네임스페이스에 두고, `PrintLine`은 `Shop.cpp` 밖에서 보이지 않게 합니다. 헤더에는 `using namespace std;`를 쓰지 않습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

void PrintLine()
{
    cout << "----------" << endl;
}

int GetPrice(const string& item)
{
    PrintLine();
    if (item == "Potion")
    {
        return 50;
    }
    return 200;
}

int main()
{
    cout << "Potion " << GetPrice("Potion") << endl;
    cout << "Elixir " << GetPrice("Elixir") << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Potion ----------
50
Elixir ----------
200
```

<details><summary>정답</summary>

```cpp
// Shop.h
#pragma once
#include <string>

namespace shop
{
    int GetPrice(const std::string& item);
}
```

```cpp
// Shop.cpp
#include "Shop.h"
#include <iostream>
using namespace std;

namespace
{
    void PrintLine()
    {
        cout << "----------" << endl;
    }
}

namespace shop
{
    int GetPrice(const string& item)
    {
        PrintLine();
        if (item == "Potion")
        {
            return 50;
        }
        return 200;
    }
}
```

```cpp
// main.cpp
#include <iostream>
#include "Shop.h"
using namespace std;

int main()
{
    cout << "Potion " << shop::GetPrice("Potion") << endl;
    cout << "Elixir " << shop::GetPrice("Elixir") << endl;
    return 0;
}
```

- `Shop.h`는 `std::string`을 쓰므로 `<string>`을 스스로 포함하고 `std::`를 붙여 적습니다.
- `PrintLine`은 이름 없는 네임스페이스에 두어 `Shop.cpp` 안에서만 보입니다. 헤더에도 적지 않습니다.

</details>

#### 7. 순환 포함 풀기

`Player`는 맡은 퀘스트를, `Quest`는 담당 플레이어를 포인터로 가집니다. 두 헤더가 서로를 포함해 C2061 "구문 오류: 식별자 'Player'"가 납니다. 헤더가 서로 포함하지 않게 고치고, `Player.cpp`와 `Quest.cpp`를 작성해 아래 `main.cpp`가 출력 예처럼 동작하게 하세요. `Player::Accept`는 퀘스트를 기억하고 `quest.SetOwner(*this)`를 부르며, `Quest::PrintInfo`는 담당자가 없으면 `없음`을 출력합니다.

```cpp
// Player.h
#pragma once
#include <string>
#include "Quest.h"

class Player
{
public:
    explicit Player(const std::string& name);
    const std::string& GetName() const;
    void Accept(Quest& quest);

private:
    std::string m_name;
    Quest* m_quest = nullptr;
};
```

```cpp
// Quest.h
#pragma once
#include <string>
#include "Player.h"

class Quest
{
public:
    explicit Quest(const std::string& title);
    void SetOwner(Player& player);
    void PrintInfo() const;

private:
    std::string m_title;
    Player* m_owner = nullptr;
};
```

```cpp
// main.cpp
#include "Player.h"
#include "Quest.h"

int main()
{
    Player arin("Arin");
    Quest quest("Slime x5");

    quest.PrintInfo();
    arin.Accept(quest);
    quest.PrintInfo();
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Slime x5 담당: 없음
Slime x5 담당: Arin
```

<details><summary>정답</summary>

두 헤더의 `#include "Quest.h"`, `#include "Player.h"`를 전방 선언으로 바꿉니다. `main.cpp`는 그대로입니다.

```cpp
// Player.h
#pragma once
#include <string>

class Quest;

class Player
{
public:
    explicit Player(const std::string& name);
    const std::string& GetName() const;
    void Accept(Quest& quest);

private:
    std::string m_name;
    Quest* m_quest = nullptr;
};
```

```cpp
// Quest.h
#pragma once
#include <string>

class Player;

class Quest
{
public:
    explicit Quest(const std::string& title);
    void SetOwner(Player& player);
    void PrintInfo() const;

private:
    std::string m_title;
    Player* m_owner = nullptr;
};
```

```cpp
// Player.cpp
#include "Player.h"
#include "Quest.h"
using namespace std;

Player::Player(const string& name)
    : m_name(name)
{
}

const string& Player::GetName() const
{
    return m_name;
}

void Player::Accept(Quest& quest)
{
    m_quest = &quest;
    quest.SetOwner(*this);
}
```

```cpp
// Quest.cpp
#include "Quest.h"
#include <iostream>
#include "Player.h"
using namespace std;

Quest::Quest(const string& title)
    : m_title(title)
{
}

void Quest::SetOwner(Player& player)
{
    m_owner = &player;
}

void Quest::PrintInfo() const
{
    cout << m_title << " 담당: ";
    if (m_owner == nullptr)
    {
        cout << "없음" << endl;
    }
    else
    {
        cout << m_owner->GetName() << endl;
    }
}
```

**실행 결과**

```text
Slime x5 담당: 없음
Slime x5 담당: Arin
```

- 두 헤더는 상대를 포인터와 참조로만 쓰므로 `class Quest;`, `class Player;`로 충분합니다.
- `Player::Accept`는 `quest.SetOwner`를 부르므로 `Player.cpp`가 `Quest.h`를, `Quest::PrintInfo`는 `m_owner->GetName()`을 부르므로 `Quest.cpp`가 `Player.h`를 포함합니다.

</details>

#### 8. 설정을 `inline` 변수로 공유하기

`Settings.h`에 `game::settings` 네임스페이스를 만들고 난이도 변수 `g_difficulty`(처음 값 1)와 상수 `MaxDifficulty`(값 3)를 정의하세요. `Battle.cpp`의 `game::MonsterAttack(int baseAttack)`은 `baseAttack * 난이도`를 돌려줍니다. `main`은 난이도를 입력받아 1\~3 범위로 맞춰 저장한 뒤, 공격력 8인 Goblin의 실제 공격력을 출력합니다. `Battle.h`는 선언만 가집니다.

**입력 예**

```text
5
```

**출력 예**

```text
난이도 3
Goblin 공격력 24
```

<details><summary>정답</summary>

```cpp
// Settings.h
#pragma once

namespace game::settings
{
    inline int g_difficulty = 1;
    inline constexpr int MaxDifficulty = 3;
}
```

```cpp
// Battle.h
#pragma once

namespace game
{
    int MonsterAttack(int baseAttack);
}
```

```cpp
// Battle.cpp
#include "Battle.h"
#include "Settings.h"

int game::MonsterAttack(int baseAttack)
{
    return baseAttack * settings::g_difficulty;
}
```

```cpp
// main.cpp
#include <iostream>
#include "Battle.h"
#include "Settings.h"
using namespace std;

int main()
{
    namespace settings = game::settings;

    int level = 0;
    cin >> level;
    if (level < 1)
    {
        level = 1;
    }
    if (level > settings::MaxDifficulty)
    {
        level = settings::MaxDifficulty;
    }
    settings::g_difficulty = level;

    cout << "난이도 " << settings::g_difficulty << endl;
    cout << "Goblin 공격력 " << game::MonsterAttack(8) << endl;
    return 0;
}
```

- `inline int g_difficulty`는 `Battle.cpp`와 `main.cpp`에 정의가 하나씩 들어가도 프로그램 전체에서 변수 하나입니다. `main`이 저장한 3을 `Battle.cpp`가 그대로 읽었습니다. `inline`을 빼면 LNK2005가 납니다.
- `game::MonsterAttack`의 본문은 `game` 구역 안으로 취급되므로 `settings::g_difficulty`로 적을 수 있습니다.

</details>

### 어려움

#### 9. 세 클래스의 헤더 설계

`Player`, `Guild`, `Quest` 세 클래스의 헤더를 설계하세요. 세 헤더는 서로를 하나도 포함하지 않고 전방 선언만 씁니다. 각 헤더는 빈 `.cpp`의 맨 위에 혼자 포함해도 컴파일되어야 합니다. 멤버 함수의 본문은 `.cpp`에 둔다고 보고 선언만 적습니다.

- `Player`: 이름, 소속 길드 `Guild*`, 맡은 퀘스트 목록. `Join(Guild& guild)`, `Accept(Quest& quest)`, `GetName()`.
- `Guild`: 이름, 길드원 목록. `AddMember(Player& player)`, `GetName()`, 가장 퀘스트가 많은 길드원을 돌려주는 `GetBestMember()`.
- `Quest`: 제목, 담당자 `Player*`. `SetOwner(Player& player)`, `GetOwner()`.

그다음 `Player.cpp`, `Guild.cpp`, `Quest.cpp`가 각각 어떤 헤더를 포함해야 하는지 include 그래프로 그리세요. `Player::Join`은 `guild.AddMember(*this)`, `Player::Accept`는 `quest.SetOwner(*this)`, `Guild::GetBestMember`는 길드원의 퀘스트 수를 비교하고, `Quest`의 함수는 포인터를 저장하고 돌려주기만 합니다.

**입력 예**

없음

**출력 예**

세 헤더가 각각 혼자 포함되어도 컴파일되고, 헤더 사이의 화살표가 없는 include 그래프.

<details><summary>정답</summary>

```cpp
// Player.h
#pragma once
#include <string>
#include <vector>

class Guild;
class Quest;

class Player
{
public:
    explicit Player(const std::string& name);

    const std::string& GetName() const;
    int GetQuestCount() const;
    void Join(Guild& guild);
    void Accept(Quest& quest);

private:
    std::string m_name;
    Guild* m_guild = nullptr;
    std::vector<Quest*> m_quests;
};
```

```cpp
// Guild.h
#pragma once
#include <string>
#include <vector>

class Player;

class Guild
{
public:
    explicit Guild(const std::string& name);

    const std::string& GetName() const;
    void AddMember(Player& player);
    Player* GetBestMember() const;

private:
    std::string m_name;
    std::vector<Player*> m_members;
};
```

```cpp
// Quest.h
#pragma once
#include <string>

class Player;

class Quest
{
public:
    explicit Quest(const std::string& title);

    void SetOwner(Player& player);
    Player* GetOwner() const;

private:
    std::string m_title;
    Player* m_owner = nullptr;
};
```

```text
Player.cpp ──▶ Player.h, Guild.h, Quest.h    guild.AddMember, quest.SetOwner를 부른다
Guild.cpp  ──▶ Guild.h, Player.h             member->GetQuestCount()를 부른다
Quest.cpp  ──▶ Quest.h                       포인터를 저장하고 돌려주기만 한다
```

- 세 헤더는 상대를 포인터, 참조, 포인터의 `vector`로만 쓰므로 전방 선언으로 충분합니다. `std::string`, `std::vector`는 직접 포함합니다.
- `Guild::GetBestMember`가 퀘스트 수를 비교하려면 `Player`에 `GetQuestCount()`가 있어야 하므로 `Player.h`에 더했습니다.
- `Quest.cpp`는 `Player`의 멤버를 쓰지 않으므로 `Player.h`가 필요 없습니다. 전방 선언만으로 `Player*`를 저장하고 돌려줄 수 있습니다.

</details>

#### 10. 망가진 프로젝트 고치기

다음 프로젝트를 빌드하면 오류가 납니다. 메시지만 보고 원인을 찾아 네 파일을 고치세요. 컴파일 오류를 모두 고치면 링크 오류가 새로 나타납니다. 같은 원인에서 이어진 오류는 `...`로 줄였습니다.

```cpp
// Util.h
#pragma once
#include <iostream>
using namespace std;

int Discount(int price)
{
    return price * 9 / 10;
}
```

```cpp
// Shop.h
#pragma once

namespace shop
{
    int GetPrice(const std::string& item);
    int Buy(const std::string& item, int gold);
}
```

```cpp
// Shop.cpp
#include "Shop.h"
#include "Util.h"

int GetPrice(const string& item)
{
    if (item == "Potion")
    {
        return 50;
    }
    return 200;
}

namespace shop
{
    int Buy(const string& item, int gold)
    {
        int price = Discount(GetPrice(item));

        cout << item << " " << price << "골드" << endl;
        return gold - price;
    }
}
```

```cpp
// main.cpp
#include "Util.h"
#include "Shop.h"

int count = 0;

int main()
{
    int gold = 300;

    gold = Buy("Potion", gold);
    count++;
    gold = shop::Buy("Elixir", gold);
    count++;
    cout << "구매 " << count << "번, 남은 골드 " << gold << endl;
    cout << "할인 전 Elixir " << shop::GetPrice("Elixir") << endl;
    return 0;
}
```

**빌드 결과**

```text
Shop.h(6): error C2039: 'string': 'std'의 멤버가 아닙니다.
...
Shop.cpp(18): error C2664: 'int shop::GetPrice(const int)': 인수 1을(를) 'const std::string'에서 'const int'(으)로 변환할 수 없습니다.
...
main.cpp(11): error C3861: 'Buy': 식별자를 찾을 수 없습니다.
main.cpp(12): error C2872: 'count': 모호한 기호입니다.
...
```

**컴파일 오류를 고친 뒤의 빌드 결과**

```text
main.obj : error LNK2005: "int __cdecl Discount(int)" (?Discount@@YAHH@Z)이(가) Shop.obj에 이미 정의되어 있습니다.
Shop.obj : error LNK2019: "int __cdecl shop::GetPrice(class std::basic_string<char,struct std::char_traits<char>,class std::allocator<char> > const &)" (?GetPrice@shop@@YAHAEBV?$basic_string@DU?$char_traits@D@std@@V?$allocator@D@2@@std@@@Z)"int __cdecl shop::Buy(class std::basic_string<char,struct std::char_traits<char>,class std::allocator<char> > const &,int)" (?Buy@shop@@YAHAEBV?$basic_string@DU?$char_traits@D@std@@V?$allocator@D@2@@std@@H@Z) 함수에서 참조되는 확인할 수 없는 외부 기호
main.obj : error LNK2001: 확인할 수 없는 외부 기호 "int __cdecl shop::GetPrice(class std::basic_string<char,struct std::char_traits<char>,class std::allocator<char> > const &)" (?GetPrice@shop@@YAHAEBV?$basic_string@DU?$char_traits@D@std@@V?$allocator@D@2@@std@@@Z)
CppStudy.exe : fatal error LNK1120: 1개의 확인할 수 없는 외부 참조입니다.
```

**입력 예**

없음

**출력 예**

```text
Potion 45골드
Elixir 180골드
구매 2번, 남은 골드 75
할인 전 Elixir 200
```

<details><summary>정답</summary>

```cpp
// Util.h
#pragma once

inline int Discount(int price)
{
    return price * 9 / 10;
}
```

```cpp
// Shop.h
#pragma once
#include <string>

namespace shop
{
    int GetPrice(const std::string& item);
    int Buy(const std::string& item, int gold);
}
```

```cpp
// Shop.cpp
#include "Shop.h"
#include <iostream>
#include "Util.h"
using namespace std;

namespace shop
{
    int GetPrice(const string& item)
    {
        if (item == "Potion")
        {
            return 50;
        }
        return 200;
    }

    int Buy(const string& item, int gold)
    {
        int price = Discount(GetPrice(item));

        cout << item << " " << price << "골드" << endl;
        return gold - price;
    }
}
```

```cpp
// main.cpp
#include <iostream>
#include "Shop.h"
#include "Util.h"

int count = 0;

int main()
{
    int gold = 300;

    gold = shop::Buy("Potion", gold);
    count++;
    gold = shop::Buy("Elixir", gold);
    count++;
    std::cout << "구매 " << count << "번, 남은 골드 " << gold << std::endl;
    std::cout << "할인 전 Elixir " << shop::GetPrice("Elixir") << std::endl;
    return 0;
}
```

| 오류 | 원인 | 고친 곳 |
|---|---|---|
| `Shop.h`의 C2039 `'string': 'std'의 멤버가 아닙니다` | `Shop.h`가 `<string>`을 포함하지 않았다. `Shop.cpp`가 `Shop.h`를 맨 먼저 포함해서 드러났다 | `Shop.h`에 `#include <string>` |
| `main.cpp`의 C3861 `'Buy': 식별자를 찾을 수 없습니다` | `Buy`는 `shop` 구역 안에 있다 | `shop::Buy` |
| `main.cpp`의 C2872 `'count': 모호한 기호입니다` | `Util.h`의 `using namespace std;`가 `main.cpp`로 퍼졌다 | `Util.h`에서 지운다 |
| LNK2019, LNK2001 `shop::GetPrice` | `GetPrice`를 `shop` 밖에 정의했다 | 정의를 `namespace shop` 안으로 |
| LNK2005 `Discount` | 헤더의 보통 함수 정의를 두 `.cpp`가 포함했다 | `inline` |

`Util.h`에서 `using namespace std;`와 `<iostream>`을 지웠으므로 `Shop.cpp`는 둘을 직접 적고, `main.cpp`는 `std::cout`으로 씁니다. `main.cpp`에 `using namespace std;`를 다시 적으면 `count` 충돌이 되살아납니다.

</details>

---

[<< 이전 문서](./23-const-correctness.md) / [다음 문서 >>](./25-cmake-basics.md)

[상위 문서로 돌아가기](./README.md)
