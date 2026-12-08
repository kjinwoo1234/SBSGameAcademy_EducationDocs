# Chapter 11 클래스와 객체

## 학습 목표

- 구조체와 함수로 나뉘어 있던 C 방식의 코드를 멤버 함수를 가진 클래스로 바꿀 수 있다.
- `this` 포인터가 무엇을 가리키는지 설명할 수 있다.
- `public`과 `private`으로 멤버를 나누고 getter와 setter로 값의 범위를 지킬 수 있다.
- 값을 바꾸지 않는 멤버 함수에 `const`를 붙이고, 붙이지 않았을 때 나는 오류를 고칠 수 있다.
- 생성자와 멤버 초기화 목록으로 객체를 항상 올바른 상태로 만들 수 있다.
- 소멸자가 불리는 시점을 지역 객체, `new`로 만든 객체, `unique_ptr`가 가진 객체 각각에 대해 말할 수 있다.
- 객체를 배열과 `vector`에 담고, 함수에 값과 참조로 넘길 수 있다.
- `static` 멤버로 클래스 전체가 함께 쓰는 값을 만들 수 있다.
- 클래스를 `.h`와 `.cpp`로 나누고 `클래스이름::함수이름`으로 멤버 함수를 정의할 수 있다.

## 본문

### 11-1 C 방식: 구조체와 함수

C에서는 캐릭터의 데이터를 구조체로 묶고, 그 데이터를 다루는 일은 구조체를 받는 함수로 만들었습니다. 같은 방식을 C++ 문법으로 쓰면 다음과 같습니다. 이름은 `string`으로, 구조체를 넘길 때는 포인터 대신 참조를 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;
    int attack;
};

void PrintStatus(const Player& p)
{
    cout << p.name << " HP " << p.hp << " 공격력 " << p.attack << endl;
}

void TakeDamage(Player& p, int amount)
{
    p.hp -= amount;
    if (p.hp < 0)
    {
        p.hp = 0;
    }
}

int main()
{
    Player hero{"Arin", 120, 15};

    PrintStatus(hero);
    TakeDamage(hero, 30);
    PrintStatus(hero);
    return 0;
}
```

**실행 결과**

```text
Arin HP 120 공격력 15
Arin HP 90 공격력 15
```

- `Player`는 데이터만 가진 구조체입니다.
- `PrintStatus`와 `TakeDamage`는 `Player`를 매개변수로 받는 보통 함수입니다. `TakeDamage`는 HP가 0 아래로 내려가지 않게 막습니다.

프로그램은 잘 돌아가지만 이 방식에는 세 가지 약점이 있습니다. `main`만 다음처럼 바꿔서 확인합니다.

```cpp
int main()
{
    Player hero{"Arin", 120, 15};
    Player rival;

    hero.hp = -500;
    rival.name = "Bora";

    PrintStatus(hero);
    PrintStatus(rival);
    return 0;
}
```

**실행 결과(한 예)**

```text
Arin HP -500 공격력 15
Bora HP -858993460 공격력 -858993460
```

- `hero.hp = -500;`은 오류 없이 컴파일됩니다. `TakeDamage`가 HP를 0 아래로 내리지 않게 막아 두었지만, `hp`에 직접 대입하면 그 검사를 거치지 않습니다.
- `rival`은 이름만 넣고 `hp`와 `attack`을 넣지 않았습니다. 초기화하지 않은 지역 변수이므로 쓰레기 값이 나옵니다. `-858993460`은 Visual Studio의 Debug 구성이 초기화하지 않은 메모리에 채워 두는 값입니다.

| 약점 | 코드에서 드러나는 모습 |
|---|---|
| 데이터와 함수가 따로 있다 | `TakeDamage`가 `Player`를 위한 함수라는 것은 매개변수를 읽어야 알 수 있다. 구조체 정의만 봐서는 어떤 함수들이 이 구조체를 다루는지 알 수 없다. |
| 누구나 멤버를 바꿀 수 있다 | `hero.hp = -500;`처럼 규칙을 어기는 대입을 컴파일러가 막지 않는다. |
| 만들 때 값을 빠뜨릴 수 있다 | `Player rival;`처럼 멤버를 채우지 않은 변수를 만들어도 오류가 없다. |

C++의 클래스는 이 세 가지를 문법으로 해결합니다. 첫째 약점은 멤버 함수가, 둘째는 `private`이, 셋째는 생성자가 맡습니다.

### 11-2 멤버 함수

C++에서는 함수를 구조체 안에 넣을 수 있습니다. 구조체 안에 든 변수를 **멤버 변수**, 구조체 안에 든 함수를 **멤버 함수**라고 합니다. 멤버 변수는 그 타입의 변수가 가지는 데이터이고, 멤버 함수는 그 데이터를 다루는 동작입니다.

11-1의 두 함수를 `Player` 안으로 옮깁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;
    int attack;

    void PrintStatus()
    {
        cout << name << " HP " << hp << " 공격력 " << attack << endl;
    }

    void TakeDamage(int amount)
    {
        hp -= amount;
        if (hp < 0)
        {
            hp = 0;
        }
    }
};

int main()
{
    Player hero{"Arin", 120, 15};

    hero.PrintStatus();
    hero.TakeDamage(30);
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 120 공격력 15
Arin HP 90 공격력 15
```

바뀐 곳은 세 군데입니다.

- 함수가 `struct Player { ... };` 안으로 들어갔습니다.
- 매개변수에서 `Player& p`가 사라졌습니다. 함수 안에서는 `p.hp`가 아니라 `hp`라고 멤버 이름만 씁니다.
- 부를 때 `TakeDamage(hero, 30)`이 아니라 `hero.TakeDamage(30)`이라고 씁니다. 멤버 변수를 `hero.hp`로 쓰듯이 멤버 함수도 변수 이름 뒤에 점을 찍고 부릅니다.

| | 구조체와 보통 함수 | 멤버 함수 |
|---|---|---|
| 함수가 있는 곳 | 구조체 밖 | 구조체 안 |
| 정의 | `void TakeDamage(Player& p, int amount)` | `void TakeDamage(int amount)` |
| 멤버를 쓰는 법 | `p.hp` | `hp` |
| 호출 | `TakeDamage(hero, 30);` | `hero.TakeDamage(30);` |

`hero.TakeDamage(30)` 안에서 `hp`라고 쓰면 그것은 `hero`의 `hp`입니다. 점 앞에 적은 변수가 그 호출의 대상이 됩니다.

멤버 변수와 멤버 함수를 함께 가진 타입을 **클래스**라고 하고, 클래스 타입으로 만든 변수를 **객체**라고 합니다. 클래스는 "플레이어는 이름, HP, 공격력을 가지고, 상태를 출력하고 피해를 입을 수 있다"는 설계도이고, 객체는 그 설계도로 만든 실물입니다. 위 코드에서 `Player`가 클래스, `hero`가 객체입니다.

**객체마다 따로 가지는 멤버 변수**

객체를 두 개 만들면 멤버 변수는 객체마다 따로 생깁니다. 멤버 함수는 점 앞에 적은 객체의 멤버 변수를 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;
    int attack;

    void PrintStatus()
    {
        cout << name << " HP " << hp << " 공격력 " << attack << endl;
    }

    void TakeDamage(int amount)
    {
        hp -= amount;
        if (hp < 0)
        {
            hp = 0;
        }
    }
};

int main()
{
    Player hero{"Arin", 120, 15};
    Player rival{"Bora", 90, 22};

    hero.TakeDamage(22);
    rival.TakeDamage(15);
    rival.TakeDamage(15);

    hero.PrintStatus();
    rival.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 98 공격력 15
Bora HP 60 공격력 22
```

```text
        hero                      rival
┌─────────────────┐       ┌─────────────────┐
│ name   "Arin"   │       │ name   "Bora"   │
│ hp     98       │       │ hp     60       │
│ attack 15       │       │ attack 22       │
└─────────────────┘       └─────────────────┘
        ▲                         ▲
        │ hero.TakeDamage(22)     │ rival.TakeDamage(15) 두 번
        └────────────┬────────────┘
             TakeDamage 함수는 하나
```

- `hero.TakeDamage(22)`는 `hero`의 `hp`만 줄이고, `rival.TakeDamage(15)`는 `rival`의 `hp`만 줄입니다.
- 함수의 코드는 하나이고, 호출할 때마다 어느 객체의 멤버를 다룰지가 달라집니다.

**멤버 함수가 다른 멤버 함수 부르기**

멤버 함수 안에서는 같은 객체의 다른 멤버 함수도 이름만으로 부를 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;

    bool IsAlive()
    {
        return hp > 0;
    }

    void PrintStatus()
    {
        cout << name << " HP " << hp;
        if (IsAlive())
        {
            cout << " 생존" << endl;
        }
        else
        {
            cout << " 쓰러짐" << endl;
        }
    }
};

int main()
{
    Player hero{"Arin", 120};
    Player rival{"Bora", 0};

    hero.PrintStatus();
    rival.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 120 생존
Bora HP 0 쓰러짐
```

`hero.PrintStatus()` 안에서 부른 `IsAlive()`는 `hero.IsAlive()`와 같습니다. 대상 객체가 그대로 이어집니다.

**멤버 함수는 객체 안에 들어 있지 않다**

멤버 함수를 넣어도 객체의 크기는 늘지 않습니다.

```cpp
#include <iostream>
using namespace std;

struct StatOnly
{
    int hp;
    int attack;
};

struct StatWithFunctions
{
    int hp;
    int attack;

    void Print()
    {
        cout << hp << " " << attack << endl;
    }

    void Boost()
    {
        attack += 5;
    }
};

int main()
{
    cout << "StatOnly: " << sizeof(StatOnly) << endl;
    cout << "StatWithFunctions: " << sizeof(StatWithFunctions) << endl;
    return 0;
}
```

**실행 결과**

```text
StatOnly: 8
StatWithFunctions: 8
```

두 구조체 모두 `int` 두 개의 크기인 8바이트입니다. 객체가 가지는 것은 멤버 변수뿐이고, 멤버 함수의 코드는 프로그램에 한 벌만 있습니다. 그렇다면 하나뿐인 함수가 어떻게 호출마다 다른 객체의 `hp`를 찾아가는지가 남습니다. 그 답이 `this`입니다.

### 11-3 `this` 포인터

멤버 함수에는 눈에 보이지 않는 매개변수가 하나 더 있습니다. 호출한 객체의 주소를 받는 포인터이고, 이름은 `this`입니다. `hero.TakeDamage(10)`이라고 쓰면 컴파일러는 `hero`의 주소를 `this`에 넣어 함수를 부릅니다.

```text
우리가 쓴 코드                    실제로 일어나는 일을 C 방식으로 적으면

hero.TakeDamage(10);              TakeDamage(&hero, 10);

void TakeDamage(int amount)       void TakeDamage(Player* this, int amount)
{                                 {
    hp -= amount;                     this->hp -= amount;
}                                 }
```

C에서 구조체 포인터를 첫 매개변수로 받던 함수와 같은 구조입니다. C++에서는 그 첫 매개변수를 컴파일러가 대신 넣어 줍니다. 멤버 함수 안에서 `hp`라고만 써도 되는 것은 컴파일러가 `this->hp`로 읽어 주기 때문입니다.

`this`에 든 주소를 출력해서 확인합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;

    void PrintThis()
    {
        cout << name << "의 this: " << this << endl;
    }
};

int main()
{
    Player hero{"Arin", 120};
    Player rival{"Bora", 90};

    cout << "&hero : " << &hero << endl;
    hero.PrintThis();
    cout << "&rival: " << &rival << endl;
    rival.PrintThis();
    return 0;
}
```

**실행 결과(한 예)**

```text
&hero : 000000B4A9AFF7A8
Arin의 this: 000000B4A9AFF7A8
&rival: 000000B4A9AFF7F8
Bora의 this: 000000B4A9AFF7F8
```

- `hero.PrintThis()` 안의 `this`는 `&hero`와 같은 주소입니다.
- 같은 함수를 `rival`로 부르면 `this`는 `&rival`이 됩니다. 함수는 하나이지만 `this`가 호출마다 달라지므로 서로 다른 객체의 멤버를 찾아갑니다.
- 주소는 실행할 때마다 달라질 수 있습니다. 같은 줄끼리 주소가 같다는 점만 보면 됩니다.

**`this->`를 직접 쓰기**

`this`는 포인터이므로 `this->hp`처럼 화살표로 멤버를 씁니다. `hp`와 `this->hp`는 같은 멤버입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;

    void TakeDamage(int amount)
    {
        this->hp -= amount;
    }

    void PrintStatus()
    {
        cout << this->name << " HP " << this->hp << endl;
    }
};

int main()
{
    Player hero{"Arin", 120};

    hero.TakeDamage(10);
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 110
```

평소에는 `this->`를 생략합니다. 꼭 써야 하는 때는 매개변수 이름이 멤버 변수 이름과 같을 때입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
    string name;
    int hp;

    void SetHpWrong(int hp)
    {
        hp = hp;
    }

    void SetHp(int hp)
    {
        this->hp = hp;
    }
};

int main()
{
    Player hero{"Arin", 120};

    hero.SetHpWrong(50);
    cout << "SetHpWrong(50) 뒤: " << hero.hp << endl;

    hero.SetHp(50);
    cout << "SetHp(50) 뒤: " << hero.hp << endl;
    return 0;
}
```

**실행 결과**

```text
SetHpWrong(50) 뒤: 120
SetHp(50) 뒤: 50
```

- 함수 안에서 이름이 겹치면 더 가까이 선언된 매개변수가 이깁니다. `SetHpWrong`의 `hp = hp;`는 양쪽 모두 매개변수 `hp`라서 매개변수에 자기 값을 다시 넣을 뿐이고, 멤버 `hp`는 그대로 120입니다.
- `this->hp = hp;`의 왼쪽은 멤버 변수, 오른쪽은 매개변수입니다.

| 식 | 뜻 |
|---|---|
| `this` | 이 멤버 함수를 호출한 객체의 주소 |
| `this->hp` | 그 객체의 멤버 `hp` |
| `*this` | 그 객체 자체 |

`this`는 멤버 함수 안에서만 쓸 수 있고, 다른 주소를 대입할 수 없습니다.

### 11-4 `public`과 `private`, `class`와 `struct`

멤버 함수로 `TakeDamage`를 만들어도 `main`에서 `hero.hp = -500;`이라고 쓰는 것은 여전히 막지 못합니다. 멤버를 어디에서 쓸 수 있는지 정하는 예약어가 **접근 지정자**입니다.

| 접근 지정자 | 그 아래의 멤버를 쓸 수 있는 곳 |
|---|---|
| `public:` | 어디서나 |
| `private:` | 같은 클래스의 멤버 함수 안에서만 |

접근 지정자는 뒤에 콜론을 붙여 적고, 다음 접근 지정자가 나올 때까지의 모든 멤버에 적용됩니다. 멤버 변수를 `private`으로, 멤버 함수를 `public`으로 나눕니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Player
{
private:
    string m_name;
    int m_hp;
    int m_attack;

public:
    void Init(const string& name, int hp, int attack)
    {
        m_name = name;
        m_hp = hp;
        m_attack = attack;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    void PrintStatus()
    {
        cout << m_name << " HP " << m_hp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    Player hero;

    hero.Init("Arin", 120, 15);
    hero.TakeDamage(30);
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 90 공격력 15
```

- `private:` 아래의 `m_name`, `m_hp`, `m_attack`은 `Init`, `TakeDamage`, `PrintStatus` 같은 `Player`의 멤버 함수 안에서만 쓸 수 있습니다.
- `private` 멤버가 있으면 `Player hero{"Arin", 120, 15};`처럼 중괄호로 멤버를 차례로 채우는 초기화를 쓸 수 없습니다. 밖에서 멤버에 손댈 수 없기 때문입니다. 그래서 값을 넣어 주는 `public` 멤버 함수 `Init`을 만들었습니다.
- 멤버 변수 이름 앞에 `m_`을 붙였습니다. member의 m입니다. `Init`의 매개변수 `hp`와 멤버 `m_hp`의 이름이 겹치지 않으므로 `this->`를 쓰지 않아도 되고, 함수 안에서 어느 것이 멤버인지 바로 보입니다.

이제 `main`에서 멤버 변수에 직접 대입해 봅니다.

```cpp
int main()
{
    Player hero;

    hero.Init("Arin", 120, 15);
    hero.m_hp = -500;
    hero.PrintStatus();
    return 0;
}
```

**빌드 결과**

```text
error C2248: 'Player::m_hp': private 멤버('Player' 클래스에서 선언)에 액세스할 수 없습니다.
```

![오류 목록 창에 private 멤버 접근 오류 C2248이 표시된 화면](./img/11-access-01-c2248.png)

`main`은 `Player`의 멤버 함수가 아니므로 `private` 멤버 `m_hp`를 쓸 수 없습니다. 값을 읽는 `cout << hero.m_hp;`도 같은 오류입니다. HP를 바꾸는 길은 `TakeDamage`처럼 `public`으로 열어 둔 멤버 함수뿐이고, 그 함수 안에는 0 아래로 내려가지 않게 하는 검사가 들어 있습니다. 규칙을 어기는 코드는 이제 실행되기 전에 컴파일 단계에서 걸립니다.

```text
            Player 객체
┌──────────────────────────────────┐
│  private:                        │
│    m_name   m_hp   m_attack      │ ◀─ ✕ ─ main: hero.m_hp = -500;
│        ▲                         │
│        │ 멤버 함수만 접근         │
│  public:                         │
│    Init  TakeDamage  PrintStatus │ ◀───── main: hero.TakeDamage(30);
└──────────────────────────────────┘
```

**`class`와 `struct`**

지금까지 `struct`로 쓴 것을 C++에서는 보통 `class`라는 예약어로 씁니다. 두 예약어의 차이는 하나뿐입니다. 접근 지정자를 적지 않은 멤버가 `struct`에서는 `public`이고 `class`에서는 `private`입니다.

```cpp
#include <iostream>
using namespace std;

struct PointS
{
    int x;
    int y;
};

class PointC
{
    int x;
    int y;
};

int main()
{
    PointS a;
    PointC b;

    a.x = 1;
    b.x = 1;
    cout << a.x << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2248: 'PointC::x': private 멤버('PointC' 클래스에서 선언)에 액세스할 수 없습니다.
```

`a.x = 1;`은 통과하고 `b.x = 1;`만 오류입니다. `PointC`의 `x`는 접근 지정자가 없으므로 `private`입니다.

| | `struct` | `class` |
|---|---|---|
| 접근 지정자를 적지 않은 멤버 | `public` | `private` |
| 멤버 함수, `public:`, `private:` | 쓸 수 있음 | 쓸 수 있음 |
| 그 밖의 기능 | 같음 | 같음 |

기능이 같으므로 어느 쪽을 쓸지는 약속으로 정합니다. 이 과정은 다음처럼 나눕니다.

| 쓰는 예약어 | 대상 | 예 |
|---|---|---|
| `struct` | 멤버가 모두 공개된 단순한 데이터 묶음 | 좌표 `Vec2`, 아이템 한 줄의 기록 |
| `class` | 감춘 상태와 그것을 다루는 동작을 가진 타입 | `Player`, `Monster`, `Inventory` |

`Player`를 `class`로 바꾼 최종 모양입니다. `private:`은 생략해도 뜻이 같지만 읽는 사람을 위해 적습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Vec2
{
    int x = 0;
    int y = 0;
};

class Player
{
private:
    string m_name;
    int m_hp;
    Vec2 m_pos;

public:
    void Init(const string& name, int hp)
    {
        m_name = name;
        m_hp = hp;
    }

    void Move(int dx, int dy)
    {
        m_pos.x += dx;
        m_pos.y += dy;
    }

    void PrintStatus()
    {
        cout << m_name << " HP " << m_hp;
        cout << " 위치 (" << m_pos.x << ", " << m_pos.y << ")" << endl;
    }
};

int main()
{
    Player hero;

    hero.Init("Arin", 120);
    hero.Move(3, 1);
    hero.Move(-1, 2);
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 120 위치 (2, 3)
```

- `Vec2`는 `x`, `y`를 그대로 공개하는 데이터 묶음이라 `struct`입니다. 공개 멤버에는 `m_`을 붙이지 않습니다.
- `Player`는 `class`입니다. 위치 `m_pos`도 `private`이므로 밖에서는 `Move`로만 움직일 수 있습니다.
- 클래스 정의의 닫는 중괄호 뒤에는 구조체와 똑같이 세미콜론을 붙입니다.

### 11-5 getter와 setter, 캡슐화

멤버 변수를 `private`으로 감추면 밖에서는 값을 읽지도 못합니다. 읽을 필요가 있는 값은 그 값을 돌려주는 `public` 멤버 함수를 만들어 내보냅니다. 값을 돌려주는 멤버 함수를 **getter**, 값을 받아 멤버에 넣는 멤버 함수를 **setter**라고 부르고, 이름은 보통 `Get`과 `Set`으로 시작합니다.

setter는 대입문과 달리 함수이므로 값을 넣기 전에 검사할 수 있습니다. 최대 HP `m_maxHp`를 멤버로 추가하고, HP가 0보다 작아지거나 최대 HP를 넘지 않게 하는 `SetHp`를 만듭니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;

public:
    void Init(const string& name, int maxHp)
    {
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
    }

    string GetName()
    {
        return m_name;
    }

    int GetHp()
    {
        return m_hp;
    }

    int GetMaxHp()
    {
        return m_maxHp;
    }

    void SetHp(int hp)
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
};

int main()
{
    Player hero;

    hero.Init("Arin", 120);
    cout << hero.GetName() << " HP " << hero.GetHp() << "/" << hero.GetMaxHp() << endl;

    hero.SetHp(75);
    cout << "SetHp(75)   -> " << hero.GetHp() << endl;

    hero.SetHp(-500);
    cout << "SetHp(-500) -> " << hero.GetHp() << endl;

    hero.SetHp(9999);
    cout << "SetHp(9999) -> " << hero.GetHp() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120
SetHp(75)   -> 75
SetHp(-500) -> 0
SetHp(9999) -> 120
```

- `GetName`, `GetHp`, `GetMaxHp`는 멤버의 값을 복사해서 돌려줍니다. 밖에서는 값을 볼 수 있지만 멤버 자체를 바꿀 수는 없습니다.
- `SetHp(-500)`은 0으로, `SetHp(9999)`는 최대 HP인 120으로 고쳐서 넣습니다. 어떤 값을 넘겨도 `m_hp`는 0 이상 `m_maxHp` 이하입니다.
- `m_name`과 `m_maxHp`에는 setter가 없습니다. 만든 뒤에 바뀌면 안 되는 값은 getter만 둡니다. 멤버마다 getter와 setter를 기계적으로 다 만들 필요는 없습니다.

**의미 있는 동작으로 열기**

`SetHp`가 `public`이면 밖에서 `hero.SetHp(hero.GetHp() - 30);`처럼 계산을 직접 해야 합니다. 게임에서 HP가 바뀌는 이유는 "피해를 입는다"와 "회복한다" 두 가지이므로, 그 두 동작을 멤버 함수로 열고 `SetHp`는 안에서만 쓰는 편이 읽기 좋고 안전합니다. 접근 지정자는 멤버 함수에도 적용되므로 `SetHp`를 `private`으로 옮깁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;

    void SetHp(int hp)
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

public:
    void Init(const string& name, int maxHp)
    {
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
    }

    void TakeDamage(int amount)
    {
        SetHp(m_hp - amount);
    }

    void Heal(int amount)
    {
        SetHp(m_hp + amount);
    }

    bool IsAlive()
    {
        return m_hp > 0;
    }

    void PrintStatus()
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
};

int main()
{
    Player hero;

    hero.Init("Arin", 120);
    hero.PrintStatus();

    hero.TakeDamage(50);
    hero.PrintStatus();

    hero.Heal(30);
    hero.PrintStatus();

    hero.Heal(999);
    hero.PrintStatus();

    hero.TakeDamage(999);
    hero.PrintStatus();
    cout << "생존: " << boolalpha << hero.IsAlive() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120
Arin HP 70/120
Arin HP 100/120
Arin HP 120/120
Arin HP 0/120
생존: false
```

- `TakeDamage`와 `Heal`은 계산한 값을 `SetHp`에 넘깁니다. 범위 검사는 `SetHp` 한 곳에만 있습니다.
- `Heal(999)`를 해도 120을 넘지 않고, `TakeDamage(999)`를 해도 0 아래로 내려가지 않습니다.
- `main`에서 `hero.SetHp(50);`이라고 쓰면 멤버 변수 때와 같은 오류 C2248이 납니다.

"HP는 언제나 0 이상 최대 HP 이하"처럼 객체가 살아 있는 동안 늘 지켜져야 하는 조건이 있습니다. `m_hp`를 바꾸는 코드가 `SetHp` 하나뿐이면 이 조건이 깨졌을 때 볼 곳도 `SetHp` 하나입니다. 멤버 변수가 `public`이었다면 프로그램 전체에서 `hp =`를 찾아다녀야 합니다.

데이터와 그 데이터를 다루는 함수를 한 클래스로 묶고, 데이터는 감춘 채 정해 둔 함수로만 다루게 하는 것을 **캡슐화**라고 합니다.

| 캡슐화하기 전 | 캡슐화한 뒤 |
|---|---|
| `hero.hp = -500;`이 컴파일된다 | 컴파일 오류 C2248 |
| HP 범위 검사를 쓰는 쪽이 매번 해야 한다 | 클래스 안 한 곳에서 한다 |
| 멤버 이름이나 저장 방식을 바꾸면 쓰는 코드를 모두 고쳐야 한다 | `public` 함수의 모양이 그대로면 쓰는 코드는 그대로다 |

### 11-6 `const` 멤버 함수

`GetHp`나 `PrintStatus`는 멤버 변수를 읽기만 합니다. 이런 멤버 함수는 매개변수 목록의 닫는 괄호 뒤에 `const`를 붙여 "이 함수는 객체를 바꾸지 않는다"고 표시합니다.

```cpp
int GetHp() const
{
    return m_hp;
}
```

```text
int  GetHp ( )  const
 │     │          └─ 이 함수 안에서 멤버 변수를 바꾸지 않는다
 │     └──────────── 함수 이름
 └────────────────── 반환형
```

`const`를 붙인 멤버 함수 안에서 멤버 변수를 바꾸면 컴파일 오류입니다.

```cpp
#include <iostream>
using namespace std;

class Player
{
private:
    int m_hp = 100;

public:
    int GetHp() const
    {
        m_hp = 0;
        return m_hp;
    }
};

int main()
{
    Player hero;

    cout << hero.GetHp() << endl;
    return 0;
}
```

**빌드 결과**

```text
error C3490: 'm_hp'은(는) const 개체를 통해 액세스되고 있으므로 수정할 수 없습니다.
```

값을 읽기만 해야 할 함수에 실수로 대입문을 넣으면 컴파일러가 잡아 줍니다. 11-3의 `this`로 설명하면, `const` 멤버 함수 안에서 `this`는 `const Player*`입니다. `const` 포인터로는 가리키는 대상을 바꿀 수 없으므로 `this->m_hp = 0;`이 오류가 됩니다.

**`const` 참조로 받은 객체**

`const`를 붙이는 것은 표시만의 문제가 아닙니다. Chapter 08에서 객체를 읽기만 하는 함수는 매개변수를 `const` 참조로 받았습니다. `const` 참조로 받은 객체로는 `const` 멤버 함수만 부를 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;

public:
    void Init(const string& name, int hp)
    {
        m_name = name;
        m_hp = hp;
    }

    int GetHp()
    {
        return m_hp;
    }
};

void PrintReport(const Player& p)
{
    int hp = p.GetHp();

    cout << "HP: " << hp << endl;
}

int main()
{
    Player hero;

    hero.Init("Arin", 120);
    PrintReport(hero);
    return 0;
}
```

**빌드 결과**

```text
error C2662: 'int Player::GetHp(void)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
```

`p`는 `const Player&`이므로 바꾸지 않겠다고 약속한 객체입니다. 그런데 `GetHp`에는 `const`가 없어서 컴파일러는 이 함수가 객체를 바꿀 수도 있다고 봅니다. 함수 본문이 실제로 바꾸는지와는 상관없이 선언에 `const`가 있는지만 봅니다. 메시지의 "`this` 포인터를 변환할 수 없다"는 말은 `const Player`의 주소를 `const`가 아닌 `this`에 넣을 수 없다는 뜻입니다.

`GetHp`에 `const`를 붙이면 해결됩니다. 값을 바꾸지 않는 멤버 함수에 모두 `const`를 붙인 `Player`입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;

public:
    void Init(const string& name, int maxHp)
    {
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    string GetName() const
    {
        return m_name;
    }

    int GetHp() const
    {
        return m_hp;
    }

    bool IsAlive() const
    {
        return m_hp > 0;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
};

void PrintReport(const Player& p)
{
    cout << "[보고] " << p.GetName() << ", HP " << p.GetHp();
    cout << ", 생존 " << boolalpha << p.IsAlive() << endl;
}

int main()
{
    Player hero;

    hero.Init("Arin", 120);
    hero.TakeDamage(45);
    hero.PrintStatus();
    PrintReport(hero);
    return 0;
}
```

**실행 결과**

```text
Arin HP 75/120
[보고] Arin, HP 75, 생존 true
```

| 멤버 함수 | 멤버 변수를 바꾸는가 | `const` |
|---|---|---|
| `Init`, `TakeDamage` | 바꾼다 | 붙이지 않는다 |
| `GetName`, `GetHp`, `IsAlive`, `PrintStatus` | 읽기만 한다 | 붙인다 |

- `const` 멤버 함수 안에서는 `const` 멤버 함수만 부를 수 있습니다. `PrintStatus() const` 안에서 `TakeDamage`를 부르면 오류입니다.
- `const`가 아닌 객체로는 두 종류의 멤버 함수를 모두 부를 수 있습니다. `main`의 `hero`가 그렇습니다.
- 규칙은 하나입니다. 멤버 변수를 바꾸지 않는 멤버 함수에는 항상 `const`를 붙입니다. 나중에 붙이려면 그 함수가 부르는 함수들까지 줄줄이 고쳐야 하므로 처음 만들 때 붙입니다.

`const` 객체와 `const` 멤버 함수의 더 깊은 규칙은 Chapter 23에서 다룹니다.

### 11-7 생성자

`Init`으로 값을 넣는 방식에는 11-1의 셋째 약점이 그대로 남아 있습니다. `Init`을 부르는 것을 잊어도 컴파일러는 아무 말도 하지 않습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;

public:
    void Init(const string& name, int maxHp)
    {
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
};

int main()
{
    Player hero;

    hero.PrintStatus();
    return 0;
}
```

**실행 결과(한 예)**

```text
 HP -858993460/-858993460
```

`m_name`은 `string`이 스스로 빈 문자열로 시작하지만, `int` 멤버 `m_hp`와 `m_maxHp`에는 쓰레기 값이 들어 있습니다. "HP는 0 이상 최대 HP 이하"라는 조건이 객체가 만들어진 순간부터 깨져 있습니다.

**생성자**는 객체가 만들어질 때 자동으로 호출되는 특별한 멤버 함수입니다. 객체를 만드는 문장이 곧 생성자 호출이므로 부르는 것을 잊을 수가 없습니다. 생성자는 다음 규칙으로 씁니다.

- 이름이 클래스 이름과 같습니다.
- 반환형을 적지 않습니다. `void`도 적지 않습니다.
- 매개변수는 보통 함수처럼 받을 수 있습니다.
- 밖에서 객체를 만들 수 있도록 `public`에 둡니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const string& name, int maxHp, int attack)
    {
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
        m_attack = attack;
        cout << "생성자 호출: " << m_name << endl;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    cout << "객체를 만들기 전" << endl;
    Player hero("Arin", 120, 15);
    cout << "객체를 만든 뒤" << endl;
    hero.PrintStatus();

    Player rival{"Bora", 90, 22};
    rival.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
객체를 만들기 전
생성자 호출: Arin
객체를 만든 뒤
Arin HP 120/120 공격력 15
생성자 호출: Bora
Bora HP 90/90 공격력 22
```

- `Player hero("Arin", 120, 15);`는 `hero`가 쓸 메모리를 잡고, 괄호 안의 값을 인자로 생성자를 호출합니다. `main`에는 `hero.Player(...)` 같은 호출문이 없는데도 "생성자 호출: Arin"이 출력됩니다.
- `Player rival{"Bora", 90, 22};`처럼 중괄호로 써도 같은 생성자가 호출됩니다. Chapter 02의 중괄호 초기화가 클래스에서는 생성자 호출이 됩니다.
- 생성자는 객체 하나에 한 번, 만들어질 때만 호출됩니다. 이미 만든 객체에 `hero.Player("Bora", 90, 22);`처럼 다시 부를 수는 없습니다.

```text
Player hero("Arin", 120, 15);

① hero가 쓸 메모리를 잡는다        ┌──────────────────────┐
                                   │ m_name   ?           │
                                   │ m_hp     ?           │
                                   └──────────────────────┘
② 생성자 Player("Arin", 120, 15)   ┌──────────────────────┐
   가 자동으로 실행된다             │ m_name   "Arin"      │
                                   │ m_hp     120         │
                                   │ m_maxHp  120         │
                                   │ m_attack 15          │
                                   └──────────────────────┘
③ 다음 문장부터 hero를 쓴다
```

**생성자에서 값 검사하기**

생성자도 함수이므로 받은 값을 검사할 수 있습니다. 잘못된 값이 들어와도 객체가 올바른 상태로 시작하게 만듭니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;

public:
    Player(const string& name, int maxHp)
    {
        if (maxHp < 1)
        {
            maxHp = 1;
        }
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
};

int main()
{
    Player hero("Arin", 120);
    Player ghost("Ghost", -50);

    hero.PrintStatus();
    ghost.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120
Ghost HP 1/1
```

생성자가 처음 상태를 올바르게 만들고, 11-5의 멤버 함수들이 그 뒤의 변화를 올바르게 지킵니다. 두 가지가 합쳐지면 객체는 태어나서 사라질 때까지 규칙을 어긴 상태가 될 수 없습니다.

### 11-8 생성자 오버로딩과 기본 생성자

생성자도 함수이므로 Chapter 08의 함수 오버로딩을 쓸 수 있습니다. 매개변수의 개수나 타입이 다른 생성자를 여러 개 두면, 객체를 만들 때 넘긴 인자에 맞는 것이 호출됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player()
    {
        m_name = "Nameless";
        m_hp = 100;
        m_maxHp = 100;
        m_attack = 10;
    }

    Player(const string& name)
    {
        m_name = name;
        m_hp = 100;
        m_maxHp = 100;
        m_attack = 10;
    }

    Player(const string& name, int maxHp, int attack)
    {
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
        m_attack = attack;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    Player a;
    Player b("Bora");
    Player c("Arin", 120, 15);

    a.PrintStatus();
    b.PrintStatus();
    c.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Nameless HP 100/100 공격력 10
Bora HP 100/100 공격력 10
Arin HP 120/120 공격력 15
```

| 객체를 만드는 문장 | 호출되는 생성자 |
|---|---|
| `Player a;` | `Player()` |
| `Player b("Bora");` | `Player(const string& name)` |
| `Player c("Arin", 120, 15);` | `Player(const string& name, int maxHp, int attack)` |

인자 없이 호출할 수 있는 생성자를 **기본 생성자**라고 합니다. `Player a;`처럼 괄호 없이 객체를 만들면 기본 생성자가 호출됩니다.

**기본 인자로 줄이기**

세 생성자는 빠진 값을 정해 둔 값으로 채운다는 점만 다릅니다. Chapter 08의 기본 인자를 쓰면 생성자 하나로 같은 일을 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const string& name = "Nameless", int maxHp = 100, int attack = 10)
    {
        m_name = name;
        m_hp = maxHp;
        m_maxHp = maxHp;
        m_attack = attack;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    Player a;
    Player b("Bora");
    Player c("Arin", 120, 15);

    a.PrintStatus();
    b.PrintStatus();
    c.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Nameless HP 100/100 공격력 10
Bora HP 100/100 공격력 10
Arin HP 120/120 공격력 15
```

모든 매개변수에 기본 인자가 있으므로 이 생성자는 인자 없이도 호출할 수 있습니다. 그래서 이 생성자도 기본 생성자입니다.

**기본 생성자가 없다는 오류**

11-4\~11-6의 `Player`에는 생성자를 하나도 쓰지 않았는데 `Player hero;`가 컴파일됐습니다. 생성자를 하나도 쓰지 않은 클래스에는 컴파일러가 아무 일도 하지 않는 기본 생성자를 만들어 넣어 주기 때문입니다. 그런데 생성자를 하나라도 직접 쓰면 컴파일러는 기본 생성자를 만들어 주지 않습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;

public:
    Player(const string& name, int hp)
    {
        m_name = name;
        m_hp = hp;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }
};

int main()
{
    Player hero;

    hero.PrintStatus();
    return 0;
}
```

**빌드 결과**

```text
error C2512: 'Player': 사용할 수 있는 적절한 기본 생성자가 없습니다.
```

`Player hero;`는 인자 없이 부를 생성자를 찾는데, 있는 것은 인자 두 개를 받는 생성자뿐입니다. 이 오류는 대부분 원하던 결과입니다. 이름과 HP 없이는 `Player`를 만들 수 없게 막은 것이기 때문입니다. 고치는 방법은 두 가지입니다.

| 상황 | 고치는 방법 |
|---|---|
| 값을 주는 것을 잊었다 | `Player hero("Arin", 120);`처럼 인자를 넘긴다 |
| 인자 없이도 만들 수 있어야 한다 | 기본 생성자 `Player()`를 추가하거나 매개변수에 기본 인자를 준다 |

객체 배열을 `Player party[3];`처럼 값 없이 만들 때도 원소마다 기본 생성자가 호출되므로, 기본 생성자가 없으면 같은 오류 C2512가 납니다.

**`Player hero();`는 객체가 아니다**

인자가 없으니 빈 괄호를 붙이면 될 것 같지만 그렇지 않습니다. 기본 생성자에 출력문을 넣은 `Player`로 확인합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;

public:
    Player()
    {
        m_name = "Nameless";
        m_hp = 100;
        cout << "기본 생성자 호출" << endl;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }
};

int main()
{
    Player hero();

    cout << "main 끝" << endl;
    return 0;
}
```

**빌드 결과**

```text
warning C4930: 'Player hero(void)': 프로토타입 함수가 호출되지 않았습니다. 변수 정의로 사용하려고 한 것은 아닌지 확인하십시오.
```

**실행 결과**

```text
main 끝
```

경고만 나오고 실행은 되지만 "기본 생성자 호출"이 출력되지 않습니다. 객체가 만들어지지 않았습니다. `Player hero();`는 `int GetHp();`와 모양이 같아서, 컴파일러는 이 줄을 "매개변수가 없고 `Player`를 반환하는 함수 `hero`의 원형"으로 읽습니다. 경고 C4930이 그 사실을 알려 줍니다. 이 `hero`로 멤버 함수를 부르면 오류가 됩니다.

```cpp
int main()
{
    Player hero();

    hero.PrintStatus();
    return 0;
}
```

**빌드 결과**

```text
error C2228: '.PrintStatus' 왼쪽에는 클래스/구조체/공용 구조체가 있어야 합니다.
```

`hero`는 객체가 아니라 함수 이름이므로 점을 찍을 수 없습니다. 인자 없이 객체를 만들 때는 괄호를 쓰지 않거나 빈 중괄호를 씁니다.

| 문장 | 뜻 |
|---|---|
| `Player hero;` | 기본 생성자로 객체 `hero`를 만든다 |
| `Player hero{};` | 기본 생성자로 객체 `hero`를 만든다 |
| `Player hero();` | 함수 `hero`의 원형을 선언한다. 객체가 아니다 |

### 11-9 멤버 초기화 목록

지금까지의 생성자는 본문에서 `m_hp = maxHp;`처럼 대입했습니다. 멤버에 처음 값을 넣는 전용 문법이 따로 있습니다. 생성자의 매개변수 목록 뒤에 콜론을 쓰고 `멤버(값)`을 쉼표로 나열하는 **멤버 초기화 목록**입니다.

```text
Player(const string& name, int maxHp, int attack)
    : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
    │    │     │
    │    │     └─ 넣을 값. 매개변수나 식
    │    └─────── 초기화할 멤버 변수
    └──────────── 초기화 목록의 시작
{
    본문. 초기화가 모두 끝난 뒤에 실행된다
}
```

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const string& name, int maxHp, int attack)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
    {
        cout << "본문 시작: " << m_name << " HP " << m_hp << endl;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    Player hero("Arin", 120, 15);

    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
본문 시작: Arin HP 120
Arin HP 120/120 공격력 15
```

본문의 첫 문장이 실행될 때 이미 `m_name`과 `m_hp`에 값이 들어 있습니다. 초기화 목록은 본문보다 먼저 실행됩니다. 할 일이 초기화뿐이면 본문은 빈 중괄호 `{ }`로 둡니다.

**초기화와 대입의 차이**

Chapter 02에서 `int hp = 100;`은 초기화이고, `int hp; hp = 100;`은 만든 뒤의 대입이라고 구분했습니다. 멤버도 같습니다.

| | 본문에서 대입 | 초기화 목록 |
|---|---|---|
| 코드 | `{ m_name = name; }` | `: m_name(name) { }` |
| 일어나는 일 | 멤버가 먼저 만들어지고, 그 뒤에 값을 대입한다 | 멤버가 만들어지면서 바로 그 값을 가진다 |
| 지역 변수로 비유 | `string s; s = name;` | `string s = name;` |

`int` 멤버는 두 방식의 결과가 같습니다. `string` 같은 클래스 타입 멤버는 본문 대입 방식에서 빈 문자열로 한 번 만들어진 뒤 다시 대입되므로 일을 두 번 합니다. 그리고 다음 세 가지 멤버는 대입이 아예 불가능해서 초기화 목록으로만 값을 넣을 수 있습니다.

- `const` 멤버 변수: 만든 뒤에는 바꿀 수 없으므로 대입할 수 없습니다.
- 참조 멤버 변수: 참조는 만들 때 대상을 정해야 합니다.
- 기본 생성자가 없는 클래스 타입의 멤버 변수: 인자 없이는 만들 수 없습니다.

`const` 멤버와 참조 멤버를 본문에서 대입해 봅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pet
{
private:
    const int m_id;
    string& m_ownerName;
    string m_name;

public:
    Pet(int id, string& ownerName, const string& name)
    {
        m_id = id;
        m_ownerName = ownerName;
        m_name = name;
    }

    void Print() const
    {
        cout << m_id << "번 펫 " << m_name << ", 주인 " << m_ownerName << endl;
    }
};

int main()
{
    string owner = "Arin";
    Pet pet(1, owner, "Poro");

    pet.Print();
    return 0;
}
```

**빌드 결과**

```text
error C2789: 'Pet::m_id': const 한정 형식의 개체를 초기화해야 합니다.
error C2530: 'Pet::m_ownerName': 참조를 초기화해야 합니다.
error C3892: 'Pet::m_id': const 한정된 'const int' 형식의 데이터 멤버에의 할당입니다.
```

- C2789와 C2530은 생성자 본문이 시작되기 전에 `m_id`와 `m_ownerName`이 초기화되지 않았다는 오류입니다.
- C3892는 본문의 `m_id = id;`가 `const` 멤버에 대한 대입이라는 오류입니다.

초기화 목록으로 옮기면 해결됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Pet
{
private:
    const int m_id;
    string& m_ownerName;
    string m_name;

public:
    Pet(int id, string& ownerName, const string& name)
        : m_id(id), m_ownerName(ownerName), m_name(name)
    {
    }

    void Print() const
    {
        cout << m_id << "번 펫 " << m_name << ", 주인 " << m_ownerName << endl;
    }
};

int main()
{
    string owner = "Arin";
    Pet pet(1, owner, "Poro");

    pet.Print();
    owner = "Bora";
    pet.Print();
    return 0;
}
```

**실행 결과**

```text
1번 펫 Poro, 주인 Arin
1번 펫 Poro, 주인 Bora
```

`m_ownerName`은 `main`의 `owner`를 가리키는 참조이므로 `owner`를 바꾸면 `pet`이 출력하는 주인 이름도 바뀝니다. `m_id`는 만든 뒤에 어떤 멤버 함수도 바꿀 수 없습니다.

**클래스 타입 멤버 초기화하기**

멤버 변수가 다른 클래스의 객체일 때는 초기화 목록에서 그 클래스의 생성자에 넘길 인자를 적습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Weapon
{
private:
    string m_name;
    int m_power;

public:
    Weapon(const string& name, int power)
        : m_name(name), m_power(power)
    {
    }

    string GetName() const
    {
        return m_name;
    }

    int GetPower() const
    {
        return m_power;
    }
};

class Player
{
private:
    string m_name;
    int m_attack;
    Weapon m_weapon;

public:
    Player(const string& name, int attack, const string& weaponName, int weaponPower)
        : m_name(name), m_attack(attack), m_weapon(weaponName, weaponPower)
    {
    }

    void PrintStatus() const
    {
        cout << m_name << " 공격력 " << m_attack + m_weapon.GetPower();
        cout << " [" << m_weapon.GetName() << " +" << m_weapon.GetPower() << "]" << endl;
    }
};

int main()
{
    Player hero("Arin", 15, "Sword", 10);

    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin 공격력 25 [Sword +10]
```

- `m_weapon(weaponName, weaponPower)`는 `Weapon`의 생성자 `Weapon(const string&, int)`를 호출해 멤버 `m_weapon`을 만듭니다.
- `Weapon`에는 기본 생성자가 없으므로, 이 줄을 빼고 본문에서 값을 넣으려 하면 `Weapon`에 대한 오류 C2512가 납니다.
- `Player`의 멤버 함수라도 `m_weapon`의 `private` 멤버 `m_power`는 직접 쓸 수 없습니다. `Weapon`의 `public` 함수 `GetPower()`로 읽습니다. `private`은 클래스마다 따로 적용됩니다.

**초기화되는 순서**

멤버는 초기화 목록에 적은 순서가 아니라 **클래스 안에 선언한 순서**대로 초기화됩니다.

```cpp
#include <iostream>
using namespace std;

class Player
{
private:
    int m_maxHp;
    int m_hp;

public:
    Player(int hp)
        : m_hp(hp), m_maxHp(m_hp)
    {
    }

    void PrintStatus() const
    {
        cout << "HP " << m_hp << "/" << m_maxHp << endl;
    }
};

int main()
{
    Player hero(120);

    hero.PrintStatus();
    return 0;
}
```

**실행 결과(한 예)**

```text
HP 120/-858993460
```

초기화 목록에는 `m_hp`를 먼저 적었지만, 클래스 안에서는 `m_maxHp`가 먼저 선언되어 있습니다. 그래서 실제 순서는 다음과 같습니다.

```text
① m_maxHp(m_hp)   m_hp는 아직 초기화 전 → 쓰레기 값이 m_maxHp에 들어감
② m_hp(hp)        m_hp = 120
```

컴파일러는 이 코드에 오류도 경고도 내지 않습니다. 두 가지 습관으로 막습니다. 초기화 목록은 멤버를 선언한 순서대로 적고, 멤버의 값은 다른 멤버가 아니라 매개변수로 정합니다.

```cpp
#include <iostream>
using namespace std;

class Player
{
private:
    int m_maxHp;
    int m_hp;

public:
    Player(int hp)
        : m_maxHp(hp), m_hp(hp)
    {
    }

    void PrintStatus() const
    {
        cout << "HP " << m_hp << "/" << m_maxHp << endl;
    }
};

int main()
{
    Player hero(120);

    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
HP 120/120
```

이 과정의 생성자는 여기부터 모두 초기화 목록을 씁니다.

### 11-10 멤버 기본값과 `= default`

Chapter 02에서 구조체의 멤버에 `int hp = 30;`처럼 기본값을 주었습니다. 클래스의 멤버 변수에도 똑같이 쓸 수 있습니다. 생성자의 초기화 목록에 적히지 않은 멤버는 이 기본값으로 초기화됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name = "Nameless";
    int m_hp = 100;
    int m_maxHp = 100;
    int m_attack = 10;
    int m_level = 1;

public:
    Player() = default;

    Player(const string& name, int maxHp, int attack)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
    {
    }

    void PrintStatus() const
    {
        cout << "Lv." << m_level << " " << m_name << " HP " << m_hp << "/" << m_maxHp;
        cout << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    Player a;
    Player b("Arin", 120, 15);

    a.PrintStatus();
    b.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Lv.1 Nameless HP 100/100 공격력 10
Lv.1 Arin HP 120/120 공격력 15
```

- `Player b("Arin", 120, 15);`에서 초기화 목록에 있는 네 멤버는 목록의 값으로 초기화됩니다. 목록에 없는 `m_level`은 기본값 1이 됩니다.
- `Player a;`는 기본 생성자를 부르고, 모든 멤버가 기본값으로 초기화됩니다.

| 멤버의 처음 값이 정해지는 곳 | 우선순위 |
|---|---|
| 생성자의 초기화 목록 | 가장 먼저 따른다 |
| 클래스 안의 멤버 기본값 | 초기화 목록에 없을 때 쓴다 |
| 둘 다 없음 | `int` 같은 기본 타입은 쓰레기 값, `string`은 빈 문자열 |

**`= default`**

`Player() = default;`는 "컴파일러가 만들어 주던 기본 생성자를 그대로 만들어 달라"는 뜻입니다. 11-8에서 생성자를 하나라도 쓰면 컴파일러가 기본 생성자를 만들지 않는다고 했습니다. 이 클래스는 인자 세 개짜리 생성자가 있으므로, `Player() = default;` 줄을 지우면 `Player a;`에서 오류 C2512가 납니다.

컴파일러가 만드는 기본 생성자는 멤버 기본값을 적용하는 일만 합니다. 그래서 `= default`는 모든 멤버에 기본값을 준 클래스에서 씁니다. 기본값이 없는 `int` 멤버가 있으면 그 멤버는 쓰레기 값으로 남습니다.

| 쓰는 법 | 뜻 |
|---|---|
| `Player() = default;` | 컴파일러가 만드는 기본 생성자를 쓴다. 멤버 기본값만 적용한다 |
| `Player() { }` | 빈 기본 생성자를 직접 쓴다. 결과는 위와 같다 |
| `Player() : m_hp(100) { }` | 기본 생성자에서 값을 직접 정한다 |

### 11-11 소멸자

객체가 사라질 때도 자동으로 호출되는 멤버 함수가 있습니다. **소멸자**입니다. 소멸자는 다음 규칙으로 씁니다.

- 이름은 클래스 이름 앞에 `~`를 붙입니다. `Player`의 소멸자는 `~Player()`입니다.
- 반환형도 매개변수도 없습니다. 그래서 오버로딩할 수 없고 클래스에 하나뿐입니다.
- 직접 부르지 않습니다. 객체의 수명이 끝나는 순간 자동으로 호출됩니다.

생성자와 소멸자에 출력문을 넣어 호출되는 시점을 확인합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;

public:
    Player(const string& name)
        : m_name(name)
    {
        cout << "생성자: " << m_name << endl;
    }

    ~Player()
    {
        cout << "소멸자: " << m_name << endl;
    }
};

int main()
{
    cout << "main 시작" << endl;
    {
        Player temp("Slime");
        cout << "블록 안" << endl;
    }
    cout << "블록 밖" << endl;

    Player hero("Arin");
    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
main 시작
생성자: Slime
블록 안
소멸자: Slime
블록 밖
생성자: Arin
main 끝
소멸자: Arin
```

- 지역 객체의 수명은 지역 변수와 같습니다. 선언한 줄에서 만들어지고, 선언된 블록의 닫는 중괄호에서 사라집니다. `temp`의 소멸자는 안쪽 블록이 끝날 때 호출되어 "블록 밖"보다 먼저 출력됩니다.
- `hero`는 `main`의 블록에 속하므로 `return 0;`으로 `main`이 끝날 때 소멸자가 호출됩니다. "main 끝" 다음에 출력됩니다.

**여러 객체가 사라지는 순서**

같은 블록에 객체가 여러 개 있으면 만든 순서의 반대로 사라집니다.

```cpp
int main()
{
    Player a("Arin");
    Player b("Bora");
    Player c("Slime");

    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
생성자: Arin
생성자: Bora
생성자: Slime
main 끝
소멸자: Slime
소멸자: Bora
소멸자: Arin
```

지역 변수는 스택에 차례로 쌓이고, 스택은 나중에 쌓인 것부터 치웁니다. 나중에 만든 객체가 먼저 만든 객체를 쓰고 있을 수 있으므로, 나중에 만든 것부터 정리하는 순서가 안전합니다.

**함수의 지역 객체, 임시 객체, 값으로 받은 매개변수**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;

public:
    Player(const string& name)
        : m_name(name)
    {
        cout << "생성자: " << m_name << endl;
    }

    ~Player()
    {
        cout << "소멸자: " << m_name << endl;
    }
};

void EnterDungeon()
{
    cout << "던전 입장" << endl;
    Player guide("Guide");
    cout << "던전 퇴장" << endl;
}

void Inspect(Player p)
{
    cout << "Inspect 안" << endl;
}

int main()
{
    EnterDungeon();
    cout << "---" << endl;

    Player("Ghost");
    cout << "---" << endl;

    Player hero("Arin");
    Inspect(hero);
    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
던전 입장
생성자: Guide
던전 퇴장
소멸자: Guide
---
생성자: Ghost
소멸자: Ghost
---
생성자: Arin
Inspect 안
소멸자: Arin
main 끝
소멸자: Arin
```

- `guide`는 `EnterDungeon`의 지역 객체이므로 함수가 끝날 때 사라집니다.
- `Player("Ghost");`는 이름 없는 객체를 만드는 문장입니다. 이름이 없는 객체를 **임시 객체**라고 하고, 임시 객체는 그 문장이 끝나는 세미콜론에서 바로 사라집니다. 생성자와 소멸자가 연달아 출력됩니다.
- `Inspect(Player p)`는 객체를 값으로 받습니다. `hero`를 넘기면 매개변수 `p`는 `hero`의 복사본이 되고, 함수가 끝날 때 그 복사본의 소멸자가 호출됩니다. 그래서 "소멸자: Arin"이 두 번 나옵니다. 첫 번째는 복사본 `p`, 두 번째는 `main`의 `hero`입니다.
- 복사본이 만들어질 때 "생성자: Arin"은 출력되지 않았습니다. 객체를 복사해서 만들 때는 우리가 쓴 생성자가 아니라 멤버를 그대로 복사하는 다른 생성자가 호출되기 때문입니다. 복사할 때 호출되는 생성자는 Chapter 22에서 다룹니다.

| 객체의 종류 | 만들어지는 때 | 사라지는 때 |
|---|---|---|
| 지역 객체 | 선언한 줄 | 선언된 블록이 끝날 때 |
| 값으로 받은 매개변수 | 함수가 호출될 때 | 함수가 끝날 때 |
| 임시 객체 | 그 식이 계산될 때 | 그 문장이 끝날 때 |
| 전역 객체 | `main`이 시작되기 전 | `main`이 끝난 뒤 |

소멸자를 쓰지 않은 클래스에는 컴파일러가 아무 일도 하지 않는 소멸자를 만들어 넣습니다. 지금까지의 클래스가 모두 그랬습니다.

### 11-12 소멸자가 정리하는 것

소멸자의 진짜 쓸모는 객체가 쓰던 자원을 돌려주는 것입니다. 생성자에서 `new[]`로 받은 메모리를 소멸자에서 `delete[]`로 돌려주는 클래스를 만듭니다. 라운드마다 점수를 기록하는 점수판입니다.

```cpp
#include <iostream>
using namespace std;

class ScoreBoard
{
private:
    int* m_scores;
    int m_size;

public:
    ScoreBoard(int size)
        : m_scores(new int[size]{}), m_size(size)
    {
        cout << "점수판 " << m_size << "칸 할당" << endl;
    }

    ~ScoreBoard()
    {
        delete[] m_scores;
        cout << "점수판 " << m_size << "칸 해제" << endl;
    }

    void Set(int index, int score)
    {
        if (index < 0 || index >= m_size)
        {
            return;
        }
        m_scores[index] = score;
    }

    int Sum() const
    {
        int sum = 0;

        for (int i = 0; i < m_size; i++)
        {
            sum += m_scores[i];
        }
        return sum;
    }
};

void PlayStage(int rounds)
{
    ScoreBoard board(rounds);

    for (int i = 0; i < rounds; i++)
    {
        board.Set(i, (i + 1) * 100);
    }
    if (rounds > 3)
    {
        cout << "라운드가 너무 많아 중단" << endl;
        return;
    }
    cout << "합계: " << board.Sum() << endl;
}

int main()
{
    PlayStage(3);
    PlayStage(5);
    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
점수판 3칸 할당
합계: 600
점수판 3칸 해제
점수판 5칸 할당
라운드가 너무 많아 중단
점수판 5칸 해제
main 끝
```

- `ScoreBoard board(rounds);`에서 생성자가 `new int[size]{}`로 힙에 배열을 만들고 주소를 `m_scores`에 넣습니다.
- `PlayStage`가 끝나면 지역 객체 `board`의 소멸자가 호출되어 `delete[] m_scores;`가 실행됩니다.
- `PlayStage(5)`는 중간의 `return`으로 함수를 빠져나갑니다. 이 길에서도 소멸자는 호출됩니다. Chapter 10에서 `delete` 앞의 `return` 때문에 생기던 누수가 여기서는 생길 수 없습니다.
- `Set`은 인덱스가 범위를 벗어나면 아무 일도 하지 않습니다. 배열의 크기를 객체가 알고 있으므로 범위 검사도 클래스 안에서 합니다.

```text
스택                              힙
┌──────────────────────┐         ┌─────┬─────┬─────┐
│ board                │         │ 100 │ 200 │ 300 │
│   m_scores  ─────────┼────────▶└─────┴─────┴─────┘
│   m_size    3        │           ▲
└──────────────────────┘           │ 소멸자의 delete[]가 해제
  PlayStage가 끝나면 board가 사라지고, 그때 소멸자가 호출됨
```

`PlayStage` 안에는 `new`도 `delete`도 없습니다. `ScoreBoard`를 쓰는 사람은 메모리를 받고 돌려주는 일을 알 필요가 없고, 해제를 잊을 수도 없습니다. 메모리를 받는 일은 생성자에, 돌려주는 일은 소멸자에 한 번씩만 적혀 있습니다.

`string`과 `vector`가 `delete` 없이도 메모리를 스스로 정리하던 것도 같은 원리입니다. 두 타입 모두 클래스이고, 소멸자에서 자기가 쓰던 힙 메모리를 해제합니다. Chapter 10의 `unique_ptr`도 소멸자에서 `delete`를 호출하는 클래스입니다.

이런 클래스의 객체를 다른 객체에 복사하면 두 객체가 같은 메모리를 가리키게 되어 문제가 생깁니다. 해결 방법은 Chapter 22에서 다룹니다. 그때까지 `ScoreBoard`처럼 포인터를 직접 가진 객체는 복사하지 않고, 함수에는 참조로 넘깁니다.

### 11-13 `new`, `delete`, `unique_ptr`와 객체

Chapter 10에서 `new`는 메모리를 받고 `delete`는 돌려준다고 했습니다. 클래스 객체에서는 한 가지씩 일이 더 있습니다. `new`는 메모리를 받은 뒤 생성자를 호출하고, `delete`는 메모리를 돌려주기 전에 소멸자를 호출합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const string& name, int maxHp, int attack)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
    {
        cout << "생성자: " << m_name << endl;
    }

    ~Player()
    {
        cout << "소멸자: " << m_name << endl;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    cout << "new 전" << endl;
    Player* p = new Player("Bora", 90, 22);
    cout << "new 뒤" << endl;

    p->PrintStatus();

    delete p;
    p = nullptr;
    cout << "delete 뒤" << endl;
    return 0;
}
```

**실행 결과**

```text
new 전
생성자: Bora
new 뒤
Bora HP 90/90 공격력 22
소멸자: Bora
delete 뒤
```

- `new Player("Bora", 90, 22)`의 괄호 안은 생성자에 넘기는 인자입니다. 힙에 `Player` 크기의 메모리를 받고, 그 자리에서 생성자가 실행됩니다.
- 포인터로 멤버 함수를 부를 때는 구조체 포인터와 똑같이 `p->PrintStatus()`라고 씁니다.
- `delete p;`에서 소멸자가 호출되고, 그 다음에 메모리가 해제됩니다. 힙의 객체는 블록이 끝나도 사라지지 않고 `delete`를 만나야 사라집니다.

C의 `malloc`은 메모리만 줄 뿐 생성자를 부르지 않고, `free`는 소멸자를 부르지 않습니다. 클래스 객체를 힙에 만들 때 `malloc`을 쓰면 안 되는 이유입니다.

**`delete`를 잊으면**

`main`에서 `delete`를 빼고 실행합니다.

```cpp
int main()
{
    Player* p = new Player("Bora", 90, 22);

    p->PrintStatus();
    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
생성자: Bora
Bora HP 90/90 공격력 22
main 끝
```

"소멸자: Bora"가 끝까지 나오지 않습니다. 포인터 변수 `p`는 `main`이 끝날 때 사라지지만, `p`가 가리키던 힙의 객체는 아무도 `delete`하지 않았으므로 소멸자가 호출되지 않습니다. Chapter 10의 메모리 누수가 소멸자 로그가 없는 것으로 눈에 보입니다. 소멸자가 파일을 닫거나 다른 메모리를 해제하는 클래스였다면 그 일도 일어나지 않습니다.

**`unique_ptr`에 맡기기**

`make_unique<Player>(...)`의 괄호 안에도 생성자 인자를 그대로 적습니다. `unique_ptr`가 사라질 때 객체의 소멸자가 호출됩니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const string& name, int maxHp, int attack)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
    {
        cout << "생성자: " << m_name << endl;
    }

    ~Player()
    {
        cout << "소멸자: " << m_name << endl;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    cout << "main 시작" << endl;
    {
        unique_ptr<Player> p = make_unique<Player>("Bora", 90, 22);

        p->PrintStatus();
        cout << "블록 끝" << endl;
    }
    cout << "블록 밖" << endl;

    auto q = make_unique<Player>("Arin", 120, 15);

    q.reset();
    cout << "reset 뒤" << endl;
    return 0;
}
```

**실행 결과**

```text
main 시작
생성자: Bora
Bora HP 90/90 공격력 22
블록 끝
소멸자: Bora
블록 밖
생성자: Arin
소멸자: Arin
reset 뒤
```

- 블록이 끝나면 지역 변수 `p`가 사라지고, `unique_ptr`가 자기가 가진 `Player`를 `delete`합니다. 그래서 "블록 끝" 바로 다음에 "소멸자: Bora"가 나옵니다. 코드에는 `delete`가 없습니다.
- `q.reset();`은 그 자리에서 객체를 해제합니다. "reset 뒤"보다 먼저 "소멸자: Arin"이 출력됩니다.

Chapter 10에서는 `unique_ptr`가 메모리를 해제한다는 것을 누수 보고서가 비어 있는 것으로 확인했습니다. 이제 소멸자 로그로 해제되는 순간을 직접 볼 수 있습니다.

| 객체를 만드는 방법 | 생성자가 호출되는 때 | 소멸자가 호출되는 때 |
|---|---|---|
| `Player hero("Arin", 120, 15);` | 선언한 줄 | 블록이 끝날 때 자동으로 |
| `Player* p = new Player("Bora", 90, 22);` | `new`를 실행할 때 | `delete p;`를 실행할 때. 잊으면 호출되지 않는다 |
| `auto p = make_unique<Player>("Bora", 90, 22);` | `make_unique`를 실행할 때 | `p`가 사라지거나 `reset()`할 때 자동으로 |

### 11-14 객체 배열과 `vector`

객체도 배열에 담을 수 있습니다. 원소마다 생성자가 호출되어야 하므로, 중괄호 안에 원소마다 `클래스이름(인자)`를 적습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const string& name, int maxHp, int attack)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
    {
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    Player party[2] = { Player("Arin", 120, 15), Player("Bora", 90, 22) };

    for (int i = 0; i < 2; i++)
    {
        party[i].TakeDamage(40);
        party[i].PrintStatus();
    }
    return 0;
}
```

**실행 결과**

```text
Arin HP 80/120 공격력 15
Bora HP 50/90 공격력 22
```

- `party[i]`가 객체 하나이므로 `party[i].TakeDamage(40)`처럼 점으로 멤버 함수를 부릅니다.
- `Player party[2];`처럼 값을 주지 않으면 원소마다 기본 생성자가 호출됩니다. 이 `Player`에는 기본 생성자가 없으므로 11-8의 오류 C2512가 납니다.

**`vector`에 객체 담기**

개수가 변하는 목록은 `vector`에 담습니다. 넣는 방법은 두 가지입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const string& name, int maxHp, int attack)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
    {
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " 공격력 " << m_attack << endl;
    }
};

int main()
{
    vector<Player> party;

    party.push_back(Player("Arin", 120, 15));
    party.emplace_back("Bora", 90, 22);
    party.emplace_back("Coco", 70, 30);

    for (auto& member : party)
    {
        member.TakeDamage(40);
    }
    for (const auto& member : party)
    {
        member.PrintStatus();
    }
    cout << "인원: " << party.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 80/120 공격력 15
Bora HP 50/90 공격력 22
Coco HP 30/70 공격력 30
인원: 3
```

- `push_back(Player("Arin", 120, 15))`는 임시 객체를 만들어서 `vector`에 넘깁니다.
- `emplace_back("Bora", 90, 22)`는 생성자에 넘길 인자만 받습니다. `vector`가 자기 메모리 안에서 그 인자로 `Player`를 바로 만듭니다.
- 원소를 바꾸는 반복은 `auto&`로, 읽기만 하는 반복은 `const auto&`로 받습니다. `const auto&`로 받은 `member`로는 `const` 멤버 함수인 `PrintStatus`만 부를 수 있습니다.

원소를 `auto`로 받으면 원소의 복사본을 받습니다. 복사본을 바꿔도 `vector` 안의 객체는 그대로입니다.

```cpp
int main()
{
    vector<Player> party;

    party.emplace_back("Arin", 120, 15);
    party.emplace_back("Bora", 90, 22);

    for (auto member : party)
    {
        member.TakeDamage(40);
    }
    for (const auto& member : party)
    {
        member.PrintStatus();
    }
    return 0;
}
```

**실행 결과**

```text
Arin HP 120/120 공격력 15
Bora HP 90/90 공격력 22
```

피해를 입은 것은 반복할 때마다 만들어졌다 사라진 복사본입니다.

**`push_back`과 `emplace_back`의 차이 보기**

생성자와 소멸자에 로그를 넣으면 두 함수의 차이가 보입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Player
{
private:
    string m_name;

public:
    Player(const string& name)
        : m_name(name)
    {
        cout << "생성자: " << m_name << endl;
    }

    ~Player()
    {
        cout << "소멸자: " << m_name << endl;
    }
};

int main()
{
    vector<Player> party;

    party.reserve(2);

    cout << "push_back" << endl;
    party.push_back(Player("Arin"));

    cout << "emplace_back" << endl;
    party.emplace_back("Bora");

    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
push_back
생성자: Arin
소멸자: Arin
emplace_back
생성자: Bora
main 끝
소멸자: Arin
소멸자: Bora
```

- `push_back(Player("Arin"))`은 임시 객체를 만들고, 그것을 `vector` 안에 복사한 뒤, 임시 객체를 없앱니다. "push_back" 아래의 "소멸자: Arin"은 그 임시 객체가 사라진 것입니다.
- `emplace_back("Bora")`는 `vector` 안에 객체를 한 번만 만듭니다. 임시 객체가 없으므로 소멸자 로그도 없습니다.
- `main`이 끝나면 `vector`가 사라지면서 안에 든 객체들의 소멸자를 모두 호출합니다.
- `reserve(2)`는 원소 두 개의 자리를 미리 잡아 둡니다. 이 줄이 없으면 `vector`가 자리를 넓힐 때 원소를 새 자리로 옮기면서 소멸자 로그가 더 찍힙니다.

| | `push_back` | `emplace_back` |
|---|---|---|
| 넘기는 것 | 완성된 객체 | 생성자에 넘길 인자 |
| 호출 | `party.push_back(Player("Arin", 120, 15));` | `party.emplace_back("Arin", 120, 15);` |
| 임시 객체 | 만들어졌다 사라진다 | 없다 |

이미 만들어 둔 객체를 넣을 때는 `push_back`을, 그 자리에서 새로 만들어 넣을 때는 `emplace_back`을 씁니다.

### 11-15 객체를 함수에 넘기기

객체를 함수에 넘기는 규칙은 Chapter 08의 구조체와 같습니다. 값으로 넘기면 복사본이 만들어지고, 참조로 넘기면 원본을 다룹니다. 소멸자 로그로 복사본이 생겼다 사라지는 것을 확인합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;

public:
    Player(const string& name, int hp)
        : m_name(name), m_hp(hp)
    {
    }

    ~Player()
    {
        cout << "소멸자: " << m_name << " HP " << m_hp << endl;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }
};

void HitByValue(Player p)
{
    p.TakeDamage(50);
    cout << "HitByValue 안: ";
    p.PrintStatus();
}

void HitByReference(Player& p)
{
    p.TakeDamage(50);
    cout << "HitByReference 안: ";
    p.PrintStatus();
}

void Show(const Player& p)
{
    cout << "Show: ";
    p.PrintStatus();
}

int main()
{
    Player hero("Arin", 120);

    HitByValue(hero);
    Show(hero);

    HitByReference(hero);
    Show(hero);

    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
HitByValue 안: Arin HP 70
소멸자: Arin HP 70
Show: Arin HP 120
HitByReference 안: Arin HP 70
Show: Arin HP 70
main 끝
소멸자: Arin HP 70
```

- `HitByValue`의 `p`는 `hero`의 복사본입니다. 복사본의 HP가 70이 되고, 함수가 끝날 때 복사본의 소멸자가 호출됩니다. `hero`는 120 그대로입니다.
- `HitByReference`의 `p`는 `hero`의 다른 이름입니다. 복사본이 없으므로 소멸자 로그도 없고, `hero`의 HP가 70이 됩니다.
- `Show`는 `const Player&`로 받아 복사하지 않고 읽기만 합니다. `p.TakeDamage(50);`을 쓰면 11-6의 오류 C2662가 납니다.

| 매개변수 | 복사 | 원본 변경 | 쓰는 때 |
|---|---|---|---|
| `Player p` | 한다 | 못 한다 | 함수 안에서 따로 고쳐 쓸 복사본이 필요할 때 |
| `Player& p` | 안 한다 | 한다 | 원본을 바꾸는 함수 |
| `const Player& p` | 안 한다 | 못 한다 | 읽기만 하는 함수. 객체를 넘길 때의 기본 선택 |

객체에는 `string`이나 `vector` 같은 멤버가 들어 있어 복사하는 데 시간이 걸립니다. 객체를 받는 매개변수는 `const` 참조를 기본으로 하고, 바꿔야 할 때만 `const`를 뺍니다.

**다른 객체를 받는 멤버 함수**

멤버 함수도 다른 객체를 매개변수로 받을 수 있습니다. 플레이어가 몬스터를 공격하는 `Attack`을 만듭니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Monster
{
private:
    string m_name;
    int m_hp;

public:
    Monster(const string& name, int hp)
        : m_name(name), m_hp(hp)
    {
    }

    string GetName() const
    {
        return m_name;
    }

    bool IsAlive() const
    {
        return m_hp > 0;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }
};

class Player
{
private:
    string m_name;
    int m_attack;

public:
    Player(const string& name, int attack)
        : m_name(name), m_attack(attack)
    {
    }

    void Attack(Monster& target) const
    {
        cout << m_name << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
        target.TakeDamage(m_attack);
    }

    bool IsStrongerThan(const Player& other) const
    {
        return m_attack > other.m_attack;
    }
};

int main()
{
    Player hero("Arin", 15);
    Player rival("Bora", 22);
    Monster slime("Slime", 30);

    hero.Attack(slime);
    slime.PrintStatus();

    rival.Attack(slime);
    slime.PrintStatus();

    cout << "Slime 생존: " << boolalpha << slime.IsAlive() << endl;
    cout << "Arin이 Bora보다 강한가: " << hero.IsStrongerThan(rival) << endl;
    return 0;
}
```

**실행 결과**

```text
Arin의 공격! Slime에게 15 피해
Slime HP 15
Bora의 공격! Slime에게 22 피해
Slime HP 0
Slime 생존: false
Arin이 Bora보다 강한가: false
```

`void Attack(Monster& target) const`에는 `const`와 참조가 함께 있습니다. 각각 가리키는 대상이 다릅니다.

```text
void Attack(Monster& target) const
            │                 └─ 공격하는 쪽(this가 가리키는 Player)은 바뀌지 않는다
            └─────────────────── 맞는 쪽 target은 원본이 바뀐다. 그래서 const가 없는 참조
```

- `hero.Attack(slime)`에서 `this`는 `hero`이고 `target`은 `slime`입니다. `m_name`, `m_attack`은 `hero`의 것입니다.
- `Player`의 멤버 함수는 `Monster`의 `private` 멤버 `m_hp`를 직접 바꿀 수 없습니다. `target.TakeDamage(m_attack)`으로 요청합니다. HP가 0 아래로 내려가지 않게 하는 일은 `Monster`가 스스로 합니다.
- `IsStrongerThan`은 `other.m_attack`을 직접 읽습니다. `other`는 다른 객체이지만 같은 `Player` 클래스입니다. `private`은 객체 단위가 아니라 클래스 단위의 규칙이라서, `Player`의 멤버 함수는 어느 `Player` 객체의 `private` 멤버든 쓸 수 있습니다.

### 11-16 `static` 멤버

지금까지의 멤버 변수는 객체마다 하나씩 있었습니다. "지금 살아 있는 몬스터가 모두 몇 마리인가" 같은 값은 어느 한 객체의 것이 아니라 클래스 전체의 것입니다. 멤버 변수 앞에 `static`을 붙이면 객체가 몇 개든 프로그램에 하나만 있고, 모든 객체가 함께 쓰는 변수가 됩니다. `static`을 붙인 멤버를 **정적 멤버**라고 합니다. 이 과정은 정적 멤버 변수 이름 앞에 `s_`를 붙입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Monster
{
private:
    static int s_count;

    string m_name;

public:
    Monster(const string& name)
        : m_name(name)
    {
        s_count++;
    }

    ~Monster()
    {
        s_count--;
    }

    static int GetCount()
    {
        return s_count;
    }
};

int Monster::s_count = 0;

int main()
{
    cout << "처음: " << Monster::GetCount() << endl;

    Monster slime("Slime");
    Monster goblin("Goblin");
    cout << "둘을 만든 뒤: " << Monster::GetCount() << endl;

    {
        Monster orc("Orc");
        cout << "블록 안: " << Monster::GetCount() << endl;
    }
    cout << "블록 밖: " << Monster::GetCount() << endl;
    return 0;
}
```

**실행 결과**

```text
처음: 0
둘을 만든 뒤: 2
블록 안: 3
블록 밖: 2
```

```text
   slime             goblin            orc
┌───────────┐     ┌───────────┐     ┌───────────┐
│ m_name    │     │ m_name    │     │ m_name    │     객체마다 하나씩
│ "Slime"   │     │ "Goblin"  │     │ "Orc"     │
└───────────┘     └───────────┘     └───────────┘
       │                │                 │
       └────────────────┼─────────────────┘
                        ▼
              ┌───────────────────┐
              │ Monster::s_count  │                   클래스에 하나
              └───────────────────┘
```

이 코드에는 정적 멤버를 쓰는 규칙이 네 가지 들어 있습니다.

- **선언**: 클래스 안의 `static int s_count;`는 "이런 정적 멤버 변수가 있다"는 선언입니다.
- **정의**: 변수가 실제로 자리를 잡는 정의는 클래스 밖에 한 번 씁니다. `int Monster::s_count = 0;`에서 `Monster::`는 "`Monster` 클래스에 속한"이라는 뜻이고, `::`는 Chapter 01에서 `std::cout`에 쓴 범위 지정 연산자입니다. 정의에는 `static`을 다시 붙이지 않습니다. `private` 멤버여도 이 정의는 쓸 수 있습니다.
- **정적 멤버 함수**: `static int GetCount()`처럼 멤버 함수에도 `static`을 붙일 수 있습니다. 정적 멤버 함수는 객체 없이 `Monster::GetCount()`처럼 `클래스이름::함수이름`으로 부릅니다. "처음: 0"을 출력할 때는 `Monster` 객체가 하나도 없습니다.
- **수명**: 정적 멤버 변수는 전역 변수처럼 프로그램이 시작될 때 만들어져 끝날 때까지 있습니다. 객체가 사라져도 남아 있으므로 소멸자에서 줄인 값이 유지됩니다.

정적 멤버 변수는 객체 안에 들어 있지 않으므로 `sizeof(Monster)`에도 포함되지 않습니다.

**정의를 빼먹으면**

클래스 밖의 정의 줄을 빼면 컴파일은 되고 링크에서 실패합니다.

```cpp
#include <iostream>
using namespace std;

class Monster
{
private:
    static int s_count;

public:
    Monster()
    {
        s_count++;
    }

    static int GetCount()
    {
        return s_count;
    }
};

int main()
{
    Monster slime;

    cout << Monster::GetCount() << endl;
    return 0;
}
```

**빌드 결과**

```text
error LNK2019: "private: static int Monster::s_count" (?s_count@Monster@@0HA)"public: __cdecl Monster::Monster(void)" (??0Monster@@QEAA@XZ) 함수에서 참조되는 확인할 수 없는 외부 기호
fatal error LNK1120: 1개의 확인할 수 없는 외부 참조입니다.
```

LNK로 시작하는 오류는 링커가 내는 오류입니다. 클래스 안의 선언만 보고 컴파일은 통과했지만, 링커가 `Monster::s_count`의 실제 자리를 찾지 못했습니다. 메시지는 생성자 `Monster::Monster`가 쓰는 `Monster::s_count`를 찾을 수 없다는 뜻이고, 괄호 안의 `?s_count@Monster@@0HA`는 링커가 내부에서 쓰는 이름입니다. `int Monster::s_count = 0;`을 클래스 정의 아래에 추가하면 해결됩니다.

**정적 멤버 함수에는 `this`가 없다**

정적 멤버 함수는 객체 없이 호출되므로 `this`가 없습니다. 그래서 객체마다 있는 멤버 변수를 쓸 수 없습니다.

```cpp
#include <iostream>
using namespace std;

class Monster
{
private:
    static int s_count;

    int m_hp = 30;

public:
    static int GetCount()
    {
        return s_count + m_hp;
    }
};

int Monster::s_count = 0;

int main()
{
    cout << Monster::GetCount() << endl;
    return 0;
}
```

**빌드 결과**

```text
error C2597: 비정적 멤버 'Monster::m_hp'에 대한 참조가 잘못되었습니다.
```

`Monster::GetCount()`를 부를 때는 대상 객체가 없으므로 `m_hp`가 누구의 HP인지 정할 수 없습니다. 반대 방향은 괜찮습니다. 보통 멤버 함수와 생성자, 소멸자는 정적 멤버를 자유롭게 씁니다.

| | 보통 멤버 | 정적 멤버 |
|---|---|---|
| 변수의 개수 | 객체마다 하나 | 클래스에 하나 |
| 변수의 정의 | 객체를 만들 때 함께 | 클래스 밖에 한 번 `int Monster::s_count = 0;` |
| 함수를 부르는 법 | `slime.PrintStatus()` | `Monster::GetCount()` |
| 함수 안의 `this` | 있다 | 없다 |
| 함수 안에서 쓸 수 있는 멤버 | 보통 멤버와 정적 멤버 | 정적 멤버만 |

C에서는 이런 값을 전역 변수 `int monster_count;`로 두었습니다. 정적 멤버 변수는 전역 변수와 수명이 같지만, 클래스에 속하므로 이름이 겹칠 일이 없고 `private`으로 감출 수 있습니다. 위 코드에서 개수를 바꿀 수 있는 것은 `Monster`의 생성자와 소멸자뿐입니다.

### 11-17 클래스 밖 정의와 `Player.h`/`Player.cpp` 나누기

멤버 함수가 많아지면 클래스 정의가 길어져 어떤 멤버가 있는지 한눈에 보이지 않습니다. 클래스 안에는 멤버 함수의 선언만 두고, 본문은 클래스 밖에 정의할 수 있습니다. 밖에서 정의할 때는 함수 이름 앞에 `클래스이름::`을 붙입니다.

```text
void  Player::TakeDamage(int amount)
 │      │          │
 │      │          └─ 함수 이름
 │      └──────────── Player 클래스에 속한 함수라는 표시
 └─────────────────── 반환형
```

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;

public:
    Player(const string& name, int maxHp);

    void TakeDamage(int amount);
    bool IsAlive() const;
    void PrintStatus() const;
};

Player::Player(const string& name, int maxHp)
    : m_name(name), m_hp(maxHp), m_maxHp(maxHp)
{
}

void Player::TakeDamage(int amount)
{
    m_hp -= amount;
    if (m_hp < 0)
    {
        m_hp = 0;
    }
}

bool Player::IsAlive() const
{
    return m_hp > 0;
}

void Player::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
}

int main()
{
    Player hero("Arin", 120);

    hero.TakeDamage(30);
    hero.PrintStatus();
    cout << "생존: " << boolalpha << hero.IsAlive() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 90/120
생존: true
```

- 클래스 안의 `void TakeDamage(int amount);`는 C의 함수 원형과 같은 선언입니다. 본문 대신 세미콜론으로 끝납니다.
- 클래스 밖의 `void Player::TakeDamage(int amount) { ... }`가 정의입니다. `Player::`가 붙었으므로 본문에서 `m_hp` 같은 멤버를 이름만으로 쓸 수 있습니다.
- 생성자는 반환형이 없으므로 `Player::Player(...)`로 씁니다. 앞의 `Player`는 클래스 이름, 뒤의 `Player`는 생성자 이름입니다. 초기화 목록은 정의 쪽에 적습니다.
- `const`는 선언과 정의 양쪽에 모두 적습니다.

선언과 정의에 적는 것을 정리하면 다음과 같습니다.

| 항목 | 클래스 안의 선언 | 클래스 밖의 정의 |
|---|---|---|
| `클래스이름::` | 적지 않는다 | 적는다 |
| 뒤에 붙는 `const` | 적는다 | 적는다 |
| 초기화 목록 | 적지 않는다 | 적는다 |
| 기본 인자 `= 100` | 적는다 | 적지 않는다 |
| `static` | 적는다 | 적지 않는다 |

**`Player::`를 빼먹으면**

```cpp
#include <iostream>
using namespace std;

class Player
{
private:
    int m_hp = 100;

public:
    void TakeDamage(int amount);
};

void TakeDamage(int amount)
{
    m_hp -= amount;
}

int main()
{
    Player hero;

    hero.TakeDamage(30);
    return 0;
}
```

**빌드 결과**

```text
error C2065: 'm_hp': 선언되지 않은 식별자입니다.
```

`Player::`가 없는 `void TakeDamage(int amount)`는 `Player`와 상관없는 보통 함수입니다. 보통 함수에는 `this`가 없으므로 `m_hp`라는 이름을 찾지 못합니다.

**`Player.h`와 `Player.cpp`로 나누기**

선언과 정의를 나누었으므로 C에서 `.h`와 `.c`로 나누던 것과 같은 방식으로 파일을 나눌 수 있습니다. 클래스 정의는 헤더 파일에, 멤버 함수의 정의는 소스 파일에 둡니다. 파일 이름은 클래스 이름을 따릅니다.

| 파일 | 들어가는 것 |
|---|---|
| `Player.h` | `#pragma once`, 클래스 정의. 멤버 변수와 멤버 함수의 선언 |
| `Player.cpp` | `#include "Player.h"`, 멤버 함수의 정의 |
| `main.cpp` | `#include "Player.h"`, `main` 함수 |

Visual Studio에서 파일을 추가하는 순서입니다.

1. 메뉴에서 **프로젝트 → 새 항목 추가**를 누릅니다. 단축키는 `Ctrl + Shift + A`입니다.
2. 목록에서 **헤더 파일(.h)**을 고르고 이름에 `Player.h`를 입력한 뒤 **추가**를 누릅니다.
3. 같은 방법으로 **프로젝트 → 새 항목 추가**에서 **C++ 파일(.cpp)**을 고르고 이름에 `Player.cpp`를 입력해 추가합니다.
4. 솔루션 탐색기의 **헤더 파일** 아래에 `Player.h`가, **소스 파일** 아래에 `Player.cpp`가 보이는지 확인합니다.
5. `main` 함수가 든 소스 파일은 그대로 씁니다. 이 과정에서는 그 파일을 `main.cpp`라고 부릅니다. 솔루션 탐색기에서 파일을 고르고 `F2`를 누르면 이름을 `main.cpp`로 바꿀 수 있습니다.

   ![솔루션 탐색기의 소스 파일 아래 main.cpp와 Player.cpp, 헤더 파일 아래 Player.h가 보이는 화면](./img/11-split-01-solution-explorer.png)

**프로젝트 → 클래스 추가**를 쓰면 클래스 이름 하나로 `.h`와 `.cpp`를 한꺼번에 만들 수도 있습니다.

세 파일의 내용입니다. 코드 블록 첫 줄의 주석이 파일 이름입니다.

```cpp
// Player.h
#pragma once
#include <string>

class Player
{
private:
    std::string m_name;
    int m_hp;
    int m_maxHp;

public:
    Player(const std::string& name, int maxHp = 100);

    void TakeDamage(int amount);
    bool IsAlive() const;
    void PrintStatus() const;
};
```

```cpp
// Player.cpp
#include <iostream>
#include "Player.h"
using namespace std;

Player::Player(const string& name, int maxHp)
    : m_name(name), m_hp(maxHp), m_maxHp(maxHp)
{
}

void Player::TakeDamage(int amount)
{
    m_hp -= amount;
    if (m_hp < 0)
    {
        m_hp = 0;
    }
}

bool Player::IsAlive() const
{
    return m_hp > 0;
}

void Player::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
}
```

```cpp
// main.cpp
#include <iostream>
#include "Player.h"
using namespace std;

int main()
{
    Player hero("Arin", 120);
    Player rookie("Bora");

    hero.TakeDamage(30);
    hero.PrintStatus();
    rookie.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 90/120
Bora HP 100/100
```

- `Player.h`의 첫 줄 `#pragma once`는 C에서 쓰던 것과 같습니다. 한 소스 파일에 이 헤더가 두 번 포함되어도 한 번만 읽게 합니다. 클래스 정의가 두 번 읽히면 재정의 오류가 납니다.
- `Player.h`는 `string`을 쓰므로 `<string>`을 포함합니다. 헤더는 자기가 쓰는 타입의 헤더를 스스로 포함합니다.
- 헤더에는 `using namespace std;`를 쓰지 않고 `std::string`이라고 적습니다. 헤더에 쓴 `using namespace std;`는 그 헤더를 포함하는 모든 파일에 적용되어 버립니다. 자세한 이유는 Chapter 24에서 다룹니다.
- `Player.cpp`와 `main.cpp`는 `#include "Player.h"`로 클래스 정의를 가져옵니다. 직접 만든 헤더는 큰따옴표로 포함합니다.
- 기본 인자 `int maxHp = 100`은 헤더의 선언에만 있습니다. `main.cpp`는 헤더만 보고 컴파일되므로 기본 인자는 헤더에 있어야 합니다.
- 정적 멤버 변수가 있다면 그 정의 `int Monster::s_count = 0;`은 `.cpp` 파일에 둡니다. 헤더에 두면 그 헤더를 포함한 소스 파일마다 같은 변수가 정의되어 링크 오류가 납니다.

빌드되는 과정은 C에서 여러 파일을 다룰 때와 같습니다.

```text
Player.h ──┬─ #include ─▶ Player.cpp ── 컴파일 ─▶ Player.obj ─┐
           │                                                  ├─ 링크 ─▶ 실행 파일
           └─ #include ─▶ main.cpp   ── 컴파일 ─▶ main.obj   ─┘
```

- `main.cpp`를 컴파일할 때 컴파일러는 `Player.h`의 선언만 보고 `hero.TakeDamage(30)`이 올바른 호출인지 검사합니다. 본문은 몰라도 됩니다.
- `TakeDamage`의 본문은 `Player.obj`에 있고, 링커가 `main.obj`의 호출과 연결합니다.
- `Player`를 쓰려는 사람은 `Player.h`만 읽으면 됩니다. 헤더에는 무엇을 할 수 있는지가, 소스 파일에는 어떻게 하는지가 있습니다.

### 11-18 종합: `Player`와 `Monster` 1:1 전투

`Player`와 `Monster`를 각각 헤더와 소스 파일로 나누고, `main.cpp`에서 한 턴씩 주고받는 전투를 만듭니다. 파일은 다섯 개입니다.

| 파일 | 내용 |
|---|---|
| `Monster.h`, `Monster.cpp` | `Monster` 클래스. 살아 있는 몬스터 수를 세는 정적 멤버 |
| `Player.h`, `Player.cpp` | `Player` 클래스. 몬스터를 공격하는 `Attack` |
| `main.cpp` | 전투 루프 |

```cpp
// Monster.h
#pragma once
#include <string>

class Monster
{
private:
    static int s_count;

    std::string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Monster(const std::string& name, int maxHp, int attack);
    ~Monster();

    static int GetCount();

    std::string GetName() const;
    int GetAttack() const;
    bool IsAlive() const;
    void TakeDamage(int amount);
    void PrintStatus() const;
};
```

```cpp
// Monster.cpp
#include <iostream>
#include "Monster.h"
using namespace std;

int Monster::s_count = 0;

Monster::Monster(const string& name, int maxHp, int attack)
    : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
{
    s_count++;
}

Monster::~Monster()
{
    s_count--;
}

int Monster::GetCount()
{
    return s_count;
}

string Monster::GetName() const
{
    return m_name;
}

int Monster::GetAttack() const
{
    return m_attack;
}

bool Monster::IsAlive() const
{
    return m_hp > 0;
}

void Monster::TakeDamage(int amount)
{
    m_hp -= amount;
    if (m_hp < 0)
    {
        m_hp = 0;
    }
}

void Monster::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
}
```

```cpp
// Player.h
#pragma once
#include <string>
#include "Monster.h"

class Player
{
private:
    std::string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;

public:
    Player(const std::string& name, int maxHp, int attack);

    std::string GetName() const;
    bool IsAlive() const;
    void TakeDamage(int amount);
    void Attack(Monster& target) const;
    void PrintStatus() const;
};
```

```cpp
// Player.cpp
#include <iostream>
#include "Player.h"
using namespace std;

Player::Player(const string& name, int maxHp, int attack)
    : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_attack(attack)
{
}

string Player::GetName() const
{
    return m_name;
}

bool Player::IsAlive() const
{
    return m_hp > 0;
}

void Player::TakeDamage(int amount)
{
    m_hp -= amount;
    if (m_hp < 0)
    {
        m_hp = 0;
    }
}

void Player::Attack(Monster& target) const
{
    cout << m_name << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
    target.TakeDamage(m_attack);
}

void Player::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
}
```

```cpp
// main.cpp
#include <iostream>
#include <memory>
#include "Monster.h"
#include "Player.h"
using namespace std;

void MonsterTurn(const Monster& monster, Player& target)
{
    cout << monster.GetName() << "의 공격! " << target.GetName() << "에게 ";
    cout << monster.GetAttack() << " 피해" << endl;
    target.TakeDamage(monster.GetAttack());
}

int main()
{
    Player hero("Arin", 120, 15);
    unique_ptr<Monster> orc = make_unique<Monster>("Orc", 80, 12);
    int turn = 1;

    cout << "필드의 몬스터: " << Monster::GetCount() << endl;

    while (hero.IsAlive() && orc->IsAlive())
    {
        cout << "[" << turn << "턴]" << endl;
        hero.Attack(*orc);
        if (orc->IsAlive())
        {
            MonsterTurn(*orc, hero);
        }
        hero.PrintStatus();
        orc->PrintStatus();
        turn++;
    }

    if (hero.IsAlive())
    {
        cout << hero.GetName() << "의 승리!" << endl;
    }
    else
    {
        cout << orc->GetName() << "의 승리..." << endl;
    }

    orc.reset();
    cout << "필드의 몬스터: " << Monster::GetCount() << endl;
    return 0;
}
```

**실행 결과**

```text
필드의 몬스터: 1
[1턴]
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해
Arin HP 108/120
Orc HP 65/80
[2턴]
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해
Arin HP 96/120
Orc HP 50/80
[3턴]
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해
Arin HP 84/120
Orc HP 35/80
[4턴]
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해
Arin HP 72/120
Orc HP 20/80
[5턴]
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해
Arin HP 60/120
Orc HP 5/80
[6턴]
Arin의 공격! Orc에게 15 피해
Arin HP 60/120
Orc HP 0/80
Arin의 승리!
필드의 몬스터: 0
```

이 프로그램에 쓰인 문법입니다.

| 코드 | 쓰인 것 |
|---|---|
| `private:` 멤버 변수와 `m_` 이름 | 11-4의 접근 지정자 |
| `IsAlive`, `TakeDamage` | 11-5의 캡슐화. HP는 0 아래로 내려가지 않는다 |
| `GetName() const`, `Attack(Monster& target) const` | 11-6의 `const` 멤버 함수 |
| `Monster::Monster(...) : m_name(name), ...` | 11-7의 생성자와 11-9의 초기화 목록 |
| `Monster::~Monster()` | 11-11의 소멸자 |
| `make_unique<Monster>("Orc", 80, 12)`, `orc.reset()` | 11-13의 `unique_ptr`와 객체 |
| `hero.Attack(*orc)`, `MonsterTurn(*orc, hero)` | 11-15의 객체를 참조로 넘기기 |
| `s_count`, `Monster::GetCount()` | 11-16의 정적 멤버 |
| `Monster.h`, `Monster.cpp`, `Player.h`, `Player.cpp` | 11-17의 파일 나누기 |

- `Player.h`는 `Attack`의 매개변수에 `Monster`를 쓰므로 `"Monster.h"`를 포함합니다. `main.cpp`가 `Monster.h`를 직접 한 번, `Player.h`를 통해 한 번 포함하지만 `#pragma once` 덕분에 한 번만 읽힙니다.
- `orc`는 `unique_ptr<Monster>`이므로 참조를 받는 함수에는 `*orc`로 객체를 넘깁니다.
- 6턴에서 오크의 HP가 0이 되면 `if (orc->IsAlive())`가 거짓이 되어 오크는 반격하지 못합니다.
- `orc.reset();`에서 `Monster`의 소멸자가 호출되어 `s_count`가 0으로 돌아갑니다.
- 몬스터의 공격은 `Monster`의 멤버 함수가 아니라 `main.cpp`의 보통 함수 `MonsterTurn`으로 만들었습니다. `Monster`에 `Attack(Player& target)`을 넣으면 `Monster.h`는 `Player.h`를, `Player.h`는 `Monster.h`를 포함해야 해서 두 헤더가 서로를 포함하게 됩니다. 서로를 포함하는 헤더를 푸는 방법은 Chapter 24에서 다룹니다.

`Player`와 `Monster`에는 이름, HP, `IsAlive`, `TakeDamage`, `PrintStatus`가 똑같이 들어 있습니다. 공통 부분을 물려받는 상속은 Chapter 13에서 다룹니다.

## 연습문제

모든 문제는 C++17로 설정한 프로젝트에서 풉니다. 입력이 없는 문제는 `main` 안에 값을 직접 적습니다.

### 쉬움

#### 1. 멤버 함수 넣기

멤버 변수 `name`, `hp`를 가진 구조체 `Monster`에 상태를 한 줄로 출력하는 멤버 함수 `PrintStatus`를 넣으세요. `Slime` HP 30과 `Goblin` HP 45를 만들어 각각 출력합니다.

**입력 예**

없음

**출력 예**

```text
Slime HP 30
Goblin HP 45
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;

    void PrintStatus()
    {
        cout << name << " HP " << hp << endl;
    }
};

int main()
{
    Monster slime{"Slime", 30};
    Monster goblin{"Goblin", 45};

    slime.PrintStatus();
    goblin.PrintStatus();
    return 0;
}
```

멤버 함수 안의 `name`과 `hp`는 점 앞에 적은 객체의 멤버입니다.

</details>

#### 2. `private` 멤버와 getter

클래스 `Monster`를 만드세요. 멤버 변수 `m_name`, `m_hp`는 `private`이고, 값을 넣는 `Init(const string& name, int hp)`와 getter `GetName`, `GetHp`는 `public`입니다. `main`에서는 getter만 써서 출력합니다.

**입력 예**

없음

**출력 예**

```text
Goblin HP 45
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Monster
{
private:
    string m_name;
    int m_hp;

public:
    void Init(const string& name, int hp)
    {
        m_name = name;
        m_hp = hp;
    }

    string GetName()
    {
        return m_name;
    }

    int GetHp()
    {
        return m_hp;
    }
};

int main()
{
    Monster goblin;

    goblin.Init("Goblin", 45);
    cout << goblin.GetName() << " HP " << goblin.GetHp() << endl;
    return 0;
}
```

`main`에서 `goblin.m_hp`라고 쓰면 오류 C2248이 납니다.

</details>

#### 3. `const` 붙이기

아래 프로그램은 오류 C2662가 나서 빌드되지 않습니다. `PrintItem`과 `main`은 그대로 두고 클래스만 고쳐서 빌드되게 하세요.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
private:
    string m_name = "Potion";
    int m_price = 50;

public:
    string GetName()
    {
        return m_name;
    }

    int GetPrice()
    {
        return m_price;
    }
};

void PrintItem(const Item& item)
{
    cout << item.GetName() << " " << item.GetPrice() << "G" << endl;
}

int main()
{
    Item potion;

    PrintItem(potion);
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Potion 50G
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
private:
    string m_name = "Potion";
    int m_price = 50;

public:
    string GetName() const
    {
        return m_name;
    }

    int GetPrice() const
    {
        return m_price;
    }
};

void PrintItem(const Item& item)
{
    cout << item.GetName() << " " << item.GetPrice() << "G" << endl;
}

int main()
{
    Item potion;

    PrintItem(potion);
    return 0;
}
```

`item`은 `const Item&`이므로 `const` 멤버 함수만 부를 수 있습니다. 두 getter는 멤버를 읽기만 하므로 `const`를 붙입니다.

</details>

#### 4. 초기화 목록으로 바꾸기

아래 클래스에서 번호 `m_id`는 만든 뒤에 바뀌면 안 됩니다. `m_id`를 `const int`로 바꾸고, 생성자를 멤버 초기화 목록으로 고쳐서 빌드되게 하세요.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Monster
{
private:
    int m_id;
    string m_name;
    int m_hp;

public:
    Monster(int id, const string& name, int hp)
    {
        m_id = id;
        m_name = name;
        m_hp = hp;
    }

    void PrintStatus() const
    {
        cout << "#" << m_id << " " << m_name << " HP " << m_hp << endl;
    }
};

int main()
{
    Monster goblin(7, "Goblin", 45);

    goblin.PrintStatus();
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
#7 Goblin HP 45
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Monster
{
private:
    const int m_id;
    string m_name;
    int m_hp;

public:
    Monster(int id, const string& name, int hp)
        : m_id(id), m_name(name), m_hp(hp)
    {
    }

    void PrintStatus() const
    {
        cout << "#" << m_id << " " << m_name << " HP " << m_hp << endl;
    }
};

int main()
{
    Monster goblin(7, "Goblin", 45);

    goblin.PrintStatus();
    return 0;
}
```

`const` 멤버는 대입할 수 없으므로 초기화 목록에서만 값을 줄 수 있습니다. 목록은 멤버를 선언한 순서대로 적습니다.

</details>

#### 5. 만든 개수 세기

클래스 `Item`에 지금까지 만들어진 아이템의 수를 세는 정적 멤버 변수 `s_created`와 그 값을 돌려주는 정적 멤버 함수 `GetCreated`를 넣으세요. 생성자에서만 1 늘리고, 객체가 사라져도 줄이지 않습니다. 객체를 만들기 전, 둘을 만든 뒤, 안쪽 블록에서 하나를 더 만든 뒤, 블록 밖에서 값을 출력합니다.

**입력 예**

없음

**출력 예**

```text
처음: 0
둘을 만든 뒤: 2
블록 안: 3
블록 밖: 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
private:
    static int s_created;

    string m_name;

public:
    Item(const string& name)
        : m_name(name)
    {
        s_created++;
    }

    static int GetCreated()
    {
        return s_created;
    }
};

int Item::s_created = 0;

int main()
{
    cout << "처음: " << Item::GetCreated() << endl;

    Item potion("Potion");
    Item elixir("Elixir");
    cout << "둘을 만든 뒤: " << Item::GetCreated() << endl;

    {
        Item sword("Sword");
        cout << "블록 안: " << Item::GetCreated() << endl;
    }
    cout << "블록 밖: " << Item::GetCreated() << endl;
    return 0;
}
```

정적 멤버 변수는 클래스 밖에 `int Item::s_created = 0;`으로 한 번 정의합니다. 소멸자에서 줄이지 않으므로 `sword`가 사라진 뒤에도 3입니다.

</details>

### 보통

#### 6. 개수가 음수가 되지 않는 아이템

클래스 `Item`을 만드세요. 이름과 개수를 생성자로 받고, 개수는 `private`입니다. 생성자에 음수 개수가 들어오면 0개로 시작합니다.

- `void Add(int amount)`: 개수를 늘립니다. `amount`가 음수면 아무것도 바꾸지 않습니다.
- `bool Remove(int amount)`: 개수가 충분하면 줄이고 `true`를, 모자라거나 `amount`가 음수면 아무것도 바꾸지 않고 `false`를 돌려줍니다.
- `int GetCount() const`, `void Print() const`

`Potion` 3개로 시작해 2개 사용, 5개 사용, 4개 추가를 차례로 하고 아래처럼 출력합니다.

**입력 예**

없음

**출력 예**

```text
Potion x3
2개 사용: 성공, 남은 개수 1
5개 사용: 실패, 남은 개수 1
4개 추가, 남은 개수 5
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
private:
    string m_name;
    int m_count;

public:
    Item(const string& name, int count)
        : m_name(name), m_count(count)
    {
        if (m_count < 0)
        {
            m_count = 0;
        }
    }

    void Add(int amount)
    {
        if (amount < 0)
        {
            return;
        }
        m_count += amount;
    }

    bool Remove(int amount)
    {
        if (amount < 0 || amount > m_count)
        {
            return false;
        }
        m_count -= amount;
        return true;
    }

    int GetCount() const
    {
        return m_count;
    }

    void Print() const
    {
        cout << m_name << " x" << m_count << endl;
    }
};

void TryRemove(Item& item, int amount)
{
    cout << amount << "개 사용: ";
    if (item.Remove(amount))
    {
        cout << "성공";
    }
    else
    {
        cout << "실패";
    }
    cout << ", 남은 개수 " << item.GetCount() << endl;
}

int main()
{
    Item potion("Potion", 3);

    potion.Print();
    TryRemove(potion, 2);
    TryRemove(potion, 5);

    potion.Add(4);
    cout << "4개 추가, 남은 개수 " << potion.GetCount() << endl;
    return 0;
}
```

`m_count`를 바꾸는 곳은 생성자, `Add`, `Remove` 셋뿐이고, 셋 모두 음수가 되는 경우를 먼저 걸러 냅니다. 생성자는 음수를 0으로 바꾸고, `Add`는 음수를 무시하고, `Remove`는 음수이거나 모자란 경우 `false`를 돌려줍니다. 그래서 개수는 음수가 될 수 없습니다. `TryRemove`는 아이템을 바꾸므로 `Item&`로 받습니다.

</details>

#### 7. 인벤토리 클래스

아이템 이름과 개수를 묶은 구조체 `ItemStack`과, `vector<ItemStack>`을 `private` 멤버로 가진 클래스 `Inventory`를 만드세요.

- `void Add(const string& name, int count)`: 같은 이름이 있으면 개수를 더하고, 없으면 새 칸을 추가합니다.
- `bool Use(const string& name)`: 그 아이템을 1개 줄이고 `true`를 돌려줍니다. 개수가 0이 되면 칸을 지웁니다. 없는 아이템이면 `false`입니다.
- `void Print() const`: `[인벤토리]` 아래에 한 줄에 하나씩 출력합니다.

`Potion` 2개, `Elixir` 1개, `Potion` 1개를 차례로 넣어 출력하고, `Elixir` 사용 두 번과 `Potion` 사용 한 번의 결과를 출력한 뒤 다시 인벤토리를 출력합니다.

**입력 예**

없음

**출력 예**

```text
[인벤토리]
Potion x3
Elixir x1
Elixir 사용: 성공
Elixir 사용: 실패
Potion 사용: 성공
[인벤토리]
Potion x2
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct ItemStack
{
    string name;
    int count;
};

class Inventory
{
private:
    vector<ItemStack> m_items;

    int FindIndex(const string& name) const
    {
        for (size_t i = 0; i < m_items.size(); i++)
        {
            if (m_items[i].name == name)
            {
                return static_cast<int>(i);
            }
        }
        return -1;
    }

public:
    void Add(const string& name, int count)
    {
        int index = FindIndex(name);

        if (index == -1)
        {
            m_items.push_back(ItemStack{name, count});
        }
        else
        {
            m_items[index].count += count;
        }
    }

    bool Use(const string& name)
    {
        int index = FindIndex(name);

        if (index == -1)
        {
            return false;
        }
        m_items[index].count--;
        if (m_items[index].count == 0)
        {
            m_items.erase(m_items.begin() + index);
        }
        return true;
    }

    void Print() const
    {
        cout << "[인벤토리]" << endl;
        for (const auto& item : m_items)
        {
            cout << item.name << " x" << item.count << endl;
        }
    }
};

void TryUse(Inventory& inventory, const string& name)
{
    cout << name << " 사용: ";
    if (inventory.Use(name))
    {
        cout << "성공" << endl;
    }
    else
    {
        cout << "실패" << endl;
    }
}

int main()
{
    Inventory inventory;

    inventory.Add("Potion", 2);
    inventory.Add("Elixir", 1);
    inventory.Add("Potion", 1);
    inventory.Print();

    TryUse(inventory, "Elixir");
    TryUse(inventory, "Elixir");
    TryUse(inventory, "Potion");
    inventory.Print();
    return 0;
}
```

- `ItemStack`은 공개된 데이터 묶음이라 `struct`이고, `Inventory`는 `vector`를 감추고 동작만 여는 `class`입니다.
- `FindIndex`는 클래스 안에서만 쓰는 도우미라 `private`에 두었습니다. 멤버를 바꾸지 않으므로 `const`이고, 그래서 `const` 멤버 함수에서도 부를 수 있습니다.
- 밖에서는 `vector`에 직접 손댈 수 없으므로 "개수가 0인 칸은 없다", "같은 이름의 칸은 하나뿐이다"가 항상 지켜집니다.

</details>

#### 8. 파일 세 개로 나누기

아래는 한 파일에 쓴 프로그램입니다. 클래스를 `Potion.h`와 `Potion.cpp`로 옮기고 `main.cpp`에는 `main`만 남기세요. 헤더에는 `using namespace std;`를 쓰지 않습니다. 출력은 그대로여야 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Potion
{
private:
    string m_name;
    int m_heal;
    int m_count;

public:
    Potion(const string& name, int heal, int count)
        : m_name(name), m_heal(heal), m_count(count)
    {
    }

    bool Use()
    {
        if (m_count == 0)
        {
            return false;
        }
        m_count--;
        return true;
    }

    int GetHeal() const
    {
        return m_heal;
    }

    void Print() const
    {
        cout << m_name << " +" << m_heal << " x" << m_count << endl;
    }
};

int main()
{
    Potion potion("Potion", 30, 2);

    potion.Print();
    while (potion.Use())
    {
        cout << "HP +" << potion.GetHeal() << endl;
    }
    potion.Print();
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Potion +30 x2
HP +30
HP +30
Potion +30 x0
```

<details><summary>정답</summary>

```cpp
// Potion.h
#pragma once
#include <string>

class Potion
{
private:
    std::string m_name;
    int m_heal;
    int m_count;

public:
    Potion(const std::string& name, int heal, int count);

    bool Use();
    int GetHeal() const;
    void Print() const;
};
```

```cpp
// Potion.cpp
#include <iostream>
#include "Potion.h"
using namespace std;

Potion::Potion(const string& name, int heal, int count)
    : m_name(name), m_heal(heal), m_count(count)
{
}

bool Potion::Use()
{
    if (m_count == 0)
    {
        return false;
    }
    m_count--;
    return true;
}

int Potion::GetHeal() const
{
    return m_heal;
}

void Potion::Print() const
{
    cout << m_name << " +" << m_heal << " x" << m_count << endl;
}
```

```cpp
// main.cpp
#include <iostream>
#include "Potion.h"
using namespace std;

int main()
{
    Potion potion("Potion", 30, 2);

    potion.Print();
    while (potion.Use())
    {
        cout << "HP +" << potion.GetHeal() << endl;
    }
    potion.Print();
    return 0;
}
```

- 헤더에는 선언만 남기고 `string`을 `std::string`으로 적었습니다.
- `Potion.cpp`의 정의에는 모두 `Potion::`을 붙였습니다. 초기화 목록은 생성자의 정의로 옮겼습니다.
- `main.cpp`는 `"Potion.h"`만 포함하면 `Potion`을 쓸 수 있습니다.

</details>

### 어려움

#### 9. C의 구조체와 함수를 클래스로 옮기기

아래는 C로 쓴 캐릭터 코드의 뼈대입니다. 구조체 `Character`를 받는 함수 세 개가 있습니다.

```c
typedef struct
{
    char name[20];
    int hp;
    int max_hp;
    int atk;
    int def;
} Character;

typedef struct
{
    Character ch;
    int potion;
} Player;

void print_character(const Character *c);              /* 이름  HP 현재/최대  공격 n  방어 n */
int attack(const Character *attacker, Character *target); /* 피해 = atk - def, 최소 1 */
int use_potion(Player *p);                             /* 포션 1개로 HP 15 회복 */
```

이 코드를 C++ 클래스로 옮기세요.

- 클래스 `Character`: 멤버 변수는 모두 `private`이고 생성자로 이름, 최대 HP, 공격력, 방어력을 받습니다. HP는 최대 HP로 시작합니다. 멤버 함수는 `GetName`, `IsAlive`, `TakeDamage`, `Heal`, `Attack(Character& target) const`, `Print() const`입니다. HP는 0 이상 최대 HP 이하로 유지합니다.
- `Attack`은 `공격력 - 상대 방어력`을 피해로 주되 1보다 작으면 1로 하고, `A의 공격! B에게 n 피해`를 출력한 뒤 피해량을 돌려줍니다.
- 클래스 `Player`: `Character` 객체와 포션 개수를 멤버로 가집니다. `GetCharacter()`는 안의 `Character`를 참조로 돌려주고, `Print() const`는 안의 `Character`를 출력한 다음 `포션 n개`를 출력합니다. `UsePotion()`은 포션이 있으면 1개를 써서 HP를 15 회복한 뒤 `포션을 마셨다. HP 현재/최대`를 출력하고 `true`를, 없으면 `포션이 없습니다.`를 출력하고 `false`를 돌려줍니다.

`main`은 다음 순서로 진행합니다. `Arin`은 HP 40, 공격 10, 방어 3, 포션 1개이고 `Slime`은 HP 20, 공격 5, 방어 1입니다. `Arin`과 `Slime`의 상태 출력, Arin의 공격, Slime의 공격, 포션 사용 두 번, Arin의 공격 두 번, Slime의 상태 출력, Slime이 쓰러졌으면 `Slime 쓰러짐` 출력.

**입력 예**

없음

**출력 예**

```text
Arin  HP 40/40  공격 10  방어 3
포션 1개
Slime  HP 20/20  공격 5  방어 1
Arin의 공격! Slime에게 9 피해
Slime의 공격! Arin에게 2 피해
포션을 마셨다. HP 40/40
포션이 없습니다.
Arin의 공격! Slime에게 9 피해
Arin의 공격! Slime에게 9 피해
Slime  HP 0/20  공격 5  방어 1
Slime 쓰러짐
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

const int PotionHeal = 15;

class Character
{
private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_atk;
    int m_def;

    void SetHp(int hp)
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

public:
    Character(const string& name, int maxHp, int atk, int def)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_atk(atk), m_def(def)
    {
    }

    string GetName() const
    {
        return m_name;
    }

    int GetHp() const
    {
        return m_hp;
    }

    int GetMaxHp() const
    {
        return m_maxHp;
    }

    bool IsAlive() const
    {
        return m_hp > 0;
    }

    void TakeDamage(int amount)
    {
        SetHp(m_hp - amount);
    }

    void Heal(int amount)
    {
        SetHp(m_hp + amount);
    }

    int Attack(Character& target) const
    {
        int damage = m_atk - target.m_def;

        if (damage < 1)
        {
            damage = 1;
        }
        target.TakeDamage(damage);
        cout << m_name << "의 공격! " << target.m_name << "에게 " << damage << " 피해" << endl;
        return damage;
    }

    void Print() const
    {
        cout << m_name << "  HP " << m_hp << "/" << m_maxHp;
        cout << "  공격 " << m_atk << "  방어 " << m_def << endl;
    }
};

class Player
{
private:
    Character m_ch;
    int m_potion;

public:
    Player(const string& name, int maxHp, int atk, int def, int potion)
        : m_ch(name, maxHp, atk, def), m_potion(potion)
    {
    }

    Character& GetCharacter()
    {
        return m_ch;
    }

    bool UsePotion()
    {
        if (m_potion == 0)
        {
            cout << "포션이 없습니다." << endl;
            return false;
        }
        m_potion--;
        m_ch.Heal(PotionHeal);
        cout << "포션을 마셨다. HP " << m_ch.GetHp() << "/" << m_ch.GetMaxHp() << endl;
        return true;
    }

    void Print() const
    {
        m_ch.Print();
        cout << "포션 " << m_potion << "개" << endl;
    }
};

int main()
{
    Player hero("Arin", 40, 10, 3, 1);
    Character slime("Slime", 20, 5, 1);

    hero.Print();
    slime.Print();

    hero.GetCharacter().Attack(slime);
    slime.Attack(hero.GetCharacter());

    hero.UsePotion();
    hero.UsePotion();

    hero.GetCharacter().Attack(slime);
    hero.GetCharacter().Attack(slime);

    slime.Print();
    if (!slime.IsAlive())
    {
        cout << slime.GetName() << " 쓰러짐" << endl;
    }
    return 0;
}
```

| C 코드 | C++ 클래스 |
|---|---|
| `print_character(&c)` | `c.Print()` |
| `attack(&a, &b)` | `a.Attack(b)` |
| `use_potion(&p)` | `p.UsePotion()` |
| `target->hp`를 함수마다 직접 수정하고 범위 검사 | `SetHp` 한 곳에서 범위 검사 |
| `Player hero = { { "용사", 40, 40, 10, 3 }, 2 };` | 생성자가 `m_ch(name, maxHp, atk, def)`로 안쪽 객체까지 초기화 |

- `Player`의 멤버 `m_ch`는 기본 생성자가 없는 `Character`이므로 초기화 목록에서 인자를 넘겨 만듭니다.
- `Attack` 안에서 `target.m_def`와 `target.m_name`을 직접 읽습니다. `target`도 `Character`이므로 같은 클래스의 `private` 멤버를 쓸 수 있습니다. HP를 바꾸는 일은 범위 검사가 있는 `TakeDamage`에 맡깁니다.
- `GetCharacter()`는 멤버를 참조로 돌려주므로 `hero.GetCharacter().Attack(slime)`이 `hero` 안의 `Character`로 공격합니다. 참조가 아니라 값으로 돌려주면 `slime.Attack(hero.GetCharacter())`가 복사본을 때리게 되어 `hero`의 HP가 줄지 않습니다.
- 포션을 마실 때 HP는 38이고 15를 더하면 53이지만 `SetHp`가 최대 HP 40으로 막습니다.

</details>

#### 10. 파티 클래스

`Player` 객체 여러 개를 관리하는 클래스 `Party`를 만드세요.

- `Player`: 이름, HP, 최대 HP를 가집니다. `TakeDamage`, `Heal`, `IsAlive`, `GetName`, `GetHp`, `PrintStatus`가 있고 HP는 0 이상 최대 HP 이하입니다. 생성자가 호출된 횟수를 정적 멤버로 세고 `Player::GetTotalCreated()`로 돌려줍니다.
- `Party`: `vector<Player>`를 `private` 멤버로 가집니다.
  - `void Add(const string& name, int maxHp)`: 멤버를 추가합니다.
  - `Player* Find(const string& name)`: 그 이름의 멤버를 가리키는 포인터를, 없으면 `nullptr`을 돌려줍니다.
  - `void HealAll(int amount)`: 살아 있는 멤버만 회복시킵니다.
  - `int CountAlive() const`: 살아 있는 멤버 수를 돌려줍니다.
  - `Player* FindWeakest()`: 살아 있는 멤버 가운데 HP가 가장 적은 멤버를 가리키는 포인터를, 살아 있는 멤버가 없으면 `nullptr`을 돌려줍니다.
  - `void Print() const`

`main`은 `Arin` 120, `Bora` 90, `Coco` 70을 추가하고 다음을 차례로 합니다. `Dain`에게 10 피해, `Arin`에게 80 피해, `Bora`에게 30 피해, `Coco`에게 999 피해를 줍니다. 없는 멤버면 `이름: 파티에 없습니다`를 출력합니다. 파티와 생존자 수를 출력하고, 가장 약한 멤버의 이름을 출력한 뒤 그 멤버를 50 회복시킵니다. 전체를 20 회복시키고 파티를 다시 출력한 뒤, 만든 플레이어 수를 출력합니다.

**입력 예**

없음

**출력 예**

```text
Dain: 파티에 없습니다
Arin HP 40/120
Bora HP 60/90
Coco HP 0/70
생존자: 2
가장 약한 멤버: Arin
Arin HP 110/120
Bora HP 80/90
Coco HP 0/70
만든 플레이어 수: 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Player
{
private:
    static int s_totalCreated;

    string m_name;
    int m_hp;
    int m_maxHp;

    void SetHp(int hp)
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

public:
    Player(const string& name, int maxHp)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp)
    {
        s_totalCreated++;
    }

    static int GetTotalCreated()
    {
        return s_totalCreated;
    }

    string GetName() const
    {
        return m_name;
    }

    int GetHp() const
    {
        return m_hp;
    }

    bool IsAlive() const
    {
        return m_hp > 0;
    }

    void TakeDamage(int amount)
    {
        SetHp(m_hp - amount);
    }

    void Heal(int amount)
    {
        SetHp(m_hp + amount);
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }
};

int Player::s_totalCreated = 0;

class Party
{
private:
    vector<Player> m_members;

public:
    void Add(const string& name, int maxHp)
    {
        m_members.emplace_back(name, maxHp);
    }

    Player* Find(const string& name)
    {
        for (auto& member : m_members)
        {
            if (member.GetName() == name)
            {
                return &member;
            }
        }
        return nullptr;
    }

    void HealAll(int amount)
    {
        for (auto& member : m_members)
        {
            if (member.IsAlive())
            {
                member.Heal(amount);
            }
        }
    }

    int CountAlive() const
    {
        int count = 0;

        for (const auto& member : m_members)
        {
            if (member.IsAlive())
            {
                count++;
            }
        }
        return count;
    }

    Player* FindWeakest()
    {
        Player* weakest = nullptr;

        for (auto& member : m_members)
        {
            if (!member.IsAlive())
            {
                continue;
            }
            if (weakest == nullptr || member.GetHp() < weakest->GetHp())
            {
                weakest = &member;
            }
        }
        return weakest;
    }

    void Print() const
    {
        for (const auto& member : m_members)
        {
            member.PrintStatus();
        }
    }
};

void Hit(Party& party, const string& name, int amount)
{
    Player* target = party.Find(name);

    if (target == nullptr)
    {
        cout << name << ": 파티에 없습니다" << endl;
        return;
    }
    target->TakeDamage(amount);
}

int main()
{
    Party party;

    party.Add("Arin", 120);
    party.Add("Bora", 90);
    party.Add("Coco", 70);

    Hit(party, "Dain", 10);
    Hit(party, "Arin", 80);
    Hit(party, "Bora", 30);
    Hit(party, "Coco", 999);

    party.Print();
    cout << "생존자: " << party.CountAlive() << endl;

    Player* weakest = party.FindWeakest();

    if (weakest != nullptr)
    {
        cout << "가장 약한 멤버: " << weakest->GetName() << endl;
        weakest->Heal(50);
    }

    party.HealAll(20);
    party.Print();
    cout << "만든 플레이어 수: " << Player::GetTotalCreated() << endl;
    return 0;
}
```

- `Find`와 `FindWeakest`는 대상이 없을 수 있으므로 포인터를 돌려주고, 받는 쪽은 `nullptr`인지 먼저 검사합니다.
- 두 함수가 돌려주는 포인터는 `vector` 안의 원소를 가리킵니다. `Add`로 멤버가 늘면 `vector`가 원소를 새 자리로 옮길 수 있으므로, 받은 포인터는 다음 `Add` 전까지만 씁니다.
- `CountAlive`와 `Print`는 파티를 바꾸지 않으므로 `const`입니다. 그 안에서는 `const auto&`로 원소를 받고 `Player`의 `const` 멤버 함수만 부릅니다.
- `Arin`은 80 피해로 40이 되어 가장 약한 멤버가 됩니다. 50을 회복해 90, 전체 회복으로 110이 됩니다. `Coco`는 쓰러졌으므로 `HealAll`에서 빠집니다.
- `vector`가 자리를 넓히며 원소를 옮길 때는 객체를 값으로 넘길 때처럼 복사로 객체가 만들어지므로 우리가 쓴 생성자가 호출되지 않습니다. 그래서 만든 플레이어 수는 3입니다.

</details>

---

[<< 이전 문서](./10-dynamic-memory.md) / [다음 문서 >>](./12-file-io.md)

[상위 문서로 돌아가기](./README.md)
