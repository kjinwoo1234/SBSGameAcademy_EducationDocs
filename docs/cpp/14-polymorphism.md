# Chapter 14 다형성

## 학습 목표

- 기반 클래스 포인터로 호출해도 실제 객체의 함수가 실행되도록 `virtual` 함수를 만들 수 있다.
- `override`를 붙여 재정의 실수를 컴파일 오류로 잡을 수 있다.
- 서로 다른 파생 객체를 하나의 컨테이너에 담아 같은 코드로 처리할 수 있다.
- 가상 소멸자가 필요한 이유를 소멸자 로그로 설명할 수 있다.
- 가상 함수 테이블로 동적 바인딩이 이루어지는 과정을 그림으로 설명할 수 있다.
- `final`로 재정의와 상속을 막을 수 있다.
- `dynamic_cast`로 안전하게 다운캐스팅하고, 쓰지 않아도 되는 설계를 고를 수 있다.

## 본문

### 14-1 다시 보는 문제

Chapter 13에서 파생 객체를 기반 클래스 포인터로 가리키는 업캐스팅을 다뤘습니다. `Warrior`와 `Mage`를 `Character*` 하나로 가리킬 수 있으므로, 서로 다른 직업을 `vector<Character*>` 한 목록에 담을 수 있었습니다. 그런데 그 목록으로 함수를 부르면 원하는 결과가 나오지 않았습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 베기" << endl;
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 화염구" << endl;
    }
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    arin.Attack();
    bora.Attack();

    cout << "--- 목록에 담아 호출 ---" << endl;
    vector<Character*> party;
    party.push_back(&arin);
    party.push_back(&bora);

    for (Character* c : party)
    {
        c->Attack();
    }
    return 0;
}
```

**실행 결과**

```text
Arin의 베기
Bora의 화염구
--- 목록에 담아 호출 ---
Arin의 기본 공격
Bora의 기본 공격
```

- `arin.Attack()`은 `Warrior` 객체로 직접 불렀으므로 `Warrior::Attack`이 실행됩니다.
- `c->Attack()`은 같은 객체를 가리키는데도 `Character::Attack`이 실행됩니다. 컴파일러는 `c`의 타입이 `Character*`라는 것만 보고 부를 함수를 컴파일할 때 정해 버립니다. 이것이 Chapter 13의 **정적 바인딩**입니다.

목록에 담은 객체가 각자 자기 직업의 공격을 하게 만들고 싶습니다. `virtual`을 모르는 상태에서 쓸 수 있는 방법은, C에서 `enum` 꼬리표로 종류를 구분하던 방법입니다. 객체마다 직업 번호를 넣어 두고, `switch`로 직업을 확인한 뒤 맞는 타입의 포인터로 바꿔서 부릅니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

enum class Job
{
    Warrior,
    Mage
};

class Character
{
public:
    Character(const string& name, Job job)
        : m_name(name), m_job(job)
    {
    }

    Job GetJob() const
    {
        return m_job;
    }

    void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;

private:
    Job m_job;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, Job::Warrior)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 베기" << endl;
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, Job::Mage)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 화염구" << endl;
    }
};

void AttackByJob(Character* c)
{
    switch (c->GetJob())
    {
    case Job::Warrior:
        static_cast<Warrior*>(c)->Attack();
        break;
    case Job::Mage:
        static_cast<Mage*>(c)->Attack();
        break;
    }
}

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    vector<Character*> party;
    party.push_back(&arin);
    party.push_back(&bora);

    for (Character* c : party)
    {
        AttackByJob(c);
    }
    return 0;
}
```

**실행 결과**

```text
Arin의 베기
Bora의 화염구
```

- `static_cast<Warrior*>(c)`는 `Character*`를 `Warrior*`로 바꿉니다. 기반 클래스 포인터를 파생 클래스 포인터로 바꾸는 이 변환은 14-13에서 자세히 다룹니다.
- 원하는 출력은 나왔지만 이 코드는 직업이 늘어날 때마다 고칠 곳이 생깁니다.

궁수 `Archer`를 추가한다고 해 봅니다. 고쳐야 하는 곳은 다음과 같습니다.

| 고칠 곳 | 할 일 |
|---|---|
| `enum class Job` | `Archer` 값 추가 |
| `Archer` 클래스 | 새로 작성 |
| `AttackByJob`의 `switch` | `case Job::Archer:` 추가 |
| 직업에 따라 달라지는 다른 함수들의 `switch` | 함수마다 `case` 추가 |

`switch`가 `AttackByJob` 한 곳에만 있다면 견딜 만합니다. 하지만 피해 받기, 상태 출력, 스킬 사용처럼 직업에 따라 달라지는 동작마다 같은 `switch`가 하나씩 생깁니다. `case` 하나를 빠뜨려도 컴파일러는 오류를 내지 않고, 그 직업은 아무 동작도 하지 않습니다. 또 `static_cast`에 틀린 타입을 적어도 컴파일은 됩니다.

필요한 것은 "객체가 자기 타입을 알고 있고, 함수를 부르면 그 타입의 함수가 알아서 실행되는" 장치입니다. C++에서는 이 일을 `virtual` 키워드가 합니다.

### 14-2 `virtual` 함수

기반 클래스의 멤버 함수 선언 앞에 `virtual`을 붙이면 그 함수는 **가상 함수**가 됩니다. 가상 함수는 포인터나 참조의 타입이 아니라, 그 포인터가 가리키는 **실제 객체의 타입**을 보고 실행할 함수를 고릅니다.

14-1의 첫 프로그램에서 `Character::Attack` 앞에 `virtual` 한 단어만 붙입니다. 나머지는 한 글자도 바꾸지 않습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 베기" << endl;
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 화염구" << endl;
    }
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    vector<Character*> party;
    party.push_back(&arin);
    party.push_back(&bora);

    for (Character* c : party)
    {
        c->Attack();
    }
    return 0;
}
```

**실행 결과**

```text
Arin의 베기
Bora의 화염구
```

- 반복문 안의 문장은 여전히 `c->Attack();` 한 줄이고 `c`의 타입도 여전히 `Character*`입니다.
- 그런데 `c`가 `Warrior` 객체를 가리킬 때는 `Warrior::Attack`이, `Mage` 객체를 가리킬 때는 `Mage::Attack`이 실행됩니다.
- `enum class Job`도, `switch`도, `static_cast`도 없습니다.

`virtual`이 있을 때와 없을 때 달라지는 것은 "어느 함수를 부를지 정하는 시점"입니다.

| | `virtual` 없음 | `virtual` 있음 |
|---|---|---|
| 부를 함수를 정하는 시점 | 컴파일할 때 | 프로그램이 실행되는 중, 호출하는 순간 |
| 정하는 기준 | 포인터·참조의 타입 `Character*` | 가리키는 실제 객체의 타입 |
| 이름 | 정적 바인딩 | 동적 바인딩 |

실행 중에 실제 객체의 타입을 보고 부를 함수를 정하는 것을 **동적 바인딩**이라고 합니다. 그리고 `c->Attack()`이라는 똑같은 호출 문장이 객체에 따라 다른 동작을 하는 성질을 **다형성**이라고 합니다. 한자 뜻 그대로 "여러 가지 모양"을 가진다는 말입니다.

파생 클래스가 기반 클래스의 가상 함수를 같은 이름, 같은 매개변수로 다시 만드는 것을 **재정의** 또는 **오버라이딩**이라고 합니다. Chapter 13의 이름 가리기와 모양은 같지만, 가상 함수일 때는 기반 포인터로 불러도 파생 클래스의 함수가 실행된다는 점이 다릅니다.

**파생 클래스가 재정의하지 않으면**

파생 클래스가 가상 함수를 재정의하지 않으면 기반 클래스의 함수를 그대로 물려받아 씁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    void Attack() const
    {
        cout << m_name << "의 베기" << endl;
    }
};

class Villager : public Character
{
public:
    Villager(const string& name)
        : Character(name)
    {
    }
};

int main()
{
    Warrior arin("Arin");
    Villager tom("Tom");

    Character* a = &arin;
    Character* b = &tom;

    a->Attack();
    b->Attack();
    return 0;
}
```

**실행 결과**

```text
Arin의 베기
Tom의 기본 공격
```

- `Villager`는 `Attack`을 다시 만들지 않았으므로 `Character::Attack`이 실행됩니다.
- 기반 클래스의 가상 함수는 "따로 정하지 않았을 때의 기본 동작"이 됩니다.

**한 번 가상 함수이면 계속 가상 함수**

기반 클래스에서 `virtual`로 선언한 함수는 파생 클래스에서 `virtual`을 다시 적지 않아도 가상 함수입니다. 위 프로그램의 `Warrior::Attack`에는 `virtual`이 없지만 가상 함수이고, `Warrior`를 상속한 클래스가 또 재정의할 수 있습니다.

**객체로 직접 부를 때**

`arin.Attack()`처럼 객체로 직접 부를 때는 `virtual`이 있든 없든 그 객체 타입의 함수가 실행됩니다. 객체의 타입이 코드에 그대로 적혀 있어 고를 것이 없기 때문입니다. `virtual`이 차이를 만드는 곳은 기반 클래스 포인터나 참조로 부를 때입니다.

### 14-3 `override`

재정의하는 함수에는 매개변수 목록 뒤에 **`override`**를 붙입니다. `override`는 "이 함수는 기반 클래스의 가상 함수를 재정의한 것이다"라고 컴파일러와 읽는 사람에게 알리는 표시입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    void Attack() const override
    {
        cout << m_name << "의 베기" << endl;
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    void Attack() const override
    {
        cout << m_name << "의 화염구" << endl;
    }
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    vector<Character*> party;
    party.push_back(&arin);
    party.push_back(&bora);

    for (Character* c : party)
    {
        c->Attack();
    }
    return 0;
}
```

**실행 결과**

```text
Arin의 베기
Bora의 화염구
```

실행 결과는 14-2와 같습니다. `override`는 동작을 바꾸지 않습니다. 대신 두 가지를 해 줍니다.

- 읽는 사람은 `Warrior` 클래스만 보고도 `Attack`이 기반 클래스에서 물려받아 재정의한 함수라는 것을 압니다.
- 컴파일러는 기반 클래스에 정말로 같은 모양의 가상 함수가 있는지 검사합니다. 없으면 오류를 냅니다.

`override`를 적는 자리는 매개변수 목록과 `const` 뒤, 함수 몸체 앞입니다.

```text
void Attack() const override
 │     │       │      └─ 기반 클래스의 가상 함수를 재정의한다는 표시
 │     │       └──────── const 멤버 함수
 │     └──────────────── 이름과 매개변수 목록
 └────────────────────── 반환형
```

### 14-4 `override`가 잡아 주는 실수

재정의가 되려면 파생 클래스의 함수가 기반 클래스의 가상 함수와 **이름, 매개변수 목록, `const` 여부**까지 똑같아야 합니다. 이 셋을 묶어 함수의 **시그니처**라고 합니다. 하나라도 다르면 컴파일러는 재정의가 아니라 "파생 클래스에 새로 만든 다른 함수"로 봅니다. 오류도 경고도 없습니다.

다음 프로그램에는 실수가 두 개 있습니다. `Warrior::Attack`에는 `const`가 빠졌고, `Mage::Attack`에는 매개변수가 하나 생겼습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    void Attack()
    {
        cout << m_name << "의 베기" << endl;
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    void Attack(int power) const
    {
        cout << m_name << "의 화염구, 위력 " << power << endl;
    }
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    vector<Character*> party;
    party.push_back(&arin);
    party.push_back(&bora);

    for (Character* c : party)
    {
        c->Attack();
    }
    return 0;
}
```

**실행 결과**

```text
Arin의 기본 공격
Bora의 기본 공격
```

빌드는 경고 하나 없이 성공하고, 실행하면 14-1의 문제가 그대로 돌아옵니다.

| 클래스 | 기반 클래스의 가상 함수 | 파생 클래스에 적은 함수 | 다른 점 |
|---|---|---|---|
| `Warrior` | `void Attack() const` | `void Attack()` | `const` 없음 |
| `Mage` | `void Attack() const` | `void Attack(int power) const` | 매개변수 있음 |

두 함수 모두 `Character::Attack`을 재정의하지 못했으므로, `c->Attack()`은 기반 클래스의 함수를 실행합니다. 코드가 길어지면 이런 차이는 눈으로 찾기 어렵습니다.

이제 두 함수에 `override`를 붙입니다.

```cpp
class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    void Attack() override
    {
        cout << m_name << "의 베기" << endl;
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    void Attack(int power) const override
    {
        cout << m_name << "의 화염구, 위력 " << power << endl;
    }
};
```

빌드하면 두 함수에서 오류가 납니다.

```text
error C3668: 'Warrior::Attack': 재정의 지정자 'override'가 있는 메서드가 기본 클래스 메서드를 재정의하지 않았습니다.
error C3668: 'Mage::Attack': 재정의 지정자 'override'가 있는 메서드가 기본 클래스 메서드를 재정의하지 않았습니다.
```

![오류 목록 창에 override 오류 C3668 두 줄이 표시된 화면](./img/14-override-01-c3668.png)

Visual Studio의 메시지에서 "메서드"는 멤버 함수, "기본 클래스"는 기반 클래스를 뜻합니다. `override`라고 적었는데 기반 클래스에 재정의할 대상이 없다는 말입니다. 오류 목록에서 이 줄을 더블클릭하면 문제의 함수로 이동하므로, 기반 클래스의 선언과 나란히 놓고 다른 곳을 찾으면 됩니다.

`override`가 잡아 주는 실수는 다음과 같습니다.

| 실수 | 예 |
|---|---|
| `const`를 빠뜨리거나 잘못 붙임 | 기반 `void Attack() const`, 파생 `void Attack()` |
| 매개변수의 개수나 타입이 다름 | 기반 `void TakeDamage(int)`, 파생 `void TakeDamage(double)` |
| 함수 이름의 오타 | 기반 `Attack`, 파생 `Atack` |
| 기반 클래스의 함수가 가상 함수가 아님 | 기반에 `virtual`을 붙이지 않음 |
| 나중에 기반 클래스의 함수 모양을 바꿈 | 기반만 `Attack(int)`로 고치고 파생은 그대로 둠 |

마지막 경우가 특히 중요합니다. 처음에는 맞게 재정의했더라도 몇 달 뒤 기반 클래스의 함수에 매개변수를 추가하면, `override`가 없는 파생 클래스들은 조용히 재정의가 풀립니다. `override`가 붙어 있으면 고쳐야 할 파생 클래스를 컴파일러가 전부 알려 줍니다.

**규칙: 재정의하는 함수에는 언제나 `override`를 붙입니다.** 기반 클래스의 첫 선언에는 `virtual`, 파생 클래스의 재정의에는 `override`를 적습니다.

### 14-5 기반 함수의 동작에 덧붙이기

재정의한 함수가 기반 클래스의 동작을 통째로 바꾸는 대신, 기반 클래스의 동작에 무언가를 덧붙이고 싶을 때가 있습니다. Chapter 13에서 `Character::PrintStatus();`처럼 `기반::함수()`로 기반 클래스의 함수를 부르던 방법을 재정의 안에서 그대로 씁니다.

마법사는 피해를 받을 때 MP로 피해의 절반을 막는 마나 보호막이 있다고 해 봅니다. HP를 깎고 0 아래로 내려가지 않게 하는 일은 이미 `Character::TakeDamage`가 합니다. `Mage::TakeDamage`는 피해를 줄이는 일만 하고, 줄어든 피해를 기반 클래스의 함수에 넘깁니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp)
        : m_name(name), m_hp(hp), m_maxHp(hp)
    {
    }

    virtual void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
        cout << m_name << " " << amount << " 피해, HP " << m_hp << "/" << m_maxHp << endl;
    }

protected:
    string m_name;

private:
    int m_hp;
    int m_maxHp;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150)
    {
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90), m_mp(25)
    {
    }

    void TakeDamage(int amount) override
    {
        int absorbed = amount / 2;
        if (absorbed > m_mp)
        {
            absorbed = m_mp;
        }
        m_mp -= absorbed;
        cout << m_name << "의 마나 보호막이 " << absorbed << " 흡수, MP " << m_mp << endl;

        Character::TakeDamage(amount - absorbed);
    }

private:
    int m_mp;
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    Character* targets[2] = { &arin, &bora };

    for (int round = 1; round <= 2; round++)
    {
        cout << "--- " << round << "번째 폭발 ---" << endl;
        for (int i = 0; i < 2; i++)
        {
            targets[i]->TakeDamage(40);
        }
    }
    return 0;
}
```

**실행 결과**

```text
--- 1번째 폭발 ---
Arin 40 피해, HP 110/150
Bora의 마나 보호막이 20 흡수, MP 5
Bora 20 피해, HP 70/90
--- 2번째 폭발 ---
Arin 40 피해, HP 70/150
Bora의 마나 보호막이 5 흡수, MP 0
Bora 35 피해, HP 35/90
```

- `Warrior`는 `TakeDamage`를 재정의하지 않았으므로 기반 클래스의 함수가 실행되어 40을 그대로 받습니다.
- `Mage`는 재정의한 함수가 먼저 실행되어 피해의 절반인 20을 MP로 막고, 남은 20을 `Character::TakeDamage`에 넘깁니다. 두 번째에는 MP가 5뿐이라 5만 막고 35를 받습니다.
- HP를 깎는 코드와 0 아래로 내려가지 않게 하는 코드는 `Character` 한 곳에만 있습니다. `m_hp`는 `private`이라 `Mage`가 직접 건드릴 수도 없습니다.

`Character::TakeDamage(...)`처럼 클래스 이름과 `::`를 붙여 부르면 동적 바인딩을 하지 않고 정확히 그 클래스의 함수를 부릅니다. `Character::`를 빼면 전혀 다른 뜻이 됩니다.

```cpp
void TakeDamage(int amount) override
{
    int absorbed = amount / 2;
    TakeDamage(amount - absorbed);
}
```

이 코드에서 `TakeDamage(...)`는 `Mage::TakeDamage` 자신입니다. 자기가 자기를 끝없이 부르는 재귀 호출이 되어 프로그램이 스택을 다 쓰고 멈춥니다. 기반 클래스의 동작을 부를 때는 반드시 `기반클래스이름::`을 붙입니다.

기반 클래스의 함수를 부르는 위치는 필요에 따라 정합니다.

| 부르는 위치 | 쓰는 경우 | 예 |
|---|---|---|
| 맨 뒤 | 값을 고친 뒤 기반 동작에 넘길 때 | 피해를 줄인 뒤 `Character::TakeDamage` 호출 |
| 맨 앞 | 기반 동작을 한 뒤 덧붙일 때 | `Character::PrintStatus` 호출 뒤 MP 줄 출력 |
| 부르지 않음 | 동작을 통째로 바꿀 때 | 직업마다 완전히 다른 `Attack` |

### 14-6 참조와 값

동적 바인딩은 **포인터**와 **참조**로 부를 때 일어납니다. 포인터와 참조는 원래 객체를 그대로 가리키므로, 그 객체가 실제로 무슨 타입인지 실행 중에 확인할 수 있습니다.

값으로 넘기면 사정이 다릅니다. Chapter 13의 **객체 잘림**이 일어나, `Character` 타입 매개변수에는 파생 객체의 `Character` 부분만 복사됩니다. 복사로 만들어진 객체는 진짜 `Character`이므로 `Character`의 함수가 실행됩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    void Attack() const override
    {
        cout << m_name << "의 화염구" << endl;
    }
};

void ActByPointer(const Character* c)
{
    c->Attack();
}

void ActByReference(const Character& c)
{
    c.Attack();
}

void ActByValue(Character c)
{
    c.Attack();
}

int main()
{
    Mage bora("Bora");

    cout << "포인터: ";
    ActByPointer(&bora);

    cout << "참조  : ";
    ActByReference(bora);

    cout << "값    : ";
    ActByValue(bora);
    return 0;
}
```

**실행 결과**

```text
포인터: Bora의 화염구
참조  : Bora의 화염구
값    : Bora의 기본 공격
```

- `ActByPointer`와 `ActByReference`의 `c`는 `main`의 `bora` 객체 자체를 가리킵니다. 실제 객체가 `Mage`이므로 `Mage::Attack`이 실행됩니다.
- `ActByValue`의 `c`는 `bora`에서 `Character` 부분만 복사해 새로 만든 객체입니다. 이 객체의 실제 타입은 `Character`입니다. 가상 함수라도 부를 수 있는 것은 `Character::Attack`뿐입니다.

```text
ActByReference(bora)              ActByValue(bora)

  c ──────▶ ┌────────────┐          ┌────────────┐  복사   ┌────────────┐
            │ Character  │          │ Character  │ ──────▶ │ Character  │  c
            │   부분     │          │   부분     │         │   부분     │
            ├────────────┤          ├────────────┤         └────────────┘
            │ Mage 부분  │          │ Mage 부분  │  버려짐   실제 타입: Character
            └────────────┘          └────────────┘
            실제 타입: Mage          bora
```

변수에 대입할 때도 같습니다.

```cpp
Mage bora("Bora");

Character& ref = bora;
Character copy = bora;

ref.Attack();
copy.Attack();
```

`ref.Attack()`은 `Bora의 화염구`를, `copy.Attack()`은 `Bora의 기본 공격`을 출력합니다.

| 받는 방법 | 선언 | 실행되는 함수 |
|---|---|---|
| 포인터 | `Character* c` | 실제 객체의 함수 |
| 참조 | `Character& c`, `const Character& c` | 실제 객체의 함수 |
| 값 | `Character c` | 언제나 `Character`의 함수 |

**규칙: 상속 관계에 있는 클래스의 객체는 참조나 포인터로 넘깁니다.** `vector<Character>`처럼 기반 클래스 객체를 값으로 담는 컨테이너에 파생 객체를 넣어도 잘림이 일어나므로, 여러 종류를 한데 담을 때는 `vector<Character*>`처럼 포인터를 담습니다.

### 14-7 한 컨테이너로 처리하기

가상 함수가 있으면 서로 다른 파생 객체를 기반 클래스 포인터의 컨테이너 하나에 담고, 종류를 따지지 않는 코드로 한꺼번에 처리할 수 있습니다.

다음 프로그램은 전사, 마법사, 궁수가 훈련용 허수아비를 한 번씩 공격하고 각자의 상태를 출력합니다. `Attack`과 `PrintStatus`가 가상 함수입니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    virtual void Attack(Character& target) const
    {
        cout << m_name << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
        target.TakeDamage(m_attack);
    }

    virtual void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 120, 15)
    {
    }

    void Attack(Character& target) const override
    {
        int damage = GetAttack() + 5;
        cout << GetName() << "의 베기! " << target.GetName() << "에게 " << damage << " 피해" << endl;
        target.TakeDamage(damage);
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90, 22), m_mp(50)
    {
    }

    void Attack(Character& target) const override
    {
        int damage = GetAttack() * 2;
        cout << GetName() << "의 화염구! " << target.GetName() << "에게 " << damage << " 피해" << endl;
        target.TakeDamage(damage);
    }

    void PrintStatus() const override
    {
        Character::PrintStatus();
        cout << "  MP " << m_mp << endl;
    }

private:
    int m_mp;
};

class Archer : public Character
{
public:
    Archer(const string& name)
        : Character(name, 100, 12)
    {
    }

    void Attack(Character& target) const override
    {
        for (int i = 0; i < 2; i++)
        {
            cout << GetName() << "의 사격! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
            target.TakeDamage(GetAttack());
        }
    }
};

int main()
{
    Character dummy("Dummy", 500, 0);
    Warrior arin("Arin");
    Mage bora("Bora");
    Archer cera("Cera");

    vector<Character*> party;
    party.push_back(&arin);
    party.push_back(&bora);
    party.push_back(&cera);

    for (Character* c : party)
    {
        c->Attack(dummy);
    }

    cout << "--- 상태 ---" << endl;
    for (const Character* c : party)
    {
        c->PrintStatus();
    }
    dummy.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin의 베기! Dummy에게 20 피해
Bora의 화염구! Dummy에게 44 피해
Cera의 사격! Dummy에게 12 피해
Cera의 사격! Dummy에게 12 피해
--- 상태 ---
Arin HP 120/120
Bora HP 90/90
  MP 50
Cera HP 100/100
Dummy HP 412/500
```

- 첫 번째 반복문은 `c->Attack(dummy);` 한 줄로 세 직업의 공격을 모두 처리합니다. 한 번 때리는 직업도 있고 두 번 때리는 직업도 있지만 반복문은 그 차이를 모릅니다.
- 두 번째 반복문의 `c->PrintStatus()`는 `Mage`일 때만 MP 줄이 더 나옵니다. `Warrior`와 `Archer`는 `PrintStatus`를 재정의하지 않았으므로 기반 클래스의 함수가 실행됩니다.
- `Attack`의 매개변수 `Character& target`도 기반 클래스 참조입니다. 허수아비 대신 어떤 `Character` 파생 객체를 넘겨도 됩니다.
- 허수아비의 HP는 500 - 20 - 44 - 12 - 12 = 412입니다.

이 프로그램에서 `Archer`는 나중에 추가한 직업이라고 생각해 봅니다. 추가하면서 한 일은 두 가지뿐입니다.

- `Archer` 클래스를 새로 작성했습니다.
- `main`에서 객체를 만들고 `party.push_back(&cera);` 한 줄을 넣었습니다.

두 반복문, `Character` 클래스, `Warrior`, `Mage`는 한 글자도 바뀌지 않았습니다. 14-1의 `switch` 방식과 비교하면 다음과 같습니다.

| 직업을 하나 추가할 때 | `switch`와 꼬리표 | 가상 함수 |
|---|---|---|
| 새 클래스 작성 | 필요 | 필요 |
| `enum`에 값 추가 | 필요 | 없음 |
| 동작마다 있는 `switch`에 `case` 추가 | 전부 필요 | 없음 |
| 빠뜨렸을 때 | 조용히 아무 동작도 안 함 | 빠뜨릴 곳이 없음 |
| 기존 코드를 다시 테스트할 범위 | `switch`가 있는 모든 함수 | 새 클래스만 |

이미 잘 돌아가는 코드를 건드리지 않고 새 종류를 추가할 수 있다는 것이 다형성이 주는 가장 큰 이점입니다. 게임에서 몬스터, 아이템, 스킬처럼 종류가 계속 늘어나는 것들을 다룰 때 이 구조를 씁니다.

### 14-8 가상 소멸자

지금까지는 스택에 만든 객체의 주소를 목록에 담았습니다. 실제 게임에서는 몬스터가 실행 중에 생기고 사라지므로 `new`로 만들고 기반 클래스 포인터로 들고 있다가 `delete`합니다. 이때 소멸자에도 같은 문제가 생깁니다.

`Mage`가 생성자에서 주문 위력을 담을 배열을 `new[]`로 만들고 소멸자에서 `delete[]`로 지운다고 해 봅니다. 생성자와 소멸자에 로그를 넣었습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
        cout << "Character 생성: " << m_name << endl;
    }

    ~Character()
    {
        cout << "Character 소멸: " << m_name << endl;
    }

    virtual void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name), m_spellPowers(new int[3])
    {
        cout << "Mage 생성: 주문 배열 할당" << endl;
    }

    ~Mage()
    {
        delete[] m_spellPowers;
        cout << "Mage 소멸: 주문 배열 해제" << endl;
    }

    void Attack() const override
    {
        cout << m_name << "의 화염구" << endl;
    }

private:
    int* m_spellPowers;
};

int main()
{
    Character* c = new Mage("Bora");
    c->Attack();
    delete c;
    return 0;
}
```

**실행 결과**

```text
Character 생성: Bora
Mage 생성: 주문 배열 할당
Bora의 화염구
Character 소멸: Bora
```

- 생성할 때는 `Character` 생성자와 `Mage` 생성자가 모두 실행됐습니다.
- `delete c;`에서는 `Character 소멸`만 나오고 `Mage 소멸`이 없습니다. `Mage`의 소멸자가 실행되지 않았으므로 `delete[] m_spellPowers;`도 실행되지 않았고, 주문 배열은 메모리 누수가 됩니다.

원인은 14-1과 같습니다. 소멸자도 멤버 함수입니다. `Character`의 소멸자가 가상 함수가 아니므로, 컴파일러는 `c`의 타입 `Character*`만 보고 `Character`의 소멸자를 부르도록 컴파일합니다.

C++ 표준은 이 경우에 어떤 일이 일어나는지 정해 두지 않았습니다. 위 결과는 Visual Studio에서 실행한 것이고, 다른 환경에서는 다르게 동작하거나 프로그램이 멈출 수도 있습니다. 어떤 결과가 나오든 잘못된 프로그램입니다.

해결 방법은 기반 클래스의 소멸자 앞에 `virtual`을 붙이는 것입니다. 이것을 **가상 소멸자**라고 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
        cout << "Character 생성: " << m_name << endl;
    }

    virtual ~Character()
    {
        cout << "Character 소멸: " << m_name << endl;
    }

    virtual void Attack() const
    {
        cout << m_name << "의 기본 공격" << endl;
    }

protected:
    string m_name;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name), m_spellPowers(new int[3])
    {
        cout << "Mage 생성: 주문 배열 할당" << endl;
    }

    ~Mage() override
    {
        delete[] m_spellPowers;
        cout << "Mage 소멸: 주문 배열 해제" << endl;
    }

    void Attack() const override
    {
        cout << m_name << "의 화염구" << endl;
    }

private:
    int* m_spellPowers;
};

int main()
{
    Character* c = new Mage("Bora");
    c->Attack();
    delete c;
    return 0;
}
```

**실행 결과**

```text
Character 생성: Bora
Mage 생성: 주문 배열 할당
Bora의 화염구
Mage 소멸: 주문 배열 해제
Character 소멸: Bora
```

- `delete c;`가 실제 객체의 타입인 `Mage`의 소멸자를 먼저 실행하고, 이어서 `Character`의 소멸자를 실행합니다. Chapter 13의 소멸 순서인 파생 클래스 다음 기반 클래스 그대로입니다.
- 소멸자는 클래스마다 이름이 다르지만 재정의 관계로 취급합니다. 그래서 `~Mage() override`처럼 `override`를 붙일 수 있습니다. 기반 클래스의 소멸자가 가상이 아니면 이 줄에서 오류 C3668이 나므로, `virtual`을 빠뜨린 실수를 잡는 데에도 쓸 수 있습니다.

소멸자에서 따로 할 일이 없는 기반 클래스는 Chapter 11의 `= default`를 써서 한 줄로 적습니다.

```cpp
class Character
{
public:
    virtual ~Character() = default;

    virtual void Attack() const;
};
```

`virtual ~Character() = default;`는 "소멸자의 내용은 컴파일러가 만들어 주는 그대로 두되, 가상 함수로 만든다"는 뜻입니다.

파생 클래스에 지금 당장 정리할 것이 없어도 가상 소멸자는 필요합니다. 파생 클래스에 `string`이나 `vector` 멤버가 있으면 그 멤버들의 소멸자가 불려야 메모리가 풀리는데, 이 일도 파생 클래스의 소멸자가 실행될 때 일어납니다.

**규칙: 가상 함수가 하나라도 있는 클래스에는 가상 소멸자를 둡니다.** 가상 함수가 있다는 것은 기반 클래스 포인터로 다루겠다는 뜻이고, 그러면 기반 클래스 포인터로 `delete`할 일도 생기기 때문입니다.

### 14-9 `vector<unique_ptr<Monster>>`와 다형성

`new`와 `delete`를 직접 쓰면 `delete`를 빠뜨리기 쉽습니다. Chapter 10의 `unique_ptr`을 쓰면 포인터의 수명이 끝날 때 `delete`가 자동으로 실행됩니다. 종류가 섞인 객체 묶음을 소유할 때는 `vector<unique_ptr<기반클래스>>`를 씁니다.

`make_unique<Slime>()`이 돌려주는 것은 `unique_ptr<Slime>`입니다. `Slime*`가 `Monster*`로 바뀌는 것처럼, `unique_ptr<Slime>`도 `unique_ptr<Monster>`로 바뀝니다. 그래서 `vector<unique_ptr<Monster>>`에 그대로 `push_back`할 수 있습니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp)
        : m_name(name), m_hp(hp), m_maxHp(hp)
    {
    }

    const string& GetName() const
    {
        return m_name;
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
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
};

class Monster
{
public:
    Monster(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_attack(attack)
    {
    }

    virtual ~Monster()
    {
        cout << "Monster 소멸자: " << m_name << endl;
    }

    const string& GetName() const
    {
        return m_name;
    }

    int GetHp() const
    {
        return m_hp;
    }

    int GetAttack() const
    {
        return m_attack;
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

    virtual void Attack(Player& target) const
    {
        cout << m_name << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
        target.TakeDamage(m_attack);
    }

private:
    string m_name;
    int m_hp;
    int m_attack;
};

class Slime : public Monster
{
public:
    Slime()
        : Monster("Slime", 30, 5)
    {
    }

    ~Slime() override
    {
        cout << "Slime 소멸자" << endl;
    }
};

class Goblin : public Monster
{
public:
    Goblin()
        : Monster("Goblin", 45, 8)
    {
    }

    void Attack(Player& target) const override
    {
        cout << GetName() << "의 찌르기! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};

class Orc : public Monster
{
public:
    Orc()
        : Monster("Orc", 80, 12)
    {
    }

    void Attack(Player& target) const override
    {
        int damage = GetAttack() * 2;
        cout << GetName() << "의 강타! " << target.GetName() << "에게 " << damage << " 피해" << endl;
        target.TakeDamage(damage);
    }
};

int main()
{
    Player hero("Arin", 120);

    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Slime>());
    field.push_back(make_unique<Goblin>());
    field.push_back(make_unique<Orc>());

    cout << "--- 몬스터의 공격 ---" << endl;
    for (const auto& m : field)
    {
        m->Attack(hero);
    }
    hero.PrintStatus();

    cout << "--- 광역 마법 40 피해 ---" << endl;
    for (const auto& m : field)
    {
        m->TakeDamage(40);
    }

    for (size_t i = 0; i < field.size(); )
    {
        if (!field[i]->IsAlive())
        {
            field.erase(field.begin() + i);
        }
        else
        {
            i++;
        }
    }

    cout << "--- 남은 몬스터 " << field.size() << "마리 ---" << endl;
    for (const auto& m : field)
    {
        cout << m->GetName() << " HP " << m->GetHp() << endl;
    }

    cout << "--- main 끝 ---" << endl;
    return 0;
}
```

**실행 결과**

```text
--- 몬스터의 공격 ---
Slime의 공격! Arin에게 5 피해
Goblin의 찌르기! Arin에게 8 피해
Orc의 강타! Arin에게 24 피해
Arin HP 83/120
--- 광역 마법 40 피해 ---
Slime 소멸자
Monster 소멸자: Slime
--- 남은 몬스터 2마리 ---
Goblin HP 5
Orc HP 40
--- main 끝 ---
Monster 소멸자: Goblin
Monster 소멸자: Orc
```

- `for (const auto& m : field)`의 `m`은 `const unique_ptr<Monster>&`입니다. `unique_ptr`은 복사할 수 없으므로 참조로 받습니다. `m->Attack(hero)`는 일반 포인터와 똑같이 동적 바인딩으로 실제 몬스터의 `Attack`을 부릅니다.
- `Slime`은 `Attack`을 재정의하지 않아 기반 클래스의 공격을 합니다.
- HP가 30인 슬라임은 40 피해에 쓰러집니다. `field.erase(field.begin() + i)`로 그 칸을 지우면 칸에 있던 `unique_ptr`이 사라지면서 `delete`가 실행됩니다. 로그에 `Slime 소멸자`와 `Monster 소멸자: Slime`이 차례로 나옵니다. `Monster`의 소멸자가 가상 소멸자이기 때문에 `Slime`의 소멸자부터 실행됐습니다.
- 칸을 지우면 뒤의 원소가 한 칸씩 당겨지므로, 지웠을 때는 `i`를 늘리지 않고 같은 위치를 다시 검사합니다.
- `main`이 끝나 `field`가 사라질 때 남아 있던 고블린과 오크도 자동으로 `delete`됩니다. 코드에 `delete`는 한 번도 나오지 않습니다.

`Monster`의 소멸자에서 `virtual`을, `~Slime()`에서 `override`를 지우고 실행하면 `Slime 소멸자` 줄이 나오지 않습니다. `unique_ptr<Monster>`도 안에서는 `Monster*`로 `delete`하기 때문에 14-8의 문제가 똑같이 생깁니다. `unique_ptr`을 써도 가상 소멸자는 반드시 필요합니다.

종류가 섞인 객체 묶음을 다루는 방법을 정리하면 다음과 같습니다.

| 컨테이너 | 담기는 것 | 쓰는 경우 |
|---|---|---|
| `vector<Monster>` | `Monster` 객체의 복사본 | 파생 객체를 넣으면 잘리므로 다형성에 쓸 수 없음 |
| `vector<Monster*>` | 다른 곳에 있는 객체의 주소 | 객체의 주인이 따로 있고 잠깐 묶어 볼 때 |
| `vector<unique_ptr<Monster>>` | 객체를 소유하는 포인터 | 컨테이너가 객체의 주인일 때 |

### 14-10 가상 함수 테이블

실행 중에 실제 객체의 함수를 찾아 부르려면, 객체 어딘가에 "나는 어떤 타입이다"라는 정보가 들어 있어야 합니다. 14-1에서는 `m_job` 멤버를 직접 넣었습니다. 가상 함수를 쓰면 컴파일러가 이 정보를 객체 안에 넣어 줍니다. `sizeof`로 확인할 수 있습니다.

```cpp
#include <iostream>
using namespace std;

class PlainStats
{
public:
    void Print() const
    {
    }

private:
    int m_hp = 0;
    int m_attack = 0;
};

class VirtualStats
{
public:
    virtual void Print() const
    {
    }

private:
    int m_hp = 0;
    int m_attack = 0;
};

class TwoVirtualStats
{
public:
    virtual void Print() const
    {
    }

    virtual void Reset()
    {
    }

private:
    int m_hp = 0;
    int m_attack = 0;
};

int main()
{
    cout << "가상 함수 없음 : " << sizeof(PlainStats) << endl;
    cout << "가상 함수 1개  : " << sizeof(VirtualStats) << endl;
    cout << "가상 함수 2개  : " << sizeof(TwoVirtualStats) << endl;
    return 0;
}
```

**실행 결과**

```text
가상 함수 없음 : 8
가상 함수 1개  : 16
가상 함수 2개  : 16
```

- 가상 함수가 없는 클래스는 `int` 두 개의 크기인 8바이트입니다. 일반 멤버 함수는 객체의 크기에 영향을 주지 않습니다.
- 가상 함수가 하나 생기면 8바이트가 늘어납니다. x64에서 8바이트는 포인터 하나의 크기입니다.
- 가상 함수가 두 개가 되어도 더 늘지 않습니다.

늘어난 8바이트는 컴파일러가 객체 맨 앞에 넣은 숨은 포인터입니다. 이 포인터를 **vptr**이라고 부릅니다. vptr은 그 클래스의 **가상 함수 테이블**을 가리킵니다. 가상 함수 테이블은 그 클래스의 가상 함수 주소를 차례로 적어 둔 배열이고, 줄여서 **vtable**이라고 부릅니다. 가상 함수 테이블은 객체마다 있는 것이 아니라 클래스마다 하나씩 있습니다.

`Character`에 가상 함수 `Attack`과 `PrintStatus`가 있고, `Warrior`는 `Attack`만, `Mage`는 둘 다 재정의했다고 하면 메모리의 모습은 다음과 같습니다.

```text
객체                              클래스마다 하나씩 있는 가상 함수 테이블

arin (Warrior)                    Warrior의 테이블
┌──────────────┐                  ┌──────────────────────────────┐
│ vptr       ──┼─────────────────▶│ [0] Warrior::Attack          │
├──────────────┤                  │ [1] Character::PrintStatus   │
│ m_name       │                  └──────────────────────────────┘
│ m_hp ...     │
└──────────────┘

bora (Mage)                       Mage의 테이블
┌──────────────┐                  ┌──────────────────────────────┐
│ vptr       ──┼─────────────────▶│ [0] Mage::Attack             │
├──────────────┤                  │ [1] Mage::PrintStatus        │
│ m_name       │                  └──────────────────────────────┘
│ m_hp ...     │
│ m_mp         │
└──────────────┘
```

- 테이블의 칸 순서는 모든 파생 클래스에서 같습니다. `[0]`은 언제나 `Attack` 자리, `[1]`은 언제나 `PrintStatus` 자리입니다.
- 재정의한 함수의 칸에는 파생 클래스 함수의 주소가, 재정의하지 않은 칸에는 기반 클래스 함수의 주소가 들어갑니다. `Warrior`의 `[1]`이 `Character::PrintStatus`인 이유입니다.
- vptr은 생성자가 실행될 때 자기 클래스의 테이블을 가리키도록 채워집니다.

`Character* c`로 `c->Attack()`을 부르면 실행 중에 다음 순서로 진행됩니다.

```text
c->Attack()
 │ ① c가 가리키는 객체의 맨 앞에서 vptr을 읽음     → 그 객체 클래스의 테이블 주소
 │ ② 테이블의 Attack 자리인 [0]번 칸을 읽음        → 함수 주소
 │ ③ 그 주소의 함수를 호출
 ▼
c가 Warrior 객체를 가리키면 Warrior::Attack, Mage 객체를 가리키면 Mage::Attack
```

컴파일러는 `c`가 무엇을 가리키는지 몰라도 됩니다. "vptr을 따라가 `[0]`번 칸의 함수를 불러라"라는 똑같은 기계어만 만들어 두면, 실행할 때 객체에 따라 다른 함수가 불립니다.

이 구조는 C 과정의 함수 포인터 배열과 같은 원리입니다. 가상 함수가 하는 일을 구조체와 함수 포인터로 직접 만들면 다음과 같습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct VTable
{
    void (*Attack)(const string& name);
};

struct Object
{
    const VTable* vptr;
    string name;
};

void WarriorAttack(const string& name)
{
    cout << name << "의 베기" << endl;
}

void MageAttack(const string& name)
{
    cout << name << "의 화염구" << endl;
}

const VTable WarriorTable = { WarriorAttack };
const VTable MageTable = { MageAttack };

int main()
{
    Object arin = { &WarriorTable, "Arin" };
    Object bora = { &MageTable, "Bora" };

    Object* party[2] = { &arin, &bora };

    for (int i = 0; i < 2; i++)
    {
        party[i]->vptr->Attack(party[i]->name);
    }
    return 0;
}
```

**실행 결과**

```text
Arin의 베기
Bora의 화염구
```

- `VTable`은 함수 포인터를 모은 테이블이고, 종류마다 테이블을 하나씩 만들었습니다.
- 객체는 자기 종류의 테이블 주소를 `vptr`에 담고 있습니다.
- `party[i]->vptr->Attack(...)`은 객체에서 테이블을 찾고, 테이블에서 함수를 찾아 부릅니다.

`virtual`을 쓰면 테이블을 만들고, 객체에 vptr을 넣고, 생성자에서 채우고, 호출할 때 따라가는 일을 모두 컴파일러가 해 줍니다. 직접 만들 때 생길 수 있는 "테이블을 잘못 연결하는 실수"도 일어나지 않습니다.

가상 함수에는 비용이 있습니다.

| 비용 | 크기 |
|---|---|
| 객체마다 vptr 하나 | x64에서 8바이트 |
| 호출할 때마다 테이블을 거치는 간접 호출 | 메모리 읽기 두 번이 추가됨 |

대부분의 게임 로직에서 이 비용은 무시해도 됩니다. 다만 좌표 `Vec2`처럼 작고 수만 개씩 만드는 타입에는 가상 함수를 넣지 않습니다. 8바이트짜리 객체가 16바이트가 되기 때문입니다.

### 14-11 `final`

`override`가 "재정의한다"는 표시라면 **`final`**은 "여기서 끝"이라는 표시입니다. 두 곳에 쓸 수 있습니다.

| 쓰는 곳 | 모양 | 뜻 |
|---|---|---|
| 가상 함수 | `void Attack() const final` | 이 함수는 재정의한 것이고, 이 아래의 파생 클래스는 더 재정의할 수 없다 |
| 클래스 | `class Dragon final : public Monster` | 이 클래스를 상속할 수 없다 |

```cpp
#include <iostream>
using namespace std;

class Monster
{
public:
    virtual ~Monster() = default;

    virtual void Attack() const
    {
        cout << "몬스터의 공격" << endl;
    }
};

class Orc : public Monster
{
public:
    void Attack() const final
    {
        cout << "오크의 강타" << endl;
    }
};

class OrcChief : public Orc
{
public:
    void Shout() const
    {
        cout << "오크 족장의 함성" << endl;
    }
};

class Dragon final : public Monster
{
public:
    void Attack() const override
    {
        cout << "드래곤의 화염" << endl;
    }
};

int main()
{
    Orc orc;
    OrcChief chief;
    Dragon dragon;

    Monster* monsters[3] = { &orc, &chief, &dragon };

    for (int i = 0; i < 3; i++)
    {
        monsters[i]->Attack();
    }
    chief.Shout();
    return 0;
}
```

**실행 결과**

```text
오크의 강타
오크의 강타
드래곤의 화염
오크 족장의 함성
```

- `Orc::Attack`은 `final`입니다. `OrcChief`는 `Orc`를 상속하고 새 함수 `Shout`를 추가할 수는 있지만 `Attack`은 `Orc`의 것을 그대로 써야 합니다.
- `Dragon`은 클래스 자체가 `final`입니다. `Dragon`의 함수에는 평소처럼 `override`를 씁니다.
- 함수에 붙인 `final`은 `override`의 검사도 함께 합니다. 기반 클래스에 같은 모양의 가상 함수가 없으면 오류가 납니다.

`final`인 함수를 재정의하면 오류가 납니다.

```cpp
class OrcChief : public Orc
{
public:
    void Attack() const override
    {
        cout << "오크 족장의 강타" << endl;
    }
};
```

```text
error C3248: 'Orc::Attack': 'final'(으)로 선언된 함수는 'OrcChief::Attack'에 의해 재정의될 수 없습니다.
```

`final`인 클래스를 상속해도 오류가 납니다.

```cpp
class BabyDragon : public Dragon
{
};
```

```text
error C3246: 'BabyDragon': 'final'(으)로 선언했기 때문에 'Dragon'에서 상속할 수 없습니다.
```

`final`은 다음과 같은 때 씁니다.

- 어떤 동작이 그 클래스의 규칙이라서 파생 클래스가 바꾸면 안 될 때 함수에 붙입니다.
- 더 파생될 것을 생각하지 않고 만든 클래스라는 것을 분명히 할 때 클래스에 붙입니다.

평소에는 `virtual`과 `override`만으로 충분합니다. `final`은 "바꾸지 못하게 막아야 할 이유"가 있을 때만 붙입니다.

### 14-12 가리기, 오버로딩, 오버라이딩 비교

이름이 같은 함수가 여러 개 있는 경우는 오버로딩, 이름 가리기, 오버라이딩 세 가지입니다. 용어가 비슷해 헷갈리기 쉬우므로 한 표에 모읍니다.

| | 오버로딩 | 가리기 | 오버라이딩 |
|---|---|---|---|
| 나온 곳 | Chapter 08 | Chapter 13 | Chapter 14 |
| 함수들이 있는 곳 | 같은 범위, 예를 들면 같은 클래스 | 기반 클래스와 파생 클래스 | 기반 클래스와 파생 클래스 |
| 시그니처 | 매개변수 목록이 달라야 함 | 이름만 같으면 됨 | 이름, 매개변수 목록, `const`가 모두 같아야 함 |
| `virtual` | 상관없음 | 없음 | 기반 클래스의 함수에 필요 |
| 부를 함수를 고르는 기준 | 넘긴 인수의 개수와 타입 | 변수·포인터·참조의 타입 | 실제 객체의 타입 |
| 고르는 시점 | 컴파일할 때 | 컴파일할 때 | 실행 중 |

세 가지가 모두 들어 있는 프로그램입니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    virtual ~Character() = default;

    virtual void Attack() const
    {
        cout << "Character::Attack()" << endl;
    }

    void Heal(int amount)
    {
        cout << "Character::Heal(int) " << amount << endl;
    }

    void Heal(int amount, int times)
    {
        cout << "Character::Heal(int, int) " << amount << " x " << times << endl;
    }

    void PrintStatus() const
    {
        cout << "Character::PrintStatus()" << endl;
    }
};

class Warrior : public Character
{
public:
    void Attack() const override
    {
        cout << "Warrior::Attack()" << endl;
    }

    void PrintStatus() const
    {
        cout << "Warrior::PrintStatus()" << endl;
    }
};

int main()
{
    Warrior arin;
    Character* c = &arin;

    cout << "[오버로딩] 인수로 고름" << endl;
    c->Heal(10);
    c->Heal(10, 3);

    cout << "[오버라이딩] 실제 객체로 고름" << endl;
    c->Attack();
    arin.Attack();

    cout << "[가리기] 포인터와 변수의 타입으로 고름" << endl;
    c->PrintStatus();
    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
[오버로딩] 인수로 고름
Character::Heal(int) 10
Character::Heal(int, int) 10 x 3
[오버라이딩] 실제 객체로 고름
Warrior::Attack()
Warrior::Attack()
[가리기] 포인터와 변수의 타입으로 고름
Character::PrintStatus()
Warrior::PrintStatus()
```

- `Heal`은 같은 클래스에 두 개가 있고 매개변수가 다릅니다. 인수가 하나면 첫 번째, 둘이면 두 번째가 불립니다.
- `Attack`은 가상 함수를 재정의했습니다. `Character*`로 부르든 `Warrior` 객체로 부르든 실제 객체인 `Warrior`의 함수가 실행됩니다.
- `PrintStatus`는 `virtual`이 없습니다. 같은 객체인데도 `Character*`로 부르면 `Character`의 함수가, `Warrior` 변수로 부르면 `Warrior`의 함수가 실행됩니다.

같은 객체가 부르는 방법에 따라 다르게 동작하는 가리기는 대부분 실수입니다. 파생 클래스에서 기반 클래스와 같은 이름의 함수를 만들 때는 기반 클래스의 함수를 `virtual`로 만들고 `override`를 붙여 오버라이딩으로 만듭니다.

### 14-13 다운캐스팅과 `dynamic_cast`

기반 클래스 포인터로는 기반 클래스에 선언된 멤버만 쓸 수 있습니다. `Mage`에만 있는 `GetMp()`는 `Character*`로 부를 수 없습니다. 이 함수를 부르려면 `Character*`를 `Mage*`로 바꿔야 합니다. 업캐스팅의 반대 방향인 이 변환을 **다운캐스팅**이라고 합니다.

업캐스팅은 언제나 안전합니다. 모든 `Mage`는 `Character`이기 때문입니다. 다운캐스팅은 그렇지 않습니다. `Character*`가 가리키는 객체가 `Mage`일 수도 있고 `Warrior`일 수도 있습니다.

**`dynamic_cast`**는 실행 중에 실제 객체의 타입을 확인하고 나서 변환하는 캐스트입니다. 가리키는 객체가 정말 그 타입이면 변환한 포인터를 주고, 아니면 `nullptr`을 줍니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual ~Character() = default;

    const string& GetName() const
    {
        return m_name;
    }

private:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name), m_rage(77)
    {
    }

    int GetRage() const
    {
        return m_rage;
    }

private:
    int m_rage;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name), m_mp(50)
    {
    }

    int GetMp() const
    {
        return m_mp;
    }

private:
    int m_mp;
};

void PrintMp(Character* c)
{
    Mage* m = dynamic_cast<Mage*>(c);

    if (m != nullptr)
    {
        cout << c->GetName() << ": MP " << m->GetMp() << endl;
    }
    else
    {
        cout << c->GetName() << ": 마법사가 아님" << endl;
    }
}

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    PrintMp(&bora);
    PrintMp(&arin);
    return 0;
}
```

**실행 결과**

```text
Bora: MP 50
Arin: 마법사가 아님
```

- `PrintMp(&bora)`에서 `c`가 가리키는 객체는 `Mage`입니다. `dynamic_cast<Mage*>(c)`는 `Mage*`를 돌려주고, 이 포인터로 `GetMp()`를 부를 수 있습니다.
- `PrintMp(&arin)`에서 `c`가 가리키는 객체는 `Warrior`입니다. `dynamic_cast<Mage*>(c)`는 `nullptr`을 돌려줍니다.
- `dynamic_cast`의 결과는 쓰기 전에 반드시 `nullptr`인지 검사합니다.

**`static_cast`로 바꾸면**

14-1에서 쓴 `static_cast`도 다운캐스팅을 할 수 있습니다. 하지만 `static_cast`는 실제 객체의 타입을 확인하지 않습니다. "이 포인터는 `Mage`를 가리킨다"는 프로그래머의 말을 그대로 믿습니다. `PrintMp`를 `static_cast`로 바꿔 봅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual ~Character() = default;

    const string& GetName() const
    {
        return m_name;
    }

private:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name), m_rage(77)
    {
    }

    int GetRage() const
    {
        return m_rage;
    }

private:
    int m_rage;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name), m_mp(50)
    {
    }

    int GetMp() const
    {
        return m_mp;
    }

private:
    int m_mp;
};

void PrintMpUnsafe(Character* c)
{
    Mage* m = static_cast<Mage*>(c);
    cout << c->GetName() << ": MP " << m->GetMp() << endl;
}

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    PrintMpUnsafe(&bora);
    PrintMpUnsafe(&arin);
    return 0;
}
```

**실행 결과(한 예)**

```text
Bora: MP 50
Arin: MP 77
```

- 컴파일 오류도 경고도 없습니다.
- 전사 Arin의 MP가 77로 나왔습니다. 전사에게는 MP가 없습니다. 77은 `Warrior`의 `m_rage` 값입니다.

`Warrior` 객체와 `Mage` 객체는 `Character` 부분 바로 뒤에 `int` 하나가 있는 같은 모양입니다. `GetMp()`는 "`Character` 부분 뒤의 `int`를 읽어라"로 컴파일되어 있으므로, `Warrior` 객체에 대해 실행하면 그 자리에 있는 `m_rage`를 MP라고 읽습니다.

```text
Warrior 객체                 Mage*로 잘못 보면
┌──────────────┐            ┌──────────────┐
│ Character    │            │ Character    │
│ 부분         │            │ 부분         │
├──────────────┤            ├──────────────┤
│ m_rage = 77  │            │ m_mp 자리    │ ← GetMp()가 77을 읽음
└──────────────┘            └──────────────┘
```

이번에는 우연히 그럴듯한 숫자가 나왔습니다. 파생 클래스의 모양이 다르면 쓰레기 값이 나오거나 객체 바깥의 메모리를 읽고 쓰게 됩니다. 실제 타입이 다른 객체를 `static_cast`로 다운캐스팅해 쓰는 것은 결과가 정해져 있지 않은 잘못된 코드입니다.

| | `static_cast<Mage*>(c)` | `dynamic_cast<Mage*>(c)` |
|---|---|---|
| 실제 타입 확인 | 하지 않음 | 실행 중에 확인 |
| 타입이 다를 때 | 잘못된 포인터를 그대로 줌 | `nullptr`을 줌 |
| 비용 | 없음 | 타입 정보를 비교하는 시간이 듦 |
| 필요한 조건 | 상속 관계 | 상속 관계와 기반 클래스의 가상 함수 |

**가상 함수가 있어야 한다**

`dynamic_cast`는 vptr을 따라가 실제 타입 정보를 찾습니다. 그래서 기반 클래스에 가상 함수가 하나도 없으면 쓸 수 없습니다. 위 프로그램의 `Character`에서 `virtual ~Character() = default;` 줄을 지우고 `dynamic_cast<Mage*>(c)`를 쓰면 다음 오류가 납니다.

```text
error C2683: 'dynamic_cast': 'Character'은(는) 다형 형식이 아닙니다.
```

"다형 형식"은 가상 함수가 하나 이상 있는 클래스를 말합니다. 가상 소멸자도 가상 함수이므로, 14-8의 규칙대로 가상 소멸자를 둔 클래스는 `dynamic_cast`를 쓸 수 있습니다.

**선언과 검사를 한 줄에**

`if`의 조건 자리에 변수 선언을 쓸 수 있습니다. 이때 선언한 포인터가 `nullptr`이 아니면 조건이 참입니다. 변환, 검사, 사용 범위 제한이 한 번에 됩니다.

```cpp
void PrintMp(Character* c)
{
    if (Mage* m = dynamic_cast<Mage*>(c))
    {
        cout << c->GetName() << ": MP " << m->GetMp() << endl;
    }
    else
    {
        cout << c->GetName() << ": 마법사가 아님" << endl;
    }
}
```

`m`은 이 `if`와 `else` 블록 안에서만 쓸 수 있습니다. 검사하지 않은 `m`을 `if` 밖에서 실수로 쓸 일이 없어지므로 이 모양을 권장합니다.

`dynamic_cast`는 참조에도 쓸 수 있습니다. 참조에는 `nullptr`이 없어서 실패를 예외로 알리며, 예외는 Chapter 20에서 다룹니다.

### 14-14 `dynamic_cast`를 줄이는 설계

`dynamic_cast`가 있으니 직업마다 다른 정보를 다음과 같이 출력할 수 있습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual ~Character() = default;

    const string& GetName() const
    {
        return m_name;
    }

private:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    int GetRage() const
    {
        return 30;
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    int GetMp() const
    {
        return 50;
    }
};

class Archer : public Character
{
public:
    Archer(const string& name)
        : Character(name)
    {
    }

    int GetArrows() const
    {
        return 12;
    }
};

class Villager : public Character
{
public:
    Villager(const string& name)
        : Character(name)
    {
    }
};

void PrintExtra(const Character* c)
{
    if (const Warrior* w = dynamic_cast<const Warrior*>(c))
    {
        cout << "  분노 " << w->GetRage() << endl;
    }
    else if (const Mage* m = dynamic_cast<const Mage*>(c))
    {
        cout << "  MP " << m->GetMp() << endl;
    }
    else if (const Archer* a = dynamic_cast<const Archer*>(c))
    {
        cout << "  화살 " << a->GetArrows() << endl;
    }
}

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");
    Archer cera("Cera");
    Villager tom("Tom");

    vector<const Character*> all;
    all.push_back(&arin);
    all.push_back(&bora);
    all.push_back(&cera);
    all.push_back(&tom);

    for (const Character* c : all)
    {
        cout << c->GetName() << endl;
        PrintExtra(c);
    }
    return 0;
}
```

**실행 결과**

```text
Arin
  분노 30
Bora
  MP 50
Cera
  화살 12
Tom
```

동작은 맞습니다. 하지만 `PrintExtra`의 모양을 보면 14-1의 `switch`가 `if`-`else if` 사슬로 바뀌었을 뿐입니다. 직업이 하나 늘 때마다 `else if`를 추가해야 하고, 빠뜨려도 컴파일러는 알려 주지 않습니다. 게다가 `dynamic_cast`는 하나하나가 실행 중에 타입을 비교하는 비용이 듭니다.

"타입에 따라 다르게 동작한다"는 것은 가상 함수가 하는 일입니다. 달라지는 동작을 가상 함수로 옮깁니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name)
        : m_name(name)
    {
    }

    virtual ~Character() = default;

    const string& GetName() const
    {
        return m_name;
    }

    virtual void PrintExtra() const
    {
    }

private:
    string m_name;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name)
    {
    }

    void PrintExtra() const override
    {
        cout << "  분노 " << m_rage << endl;
    }

private:
    int m_rage = 30;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name)
    {
    }

    void PrintExtra() const override
    {
        cout << "  MP " << m_mp << endl;
    }

private:
    int m_mp = 50;
};

class Archer : public Character
{
public:
    Archer(const string& name)
        : Character(name)
    {
    }

    void PrintExtra() const override
    {
        cout << "  화살 " << m_arrows << endl;
    }

private:
    int m_arrows = 12;
};

class Villager : public Character
{
public:
    Villager(const string& name)
        : Character(name)
    {
    }
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");
    Archer cera("Cera");
    Villager tom("Tom");

    vector<const Character*> all;
    all.push_back(&arin);
    all.push_back(&bora);
    all.push_back(&cera);
    all.push_back(&tom);

    for (const Character* c : all)
    {
        cout << c->GetName() << endl;
        c->PrintExtra();
    }
    return 0;
}
```

**실행 결과**

```text
Arin
  분노 30
Bora
  MP 50
Cera
  화살 12
Tom
```

- 출력은 같습니다.
- `Character::PrintExtra`는 아무것도 하지 않는 가상 함수입니다. 덧붙일 정보가 없는 `Villager`는 재정의하지 않습니다.
- 각 직업의 정보를 출력하는 코드가 그 직업의 클래스 안으로 들어갔습니다. 새 직업을 추가할 때 고칠 바깥 함수가 없습니다.
- `GetRage`, `GetMp`, `GetArrows` 같은 직업 전용 getter를 밖에 열어 둘 필요도 없어졌습니다.

`dynamic_cast`를 쓰고 싶어질 때는 먼저 다음을 확인합니다.

| 상황 | 고를 방법 |
|---|---|
| 종류마다 다르게 해야 하는 동작이 있다 | 기반 클래스에 가상 함수를 만들고 각 클래스가 재정의 |
| `dynamic_cast`가 `if`-`else if`로 줄줄이 이어진다 | 가상 함수로 옮김 |
| 특정 타입 하나에만 있는 기능을 한 곳에서 잠깐 써야 한다 | `dynamic_cast`와 `nullptr` 검사 |

### 14-15 생성자와 가상 함수

가상 함수가 실제 객체의 함수를 부르지 않는 경우가 하나 있습니다. 생성자 안에서 가상 함수를 부를 때입니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    Character()
    {
        cout << "Character 생성자" << endl;
        Introduce();
    }

    virtual ~Character() = default;

    virtual void Introduce() const
    {
        cout << "  나는 Character" << endl;
    }
};

class Mage : public Character
{
public:
    Mage()
    {
        cout << "Mage 생성자" << endl;
        Introduce();
    }

    void Introduce() const override
    {
        cout << "  나는 Mage, MP " << m_mp << endl;
    }

private:
    int m_mp = 50;
};

int main()
{
    Mage bora;

    cout << "생성이 끝난 뒤" << endl;
    Character& c = bora;
    c.Introduce();
    return 0;
}
```

**실행 결과**

```text
Character 생성자
  나는 Character
Mage 생성자
  나는 Mage, MP 50
생성이 끝난 뒤
  나는 Mage, MP 50
```

- `Mage` 객체를 만들고 있는데도, `Character` 생성자 안의 `Introduce()`는 `Character::Introduce`를 실행했습니다.
- `Mage` 생성자 안에서 부른 `Introduce()`와 생성이 끝난 뒤 기반 클래스 참조로 부른 `Introduce()`는 `Mage::Introduce`를 실행했습니다.

Chapter 13의 생성 순서를 떠올리면 이유를 알 수 있습니다. 기반 클래스의 생성자가 먼저 실행되고, 그동안 `Mage` 부분은 아직 만들어지지 않았습니다. `m_mp`에는 아직 50이 들어가지 않았습니다. 이때 `Mage::Introduce`가 실행된다면 초기화되지 않은 `m_mp`를 읽게 됩니다. C++은 이런 일을 막기 위해, `Character` 생성자가 실행되는 동안에는 객체를 `Character`로 취급합니다.

```text
Mage bora; 가 실행되는 순서

① Character 생성자 실행     vptr → Character의 테이블     Introduce() → Character::Introduce
② Mage의 멤버 초기화        m_mp = 50
③ Mage 생성자 실행          vptr → Mage의 테이블          Introduce() → Mage::Introduce
```

14-10의 vptr로 보면, vptr은 각 생성자가 시작될 때 그 클래스의 테이블을 가리키도록 바뀝니다. `Character` 생성자가 도는 동안에는 vptr이 `Character`의 테이블을 가리키고 있습니다.

소멸자에서도 같습니다. `Character`의 소멸자가 실행될 때는 `Mage` 부분이 이미 소멸된 뒤이므로, 그 안에서 가상 함수를 부르면 `Character`의 함수가 실행됩니다.

**규칙: 생성자와 소멸자 안에서는 가상 함수를 부르지 않습니다.** 파생 클래스에 따라 달라지는 초기 설정이 필요하면, 파생 클래스의 생성자가 기반 클래스의 생성자에 값을 넘기거나, 객체를 다 만든 뒤에 따로 초기화 함수를 부릅니다.

### 14-16 종합: 몬스터 웨이브

몬스터 네 마리가 한꺼번에 나오는 웨이브를 만듭니다. 규칙은 다음과 같습니다.

- 플레이어 Arin은 HP 400, 공격력 50, 골드 100으로 시작합니다.
- 매 턴 플레이어가 맨 앞의 몬스터를 공격하고, 그다음 살아 있는 몬스터가 모두 플레이어를 공격합니다.
- 몬스터마다 공격 방식과 경험치가 다릅니다.

| 몬스터 | HP | 공격력 | 공격 방식 | 경험치 |
|---|---|---|---|---|
| `Slime` | 30 | 5 | 기본 공격 | 5 |
| `Goblin` | 45 | 8 | 찌르기를 하고 골드 10을 훔침 | 10 |
| `Orc` | 80 | 12 | 2턴마다 피해가 두 배인 강타 | 25 |
| `Dragon` | 300 | 30 | 화염 숨결 | 200 |

`Monster`의 가상 함수는 `Attack`과 `GetExp` 두 개입니다. 로그를 찍고 피해를 주는 공통 코드는 `protected` 함수 `Hit`에 모아 파생 클래스들이 함께 씁니다. `Orc`는 공격할 때마다 턴 수를 세어야 하므로 `Attack`은 `const`가 아닌 함수로 만들었습니다. `Dragon`은 `final` 클래스입니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp, int attack, int gold)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack), m_gold(gold)
    {
    }

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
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

    int LoseGold(int amount)
    {
        if (amount > m_gold)
        {
            amount = m_gold;
        }
        m_gold -= amount;
        return amount;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << ", 골드 " << m_gold << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
    int m_gold;
};

class Monster
{
public:
    Monster(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_attack(attack)
    {
    }

    virtual ~Monster() = default;

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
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

    virtual void Attack(Player& target)
    {
        Hit(target, "공격", m_attack);
    }

    virtual int GetExp() const
    {
        return 1;
    }

protected:
    void Hit(Player& target, const string& skill, int damage) const
    {
        cout << m_name << "의 " << skill << "! " << target.GetName() << "에게 " << damage << " 피해" << endl;
        target.TakeDamage(damage);
    }

private:
    string m_name;
    int m_hp;
    int m_attack;
};

class Slime : public Monster
{
public:
    Slime()
        : Monster("Slime", 30, 5)
    {
    }

    int GetExp() const override
    {
        return 5;
    }
};

class Goblin : public Monster
{
public:
    Goblin()
        : Monster("Goblin", 45, 8)
    {
    }

    void Attack(Player& target) override
    {
        Hit(target, "찌르기", GetAttack());
        int stolen = target.LoseGold(10);
        cout << "  " << GetName() << "이 골드 " << stolen << "을 훔침" << endl;
    }

    int GetExp() const override
    {
        return 10;
    }
};

class Orc : public Monster
{
public:
    Orc()
        : Monster("Orc", 80, 12)
    {
    }

    void Attack(Player& target) override
    {
        m_turn++;
        if (m_turn % 2 == 0)
        {
            Hit(target, "강타", GetAttack() * 2);
        }
        else
        {
            Monster::Attack(target);
        }
    }

    int GetExp() const override
    {
        return 25;
    }

private:
    int m_turn = 0;
};

class Dragon final : public Monster
{
public:
    Dragon()
        : Monster("Dragon", 300, 30)
    {
    }

    void Attack(Player& target) override
    {
        Hit(target, "화염 숨결", GetAttack());
    }

    int GetExp() const override
    {
        return 200;
    }
};

int main()
{
    Player hero("Arin", 400, 50, 100);

    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Slime>());
    field.push_back(make_unique<Goblin>());
    field.push_back(make_unique<Orc>());
    field.push_back(make_unique<Dragon>());

    int totalExp = 0;
    int turn = 0;

    while (hero.IsAlive() && !field.empty())
    {
        turn++;
        cout << "=== " << turn << "턴 ===" << endl;

        cout << hero.GetName() << "의 공격! " << field[0]->GetName() << "에게 " << hero.GetAttack() << " 피해" << endl;
        field[0]->TakeDamage(hero.GetAttack());

        if (!field[0]->IsAlive())
        {
            cout << field[0]->GetName() << " 처치, 경험치 +" << field[0]->GetExp() << endl;
            totalExp += field[0]->GetExp();
            field.erase(field.begin());
        }

        for (const auto& m : field)
        {
            if (hero.IsAlive())
            {
                m->Attack(hero);
            }
        }
        hero.PrintStatus();
    }

    cout << "=== 결과 ===" << endl;
    if (hero.IsAlive())
    {
        cout << "승리! " << turn << "턴, 총 경험치 " << totalExp << endl;
    }
    else
    {
        cout << "패배... " << turn << "턴, 총 경험치 " << totalExp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
=== 1턴 ===
Arin의 공격! Slime에게 50 피해
Slime 처치, 경험치 +5
Goblin의 찌르기! Arin에게 8 피해
  Goblin이 골드 10을 훔침
Orc의 공격! Arin에게 12 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 350/400, 골드 90
=== 2턴 ===
Arin의 공격! Goblin에게 50 피해
Goblin 처치, 경험치 +10
Orc의 강타! Arin에게 24 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 296/400, 골드 90
=== 3턴 ===
Arin의 공격! Orc에게 50 피해
Orc의 공격! Arin에게 12 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 254/400, 골드 90
=== 4턴 ===
Arin의 공격! Orc에게 50 피해
Orc 처치, 경험치 +25
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 224/400, 골드 90
=== 5턴 ===
Arin의 공격! Dragon에게 50 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 194/400, 골드 90
=== 6턴 ===
Arin의 공격! Dragon에게 50 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 164/400, 골드 90
=== 7턴 ===
Arin의 공격! Dragon에게 50 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 134/400, 골드 90
=== 8턴 ===
Arin의 공격! Dragon에게 50 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 104/400, 골드 90
=== 9턴 ===
Arin의 공격! Dragon에게 50 피해
Dragon의 화염 숨결! Arin에게 30 피해
Arin HP 74/400, 골드 90
=== 10턴 ===
Arin의 공격! Dragon에게 50 피해
Dragon 처치, 경험치 +200
Arin HP 74/400, 골드 90
=== 결과 ===
승리! 10턴, 총 경험치 240
```

- `field`는 `vector<unique_ptr<Monster>>`입니다. 네 종류의 몬스터를 한 목록에 담고, 쓰러진 몬스터는 `erase`로 지우면 메모리까지 정리됩니다. `Monster`의 소멸자는 가상 소멸자입니다.
- `m->Attack(hero)` 한 줄이 몬스터마다 다른 일을 합니다. 1턴을 보면 고블린은 찌르고 골드를 훔치고, 오크는 기본 공격을, 드래곤은 화염 숨결을 씁니다.
- `Slime`은 `Attack`을 재정의하지 않아 `Monster::Attack`을 그대로 쓰도록 만들었지만, 첫 턴에 쓰러져 공격할 기회가 없었습니다.
- `Orc::Attack`은 짝수 번째 공격일 때만 강타를 쓰고, 나머지는 `Monster::Attack(target)`으로 기반 클래스의 공격을 부릅니다. 2턴에 24 피해의 강타가 나옵니다.
- `field[0]->GetExp()`도 가상 함수라서 쓰러진 몬스터의 종류에 맞는 경험치가 더해집니다. 5 + 10 + 25 + 200 = 240입니다.
- `while` 반복문에는 몬스터의 종류 이름이 한 번도 나오지 않습니다. 새 몬스터를 추가하려면 클래스를 하나 만들고 `push_back` 한 줄을 넣으면 됩니다.

`Monster::Attack`과 `Monster::GetExp`에는 "따로 정하지 않았을 때"의 몸체가 들어 있습니다. 기반 클래스에 구현을 둘 수 없는 함수를 위한 순수 가상 함수는 Chapter 15에서 다룹니다.

## 연습문제

정답 코드의 기반 클래스에는 14-8의 규칙에 따라 가상 소멸자가 있습니다. 크기가 나오는 출력은 Visual Studio x64 기준입니다.

### 쉬움

#### 1. `virtual` 붙이기

아래 프로그램은 개와 고양이를 `Animal*` 배열에 담아 `Speak()`를 부릅니다. 지금은 두 줄 모두 `...`이 출력됩니다. 단어 하나만 추가해 개는 `멍멍`, 고양이는 `야옹`이 출력되게 고치세요.

```cpp
#include <iostream>
using namespace std;

class Animal
{
public:
    void Speak() const
    {
        cout << "..." << endl;
    }
};

class Dog : public Animal
{
public:
    void Speak() const
    {
        cout << "멍멍" << endl;
    }
};

class Cat : public Animal
{
public:
    void Speak() const
    {
        cout << "야옹" << endl;
    }
};

int main()
{
    Dog dog;
    Cat cat;
    Animal* animals[2] = { &dog, &cat };

    for (int i = 0; i < 2; i++)
    {
        animals[i]->Speak();
    }
    return 0;
}
```

**실행 결과**

```text
...
...
```

**입력 예**: 없음

**출력 예**

```text
멍멍
야옹
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class Animal
{
public:
    virtual void Speak() const
    {
        cout << "..." << endl;
    }
};

class Dog : public Animal
{
public:
    void Speak() const
    {
        cout << "멍멍" << endl;
    }
};

class Cat : public Animal
{
public:
    void Speak() const
    {
        cout << "야옹" << endl;
    }
};

int main()
{
    Dog dog;
    Cat cat;
    Animal* animals[2] = { &dog, &cat };

    for (int i = 0; i < 2; i++)
    {
        animals[i]->Speak();
    }
    return 0;
}
```

`Animal::Speak` 앞에 `virtual`을 붙이면 `animals[i]->Speak()`가 실제 객체의 함수를 부릅니다. `Dog`와 `Cat`의 `Speak`는 `virtual`을 적지 않아도 가상 함수입니다.

</details>

#### 2. `override` 붙이기

무기 클래스 `Weapon`과 이를 상속한 `Sword`, `Bow`를 만드세요. `Weapon`에는 `무기를 사용합니다`를 출력하는 가상 함수 `Use()`와 가상 소멸자가 있습니다. `Sword`와 `Bow`는 `Use()`를 `override`로 재정의합니다. `Weapon*` 배열에 `Sword`, `Bow`, `Weapon` 객체를 차례로 담아 `Use()`를 부르세요.

**입력 예**: 없음

**출력 예**

```text
검으로 벱니다
활을 쏩니다
무기를 사용합니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class Weapon
{
public:
    virtual ~Weapon() = default;

    virtual void Use() const
    {
        cout << "무기를 사용합니다" << endl;
    }
};

class Sword : public Weapon
{
public:
    void Use() const override
    {
        cout << "검으로 벱니다" << endl;
    }
};

class Bow : public Weapon
{
public:
    void Use() const override
    {
        cout << "활을 쏩니다" << endl;
    }
};

int main()
{
    Sword sword;
    Bow bow;
    Weapon fist;

    Weapon* weapons[3] = { &sword, &bow, &fist };

    for (int i = 0; i < 3; i++)
    {
        weapons[i]->Use();
    }
    return 0;
}
```

세 번째 객체는 실제 타입이 `Weapon`이므로 기반 클래스의 `Use`가 실행됩니다.

</details>

#### 3. 출력 예측하기

아래 프로그램의 출력 네 줄을 실행하지 않고 예측하세요. `Move`는 가상 함수이고 `Rest`는 가상 함수가 아닙니다.

```cpp
#include <iostream>
using namespace std;

class Unit
{
public:
    virtual ~Unit() = default;

    virtual void Move() const
    {
        cout << "Unit 이동" << endl;
    }

    void Rest() const
    {
        cout << "Unit 휴식" << endl;
    }
};

class Knight : public Unit
{
public:
    void Move() const override
    {
        cout << "Knight 돌격" << endl;
    }

    void Rest() const
    {
        cout << "Knight 휴식" << endl;
    }
};

int main()
{
    Knight knight;
    Unit* u = &knight;

    u->Move();
    u->Rest();
    knight.Move();
    knight.Rest();
    return 0;
}
```

**입력 예**: 없음

<details><summary>정답</summary>

**실행 결과**

```text
Knight 돌격
Unit 휴식
Knight 돌격
Knight 휴식
```

- `u->Move()`: 가상 함수이므로 실제 객체인 `Knight`의 함수가 실행됩니다.
- `u->Rest()`: 가상 함수가 아니므로 포인터의 타입 `Unit*`에 따라 `Unit::Rest`가 실행됩니다.
- `knight.Move()`, `knight.Rest()`: `Knight` 객체로 직접 불렀으므로 둘 다 `Knight`의 함수입니다.

</details>

#### 4. 가상 소멸자로 고치기

아래 프로그램은 `delete effect;`에서 `FireEffect`의 소멸자가 실행되지 않습니다. 한 곳을 고쳐 두 소멸자의 로그가 모두 나오게 하세요.

```cpp
#include <iostream>
using namespace std;

class Effect
{
public:
    ~Effect()
    {
        cout << "Effect 소멸" << endl;
    }

    virtual void Play() const
    {
        cout << "효과 재생" << endl;
    }
};

class FireEffect : public Effect
{
public:
    ~FireEffect()
    {
        cout << "FireEffect 소멸: 불꽃 정리" << endl;
    }

    void Play() const override
    {
        cout << "불꽃 효과 재생" << endl;
    }
};

int main()
{
    Effect* effect = new FireEffect();
    effect->Play();
    delete effect;
    return 0;
}
```

**실행 결과**

```text
불꽃 효과 재생
Effect 소멸
```

**입력 예**: 없음

**출력 예**

```text
불꽃 효과 재생
FireEffect 소멸: 불꽃 정리
Effect 소멸
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class Effect
{
public:
    virtual ~Effect()
    {
        cout << "Effect 소멸" << endl;
    }

    virtual void Play() const
    {
        cout << "효과 재생" << endl;
    }
};

class FireEffect : public Effect
{
public:
    ~FireEffect() override
    {
        cout << "FireEffect 소멸: 불꽃 정리" << endl;
    }

    void Play() const override
    {
        cout << "불꽃 효과 재생" << endl;
    }
};

int main()
{
    Effect* effect = new FireEffect();
    effect->Play();
    delete effect;
    return 0;
}
```

`Effect`의 소멸자에 `virtual`을 붙이면 `delete effect;`가 실제 객체인 `FireEffect`의 소멸자부터 실행합니다. `~FireEffect()`의 `override`는 없어도 동작하지만, 기반 클래스의 소멸자가 가상인지 컴파일러가 확인해 줍니다.

</details>

#### 5. `unique_ptr`로 담기

`Npc`를 상속한 상인 `Merchant`와 경비병 `Guard`를 만들고, 가상 함수 `Talk()`를 재정의하세요. `vector<unique_ptr<Npc>>`에 `make_unique`로 상인, 경비병, 상인 순서로 넣고 모두 `Talk()`를 부르세요. `new`와 `delete`는 쓰지 않습니다.

**입력 예**: 없음

**출력 예**

```text
상인: 좋은 물건 있습니다
경비병: 멈춰라
상인: 좋은 물건 있습니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <vector>
using namespace std;

class Npc
{
public:
    virtual ~Npc() = default;

    virtual void Talk() const
    {
        cout << "..." << endl;
    }
};

class Merchant : public Npc
{
public:
    void Talk() const override
    {
        cout << "상인: 좋은 물건 있습니다" << endl;
    }
};

class Guard : public Npc
{
public:
    void Talk() const override
    {
        cout << "경비병: 멈춰라" << endl;
    }
};

int main()
{
    vector<unique_ptr<Npc>> npcs;
    npcs.push_back(make_unique<Merchant>());
    npcs.push_back(make_unique<Guard>());
    npcs.push_back(make_unique<Merchant>());

    for (const auto& npc : npcs)
    {
        npc->Talk();
    }
    return 0;
}
```

`make_unique<Merchant>()`가 만든 `unique_ptr<Merchant>`는 `unique_ptr<Npc>`로 바뀌어 들어갑니다. `npcs`가 사라질 때 세 객체가 자동으로 `delete`됩니다.

</details>

### 보통

#### 6. 도형 넓이의 합

도형 클래스 `Shape`에 가상 함수 `string Name() const`와 `double Area() const`를 만들고, 이를 상속한 `Rect`, `Circle`, `Triangle`을 만드세요. 넓이는 사각형이 가로 × 세로, 원이 3.14 × 반지름 × 반지름, 삼각형이 밑변 × 높이 ÷ 2입니다. `vector<unique_ptr<Shape>>`에 `Rect(4, 3)`, `Circle(2)`, `Triangle(5, 3)`을 담아 각 도형의 이름과 넓이, 그리고 넓이의 합을 출력하세요.

**입력 예**: 없음

**출력 예**

```text
Rect: 12
Circle: 12.56
Triangle: 7.5
합계: 32.06
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Shape
{
public:
    virtual ~Shape() = default;

    virtual string Name() const
    {
        return "Shape";
    }

    virtual double Area() const
    {
        return 0.0;
    }
};

class Rect : public Shape
{
public:
    Rect(double width, double height)
        : m_width(width), m_height(height)
    {
    }

    string Name() const override
    {
        return "Rect";
    }

    double Area() const override
    {
        return m_width * m_height;
    }

private:
    double m_width;
    double m_height;
};

class Circle : public Shape
{
public:
    Circle(double radius)
        : m_radius(radius)
    {
    }

    string Name() const override
    {
        return "Circle";
    }

    double Area() const override
    {
        return 3.14 * m_radius * m_radius;
    }

private:
    double m_radius;
};

class Triangle : public Shape
{
public:
    Triangle(double base, double height)
        : m_base(base), m_height(height)
    {
    }

    string Name() const override
    {
        return "Triangle";
    }

    double Area() const override
    {
        return m_base * m_height / 2;
    }

private:
    double m_base;
    double m_height;
};

int main()
{
    vector<unique_ptr<Shape>> shapes;
    shapes.push_back(make_unique<Rect>(4, 3));
    shapes.push_back(make_unique<Circle>(2));
    shapes.push_back(make_unique<Triangle>(5, 3));

    double total = 0.0;
    for (const auto& s : shapes)
    {
        cout << s->Name() << ": " << s->Area() << endl;
        total += s->Area();
    }
    cout << "합계: " << total << endl;
    return 0;
}
```

반복문은 도형의 종류를 모릅니다. 값을 돌려주는 가상 함수도 `void` 함수와 똑같이 실제 객체의 함수가 실행됩니다.

</details>

#### 7. 아이템마다 다른 효과

`Player`는 이름, HP, 최대 HP, 공격력을 가지고 `Heal(int)`, `TakeDamage(int)`, `AddAttack(int)`, `PrintStatus()`가 있습니다. `Item`에 가상 함수 `void Use(Player& player) const`를 만들고 세 아이템이 재정의하게 하세요.

- `Potion`: HP를 30 회복합니다.
- `Scroll`: 공격력을 5 올립니다.
- `Bomb`: 사용자가 20 피해를 받습니다.

HP 50/120, 공격력 15인 Arin이 `Item*` 배열에 담긴 물약, 두루마리, 폭탄을 차례로 사용한 뒤 상태를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
Potion 사용: HP +30
Scroll 사용: 공격력 +5
Bomb 사용: 폭발에 휘말려 HP -20
Arin HP 60/120, 공격력 20
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp, int maxHp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(maxHp), m_attack(attack)
    {
    }

    void Heal(int amount)
    {
        m_hp += amount;
        if (m_hp > m_maxHp)
        {
            m_hp = m_maxHp;
        }
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
    }

    void AddAttack(int amount)
    {
        m_attack += amount;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << ", 공격력 " << m_attack << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
};

class Item
{
public:
    virtual ~Item() = default;

    virtual void Use(Player& player) const
    {
        cout << "아무 일도 일어나지 않았습니다" << endl;
    }
};

class Potion : public Item
{
public:
    void Use(Player& player) const override
    {
        cout << "Potion 사용: HP +30" << endl;
        player.Heal(30);
    }
};

class Scroll : public Item
{
public:
    void Use(Player& player) const override
    {
        cout << "Scroll 사용: 공격력 +5" << endl;
        player.AddAttack(5);
    }
};

class Bomb : public Item
{
public:
    void Use(Player& player) const override
    {
        cout << "Bomb 사용: 폭발에 휘말려 HP -20" << endl;
        player.TakeDamage(20);
    }
};

int main()
{
    Player hero("Arin", 50, 120, 15);

    Potion potion;
    Scroll scroll;
    Bomb bomb;
    Item* bag[3] = { &potion, &scroll, &bomb };

    for (int i = 0; i < 3; i++)
    {
        bag[i]->Use(hero);
    }
    hero.PrintStatus();
    return 0;
}
```

HP는 50 + 30 - 20 = 60입니다. 아이템이 플레이어를 바꿔야 하므로 `Use`는 `Player&`를 받습니다.

</details>

#### 8. `switch`를 가상 함수로 바꾸기

아래 프로그램은 함정의 종류를 `enum class`로 구분하고 `switch`로 동작을 나눕니다. `Trap`을 기반 클래스로, 세 함정을 파생 클래스로 만들어 `enum class`와 `switch` 없이 같은 출력이 나오게 고치세요.

```cpp
#include <iostream>
#include <vector>
using namespace std;

enum class TrapKind
{
    Fire,
    Ice,
    Poison
};

struct Trap
{
    TrapKind kind;
};

void Trigger(const Trap& trap)
{
    switch (trap.kind)
    {
    case TrapKind::Fire:
        cout << "불 함정: 20 피해" << endl;
        break;
    case TrapKind::Ice:
        cout << "얼음 함정: 2턴 동안 멈춤" << endl;
        break;
    case TrapKind::Poison:
        cout << "독 함정: 3턴 동안 매 턴 5 피해" << endl;
        break;
    }
}

int main()
{
    vector<Trap> traps;
    traps.push_back({ TrapKind::Fire });
    traps.push_back({ TrapKind::Ice });
    traps.push_back({ TrapKind::Poison });

    for (const Trap& trap : traps)
    {
        Trigger(trap);
    }
    return 0;
}
```

**실행 결과**

```text
불 함정: 20 피해
얼음 함정: 2턴 동안 멈춤
독 함정: 3턴 동안 매 턴 5 피해
```

**입력 예**: 없음

**출력 예**

```text
불 함정: 20 피해
얼음 함정: 2턴 동안 멈춤
독 함정: 3턴 동안 매 턴 5 피해
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <vector>
using namespace std;

class Trap
{
public:
    virtual ~Trap() = default;

    virtual void Trigger() const
    {
        cout << "함정: 아무 일도 없음" << endl;
    }
};

class FireTrap : public Trap
{
public:
    void Trigger() const override
    {
        cout << "불 함정: 20 피해" << endl;
    }
};

class IceTrap : public Trap
{
public:
    void Trigger() const override
    {
        cout << "얼음 함정: 2턴 동안 멈춤" << endl;
    }
};

class PoisonTrap : public Trap
{
public:
    void Trigger() const override
    {
        cout << "독 함정: 3턴 동안 매 턴 5 피해" << endl;
    }
};

int main()
{
    vector<unique_ptr<Trap>> traps;
    traps.push_back(make_unique<FireTrap>());
    traps.push_back(make_unique<IceTrap>());
    traps.push_back(make_unique<PoisonTrap>());

    for (const auto& trap : traps)
    {
        trap->Trigger();
    }
    return 0;
}
```

`vector<Trap>`에 파생 객체를 값으로 넣으면 잘리므로 `vector<unique_ptr<Trap>>`으로 바꿨습니다. 새 함정을 추가할 때 `enum`과 `switch`를 고칠 필요가 없고, 클래스 하나와 `push_back` 한 줄만 추가하면 됩니다.

</details>

### 어려움

#### 9. 속도순 행동 큐

플레이어 쪽과 몬스터 쪽을 모두 `Character`로 다루는 전투를 만드세요.

- `Character`: 이름, HP, 공격력, 속도, 팀 번호를 가집니다. 가상 함수 `void Act(Character& target)`이 있습니다. 팀 번호는 플레이어 쪽이 0, 몬스터 쪽이 1입니다.
- `Hero`의 `Act`: `이름의 베기! 대상에게 N 피해`
- `Beast`의 `Act`: `이름의 물어뜯기! 대상에게 N 피해`
- 참가자는 Arin(HP 120, 공격력 15, 속도 7, 팀 0), Bora(90, 22, 9, 팀 0), Slime(30, 5, 3, 팀 1), Goblin(45, 8, 8, 팀 1)이고 이 순서로 `vector<Character*>`에 담습니다.
- 이 `vector`를 속도가 빠른 순으로 직접 정렬하고 행동 순서를 출력합니다.
- 라운드마다 순서대로 살아 있는 캐릭터가 행동합니다. 대상은 `vector`에서 가장 앞에 있는, 살아 있는 상대 팀 캐릭터입니다. 대상이 없으면 전투가 끝납니다.
- HP가 0이 된 캐릭터는 `이름 쓰러짐`을 출력합니다. 전투가 끝나면 이긴 쪽을 출력합니다.

**입력 예**: 없음

**출력 예**

```text
행동 순서: Bora Goblin Arin Slime
=== 1라운드 ===
Bora의 베기! Slime에게 22 피해
Goblin의 물어뜯기! Arin에게 8 피해
Arin의 베기! Slime에게 15 피해
Slime 쓰러짐
=== 2라운드 ===
Bora의 베기! Goblin에게 22 피해
Goblin의 물어뜯기! Arin에게 8 피해
Arin의 베기! Goblin에게 15 피해
=== 3라운드 ===
Bora의 베기! Goblin에게 22 피해
Goblin 쓰러짐
플레이어 쪽 승리
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack, int speed, int team)
        : m_name(name), m_hp(hp), m_attack(attack), m_speed(speed), m_team(team)
    {
    }

    virtual ~Character() = default;

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
    }

    int GetSpeed() const
    {
        return m_speed;
    }

    int GetTeam() const
    {
        return m_team;
    }

    bool IsAlive() const
    {
        return m_hp > 0;
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
        if (m_hp <= 0)
        {
            m_hp = 0;
            cout << m_name << " 쓰러짐" << endl;
        }
    }

    virtual void Act(Character& target)
    {
        cout << m_name << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
        target.TakeDamage(m_attack);
    }

private:
    string m_name;
    int m_hp;
    int m_attack;
    int m_speed;
    int m_team;
};

class Hero : public Character
{
public:
    Hero(const string& name, int hp, int attack, int speed)
        : Character(name, hp, attack, speed, 0)
    {
    }

    void Act(Character& target) override
    {
        cout << GetName() << "의 베기! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};

class Beast : public Character
{
public:
    Beast(const string& name, int hp, int attack, int speed)
        : Character(name, hp, attack, speed, 1)
    {
    }

    void Act(Character& target) override
    {
        cout << GetName() << "의 물어뜯기! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};

void SortBySpeed(vector<Character*>& order)
{
    for (size_t i = 0; i + 1 < order.size(); i++)
    {
        size_t fastest = i;
        for (size_t j = i + 1; j < order.size(); j++)
        {
            if (order[j]->GetSpeed() > order[fastest]->GetSpeed())
            {
                fastest = j;
            }
        }
        Character* temp = order[i];
        order[i] = order[fastest];
        order[fastest] = temp;
    }
}

Character* FindTarget(const vector<Character*>& all, int myTeam)
{
    for (Character* c : all)
    {
        if (c->IsAlive() && c->GetTeam() != myTeam)
        {
            return c;
        }
    }
    return nullptr;
}

int main()
{
    Hero arin("Arin", 120, 15, 7);
    Hero bora("Bora", 90, 22, 9);
    Beast slime("Slime", 30, 5, 3);
    Beast goblin("Goblin", 45, 8, 8);

    vector<Character*> all;
    all.push_back(&arin);
    all.push_back(&bora);
    all.push_back(&slime);
    all.push_back(&goblin);

    vector<Character*> order = all;
    SortBySpeed(order);

    cout << "행동 순서:";
    for (const Character* c : order)
    {
        cout << " " << c->GetName();
    }
    cout << endl;

    int winner = -1;
    int round = 0;
    while (winner == -1)
    {
        round++;
        cout << "=== " << round << "라운드 ===" << endl;

        for (Character* actor : order)
        {
            if (!actor->IsAlive())
            {
                continue;
            }

            Character* target = FindTarget(all, actor->GetTeam());
            if (target == nullptr)
            {
                winner = actor->GetTeam();
                break;
            }
            actor->Act(*target);
        }

        if (winner == -1 && FindTarget(all, 0) == nullptr)
        {
            winner = 0;
        }
        if (winner == -1 && FindTarget(all, 1) == nullptr)
        {
            winner = 1;
        }
    }

    if (winner == 0)
    {
        cout << "플레이어 쪽 승리" << endl;
    }
    else
    {
        cout << "몬스터 쪽 승리" << endl;
    }
    return 0;
}
```

- `all`과 `order`는 둘 다 `vector<Character*>`입니다. 같은 객체들의 주소를 서로 다른 순서로 담고 있습니다. 포인터만 복사하고 자리를 바꾸므로 객체는 잘리지 않습니다.
- `SortBySpeed`는 남은 것 가운데 가장 빠른 캐릭터를 앞으로 보내는 선택 정렬입니다.
- 전투 반복문은 `actor->Act(*target)` 한 줄로 플레이어와 몬스터를 구분 없이 행동시킵니다. 누가 베고 누가 물어뜯는지는 가상 함수가 정합니다.
- 팀 번호는 동작을 나누는 데 쓰지 않고 "누가 상대인가"를 찾는 데이터로만 씁니다.
- 반복문 안에서 대상이 없어 끝나는 경우와, 라운드의 마지막 행동으로 상대가 모두 쓰러지는 경우를 둘 다 확인합니다. `FindTarget(all, 0)`은 팀 0의 상대, 곧 살아 있는 몬스터를 찾습니다.

</details>

#### 10. 위젯 트리

화면 구성 요소를 트리로 만드는 프로그램을 작성하세요.

- `Widget`: 이름을 가지고, 가상 함수 `void Draw(int depth) const`와 가상 소멸자가 있습니다. `Draw`는 `depth`마다 공백 두 칸씩 들여쓴 뒤 자기 모습을 한 줄 출력합니다.
- `Label`: `Label "이름"`을 출력합니다.
- `Button`: `Button [이름]`을 출력합니다.
- `Panel`: `Panel 이름`을 출력하고, 자기가 가진 자식 위젯들의 `Draw(depth + 1)`을 차례로 부릅니다. 자식은 `vector<unique_ptr<Widget>>`으로 소유하고 `Add`로 추가합니다. 자식으로 `Panel`도 넣을 수 있습니다.
- `Label`, `Button`, `Panel`의 소멸자는 각각 `소멸: Label 이름`처럼 종류와 이름을 출력합니다.

다음 트리를 만들어 그리고, 그린 뒤 `[닫기]`를 출력하고 루트를 `reset()`으로 지워 소멸 순서를 확인하세요.

```text
Panel Window
├─ Label "Inventory"
├─ Panel Buttons
│   ├─ Button [OK]
│   └─ Button [Cancel]
└─ Label "Gold: 100"
```

**입력 예**: 없음

**출력 예**

```text
Panel Window
  Label "Inventory"
  Panel Buttons
    Button [OK]
    Button [Cancel]
  Label "Gold: 100"
[닫기]
소멸: Panel Window
소멸: Label Inventory
소멸: Panel Buttons
소멸: Button OK
소멸: Button Cancel
소멸: Label Gold: 100
[main 끝]
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Widget
{
public:
    Widget(const string& name)
        : m_name(name)
    {
    }

    virtual ~Widget() = default;

    const string& GetName() const
    {
        return m_name;
    }

    virtual void Draw(int depth) const
    {
        PrintIndent(depth);
        cout << "Widget " << m_name << endl;
    }

protected:
    void PrintIndent(int depth) const
    {
        for (int i = 0; i < depth; i++)
        {
            cout << "  ";
        }
    }

private:
    string m_name;
};

class Label : public Widget
{
public:
    Label(const string& name)
        : Widget(name)
    {
    }

    ~Label() override
    {
        cout << "소멸: Label " << GetName() << endl;
    }

    void Draw(int depth) const override
    {
        PrintIndent(depth);
        cout << "Label \"" << GetName() << "\"" << endl;
    }
};

class Button : public Widget
{
public:
    Button(const string& name)
        : Widget(name)
    {
    }

    ~Button() override
    {
        cout << "소멸: Button " << GetName() << endl;
    }

    void Draw(int depth) const override
    {
        PrintIndent(depth);
        cout << "Button [" << GetName() << "]" << endl;
    }
};

class Panel : public Widget
{
public:
    Panel(const string& name)
        : Widget(name)
    {
    }

    ~Panel() override
    {
        cout << "소멸: Panel " << GetName() << endl;
    }

    void Add(unique_ptr<Widget> child)
    {
        m_children.push_back(move(child));
    }

    void Draw(int depth) const override
    {
        PrintIndent(depth);
        cout << "Panel " << GetName() << endl;

        for (const auto& child : m_children)
        {
            child->Draw(depth + 1);
        }
    }

private:
    vector<unique_ptr<Widget>> m_children;
};

int main()
{
    unique_ptr<Panel> buttons = make_unique<Panel>("Buttons");
    buttons->Add(make_unique<Button>("OK"));
    buttons->Add(make_unique<Button>("Cancel"));

    unique_ptr<Panel> window = make_unique<Panel>("Window");
    window->Add(make_unique<Label>("Inventory"));
    window->Add(move(buttons));
    window->Add(make_unique<Label>("Gold: 100"));

    window->Draw(0);

    cout << "[닫기]" << endl;
    window.reset();

    cout << "[main 끝]" << endl;
    return 0;
}
```

- `Panel::Draw`는 자식의 종류를 묻지 않고 `child->Draw(depth + 1)`만 부릅니다. 자식이 `Panel`이면 그 `Panel::Draw`가 다시 자기 자식들을 그리므로, 함수가 트리를 따라 재귀적으로 불립니다.
- `window.reset()`은 루트 `Panel` 하나만 지웁니다. `Panel`의 소멸자 몸체가 먼저 실행되어 `소멸: Panel Window`가 나오고, 그다음 멤버인 `m_children`이 사라지면서 자식들이 앞에서부터 차례로 `delete`됩니다. 자식 `Panel`도 같은 순서로 자기 자식을 지웁니다.
- `m_children`의 원소 타입은 `unique_ptr<Widget>`입니다. `Widget`의 소멸자가 가상 소멸자가 아니면 `Label`, `Button`, `Panel`의 소멸자가 하나도 실행되지 않아 로그가 나오지 않고, 자식 `Panel`이 가진 위젯들도 지워지지 않습니다.
- `[main 끝]` 뒤에는 로그가 없습니다. `buttons`는 `move`로 넘겨준 뒤 비어 있고, `window`는 이미 `reset()`으로 지웠기 때문입니다.

</details>

---

[<< 이전 문서](./13-inheritance.md) / [다음 문서 >>](./15-abstract-interface.md)

[상위 문서로 돌아가기](./README.md)
