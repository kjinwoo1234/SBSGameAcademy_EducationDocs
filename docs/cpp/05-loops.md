# Chapter 05 반복문

## 학습 목표

- `while (cin >> x)`로 입력이 끝날 때까지 값을 읽을 수 있다.
- `cin.clear()`와 `cin.ignore()`로 실패한 입력을 복구하고, 올바른 값이 들어올 때까지 다시 묻는 반복을 만들 수 있다.
- 범위 기반 `for`로 배열과 중괄호 목록의 모든 값을 읽을 수 있다.
- 범위 기반 `for`가 복사본을 준다는 점과 쓸 수 없는 경우를 설명할 수 있다.
- `bool` 변수로 게임 루프의 계속 여부를 제어할 수 있다.
- `setw`와 중첩 반복으로 표와 맵을 출력할 수 있다.

## 본문

### 05-1 C와 같은 것

`while`, `do-while`, `for`, `break`, `continue`는 C에서 쓰던 문법 그대로입니다. 출력만 `printf`에서 `cout`으로 바뀝니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int turn = 3;
    while (turn > 0)
    {
        cout << "남은 턴: " << turn << endl;
        turn--;
    }

    int sum = 0;
    for (int i = 1; i <= 10; i++)
    {
        sum += i;
    }
    cout << "1부터 10까지의 합: " << sum << endl;

    cout << "10 이하의 짝수: ";
    for (int i = 1; i <= 20; i++)
    {
        if (i % 2 != 0)
        {
            continue;
        }
        if (i > 10)
        {
            break;
        }
        cout << i << ' ';
    }
    cout << endl;

    int count = 0;
    do
    {
        count++;
    } while (count < 5);
    cout << "do-while 반복 횟수: " << count << endl;
    return 0;
}
```

**실행 결과**

```text
남은 턴: 3
남은 턴: 2
남은 턴: 1
1부터 10까지의 합: 55
10 이하의 짝수: 2 4 6 8 10 
do-while 반복 횟수: 5
```

| 문법 | 조건을 검사하는 때 | 주로 쓰는 곳 |
|---|---|---|
| `while (조건) { }` | 본문을 실행하기 전 | 끝나는 때가 입력이나 상태에 달린 반복 |
| `do { } while (조건);` | 본문을 실행한 뒤 | 본문을 적어도 한 번은 실행해야 하는 반복 |
| `for (초기식; 조건; 증감식) { }` | 본문을 실행하기 전 | 횟수나 범위가 정해진 반복 |
| `break;` | 해당 없음 | 가장 안쪽 반복을 바로 끝냄 |
| `continue;` | 해당 없음 | 이번 회차의 남은 부분을 건너뛰고 다음 회차로 감 |

- `while`의 `turn--`처럼 조건에 쓰는 변수를 본문에서 바꾸지 않으면 무한 루프가 됩니다.
- `for`의 `int i`는 그 `for` 안에서만 쓸 수 있습니다. 그래서 두 번째 `for`에서 같은 이름 `i`를 다시 선언할 수 있습니다.
- 짝수 출력에서 홀수는 `continue`로 건너뛰고, 10을 넘는 순간 `break`로 반복을 끝냅니다.
- `do-while`은 끝에 세미콜론이 붙습니다.

C++에서 반복문에 새로 더해지는 것은 세 가지입니다.

| 새로 더해지는 것 | 모양 | 절 |
|---|---|---|
| 입력 스트림을 조건으로 쓰는 반복 | `while (cin >> x)` | 05-3 |
| 실패한 입력을 복구하고 다시 묻는 반복 | `cin.clear()`, `cin.ignore()` | 05-4, 05-5, 05-6 |
| 배열의 모든 원소를 차례로 받는 반복 | `for (int s : scores)` | 05-7부터 05-11 |

여기에 Chapter 02의 `bool`을 반복 조건으로 쓰는 방법과 Chapter 01의 `setw`를 중첩 반복과 함께 쓰는 방법이 이어집니다.

### 05-2 정해진 개수만큼 입력받기

입력받을 개수를 알고 있으면 `for`로 그 횟수만큼 `cin >>`을 반복합니다. 다섯 번의 공격 피해를 입력받아 더하는 프로그램입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int total = 0;

    for (int i = 1; i <= 5; i++)
    {
        int damage = 0;
        cout << i << "번째 공격의 피해: ";
        cin >> damage;
        total += damage;
        cout << "  누적 피해: " << total << endl;
    }

    cout << "총 피해: " << total << endl;
    return 0;
}
```

`15`, `22`, `8`, `30`, `15`를 한 줄에 하나씩 입력한 결과입니다.

**실행 결과**

```text
1번째 공격의 피해: 15
  누적 피해: 15
2번째 공격의 피해: 22
  누적 피해: 37
3번째 공격의 피해: 8
  누적 피해: 45
4번째 공격의 피해: 30
  누적 피해: 75
5번째 공격의 피해: 15
  누적 피해: 90
총 피해: 90
```

- `damage`는 반복문의 중괄호 안에서 선언했으므로 회차마다 새로 만들어집니다. 합계 `total`은 반복이 끝난 뒤에도 써야 하므로 반복문 밖에 선언합니다.
- `cout << i << "번째 공격의 피해: ";`에는 `endl`이 없습니다. 그래서 입력한 값이 안내문과 같은 줄에 보입니다.
- 회차마다 `total += damage;`로 더한 뒤 그때까지의 합을 출력합니다.

**한 줄에 모두 입력하면**

`cin >>`은 공백과 줄바꿈을 모두 값 사이의 구분으로 봅니다. 같은 프로그램에 `15 22 8 30 15`를 한 줄로 입력하고 Enter를 한 번만 누르면 다음과 같이 됩니다.

**실행 결과**

```text
1번째 공격의 피해: 15 22 8 30 15
  누적 피해: 15
2번째 공격의 피해:   누적 피해: 37
3번째 공격의 피해:   누적 피해: 45
4번째 공격의 피해:   누적 피해: 75
5번째 공격의 피해:   누적 피해: 90
총 피해: 90
```

첫 번째 `cin >> damage`가 `15`를 읽고 나면 나머지 `22 8 30 15`는 **입력 버퍼**에 남습니다. 입력 버퍼는 키보드로 친 글자가 프로그램이 읽어 가기 전까지 머무는 곳으로, C의 `scanf`에서 다룬 것과 같은 것입니다. 두 번째 회차부터는 `cin >> damage`가 키보드를 기다리지 않고 버퍼에 남은 값을 바로 꺼내 씁니다. 그래서 안내문만 연달아 출력됩니다.

```text
입력한 줄:        15 22 8 30 15 ⏎

1회차가 읽은 뒤:  [ 22 8 30 15 ⏎ ]   ← 버퍼에 남은 내용
2회차가 읽은 뒤:  [ 8 30 15 ⏎ ]
3회차가 읽은 뒤:  [ 30 15 ⏎ ]
4회차가 읽은 뒤:  [ 15 ⏎ ]
5회차가 읽은 뒤:  [ ⏎ ]
```

`cin >>`은 버퍼가 비어 있을 때만 키보드 입력을 기다립니다. 이 동작이 05-4부터 다루는 입력 복구의 바탕이 됩니다.

**개수를 먼저 입력받기**

반복 횟수 자체를 입력으로 정할 수도 있습니다. 먼저 개수를 받고, 그 개수만큼 값을 받습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int count = 0;
    cout << "잡은 몬스터 수: ";
    cin >> count;

    int totalExp = 0;
    for (int i = 1; i <= count; i++)
    {
        int exp = 0;
        cout << i << "번 몬스터의 경험치: ";
        cin >> exp;
        totalExp += exp;
    }

    cout << "경험치 합계: " << totalExp << endl;
    if (count > 0)
    {
        cout << "한 마리 평균: " << static_cast<double>(totalExp) / count << endl;
    }
    return 0;
}
```

몬스터 수 `4`를 입력하고 경험치 `20`, `35`, `50`, `80`을 입력한 결과입니다.

**실행 결과**

```text
잡은 몬스터 수: 4
1번 몬스터의 경험치: 20
2번 몬스터의 경험치: 35
3번 몬스터의 경험치: 50
4번 몬스터의 경험치: 80
경험치 합계: 185
한 마리 평균: 46.25
```

- `for`의 조건 `i <= count`는 실행 중에 입력받은 값으로 정해집니다.
- 평균은 정수끼리 나누면 소수점 아래가 버려지므로 `static_cast<double>(totalExp)`로 한쪽을 `double`로 바꾼 뒤 나눕니다.
- `count`가 0이면 0으로 나누게 되므로 `if (count > 0)`으로 막습니다.

### 05-3 입력이 끝날 때까지 `while (cin >> x)`

개수를 미리 알 수 없을 때가 더 많습니다. 전투가 몇 턴 갈지, 점수를 몇 개 넣을지는 실행해 봐야 압니다. 이럴 때는 "값을 읽는 데 성공하는 동안" 반복합니다.

Chapter 04에서 `if (cin >> n)`은 읽기에 성공하면 참, 실패하면 거짓이었습니다. 같은 식을 `while`의 조건 자리에 쓰면 됩니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int score = 0;
    int sum = 0;
    int count = 0;

    cout << "점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.\n";
    while (cin >> score)
    {
        sum += score;
        count++;
    }

    cout << "입력한 개수: " << count << endl;
    cout << "합계: " << sum << endl;
    return 0;
}
```

`80`, `95`, `70`을 입력한 뒤 `q`를 입력한 결과입니다.

**실행 결과**

```text
점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.
80
95
70
q
입력한 개수: 3
합계: 245
```

`while (cin >> score)`는 회차마다 두 가지 일을 한꺼번에 합니다. 먼저 값을 하나 읽어 `score`에 넣고, 그 읽기가 성공했는지를 조건으로 씁니다.

| 회차 | 입력 | `cin >> score`의 결과 | `score` | `sum` | `count` |
|---|---|---|---|---|---|
| 1 | `80` | 성공, 참 | 80 | 80 | 1 |
| 2 | `95` | 성공, 참 | 95 | 175 | 2 |
| 3 | `70` | 성공, 참 | 70 | 245 | 3 |
| 4 | `q` | 실패, 거짓 | 0 | 245 | 3 |

- 4회차에서 `q`는 정수로 읽을 수 없으므로 읽기가 실패하고, 조건이 거짓이 되어 반복이 끝납니다.
- 읽기에 실패하면 `score`에는 0이 들어갑니다. 본문은 실행되지 않으므로 합계에는 영향이 없습니다.
- 값을 읽는 코드가 조건 안에 있으므로 본문에는 `cin >>`을 다시 쓰지 않습니다.

값은 한 줄에 여러 개를 적어도 됩니다. `80 95 70 q`를 한 줄로 입력한 결과입니다.

**실행 결과**

```text
점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.
80 95 70 q
입력한 개수: 3
합계: 245
```

**입력의 끝 `Ctrl + Z`**

숫자가 아닌 글자를 넣는 대신 "입력이 끝났다"고 알려 줄 수도 있습니다. Windows의 콘솔 창에서는 다음 순서로 입력의 끝을 알립니다.

1. 값을 모두 입력하고 Enter를 눌러 새 줄의 맨 앞에 커서를 둡니다.
2. `Ctrl + Z`를 누릅니다. 화면에 `^Z`가 표시됩니다.
3. Enter를 누릅니다.

`80 95 70`을 한 줄로, `100`을 다음 줄에 입력한 뒤 `Ctrl + Z`와 Enter를 누른 결과입니다.

**실행 결과**

```text
점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.
80 95 70
100
^Z
입력한 개수: 4
합계: 345
```

입력이 끝났다는 신호를 받으면 `cin >> score`는 더 읽을 것이 없으므로 실패하고, 반복이 끝납니다. `Ctrl + Z`는 값 뒤에 붙이지 말고 새 줄의 맨 앞에서 누릅니다.

**C에서는 이렇게 썼습니다**

`scanf`는 읽는 데 성공한 값의 개수를 돌려주므로, C에서는 그 값을 1과 비교했습니다.

```c
int score = 0;
int sum = 0;

while (scanf("%d", &score) == 1)
{
    sum += score;
}
```

| | C | C++ |
|---|---|---|
| 반복 조건 | `scanf("%d", &score) == 1` | `cin >> score` |
| 성공을 아는 방법 | 돌려준 개수를 숫자와 비교 | 식 자체가 참 또는 거짓 |
| 형식 지정자와 `&` | 필요 | 필요 없음 |

**끝을 알리는 값 정하기**

"0을 입력하면 끝"처럼 특정 값을 끝 표시로 쓰려면 조건을 `&&`로 잇습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int damage = 0;
    int total = 0;
    int hits = 0;

    cout << "피해량을 입력하세요. 0을 입력하면 끝납니다.\n";
    while (cin >> damage && damage != 0)
    {
        total += damage;
        hits++;
    }

    cout << hits << "번 공격, 총 피해 " << total << endl;
    return 0;
}
```

`15`, `22`, `8`, `0`을 입력한 결과입니다.

**실행 결과**

```text
피해량을 입력하세요. 0을 입력하면 끝납니다.
15
22
8
0
3번 공격, 총 피해 45
```

- `cin >> damage && damage != 0`은 왼쪽부터 계산합니다. 먼저 값을 읽고, 읽기에 성공했을 때만 오른쪽에서 그 값이 0인지 검사합니다.
- 순서를 바꿔 `damage != 0 && cin >> damage`로 쓰면 아직 읽지 않은 값을 먼저 검사하게 되므로 틀립니다.
- 0을 읽으면 조건이 거짓이 되어 본문을 실행하지 않고 끝납니다. 그래서 0은 횟수에 들어가지 않습니다.

입력을 끝내는 세 가지 방법을 정리하면 다음과 같습니다.

| 방법 | 반복문 | 알맞은 경우 |
|---|---|---|
| 개수를 먼저 받기 | `for (int i = 1; i <= count; i++)` | 사용자가 개수를 아는 경우 |
| 끝을 알리는 값 | `while (cin >> x && x != 0)` | 정상 값으로 쓰이지 않는 값이 있는 경우 |
| 읽기 실패나 입력의 끝 | `while (cin >> x)` | 모든 수가 정상 값일 수 있는 경우 |

### 05-4 실패한 `cin` 되살리기 `cin.clear()`

`while (cin >> score)`가 끝났다는 것은 `cin`이 읽기에 실패했다는 뜻입니다. 이 상태에서 입력을 더 받으려고 하면 문제가 생깁니다. 05-3의 프로그램 뒤에 보너스 점수를 받는 코드를 붙여 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int score = 0;
    int sum = 0;

    cout << "점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.\n";
    while (cin >> score)
    {
        sum += score;
    }
    cout << "합계: " << sum << endl;

    int bonus = 0;
    cout << "보너스 점수: ";
    cin >> bonus;
    cout << "최종 점수: " << sum + bonus << endl;
    return 0;
}
```

`80`, `90`, `q`를 입력한 결과입니다.

**실행 결과**

```text
점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.
80
90
q
합계: 170
보너스 점수: 최종 점수: 170
```

`보너스 점수: ` 안내문이 나온 뒤 프로그램이 입력을 기다리지 않고 그대로 끝났습니다. Chapter 02에서 `int`에 `abc`를 입력했을 때 뒤의 `cin >>`이 모두 건너뛰어진 것과 같은 일입니다.

`cin`은 읽기에 한 번 실패하면 **입력 실패 상태**가 됩니다. 입력 실패 상태는 "앞의 읽기가 잘못됐으니 더 읽지 않겠다"는 표시가 켜진 상태이고, 이 표시가 켜져 있는 동안 `cin >>`은 아무것도 읽지 않고 바로 돌아옵니다. `cin.fail()`은 이 표시가 켜져 있으면 `true`를 돌려줍니다.

이 표시를 끄는 것이 **`cin.clear()`**입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;

    cout << "레벨 입력: ";
    cin >> level;
    cout << boolalpha;
    cout << "읽은 직후 fail(): " << cin.fail() << endl;

    cin.clear();
    cout << "clear() 뒤 fail(): " << cin.fail() << endl;

    cin >> level;
    cout << "다시 읽은 뒤 fail(): " << cin.fail() << endl;
    cout << "level: " << level << endl;
    return 0;
}
```

`abc`를 입력한 결과입니다.

**실행 결과**

```text
레벨 입력: abc
읽은 직후 fail(): true
clear() 뒤 fail(): false
다시 읽은 뒤 fail(): true
level: 0
```

- `abc`를 `int`로 읽으려다 실패해서 `fail()`이 `true`가 됐습니다.
- `cin.clear()`를 부르자 `fail()`이 `false`로 돌아왔습니다. 실패 표시가 꺼졌습니다.
- 그런데 다시 `cin >> level`을 하자 키보드를 기다리지도 않고 또 실패했습니다.

`cin.clear()`는 실패 표시만 끕니다. 읽지 못한 글자 `abc`는 입력 버퍼에 그대로 남아 있습니다. 05-2에서 확인했듯이 `cin >>`은 버퍼에 내용이 있으면 키보드를 기다리지 않고 버퍼부터 읽습니다. 그래서 같은 `abc`를 다시 만나 똑같이 실패합니다.

```text
abc ⏎ 를 입력한 직후

  입력 버퍼:  [ a b c ⏎ ]       실패 표시: 꺼짐
                ▲
                cin >> level 이 a 를 보고 읽기를 멈춤

cin >> level 실패 뒤

  입력 버퍼:  [ a b c ⏎ ]       실패 표시: 켜짐    ← 글자는 그대로 남음

cin.clear() 뒤

  입력 버퍼:  [ a b c ⏎ ]       실패 표시: 꺼짐    ← 표시만 꺼짐

다시 cin >> level

  입력 버퍼:  [ a b c ⏎ ]       실패 표시: 켜짐    ← 같은 a 에서 또 실패
```

이 상태로 "올바른 값이 들어올 때까지 다시 묻는" 반복을 만들면 어떻게 되는지 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;

    while (true)
    {
        cout << "레벨 입력: ";
        if (cin >> level)
        {
            break;
        }
        cout << "숫자가 아닙니다. 다시 입력하세요.\n";
        cin.clear();
    }

    cout << "레벨: " << level << endl;
    return 0;
}
```

`abc`를 입력하면 다음 두 줄이 끝없이 출력됩니다. 아래는 출력의 앞부분입니다.

**실행 결과**

```text
레벨 입력: abc
숫자가 아닙니다. 다시 입력하세요.
레벨 입력: 숫자가 아닙니다. 다시 입력하세요.
레벨 입력: 숫자가 아닙니다. 다시 입력하세요.
레벨 입력: 숫자가 아닙니다. 다시 입력하세요.
레벨 입력: 숫자가 아닙니다. 다시 입력하세요.
```

회차마다 `cin.clear()`로 표시를 끄고 다시 읽지만, 버퍼의 `abc`를 또 만나 실패하고, 다시 표시를 끄고 읽는 일이 되풀이됩니다. 사용자가 새로 입력할 기회가 오지 않습니다. 이렇게 멈추지 않는 프로그램은 콘솔 창에서 `Ctrl + C`를 눌러 강제로 끝냅니다.

`Ctrl + Z`로 입력의 끝을 알려 반복이 끝난 경우에도 `cin`은 입력 실패 상태입니다. 그 뒤에 입력을 더 받으려면 마찬가지로 `cin.clear()`가 필요합니다.

| 함수 | 하는 일 |
|---|---|
| `cin.fail()` | 실패 표시가 켜져 있으면 `true` |
| `cin.clear()` | 실패 표시를 끔. 버퍼의 글자는 건드리지 않음 |

### 05-5 남은 입력 버리기 `cin.ignore()`

실패 표시를 끈 다음에는 버퍼에 남은 잘못된 글자를 버려야 합니다. 이 일을 하는 것이 **`cin.ignore()`**입니다. `ignore`는 버퍼에서 글자를 읽어서 어디에도 저장하지 않고 버립니다.

**한 글자 버리기**

괄호 안을 비우면 글자 하나를 버립니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char first = ' ';
    char second = ' ';

    cout << "두 글자 이상 입력: ";
    cin >> first;
    cin.ignore();
    cin >> second;

    cout << "first: " << first << endl;
    cout << "second: " << second << endl;
    return 0;
}
```

`ABCD`를 입력한 결과입니다.

**실행 결과**

```text
두 글자 이상 입력: ABCD
first: A
second: C
```

`first`가 `A`를 읽은 뒤 `cin.ignore()`가 `B`를 버렸고, `second`는 그다음 글자 `C`를 읽었습니다.

**줄 끝까지 버리기**

잘못된 입력은 몇 글자일지 알 수 없으므로, 그 줄 전체를 버립니다. 이때는 값 두 개를 넘깁니다.

```cpp
cin.ignore(100, '\n');
```

| 자리 | 뜻 | 위 코드의 값 |
|---|---|---|
| 첫 번째 | 최대 몇 글자까지 버릴 것인가 | 100글자 |
| 두 번째 | 어느 글자를 만나면 멈출 것인가 | 줄바꿈 문자 `'\n'` |

`ignore`는 두 조건 가운데 하나라도 채워지면 멈춥니다. 줄바꿈 문자를 만나면 그 문자까지 버리고 멈추고, 줄바꿈이 나오기 전이라도 100글자를 버렸으면 멈춥니다.

그런데 100이라는 숫자에는 근거가 없습니다. 사용자가 101글자를 넣으면 남은 글자가 다시 문제를 일으킵니다. 그래서 첫 번째 자리에는 "제한 없음"을 뜻하는 값을 넣습니다.

```cpp
cin.ignore(numeric_limits<streamsize>::max(), '\n');
```

- **`streamsize`**는 스트림에서 글자 수를 셀 때 쓰는 정수 타입입니다.
- **`numeric_limits<타입>::max()`**는 꺾쇠 안에 적은 타입이 담을 수 있는 가장 큰 값을 돌려줍니다. `#include <limits>`가 필요합니다.
- 둘을 합친 `numeric_limits<streamsize>::max()`는 "글자 수로 나타낼 수 있는 가장 큰 값"이고, `ignore`는 이 값을 받으면 글자 수를 세지 않고 줄바꿈 문자가 나올 때까지 버립니다.

이 값들이 실제로 얼마인지 출력해 봅니다.

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main()
{
    cout << "int의 최댓값: " << numeric_limits<int>::max() << endl;
    cout << "int의 최솟값: " << numeric_limits<int>::min() << endl;
    cout << "streamsize의 크기: " << sizeof(streamsize) << "바이트" << endl;
    cout << "streamsize의 최댓값: " << numeric_limits<streamsize>::max() << endl;
    return 0;
}
```

**실행 결과**

```text
int의 최댓값: 2147483647
int의 최솟값: -2147483648
streamsize의 크기: 8바이트
streamsize의 최댓값: 9223372036854775807
```

`streamsize`는 x64에서 8바이트 정수이고 최댓값은 19자리 수입니다. 한 줄에 이만큼의 글자를 입력할 수는 없으므로 사실상 "줄 끝까지"라는 뜻이 됩니다.

**`clear` 다음에 `ignore`**

05-4의 끝없이 도는 프로그램에 `ignore` 한 줄을 더합니다.

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main()
{
    int level = 0;

    while (true)
    {
        cout << "레벨 입력: ";
        if (cin >> level)
        {
            break;
        }
        cout << "숫자가 아닙니다. 다시 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }

    cout << "레벨: " << level << endl;
    return 0;
}
```

`abc`, `level 15`, `15`를 차례로 입력한 결과입니다.

**실행 결과**

```text
레벨 입력: abc
숫자가 아닙니다. 다시 입력하세요.
레벨 입력: level 15
숫자가 아닙니다. 다시 입력하세요.
레벨 입력: 15
레벨: 15
```

```text
abc ⏎ 입력, cin >> level 실패

  입력 버퍼:  [ a b c ⏎ ]       실패 표시: 켜짐

cin.clear() 뒤

  입력 버퍼:  [ a b c ⏎ ]       실패 표시: 꺼짐

cin.ignore(numeric_limits<streamsize>::max(), '\n') 뒤

  입력 버퍼:  [ ]               실패 표시: 꺼짐    ← 줄바꿈까지 모두 버림

다시 cin >> level

  버퍼가 비었으므로 키보드 입력을 기다림
```

- 두 번째 입력 `level 15`는 줄 안에 숫자가 있지만 맨 앞이 글자라서 실패합니다. `ignore`가 줄 전체를 버리므로 뒤의 `15`도 함께 버려집니다.
- 순서는 반드시 `clear` 다음에 `ignore`입니다. 실패 표시가 켜져 있는 동안에는 `ignore`도 `cin >>`처럼 아무 일도 하지 않고 돌아오기 때문입니다.

05-4의 보너스 점수 프로그램도 같은 두 줄로 고칩니다.

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main()
{
    int score = 0;
    int sum = 0;

    cout << "점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.\n";
    while (cin >> score)
    {
        sum += score;
    }
    cout << "합계: " << sum << endl;

    cin.clear();
    cin.ignore(numeric_limits<streamsize>::max(), '\n');

    int bonus = 0;
    cout << "보너스 점수: ";
    cin >> bonus;
    cout << "최종 점수: " << sum + bonus << endl;
    return 0;
}
```

`80`, `90`, `q`를 입력하고, 이어서 `10`을 입력한 결과입니다.

**실행 결과**

```text
점수를 입력하세요. 끝내려면 숫자가 아닌 글자를 입력합니다.
80
90
q
합계: 170
보너스 점수: 10
최종 점수: 180
```

이번에는 `보너스 점수: ` 뒤에서 프로그램이 입력을 기다렸고, `10`이 더해졌습니다.

**C에서는 이렇게 다뤘습니다**

입력 버퍼에 남은 글자가 다음 입력을 방해하는 문제는 C에도 있었습니다. `scanf("%d", &n);` 뒤에 `scanf("%c", &c);`를 쓰면 버퍼에 남은 줄바꿈 문자가 읽혔고, 형식 문자열을 `" %c"`로 써서 공백 문자를 건너뛰게 했습니다. C++에서는 남은 글자를 `cin.ignore`로 직접 버립니다.

| 상황 | C | C++ |
|---|---|---|
| 읽기 실패를 아는 방법 | `scanf`가 돌려준 개수 | `cin >> x`의 참과 거짓, `cin.fail()` |
| 실패한 뒤의 상태 | 따로 없음 | 입력 실패 상태. `cin.clear()`로 풀어야 함 |
| 버퍼에 남은 글자 | `" %c"`의 공백으로 건너뜀 | `cin.ignore(개수, '\n')`로 버림 |

| 호출 | 버리는 범위 |
|---|---|
| `cin.ignore()` | 글자 하나 |
| `cin.ignore(100, '\n')` | 줄바꿈 문자까지, 많아도 100글자 |
| `cin.ignore(numeric_limits<streamsize>::max(), '\n')` | 줄바꿈 문자까지 전부 |

### 05-6 입력 검증 루프

메뉴 번호처럼 정해진 범위의 수만 받아야 할 때는 두 가지를 함께 검사합니다. 숫자가 맞는지, 그리고 범위 안인지입니다. 둘 중 하나라도 틀리면 안내하고 다시 묻습니다. 이 반복을 **입력 검증 루프**라고 합니다.

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main()
{
    int choice = 0;

    while (true)
    {
        cout << "1. 공격  2. 방어  3. 도망\n";
        cout << "선택: ";
        if (cin >> choice && choice >= 1 && choice <= 3)
        {
            break;
        }
        cout << "1에서 3 사이의 숫자를 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }

    cout << choice << "번을 골랐습니다." << endl;
    return 0;
}
```

`abc`, `7`, `2`를 차례로 입력한 결과입니다.

**실행 결과**

```text
1. 공격  2. 방어  3. 도망
선택: abc
1에서 3 사이의 숫자를 입력하세요.
1. 공격  2. 방어  3. 도망
선택: 7
1에서 3 사이의 숫자를 입력하세요.
1. 공격  2. 방어  3. 도망
선택: 2
2번을 골랐습니다.
```

반복 한 회차는 네 단계로 이루어집니다.

```text
┌─▶ ① 안내문 출력
│   ② cin >> choice 가 성공했고 값이 1 이상 3 이하인가?
│        ├─ 예  ──▶ break 로 반복을 끝냄
│        └─ 아니오
│   ③ 오류 안내 출력
│   ④ cin.clear() 로 실패 표시를 끄고, cin.ignore(...) 로 그 줄을 버림
└───── 처음으로
```

조건 `cin >> choice && choice >= 1 && choice <= 3`은 왼쪽부터 계산하고, 거짓이 나오면 거기서 멈춥니다. 읽기에 실패하면 범위 검사는 하지 않습니다.

| 입력 | `cin >> choice` | 범위 검사 | `clear`가 하는 일 | `ignore`가 버리는 것 |
|---|---|---|---|---|
| `abc` | 실패 | 하지 않음 | 실패 표시를 끔 | `abc`와 줄바꿈 |
| `7` | 성공 | 거짓 | 꺼져 있으므로 변화 없음 | 남아 있던 줄바꿈 |
| `2` | 성공 | 참 | 실행되지 않음 | 실행되지 않음 |

- `7`은 숫자이므로 읽기는 성공합니다. 실패 표시가 켜지지 않았으므로 `cin.clear()`는 아무 영향이 없습니다. 실패한 경우와 범위를 벗어난 경우를 나눠 쓰지 않고 같은 두 줄로 처리할 수 있습니다.
- `cin >> choice`는 숫자 뒤의 줄바꿈 문자를 버퍼에 남깁니다. 그래서 `7`의 경우에도 `ignore`가 버릴 것이 있고, 프로그램이 멈춰 기다리지 않습니다.
- `while (true)`는 조건이 항상 참인 반복입니다. C에서 `while (1)`로 쓰던 것을 `bool` 값으로 쓴 모양이며, 끝나는 곳은 `break` 하나뿐입니다.

**한 줄에 값이 더 있을 때**

이 패턴은 읽기에 성공하면 그 줄의 나머지를 버리지 않습니다. 질문이 두 개 이어질 때 첫 질문에 `2 50`이라고 답하면 어떻게 되는지 봅니다.

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main()
{
    int difficulty = 0;
    int potionCount = 0;

    while (true)
    {
        cout << "난이도(1-3): ";
        if (cin >> difficulty && difficulty >= 1 && difficulty <= 3)
        {
            break;
        }
        cout << "다시 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }

    while (true)
    {
        cout << "물약 개수(0-99): ";
        if (cin >> potionCount && potionCount >= 0 && potionCount <= 99)
        {
            break;
        }
        cout << "다시 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }

    cout << "난이도 " << difficulty << ", 물약 " << potionCount << "개" << endl;
    return 0;
}
```

`2 50`을 한 줄로 입력한 결과입니다.

**실행 결과**

```text
난이도(1-3): 2 50
물약 개수(0-99): 난이도 2, 물약 50개
```

첫 질문이 `2`를 읽고 남은 `50`을 두 번째 질문이 바로 가져갔습니다. 사용자는 물약 개수를 묻는 줄을 보기도 전에 답한 셈이 됩니다. 질문 하나에 한 줄만 쓰게 하려면 읽기에 성공했을 때도 그 줄의 나머지를 버립니다.

**함수로 만들기**

검증 루프는 숫자를 입력받는 곳마다 필요합니다. 같은 코드를 되풀이해 적지 않도록 최솟값과 최댓값을 받는 함수로 만듭니다. 함수를 정의하고 부르는 방법은 C와 같습니다.

```cpp
#include <iostream>
#include <limits>
using namespace std;

int ReadInt(int minValue, int maxValue)
{
    int value = 0;

    while (true)
    {
        cout << "입력(" << minValue << "-" << maxValue << "): ";
        if (cin >> value && value >= minValue && value <= maxValue)
        {
            cin.ignore(numeric_limits<streamsize>::max(), '\n');
            return value;
        }
        cout << "다시 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }
}

int main()
{
    cout << "난이도를 고르세요. 1. 쉬움  2. 보통  3. 어려움\n";
    int difficulty = ReadInt(1, 3);

    cout << "물약을 몇 개 사겠습니까?\n";
    int potionCount = ReadInt(0, 99);

    cout << "난이도 " << difficulty << ", 물약 " << potionCount << "개" << endl;
    return 0;
}
```

`2 50`, `x`, `120`, `5`를 차례로 입력한 결과입니다.

**실행 결과**

```text
난이도를 고르세요. 1. 쉬움  2. 보통  3. 어려움
입력(1-3): 2 50
물약을 몇 개 사겠습니까?
입력(0-99): x
다시 입력하세요.
입력(0-99): 120
다시 입력하세요.
입력(0-99): 5
난이도 2, 물약 5개
```

- `ReadInt(1, 3)`은 1 이상 3 이하의 정수가 들어올 때까지 돌려주지 않습니다. 부르는 쪽은 돌려받은 값이 범위 안이라고 믿고 쓸 수 있습니다.
- 읽기에 성공했을 때도 `cin.ignore`로 줄의 나머지를 버립니다. 그래서 첫 질문에 `2 50`이라고 답해도 `50`은 버려지고, 물약 개수는 새로 묻습니다.
- 반복 안에서 `return value;`를 만나면 함수가 끝나므로 반복도 함께 끝납니다. `break`가 필요 없습니다.
- 안내문의 `입력(0-99): `는 함수가 받은 범위를 그대로 보여 줍니다. 범위가 달라져도 함수는 하나면 됩니다.

검증 루프의 뼈대만 추리면 다음과 같습니다. 메뉴 번호를 입력받는 프로그램은 이 모양을 그대로 씁니다.

```cpp
while (true)
{
    // 안내문 출력
    if (cin >> value && value >= minValue && value <= maxValue)
    {
        break;
    }
    // 오류 안내 출력
    cin.clear();
    cin.ignore(numeric_limits<streamsize>::max(), '\n');
}
```

### 05-7 범위 기반 for

배열의 모든 원소를 처음부터 끝까지 한 번씩 읽는 반복은 C에서 가장 자주 쓴 반복입니다. 그때마다 인덱스 변수 `i`를 만들고, 배열 길이를 조건에 적고, `scores[i]`로 원소를 꺼냈습니다. 길이를 5 대신 6으로 잘못 적으면 배열 밖을 읽는 버그가 됐습니다.

**범위 기반 for**는 배열의 원소를 처음부터 끝까지 하나씩 변수에 넣어 주며 반복하는 `for`입니다. 인덱스도 길이도 적지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};

    cout << "인덱스 for: ";
    for (int i = 0; i < 5; i++)
    {
        cout << scores[i] << ' ';
    }
    cout << endl;

    cout << "범위 기반 for: ";
    for (int s : scores)
    {
        cout << s << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
인덱스 for: 80 95 70 100 60 
범위 기반 for: 80 95 70 100 60 
```

두 반복의 출력이 같습니다. 범위 기반 for는 괄호 안에 콜론 `:`을 두고, 왼쪽에 원소를 받을 변수를, 오른쪽에 배열을 적습니다.

```text
for (int s : scores)
     │   │    └──── 돌 대상인 배열
     │   └───────── 원소를 하나씩 받을 변수의 이름
     └───────────── 원소의 자료형
```

`for (int s : scores)`는 "`scores`의 원소 하나하나를 `s`에 담아 반복한다"고 읽습니다. 회차마다 다음 원소가 `s`에 들어가고, 마지막 원소까지 돌면 반복이 끝납니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int hps[3] = {30, 45, 80};
    int round = 0;

    for (int hp : hps)
    {
        round++;
        cout << round << "번째 반복: hp = " << hp << endl;
    }
    cout << "반복이 끝났습니다. 모두 " << round << "번 돌았습니다." << endl;
    return 0;
}
```

**실행 결과**

```text
1번째 반복: hp = 30
2번째 반복: hp = 45
3번째 반복: hp = 80
반복이 끝났습니다. 모두 3번 돌았습니다.
```

| 회차 | `hp`에 들어가는 원소 | `hp`의 값 |
|---|---|---|
| 1 | `hps[0]` | 30 |
| 2 | `hps[1]` | 45 |
| 3 | `hps[2]` | 80 |
| 끝 | 남은 원소 없음 | 반복 종료 |

길이를 적지 않아도 되는 것은 컴파일러가 선언 `int hps[3]`에서 배열의 길이를 이미 알고 있기 때문입니다. 배열의 길이를 4로 바꾸면 반복도 네 번으로 바뀌고, 반복문은 고칠 필요가 없습니다.

**합계, 최댓값, 개수 세기**

C에서 인덱스 `for`로 쓰던 배열 패턴은 원소의 값만 필요하므로 모두 범위 기반 for로 쓸 수 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int damages[6] = {15, 22, 8, 30, 15, 41};

    int total = 0;
    for (int d : damages)
    {
        total += d;
    }
    cout << "총 피해: " << total << endl;

    int best = damages[0];
    for (int d : damages)
    {
        if (d > best)
        {
            best = d;
        }
    }
    cout << "가장 큰 피해: " << best << endl;

    int critical = 0;
    for (int d : damages)
    {
        if (d >= 20)
        {
            critical++;
        }
    }
    cout << "20 이상인 공격: " << critical << "번" << endl;
    return 0;
}
```

**실행 결과**

```text
총 피해: 131
가장 큰 피해: 41
20 이상인 공격: 3번
```

- 합계는 0에서 시작해 원소를 모두 더합니다.
- 최댓값은 첫 원소 `damages[0]`으로 시작해, 더 큰 원소를 만날 때마다 바꿉니다.
- 개수 세기는 조건에 맞는 원소를 만날 때마다 1을 더합니다.

| | 인덱스 `for` | 범위 기반 for |
|---|---|---|
| 모양 | `for (int i = 0; i < 5; i++)` | `for (int s : scores)` |
| 원소를 쓰는 식 | `scores[i]` | `s` |
| 배열 길이 | 직접 적음 | 적지 않음 |
| 길이를 잘못 적을 위험 | 있음 | 없음 |
| 인덱스 | 쓸 수 있음 | 없음 |

**자주 하는 실수: 변수를 인덱스처럼 쓰기**

범위 기반 for의 변수에는 인덱스가 아니라 원소의 값이 들어 있습니다. `for (int i : scores)`라고 이름만 `i`로 지은 뒤 본문에서 `scores[i]`라고 쓰면, 첫 회차에 `scores[80]`을 읽게 됩니다. 이것은 배열 밖입니다. 혼동을 막으려면 변수 이름을 `i` 대신 `s`, `score`, `hp`처럼 원소를 뜻하는 이름으로 짓습니다.

`vector`를 범위 기반 `for`로 도는 방법은 Chapter 06에서 다룹니다.

### 05-8 범위 기반 for와 `auto`

범위 기반 for의 변수 타입은 배열의 원소 타입과 맞춰 적습니다. `double` 배열이면 `for (double r : rates)`, `char` 배열이면 `for (char g : grades)`입니다. 이 타입은 배열을 보면 정해지는 것이므로 Chapter 02의 `auto`에 맡길 수 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[3] = {80, 95, 70};
    double rates[3] = {0.25, 0.5, 1.75};
    char grades[4] = {'S', 'A', 'B', 'C'};

    for (auto s : scores)
    {
        cout << s << ' ';
    }
    cout << endl;

    for (auto r : rates)
    {
        cout << r << ' ';
    }
    cout << endl;

    for (auto g : grades)
    {
        cout << g << ' ';
    }
    cout << endl;

    for (auto r : rates)
    {
        cout << sizeof(r) << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
80 95 70 
0.25 0.5 1.75 
S A B C 
8 8 8 
```

- `for (auto s : scores)`에서 `s`는 `int`, `for (auto r : rates)`에서 `r`은 `double`, `for (auto g : grades)`에서 `g`는 `char`가 됩니다.
- 마지막 반복은 `sizeof(r)`을 출력합니다. 세 번 모두 8이므로 `r`이 `double`로 정해졌음을 확인할 수 있습니다.
- 배열의 타입을 `float`로 바꿔도 반복문은 고칠 필요가 없습니다.

타입을 직접 적으면 코드를 읽는 사람이 원소의 타입을 바로 알 수 있고, `auto`를 쓰면 배열의 타입이 바뀌어도 반복문을 고치지 않아도 됩니다. `int`, `double`처럼 짧은 타입은 직접 적어도 충분합니다. `auto`는 타입 이름이 길어지는 Chapter 06부터 자주 쓰입니다.

**문자 배열과 널 문자**

문자열로 초기화한 `char` 배열을 범위 기반 for로 돌면 예상보다 한 번 더 돕니다. 글자 대신 문자 코드를 출력해 확인합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char name[] = "Arin";
    int count = 0;

    cout << "sizeof(name): " << sizeof(name) << endl;
    for (char c : name)
    {
        cout << static_cast<int>(c) << ' ';
        count++;
    }
    cout << endl;
    cout << "반복 횟수: " << count << endl;
    return 0;
}
```

**실행 결과**

```text
sizeof(name): 5
65 114 105 110 0 
반복 횟수: 5
```

`"Arin"`은 네 글자이지만 `sizeof(name)`은 5이고 반복도 다섯 번입니다. 마지막에 출력된 0은 문자열의 끝을 알리는 널 문자 `'\0'`의 코드입니다.

```text
name:  ┌─────┬─────┬─────┬─────┬─────┐
       │ 'A' │ 'r' │ 'i' │ 'n' │ '\0'│
       └─────┴─────┴─────┴─────┴─────┘
코드:     65    114   105   110     0
```

범위 기반 for는 문자열의 길이가 아니라 배열의 칸 수만큼 돕니다. 그래서 널 문자가 든 마지막 칸도 한 번의 회차가 됩니다. `cout << name`이나 `strlen`은 널 문자 앞에서 멈추지만, 범위 기반 for는 배열 전체를 봅니다.

글자만 다루려면 널 문자를 만났을 때 `break`로 끝냅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    char name[] = "Arin";
    int length = 0;

    for (char c : name)
    {
        if (c == '\0')
        {
            break;
        }
        cout << '[' << c << ']';
        length++;
    }
    cout << endl;
    cout << "글자 수: " << length << endl;
    return 0;
}
```

**실행 결과**

```text
[A][r][i][n]
글자 수: 4
```

등급 배열 `grades`처럼 `{'S', 'A', 'B', 'C'}`로 글자를 하나씩 넣은 배열은 널 문자가 없으므로 정확히 네 번 돕니다. 널 문자는 큰따옴표 문자열로 초기화할 때만 붙습니다.

### 05-9 범위 기반 for는 복사본을 준다

범위 기반 for로 모든 점수에 10점을 더해 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};

    cout << "바꾸기 전: ";
    for (int s : scores)
    {
        cout << s << ' ';
    }
    cout << endl;

    for (int s : scores)
    {
        s += 10;
    }

    cout << "바꾼 뒤  : ";
    for (int s : scores)
    {
        cout << s << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
바꾸기 전: 80 95 70 100 60 
바꾼 뒤  : 80 95 70 100 60 
```

`s += 10;`을 다섯 번 실행했는데 배열은 그대로입니다. 반복 안에서 `s`와 배열의 첫 원소를 함께 출력해 보면 이유가 보입니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[3] = {80, 95, 70};

    for (int s : scores)
    {
        s += 10;
        cout << "s = " << s << ", scores[0] = " << scores[0] << endl;
    }
    return 0;
}
```

**실행 결과**

```text
s = 90, scores[0] = 80
s = 105, scores[0] = 80
s = 80, scores[0] = 80
```

`s`는 90, 105, 80으로 바뀌었지만 `scores[0]`은 계속 80입니다. `for (int s : scores)`의 `s`는 배열의 원소 자체가 아니라, 회차마다 원소의 값을 **복사**해서 새로 만든 변수이기 때문입니다.

```text
scores:  ┌─────┬─────┬─────┐
         │ 80  │ 95  │ 70  │
         └─────┴─────┴─────┘
            │ 1회차: 값 80을 복사
            ▼
s:       ┌─────┐   s += 10;   ┌─────┐
         │ 80  │ ───────────▶ │ 90  │   ← 바뀌는 것은 s 뿐
         └─────┘              └─────┘

scores[0] 은 80 그대로. 회차가 끝나면 s 는 사라지고,
2회차에 scores[1] 의 값 95 를 복사한 새 s 가 만들어짐.
```

함수에 값을 넘기면 매개변수가 복사본을 받아서, 함수 안에서 바꿔도 원래 변수가 바뀌지 않던 것과 같은 일입니다.

배열의 원소를 바꾸려면 인덱스 `for`로 `scores[i]`에 직접 씁니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};

    for (int i = 0; i < 5; i++)
    {
        scores[i] += 10;
    }

    cout << "바꾼 뒤: ";
    for (int s : scores)
    {
        cout << s << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
바꾼 뒤: 90 105 80 110 70 
```

| 하려는 일 | 쓸 반복문 |
|---|---|
| 원소를 읽기만 한다. 출력, 합계, 최댓값, 개수 세기 | 범위 기반 for |
| 원소를 바꾼다 | 인덱스 `for` |

복사본이라는 점은 장점이기도 합니다. 읽기만 하려던 반복에서 실수로 변수를 바꿔도 배열은 안전합니다.

원소를 직접 바꾸는 `for (int& s : scores)`는 Chapter 08에서 다룹니다.

### 05-10 중괄호 목록 돌기

범위 기반 for의 콜론 오른쪽에는 배열 대신 **중괄호 목록**을 바로 적을 수 있습니다. 값 몇 개를 차례로 처리하고 싶은데 배열 변수까지 만들 필요는 없을 때 씁니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int total = 0;
    for (int bonus : {10, 20, 50})
    {
        total += bonus;
        cout << "보너스 " << bonus << " 획득, 누적 " << total << endl;
    }

    for (const char* name : {"Slime", "Goblin", "Orc"})
    {
        cout << name << " 등장!" << endl;
    }

    for (auto rate : {0.5, 1.5, 2.5})
    {
        cout << "배율 " << rate << " 적용 피해: " << 20 * rate << endl;
    }
    return 0;
}
```

**실행 결과**

```text
보너스 10 획득, 누적 10
보너스 20 획득, 누적 30
보너스 50 획득, 누적 80
Slime 등장!
Goblin 등장!
Orc 등장!
배율 0.5 적용 피해: 10
배율 1.5 적용 피해: 30
배율 2.5 적용 피해: 50
```

- `for (int bonus : {10, 20, 50})`은 `bonus`에 10, 20, 50을 차례로 넣어 세 번 돕니다.
- `for (const char* name : {"Slime", "Goblin", "Orc"})`는 문자열 리터럴 세 개를 차례로 돕니다. 문자열 리터럴을 가리키는 변수이므로 `const char*`로 받습니다.
- `for (auto rate : {0.5, 1.5, 2.5})`처럼 `auto`도 쓸 수 있습니다. 목록의 값이 `double`이므로 `rate`는 `double`입니다.

목록은 그 반복문 안에서만 쓰이고 이름이 없습니다. 같은 값들을 다른 곳에서도 써야 한다면 배열로 만들어 이름을 붙입니다.

입력받은 값을 여러 기준과 차례로 비교할 때도 쓸 수 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int level = 0;
    cout << "레벨: ";
    cin >> level;

    for (int need : {5, 10, 20, 30})
    {
        if (level >= need)
        {
            cout << "레벨 " << need << " 장비 착용 가능" << endl;
        }
        else
        {
            cout << "레벨 " << need << " 장비 착용 불가" << endl;
        }
    }
    return 0;
}
```

`12`를 입력한 결과입니다.

**실행 결과**

```text
레벨: 12
레벨 5 장비 착용 가능
레벨 10 장비 착용 가능
레벨 20 장비 착용 불가
레벨 30 장비 착용 불가
```

**목록의 값은 한 타입으로**

목록 안의 값은 모두 같은 타입이어야 합니다. 정수와 실수를 섞으면 컴파일되지 않습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    for (auto value : {10, 2.5})
    {
        cout << value << endl;
    }
    return 0;
}
```

빌드하면 `for`가 있는 줄에서 다음 오류가 나옵니다.

```text
error C3535: 'auto &&'의 형식을 'initializer list'에서 추론할 수 없습니다.
```

`10`은 `int`이고 `2.5`는 `double`이라서 컴파일러가 목록의 타입을 하나로 정하지 못했다는 오류입니다. `{10.0, 2.5}`처럼 타입을 맞추면 해결됩니다.

### 05-11 범위 기반 for를 쓸 수 없는 경우

범위 기반 for는 "모든 원소를, 앞에서부터, 값만" 읽을 때 씁니다. 이 세 조건에서 하나라도 벗어나면 인덱스 `for`를 씁니다.

**인덱스가 필요할 때, 두 배열을 함께 돌 때**

목록에 번호를 붙이거나, 이름 배열과 HP 배열처럼 같은 위치의 원소를 함께 써야 하면 인덱스가 있어야 합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const char* names[3] = {"Slime", "Goblin", "Orc"};
    int hps[3] = {30, 45, 80};

    for (int i = 0; i < 3; i++)
    {
        cout << i + 1 << ". " << names[i] << " HP " << hps[i] << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1. Slime HP 30
2. Goblin HP 45
3. Orc HP 80
```

`names[i]`와 `hps[i]`는 같은 `i`로 묶여 있습니다. 범위 기반 for는 한 번에 한 배열만 돌 수 있으므로 이런 반복을 쓸 수 없습니다.

번호만 필요하다면 범위 기반 for 밖에 변수를 하나 두고 회차마다 늘리는 방법도 있습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const char* names[3] = {"Slime", "Goblin", "Orc"};
    int number = 1;

    for (const char* name : names)
    {
        cout << number << ". " << name << endl;
        number++;
    }
    return 0;
}
```

**실행 결과**

```text
1. Slime
2. Goblin
3. Orc
```

다만 `number`는 반복문 밖에 남고, `number++`를 빠뜨릴 수도 있습니다. 번호와 원소가 함께 필요하면 인덱스 `for`가 더 분명합니다.

**일부만 돌 때, 거꾸로 돌 때**

범위 기반 for는 언제나 첫 원소부터 마지막 원소까지 하나씩 돕니다. 앞의 몇 개만, 거꾸로, 한 칸씩 건너뛰며 도는 것은 인덱스 `for`로 합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};

    cout << "앞의 세 개: ";
    for (int i = 0; i < 3; i++)
    {
        cout << scores[i] << ' ';
    }
    cout << endl;

    cout << "거꾸로: ";
    for (int i = 4; i >= 0; i--)
    {
        cout << scores[i] << ' ';
    }
    cout << endl;

    cout << "한 칸씩 건너뛰며: ";
    for (int i = 0; i < 5; i += 2)
    {
        cout << scores[i] << ' ';
    }
    cout << endl;
    return 0;
}
```

**실행 결과**

```text
앞의 세 개: 80 95 70 
거꾸로: 60 100 70 95 80 
한 칸씩 건너뛰며: 80 70 60 
```

**2차원 배열**

2차원 배열은 행 인덱스와 열 인덱스가 모두 필요하므로 C에서 하던 대로 인덱스 `for`를 중첩합니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int tiles[2][3] = {
        {1, 0, 1},
        {0, 0, 1}
    };

    for (int y = 0; y < 2; y++)
    {
        for (int x = 0; x < 3; x++)
        {
            cout << tiles[y][x] << ' ';
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
1 0 1 
0 0 1 
```

**배열을 가리키는 포인터**

범위 기반 for는 길이를 아는 배열에만 쓸 수 있습니다. 배열의 첫 원소를 가리키는 포인터에는 쓸 수 없습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};
    int* p = scores;

    for (int s : p)
    {
        cout << s << ' ';
    }
    cout << endl;
    return 0;
}
```

빌드하면 `for (int s : p)` 줄에서 다음 오류가 나옵니다. 같은 줄에 구문 오류 C2143도 함께 표시되는데, 원인은 같습니다.

```text
error C3312: 'int *' 형식에 대해 호출 가능한 'begin' 함수를 찾을 수 없습니다.
error C3312: 'int *' 형식에 대해 호출 가능한 'end' 함수를 찾을 수 없습니다.
```

범위 기반 for는 돌 대상의 시작과 끝을 알아야 합니다. 오류 메시지의 `begin`과 `end`가 그 시작과 끝을 구하는 이름입니다. `int scores[5]`는 선언에 길이가 있어서 끝을 알 수 있지만, `int* p`는 주소 하나만 담고 있어서 원소가 몇 개인지 알 수 없습니다. 그래서 컴파일러가 끝을 구할 방법이 없다고 알립니다.

함수의 배열 매개변수도 마찬가지입니다. C에서 배운 대로 `int scores[]` 매개변수는 실제로는 포인터이므로, 함수 안에서는 범위 기반 for를 쓸 수 없고 길이를 따로 받아 인덱스 `for`로 돕니다.

```cpp
#include <iostream>
using namespace std;

void PrintScores(int scores[], int count)
{
    for (int i = 0; i < count; i++)
    {
        cout << scores[i] << ' ';
    }
    cout << endl;
}

int main()
{
    int scores[5] = {80, 95, 70, 100, 60};

    PrintScores(scores, 5);
    return 0;
}
```

**실행 결과**

```text
80 95 70 100 60 
```

| 상황 | 범위 기반 for | 대신 쓰는 것 |
|---|---|---|
| 모든 원소의 값을 읽는다 | 가능 | |
| 원소를 바꾼다 | 불가능. 복사본만 바뀜 | 인덱스 `for` |
| 번호를 붙인다, 두 배열을 함께 돈다 | 불가능 | 인덱스 `for` |
| 일부만, 거꾸로, 건너뛰며 돈다 | 불가능 | 인덱스 `for` |
| 2차원 배열을 돈다 | 쓰지 않음 | 중첩한 인덱스 `for` |
| 포인터나 배열 매개변수를 돈다 | 컴파일 오류 C3312 | 길이를 따로 받은 인덱스 `for` |

### 05-12 `bool` 플래그로 도는 루프

게임은 플레이어가 끝내기를 고를 때까지 같은 일을 되풀이합니다. C에서는 이런 반복을 `while (1)`과 `break`로 만들었습니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    int gold = 100;

    while (1)
    {
        int menu = 0;
        cout << "1. 사냥  2. 종료\n";
        cout << "선택: ";
        cin >> menu;

        switch (menu)
        {
        case 1:
            gold += 30;
            cout << "골드 " << gold << "\n";
            break;
        case 2:
            break;
        }

        if (menu == 2)
        {
            break;
        }
    }

    cout << "게임을 종료합니다." << endl;
    return 0;
}
```

`1`, `2`를 차례로 입력한 결과입니다.

**실행 결과**

```text
1. 사냥  2. 종료
선택: 1
골드 130
1. 사냥  2. 종료
선택: 2
게임을 종료합니다.
```

이 코드에는 `break`가 세 개 있고 뜻이 서로 다릅니다. `switch` 안의 `break` 두 개는 `switch`를 빠져나갈 뿐 `while`을 끝내지 못합니다. 그래서 `case 2:`에서 종료를 골라도 반복은 끝나지 않고, `switch` 아래에 `if (menu == 2)`와 세 번째 `break`를 따로 둬야 했습니다. 메뉴가 늘어나면 "어떤 번호가 종료인가"를 두 곳에서 맞춰야 합니다.

C++에서는 "계속 도는 중인가"를 `bool` 변수에 담고, 그 변수를 반복 조건으로 씁니다. 이렇게 상태를 참과 거짓으로 기억해 두는 변수를 **플래그**라고 합니다.

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main()
{
    bool isRunning = true;
    int gold = 100;

    while (isRunning)
    {
        int menu = 0;
        cout << "[마을] 골드 " << gold << "\n";
        cout << "1. 사냥  2. 여관  3. 종료\n";
        cout << "선택: ";
        if (!(cin >> menu))
        {
            cin.clear();
            cin.ignore(numeric_limits<streamsize>::max(), '\n');
        }

        switch (menu)
        {
        case 1:
            gold += 30;
            cout << "슬라임을 잡아 30골드를 얻었습니다.\n";
            break;
        case 2:
            if (gold >= 50)
            {
                gold -= 50;
                cout << "여관에서 쉬었습니다. 50골드를 냈습니다.\n";
            }
            else
            {
                cout << "골드가 부족합니다.\n";
            }
            break;
        case 3:
            isRunning = false;
            break;
        default:
            cout << "없는 메뉴입니다.\n";
            break;
        }
        cout << endl;
    }

    cout << "게임을 종료합니다. 남은 골드 " << gold << endl;
    return 0;
}
```

`1`, `2`, `9`, `3`을 차례로 입력한 결과입니다.

**실행 결과**

```text
[마을] 골드 100
1. 사냥  2. 여관  3. 종료
선택: 1
슬라임을 잡아 30골드를 얻었습니다.

[마을] 골드 130
1. 사냥  2. 여관  3. 종료
선택: 2
여관에서 쉬었습니다. 50골드를 냈습니다.

[마을] 골드 80
1. 사냥  2. 여관  3. 종료
선택: 9
없는 메뉴입니다.

[마을] 골드 80
1. 사냥  2. 여관  3. 종료
선택: 3

게임을 종료합니다. 남은 골드 80
```

- `bool isRunning = true;`로 시작하고, `while (isRunning)`은 이 값이 `true`인 동안 돕니다. `while (isRunning == true)`라고 쓸 필요는 없습니다.
- `case 3:`에서 `isRunning = false;`로 바꿉니다. 바로 뒤의 `break`는 `switch`만 빠져나가고, 회차의 남은 부분인 `cout << endl;`까지 실행한 뒤 조건 검사에서 반복이 끝납니다.
- 종료를 결정하는 코드가 `case 3:` 한 곳에만 있습니다. `switch` 아래에 종료 검사를 다시 적지 않습니다.
- 숫자가 아닌 입력이 들어오면 `clear`와 `ignore`로 복구합니다. 이때 `menu`는 0이므로 `default`로 가서 `없는 메뉴입니다.`가 출력됩니다.

플래그 이름은 `isRunning`, `isAlive`, `isFound`, `hasKey`처럼 참일 때의 뜻이 드러나게 짓습니다. 그러면 `while (isRunning)`, `if (!isFound)`가 문장처럼 읽힙니다.

**중첩 반복 빠져나가기**

`break`는 자신을 감싼 가장 안쪽 반복 하나만 끝냅니다. 2차원 맵에서 보물 `T`를 찾으면 탐색을 멈추려는 다음 코드를 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int Rows = 4;
    const int Cols = 6;
    char gameMap[Rows][Cols + 1] = {
        "......",
        "..#...",
        "....T.",
        "......"
    };
    int checked = 0;

    for (int y = 0; y < Rows; y++)
    {
        for (int x = 0; x < Cols; x++)
        {
            checked++;
            if (gameMap[y][x] == 'T')
            {
                cout << "보물 발견: " << y << "행 " << x << "열" << endl;
                break;
            }
        }
    }

    cout << "확인한 칸: " << checked << endl;
    return 0;
}
```

**실행 결과**

```text
보물 발견: 2행 4열
확인한 칸: 23
```

보물은 2행 4열에 있으므로 0행 6칸, 1행 6칸, 2행 5칸을 더한 17칸만 확인하면 됩니다. 그런데 23칸을 확인했습니다. `break`가 안쪽 `for`만 끝냈기 때문에 바깥 `for`는 3행으로 넘어가 6칸을 더 확인했습니다.

플래그를 바깥 반복의 조건에 넣으면 두 반복이 함께 끝납니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int Rows = 4;
    const int Cols = 6;
    char gameMap[Rows][Cols + 1] = {
        "......",
        "..#...",
        "....T.",
        "......"
    };
    int checked = 0;
    bool isFound = false;

    for (int y = 0; y < Rows && !isFound; y++)
    {
        for (int x = 0; x < Cols; x++)
        {
            checked++;
            if (gameMap[y][x] == 'T')
            {
                cout << "보물 발견: " << y << "행 " << x << "열" << endl;
                isFound = true;
                break;
            }
        }
    }

    cout << "확인한 칸: " << checked << endl;
    return 0;
}
```

**실행 결과**

```text
보물 발견: 2행 4열
확인한 칸: 17
```

- 보물을 찾으면 `isFound = true;`로 표시하고 `break`로 안쪽 반복을 끝냅니다.
- 바깥 반복의 조건 `y < Rows && !isFound`가 거짓이 되어 바깥 반복도 끝납니다.
- 반복이 끝난 뒤에도 `isFound`를 보면 찾았는지 못 찾았는지 알 수 있습니다.

| 방법 | 끝내는 범위 | 알맞은 곳 |
|---|---|---|
| `break` | 가장 안쪽 반복 하나. `switch` 안에서는 `switch`만 | 반복이 한 겹이고 끝나는 곳이 하나일 때 |
| `bool` 플래그 | 조건에 플래그를 넣은 모든 반복 | `switch` 안이나 중첩 반복 안에서 끝내야 할 때, 끝난 이유를 뒤에서 써야 할 때 |

### 05-13 `setw`와 중첩 반복

중첩 반복으로 표를 출력하면 자릿수가 다른 수 때문에 열이 어긋납니다. 구구단의 곱만 공백으로 띄워 출력해 봅니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    for (int i = 1; i <= 9; i++)
    {
        for (int dan = 2; dan <= 9; dan++)
        {
            cout << dan * i << ' ';
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
2 3 4 5 6 7 8 9 
4 6 8 10 12 14 16 18 
6 9 12 15 18 21 24 27 
8 12 16 20 24 28 32 36 
10 15 20 25 30 35 40 45 
12 18 24 30 36 42 48 54 
14 21 28 35 42 49 56 63 
16 24 32 40 48 56 64 72 
18 27 36 45 54 63 72 81 
```

첫 줄은 모두 한 자리 수이고 아래로 갈수록 두 자리 수가 섞여서 열이 맞지 않습니다. Chapter 01의 `setw`로 모든 칸의 폭을 같게 만들면 열이 맞습니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    cout << "   |";
    for (int dan = 2; dan <= 9; dan++)
    {
        cout << setw(3) << dan << "단";
    }
    cout << endl;

    cout << "---+";
    for (int dan = 2; dan <= 9; dan++)
    {
        cout << "-----";
    }
    cout << endl;

    for (int i = 1; i <= 9; i++)
    {
        cout << setw(2) << i << " |";
        for (int dan = 2; dan <= 9; dan++)
        {
            cout << setw(5) << dan * i;
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
   |  2단  3단  4단  5단  6단  7단  8단  9단
---+----------------------------------------
 1 |    2    3    4    5    6    7    8    9
 2 |    4    6    8   10   12   14   16   18
 3 |    6    9   12   15   18   21   24   27
 4 |    8   12   16   20   24   28   32   36
 5 |   10   15   20   25   30   35   40   45
 6 |   12   18   24   30   36   42   48   54
 7 |   14   21   28   35   42   49   56   63
 8 |   16   24   32   40   48   56   64   72
 9 |   18   27   36   45   54   63   72   81
```

- `setw`는 바로 다음에 출력하는 값 하나에만 적용됩니다. 그래서 안쪽 반복에서 값을 출력할 때마다 `setw(5)`를 다시 적습니다.
- 값은 폭 5칸 안에서 오른쪽으로 붙습니다. 한 자리 수든 두 자리 수든 칸의 오른쪽 끝이 맞습니다.
- 머리글 줄은 `setw(3) << dan << "단"`으로 출력합니다. 콘솔 창에서 한글 한 글자는 영문 두 글자 폭을 차지하므로, 숫자 3칸과 `단` 2칸을 더해 아래 줄의 5칸과 맞춥니다.
- 바깥 반복은 곱하는 수 `i`를, 안쪽 반복은 단 `dan`을 돕니다. 한 줄에 여러 단을 나란히 놓으려면 줄을 바꾸는 바깥 반복이 곱하는 수여야 합니다.

**맵 출력**

2차원 `char` 배열로 만든 맵은 한 칸이 한 글자이므로 `setw` 없이도 열이 맞습니다. 세로 5칸, 가로 8칸인 맵을 출력하고 빈 칸 `.`의 개수를 셉니다.

```cpp
#include <iostream>
using namespace std;

int main()
{
    const int Rows = 5;
    const int Cols = 8;
    char gameMap[Rows][Cols + 1] = {
        "########",
        "#P..#..#",
        "#.#...##",
        "#...#.G#",
        "########"
    };
    int floorCount = 0;

    for (int y = 0; y < Rows; y++)
    {
        for (int x = 0; x < Cols; x++)
        {
            cout << gameMap[y][x];
            if (gameMap[y][x] == '.')
            {
                floorCount++;
            }
        }
        cout << endl;
    }

    cout << "빈 칸: " << floorCount << "개" << endl;
    return 0;
}
```

**실행 결과**

```text
########
#P..#..#
#.#...##
#...#.G#
########
빈 칸: 12개
```

- 한 행은 8글자이지만 문자열로 초기화하므로 널 문자 자리까지 `Cols + 1`칸을 잡습니다.
- 바깥 반복이 행 `y`를, 안쪽 반복이 열 `x`를 돕니다. 안쪽 반복이 끝날 때마다 `endl`로 줄을 바꿉니다.
- `#`은 벽, `P`는 플레이어, `G`는 출구, `.`은 빈 칸입니다.

칸에 든 값이 숫자이고 자릿수가 서로 다르면 맵에도 `setw`가 필요합니다. 칸마다 이동 비용이 적힌 맵을 열 번호, 행 번호와 함께 출력합니다.

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    const int Rows = 3;
    const int Cols = 5;
    int costs[Rows][Cols] = {
        {1, 1, 5, 1, 1},
        {1, 12, 5, 1, 100},
        {1, 1, 1, 1, 1}
    };

    cout << "    ";
    for (int x = 0; x < Cols; x++)
    {
        cout << setw(4) << x;
    }
    cout << endl;

    for (int y = 0; y < Rows; y++)
    {
        cout << setw(3) << y << ":";
        for (int x = 0; x < Cols; x++)
        {
            cout << setw(4) << costs[y][x];
        }
        cout << endl;
    }
    return 0;
}
```

**실행 결과**

```text
       0   1   2   3   4
  0:   1   1   5   1   1
  1:   1  12   5   1 100
  2:   1   1   1   1   1
```

1, 12, 100처럼 자릿수가 달라도 `setw(4)`로 모든 칸의 오른쪽 끝이 맞습니다.

### 05-14 종합: 숫자 맞히기

컴퓨터가 고른 1부터 100 사이의 수를 정해진 횟수 안에 맞히는 게임입니다. 입력 검증 함수, `enum class`, 범위 기반 for, 플래그 반복을 함께 씁니다. `rand`, `srand`, `time`은 C에서 쓰던 그대로이고, 헤더 이름만 `<cstdlib>`, `<ctime>`으로 적습니다.

```cpp
#include <iostream>
#include <limits>
#include <cstdlib>
#include <ctime>
using namespace std;

enum class Hint { Up, Down, Correct };

int ReadInt(int minValue, int maxValue)
{
    int value = 0;

    while (true)
    {
        cout << "입력(" << minValue << "-" << maxValue << "): ";
        if (cin >> value && value >= minValue && value <= maxValue)
        {
            cin.ignore(numeric_limits<streamsize>::max(), '\n');
            return value;
        }
        cout << "다시 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }
}

Hint Compare(int guess, int answer)
{
    if (guess < answer)
    {
        return Hint::Up;
    }
    if (guess > answer)
    {
        return Hint::Down;
    }
    return Hint::Correct;
}

int main()
{
    const int MinNumber = 1;
    const int MaxNumber = 100;
    const int TryLimits[3] = {10, 7, 5};

    srand(static_cast<unsigned int>(time(NULL)));

    bool isPlaying = true;
    int games = 0;
    int wins = 0;

    cout << "=== 숫자 맞히기 ===\n";
    cout << "난이도별 기회:";
    for (int limit : TryLimits)
    {
        cout << ' ' << limit << "번";
    }
    cout << endl;

    while (isPlaying)
    {
        cout << "\n난이도를 고르세요. 1. 쉬움  2. 보통  3. 어려움\n";
        int maxTries = TryLimits[ReadInt(1, 3) - 1];
        int answer = rand() % (MaxNumber - MinNumber + 1) + MinNumber;
        int history[10] = {};
        int usedTries = 0;
        bool isCorrect = false;

        games++;
        cout << MinNumber << "부터 " << MaxNumber << " 사이의 수를 " << maxTries << "번 안에 맞히세요.\n";

        while (usedTries < maxTries && !isCorrect)
        {
            cout << "[" << usedTries + 1 << "/" << maxTries << "] ";
            int guess = ReadInt(MinNumber, MaxNumber);
            history[usedTries] = guess;
            usedTries++;

            switch (Compare(guess, answer))
            {
            case Hint::Up:
                cout << "더 큰 수입니다.\n";
                break;
            case Hint::Down:
                cout << "더 작은 수입니다.\n";
                break;
            case Hint::Correct:
                cout << usedTries << "번 만에 맞혔습니다!\n";
                isCorrect = true;
                break;
            }
        }

        if (isCorrect)
        {
            wins++;
        }
        else
        {
            cout << "기회를 모두 썼습니다. 정답은 " << answer << "입니다.\n";
        }

        cout << "입력한 수:";
        for (int i = 0; i < usedTries; i++)
        {
            cout << ' ' << history[i];
        }
        cout << endl;

        cout << "한 판 더 하시겠습니까? 1. 예  2. 아니오\n";
        if (ReadInt(1, 2) == 2)
        {
            isPlaying = false;
        }
    }

    cout << "\n" << games << "판 중 " << wins << "판을 이겼습니다." << endl;
    return 0;
}
```

난이도 `2`를 고르고 `abc`, `500`을 잘못 입력한 뒤 수를 맞히고, 한 판 더 해서 난이도 `3`으로 진행한 결과입니다. 정답은 실행할 때마다 달라집니다.

**실행 결과(한 예)**

```text
=== 숫자 맞히기 ===
난이도별 기회: 10번 7번 5번

난이도를 고르세요. 1. 쉬움  2. 보통  3. 어려움
입력(1-3): 2
1부터 100 사이의 수를 7번 안에 맞히세요.
[1/7] 입력(1-100): abc
다시 입력하세요.
입력(1-100): 500
다시 입력하세요.
입력(1-100): 50
더 큰 수입니다.
[2/7] 입력(1-100): 75
더 작은 수입니다.
[3/7] 입력(1-100): 62
더 작은 수입니다.
[4/7] 입력(1-100): 56
더 작은 수입니다.
[5/7] 입력(1-100): 53
더 큰 수입니다.
[6/7] 입력(1-100): 54
더 큰 수입니다.
[7/7] 입력(1-100): 55
7번 만에 맞혔습니다!
입력한 수: 50 75 62 56 53 54 55
한 판 더 하시겠습니까? 1. 예  2. 아니오
입력(1-2): 1

난이도를 고르세요. 1. 쉬움  2. 보통  3. 어려움
입력(1-3): 3
1부터 100 사이의 수를 5번 안에 맞히세요.
[1/5] 입력(1-100): 50
더 작은 수입니다.
[2/5] 입력(1-100): 25
더 큰 수입니다.
[3/5] 입력(1-100): 37
더 작은 수입니다.
[4/5] 입력(1-100): 31
더 작은 수입니다.
[5/5] 입력(1-100): 28
더 작은 수입니다.
기회를 모두 썼습니다. 정답은 26입니다.
입력한 수: 50 25 37 31 28
한 판 더 하시겠습니까? 1. 예  2. 아니오
입력(1-2): 2

2판 중 1판을 이겼습니다.
```

- **입력 검증**: 숫자를 받는 곳은 모두 `ReadInt`를 부릅니다. 난이도는 `ReadInt(1, 3)`, 맞힐 수는 `ReadInt(MinNumber, MaxNumber)`, 다시 하기는 `ReadInt(1, 2)`입니다. `abc`와 `500`은 함수 안에서 걸러지므로 기회가 줄지 않습니다.
- **`enum class`**: `Compare`는 비교 결과를 `Hint::Up`, `Hint::Down`, `Hint::Correct` 가운데 하나로 돌려줍니다. `switch`는 그 값에 따라 안내문을 고릅니다. 1, 0, -1 같은 숫자로 돌려주는 것보다 뜻이 분명합니다.
- **범위 기반 for**: 난이도별 기회를 담은 배열 `TryLimits`를 처음에 한 번 모두 출력합니다. 값만 읽으므로 범위 기반 for를 씁니다.
- **인덱스 `for`**: `int history[10] = {};`는 모든 칸을 0으로 초기화한 배열입니다. 입력한 수를 담는 `history`는 10칸 가운데 `usedTries`개만 채워집니다. 일부만 돌아야 하므로 인덱스 `for`를 씁니다.
- **플래그**: `isPlaying`은 바깥 반복을, `isCorrect`는 한 판의 반복을 제어합니다. 정답을 맞히면 `switch` 안에서 `isCorrect = true;`로 바꾸고, 조건 `usedTries < maxTries && !isCorrect`가 거짓이 되어 한 판이 끝납니다.
- **한 판마다 새로 만드는 변수**: `answer`, `history`, `usedTries`, `isCorrect`는 바깥 반복의 중괄호 안에서 선언했으므로 판마다 새로 만들어집니다. `games`와 `wins`는 판이 바뀌어도 이어져야 하므로 반복문 밖에 있습니다.

## 연습문제

출력 예는 콘솔 창에 보이는 모습 그대로이며, 입력한 값도 함께 보입니다. 입력 예의 `^Z`는 새 줄의 맨 앞에서 `Ctrl + Z`를 누른 자리입니다.

### 쉬움

#### 1. 1부터 N까지의 합

정수 `n`을 입력받아 1부터 `n`까지의 합을 `for`로 구해 출력하세요.

**입력 예**

```text
10
```

**출력 예**

```text
10
1부터 10까지의 합: 55
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int n = 0;
    cin >> n;

    int sum = 0;
    for (int i = 1; i <= n; i++)
    {
        sum += i;
    }

    cout << "1부터 " << n << "까지의 합: " << sum << endl;
    return 0;
}
```

`sum`은 반복이 끝난 뒤에 출력해야 하므로 `for` 밖에 선언하고 0으로 초기화합니다.

</details>

#### 2. 숫자가 아닐 때까지 더하기

정수를 계속 입력받다가 숫자가 아닌 입력을 만나면 그때까지의 합을 출력하세요. 개수는 정해져 있지 않습니다.

**입력 예**

```text
12 30 8
end
```

**출력 예**

```text
12 30 8
end
모은 골드: 50
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int gold = 0;
    int total = 0;

    while (cin >> gold)
    {
        total += gold;
    }

    cout << "모은 골드: " << total << endl;
    return 0;
}
```

`cin >> gold`가 `end`의 `e`에서 실패하면 조건이 거짓이 되어 반복이 끝납니다.

</details>

#### 3. 메뉴 번호 검증

메뉴 `1. 새 게임  2. 이어 하기  3. 설정  4. 종료`를 보여 주고, 1부터 4 사이의 수가 들어올 때까지 다시 입력받으세요. 올바른 번호가 들어오면 `N번 메뉴를 실행합니다.`를 출력합니다.

**입력 예**

```text
0
x
3
```

**출력 예**

```text
1. 새 게임  2. 이어 하기  3. 설정  4. 종료
선택: 0
1에서 4 사이의 숫자를 입력하세요.
1. 새 게임  2. 이어 하기  3. 설정  4. 종료
선택: x
1에서 4 사이의 숫자를 입력하세요.
1. 새 게임  2. 이어 하기  3. 설정  4. 종료
선택: 3
3번 메뉴를 실행합니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <limits>
using namespace std;

int main()
{
    int menu = 0;

    while (true)
    {
        cout << "1. 새 게임  2. 이어 하기  3. 설정  4. 종료\n";
        cout << "선택: ";
        if (cin >> menu && menu >= 1 && menu <= 4)
        {
            break;
        }
        cout << "1에서 4 사이의 숫자를 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }

    cout << menu << "번 메뉴를 실행합니다." << endl;
    return 0;
}
```

`0`은 읽기에는 성공하지만 범위 검사에서 거짓이 되고, `x`는 읽기부터 실패합니다. 두 경우 모두 같은 `clear`와 `ignore`로 처리합니다.

</details>

#### 4. 획득 골드 합계

배열 `int golds[4] = {120, 80, 45, 300};`의 합계를 범위 기반 for로 구해 출력하세요.

**입력 예**

없음

**출력 예**

```text
획득 골드 합계: 545
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    int golds[4] = {120, 80, 45, 300};
    int total = 0;

    for (int g : golds)
    {
        total += g;
    }

    cout << "획득 골드 합계: " << total << endl;
    return 0;
}
```

</details>

#### 5. 글자와 공백 세기

`char title[] = "Goblin Slayer";`를 범위 기반 for로 돌면서 글자 수와 공백 수를 출력하세요. 글자 수에는 공백을 포함하고 널 문자는 넣지 않습니다.

**입력 예**

없음

**출력 예**

```text
글자 수: 13
공백 수: 1
```

<details><summary>정답</summary>

```cpp
#include <iostream>
using namespace std;

int main()
{
    char title[] = "Goblin Slayer";
    int letters = 0;
    int spaces = 0;

    for (char c : title)
    {
        if (c == '\0')
        {
            break;
        }
        letters++;
        if (c == ' ')
        {
            spaces++;
        }
    }

    cout << "글자 수: " << letters << endl;
    cout << "공백 수: " << spaces << endl;
    return 0;
}
```

배열은 널 문자까지 14칸입니다. `break`가 없으면 글자 수가 14로 나옵니다.

</details>

### 보통

#### 6. 개수를 모르는 점수의 평균

점수를 숫자가 아닌 입력이 나올 때까지 입력받아 개수와 평균을 출력하세요. 평균은 소수 둘째 자리까지 출력합니다. 점수가 하나도 없으면 `입력한 점수가 없습니다.`를 출력합니다.

**입력 예 1**

```text
80 95 70 100
x
```

**출력 예 1**

```text
80 95 70 100
x
개수: 4
평균: 86.25
```

**입력 예 2**

```text
x
```

**출력 예 2**

```text
x
입력한 점수가 없습니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int score = 0;
    int sum = 0;
    int count = 0;

    while (cin >> score)
    {
        sum += score;
        count++;
    }

    if (count == 0)
    {
        cout << "입력한 점수가 없습니다." << endl;
    }
    else
    {
        cout << "개수: " << count << endl;
        cout << "평균: " << fixed << setprecision(2) << static_cast<double>(sum) / count << endl;
    }
    return 0;
}
```

개수가 0일 때 나누면 0으로 나누게 되므로 먼저 검사합니다. 정수끼리 나누지 않도록 `static_cast<double>`로 바꾼 뒤 나눕니다.

</details>

#### 7. 오른쪽으로 붙은 별 삼각형

높이를 입력받아 오른쪽으로 붙은 별 삼각형을 출력하세요. 왼쪽 공백은 공백 문자를 반복해 찍지 않고 `setw`로 만듭니다.

**입력 예**

```text
5
```

**출력 예**

```text
5
    *
   **
  ***
 ****
*****
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    int height = 0;
    cin >> height;

    for (int i = 1; i <= height; i++)
    {
        cout << setw(height - i + 1) << '*';
        for (int j = 1; j < i; j++)
        {
            cout << '*';
        }
        cout << endl;
    }
    return 0;
}
```

`i`번째 줄은 폭 `height - i + 1`칸의 오른쪽 끝에 첫 별을 찍고, 이어서 별을 `i - 1`개 더 찍습니다. 첫 별의 위치가 줄마다 한 칸씩 왼쪽으로 옮겨 갑니다.

</details>

#### 8. 은행 메뉴

잔액 1000골드로 시작하는 은행 메뉴를 만드세요. `1. 입금`, `2. 출금`, `3. 나가기`를 반복해서 보여 주고, 나가기를 고르면 최종 잔액을 출력합니다. 메뉴 번호와 금액은 모두 검증해서 받고, 금액은 1 이상 100000 이하입니다. 잔액보다 많이 찾으려 하면 `잔액이 부족합니다.`를 출력합니다. 반복은 `bool` 플래그로 제어합니다.

**입력 예**

```text
1
500
2
2000
5
2
300
3
```

**출력 예**

```text
[은행] 잔액 1000골드
1. 입금  2. 출금  3. 나가기
입력(1-3): 1
입금할 금액
입력(1-100000): 500
500골드를 맡겼습니다.

[은행] 잔액 1500골드
1. 입금  2. 출금  3. 나가기
입력(1-3): 2
출금할 금액
입력(1-100000): 2000
잔액이 부족합니다.

[은행] 잔액 1500골드
1. 입금  2. 출금  3. 나가기
입력(1-3): 5
다시 입력하세요.
입력(1-3): 2
출금할 금액
입력(1-100000): 300
300골드를 찾았습니다.

[은행] 잔액 1200골드
1. 입금  2. 출금  3. 나가기
입력(1-3): 3

최종 잔액: 1200골드
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <limits>
using namespace std;

int ReadInt(int minValue, int maxValue)
{
    int value = 0;

    while (true)
    {
        cout << "입력(" << minValue << "-" << maxValue << "): ";
        if (cin >> value && value >= minValue && value <= maxValue)
        {
            cin.ignore(numeric_limits<streamsize>::max(), '\n');
            return value;
        }
        cout << "다시 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }
}

int main()
{
    const int MaxAmount = 100000;
    bool isRunning = true;
    int balance = 1000;

    while (isRunning)
    {
        cout << "[은행] 잔액 " << balance << "골드\n";
        cout << "1. 입금  2. 출금  3. 나가기\n";
        int menu = ReadInt(1, 3);

        switch (menu)
        {
        case 1:
        {
            cout << "입금할 금액\n";
            int amount = ReadInt(1, MaxAmount);
            balance += amount;
            cout << amount << "골드를 맡겼습니다.\n";
            break;
        }
        case 2:
        {
            cout << "출금할 금액\n";
            int amount = ReadInt(1, MaxAmount);
            if (amount > balance)
            {
                cout << "잔액이 부족합니다.\n";
            }
            else
            {
                balance -= amount;
                cout << amount << "골드를 찾았습니다.\n";
            }
            break;
        }
        case 3:
            isRunning = false;
            break;
        }
        cout << endl;
    }

    cout << "최종 잔액: " << balance << "골드" << endl;
    return 0;
}
```

`case` 안에서 `amount`를 선언하므로 Chapter 04에서 다룬 대로 `case`의 본문을 중괄호로 감쌉니다. `case 3:`의 `break`는 `switch`만 빠져나가고, 반복은 `isRunning`이 `false`가 되어 끝납니다.

</details>

### 어려움

#### 9. 턴제 미니 전투

Arin과 Orc의 전투를 만드세요.

- Arin은 HP 120, 공격력 15, 물약 2개로 시작합니다. Orc는 HP 80, 공격력 12입니다.
- 턴마다 턴 번호와 두 캐릭터의 HP를 `Arin HP 120/120 | Orc HP 80/80` 형식으로 보여 주고, 행동 번호를 1부터 3 사이에서 검증해 받습니다.
- `1. 공격`은 Orc에게 15 피해를 줍니다. `2. 방어`는 이번 턴에 받는 피해를 절반으로 줄입니다. `3. 물약`은 HP를 30 회복하되 최대 HP를 넘지 않으며, 물약이 없으면 `물약이 없습니다. 턴을 넘깁니다.`를 출력합니다.
- Arin의 행동 뒤에 Orc가 살아 있으면 Orc가 공격합니다.
- 한쪽의 HP가 0이 되면 끝내고 결과를 출력합니다. HP는 0 아래로 내려가지 않습니다.

**입력 예**

```text
1
x
2
1
3
7
1
1
1
1
```

**출력 예**

```text

[1턴] Arin HP 120/120 | Orc HP 80/80
1. 공격  2. 방어  3. 물약(2개)
행동(1-3): 1
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해

[2턴] Arin HP 108/120 | Orc HP 65/80
1. 공격  2. 방어  3. 물약(2개)
행동(1-3): x
다시 입력하세요.
행동(1-3): 2
Arin이 방어 자세를 취했습니다.
Orc의 공격! Arin에게 6 피해

[3턴] Arin HP 102/120 | Orc HP 65/80
1. 공격  2. 방어  3. 물약(2개)
행동(1-3): 1
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해

[4턴] Arin HP 90/120 | Orc HP 50/80
1. 공격  2. 방어  3. 물약(2개)
행동(1-3): 3
물약을 마셨습니다. Arin HP 120/120
Orc의 공격! Arin에게 12 피해

[5턴] Arin HP 108/120 | Orc HP 50/80
1. 공격  2. 방어  3. 물약(1개)
행동(1-3): 7
다시 입력하세요.
행동(1-3): 1
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해

[6턴] Arin HP 96/120 | Orc HP 35/80
1. 공격  2. 방어  3. 물약(1개)
행동(1-3): 1
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해

[7턴] Arin HP 84/120 | Orc HP 20/80
1. 공격  2. 방어  3. 물약(1개)
행동(1-3): 1
Arin의 공격! Orc에게 15 피해
Orc의 공격! Arin에게 12 피해

[8턴] Arin HP 72/120 | Orc HP 5/80
1. 공격  2. 방어  3. 물약(1개)
행동(1-3): 1
Arin의 공격! Orc에게 15 피해

전투 종료: Arin HP 72/120 | Orc HP 0/80
8턴 만에 Arin이 이겼습니다.
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <limits>
using namespace std;

int ReadInt(int minValue, int maxValue)
{
    int value = 0;

    while (true)
    {
        cout << "행동(" << minValue << "-" << maxValue << "): ";
        if (cin >> value && value >= minValue && value <= maxValue)
        {
            cin.ignore(numeric_limits<streamsize>::max(), '\n');
            return value;
        }
        cout << "다시 입력하세요.\n";
        cin.clear();
        cin.ignore(numeric_limits<streamsize>::max(), '\n');
    }
}

int main()
{
    const int PlayerMaxHp = 120;
    const int PlayerAttack = 15;
    const int OrcMaxHp = 80;
    const int OrcAttack = 12;
    const int PotionHeal = 30;

    int playerHp = PlayerMaxHp;
    int orcHp = OrcMaxHp;
    int potions = 2;
    int turn = 0;

    while (playerHp > 0 && orcHp > 0)
    {
        turn++;
        cout << "\n[" << turn << "턴] Arin HP " << playerHp << "/" << PlayerMaxHp
             << " | Orc HP " << orcHp << "/" << OrcMaxHp << "\n";
        cout << "1. 공격  2. 방어  3. 물약(" << potions << "개)\n";
        int action = ReadInt(1, 3);
        bool isGuarding = false;

        if (action == 1)
        {
            orcHp -= PlayerAttack;
            if (orcHp < 0)
            {
                orcHp = 0;
            }
            cout << "Arin의 공격! Orc에게 " << PlayerAttack << " 피해\n";
        }
        else if (action == 2)
        {
            isGuarding = true;
            cout << "Arin이 방어 자세를 취했습니다.\n";
        }
        else if (potions > 0)
        {
            potions--;
            playerHp += PotionHeal;
            if (playerHp > PlayerMaxHp)
            {
                playerHp = PlayerMaxHp;
            }
            cout << "물약을 마셨습니다. Arin HP " << playerHp << "/" << PlayerMaxHp << "\n";
        }
        else
        {
            cout << "물약이 없습니다. 턴을 넘깁니다.\n";
        }

        if (orcHp > 0)
        {
            int damage = OrcAttack;
            if (isGuarding)
            {
                damage /= 2;
            }
            playerHp -= damage;
            if (playerHp < 0)
            {
                playerHp = 0;
            }
            cout << "Orc의 공격! Arin에게 " << damage << " 피해\n";
        }
    }

    cout << "\n전투 종료: Arin HP " << playerHp << "/" << PlayerMaxHp
         << " | Orc HP " << orcHp << "/" << OrcMaxHp << "\n";
    if (playerHp > 0)
    {
        cout << turn << "턴 만에 Arin이 이겼습니다." << endl;
    }
    else
    {
        cout << "Arin이 쓰러졌습니다." << endl;
    }
    return 0;
}
```

- 반복 조건 `playerHp > 0 && orcHp > 0`은 둘 다 살아 있는 동안만 참입니다.
- 잘못된 행동 번호 `x`와 `7`은 `ReadInt` 안에서 다시 묻기 때문에 턴이 넘어가지 않습니다.
- `isGuarding`은 턴마다 `false`로 새로 만들어지므로 방어 효과는 그 턴에만 적용됩니다.
- Orc의 공격은 `if (orcHp > 0)` 안에 있어서, 마지막 일격을 맞은 Orc는 반격하지 않습니다.

</details>

#### 10. 점수 통계와 막대 그래프

점수를 입력이 끝날 때까지 받아 통계를 출력하세요.

- 0 미만이거나 100을 넘는 값은 통계에 넣지 않고 개수만 셉니다.
- 개수, 합계, 평균, 최고, 최저를 출력합니다. 평균은 소수 첫째 자리까지 출력합니다.
- 90점 이상, 80점대, 70점대, 60점대, 60점 미만의 다섯 구간으로 나눠 구간마다 `*`를 인원수만큼 찍고 뒤에 인원수를 출력합니다.
- 올바른 점수가 하나도 없으면 `입력한 점수가 없습니다.`를 출력합니다.

**입력 예**

```text
85 92 70 100 58 77
91 63 105 88 -3 49
^Z
```

**출력 예**

```text
85 92 70 100 58 77
91 63 105 88 -3 49
^Z
개수: 10 (무시한 값 2개)
합계: 773
평균: 77.3
최고: 100, 최저: 49
90-100 | *** 3
80-89  | ** 2
70-79  | ** 2
60-69  | * 1
 0-59  | ** 2
```

<details><summary>정답</summary>

```cpp
#include <iostream>
#include <iomanip>
using namespace std;

int main()
{
    const char* labels[5] = {"90-100", "80-89 ", "70-79 ", "60-69 ", " 0-59 "};
    int buckets[5] = {};
    int score = 0;
    int count = 0;
    int sum = 0;
    int highest = 0;
    int lowest = 0;
    int ignored = 0;

    while (cin >> score)
    {
        if (score < 0 || score > 100)
        {
            ignored++;
            continue;
        }

        if (count == 0 || score > highest)
        {
            highest = score;
        }
        if (count == 0 || score < lowest)
        {
            lowest = score;
        }
        count++;
        sum += score;

        if (score >= 90)
        {
            buckets[0]++;
        }
        else if (score >= 80)
        {
            buckets[1]++;
        }
        else if (score >= 70)
        {
            buckets[2]++;
        }
        else if (score >= 60)
        {
            buckets[3]++;
        }
        else
        {
            buckets[4]++;
        }
    }

    if (count == 0)
    {
        cout << "입력한 점수가 없습니다." << endl;
        return 0;
    }

    cout << "개수: " << count << " (무시한 값 " << ignored << "개)\n";
    cout << "합계: " << sum << "\n";
    cout << "평균: " << fixed << setprecision(1) << static_cast<double>(sum) / count << "\n";
    cout << "최고: " << highest << ", 최저: " << lowest << "\n";

    for (int i = 0; i < 5; i++)
    {
        cout << labels[i] << " | ";
        for (int j = 0; j < buckets[i]; j++)
        {
            cout << '*';
        }
        cout << ' ' << buckets[i] << "\n";
    }
    return 0;
}
```

- 범위를 벗어난 `105`와 `-3`은 `continue`로 건너뛰므로 개수, 합계, 구간에 들어가지 않습니다.
- `count == 0 || score > highest`는 첫 점수일 때 왼쪽이 참이어서 그 점수가 최고와 최저의 시작값이 됩니다.
- 구간 이름 `labels`와 인원수 `buckets`는 같은 인덱스로 묶여 있으므로 인덱스 `for`로 함께 돕니다.
- 막대는 안쪽 반복이 `buckets[i]`번 돌며 `*`를 찍어 만듭니다.
- `Ctrl + Z` 대신 숫자가 아닌 글자를 입력해도 똑같이 끝납니다.

</details>

---

[<< 이전 문서](./04-condition-branch.md) / [다음 문서 >>](./06-array.md)

[상위 문서로 돌아가기](./README.md)
