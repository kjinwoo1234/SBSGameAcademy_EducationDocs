# Chapter 18 STL 컨테이너 심화

## 학습 목표

- 반복자로 컨테이너를 순회하고, 순회 중 원소를 안전하게 지울 수 있다.
- `pair`와 구조적 바인딩으로 두 값을 한 번에 다룰 수 있다.
- `list`, `deque`, `stack`, `queue`의 특징을 `vector`와 비교해 고를 수 있다.
- `map`과 `unordered_map`에 키-값 쌍을 넣고 찾고 지울 수 있다.
- `[]`가 없는 키를 만들어 버리는 문제를 `find`로 피할 수 있다.
- `set`으로 중복 없는 모음을 다룰 수 있다.
- 접근 방식과 정렬 필요 여부에 따라 컨테이너를 고를 수 있다.

## 본문

### 18-1 STL의 세 부품

**STL**은 Standard Template Library의 줄임말로, C++ 표준 라이브러리 가운데 템플릿으로 만든 자료 구조와 함수 묶음을 가리킵니다. Chapter 06의 `vector<int>`, Chapter 17의 `pair<string, int>`가 모두 STL에 들어 있습니다. `vector<int>`, `vector<string>`처럼 꺾쇠 안에 타입을 적을 수 있는 까닭은 `vector`가 클래스 템플릿이기 때문입니다.

STL은 세 가지 부품으로 이루어져 있습니다.

| 부품 | 하는 일 | 예 |
|---|---|---|
| 컨테이너 | 원소를 담아 둔다 | `vector`, `list`, `deque`, `map`, `set` |
| 반복자 | 컨테이너 안의 한 위치를 가리킨다 | `v.begin()`, `v.end()` |
| 알고리즘 | 위치 두 개로 정해진 범위를 받아 일한다 | `sort`, `find`, `count` |

세 부품은 반복자를 가운데에 두고 연결됩니다.

```text
   컨테이너                  반복자                  알고리즘
┌──────────────┐      ┌────────────────┐      ┌──────────────┐
│ vector, list │ ───▶ │ begin(), end() │ ───▶ │ sort, find   │
│ map, set     │      │ ++it, *it      │      │ count        │
└──────────────┘      └────────────────┘      └──────────────┘
 원소를 담는다          위치를 가리킨다         범위를 받아 일한다
```

- 컨테이너는 종류마다 안쪽 구조가 다릅니다. `vector`는 원소를 한 줄로 붙여 두고, `list`는 원소를 하나씩 따로 두고 서로 연결합니다.
- 반복자는 그 차이를 가립니다. 어떤 컨테이너든 "첫 위치는 `begin()`, 끝은 `end()`, 다음 위치로 가려면 `++`"라는 같은 방법으로 원소를 차례로 방문할 수 있습니다.
- 알고리즘은 컨테이너를 직접 알지 못하고 반복자만 받습니다. 그래서 정렬 함수 하나가 여러 컨테이너에서 동작합니다.

컨테이너는 다음과 같습니다. 헤더 이름은 컨테이너 이름과 같습니다.

| 컨테이너 | 헤더 | 한 줄 설명 | 절 |
|---|---|---|---|
| `vector` | `<vector>` | 원소를 한 줄로 붙여 둔 배열 | Chapter 06 |
| `list` | `<list>` | 원소를 앞뒤로 연결한 목록 | 18-6 |
| `deque` | `<deque>` | 앞과 뒤 양쪽에서 넣고 빼는 배열 | 18-7 |
| `stack` | `<stack>` | 나중에 넣은 것을 먼저 꺼낸다 | 18-8 |
| `queue` | `<queue>` | 먼저 넣은 것을 먼저 꺼낸다 | 18-8 |
| `priority_queue` | `<queue>` | 가장 큰 것을 먼저 꺼낸다 | 18-8 |
| `map` | `<map>` | 키로 값을 찾는다. 키 순서로 정렬된다 | 18-9 |
| `unordered_map` | `<unordered_map>` | 키로 값을 빨리 찾는다. 순서가 없다 | 18-13 |
| `set` | `<set>` | 중복 없는 키 모음. 정렬된다 | 18-14 |
| `unordered_set` | `<unordered_set>` | 중복 없는 키 모음. 순서가 없다 | 18-14 |

### 18-2 반복자

**반복자**는 컨테이너 안의 원소 하나의 위치를 가리키는 객체입니다. 영어로는 iterator입니다. Chapter 06에서 `v.insert(v.begin() + 1, 99);`를 쓸 때 "첫 원소의 위치"라고 부른 `v.begin()`이 반복자입니다.

`vector<int>`의 반복자 타입은 `vector<int>::iterator`입니다. 컨테이너 타입 뒤에 `::iterator`를 붙인 이름입니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {80, 95, 70};

    vector<int>::iterator it = scores.begin();
    cout << *it << endl;

    ++it;
    cout << *it << endl;

    *it = 100;
    cout << scores[1] << endl;
    return 0;
}
```

**실행 결과**

```text
80
95
100
```

- `scores.begin()`은 첫 원소의 위치를 가리키는 반복자를 돌려줍니다.
- `*it`은 반복자가 가리키는 원소입니다. 처음에는 첫 원소 80입니다.
- `++it`은 반복자를 다음 원소의 위치로 옮깁니다. 그래서 두 번째 `*it`은 95입니다.
- `*it = 100;`처럼 `*it`에 대입하면 그 위치의 원소가 바뀝니다. `scores[1]`이 100이 되었습니다.

반복자에 쓰는 연산은 포인터와 모양이 같습니다.

| 연산 | 뜻 |
|---|---|
| `*it` | 가리키는 원소 |
| `++it` | 다음 위치로 이동 |
| `--it` | 이전 위치로 이동 |
| `it == other`, `it != other` | 두 반복자가 같은 위치인지 비교 |
| `it->member` | 가리키는 원소의 멤버. `(*it).member`와 같다 |

**`end()`는 마지막 원소의 다음 위치**

`scores.end()`는 마지막 원소가 아니라 마지막 원소 **바로 다음** 위치를 가리킵니다.

```text
 인덱스      0      1      2
          ┌──────┬──────┬──────┐
 scores   │  80  │  95  │  70  │
          └──────┴──────┴──────┘
             ▲                    ▲
             │                    │
          begin()               end()
          첫 원소               마지막 원소의 다음. 원소가 없는 자리
```

- `end()`가 가리키는 자리에는 원소가 없습니다. `*scores.end()`로 읽거나 쓰면 안 됩니다.
- `end()`는 "여기까지 오면 끝"이라는 표시로만 씁니다.
- 컨테이너가 비어 있으면 `begin()`과 `end()`가 같습니다.

그래서 처음부터 끝까지 도는 반복문은 `begin()`에서 출발해 `end()`와 같아지기 전까지 `++`로 나아갑니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {80, 95, 70};

    for (vector<int>::iterator it = scores.begin(); it != scores.end(); ++it)
    {
        cout << *it << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
80 95 70
```

`it`이 가리키는 위치는 다음처럼 바뀝니다.

| 순서 | `it`의 위치 | `it != scores.end()` | `*it` |
|---|---|---|---|
| 1 | 인덱스 0 | 참 | 80 |
| 2 | 인덱스 1 | 참 | 95 |
| 3 | 인덱스 2 | 참 | 70 |
| 4 | `end()` | 거짓. 반복 종료 | 읽지 않음 |

조건에는 `<`가 아니라 `!=`를 씁니다. `vector`의 반복자는 `<`로도 비교할 수 있지만, 18-6의 `list`나 18-9의 `map`의 반복자는 `==`와 `!=`만 됩니다. `!=`로 쓰면 어떤 컨테이너에서도 같은 모양의 반복문을 쓸 수 있습니다.

**포인터로 배열을 도는 코드와 같은 모양**

C에서 포인터로 배열을 처음부터 끝까지 돌던 코드와 나란히 놓으면 구조가 같습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int arr[3] = {80, 95, 70};
    for (int* p = arr; p != arr + 3; ++p)
    {
        cout << *p << " ";
    }
    cout << endl;

    vector<int> v = {80, 95, 70};
    for (vector<int>::iterator it = v.begin(); it != v.end(); ++it)
    {
        cout << *it << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
80 95 70
80 95 70
```

| | 포인터로 배열 순회 | 반복자로 컨테이너 순회 |
|---|---|---|
| 시작 위치 | `arr` | `v.begin()` |
| 끝 표시 | `arr + 3` | `v.end()` |
| 원소 읽기 | `*p` | `*it` |
| 다음으로 | `++p` | `++it` |

`arr + 3`도 마지막 원소 `arr[2]`의 다음 자리입니다. 반복자는 포인터의 사용법을 그대로 본뜬 것이고, 포인터를 쓸 수 없는 구조의 컨테이너에서도 같은 사용법이 통하도록 만든 것입니다.

**`auto`로 타입 줄이기**

`vector<int>::iterator`는 길고, 원소 타입이 바뀌면 함께 고쳐야 합니다. 반복자 변수는 Chapter 02의 `auto`로 선언하는 것이 보통입니다. `auto it = v.begin();`이라고 쓰면 컴파일러가 `v.begin()`의 반환 타입을 보고 `it`의 타입을 정합니다.

원소가 구조체일 때는 `it->멤버`로 멤버를 읽습니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

int main()
{
    vector<Monster> monsters = {{"Slime", 30}, {"Goblin", 45}, {"Orc", 80}};

    for (auto it = monsters.begin(); it != monsters.end(); ++it)
    {
        cout << it->name << " HP " << it->hp << endl;
    }

    auto first = monsters.begin();
    first->hp -= 10;
    cout << monsters[0].name << " HP " << monsters[0].hp << endl;
    return 0;
}
```

**실행 결과**

```text
Slime HP 30
Goblin HP 45
Orc HP 80
Slime HP 20
```

- `auto it`의 실제 타입은 `vector<Monster>::iterator`입니다.
- `it->name`은 `(*it).name`을 줄여 쓴 것입니다. 구조체 포인터에 쓰던 `->`와 같은 뜻입니다.
- `first->hp -= 10;`은 반복자를 통해 첫 원소의 `hp`를 직접 바꿉니다. 반복자는 원소의 복사본이 아니라 원소가 있는 위치를 가리키기 때문입니다.

### 18-3 범위 기반 for의 정체

Chapter 05부터 써 온 범위 기반 for는 18-2의 반복자 반복문을 컴파일러가 대신 써 주는 문법입니다. 다음 두 반복문은 같은 일을 합니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> party = {"Arin", "Bora", "Coco"};

    for (const string& name : party)
    {
        cout << name << " ";
    }
    cout << endl;

    for (auto it = party.begin(); it != party.end(); ++it)
    {
        const string& name = *it;
        cout << name << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
Arin Bora Coco
Arin Bora Coco
```

범위 기반 for의 각 부분은 다음과 같이 바뀝니다.

| 범위 기반 for | 컴파일러가 만드는 코드 |
|---|---|
| `: party` | `party.begin()`에서 `party.end()`까지 |
| `const string& name` | `const string& name = *it;` |
| 한 바퀴가 끝날 때 | `++it` |

- `for (string name : party)`처럼 `&` 없이 쓰면 `string name = *it;`가 되어 원소를 복사합니다.
- `for (string& name : party)`처럼 쓰면 `string& name = *it;`가 되어 원소 자체를 가리키므로, `name`을 바꾸면 원소가 바뀝니다.
- `begin()`과 `end()`가 있는 타입이면 무엇이든 범위 기반 for에 넣을 수 있습니다. `vector`, `string`, 그리고 뒤에 나오는 `list`, `deque`, `map`, `set`이 모두 그렇습니다.

범위 기반 for로 충분할 때는 범위 기반 for를 씁니다. 반복자를 직접 쓰는 경우는 위치 자체가 필요할 때입니다. 순회하다가 원소를 지우거나(18-4), 찾은 위치를 돌려받아 쓰는 경우(18-11)가 그렇습니다.

**반복자에 숫자를 더하기**

Chapter 06의 `v.begin() + 1`은 반복자에 정수를 더한 식입니다. `vector`의 반복자는 포인터처럼 덧셈과 뺄셈이 됩니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {10, 20, 30, 40, 50};

    auto it = v.begin() + 2;
    cout << *it << endl;
    cout << it - v.begin() << endl;

    auto last = v.end() - 1;
    cout << *last << endl;

    --last;
    cout << *last << endl;

    cout << v.end() - v.begin() << endl;
    return 0;
}
```

**실행 결과**

```text
30
2
50
40
5
```

- `v.begin() + 2`는 첫 위치에서 두 칸 뒤, 곧 인덱스 2의 위치입니다.
- `it - v.begin()`은 두 위치 사이의 칸 수입니다. 반복자가 몇 번째 원소를 가리키는지 인덱스로 알고 싶을 때 씁니다.
- `v.end() - 1`은 마지막 원소의 위치입니다. `end()` 자체는 읽을 수 없지만 한 칸 앞은 마지막 원소입니다.
- `--last`는 한 칸 앞으로 옮깁니다.
- `v.end() - v.begin()`은 원소 개수 5와 같습니다.

반복자에 정수를 더하고 빼는 연산은 `vector`와 `deque`처럼 원소에 인덱스로 바로 접근할 수 있는 컨테이너에서만 됩니다. `list`, `map`, `set`의 반복자는 `++`와 `--`로 한 칸씩만 움직입니다.

**읽기 전용 반복자**

`begin()` 대신 `cbegin()`, `end()` 대신 `cend()`를 쓰면 원소를 읽을 수만 있는 반복자를 얻습니다. 이 반복자로는 `*it = 0;`처럼 원소를 바꾸는 코드가 컴파일되지 않습니다. 이름의 `c`는 `const`를 뜻합니다. `const vector<int>&`로 받은 매개변수에서 `begin()`을 부르면 같은 읽기 전용 반복자가 나옵니다.

### 18-4 순회하면서 지우기

몬스터 목록에서 죽은 몬스터를 모두 지우는 것처럼, 순회하면서 조건에 맞는 원소를 지우는 일은 자주 필요합니다. 그런데 반복문 안에서 `erase`를 부르면 원소들의 위치가 바뀌기 때문에, 평소처럼 쓴 반복문은 잘못 동작합니다.

**인덱스 반복문: 원소를 건너뛴다**

짝수를 모두 지우려고 다음처럼 썼습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {1, 2, 2, 3, 4, 4, 5};

    for (size_t i = 0; i < v.size(); i++)
    {
        if (v[i] % 2 == 0)
        {
            v.erase(v.begin() + i);
        }
    }

    for (int x : v)
    {
        cout << x << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
1 2 3 4 5
```

짝수 2와 4가 하나씩 남았습니다. `erase`가 원소를 지우면 뒤의 원소들이 한 칸씩 앞으로 당겨지는데, 반복문은 그것을 모르고 `i`를 1 늘리기 때문입니다.

```text
i = 1일 때          인덱스   0   1   2   3   4   5   6
                            ┌───┬───┬───┬───┬───┬───┬───┐
지우기 전                   │ 1 │ 2 │ 2 │ 3 │ 4 │ 4 │ 5 │
                            └───┴───┴───┴───┴───┴───┴───┘
                                  ▲ v[1]이 짝수이므로 지움

                            ┌───┬───┬───┬───┬───┬───┐
지운 뒤                     │ 1 │ 2 │ 3 │ 4 │ 4 │ 5 │
                            └───┴───┴───┴───┴───┴───┘
                                  ▲   ▲
                                  │   └ i++ 뒤에 검사하는 자리. i = 2
                                  └──── 당겨져 온 두 번째 2. 검사받지 못함
```

지운 자리에 뒤의 원소가 당겨져 왔는데 `i`가 그 자리를 지나쳐 버립니다. 같은 값이 연달아 있을 때만 드러나기 때문에 찾기 어려운 버그입니다.

**반복자 반복문: 무효가 된 반복자를 쓴다**

반복자로 바꿔 써도 같은 문제가 더 나쁜 모습으로 나타납니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {1, 2, 2, 3, 4, 4, 5};

    for (auto it = v.begin(); it != v.end(); ++it)
    {
        if (*it % 2 == 0)
        {
            v.erase(it);
        }
    }

    for (int x : v)
    {
        cout << x << " ";
    }
    cout << endl;
    return 0;
}
```

`v.erase(it)`를 부르면 `it`과 그 뒤를 가리키던 반복자는 모두 **무효**가 됩니다. 무효가 된 반복자는 더 이상 쓸 수 없는 반복자입니다. Chapter 09에서 `push_back` 뒤에 `vector` 원소를 가리키던 포인터를 쓰면 안 되었던 것과 같은 규칙입니다. 위 코드는 지운 직후 `++it`으로 무효가 된 반복자를 사용합니다.

Visual Studio의 Debug 구성에서 이 프로그램을 실행하면 「Debug Assertion Failed!」라는 제목의 창이 뜨고 프로그램이 멈춥니다. 창의 Expression 줄에는 다음 문장이 적혀 있습니다.

```text
can't increment invalidated vector iterator
```

![can't increment invalidated vector iterator가 적힌 Debug Assertion Failed! 창](./img/18-iter-01-invalidated.png)

"무효가 된 vector 반복자는 증가시킬 수 없다"는 뜻입니다. Debug 구성의 표준 라이브러리는 반복자가 무효인지 검사해서 알려 줍니다. Release 구성에는 이 검사가 없어서 창이 뜨지 않고, 원소를 건너뛰거나 엉뚱한 메모리를 읽는 채로 실행이 이어집니다.

범위 기반 for도 컴파일러가 같은 반복자 반복문으로 바꾸므로(18-3), 범위 기반 for 안에서 그 컨테이너의 원소를 지우거나 추가해도 같은 문제가 생깁니다. 범위 기반 for로 도는 동안에는 그 컨테이너의 원소 개수를 바꾸지 않습니다.

**`erase`가 돌려주는 반복자 쓰기**

`erase`는 지운 원소의 **다음 원소를 가리키는 유효한 반복자**를 돌려줍니다. 이 반환값을 `it`에 다시 넣으면 됩니다.

```text
it = v.erase(it);

지우기 전   │ 1 │ 2 │ 2 │ 3 │ ...          지운 뒤   │ 1 │ 2 │ 3 │ ...
                  ▲                                        ▲
                  it                                       erase가 돌려준 반복자
                                                           당겨져 온 원소를 가리킴
```

지웠을 때는 `it`이 이미 다음 원소를 가리키므로 `++it`을 하면 안 됩니다. 지우지 않았을 때만 `++it`을 합니다. 그래서 `for`의 세 번째 칸을 비우고 본문에서 둘 중 하나만 실행합니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {1, 2, 2, 3, 4, 4, 5};

    for (auto it = v.begin(); it != v.end(); )
    {
        if (*it % 2 == 0)
        {
            it = v.erase(it);
        }
        else
        {
            ++it;
        }
    }

    for (int x : v)
    {
        cout << x << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
1 3 5
```

- `it = v.erase(it);`는 지우고, 다음 원소의 위치를 `it`에 받습니다.
- `else { ++it; }`는 지우지 않은 경우에만 다음으로 넘어갑니다.
- 조건 `it != v.end()`는 바퀴마다 `v.end()`를 새로 부릅니다. 원소가 지워지면 끝 위치도 달라지므로 `end()`를 변수에 미리 담아 두면 안 됩니다.

이 모양은 `vector`뿐 아니라 `list`, `deque`, `map`, `set`에서도 똑같이 씁니다.

**죽은 몬스터 지우기**

같은 패턴으로 HP가 0 이하인 몬스터를 모두 지웁니다.

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

int main()
{
    vector<Monster> monsters = {{"Slime", 0}, {"Goblin", 45}, {"Orc", 0}, {"Wolf", 0}, {"Dragon", 300}};

    for (auto it = monsters.begin(); it != monsters.end(); )
    {
        if (it->hp <= 0)
        {
            cout << it->name << " 제거" << endl;
            it = monsters.erase(it);
        }
        else
        {
            ++it;
        }
    }

    cout << "남은 몬스터 " << monsters.size() << "마리" << endl;
    for (const Monster& m : monsters)
    {
        cout << m.name << " HP " << m.hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Slime 제거
Orc 제거
Wolf 제거
남은 몬스터 2마리
Goblin HP 45
Dragon HP 300
```

`Orc`와 `Wolf`처럼 지울 원소가 연달아 있어도 빠짐없이 지워졌습니다. `it->name`은 지우기 전에 읽어야 합니다. `erase` 뒤의 `it`은 이미 다른 원소를 가리킵니다.

### 18-5 `pair`와 구조적 바인딩

Chapter 17에서 `pair<string, int>`는 값 두 개를 묶은 타입이고, `.first`와 `.second`로 꺼낸다고 배웠습니다. 그런데 `first`, `second`라는 이름은 그 값이 무엇인지 알려 주지 않습니다. `best.second`가 HP인지 레벨인지 코드를 거슬러 올라가 봐야 압니다.

**구조적 바인딩**은 여러 값이 묶인 객체를 풀어서, 각 값에 이름을 한 번에 붙이는 선언입니다.

```cpp
auto [name, hp] = best;
```

`auto` 뒤 대괄호 안에 이름을 순서대로 적으면 `name`은 `best.first`, `hp`는 `best.second`가 됩니다. 타입은 컴파일러가 정하므로 `auto`만 쓸 수 있습니다.

이 문법은 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

int main()
{
    pair<string, int> best("Arin", 120);

    cout << best.first << " HP " << best.second << endl;

    auto [name, hp] = best;
    cout << name << " HP " << hp << endl;
    return 0;
}
```

**실행 결과**

```text
Arin HP 120
Arin HP 120
```

두 출력은 같지만, 둘째 줄의 코드는 `name`과 `hp`라는 이름 덕분에 무엇을 출력하는지 바로 읽힙니다.

**함수가 돌려준 `pair` 받기**

구조적 바인딩은 값 두 개를 돌려주는 함수와 함께 쓸 때 가장 편합니다.

```cpp
#include <iostream>
#include <utility>
#include <vector>
using namespace std;

pair<int, int> MinMax(const vector<int>& v)
{
    int lowest = v[0];
    int highest = v[0];
    for (int x : v)
    {
        if (x < lowest)
        {
            lowest = x;
        }
        if (x > highest)
        {
            highest = x;
        }
    }
    return {lowest, highest};
}

int main()
{
    vector<int> scores = {72, 95, 60, 88};

    auto [low, high] = MinMax(scores);
    cout << "최저 " << low << ", 최고 " << high << endl;
    return 0;
}
```

**실행 결과**

```text
최저 60, 최고 95
```

- `return {lowest, highest};`는 중괄호 안의 두 값으로 반환 타입 `pair<int, int>`를 만들어 돌려줍니다.
- `auto [low, high] = MinMax(scores);`는 돌려받은 `pair`를 곧바로 두 변수로 풉니다. C에서 포인터 매개변수 두 개로 결과를 받던 일을 한 줄로 합니다.

**구조체에도 쓴다**

구조적 바인딩은 `pair`뿐 아니라 멤버가 모두 `public`인 구조체에도 쓸 수 있습니다. 이름은 멤버가 선언된 순서대로 붙습니다.

```cpp
#include <iostream>
using namespace std;

struct Vec2
{
    int x;
    int y;
};

int main()
{
    Vec2 pos = {3, 7};

    auto [x, y] = pos;
    x += 10;
    cout << "복사본 x: " << x << ", pos.x: " << pos.x << endl;

    auto& [rx, ry] = pos;
    rx += 10;
    ry = 0;
    cout << "pos: " << pos.x << ", " << pos.y << endl;
    return 0;
}
```

**실행 결과**

```text
복사본 x: 13, pos.x: 3
pos: 13, 0
```

- `auto [x, y] = pos;`는 `pos`를 복사한 뒤 그 복사본의 멤버에 이름을 붙입니다. 그래서 `x`를 바꿔도 `pos.x`는 3 그대로입니다.
- `auto& [rx, ry] = pos;`는 복사하지 않고 `pos` 자체의 멤버에 이름을 붙입니다. `rx`를 바꾸면 `pos.x`가 바뀝니다.
- 읽기만 할 때는 `const auto& [x, y] = pos;`로 복사 없이 받습니다.

| 선언 | 원본과의 관계 | 쓰는 때 |
|---|---|---|
| `auto [a, b] = obj;` | 복사본 | 작은 값을 따로 떼어 쓸 때 |
| `auto& [a, b] = obj;` | 원본 자체 | 원본을 바꿀 때 |
| `const auto& [a, b] = obj;` | 원본 자체, 읽기 전용 | 복사 없이 읽기만 할 때 |

대괄호 안의 이름 개수는 멤버 개수와 같아야 합니다. `pair`에 이름 세 개를 적거나 멤버 세 개짜리 구조체에 이름 두 개를 적으면 컴파일되지 않습니다.

구조적 바인딩은 18-10에서 `map`을 순회할 때 다시 쓰입니다.

### 18-6 `list`

`vector`는 원소를 메모리에 한 줄로 붙여 둡니다. 그래서 인덱스로 바로 접근할 수 있지만, 중간에 원소를 넣거나 지우면 그 뒤의 원소를 모두 한 칸씩 옮겨야 합니다.

**`list`**는 원소를 하나씩 따로 떨어진 메모리에 두고, 각 원소가 앞 원소와 뒤 원소의 위치를 기억하게 한 컨테이너입니다. 이런 구조를 이중 연결 리스트라고 하고, 원소 하나와 앞뒤 연결을 묶은 덩어리를 **노드**라고 합니다.

```text
vector<int>: 한 줄로 붙어 있다
┌────┬────┬────┬────┐
│ 10 │ 20 │ 30 │ 40 │
└────┴────┴────┴────┘

list<int>: 노드가 흩어져 있고 앞뒤로 연결되어 있다
┌────┐     ┌────┐     ┌────┐     ┌────┐
│ 10 │ ◀─▶ │ 20 │ ◀─▶ │ 30 │ ◀─▶ │ 40 │
└────┘     └────┘     └────┘     └────┘
```

`list`의 중간에 원소를 넣을 때는 다른 원소를 옮기지 않고 연결만 바꿉니다.

```text
20과 30 사이에 25 넣기

┌────┐     ┌────┐                ┌────┐     ┌────┐
│ 10 │ ◀─▶ │ 20 │ ◀─┐        ┌─▶ │ 30 │ ◀─▶ │ 40 │
└────┘     └────┘   │ ┌────┐ │   └────┘     └────┘
                    └▶│ 25 │◀┘
                      └────┘
10, 20, 30, 40은 제자리에 그대로 있다
```

헤더는 `<list>`입니다. `push_back`, `size`, `empty`, `front`, `back`, 범위 기반 for는 `vector`와 같고, 맨 앞에 넣는 `push_front`가 더 있습니다.

```cpp
#include <iostream>
#include <list>
#include <string>
using namespace std;

void Print(const list<string>& route)
{
    for (const string& place : route)
    {
        cout << place << " ";
    }
    cout << endl;
}

int main()
{
    list<string> route;
    route.push_back("Forest");
    route.push_back("Castle");
    route.push_front("Town");
    Print(route);

    auto it = route.begin();
    ++it;
    route.insert(it, "Bridge");
    Print(route);

    route.remove("Forest");
    Print(route);

    cout << "경유지 " << route.size() << "곳, 출발 " << route.front() << ", 도착 " << route.back() << endl;
    return 0;
}
```

**실행 결과**

```text
Town Forest Castle
Town Bridge Forest Castle
Town Bridge Castle
경유지 3곳, 출발 Town, 도착 Castle
```

- `push_front("Town")`은 맨 앞에 넣습니다. `vector`에는 없는 함수입니다.
- `route.begin()`에서 `++it`을 한 번 하면 `it`은 두 번째 원소 `Forest`를 가리킵니다.
- `insert(it, "Bridge")`는 `it`이 가리키는 원소 **앞**에 넣습니다. 그래서 `Bridge`가 `Forest` 앞에 들어갔습니다.
- `remove("Forest")`는 값이 `"Forest"`인 원소를 모두 지웁니다. 위치가 아니라 값으로 지우는 `list`만의 함수입니다. 위치로 지울 때는 `vector`처럼 `erase(it)`를 씁니다.

**`list`에 없는 것**

`list`에는 `[]`와 `at`이 없습니다. `route[1]`은 컴파일되지 않습니다. 노드가 흩어져 있어서 "두 번째 원소"가 어디 있는지 바로 계산할 수 없고, 첫 노드부터 연결을 따라가야 하기 때문입니다. 같은 이유로 `route.begin() + 2`도 안 되고, `++it`을 두 번 써야 합니다.

**다른 반복자가 무효가 되지 않는다**

`vector`는 원소를 넣거나 지우면 원소들이 움직이므로 반복자가 무효가 됩니다. `list`의 노드는 한번 만들어지면 지워질 때까지 제자리에 있습니다. 그래서 다른 원소를 넣거나 지워도, 가리키고 있던 반복자는 계속 같은 원소를 가리킵니다.

```cpp
#include <iostream>
#include <list>
using namespace std;

int main()
{
    list<int> numbers = {10, 20, 30};

    auto it = numbers.begin();
    ++it;
    cout << "it: " << *it << endl;

    numbers.push_front(5);
    numbers.push_back(40);
    numbers.insert(it, 15);
    cout << "넣은 뒤 it: " << *it << endl;

    it = numbers.erase(it);
    cout << "지운 뒤 it: " << *it << endl;

    for (int x : numbers)
    {
        cout << x << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
it: 20
넣은 뒤 it: 20
지운 뒤 it: 30
5 10 15 30 40
```

- 앞, 뒤, 바로 앞에 원소를 넣었지만 `it`은 여전히 20을 가리킵니다.
- 지워진 원소를 가리키던 반복자만 무효가 됩니다. `erase(it)`는 `vector`와 마찬가지로 다음 원소의 반복자를 돌려주므로 `it`에 다시 받습니다.

**`vector`와 `list` 고르기**

| | `vector` | `list` |
|---|---|---|
| 메모리 배치 | 한 줄로 붙어 있음 | 노드마다 따로 |
| `v[i]` 인덱스 접근 | 됨. 빠름 | 안 됨 |
| 맨 뒤에 넣기 | 빠름 | 빠름 |
| 맨 앞, 중간에 넣기와 지우기 | 뒤 원소를 모두 옮김 | 연결만 바꿈 |
| 넣고 지운 뒤 다른 반복자 | 무효가 될 수 있음 | 그대로 유효 |
| 원소 하나에 드는 메모리 | 원소만큼 | 원소 + 앞뒤 연결 두 개 |

표만 보면 중간 삽입이 많을 때는 `list`가 낫지만, 실제로는 대부분의 경우 `vector`가 더 빠릅니다. 컴퓨터는 붙어 있는 메모리를 차례로 읽는 일을 매우 빨리 하고, 흩어진 노드를 연결을 따라 찾아다니는 일은 느리게 합니다. 원소가 수십 개에서 수천 개인 목록은 중간에서 지우더라도 `vector`로 충분합니다. `list`는 원소가 아주 많고 중간 삽입과 삭제가 끊임없이 일어나거나, 원소를 가리키는 반복자를 오래 들고 있어야 할 때 고릅니다.

### 18-7 `deque`

**`deque`**는 앞과 뒤 양쪽에서 원소를 빠르게 넣고 뺄 수 있는 컨테이너입니다. double-ended queue를 줄인 이름이고 "덱"이라고 읽습니다. 헤더는 `<deque>`입니다.

`vector`는 맨 앞에 넣으려면 `v.insert(v.begin(), x)`로 모든 원소를 한 칸씩 뒤로 밀어야 합니다. `deque`는 원소를 여러 개의 작은 블록에 나눠 담고, 앞쪽에도 블록을 덧붙일 수 있게 만들어져 있어서 맨 앞에 넣어도 기존 원소가 움직이지 않습니다.

```text
vector: 한 덩어리. 앞에는 빈자리가 없다
┌───┬───┬───┬───┬───┬───┐
│ 1 │ 2 │ 3 │ 4 │ 5 │   │ ─▶ 뒤로만 늘어남
└───┴───┴───┴───┴───┴───┘

deque: 블록 여러 개. 앞뒤로 블록을 덧붙인다
        ┌───┬───┬───┐  ┌───┬───┬───┐  ┌───┬───┬───┐
 ◀─ 앞  │   │ 0 │ 1 │  │ 2 │ 3 │ 4 │  │ 5 │   │   │  뒤 ─▶
        └───┴───┴───┘  └───┴───┴───┘  └───┴───┴───┘
```

`list`와 달리 `deque`는 `[]`와 `at`으로 인덱스 접근도 됩니다.

```cpp
#include <deque>
#include <iostream>
using namespace std;

int main()
{
    deque<int> dq;
    dq.push_back(2);
    dq.push_back(3);
    dq.push_front(1);
    dq.push_front(0);

    for (int x : dq)
    {
        cout << x << " ";
    }
    cout << endl;

    cout << "front " << dq.front() << ", back " << dq.back() << ", dq[1] " << dq[1] << endl;

    dq.pop_front();
    dq.pop_back();

    for (size_t i = 0; i < dq.size(); i++)
    {
        cout << dq[i] << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
0 1 2 3
front 0, back 3, dq[1] 1
1 2
```

- `push_front`는 맨 앞에, `push_back`은 맨 뒤에 넣습니다. 0은 나중에 넣었지만 맨 앞에 있습니다.
- `pop_front`는 맨 앞 원소를, `pop_back`은 맨 뒤 원소를 지웁니다.
- `dq[1]`처럼 인덱스로 읽을 수 있습니다. 인덱스 0은 언제나 지금 맨 앞에 있는 원소입니다.

| 함수 | `vector` | `deque` | `list` |
|---|---|---|---|
| `push_back`, `pop_back` | 있음 | 있음 | 있음 |
| `push_front`, `pop_front` | 없음 | 있음 | 있음 |
| `[]`, `at` | 있음 | 있음 | 없음 |

**최근 메시지 5개만 유지하기**

게임 화면의 로그 창은 최근 메시지 몇 개만 보여 줍니다. 새 메시지는 뒤에 붙이고, 개수가 넘치면 가장 오래된 맨 앞 메시지를 버립니다. 뒤에 넣고 앞에서 빼는 일이므로 `deque`가 맞습니다.

```cpp
#include <deque>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    const size_t MaxMessages = 5;
    deque<string> recent;

    for (int i = 1; i <= 7; i++)
    {
        recent.push_back("메시지 " + to_string(i));
        if (recent.size() > MaxMessages)
        {
            cout << recent.front() << " 삭제" << endl;
            recent.pop_front();
        }
    }

    cout << "--- 최근 메시지 ---" << endl;
    for (const string& message : recent)
    {
        cout << message << endl;
    }
    return 0;
}
```

**실행 결과**

```text
메시지 1 삭제
메시지 2 삭제
--- 최근 메시지 ---
메시지 3
메시지 4
메시지 5
메시지 6
메시지 7
```

- 메시지를 넣은 직후 개수가 5를 넘으면 `front()`로 가장 오래된 메시지를 확인하고 `pop_front()`로 버립니다.
- 6번째 메시지를 넣을 때 1번이, 7번째를 넣을 때 2번이 밀려났습니다. `deque`에는 언제나 최근 5개만 남습니다.
- `pop_front()`는 원소를 지우기만 하고 돌려주지 않습니다. 지울 값이 필요하면 먼저 `front()`로 읽습니다.

### 18-8 `stack`, `queue`, `priority_queue`

`stack`, `queue`, `priority_queue`는 **컨테이너 어댑터**입니다. 어댑터는 스스로 원소를 담는 구조를 새로 만든 것이 아니라, `deque`나 `vector` 같은 컨테이너를 안에 두고 **쓸 수 있는 함수를 일부러 줄여 놓은** 클래스 템플릿입니다. Chapter 17에서 `vector<T>` 위에 `Push`, `Pop`, `Top`만 열어 둔 `Stack<T>`를 만든 것과 같은 생각입니다.

함수를 줄이는 이유는 실수를 막기 위해서입니다. "나중에 넣은 것부터 꺼낸다"는 규칙으로만 써야 하는 데이터를 `vector`에 담아 두면, 누군가 중간 원소를 `erase`로 지워도 컴파일러가 막지 못합니다. `stack`에 담으면 그런 코드는 아예 쓸 수 없습니다.

세 어댑터 모두 `[]`, `begin()`, `end()`가 없습니다. 인덱스 접근도, 범위 기반 for도 안 됩니다. 꺼낼 수 있는 원소는 언제나 하나뿐입니다.

**`stack`: 나중에 넣은 것부터**

**`stack`**은 맨 위에 쌓고 맨 위에서 꺼냅니다. 접시를 쌓아 두고 위에서부터 꺼내는 것과 같습니다. 헤더는 `<stack>`입니다.

| 함수 | 하는 일 |
|---|---|
| `push(value)` | 맨 위에 쌓는다 |
| `top()` | 맨 위 원소를 본다. 꺼내지는 않는다 |
| `pop()` | 맨 위 원소를 버린다. 값을 돌려주지 않는다 |
| `empty()`, `size()` | 비었는지, 몇 개인지 |

"되돌리기"는 가장 최근 행동부터 취소하므로 `stack`에 맞습니다.

```cpp
#include <iostream>
#include <stack>
#include <string>
using namespace std;

int main()
{
    stack<string> actions;
    actions.push("Move");
    actions.push("Attack");
    actions.push("UsePotion");

    cout << "쌓인 행동 " << actions.size() << "개, 맨 위 " << actions.top() << endl;

    while (!actions.empty())
    {
        cout << actions.top() << " 취소" << endl;
        actions.pop();
    }
    return 0;
}
```

**실행 결과**

```text
쌓인 행동 3개, 맨 위 UsePotion
UsePotion 취소
Attack 취소
Move 취소
```

```text
push("Move")   push("Attack")   push("UsePotion")     pop()          pop()
                                 ┌───────────┐
                ┌────────┐       │ UsePotion │ ◀ top  ┌────────┐
┌──────┐        │ Attack │       │ Attack    │        │ Attack │ ◀ top  ┌──────┐
│ Move │        │ Move   │       │ Move      │        │ Move   │        │ Move │ ◀ top
└──────┘        └────────┘       └───────────┘        └────────┘        └──────┘
```

- 넣은 순서는 Move, Attack, UsePotion이고 꺼낸 순서는 그 반대입니다.
- `pop()`은 값을 돌려주지 않습니다. `string last = actions.pop();`은 컴파일되지 않습니다. 값이 필요하면 먼저 `top()`으로 읽고, 그다음 `pop()`으로 버립니다.
- 비어 있는 `stack`에 `top()`이나 `pop()`을 부르면 안 됩니다. 그래서 반복문 조건에서 `empty()`를 먼저 검사합니다.

**`queue`: 먼저 넣은 것부터**

**`queue`**는 뒤로 넣고 앞에서 꺼냅니다. 줄을 서서 차례를 기다리는 것과 같습니다. 헤더는 `<queue>`입니다.

| 함수 | 하는 일 |
|---|---|
| `push(value)` | 맨 뒤에 넣는다 |
| `front()` | 맨 앞 원소를 본다 |
| `back()` | 맨 뒤 원소를 본다 |
| `pop()` | 맨 앞 원소를 버린다. 값을 돌려주지 않는다 |
| `empty()`, `size()` | 비었는지, 몇 개인지 |

몬스터가 예약된 순서대로 등장하는 스폰 대기열을 만듭니다.

```cpp
#include <iostream>
#include <queue>
#include <string>
using namespace std;

int main()
{
    queue<string> spawnQueue;
    spawnQueue.push("Slime");
    spawnQueue.push("Goblin");
    spawnQueue.push("Orc");

    cout << "대기 " << spawnQueue.size() << "마리, 맨 앞 " << spawnQueue.front() << ", 맨 뒤 " << spawnQueue.back() << endl;

    while (!spawnQueue.empty())
    {
        string name = spawnQueue.front();
        spawnQueue.pop();
        cout << name << " 등장. 남은 대기 " << spawnQueue.size() << "마리" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
대기 3마리, 맨 앞 Slime, 맨 뒤 Orc
Slime 등장. 남은 대기 2마리
Goblin 등장. 남은 대기 1마리
Orc 등장. 남은 대기 0마리
```

- 넣은 순서 그대로 Slime, Goblin, Orc가 나옵니다.
- `front()`로 읽어 변수에 담은 뒤 `pop()`으로 버리는 두 단계가 `queue`를 쓰는 기본 모양입니다.

| | `stack` | `queue` |
|---|---|---|
| 꺼내는 순서 | 나중에 넣은 것 먼저 | 먼저 넣은 것 먼저 |
| 볼 수 있는 원소 | `top()` | `front()`, `back()` |
| 쓰는 곳 | 되돌리기, 괄호 짝 검사, 뒤로 가기 | 대기열, 턴 순서, 이벤트 처리 순서 |

**`priority_queue`: 가장 큰 것부터**

**`priority_queue`**는 넣은 순서와 상관없이 **가장 큰 원소**를 맨 위에 둡니다. 헤더는 `queue`와 같은 `<queue>`이고, 함수는 `stack`과 같은 `push`, `top`, `pop`, `empty`, `size`입니다.

원소의 크기는 `<`로 비교합니다. `pair`는 `first`를 먼저 비교하고, `first`가 같으면 `second`를 비교합니다. 그래서 `pair<int, string>`의 `first`에 속도를 넣으면 속도가 가장 빠른 캐릭터가 먼저 나옵니다.

```cpp
#include <iostream>
#include <queue>
#include <string>
#include <utility>
using namespace std;

int main()
{
    priority_queue<pair<int, string>> turnOrder;
    turnOrder.push({12, "Arin"});
    turnOrder.push({20, "Bora"});
    turnOrder.push({7, "Slime"});
    turnOrder.push({15, "Goblin"});

    while (!turnOrder.empty())
    {
        auto [speed, name] = turnOrder.top();
        turnOrder.pop();
        cout << name << " 행동, 속도 " << speed << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Bora 행동, 속도 20
Goblin 행동, 속도 15
Arin 행동, 속도 12
Slime 행동, 속도 7
```

- 넣은 순서는 12, 20, 7, 15이지만 꺼낸 순서는 20, 15, 12, 7입니다.
- `turnOrder.push({12, "Arin"});`의 중괄호는 `pair<int, string>` 하나를 만듭니다.
- `auto [speed, name] = turnOrder.top();`은 맨 위의 `pair`를 복사해 구조적 바인딩으로 풉니다. 복사해 두었으므로 `pop()` 뒤에도 `speed`와 `name`을 쓸 수 있습니다.
- `priority_queue`는 전체를 정렬해 두는 것이 아니라 "지금 가장 큰 것"만 빨리 꺼낼 수 있게 관리합니다. 중간에 새 원소를 `push`해도 다음 `top()`은 그 시점의 가장 큰 원소입니다.

### 18-9 `map`: 키로 값 찾기

상점의 아이템 가격을 `vector`에 담아 두면, 이름으로 가격을 알아낼 때마다 처음부터 끝까지 뒤져야 합니다.

```cpp
int price = -1;
for (const Item& item : items)
{
    if (item.name == "Potion")
    {
        price = item.price;
    }
}
```

"이름을 주면 가격을 알려 달라"는 요구는 매우 흔합니다. 아이디로 플레이어 찾기, 아이템 이름으로 개수 찾기, 단어로 등장 횟수 찾기가 모두 같은 모양입니다. 이렇게 찾을 때 쓰는 값을 **키**, 키에 딸려 저장되는 데이터를 **값**이라고 합니다. 키로 값을 찾도록 만들어진 컨테이너를 **연관 컨테이너**라고 합니다. `vector`, `list`, `deque`처럼 원소를 넣은 순서대로 늘어놓는 컨테이너는 순차 컨테이너라고 부릅니다.

**`map`**은 키와 값을 한 쌍으로 묶어 저장하는 연관 컨테이너입니다. 헤더는 `<map>`이고, 꺾쇠 안에 키 타입과 값 타입을 차례로 적습니다.

```text
map<string, int> prices;
     │       │
     │       └── 값 타입: 가격
     └────────── 키 타입: 아이템 이름
```

`prices[키] = 값;`으로 넣고, `prices[키]`로 읽습니다. 배열의 `[]` 안에 인덱스 대신 키를 넣는 모양입니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Sword"] = 300;
    prices["Elixir"] = 200;

    cout << "Potion: " << prices["Potion"] << endl;
    cout << "종류: " << prices.size() << endl;

    prices["Potion"] = 60;
    cout << "Potion: " << prices["Potion"] << endl;
    cout << "종류: " << prices.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Potion: 50
종류: 3
Potion: 60
종류: 3
```

- `prices["Potion"] = 50;`은 키 `"Potion"`과 값 50을 한 쌍으로 넣습니다.
- `prices["Potion"]`은 키 `"Potion"`에 딸린 값을 읽습니다. 반복문으로 찾는 코드가 필요 없습니다.
- `size()`는 저장된 쌍의 개수입니다.
- **키는 중복되지 않습니다.** 이미 있는 키에 `prices["Potion"] = 60;`을 하면 쌍이 하나 더 생기는 것이 아니라 기존 값이 60으로 바뀝니다. 그래서 `size()`는 3 그대로입니다.

```text
prices
┌──────────┬───────┐
│ 키       │ 값    │
├──────────┼───────┤
│ "Elixir" │ 200   │
│ "Potion" │ 60    │
│ "Sword"  │ 300   │
└──────────┴───────┘
```

키와 값의 타입은 자유롭게 고를 수 있습니다. `map<int, string>`은 번호로 이름을 찾고, `map<string, string>`은 단어로 뜻을 찾고, `map<char, int>`는 글자로 횟수를 찾습니다. 키로 쓸 타입은 `<`로 크기를 비교할 수 있어야 합니다. 이유는 18-10과 18-16에서 나옵니다.

### 18-10 `map` 순회

`map`도 `begin()`과 `end()`가 있으므로 범위 기반 for로 전체를 돌 수 있습니다. `map`의 원소 하나는 키와 값을 묶은 `pair`입니다. 18-5의 구조적 바인딩으로 풀어 받으면 키와 값에 바로 이름이 붙습니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Sword"] = 300;
    prices["Potion"] = 50;
    prices["Shield"] = 250;
    prices["Elixir"] = 200;

    for (const auto& [name, price] : prices)
    {
        cout << name << " " << price << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Elixir 200
Potion 50
Shield 250
Sword 300
```

넣은 순서는 Sword, Potion, Shield, Elixir인데 출력은 Elixir, Potion, Shield, Sword입니다. **`map`은 원소를 넣은 순서가 아니라 키의 크기 순서로 보관합니다.** 키가 `string`이면 사전 순서, 숫자면 작은 수부터입니다. `map`은 새 원소를 넣을 때마다 `<`로 키를 비교해서 정렬된 자리에 끼워 넣습니다. 키 타입에 `<`가 필요한 이유가 이것입니다.

정렬되어 있기 때문에 찾는 것도 빠릅니다. `map`은 원소를 이진 탐색 트리라는 구조에 담아 두고, 찾을 때마다 후보를 절반씩 줄여 나갑니다. 원소가 1,000개여도 키를 열 번쯤 비교하면 찾고, 100만 개여도 스무 번쯤이면 찾습니다.

**원소의 타입**

`map<string, int>`의 원소 타입은 `pair<const string, int>`입니다. 키 쪽에 `const`가 붙어 있습니다. 키를 바꾸면 정렬된 순서가 깨지므로, 한번 들어간 키는 바꿀 수 없게 막아 둔 것입니다. 값은 바꿀 수 있습니다.

다음 프로그램은 같은 `map`을 세 가지 방법으로 순회합니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices = {{"Sword", 300}, {"Potion", 50}};

    for (const pair<const string, int>& entry : prices)
    {
        cout << entry.first << " " << entry.second << endl;
    }

    for (auto it = prices.begin(); it != prices.end(); ++it)
    {
        cout << it->first << " " << it->second << endl;
    }

    for (auto& [name, price] : prices)
    {
        price = price * 9 / 10;
    }
    cout << prices["Potion"] << " " << prices["Sword"] << endl;
    return 0;
}
```

**실행 결과**

```text
Potion 50
Sword 300
Potion 50
Sword 300
45 270
```

- `map<string, int> prices = {{"Sword", 300}, {"Potion", 50}};`처럼 `{키, 값}` 쌍을 중괄호로 나열해 초기화할 수 있습니다.
- 첫 반복문은 원소를 `pair`로 받아 `entry.first`로 키, `entry.second`로 값을 읽습니다.
- 둘째 반복문은 반복자를 직접 씁니다. `it->first`가 키, `it->second`가 값입니다. 이 모양은 18-11의 `find`에서 다시 나옵니다.
- 셋째 반복문은 `auto&`로 받아 값을 고칩니다. `price`는 원소의 값 자체이므로 모든 가격이 10% 내려갔습니다. `name`은 `const`라서 고칠 수 없습니다.

읽기만 할 때는 `const auto& [키 이름, 값 이름]`으로 받는 첫 프로그램의 모양을 씁니다.

**정렬 순서를 보여 줄 때의 주의**

`string` 키의 순서는 글자의 코드 값으로 정해집니다. 대문자가 소문자보다 앞이라서 `"Zombie"`가 `"apple"`보다 먼저 나옵니다. 숫자가 섞인 문자열은 `"Item10"`이 `"Item2"`보다 앞입니다. 네 번째 글자까지 같고 다섯 번째 글자에서 `'1'`이 `'2'`보다 작기 때문입니다. 숫자 순서가 필요하면 키를 `int`로 둡니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<int, string> stages;
    stages[10] = "Castle";
    stages[2] = "Forest";
    stages[1] = "Town";

    for (const auto& [number, name] : stages)
    {
        cout << number << " " << name << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1 Town
2 Forest
10 Castle
```

### 18-11 `[]`의 함정과 `find`

`map`의 `[]`에는 배열의 `[]`와 다른 점이 하나 있습니다. **없는 키를 `[]`로 읽으면 그 키가 새로 만들어집니다.**

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Elixir"] = 200;

    cout << "종류: " << prices.size() << endl;
    cout << "Elixer: " << prices["Elixer"] << endl;
    cout << "종류: " << prices.size() << endl;

    for (const auto& [name, price] : prices)
    {
        cout << name << " " << price << endl;
    }
    return 0;
}
```

**실행 결과**

```text
종류: 2
Elixer: 0
종류: 3
Elixer 0
Elixir 200
Potion 50
```

`Elixir`를 `Elixer`로 잘못 적었습니다. 오류가 나지 않고 0이 출력되었고, 종류가 2에서 3으로 늘었습니다. 읽기만 했는데 `map`에 `Elixer`라는 가격 0짜리 아이템이 생긴 것입니다.

`prices[key]`는 다음 순서로 동작합니다.

```text
prices["Elixer"]
   │
   ├─ 키가 있다 ──▶ 그 값을 돌려준다
   │
   └─ 키가 없다 ──▶ ① 키 "Elixer"와 기본값 0을 한 쌍으로 넣는다
                    ② 방금 넣은 값을 돌려준다
```

`prices["Sword"] = 300;`으로 새 원소를 넣을 수 있는 것도 이 동작 덕분입니다. 먼저 `"Sword"`와 0을 넣고, 돌려받은 값에 300을 대입합니다. 기본값은 숫자면 0, `string`이면 빈 문자열, `bool`이면 `false`입니다.

넣을 때는 편하지만, "있는지 모르는 키"를 읽을 때는 이 동작이 버그가 됩니다. 0골드짜리 아이템이 팔리고, 목록에 없는 이름이 출력됩니다.

**`find`로 찾기**

있는지 모르는 키는 `find`로 찾습니다. `find(key)`는 `map`을 바꾸지 않고, 결과를 반복자로 돌려줍니다.

- 키가 있으면 그 원소를 가리키는 반복자
- 키가 없으면 `end()`

`end()`는 18-2에서 "원소가 없는 자리"였습니다. 그 성질을 "찾지 못함"을 알리는 표시로 씁니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Elixir"] = 200;

    auto it = prices.find("Potion");
    if (it != prices.end())
    {
        cout << it->first << ": " << it->second << "G" << endl;
    }

    auto it2 = prices.find("Elixer");
    if (it2 == prices.end())
    {
        cout << "Elixer: 없는 아이템" << endl;
    }

    cout << "종류: " << prices.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Potion: 50G
Elixer: 없는 아이템
종류: 2
```

- 찾았을 때 `it`은 원소인 `pair`를 가리키므로 `it->first`가 키, `it->second`가 값입니다.
- 찾지 못했을 때 `it2`는 `end()`와 같습니다. 이때 `it2->second`를 읽으면 안 됩니다.
- 종류는 2 그대로입니다. `find`는 원소를 만들지 않습니다.

**초기화 구문이 있는 if와 함께 쓰기**

`find`의 결과는 바로 다음 `if`에서만 쓰는 일이 많습니다. Chapter 04의 초기화 구문이 있는 if를 쓰면 반복자 변수를 `if` 안에 가둘 수 있어서, `it2` 같은 이름을 새로 지을 필요가 없습니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

void PrintPrice(const map<string, int>& prices, const string& name)
{
    if (auto it = prices.find(name); it != prices.end())
    {
        cout << name << ": " << it->second << "G" << endl;
    }
    else
    {
        cout << name << ": 없는 아이템" << endl;
    }
}

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Elixir"] = 200;

    PrintPrice(prices, "Potion");
    PrintPrice(prices, "Elixer");
    PrintPrice(prices, "Elixir");
    return 0;
}
```

**실행 결과**

```text
Potion: 50G
Elixer: 없는 아이템
Elixir: 200G
```

```text
if (auto it = prices.find(name); it != prices.end())
    └────────── ① ───────────┘  └──────── ② ───────┘
    ① 먼저 실행: 찾아서 it에 담는다
    ② 조건: 찾았는가
```

- `it`은 이 `if`와 `else` 블록 안에서만 쓸 수 있는 변수입니다.
- `PrintPrice`는 `map`을 `const map<string, int>&`로 받습니다. `[]`는 원소를 만들 수 있는 연산이라서 `const`인 `map`에는 쓸 수 없고, 쓰면 컴파일 오류가 납니다. `const` 참조로 받은 `map`에서는 `find`로 읽습니다.

"키로 찾아서 있으면 쓴다"는 일에는 이 모양을 기본으로 씁니다.

**`count`: 있는지만 알고 싶을 때**

값은 필요 없고 키가 있는지만 알고 싶을 때는 `count(key)`를 씁니다. `map`의 키는 중복되지 않으므로 결과는 0 아니면 1입니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Elixir"] = 200;

    cout << prices.count("Potion") << endl;
    cout << prices.count("Sword") << endl;

    if (prices.count("Sword") == 0)
    {
        cout << "Sword는 팔지 않습니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1
0
Sword는 팔지 않습니다.
```

`count`로 있는지 확인한 뒤 `[]`로 값을 읽으면 같은 키를 두 번 찾게 됩니다. 값까지 필요하면 `find` 한 번으로 끝냅니다.

**`at`: 없으면 멈춘다**

`vector`와 마찬가지로 `map`에도 `at`이 있습니다. `prices.at("Potion")`은 값을 돌려주고, 없는 키를 주면 원소를 만들지 않고 프로그램을 멈춥니다.

```cpp
cout << prices.at("Potion") << endl;
cout << prices.at("Elixer") << endl;
```

둘째 줄에서 프로그램이 멈춥니다. 이렇게 오류를 알리는 방식을 예외라고 합니다. 예외는 Chapter 20에서 다룹니다.

| 방법 | 키가 있을 때 | 키가 없을 때 | 쓰는 때 |
|---|---|---|---|
| `m[key]` | 값 | 기본값으로 **새로 만든다** | 넣거나 고칠 때, 없으면 만들어야 할 때 |
| `m.find(key)` | 원소의 반복자 | `end()` | 있는지 모르는 키를 읽을 때 |
| `m.count(key)` | 1 | 0 | 있는지만 알면 될 때 |
| `m.at(key)` | 값 | 프로그램이 멈춘다 | 반드시 있어야 하는 키일 때 |

### 18-12 넣기와 지우기

**`insert`: 없을 때만 넣는다**

`m[key] = value;`는 키가 이미 있으면 값을 덮어씁니다. 덮어쓰면 안 될 때는 `insert`를 씁니다. `insert`는 `{키, 값}` 쌍을 받아서 **키가 없을 때만** 넣고, 이미 있으면 아무것도 바꾸지 않습니다.

`insert`는 결과를 `pair<반복자, bool>`로 돌려줍니다.

| 멤버 | 내용 |
|---|---|
| `first` | 그 키의 원소를 가리키는 반복자. 새로 넣었든 원래 있었든 같다 |
| `second` | 새로 넣었으면 `true`, 이미 있어서 넣지 않았으면 `false` |

`pair`이므로 구조적 바인딩으로 받습니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;

    cout << boolalpha;

    auto [it, inserted] = prices.insert({"Sword", 300});
    cout << it->first << " " << it->second << ", 새로 넣음: " << inserted << endl;

    auto [it2, inserted2] = prices.insert({"Sword", 999});
    cout << it2->first << " " << it2->second << ", 새로 넣음: " << inserted2 << endl;

    prices.emplace("Shield", 250);
    cout << "종류: " << prices.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Sword 300, 새로 넣음: true
Sword 300, 새로 넣음: false
종류: 3
```

- 첫 `insert`는 `Sword`가 없었으므로 넣고 `true`를 돌려줍니다.
- 둘째 `insert`는 `Sword`가 이미 있으므로 넣지 않고 `false`를 돌려줍니다. 값은 999로 바뀌지 않고 300 그대로입니다. `it2`는 원래 있던 원소를 가리킵니다.
- `emplace("Shield", 250)`는 `insert`와 같은 일을 하되, 중괄호로 쌍을 만들지 않고 키와 값을 인자로 그대로 넘깁니다. Chapter 11의 `emplace_back`과 같은 방식입니다. 반환값도 `insert`와 같습니다.

| | 키가 없을 때 | 키가 이미 있을 때 |
|---|---|---|
| `m[key] = value;` | 넣는다 | 값을 덮어쓴다 |
| `m.insert({key, value});` | 넣는다 | 그대로 둔다. `second`가 `false` |
| `m.emplace(key, value);` | 넣는다 | 그대로 둔다. `second`가 `false` |

"이미 등록된 이름입니다"처럼 중복을 알려야 할 때는 `insert`의 `second`를 검사합니다.

**`erase`: 지우기**

`erase(key)`는 그 키의 원소를 지우고, 지운 개수를 돌려줍니다. `map`에서는 1 아니면 0입니다. 없는 키를 지우려 해도 오류가 나지 않고 0이 돌아옵니다. `find`로 얻은 반복자를 `erase(it)`에 넘겨 지울 수도 있습니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices = {{"Potion", 50}, {"Sword", 300}, {"Shield", 250}};

    size_t erased = prices.erase("Sword");
    cout << "Sword 지운 개수: " << erased << endl;

    erased = prices.erase("Bow");
    cout << "Bow 지운 개수: " << erased << endl;

    if (auto it = prices.find("Potion"); it != prices.end())
    {
        prices.erase(it);
    }

    for (const auto& [name, price] : prices)
    {
        cout << name << " " << price << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Sword 지운 개수: 1
Bow 지운 개수: 0
Shield 250
```

순회하면서 조건에 맞는 원소를 지울 때는 18-4의 `it = m.erase(it);` 패턴을 `map`에도 그대로 씁니다. `map`의 `erase(it)`도 다음 원소의 반복자를 돌려줍니다.

**세기 패턴: `++count[key]`**

18-11에서 `[]`가 없는 키를 만드는 것은 함정이었습니다. 반대로 "처음 보는 키면 0에서 시작해야 하는" 일에는 이 동작이 꼭 맞습니다. 종류별 개수 세기가 대표적입니다.

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> drops = {"Potion", "Gold", "Potion", "Sword", "Gold", "Potion"};

    map<string, int> count;
    for (const string& item : drops)
    {
        ++count[item];
    }

    for (const auto& [item, n] : count)
    {
        cout << item << " " << n << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Gold 2
Potion 3
Sword 1
```

- `count[item]`은 처음 보는 아이템이면 0으로 새 원소를 만들고, 이미 있으면 기존 값을 돌려줍니다.
- 거기에 `++`를 하므로 처음이면 1, 그다음부터는 1씩 늘어납니다. "있으면 증가, 없으면 1로 넣기"를 `if` 없이 한 줄로 씁니다.

`[]`를 쓸지 `find`를 쓸지는 "없는 키가 만들어져도 되는가"로 정합니다. 만들어져야 하면 `[]`, 만들어지면 안 되면 `find`입니다.

### 18-13 `unordered_map`

**`unordered_map`**은 `map`처럼 키로 값을 찾는 연관 컨테이너입니다. 이름 그대로 원소를 정렬해 두지 않습니다. 정렬을 포기한 대신 찾는 속도가 더 빠릅니다. 헤더는 `<unordered_map>`입니다.

`map`은 키를 비교하며 후보를 절반씩 줄여 찾습니다. `unordered_map`은 **해시 테이블**이라는 구조를 써서 비교 없이 위치를 계산합니다.

```text
키 "Potion" ──▶ 해시 함수 ──▶ 큰 정수 ──▶ 칸 수로 나눈 나머지 ──▶ 3번 칸

 칸 번호   0        1        2        3             4        5
         ┌────────┬────────┬────────┬─────────────┬────────┬─────────────┐
         │        │        │        │ "Potion": 3 │        │ "Sword": 1  │
         └────────┴────────┴────────┴─────────────┴────────┴─────────────┘
```

- **해시 함수**는 키를 받아 정수 하나를 계산하는 함수입니다. 같은 키에는 언제나 같은 정수가 나옵니다.
- 그 정수로 칸 번호를 정하고, 원소를 그 칸에 넣습니다.
- 찾을 때도 같은 계산으로 칸 번호를 구해 그 칸만 봅니다. 원소가 100개든 100만 개든 계산 한 번이면 되므로, 평균적으로 찾는 시간이 원소 개수에 따라 늘어나지 않습니다.
- 칸 번호는 키의 크기 순서와 아무 관계가 없습니다. 그래서 순서가 없습니다.

사용법은 `map`과 같습니다. `[]`, `find`, `count`, `at`, `insert`, `emplace`, `erase`, `size`가 모두 같은 뜻으로 있고, `[]`가 없는 키를 만드는 것도 같습니다.

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
using namespace std;

int main()
{
    unordered_map<string, int> itemCount;
    itemCount["Potion"] = 3;
    itemCount["Elixir"] = 1;
    itemCount.insert({"Sword", 1});

    ++itemCount["Potion"];

    if (auto it = itemCount.find("Potion"); it != itemCount.end())
    {
        cout << "Potion x" << it->second << endl;
    }

    cout << "Bow 보유: " << itemCount.count("Bow") << endl;

    itemCount.erase("Elixir");
    cout << "종류: " << itemCount.size() << endl;
    return 0;
}
```

**실행 결과**

```text
Potion x4
Bow 보유: 0
종류: 2
```

인벤토리처럼 "이름만 알면 개수를 바로 알고 싶다"는 요구에는 순서가 필요 없으므로 `unordered_map`이 맞습니다.

**순회 순서는 정해져 있지 않다**

`unordered_map`도 범위 기반 for로 돌 수 있지만, 어떤 순서로 나올지는 정해져 있지 않습니다.

```cpp
#include <iostream>
#include <string>
#include <unordered_map>
using namespace std;

int main()
{
    unordered_map<string, int> itemCount;
    itemCount["Potion"] = 3;
    itemCount["Elixir"] = 1;
    itemCount["Sword"] = 1;
    itemCount["Shield"] = 2;
    itemCount["Bow"] = 1;

    for (const auto& [name, count] : itemCount)
    {
        cout << name << " " << count << endl;
    }
    return 0;
}
```

**실행 결과(한 예)**

```text
Elixir 1
Potion 3
Sword 1
Shield 2
Bow 1
```

넣은 순서도 아니고 사전 순서도 아닙니다. 이 순서는 컴파일러와 라이브러리 버전에 따라 다르고, 원소를 더 넣으면 칸 수가 늘어나면서 기존 원소의 순서까지 바뀔 수 있습니다. `unordered_map`을 순회한 결과가 특정 순서일 것이라고 기대하는 코드를 쓰면 안 됩니다. 합계를 구하거나 모든 원소에 같은 일을 하는 것처럼 순서와 상관없는 일에만 순회를 씁니다. 이름순으로 보여 줘야 하면 `map`을 씁니다.

| | `map` | `unordered_map` |
|---|---|---|
| 헤더 | `<map>` | `<unordered_map>` |
| 안쪽 구조 | 이진 탐색 트리 | 해시 테이블 |
| 순회 순서 | 키의 크기 순서 | 정해져 있지 않음 |
| 찾기, 넣기, 지우기 | 원소가 많아지면 조금씩 느려짐 | 평균적으로 원소 개수와 무관 |
| 키 타입에 필요한 것 | `<` 비교 | 해시 함수와 `==` 비교 |
| 고르는 때 | 정렬된 순서로 보여 줘야 할 때 | 키로 찾기만 하면 될 때 |

`int`, `char`, `string`, 포인터 같은 기본 타입은 해시 함수가 표준 라이브러리에 준비되어 있어서 바로 `unordered_map`의 키로 쓸 수 있습니다.

### 18-14 `set`과 `unordered_set`

방문한 방 번호, 획득한 업적 이름처럼 "이것이 들어 있는가"만 알면 되는 데이터가 있습니다. 값은 필요 없고 키만 있으면 됩니다.

**`set`**은 값 없이 키만 저장하는 연관 컨테이너입니다. `map`에서 값을 뺀 것과 같아서, 중복이 없고 크기 순서로 정렬됩니다. 헤더는 `<set>`입니다.

```cpp
#include <iostream>
#include <set>
using namespace std;

int main()
{
    set<int> visited;
    visited.insert(3);
    visited.insert(1);
    visited.insert(3);
    visited.insert(7);
    visited.insert(1);

    cout << "방문한 방 " << visited.size() << "곳:";
    for (int room : visited)
    {
        cout << " " << room;
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
방문한 방 3곳: 1 3 7
```

- `insert`를 다섯 번 했지만 3과 1은 두 번씩이므로 원소는 3개입니다. 이미 있는 값을 `insert`하면 아무 일도 일어나지 않습니다.
- 순회하면 넣은 순서가 아니라 작은 수부터 나옵니다.
- `set`에는 `[]`가 없습니다. 넣기는 `insert`, 찾기는 `find`와 `count`, 지우기는 `erase`입니다.

**처음인지 알아내기**

`set`의 `insert`도 `map`의 `insert`처럼 `pair<반복자, bool>`을 돌려줍니다. `second`가 `true`면 새로 들어간 것이고 `false`면 이미 있던 것입니다. "넣으면서 처음인지 확인"을 한 번에 할 수 있습니다.

```cpp
#include <iostream>
#include <set>
#include <vector>
using namespace std;

int main()
{
    vector<int> path = {1, 3, 1, 7, 3};
    set<int> visited;

    for (int room : path)
    {
        auto [it, isNew] = visited.insert(room);
        if (isNew)
        {
            cout << room << "번 방: 처음 방문" << endl;
        }
        else
        {
            cout << room << "번 방: 다시 방문" << endl;
        }
    }

    if (visited.count(7) > 0)
    {
        cout << "7번 방에 간 적이 있습니다." << endl;
    }
    if (visited.find(5) == visited.end())
    {
        cout << "5번 방에는 간 적이 없습니다." << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1번 방: 처음 방문
3번 방: 처음 방문
1번 방: 다시 방문
7번 방: 처음 방문
3번 방: 다시 방문
7번 방에 간 적이 있습니다.
5번 방에는 간 적이 없습니다.
```

- `count(value)`는 있으면 1, 없으면 0입니다.
- `find(value)`는 있으면 그 원소의 반복자, 없으면 `end()`입니다.

**중복 없애고 정렬하기**

중복이 섞인 `vector`의 원소를 `set`에 모두 넣으면, 중복이 사라지고 정렬된 모음이 됩니다.

```cpp
#include <iostream>
#include <set>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> drops = {"Potion", "Gold", "Potion", "Sword", "Gold"};

    set<string> kinds;
    for (const string& item : drops)
    {
        kinds.insert(item);
    }

    cout << "드롭 " << drops.size() << "개, 종류 " << kinds.size() << "개" << endl;
    for (const string& item : kinds)
    {
        cout << item << endl;
    }
    return 0;
}
```

**실행 결과**

```text
드롭 5개, 종류 3개
Gold
Potion
Sword
```

`set`의 원소는 반복자를 통해 바꿀 수 없습니다. `map`의 키가 `const`인 것과 같은 이유입니다. 원소를 바꾸려면 지우고 새 값을 넣습니다.

**`unordered_set`**

**`unordered_set`**은 `set`의 해시 테이블 판입니다. `map`과 `unordered_map`의 관계와 같아서, 사용법은 `set`과 같고 순서가 없는 대신 찾기가 빠릅니다. 헤더는 `<unordered_set>`입니다. 업적 달성 여부처럼 순서가 필요 없고 "있는가"만 자주 물을 때 씁니다.

```cpp
#include <iostream>
#include <string>
#include <unordered_set>
using namespace std;

int main()
{
    unordered_set<string> achievements;
    achievements.insert("FirstBlood");
    achievements.insert("Rich");
    achievements.insert("FirstBlood");

    cout << "달성한 업적 " << achievements.size() << "개" << endl;

    if (achievements.count("Rich") > 0)
    {
        cout << "Rich 달성" << endl;
    }
    if (achievements.count("DragonSlayer") == 0)
    {
        cout << "DragonSlayer 미달성" << endl;
    }

    achievements.erase("Rich");
    cout << "달성한 업적 " << achievements.size() << "개" << endl;
    return 0;
}
```

**실행 결과**

```text
달성한 업적 2개
Rich 달성
DragonSlayer 미달성
달성한 업적 1개
```

| | 키만 | 키와 값 |
|---|---|---|
| 정렬됨 | `set` | `map` |
| 순서 없음, 찾기 빠름 | `unordered_set` | `unordered_map` |

### 18-15 값으로 구조체와 컨테이너 담기

`map`의 값 자리에는 `int`뿐 아니라 어떤 타입이든 올 수 있습니다. 구조체, 다른 컨테이너, 스마트 포인터를 담으면 실제 게임 데이터의 모양에 가까워집니다.

**구조체를 값으로: 아이템 데이터베이스**

아이템 하나에 가격과 설명이 함께 있어야 한다면, 값을 구조체로 둡니다.

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

struct ItemInfo
{
    int price;
    string description;
};

int main()
{
    map<string, ItemInfo> db;
    db["Potion"] = {50, "HP +30"};
    db["Sword"] = {300, "공격력 +10"};
    db.insert({"Elixir", {200, "HP 전부 회복"}});

    if (auto it = db.find("Sword"); it != db.end())
    {
        cout << it->first << ": " << it->second.price << "G, " << it->second.description << endl;
    }

    for (const auto& [name, info] : db)
    {
        cout << name << " " << info.price << "G " << info.description << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Sword: 300G, 공격력 +10
Elixir 200G HP 전부 회복
Potion 50G HP +30
Sword 300G 공격력 +10
```

- `db["Potion"] = {50, "HP +30"};`의 중괄호는 `ItemInfo` 하나를 만듭니다.
- `insert`에 넘긴 `{"Elixir", {200, "HP 전부 회복"}}`는 바깥 중괄호가 `{키, 값}` 쌍이고, 안쪽 중괄호가 값인 `ItemInfo`입니다.
- `it->second`가 `ItemInfo`이므로 멤버는 `it->second.price`로 읽습니다. `->`는 반복자에서 `pair`로, `.`은 `pair`의 `second`에서 구조체 멤버로 들어갑니다.
- 구조적 바인딩으로 받으면 `info.price`처럼 짧게 씁니다.

**컨테이너를 값으로: 직업별 스킬 목록**

키 하나에 값이 여러 개 딸려야 하면 값을 `vector`로 둡니다.

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>
using namespace std;

int main()
{
    map<string, vector<string>> skills;
    skills["Warrior"].push_back("Slash");
    skills["Mage"].push_back("Fireball");
    skills["Warrior"].push_back("Guard");
    skills["Mage"].push_back("Blizzard");
    skills["Mage"].push_back("Teleport");

    for (const auto& [job, names] : skills)
    {
        cout << job << " " << names.size() << "개:";
        for (const string& name : names)
        {
            cout << " " << name;
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Mage 3개: Fireball Blizzard Teleport
Warrior 2개: Slash Guard
```

- `skills["Warrior"]`는 `vector<string>`입니다. 처음 보는 키면 빈 `vector`가 만들어지고, 거기에 `push_back`을 합니다. 18-12의 세기 패턴과 같은 원리로, 여기서는 `[]`가 원소를 만들어 주는 동작이 필요합니다.
- 키는 사전 순서로 정렬되고, 각 `vector` 안의 스킬은 넣은 순서 그대로입니다.

**스마트 포인터를 값으로: 아이디로 몬스터 찾기**

몬스터마다 고유 번호를 붙이고 번호로 찾으려면, 키를 `int`로 하고 값을 `unique_ptr<Monster>`로 둡니다. 정렬할 필요가 없으므로 `unordered_map`을 씁니다.

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <unordered_map>
using namespace std;

class Monster
{
public:
    Monster(const string& name, int hp) : m_name(name), m_hp(hp)
    {
    }

    ~Monster()
    {
        cout << m_name << " 소멸" << endl;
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

int main()
{
    unordered_map<int, unique_ptr<Monster>> monsters;
    monsters[101] = make_unique<Monster>("Slime", 30);
    monsters.emplace(102, make_unique<Monster>("Goblin", 45));

    if (auto it = monsters.find(102); it != monsters.end())
    {
        it->second->TakeDamage(20);
        cout << it->second->GetName() << " HP " << it->second->GetHp() << endl;
    }

    if (monsters.find(999) == monsters.end())
    {
        cout << "999번 몬스터는 없습니다." << endl;
    }

    monsters.erase(101);
    cout << "남은 몬스터 " << monsters.size() << "마리" << endl;
    return 0;
}
```

**실행 결과**

```text
Goblin HP 25
999번 몬스터는 없습니다.
Slime 소멸
남은 몬스터 1마리
Goblin 소멸
```

- `it->second`가 `unique_ptr<Monster>`이므로 멤버 함수는 `it->second->TakeDamage(20)`으로 부릅니다. 첫 `->`는 반복자, 둘째 `->`는 스마트 포인터의 것입니다.
- `monsters.erase(101)`로 원소를 지우면 `unique_ptr`이 사라지면서 `Monster` 객체도 함께 소멸합니다. `Slime 소멸`이 그 자리에서 출력되었습니다.
- `main`이 끝날 때 `monsters`가 사라지면서 남아 있던 `Goblin`도 소멸합니다.
- `monsters[999]`로 읽었다면 값이 `nullptr`인 원소가 만들어지고, 그 뒤 `->`에서 프로그램이 죽습니다. 값이 포인터일 때는 18-11의 함정이 더 위험하므로 반드시 `find`로 찾습니다.

### 18-16 직접 만든 타입을 키로

좌표로 타일을 찾고 싶어서 `Vec2`를 키로 썼습니다.

```cpp
#include <iostream>
#include <map>
using namespace std;

struct Vec2
{
    int x;
    int y;
};

struct Tile
{
    char symbol;
    bool walkable;
};

int main()
{
    map<Vec2, Tile> tiles;
    tiles[{2, 1}] = {'#', false};
    cout << tiles.size() << endl;
    return 0;
}
```

**컴파일 오류**

```text
...\include\type_traits(2545): error C2678: 이항 '<': 왼쪽 피연산자로 'const _Ty' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
        with
        [
            _Ty=Vec2
        ]
...
main.cpp(19): note: 컴파일되는 클래스 템플릿 인스턴스화 'std::map<Vec2,Tile,std::less<Vec2>,std::allocator<std::pair<const Vec2,Tile>>>'에 대한 참조를 확인하세요.
...
main.cpp(20): note: 'main'에서 'std::map<Vec2,Tile,std::less<Vec2>,std::allocator<std::pair<const Vec2,Tile>>>::operator []'에 대한 첫 번째 참조를 확인하세요.
```

빌드하면 오류 한 개와 100줄이 넘는 참고 줄이 나옵니다. Chapter 17에서 템플릿 오류를 읽던 방법대로, 첫 오류 줄과 내 소스 파일 이름이 나오는 줄만 골라 읽습니다. 위 출력은 그 줄들이고, `...`은 생략한 부분입니다. 소스 파일 이름은 `main.cpp`입니다.

- 첫 줄: 이항 연산자 `<`의 왼쪽에 `const _Ty`를 놓을 수 있는 연산자가 없다는 뜻입니다. 바로 아래 `_Ty=Vec2`가 `_Ty`의 정체를 알려 줍니다. 곧 "`Vec2` 두 개를 `<`로 비교할 수 없다"는 오류입니다.
- 오류가 난 위치는 표준 라이브러리 헤더 안입니다. `map`이 키를 비교하려고 `<`를 쓰는 코드가 거기 있습니다.
- `main.cpp(19)`와 `main.cpp(20)`이 적힌 줄이 내 코드에서 원인이 된 곳입니다. 19번째 줄은 `map<Vec2, Tile> tiles;`, 20번째 줄은 `tiles[{2, 1}]`입니다.

`map`은 키를 `<`로 비교해 정렬된 자리에 넣습니다(18-10). `int`와 `string`에는 `<`가 있지만 `Vec2`에는 없습니다. Chapter 17에서 배운 연산자 오버로딩으로 `Vec2`에 `<`를 만들어 주면 됩니다.

좌표에는 "어느 쪽이 작다"는 정해진 뜻이 없으므로 규칙을 정해야 합니다. 여기서는 `y`가 작은 쪽이 먼저이고, `y`가 같으면 `x`가 작은 쪽이 먼저라고 정합니다. 화면의 위에서 아래로, 같은 줄에서는 왼쪽에서 오른쪽으로 읽는 순서입니다.

```cpp
#include <iostream>
#include <map>
using namespace std;

struct Vec2
{
    int x;
    int y;

    bool operator<(const Vec2& other) const
    {
        if (y != other.y)
        {
            return y < other.y;
        }
        return x < other.x;
    }
};

struct Tile
{
    char symbol;
    bool walkable;
};

int main()
{
    map<Vec2, Tile> tiles;
    tiles[{2, 1}] = {'#', false};
    tiles[{0, 0}] = {'S', true};
    tiles[{5, 0}] = {'D', true};
    tiles[{1, 1}] = {'T', true};

    for (const auto& [pos, tile] : tiles)
    {
        cout << "(" << pos.x << ", " << pos.y << ") " << tile.symbol << endl;
    }

    Vec2 target = {2, 1};
    if (auto it = tiles.find(target); it != tiles.end())
    {
        cout << boolalpha << "(2, 1) 이동 가능: " << it->second.walkable << endl;
    }
    return 0;
}
```

**실행 결과**

```text
(0, 0) S
(5, 0) D
(1, 1) T
(2, 1) #
(2, 1) 이동 가능: false
```

- `operator<`는 `const` 멤버 함수여야 합니다. `map` 안의 키는 `const`이기 때문입니다. 오류 메시지의 `const _Ty`가 이것을 가리킵니다.
- 순회 결과는 정한 규칙대로 `y`가 0인 줄이 먼저, 그 안에서 `x`가 작은 것이 먼저입니다.
- `tiles[{2, 1}]`의 중괄호는 `Vec2` 하나를 만듭니다.
- 타일을 넣지 않은 좌표는 `map`에 아예 없습니다. 넓은 맵에서 특별한 칸 몇 개만 기억할 때 2차원 배열보다 메모리를 훨씬 적게 씁니다.

**모든 멤버를 비교해야 한다**

`map`에는 `==`가 필요 없습니다. `map`은 `a < b`도 거짓이고 `b < a`도 거짓이면 두 키를 **같은 키**로 봅니다. 그래서 `<`가 멤버 일부만 비교하면 서로 다른 좌표가 같은 키로 취급됩니다.

```cpp
#include <iostream>
#include <map>
using namespace std;

struct Vec2
{
    int x;
    int y;

    bool operator<(const Vec2& other) const
    {
        return x < other.x;
    }
};

int main()
{
    map<Vec2, char> tiles;
    tiles[{2, 1}] = '#';
    tiles[{2, 5}] = 'T';

    cout << "원소 개수: " << tiles.size() << endl;
    for (const auto& [pos, symbol] : tiles)
    {
        cout << "(" << pos.x << ", " << pos.y << ") " << symbol << endl;
    }
    return 0;
}
```

**실행 결과**

```text
원소 개수: 1
(2, 1) T
```

`(2, 1)`과 `(2, 5)`는 `x`가 같아서 어느 쪽도 다른 쪽보다 작지 않습니다. `map`은 둘을 같은 키로 보고, 둘째 대입이 첫 원소의 값을 덮어썼습니다. 키로 쓸 타입의 `<`는 구별에 쓰이는 멤버를 모두 비교해야 합니다.

`unordered_map`이나 `unordered_set`의 키로 직접 만든 타입을 쓰려면 `<` 대신 해시 함수를 만들어 줘야 하며, 이 과정에서는 다루지 않습니다. 직접 만든 타입을 키로 쓸 때는 `map`과 `set`을 씁니다.

### 18-17 컨테이너 고르기

컨테이너는 "데이터를 어떻게 넣고 어떻게 꺼내는가"로 고릅니다.

| 필요한 것 | 컨테이너 | 이유 |
|---|---|---|
| 순서대로 쌓고 인덱스로 접근 | `vector` | 붙어 있는 메모리, `[]`가 가장 빠름 |
| 양끝에서 넣고 빼기 | `deque` | `push_front`, `pop_front`가 빠르고 `[]`도 됨 |
| 중간 삽입과 삭제가 매우 잦음 | `list` | 연결만 바꿈. 다른 반복자가 유효함 |
| 나중에 넣은 것부터 꺼내기 | `stack` | `push`, `top`, `pop`만 허용 |
| 먼저 넣은 것부터 꺼내기 | `queue` | `push`, `front`, `pop`만 허용 |
| 가장 큰 것부터 꺼내기 | `priority_queue` | 언제나 최댓값이 `top` |
| 키로 찾기 + 정렬된 순서로 순회 | `map` | 키 순서로 보관 |
| 키로 빨리 찾기만 | `unordered_map` | 해시 테이블. 순서 없음 |
| 중복 제거 + 정렬 | `set` | 키만 보관, 정렬됨 |
| 있는지만 빨리 확인 | `unordered_set` | 키만 보관, 순서 없음 |
| 직접 만든 타입이 키 | `map`, `set` | `operator<`만 있으면 됨 |

고르는 순서는 다음과 같습니다.

```text
키로 찾아야 하는가?
 ├─ 아니오 ─▶ 꺼내는 순서가 정해져 있는가?
 │             ├─ 나중에 넣은 것부터 ─▶ stack
 │             ├─ 먼저 넣은 것부터   ─▶ queue
 │             ├─ 큰 것부터          ─▶ priority_queue
 │             └─ 아니오 ─▶ 앞에서도 넣고 빼는가?
 │                           ├─ 예     ─▶ deque
 │                           └─ 아니오 ─▶ vector
 │
 └─ 예 ─▶ 값이 딸려 있는가?
           ├─ 예     ─▶ 정렬된 순회가 필요한가? ─ 예 ▶ map, 아니오 ▶ unordered_map
           └─ 아니오 ─▶ 정렬된 순회가 필요한가? ─ 예 ▶ set, 아니오 ▶ unordered_set
```

- 확신이 없으면 `vector`로 시작합니다. 원소가 수백 개 이하이면 `vector`를 처음부터 끝까지 뒤지는 것도 충분히 빠릅니다.
- `map`과 `unordered_map` 사이에서 망설여지면, 화면에 목록으로 보여 줄 데이터는 `map`, 내부에서 찾기만 하는 데이터는 `unordered_map`으로 정합니다.
- 같은 키를 여러 개 넣을 수 있는 `multimap`과 `multiset`도 표준 라이브러리에 있습니다. 대부분은 `map<키, vector<값>>`으로 대신할 수 있습니다.

컨테이너별로 쓸 수 있는 주요 함수를 한 표로 정리합니다.

| | `vector` | `deque` | `list` | `map` | `set` |
|---|---|---|---|---|---|
| `push_back` | 있음 | 있음 | 있음 | 없음 | 없음 |
| `push_front` | 없음 | 있음 | 있음 | 없음 | 없음 |
| `[]` | 인덱스 | 인덱스 | 없음 | 키 | 없음 |
| `insert` | 위치, 값 | 위치, 값 | 위치, 값 | `{키, 값}` | 값 |
| `erase` | 위치 | 위치 | 위치 | 키 또는 위치 | 값 또는 위치 |
| `find`, `count` | 없음 | 없음 | 없음 | 있음 | 있음 |
| 범위 기반 for | 됨 | 됨 | 됨 | 됨. 키 순서 | 됨. 값 순서 |

`vector`, `deque`, `list`에서 값을 찾을 때는 반복문을 직접 씁니다. 조건에 맞는 원소를 찾고 정렬하는 알고리즘은 Chapter 19에서 다룹니다.

### 18-18 종합: 아이템 DB와 인벤토리

네 가지 컨테이너를 역할에 맞게 나눠 쓰는 상점 프로그램입니다.

| 데이터 | 컨테이너 | 고른 이유 |
|---|---|---|
| 아이템 정보: 가격, 설명 | `map<string, ItemInfo>` | 이름으로 찾고, 목록은 이름순으로 보여 준다 |
| 가진 개수 | `unordered_map<string, int>` | 이름으로 개수만 찾는다. 순서가 필요 없다 |
| 받을 퀘스트 보상 | `queue<string>` | 먼저 쌓인 보상부터 받는다 |
| 도감에 등록된 아이템 | `set<string>` | 중복 없이 기록하고 이름순으로 보여 준다 |

명령은 `list`, `buy 이름`, `use 이름`, `reward`, `book`, `quit`입니다. 없는 키가 만들어지면 안 되는 조회는 모두 `find`로 하고, 개수를 늘릴 때만 `[]`를 씁니다.

```cpp
#include <iostream>
#include <map>
#include <queue>
#include <set>
#include <string>
#include <unordered_map>
using namespace std;

struct ItemInfo
{
    int price;
    string description;
};

int CountOf(const unordered_map<string, int>& owned, const string& name)
{
    if (auto it = owned.find(name); it != owned.end())
    {
        return it->second;
    }
    return 0;
}

void PrintList(const map<string, ItemInfo>& db, const unordered_map<string, int>& owned)
{
    for (const auto& [name, info] : db)
    {
        cout << name << " " << info.price << "G, 보유 " << CountOf(owned, name) << "개, " << info.description << endl;
    }
}

int main()
{
    map<string, ItemInfo> db;
    db["Potion"] = {50, "HP +30"};
    db["Elixir"] = {200, "HP 전부 회복"};
    db["Sword"] = {300, "공격력 +10"};
    db["Shield"] = {250, "방어력 +5"};

    unordered_map<string, int> owned;
    set<string> discovered;
    queue<string> rewards;
    rewards.push("Potion");
    rewards.push("Shield");
    int gold = 500;

    string command;
    cout << "> ";
    while (cin >> command && command != "quit")
    {
        if (command == "list")
        {
            PrintList(db, owned);
        }
        else if (command == "buy")
        {
            string name;
            cin >> name;
            if (auto it = db.find(name); it == db.end())
            {
                cout << name << ": 없는 아이템입니다." << endl;
            }
            else if (gold < it->second.price)
            {
                cout << "골드가 부족합니다. 가격 " << it->second.price << "G, 보유 " << gold << "G" << endl;
            }
            else
            {
                gold -= it->second.price;
                ++owned[name];
                discovered.insert(name);
                cout << name << " 구매. 남은 골드 " << gold << "G" << endl;
            }
        }
        else if (command == "use")
        {
            string name;
            cin >> name;
            if (auto it = owned.find(name); it == owned.end())
            {
                cout << name << ": 가지고 있지 않습니다." << endl;
            }
            else
            {
                --it->second;
                cout << name << " 사용. 남은 개수 " << it->second << endl;
                if (it->second == 0)
                {
                    owned.erase(it);
                }
            }
        }
        else if (command == "reward")
        {
            if (rewards.empty())
            {
                cout << "받을 보상이 없습니다." << endl;
            }
            else
            {
                string name = rewards.front();
                rewards.pop();
                ++owned[name];
                discovered.insert(name);
                cout << "보상 " << name << " 획득. 남은 보상 " << rewards.size() << "개" << endl;
            }
        }
        else if (command == "book")
        {
            cout << "도감 " << discovered.size() << "/" << db.size() << ":";
            for (const string& name : discovered)
            {
                cout << " " << name;
            }
            cout << endl;
        }
        else
        {
            cout << "알 수 없는 명령입니다." << endl;
        }
        cout << "> ";
    }
    return 0;
}
```

`>` 뒤에 명령을 한 줄씩 입력한 실행 결과입니다.

**실행 결과**

```text
> list
Elixir 200G, 보유 0개, HP 전부 회복
Potion 50G, 보유 0개, HP +30
Shield 250G, 보유 0개, 방어력 +5
Sword 300G, 보유 0개, 공격력 +10
> buy Potion
Potion 구매. 남은 골드 450G
> buy Potion
Potion 구매. 남은 골드 400G
> buy Sord
Sord: 없는 아이템입니다.
> buy Sword
Sword 구매. 남은 골드 100G
> buy Elixir
골드가 부족합니다. 가격 200G, 보유 100G
> use Potion
Potion 사용. 남은 개수 1
> use Potion
Potion 사용. 남은 개수 0
> use Potion
Potion: 가지고 있지 않습니다.
> reward
보상 Potion 획득. 남은 보상 1개
> reward
보상 Shield 획득. 남은 보상 0개
> reward
받을 보상이 없습니다.
> book
도감 3/4: Potion Shield Sword
> list
Elixir 200G, 보유 0개, HP 전부 회복
Potion 50G, 보유 1개, HP +30
Shield 250G, 보유 1개, 방어력 +5
Sword 300G, 보유 1개, 공격력 +10
> quit
```

- `list`의 출력은 `db`에 넣은 순서인 Potion, Elixir, Sword, Shield가 아니라 이름순입니다. `map`을 순회했기 때문에 정렬 코드가 따로 없습니다.
- `buy Sord`는 `db.find`가 `end()`를 돌려주어 "없는 아이템"으로 처리됩니다. `db[name]`으로 읽었다면 가격 0짜리 `Sord`가 데이터베이스에 생기고 공짜로 팔렸을 것입니다.
- `if (auto it = db.find(name); it == db.end()) ... else if ... else ...`에서 `it`은 이어지는 `else if`와 `else` 블록에서도 쓸 수 있습니다.
- `CountOf`는 `owned`를 `const` 참조로 받아 `find`로 읽습니다. 가지지 않은 아이템을 물어도 `owned`에 개수 0짜리 원소가 생기지 않습니다.
- `use`에서 개수가 0이 되면 `owned.erase(it)`로 원소를 지웁니다. 그래서 세 번째 `use Potion`은 `find`에서 찾지 못합니다.
- `++owned[name];`은 처음 얻는 아이템이면 0에서 시작해 1이 됩니다. 원소가 만들어져야 하는 자리이므로 `[]`를 썼습니다.
- `reward`는 `queue`에 넣은 순서대로 Potion, Shield를 줍니다.
- `discovered`는 `set`이므로 Potion을 사고 보상으로 또 받아도 한 번만 기록되고, `book`은 이름순으로 출력합니다.

## 연습문제

정답 코드는 프로젝트의 C++ 언어 표준이 C++17일 때 컴파일됩니다. 입력 예의 값은 한 줄씩 그대로 입력합니다.

### 쉬움

#### 1. 반복자로 출력하기

`vector<int> v = {3, 6, 9, 12};`의 원소를 `begin()`, `end()`, `++`, `*`를 쓰는 반복자 반복문으로 한 줄에 출력하세요. 범위 기반 for와 `[]`는 쓰지 않습니다.

**입력 예**

없음

**출력 예**

```text
3 6 9 12
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {3, 6, 9, 12};

    for (auto it = v.begin(); it != v.end(); ++it)
    {
        cout << *it << " ";
    }
    cout << endl;
    return 0;
}
```

`begin()`에서 출발해 `end()`와 같아지기 전까지 `++it`으로 나아가며 `*it`을 출력합니다.

</details>

#### 2. 짝수 모두 지우기

첫 줄에 개수 N, 둘째 줄에 정수 N개를 입력받아 `vector`에 담고, 짝수를 모두 지운 뒤 남은 원소와 개수를 출력하세요. 짝수가 연달아 있어도 빠짐없이 지워야 합니다.

**입력 예**

```text
8
4 7 2 2 9 6 6 1
```

**출력 예**

```text
7 9 1
남은 개수: 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int n;
    cin >> n;

    vector<int> v;
    for (int i = 0; i < n; i++)
    {
        int value;
        cin >> value;
        v.push_back(value);
    }

    for (auto it = v.begin(); it != v.end(); )
    {
        if (*it % 2 == 0)
        {
            it = v.erase(it);
        }
        else
        {
            ++it;
        }
    }

    for (int x : v)
    {
        cout << x << " ";
    }
    cout << endl;
    cout << "남은 개수: " << v.size() << endl;
    return 0;
}
```

지웠을 때는 `erase`가 돌려준 반복자를 받고, 지우지 않았을 때만 `++it`을 합니다.

</details>

#### 3. `map` 순회하기

첫 줄에 개수 N, 이어서 N줄에 이름과 점수를 입력받아 `map<string, int>`에 넣고, 이름순으로 출력하세요.

**입력 예**

```text
4
Coco 70
Arin 80
Dana 95
Bora 60
```

**출력 예**

```text
Arin 80
Bora 60
Coco 70
Dana 95
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    int n;
    cin >> n;

    map<string, int> scores;
    for (int i = 0; i < n; i++)
    {
        string name;
        int score;
        cin >> name >> score;
        scores[name] = score;
    }

    for (const auto& [name, score] : scores)
    {
        cout << name << " " << score << endl;
    }
    return 0;
}
```

`map`은 키 순서로 보관하므로 정렬 코드 없이 이름순으로 나옵니다.

</details>

#### 4. `find`로 안전하게 찾기

`map<string, int>`에 `Potion` 50, `Elixir` 200, `Sword` 300을 넣으세요. 이름을 입력받아 있으면 가격을, 없으면 "없는 아이템"을 출력하고, 마지막 줄에 `map`의 원소 개수를 출력하세요. 없는 이름을 찾아도 원소 개수가 늘어나면 안 됩니다.

**입력 예**

```text
Elixer
```

**출력 예**

```text
Elixer: 없는 아이템
종류: 3
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Elixir"] = 200;
    prices["Sword"] = 300;

    string name;
    cin >> name;

    if (auto it = prices.find(name); it != prices.end())
    {
        cout << name << ": " << it->second << "G" << endl;
    }
    else
    {
        cout << name << ": 없는 아이템" << endl;
    }
    cout << "종류: " << prices.size() << endl;
    return 0;
}
```

`prices[name]`으로 읽으면 `Elixer`가 값 0으로 만들어져 종류가 4가 됩니다. `find`는 원소를 만들지 않습니다.

</details>

#### 5. 서로 다른 수 세기

첫 줄에 개수 N, 둘째 줄에 정수 N개를 입력받아, 서로 다른 수가 몇 개인지와 그 수들을 작은 것부터 출력하세요.

**입력 예**

```text
8
5 3 5 1 3 3 9 1
```

**출력 예**

```text
서로 다른 수: 4개
1 3 5 9
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <set>
using namespace std;

int main()
{
    int n;
    cin >> n;

    set<int> numbers;
    for (int i = 0; i < n; i++)
    {
        int value;
        cin >> value;
        numbers.insert(value);
    }

    cout << "서로 다른 수: " << numbers.size() << "개" << endl;
    for (int x : numbers)
    {
        cout << x << " ";
    }
    cout << endl;
    return 0;
}
```

`set`은 이미 있는 값을 다시 넣지 않고, 순회하면 작은 값부터 나옵니다.

</details>

### 보통

#### 6. 글자 빈도

영어 소문자로 된 단어 하나를 입력받아, 각 글자가 몇 번 나오는지 글자의 알파벳 순서로 출력하세요.

**입력 예**

```text
banana
```

**출력 예**

```text
a 3
b 1
n 2
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <map>
#include <string>
using namespace std;

int main()
{
    string word;
    cin >> word;

    map<char, int> frequency;
    for (char c : word)
    {
        ++frequency[c];
    }

    for (const auto& [letter, times] : frequency)
    {
        cout << letter << " " << times << endl;
    }
    return 0;
}
```

키가 `char`인 `map`입니다. `char`는 코드 값으로 비교되므로 알파벳 순서로 정렬됩니다.

</details>

#### 7. 최근 방문 기록

첫 줄에 보관할 개수 K와 방문 횟수 N, 둘째 줄에 방문한 장소 이름 N개를 입력받으세요. 장소를 차례로 기록하되 K개를 넘으면 가장 오래된 기록을 지우고 "이름 삭제"를 출력합니다. 마지막에 남은 기록을 최근 것부터 출력하세요.

**입력 예**

```text
3 5
Town Forest Cave Castle Tower
```

**출력 예**

```text
Town 삭제
Forest 삭제
최근 방문: Tower Castle Cave
```

<details><summary>정답</summary>

```cpp
#include <deque>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    size_t limit;
    int n;
    cin >> limit >> n;

    deque<string> history;
    for (int i = 0; i < n; i++)
    {
        string place;
        cin >> place;

        history.push_back(place);
        if (history.size() > limit)
        {
            cout << history.front() << " 삭제" << endl;
            history.pop_front();
        }
    }

    cout << "최근 방문:";
    for (auto it = history.end(); it != history.begin(); )
    {
        --it;
        cout << " " << *it;
    }
    cout << endl;
    return 0;
}
```

뒤에 넣고 앞에서 빼므로 `deque`를 씁니다. 최근 것부터 출력하려고 `end()`에서 `begin()` 쪽으로 반복자를 거꾸로 옮겼습니다.

</details>

#### 8. 괄호 짝 맞추기

첫 줄에 개수 N, 이어서 N줄에 `(`, `)`, `[`, `]`, `{`, `}`로만 이루어진 문자열을 입력받아, 괄호의 짝이 올바르면 "올바름", 아니면 "올바르지 않음"을 출력하세요. 여는 괄호는 같은 종류의 닫는 괄호로, 나중에 연 것부터 닫아야 합니다.

**입력 예**

```text
4
([]{})
([)]
((
)(
```

**출력 예**

```text
올바름
올바르지 않음
올바르지 않음
올바르지 않음
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <stack>
#include <string>
using namespace std;

bool IsBalanced(const string& text)
{
    stack<char> opened;
    for (char c : text)
    {
        if (c == '(' || c == '[' || c == '{')
        {
            opened.push(c);
        }
        else
        {
            if (opened.empty())
            {
                return false;
            }

            char last = opened.top();
            opened.pop();

            if (c == ')' && last != '(')
            {
                return false;
            }
            if (c == ']' && last != '[')
            {
                return false;
            }
            if (c == '}' && last != '{')
            {
                return false;
            }
        }
    }
    return opened.empty();
}

int main()
{
    int n;
    cin >> n;

    for (int i = 0; i < n; i++)
    {
        string text;
        cin >> text;

        if (IsBalanced(text))
        {
            cout << "올바름" << endl;
        }
        else
        {
            cout << "올바르지 않음" << endl;
        }
    }
    return 0;
}
```

여는 괄호는 쌓고, 닫는 괄호가 나오면 맨 위의 여는 괄호와 종류가 맞는지 봅니다. 가장 나중에 연 괄호가 가장 먼저 닫혀야 하므로 `stack`이 맞습니다. 닫는 괄호가 나왔는데 `stack`이 비어 있거나, 끝났는데 `stack`에 남은 것이 있으면 짝이 맞지 않는 것입니다.

</details>

### 어려움

#### 9. 상점 시스템

상점을 만드세요. 데이터는 다음과 같이 둡니다.

- 아이템 가격: `map<string, int>`. `Potion` 50, `Elixir` 200, `Sword` 300, `Shield` 250
- 상점 재고: `unordered_map<string, int>`. `Potion` 3, `Elixir` 1, `Sword` 1, `Shield` 0
- 플레이어의 보유 개수: `unordered_map<string, int>`. 처음에는 비어 있음
- 골드: 600

명령을 `quit`이 나올 때까지 한 줄씩 입력받아 처리합니다.

- `buy 이름`: 없는 아이템이면 "이름: 없는 아이템", 재고가 0이면 "이름: 품절", 골드가 모자라면 "이름: 골드 부족"을 출력합니다. 살 수 있으면 골드와 재고를 줄이고 보유 개수를 늘린 뒤 "이름 구매, 골드 nG"를 출력합니다. 검사는 적힌 순서대로 합니다.
- `sell 이름`: 가지고 있지 않으면 "이름: 가지고 있지 않음"을 출력합니다. 가지고 있으면 가격의 절반을 골드로 받고, 보유 개수를 줄이고, 재고를 늘린 뒤 "이름 판매, 골드 nG"를 출력합니다. 보유 개수가 0이 되면 그 원소를 지웁니다.
- `list`: 모든 아이템을 이름순으로 "이름 가격G 재고 n 보유 n"으로 출력하고, 마지막 줄에 "골드 nG"를 출력합니다.

**입력 예**

```text
buy Potion
buy Sword
buy Sword
buy Elixir
buy Bow
buy Shield
sell Potion
sell Potion
buy Potion
buy Potion
list
quit
```

**출력 예**

```text
Potion 구매, 골드 550G
Sword 구매, 골드 250G
Sword: 품절
Elixir 구매, 골드 50G
Bow: 없는 아이템
Shield: 품절
Potion 판매, 골드 75G
Potion: 가지고 있지 않음
Potion 구매, 골드 25G
Potion: 골드 부족
Elixir 200G 재고 0 보유 1
Potion 50G 재고 2 보유 1
Shield 250G 재고 0 보유 0
Sword 300G 재고 0 보유 1
골드 25G
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <map>
#include <string>
#include <unordered_map>
using namespace std;

int CountOf(const unordered_map<string, int>& counts, const string& name)
{
    if (auto it = counts.find(name); it != counts.end())
    {
        return it->second;
    }
    return 0;
}

int main()
{
    map<string, int> prices;
    prices["Potion"] = 50;
    prices["Elixir"] = 200;
    prices["Sword"] = 300;
    prices["Shield"] = 250;

    unordered_map<string, int> stock;
    stock["Potion"] = 3;
    stock["Elixir"] = 1;
    stock["Sword"] = 1;
    stock["Shield"] = 0;

    unordered_map<string, int> owned;
    int gold = 600;

    string command;
    while (cin >> command && command != "quit")
    {
        if (command == "buy")
        {
            string name;
            cin >> name;

            auto priceIt = prices.find(name);
            if (priceIt == prices.end())
            {
                cout << name << ": 없는 아이템" << endl;
            }
            else if (CountOf(stock, name) == 0)
            {
                cout << name << ": 품절" << endl;
            }
            else if (gold < priceIt->second)
            {
                cout << name << ": 골드 부족" << endl;
            }
            else
            {
                gold -= priceIt->second;
                --stock[name];
                ++owned[name];
                cout << name << " 구매, 골드 " << gold << "G" << endl;
            }
        }
        else if (command == "sell")
        {
            string name;
            cin >> name;

            auto ownedIt = owned.find(name);
            if (ownedIt == owned.end())
            {
                cout << name << ": 가지고 있지 않음" << endl;
            }
            else
            {
                gold += prices.at(name) / 2;
                ++stock[name];
                --ownedIt->second;
                if (ownedIt->second == 0)
                {
                    owned.erase(ownedIt);
                }
                cout << name << " 판매, 골드 " << gold << "G" << endl;
            }
        }
        else if (command == "list")
        {
            for (const auto& [name, price] : prices)
            {
                cout << name << " " << price << "G 재고 " << CountOf(stock, name) << " 보유 " << CountOf(owned, name) << endl;
            }
            cout << "골드 " << gold << "G" << endl;
        }
    }
    return 0;
}
```

- 가격은 이름순 목록이 필요하므로 `map`, 재고와 보유 개수는 찾기만 하므로 `unordered_map`에 둡니다.
- 없는 아이템인지는 `prices.find`로 확인합니다. `prices[name]`으로 읽으면 `Bow`가 가격 0으로 등록됩니다.
- `CountOf`는 `find`로 읽어서, 없는 이름을 물어도 원소를 만들지 않고 0을 돌려줍니다.
- `sell`에서는 `owned`에 있는 아이템이 반드시 `prices`에도 있으므로 `prices.at(name)`으로 읽었습니다.
- 보유 개수가 0이 된 원소를 지워 두면 "가지고 있는가"를 `find` 한 번으로 판단할 수 있습니다.

</details>

#### 10. 퀘스트 관리자

퀘스트를 수락하고, 목표를 달성하고, 보고해서 보상을 받는 관리자를 만드세요. 전체 퀘스트는 다음과 같고 `map<int, Quest>`에 담습니다.

| 번호 | 제목 | 선행 퀘스트 | 보상 |
|---|---|---|---|
| 1 | 슬라임 퇴치 | 없음 | 100G |
| 2 | 고블린 소굴 | 1번 | 200G |
| 3 | 오크 족장 | 2번 | 400G |
| 4 | 약초 채집 | 없음 | 50G |

상태는 진행 중인 퀘스트 `map<int, Quest>`, 목표를 달성하고 보고를 기다리는 번호 `queue<int>`, 완료한 번호 `set<int>`로 관리합니다. 명령을 `quit`이 나올 때까지 입력받아 처리합니다.

- `accept 번호`: 없는 번호면 "n번: 없는 퀘스트입니다.", 이미 수락한 적이 있으면 "n번: 이미 받았거나 끝낸 퀘스트입니다.", 선행 퀘스트를 완료하지 않았으면 "n번: 선행 퀘스트 m번을 먼저 완료해야 합니다."를 출력합니다. 문제가 없으면 진행 중에 넣고 "n번 [제목] 수락"을 출력합니다. 검사는 적힌 순서대로 합니다.
- `finish 번호`: 진행 중이 아니면 "n번: 진행 중이 아닙니다."를 출력합니다. 진행 중이면 진행 중에서 빼서 보고 대기열에 넣고 "n번 목표 달성. 보고 대기 k건"을 출력합니다.
- `report`: 대기열이 비었으면 "보고할 퀘스트가 없습니다."를 출력합니다. 아니면 가장 먼저 대기한 퀘스트를 완료 처리하고 보상을 받은 뒤 "n번 [제목] 완료. 보상 rG, 보유 gG"를 출력합니다.
- `status`: "진행 중 k건", 진행 중인 퀘스트마다 "- n번 제목", "보고 대기 k건", "완료:" 뒤에 완료한 번호를 작은 것부터 출력합니다.

**입력 예**

```text
accept 2
accept 1
accept 4
accept 1
accept 9
finish 2
finish 4
finish 1
accept 2
report
report
accept 2
status
finish 2
report
report
status
quit
```

**출력 예**

```text
2번: 선행 퀘스트 1번을 먼저 완료해야 합니다.
1번 [슬라임 퇴치] 수락
4번 [약초 채집] 수락
1번: 이미 받았거나 끝낸 퀘스트입니다.
9번: 없는 퀘스트입니다.
2번: 진행 중이 아닙니다.
4번 목표 달성. 보고 대기 1건
1번 목표 달성. 보고 대기 2건
2번: 선행 퀘스트 1번을 먼저 완료해야 합니다.
4번 [약초 채집] 완료. 보상 50G, 보유 50G
1번 [슬라임 퇴치] 완료. 보상 100G, 보유 150G
2번 [고블린 소굴] 수락
진행 중 1건
- 2번 고블린 소굴
보고 대기 0건
완료: 1 4
2번 목표 달성. 보고 대기 1건
2번 [고블린 소굴] 완료. 보상 200G, 보유 350G
보고할 퀘스트가 없습니다.
진행 중 0건
보고 대기 0건
완료: 1 2 4
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <map>
#include <queue>
#include <set>
#include <string>
using namespace std;

struct Quest
{
    string title;
    int prerequisite;
    int reward;
};

int main()
{
    map<int, Quest> allQuests;
    allQuests[1] = {"슬라임 퇴치", 0, 100};
    allQuests[2] = {"고블린 소굴", 1, 200};
    allQuests[3] = {"오크 족장", 2, 400};
    allQuests[4] = {"약초 채집", 0, 50};

    map<int, Quest> active;
    queue<int> waiting;
    set<int> done;
    set<int> accepted;
    int gold = 0;

    string command;
    while (cin >> command && command != "quit")
    {
        if (command == "accept")
        {
            int id;
            cin >> id;

            auto it = allQuests.find(id);
            if (it == allQuests.end())
            {
                cout << id << "번: 없는 퀘스트입니다." << endl;
            }
            else if (accepted.count(id) > 0)
            {
                cout << id << "번: 이미 받았거나 끝낸 퀘스트입니다." << endl;
            }
            else if (it->second.prerequisite != 0 && done.count(it->second.prerequisite) == 0)
            {
                cout << id << "번: 선행 퀘스트 " << it->second.prerequisite << "번을 먼저 완료해야 합니다." << endl;
            }
            else
            {
                active.insert({id, it->second});
                accepted.insert(id);
                cout << id << "번 [" << it->second.title << "] 수락" << endl;
            }
        }
        else if (command == "finish")
        {
            int id;
            cin >> id;

            if (auto it = active.find(id); it == active.end())
            {
                cout << id << "번: 진행 중이 아닙니다." << endl;
            }
            else
            {
                active.erase(it);
                waiting.push(id);
                cout << id << "번 목표 달성. 보고 대기 " << waiting.size() << "건" << endl;
            }
        }
        else if (command == "report")
        {
            if (waiting.empty())
            {
                cout << "보고할 퀘스트가 없습니다." << endl;
            }
            else
            {
                int id = waiting.front();
                waiting.pop();
                done.insert(id);

                const Quest& quest = allQuests.at(id);
                gold += quest.reward;
                cout << id << "번 [" << quest.title << "] 완료. 보상 " << quest.reward << "G, 보유 " << gold << "G" << endl;
            }
        }
        else if (command == "status")
        {
            cout << "진행 중 " << active.size() << "건" << endl;
            for (const auto& [id, quest] : active)
            {
                cout << "- " << id << "번 " << quest.title << endl;
            }
            cout << "보고 대기 " << waiting.size() << "건" << endl;
            cout << "완료:";
            for (int id : done)
            {
                cout << " " << id;
            }
            cout << endl;
        }
    }
    return 0;
}
```

- `queue`는 안에 무엇이 들어 있는지 찾아볼 수 없습니다. 그래서 "이미 수락한 적이 있는가"는 `set<int> accepted`에 따로 기록해 `count`로 확인합니다.
- 선행 조건은 `done.count(선행 번호)`로 검사합니다. 1번이 보고 대기 중일 때는 아직 `done`에 없으므로 2번을 수락할 수 없습니다.
- `report`는 `queue`의 맨 앞부터 처리하므로 먼저 달성한 4번이 1번보다 먼저 완료됩니다.
- 대기열의 번호는 `accept`에서 `allQuests`에 있는 것을 확인한 번호이므로 `allQuests.at(id)`로 읽었습니다.
- `active`와 `done`은 정렬된 컨테이너라서 `status`의 출력이 번호순입니다.

</details>

---

[<< 이전 문서](./17-template-generic.md) / [다음 문서 >>](./19-stl-algorithm-lambda.md)

[상위 문서로 돌아가기](./README.md)
