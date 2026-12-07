# Chapter 13 상속

## 학습 목표

- 여러 클래스에 중복된 멤버를 기반 클래스로 모으고 파생 클래스를 만들 수 있다.
- 파생 객체의 메모리 모양을 그리고 생성자·소멸자의 호출 순서를 말할 수 있다.
- 파생 클래스 생성자에서 기반 클래스 생성자를 골라 호출할 수 있다.
- `public`, `protected`, `private` 멤버에 접근할 수 있는 범위를 표로 정리할 수 있다.
- 기반 클래스의 함수를 같은 이름으로 다시 만들고 `기반클래스::함수()`로 원래 함수를 부를 수 있다.
- is-a 관계와 has-a 관계를 구분해 상속과 포함 중 하나를 고를 수 있다.
- 파생 객체를 기반 클래스 포인터·참조로 가리킬 수 있고, 그때 불리는 함수와 객체 잘림을 설명할 수 있다.

## 본문

### 13-1 중복된 클래스

RPG에 직업이 둘 있습니다. 전사 `Warrior`는 분노를 쌓고, 마법사 `Mage`는 마나를 씁니다. Chapter 11의 방법대로 두 클래스를 따로 만들면 다음과 같습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Warrior
{
public:
    Warrior(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack), m_rage(0)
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
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_attack;
    int m_rage;
};

class Mage
{
public:
    Mage(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack), m_mp(50)
    {
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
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
    int m_mp;
};

void PrintAny(const Warrior& target)
{
    cout << "[상태] ";
    target.PrintStatus();
}

void PrintAny(const Mage& target)
{
    cout << "[상태] ";
    target.PrintStatus();
}

int main()
{
    Warrior arin("Arin", 150, 20);
    Mage bora("Bora", 90, 12);

    arin.TakeDamage(200);
    bora.TakeDamage(200);

    PrintAny(arin);
    PrintAny(bora);
    return 0;
}
```

**실행 결과**

```text
[상태] Arin HP 0/150
[상태] Bora HP -110/90
```

두 클래스를 나란히 놓고 보면 다른 부분은 `m_rage`와 `m_mp` 한 줄씩뿐입니다.

| 멤버 | `Warrior` | `Mage` |
|---|---|---|
| `m_name`, `m_hp`, `m_maxHp`, `m_attack` | 있음 | 똑같이 있음 |
| `TakeDamage` | 있음 | 똑같이 있음 |
| `PrintStatus` | 있음 | 똑같이 있음 |
| 직업만의 멤버 | `m_rage` | `m_mp` |

이렇게 복사해서 만든 코드에는 세 가지 문제가 있습니다.

- **고칠 때 두 번 고쳐야 합니다.** 실행 결과의 `Bora HP -110/90`이 그 증거입니다. HP가 0 아래로 내려가는 버그를 `Warrior::TakeDamage`에서는 고쳤는데 `Mage::TakeDamage`에서는 빠뜨렸습니다. 같은 코드가 두 곳에 있으면 한쪽을 잊기 쉽습니다.
- **직업이 늘 때마다 같은 코드가 늘어납니다.** 궁수 `Archer`를 추가하면 이름, HP, `TakeDamage`, `PrintStatus`를 세 번째로 복사해야 합니다.
- **모든 직업을 받는 함수를 만들 수 없습니다.** `PrintAny`는 하는 일이 같은데도 `Warrior`용과 `Mage`용을 따로 오버로딩했습니다. `Warrior`와 `Mage`는 컴파일러가 보기에 아무 관계가 없는 두 타입이기 때문입니다.

세 문제의 원인은 하나입니다. "전사도 마법사도 캐릭터다"라는 사실이 코드 어디에도 적혀 있지 않습니다. 공통 부분을 한 클래스에 모으고, 직업 클래스가 그 클래스를 물려받게 하면 세 문제가 함께 풀립니다.

### 13-2 상속 문법

**상속**은 이미 있는 클래스의 멤버를 모두 물려받아 새 클래스를 만드는 방법입니다. 물려주는 클래스를 **기반 클래스**, 물려받는 클래스를 **파생 클래스**라고 합니다. 기반 클래스를 부모 클래스, 파생 클래스를 자식 클래스라고 부르기도 합니다.

파생 클래스는 클래스 이름 뒤에 콜론과 `public`, 기반 클래스 이름을 적어 만듭니다.

```cpp
class Warrior : public Character
{
    // Warrior에만 있는 멤버
};
```

```text
class  Warrior  :  public  Character
          │     │     │        └─ 기반 클래스: 물려줄 클래스
          │     │     └────────── 상속의 종류: 이 과정은 public만 씁니다
          │     └──────────────── "~를 상속한다"는 표시
          └────────────────────── 파생 클래스: 새로 만드는 클래스
```

`public`을 적는 까닭은 13-15에서 다룹니다. 그때까지는 `: public 기반클래스`를 한 덩어리로 씁니다.

13-1의 두 클래스에서 공통 부분을 꺼내 `Character`를 만들고, `Warrior`와 `Mage`가 `Character`를 상속하게 바꿉니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    string GetName() const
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
    int m_attack;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(0)
    {
    }

    void Slash()
    {
        m_rage += 10;
        cout << GetName() << "의 베기! 분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90, 12), m_mp(50)
    {
    }

    void Fireball()
    {
        m_mp -= 20;
        cout << GetName() << "의 화염구! 남은 MP " << m_mp << endl;
    }

private:
    int m_mp;
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    arin.PrintStatus();
    arin.TakeDamage(200);
    arin.PrintStatus();
    arin.Slash();

    bora.TakeDamage(200);
    bora.PrintStatus();
    bora.Fireball();
    return 0;
}
```

**실행 결과**

```text
Arin HP 150/150
Arin HP 0/150
Arin의 베기! 분노 10
Bora HP 0/90
Bora의 화염구! 남은 MP 30
```

- `Warrior` 안에는 `PrintStatus`도 `TakeDamage`도 적혀 있지 않습니다. 그런데 `arin.PrintStatus()`와 `arin.TakeDamage(200)`이 컴파일되고 실행됩니다. `Warrior`가 `Character`의 멤버를 모두 물려받았기 때문입니다.
- `Bora HP 0/90`이 나옵니다. HP를 0에서 멈추는 코드는 `Character::TakeDamage` 한 곳에만 있고, 전사와 마법사가 그 한 곳을 함께 씁니다. 버그를 한 번 고치면 모든 직업이 고쳐집니다.
- `Slash`는 `Warrior`에만, `Fireball`은 `Mage`에만 있습니다. `bora.Slash()`라고 쓰면 `Mage`에 그런 멤버가 없다는 오류가 납니다.
- `Slash` 안의 `GetName()`은 `Character`에서 물려받은 멤버 함수입니다. 파생 클래스의 멤버 함수는 물려받은 멤버 함수를 자기 것처럼 이름만으로 부릅니다.
- 생성자의 `: Character(name, 150, 20)`은 기반 클래스의 생성자를 부르는 문법이며 13-7에서 다룹니다.

세 클래스의 관계를 그림으로 그리면 다음과 같습니다. 화살표는 파생 클래스에서 기반 클래스를 향하게 그립니다.

```text
              ┌───────────────────────────┐
              │         Character         │
              ├───────────────────────────┤
              │ m_name  m_hp              │
              │ m_maxHp m_attack          │
              ├───────────────────────────┤
              │ GetName()   TakeDamage()  │
              │ PrintStatus()             │
              └───────────────────────────┘
                    ▲               ▲
                    │               │
        ┌───────────────┐       ┌───────────────┐
        │    Warrior    │       │     Mage      │
        ├───────────────┤       ├───────────────┤
        │ m_rage        │       │ m_mp          │
        ├───────────────┤       ├───────────────┤
        │ Slash()       │       │ Fireball()    │
        └───────────────┘       └───────────────┘
```

| 용어 | 뜻 | 예 |
|---|---|---|
| 기반 클래스 | 공통 멤버를 물려주는 클래스 | `Character` |
| 파생 클래스 | 기반 클래스를 물려받고 자기 멤버를 더한 클래스 | `Warrior`, `Mage` |
| 상속 | 파생 클래스가 기반 클래스의 멤버를 모두 물려받는 것 | `class Warrior : public Character` |

파생 클래스에 적는 것은 기반 클래스와 **다른 부분**뿐입니다. 13-1에서 스무 줄이 넘던 `Mage`가 생성자, `Fireball`, `m_mp`만 남았습니다. 궁수 `Archer`를 추가할 때도 화살 수와 `Shoot`만 적으면 됩니다.

### 13-3 파생 객체의 모양

`Warrior` 객체가 `Character`의 멤버 변수를 물려받았다면, 그 변수들은 메모리 어디에 있을까요. `sizeof`로 크기부터 확인합니다. 바이트 수를 세기 쉽도록 멤버를 `int`만으로 줄인 클래스를 씁니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
private:
    int m_hp = 100;
    int m_maxHp = 100;
    int m_attack = 10;
};

class Warrior : public Character
{
private:
    int m_rage = 0;
};

class Mage : public Character
{
private:
    int m_mp = 50;
    int m_maxMp = 50;
};

int main()
{
    cout << "sizeof(Character): " << sizeof(Character) << endl;
    cout << "sizeof(Warrior)  : " << sizeof(Warrior) << endl;
    cout << "sizeof(Mage)     : " << sizeof(Mage) << endl;
    return 0;
}
```

**실행 결과**

```text
sizeof(Character): 12
sizeof(Warrior)  : 16
sizeof(Mage)     : 20
```

- `Character`는 `int` 세 개이므로 12바이트입니다.
- `Warrior`는 16바이트입니다. `Character`의 12바이트에 자기 멤버 `m_rage` 4바이트를 더한 값입니다.
- `Mage`는 20바이트입니다. `Character`의 12바이트에 `int` 두 개 8바이트를 더한 값입니다.

파생 객체의 크기는 기반 클래스의 크기에 파생 클래스가 추가한 멤버의 크기를 더한 것입니다. 상속은 멤버를 "빌려 쓰는" 것이 아니라, 파생 객체 안에 기반 클래스의 멤버 변수가 실제로 한 벌 들어가는 것입니다.

들어가는 순서도 정해져 있습니다. 주소를 출력해 확인합니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    void PrintBaseAddress() const
    {
        cout << "Character 부분의 주소: " << this << endl;
    }

private:
    int m_hp = 100;
    int m_maxHp = 100;
    int m_attack = 10;
};

class Warrior : public Character
{
public:
    void PrintRageAddress() const
    {
        cout << "m_rage의 주소        : " << &m_rage << endl;
    }

private:
    int m_rage = 0;
};

int main()
{
    Warrior arin;

    cout << "arin의 주소          : " << &arin << endl;
    arin.PrintBaseAddress();
    arin.PrintRageAddress();
    return 0;
}
```

**실행 결과(한 예)**

```text
arin의 주소          : 0000001DE32FFE80
Character 부분의 주소: 0000001DE32FFE80
m_rage의 주소        : 0000001DE32FFE8C
```

- `PrintBaseAddress`는 `Character`의 멤버 함수이므로 그 안의 `this`는 `arin` 안에 있는 `Character` 부분을 가리킵니다. 이 주소가 `arin`의 주소와 같습니다. `Character` 부분이 객체의 맨 앞에 있다는 뜻입니다.
- `m_rage`의 주소는 `arin`의 주소보다 16진수로 C, 곧 12만큼 큽니다. `Character` 부분 12바이트가 끝난 바로 뒤에 `m_rage`가 있습니다.

```text
Warrior 객체 arin (16바이트)

 arin의 주소
   │
   ▼
   ┌──────────┬──────────┬──────────┬──────────┐
   │  m_hp    │ m_maxHp  │ m_attack │  m_rage  │
   └──────────┴──────────┴──────────┴──────────┘
   ◀──────── Character 부분 ────────▶◀─ Warrior ─▶
             12바이트                  4바이트
```

`Warrior` 객체는 **온전한 `Character` 하나를 앞에 품고, 그 뒤에 자기 멤버를 붙인 모양**입니다. 이 모양은 뒤에서 세 번 다시 쓰입니다. 생성자가 기반 부분부터 만드는 이유(13-7), `Warrior`의 주소를 `Character*`에 담을 수 있는 이유(13-12), 객체를 복사할 때 뒷부분이 잘려 나가는 이유(13-14)가 모두 이 그림에서 나옵니다.

### 13-4 `private` 멤버와 파생 클래스

`Warrior` 객체 안에 `m_attack`이 들어 있으니 `Warrior`의 멤버 함수에서 `m_attack`을 써도 될 것 같습니다. 베기의 피해량을 공격력과 분노의 합으로 계산해 봅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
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
        : Character(name, 150, 20), m_rage(0)
    {
    }

    int Slash()
    {
        m_rage += 10;
        return m_attack + m_rage;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");
    cout << arin.Slash() << endl;
    return 0;
}
```

**오류 메시지**

```text
main.cpp(31): error C2248: 'Character::m_attack': private 멤버('Character' 클래스에서 선언)에 액세스할 수 없습니다.
```

Chapter 11에서 `main`이 `private` 멤버를 건드릴 때 본 오류 C2248이 그대로 나옵니다. `private`은 "**그 클래스의** 멤버 함수만 쓸 수 있다"는 뜻이고, `Slash`는 `Character`의 멤버 함수가 아니라 `Warrior`의 멤버 함수입니다. 파생 클래스라고 해서 예외가 되지 않습니다.

| 질문 | 답 |
|---|---|
| `Warrior` 객체 안에 `m_attack`이 있는가 | 있습니다. 13-3의 그림대로 `Character` 부분에 들어 있습니다. |
| `Warrior`의 멤버 함수가 `m_attack`이라는 이름을 쓸 수 있는가 | 없습니다. `Character`의 `private` 멤버이기 때문입니다. |

들어 있는 것과 이름을 쓸 수 있는 것은 별개입니다. 파생 클래스는 기반 클래스가 열어 둔 `public` 멤버 함수를 거쳐 값을 읽고 바꿉니다. `Character`에 getter `GetAttack`을 두고 `Slash`가 그것을 부르게 고칩니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    string GetName() const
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

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(0)
    {
    }

    int Slash()
    {
        m_rage += 10;
        int damage = GetAttack() + m_rage;
        cout << GetName() << "의 베기! " << damage << " 피해" << endl;
        return damage;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");
    Warrior dummy("Dummy");

    dummy.TakeDamage(arin.Slash());
    dummy.PrintStatus();

    dummy.TakeDamage(arin.Slash());
    dummy.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin의 베기! 30 피해
Dummy HP 120/150
Arin의 베기! 40 피해
Dummy HP 80/150
```

- `GetAttack()`은 `Character`의 `public` 멤버 함수이므로 `Warrior` 안에서 부를 수 있습니다. `Character`의 멤버 함수인 `GetAttack`은 `m_attack`을 읽을 수 있습니다.
- 첫 번째 베기는 공격력 20에 분노 10을 더한 30, 두 번째는 분노가 20이 되어 40입니다.
- `Warrior`는 `m_hp`를 직접 바꾸지 못하므로 HP가 0 아래로 내려가는 상태를 만들 방법이 없습니다. "0 ≤ HP ≤ 최대 HP"라는 약속은 여전히 `Character` 한 곳이 지킵니다.

### 13-5 `protected`

기반 클래스의 멤버 가운데에는 바깥에는 감추되 파생 클래스에는 열어 주고 싶은 것이 있습니다. 이때 쓰는 세 번째 접근 지정자가 `protected`입니다.

- `protected` 멤버는 **그 클래스와 파생 클래스의 멤버 함수**에서 쓸 수 있습니다.
- `main` 같은 클래스 바깥에서는 `private`처럼 쓸 수 없습니다.

전사에게 체력 100을 분노 50으로 바꾸는 기술 `Berserk`를 추가합니다. `m_hp`와 `m_maxHp`를 `protected`로 옮기면 `Warrior`에서 `m_hp`를 직접 바꿀 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_hp(hp), m_maxHp(hp), m_name(name), m_attack(attack)
    {
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

protected:
    int m_hp;
    int m_maxHp;

private:
    string m_name;
    int m_attack;
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(0)
    {
    }

    void Berserk()
    {
        m_hp -= 100;
        m_rage += 50;
        cout << "광폭화! 분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");
    arin.PrintStatus();

    arin.Berserk();
    arin.PrintStatus();

    arin.Berserk();
    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 150/150
광폭화! 분노 50
Arin HP 50/150
광폭화! 분노 100
Arin HP -50/150
```

- `Berserk` 안의 `m_hp -= 100;`이 컴파일됩니다. `m_hp`가 `protected`이고 `Warrior`가 `Character`의 파생 클래스이기 때문입니다.
- 첫 번째 광폭화 뒤 `Arin HP 50/150`까지는 의도한 대로입니다.
- 두 번째 광폭화 뒤에는 `Arin HP -50/150`이 됩니다. 이 문제는 아래에서 다시 다룹니다.

바깥에서는 여전히 막혀 있습니다. `main`에서 `m_hp`를 직접 바꾸려 하면 오류입니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
protected:
    int m_hp = 150;
};

class Warrior : public Character
{
};

int main()
{
    Warrior arin;
    arin.m_hp = 9999;
    return 0;
}
```

**오류 메시지**

```text
main.cpp(17): error C2248: 'Character::m_hp': protected 멤버('Character' 클래스에서 선언)에 액세스할 수 없습니다.
```

오류 번호는 `private`일 때와 같은 C2248이고, 메시지의 `private 멤버`가 `protected 멤버`로 바뀌었습니다.

**`protected` 멤버 변수의 대가**

`Arin HP -50/150`은 13-1에서 본 것과 같은 종류의 버그입니다. `Character::TakeDamage`를 아무리 꼼꼼히 만들어도, `m_hp`가 `protected`이면 파생 클래스의 모든 멤버 함수가 검사 없이 `m_hp`를 바꿀 수 있습니다. 파생 클래스가 열 개면 "0 ≤ HP ≤ 최대 HP"를 깨뜨릴 수 있는 곳도 열 군데로 늘어납니다. `private`으로 얻은 "값을 바꾸는 코드는 이 클래스 안에만 있다"는 보장이 사라집니다.

그래서 이 과정은 다음 규칙을 씁니다.

- 멤버 변수는 `private`으로 둡니다.
- 파생 클래스에만 열어 줄 기능은 **`protected` 멤버 함수**로 만듭니다. 값의 범위 검사는 그 함수 안에서 합니다.

`m_hp`를 다시 `private`으로 돌리고, 범위를 지키며 HP를 바꾸는 `protected` 함수 `SetHp`를 둡니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    int GetHp() const
    {
        return m_hp;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

protected:
    void SetHp(int hp)
    {
        m_hp = hp;
        if (m_hp < 0)
        {
            m_hp = 0;
        }
        if (m_hp > m_maxHp)
        {
            m_hp = m_maxHp;
        }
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
        : Character(name, 150, 20), m_rage(0)
    {
    }

    void Berserk()
    {
        SetHp(GetHp() - 100);
        m_rage += 50;
        cout << "광폭화! 분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");
    arin.PrintStatus();

    arin.Berserk();
    arin.PrintStatus();

    arin.Berserk();
    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 150/150
광폭화! 분노 50
Arin HP 50/150
광폭화! 분노 100
Arin HP 0/150
```

- `Berserk`는 `m_hp`를 직접 만지지 않고 `SetHp`에 맡깁니다. `SetHp`가 0 아래로 내려간 값을 0으로 바꾸므로 두 번째 광폭화 뒤에도 `Arin HP 0/150`입니다.
- `SetHp`는 `protected`이므로 `main`에서 `arin.SetHp(9999);`라고 쓰면 오류 C2248입니다. 바깥에서는 `TakeDamage`처럼 뜻이 분명한 `public` 함수만 쓰게 됩니다.
- HP의 범위를 지키는 코드는 다시 `Character` 한 곳에만 있습니다.

| 방법 | 파생 클래스가 할 수 있는 일 | 범위 검사 |
|---|---|---|
| `protected` 멤버 변수 | 값을 마음대로 읽고 바꿈 | 파생 클래스마다 직접 해야 함 |
| `private` 멤버 변수 + `protected` 멤버 함수 | 함수가 허락한 방식으로만 바꿈 | 기반 클래스 한 곳에서 함 |

### 13-6 접근 범위 표

접근 지정자 세 개와 접근하는 위치 세 곳을 표 하나로 정리합니다.

| 멤버의 접근 지정자 | 같은 클래스의 멤버 함수 | 파생 클래스의 멤버 함수 | 클래스 바깥 |
|---|---|---|---|
| `public` | 가능 | 가능 | 가능 |
| `protected` | 가능 | 가능 | 불가 |
| `private` | 가능 | 불가 | 불가 |

아래로 갈수록 좁아집니다. `public`은 모두에게, `protected`는 집안에만, `private`은 자기 자신에게만 열려 있습니다.

표의 아홉 칸을 프로그램 하나로 확인합니다. 세 지정자를 비교하기 위해 멤버 변수 세 개를 일부러 서로 다른 지정자 아래에 두었습니다. 불가인 세 칸은 주석으로 막아 두었습니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    int m_level = 1;

    void Train()
    {
        m_level++;         // 같은 클래스, public: 가능
        m_hp += 10;        // 같은 클래스, protected: 가능
        m_gold -= 100;     // 같은 클래스, private: 가능
    }

    void Print() const
    {
        cout << "레벨 " << m_level << ", HP " << m_hp << ", 골드 " << m_gold << endl;
    }

protected:
    int m_hp = 100;

private:
    int m_gold = 500;
};

class Warrior : public Character
{
public:
    void Rest()
    {
        m_level++;         // 파생 클래스, public: 가능
        m_hp += 50;        // 파생 클래스, protected: 가능
        // m_gold -= 10;   // 파생 클래스, private: 불가
    }
};

int main()
{
    Warrior arin;

    arin.Train();
    arin.Rest();

    arin.m_level = 10;     // 바깥, public: 가능
    // arin.m_hp = 999;    // 바깥, protected: 불가
    // arin.m_gold = 0;    // 바깥, private: 불가

    arin.Print();
    return 0;
}
```

**실행 결과**

```text
레벨 10, HP 160, 골드 400
```

- 레벨은 `Train`에서 2, `Rest`에서 3이 된 뒤 `main`에서 10으로 바뀝니다.
- HP는 `Train`에서 110, `Rest`에서 160이 됩니다.
- 골드는 `Train`에서만 바뀌어 400입니다.

주석을 하나씩 풀면 다음 오류가 납니다.

| 주석을 푼 줄 | 오류 메시지 |
|---|---|
| `m_gold -= 10;` | `error C2248: 'Character::m_gold': private 멤버('Character' 클래스에서 선언)에 액세스할 수 없습니다.` |
| `arin.m_hp = 999;` | `error C2248: 'Character::m_hp': protected 멤버('Character' 클래스에서 선언)에 액세스할 수 없습니다.` |
| `arin.m_gold = 0;` | `error C2248: 'Character::m_gold': private 멤버('Character' 클래스에서 선언)에 액세스할 수 없습니다.` |

접근 지정자는 **클래스 단위**로 적용됩니다. `Warrior::Rest` 안에서 `m_hp`를 쓸 수 있는 것은 `arin` 자신의 `m_hp`여서가 아니라 `Rest`가 파생 클래스의 멤버 함수여서입니다.

### 13-7 생성 순서와 기반 생성자 호출

파생 객체는 기반 부분과 파생 부분으로 이루어져 있으므로, 객체 하나를 만들 때 생성자가 두 개 실행됩니다. 순서는 정해져 있습니다. **기반 클래스의 생성자가 먼저**, 파생 클래스의 생성자가 그다음입니다. 생성자에 로그를 넣어 확인합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
        cout << "Character 생성자: " << m_name << endl;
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

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(0)
    {
        cout << "Warrior 생성자: 분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

int main()
{
    cout << "만들기 전" << endl;
    Warrior arin("Arin");
    cout << "만든 뒤" << endl;

    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
만들기 전
Character 생성자: Arin
Warrior 생성자: 분노 0
만든 뒤
Arin HP 150/150
```

`Warrior arin("Arin");` 한 줄이 실행되는 순서는 다음과 같습니다.

```text
Warrior arin("Arin");
   │
   │ ① Warrior 생성자의 초기화 목록에서 Character(name, 150, 20) 호출
   │      ├─ Character의 멤버 m_name, m_hp, m_maxHp, m_attack 초기화
   │      └─ Character 생성자 본문 실행   → "Character 생성자: Arin"
   │ ② Warrior의 멤버 m_rage 초기화
   │ ③ Warrior 생성자 본문 실행           → "Warrior 생성자: 분노 0"
   ▼
 완성된 Warrior 객체
```

기반 부분이 먼저 만들어지는 까닭은 파생 클래스의 생성자가 기반 부분을 쓸 수 있어야 하기 때문입니다. `Warrior` 생성자 본문에서 `GetName()`을 부른다면 그때 `m_name`은 이미 채워져 있어야 합니다. 집을 지을 때 1층을 올린 다음 2층을 올리는 것과 같습니다.

**기반 생성자를 부르는 문법**

파생 클래스 생성자의 멤버 초기화 목록 맨 앞에 `기반클래스이름(인자)`를 적습니다.

```cpp
Warrior(const string& name)
    : Character(name, 150, 20), m_rage(0)
{
}
```

- `Character(name, 150, 20)`은 `Character`의 생성자 가운데 인자 세 개짜리를 고르고, 거기에 넘길 값을 정합니다. 전사는 누구나 HP 150, 공격력 20으로 시작하므로 `Warrior`의 생성자는 이름만 받습니다.
- `m_rage(0)`은 Chapter 11의 멤버 초기화 목록 그대로입니다.
- 목록에 적은 순서와 상관없이 기반 생성자가 항상 먼저 실행됩니다. 읽는 사람이 헷갈리지 않도록 기반 생성자를 맨 앞에 적습니다.

**기반 생성자 호출을 빠뜨리면**

초기화 목록에서 `Character(...)`를 지우면 컴파일러는 `Character`의 기본 생성자를 대신 부르려고 합니다. `Character`에 기본 생성자가 없으면 오류입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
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
        : m_rage(0)
    {
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");
    return 0;
}
```

**오류 메시지**

```text
main.cpp(25): error C2512: 'Character': 사용할 수 있는 적절한 기본 생성자가 없습니다.
```

Chapter 11에서 `Player p;`를 쓸 때 본 오류 C2512입니다. 그때는 객체를 만드는 줄에서 났고, 지금은 `Warrior` 생성자의 초기화 목록이 있는 줄에서 납니다. 오류 메시지가 `'Warrior'`가 아니라 `'Character'`의 기본 생성자를 찾는다는 점을 보면 원인을 알 수 있습니다. 초기화 목록에 `Character(name, 150, 20)`을 적으면 고쳐집니다.

**기반 클래스의 멤버를 직접 초기화할 수는 없다**

"기반 생성자를 부르는 대신 `m_hp`를 직접 초기화하면 되지 않을까" 하고 다음처럼 쓰는 경우가 있습니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    Character()
        : m_hp(100)
    {
    }

protected:
    int m_hp;
};

class Warrior : public Character
{
public:
    Warrior()
        : m_hp(150), m_rage(0)
    {
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin;
    return 0;
}
```

**오류 메시지**

```text
main.cpp(20): error C2614: 'Warrior': 멤버 초기화가 잘못되었습니다. 'm_hp'이(가) 기본 또는 멤버가 아닙니다.
```

`m_hp`가 `protected`여도 마찬가지입니다. 파생 클래스의 초기화 목록에 적을 수 있는 것은 **기반 클래스의 생성자**와 **자기가 추가한 멤버**뿐입니다. 기반 부분을 초기화하는 일은 기반 클래스의 생성자만 합니다.

**기반 생성자 고르기**

기반 클래스에 생성자가 여러 개 있으면, 파생 클래스의 생성자마다 어느 것을 부를지 고를 수 있습니다. 아무것도 적지 않으면 기본 생성자가 불립니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character()
        : m_name("이름 없음"), m_hp(100), m_maxHp(100), m_attack(10)
    {
        cout << "Character 기본 생성자" << endl;
    }

    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
        cout << "Character 생성자: 인자 3개" << endl;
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

class Warrior : public Character
{
public:
    Warrior()
        : m_rage(0)
    {
        cout << "Warrior 기본 생성자" << endl;
    }

    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(0)
    {
        cout << "Warrior 생성자: 이름" << endl;
    }

private:
    int m_rage;
};

int main()
{
    Warrior nobody;
    nobody.PrintStatus();

    cout << endl;

    Warrior arin("Arin");
    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Character 기본 생성자
Warrior 기본 생성자
이름 없음 HP 100/100

Character 생성자: 인자 3개
Warrior 생성자: 이름
Arin HP 150/150
```

- `Warrior nobody;`는 `Warrior()`를 부릅니다. 이 생성자의 초기화 목록에는 기반 생성자가 없으므로 `Character()`가 자동으로 먼저 실행됩니다.
- `Warrior arin("Arin");`은 `Warrior(const string&)`를 부르고, 이 생성자는 `Character(name, 150, 20)`을 골랐습니다.

| 파생 생성자의 초기화 목록 | 실행되는 기반 생성자 |
|---|---|
| `: Character(name, 150, 20), m_rage(0)` | 인자가 맞는 `Character(const string&, int, int)` |
| `: m_rage(0)` | 기본 생성자 `Character()` |
| `: m_rage(0)`인데 기반에 기본 생성자가 없음 | 오류 C2512 |

### 13-8 소멸 순서

객체가 사라질 때는 생성의 **반대 순서**로 소멸자가 실행됩니다. 파생 클래스의 소멸자가 먼저, 기반 클래스의 소멸자가 나중입니다.

상속은 여러 단계로 이어질 수 있습니다. `Character`를 상속한 `Monster`, `Monster`를 상속한 `Dragon`으로 세 단계 사슬을 만들고 생성자와 소멸자에 모두 로그를 넣습니다.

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
        cout << "  Character 생성: " << m_name << endl;
    }

    ~Character()
    {
        cout << "  Character 소멸: " << m_name << endl;
    }

    string GetName() const
    {
        return m_name;
    }

private:
    string m_name;
};

class Monster : public Character
{
public:
    Monster(const string& name, int exp)
        : Character(name), m_exp(exp)
    {
        cout << "  Monster 생성: 경험치 " << m_exp << endl;
    }

    ~Monster()
    {
        cout << "  Monster 소멸: 경험치 " << m_exp << endl;
    }

private:
    int m_exp;
};

class Dragon : public Monster
{
public:
    Dragon()
        : Monster("Dragon", 500), m_fire(3)
    {
        cout << "  Dragon 생성: 브레스 " << m_fire << "회" << endl;
    }

    ~Dragon()
    {
        cout << "  Dragon 소멸: " << GetName() << "의 불꽃이 꺼집니다" << endl;
    }

private:
    int m_fire;
};

int main()
{
    cout << "블록 시작" << endl;
    {
        Dragon boss;
        cout << "전투 중" << endl;
    }
    cout << "블록 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
블록 시작
  Character 생성: Dragon
  Monster 생성: 경험치 500
  Dragon 생성: 브레스 3회
전투 중
  Dragon 소멸: Dragon의 불꽃이 꺼집니다
  Monster 소멸: 경험치 500
  Character 소멸: Dragon
블록 끝
```

- 생성은 `Character` → `Monster` → `Dragon` 순서입니다. `Dragon` 생성자가 `Monster(...)`를 부르고, `Monster` 생성자가 다시 `Character(name)`을 부르므로 가장 위의 기반 클래스부터 차례로 만들어집니다.
- 블록이 끝나 `boss`의 수명이 끝나면 `Dragon` → `Monster` → `Character` 순서로 소멸자가 실행됩니다. 소멸자는 이어서 부르는 코드를 적지 않아도 기반 클래스의 것까지 자동으로 실행됩니다.
- `~Dragon()` 안에서 `GetName()`을 불러 이름을 출력했습니다. `Dragon`의 소멸자가 실행되는 동안 `Character` 부분은 아직 살아 있기 때문에 가능합니다.

```text
생성                         소멸
① Character 부분             ③ Character 부분
② Monster 부분               ② Monster 부분
③ Dragon 부분                ① Dragon 부분
   ① → ② → ③ 순서로 쌓음         ① → ② → ③ 순서로 헐어 냄
```

순서가 반대인 이유도 생성 때와 같습니다. 파생 클래스의 소멸자는 기반 부분을 쓸 수 있어야 하므로, 기반 부분은 가장 마지막에 정리됩니다. 2층을 먼저 헐고 1층을 허는 것과 같습니다.

`new`로 만든 객체와 `unique_ptr`가 관리하는 객체도 같은 순서를 따릅니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Monster
{
public:
    Monster(const string& name)
        : m_name(name)
    {
        cout << "Monster 생성: " << m_name << endl;
    }

    ~Monster()
    {
        cout << "Monster 소멸: " << m_name << endl;
    }

private:
    string m_name;
};

class Slime : public Monster
{
public:
    Slime()
        : Monster("Slime")
    {
        cout << "Slime 생성" << endl;
    }

    ~Slime()
    {
        cout << "Slime 소멸" << endl;
    }
};

int main()
{
    Slime* first = new Slime();
    cout << "--- delete" << endl;
    delete first;

    cout << "--- unique_ptr" << endl;
    unique_ptr<Slime> second = make_unique<Slime>();
    cout << "--- main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
Monster 생성: Slime
Slime 생성
--- delete
Slime 소멸
Monster 소멸: Slime
--- unique_ptr
Monster 생성: Slime
Slime 생성
--- main 끝
Slime 소멸
Monster 소멸: Slime
```

- `delete first;`에서 `Slime` 소멸자, `Monster` 소멸자가 차례로 실행됩니다.
- `second`는 `main`이 끝날 때 `unique_ptr`가 객체를 지우면서 같은 순서로 소멸자가 실행됩니다.

이 예제의 포인터는 둘 다 `Slime`을 가리키는 `Slime*`와 `unique_ptr<Slime>`입니다. 기반 포인터로 파생 객체를 `delete`할 때 필요한 가상 소멸자는 Chapter 14에서 다룹니다.

### 13-9 같은 이름의 함수 다시 만들기

`Character::PrintStatus`는 이름과 HP만 출력합니다. 전사는 분노도 함께 보여 주고 싶습니다. 파생 클래스에 기반 클래스의 함수와 **같은 이름의 함수**를 만들 수 있습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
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

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(30)
    {
    }

    void PrintStatus() const
    {
        cout << "분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");
    arin.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
분노 30
```

`Arin HP 150/150`이 나오지 않습니다. `arin.PrintStatus()`는 `Warrior::PrintStatus`만 실행했습니다.

컴파일러는 `arin.PrintStatus()`를 보면 `arin`의 타입인 `Warrior`에서 먼저 `PrintStatus`라는 이름을 찾습니다. 거기서 찾으면 기반 클래스는 보지 않습니다. 파생 클래스의 이름이 기반 클래스의 같은 이름을 가려 보이지 않게 만드는 것을 **이름 가리기**라고 합니다.

```text
arin.PrintStatus()   // arin의 타입은 Warrior

  ① Warrior 안에서 PrintStatus를 찾음  → 있음: 이것을 호출하고 끝
  ② Warrior에 없을 때만 Character 안에서 찾음
```

13-2에서 `arin.PrintStatus()`가 `Character`의 함수를 부른 것은 ②의 경우였습니다. `Warrior`에 그 이름이 없었기 때문입니다.

**기반 클래스의 함수 부르기**

가려진 함수는 사라진 것이 아닙니다. 범위 지정 연산자 `::`로 `Character::PrintStatus()`라고 클래스를 밝혀 적으면 부를 수 있습니다. 이름과 HP를 출력하는 일은 기반 클래스의 함수에 맡기고, 파생 클래스는 분노 한 줄만 덧붙입니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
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

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(30)
    {
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");

    cout << "[arin.PrintStatus()]" << endl;
    arin.PrintStatus();

    cout << "[arin.Character::PrintStatus()]" << endl;
    arin.Character::PrintStatus();
    return 0;
}
```

**실행 결과**

```text
[arin.PrintStatus()]
Arin HP 150/150
  분노 30
[arin.Character::PrintStatus()]
Arin HP 150/150
```

- `Warrior::PrintStatus`의 첫 줄 `Character::PrintStatus();`가 `Arin HP 150/150`을 출력하고, 다음 줄이 분노를 덧붙입니다.
- 나중에 상태 줄의 모양을 `Arin [HP 150/150]`으로 바꾸고 싶으면 `Character::PrintStatus`만 고치면 됩니다. 모든 직업의 출력이 함께 바뀝니다.
- `arin.Character::PrintStatus()`처럼 객체 바깥에서도 클래스를 밝혀 기반 클래스의 함수를 부를 수 있습니다. 자주 쓰는 문법은 아닙니다.

**자주 하는 실수: `Character::`를 빼먹기**

기반 클래스의 함수를 부르려다 `Character::`를 빼먹으면 다음처럼 됩니다.

```cpp
void PrintStatus() const
{
    PrintStatus();
    cout << "  분노 " << m_rage << endl;
}
```

`Warrior` 안에서 `PrintStatus`라는 이름은 `Warrior::PrintStatus`, 곧 자기 자신입니다. 함수가 자기 자신을 끝없이 다시 부릅니다. Visual Studio는 빌드할 때 다음 경고를 냅니다.

```text
warning C4717: 'Warrior::PrintStatus': 모든 제어 경로에서 재귀적입니다. 함수로 인해 런타임 스택 오버플로가 발생합니다.
```

경고를 무시하고 실행하면 아무것도 출력하지 못한 채 스택이 가득 차서 프로그램이 종료 코드 -1073741571로 끝납니다. 이 경고가 보이면 기반 클래스 이름과 `::`가 빠졌는지 확인합니다.

**매개변수가 달라도 가려진다**

이름 가리기는 **이름**만 보고 일어납니다. 매개변수가 달라도 가려집니다. `Character`에 `Heal(int amount)`가 있는데 `Warrior`에 매개변수 없는 `Heal()`을 만들면, `Warrior` 객체로는 `Heal(30)`을 부를 수 없게 됩니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    void Heal(int amount)
    {
        m_hp += amount;
        cout << amount << " 회복, HP " << m_hp << endl;
    }

private:
    int m_hp = 50;
};

class Warrior : public Character
{
public:
    void Heal()
    {
        cout << "분노 " << m_rage << "을 모두 써서 회복합니다" << endl;
        Character::Heal(m_rage);
        m_rage = 0;
    }

private:
    int m_rage = 40;
};

int main()
{
    Warrior arin;
    arin.Heal();
    arin.Heal(30);
    return 0;
}
```

**오류 메시지**

```text
main.cpp(35): error C2660: 'Warrior::Heal': 함수는 1개의 인수를 사용하지 않습니다.
```

Chapter 08의 함수 오버로딩은 **같은 범위**에 있는 같은 이름의 함수들 사이에서만 이루어집니다. `Heal()`은 `Warrior` 안에, `Heal(int)`는 `Character` 안에 있으므로 둘은 오버로딩 관계가 아닙니다. 컴파일러는 `Warrior`에서 `Heal`이라는 이름을 찾은 순간 탐색을 멈추고, 거기 있는 `Heal()`에 인자 1개를 넘길 수 없다고 알립니다.

기반 클래스의 `Heal`도 함께 쓰려면 파생 클래스 안에 `using Character::Heal;` 한 줄을 적습니다. 가려진 기반 클래스의 이름을 파생 클래스의 범위로 다시 꺼내 오는 선언입니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    void Heal(int amount)
    {
        m_hp += amount;
        cout << amount << " 회복, HP " << m_hp << endl;
    }

private:
    int m_hp = 50;
};

class Warrior : public Character
{
public:
    using Character::Heal;

    void Heal()
    {
        cout << "분노 " << m_rage << "을 모두 써서 회복합니다" << endl;
        Character::Heal(m_rage);
        m_rage = 0;
    }

private:
    int m_rage = 40;
};

int main()
{
    Warrior arin;
    arin.Heal();
    arin.Heal(30);
    return 0;
}
```

**실행 결과**

```text
분노 40을 모두 써서 회복합니다
40 회복, HP 90
30 회복, HP 120
```

| 상황 | 결과 |
|---|---|
| 파생 클래스에 그 이름이 없음 | 기반 클래스의 함수가 불림 |
| 파생 클래스에 같은 이름의 함수가 있음 | 파생 클래스의 함수만 보임. 기반 클래스의 같은 이름은 매개변수와 상관없이 모두 가려짐 |
| 가려진 함수를 파생 클래스 안에서 부르기 | `Character::Heal(30);` |
| 가려진 함수를 다시 보이게 하기 | 파생 클래스 안에 `using Character::Heal;` |

### 13-10 is-a와 has-a

상속으로 코드를 줄일 수 있다고 해서 겹치는 코드가 보일 때마다 상속을 쓰면 안 됩니다. 상속은 두 클래스가 **is-a 관계**일 때만 씁니다.

- **is-a 관계**: "A는 B의 한 종류이다". 전사는 캐릭터의 한 종류입니다. 드래곤은 몬스터의 한 종류입니다. → **상속**
- **has-a 관계**: "A는 B를 가지고 있다". 플레이어는 인벤토리를 가지고 있습니다. 캐릭터는 무기를 가지고 있습니다. → **멤버 변수**

has-a 관계를 클래스로 옮길 때는 B 타입의 객체를 A의 멤버 변수로 둡니다. 이렇게 다른 클래스의 객체를 멤버로 품는 것을 **포함**이라고 합니다.

인벤토리 클래스가 이미 있다고 합시다.

```cpp
class Inventory
{
public:
    void Add(const string& item)
    {
        m_items.push_back(item);
    }

    void Clear()
    {
        m_items.clear();
    }

    void Print() const
    {
        for (const string& item : m_items)
        {
            cout << "  - " << item << endl;
        }
    }

private:
    vector<string> m_items;
};
```

플레이어에게 아이템을 담는 기능이 필요하니 `Inventory`를 상속하면 `Add`와 `Print`를 공짜로 얻습니다.

```cpp
class Player : public Inventory     // 잘못된 설계
{
};
```

컴파일도 되고 `hero.Add("Potion");`도 동작합니다. 하지만 이 코드는 "플레이어는 인벤토리의 한 종류이다"라고 선언한 것입니다. 그 결과 다음 문제가 따라옵니다.

- `Inventory`의 `public` 함수가 전부 `Player`의 함수가 됩니다. `hero.Clear();`는 플레이어를 비운다는 뜻이 되어 버립니다.
- 플레이어에게 가방과 창고처럼 인벤토리가 둘 필요해지면 방법이 없습니다. 같은 클래스를 두 번 상속할 수는 없습니다.
- `Inventory`를 고치면 `Player`를 쓰는 모든 코드가 영향을 받습니다. `Add`의 이름을 `Put`으로 바꾸면 `hero.Add(...)`를 쓴 곳이 전부 깨집니다.

"플레이어는 캐릭터이고, 인벤토리를 가진다"를 그대로 옮기면 `Character`는 상속하고 `Inventory`는 멤버로 포함합니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Inventory
{
public:
    void Add(const string& item)
    {
        m_items.push_back(item);
    }

    int GetCount() const
    {
        return static_cast<int>(m_items.size());
    }

    void Print() const
    {
        for (const string& item : m_items)
        {
            cout << "  - " << item << endl;
        }
    }

private:
    vector<string> m_items;
};

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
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

class Player : public Character
{
public:
    Player(const string& name)
        : Character(name, 120, 15)
    {
    }

    void PickUp(const string& item)
    {
        m_bag.Add(item);
        cout << item << " 획득" << endl;
    }

    void Store(const string& item)
    {
        m_storage.Add(item);
        cout << item << " 보관" << endl;
    }

    void PrintAll() const
    {
        PrintStatus();
        cout << " 가방 " << m_bag.GetCount() << "개" << endl;
        m_bag.Print();
        cout << " 창고 " << m_storage.GetCount() << "개" << endl;
        m_storage.Print();
    }

private:
    Inventory m_bag;
    Inventory m_storage;
};

int main()
{
    Player hero("Arin");

    hero.PickUp("Potion");
    hero.PickUp("Sword");
    hero.Store("Shield");

    hero.PrintAll();
    return 0;
}
```

**실행 결과**

```text
Potion 획득
Sword 획득
Shield 보관
Arin HP 120/120
 가방 2개
  - Potion
  - Sword
 창고 1개
  - Shield
```

- `Player`는 `Character`를 상속했으므로 `PrintStatus`를 물려받았습니다. 플레이어는 캐릭터의 한 종류이기 때문입니다.
- `Player`는 `Inventory` 객체 두 개를 멤버로 가집니다. 가방과 창고를 따로 둘 수 있습니다.
- 바깥에서는 `hero.PickUp("Potion")`처럼 `Player`가 내놓은 함수만 쓸 수 있습니다. 인벤토리를 통째로 비우는 함수는 `Player`가 내놓지 않았으므로 `main`에서 부를 수 없습니다.
- `m_bag.Add(item)`처럼 포함한 객체의 `public` 함수를 불러 일을 맡깁니다. `Player`의 멤버 함수라도 `Inventory`의 `private` 멤버 `m_items`는 직접 쓸 수 없습니다.

```text
          Character                    Player 객체
              ▲                 ┌──────────────────────────┐
              │ is-a            │ Character 부분           │
              │                 │   m_name, m_hp, ...      │
           Player ───────────▶  ├──────────────────────────┤
                    has-a       │ m_bag     : Inventory    │
                  Inventory     │ m_storage : Inventory    │
                                └──────────────────────────┘
```

상속할지 포함할지 헷갈리면 "A는 B의 한 종류인가?"라고 소리 내어 물어봅니다.

| A와 B | "A는 B의 한 종류인가?" | 관계 | 코드 |
|---|---|---|---|
| `Warrior`와 `Character` | 예 | is-a | `class Warrior : public Character` |
| `Dragon`과 `Monster` | 예 | is-a | `class Dragon : public Monster` |
| `Potion`과 `Item` | 예 | is-a | `class Potion : public Item` |
| `Player`와 `Inventory` | 아니요. 가지고 있습니다 | has-a | `Inventory m_bag;` |
| `Character`와 `Weapon` | 아니요. 가지고 있습니다 | has-a | `Weapon m_weapon;` |
| `Party`와 `Character` | 아니요. 여럿을 가지고 있습니다 | has-a | `vector<Character*> m_members;` |

질문의 답이 "예"일 때만 상속합니다. 코드가 비슷해 보인다는 것만으로는 상속의 이유가 되지 않습니다. 포함을 써서 클래스를 설계하는 방법은 Chapter 15에서 이어서 다룹니다.

### 13-11 여러 단계 상속과 파일 나누기

Chapter 11에서 클래스 하나를 `Player.h`와 `Player.cpp`로 나눴습니다. 상속 관계의 클래스들도 클래스마다 헤더 파일과 소스 파일을 하나씩 둡니다. 13-8의 `Character` → `Monster` → `Dragon` 사슬을 파일로 나눕니다.

```text
Character.h  ◀── Monster.h  ◀── Dragon.h         ◀── : #include 방향
     ▲               ▲              ▲
Character.cpp   Monster.cpp    Dragon.cpp
                     ▲              ▲
                     └── main.cpp ──┘
```

규칙은 하나입니다. **파생 클래스의 헤더는 기반 클래스의 헤더를 `#include`합니다.** `class Monster : public Character`를 컴파일하려면 컴파일러가 `Character`의 전체 모양을 알아야 합니다. 13-3의 그림처럼 `Monster` 객체 안에 `Character`가 통째로 들어가므로, `Character`의 크기와 멤버를 모르면 `Monster`의 크기도 정할 수 없습니다.

파일은 Chapter 11과 같은 방법으로 추가합니다. 프로젝트 → 새 항목 추가에서 헤더 파일과 C++ 파일을 클래스마다 하나씩 만듭니다.

```cpp
// Character.h
#pragma once
#include <string>

class Character
{
public:
    Character(const std::string& name, int hp, int attack);

    std::string GetName() const;
    bool IsAlive() const;
    void TakeDamage(int amount);
    void PrintStatus() const;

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
#include <iostream>
using namespace std;

Character::Character(const string& name, int hp, int attack)
    : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
{
}

string Character::GetName() const
{
    return m_name;
}

bool Character::IsAlive() const
{
    return m_hp > 0;
}

void Character::TakeDamage(int amount)
{
    m_hp -= amount;
    if (m_hp < 0)
    {
        m_hp = 0;
    }
}

void Character::PrintStatus() const
{
    cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
}
```

```cpp
// Monster.h
#pragma once
#include "Character.h"

class Monster : public Character
{
public:
    Monster(const std::string& name, int hp, int attack, int exp);

    int GetExp() const;
    void PrintStatus() const;

private:
    int m_exp;
};
```

```cpp
// Monster.cpp
#include "Monster.h"
#include <iostream>
using namespace std;

Monster::Monster(const string& name, int hp, int attack, int exp)
    : Character(name, hp, attack), m_exp(exp)
{
}

int Monster::GetExp() const
{
    return m_exp;
}

void Monster::PrintStatus() const
{
    Character::PrintStatus();
    cout << "  경험치 " << m_exp << endl;
}
```

```cpp
// Dragon.h
#pragma once
#include "Monster.h"

class Dragon : public Monster
{
public:
    Dragon();

    int Breath();

private:
    int m_fire;
};
```

```cpp
// Dragon.cpp
#include "Dragon.h"
#include <iostream>
using namespace std;

Dragon::Dragon()
    : Monster("Dragon", 300, 30, 500), m_fire(2)
{
}

int Dragon::Breath()
{
    if (m_fire == 0)
    {
        cout << GetName() << "의 브레스는 더 나오지 않습니다" << endl;
        return 0;
    }

    m_fire--;
    cout << GetName() << "의 브레스! 60 피해, 남은 횟수 " << m_fire << endl;
    return 60;
}
```

```cpp
// main.cpp
#include <iostream>
#include "Monster.h"
#include "Dragon.h"
using namespace std;

int main()
{
    Monster orc("Orc", 80, 12, 40);
    Dragon dragon;

    orc.PrintStatus();
    dragon.PrintStatus();

    cout << endl;

    orc.TakeDamage(dragon.Breath());
    orc.PrintStatus();

    orc.TakeDamage(dragon.Breath());
    orc.PrintStatus();

    orc.TakeDamage(dragon.Breath());

    if (!orc.IsAlive())
    {
        cout << orc.GetName() << " 쓰러짐" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Orc HP 80/80
  경험치 40
Dragon HP 300/300
  경험치 500

Dragon의 브레스! 60 피해, 남은 횟수 1
Orc HP 20/80
  경험치 40
Dragon의 브레스! 60 피해, 남은 횟수 0
Orc HP 0/80
  경험치 40
Dragon의 브레스는 더 나오지 않습니다
Orc 쓰러짐
```

- 헤더 파일에는 `using namespace std;`를 쓰지 않고 `std::string`이라고 적습니다. Chapter 11의 규칙 그대로입니다.
- `Monster.cpp`의 생성자 정의에서 기반 생성자를 부릅니다. 초기화 목록은 선언이 아니라 **정의** 쪽에 적습니다.
- `Monster::PrintStatus`는 13-9의 방법으로 `Character::PrintStatus`를 부른 뒤 경험치를 덧붙입니다. `Dragon`은 `PrintStatus`를 따로 만들지 않았으므로 `dragon.PrintStatus()`는 가장 가까운 기반 클래스인 `Monster`의 것을 부릅니다.
- `dragon.TakeDamage`, `dragon.GetName`은 두 단계 위의 `Character`에서 물려받은 것입니다. 상속은 단계를 건너 계속 이어집니다.

**`#pragma once`가 하는 일**

`main.cpp`는 `Monster.h`와 `Dragon.h`를 둘 다 포함합니다. 그런데 `Dragon.h`도 `Monster.h`를 포함하고, `Monster.h`는 `Character.h`를 포함합니다. `#include`는 파일 내용을 그 자리에 붙여 넣는 것이므로, `#pragma once`가 없으면 `main.cpp`에 클래스 정의가 두 번씩 들어옵니다.

```text
main.cpp
 ├─ #include "Monster.h"
 │     └─ #include "Character.h"     → class Character 정의 (1번째)
 │        class Monster 정의 (1번째)
 └─ #include "Dragon.h"
       └─ #include "Monster.h"
             └─ #include "Character.h"  → class Character 정의 (2번째)
                class Monster 정의 (2번째)
          class Dragon 정의
```

세 헤더에서 `#pragma once`를 지우고 빌드하면 `main.cpp`를 컴파일할 때 다음 오류가 납니다. 같은 클래스를 두 번 정의했다는 뜻이며, 이 두 줄 뒤로 여기서 비롯된 오류가 더 이어집니다.

```text
Character.h(4): error C2011: 'Character': 'class' 형식 재정의
Monster.h(4): error C2011: 'Monster': 'class' 형식 재정의
```

`#pragma once`는 "이 파일은 한 소스 파일 안에서 한 번만 포함한다"는 뜻입니다. 두 번째로 포함될 때는 내용이 통째로 건너뛰어집니다. 상속을 쓰면 헤더가 헤더를 포함하는 일이 늘어나므로, 모든 헤더의 첫 줄에 `#pragma once`를 적습니다.

### 13-12 업캐스팅

13-1의 세 번째 문제가 남아 있습니다. 모든 직업을 받는 `PrintAny` 함수입니다. 답은 13-3의 그림에 있습니다. `Warrior` 객체의 맨 앞에는 온전한 `Character`가 들어 있으므로, `Warrior` 객체의 주소는 곧 그 안에 있는 `Character`의 주소이기도 합니다. 그래서 C++은 파생 객체의 주소를 기반 클래스 포인터에 그대로 담을 수 있게 허용합니다.

```cpp
Warrior arin("Arin");
Character* c = &arin;    // Warrior* 를 Character* 에 대입
```

파생 클래스의 포인터나 참조를 기반 클래스의 포인터나 참조로 바꾸는 것을 **업캐스팅**이라고 합니다. 클래스 그림에서 아래에 있는 파생 클래스에서 위에 있는 기반 클래스 쪽으로 올라가기 때문에 붙은 이름입니다. 전사는 언제나 캐릭터이므로 이 변환은 항상 안전하고, 캐스트 연산자를 적지 않아도 자동으로 이루어집니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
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
        : Character(name, 150, 20), m_rage(0)
    {
    }

private:
    int m_rage;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90, 12), m_mp(50)
    {
    }

private:
    int m_mp;
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    Character* c = &arin;
    Character& r = bora;

    c->PrintStatus();
    r.PrintStatus();

    c->TakeDamage(30);
    r.TakeDamage(40);

    arin.PrintStatus();
    bora.PrintStatus();

    cout << boolalpha << (c == &arin) << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 150/150
Bora HP 90/90
Arin HP 120/150
Bora HP 50/90
true
```

- `Character* c = &arin;`과 `Character& r = bora;`가 캐스트 없이 컴파일됩니다. 포인터와 참조 모두 업캐스팅이 됩니다.
- `c->TakeDamage(30)` 뒤에 `arin.PrintStatus()`가 `Arin HP 120/150`을 출력합니다. `c`는 복사본이 아니라 `arin` 그 객체를 가리킵니다. `r`도 `bora`의 다른 이름입니다.
- `c == &arin`이 `true`입니다. 두 포인터는 타입만 다르고 같은 주소를 담고 있습니다.

**기반 포인터로 보이는 범위**

`Character*`로 가리키면 그 객체에서 **`Character` 부분만** 보입니다. 실제 객체가 `Warrior`여도 `Warrior`가 추가한 멤버는 쓸 수 없습니다.

```text
          Warrior 객체 arin
          ┌──────────────────────────────┬──────────┐
 c ─────▶ │ m_name m_hp m_maxHp m_attack │  m_rage  │
          └──────────────────────────────┴──────────┘
          ◀───── c로 보이는 범위 ───────▶◀─ 안 보임 ─▶
```

반대 방향인 기반 클래스 포인터를 파생 클래스 포인터에 담는 것은 자동으로 되지 않습니다. 두 가지를 한 프로그램에서 확인합니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    void PrintStatus() const
    {
        cout << "HP " << m_hp << endl;
    }

private:
    int m_hp = 100;
};

class Warrior : public Character
{
public:
    void Slash()
    {
        m_rage += 10;
        cout << "베기! 분노 " << m_rage << endl;
    }

private:
    int m_rage = 0;
};

int main()
{
    Warrior arin;
    Character* c = &arin;
    c->Slash();

    Character someone;
    Warrior* w = &someone;
    return 0;
}
```

**오류 메시지**

```text
main.cpp(33): error C2039: 'Slash': 'Character'의 멤버가 아닙니다.
main.cpp(36): error C2440: '초기화 중': 'Character *'에서 'Warrior *'(으)로 변환할 수 없습니다.
```

- 첫 번째 오류 C2039: 컴파일러는 `c`의 타입 `Character*`만 보고 쓸 수 있는 멤버를 정합니다. `Character`에는 `Slash`가 없으므로 오류입니다. `c`가 지금 `Warrior`를 가리키고 있다는 사실은 따지지 않습니다.
- 두 번째 오류 C2440: `someone`은 `Character` 객체라서 `m_rage`가 들어갈 자리가 없습니다. 이 주소를 `Warrior*`에 담고 `w->Slash()`를 부르면 있지도 않은 `m_rage`를 고치게 됩니다. 캐릭터가 언제나 전사인 것은 아니므로 컴파일러가 막습니다.

| 방향 | 예 | 결과 |
|---|---|---|
| 파생 → 기반 | `Character* c = &arin;` | 자동으로 됨. 업캐스팅 |
| 기반 → 파생 | `Warrior* w = &someone;` | 오류 C2440 |

기반에서 파생으로 내려가는 변환은 **다운캐스팅**이라고 하며 Chapter 14에서 다룹니다.

**모든 직업을 받는 함수**

업캐스팅은 함수의 매개변수에서도 똑같이 일어납니다. 매개변수를 `const Character&`로 만들면 `Character`를 상속한 모든 클래스의 객체를 받을 수 있습니다. 13-1에서 직업마다 오버로딩해야 했던 `PrintAny`가 함수 하나로 줄어듭니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    string GetName() const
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

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20)
    {
    }

    void Slash(Character& target)
    {
        cout << GetName() << "의 베기! " << target.GetName() << "에게 " << GetAttack() << " 피해" << endl;
        target.TakeDamage(GetAttack());
    }
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90, 12)
    {
    }
};

class Archer : public Character
{
public:
    Archer(const string& name)
        : Character(name, 100, 15)
    {
    }
};

void PrintAny(const Character& target)
{
    cout << "[상태] ";
    target.PrintStatus();
}

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");
    Archer cora("Cora");

    arin.Slash(bora);
    arin.Slash(cora);

    PrintAny(arin);
    PrintAny(bora);
    PrintAny(cora);
    return 0;
}
```

**실행 결과**

```text
Arin의 베기! Bora에게 20 피해
Arin의 베기! Cora에게 20 피해
[상태] Arin HP 150/150
[상태] Bora HP 70/90
[상태] Cora HP 80/100
```

- `PrintAny`는 하나뿐인데 `Warrior`, `Mage`, `Archer`를 모두 받습니다. 인자를 넘길 때 `const Character&`로 업캐스팅됩니다.
- `Archer`는 13-1의 문제 목록에 있던 "세 번째 직업"입니다. 클래스를 추가했지만 `PrintAny`는 한 글자도 고치지 않았습니다.
- `Warrior::Slash(Character& target)`도 같은 원리입니다. 전사의 베기는 마법사에게도 궁수에게도 쓸 수 있습니다. `target`으로는 `Character`의 `public` 멤버인 `GetName`, `TakeDamage`만 씁니다.

상속이 주는 것은 코드 재사용만이 아닙니다. "`Warrior`는 `Character`이다"라는 관계가 타입에 적혀 있기 때문에, `Character`를 다루는 코드가 모든 파생 클래스에 그대로 통합니다.

### 13-13 기반 포인터로 부르면 생기는 일

13-9에서 `Warrior`는 분노까지 출력하는 자기만의 `PrintStatus`를 만들었습니다. 이 `Warrior`를 `Character*`로 가리키고 `PrintStatus`를 부르면 어느 쪽이 실행될까요.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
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

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150, 20), m_rage(30)
    {
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin("Arin");
    Character* c = &arin;
    Character& r = arin;

    cout << "[arin.PrintStatus()]" << endl;
    arin.PrintStatus();

    cout << "[c->PrintStatus()]" << endl;
    c->PrintStatus();

    cout << "[r.PrintStatus()]" << endl;
    r.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
[arin.PrintStatus()]
Arin HP 150/150
  분노 30
[c->PrintStatus()]
Arin HP 150/150
[r.PrintStatus()]
Arin HP 150/150
```

같은 객체인데 결과가 다릅니다. `arin.PrintStatus()`는 분노까지 출력하고, `c->PrintStatus()`와 `r.PrintStatus()`는 분노 줄이 없습니다. 기반 포인터와 기반 참조로 부르면 **`Character::PrintStatus`**가 실행됩니다.

이유는 13-12의 오류 C2039와 같습니다. 컴파일러는 어떤 함수를 부를지 **컴파일할 때**, 포인터나 참조의 **타입만 보고** 정합니다.

| 호출 | 컴파일러가 보는 타입 | 실제 객체 | 실행되는 함수 |
|---|---|---|---|
| `arin.PrintStatus()` | `Warrior` | `Warrior` | `Warrior::PrintStatus` |
| `c->PrintStatus()` | `Character*` | `Warrior` | `Character::PrintStatus` |
| `r.PrintStatus()` | `Character&` | `Warrior` | `Character::PrintStatus` |

`c->PrintStatus()`를 컴파일할 때 컴파일러는 `c`가 `Character*`라는 것만 알고, 13-9의 순서대로 `Character` 안에서 `PrintStatus`를 찾아 그 함수를 부르는 코드를 만듭니다. 실행 중에 `c`가 실제로 무엇을 가리키는지는 확인하지 않습니다. 이렇게 부를 함수가 컴파일할 때 정해지는 방식을 정적 바인딩이라고 합니다.

여러 직업을 한 목록에 담으면 문제가 뚜렷해집니다. `Character*`를 원소로 하는 `vector`를 만들면 전사와 마법사를 한 `vector`에 담을 수 있습니다.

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

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
    }

    void Attack() const
    {
        cout << m_name << "의 공격! " << m_attack << " 피해" << endl;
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
        : Character(name, 150, 20), m_rage(30)
    {
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  분노 " << m_rage << endl;
    }

    void Attack() const
    {
        cout << "전사가 검을 휘두릅니다" << endl;
    }

private:
    int m_rage;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90, 12), m_mp(50)
    {
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  MP " << m_mp << endl;
    }

    void Attack() const
    {
        cout << "마법사가 화염구를 던집니다" << endl;
    }

private:
    int m_mp;
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");

    vector<Character*> party;
    party.push_back(&arin);
    party.push_back(&bora);

    for (Character* member : party)
    {
        member->PrintStatus();
        member->Attack();
    }
    return 0;
}
```

**실행 결과**

```text
Arin HP 150/150
Arin의 공격! 20 피해
Bora HP 90/90
Bora의 공격! 12 피해
```

- 업캐스팅 덕분에 `&arin`과 `&bora`가 한 `vector<Character*>`에 들어갑니다. 파티 전체를 반복문 하나로 처리할 수 있습니다.
- 그런데 분노도 MP도 출력되지 않고, 공격도 "전사가 검을 휘두릅니다"가 아니라 기반 클래스의 문장이 나옵니다. `member`의 타입이 `Character*`이므로 두 호출 모두 `Character`의 함수로 정해졌기 때문입니다.
- `vector`는 이 객체들을 소유하지 않고 주소만 담습니다. `arin`과 `bora`는 `main`의 지역 변수이므로 `delete`하지 않습니다.

한 목록에 담을 수는 있게 되었지만, 꺼내어 부르면 직업마다 다른 동작이 나오지 않습니다. 실제 객체의 함수가 불리게 하는 `virtual`은 Chapter 14에서 다룹니다.

### 13-14 객체 잘림

업캐스팅은 **포인터**와 **참조**에서 일어납니다. 포인터도 참조도 쓰지 않고 파생 객체를 기반 클래스 타입의 **변수에 복사**하면 전혀 다른 일이 일어납니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    Character(int hp, int attack)
        : m_hp(hp), m_attack(attack)
    {
    }

    void PrintStatus() const
    {
        cout << "HP " << m_hp << ", 공격력 " << m_attack << endl;
    }

private:
    int m_hp;
    int m_attack;
};

class Warrior : public Character
{
public:
    Warrior(int hp, int attack, int rage)
        : Character(hp, attack), m_rage(rage)
    {
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

int main()
{
    Warrior arin(150, 20, 30);
    Character copy = arin;

    cout << "sizeof(arin): " << sizeof(arin) << endl;
    cout << "sizeof(copy): " << sizeof(copy) << endl;

    arin.PrintStatus();
    copy.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
sizeof(arin): 12
sizeof(copy): 8
HP 150, 공격력 20
  분노 30
HP 150, 공격력 20
```

- `Character copy = arin;`이 오류 없이 컴파일됩니다.
- `copy`는 8바이트짜리 `Character` 객체입니다. 12바이트인 `arin`이 통째로 들어갈 자리가 없습니다. `arin`의 `Character` 부분인 `m_hp`, `m_attack`만 복사되고 `m_rage`는 버려졌습니다.
- `copy.PrintStatus()`는 분노를 출력하지 않습니다. `copy`에는 분노라는 값 자체가 없습니다.

```text
arin (Warrior, 12바이트)             copy (Character, 8바이트)
┌──────────┬──────────┬──────────┐   ┌──────────┬──────────┐
│ m_hp 150 │ m_attack │ m_rage   │   │ m_hp 150 │ m_attack │
│          │    20    │   30     │   │          │    20    │
└──────────┴──────────┴──────────┘   └──────────┴──────────┘
 └──── 이 부분만 복사됨 ───┘  └─ 잘려 나감
```

파생 객체를 기반 클래스 타입의 객체에 복사할 때 파생 부분이 떨어져 나가는 것을 **객체 잘림**이라고 합니다. 포인터와 비교하면 차이가 분명합니다.

| 코드 | 새 객체가 생기는가 | `m_rage` |
|---|---|---|
| `Character* c = &arin;` | 아니요. `arin`을 가리킬 뿐입니다 | `arin` 안에 그대로 있음 |
| `Character& r = arin;` | 아니요. `arin`의 다른 이름입니다 | `arin` 안에 그대로 있음 |
| `Character copy = arin;` | 예. `Character` 객체가 새로 생깁니다 | 복사되지 않음 |

객체 잘림은 값으로 받는 함수 매개변수와 값을 담는 `vector`에서 모르는 사이에 일어납니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp)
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

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150), m_rage(30)
    {
    }

private:
    int m_rage;
};

void PoisonByValue(Character target)
{
    target.TakeDamage(50);
}

void PoisonByReference(Character& target)
{
    target.TakeDamage(50);
}

int main()
{
    Warrior arin("Arin");

    PoisonByValue(arin);
    arin.PrintStatus();

    PoisonByReference(arin);
    arin.PrintStatus();

    vector<Character> copies;
    copies.push_back(arin);
    copies[0].TakeDamage(100);

    vector<Character*> party;
    party.push_back(&arin);
    party[0]->TakeDamage(10);

    arin.PrintStatus();
    copies[0].PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 150
Arin HP 100
Arin HP 90
Arin HP 0
```

- `PoisonByValue(arin)`은 `arin`의 `Character` 부분을 잘라 복사한 `target`에 피해를 줍니다. `arin`은 그대로 150입니다.
- `PoisonByReference(arin)`은 업캐스팅된 참조로 `arin` 자신에게 피해를 줍니다. 100이 됩니다.
- `vector<Character>`에 `push_back(arin)`을 하면 잘린 복사본이 들어갑니다. `copies[0]`에 준 피해 100은 `arin`과 상관이 없습니다.
- `vector<Character*>`는 `arin`의 주소를 담으므로 `party[0]->TakeDamage(10)`이 `arin`의 HP를 90으로 만듭니다.

상속 관계에 있는 클래스의 객체는 다음 규칙으로 다룹니다.

- 함수에 넘길 때는 **참조나 포인터**로 넘깁니다. 읽기만 하면 `const Character&`, 바꾸면 `Character&`입니다.
- 여러 종류를 한 컨테이너에 담을 때는 `vector<Character>`가 아니라 **`vector<Character*>`**처럼 포인터를 담습니다.

### 13-15 상속의 세 종류

`class Warrior : public Character`의 `public` 자리에는 `protected`와 `private`도 올 수 있습니다. 이 자리의 지정자는 **기반 클래스에서 물려받은 멤버가 파생 클래스에서 어떤 접근 범위를 갖게 되는지**를 정합니다.

| 상속 방식 | 기반의 `public` 멤버 | 기반의 `protected` 멤버 | 기반의 `private` 멤버 |
|---|---|---|---|
| `public` 상속 | `public`으로 유지 | `protected`로 유지 | 파생 클래스에서 접근 불가 |
| `protected` 상속 | `protected`가 됨 | `protected`로 유지 | 파생 클래스에서 접근 불가 |
| `private` 상속 | `private`이 됨 | `private`이 됨 | 파생 클래스에서 접근 불가 |

`public` 상속만이 기반 클래스의 `public` 멤버를 바깥에서도 계속 쓸 수 있게 해 줍니다. "전사는 캐릭터이다. 그러니 캐릭터에게 할 수 있는 일은 전사에게도 할 수 있다"는 is-a 관계는 `public` 상속일 때만 성립합니다. 이 과정에서 상속은 모두 `public` 상속입니다.

주의할 점이 하나 있습니다. `class`로 만든 클래스에서 `public`을 빼먹고 `class Warrior : Character`라고 쓰면 **`private` 상속**이 됩니다. `class`의 멤버가 기본으로 `private`인 것과 같은 규칙입니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    void PrintStatus() const
    {
        cout << "HP " << m_hp << endl;
    }

private:
    int m_hp = 100;
};

class Warrior : Character
{
};

int main()
{
    Warrior arin;
    arin.PrintStatus();

    Character* c = &arin;
    return 0;
}
```

**오류 메시지**

```text
main.cpp(23): error C2247: 'Character::PrintStatus'에 액세스할 수 없습니다. 이는 'Warrior'이(가) 'private'을(를) 사용하여 'Character'에서 상속하기 때문입니다.
main.cpp(23): error C2248: 'Character::PrintStatus': private 멤버('Warrior' 클래스에서 선언)에 액세스할 수 없습니다.
main.cpp(25): error C2243: '형식 캐스트': 'Warrior *'에서 'Character *'(으)로의 변환이 있지만 액세스할 수 없습니다.
```

- `arin.PrintStatus()`가 오류입니다. `private` 상속에서는 `PrintStatus`가 `Warrior`의 `private` 멤버가 되었으므로 `main`에서 부를 수 없습니다. 메시지에 `'private'을(를) 사용하여 'Character'에서 상속하기 때문`이라고 원인이 적혀 있습니다.
- 업캐스팅 `Character* c = &arin;`도 오류입니다. 바깥에서 볼 때 `Warrior`는 더 이상 `Character`가 아닙니다.

상속을 썼는데 "액세스할 수 없습니다"라는 오류가 물려받은 멤버마다 나오면 가장 먼저 `: public`의 `public`이 빠졌는지 확인합니다.

### 13-16 종합: 직업 시스템

기반 클래스 `Character`와 세 직업 `Warrior`, `Mage`, `Archer`를 만들고 모의전을 벌입니다. 쓰인 것은 다음과 같습니다.

| 기능 | 쓰인 곳 |
|---|---|
| 공통 멤버를 기반 클래스로 모으기 | `Character`의 이름, HP, 공격력, `TakeDamage`, `IsAlive`, `PrintStatus` |
| 기반 생성자 호출 | 직업마다 다른 HP와 공격력을 `Character(name, ...)`에 넘김 |
| `private` 멤버와 getter | 기술이 `GetName()`, `GetAttack()`으로 값을 읽음 |
| 파생 클래스만의 멤버 | `m_rage`와 `Slash`, `m_mp`와 `Fireball`, `m_arrows`와 `Shoot` |
| 같은 이름의 함수와 기반 함수 호출 | 직업마다 `PrintStatus`에서 `Character::PrintStatus()`를 부르고 한 줄을 덧붙임 |
| 업캐스팅 | 기술의 매개변수 `Character& target`, `PrintAny(const Character&)` |

```cpp
#include <iostream>
#include <string>
using namespace std;

class Character
{
public:
    Character(const string& name, int hp, int attack)
        : m_name(name), m_hp(hp), m_maxHp(hp), m_attack(attack)
    {
    }

    string GetName() const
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

protected:
    void Hit(Character& target, const string& skill, int damage) const
    {
        cout << m_name << "의 " << skill << "! " << target.GetName() << "에게 " << damage << " 피해" << endl;
        target.TakeDamage(damage);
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
        : Character(name, 150, 20), m_rage(0)
    {
    }

    void Slash(Character& target)
    {
        Hit(target, "베기", GetAttack() + m_rage);
        m_rage += 10;
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  분노 " << m_rage << endl;
    }

private:
    int m_rage;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90, 12), m_mp(50)
    {
    }

    void Fireball(Character& target)
    {
        if (m_mp < 20)
        {
            cout << GetName() << "의 MP가 부족합니다" << endl;
            return;
        }

        m_mp -= 20;
        Hit(target, "화염구", GetAttack() * 3);
    }

    void PrintStatus() const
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
        : Character(name, 100, 15), m_arrows(2)
    {
    }

    void Shoot(Character& target)
    {
        if (m_arrows == 0)
        {
            cout << GetName() << "의 화살이 없습니다" << endl;
            return;
        }

        m_arrows--;
        Hit(target, "사격", GetAttack() + 10);
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  화살 " << m_arrows << endl;
    }

private:
    int m_arrows;
};

void PrintAny(const Character& target)
{
    if (target.IsAlive())
    {
        cout << "[전투 가능] ";
    }
    else
    {
        cout << "[쓰러짐] ";
    }
    target.PrintStatus();
}

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");
    Archer cora("Cora");

    for (int round = 1; round <= 3; round++)
    {
        cout << "--- " << round << "라운드 ---" << endl;
        arin.Slash(bora);

        if (bora.IsAlive())
        {
            bora.Fireball(arin);
        }

        cora.Shoot(arin);
    }

    cout << "--- 직업별 상태 ---" << endl;
    arin.PrintStatus();
    bora.PrintStatus();
    cora.PrintStatus();

    cout << "--- 공통 상태 ---" << endl;
    PrintAny(arin);
    PrintAny(bora);
    PrintAny(cora);
    return 0;
}
```

**실행 결과**

```text
--- 1라운드 ---
Arin의 베기! Bora에게 20 피해
Bora의 화염구! Arin에게 36 피해
Cora의 사격! Arin에게 25 피해
--- 2라운드 ---
Arin의 베기! Bora에게 30 피해
Bora의 화염구! Arin에게 36 피해
Cora의 사격! Arin에게 25 피해
--- 3라운드 ---
Arin의 베기! Bora에게 40 피해
Cora의 화살이 없습니다
--- 직업별 상태 ---
Arin HP 28/150
  분노 30
Bora HP 0/90
  MP 10
Cora HP 100/100
  화살 0
--- 공통 상태 ---
[전투 가능] Arin HP 28/150
[쓰러짐] Bora HP 0/90
[전투 가능] Cora HP 100/100
```

- 세 직업 클래스에는 이름, HP, `TakeDamage`가 한 줄도 없습니다. 모두 `Character`에서 물려받았습니다.
- 피해 로그를 출력하고 피해를 주는 일은 `Character`의 `protected` 함수 `Hit`에 모았습니다. 기술 세 개가 이 함수를 함께 쓰고, `main`에서는 부를 수 없습니다. 13-5의 "`private` 멤버 변수와 `protected` 멤버 함수" 규칙입니다.
- 베기의 피해는 20, 30, 40으로 커집니다. 분노가 라운드마다 10씩 쌓이기 때문입니다. 3라운드에 Bora가 쓰러져 화염구는 두 번만 나갑니다.
- 궁수는 화살 두 발을 쓴 뒤 3라운드에는 쏘지 못합니다.
- "직업별 상태"는 `arin.PrintStatus()`처럼 정확한 타입의 객체로 불렀으므로 직업마다 덧붙인 줄이 나옵니다.
- "공통 상태"의 `PrintAny`는 `const Character&`로 받으므로 13-13과 같이 `Character::PrintStatus`만 실행됩니다. 분노, MP, 화살 줄이 없습니다.

마지막 두 항목의 차이가 Chapter 14의 출발점입니다.

## 연습문제

### 쉬움

#### 1. 동물과 강아지

이름을 가진 기반 클래스 `Animal`과 이를 상속한 `Dog`를 만드세요. `Animal`에는 이름을 돌려주는 `GetName()`과 밥 먹는 문장을 출력하는 `Eat()`을 두고, `Dog`에는 짖는 `Bark()`를 추가합니다. `Dog` 객체 하나로 `Eat()`과 `Bark()`를 차례로 부릅니다.

**입력 예**

없음

**출력 예**

```text
Choco가 밥을 먹습니다
Choco: 멍멍!
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Animal
{
public:
    Animal(const string& name)
        : m_name(name)
    {
    }

    string GetName() const
    {
        return m_name;
    }

    void Eat() const
    {
        cout << m_name << "가 밥을 먹습니다" << endl;
    }

private:
    string m_name;
};

class Dog : public Animal
{
public:
    Dog(const string& name)
        : Animal(name)
    {
    }

    void Bark() const
    {
        cout << GetName() << ": 멍멍!" << endl;
    }
};

int main()
{
    Dog choco("Choco");

    choco.Eat();
    choco.Bark();
    return 0;
}
```

`Eat`은 `Animal`에서 물려받았고 `Bark`는 `Dog`가 추가했습니다. `m_name`은 `private`이므로 `Bark`에서는 `GetName()`으로 읽습니다.

</details>

#### 2. 생성자 로그 넣기

`Item`과 이를 상속한 `Weapon`의 생성자에 로그를 넣어, `Weapon` 객체 하나를 만들 때 어느 생성자가 먼저 실행되는지 출력하세요. `Item`은 이름을, `Weapon`은 이름과 공격력을 받습니다.

**입력 예**

없음

**출력 예**

```text
Item 생성: Sword
Weapon 생성: 공격력 +10
생성 완료
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
public:
    Item(const string& name)
        : m_name(name)
    {
        cout << "Item 생성: " << m_name << endl;
    }

private:
    string m_name;
};

class Weapon : public Item
{
public:
    Weapon(const string& name, int attack)
        : Item(name), m_attack(attack)
    {
        cout << "Weapon 생성: 공격력 +" << m_attack << endl;
    }

private:
    int m_attack;
};

int main()
{
    Weapon sword("Sword", 10);
    cout << "생성 완료" << endl;
    return 0;
}
```

기반 클래스 `Item`의 생성자가 먼저 실행됩니다.

</details>

#### 3. 기반 생성자 호출 넣기

다음 프로그램은 빌드되지 않습니다.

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

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }

private:
    string m_name;
    int m_hp;
};

class Slime : public Monster
{
public:
    Slime()
    {
    }
};

int main()
{
    Slime slime;
    slime.PrintStatus();
    return 0;
}
```

```text
main.cpp(27): error C2512: 'Monster': 사용할 수 있는 적절한 기본 생성자가 없습니다.
```

`Monster`는 고치지 말고 `Slime`의 생성자만 고쳐서, 이름 `Slime`, HP 30인 슬라임이 만들어지게 하세요.

**입력 예**

없음

**출력 예**

```text
Slime HP 30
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

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << endl;
    }

private:
    string m_name;
    int m_hp;
};

class Slime : public Monster
{
public:
    Slime()
        : Monster("Slime", 30)
    {
    }
};

int main()
{
    Slime slime;
    slime.PrintStatus();
    return 0;
}
```

`Slime()`의 초기화 목록에 기반 생성자가 없으면 컴파일러는 `Monster()`를 부르려고 하는데, `Monster`에는 기본 생성자가 없습니다. `: Monster("Slime", 30)`으로 부를 생성자를 정해 줍니다.

</details>

#### 4. 가려진 함수 다시 꺼내기

다음 프로그램은 `merchant.AddGold(30);`에서 오류가 납니다.

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    void AddGold(int amount)
    {
        m_gold += amount;
        cout << amount << " 골드 획득, 합계 " << m_gold << endl;
    }

private:
    int m_gold = 0;
};

class Merchant : public Character
{
public:
    void AddGold()
    {
        Character::AddGold(100);
    }
};

int main()
{
    Merchant merchant;
    merchant.AddGold();
    merchant.AddGold(30);
    return 0;
}
```

```text
main.cpp(30): error C2660: 'Merchant::AddGold': 함수는 1개의 인수를 사용하지 않습니다.
```

`main`과 `Character`는 그대로 두고 `Merchant`에 한 줄을 더해 두 호출이 모두 되게 하세요.

**입력 예**

없음

**출력 예**

```text
100 골드 획득, 합계 100
30 골드 획득, 합계 130
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class Character
{
public:
    void AddGold(int amount)
    {
        m_gold += amount;
        cout << amount << " 골드 획득, 합계 " << m_gold << endl;
    }

private:
    int m_gold = 0;
};

class Merchant : public Character
{
public:
    using Character::AddGold;

    void AddGold()
    {
        Character::AddGold(100);
    }
};

int main()
{
    Merchant merchant;
    merchant.AddGold();
    merchant.AddGold(30);
    return 0;
}
```

`Merchant`의 `AddGold()`가 `Character`의 `AddGold(int)`를 가렸습니다. `using Character::AddGold;`로 기반 클래스의 이름을 `Merchant`의 범위로 꺼내 오면 둘 다 보입니다.

</details>

#### 5. 기반 포인터로 가리키기

`Monster`를 상속한 `Goblin` 객체를 만들고, `Monster*` 포인터로 가리켜 `TakeDamage(20)`을 부르세요. 그 뒤 `Goblin` 객체로 상태를 출력해 같은 객체가 바뀌었는지 확인합니다. 고블린의 HP는 45입니다.

**입력 예**

없음

**출력 예**

```text
Goblin HP 45
Goblin HP 25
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

private:
    string m_name;
    int m_hp;
};

class Goblin : public Monster
{
public:
    Goblin()
        : Monster("Goblin", 45)
    {
    }
};

int main()
{
    Goblin goblin;
    goblin.PrintStatus();

    Monster* target = &goblin;
    target->TakeDamage(20);

    goblin.PrintStatus();
    return 0;
}
```

`Monster* target = &goblin;`은 업캐스팅이라 캐스트가 필요 없습니다. `target`은 `goblin`을 가리키므로 `goblin`의 HP가 25가 됩니다.

</details>

### 보통

#### 6. 무기와 포션

이름과 가격을 가진 `Item`을 기반으로 `Weapon`과 `Potion`을 만드세요.

- `Item::PrintInfo()`는 `Sword 300골드`처럼 출력합니다.
- `Weapon`은 공격력 보너스를, `Potion`은 회복량을 추가로 가지며, 각자의 `PrintInfo()`에서 기반 클래스의 출력 뒤에 한 줄을 덧붙입니다.
- `int PriceOf(const Item& item, int count)`는 아이템 `count`개의 가격을 돌려줍니다. 이 함수 하나로 무기와 포션의 가격을 모두 계산합니다.

포션을 살 개수를 입력받아 `Sword` 1개와 `Potion` 여러 개의 합계를 출력합니다.

**입력 예**

```text
3
```

**출력 예**

```text
Sword 300골드
  공격력 +10
Potion 50골드
  HP +30
Sword 1개, Potion 3개: 450골드
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Item
{
public:
    Item(const string& name, int price)
        : m_name(name), m_price(price)
    {
    }

    int GetPrice() const
    {
        return m_price;
    }

    void PrintInfo() const
    {
        cout << m_name << " " << m_price << "골드" << endl;
    }

private:
    string m_name;
    int m_price;
};

class Weapon : public Item
{
public:
    Weapon(const string& name, int price, int attack)
        : Item(name, price), m_attack(attack)
    {
    }

    void PrintInfo() const
    {
        Item::PrintInfo();
        cout << "  공격력 +" << m_attack << endl;
    }

private:
    int m_attack;
};

class Potion : public Item
{
public:
    Potion(const string& name, int price, int heal)
        : Item(name, price), m_heal(heal)
    {
    }

    void PrintInfo() const
    {
        Item::PrintInfo();
        cout << "  HP +" << m_heal << endl;
    }

private:
    int m_heal;
};

int PriceOf(const Item& item, int count)
{
    return item.GetPrice() * count;
}

int main()
{
    int count;
    cin >> count;

    Weapon sword("Sword", 300, 10);
    Potion potion("Potion", 50, 30);

    sword.PrintInfo();
    potion.PrintInfo();

    int total = PriceOf(sword, 1) + PriceOf(potion, count);
    cout << "Sword 1개, Potion " << count << "개: " << total << "골드" << endl;
    return 0;
}
```

`PriceOf`는 `const Item&`로 받으므로 `Weapon`과 `Potion`이 모두 업캐스팅되어 들어갑니다. 가격은 `Item`의 멤버라서 기반 참조만으로 충분합니다.

</details>

#### 7. 중복된 두 클래스 합치기

다음 프로그램의 `Slime`과 `Goblin`에는 같은 코드가 반복됩니다. 공통 부분을 기반 클래스 `Monster`로 옮기고 두 클래스가 `Monster`를 상속하게 고치세요. `main`은 고치지 않으며 출력은 같아야 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Slime
{
public:
    Slime()
        : m_name("Slime"), m_hp(30)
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
        cout << m_name << " HP " << m_hp << endl;
    }

    void Bounce() const
    {
        cout << m_name << "이 통통 튑니다" << endl;
    }

private:
    string m_name;
    int m_hp;
};

class Goblin
{
public:
    Goblin()
        : m_name("Goblin"), m_hp(45), m_gold(12)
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
        cout << m_name << " HP " << m_hp << endl;
    }

    void Taunt() const
    {
        cout << m_name << "이 " << m_gold << "골드를 흔들며 비웃습니다" << endl;
    }

private:
    string m_name;
    int m_hp;
    int m_gold;
};

int main()
{
    Slime slime;
    Goblin goblin;

    slime.TakeDamage(10);
    goblin.TakeDamage(50);

    slime.PrintStatus();
    goblin.PrintStatus();

    slime.Bounce();
    goblin.Taunt();
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Slime HP 20
Goblin HP 0
Slime이 통통 튑니다
Goblin이 12골드를 흔들며 비웃습니다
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

    string GetName() const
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
        cout << m_name << " HP " << m_hp << endl;
    }

private:
    string m_name;
    int m_hp;
};

class Slime : public Monster
{
public:
    Slime()
        : Monster("Slime", 30)
    {
    }

    void Bounce() const
    {
        cout << GetName() << "이 통통 튑니다" << endl;
    }
};

class Goblin : public Monster
{
public:
    Goblin()
        : Monster("Goblin", 45), m_gold(12)
    {
    }

    void Taunt() const
    {
        cout << GetName() << "이 " << m_gold << "골드를 흔들며 비웃습니다" << endl;
    }

private:
    int m_gold;
};

int main()
{
    Slime slime;
    Goblin goblin;

    slime.TakeDamage(10);
    goblin.TakeDamage(50);

    slime.PrintStatus();
    goblin.PrintStatus();

    slime.Bounce();
    goblin.Taunt();
    return 0;
}
```

`m_name`, `m_hp`, `TakeDamage`, `PrintStatus`가 `Monster` 한 곳으로 모였습니다. 파생 클래스에는 `Bounce`, `Taunt`, `m_gold`처럼 서로 다른 부분만 남습니다. `m_name`이 `private`이 되었으므로 `Bounce`와 `Taunt`는 `GetName()`으로 이름을 읽습니다.

</details>

#### 8. 캐릭터이면서 가방을 가진 플레이어

`Player`는 `Character`를 상속하고 `Inventory`를 멤버로 포함합니다.

- `Inventory`: 아이템 이름을 `vector<string>`에 담습니다. `Add(item)`, 이름이 같은 아이템 하나를 지우고 성공 여부를 돌려주는 `bool Remove(item)`, `GetCount()`를 가집니다.
- `Character`: 이름, HP, 최대 HP와 `TakeDamage`, 최대 HP를 넘지 않는 `Heal`, `PrintStatus`를 가집니다.
- `Player`: `PickUp(item)`으로 가방에 넣고, `UsePotion()`으로 가방의 `Potion` 하나를 써서 HP를 30 회복합니다. 포션이 없으면 없다고 출력합니다. `PrintStatus()`는 기반 클래스의 출력에 가방의 아이템 수를 덧붙입니다.

HP 120인 `Arin`이 `Potion`과 `Sword`를 줍고, 피해 70을 입은 뒤 포션을 두 번 쓰려고 합니다.

**입력 예**

없음

**출력 예**

```text
Potion 획득
Sword 획득
Arin HP 50/120
  가방 2개
Potion 사용: HP +30
Potion이 없습니다
Arin HP 80/120
  가방 1개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Inventory
{
public:
    void Add(const string& item)
    {
        m_items.push_back(item);
    }

    bool Remove(const string& item)
    {
        for (size_t i = 0; i < m_items.size(); i++)
        {
            if (m_items[i] == item)
            {
                m_items.erase(m_items.begin() + i);
                return true;
            }
        }
        return false;
    }

    int GetCount() const
    {
        return static_cast<int>(m_items.size());
    }

private:
    vector<string> m_items;
};

class Character
{
public:
    Character(const string& name, int hp)
        : m_name(name), m_hp(hp), m_maxHp(hp)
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

    void Heal(int amount)
    {
        m_hp += amount;
        if (m_hp > m_maxHp)
        {
            m_hp = m_maxHp;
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

class Player : public Character
{
public:
    Player(const string& name)
        : Character(name, 120)
    {
    }

    void PickUp(const string& item)
    {
        m_bag.Add(item);
        cout << item << " 획득" << endl;
    }

    void UsePotion()
    {
        if (m_bag.Remove("Potion"))
        {
            Heal(30);
            cout << "Potion 사용: HP +30" << endl;
        }
        else
        {
            cout << "Potion이 없습니다" << endl;
        }
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  가방 " << m_bag.GetCount() << "개" << endl;
    }

private:
    Inventory m_bag;
};

int main()
{
    Player hero("Arin");

    hero.PickUp("Potion");
    hero.PickUp("Sword");
    hero.TakeDamage(70);
    hero.PrintStatus();

    hero.UsePotion();
    hero.UsePotion();
    hero.PrintStatus();
    return 0;
}
```

플레이어는 캐릭터의 한 종류이므로 상속하고, 인벤토리는 가지고 있는 것이므로 멤버로 둡니다. `Player`의 생성자는 `m_bag`을 초기화 목록에 적지 않았으므로 `Inventory`의 기본 생성자로 빈 가방이 만들어집니다.

</details>

### 어려움

#### 9. 세 직업 리팩터링

다음 프로그램은 세 직업 클래스에 같은 코드가 가득합니다. `Character` 기반 클래스를 만들어 중복을 없애세요.

- `main`은 한 글자도 고치지 않습니다.
- 출력이 고치기 전과 완전히 같아야 합니다.
- 이름과 HP를 다루는 코드는 `Character`에만 있어야 합니다.
- 전사는 피해를 입을 때마다 분노가 5 쌓입니다. 이 동작도 그대로 유지합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class Warrior
{
public:
    Warrior(const string& name)
        : m_name(name), m_hp(150), m_maxHp(150), m_rage(0)
    {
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
        m_rage += 5;
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << "/" << m_maxHp << endl;
        cout << "  분노 " << m_rage << endl;
    }

    int Slash()
    {
        return 20 + m_rage;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_rage;
};

class Mage
{
public:
    Mage(const string& name)
        : m_name(name), m_hp(90), m_maxHp(90), m_mp(50)
    {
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
        cout << "  MP " << m_mp << endl;
    }

    int Fireball()
    {
        if (m_mp < 20)
        {
            return 0;
        }
        m_mp -= 20;
        return 40;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_mp;
};

class Archer
{
public:
    Archer(const string& name)
        : m_name(name), m_hp(100), m_maxHp(100), m_arrows(3)
    {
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
        cout << "  화살 " << m_arrows << endl;
    }

    int Shoot()
    {
        if (m_arrows == 0)
        {
            return 0;
        }
        m_arrows--;
        return 25;
    }

private:
    string m_name;
    int m_hp;
    int m_maxHp;
    int m_arrows;
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");
    Archer cora("Cora");

    bora.TakeDamage(arin.Slash());
    arin.TakeDamage(bora.Fireball());
    arin.TakeDamage(cora.Shoot());
    cora.TakeDamage(arin.Slash());
    cora.TakeDamage(bora.Fireball());
    cora.TakeDamage(bora.Fireball());

    arin.PrintStatus();
    bora.PrintStatus();
    cora.PrintStatus();

    int alive = 0;
    if (arin.IsAlive())
    {
        alive++;
    }
    if (bora.IsAlive())
    {
        alive++;
    }
    if (cora.IsAlive())
    {
        alive++;
    }
    cout << "생존 " << alive << "명" << endl;
    return 0;
}
```

**입력 예**

없음

**출력 예**

```text
Arin HP 85/150
  분노 10
Bora HP 70/90
  MP 10
Cora HP 30/100
  화살 2
생존 3명
```

<details><summary>정답</summary>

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
};

class Warrior : public Character
{
public:
    Warrior(const string& name)
        : Character(name, 150), m_rage(0)
    {
    }

    void TakeDamage(int amount)
    {
        Character::TakeDamage(amount);
        m_rage += 5;
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  분노 " << m_rage << endl;
    }

    int Slash()
    {
        return 20 + m_rage;
    }

private:
    int m_rage;
};

class Mage : public Character
{
public:
    Mage(const string& name)
        : Character(name, 90), m_mp(50)
    {
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  MP " << m_mp << endl;
    }

    int Fireball()
    {
        if (m_mp < 20)
        {
            return 0;
        }
        m_mp -= 20;
        return 40;
    }

private:
    int m_mp;
};

class Archer : public Character
{
public:
    Archer(const string& name)
        : Character(name, 100), m_arrows(3)
    {
    }

    void PrintStatus() const
    {
        Character::PrintStatus();
        cout << "  화살 " << m_arrows << endl;
    }

    int Shoot()
    {
        if (m_arrows == 0)
        {
            return 0;
        }
        m_arrows--;
        return 25;
    }

private:
    int m_arrows;
};

int main()
{
    Warrior arin("Arin");
    Mage bora("Bora");
    Archer cora("Cora");

    bora.TakeDamage(arin.Slash());
    arin.TakeDamage(bora.Fireball());
    arin.TakeDamage(cora.Shoot());
    cora.TakeDamage(arin.Slash());
    cora.TakeDamage(bora.Fireball());
    cora.TakeDamage(bora.Fireball());

    arin.PrintStatus();
    bora.PrintStatus();
    cora.PrintStatus();

    int alive = 0;
    if (arin.IsAlive())
    {
        alive++;
    }
    if (bora.IsAlive())
    {
        alive++;
    }
    if (cora.IsAlive())
    {
        alive++;
    }
    cout << "생존 " << alive << "명" << endl;
    return 0;
}
```

- `m_name`, `m_hp`, `m_maxHp`, `IsAlive`, HP를 깎는 `TakeDamage`, 상태 첫 줄을 출력하는 `PrintStatus`가 `Character`로 올라갔습니다.
- 세 직업의 `PrintStatus`는 `Character::PrintStatus()`를 부르고 자기 줄만 덧붙입니다.
- `Mage`와 `Archer`는 `TakeDamage`를 만들지 않았으므로 `Character`의 것을 그대로 씁니다.
- `Warrior`만 피해를 입을 때 하는 일이 하나 더 있습니다. 같은 이름의 `TakeDamage`를 만들어 `Character::TakeDamage(amount)`를 부른 뒤 분노를 쌓습니다. HP를 깎는 코드를 `Warrior`에 다시 적지 않습니다.
- `main`은 `arin.TakeDamage(...)`처럼 `Warrior` 타입의 객체로 부르므로 `Warrior::TakeDamage`가 실행됩니다. `Character&`나 `Character*`로 부르면 `Character::TakeDamage`가 실행되어 분노가 쌓이지 않습니다. 이 차이를 없애는 방법은 Chapter 14에서 다룹니다.

</details>

#### 10. 부대 관리

유닛 계층과 부대를 만드세요.

- `Unit`: 이름, HP, 최대 HP. `GetName`, `GetHp`, `IsAlive`, `TakeDamage`, `PrintStatus`. 파생 클래스용 `protected` 함수 `Restore(int amount)`는 최대 HP를 넘지 않게 회복합니다.
- `Soldier`: `Unit`을 상속합니다. HP 60, 공격력 15. `Attack(Unit& target)`은 대상에게 공격력만큼 피해를 줍니다.
- `Building`: `Unit`을 상속합니다. HP 200. `Repair()`는 HP를 50 회복합니다.
- `Squad`: 유닛이 아닙니다. 부대에 속한 유닛들의 주소를 `vector<Unit*>`로 가지며, `Add(Unit* unit)`, `DamageAll(int amount)`, `TotalHp()`, `CountAlive()`, `PrintAll()`을 가집니다.

병사 `Kim`, `Lee`와 건물 `Tower`를 한 부대에 넣고 다음 순서로 진행합니다.

1. 부대의 HP 합계를 출력합니다.
2. 포격 피해량을 입력받아 부대 전체에 줍니다.
3. `Tower`를 수리합니다.
4. 부대에 속하지 않은 병사 `Raider`가 `Kim`을 공격합니다.
5. 부대 전체의 상태, 생존 수, HP 합계를 출력합니다.

**입력 예**

```text
45
```

**출력 예**

```text
HP 합계 320
포격! 전원 45 피해
Tower 수리: HP +50
Raider의 공격! Kim에게 15 피해
[부대 상태]
Kim HP 0/60
Lee HP 15/60
Tower HP 200/200
생존 2
HP 합계 215
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Unit
{
public:
    Unit(const string& name, int hp)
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

protected:
    void Restore(int amount)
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
};

class Soldier : public Unit
{
public:
    Soldier(const string& name)
        : Unit(name, 60), m_attack(15)
    {
    }

    void Attack(Unit& target)
    {
        cout << GetName() << "의 공격! " << target.GetName() << "에게 " << m_attack << " 피해" << endl;
        target.TakeDamage(m_attack);
    }

private:
    int m_attack;
};

class Building : public Unit
{
public:
    Building(const string& name)
        : Unit(name, 200)
    {
    }

    void Repair()
    {
        Restore(50);
        cout << GetName() << " 수리: HP +50" << endl;
    }
};

class Squad
{
public:
    void Add(Unit* unit)
    {
        m_units.push_back(unit);
    }

    void DamageAll(int amount)
    {
        for (Unit* unit : m_units)
        {
            unit->TakeDamage(amount);
        }
    }

    int TotalHp() const
    {
        int total = 0;
        for (const Unit* unit : m_units)
        {
            total += unit->GetHp();
        }
        return total;
    }

    int CountAlive() const
    {
        int count = 0;
        for (const Unit* unit : m_units)
        {
            if (unit->IsAlive())
            {
                count++;
            }
        }
        return count;
    }

    void PrintAll() const
    {
        for (const Unit* unit : m_units)
        {
            unit->PrintStatus();
        }
    }

private:
    vector<Unit*> m_units;
};

int main()
{
    Soldier kim("Kim");
    Soldier lee("Lee");
    Building tower("Tower");
    Soldier raider("Raider");

    Squad squad;
    squad.Add(&kim);
    squad.Add(&lee);
    squad.Add(&tower);

    cout << "HP 합계 " << squad.TotalHp() << endl;

    int damage;
    cin >> damage;
    cout << "포격! 전원 " << damage << " 피해" << endl;
    squad.DamageAll(damage);

    tower.Repair();
    raider.Attack(kim);

    cout << "[부대 상태]" << endl;
    squad.PrintAll();
    cout << "생존 " << squad.CountAlive() << endl;
    cout << "HP 합계 " << squad.TotalHp() << endl;
    return 0;
}
```

- 병사와 건물은 유닛의 한 종류이므로 `Unit`을 상속합니다. 부대는 유닛을 여럿 가지는 것이므로 상속하지 않고 `vector<Unit*>`를 멤버로 둡니다.
- `squad.Add(&kim)`과 `squad.Add(&tower)`는 `Soldier*`와 `Building*`가 `Unit*`로 업캐스팅되어 한 `vector`에 들어갑니다.
- `Squad`의 함수들은 `Unit`의 `public` 멤버만 씁니다. 유닛의 종류가 늘어도 `Squad`는 고칠 필요가 없습니다.
- `Squad`는 주소만 담고 객체를 소유하지 않습니다. 유닛들은 `main`의 지역 변수라서 `delete`하지 않습니다.
- `tower.Repair()`처럼 종류마다 다른 기능은 정확한 타입의 객체로 부릅니다. `Unit*`로는 `Repair`가 보이지 않습니다.

</details>

---

[<< 이전 문서](./12-file-io.md) / [다음 문서 >>](./14-polymorphism.md)

[상위 문서로 돌아가기](./README.md)
