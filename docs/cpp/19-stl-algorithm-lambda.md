# Chapter 19 STL 알고리즘과 람다

## 학습 목표

- 반복자 쌍으로 범위를 넘겨 `sort`, `find`, `count`를 사용할 수 있다.
- 람다를 만들어 변수에 담거나 알고리즘에 바로 넘길 수 있다.
- 캡처로 람다 바깥의 변수를 값 또는 참조로 사용할 수 있다.
- `find_if`, `count_if`, `any_of`, `all_of`로 조건에 맞는 원소를 다룰 수 있다.
- `remove_if`와 `erase`를 묶어 조건에 맞는 원소를 지울 수 있다.
- `std::function`으로 람다를 매개변수나 멤버로 저장할 수 있다.
- `<random>`으로 범위가 정해진 난수를 만들고 `shuffle`로 섞을 수 있다.

## 본문

### 19-1 반복문 대신 이름 있는 함수

점수 목록에서 최고 점수를 구하고, 82점이 몇 개인지 세고, 60점이 몇 번째에 있는지 찾는 프로그램입니다. 지금까지는 세 가지 일을 모두 반복문으로 직접 썼습니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88, 82};

    int best = scores[0];
    for (int s : scores)
    {
        if (s > best)
        {
            best = s;
        }
    }

    int count82 = 0;
    for (int s : scores)
    {
        if (s == 82)
        {
            count82++;
        }
    }

    int index60 = -1;
    for (size_t i = 0; i < scores.size(); i++)
    {
        if (scores[i] == 60)
        {
            index60 = static_cast<int>(i);
            break;
        }
    }

    cout << "최고 점수: " << best << endl;
    cout << "82점 개수: " << count82 << endl;
    cout << "60점 위치: " << index60 << endl;
    return 0;
}
```

**실행 결과**

```text
최고 점수: 95
82점 개수: 2
60점 위치: 3
```

세 반복문은 모양이 거의 같습니다. 무엇을 하는 반복문인지 알려면 안쪽의 `if`와 대입문을 읽어야 합니다. 이런 반복문은 프로그램마다 되풀이해서 나오므로, 표준 라이브러리는 이것들을 이름 있는 함수로 미리 만들어 두었습니다. 이 함수들을 **알고리즘**이라고 합니다. 알고리즘은 원소의 범위를 받아 정렬, 검색, 세기 같은 일을 해 주는 표준 라이브러리 함수입니다. 대부분 `<algorithm>` 헤더에 있습니다.

같은 프로그램을 알고리즘으로 쓰면 다음과 같습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88, 82};

    auto bestIt = max_element(scores.begin(), scores.end());
    auto it60 = find(scores.begin(), scores.end(), 60);

    cout << "최고 점수: " << *bestIt << endl;
    cout << "82점 개수: " << count(scores.begin(), scores.end(), 82) << endl;
    cout << "60점 위치: " << it60 - scores.begin() << endl;
    return 0;
}
```

**실행 결과**

```text
최고 점수: 95
82점 개수: 2
60점 위치: 3
```

- `max_element`는 가장 큰 원소를 찾고, `count`는 값이 같은 원소를 세고, `find`는 값이 같은 첫 원소를 찾습니다. 함수 이름이 곧 하는 일입니다.
- 결과는 반복문으로 쓴 프로그램과 같습니다.
- `max_element`와 `find`는 값이 아니라 그 원소를 가리키는 반복자를 돌려줍니다. 그래서 값을 읽을 때 `*bestIt`처럼 `*`를 붙였습니다. 반복자를 인덱스로 바꾸는 `it60 - scores.begin()`은 19-3에서 다룹니다.

**범위는 반복자 두 개로 넘깁니다**

알고리즘은 컨테이너를 통째로 받지 않습니다. "어디부터 어디까지"를 나타내는 반복자 두 개를 받습니다. Chapter 18에서 본 대로 `begin()`은 첫 원소를 가리키고 `end()`는 마지막 원소의 다음 자리를 가리킵니다.

```text
인덱스      0     1     2     3     4     5
         ┌─────┬─────┬─────┬─────┬─────┬─────┐
scores   │ 70  │ 95  │ 82  │ 60  │ 88  │ 82  │
         └─────┴─────┴─────┴─────┴─────┴─────┘
            ▲                                   ▲
            scores.begin()                      scores.end()
            범위의 시작                          범위의 끝: 마지막 원소의 다음
```

알고리즘은 첫 번째 반복자가 가리키는 원소부터 시작해, 두 번째 반복자에 닿기 직전까지 처리합니다. 두 번째 반복자가 가리키는 자리는 범위에 들어가지 않습니다. 그래서 `(scores.begin(), scores.end())`는 벡터 전체입니다.

범위를 반복자로 받기 때문에 알고리즘 하나가 `vector`, `deque`, `list`, 배열에 모두 쓰입니다. 또 `begin() + 1`처럼 다른 반복자를 넘기면 컨테이너의 일부만 처리할 수 있습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88, 82};

    cout << "전체의 최고 점수   : " << *max_element(scores.begin(), scores.end()) << endl;
    cout << "앞 3개의 최고 점수 : " << *max_element(scores.begin(), scores.begin() + 3) << endl;
    cout << "뒤 3개의 최고 점수 : " << *max_element(scores.begin() + 3, scores.end()) << endl;
    return 0;
}
```

**실행 결과**

```text
전체의 최고 점수   : 95
앞 3개의 최고 점수 : 95
뒤 3개의 최고 점수 : 88
```

- `(scores.begin(), scores.begin() + 3)`은 인덱스 0, 1, 2의 세 원소입니다. 인덱스 3은 범위의 끝이라서 들어가지 않습니다.
- `(scores.begin() + 3, scores.end())`는 인덱스 3부터 마지막까지입니다.

자주 쓰는 알고리즘을 하는 일에 따라 나누면 다음과 같습니다.

| 하는 일 | 알고리즘 | 절 |
|---|---|---|
| 정렬 | `sort` | 19-2, 19-7 |
| 값으로 찾기, 세기 | `find`, `count` | 19-3 |
| 조건으로 찾기, 세기 | `find_if`, `count_if` | 19-4, 19-8 |
| 조건 검사 | `any_of`, `all_of`, `none_of` | 19-9 |
| 원소마다 실행, 변환 | `for_each`, `transform` | 19-12 |
| 조건에 맞는 원소 지우기 | `remove_if` | 19-13 |
| 최소, 최대, 합계 | `min_element`, `max_element`, `accumulate` | 19-14 |
| 뒤집기, 중복 제거 | `reverse`, `unique` | 19-15 |
| 섞기 | `shuffle` | 19-17 |

### 19-2 `sort`

`sort`는 범위의 원소를 작은 것부터 큰 순서로 다시 늘어놓습니다. 이 순서를 오름차순이라고 합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    sort(scores.begin(), scores.end());

    for (int s : scores)
    {
        cout << s << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
60 70 82 88 95 
```

- `sort`는 새 벡터를 만들지 않고 `scores` 안의 원소 순서를 바꿉니다. 정렬하기 전의 순서는 남지 않습니다.
- 원래 순서도 필요하면 `vector<int> sorted = scores;`로 복사본을 만든 뒤 복사본을 정렬합니다.

**문자열 정렬**

`string`은 `<`로 사전 순서를 비교하므로 `vector<string>`도 같은 방법으로 정렬됩니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> names = {"Orc", "Slime", "Dragon", "Goblin"};

    sort(names.begin(), names.end());

    for (const string& name : names)
    {
        cout << name << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Dragon
Goblin
Orc
Slime
```

문자열 비교는 첫 글자부터 문자 코드를 비교합니다. ASCII 코드에서 대문자는 소문자보다 앞이므로 `"Zombie"`는 `"ant"`보다 앞에 놓입니다. 이름의 대소문자 규칙을 통일해 두면 사전 순서와 같아집니다.

**범위의 일부만 정렬하기**

반복자를 바꿔 넘기면 그 구간만 정렬됩니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {9, 7, 5, 3, 8, 6, 4};

    sort(v.begin(), v.begin() + 4);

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
3 5 7 9 8 6 4 
```

앞의 네 원소 `9 7 5 3`만 `3 5 7 9`로 정렬되고, 뒤의 `8 6 4`는 그대로입니다.

**배열 정렬하기**

배열에는 `begin()`이 없지만 포인터가 반복자 역할을 합니다. 배열 이름은 첫 원소의 주소이고, `배열 이름 + 원소 개수`는 마지막 원소의 다음 주소입니다.

```cpp
#include <algorithm>
#include <iostream>
using namespace std;

int main()
{
    int damage[5] = {15, 8, 22, 5, 12};

    sort(damage, damage + 5);

    for (int d : damage)
    {
        cout << d << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
5 8 12 15 22 
```

**정렬하려면 `<`가 있어야 합니다**

`sort`는 두 원소를 `<`로 비교해서 순서를 정합니다. `int`와 `string`에는 `<`가 있지만 직접 만든 구조체에는 없습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

int main()
{
    vector<Item> items = { {"Sword", 300}, {"Potion", 50}, {"Elixir", 200} };

    sort(items.begin(), items.end());

    cout << items[0].name << endl;
    return 0;
}
```

**컴파일 오류**

```text
algorithm(8923): error C3889: 클래스 형식 'std::less<void>'의 개체에 대한 호출: 일치하는 호출 연산자를 찾을 수 없습니다.
type_traits(2555): note: 이항 '<': 왼쪽 피연산자로 'Item' 형식을 사용하는 연산자가 없거나 허용되는 변환이 없습니다.
```

오류는 표준 라이브러리 헤더 `algorithm` 안에서 보고됩니다. Chapter 17에서 템플릿 오류를 읽은 방법 그대로, 메시지 가운데 `'<'`와 `'Item'`이 함께 나오는 줄을 찾습니다. `Item`에 `<`가 없다는 뜻입니다. 줄 번호와 뒤따르는 설명 줄의 수는 Visual Studio 버전에 따라 다를 수 있습니다.

Chapter 17에서 배운 연산자 오버로딩으로 `operator<`를 만들면 정렬됩니다. 여기서는 가격이 싼 것이 앞이라고 정합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;

    bool operator<(const Item& other) const
    {
        return price < other.price;
    }
};

int main()
{
    vector<Item> items = { {"Sword", 300}, {"Potion", 50}, {"Elixir", 200} };

    sort(items.begin(), items.end());

    for (const Item& item : items)
    {
        cout << item.name << " " << item.price << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Potion 50
Elixir 200
Sword 300
```

`operator<`는 타입에 기준을 하나만 정해 둡니다. 어떤 때는 가격순, 어떤 때는 이름순으로 정렬하고 싶다면 호출할 때 기준을 넘기는 방법이 필요합니다. 그 방법은 19-7에서 다룹니다.

**C 대응: `qsort`**

C에서는 `qsort`에 비교 함수의 주소를 넘겨 정렬했습니다.

```c
#include <stdio.h>
#include <stdlib.h>

int CompareInt(const void *a, const void *b)
{
    int x = *(const int *)a;
    int y = *(const int *)b;

    return (x > y) - (x < y);
}

int main(void)
{
    int scores[5] = {70, 95, 82, 60, 88};

    qsort(scores, 5, sizeof(int), CompareInt);

    for (int i = 0; i < 5; i++)
    {
        printf("%d ", scores[i]);
    }
    printf("\n");
    return 0;
}
```

같은 일을 C++에서는 한 줄로 씁니다.

```cpp
sort(scores.begin(), scores.end());
```

| | C의 `qsort` | C++의 `sort` |
|---|---|---|
| 범위 | 시작 주소, 원소 개수, 원소 크기를 따로 넘김 | 반복자 두 개 |
| 원소 타입 | `void *`로 받아 비교 함수에서 직접 캐스트 | 템플릿이라 컴파일러가 타입을 앎 |
| 비교 방법 | 비교 함수가 반드시 필요 | `<`가 있으면 생략 |
| 타입 실수 | 캐스트를 잘못 써도 컴파일됨 | 타입이 맞지 않으면 컴파일 오류 |

### 19-3 `find`와 `count`

`find`는 범위에서 주어진 값과 같은 첫 원소를 찾아 그 원소를 가리키는 반복자를 돌려줍니다. 찾지 못하면 범위의 끝, 곧 두 번째로 넘긴 반복자를 돌려줍니다. Chapter 18에서 `map`의 `find`가 `end()`로 "없음"을 알린 것과 같은 약속입니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    auto it = find(scores.begin(), scores.end(), 82);
    if (it != scores.end())
    {
        cout << "82점을 찾았습니다: " << *it << endl;
    }

    auto it2 = find(scores.begin(), scores.end(), 100);
    if (it2 == scores.end())
    {
        cout << "100점은 없습니다" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
82점을 찾았습니다: 82
100점은 없습니다
```

- 결과 반복자는 쓰기 전에 반드시 `end()`와 비교합니다. `end()`는 원소가 없는 자리이므로 `*it2`로 읽으면 안 됩니다.
- `auto`를 쓰지 않으면 `vector<int>::iterator it`라고 적어야 합니다.

**반복자를 인덱스로 바꾸기**

`vector`의 반복자끼리 빼면 두 위치 사이의 원소 개수가 나옵니다. 그래서 `it - scores.begin()`은 찾은 원소의 인덱스입니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> party = {"Arin", "Bora", "Coco", "Duri"};

    auto it = find(party.begin(), party.end(), "Coco");
    if (it != party.end())
    {
        cout << "Coco의 인덱스: " << it - party.begin() << endl;
    }
    else
    {
        cout << "Coco가 없습니다" << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Coco의 인덱스: 2
```

```text
인덱스      0        1        2        3
         ┌────────┬────────┬────────┬────────┐
party    │ "Arin" │ "Bora" │ "Coco" │ "Duri" │
         └────────┴────────┴────────┴────────┘
            ▲                 ▲
            party.begin()     it
            └─── 2칸 ─────────┘      it - party.begin() = 2
```

찾은 반복자로 원소를 바꿀 수도 있습니다. `*it = "Cora";`라고 쓰면 `party[2]`가 바뀝니다.

**`count`**

`count`는 값이 같은 원소의 개수를 돌려줍니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> drops = {"Potion", "Sword", "Potion", "Elixir", "Potion"};

    cout << "Potion: " << count(drops.begin(), drops.end(), "Potion") << "개" << endl;
    cout << "Shield: " << count(drops.begin(), drops.end(), "Shield") << "개" << endl;
    return 0;
}
```

**실행 결과**

```text
Potion: 3개
Shield: 0개
```

**개수와 인덱스를 `int`에 담을 때**

`count`의 결과와 반복자의 뺄셈 결과는 `int`가 아니라 8바이트 정수입니다. `int` 변수에 그대로 담으면 경고가 나옵니다.

```cpp
int potions = count(drops.begin(), drops.end(), "Potion");
```

```text
warning C4244: '초기화 중': '__int64'에서 'int'(으)로 변환하면서 데이터가 손실될 수 있습니다.
```

Chapter 03에서 본 C4244입니다. 큰 타입을 작은 타입에 넣었다는 뜻입니다. 개수가 `int` 범위를 넘지 않는다는 것을 알고 있으므로 `static_cast<int>`로 의도를 밝히거나, `auto`로 받아 타입을 그대로 둡니다.

```cpp
int potions = static_cast<int>(count(drops.begin(), drops.end(), "Potion"));
auto shields = count(drops.begin(), drops.end(), "Shield");
```

**`map`과 `set`에는 멤버 함수 `find`를 씁니다**

알고리즘 `find`는 첫 원소부터 하나씩 비교합니다. `map`, `set`, `unordered_map`은 키로 빨리 찾도록 만들어진 컨테이너이므로 Chapter 18에서 쓴 멤버 함수 `prices.find("Potion")`을 그대로 씁니다. 알고리즘 `find`는 `vector`, `deque`, `list`, 배열처럼 원소를 순서대로 담는 컨테이너에 씁니다.

| | 알고리즘 `find` | 멤버 함수 `find` |
|---|---|---|
| 쓰는 모양 | `find(v.begin(), v.end(), 값)` | `m.find(키)` |
| 대상 | `vector`, `deque`, `list`, 배열 | `map`, `set`, `unordered_map`, `unordered_set` |
| 찾는 방법 | 앞에서부터 하나씩 비교 | 컨테이너의 내부 구조를 이용 |
| 못 찾으면 | 범위의 끝 반복자 | `m.end()` |

### 19-4 조건을 함수로 넘기기

`count`는 값이 정확히 같은 원소만 셉니다. "80점 이상"처럼 조건으로 세려면 `count_if`를 씁니다. `count_if`는 세 번째 인자로 값 대신 함수를 받습니다. 원소마다 그 함수를 호출해서 `true`가 나온 원소만 셉니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

bool IsHighScore(int s)
{
    return s >= 80;
}

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    cout << "80점 이상: " << count_if(scores.begin(), scores.end(), IsHighScore) << "명" << endl;
    return 0;
}
```

**실행 결과**

```text
80점 이상: 3명
```

- `IsHighScore` 뒤에 `()`가 없습니다. 함수를 호출한 결과가 아니라 함수 자체를 넘기는 것입니다. C의 `qsort`에 비교 함수를 넘기던 콜백과 같습니다.
- `count_if`는 안에서 `IsHighScore(70)`, `IsHighScore(95)`, ... 를 차례로 호출하고 `true`가 나온 횟수를 셉니다. 95, 82, 88에서 `true`이므로 3입니다.

```text
count_if(scores.begin(), scores.end(), IsHighScore)

  원소    IsHighScore(원소)    개수
   70        false             0
   95        true              1
   82        true              2
   60        false             2
   88        true              3
```

이름 끝에 `_if`가 붙은 알고리즘은 값 대신 조건 함수를 받습니다. `find_if`는 조건에 맞는 첫 원소를 찾습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

bool IsFail(int s)
{
    return s < 70;
}

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    auto it = find_if(scores.begin(), scores.end(), IsFail);
    if (it != scores.end())
    {
        cout << "70점 미만인 첫 점수: " << *it << endl;
    }
    return 0;
}
```

**실행 결과**

```text
70점 미만인 첫 점수: 60
```

**함수로 넘길 때의 두 가지 불편**

첫째, 조건이 쓰이는 곳과 조건의 내용이 떨어져 있습니다. `count_if(..., IsHighScore)`를 읽다가 기준이 몇 점인지 알려면 파일 위쪽의 함수 정의를 찾아가야 합니다. 한 번만 쓰는 조건마다 이름을 지어 함수를 만드는 것도 번거롭습니다.

둘째, 실행 중에 정해지는 값을 조건에 쓸 수 없습니다. 기준 점수를 입력받는다고 해 봅니다. `count_if`는 조건 함수를 원소 하나만 넘겨 호출하므로, `IsHighScore`의 매개변수를 늘려 기준 점수를 받게 할 수 없습니다. 함수 밖의 값을 함수 안에서 쓰려면 전역 변수밖에 방법이 없습니다. 기준 점수로 85를 입력한 실행입니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int g_threshold = 0;

bool IsOverThreshold(int s)
{
    return s >= g_threshold;
}

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    cout << "기준 점수: ";
    cin >> g_threshold;

    cout << g_threshold << "점 이상: "
         << count_if(scores.begin(), scores.end(), IsOverThreshold) << "명" << endl;
    return 0;
}
```

**실행 결과**

```text
기준 점수: 85
85점 이상: 2명
```

동작은 하지만 조건 하나 때문에 전역 변수가 생겼습니다. 전역 변수는 프로그램 어디에서나 바뀔 수 있어서, 조건이 늘어날수록 어느 함수가 어느 전역 변수를 읽는지 따라가기 어려워집니다.

두 가지 불편을 모두 없애는 문법이 람다입니다. 조건을 쓰는 자리에 바로 적고, 그 자리의 지역 변수도 가져다 쓸 수 있습니다.

### 19-5 람다

**람다**는 이름 없이 그 자리에서 만드는 함수입니다. 19-4의 `IsHighScore`를 람다로 바꾸면, 조건이 `count_if`를 호출하는 줄 안으로 들어옵니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    cout << "80점 이상: "
         << count_if(scores.begin(), scores.end(), [](int s) { return s >= 80; })
         << "명" << endl;
    return 0;
}
```

**실행 결과**

```text
80점 이상: 3명
```

`IsHighScore` 함수가 사라졌고, 기준이 80점이라는 것이 호출하는 줄에 그대로 보입니다. 람다는 세 부분으로 이루어집니다.

```text
[]         (int s)         { return s >= 80; }
 │            │                    │
 │            │                    └─ 본문: 함수의 몸통과 같음
 │            └────────────────────── 매개변수: 함수의 매개변수 목록과 같음
 └─────────────────────────────────── 캡처: 람다의 시작 표시. 바깥 변수를 가져오는 자리
```

| 부분 | 일반 함수 `bool IsHighScore(int s) { return s >= 80; }` | 람다 `[](int s) { return s >= 80; }` |
|---|---|---|
| 이름 | `IsHighScore` | 없음 |
| 매개변수 | `(int s)` | `(int s)` |
| 본문 | `{ return s >= 80; }` | `{ return s >= 80; }` |
| 반환 타입 | `bool`이라고 적음 | 적지 않음. `return` 문에서 정해짐 |
| 캡처 | 없음 | `[]` |

- 컴파일러는 `[`를 보고 람다가 시작된다는 것을 압니다. **캡처**는 람다 바깥의 지역 변수를 람다 안으로 가져오는 자리입니다. 가져올 변수가 없으면 `[]`로 비워 둡니다. 캡처에 변수를 적는 방법은 19-10에서 다룹니다.
- 반환 타입은 적지 않습니다. 컴파일러가 `return s >= 80;`을 보고 `bool`이라고 정합니다. `return`이 없는 람다는 `void` 함수와 같습니다.
- 람다 전체가 인자 하나입니다. 그래서 람다의 `}` 뒤에 `count_if`의 `)`가 옵니다.

**본문이 여러 줄인 람다**

본문에는 일반 함수처럼 문장을 여러 개 쓸 수 있습니다. 길어지면 중괄호를 줄을 바꿔 씁니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    auto it = find_if(scores.begin(), scores.end(), [](int s)
    {
        bool isEven = (s % 2 == 0);
        bool isHigh = (s >= 80);
        return isEven && isHigh;
    });

    if (it != scores.end())
    {
        cout << "80점 이상인 첫 짝수 점수: " << *it << endl;
    }
    return 0;
}
```

**실행 결과**

```text
80점 이상인 첫 짝수 점수: 82
```

- 람다의 본문 안에서 만든 `isEven`, `isHigh`는 람다의 지역 변수입니다. 람다가 호출될 때마다 새로 만들어집니다.
- 마지막 줄의 `});`는 람다 본문의 `}`, `find_if` 호출의 `)`, 문장의 `;`가 이어진 것입니다.

**반환 타입을 직접 적기**

반환 타입을 직접 정하고 싶으면 매개변수 뒤에 `-> 타입`을 적습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto ratio = [](int hp, int maxHp) -> double { return static_cast<double>(hp) / maxHp; };

    cout << ratio(30, 120) << endl;
    return 0;
}
```

**실행 결과**

```text
0.25
```

`return` 문이 여러 개인데 타입이 서로 다르면 컴파일러가 반환 타입을 정하지 못합니다. 그럴 때 `-> 타입`으로 정해 줍니다. 대부분의 람다는 적지 않아도 됩니다.

### 19-6 람다를 변수에 담기

람다는 값이므로 변수에 담을 수 있습니다. 담은 뒤에는 변수 이름 뒤에 `()`를 붙여 함수처럼 호출합니다.

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

int main()
{
    auto isAlive = [](const Monster& m) { return m.hp > 0; };

    Monster slime = {"Slime", 30};
    Monster goblin = {"Goblin", 0};

    cout << boolalpha;
    cout << slime.name << " 생존: " << isAlive(slime) << endl;
    cout << goblin.name << " 생존: " << isAlive(goblin) << endl;
    return 0;
}
```

**실행 결과**

```text
Slime 생존: true
Goblin 생존: false
```

- `auto isAlive = [](...) { ... };`는 변수 선언이므로 끝에 `;`가 있습니다.
- `isAlive(slime)`은 람다의 본문을 `m`이 `slime`인 상태로 실행합니다.
- 람다의 매개변수도 일반 함수와 같은 규칙을 따릅니다. 구조체는 복사하지 않도록 `const Monster&`로 받았습니다.

**타입은 `auto`로 받습니다**

컴파일러는 람다를 만날 때마다 이름 없는 타입을 하나씩 새로 만듭니다. 이 타입의 이름은 코드에 적을 수 없으므로 변수의 타입은 `auto`로 둡니다. 본문이 똑같은 람다 두 개도 타입은 서로 다릅니다.

**담아 둔 람다를 여러 번 쓰기**

같은 조건을 여러 알고리즘에 쓸 때는 변수에 담아 두고 이름으로 넘깁니다.

```cpp
#include <algorithm>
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
    vector<Monster> monsters = { {"Slime", 0}, {"Goblin", 45}, {"Orc", 80}, {"Bat", 0} };

    auto isAlive = [](const Monster& m) { return m.hp > 0; };

    cout << "살아 있는 몬스터: " << count_if(monsters.begin(), monsters.end(), isAlive) << "마리" << endl;

    auto it = find_if(monsters.begin(), monsters.end(), isAlive);
    if (it != monsters.end())
    {
        cout << "첫 번째 생존 몬스터: " << it->name << endl;
    }
    return 0;
}
```

**실행 결과**

```text
살아 있는 몬스터: 2마리
첫 번째 생존 몬스터: Goblin
```

- 알고리즘에 넘길 때는 `isAlive`라고 이름만 씁니다. `isAlive()`라고 쓰면 그 자리에서 호출하는 것입니다.
- `it`은 `Monster`를 가리키는 반복자이므로 멤버는 `it->name`으로 읽습니다.

**매개변수가 없는 람다**

매개변수가 없으면 `()`를 비워 둡니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    auto printLine = []() { cout << "--------------------" << endl; };

    printLine();
    cout << "Arin HP 120/120" << endl;
    printLine();
    return 0;
}
```

**실행 결과**

```text
--------------------
Arin HP 120/120
--------------------
```

`main` 안에서만 쓰는 작은 도우미를 `main` 안에 둘 수 있습니다. 여러 함수에서 함께 쓰는 기능은 지금까지처럼 일반 함수로 만듭니다.

| | 일반 함수 | 람다 |
|---|---|---|
| 만드는 곳 | 함수 바깥 | 함수 안, 쓰는 자리 |
| 이름 | 반드시 있음 | 없음. 변수에 담으면 그 변수 이름으로 부름 |
| 바깥 지역 변수 | 쓸 수 없음 | 캡처하면 쓸 수 있음 |
| 알맞은 경우 | 여러 곳에서 부르는 기능 | 한 곳에서 쓰는 짧은 조건이나 기준 |

### 19-7 정렬 기준 바꾸기

`sort`에 세 번째 인자로 함수를 넘기면 `<` 대신 그 함수로 순서를 정합니다. 이 함수는 원소 두 개 `a`, `b`를 받아 "`a`가 `b`보다 앞에 와야 하는가"를 `bool`로 답합니다.

큰 수가 앞에 오게 하려면 `a > b`일 때 `true`를 돌려줍니다. 큰 것부터 작은 순서를 내림차순이라고 합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    sort(scores.begin(), scores.end(), [](int a, int b) { return a > b; });

    for (int s : scores)
    {
        cout << s << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
95 88 82 70 60 
```

- `sort`는 정렬하는 동안 원소를 두 개씩 골라 람다를 호출합니다. 람다가 `true`를 돌려주면 `a`를 `b`보다 앞에 둡니다.
- `a > b`를 `a < b`로 바꾸면 기준을 주지 않은 `sort`와 같은 오름차순이 됩니다.

**값이 아닌 다른 것을 기준으로**

비교 함수 안에서는 무엇이든 비교할 수 있습니다. 문자열을 사전 순서가 아니라 길이로 정렬합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> weapons = {"sword", "axe", "longbow", "club"};

    sort(weapons.begin(), weapons.end(), [](const string& a, const string& b)
    {
        return a.size() < b.size();
    });

    for (const string& w : weapons)
    {
        cout << w << endl;
    }
    return 0;
}
```

**실행 결과**

```text
axe
club
sword
longbow
```

**구조체를 두 가지 기준으로 정렬하기**

플레이어를 레벨이 높은 순서로 정렬하고, 레벨이 같으면 이름의 사전 순서로 정렬합니다. 첫 번째 기준이 다를 때는 첫 번째 기준으로 답하고, 같을 때만 두 번째 기준으로 답합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int level;
};

int main()
{
    vector<Player> players = {
        {"Coco", 12}, {"Evan", 15}, {"Arin", 12}, {"Duri", 9}, {"Bora", 15}
    };

    sort(players.begin(), players.end(), [](const Player& a, const Player& b)
    {
        if (a.level != b.level)
        {
            return a.level > b.level;
        }
        return a.name < b.name;
    });

    for (const Player& p : players)
    {
        cout << "Lv." << p.level << " " << p.name << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Lv.15 Bora
Lv.15 Evan
Lv.12 Arin
Lv.12 Coco
Lv.9 Duri
```

- 레벨 15인 `Bora`와 `Evan`이 먼저 나오고, 둘 사이에서는 이름이 앞선 `Bora`가 먼저입니다.
- `Player`에 `operator<`를 만들지 않았습니다. 기준을 `sort`를 호출하는 자리에서 넘겼기 때문입니다. 같은 벡터를 다른 곳에서는 이름순으로, 또 다른 곳에서는 레벨순으로 정렬할 수 있습니다.
- 두 번째 기준을 주지 않으면 레벨이 같은 원소끼리의 순서는 정해져 있지 않습니다. 순서가 중요하면 기준을 끝까지 적습니다.

**비교 함수에 `>=`나 `<=`를 쓰면 안 됩니다**

비교 함수는 "`a`가 `b`보다 앞인가"에 답합니다. 두 값이 같으면 어느 쪽도 앞이 아니므로 `false`를 돌려줘야 합니다.

`return a >= b;`라고 쓰면 값이 같은 두 원소 3과 3에 대해 "첫 번째 3이 앞"이라고 답하고, 순서를 바꿔 물어도 "앞"이라고 답합니다. 서로가 서로의 앞이라는 모순된 답입니다. `sort`는 이런 답을 받으면 올바르게 동작한다는 보장이 없고, 범위 밖의 메모리를 읽을 수도 있습니다. Visual Studio의 Debug 구성은 이 모순을 검사해서 `invalid comparator`라는 메시지와 함께 프로그램을 멈춥니다.

| 비교 함수 | 3과 3을 비교한 답 | 판정 |
|---|---|---|
| `return a > b;` | `false` | 올바름 |
| `return a < b;` | `false` | 올바름 |
| `return a >= b;` | `true` | 잘못됨 |
| `return a <= b;` | `true` | 잘못됨 |

매개변수 타입 자리에 `auto`를 적는 람다도 있습니다. 이 과정에서는 타입을 직접 적습니다.

### 19-8 `find_if`와 `count_if`

`find_if`와 `count_if`에 람다를 넘기면 구조체의 멤버로 조건을 만들 수 있습니다. 쓰러진 첫 몬스터를 찾고, 쓰러진 몬스터가 몇 마리인지 셉니다.

```cpp
#include <algorithm>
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
    vector<Monster> monsters = { {"Slime", 30}, {"Goblin", 0}, {"Orc", 80}, {"Bat", -5} };

    auto it = find_if(monsters.begin(), monsters.end(), [](const Monster& m) { return m.hp <= 0; });

    if (it != monsters.end())
    {
        cout << "쓰러진 첫 몬스터: " << it->name << endl;
        cout << "인덱스: " << it - monsters.begin() << endl;
    }

    cout << "쓰러진 몬스터 수: "
         << count_if(monsters.begin(), monsters.end(), [](const Monster& m) { return m.hp <= 0; })
         << endl;
    return 0;
}
```

**실행 결과**

```text
쓰러진 첫 몬스터: Goblin
인덱스: 1
쓰러진 몬스터 수: 2
```

- 람다의 매개변수 타입은 원소 타입에 맞춥니다. 원소가 `Monster`이므로 `const Monster& m`으로 받습니다.
- `find_if`가 돌려준 반복자로 `it->name`, `it->hp`를 읽습니다. 값만 같은 복사본이 아니라 벡터 안의 그 원소입니다.

**찾은 원소 바꾸기**

반복자는 벡터 안의 원소를 가리키므로, 반복자로 값을 바꾸면 벡터가 바뀝니다. 가격이 100 이상인 첫 아이템을 찾아 반값으로 내립니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

int main()
{
    vector<Item> shop = { {"Potion", 50}, {"Elixir", 200}, {"Sword", 300} };

    auto it = find_if(shop.begin(), shop.end(), [](const Item& item) { return item.price >= 100; });
    if (it != shop.end())
    {
        it->price = it->price / 2;
    }

    for (const Item& item : shop)
    {
        cout << item.name << " " << item.price << endl;
    }

    cout << "100 이상인 아이템: "
         << count_if(shop.begin(), shop.end(), [](const Item& item) { return item.price >= 100; })
         << "개" << endl;
    return 0;
}
```

**실행 결과**

```text
Potion 50
Elixir 100
Sword 300
100 이상인 아이템: 2개
```

`Elixir`가 200에서 100으로 내려갔습니다. 조건이 "100 이상"이므로 내린 뒤에도 `Elixir`는 조건에 맞아, 개수는 `Elixir`와 `Sword` 두 개입니다.

**조건에 맞는 원소를 모두 찾기**

`find_if`는 첫 원소 하나만 찾습니다. 찾은 자리의 다음부터 다시 찾기를 되풀이하면 조건에 맞는 원소를 모두 방문할 수 있습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {12, 48, 7, 55, 30, 61};

    auto isCritical = [](int d) { return d >= 40; };

    auto it = find_if(damages.begin(), damages.end(), isCritical);
    while (it != damages.end())
    {
        cout << "인덱스 " << it - damages.begin() << ": " << *it << " 피해" << endl;
        it = find_if(it + 1, damages.end(), isCritical);
    }
    return 0;
}
```

**실행 결과**

```text
인덱스 1: 48 피해
인덱스 3: 55 피해
인덱스 5: 61 피해
```

`find_if(it + 1, damages.end(), isCritical)`은 방금 찾은 원소의 다음 자리부터 찾습니다. 범위의 시작을 바꿀 수 있어서 가능한 방법입니다.

### 19-9 `any_of`, `all_of`, `none_of`

조건에 맞는 원소가 "있는지 없는지"만 알고 싶을 때가 있습니다. 세 알고리즘은 범위와 조건을 받아 `bool` 하나를 돌려줍니다.

| 알고리즘 | `true`가 되는 경우 |
|---|---|
| `any_of` | 조건에 맞는 원소가 하나라도 있다 |
| `all_of` | 모든 원소가 조건에 맞는다 |
| `none_of` | 조건에 맞는 원소가 하나도 없다 |

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Member
{
    string name;
    int hp;
    bool ready;
};

int main()
{
    vector<Member> party = { {"Arin", 120, true}, {"Bora", 0, true}, {"Coco", 45, false} };

    bool anyDown = any_of(party.begin(), party.end(), [](const Member& m) { return m.hp <= 0; });
    bool allReady = all_of(party.begin(), party.end(), [](const Member& m) { return m.ready; });
    bool wiped = none_of(party.begin(), party.end(), [](const Member& m) { return m.hp > 0; });

    cout << boolalpha;
    cout << "쓰러진 동료가 있는가: " << anyDown << endl;
    cout << "모두 준비 완료인가  : " << allReady << endl;
    cout << "파티가 전멸했는가   : " << wiped << endl;
    return 0;
}
```

**실행 결과**

```text
쓰러진 동료가 있는가: true
모두 준비 완료인가  : false
파티가 전멸했는가   : false
```

- `Bora`의 HP가 0이므로 `any_of`는 `true`입니다.
- `Coco`가 준비되지 않았으므로 `all_of`는 `false`입니다.
- 전멸은 "살아 있는 동료가 하나도 없다"이므로 `none_of`에 `m.hp > 0`을 넘겼습니다. `Arin`과 `Coco`가 살아 있어서 `false`입니다.

같은 판단을 `count_if`로도 할 수 있습니다. `count_if(...) > 0`은 `any_of`와 같습니다. 그러나 `any_of`는 조건에 맞는 원소를 하나 찾는 순간 나머지를 보지 않고 끝내고, 무엇보다 이름이 의도를 그대로 말합니다.

**범위가 비어 있을 때**

원소가 하나도 없으면 결과는 다음과 같습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> empty;

    auto isPositive = [](int x) { return x > 0; };

    cout << boolalpha;
    cout << "any_of : " << any_of(empty.begin(), empty.end(), isPositive) << endl;
    cout << "all_of : " << all_of(empty.begin(), empty.end(), isPositive) << endl;
    cout << "none_of: " << none_of(empty.begin(), empty.end(), isPositive) << endl;
    return 0;
}
```

**실행 결과**

```text
any_of : false
all_of : true
none_of: true
```

`all_of`는 "조건에 어긋나는 원소가 없으면 `true`"이므로 빈 범위에서 `true`입니다. 몬스터가 한 마리도 없는 방에서 "모든 몬스터가 쓰러졌는가"를 물으면 `true`가 나옵니다. 이것이 원하는 답이 아니라면 `empty()`를 먼저 검사합니다.

### 19-10 캡처

람다의 본문에서는 람다의 매개변수와 본문 안에서 만든 변수만 쓸 수 있습니다. 바깥 함수의 지역 변수는 보이지 않습니다. 바깥의 지역 변수를 쓰려면 `[]` 안에 그 변수의 이름을 적습니다. 이것이 캡처입니다.

19-4에서 전역 변수로 해결했던 기준 점수 문제를 캡처로 다시 씁니다. 기준 점수로 85를 입력한 실행입니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    int threshold = 0;
    cout << "기준 점수: ";
    cin >> threshold;

    cout << threshold << "점 이상: "
         << count_if(scores.begin(), scores.end(), [threshold](int s) { return s >= threshold; })
         << "명" << endl;
    return 0;
}
```

**실행 결과**

```text
기준 점수: 85
85점 이상: 2명
```

- `[threshold]`는 "지역 변수 `threshold`를 람다 안에서 쓰겠다"는 뜻입니다.
- `count_if`는 여전히 람다를 원소 하나만 넘겨 호출합니다. 기준 점수는 매개변수가 아니라 캡처로 람다 안에 들어와 있습니다.
- 전역 변수가 필요 없어졌습니다. `[threshold]`를 `[]`로 바꾸면 본문의 `threshold`를 쓸 수 없다는 컴파일 오류가 납니다.

**값 캡처: 만드는 순간의 값을 복사합니다**

`[x]`는 람다를 만드는 순간 `x`의 값을 복사해 람다 안에 넣어 둡니다. 그 뒤에 바깥의 `x`를 바꿔도 람다 안의 복사본은 바뀌지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int bonus = 10;

    auto addBonus = [bonus](int damage) { return damage + bonus; };

    cout << addBonus(20) << endl;

    bonus = 50;
    cout << addBonus(20) << endl;
    return 0;
}
```

**실행 결과**

```text
30
30
```

`bonus`를 50으로 바꾼 뒤에도 결과는 30입니다. 람다는 만들어질 때 복사한 10을 계속 씁니다.

```text
auto addBonus = [bonus](int damage) { ... };   실행 직후

 main의 지역 변수            람다 addBonus
┌──────────┐               ┌──────────────┐
│    10    │  bonus  ──복사──▶│  bonus: 10   │
└──────────┘               └──────────────┘

bonus = 50;   실행 후

┌──────────┐               ┌──────────────┐
│    50    │  bonus         │  bonus: 10   │   ← 그대로
└──────────┘               └──────────────┘
```

**참조 캡처: 바깥 변수 그 자체를 씁니다**

`[&x]`는 복사하지 않고 바깥의 `x`를 참조합니다. 람다 안에서 `x`를 읽으면 그 순간의 바깥 값을 읽고, `x`를 바꾸면 바깥 변수가 바뀝니다.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int bonus = 10;
    int total = 0;

    auto addBonus = [&bonus](int damage) { return damage + bonus; };
    auto addGold = [&total](int gold) { total += gold; };

    cout << addBonus(20) << endl;
    bonus = 50;
    cout << addBonus(20) << endl;

    vector<int> rewards = {30, 45, 25};
    for (int r : rewards)
    {
        addGold(r);
    }
    cout << "모은 골드: " << total << endl;
    return 0;
}
```

**실행 결과**

```text
30
70
모은 골드: 100
```

- `addBonus`는 `bonus`를 참조하므로 `bonus`를 50으로 바꾼 뒤에는 70이 나옵니다.
- `addGold`는 호출될 때마다 바깥의 `total`에 더합니다. 람다가 끝난 뒤 `total`에 합계 100이 남아 있습니다. 결과를 바깥 변수에 모을 때 참조 캡처를 씁니다.

**여러 변수 캡처하기**

쉼표로 나열하고, 변수마다 값인지 참조인지 정합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> levels = {3, 12, 7, 25, 18, 9};
    int lo = 5;
    int hi = 20;
    int checked = 0;

    auto inRange = [lo, hi, &checked](int level)
    {
        checked++;
        return level >= lo && level <= hi;
    };

    cout << "레벨 " << lo << "~" << hi << ": "
         << count_if(levels.begin(), levels.end(), inRange) << "명" << endl;
    cout << "검사한 횟수: " << checked << endl;
    return 0;
}
```

**실행 결과**

```text
레벨 5~20: 4명
검사한 횟수: 6
```

`lo`와 `hi`는 읽기만 하므로 값으로, `checked`는 람다가 바꿔야 하므로 참조로 캡처했습니다. `count_if`가 원소 여섯 개에 대해 람다를 여섯 번 호출했다는 것도 확인됩니다.

**`[=]`와 `[&]`**

이름을 하나씩 적는 대신, 본문에서 쓴 바깥 변수를 모두 한 가지 방식으로 캡처할 수 있습니다.

| 캡처 | 뜻 |
|---|---|
| `[]` | 아무것도 캡처하지 않음 |
| `[x]` | `x`를 값으로 캡처 |
| `[&x]` | `x`를 참조로 캡처 |
| `[x, &y]` | `x`는 값으로, `y`는 참조로 캡처 |
| `[=]` | 본문에서 쓴 바깥 변수를 모두 값으로 캡처 |
| `[&]` | 본문에서 쓴 바깥 변수를 모두 참조로 캡처 |
| `[this]` | 멤버 함수 안에서, 이 객체의 멤버를 쓸 수 있게 함 |

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> prices = {50, 200, 300, 120};
    int gold = 150;
    int affordable = 0;
    int tooExpensive = 0;

    auto canBuy = [=](int price) { return price <= gold; };

    auto classify = [&](int price)
    {
        if (canBuy(price))
        {
            affordable++;
        }
        else
        {
            tooExpensive++;
        }
    };

    for (int p : prices)
    {
        classify(p);
    }

    cout << "살 수 있음: " << affordable << "개" << endl;
    cout << "살 수 없음: " << tooExpensive << "개" << endl;
    return 0;
}
```

**실행 결과**

```text
살 수 있음: 2개
살 수 없음: 2개
```

- `canBuy`의 `[=]`는 본문에서 쓴 `gold`를 값으로 캡처합니다. 쓰지 않은 변수는 캡처하지 않습니다.
- `classify`의 `[&]`는 본문에서 쓴 `canBuy`, `affordable`, `tooExpensive`를 모두 참조로 캡처합니다. 람다를 담은 변수도 지역 변수이므로 캡처해야 다른 람다 안에서 부를 수 있습니다.
- 전역 변수와 `cout`은 캡처하지 않아도 람다 안에서 쓸 수 있습니다. 캡처는 지역 변수에만 필요합니다.

**멤버 함수 안에서: `[this]`**

멤버 함수 안에서 만든 람다가 멤버 변수를 쓰려면 `this`를 캡처합니다. 멤버 변수는 지역 변수가 아니라서 `[m_minLevel]`처럼 이름을 적어 캡처할 수 없습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

class Dungeon
{
public:
    Dungeon(int minLevel)
        : m_minLevel(minLevel)
    {
    }

    int CountAllowed(const vector<int>& levels) const
    {
        return static_cast<int>(count_if(levels.begin(), levels.end(), [this](int level)
        {
            return level >= m_minLevel;
        }));
    }

private:
    int m_minLevel;
};

int main()
{
    vector<int> levels = {3, 12, 7, 25, 18, 9};
    Dungeon cave(10);

    cout << "입장 가능: " << cave.CountAllowed(levels) << "명" << endl;
    return 0;
}
```

**실행 결과**

```text
입장 가능: 3명
```

- `[this]`는 이 객체를 가리키는 포인터 `this`를 캡처합니다. 람다 안에서 `m_minLevel`이라고 쓰면 `this->m_minLevel`을 읽습니다.
- `[this]`를 `[]`로 바꾸면 람다 안에서 `m_minLevel`을 쓸 수 없다는 컴파일 오류가 납니다.

### 19-11 캡처할 때 주의할 점

**참조로 캡처한 변수가 먼저 사라지는 경우**

참조 캡처는 바깥 변수를 복사하지 않고 그 변수를 가리키기만 합니다. 람다가 그 변수보다 오래 살아남으면, 람다 안의 참조는 이미 사라진 변수를 가리키게 됩니다. Chapter 09에서 지역 변수의 참조를 반환했을 때 생긴 댕글링 참조와 같은 문제입니다.

아래 `MakeCounter`는 지역 변수 `count`를 참조로 캡처한 람다를 반환합니다. 반환 타입 `function<int()>`는 람다를 담는 타입이며 19-16에서 다룹니다.

```cpp
#include <functional>
#include <iostream>
using namespace std;

function<int()> MakeCounter()
{
    int count = 0;

    return [&count]() { count++; return count; };
}

int main()
{
    function<int()> next = MakeCounter();

    cout << "카운터 준비" << endl;
    cout << next() << endl;
    cout << next() << endl;
    return 0;
}
```

**실행 결과(한 예)**

```text
카운터 준비
217
217
```

1과 2가 나와야 할 것 같지만 엉뚱한 값이 나옵니다. 값은 실행 환경에 따라 다르고 프로그램이 멈출 수도 있습니다.

```text
MakeCounter 실행 중                    MakeCounter가 끝난 뒤

 MakeCounter의 스택                     스택의 그 자리는 다른 용도로 쓰임
┌──────────┐                          ┌──────────┐
│    0     │  count                   │   ???    │  count는 사라짐
└──────────┘                          └──────────┘
     ▲                                     ▲
     │ 참조                                 │ 참조는 그대로 남음
┌──────────┐                          ┌──────────┐
│  람다    │                          │  next    │  next()가 사라진 자리를 읽고 씀
└──────────┘                          └──────────┘
```

컴파일러는 이 코드에 오류도 경고도 내지 않습니다. 직접 규칙을 지켜야 합니다.

| 람다를 쓰는 방식 | 알맞은 캡처 |
|---|---|
| 만든 함수 안에서 알고리즘에 넘기거나 바로 호출하고 끝남 | 값, 참조 모두 가능 |
| 반환하거나, 멤버나 컨테이너에 저장해 두고 나중에 호출함 | 값 캡처 |

**값으로 캡처한 변수는 본문에서 바꿀 수 없습니다**

위 프로그램을 값 캡처로 고치려고 `[&count]`를 `[count]`로만 바꾸면 컴파일되지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int count = 0;
    auto next = [count]() { count++; return count; };

    cout << next() << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C3491: 'count': 변경 불가능한 람다에서 복사 방식 캡처를 수정할 수 없습니다.
```

값으로 캡처한 복사본은 본문에서 읽기만 할 수 있습니다. 복사본을 바꾸는 람다가 필요하면 매개변수 목록 뒤에 `mutable`을 적습니다.

```cpp
#include <functional>
#include <iostream>
using namespace std;

function<int()> MakeCounter()
{
    int count = 0;

    return [count]() mutable { count++; return count; };
}

int main()
{
    function<int()> next = MakeCounter();

    cout << next() << endl;
    cout << next() << endl;
    cout << next() << endl;
    return 0;
}
```

**실행 결과**

```text
1
2
3
```

- 람다가 `count`의 복사본을 자기 안에 가지고 있으므로 `MakeCounter`가 끝나도 문제가 없습니다.
- `mutable` 람다는 호출될 때마다 자기 안의 복사본을 바꿉니다. 그래서 1, 2, 3으로 늘어납니다. `MakeCounter`의 지역 변수 `count`는 복사해 준 뒤 사라졌고 아무 영향도 받지 않습니다.

**캡처는 이름을 적어서 합니다**

`[&]`와 `[=]`는 짧지만, 람다가 바깥의 무엇을 쓰는지 본문을 다 읽어야 알 수 있습니다. `[threshold]`, `[&total]`처럼 이름을 적으면 캡처만 보고도 람다가 무엇을 읽고 무엇을 바꾸는지 알 수 있고, 참조로 잡은 변수가 눈에 띄어 댕글링을 찾기 쉽습니다. 본문이 두세 줄을 넘는 람다나 저장해 두는 람다는 이름을 적어 캡처합니다.

### 19-12 `for_each`와 `transform`

**`for_each`**

`for_each`는 범위의 원소마다 함수를 한 번씩 호출합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

void PrintStatus(const Monster& m)
{
    cout << m.name << " HP " << m.hp << endl;
}

int main()
{
    vector<Monster> monsters = { {"Slime", 30}, {"Goblin", 45}, {"Orc", 80} };

    for_each(monsters.begin(), monsters.end(), [](Monster& m) { m.hp -= 10; });
    for_each(monsters.begin(), monsters.end(), PrintStatus);
    return 0;
}
```

**실행 결과**

```text
Slime HP 20
Goblin HP 35
Orc HP 70
```

- 첫 번째 `for_each`는 람다가 원소를 `Monster&`로 받아 HP를 10씩 깎습니다. 참조로 받았으므로 벡터 안의 원소가 바뀝니다.
- 두 번째 `for_each`는 이미 있는 함수 `PrintStatus`를 이름만 넘겨 원소마다 호출합니다.

같은 일을 범위 기반 for로 쓰면 다음과 같습니다.

```cpp
for (Monster& m : monsters)
{
    m.hp -= 10;
}

for (const Monster& m : monsters)
{
    PrintStatus(m);
}
```

| 상황 | 알맞은 쪽 |
|---|---|
| 원소마다 할 일을 그 자리에서 적는다 | 범위 기반 for |
| 원소마다 이미 있는 함수 하나를 부른다 | `for_each(v.begin(), v.end(), 함수)` |
| 컨테이너의 일부 구간만 처리한다 | `for_each(v.begin() + 1, v.end(), ...)` |
| 중간에 `break`로 끝내야 한다 | 범위 기반 for |

범위 기반 for가 더 읽기 쉬운 경우가 많습니다. `for_each`는 넘길 함수가 이미 있거나 구간을 반복자로 정해야 할 때 씁니다.

**`transform`**

`transform`은 원소마다 함수를 호출하고 그 **반환값**을 다른 범위에 차례로 써넣습니다. 한 벡터에서 다른 벡터를 만들어 낼 때 씁니다. 인자는 입력 범위의 시작과 끝, 결과를 쓸 곳의 시작, 변환 함수 순서입니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int attack;
};

int main()
{
    vector<Player> party = { {"Arin", 15}, {"Bora", 22}, {"Coco", 18} };

    vector<string> names(party.size());
    transform(party.begin(), party.end(), names.begin(), [](const Player& p) { return p.name; });

    vector<int> buffed(party.size());
    transform(party.begin(), party.end(), buffed.begin(), [](const Player& p)
    {
        return p.attack * 110 / 100;
    });

    for (size_t i = 0; i < names.size(); i++)
    {
        cout << names[i] << " 공격력 " << party[i].attack << " -> " << buffed[i] << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Arin 공격력 15 -> 16
Bora 공격력 22 -> 24
Coco 공격력 18 -> 19
```

```text
party    { Arin, 15 }   { Bora, 22 }   { Coco, 18 }
              │              │              │        람다: p.attack * 110 / 100
              ▼              ▼              ▼
buffed       16             24             19
```

- 첫 번째 `transform`은 `Player`에서 이름만 꺼내 `vector<string>`을 만듭니다. 입력과 결과의 원소 타입이 달라도 됩니다.
- 두 번째 `transform`은 공격력을 10% 올린 값을 새 벡터에 담습니다. 정수 나눗셈이라 소수점 아래는 버려집니다. 원래의 `party`는 바뀌지 않습니다.

**결과를 쓸 자리가 미리 있어야 합니다**

`transform`은 결과 벡터의 크기를 늘려 주지 않습니다. 세 번째 인자가 가리키는 자리부터 이미 있는 원소에 덮어씁니다. 그래서 위에서 `vector<string> names(party.size());`로 입력과 같은 개수의 원소를 먼저 만들어 두었습니다. 이미 만든 벡터라면 `names.resize(party.size());`로 크기를 맞춥니다.

빈 벡터의 `begin()`을 넘기면 원소가 없는 자리에 쓰게 되어 프로그램이 멈추거나 메모리가 망가집니다.

```cpp
vector<string> names;                                    // 크기 0
transform(party.begin(), party.end(), names.begin(), ...);   // 잘못: 쓸 자리가 없음
```

`<iterator>` 헤더의 `back_inserter(names)`를 세 번째 인자로 넘기면 덮어쓰는 대신 `push_back`으로 하나씩 덧붙이므로 빈 벡터에도 쓸 수 있습니다.

**제자리에서 바꾸기**

결과를 쓸 곳으로 입력 범위의 시작을 넘기면 원소를 제자리에서 바꿉니다. 문자열의 글자를 모두 대문자로 바꿉니다. `toupper`는 Chapter 07에서 쓴 `<cctype>`의 함수입니다.

```cpp
#include <algorithm>
#include <cctype>
#include <iostream>
#include <string>
using namespace std;

int main()
{
    string name = "arin";

    transform(name.begin(), name.end(), name.begin(), [](char c)
    {
        return static_cast<char>(toupper(c));
    });

    cout << name << endl;
    return 0;
}
```

**실행 결과**

```text
ARIN
```

`string`도 `begin()`과 `end()`가 있어서 알고리즘에 넘길 수 있습니다. 원소는 `char`입니다.

### 19-13 `remove_if`와 `erase`

조건에 맞는 원소를 벡터에서 지우는 일은 Chapter 18에서 반복자 반복문으로 했습니다. 알고리즘으로는 `remove_if`와 벡터의 멤버 함수 `erase`를 묶어서 씁니다. 먼저 `remove_if`만 호출하면 어떻게 되는지 봅니다. 0인 값을 지우려는 프로그램입니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {5, 0, 12, 0, 30, 0};

    auto newEnd = remove_if(v.begin(), v.end(), [](int x) { return x == 0; });

    cout << "크기: " << v.size() << endl;
    for (int x : v)
    {
        cout << x << " ";
    }
    cout << endl;
    cout << "남길 원소의 개수: " << newEnd - v.begin() << endl;
    return 0;
}
```

**실행 결과**

```text
크기: 6
5 12 30 0 30 0 
남길 원소의 개수: 3
```

이름과 달리 `remove_if`는 원소를 지우지 않습니다. 크기는 그대로 6입니다. `remove_if`가 하는 일은 두 가지입니다.

1. 남길 원소를 원래 순서대로 범위의 앞쪽으로 옮깁니다.
2. 남길 원소들이 끝나는 자리를 가리키는 반복자를 돌려줍니다.

```text
remove_if 호출 전
┌─────┬─────┬─────┬─────┬─────┬─────┐
│  5  │  0  │ 12  │  0  │ 30  │  0  │
└─────┴─────┴─────┴─────┴─────┴─────┘

remove_if 호출 후
┌─────┬─────┬─────┬─────┬─────┬─────┐
│  5  │ 12  │ 30  │  0  │ 30  │  0  │
└─────┴─────┴─────┴─────┴─────┴─────┘
 └── 남길 원소 ───┘ ▲└── 찌꺼기 ────┘ ▲
                   newEnd            v.end()
```

알고리즘은 반복자만 받으므로 컨테이너의 크기를 바꿀 수 없습니다. 그래서 앞으로 당겨 놓기만 합니다. `newEnd`부터 끝까지는 당기고 남은 찌꺼기이며, 어떤 값이 들어 있을지는 정해져 있지 않습니다.

찌꺼기 구간 `newEnd`부터 `v.end()`까지를 `erase`로 잘라내면 삭제가 끝납니다. `erase`에 반복자 두 개를 넘기면 그 구간을 모두 지웁니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> v = {5, 0, 12, 0, 30, 0};

    v.erase(remove_if(v.begin(), v.end(), [](int x) { return x == 0; }), v.end());

    cout << "크기: " << v.size() << endl;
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
크기: 3
5 12 30 
```

두 호출을 한 줄에 묶은 모양을 통째로 익혀 둡니다.

```text
v.erase( remove_if(v.begin(), v.end(), 조건), v.end() );
         └──────────────┬───────────────┘    └──┬──┘
            남길 원소가 끝나는 자리             원래의 끝
```

`erase`의 두 번째 인자 `v.end()`를 빠뜨리면 `erase(반복자)`가 되어 원소 하나만 지워집니다. 컴파일 오류가 나지 않으므로 주의합니다.

특정 값과 같은 원소를 지울 때는 조건 함수 대신 값을 받는 `remove`를 씁니다.

```cpp
v.erase(remove(v.begin(), v.end(), 0), v.end());
```

**쓰러진 몬스터 지우기**

Chapter 18에서는 지울 때 `it = v.erase(it);`, 지우지 않을 때 `++it;`으로 나누는 반복문을 썼습니다.

```cpp
for (auto it = monsters.begin(); it != monsters.end(); )
{
    if (it->hp <= 0)
    {
        it = monsters.erase(it);
    }
    else
    {
        ++it;
    }
}
```

같은 일을 `remove_if`와 `erase`로 씁니다.

```cpp
#include <algorithm>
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
    vector<Monster> monsters = { {"Slime", 0}, {"Goblin", 45}, {"Orc", 0}, {"Dragon", 300} };

    monsters.erase(
        remove_if(monsters.begin(), monsters.end(), [](const Monster& m) { return m.hp <= 0; }),
        monsters.end());

    cout << "남은 몬스터: " << monsters.size() << "마리" << endl;
    for (const Monster& m : monsters)
    {
        cout << m.name << " HP " << m.hp << endl;
    }
    return 0;
}
```

**실행 결과**

```text
남은 몬스터: 2마리
Goblin HP 45
Dragon HP 300
```

반복자를 직접 움직이지 않으므로 `++it`을 빠뜨리거나 지운 뒤의 반복자를 쓰는 실수가 생기지 않습니다. 원소를 하나 지울 때마다 뒤의 원소를 모두 당기는 반복문과 달리, 원소를 한 번씩만 옮기므로 원소가 많을 때 더 빠릅니다.

**`vector<unique_ptr<Monster>>`에서 지우기**

`unique_ptr`은 복사할 수 없지만 `remove_if`는 원소를 복사하지 않고 옮기므로 그대로 쓸 수 있습니다. 람다는 원소인 `unique_ptr<Monster>`를 `const` 참조로 받습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Monster
{
public:
    Monster(const string& name, int hp)
        : m_name(name), m_hp(hp)
    {
    }

    ~Monster()
    {
        cout << m_name << " 소멸" << endl;
    }

    bool IsAlive() const
    {
        return m_hp > 0;
    }

private:
    string m_name;
    int m_hp;
};

int main()
{
    vector<unique_ptr<Monster>> monsters;
    monsters.push_back(make_unique<Monster>("Slime", 0));
    monsters.push_back(make_unique<Monster>("Goblin", 45));
    monsters.push_back(make_unique<Monster>("Orc", 0));

    monsters.erase(
        remove_if(monsters.begin(), monsters.end(),
            [](const unique_ptr<Monster>& m) { return !m->IsAlive(); }),
        monsters.end());

    cout << "남은 몬스터: " << monsters.size() << "마리" << endl;
    return 0;
}
```

**실행 결과**

```text
Slime 소멸
Orc 소멸
남은 몬스터: 1마리
Goblin 소멸
```

- `erase`가 원소를 지울 때 `unique_ptr`이 사라지면서 가리키던 `Monster`도 함께 소멸합니다. `delete`를 직접 쓸 곳이 없습니다.
- 마지막 `Goblin 소멸`은 `main`이 끝나면서 벡터가 사라질 때 출력된 것입니다.

### 19-14 `min_element`, `max_element`, `accumulate`

**`min_element`와 `max_element`**

두 알고리즘은 범위에서 가장 작은 원소와 가장 큰 원소를 가리키는 반복자를 돌려줍니다. 값은 `*`로 읽고, 위치는 `begin()`을 빼서 구합니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> damages = {12, 48, 7, 55, 30};

    auto minIt = min_element(damages.begin(), damages.end());
    auto maxIt = max_element(damages.begin(), damages.end());

    cout << "최소 피해: " << *minIt << ", 인덱스 " << minIt - damages.begin() << endl;
    cout << "최대 피해: " << *maxIt << ", 인덱스 " << maxIt - damages.begin() << endl;
    return 0;
}
```

**실행 결과**

```text
최소 피해: 7, 인덱스 2
최대 피해: 55, 인덱스 3
```

Chapter 03에서 쓴 `min(a, b)`, `max(a, b)`는 값 두 개를 비교해 값을 돌려줍니다. `min_element`, `max_element`는 범위 전체에서 찾아 반복자를 돌려줍니다.

범위가 비어 있으면 두 알고리즘은 범위의 끝을 돌려줍니다. 빈 벡터일 수 있다면 `*`로 읽기 전에 `empty()`를 검사하거나 결과를 `end()`와 비교합니다.

**비교 기준 넘기기**

구조체에서 "무엇이 작은가"는 `sort`와 같은 모양의 비교 함수로 알려 줍니다. HP가 가장 적은 몬스터와 가장 많은 몬스터를 찾습니다.

```cpp
#include <algorithm>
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
    vector<Monster> monsters = { {"Goblin", 45}, {"Slime", 30}, {"Dragon", 300}, {"Orc", 80} };

    auto byHp = [](const Monster& a, const Monster& b) { return a.hp < b.hp; };

    auto weakest = min_element(monsters.begin(), monsters.end(), byHp);
    auto strongest = max_element(monsters.begin(), monsters.end(), byHp);

    cout << "가장 약한 몬스터: " << weakest->name << " HP " << weakest->hp << endl;
    cout << "가장 강한 몬스터: " << strongest->name << " HP " << strongest->hp << endl;
    return 0;
}
```

**실행 결과**

```text
가장 약한 몬스터: Slime HP 30
가장 강한 몬스터: Dragon HP 300
```

`max_element`에도 "`a`가 `b`보다 작은가"를 답하는 같은 비교 함수를 넘깁니다. 비교 함수를 뒤집지 않습니다.

**`accumulate`**

`accumulate`는 범위의 원소를 모두 더합니다. `<algorithm>`이 아니라 `<numeric>` 헤더에 있습니다. 세 번째 인자는 합계의 시작값입니다.

```cpp
#include <iostream>
#include <numeric>
#include <vector>
using namespace std;

int main()
{
    vector<int> rewards = {120, 80, 250, 50};

    int total = accumulate(rewards.begin(), rewards.end(), 0);
    int withSavings = accumulate(rewards.begin(), rewards.end(), 1000);

    cout << "이번에 얻은 골드: " << total << endl;
    cout << "가진 골드 1000에 더하면: " << withSavings << endl;
    return 0;
}
```

**실행 결과**

```text
이번에 얻은 골드: 500
가진 골드 1000에 더하면: 1500
```

`accumulate(시작, 끝, 0)`은 `int sum = 0;`으로 시작해 원소를 하나씩 더하는 반복문과 같습니다.

**시작값의 타입이 결과의 타입입니다**

`accumulate`는 시작값과 같은 타입의 변수에 합계를 모읍니다. `double` 원소를 더하면서 시작값을 `0`으로 주면 합계가 `int`에 모입니다.

```cpp
#include <iostream>
#include <numeric>
#include <vector>
using namespace std;

int main()
{
    vector<double> rates = {1.5, 2.5, 3.7};

    cout << "시작값 0  : " << accumulate(rates.begin(), rates.end(), 0) << endl;
    cout << "시작값 0.0: " << accumulate(rates.begin(), rates.end(), 0.0) << endl;
    return 0;
}
```

**실행 결과**

```text
시작값 0  : 6
시작값 0.0: 7.7
```

- 시작값이 `0`이면 `0 + 1.5`의 결과 1.5가 `int`에 담기면서 1이 되고, `1 + 2.5`는 3, `3 + 3.7`은 6이 됩니다. 더할 때마다 소수점 아래가 버려집니다.
- 시작값이 `0.0`이면 합계가 `double`이라 7.7이 나옵니다.
- 이 프로그램을 빌드하면 시작값 `0` 쪽에서 경고 `warning C4244: '=': 'double'에서 '_Ty'(으)로 변환하면서 데이터가 손실될 수 있습니다.`가 나옵니다. 위치가 `numeric` 헤더로 표시되므로, 함께 나오는 설명 줄에서 자기 소스 파일의 줄 번호를 찾습니다.

**구조체의 멤버 더하기**

네 번째 인자로 "지금까지의 합계와 원소 하나를 받아 새 합계를 돌려주는 함수"를 넘기면 구조체에서도 쓸 수 있습니다.

```cpp
#include <iostream>
#include <numeric>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int gold;
};

int main()
{
    vector<Monster> defeated = { {"Slime", 10}, {"Goblin", 25}, {"Orc", 60} };

    int totalGold = accumulate(defeated.begin(), defeated.end(), 0,
        [](int sum, const Monster& m) { return sum + m.gold; });

    cout << "전리품 골드: " << totalGold << endl;
    return 0;
}
```

**실행 결과**

```text
전리품 골드: 95
```

```text
sum = 0                      시작값
sum = 람다(0,  Slime)  = 10
sum = 람다(10, Goblin) = 35
sum = 람다(35, Orc)    = 95
```

람다의 첫 번째 매개변수는 합계, 두 번째 매개변수는 원소입니다. 순서를 바꾸면 컴파일되지 않습니다.

### 19-15 `reverse`와 `unique`

**`reverse`**

`reverse`는 범위의 순서를 거꾸로 뒤집습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<int> order = {1, 2, 3, 4, 5};
    string word = "Potion";

    reverse(order.begin(), order.end());
    reverse(word.begin(), word.end());

    for (int x : order)
    {
        cout << x << " ";
    }
    cout << endl;
    cout << word << endl;
    return 0;
}
```

**실행 결과**

```text
5 4 3 2 1 
noitoP
```

오름차순으로 정렬한 뒤 `reverse`를 호출하면 내림차순이 됩니다.

**`unique`**

`unique`는 **바로 옆에 붙어 있는** 같은 값을 하나만 남깁니다. `remove_if`와 마찬가지로 원소를 지우지 않고 남길 원소를 앞으로 당긴 뒤 새 끝을 돌려주므로 `erase`와 묶어 씁니다.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

void Print(const vector<int>& v)
{
    for (int x : v)
    {
        cout << x << " ";
    }
    cout << endl;
}

int main()
{
    vector<int> rooms = {3, 3, 1, 3, 2, 2, 1};

    vector<int> a = rooms;
    a.erase(unique(a.begin(), a.end()), a.end());
    Print(a);

    vector<int> b = rooms;
    sort(b.begin(), b.end());
    b.erase(unique(b.begin(), b.end()), b.end());
    Print(b);
    return 0;
}
```

**실행 결과**

```text
3 1 3 2 1 
1 2 3 
```

- 정렬하지 않은 `a`에서는 맨 앞의 `3 3`과 가운데의 `2 2`만 하나로 줄었습니다. 떨어져 있는 3과 1은 그대로 남았습니다.
- 먼저 정렬한 `b`는 같은 값이 모두 붙어 있으므로 중복이 완전히 사라집니다.

중복을 모두 없애려면 `sort`, `unique`, `erase`를 이 순서로 씁니다.

```text
원래       3 3 1 3 2 2 1
sort       1 1 2 2 3 3 3      같은 값이 붙음
unique     1 2 3 ? ? ? ?      앞으로 당기고 새 끝을 돌려줌
erase      1 2 3              찌꺼기를 잘라냄
```

Chapter 18의 `set`도 중복을 없애고 정렬된 순서를 줍니다.

| | `sort` + `unique` + `erase` | `set` |
|---|---|---|
| 담는 곳 | 원래의 `vector` 그대로 | 새 `set` 컨테이너 |
| 중복 제거 시점 | 호출할 때 한 번 | 넣을 때마다 |
| 인덱스 접근 | 가능 | 불가능 |
| 알맞은 경우 | 다 모은 뒤 한 번 정리 | 넣으면서 계속 중복을 막아야 할 때 |

### 19-16 `std::function`

람다를 변수에 담을 때는 `auto`를 썼습니다. 그런데 `auto`는 초기화하면서 타입이 정해지는 지역 변수에만 쓸 수 있습니다. 구조체의 멤버, 함수의 매개변수, `vector`의 원소 타입 자리에는 타입 이름을 적어야 하는데, 람다의 타입은 이름이 없습니다.

`<functional>` 헤더의 **`std::function`**은 호출할 수 있는 것을 담는 타입입니다. 꺾쇠 안에 "반환 타입(매개변수 타입들)"을 적으면, 그 모양으로 호출할 수 있는 일반 함수와 람다를 모두 담을 수 있습니다.

```text
function< int (int, int) >  op;
           │      │
           │      └─ 매개변수 타입: int 두 개
           └──────── 반환 타입: int
```

```cpp
#include <functional>
#include <iostream>
using namespace std;

int Add(int a, int b)
{
    return a + b;
}

int main()
{
    function<int(int, int)> op = Add;
    cout << op(3, 4) << endl;

    op = [](int a, int b) { return a * b; };
    cout << op(3, 4) << endl;

    int bonus = 100;
    op = [bonus](int a, int b) { return a + b + bonus; };
    cout << op(3, 4) << endl;
    return 0;
}
```

**실행 결과**

```text
7
12
107
```

- 변수 `op` 하나에 일반 함수, 람다, 캡처가 있는 람다를 차례로 담았습니다. 셋은 타입이 모두 다르지만 "`int` 두 개를 받아 `int`를 돌려준다"는 모양이 같아서 `function<int(int, int)>`에 들어갑니다.
- 호출은 `op(3, 4)`로 똑같이 합니다. 지금 무엇이 담겨 있는지에 따라 7, 12, 107이 나옵니다.

**함수 포인터는 캡처가 있는 람다를 담지 못합니다**

Chapter 09에서 만든 함수 포인터 타입 별칭으로도 함수를 담을 수 있었습니다. 캡처가 없는 람다는 함수 포인터에 담기지만, 캡처가 있는 람다는 담기지 않습니다.

```cpp
#include <iostream>
using namespace std;

using Condition = bool (*)(int);

int main()
{
    int threshold = 80;

    Condition a = [](int s) { return s >= 80; };
    Condition b = [threshold](int s) { return s >= threshold; };

    cout << a(90) << b(90) << endl;
    return 0;
}
```

**컴파일 오류**

```text
error C2440: '초기화 중': 'main::<lambda_c08fe31458505140109a5a44503a348e>'에서 'Condition'(으)로 변환할 수 없습니다.
```

오류는 `Condition b` 줄에서 납니다. `main::<lambda_...>`는 컴파일러가 그 람다에 붙인 타입 이름이고, 뒤의 문자열은 빌드마다 다를 수 있습니다.

함수 포인터는 함수의 주소 하나만 담는 8바이트 변수입니다. 캡처가 있는 람다는 코드와 함께 캡처한 값도 가지고 다녀야 하므로 주소 하나에 담을 수 없습니다. `function<bool(int)>`는 캡처한 값까지 함께 보관합니다.

| 담을 것 | 함수 포인터 `bool (*)(int)` | `function<bool(int)>` |
|---|---|---|
| 일반 함수 | 가능 | 가능 |
| 캡처가 없는 람다 | 가능 | 가능 |
| 캡처가 있는 람다 | 불가능 | 가능 |

**구조체의 멤버로: 효과가 데이터인 아이템**

아이템마다 사용 효과가 다릅니다. 효과를 `function<void(Player&)>` 멤버에 담아 두면, 아이템 종류마다 클래스를 만들거나 `switch`로 나누지 않고 아이템 목록만으로 효과를 표현할 수 있습니다.

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int hp;
    int maxHp;
    int attack;
};

struct Item
{
    string name;
    function<void(Player&)> use;
};

int main()
{
    Player arin = {"Arin", 40, 120, 15};

    vector<Item> bag = {
        {"Potion", [](Player& p) { p.hp = min(p.hp + 30, p.maxHp); }},
        {"Sword", [](Player& p) { p.attack += 10; }},
        {"Elixir", [](Player& p) { p.hp = p.maxHp; }}
    };

    for (const Item& item : bag)
    {
        item.use(arin);
        cout << item.name << " 사용 -> " << arin.name << " HP " << arin.hp << "/" << arin.maxHp
             << ", 공격력 " << arin.attack << endl;
    }
    return 0;
}
```

**실행 결과**

```text
Potion 사용 -> Arin HP 70/120, 공격력 15
Sword 사용 -> Arin HP 70/120, 공격력 25
Elixir 사용 -> Arin HP 120/120, 공격력 25
```

- `Item`의 `use` 멤버에는 "`Player&`를 받고 아무것도 돌려주지 않는" 람다가 담깁니다.
- `item.use(arin)`은 그 아이템에 담긴 람다를 호출합니다. 반복문은 아이템이 무엇인지 모르고도 효과를 실행합니다.
- 새 아이템을 추가하려면 목록에 한 줄만 더하면 됩니다.

**매개변수로: 할 일을 받는 함수**

함수의 매개변수 타입으로 쓰면 "무엇을 할지"를 호출하는 쪽에서 정할 수 있습니다. 복사를 피하도록 `const` 참조로 받습니다.

```cpp
#include <functional>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Monster
{
    string name;
    int hp;
};

void ForEachAlive(vector<Monster>& monsters, const function<void(Monster&)>& action)
{
    for (Monster& m : monsters)
    {
        if (m.hp > 0)
        {
            action(m);
        }
    }
}

int main()
{
    vector<Monster> monsters = { {"Slime", 30}, {"Goblin", 0}, {"Orc", 80} };
    int fireDamage = 25;

    ForEachAlive(monsters, [fireDamage](Monster& m) { m.hp -= fireDamage; });
    ForEachAlive(monsters, [](Monster& m) { cout << m.name << " HP " << m.hp << endl; });
    return 0;
}
```

**실행 결과**

```text
Slime HP 5
Orc HP 55
```

"살아 있는 몬스터만 고른다"는 반복문은 `ForEachAlive`에 한 번만 쓰고, 고른 몬스터에게 할 일은 호출할 때마다 다르게 넘겼습니다. `Goblin`은 HP가 0이라 두 번 모두 건너뛰었습니다.

**클래스의 멤버와 콜백 목록으로**

버튼은 눌렸을 때 할 일을 스스로 알지 못합니다. 버튼을 만드는 쪽이 할 일을 람다로 넘기고, 버튼은 그것을 멤버에 담아 두었다가 눌릴 때 호출합니다. 이렇게 나중에 불리도록 맡겨 두는 함수가 C에서 본 콜백입니다.

```cpp
#include <functional>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Button
{
public:
    Button(const string& label, const function<void()>& onClick)
        : m_label(label), m_onClick(onClick)
    {
    }

    void Click() const
    {
        cout << "[" << m_label << "] ";
        if (m_onClick)
        {
            m_onClick();
        }
        else
        {
            cout << "아무 일도 일어나지 않습니다" << endl;
        }
    }

private:
    string m_label;
    function<void()> m_onClick;
};

int main()
{
    int gold = 100;

    vector<Button> menu;
    menu.push_back(Button("포션 구매", [&gold]() { gold -= 50; cout << "포션을 샀습니다" << endl; }));
    menu.push_back(Button("골드 확인", [&gold]() { cout << "골드: " << gold << endl; }));
    menu.push_back(Button("준비 중", nullptr));

    for (const Button& button : menu)
    {
        button.Click();
    }

    vector<function<void()>> onLevelUp;
    onLevelUp.push_back([]() { cout << "레벨 업 효과음 재생" << endl; });
    onLevelUp.push_back([&gold]() { gold += 200; cout << "보너스 골드 지급, 골드: " << gold << endl; });

    for (const function<void()>& callback : onLevelUp)
    {
        callback();
    }
    return 0;
}
```

**실행 결과**

```text
[포션 구매] 포션을 샀습니다
[골드 확인] 골드: 50
[준비 중] 아무 일도 일어나지 않습니다
레벨 업 효과음 재생
보너스 골드 지급, 골드: 250
```

- `function<void()>`는 매개변수도 반환값도 없는 호출 대상을 담습니다.
- 아무것도 담지 않은 `function`은 비어 있습니다. `if (m_onClick)`처럼 조건에 쓰면 무언가 담겨 있을 때 `true`입니다. 빈 `function`을 호출하면 예외가 발생해 프로그램이 멈춥니다. 예외는 Chapter 20에서 다룹니다.
- `vector<function<void()>>`에는 서로 다른 람다를 몇 개든 담을 수 있습니다. "레벨이 오르면 할 일" 목록에 등록해 두고, 일이 일어났을 때 차례로 호출합니다.
- 두 람다가 `gold`를 참조로 캡처했습니다. 람다를 담은 `menu`와 `onLevelUp`이 `gold`와 같은 `main` 안에 있고 `gold`보다 나중에 만들어졌으므로, 람다가 쓰이는 동안 `gold`는 살아 있습니다. 람다를 `main` 밖으로 내보내 더 오래 보관한다면 19-11의 규칙대로 값으로 캡처해야 합니다.

`auto`와 `function`은 다음과 같이 나누어 씁니다.

| 자리 | 쓸 타입 |
|---|---|
| 람다를 바로 담는 지역 변수 | `auto` |
| 구조체와 클래스의 멤버 | `function<...>` |
| 함수의 매개변수, 반환 타입 | `function<...>` |
| `vector`, `map`의 원소 | `function<...>` |

### 19-17 `<random>`

**`rand()`의 문제**

C에서는 `srand(time(NULL))`과 `rand() % 6 + 1`로 주사위를 만들었습니다. 이 방법에는 세 가지 문제가 있습니다.

```cpp
#include <cstdlib>
#include <iostream>
using namespace std;

int main()
{
    cout << "RAND_MAX: " << RAND_MAX << endl;
    return 0;
}
```

**실행 결과**

```text
RAND_MAX: 32767
```

- **범위가 작습니다.** Visual Studio의 `rand()`는 0부터 32767까지만 만듭니다. 1부터 100000 사이의 수는 `rand()` 한 번으로 만들 수 없습니다.
- **`%`가 결과를 치우치게 합니다.** `rand() % 10000`을 생각해 봅니다. `rand()`가 만드는 값은 0부터 32767까지 32768가지입니다. 나머지가 0부터 2767인 경우는 각각 네 번씩 나오고, 2768부터 9999인 경우는 세 번씩만 나옵니다. 작은 수가 더 자주 나옵니다.
- **상태가 전역입니다.** `srand`와 `rand`는 프로그램 전체가 함께 쓰는 숨은 상태 하나를 바꿉니다. 전투용 난수와 맵 생성용 난수를 따로 둘 수 없고, 다른 코드가 `rand()`를 한 번 더 부르면 그 뒤의 결과가 모두 달라집니다.

**엔진과 분포**

`<random>` 헤더는 난수를 두 부품으로 나눕니다.

| 부품 | 하는 일 | 이 과정에서 쓰는 것 |
|---|---|---|
| 엔진 | 아주 큰 범위의 난수를 계속 만들어 냄 | `mt19937` |
| 분포 | 엔진이 만든 수를 원하는 범위로 고르게 바꿈 | `uniform_int_distribution<int>` |

```cpp
#include <iostream>
#include <random>
using namespace std;

int main()
{
    mt19937 gen(42);
    uniform_int_distribution<int> dice(1, 6);

    for (int i = 0; i < 10; i++)
    {
        cout << dice(gen) << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
3 5 6 2 5 5 4 4 1 3 
```

- `mt19937 gen(42);`는 엔진 객체를 만듭니다. 괄호 안의 42는 **시드**입니다. 엔진은 시드에서 출발해 정해진 계산으로 다음 수를 만들어 갑니다.
- `uniform_int_distribution<int> dice(1, 6);`은 1 이상 6 이하의 정수를 같은 확률로 내는 분포입니다. 양 끝 1과 6이 모두 포함됩니다.
- `dice(gen)`은 엔진에서 수를 받아 1부터 6 사이의 값으로 바꿔 돌려줍니다. 호출할 때마다 엔진의 상태가 한 걸음 나아갑니다.
- 시드가 42로 고정되어 있으므로 이 프로그램은 몇 번을 실행해도 같은 수열을 출력합니다. 시드를 다른 수로 바꾸면 다른 수열이 나옵니다. 위 결과는 Visual Studio에서 실행한 것입니다.

**실행할 때마다 다른 수가 나오게 하기**

게임에서는 실행할 때마다 결과가 달라야 합니다. `random_device`는 운영체제에서 예측할 수 없는 수를 얻어 오는 객체입니다. 이것으로 시드를 정합니다. 위 프로그램의 `mt19937 gen(42);` 한 줄을 다음 두 줄로 바꿉니다.

```cpp
random_device rd;
mt19937 gen(rd());
```

`rd()`가 실행할 때마다 다른 값을 돌려주므로 엔진의 출발점이 매번 달라지고, 출력되는 주사위 눈도 실행할 때마다 달라집니다. C의 `srand(time(NULL))`에 해당하는 부분입니다.

**고정 시드: 같은 실행을 다시 만들기**

같은 시드로 만든 엔진은 언제나 같은 수열을 만듭니다.

```cpp
#include <iostream>
#include <random>
using namespace std;

void RollFive(int seed)
{
    mt19937 gen(seed);
    uniform_int_distribution<int> dice(1, 6);

    cout << "시드 " << seed << ": ";
    for (int i = 0; i < 5; i++)
    {
        cout << dice(gen) << " ";
    }
    cout << endl;
}

int main()
{
    RollFive(7);
    RollFive(7);
    RollFive(8);
    return 0;
}
```

**실행 결과**

```text
시드 7: 1 2 5 2 3 
시드 7: 1 2 5 2 3 
시드 8: 6 1 6 2 6 
```

시드 7로 만든 두 줄은 똑같고, 시드 8은 다릅니다. 이 성질은 테스트할 때 쓸모가 있습니다. 치명타가 연달아 터졌을 때만 생기는 버그를 찾았다면, 그때의 시드를 적어 두었다가 같은 시드로 실행해 같은 상황을 다시 만들 수 있습니다. 개발 중에는 고정 시드로, 실제 게임에서는 `random_device`로 시드를 정합니다.

**엔진은 한 번만 만들어 참조로 넘깁니다**

엔진은 상태를 가진 객체입니다. 난수가 필요할 때마다 새로 만들면 같은 시드에서 다시 출발해 같은 수만 나옵니다. 값으로 넘겨도 복사본이 만들어져, 복사본만 앞으로 나아가고 원래 엔진은 제자리에 남습니다. 그래서 프로그램에서 엔진을 한 번만 만들고, 난수가 필요한 함수에 `mt19937&`로 넘깁니다.

```cpp
#include <iostream>
#include <random>
using namespace std;

int RandomRange(mt19937& gen, int lo, int hi)
{
    uniform_int_distribution<int> dist(lo, hi);
    return dist(gen);
}

bool Chance(mt19937& gen, int percent)
{
    return RandomRange(gen, 1, 100) <= percent;
}

int main()
{
    mt19937 gen(777);

    for (int turn = 1; turn <= 5; turn++)
    {
        int damage = RandomRange(gen, 10, 20);
        bool critical = Chance(gen, 30);

        if (critical)
        {
            damage *= 2;
        }
        cout << turn << "턴: " << damage << " 피해";
        if (critical)
        {
            cout << " 치명타!";
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1턴: 11 피해
2턴: 26 피해 치명타!
3턴: 10 피해
4턴: 30 피해 치명타!
5턴: 19 피해
```

- `RandomRange(gen, 10, 20)`은 10 이상 20 이하의 정수를 돌려줍니다. `rand() % 11 + 10`처럼 범위를 계산할 필요가 없습니다.
- `Chance(gen, 30)`은 1부터 100 사이의 수를 뽑아 30 이하이면 `true`를 돌려줍니다. 30% 확률로 `true`입니다.
- 시드 777로 고정한 결과입니다. 2턴과 4턴에 치명타가 나와 피해가 두 배가 되었습니다. 시드를 바꾸면 피해량과 치명타가 나오는 턴이 달라집니다.

**`shuffle`**

`shuffle`은 범위의 순서를 무작위로 섞는 알고리즘입니다. 세 번째 인자로 엔진을 받습니다.

```cpp
#include <algorithm>
#include <iostream>
#include <random>
#include <vector>
using namespace std;

int main()
{
    vector<int> deck = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
    mt19937 gen(42);

    shuffle(deck.begin(), deck.end(), gen);

    for (int card : deck)
    {
        cout << card << " ";
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
5 10 3 4 8 9 2 6 7 1 
```

시드 42로 고정한 결과이며 시드가 다르면 다른 순서가 나옵니다. 카드 덱, 몬스터 등장 순서, 보상 목록처럼 "겹치지 않게 무작위 순서로" 뽑아야 할 때는 난수를 여러 번 뽑아 중복을 검사하는 대신, 목록을 한 번 섞고 앞에서부터 꺼냅니다.

| | C의 `rand` | C++의 `<random>` |
|---|---|---|
| 준비 | `srand(time(NULL));` | `random_device rd; mt19937 gen(rd());` |
| 1\~6 뽑기 | `rand() % 6 + 1` | `uniform_int_distribution<int> dice(1, 6); dice(gen)` |
| 범위 | 0\~32767 | `int`가 담을 수 있는 범위 전체 |
| 고른 정도 | `%` 때문에 치우침 | 분포가 고르게 맞춤 |
| 상태 | 프로그램 전체에 하나 | 엔진 객체마다 따로 |

### 19-18 종합: 랭킹과 드롭 테이블

플레이어 기록을 정렬해 순위를 내고, 기준에 따라 세고 지운 뒤, 남은 플레이어에게 가중치에 따라 무작위 보상을 주는 프로그램입니다.

- 순위: 점수가 높은 순서로, 점수가 같으면 이름순으로 정렬합니다.
- 기준 점수를 입력받아 그 이상인 인원을 세고, 탈락 점수를 입력받아 그 미만인 플레이어를 지웁니다.
- 드롭 테이블은 아이템 이름과 가중치의 쌍입니다. 가중치가 `Potion` 60, `Elixir` 25, `GoldBag` 15이면 100번 가운데 평균 60번, 25번, 15번 나옵니다.
- 아이템의 효과는 이름을 키로 하는 `map`에 `function<void(Player&)>`로 저장합니다.

가중치 뽑기는 1부터 가중치 합계 사이의 수를 하나 뽑고, 그 수가 어느 구간에 들어가는지 앞에서부터 확인합니다.

```text
뽑은 수   1 ─────────────── 60  61 ────── 85  86 ─── 100
         └──── Potion ────┘   └─ Elixir ─┘   └ GoldBag ┘
               60칸               25칸           15칸
```

기준 점수로 800, 탈락 점수로 600을 입력한 실행입니다.

```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <map>
#include <numeric>
#include <random>
#include <string>
#include <utility>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int score;
    int hp;
    int gold;
};

string PickDrop(const vector<pair<string, int>>& table, mt19937& gen)
{
    int total = accumulate(table.begin(), table.end(), 0,
        [](int sum, const pair<string, int>& entry) { return sum + entry.second; });

    uniform_int_distribution<int> dist(1, total);
    int roll = dist(gen);

    for (const auto& [item, weight] : table)
    {
        if (roll <= weight)
        {
            return item;
        }
        roll -= weight;
    }
    return table.back().first;
}

int main()
{
    vector<Player> players = {
        {"Coco", 720, 85, 0}, {"Arin", 950, 40, 0}, {"Evan", 480, 35, 0},
        {"Bora", 950, 55, 0}, {"Duri", 610, 60, 0}, {"Finn", 830, 20, 0}
    };

    sort(players.begin(), players.end(), [](const Player& a, const Player& b)
    {
        if (a.score != b.score)
        {
            return a.score > b.score;
        }
        return a.name < b.name;
    });

    cout << "[전체 순위]" << endl;
    for (size_t i = 0; i < players.size(); i++)
    {
        cout << i + 1 << "위 " << players[i].name << " " << players[i].score << "점" << endl;
    }

    cout << "[상위 3명] ";
    for (size_t i = 0; i < 3 && i < players.size(); i++)
    {
        cout << players[i].name << " ";
    }
    cout << endl;

    int threshold = 0;
    cout << "기준 점수: ";
    cin >> threshold;
    cout << threshold << "점 이상: "
         << count_if(players.begin(), players.end(),
                [threshold](const Player& p) { return p.score >= threshold; })
         << "명" << endl;

    int cutoff = 0;
    cout << "탈락 점수: ";
    cin >> cutoff;
    players.erase(
        remove_if(players.begin(), players.end(),
            [cutoff](const Player& p) { return p.score < cutoff; }),
        players.end());
    cout << "남은 인원: " << players.size() << "명" << endl;

    vector<pair<string, int>> dropTable = { {"Potion", 60}, {"Elixir", 25}, {"GoldBag", 15} };

    map<string, function<void(Player&)>> effects;
    effects["Potion"] = [](Player& p) { p.hp = min(p.hp + 30, 100); };
    effects["Elixir"] = [](Player& p) { p.hp = 100; };
    effects["GoldBag"] = [](Player& p) { p.gold += 500; };

    mt19937 gen(42);

    cout << "[보상]" << endl;
    for (Player& p : players)
    {
        string item = PickDrop(dropTable, gen);

        if (auto it = effects.find(item); it != effects.end())
        {
            it->second(p);
        }
        cout << p.name << ": " << item << " -> HP " << p.hp << ", 골드 " << p.gold << endl;
    }
    return 0;
}
```

**실행 결과**

```text
[전체 순위]
1위 Arin 950점
2위 Bora 950점
3위 Finn 830점
4위 Coco 720점
5위 Duri 610점
6위 Evan 480점
[상위 3명] Arin Bora Finn 
기준 점수: 800
800점 이상: 3명
탈락 점수: 600
남은 인원: 5명
[보상]
Arin: Potion -> HP 70, 골드 0
Bora: Elixir -> HP 100, 골드 0
Finn: GoldBag -> HP 20, 골드 500
Coco: Potion -> HP 100, 골드 0
Duri: Elixir -> HP 100, 골드 0
```

- **정렬**: 비교 람다가 점수를 먼저 보고, 같을 때만 이름을 봅니다. 950점인 `Arin`과 `Bora`는 이름순으로 놓였습니다.
- **세기**: `count_if`의 람다가 입력받은 `threshold`를 값으로 캡처했습니다.
- **지우기**: `remove_if`와 `erase`를 묶어 탈락 점수 미만인 플레이어를 지웠습니다. `cutoff`도 값으로 캡처했습니다.
- **가중치 합계**: `PickDrop`은 `accumulate`에 람다를 넘겨 `pair`의 `second`만 더합니다. 합계는 100입니다.
- **뽑기**: 1부터 합계 사이의 수 `roll`을 뽑고, 구간을 하나 지날 때마다 그 가중치를 `roll`에서 빼면서 `roll`이 가중치 이하가 되는 첫 아이템을 고릅니다.
- **효과**: `effects`에서 아이템 이름으로 `function`을 찾아 `it->second(p)`로 호출합니다. `[]` 대신 `find`를 써서, 효과가 등록되지 않은 이름이 나와도 키가 새로 만들어지지 않습니다. `Potion`을 받은 `Coco`는 HP가 85에서 100까지만 오르고, `GoldBag`을 받은 `Finn`은 HP는 그대로이고 골드가 500 늘었습니다.
- **엔진**: `gen`은 `main`에서 한 번 만들어 `PickDrop`에 참조로 넘겼습니다. 시드를 42로 고정했으므로 실행할 때마다 같은 보상이 나옵니다. 시드를 바꾸면 보상이 달라지고, `random_device`로 시드를 정하면 실행할 때마다 달라집니다.

구조적 바인딩 `const auto& [item, weight]`와 초기화 구문이 있는 if는 C++17부터 쓸 수 있습니다. 프로젝트의 C++ 언어 표준이 C++17인지 확인합니다(Chapter 01).

`<algorithm>`과 `<numeric>`에는 이 밖에도 많은 알고리즘이 있습니다. 이름을 알아 두면 필요할 때 찾아 쓸 수 있습니다.

| 알고리즘 | 하는 일 |
|---|---|
| `binary_search` | 정렬된 범위에 값이 있는지 빠르게 확인 |
| `lower_bound` | 정렬된 범위에서 값이 들어갈 첫 위치 찾기 |
| `fill` | 범위를 한 값으로 채우기 |
| `copy` | 범위를 다른 곳에 복사 |
| `replace` | 특정 값을 다른 값으로 바꾸기 |
| `swap_ranges` | 두 범위의 원소 맞바꾸기 |

## 연습문제

난수를 쓰는 문제의 출력 예는 정답 코드에 적힌 시드로 Visual Studio에서 실행한 결과입니다. 시드를 바꾸면 다른 수가 나옵니다.

### 쉬움

#### 1. 점수 오름차순 정렬

첫 줄에 점수의 개수, 둘째 줄에 점수들을 입력받아 `vector<int>`에 담고, `sort`로 오름차순 정렬해 한 줄로 출력하세요.

**입력 예**

```text
5
70 95 82 60 88
```

**출력 예**

```text
60 70 82 88 95 
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    int n = 0;
    cin >> n;

    vector<int> scores;
    for (int i = 0; i < n; i++)
    {
        int s = 0;
        cin >> s;
        scores.push_back(s);
    }

    sort(scores.begin(), scores.end());

    for (int s : scores)
    {
        cout << s << " ";
    }
    cout << endl;
    return 0;
}
```

`sort`에 `begin()`과 `end()`를 넘기면 벡터 전체가 오름차순으로 정렬됩니다.

</details>

#### 2. 길이순 정렬

`vector<string> weapons = {"spear", "axe", "longbow", "club"};`를 글자 수가 적은 것부터 정렬해 한 줄에 하나씩 출력하세요.

**입력 예**

없음

**출력 예**

```text
axe
club
spear
longbow
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

int main()
{
    vector<string> weapons = {"spear", "axe", "longbow", "club"};

    sort(weapons.begin(), weapons.end(), [](const string& a, const string& b)
    {
        return a.size() < b.size();
    });

    for (const string& w : weapons)
    {
        cout << w << endl;
    }
    return 0;
}
```

비교 람다 안에서 문자열 자체가 아니라 `size()`를 비교하면 길이가 정렬 기준이 됩니다.

</details>

#### 3. 80점 이상 세기

`vector<int> scores = {70, 95, 82, 60, 88};`에서 80점 이상인 점수의 개수를 `count_if`와 람다로 세어 출력하세요.

**입력 예**

없음

**출력 예**

```text
3
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> scores = {70, 95, 82, 60, 88};

    cout << count_if(scores.begin(), scores.end(), [](int s) { return s >= 80; }) << endl;
    return 0;
}
```

</details>

#### 4. 입장 레벨 캡처하기

`vector<int> levels = {3, 12, 7, 25, 18, 9};`가 있습니다. 입장 가능 레벨을 입력받아, 그 레벨 이상인 사람이 몇 명인지 출력하세요. 람다에서 입력받은 변수를 값으로 캡처합니다.

**입력 예**

```text
10
```

**출력 예**

```text
레벨 10 이상: 3명
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

int main()
{
    vector<int> levels = {3, 12, 7, 25, 18, 9};

    int minLevel = 0;
    cin >> minLevel;

    cout << "레벨 " << minLevel << " 이상: "
         << count_if(levels.begin(), levels.end(), [minLevel](int level) { return level >= minLevel; })
         << "명" << endl;
    return 0;
}
```

`[minLevel]`이 없으면 람다 안에서 `minLevel`을 쓸 수 없습니다.

</details>

#### 5. 합계와 평균

첫 줄에 개수, 둘째 줄에 점수들을 입력받아 `accumulate`로 합계를 구하고, 합계와 평균을 출력하세요. 평균은 소수점 아래 한 자리까지 출력합니다.

**입력 예**

```text
5
70 95 82 60 88
```

**출력 예**

```text
합계: 395
평균: 79.0
```

<details><summary>정답</summary>

```cpp
#include <iomanip>
#include <iostream>
#include <numeric>
#include <vector>
using namespace std;

int main()
{
    int n = 0;
    cin >> n;

    vector<int> scores;
    for (int i = 0; i < n; i++)
    {
        int s = 0;
        cin >> s;
        scores.push_back(s);
    }

    int sum = accumulate(scores.begin(), scores.end(), 0);

    cout << "합계: " << sum << endl;
    cout << fixed << setprecision(1);
    cout << "평균: " << static_cast<double>(sum) / n << endl;
    return 0;
}
```

`accumulate`는 `<numeric>`에 있습니다. 정수끼리 나누면 소수점 아래가 버려지므로 합계를 `double`로 바꿔 나눕니다.

</details>

### 보통

#### 6. 가격과 이름으로 정렬

아래 아이템 목록을 가격이 비싼 순서로 정렬하고, 가격이 같으면 이름의 사전 순서로 정렬해 출력하세요.

```cpp
vector<Item> items = {
    {"Shield", 300}, {"Potion", 50}, {"Sword", 300}, {"Elixir", 200}, {"Bomb", 50}
};
```

**입력 예**

없음

**출력 예**

```text
Shield 300
Sword 300
Elixir 200
Bomb 50
Potion 50
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Item
{
    string name;
    int price;
};

int main()
{
    vector<Item> items = {
        {"Shield", 300}, {"Potion", 50}, {"Sword", 300}, {"Elixir", 200}, {"Bomb", 50}
    };

    sort(items.begin(), items.end(), [](const Item& a, const Item& b)
    {
        if (a.price != b.price)
        {
            return a.price > b.price;
        }
        return a.name < b.name;
    });

    for (const Item& item : items)
    {
        cout << item.name << " " << item.price << endl;
    }
    return 0;
}
```

가격이 다르면 가격으로 답하고, 같을 때만 이름으로 답합니다. 두 `return` 모두 `>=`나 `<=`가 아니라 `>`와 `<`를 씁니다.

</details>

#### 7. 쓰러진 몬스터 지우기

첫 줄에 몬스터 수, 이어서 한 줄에 하나씩 이름과 HP를 입력받습니다. HP가 0 이하인 몬스터의 수를 출력하고, 그 몬스터들을 `remove_if`와 `erase`로 지운 뒤 남은 몬스터를 출력하세요.

**입력 예**

```text
5
Slime 0
Goblin 45
Orc -10
Bat 0
Dragon 300
```

**출력 예**

```text
쓰러진 몬스터: 3마리
남은 몬스터: 2마리
Goblin HP 45
Dragon HP 300
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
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
    int n = 0;
    cin >> n;

    vector<Monster> monsters;
    for (int i = 0; i < n; i++)
    {
        Monster m;
        cin >> m.name >> m.hp;
        monsters.push_back(m);
    }

    auto isDead = [](const Monster& m) { return m.hp <= 0; };

    cout << "쓰러진 몬스터: " << count_if(monsters.begin(), monsters.end(), isDead) << "마리" << endl;

    monsters.erase(remove_if(monsters.begin(), monsters.end(), isDead), monsters.end());

    cout << "남은 몬스터: " << monsters.size() << "마리" << endl;
    for (const Monster& m : monsters)
    {
        cout << m.name << " HP " << m.hp << endl;
    }
    return 0;
}
```

같은 조건을 두 번 쓰므로 람다를 변수에 담았습니다. `erase`의 두 번째 인자 `monsters.end()`를 빠뜨리면 원소 하나만 지워집니다.

</details>

#### 8. 상위 N명

아래 플레이어 목록을 점수가 높은 순서로, 점수가 같으면 이름순으로 정렬한 뒤, 입력받은 N명까지만 순위와 함께 출력하세요. N이 인원수보다 크면 전원을 출력합니다.

```cpp
vector<Player> players = {
    {"Coco", 720}, {"Arin", 950}, {"Evan", 480}, {"Bora", 950}, {"Duri", 610}, {"Finn", 830}
};
```

**입력 예**

```text
3
```

**출력 예**

```text
1위 Arin 950
2위 Bora 950
3위 Finn 830
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Player
{
    string name;
    int score;
};

int main()
{
    vector<Player> players = {
        {"Coco", 720}, {"Arin", 950}, {"Evan", 480}, {"Bora", 950}, {"Duri", 610}, {"Finn", 830}
    };

    int n = 0;
    cin >> n;

    sort(players.begin(), players.end(), [](const Player& a, const Player& b)
    {
        if (a.score != b.score)
        {
            return a.score > b.score;
        }
        return a.name < b.name;
    });

    int shown = min(n, static_cast<int>(players.size()));
    for (int i = 0; i < shown; i++)
    {
        cout << i + 1 << "위 " << players[i].name << " " << players[i].score << endl;
    }
    return 0;
}
```

정렬한 뒤에는 앞에서부터 N개가 상위 N명입니다. 출력할 개수는 N과 인원수 가운데 작은 쪽입니다.

</details>

### 어려움

#### 9. 리더보드 보고서

실행 폴더의 `records.txt`에 한 줄에 하나씩 `이름 스테이지 점수`가 적혀 있습니다. 이 파일을 읽어 다음을 출력하세요. 파일을 열 수 없으면 `records.txt를 열 수 없습니다`를 출력하고 끝냅니다.

1. 순위표: 점수가 높은 순서, 점수가 같으면 스테이지가 높은 순서, 그것도 같으면 이름순
2. 평균 점수: 소수점 아래 한 자리
3. 가장 멀리 간 스테이지와 그 플레이어. 여럿이면 순위표에서 가장 위에 있는 사람
4. 점수 구간별 인원: 500 미만, 500 이상 800 미만, 800 이상
5. 스테이지 5 이상에 도달한 플레이어만 남긴 명단

**`records.txt`**

```text
Arin 5 920
Bora 7 880
Coco 3 450
Duri 7 880
Evan 2 310
Finn 6 760
Gina 4 640
```

**입력 예**

없음

**출력 예**

```text
[순위표]
1. Arin 스테이지 5 점수 920
2. Bora 스테이지 7 점수 880
3. Duri 스테이지 7 점수 880
4. Finn 스테이지 6 점수 760
5. Gina 스테이지 4 점수 640
6. Coco 스테이지 3 점수 450
7. Evan 스테이지 2 점수 310
[평균 점수] 691.4
[최고 스테이지] 7 Bora
[점수 구간]
500 미만: 2명
500 이상 800 미만: 2명
800 이상: 3명
[스테이지 5 이상] Arin Bora Duri Finn 
```

<details><summary>정답</summary>

```cpp
#include <algorithm>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>
using namespace std;

struct Record
{
    string name;
    int stage;
    int score;
};

int main()
{
    ifstream fin("records.txt");
    if (!fin.is_open())
    {
        cout << "records.txt를 열 수 없습니다" << endl;
        return 1;
    }

    vector<Record> records;
    Record r;
    while (fin >> r.name >> r.stage >> r.score)
    {
        records.push_back(r);
    }

    if (records.empty())
    {
        cout << "기록이 없습니다" << endl;
        return 0;
    }

    sort(records.begin(), records.end(), [](const Record& a, const Record& b)
    {
        if (a.score != b.score)
        {
            return a.score > b.score;
        }
        if (a.stage != b.stage)
        {
            return a.stage > b.stage;
        }
        return a.name < b.name;
    });

    cout << "[순위표]" << endl;
    for (size_t i = 0; i < records.size(); i++)
    {
        cout << i + 1 << ". " << records[i].name << " 스테이지 " << records[i].stage
             << " 점수 " << records[i].score << endl;
    }

    int total = accumulate(records.begin(), records.end(), 0,
        [](int sum, const Record& rec) { return sum + rec.score; });

    cout << fixed << setprecision(1);
    cout << "[평균 점수] " << static_cast<double>(total) / records.size() << endl;

    auto farthest = max_element(records.begin(), records.end(),
        [](const Record& a, const Record& b) { return a.stage < b.stage; });
    cout << "[최고 스테이지] " << farthest->stage << " " << farthest->name << endl;

    cout << "[점수 구간]" << endl;
    cout << "500 미만: "
         << count_if(records.begin(), records.end(), [](const Record& rec) { return rec.score < 500; })
         << "명" << endl;
    cout << "500 이상 800 미만: "
         << count_if(records.begin(), records.end(),
                [](const Record& rec) { return rec.score >= 500 && rec.score < 800; })
         << "명" << endl;
    cout << "800 이상: "
         << count_if(records.begin(), records.end(), [](const Record& rec) { return rec.score >= 800; })
         << "명" << endl;

    int minStage = 5;
    vector<Record> veterans = records;
    veterans.erase(
        remove_if(veterans.begin(), veterans.end(),
            [minStage](const Record& rec) { return rec.stage < minStage; }),
        veterans.end());

    cout << "[스테이지 " << minStage << " 이상] ";
    for (const Record& rec : veterans)
    {
        cout << rec.name << " ";
    }
    cout << endl;
    return 0;
}
```

- 세 가지 기준은 앞의 기준이 다를 때 바로 답하고, 같을 때만 다음 기준으로 넘어갑니다. `Bora`와 `Duri`는 점수와 스테이지가 모두 같아 이름순으로 놓입니다.
- `max_element`는 가장 큰 원소가 여럿이면 앞에 있는 것을 돌려줍니다. 정렬한 뒤에 호출했으므로 순위표에서 위에 있는 `Bora`가 나옵니다.
- 명단은 `records`를 복사한 `veterans`에서 지웠습니다. 원래의 순위표는 그대로 남습니다.
- 벡터가 비어 있으면 평균의 나눗셈과 `max_element`의 결과를 쓸 수 없으므로 먼저 `empty()`를 검사했습니다.

</details>

#### 10. 가중치 드롭 시뮬레이션

아래 드롭 테이블에서 가중치에 따라 아이템 하나를 뽑는 함수 `string PickDrop(const vector<pair<string, int>>& table, mt19937& gen)`을 만드세요. 시드 12345의 엔진으로 10,000번 뽑아 아이템별 횟수를 `map<string, int>`에 모으고, 테이블 순서대로 기대 확률과 실제 비율을 소수점 아래 한 자리까지 출력하세요.

| 아이템 | 가중치 |
|---|---|
| `Potion` | 60 |
| `Elixir` | 25 |
| `Sword` | 10 |
| `DragonScale` | 5 |

**입력 예**

없음

**출력 예**

```text
Potion       기대  60.0% 실제  60.0% 6001회
Elixir       기대  25.0% 실제  25.1% 2512회
Sword        기대  10.0% 실제  10.1% 1010회
DragonScale  기대   5.0% 실제   4.8% 477회
```

<details><summary>정답</summary>

```cpp
#include <iomanip>
#include <iostream>
#include <map>
#include <numeric>
#include <random>
#include <string>
#include <utility>
#include <vector>
using namespace std;

int TotalWeight(const vector<pair<string, int>>& table)
{
    return accumulate(table.begin(), table.end(), 0,
        [](int sum, const pair<string, int>& entry) { return sum + entry.second; });
}

string PickDrop(const vector<pair<string, int>>& table, mt19937& gen)
{
    uniform_int_distribution<int> dist(1, TotalWeight(table));
    int roll = dist(gen);

    for (const auto& [item, weight] : table)
    {
        if (roll <= weight)
        {
            return item;
        }
        roll -= weight;
    }
    return table.back().first;
}

int main()
{
    const int Trials = 10000;

    vector<pair<string, int>> table = {
        {"Potion", 60}, {"Elixir", 25}, {"Sword", 10}, {"DragonScale", 5}
    };

    mt19937 gen(12345);
    map<string, int> counts;

    for (int i = 0; i < Trials; i++)
    {
        ++counts[PickDrop(table, gen)];
    }

    int total = TotalWeight(table);

    cout << fixed << setprecision(1);
    for (const auto& [item, weight] : table)
    {
        double expected = 100.0 * weight / total;
        double actual = 100.0 * counts[item] / Trials;

        cout << left << setw(12) << item << right
             << " 기대 " << setw(5) << expected << "%"
             << " 실제 " << setw(5) << actual << "%"
             << " " << counts[item] << "회" << endl;
    }
    return 0;
}
```

- `PickDrop`은 1부터 가중치 합계 사이의 수를 뽑고, 구간을 하나 지날 때마다 그 가중치를 빼면서 처음으로 `roll <= weight`가 되는 아이템을 고릅니다.
- `++counts[...]`는 처음 나온 이름이면 0으로 만든 뒤 1을 더합니다. 세는 용도에서는 `[]`가 키를 만들어 주는 동작이 편리합니다.
- 엔진은 `main`에서 한 번 만들어 참조로 넘겼습니다. `PickDrop` 안에서 엔진을 만들면 매번 같은 수가 나옵니다.
- 10,000번 뽑으면 실제 비율이 기대 확률에 가까워지지만 정확히 같지는 않습니다. 시드를 바꾸면 횟수가 조금씩 달라집니다.

</details>

---

[<< 이전 문서](./18-stl-container.md) / [다음 문서 >>](./20-exception-raii.md)

[상위 문서로 돌아가기](./README.md)
