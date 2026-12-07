# Chapter 23 도전! 프로그래밍 3

## 학습 목표

- 만들 프로그램을 입력, 처리, 출력으로 나누고, 처리에 쓸 데이터를 구조체, 구조체 배열, 2차원 배열, `enum` 중에서 골라 먼저 설계할 수 있다.
- 구조체 배열과 사용 개수를 한 구조체로 묶어, 아이템을 넣고, 이름으로 찾고, 다 쓴 아이템을 지우는 인벤토리를 함수로 나누어 만들 수 있다.
- 2차원 모양의 점수를 행 방향과 열 방향으로 집계하고, 구조체 배열을 총점 순서로 정렬하며, 정렬 기준을 함수 포인터로 바꿔 끼울 수 있다.
- 2차원 문자 배열로 만든 맵 위에서 좌표 구조체와 방향 `enum`으로 캐릭터를 움직이고, 벽과 아이템을 처리할 수 있다.

## 본문

### 23-1 프로그램을 만드는 순서

Chapter 11에서는 문제를 **입력 → 처리 → 출력**으로 나누어 프로그램을 만들었습니다. 그 뒤로 다차원 배열(Chapter 16), 포인터의 포인터(Chapter 17), 다차원 배열과 포인터(Chapter 18), 함수 포인터(Chapter 19), 문자열 함수(Chapter 20), 구조체와 `typedef`, `enum`(Chapter 21, 22)이 더해졌습니다.

다룰 데이터가 많아지면 코드를 쓰기 전에 **데이터를 어떤 모양으로 담을지**부터 정해야 합니다. 데이터 모양이 정해지면 함수가 할 일도 따라서 정해집니다. 게임 가방(**인벤토리**)을 예로 들면 순서는 다음과 같습니다.

| 단계 | 할 일 | 예: 게임 가방 |
|---|---|---|
| 1 | 입력과 출력의 예를 먼저 적는다 | `Potion 3`을 넣으면 목록에 `Potion x3`이 보인다 |
| 2 | 한 건의 데이터를 구조체로 정한다 | 아이템 하나 = 이름 + 개수 |
| 3 | 여러 건을 담을 그릇을 정한다 | 아이템 배열 + 지금 쓰는 칸 수 |
| 4 | 기능 하나를 함수 하나로 나눈다 | 넣기, 찾기, 쓰기, 목록 보여 주기 |
| 5 | 작은 단계부터 실행해 보며 늘린다 | 넣기와 목록 → 찾기 → 지우기 → 메뉴 |
| 6 | 끝 값을 시험한다 | 가방이 비었을 때, 꽉 찼을 때, 없는 이름일 때 |

2단계와 3단계에서는 데이터 모양에 맞는 도구를 고릅니다.

| 데이터 모양 | 담는 방법 | 배운 곳 |
|---|---|---|
| 여러 값이 모여 한 건이 되는 것(아이템, 선수) | 구조체와 `typedef` | Chapter 21, 22 |
| 같은 모양의 데이터 여러 건 | 구조체 배열과 사용 개수 | Chapter 21 |
| 격자 모양(맵, 라운드별 점수표) | 2차원 배열 | Chapter 16 |
| 정해진 몇 가지 중 하나(방향, 결과 종류) | `enum` | Chapter 22 |
| 이름 비교와 복사 | `strcmp`, `strcpy` | Chapter 20 |
| 바꿔 끼우는 규칙(정렬 기준) | 함수 포인터 | Chapter 19 |

`strcpy`는 `scanf`처럼 Visual Studio의 오류 C4996 대상입니다. 그래서 `scanf`나 `strcpy`를 쓰는 프로그램은 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`를 적습니다.

### 23-2 구조체 배열과 개수를 한 구조체로 묶기

가방에는 아이템이 여러 개 들어가고, 아이템 하나는 이름과 개수로 이루어집니다. 아이템 하나를 구조체 `Item`으로 정하고, 여러 개는 `Item` 배열에 담습니다.

배열의 칸 수는 선언할 때 정해지고 실행 중에 바뀌지 않습니다. 그래서 칸을 넉넉하게 만들어 두고, 지금 몇 칸을 쓰고 있는지를 정수 `count`에 따로 기억합니다. 칸은 앞에서부터 빈틈없이 채웁니다.

```text
인덱스       [0]          [1]          [2]
items   | "Potion" 3 | "Sword" 1  |  (빈 칸)   |
count = 2
  → 쓰는 칸: items[0], items[1]
  → 다음 아이템이 들어갈 칸: items[2], 즉 items[count]
```

- 쓰는 칸은 인덱스 0부터 `count - 1`까지입니다. 반복문은 `i < count`까지만 돕니다.
- 새 아이템은 `items[count]`에 넣고 `count`를 1 늘립니다.
- `count`가 배열의 칸 수와 같아지면 가방이 가득 찬 것입니다.

배열과 `count`는 언제나 함께 쓰이므로 둘을 구조체 `Inventory` 하나로 묶습니다. 구조체 안에 구조체 배열이 들어 있는 중첩 구조체입니다. 이렇게 묶으면 함수에 `Inventory`의 주소 하나만 넘기면 됩니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

typedef struct
{
    Item items[3];
    int count;
} Inventory;

int add_item(Inventory *inv, const char *name, int qty)
{
    int capacity = (int)(sizeof(inv->items) / sizeof(inv->items[0]));

    if (inv->count >= capacity)
    {
        return 0;
    }
    strcpy(inv->items[inv->count].name, name);
    inv->items[inv->count].qty = qty;
    inv->count++;
    return 1;
}

void print_inventory(const Inventory *inv)
{
    int i;

    printf("가방 (%d칸 사용)\n", inv->count);
    for (i = 0; i < inv->count; i++)
    {
        printf("  %d. %s x%d\n", i + 1, inv->items[i].name, inv->items[i].qty);
    }
}

int main(void)
{
    Inventory inv = { 0 };

    add_item(&inv, "Potion", 3);
    add_item(&inv, "Sword", 1);
    add_item(&inv, "Arrow", 20);
    if (add_item(&inv, "Shield", 1) == 0)
    {
        printf("Shield: 가방이 가득 찼습니다.\n");
    }
    print_inventory(&inv);
    return 0;
}
```

**출력**

```text
Shield: 가방이 가득 찼습니다.
가방 (3칸 사용)
  1. Potion x3
  2. Sword x1
  3. Arrow x20
```

**코드 해석**

| 호출 | 넣는 칸 | 호출 뒤 `count` | 반환값 |
|---|---|---|---|
| `add_item(&inv, "Potion", 3)` | `items[0]` | 1 | 1 |
| `add_item(&inv, "Sword", 1)` | `items[1]` | 2 | 1 |
| `add_item(&inv, "Arrow", 20)` | `items[2]` | 3 | 1 |
| `add_item(&inv, "Shield", 1)` | 없음(가득 참) | 3 | 0 |

- `Inventory inv = { 0 };`은 모든 멤버를 0으로 초기화합니다. `count`가 0이므로 빈 가방에서 시작합니다.
- `add_item`은 가방의 내용을 바꾸므로 `Inventory *inv`로 주소를 받습니다. `Inventory inv`로 받으면 함수 안에서는 복사본이 바뀌고 `main`의 가방은 그대로입니다. `print_inventory`는 읽기만 하므로 `const Inventory *inv`로 받습니다.
- `inv->items[inv->count].name`은 왼쪽부터 읽습니다. `inv->items`는 구조체 안의 배열, `[inv->count]`는 그 배열의 다음 빈 칸, `.name`은 그 칸에 있는 `Item`의 이름 멤버입니다. 배열의 칸은 포인터가 아니라 `Item` 그 자체이므로 `->`가 아니라 `.`을 씁니다.
- 이름은 `char` 배열이라 `=`로 대입할 수 없어서 `strcpy`로 복사합니다.
- 칸 수 `capacity`는 Chapter 09의 `sizeof(배열) / sizeof(배열[0])`로 구합니다. `inv->items`는 구조체 안에 실제로 있는 배열이므로 이 계산이 맞습니다. `Item` 하나는 `name` 20바이트와 `qty` 4바이트로 24바이트이고, 배열 전체는 72바이트라서 `72 / 24 = 3`입니다. 나중에 `Item items[3];`을 `Item items[10];`으로 바꿔도 `add_item`은 고칠 곳이 없습니다.
- 네 번째 호출은 `count`가 이미 3이라 아무것도 넣지 않고 0을 돌려줍니다. 가방이 넘치는 것을 막는 검사가 **넣기 전에** 있어야 범위 밖 접근이 생기지 않습니다. `Shield` 메시지는 이 네 번째 호출 때 출력되므로 목록보다 먼저 나옵니다.

### 23-3 인벤토리 1: 이름으로 찾고 개수 합치기

게임 가방에서는 같은 아이템을 또 얻으면 새 칸을 쓰지 않고 개수만 늘어납니다. 그러려면 넣기 전에 "이 이름이 이미 가방에 있는가"를 찾아야 합니다.

찾기는 Chapter 09의 값 찾기와 같은 모양입니다. 쓰는 칸을 앞에서부터 하나씩 비교하고, 찾으면 그 인덱스를, 끝까지 없으면 `-1`을 돌려줍니다. 이름은 문자열이므로 `==`가 아니라 `strcmp`로 비교합니다. `strcmp`는 두 문자열이 같으면 0을 돌려줍니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

typedef struct
{
    Item items[5];
    int count;
} Inventory;

int find_item(const Inventory *inv, const char *name)
{
    int i;

    for (i = 0; i < inv->count; i++)
    {
        if (strcmp(inv->items[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int add_item(Inventory *inv, const char *name, int qty)
{
    int capacity = (int)(sizeof(inv->items) / sizeof(inv->items[0]));
    int index = find_item(inv, name);

    if (index != -1)
    {
        inv->items[index].qty += qty;
        return 1;
    }
    if (inv->count >= capacity)
    {
        return 0;
    }
    strcpy(inv->items[inv->count].name, name);
    inv->items[inv->count].qty = qty;
    inv->count++;
    return 1;
}

void print_inventory(const Inventory *inv)
{
    int i;

    printf("가방 (%d칸 사용)\n", inv->count);
    for (i = 0; i < inv->count; i++)
    {
        printf("  %d. %s x%d\n", i + 1, inv->items[i].name, inv->items[i].qty);
    }
}

int main(void)
{
    Inventory inv = { 0 };

    add_item(&inv, "Potion", 3);
    add_item(&inv, "Arrow", 20);
    add_item(&inv, "Potion", 2);
    add_item(&inv, "Arrow", 5);
    print_inventory(&inv);
    printf("Arrow의 위치: %d\n", find_item(&inv, "Arrow"));
    printf("Bow의 위치: %d\n", find_item(&inv, "Bow"));
    return 0;
}
```

**출력**

```text
가방 (2칸 사용)
  1. Potion x5
  2. Arrow x25
Arrow의 위치: 1
Bow의 위치: -1
```

**코드 해석**

| 호출 | `find_item` 결과 | 한 일 | 호출 뒤 가방 |
|---|---|---|---|
| `"Potion", 3` | -1 | `items[0]`에 새로 넣음 | Potion 3 |
| `"Arrow", 20` | -1 | `items[1]`에 새로 넣음 | Potion 3, Arrow 20 |
| `"Potion", 2` | 0 | `items[0].qty`에 2를 더함 | Potion 5, Arrow 20 |
| `"Arrow", 5` | 1 | `items[1].qty`에 5를 더함 | Potion 5, Arrow 25 |

- 아이템을 네 번 넣었지만 이름이 두 가지라서 쓰는 칸은 2칸입니다.
- `find_item`은 `i < inv->count`까지만 봅니다. `count`번 칸부터는 쓰지 않는 칸이므로 그 안에 무엇이 있든 비교하지 않습니다.
- `add_item`은 같은 이름을 먼저 찾고, 없을 때만 가득 찼는지 검사합니다. 그래서 가방이 가득 차도 이미 있는 아이템의 개수는 늘릴 수 있습니다.
- `inv->items[i].name == name`으로 비교하면 글자가 아니라 두 배열의 주소를 비교하므로 같은 이름이어도 거짓이 됩니다. 문자열 비교는 언제나 `strcmp`입니다.
- `add_item`의 `inv`는 `Inventory *`이고, `find_item`은 `const Inventory *`를 받습니다. 바꿀 수 있는 주소를 읽기 전용 매개변수에 넘기는 것은 그대로 됩니다.

### 23-4 인벤토리 2: 다 쓴 아이템 지우기

아이템을 쓰면 개수가 줄고, 0개가 되면 가방에서 빠져야 합니다. 그런데 가운데 칸을 비워 두면 "쓰는 칸은 0부터 `count - 1`까지"라는 약속이 깨집니다. 그래서 지운 칸 뒤의 칸들을 한 칸씩 앞으로 당긴 다음 `count`를 1 줄입니다.

```text
지우기 전: count = 3, Potion(0번 칸)을 지움
인덱스       [0]          [1]          [2]
         | Potion 0   | Sword 1    | Arrow 15   |

i = 0: items[0] = items[1]
         | Sword 1    | Sword 1    | Arrow 15   |

i = 1: items[1] = items[2]
         | Sword 1    | Arrow 15   | Arrow 15   |

count-- → count = 2
  → items[2]에 Arrow 15가 남아 있지만 쓰는 칸이 아니므로 없는 것과 같음
```

구조체 변수끼리는 `=`로 통째로 복사되므로 `items[i] = items[i + 1];` 한 줄이 이름과 개수를 함께 옮깁니다.

아이템을 쓴 결과는 "사용함", "다 써서 뺌", "없음", "개수 부족" 네 가지 중 하나입니다. 0, 1, 2, 3 같은 숫자로 돌려주면 숫자마다 뜻을 기억해야 하므로, `enum`으로 이름을 붙여 돌려주고 `switch`로 메시지를 고릅니다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

typedef struct
{
    Item items[5];
    int count;
} Inventory;

typedef enum
{
    USE_OK,
    USE_REMOVED,
    USE_NOT_FOUND,
    USE_NOT_ENOUGH
} UseResult;

int find_item(const Inventory *inv, const char *name)
{
    int i;

    for (i = 0; i < inv->count; i++)
    {
        if (strcmp(inv->items[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int add_item(Inventory *inv, const char *name, int qty)
{
    int capacity = (int)(sizeof(inv->items) / sizeof(inv->items[0]));
    int index = find_item(inv, name);

    if (index != -1)
    {
        inv->items[index].qty += qty;
        return 1;
    }
    if (inv->count >= capacity)
    {
        return 0;
    }
    strcpy(inv->items[inv->count].name, name);
    inv->items[inv->count].qty = qty;
    inv->count++;
    return 1;
}

UseResult use_item(Inventory *inv, const char *name, int qty)
{
    int index = find_item(inv, name);
    int i;

    if (index == -1)
    {
        return USE_NOT_FOUND;
    }
    if (inv->items[index].qty < qty)
    {
        return USE_NOT_ENOUGH;
    }

    inv->items[index].qty -= qty;
    if (inv->items[index].qty > 0)
    {
        return USE_OK;
    }

    for (i = index; i < inv->count - 1; i++)
    {
        inv->items[i] = inv->items[i + 1];
    }
    inv->count--;
    return USE_REMOVED;
}

void print_result(const char *name, UseResult result)
{
    switch (result)
    {
    case USE_OK:
        printf("%s 사용\n", name);
        break;
    case USE_REMOVED:
        printf("%s 사용, 다 써서 가방에서 뺌\n", name);
        break;
    case USE_NOT_FOUND:
        printf("%s 없음\n", name);
        break;
    case USE_NOT_ENOUGH:
        printf("%s 개수 부족\n", name);
        break;
    }
}

void print_inventory(const Inventory *inv)
{
    int i;

    printf("가방 (%d칸 사용)\n", inv->count);
    for (i = 0; i < inv->count; i++)
    {
        printf("  %d. %s x%d\n", i + 1, inv->items[i].name, inv->items[i].qty);
    }
}

int main(void)
{
    Inventory inv = { 0 };

    add_item(&inv, "Potion", 2);
    add_item(&inv, "Sword", 1);
    add_item(&inv, "Arrow", 20);

    print_result("Arrow", use_item(&inv, "Arrow", 5));
    print_result("Potion", use_item(&inv, "Potion", 3));
    print_result("Potion", use_item(&inv, "Potion", 2));
    print_result("Bow", use_item(&inv, "Bow", 1));
    print_inventory(&inv);
    return 0;
}
```

**출력**

```text
Arrow 사용
Potion 개수 부족
Potion 사용, 다 써서 가방에서 뺌
Bow 없음
가방 (2칸 사용)
  1. Sword x1
  2. Arrow x15
```

**코드 해석**

| 호출 | 찾은 칸 | 검사 | 결과 | 호출 뒤 가방 |
|---|---|---|---|---|
| 시작 | | | | Potion 2, Sword 1, Arrow 20 |
| Arrow 5개 | 2 | 20은 5 이상, 빼면 15 | `USE_OK` | Potion 2, Sword 1, Arrow 15 |
| Potion 3개 | 0 | 2는 3보다 작음 | `USE_NOT_ENOUGH` | 바뀌지 않음 |
| Potion 2개 | 0 | 빼면 0, 앞으로 당김 | `USE_REMOVED` | Sword 1, Arrow 15 |
| Bow 1개 | -1 | | `USE_NOT_FOUND` | 바뀌지 않음 |

- `enum`의 이름에는 0부터 차례로 값이 붙습니다. `USE_OK`는 0, `USE_REMOVED`는 1, `USE_NOT_FOUND`는 2, `USE_NOT_ENOUGH`는 3입니다. 코드에는 숫자 대신 이름만 쓰므로 뜻이 바로 읽힙니다.
- `use_item`은 개수가 모자라면 **아무것도 바꾸지 않고** 돌아갑니다. 먼저 빼고 나서 음수인지 보면 가방이 이미 망가진 뒤입니다.
- 당기는 반복은 `i < inv->count - 1`까지입니다. `i`가 `count - 1`이 되면 `items[i + 1]`이 쓰지 않는 칸이 되기 때문입니다.
- 마지막 칸의 아이템을 지울 때는 `index`가 `count - 1`이라 반복이 한 번도 돌지 않고 `count`만 줄어듭니다. 그것으로 충분합니다.

### 23-5 인벤토리 3: 메뉴로 완성하기

지금까지 만든 함수를 그대로 두고, `main`만 키보드 메뉴로 바꾸면 직접 조작하는 프로그램이 됩니다. 메뉴 번호에도 `enum`으로 이름을 붙입니다.

| 메뉴 번호 | 이름 | 하는 일 |
|---|---|---|
| 1 | `MENU_ADD` | 이름과 개수를 입력받아 넣기 |
| 2 | `MENU_USE` | 이름과 개수를 입력받아 쓰기 |
| 3 | `MENU_SHOW` | 가방 목록 보여 주기 |
| 0 | `MENU_QUIT` | 끝내기 |

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

typedef struct
{
    Item items[5];
    int count;
} Inventory;

typedef enum
{
    USE_OK,
    USE_REMOVED,
    USE_NOT_FOUND,
    USE_NOT_ENOUGH
} UseResult;

enum Menu
{
    MENU_QUIT,
    MENU_ADD,
    MENU_USE,
    MENU_SHOW
};

int find_item(const Inventory *inv, const char *name)
{
    int i;

    for (i = 0; i < inv->count; i++)
    {
        if (strcmp(inv->items[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int add_item(Inventory *inv, const char *name, int qty)
{
    int capacity = (int)(sizeof(inv->items) / sizeof(inv->items[0]));
    int index = find_item(inv, name);

    if (index != -1)
    {
        inv->items[index].qty += qty;
        return 1;
    }
    if (inv->count >= capacity)
    {
        return 0;
    }
    strcpy(inv->items[inv->count].name, name);
    inv->items[inv->count].qty = qty;
    inv->count++;
    return 1;
}

UseResult use_item(Inventory *inv, const char *name, int qty)
{
    int index = find_item(inv, name);
    int i;

    if (index == -1)
    {
        return USE_NOT_FOUND;
    }
    if (inv->items[index].qty < qty)
    {
        return USE_NOT_ENOUGH;
    }

    inv->items[index].qty -= qty;
    if (inv->items[index].qty > 0)
    {
        return USE_OK;
    }

    for (i = index; i < inv->count - 1; i++)
    {
        inv->items[i] = inv->items[i + 1];
    }
    inv->count--;
    return USE_REMOVED;
}

void print_result(const char *name, UseResult result)
{
    switch (result)
    {
    case USE_OK:
        printf("%s 사용\n", name);
        break;
    case USE_REMOVED:
        printf("%s 사용, 다 써서 가방에서 뺌\n", name);
        break;
    case USE_NOT_FOUND:
        printf("%s 없음\n", name);
        break;
    case USE_NOT_ENOUGH:
        printf("%s 개수 부족\n", name);
        break;
    }
}

void print_inventory(const Inventory *inv)
{
    int i;

    printf("가방 (%d칸 사용)\n", inv->count);
    for (i = 0; i < inv->count; i++)
    {
        printf("  %d. %s x%d\n", i + 1, inv->items[i].name, inv->items[i].qty);
    }
}

int main(void)
{
    Inventory inv = { 0 };
    int choice;
    char name[20];
    int qty;

    while (1)
    {
        printf("1.넣기 2.쓰기 3.보기 0.끝> ");
        scanf("%d", &choice);
        if (choice == MENU_QUIT)
        {
            printf("끝\n");
            break;
        }

        switch (choice)
        {
        case MENU_ADD:
            printf("이름 개수> ");
            scanf("%s %d", name, &qty);
            if (add_item(&inv, name, qty))
            {
                printf("%s %d개 넣음\n", name, qty);
            }
            else
            {
                printf("가방이 가득 찼습니다.\n");
            }
            break;
        case MENU_USE:
            printf("이름 개수> ");
            scanf("%s %d", name, &qty);
            print_result(name, use_item(&inv, name, qty));
            break;
        case MENU_SHOW:
            print_inventory(&inv);
            break;
        default:
            printf("없는 메뉴입니다.\n");
            break;
        }
    }
    return 0;
}
```

**실행 화면** (각 `>` 뒤의 글자는 키보드로 입력한 값입니다)

```text
1.넣기 2.쓰기 3.보기 0.끝> 1
이름 개수> Potion 3
Potion 3개 넣음
1.넣기 2.쓰기 3.보기 0.끝> 1
이름 개수> Arrow 10
Arrow 10개 넣음
1.넣기 2.쓰기 3.보기 0.끝> 2
이름 개수> Potion 1
Potion 사용
1.넣기 2.쓰기 3.보기 0.끝> 2
이름 개수> Bow 1
Bow 없음
1.넣기 2.쓰기 3.보기 0.끝> 3
가방 (2칸 사용)
  1. Potion x2
  2. Arrow x10
1.넣기 2.쓰기 3.보기 0.끝> 7
없는 메뉴입니다.
1.넣기 2.쓰기 3.보기 0.끝> 0
끝
```

**코드 해석**

- 함수들은 23-4와 한 글자도 다르지 않습니다. 기능을 함수로 나누어 두었기 때문에 `main`만 바꿔서 직접 조작하는 프로그램이 되었습니다.
- `enum Menu`의 이름은 0부터 차례로 값이 붙으므로 `MENU_QUIT`가 0, `MENU_ADD`가 1, `MENU_USE`가 2, `MENU_SHOW`가 3입니다. 화면에 보이는 메뉴 번호와 같게 순서를 맞췄습니다.
- `choice`는 `int`입니다. `scanf`의 `%d`는 `int`가 있는 주소에 값을 넣기 때문입니다. `enum`의 이름은 정수 값이라 `case MENU_ADD:`처럼 `int`와 그대로 비교할 수 있습니다.
- 끝내기는 `switch`보다 먼저 `if`로 검사합니다. `switch` 안의 `break`는 `switch`만 빠져나가고 `while`은 계속 돌기 때문입니다. `if` 안의 `break`는 `switch` 밖에 있으므로 `while`을 끝냅니다.
- 메뉴에 7처럼 없는 번호를 넣으면 `default`가 실행되고 메뉴가 다시 나옵니다. 메뉴에는 숫자만 입력합니다. 글자를 넣으면 `%d`가 그 글자를 읽지 못해 `choice`에 새 값이 들어가지 않고, 읽지 못한 글자는 입력 버퍼에 남아 다음 `scanf`가 읽게 되므로 프로그램이 엉뚱하게 동작합니다.
- 이름은 `name[20]`에 받으므로 19글자까지 쓸 수 있고, `%s`라서 띄어쓰기 없는 이름만 받습니다.

### 23-6 점수판 1: 행과 열로 집계하기

선수 네 명이 세 라운드를 치른 점수판을 만듭니다. 선수 한 명의 데이터는 이름, 라운드 점수 세 개, 합계입니다. 라운드 점수는 같은 자료형 세 개이므로 구조체 안에 배열 `score[3]`으로 둡니다.

선수를 배열로 늘어놓으면 점수는 2차원 표 모양이 됩니다. 가로 한 줄은 선수 한 명, 세로 한 줄은 라운드 하나입니다.

```text
                 score[0]  score[1]  score[2]    가로(행) 합: total
board[0]  Mina      80        95        70    →  245
board[1]  Jun       90        85        88    →  263
board[2]  Hoon      60       100        75    →  235
board[3]  Sora      95        90        80    →  265
                    ↓         ↓         ↓
세로(열) 최고점      95       100        88
```

Chapter 16의 행 합과 열 합처럼, 가로로 모으면 선수별 합계이고 세로로 모으면 라운드별 집계입니다. 두 반복문의 안과 밖만 바뀝니다.

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int score[3];
    int total;
} Player;

void calc_total(Player *p)
{
    int r;

    p->total = 0;
    for (r = 0; r < 3; r++)
    {
        p->total += p->score[r];
    }
}

void print_board(const Player board[], int n)
{
    int i;

    printf("%-6s %4s %4s %4s %6s\n", "Name", "R1", "R2", "R3", "Total");
    for (i = 0; i < n; i++)
    {
        printf("%-6s %4d %4d %4d %6d\n", board[i].name,
            board[i].score[0], board[i].score[1], board[i].score[2], board[i].total);
    }
}

int main(void)
{
    Player board[4] = {
        { "Mina", { 80, 95, 70 }, 0 },
        { "Jun", { 90, 85, 88 }, 0 },
        { "Hoon", { 60, 100, 75 }, 0 },
        { "Sora", { 95, 90, 80 }, 0 }
    };
    int best[3];
    int i, r;

    for (i = 0; i < 4; i++)
    {
        calc_total(&board[i]);
    }
    print_board(board, 4);

    for (r = 0; r < 3; r++)
    {
        best[r] = board[0].score[r];
        for (i = 1; i < 4; i++)
        {
            if (board[i].score[r] > best[r])
            {
                best[r] = board[i].score[r];
            }
        }
    }
    printf("%-6s %4d %4d %4d\n", "Best", best[0], best[1], best[2]);
    return 0;
}
```

**출력**

```text
Name     R1   R2   R3  Total
Mina     80   95   70    245
Jun      90   85   88    263
Hoon     60  100   75    235
Sora     95   90   80    265
Best     95  100   88
```

**코드 해석**

- 초기화 `{ "Mina", { 80, 95, 70 }, 0 }`은 멤버 순서대로 `name`, `score`, `total`에 들어갑니다. 멤버가 배열인 `score`는 안쪽 중괄호로 세 값을 묶습니다. `total`은 `calc_total`이 계산하므로 0으로 시작합니다.
- `calc_total(&board[i])`: 선수 한 명의 주소를 넘깁니다. 함수 안에서 `p->score[r]`로 그 선수의 라운드 점수를 가로로 더해 `p->total`에 넣습니다.
- 라운드별 최고점은 바깥 반복이 라운드 `r`, 안쪽 반복이 선수 `i`입니다. 한 라운드를 정해 놓고 선수를 위에서 아래로 내려가며 Chapter 09의 최댓값 찾기를 합니다.
- 표의 칸 맞춤은 Chapter 06의 폭 지정입니다. `%-6s`는 이름을 6칸에 왼쪽 정렬, `%4d`는 점수를 4칸에 오른쪽 정렬합니다. 그래서 `100`처럼 세 자리인 점수도 줄이 맞습니다.
- 이름을 영어로 쓴 이유: 한글은 한 글자가 여러 바이트라서 `%-6s`의 칸 수와 화면에 보이는 폭이 달라져 줄이 어긋납니다.

### 23-7 점수판 2: 총점 순서로 정렬하기

순위표를 만들려면 선수를 총점이 높은 순서로 다시 늘어놓아야 합니다. 값을 정해진 순서로 다시 늘어놓는 것을 **정렬**이라고 합니다. 높은 값부터 놓는 순서를 **내림차순**, 낮은 값부터 놓는 순서를 오름차순이라고 합니다.

정렬은 Chapter 09에서 배운 두 가지, 최댓값 위치 찾기와 두 값 바꾸기만으로 만들 수 있습니다.

1. 0번 칸부터 끝까지에서 가장 큰 칸을 찾아 0번 칸과 바꿉니다. 이제 0번 칸은 1등으로 확정입니다.
2. 1번 칸부터 끝까지에서 가장 큰 칸을 찾아 1번 칸과 바꿉니다. 1번 칸이 2등으로 확정입니다.
3. 이렇게 앞에서부터 한 칸씩 확정해 나가다가, 남은 칸이 하나가 되면 끝납니다.

남은 칸 중 하나를 **골라서** 앞에 놓는다고 해서 이 방법을 **선택 정렬**이라고 합니다.

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int score[3];
    int total;
} Player;

void calc_total(Player *p)
{
    int r;

    p->total = 0;
    for (r = 0; r < 3; r++)
    {
        p->total += p->score[r];
    }
}

void sort_by_total(Player board[], int n)
{
    int i, j, best;
    Player temp;

    for (i = 0; i < n - 1; i++)
    {
        best = i;
        for (j = i + 1; j < n; j++)
        {
            if (board[j].total > board[best].total)
            {
                best = j;
            }
        }
        if (best != i)
        {
            temp = board[i];
            board[i] = board[best];
            board[best] = temp;
        }
    }
}

int main(void)
{
    Player board[4] = {
        { "Mina", { 80, 95, 70 }, 0 },
        { "Jun", { 90, 85, 88 }, 0 },
        { "Hoon", { 60, 100, 75 }, 0 },
        { "Sora", { 95, 90, 80 }, 0 }
    };
    int i;

    for (i = 0; i < 4; i++)
    {
        calc_total(&board[i]);
    }
    sort_by_total(board, 4);

    for (i = 0; i < 4; i++)
    {
        printf("%d위 %-6s %4d\n", i + 1, board[i].name, board[i].total);
    }
    return 0;
}
```

**출력**

```text
1위 Sora    265
2위 Jun     263
3위 Mina    245
4위 Hoon    235
```

**코드 해석**

| `i` | 찾는 범위 | 가장 큰 칸 `best` | 바꾸기 | 바꾼 뒤 순서 |
|---|---|---|---|---|
| 시작 | | | | Mina 245, Jun 263, Hoon 235, Sora 265 |
| 0 | 0번부터 3번 | 3 (265) | 0번과 3번 | Sora 265, Jun 263, Hoon 235, Mina 245 |
| 1 | 1번부터 3번 | 1 (263) | 없음 | Sora 265, Jun 263, Hoon 235, Mina 245 |
| 2 | 2번부터 3번 | 3 (245) | 2번과 3번 | Sora 265, Jun 263, Mina 245, Hoon 235 |

- 바깥 반복은 `i < n - 1`까지 돕니다. 칸이 4개면 앞의 세 칸이 확정되는 순간 마지막 칸은 저절로 제자리입니다.
- 안쪽 반복은 Chapter 09의 최댓값 위치 찾기와 같습니다. 다만 0번이 아니라 `i`번 칸부터 찾습니다. 앞의 칸들은 이미 확정되었기 때문입니다.
- 바꿀 때는 `Player` 구조체를 통째로 바꿉니다. `total`만 바꾸면 이름은 제자리에 남아서 Sora의 이름 옆에 Mina의 점수가 붙는 엉뚱한 표가 됩니다. 구조체 대입 한 번으로 이름, 점수, 합계가 함께 움직입니다.
- 오름차순으로 바꾸려면 비교 `>`를 `<`로 바꾸면 됩니다.

### 23-8 점수판 3: 정렬 기준을 함수 포인터로 바꿔 끼우기

점수판을 총점순으로도, 이름순으로도 보고 싶다면 정렬 함수를 두 개 만들어야 할까요? 23-7의 정렬 함수에서 기준에 따라 달라지는 곳은 비교하는 한 줄 `board[j].total > board[best].total`뿐입니다. 나머지는 똑같습니다.

그래서 "두 선수 중 `a`가 `b`보다 앞에 와야 하면 1, 아니면 0"을 돌려주는 비교 함수를 기준마다 따로 만들고, 정렬 함수는 비교 함수를 Chapter 19의 함수 포인터로 받습니다. 정렬 함수는 하나만 두고, 호출할 때 어떤 비교 함수를 넘기느냐로 기준이 바뀝니다. 이렇게 다른 함수에 넘겨져서 그 함수 안에서 불리는 함수를 **콜백 함수**라고 합니다.

```c
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int total;
} Player;

int by_total(const Player *a, const Player *b)
{
    return a->total > b->total;
}

int by_name(const Player *a, const Player *b)
{
    return strcmp(a->name, b->name) < 0;
}

void sort_players(Player board[], int n, int (*comes_first)(const Player *, const Player *))
{
    int i, j, best;
    Player temp;

    for (i = 0; i < n - 1; i++)
    {
        best = i;
        for (j = i + 1; j < n; j++)
        {
            if (comes_first(&board[j], &board[best]))
            {
                best = j;
            }
        }
        if (best != i)
        {
            temp = board[i];
            board[i] = board[best];
            board[best] = temp;
        }
    }
}

void print_players(const char *title, const Player board[], int n)
{
    int i;

    printf("[%s]\n", title);
    for (i = 0; i < n; i++)
    {
        printf("%d. %-6s %4d\n", i + 1, board[i].name, board[i].total);
    }
}

int main(void)
{
    Player board[4] = {
        { "Mina", 245 },
        { "Jun", 263 },
        { "Hoon", 235 },
        { "Sora", 265 }
    };

    sort_players(board, 4, by_name);
    print_players("이름순", board, 4);
    sort_players(board, 4, by_total);
    print_players("총점순", board, 4);
    return 0;
}
```

**출력**

```text
[이름순]
1. Hoon    235
2. Jun     263
3. Mina    245
4. Sora    265
[총점순]
1. Sora    265
2. Jun     263
3. Mina    245
4. Hoon    235
```

**코드 해석**

- 이 예제의 `Player`는 정렬에 필요한 이름과 총점만 멤버로 둡니다.
- 매개변수 `int (*comes_first)(const Player *, const Player *)`는 "`const Player *` 두 개를 받아 `int`를 돌려주는 함수의 주소"를 담는 함수 포인터입니다. `by_total`과 `by_name`이 정확히 이 모양이므로 둘 다 넘길 수 있습니다.
- `sort_players(board, 4, by_name)`처럼 함수 이름을 괄호 없이 쓰면 그 함수의 주소가 넘어갑니다. `by_name()`처럼 괄호를 붙이면 그 자리에서 호출하라는 뜻이 되어 컴파일 오류입니다.
- 정렬 함수 안의 `comes_first(&board[j], &board[best])`는 넘겨받은 비교 함수를 호출합니다. 구조체를 복사하지 않도록 두 칸의 주소를 넘깁니다.
- `by_name`의 `strcmp(a->name, b->name) < 0`은 사전에서 `a`의 이름이 `b`보다 앞이면 참입니다. `strcmp`는 앞 문자열이 사전에서 앞이면 음수, 같으면 0, 뒤면 양수를 돌려주기 때문입니다.
- 이름순 정렬의 첫 바퀴에서 Mina → Jun → Hoon 순으로 "더 앞에 올 이름"이 바뀌어 Hoon이 0번 칸으로 옵니다. 총점순은 23-7과 같은 결과입니다.
- 새 기준(예: 총점 낮은 순)이 필요하면 비교 함수 하나만 더 만들면 되고, `sort_players`는 고칠 곳이 없습니다.

### 23-9 맵 1: 2차원 문자 배열과 좌표

게임 맵은 칸들이 가로세로로 놓인 격자이므로 2차원 `char` 배열로 담습니다. 칸마다 글자 하나로 무엇이 있는지 나타냅니다.

| 글자 | 뜻 |
|---|---|
| `#` | 벽 |
| `.` | 빈 땅 |
| `P` | 플레이어 |
| `*` | 별(줍는 아이템) |
| `G` | 도착 지점 |

한 행을 문자열 하나로 초기화하면 맵이 코드에 보이는 모양 그대로 들어갑니다. 한 행은 글자 8개와 `'\0'` 하나이므로 열의 칸 수는 9입니다.

```text
       col  0 1 2 3 4 5 6 7 8
row 0       # # # # # # # # \0
row 1       # P . . # . . # \0
row 2       # . # . # . * # \0
row 3       # . . . * . G # \0
row 4       # # # # # # # # \0
```

칸 하나는 `map[행][열]`입니다. 행은 위에서 아래로, 열은 왼쪽에서 오른쪽으로 셉니다. 위치를 나타내는 두 정수는 언제나 함께 다니므로 좌표 구조체 `Point`로 묶습니다. 수학의 x, y와 순서가 헷갈리지 않도록 멤버 이름을 `row`(행)와 `col`(열)로 짓습니다.

```c
#include <stdio.h>

typedef struct
{
    int row;
    int col;
} Point;

void print_map(char map[][9], int rows)
{
    int r;

    for (r = 0; r < rows; r++)
    {
        printf("%s\n", map[r]);
    }
}

Point find_char(char map[][9], int rows, char target)
{
    Point p = { -1, -1 };
    int r, c;

    for (r = 0; r < rows; r++)
    {
        for (c = 0; map[r][c] != '\0'; c++)
        {
            if (map[r][c] == target)
            {
                p.row = r;
                p.col = c;
                return p;
            }
        }
    }
    return p;
}

int count_char(char map[][9], int rows, char target)
{
    int count = 0;
    int r, c;

    for (r = 0; r < rows; r++)
    {
        for (c = 0; map[r][c] != '\0'; c++)
        {
            if (map[r][c] == target)
            {
                count++;
            }
        }
    }
    return count;
}

int main(void)
{
    char map[5][9] = {
        "########",
        "#P..#..#",
        "#.#.#.*#",
        "#...*.G#",
        "########"
    };
    Point player = find_char(map, 5, 'P');
    Point goal = find_char(map, 5, 'G');
    Point none = find_char(map, 5, 'Q');

    print_map(map, 5);
    printf("P 위치: (%d, %d)\n", player.row, player.col);
    printf("G 위치: (%d, %d)\n", goal.row, goal.col);
    printf("Q 위치: (%d, %d)\n", none.row, none.col);
    printf("* 개수: %d\n", count_char(map, 5, '*'));
    return 0;
}
```

**출력**

```text
########
#P..#..#
#.#.#.*#
#...*.G#
########
P 위치: (1, 1)
G 위치: (3, 6)
Q 위치: (-1, -1)
* 개수: 2
```

**코드 해석**

- `map[r]`은 `r`번 행 전체, 즉 `'\0'`으로 끝나는 `char` 배열 하나입니다. 그래서 `printf("%s\n", map[r])`가 한 행을 문자열로 출력합니다.
- 함수 매개변수 `char map[][9]`는 Chapter 18에서 배운 2차원 배열 넘기기입니다. 행 수는 비워 두고 따로 `rows`로 넘기지만, 열의 칸 수 9는 꼭 적어야 합니다. `map + 1`이 몇 바이트 뒤인지 알아야 다음 행을 찾을 수 있기 때문입니다.
- 안쪽 반복은 열의 칸 수 대신 `map[r][c] != '\0'`까지 돕니다. 행마다 문자열이 들어 있으므로 Chapter 09의 문자열 순회와 같습니다.
- `find_char`는 찾은 위치를 `Point` 구조체로 돌려줍니다. 정수 두 개를 한 번에 돌려줄 수 있는 것이 구조체 반환의 장점입니다. 없으면 맵에 있을 수 없는 좌표 `(-1, -1)`을 돌려줍니다.
- 별은 `(2, 6)`과 `(3, 4)` 두 칸에 있으므로 `count_char`가 2를 돌려줍니다.

### 23-10 맵 2: 방향 enum으로 움직이기

키보드의 `w`, `a`, `s`, `d`로 플레이어를 위, 왼쪽, 아래, 오른쪽으로 움직입니다. 키 글자를 곧바로 좌표 계산에 쓰지 않고, 먼저 방향 `enum`으로 바꾼 다음 방향에 따라 좌표를 바꿉니다. 키 배치가 바뀌어도 키를 방향으로 바꾸는 함수 하나만 고치면 됩니다.

| 키 | 방향 | 행 변화 | 열 변화 |
|---|---|---|---|
| `w` | `DIR_UP` | -1 | 0 |
| `s` | `DIR_DOWN` | +1 | 0 |
| `a` | `DIR_LEFT` | 0 | -1 |
| `d` | `DIR_RIGHT` | 0 | +1 |
| 그 밖 | `DIR_NONE` | 움직이지 않음 | |

한 번 움직일 때마다 다음 순서로 처리합니다.

1. 키를 방향으로 바꾼다. 없는 키면 건너뛴다.
2. 지금 위치에서 그 방향으로 한 칸 간 **다음 위치**를 계산한다.
3. 다음 위치가 벽이면 움직이지 않는다.
4. 아니면 지금 칸을 `.`로, 다음 칸을 `P`로 바꾸고 위치를 옮긴다. 별이면 개수를 늘리고, 도착 지점이면 끝낸다.

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int row;
    int col;
} Point;

typedef enum
{
    DIR_UP,
    DIR_DOWN,
    DIR_LEFT,
    DIR_RIGHT,
    DIR_NONE
} Direction;

void print_map(char map[][9], int rows)
{
    int r;

    for (r = 0; r < rows; r++)
    {
        printf("%s\n", map[r]);
    }
}

Point find_char(char map[][9], int rows, char target)
{
    Point p = { -1, -1 };
    int r, c;

    for (r = 0; r < rows; r++)
    {
        for (c = 0; map[r][c] != '\0'; c++)
        {
            if (map[r][c] == target)
            {
                p.row = r;
                p.col = c;
                return p;
            }
        }
    }
    return p;
}

Direction to_direction(char key)
{
    switch (key)
    {
    case 'w':
        return DIR_UP;
    case 's':
        return DIR_DOWN;
    case 'a':
        return DIR_LEFT;
    case 'd':
        return DIR_RIGHT;
    default:
        return DIR_NONE;
    }
}

Point next_point(Point p, Direction d)
{
    switch (d)
    {
    case DIR_UP:
        p.row--;
        break;
    case DIR_DOWN:
        p.row++;
        break;
    case DIR_LEFT:
        p.col--;
        break;
    case DIR_RIGHT:
        p.col++;
        break;
    default:
        break;
    }
    return p;
}

int main(void)
{
    char map[5][9] = {
        "########",
        "#P..#..#",
        "#.#.#.*#",
        "#...*.G#",
        "########"
    };
    const char *dir_names[] = { "위", "아래", "왼쪽", "오른쪽" };
    Point player = find_char(map, 5, 'P');
    Point next;
    Direction d;
    char keys[50];
    char target;
    int stars = 0;
    int i;

    scanf("%s", keys);
    for (i = 0; keys[i] != '\0'; i++)
    {
        d = to_direction(keys[i]);
        if (d == DIR_NONE)
        {
            printf("%c: 없는 키\n", keys[i]);
            continue;
        }

        next = next_point(player, d);
        target = map[next.row][next.col];
        if (target == '#')
        {
            printf("%s -> 벽\n", dir_names[d]);
            continue;
        }

        map[player.row][player.col] = '.';
        map[next.row][next.col] = 'P';
        player = next;
        printf("%s -> (%d, %d)", dir_names[d], player.row, player.col);
        if (target == '*')
        {
            stars++;
            printf(" 별 획득");
        }
        printf("\n");
        if (target == 'G')
        {
            printf("도착!\n");
            break;
        }
    }

    printf("별 %d개\n", stars);
    print_map(map, 5);
    return 0;
}
```

**입력**

```text
ddxdssddd
```

**출력**

```text
오른쪽 -> (1, 2)
오른쪽 -> (1, 3)
x: 없는 키
오른쪽 -> 벽
아래 -> (2, 3)
아래 -> (3, 3)
오른쪽 -> (3, 4) 별 획득
오른쪽 -> (3, 5)
오른쪽 -> (3, 6)
도착!
별 1개
########
#...#..#
#.#.#.*#
#.....P#
########
```

**코드 해석**

| 키 | 방향 | 다음 위치 | 그 칸 | 처리 | 처리 뒤 위치 |
|---|---|---|---|---|---|
| 시작 | | | | | (1, 1) |
| `d` | 오른쪽 | (1, 2) | `.` | 이동 | (1, 2) |
| `d` | 오른쪽 | (1, 3) | `.` | 이동 | (1, 3) |
| `x` | 없음 | | | 건너뜀 | (1, 3) |
| `d` | 오른쪽 | (1, 4) | `#` | 벽이라 그대로 | (1, 3) |
| `s` | 아래 | (2, 3) | `.` | 이동 | (2, 3) |
| `s` | 아래 | (3, 3) | `.` | 이동 | (3, 3) |
| `d` | 오른쪽 | (3, 4) | `*` | 이동, 별 1개 | (3, 4) |
| `d` | 오른쪽 | (3, 5) | `.` | 이동 | (3, 5) |
| `d` | 오른쪽 | (3, 6) | `G` | 이동, 도착해서 반복 끝 | (3, 6) |

- `next_point`는 `Point`를 값으로 받습니다. 함수 안에서 바꾸는 `p`는 복사본이므로 `main`의 `player`는 그대로이고, 바뀐 복사본을 돌려받아 `next`에 담습니다. 그래서 벽인지 확인한 **뒤에** `player = next;`로 옮길지 말지 정할 수 있습니다.
- `dir_names`는 Chapter 17의 문자열 포인터 배열입니다. `enum`의 값이 `DIR_UP` 0, `DIR_DOWN` 1, `DIR_LEFT` 2, `DIR_RIGHT` 3이므로 `dir_names[d]`가 방향의 이름입니다. `DIR_NONE`은 그 전에 `continue`로 걸러지므로 `dir_names[4]`를 읽는 일은 없습니다.
- 맵의 가장자리가 모두 벽이라 플레이어는 벽 앞에서 멈춥니다. 그래서 `next`의 행과 열이 맵 밖으로 나가는 일이 없습니다. 가장자리에 벽이 없는 맵이라면 `map[next.row][next.col]`을 읽기 전에 행과 열이 범위 안인지 먼저 검사해야 합니다.
- 지나간 칸은 모두 `.`가 되고, 주운 별 칸 `(3, 4)`도 `.`로 바뀌었습니다. 줍지 않은 `(2, 6)`의 별은 그대로 남아 있습니다.
- 도착하자마자 `break`로 반복을 끝냈으므로 입력 키가 더 남아 있어도 처리하지 않습니다.

## 연습문제

`scanf`나 `strcpy`를 쓰는 정답 코드는 맨 첫 줄에 `#define _CRT_SECURE_NO_WARNINGS`가 있습니다. 이름은 띄어쓰기 없는 영어 19글자 이하로 입력합니다.

### 쉬움

#### 1. 아이템 목록 출력

이름과 개수를 멤버로 가진 구조체 `Item`을 `typedef`로 만들고, 아이템 3개 `Potion 3`, `Sword 1`, `Arrow 20`을 구조체 배열에 초기화한 뒤 `이름 x개수` 모양으로 한 줄씩 출력하세요.

**입력 예**: 없음

**출력 예**

```text
Potion x3
Sword x1
Arrow x20
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

int main(void)
{
    Item bag[3] = { { "Potion", 3 }, { "Sword", 1 }, { "Arrow", 20 } };
    int i;

    for (i = 0; i < 3; i++)
    {
        printf("%s x%d\n", bag[i].name, bag[i].qty);
    }
    return 0;
}
```

</details>

#### 2. 전체 개수

1번의 가방에 든 아이템 개수를 모두 더해 출력하세요. 더하는 일은 함수 `int total_qty(const Item bag[], int n)`이 합니다.

**입력 예**: 없음

**출력 예**

```text
전체 개수: 24
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

int total_qty(const Item bag[], int n)
{
    int sum = 0;
    int i;

    for (i = 0; i < n; i++)
    {
        sum += bag[i].qty;
    }
    return sum;
}

int main(void)
{
    Item bag[3] = { { "Potion", 3 }, { "Sword", 1 }, { "Arrow", 20 } };

    printf("전체 개수: %d\n", total_qty(bag, 3));
    return 0;
}
```

</details>

#### 3. 가장 많은 아이템

1번의 가방에서 개수가 가장 많은 아이템의 이름과 개수를 출력하세요. 가장 많은 칸의 인덱스를 돌려주는 함수 `int most_index(const Item bag[], int n)`을 만들어 쓰세요.

**입력 예**: 없음

**출력 예**

```text
가장 많은 아이템: Arrow (20개)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

int most_index(const Item bag[], int n)
{
    int best = 0;
    int i;

    for (i = 1; i < n; i++)
    {
        if (bag[i].qty > bag[best].qty)
        {
            best = i;
        }
    }
    return best;
}

int main(void)
{
    Item bag[3] = { { "Potion", 3 }, { "Sword", 1 }, { "Arrow", 20 } };
    int k = most_index(bag, 3);

    printf("가장 많은 아이템: %s (%d개)\n", bag[k].name, bag[k].qty);
    return 0;
}
```

</details>

#### 4. 이름으로 개수 찾기

1번의 가방에서 입력받은 이름의 아이템을 찾아 개수를 출력하세요. 없으면 `없음`을 출력합니다.

**입력 예 1**

```text
Sword
```

**출력 예 1**

```text
Sword: 1개
```

**입력 예 2**

```text
Bow
```

**출력 예 2**

```text
Bow: 없음
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

int main(void)
{
    Item bag[3] = { { "Potion", 3 }, { "Sword", 1 }, { "Arrow", 20 } };
    char name[20];
    int found = -1;
    int i;

    scanf("%s", name);
    for (i = 0; i < 3; i++)
    {
        if (strcmp(bag[i].name, name) == 0)
        {
            found = i;
            break;
        }
    }

    if (found == -1)
    {
        printf("%s: 없음\n", name);
    }
    else
    {
        printf("%s: %d개\n", name, bag[found].qty);
    }
    return 0;
}
```

</details>

#### 5. 선수별 합계

선수 3명이 4라운드를 치른 점수가 2차원 배열에 들어 있습니다. 선수마다 4라운드 점수의 합계를 출력하세요.

```c
int score[3][4] = {
    { 10, 20, 30, 40 },
    { 5, 15, 25, 35 },
    { 50, 0, 50, 0 }
};
```

**입력 예**: 없음

**출력 예**

```text
선수 1: 100
선수 2: 80
선수 3: 100
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int score[3][4] = {
        { 10, 20, 30, 40 },
        { 5, 15, 25, 35 },
        { 50, 0, 50, 0 }
    };
    int i, r, sum;

    for (i = 0; i < 3; i++)
    {
        sum = 0;
        for (r = 0; r < 4; r++)
        {
            sum += score[i][r];
        }
        printf("선수 %d: %d\n", i + 1, sum);
    }
    return 0;
}
```

</details>

#### 6. 라운드별 합계

5번의 점수 배열에서 라운드마다 세 선수의 점수 합계를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
라운드 1: 65
라운드 2: 35
라운드 3: 105
라운드 4: 75
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    int score[3][4] = {
        { 10, 20, 30, 40 },
        { 5, 15, 25, 35 },
        { 50, 0, 50, 0 }
    };
    int i, r, sum;

    for (r = 0; r < 4; r++)
    {
        sum = 0;
        for (i = 0; i < 3; i++)
        {
            sum += score[i][r];
        }
        printf("라운드 %d: %d\n", r + 1, sum);
    }
    return 0;
}
```

바깥 반복이 라운드(열), 안쪽 반복이 선수(행)입니다.

</details>

#### 7. 벽 개수 세기

아래 맵에서 벽 `#`이 몇 칸인지 세어 출력하세요.

```c
char map[3][6] = { "#####", "#P.*#", "#####" };
```

**입력 예**: 없음

**출력 예**

```text
벽: 12개
```

<details><summary>정답</summary>

```c
#include <stdio.h>

int main(void)
{
    char map[3][6] = { "#####", "#P.*#", "#####" };
    int count = 0;
    int r, c;

    for (r = 0; r < 3; r++)
    {
        for (c = 0; map[r][c] != '\0'; c++)
        {
            if (map[r][c] == '#')
            {
                count++;
            }
        }
    }
    printf("벽: %d개\n", count);
    return 0;
}
```

</details>

#### 8. 좌표 더하기

`row`, `col`을 멤버로 가진 구조체 `Point`를 만들고, 두 좌표를 더한 새 좌표를 돌려주는 함수 `Point add_point(Point a, Point b)`를 작성하세요. 위치 `(1, 2)`에서 `(3, 4)`만큼 움직인 위치를 출력합니다.

**입력 예**: 없음

**출력 예**

```text
(4, 6)
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    int row;
    int col;
} Point;

Point add_point(Point a, Point b)
{
    Point result;

    result.row = a.row + b.row;
    result.col = a.col + b.col;
    return result;
}

int main(void)
{
    Point pos = { 1, 2 };
    Point move = { 3, 4 };
    Point after = add_point(pos, move);

    printf("(%d, %d)\n", after.row, after.col);
    return 0;
}
```

</details>

#### 9. 상태 이름

`typedef enum { STATE_IDLE, STATE_MOVE, STATE_ATTACK } State;`를 만들고, 각 상태의 이름 `대기`, `이동`, `공격`을 문자열 포인터 배열에 담으세요. 정수를 입력받아 그 번호의 상태 이름을 출력하고, 0부터 2가 아니면 `없는 상태`를 출력합니다.

**입력 예 1**

```text
2
```

**출력 예 1**

```text
2번 상태: 공격
```

**입력 예 2**

```text
5
```

**출력 예 2**

```text
없는 상태
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    STATE_IDLE,
    STATE_MOVE,
    STATE_ATTACK
} State;

int main(void)
{
    const char *names[] = { "대기", "이동", "공격" };
    State s;
    int n;

    scanf("%d", &n);
    if (n < STATE_IDLE || n > STATE_ATTACK)
    {
        printf("없는 상태\n");
    }
    else
    {
        s = (State)n;
        printf("%d번 상태: %s\n", s, names[s]);
    }
    return 0;
}
```

</details>

#### 10. 피해 받기

이름과 체력 `hp`를 가진 구조체 `Hero`를 만들고, 체력을 `damage`만큼 줄이는 함수 `void take_damage(Hero *h, int damage)`를 작성하세요. 체력은 0 아래로 내려가지 않습니다. 체력 30인 `Ari`가 12, 25의 피해를 차례로 받은 뒤의 체력을 각각 출력하세요.

**입력 예**: 없음

**출력 예**

```text
Ari HP: 18
Ari HP: 0
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int hp;
} Hero;

void take_damage(Hero *h, int damage)
{
    h->hp -= damage;
    if (h->hp < 0)
    {
        h->hp = 0;
    }
}

int main(void)
{
    Hero hero = { "Ari", 30 };

    take_damage(&hero, 12);
    printf("%s HP: %d\n", hero.name, hero.hp);
    take_damage(&hero, 25);
    printf("%s HP: %d\n", hero.name, hero.hp);
    return 0;
}
```

</details>

#### 11. 이름 입력받기

이름과 레벨을 가진 구조체 `Hero` 변수의 `name` 멤버에 이름을 직접 입력받고, 이름과 글자 수를 출력하세요. 글자 수는 `strlen`으로 구합니다.

**입력 예**

```text
Luna
```

**출력 예**

```text
이름: Luna (4글자)
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int level;
} Hero;

int main(void)
{
    Hero hero = { "", 1 };

    scanf("%s", hero.name);
    printf("이름: %s (%d글자)\n", hero.name, (int)strlen(hero.name));
    return 0;
}
```

`hero.name`은 배열이므로 `&` 없이 넘깁니다.

</details>

#### 12. 레벨 업

레벨과 경험치를 가진 구조체 `Hero`가 레벨 1, 경험치 0에서 시작합니다. 얻은 경험치를 입력받아 함수 `void gain_exp(Hero *h, int amount)`로 더하세요. 경험치가 100 이상이면 100을 빼고 레벨을 1 올리는 일을 100 미만이 될 때까지 반복합니다.

**입력 예**

```text
250
```

**출력 예**

```text
레벨 3, 경험치 50
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int level;
    int exp;
} Hero;

void gain_exp(Hero *h, int amount)
{
    h->exp += amount;
    while (h->exp >= 100)
    {
        h->exp -= 100;
        h->level++;
    }
}

int main(void)
{
    Hero hero = { 1, 0 };
    int amount;

    scanf("%d", &amount);
    gain_exp(&hero, amount);
    printf("레벨 %d, 경험치 %d\n", hero.level, hero.exp);
    return 0;
}
```

</details>

#### 13. 살아 있는 유닛

이름과 체력을 가진 구조체 `Unit` 배열 `{ "A", 10 }`, `{ "B", 0 }`, `{ "C", 5 }`, `{ "D", 0 }`에서 체력이 0보다 큰 유닛의 이름을 한 줄씩 출력하고, 마지막에 그 수를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
A
C
살아 있음: 2명
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int hp;
} Unit;

int main(void)
{
    Unit units[4] = { { "A", 10 }, { "B", 0 }, { "C", 5 }, { "D", 0 } };
    int alive = 0;
    int i;

    for (i = 0; i < 4; i++)
    {
        if (units[i].hp > 0)
        {
            printf("%s\n", units[i].name);
            alive++;
        }
    }
    printf("살아 있음: %d명\n", alive);
    return 0;
}
```

</details>

#### 14. 칸 수로 잰 거리

격자 맵에서 대각선 없이 위, 아래, 왼쪽, 오른쪽으로만 움직일 때 두 좌표 사이의 거리는 행 차이와 열 차이를 더한 값입니다. 차이가 음수이면 부호를 바꿔 양수로 씁니다. 함수 `int distance(Point a, Point b)`로 `(1, 1)`과 `(3, 6)` 사이의 거리를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
거리: 7
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    int row;
    int col;
} Point;

int distance(Point a, Point b)
{
    int dr = a.row - b.row;
    int dc = a.col - b.col;

    if (dr < 0)
    {
        dr = -dr;
    }
    if (dc < 0)
    {
        dc = -dc;
    }
    return dr + dc;
}

int main(void)
{
    Point a = { 1, 1 };
    Point b = { 3, 6 };

    printf("거리: %d\n", distance(a, b));
    return 0;
}
```

행 차이 2와 열 차이 5를 더해 7입니다.

</details>

#### 15. 캐릭터 만들기 함수

이름, 레벨, 체력을 가진 구조체 `Hero`를 만들고, 이름과 레벨을 받아 체력이 `레벨 * 10`인 `Hero`를 만들어 돌려주는 함수 `Hero make_hero(const char *name, int level)`을 작성하세요. `Ari` 레벨 3과 `Bo` 레벨 5를 만들어 출력합니다.

**입력 예**: 없음

**출력 예**

```text
Ari Lv.3 HP 30
Bo Lv.5 HP 50
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int level;
    int hp;
} Hero;

Hero make_hero(const char *name, int level)
{
    Hero h;

    strcpy(h.name, name);
    h.level = level;
    h.hp = level * 10;
    return h;
}

int main(void)
{
    Hero a = make_hero("Ari", 3);
    Hero b = make_hero("Bo", 5);

    printf("%s Lv.%d HP %d\n", a.name, a.level, a.hp);
    printf("%s Lv.%d HP %d\n", b.name, b.level, b.hp);
    return 0;
}
```

`h`는 함수의 지역 변수이지만, 돌려줄 때 구조체 값이 통째로 복사되므로 `main`에서 안전하게 쓸 수 있습니다.

</details>

### 보통

#### 16. 같은 이름은 합쳐서 넣기

칸이 5개인 인벤토리(`Item items[5]`와 `count`를 묶은 `Inventory`)를 만드세요. 첫 줄에 넣을 횟수 `n`, 다음 `n`줄에 `이름 개수`를 입력받아 차례로 넣습니다. 이미 있는 이름이면 개수만 더하고, 새 이름인데 칸이 없으면 `가득 참: 이름`을 출력합니다. 마지막에 가방 목록을 출력하세요.

**입력 예**

```text
5
Potion 2
Arrow 10
Potion 1
Sword 1
Arrow 5
```

**출력 예**

```text
Potion x3
Arrow x15
Sword x1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

typedef struct
{
    Item items[5];
    int count;
} Inventory;

int find_item(const Inventory *inv, const char *name)
{
    int i;

    for (i = 0; i < inv->count; i++)
    {
        if (strcmp(inv->items[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int add_item(Inventory *inv, const char *name, int qty)
{
    int capacity = (int)(sizeof(inv->items) / sizeof(inv->items[0]));
    int index = find_item(inv, name);

    if (index != -1)
    {
        inv->items[index].qty += qty;
        return 1;
    }
    if (inv->count >= capacity)
    {
        return 0;
    }
    strcpy(inv->items[inv->count].name, name);
    inv->items[inv->count].qty = qty;
    inv->count++;
    return 1;
}

int main(void)
{
    Inventory inv = { 0 };
    char name[20];
    int n, qty, i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%s %d", name, &qty);
        if (!add_item(&inv, name, qty))
        {
            printf("가득 참: %s\n", name);
        }
    }

    for (i = 0; i < inv.count; i++)
    {
        printf("%s x%d\n", inv.items[i].name, inv.items[i].qty);
    }
    return 0;
}
```

</details>

#### 17. 아이템 버리기

가방에 `Potion 3`, `Sword 1`, `Arrow 20`, `Shield 1`이 들어 있습니다(칸 5개짜리 `Inventory`, `count`는 4). 버릴 아이템 이름을 입력받아 개수와 상관없이 그 칸을 통째로 지우세요. 뒤의 칸은 한 칸씩 앞으로 당깁니다. 지웠으면 `이름 버림`, 없으면 `이름 없음`을 출력한 뒤 가방 목록을 출력합니다.

**입력 예 1**

```text
Sword
```

**출력 예 1**

```text
Sword 버림
Potion x3
Arrow x20
Shield x1
```

**입력 예 2**

```text
Bow
```

**출력 예 2**

```text
Bow 없음
Potion x3
Sword x1
Arrow x20
Shield x1
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

typedef struct
{
    Item items[5];
    int count;
} Inventory;

int find_item(const Inventory *inv, const char *name)
{
    int i;

    for (i = 0; i < inv->count; i++)
    {
        if (strcmp(inv->items[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int remove_item(Inventory *inv, const char *name)
{
    int index = find_item(inv, name);
    int i;

    if (index == -1)
    {
        return 0;
    }
    for (i = index; i < inv->count - 1; i++)
    {
        inv->items[i] = inv->items[i + 1];
    }
    inv->count--;
    return 1;
}

int main(void)
{
    Inventory inv = {
        { { "Potion", 3 }, { "Sword", 1 }, { "Arrow", 20 }, { "Shield", 1 } },
        4
    };
    char name[20];
    int i;

    scanf("%s", name);
    if (remove_item(&inv, name))
    {
        printf("%s 버림\n", name);
    }
    else
    {
        printf("%s 없음\n", name);
    }

    for (i = 0; i < inv.count; i++)
    {
        printf("%s x%d\n", inv.items[i].name, inv.items[i].qty);
    }
    return 0;
}
```

초기화의 바깥 중괄호는 `Inventory`, 그 안의 첫 중괄호는 `items` 배열, 가장 안쪽 중괄호는 `Item` 하나입니다. 다섯 번째 칸은 적지 않았으므로 0으로 채워집니다.

</details>

#### 18. 기록 순위

달리기 선수의 이름과 기록(초)을 가진 구조체 `Racer` 배열 `{ "Ari", 72 }`, `{ "Bo", 65 }`, `{ "Cy", 80 }`, `{ "Di", 68 }`을 기록이 짧은 순서(오름차순)로 선택 정렬한 뒤 순위를 출력하세요.

**입력 예**: 없음

**출력 예**

```text
1위 Bo 65초
2위 Di 68초
3위 Ari 72초
4위 Cy 80초
```

<details><summary>정답</summary>

```c
#include <stdio.h>

typedef struct
{
    char name[20];
    int time;
} Racer;

void sort_by_time(Racer list[], int n)
{
    int i, j, best;
    Racer temp;

    for (i = 0; i < n - 1; i++)
    {
        best = i;
        for (j = i + 1; j < n; j++)
        {
            if (list[j].time < list[best].time)
            {
                best = j;
            }
        }
        if (best != i)
        {
            temp = list[i];
            list[i] = list[best];
            list[best] = temp;
        }
    }
}

int main(void)
{
    Racer list[4] = { { "Ari", 72 }, { "Bo", 65 }, { "Cy", 80 }, { "Di", 68 } };
    int i;

    sort_by_time(list, 4);
    for (i = 0; i < 4; i++)
    {
        printf("%d위 %s %d초\n", i + 1, list[i].name, list[i].time);
    }
    return 0;
}
```

가장 짧은 기록을 찾으므로 비교가 `<`입니다.

</details>

#### 19. 정렬 기준 고르기

이름과 레벨을 가진 구조체 `Hero` 배열 `{ "Mina", 7 }`, `{ "Jun", 12 }`, `{ "Ari", 9 }`, `{ "Sora", 3 }`이 있습니다. 1을 입력하면 레벨이 높은 순서, 2를 입력하면 이름의 사전 순서로 정렬해 출력하세요. 비교 함수 두 개를 만들고, 입력에 따라 고른 비교 함수를 함수 포인터 변수에 담아 정렬 함수에 넘깁니다.

**입력 예 1**

```text
1
```

**출력 예 1**

```text
Jun Lv.12
Ari Lv.9
Mina Lv.7
Sora Lv.3
```

**입력 예 2**

```text
2
```

**출력 예 2**

```text
Ari Lv.9
Jun Lv.12
Mina Lv.7
Sora Lv.3
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int level;
} Hero;

int by_level(const Hero *a, const Hero *b)
{
    return a->level > b->level;
}

int by_name(const Hero *a, const Hero *b)
{
    return strcmp(a->name, b->name) < 0;
}

void sort_heroes(Hero list[], int n, int (*comes_first)(const Hero *, const Hero *))
{
    int i, j, best;
    Hero temp;

    for (i = 0; i < n - 1; i++)
    {
        best = i;
        for (j = i + 1; j < n; j++)
        {
            if (comes_first(&list[j], &list[best]))
            {
                best = j;
            }
        }
        if (best != i)
        {
            temp = list[i];
            list[i] = list[best];
            list[best] = temp;
        }
    }
}

int main(void)
{
    Hero heroes[4] = { { "Mina", 7 }, { "Jun", 12 }, { "Ari", 9 }, { "Sora", 3 } };
    int (*rule)(const Hero *, const Hero *);
    int choice;
    int i;

    scanf("%d", &choice);
    if (choice == 1)
    {
        rule = by_level;
    }
    else
    {
        rule = by_name;
    }

    sort_heroes(heroes, 4, rule);
    for (i = 0; i < 4; i++)
    {
        printf("%s Lv.%d\n", heroes[i].name, heroes[i].level);
    }
    return 0;
}
```

</details>

#### 20. 가장자리에서 멈추기

벽이 없는 3행 4열 맵 `char map[3][5] = { "P...", "....", "...." };`에서 플레이어가 `(0, 0)`에 있습니다. `w`, `a`, `s`, `d`로 된 키 문자열을 입력받아 차례로 움직이세요. 맵 밖으로 나가는 이동은 `막힘`을 출력하고 움직이지 않으며, 그 밖의 키는 무시합니다. 이동할 때마다 23-10과 같은 모양으로 출력하고, 끝으로 맵을 출력하세요. 방향은 `enum`으로, 위치는 `Point`로 다룹니다.

**입력 예**

```text
ddddsa
```

**출력 예**

```text
오른쪽 -> (0, 1)
오른쪽 -> (0, 2)
오른쪽 -> (0, 3)
오른쪽 -> 막힘
아래 -> (1, 3)
왼쪽 -> (1, 2)
....
..P.
....
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int row;
    int col;
} Point;

typedef enum
{
    DIR_UP,
    DIR_DOWN,
    DIR_LEFT,
    DIR_RIGHT,
    DIR_NONE
} Direction;

Direction to_direction(char key)
{
    switch (key)
    {
    case 'w':
        return DIR_UP;
    case 's':
        return DIR_DOWN;
    case 'a':
        return DIR_LEFT;
    case 'd':
        return DIR_RIGHT;
    default:
        return DIR_NONE;
    }
}

Point next_point(Point p, Direction d)
{
    switch (d)
    {
    case DIR_UP:
        p.row--;
        break;
    case DIR_DOWN:
        p.row++;
        break;
    case DIR_LEFT:
        p.col--;
        break;
    case DIR_RIGHT:
        p.col++;
        break;
    default:
        break;
    }
    return p;
}

int inside(Point p)
{
    return p.row >= 0 && p.row < 3 && p.col >= 0 && p.col < 4;
}

int main(void)
{
    char map[3][5] = { "P...", "....", "...." };
    const char *dir_names[] = { "위", "아래", "왼쪽", "오른쪽" };
    Point player = { 0, 0 };
    Point next;
    Direction d;
    char keys[50];
    int i, r;

    scanf("%s", keys);
    for (i = 0; keys[i] != '\0'; i++)
    {
        d = to_direction(keys[i]);
        if (d == DIR_NONE)
        {
            continue;
        }

        next = next_point(player, d);
        if (!inside(next))
        {
            printf("%s -> 막힘\n", dir_names[d]);
            continue;
        }

        map[player.row][player.col] = '.';
        map[next.row][next.col] = 'P';
        player = next;
        printf("%s -> (%d, %d)\n", dir_names[d], player.row, player.col);
    }

    for (r = 0; r < 3; r++)
    {
        printf("%s\n", map[r]);
    }
    return 0;
}
```

`inside` 검사를 `map[next.row][next.col]`을 쓰기 **전에** 해야 범위 밖 접근이 생기지 않습니다.

</details>

#### 21. 찾은 칸을 포인터로 받기

가방 `Item bag[3]`에 `Potion 3`, `Sword 1`, `Arrow 20`이 있습니다. 함수 `int find_item(Item bag[], int n, const char *name, Item **found)`는 이름이 같은 칸을 찾으면 `*found`에 그 칸의 주소를 넣고 1을, 없으면 `*found`에 `NULL`을 넣고 0을 돌려줍니다. 이름과 더할 개수를 입력받아, 찾은 칸의 개수를 포인터로 늘린 뒤 출력하세요.

**입력 예 1**

```text
Arrow 5
```

**출력 예 1**

```text
Arrow x25
```

**입력 예 2**

```text
Bow 1
```

**출력 예 2**

```text
Bow 없음
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int qty;
} Item;

int find_item(Item bag[], int n, const char *name, Item **found)
{
    int i;

    for (i = 0; i < n; i++)
    {
        if (strcmp(bag[i].name, name) == 0)
        {
            *found = &bag[i];
            return 1;
        }
    }
    *found = NULL;
    return 0;
}

int main(void)
{
    Item bag[3] = { { "Potion", 3 }, { "Sword", 1 }, { "Arrow", 20 } };
    Item *p;
    char name[20];
    int amount;

    scanf("%s %d", name, &amount);
    if (find_item(bag, 3, name, &p))
    {
        p->qty += amount;
        printf("%s x%d\n", p->name, p->qty);
    }
    else
    {
        printf("%s 없음\n", name);
    }
    return 0;
}
```

함수가 `main`의 포인터 변수 `p` 자체를 바꿔야 하므로 `p`의 주소 `&p`를 넘기고, 함수는 그것을 `Item **`로 받습니다.

</details>

#### 22. 등급별 인원

`typedef enum { GRADE_A, GRADE_B, GRADE_C, GRADE_F } Grade;`를 만들고, 점수를 등급으로 바꾸는 함수 `Grade to_grade(int score)`를 작성하세요. 90 이상 A, 80 이상 B, 70 이상 C, 그 밖은 F입니다. 첫 줄에 인원 `n`, 둘째 줄에 점수 `n`개를 입력받아 등급별 인원을 출력합니다. 인원은 `enum` 값을 인덱스로 쓰는 배열에 셉니다.

**입력 예**

```text
6
95 82 71 64 88 90
```

**출력 예**

```text
A: 2명
B: 2명
C: 1명
F: 1명
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef enum
{
    GRADE_A,
    GRADE_B,
    GRADE_C,
    GRADE_F
} Grade;

Grade to_grade(int score)
{
    if (score >= 90)
    {
        return GRADE_A;
    }
    else if (score >= 80)
    {
        return GRADE_B;
    }
    else if (score >= 70)
    {
        return GRADE_C;
    }
    return GRADE_F;
}

int main(void)
{
    const char *names[] = { "A", "B", "C", "F" };
    int count[4] = { 0 };
    int n, score, i;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%d", &score);
        count[to_grade(score)]++;
    }

    for (i = GRADE_A; i <= GRADE_F; i++)
    {
        printf("%s: %d명\n", names[i], count[i]);
    }
    return 0;
}
```

`GRADE_A`부터 `GRADE_F`까지는 0부터 3이므로 `count`의 인덱스로 그대로 쓸 수 있습니다.

</details>

### 어려움

#### 23. 상점에서 사기

상점에는 `Potion` 30골드, `Arrow` 2골드, `Shield` 120골드가 있고(이름과 가격을 가진 구조체 `Product` 배열), 플레이어는 200골드와 칸 5개짜리 빈 인벤토리를 가지고 시작합니다. 첫 줄에 주문 수 `n`, 다음 `n`줄에 `이름 개수`를 입력받아 차례로 처리하세요.

- 상점에 없는 이름: `이름: 상점에 없음`
- 값(가격 × 개수)이 가진 골드보다 많음: `이름: 골드 부족`
- 새 이름인데 가방에 빈칸이 없음: `이름: 가방이 가득 참` (골드는 그대로)
- 그 밖: 골드를 빼고 가방에 넣은 뒤(같은 이름이면 개수를 더함) `이름 x개수 구매 (남은 골드 g)`

모든 주문을 처리한 뒤 가방 목록과 남은 골드를 출력합니다.

**입력 예**

```text
5
Potion 2
Arrow 50
Bow 1
Shield 1
Potion 1
```

**출력 예**

```text
Potion x2 구매 (남은 골드 140)
Arrow x50 구매 (남은 골드 40)
Bow: 상점에 없음
Shield: 골드 부족
Potion x1 구매 (남은 골드 10)
[가방]
Potion x3
Arrow x50
골드: 10
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int price;
} Product;

typedef struct
{
    char name[20];
    int qty;
} Item;

typedef struct
{
    Item items[5];
    int count;
} Inventory;

int find_product(const Product shop[], int n, const char *name)
{
    int i;

    for (i = 0; i < n; i++)
    {
        if (strcmp(shop[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int find_item(const Inventory *inv, const char *name)
{
    int i;

    for (i = 0; i < inv->count; i++)
    {
        if (strcmp(inv->items[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int add_item(Inventory *inv, const char *name, int qty)
{
    int capacity = (int)(sizeof(inv->items) / sizeof(inv->items[0]));
    int index = find_item(inv, name);

    if (index != -1)
    {
        inv->items[index].qty += qty;
        return 1;
    }
    if (inv->count >= capacity)
    {
        return 0;
    }
    strcpy(inv->items[inv->count].name, name);
    inv->items[inv->count].qty = qty;
    inv->count++;
    return 1;
}

int main(void)
{
    Product shop[3] = { { "Potion", 30 }, { "Arrow", 2 }, { "Shield", 120 } };
    Inventory inv = { 0 };
    int gold = 200;
    char name[20];
    int n, qty, i, index, cost;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%s %d", name, &qty);

        index = find_product(shop, 3, name);
        if (index == -1)
        {
            printf("%s: 상점에 없음\n", name);
            continue;
        }

        cost = shop[index].price * qty;
        if (cost > gold)
        {
            printf("%s: 골드 부족\n", name);
            continue;
        }

        if (!add_item(&inv, name, qty))
        {
            printf("%s: 가방이 가득 참\n", name);
            continue;
        }

        gold -= cost;
        printf("%s x%d 구매 (남은 골드 %d)\n", name, qty, gold);
    }

    printf("[가방]\n");
    for (i = 0; i < inv.count; i++)
    {
        printf("%s x%d\n", inv.items[i].name, inv.items[i].qty);
    }
    printf("골드: %d\n", gold);
    return 0;
}
```

| 주문 | 값 | 처리 | 남은 골드 |
|---|---|---|---|
| Potion 2 | 60 | 구매 | 140 |
| Arrow 50 | 100 | 구매 | 40 |
| Bow 1 | | 상점에 없음 | 40 |
| Shield 1 | 120 | 40보다 많아 골드 부족 | 40 |
| Potion 1 | 30 | 구매, Potion이 3개가 됨 | 10 |

가방에 넣는 데 성공한 뒤에 골드를 빼므로, 가방이 가득 차서 실패하면 골드가 줄지 않습니다.

</details>

#### 24. 공동 순위가 있는 점수판

첫 줄에 선수 수 `n`(10 이하), 다음 `n`줄에 `이름 1라운드 2라운드 3라운드` 점수를 입력받으세요. 합계가 높은 순서로, 합계가 같으면 이름의 사전 순서로 정렬해 출력합니다. 합계가 같은 선수는 같은 순위이고, 그다음 선수의 순위는 앞에 있는 사람 수 + 1입니다(1위, 1위, 3위). 출력 모양은 `printf("%d위 %-6s %4d\n", ...)`입니다.

**입력 예**

```text
5
Mina 80 95 70
Jun 90 85 88
Hoon 60 100 75
Sora 95 90 78
Yuri 70 80 95
```

**출력 예**

```text
1위 Jun     263
1위 Sora    263
3위 Mina    245
3위 Yuri    245
5위 Hoon    235
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>
#include <string.h>

typedef struct
{
    char name[20];
    int score[3];
    int total;
} Player;

int comes_first(const Player *a, const Player *b)
{
    if (a->total != b->total)
    {
        return a->total > b->total;
    }
    return strcmp(a->name, b->name) < 0;
}

void sort_players(Player board[], int n)
{
    int i, j, best;
    Player temp;

    for (i = 0; i < n - 1; i++)
    {
        best = i;
        for (j = i + 1; j < n; j++)
        {
            if (comes_first(&board[j], &board[best]))
            {
                best = j;
            }
        }
        if (best != i)
        {
            temp = board[i];
            board[i] = board[best];
            board[best] = temp;
        }
    }
}

int main(void)
{
    Player board[10];
    int n, i, r, rank;

    scanf("%d", &n);
    for (i = 0; i < n; i++)
    {
        scanf("%s", board[i].name);
        board[i].total = 0;
        for (r = 0; r < 3; r++)
        {
            scanf("%d", &board[i].score[r]);
            board[i].total += board[i].score[r];
        }
    }

    sort_players(board, n);

    rank = 1;
    for (i = 0; i < n; i++)
    {
        if (i > 0 && board[i].total != board[i - 1].total)
        {
            rank = i + 1;
        }
        printf("%d위 %-6s %4d\n", rank, board[i].name, board[i].total);
    }
    return 0;
}
```

| 정렬 뒤 `i` | 선수 | 합계 | 앞 선수와 합계가 다른가 | `rank` |
|---|---|---|---|---|
| 0 | Jun | 263 | 첫 선수 | 1 |
| 1 | Sora | 263 | 같음 | 1 |
| 2 | Mina | 245 | 다름 | 3 |
| 3 | Yuri | 245 | 같음 | 3 |
| 4 | Hoon | 235 | 다름 | 5 |

합계가 다를 때 순위를 `rank + 1`이 아니라 `i + 1`로 정해야 공동 순위 다음의 순위를 건너뜁니다.

</details>

#### 25. 별을 모아야 열리는 문

23-10의 맵과 키 처리를 바탕으로 규칙을 바꾸세요.

- 도착 지점 `G`는 맵의 별 `*`을 모두 주워야 들어갈 수 있습니다. 별이 남아 있으면 움직이지 않고 `방향 -> 문이 닫힘 (남은 별 n개)`를 출력합니다.
- 처음 남은 별의 개수는 맵에서 직접 셉니다.
- 벽은 `방향 -> 벽`, 그 밖의 키는 아무것도 출력하지 않고 무시합니다.
- 도착하면 `도착! 이동 n번`(실제로 움직인 횟수)을, 키를 다 쓰고도 도착하지 못하면 `도착하지 못했습니다.`를 출력합니다. 끝으로 맵을 출력합니다.

**입력 예**

```text
ssdddddwwdss
```

**출력 예**

```text
아래 -> (2, 1)
아래 -> (3, 1)
오른쪽 -> (3, 2)
오른쪽 -> (3, 3)
오른쪽 -> (3, 4) 별 획득
오른쪽 -> (3, 5)
오른쪽 -> 문이 닫힘 (남은 별 1개)
위 -> (2, 5)
위 -> (1, 5)
오른쪽 -> (1, 6)
아래 -> (2, 6) 별 획득
아래 -> (3, 6)
도착! 이동 11번
########
#...#..#
#.#.#..#
#.....P#
########
```

<details><summary>정답</summary>

```c
#define _CRT_SECURE_NO_WARNINGS
#include <stdio.h>

typedef struct
{
    int row;
    int col;
} Point;

typedef enum
{
    DIR_UP,
    DIR_DOWN,
    DIR_LEFT,
    DIR_RIGHT,
    DIR_NONE
} Direction;

void print_map(char map[][9], int rows)
{
    int r;

    for (r = 0; r < rows; r++)
    {
        printf("%s\n", map[r]);
    }
}

Point find_char(char map[][9], int rows, char target)
{
    Point p = { -1, -1 };
    int r, c;

    for (r = 0; r < rows; r++)
    {
        for (c = 0; map[r][c] != '\0'; c++)
        {
            if (map[r][c] == target)
            {
                p.row = r;
                p.col = c;
                return p;
            }
        }
    }
    return p;
}

int count_char(char map[][9], int rows, char target)
{
    int count = 0;
    int r, c;

    for (r = 0; r < rows; r++)
    {
        for (c = 0; map[r][c] != '\0'; c++)
        {
            if (map[r][c] == target)
            {
                count++;
            }
        }
    }
    return count;
}

Direction to_direction(char key)
{
    switch (key)
    {
    case 'w':
        return DIR_UP;
    case 's':
        return DIR_DOWN;
    case 'a':
        return DIR_LEFT;
    case 'd':
        return DIR_RIGHT;
    default:
        return DIR_NONE;
    }
}

Point next_point(Point p, Direction d)
{
    switch (d)
    {
    case DIR_UP:
        p.row--;
        break;
    case DIR_DOWN:
        p.row++;
        break;
    case DIR_LEFT:
        p.col--;
        break;
    case DIR_RIGHT:
        p.col++;
        break;
    default:
        break;
    }
    return p;
}

int main(void)
{
    char map[5][9] = {
        "########",
        "#P..#..#",
        "#.#.#.*#",
        "#...*.G#",
        "########"
    };
    const char *dir_names[] = { "위", "아래", "왼쪽", "오른쪽" };
    Point player = find_char(map, 5, 'P');
    Point next;
    Direction d;
    char keys[100];
    char target;
    int stars_left = count_char(map, 5, '*');
    int moves = 0;
    int arrived = 0;
    int i;

    scanf("%s", keys);
    for (i = 0; keys[i] != '\0'; i++)
    {
        d = to_direction(keys[i]);
        if (d == DIR_NONE)
        {
            continue;
        }

        next = next_point(player, d);
        target = map[next.row][next.col];
        if (target == '#')
        {
            printf("%s -> 벽\n", dir_names[d]);
            continue;
        }
        if (target == 'G' && stars_left > 0)
        {
            printf("%s -> 문이 닫힘 (남은 별 %d개)\n", dir_names[d], stars_left);
            continue;
        }

        map[player.row][player.col] = '.';
        map[next.row][next.col] = 'P';
        player = next;
        moves++;
        printf("%s -> (%d, %d)", dir_names[d], player.row, player.col);
        if (target == '*')
        {
            stars_left--;
            printf(" 별 획득");
        }
        printf("\n");
        if (target == 'G')
        {
            arrived = 1;
            break;
        }
    }

    if (arrived)
    {
        printf("도착! 이동 %d번\n", moves);
    }
    else
    {
        printf("도착하지 못했습니다.\n");
    }
    print_map(map, 5);
    return 0;
}
```

- 처음에 `count_char`로 센 별은 2개입니다. `(3, 4)`에서 하나를 주워 1개가 남은 채 `G` 앞에 서면 문이 닫혀 있어 움직이지 않습니다.
- 위로 돌아가 `(2, 6)`의 별을 주우면 0개가 되고, 그다음 아래로 가면 `G`에 들어갑니다.
- `moves`는 실제로 움직였을 때만 늘어나므로 닫힌 문 앞에서 멈춘 한 번은 세지 않습니다. 키 12개 중 11번 움직였습니다.

</details>

---

[<< 이전 문서](./22-struct-user-type-2.md) / [다음 문서 >>](./24-file-io.md)

[상위 문서로 돌아가기](./README.md)
