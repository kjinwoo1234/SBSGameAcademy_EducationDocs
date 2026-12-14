# Chapter 21 순열과 되돌리기

## 학습 목표
- 여러 개를 늘어놓는 모든 순서를 재귀로 만들고, 그 가짓수를 곱셈으로 설명할 수 있다.
- 사용 표시 배열을 켰다가 돌아올 때 꺼서, 하나의 배열로 모든 갈래를 시험할 수 있다.
- 모든 순서를 시험해 가장 좋은 결과를 찾고, 안 되는 갈래를 일찍 끊어 호출 횟수를 줄일 수 있다.
- 개수가 늘 때 순서의 가짓수가 얼마나 빨리 커지는지 설명하고, 전부 시험해도 되는 크기를 가늠할 수 있다.

## 본문

### 21-1 늘어놓는 순서 세기

마법사가 불, 얼음, 번개 룬을 하나씩 가지고 있습니다. 룬 세 개를 제단의 세 칸에 차례로 놓으면 주문이 완성되는데, 놓는 순서에 따라 다른 주문이 됩니다. 만들 수 있는 주문은 모두 몇 가지일까요? 손으로 전부 적어 봅시다.

```text
불 얼음 번개
불 번개 얼음
얼음 불 번개
얼음 번개 불
번개 불 얼음
번개 얼음 불
```

여섯 가지입니다. 이렇게 여러 개를 **순서를 따져 한 줄로 늘어놓은 것** 하나하나를 **순열**이라고 합니다. `불 얼음 번개`와 `얼음 불 번개`는 들어 있는 룬은 같지만 순서가 다르므로 서로 다른 순열입니다.

빠뜨리지 않고 적으려면 칸을 앞에서부터 하나씩 정하면 됩니다. 0번 칸에 놓을 룬을 고르고, 남은 것 가운데 1번 칸에 놓을 룬을 고르고, 마지막 남은 것을 2번 칸에 놓습니다. 고르는 갈래를 그림으로 그리면 아래와 같습니다.

```text
0번 칸        1번 칸        2번 칸
불 ─────┬─ 얼음 ───── 번개
        └─ 번개 ───── 얼음
얼음 ───┬─ 불 ─────── 번개
        └─ 번개 ───── 불
번개 ───┬─ 불 ─────── 얼음
        └─ 얼음 ───── 불
```

0번 칸에는 세 가지를 놓을 수 있습니다. 하나를 놓고 나면 1번 칸에는 두 가지가 남고, 2번 칸에는 한 가지만 남습니다. 그래서 가짓수는 `3 × 2 × 1 = 6`입니다. 룬이 네 개라면 `4 × 3 × 2 × 1 = 24`가지입니다. Chapter 05에서 만든 팩토리얼이 바로 이 곱셈입니다. n개를 늘어놓는 순서는 n!가지입니다.

세 개는 손으로 적을 수 있지만 여섯 개만 되어도 720가지라 손으로는 어렵습니다. 위 그림의 갈래를 프로그램이 대신 따라가게 만들어 봅시다.

### 21-2 칸을 하나씩 채우는 재귀

그림을 다시 보면 같은 일이 되풀이됩니다. 「이 칸에 하나를 놓고, 다음 칸부터는 같은 방법으로 채운다」입니다. Chapter 05에서 같은 문제의 더 작은 판으로 답을 설명하는 것이 재귀라고 했습니다. 「`depth`번 칸부터 끝까지 채우기」는 「`depth`번 칸에 하나를 놓고, `depth + 1`번 칸부터 끝까지 채우기」로 설명할 수 있습니다. 채울 칸이 없으면 한 줄이 완성된 것이므로 거기서 멈춥니다.

먼저 「남은 것 가운데」라는 조건은 빼고, 칸마다 세 룬을 모두 놓아 보는 것부터 만듭니다. 줄이 많이 나오므로 처음 다섯 줄만 찍고 개수를 셉니다. 개수는 Chapter 05에서 호출 횟수를 셀 때처럼 `static` 필드에 담습니다.

```csharp
using System;

class Program
{
    static int count = 0;

    static void Fill(string[] runes, string[] line, int depth)
    {
        if (depth == line.Length)
        {
            count++;
            if (count <= 5)
            {
                Console.WriteLine(string.Join(" ", line));
            }
            return;
        }

        for (int i = 0; i < runes.Length; i++)
        {
            line[depth] = runes[i];
            Fill(runes, line, depth + 1);
        }
    }

    static void Main()
    {
        string[] runes = { "불", "얼음", "번개" };
        string[] line = new string[3];

        Fill(runes, line, 0);
        Console.WriteLine("...");
        Console.WriteLine($"모두 {count}가지");
    }
}
```

**예상 출력**

```text
불 불 불
불 불 얼음
불 불 번개
불 얼음 불
불 얼음 얼음
...
모두 27가지
```

**코드 해석**
- `line`은 지금 만들고 있는 한 줄입니다. `depth`는 이번 호출이 채울 칸 번호입니다.
- `for`가 `depth`번 칸에 룬을 하나씩 놓아 보고, 놓을 때마다 `Fill(runes, line, depth + 1)`로 다음 칸을 맡깁니다. 한 번의 호출이 재귀 호출을 세 번 하므로 갈래가 셋으로 갈라집니다.
- `depth == line.Length`이면 0번부터 2번 칸까지 다 찼다는 뜻입니다. 이 자리가 종료 조건입니다.
- 칸마다 세 가지를 놓았으므로 `3 × 3 × 3 = 27`가지가 나왔습니다. `불 불 불`처럼 같은 룬을 여러 번 쓴 줄이 섞여 있습니다. 룬은 하나씩뿐이므로 이런 줄은 빼야 합니다.

### 21-3 이미 쓴 것 표시하기

같은 룬을 두 번 놓지 않으려면 「이 룬은 이미 놓았다」를 기억해야 합니다. 룬마다 `bool` 값을 하나씩 두는 배열 `used`를 만듭니다. `used[i]`가 `true`이면 `i`번 룬은 앞 칸 어딘가에 이미 놓여 있다는 뜻입니다. 룬을 놓을 때 표시를 켜고, 표시가 켜진 룬은 건너뜁니다.

아래를 실행하기 전에 몇 줄이 나올지 먼저 예상해 보세요.

```csharp
using System;

class Program
{
    static int count = 0;

    static void Arrange(string[] runes, bool[] used, string[] line, int depth)
    {
        if (depth == line.Length)
        {
            count++;
            Console.WriteLine(string.Join(" ", line));
            return;
        }

        for (int i = 0; i < runes.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            line[depth] = runes[i];
            Arrange(runes, used, line, depth + 1);
        }
    }

    static void Main()
    {
        string[] runes = { "불", "얼음", "번개" };
        bool[] used = new bool[runes.Length];
        string[] line = new string[runes.Length];

        Arrange(runes, used, line, 0);
        Console.WriteLine($"모두 {count}가지");
    }
}
```

**예상 출력**

```text
불 얼음 번개
모두 1가지
```

여섯 줄을 기대했는데 한 줄만 나왔습니다. 무슨 일이 있었는지 따라가 봅시다.

1. 0번 칸에 불, 1번 칸에 얼음, 2번 칸에 번개를 놓아 첫 줄을 완성합니다. 이때 `used`는 세 칸 모두 `true`입니다.
2. 2번 칸을 맡은 호출로 돌아옵니다. 다른 룬을 놓아 보려 하지만 모두 `true`라 놓을 것이 없어 끝납니다.
3. 1번 칸을 맡은 호출로 돌아옵니다. 얼음 다음인 번개를 놓아야 하는데, 번개의 표시가 켜져 있어 건너뜁니다. 여기도 끝납니다.
4. 0번 칸을 맡은 호출도 같은 이유로 얼음과 번개를 건너뛰고 끝납니다.

3번이 문제입니다. 1번 칸에 번개를 놓으려는 순간, 번개는 어느 칸에도 놓여 있지 않습니다. 2번 칸에 놓았던 것은 이미 끝난 갈래의 일입니다. 그런데 표시가 켜진 채로 남아 있어서 쓸 수 없는 것처럼 보였습니다.

C# Chapter 08에서 배열을 메서드에 넘기면 복사본이 아니라 같은 배열을 함께 쓴다고 했습니다. `used`는 모든 호출이 함께 쓰는 배열 하나입니다. 깊은 호출이 켠 표시는 그 호출이 끝난 뒤에도 그대로 남습니다.

### 21-4 돌아올 때 표시 지우기

고치는 방법은 한 줄입니다. 재귀 호출에서 돌아오면, 방금 놓았던 룬의 표시를 다시 끕니다. 룬을 칸에서 치우고 다른 룬을 놓을 준비를 하는 것입니다.

```csharp
used[i] = true;                          // 놓는다
line[depth] = runes[i];
Arrange(runes, used, line, depth + 1);   // 뒤 칸을 전부 시험한다
used[i] = false;                         // 치운다
```

21-3의 코드에 `used[i] = false;` 한 줄을 넣은 전체 코드입니다.

```csharp
using System;

class Program
{
    static int count = 0;

    static void Arrange(string[] runes, bool[] used, string[] line, int depth)
    {
        if (depth == line.Length)
        {
            count++;
            Console.WriteLine(string.Join(" ", line));
            return;
        }

        for (int i = 0; i < runes.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            line[depth] = runes[i];
            Arrange(runes, used, line, depth + 1);
            used[i] = false;
        }
    }

    static void Main()
    {
        string[] runes = { "불", "얼음", "번개" };
        bool[] used = new bool[runes.Length];
        string[] line = new string[runes.Length];

        Arrange(runes, used, line, 0);
        Console.WriteLine($"모두 {count}가지");
    }
}
```

**예상 출력**

```text
불 얼음 번개
불 번개 얼음
얼음 불 번개
얼음 번개 불
번개 불 얼음
번개 얼음 불
모두 6가지
```

**코드 해석**
- `used[i] = true;`와 `used[i] = false;`가 재귀 호출을 사이에 두고 짝을 이룹니다. 재귀 호출 안에서는 `i`번 룬이 쓰인 상태이고, 돌아오면 호출하기 전과 똑같은 상태가 됩니다.
- 깊은 호출들도 저마다 켠 표시를 끄고 돌아오므로, `Arrange`가 끝나고 돌아온 자리에서 `used`는 부르기 전과 같습니다. 그래서 `for`의 다음 차례가 깨끗한 상태에서 다른 룬을 놓을 수 있습니다.
- `line[depth]`는 따로 지우지 않습니다. 다음 차례에 놓는 룬이 그 칸을 덮어쓰고, 줄을 찍는 것은 모든 칸이 새로 채워진 뒤이기 때문입니다.
- 출력 순서는 21-1의 그림을 위에서부터 읽은 순서와 같습니다.

한 갈래를 끝까지 가 보고, 돌아오면서 바꾼 것을 원래대로 돌려놓고, 옆 갈래로 가는 방법을 **백트래킹**이라고 합니다. 우리말로는 되돌리기입니다. 「바꾼다, 더 깊이 들어간다, 되돌린다」 세 줄이 한 묶음입니다. 배열을 갈래마다 새로 만들지 않고 하나만 가지고도 모든 갈래를 시험할 수 있는 이유가 이 되돌리기입니다.

### 21-5 표시가 켜졌다 꺼지는 모습 추적하기

표시가 실제로 켜졌다 꺼지는 순서를 눈으로 확인해 봅시다. 룬을 놓을 때와 치울 때마다 `used`의 상태를 찍습니다. `O`는 켜진 표시, `-`는 꺼진 표시이고, 들여쓰기가 깊을수록 뒤 칸을 맡은 호출입니다.

```csharp
using System;

class Program
{
    static string Marks(bool[] used)
    {
        string text = "";
        for (int i = 0; i < used.Length; i++)
        {
            text += used[i] ? "O" : "-";
        }
        return text;
    }

    static void Arrange(string[] runes, bool[] used, string[] line, int depth)
    {
        string indent = "";
        for (int k = 0; k < depth; k++)
        {
            indent += "    ";
        }

        if (depth == line.Length)
        {
            Console.WriteLine($"{indent}완성: {string.Join(" ", line)}");
            return;
        }

        for (int i = 0; i < runes.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            line[depth] = runes[i];
            Console.WriteLine($"{indent}{depth}번 칸에 {runes[i]} 놓음   표시 {Marks(used)}");
            Arrange(runes, used, line, depth + 1);
            used[i] = false;
            Console.WriteLine($"{indent}{depth}번 칸의 {runes[i]} 치움   표시 {Marks(used)}");
        }
    }

    static void Main()
    {
        string[] runes = { "불", "얼음", "번개" };
        bool[] used = new bool[runes.Length];
        string[] line = new string[runes.Length];

        Arrange(runes, used, line, 0);
    }
}
```

**예상 출력**

```text
0번 칸에 불 놓음   표시 O--
    1번 칸에 얼음 놓음   표시 OO-
        2번 칸에 번개 놓음   표시 OOO
            완성: 불 얼음 번개
        2번 칸의 번개 치움   표시 OO-
    1번 칸의 얼음 치움   표시 O--
    1번 칸에 번개 놓음   표시 O-O
        2번 칸에 얼음 놓음   표시 OOO
            완성: 불 번개 얼음
        2번 칸의 얼음 치움   표시 O-O
    1번 칸의 번개 치움   표시 O--
0번 칸의 불 치움   표시 ---
0번 칸에 얼음 놓음   표시 -O-
    1번 칸에 불 놓음   표시 OO-
        2번 칸에 번개 놓음   표시 OOO
            완성: 얼음 불 번개
        2번 칸의 번개 치움   표시 OO-
    1번 칸의 불 치움   표시 -O-
    1번 칸에 번개 놓음   표시 -OO
        2번 칸에 불 놓음   표시 OOO
            완성: 얼음 번개 불
        2번 칸의 불 치움   표시 -OO
    1번 칸의 번개 치움   표시 -O-
0번 칸의 얼음 치움   표시 ---
0번 칸에 번개 놓음   표시 --O
    1번 칸에 불 놓음   표시 O-O
        2번 칸에 얼음 놓음   표시 OOO
            완성: 번개 불 얼음
        2번 칸의 얼음 치움   표시 O-O
    1번 칸의 불 치움   표시 --O
    1번 칸에 얼음 놓음   표시 -OO
        2번 칸에 불 놓음   표시 OOO
            완성: 번개 얼음 불
        2번 칸의 불 치움   표시 -OO
    1번 칸의 얼음 치움   표시 --O
0번 칸의 번개 치움   표시 ---
```

**코드 해석**
- 같은 들여쓰기의 「놓음」과 「치움」이 짝입니다. 짝 사이에 낀 줄들이 그 룬을 놓은 채로 시험한 갈래 전부입니다.
- 「놓음」 줄의 표시와, 그 짝인 「치움」 줄 바로 위 줄의 표시가 같습니다. 예를 들어 `0번 칸에 불 놓음`은 `O--`이고, `0번 칸의 불 치움` 바로 위 줄도 `O--`입니다. 안쪽 호출들이 자기가 켠 표시를 모두 끄고 돌아왔기 때문입니다.
- 넷째 줄에서 첫 줄을 완성한 뒤 번개와 얼음을 치워 `O--`로 돌아갑니다. 그래서 일곱째 줄에서 1번 칸에 번개를 놓을 수 있습니다. 21-3에서는 이 자리에서 번개의 표시가 켜져 있어 막혔습니다.
- 마지막 줄의 표시는 `---`입니다. 모든 갈래를 돌고 나면 `used`는 처음 상태로 돌아옵니다.

### 21-6 몇 개만 골라 늘어놓기

가진 것을 전부 늘어놓지 않고 몇 개만 골라 늘어놓을 때도 있습니다. 파티원 넷 가운데 선봉 한 명과 후위 한 명을 정한다고 합시다. 「선봉 전사, 후위 궁수」와 「선봉 궁수, 후위 전사」는 다른 배치이므로 순서를 따집니다.

바꿀 곳은 한 군데입니다. 21-4의 종료 조건은 `depth == line.Length`였습니다. 채울 칸 수를 `line`의 길이로 정했으므로, `line`을 두 칸짜리로 만들면 두 칸이 찼을 때 멈춥니다.

```csharp
using System;

class Program
{
    static int count = 0;

    static void Arrange(string[] members, bool[] used, string[] line, int depth)
    {
        if (depth == line.Length)
        {
            count++;
            Console.WriteLine($"선봉 {line[0]}, 후위 {line[1]}");
            return;
        }

        for (int i = 0; i < members.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            line[depth] = members[i];
            Arrange(members, used, line, depth + 1);
            used[i] = false;
        }
    }

    static void Main()
    {
        string[] members = { "전사", "궁수", "법사", "사제" };
        bool[] used = new bool[members.Length];
        string[] line = new string[2];

        Arrange(members, used, line, 0);
        Console.WriteLine($"모두 {count}가지");
    }
}
```

**예상 출력**

```text
선봉 전사, 후위 궁수
선봉 전사, 후위 법사
선봉 전사, 후위 사제
선봉 궁수, 후위 전사
선봉 궁수, 후위 법사
선봉 궁수, 후위 사제
선봉 법사, 후위 전사
선봉 법사, 후위 궁수
선봉 법사, 후위 사제
선봉 사제, 후위 전사
선봉 사제, 후위 궁수
선봉 사제, 후위 법사
모두 12가지
```

**코드 해석**
- `Arrange`의 내용은 21-4와 같고, `Main`에서 `line`의 길이만 2로 바꾸었습니다. `for`는 여전히 `members` 네 명을 모두 돌아봅니다.
- 선봉에는 네 명 가운데 누구든 올 수 있고, 후위에는 남은 세 명이 올 수 있으므로 `4 × 3 = 12`가지입니다. n개 가운데 r개를 골라 늘어놓는 가짓수는 n부터 하나씩 줄여 가며 r개를 곱한 값입니다.

### 21-7 숫자 카드로 수 만들기

숫자가 적힌 카드를 늘어놓으면 수가 됩니다. 카드 `2`, `1`, `1`이 있을 때 카드를 한 장 이상 골라 늘어놓아 만들 수 있는 수를 모두 구해 봅시다. 한 장만 써도 되고 세 장을 다 써도 됩니다. 두 가지가 새로 필요합니다.

첫째, 카드가 문자열 `"211"`로 주어지면 글자를 숫자로 바꿔야 합니다. C# Chapter 07에서 문자열의 한 칸은 `char`였습니다. 숫자 글자 `'0'`부터 `'9'`까지는 컴퓨터 안에서 차례로 이어진 번호를 가지고 있어서, 숫자 글자에서 `'0'`을 빼면 그 글자가 뜻하는 수가 나옵니다. 그리고 Chapter 04에서 `% 10`과 `/ 10`으로 자릿수를 떼어 냈던 것을 거꾸로 하면 자릿수를 붙일 수 있습니다. 지금까지의 수에 10을 곱하고 새 숫자를 더합니다.

```csharp
using System;

class Program
{
    static void Main()
    {
        string cards = "407";

        char first = cards[0];
        int digit = first - '0';

        Console.WriteLine(first);
        Console.WriteLine(digit + 1);

        int number = 0;
        for (int i = 0; i < cards.Length; i++)
        {
            number = number * 10 + (cards[i] - '0');
            Console.WriteLine(number);
        }
    }
}
```

**예상 출력**

```text
4
5
4
40
407
```

**코드 해석**
- `first`는 글자 `'4'`입니다. 그대로 찍으면 `4`가 나오지만 이것은 글자입니다.
- `first - '0'`은 정수 4입니다. 1을 더해 찍으니 5가 나왔습니다.
- `number * 10 + 숫자`를 되풀이하면 0에서 4, 40, 407로 자릿수가 하나씩 붙습니다.

둘째, 같은 수가 여러 번 만들어집니다. `1` 카드가 두 장이라, 첫 번째 `1`과 `2`로 만든 12와 두 번째 `1`과 `2`로 만든 12는 같은 수입니다. 같은 수를 한 번만 세려면 Chapter 17의 set에 담습니다. C# Chapter 20의 20-15에서 본 `HashSet<int>`는 이미 있는 값을 `Add`하면 아무 일도 일어나지 않습니다.

이번에는 칸 수가 정해져 있지 않습니다. 한 장을 놓았을 때도, 두 장을 놓았을 때도 수 하나가 만들어진 것입니다. 그래서 「다 찼을 때」만 기록하지 않고, 호출될 때마다 지금까지 만든 수를 기록합니다. 놓을 카드가 없어지면 `for`가 아무것도 하지 않고 끝나므로 종료 조건을 따로 쓰지 않아도 멈춥니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static int made = 0;

    static void Build(string cards, bool[] used, int current, int length, HashSet<int> found)
    {
        if (length > 0)
        {
            made++;
            found.Add(current);
        }

        for (int i = 0; i < cards.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            Build(cards, used, current * 10 + (cards[i] - '0'), length + 1, found);
            used[i] = false;
        }
    }

    static void Main()
    {
        string cards = "211";
        bool[] used = new bool[cards.Length];
        HashSet<int> found = new HashSet<int>();

        Build(cards, used, 0, 0, found);

        Console.WriteLine($"만든 횟수: {made}");
        Console.WriteLine($"서로 다른 수: {found.Count}개");

        int multiples = 0;
        foreach (int n in found)
        {
            Console.Write($"{n} ");
            if (n % 3 == 0)
            {
                multiples++;
            }
        }
        Console.WriteLine();
        Console.WriteLine($"3의 배수: {multiples}개");
    }
}
```

**예상 출력**

```text
만든 횟수: 15
서로 다른 수: 8개
2 21 211 1 12 121 11 112 
3의 배수: 2개
```

**코드 해석**
- `line` 배열 대신 `current`에 지금까지 만든 수를, `length`에 놓은 카드 수를 담아 넘깁니다. 다음 호출에는 `current * 10 + (cards[i] - '0')`을 넘겨 자릿수를 하나 붙입니다.
- `current`와 `length`는 `int` 매개변수라 호출마다 자기 값을 따로 가집니다. C# Chapter 08에서 `int`는 값이 복사되어 넘어간다고 했습니다. 그래서 돌아왔을 때 되돌릴 것이 없습니다. 함께 쓰는 배열인 `used`만 되돌립니다.
- `length > 0`은 카드를 한 장도 놓지 않은 처음 호출을 빼기 위한 조건입니다.
- 한 장으로 3번, 두 장으로 `3 × 2 = 6`번, 세 장으로 `3 × 2 × 1 = 6`번, 모두 15번 수를 만들었지만 서로 다른 수는 8개입니다.
- 순열을 모두 만든 다음에는 원하는 조건으로 걸러 낼 수 있습니다. 여기서는 3의 배수를 세었고 12와 21 두 개입니다. Chapter 04에서 만든 약수 검사를 넣으면 약수가 1과 자기 자신뿐인 수만 세는 것도 같은 방법으로 됩니다.

`foreach`로 `HashSet`을 돌 때 나오는 순서는 정해진 약속이 없으므로, 순서에 기대는 코드는 쓰지 않습니다.

### 21-8 순서를 모두 시험해 가장 좋은 것 고르기

순서에 따라 결과가 달라지는 문제는 모든 순서를 시험해 보면 가장 좋은 순서를 찾을 수 있습니다.

유적에 마법진이 네 개 있습니다. 마법진마다 「필요한 마나」와 「쓰는 마나」가 있습니다. 남은 마나가 필요한 마나 이상이어야 마법진을 켤 수 있고, 켜면 쓰는 마나만큼 줄어듭니다. 마나 70으로 시작해 마법진을 가장 많이 켜려면 어떤 순서로 돌아야 할까요?

| 마법진 | 필요한 마나 | 쓰는 마나 |
|---|---|---|
| 0번 | 40 | 30 |
| 1번 | 70 | 20 |
| 2번 | 30 | 25 |
| 3번 | 20 | 15 |

0, 1, 2, 3 순서로 돌면 0번을 켜고 마나가 40이 됩니다. 1번은 70이 필요해 켜지 못하고, 2번을 켜서 15가 되고, 3번은 20이 필요해 켜지 못합니다. 두 개입니다. 1, 0, 3, 2 순서로 돌면 70에서 50, 20, 5로 줄며 세 개를 켭니다. 순서가 결과를 바꿉니다.

값이 둘씩 묶인 자료는 C# Chapter 07의 2차원 배열에 담습니다. 한 행이 마법진 하나이고, 0번 열이 필요한 마나, 1번 열이 쓰는 마나입니다. 순서 하나를 받아 몇 개를 켜는지 세는 `Simulate`를 먼저 만들고, 21-4의 방법으로 순서를 모두 만들어 하나씩 `Simulate`에 넣습니다.

이번에는 결과를 찍지 않고 **반환값**으로 돌려줍니다. 「`depth`번 칸부터 채우는 모든 방법 가운데 가장 좋은 결과」를 돌려주는 메서드로 만들면, 갈래마다 돌아온 값 가운데 큰 것만 남기면 됩니다. 큰 쪽을 고르는 데는 C# Chapter 04의 `Math.Max`를 씁니다.

```csharp
using System;

class Program
{
    static int calls = 0;

    static int Simulate(int[,] circles, int[] order, int mana)
    {
        int fired = 0;
        for (int k = 0; k < order.Length; k++)
        {
            int c = order[k];
            if (mana >= circles[c, 0])
            {
                mana -= circles[c, 1];
                fired++;
            }
        }
        return fired;
    }

    static int BestOrder(int[,] circles, bool[] used, int[] order, int depth, int mana)
    {
        calls++;

        if (depth == order.Length)
        {
            return Simulate(circles, order, mana);
        }

        int best = 0;
        for (int i = 0; i < order.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            order[depth] = i;
            int result = BestOrder(circles, used, order, depth + 1, mana);
            used[i] = false;

            best = Math.Max(best, result);
        }
        return best;
    }

    static void Main()
    {
        // 한 줄이 마법진 하나: { 필요한 마나, 쓰는 마나 }
        int[,] circles =
        {
            { 40, 30 },
            { 70, 20 },
            { 30, 25 },
            { 20, 15 }
        };
        int count = circles.GetLength(0);

        int[] inOrder = { 0, 1, 2, 3 };
        int[] another = { 1, 0, 3, 2 };
        Console.WriteLine($"0 1 2 3 순서: {Simulate(circles, inOrder, 70)}개");
        Console.WriteLine($"1 0 3 2 순서: {Simulate(circles, another, 70)}개");

        int best = BestOrder(circles, new bool[count], new int[count], 0, 70);
        Console.WriteLine($"가장 많이 켜는 순서: {best}개, 호출 {calls}번");
    }
}
```

**예상 출력**

```text
0 1 2 3 순서: 2개
1 0 3 2 순서: 3개
가장 많이 켜는 순서: 3개, 호출 65번
```

**코드 해석**
- `order`에는 마법진의 이름이 아니라 번호를 담습니다. `order[depth] = i;`가 「`depth`번째로 `i`번 마법진에 간다」는 뜻입니다.
- 순서가 완성되면 `Simulate`의 결과를 돌려줍니다. 완성되지 않았으면 갈래마다 돌아온 `result` 가운데 가장 큰 값을 `best`에 남겨 돌려줍니다.
- 네 개의 순서는 24가지입니다. 호출은 처음 한 번, 첫 칸을 정한 4번, 둘째 칸까지 정한 `4 × 3 = 12`번, 셋째 칸까지 정한 24번, 완성된 24번을 더해 65번입니다.
- 네 개를 모두 켜려면 마나가 `30 + 20 + 25 + 15 = 90` 필요하므로 70으로는 세 개가 최선입니다.

### 21-9 안 되는 갈래는 더 내려가지 않기

21-8은 순서를 끝까지 완성한 다음에야 결과를 알았습니다. 하지만 0번 마법진을 먼저 켜면 마나가 40이 되고, 그 순간 1번 마법진은 켤 수 없다는 것을 이미 압니다. 그런데도 21-8의 코드는 「0번 다음 1번」으로 시작하는 순서들을 끝까지 만들어 봅니다.

마나를 매개변수로 넘기면서 내려가면 이 낭비를 없앨 수 있습니다. 마법진을 고르는 그 자리에서 켤 수 있는지 검사하고, 켤 수 없으면 그 갈래로는 아예 내려가지 않습니다. 가망이 없는 갈래를 일찍 끊는 것을 **가지치기**라고 합니다.

켤 수 있는 것만 고르므로 고른 것은 반드시 켜집니다. 그래서 순서를 `order`에 적어 두었다가 나중에 세지 않고, 고를 때마다 1을 더해 돌려주면 됩니다.

```csharp
using System;

class Program
{
    static int calls = 0;

    static int BestCount(int[,] circles, bool[] used, int mana)
    {
        calls++;

        int best = 0;
        for (int i = 0; i < used.Length; i++)
        {
            if (used[i])
            {
                continue;
            }
            if (mana < circles[i, 0])
            {
                continue;
            }

            used[i] = true;
            int result = 1 + BestCount(circles, used, mana - circles[i, 1]);
            used[i] = false;

            best = Math.Max(best, result);
        }
        return best;
    }

    static void Main()
    {
        int[,] circles =
        {
            { 40, 30 },
            { 70, 20 },
            { 30, 25 },
            { 20, 15 }
        };
        int count = circles.GetLength(0);

        int best = BestCount(circles, new bool[count], 70);
        Console.WriteLine($"가장 많이 켜는 순서: {best}개, 호출 {calls}번");
    }
}
```

**예상 출력**

```text
가장 많이 켜는 순서: 3개, 호출 17번
```

**코드 해석**
- `mana < circles[i, 0]`이면 `continue`로 건너뜁니다. 이 한 줄이 가지치기입니다. 그 마법진으로 시작하는 뒤쪽 갈래가 통째로 사라집니다.
- `1 + BestCount(circles, used, mana - circles[i, 1])`은 「이번에 켠 한 개」에 「줄어든 마나로 남은 마법진을 돌아 켤 수 있는 최대 개수」를 더한 값입니다.
- `mana`는 `int` 매개변수라 돌아왔을 때 되돌릴 필요가 없습니다. 재귀 호출에 `mana - circles[i, 1]`을 넘겼을 뿐, 이 호출의 `mana`는 바뀌지 않았습니다.
- 켤 수 있는 마법진이 하나도 없으면 `for`가 아무것도 고르지 않고 `best`는 0인 채로 돌아갑니다. 종료 조건을 따로 쓰지 않아도 멈춥니다.
- 답은 21-8과 같은 3개이고, 호출은 65번에서 17번으로 줄었습니다.

켜지 못하는 마법진을 건너뛰어도 답이 같은 이유를 짚어 둡니다. 21-8의 `Simulate`는 켜지 못한 마법진을 그냥 지나쳤습니다. 지나친 마법진은 마나를 바꾸지 않으므로, 순서에서 빼 버려도 나머지의 결과는 같습니다. 가지치기를 넣을 때는 이렇게 **끊은 갈래 안에 더 좋은 답이 있을 수 없다**는 것을 확인해야 합니다. 확인 없이 끊으면 빨라지는 대신 답이 틀립니다.

### 21-10 경우의 수가 커지는 속도

n개를 늘어놓는 순서는 n!가지입니다. n이 커질 때 이 수가 얼마나 빨리 커지는지 계산해 봅시다.

```csharp
using System;

class Program
{
    static void Main()
    {
        long orders = 1;
        for (int n = 1; n <= 20; n++)
        {
            orders *= n;
            if (n <= 13 || n == 15 || n == 20)
            {
                Console.WriteLine($"{n}개: {orders}가지");
            }
        }
        Console.WriteLine($"int의 가장 큰 값: {int.MaxValue}");
    }
}
```

**예상 출력**

```text
1개: 1가지
2개: 2가지
3개: 6가지
4개: 24가지
5개: 120가지
6개: 720가지
7개: 5040가지
8개: 40320가지
9개: 362880가지
10개: 3628800가지
11개: 39916800가지
12개: 479001600가지
13개: 6227020800가지
15개: 1307674368000가지
20개: 2432902008176640000가지
int의 가장 큰 값: 2147483647
```

**코드 해석**
- 개수가 하나 늘 때마다 가짓수가 그 개수만큼 곱해집니다. 10개에서 11개가 되면 11배, 11개에서 12개가 되면 12배입니다.
- 13개부터는 `int`의 가장 큰 값을 넘습니다. 그래서 `orders`를 `long`으로 만들었습니다.
- Chapter 02의 표기로는 O(n!)입니다. n이 하나 늘 때 일이 몇 배씩 늘어나므로 O(n²)과는 비교할 수 없이 빠르게 커집니다.

실제로 순서를 모두 만들어 보며 시간을 재 봅시다. Chapter 02의 `Stopwatch`를 씁니다. 순서를 찍지 않고 개수만 셉니다.

```csharp
using System;
using System.Diagnostics;

class Program
{
    static long count = 0;

    static void Arrange(bool[] used, int depth)
    {
        if (depth == used.Length)
        {
            count++;
            return;
        }

        for (int i = 0; i < used.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            Arrange(used, depth + 1);
            used[i] = false;
        }
    }

    static void Main()
    {
        for (int n = 8; n <= 11; n++)
        {
            count = 0;
            Stopwatch watch = Stopwatch.StartNew();
            Arrange(new bool[n], 0);
            watch.Stop();
            Console.WriteLine($"{n}개: {count}가지, {watch.ElapsedMilliseconds}ms");
        }
    }
}
```

**예상 출력**

```text
8개: 40320가지, 1ms
9개: 362880가지, 10ms
10개: 3628800가지, 118ms
11개: 39916800가지, 1441ms
```

시간은 PC와 실행마다 다르게 나옵니다. 배수만 보면 됩니다. 하나 늘 때마다 시간이 10배쯤 늘었습니다. 이 PC에서 12개는 17초쯤, 13개는 4분쯤, 15개는 열두 시간이 넘게 걸린다는 계산이 나옵니다.

모든 순서를 시험하는 방법은 반드시 답을 찾지만, 쓸 수 있는 크기가 정해져 있습니다. 문제를 읽을 때 늘어놓을 것의 개수가 몇 개까지인지 먼저 봅니다. 8개쯤이면 전부 시험해도 눈 깜짝할 사이에 끝납니다. 10개를 넘어가면 21-9의 가지치기로 갈래를 많이 끊을 수 있는지 따져 봐야 하고, 20개라면 순서를 전부 만드는 방법은 쓸 수 없으므로 다른 방법을 찾아야 합니다.

### 21-11 프로그래머스에서 풀어 보기

| 문제 | 주소 | 이 장에서 쓰는 생각 |
|---|---|---|
| 소수 찾기 | https://school.programmers.co.kr/learn/courses/30/lessons/42839 | 21-7의 한 장 이상 골라 늘어놓아 수 만들기와 set으로 같은 수 한 번만 세기, Chapter 04의 √n까지만 나눠 보는 검사 |
| 피로도 | https://school.programmers.co.kr/learn/courses/30/lessons/87946 | 21-8의 모든 순서 시험하기와 21-9의 못 가는 갈래 끊기 |

## 연습문제

### 1. 경주 결과

토끼, 거북, 여우가 경주를 했습니다. 거북이 1등이 아니었다는 것만 알고 있습니다. 가능한 결과를 1등부터 차례로 모두 출력하고 개수를 출력하세요. 주자는 `{ "토끼", "거북", "여우" }` 순서로 배열에 담습니다.

**출력 예**

```text
토끼 거북 여우
토끼 여우 거북
여우 토끼 거북
여우 거북 토끼
모두 4가지
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int count = 0;

    static void Arrange(string[] racers, bool[] used, string[] line, int depth)
    {
        if (depth == line.Length)
        {
            if (line[0] != "거북")
            {
                count++;
                Console.WriteLine(string.Join(" ", line));
            }
            return;
        }

        for (int i = 0; i < racers.Length; i++)
        {
            if (used[i])
            {
                continue;
            }

            used[i] = true;
            line[depth] = racers[i];
            Arrange(racers, used, line, depth + 1);
            used[i] = false;
        }
    }

    static void Main()
    {
        string[] racers = { "토끼", "거북", "여우" };

        Arrange(racers, new bool[racers.Length], new string[racers.Length], 0);
        Console.WriteLine($"모두 {count}가지");
    }
}
```

순서를 모두 만든 다음, 완성된 자리에서 `line[0]`이 거북이 아닌 것만 세고 찍습니다. 여섯 가지 가운데 거북이 1등인 두 가지가 빠져 네 가지입니다.

</details>

### 2. 세 자리 비밀번호

숫자 카드 `0`, `5`, `5`, `8`이 있습니다. 이 가운데 세 장을 늘어놓아 만들 수 있는 서로 다른 세 자리 수의 개수와, 그 가운데 짝수의 개수를 출력하세요. 맨 앞에 `0`이 오면 세 자리 수가 아니므로 세지 않습니다. 카드는 문자열 `"0558"`로 둡니다.

**출력 예**

```text
세 자리 수: 9개
짝수: 5개
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Build(string cards, bool[] used, int current, int length, HashSet<int> found)
    {
        if (length == 3)
        {
            found.Add(current);
            return;
        }

        for (int i = 0; i < cards.Length; i++)
        {
            if (used[i])
            {
                continue;
            }
            if (length == 0 && cards[i] == '0')
            {
                continue;
            }

            used[i] = true;
            Build(cards, used, current * 10 + (cards[i] - '0'), length + 1, found);
            used[i] = false;
        }
    }

    static void Main()
    {
        string cards = "0558";
        HashSet<int> found = new HashSet<int>();

        Build(cards, new bool[cards.Length], 0, 0, found);

        int even = 0;
        foreach (int n in found)
        {
            if (n % 2 == 0)
            {
                even++;
            }
        }

        Console.WriteLine($"세 자리 수: {found.Count}개");
        Console.WriteLine($"짝수: {even}개");
    }
}
```

정확히 세 장을 놓았을 때만 기록하고 `return`합니다. `length == 0`인 맨 앞 칸에 `'0'`을 놓는 갈래는 고르는 자리에서 건너뜁니다. 만들어지는 수는 505, 508, 550, 558, 580, 585, 805, 850, 855이고, `5`가 두 장이라 같은 수가 두 번씩 만들어지지만 `HashSet`이 한 번만 담습니다.

</details>

### 3. 이웃한 레벨 피하기

레벨 1부터 5까지의 몬스터 다섯 마리를 한 줄로 세웁니다. 레벨 차이가 1인 몬스터끼리는 싸우므로 바로 옆에 둘 수 없습니다. 가능한 줄을 모두 출력하고, 개수와 재귀 메서드의 호출 횟수를 출력하세요. 줄을 다 만든 뒤에 검사하지 말고, 몬스터를 놓는 자리에서 바로 앞 칸과 비교해 안 되는 갈래를 끊으세요. 두 수의 차이는 C# Chapter 04의 `Math.Abs`로 구합니다.

**출력 예**

```text
1 3 5 2 4
1 4 2 5 3
2 4 1 3 5
2 4 1 5 3
2 5 3 1 4
3 1 4 2 5
3 1 5 2 4
3 5 1 4 2
3 5 2 4 1
4 1 3 5 2
4 2 5 1 3
4 2 5 3 1
5 2 4 1 3
5 3 1 4 2
모두 14가지, 호출 70번
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int count = 0;
    static int calls = 0;

    static void Arrange(bool[] used, int[] line, int depth)
    {
        calls++;

        if (depth == line.Length)
        {
            count++;
            Console.WriteLine(string.Join(" ", line));
            return;
        }

        for (int level = 1; level <= line.Length; level++)
        {
            if (used[level - 1])
            {
                continue;
            }
            if (depth > 0 && Math.Abs(line[depth - 1] - level) == 1)
            {
                continue;
            }

            used[level - 1] = true;
            line[depth] = level;
            Arrange(used, line, depth + 1);
            used[level - 1] = false;
        }
    }

    static void Main()
    {
        int n = 5;

        Arrange(new bool[n], new int[n], 0);
        Console.WriteLine($"모두 {count}가지, 호출 {calls}번");
    }
}
```

`depth > 0`일 때만 앞 칸 `line[depth - 1]`과 비교합니다. 0번 칸에는 앞 칸이 없기 때문입니다. 가지치기 없이 다섯 개를 모두 늘어놓으면 호출이 `1 + 5 + 20 + 60 + 120 + 120 = 326`번인데, 안 되는 갈래를 놓는 자리에서 끊어 70번으로 줄었습니다.

</details>

### 4. 가장 짧은 순찰 길

마을(0번)에서 출발해 초소 네 곳(1번부터 4번)을 한 번씩 모두 들릅니다. 마지막 초소에서 끝나며 마을로 돌아오지 않습니다. 장소 사이의 걸음 수가 아래 표와 같을 때, 가장 짧은 길의 걸음 수와 재귀 메서드의 호출 횟수를 출력하세요. 지금까지 걸은 걸음 수가 이미 찾아 둔 가장 짧은 길 이상이면 그 갈래는 더 내려가지 않습니다.

| | 0 | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| **0** | 0 | 12 | 30 | 8 | 21 |
| **1** | 12 | 0 | 9 | 17 | 25 |
| **2** | 30 | 9 | 0 | 14 | 6 |
| **3** | 8 | 17 | 14 | 0 | 19 |
| **4** | 21 | 25 | 6 | 19 | 0 |

**출력 예**

```text
가장 짧은 길: 40걸음, 호출 46번
```

<details><summary>정답</summary>

```csharp
using System;

class Program
{
    static int calls = 0;

    static int Shortest(int[,] dist, bool[] visited, int current, int left, int walked, int best)
    {
        calls++;

        if (walked >= best)
        {
            return best;
        }
        if (left == 0)
        {
            return walked;
        }

        for (int next = 1; next < visited.Length; next++)
        {
            if (visited[next])
            {
                continue;
            }

            visited[next] = true;
            best = Shortest(dist, visited, next, left - 1, walked + dist[current, next], best);
            visited[next] = false;
        }
        return best;
    }

    static void Main()
    {
        // dist[a, b]: a번 장소에서 b번 장소까지 걸음 수. 0번이 마을
        int[,] dist =
        {
            { 0, 12, 30, 8, 21 },
            { 12, 0, 9, 17, 25 },
            { 30, 9, 0, 14, 6 },
            { 8, 17, 14, 0, 19 },
            { 21, 25, 6, 19, 0 }
        };
        int places = dist.GetLength(0);

        bool[] visited = new bool[places];
        visited[0] = true;

        int best = Shortest(dist, visited, 0, places - 1, 0, int.MaxValue);
        Console.WriteLine($"가장 짧은 길: {best}걸음, 호출 {calls}번");
    }
}
```

`current`는 지금 서 있는 장소, `left`는 아직 들르지 않은 초소 수, `walked`는 지금까지 걸은 걸음 수, `best`는 지금까지 찾은 가장 짧은 길입니다. 처음에는 찾은 길이 없으므로 `best`에 `int.MaxValue`를 넘깁니다. 걸음 수는 줄어들지 않으므로 `walked >= best`인 갈래는 끝까지 가도 `best`보다 짧아질 수 없습니다. 그래서 끊어도 답이 바뀌지 않습니다. 가장 짧은 길은 0, 3, 1, 2, 4 순서로 `8 + 17 + 9 + 6 = 40`걸음입니다. 가지치기가 없으면 호출은 `1 + 4 + 12 + 24 + 24 = 65`번입니다.

</details>

---

[<< 이전 문서](./20-binary-search-sort.md) / [다음 문서 >>](./22-greedy.md)

[상위 문서로 돌아가기](./README.md)
