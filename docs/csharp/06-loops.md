# Chapter 06 반복문

## 학습 목표

- `while`, `do-while`, `for`의 실행 순서를 설명하고 같은 일을 세 가지로 쓸 수 있다.
- 무한 루프가 생기는 원인을 알고 `break`로 빠져나올 수 있다.
- `continue`로 한 회차를 건너뛸 수 있다.
- 합계, 개수, 최댓값을 반복으로 구할 수 있다.
- 올바른 값이 들어올 때까지 입력을 다시 받을 수 있다.
- 중첩 반복문으로 구구단과 별 모양을 출력할 수 있다.

## 본문

### 06-1 반복이 필요한 이유

용사가 슬라임을 다섯 번 공격하는 장면을 지금까지 배운 문법으로 출력해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.WriteLine("슬라임을 공격했다!");
        Console.WriteLine("슬라임을 공격했다!");
        Console.WriteLine("슬라임을 공격했다!");
        Console.WriteLine("슬라임을 공격했다!");
        Console.WriteLine("슬라임을 공격했다!");
        Console.WriteLine("공격 끝");
    }
}
```

**실행 결과**

```text
슬라임을 공격했다!
슬라임을 공격했다!
슬라임을 공격했다!
슬라임을 공격했다!
슬라임을 공격했다!
공격 끝
```

- 같은 문을 다섯 번 적었습니다. 100번 공격하려면 100줄을 적어야 합니다.
- 문구를 `"슬라임을 베었다!"`로 바꾸려면 다섯 군데를 모두 고쳐야 하고, 하나라도 빠뜨리면 출력이 섞입니다.

더 큰 문제는 횟수를 실행 중에 정할 때입니다. 공격 횟수를 입력받아 그만큼 출력하려면 Chapter 05의 `if`로는 `if (count >= 1)`, `if (count >= 2)`, `if (count >= 3)`처럼 횟수마다 `if`를 하나씩 적어야 합니다. `if`를 세 개 적어 두면 5를 입력해도 세 번만 공격합니다. 사용자가 어떤 수를 넣을지는 코드를 쓰는 시점에 알 수 없으므로, `if`를 몇 개 적어 두어도 그보다 큰 수가 들어오면 모자랍니다.

**반복문**은 같은 문을 조건이 참인 동안 되풀이해서 실행하는 문입니다. 반복문을 쓰면 "공격한다"는 문을 한 번만 적고 "몇 번 되풀이할지"는 조건으로 정합니다. 횟수가 입력으로 정해져도 문제가 없습니다. C#의 반복문은 `while`, `do-while`, `for`, `foreach` 네 가지이고, 배열을 도는 `foreach`는 Chapter 07에서 다룹니다.

### 06-2 반복문 세 가지 한눈에

| 반복문 | 모양 | 조건을 검사하는 때 | 본문이 실행되는 최소 횟수 | 잘 맞는 경우 |
|---|---|---|---|---|
| `while` | `while (조건식) { 본문 }` | 본문을 실행하기 전 | 0번 | 끝이 상태나 입력에 달려 있을 때 |
| `do-while` | `do { 본문 } while (조건식);` | 본문을 실행한 뒤 | 1번 | 메뉴처럼 일단 한 번은 보여 줘야 할 때 |
| `for` | `for (준비; 조건식; 변화) { 본문 }` | 본문을 실행하기 전 | 0번 | 횟수나 범위가 정해져 있을 때 |

세 반복문 모두 다음 세 가지 재료로 움직입니다.

| 재료 | 하는 일 | 예 |
|---|---|---|
| 준비 | 반복에 쓸 변수를 만들고 처음 값을 넣는다 | `int count = 1;` |
| 검사 | 조건식이 참이면 본문을 한 번 더 실행하고, 거짓이면 반복을 끝낸다 | `count <= 5` |
| 변화 | 본문을 실행할 때마다 변수를 바꿔 언젠가 조건이 거짓이 되게 한다 | `count++;` |

- **반복 변수**는 몇 번째인지, 어디까지 왔는지를 담아 조건 검사에 쓰는 변수입니다. 위 표의 `count`가 반복 변수입니다.
- **회차**는 본문이 한 번 실행되는 것을 말합니다. 본문이 세 번 실행되면 1회차, 2회차, 3회차가 있었다고 말합니다.

준비는 맨 처음 한 번만 하고, 그 뒤로는 검사, 본문, 변화가 검사가 거짓이 될 때까지 차례로 되풀이됩니다. 세 재료 가운데 하나라도 빠지거나 틀리면 반복이 한 번도 안 돌거나 끝나지 않습니다. 반복문을 쓸 때마다 준비, 검사, 변화가 어디에 있는지 먼저 확인합니다.

### 06-3 `while`

**`while`**은 조건식이 참인 동안 블록을 되풀이하는 반복문입니다. 모양은 `if`와 비슷하지만, `if`는 블록을 한 번 실행하고 끝나고 `while`은 블록이 끝나면 다시 조건식으로 돌아갑니다.

```text
while (조건식)
{
    본문
}
```

1. 조건식을 검사합니다.
2. 참이면 본문을 실행하고 1로 돌아갑니다.
3. 거짓이면 블록을 건너뛰고 `while` 다음 문으로 갑니다.

슬라임을 다섯 번 공격하는 코드를 `while`로 다시 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int count = 1;

        while (count <= 5)
        {
            Console.WriteLine($"{count}번째 공격! 슬라임에게 10의 피해");
            count++;
        }

        Console.WriteLine($"반복이 끝난 뒤 count: {count}");
    }
}
```

**실행 결과**

```text
1번째 공격! 슬라임에게 10의 피해
2번째 공격! 슬라임에게 10의 피해
3번째 공격! 슬라임에게 10의 피해
4번째 공격! 슬라임에게 10의 피해
5번째 공격! 슬라임에게 10의 피해
반복이 끝난 뒤 count: 6
```

- 출력하는 문은 한 번만 적었는데 다섯 줄이 나왔습니다.
- 세 재료는 준비 `int count = 1;`, 검사 `count <= 5`, 변화 `count++;`입니다.
- 반복이 끝난 뒤 `count`는 5가 아니라 6입니다.

실행 흐름을 그림으로 그리면 다음과 같습니다.

```text
        int count = 1;
              │
              ▼
     ┌──▶ count <= 5 ? ──거짓──▶ "반복이 끝난 뒤 count: 6" 출력
     │        │
     │        참
     │        ▼
     │   "N번째 공격!" 출력
     │        │
     │        ▼
     └─── count++;
```

회차마다 `count`가 어떻게 바뀌는지 표로 따라가 봅니다.

| 회차 | 검사할 때 `count` | `count <= 5` | 출력 | 본문이 끝난 뒤 `count` |
|---|---|---|---|---|
| 1 | 1 | 참 | 1번째 공격! | 2 |
| 2 | 2 | 참 | 2번째 공격! | 3 |
| 3 | 3 | 참 | 3번째 공격! | 4 |
| 4 | 4 | 참 | 4번째 공격! | 5 |
| 5 | 5 | 참 | 5번째 공격! | 6 |
| 없음 | 6 | 거짓 | 반복 끝 | 6 |

- 본문은 5번 실행되고 조건식은 6번 검사됩니다. 마지막 검사가 거짓이어야 반복이 끝나기 때문입니다.
- `count`가 6이 되어서야 `count <= 5`가 거짓이 되므로, 반복이 끝난 뒤 `count`는 6입니다.
- 공격 횟수를 바꾸려면 `5` 한 곳만 고치면 됩니다. `5` 대신 입력받은 변수를 쓰면 입력한 횟수만큼 공격합니다.

입력한 횟수만큼 공격하는 프로그램입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("공격 횟수: ");
        int attackCount = int.Parse(Console.ReadLine());

        int count = 1;
        while (count <= attackCount)
        {
            Console.WriteLine($"{count}번째 공격!");
            count++;
        }

        Console.WriteLine("공격 끝");
    }
}
```

**실행 결과** (입력: 4)

```text
공격 횟수: 4
1번째 공격!
2번째 공격!
3번째 공격!
4번째 공격!
공격 끝
```

- 06-1에서 `if`로는 할 수 없던 일입니다. 7을 넣으면 일곱 번, 100을 넣으면 백 번 공격합니다.
- `int.Parse(Console.ReadLine())` 줄의 초록 물결선은 Chapter 03에서 본 CS8604 경고입니다. 실행에는 문제가 없습니다.
- 0을 넣으면 첫 검사 `1 <= 0`이 거짓이라 본문이 한 번도 실행되지 않고 `공격 끝`만 나옵니다.

### 06-4 상태가 끝을 정하는 `while`

06-3에서는 "다섯 번"처럼 횟수가 먼저 정해져 있었습니다. 게임에서는 "몬스터가 쓰러질 때까지 공격한다"처럼 횟수는 모르고 끝나는 상태만 알 때가 많습니다. 이럴 때 `while`의 조건식에 상태를 적습니다.

슬라임의 체력은 50이고 한 번 공격할 때마다 12의 피해를 줍니다. 체력이 0보다 큰 동안 공격합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int monsterHp = 50;
        int damage = 12;
        int hitCount = 0;

        Console.WriteLine($"슬라임 등장! HP: {monsterHp}");

        while (monsterHp > 0)
        {
            monsterHp -= damage;
            hitCount++;
            if (monsterHp < 0)
            {
                monsterHp = 0;
            }
            Console.WriteLine($"{hitCount}번째 공격! 슬라임 HP: {monsterHp}");
        }

        Console.WriteLine($"슬라임을 쓰러뜨렸다! 공격 횟수: {hitCount}");
    }
}
```

**실행 결과**

```text
슬라임 등장! HP: 50
1번째 공격! 슬라임 HP: 38
2번째 공격! 슬라임 HP: 26
3번째 공격! 슬라임 HP: 14
4번째 공격! 슬라임 HP: 2
5번째 공격! 슬라임 HP: 0
슬라임을 쓰러뜨렸다! 공격 횟수: 5
```

- 코드 어디에도 "5번"이라는 숫자가 없습니다. 체력과 피해량이 공격 횟수를 정했습니다.
- 변화는 `monsterHp -= damage;`입니다. 체력이 회차마다 줄어서 언젠가 `monsterHp > 0`이 거짓이 됩니다.
- `hitCount`는 회차마다 1씩 늘려서 몇 번 반복했는지 세는 변수입니다. 반복 변수가 아니라 기록용입니다.
- 5회차에서 체력은 2 - 12 = -10이 됩니다. 체력이 음수로 보이지 않도록 `if`로 0에 맞춘 뒤 출력합니다.

| 회차 | 공격 전 HP | 공격 후 HP | 0에 맞춘 HP | `monsterHp > 0` |
|---|---|---|---|---|
| 1 | 50 | 38 | 38 | 참 |
| 2 | 38 | 26 | 26 | 참 |
| 3 | 26 | 14 | 14 | 참 |
| 4 | 14 | 2 | 2 | 참 |
| 5 | 2 | -10 | 0 | 거짓 |

`damage`를 25로 바꾸면 50 → 25 → 0으로 두 번 만에 끝납니다. 끝을 정하는 것이 횟수가 아니라 상태이므로, 상태를 바꾸는 값이 달라지면 반복 횟수도 저절로 달라집니다.

### 06-5 `do-while`

**`do-while`**은 본문을 먼저 한 번 실행하고 나서 조건식을 검사하는 반복문입니다.

```text
do
{
    본문
} while (조건식);
```

1. 본문을 실행합니다.
2. 조건식을 검사합니다.
3. 참이면 1로 돌아가고, 거짓이면 반복을 끝냅니다.

`while`과 달리 맨 끝의 `while (조건식)` 뒤에 세미콜론 `;`이 붙습니다.

**조건이 처음부터 거짓일 때**

두 반복문의 차이는 조건식이 처음부터 거짓일 때 드러납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 10;

        while (n < 5)
        {
            Console.WriteLine($"while 본문 실행: n = {n}");
            n++;
        }

        do
        {
            Console.WriteLine($"do-while 본문 실행: n = {n}");
            n++;
        } while (n < 5);

        Console.WriteLine($"끝: n = {n}");
    }
}
```

**실행 결과**

```text
do-while 본문 실행: n = 10
끝: n = 11
```

- `while`은 `10 < 5`를 먼저 검사해 거짓이므로 본문을 한 번도 실행하지 않았습니다.
- `do-while`은 본문을 먼저 실행해 한 줄을 출력하고 `n`을 11로 만든 뒤에 `11 < 5`를 검사했습니다. 거짓이므로 거기서 끝납니다.

```text
while                         do-while
  검사 ──거짓──▶ 끝              본문
   │참                           │
   ▼                             ▼
  본문 ──▶ 다시 검사             검사 ──거짓──▶ 끝
                                 │참
                                 └──▶ 다시 본문
```

**메뉴를 반복해서 보여 주기**

게임 메뉴는 고르기 전에 먼저 보여 줘야 합니다. 본문이 반드시 한 번은 실행되어야 하므로 `do-while`이 잘 맞습니다. 2를 고를 때까지 메뉴를 다시 보여 줍니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int menu = 0;

        do
        {
            Console.WriteLine("=== 메뉴 ===");
            Console.WriteLine("1. 슬라임 사냥");
            Console.WriteLine("2. 종료");
            Console.Write("선택: ");
            menu = int.Parse(Console.ReadLine());

            if (menu == 1)
            {
                Console.WriteLine("슬라임을 사냥했다!");
            }
        } while (menu != 2);

        Console.WriteLine("게임을 종료합니다.");
    }
}
```

**실행 결과** (입력: 1, 1, 2)

```text
=== 메뉴 ===
1. 슬라임 사냥
2. 종료
선택: 1
슬라임을 사냥했다!
=== 메뉴 ===
1. 슬라임 사냥
2. 종료
선택: 1
슬라임을 사냥했다!
=== 메뉴 ===
1. 슬라임 사냥
2. 종료
선택: 2
게임을 종료합니다.
```

- 메뉴를 보여 주고 입력을 받는 일이 본문에 있으므로, 조건을 검사하기 전에 반드시 한 번은 메뉴가 나옵니다.
- 1을 고르면 `menu != 2`가 참이라 메뉴가 다시 나오고, 2를 고르면 거짓이라 반복이 끝납니다.
- 3처럼 메뉴에 없는 번호를 넣어도 `menu != 2`가 참이므로 메뉴를 다시 보여 줍니다.

`do-while`을 쓸 때 자주 하는 실수가 두 가지 있습니다.

- `int menu`를 `do` 블록 안에서 만들면 빌드 오류 CS0103이 납니다. `while (menu != 2)`는 `do` 블록의 `}` 바깥에 있고, Chapter 05에서 다룬 것처럼 블록 안에서 만든 변수는 블록이 끝나면 쓸 수 없기 때문입니다. 조건식에 쓸 변수는 `do` 앞에서 만들고 본문에서는 대입만 합니다.
- 맨 끝의 `;`을 빠뜨리면 빌드 오류 CS1002가 납니다. `while` 반복문은 `while (조건식)` 뒤에 블록이 오고, `do-while`은 `while (조건식);`으로 문이 끝납니다.

### 06-6 `for`

06-3의 `while`에서 세 재료는 세 줄에 흩어져 있었습니다. 준비는 반복문 위에, 검사는 `while` 괄호 안에, 변화는 본문 맨 끝에 있습니다. 본문이 길어지면 변화가 어디 있는지 찾기 어렵고 빠뜨리기도 쉽습니다.

**`for`**는 준비, 검사, 변화를 괄호 안 세 칸에 모아 적는 반복문입니다. 칸과 칸은 세미콜론으로 나눕니다.

```text
for (준비; 조건식; 변화)
{
    본문
}

for (int i = 1; i <= 5; i++)
     ─────────  ──────  ───
       준비      검사    변화
```

실행 순서는 다음과 같습니다. 괄호 안에 적힌 순서와 실행 순서가 다르다는 점에 주의합니다.

1. 준비 칸을 실행합니다. 맨 처음 한 번만 실행됩니다.
2. 조건식을 검사합니다. 거짓이면 반복을 끝냅니다.
3. 참이면 본문을 실행합니다.
4. 변화 칸을 실행하고 2로 돌아갑니다.

1부터 5까지의 합을 `while`과 `for`로 각각 구해 비교합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int sumWhile = 0;
        int i = 1;
        while (i <= 5)
        {
            sumWhile += i;
            i++;
        }
        Console.WriteLine($"while로 구한 1~5의 합: {sumWhile}");

        int sumFor = 0;
        for (int j = 1; j <= 5; j++)
        {
            sumFor += j;
        }
        Console.WriteLine($"for로 구한 1~5의 합: {sumFor}");
    }
}
```

**실행 결과**

```text
while로 구한 1~5의 합: 15
for로 구한 1~5의 합: 15
```

- 두 반복문은 같은 일을 하고 결과도 같습니다.
- `while` 쪽은 `int i = 1;`, `i <= 5`, `i++;`가 세 곳에 있고, `for` 쪽은 `for (int j = 1; j <= 5; j++)` 한 줄에 모여 있습니다.
- `for` 본문에는 하려는 일 `sumFor += j;`만 남아서 읽기 쉽습니다.

`for` 쪽의 실행 순서를 단계별로 따라가 봅니다.

| 회차 | 검사 | 본문 뒤 `sumFor` | 변화 뒤 `j` |
|---|---|---|---|
| 준비 | 없음 | 0 | 1 |
| 1 | `1 <= 5` 참 | 1 | 2 |
| 2 | `2 <= 5` 참 | 3 | 3 |
| 3 | `3 <= 5` 참 | 6 | 4 |
| 4 | `4 <= 5` 참 | 10 | 5 |
| 5 | `5 <= 5` 참 | 15 | 6 |
| 없음 | `6 <= 5` 거짓 | 15 | 6 |

준비는 한 번, 검사는 6번, 본문과 변화는 5번씩 실행되었습니다. 변화 칸은 괄호 안에서 본문보다 앞에 적혀 있지만 본문이 끝난 뒤에 실행됩니다.

**`for`의 반복 변수는 반복문 안에서만 쓸 수 있다**

준비 칸에서 만든 변수 `j`는 `for` 문에 속한 변수라서 반복문이 끝나면 쓸 수 없습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int sum = 0;
        for (int j = 1; j <= 5; j++)
        {
            sum += j;
        }
        Console.WriteLine($"합: {sum}");
        Console.WriteLine($"마지막 j: {j}");
    }
}
```

**빌드 오류**

```text
Program.cs(13,37): error CS0103: 'j' 이름이 현재 컨텍스트에 없습니다.
```

준비 칸의 `int j`는 `for` 문의 블록에 속한 변수로 취급되어, `for`가 끝나는 `}`에서 사라집니다. 반복이 끝난 뒤에도 반복 변수가 필요하면 `int j;`를 `for` 앞에서 만들고 준비 칸에는 `j = 1`처럼 값만 넣습니다. 그러면 반복이 끝난 뒤 `j`를 출력할 수 있고, 값은 06-3의 `count`처럼 6입니다.

반대로 반복 변수가 `for` 안에서만 쓰이면 반복문마다 같은 이름 `i`를 다시 만들어 써도 됩니다. 앞 반복문의 `i`는 그 반복문이 끝날 때 사라지기 때문입니다.

### 06-7 `for`의 여러 모양

세 칸에 무엇을 적느냐에 따라 `for`는 여러 방향과 간격으로 셀 수 있습니다.

**거꾸로 세기**

준비 칸에서 큰 수로 시작하고, 조건을 `>=`로, 변화를 `i--`로 바꿉니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("전투 시작까지: ");
        for (int i = 5; i >= 1; i--)
        {
            Console.Write($"{i} ");
        }
        Console.WriteLine("시작!");
    }
}
```

**실행 결과**

```text
전투 시작까지: 5 4 3 2 1 시작!
```

- `i`가 5에서 시작해 1씩 줄어듭니다. `i`가 0이 되면 `0 >= 1`이 거짓이라 반복이 끝납니다.
- 거꾸로 셀 때 조건을 `i <= 1`로 쓰면 첫 검사 `5 <= 1`부터 거짓이라 한 번도 실행되지 않습니다. 세는 방향과 조건의 방향을 맞춥니다.

**2씩 건너뛰기**

변화 칸에 `i++` 대신 복합 대입 `i += 2`를 적으면 2씩 늘어납니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("홀수: ");
        for (int i = 1; i <= 9; i += 2)
        {
            Console.Write($"{i} ");
        }
        Console.WriteLine();

        Console.Write("5의 배수: ");
        for (int i = 5; i <= 30; i += 5)
        {
            Console.Write($"{i} ");
        }
        Console.WriteLine();
    }
}
```

**실행 결과**

```text
홀수: 1 3 5 7 9
5의 배수: 5 10 15 20 25 30
```

- 첫 반복문은 1에서 시작해 2씩 늘리므로 홀수만 나옵니다.
- 둘째 반복문은 5에서 시작해 5씩 늘리므로 5의 배수만 나옵니다. `if`로 하나하나 검사하지 않아도 됩니다.
- 두 반복문이 모두 `i`라는 이름을 쓰지만, 앞 `for`의 `i`는 그 반복문이 끝날 때 사라지므로 충돌하지 않습니다.

**`i < n`과 `i <= n`**

몇 번 반복하는지는 시작 값과 조건이 함께 정합니다. 같은 `n = 5`로 세 가지 반복문을 실행해 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int n = 5;

        Console.Write("i = 0부터, i < n  : ");
        for (int i = 0; i < n; i++)
        {
            Console.Write($"{i} ");
        }
        Console.WriteLine();

        Console.Write("i = 1부터, i <= n : ");
        for (int i = 1; i <= n; i++)
        {
            Console.Write($"{i} ");
        }
        Console.WriteLine();

        Console.Write("i = 1부터, i < n  : ");
        for (int i = 1; i < n; i++)
        {
            Console.Write($"{i} ");
        }
        Console.WriteLine();
    }
}
```

**실행 결과**

```text
i = 0부터, i < n  : 0 1 2 3 4
i = 1부터, i <= n : 1 2 3 4 5
i = 1부터, i < n  : 1 2 3 4
```

- 첫째와 둘째는 모두 5번 반복합니다. 0부터 세면 `<`, 1부터 세면 `<=`가 짝입니다.
- 셋째는 1부터 세면서 `<`를 써서 4번만 반복했습니다. 5번을 원했다면 한 번 모자랍니다.

이렇게 반복 횟수가 하나 많거나 하나 적은 실수를 **하나 차이 오류**(off-by-one error)라고 합니다. 빌드 오류가 나지 않고 결과만 조금 틀리기 때문에 찾기 어렵습니다. 반복문을 쓴 뒤에는 첫 회차와 마지막 회차의 반복 변수 값을 직접 따져 봅니다.

| 시작 | 조건 | 반복 변수가 갖는 값 | 반복 횟수 |
|---|---|---|---|
| `i = 0` | `i < n` | 0 \~ n-1 | n번 |
| `i = 1` | `i <= n` | 1 \~ n | n번 |
| `i = 1` | `i < n` | 1 \~ n-1 | n-1번 |
| `i = 0` | `i <= n` | 0 \~ n | n+1번 |

Chapter 07의 배열은 0번부터 번호를 매기므로 `i = 0`과 `i < n`의 짝을 자주 씁니다.

### 06-8 누적 패턴

반복문으로 자주 하는 일은 값을 하나씩 받아서 결과를 쌓아 가는 것입니다. 이것을 **누적**이라고 합니다. 누적에는 언제나 같은 세 단계가 있습니다.

1. 반복문 앞에서 결과를 담을 변수를 만들고 처음 값을 넣습니다.
2. 반복문 안에서 회차마다 결과 변수를 고칩니다.
3. 반복문이 끝난 뒤 결과 변수를 출력합니다.

**합계와 개수**

점수 다섯 개를 입력받아 합계와 평균, 60점 이상인 점수의 개수를 구합니다. 조건에 맞을 때만 1씩 늘리는 변수를 **카운터**라고 부릅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int sum = 0;
        int passCount = 0;

        for (int i = 1; i <= 5; i++)
        {
            Console.Write($"{i}번째 점수: ");
            int score = int.Parse(Console.ReadLine());
            sum += score;
            if (score >= 60)
            {
                passCount++;
            }
        }

        double average = (double)sum / 5;
        Console.WriteLine($"합계: {sum}");
        Console.WriteLine($"평균: {average:F1}");
        Console.WriteLine($"60점 이상: {passCount}개");
    }
}
```

**실행 결과** (입력: 80, 95, 70, 55, 100)

```text
1번째 점수: 80
2번째 점수: 95
3번째 점수: 70
4번째 점수: 55
5번째 점수: 100
합계: 400
평균: 80.0
60점 이상: 4개
```

| 회차 | 입력 `score` | 회차가 끝난 뒤 `sum` | 회차가 끝난 뒤 `passCount` |
|---|---|---|---|
| 시작 | 없음 | 0 | 0 |
| 1 | 80 | 80 | 1 |
| 2 | 95 | 175 | 2 |
| 3 | 70 | 245 | 3 |
| 4 | 55 | 300 | 3 |
| 5 | 100 | 400 | 4 |

- `sum`과 `passCount`는 반복문 앞에서 0으로 시작합니다. 아무것도 더하지 않은 합과 아직 하나도 세지 않은 개수는 0이기 때문입니다.
- `score`는 회차마다 새로 입력받는 값이라 반복문 안에서 만듭니다. `sum`을 반복문 안에서 만들면 회차마다 0으로 다시 만들어지고, 반복이 끝나면 쓸 수도 없습니다.
- 55를 입력한 4회차에서는 `score >= 60`이 거짓이라 `passCount`가 늘지 않습니다. 합계는 값을 더하고, 개수는 조건에 맞으면 1을 더합니다.
- 평균은 Chapter 04에서 배운 대로 `(double)`로 바꾼 뒤 나눕니다. 그냥 `sum / 5`를 쓰면 정수 나눗셈이 됩니다.

**최댓값**

몬스터 다섯 마리의 HP를 입력받아 가장 큰 값을 찾습니다. 지금까지 본 값 가운데 가장 큰 값을 `max`에 들고 다니다가, 더 큰 값이 나오면 바꿉니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int max = int.MinValue;

        for (int i = 1; i <= 5; i++)
        {
            Console.Write($"{i}번째 몬스터 HP: ");
            int hp = int.Parse(Console.ReadLine());
            if (hp > max)
            {
                max = hp;
            }
        }

        Console.WriteLine($"가장 높은 HP: {max}");
    }
}
```

**실행 결과** (입력: 70, 95, 80, 55, 90)

```text
1번째 몬스터 HP: 70
2번째 몬스터 HP: 95
3번째 몬스터 HP: 80
4번째 몬스터 HP: 55
5번째 몬스터 HP: 90
가장 높은 HP: 95
```

| 회차 | 입력 `hp` | `hp > max` | 회차가 끝난 뒤 `max` |
|---|---|---|---|
| 시작 | 없음 | 없음 | -2147483648 |
| 1 | 70 | 참 | 70 |
| 2 | 95 | 참 | 95 |
| 3 | 80 | 거짓 | 95 |
| 4 | 55 | 거짓 | 95 |
| 5 | 90 | 거짓 | 95 |

- `max`의 처음 값은 Chapter 02에서 본 `int.MinValue`입니다. 어떤 `int`를 넣어도 이 값보다 작지 않으므로 첫 입력이 반드시 `max`가 됩니다.
- 처음 값을 0으로 두면 입력이 모두 음수일 때 틀린 답 0이 나옵니다. 입력에 없던 값이 답이 되는 것입니다.
- 가장 작은 값을 구할 때는 거꾸로 `int.MaxValue`에서 시작하고 `hp < min`일 때 바꿉니다.

| 패턴 | 처음 값 | 회차마다 하는 일 |
|---|---|---|
| 합계 | `0` | `sum += 값;` |
| 개수 | `0` | 조건이 참이면 `count++;` |
| 최댓값 | `int.MinValue` | `값 > max`이면 `max = 값;` |
| 최솟값 | `int.MaxValue` | `값 < min`이면 `min = 값;` |

### 06-9 무한 루프

**무한 루프**는 조건식이 계속 참이라서 끝나지 않는 반복입니다. 대부분은 세 재료 가운데 하나가 잘못되어 생깁니다.

**원인 1: 변화를 빠뜨렸다**

06-3의 코드에서 횟수를 3으로 줄이고 `count++;`를 빠뜨렸습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int count = 1;

        while (count <= 3)
        {
            Console.WriteLine($"{count}번째 공격!");
        }

        Console.WriteLine("공격 끝");
    }
}
```

**실행 결과**

```text
1번째 공격!
1번째 공격!
1번째 공격!
1번째 공격!
1번째 공격!
1번째 공격!
```

출력은 멈추지 않고 같은 줄이 끝없이 이어집니다. `count`가 계속 1이라 `count <= 3`이 영원히 참이고, `공격 끝`은 나오지 않습니다.

**원인 2: 변화의 방향이 틀렸다**

1부터 5까지 세려고 `for (int i = 1; i <= 5; i--)`로 적고 본문에서 `Console.WriteLine(i);`를 실행하면 `1`, `0`, `-1`, `-2`, `-3`이 한 줄씩 끝없이 이어집니다. `i`가 1, 0, -1, -2처럼 작아지기만 하므로 `i <= 5`는 계속 참입니다. 엄밀히 말하면 `i`가 `int.MinValue`를 지나면 Chapter 04의 오버플로로 아주 큰 양수가 되어 반복이 끝나지만, 그때까지 약 21억 번을 돌기 때문에 사실상 끝나지 않습니다.

**원인 3: 조건식 뒤에 세미콜론을 붙였다**

Chapter 05의 `if (조건);` 실수는 반복문에서 더 큰 문제가 됩니다. `int n = 3;` 다음에 아래처럼 적으면 빌드 경고 CS0642(빈 문에 오류가 있는 것 같습니다)만 나오고 실행은 됩니다. 그런데 실행하면 아무것도 출력되지 않은 채 콘솔이 멈춰 있습니다.

```text
while (n > 0) ;          ← 본문은 빈 문 ; 하나
{                        ← 반복과 상관없는 블록, 반복이 끝나야 실행됨
    Console.WriteLine(n);
    n--;
}
```

`while (n > 0);`의 `;`이 "아무것도 하지 않는 빈 문"이 되어 반복문의 본문이 되었기 때문입니다. `n`을 줄이는 블록은 반복문 바깥의 평범한 블록이 되어 한 번도 실행되지 못하고, `n`은 계속 3이라 빈 문만 끝없이 되풀이됩니다.

**무한 루프 멈추기**

무한 루프에 빠진 프로그램은 스스로 끝나지 않으므로 직접 멈춰야 합니다.

1. 콘솔 창을 클릭해 앞으로 가져옵니다.
2. `Ctrl + C`를 누릅니다. 프로그램이 바로 끝납니다.
3. 멈추지 않으면 콘솔 창 오른쪽 위의 X 단추를 눌러 창을 닫습니다.

**일부러 만드는 무한 루프 `while (true)`**

조건식 자리에 `true`를 적으면 조건이 언제나 참인 반복문이 됩니다. 실수가 아니라 "끝나는 시점을 본문 안에서 정하겠다"는 뜻으로 일부러 씁니다. 본문 안에서 반복을 끝내는 방법은 06-10의 `break`입니다.

`break` 없이 `while (true)` 뒤에 문을 적으면 컴파일러가 알려 줍니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        while (true)
        {
            Console.WriteLine("반복");
        }
        Console.WriteLine("끝");
    }
}
```

**빌드 경고**

```text
Program.cs(11,9): warning CS0162: 접근할 수 없는 코드가 있습니다.
```

**실행 결과**

```text
반복
반복
반복
반복
```

- 반복을 빠져나올 방법이 없으므로 `Console.WriteLine("끝");`은 절대 실행되지 않습니다. 컴파일러가 이것을 미리 알아차려 CS0162 경고를 냅니다.
- 실행하면 `반복`이 끝없이 출력됩니다. `Ctrl + C`로 멈춥니다.

| 확인할 것 | 잘못된 예 | 고친 예 |
|---|---|---|
| 변화가 있는가 | 본문에 `count++;`가 없음 | 본문 끝에 `count++;` |
| 변화의 방향이 조건과 맞는가 | `i <= 5`인데 `i--` | `i <= 5`이면 `i++` |
| 조건식 뒤에 `;`이 없는가 | `while (n > 0);` | `while (n > 0)` |
| `while (true)`에 끝낼 방법이 있는가 | `break`가 없음 | 본문 안에 `if`와 `break` |

### 06-10 `break`

**`break`**는 자기를 감싸고 있는 가장 가까운 반복문을 즉시 끝내는 문입니다. 조건식이 아직 참이어도, 본문이 아직 남아 있어도 바로 반복문 다음 문으로 갑니다. Chapter 05에서 `switch`의 `case`를 끝낼 때 쓴 바로 그 `break`입니다.

**`while (true)`와 `break`**

0을 입력할 때까지 사냥을 반복합니다. 끝나는 조건을 본문 안의 `if`로 검사합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int gold = 0;

        while (true)
        {
            Console.Write("1: 사냥, 0: 종료 > ");
            int choice = int.Parse(Console.ReadLine());

            if (choice == 0)
            {
                break;
            }

            gold += 30;
            Console.WriteLine($"사냥 성공! 골드: {gold}");
        }

        Console.WriteLine($"최종 골드: {gold}");
    }
}
```

**실행 결과** (입력: 1, 1, 0)

```text
1: 사냥, 0: 종료 > 1
사냥 성공! 골드: 30
1: 사냥, 0: 종료 > 1
사냥 성공! 골드: 60
1: 사냥, 0: 종료 > 0
최종 골드: 60
```

- 3회차에 0을 입력하면 `break`가 실행되어 반복문이 바로 끝납니다. 그 아래의 `gold += 30;`과 `사냥 성공!` 출력은 실행되지 않습니다.
- `choice`는 입력받은 다음에야 알 수 있으므로, 조건을 `while` 괄호에 적기 어렵습니다. 이럴 때 `while (true)`로 돌리고 입력받은 직후에 `break`로 끝냅니다.

`break`는 가장 가까운 반복문 하나만 끝냅니다. 반복문 안에 반복문이 있으면 안쪽 반복문만 끝나고 바깥 반복문은 계속 돕니다. 06-13에서 실행해 봅니다.

**반복문 안의 `switch`에서 `break`**

반복문 안에 `switch`가 있으면 `break`가 가장 가까이 감싸는 것은 반복문이 아니라 `switch`입니다. 이때 `case` 안의 `break`는 `switch`만 끝내고 반복문은 끝내지 않습니다. 세 번 반복하는 메뉴에서 2회차에 0(종료)을 골라 봅니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        for (int round = 1; round <= 3; round++)
        {
            Console.Write($"[{round}회차] 1: 공격, 0: 종료 > ");
            int choice = int.Parse(Console.ReadLine());

            switch (choice)
            {
                case 1:
                    Console.WriteLine("공격!");
                    break;
                case 0:
                    Console.WriteLine("종료를 골랐습니다.");
                    break;
            }
        }

        Console.WriteLine("반복문이 끝났습니다.");
    }
}
```

**실행 결과** (입력: 1, 0, 1)

```text
[1회차] 1: 공격, 0: 종료 > 1
공격!
[2회차] 1: 공격, 0: 종료 > 0
종료를 골랐습니다.
[3회차] 1: 공격, 0: 종료 > 1
공격!
반복문이 끝났습니다.
```

- 2회차에 0을 골랐지만 3회차가 이어졌습니다. `case 0:`의 `break`는 `switch`를 끝냈을 뿐입니다.
- 반복문 안의 `switch`에서 반복까지 끝내려면, 반복을 계속할지 담는 `bool` 변수를 조건식에 씁니다.

`bool isRunning = true;`를 만들고 `while (isRunning)`으로 돌리다가, `case 0:` 안에서 `isRunning = false;`를 실행한 뒤 `break`로 `switch`를 빠져나옵니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        bool isRunning = true;
        int round = 1;

        while (isRunning)
        {
            Console.Write($"[{round}회차] 1: 공격, 0: 종료 > ");
            int choice = int.Parse(Console.ReadLine());

            switch (choice)
            {
                case 1:
                    Console.WriteLine("공격!");
                    break;
                case 0:
                    Console.WriteLine("종료를 골랐습니다.");
                    isRunning = false;
                    break;
            }

            round++;
        }

        Console.WriteLine("반복문이 끝났습니다.");
    }
}
```

**실행 결과** (입력: 1, 0)

```text
[1회차] 1: 공격, 0: 종료 > 1
공격!
[2회차] 1: 공격, 0: 종료 > 0
종료를 골랐습니다.
반복문이 끝났습니다.
```

- 2회차에 0을 고르면 `isRunning`이 `false`가 되고, `case 0:`의 `break`가 `switch`를 끝냅니다.
- 본문의 남은 `round++;`까지 실행한 뒤 조건식으로 돌아가면 `isRunning`이 거짓이므로 반복이 끝납니다. 3회차는 나오지 않습니다.

| `break`가 있는 곳 | 끝나는 것 |
|---|---|
| 반복문 본문 | 그 반복문 |
| 반복문 안의 `switch`의 `case` | 그 `switch`만, 반복은 계속 |
| 안쪽 반복문 본문 | 안쪽 반복문만, 바깥 반복은 계속 |

### 06-11 `continue`

**`continue`**는 이번 회차의 남은 본문을 건너뛰고 다음 회차로 넘어가는 문입니다. `break`는 반복문 전체를 끝내고, `continue`는 이번 한 회차만 끝냅니다.

| 반복문 | `continue` 다음에 실행되는 것 |
|---|---|
| `for` | 변화 칸, 그다음 조건식 검사 |
| `while` | 조건식 검사 |
| `do-while` | 조건식 검사 |

1부터 10까지 출력하되 3의 배수는 건너뜁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        for (int i = 1; i <= 10; i++)
        {
            if (i % 3 == 0)
            {
                continue;
            }
            Console.Write($"{i} ");
        }
        Console.WriteLine();
    }
}
```

**실행 결과**

```text
1 2 4 5 7 8 10
```

- `i`가 3, 6, 9일 때 `continue`가 실행되어 그 아래의 `Console.Write`를 건너뜁니다.
- `for`에서 `continue`를 만나면 변화 칸 `i++`로 가므로, 건너뛴 다음에도 `i`는 정상으로 늘어납니다.

같은 자리에 `continue` 대신 `break`를 쓰면 `1 2`만 출력됩니다. `i`가 3일 때 반복문 전체가 끝나서 4 이후는 검사조차 하지 않기 때문입니다.

```text
continue                       break
1 2 [3 건너뜀] 4 5 [6 건너뜀]   1 2 [3에서 반복 끝]
7 8 [9 건너뜀] 10
```

**`while`에서 `continue`를 쓸 때의 함정**

같은 일을 `while`로 옮기면서 `i++`를 본문 끝에 두었습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int i = 1;

        while (i <= 10)
        {
            if (i % 3 == 0)
            {
                continue;
            }
            Console.Write($"{i} ");
            i++;
        }
        Console.WriteLine();
    }
}
```

**실행 결과**

```text
1 2
```

`1 2`를 출력한 뒤 프로그램이 멈추지 않고 그대로 있습니다. `i`가 3이 되면 `continue`가 `i++`까지 건너뛰고 조건식으로 돌아갑니다. `i`는 계속 3이고, 3은 계속 3의 배수라서 같은 `continue`가 끝없이 되풀이되는 무한 루프입니다. `for`는 `continue` 뒤에도 변화 칸을 실행해 주지만 `while`은 그렇지 않습니다.

`while`에서는 변화를 `continue`보다 앞에 둡니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int i = 0;

        while (i < 10)
        {
            i++;
            if (i % 3 == 0)
            {
                continue;
            }
            Console.Write($"{i} ");
        }
        Console.WriteLine();
    }
}
```

**실행 결과**

```text
1 2 4 5 7 8 10
```

- `i++`가 본문 맨 앞에 있으므로 `continue`로 건너뛰어도 `i`는 이미 늘어난 뒤입니다.
- 본문에서 먼저 1을 더하므로 시작 값을 0으로, 조건을 `i < 10`으로 바꿨습니다. 본문에서 쓰는 `i`는 1부터 10까지입니다.

### 06-12 입력 검증 반복

사용자는 언제든 엉뚱한 값을 넣을 수 있습니다. 메뉴 번호가 1\~3인데 5를 넣으면, 올바른 값이 들어올 때까지 다시 물어야 합니다. 입력을 검사해 틀리면 다시 받는 반복을 **입력 검증 반복**이라고 합니다.

```text
do
{
    묻고 입력받기
    틀렸으면 안내 출력
} while (틀린 값인가);
```

질문은 적어도 한 번 해야 하므로 `do-while`이 잘 맞습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int job = 0;

        do
        {
            Console.Write("직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > ");
            job = int.Parse(Console.ReadLine());

            if (job < 1 || job > 3)
            {
                Console.WriteLine("1부터 3 사이의 번호를 입력하세요.");
            }
        } while (job < 1 || job > 3);

        switch (job)
        {
            case 1:
                Console.WriteLine("전사가 되었습니다.");
                break;
            case 2:
                Console.WriteLine("마법사가 되었습니다.");
                break;
            case 3:
                Console.WriteLine("궁수가 되었습니다.");
                break;
        }
    }
}
```

**실행 결과** (입력: 5, 0, 2)

```text
직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > 5
1부터 3 사이의 번호를 입력하세요.
직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > 0
1부터 3 사이의 번호를 입력하세요.
직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > 2
마법사가 되었습니다.
```

- 5와 0은 범위를 벗어나므로 안내를 출력하고, 조건식 `job < 1 || job > 3`이 참이라 다시 묻습니다.
- 2는 범위 안이라 안내도 나오지 않고 조건식도 거짓이 되어 반복이 끝납니다.
- 반복문이 끝난 시점에는 `job`이 1, 2, 3 가운데 하나라는 것이 보장됩니다. 그래서 `switch`에 `default`를 두지 않았습니다.

같은 일을 `while (true)`와 `break`로도 쓸 수 있습니다. 입력받은 직후 올바른 값이면 `break`로 나가고, 아니면 안내를 출력합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int job = 0;

        while (true)
        {
            Console.Write("직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > ");
            job = int.Parse(Console.ReadLine());

            if (job >= 1 && job <= 3)
            {
                break;
            }

            Console.WriteLine("1부터 3 사이의 번호를 입력하세요.");
        }

        Console.WriteLine($"고른 번호: {job}");
    }
}
```

**실행 결과** (입력: 5, 2)

```text
직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > 5
1부터 3 사이의 번호를 입력하세요.
직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > 2
고른 번호: 2
```

- 범위 검사를 `if` 한 곳에만 적어서, `do-while` 쪽처럼 같은 조건식을 두 번 적지 않아도 됩니다.
- `do-while` 쪽은 "틀린 값인가"(`job < 1 || job > 3`)를, `while (true)` 쪽은 "올바른 값인가"(`job >= 1 && job <= 3`)를 검사합니다. 두 조건은 서로 반대이므로 옮겨 쓸 때 섞지 않도록 주의합니다.
- `job`은 반복이 끝난 뒤에도 쓰므로 `while` 앞에서 만듭니다.

**숫자가 아닌 입력**

검증 반복은 범위를 벗어난 숫자는 걸러 내지만, 숫자가 아닌 글자는 걸러 내지 못합니다. 위 프로그램에 `abc`를 넣어 봅니다.

**실행 결과** (입력: abc)

```text
직업을 고르세요. 1: 전사, 2: 마법사, 3: 궁수 > abc
Unhandled exception. System.FormatException: The input string 'abc' was not in a correct format.
```

`int.Parse`가 `abc`를 숫자로 바꾸지 못해 Chapter 03에서 본 `FormatException`으로 프로그램이 멈춥니다. 검사하는 `if`까지 가 보지도 못합니다. 지금은 숫자만 입력하고, 숫자가 아닌 입력을 걸러 내는 `int.TryParse`는 Chapter 08에서 다룹니다.

### 06-13 중첩 반복문

반복문의 본문에는 어떤 문이든 올 수 있으므로 반복문도 올 수 있습니다. 반복문 안에 반복문이 있는 것을 **중첩 반복문**이라고 합니다. 바깥 반복문이 한 회차를 돌 때마다 안쪽 반복문은 처음부터 끝까지 다 돕니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        for (int i = 1; i <= 3; i++)
        {
            Console.Write($"바깥 {i}회차: ");
            for (int j = 1; j <= 4; j++)
            {
                Console.Write($"{j} ");
            }
            Console.WriteLine();
        }
    }
}
```

**실행 결과**

```text
바깥 1회차: 1 2 3 4
바깥 2회차: 1 2 3 4
바깥 3회차: 1 2 3 4
```

- 바깥 반복문은 3번, 안쪽 반복문의 본문은 회차마다 4번씩 모두 3 × 4 = 12번 실행됩니다.
- 안쪽 `j`는 바깥 회차마다 1부터 다시 시작합니다. 안쪽 `for`에 도착할 때마다 준비 칸 `int j = 1`이 새로 실행되기 때문입니다.
- `Console.WriteLine();`은 안쪽 반복문이 끝난 뒤, 바깥 반복문 본문의 마지막에 있으므로 바깥 회차마다 한 번씩 줄을 바꿉니다.

**구구단**

바깥 반복문으로 단(2\~9)을, 안쪽 반복문으로 곱하는 수(1\~9)를 돌리면 구구단이 됩니다. 안쪽 본문이 몇 번 실행되는지도 셉니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        int count = 0;

        for (int dan = 2; dan <= 9; dan++)
        {
            Console.Write($"{dan}단:");
            for (int i = 1; i <= 9; i++)
            {
                Console.Write($"{dan * i,4}");
                count++;
            }
            Console.WriteLine();
        }

        Console.WriteLine($"계산한 곱셈: {count}개");
    }
}
```

**실행 결과**

```text
2단:   2   4   6   8  10  12  14  16  18
3단:   3   6   9  12  15  18  21  24  27
4단:   4   8  12  16  20  24  28  32  36
5단:   5  10  15  20  25  30  35  40  45
6단:   6  12  18  24  30  36  42  48  54
7단:   7  14  21  28  35  42  49  56  63
8단:   8  16  24  32  40  48  56  64  72
9단:   9  18  27  36  45  54  63  72  81
계산한 곱셈: 72개
```

- 한 줄이 한 단입니다. 바깥 `dan`이 줄을, 안쪽 `i`가 줄 안의 칸을 정합니다.
- `{dan * i,4}`는 Chapter 02의 칸 너비 지정으로, 값을 4칸 오른쪽 정렬로 출력해 세로줄을 맞춥니다.
- 바깥 8회차 × 안쪽 9회차 = 72번입니다. 중첩 반복문의 전체 실행 횟수는 두 반복 횟수의 곱입니다.

**안쪽과 바깥의 반복 변수 이름**

바깥이 `for (int i = 1; ...)`인데 안쪽도 `for (int i = 1; ...)`로 쓰면 빌드 오류 CS0136이 납니다. 안쪽 반복문은 바깥 반복문의 블록 안에 있으므로 바깥 `i`가 아직 살아 있기 때문입니다. Chapter 05에서 바깥 블록의 변수와 같은 이름을 안쪽 블록에서 선언했을 때와 같은 오류입니다. 안쪽 반복 변수는 `j`나 `dan`, `col`처럼 다른 이름으로 짓습니다.

**중첩 반복문 안의 `break`**

`break`는 가장 가까운 반복문 하나만 끝냅니다. 중첩 반복문의 안쪽에서 `break`를 실행해 봅니다. 단마다 곱이 20을 넘으면 그 단의 출력을 멈춥니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        for (int dan = 2; dan <= 4; dan++)
        {
            Console.Write($"{dan}단: ");
            for (int i = 1; i <= 9; i++)
            {
                int result = dan * i;
                if (result > 20)
                {
                    break;
                }
                Console.Write($"{result} ");
            }
            Console.WriteLine();
        }
        Console.WriteLine("바깥 반복문도 끝");
    }
}
```

**실행 결과**

```text
2단: 2 4 6 8 10 12 14 16 18
3단: 3 6 9 12 15 18
4단: 4 8 12 16 20
바깥 반복문도 끝
```

- 3단에서 `3 × 7 = 21`이 20을 넘자 `break`가 실행되어 안쪽 반복문이 끝났습니다.
- 바깥 반복문은 끝나지 않고 4단으로 넘어갔습니다. `break`가 끝낸 것은 가장 가까운 안쪽 `for` 하나입니다.
- 2단은 마지막 18까지 20을 넘지 않으므로 `break` 없이 9번을 다 돕니다.

### 06-14 별로 사각형 그리기

중첩 반복문으로 콘솔에 그림을 그릴 수 있습니다. `for (int col = 1; col <= 5; col++)` 안에서 `Console.Write("*");`를 실행하면 `Console.Write`가 줄을 바꾸지 않으므로 같은 줄에 별 다섯 개 `*****`가 이어집니다. 이 한 줄을 여러 번 그리면 사각형이 됩니다. "한 줄 그리기"를 바깥 반복문으로 감싸고, 한 줄을 다 그릴 때마다 `Console.WriteLine();`으로 줄을 바꿉니다. 줄 수와 칸 수는 입력받습니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("줄 수: ");
        int rows = int.Parse(Console.ReadLine());
        Console.Write("칸 수: ");
        int cols = int.Parse(Console.ReadLine());

        for (int row = 1; row <= rows; row++)
        {
            for (int col = 1; col <= cols; col++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }
}
```

**실행 결과** (입력: 3, 5)

```text
줄 수: 3
칸 수: 5
*****
*****
*****
```

| 부분 | 맡은 일 |
|---|---|
| 바깥 `for` (`row`) | 몇 번째 줄인지, 줄 수만큼 반복 |
| 안쪽 `for` (`col`) | 한 줄 안에서 별을 칸 수만큼 출력 |
| 안쪽 `for` 뒤의 `Console.WriteLine();` | 한 줄을 다 그린 뒤 다음 줄로 |

바깥 반복문 안의 `Console.WriteLine();`을 빠뜨리면 3줄 5칸에서 별 15개가 `***************`처럼 모두 한 줄에 붙어 나옵니다. 줄을 바꾸는 문은 안쪽 반복문 바깥, 바깥 반복문 안쪽에 있어야 합니다.

### 06-15 줄마다 개수가 다른 모양

사각형은 줄마다 별 개수가 같았습니다. 줄마다 별 개수가 달라지는 모양은 "몇 번째 줄에 별이 몇 개인가"를 표로 적어 규칙을 찾은 뒤, 그 규칙을 안쪽 반복문의 조건식에 넣습니다.

**직각삼각형**

| 줄 `row` | 별 개수 |
|---|---|
| 1 | 1 |
| 2 | 2 |
| 3 | 3 |
| 4 | 4 |
| 5 | 5 |

별 개수가 줄 번호와 같습니다. 안쪽 반복문의 조건을 `star <= row`로 씁니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("높이: ");
        int height = int.Parse(Console.ReadLine());

        for (int row = 1; row <= height; row++)
        {
            for (int star = 1; star <= row; star++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }
}
```

**실행 결과** (입력: 5)

```text
높이: 5
*
**
***
****
*****
```

- 1번째 줄에서는 `star <= 1`이라 별 1개, 5번째 줄에서는 `star <= 5`라 별 5개입니다.
- 사각형과 달라진 곳은 안쪽 조건식의 `cols`가 `row`로 바뀐 것 하나뿐입니다. 안쪽 반복 횟수가 바깥 반복 변수에 따라 달라집니다.

**역삼각형**

| 줄 `row` | 별 개수 | `height - row + 1` (높이 5) |
|---|---|---|
| 1 | 5 | 5 - 1 + 1 = 5 |
| 2 | 4 | 5 - 2 + 1 = 4 |
| 3 | 3 | 5 - 3 + 1 = 3 |
| 4 | 2 | 5 - 4 + 1 = 2 |
| 5 | 1 | 5 - 5 + 1 = 1 |

줄이 하나 내려갈 때마다 별이 하나씩 줄어듭니다. 별 개수는 `height - row + 1`입니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("높이: ");
        int height = int.Parse(Console.ReadLine());

        for (int row = 1; row <= height; row++)
        {
            for (int star = 1; star <= height - row + 1; star++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }
}
```

**실행 결과** (입력: 5)

```text
높이: 5
*****
****
***
**
*
```

- 바깥 반복문을 거꾸로 세어 `for (int row = height; row >= 1; row--)`로 쓰고 안쪽은 직각삼각형처럼 `star <= row`로 써도 같은 모양이 나옵니다. 규칙을 바깥 반복문에 넣느냐 안쪽 조건식에 넣느냐의 차이입니다.
- 별을 오른쪽에 붙이려면 한 줄 안에서 공백을 출력하는 반복문을 별을 출력하는 반복문보다 먼저 둡니다. 공백 개수도 표로 규칙을 찾습니다.
- 줄마다 다른 모양은 언제나 같은 순서로 풉니다. 표를 그린다, 줄 번호와 개수 사이의 식을 찾는다, 그 식을 안쪽 반복문의 조건에 넣는다.

## 연습문제

입력을 받는 문제의 출력 예는 입력한 값까지 보이는 콘솔 화면입니다. 입력에는 숫자만 넣습니다.

### 쉬움

#### 1. 1부터 N까지의 합

정수 N을 입력받아 1부터 N까지의 합을 `for`로 구해 출력하세요.

**입력 예**

```text
10
```

**출력 예**

```text
N: 10
1부터 10까지의 합: 55
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("N: ");
        int n = int.Parse(Console.ReadLine());

        int sum = 0;
        for (int i = 1; i <= n; i++)
        {
            sum += i;
        }

        Console.WriteLine($"1부터 {n}까지의 합: {sum}");
    }
}
```

- 합계는 0에서 시작하고 회차마다 반복 변수 `i`를 더합니다.
- 1부터 N까지 N번 돌아야 하므로 `i = 1`과 `i <= n`이 짝입니다.

</details>

#### 2. 구구단 한 단

단을 입력받아 그 단을 `단 x 곱하는 수 = 결과` 모양으로 1부터 9까지 출력하세요.

**입력 예**

```text
7
```

**출력 예**

```text
단: 7
7 x 1 = 7
7 x 2 = 14
7 x 3 = 21
7 x 4 = 28
7 x 5 = 35
7 x 6 = 42
7 x 7 = 49
7 x 8 = 56
7 x 9 = 63
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("단: ");
        int dan = int.Parse(Console.ReadLine());

        for (int i = 1; i <= 9; i++)
        {
            Console.WriteLine($"{dan} x {i} = {dan * i}");
        }
    }
}
```

- 단은 바뀌지 않고 곱하는 수 `i`만 1부터 9까지 바뀝니다.

</details>

#### 3. 0이 나올 때까지 골드 줍기

주운 골드를 계속 입력받다가 0이 들어오면 멈추고, 몇 번 주웠는지와 골드의 합을 출력하세요. `while (true)`와 `break`를 씁니다.

**입력 예**

```text
30
15
50
0
```

**출력 예**

```text
주운 골드: 30
주운 골드: 15
주운 골드: 50
주운 골드: 0
3번 주워서 모두 95골드
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int total = 0;
        int count = 0;

        while (true)
        {
            Console.Write("주운 골드: ");
            int gold = int.Parse(Console.ReadLine());

            if (gold == 0)
            {
                break;
            }

            total += gold;
            count++;
        }

        Console.WriteLine($"{count}번 주워서 모두 {total}골드");
    }
}
```

- 0을 입력하면 `break`가 먼저 실행되어 0은 합계에도 개수에도 들어가지 않습니다.
- 몇 번 입력할지 미리 모르므로 `for`보다 `while (true)`가 잘 맞습니다.

</details>

#### 4. 3의 배수 건너뛰기

정수 N을 입력받아 1부터 N까지 출력하되 3의 배수는 `continue`로 건너뛰고, 마지막에 출력한 수의 개수를 출력하세요.

**입력 예**

```text
10
```

**출력 예**

```text
N: 10
1 2 4 5 7 8 10
출력한 수: 7개
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("N: ");
        int n = int.Parse(Console.ReadLine());

        int count = 0;
        for (int i = 1; i <= n; i++)
        {
            if (i % 3 == 0)
            {
                continue;
            }
            Console.Write($"{i} ");
            count++;
        }
        Console.WriteLine();

        Console.WriteLine($"출력한 수: {count}개");
    }
}
```

- `continue`가 `Console.Write`와 `count++`를 함께 건너뛰므로, 개수에는 출력한 수만 들어갑니다.
- `for`에서는 `continue` 뒤에도 `i++`가 실행되어 무한 루프가 생기지 않습니다.

</details>

#### 5. 가장 약한 몬스터

몬스터 다섯 마리의 HP를 입력받아 가장 낮은 HP를 출력하세요.

**입력 예**

```text
70
95
40
55
90
```

**출력 예**

```text
1번째 몬스터 HP: 70
2번째 몬스터 HP: 95
3번째 몬스터 HP: 40
4번째 몬스터 HP: 55
5번째 몬스터 HP: 90
가장 낮은 HP: 40
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int min = int.MaxValue;

        for (int i = 1; i <= 5; i++)
        {
            Console.Write($"{i}번째 몬스터 HP: ");
            int hp = int.Parse(Console.ReadLine());
            if (hp < min)
            {
                min = hp;
            }
        }

        Console.WriteLine($"가장 낮은 HP: {min}");
    }
}
```

- 최솟값은 `int.MaxValue`에서 시작합니다. 어떤 입력도 이 값보다 크지 않으므로 첫 입력이 반드시 `min`이 됩니다.
- 처음 값을 0으로 두면 입력이 모두 양수일 때 입력에 없던 0이 답으로 나옵니다.

</details>

### 보통

#### 6. 자릿수의 합

0보다 큰 정수를 입력받아 각 자리 숫자의 합을 출력하세요. `n % 10`은 일의 자리 숫자이고, `n / 10`은 일의 자리를 떼어 낸 수입니다.

**입력 예**

```text
4096
```

**출력 예**

```text
정수: 4096
자릿수의 합: 19
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("정수: ");
        int n = int.Parse(Console.ReadLine());

        int sum = 0;
        while (n > 0)
        {
            sum += n % 10;
            n /= 10;
        }

        Console.WriteLine($"자릿수의 합: {sum}");
    }
}
```

| 회차 | 검사할 때 `n` | `n % 10` | 회차가 끝난 뒤 `sum` | 회차가 끝난 뒤 `n` |
|---|---|---|---|---|
| 1 | 4096 | 6 | 6 | 409 |
| 2 | 409 | 9 | 15 | 40 |
| 3 | 40 | 0 | 15 | 4 |
| 4 | 4 | 4 | 19 | 0 |

- 자릿수가 몇 개인지 미리 모르므로, `n`이 0이 될 때까지 도는 `while`을 씁니다. `n /= 10`이 변화입니다.

</details>

#### 7. 고블린과 연속 전투

용사의 공격력을 입력받아 용사와 고블린이 번갈아 공격하게 하세요. 용사 HP는 50, 고블린 HP는 60, 고블린 공격력은 12입니다. 턴마다 용사가 먼저 공격하고, 고블린이 살아 있으면 고블린이 공격합니다. HP는 0 아래로 내려가지 않게 출력하고, 어느 한쪽의 HP가 0이 되면 결과를 출력하세요.

**입력 예**

```text
15
```

**출력 예**

```text
용사 공격력: 15
[1턴] 용사의 공격! 고블린 HP: 45
[1턴] 고블린의 공격! 용사 HP: 38
[2턴] 용사의 공격! 고블린 HP: 30
[2턴] 고블린의 공격! 용사 HP: 26
[3턴] 용사의 공격! 고블린 HP: 15
[3턴] 고블린의 공격! 용사 HP: 14
[4턴] 용사의 공격! 고블린 HP: 0
고블린을 쓰러뜨렸다! 4턴 만에 승리
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("용사 공격력: ");
        int heroAtk = int.Parse(Console.ReadLine());

        int heroHp = 50;
        int goblinHp = 60;
        int goblinAtk = 12;
        int turn = 0;

        while (heroHp > 0 && goblinHp > 0)
        {
            turn++;

            goblinHp -= heroAtk;
            if (goblinHp < 0)
            {
                goblinHp = 0;
            }
            Console.WriteLine($"[{turn}턴] 용사의 공격! 고블린 HP: {goblinHp}");
            if (goblinHp == 0)
            {
                break;
            }

            heroHp -= goblinAtk;
            if (heroHp < 0)
            {
                heroHp = 0;
            }
            Console.WriteLine($"[{turn}턴] 고블린의 공격! 용사 HP: {heroHp}");
        }

        if (heroHp > 0)
        {
            Console.WriteLine($"고블린을 쓰러뜨렸다! {turn}턴 만에 승리");
        }
        else
        {
            Console.WriteLine("용사가 쓰러졌다...");
        }
    }
}
```

- 반복은 두 HP가 모두 0보다 클 동안만 돕니다. 끝을 정하는 것이 횟수가 아니라 두 상태입니다.
- 고블린이 쓰러진 턴에는 고블린이 공격하면 안 되므로, 용사의 공격 직후에 `break`로 빠져나옵니다.
- 공격력 10을 넣으면 5턴에 용사의 HP가 0이 되어 `용사가 쓰러졌다...`가 나옵니다.

</details>

#### 8. 오른쪽 정렬 직각삼각형

높이를 입력받아 별을 오른쪽에 붙인 직각삼각형을 출력하세요. 한 줄 안에서 공백을 먼저 출력하고 별을 출력합니다.

**입력 예**

```text
4
```

**출력 예**

```text
높이: 4
   *
  **
 ***
****
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("높이: ");
        int height = int.Parse(Console.ReadLine());

        for (int row = 1; row <= height; row++)
        {
            for (int space = 1; space <= height - row; space++)
            {
                Console.Write(" ");
            }
            for (int star = 1; star <= row; star++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }
}
```

- 높이 4에서 줄마다 공백은 3, 2, 1, 0개, 별은 1, 2, 3, 4개입니다. 공백은 `height - row`개, 별은 `row`개입니다.
- 바깥 반복문 하나 안에 공백 반복문과 별 반복문이 차례로 있습니다.
- 마지막 줄은 공백이 0개라 첫 검사 `1 <= 0`이 거짓이 되어 공백 반복문이 한 번도 돌지 않습니다.

</details>

### 어려움

#### 9. 피라미드

높이를 입력받아 별 피라미드를 출력하세요. 줄마다 별이 2개씩 늘어나고, 가운데가 맞도록 앞에 공백을 출력합니다.

**입력 예**

```text
4
```

**출력 예**

```text
높이: 4
   *
  ***
 *****
*******
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        Console.Write("높이: ");
        int height = int.Parse(Console.ReadLine());

        for (int row = 1; row <= height; row++)
        {
            for (int space = 1; space <= height - row; space++)
            {
                Console.Write(" ");
            }
            for (int star = 1; star <= 2 * row - 1; star++)
            {
                Console.Write("*");
            }
            Console.WriteLine();
        }
    }
}
```

| 줄 `row` | 공백 `height - row` | 별 `2 * row - 1` |
|---|---|---|
| 1 | 3 | 1 |
| 2 | 2 | 3 |
| 3 | 1 | 5 |
| 4 | 0 | 7 |

- 공백은 8번 문제와 같고, 별 개수만 1, 3, 5, 7로 바뀝니다. 2씩 늘어나므로 식은 `2 * row`에 1을 뺀 `2 * row - 1`입니다.
- 별 뒤의 공백은 출력하지 않아도 모양이 같으므로 줄마다 별을 다 출력하면 바로 줄을 바꿉니다.

</details>

#### 10. 숫자 맞히기

정답 37을 코드에 정해 두고, 1부터 100 사이의 수를 입력받아 맞힐 때까지 반복하세요. 입력이 정답보다 크면 `다운`, 작으면 `업`을 출력하고, 맞히면 몇 번 만에 맞혔는지 출력합니다.

**입력 예**

```text
50
25
40
37
```

**출력 예**

```text
1부터 100 사이의 수: 50
다운
1부터 100 사이의 수: 25
업
1부터 100 사이의 수: 40
다운
1부터 100 사이의 수: 37
정답! 4번 만에 맞혔습니다.
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static void Main()
    {
        int answer = 37;
        int guess = 0;
        int tries = 0;

        do
        {
            Console.Write("1부터 100 사이의 수: ");
            guess = int.Parse(Console.ReadLine());
            tries++;

            if (guess > answer)
            {
                Console.WriteLine("다운");
            }
            else if (guess < answer)
            {
                Console.WriteLine("업");
            }
        } while (guess != answer);

        Console.WriteLine($"정답! {tries}번 만에 맞혔습니다.");
    }
}
```

- 적어도 한 번은 물어야 하므로 `do-while`을 쓰고, 조건식에 쓰는 `guess`는 `do` 앞에서 만듭니다.
- 시도 횟수 `tries`는 입력을 받을 때마다 1씩 늘리는 카운터입니다.
- 맞히면 `if`와 `else if`가 모두 거짓이라 아무것도 출력하지 않고, 조건식 `guess != answer`도 거짓이 되어 반복이 끝납니다.

</details>

---

[<< 이전 문서](./05-condition-branch.md) / [다음 문서 >>](./07-array.md)

[상위 문서로 돌아가기](./README.md)
