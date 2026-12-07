# Chapter 22 구조체와 사용자 정의 자료형 2

## 학습 목표

- `typedef`로 기존 자료형, 구조체, 함수 포인터에 새 이름을 붙이고, 그 이름으로 변수를 선언할 수 있다.
- 구조체 안에 구조체와 배열을 넣고, `.`과 `->`를 이어 써서 안쪽 멤버에 접근할 수 있다.
- 구조체를 `=`로 통째로 복사하고, 함수에서 구조체를 반환해 여러 값을 한 번에 돌려줄 수 있다.
- `enum`으로 게임 상태에 이름을 붙이고, `switch`로 상태에 따라 다르게 동작하는 프로그램을 만들 수 있다.
- `union`의 멤버들이 같은 메모리를 나눠 쓴다는 것을 출력으로 확인하고, `enum`과 함께 써서 지금 어떤 멤버가 유효한지 기억할 수 있다.
- `sizeof`로 구조체의 크기를 확인하고, 패딩 때문에 멤버 크기의 합보다 커지는 이유를 그림으로 설명할 수 있다.

## 본문

### 22-1 구조체 복습

**구조체**는 자료형이 서로 다른 값 여러 개를 하나로 묶어 새 자료형을 만드는 문법입니다. 구조체 안의 각 칸을 **멤버**라고 합니다. 구조체 변수에서는 `.`으로, 구조체를 가리키는 포인터에서는 `->`로 멤버에 접근합니다.

```c
#include <stdio.h>

struct Monster
{
    char name[20];
    int hp;
    int attack;
};

int main(void)
{
    struct Monster slime = {"Slime", 30, 5};
    struct Monster *p = &slime;

    printf("%s HP %d 공격력 %d\n", slime.name, slime.hp, slime.attack);
    p->hp = p->hp - 10;
    printf("%s HP %d\n", p->name, slime.hp);
    return 0;
}
```

**실행 결과**

```text
Slime HP 30 공격력 5
Slime HP 20
```

`slime`은 이름, 체력, 공격력을 한 덩어리로 가진 변수입니다. `p`는 `slime`의 주소를 담고 있으므로 `p->hp`를 바꾸면 `slime.hp`가 바뀝니다. 그래서 두 번째 줄에서 `slime.hp`를 읽었는데 20이 나왔습니다.

이 코드에는 아쉬운 점이 있습니다. 변수를 만들 때마다 `struct Monster`라고 두 단어를 적어야 합니다. 또 몬스터의 위치처럼 "x와 y"라는 묶음을 멤버로 넣고 싶을 때, 상태를 "대기", "이동", "공격"처럼 이름으로 다루고 싶을 때 쓸 수 있는 문법이 아직 없습니다.

### 22-2 typedef: 자료형에 새 이름 붙이기

**`typedef`**는 이미 있는 자료형에 새 이름(별칭)을 붙이는 예약어입니다. 형식은 다음과 같습니다.

```text
typedef  기존 자료형  새 이름;

typedef  int            Score;    <- 이제 Score라고 쓰면 int와 같다
typedef  unsigned char  Byte;     <- 이제 Byte라고 쓰면 unsigned char와 같다
```

변수 선언과 모양이 같습니다. `int Score;`는 `Score`라는 변수를 만들지만, 앞에 `typedef`를 붙인 `typedef int Score;`는 `Score`라는 **자료형 이름**을 만듭니다. 이렇게 만든 이름으로 변수를 선언할 수 있습니다.

```c
#include <stdio.h>

typedef int Score;
typedef unsigned char Byte;

int main(void)
{
    Score math = 90;
    Score english = 85;
    Byte volume = 200;
    int total = math + english;

    printf("합계: %d\n", total);
    printf("볼륨: %d\n", volume);
    printf("Score 크기: %zu, int 크기: %zu\n", sizeof(Score), sizeof(int));
    printf("Byte 크기: %zu, unsigned char 크기: %zu\n", sizeof(Byte), sizeof(unsigned char));
    return 0;
}
```

**실행 결과**

```text
합계: 175
볼륨: 200
Score 크기: 4, int 크기: 4
Byte 크기: 1, unsigned char 크기: 1
```

`Score`로 만든 `math`와 `english`를 더해서 `int` 변수 `total`에 넣어도 아무 문제가 없습니다. `sizeof`로 재어 보면 `Score`와 `int`의 크기가 같고, `Byte`와 `unsigned char`의 크기가 같습니다. `typedef`는 새 자료형을 만드는 것이 아니라 **같은 자료형에 이름을 하나 더 붙이는 것**이기 때문입니다.

이름만 바뀌는데 왜 쓸까요?

- **뜻이 드러납니다.** `int math;`보다 `Score math;`가 "점수를 담는 변수"라는 것을 더 잘 알려 줍니다.
- **바꿀 곳이 한 곳입니다.** 점수가 아주 커져서 `long long`으로 바꿔야 한다면 `typedef long long Score;` 한 줄만 고치면 `Score`로 선언한 모든 변수가 함께 바뀝니다.
- **긴 자료형 이름을 짧게 씁니다.** 구조체와 함수 포인터에서 이 장점이 가장 큽니다.

`typedef`는 보통 `#include` 아래, 함수들보다 위에 적습니다. 그래야 아래의 모든 함수에서 그 이름을 쓸 수 있습니다. 새 이름은 변수 이름과 구분되도록 `Score`, `Byte`처럼 대문자로 시작하는 경우가 많습니다.

### 22-3 typedef와 구조체

구조체 변수를 선언할 때마다 `struct Point a;`, `struct Point b;`처럼 `struct`를 붙이는 것은 번거롭습니다. `typedef`로 `struct Point`에 `Point`라는 이름을 붙이면 `Point a;`만 적으면 됩니다.

구조체 정의와 `typedef`는 한 번에 적을 수 있습니다.

```text
typedef struct Point      <- 구조체 정의 시작 (태그 이름 Point)
{
    int x;
    int y;
} Point;                  <- 이 구조체에 붙일 새 이름 Point
```

`typedef`와 `Point;` 사이에 들어간 `struct Point { ... }` 전체가 "기존 자료형" 자리입니다. 즉 `typedef int Score;`의 `int` 자리에 구조체 정의를 통째로 넣은 모양입니다.

```c
#include <stdio.h>

typedef struct Point
{
    int x;
    int y;
} Point;

void print_point(Point p)
{
    printf("(%d, %d)\n", p.x, p.y);
}

int main(void)
{
    Point a = {1, 2};
    struct Point b = {3, 4};

    print_point(a);
    print_point(b);
    return 0;
}
```

**실행 결과**

```text
(1, 2)
(3, 4)
```

`a`는 새 이름 `Point`로, `b`는 원래 이름 `struct Point`로 선언했습니다. 둘은 같은 자료형이라서 `Point`를 받는 함수 `print_point`에 둘 다 넘길 수 있습니다. 매개변수 자리에도 `struct Point p` 대신 `Point p`라고 짧게 적었습니다.

구조체에 `typedef`를 붙이는 방법은 세 가지가 있고, 결과는 모두 같습니다.

| 방법 | 코드 | 특징 |
|---|---|---|
| 정의 뒤에 따로 | `struct Point { int x; int y; };`<br>`typedef struct Point Point;` | 정의와 별칭이 두 문장으로 나뉨 |
| 정의와 함께 | `typedef struct Point { int x; int y; } Point;` | 가장 많이 쓰는 모양 |
| 태그 없이 | `typedef struct { int x; int y; } Point;` | `struct Point`라는 이름은 없고 `Point`만 있음 |

태그 이름과 새 이름을 똑같이 `Point`로 지어도 됩니다. C에서는 `struct` 뒤에 오는 태그 이름과 자료형 이름을 서로 다른 곳에서 관리하기 때문에 이름이 겹치지 않습니다.

세 번째 방법처럼 태그를 생략하면 코드가 짧아져서 자주 쓰입니다.

```c
#include <stdio.h>

typedef struct
{
    int width;
    int height;
} Size;

int main(void)
{
    Size window = {800, 600};

    printf("%d x %d\n", window.width, window.height);
    printf("넓이: %d\n", window.width * window.height);
    return 0;
}
```

**실행 결과**

```text
800 x 600
넓이: 480000
```

`struct` 뒤에 태그 이름이 없으므로 이 구조체를 부를 수 있는 이름은 `Size` 하나뿐입니다. `struct Size window;`라고 쓰면 그런 구조체는 없다는 빌드 오류가 납니다.

### 22-4 typedef와 함수 포인터

`typedef`가 가장 큰 힘을 발휘하는 곳은 함수 포인터입니다. Chapter 19에서 "정수 두 개를 받아 정수를 돌려주는 함수"를 가리키는 포인터를 `int (*op)(int, int)`처럼 선언했습니다. 이 모양은 길고 읽기 어렵습니다. 특히 함수 포인터 배열이나 매개변수가 되면 괄호가 겹겹이 쌓입니다.

함수 포인터 선언 앞에 `typedef`를 붙이면, 변수 이름 자리에 있던 이름이 자료형 이름이 됩니다.

```text
int (*op)(int, int);            <- op는 함수 포인터 변수
typedef int (*Operation)(int, int);   <- Operation은 함수 포인터 자료형 이름
```

```c
#include <stdio.h>

typedef int (*Operation)(int, int);

int add(int a, int b)
{
    return a + b;
}

int multiply(int a, int b)
{
    return a * b;
}

int apply(Operation op, int a, int b)
{
    return op(a, b);
}

int main(void)
{
    Operation ops[2] = {add, multiply};
    int i;

    for (i = 0; i < 2; i++)
    {
        printf("%d\n", ops[i](3, 4));
    }
    printf("%d\n", apply(add, 10, 20));
    return 0;
}
```

**실행 결과**

```text
7
12
30
```

`ops[0]`은 `add`, `ops[1]`은 `multiply`를 가리키므로 반복문에서 3 + 4 = 7, 3 × 4 = 12가 출력됩니다. `apply(add, 10, 20)`은 매개변수 `op`로 `add`를 받아 `op(10, 20)`을 호출하므로 30입니다.

`typedef`가 없을 때와 비교하면 차이가 뚜렷합니다.

| 쓰임 | `typedef` 없이 | `typedef` 사용 |
|---|---|---|
| 변수 하나 | `int (*op)(int, int);` | `Operation op;` |
| 배열 | `int (*ops[2])(int, int);` | `Operation ops[2];` |
| 매개변수 | `int apply(int (*op)(int, int), int a, int b)` | `int apply(Operation op, int a, int b)` |

### 22-5 중첩 구조체

게임 캐릭터에는 위치가 있고, 위치는 x와 y 두 값으로 이루어집니다. 위치를 `Point` 구조체로 만들어 두었다면, 캐릭터 구조체의 멤버로 `Point`를 통째로 넣을 수 있습니다. 구조체의 멤버로 다른 구조체가 들어간 것을 **중첩 구조체**라고 합니다.

```c
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

typedef struct
{
    char name[20];
    Point pos;
    int hp;
} Player;

int main(void)
{
    Player hero = {"Hero", {3, 4}, 100};

    printf("이름: %s\n", hero.name);
    printf("위치: (%d, %d)\n", hero.pos.x, hero.pos.y);
    printf("HP: %d\n", hero.hp);

    hero.pos.x = hero.pos.x + 1;
    printf("오른쪽으로 한 칸: (%d, %d)\n", hero.pos.x, hero.pos.y);
    return 0;
}
```

**실행 결과**

```text
이름: Hero
위치: (3, 4)
HP: 100
오른쪽으로 한 칸: (4, 4)
```

`hero` 변수 하나가 메모리에서 어떤 모양인지 그리면 다음과 같습니다. `pos` 칸 안에 `Point` 하나가 통째로 들어 있습니다.

```text
hero (Player)
+-------------------------------+
| name : "Hero"                 |
| pos  (Point)                  |
|   +-----------+-----------+   |
|   |  x : 3    |  y : 4    |   |
|   +-----------+-----------+   |
| hp   : 100                    |
+-------------------------------+
```

안쪽 멤버에 가려면 `.`을 이어 붙여 바깥에서 안쪽으로 한 단계씩 들어갑니다. 식 하나하나가 어떤 자료형인지 따라가면 헷갈리지 않습니다.

| 식 | 자료형 | 뜻 |
|---|---|---|
| `hero` | `Player` | 캐릭터 전체 |
| `hero.pos` | `Point` | 캐릭터의 위치 |
| `hero.pos.x` | `int` | 위치의 x 좌표 |
| `hero.hp` | `int` | 캐릭터의 체력 |

중첩 구조체를 만들 때 지킬 점은 다음과 같습니다.

- 안쪽 구조체(`Point`)를 바깥 구조체(`Player`)보다 **위에** 정의합니다. 컴파일러는 위에서 아래로 읽으므로, `Player`를 읽는 순간 `Point`가 무엇인지 알아야 합니다.
- 초기화할 때는 안쪽 구조체 자리에 중괄호를 한 번 더 씁니다. `{"Hero", {3, 4}, 100}`에서 `{3, 4}`가 `pos`의 `x`와 `y`입니다.
- 출력할 때는 `hero.pos`를 `%d`로 출력할 수 없습니다. `hero.pos`는 정수가 아니라 구조체이므로 `hero.pos.x`, `hero.pos.y`처럼 정수 멤버까지 내려가서 출력합니다.

### 22-6 중첩 구조체를 포인터와 함수로 다루기

중첩 구조체도 포인터와 함수로 다루는 방법은 같습니다. 바깥 구조체를 포인터로 가리키면 첫 단계는 `->`, 그 안쪽은 `.`으로 들어갑니다. 또 안쪽 구조체만 떼어서 함수에 넘길 수도 있습니다.

```c
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

typedef struct
{
    char name[20];
    Point pos;
    int hp;
} Player;

void move_point(Point *p, int dx, int dy)
{
    p->x = p->x + dx;
    p->y = p->y + dy;
}

void print_player(const Player *pl)
{
    printf("%s (%d, %d) HP %d\n", pl->name, pl->pos.x, pl->pos.y, pl->hp);
}

int main(void)
{
    Player hero = {"Hero", {0, 0}, 100};
    Point flag = {5, 5};

    move_point(&hero.pos, 2, 1);
    move_point(&flag, -1, 0);
    print_player(&hero);
    printf("깃발 (%d, %d)\n", flag.x, flag.y);
    return 0;
}
```

**실행 결과**

```text
Hero (2, 1) HP 100
깃발 (4, 5)
```

`move_point`는 `Point`의 주소만 받는 함수입니다. 그래서 따로 있는 `Point` 변수 `flag`도 움직일 수 있고, `Player` 안에 들어 있는 `hero.pos`도 움직일 수 있습니다. `&hero.pos`는 `.`이 `&`보다 먼저 계산되므로 "`hero.pos`의 주소"라는 뜻이고, 자료형은 `Point *`입니다.

`print_player` 안의 식은 다음 순서로 읽습니다.

| 식 | 자료형 | 뜻 |
|---|---|---|
| `pl` | `const Player *` | 캐릭터를 가리키는 포인터 |
| `pl->pos` | `Point` | 포인터가 가리키는 캐릭터의 위치 |
| `pl->pos.x` | `int` | 그 위치의 x 좌표 |

`pl`은 포인터이므로 첫 단계는 `->`입니다. 그런데 `pl->pos`는 포인터가 아니라 `Point` 구조체 그 자체이므로 다음 단계는 `.`입니다. "왼쪽이 포인터면 `->`, 구조체면 `.`"이라는 규칙을 단계마다 적용하면 됩니다. `print_player`는 출력만 하므로 Chapter 14에서 배운 대로 `const`를 붙여 실수로 값을 바꾸지 못하게 했습니다.

### 22-7 중첩 구조체의 대입과 비교

Chapter 21에서 배운 대로, 같은 자료형의 구조체 변수끼리는 `=`로 모든 멤버를 한 번에 복사할 수 있고, `==`로 비교하면 오류 C2088이 납니다. 중첩 구조체에서도 이 규칙은 같습니다. 바깥 구조체를 대입하면 안쪽 구조체까지 통째로 복사되고, 안쪽 구조체 멤버 하나만 골라서 대입할 수도 있습니다.

```c
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

typedef struct
{
    char name[20];
    Point pos;
    int hp;
} Player;

int same_point(Point a, Point b)
{
    return a.x == b.x && a.y == b.y;
}

int main(void)
{
    Point spawn = {0, 0};
    Player hero = {"Hero", {7, 3}, 40};
    Player backup;

    backup = hero;
    hero.pos = spawn;
    hero.hp = 100;

    printf("hero: %s (%d, %d) HP %d\n", hero.name, hero.pos.x, hero.pos.y, hero.hp);
    printf("backup: %s (%d, %d) HP %d\n", backup.name, backup.pos.x, backup.pos.y, backup.hp);
    printf("hero가 시작 위치에 있는가: %d\n", same_point(hero.pos, spawn));
    printf("backup이 시작 위치에 있는가: %d\n", same_point(backup.pos, spawn));
    return 0;
}
```

**실행 결과**

```text
hero: Hero (0, 0) HP 100
backup: Hero (7, 3) HP 40
hero가 시작 위치에 있는가: 1
backup이 시작 위치에 있는가: 0
```

`backup = hero;`는 이름 배열, 안쪽 `Point`인 `pos`, 체력까지 `hero`의 모든 바이트를 `backup`으로 복사합니다. `hero.pos = spawn;`은 `Point`끼리의 대입이라서 x와 y 두 값이 한 번에 바뀝니다. 그 뒤 `hero`를 바꿔도 `backup`은 복사해 둔 값 그대로입니다. 게임에서 캐릭터를 시작 위치로 되돌리거나, 바뀌기 전 상태를 저장해 둘 때 이렇게 씁니다.

```text
backup = hero; 직후
  hero                          backup
  +-------------------------+   +-------------------------+
  | name: "Hero"            |   | name: "Hero"            |
  | pos : x=7, y=3          |   | pos : x=7, y=3          |
  | hp  : 40                |   | hp  : 40                |
  +-------------------------+   +-------------------------+

hero.pos = spawn; hero.hp = 100; 실행 후
  +-------------------------+   +-------------------------+
  | name: "Hero"            |   | name: "Hero"            |
  | pos : x=0, y=0          |   | pos : x=7, y=3          |
  | hp  : 100               |   | hp  : 40                |
  +-------------------------+   +-------------------------+
```

두 위치가 같은지는 `hero.pos == spawn`으로 검사할 수 없으므로, 멤버를 하나씩 비교하는 `same_point`를 만들어 썼습니다. `hero.pos`는 `Point`이므로 `Point`를 받는 함수에 그대로 넘길 수 있습니다. `hero`는 (0, 0)이라 1, `backup`은 (7, 3)이라 x부터 달라서 `&&`의 결과가 0입니다.

### 22-8 구조체 안의 구조체 배열

구조체의 멤버로 배열을 넣을 수 있고, 그 배열의 칸이 구조체일 수도 있습니다. 게임의 가방(인벤토리)은 "아이템 여러 개"와 "지금 들어 있는 개수"를 함께 관리해야 하므로 이 모양이 잘 맞습니다.

```c
#include <stdio.h>

typedef struct
{
    char name[16];
    int price;
} Item;

typedef struct
{
    Item items[5];
    int count;
} Inventory;

void add_item(Inventory *inv, Item item)
{
    if (inv->count >= 5)
    {
        printf("가방이 가득 찼습니다\n");
        return;
    }
    inv->items[inv->count] = item;
    inv->count++;
}

int main(void)
{
    Inventory bag = {0};
    Item potion = {"Potion", 50};
    Item sword = {"Sword", 300};
    int i;
    int total = 0;

    add_item(&bag, potion);
    add_item(&bag, sword);
    add_item(&bag, potion);

    for (i = 0; i < bag.count; i++)
    {
        printf("%d. %s %d골드\n", i + 1, bag.items[i].name, bag.items[i].price);
        total = total + bag.items[i].price;
    }
    printf("아이템 %d개, 총 %d골드\n", bag.count, total);
    return 0;
}
```

**실행 결과**

```text
1. Potion 50골드
2. Sword 300골드
3. Potion 50골드
아이템 3개, 총 400골드
```

`Inventory bag = {0};`은 배열을 `{0}`으로 초기화하는 것과 같은 규칙입니다. 첫 멤버에 0을 넣고, 값을 적지 않은 나머지 멤버는 모두 0으로 채웁니다. 그래서 `bag.count`는 0에서 시작하고, 모든 아이템의 이름과 가격도 0으로 비워집니다.

`add_item`은 지금 개수 `inv->count`를 다음에 넣을 칸 번호로 씁니다. 처음에는 0번 칸에 넣고 개수를 1로 올리고, 다음에는 1번 칸에 넣고 2로 올립니다. `inv->items[inv->count] = item;`은 구조체 대입이라서 아이템의 이름과 가격이 한 번에 복사됩니다.

```text
bag (Inventory)
+---------------------------------------------------------------+
| items                                                         |
|  [0]            [1]            [2]            [3]    [4]      |
|  +----------+   +----------+   +----------+   +----+ +----+   |
|  | Potion   |   | Sword    |   | Potion   |   | 빈 | | 빈 |   |
|  | 50       |   | 300      |   | 50       |   |    | |    |   |
|  +----------+   +----------+   +----------+   +----+ +----+   |
| count : 3                                                     |
+---------------------------------------------------------------+
```

`bag.items[i].name`처럼 긴 식은 왼쪽부터 한 단계씩 읽습니다.

| 식 | 자료형 | 뜻 |
|---|---|---|
| `bag` | `Inventory` | 가방 전체 |
| `bag.items` | `Item` 배열 | 아이템 5칸 |
| `bag.items[i]` | `Item` | i번 칸의 아이템 |
| `bag.items[i].name` | `char` 배열 (문자열) | 그 아이템의 이름 |
| `inv->items[inv->count]` | `Item` | 포인터 `inv`가 가리키는 가방의 다음 빈 칸 |

### 22-9 구조체를 반환하는 함수

함수의 반환형 자리에 구조체 자료형을 적으면 구조체를 통째로 돌려줄 수 있습니다. 좌표 두 개를 만드는 함수와 더하는 함수를 만들어 봅니다.

```c
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

Point make_point(int x, int y)
{
    Point p;
    p.x = x;
    p.y = y;
    return p;
}

Point add_points(Point a, Point b)
{
    Point result;
    result.x = a.x + b.x;
    result.y = a.y + b.y;
    return result;
}

int main(void)
{
    Point start = make_point(2, 3);
    Point velocity = make_point(1, -1);
    Point next = add_points(start, velocity);
    Point after_two = add_points(next, velocity);

    printf("start (%d, %d)\n", start.x, start.y);
    printf("next (%d, %d)\n", next.x, next.y);
    printf("두 번 이동 (%d, %d)\n", after_two.x, after_two.y);
    return 0;
}
```

**실행 결과**

```text
start (2, 3)
next (3, 2)
두 번 이동 (4, 1)
```

`make_point(2, 3)`은 지역 변수 `p`를 만들어 x에 2, y에 3을 넣고 `return p;`로 돌려줍니다. `next`는 (2 + 1, 3 + (-1)) = (3, 2)이고, 한 번 더 더한 `after_two`는 (4, 1)입니다.

`p`는 지역 변수라서 함수가 끝나면 사라집니다. 그런데도 결과가 올바른 이유는 `return p;`가 `p`의 **값을 복사해서** 돌려주기 때문입니다. `int`를 돌려줄 때 값이 복사되는 것과 같습니다.

```text
make_point 안                    main
+---------------+               +-------------------+
| p : x=2, y=3  | --- 복사 ---> | start : x=2, y=3  |
+---------------+               +-------------------+
 함수가 끝나면 p는 사라짐          복사본은 main에 남음
```

Chapter 14에서 지역 변수의 **주소**는 돌려주면 안 된다고 했습니다. 주소를 돌려주면 이미 사라진 칸을 가리키게 되기 때문입니다. 구조체 **값**을 돌려주는 것은 복사본이 넘어오므로 안전합니다.

구조체 반환은 함수가 결과를 여러 개 내야 할 때 특히 쓸모 있습니다. 함수는 `return`으로 값을 하나만 돌려줄 수 있지만, 그 하나가 구조체라면 안에 여러 값을 담을 수 있습니다.

```c
#include <stdio.h>

typedef struct
{
    int min;
    int max;
    int sum;
} Stats;

Stats get_stats(const int *a, int n)
{
    Stats s;
    int i;

    s.min = a[0];
    s.max = a[0];
    s.sum = 0;
    for (i = 0; i < n; i++)
    {
        if (a[i] < s.min)
        {
            s.min = a[i];
        }
        if (a[i] > s.max)
        {
            s.max = a[i];
        }
        s.sum = s.sum + a[i];
    }
    return s;
}

int main(void)
{
    int scores[5] = {70, 95, 82, 60, 88};
    Stats st = get_stats(scores, 5);

    printf("최소 %d, 최대 %d, 합계 %d\n", st.min, st.max, st.sum);
    printf("평균 %.1f\n", st.sum / 5.0);
    return 0;
}
```

**실행 결과**

```text
최소 60, 최대 95, 합계 395
평균 79.0
```

70 + 95 + 82 + 60 + 88 = 395이고, 395를 5.0으로 나누면 79.0입니다. 최솟값, 최댓값, 합계 세 가지를 `Stats` 하나에 담아 한 번에 돌려받았습니다.

같은 일을 Chapter 14의 방법인 포인터 매개변수로 할 수도 있습니다. 두 방법을 비교하면 다음과 같습니다.

| | 포인터 매개변수 | 구조체 반환 |
|---|---|---|
| 함수 모양 | `void get_stats(const int *a, int n, int *min, int *max, int *sum)` | `Stats get_stats(const int *a, int n)` |
| 호출 | `get_stats(scores, 5, &mn, &mx, &sm);` | `Stats st = get_stats(scores, 5);` |
| 장점 | 복사가 없음 | 호출이 짧고, 결과가 한 변수에 묶임 |

구조체를 반환할 때는 구조체 전체가 복사됩니다. `Stats`처럼 작은 구조체는 문제가 없지만, 멤버가 아주 많은 큰 구조체라면 복사하는 데 시간이 걸리므로 포인터로 넘겨서 함수 안에서 채우는 편이 낫습니다.

### 22-10 열거형 enum

게임 캐릭터의 상태를 숫자로 관리한다고 해 봅니다. 0은 대기, 1은 이동, 2는 점프라고 정하고 다음처럼 씁니다.

```text
int state = 2;          // 0: 대기, 1: 이동, 2: 점프
if (state == 2) ...     // 2가 무엇이었지?
```

코드만 봐서는 2가 무슨 뜻인지 알 수 없어서 주석을 계속 찾아봐야 합니다. 점프를 3으로 바꾸기로 하면 코드에 흩어진 2를 하나하나 찾아 고쳐야 하고, 점프가 아닌 다른 뜻의 2까지 잘못 고칠 위험도 있습니다. 이렇게 뜻을 알 수 없이 코드에 박혀 있는 숫자를 **매직 넘버**라고 합니다.

**열거형**은 서로 관련된 정수 상수들에 이름을 붙여 하나의 자료형으로 묶는 문법입니다. 예약어 **`enum`**으로 만들고, 중괄호 안에 쉼표로 구분해 나열한 이름 하나하나를 **열거 상수**라고 합니다.

```c
#include <stdio.h>

enum State
{
    STATE_IDLE,
    STATE_MOVE,
    STATE_JUMP
};

int main(void)
{
    enum State st = STATE_JUMP;

    printf("STATE_IDLE = %d\n", STATE_IDLE);
    printf("STATE_MOVE = %d\n", STATE_MOVE);
    printf("STATE_JUMP = %d\n", STATE_JUMP);

    if (st == STATE_JUMP)
    {
        printf("점프 중\n");
    }
    return 0;
}
```

**실행 결과**

```text
STATE_IDLE = 0
STATE_MOVE = 1
STATE_JUMP = 2
점프 중
```

열거 상수는 따로 값을 정하지 않으면 첫 번째가 0이고, 그다음부터 1씩 커집니다. 그래서 `STATE_IDLE`은 0, `STATE_MOVE`는 1, `STATE_JUMP`는 2입니다. 열거 상수는 정수이므로 `%d`로 출력할 수 있습니다.

`enum State`는 구조체의 `struct Monster`처럼 새 자료형 이름이고, `st`는 그 자료형의 변수입니다. `if (st == STATE_JUMP)`는 `if (state == 2)`와 똑같이 동작하지만, 읽는 사람은 "점프 상태인지 검사한다"는 것을 바로 알 수 있습니다.

```text
enum State
+--------------+-----+
| STATE_IDLE   |  0  |
| STATE_MOVE   |  1  |
| STATE_JUMP   |  2  |
+--------------+-----+
이름으로 쓰고, 컴파일러가 숫자로 바꾼다
```

열거 상수의 이름은 변수 이름과 같은 규칙을 따르며, 보통 상수임이 드러나도록 모두 대문자로 씁니다. 또 한 프로그램 안에서 서로 다른 열거형이라도 같은 이름의 열거 상수를 가질 수 없습니다. 캐릭터 상태에도 `IDLE`, 몬스터 상태에도 `IDLE`이 있으면 이름이 겹쳐 빌드 오류가 납니다. 그래서 `STATE_IDLE`처럼 열거형마다 앞에 붙이는 말을 정해 둡니다.

### 22-11 열거 상수의 값 정하기

열거 상수에 `= 값`을 붙이면 그 값을 직접 정할 수 있습니다. 값을 정하지 않은 열거 상수는 바로 앞 상수보다 1 큰 값이 됩니다.

```c
#include <stdio.h>

enum Rank
{
    RANK_BRONZE = 1,
    RANK_SILVER,
    RANK_GOLD,
    RANK_MASTER = 10,
    RANK_CHALLENGER
};

int main(void)
{
    enum Rank my_rank = RANK_MASTER;

    printf("BRONZE: %d\n", RANK_BRONZE);
    printf("SILVER: %d\n", RANK_SILVER);
    printf("GOLD: %d\n", RANK_GOLD);
    printf("MASTER: %d\n", RANK_MASTER);
    printf("CHALLENGER: %d\n", RANK_CHALLENGER);

    if (my_rank > RANK_GOLD)
    {
        printf("골드보다 높은 등급입니다\n");
    }
    return 0;
}
```

**실행 결과**

```text
BRONZE: 1
SILVER: 2
GOLD: 3
MASTER: 10
CHALLENGER: 11
골드보다 높은 등급입니다
```

값이 정해지는 과정은 다음과 같습니다.

| 열거 상수 | 적은 값 | 정해지는 값 | 이유 |
|---|---|---|---|
| `RANK_BRONZE` | `= 1` | 1 | 직접 정함 |
| `RANK_SILVER` | 없음 | 2 | 앞(1)보다 1 큼 |
| `RANK_GOLD` | 없음 | 3 | 앞(2)보다 1 큼 |
| `RANK_MASTER` | `= 10` | 10 | 직접 정함 |
| `RANK_CHALLENGER` | 없음 | 11 | 앞(10)보다 1 큼 |

열거 상수는 정수이므로 `>`, `<` 같은 비교도 할 수 있습니다. 등급이 낮은 것부터 높은 것 순서로 값을 정해 두었기 때문에 `my_rank > RANK_GOLD`는 "골드보다 높은 등급인가"라는 뜻이 됩니다. 10 > 3이므로 참입니다.

### 22-12 enum으로 게임 상태 다루기

`enum`에도 `typedef`를 붙일 수 있습니다. 구조체와 똑같이 `typedef enum { ... } 새이름;` 모양으로 쓰면 `enum`을 매번 적지 않아도 됩니다.

열거형은 `switch`와 함께 쓸 때 가장 빛납니다. `case` 뒤에 숫자 대신 열거 상수를 적으면 각 상태에서 하는 일이 이름으로 드러납니다.

```c
#include <stdio.h>

typedef enum
{
    GAME_TITLE,
    GAME_PLAYING,
    GAME_PAUSED,
    GAME_OVER
} GameState;

void print_state(GameState s)
{
    switch (s)
    {
    case GAME_TITLE:
        printf("타이틀 화면\n");
        break;
    case GAME_PLAYING:
        printf("게임 진행 중\n");
        break;
    case GAME_PAUSED:
        printf("일시 정지\n");
        break;
    case GAME_OVER:
        printf("게임 오버\n");
        break;
    default:
        printf("알 수 없는 상태\n");
        break;
    }
}

int main(void)
{
    GameState state = GAME_TITLE;

    print_state(state);
    state = GAME_PLAYING;
    print_state(state);
    state = GAME_PAUSED;
    print_state(state);
    state = GAME_PLAYING;
    print_state(state);
    state = GAME_OVER;
    print_state(state);
    return 0;
}
```

**실행 결과**

```text
타이틀 화면
게임 진행 중
일시 정지
게임 진행 중
게임 오버
```

`GameState`는 `typedef`로 이름을 붙인 열거형입니다. `print_state`의 매개변수 자료형도 `GameState`라서, 이 함수가 게임 상태를 받는다는 것을 머리만 보고 알 수 있습니다.

실제 게임에서는 상태가 입력에 따라 바뀝니다. "지금 상태"와 "입력"을 받아 "다음 상태"를 돌려주는 함수를 만들면 규칙을 한곳에 모을 수 있습니다. 이 게임의 규칙은 다음과 같습니다.

```text
           's'                'p'
 TITLE ---------> PLAYING ---------> PAUSED
                   |    ^              |
                   |    +------'p'-----+
                   | 'x'
                   v
                  OVER
```

| 지금 상태 | 입력 | 다음 상태 |
|---|---|---|
| `GAME_TITLE` | `s` | `GAME_PLAYING` |
| `GAME_PLAYING` | `p` | `GAME_PAUSED` |
| `GAME_PLAYING` | `x` | `GAME_OVER` |
| `GAME_PAUSED` | `p` | `GAME_PLAYING` |
| 그 밖의 경우 | | 상태 그대로 |

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    GAME_TITLE,
    GAME_PLAYING,
    GAME_PAUSED,
    GAME_OVER
} GameState;

GameState next_state(GameState s, char key)
{
    switch (s)
    {
    case GAME_TITLE:
        if (key == 's')
        {
            return GAME_PLAYING;
        }
        break;
    case GAME_PLAYING:
        if (key == 'p')
        {
            return GAME_PAUSED;
        }
        if (key == 'x')
        {
            return GAME_OVER;
        }
        break;
    case GAME_PAUSED:
        if (key == 'p')
        {
            return GAME_PLAYING;
        }
        break;
    default:
        break;
    }
    return s;
}

int main(void)
{
    GameState state = GAME_TITLE;
    char key;

    while (state != GAME_OVER)
    {
        printf("상태 %d, 키 입력: ", state);
        scanf(" %c", &key);
        state = next_state(state, key);
    }
    printf("게임 오버\n");
    return 0;
}
```

**실행 결과** (s, p, p, x를 차례로 입력한 경우)

```text
상태 0, 키 입력: s
상태 1, 키 입력: p
상태 2, 키 입력: p
상태 1, 키 입력: x
게임 오버
```

처음 상태는 `GAME_TITLE`(0)입니다. `s`를 입력하면 `GAME_PLAYING`(1)이 되고, `p`로 `GAME_PAUSED`(2), 다시 `p`로 `GAME_PLAYING`(1), `x`로 `GAME_OVER`(3)가 되어 `while`의 조건이 거짓이 되므로 반복이 끝납니다. 규칙에 없는 키를 누르면 `switch`를 빠져나와 맨 아래 `return s;`가 실행되어 상태가 그대로 유지됩니다. 이처럼 정해진 상태 몇 개 사이를 입력에 따라 옮겨 다니는 구조를 **상태 기계**라고 하며, 게임의 화면 전환이나 몬스터 행동을 만들 때 자주 씁니다.

출력에 상태가 `0`, `1`처럼 숫자로 나오는 점은 아쉽습니다. 열거 상수의 이름은 컴파일하면 숫자로 바뀌므로, 열거형 변수를 `printf`로 출력하면 숫자만 나옵니다.

### 22-13 상태 개수와 이름 표

열거형의 맨 끝에 열거 상수를 하나 더 두면, 그 값은 앞에 있는 상태의 개수와 같아집니다. 0부터 시작해 1씩 커지기 때문입니다. 이 값으로 상태 이름을 담은 문자열 배열의 크기를 정하면, 상태 번호를 인덱스로 써서 이름을 꺼낼 수 있습니다.

```c
#include <stdio.h>

typedef enum
{
    GAME_TITLE,
    GAME_PLAYING,
    GAME_PAUSED,
    GAME_OVER,
    GAME_STATE_COUNT
} GameState;

const char *state_names[GAME_STATE_COUNT] = {"TITLE", "PLAYING", "PAUSED", "OVER"};

int main(void)
{
    GameState s = GAME_PAUSED;
    int i;

    printf("상태 개수: %d\n", GAME_STATE_COUNT);
    for (i = 0; i < GAME_STATE_COUNT; i++)
    {
        printf("%d: %s\n", i, state_names[i]);
    }
    printf("지금 상태: %s\n", state_names[s]);
    printf("GameState 크기: %zu\n", sizeof(GameState));
    return 0;
}
```

**실행 결과**

```text
상태 개수: 4
0: TITLE
1: PLAYING
2: PAUSED
3: OVER
지금 상태: PAUSED
GameState 크기: 4
```

`GAME_STATE_COUNT`는 다섯 번째 열거 상수라서 값이 4이고, 실제 상태 4개의 개수와 같습니다. `state_names`는 Chapter 13에서 배운 문자열 포인터 배열이며, 열거형 값과 인덱스가 짝을 이룹니다.

```text
열거 상수        값    state_names[값]
GAME_TITLE       0  -> "TITLE"
GAME_PLAYING     1  -> "PLAYING"
GAME_PAUSED      2  -> "PAUSED"
GAME_OVER        3  -> "OVER"
GAME_STATE_COUNT 4     (배열 크기, 상태가 아님)
```

새 상태를 추가할 때는 `GAME_STATE_COUNT` 바로 위에 넣고 이름 표에도 한 칸을 더하면 됩니다. 개수는 자동으로 하나 늘어나므로 반복문을 고칠 필요가 없습니다. 열거 상수는 컴파일할 때 값이 정해진 상수라서 배열 크기 자리에 쓸 수 있습니다.

마지막 줄을 보면 `GameState`의 크기는 `int`와 같은 4바이트입니다. Visual Studio에서 열거형 변수는 사실 `int` 변수입니다. 그래서 `GameState s = 7;`처럼 열거 상수에 없는 값을 넣어도 C 컴파일러는 막지 않습니다. 열거형을 `switch`로 처리할 때 `default`를 두어 예상하지 못한 값을 처리하는 이유입니다.

### 22-14 공용체 union

구조체는 멤버마다 따로 칸을 가집니다. **공용체**는 모든 멤버가 **같은 메모리 칸 하나를 함께 쓰는** 자료형입니다. 예약어 **`union`**으로 만들고, 모양은 구조체와 똑같습니다.

```c
#include <stdio.h>

union Value
{
    int i;
    float f;
};

struct Both
{
    int i;
    float f;
};

int main(void)
{
    union Value v;

    printf("union Value 크기: %zu\n", sizeof(union Value));
    printf("struct Both 크기: %zu\n", sizeof(struct Both));

    v.i = 10;
    printf("i에 10 저장, i: %d\n", v.i);

    v.f = 2.5f;
    printf("f에 2.5 저장, f: %.1f\n", v.f);
    printf("이때 i를 읽으면: %d\n", v.i);
    printf("16진수로: %x\n", v.i);
    return 0;
}
```

**실행 결과**

```text
union Value 크기: 4
struct Both 크기: 8
i에 10 저장, i: 10
f에 2.5 저장, f: 2.5
이때 i를 읽으면: 1075838976
16진수로: 40200000
```

멤버가 같은 구조체는 `int` 4바이트와 `float` 4바이트를 따로 가져서 8바이트이지만, 공용체는 4바이트뿐입니다. `i`와 `f`가 같은 4바이트에 붙은 두 개의 이름이기 때문입니다.

```text
struct Both (8바이트)                 union Value (4바이트)
바이트: 0   1   2   3   4   5   6   7     바이트: 0   1   2   3
      [     i       ][     f       ]           [  i 이자 f    ]
      서로 다른 칸                              하나의 칸
```

그래서 `v.f = 2.5f;`를 실행하면 `v.i`에 넣어 두었던 10은 지워집니다. 그 4바이트에는 이제 실수 2.5를 나타내는 비트가 들어 있습니다. 같은 비트를 `int`로 읽으면 엉뚱한 큰 수가 나옵니다.

```text
2.5f의 비트        0100 0000 0010 0000 0000 0000 0000 0000
16진수로           4    0    2    0    0    0    0    0     = 0x40200000
int로 읽으면       0x40200000 = 1075838976
```

공용체의 규칙은 다음과 같습니다.

- 공용체의 크기는 가장 큰 멤버를 담을 수 있는 크기입니다.
- 한 순간에 의미가 있는 멤버는 **마지막으로 값을 넣은 멤버 하나**입니다. 다른 멤버를 읽으면 같은 비트를 다른 자료형으로 해석한 값이 나옵니다.
- 초기화할 때 `union Value v = {10};`처럼 값을 하나 적으면 첫 번째 멤버 `i`에 들어갑니다.
- 멤버 접근은 구조체와 똑같이 `.`, 포인터라면 `->`를 씁니다. `typedef`도 똑같이 붙일 수 있습니다.

공용체는 "이 값은 정수일 수도 있고 실수일 수도 있지만 둘이 동시에 필요하지는 않다"는 경우에 메모리를 아끼려고 씁니다.

### 22-15 공용체로 같은 바이트 다르게 보기

공용체가 같은 칸을 여러 자료형으로 읽을 수 있다는 점을 이용하면, 정수 하나가 메모리에 어떤 바이트로 저장되는지 직접 볼 수 있습니다. `unsigned int` 하나와 `unsigned char` 4칸 배열을 공용체로 묶으면, 같은 4바이트를 "정수 하나"로도, "바이트 4개"로도 볼 수 있습니다.

```c
#include <stdio.h>

union IntBytes
{
    unsigned int value;
    unsigned char bytes[4];
};

int main(void)
{
    union IntBytes data;
    int i;

    data.value = 0x11223344;
    for (i = 0; i < 4; i++)
    {
        printf("bytes[%d] = %x\n", i, data.bytes[i]);
    }

    data.bytes[0] = 0xFF;
    printf("value = %x\n", data.value);
    return 0;
}
```

**실행 결과**

```text
bytes[0] = 44
bytes[1] = 33
bytes[2] = 22
bytes[3] = 11
value = 112233ff
```

`0x11223344`를 넣었는데 `bytes[0]`이 `11`이 아니라 `44`입니다. Windows PC에 쓰이는 CPU는 정수를 저장할 때 **가장 작은 자리의 바이트를 가장 앞(낮은 주소)에** 둡니다. 이런 저장 방식을 **리틀 엔디언**이라고 하며, Visual Studio로 만드는 Windows 프로그램은 모두 이 방식입니다.

```text
정수 0x11223344를 저장한 4바이트

주소 순서   bytes[0]  bytes[1]  bytes[2]  bytes[3]
값            44        33        22        11
            작은 자리 ------------------> 큰 자리
```

마지막에 `bytes[0]`만 `0xFF`로 바꾸었더니 `value`의 가장 작은 자리 바이트가 바뀌어 `112233ff`가 되었습니다. 배열 칸 하나를 바꾼 것이 정수 전체에 그대로 보입니다. 두 멤버가 같은 메모리이기 때문입니다.

### 22-16 enum과 union을 함께: 어떤 멤버가 유효한지 기억하기

공용체는 어느 멤버가 지금 유효한지 스스로 기억하지 못합니다. 그래서 공용체는 보통 **"지금 어떤 종류인지"를 나타내는 열거형 멤버**와 함께 구조체에 넣어 씁니다. 이런 모양을 **태그 붙은 공용체**라고 합니다.

게임 아이템을 예로 듭니다. 무기에는 공격력과 내구도가, 물약에는 회복량이, 골드에는 금액이 필요합니다. 한 아이템이 무기이면서 물약일 수는 없으므로, 세 정보를 공용체로 묶고 종류는 열거형으로 기록합니다.

```c
#include <stdio.h>

typedef enum
{
    ITEM_WEAPON,
    ITEM_POTION,
    ITEM_GOLD
} ItemType;

typedef struct
{
    int attack;
    int durability;
} WeaponInfo;

typedef struct
{
    ItemType type;
    char name[16];
    union
    {
        WeaponInfo weapon;
        int heal;
        int amount;
    } data;
} Item;

void print_item(const Item *it)
{
    switch (it->type)
    {
    case ITEM_WEAPON:
        printf("%s: 무기, 공격력 %d, 내구도 %d\n", it->name, it->data.weapon.attack, it->data.weapon.durability);
        break;
    case ITEM_POTION:
        printf("%s: 물약, 회복량 %d\n", it->name, it->data.heal);
        break;
    case ITEM_GOLD:
        printf("%s: 골드 %d\n", it->name, it->data.amount);
        break;
    default:
        printf("%s: 알 수 없는 아이템\n", it->name);
        break;
    }
}

int main(void)
{
    Item items[3] = {
        {ITEM_WEAPON, "Sword"},
        {ITEM_POTION, "Potion"},
        {ITEM_GOLD, "Coin"}
    };
    int i;

    items[0].data.weapon.attack = 12;
    items[0].data.weapon.durability = 30;
    items[1].data.heal = 50;
    items[2].data.amount = 500;

    for (i = 0; i < 3; i++)
    {
        print_item(&items[i]);
    }
    printf("Item 크기: %zu\n", sizeof(Item));
    return 0;
}
```

**실행 결과**

```text
Sword: 무기, 공격력 12, 내구도 30
Potion: 물약, 회복량 50
Coin: 골드 500
Item 크기: 28
```

`Item` 안의 `union { ... } data;`는 공용체 자료형을 정의하면서 곧바로 `data`라는 이름의 멤버로 만든 것입니다. 공용체에 따로 이름을 붙이지 않고 `Item` 안에서만 씁니다. 초기화에서는 종류와 이름만 적었고, 공용체 부분은 아이템마다 알맞은 멤버에 따로 값을 넣었습니다.

`print_item`은 `type`을 먼저 보고 `switch`로 갈라서, 그 종류에 맞는 공용체 멤버만 읽습니다. 무기면 `data.weapon`을, 물약이면 `data.heal`을 읽습니다. `type`이 "공용체의 어느 멤버가 유효한가"를 알려 주는 표지 역할을 합니다.

`Item` 하나의 메모리는 다음과 같습니다.

```text
바이트   0..3      4..19          20..27
       [ type ][    name     ][        data         ]
                                weapon: attack, durability (8바이트)
                                heal  : 앞 4바이트
                                amount: 앞 4바이트
```

`type` 4바이트, `name` 16바이트, 공용체 `data`는 가장 큰 멤버 `WeaponInfo`의 8바이트라서 모두 28바이트입니다. 세 정보를 공용체 없이 모두 구조체 멤버로 두었다면 `attack`, `durability`, `heal`, `amount`가 각각 4바이트씩 필요해 36바이트가 됩니다.

주의할 점은 `type`과 실제로 값을 넣은 멤버를 맞추는 일이 프로그래머의 책임이라는 것입니다. 물약인 `items[1]`에서 `items[1].data.weapon.attack`을 읽어도 오류가 나지 않고, `heal`과 같은 칸이므로 50이 나옵니다. 컴파일러는 이런 실수를 잡아 주지 않으므로 공용체 멤버는 반드시 `type`을 확인한 뒤에 읽습니다.

### 22-17 구조체의 크기와 패딩

구조체의 크기는 멤버 크기를 모두 더한 값일까요? `char` 하나와 `int` 하나를 가진 구조체로 확인합니다.

```c
#include <stdio.h>

typedef struct
{
    char grade;
    int score;
} Record;

int main(void)
{
    printf("char 크기: %zu\n", sizeof(char));
    printf("int 크기: %zu\n", sizeof(int));
    printf("Record 크기: %zu\n", sizeof(Record));
    return 0;
}
```

**실행 결과**

```text
char 크기: 1
int 크기: 4
Record 크기: 8
```

1 + 4 = 5바이트일 것 같지만 8바이트입니다. 컴파일러가 `grade`와 `score` 사이에 아무 의미 없는 빈 바이트 3개를 끼워 넣었기 때문입니다. 이 빈 바이트를 **패딩**이라고 합니다.

```text
바이트 번호   0       1       2       3       4   5   6   7
           [grade][ 패딩 ][ 패딩 ][ 패딩 ][     score     ]
```

패딩이 생기는 이유는 CPU가 메모리를 읽는 방식 때문입니다. CPU는 4바이트짜리 `int`를 주소가 4의 배수인 곳에서 읽을 때 가장 빠르게 한 번에 읽습니다. 그래서 컴파일러는 각 멤버를 자기 크기의 배수가 되는 위치에 놓습니다. 이것을 **정렬**이라고 합니다. `grade`가 0번 바이트를 쓰고 나면 다음 빈자리는 1번이지만, 1은 4의 배수가 아니므로 `score`는 4번부터 시작합니다.

Visual Studio에서 기본 자료형 멤버의 자리는 다음 규칙으로 정해집니다.

1. 각 멤버는 구조체 시작에서 **자기 크기의 배수**만큼 떨어진 위치에서 시작합니다. 사이에 남는 바이트는 패딩이 됩니다.
2. 구조체 전체 크기는 **가장 큰 멤버 크기의 배수**로 맞춥니다. 모자라면 끝에 패딩을 붙입니다.

| 자료형 | 크기 | 놓일 수 있는 위치 |
|---|---|---|
| `char` | 1 | 아무 곳 |
| `short` | 2 | 2의 배수 |
| `int`, `float` | 4 | 4의 배수 |
| `double`, `long long`, 포인터 | 8 | 8의 배수 |

규칙 2가 필요한 이유는 구조체 배열 때문입니다. `Record list[2];`에서 `list[1]`은 `list[0]` 바로 뒤에서 시작합니다. 구조체 크기가 4의 배수여야 `list[1].score`도 4의 배수 위치에 놓입니다.

패딩 때문에 구조체의 크기는 멤버 크기를 더해서 짐작하지 말고 항상 `sizeof`로 구합니다.

### 22-18 멤버 순서와 구조체 크기

멤버 종류가 같아도 **적는 순서**에 따라 패딩이 달라지고, 그래서 구조체 크기도 달라집니다.

```c
#include <stdio.h>

typedef struct
{
    char a;
    int b;
    char c;
} Loose;

typedef struct
{
    int b;
    char a;
    char c;
} Tight;

typedef struct
{
    char c;
    double d;
} WithDouble;

int main(void)
{
    printf("Loose 크기: %zu\n", sizeof(Loose));
    printf("Tight 크기: %zu\n", sizeof(Tight));
    printf("WithDouble 크기: %zu\n", sizeof(WithDouble));
    return 0;
}
```

**실행 결과**

```text
Loose 크기: 12
Tight 크기: 8
WithDouble 크기: 16
```

`Loose`와 `Tight`는 `char` 두 개와 `int` 하나로 멤버가 같은데 크기가 4바이트 차이 납니다. 패딩 규칙대로 바이트를 하나씩 배치해 보면 이유가 보입니다.

```text
Loose (12바이트)
바이트  0    1    2    3    4    5    6    7    8    9    10   11
      [ a ][패딩][패딩][패딩][        b         ][ c ][패딩][패딩][패딩]
      b는 4의 배수 위치(4)에서 시작, 전체는 4의 배수(12)로 맞춤

Tight (8바이트)
바이트  0    1    2    3    4    5    6    7
      [        b         ][ a ][ c ][패딩][패딩]
      a와 c는 아무 곳에나 놓일 수 있어 b 바로 뒤에 붙음

WithDouble (16바이트)
바이트  0    1  ...  7    8  ...  15
      [ c ][  패딩 7개  ][   d 8바이트  ]
      d는 8의 배수 위치(8)에서 시작
```

`Loose`는 `a` 뒤에 3바이트, `c` 뒤에 3바이트, 모두 6바이트를 패딩으로 버립니다. `Tight`는 큰 멤버 `b`를 앞에 두고 작은 멤버를 뒤에 모아서 패딩이 2바이트뿐입니다. `WithDouble`은 1바이트짜리 `c` 때문에 7바이트를 버립니다.

구조체 하나에서는 몇 바이트 차이지만, 몬스터 10000마리를 구조체 배열로 만들면 `Loose`는 120000바이트, `Tight`는 80000바이트로 차이가 커집니다. 그래서 멤버가 많은 구조체는 **크기가 큰 멤버부터 작은 멤버 순서로** 적는 습관을 들이면 패딩을 줄일 수 있습니다.

## 연습문제

입력이 있는 문제는 안내 문구 없이 입력받고, 출력 예와 똑같이 출력합니다.

### 쉬움

#### 1. 점수 자료형 만들기

`typedef`로 `int`에 `Score`라는 이름을 붙이세요. `Score` 변수 세 개에 점수를 입력받아 합계와 평균(소수 첫째 자리까지)을 출력합니다.

입력 예:

```text
80 90 70
```

출력 예:

```text
합계: 240
평균: 80.0
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef int Score;

int main(void)
{
    Score a, b, c;
    Score total;

    scanf("%d %d %d", &a, &b, &c);
    total = a + b + c;
    printf("합계: %d\n", total);
    printf("평균: %.1f\n", total / 3.0);
    return 0;
}
```

`Score`는 `int`와 같은 자료형이므로 `scanf`와 `printf`에서 `%d`를 그대로 씁니다. 평균은 3.0으로 나누어야 소수점이 버려지지 않습니다.

</details>

#### 2. 좌표 출력하기

`typedef struct { int x; int y; } Point;`로 자료형을 만드세요. `Point` 변수 하나에 x와 y를 입력받아 `(x, y)` 모양으로 출력합니다.

입력 예:

```text
3 7
```

출력 예:

```text
(3, 7)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

int main(void)
{
    Point p;

    scanf("%d %d", &p.x, &p.y);
    printf("(%d, %d)\n", p.x, p.y);
    return 0;
}
```

`&p.x`는 `.`이 먼저 계산되어 "`p.x`의 주소"가 됩니다.

</details>

#### 3. 사각형의 넓이

`typedef struct { int width; int height; } Rect;`로 자료형을 만들고, `Rect`를 받아 넓이를 돌려주는 함수 `int rect_area(Rect r)`를 작성하세요. 가로와 세로를 입력받아 넓이를 출력합니다.

입력 예:

```text
4 5
```

출력 예:

```text
넓이: 20
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int width;
    int height;
} Rect;

int rect_area(Rect r)
{
    return r.width * r.height;
}

int main(void)
{
    Rect r;

    scanf("%d %d", &r.width, &r.height);
    printf("넓이: %d\n", rect_area(r));
    return 0;
}
```

</details>

#### 4. 중첩 구조체 출력하기

`Point`(x, y)를 멤버 `pos`로 가진 `Player` 구조체(이름 `name[20]`, 위치 `pos`, 체력 `hp`)를 만드세요. 이름 `Knight`, 위치 (2, 5), 체력 120으로 초기화하고 세 줄로 출력합니다.

입력: 없음

출력 예:

```text
이름: Knight
위치: (2, 5)
HP: 120
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

typedef struct
{
    char name[20];
    Point pos;
    int hp;
} Player;

int main(void)
{
    Player knight = {"Knight", {2, 5}, 120};

    printf("이름: %s\n", knight.name);
    printf("위치: (%d, %d)\n", knight.pos.x, knight.pos.y);
    printf("HP: %d\n", knight.hp);
    return 0;
}
```

초기화의 `{2, 5}`가 안쪽 구조체 `pos`를 채웁니다. `Point`는 `Player`보다 위에 정의해야 합니다.

</details>

#### 5. 캐릭터 이동

4번의 `Point`와 `Player`를 쓰세요. 위치 (0, 0)에서 시작하는 캐릭터 `Hero`(체력 100)를 만들고, 이동량 dx와 dy를 입력받아 함수 `void move_point(Point *p, int dx, int dy)`로 캐릭터의 위치를 옮긴 뒤 출력합니다.

입력 예:

```text
3 -2
```

출력 예:

```text
위치: (3, -2)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

typedef struct
{
    char name[20];
    Point pos;
    int hp;
} Player;

void move_point(Point *p, int dx, int dy)
{
    p->x = p->x + dx;
    p->y = p->y + dy;
}

int main(void)
{
    Player hero = {"Hero", {0, 0}, 100};
    int dx, dy;

    scanf("%d %d", &dx, &dy);
    move_point(&hero.pos, dx, dy);
    printf("위치: (%d, %d)\n", hero.pos.x, hero.pos.y);
    return 0;
}
```

`&hero.pos`는 `Player` 안의 `Point` 멤버의 주소라서 `Point *` 매개변수에 넘길 수 있습니다.

</details>

#### 6. 몬스터 복제

`typedef struct { char name[16]; int hp; } Monster;`를 만드세요. `orc`를 이름 `Orc`, 체력 80으로 초기화하고, `clone = orc;`로 복사한 뒤 `clone`의 체력만 40으로 바꿉니다. 두 몬스터를 출력합니다.

입력: 없음

출력 예:

```text
orc: Orc 80
clone: Orc 40
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[16];
    int hp;
} Monster;

int main(void)
{
    Monster orc = {"Orc", 80};
    Monster clone;

    clone = orc;
    clone.hp = 40;
    printf("orc: %s %d\n", orc.name, orc.hp);
    printf("clone: %s %d\n", clone.name, clone.hp);
    return 0;
}
```

구조체 대입은 이름 배열까지 모두 복사합니다. `clone`과 `orc`는 다른 칸이므로 `clone.hp`를 바꿔도 `orc.hp`는 80 그대로입니다.

</details>

#### 7. 같은 위치인지 확인하기

두 `Point`가 같은 위치면 1, 아니면 0을 돌려주는 함수 `int same_point(Point a, Point b)`를 작성하세요. 두 점의 좌표 네 개를 입력받아 `같은 위치` 또는 `다른 위치`를 출력합니다.

입력 예:

```text
1 2 1 2
```

출력 예:

```text
같은 위치
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

int same_point(Point a, Point b)
{
    return a.x == b.x && a.y == b.y;
}

int main(void)
{
    Point a, b;

    scanf("%d %d %d %d", &a.x, &a.y, &b.x, &b.y);
    if (same_point(a, b))
    {
        printf("같은 위치\n");
    }
    else
    {
        printf("다른 위치\n");
    }
    return 0;
}
```

구조체끼리는 `a == b`로 비교할 수 없으므로(오류 C2088) 멤버를 하나씩 비교합니다.

</details>

#### 8. 두 점의 가운데

두 `Point`의 가운데 점을 `Point`로 돌려주는 함수 `Point midpoint(Point a, Point b)`를 작성하세요. 가운데 점의 x는 `(a.x + b.x) / 2`, y는 `(a.y + b.y) / 2`(정수 나눗셈)입니다.

입력 예:

```text
0 0 4 6
```

출력 예:

```text
(2, 3)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

Point midpoint(Point a, Point b)
{
    Point m;
    m.x = (a.x + b.x) / 2;
    m.y = (a.y + b.y) / 2;
    return m;
}

int main(void)
{
    Point a, b, m;

    scanf("%d %d %d %d", &a.x, &a.y, &b.x, &b.y);
    m = midpoint(a, b);
    printf("(%d, %d)\n", m.x, m.y);
    return 0;
}
```

`return m;`은 지역 변수 `m`의 값을 복사해 돌려주므로 함수가 끝난 뒤에도 안전합니다.

</details>

#### 9. 방향 열거형

`enum Direction`에 `DIR_UP`, `DIR_DOWN`, `DIR_LEFT`, `DIR_RIGHT`를 차례로 넣고, 각 열거 상수의 값을 출력하세요.

입력: 없음

출력 예:

```text
DIR_UP = 0
DIR_DOWN = 1
DIR_LEFT = 2
DIR_RIGHT = 3
```

<details><summary>정답</summary>

```c
#include <stdio.h>

enum Direction
{
    DIR_UP,
    DIR_DOWN,
    DIR_LEFT,
    DIR_RIGHT
};

int main(void)
{
    printf("DIR_UP = %d\n", DIR_UP);
    printf("DIR_DOWN = %d\n", DIR_DOWN);
    printf("DIR_LEFT = %d\n", DIR_LEFT);
    printf("DIR_RIGHT = %d\n", DIR_RIGHT);
    return 0;
}
```

값을 정하지 않으면 첫 열거 상수가 0이고 하나씩 1 커집니다.

</details>

#### 10. 희귀도 값 정하기

`enum Rarity`를 `RARITY_COMMON = 1`, `RARITY_RARE = 5`, `RARITY_EPIC`, `RARITY_LEGEND = 20` 순서로 만들고 각 값을 출력하세요.

입력: 없음

출력 예:

```text
COMMON = 1
RARE = 5
EPIC = 6
LEGEND = 20
```

<details><summary>정답</summary>

```c
#include <stdio.h>

enum Rarity
{
    RARITY_COMMON = 1,
    RARITY_RARE = 5,
    RARITY_EPIC,
    RARITY_LEGEND = 20
};

int main(void)
{
    printf("COMMON = %d\n", RARITY_COMMON);
    printf("RARE = %d\n", RARITY_RARE);
    printf("EPIC = %d\n", RARITY_EPIC);
    printf("LEGEND = %d\n", RARITY_LEGEND);
    return 0;
}
```

`RARITY_EPIC`은 값을 적지 않았으므로 바로 앞 `RARITY_RARE`(5)보다 1 큰 6입니다.

</details>

#### 11. 방향을 글로 출력하기

`typedef enum { DIR_UP, DIR_DOWN, DIR_LEFT, DIR_RIGHT } Direction;`을 만드세요. 정수 하나를 입력받아 `Direction` 변수에 넣고, `switch`로 `위`, `아래`, `왼쪽`, `오른쪽` 중 하나를 출력합니다. 0부터 3이 아니면 `잘못된 방향`을 출력합니다.

입력 예:

```text
2
```

출력 예:

```text
왼쪽
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    DIR_UP,
    DIR_DOWN,
    DIR_LEFT,
    DIR_RIGHT
} Direction;

int main(void)
{
    int n;
    Direction d;

    scanf("%d", &n);
    d = n;
    switch (d)
    {
    case DIR_UP:
        printf("위\n");
        break;
    case DIR_DOWN:
        printf("아래\n");
        break;
    case DIR_LEFT:
        printf("왼쪽\n");
        break;
    case DIR_RIGHT:
        printf("오른쪽\n");
        break;
    default:
        printf("잘못된 방향\n");
        break;
    }
    return 0;
}
```

열거형 변수는 `int`와 같아서 정수를 그대로 넣을 수 있습니다. 열거 상수에 없는 값은 `default`가 처리합니다.

</details>

#### 12. 날씨 이름 표

`typedef enum { WEATHER_SUNNY, WEATHER_RAINY, WEATHER_SNOWY, WEATHER_COUNT } Weather;`와 이름 표 `const char *weather_names[WEATHER_COUNT] = {"SUNNY", "RAINY", "SNOWY"};`를 만드세요. 정수를 입력받아 그 번호의 날씨 이름을 출력합니다. 범위를 벗어나면 `알 수 없음`을 출력합니다.

입력 예:

```text
1
```

출력 예:

```text
RAINY
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    WEATHER_SUNNY,
    WEATHER_RAINY,
    WEATHER_SNOWY,
    WEATHER_COUNT
} Weather;

const char *weather_names[WEATHER_COUNT] = {"SUNNY", "RAINY", "SNOWY"};

int main(void)
{
    int n;

    scanf("%d", &n);
    if (n >= 0 && n < WEATHER_COUNT)
    {
        printf("%s\n", weather_names[n]);
    }
    else
    {
        printf("알 수 없음\n");
    }
    return 0;
}
```

`WEATHER_COUNT`는 3이므로 0, 1, 2만 올바른 인덱스입니다. 범위를 검사하지 않으면 배열 밖을 읽게 됩니다.

</details>

#### 13. 공용체와 구조체의 크기

멤버가 `char c; int i; double d;`로 같은 공용체 `union Data`와 구조체 `struct Data3`를 만들고, 두 자료형의 크기를 출력하세요.

입력: 없음

출력 예:

```text
union 크기: 8
struct 크기: 16
```

<details><summary>정답</summary>

```c
#include <stdio.h>

union Data
{
    char c;
    int i;
    double d;
};

struct Data3
{
    char c;
    int i;
    double d;
};

int main(void)
{
    printf("union 크기: %zu\n", sizeof(union Data));
    printf("struct 크기: %zu\n", sizeof(struct Data3));
    return 0;
}
```

공용체는 가장 큰 멤버 `double`의 8바이트입니다. 구조체는 `c`(0번), 패딩(1번부터 3번), `i`(4번부터 7번), `d`(8번부터 15번)로 16바이트입니다.

</details>

#### 14. 공용체 멤버 덮어쓰기

`union Value { int i; float f; };`를 만드세요. `i`에 7을 넣고 출력한 다음, `f`에 1.0f를 넣고 출력하고, 마지막으로 `i`를 16진수로 출력합니다.

입력: 없음

출력 예:

```text
i: 7
f: 1.0
i를 16진수로: 3f800000
```

<details><summary>정답</summary>

```c
#include <stdio.h>

union Value
{
    int i;
    float f;
};

int main(void)
{
    union Value v;

    v.i = 7;
    printf("i: %d\n", v.i);
    v.f = 1.0f;
    printf("f: %.1f\n", v.f);
    printf("i를 16진수로: %x\n", v.i);
    return 0;
}
```

`f`에 1.0을 넣는 순간 같은 4바이트에 있던 7은 사라집니다. 실수 1.0의 비트는 16진수로 `3f800000`이고, 이 비트를 `int`로 읽어 16진수로 출력했습니다.

</details>

#### 15. 멤버 순서에 따른 크기

멤버가 `char a; char b; int c;`인 구조체 `A`와, 같은 멤버를 `char a; int c; char b;` 순서로 적은 구조체 `B`를 `typedef`로 만들고, 두 크기를 출력하세요.

입력: 없음

출력 예:

```text
A 크기: 8
B 크기: 12
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char a;
    char b;
    int c;
} A;

typedef struct
{
    char a;
    int c;
    char b;
} B;

int main(void)
{
    printf("A 크기: %zu\n", sizeof(A));
    printf("B 크기: %zu\n", sizeof(B));
    return 0;
}
```

| 구조체 | 바이트 배치 | 크기 |
|---|---|---|
| `A` | `a`(0), `b`(1), 패딩(2, 3), `c`(4부터 7) | 8 |
| `B` | `a`(0), 패딩(1부터 3), `c`(4부터 7), `b`(8), 패딩(9부터 11) | 12 |

`B`는 전체 크기를 가장 큰 멤버 `int`의 배수로 맞추느라 끝에도 패딩이 붙습니다.

</details>

### 보통

#### 16. 최고 점수 학생

`typedef struct { char name[20]; int score; } Student;`를 만드세요. 학생 수 n(10 이하)과 학생 n명의 이름과 점수를 입력받아 `Student` 배열에 저장하고, 점수가 가장 높은 학생과 평균(소수 둘째 자리까지)을 출력합니다. 최고 점수가 여럿이면 먼저 입력된 학생을 출력합니다.

입력 예:

```text
3
Kim 80
Lee 95
Park 88
```

출력 예:

```text
최고: Lee 95
평균: 87.67
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[20];
    int score;
} Student;

int main(void)
{
    Student list[10];
    int n, i;
    int best = 0;
    int sum = 0;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%s %d", list[i].name, &list[i].score);
        sum = sum + list[i].score;
    }
    for (i = 1; i < n; i++)
    {
        if (list[i].score > list[best].score)
        {
            best = i;
        }
    }
    printf("최고: %s %d\n", list[best].name, list[best].score);
    printf("평균: %.2f\n", (double)sum / n);
    return 0;
}
```

`list[i].name`은 배열이라서 `&` 없이 넘기고, `list[i].score`는 정수라서 `&`를 붙입니다. 최고 점수는 인덱스 `best`로 기억하고, `>`로 비교하므로 같은 점수가 나와도 먼저 입력된 학생이 남습니다. 합계 263을 3으로 나누면 87.666...이고, 소수 둘째 자리까지 반올림해 87.67입니다.

</details>

#### 17. 사각형 안의 점

왼쪽 위 꼭짓점과 오른쪽 아래 꼭짓점을 `Point`로 가진 중첩 구조체 `typedef struct { Point top_left; Point bottom_right; } Area;`를 만드세요. 점이 영역 안(경계 포함)에 있으면 1을 돌려주는 함수 `int contains(Area a, Point p)`를 작성합니다. 영역의 좌표 네 개, 점의 개수 n, 점 n개를 입력받아 점마다 `안` 또는 `밖`을 출력합니다. y는 아래로 갈수록 커집니다.

입력 예:

```text
0 0 10 5
3
3 4
11 2
10 5
```

출력 예:

```text
(3, 4): 안
(11, 2): 밖
(10, 5): 안
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int x;
    int y;
} Point;

typedef struct
{
    Point top_left;
    Point bottom_right;
} Area;

int contains(Area a, Point p)
{
    return p.x >= a.top_left.x && p.x <= a.bottom_right.x
        && p.y >= a.top_left.y && p.y <= a.bottom_right.y;
}

int main(void)
{
    Area area;
    Point p;
    int n, i;

    scanf("%d %d %d %d", &area.top_left.x, &area.top_left.y,
          &area.bottom_right.x, &area.bottom_right.y);
    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d %d", &p.x, &p.y);
        if (contains(area, p))
        {
            printf("(%d, %d): 안\n", p.x, p.y);
        }
        else
        {
            printf("(%d, %d): 밖\n", p.x, p.y);
        }
    }
    return 0;
}
```

점 (11, 2)는 x가 오른쪽 경계 10보다 커서 밖입니다. (10, 5)는 경계 위에 있고 `<=`로 비교하므로 안입니다. 긴 조건이나 긴 `scanf`는 연산자나 쉼표 뒤에서 줄을 나누어 적어도 됩니다.

</details>

#### 18. 최솟값과 최댓값의 위치

최솟값, 최솟값의 위치, 최댓값, 최댓값의 위치를 멤버로 가진 구조체 `MinMax`를 만들고, 배열과 길이를 받아 `MinMax`를 돌려주는 함수 `MinMax find_min_max(const int *a, int n)`을 작성하세요. 정수 5개를 입력받아 결과를 출력합니다. 위치는 0부터 셉니다.

입력 예:

```text
7 -2 15 3 9
```

출력 예:

```text
최소 -2 (위치 1)
최대 15 (위치 2)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int min;
    int min_index;
    int max;
    int max_index;
} MinMax;

MinMax find_min_max(const int *a, int n)
{
    MinMax r;
    int i;

    r.min = a[0];
    r.min_index = 0;
    r.max = a[0];
    r.max_index = 0;
    for (i = 1; i < n; i++)
    {
        if (a[i] < r.min)
        {
            r.min = a[i];
            r.min_index = i;
        }
        if (a[i] > r.max)
        {
            r.max = a[i];
            r.max_index = i;
        }
    }
    return r;
}

int main(void)
{
    int a[5];
    int i;
    MinMax r;

    for (i = 0; i < 5; i++)
    {
        scanf("%d", &a[i]);
    }
    r = find_min_max(a, 5);
    printf("최소 %d (위치 %d)\n", r.min, r.min_index);
    printf("최대 %d (위치 %d)\n", r.max, r.max_index);
    return 0;
}
```

결과 네 개를 포인터 매개변수 네 개로 받는 대신 구조체 하나로 돌려받았습니다.

</details>

#### 19. 가방에 아이템 넣기

`typedef struct { char name[16]; int price; } Item;`과 아이템 3칸짜리 가방 `typedef struct { Item items[3]; int count; } Inventory;`를 만드세요. 아이템을 넣는 데 성공하면 1, 가방이 가득 차서 실패하면 0을 돌려주는 함수 `int add_item(Inventory *inv, Item item)`을 작성합니다. 아이템 수 n과 아이템 n개(이름과 가격)를 입력받아 차례로 넣으면서 결과를 출력하고, 마지막에 가방 내용과 총 가격을 출력합니다.

입력 예:

```text
4
Potion 50
Sword 300
Shield 200
Bow 250
```

출력 예:

```text
Potion 추가
Sword 추가
Shield 추가
Bow 추가 실패: 가방이 가득 참
가방: Potion Sword Shield
총 550골드
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    char name[16];
    int price;
} Item;

typedef struct
{
    Item items[3];
    int count;
} Inventory;

int add_item(Inventory *inv, Item item)
{
    if (inv->count >= 3)
    {
        return 0;
    }
    inv->items[inv->count] = item;
    inv->count++;
    return 1;
}

int main(void)
{
    Inventory bag = {0};
    Item it;
    int n, i;
    int total = 0;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%s %d", it.name, &it.price);
        if (add_item(&bag, it))
        {
            printf("%s 추가\n", it.name);
        }
        else
        {
            printf("%s 추가 실패: 가방이 가득 참\n", it.name);
        }
    }
    printf("가방:");
    for (i = 0; i < bag.count; i++)
    {
        printf(" %s", bag.items[i].name);
        total = total + bag.items[i].price;
    }
    printf("\n");
    printf("총 %d골드\n", total);
    return 0;
}
```

`it` 하나를 계속 다시 입력받아도 괜찮습니다. `add_item`이 `inv->items[inv->count] = item;`으로 내용을 가방 칸에 복사해 두기 때문입니다. 총 가격은 가방에 들어간 세 개만 더해 50 + 300 + 200 = 550입니다.

</details>

#### 20. 문 상태 기계

문의 상태를 `typedef enum { DOOR_CLOSED, DOOR_OPEN, DOOR_LOCKED, DOOR_STATE_COUNT } DoorState;`로 만들고, 이름 표 `{"닫힘", "열림", "잠김"}`을 두세요. 규칙은 다음과 같습니다.

| 지금 상태 | 명령 | 다음 상태 |
|---|---|---|
| 닫힘 | `o` | 열림 |
| 닫힘 | `l` | 잠김 |
| 열림 | `c` | 닫힘 |
| 잠김 | `u` | 닫힘 |

지금 상태와 명령을 받아 다음 상태를 돌려주는 함수 `DoorState next_door(DoorState s, char cmd)`를 작성하세요. 규칙에 없는 명령이면 상태를 그대로 돌려줍니다. 문은 닫힘 상태에서 시작합니다. 명령 수 n과 명령 n개를 입력받아 명령마다 `명령: 상태`를 출력하고, 상태가 바뀌지 않았으면 뒤에 ` (무시됨)`을 붙입니다.

입력 예:

```text
5
o l c l u
```

출력 예:

```text
o: 열림
l: 열림 (무시됨)
c: 닫힘
l: 잠김
u: 닫힘
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    DOOR_CLOSED,
    DOOR_OPEN,
    DOOR_LOCKED,
    DOOR_STATE_COUNT
} DoorState;

const char *door_names[DOOR_STATE_COUNT] = {"닫힘", "열림", "잠김"};

DoorState next_door(DoorState s, char cmd)
{
    switch (s)
    {
    case DOOR_CLOSED:
        if (cmd == 'o')
        {
            return DOOR_OPEN;
        }
        if (cmd == 'l')
        {
            return DOOR_LOCKED;
        }
        break;
    case DOOR_OPEN:
        if (cmd == 'c')
        {
            return DOOR_CLOSED;
        }
        break;
    case DOOR_LOCKED:
        if (cmd == 'u')
        {
            return DOOR_CLOSED;
        }
        break;
    default:
        break;
    }
    return s;
}

int main(void)
{
    DoorState door = DOOR_CLOSED;
    DoorState next;
    char cmd;
    int n, i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf(" %c", &cmd);
        next = next_door(door, cmd);
        if (next == door)
        {
            printf("%c: %s (무시됨)\n", cmd, door_names[door]);
        }
        else
        {
            printf("%c: %s\n", cmd, door_names[next]);
        }
        door = next;
    }
    return 0;
}
```

두 번째 명령 `l`은 열림 상태에는 규칙이 없으므로 무시됩니다. `" %c"`의 앞 공백이 명령 사이의 공백과 줄바꿈을 건너뜁니다.

</details>

#### 21. 도형 넓이 합계

도형 종류 `typedef enum { SHAPE_CIRCLE, SHAPE_RECT } ShapeType;`와, 원이면 반지름, 사각형이면 가로와 세로를 담는 태그 붙은 공용체를 만드세요.

```text
typedef struct { int width; int height; } RectSize;
typedef struct
{
    ShapeType type;
    union { int radius; RectSize rect; } data;
} Shape;
```

도형의 넓이를 돌려주는 함수 `double area(const Shape *s)`를 작성합니다(원주율은 3.14). 도형 수 n(10 이하)을 입력받고, 도형마다 종류(0은 원, 1은 사각형)와 값을 입력받아 각 넓이와 합계를 소수 둘째 자리까지 출력합니다.

입력 예:

```text
3
0 2
1 3 4
0 1
```

출력 예:

```text
원 넓이: 12.56
사각형 넓이: 12.00
원 넓이: 3.14
합계: 27.70
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    SHAPE_CIRCLE,
    SHAPE_RECT
} ShapeType;

typedef struct
{
    int width;
    int height;
} RectSize;

typedef struct
{
    ShapeType type;
    union
    {
        int radius;
        RectSize rect;
    } data;
} Shape;

double area(const Shape *s)
{
    if (s->type == SHAPE_CIRCLE)
    {
        return 3.14 * s->data.radius * s->data.radius;
    }
    return s->data.rect.width * s->data.rect.height;
}

int main(void)
{
    Shape shapes[10];
    int n, i, type;
    double total = 0;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &type);
        shapes[i].type = type;
        if (shapes[i].type == SHAPE_CIRCLE)
        {
            scanf("%d", &shapes[i].data.radius);
        }
        else
        {
            scanf("%d %d", &shapes[i].data.rect.width, &shapes[i].data.rect.height);
        }
    }
    for (i = 0; i < n; i++)
    {
        if (shapes[i].type == SHAPE_CIRCLE)
        {
            printf("원 넓이: %.2f\n", area(&shapes[i]));
        }
        else
        {
            printf("사각형 넓이: %.2f\n", area(&shapes[i]));
        }
        total = total + area(&shapes[i]);
    }
    printf("합계: %.2f\n", total);
    return 0;
}
```

입력할 때도 출력할 때도 `type`을 먼저 보고 공용체의 알맞은 멤버만 씁니다. 사각형의 넓이는 정수 곱셈 결과를 `double`로 돌려주므로 12.00으로 출력됩니다. 합계는 12.56 + 12.00 + 3.14 = 27.70입니다.

</details>

#### 22. 레벨 업 함수

`typedef struct { char name[16]; int level; int max_hp; int hp; } Player;`를 만들고, 캐릭터를 받아 레벨을 1 올리고 최대 체력을 10 늘린 뒤 체력을 최대 체력으로 채운 결과를 돌려주는 함수 `Player level_up(Player p)`를 작성하세요. `hero`를 이름 `Hero`, 레벨 1, 최대 체력 100, 체력 40으로 만들고 다음 순서로 출력합니다.

1. `level_up(hero)`의 결과를 새 변수 `next`에 담고 `hero`와 `next`를 출력합니다.
2. `hero = level_up(level_up(hero));`를 실행한 뒤 `hero`를 출력합니다.

입력: 없음

출력 예:

```text
원본: Hero Lv.1 HP 40/100
결과: Hero Lv.2 HP 110/110
두 번 올린 뒤: Hero Lv.3 HP 120/120
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[16];
    int level;
    int max_hp;
    int hp;
} Player;

Player level_up(Player p)
{
    p.level++;
    p.max_hp = p.max_hp + 10;
    p.hp = p.max_hp;
    return p;
}

int main(void)
{
    Player hero = {"Hero", 1, 100, 40};
    Player next = level_up(hero);

    printf("원본: %s Lv.%d HP %d/%d\n", hero.name, hero.level, hero.hp, hero.max_hp);
    printf("결과: %s Lv.%d HP %d/%d\n", next.name, next.level, next.hp, next.max_hp);

    hero = level_up(level_up(hero));
    printf("두 번 올린 뒤: %s Lv.%d HP %d/%d\n", hero.name, hero.level, hero.hp, hero.max_hp);
    return 0;
}
```

`level_up`은 복사본 `p`를 바꿔 돌려주므로 1번에서 `hero`는 그대로입니다. 2번은 안쪽 호출이 레벨 2짜리 구조체를 돌려주고, 바깥 호출이 그것을 다시 레벨 3으로 만든 뒤 `hero`에 대입합니다.

</details>

### 어려움

#### 23. 몬스터 AI 상태 기계

몬스터의 행동 상태를 `typedef enum { AI_PATROL, AI_CHASE, AI_ATTACK, AI_STATE_COUNT } AiState;`로 만들고, 이름 표 `{"PATROL", "CHASE", "ATTACK"}`을 두세요. 몬스터는 `typedef struct { char name[16]; AiState state; int attack_count; } Monster;`입니다.

턴마다 플레이어와의 거리를 받아 다음 규칙으로 상태를 바꿉니다.

| 지금 상태 | 조건 | 다음 상태 |
|---|---|---|
| `AI_PATROL` | 거리 5 이하 | `AI_CHASE` |
| `AI_CHASE` | 거리 1 이하 | `AI_ATTACK` |
| `AI_CHASE` | 거리 8 초과 | `AI_PATROL` |
| `AI_ATTACK` | 거리 1 초과 | `AI_CHASE` |
| 그 밖의 경우 | | 그대로 |

함수 `void update_ai(Monster *m, int dist)`가 상태를 바꾸고, 바뀐 상태가 `AI_ATTACK`이면 `attack_count`를 1 늘리게 작성하세요. 몬스터 `Orc`는 `AI_PATROL`에서 시작합니다. 턴 수 n과 거리 n개를 입력받아 턴마다 결과를 출력하고, 마지막에 공격 횟수를 출력합니다.

입력 예:

```text
6
9 5 3 1 1 10
```

출력 예:

```text
턴 1: 거리 9 -> PATROL
턴 2: 거리 5 -> CHASE
턴 3: 거리 3 -> CHASE
턴 4: 거리 1 -> ATTACK
턴 5: 거리 1 -> ATTACK
턴 6: 거리 10 -> CHASE
Orc의 공격 횟수: 2
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    AI_PATROL,
    AI_CHASE,
    AI_ATTACK,
    AI_STATE_COUNT
} AiState;

const char *ai_names[AI_STATE_COUNT] = {"PATROL", "CHASE", "ATTACK"};

typedef struct
{
    char name[16];
    AiState state;
    int attack_count;
} Monster;

void update_ai(Monster *m, int dist)
{
    switch (m->state)
    {
    case AI_PATROL:
        if (dist <= 5)
        {
            m->state = AI_CHASE;
        }
        break;
    case AI_CHASE:
        if (dist <= 1)
        {
            m->state = AI_ATTACK;
        }
        else if (dist > 8)
        {
            m->state = AI_PATROL;
        }
        break;
    case AI_ATTACK:
        if (dist > 1)
        {
            m->state = AI_CHASE;
        }
        break;
    default:
        break;
    }
    if (m->state == AI_ATTACK)
    {
        m->attack_count++;
    }
}

int main(void)
{
    Monster orc = {"Orc", AI_PATROL, 0};
    int n, i, dist;

    scanf("%d", &n);
    for (i = 1; i <= n; i++)
    {
        scanf("%d", &dist);
        update_ai(&orc, dist);
        printf("턴 %d: 거리 %d -> %s\n", i, dist, ai_names[orc.state]);
    }
    printf("%s의 공격 횟수: %d\n", orc.name, orc.attack_count);
    return 0;
}
```

턴별 상태 변화는 다음과 같습니다.

| 턴 | 거리 | 지금 상태 | 적용된 규칙 | 다음 상태 | 공격 횟수 |
|---|---|---|---|---|---|
| 1 | 9 | PATROL | 5 이하가 아님 | PATROL | 0 |
| 2 | 5 | PATROL | 5 이하 | CHASE | 0 |
| 3 | 3 | CHASE | 1 이하도, 8 초과도 아님 | CHASE | 0 |
| 4 | 1 | CHASE | 1 이하 | ATTACK | 1 |
| 5 | 1 | ATTACK | 1 초과가 아님 | ATTACK | 2 |
| 6 | 10 | ATTACK | 1 초과 | CHASE | 2 |

6턴에서 거리가 10이어도 바로 PATROL로 가지 않습니다. ATTACK 상태의 규칙은 CHASE로만 가기 때문입니다.

</details>

#### 24. 종류가 다른 아이템 목록

아이템을 다음 태그 붙은 공용체로 나타내세요.

```text
typedef enum { ITEM_WEAPON, ITEM_POTION, ITEM_GOLD } ItemType;
typedef struct { int attack; int durability; } WeaponInfo;
typedef struct
{
    ItemType type;
    char name[16];
    union { WeaponInfo weapon; int heal; int amount; } data;
} Item;
```

다음 두 함수를 작성합니다.

- `void read_item(Item *it)`: 종류 번호(0 무기, 1 물약, 2 골드)와 이름을 입력받고, 종류에 따라 무기면 공격력과 내구도, 물약이면 회복량, 골드면 금액을 입력받습니다.
- `void print_item(const Item *it)`: 출력 예의 모양으로 아이템 하나를 출력합니다.

아이템 수 n(10 이하)과 아이템 n개를 입력받아 모두 출력한 뒤, 물약의 회복량 합계와 골드 금액 합계를 출력하세요.

입력 예:

```text
4
0 Sword 12 30
1 Potion 50
2 Coin 300
1 Elixir 120
```

출력 예:

```text
Sword: 무기 (공격력 12, 내구도 30)
Potion: 물약 (회복 50)
Coin: 골드 (300)
Elixir: 물약 (회복 120)
회복 합계: 170
골드 합계: 300
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    ITEM_WEAPON,
    ITEM_POTION,
    ITEM_GOLD
} ItemType;

typedef struct
{
    int attack;
    int durability;
} WeaponInfo;

typedef struct
{
    ItemType type;
    char name[16];
    union
    {
        WeaponInfo weapon;
        int heal;
        int amount;
    } data;
} Item;

void read_item(Item *it)
{
    int type;

    scanf("%d %s", &type, it->name);
    it->type = type;
    switch (it->type)
    {
    case ITEM_WEAPON:
        scanf("%d %d", &it->data.weapon.attack, &it->data.weapon.durability);
        break;
    case ITEM_POTION:
        scanf("%d", &it->data.heal);
        break;
    case ITEM_GOLD:
        scanf("%d", &it->data.amount);
        break;
    default:
        break;
    }
}

void print_item(const Item *it)
{
    switch (it->type)
    {
    case ITEM_WEAPON:
        printf("%s: 무기 (공격력 %d, 내구도 %d)\n", it->name, it->data.weapon.attack, it->data.weapon.durability);
        break;
    case ITEM_POTION:
        printf("%s: 물약 (회복 %d)\n", it->name, it->data.heal);
        break;
    case ITEM_GOLD:
        printf("%s: 골드 (%d)\n", it->name, it->data.amount);
        break;
    default:
        printf("%s: 알 수 없는 아이템\n", it->name);
        break;
    }
}

int main(void)
{
    Item items[10];
    int n, i;
    int heal_total = 0;
    int gold_total = 0;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        read_item(&items[i]);
    }
    for (i = 0; i < n; i++)
    {
        print_item(&items[i]);
        if (items[i].type == ITEM_POTION)
        {
            heal_total = heal_total + items[i].data.heal;
        }
        else if (items[i].type == ITEM_GOLD)
        {
            gold_total = gold_total + items[i].data.amount;
        }
    }
    printf("회복 합계: %d\n", heal_total);
    printf("골드 합계: %d\n", gold_total);
    return 0;
}
```

`&it->data.weapon.attack`은 `->`와 `.`이 먼저 계산된 뒤 `&`가 붙어 "`attack` 멤버의 주소"가 됩니다. 합계를 낼 때도 `type`을 확인해서, 물약일 때만 `heal`을, 골드일 때만 `amount`를 읽습니다. `type`을 확인하지 않고 모든 아이템의 `heal`을 더하면 무기의 공격력 12와 골드의 300까지 더해지는 잘못된 결과가 나옵니다.

</details>

#### 25. 미로 탈출

5×5 미로를 2차원 배열로 가진 구조체로 탈출 게임을 만드세요.

```text
typedef enum { TILE_FLOOR, TILE_WALL, TILE_GOAL } Tile;
typedef struct { int x; int y; } Point;
typedef struct
{
    Tile tiles[5][5];
    Point player;
} Maze;
```

- `void load_maze(Maze *m, const char *rows[])`: 문자열 5개로 된 지도를 읽어 `#`은 `TILE_WALL`, `G`는 `TILE_GOAL`, 나머지는 `TILE_FLOOR`로 `tiles[y][x]`에 넣고, 플레이어를 (1, 1)에 둡니다.
- `Point step(Point p, char cmd)`: 명령 `w`(위, y - 1), `s`(아래, y + 1), `a`(왼쪽, x - 1), `d`(오른쪽, x + 1)에 따라 한 칸 옮긴 좌표를 돌려줍니다. 다른 글자면 좌표를 그대로 돌려줍니다.

지도는 다음과 같습니다.

```text
#####
#...#
#.#.#
#..G#
#####
```

명령 문자열 하나를 입력받아 앞에서부터 한 글자씩 처리합니다. 옮길 칸이 벽이면 움직이지 않고 `벽에 막힘`을, 아니면 플레이어를 옮기고 좌표를 출력합니다. 도착 칸에 닿으면 `도착!`을 출력하고 남은 명령은 처리하지 않습니다. 명령을 모두 처리해도 도착하지 못하면 마지막에 `도착하지 못함`을 출력합니다.

입력 예:

```text
sdsdd
```

출력 예:

```text
s: (1, 2)
d: 벽에 막힘 (1, 2)
s: (1, 3)
d: (2, 3)
d: 도착! (3, 3)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    TILE_FLOOR,
    TILE_WALL,
    TILE_GOAL
} Tile;

typedef struct
{
    int x;
    int y;
} Point;

typedef struct
{
    Tile tiles[5][5];
    Point player;
} Maze;

void load_maze(Maze *m, const char *rows[])
{
    int x, y;

    for (y = 0; y < 5; y++)
    {
        for (x = 0; x < 5; x++)
        {
            if (rows[y][x] == '#')
            {
                m->tiles[y][x] = TILE_WALL;
            }
            else if (rows[y][x] == 'G')
            {
                m->tiles[y][x] = TILE_GOAL;
            }
            else
            {
                m->tiles[y][x] = TILE_FLOOR;
            }
        }
    }
    m->player.x = 1;
    m->player.y = 1;
}

Point step(Point p, char cmd)
{
    switch (cmd)
    {
    case 'w':
        p.y--;
        break;
    case 's':
        p.y++;
        break;
    case 'a':
        p.x--;
        break;
    case 'd':
        p.x++;
        break;
    default:
        break;
    }
    return p;
}

int main(void)
{
    const char *rows[5] = {
        "#####",
        "#...#",
        "#.#.#",
        "#..G#",
        "#####"
    };
    Maze maze;
    char cmds[100];
    Point next;
    Tile t;
    int i;
    int arrived = 0;

    load_maze(&maze, rows);
    scanf("%s", cmds);
    for (i = 0; cmds[i] != '\0' && !arrived; i++)
    {
        next = step(maze.player, cmds[i]);
        t = maze.tiles[next.y][next.x];
        if (t == TILE_WALL)
        {
            printf("%c: 벽에 막힘 (%d, %d)\n", cmds[i], maze.player.x, maze.player.y);
        }
        else
        {
            maze.player = next;
            if (t == TILE_GOAL)
            {
                printf("%c: 도착! (%d, %d)\n", cmds[i], maze.player.x, maze.player.y);
                arrived = 1;
            }
            else
            {
                printf("%c: (%d, %d)\n", cmds[i], maze.player.x, maze.player.y);
            }
        }
    }
    if (!arrived)
    {
        printf("도착하지 못함\n");
    }
    return 0;
}
```

2차원 배열은 `tiles[행][열]`이므로 세로 좌표 y가 앞, 가로 좌표 x가 뒤에 옵니다. 입력 예를 따라가면 다음과 같습니다.

| 명령 | 지금 위치 | 옮길 칸 | 그 칸의 지도 글자 | 결과 |
|---|---|---|---|---|
| `s` | (1, 1) | (1, 2) | `rows[2][1]` = `.` | 이동 |
| `d` | (1, 2) | (2, 2) | `rows[2][2]` = `#` | 벽에 막힘 |
| `s` | (1, 2) | (1, 3) | `rows[3][1]` = `.` | 이동 |
| `d` | (1, 3) | (2, 3) | `rows[3][2]` = `.` | 이동 |
| `d` | (2, 3) | (3, 3) | `rows[3][3]` = `G` | 도착, 반복 종료 |

`step`은 복사본 `p`를 바꿔 돌려주므로, 벽이면 `maze.player`에 대입하지 않는 것만으로 "움직이지 않음"이 됩니다. 지도의 가장자리가 모두 벽이라서 플레이어가 배열 밖으로 나갈 일은 없습니다.

</details>

---

[<< 이전 문서](./21-struct-user-type-1.md) / [다음 문서 >>](./23-challenge-3.md)

[상위 문서로 돌아가기](./README.md)
