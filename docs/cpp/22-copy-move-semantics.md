# Chapter 22 복사/이동 시맨틱

## 학습 목표

- 객체가 복사되는 네 가지 상황을 말하고 로그로 확인할 수 있다.
- 포인터 멤버를 가진 클래스에서 얕은 복사가 일으키는 문제를 설명하고 깊은 복사로 고칠 수 있다.
- 복사 생성자와 복사 대입 연산자를 자기 대입까지 고려해 작성할 수 있다.
- `= delete`로 복사를 막고 `explicit`으로 의도하지 않은 변환을 막을 수 있다.
- 왼값과 오른값을 구분하고 이동 생성자와 이동 대입 연산자를 작성할 수 있다.
- `std::move`가 하는 일과 이동된 뒤 객체의 상태를 설명할 수 있다.
- Rule of 3, Rule of 5, Rule of 0 가운데 클래스에 맞는 것을 고를 수 있다.

## 본문

### 22-1 복사가 일어나는 곳

`int` 변수를 다른 변수에 넣으면 값이 복사됩니다. 객체도 마찬가지로, 다른 객체로 초기화하거나 함수에 값으로 넘기면 같은 내용을 가진 객체가 하나 더 생깁니다. 이렇게 같은 내용의 객체를 하나 더 만드는 일을 **복사**라고 합니다.

**시맨틱**은 코드가 뜻하는 동작입니다. `b = a;`라는 한 줄이 "a의 내용을 b도 똑같이 갖게 한다"는 뜻이면 복사 시맨틱, "a가 가진 것을 b에게 넘긴다"는 뜻이면 이동 시맨틱입니다. 클래스를 만드는 사람이 이 뜻을 정할 수 있고, 정하지 않으면 컴파일러가 정합니다.

복사는 코드에 드러나지 않고 일어나므로, 생성·복사·소멸할 때마다 한 줄씩 출력하는 `Tracer` 클래스로 직접 셉니다. 객체마다 번호를 붙여 어느 객체의 일인지 구분합니다. `Tracer(const Tracer& other)`는 복사해서 새 객체를 만들 때 불리는 함수이고, `operator=`는 대입할 때 불리는 함수입니다. 두 함수의 규칙은 22-4와 22-5에서 다루고, 여기서는 로그를 찍는 데만 씁니다.

```cpp
#include <iostream>
using namespace std;

class Tracer
{
public:
    Tracer()
        : m_id(s_nextId++)
    {
        cout << "생성 #" << m_id << endl;
    }

    Tracer(const Tracer& other)
        : m_id(s_nextId++)
    {
        cout << "복사 생성 #" << m_id << " <- #" << other.m_id << endl;
    }

    Tracer& operator=(const Tracer& other)
    {
        cout << "복사 대입 #" << m_id << " <- #" << other.m_id << endl;
        return *this;
    }

    ~Tracer()
    {
        cout << "소멸 #" << m_id << endl;
    }

private:
    int m_id;
    static int s_nextId;
};

int Tracer::s_nextId = 1;

void ByValue(Tracer t)
{
    cout << "ByValue 안" << endl;
}

Tracer MakeCopy(const Tracer& t)
{
    return t;
}

int main()
{
    Tracer a;
    cout << "--- Tracer b = a;" << endl;
    Tracer b = a;
    cout << "--- b = a;" << endl;
    b = a;
    cout << "--- ByValue(a);" << endl;
    ByValue(a);
    cout << "--- Tracer c = MakeCopy(a);" << endl;
    Tracer c = MakeCopy(a);
    cout << "--- main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
생성 #1
--- Tracer b = a;
복사 생성 #2 <- #1
--- b = a;
복사 대입 #2 <- #1
--- ByValue(a);
복사 생성 #3 <- #1
ByValue 안
소멸 #3
--- Tracer c = MakeCopy(a);
복사 생성 #4 <- #1
--- main 끝
소멸 #4
소멸 #2
소멸 #1
```

- `Tracer b = a;`에는 `=`가 있지만 대입이 아닙니다. `b`가 이 줄에서 처음 만들어지므로 복사 생성자가 불립니다. `Tracer b(a);`로 써도 같습니다.
- `b = a;`는 이미 있는 `b`에 덮어쓰므로 복사 대입 연산자가 불립니다. 새 객체가 생기지 않아 번호도 늘지 않습니다.
- `ByValue(a)`의 매개변수 `t`는 `a`를 복사해 만든 #3입니다. 함수가 끝나면 지역 변수인 `t`가 바로 소멸합니다.
- `MakeCopy(a)`는 참조로 받은 `a`를 값으로 돌려주므로 복사본 #4가 만들어지고, 그 객체가 곧 `c`입니다.
- 생성 4번에 소멸 4번으로 수가 맞습니다. `main`이 끝나면 지역 객체가 만들어진 반대 순서로 소멸합니다.

| 상황 | 예 | 불리는 함수 |
|---|---|---|
| 다른 객체로 새 객체를 초기화 | `Tracer b = a;`, `Tracer b(a);` | 복사 생성자 |
| 이미 있는 객체에 대입 | `b = a;` | 복사 대입 연산자 |
| 함수에 값으로 넘김 | `ByValue(a);` | 복사 생성자 |
| 이미 있는 객체를 값으로 돌려줌 | `return t;` | 복사 생성자 |

`const Tracer&`로 받으면 매개변수는 원본의 다른 이름일 뿐이라 복사가 일어나지 않습니다. Chapter 08에서 큰 값을 `const` 참조로 넘긴 이유가 이것입니다. 함수 안에서 새로 만든 지역 객체를 돌려줄 때는 복사가 아예 생략되기도 하는데, 이것은 22-16에서 다룹니다.

### 22-2 컴파일러가 만들어 주는 복사

복사 생성자와 복사 대입 연산자를 직접 쓰지 않으면 컴파일러가 둘을 자동으로 만듭니다. 자동으로 만든 복사는 **멤버를 하나씩, 선언된 순서대로** 복사합니다. 멤버가 `string`이면 `string`의 복사가, `vector`면 `vector`의 복사가 불립니다. `string`과 `vector`는 자기 내용을 통째로 새로 복사하도록 만들어져 있으므로, 이런 멤버만 가진 클래스는 자동 복사만으로 원본과 완전히 떨어진 복사본을 얻습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Player
{
public:
    Player(const string& name, int hp)
        : m_name(name), m_hp(hp)
    {
    }

    void TakeDamage(int amount)
    {
        m_hp -= amount;
    }

    void AddItem(const string& item)
    {
        m_items.push_back(item);
    }

    void PrintStatus() const
    {
        cout << m_name << " HP " << m_hp << ", 아이템:";
        for (const auto& item : m_items)
        {
            cout << " " << item;
        }
        cout << endl;
    }

private:
    string m_name;
    int m_hp;
    vector<string> m_items;
};

int main()
{
    Player hero("Arin", 120);
    hero.AddItem("Potion");

    Player copy = hero;
    copy.TakeDamage(50);
    copy.AddItem("Sword");

    hero.PrintStatus();
    copy.PrintStatus();
    return 0;
}
```

**실행 결과**

```text
Arin HP 120, 아이템: Potion
Arin HP 70, 아이템: Potion Sword
```

`copy`의 HP를 줄이고 아이템을 넣어도 `hero`는 그대로입니다. 컴파일러가 만든 복사 생성자가 `m_name`, `m_hp`, `m_items`를 차례로 복사했고, `m_items`는 `vector`가 원소까지 새로 복사했으므로 두 객체가 서로 다른 목록을 가집니다. 대입 `other = hero;`도 같은 방식으로 멤버를 하나씩 대입합니다.

| 멤버의 종류 | 자동 복사가 하는 일 | 결과 |
|---|---|---|
| `int`, `double`, `bool` | 값을 그대로 복사 | 독립된 값 |
| `string`, `vector`, `map` | 그 클래스의 복사를 부름 | 독립된 내용 |
| 다른 클래스 객체 | 그 클래스의 복사를 부름 | 그 클래스가 정한 대로 |
| 포인터 | 주소 값만 복사 | 같은 곳을 가리킴 |

멤버가 기본 타입과 표준 라이브러리 타입뿐이면 복사를 직접 만들 필요가 없습니다. 문제는 표의 마지막 줄, 포인터 멤버입니다.

### 22-3 포인터 멤버와 얕은 복사

Chapter 11에서 생성자에서 `new int[size]`로 받은 배열을 소멸자에서 `delete[]`로 돌려주는 `ScoreBoard` 클래스를 만들었습니다. 이 클래스를 복사해 봅니다. 소멸자가 해제하는 블록의 주소를 출력하게 했습니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class ScoreBoard
{
public:
    ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << "할당 " << m_data << endl;
    }

    ~ScoreBoard()
    {
        cout << "해제 " << m_data << endl;
        delete[] m_data;
    }

    void Set(int index, int value)
    {
        m_data[index] = value;
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (int i = 0; i < m_size; i++)
        {
            cout << " " << m_data[i];
        }
        cout << endl;
    }

private:
    int* m_data;
    int m_size;
};

int main()
{
    ScoreBoard a(3);
    a.Set(0, 10);
    a.Set(1, 20);
    a.Set(2, 30);

    ScoreBoard b = a;
    b.Set(0, 99);

    a.Print("a");
    b.Print("b");
    cout << "main 끝" << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
할당 000001CAB189EE40
a: 99 20 30
b: 99 20 30
main 끝
해제 000001CAB189EE40
해제 000001CAB189EE40
```

마지막 줄이 출력된 직후 프로그램이 멈추고 제목이 「Microsoft Visual C++ Runtime Library」인 대화 상자가 뜹니다. 대화 상자에는 `Debug Assertion Failed!`와 `Expression: _CrtIsValidHeapPointer(block)`이 보이며, 「중단」을 누르면 프로그램이 끝납니다.

![같은 주소의 해제 두 줄 뒤에 _CrtIsValidHeapPointer(block) 창이 뜬 화면](./img/22-shallow-01-double-free.png)

- `할당`은 한 번만 출력됐습니다. `ScoreBoard b = a;`는 컴파일러가 만든 복사 생성자를 불렀고, 이 복사는 `new`를 부르지 않습니다.
- `b.Set(0, 99)`로 `b`만 바꿨는데 `a`의 첫 칸도 99가 됐습니다.
- `main`이 끝나면 `b`, `a` 순서로 소멸자가 불립니다. 두 `해제` 줄의 주소가 같습니다. 같은 블록을 두 번째로 `delete[]`하다가 멈춘 것입니다.

자동 복사는 `m_data`라는 포인터 값, 곧 주소만 복사했습니다.

```text
스택                                  힙
a ┌──────────────────┐
  │ m_data: 0x5000 ──┼──────┐        0x5000
  │ m_size: 3        │      ├─────▶ ┌────┬────┬────┐
  └──────────────────┘      │        │ 99 │ 20 │ 30 │
b ┌──────────────────┐      │        └────┴────┴────┘
  │ m_data: 0x5000 ──┼──────┘        블록은 하나뿐
  │ m_size: 3        │
  └──────────────────┘
```

포인터 멤버의 주소만 복사해 두 객체가 같은 자원을 함께 가리키게 되는 복사를 **얕은 복사**라고 합니다. 얕은 복사는 두 가지 문제를 일으킵니다.

| 문제 | 언제 | 결과 |
|---|---|---|
| 한쪽을 바꾸면 다른 쪽도 바뀜 | `b.Set(0, 99);` | `a`의 값이 몰래 바뀜 |
| 이중 해제 | 두 소멸자가 같은 주소를 `delete[]` | Debug에서는 대화 상자, Release에서는 그냥 꺼지거나 나중에 엉뚱한 곳에서 멈춤 |

**이중 해제**는 이미 해제한 블록을 한 번 더 해제하는 오류로, Chapter 10에서 같은 포인터를 두 번 `delete`했을 때 본 것입니다. 이번에는 `delete[]`를 두 번 쓴 코드가 어디에도 없습니다. 소멸자 안의 `delete[]` 한 줄이 두 객체에서 한 번씩 실행됐을 뿐입니다.

### 22-4 복사 생성자

**복사 생성자**는 같은 클래스의 다른 객체를 받아 새 객체를 초기화하는 생성자입니다.

```text
ScoreBoard(const ScoreBoard& other)
 │          │                └─ 복사할 원본
 │          └─ 같은 클래스의 const 참조
 └─ 클래스 이름 (생성자이므로 반환형 없음)
```

포인터 멤버를 가진 클래스의 복사 생성자는 주소를 복사하는 대신 자기 블록을 새로 할당하고 원본의 내용을 한 칸씩 복사합니다. 이렇게 자원까지 새로 만들어 내용을 복사하는 방식을 **깊은 복사**라고 합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class ScoreBoard
{
public:
    ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << "할당 " << m_data << endl;
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "깊은 복사 " << other.m_data << " -> " << m_data << endl;
    }

    ~ScoreBoard()
    {
        cout << "해제 " << m_data << endl;
        delete[] m_data;
    }

    void Set(int index, int value)
    {
        m_data[index] = value;
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (int i = 0; i < m_size; i++)
        {
            cout << " " << m_data[i];
        }
        cout << endl;
    }

private:
    int* m_data;
    int m_size;
};

int main()
{
    ScoreBoard a(3);
    a.Set(0, 10);
    a.Set(1, 20);
    a.Set(2, 30);

    ScoreBoard b = a;
    b.Set(0, 99);

    a.Print("a");
    b.Print("b");
    return 0;
}
```

**실행 결과(한 예)**

```text
할당 000001BD0A63E640
깊은 복사 000001BD0A63E640 -> 000001BD0A63E4B0
a: 10 20 30
b: 99 20 30
해제 000001BD0A63E4B0
해제 000001BD0A63E640
```

- `ScoreBoard b = a;`에서 직접 만든 복사 생성자가 새 블록을 할당하고 10, 20, 30을 복사했습니다. 주소가 둘로 나뉩니다.
- `b.Set(0, 99)`는 `b`의 블록만 바꾸므로 `a`는 `10 20 30` 그대로입니다.
- 두 소멸자가 서로 다른 주소를 해제하므로 프로그램이 정상으로 끝납니다.

```text
a.m_data: 0x5000 ──▶ ┌────┬────┬────┐
                     │ 10 │ 20 │ 30 │
                     └────┴────┴────┘
b.m_data: 0x6000 ──▶ ┌────┬────┬────┐
                     │ 99 │ 20 │ 30 │
                     └────┴────┴────┘
```

복사 생성자 안에서 `other.m_data`처럼 다른 객체의 `private` 멤버를 바로 읽었습니다. 접근 지정자는 객체가 아니라 클래스 단위로 적용되므로, 같은 클래스의 멤버 함수는 같은 클래스의 다른 객체의 `private` 멤버를 쓸 수 있습니다.

매개변수가 `const` 참조인 데는 이유가 있습니다. `ScoreBoard(ScoreBoard other)`처럼 값으로 받으면, 인자를 복사해 매개변수를 만드는 데 복사 생성자가 필요하고, 그 복사 생성자를 부르려면 또 복사가 필요해 끝이 나지 않습니다. 그래서 컴파일러가 이 모양을 거부합니다.

```text
error C2652: 'ScoreBoard': 복사 생성자가 잘못되었습니다. 첫 번째 매개 변수가 'ScoreBoard'이(가) 아니어야 합니다.
```

참조로 받으면 원본을 복사하지 않고 그대로 볼 수 있고, `const`를 붙이면 복사하는 동안 원본을 바꾸지 않는다고 약속하면서 `const` 객체도 받을 수 있습니다. 그래서 복사 생성자는 언제나 `클래스(const 클래스& other)` 모양으로 씁니다.

### 22-5 복사 대입 연산자와 자기 대입

복사 생성자를 만들어도 `b = a;`처럼 이미 있는 객체에 대입하면 복사 생성자가 불리지 않습니다. 대입은 **복사 대입 연산자**, 곧 이미 있는 객체에 다른 객체의 내용을 덮어쓰는 `operator=`를 부릅니다. 직접 쓰지 않으면 컴파일러가 만든 것이 쓰이고, 그것은 여전히 주소만 복사합니다. 그 결과 22-3과 같은 이중 해제가 일어나고, `b`가 원래 가지고 있던 블록은 주소를 잃어 누수가 됩니다.

`b = a;`는 Chapter 17의 연산자 오버로딩과 같은 원리로 `b.operator=(a)`라는 멤버 함수 호출이 됩니다. 대입을 받는 객체는 이미 블록을 가지고 있으므로 할 일이 복사 생성자보다 하나 많습니다.

1. 지금 가진 블록을 해제합니다.
2. 원본 크기만큼 새 블록을 할당합니다.
3. 원본의 내용을 한 칸씩 복사합니다.
4. `*this`를 참조로 돌려줍니다.

```cpp
    ScoreBoard& operator=(const ScoreBoard& other)
    {
        delete[] m_data;
        m_size = other.m_size;
        m_data = new int[m_size];
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        return *this;
    }
```

`*this`를 참조로 돌려주는 것은 `c = b = a;`를 쓰기 위해서입니다. 대입은 오른쪽부터 계산되므로 `c = (b = a);`이고, 괄호 안의 `b = a`가 돌려준 `b` 자신이 다시 `c`에 대입됩니다. `int`의 `x = y = 0;`과 같은 방식입니다.

**자기 대입**

`a = a;`처럼 객체를 자기 자신에게 대입하는 것을 **자기 대입**이라고 합니다. 일부러 쓰는 사람은 없지만 `party[i] = party[j];`에서 `i`와 `j`가 같을 때처럼 실제 프로그램에서는 생깁니다. 위의 `operator=`로 `a`를 10, 20, 30으로 채운 뒤 `a = a;`를 하면 Debug 구성에서 다음처럼 출력됩니다.

```text
a: 10 20 30
a = a 뒤: -842150451 -842150451 -842150451
```

`other`가 `a` 자신이라서, 1번에서 해제한 블록이 바로 원본이었습니다. 3번은 새로 할당해 아직 값이 없는 칸을 자기 자신에게 복사합니다. -842150451은 16진수로 `CDCDCDCD`이며, Debug 구성은 `new`로 받았지만 값을 넣지 않은 칸을 이 값으로 채워 둡니다. Release 구성에서는 그때그때 다른 쓰레기 값이 나옵니다.

고치는 방법은 맨 앞에서 자기 대입인지 확인하는 것입니다. `this`는 대입을 받는 객체의 주소이고 `&other`는 원본의 주소이므로, 둘이 같으면 아무것도 하지 않고 돌아갑니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

class ScoreBoard
{
public:
    ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
    }

    ScoreBoard& operator=(const ScoreBoard& other)
    {
        if (this == &other)
        {
            cout << "자기 대입: 그대로 둠" << endl;
            return *this;
        }
        delete[] m_data;
        m_size = other.m_size;
        m_data = new int[m_size];
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "복사 대입 " << m_size << "칸" << endl;
        return *this;
    }

    ~ScoreBoard()
    {
        delete[] m_data;
    }

    void Set(int index, int value)
    {
        m_data[index] = value;
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (int i = 0; i < m_size; i++)
        {
            cout << " " << m_data[i];
        }
        cout << endl;
    }

private:
    int* m_data;
    int m_size;
};

int main()
{
    ScoreBoard a(3);
    a.Set(0, 10);
    a.Set(1, 20);
    a.Set(2, 30);

    ScoreBoard b(2);
    b = a;
    b.Set(0, 99);
    a.Print("a");
    b.Print("b");

    ScoreBoard c(1);
    c = b = a;
    c.Print("c");

    a = a;
    a.Print("a");
    return 0;
}
```

**실행 결과**

```text
복사 대입 3칸
a: 10 20 30
b: 99 20 30
복사 대입 3칸
복사 대입 3칸
c: 10 20 30
자기 대입: 그대로 둠
a: 10 20 30
```

- `b = a;` 뒤 `b`는 자기 블록을 가지므로 `b.Set(0, 99)`가 `a`를 건드리지 않습니다. 크기 2였던 `b`가 크기 3이 됐습니다.
- `c = b = a;`에서 `복사 대입`이 두 번 출력됩니다. `b = a`가 먼저, 그다음 `c = b`입니다.
- `a = a;`는 검사에 걸려 아무것도 하지 않으므로 값이 그대로입니다.
- 프로그램이 끝날 때 대화 상자가 뜨지 않습니다.

**복사 후 교환**

검사를 넣은 버전에도 약점이 하나 남습니다. `delete[]`를 먼저 하고 `new`를 하므로, `new`가 예외를 던지면 객체는 이미 해제한 주소를 쥔 채 남습니다(Chapter 20). 이 문제와 자기 대입을 한 번에 해결하는 방법이 **복사 후 교환**입니다. 원본으로 임시 객체를 복사 생성한 뒤 멤버를 `swap`으로 맞바꾸면, 함수가 끝날 때 임시 객체의 소멸자가 옛 블록을 해제합니다.

```cpp
    ScoreBoard& operator=(const ScoreBoard& other)
    {
        ScoreBoard temp(other);
        swap(m_data, temp.m_data);
        swap(m_size, temp.m_size);
        return *this;
    }
```

복사는 복사 생성자가, 해제는 소멸자가 맡으므로 `operator=` 안에 `new`와 `delete[]`가 없습니다. 복사 생성에서 예외가 나도 `*this`는 아직 바뀌지 않았고, 자기 대입이어도 복사본과 맞바꿀 뿐이라 안전합니다. `swap`은 Chapter 08에서 쓴 `std::swap`이며 `<utility>`에 있습니다.

### 22-6 Rule of 3

`ScoreBoard`는 결국 세 함수를 직접 만들었습니다.

1. 소멸자: 블록을 해제
2. 복사 생성자: 새 블록을 할당해 깊은 복사
3. 복사 대입 연산자: 옛 블록을 해제하고 깊은 복사

셋 다 "`m_data`가 가리키는 블록은 이 객체가 책임진다"는 같은 이유로 필요했습니다. 그래서 셋 가운데 하나가 필요한 클래스는 거의 언제나 셋 다 필요합니다. 이것을 **Rule of 3**이라고 합니다. 하나라도 빠지면 컴파일러가 만든 얕은 버전이 그 자리를 채웁니다.

| 직접 만든 것 | 빠진 것 | 일어나는 일 |
|---|---|---|
| 소멸자 | 복사 생성자, 복사 대입 | 복사나 대입 뒤 이중 해제 |
| 소멸자, 복사 생성자 | 복사 대입 | 대입 뒤 이중 해제와 누수 |
| 복사 생성자, 복사 대입 | 소멸자 | 모든 객체의 블록이 누수 |
| 셋 다 | 없음 | 올바르게 동작 |

Rule of 3을 지킨 `ScoreBoard`로 22-1의 네 가지 상황을 모두 시험합니다. 할당과 해제를 칸 수로 출력해 짝이 맞는지 봅니다.

```cpp
#include <iostream>
#include <utility>
using namespace std;

class ScoreBoard
{
public:
    ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << "할당 " << m_size << "칸" << endl;
    }

    ~ScoreBoard()
    {
        cout << "해제 " << m_size << "칸" << endl;
        delete[] m_data;
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "깊은 복사 " << m_size << "칸" << endl;
    }

    ScoreBoard& operator=(const ScoreBoard& other)
    {
        ScoreBoard temp(other);
        swap(m_data, temp.m_data);
        swap(m_size, temp.m_size);
        return *this;
    }

private:
    int* m_data;
    int m_size;
};

void ByValue(ScoreBoard board)
{
    cout << "ByValue 안" << endl;
}

ScoreBoard MakeCopy(const ScoreBoard& board)
{
    return board;
}

int main()
{
    ScoreBoard a(3);
    cout << "--- 초기화" << endl;
    ScoreBoard b = a;
    cout << "--- 대입" << endl;
    ScoreBoard c(1);
    c = a;
    cout << "--- 값으로 넘김" << endl;
    ByValue(a);
    cout << "--- 값으로 돌려줌" << endl;
    ScoreBoard d = MakeCopy(a);
    cout << "--- main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
할당 3칸
--- 초기화
깊은 복사 3칸
--- 대입
할당 1칸
깊은 복사 3칸
해제 1칸
--- 값으로 넘김
깊은 복사 3칸
ByValue 안
해제 3칸
--- 값으로 돌려줌
깊은 복사 3칸
--- main 끝
해제 3칸
해제 3칸
해제 3칸
해제 3칸
```

- 대입 `c = a;`에서는 `temp`가 깊은 복사로 3칸을 만들고, 맞바꾼 뒤 `temp`가 소멸하면서 `c`의 옛 1칸 블록을 해제합니다.
- `ByValue`의 매개변수와 `MakeCopy`의 반환값도 깊은 복사로 만들어집니다.
- `할당` 2번과 `깊은 복사` 4번으로 블록이 6개 생겼고, `해제`도 6번입니다. 블록마다 주인이 하나씩 있으므로 누수도 이중 해제도 없습니다.

### 22-7 복사 막기 `= delete`

어떤 객체는 복사본이 있으면 안 됩니다. 게임 전체 상태를 가진 `Game` 객체가 둘이 되면 어느 쪽이 진짜인지 알 수 없고, 열린 파일 하나를 감싼 객체가 둘이 되면 둘 다 그 파일을 닫으려 합니다. 이런 클래스는 깊은 복사를 만드는 대신 복사 자체를 금지합니다.

함수 선언 뒤에 `= delete`를 붙이면 그 함수는 **삭제된 함수**가 되어, 부르는 코드가 있으면 컴파일 오류가 납니다. 본문이 없으므로 매개변수 이름도 적지 않습니다.

```cpp
#include <iostream>
using namespace std;

class Game
{
public:
    Game()
        : m_turn(0)
    {
    }

    Game(const Game&) = delete;
    Game& operator=(const Game&) = delete;

    void NextTurn()
    {
        m_turn++;
    }

    int GetTurn() const
    {
        return m_turn;
    }

private:
    int m_turn;
};

void PlayTurns(Game& game, int count)
{
    for (int i = 0; i < count; i++)
    {
        game.NextTurn();
    }
}

int main()
{
    Game game;
    PlayTurns(game, 3);
    PlayTurns(game, 2);
    cout << "현재 턴: " << game.GetTurn() << endl;
    return 0;
}
```

**실행 결과**

```text
현재 턴: 5
```

`PlayTurns`가 `Game&`로 받으므로 두 호출이 같은 `game`의 턴을 늘렸습니다. 누군가 실수로 매개변수를 `Game game`으로 쓰거나 `main`에 `Game copy = game;`을 쓰면 복사본의 턴만 느는 버그 대신 컴파일 오류가 납니다.

```text
error C2280: 'Game::Game(const Game &)': 삭제된 함수를 참조하려고 합니다.
note: 'Game::Game(const Game &)': 함수가 명시적으로 삭제되었습니다.
```

**C2280**은 "삭제된 함수를 참조하려고 합니다"라는 뜻이고, `note` 줄이 그 함수가 삭제된 곳을 알려 줍니다. Chapter 10에서 `unique_ptr`를 복사하려 했을 때 본 오류가 이것입니다. `unique_ptr`도 복사 생성자와 복사 대입 연산자가 `= delete`로 삭제되어 있어, 주인이 둘이 되는 일을 컴파일러가 막아 준 것입니다.

| 클래스의 성격 | 복사 처리 | 예 |
|---|---|---|
| 값처럼 쓰는 데이터 | 복사 허용 | `Player`, `Item`, `ScoreBoard` |
| 하나뿐이어야 하는 것 | `= delete` | `Game`, 파일 핸들을 감싼 클래스, `unique_ptr` |

### 22-8 `explicit`

인자 하나로 부를 수 있는 생성자에는 숨은 역할이 하나 더 있습니다. 컴파일러는 그 생성자를 "인자 타입에서 클래스 타입으로 바꾸는 변환"으로도 씁니다. `ScoreBoard(int size)`가 있으면 `ScoreBoard`가 필요한 자리에 `int`를 쓸 때 `ScoreBoard`를 몰래 만들어 넣습니다.

```cpp
#include <iostream>
using namespace std;

class ScoreBoard
{
public:
    ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << m_size << "칸 보드 생성" << endl;
    }

    ScoreBoard(const ScoreBoard&) = delete;
    ScoreBoard& operator=(const ScoreBoard&) = delete;

    ~ScoreBoard()
    {
        delete[] m_data;
    }

    int GetSize() const
    {
        return m_size;
    }

private:
    int* m_data;
    int m_size;
};

void Show(const ScoreBoard& board)
{
    cout << "Show: " << board.GetSize() << "칸" << endl;
}

int main()
{
    Show(5);
    ScoreBoard b = 3;
    Show(b);
    return 0;
}
```

**실행 결과**

```text
5칸 보드 생성
Show: 5칸
3칸 보드 생성
Show: 3칸
```

`Show(5)`는 점수 5를 보여 달라는 뜻으로 썼을 수도 있는데, 컴파일러는 5칸짜리 임시 보드를 만들어 넘겼고 오류도 경고도 없습니다. `ScoreBoard b = 3;`도 "보드가 3"이라는 이상한 문장인데 3칸 보드가 만들어집니다. 이렇게 컴파일러가 알아서 하는 변환이 Chapter 03의 **암시적 변환**입니다.

생성자 앞에 `explicit`을 붙이면 그 생성자는 직접 부를 때만 쓰이고 암시적 변환에는 쓰이지 않습니다. `explicit ScoreBoard(int size)`로 바꾸면 두 줄이 모두 오류가 됩니다.

```text
error C2664: 'void Show(const ScoreBoard &)': 인수 1을(를) 'int'에서 'const ScoreBoard &'(으)로 변환할 수 없습니다.
note: 원인: 'int'에서 'const ScoreBoard'(으)로 변환할 수 없습니다.
note: class 'ScoreBoard'의 생성자가 'explicit'으로 선언되었습니다.
error C2440: '초기화 중': 'int'에서 'ScoreBoard'(으)로 변환할 수 없습니다.
note: class 'ScoreBoard'의 생성자가 'explicit'으로 선언되었습니다.
```

정말 보드를 만들 생각이었다면 `Show(ScoreBoard(5));`, `ScoreBoard b(3);`처럼 생성자를 직접 부르면 됩니다.

인자 하나로 부를 수 있는 생성자에는 `explicit`을 붙이는 것이 규칙입니다. 기본 인자가 있어서 인자 하나로 부를 수 있는 생성자도 포함합니다. 예외는 변환이 바로 목적인 경우입니다. `string`은 `const char*`를 받는 생성자에 `explicit`이 없어서 `string name = "Arin";`이나 `const string&` 매개변수에 `"Arin"`을 넘길 수 있습니다.

| 생성자 | `explicit` | 이유 |
|---|---|---|
| `ScoreBoard(int size)` | 붙임 | `int`가 보드로 바뀌는 것은 뜻밖의 일 |
| `Player(const string& name)` | 붙임 | 문자열이 플레이어로 바뀌는 것은 뜻밖의 일 |
| `Player(const string& name, int hp)` | 필요 없음 | 인자 하나로 부를 수 없음 |
| `string(const char* s)` | 없음 | 리터럴을 문자열로 바꾸는 것이 목적 |

이 장의 나머지 예제에서 `ScoreBoard`의 생성자는 모두 `explicit`입니다.

### 22-9 복사가 아까운 순간

Rule of 3을 지킨 `ScoreBoard`는 안전하지만 비용이 듭니다. 복사할 때마다 블록을 새로 할당하고 모든 칸을 복사합니다. 그 복사가 정말 필요한지 봅니다. 예제를 짧게 하려고 이 장의 나머지 예제는 쓰지 않는 대입 연산자를 `= delete`로 막아 둡니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

class ScoreBoard
{
public:
    explicit ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << "할당 " << m_size << "칸" << endl;
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "깊은 복사 " << m_size << "칸" << endl;
    }

    ScoreBoard& operator=(const ScoreBoard&) = delete;

    ~ScoreBoard()
    {
        cout << "해제 " << m_size << "칸" << endl;
        delete[] m_data;
    }

private:
    int* m_data;
    int m_size;
};

ScoreBoard MakeBoard(int size)
{
    return ScoreBoard(size);
}

int main()
{
    vector<ScoreBoard> boards;
    boards.reserve(2);
    cout << "--- push_back" << endl;
    boards.push_back(MakeBoard(1000));
    cout << "--- main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
--- push_back
할당 1000칸
깊은 복사 1000칸
해제 1000칸
--- main 끝
해제 1000칸
```

`reserve(2)`는 Chapter 06에서 본 대로 용량을 미리 잡아 두어, 이 예제에서 `vector`가 블록을 옮기는 일이 끼어들지 않게 합니다. `push_back` 한 줄에서 일어난 일은 다음과 같습니다.

```text
① MakeBoard(1000)      임시 객체가 1000칸 할당
② push_back            vector 안의 원소가 임시 객체를 깊은 복사: 1000칸 할당 + 1000칸 복사
③ 문장 끝              임시 객체 소멸: 1000칸 해제
```

②에서 1000칸을 복사한 원본은 ③에서 곧바로 버려졌습니다. 어차피 사라질 객체라면 블록을 새로 만들 필요 없이, 그 객체의 블록을 `vector` 안의 원소가 넘겨받으면 됩니다. 그러려면 원본이 "곧 사라질 객체"인지 구분하는 방법(22-10)과, 곧 사라질 객체에서 자원을 넘겨받는 생성자(22-11)가 필요합니다.

### 22-10 왼값과 오른값

C++의 식은 둘로 나뉩니다.

- **왼값**: 이름이 있어서 그 식이 끝난 뒤에도 다시 가리킬 수 있는 것입니다. 변수 `hp`, 배열 원소 `scores[0]`, 역참조 `*p`처럼 `=`의 왼쪽에 올 수 있습니다.
- **오른값**: 식을 계산하는 동안만 있는 임시 값입니다. 리터럴 `5`, 계산 결과 `hp + 1`, `name + "!"`, 함수가 값으로 돌려준 `MakeBoard(3)`, 이름 없이 만든 `ScoreBoard(2)`처럼 `=`의 오른쪽에만 올 수 있습니다.

오른값은 그 문장이 끝나면 사라지고 다른 곳에서 다시 가리킬 방법도 없습니다. 22-9에서 찾던 "곧 사라질 객체"가 바로 오른값입니다.

Chapter 08의 참조 `T&`는 왼값에만 붙습니다. 여기에 오른값에만 붙는 **오른값 참조** `T&&`가 더해집니다. `int& r = 5;`나 `int&& rr = x;`처럼 맞지 않는 쪽에 붙이면 컴파일 오류가 납니다.

```text
error C2440: '초기화 중': 'int'에서 'int &'(으)로 변환할 수 없습니다.
note: 비const 참조는 lvalue에만 바인딩할 수 있습니다.
error C2440: '초기화 중': 'int'에서 'int &&'(으)로 변환할 수 없습니다.
note: lvalue를 rvalue 참조에 바인딩할 수 없습니다.
```

| 참조 | 왼값에 붙음 | 오른값에 붙음 | 쓰임 |
|---|---|---|---|
| `T&` | 예 | 아니요 | 호출한 쪽의 변수를 바꿀 때 |
| `const T&` | 예 | 예 | 읽기만 할 때. 무엇이든 받음 |
| `T&&` | 아니요 | 예 | 곧 사라질 객체를 받을 때 |

같은 이름의 함수를 `const T&`와 `T&&`로 오버로딩하면, 컴파일러는 인자가 왼값이면 `const T&` 버전을, 오른값이면 `T&&` 버전을 고릅니다. 오른값은 두 버전에 모두 붙을 수 있지만 `T&&` 쪽이 더 잘 맞는 것으로 봅니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

void Inspect(const string& s)
{
    cout << "왼값 버전: " << s << endl;
}

void Inspect(string&& s)
{
    cout << "오른값 버전: " << s << endl;
}

int main()
{
    string name = "Arin";
    Inspect(name);
    Inspect(name + "!");
    Inspect(string("Bora"));
    Inspect("Potion");
    return 0;
}
```

**실행 결과**

```text
왼값 버전: Arin
오른값 버전: Arin!
오른값 버전: Bora
오른값 버전: Potion
```

- `name`은 이름이 있는 왼값이라 `const string&` 버전이 불립니다.
- `name + "!"`와 `string("Bora")`는 임시 객체라 `string&&` 버전이 불립니다.
- `"Potion"`은 `string`으로 바꾸는 임시 객체가 만들어지고, 그 임시 객체가 오른값이라 `string&&` 버전이 불립니다.

`string&&` 버전 안에서는 "이 인자는 호출이 끝나면 버려진다"는 것을 알고 있으므로, 그 내용을 가져가도 아무도 손해를 보지 않습니다. 이 사실을 생성자에 쓰면 이동 생성자가 됩니다.

### 22-11 이동 생성자

**이동 생성자**는 같은 클래스의 오른값을 `T&&`로 받아, 그 객체의 자원을 넘겨받아 새 객체를 만드는 생성자입니다. 복사 생성자가 블록을 새로 만들어 내용을 복사한다면, 이동 생성자는 원본의 포인터를 그대로 가져오고 원본의 포인터를 비웁니다.

```cpp
    ScoreBoard(ScoreBoard&& other) noexcept
        : m_data(other.m_data), m_size(other.m_size)
    {
        other.m_data = nullptr;
        other.m_size = 0;
    }
```

| 줄 | 하는 일 |
|---|---|
| `ScoreBoard(ScoreBoard&& other)` | 오른값만 받음. `const`가 없어야 `other`를 비울 수 있음 |
| `noexcept` | 이 함수는 예외를 던지지 않는다는 약속(Chapter 20). 필요한 이유는 22-14 |
| `m_data(other.m_data)` | 블록의 주소를 그대로 가져옴. `new`도 복사도 없음 |
| `other.m_data = nullptr;` | 원본이 더 이상 블록을 갖지 않게 함 |

원본을 비우는 줄이 가장 중요합니다. 비우지 않으면 원본의 소멸자가 넘겨준 블록을 `delete[]`해서 22-3의 이중 해제가 그대로 일어납니다. `nullptr`로 비워 두면 원본의 소멸자는 `delete[] nullptr;`을 실행하는데, 이것은 아무 일도 하지 않으므로 안전합니다.

```text
이동 전                              이동 후
temp.m_data ──▶ [1000칸]             temp.m_data: nullptr
                                     원소.m_data ──▶ [1000칸]   블록은 그대로, 주인만 바뀜
```

22-9의 프로그램에 이동 생성자를 더하고 `main`은 그대로 둔 채 다시 실행합니다. 소멸자는 빈 객체일 때 다르게 출력하게 했습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

class ScoreBoard
{
public:
    explicit ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << "할당 " << m_size << "칸" << endl;
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "깊은 복사 " << m_size << "칸" << endl;
    }

    ScoreBoard(ScoreBoard&& other) noexcept
        : m_data(other.m_data), m_size(other.m_size)
    {
        other.m_data = nullptr;
        other.m_size = 0;
        cout << "이동 " << m_size << "칸" << endl;
    }

    ScoreBoard& operator=(const ScoreBoard&) = delete;

    ~ScoreBoard()
    {
        if (m_data == nullptr)
        {
            cout << "빈 객체 소멸" << endl;
        }
        else
        {
            cout << "해제 " << m_size << "칸" << endl;
        }
        delete[] m_data;
    }

private:
    int* m_data;
    int m_size;
};

ScoreBoard MakeBoard(int size)
{
    return ScoreBoard(size);
}

int main()
{
    vector<ScoreBoard> boards;
    boards.reserve(2);
    cout << "--- push_back" << endl;
    boards.push_back(MakeBoard(1000));
    cout << "--- main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
--- push_back
할당 1000칸
이동 1000칸
빈 객체 소멸
--- main 끝
해제 1000칸
```

| 단계 | 22-9: 복사만 있음 | 22-11: 이동 생성자 추가 |
|---|---|---|
| 임시 객체 | 1000칸 할당 | 1000칸 할당 |
| `vector` 안 원소 | 1000칸 할당과 복사 | 포인터 두 개 대입 |
| 임시 객체 소멸 | 1000칸 해제 | 빈 객체라 해제 없음 |
| 전체 할당 | 2번 | 1번 |

`main`은 한 글자도 바뀌지 않았습니다. `push_back`에 넘긴 것이 오른값이라 컴파일러가 이동 생성자를 골랐습니다. 이동 생성자가 없던 22-9에서는 오른값도 `const ScoreBoard&`에 붙을 수 있으므로 복사 생성자가 대신 쓰였습니다.

### 22-12 이동 대입 연산자

이미 있는 객체에 오른값을 대입하는 `b = MakeBoard(4);`에도 같은 낭비가 있습니다. 복사 대입 연산자만 있으면 임시 객체를 깊은 복사한 뒤 임시 객체를 버립니다. **이동 대입 연산자**는 오른값을 `T&&`로 받아 그 자원을 넘겨받는 대입 연산자입니다. 하는 일은 이동 생성자와 복사 대입을 합친 것입니다.

1. 자기 대입이면 아무것도 하지 않습니다.
2. 지금 가진 블록을 해제합니다.
3. 원본의 포인터와 크기를 가져옵니다.
4. 원본을 비웁니다.
5. `*this`를 참조로 돌려줍니다.

```cpp
#include <iostream>
using namespace std;

class ScoreBoard
{
public:
    explicit ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << "할당 " << m_size << "칸" << endl;
    }

    ScoreBoard(const ScoreBoard&) = delete;
    ScoreBoard& operator=(const ScoreBoard&) = delete;

    ScoreBoard& operator=(ScoreBoard&& other) noexcept
    {
        if (this == &other)
        {
            return *this;
        }
        delete[] m_data;
        cout << "이동 대입: " << m_size << "칸 해제, " << other.m_size << "칸 넘겨받음" << endl;
        m_data = other.m_data;
        m_size = other.m_size;
        other.m_data = nullptr;
        other.m_size = 0;
        return *this;
    }

    ~ScoreBoard()
    {
        if (m_data == nullptr)
        {
            cout << "빈 객체 소멸" << endl;
        }
        else
        {
            cout << "해제 " << m_size << "칸" << endl;
        }
        delete[] m_data;
    }

private:
    int* m_data;
    int m_size;
};

ScoreBoard MakeBoard(int size)
{
    return ScoreBoard(size);
}

int main()
{
    ScoreBoard b(2);
    cout << "--- b = MakeBoard(4);" << endl;
    b = MakeBoard(4);
    cout << "--- b = ScoreBoard(6);" << endl;
    b = ScoreBoard(6);
    cout << "--- main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
할당 2칸
--- b = MakeBoard(4);
할당 4칸
이동 대입: 2칸 해제, 4칸 넘겨받음
빈 객체 소멸
--- b = ScoreBoard(6);
할당 6칸
이동 대입: 4칸 해제, 6칸 넘겨받음
빈 객체 소멸
--- main 끝
해제 6칸
```

- `b = MakeBoard(4);`: 오른쪽이 오른값이라 이동 대입 연산자가 불립니다. `b`의 2칸 블록을 해제하고 임시 객체의 4칸 블록을 가져옵니다. 임시 객체는 빈 채로 소멸합니다.
- 할당은 프로그램 전체에서 세 번뿐이고, 칸을 복사하는 일은 한 번도 없습니다.
- 오른쪽이 이름 있는 왼값 `c`인 `b = c;`라면 복사 대입 연산자가 불려야 합니다. `c`는 앞으로도 쓸 객체이므로 자원을 가져가면 안 됩니다. 이 예제는 복사 대입을 삭제했으므로 `b = c;`는 C2280 오류가 됩니다.

오른값은 보통 임시 객체라 자기 자신일 수 없지만, 22-13의 `std::move`를 쓰면 `a = std::move(a);`처럼 왼값을 오른값으로 넘길 수 있습니다. 그래서 이동 대입에도 자기 대입 검사를 둡니다. 검사가 없으면 2번에서 자기 블록을 해제한 뒤 3번에서 해제된 주소를 다시 가져옵니다.

### 22-13 `std::move`

이름이 있는 왼값이라도 "이 객체는 더 이상 쓰지 않으니 자원을 가져가도 된다"고 알려 주고 싶을 때가 있습니다. 그때 쓰는 것이 Chapter 10에서 `unique_ptr`를 넘길 때 쓴 `std::move`이며, `<utility>`에 있습니다.

이름과 달리 `std::move`는 아무것도 옮기지 않습니다. 하는 일은 인자를 오른값 참조로 바꾸는 캐스트 하나뿐이어서, `std::move(a)`는 `static_cast<ScoreBoard&&>(a)`와 같습니다. 결과가 오른값이므로 오버로딩에서 이동 생성자나 이동 대입 연산자가 선택되고, 자원을 실제로 옮기는 일은 그 함수들이 합니다.

```cpp
#include <iostream>
#include <utility>
using namespace std;

class ScoreBoard
{
public:
    explicit ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "깊은 복사 " << m_size << "칸" << endl;
    }

    ScoreBoard(ScoreBoard&& other) noexcept
        : m_data(other.m_data), m_size(other.m_size)
    {
        other.m_data = nullptr;
        other.m_size = 0;
        cout << "이동 " << m_size << "칸" << endl;
    }

    ScoreBoard& operator=(const ScoreBoard&) = delete;

    ScoreBoard& operator=(ScoreBoard&& other) noexcept
    {
        if (this != &other)
        {
            delete[] m_data;
            m_data = other.m_data;
            m_size = other.m_size;
            other.m_data = nullptr;
            other.m_size = 0;
        }
        return *this;
    }

    ~ScoreBoard()
    {
        delete[] m_data;
    }

    int GetSize() const
    {
        return m_size;
    }

private:
    int* m_data;
    int m_size;
};

int main()
{
    ScoreBoard a(3);
    ScoreBoard c = std::move(a);
    cout << "a: " << a.GetSize() << "칸, c: " << c.GetSize() << "칸" << endl;

    a = ScoreBoard(2);
    cout << "다시 대입한 a: " << a.GetSize() << "칸" << endl;

    const ScoreBoard fixed(4);
    ScoreBoard d = std::move(fixed);
    cout << "fixed: " << fixed.GetSize() << "칸, d: " << d.GetSize() << "칸" << endl;
    return 0;
}
```

**실행 결과**

```text
이동 3칸
a: 0칸, c: 3칸
다시 대입한 a: 2칸
깊은 복사 4칸
fixed: 4칸, d: 4칸
```

- `ScoreBoard c = std::move(a);`에서 `이동`이 출력됐고 `a`는 0칸, 곧 빈 객체가 됐습니다.
- 빈 `a`에 `ScoreBoard(2)`를 대입하자 다시 정상으로 쓸 수 있게 됐습니다.
- `const` 객체 `fixed`에 `std::move`를 썼더니 `깊은 복사`가 출력됐고 `fixed`는 4칸 그대로입니다.

이동된 객체는 사라지지 않습니다. 여전히 살아 있고 수명이 끝나면 소멸자도 불립니다. 다만 내용을 넘겨준 뒤라 비어 있습니다. 표준 라이브러리는 이 상태를 "유효하지만 값은 정해지지 않은 상태"라고 부릅니다.

| 이동된 객체에 하는 일 | 괜찮은가 |
|---|---|
| 소멸되게 두기 | 예 |
| 새 값을 대입하기 `a = ScoreBoard(2);` | 예 |
| 값을 읽거나 원소에 접근하기 | 아니요 |

`ScoreBoard`는 이동된 뒤 0칸이 되도록 직접 만들었지만, 다른 클래스는 어떤 상태가 될지 정해져 있지 않습니다. `std::move`를 쓴 변수는 새 값을 넣기 전까지 쓰지 않습니다.

`const` 객체가 복사된 이유는 `std::move(fixed)`의 결과가 `const ScoreBoard&&`이기 때문입니다. 이동 생성자의 `ScoreBoard&&`에는 `const`가 없어 붙을 수 없으므로, 컴파일러는 남은 후보인 복사 생성자 `const ScoreBoard&`를 오류도 경고도 없이 고릅니다. 이동은 원본을 비우는 일이라 `const`의 약속과 맞지 않습니다.

Chapter 10의 `auto b = std::move(a);`도 이제 설명할 수 있습니다. `unique_ptr`는 복사 생성자가 삭제되어 있고 이동 생성자만 있습니다. `std::move(a)`가 `a`를 오른값으로 바꾸자 이동 생성자가 선택됐고, 그 이동 생성자가 포인터를 `b`로 옮기고 `a`를 `nullptr`로 비웠습니다.

### 22-14 `noexcept`와 `vector`

Chapter 06에서 `vector`는 용량이 차면 더 큰 블록을 새로 잡고 원소를 옮긴다고 했습니다. 원소가 `ScoreBoard`라면 옮길 때 복사와 이동 가운데 무엇을 쓰는지 봅니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

class ScoreBoard
{
public:
    explicit ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "  깊은 복사 " << m_size << "칸" << endl;
    }

    ScoreBoard(ScoreBoard&& other) noexcept
        : m_data(other.m_data), m_size(other.m_size)
    {
        other.m_data = nullptr;
        other.m_size = 0;
        cout << "  이동 " << m_size << "칸" << endl;
    }

    ScoreBoard& operator=(const ScoreBoard&) = delete;
    ScoreBoard& operator=(ScoreBoard&&) = delete;

    ~ScoreBoard()
    {
        delete[] m_data;
    }

private:
    int* m_data;
    int m_size;
};

int main()
{
    vector<ScoreBoard> boards;
    for (int i = 1; i <= 3; i++)
    {
        cout << "push_back(ScoreBoard(" << i << "))" << endl;
        boards.push_back(ScoreBoard(i));
        cout << "  용량 " << boards.capacity() << endl;
    }
    return 0;
}
```

**실행 결과**

```text
push_back(ScoreBoard(1))
  이동 1칸
  용량 1
push_back(ScoreBoard(2))
  이동 2칸
  이동 1칸
  용량 2
push_back(ScoreBoard(3))
  이동 3칸
  이동 1칸
  이동 2칸
  용량 3
```

새 원소를 넣을 때마다 `이동`이 한 번 나오고, 용량이 차서 새 블록으로 옮길 때는 기존 원소도 `이동`합니다. 이동 생성자에서 `noexcept` 한 단어만 지우고 다시 실행하면 다음처럼 바뀝니다.

```text
push_back(ScoreBoard(1))
  이동 1칸
  용량 1
push_back(ScoreBoard(2))
  이동 2칸
  깊은 복사 1칸
  용량 2
push_back(ScoreBoard(3))
  이동 3칸
  깊은 복사 1칸
  깊은 복사 2칸
  용량 3
```

새 원소를 넣는 것은 여전히 이동이지만, 기존 원소를 옮길 때는 깊은 복사를 합니다. 이유는 Chapter 20의 예외입니다. 원소를 옮기다 중간에 예외가 나면 `vector`는 원래 상태로 돌아가야 합니다.

| 옮기는 방법 | 중간에 예외가 나면 |
|---|---|
| 복사 | 원래 블록의 원소는 그대로. 새 블록만 버리면 원래 상태 |
| 예외를 던질 수 있는 이동 | 앞 원소는 이미 비어 있어 되돌릴 수 없음 |
| `noexcept` 이동 | 중간에 실패하지 않음 |

그래서 `vector`는 이동 생성자가 `noexcept`라고 약속한 경우에만 이동하고, 그렇지 않으면 안전한 복사를 씁니다. 이동 생성자는 포인터를 옮기고 비우는 일뿐이라 실패할 일이 없으므로, 이동 생성자와 이동 대입 연산자에는 언제나 `noexcept`를 붙입니다. 원소 개수를 미리 알면 `reserve`로 옮기는 일 자체를 없앨 수 있습니다.

### 22-15 Rule of 5와 Rule of 0

이동 두 가지까지 더하면, 클래스가 자원을 다루는 방식을 정하는 특수 멤버 함수는 다섯 개입니다.

| 특수 멤버 함수 | 모양 | 불리는 때 |
|---|---|---|
| 소멸자 | `~ScoreBoard()` | 객체의 수명이 끝날 때 |
| 복사 생성자 | `ScoreBoard(const ScoreBoard&)` | 왼값으로 새 객체를 만들 때 |
| 복사 대입 연산자 | `ScoreBoard& operator=(const ScoreBoard&)` | 왼값을 대입할 때 |
| 이동 생성자 | `ScoreBoard(ScoreBoard&&) noexcept` | 오른값으로 새 객체를 만들 때 |
| 이동 대입 연산자 | `ScoreBoard& operator=(ScoreBoard&&) noexcept` | 오른값을 대입할 때 |

**Rule of 5**는 Rule of 3을 이동까지 넓힌 것입니다. 다섯 가운데 하나라도 직접 만들어야 하는 클래스는 다섯 개 모두를 직접 만들거나 `= default`, `= delete`로 어떻게 할지 밝혀 둡니다. 컴파일러가 다섯 함수를 언제나 만들어 주지는 않기 때문입니다.

| 직접 선언한 것 | 복사 생성자, 복사 대입 | 이동 생성자, 이동 대입 |
|---|---|---|
| 아무것도 없음 | 자동으로 만듦 | 자동으로 만듦 |
| 소멸자 | 자동으로 만듦 | 만들지 않음 |
| 복사 생성자나 복사 대입 | 선언하지 않은 쪽은 자동으로 만듦 | 만들지 않음 |
| 이동 생성자나 이동 대입 | 삭제됨 | 선언하지 않은 쪽은 만들지 않음 |

이동을 만들지 않는 경우가 위험합니다. 이동 생성자가 없으면 오른값도 복사 생성자의 `const T&`에 붙으므로, `std::move`를 써도 오류 없이 복사가 일어납니다. 빈 소멸자 하나만 써도 이렇게 됩니다.

**Rule of 0**

다섯 함수를 직접 쓰는 일은 길고 실수하기 쉽습니다. 더 좋은 방법은 다섯 함수가 필요 없게 만드는 것입니다. `string`, `vector`, `unique_ptr`는 복사와 이동을 각자 올바르게 합니다. 자원을 직접 `new`로 잡지 않고 이런 클래스에 맡기면 컴파일러가 만든 다섯 함수가 멤버마다 알맞은 복사와 이동을 불러 줍니다. **Rule of 0**은 "자원은 그것을 관리하는 클래스에 맡기고, 내 클래스에는 다섯 특수 멤버를 하나도 쓰지 않는다"는 규칙입니다. `ScoreBoard`를 `vector<int>` 멤버로 다시 씁니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

class ScoreBoard
{
public:
    explicit ScoreBoard(int size)
        : m_scores(size)
    {
    }

    void Set(int index, int value)
    {
        m_scores[index] = value;
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (int score : m_scores)
        {
            cout << " " << score;
        }
        cout << " (" << m_scores.size() << "칸)" << endl;
    }

private:
    vector<int> m_scores;
};

int main()
{
    ScoreBoard a(3);
    a.Set(0, 10);
    a.Set(1, 20);
    a.Set(2, 30);

    ScoreBoard b = a;
    b.Set(0, 99);

    ScoreBoard c(1);
    c = a;
    c = c;

    ScoreBoard d = std::move(a);

    a.Print("a");
    b.Print("b");
    c.Print("c");
    d.Print("d");
    return 0;
}
```

**실행 결과**

```text
a: (0칸)
b: 99 20 30 (3칸)
c: 10 20 30 (3칸)
d: 10 20 30 (3칸)
```

- `b`를 바꿔도 원본은 그대로입니다. `vector`의 복사가 깊은 복사입니다.
- `c = a;`와 자기 대입 `c = c;`도 올바르게 동작합니다. 자기 대입은 `vector`의 대입 연산자가 처리합니다.
- `std::move(a)`로 만든 `d`가 원소를 넘겨받았고, Visual Studio의 `vector`는 이동된 뒤 비어 있으므로 `a`는 0칸입니다.
- `new`와 `delete[]`가 없으므로 누수와 이중 해제가 생길 곳 자체가 없습니다. `m_scores(size)`는 Chapter 06의 `vector<int>(size)`처럼 `size`칸을 0으로 채웁니다.

| 규칙 | 언제 | 직접 쓰는 특수 멤버 |
|---|---|---|
| Rule of 0 | 거의 모든 클래스. 자원을 `vector`, `string`, `unique_ptr`에 맡김 | 없음 |
| Rule of 5 | 자원을 직접 관리하는 작은 클래스를 만들 때 | 다섯 개 모두 |
| Rule of 3 | 이동이 없던 옛 C++ 코드 | 소멸자와 복사 둘 |

Rule of 0으로 충분한 클래스인데 다섯 가운데 하나를 선언해야 하는 경우도 있습니다. 대표적인 것이 Chapter 14의 가상 소멸자입니다. `virtual ~Character() = default;`를 쓰면 소멸자를 직접 선언한 것이 되어 위 표대로 이동이 사라집니다. 이때 나머지 넷을 `= default`로 적어 "컴파일러가 만드는 것을 그대로 쓴다"고 밝히면 이동이 되살아납니다.

```cpp
class Character
{
public:
    virtual ~Character() = default;
    Character(const Character&) = default;
    Character& operator=(const Character&) = default;
    Character(Character&&) = default;
    Character& operator=(Character&&) = default;
};
```

### 22-16 값 반환과 복사 생략

22-1의 표대로라면 함수가 객체를 값으로 돌려줄 때 복사가 일어나야 합니다. 함수 안에서 만든 지역 객체를 돌려줄 때 실제로 무슨 일이 일어나는지 로그로 확인합니다.

```cpp
#include <iostream>
using namespace std;

class ScoreBoard
{
public:
    explicit ScoreBoard(int size)
        : m_data(new int[size]{}), m_size(size)
    {
        cout << "할당 " << m_size << "칸" << endl;
    }

    ScoreBoard(const ScoreBoard& other)
        : m_data(new int[other.m_size]), m_size(other.m_size)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "깊은 복사 " << m_size << "칸" << endl;
    }

    ScoreBoard(ScoreBoard&& other) noexcept
        : m_data(other.m_data), m_size(other.m_size)
    {
        other.m_data = nullptr;
        other.m_size = 0;
        cout << "이동 " << m_size << "칸" << endl;
    }

    ScoreBoard& operator=(const ScoreBoard&) = delete;
    ScoreBoard& operator=(ScoreBoard&&) = delete;

    ~ScoreBoard()
    {
        if (m_data == nullptr)
        {
            cout << "빈 객체 소멸" << endl;
        }
        else
        {
            cout << "해제 " << m_size << "칸" << endl;
        }
        delete[] m_data;
    }

    void Set(int index, int value)
    {
        m_data[index] = value;
    }

private:
    int* m_data;
    int m_size;
};

ScoreBoard MakeBoard(int size)
{
    ScoreBoard board(size);
    board.Set(0, 100);
    cout << "MakeBoard에서 돌려줌" << endl;
    return board;
}

int main()
{
    ScoreBoard result = MakeBoard(3);
    cout << "main에서 받음" << endl;
    return 0;
}
```

**실행 결과**

```text
할당 3칸
MakeBoard에서 돌려줌
main에서 받음
해제 3칸
```

`깊은 복사`도 `이동`도 없고 할당과 해제가 한 번씩입니다. 컴파일러가 `board`를 처음부터 `main`의 `result` 자리에 만들어서, 돌려줄 때 옮길 것이 없었던 것입니다. 이렇게 복사나 이동을 아예 건너뛰는 것을 **복사 생략**이라고 합니다.

| 돌려주는 것 | 예 | 복사 생략 |
|---|---|---|
| 이름 없는 임시 객체 | `return ScoreBoard(size);` | C++17부터 반드시 일어남. 복사·이동 생성자가 없어도 됨 |
| 이름 있는 지역 객체 | `return board;` | 컴파일러가 할 수 있으면 함. 보장되지 않음 |

22-12의 `MakeBoard`는 복사 생성자가 삭제되어 있고 이동 생성자도 없는 클래스를 돌려줬는데 컴파일됐습니다. 첫 줄의 보장 덕분입니다. 이름 있는 지역 객체의 복사 생략은 빌드 설정에 따라 달라집니다. Visual Studio로 새로 만든 프로젝트는 준수 모드가 「예(/permissive-)」이고, 이 설정이면 Debug에서도 생략이 일어납니다. 생략이 되지 않는 설정에서는 깊은 복사 대신 이동이 한 번 일어납니다. `return board;`의 `board`는 곧 사라질 지역 객체이므로 컴파일러가 오른값처럼 다루기 때문입니다. 어느 쪽이든 깊은 복사는 없으므로, `vector`, `string`, 이동 생성자를 가진 클래스는 값으로 돌려줘도 비싸지 않습니다. Chapter 08에서 큰 `vector`를 값으로 돌려준 코드가 그대로 좋은 코드입니다.

이동을 확실히 하려고 `return std::move(board);`라고 쓰면 오히려 일이 늘어납니다. 위 프로그램의 `return` 줄만 바꾸면 다음처럼 출력됩니다.

```text
할당 3칸
MakeBoard에서 돌려줌
이동 3칸
빈 객체 소멸
main에서 받음
해제 3칸
```

복사 생략은 `return` 뒤에 지역 변수의 이름만 있을 때 일어납니다. `std::move(board)`는 이름이 아니라 캐스트 식이므로 생략이 막히고 이동이 한 번 더 생겼습니다. 지역 객체를 돌려줄 때는 `return 이름;`만 씁니다.

### 22-17 표준 라이브러리와 이동

표준 라이브러리의 클래스는 모두 이동 생성자와 이동 대입 연산자를 갖추고 있습니다. 일상 코드에서 이동을 쓰는 방법을 한 프로그램에 모았습니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <utility>
#include <vector>
using namespace std;

class Player
{
public:
    explicit Player(string name)
        : m_name(std::move(name))
    {
    }

    string GetName() const
    {
        return m_name;
    }

private:
    string m_name;
};

int main()
{
    vector<string> items;
    string line = "Potion";
    items.push_back(line);
    items.push_back(std::move(line));
    cout << "items: " << items[0] << ", " << items[1] << endl;
    cout << "line: [" << line << "]" << endl;

    string name = "Arin";
    Player p1(name);
    Player p2(std::move(name));
    cout << "p1: " << p1.GetName() << ", p2: " << p2.GetName() << ", name: [" << name << "]" << endl;

    vector<Player> party;
    party.emplace_back("Bora");
    cout << "party[0]: " << party[0].GetName() << endl;

    vector<unique_ptr<Player>> field;
    unique_ptr<Player> boss = make_unique<Player>("Dragon");
    field.push_back(std::move(boss));
    field.push_back(make_unique<Player>("Slime"));
    cout << "field: " << field[0]->GetName() << ", " << field[1]->GetName() << endl;
    cout << "boss가 비었나: " << boolalpha << (boss == nullptr) << endl;
    return 0;
}
```

**실행 결과**

```text
items: Potion, Potion
line: []
p1: Arin, p2: Arin, name: []
party[0]: Bora
field: Dragon, Slime
boss가 비었나: true
```

| 코드 | 하는 일 |
|---|---|
| `items.push_back(line)` | `line`을 복사. `line`은 그대로 |
| `items.push_back(std::move(line))` | `line`의 내용을 `vector` 안으로 옮김. 이 뒤로 `line`은 새 값을 넣기 전까지 쓰지 않음 |
| `Player(string name) : m_name(std::move(name))` | 값으로 받은 매개변수를 멤버로 옮김 |
| `party.emplace_back("Bora")` | 생성자 인자를 넘겨 `vector` 안에서 바로 객체를 만듦. 임시 객체와 이동이 없음 |
| `field.push_back(std::move(boss))` | 복사할 수 없는 `unique_ptr`의 소유권을 `vector`로 넘김. `boss`는 `nullptr`가 됨 |
| `field.push_back(make_unique<Player>("Slime"))` | `make_unique`가 돌려준 값은 처음부터 오른값이라 `std::move`가 필요 없음 |

생성자가 받은 문자열을 멤버에 보관할 때 `const string&`로 받으면 호출하는 쪽이 무엇을 넘기든 `m_name(name)`에서 한 번 복사합니다. 값으로 받아서 `std::move`로 멤버에 넣으면, 왼값 `name`을 넘긴 `p1`은 매개변수를 만들 때 한 번 복사하고, `std::move(name)`을 넘긴 `p2`는 복사 없이 이동만 두 번 합니다. `string`의 이동은 포인터 몇 개를 옮기는 일이라 거의 비용이 없습니다. 받은 값을 멤버로 보관할 때는 값으로 받아서 `std::move`로 넣고, 읽기만 하는 매개변수는 Chapter 08대로 `const string&`로 받습니다.

`emplace_back`은 생성자를 직접 부르므로 `explicit` 생성자도 쓸 수 있습니다. `party.push_back(name);`처럼 `Player`가 아닌 `string`을 넘기면 `string`을 `Player`로 바꾸는 암시적 변환이 필요하므로 22-8의 규칙대로 컴파일 오류입니다. `std::swap(a, b)`도 이동을 씁니다. 임시 객체 하나를 두고 이동 세 번으로 맞바꾸므로, 큰 객체도 할당과 복사 없이 맞바뀝니다.

### 22-18 종합: 직접 만드는 `DynamicArray`

`vector<int>`가 안에서 하는 일을 직접 만들어 봅니다. 원소 개수 `m_size`와 할당한 칸 수 `m_capacity`를 따로 두고, 칸이 차면 두 배 크기의 블록으로 옮깁니다(Chapter 06의 용량). 다섯 특수 멤버를 모두 직접 쓰고 로그를 찍어, 복사, 대입, 자기 대입, 이동, 값 반환, `vector`에 담기를 한 프로그램에서 시험합니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

class DynamicArray
{
public:
    explicit DynamicArray(int capacity = 2)
        : m_data(new int[capacity]), m_size(0), m_capacity(capacity)
    {
    }

    ~DynamicArray()
    {
        cout << "  [소멸] " << (m_data == nullptr ? "빈 객체" : "블록 해제") << endl;
        delete[] m_data;
    }

    DynamicArray(const DynamicArray& other)
        : m_data(new int[other.m_capacity]), m_size(other.m_size), m_capacity(other.m_capacity)
    {
        for (int i = 0; i < m_size; i++)
        {
            m_data[i] = other.m_data[i];
        }
        cout << "  [복사 생성] 원소 " << m_size << "개" << endl;
    }

    DynamicArray& operator=(const DynamicArray& other)
    {
        if (this == &other)
        {
            cout << "  [복사 대입] 자기 대입" << endl;
            return *this;
        }
        DynamicArray temp(other);
        swap(m_data, temp.m_data);
        swap(m_size, temp.m_size);
        swap(m_capacity, temp.m_capacity);
        cout << "  [복사 대입] 원소 " << m_size << "개" << endl;
        return *this;
    }

    DynamicArray(DynamicArray&& other) noexcept
        : m_data(other.m_data), m_size(other.m_size), m_capacity(other.m_capacity)
    {
        other.m_data = nullptr;
        other.m_size = 0;
        other.m_capacity = 0;
        cout << "  [이동 생성] 원소 " << m_size << "개" << endl;
    }

    DynamicArray& operator=(DynamicArray&& other) noexcept
    {
        if (this != &other)
        {
            delete[] m_data;
            m_data = other.m_data;
            m_size = other.m_size;
            m_capacity = other.m_capacity;
            other.m_data = nullptr;
            other.m_size = 0;
            other.m_capacity = 0;
            cout << "  [이동 대입] 원소 " << m_size << "개" << endl;
        }
        return *this;
    }

    void PushBack(int value)
    {
        if (m_size == m_capacity)
        {
            int newCapacity = (m_capacity == 0) ? 2 : m_capacity * 2;
            int* newData = new int[newCapacity];
            for (int i = 0; i < m_size; i++)
            {
                newData[i] = m_data[i];
            }
            delete[] m_data;
            m_data = newData;
            cout << "  [확장] 용량 " << m_capacity << " -> " << newCapacity << endl;
            m_capacity = newCapacity;
        }
        m_data[m_size] = value;
        m_size++;
    }

    int& operator[](int index)
    {
        return m_data[index];
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (int i = 0; i < m_size; i++)
        {
            cout << " " << m_data[i];
        }
        cout << " (원소 " << m_size << ", 용량 " << m_capacity << ")" << endl;
    }

private:
    int* m_data;
    int m_size;
    int m_capacity;
};

DynamicArray MakeSequence(int count)
{
    DynamicArray result;
    for (int i = 1; i <= count; i++)
    {
        result.PushBack(i);
    }
    return result;
}

int main()
{
    cout << "1) 원소 추가" << endl;
    DynamicArray a;
    a.PushBack(10);
    a.PushBack(20);
    a.PushBack(30);
    a.Print("a");

    cout << "2) 복사 생성, 복사 대입, 자기 대입" << endl;
    DynamicArray b = a;
    b[0] = 99;
    DynamicArray c;
    c = a;
    c = c;
    a.Print("a");
    b.Print("b");

    cout << "3) 이동 생성, 이동 대입" << endl;
    DynamicArray d = std::move(a);
    b = std::move(d);
    a.Print("a");
    b.Print("b");
    a.PushBack(7);
    a.Print("다시 쓴 a");

    cout << "4) 값 반환과 vector" << endl;
    DynamicArray e = MakeSequence(2);
    vector<DynamicArray> list;
    list.reserve(2);
    list.push_back(std::move(e));
    list.emplace_back(4);

    cout << "5) main 끝" << endl;
    return 0;
}
```

**실행 결과**

```text
1) 원소 추가
  [확장] 용량 2 -> 4
a: 10 20 30 (원소 3, 용량 4)
2) 복사 생성, 복사 대입, 자기 대입
  [복사 생성] 원소 3개
  [복사 생성] 원소 3개
  [복사 대입] 원소 3개
  [소멸] 블록 해제
  [복사 대입] 자기 대입
a: 10 20 30 (원소 3, 용량 4)
b: 99 20 30 (원소 3, 용량 4)
3) 이동 생성, 이동 대입
  [이동 생성] 원소 3개
  [이동 대입] 원소 3개
a: (원소 0, 용량 0)
b: 10 20 30 (원소 3, 용량 4)
  [확장] 용량 0 -> 2
다시 쓴 a: 7 (원소 1, 용량 2)
4) 값 반환과 vector
  [이동 생성] 원소 2개
5) main 끝
  [소멸] 블록 해제
  [소멸] 블록 해제
  [소멸] 빈 객체
  [소멸] 빈 객체
  [소멸] 블록 해제
  [소멸] 블록 해제
  [소멸] 블록 해제
```

| 단계 | 확인할 것 |
|---|---|
| 1 | 용량 2가 차자 4로 확장. `vector`가 용량을 늘리는 방식 |
| 2 | 복사 생성은 깊은 복사라 `b[0] = 99`가 `a`를 바꾸지 않음. 복사 대입은 `temp`를 거치므로 `[복사 생성]`이 먼저 찍히고, 맞바꾼 뒤 `temp`가 `c`의 옛 블록을 해제함. 자기 대입은 검사로 건너뜀 |
| 3 | 이동 생성으로 `d`가 `a`의 블록을, 이동 대입으로 `b`가 그 블록을 넘겨받음. 빈 `a`도 `PushBack`하면 용량 0에서 2로 확장되어 다시 쓸 수 있음 |
| 4 | `MakeSequence`는 복사 생략으로 복사도 이동도 없음. `push_back(std::move(e))`는 이동 생성, `emplace_back(4)`는 그 자리에서 생성 |
| 5 | 지역 객체가 만들어진 반대 순서로 소멸. 이동된 객체는 `빈 객체`로 소멸 |

이동 생성자에서 원본의 `m_capacity`까지 0으로 만든 이유가 3단계에 있습니다. 용량을 그대로 두면 빈 `a`가 "칸이 남았다"고 생각해 `nullptr` 위치에 값을 쓰게 됩니다. 이동된 객체도 새 값을 넣으면 다시 쓸 수 있으려면 "아무것도 갖지 않은 올바른 상태"로 남겨야 합니다.

이 클래스는 한 줄만 틀려도 누수나 이중 해제가 생깁니다. 실제 코드에서는 이 일을 `vector<int>`가 하므로 22-15의 Rule of 0을 따르면 됩니다. 직접 만들어 본 경험은 `vector`의 복사가 왜 비싸고 이동이 왜 싼지, `std::move`를 쓴 변수를 왜 다시 읽으면 안 되는지 판단하는 데 쓰입니다. `operator[]`의 `const` 버전과 읽기 전용 접근 설계는 Chapter 23에서 다룹니다.

## 연습문제

### 쉬움

#### 1. 복사 횟수 세기

`Coin` 클래스에 복사 생성자와 복사 대입 연산자를 직접 만들어, 불릴 때마다 정적 멤버 `s_copyCount`, `s_assignCount`를 1씩 늘리세요. `main`에서 다른 객체로 초기화, 대입, 값으로 넘기기, 이미 있는 객체를 값으로 돌려주기를 한 번씩 한 뒤 두 횟수를 출력합니다.

**입력 예**

없음

**출력 예**

```text
복사 생성 3번, 복사 대입 1번
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

class Coin
{
public:
    Coin()
    {
    }

    Coin(const Coin& other)
    {
        s_copyCount++;
    }

    Coin& operator=(const Coin& other)
    {
        s_assignCount++;
        return *this;
    }

    static int s_copyCount;
    static int s_assignCount;
};

int Coin::s_copyCount = 0;
int Coin::s_assignCount = 0;

void Spend(Coin coin)
{
}

Coin Copy(const Coin& coin)
{
    return coin;
}

int main()
{
    Coin a;
    Coin b = a;
    b = a;
    Spend(a);
    Coin c = Copy(a);
    cout << "복사 생성 " << Coin::s_copyCount << "번, 복사 대입 " << Coin::s_assignCount << "번" << endl;
    return 0;
}
```

초기화, 값으로 넘기기, 값으로 돌려주기의 세 곳이 복사 생성자를 부르고, 이미 있는 `b`에 대입하는 한 곳만 복사 대입 연산자를 부릅니다.

</details>

#### 2. 깊은 복사 생성자

`int` 배열을 `new[]`로 소유하는 `Bag` 클래스에 깊은 복사를 하는 복사 생성자를 만드세요. 원본 `a`에 1, 2, 3을 넣고 `Bag b = a;`로 복사한 뒤 `b`의 첫 칸을 100으로 바꿔도 `a`가 그대로인지 출력합니다.

**입력 예**

없음

**출력 예**

```text
a: 1 2 3
b: 100 2 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Bag
{
public:
    explicit Bag(int count)
        : m_items(new int[count]{}), m_count(count)
    {
    }

    Bag(const Bag& other)
        : m_items(new int[other.m_count]), m_count(other.m_count)
    {
        for (int i = 0; i < m_count; i++)
        {
            m_items[i] = other.m_items[i];
        }
    }

    Bag& operator=(const Bag&) = delete;

    ~Bag()
    {
        delete[] m_items;
    }

    void Set(int index, int value)
    {
        m_items[index] = value;
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (int i = 0; i < m_count; i++)
        {
            cout << " " << m_items[i];
        }
        cout << endl;
    }

private:
    int* m_items;
    int m_count;
};

int main()
{
    Bag a(3);
    a.Set(0, 1);
    a.Set(1, 2);
    a.Set(2, 3);

    Bag b = a;
    b.Set(0, 100);

    a.Print("a");
    b.Print("b");
    return 0;
}
```

복사 생성자가 `new int[other.m_count]`로 자기 블록을 따로 할당하고 원소를 한 칸씩 복사하므로 두 객체가 서로 다른 블록을 가집니다. 쓰지 않는 복사 대입은 `= delete`로 막아 얕은 복사가 끼어들 틈을 없앴습니다.

</details>

#### 3. 자기 대입을 견디는 복사 대입

2번의 `Bag`에 자기 대입 검사가 있는 복사 대입 연산자를 만드세요. `b = a;`, `c = b = a;`, `a = a;`를 차례로 한 뒤 세 객체를 출력합니다. 자기 대입일 때는 `자기 대입`을 출력합니다.

**입력 예**

없음

**출력 예**

```text
자기 대입
a: 1 2 3
b: 1 2 3
c: 1 2 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
using namespace std;

class Bag
{
public:
    explicit Bag(int count)
        : m_items(new int[count]{}), m_count(count)
    {
    }

    Bag(const Bag& other)
        : m_items(new int[other.m_count]), m_count(other.m_count)
    {
        for (int i = 0; i < m_count; i++)
        {
            m_items[i] = other.m_items[i];
        }
    }

    Bag& operator=(const Bag& other)
    {
        if (this == &other)
        {
            cout << "자기 대입" << endl;
            return *this;
        }
        delete[] m_items;
        m_count = other.m_count;
        m_items = new int[m_count];
        for (int i = 0; i < m_count; i++)
        {
            m_items[i] = other.m_items[i];
        }
        return *this;
    }

    ~Bag()
    {
        delete[] m_items;
    }

    void Set(int index, int value)
    {
        m_items[index] = value;
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (int i = 0; i < m_count; i++)
        {
            cout << " " << m_items[i];
        }
        cout << endl;
    }

private:
    int* m_items;
    int m_count;
};

int main()
{
    Bag a(3);
    a.Set(0, 1);
    a.Set(1, 2);
    a.Set(2, 3);

    Bag b(1);
    Bag c(5);
    b = a;
    c = b = a;
    a = a;

    a.Print("a");
    b.Print("b");
    c.Print("c");
    return 0;
}
```

`this == &other` 검사가 없으면 `a = a;`에서 자기 블록을 먼저 해제해 값이 사라집니다. `*this`를 참조로 돌려주므로 `c = b = a;`가 `b = a` 다음 `c = b`로 이어집니다.

</details>

#### 4. 어느 버전이 불릴까

`Describe(const string& s)`와 `Describe(string&& s)`를 만들어 각각 `왼값:`, `오른값:` 뒤에 문자열을 출력하게 하세요. `string item = "Sword";`를 두고 `Describe(item)`, `Describe(item + "+1")`, `Describe("Shield")`, `Describe(std::move(item))`을 차례로 부릅니다.

**입력 예**

없음

**출력 예**

```text
왼값: Sword
오른값: Sword+1
오른값: Shield
오른값: Sword
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

void Describe(const string& s)
{
    cout << "왼값: " << s << endl;
}

void Describe(string&& s)
{
    cout << "오른값: " << s << endl;
}

int main()
{
    string item = "Sword";
    Describe(item);
    Describe(item + "+1");
    Describe("Shield");
    Describe(std::move(item));
    return 0;
}
```

`item + "+1"`은 `+`가 만든 임시 객체, `"Shield"`는 `string`으로 바뀐 임시 객체라 오른값입니다. `std::move(item)`은 이름 있는 `item`을 오른값으로 바꾸는 캐스트일 뿐이고, `Describe`가 내용을 가져가지 않았으므로 `item`은 그대로 `Sword`입니다.

</details>

#### 5. 이동 생성자

2번의 `Bag`에 이동 생성자를 더하세요. 이동 생성자는 `이동`을 출력하고 원본을 비웁니다. `Bag b = std::move(a);` 뒤 두 객체의 원소 수를 출력합니다.

**입력 예**

없음

**출력 예**

```text
이동
a: 0개, b: 3개
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <utility>
using namespace std;

class Bag
{
public:
    explicit Bag(int count)
        : m_items(new int[count]{}), m_count(count)
    {
    }

    Bag(const Bag& other)
        : m_items(new int[other.m_count]), m_count(other.m_count)
    {
        for (int i = 0; i < m_count; i++)
        {
            m_items[i] = other.m_items[i];
        }
        cout << "복사" << endl;
    }

    Bag(Bag&& other) noexcept
        : m_items(other.m_items), m_count(other.m_count)
    {
        other.m_items = nullptr;
        other.m_count = 0;
        cout << "이동" << endl;
    }

    Bag& operator=(const Bag&) = delete;
    Bag& operator=(Bag&&) = delete;

    ~Bag()
    {
        delete[] m_items;
    }

    int GetCount() const
    {
        return m_count;
    }

private:
    int* m_items;
    int m_count;
};

int main()
{
    Bag a(3);
    Bag b = std::move(a);
    cout << "a: " << a.GetCount() << "개, b: " << b.GetCount() << "개" << endl;
    return 0;
}
```

이동 생성자는 블록의 주소만 가져오고 원본의 포인터를 `nullptr`로 비웁니다. 그래서 `a`의 소멸자는 `delete[] nullptr;`을 실행해 아무 일도 하지 않고, 블록은 `b`의 소멸자가 한 번만 해제합니다.

</details>

### 보통

#### 6. `Text` 클래스: Rule of 5

`char*`로 문자열을 소유하는 `Text` 클래스를 Rule of 5에 맞게 만드세요. 생성자는 `const char*`를 받아 `strlen`, `strcpy_s`로 복사하고, 복사 생성자와 복사 대입은 깊은 복사, 이동 생성자와 이동 대입은 원본을 비웁니다. 복사·이동마다 한 줄씩 출력합니다. `main`은 복사 생성, 복사 대입, 이동 생성, 이동 대입을 한 번씩 하고 각 객체의 내용을 출력합니다. 빈 객체는 `(빈)`으로 출력합니다.

**입력 예**

없음

**출력 예**

```text
복사 생성: Potion
복사 생성: Potion
복사 대입: Potion
이동 생성: Potion
이동 대입: Potion
a: Potion
b: (빈)
c: Potion
d: (빈)
```

<details><summary>정답</summary>

```cpp
#include <cstring>
#include <iostream>
#include <utility>
using namespace std;

class Text
{
public:
    explicit Text(const char* s)
        : m_length(strlen(s))
    {
        m_data = new char[m_length + 1];
        strcpy_s(m_data, m_length + 1, s);
    }

    ~Text()
    {
        delete[] m_data;
    }

    Text(const Text& other)
        : m_length(other.m_length)
    {
        m_data = new char[m_length + 1];
        strcpy_s(m_data, m_length + 1, other.m_data);
        cout << "복사 생성: " << m_data << endl;
    }

    Text& operator=(const Text& other)
    {
        if (this != &other)
        {
            Text temp(other);
            swap(m_data, temp.m_data);
            swap(m_length, temp.m_length);
            cout << "복사 대입: " << m_data << endl;
        }
        return *this;
    }

    Text(Text&& other) noexcept
        : m_data(other.m_data), m_length(other.m_length)
    {
        other.m_data = nullptr;
        other.m_length = 0;
        cout << "이동 생성: " << m_data << endl;
    }

    Text& operator=(Text&& other) noexcept
    {
        if (this != &other)
        {
            delete[] m_data;
            m_data = other.m_data;
            m_length = other.m_length;
            other.m_data = nullptr;
            other.m_length = 0;
            cout << "이동 대입: " << m_data << endl;
        }
        return *this;
    }

    void Print(const char* label) const
    {
        cout << label << ": " << (m_data == nullptr ? "(빈)" : m_data) << endl;
    }

private:
    char* m_data;
    size_t m_length;
};

int main()
{
    Text a("Potion");
    Text b = a;
    Text c("Sword");
    c = a;
    Text d = std::move(b);
    c = std::move(d);

    a.Print("a");
    b.Print("b");
    c.Print("c");
    d.Print("d");
    return 0;
}
```

`strlen`과 `strcpy_s`는 C에서 쓰던 함수이고 `<cstring>`에 있습니다. 끝의 널 문자 자리 때문에 `m_length + 1`칸을 할당합니다. 복사 대입은 `temp`를 거치므로 `복사 생성`이 먼저 한 줄 찍힙니다. `b`와 `d`는 내용을 넘겨준 뒤라 `(빈)`입니다.

</details>

#### 7. `Text` 클래스: Rule of 0

6번의 `Text`를 `string` 멤버 하나로 다시 만들어 특수 멤버를 하나도 쓰지 마세요. 생성자는 `string`을 값으로 받아 `std::move`로 멤버에 넣습니다. 6번과 같은 `main`을 실행하되, 로그 대신 마지막 출력만 비교합니다. 이동된 `string`이 비어 있으면 `(빈)`으로 출력합니다.

**입력 예**

없음

**출력 예**

```text
a: Potion
b: (빈)
c: Potion
d: (빈)
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

class Text
{
public:
    explicit Text(string s)
        : m_data(std::move(s))
    {
    }

    void Print(const string& label) const
    {
        cout << label << ": " << (m_data.empty() ? "(빈)" : m_data) << endl;
    }

private:
    string m_data;
};

int main()
{
    Text a("Potion");
    Text b = a;
    Text c("Sword");
    c = a;
    Text d = std::move(b);
    c = std::move(d);

    a.Print("a");
    b.Print("b");
    c.Print("c");
    d.Print("d");
    return 0;
}
```

컴파일러가 만든 다섯 특수 멤버가 `string`의 복사와 이동을 부르므로 6번과 같은 결과가 나옵니다. 이동된 `string`이 빈 문자열이 되는 것은 Visual Studio의 동작이고, 표준은 "유효하지만 값은 정해지지 않은 상태"라고만 정합니다. 그래서 실제 코드에서는 이동된 `b`, `d`를 읽지 않습니다.

</details>

#### 8. 이동만 되는 `SoundHandle`

사운드 장치 번호 하나를 소유하는 `SoundHandle` 클래스를 만드세요. 복사는 `= delete`로 막고, 이동 생성자와 이동 대입 연산자는 `noexcept`로 만들어 원본의 번호를 0으로 비웁니다. 소멸자는 번호가 0이 아니면 `장치 N 닫기`를 출력합니다. `vector<SoundHandle>`에 `reserve(3)`을 한 뒤 `push_back(std::move(h))`와 `emplace_back`으로 세 개를 담고, 그다음 `pop_back`으로 하나를 꺼냅니다.

**입력 예**

없음

**출력 예**

```text
장치 1 열기
장치 2 열기
장치 3 열기
h의 번호: 0, 담긴 개수: 3
장치 3 닫기
main 끝
장치 1 닫기
장치 2 닫기
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <utility>
#include <vector>
using namespace std;

class SoundHandle
{
public:
    explicit SoundHandle(int id)
        : m_id(id)
    {
        cout << "장치 " << m_id << " 열기" << endl;
    }

    SoundHandle(const SoundHandle&) = delete;
    SoundHandle& operator=(const SoundHandle&) = delete;

    SoundHandle(SoundHandle&& other) noexcept
        : m_id(other.m_id)
    {
        other.m_id = 0;
    }

    SoundHandle& operator=(SoundHandle&& other) noexcept
    {
        if (this != &other)
        {
            Close();
            m_id = other.m_id;
            other.m_id = 0;
        }
        return *this;
    }

    ~SoundHandle()
    {
        Close();
    }

    int GetId() const
    {
        return m_id;
    }

private:
    void Close()
    {
        if (m_id != 0)
        {
            cout << "장치 " << m_id << " 닫기" << endl;
            m_id = 0;
        }
    }

    int m_id;
};

int main()
{
    vector<SoundHandle> sounds;
    sounds.reserve(3);

    SoundHandle h(1);
    sounds.push_back(std::move(h));
    sounds.emplace_back(2);
    sounds.emplace_back(3);
    cout << "h의 번호: " << h.GetId() << ", 담긴 개수: " << sounds.size() << endl;

    sounds.pop_back();
    cout << "main 끝" << endl;
    return 0;
}
```

복사를 막았으므로 `sounds.push_back(h);`는 C2280 오류가 됩니다. `std::move(h)`로 넘기면 이동 생성자가 번호를 가져가고 `h`는 0이 되어, `h`의 소멸자는 아무것도 닫지 않습니다. 장치는 `pop_back`과 `main` 끝에서 정확히 한 번씩 닫힙니다.

</details>

### 어려움

#### 9. 얕은 복사 버그 고치기

다음 `Inventory`는 `Item` 배열을 `new[]`로 소유하는데, 복사하면 프로그램이 멈춥니다. 원인을 설명하고, 특수 멤버를 하나도 쓰지 않는 Rule of 0 버전으로 고치세요. 고친 프로그램은 복사본에 아이템을 더해도 원본이 바뀌지 않아야 합니다.

```cpp
struct Item
{
    string name;
    int price;
};

class Inventory
{
public:
    explicit Inventory(int capacity)
        : m_items(new Item[capacity]), m_count(0), m_capacity(capacity)
    {
    }

    ~Inventory()
    {
        delete[] m_items;
    }

    void Add(const string& name, int price)
    {
        if (m_count < m_capacity)
        {
            m_items[m_count] = Item{ name, price };
            m_count++;
        }
    }

private:
    Item* m_items;
    int m_count;
    int m_capacity;
};
```

**입력 예**

없음

**출력 예**

```text
bag: Potion(50) Sword(300)
moved: Potion(50) Sword(300) Elixir(200)
```

<details><summary>정답</summary>

원인: 소멸자만 직접 만들고 복사 생성자와 복사 대입 연산자를 만들지 않아 Rule of 3을 어겼습니다. 컴파일러가 만든 복사는 `m_items`의 주소만 복사하므로, 복사본에 `Add`하면 원본과 함께 쓰는 배열에 써지고, 두 소멸자가 같은 배열을 `delete[]`해 이중 해제가 일어납니다. Rule of 3으로 고치려면 복사 생성자와 복사 대입을 깊은 복사로 만들어야 하지만, 배열을 `vector<Item>`에 맡기면 다섯 특수 멤버가 모두 필요 없어집니다.

```cpp
#include <iostream>
#include <string>
#include <utility>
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
    void Add(string name, int price)
    {
        m_items.push_back(Item{ std::move(name), price });
    }

    void Print(const string& label) const
    {
        cout << label << ":";
        for (const auto& item : m_items)
        {
            cout << " " << item.name << "(" << item.price << ")";
        }
        cout << endl;
    }

private:
    vector<Item> m_items;
};

int main()
{
    Inventory bag;
    bag.Add("Potion", 50);
    bag.Add("Sword", 300);

    Inventory copy = bag;
    copy.Add("Elixir", 200);

    Inventory moved = std::move(copy);

    bag.Print("bag");
    moved.Print("moved");
    return 0;
}
```

`vector`가 용량을 알아서 늘리므로 `m_count`, `m_capacity`, 용량 검사도 필요 없어졌습니다. 복사는 `vector`와 `string`의 깊은 복사가, 이동은 그들의 이동이 맡습니다.

</details>

#### 10. `Matrix`: 다섯 특수 멤버와 `+`

행 수와 열 수를 받아 `int` 칸을 `new[]` 블록 하나로 소유하는 `Matrix` 클래스를 만드세요. `r`행 `c`열 칸은 `m_data[r * m_cols + c]`입니다. 다섯 특수 멤버를 모두 직접 만들되 복사 생성, 복사 대입, 이동 생성, 이동 대입이 불릴 때마다 정적 멤버 횟수를 1씩 늘리고, 두 행렬을 더해 새 행렬을 돌려주는 `operator+`를 만드세요. `main`에서 다음을 한 뒤 결과 행렬과 네 횟수를 출력하고, 각 횟수가 나온 까닭을 설명하세요.

- `Matrix c = a + b;`
- `Matrix d(2, 2); d = a + b;`
- `Matrix e = c;`
- `d = e;`
- `Matrix f = std::move(e);`

**입력 예**

없음

**출력 예**

```text
11 2 
3 14 
복사 생성 1, 복사 대입 1, 이동 생성 1, 이동 대입 1
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <utility>
using namespace std;

class Matrix
{
public:
    Matrix(int rows, int cols)
        : m_data(new int[rows * cols]{}), m_rows(rows), m_cols(cols)
    {
    }

    ~Matrix()
    {
        delete[] m_data;
    }

    Matrix(const Matrix& other)
        : m_data(new int[other.m_rows * other.m_cols]), m_rows(other.m_rows), m_cols(other.m_cols)
    {
        for (int i = 0; i < m_rows * m_cols; i++)
        {
            m_data[i] = other.m_data[i];
        }
        s_copyCount++;
    }

    Matrix& operator=(const Matrix& other)
    {
        if (this != &other)
        {
            int* newData = new int[other.m_rows * other.m_cols];
            for (int i = 0; i < other.m_rows * other.m_cols; i++)
            {
                newData[i] = other.m_data[i];
            }
            delete[] m_data;
            m_data = newData;
            m_rows = other.m_rows;
            m_cols = other.m_cols;
        }
        s_copyAssignCount++;
        return *this;
    }

    Matrix(Matrix&& other) noexcept
        : m_data(other.m_data), m_rows(other.m_rows), m_cols(other.m_cols)
    {
        other.m_data = nullptr;
        other.m_rows = 0;
        other.m_cols = 0;
        s_moveCount++;
    }

    Matrix& operator=(Matrix&& other) noexcept
    {
        if (this != &other)
        {
            delete[] m_data;
            m_data = other.m_data;
            m_rows = other.m_rows;
            m_cols = other.m_cols;
            other.m_data = nullptr;
            other.m_rows = 0;
            other.m_cols = 0;
        }
        s_moveAssignCount++;
        return *this;
    }

    int& At(int r, int c)
    {
        return m_data[r * m_cols + c];
    }

    Matrix operator+(const Matrix& other) const
    {
        Matrix result(m_rows, m_cols);
        for (int i = 0; i < m_rows * m_cols; i++)
        {
            result.m_data[i] = m_data[i] + other.m_data[i];
        }
        return result;
    }

    void Print() const
    {
        for (int r = 0; r < m_rows; r++)
        {
            for (int c = 0; c < m_cols; c++)
            {
                cout << m_data[r * m_cols + c] << " ";
            }
            cout << endl;
        }
    }

    static int s_copyCount;
    static int s_copyAssignCount;
    static int s_moveCount;
    static int s_moveAssignCount;

private:
    int* m_data;
    int m_rows;
    int m_cols;
};

int Matrix::s_copyCount = 0;
int Matrix::s_copyAssignCount = 0;
int Matrix::s_moveCount = 0;
int Matrix::s_moveAssignCount = 0;

int main()
{
    Matrix a(2, 2);
    Matrix b(2, 2);
    a.At(0, 0) = 1;
    a.At(0, 1) = 2;
    a.At(1, 0) = 3;
    a.At(1, 1) = 4;
    b.At(0, 0) = 10;
    b.At(1, 1) = 10;

    Matrix c = a + b;
    Matrix d(2, 2);
    d = a + b;
    Matrix e = c;
    d = e;
    Matrix f = std::move(e);

    f.Print();
    cout << "복사 생성 " << Matrix::s_copyCount << ", 복사 대입 " << Matrix::s_copyAssignCount
         << ", 이동 생성 " << Matrix::s_moveCount << ", 이동 대입 " << Matrix::s_moveAssignCount << endl;
    return 0;
}
```

| 줄 | 불린 것 | 까닭 |
|---|---|---|
| `Matrix c = a + b;` | 없음 | `operator+`의 `result`가 복사 생략으로 곧바로 `c` 자리에 만들어짐 |
| `d = a + b;` | 이동 대입 1 | `a + b`는 오른값이고 `d`는 이미 있으므로 이동 대입 |
| `Matrix e = c;` | 복사 생성 1 | `c`는 앞으로도 쓸 왼값 |
| `d = e;` | 복사 대입 1 | `e`는 왼값 |
| `Matrix f = std::move(e);` | 이동 생성 1 | `std::move`가 `e`를 오른값으로 바꿈 |

`operator+`는 새 행렬을 값으로 돌려주므로 `const` 멤버 함수로 만들고, 반환할 때 `return result;`만 써서 복사 생략이 일어나게 했습니다.

</details>

---

[<< 이전 문서](./21-challenge-rpg.md) / [다음 문서 >>](./23-const-correctness.md)

[상위 문서로 돌아가기](./README.md)
