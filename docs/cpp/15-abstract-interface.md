# Chapter 15 추상 클래스와 인터페이스 설계

## 학습 목표

- 순수 가상 함수를 선언하고 추상 클래스의 객체를 만들 수 없는 이유를 설명할 수 있다.
- 공통 데이터와 순수 가상 함수를 함께 가진 추상 기반 클래스를 설계할 수 있다.
- 순수 가상 함수만 모은 인터페이스 클래스를 만들고 여러 클래스에 구현할 수 있다.
- 한 클래스가 여러 인터페이스를 구현하게 만들 수 있다.
- 함수와 클래스가 구체 클래스 대신 인터페이스에 의존하도록 바꿀 수 있다.
- 상속 대신 인터페이스를 가진 멤버를 교체하는 방식으로 동작을 바꿀 수 있다.

## 본문

### 15-1 구현할 수 없는 기반 함수

Chapter 14에서 기반 클래스의 함수에 `virtual`을 붙이면, 기반 클래스 포인터로 호출해도 실제 객체의 함수가 실행된다는 것을 확인했습니다. 그런데 가상 함수를 만들다 보면 기반 클래스 쪽 본문에 적을 내용이 없는 경우가 생깁니다.

몬스터의 공격을 생각해 봅니다. 슬라임은 몸통 박치기를 하고 고블린은 단검으로 찌릅니다. 그런데 슬라임도 고블린도 아닌 "그냥 몬스터"가 어떻게 공격하는지는 정할 수 없습니다. 그래도 `virtual` 함수에는 본문이 있어야 하므로 아무 문장이나 출력하는 본문을 넣어 둡니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp) : m_name(name), m_hp(hp), m_maxHp(hp) { }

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
    Monster(const string& name, int attack) : m_name(name), m_attack(attack) { }
    virtual ~Monster() = default;

    virtual void Attack(Player& target)
    {
        cout << "몬스터가 공격합니다" << endl;
    }

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
    }

private:
    string m_name;
    int m_attack;
};

class Slime : public Monster
{
public:
    Slime() : Monster("Slime", 5) { }

    void Attack(Player& target) override
    {
        cout << GetName() << "의 공격! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};

class Goblin : public Monster
{
public:
    Goblin() : Monster("Goblin", 8) { }
};

int main()
{
    Player hero("Arin", 120);

    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Slime>());
    field.push_back(make_unique<Goblin>());

    for (const auto& m : field)
    {
        m->Attack(hero);
    }
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Slime의 공격! Arin에게 5 피해
몬스터가 공격합니다
Arin HP 115/120
```

- `Slime`은 `Attack`을 재정의했으므로 자기 공격을 하고 `Arin`의 HP를 5 깎습니다.
- `Goblin`은 `Attack`을 재정의하는 것을 빠뜨렸습니다. 그래도 프로그램은 오류 없이 빌드되고, 고블린 차례에 기반 클래스의 본문인 `몬스터가 공격합니다`가 출력됩니다.
- 기반 클래스의 본문은 피해를 주지 않습니다. 고블린의 공격력은 8인데 `Arin`의 HP는 115로, 슬라임의 피해 5만 들어갔습니다.

`Monster::Attack`의 본문은 누구도 실행하면 안 되는 **가짜 구현**입니다. 문법을 맞추려고 넣었을 뿐 게임의 규칙에는 없는 동작입니다. 그런데 파생 클래스가 재정의를 빠뜨리면 이 가짜 구현이 조용히 실행됩니다. 컴파일러는 아무 말도 하지 않고, 실행 결과를 눈으로 살펴봐야 잘못을 찾을 수 있습니다.

값을 돌려주는 함수라면 문제가 더 잘 숨습니다. 도형의 넓이를 구하는 `Area`를 봅니다. "그냥 도형"의 넓이는 구할 수 없으므로 기반 클래스는 0을 돌려주게 해 두었습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

class Shape
{
public:
    virtual ~Shape() = default;

    virtual int Area() const
    {
        return 0;
    }
};

class Rect : public Shape
{
public:
    Rect(int width, int height) : m_width(width), m_height(height) { }

    int Area() const override
    {
        return m_width * m_height;
    }

private:
    int m_width;
    int m_height;
};

class Triangle : public Shape
{
public:
    Triangle(int base, int height) : m_base(base), m_height(height) { }

private:
    int m_base;
    int m_height;
};

int main()
{
    Rect rect(4, 3);
    Triangle tri(6, 4);
    vector<Shape*> shapes = { &rect, &tri };

    int total = 0;
    for (Shape* s : shapes)
    {
        total += s->Area();
    }
    cout << "넓이의 합: " << total << endl;
    return 0;
}
```

**실행 결과**

```text
넓이의 합: 12
```

- 사각형의 넓이는 4 × 3 = 12, 삼각형의 넓이는 6 × 4 ÷ 2 = 12이므로 합은 24가 나와야 합니다.
- `Triangle`에 `Area`가 없어서 `Shape::Area`가 실행되어 0이 더해졌습니다. 결과는 12입니다.
- 오류 메시지도, 이상한 문장도 없습니다. 숫자 하나가 틀렸을 뿐이라서 도형이 수십 개라면 찾기가 어렵습니다.

가짜 구현이 만드는 문제를 정리하면 다음과 같습니다.

| 문제 | 설명 |
|---|---|
| 의미 없는 코드 | 기반 클래스의 본문은 문법을 맞추려고 넣은 것이라 실행되면 안 됩니다. |
| 빠뜨려도 빌드됨 | 파생 클래스가 재정의를 잊어도 컴파일러가 알려 주지 않습니다. |
| 실행해야 드러남 | 잘못된 출력이나 틀린 숫자를 사람이 찾아내야 합니다. |

필요한 것은 "이 함수는 기반 클래스에 본문이 없고, 파생 클래스가 반드시 만들어야 한다"고 컴파일러에게 알리는 방법입니다.

### 15-2 순수 가상 함수

**순수 가상 함수**는 본문 없이 선언만 있는 가상 함수입니다. 가상 함수 선언 끝에 `= 0`을 붙여서 만듭니다.

```cpp
virtual void Attack(Player& target) = 0;
```

```text
virtual void Attack(Player& target) = 0 ;
   │                                 │
   │                                 └─ 순수 가상 함수라는 표시. 본문 { }를 쓰지 않음
   └─ 가상 함수
```

`= 0`은 0을 대입한다는 뜻이 아닙니다. "이 함수의 본문은 이 클래스에 없다"는 표시입니다. 순수 가상 함수는 다음 두 가지를 약속합니다.

- 기반 클래스는 함수의 이름, 매개변수, 반환형만 정합니다.
- 객체를 만들 수 있는 파생 클래스는 모두 이 함수를 재정의해서 본문을 채워야 합니다.

15-1의 `Monster::Attack`을 순수 가상 함수로 바꾸고, `Goblin`에도 `Attack`을 만들어 줍니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp) : m_name(name), m_hp(hp), m_maxHp(hp) { }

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
    Monster(const string& name, int attack) : m_name(name), m_attack(attack) { }
    virtual ~Monster() = default;

    virtual void Attack(Player& target) = 0;

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
    }

private:
    string m_name;
    int m_attack;
};

class Slime : public Monster
{
public:
    Slime() : Monster("Slime", 5) { }

    void Attack(Player& target) override
    {
        cout << GetName() << "의 공격! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};

class Goblin : public Monster
{
public:
    Goblin() : Monster("Goblin", 8) { }

    void Attack(Player& target) override
    {
        int half = GetAttack() / 2;
        for (int i = 0; i < 2; i++)
        {
            cout << GetName() << "의 연속 찌르기! " << target.GetName() << "에게 " << half << " 피해" << endl;
            target.TakeDamage(half);
        }
    }
};

int main()
{
    Player hero("Arin", 120);

    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Slime>());
    field.push_back(make_unique<Goblin>());

    for (const auto& m : field)
    {
        m->Attack(hero);
    }
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Slime의 공격! Arin에게 5 피해
Goblin의 연속 찌르기! Arin에게 4 피해
Goblin의 연속 찌르기! Arin에게 4 피해
Arin HP 107/120
```

- `Monster::Attack`에는 본문이 없습니다. `몬스터가 공격합니다`라는 가짜 문장이 프로그램에서 사라졌습니다.
- `m->Attack(hero);`는 Chapter 14의 가상 함수와 똑같이 동작합니다. 포인터가 가리키는 실제 객체가 `Slime`이면 `Slime::Attack`이, `Goblin`이면 `Goblin::Attack`이 실행됩니다.
- 슬라임 5, 고블린 4 + 4로 모두 13의 피해가 들어가 `Arin`의 HP가 107이 되었습니다.

파생 클래스에서 순수 가상 함수의 본문을 만드는 것을 "순수 가상 함수를 **구현한다**"고 말합니다. 문법은 Chapter 14의 오버라이딩과 같고, `override`도 똑같이 붙입니다.

일반 가상 함수와 순수 가상 함수의 차이는 다음과 같습니다.

| 구분 | 일반 가상 함수 | 순수 가상 함수 |
|---|---|---|
| 선언 | `virtual void Attack(Player& target);` | `virtual void Attack(Player& target) = 0;` |
| 기반 클래스의 본문 | 있음 | 없음 |
| 파생 클래스의 재정의 | 해도 되고 안 해도 됨 | 객체를 만들려면 반드시 해야 함 |
| 재정의하지 않으면 | 기반 클래스의 본문이 실행됨 | 그 파생 클래스의 객체를 만들 수 없음 |
| 쓰는 경우 | 기본 동작이 있고 일부만 바꿀 때 | 기본 동작을 정할 수 없을 때 |

### 15-3 추상 클래스

순수 가상 함수가 하나라도 있는 클래스를 **추상 클래스**라고 합니다. 15-2의 `Monster`는 순수 가상 함수 `Attack`이 있으므로 추상 클래스입니다. 반대로 순수 가상 함수가 하나도 남아 있지 않아서 객체를 만들 수 있는 클래스를 **구체 클래스**라고 합니다. `Slime`과 `Goblin`이 구체 클래스입니다.

추상 클래스는 객체를 만들 수 없습니다. 15-2 프로그램의 `main`을 다음처럼 바꿔 빌드해 봅니다.

```cpp
int main()
{
    Monster m("?", 1);
    return 0;
}
```

**빌드 결과**

```text
error C2259: 'Monster': 추상 클래스를 인스턴스화할 수 없습니다.
note: 다음 멤버가 원인입니다.
note: 'void Monster::Attack(Player &)': abstract입니다.
```

![오류 목록 창에 'Monster' 추상 클래스 오류 C2259가 표시된 화면](./img/15-abstract-01-c2259.png)

- 오류 메시지의 **인스턴스화**는 클래스로 객체를 만드는 일을 뜻합니다. C2259는 "추상 클래스로는 객체를 만들 수 없다"는 오류입니다.
- 아래 두 줄은 원인이 된 함수를 알려 줍니다. `Monster::Attack`이 `abstract`, 곧 본문이 없는 순수 가상 함수라서 `Monster`가 추상 클래스가 되었다는 뜻입니다.

객체를 만들 수 없는 이유는 간단합니다. `Monster` 객체가 있다면 `m.Attack(hero);`를 호출할 수 있어야 하는데, 실행할 본문이 없습니다. 그래서 컴파일러는 그런 객체가 생기는 것 자체를 막습니다. "그냥 몬스터"는 게임에 등장하지 않는다는 설계가 문법으로 지켜지는 셈입니다.

객체를 만들 수 없을 뿐, 추상 클래스의 포인터와 참조는 얼마든지 쓸 수 있습니다. 포인터와 참조는 새 객체를 만드는 것이 아니라 이미 있는 구체 클래스의 객체를 가리키기 때문입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp) : m_name(name), m_hp(hp), m_maxHp(hp) { }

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
    Monster(const string& name, int attack) : m_name(name), m_attack(attack) { }
    virtual ~Monster() = default;

    virtual void Attack(Player& target) = 0;

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
    }

private:
    string m_name;
    int m_attack;
};

class Slime : public Monster
{
public:
    Slime() : Monster("Slime", 5) { }

    void Attack(Player& target) override
    {
        cout << GetName() << "의 공격! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};

void Announce(const Monster& m)
{
    cout << m.GetName() << " 등장! 공격력 " << m.GetAttack() << endl;
}

int main()
{
    Player hero("Arin", 120);
    Slime slime;

    Monster* p = &slime;
    Monster& r = slime;

    Announce(slime);
    p->Attack(hero);
    r.Attack(hero);
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Slime 등장! 공격력 5
Slime의 공격! Arin에게 5 피해
Slime의 공격! Arin에게 5 피해
Arin HP 110/120
```

- `Monster* p = &slime;`과 `Monster& r = slime;`은 Chapter 13의 업캐스팅입니다. `Monster`가 추상 클래스여도 그대로 쓸 수 있습니다.
- `Announce`의 매개변수는 `const Monster&`입니다. 추상 클래스의 참조를 매개변수로 받으면 어떤 몬스터든 넘길 수 있습니다.
- 추상 클래스에도 생성자, 멤버 변수, 일반 멤버 함수가 있습니다. `Slime() : Monster("Slime", 5)`처럼 파생 클래스의 생성자가 기반 클래스의 생성자를 호출하고, `GetName`과 `GetAttack`은 모든 몬스터가 물려받아 씁니다.

추상 클래스로 할 수 있는 일과 없는 일을 정리합니다.

| 코드 | 가능 여부 | 이유 |
|---|---|---|
| `Monster m("?", 1);` | 불가 (C2259) | 추상 클래스의 객체 |
| `new Monster("?", 1)` | 불가 (C2259) | 추상 클래스의 객체 |
| `make_unique<Monster>("?", 1)` | 불가 (C2259) | 추상 클래스의 객체 |
| `Monster* p = &slime;` | 가능 | 이미 있는 `Slime` 객체를 가리킴 |
| `Monster& r = slime;` | 가능 | 이미 있는 `Slime` 객체의 다른 이름 |
| `void Announce(const Monster& m)` | 가능 | 참조 매개변수 |
| `vector<unique_ptr<Monster>>` | 가능 | 포인터를 담는 컨테이너 |
| `void Show(Monster m)` | 불가 (C2259) | 값으로 받으면 `Monster` 객체를 새로 만들어야 함 |

마지막 줄은 Chapter 13의 객체 잘림과 이어집니다. 기반 클래스를 값으로 받으면 기반 부분만 복사된 객체가 생기는데, 추상 클래스는 그런 객체를 만들 수 없으므로 컴파일 단계에서 막힙니다. 추상 클래스를 쓰면 객체 잘림 실수도 함께 줄어듭니다.

### 15-4 구현을 빠뜨린 파생 클래스

순수 가상 함수를 물려받은 파생 클래스가 그 함수를 구현하지 않으면, 순수 가상 함수가 그대로 남아 있으므로 파생 클래스도 추상 클래스가 됩니다. 15-1에서 `Attack`을 빠뜨렸던 `Goblin`을 15-2의 `Monster`에 그대로 붙여 봅니다.

```cpp
class Goblin : public Monster
{
public:
    Goblin() : Monster("Goblin", 8) { }
};

int main()
{
    vector<unique_ptr<Monster>> field;
    field.push_back(make_unique<Slime>());
    field.push_back(make_unique<Goblin>());
    return 0;
}
```

**빌드 결과**

```text
error C2259: 'Goblin': 추상 클래스를 인스턴스화할 수 없습니다.
note: 다음 멤버가 원인입니다.
note: 'void Monster::Attack(Player &)': abstract입니다.
```

![오류 목록 창에 'Goblin' 추상 클래스 오류 C2259가 memory 파일 위치로 표시된 화면](./img/15-abstract-02-goblin.png)

- `Goblin`을 추상 클래스라고 부르고 있습니다. `Attack`을 구현하지 않아서 `Monster::Attack`이 순수 가상 함수인 채로 남았기 때문입니다.
- 세 번째 줄이 빠뜨린 함수를 정확히 알려 줍니다. `void Monster::Attack(Player &)`를 `Goblin`에 구현하면 오류가 사라집니다.
- 객체를 `make_unique<Goblin>()`으로 만들었기 때문에 오류 위치는 표준 라이브러리의 `memory` 파일 안으로 표시됩니다. 오류 목록에서 함께 나오는 `'Goblin' 선언을 참조하십시오.` 줄을 더블클릭하면 고쳐야 할 클래스로 이동합니다.

15-1에서는 같은 실수를 해도 빌드가 되었고 실행 결과를 보고서야 알 수 있었습니다. 이제는 실행하기 전에 컴파일러가 잡아 줍니다.

| | 가짜 구현을 둔 가상 함수 | 순수 가상 함수 |
|---|---|---|
| 재정의를 빠뜨리면 | 빌드 성공, 가짜 구현이 실행됨 | 빌드 실패 (C2259) |
| 잘못을 알게 되는 때 | 실행 결과를 확인할 때 | 빌드할 때 |
| 알려 주는 내용 | 없음 | 빠뜨린 함수의 이름과 매개변수 |

매개변수를 다르게 적은 경우에도 같은 오류가 납니다. 다음 `Goblin`은 `Player&`가 아니라 `Player`를 받는 `Attack`을 만들었습니다.

```cpp
class Goblin : public Monster
{
public:
    Goblin() : Monster("Goblin", 8) { }

    void Attack(Player target)
    {
        cout << GetName() << "의 공격! " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};
```

이 함수는 `Monster::Attack(Player&)`와 매개변수가 다르므로 재정의가 아니라 새 함수입니다. 순수 가상 함수는 여전히 구현되지 않았으므로 `Goblin goblin;`에서 위와 똑같은 C2259가 납니다. `override`를 붙여 두었다면 그 줄에서 먼저 다음 오류가 나서 원인을 더 빨리 찾을 수 있습니다.

```text
error C3668: 'Goblin::Attack': 재정의 지정자 'override'가 있는 메서드가 기본 클래스 메서드를 재정의하지 않았습니다.
```

순수 가상 함수를 구현할 때도 `override`를 항상 붙입니다.

**일부러 추상 클래스로 남겨 두기**

파생 클래스가 순수 가상 함수를 구현하지 않는 것이 실수가 아닐 때도 있습니다. 여러 단계로 상속할 때 중간 클래스는 공통 부분만 더하고, 구현은 그 아래 클래스에 맡길 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Shape
{
public:
    virtual ~Shape() = default;
    virtual int Area() const = 0;
    virtual string Name() const = 0;
};

class Polygon : public Shape
{
public:
    Polygon(int sides) : m_sides(sides) { }

    int GetSides() const
    {
        return m_sides;
    }

private:
    int m_sides;
};

class Square : public Polygon
{
public:
    Square(int side) : Polygon(4), m_side(side) { }

    int Area() const override
    {
        return m_side * m_side;
    }

    string Name() const override
    {
        return "Square";
    }

private:
    int m_side;
};

int main()
{
    Square sq(5);
    const Polygon& poly = sq;

    cout << poly.Name() << ": 변 " << poly.GetSides() << "개, 넓이 " << poly.Area() << endl;
    return 0;
}
```

**실행 결과**

```text
Square: 변 4개, 넓이 25
```

- `Shape`에는 순수 가상 함수가 두 개 있습니다. `Polygon`은 변의 개수라는 공통 데이터만 더하고 둘 다 구현하지 않았으므로 `Polygon`도 추상 클래스입니다. `Polygon p(3);`은 C2259입니다.
- `Square`가 `Area`와 `Name`을 모두 구현했으므로 `Square`는 구체 클래스입니다. 순수 가상 함수가 하나라도 남으면 추상 클래스이므로, 둘 중 하나만 구현해서는 객체를 만들 수 없습니다.

### 15-5 공통 부분과 달라지는 부분

추상 클래스는 순수 가상 함수만 담는 클래스가 아닙니다. 모든 파생 클래스에 똑같은 데이터와 함수는 기반 클래스에 두고, 파생 클래스마다 달라지는 부분만 순수 가상 함수로 남기는 것이 추상 클래스를 쓰는 대표적인 방법입니다.

턴제 전투에서 캐릭터의 한 턴을 생각해 봅니다.

```text
한 턴의 흐름
① 턴 수를 1 늘린다          ← 모든 캐릭터가 같음
② 누구의 차례인지 알린다     ← 모든 캐릭터가 같음
③ 행동을 한다               ← 직업마다 다름
④ 상태를 출력한다           ← 모든 캐릭터가 같음
```

①, ②, ④는 직업과 상관없이 같고 ③만 다릅니다. 그러면 전체 흐름은 기반 클래스의 일반 멤버 함수 `TakeTurn`에 한 번만 적고, ③만 순수 가상 함수 `ChooseAction`으로 비워 둘 수 있습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp) : m_name(name), m_hp(hp), m_maxHp(hp), m_turn(0) { }
    virtual ~Character() = default;

    void TakeTurn()
    {
        m_turn++;
        cout << "[" << m_turn << "턴] " << m_name << "의 차례" << endl;
        ChooseAction();
        PrintStatus();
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

protected:
    virtual void ChooseAction() = 0;

    int GetTurn() const
    {
        return m_turn;
    }

    void Heal(int amount)
    {
        m_hp += amount;
        if (m_hp > m_maxHp)
        {
            m_hp = m_maxHp;
        }
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_turn;
};

class Warrior : public Character
{
public:
    Warrior(const string& name) : Character(name, 150) { }

protected:
    void ChooseAction() override
    {
        if (GetTurn() % 3 == 0)
        {
            cout << "  힘을 모아 강타를 날립니다" << endl;
        }
        else
        {
            cout << "  검으로 벱니다" << endl;
        }
    }
};

class Priest : public Character
{
public:
    Priest(const string& name) : Character(name, 80) { }

protected:
    void ChooseAction() override
    {
        cout << "  자신을 15 회복합니다" << endl;
        Heal(15);
    }
};

int main()
{
    Warrior arin("Arin");
    Priest bora("Bora");
    bora.TakeDamage(40);

    vector<Character*> party = { &arin, &bora };

    for (int round = 1; round <= 3; round++)
    {
        for (Character* c : party)
        {
            c->TakeTurn();
        }
    }
    return 0;
}
```

**실행 결과**

```text
[1턴] Arin의 차례
  검으로 벱니다
Arin HP 150/150
[1턴] Bora의 차례
  자신을 15 회복합니다
Bora HP 55/80
[2턴] Arin의 차례
  검으로 벱니다
Arin HP 150/150
[2턴] Bora의 차례
  자신을 15 회복합니다
Bora HP 70/80
[3턴] Arin의 차례
  힘을 모아 강타를 날립니다
Arin HP 150/150
[3턴] Bora의 차례
  자신을 15 회복합니다
Bora HP 80/80
```

- `TakeTurn`은 `virtual`이 아닌 일반 멤버 함수입니다. 턴 수 증가, 차례 알림, 상태 출력이라는 흐름은 `Character`에 한 번만 적혀 있고 파생 클래스가 바꿀 수 없습니다.
- `TakeTurn` 안의 `ChooseAction();`은 순수 가상 함수 호출입니다. 실제 객체가 `Warrior`면 `Warrior::ChooseAction`이, `Priest`면 `Priest::ChooseAction`이 실행됩니다. 기반 클래스의 함수가 자기 클래스에는 본문도 없는 함수를 호출하고 있는 것입니다.
- `Warrior`는 3턴째에만 강타를 쓰고, `Priest`는 매 턴 회복합니다. 턴 수는 `Character`가 세고, 파생 클래스는 `GetTurn()`으로 읽기만 합니다.
- `Bora`의 HP가 40 → 55 → 70 → 80으로 늘다가 최대 HP에서 멈춥니다. 최대 HP를 넘지 않게 하는 검사는 `Character::Heal` 한 곳에만 있습니다.

`ChooseAction`은 `protected`에 두었습니다. 바깥에서는 `TakeTurn`만 호출할 수 있으므로 턴 수를 세지 않고 행동만 실행하는 실수를 할 수 없습니다. 파생 클래스에서 재정의할 때도 같은 `protected` 자리에 둡니다.

```text
           Character (추상 클래스)
           ┌─────────────────────────────────────┐
           │ m_name, m_hp, m_maxHp, m_turn       │  공통 데이터
           │ TakeTurn(), PrintStatus(), Heal()   │  공통 동작 (본문 있음)
           │ ChooseAction() = 0                  │  달라지는 부분 (본문 없음)
           └─────────────────────────────────────┘
                  ▲                    ▲
        ┌─────────┴────────┐  ┌────────┴─────────┐
        │ Warrior          │  │ Priest           │
        │ ChooseAction()   │  │ ChooseAction()   │  빈 부분만 채움
        └──────────────────┘  └──────────────────┘
```

새 직업을 추가할 때 할 일은 `ChooseAction` 하나를 채우는 것뿐입니다. 한 클래스 안에서 세 종류의 멤버 함수를 역할에 따라 골라 씁니다.

| 멤버 함수의 종류 | 기반 클래스의 본문 | 파생 클래스가 할 일 | 예 |
|---|---|---|---|
| 일반 멤버 함수 | 있음 | 그대로 물려받아 씀 | `TakeTurn`, `PrintStatus` |
| 가상 함수 | 있음 (기본 동작) | 필요하면 재정의 | Chapter 14의 `TakeDamage` |
| 순수 가상 함수 | 없음 | 반드시 구현 | `ChooseAction` |

### 15-6 인터페이스

15-5의 `Character`는 데이터와 공통 동작을 물려주는 추상 클래스였습니다. 반대쪽 끝에는 물려줄 것이 하나도 없고 "이런 함수들을 호출할 수 있다"는 약속만 담은 클래스가 있습니다. 순수 가상 함수와 가상 소멸자만 있고 멤버 변수가 없는 클래스를 **인터페이스**라고 합니다.

```cpp
class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
    virtual bool IsAlive() const = 0;
};
```

`IDamageable`은 "피해를 받을 수 있는 것"이라는 약속입니다. 이 약속을 지키는 클래스는 `TakeDamage`와 `IsAlive`를 호출할 수 있다는 것만 보장하고, HP를 어떻게 저장하는지, 피해를 받으면 무슨 일이 생기는지는 전혀 정하지 않습니다.

인터페이스를 이루는 것은 세 가지입니다.

| 구성 | 내용 | 이유 |
|---|---|---|
| `public:` | 모든 함수가 `public` | 바깥에서 호출하라고 만든 약속이므로 |
| 가상 소멸자 | `virtual ~IDamageable() = default;` | 인터페이스 포인터로 객체를 `delete`해도 실제 객체의 소멸자가 실행되도록 |
| 순수 가상 함수 | `= 0`이 붙은 함수들 | 약속의 내용 |

멤버 변수와 생성자, 본문이 있는 함수는 두지 않습니다.

C++에는 인터페이스를 만드는 전용 키워드가 없습니다. 인터페이스는 문법이 아니라 추상 클래스를 쓰는 방법의 하나입니다. 그래서 보통 클래스와 구분하려고 이름 앞에 `I`를 붙입니다. `IDamageable`, `IInteractable`처럼 `I` 뒤에 "피해를 받을 수 있는", "상호작용할 수 있는"처럼 할 수 있는 일을 나타내는 이름을 적습니다.

인터페이스의 순수 가상 함수를 모두 구현한 클래스를 "인터페이스를 **구현한** 클래스"라고 합니다. 문법은 상속과 같습니다.

```cpp
#include <iostream>
using namespace std;

class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
    virtual bool IsAlive() const = 0;
};

class Barrel : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        m_hp -= amount;
        if (m_hp <= 0)
        {
            m_hp = 0;
            cout << "나무통이 부서졌습니다" << endl;
        }
        else
        {
            cout << "나무통에 금이 갔습니다. 남은 내구도 " << m_hp << endl;
        }
    }

    bool IsAlive() const override
    {
        return m_hp > 0;
    }

private:
    int m_hp = 20;
};

int main()
{
    Barrel barrel;
    IDamageable& target = barrel;

    target.TakeDamage(12);
    cout << "남아 있는가: " << boolalpha << target.IsAlive() << endl;
    target.TakeDamage(12);
    cout << "남아 있는가: " << target.IsAlive() << endl;
    return 0;
}
```

**실행 결과**

```text
나무통에 금이 갔습니다. 남은 내구도 8
남아 있는가: true
나무통이 부서졌습니다
남아 있는가: false
```

- `class Barrel : public IDamageable`은 "`Barrel`은 `IDamageable`의 약속을 지킨다"는 뜻입니다. 두 함수를 모두 `override`로 구현했으므로 `Barrel`은 구체 클래스입니다.
- 내구도 `m_hp`는 인터페이스가 아니라 `Barrel`에 있습니다. 인터페이스는 데이터를 정하지 않으므로 구현하는 클래스가 필요한 데이터를 직접 갖습니다.
- `IDamageable& target = barrel;` 뒤로는 `target`이 나무통이라는 사실을 쓰지 않습니다. 약속된 두 함수만 호출합니다.

인터페이스도 추상 클래스이므로 `IDamageable d;`는 C2259입니다. 이때 오류 메시지는 순수 가상 함수 두 개를 모두 원인으로 알려 줍니다.

```text
error C2259: 'IDamageable': 추상 클래스를 인스턴스화할 수 없습니다.
note: 다음 멤버가 원인입니다.
note: 'void IDamageable::TakeDamage(int)': abstract입니다.
note: 'bool IDamageable::IsAlive(void) const': abstract입니다.
```

### 15-7 인터페이스 구현하기

인터페이스가 쓸모 있는 이유는 서로 아무 관계가 없는 클래스들이 같은 인터페이스를 구현할 수 있기 때문입니다.

던전에서 폭발이 일어나면 주변의 몬스터도, 나무통도, 벽도 피해를 받습니다. 그런데 몬스터와 나무통과 벽은 공통 기반 클래스로 묶기 어렵습니다. 나무통은 캐릭터가 아니고, 벽에는 이름도 공격력도 없습니다. 셋의 공통점은 "피해를 받을 수 있다"는 것 하나뿐입니다. 이 공통점이 바로 `IDamageable`입니다.

```text
                 IDamageable (인터페이스)
                 TakeDamage(int) = 0
                 IsAlive() const = 0
                        ▲
        ┌───────────────┼───────────────┐
     Monster          Barrel           Wall
   이름, HP          부서졌는지        내구도
```

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
    virtual bool IsAlive() const = 0;
};

class Monster : public IDamageable
{
public:
    Monster(const string& name, int hp) : m_name(name), m_hp(hp), m_maxHp(hp) { }

    void TakeDamage(int amount) override
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

    bool IsAlive() const override
    {
        return m_hp > 0;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
};

class Barrel : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        m_broken = true;
        cout << "나무통이 부서졌습니다" << endl;
    }

    bool IsAlive() const override
    {
        return !m_broken;
    }

private:
    bool m_broken = false;
};

class Wall : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        if (amount < 20)
        {
            cout << "벽은 꿈쩍도 하지 않습니다" << endl;
            return;
        }
        m_durability -= amount;
        if (m_durability < 0)
        {
            m_durability = 0;
        }
        cout << "벽에 금이 갔습니다. 내구도 " << m_durability << "/100" << endl;
    }

    bool IsAlive() const override
    {
        return m_durability > 0;
    }

private:
    int m_durability = 100;
};

void Explode(vector<IDamageable*>& targets, int damage)
{
    cout << "폭발! 피해 " << damage << endl;
    for (IDamageable* t : targets)
    {
        if (t->IsAlive())
        {
            t->TakeDamage(damage);
        }
    }
}

int main()
{
    Monster slime("Slime", 30);
    Barrel barrel;
    Wall wall;

    vector<IDamageable*> targets = { &slime, &barrel, &wall };

    Explode(targets, 15);
    Explode(targets, 30);

    int alive = 0;
    for (IDamageable* t : targets)
    {
        if (t->IsAlive())
        {
            alive++;
        }
    }
    cout << "남은 대상: " << alive << endl;
    return 0;
}
```

**실행 결과**

```text
폭발! 피해 15
Slime HP 15/30
나무통이 부서졌습니다
벽은 꿈쩍도 하지 않습니다
폭발! 피해 30
Slime HP 0/30
벽에 금이 갔습니다. 내구도 70/100
남은 대상: 1
```

- `Monster`, `Barrel`, `Wall`은 서로 상속 관계가 없고 가진 데이터도 다릅니다. 그래도 셋 다 `IDamageable`을 구현했으므로 `vector<IDamageable*>` 하나에 담깁니다. `&slime`이 `IDamageable*`로 바뀌는 것은 Chapter 13의 업캐스팅과 같습니다.
- 같은 `TakeDamage(15)`에 세 객체가 다르게 반응합니다. 슬라임은 HP가 줄고, 나무통은 피해량과 상관없이 부서지고, 벽은 20 미만의 피해를 무시합니다. "피해를 받으면 무슨 일이 생기는가"는 각 클래스가 정합니다.
- 두 번째 폭발에서 나무통의 줄이 없습니다. `Explode`가 `IsAlive()`로 먼저 확인하고, 이미 부서진 대상은 건너뛰기 때문입니다.
- `Explode`는 `Monster`, `Barrel`, `Wall`이라는 이름을 한 번도 쓰지 않습니다.

### 15-8 인터페이스를 매개변수로

`Explode`의 매개변수는 `vector<IDamageable*>&`입니다. 이 함수가 대상에 대해 아는 것은 `TakeDamage`와 `IsAlive`를 호출할 수 있다는 약속뿐입니다. 이것을 "`Explode`는 `IDamageable`에만 **의존한다**"고 말합니다. 어떤 코드가 다른 클래스의 이름을 쓰고 있어서 그 클래스가 바뀌거나 없어지면 함께 고쳐야 할 때, 그 코드는 그 클래스에 의존하는 것입니다.

인터페이스가 없다면 대상의 종류마다 함수를 따로 만들어야 합니다.

```cpp
void Explode(vector<Monster*>& targets, int damage);
void Explode(vector<Barrel*>& targets, int damage);
void Explode(vector<Wall*>& targets, int damage);
```

세 함수의 본문은 거의 같고, 한 번의 폭발에 세 번 호출해야 하며, 피해를 받는 새 종류가 생길 때마다 네 번째, 다섯 번째 함수가 늘어납니다.

인터페이스를 매개변수로 받으면 새 종류가 생겨도 함수를 고치지 않습니다. 세 번 맞으면 깨지는 수정 `Crystal`을 추가해 봅니다. 대상 하나를 받는 함수 `Hit`도 함께 만듭니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
    virtual bool IsAlive() const = 0;
};

class Barrel : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        m_broken = true;
        cout << "나무통이 부서졌습니다" << endl;
    }

    bool IsAlive() const override
    {
        return !m_broken;
    }

private:
    bool m_broken = false;
};

class Crystal : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        m_cracks++;
        if (m_cracks >= 3)
        {
            cout << "수정이 산산조각 났습니다" << endl;
        }
        else
        {
            cout << "수정에 금이 " << m_cracks << "줄 생겼습니다" << endl;
        }
    }

    bool IsAlive() const override
    {
        return m_cracks < 3;
    }

private:
    int m_cracks = 0;
};

void Explode(vector<IDamageable*>& targets, int damage)
{
    cout << "폭발! 피해 " << damage << endl;
    for (IDamageable* t : targets)
    {
        if (t->IsAlive())
        {
            t->TakeDamage(damage);
        }
    }
}

void Hit(IDamageable& target, int damage)
{
    if (!target.IsAlive())
    {
        cout << "이미 부서진 대상입니다" << endl;
        return;
    }
    target.TakeDamage(damage);
}

int main()
{
    Barrel barrel;
    Crystal crystal;
    vector<IDamageable*> targets = { &barrel, &crystal };

    Explode(targets, 10);
    Hit(crystal, 5);
    Hit(crystal, 5);
    Hit(barrel, 5);
    return 0;
}
```

**실행 결과**

```text
폭발! 피해 10
나무통이 부서졌습니다
수정에 금이 1줄 생겼습니다
수정에 금이 2줄 생겼습니다
수정이 산산조각 났습니다
이미 부서진 대상입니다
```

- `Explode`는 15-7과 한 글자도 다르지 않습니다. `Crystal`은 `Explode`가 만들어진 뒤에 추가된 클래스인데도 폭발의 피해를 받습니다.
- `Crystal`을 추가하려고 한 일은 두 가지입니다. `IDamageable`을 구현하는 클래스 하나를 새로 쓰고, `main`에서 객체를 만들어 목록에 넣었습니다. 이미 있던 `Barrel`과 `Explode`는 고치지 않았습니다.
- `Hit(IDamageable& target, int damage)`처럼 인터페이스의 참조를 받으면 `Hit(crystal, 5);`, `Hit(barrel, 5);`처럼 객체를 그대로 넘길 수 있습니다.

의존하는 방향을 화살표로 그리면 다음과 같습니다. 화살표는 "이름을 알고 있다"는 뜻입니다.

```text
   Explode, Hit ───────▶ IDamageable ◀─────── Monster
                              ▲      ◀─────── Barrel
                              │      ◀─────── Wall
                              └────────────── Crystal
```

호출하는 쪽과 구현하는 쪽이 모두 인터페이스만 바라봅니다. 두 쪽이 서로를 모르므로 한쪽에 클래스가 늘어나도 반대쪽은 그대로입니다.

| | 클래스마다 오버로딩 | 인터페이스 매개변수 |
|---|---|---|
| 함수의 수 | 대상 종류만큼 | 1개 |
| 새 종류를 추가할 때 | 함수를 하나 더 작성 | 함수는 그대로, 새 클래스가 인터페이스를 구현 |
| 여러 종류를 한 목록에 | 담을 수 없음 | `vector<IDamageable*>`에 담음 |
| 함수가 아는 것 | 구체 클래스 전부 | 인터페이스 하나 |

### 15-9 여러 인터페이스 구현하기

한 객체가 할 수 있는 일은 하나가 아닐 수 있습니다. 보물 상자는 열 수 있고, 무기로 쳐서 부술 수도 있습니다. 한 클래스는 인터페이스를 여러 개 구현할 수 있습니다. 클래스 이름 뒤에 쉼표로 이어서 적습니다.

```cpp
class Chest : public IInteractable, public IDamageable
{
    // IInteractable과 IDamageable의 순수 가상 함수를 모두 구현
};
```

이름마다 `public`을 따로 붙입니다. 이렇게 기반 클래스를 둘 이상 두는 것을 **다중 상속**이라고 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Player
{
public:
    Player(const string& name) : m_name(name), m_gold(0) { }

    void AddGold(int amount)
    {
        m_gold += amount;
    }

    void PrintGold() const
    {
        cout << m_name << "의 골드: " << m_gold << endl;
    }

private:
    string m_name;
    int m_gold;
};

class IInteractable
{
public:
    virtual ~IInteractable() = default;
    virtual void Interact(Player& player) = 0;
};

class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
    virtual bool IsAlive() const = 0;
};

class Chest : public IInteractable, public IDamageable
{
public:
    void Interact(Player& player) override
    {
        if (!IsAlive())
        {
            cout << "부서진 상자에는 아무것도 없습니다" << endl;
            return;
        }
        if (m_opened)
        {
            cout << "상자는 이미 비어 있습니다" << endl;
            return;
        }
        m_opened = true;
        cout << "상자를 열었습니다. 50 골드 획득" << endl;
        player.AddGold(50);
    }

    void TakeDamage(int amount) override
    {
        m_hp -= amount;
        if (m_hp <= 0)
        {
            m_hp = 0;
            cout << "상자가 부서졌습니다" << endl;
        }
        else
        {
            cout << "상자 내구도 " << m_hp << endl;
        }
    }

    bool IsAlive() const override
    {
        return m_hp > 0;
    }

private:
    bool m_opened = false;
    int m_hp = 30;
};

void Use(IInteractable& target, Player& player)
{
    target.Interact(player);
}

void Hit(IDamageable& target, int damage)
{
    target.TakeDamage(damage);
}

int main()
{
    Player hero("Arin");
    Chest chest;

    IInteractable* i = &chest;
    IDamageable* d = &chest;

    i->Interact(hero);
    i->Interact(hero);
    d->TakeDamage(20);

    Hit(chest, 20);
    Use(chest, hero);
    hero.PrintGold();
    return 0;
}
```

**실행 결과**

```text
상자를 열었습니다. 50 골드 획득
상자는 이미 비어 있습니다
상자 내구도 10
상자가 부서졌습니다
부서진 상자에는 아무것도 없습니다
Arin의 골드: 50
```

- `chest`는 객체 하나인데 `IInteractable*`로도, `IDamageable*`로도 가리킬 수 있습니다. 두 포인터는 같은 상자를 서로 다른 약속으로 바라봅니다.
- `i`로는 `Interact`만, `d`로는 `TakeDamage`와 `IsAlive`만 호출할 수 있습니다. `i->TakeDamage(20);`은 `IInteractable`에 그런 함수가 없으므로 컴파일 오류입니다.
- `Use`는 상호작용할 수 있는 것을, `Hit`은 피해를 받을 수 있는 것을 받습니다. `chest`는 두 약속을 모두 지키므로 두 함수에 다 넘길 수 있습니다.
- 두 인터페이스로 들어온 호출이 같은 객체의 상태를 바꿉니다. `d`와 `Hit`으로 상자를 부순 뒤에는 `Use`로 열려고 해도 부서진 상자라는 답이 나옵니다.

```text
      IInteractable             IDamageable
      Interact(Player&)         TakeDamage(int), IsAlive()
            ▲                        ▲
            └───────────┬────────────┘
                      Chest
               m_opened, m_hp
```

멤버 변수가 있는 클래스를 여러 개 상속하면 같은 이름의 멤버가 두 기반 클래스에서 겹쳐 어느 쪽을 가리키는지 모호해지는 문제가 생기므로, 이 과정에서는 쓰지 않습니다. 멤버 변수가 있는 기반 클래스는 하나만 두고, 나머지는 인터페이스만 더합니다. 인터페이스에는 데이터도 본문도 없어서 겹칠 것이 없습니다.

### 15-10 기능이 있는지 물어보기

방 안에는 피해를 받는 것과 받지 않는 것이 섞여 있습니다. 모든 오브젝트를 공통 기반 클래스 `GameObject`의 포인터로 한 컨테이너에 담아 두었다면, 폭발이 일어났을 때 "이 오브젝트는 피해를 받을 수 있는가"를 하나씩 물어봐야 합니다.

Chapter 14의 `dynamic_cast`가 이 질문을 합니다. `dynamic_cast<IDamageable*>(포인터)`는 포인터가 가리키는 실제 객체가 `IDamageable`을 구현했으면 그 인터페이스의 포인터를, 아니면 `nullptr`을 돌려줍니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
    virtual bool IsAlive() const = 0;
};

class GameObject
{
public:
    GameObject(const string& name) : m_name(name) { }
    virtual ~GameObject() = default;

    const string& GetName() const
    {
        return m_name;
    }

private:
    string m_name;
};

class Sign : public GameObject
{
public:
    Sign() : GameObject("Sign") { }
};

class Fountain : public GameObject
{
public:
    Fountain() : GameObject("Fountain") { }
};

class Barrel : public GameObject, public IDamageable
{
public:
    Barrel() : GameObject("Barrel") { }

    void TakeDamage(int amount) override
    {
        m_broken = true;
        cout << GetName() << ": 부서졌습니다" << endl;
    }

    bool IsAlive() const override
    {
        return !m_broken;
    }

private:
    bool m_broken = false;
};

class Slime : public GameObject, public IDamageable
{
public:
    Slime() : GameObject("Slime") { }

    void TakeDamage(int amount) override
    {
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
        cout << GetName() << ": HP " << m_hp << "/30" << endl;
    }

    bool IsAlive() const override
    {
        return m_hp > 0;
    }

private:
    int m_hp = 30;
};

void Explode(vector<unique_ptr<GameObject>>& room, int damage)
{
    cout << "폭발! 피해 " << damage << endl;
    for (const auto& obj : room)
    {
        if (auto* d = dynamic_cast<IDamageable*>(obj.get()))
        {
            d->TakeDamage(damage);
        }
        else
        {
            cout << obj->GetName() << ": 피해를 받지 않습니다" << endl;
        }
    }
}

int main()
{
    vector<unique_ptr<GameObject>> room;
    room.push_back(make_unique<Sign>());
    room.push_back(make_unique<Barrel>());
    room.push_back(make_unique<Slime>());
    room.push_back(make_unique<Fountain>());

    Explode(room, 20);
    return 0;
}
```

**실행 결과**

```text
폭발! 피해 20
Sign: 피해를 받지 않습니다
Barrel: 부서졌습니다
Slime: HP 10/30
Fountain: 피해를 받지 않습니다
```

- `Barrel`과 `Slime`은 기반 클래스 `GameObject` 하나를 상속하고 인터페이스 `IDamageable`을 구현합니다. `Sign`과 `Fountain`은 `GameObject`만 상속합니다.
- `obj.get()`은 `unique_ptr`이 들고 있는 `GameObject*`를 꺼냅니다. `GameObject`와 `IDamageable`은 서로 상속 관계가 없지만, `dynamic_cast`는 포인터의 타입이 아니라 실행 중에 실제 객체를 확인합니다. 실제 객체가 `Barrel`이면 `Barrel`은 `IDamageable`이기도 하므로 변환에 성공합니다.
- `if (auto* d = dynamic_cast<IDamageable*>(obj.get()))`는 Chapter 14의 "선언과 검사를 한 줄에"입니다. 변환에 실패하면 `d`가 `nullptr`이라 `else` 쪽이 실행됩니다.
- `dynamic_cast`는 기반 클래스에 가상 함수가 하나 이상 있어야 쓸 수 있습니다. `GameObject`는 가상 소멸자가 있으므로 조건을 만족합니다.

Chapter 14에서는 `dynamic_cast`를 줄줄이 이어 쓰는 코드를 피하라고 했습니다. 두 쓰임을 비교해 봅니다.

| | 종류를 묻는 사슬 | 기능을 묻는 한 번의 질문 |
|---|---|---|
| 코드 | `dynamic_cast<Slime*>`, `dynamic_cast<Barrel*>`, `dynamic_cast<Wall*>` ... | `dynamic_cast<IDamageable*>` |
| 묻는 내용 | "너는 정확히 어떤 클래스인가" | "너는 이 일을 할 수 있는가" |
| 새 클래스를 추가하면 | 사슬에 한 줄씩 추가 | 고칠 것 없음 |

인터페이스로 기능을 묻는 `dynamic_cast`는 구체 클래스 이름이 코드에 나오지 않습니다. 피해를 받는 새 오브젝트가 생겨도 `Explode`는 그대로이므로 이 쓰임은 문제가 되지 않습니다.

### 15-11 추상 클래스와 인터페이스 고르기

지금까지 추상 클래스를 두 가지 방법으로 썼습니다. 데이터와 공통 동작을 물려주는 **추상 기반 클래스**와, 할 수 있는 일만 약속하는 **인터페이스**입니다. 둘 다 순수 가상 함수가 있고 객체를 만들 수 없다는 점은 같지만 쓰는 목적이 다릅니다.

| 구분 | 추상 기반 클래스 | 인터페이스 |
|---|---|---|
| 담는 것 | 멤버 변수, 공통 함수, 순수 가상 함수 | 순수 가상 함수와 가상 소멸자 |
| 관계 | is-a: "A는 B의 한 종류이다" | can-do: "A는 B를 할 수 있다" |
| 물려주는 것 | 데이터와 구현 | 없음. 약속만 정함 |
| 한 클래스가 가질 수 있는 수 | 1개 | 여러 개 |
| 이름 | 명사: `Character`, `Monster`, `Item` | `I` + 할 수 있는 일: `IDamageable`, `IUsable` |
| 예 | `Slime`은 `Monster`의 한 종류이다 | `Barrel`은 피해를 받을 수 있다 |

고를 때는 다음 순서로 묻습니다.

1. 여러 클래스가 **같은 데이터와 같은 코드**를 가지는가? 그렇다면 그 부분을 추상 기반 클래스로 모읍니다. Chapter 13의 is-a 질문 "A는 B의 한 종류인가?"에 "예"라고 답할 수 있어야 합니다.
2. 종류가 전혀 다른 클래스들이 **같은 일을 할 수 있다는 점만** 같은가? 그렇다면 그 일을 인터페이스로 만듭니다.
3. 둘 다 해당하면 둘 다 씁니다. 한 클래스는 기반 클래스 하나를 상속하면서 인터페이스 여러 개를 구현할 수 있습니다.

아이템으로 확인해 봅니다. 모든 아이템에는 이름과 가격이 있으므로 추상 기반 클래스 `Item`에 둡니다. 그런데 아이템마다 할 수 있는 일은 다릅니다. 포션은 사용할 수 있고, 검은 장착할 수 있고, 보석은 둘 다 할 수 없습니다. 이 차이는 인터페이스 `IUsable`, `IEquippable`로 나타냅니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp, int maxHp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(maxHp), m_attack(attack) { }

    void Heal(int amount)
    {
        m_hp += amount;
        if (m_hp > m_maxHp)
        {
            m_hp = m_maxHp;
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

class IUsable
{
public:
    virtual ~IUsable() = default;
    virtual void Use(Player& player) = 0;
};

class IEquippable
{
public:
    virtual ~IEquippable() = default;
    virtual void Equip(Player& player) = 0;
};

class Item
{
public:
    Item(const string& name, int price) : m_name(name), m_price(price) { }
    virtual ~Item() = default;

    virtual string Describe() const = 0;

    void PrintInfo() const
    {
        cout << m_name << " " << m_price << "G: " << Describe() << endl;
    }

private:
    string m_name;
    int m_price;
};

class Potion : public Item, public IUsable
{
public:
    Potion() : Item("Potion", 50) { }

    string Describe() const override
    {
        return "HP를 30 회복합니다";
    }

    void Use(Player& player) override
    {
        cout << "  포션을 마셨습니다" << endl;
        player.Heal(30);
    }
};

class Sword : public Item, public IEquippable
{
public:
    Sword() : Item("Sword", 300) { }

    string Describe() const override
    {
        return "공격력이 10 오릅니다";
    }

    void Equip(Player& player) override
    {
        cout << "  검을 장착했습니다" << endl;
        player.AddAttack(10);
    }
};

class Gem : public Item
{
public:
    Gem() : Item("Gem", 500) { }

    string Describe() const override
    {
        return "상점에 팔 수 있는 보석입니다";
    }
};

int main()
{
    Player hero("Arin", 70, 120, 15);

    vector<unique_ptr<Item>> bag;
    bag.push_back(make_unique<Potion>());
    bag.push_back(make_unique<Sword>());
    bag.push_back(make_unique<Gem>());

    for (const auto& item : bag)
    {
        item->PrintInfo();
        if (auto* usable = dynamic_cast<IUsable*>(item.get()))
        {
            usable->Use(hero);
        }
        if (auto* equippable = dynamic_cast<IEquippable*>(item.get()))
        {
            equippable->Equip(hero);
        }
    }
    hero.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Potion 50G: HP를 30 회복합니다
  포션을 마셨습니다
Sword 300G: 공격력이 10 오릅니다
  검을 장착했습니다
Gem 500G: 상점에 팔 수 있는 보석입니다
Arin HP 100/120, 공격력 25
```

- 이름과 가격, 그리고 `이름 가격: 설명` 모양으로 출력하는 `PrintInfo`는 모든 아이템이 같으므로 `Item`에 있습니다. 설명 문장만 아이템마다 달라서 순수 가상 함수 `Describe`로 남겼습니다. 15-5와 같은 구조입니다.
- `Potion`은 `Item`의 한 종류이면서 사용할 수 있고, `Sword`는 `Item`의 한 종류이면서 장착할 수 있습니다. `Gem`은 `Item`이기만 합니다.
- 가방은 `vector<unique_ptr<Item>>` 하나입니다. 사용하거나 장착할 수 있는지는 15-10의 방법으로 물어봅니다.
- 사용과 장착을 `Item`의 가상 함수로 넣었다면 `Gem`은 아무 일도 하지 않는 `Use`와 `Equip`을 가져야 합니다. 15-1의 가짜 구현이 다시 생기는 것입니다. 일부 클래스만 할 수 있는 일은 인터페이스로 빼면 가짜 구현이 필요 없습니다.

| 클래스 | 기반 클래스 | 구현한 인터페이스 | 뜻 |
|---|---|---|---|
| `Potion` | `Item` | `IUsable` | 아이템이고, 사용할 수 있다 |
| `Sword` | `Item` | `IEquippable` | 아이템이고, 장착할 수 있다 |
| `Gem` | `Item` | 없음 | 아이템이다 |

### 15-12 상속 대신 교체하기

플레이어가 검, 활, 지팡이를 쓸 수 있고 무기마다 피해량이 다르다고 합시다. 상속으로 풀면 무기마다 플레이어 클래스를 만들게 됩니다.

```cpp
class SwordPlayer : public Player
{
    // 검의 피해량으로 공격
};

class BowPlayer : public Player
{
    // 활의 피해량으로 공격
};
```

이 설계에는 고칠 수 없는 문제가 있습니다. 객체의 클래스는 만들어질 때 정해지고 그 뒤로 바뀌지 않습니다. `SwordPlayer`로 만든 `Arin`은 활을 주워도 `BowPlayer`가 될 수 없습니다. 무기를 바꾸려면 객체를 버리고 새로 만들어 이름, HP, 골드를 모두 옮겨야 합니다.

Chapter 13의 질문으로 돌아가면 답이 보입니다. "플레이어는 검의 한 종류인가?" 아닙니다. "플레이어는 무기를 가진다"가 맞습니다. is-a가 아니라 has-a이므로 상속이 아니라 **포함**으로 풀어야 합니다. 무기를 멤버로 갖되, 그 멤버의 타입을 인터페이스로 하면 실행 중에 다른 무기로 바꿔 끼울 수 있습니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <utility>
using namespace std;

class IWeapon
{
public:
    virtual ~IWeapon() = default;
    virtual int Damage() const = 0;
    virtual string Name() const = 0;
};

class Sword : public IWeapon
{
public:
    int Damage() const override
    {
        return 10;
    }

    string Name() const override
    {
        return "Sword";
    }
};

class Bow : public IWeapon
{
public:
    int Damage() const override
    {
        return 7;
    }

    string Name() const override
    {
        return "Bow";
    }
};

class Staff : public IWeapon
{
public:
    Staff(int magic) : m_magic(magic) { }

    int Damage() const override
    {
        return 4 + m_magic;
    }

    string Name() const override
    {
        return "Staff";
    }

private:
    int m_magic;
};

class Player
{
public:
    Player(const string& name, int attack) : m_name(name), m_attack(attack) { }

    void Equip(unique_ptr<IWeapon> weapon)
    {
        m_weapon = move(weapon);
        cout << m_name << ": " << m_weapon->Name() << " 장착" << endl;
    }

    void Attack(const string& targetName) const
    {
        int damage = m_attack;
        if (m_weapon)
        {
            damage += m_weapon->Damage();
        }
        cout << m_name << "의 공격! " << targetName << "에게 " << damage << " 피해" << endl;
    }

private:
    string m_name;
    int m_attack;
    unique_ptr<IWeapon> m_weapon;
};

int main()
{
    Player hero("Arin", 15);
    hero.Attack("Slime");

    hero.Equip(make_unique<Sword>());
    hero.Attack("Slime");

    hero.Equip(make_unique<Bow>());
    hero.Attack("Goblin");

    hero.Equip(make_unique<Staff>(8));
    hero.Attack("Orc");
    return 0;
}
```

**실행 결과**

```text
Arin의 공격! Slime에게 15 피해
Arin: Sword 장착
Arin의 공격! Slime에게 25 피해
Arin: Bow 장착
Arin의 공격! Goblin에게 22 피해
Arin: Staff 장착
Arin의 공격! Orc에게 27 피해
```

- `Player`의 멤버 `unique_ptr<IWeapon> m_weapon`은 "무기라는 약속을 지키는 어떤 객체"를 소유합니다. 처음에는 비어 있어서 맨손 공격력 15만 들어갑니다.
- `Equip`은 `unique_ptr<IWeapon>`을 값으로 받아 `move`로 멤버에 넘겨받습니다. Chapter 10에서 `unique_ptr`의 소유권을 넘길 때 쓴 방법 그대로입니다. `make_unique<Sword>()`가 만든 `unique_ptr<Sword>`는 `unique_ptr<IWeapon>`으로 바뀌어 전달됩니다.
- `m_weapon`에 새 무기가 들어오면 그전에 들고 있던 무기 객체는 `unique_ptr`이 자동으로 해제합니다.
- `hero`는 처음부터 끝까지 같은 객체입니다. 이름과 공격력은 그대로이고 무기만 Sword → Bow → Staff로 바뀌어 피해량이 25, 22, 27로 달라집니다.
- `Player::Attack`은 `m_weapon->Damage()`만 호출합니다. `Sword`, `Bow`, `Staff`라는 이름은 `Player` 클래스 어디에도 없습니다. 새 무기 `Axe`를 추가해도 `Player`는 고치지 않습니다.

| | 무기마다 플레이어 클래스를 상속 | 무기 인터페이스를 멤버로 포함 |
|---|---|---|
| 관계 | is-a로 잘못 표현 | has-a |
| 실행 중에 무기 바꾸기 | 불가능. 객체를 새로 만들어야 함 | `Equip` 한 번 |
| 무기를 하나 추가하면 | 플레이어 클래스가 하나 늘어남 | 무기 클래스만 하나 늘어남 |
| 직업 3종 × 무기 3종 | 클래스 9개 | 직업 3개 + 무기 3개 |

"객체가 어떻게 동작할지"를 별도의 객체로 빼서 멤버로 갖고 있다가 필요할 때 다른 객체로 갈아 끼우는 이 방식은 무기뿐 아니라 몬스터의 행동 방식, 피해 계산 규칙, 저장 방식에도 똑같이 쓸 수 있습니다.

함수 하나만 바꿔 끼우면 될 때 쓰는 람다와 `std::function`은 Chapter 19에서 다룹니다.

### 15-13 인터페이스에 의존하기

15-8에서는 함수의 매개변수를 인터페이스로 받았습니다. 클래스도 같은 방법으로 다른 클래스와의 연결을 느슨하게 만들 수 있습니다.

전투 클래스 `Battle`이 진행 상황을 기록한다고 합시다. `Battle` 안에서 `cout`으로 직접 출력하면, 기록을 파일로 남기고 싶어졌을 때 `Battle`의 코드를 열어 모든 출력 줄을 고쳐야 합니다. 화면과 파일 둘 다 지원하려면 `Battle` 안에 "어디에 쓸 것인가"를 고르는 조건문이 들어갑니다. 전투 규칙을 다루는 클래스가 기록 방법까지 책임지게 되는 것입니다.

"기록할 수 있다"는 약속을 인터페이스 `ILogger`로 만들고, `Battle`은 그 약속만 알게 합니다.

```text
바꾸기 전: Battle이 구체적인 출력 방법을 직접 안다

    Battle ───────▶ cout
       └──────────▶ ofstream

바꾼 뒤: Battle은 약속만 알고, 구체적인 방법은 main이 고른다

    Battle ───────▶ ILogger ◀─────── ConsoleLogger
                       ▲
                       └──────────── FileLogger

    main ─────────▶ Battle, ConsoleLogger, FileLogger
```

```cpp
#include <fstream>
#include <iostream>
#include <string>
using namespace std;

class ILogger
{
public:
    virtual ~ILogger() = default;
    virtual void Log(const string& message) = 0;
};

class ConsoleLogger : public ILogger
{
public:
    void Log(const string& message) override
    {
        cout << "[화면] " << message << endl;
    }
};

class FileLogger : public ILogger
{
public:
    FileLogger(const string& path) : m_file(path) { }

    void Log(const string& message) override
    {
        m_file << message << endl;
    }

private:
    ofstream m_file;
};

class Battle
{
public:
    Battle(ILogger& logger) : m_logger(logger) { }

    void Run()
    {
        int slimeHp = 30;
        int turn = 0;

        m_logger.Log("전투 시작: Arin 대 Slime");
        while (slimeHp > 0)
        {
            turn++;
            slimeHp -= 15;
            m_logger.Log(to_string(turn) + "턴: Arin의 공격! Slime에게 15 피해, 남은 HP " + to_string(slimeHp));
        }
        m_logger.Log("전투 종료: " + to_string(turn) + "턴 만에 승리");
    }

private:
    ILogger& m_logger;
};

int main()
{
    ConsoleLogger console;
    Battle first(console);
    first.Run();

    {
        FileLogger file("battle.log");
        Battle second(file);
        second.Run();
    }

    cout << "--- battle.log의 내용 ---" << endl;
    ifstream fin("battle.log");
    string line;
    while (getline(fin, line))
    {
        cout << line << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[화면] 전투 시작: Arin 대 Slime
[화면] 1턴: Arin의 공격! Slime에게 15 피해, 남은 HP 15
[화면] 2턴: Arin의 공격! Slime에게 15 피해, 남은 HP 0
[화면] 전투 종료: 2턴 만에 승리
--- battle.log의 내용 ---
전투 시작: Arin 대 Slime
1턴: Arin의 공격! Slime에게 15 피해, 남은 HP 15
2턴: Arin의 공격! Slime에게 15 피해, 남은 HP 0
전투 종료: 2턴 만에 승리
```

- `Battle`의 생성자는 `ILogger&`를 받아 참조 멤버 `m_logger`에 연결해 둡니다. 참조 멤버는 대입으로 연결할 수 없으므로 반드시 멤버 초기화 목록에서 초기화합니다.
- `Battle::Run`은 `m_logger.Log(...)`만 호출합니다. `Battle` 클래스에는 `cout`도 `ofstream`도 `ConsoleLogger`라는 이름도 없습니다.
- 어떤 로거를 쓸지는 `main`이 정합니다. `first`에는 `ConsoleLogger`를, `second`에는 `FileLogger`를 넘겼고 `Battle`의 코드는 한 줄도 바뀌지 않았습니다.
- 두 번째 전투는 화면에 아무것도 출력하지 않고 `battle.log` 파일에 같은 내용을 씁니다. 중괄호 블록이 끝나면 `file` 객체가 사라지면서 멤버 `ofstream`이 파일을 닫으므로, 그 뒤에 `ifstream`으로 열어 내용을 확인할 수 있습니다. 파일을 쓰고 읽는 방법은 Chapter 12와 같습니다.
- `Battle`은 로거를 소유하지 않고 참조만 합니다. 그래서 로거 객체는 그것을 쓰는 `Battle` 객체보다 먼저 만들어지고 나중에 사라져야 합니다. `console`과 `first`, `file`과 `second`의 선언 순서가 그렇게 되어 있습니다.

이 구조의 이점은 세 가지입니다.

- **교체**: 기록 방법을 바꿀 때 `main`의 한 줄만 바꿉니다.
- **추가**: 화면과 파일에 함께 쓰는 로거, 아무것도 기록하지 않는 로거를 추가해도 `Battle`은 그대로입니다.
- **책임 분리**: `Battle`은 전투 규칙만, 로거는 기록 방법만 책임집니다.

15-12의 `Player`와 `IWeapon`, 여기의 `Battle`과 `ILogger`는 같은 생각입니다. 클래스가 구체 클래스 대신 인터페이스에 의존하게 하고, 실제로 어떤 객체를 쓸지는 바깥에서 정해 넣어 줍니다. 차이는 소유입니다. `Player`는 무기를 `unique_ptr`로 소유하고, `Battle`은 `main`이 가진 로거를 참조로 빌려 씁니다.

### 15-14 설계 점검

클래스를 여러 개 만든 뒤에는 다음 네 가지 질문으로 설계를 점검합니다. 하나라도 "예"라면 표의 오른쪽 방법으로 고칩니다.

| 질문 | "예"일 때 생기는 일 | 고치는 방법 |
|---|---|---|
| 기반 클래스에 가짜 구현이 있는가? | 재정의를 빠뜨려도 빌드되고 틀린 결과가 나옴 | 15-2의 순수 가상 함수로 바꿈 |
| `switch`나 `dynamic_cast` 사슬로 종류를 나누는가? | 종류가 늘 때마다 그 코드를 고쳐야 함 | 15-7, 15-10처럼 가상 함수나 인터페이스로 옮김 |
| 한 클래스가 두 가지 이상의 책임을 지는가? | 한쪽을 고치다 다른 쪽이 깨짐 | 15-13처럼 책임을 다른 클래스로 빼고 인터페이스로 연결 |
| 구체 클래스 이름이 호출부에 꼭 필요한가? | 새 클래스를 쓰려면 호출부를 고쳐야 함 | 15-8, 15-12처럼 매개변수와 멤버를 인터페이스 타입으로 바꿈 |

점검 전의 코드를 하나 봅니다. 방 안의 오브젝트에 폭발 피해를 주는 프로그램입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

class GameObject
{
public:
    virtual ~GameObject() = default;
};

class Slime : public GameObject
{
public:
    void Hurt(int amount)
    {
        m_hp -= amount;
        cout << "Slime HP " << m_hp << "/30" << endl;
    }

private:
    int m_hp = 30;
};

class Barrel : public GameObject
{
public:
    void Break()
    {
        cout << "Barrel 부서짐" << endl;
    }
};

class Wall : public GameObject
{
public:
    void Crack(int amount)
    {
        m_durability -= amount;
        cout << "Wall 내구도 " << m_durability << "/100" << endl;
    }

private:
    int m_durability = 100;
};

void Explode(vector<GameObject*>& objects, int damage)
{
    for (GameObject* obj : objects)
    {
        if (auto* slime = dynamic_cast<Slime*>(obj))
        {
            slime->Hurt(damage);
        }
        else if (auto* barrel = dynamic_cast<Barrel*>(obj))
        {
            barrel->Break();
        }
        else if (auto* wall = dynamic_cast<Wall*>(obj))
        {
            wall->Crack(damage);
        }
    }
}

int main()
{
    Slime slime;
    Barrel barrel;
    Wall wall;
    vector<GameObject*> objects = { &slime, &barrel, &wall };

    Explode(objects, 25);
    return 0;
}
```

**실행 결과**

```text
Slime HP 5/30
Barrel 부서짐
Wall 내구도 75/100
```

결과는 맞지만 점검표의 두 번째와 네 번째 질문에 걸립니다.

- `Explode`가 `dynamic_cast` 사슬로 종류를 나눕니다. 피해를 받는 `Crystal`이 추가되면 `else if`를 하나 더 써야 하고, 잊으면 수정은 폭발에도 멀쩡합니다. 컴파일러는 알려 주지 않습니다.
- `Explode`가 `Slime`, `Barrel`, `Wall`이라는 구체 클래스 이름과 `Hurt`, `Break`, `Crack`이라는 제각각인 함수 이름을 모두 알아야 합니다.

세 함수는 이름만 다를 뿐 모두 "피해를 받는다"는 같은 일입니다. 이것을 `IDamageable`로 묶습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
};

class Slime : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        m_hp -= amount;
        cout << "Slime HP " << m_hp << "/30" << endl;
    }

private:
    int m_hp = 30;
};

class Barrel : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        cout << "Barrel 부서짐" << endl;
    }
};

class Wall : public IDamageable
{
public:
    void TakeDamage(int amount) override
    {
        m_durability -= amount;
        cout << "Wall 내구도 " << m_durability << "/100" << endl;
    }

private:
    int m_durability = 100;
};

void Explode(vector<IDamageable*>& targets, int damage)
{
    for (IDamageable* target : targets)
    {
        target->TakeDamage(damage);
    }
}

int main()
{
    Slime slime;
    Barrel barrel;
    Wall wall;
    vector<IDamageable*> targets = { &slime, &barrel, &wall };

    Explode(targets, 25);
    return 0;
}
```

**실행 결과**

```text
Slime HP 5/30
Barrel 부서짐
Wall 내구도 75/100
```

- 실행 결과는 고치기 전과 같습니다. 설계를 고칠 때는 이렇게 동작이 그대로인지 출력으로 확인합니다.
- `Explode`의 본문이 한 줄이 되었고 구체 클래스 이름이 사라졌습니다.
- `Crystal`을 추가할 때 `TakeDamage`를 구현하지 않으면 C2259로 빌드가 멈춥니다. 빠뜨릴 수 없게 되었습니다.

| 질문 | 고치기 전 | 고친 뒤 |
|---|---|---|
| `dynamic_cast` 사슬 | 3단, 종류가 늘 때마다 길어짐 | 없음 |
| `Explode`가 아는 이름 | `Slime`, `Barrel`, `Wall`, `Hurt`, `Break`, `Crack` | `IDamageable`, `TakeDamage` |
| 새 종류에서 빠뜨렸을 때 | 실행해야 알 수 있음 | 빌드 오류 |

### 15-15 종합: 상호작용 오브젝트

방 하나에 상자, 문, 주민, 나무통이 있고 플레이어가 명령으로 조사하고, 상호작용하고, 공격하는 프로그램을 만듭니다. 지금까지의 도구를 다음과 같이 나누어 씁니다.

| 도구 | 이 프로그램에서 | 이유 |
|---|---|---|
| 추상 기반 클래스 `GameObject` | 이름, 위치, 조사할 때의 출력 틀 | 모든 오브젝트가 같은 데이터를 가짐 |
| 순수 가상 함수 `Describe` | 오브젝트마다 다른 설명 | 기반 클래스가 정할 수 없음 |
| 인터페이스 `IInteractable` | 상자, 문, 주민 | 일부 오브젝트만 할 수 있는 일 |
| 인터페이스 `IDamageable` | 나무통 | 일부 오브젝트만 할 수 있는 일 |
| `vector<unique_ptr<GameObject>>` | 방 | 여러 종류를 한 목록으로 소유 |
| `dynamic_cast`로 기능 묻기 | 상호작용, 공격 명령 | 명령을 지원하는 오브젝트만 반응 |

명령은 숫자로 입력합니다. `1`은 방 전체 조사, `2 번호`는 그 번호의 오브젝트와 상호작용, `3 번호`는 공격, `0`은 종료입니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int attack) : m_name(name), m_attack(attack) { }

    const string& GetName() const
    {
        return m_name;
    }

    int GetAttack() const
    {
        return m_attack;
    }

    bool HasKey() const
    {
        return m_hasKey;
    }

    void GiveKey()
    {
        m_hasKey = true;
    }

private:
    string m_name;
    int m_attack;
    bool m_hasKey = false;
};

class IInteractable
{
public:
    virtual ~IInteractable() = default;
    virtual void Interact(Player& player) = 0;
};

class IDamageable
{
public:
    virtual ~IDamageable() = default;
    virtual void TakeDamage(int amount) = 0;
    virtual bool IsAlive() const = 0;
};

class GameObject
{
public:
    GameObject(const string& name, int x, int y) : m_name(name), m_x(x), m_y(y) { }
    virtual ~GameObject() = default;

    virtual void Describe() const = 0;

    void Look() const
    {
        cout << m_name << " (" << m_x << ", " << m_y << "): ";
        Describe();
    }

    const string& GetName() const
    {
        return m_name;
    }

private:
    string m_name;
    int m_x;
    int m_y;
};

class Chest : public GameObject, public IInteractable
{
public:
    Chest(int x, int y) : GameObject("Chest", x, y) { }

    void Describe() const override
    {
        cout << (m_opened ? "열려 있는 빈 상자" : "닫혀 있는 상자") << endl;
    }

    void Interact(Player& player) override
    {
        if (m_opened)
        {
            cout << "상자는 이미 비어 있습니다" << endl;
            return;
        }
        m_opened = true;
        player.GiveKey();
        cout << "상자를 열었습니다. 열쇠를 얻었습니다" << endl;
    }

private:
    bool m_opened = false;
};

class Door : public GameObject, public IInteractable
{
public:
    Door(int x, int y) : GameObject("Door", x, y) { }

    void Describe() const override
    {
        cout << (m_opened ? "열려 있는 문" : "잠겨 있는 문") << endl;
    }

    void Interact(Player& player) override
    {
        if (m_opened)
        {
            cout << "문은 이미 열려 있습니다" << endl;
        }
        else if (player.HasKey())
        {
            m_opened = true;
            cout << "열쇠로 문을 열었습니다" << endl;
        }
        else
        {
            cout << "문이 잠겨 있습니다. 열쇠가 필요합니다" << endl;
        }
    }

private:
    bool m_opened = false;
};

class Npc : public GameObject, public IInteractable
{
public:
    Npc(int x, int y) : GameObject("Elder", x, y) { }

    void Describe() const override
    {
        cout << "지팡이를 짚은 마을 노인" << endl;
    }

    void Interact(Player& player) override
    {
        if (player.HasKey())
        {
            cout << "노인: 열쇠를 찾았군. 조심해서 가게, " << player.GetName() << endl;
        }
        else
        {
            cout << "노인: 문의 열쇠는 상자 안에 있다네" << endl;
        }
    }
};

class Barrel : public GameObject, public IDamageable
{
public:
    Barrel(int x, int y) : GameObject("Barrel", x, y) { }

    void Describe() const override
    {
        if (IsAlive())
        {
            cout << "나무통, 내구도 " << m_hp << endl;
        }
        else
        {
            cout << "부서진 나무통 조각" << endl;
        }
    }

    void TakeDamage(int amount) override
    {
        m_hp -= amount;
        if (m_hp <= 0)
        {
            m_hp = 0;
            cout << "나무통이 부서졌습니다" << endl;
        }
        else
        {
            cout << "나무통의 내구도가 " << m_hp << " 남았습니다" << endl;
        }
    }

    bool IsAlive() const override
    {
        return m_hp > 0;
    }

private:
    int m_hp = 20;
};

void LookAround(const vector<unique_ptr<GameObject>>& room)
{
    for (size_t i = 0; i < room.size(); i++)
    {
        cout << "[" << i << "] ";
        room[i]->Look();
    }
}

void InteractWith(GameObject& object, Player& player)
{
    if (auto* target = dynamic_cast<IInteractable*>(&object))
    {
        target->Interact(player);
    }
    else
    {
        cout << object.GetName() << ": 상호작용할 수 없는 대상입니다" << endl;
    }
}

void AttackObject(GameObject& object, Player& player)
{
    auto* target = dynamic_cast<IDamageable*>(&object);
    if (target == nullptr)
    {
        cout << object.GetName() << ": 공격할 수 없는 대상입니다" << endl;
        return;
    }
    if (!target->IsAlive())
    {
        cout << object.GetName() << ": 이미 부서졌습니다" << endl;
        return;
    }
    cout << player.GetName() << "의 공격! " << object.GetName() << "에게 " << player.GetAttack() << " 피해" << endl;
    target->TakeDamage(player.GetAttack());
}

int main()
{
    Player hero("Arin", 15);

    vector<unique_ptr<GameObject>> room;
    room.push_back(make_unique<Chest>(2, 1));
    room.push_back(make_unique<Door>(5, 0));
    room.push_back(make_unique<Npc>(1, 3));
    room.push_back(make_unique<Barrel>(4, 2));

    cout << "명령: 1 = 조사, 2 번호 = 상호작용, 3 번호 = 공격, 0 = 종료" << endl;
    cout << "명령> ";

    int command = 0;
    while (cin >> command && command != 0)
    {
        if (command == 1)
        {
            LookAround(room);
        }
        else if (command == 2 || command == 3)
        {
            int index = 0;
            cin >> index;
            if (index < 0 || index >= static_cast<int>(room.size()))
            {
                cout << "그런 번호의 오브젝트는 없습니다" << endl;
            }
            else if (command == 2)
            {
                InteractWith(*room[index], hero);
            }
            else
            {
                AttackObject(*room[index], hero);
            }
        }
        else
        {
            cout << "알 수 없는 명령입니다" << endl;
        }
        cout << "명령> ";
    }
    cout << "탐험을 마칩니다" << endl;
    return 0;
}
```

`1`, `2 1`, `2 2`, `2 0`, `2 0`, `2 1`, `3 3`, `3 3`, `3 3`, `3 2`, `2 3`, `1`, `0`을 차례로 입력한 결과입니다.

**실행 결과**

```text
명령: 1 = 조사, 2 번호 = 상호작용, 3 번호 = 공격, 0 = 종료
명령> 1
[0] Chest (2, 1): 닫혀 있는 상자
[1] Door (5, 0): 잠겨 있는 문
[2] Elder (1, 3): 지팡이를 짚은 마을 노인
[3] Barrel (4, 2): 나무통, 내구도 20
명령> 2 1
문이 잠겨 있습니다. 열쇠가 필요합니다
명령> 2 2
노인: 문의 열쇠는 상자 안에 있다네
명령> 2 0
상자를 열었습니다. 열쇠를 얻었습니다
명령> 2 0
상자는 이미 비어 있습니다
명령> 2 1
열쇠로 문을 열었습니다
명령> 3 3
Arin의 공격! Barrel에게 15 피해
나무통의 내구도가 5 남았습니다
명령> 3 3
Arin의 공격! Barrel에게 15 피해
나무통이 부서졌습니다
명령> 3 3
Barrel: 이미 부서졌습니다
명령> 3 2
Elder: 공격할 수 없는 대상입니다
명령> 2 3
Barrel: 상호작용할 수 없는 대상입니다
명령> 1
[0] Chest (2, 1): 열려 있는 빈 상자
[1] Door (5, 0): 열려 있는 문
[2] Elder (1, 3): 지팡이를 짚은 마을 노인
[3] Barrel (4, 2): 부서진 나무통 조각
명령> 0
탐험을 마칩니다
```

- **조사**는 모든 오브젝트가 지원합니다. `GameObject::Look`이 `이름 (x, y): ` 부분을 출력하고 순수 가상 함수 `Describe`를 호출합니다. 15-5의 구조입니다. `Describe`를 구현하지 않은 오브젝트 클래스는 객체를 만들 수 없으므로, 조사할 수 없는 오브젝트는 생길 수 없습니다.
- **상호작용**은 `IInteractable`을 구현한 `Chest`, `Door`, `Npc`만 지원합니다. `2 3`으로 나무통에 상호작용하면 `InteractWith`의 `dynamic_cast`가 `nullptr`을 돌려주어 안내 문장이 나옵니다.
- **공격**은 `IDamageable`을 구현한 `Barrel`만 지원합니다. `3 2`로 노인을 공격하면 공격할 수 없는 대상이라고 나옵니다.
- 같은 `Interact(player)` 호출에 세 오브젝트가 다르게 반응합니다. 문은 열쇠가 없으면 열리지 않고, 상자를 연 뒤에는 열립니다. 노인의 대사도 열쇠가 있는지에 따라 달라집니다. 오브젝트들이 서로를 직접 알지 못하고 `Player`의 상태를 통해서만 이어져 있습니다.
- 마지막 `1`의 조사 결과가 처음과 다릅니다. 각 오브젝트가 자기 상태를 갖고 있고 `Describe`가 그 상태에 맞는 설명을 출력합니다.
- `main`과 세 함수에는 `Chest`, `Door`, `Npc`, `Barrel`이라는 이름이 `make_unique`로 방을 채우는 네 줄에만 나옵니다. 명령을 처리하는 코드는 `GameObject`, `IInteractable`, `IDamageable`만 압니다.

| 명령 | 필요한 것 | 반응하는 오브젝트 |
|---|---|---|
| 조사 | `GameObject`의 `Describe` | 전부 |
| 상호작용 | `IInteractable` | `Chest`, `Door`, `Npc` |
| 공격 | `IDamageable` | `Barrel` |

공격할 수 있는 상자를 만들고 싶다면 `Chest`가 `IDamageable`을 하나 더 구현하면 됩니다. 명령을 처리하는 `AttackObject`는 고치지 않아도 `3 0`이 동작합니다.

## 연습문제

정답 코드는 Visual Studio x64, C++17 기준입니다. 출력 예와 똑같이 출력되도록 작성하세요.

### 쉬움

#### 1. 순수 가상 함수로 바꾸기

다음 `Animal`의 `Speak`에는 가짜 구현이 들어 있습니다. `Speak`를 순수 가상 함수로 바꾸고, `멍멍`을 출력하는 `Dog`와 `야옹`을 출력하는 `Cat`을 만드세요. `main`에서는 두 객체를 `vector<Animal*>`에 담아 차례로 `Speak`를 호출합니다.

```cpp
class Animal
{
public:
    virtual ~Animal() = default;

    virtual void Speak() const
    {
        cout << "..." << endl;
    }
};
```

**입력 예**

없음

**출력 예**

```text
멍멍
야옹
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

class Animal
{
public:
    virtual ~Animal() = default;
    virtual void Speak() const = 0;
};

class Dog : public Animal
{
public:
    void Speak() const override
    {
        cout << "멍멍" << endl;
    }
};

class Cat : public Animal
{
public:
    void Speak() const override
    {
        cout << "야옹" << endl;
    }
};

int main()
{
    Dog dog;
    Cat cat;
    vector<Animal*> animals = { &dog, &cat };

    for (Animal* a : animals)
    {
        a->Speak();
    }
    return 0;
}
```

본문 `{ ... }`를 지우고 선언 끝에 `= 0`을 붙입니다. `"..."`을 출력하던 가짜 구현이 사라지고, `Speak`를 구현하지 않은 파생 클래스는 객체를 만들 수 없게 됩니다.

</details>

#### 2. 빠뜨린 함수 구현하기

추상 클래스 `Monster`에는 순수 가상 함수가 두 개 있습니다. 아래 `Orc`는 그중 하나만 구현해서 `Orc orc;`가 빌드되지 않습니다. 빠진 함수를 구현해 출력 예처럼 동작하게 만드세요. 오크의 경험치는 40입니다.

```cpp
class Monster
{
public:
    virtual ~Monster() = default;
    virtual void Attack() const = 0;
    virtual int GetExp() const = 0;
};

class Orc : public Monster
{
public:
    void Attack() const override
    {
        cout << "Orc의 강타!" << endl;
    }
};
```

**입력 예**

없음

**출력 예**

```text
Orc의 강타!
경험치 40
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class Monster
{
public:
    virtual ~Monster() = default;
    virtual void Attack() const = 0;
    virtual int GetExp() const = 0;
};

class Orc : public Monster
{
public:
    void Attack() const override
    {
        cout << "Orc의 강타!" << endl;
    }

    int GetExp() const override
    {
        return 40;
    }
};

int main()
{
    Orc orc;
    const Monster& m = orc;

    m.Attack();
    cout << "경험치 " << m.GetExp() << endl;
    return 0;
}
```

순수 가상 함수가 하나라도 남으면 추상 클래스입니다. `GetExp`까지 구현해야 `Orc`가 구체 클래스가 됩니다. 선언의 `const`까지 똑같이 적어야 재정의가 되므로 `override`를 붙여 확인합니다.

</details>

#### 3. `IMovable` 만들고 구현하기

순수 가상 함수 `void Move(int distance)` 하나를 가진 인터페이스 `IMovable`을 만드세요. `Player`와 `Slime`이 이를 구현합니다. 두 클래스 모두 위치 `m_x`를 0에서 시작해 이동한 만큼 늘리고 출력 예의 문장을 출력합니다. `main`에서 각 객체를 3칸씩 움직이세요.

**입력 예**

없음

**출력 예**

```text
Arin이 3칸 걸어갑니다. 위치 3
Slime이 3칸 기어갑니다. 위치 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class IMovable
{
public:
    virtual ~IMovable() = default;
    virtual void Move(int distance) = 0;
};

class Player : public IMovable
{
public:
    void Move(int distance) override
    {
        m_x += distance;
        cout << "Arin이 " << distance << "칸 걸어갑니다. 위치 " << m_x << endl;
    }

private:
    int m_x = 0;
};

class Slime : public IMovable
{
public:
    void Move(int distance) override
    {
        m_x += distance;
        cout << "Slime이 " << distance << "칸 기어갑니다. 위치 " << m_x << endl;
    }

private:
    int m_x = 0;
};

int main()
{
    Player player;
    Slime slime;

    player.Move(3);
    slime.Move(3);
    return 0;
}
```

인터페이스에는 멤버 변수를 두지 않으므로 위치 `m_x`는 구현하는 클래스가 각자 갖습니다.

</details>

#### 4. 한 클래스에 두 인터페이스

`void Walk()`를 가진 `IWalker`와 `void Fly()`를 가진 `IFlyer`를 만드세요. `Slime`은 `IWalker`만, `Griffin`은 두 인터페이스를 모두 구현합니다. 함수 `void March(IWalker& unit)`과 `void TakeOff(IFlyer& unit)`을 만들고, `main`에서 슬라임을 행군시키고 그리핀을 행군시킨 뒤 이륙시키세요.

**입력 예**

없음

**출력 예**

```text
Slime이 통통 튀며 갑니다
Griffin이 네 발로 걷습니다
Griffin이 날개를 펴고 날아오릅니다
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class IWalker
{
public:
    virtual ~IWalker() = default;
    virtual void Walk() = 0;
};

class IFlyer
{
public:
    virtual ~IFlyer() = default;
    virtual void Fly() = 0;
};

class Slime : public IWalker
{
public:
    void Walk() override
    {
        cout << "Slime이 통통 튀며 갑니다" << endl;
    }
};

class Griffin : public IWalker, public IFlyer
{
public:
    void Walk() override
    {
        cout << "Griffin이 네 발로 걷습니다" << endl;
    }

    void Fly() override
    {
        cout << "Griffin이 날개를 펴고 날아오릅니다" << endl;
    }
};

void March(IWalker& unit)
{
    unit.Walk();
}

void TakeOff(IFlyer& unit)
{
    unit.Fly();
}

int main()
{
    Slime slime;
    Griffin griffin;

    March(slime);
    March(griffin);
    TakeOff(griffin);
    return 0;
}
```

`Griffin`은 두 약속을 모두 지키므로 `March`와 `TakeOff`에 모두 넘길 수 있습니다. `TakeOff(slime);`은 `Slime`이 `IFlyer`가 아니므로 컴파일 오류입니다. 날 수 없는 것을 날리려는 실수를 컴파일러가 막아 줍니다.

</details>

#### 5. 인터페이스와 가상 소멸자

`void Attack()`을 가진 인터페이스 `IAttackable`을 만들고 `Slime`(피해 5)과 `Orc`(피해 12)가 구현하게 하세요. 두 클래스의 소멸자는 `Slime 소멸`, `Orc 소멸`을 출력합니다. `main`에서 `unique_ptr<IAttackable>` 두 개로 객체를 만들어 공격시키고, 프로그램이 끝날 때 두 소멸자가 모두 실행되는지 확인하세요.

**입력 예**

없음

**출력 예**

```text
Slime의 공격: 5 피해
Orc의 공격: 12 피해
Orc 소멸
Slime 소멸
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
using namespace std;

class IAttackable
{
public:
    virtual ~IAttackable() = default;
    virtual void Attack() = 0;
};

class Slime : public IAttackable
{
public:
    ~Slime()
    {
        cout << "Slime 소멸" << endl;
    }

    void Attack() override
    {
        cout << "Slime의 공격: 5 피해" << endl;
    }
};

class Orc : public IAttackable
{
public:
    ~Orc()
    {
        cout << "Orc 소멸" << endl;
    }

    void Attack() override
    {
        cout << "Orc의 공격: 12 피해" << endl;
    }
};

int main()
{
    unique_ptr<IAttackable> first = make_unique<Slime>();
    unique_ptr<IAttackable> second = make_unique<Orc>();

    first->Attack();
    second->Attack();
    return 0;
}
```

`unique_ptr<IAttackable>`은 객체를 `IAttackable*`로 `delete`합니다. 인터페이스의 소멸자가 `virtual`이므로 실제 객체인 `Slime`과 `Orc`의 소멸자가 실행됩니다. `virtual ~IAttackable() = default;`를 지우면 두 소멸 문장이 출력되지 않습니다. 지역 변수는 선언의 반대 순서로 사라지므로 `second`의 `Orc`가 먼저 소멸합니다.

</details>

### 보통

#### 6. 로거 바꿔 끼우기

`void Log(const string& message)`를 가진 인터페이스 `ILogger`를 만들고 두 가지로 구현하세요. `ConsoleLogger`는 `[화면] `을 앞에 붙여 바로 출력하고, `MemoryLogger`는 메시지를 `vector<string>`에 모아 두었다가 `PrintAll`에서 줄 수와 번호를 붙여 출력합니다. `Shop`은 생성자에서 `ILogger&`와 골드를 받고, `Buy(이름, 가격)`의 결과를 로거에 기록합니다. 골드 500으로 Potion(50), Sword(300), Elixir(200)를 차례로 사는 과정을 두 로거로 한 번씩 실행하세요.

**입력 예**

없음

**출력 예**

```text
[화면] Potion 구매, 남은 골드 450
[화면] Sword 구매, 남은 골드 150
[화면] Elixir 구매 실패: 골드 부족
기록된 줄 수: 3
1: Potion 구매, 남은 골드 450
2: Sword 구매, 남은 골드 150
3: Elixir 구매 실패: 골드 부족
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class ILogger
{
public:
    virtual ~ILogger() = default;
    virtual void Log(const string& message) = 0;
};

class ConsoleLogger : public ILogger
{
public:
    void Log(const string& message) override
    {
        cout << "[화면] " << message << endl;
    }
};

class MemoryLogger : public ILogger
{
public:
    void Log(const string& message) override
    {
        m_lines.push_back(message);
    }

    void PrintAll() const
    {
        cout << "기록된 줄 수: " << m_lines.size() << endl;
        for (size_t i = 0; i < m_lines.size(); i++)
        {
            cout << i + 1 << ": " << m_lines[i] << endl;
        }
    }

private:
    vector<string> m_lines;
};

class Shop
{
public:
    Shop(ILogger& logger, int gold) : m_logger(logger), m_gold(gold) { }

    void Buy(const string& itemName, int price)
    {
        if (price > m_gold)
        {
            m_logger.Log(itemName + " 구매 실패: 골드 부족");
            return;
        }
        m_gold -= price;
        m_logger.Log(itemName + " 구매, 남은 골드 " + to_string(m_gold));
    }

private:
    ILogger& m_logger;
    int m_gold;
};

void RunShop(ILogger& logger)
{
    Shop shop(logger, 500);
    shop.Buy("Potion", 50);
    shop.Buy("Sword", 300);
    shop.Buy("Elixir", 200);
}

int main()
{
    ConsoleLogger console;
    RunShop(console);

    MemoryLogger memory;
    RunShop(memory);
    memory.PrintAll();
    return 0;
}
```

`Shop`과 `RunShop`은 두 번 모두 같은 코드입니다. 두 번째 실행 때는 `Buy`가 기록하는 순간에는 화면에 아무것도 나오지 않고, `PrintAll`을 부를 때 모아 둔 세 줄이 나옵니다. `PrintAll`은 인터페이스에 없는 `MemoryLogger`만의 함수이므로 `memory` 객체로 직접 호출합니다.

</details>

#### 7. 사용할 수 있는 아이템 가방

`string Name() const`와 `void Use(Player& player)`를 가진 인터페이스 `IUsable`을 만들고, `Potion`(HP 30 회복), `Poison`(HP 20 감소), `Elixir`(HP 전부 회복)가 구현하게 하세요. 가방은 `vector<unique_ptr<IUsable>>`이고 Potion, Poison, Elixir 순서로 들어 있습니다. HP 60/120인 플레이어가 번호를 입력해 아이템을 쓰면 그 아이템은 가방에서 사라집니다. 가방이 비거나 0을 입력하면 끝납니다. 없는 번호는 `없는 번호입니다`를 출력하고 다시 입력받습니다.

**입력 예**

```text
2
1
5
1
```

**출력 예**

```text
Arin HP 60/120
가방: 1.Potion 2.Poison 3.Elixir
번호> 2
독약이었습니다. HP -20
Arin HP 40/120
가방: 1.Potion 2.Elixir
번호> 1
포션을 마셨습니다. HP +30
Arin HP 70/120
가방: 1.Elixir
번호> 5
없는 번호입니다
가방: 1.Elixir
번호> 1
엘릭서를 마셨습니다. HP 전부 회복
Arin HP 120/120
남은 아이템: 0개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp, int maxHp) : m_name(name), m_hp(hp), m_maxHp(maxHp) { }

    void Heal(int amount)
    {
        m_hp += amount;
        if (m_hp > m_maxHp)
        {
            m_hp = m_maxHp;
        }
    }

    void HealFull()
    {
        m_hp = m_maxHp;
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

class IUsable
{
public:
    virtual ~IUsable() = default;
    virtual string Name() const = 0;
    virtual void Use(Player& player) = 0;
};

class Potion : public IUsable
{
public:
    string Name() const override
    {
        return "Potion";
    }

    void Use(Player& player) override
    {
        cout << "포션을 마셨습니다. HP +30" << endl;
        player.Heal(30);
    }
};

class Poison : public IUsable
{
public:
    string Name() const override
    {
        return "Poison";
    }

    void Use(Player& player) override
    {
        cout << "독약이었습니다. HP -20" << endl;
        player.TakeDamage(20);
    }
};

class Elixir : public IUsable
{
public:
    string Name() const override
    {
        return "Elixir";
    }

    void Use(Player& player) override
    {
        cout << "엘릭서를 마셨습니다. HP 전부 회복" << endl;
        player.HealFull();
    }
};

void PrintBag(const vector<unique_ptr<IUsable>>& bag)
{
    cout << "가방:";
    for (size_t i = 0; i < bag.size(); i++)
    {
        cout << " " << i + 1 << "." << bag[i]->Name();
    }
    cout << endl;
}

int main()
{
    Player hero("Arin", 60, 120);

    vector<unique_ptr<IUsable>> bag;
    bag.push_back(make_unique<Potion>());
    bag.push_back(make_unique<Poison>());
    bag.push_back(make_unique<Elixir>());

    hero.PrintStatus();
    while (!bag.empty())
    {
        PrintBag(bag);
        cout << "번호> ";

        int number = 0;
        if (!(cin >> number) || number == 0)
        {
            break;
        }
        if (number < 1 || number > static_cast<int>(bag.size()))
        {
            cout << "없는 번호입니다" << endl;
            continue;
        }

        bag[number - 1]->Use(hero);
        bag.erase(bag.begin() + (number - 1));
        hero.PrintStatus();
    }
    cout << "남은 아이템: " << bag.size() << "개" << endl;
    return 0;
}
```

가방을 다루는 `main`은 `Name`과 `Use`만 호출합니다. `erase`로 `unique_ptr`을 지우면 그 아이템 객체도 함께 해제됩니다. 지운 뒤에는 뒤의 아이템이 앞으로 당겨지므로 두 번째 입력 `1`은 Potion을, 네 번째 입력 `1`은 하나 남은 Elixir를 가리킵니다.

</details>

#### 8. 몬스터가 쓰러지면 알려 주기

몬스터가 쓰러졌을 때 관심 있는 객체들에게 알려 주는 구조를 만드세요. 인터페이스 `IEventListener`는 `void OnMonsterDied(const string& name, int exp)`를 갖습니다. `QuestLog`는 처치 수를 세어 `퀘스트: 몬스터 처치 n/3`을 출력하고 3마리째에는 `퀘스트 완료: 몬스터 3마리 처치`를 출력합니다. `ExpTracker`는 경험치를 더해 `경험치 +n, 합계 m`을 출력합니다. `Monster`는 `AddListener(IEventListener* listener)`로 받은 포인터를 `vector`에 모아 두고, `TakeDamage`로 HP가 0이 되는 순간 모두에게 알립니다. Slime(HP 30, 경험치 10), Goblin(HP 45, 경험치 25), Orc(HP 80, 경험치 60)를 40씩 때려 차례로 쓰러뜨리세요.

**입력 예**

없음

**출력 예**

```text
Slime HP 0
Slime 처치!
  퀘스트: 몬스터 처치 1/3
  경험치 +10, 합계 10
Goblin HP 5
Goblin HP 0
Goblin 처치!
  퀘스트: 몬스터 처치 2/3
  경험치 +25, 합계 35
Orc HP 40
Orc HP 0
Orc 처치!
  퀘스트 완료: 몬스터 3마리 처치
  경험치 +60, 합계 95
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class IEventListener
{
public:
    virtual ~IEventListener() = default;
    virtual void OnMonsterDied(const string& name, int exp) = 0;
};

class QuestLog : public IEventListener
{
public:
    void OnMonsterDied(const string& name, int exp) override
    {
        m_count++;
        if (m_count < 3)
        {
            cout << "  퀘스트: 몬스터 처치 " << m_count << "/3" << endl;
        }
        else if (m_count == 3)
        {
            cout << "  퀘스트 완료: 몬스터 3마리 처치" << endl;
        }
    }

private:
    int m_count = 0;
};

class ExpTracker : public IEventListener
{
public:
    void OnMonsterDied(const string& name, int exp) override
    {
        m_total += exp;
        cout << "  경험치 +" << exp << ", 합계 " << m_total << endl;
    }

private:
    int m_total = 0;
};

class Monster
{
public:
    Monster(const string& name, int hp, int exp) : m_name(name), m_hp(hp), m_exp(exp) { }

    void AddListener(IEventListener* listener)
    {
        m_listeners.push_back(listener);
    }

    bool IsAlive() const
    {
        return m_hp > 0;
    }

    void TakeDamage(int amount)
    {
        if (!IsAlive())
        {
            return;
        }
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
        cout << m_name << " HP " << m_hp << endl;

        if (m_hp == 0)
        {
            cout << m_name << " 처치!" << endl;
            for (IEventListener* listener : m_listeners)
            {
                listener->OnMonsterDied(m_name, m_exp);
            }
        }
    }

private:
    string m_name;
    int m_hp;
    int m_exp;
    vector<IEventListener*> m_listeners;
};

int main()
{
    QuestLog quest;
    ExpTracker tracker;

    Monster slime("Slime", 30, 10);
    Monster goblin("Goblin", 45, 25);
    Monster orc("Orc", 80, 60);
    vector<Monster*> monsters = { &slime, &goblin, &orc };

    for (Monster* m : monsters)
    {
        m->AddListener(&quest);
        m->AddListener(&tracker);
    }

    for (Monster* m : monsters)
    {
        while (m->IsAlive())
        {
            m->TakeDamage(40);
        }
    }
    return 0;
}
```

`Monster`는 퀘스트도 경험치도 모릅니다. "쓰러졌다는 소식을 들을 수 있는 것"이라는 약속 `IEventListener`만 알고 목록의 모두에게 알립니다. 쓰러질 때 효과음을 내는 객체나 업적을 세는 객체를 추가하려면 인터페이스를 구현해 `AddListener`로 등록하면 되고 `Monster`는 고치지 않습니다. `Monster`는 듣는 객체를 소유하지 않으므로 `unique_ptr`이 아닌 일반 포인터로 가리킵니다.

</details>

### 어려움

#### 9. 전략을 바꾸는 몬스터 AI

몬스터의 행동 방식을 인터페이스 `IAttackStrategy`로 분리하세요. `Decide(int attack)`는 이번 턴의 행동을 다음 구조체로 돌려줍니다.

```cpp
struct Action
{
    string text;    // 행동 이름
    int damage;     // 플레이어에게 줄 피해
    int guard;      // 다음에 받는 피해에서 뺄 값
};
```

- `AggressiveStrategy` `공격적`: `맹공`, 피해는 공격력의 1.5배, 방어 0
- `DefensiveStrategy` `방어적`: `방패 뒤에서 찌르기`, 피해는 공격력의 절반, 방어 5
- `RandomStrategy` `무작위`: `rand() % 3`이 0이면 `헛손질`로 피해 0, 1이면 `마구 휘두르기`로 공격력만큼, 2이면 `필사의 일격`으로 공격력의 2배. 방어는 0

`Monster`는 `unique_ptr<IAttackStrategy>`를 갖고 `SetStrategy`로 실행 중에 교체합니다. Arin(HP 120, 공격력 15)과 Orc(HP 80, 공격력 12)가 싸웁니다. 매 턴 Arin이 먼저 공격하고, 오크의 HP가 40 이하가 되면 방어적으로, 20 이하가 되면 무작위로 전략을 바꾼 뒤 오크가 행동합니다. 실행할 때마다 같은 결과가 나오도록 `srand(7);`을 씁니다.

**입력 예**

없음

**출력 예**

```text
[1턴]
Arin의 공격! Orc에게 15 피해
Orc HP 65/80
Orc의 맹공! Arin에게 18 피해
Arin HP 102/120
[2턴]
Arin의 공격! Orc에게 15 피해
Orc HP 50/80
Orc의 맹공! Arin에게 18 피해
Arin HP 84/120
[3턴]
Arin의 공격! Orc에게 15 피해
Orc HP 35/80
  Orc의 전략: 방어적
Orc의 방패 뒤에서 찌르기! Arin에게 6 피해
Arin HP 78/120
[4턴]
Arin의 공격! Orc에게 10 피해
Orc HP 25/80
Orc의 방패 뒤에서 찌르기! Arin에게 6 피해
Arin HP 72/120
[5턴]
Arin의 공격! Orc에게 10 피해
Orc HP 15/80
  Orc의 전략: 무작위
Orc의 마구 휘두르기! Arin에게 12 피해
Arin HP 60/120
[6턴]
Arin의 공격! Orc에게 15 피해
Orc HP 0/80
Arin의 승리
```

<details><summary>정답</summary>

```cpp
#include <cstdlib>
#include <iostream>
#include <memory>
#include <string>
#include <utility>
using namespace std;

struct Action
{
    string text;
    int damage;
    int guard;
};

class IAttackStrategy
{
public:
    virtual ~IAttackStrategy() = default;
    virtual string Name() const = 0;
    virtual Action Decide(int attack) = 0;
};

class AggressiveStrategy : public IAttackStrategy
{
public:
    string Name() const override
    {
        return "공격적";
    }

    Action Decide(int attack) override
    {
        return { "맹공", attack * 3 / 2, 0 };
    }
};

class DefensiveStrategy : public IAttackStrategy
{
public:
    string Name() const override
    {
        return "방어적";
    }

    Action Decide(int attack) override
    {
        return { "방패 뒤에서 찌르기", attack / 2, 5 };
    }
};

class RandomStrategy : public IAttackStrategy
{
public:
    string Name() const override
    {
        return "무작위";
    }

    Action Decide(int attack) override
    {
        int roll = rand() % 3;
        if (roll == 0)
        {
            return { "헛손질", 0, 0 };
        }
        if (roll == 1)
        {
            return { "마구 휘두르기", attack, 0 };
        }
        return { "필사의 일격", attack * 2, 0 };
    }
};

class Player
{
public:
    Player(const string& name, int hp, int attack) : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack) { }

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

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
};

class Monster
{
public:
    Monster(const string& name, int hp, int attack, unique_ptr<IAttackStrategy> strategy)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack), m_strategy(move(strategy)) { }

    const string& GetName() const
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

    void SetStrategy(unique_ptr<IAttackStrategy> strategy)
    {
        m_strategy = move(strategy);
        cout << "  " << m_name << "의 전략: " << m_strategy->Name() << endl;
    }

    void TakeTurn(Player& target)
    {
        Action action = m_strategy->Decide(m_attack);
        m_guard = action.guard;
        cout << m_name << "의 " << action.text << "! " << target.GetName() << "에게 " << action.damage << " 피해" << endl;
        target.TakeDamage(action.damage);
    }

    int TakeDamage(int amount)
    {
        amount -= m_guard;
        if (amount < 0)
        {
            amount = 0;
        }
        m_hp -= amount;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
        return amount;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
    int m_guard = 0;
    unique_ptr<IAttackStrategy> m_strategy;
};

int main()
{
    srand(7);

    Player hero("Arin", 120, 15);
    Monster orc("Orc", 80, 12, make_unique<AggressiveStrategy>());

    int stage = 0;
    int turn = 0;
    while (hero.IsAlive() && orc.IsAlive())
    {
        turn++;
        cout << "[" << turn << "턴]" << endl;

        int dealt = orc.TakeDamage(hero.GetAttack());
        cout << hero.GetName() << "의 공격! " << orc.GetName() << "에게 " << dealt << " 피해" << endl;
        orc.PrintStatus();
        if (!orc.IsAlive())
        {
            break;
        }

        if (stage < 2 && orc.GetHp() <= 20)
        {
            stage = 2;
            orc.SetStrategy(make_unique<RandomStrategy>());
        }
        else if (stage < 1 && orc.GetHp() <= 40)
        {
            stage = 1;
            orc.SetStrategy(make_unique<DefensiveStrategy>());
        }

        orc.TakeTurn(hero);
        hero.PrintStatus();
    }

    if (hero.IsAlive())
    {
        cout << hero.GetName() << "의 승리" << endl;
    }
    else
    {
        cout << orc.GetName() << "의 승리" << endl;
    }
    return 0;
}
```

- `Monster::TakeTurn`에는 조건문이 없습니다. 지금 들고 있는 전략 객체에게 `Decide`를 물어볼 뿐입니다. 전략마다 다른 계산은 각 전략 클래스 안에 있습니다.
- 오크는 처음부터 끝까지 같은 객체이고 HP도 이어집니다. 바뀌는 것은 `m_strategy`가 가리키는 객체뿐입니다. 전략을 `Monster`의 파생 클래스로 만들었다면 싸우는 도중에 바꿀 수 없습니다.
- 방어적 전략일 때 Arin의 피해가 15에서 10으로 줄어듭니다. 전략이 돌려준 `guard`를 `Monster`가 기억했다가 다음에 받는 피해에서 뺍니다.
- `stage` 변수는 같은 전략으로 여러 번 바꾸지 않게 하는 표시입니다.
- 새 전략을 추가할 때는 `IAttackStrategy`를 구현하는 클래스를 하나 쓰면 되고 `Monster`는 고치지 않습니다.

</details>

#### 10. 모든 것을 아는 클래스 나누기

다음 `GameManager`는 보상 계산, 화면 출력, 파일 저장을 혼자 다 합니다. 보상 규칙을 바꾸거나, 로그를 파일에 남기거나, 저장 형식을 바꾸려면 매번 `GameManager::Run`을 고쳐야 합니다.

```cpp
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class GameManager
{
public:
    void Run()
    {
        vector<string> defeated = { "Slime", "Goblin", "Orc" };
        for (const string& name : defeated)
        {
            int reward = 0;
            if (name == "Slime")
            {
                reward = 10;
            }
            else if (name == "Goblin")
            {
                reward = 25;
            }
            else
            {
                reward = 60;
            }
            m_gold += reward;
            cout << "[로그] " << name << " 처치, 골드 +" << reward << endl;
        }

        ofstream fout("save.txt");
        fout << "gold " << m_gold << endl;
        fout.close();
        cout << "[로그] 저장 완료" << endl;
    }

private:
    int m_gold = 0;
};

int main()
{
    GameManager game;
    game.Run();

    ifstream fin("save.txt");
    string line;
    while (getline(fin, line))
    {
        cout << "save.txt: " << line << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[로그] Slime 처치, 골드 +10
[로그] Goblin 처치, 골드 +25
[로그] Orc 처치, 골드 +60
[로그] 저장 완료
save.txt: gold 95
```

`GameManager`에서 세 가지 책임을 인터페이스로 빼내세요.

- `ILogger`: `void Log(const string& message)`
- `IRewardTable`: `int GetReward(const string& monsterName) const`
- `ISaveStorage`: `void Save(int gold)`

각 인터페이스를 `ConsoleLogger`, `BasicRewardTable`, `FileStorage`로 구현하고, `GameManager`는 생성자에서 세 인터페이스의 참조를 받아 쓰게 합니다. `GameManager` 안에는 `cout`, `ofstream`, 몬스터 이름 비교가 남아 있으면 안 됩니다. 실행 결과는 위와 똑같아야 합니다.

**입력 예**

없음

**출력 예**

```text
[로그] Slime 처치, 골드 +10
[로그] Goblin 처치, 골드 +25
[로그] Orc 처치, 골드 +60
[로그] 저장 완료
save.txt: gold 95
```

<details><summary>정답</summary>

```cpp
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class ILogger
{
public:
    virtual ~ILogger() = default;
    virtual void Log(const string& message) = 0;
};

class IRewardTable
{
public:
    virtual ~IRewardTable() = default;
    virtual int GetReward(const string& monsterName) const = 0;
};

class ISaveStorage
{
public:
    virtual ~ISaveStorage() = default;
    virtual void Save(int gold) = 0;
};

class ConsoleLogger : public ILogger
{
public:
    void Log(const string& message) override
    {
        cout << "[로그] " << message << endl;
    }
};

class BasicRewardTable : public IRewardTable
{
public:
    int GetReward(const string& monsterName) const override
    {
        if (monsterName == "Slime")
        {
            return 10;
        }
        if (monsterName == "Goblin")
        {
            return 25;
        }
        return 60;
    }
};

class FileStorage : public ISaveStorage
{
public:
    FileStorage(const string& path) : m_path(path) { }

    void Save(int gold) override
    {
        ofstream fout(m_path);
        fout << "gold " << gold << endl;
    }

private:
    string m_path;
};

class GameManager
{
public:
    GameManager(ILogger& logger, IRewardTable& rewards, ISaveStorage& storage)
        : m_logger(logger), m_rewards(rewards), m_storage(storage) { }

    void Run()
    {
        vector<string> defeated = { "Slime", "Goblin", "Orc" };
        for (const string& name : defeated)
        {
            int reward = m_rewards.GetReward(name);
            m_gold += reward;
            m_logger.Log(name + " 처치, 골드 +" + to_string(reward));
        }

        m_storage.Save(m_gold);
        m_logger.Log("저장 완료");
    }

private:
    ILogger& m_logger;
    IRewardTable& m_rewards;
    ISaveStorage& m_storage;
    int m_gold = 0;
};

int main()
{
    ConsoleLogger logger;
    BasicRewardTable rewards;
    FileStorage storage("save.txt");

    GameManager game(logger, rewards, storage);
    game.Run();

    ifstream fin("save.txt");
    string line;
    while (getline(fin, line))
    {
        cout << "save.txt: " << line << endl;
    }
    return 0;
}
```

- 실행 결과가 고치기 전과 같습니다. 동작은 그대로 두고 구조만 바꿨다는 것을 출력으로 확인했습니다.
- 고치기 전에는 `GameManager`가 `cout`, `ofstream`, 몬스터별 보상을 모두 알았습니다. 화살표가 `GameManager`에서 구체적인 것들로 향했습니다. 고친 뒤에는 `GameManager`와 세 구현 클래스가 모두 인터페이스를 향합니다.

```text
고치기 전                          고친 뒤
GameManager ──▶ cout               GameManager ──▶ ILogger      ◀── ConsoleLogger
            ──▶ ofstream                       ──▶ IRewardTable ◀── BasicRewardTable
            ──▶ 몬스터별 보상                   ──▶ ISaveStorage ◀── FileStorage
```

- `GameManager::Run`에는 진행 순서만 남았습니다. 몬스터마다 보상을 받고, 기록하고, 저장합니다.
- 이제 `Run`을 고치지 않고 할 수 있는 일이 늘었습니다. 보상을 두 배로 주는 이벤트는 `IRewardTable`의 새 구현으로, 로그를 파일에 남기는 것은 `ILogger`의 새 구현으로, 저장 형식 변경은 `ISaveStorage`의 새 구현으로 처리하고 `main`에서 넘기는 객체만 바꿉니다.
- 어떤 구현을 쓸지는 `main`이 정합니다. 구체 클래스 이름은 객체를 만드는 `main`의 세 줄에만 나옵니다.

</details>

---

[<< 이전 문서](./14-polymorphism.md) / [다음 문서 >>](./16-challenge-oop.md)

[상위 문서로 돌아가기](./README.md)
