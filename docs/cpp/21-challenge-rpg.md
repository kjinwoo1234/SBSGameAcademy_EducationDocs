# Chapter 21 도전! 콘솔 RPG 구조화

## 학습 목표

- 게임의 기능을 클래스 책임으로 나누고 클래스 사이의 의존 방향을 정할 수 있다.
- 아이템과 몬스터 정보를 코드와 분리해 `map`과 파일로 관리할 수 있다.
- 다형성과 `std::function`을 필요한 곳에 골라 쓸 수 있다.
- 잘못된 입력과 파일 오류를 예외로 처리해 프로그램이 멈추지 않게 할 수 있다.
- 알고리즘과 람다로 목록을 원하는 기준에 따라 정렬할 수 있다.
- 저장과 불러오기를 RAII와 예외에 맞춰 안전하게 구현할 수 있다.

## 본문

### 21-1 만들 게임

C 과정의 마지막 장(C Chapter 28)에서 구조체와 함수로 콘솔 텍스트 RPG를 만들었습니다. 같은 종류의 게임을 C++로 다시 만듭니다. 새 문법은 하나도 나오지 않습니다. Chapter 01부터 Chapter 20까지 배운 클래스, 상속, 다형성, 스마트 포인터, 파일 스트림, 컨테이너, 알고리즘, 람다, 예외를 한 프로그램 안에서 제자리에 놓는 연습입니다.

만들 게임의 이름은 **던전 RPG**입니다. 마을과 던전을 오가며 몬스터와 싸우고, 레벨을 올리고, 아이템을 사고, 진행 상황을 파일에 저장합니다. 완성된 게임을 한 번 플레이한 화면입니다. `>` 뒤의 글자는 플레이어가 입력한 것입니다.

**실행 결과**

```text
===== 던전 RPG =====
1.새 게임 0.종료 > 1
이름 > Arin
Arin의 모험이 시작됩니다.
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 4
Arin HP 120/120  Lv.1  공격력 15  경험치 0/15  골드 100
가방: Potion x2
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 2
===== 상점 ===== 가진 골드 100
1.구매 2.판매 0.나가기 > 1
 1. Potion       50골드  HP를 30 회복한다
 2. HiPotion    120골드  HP를 80 회복한다
 3. Elixir      200골드  HP를 모두 회복한다
 4. ExpBook     300골드  경험치를 50 얻는다
살 아이템 번호(0.취소) > 1
Potion 구매 완료. 남은 골드 50
===== 상점 ===== 가진 골드 50
1.구매 2.판매 0.나가기 > 0
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 1
던전 1층에 들어왔습니다.
[1층] 1.앞으로 2.마을로 > 1
Goblin이(가) 나타났습니다!
[Arin HP 120/120] vs [Goblin HP 45/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 17 피해
Goblin의 공격! Arin에게 8 피해
[Arin HP 112/120] vs [Goblin HP 28/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 15 피해
Goblin의 공격! 치명타! Arin에게 12 피해
[Arin HP 100/120] vs [Goblin HP 13/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 12 피해
Goblin의 공격! Arin에게 7 피해
[Arin HP 93/120] vs [Goblin HP 1/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 12 피해
Goblin 처치! 경험치 10, 골드 20 획득
[1층] 1.앞으로 2.마을로 > 1
Slime이(가) 나타났습니다!
[Arin HP 93/120] vs [Slime HP 30/30]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 17 피해
Slime의 공격! Arin에게 5 피해
[Arin HP 88/120] vs [Slime HP 13/30]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! 치명타! Slime에게 26 피해
Slime 처치! 경험치 6, 골드 10 획득
레벨 업! Lv.2 최대 HP 140, 공격력 19
* Slime이(가) 떨어뜨린 Potion 1개를 주웠습니다
[1층] 1.앞으로 2.마을로 > 1
* 조용한 통로입니다. 아무 일도 없었습니다
[1층] 1.앞으로 2.마을로 > 2
마을로 돌아갑니다.
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 3
30골드를 내고 푹 쉬었습니다. HP 140/140
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 5
저장했습니다.
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 0
===== 던전 RPG =====
1.새 게임 2.이어하기 0.종료 > 0
게임을 종료합니다.
```

화면은 네 가지입니다. 처음에 나오는 **타이틀**, 상점·여관·저장이 있는 **마을**, 한 걸음씩 나아가는 **던전**, 몬스터를 만났을 때의 **전투**입니다. 쓰러지면 게임 오버 화면을 거쳐 타이틀로 돌아갑니다.

| 기능 | 내용 |
|---|---|
| 타이틀 | 새 게임, 이어하기, 종료. 이어하기는 세이브 파일이 있을 때만 나옴 |
| 마을 | 던전 입장, 상점(구매·판매), 여관(30골드로 HP 모두 회복), 상태 보기, 저장 |
| 던전 | 한 걸음마다 몬스터·보물 상자·내려가는 계단·빈 통로 가운데 하나가 무작위로 나옴. 깊은 층일수록 강한 몬스터 |
| 전투 | 공격, 아이템 사용, 도망. 피해량은 공격력의 80\~120%이고 15% 확률로 치명타(2배) |
| 몬스터 | `monsters.txt` 파일에서 읽음. 몇몇 몬스터는 특수 행동을 함 |
| 아이템 | `Potion`, `HiPotion`, `Elixir`, `ExpBook` 네 가지. 아이템마다 효과가 다름 |
| 성장 | 경험치가 `레벨 × 15`에 닿으면 레벨 업. 최대 HP +20, 공격력 +4, HP 모두 회복 |
| 저장 | `save.txt`에 텍스트로 저장. 저장 도중 오류가 나도 이전 저장이 망가지지 않음 |
| 오류 처리 | 잘못된 입력, 망가진 파일, 예상하지 못한 오류가 나도 프로그램이 멈추지 않음 |

C Chapter 28의 게임과 비교하면, 하는 일은 비슷하지만 만드는 재료가 바뀌었습니다.

| 부분 | C Chapter 28 | 이번 구현 |
|---|---|---|
| 캐릭터 | `struct Character`를 품은 `Player`, `Monster` 구조체와 `print_player` 같은 함수 | 추상 클래스 `Character`와 파생 클래스 `Player`, `Monster` (Chapter 11, 13, 15) |
| 몬스터 종류 | 코드 안의 고정 배열 `MONSTER_TABLE` | `monsters.txt` 파일을 읽어 만든 `vector` (Chapter 06, 12) |
| 아이템 | `int potion` 하나 | 아이템 정보 `map`과 가방 `unordered_map` (Chapter 18) |
| 아이템 효과 | `use_potion` 함수 하나 | 아이템마다 다른 람다를 `function`에 담음 (Chapter 19) |
| 난수 | `rand`, `srand(time(NULL))` | `mt19937`을 감싼 `Random` 클래스 (Chapter 19) |
| 메뉴 입력 | `scanf("%d", ...)` | `getline`과 `stoi`, 예외로 잘못된 입력 처리 (Chapter 07, 20) |
| 오류 알림 | `load_game`이 0 또는 1을 돌려줌 | 예외 클래스를 던지고 받음 (Chapter 20) |
| 파일 | `FILE *`, `fprintf`, `fscanf` | `ofstream`, `ifstream`, `istringstream` (Chapter 12) |
| 안전한 저장 | `save.txt`에 바로 씀 | 임시 파일에 쓴 뒤 이름을 바꾸는 `SaveGuard` (Chapter 20) |
| 화면 흐름 | `main` 안의 `while`과 `switch` | `GameState` 열거형과 `Game` 클래스 (Chapter 04, 11) |
| 객체 수명 | 지역 구조체 변수 | `unique_ptr<Monster>`, `unique_ptr<Player>` (Chapter 10) |

C 버전은 한 파일로 완성한 뒤 마지막 단계에서 파일을 나누었습니다. 이번에는 처음부터 클래스마다 `.h`와 `.cpp`를 따로 만듭니다(Chapter 11).

### 21-2 구조 잡기

큰 프로그램은 코드보다 **누가 무엇을 맡는지**를 먼저 정합니다. 클래스 하나가 한 가지 일만 맡으면, 고칠 일이 생겼을 때 어느 파일을 열어야 하는지 바로 알 수 있습니다(Chapter 15, Chapter 16).

**클래스와 책임**

| 클래스 | 맡는 일 | 아는 클래스 |
|---|---|---|
| `Random` | 범위 안의 정수 뽑기, 확률 판정 | 없음 |
| 입력 도우미 함수 | 번호와 이름을 검사하며 입력받기 | 없음 |
| `Character` | 이름, HP, 최대 HP, 공격력. 피해 받기와 회복 | 없음 |
| `Player` | 레벨, 경험치, 골드, 가방. 레벨 업 | `Character`, `Inventory` |
| `Monster` | 보상 경험치와 골드, 특수 행동 | `Character`, `Player` |
| `Inventory` | 아이템 이름별 개수 | 없음 |
| `ItemDatabase` | 아이템의 가격, 설명, 효과 | `Player` |
| `MonsterFactory` | `monsters.txt`를 읽고 층에 맞는 몬스터 만들기 | `Monster`, `Random` |
| `Battle` | 몬스터 한 마리와의 전투 한 번 | `Player`, `Monster`, `ItemDatabase`, `Random` |
| `Town` | 상점, 여관, 상태 보기 | `Player`, `ItemDatabase` |
| `Dungeon` | 층과 걸음, 걸음마다 일어나는 일 | `Player`, `ItemDatabase`, `MonsterFactory`, `Battle`, `Random` |
| `SaveSystem` | `save.txt`에 쓰고 읽기 | `Player`, `ItemDatabase` |
| `Game` | 지금 어느 화면인지 기억하고 화면을 바꿈 | 위의 거의 모든 클래스 |

"아는 클래스"는 그 클래스의 헤더를 `#include`해야 하는 클래스입니다. 이 관계를 그림으로 그리면 화살표가 한 방향으로만 흐릅니다.

```text
                          main
                            |
                            v
                          Game ---------------------------+
                   /    |      \            \             |
                  v     v       v            v            v
               Town  Dungeon  SaveSystem  MonsterFactory  Random
                 |    |    \       |            |
                 |    v     \      |            v
                 |  Battle   +-----|-------> Monster
                 |    |            |            |
                 v    v            v            v
              ItemDatabase -----> Player <------+
                                   |
                         +---------+---------+
                         v                   v
                     Character           Inventory
```

- 위쪽은 게임의 흐름을 정하는 클래스이고, 아래쪽은 데이터를 담는 클래스입니다.
- 아래쪽 클래스는 위쪽 클래스를 모릅니다. `Player`는 자기가 마을에 있는지 던전에 있는지 모르고, 알 필요도 없습니다. 그래서 `Player`를 고쳐도 `Town`이나 `Game`의 코드는 바뀌지 않는 경우가 많고, 거꾸로 `Town`을 고쳐도 `Player`는 다시 볼 필요가 없습니다.
- 화살표가 원을 그리며 되돌아오는 곳이 없습니다. A가 B를 알고 B도 A를 알면, 두 헤더가 서로를 `#include`하게 되어 컴파일이 꼬입니다. 처음부터 한 방향으로 정해 두면 이 문제가 생기지 않습니다.

**화면 상태**

`Game`은 지금 어느 화면에 있는지를 범위 있는 열거형(Chapter 04)으로 기억합니다.

```cpp
enum class GameState { Title, Town, Dungeon, GameOver, Quit };
```

| 상태 | 하는 일 | 다음 상태 |
|---|---|---|
| `Title` | 새 게임 또는 이어하기 | `Town`, `Quit` |
| `Town` | 마을 메뉴 하나 처리 | `Town`, `Dungeon`, `Title` |
| `Dungeon` | 던전 탐험 한 번 | `Town`, `GameOver` |
| `GameOver` | 결과 출력 | `Title` |
| `Quit` | 반복을 끝냄 | 없음 |

**만드는 순서**

아래쪽 클래스부터 만듭니다. 아래쪽 클래스는 다른 클래스를 모르므로 혼자서도 테스트할 수 있습니다. 단계마다 그 단계까지의 파일만으로 빌드되는 테스트용 `main.cpp`를 함께 만들고, 실행해서 확인한 뒤 다음 단계로 넘어갑니다.

| 단계 | 절 | 만드는 것 | 다시 쓰는 내용 |
|---|---|---|---|
| 1단계 | 21-3 | `Random`, 입력 도우미 | `<random>` (19-17), 예외 (20-5), `getline` (07-8) |
| 2단계 | 21-4 | `Character`, `Player`, `Monster` | 상속, 가상 함수, 추상 클래스 (Chapter 13 \~ 15), `function` (19-16) |
| 3단계 | 21-5 | `ItemDatabase` | `map` (18-9), `find` (18-11), 직접 만든 예외 (20-8) |
| 4단계 | 21-6 | `Inventory` | `unordered_map` (18-13), `sort`와 람다 (19-7) |
| 5단계 | 21-7 | `MonsterFactory`, `monsters.txt` | `istringstream` (12-11), `unique_ptr` (Chapter 10) |
| 6단계 | 21-8 | `Battle` | 턴 루프 (Chapter 16), 범위 있는 열거형 (Chapter 04) |
| 7단계 | 21-9 | `Town` | `sort`와 람다 (19-7), `setw` (Chapter 01), 예외 |
| 8단계 | 21-10 | `Dungeon` | `queue` (18-8), 확률 (19-17) |
| 9단계 | 21-11 | `SaveSystem` | 파일 스트림 (Chapter 12), RAII 가드 (20-13) |
| 10단계 | 21-12 | `Game`과 최종 `main` | 상태 기계, 마지막 `catch` (20-7) |

**프로젝트 준비**

1. Visual Studio에서 C++ 「콘솔 앱」 프로젝트를 새로 만들고 이름을 `DungeonRPG`로 정합니다(Chapter 01). 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다.
2. 만들어진 소스 파일의 이름을 `main.cpp`로 바꿉니다. 솔루션 탐색기에서 파일을 클릭하고 `F2`를 누르면 이름을 바꿀 수 있습니다.
3. 헤더 파일은 솔루션 탐색기의 「헤더 파일」을 마우스 오른쪽 버튼으로 클릭하고 「추가 → 새 항목」에서 「헤더 파일(.h)」을, 소스 파일은 「소스 파일」에서 「C++ 파일(.cpp)」을 골라 추가합니다(Chapter 11).
4. `monsters.txt` 같은 데이터 파일은 `.vcxproj` 파일이 있는 프로젝트 폴더에 만듭니다. `Ctrl + F5`로 실행하면 프로그램이 이 폴더를 기준으로 파일을 찾습니다(Chapter 12).

모든 코드 블록의 첫 줄에는 파일 이름이 주석으로 적혀 있습니다. 헤더 파일에는 `using namespace std;`를 쓰지 않고 `std::string`처럼 `std::`를 붙입니다. 헤더는 여러 `.cpp` 파일에 그대로 복사되어 들어가므로, 헤더에 쓴 `using namespace std;`는 그 헤더를 포함한 모든 파일에 퍼지기 때문입니다(Chapter 11). `.cpp` 파일에는 지금까지처럼 `using namespace std;`를 씁니다.

### 21-3 1단계: `Random`과 입력 도우미

게임의 거의 모든 클래스가 쓰는 도구 두 가지를 먼저 만듭니다. 무작위 수를 뽑는 `Random` 클래스와, 메뉴 번호를 안전하게 입력받는 함수입니다.

**`Random` 클래스**

19-17에서 `mt19937` 엔진과 `uniform_int_distribution`으로 난수를 만들었습니다. 게임에서는 "1부터 6까지 하나", "30% 확률로 성공" 같은 말을 아주 자주 합니다. 그때마다 분포 객체를 만드는 코드를 쓰지 않도록 엔진을 클래스 하나에 넣고, 게임에서 쓰는 말 그대로 멤버 함수 이름을 붙입니다.

```cpp
// Random.h
#pragma once
#include <random>

class Random
{
public:
    Random(unsigned int seed);

    int Range(int lo, int hi);
    bool Chance(int percent);

private:
    std::mt19937 m_gen;
};
```

```cpp
// Random.cpp
#include "Random.h"
using namespace std;

Random::Random(unsigned int seed)
    : m_gen(seed)
{
}

int Random::Range(int lo, int hi)
{
    uniform_int_distribution<int> dist(lo, hi);
    return dist(m_gen);
}

bool Random::Chance(int percent)
{
    return Range(1, 100) <= percent;
}
```

- `Range(lo, hi)`는 `lo` 이상 `hi` 이하의 정수 하나를 돌려줍니다. 분포 객체는 범위만 기억하는 가벼운 객체라서 부를 때마다 만들어도 됩니다. 난수의 흐름을 기억하는 것은 엔진 `m_gen`입니다.
- `Chance(30)`은 1부터 100까지 하나를 뽑아 30 이하이면 `true`입니다. 100번 부르면 30번 정도 `true`가 나옵니다.
- 생성자가 시드를 받습니다. 시드가 같으면 같은 순서로 수가 나오므로, 개발하는 동안에는 `42`처럼 고정한 시드로 같은 장면을 다시 볼 수 있습니다. C Chapter 28에서 `srand`에 고정 값을 넣어 같은 결과를 다시 본 것과 같은 방법입니다.
- 게임 전체에서 `Random` 객체는 하나만 만들고, 필요한 클래스에는 참조 `Random&`로 넘깁니다. 값으로 넘기면 엔진이 복사되어, 복사본과 원본이 똑같은 수를 차례로 내놓게 됩니다.

**입력 도우미**

C에서 `scanf("%d", &n)`에 글자를 넣으면 입력 버퍼에 글자가 남아 메뉴가 끝없이 반복되었습니다. Chapter 05에서는 `cin.clear()`와 `cin.ignore()`로 이 상태를 고쳤습니다. 여기서는 다른 방법을 씁니다. 한 줄을 통째로 `getline`으로 읽고(07-8), 그 문자열을 숫자로 바꿉니다. 바꿀 수 없으면 예외를 던지고, 받는 쪽에서 잡아 다시 묻습니다(20-5). 한 줄을 통째로 읽었으므로 입력 버퍼에 남는 것이 없습니다.

```cpp
// Input.h
#pragma once
#include <string>

int ParseNumber(const std::string& text);
int ReadInt(const std::string& prompt, int lo, int hi);
std::string ReadName(const std::string& prompt);
```

```cpp
// Input.cpp
#include <iostream>
#include <stdexcept>
#include <string>
#include "Input.h"
using namespace std;

static string ReadLine(const string& prompt)
{
    cout << prompt;
    string line;
    if (!getline(cin, line))
    {
        throw runtime_error("입력이 끝났습니다");
    }
    return line;
}

int ParseNumber(const string& text)
{
    if (text.empty())
    {
        throw invalid_argument("값이 비어 있습니다");
    }
    for (char c : text)
    {
        if (c < '0' || c > '9')
        {
            throw invalid_argument("숫자가 아닙니다: " + text);
        }
    }

    try
    {
        return stoi(text);
    }
    catch (const out_of_range&)
    {
        throw out_of_range("숫자가 너무 큽니다: " + text);
    }
}

int ReadInt(const string& prompt, int lo, int hi)
{
    while (true)
    {
        string line = ReadLine(prompt);
        try
        {
            int value = ParseNumber(line);
            if (value >= lo && value <= hi)
            {
                return value;
            }
            cout << lo << "부터 " << hi << "까지의 번호를 입력하세요." << endl;
        }
        catch (const exception& e)
        {
            cout << e.what() << endl;
        }
    }
}

string ReadName(const string& prompt)
{
    while (true)
    {
        string name = ReadLine(prompt);
        if (!name.empty() && name.size() <= 12 && name.find(' ') == string::npos)
        {
            return name;
        }
        cout << "이름은 공백 없이 12자 이하로 입력하세요." << endl;
    }
}
```

함수 네 개가 하는 일은 다음과 같습니다.

| 함수 | 하는 일 | 실패할 때 |
|---|---|---|
| `ReadLine` | 안내 문구를 출력하고 한 줄을 읽음 | 입력이 끝나면 `runtime_error` |
| `ParseNumber` | 0과 양의 정수만 `int`로 바꿈 | 숫자가 아니면 `invalid_argument`, 너무 크면 `out_of_range` |
| `ReadInt` | `lo`부터 `hi`까지의 번호를 받을 때까지 다시 물음 | 입력이 끝났을 때만 예외가 밖으로 나감 |
| `ReadName` | 공백 없는 12자 이하의 이름을 받을 때까지 다시 물음 | 입력이 끝났을 때만 예외가 밖으로 나감 |

- `ParseNumber`는 `stoi`를 부르기 전에 모든 글자가 숫자인지 먼저 검사합니다. `stoi("2abc")`는 예외 없이 `2`를 돌려주고, `stoi(" 3")`과 `stoi("-1")`도 성공합니다. 메뉴 입력에서는 이런 입력을 모두 잘못된 입력으로 보아야 하므로 직접 검사합니다.
- 숫자만으로 된 문자열이라도 `int`의 범위를 넘으면 `stoi`가 `out_of_range`를 던집니다. 이 예외를 잡아 사람이 읽기 좋은 메시지를 담은 `out_of_range`로 다시 던집니다.
- `ReadInt`는 `exception&`로 잡아 메시지만 출력하고 다시 묻습니다. `invalid_argument`와 `out_of_range`가 모두 `exception`에서 파생되었으므로 `catch` 하나로 둘 다 받습니다(20-6).
- `ReadLine`은 `ReadInt`의 `try` 밖에서 부릅니다. 입력이 끝났을 때(`Ctrl + Z`) 다시 물어도 소용이 없으므로, 그 예외는 잡지 않고 호출한 쪽으로 보냅니다. 이 예외를 받는 곳은 21-12의 `Game`입니다.
- `ReadLine` 앞의 `static`은 이 함수를 `Input.cpp` 안에서만 쓰게 합니다. C Chapter 27에서 본 파일 범위 `static`과 같습니다. 다른 파일에서 쓸 함수만 `Input.h`에 선언했습니다.

**확인용 `main.cpp`**

두 도구를 시험하는 `main.cpp`입니다. 단계마다 이렇게 그 단계까지의 파일만으로 빌드되는 `main.cpp`를 만들어 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include <string>
#include "Input.h"
#include "Random.h"
using namespace std;

int main()
{
    Random rng(42);

    cout << "주사위 10번:";
    for (int i = 0; i < 10; ++i)
    {
        cout << " " << rng.Range(1, 6);
    }
    cout << endl;

    int success = 0;
    for (int i = 0; i < 1000; ++i)
    {
        if (rng.Chance(30))
        {
            ++success;
        }
    }
    cout << "30% 확률로 1000번 시도한 성공 횟수: " << success << endl;

    int choice = ReadInt("1.공격 2.아이템 3.도망 > ", 1, 3);
    cout << "고른 번호: " << choice << endl;

    string name = ReadName("이름 > ");
    cout << "이름: " << name << endl;
    return 0;
}
```

번호 입력에 `abc`, `99999999999`, `7`, `2`를 차례로 넣고, 이름 입력에 빈 줄, `Arin Kim`, `Arin`을 차례로 넣었습니다.

**실행 결과**

```text
주사위 10번: 3 5 6 2 5 5 4 4 1 3
30% 확률로 1000번 시도한 성공 횟수: 305
1.공격 2.아이템 3.도망 > abc
숫자가 아닙니다: abc
1.공격 2.아이템 3.도망 > 99999999999
숫자가 너무 큽니다: 99999999999
1.공격 2.아이템 3.도망 > 7
1부터 3까지의 번호를 입력하세요.
1.공격 2.아이템 3.도망 > 2
고른 번호: 2
이름 > 
이름은 공백 없이 12자 이하로 입력하세요.
이름 > Arin Kim
이름은 공백 없이 12자 이하로 입력하세요.
이름 > Arin
이름: Arin
```

- 시드가 `42`이므로 몇 번을 실행해도 주사위 열 개가 똑같이 나옵니다.
- 1000번 가운데 305번이 성공했습니다. 30%에 가깝습니다.
- 잘못된 입력 세 가지가 각각 다른 메시지를 냈고, 프로그램은 멈추지 않고 다시 물었습니다. `2`를 넣었을 때 비로소 `ReadInt`가 값을 돌려주었습니다.

### 21-4 2단계: `Character`, `Player`, `Monster`

Chapter 16에서 만든 캐릭터 계층을 이 게임에 맞게 줄여서 다시 씁니다. 공통 부분은 추상 클래스 `Character`에 두고, `Player`와 `Monster`가 상속합니다(Chapter 13 \~ 15).

**골드 부족 예외**

`Player`는 골드가 모자란데 쓰려고 하면 예외를 던집니다. 게임에서 쓰는 예외 클래스는 모두 `GameErrors.h` 한 파일에 모읍니다. 지금은 하나뿐이고, 단계마다 하나씩 늘어납니다.

```cpp
// GameErrors.h
#pragma once
#include <stdexcept>
#include <string>

class NotEnoughGold : public std::runtime_error
{
public:
    NotEnoughGold(int price, int gold)
        : std::runtime_error("골드가 부족합니다"),
          m_shortage(price - gold)
    {
    }

    int GetShortage() const
    {
        return m_shortage;
    }

private:
    int m_shortage;
};
```

`NotEnoughGold`는 메시지 말고도 "얼마가 모자란지"를 멤버로 기억합니다. 받는 쪽은 `GetShortage()`로 그 값을 꺼내 "190골드가 더 필요합니다"처럼 알려 줄 수 있습니다. 직접 만든 예외 클래스에 정보를 더 담는 방법은 20-8에서 보았습니다.

**`Character`**

```cpp
// Character.h
#pragma once
#include <string>

class Character
{
public:
    Character(const std::string& name, int maxHp, int attack);
    virtual ~Character() = default;

    const std::string& GetName() const;
    int GetHp() const;
    int GetMaxHp() const;
    int GetAttack() const;
    bool IsAlive() const;

    void TakeDamage(int amount);
    int Heal(int amount);
    virtual void PrintStatus() const = 0;

protected:
    void SetHp(int hp);
    void Grow(int maxHp, int attack);

private:
    std::string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
};
```

```cpp
// Character.cpp
#include "Character.h"
using namespace std;

Character::Character(const string& name, int maxHp, int attack)
    : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
{
}

const string& Character::GetName() const
{
    return m_name;
}

int Character::GetHp() const
{
    return m_hp;
}

int Character::GetMaxHp() const
{
    return m_maxHp;
}

int Character::GetAttack() const
{
    return m_attack;
}

bool Character::IsAlive() const
{
    return m_hp > 0;
}

void Character::TakeDamage(int amount)
{
    SetHp(m_hp - amount);
}

int Character::Heal(int amount)
{
    int before = m_hp;
    SetHp(m_hp + amount);
    return m_hp - before;
}

void Character::SetHp(int hp)
{
    if (hp < 0)
    {
        hp = 0;
    }
    if (hp > m_maxHp)
    {
        hp = m_maxHp;
    }
    m_hp = hp;
}

void Character::Grow(int maxHp, int attack)
{
    m_maxHp += maxHp;
    m_attack += attack;
}
```

- `PrintStatus`가 순수 가상 함수이므로 `Character`는 추상 클래스입니다. `Character` 객체는 만들 수 없고, 반드시 `Player`나 `Monster`로 만듭니다.
- `Monster`는 21-7에서 `unique_ptr<Monster>`로 만들고 지웁니다. 파생 클래스를 기반 클래스 포인터로 지우는 일에 대비해 소멸자를 `virtual`로 둡니다(Chapter 14).
- HP를 바꾸는 길은 `SetHp` 하나뿐입니다. `SetHp`가 HP를 0과 최대 HP 사이로 맞추므로, 피해가 HP보다 커도 HP가 음수가 되지 않고 회복량이 넘쳐도 최대 HP를 넘지 않습니다.
- `SetHp`와 `Grow`는 `protected`입니다. 파생 클래스 `Player`는 레벨 업이나 불러오기 때 이 함수로 값을 바꿀 수 있지만, 클래스 밖의 코드는 `TakeDamage`와 `Heal`로만 HP를 바꿀 수 있습니다.
- `Heal`은 실제로 회복된 양을 돌려줍니다. HP가 110/120일 때 30을 회복하면 10을 돌려줍니다. 아이템 효과가 "HP가 10 회복되었습니다"라고 정확히 출력할 때 씁니다.

**`Player`**

```cpp
// Player.h
#pragma once
#include <string>
#include "Character.h"

class Player : public Character
{
public:
    Player(const std::string& name);
    Player(const std::string& name, int level, int exp, int gold, int hp);

    int GetLevel() const;
    int GetExp() const;
    int GetExpToNext() const;
    int GetGold() const;

    void GainExp(int amount);
    void AddGold(int amount);
    void SpendGold(int amount);
    void PrintStatus() const override;

    static int MaxHpAt(int level);
    static int AttackAt(int level);

private:
    int m_level;
    int m_exp;
    int m_gold;
};
```

```cpp
// Player.cpp
#include <iostream>
#include "GameErrors.h"
#include "Player.h"
using namespace std;

const int StartGold = 100;

Player::Player(const string& name)
    : Character(name, MaxHpAt(1), AttackAt(1)), m_level(1), m_exp(0), m_gold(StartGold)
{
}

Player::Player(const string& name, int level, int exp, int gold, int hp)
    : Character(name, MaxHpAt(level), AttackAt(level)), m_level(level), m_exp(exp), m_gold(gold)
{
    SetHp(hp);
}

int Player::GetLevel() const
{
    return m_level;
}

int Player::GetExp() const
{
    return m_exp;
}

int Player::GetExpToNext() const
{
    return m_level * 15;
}

int Player::GetGold() const
{
    return m_gold;
}

void Player::GainExp(int amount)
{
    m_exp += amount;
    while (m_exp >= GetExpToNext())
    {
        m_exp -= GetExpToNext();
        ++m_level;
        Grow(MaxHpAt(m_level) - GetMaxHp(), AttackAt(m_level) - GetAttack());
        SetHp(GetMaxHp());
        cout << "레벨 업! Lv." << m_level << " 최대 HP " << GetMaxHp()
             << ", 공격력 " << GetAttack() << endl;
    }
}

void Player::AddGold(int amount)
{
    m_gold += amount;
}

void Player::SpendGold(int amount)
{
    if (amount > m_gold)
    {
        throw NotEnoughGold(amount, m_gold);
    }
    m_gold -= amount;
}

void Player::PrintStatus() const
{
    cout << GetName() << " HP " << GetHp() << "/" << GetMaxHp()
         << "  Lv." << m_level << "  공격력 " << GetAttack()
         << "  경험치 " << m_exp << "/" << GetExpToNext()
         << "  골드 " << m_gold << endl;
}

int Player::MaxHpAt(int level)
{
    return 120 + (level - 1) * 20;
}

int Player::AttackAt(int level)
{
    return 15 + (level - 1) * 4;
}
```

- 레벨에 따른 최대 HP와 공격력은 `static` 멤버 함수 `MaxHpAt`, `AttackAt`이 계산합니다(11-16). 객체가 없어도 부를 수 있으므로 생성자에서도 쓰고, 21-11에서 세이브 파일의 HP가 올바른지 검사할 때도 씁니다.
- 생성자가 두 개입니다. 이름만 받는 생성자는 새 게임을 시작할 때, 레벨·경험치·골드·HP를 모두 받는 생성자는 저장된 기록을 불러올 때 씁니다.
- `GainExp`는 `if`가 아니라 `while`로 레벨 업을 검사합니다. 경험치를 한꺼번에 많이 얻으면 레벨이 두 번 이상 오를 수 있기 때문입니다. 다음 레벨에 필요한 경험치는 `레벨 × 15`입니다.
- `SpendGold`는 골드가 모자라면 아무것도 바꾸지 않고 `NotEnoughGold`를 던집니다. 골드를 줄인 뒤에 검사하면 예외가 나도 골드가 이미 줄어 있게 됩니다.

**`Monster`와 특수 행동**

C Chapter 28에서는 몬스터 종류를 배열 한 줄로 나타냈습니다. Chapter 16에서는 `Slime`, `Goblin`처럼 종류마다 파생 클래스를 만들었습니다. 이 게임에서는 둘 중 무엇이 맞는지 따져 봅니다.

| 종류마다 다른 것 | 어울리는 방법 |
|---|---|
| 이름, HP, 공격력, 보상 같은 숫자 | 데이터: 같은 클래스의 객체에 다른 값을 넣음 |
| 몇몇 몬스터만 하는 특별한 행동 | `function` 멤버: 행동이 있는 몬스터에만 람다를 넣음 |
| 모든 몬스터가 전혀 다르게 움직임 | 파생 클래스와 가상 함수 |

몬스터 여섯 종류는 숫자만 다르고, 그 가운데 네 종류만 특수 행동이 하나씩 있습니다. 여섯 개의 파생 클래스를 만들면 새 몬스터를 넣을 때마다 클래스를 하나 더 만들고 다시 빌드해야 합니다. 숫자는 파일에서 읽고(21-7) 특수 행동만 람다로 붙이면, 몬스터를 더하는 일은 파일에 한 줄을 쓰는 일이 됩니다. 그래서 `Monster`는 파생 클래스 없이 쓰는 보통 클래스입니다. 다형성은 `Character`의 `PrintStatus`처럼 정말 동작이 다른 곳에만 씁니다.

```cpp
// Monster.h
#pragma once
#include <functional>
#include <string>
#include "Character.h"
#include "Player.h"

class Monster : public Character
{
public:
    Monster(const std::string& name, int hp, int attack, int exp, int gold);

    int GetExp() const;
    int GetGold() const;
    bool HasSpecial() const;
    void SetSpecial(const std::function<void(Monster&, Player&)>& special);
    void UseSpecial(Player& target);
    void PrintStatus() const override;

private:
    int m_exp;
    int m_gold;
    std::function<void(Monster&, Player&)> m_special;
};

using MonsterAction = std::function<void(Monster&, Player&)>;
```

```cpp
// Monster.cpp
#include <iostream>
#include "Monster.h"
using namespace std;

Monster::Monster(const string& name, int hp, int attack, int exp, int gold)
    : Character(name, hp, attack), m_exp(exp), m_gold(gold)
{
}

int Monster::GetExp() const
{
    return m_exp;
}

int Monster::GetGold() const
{
    return m_gold;
}

bool Monster::HasSpecial() const
{
    return m_special != nullptr;
}

void Monster::SetSpecial(const function<void(Monster&, Player&)>& special)
{
    m_special = special;
}

void Monster::UseSpecial(Player& target)
{
    m_special(*this, target);
}

void Monster::PrintStatus() const
{
    cout << GetName() << " HP " << GetHp() << "/" << GetMaxHp()
         << "  공격력 " << GetAttack() << endl;
}
```

- `m_special`은 `function<void(Monster&, Player&)>`입니다. 특수 행동을 하는 몬스터 자신과 당하는 플레이어를 받습니다(19-16).
- 특수 행동이 없는 몬스터의 `m_special`은 비어 있습니다. 빈 `function`을 호출하면 예외가 나므로, 쓰는 쪽은 `HasSpecial()`로 먼저 확인합니다. `m_special != nullptr`은 `if (m_special)`와 같은 검사로, 무언가 담겨 있으면 `true`입니다.
- 파일 맨 아래의 `using MonsterAction = ...;`은 이 긴 타입에 짧은 이름을 붙입니다(Chapter 02). 타입 안에 `Monster`가 들어 있으므로 `Monster` 클래스 정의가 끝난 뒤에 적었습니다. 21-7의 `MonsterFactory`가 이 이름을 씁니다.

**확인용 `main.cpp`**

```cpp
// main.cpp
#include <iostream>
#include <vector>
#include "GameErrors.h"
#include "Monster.h"
#include "Player.h"
using namespace std;

int main()
{
    Player arin("Arin");
    Monster slime("Slime", 30, 5, 6, 10);
    Monster goblin("Goblin", 45, 8, 10, 20);

    goblin.SetSpecial([](Monster& self, Player& target)
    {
        target.SpendGold(10);
        cout << self.GetName() << "의 훔치기! 골드 10을 빼앗겼습니다" << endl;
    });

    vector<Character*> all = { &arin, &slime, &goblin };
    for (Character* c : all)
    {
        c->PrintStatus();
    }

    cout << boolalpha;
    cout << "Slime 특수 행동: " << slime.HasSpecial() << endl;
    cout << "Goblin 특수 행동: " << goblin.HasSpecial() << endl;
    goblin.UseSpecial(arin);

    arin.TakeDamage(50);
    cout << "50 피해 뒤 HP: " << arin.GetHp() << endl;
    arin.GainExp(60);
    arin.PrintStatus();

    try
    {
        arin.SpendGold(300);
    }
    catch (const NotEnoughGold& e)
    {
        cout << e.what() << ". " << e.GetShortage() << "골드가 더 필요합니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120  Lv.1  공격력 15  경험치 0/15  골드 100
Slime HP 30/30  공격력 5
Goblin HP 45/45  공격력 8
Slime 특수 행동: false
Goblin 특수 행동: true
Goblin의 훔치기! 골드 10을 빼앗겼습니다
50 피해 뒤 HP: 70
레벨 업! Lv.2 최대 HP 140, 공격력 19
레벨 업! Lv.3 최대 HP 160, 공격력 23
Arin HP 160/160  Lv.3  공격력 23  경험치 15/45  골드 90
골드가 부족합니다. 210골드가 더 필요합니다.
```

- `vector<Character*>`에 담은 세 객체가 `PrintStatus`를 부르자, `Player`의 것과 `Monster`의 것이 각각 불렸습니다. 출력 형식이 서로 다릅니다.
- `Goblin`에게만 특수 행동을 넣었으므로 `HasSpecial()`이 `Slime`은 `false`, `Goblin`은 `true`입니다. 훔치기로 골드가 100에서 90이 되었습니다.
- 경험치 60을 한 번에 얻자 레벨이 두 번 올랐습니다. Lv.1에서 15를 쓰고, Lv.2에서 30을 쓰고, 남은 15가 Lv.3의 경험치가 되었습니다. 레벨 업할 때 HP를 모두 채우므로 50 피해를 받았던 HP도 160/160이 되었습니다.
- 골드 90으로 300을 쓰려 하자 예외가 났고, `GetShortage()`가 모자란 210을 알려 주었습니다.

### 21-5 3단계: `ItemDatabase`

아이템마다 이름, 가격, 설명, 효과가 있습니다. C Chapter 28에서는 포션 하나뿐이라 `use_potion` 함수 하나로 충분했습니다. 아이템이 네 가지로 늘면 `if (name == "Potion") ... else if (name == "Elixir") ...`가 상점, 전투, 저장 코드 곳곳에 생깁니다. 아이템 하나를 더하려면 그 `if`를 모두 찾아 고쳐야 합니다.

대신 아이템 정보를 **한곳**에 모읍니다. 이름을 키로, 아이템 정보를 값으로 하는 `map`입니다(18-9). 효과처럼 아이템마다 다른 동작은 람다로 만들어 `function` 멤버에 넣습니다. 아이템을 쓰는 쪽은 `items.Get("Potion").use(player)` 한 줄이면 되고, 어떤 아이템인지 따질 필요가 없습니다.

**없는 아이템 예외**

없는 이름을 찾으면 던질 예외를 `GameErrors.h`의 `NotEnoughGold` 아래에 추가합니다.

```cpp
class UnknownItem : public std::out_of_range
{
public:
    UnknownItem(const std::string& name)
        : std::out_of_range("없는 아이템입니다: " + name)
    {
    }
};
```

`UnknownItem`은 `out_of_range`에서 파생됩니다. "범위 밖의 것을 찾았다"는 뜻이 같기 때문입니다. 받는 쪽은 `UnknownItem`으로 콕 집어 잡을 수도 있고, `out_of_range`나 `exception`으로 넓게 잡을 수도 있습니다.

**`ItemDatabase`**

```cpp
// ItemDatabase.h
#pragma once
#include <functional>
#include <map>
#include <string>
#include "Player.h"

struct ItemInfo
{
    std::string name;
    int price;
    std::string description;
    std::function<void(Player&)> use;
};

class ItemDatabase
{
public:
    ItemDatabase();

    const ItemInfo& Get(const std::string& name) const;
    const std::map<std::string, ItemInfo>& GetAll() const;

private:
    void Add(const ItemInfo& info);

    std::map<std::string, ItemInfo> m_items;
};
```

```cpp
// ItemDatabase.cpp
#include <iostream>
#include "GameErrors.h"
#include "ItemDatabase.h"
using namespace std;

static void HealPlayer(Player& player, int amount)
{
    int healed = player.Heal(amount);
    cout << player.GetName() << "의 HP가 " << healed << " 회복되었습니다. ("
         << player.GetHp() << "/" << player.GetMaxHp() << ")" << endl;
}

ItemDatabase::ItemDatabase()
{
    Add({ "Potion", 50, "HP를 30 회복한다",
          [](Player& player) { HealPlayer(player, 30); } });
    Add({ "HiPotion", 120, "HP를 80 회복한다",
          [](Player& player) { HealPlayer(player, 80); } });
    Add({ "Elixir", 200, "HP를 모두 회복한다",
          [](Player& player) { HealPlayer(player, player.GetMaxHp()); } });
    Add({ "ExpBook", 300, "경험치를 50 얻는다", [](Player& player)
    {
        cout << "책을 읽고 경험치 50을 얻었습니다." << endl;
        player.GainExp(50);
    } });
}

const ItemInfo& ItemDatabase::Get(const string& name) const
{
    if (auto it = m_items.find(name); it != m_items.end())
    {
        return it->second;
    }
    throw UnknownItem(name);
}

const map<string, ItemInfo>& ItemDatabase::GetAll() const
{
    return m_items;
}

void ItemDatabase::Add(const ItemInfo& info)
{
    m_items[info.name] = info;
}
```

- `ItemInfo`의 `use`는 `function<void(Player&)>`입니다. 아이템을 쓰는 플레이어를 받아 효과를 냅니다.
- 생성자가 `Add`를 네 번 불러 아이템 네 개를 등록합니다. 중괄호 안에 멤버 순서대로 값을 적어 `ItemInfo`를 만듭니다. 새 아이템은 여기에 `Add` 한 줄을 더하면 끝입니다.
- 회복 아이템 세 개는 회복량만 다르므로 `HealPlayer` 함수 하나를 함께 씁니다. 람다는 회복량만 정해서 `HealPlayer`를 부릅니다. `Elixir`는 회복량으로 최대 HP를 넘겨 HP를 모두 채웁니다.
- `ExpBook`의 람다는 두 문장이라 여러 줄로 썼습니다.
- `Get`은 18-11의 방법대로 `find`로 찾습니다. `m_items[name]`으로 찾으면 없는 이름일 때 빈 아이템이 새로 생기고, `const` 멤버 함수에서는 `[]`를 쓸 수도 없습니다. 찾지 못하면 `UnknownItem`을 던집니다.
- `Get`은 `ItemInfo`를 복사하지 않고 `const` 참조로 돌려줍니다. `map` 안의 원소는 `ItemDatabase` 객체가 사라질 때까지 그 자리에 있으므로 참조를 돌려줘도 안전합니다.
- `Add`는 `private`입니다. 게임이 진행되는 동안 아이템 목록이 바뀌지 않도록, 밖에서는 읽기만 할 수 있습니다.

**확인용 `main.cpp`**

```cpp
// main.cpp
#include <iostream>
#include <stdexcept>
#include "GameErrors.h"
#include "ItemDatabase.h"
#include "Player.h"
using namespace std;

int main()
{
    ItemDatabase items;
    for (const auto& [name, info] : items.GetAll())
    {
        cout << name << " " << info.price << "골드: " << info.description << endl;
    }

    Player arin("Arin");
    arin.TakeDamage(70);
    items.Get("Potion").use(arin);
    items.Get("ExpBook").use(arin);
    arin.PrintStatus();

    try
    {
        items.Get("Elixer").use(arin);
    }
    catch (const out_of_range& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Elixir 200골드: HP를 모두 회복한다
ExpBook 300골드: 경험치를 50 얻는다
HiPotion 120골드: HP를 80 회복한다
Potion 50골드: HP를 30 회복한다
Arin의 HP가 30 회복되었습니다. (80/120)
책을 읽고 경험치 50을 얻었습니다.
레벨 업! Lv.2 최대 HP 140, 공격력 19
레벨 업! Lv.3 최대 HP 160, 공격력 23
Arin HP 160/160  Lv.3  공격력 23  경험치 5/45  골드 100
오류: 없는 아이템입니다: Elixer
```

- `map`은 키 순서로 정렬되어 있으므로 목록이 알파벳 순서로 나왔습니다. 등록한 순서와 다릅니다. 가격순으로 보여 주는 일은 21-9의 상점이 맡습니다.
- HP 50에서 `Potion`을 쓰자 30이 회복되었고, `ExpBook`을 쓰자 경험치 50을 얻어 레벨이 두 번 올랐습니다. `ItemDatabase`의 코드에는 `Player`의 레벨 업 규칙이 없습니다. 람다가 `GainExp`를 불렀을 뿐입니다.
- `Elixer`처럼 이름을 잘못 쓰면 `UnknownItem`이 던져집니다. `out_of_range`로 잡아도 받아졌습니다.

### 21-6 4단계: `Inventory`

가방에는 같은 아이템이 여러 개 들어갑니다. 아이템마다 객체를 하나씩 넣기보다 "이름 → 개수"로 기억하는 편이 간단합니다. 순서가 필요 없고 이름으로 찾기만 하면 되므로 `unordered_map<string, int>`를 씁니다(18-13).

```cpp
// Inventory.h
#pragma once
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

class Inventory
{
public:
    void Add(const std::string& name, int count);
    void Remove(const std::string& name, int count);
    int Count(const std::string& name) const;
    bool IsEmpty() const;
    std::vector<std::pair<std::string, int>> GetSorted() const;
    void Print() const;

private:
    std::unordered_map<std::string, int> m_counts;
};
```

```cpp
// Inventory.cpp
#include <algorithm>
#include <iostream>
#include <stdexcept>
#include "Inventory.h"
using namespace std;

void Inventory::Add(const string& name, int count)
{
    m_counts[name] += count;
}

void Inventory::Remove(const string& name, int count)
{
    int have = Count(name);
    if (have < count)
    {
        throw runtime_error(name + " 개수가 부족합니다 (가진 개수 " + to_string(have) + ")");
    }

    if (have == count)
    {
        m_counts.erase(name);
    }
    else
    {
        m_counts[name] = have - count;
    }
}

int Inventory::Count(const string& name) const
{
    if (auto it = m_counts.find(name); it != m_counts.end())
    {
        return it->second;
    }
    return 0;
}

bool Inventory::IsEmpty() const
{
    return m_counts.empty();
}

vector<pair<string, int>> Inventory::GetSorted() const
{
    vector<pair<string, int>> items;
    for (const auto& [name, count] : m_counts)
    {
        items.push_back({ name, count });
    }
    sort(items.begin(), items.end(), [](const pair<string, int>& a, const pair<string, int>& b)
    {
        return a.first < b.first;
    });
    return items;
}

void Inventory::Print() const
{
    if (IsEmpty())
    {
        cout << "가방이 비어 있습니다." << endl;
        return;
    }

    cout << "가방:";
    for (const auto& [name, count] : GetSorted())
    {
        cout << " " << name << " x" << count;
    }
    cout << endl;
}
```

- `Add`는 `m_counts[name] += count;` 한 줄입니다. 처음 보는 이름이면 `[]`가 개수 0인 원소를 만든 뒤 더합니다. 여기서는 그 동작이 바로 원하는 것입니다.
- `Count`는 `[]` 대신 `find`를 씁니다. 개수를 물어보기만 했는데 가방에 개수 0인 원소가 생기면 안 되기 때문입니다.
- `Remove`는 개수가 모자라면 아무것도 바꾸지 않고 예외를 던집니다. 개수가 0이 되면 원소를 아예 지워서, 가방을 출력할 때 `x0`인 아이템이 나오지 않게 합니다.
- `unordered_map`은 순서를 보장하지 않습니다. 같은 아이템을 넣어도 출력 순서가 실행 환경마다 다를 수 있습니다. 그래서 `GetSorted`가 원소를 `vector<pair<string, int>>`로 옮긴 뒤 이름순으로 정렬합니다(19-7). 가방을 출력하는 곳, 전투에서 아이템을 고르는 곳, 저장하는 곳이 모두 이 정렬된 목록을 씁니다.

`Player`는 `Inventory`를 멤버로 가집니다. 플레이어는 가방이 아니지만 가방을 가지고 있으므로, 상속이 아니라 포함입니다(13-10). 21-4의 `Player.h`에 다섯 줄을 더합니다.

```cpp
// Player.h
#pragma once
#include <string>
#include "Character.h"
#include "Inventory.h"

class Player : public Character
{
public:
    Player(const std::string& name);
    Player(const std::string& name, int level, int exp, int gold, int hp);

    int GetLevel() const;
    int GetExp() const;
    int GetExpToNext() const;
    int GetGold() const;
    const Inventory& GetInventory() const;

    void GainExp(int amount);
    void AddGold(int amount);
    void SpendGold(int amount);
    void AddItem(const std::string& name, int count = 1);
    void RemoveItem(const std::string& name, int count = 1);
    void PrintStatus() const override;

    static int MaxHpAt(int level);
    static int AttackAt(int level);

private:
    int m_level;
    int m_exp;
    int m_gold;
    Inventory m_inventory;
};
```

`#include "Inventory.h"`, `GetInventory`, `AddItem`, `RemoveItem`, `m_inventory`가 새로 생긴 줄입니다. `Player.cpp`에는 세 함수를 추가합니다.

```cpp
const Inventory& Player::GetInventory() const
{
    return m_inventory;
}

void Player::AddItem(const string& name, int count)
{
    m_inventory.Add(name, count);
}

void Player::RemoveItem(const string& name, int count)
{
    m_inventory.Remove(name, count);
}
```

`GetInventory`는 `const` 참조를 돌려줍니다. 밖에서는 가방을 들여다보기만 할 수 있고, 넣고 빼는 일은 `Player`의 `AddItem`과 `RemoveItem`을 거쳐야 합니다.

**확인용 `main.cpp`**

```cpp
// main.cpp
#include <iostream>
#include <stdexcept>
#include "ItemDatabase.h"
#include "Player.h"
using namespace std;

int main()
{
    ItemDatabase items;
    Player arin("Arin");

    arin.AddItem("Potion", 2);
    arin.AddItem("Elixir");
    arin.AddItem("HiPotion");
    arin.AddItem("Potion");
    arin.GetInventory().Print();
    cout << "Potion 개수: " << arin.GetInventory().Count("Potion") << endl;

    arin.TakeDamage(100);
    items.Get("HiPotion").use(arin);
    arin.RemoveItem("HiPotion");
    arin.GetInventory().Print();

    try
    {
        arin.RemoveItem("Elixir", 2);
    }
    catch (const runtime_error& e)
    {
        cout << "오류: " << e.what() << endl;
    }
    arin.GetInventory().Print();
    return 0;
}
```

**실행 결과**

```text
가방: Elixir x1 HiPotion x1 Potion x3
Potion 개수: 3
Arin의 HP가 80 회복되었습니다. (100/120)
가방: Elixir x1 Potion x3
오류: Elixir 개수가 부족합니다 (가진 개수 1)
가방: Elixir x1 Potion x3
```

- `Potion`을 2개, 1개 두 번에 나눠 넣었지만 가방에는 `Potion x3` 하나로 합쳐졌습니다.
- 넣은 순서와 관계없이 이름순으로 출력되었습니다.
- `HiPotion`을 하나 빼자 개수가 0이 되어 목록에서 사라졌습니다.
- `Elixir`를 2개 빼려 하자 예외가 났고, 예외가 난 뒤에도 가방은 그대로입니다.

### 21-7 5단계: `MonsterFactory`

몬스터의 숫자는 코드가 아니라 파일에 둡니다. 몬스터의 HP를 조금 바꾸거나 새 몬스터를 더할 때 다시 빌드하지 않고 파일만 고치면 됩니다. 파일을 읽어 몬스터 목록을 만들고, 층에 맞는 몬스터 객체를 만들어 주는 클래스가 `MonsterFactory`입니다. 객체를 만들어 주는 일만 맡는 클래스를 흔히 팩토리(factory, 공장)라고 부릅니다.

**`monsters.txt`**

프로젝트 폴더에 `monsters.txt`를 만들고 다음 여섯 줄을 적습니다. 한 줄이 몬스터 한 종류이고, 쉼표로 나눈 여섯 항목은 차례로 이름, HP, 공격력, 경험치, 골드, 처음 나오는 층입니다.

```text
Slime,30,5,6,10,1
Goblin,45,8,10,20,1
Bat,25,10,8,12,2
Orc,80,12,25,40,3
Troll,120,16,40,60,4
Dragon,300,30,200,500,5
```

**데이터 파일 예외**

파일을 읽다가 잘못된 곳을 만나면, 어느 파일의 몇 번째 줄이 어떻게 잘못되었는지 알려 주어야 고칠 수 있습니다. `GameErrors.h`에 `DataFileError`를 추가합니다.

```cpp
class DataFileError : public std::runtime_error
{
public:
    DataFileError(const std::string& fileName, const std::string& message)
        : std::runtime_error(fileName + ": " + message)
    {
    }

    DataFileError(const std::string& fileName, int line, const std::string& message)
        : std::runtime_error(fileName + " " + std::to_string(line) + "번째 줄: " + message)
    {
    }
};
```

생성자가 두 개입니다. 파일 전체의 문제(파일이 없음)는 줄 번호 없이, 특정 줄의 문제는 줄 번호를 붙여 메시지를 만듭니다.

**`MonsterFactory`**

```cpp
// MonsterFactory.h
#pragma once
#include <map>
#include <memory>
#include <string>
#include <vector>
#include "Monster.h"
#include "Random.h"

struct MonsterInfo
{
    std::string name;
    int hp;
    int attack;
    int exp;
    int gold;
    int minFloor;
};

class MonsterFactory
{
public:
    MonsterFactory();

    void LoadFromFile(const std::string& path);
    int GetCount() const;
    std::unique_ptr<Monster> Create(int floor, Random& rng) const;

private:
    std::vector<MonsterInfo> m_infos;
    std::map<std::string, MonsterAction> m_specials;
};
```

```cpp
// MonsterFactory.cpp
#include <fstream>
#include <iostream>
#include <sstream>
#include "GameErrors.h"
#include "Input.h"
#include "MonsterFactory.h"
using namespace std;

static int ToNumber(const string& path, int lineNo, const string& text)
{
    try
    {
        return ParseNumber(text);
    }
    catch (const exception& e)
    {
        throw DataFileError(path, lineNo, e.what());
    }
}

MonsterFactory::MonsterFactory()
{
    m_specials["Goblin"] = [](Monster& self, Player& target)
    {
        int stolen = 10;
        if (target.GetGold() < stolen)
        {
            stolen = target.GetGold();
        }
        target.SpendGold(stolen);
        cout << self.GetName() << "의 훔치기! 골드 " << stolen << "을 빼앗겼습니다" << endl;
    };
    m_specials["Orc"] = [](Monster& self, Player& target)
    {
        int damage = self.GetAttack() * 2;
        target.TakeDamage(damage);
        cout << self.GetName() << "의 강타! " << target.GetName() << "에게 " << damage << " 피해" << endl;
    };
    m_specials["Troll"] = [](Monster& self, Player& target)
    {
        int healed = self.Heal(20);
        cout << self.GetName() << "의 재생! HP " << healed << " 회복" << endl;
    };
    m_specials["Dragon"] = [](Monster& self, Player& target)
    {
        int damage = self.GetAttack() + 15;
        target.TakeDamage(damage);
        cout << self.GetName() << "의 화염 숨결! " << target.GetName() << "에게 " << damage << " 피해" << endl;
    };
}

void MonsterFactory::LoadFromFile(const string& path)
{
    ifstream fin(path);
    if (!fin)
    {
        throw DataFileError(path, "파일을 열 수 없습니다");
    }

    vector<MonsterInfo> infos;
    string line;
    int lineNo = 0;
    while (getline(fin, line))
    {
        ++lineNo;
        if (line.empty())
        {
            continue;
        }

        istringstream ss(line);
        vector<string> fields;
        string field;
        while (getline(ss, field, ','))
        {
            fields.push_back(field);
        }
        if (fields.size() != 6)
        {
            throw DataFileError(path, lineNo, "항목이 6개가 아닙니다");
        }

        MonsterInfo info;
        info.name = fields[0];
        info.hp = ToNumber(path, lineNo, fields[1]);
        info.attack = ToNumber(path, lineNo, fields[2]);
        info.exp = ToNumber(path, lineNo, fields[3]);
        info.gold = ToNumber(path, lineNo, fields[4]);
        info.minFloor = ToNumber(path, lineNo, fields[5]);
        if (info.hp <= 0 || info.minFloor <= 0)
        {
            throw DataFileError(path, lineNo, "HP와 최소 층은 1 이상이어야 합니다");
        }
        infos.push_back(info);
    }

    if (infos.empty())
    {
        throw DataFileError(path, "몬스터가 하나도 없습니다");
    }
    m_infos = infos;
}

int MonsterFactory::GetCount() const
{
    return static_cast<int>(m_infos.size());
}

unique_ptr<Monster> MonsterFactory::Create(int floor, Random& rng) const
{
    vector<const MonsterInfo*> candidates;
    for (const MonsterInfo& info : m_infos)
    {
        if (info.minFloor <= floor && info.minFloor >= floor - 2)
        {
            candidates.push_back(&info);
        }
    }
    if (candidates.empty())
    {
        throw runtime_error(to_string(floor) + "층에 나올 몬스터가 없습니다");
    }

    int pick = rng.Range(0, static_cast<int>(candidates.size()) - 1);
    const MonsterInfo& info = *candidates[pick];
    auto monster = make_unique<Monster>(info.name, info.hp, info.attack, info.exp, info.gold);
    if (auto it = m_specials.find(info.name); it != m_specials.end())
    {
        monster->SetSpecial(it->second);
    }
    return monster;
}
```

`LoadFromFile`이 한 줄을 처리하는 순서는 다음과 같습니다.

| 순서 | 하는 일 | 쓰는 것 |
|---|---|---|
| 1 | 한 줄을 읽고 줄 번호를 1 늘림 | `getline(fin, line)` (12-8) |
| 2 | 빈 줄이면 건너뜀 | `continue` |
| 3 | 쉼표로 나눠 `fields`에 담음 | `istringstream`, `getline(ss, field, ',')` (12-12) |
| 4 | 항목이 6개인지 검사 | `fields.size()` |
| 5 | 숫자 항목을 바꿈 | 21-3의 `ParseNumber` |
| 6 | 값이 말이 되는지 검사 | HP와 최소 층은 1 이상 |

- `ToNumber`는 `ParseNumber`가 던진 예외를 잡아 `DataFileError`로 바꿔 다시 던집니다. `ParseNumber`의 메시지 "숫자가 아닙니다: 1O"에는 파일 이름과 줄 번호가 없습니다. 그 정보를 아는 것은 `LoadFromFile` 쪽이므로, 여기서 정보를 덧붙여 새 예외로 던집니다.
- 읽은 몬스터는 지역 `vector`인 `infos`에 먼저 모으고, 파일 끝까지 문제가 없을 때만 `m_infos = infos;`로 바꿉니다. 중간에 예외가 나면 `infos`만 사라지고 `m_infos`는 예전 그대로 남습니다. 반쯤 읽은 목록으로 게임이 돌아가는 일이 없습니다.
- 특수 행동은 데이터 파일에 적을 수 없는 코드이므로 생성자에서 몬스터 이름을 키로 `map`에 넣어 둡니다. `Create`가 몬스터를 만들 때 같은 이름의 특수 행동이 있으면 붙입니다.
- 고블린의 훔치기는 가진 골드보다 많이 빼앗지 않도록 `stolen`을 줄입니다. 그렇지 않으면 `SpendGold`가 `NotEnoughGold`를 던집니다.

`Create`가 몬스터를 고르는 규칙은 "처음 나오는 층이 지금 층 이하이고, 지금 층보다 2층 넘게 낮지 않은 몬스터"입니다.

| 층 | 후보 |
|---|---|
| 1 | Slime, Goblin |
| 2 | Slime, Goblin, Bat |
| 3 | Slime, Goblin, Bat, Orc |
| 4 | Bat, Orc, Troll |
| 5 | Orc, Troll, Dragon |

- 후보는 `m_infos` 안의 원소를 가리키는 포인터로 모읍니다. `MonsterInfo`를 복사할 필요가 없습니다. `Create`가 끝나기 전에 `m_infos`가 바뀌지 않으므로 포인터는 안전합니다.
- 만든 몬스터는 `unique_ptr<Monster>`로 돌려줍니다(10-13). 받는 쪽이 몬스터의 주인이 되고, 전투가 끝나 `unique_ptr`가 사라질 때 몬스터도 지워집니다.

**확인용 `main.cpp`**

일부러 잘못 만든 파일 두 개를 함께 준비합니다. `bad1.txt`는 셋째 줄의 공격력에 숫자 0 대신 영문자 O를 썼고, `bad2.txt`는 둘째 줄에 항목이 하나 모자랍니다.

```text
Slime,30,5,6,10,1
Goblin,45,8,10,20,1
Bat,25,1O,8,12,2
```

```text
Slime,30,5,6,10,1
Goblin,45,8,10,20
```

```cpp
// main.cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
#include "GameErrors.h"
#include "MonsterFactory.h"
#include "Random.h"
using namespace std;

int main()
{
    vector<string> files = { "bad1.txt", "bad2.txt", "none.txt", "monsters.txt" };
    MonsterFactory factory;
    for (const string& file : files)
    {
        try
        {
            factory.LoadFromFile(file);
            cout << file << ": 몬스터 " << factory.GetCount() << "종류를 읽었습니다." << endl;
        }
        catch (const DataFileError& e)
        {
            cout << "오류: " << e.what() << endl;
        }
    }

    Random rng(42);
    for (int floor = 1; floor <= 5; floor += 2)
    {
        cout << "[" << floor << "층]" << endl;
        for (int i = 0; i < 3; ++i)
        {
            unique_ptr<Monster> monster = factory.Create(floor, rng);
            cout << "  ";
            monster->PrintStatus();
        }
    }
    return 0;
}
```

**실행 결과**

```text
오류: bad1.txt 3번째 줄: 숫자가 아닙니다: 1O
오류: bad2.txt 2번째 줄: 항목이 6개가 아닙니다
오류: none.txt: 파일을 열 수 없습니다
monsters.txt: 몬스터 6종류를 읽었습니다.
[1층]
  Slime HP 30/30  공격력 5
  Goblin HP 45/45  공격력 8
  Goblin HP 45/45  공격력 8
[3층]
  Slime HP 30/30  공격력 5
  Bat HP 25/25  공격력 10
  Orc HP 80/80  공격력 12
[5층]
  Troll HP 120/120  공격력 16
  Troll HP 120/120  공격력 16
  Orc HP 80/80  공격력 12
```

- 잘못된 두 파일과 없는 파일은 각각 원인과 줄 번호가 담긴 메시지를 냈고, 프로그램은 다음 파일로 넘어갔습니다.
- `monsters.txt`는 여섯 종류를 모두 읽었습니다.
- 1층에서는 `Slime`과 `Goblin`만, 5층에서는 `Orc`, `Troll` 같은 강한 몬스터가 나왔습니다. 층이 깊을수록 후보가 강한 쪽으로 옮겨 갑니다.

### 21-8 6단계: `Battle`

플레이어와 몬스터 한 마리의 전투 한 번을 맡는 클래스입니다. 플레이어가 행동하고, 몬스터가 살아 있으면 몬스터가 행동하는 턴을 둘 중 하나가 끝날 때까지 되풀이합니다.

```cpp
// Battle.h
#pragma once
#include "ItemDatabase.h"
#include "Monster.h"
#include "Player.h"
#include "Random.h"

enum class BattleResult { Win, Lose, Escaped };

class Battle
{
public:
    Battle(Player& player, Monster& monster, const ItemDatabase& items, Random& rng);

    BattleResult Run();

private:
    void PrintField() const;
    void Hit(Character& attacker, Character& target);
    bool UseItem();
    void MonsterTurn();
    void GiveReward();

    Player& m_player;
    Monster& m_monster;
    const ItemDatabase& m_items;
    Random& m_rng;
};
```

- 전투의 끝은 이기기, 지기, 도망치기 세 가지입니다. `bool` 하나로는 셋을 나타낼 수 없고, `int`로 0, 1, 2를 돌려주면 숫자의 뜻을 따로 외워야 합니다. 그래서 범위 있는 열거형 `BattleResult`를 돌려줍니다(Chapter 04).
- `Battle`은 플레이어, 몬스터, 아이템 DB, `Random`을 모두 참조로 가집니다. 전투는 이 객체들을 잠깐 빌려 쓸 뿐 주인이 아니기 때문입니다. 전투가 끝나 `Battle` 객체가 사라져도 플레이어는 그대로 남아야 합니다.

```cpp
// Battle.cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
#include "Battle.h"
#include "Input.h"
using namespace std;

const int CriticalChance = 15;
const int SpecialChance = 30;
const int EscapeChance = 50;

Battle::Battle(Player& player, Monster& monster, const ItemDatabase& items, Random& rng)
    : m_player(player), m_monster(monster), m_items(items), m_rng(rng)
{
}

BattleResult Battle::Run()
{
    cout << m_monster.GetName() << "이(가) 나타났습니다!" << endl;
    while (true)
    {
        PrintField();
        int choice = ReadInt("1.공격 2.아이템 3.도망 > ", 1, 3);
        if (choice == 1)
        {
            Hit(m_player, m_monster);
        }
        else if (choice == 2)
        {
            if (!UseItem())
            {
                continue;
            }
        }
        else
        {
            if (m_rng.Chance(EscapeChance))
            {
                cout << "무사히 도망쳤습니다." << endl;
                return BattleResult::Escaped;
            }
            cout << "도망치지 못했습니다!" << endl;
        }

        if (!m_monster.IsAlive())
        {
            GiveReward();
            return BattleResult::Win;
        }

        MonsterTurn();
        if (!m_player.IsAlive())
        {
            cout << m_player.GetName() << "이(가) 쓰러졌습니다..." << endl;
            return BattleResult::Lose;
        }
    }
}

void Battle::PrintField() const
{
    cout << "[" << m_player.GetName() << " HP " << m_player.GetHp() << "/" << m_player.GetMaxHp()
         << "] vs [" << m_monster.GetName() << " HP " << m_monster.GetHp() << "/" << m_monster.GetMaxHp()
         << "]" << endl;
}

void Battle::Hit(Character& attacker, Character& target)
{
    int damage = attacker.GetAttack() * m_rng.Range(80, 120) / 100;
    if (damage < 1)
    {
        damage = 1;
    }

    bool critical = m_rng.Chance(CriticalChance);
    if (critical)
    {
        damage *= 2;
    }

    target.TakeDamage(damage);
    cout << attacker.GetName() << "의 공격! ";
    if (critical)
    {
        cout << "치명타! ";
    }
    cout << target.GetName() << "에게 " << damage << " 피해" << endl;
}

bool Battle::UseItem()
{
    vector<pair<string, int>> items = m_player.GetInventory().GetSorted();
    if (items.empty())
    {
        cout << "가방이 비어 있습니다." << endl;
        return false;
    }

    for (size_t i = 0; i < items.size(); ++i)
    {
        cout << i + 1 << "." << items[i].first << " x" << items[i].second << "  ";
    }
    cout << "0.취소" << endl;

    int choice = ReadInt("사용할 아이템 > ", 0, static_cast<int>(items.size()));
    if (choice == 0)
    {
        return false;
    }

    const string& name = items[choice - 1].first;
    const ItemInfo& info = m_items.Get(name);
    m_player.RemoveItem(name);
    info.use(m_player);
    return true;
}

void Battle::MonsterTurn()
{
    if (m_monster.HasSpecial() && m_rng.Chance(SpecialChance))
    {
        m_monster.UseSpecial(m_player);
    }
    else
    {
        Hit(m_monster, m_player);
    }
}

void Battle::GiveReward()
{
    cout << m_monster.GetName() << " 처치! 경험치 " << m_monster.GetExp()
         << ", 골드 " << m_monster.GetGold() << " 획득" << endl;
    m_player.AddGold(m_monster.GetGold());
    m_player.GainExp(m_monster.GetExp());
}
```

`Run`의 한 턴은 다음 순서로 진행됩니다.

```text
플레이어 행동 고르기 ─┬─ 1.공격  → Hit(플레이어, 몬스터)
                      ├─ 2.아이템 → UseItem() ─ 취소하면 처음으로
                      └─ 3.도망  → 50% 성공이면 Escaped로 끝
몬스터가 쓰러졌는가? ── 예 → GiveReward() 후 Win으로 끝
MonsterTurn()        ── 30% 특수 행동, 아니면 Hit(몬스터, 플레이어)
플레이어가 쓰러졌는가? ── 예 → Lose로 끝
```

- `Hit`은 `Character&`를 받습니다. 플레이어가 몬스터를 칠 때와 몬스터가 플레이어를 칠 때 같은 함수를 씁니다. 두 클래스가 `Character`에서 파생되었으므로 둘 다 넘길 수 있습니다.
- 피해량은 공격력에 80부터 120 사이의 수를 곱하고 100으로 나눈 값입니다. 공격력 15이면 12부터 18까지 나옵니다. 15% 확률로 치명타가 나면 두 배가 됩니다.
- 아이템 메뉴에서 0을 고르거나 가방이 비어 있으면 `UseItem`이 `false`를 돌려주고, `Run`은 `continue`로 턴 처음으로 돌아갑니다. 아이템 메뉴를 열었다 닫기만 했는데 몬스터가 공격하면 억울하기 때문입니다.
- `UseItem`은 가방에서 하나를 뺀 뒤 효과를 냅니다. 어떤 아이템이든 `m_items.Get(name).use(m_player)` 한 줄로 처리하므로, 21-5에서 아이템을 더해도 `Battle`은 고칠 곳이 없습니다.
- 확률 값들은 파일 맨 위에 이름 있는 상수로 두었습니다. 밸런스를 바꿀 때 코드 속 숫자를 찾아다니지 않아도 됩니다.

**확인용 `main.cpp`**

```cpp
// main.cpp
#include <iostream>
#include <memory>
#include "Battle.h"
#include "ItemDatabase.h"
#include "MonsterFactory.h"
#include "Random.h"
using namespace std;

int main()
{
    Random rng(42);
    ItemDatabase items;
    MonsterFactory factory;
    factory.LoadFromFile("monsters.txt");

    Player arin("Arin");
    arin.AddItem("Potion", 2);

    unique_ptr<Monster> monster = factory.Create(3, rng);
    Battle battle(arin, *monster, items, rng);
    BattleResult result = battle.Run();

    if (result == BattleResult::Win)
    {
        cout << "결과: 승리" << endl;
    }
    else if (result == BattleResult::Lose)
    {
        cout << "결과: 패배" << endl;
    }
    else
    {
        cout << "결과: 도망" << endl;
    }
    arin.PrintStatus();
    arin.GetInventory().Print();
    return 0;
}
```

첫 번째 실행에서는 `1`, `2`, `0`, `1`, `2`, `1`, `1`, `1`을 차례로 넣었습니다.

**실행 결과**

```text
Goblin이(가) 나타났습니다!
[Arin HP 120/120] vs [Goblin HP 45/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 16 피해
Goblin의 훔치기! 골드 10을 빼앗겼습니다
[Arin HP 120/120] vs [Goblin HP 29/45]
1.공격 2.아이템 3.도망 > 2
1.Potion x2  0.취소
사용할 아이템 > 0
[Arin HP 120/120] vs [Goblin HP 29/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 16 피해
Goblin의 공격! Arin에게 8 피해
[Arin HP 112/120] vs [Goblin HP 13/45]
1.공격 2.아이템 3.도망 > 2
1.Potion x2  0.취소
사용할 아이템 > 1
Arin의 HP가 8 회복되었습니다. (120/120)
Goblin의 공격! 치명타! Arin에게 12 피해
[Arin HP 108/120] vs [Goblin HP 13/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 12 피해
Goblin의 공격! Arin에게 7 피해
[Arin HP 101/120] vs [Goblin HP 1/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 12 피해
Goblin 처치! 경험치 10, 골드 20 획득
결과: 승리
Arin HP 101/120  Lv.1  공격력 15  경험치 10/15  골드 110
가방: Potion x1
```

두 번째 실행에서는 도망치기 `3`만 계속 넣었습니다.

**실행 결과**

```text
Goblin이(가) 나타났습니다!
[Arin HP 120/120] vs [Goblin HP 45/45]
1.공격 2.아이템 3.도망 > 3
도망치지 못했습니다!
Goblin의 공격! Arin에게 6 피해
[Arin HP 114/120] vs [Goblin HP 45/45]
1.공격 2.아이템 3.도망 > 3
도망치지 못했습니다!
Goblin의 공격! Arin에게 8 피해
[Arin HP 106/120] vs [Goblin HP 45/45]
1.공격 2.아이템 3.도망 > 3
무사히 도망쳤습니다.
결과: 도망
Arin HP 106/120  Lv.1  공격력 15  경험치 0/15  골드 100
가방: Potion x2
```

- 3층에서 `Goblin`이 뽑혔고, 첫 턴에 특수 행동인 훔치기를 써서 골드 100이 90이 되었습니다. 승리 보상 20을 더해 마지막 골드는 110입니다.
- 아이템 메뉴에서 0으로 취소한 턴에는 몬스터가 공격하지 않았습니다.
- HP 112/120에서 `Potion`을 쓰자 30이 아니라 8만 회복되었습니다. 최대 HP를 넘을 수 없기 때문입니다.
- 두 번째 실행에서는 도망에 두 번 실패하고 세 번째에 성공했습니다. 실패한 턴에는 몬스터의 공격을 받았습니다.

### 21-9 7단계: `Town`

마을에서는 상점, 여관, 상태 보기를 합니다. 메뉴를 고르는 일은 21-12의 `Game`이 맡고, `Town`은 고른 기능 하나를 실행합니다.

```cpp
// Town.h
#pragma once
#include "ItemDatabase.h"
#include "Player.h"

class Town
{
public:
    Town(Player& player, const ItemDatabase& items);

    void Shop();
    void Inn();
    void ShowStatus() const;

private:
    void Buy();
    void Sell();

    Player& m_player;
    const ItemDatabase& m_items;
};
```

```cpp
// Town.cpp
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <string>
#include <utility>
#include <vector>
#include "GameErrors.h"
#include "Input.h"
#include "Town.h"
using namespace std;

const int InnPrice = 30;

Town::Town(Player& player, const ItemDatabase& items)
    : m_player(player), m_items(items)
{
}

void Town::Shop()
{
    while (true)
    {
        cout << "===== 상점 ===== 가진 골드 " << m_player.GetGold() << endl;
        int choice = ReadInt("1.구매 2.판매 0.나가기 > ", 0, 2);
        if (choice == 0)
        {
            return;
        }
        if (choice == 1)
        {
            Buy();
        }
        else
        {
            Sell();
        }
    }
}

void Town::Buy()
{
    vector<ItemInfo> list;
    for (const auto& [name, info] : m_items.GetAll())
    {
        list.push_back(info);
    }
    sort(list.begin(), list.end(), [](const ItemInfo& a, const ItemInfo& b)
    {
        if (a.price != b.price)
        {
            return a.price < b.price;
        }
        return a.name < b.name;
    });

    for (size_t i = 0; i < list.size(); ++i)
    {
        cout << setw(2) << i + 1 << ". " << left << setw(10) << list[i].name << right
             << setw(5) << list[i].price << "골드  " << list[i].description << endl;
    }

    int choice = ReadInt("살 아이템 번호(0.취소) > ", 0, static_cast<int>(list.size()));
    if (choice == 0)
    {
        return;
    }

    const ItemInfo& item = list[choice - 1];
    try
    {
        m_player.SpendGold(item.price);
        m_player.AddItem(item.name);
        cout << item.name << " 구매 완료. 남은 골드 " << m_player.GetGold() << endl;
    }
    catch (const NotEnoughGold& e)
    {
        cout << e.what() << ". " << e.GetShortage() << "골드가 더 필요합니다." << endl;
    }
}

void Town::Sell()
{
    vector<pair<string, int>> items = m_player.GetInventory().GetSorted();
    if (items.empty())
    {
        cout << "팔 아이템이 없습니다." << endl;
        return;
    }

    for (size_t i = 0; i < items.size(); ++i)
    {
        int price = m_items.Get(items[i].first).price / 2;
        cout << setw(2) << i + 1 << ". " << left << setw(10) << items[i].first << right
             << " x" << items[i].second << setw(6) << price << "골드" << endl;
    }

    int choice = ReadInt("팔 아이템 번호(0.취소) > ", 0, static_cast<int>(items.size()));
    if (choice == 0)
    {
        return;
    }

    const string& name = items[choice - 1].first;
    int price = m_items.Get(name).price / 2;
    m_player.RemoveItem(name);
    m_player.AddGold(price);
    cout << name << " 판매 완료. 가진 골드 " << m_player.GetGold() << endl;
}

void Town::Inn()
{
    try
    {
        m_player.SpendGold(InnPrice);
        m_player.Heal(m_player.GetMaxHp());
        cout << InnPrice << "골드를 내고 푹 쉬었습니다. HP " << m_player.GetHp()
             << "/" << m_player.GetMaxHp() << endl;
    }
    catch (const NotEnoughGold& e)
    {
        cout << e.what() << ". 여관비는 " << InnPrice << "골드입니다." << endl;
    }
}

void Town::ShowStatus() const
{
    m_player.PrintStatus();
    m_player.GetInventory().Print();
}
```

- `Buy`는 아이템 DB의 `map`을 `vector<ItemInfo>`로 옮긴 뒤 가격순으로 정렬합니다. 가격이 같으면 이름순입니다. 정렬 기준은 람다로 넘깁니다(19-7). `map`은 이름순으로만 정렬되어 있으므로, 다른 순서가 필요하면 이렇게 `vector`로 옮겨 정렬합니다.
- 목록은 `setw`, `left`, `right`로 칸을 맞춰 표처럼 출력합니다(Chapter 01). 이름은 왼쪽 정렬, 가격은 오른쪽 정렬입니다.
- 구매는 `SpendGold`를 먼저 부르고 성공했을 때만 `AddItem`을 부릅니다. 골드가 모자라면 `SpendGold`가 `NotEnoughGold`를 던지므로 `AddItem`까지 가지 않습니다. 골드 검사를 `Town`이 따로 하지 않고 `Player`의 규칙을 그대로 씁니다.
- `catch`는 `NotEnoughGold`만 잡습니다. 이 자리에서 처리할 수 있는 오류는 골드 부족뿐이고, 다른 오류는 위로 올려 보냅니다.
- 판매 가격은 산 가격의 절반입니다. `Sell`도 21-6의 `GetSorted`로 정렬된 가방 목록을 씁니다.
- 여관은 30골드를 받고 HP를 모두 채웁니다. 최대 HP만큼 회복하면 `SetHp`가 최대 HP에서 멈춥니다.

**확인용 `main.cpp`**

```cpp
// main.cpp
#include <iostream>
#include "ItemDatabase.h"
#include "Player.h"
#include "Town.h"
using namespace std;

int main()
{
    ItemDatabase items;
    Player arin("Arin");
    arin.AddItem("Potion", 2);
    arin.TakeDamage(60);
    arin.SpendGold(40);

    Town town(arin, items);
    town.ShowStatus();
    town.Shop();
    town.Inn();
    town.Inn();
    town.ShowStatus();
    return 0;
}
```

상점에서 `1`(구매), `1`(Potion), `1`(구매), `3`(Elixir), `2`(판매), `1`(Potion), `0`(나가기)을 차례로 넣었습니다.

**실행 결과**

```text
Arin HP 60/120  Lv.1  공격력 15  경험치 0/15  골드 60
가방: Potion x2
===== 상점 ===== 가진 골드 60
1.구매 2.판매 0.나가기 > 1
 1. Potion       50골드  HP를 30 회복한다
 2. HiPotion    120골드  HP를 80 회복한다
 3. Elixir      200골드  HP를 모두 회복한다
 4. ExpBook     300골드  경험치를 50 얻는다
살 아이템 번호(0.취소) > 1
Potion 구매 완료. 남은 골드 10
===== 상점 ===== 가진 골드 10
1.구매 2.판매 0.나가기 > 1
 1. Potion       50골드  HP를 30 회복한다
 2. HiPotion    120골드  HP를 80 회복한다
 3. Elixir      200골드  HP를 모두 회복한다
 4. ExpBook     300골드  경험치를 50 얻는다
살 아이템 번호(0.취소) > 3
골드가 부족합니다. 190골드가 더 필요합니다.
===== 상점 ===== 가진 골드 10
1.구매 2.판매 0.나가기 > 2
 1. Potion     x3    25골드
팔 아이템 번호(0.취소) > 1
Potion 판매 완료. 가진 골드 35
===== 상점 ===== 가진 골드 35
1.구매 2.판매 0.나가기 > 0
30골드를 내고 푹 쉬었습니다. HP 120/120
골드가 부족합니다. 여관비는 30골드입니다.
Arin HP 120/120  Lv.1  공격력 15  경험치 0/15  골드 5
가방: Potion x2
```

- 상점 목록은 가격이 낮은 것부터 나왔습니다. 21-5의 `map` 순서와 다릅니다.
- 골드 10으로 200골드짜리 `Elixir`를 사려 하자 "190골드가 더 필요합니다"가 나왔고, 상점 메뉴로 돌아왔습니다.
- `Potion`은 50골드의 절반인 25골드에 팔렸습니다.
- 여관에 두 번 갔는데, 두 번째에는 골드가 5뿐이라 쉬지 못했습니다.

### 21-10 8단계: `Dungeon`

던전에서는 플레이어가 "앞으로"를 고를 때마다 한 걸음 나아가고, 걸음마다 무작위로 한 가지 일이 일어납니다. 마을로 돌아가기를 고르거나 전투에서 지면 탐험이 끝납니다.

```cpp
// Dungeon.h
#pragma once
#include <queue>
#include <string>
#include "ItemDatabase.h"
#include "MonsterFactory.h"
#include "Player.h"
#include "Random.h"

enum class DungeonResult { BackToTown, Died };

class Dungeon
{
public:
    Dungeon(Player& player, const ItemDatabase& items, const MonsterFactory& monsters, Random& rng);

    DungeonResult Explore();

private:
    bool Step();
    void PrintEvents();

    Player& m_player;
    const ItemDatabase& m_items;
    const MonsterFactory& m_monsters;
    Random& m_rng;
    int m_floor;
    std::queue<std::string> m_events;
};
```

```cpp
// Dungeon.cpp
#include <iostream>
#include <memory>
#include "Battle.h"
#include "Dungeon.h"
#include "Input.h"
using namespace std;

const int DropChance = 20;

Dungeon::Dungeon(Player& player, const ItemDatabase& items, const MonsterFactory& monsters, Random& rng)
    : m_player(player), m_items(items), m_monsters(monsters), m_rng(rng), m_floor(1)
{
}

DungeonResult Dungeon::Explore()
{
    cout << "던전 1층에 들어왔습니다." << endl;
    while (true)
    {
        string prompt = "[" + to_string(m_floor) + "층] 1.앞으로 2.마을로 > ";
        int choice = ReadInt(prompt, 1, 2);
        if (choice == 2)
        {
            cout << "마을로 돌아갑니다." << endl;
            return DungeonResult::BackToTown;
        }

        if (!Step())
        {
            return DungeonResult::Died;
        }
        PrintEvents();
    }
}

bool Dungeon::Step()
{
    int roll = m_rng.Range(1, 100);
    if (roll <= 50)
    {
        unique_ptr<Monster> monster = m_monsters.Create(m_floor, m_rng);
        Battle battle(m_player, *monster, m_items, m_rng);
        BattleResult result = battle.Run();
        if (result == BattleResult::Lose)
        {
            return false;
        }
        if (result == BattleResult::Win && m_rng.Chance(DropChance))
        {
            m_player.AddItem("Potion");
            m_events.push(monster->GetName() + "이(가) 떨어뜨린 Potion 1개를 주웠습니다");
        }
    }
    else if (roll <= 70)
    {
        int gold = m_rng.Range(10, 30) * m_floor;
        m_player.AddGold(gold);
        m_events.push("보물 상자에서 " + to_string(gold) + "골드를 찾았습니다");
    }
    else if (roll <= 85)
    {
        ++m_floor;
        m_events.push("계단을 내려가 " + to_string(m_floor) + "층에 도착했습니다");
    }
    else
    {
        m_events.push("조용한 통로입니다. 아무 일도 없었습니다");
    }

    if (m_player.GetHp() * 100 / m_player.GetMaxHp() < 30)
    {
        m_events.push("HP가 30% 아래입니다. 마을에서 쉬는 것이 좋습니다");
    }
    return true;
}

void Dungeon::PrintEvents()
{
    while (!m_events.empty())
    {
        cout << "* " << m_events.front() << endl;
        m_events.pop();
    }
}
```

`Step`은 1부터 100까지 하나를 뽑아 일어날 일을 정합니다.

| 뽑은 수 | 확률 | 일어나는 일 |
|---|---|---|
| 1 \~ 50 | 50% | 몬스터와 전투. 이기면 20% 확률로 `Potion`을 주움 |
| 51 \~ 70 | 20% | 보물 상자. `10 \~ 30 × 층` 골드 |
| 71 \~ 85 | 15% | 계단. 한 층 내려감 |
| 86 \~ 100 | 15% | 아무 일도 없음 |

- `Chance`를 여러 번 부르면 확률을 나누기가 어렵습니다. 수 하나를 뽑아 구간으로 나누면 네 가지 확률의 합이 정확히 100%가 됩니다.
- 몬스터는 `m_monsters.Create(m_floor, m_rng)`로 만듭니다. 층이 깊어지면 21-7의 규칙대로 강한 몬스터가 나오고, 보물 상자의 골드도 층에 비례해 커집니다.
- `unique_ptr<Monster>`는 `if` 블록 안의 지역 변수입니다. 전투가 끝나 블록을 벗어나면 몬스터가 자동으로 지워집니다.
- 전투 장면은 `Battle`이 바로 출력하지만, 걸음의 결과 메시지는 `m_events` 큐에 넣어 두었다가 걸음이 끝날 때 `PrintEvents`가 한꺼번에 출력합니다. 큐는 먼저 넣은 것이 먼저 나오므로 일이 일어난 순서대로 출력됩니다(18-8). 결과 메시지를 한곳에서 출력하면 앞에 `*`를 붙이는 것 같은 모양을 한 번에 바꿀 수 있습니다.
- 걸음이 끝날 때 HP가 30% 아래이면 경고 메시지를 하나 더 넣습니다.
- `Step`은 플레이어가 쓰러지면 `false`를 돌려줍니다. `Explore`는 그때 `DungeonResult::Died`를 돌려주고, 마을로 가기를 고르면 `BackToTown`을 돌려줍니다.

**확인용 `main.cpp`**

```cpp
// main.cpp
#include <iostream>
#include "Dungeon.h"
#include "ItemDatabase.h"
#include "MonsterFactory.h"
#include "Random.h"
using namespace std;

int main()
{
    Random rng(274);
    ItemDatabase items;
    MonsterFactory factory;
    factory.LoadFromFile("monsters.txt");

    Player arin("Arin");
    arin.AddItem("Potion", 2);

    Dungeon dungeon(arin, items, factory, rng);
    DungeonResult result = dungeon.Explore();
    if (result == DungeonResult::Died)
    {
        cout << "결과: 쓰러짐" << endl;
    }
    else
    {
        cout << "결과: 마을로 귀환" << endl;
    }
    arin.PrintStatus();
    arin.GetInventory().Print();
    return 0;
}
```

`1`을 여덟 번 넣어 계속 앞으로 가고, 마지막에 `2`를 넣어 마을로 돌아갔습니다.

**실행 결과**

```text
던전 1층에 들어왔습니다.
[1층] 1.앞으로 2.마을로 > 1
Goblin이(가) 나타났습니다!
[Arin HP 120/120] vs [Goblin HP 45/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 15 피해
Goblin의 훔치기! 골드 10을 빼앗겼습니다
[Arin HP 120/120] vs [Goblin HP 30/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! 치명타! Goblin에게 28 피해
Goblin의 공격! Arin에게 8 피해
[Arin HP 112/120] vs [Goblin HP 2/45]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 12 피해
Goblin 처치! 경험치 10, 골드 20 획득
[1층] 1.앞으로 2.마을로 > 1
* 계단을 내려가 2층에 도착했습니다
[2층] 1.앞으로 2.마을로 > 1
Bat이(가) 나타났습니다!
[Arin HP 112/120] vs [Bat HP 25/25]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! 치명타! Bat에게 34 피해
Bat 처치! 경험치 8, 골드 12 획득
레벨 업! Lv.2 최대 HP 140, 공격력 19
* Bat이(가) 떨어뜨린 Potion 1개를 주웠습니다
[2층] 1.앞으로 2.마을로 > 1
* 보물 상자에서 22골드를 찾았습니다
[2층] 1.앞으로 2.마을로 > 2
마을로 돌아갑니다.
결과: 마을로 귀환
Arin HP 140/140  Lv.2  공격력 19  경험치 3/30  골드 144
가방: Potion x3
```

- 한 걸음마다 전투, 계단, 보물 상자처럼 서로 다른 일이 일어났습니다.
- 2층으로 내려간 뒤에는 1층에서 나오지 않는 `Bat`이 나왔습니다.
- `Bat`을 쓰러뜨린 걸음에서는 레벨 업 메시지가 전투 안에서 바로 나오고, `Potion`을 주웠다는 결과 메시지는 걸음이 끝난 뒤 `*`와 함께 나왔습니다.
- 보물 상자의 22골드는 2층이므로 `11 × 2`입니다.

### 21-11 9단계: `SaveSystem`

저장과 불러오기는 오류가 가장 많이 생기는 곳입니다. 파일이 없을 수도 있고, 사람이 메모장으로 열어 잘못 고쳤을 수도 있고, 저장하는 도중에 문제가 생길 수도 있습니다. 세 가지를 모두 막습니다.

**세이브 파일 형식**

한 줄에 "이름 값"을 하나씩 적는 텍스트 파일입니다. 메모장으로 열어 읽을 수 있고, 어느 줄이 잘못되었는지 줄 번호로 알려 줄 수 있습니다.

| 줄 | 내용 | 예 |
|---|---|---|
| 1 | 파일 종류와 형식 버전 | `DungeonRPG 1` |
| 2 \~ 6 | 이름, 레벨, 경험치, 골드, HP | `level 2` |
| 7부터 | 가방의 아이템. 한 줄에 하나 | `item Potion 3` |

첫 줄의 `1`은 형식 버전입니다. 나중에 저장할 항목이 늘어 형식이 바뀌면 `2`로 올립니다. 그러면 불러오는 쪽이 첫 줄만 보고 예전 형식인지, 다른 프로그램의 파일인지 알 수 있습니다.

**세이브 파일 예외**

```cpp
class SaveFileError : public DataFileError
{
public:
    SaveFileError(const std::string& fileName, const std::string& message)
        : DataFileError(fileName, message)
    {
    }

    SaveFileError(const std::string& fileName, int line, const std::string& message)
        : DataFileError(fileName, line, message)
    {
    }
};
```

`SaveFileError`는 `DataFileError`에서 파생됩니다. 지금까지 만든 예외 클래스를 모두 모으면 다음과 같습니다.

```text
exception
 ├─ runtime_error
 │   ├─ NotEnoughGold       골드 부족 (21-4)
 │   └─ DataFileError       데이터 파일 오류 (21-7)
 │       └─ SaveFileError   세이브 파일 오류 (21-11)
 └─ logic_error
     └─ out_of_range
         └─ UnknownItem     없는 아이템 (21-5)
```

타이틀 화면은 `SaveFileError`만 잡아 "불러오기 실패"를 알리고, 게임 데이터를 읽는 곳은 `DataFileError`로 잡아 두 오류를 함께 받을 수 있습니다.

**`SaveGuard`**

20-13에서 만들고 20-15에서 소멸자를 고친 `SaveGuard`를 헤더로 옮깁니다. 헤더이므로 `std::`를 붙여 썼을 뿐 내용은 같습니다.

```cpp
// SaveGuard.h
#pragma once
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>

class SaveGuard
{
public:
    SaveGuard(const std::string& path)
        : m_path(path),
          m_tempPath(path + ".tmp"),
          m_out(m_tempPath)
    {
        if (!m_out)
        {
            throw std::runtime_error(m_tempPath + " 파일을 만들 수 없습니다");
        }
    }

    ~SaveGuard()
    {
        if (!m_committed)
        {
            m_out.close();
            try
            {
                std::filesystem::remove(m_tempPath);
            }
            catch (const std::exception& e)
            {
                std::cerr << "임시 파일을 지우지 못했습니다: " << e.what() << std::endl;
            }
        }
    }

    std::ofstream& Out()
    {
        return m_out;
    }

    void Commit()
    {
        m_out.close();
        std::filesystem::rename(m_tempPath, m_path);
        m_committed = true;
    }

private:
    std::string m_path;
    std::string m_tempPath;
    std::ofstream m_out;
    bool m_committed = false;
};
```

- 생성자가 `save.txt.tmp`라는 임시 파일을 엽니다. 저장할 내용은 모두 이 임시 파일에 씁니다.
- 끝까지 문제없이 썼으면 `Commit`이 임시 파일의 이름을 `save.txt`로 바꿉니다. 예전 `save.txt`는 이때 새 파일로 바뀝니다.
- `Commit`을 부르기 전에 예외가 나면 소멸자가 임시 파일을 지웁니다. 예전 `save.txt`는 건드리지 않았으므로 그대로 남습니다.
- 임시 파일을 지우다 실패해도 소멸자는 예외를 밖으로 내보내지 않고 `cerr`에 알리기만 합니다.

**`SaveSystem`**

```cpp
// SaveSystem.h
#pragma once
#include <memory>
#include <string>
#include "ItemDatabase.h"
#include "Player.h"

class SaveSystem
{
public:
    SaveSystem(const std::string& path);

    bool HasSave() const;
    void Save(const Player& player) const;
    std::unique_ptr<Player> Load(const ItemDatabase& items) const;

private:
    std::string m_path;
};
```

```cpp
// SaveSystem.cpp
#include <filesystem>
#include <fstream>
#include <sstream>
#include <stdexcept>
#include <vector>
#include "GameErrors.h"
#include "Input.h"
#include "SaveGuard.h"
#include "SaveSystem.h"
using namespace std;

const string SaveHeader = "DungeonRPG 1";

static int ToNumber(const string& path, int lineNo, const string& text)
{
    try
    {
        return ParseNumber(text);
    }
    catch (const exception& e)
    {
        throw SaveFileError(path, lineNo, e.what());
    }
}

static string ReadValue(const string& path, int lineNo, const string& line, const string& key)
{
    istringstream ss(line);
    string readKey;
    string value;
    if (!(ss >> readKey >> value) || readKey != key)
    {
        throw SaveFileError(path, lineNo, key + " 항목이 있어야 합니다");
    }
    return value;
}

SaveSystem::SaveSystem(const string& path)
    : m_path(path)
{
}

bool SaveSystem::HasSave() const
{
    return filesystem::exists(m_path);
}

void SaveSystem::Save(const Player& player) const
{
    SaveGuard guard(m_path);
    ofstream& out = guard.Out();

    out << SaveHeader << "\n";
    out << "name " << player.GetName() << "\n";
    out << "level " << player.GetLevel() << "\n";
    out << "exp " << player.GetExp() << "\n";
    out << "gold " << player.GetGold() << "\n";
    out << "hp " << player.GetHp() << "\n";
    for (const auto& [name, count] : player.GetInventory().GetSorted())
    {
        out << "item " << name << " " << count << "\n";
    }

    if (!out)
    {
        throw runtime_error("저장하는 중에 쓰기 오류가 났습니다");
    }
    guard.Commit();
}

unique_ptr<Player> SaveSystem::Load(const ItemDatabase& items) const
{
    ifstream fin(m_path);
    if (!fin)
    {
        throw SaveFileError(m_path, "파일을 열 수 없습니다");
    }

    vector<string> lines;
    string line;
    while (getline(fin, line))
    {
        lines.push_back(line);
    }

    if (lines.size() < 6)
    {
        throw SaveFileError(m_path, "줄 수가 모자랍니다");
    }
    if (lines[0] != SaveHeader)
    {
        throw SaveFileError(m_path, 1, "세이브 파일의 첫 줄이 아닙니다");
    }

    string name = ReadValue(m_path, 2, lines[1], "name");
    int level = ToNumber(m_path, 3, ReadValue(m_path, 3, lines[2], "level"));
    int exp = ToNumber(m_path, 4, ReadValue(m_path, 4, lines[3], "exp"));
    int gold = ToNumber(m_path, 5, ReadValue(m_path, 5, lines[4], "gold"));
    int hp = ToNumber(m_path, 6, ReadValue(m_path, 6, lines[5], "hp"));
    if (level < 1 || level > 99)
    {
        throw SaveFileError(m_path, 3, "레벨은 1부터 99까지입니다");
    }
    if (hp < 1 || hp > Player::MaxHpAt(level))
    {
        throw SaveFileError(m_path, 6, "HP가 범위를 벗어났습니다");
    }

    auto player = make_unique<Player>(name, level, exp, gold, hp);
    for (size_t i = 6; i < lines.size(); ++i)
    {
        int lineNo = static_cast<int>(i) + 1;
        istringstream ss(lines[i]);
        string key;
        string itemName;
        string countText;
        if (!(ss >> key >> itemName >> countText) || key != "item")
        {
            throw SaveFileError(m_path, lineNo, "item 이름 개수 형식이어야 합니다");
        }

        int count = ToNumber(m_path, lineNo, countText);
        if (count < 1)
        {
            throw SaveFileError(m_path, lineNo, "개수는 1 이상이어야 합니다");
        }
        try
        {
            items.Get(itemName);
        }
        catch (const UnknownItem& e)
        {
            throw SaveFileError(m_path, lineNo, e.what());
        }
        player->AddItem(itemName, count);
    }
    return player;
}
```

- `Save`는 `SaveGuard`의 `Out()`이 돌려준 `ofstream`에 씁니다. 쓰기가 끝나면 스트림 상태를 확인하고, 문제가 없을 때만 `Commit`합니다.
- `Load`는 파일 전체를 줄 단위로 `vector<string>`에 읽은 뒤 검사합니다. 줄 수, 첫 줄, 각 줄의 이름과 값, 값의 범위를 차례로 봅니다.
- `ReadValue`는 `istringstream`으로 한 줄을 "이름"과 "값"으로 나누고, 이름이 기대한 것과 다르면 `SaveFileError`를 던집니다. `level` 자리에 `gold`가 적혀 있는 것도 잡아냅니다.
- 레벨은 1부터 99까지, HP는 1부터 그 레벨의 최대 HP까지만 받습니다. 최대 HP는 `Player::MaxHpAt`으로 계산합니다. 객체가 아직 없어도 부를 수 있는 `static` 멤버 함수라서 가능합니다.
- 가방의 아이템은 아이템 DB에 있는 이름인지 확인합니다. `items.Get`이 던진 `UnknownItem`을 잡아 줄 번호가 붙은 `SaveFileError`로 바꿔 던집니다. 21-7의 `ToNumber`와 같은 방법입니다.
- 모든 검사를 통과하면 `make_unique<Player>`로 만든 플레이어를 돌려줍니다. 검사 도중에 예외가 나면 `unique_ptr`가 플레이어를 지우고, `ifstream`은 소멸자가 파일을 닫습니다. 정리하는 코드를 따로 쓰지 않아도 됩니다.
- `HasSave`는 `filesystem::exists`로 파일이 있는지만 확인합니다(12-17). 타이틀 화면이 "이어하기"를 보여 줄지 정할 때 씁니다.

**확인용 `main.cpp`**

일부러 망가뜨린 세이브 파일 네 개를 준비합니다. `bad_head.txt`는 첫 줄이 `DungeonRPG 2`이고, `bad_level.txt`는 레벨이 `2x`, `bad_hp.txt`는 HP가 `9999`, `bad_item.txt`는 여덟째 줄의 아이템 이름이 `Elixer`입니다.

```cpp
// main.cpp
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>
#include "GameErrors.h"
#include "ItemDatabase.h"
#include "SaveSystem.h"
using namespace std;

void PrintFile(const string& path)
{
    ifstream fin(path);
    string line;
    while (getline(fin, line))
    {
        cout << "  " << line << endl;
    }
}

int main()
{
    ItemDatabase items;
    SaveSystem save("save.txt");
    cout << boolalpha << "저장 전 HasSave: " << save.HasSave() << endl;

    Player arin("Arin");
    arin.GainExp(20);
    arin.TakeDamage(35);
    arin.AddItem("Potion", 3);
    arin.AddItem("Elixir");
    save.Save(arin);
    cout << "저장 후 HasSave: " << save.HasSave() << endl;
    PrintFile("save.txt");

    unique_ptr<Player> loaded = save.Load(items);
    loaded->PrintStatus();
    loaded->GetInventory().Print();

    vector<string> files = { "none.txt", "bad_head.txt", "bad_level.txt", "bad_hp.txt", "bad_item.txt" };
    for (const string& file : files)
    {
        try
        {
            SaveSystem other(file);
            other.Load(items);
        }
        catch (const SaveFileError& e)
        {
            cout << "불러오기 실패: " << e.what() << endl;
        }
    }
    return 0;
}
```

**실행 결과**

```text
저장 전 HasSave: false
레벨 업! Lv.2 최대 HP 140, 공격력 19
저장 후 HasSave: true
  DungeonRPG 1
  name Arin
  level 2
  exp 5
  gold 100
  hp 105
  item Elixir 1
  item Potion 3
Arin HP 105/140  Lv.2  공격력 19  경험치 5/30  골드 100
가방: Elixir x1 Potion x3
불러오기 실패: none.txt: 파일을 열 수 없습니다
불러오기 실패: bad_head.txt 1번째 줄: 세이브 파일의 첫 줄이 아닙니다
불러오기 실패: bad_level.txt 3번째 줄: 숫자가 아닙니다: 2x
불러오기 실패: bad_hp.txt 6번째 줄: HP가 범위를 벗어났습니다
불러오기 실패: bad_item.txt 8번째 줄: 없는 아이템입니다: Elixer
```

- 저장하기 전에는 `HasSave()`가 `false`, 저장한 뒤에는 `true`입니다.
- `save.txt`의 내용이 표의 형식 그대로입니다. 아이템은 이름순으로 저장되었습니다.
- 불러온 플레이어의 상태와 가방이 저장한 것과 같습니다.
- 없는 파일과 망가진 파일 네 개가 각각 파일 이름, 줄 번호, 원인이 담긴 메시지를 냈습니다. 어느 줄을 고쳐야 하는지 메시지만 보고 알 수 있습니다.

### 21-12 10단계: `Game`

마지막으로 모든 부품을 가지고 화면을 바꿔 가며 게임을 진행하는 `Game` 클래스를 만듭니다. 21-2에서 정한 `GameState`가 여기서 쓰입니다.

```cpp
// Game.h
#pragma once
#include <memory>
#include "ItemDatabase.h"
#include "MonsterFactory.h"
#include "Player.h"
#include "Random.h"
#include "SaveSystem.h"

enum class GameState { Title, Town, Dungeon, GameOver, Quit };

class Game
{
public:
    Game(unsigned int seed);

    void Run();

private:
    void RunTitle();
    void RunTown();
    void RunDungeon();
    void RunGameOver();

    Random m_rng;
    ItemDatabase m_items;
    MonsterFactory m_monsters;
    SaveSystem m_save;
    std::unique_ptr<Player> m_player;
    GameState m_state;
};
```

- `Game`은 게임 내내 살아 있어야 하는 객체를 멤버로 가집니다. `Random`, 아이템 DB, 몬스터 팩토리, 세이브 시스템은 하나씩만 있으면 되고, 모두 `Game` 객체와 함께 만들어지고 사라집니다.
- 플레이어는 `unique_ptr<Player>`입니다. 타이틀 화면에서는 플레이어가 아직 없고, 새 게임이나 이어하기를 고를 때 만들어집니다. 게임 오버가 되면 `reset()`으로 지웁니다.

```cpp
// Game.cpp
#include <iostream>
#include "Dungeon.h"
#include "Game.h"
#include "GameErrors.h"
#include "Input.h"
#include "Town.h"
using namespace std;

Game::Game(unsigned int seed)
    : m_rng(seed), m_save("save.txt"), m_state(GameState::Title)
{
}

void Game::Run()
{
    try
    {
        m_monsters.LoadFromFile("monsters.txt");
    }
    catch (const DataFileError& e)
    {
        cout << "게임 데이터를 읽지 못했습니다. " << e.what() << endl;
        return;
    }

    while (m_state != GameState::Quit)
    {
        try
        {
            switch (m_state)
            {
            case GameState::Title:
                RunTitle();
                break;
            case GameState::Town:
                RunTown();
                break;
            case GameState::Dungeon:
                RunDungeon();
                break;
            case GameState::GameOver:
                RunGameOver();
                break;
            case GameState::Quit:
                break;
            }
        }
        catch (const exception& e)
        {
            cout << "오류: " << e.what() << endl;
            if (cin)
            {
                cout << "타이틀로 돌아갑니다." << endl;
                m_state = GameState::Title;
            }
            else
            {
                m_state = GameState::Quit;
            }
        }
    }
    cout << "게임을 종료합니다." << endl;
}

void Game::RunTitle()
{
    cout << "===== 던전 RPG =====" << endl;
    int choice = 0;
    if (m_save.HasSave())
    {
        choice = ReadInt("1.새 게임 2.이어하기 0.종료 > ", 0, 2);
    }
    else
    {
        choice = ReadInt("1.새 게임 0.종료 > ", 0, 1);
    }

    if (choice == 0)
    {
        m_state = GameState::Quit;
    }
    else if (choice == 1)
    {
        string name = ReadName("이름 > ");
        m_player = make_unique<Player>(name);
        m_player->AddItem("Potion", 2);
        cout << name << "의 모험이 시작됩니다." << endl;
        m_state = GameState::Town;
    }
    else
    {
        try
        {
            m_player = m_save.Load(m_items);
            cout << m_player->GetName() << "의 기록을 불러왔습니다." << endl;
            m_state = GameState::Town;
        }
        catch (const SaveFileError& e)
        {
            cout << "불러오기 실패: " << e.what() << endl;
        }
    }
}

void Game::RunTown()
{
    Town town(*m_player, m_items);
    cout << "===== 마을 =====" << endl;
    int choice = ReadInt("1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > ", 0, 5);
    switch (choice)
    {
    case 1:
        m_state = GameState::Dungeon;
        break;
    case 2:
        town.Shop();
        break;
    case 3:
        town.Inn();
        break;
    case 4:
        town.ShowStatus();
        break;
    case 5:
        m_save.Save(*m_player);
        cout << "저장했습니다." << endl;
        break;
    case 0:
        m_state = GameState::Title;
        break;
    }
}

void Game::RunDungeon()
{
    Dungeon dungeon(*m_player, m_items, m_monsters, m_rng);
    if (dungeon.Explore() == DungeonResult::Died)
    {
        m_state = GameState::GameOver;
    }
    else
    {
        m_state = GameState::Town;
    }
}

void Game::RunGameOver()
{
    cout << "===== GAME OVER =====" << endl;
    cout << m_player->GetName() << "의 모험은 Lv." << m_player->GetLevel() << "에서 끝났습니다." << endl;
    m_player.reset();
    m_state = GameState::Title;
}
```

```cpp
// main.cpp
#include "Game.h"
using namespace std;

int main()
{
    Game game(42);
    game.Run();
    return 0;
}
```

- `Run`은 먼저 `monsters.txt`를 읽습니다. 몬스터 데이터가 없으면 게임을 할 수 없으므로, 이 오류만은 메시지를 출력하고 곧바로 끝냅니다.
- `while (m_state != GameState::Quit)` 반복 한 번이 화면 하나를 처리합니다. `switch`가 지금 상태에 맞는 함수를 부르고, 그 함수가 `m_state`를 바꾸면 다음 반복에서 다른 화면이 나옵니다. C Chapter 28의 `main` 안에 있던 큰 `while`과 `switch`가 이렇게 클래스 안으로 들어왔습니다.
- `switch`에 `GameState`의 다섯 값을 모두 적었습니다. `Quit`은 반복 조건에서 걸러지므로 실제로는 오지 않지만, 모두 적어 두면 빠진 상태가 없다는 것이 코드에 드러납니다.
- `RunTown`과 `RunDungeon`은 부를 때마다 `Town`과 `Dungeon` 객체를 지역 변수로 만듭니다. 이 객체들은 플레이어를 참조로 빌려 쓸 뿐이므로 만들고 지우는 비용이 거의 없습니다. `Dungeon`을 새로 만들면 층이 1층부터 다시 시작합니다.
- `RunTitle`의 이어하기는 `SaveFileError`를 잡아 "불러오기 실패"를 출력하고 타이틀에 머무릅니다. 세이브 파일이 망가졌어도 새 게임은 할 수 있어야 하기 때문입니다.

**마지막 그물: 반복마다 한 번의 `try`**

반복문 안쪽 전체를 `try`로 감싸고 `exception&`로 잡았습니다. 각 화면이 자기 자리에서 처리하지 못한 예외는 모두 여기까지 올라옵니다(20-7). 잡지 않은 예외는 프로그램을 멈추게 하지만, 여기서 잡으면 메시지를 출력하고 타이틀로 돌아가 게임을 계속할 수 있습니다.

한 가지 예외만은 타이틀로 돌아가도 소용이 없습니다. 21-3의 `ReadLine`이 던지는 "입력이 끝났습니다"입니다. 입력이 끝난 뒤에는 무엇을 물어도 답을 받을 수 없으므로, `cin`이 실패 상태이면 `Quit`으로 바꿔 끝냅니다.

`main`은 `Game` 객체 하나를 만들고 `Run`을 부르는 일만 합니다. 시드를 `42`로 고정했으므로 21-1의 플레이 화면은 몇 번을 실행해도 같게 나옵니다. 매번 다른 게임을 하려면 `42` 대신 19-17의 `random_device`로 만든 값을 넘깁니다.

**실행 결과**

21-1의 플레이에서 저장한 뒤 다시 실행해 이어하기를 골랐습니다. `2`, `4`, `0`, `0`을 차례로 넣었습니다.

```text
===== 던전 RPG =====
1.새 게임 2.이어하기 0.종료 > 2
Arin의 기록을 불러왔습니다.
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 4
Arin HP 140/140  Lv.2  공격력 19  경험치 1/30  골드 50
가방: Potion x4
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 0
===== 던전 RPG =====
1.새 게임 2.이어하기 0.종료 > 0
게임을 종료합니다.
```

이번에는 `save.txt`의 셋째 줄을 `level 2x`로 망가뜨린 뒤 실행해 `2`를 넣고, 다음 메뉴에서 `Ctrl + Z`와 `Enter`를 눌러 입력을 끝냈습니다.

```text
===== 던전 RPG =====
1.새 게임 2.이어하기 0.종료 > 2
불러오기 실패: save.txt 3번째 줄: 숫자가 아닙니다: 2x
===== 던전 RPG =====
1.새 게임 2.이어하기 0.종료 > ^Z
오류: 입력이 끝났습니다
게임을 종료합니다.
```

- 첫 번째 실행에서는 저장한 레벨, 경험치, 골드, 가방이 그대로 돌아왔습니다. 세이브 파일이 있으므로 타이틀에 "2.이어하기"가 나왔습니다.
- 두 번째 실행에서는 망가진 파일 때문에 불러오기에 실패했지만 프로그램은 멈추지 않고 타이틀로 돌아왔습니다.
- 입력이 끝나자 `ReadLine`의 예외가 `Game::Run`의 `catch`까지 올라왔고, `cin`이 실패 상태이므로 게임을 끝냈습니다.

### 21-13 전체 코드와 점검

**파일 목록**

프로젝트는 헤더 15개, 소스 파일 14개, 데이터 파일 1개로 이루어집니다. 각 파일의 전체 코드가 나오는 곳은 다음과 같습니다.

| 파일 | 전체 코드 |
|---|---|
| `Random.h`, `Random.cpp`, `Input.h`, `Input.cpp` | 21-3 |
| `Character.h`, `Character.cpp`, `Monster.h`, `Monster.cpp` | 21-4 |
| `Player.h` | 21-6 |
| `Player.cpp` | 21-4에 21-6의 세 함수를 더한 것 |
| `ItemDatabase.h`, `ItemDatabase.cpp` | 21-5 |
| `Inventory.h`, `Inventory.cpp` | 21-6 |
| `MonsterFactory.h`, `MonsterFactory.cpp`, `monsters.txt` | 21-7 |
| `Battle.h`, `Battle.cpp` | 21-8 |
| `Town.h`, `Town.cpp` | 21-9 |
| `Dungeon.h`, `Dungeon.cpp` | 21-10 |
| `SaveGuard.h`, `SaveSystem.h`, `SaveSystem.cpp` | 21-11 |
| `Game.h`, `Game.cpp`, `main.cpp` | 21-12 |
| `GameErrors.h` | 아래 |

`GameErrors.h`는 단계마다 예외 클래스를 하나씩 더했으므로 완성된 모습을 한 번에 보입니다.

```cpp
// GameErrors.h
#pragma once
#include <stdexcept>
#include <string>

class NotEnoughGold : public std::runtime_error
{
public:
    NotEnoughGold(int price, int gold)
        : std::runtime_error("골드가 부족합니다"),
          m_shortage(price - gold)
    {
    }

    int GetShortage() const
    {
        return m_shortage;
    }

private:
    int m_shortage;
};

class UnknownItem : public std::out_of_range
{
public:
    UnknownItem(const std::string& name)
        : std::out_of_range("없는 아이템입니다: " + name)
    {
    }
};

class DataFileError : public std::runtime_error
{
public:
    DataFileError(const std::string& fileName, const std::string& message)
        : std::runtime_error(fileName + ": " + message)
    {
    }

    DataFileError(const std::string& fileName, int line, const std::string& message)
        : std::runtime_error(fileName + " " + std::to_string(line) + "번째 줄: " + message)
    {
    }
};

class SaveFileError : public DataFileError
{
public:
    SaveFileError(const std::string& fileName, const std::string& message)
        : DataFileError(fileName, message)
    {
    }

    SaveFileError(const std::string& fileName, int line, const std::string& message)
        : DataFileError(fileName, line, message)
    {
    }
};
```

단계별 확인용 `main.cpp`는 그 단계의 클래스를 시험하는 데만 썼습니다. 완성된 프로젝트의 `main.cpp`는 21-12의 것 하나입니다.

**배운 내용이 쓰인 곳**

| 장 | 쓰인 곳 |
|---|---|
| Chapter 11 클래스 | 모든 클래스, `static` 멤버 함수 `MaxHpAt`, 파일 나누기 |
| Chapter 12 파일 입출력 | `MonsterFactory::LoadFromFile`, `SaveSystem`, `istringstream`, `filesystem::exists` |
| Chapter 13 상속 | `Character` → `Player`, `Monster`, `protected` 멤버 함수 `SetHp`, `Grow` |
| Chapter 14 다형성 | `PrintStatus`, 가상 소멸자, `Hit(Character&, Character&)` |
| Chapter 15 추상 클래스 | `Character`의 순수 가상 함수 |
| Chapter 16 설계 | 클래스별 책임과 의존 방향, 단계별 빌드 |
| Chapter 17 템플릿 | `vector`, `map`, `unique_ptr`, `function` 같은 템플릿을 타입에 맞게 씀 |
| Chapter 18 컨테이너 | `map` 아이템 DB, `unordered_map` 가방, `queue` 이벤트, `pair`와 구조적 바인딩 |
| Chapter 19 알고리즘과 람다 | 상점과 가방의 `sort`, 아이템 효과와 특수 행동 람다, `function`, `<random>` |
| Chapter 20 예외와 RAII | `ReadInt`의 재입력, 예외 클래스 네 개, `SaveGuard`, `Game`의 마지막 `catch` |

**늘리기 쉬운 곳**

데이터와 동작을 코드에서 떼어 놓았으므로, 자주 늘어나는 것들은 한곳만 고치면 됩니다.

| 늘릴 것 | 고칠 곳 |
|---|---|
| 새 아이템 | `ItemDatabase` 생성자에 `Add` 한 줄 |
| 새 몬스터 | `monsters.txt`에 한 줄. 특수 행동이 있으면 `MonsterFactory` 생성자에 람다 하나 |
| 전투 밸런스 | `Battle.cpp` 위쪽의 상수 |
| 레벨 성장 | `Player::MaxHpAt`, `Player::AttackAt`, `Player::GetExpToNext` |
| 저장 항목 | `SaveSystem`의 `Save`와 `Load`, 그리고 첫 줄의 형식 버전 |

여기서 만든 클래스들의 `const`와 매개변수 설계를 다듬는 방법은 Chapter 23에서 다룹니다.

## 연습문제

모든 문제는 21-13까지 완성한 던전 RPG 프로젝트를 고칩니다. 문제에 주어진 `main.cpp`는 완성 프로젝트의 `main.cpp` 대신 잠시 넣어 확인하는 코드입니다. 확인이 끝나면 21-12의 `main.cpp`로 되돌립니다.

### 쉬움

#### 1. 새 아이템 추가하기

`Bread`를 새 아이템으로 추가하세요. 가격은 20골드, 설명은 "HP를 15 회복한다"이고, 쓰면 HP가 15 회복됩니다. `ItemDatabase.cpp`만 고칩니다. 다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include "ItemDatabase.h"
#include "Player.h"
using namespace std;

int main()
{
    ItemDatabase items;
    for (const auto& [name, info] : items.GetAll())
    {
        cout << name << " " << info.price << "골드: " << info.description << endl;
    }

    Player arin("Arin");
    arin.TakeDamage(40);
    items.Get("Bread").use(arin);
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Bread 20골드: HP를 15 회복한다
Elixir 200골드: HP를 모두 회복한다
ExpBook 300골드: 경험치를 50 얻는다
HiPotion 120골드: HP를 80 회복한다
Potion 50골드: HP를 30 회복한다
Arin의 HP가 15 회복되었습니다. (95/120)
```

<details><summary>정답</summary>

```cpp
ItemDatabase::ItemDatabase()
{
    Add({ "Potion", 50, "HP를 30 회복한다",
          [](Player& player) { HealPlayer(player, 30); } });
    Add({ "HiPotion", 120, "HP를 80 회복한다",
          [](Player& player) { HealPlayer(player, 80); } });
    Add({ "Elixir", 200, "HP를 모두 회복한다",
          [](Player& player) { HealPlayer(player, player.GetMaxHp()); } });
    Add({ "ExpBook", 300, "경험치를 50 얻는다", [](Player& player)
    {
        cout << "책을 읽고 경험치 50을 얻었습니다." << endl;
        player.GainExp(50);
    } });
    Add({ "Bread", 20, "HP를 15 회복한다",
          [](Player& player) { HealPlayer(player, 15); } });
}
```

생성자 끝에 `Add` 한 줄을 더했습니다. 회복 아이템이므로 `Potion`과 같은 모양으로 `HealPlayer`를 부르는 람다를 넣습니다. 상점, 전투, 저장 코드는 아이템 목록을 DB에서 읽으므로 고칠 필요가 없습니다. `map`이 이름순으로 정렬하므로 `Bread`가 목록 맨 앞에 나왔습니다.

</details>

#### 2. 새 몬스터 추가하기

3층부터 나오는 `Skeleton`을 추가하세요. HP 60, 공격력 11, 경험치 18, 골드 30입니다. 코드는 고치지 않습니다. 다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include <memory>
#include "MonsterFactory.h"
#include "Random.h"
using namespace std;

int main()
{
    MonsterFactory factory;
    factory.LoadFromFile("monsters.txt");
    cout << "몬스터 " << factory.GetCount() << "종류" << endl;

    Random rng(42);
    for (int i = 0; i < 6; ++i)
    {
        unique_ptr<Monster> monster = factory.Create(3, rng);
        monster->PrintStatus();
    }
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
몬스터 7종류
Goblin HP 45/45  공격력 8
Orc HP 80/80  공격력 12
Skeleton HP 60/60  공격력 11
Slime HP 30/30  공격력 5
Orc HP 80/80  공격력 12
Orc HP 80/80  공격력 12
```

<details><summary>정답</summary>

`monsters.txt`의 마지막에 한 줄을 더합니다.

```text
Slime,30,5,6,10,1
Goblin,45,8,10,20,1
Bat,25,10,8,12,2
Orc,80,12,25,40,3
Troll,120,16,40,60,4
Dragon,300,30,200,500,5
Skeleton,60,11,18,30,3
```

항목 순서는 이름, HP, 공격력, 경험치, 골드, 처음 나오는 층입니다. `MonsterFactory`는 파일의 줄 수만큼 몬스터를 읽으므로 7종류가 되었고, 3층 후보에 `Skeleton`이 더해졌습니다. 다시 빌드하지 않아도 실행 파일만 다시 실행하면 바뀐 내용이 반영됩니다.

</details>

#### 3. 경험치 막대

`Player`에 멤버 함수 `void PrintExpBar() const`를 추가하세요. 열 칸짜리 막대로 다음 레벨까지의 경험치를 보여 줍니다. 채워진 칸은 `#`, 빈 칸은 `-`이고, 채워진 칸 수는 `경험치 × 10 / 필요 경험치`입니다. 다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include "Player.h"
using namespace std;

int main()
{
    Player arin("Arin");
    arin.PrintExpBar();
    arin.GainExp(6);
    arin.PrintExpBar();
    arin.GainExp(8);
    arin.PrintExpBar();
    arin.GainExp(4);
    arin.PrintExpBar();
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
경험치 [----------] 0/15
경험치 [####------] 6/15
경험치 [#########-] 14/15
레벨 업! Lv.2 최대 HP 140, 공격력 19
경험치 [#---------] 3/30
```

<details><summary>정답</summary>

`Player.h`의 `PrintStatus` 선언 아래에 선언을 추가합니다.

```cpp
    void PrintExpBar() const;
```

`Player.cpp`에 정의를 추가합니다.

```cpp
void Player::PrintExpBar() const
{
    const int Width = 10;
    int filled = m_exp * Width / GetExpToNext();

    cout << "경험치 [";
    for (int i = 0; i < Width; ++i)
    {
        if (i < filled)
        {
            cout << "#";
        }
        else
        {
            cout << "-";
        }
    }
    cout << "] " << m_exp << "/" << GetExpToNext() << endl;
}
```

경험치 14/15이면 `14 × 10 / 15`가 정수 나눗셈으로 9가 되어 아홉 칸이 채워집니다. 레벨이 오르면 경험치가 3/30으로 바뀌어 한 칸만 채워집니다. 멤버 변수를 바꾸지 않으므로 `const` 멤버 함수로 만듭니다.

</details>

#### 4. 레벨에 따른 여관비

여관비를 `20 + 레벨 × 10`골드로 바꾸세요. `Town`에 `int GetInnPrice() const`를 추가하고, `Inn`은 고정된 `InnPrice` 대신 이 함수가 돌려준 값을 씁니다. 다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include "ItemDatabase.h"
#include "Player.h"
#include "Town.h"
using namespace std;

int main()
{
    ItemDatabase items;
    Player arin("Arin");
    Town town(arin, items);

    arin.TakeDamage(50);
    town.Inn();

    arin.GainExp(45);
    arin.TakeDamage(50);
    town.Inn();
    town.Inn();
    town.ShowStatus();
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
30골드를 내고 푹 쉬었습니다. HP 120/120
레벨 업! Lv.2 최대 HP 140, 공격력 19
레벨 업! Lv.3 최대 HP 160, 공격력 23
50골드를 내고 푹 쉬었습니다. HP 160/160
골드가 부족합니다. 여관비는 50골드입니다.
Arin HP 160/160  Lv.3  공격력 23  경험치 0/45  골드 20
가방이 비어 있습니다.
```

<details><summary>정답</summary>

`Town.h`의 `public:` 부분에 선언을 추가합니다.

```cpp
    int GetInnPrice() const;
```

`Town.cpp`에서 `const int InnPrice = 30;` 줄을 지우고 `Inn`을 고친 뒤 `GetInnPrice`를 추가합니다.

```cpp
void Town::Inn()
{
    int price = GetInnPrice();
    try
    {
        m_player.SpendGold(price);
        m_player.Heal(m_player.GetMaxHp());
        cout << price << "골드를 내고 푹 쉬었습니다. HP " << m_player.GetHp()
             << "/" << m_player.GetMaxHp() << endl;
    }
    catch (const NotEnoughGold& e)
    {
        cout << e.what() << ". 여관비는 " << price << "골드입니다." << endl;
    }
}

int Town::GetInnPrice() const
{
    return 20 + m_player.GetLevel() * 10;
}
```

`Inn`은 처음에 여관비를 한 번 계산해 `price`에 담고, 골드를 낼 때와 메시지를 출력할 때 모두 이 값을 씁니다. Lv.1에서는 30골드, Lv.3에서는 50골드입니다. 골드 20으로 50골드를 낼 수 없어 마지막 여관은 거절되었습니다.

</details>

#### 5. 저장 확인

마을에서 5번 저장을 고르면 "저장할까요? (y/n) > "를 묻고, `y`나 `Y`일 때만 저장하세요. `n`이나 `N`이면 "저장하지 않았습니다."를 출력하고, 다른 입력이면 다시 묻습니다. 입력 도우미에 `bool ReadYesNo(const string& prompt)`를 추가해서 씁니다. 세이브 파일이 없는 상태에서 21-12의 `main.cpp`로 실행합니다.

**입력 예**

```text
1
Arin
5
n
5
yes
y
0
0
```

**출력 예**

```text
===== 던전 RPG =====
1.새 게임 0.종료 > 1
이름 > Arin
Arin의 모험이 시작됩니다.
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 5
저장할까요? (y/n) > n
저장하지 않았습니다.
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 5
저장할까요? (y/n) > yes
y 또는 n을 입력하세요.
저장할까요? (y/n) > y
저장했습니다.
===== 마을 =====
1.던전 2.상점 3.여관 4.상태 5.저장 0.타이틀로 > 0
===== 던전 RPG =====
1.새 게임 2.이어하기 0.종료 > 0
게임을 종료합니다.
```

<details><summary>정답</summary>

`Input.h`의 끝에 선언을 추가합니다.

```cpp
bool ReadYesNo(const std::string& prompt);
```

`Input.cpp`의 끝에 정의를 추가합니다.

```cpp
bool ReadYesNo(const string& prompt)
{
    while (true)
    {
        string line = ReadLine(prompt);
        if (line == "y" || line == "Y")
        {
            return true;
        }
        if (line == "n" || line == "N")
        {
            return false;
        }
        cout << "y 또는 n을 입력하세요." << endl;
    }
}
```

`Game.cpp`의 `RunTown`에서 `case 5:`를 고칩니다.

```cpp
    case 5:
        if (ReadYesNo("저장할까요? (y/n) > "))
        {
            m_save.Save(*m_player);
            cout << "저장했습니다." << endl;
        }
        else
        {
            cout << "저장하지 않았습니다." << endl;
        }
        break;
```

`ReadYesNo`는 `ReadInt`와 같은 모양입니다. 한 줄을 읽고, 받을 수 있는 값이면 돌려주고, 아니면 안내를 출력하고 다시 묻습니다. 같은 파일 안의 `static` 함수 `ReadLine`을 그대로 쓸 수 있으므로 `Input.cpp`에 두었습니다. `yes`는 `y`가 아니므로 다시 물었습니다.

</details>

### 보통

#### 6. 처치 기록과 퀘스트

`Player`가 몬스터 이름별 처치 수를 `map<string, int>`로 기억하게 하세요. `AddKill(이름)`, `GetKills(이름)`, 처치 기록을 이름순으로 출력하는 `PrintKills()`를 추가합니다. 전투에서 이기면 처치 수를 1 늘리고, `Slime` 처치 수가 정확히 5가 되는 순간 "퀘스트 완료!" 메시지와 함께 100골드를 줍니다. 마을의 상태 보기에서도 처치 기록이 나오게 합니다. 다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include "Battle.h"
#include "ItemDatabase.h"
#include "Random.h"
using namespace std;

int main()
{
    Random rng(42);
    ItemDatabase items;
    Player arin("Arin");

    for (int i = 0; i < 6; ++i)
    {
        Monster slime("Slime", 10, 5, 6, 10);
        Battle battle(arin, slime, items, rng);
        battle.Run();
    }
    Monster goblin("Goblin", 10, 8, 10, 20);
    Battle battle(arin, goblin, items, rng);
    battle.Run();

    arin.PrintKills();
    arin.PrintStatus();
    return 0;
}
```

**입력 예**

```text
1
1
1
1
1
1
1
```

**출력 예**

```text
Slime이(가) 나타났습니다!
[Arin HP 120/120] vs [Slime HP 10/10]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 14 피해
Slime 처치! 경험치 6, 골드 10 획득
Slime이(가) 나타났습니다!
[Arin HP 120/120] vs [Slime HP 10/10]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 17 피해
Slime 처치! 경험치 6, 골드 10 획득
Slime이(가) 나타났습니다!
[Arin HP 120/120] vs [Slime HP 10/10]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 16 피해
Slime 처치! 경험치 6, 골드 10 획득
레벨 업! Lv.2 최대 HP 140, 공격력 19
Slime이(가) 나타났습니다!
[Arin HP 140/140] vs [Slime HP 10/10]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 19 피해
Slime 처치! 경험치 6, 골드 10 획득
Slime이(가) 나타났습니다!
[Arin HP 140/140] vs [Slime HP 10/10]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 16 피해
Slime 처치! 경험치 6, 골드 10 획득
퀘스트 완료! Slime 5마리 처치. 보상 100골드
Slime이(가) 나타났습니다!
[Arin HP 140/140] vs [Slime HP 10/10]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! 치명타! Slime에게 32 피해
Slime 처치! 경험치 6, 골드 10 획득
Goblin이(가) 나타났습니다!
[Arin HP 140/140] vs [Goblin HP 10/10]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Goblin에게 15 피해
Goblin 처치! 경험치 10, 골드 20 획득
레벨 업! Lv.3 최대 HP 160, 공격력 23
처치 기록: Goblin 1 Slime 6
Arin HP 160/160  Lv.3  공격력 23  경험치 1/45  골드 280
```

<details><summary>정답</summary>

`Player.h`입니다. `#include <map>`, 함수 선언 세 줄, `m_kills`를 추가했습니다.

```cpp
// Player.h
#pragma once
#include <map>
#include <string>
#include "Character.h"
#include "Inventory.h"

class Player : public Character
{
public:
    Player(const std::string& name);
    Player(const std::string& name, int level, int exp, int gold, int hp);

    int GetLevel() const;
    int GetExp() const;
    int GetExpToNext() const;
    int GetGold() const;
    const Inventory& GetInventory() const;

    void GainExp(int amount);
    void AddGold(int amount);
    void SpendGold(int amount);
    void AddItem(const std::string& name, int count = 1);
    void RemoveItem(const std::string& name, int count = 1);
    void PrintStatus() const override;
    void AddKill(const std::string& monsterName);
    int GetKills(const std::string& monsterName) const;
    void PrintKills() const;

    static int MaxHpAt(int level);
    static int AttackAt(int level);

private:
    int m_level;
    int m_exp;
    int m_gold;
    Inventory m_inventory;
    std::map<std::string, int> m_kills;
};
```

`Player.cpp`에 세 함수를 추가합니다.

```cpp
void Player::AddKill(const string& monsterName)
{
    ++m_kills[monsterName];
}

int Player::GetKills(const string& monsterName) const
{
    if (auto it = m_kills.find(monsterName); it != m_kills.end())
    {
        return it->second;
    }
    return 0;
}

void Player::PrintKills() const
{
    cout << "처치 기록:";
    for (const auto& [name, count] : m_kills)
    {
        cout << " " << name << " " << count;
    }
    cout << endl;
}
```

`Battle.cpp`의 상수 아래에 퀘스트 상수를 추가하고 `GiveReward`를 고칩니다.

```cpp
const int QuestGoal = 5;
const int QuestReward = 100;

void Battle::GiveReward()
{
    cout << m_monster.GetName() << " 처치! 경험치 " << m_monster.GetExp()
         << ", 골드 " << m_monster.GetGold() << " 획득" << endl;
    m_player.AddGold(m_monster.GetGold());
    m_player.GainExp(m_monster.GetExp());

    m_player.AddKill(m_monster.GetName());
    if (m_monster.GetName() == "Slime" && m_player.GetKills("Slime") == QuestGoal)
    {
        cout << "퀘스트 완료! Slime " << QuestGoal << "마리 처치. 보상 "
             << QuestReward << "골드" << endl;
        m_player.AddGold(QuestReward);
    }
}
```

`Town.cpp`의 `ShowStatus`에 한 줄을 더합니다.

```cpp
void Town::ShowStatus() const
{
    m_player.PrintStatus();
    m_player.GetInventory().Print();
    m_player.PrintKills();
}
```

- `++m_kills[monsterName];`은 처음 보는 이름이면 0인 원소를 만든 뒤 1을 더합니다. `GetKills`는 `const` 함수이므로 `[]` 대신 `find`를 씁니다.
- 퀘스트 조건을 `>= 5`가 아니라 `== 5`로 써서 여섯 번째 처치 때 보상을 또 주지 않습니다.
- `map`이므로 처치 기록이 이름순으로 출력됩니다. 최종 골드 280은 처치 골드 80, 퀘스트 보상 100, 처음 골드 100의 합입니다.

</details>

#### 7. 가중치 드롭 테이블

던전에서 이긴 뒤 `Potion`만 20% 확률로 떨어뜨리던 것을, 표에 적은 가중치에 따라 고르도록 바꾸세요. 가중치는 없음 60, `Potion` 25, `HiPotion` 10, `Elixir` 5입니다. `Random`에 가중치 목록을 받아 뽑힌 위치를 돌려주는 `int Pick(const vector<int>& weights)`를 추가하고 `Dungeon`에서 씁니다. 다음 `main.cpp`로 `Pick`을 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include <string>
#include <vector>
#include "Random.h"
using namespace std;

int main()
{
    Random rng(42);
    vector<string> names = { "없음", "Potion", "HiPotion", "Elixir" };
    vector<int> weights = { 60, 25, 10, 5 };
    vector<int> counts(names.size(), 0);

    for (int i = 0; i < 1000; ++i)
    {
        ++counts[rng.Pick(weights)];
    }
    for (size_t i = 0; i < names.size(); ++i)
    {
        cout << names[i] << ": " << counts[i] << "번 (가중치 " << weights[i] << ")" << endl;
    }
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
없음: 601번 (가중치 60)
Potion: 239번 (가중치 25)
HiPotion: 99번 (가중치 10)
Elixir: 61번 (가중치 5)
```

<details><summary>정답</summary>

`Random.h`입니다. `#include <vector>`와 `Pick` 선언을 추가했습니다.

```cpp
// Random.h
#pragma once
#include <random>
#include <vector>

class Random
{
public:
    Random(unsigned int seed);

    int Range(int lo, int hi);
    bool Chance(int percent);
    int Pick(const std::vector<int>& weights);

private:
    std::mt19937 m_gen;
};
```

`Random.cpp`에 `#include <numeric>`을 추가하고 `Pick`을 정의합니다.

```cpp
int Random::Pick(const vector<int>& weights)
{
    int total = accumulate(weights.begin(), weights.end(), 0);
    int roll = Range(1, total);
    for (size_t i = 0; i < weights.size(); ++i)
    {
        if (roll <= weights[i])
        {
            return static_cast<int>(i);
        }
        roll -= weights[i];
    }
    return static_cast<int>(weights.size()) - 1;
}
```

`Dungeon.cpp`에 `#include <string>`, `<utility>`, `<vector>`를 추가하고, `DropChance` 상수를 드롭 표와 `PickDrop` 함수로 바꿉니다.

```cpp
const vector<pair<string, int>> DropTable =
{
    { "", 60 },
    { "Potion", 25 },
    { "HiPotion", 10 },
    { "Elixir", 5 },
};

static string PickDrop(Random& rng)
{
    vector<int> weights;
    for (const auto& [name, weight] : DropTable)
    {
        weights.push_back(weight);
    }
    return DropTable[rng.Pick(weights)].first;
}
```

`Step`에서 전투에 이긴 뒤의 코드를 고칩니다.

```cpp
        if (result == BattleResult::Win)
        {
            string drop = PickDrop(m_rng);
            if (!drop.empty())
            {
                m_player.AddItem(drop);
                m_events.push(monster->GetName() + "이(가) 떨어뜨린 " + drop + " 1개를 주웠습니다");
            }
        }
```

- `Pick`은 가중치의 합 안에서 수 하나를 뽑고, 가중치를 차례로 빼 가며 그 수가 들어가는 칸을 찾습니다. 합이 100이면 1 \~ 60은 0번, 61 \~ 85는 1번, 86 \~ 95는 2번, 96 \~ 100은 3번입니다.
- 1000번 뽑은 결과가 가중치에 거의 비례합니다.
- "없음"을 빈 문자열로 표에 넣어, 아무것도 떨어뜨리지 않는 경우도 같은 방법으로 뽑습니다. 확률을 바꾸고 싶으면 표의 숫자만 고칩니다.

</details>

#### 8. 무기 장착

`WoodSword`(100골드, 공격력 +4)와 `Sword`(300골드, 공격력 +10)를 아이템으로 추가하세요. 쓰면 그 무기를 장착하고, 이미 무기가 있으면 새 무기로 바뀝니다. 장착한 무기의 보너스는 전투의 피해 계산에 들어가야 합니다. `Character::GetAttack`을 가상 함수로 바꾸고 `Player`가 재정의하는 방법으로 만듭니다. 상태 보기에는 무기를 한 줄 더 보여 줍니다. 무기는 저장하지 않아도 됩니다. 다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include "ItemDatabase.h"
#include "Player.h"
using namespace std;

int main()
{
    ItemDatabase items;
    Player arin("Arin");
    Character& c = arin;

    cout << "장착 전 공격력: " << c.GetAttack() << endl;
    items.Get("WoodSword").use(arin);
    items.Get("Sword").use(arin);
    cout << "Character&로 본 공격력: " << c.GetAttack() << endl;

    arin.GainExp(15);
    arin.PrintStatus();
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
장착 전 공격력: 15
WoodSword을(를) 장착했습니다. 공격력 19
Sword을(를) 장착했습니다. 공격력 25
Character&로 본 공격력: 25
레벨 업! Lv.2 최대 HP 140, 공격력 29
Arin HP 140/140  Lv.2  공격력 29  경험치 0/30  골드 100
무기: Sword, 공격력 +10
```

<details><summary>정답</summary>

`Character.h`에서 `GetAttack` 선언 앞에 `virtual`을 붙입니다.

```cpp
    virtual int GetAttack() const;
```

`Player.h`입니다. `GetAttack`, `Equip` 선언과 `m_weapon`, `m_weaponBonus`를 추가했습니다.

```cpp
// Player.h
#pragma once
#include <string>
#include "Character.h"
#include "Inventory.h"

class Player : public Character
{
public:
    Player(const std::string& name);
    Player(const std::string& name, int level, int exp, int gold, int hp);

    int GetLevel() const;
    int GetExp() const;
    int GetExpToNext() const;
    int GetGold() const;
    int GetAttack() const override;
    const Inventory& GetInventory() const;

    void GainExp(int amount);
    void AddGold(int amount);
    void SpendGold(int amount);
    void AddItem(const std::string& name, int count = 1);
    void RemoveItem(const std::string& name, int count = 1);
    void Equip(const std::string& weapon, int bonus);
    void PrintStatus() const override;

    static int MaxHpAt(int level);
    static int AttackAt(int level);

private:
    int m_level;
    int m_exp;
    int m_gold;
    Inventory m_inventory;
    std::string m_weapon;
    int m_weaponBonus = 0;
};
```

`Player.cpp`에서 `GainExp`와 `PrintStatus`를 고치고 두 함수를 추가합니다.

```cpp
void Player::GainExp(int amount)
{
    m_exp += amount;
    while (m_exp >= GetExpToNext())
    {
        m_exp -= GetExpToNext();
        ++m_level;
        Grow(MaxHpAt(m_level) - GetMaxHp(), AttackAt(m_level) - Character::GetAttack());
        SetHp(GetMaxHp());
        cout << "레벨 업! Lv." << m_level << " 최대 HP " << GetMaxHp()
             << ", 공격력 " << GetAttack() << endl;
    }
}

void Player::PrintStatus() const
{
    cout << GetName() << " HP " << GetHp() << "/" << GetMaxHp()
         << "  Lv." << m_level << "  공격력 " << GetAttack()
         << "  경험치 " << m_exp << "/" << GetExpToNext()
         << "  골드 " << m_gold << endl;
    if (!m_weapon.empty())
    {
        cout << "무기: " << m_weapon << ", 공격력 +" << m_weaponBonus << endl;
    }
}

int Player::GetAttack() const
{
    return Character::GetAttack() + m_weaponBonus;
}

void Player::Equip(const string& weapon, int bonus)
{
    m_weapon = weapon;
    m_weaponBonus = bonus;
    cout << weapon << "을(를) 장착했습니다. 공격력 " << GetAttack() << endl;
}
```

`ItemDatabase.cpp`의 생성자에 두 줄을 더합니다.

```cpp
    Add({ "WoodSword", 100, "공격력 +4 무기를 장착한다",
          [](Player& player) { player.Equip("WoodSword", 4); } });
    Add({ "Sword", 300, "공격력 +10 무기를 장착한다",
          [](Player& player) { player.Equip("Sword", 10); } });
```

- `Battle::Hit`은 `Character&`로 `GetAttack()`을 부릅니다. 가상 함수가 되었으므로 `Player`이면 무기 보너스가 더해진 값이 나옵니다. `Battle`은 고치지 않았습니다.
- `GainExp`는 레벨에 따른 기본 공격력과 지금 기본 공격력의 차이만큼 키웁니다. 여기서 `GetAttack()`을 그대로 부르면 무기 보너스까지 더한 값이 빠져 공격력이 덜 오릅니다. 그래서 `Character::GetAttack()`으로 기반 클래스의 것을 부릅니다(14-5).
- `Character&`로 본 공격력도 25입니다. 기반 클래스 참조로 불러도 `Player`의 것이 불렸습니다.

</details>

### 어려움

#### 9. 스킬과 MP

플레이어에게 MP를 주고 전투에서 스킬을 쓰게 하세요.

- 최대 MP는 `20 + (레벨 - 1) × 5`입니다. 처음과 레벨 업할 때 MP가 모두 찹니다.
- 스킬 정보는 `SkillDatabase` 클래스의 `map`에 둡니다. 스킬마다 이름, MP 비용, 배우는 레벨, `function<void(Player&, Monster&)>` 효과가 있습니다.
- 스킬은 `Slash`(MP 5, Lv.1, 공격력 2배 피해), `Heal`(MP 8, Lv.2, HP 40 회복), `Fireball`(MP 15, Lv.3, 40 고정 피해) 세 가지입니다.
- 전투 메뉴에 "4.스킬"을 추가합니다. 지금 레벨에서 쓸 수 있는 스킬만 배우는 레벨 순서로 보여 주고, MP가 모자라거나 0으로 취소하면 턴을 쓰지 않습니다.
- 전투 화면의 플레이어 칸에 MP를 함께 보여 줍니다.

다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include "Battle.h"
#include "ItemDatabase.h"
#include "Random.h"
using namespace std;

int main()
{
    Random rng(42);
    ItemDatabase items;
    Player arin("Arin");
    arin.GainExp(45);

    Monster troll("Troll", 120, 16, 40, 60);
    Battle battle(arin, troll, items, rng);
    battle.Run();
    arin.PrintStatus();
    return 0;
}
```

**입력 예**

```text
4
1
4
3
4
3
1
1
```

**출력 예**

```text
레벨 업! Lv.2 최대 HP 140, 공격력 19
레벨 업! Lv.3 최대 HP 160, 공격력 23
Troll이(가) 나타났습니다!
[Arin HP 160/160 MP 30/30] vs [Troll HP 120/120]
1.공격 2.아이템 3.도망 4.스킬 > 4
1.Slash MP 5  2.Heal MP 8  3.Fireball MP 15  0.취소
사용할 스킬 > 1
Arin의 베기! Troll에게 46 피해
Troll의 공격! Arin에게 15 피해
[Arin HP 145/160 MP 25/30] vs [Troll HP 74/120]
1.공격 2.아이템 3.도망 4.스킬 > 4
1.Slash MP 5  2.Heal MP 8  3.Fireball MP 15  0.취소
사용할 스킬 > 3
Arin의 화염구! Troll에게 40 피해
Troll의 공격! Arin에게 18 피해
[Arin HP 127/160 MP 10/30] vs [Troll HP 34/120]
1.공격 2.아이템 3.도망 4.스킬 > 4
1.Slash MP 5  2.Heal MP 8  3.Fireball MP 15  0.취소
사용할 스킬 > 3
MP가 부족합니다.
[Arin HP 127/160 MP 10/30] vs [Troll HP 34/120]
1.공격 2.아이템 3.도망 4.스킬 > 1
Arin의 공격! Troll에게 25 피해
Troll의 공격! Arin에게 16 피해
[Arin HP 111/160 MP 10/30] vs [Troll HP 9/120]
1.공격 2.아이템 3.도망 4.스킬 > 1
Arin의 공격! Troll에게 19 피해
Troll 처치! 경험치 40, 골드 60 획득
Arin HP 111/160  Lv.3  공격력 23  경험치 40/45  골드 160
```

<details><summary>정답</summary>

```cpp
// SkillDatabase.h
#pragma once
#include <functional>
#include <map>
#include <string>
#include <vector>
#include "Monster.h"
#include "Player.h"

struct SkillInfo
{
    std::string name;
    int mpCost;
    int unlockLevel;
    std::function<void(Player&, Monster&)> effect;
};

class SkillDatabase
{
public:
    SkillDatabase();

    std::vector<const SkillInfo*> GetUnlocked(int level) const;

private:
    void Add(const SkillInfo& info);

    std::map<std::string, SkillInfo> m_skills;
};
```

```cpp
// SkillDatabase.cpp
#include <algorithm>
#include <iostream>
#include "SkillDatabase.h"
using namespace std;

SkillDatabase::SkillDatabase()
{
    Add({ "Slash", 5, 1, [](Player& self, Monster& target)
    {
        int damage = self.GetAttack() * 2;
        target.TakeDamage(damage);
        cout << self.GetName() << "의 베기! " << target.GetName() << "에게 " << damage << " 피해" << endl;
    } });
    Add({ "Heal", 8, 2, [](Player& self, Monster& target)
    {
        int healed = self.Heal(40);
        cout << self.GetName() << "의 치유! HP " << healed << " 회복" << endl;
    } });
    Add({ "Fireball", 15, 3, [](Player& self, Monster& target)
    {
        target.TakeDamage(40);
        cout << self.GetName() << "의 화염구! " << target.GetName() << "에게 40 피해" << endl;
    } });
}

vector<const SkillInfo*> SkillDatabase::GetUnlocked(int level) const
{
    vector<const SkillInfo*> result;
    for (const auto& [name, info] : m_skills)
    {
        if (info.unlockLevel <= level)
        {
            result.push_back(&info);
        }
    }
    sort(result.begin(), result.end(), [](const SkillInfo* a, const SkillInfo* b)
    {
        return a->unlockLevel < b->unlockLevel;
    });
    return result;
}

void SkillDatabase::Add(const SkillInfo& info)
{
    m_skills[info.name] = info;
}
```

`Player.h`입니다. MP 관련 선언 다섯 줄과 `m_mp`를 추가했습니다.

```cpp
// Player.h
#pragma once
#include <string>
#include "Character.h"
#include "Inventory.h"

class Player : public Character
{
public:
    Player(const std::string& name);
    Player(const std::string& name, int level, int exp, int gold, int hp);

    int GetLevel() const;
    int GetExp() const;
    int GetExpToNext() const;
    int GetGold() const;
    int GetMp() const;
    int GetMaxMp() const;
    const Inventory& GetInventory() const;

    void GainExp(int amount);
    void AddGold(int amount);
    void SpendGold(int amount);
    void UseMp(int amount);
    void AddItem(const std::string& name, int count = 1);
    void RemoveItem(const std::string& name, int count = 1);
    void PrintStatus() const override;

    static int MaxHpAt(int level);
    static int AttackAt(int level);
    static int MaxMpAt(int level);

private:
    int m_level;
    int m_exp;
    int m_gold;
    int m_mp;
    Inventory m_inventory;
};
```

`Player.cpp`에 `#include <stdexcept>`를 추가하고, 두 생성자와 `GainExp`를 고치고, 네 함수를 추가합니다.

```cpp
Player::Player(const string& name)
    : Character(name, MaxHpAt(1), AttackAt(1)), m_level(1), m_exp(0), m_gold(StartGold), m_mp(MaxMpAt(1))
{
}

Player::Player(const string& name, int level, int exp, int gold, int hp)
    : Character(name, MaxHpAt(level), AttackAt(level)), m_level(level), m_exp(exp), m_gold(gold), m_mp(MaxMpAt(level))
{
    SetHp(hp);
}

void Player::GainExp(int amount)
{
    m_exp += amount;
    while (m_exp >= GetExpToNext())
    {
        m_exp -= GetExpToNext();
        ++m_level;
        Grow(MaxHpAt(m_level) - GetMaxHp(), AttackAt(m_level) - GetAttack());
        SetHp(GetMaxHp());
        m_mp = MaxMpAt(m_level);
        cout << "레벨 업! Lv." << m_level << " 최대 HP " << GetMaxHp()
             << ", 공격력 " << GetAttack() << endl;
    }
}

int Player::GetMp() const
{
    return m_mp;
}

int Player::GetMaxMp() const
{
    return MaxMpAt(m_level);
}

void Player::UseMp(int amount)
{
    if (amount > m_mp)
    {
        throw runtime_error("MP가 부족합니다");
    }
    m_mp -= amount;
}

int Player::MaxMpAt(int level)
{
    return 20 + (level - 1) * 5;
}
```

`Battle.h`입니다. `#include "SkillDatabase.h"`, `UseSkill` 선언, `m_skills`를 추가했습니다.

```cpp
// Battle.h
#pragma once
#include "ItemDatabase.h"
#include "Monster.h"
#include "Player.h"
#include "Random.h"
#include "SkillDatabase.h"

enum class BattleResult { Win, Lose, Escaped };

class Battle
{
public:
    Battle(Player& player, Monster& monster, const ItemDatabase& items, Random& rng);

    BattleResult Run();

private:
    void PrintField() const;
    void Hit(Character& attacker, Character& target);
    bool UseItem();
    bool UseSkill();
    void MonsterTurn();
    void GiveReward();

    Player& m_player;
    Monster& m_monster;
    const ItemDatabase& m_items;
    Random& m_rng;
    SkillDatabase m_skills;
};
```

`Battle.cpp`에서 `Run`과 `PrintField`를 고치고 `UseSkill`을 추가합니다.

```cpp
BattleResult Battle::Run()
{
    cout << m_monster.GetName() << "이(가) 나타났습니다!" << endl;
    while (true)
    {
        PrintField();
        int choice = ReadInt("1.공격 2.아이템 3.도망 4.스킬 > ", 1, 4);
        if (choice == 1)
        {
            Hit(m_player, m_monster);
        }
        else if (choice == 2)
        {
            if (!UseItem())
            {
                continue;
            }
        }
        else if (choice == 3)
        {
            if (m_rng.Chance(EscapeChance))
            {
                cout << "무사히 도망쳤습니다." << endl;
                return BattleResult::Escaped;
            }
            cout << "도망치지 못했습니다!" << endl;
        }
        else
        {
            if (!UseSkill())
            {
                continue;
            }
        }

        if (!m_monster.IsAlive())
        {
            GiveReward();
            return BattleResult::Win;
        }

        MonsterTurn();
        if (!m_player.IsAlive())
        {
            cout << m_player.GetName() << "이(가) 쓰러졌습니다..." << endl;
            return BattleResult::Lose;
        }
    }
}

void Battle::PrintField() const
{
    cout << "[" << m_player.GetName() << " HP " << m_player.GetHp() << "/" << m_player.GetMaxHp()
         << " MP " << m_player.GetMp() << "/" << m_player.GetMaxMp()
         << "] vs [" << m_monster.GetName() << " HP " << m_monster.GetHp() << "/" << m_monster.GetMaxHp()
         << "]" << endl;
}

bool Battle::UseSkill()
{
    vector<const SkillInfo*> skills = m_skills.GetUnlocked(m_player.GetLevel());
    for (size_t i = 0; i < skills.size(); ++i)
    {
        cout << i + 1 << "." << skills[i]->name << " MP " << skills[i]->mpCost << "  ";
    }
    cout << "0.취소" << endl;

    int choice = ReadInt("사용할 스킬 > ", 0, static_cast<int>(skills.size()));
    if (choice == 0)
    {
        return false;
    }

    const SkillInfo& skill = *skills[choice - 1];
    if (m_player.GetMp() < skill.mpCost)
    {
        cout << "MP가 부족합니다." << endl;
        return false;
    }
    m_player.UseMp(skill.mpCost);
    skill.effect(m_player, m_monster);
    return true;
}
```

- 스킬 효과는 아이템과 같은 방법으로 람다에 담았습니다. `Battle`은 어떤 스킬인지 따지지 않고 `skill.effect(m_player, m_monster)`만 부릅니다.
- `GetUnlocked`는 배운 스킬을 가리키는 포인터를 모은 뒤 배우는 레벨 순서로 정렬합니다. `map`은 이름순이므로 따로 정렬해야 `Slash`, `Heal`, `Fireball` 순서가 됩니다.
- `UseSkill`은 MP가 모자라면 `false`를 돌려주어 아이템 취소와 같이 턴을 쓰지 않습니다. 모자란 것을 먼저 확인했으므로 `UseMp`의 예외는 실수로 MP 확인을 빠뜨렸을 때만 납니다.
- `Battle`이 `SkillDatabase`를 멤버로 가지므로 `Dungeon`과 `Game`은 고치지 않았습니다.

</details>

#### 10. 격자 던전

걸음마다 무작위로 일이 일어나는 던전 대신, 파일에서 읽은 2차원 지도를 걸어 다니는 `GridDungeon` 클래스를 만드세요.

- 지도 파일의 글자는 `#` 벽, `.` 길, `P` 시작 위치, `M` 몬스터, `S` 계단입니다. 모든 줄의 길이가 같아야 하고 `P`가 하나 있어야 합니다. 어긋나면 `DataFileError`를 던집니다.
- `LoadMap(파일 이름, 층)`으로 지도를 읽고, `Explore()`로 탐험합니다. 1 위, 2 아래, 3 왼쪽, 4 오른쪽으로 한 칸 움직이고, 0이면 마을로 돌아갑니다.
- 벽이나 지도 밖으로는 움직일 수 없습니다. `M` 칸으로 들어가면 그 층의 몬스터와 싸웁니다. 이기면 그 칸이 길이 되고, 도망치면 제자리에 남습니다. `S`에 닿으면 탐험이 끝납니다.
- 지도는 플레이어를 `@`로 그리고, 플레이어에서 가로세로 두 칸 안쪽만 보여 줍니다. 그 밖은 `?`로 그립니다.
- 결과는 `enum class GridResult { Cleared, BackToTown, Died }`로 돌려줍니다.

지도 파일 `map1.txt`와 셋째 줄이 한 글자 짧은 `bad_map.txt`입니다.

```text
########
#P.M..S#
#.##.#.#
#...M..#
########
```

```text
########
#P.M..S#
#.##.#.
########
```

다음 `main.cpp`로 확인합니다.

```cpp
// main.cpp
#include <iostream>
#include "GameErrors.h"
#include "GridDungeon.h"
using namespace std;

int main()
{
    Random rng(42);
    ItemDatabase items;
    MonsterFactory factory;
    factory.LoadFromFile("monsters.txt");
    Player arin("Arin");

    GridDungeon dungeon(arin, items, factory, rng);
    try
    {
        dungeon.LoadMap("bad_map.txt", 1);
    }
    catch (const DataFileError& e)
    {
        cout << "오류: " << e.what() << endl;
    }

    dungeon.LoadMap("map1.txt", 1);
    if (dungeon.Explore() == GridResult::Cleared)
    {
        cout << "결과: 탐험 완료" << endl;
    }
    arin.PrintStatus();
    return 0;
}
```

**입력 예**

```text
1
4
4
1
1
4
4
4
```

**출력 예**

```text
오류: bad_map.txt 3번째 줄: 줄의 길이가 첫 줄과 다릅니다
####????
#@.M????
#.##????
#...????
????????
1.위 2.아래 3.왼쪽 4.오른쪽 0.마을로 > 1
막혀 있습니다.
####????
#@.M????
#.##????
#...????
????????
1.위 2.아래 3.왼쪽 4.오른쪽 0.마을로 > 4
#####???
#.@M.???
#.##.???
#...M???
????????
1.위 2.아래 3.왼쪽 4.오른쪽 0.마을로 > 4
Slime이(가) 나타났습니다!
[Arin HP 120/120] vs [Slime HP 30/30]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 16 피해
Slime의 공격! Arin에게 4 피해
[Arin HP 116/120] vs [Slime HP 14/30]
1.공격 2.아이템 3.도망 > 1
Arin의 공격! Slime에게 16 피해
Slime 처치! 경험치 6, 골드 10 획득
?#####??
?..@..??
?.##.#??
?...M.??
????????
1.위 2.아래 3.왼쪽 4.오른쪽 0.마을로 > 4
??#####?
??..@.S?
??##.#.?
??..M..?
????????
1.위 2.아래 3.왼쪽 4.오른쪽 0.마을로 > 4
???#####
???..@S#
???#.#.#
???.M..#
????????
1.위 2.아래 3.왼쪽 4.오른쪽 0.마을로 > 4
계단에 도착했습니다. 1층 탐험 완료!
결과: 탐험 완료
Arin HP 116/120  Lv.1  공격력 15  경험치 6/15  골드 110
```

<details><summary>정답</summary>

```cpp
// GridDungeon.h
#pragma once
#include <string>
#include <vector>
#include "ItemDatabase.h"
#include "MonsterFactory.h"
#include "Player.h"
#include "Random.h"

enum class GridResult { Cleared, BackToTown, Died };

class GridDungeon
{
public:
    GridDungeon(Player& player, const ItemDatabase& items, const MonsterFactory& monsters, Random& rng);

    void LoadMap(const std::string& path, int floor);
    GridResult Explore();

private:
    void Draw() const;

    Player& m_player;
    const ItemDatabase& m_items;
    const MonsterFactory& m_monsters;
    Random& m_rng;
    std::vector<std::string> m_map;
    int m_floor = 1;
    int m_x = 0;
    int m_y = 0;
};
```

```cpp
// GridDungeon.cpp
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <memory>
#include "Battle.h"
#include "GameErrors.h"
#include "GridDungeon.h"
#include "Input.h"
using namespace std;

const int SightRange = 2;

GridDungeon::GridDungeon(Player& player, const ItemDatabase& items, const MonsterFactory& monsters, Random& rng)
    : m_player(player), m_items(items), m_monsters(monsters), m_rng(rng)
{
}

void GridDungeon::LoadMap(const string& path, int floor)
{
    ifstream fin(path);
    if (!fin)
    {
        throw DataFileError(path, "파일을 열 수 없습니다");
    }

    vector<string> rows;
    int startX = -1;
    int startY = -1;
    string line;
    while (getline(fin, line))
    {
        int lineNo = static_cast<int>(rows.size()) + 1;
        if (!rows.empty() && line.size() != rows[0].size())
        {
            throw DataFileError(path, lineNo, "줄의 길이가 첫 줄과 다릅니다");
        }
        for (size_t x = 0; x < line.size(); ++x)
        {
            if (string("#.PMS").find(line[x]) == string::npos)
            {
                throw DataFileError(path, lineNo, string("알 수 없는 칸입니다: ") + line[x]);
            }
            if (line[x] == 'P')
            {
                startX = static_cast<int>(x);
                startY = lineNo - 1;
                line[x] = '.';
            }
        }
        rows.push_back(line);
    }

    if (startX < 0)
    {
        throw DataFileError(path, "시작 위치 P가 없습니다");
    }
    m_map = rows;
    m_floor = floor;
    m_x = startX;
    m_y = startY;
}

GridResult GridDungeon::Explore()
{
    const int dx[] = { 0, 0, 0, -1, 1 };
    const int dy[] = { 0, -1, 1, 0, 0 };
    int height = static_cast<int>(m_map.size());
    int width = static_cast<int>(m_map[0].size());

    while (true)
    {
        Draw();
        int choice = ReadInt("1.위 2.아래 3.왼쪽 4.오른쪽 0.마을로 > ", 0, 4);
        if (choice == 0)
        {
            return GridResult::BackToTown;
        }

        int nx = m_x + dx[choice];
        int ny = m_y + dy[choice];
        if (nx < 0 || nx >= width || ny < 0 || ny >= height || m_map[ny][nx] == '#')
        {
            cout << "막혀 있습니다." << endl;
            continue;
        }

        if (m_map[ny][nx] == 'M')
        {
            unique_ptr<Monster> monster = m_monsters.Create(m_floor, m_rng);
            Battle battle(m_player, *monster, m_items, m_rng);
            BattleResult result = battle.Run();
            if (result == BattleResult::Lose)
            {
                return GridResult::Died;
            }
            if (result == BattleResult::Escaped)
            {
                continue;
            }
            m_map[ny][nx] = '.';
        }

        m_x = nx;
        m_y = ny;
        if (m_map[m_y][m_x] == 'S')
        {
            cout << "계단에 도착했습니다. " << m_floor << "층 탐험 완료!" << endl;
            return GridResult::Cleared;
        }
    }
}

void GridDungeon::Draw() const
{
    for (int y = 0; y < static_cast<int>(m_map.size()); ++y)
    {
        for (int x = 0; x < static_cast<int>(m_map[y].size()); ++x)
        {
            if (x == m_x && y == m_y)
            {
                cout << '@';
            }
            else if (abs(x - m_x) <= SightRange && abs(y - m_y) <= SightRange)
            {
                cout << m_map[y][x];
            }
            else
            {
                cout << '?';
            }
        }
        cout << endl;
    }
}
```

- 지도는 `vector<string>`에 한 줄씩 담습니다. `m_map[y][x]`가 `y`번째 줄의 `x`번째 글자이므로 C Chapter 16의 2차원 배열 지도와 같은 방법으로 씁니다.
- `LoadMap`은 21-7처럼 지역 변수 `rows`에 먼저 읽고, 검사를 모두 통과한 뒤에 멤버에 넣습니다. `P`의 위치는 기억한 뒤 길로 바꿔 둡니다.
- 방향은 `dx`, `dy` 배열로 처리합니다. 메뉴 번호를 그대로 배열 위치로 써서 `if`를 네 번 쓰지 않습니다. 0번 칸은 쓰지 않습니다.
- 몬스터 칸에서는 `MonsterFactory`와 `Battle`을 그대로 씁니다. 전투는 21-8에서 만든 것과 똑같고, `GridDungeon`은 결과에 따라 칸을 바꿀지만 정합니다.
- 시야는 `abs(x - m_x) <= 2`와 `abs(y - m_y) <= 2`를 모두 만족하는 칸입니다. 처음에는 `S`가 보이지 않다가, 오른쪽으로 갈수록 보이는 범위가 함께 움직였습니다.
- `Game`에서 쓰려면 `RunDungeon`의 `Dungeon` 대신 `GridDungeon`을 만들고 `LoadMap`을 부른 뒤 `Explore`의 결과로 다음 상태를 정합니다.

</details>

---

[<< 이전 문서](./20-exception-raii.md) / [다음 문서 >>](./22-copy-move-semantics.md)

[상위 문서로 돌아가기](./README.md)
