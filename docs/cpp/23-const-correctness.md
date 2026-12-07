# Chapter 23 const 정확성과 API 설계

## 학습 목표

- `const` 객체와 `const` 참조에서 호출할 수 있는 멤버 함수를 구분하고 오류 C2662를 고칠 수 있다.
- getter의 반환형을 값, `const` 참조 가운데 알맞게 고를 수 있다.
- `operator[]`를 `const` 버전과 비-`const` 버전으로 오버로딩할 수 있다.
- `mutable`이 필요한 경우를 설명할 수 있다.
- 매개변수와 반환형을 표에 따라 설계할 수 있다.
- `string_view`, `optional`, `[[nodiscard]]`를 쓰임에 맞게 사용할 수 있다.
- 잘못 쓰기 어려운 함수 시그니처를 만들 수 있다.

## 본문

### 23-1 `const`가 하는 약속

`const`는 "이 이름으로는 값을 바꾸지 않는다"는 약속입니다. 약속을 어기는 코드는 컴파일러가 빌드 단계에서 거부합니다. 지금까지 `const`는 다섯 자리에서 나왔습니다.

| 자리 | 예 | 바꿀 수 없는 것 | 보호받는 쪽 | 배운 곳 |
|---|---|---|---|---|
| 변수 | `const int MaxLevel = 99;` | 변수의 값 | 그 변수 | Chapter 02 |
| 포인터가 가리키는 대상 | `const int* p = &gold;` | `*p`로 쓰기 | 가리키는 변수 `gold` | Chapter 09 |
| 포인터 자신 | `int* const p = &gold;` | `p`에 든 주소 | 포인터 `p` | Chapter 09 |
| 참조 매개변수 | `void PrintName(const string& name)` | `name`으로 쓰기 | 호출한 쪽의 원본 | Chapter 08 |
| 멤버 함수 | `int GetHp() const` | 함수 안에서 멤버 쓰기 | 함수를 부른 객체 | Chapter 11 |

다섯 자리를 한 프로그램에 모았습니다. 모두 읽기는 자유롭고, 쓰기만 정해진 곳에서 막힙니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    explicit Player(int hp)
        : m_hp(hp)
    {
    }

    int GetHp() const
    {
        return m_hp;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
    }

private:
    int m_hp;
};

void PrintName(const string& name)
{
    cout << "이름: " << name << endl;
}

int main()
{
    const int MaxLevel = 99;
    int gold = 500;
    const int* readGold = &gold;
    int* const fixedGold = &gold;
    Player arin(120);

    cout << "최대 레벨: " << MaxLevel << endl;
    cout << "readGold로 읽기: " << *readGold << endl;
    *fixedGold = 300;
    cout << "fixedGold로 바꾼 뒤 gold: " << gold << endl;
    PrintName("Arin");
    arin.TakeDamage(20);
    cout << "HP: " << arin.GetHp() << endl;
    return 0;
}
```

**실행 결과**

```text
최대 레벨: 99
readGold로 읽기: 500
fixedGold로 바꾼 뒤 gold: 300
이름: Arin
HP: 100
```

- `readGold`는 `gold`를 읽기만 합니다. `fixedGold`는 주소가 고정되었을 뿐이므로 `*fixedGold = 300;`으로 `gold`를 바꿀 수 있습니다.
- `GetHp`는 `const` 멤버 함수이고 `TakeDamage`는 `const`가 없는 멤버 함수입니다. 일반 객체 `arin`에서는 둘 다 부를 수 있습니다.

다섯 자리마다 금지된 쓰기를 한 줄씩 넣으면 모두 빌드 오류가 됩니다.

| 넣은 줄 | 깨려고 한 약속 | 오류 |
|---|---|---|
| `MaxLevel = 100;` | `const` 변수는 바꾸지 않는다 | C3892 |
| `*readGold = 300;` | `const int*`로는 가리키는 값을 바꾸지 않는다 | C3892 |
| `fixedGold = &other;` | `int* const`는 다른 주소를 담지 않는다 | C3892 |
| `PrintName` 안의 `name[0] = 'B';` | `const` 참조로 받은 원본은 바꾸지 않는다 | C3892 |
| `GetHp` 안의 `m_hp = 0;` | `const` 멤버 함수는 멤버를 바꾸지 않는다 | C3490 |

C3892는 "`const` 한정된 형식의 변수에 대입했다"는 오류이고, C3490은 "`const` 개체를 통해 접근하는 멤버는 수정할 수 없다"는 오류입니다.

`const`는 프로그램이 할 일을 바꾸지 않습니다. 위 프로그램에서 `const`를 모두 지워도 똑같이 동작합니다. 그런데도 붙이는 이유는 실수를 실행 전에 잡기 위해서입니다. **const 정확성**은 읽기만 하는 경로에 빠짐없이 `const`를 표시해서, 실수로 쓰는 코드를 컴파일러가 거부하게 만드는 설계 원칙입니다. "빠짐없이"가 중요합니다. 한 곳이라도 빠지면 23-2와 23-3에서 보듯 멀쩡한 코드까지 빌드되지 않습니다.

**API**는 클래스나 함수 묶음이 바깥에 공개한 사용 방법입니다. 클래스라면 `public` 멤버 함수들의 이름, 매개변수, 반환형이 API입니다. 쓰는 쪽은 함수 몸체를 읽지 않고 선언만 보므로, 선언에 담긴 정보가 많을수록 잘못 쓰기 어렵습니다.

| 선언 | 선언만 보고 알 수 있는 것 |
|---|---|
| `void PrintStatus(const Player& player)` | 복사하지 않고 받고, `player`를 바꾸지 않는다 |
| `void Heal(Player& player, int amount)` | `player`를 바꿀 수 있다 |
| `int GetHp() const` | 부른 객체를 바꾸지 않는다 |
| `void TakeDamage(int amount)` | 부른 객체를 바꿀 수 있다 |

23-2부터 23-8까지는 `const`를 클래스에 적용하는 규칙이고, 23-9부터 23-15까지는 매개변수와 반환형으로 뜻을 드러내는 방법입니다.

### 23-2 `const` 객체와 멤버 함수

선언할 때 `const`를 붙인 객체를 **`const` 객체**라고 합니다. `const` 객체는 생성자가 값을 채운 뒤로 멤버를 바꿀 수 없습니다.

`const` 객체에서는 `const` 멤버 함수만 부를 수 있습니다. 컴파일러는 멤버 함수가 멤버를 바꾸는지 몸체를 열어 보고 판단하지 않습니다. 몸체는 다른 `.cpp` 파일에 있을 수도 있기 때문입니다(Chapter 11). 컴파일러가 보는 것은 선언 끝의 `const` 하나뿐입니다. 같은 규칙이 `const` 참조와 `const` 포인터에도 적용됩니다. `void PrintStatus(const Player& player)` 안의 `player`도 `const` 객체처럼 다뤄집니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp)
        : m_name(name), m_hp(hp), m_maxHp(hp)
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

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
};

void PrintStatus(const Player& player)
{
    cout << player.GetName() << " HP " << player.GetHp() << "/" << player.GetMaxHp() << endl;
}

int main()
{
    Player arin("Arin", 120);
    const Player guard("Guard", 80);

    arin.TakeDamage(30);
    PrintStatus(arin);
    PrintStatus(guard);
    cout << "경비병 HP: " << guard.GetHp() << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 90/120
Guard HP 80/80
경비병 HP: 80
```

- 일반 객체 `arin`은 `const`가 없는 `TakeDamage`도, `const`인 getter도 부를 수 있습니다.
- `const` 객체 `guard`와 `const Player&`로 받은 `player`는 getter를 부를 수 있습니다.

이 프로그램에서 getter 세 개의 `const`를 지우고 빌드하면 오류 목록에 다음이 나옵니다.

**빌드 결과**

```text
main.cpp(45): error C2662: 'std::string Player::GetName(void)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
main.cpp(45): error C2088: 기본 제공 연산자 '<<'은(는) 'std::ostream' 형식의 피연산자에 적용될 수 없습니다.
main.cpp(45): error C2662: 'int Player::GetHp(void)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
main.cpp(45): error C2662: 'int Player::GetMaxHp(void)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
main.cpp(56): error C2662: 'int Player::GetHp(void)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
main.cpp(56): error C2088: 기본 제공 연산자 '<<'은(는) 'std::basic_ostream<char,std::char_traits<char>>' 형식의 피연산자에 적용될 수 없습니다.
```

![오류 목록 창에 C2662와 C2088이 표시된 화면](./img/23-const-01-c2662.png)

`PrintStatus`의 출력 줄(45번 줄)에서 getter마다 오류 C2662가 한 번씩 나고, `main`에서 `guard.GetHp()`를 부르는 56번 줄에서도 납니다. 중간의 C2088은 첫 호출이 실패해 `<<`에 넘길 값이 없어져서 따라 나온 오류입니다. 한 오류 때문에 딸려 나오는 오류가 있으므로 오류 목록은 맨 위부터 고칩니다. C2662의 메시지를 나눠 읽으면 다음과 같습니다.

| 메시지 부분 | 뜻 |
|---|---|
| `'std::string Player::GetName(void)'` | 문제가 된 멤버 함수 |
| `'this' 포인터를` | 멤버 함수를 부를 때 넘기는 객체의 주소 (Chapter 11) |
| `'const Player'에서` | 함수를 부른 객체 `player`가 `const`이다 |
| `'Player &'(으)로 변환할 수 없습니다` | 이 멤버 함수는 바꿔도 되는 객체를 요구한다 |

이 오류는 `PrintStatus`를 고쳐서 없애는 것이 아닙니다. `PrintStatus`가 `const Player&`로 받는 것은 옳습니다. 잘못은 읽기만 하는 getter에 `const`를 붙이지 않은 클래스 쪽에 있습니다. 클래스의 getter 세 개에 `const`를 붙이면 `PrintStatus`의 세 호출이 한꺼번에 해결됩니다. getter를 쓰는 함수가 열 개였다면 열 개가 함께 해결됩니다.

반대로 `main`의 `PrintStatus(guard);` 다음 줄에 `guard.TakeDamage(10);`을 넣으면 다음 오류가 납니다.

```text
main.cpp(56): error C2662: 'void Player::TakeDamage(int)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
```

이 오류는 고칠 실수가 아니라 `const`가 제 일을 한 결과입니다. 바꾸지 않기로 한 경비병의 HP를 바꾸려 했기 때문입니다.

| 함수를 부르는 쪽 | `const` 멤버 함수 | `const`가 없는 멤버 함수 |
|---|---|---|
| 일반 객체 `arin` | 부를 수 있음 | 부를 수 있음 |
| `const` 객체 `guard` | 부를 수 있음 | 오류 C2662 |
| `const Player&` 매개변수 | 부를 수 있음 | 오류 C2662 |
| `const Player*` 포인터 | 부를 수 있음 | 오류 C2662 |

### 23-3 `const`가 퍼지는 방식

멤버 함수는 부른 객체의 주소를 `this`로 받고, 멤버 이름 `m_hp`는 `this->m_hp`를 줄여 쓴 것입니다(Chapter 11). `this`의 형식은 멤버 함수에 `const`가 있는지에 따라 달라집니다.

| 멤버 함수 | `this`의 형식 | `m_hp = 0;` | 다른 멤버 함수 호출 |
|---|---|---|---|
| `void TakeDamage(int amount)` | `Player*` | 가능 | 모두 가능 |
| `int GetHp() const` | `const Player*` | 오류 C3490 | `const` 멤버 함수만 가능 |

`const` 멤버 함수 안에서는 객체 전체가 `const` 객체처럼 다뤄집니다. 그래서 `const` 멤버 함수가 부르는 멤버 함수도 `const`여야 하고, 그 함수가 부르는 함수도 `const`여야 합니다. `const`가 호출 사슬을 따라 퍼집니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp)
        : m_name(name), m_hp(hp), m_maxHp(hp)
    {
    }

    void PrintStatus() const
    {
        string bar = MakeHpBar();
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << " " << bar << endl;
    }

    string MakeHpBar() const
    {
        int filled = GetHpPercent() / 10;
        string bar = "[";
        for (int i = 0; i < 10; i++)
        {
            bar += (i < filled) ? '#' : '-';
        }
        return bar + "]";
    }

    int GetHpPercent() const
    {
        return m_hp * 100 / m_maxHp;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
};

int main()
{
    Player arin("Arin", 120);
    arin.TakeDamage(42);
    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 78/120 [######----]
```

- HP 78은 120의 65%이고 `65 / 10`은 정수 나눗셈이라 6입니다. 그래서 `#`이 여섯 개입니다.
- `MakeHpBar` 안의 지역 변수 `bar`는 멤버가 아니므로 `const` 멤버 함수 안에서도 마음대로 바꿀 수 있습니다. `const`가 막는 것은 객체의 멤버뿐입니다.

이 프로그램에서 `MakeHpBar`와 `GetHpPercent`의 `const`를 둘 다 지우고 빌드하면 오류가 하나만 나옵니다.

```text
main.cpp(15): error C2662: 'std::string Player::MakeHpBar(void)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
```

`PrintStatus`가 `MakeHpBar`를 부르는 줄입니다. `MakeHpBar`가 `GetHpPercent`를 부르는 줄은 오류가 아닙니다. `MakeHpBar`에 `const`가 없으니 그 안의 `this`는 `Player*`이기 때문입니다. `MakeHpBar`에만 `const`를 붙이고 다시 빌드하면 이번에는 한 단계 아래에서 오류가 나옵니다.

```text
main.cpp(21): error C2662: 'int Player::GetHpPercent(void)': 'this' 포인터를 'const Player'에서 'Player &'(으)로 변환할 수 없습니다.
```

```text
PrintStatus() const
  └─ MakeHpBar()          ← const가 없어 C2662
        └─ GetHpPercent() ← MakeHpBar에 const를 붙이면 여기서 C2662
```

클래스가 커진 뒤에 `const`를 붙이기 시작하면 이렇게 오류가 한 단계씩 나와서 여러 번 고쳐야 합니다. 그래서 멤버 함수는 **처음 만들 때** `const`를 정합니다.

| 멤버 함수를 만들 때의 질문 | 답 |
|---|---|
| 멤버 변수를 바꾸는가 | 예이면 `const`를 붙이지 않는다 |
| 바꾸는 멤버 함수를 부르는가 | 예이면 `const`를 붙이지 않는다 |
| 둘 다 아닌가 | `const`를 붙인다 |

`Get...`, `Print...`, `Is...`, `Can...`, `Calc...`처럼 이름이 "읽기"를 뜻하는 함수는 거의 언제나 `const`입니다.

### 23-4 getter의 반환형

getter가 멤버를 돌려주는 방법은 세 가지입니다.

| 반환형 | 예 | 돌려주는 것 |
|---|---|---|
| 값 | `string GetNameCopy() const` | 멤버의 복사본 |
| `const` 참조 | `const string& GetName() const` | 멤버 자체를 읽기 전용으로 |
| `const`가 없는 참조 | `string& GetNameRef()` | 멤버 자체를 쓰기 가능하게 |

값으로 돌려주면 부를 때마다 `string`이 하나씩 복사됩니다. `const` 참조로 돌려주면 복사 없이 객체 안의 멤버를 직접 보여 주고, 쓰기는 막습니다. `const`가 없는 참조는 멤버를 바깥에 통째로 내주는 것입니다. 세 가지를 한 클래스에 넣었습니다. `Rename`은 빈 이름을 거절하는 규칙을 지킵니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    explicit Player(const string& name)
        : m_name(name)
    {
    }

    string GetNameCopy() const
    {
        return m_name;
    }

    const string& GetName() const
    {
        return m_name;
    }

    string& GetNameRef()
    {
        return m_name;
    }

    void Rename(const string& name)
    {
        if (!name.empty())
        {
            m_name = name;
        }
    }

private:
    string m_name;
};

int main()
{
    Player arin("Arin");
    string copy = arin.GetNameCopy();
    const string& ref = arin.GetName();

    arin.Rename("Arina");
    cout << "copy: " << copy << endl;
    cout << "ref : " << ref << endl;

    arin.Rename("");
    cout << "Rename(\"\") 뒤: [" << arin.GetName() << "]" << endl;

    arin.GetNameRef() = "";
    cout << "GetNameRef() = \"\" 뒤: [" << arin.GetName() << "]" << endl;
    return 0;
}
```

**실행 결과**

```text
copy: Arin
ref : Arina
Rename("") 뒤: [Arina]
GetNameRef() = "" 뒤: []
```

- `copy`는 이름을 바꾸기 전에 만든 복사본이라 `Arin`이 남아 있습니다.
- `ref`는 객체 안의 `m_name` 자체를 가리키므로 바뀐 `Arina`가 보입니다. `ref`는 `const string&`이라 `ref += "!";`처럼 쓰려고 하면 빌드 오류입니다.
- `Rename("")`은 규칙에 걸려 거절되었습니다. 그런데 `arin.GetNameRef() = "";`은 함수 호출식의 왼쪽에 대입하는 이상한 모양인데도 빌드되고, 이름이 비었습니다. `m_name`을 `private`으로 숨긴 의미가 없어졌고 `Rename`의 검사도 소용이 없습니다.

`const` 참조로 돌려받은 멤버는 객체가 살아 있는 동안만 쓸 수 있습니다. 값으로 돌려받은 임시 객체에서 참조를 받으면 문제가 됩니다.

```cpp
Player MakePlayer()
{
    return Player("Arin the Brave Knight");
}

const string& name = MakePlayer().GetName();   // 댕글링 참조
string safeName = MakePlayer().GetName();      // 복사본이라 안전
```

`MakePlayer()`가 돌려준 `Player`는 이름이 없는 **임시 객체**이고, 그 문장의 `;`에서 소멸합니다. `name`은 소멸한 객체의 `m_name`을 가리키는 댕글링 참조가 됩니다(Chapter 09). 출력해 보면 빈 문자열이나 알아볼 수 없는 글자가 나오고, 결과는 실행마다 다를 수 있습니다. `safeName`은 임시 객체가 사라지기 전, 같은 문장 안에서 복사를 마치므로 안전합니다.

| 멤버의 종류 | getter 반환형 | 예 |
|---|---|---|
| `int`, `double`, `bool`, `enum class`, 작은 구조체 | 값 | `int GetHp() const` |
| `string`, `vector`, 큰 구조체 | `const` 참조 | `const string& GetName() const` |
| 어떤 멤버든 | `const`가 없는 참조는 돌려주지 않는다 | 바꿀 일은 멤버 함수로 |

### 23-5 컨테이너 멤버 내보이기

클래스가 `vector` 멤버를 가지면 바깥에서 목록을 읽어야 할 때가 많습니다. 가방의 아이템을 화면에 그리거나 비싼 아이템만 고르는 경우입니다. 이때는 `const vector<Item>& GetItems() const`를 공개합니다. 복사 없이 목록 전체를 읽게 하면서 쓰기는 막습니다.

아래 `Inventory`는 칸 수를 정해 두고 `Add`에서 칸이 남았는지 검사합니다. "아이템 수는 칸 수를 넘지 않는다"가 언제나 참이어야 합니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

class Inventory
{
public:
    explicit Inventory(int maxSlots)
        : m_maxSlots(maxSlots)
    {
    }

    bool Add(const Item& item)
    {
        if (static_cast<int>(m_items.size()) >= m_maxSlots)
        {
            cout << item.name << ": 가방이 가득 찼습니다" << endl;
            return false;
        }
        m_items.push_back(item);
        return true;
    }

    const vector<Item>& GetItems() const
    {
        return m_items;
    }

private:
    vector<Item> m_items;
    int m_maxSlots;
};

void PrintExpensive(const Inventory& bag, int minPrice)
{
    cout << minPrice << "골드 이상:";
    for (const Item& item : bag.GetItems())
    {
        if (item.price >= minPrice)
        {
            cout << " " << item.name;
        }
    }
    cout << endl;
}

int main()
{
    Inventory bag(3);
    bag.Add({"Potion", 50});
    bag.Add({"Sword", 300});
    bag.Add({"Shield", 150});
    bag.Add({"Elixir", 200});

    PrintExpensive(bag, 100);
    cout << "아이템 수: " << bag.GetItems().size() << endl;
    return 0;
}
```

**실행 결과**

```text
Elixir: 가방이 가득 찼습니다
100골드 이상: Sword Shield
아이템 수: 3
```

- 네 번째 `Add`는 검사에 걸려 거절됩니다.
- `PrintExpensive`는 `const Inventory&`로 받아 `GetItems()`의 목록을 범위 기반 `for`로 읽습니다. `GetItems`가 `const` 멤버 함수이므로 부를 수 있습니다.

`GetItems`가 `vector<Item>& GetItems()`였다면 `bag.GetItems().push_back({"Elixir", 200});` 한 줄로 검사를 건너뛰어 3칸 가방에 4개를 넣을 수 있습니다. `const` 참조를 돌려주면 같은 줄들이 빌드되지 않습니다. `main` 끝에 두 줄을 넣어 봅니다.

```cpp
bag.GetItems().push_back({"Elixir", 200});
bag.GetItems()[0].price = -100;
```

```text
main.cpp(64): error C2663: 'std::vector<Item,std::allocator<Item>>::push_back': 오버로드된 함수에 'this' 포인터에 대한 유효한 변환이 없습니다.
main.cpp(65): error C3490: 'price'은(는) const 개체를 통해 액세스되고 있으므로 수정할 수 없습니다.
```

- `push_back`은 `vector`의 `const`가 없는 멤버 함수라서 `const vector<Item>`에서 부를 수 없습니다. `push_back`은 두 가지로 오버로딩되어 있어서 오류 번호가 C2662 대신 "오버로드된 함수 가운데 맞는 것이 없다"는 C2663입니다.
- `const vector<Item>`의 `[]`는 `const Item&`를 돌려주므로 `price`에 대입할 수 없습니다. 이 동작은 23-6에서 다룹니다.

목록을 바꾸는 일은 모두 클래스의 멤버 함수를 거치게 합니다. 그래야 규칙을 한곳에서 지킬 수 있습니다.

| 바깥에서 하고 싶은 일 | 공개할 멤버 함수 |
|---|---|
| 목록 전체를 읽기 | `const vector<Item>& GetItems() const` |
| 개수 알기 | `size_t GetCount() const` |
| 넣기, 빼기 | 검사를 포함한 `bool Add(const Item& item)`, `bool Remove(const string& name)` |
| 목록을 직접 바꾸기 | 공개하지 않는다 |

### 23-6 `const` 오버로딩

`Inventory`에 `operator[]`(Chapter 17)를 두면 `bag[0]`처럼 칸 번호로 아이템을 꺼낼 수 있습니다. 가방 주인은 `bag[0].price = 40;`처럼 아이템을 고칠 수 있어야 하고, `const Inventory&`로 받은 쪽은 읽기만 해야 합니다. 그래서 두 버전을 만듭니다.

```cpp
Item& operator[](size_t index);
const Item& operator[](size_t index) const;
```

두 함수는 이름과 매개변수가 같고 끝의 `const`와 반환형만 다릅니다. 함수 오버로딩(Chapter 08)은 매개변수 목록이 달라야 했는데, 숨은 매개변수 `this`의 형식이 `Inventory*`와 `const Inventory*`로 다르므로 오버로딩이 됩니다. 이것을 **`const` 오버로딩**이라고 합니다. 컴파일러는 `[]`를 쓴 객체가 `const`인지를 보고 둘 가운데 하나를 고릅니다. 어느 버전이 불리는지 보이도록 각 버전에 출력문을 넣었습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

class Inventory
{
public:
    void Add(const Item& item)
    {
        m_items.push_back(item);
    }

    size_t GetCount() const
    {
        return m_items.size();
    }

    Item& operator[](size_t index)
    {
        cout << "  (일반 버전)" << endl;
        return m_items[index];
    }

    const Item& operator[](size_t index) const
    {
        cout << "  (const 버전)" << endl;
        return m_items[index];
    }

private:
    vector<Item> m_items;
};

void PrintItems(const Inventory& bag)
{
    for (size_t i = 0; i < bag.GetCount(); i++)
    {
        const Item& item = bag[i];
        cout << i << ": " << item.name << " " << item.price << endl;
    }
}

int main()
{
    Inventory bag;
    bag.Add({"Potion", 50});
    bag.Add({"Sword", 300});

    cout << "가격 고치기" << endl;
    bag[0].price = 40;

    cout << "목록 출력" << endl;
    PrintItems(bag);
    return 0;
}
```

**실행 결과**

```text
가격 고치기
  (일반 버전)
목록 출력
  (const 버전)
0: Potion 40
  (const 버전)
1: Sword 300
```

- `main`의 `bag`은 일반 객체이므로 `bag[0]`은 일반 버전을 부르고, 돌려받은 `Item&`로 가격을 바꿀 수 있습니다.
- `PrintItems`의 `bag`은 `const Inventory&`이므로 `bag[i]`는 `const` 버전을 부릅니다. 돌려받은 것이 `const Item&`라서 이 함수 안에서 `bag[i].price = 0;`은 오류 C3490입니다.
- 실제 코드에서는 확인용 출력문을 빼고 `return m_items[index];` 한 줄만 둡니다.

일반 버전 하나만 있으면 `PrintItems`가 빌드되지 않습니다. 위 프로그램에서 `const` 버전을 지우면 다음 오류가 납니다.

```text
main.cpp(39): error C2678: 이항 '[': 왼쪽 피연산자로 'const Inventory' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
main.cpp(39): error C2530: 'item': 참조를 초기화해야 합니다.
```

연산자 버전의 오류는 C2678입니다. "`const Inventory`를 왼쪽에 두는 `[]` 연산자가 없다"는 뜻이고 원인은 C2662와 같습니다. 뒤의 C2530은 `[]`가 실패해 참조 `item`을 초기화할 값이 없어져서 따라 나온 오류입니다.

`vector`의 `[]`가 바로 이렇게 만들어져 있습니다. 23-5에서 `const vector<Item>&`의 `[0].price`에 대입할 수 없었던 이유입니다.

| 표현 | 불리는 버전 | 돌려받는 것 | 쓰기 |
|---|---|---|---|
| 일반 `Inventory`의 `bag[0]` | `Item& operator[](size_t)` | `Item&` | 가능 |
| `const Inventory&`의 `bag[0]` | `const Item& operator[](size_t) const` | `const Item&` | 오류 |
| 일반 `vector<int>`의 `v[0]` | 일반 버전 | `int&` | 가능 |
| `const vector<int>&`의 `v[0]` | `const` 버전 | `const int&` | 오류 |

아이템을 바깥에서 고쳐도 가방의 규칙이 깨지지 않을 때만 일반 버전을 공개합니다. 가격은 0 이상이어야 한다 같은 규칙이 있다면 `const` 버전만 둡니다.

### 23-7 `mutable`

가방의 총 가격을 자주 묻는다고 합시다. 물을 때마다 모든 아이템을 더하는 대신, 한 번 계산한 합계를 멤버에 저장해 두고 아이템이 바뀌었을 때만 다시 계산하면 빠릅니다. 이렇게 계산 결과를 저장해 두고 다시 쓰는 것을 **캐시**라고 합니다.

합계를 묻는 `GetTotalPrice`는 읽기 함수이므로 `const`여야 합니다. 그런데 캐시를 채우려면 멤버에 대입해야 하고, `const` 멤버 함수 안의 대입은 오류 C3490입니다. 바깥에서 보기에 합계를 묻는 일은 가방을 바꾸지 않습니다. 바뀌는 것은 바깥에 보이지 않는 캐시뿐입니다. 이런 멤버 앞에 **`mutable`**을 붙이면 `const` 멤버 함수 안에서도 바꿀 수 있습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

class Inventory
{
public:
    void Add(const Item& item)
    {
        m_items.push_back(item);
        m_totalValid = false;
    }

    int GetTotalPrice() const
    {
        if (!m_totalValid)
        {
            cout << "(합계 다시 계산)" << endl;
            m_cachedTotal = 0;
            for (const Item& item : m_items)
            {
                m_cachedTotal += item.price;
            }
            m_totalValid = true;
        }
        return m_cachedTotal;
    }

private:
    vector<Item> m_items;
    mutable int m_cachedTotal = 0;
    mutable bool m_totalValid = false;
};

void PrintTotal(const Inventory& bag)
{
    int total = bag.GetTotalPrice();
    cout << "총 가격: " << total << endl;
}

int main()
{
    Inventory bag;
    bag.Add({"Potion", 50});
    bag.Add({"Sword", 300});

    PrintTotal(bag);
    PrintTotal(bag);

    bag.Add({"Shield", 150});
    PrintTotal(bag);
    PrintTotal(bag);
    return 0;
}
```

**실행 결과**

```text
(합계 다시 계산)
총 가격: 350
총 가격: 350
(합계 다시 계산)
총 가격: 500
총 가격: 500
```

- 첫 `PrintTotal`에서 합계를 계산해 캐시에 저장합니다. 두 번째는 계산 없이 저장된 350을 돌려줍니다.
- `Add`가 `m_totalValid`를 `false`로 바꾸므로 그다음 `PrintTotal`에서 한 번만 다시 계산합니다.
- `PrintTotal`은 `const Inventory&`로 받는데도 캐시를 채울 수 있습니다. `GetTotalPrice` 안의 `this`는 여전히 `const Inventory*`이지만 `mutable` 멤버는 예외입니다.

두 멤버의 `mutable`을 지우면 캐시에 대입하는 세 줄이 모두 오류가 됩니다.

```text
main.cpp(26): error C3490: 'm_cachedTotal'은(는) const 개체를 통해 액세스되고 있으므로 수정할 수 없습니다.
main.cpp(29): error C3490: 'm_cachedTotal'은(는) const 개체를 통해 액세스되고 있으므로 수정할 수 없습니다.
main.cpp(31): error C3490: 'm_totalValid'은(는) const 개체를 통해 액세스되고 있으므로 수정할 수 없습니다.
```

Chapter 19에서 값으로 캡처한 변수를 람다 안에서 바꾸려고 람다에 `mutable`을 붙였습니다. 같은 낱말이고 뜻도 같습니다. "`const`인 곳에서 이것만은 바꿔도 된다"입니다.

`mutable`은 `const` 약속에 구멍을 내는 키워드입니다. 객체의 바깥에 보이는 값에는 쓰지 않습니다. `m_hp`를 `mutable`로 만들면 `const Player`의 HP도 바뀔 수 있으므로 `const` 객체가 아무 의미가 없어집니다.

| `mutable`로 둬도 되는 것 | `mutable`로 두면 안 되는 것 |
|---|---|
| 계산 결과 캐시 | HP, 골드 같은 게임 상태 |
| 호출 횟수 같은 통계 | 아이템 목록 |
| 확인용 기록 | getter가 돌려주는 모든 값 |

### 23-8 포인터 멤버와 `const`

`Player`가 공격할 대상을 `Monster* m_target` 멤버로 기억한다고 합시다. `const` 멤버 함수 안에서는 `Player`의 멤버가 모두 `const`가 됩니다. 포인터 멤버 `Monster* m_target`에 `const`가 붙으면 Chapter 09의 두 자리 가운데 **포인터 자신** 쪽인 `Monster* const`가 됩니다. 주소는 바꿀 수 없지만 가리키는 몬스터는 바꿀 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Monster
{
public:
    Monster(const string& name, int hp)
        : m_name(name), m_hp(hp)
    {
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }

private:
    string m_name;
    int m_hp;
};

class Player
{
public:
    void SetTarget(Monster* target)
    {
        m_target = target;
    }

    void PrintTarget() const
    {
        if (m_target != nullptr)
        {
            m_target->TakeDamage(10);
            cout << "대상: ";
            m_target->PrintStatus();
        }
    }

private:
    Monster* m_target = nullptr;
};

int main()
{
    Monster slime("Slime", 30);
    Player arin;
    arin.SetTarget(&slime);

    arin.PrintTarget();
    arin.PrintTarget();
    slime.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
대상: Slime HP 20
대상: Slime HP 10
Slime HP 10
```

`PrintTarget`은 `const` 멤버 함수인데 부를 때마다 슬라임의 HP가 10씩 줄었습니다. 컴파일러는 이 코드를 막지 않습니다. `const`가 지키는 것은 `Player` 객체 안에 든 것, 곧 `m_target`에 든 **주소**뿐이기 때문입니다.

```text
Player arin (const 멤버 함수 안에서 const)
┌─────────────────────┐
│ m_target = 0x1000   │ ← 이 주소는 바꿀 수 없음
└──────────┬──────────┘
           │
           ▼
      Monster slime (arin의 바깥)
      ┌──────────────┐
      │ m_hp = 30    │ ← const가 미치지 않음
      └──────────────┘
```

`PrintTarget` 안에 `m_target = nullptr;`을 넣어 주소를 바꾸려고 하면 그때는 오류 C3490입니다. `Player`가 대상을 보기만 하고 바꾸지 않는다면 멤버를 `const Monster* m_target`으로, `SetTarget`의 매개변수를 `const Monster* target`으로 선언합니다. 그러면 어떤 멤버 함수에서든 `m_target->TakeDamage(10);`이 빌드되지 않습니다.

```text
main.cpp(40): error C2662: 'void Monster::TakeDamage(int)': 'this' 포인터를 'const Monster'에서 'Monster &'(으)로 변환할 수 없습니다.
```

| 멤버 선언 | `const` 멤버 함수 안에서의 형식 | 주소 바꾸기 | 몬스터 바꾸기 |
|---|---|---|---|
| `Monster* m_target` | `Monster* const` | 오류 | 가능 |
| `const Monster* m_target` | `const Monster* const` | 오류 | 오류 |

`unique_ptr<Monster>` 멤버도 같습니다. `const` 멤버 함수 안에서 `unique_ptr` 자체는 바꿀 수 없지만 `->`로 가리키는 객체는 바꿀 수 있습니다. `const` 멤버 함수는 포인터가 가리키는 객체까지 지켜 주지 않으므로, 바꾸지 않을 대상은 `const T*`로 선언합니다.

### 23-9 매개변수 설계 표

함수를 만들 때마다 매개변수를 값으로 받을지, 참조로 받을지, 포인터로 받을지 정해야 합니다. 함수가 그 인자로 **무엇을 하려는지**를 기준으로 고르면 됩니다.

| 함수가 인자로 하는 일 | 매개변수 형태 | 예 | 배운 곳 |
|---|---|---|---|
| 작은 값을 읽는다 | 값 `T` | `int attack`, `Element element` | Chapter 02, 04 |
| 큰 객체를 읽기만 한다 | `const T&` | `const Monster& monster` | Chapter 08 |
| 호출한 쪽의 객체를 바꾼다 | `T&` | `Monster& monster` | Chapter 08 |
| 대상이 없을 수도 있다 | `T*` 또는 `const T*` | `const Monster* target` | Chapter 09 |
| 받아서 멤버로 보관한다 | 값 `T` + `std::move` | `Monster(string name, int hp)` | Chapter 22 |
| 소유권을 넘겨받는다 | `unique_ptr<T>` | `unique_ptr<Monster> monster` | Chapter 10 |

"작은 값"은 `int`, `double`, `bool`, `enum class`, 그리고 멤버가 몇 개 안 되는 구조체입니다. 복사가 참조를 거치는 것만큼 싸므로 값으로 받습니다. `string`, `vector`, 클래스 객체는 복사 비용이 있으므로 읽기만 할 때는 `const T&`로 받습니다. 여섯 줄을 한 프로그램에 모았습니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <utility>
#include <vector>
using namespace std;

enum class Element
{
    Normal,
    Fire
};

class Monster
{
public:
    Monster(string name, int hp)
        : m_name(std::move(name)), m_hp(hp)
    {
    }

    const string& GetName() const
    {
        return m_name;
    }

    int GetHp() const
    {
        return m_hp;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
    }

private:
    string m_name;
    int m_hp;
};

int CalcDamage(int attack, Element element)
{
    return element == Element::Fire ? attack * 2 : attack;
}

void PrintMonster(const Monster& monster)
{
    cout << monster.GetName() << " HP " << monster.GetHp() << endl;
}

void ApplyHit(Monster& monster, int damage)
{
    monster.TakeDamage(damage);
}

void PrintTarget(const Monster* target)
{
    if (target == nullptr)
    {
        cout << "대상 없음" << endl;
        return;
    }
    PrintMonster(*target);
}

class Arena
{
public:
    void Add(unique_ptr<Monster> monster)
    {
        m_monsters.push_back(std::move(monster));
    }

    void PrintAll() const
    {
        for (const unique_ptr<Monster>& monster : m_monsters)
        {
            PrintMonster(*monster);
        }
    }

private:
    vector<unique_ptr<Monster>> m_monsters;
};

int main()
{
    Monster slime("Slime", 30);
    ApplyHit(slime, CalcDamage(12, Element::Fire));
    PrintMonster(slime);

    PrintTarget(&slime);
    PrintTarget(nullptr);

    Arena arena;
    arena.Add(make_unique<Monster>("Goblin", 45));
    arena.Add(make_unique<Monster>("Orc", 80));
    arena.PrintAll();
    return 0;
}
```

**실행 결과**

```text
Slime HP 6
Slime HP 6
대상 없음
Goblin HP 45
Orc HP 80
```

| 함수 | 매개변수 | 고른 이유 |
|---|---|---|
| `CalcDamage` | `int attack`, `Element element` | 작은 값을 읽기만 한다 |
| `PrintMonster` | `const Monster& monster` | 객체를 복사하지 않고 읽기만 한다 |
| `ApplyHit` | `Monster& monster` | 호출한 쪽의 `slime`을 바꿔야 한다. 불꽃 피해 24를 받아 HP가 6이 되었다 |
| `PrintTarget` | `const Monster* target` | 대상이 없으면 `nullptr`를 받는다. 읽기만 하므로 `const` |
| `Monster` 생성자 | `string name` | 받은 이름을 멤버에 보관한다. 값으로 받고 `std::move`로 옮긴다 |
| `Arena::Add` | `unique_ptr<Monster> monster` | 몬스터의 주인이 `Arena`로 바뀐다 |

선언만 보고도 각 함수가 인자로 무엇을 하는지 알 수 있습니다. `ApplyHit(slime, ...)`을 보는 사람은 `slime`이 바뀔 수 있다는 것을, `PrintMonster(slime)`을 보는 사람은 바뀌지 않는다는 것을 압니다.

반환형도 같은 방식으로 고릅니다.

| 돌려주는 것 | 반환형 | 예 |
|---|---|---|
| 새로 계산한 값, 새로 만든 객체 | 값 | `int CalcDamage(...)`, `string MakeHpBar() const` |
| 객체가 가진 멤버를 읽게 함 | `const T&` | `const string& GetName() const` |
| 없을 수도 있는 결과 | `optional<T>` 또는 포인터 | 23-11 |
| 새로 만든 객체의 소유권 | `unique_ptr<T>` | `unique_ptr<Monster> CreateMonster(...)` |

함수 안에서 만든 `vector`나 `string`을 값으로 돌려주는 것은 복사 생략과 이동(Chapter 22) 덕분에 비싸지 않습니다. 지역 변수를 참조로 돌려주면 댕글링 참조가 되므로(Chapter 09), 새로 만든 것은 언제나 값으로 돌려줍니다.

### 23-10 `string_view`

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

`const string&` 매개변수에 문자열 리터럴 `"attack"`을 넘기면 컴파일러가 그 리터럴로 임시 `string`을 만들어 넘깁니다. 긴 문자열이면 이때 힙 메모리도 할당합니다. 문자열의 일부분을 넘기려면 `substr`로 새 `string`을 만들어야 합니다.

**`string_view`**는 다른 곳에 있는 문자들을 **복사하지 않고 보기만** 하는 형식입니다. `#include <string_view>`로 씁니다. 속에는 첫 글자의 주소와 글자 수, 두 가지만 들어 있습니다.

```text
string command = "attack slime";

command가 가진 문자들
┌─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┐
│a│t│t│a│c│k│ │s│l│i│m│e│
└─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┘
 ▲             ▲
 view1          view2
 (주소, 6)      (주소, 5)
 "attack"       "slime"
```

`string`, 문자열 리터럴, `char` 배열이 모두 `string_view`로 바뀌므로, 매개변수를 `string_view`로 받으면 무엇을 넘겨도 문자열을 새로 만들지 않습니다. `string_view`의 `substr`도 글자를 복사하지 않고 같은 글자의 일부를 보는 새 뷰를 만듭니다. `data()`는 뷰가 보는 첫 글자의 주소를 돌려줍니다.

```cpp
#include <iostream>
#include <string>
#include <string_view>
using namespace std;

bool StartsWith(string_view text, string_view prefix)
{
    return text.substr(0, prefix.size()) == prefix;
}

int main()
{
    string command = "attack slime";

    cout << boolalpha;
    cout << StartsWith(command, "attack") << endl;
    cout << StartsWith("use potion", "use") << endl;
    cout << StartsWith("run", "rune") << endl;

    string_view view = command;
    string_view target = view.substr(7);
    string copy = command.substr(7);
    cout << "target: " << target << ", copy: " << copy << endl;
    cout << "target은 command 안을 보는가: " << (target.data() == command.data() + 7) << endl;
    cout << "copy는 command 안을 보는가: " << (copy.data() == command.data() + 7) << endl;
    return 0;
}
```

**실행 결과**

```text
true
true
false
target: slime, copy: slime
target은 command 안을 보는가: true
copy는 command 안을 보는가: false
```

- `StartsWith`의 첫 호출은 `string`과 리터럴을, 두 번째 호출은 리터럴 두 개를 넘깁니다. 두 경우 모두 `string_view`가 받습니다.
- `"run"`은 4글자보다 짧으므로 `substr`은 있는 만큼인 `"run"`을 돌려주고, `"rune"`과 다르므로 `false`입니다.
- `target`의 첫 글자 주소는 `command`의 7번 칸 주소와 같습니다. 뷰는 원본 안을 들여다볼 뿐입니다. `string`의 `substr`로 만든 `copy`는 다른 곳에 글자를 복사했습니다.
- `string_view`는 주소와 길이 두 개뿐인 작은 값이라 23-9의 표대로 값으로 받습니다.

| 멤버 | 뜻 |
|---|---|
| `size()`, `empty()` | 글자 수, 비었는지 |
| `[i]` | i번째 글자 읽기. 쓰기는 안 된다 |
| `substr(pos, n)` | 일부분을 보는 새 뷰 |
| `find(x)` | 위치 찾기, 없으면 `string_view::npos` |
| `string(view)` | 뷰가 보는 글자를 복사해 `string` 만들기 |

`string_view`는 `string`으로 저절로 바뀌지 않습니다. `string` 매개변수에 넘기거나 `stoi`처럼 `string`을 받는 함수에 넘기려면 `string(view)`로 복사본을 만듭니다.

`string_view`는 글자의 주인이 아닙니다. 주인인 `string`이 사라지면 뷰는 사라진 메모리를 가리킵니다. 함수 안의 지역 `string`을 뷰로 돌려주는 것이 대표적인 실수입니다.

```cpp
#include <iostream>
#include <string>
#include <string_view>
#include <vector>
using namespace std;

string_view MakeTitle(const string& name)
{
    string title = name + ", Knight of the North";
    return title;
}

int main()
{
    string_view title = MakeTitle("Arin");
    vector<string> logs(100, "Slime appeared! Slime appeared!");
    cout << "칭호: " << title << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
칭호: Slime appeared! Slime app
```

`MakeTitle`이 끝나면 지역 변수 `title`의 소멸자가 글자가 든 힙 메모리를 돌려줍니다. `main`의 `title`은 돌려준 메모리를 가리키는 뷰이고, 문자열 100개를 새로 만들면서 그 메모리가 다시 쓰였습니다. 그래서 칭호 자리에 `logs`의 글자가 보이고, 길이는 원래 칭호의 길이만큼 잘려 있습니다. 실행할 때마다 결과가 다를 수 있고, Visual Studio의 Debug 구성에서는 알아볼 수 없는 글자가 나오기도 합니다. 컴파일러는 이 코드를 오류로 잡지 않습니다. `MakeTitle`의 반환형을 `string`으로 바꾸면 해결됩니다. 새로 만든 문자열은 값으로 돌려준다는 23-9의 규칙 그대로입니다. 같은 이유로 `string_view`를 클래스의 멤버로 저장하지 않습니다.

| 상황 | 쓸 형식 |
|---|---|
| 읽기만 하는 문자열 매개변수 | `const string&` |
| 문자열을 잘라 보며 분석하는 도우미 함수의 매개변수 | `string_view` |
| 함수가 새로 만든 문자열을 돌려줄 때 | `string` |
| 클래스의 멤버 | `string` |

이 과정에서는 문자열 매개변수를 기본으로 `const string&`로 받고, 문자열을 나누고 검사하는 도우미 함수에만 `string_view`를 씁니다.

### 23-11 `optional`

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

상점에서 아이템 이름으로 가격을 찾는 함수는 찾는 아이템이 없을 수 있습니다. C에서는 이럴 때 `-1` 같은 특별한 값을 돌려주었습니다.

```cpp
int FindPrice(const string& name) const;   // 없으면 -1

gold -= shop.FindPrice("Bomb");             // 검사를 잊음
```

골드가 500일 때 이 줄을 실행하면 팔지 않는 `Bomb`을 사고 골드가 501로 늘어납니다. 반환형 `int`만 봐서는 "없을 수 있다"는 사실을 알 수 없고, 검사를 잊어도 컴파일러가 아무 말을 하지 않습니다.

**`optional`**은 "값이 하나 있거나, 없거나"를 담는 형식입니다. `#include <optional>`로 쓰고, `optional<int>`는 `int` 하나가 들어 있거나 비어 있습니다.

| 코드 | 뜻 |
|---|---|
| `return item.price;` | 값이 든 `optional`을 돌려준다 |
| `return nullopt;` | 빈 `optional`을 돌려준다 |
| `if (price)`, `price.has_value()` | 값이 들어 있으면 `true` |
| `*price` | 들어 있는 값. 비었는지 먼저 확인한다 |
| `price.value_or(0)` | 값이 있으면 그 값, 비었으면 `0` |
| `price.value()` | 들어 있는 값. 비었으면 예외 `bad_optional_access` (Chapter 20) |

```cpp
#include <iostream>
#include <optional>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

class Shop
{
public:
    optional<int> FindPrice(const string& name) const
    {
        for (const Item& item : m_items)
        {
            if (item.name == name)
            {
                return item.price;
            }
        }
        return nullopt;
    }

private:
    vector<Item> m_items = {{"Potion", 50}, {"Elixir", 200}, {"Sword", 300}};
};

int main()
{
    Shop shop;
    int gold = 500;

    if (auto price = shop.FindPrice("Elixir"))
    {
        gold -= *price;
        cout << "Elixir 구입, 남은 골드: " << gold << endl;
    }

    if (auto price = shop.FindPrice("Bomb"))
    {
        gold -= *price;
        cout << "Bomb 구입, 남은 골드: " << gold << endl;
    }
    else
    {
        cout << "Bomb은 팔지 않습니다" << endl;
    }

    cout << "Sword 가격: " << shop.FindPrice("Sword").value_or(0) << endl;
    cout << "Bomb 가격: " << shop.FindPrice("Bomb").value_or(0) << endl;
    return 0;
}
```

**실행 결과**

```text
Elixir 구입, 남은 골드: 300
Bomb은 팔지 않습니다
Sword 가격: 300
Bomb 가격: 0
```

- `if (auto price = shop.FindPrice("Elixir"))`는 조건 자리에서 변수 `price`를 선언하고 그 `price`를 조건으로 씁니다. `optional`을 조건에 쓰면 값이 있을 때 `true`입니다. `price`는 이 `if`와 `else` 안에서만 쓸 수 있습니다.
- 값이 있을 때만 `*price`로 꺼내므로 `Bomb`에서는 골드가 바뀌지 않았습니다.
- `value_or(0)`은 없을 때 쓸 기본값을 정해 한 줄로 꺼냅니다.

`-1` 버전과 달리 검사를 잊으면 빌드되지 않습니다. `optional<int>`는 `int`가 아니기 때문입니다. `main`에 `gold -= shop.FindPrice("Bomb");`을 넣으면 다음 오류가 납니다.

```text
main.cpp(55): error C2679: 이항 '-=': 오른쪽 피연산자로 'std::optional<int>' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
```

"없음"을 알리는 방법은 여러 가지이고 쓰임이 조금씩 다릅니다.

| 방법 | 선언 예 | 없을 때 | 알맞은 경우 |
|---|---|---|---|
| 특별한 값 | `int FindPrice(...)` | `-1` | 쓰지 않는다. 검사를 잊어도 빌드된다 |
| 예외 | `int GetPrice(...)` | `throw` | 없으면 계속할 수 없는 오류일 때 (Chapter 20) |
| 포인터 | `const Item* FindItem(...)` | `nullptr` | 컨테이너 안의 객체 자체를 가리켜야 할 때 |
| 반복자 | `map`의 `find` | `end()` | 컨테이너의 함수를 그대로 쓸 때 (Chapter 18) |
| `optional` | `optional<int> FindPrice(...)` | `nullopt` | 없을 수 있는 값을 돌려줄 때 |

`optional<T>`는 값을 복사해 담습니다. 찾은 객체를 고쳐야 하거나 객체가 크면 포인터를 돌려주고, 작은 값이나 새로 계산한 결과는 `optional`로 돌려줍니다.

### 23-12 `[[nodiscard]]`

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

`[[fallthrough]]`처럼 컴파일러에게 코드의 의도를 알려 주는 표시를 **특성**이라고 했습니다(Chapter 04). **`[[nodiscard]]`**는 함수 앞에 붙이는 특성으로, "이 함수의 반환값을 버리지 말라"는 뜻입니다. 반환값을 쓰지 않고 함수만 부르면 컴파일러가 경고합니다.

반환값으로 성공과 실패를 알리는 함수는 호출한 쪽이 결과를 확인해야 의미가 있습니다. 아래 `TryBuy`는 골드가 모자라면 `false`를 돌려주는데, `main`이 결과를 보지 않았습니다.

```cpp
#include <iostream>
using namespace std;

[[nodiscard]] bool TryBuy(int& gold, int price)
{
    if (gold < price)
    {
        return false;
    }
    gold -= price;
    return true;
}

int main()
{
    int gold = 100;
    TryBuy(gold, 300);
    cout << "Sword를 샀습니다. 남은 골드: " << gold << endl;
    return 0;
}
```

**빌드 결과**

```text
main.cpp(17): warning C4834: [[nodiscard]] 특성이 포함된 함수의 반환 값을 버리는 중입니다.
```

![오류 목록 창에 nodiscard 경고 C4834가 표시된 화면](./img/23-nodiscard-01-c4834.png)

**실행 결과**

```text
Sword를 샀습니다. 남은 골드: 100
```

- 경고 C4834는 `[[nodiscard]]`가 붙은 함수의 반환값을 버렸다는 뜻입니다. 경고이므로 프로그램은 만들어지고 실행됩니다.
- 실행 결과가 경고의 이유를 보여 줍니다. 구입은 실패했는데 결과를 보지 않았으므로 샀다는 문장이 나왔고, 골드는 그대로 100입니다.

반환값을 조건에 쓰면 경고가 사라지고 동작도 맞습니다.

```cpp
if (TryBuy(gold, 300))
{
    cout << "Sword를 샀습니다. 남은 골드: " << gold << endl;
}
else
{
    cout << "골드가 부족합니다. 가진 골드: " << gold << endl;
}
```

표준 라이브러리에도 `[[nodiscard]]`가 붙은 함수가 많습니다. `vector`의 `empty()`는 비었는지 묻기만 하는데, 이름 때문에 `clear()` 대신 `logs.empty();`라고 쓰는 실수가 흔합니다. 이 줄은 다음 경고를 냅니다.

```text
main.cpp(9): warning C4858: 반환 값을 삭제하는 중: This member function returns a bool indicating whether the collection is empty and has no other effects. It is not useful to call this member function and discard the return value. Use the 'clear()' member function if you want to erase all elements.
```

Visual Studio의 표준 라이브러리는 `[[nodiscard]]`에 이유 문장을 적어 두었기 때문에 경고 번호가 C4858이고 이유가 함께 나옵니다.

| `[[nodiscard]]`를 붙일 함수 | 예 | 반환값을 버리면 |
|---|---|---|
| 성공과 실패를 반환값으로 알리는 함수 | `bool TryBuy(...)` | 실패를 모르고 지나간다 |
| 결과만 돌려주고 다른 일은 하지 않는 함수 | `optional<int> FindPrice(...)` | 부른 의미가 없다 |
| 새 객체를 만들어 돌려주는 함수 | `unique_ptr<Monster> CreateMonster(...)` | 만든 객체가 바로 사라진다 |

반환값을 일부러 버릴 때는 `static_cast<void>(TryBuy(gold, 50));`처럼 `void`로 바꿔 "알고 버린다"는 것을 드러내면 경고가 나오지 않습니다.

### 23-13 뜻이 드러나는 매개변수

함수를 부르는 줄만 보고 인자의 뜻을 알 수 있어야 잘못 쓰기 어렵습니다. 아래 두 호출은 무슨 뜻일까요?

```cpp
void StartGame(bool fullscreen, bool hardMode);
void AddReward(int gold, int exp);

StartGame(true, false);
arin.AddReward(120, 50);
```

선언을 열어 보기 전에는 알 수 없습니다. `true`가 전체 화면인지 어려움 난이도인지, `120`이 골드인지 경험치인지 호출하는 줄에는 정보가 없습니다. 이 코드를 쓴 사람이 창 모드에 어려움 난이도, 골드 50과 경험치 120을 의도했다면 두 줄 모두 순서가 거꾸로입니다. 그래도 형식이 같으므로 빌드도 실행도 문제없이 됩니다.

고치는 방법은 두 가지입니다.

- 예/아니요를 고르는 `bool` 매개변수는 `enum class`(Chapter 04)로 바꿉니다. 호출하는 줄에 `Fullscreen::No`처럼 값의 이름이 드러나고, `enum class`는 `bool`이나 다른 `enum class`로 저절로 바뀌지 않습니다.
- 뜻이 다른 같은 형식의 값은 각각을 작은 구조체로 감쌉니다. 생성자에 `explicit`(Chapter 22)을 붙여 `int`가 저절로 바뀌지 않게 하면, 호출하는 쪽이 `Gold(50)`처럼 이름을 적어야만 합니다. 이렇게 같은 `int`라도 뜻에 따라 다른 형식을 쓰는 것을 **강한 형식**이라고 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

enum class Fullscreen
{
    No,
    Yes
};

enum class Difficulty
{
    Normal,
    Hard
};

struct Gold
{
    explicit Gold(int amount)
        : value(amount)
    {
    }

    int value;
};

struct Exp
{
    explicit Exp(int amount)
        : value(amount)
    {
    }

    int value;
};

void StartGame(Fullscreen fullscreen, Difficulty difficulty)
{
    cout << "전체 화면: " << (fullscreen == Fullscreen::Yes ? "예" : "아니요");
    cout << ", 난이도: " << (difficulty == Difficulty::Hard ? "어려움" : "보통") << endl;
}

class Player
{
public:
    explicit Player(const string& name)
        : m_name(name), m_gold(0), m_exp(0)
    {
    }

    void AddReward(Gold gold, Exp exp)
    {
        m_gold += gold.value;
        m_exp += exp.value;
    }

    void PrintStatus() const
    {
        cout << m_name << " 골드 " << m_gold << ", 경험치 " << m_exp << endl;
    }

private:
    string m_name;
    int m_gold;
    int m_exp;
};

int main()
{
    StartGame(Fullscreen::No, Difficulty::Hard);

    Player arin("Arin");
    arin.AddReward(Gold(50), Exp(120));
    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
전체 화면: 아니요, 난이도: 어려움
Arin 골드 50, 경험치 120
```

`Gold`와 `Exp`는 `int` 하나만 가진 작은 구조체라서 값으로 받습니다. 실행 속도는 `int`를 넘길 때와 거의 같습니다. 이 프로그램의 `main`에 앞의 실수 네 가지를 넣으면 모두 빌드 단계에서 잡힙니다.

```cpp
StartGame(true, false);
StartGame(Difficulty::Hard, Fullscreen::No);
arin.AddReward(120, 50);
arin.AddReward(Exp(120), Gold(50));
```

```text
main.cpp(75): error C2664: 'void StartGame(Fullscreen,Difficulty)': 인수 1을(를) 'bool'에서 'Fullscreen'(으)로 변환할 수 없습니다.
main.cpp(76): error C2664: 'void StartGame(Fullscreen,Difficulty)': 인수 1을(를) 'Difficulty'에서 'Fullscreen'(으)로 변환할 수 없습니다.
main.cpp(77): error C2664: 'void Player::AddReward(Gold,Exp)': 인수 1을(를) 'int'에서 'Gold'(으)로 변환할 수 없습니다.
main.cpp(78): error C2664: 'void Player::AddReward(Gold,Exp)': 인수 1을(를) 'Exp'에서 'Gold'(으)로 변환할 수 없습니다.
```

| 실수 | 오류 이유 |
|---|---|
| `StartGame(true, false)` | `bool`은 `Fullscreen`으로 바뀌지 않는다 |
| `StartGame(Difficulty::Hard, Fullscreen::No)` | 다른 `enum class`끼리는 바뀌지 않는다 |
| `AddReward(120, 50)` | `Gold`의 생성자가 `explicit`이다 |
| `AddReward(Exp(120), Gold(50))` | `Exp`와 `Gold`는 다른 형식이다 |

모든 매개변수를 감쌀 필요는 없습니다. 같은 형식의 매개변수가 둘 이상 나란히 있을 때(`int gold, int exp`), `bool` 매개변수가 있을 때, 같은 `int`인데 단위가 다를 때(초와 밀리초) 감쌉니다.

### 23-14 클래스 상수

C에서는 상수를 `#define MAX_LEVEL 99`나 전역 `const` 변수로 만들었습니다. `#define`은 형식이 없는 글자 바꾸기이고, 전역 상수는 어느 클래스에 속한 값인지 이름만으로 알 수 없습니다.

클래스에 속한 상수는 클래스 안에 **`static constexpr`**로 둡니다. `static`(Chapter 11)이므로 객체마다 따로 있지 않고 클래스에 하나만 있으며, `constexpr`(Chapter 02)이므로 컴파일 시간 상수입니다. 바깥에서는 `Player::MaxLevel`로 씁니다. `string`처럼 `constexpr`로 만들 수 없는 형식의 상수는 **`static inline const`**로 둡니다. 이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

클래스 상수는 컴파일 시간 상수이므로 `std::array`의 크기와 `switch`의 `case`에도 쓸 수 있습니다.

```cpp
#include <array>
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    static constexpr int MaxLevel = 99;
    static constexpr int MaxSlots = 3;
    static inline const string DefaultName = "Hero";

    Player()
        : m_name(DefaultName), m_level(1)
    {
    }

    explicit Player(const string& name)
        : m_name(name), m_level(1)
    {
    }

    void LevelUp(int amount)
    {
        m_level += amount;
        if (m_level > MaxLevel)
        {
            m_level = MaxLevel;
        }
    }

    void Equip(int slot, const string& item)
    {
        if (slot >= 0 && slot < MaxSlots)
        {
            m_slots[slot] = item;
        }
    }

    void PrintStatus() const
    {
        cout << m_name << " Lv." << m_level;
        switch (m_level)
        {
        case 1:
            cout << " (초보)";
            break;
        case MaxLevel:
            cout << " (최고 레벨)";
            break;
        default:
            break;
        }
        cout << endl;

        for (int i = 0; i < MaxSlots; i++)
        {
            cout << "  슬롯 " << i << ": " << (m_slots[i].empty() ? "-" : m_slots[i]) << endl;
        }
    }

private:
    string m_name;
    int m_level;
    array<string, MaxSlots> m_slots;
};

int main()
{
    Player hero;
    hero.PrintStatus();

    Player arin("Arin");
    arin.LevelUp(150);
    arin.Equip(0, "Sword");
    arin.Equip(2, "Shield");
    arin.PrintStatus();

    cout << "최대 레벨: " << Player::MaxLevel << endl;
    cout << "기본 이름: " << Player::DefaultName << endl;
    return 0;
}
```

**실행 결과**

```text
Hero Lv.1 (초보)
  슬롯 0: -
  슬롯 1: -
  슬롯 2: -
Arin Lv.99 (최고 레벨)
  슬롯 0: Sword
  슬롯 1: -
  슬롯 2: Shield
최대 레벨: 99
기본 이름: Hero
```

- 이름 없이 만든 `hero`는 `DefaultName`을 이름으로 씁니다.
- `LevelUp(150)`을 해도 레벨은 `MaxLevel`에서 멈추고, `case MaxLevel:`에 걸려 "(최고 레벨)"이 붙습니다.
- `array<string, MaxSlots>`의 크기 자리에 클래스 상수를 썼습니다. 칸 수를 바꿀 때 `MaxSlots` 한 곳만 고치면 배열 크기, `Equip`의 검사, 출력 반복문이 모두 따라 바뀝니다.

두 상수 모두 클래스 안의 선언 한 줄로 끝나고, 클래스 밖에 따로 정의를 적을 필요가 없습니다. `DefaultName`에서 `inline`을 빠뜨리면 다음 오류가 납니다.

```text
main.cpp(11): error C2864: 'Player::DefaultName': in-class initializer가 있는 정적 데이터 멤버은(는) volatile이 아닌 const 정수 형식을 포함하거나 'inline'으로 지정되어야 합니다.
```

"클래스 안에서 초기화하는 `static` 멤버는 `const` 정수 형식이거나 `inline`이어야 한다"는 뜻입니다. 이 과정에서는 정수 상수는 `static constexpr`, 그 밖의 형식은 `static inline const`로 씁니다.

| 방법 | 예 | 형식 | 속한 곳 |
|---|---|---|---|
| C의 매크로 | `#define MAX_LEVEL 99` | 없음. 글자 바꾸기 | 파일 전체 |
| 전역 상수 | `const int MaxLevel = 99;` | 있음 | 파일 전체 |
| 클래스 상수 | `static constexpr int MaxLevel = 99;` | 있음 | `Player` |

### 23-15 불변식을 지키는 API

**불변식**은 객체가 살아 있는 동안 언제나 참이어야 하는 조건입니다. `Player`라면 "이름은 비어 있지 않다", "`0 <= HP <= 최대 HP`", "직업은 전사와 마법사 가운데 하나다"가 불변식입니다. 멤버를 `private`으로 숨기는 이유가 이 불변식을 지키기 위해서입니다. 그런데 공개한 함수가 아무 값이나 받아들이면 숨긴 의미가 없습니다.

```cpp
Player(const string& name, int maxHp, int job);   // 아무 값이나 받음
void SetHp(int hp);                                // m_hp = hp;
void SetJob(int job);                              // 0 전사, 1 마법사

arin.SetHp(-80);              // HP가 음수
arin.SetJob(7);               // 없는 직업
Player nobody("", -5, 1);     // 빈 이름, 음수 HP
```

세 줄 모두 빌드되고, 불변식이 깨진 `Player`가 생깁니다. 불변식을 지키는 API는 다음 세 가지 방법을 씁니다.

| 방법 | 고치기 전 | 고친 뒤 |
|---|---|---|
| 값을 그대로 넣는 setter 대신 뜻이 있는 함수 | `SetHp(int hp)` | 범위 안으로 자르는 `TakeDamage(int amount)`, `Heal(int amount)` |
| 생성자에서 검사 | 아무 값이나 받음 | 잘못된 값이면 예외 (Chapter 20) |
| 잘못된 값을 만들 수 없는 형식 | `int job` | `enum class Job` |

```cpp
#include <iostream>
#include <stdexcept>
#include <string>
using namespace std;

enum class Job
{
    Warrior,
    Mage
};

class Player
{
public:
    Player(const string& name, int maxHp, Job job)
        : m_name(name), m_hp(maxHp), m_maxHp(maxHp), m_job(job)
    {
        if (name.empty())
        {
            throw invalid_argument("이름이 비어 있습니다");
        }
        if (maxHp <= 0)
        {
            throw invalid_argument("최대 HP는 1 이상이어야 합니다");
        }
    }

    void TakeDamage(int amount)
    {
        if (amount > 0)
        {
            m_hp = (amount >= m_hp) ? 0 : m_hp - amount;
        }
    }

    void Heal(int amount)
    {
        if (amount > 0)
        {
            m_hp = (m_hp + amount > m_maxHp) ? m_maxHp : m_hp + amount;
        }
    }

    void PrintStatus() const
    {
        cout << "[" << m_name << "] HP " << m_hp << "/" << m_maxHp << " ";
        cout << (m_job == Job::Warrior ? "전사" : "마법사") << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    Job m_job;
};

int main()
{
    Player arin("Arin", 120, Job::Warrior);
    arin.TakeDamage(200);
    arin.PrintStatus();
    arin.Heal(9999);
    arin.PrintStatus();
    arin.TakeDamage(-50);
    arin.PrintStatus();

    try
    {
        Player nobody("", -5, Job::Mage);
        nobody.PrintStatus();
    }
    catch (const invalid_argument& e)
    {
        cout << "만들 수 없음: " << e.what() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[Arin] HP 0/120 전사
[Arin] HP 120/120 전사
[Arin] HP 120/120 전사
만들 수 없음: 이름이 비어 있습니다
```

- `TakeDamage(200)`은 HP를 0에서 멈추고 `Heal(9999)`는 최대 HP에서 멈춥니다. 음수 피해로 회복하는 꼼수도 무시됩니다. 바깥에서 어떤 값을 넘겨도 `0 <= HP <= 최대 HP`가 깨지지 않습니다.
- 잘못된 값으로 만들려고 하면 생성자가 예외를 던지므로 잘못된 `Player`는 아예 생기지 않습니다(Chapter 20).
- 직업은 `Job::Warrior`, `Job::Mage` 말고는 쓸 수 없으므로 7번 직업 같은 것은 만들 수 없습니다.

공개 함수를 만들 때마다 "이 함수로 불변식을 깨뜨릴 수 있는가"를 묻습니다. 깨뜨릴 수 있다면 검사를 넣거나 함수의 모양을 바꿉니다.

### 23-16 종합: `Inventory` API 다듬기

가방 클래스 하나를 이 장의 방법으로 고칩니다. 고치기 전의 공개 함수는 다음과 같습니다. 동작은 하지만 이 장에서 본 문제를 거의 다 갖고 있습니다.

```cpp
struct Item
{
    string name;
    int price;
    int count;
    bool isQuest;
};

class Inventory
{
public:
    vector<Item>& GetItems();
    int FindItem(string name);                                       // 없으면 -1
    void AddItem(string name, int price, int count, bool isQuest);
    bool UseItem(string name);
    int GetTotalPrice();
    void Print();
};
```

이 클래스로는 다음 세 줄이 아무 경고 없이 빌드됩니다.

```cpp
bag.AddItem("Elixir", 3, 200, false);   // 가격 200, 개수 3을 거꾸로 씀
bag.AddItem("Ether", 30, 2, true);      // 일반 아이템인데 퀘스트 아이템이 됨
bag.GetItems().clear();                 // 퀘스트 아이템까지 통째로 지움
```

고칠 곳을 절에 맞춰 정리하면 다음과 같습니다.

| 고치기 전 | 고친 뒤 | 절 |
|---|---|---|
| `int GetTotalPrice()`, `void Print()` | 끝에 `const` | 23-2, 23-3 |
| `vector<Item>& GetItems()` | `const vector<Item>& GetItems() const` | 23-5 |
| `GetItems()[i]`로 꺼내기 | `const Item& operator[](size_t) const` | 23-6 |
| 부를 때마다 다시 더하는 합계 | `mutable` 캐시 | 23-7 |
| `string name` 매개변수 | 찾기는 `string_view`, 보관할 `Item`은 값 + `std::move` | 23-9, 23-10 |
| `-1`을 돌려주는 `FindItem` | `optional<size_t> Find(...) const` | 23-11 |
| 결과를 버려도 되는 `UseItem` | `[[nodiscard]] bool Use(...)` | 23-12 |
| `int price`, `bool isQuest` | `Gold price`, `enum class ItemKind` | 23-13 |
| 칸 수 제한 없음 | `static constexpr int MaxSlots = 4;` | 23-14 |
| 개수 0 이하도 넣을 수 있음 | `Add`가 검사하고 실패를 알림 | 23-15 |

고친 뒤의 클래스와 같은 시나리오입니다.

```cpp
#include <iostream>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
#include <vector>
using namespace std;

enum class ItemKind
{
    Normal,
    Quest
};

struct Gold
{
    explicit Gold(int amount)
        : value(amount)
    {
    }

    int value;
};

struct Item
{
    string name;
    Gold price;
    int count;
    ItemKind kind;
};

class Inventory
{
public:
    static constexpr int MaxSlots = 4;

    [[nodiscard]] bool Add(Item item)
    {
        if (item.count <= 0 || static_cast<int>(m_items.size()) >= MaxSlots)
        {
            return false;
        }
        m_items.push_back(std::move(item));
        m_totalValid = false;
        return true;
    }

    [[nodiscard]] bool Use(string_view name)
    {
        optional<size_t> index = Find(name);
        if (!index || m_items[*index].kind == ItemKind::Quest)
        {
            return false;
        }
        m_items[*index].count--;
        if (m_items[*index].count == 0)
        {
            m_items.erase(m_items.begin() + *index);
        }
        m_totalValid = false;
        return true;
    }

    optional<size_t> Find(string_view name) const
    {
        for (size_t i = 0; i < m_items.size(); i++)
        {
            if (m_items[i].name == name)
            {
                return i;
            }
        }
        return nullopt;
    }

    const Item& operator[](size_t index) const
    {
        return m_items[index];
    }

    const vector<Item>& GetItems() const
    {
        return m_items;
    }

    int GetTotalPrice() const
    {
        if (!m_totalValid)
        {
            m_cachedTotal = 0;
            for (const Item& item : m_items)
            {
                m_cachedTotal += item.price.value * item.count;
            }
            m_totalValid = true;
        }
        return m_cachedTotal;
    }

    void Print() const
    {
        for (const Item& item : m_items)
        {
            cout << item.name << " x" << item.count;
            cout << (item.kind == ItemKind::Quest ? "(퀘스트) " : " ");
        }
        cout << "| 총 가치 " << GetTotalPrice() << endl;
    }

private:
    vector<Item> m_items;
    mutable int m_cachedTotal = 0;
    mutable bool m_totalValid = false;
};

int main()
{
    Inventory bag;
    if (!bag.Add({"Potion", Gold(50), 3, ItemKind::Normal}) ||
        !bag.Add({"Old Map", Gold(0), 1, ItemKind::Quest}))
    {
        cout << "넣지 못했습니다" << endl;
    }
    if (bag.Use("Potion"))
    {
        cout << "Potion 사용" << endl;
    }
    if (!bag.Use("Old Map"))
    {
        cout << "Old Map은 쓸 수 없습니다" << endl;
    }
    if (auto index = bag.Find("Old Map"))
    {
        cout << "Old Map " << bag[*index].count << "개" << endl;
    }
    if (!bag.Add({"Ether", Gold(30), 0, ItemKind::Normal}))
    {
        cout << "Ether를 넣지 못했습니다" << endl;
    }
    bag.Print();
    return 0;
}
```

**실행 결과**

```text
Potion 사용
Old Map은 쓸 수 없습니다
Old Map 1개
Ether를 넣지 못했습니다
Potion x2 Old Map x1(퀘스트) | 총 가치 100
```

- `Use`는 퀘스트 아이템을 거절하고, `Add`는 개수가 0인 `Ether`를 거절합니다. 두 함수에 `[[nodiscard]]`가 있어서 결과를 확인하는 `if`를 빠뜨리면 경고가 납니다.
- `Find`는 `optional<size_t>`를 돌려주므로 `-1`과 비교할 일이 없고, 꺼낸 번호로 `const` 버전 `operator[]`를 씁니다.
- `Item`을 만드는 줄에 `Gold(50)`, `ItemKind::Normal`처럼 값의 뜻이 드러납니다.
- `Inventory`는 `const` 버전의 `operator[]`만 공개합니다. 바깥에서 아이템을 고칠 수 있으면 퀘스트 아이템을 일반 아이템으로 바꾸는 식으로 규칙을 깰 수 있기 때문입니다.

고치기 전에 빌드되던 세 줄을 새 클래스에 맞춰 `main` 끝에 넣으면 모두 오류가 됩니다.

```cpp
bag.Add({"Elixir", 3, Gold(200), ItemKind::Normal});
bag.Add({"Ether", Gold(30), 2, true});
bag.GetItems().clear();
```

```text
main.cpp(142): error C2664: 'bool Inventory::Add(Item)': 인수 1을(를) 'initializer list'에서 'Item'(으)로 변환할 수 없습니다.
main.cpp(143): error C2664: 'bool Inventory::Add(Item)': 인수 1을(를) 'initializer list'에서 'Item'(으)로 변환할 수 없습니다.
main.cpp(144): error C2662: 'void std::vector<Item,std::allocator<Item>>::clear(void) noexcept': 'this' 포인터를 'const std::vector<Item,std::allocator<Item>>'에서 'std::vector<Item,std::allocator<Item>> &'(으)로 변환할 수 없습니다.
```

| 잘못 쓴 줄 | 막아 준 설계 |
|---|---|
| 가격과 개수의 순서를 바꿈 | 가격이 `explicit` 생성자를 가진 `Gold`라서 `int`와 섞이지 않는다 |
| 종류 자리에 `true` | 종류가 `enum class ItemKind`라서 `bool`이 들어가지 않는다 |
| 목록을 통째로 지움 | `GetItems`가 `const vector<Item>&`를 돌려준다 |

실수를 줄이는 API는 사용자에게 조심하라고 부탁하지 않고, 실수를 빌드되지 않는 코드로 만듭니다. 공개할 선언을 헤더에 어떻게 담을지는 Chapter 24에서 다룹니다.

## 연습문제

정답 코드는 입력 안내문을 출력하지 않습니다. 입력 예의 값을 그대로 입력하면 출력 예와 같은 결과가 나옵니다. 여러 줄을 읽는 문제는 입력이 끝나면 새 줄의 맨 앞에서 `Ctrl + Z`를 누르고 `Enter`를 칩니다.

### 쉬움

#### 1. C2662 고치기

아래 클래스와 함수를 쓰면 `PrintMonster`에서 오류 C2662가 납니다. `PrintMonster`는 그대로 두고 클래스만 고치세요. `main`에서 일반 객체 `Slime`(HP 30)과 `const` 객체 `Goblin`(HP 45)을 만들어 둘 다 `PrintMonster`로 출력합니다.

```cpp
class Monster
{
public:
    Monster(const string& name, int hp)
        : m_name(name), m_hp(hp)
    {
    }

    const string& GetName()
    {
        return m_name;
    }

    int GetHp()
    {
        return m_hp;
    }

private:
    string m_name;
    int m_hp;
};

void PrintMonster(const Monster& monster)
{
    cout << monster.GetName() << " HP " << monster.GetHp() << endl;
}
```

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

class Monster
{
public:
    Monster(const string& name, int hp)
        : m_name(name), m_hp(hp)
    {
    }

    const string& GetName() const
    {
        return m_name;
    }

    int GetHp() const
    {
        return m_hp;
    }

private:
    string m_name;
    int m_hp;
};

void PrintMonster(const Monster& monster)
{
    cout << monster.GetName() << " HP " << monster.GetHp() << endl;
}

int main()
{
    Monster slime("Slime", 30);
    const Monster goblin("Goblin", 45);
    PrintMonster(slime);
    PrintMonster(goblin);
    return 0;
}
```

두 getter는 멤버를 읽기만 하므로 끝에 `const`를 붙입니다. `const Monster&`로 받은 `monster`와 `const` 객체 `goblin`에서 모두 부를 수 있게 됩니다.

</details>

#### 2. 읽기 전용 목록 내보이기

파티원 이름을 `vector<string>` 멤버로 가진 `Party` 클래스를 만드세요. 이름을 넣는 `Add`와 목록을 읽기 전용으로 돌려주는 `GetNames`를 공개합니다. 인원 수 `n`과 이름 `n`개를 입력받아 파티에 넣은 뒤, `const Party&`를 받는 `PrintParty` 함수로 출력합니다.

**입력 예**

```text
3
Arin Bora Dana
```

**출력 예**

```text
파티 3명: Arin Bora Dana
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Party
{
public:
    void Add(const string& name)
    {
        m_names.push_back(name);
    }

    const vector<string>& GetNames() const
    {
        return m_names;
    }

private:
    vector<string> m_names;
};

void PrintParty(const Party& party)
{
    cout << "파티 " << party.GetNames().size() << "명:";
    for (const string& name : party.GetNames())
    {
        cout << " " << name;
    }
    cout << endl;
}

int main()
{
    int n = 0;
    cin >> n;
    Party party;
    for (int i = 0; i < n; i++)
    {
        string name;
        cin >> name;
        party.Add(name);
    }
    PrintParty(party);
    return 0;
}
```

`GetNames`는 `const` 멤버 함수이고 `const vector<string>&`를 돌려줍니다. 복사 없이 읽을 수 있고, 바깥에서 `push_back`이나 `clear`로 목록을 바꿀 수는 없습니다.

</details>

#### 3. `operator[]`의 두 버전

점수 세 개를 `vector<int>` 멤버로 가진 `ScoreBoard` 클래스에 `int& operator[](size_t i)`와 `const int& operator[](size_t i) const`를 만드세요. 점수 세 개와 고칠 칸 번호, 새 점수를 입력받습니다. `main`에서 일반 객체에 `[]`로 점수를 고치고, `const ScoreBoard&`를 받는 `PrintScores` 함수로 출력합니다.

**입력 예**

```text
70 85 90
1 95
```

**출력 예**

```text
0: 70
1: 95
2: 90
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

class ScoreBoard
{
public:
    ScoreBoard(int a, int b, int c)
        : m_scores{a, b, c}
    {
    }

    size_t GetCount() const
    {
        return m_scores.size();
    }

    int& operator[](size_t i)
    {
        return m_scores[i];
    }

    const int& operator[](size_t i) const
    {
        return m_scores[i];
    }

private:
    vector<int> m_scores;
};

void PrintScores(const ScoreBoard& board)
{
    for (size_t i = 0; i < board.GetCount(); i++)
    {
        cout << i << ": " << board[i] << endl;
    }
}

int main()
{
    int a = 0;
    int b = 0;
    int c = 0;
    size_t index = 0;
    int score = 0;
    cin >> a >> b >> c >> index >> score;

    ScoreBoard board(a, b, c);
    board[index] = score;
    PrintScores(board);
    return 0;
}
```

`main`의 `board[index]`는 일반 버전이라 `int&`를 돌려받아 대입할 수 있습니다. `PrintScores` 안의 `board[i]`는 `const` 버전이 불리므로 읽기만 됩니다.

</details>

#### 4. 명령어 앞부분 검사

`bool StartsWith(string_view text, string_view prefix)`를 만드세요. 명령어를 한 줄씩 입력받아 `"use "`로 시작하면 아이템 사용, `"attack "`으로 시작하면 공격 대상, 그 밖에는 알 수 없는 명령으로 출력합니다. 명령어 뒤의 이름은 `string_view`의 `substr`로 꺼냅니다.

**입력 예**

```text
use Potion
attack Slime
run
^Z
```

**출력 예**

```text
아이템 사용: Potion
공격 대상: Slime
알 수 없는 명령: run
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <string_view>
using namespace std;

bool StartsWith(string_view text, string_view prefix)
{
    return text.substr(0, prefix.size()) == prefix;
}

int main()
{
    string line;
    while (getline(cin, line))
    {
        string_view command = line;
        if (StartsWith(command, "use "))
        {
            cout << "아이템 사용: " << command.substr(4) << endl;
        }
        else if (StartsWith(command, "attack "))
        {
            cout << "공격 대상: " << command.substr(7) << endl;
        }
        else
        {
            cout << "알 수 없는 명령: " << command << endl;
        }
    }
    return 0;
}
```

`command`는 `line`의 글자를 보는 뷰이므로 `substr(4)`도 글자를 복사하지 않습니다. `line`이 살아 있는 반복 한 번 안에서만 `command`를 씁니다.

</details>

#### 5. 가격 찾기

`optional<int> FindPrice(const string& name)`을 만드세요. `Potion` 50, `Elixir` 200, `Sword` 300이 있습니다. 아이템 이름을 한 줄씩 입력받아 값이 있으면 가격을, 없으면 `없음`을 출력하고, 마지막에 `value_or(0)`으로 더한 합계를 출력합니다.

**입력 예**

```text
Potion
Bomb
Sword
^Z
```

**출력 예**

```text
Potion: 50
Bomb: 없음
Sword: 300
합계: 350
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <optional>
#include <string>
using namespace std;

optional<int> FindPrice(const string& name)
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
    return nullopt;
}

int main()
{
    string name;
    int total = 0;
    while (getline(cin, name))
    {
        optional<int> price = FindPrice(name);
        if (price)
        {
            cout << name << ": " << *price << endl;
        }
        else
        {
            cout << name << ": 없음" << endl;
        }
        total += price.value_or(0);
    }
    cout << "합계: " << total << endl;
    return 0;
}
```

값이 있는지 `if (price)`로 확인한 뒤 `*price`로 꺼냅니다. 합계에는 없을 때 0을 쓰도록 `value_or(0)`을 더합니다.

</details>

### 보통

#### 6. 클래스를 const 정확하게

아래 `Shop`을 그대로 쓰면 `const Shop&`를 받는 함수에서 빌드 오류가 납니다. `Shop`을 고쳐 다음 조건을 지키세요.

- 읽기만 하는 멤버 함수는 모두 `const`로 만든다.
- `GetItems`는 바깥에서 목록을 바꿀 수 없게 한다.
- `FindPrice`가 불린 횟수 `m_lookups`는 `const` 함수 안에서도 늘어나야 한다.

아이템 이름 두 개를 입력받아 `const Shop&`를 받는 `PrintShop` 함수에서 목록과 두 아이템의 가격, 조회 횟수를 출력합니다. 없는 아이템의 가격은 `-1`로 출력합니다.

```cpp
struct Item
{
    string name;
    int price;
};

class Shop
{
public:
    vector<Item>& GetItems()
    {
        return m_items;
    }

    int FindPrice(const string& name)
    {
        m_lookups++;
        for (const Item& item : m_items)
        {
            if (item.name == name)
            {
                return item.price;
            }
        }
        return -1;
    }

    int GetLookups()
    {
        return m_lookups;
    }

private:
    vector<Item> m_items = {{"Potion", 50}, {"Elixir", 200}, {"Sword", 300}};
    int m_lookups = 0;
};
```

**입력 예**

```text
Elixir Bomb
```

**출력 예**

```text
판매 목록: Potion Elixir Sword
Elixir: 200
Bomb: -1
조회 횟수: 2
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

class Shop
{
public:
    const vector<Item>& GetItems() const
    {
        return m_items;
    }

    int FindPrice(const string& name) const
    {
        m_lookups++;
        for (const Item& item : m_items)
        {
            if (item.name == name)
            {
                return item.price;
            }
        }
        return -1;
    }

    int GetLookups() const
    {
        return m_lookups;
    }

private:
    vector<Item> m_items = {{"Potion", 50}, {"Elixir", 200}, {"Sword", 300}};
    mutable int m_lookups = 0;
};

void PrintShop(const Shop& shop, const string& a, const string& b)
{
    cout << "판매 목록:";
    for (const Item& item : shop.GetItems())
    {
        cout << " " << item.name;
    }
    cout << endl;
    int priceA = shop.FindPrice(a);
    cout << a << ": " << priceA << endl;
    int priceB = shop.FindPrice(b);
    cout << b << ": " << priceB << endl;
    cout << "조회 횟수: " << shop.GetLookups() << endl;
}

int main()
{
    string a;
    string b;
    cin >> a >> b;
    Shop shop;
    PrintShop(shop, a, b);
    return 0;
}
```

- `GetItems`는 `const` 멤버 함수로 바꾸고 `const vector<Item>&`를 돌려줍니다.
- `FindPrice`와 `GetLookups`는 상점의 판매 목록을 바꾸지 않으므로 `const`입니다.
- 조회 횟수는 바깥에 보이는 상점의 상태가 아닌 통계이므로 `mutable`로 둡니다.

</details>

#### 7. 설정 한 줄 나누기

`key=value` 모양의 한 줄을 나누는 `optional<KeyValue> Split(string_view line)`을 만드세요. `KeyValue`는 `string_view key`와 `string_view value`를 가진 구조체입니다. `=`가 없거나 키 또는 값이 비어 있으면 `nullopt`를 돌려줍니다. 줄을 입력받아 나눈 결과를 출력합니다.

**입력 예**

```text
hp=120
name=Arin
level
=5
^Z
```

**출력 예**

```text
hp -> 120
name -> Arin
형식 오류: level
형식 오류: =5
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <optional>
#include <string>
#include <string_view>
using namespace std;

struct KeyValue
{
    string_view key;
    string_view value;
};

optional<KeyValue> Split(string_view line)
{
    size_t pos = line.find('=');
    if (pos == string_view::npos)
    {
        return nullopt;
    }
    KeyValue kv{line.substr(0, pos), line.substr(pos + 1)};
    if (kv.key.empty() || kv.value.empty())
    {
        return nullopt;
    }
    return kv;
}

int main()
{
    string line;
    while (getline(cin, line))
    {
        if (auto kv = Split(line))
        {
            cout << kv->key << " -> " << kv->value << endl;
        }
        else
        {
            cout << "형식 오류: " << line << endl;
        }
    }
    return 0;
}
```

`Split`이 돌려준 두 뷰는 `line`의 글자를 가리킵니다. `line`이 살아 있는 반복 한 번 안에서만 쓰므로 안전합니다. `optional`에 든 구조체의 멤버는 포인터처럼 `kv->key`로 읽습니다.

</details>

#### 8. 뜻이 드러나는 보상 함수

`explicit` 생성자를 가진 `Gold`, `Exp` 구조체와 `enum class Difficulty { Normal, Hard }`를 만드세요. `Player::AddReward(Gold gold, Exp exp, Difficulty difficulty)`는 어려움 난이도에서 보상을 두 배로 줍니다. 골드, 경험치, 난이도 글자(`normal` 또는 `hard`)를 두 번 입력받아 보상을 더한 뒤 상태를 출력합니다.

**입력 예**

```text
50 120 hard
30 40 normal
```

**출력 예**

```text
Arin 골드 130, 경험치 280
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Gold
{
    explicit Gold(int amount)
        : value(amount)
    {
    }

    int value;
};

struct Exp
{
    explicit Exp(int amount)
        : value(amount)
    {
    }

    int value;
};

enum class Difficulty
{
    Normal,
    Hard
};

class Player
{
public:
    explicit Player(const string& name)
        : m_name(name)
    {
    }

    void AddReward(Gold gold, Exp exp, Difficulty difficulty)
    {
        int rate = (difficulty == Difficulty::Hard) ? 2 : 1;
        m_gold += gold.value * rate;
        m_exp += exp.value * rate;
    }

    void PrintStatus() const
    {
        cout << m_name << " 골드 " << m_gold << ", 경험치 " << m_exp << endl;
    }

private:
    string m_name;
    int m_gold = 0;
    int m_exp = 0;
};

int main()
{
    Player arin("Arin");
    for (int i = 0; i < 2; i++)
    {
        int gold = 0;
        int exp = 0;
        string level;
        cin >> gold >> exp >> level;
        Difficulty difficulty = (level == "hard") ? Difficulty::Hard : Difficulty::Normal;
        arin.AddReward(Gold(gold), Exp(exp), difficulty);
    }
    arin.PrintStatus();
    return 0;
}
```

`arin.AddReward(Gold(gold), Exp(exp), difficulty)`는 호출하는 줄에서 각 인자의 뜻이 보입니다. `AddReward(exp, gold, true)`처럼 순서를 바꾸거나 `bool`을 넘기면 빌드 오류가 납니다.

</details>

### 어려움

#### 9. 읽기 전용 뷰 `PartyView`

파티원(`name`, `hp`)을 `vector`로 가진 `Party` 클래스와, `Party`를 읽기만 하는 `PartyView` 클래스를 만드세요.

- `Party`는 `Add(const string& name, int hp)`와 `TakeDamage(size_t index, int amount)`를 공개한다.
- `PartyView`는 생성자에서 `const Party&`를 받아 `const Party*` 멤버로 기억하고, `Count()`, `operator[]`, `optional<size_t> Find(string_view name)`, `PrintAll()`을 모두 `const`로 제공한다.
- `PartyView`로는 파티를 바꿀 수 없다.

파티에 `Arin` 120, `Bora` 90을 넣고 뷰를 만든 뒤 `Dana` 80을 더 넣고 `Bora`에게 30 피해를 줍니다. 뷰로 전체를 출력한 다음, 이름을 한 줄씩 입력받아 뷰로 찾습니다.

**입력 예**

```text
Bora
Zed
^Z
```

**출력 예**

```text
3명: Arin 120, Bora 60, Dana 80
Bora: 1번 칸, HP 60
Zed: 없음
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <optional>
#include <string>
#include <string_view>
#include <vector>
using namespace std;

struct Member
{
    string name;
    int hp;
};

class Party
{
public:
    void Add(const string& name, int hp)
    {
        m_members.push_back({name, hp});
    }

    void TakeDamage(size_t index, int amount)
    {
        Member& m = m_members.at(index);
        m.hp = (amount >= m.hp) ? 0 : m.hp - amount;
    }

    const vector<Member>& GetMembers() const
    {
        return m_members;
    }

private:
    vector<Member> m_members;
};

class PartyView
{
public:
    explicit PartyView(const Party& party)
        : m_party(&party)
    {
    }

    size_t Count() const
    {
        return m_party->GetMembers().size();
    }

    const Member& operator[](size_t index) const
    {
        return m_party->GetMembers()[index];
    }

    optional<size_t> Find(string_view name) const
    {
        for (size_t i = 0; i < Count(); i++)
        {
            if ((*this)[i].name == name)
            {
                return i;
            }
        }
        return nullopt;
    }

    void PrintAll() const
    {
        cout << Count() << "명:";
        for (size_t i = 0; i < Count(); i++)
        {
            cout << (i == 0 ? " " : ", ") << (*this)[i].name << " " << (*this)[i].hp;
        }
        cout << endl;
    }

private:
    const Party* m_party;
};

int main()
{
    Party party;
    party.Add("Arin", 120);
    party.Add("Bora", 90);
    PartyView view(party);

    party.Add("Dana", 80);
    party.TakeDamage(1, 30);
    view.PrintAll();

    string name;
    while (getline(cin, name))
    {
        if (auto index = view.Find(name))
        {
            cout << name << ": " << *index << "번 칸, HP " << view[*index].hp << endl;
        }
        else
        {
            cout << name << ": 없음" << endl;
        }
    }
    return 0;
}
```

- `PartyView`는 `Party`를 복사하지 않고 `const Party*`로 가리킵니다. 그래서 뷰를 만든 뒤에 넣은 `Dana`와 바뀐 HP도 보입니다.
- 멤버가 `const Party*`이므로 `PartyView`의 어떤 함수에서도 `m_party->TakeDamage(...)`는 빌드 오류입니다(23-8).
- 멤버 함수 안에서 자기 객체의 `[]`를 쓸 때는 `(*this)[i]`로 씁니다. `this`가 `const PartyView*`이므로 `const` 버전 `operator[]`가 불립니다.
- 뷰는 `party`보다 오래 살면 안 됩니다. `string_view`와 같은 규칙입니다.

</details>

#### 10. 설정 파서

`key=value` 줄들을 읽어 저장하는 `Config` 클래스를 만드세요.

- `void Load(string_view line)`: 문제 7처럼 줄을 나눠 `map<string, string>`에 저장한다. 형식이 틀리면 `runtime_error`를 던진다.
- `[[nodiscard]] optional<string> GetString(string_view key) const`와 `[[nodiscard]] optional<int> GetInt(string_view key) const`: 키가 없으면 `nullopt`를 돌려준다.

줄을 입력받아 `Load`하고, 예외가 나면 몇 번째 줄인지와 메시지를 출력한 뒤 다음 줄로 넘어갑니다. 입력이 끝나면 `name`, `hp`, `attack`을 출력하고, 없는 `mp`는 `value_or(0)`으로 출력합니다.

**입력 예**

```text
name=Arin
hp=120
level
attack=15
^Z
```

**출력 예**

```text
3번째 줄 오류: '='가 없습니다: level
name: Arin
hp: 120
attack: 15
mp: 0
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <map>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>
using namespace std;

class Config
{
public:
    void Load(string_view line)
    {
        size_t pos = line.find('=');
        if (pos == string_view::npos)
        {
            throw runtime_error("'='가 없습니다: " + string(line));
        }
        string_view key = line.substr(0, pos);
        string_view value = line.substr(pos + 1);
        if (key.empty() || value.empty())
        {
            throw runtime_error("키나 값이 비었습니다: " + string(line));
        }
        m_values[string(key)] = string(value);
    }

    [[nodiscard]] optional<string> GetString(string_view key) const
    {
        auto it = m_values.find(string(key));
        if (it == m_values.end())
        {
            return nullopt;
        }
        return it->second;
    }

    [[nodiscard]] optional<int> GetInt(string_view key) const
    {
        if (auto text = GetString(key))
        {
            return stoi(*text);
        }
        return nullopt;
    }

private:
    map<string, string> m_values;
};

int main()
{
    Config config;
    string line;
    int lineNumber = 0;
    while (getline(cin, line))
    {
        lineNumber++;
        try
        {
            config.Load(line);
        }
        catch (const runtime_error& e)
        {
            cout << lineNumber << "번째 줄 오류: " << e.what() << endl;
        }
    }

    cout << "name: " << config.GetString("name").value_or("") << endl;
    cout << "hp: " << config.GetInt("hp").value_or(0) << endl;
    cout << "attack: " << config.GetInt("attack").value_or(0) << endl;
    cout << "mp: " << config.GetInt("mp").value_or(0) << endl;
    return 0;
}
```

- `Load`는 `string_view`로 줄을 나누고, 맵에 넣을 때만 `string(key)`, `string(value)`로 복사합니다. 맵의 멤버로 뷰를 저장하면 입력 줄이 바뀌는 순간 댕글링이 되기 때문입니다.
- 형식 오류는 계속할 수 없는 줄이므로 예외로 알리고, 없는 키는 흔한 일이므로 `optional`로 알립니다.
- 두 `Get` 함수에 `[[nodiscard]]`가 있어서 `config.GetInt("hp");`처럼 결과를 버리면 경고 C4834가 납니다.

</details>

---

[<< 이전 문서](./22-copy-move-semantics.md) / [다음 문서 >>](./24-namespace-header-design.md)

[상위 문서로 돌아가기](./README.md)
