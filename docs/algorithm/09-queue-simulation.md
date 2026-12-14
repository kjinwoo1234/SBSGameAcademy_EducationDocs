# Chapter 09 큐와 시간 흐름 흉내 내기

## 학습 목표
- 먼저 넣은 것이 먼저 나오는 큐를 원형 배열로 직접 만들고, 넣기와 꺼내기가 왜 한 번에 끝나는지 설명할 수 있다.
- `Queue<T>`로 맨 앞을 보고 묶어 꺼내기, 꺼냈다가 다시 뒤에 넣기를 만들 수 있다.
- 한 프레임, 1초씩 시간을 흘리며 큐의 상태를 바꾸는 흉내 내기를 만들고, 값 둘을 `struct`로 묶어 큐에 넣을 수 있다.

## 본문

### 09-1 줄 서기를 배열로 만들 때의 문제

상점 앞에 손님이 줄을 섭니다. 새 손님은 줄 맨 뒤에 서고, 맨 앞 손님부터 들어갑니다. 이렇게 **먼저 넣은 것이 먼저 나오는** 자료구조를 **큐**라고 합니다. 맨 뒤에 넣는 일을 **Enqueue**, 맨 앞에서 꺼내는 일을 **Dequeue**라고 부릅니다. Chapter 08의 스택은 나중에 넣은 것이 먼저 나왔습니다. 큐는 그 반대입니다.

게임에는 순서를 지켜야 하는 일이 많습니다. 예약해 둔 이동 명령, 차례를 기다리는 캐릭터, 화면에 한 줄씩 띄울 메시지는 모두 온 순서대로 처리해야 합니다.

큐를 배열로 만들어 봅시다. 넣기는 Chapter 08의 스택처럼 배열 끝에 붙이면 됩니다. 꺼내기가 문제입니다. 맨 앞 0번 칸을 꺼낸 뒤 남은 값을 모두 한 칸씩 앞으로 당기면, 줄이 길수록 당기는 횟수가 늘어 O(n)이 됩니다.

당기지 말고 "맨 앞이 몇 번 칸인지"를 `head`에 적어 두고 꺼낼 때마다 `head`를 1 늘리면 당기기는 사라집니다. 대신 다른 문제가 생깁니다. 칸이 5개인 배열에서 다섯 번 넣고 세 번 꺼내면 아래처럼 됩니다. `_`는 비어 있는 칸입니다.

```text
칸 번호   0  1  2  3  4
값       _  _  _  D  E
               head = 3, 뒤에 넣을 자리 = 5 (없음)
```

앞쪽 0번부터 2번 칸이 비어 있는데도 뒤에 넣을 자리가 배열 끝을 넘어서 더 넣을 수 없습니다. 해결 아이디어는 배열 끝과 앞을 **이어 붙인 고리**로 보는 것입니다. 4번 칸 다음을 0번 칸으로 보면 빈 앞자리를 다시 쓸 수 있습니다. 이렇게 끝과 처음을 이어 쓰는 배열을 **원형 배열**이라고 하고, 원형 배열로 만든 큐를 원형 큐라고 부릅니다.

"4 다음은 0"을 계산하는 방법은 Chapter 04의 나머지입니다. 칸 수가 5이면 `(4 + 1) % 5`가 0입니다. 칸 번호에 1을 더한 뒤 언제나 `% 칸 수`를 하면 끝에서 자연스럽게 처음으로 돌아옵니다.

### 09-2 원형 배열 큐

원형 큐는 맨 앞 칸 번호 `head`와 들어 있는 개수 `count`만 기억합니다. 뒤에 넣을 칸은 `(head + count) % 칸 수`로 계산합니다. Enqueue는 그 칸에 넣고 `count`를 늘리고, Dequeue는 `head` 칸 값을 꺼낸 뒤 `head`를 `(head + 1) % 칸 수`로 옮기고 `count`를 줄입니다.

가득 찼는데 넣거나 비었는데 꺼내면 Chapter 08의 스택처럼 C# Chapter 16의 `throw`로 뜻이 분명한 메시지를 던집니다. 배열 안이 실제로 어떻게 바뀌는지 보려고 `Dump` 메서드로 칸 전체를 찍어 봅니다. 아래를 실행해 꺼낸 앞자리에 새 값이 들어가는지 확인해 보세요.

```csharp
using System;

class IntQueue
{
    int[] items;
    int head;
    int count;

    public IntQueue(int capacity)
    {
        items = new int[capacity];
        head = 0;
        count = 0;
    }

    public int Count()
    {
        return count;
    }

    public void Enqueue(int value)
    {
        if (count == items.Length)
        {
            throw new Exception("큐가 가득 찼습니다");
        }
        int tail = (head + count) % items.Length;
        items[tail] = value;
        count++;
    }

    public int Dequeue()
    {
        if (count == 0)
        {
            throw new Exception("큐가 비었습니다");
        }
        int value = items[head];
        head = (head + 1) % items.Length;
        count--;
        return value;
    }

    public void Dump()
    {
        Console.Write("[");
        for (int i = 0; i < items.Length; i++)
        {
            Console.Write($" {items[i]}");
        }
        Console.WriteLine($" ] head={head} count={count}");
    }
}

class Program
{
    static void Main()
    {
        IntQueue queue = new IntQueue(4);
        queue.Enqueue(1);
        queue.Enqueue(2);
        queue.Enqueue(3);
        queue.Enqueue(4);
        queue.Dump();

        Console.WriteLine($"꺼냄: {queue.Dequeue()}");
        Console.WriteLine($"꺼냄: {queue.Dequeue()}");
        queue.Dump();

        queue.Enqueue(5);
        queue.Enqueue(6);
        queue.Dump();

        while (queue.Count() > 0)
        {
            Console.Write($"{queue.Dequeue()} ");
        }
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
[ 1 2 3 4 ] head=0 count=4
꺼냄: 1
꺼냄: 2
[ 1 2 3 4 ] head=2 count=2
[ 5 6 3 4 ] head=2 count=4
3 4 5 6 
```

**코드 해석**
- 두 번 꺼낸 뒤에도 배열에는 1, 2가 남아 있지만 `head`가 2로 옮겨 가서 0, 1번 칸은 빈자리로 봅니다.
- `Enqueue(5)`의 뒤 칸은 `(2 + 2) % 4`로 0번, `Enqueue(6)`은 `(2 + 3) % 4`로 1번입니다. 앞의 빈자리를 다시 썼습니다.
- 마지막 `while`은 `Count()`가 0이 될 때까지 꺼냅니다. 칸 번호는 2, 3, 0, 1 순서로 돌았지만 나온 값은 넣은 순서인 3, 4, 5, 6입니다.
- 넣기와 꺼내기 모두 칸 번호 계산 한 번이므로 O(1)입니다. 줄이 아무리 길어도 당기는 일이 없습니다.

### 09-3 `Queue<T>`로 행동 예약하기

C# Chapter 20의 **`Queue<T>`**는 09-2의 원형 큐와 같은 원리로 만든 큐입니다. `Enqueue`로 뒤에 넣고 `Dequeue`로 앞에서 꺼냅니다. 직접 만든 `IntQueue`와 다른 점은 세 가지입니다.

| | 직접 만든 `IntQueue` | `Queue<T>` |
|---|---|---|
| 담는 값 | `int`만 | `<T>` 자리에 적은 타입 |
| 가득 찼을 때 | 예외를 던짐 | Chapter 07의 동적 배열처럼 더 큰 배열로 옮겨 담음 |
| 개수 | `Count()` 메서드 | `Count` 프로퍼티 |

여기에 **`Peek()`**이 더 있습니다. 맨 앞의 값을 **꺼내지 않고 보기만** 합니다. 다음 할 일을 화면에 미리 보여 줄 때 씁니다.

미로에서 "오른쪽으로 두 칸, 아래로 두 칸"처럼 이동 명령을 미리 여러 개 넣어 두면, 플레이어가 한 턴에 하나씩 차례로 움직입니다. 이때 명령은 **넣은 순서대로** 꺼내야 합니다. 순서가 바뀌면 벽에 막히거나 엉뚱한 칸에 도착합니다.

아래를 실행해 예약한 네 이동이 넣은 순서대로 한 턴에 하나씩 실행되는지 확인해 보세요. 네 이동은 Chapter 03 미로의 출발 칸 `(1, 1)`에서 `(3, 3)`까지 가는 길입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        Queue<string> plan = new Queue<string>();
        plan.Enqueue("오른쪽");
        plan.Enqueue("오른쪽");
        plan.Enqueue("아래");
        plan.Enqueue("아래");

        Console.WriteLine($"예약된 이동 {plan.Count}개, 첫 이동: {plan.Peek()}");

        int turn = 1;
        while (plan.Count > 0)
        {
            string action = plan.Dequeue();
            Console.WriteLine($"{turn}턴: {action} (남은 예약 {plan.Count}개)");
            turn++;
        }
    }
}
```

**예상 출력**

```text
예약된 이동 4개, 첫 이동: 오른쪽
1턴: 오른쪽 (남은 예약 3개)
2턴: 오른쪽 (남은 예약 2개)
3턴: 아래 (남은 예약 1개)
4턴: 아래 (남은 예약 0개)
```

**코드 해석**
- `plan.Peek()`는 맨 앞 값을 돌려주지만 큐에서 빼지 않습니다. 그래서 같은 줄의 `Count`가 `4`입니다.
- `while (plan.Count > 0)`는 큐가 빌 때까지 돕니다. 빈 큐에서 `Dequeue`나 `Peek`을 부르면 09-2의 `IntQueue`처럼 예외가 나므로, 꺼내기 전에 늘 `Count`를 확인합니다.
- `Dequeue()`를 부를 때마다 하나씩 빠져서 남은 예약 수가 줄어듭니다.

### 09-4 맨 앞을 보고 묶어서 꺼내기

큐에서는 맨 앞이 나가야 그 뒤가 나갈 수 있습니다. 뒤에 선 것이 먼저 준비되어도 앞이 막고 있으면 기다립니다. 이 성질 때문에 "한꺼번에 몇 개가 같이 나가는가"를 세야 하는 일이 생깁니다.

광산의 외길 갱도로 수레 다섯 대가 한 줄로 나옵니다. 길이 좁아 앞 수레를 앞지를 수 없습니다. 수레마다 출구까지 남은 거리와 1분에 가는 거리가 다릅니다. 뒤 수레가 더 빨라도 앞 수레에 막히면 앞 수레와 **같이** 출구에 도착합니다. 출구에서는 몇 분에 몇 대가 함께 나오는지 알고 싶습니다.

먼저 수레마다 혼자 달렸을 때 걸리는 시간을 구합니다. 남은 거리 `18`을 1분에 `4`씩 가면 4분 뒤에 `16`까지 가고, 남은 `2`를 가는 데 1분이 더 들어 `5`분입니다. `18 / 4`는 정수 나눗셈이라 `4`가 되어 1분이 모자랍니다. 나누어떨어지지 않을 때 몫을 1 올려야 하므로, 나누는 수보다 1 작은 값을 먼저 더하고 나눕니다. `(18 + 4 - 1) / 4`는 `21 / 4`로 `5`입니다. 나누어떨어지는 `12`는 `(12 + 3) / 4`가 `3`으로 그대로입니다.

이 시간을 줄 선 순서대로 큐에 넣습니다. 그다음은 맨 앞 수레를 꺼내고, `Peek`으로 그 뒤 수레를 **보기만** 합니다. 뒤 수레의 시간이 앞 수레의 시간 이하이면 앞 수레에 막혀 같이 나오는 수레이므로 꺼내서 묶음에 넣습니다. 더 오래 걸리는 수레를 만나면 그 수레는 꺼내지 않고 두었다가 다음 묶음의 맨 앞으로 삼습니다. 아래를 실행해 묶음을 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        int[] distance = { 12, 18, 6, 28, 9 };
        int[] speed = { 4, 4, 3, 5, 9 };

        Queue<int> minutes = new Queue<int>();
        Console.Write("혼자 달리면 걸리는 시간:");
        for (int i = 0; i < distance.Length; i++)
        {
            int need = (distance[i] + speed[i] - 1) / speed[i];
            minutes.Enqueue(need);
            Console.Write($" {need}");
        }
        Console.WriteLine();

        while (minutes.Count > 0)
        {
            int front = minutes.Dequeue();
            int group = 1;

            while (minutes.Count > 0 && minutes.Peek() <= front)
            {
                minutes.Dequeue();
                group++;
            }

            Console.WriteLine($"{front}분에 {group}대 도착");
        }
    }
}
```

**예상 출력**

```text
혼자 달리면 걸리는 시간: 3 5 2 6 1
3분에 1대 도착
5분에 2대 도착
6분에 2대 도착
```

**코드 해석**
- 셋째 수레는 혼자라면 `2`분이면 나오지만, 앞의 둘째 수레가 `5`분이 걸리므로 `5`분에 같이 나옵니다. 다섯째 수레도 넷째 수레에 막혀 `6`분에 나옵니다.
- 안쪽 `while`의 조건은 순서가 중요합니다. `minutes.Count > 0`을 먼저 물어야 빈 큐에서 `Peek`을 부르지 않습니다. `&&`는 왼쪽이 거짓이면 오른쪽을 계산하지 않습니다.
- `Peek`으로 본 값이 `front`보다 크면 안쪽 `while`이 끝나고, 그 수레는 큐에 그대로 남습니다. 바깥 `while`이 다시 돌 때 그 수레가 새 묶음의 맨 앞이 됩니다. `Dequeue`로 꺼내서 비교했다면 조건에 맞지 않는 수레를 다시 넣을 곳이 없습니다.
- 수레는 모두 한 번씩만 큐에서 나옵니다. `while`이 두 겹이어도 수레가 n대이면 `Dequeue`는 모두 합쳐 n번입니다.

### 09-5 꺼냈다가 다시 뒤에 넣기

맨 앞에서 꺼낸 것을 다시 맨 뒤에 넣으면 줄이 **돌아가며** 차례를 가집니다. 일이 아직 끝나지 않은 것은 뒤에 다시 세우고, 끝난 것은 넣지 않으면 줄이 점점 짧아지다가 빕니다.

대장장이가 주문 세 개를 받았습니다. 한 주문만 붙잡고 있으면 다른 손님이 오래 기다리므로, 한 차례에 망치질을 두 번씩만 하고 다음 주문으로 넘어갑니다. 주문마다 남은 망치질 횟수는 `3`, `5`, `2`입니다.

큐에는 남은 횟수가 아니라 **주문 번호**를 넣습니다. 남은 횟수는 배열 `remain`에 두고 번호로 찾아 씁니다. 번호를 넣어 두면 꺼낸 것이 몇 번 주문인지 알 수 있고, 값이 바뀌어도 큐 안을 고칠 필요가 없습니다. 아래를 실행해 주문이 완성되는 순서를 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int HitsPerTurn = 2;

    static void Main()
    {
        int[] remain = { 3, 5, 2 };

        Queue<int> orders = new Queue<int>();
        for (int i = 0; i < remain.Length; i++)
        {
            orders.Enqueue(i);
        }

        while (orders.Count > 0)
        {
            int id = orders.Dequeue();

            int hits = HitsPerTurn;
            if (remain[id] < hits)
            {
                hits = remain[id];
            }
            remain[id] -= hits;

            if (remain[id] > 0)
            {
                orders.Enqueue(id);
                Console.WriteLine($"{id}번 주문: {hits}번 두드림, 남은 횟수 {remain[id]}, 줄 뒤로");
            }
            else
            {
                Console.WriteLine($"{id}번 주문: {hits}번 두드림, 완성");
            }
        }
    }
}
```

**예상 출력**

```text
0번 주문: 2번 두드림, 남은 횟수 1, 줄 뒤로
1번 주문: 2번 두드림, 남은 횟수 3, 줄 뒤로
2번 주문: 2번 두드림, 완성
0번 주문: 1번 두드림, 완성
1번 주문: 2번 두드림, 남은 횟수 1, 줄 뒤로
1번 주문: 1번 두드림, 완성
```

**코드 해석**
- `orders.Enqueue(i)`로 번호 `0`, `1`, `2`를 넣습니다. 큐 안의 값은 주문 번호이고, 남은 횟수는 `remain[id]`로 찾습니다.
- 남은 횟수가 `2`보다 적으면 남은 만큼만 두드립니다. 둘째 차례의 `0`번 주문은 `1`번만 두드리고 완성됩니다.
- `remain[id] > 0`이면 `orders.Enqueue(id)`로 같은 번호를 맨 뒤에 다시 넣습니다. 완성된 주문은 다시 넣지 않으므로 큐가 줄어듭니다.
- 완성 순서는 `2`, `0`, `1`입니다. 일이 가장 적은 `2`번 주문이 맨 뒤에 섰는데도 가장 먼저 끝났습니다. 한 주문을 끝까지 하고 넘어갔다면 `2`번 손님은 망치질 `8`번을 기다려야 했습니다.

### 09-6 뒤에 더 급한 것이 있으면 양보하기

꺼냈다가 다시 넣을지를 **줄에 남은 다른 것들**을 보고 정할 수도 있습니다. 치료소에 부상병 네 명이 온 순서대로 줄을 섰습니다. 치료사는 맨 앞 부상병을 보되, 줄에 더 위급한 부상병이 한 명이라도 있으면 치료하지 않고 줄 맨 뒤로 보냅니다. 더 위급한 부상병이 없을 때만 치료합니다.

줄에 남은 것을 꺼내지 않고 모두 살펴보려면 `foreach`를 씁니다. `Queue<T>`도 배열이나 `List<T>`처럼 `foreach`로 맨 앞부터 차례로 읽을 수 있고, 읽기만 하므로 큐는 그대로입니다.

위급도는 `2`, `1`, `4`, `3`이고 숫자가 클수록 위급합니다. 09-5처럼 큐에는 번호를 넣고 위급도는 배열에서 찾습니다. 아래를 실행해 치료 순서를 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static bool HasMoreUrgent(Queue<int> line, int[] urgency, int id)
    {
        foreach (int other in line)
        {
            if (urgency[other] > urgency[id])
            {
                return true;
            }
        }
        return false;
    }

    static void Main()
    {
        int[] urgency = { 2, 1, 4, 3 };

        Queue<int> line = new Queue<int>();
        for (int i = 0; i < urgency.Length; i++)
        {
            line.Enqueue(i);
        }

        int order = 0;
        while (line.Count > 0)
        {
            int id = line.Dequeue();

            if (HasMoreUrgent(line, urgency, id))
            {
                line.Enqueue(id);
                Console.WriteLine($"{id}번 부상병, 위급도 {urgency[id]}: 더 위급한 부상병이 있어 줄 뒤로");
            }
            else
            {
                order++;
                Console.WriteLine($"{order}번째 치료: {id}번 부상병, 위급도 {urgency[id]}");
            }
        }
    }
}
```

**예상 출력**

```text
0번 부상병, 위급도 2: 더 위급한 부상병이 있어 줄 뒤로
1번 부상병, 위급도 1: 더 위급한 부상병이 있어 줄 뒤로
1번째 치료: 2번 부상병, 위급도 4
2번째 치료: 3번 부상병, 위급도 3
3번째 치료: 0번 부상병, 위급도 2
4번째 치료: 1번 부상병, 위급도 1
```

**코드 해석**
- `HasMoreUrgent`는 방금 꺼낸 `id`번보다 위급도가 큰 번호가 줄에 있으면 `true`를 돌려줍니다. `id`는 이미 `Dequeue`로 빠졌으므로 `line`에는 나머지만 있습니다.
- `0`번과 `1`번은 줄에 위급도 `4`인 `2`번이 있어 뒤로 갑니다. 이때 줄은 `2, 3, 0, 1` 순서가 됩니다.
- `order`는 치료할 때만 1 올립니다. 뒤로 보낸 횟수는 세지 않습니다. "몇 번 부상병이 몇 번째로 치료받는가"를 알고 싶으면, 치료하는 자리에서 `id`를 찾는 번호와 비교해 그때의 `order`를 쓰면 됩니다.
- 큐에 번호를 넣었기 때문에 위급도가 같은 부상병이 여럿이어도 누가 누구인지 섞이지 않습니다. 위급도만 넣었다면 `2`가 두 명일 때 꺼낸 `2`가 누구인지 알 수 없습니다.
- 한 명을 치료하려고 줄 전체를 한 번 훑으므로, 부상병이 n명이면 O(n²)입니다. 가장 급한 것을 훑지 않고 바로 꺼내는 자료구조는 Chapter 14에서 만듭니다.

### 09-7 한 프레임씩 흘리며 입력 버퍼 만들기

게임은 시간을 잘게 나눈 **프레임**마다 "입력을 받고, 상태를 바꾸는" 일을 되풀이합니다. 프로그램으로 시간의 흐름을 흉내 낼 때도 같습니다. 반복문이 한 번 돌 때를 한 프레임으로 정하고, 그 안에서 이번 프레임에 일어나는 일을 **정해진 순서대로** 처리합니다.

액션 게임에서 공격 동작은 몇 프레임 동안 이어집니다. 그 사이에 플레이어가 다음 공격 키를 미리 누르면 어떻게 할까요? 무시하면 "분명 눌렀는데 안 나갔다"는 불만이 생깁니다. 그래서 동작 중에 누른 키를 잠시 모아 두었다가, 동작이 끝나면 하나씩 꺼내 씁니다. 이렇게 키를 모아 두는 큐를 **입력 버퍼**라고 합니다. 버퍼는 잠깐 담아 두는 곳이라는 뜻입니다.

다만 끝없이 모으면, 버튼을 연타한 뒤 손을 떼도 캐릭터가 한참 동안 공격을 이어 갑니다. 그래서 버퍼에는 최대 개수를 두고, 가득 차면 새 키를 버립니다.

실제 게임은 플레이어가 누른 키를 그때그때 받지만, 여기서는 키 입력 없이 누구나 같은 결과를 보도록 프레임마다 누른 키를 문자열 `input`에 미리 적었습니다. 글자 하나가 한 프레임이고, `.`은 아무 키도 누르지 않은 프레임입니다. 동작 하나는 3프레임 걸리고, 버퍼는 2개까지 담습니다. 아래를 실행해 출력의 프레임 번호를 따라가 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int MaxBuffer = 2;
    const int ActionFrames = 3;

    static void Main()
    {
        string input = "J.KLJK.........";
        Queue<char> buffer = new Queue<char>();
        int busyFrames = 0;

        for (int frame = 0; frame < input.Length; frame++)
        {
            char key = input[frame];
            if (key != '.')
            {
                if (buffer.Count < MaxBuffer)
                {
                    buffer.Enqueue(key);
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼에 넣음 (버퍼 {buffer.Count}개)");
                }
                else
                {
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼가 가득 차서 버림");
                }
            }

            if (busyFrames > 0)
            {
                busyFrames--;
            }
            else if (buffer.Count > 0)
            {
                char action = buffer.Dequeue();
                busyFrames = ActionFrames - 1;
                Console.WriteLine($"{frame}프레임:     {action} 동작 시작");
            }
        }
    }
}
```

**예상 출력**

```text
0프레임: J 입력 → 버퍼에 넣음 (버퍼 1개)
0프레임:     J 동작 시작
2프레임: K 입력 → 버퍼에 넣음 (버퍼 1개)
3프레임: L 입력 → 버퍼에 넣음 (버퍼 2개)
3프레임:     K 동작 시작
4프레임: J 입력 → 버퍼에 넣음 (버퍼 2개)
5프레임: K 입력 → 버퍼가 가득 차서 버림
6프레임:     L 동작 시작
9프레임:     J 동작 시작
```

**코드 해석**
- `Queue<char>`는 글자를 담는 큐입니다. `input[frame]`으로 그 프레임의 글자를 꺼냅니다.
- 한 프레임은 두 단계입니다. 먼저 키가 있으면 버퍼에 넣고, 그다음 캐릭터가 한가하면 버퍼에서 하나 꺼내 동작을 시작합니다. 두 단계의 순서를 바꾸면 결과가 달라지므로, 시간을 흘리는 코드를 쓸 때는 한 번의 반복 안에서 무엇을 먼저 할지부터 정합니다.
- `busyFrames`는 지금 동작이 끝날 때까지 남은 프레임 수입니다. 동작을 시작한 프레임도 한 프레임으로 치므로 `ActionFrames - 1`인 `2`를 넣습니다. `0`프레임에 시작한 `J`는 `1`, `2`프레임까지 이어지고, `3`프레임에 다음 동작 `K`가 시작됩니다.
- `2`프레임에 누른 `K`는 `J` 동작 중이었지만 버려지지 않고, `J`가 끝나자마자 나갑니다. 이것이 입력 버퍼의 목적입니다.
- `5`프레임의 `K`는 버퍼에 이미 `L`, `J` 두 개가 있어 버려집니다. 넣은 순서 `J K L J`대로 동작했다는 점도 확인하세요.

### 09-8 1초씩 흘리며 컨베이어 벨트 움직이기

큐 자체가 움직이는 물건의 모양일 때도 있습니다. 대장간의 컨베이어 벨트는 길이가 3칸이고, 1초에 한 칸씩 움직입니다. 입구에서 올린 상자는 3초 뒤에 출구에서 내려옵니다. 먼저 올린 상자가 먼저 내려오므로 벨트는 큐입니다.

벨트를 **칸 수가 늘 3인 큐**로 만듭니다. 칸마다 그 칸에 놓인 상자의 무게를 넣고, 빈 칸에는 `0`을 넣습니다. 1초가 흐르면 맨 앞 칸을 `Dequeue`로 꺼내고 맨 뒤에 새 칸을 `Enqueue`로 넣습니다. 한 번 꺼내고 한 번 넣으므로 큐의 칸 수는 변하지 않고, 안의 값들만 한 칸씩 앞으로 갑니다.

```text
          출구 ←          ← 입구
1초 뒤    [ 0 ][ 0 ][ 6 ]     무게 6 상자를 올림
2초 뒤    [ 0 ][ 6 ][ 0 ]     빈 칸을 넣음
3초 뒤    [ 6 ][ 0 ][ 0 ]     빈 칸을 넣음
4초 뒤    [ 0 ][ 0 ][ 5 ]     6이 내려오고 5를 올림
```

벨트는 한 번에 무게 `10`까지만 버팁니다. 상자는 `6`, `5`, `3`, `4` 순서로 올려야 하고 순서를 바꿀 수 없습니다. 다음 상자를 올리면 한도를 넘을 때는 상자 대신 빈 칸을 넣고 기다립니다. 벨트 위의 무게 합계를 매번 큐를 훑어 구하지 않도록 변수 `onBelt`에 따로 적어 두고, 올릴 때 더하고 내릴 때 뺍니다.

1초 동안 하는 일의 순서는 "맨 앞 칸을 내리고, 그다음 새 칸을 올린다"입니다. 내린 뒤에 무게를 재야, 방금 내려간 상자의 자리만큼 새 상자를 올릴 수 있습니다. 아래를 실행해 상자가 오르고 내리는 시각을 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int BeltLength = 3;
    const int MaxWeight = 10;

    static void Main()
    {
        int[] boxes = { 6, 5, 3, 4 };

        Queue<int> belt = new Queue<int>();
        for (int i = 0; i < BeltLength; i++)
        {
            belt.Enqueue(0);
        }

        int time = 0;
        int onBelt = 0;
        int next = 0;

        while (next < boxes.Length || onBelt > 0)
        {
            time++;

            int leaving = belt.Dequeue();
            if (leaving > 0)
            {
                onBelt -= leaving;
                Console.WriteLine($"{time}초: 무게 {leaving} 상자 내림");
            }

            if (next < boxes.Length && onBelt + boxes[next] <= MaxWeight)
            {
                belt.Enqueue(boxes[next]);
                onBelt += boxes[next];
                Console.WriteLine($"{time}초: 무게 {boxes[next]} 상자 올림, 벨트 위 무게 {onBelt}");
                next++;
            }
            else
            {
                belt.Enqueue(0);
                if (next < boxes.Length)
                {
                    Console.WriteLine($"{time}초: 무게 {boxes[next]} 상자는 기다림, 벨트 위 무게 {onBelt}");
                }
            }
        }

        Console.WriteLine($"모두 옮기는 데 {time}초");
    }
}
```

**예상 출력**

```text
1초: 무게 6 상자 올림, 벨트 위 무게 6
2초: 무게 5 상자는 기다림, 벨트 위 무게 6
3초: 무게 5 상자는 기다림, 벨트 위 무게 6
4초: 무게 6 상자 내림
4초: 무게 5 상자 올림, 벨트 위 무게 5
5초: 무게 3 상자 올림, 벨트 위 무게 8
6초: 무게 4 상자는 기다림, 벨트 위 무게 8
7초: 무게 5 상자 내림
7초: 무게 4 상자 올림, 벨트 위 무게 7
8초: 무게 3 상자 내림
10초: 무게 4 상자 내림
모두 옮기는 데 10초
```

**코드 해석**
- 처음에 `0`을 세 번 넣어 빈 벨트 3칸을 만듭니다. 그 뒤로는 1초마다 `Dequeue` 한 번, `Enqueue` 한 번이라 `belt.Count`는 늘 `3`입니다.
- `1`초에 올린 무게 `6` 상자는 큐의 맨 뒤에서 시작해 `2`초, `3`초에 한 칸씩 앞으로 가고 `4`초에 맨 앞에서 꺼내집니다. 올린 시각에 벨트 길이 `3`을 더한 시각입니다.
- `2`초와 `3`초에는 `6 + 5`가 `11`로 한도 `10`을 넘어 빈 칸 `0`을 넣습니다. 빈 칸도 큐에 넣어야 벨트가 움직인 것이 됩니다. 넣지 않으면 큐가 짧아져 상자가 3초보다 일찍 내려옵니다.
- `4`초에는 `6`을 먼저 내려 `onBelt`가 `0`이 된 뒤에 `5`를 올립니다. 올리기를 먼저 했다면 `6 + 5`로 또 기다려야 합니다.
- `while`의 조건은 "올릴 상자가 남았거나, 벨트 위에 상자가 있는 동안"입니다. 마지막 상자를 `7`초에 올렸으므로 그 상자가 내려오는 `10`초에 끝납니다. 마지막 상자를 올린 시각만 알면 끝나는 시각은 거기에 벨트 길이를 더한 값입니다.

### 09-9 값 둘을 묶어 넣는 struct Cell

큐에 넣을 것이 값 하나가 아닐 때가 있습니다. 미로의 칸은 x와 y 두 숫자가 있어야 한 칸입니다. Chapter 03에서 플레이어 위치를 `px`, `py` 두 변수로 따로 두었습니다. 플레이어 하나라면 괜찮지만, 큐에 칸 여러 개를 넣으려면 x용 큐와 y용 큐를 따로 두고 늘 같이 넣고 같이 꺼내야 합니다. 한쪽만 꺼내는 실수를 하면 두 큐가 어긋납니다.

C# 과정 Chapter 15에서 실수 두 개를 `struct Vec2`로 묶었던 것처럼, 칸 좌표 두 개도 하나로 묶으면 됩니다. 다만 격자 칸 번호는 `2.5`번 칸 같은 것이 없는 **정수**입니다. 그래서 정수 `X`, `Y`를 담는 `struct`를 따로 만들고 이름을 **`Cell`**이라고 붙입니다. 칸이라는 뜻입니다. 이 `Cell`을 Chapter 20의 길 찾기에서 그대로 씁니다.

아래를 실행해 `Cell`을 만들고, 복사하고, 비교한 뒤 `Queue<Cell>`에 넣었다 꺼내 보세요. 좌표는 Chapter 03 미로의 출발 칸 `(1, 1)`과 도착 칸 `(13, 7)`입니다.

```csharp
using System;
using System.Collections.Generic;

struct Cell
{
    public int X;
    public int Y;

    public Cell(int x, int y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Cell player = new Cell(1, 1);
        Cell goal = new Cell(13, 7);
        Console.WriteLine($"플레이어 {player}, 도착 {goal}");

        Cell next = player;
        next.X += 1;
        Console.WriteLine($"한 칸 오른쪽 {next}, 원래 자리 {player}");

        bool same = player.X == goal.X && player.Y == goal.Y;
        Console.WriteLine($"도착 칸인가? {same}");

        Queue<Cell> path = new Queue<Cell>();
        path.Enqueue(player);
        path.Enqueue(next);
        path.Enqueue(new Cell(3, 1));

        while (path.Count > 0)
        {
            Cell c = path.Dequeue();
            Console.WriteLine($"꺼냄 {c}, X는 {c.X}, Y는 {c.Y}");
        }
    }
}
```

**예상 출력**

```text
플레이어 (1, 1), 도착 (13, 7)
한 칸 오른쪽 (2, 1), 원래 자리 (1, 1)
도착 칸인가? False
꺼냄 (1, 1), X는 1, Y는 1
꺼냄 (2, 1), X는 2, Y는 1
꺼냄 (3, 1), X는 3, Y는 1
```

**코드 해석**
- 생성자 `Cell(int x, int y)`와 `ToString`은 C# 과정 Chapter 15의 `Vec2`와 모양이 같고, 필드 타입만 `int`입니다.
- `Cell next = player;`는 값 복사입니다. C# Chapter 15에서 본 대로 `next.X`를 바꿔도 `player`는 그대로입니다. "한 칸 옆이 어디인가"를 원래 위치를 망가뜨리지 않고 계산할 수 있습니다.
- 두 칸이 같은지는 `X`끼리, `Y`끼리 비교해 `&&`로 묶습니다. 이 모양을 뒤 장에서 자주 씁니다.
- `Queue<Cell>`은 `Cell`을 통째로 넣고 통째로 꺼냅니다. `Dequeue` 한 번에 `X`와 `Y`가 함께 나오므로 두 값이 어긋날 일이 없습니다.
- 묶을 값이 좌표가 아니어도 같습니다. 09-6의 번호와 위급도처럼 함께 다녀야 하는 값 둘은 필드 둘인 `struct`로 묶어 큐에 넣을 수 있습니다.

### 09-10 먼저 넣은 것 먼저: 가까운 곳부터 한 겹씩

큐의 "먼저 넣은 것이 먼저 나온다"는 성질은 Chapter 20의 길 찾기에서 핵심 역할을 합니다. 시작 칸 `(0, 0)`에서 출발해, 칸을 하나 꺼낼 때마다 그 칸의 오른쪽 칸과 아래쪽 칸을 큐에 넣습니다. 시작에서 몇 걸음 떨어졌는지도 함께 기억해야 하므로, 칸을 담는 `Queue<Cell>`과 걸음 수를 담는 `Queue<int>`를 나란히 두고 항상 같이 넣고 같이 꺼냅니다. 끝없이 퍼지지 않도록 2걸음까지만 넣습니다.

아래를 실행해 꺼내는 순서에서 걸음 수가 어떻게 늘어나는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

struct Cell
{
    public int X;
    public int Y;

    public Cell(int x, int y)
    {
        X = x;
        Y = y;
    }

    public override string ToString()
    {
        return $"({X}, {Y})";
    }
}

class Program
{
    static void Main()
    {
        Queue<Cell> cells = new Queue<Cell>();
        Queue<int> steps = new Queue<int>();

        cells.Enqueue(new Cell(0, 0));
        steps.Enqueue(0);

        while (cells.Count > 0)
        {
            Cell c = cells.Dequeue();
            int step = steps.Dequeue();
            Console.WriteLine($"꺼냄 {c} 걸음 {step}");

            if (step < 2)
            {
                cells.Enqueue(new Cell(c.X + 1, c.Y));
                steps.Enqueue(step + 1);
                cells.Enqueue(new Cell(c.X, c.Y + 1));
                steps.Enqueue(step + 1);
            }
        }
    }
}
```

**예상 출력**

```text
꺼냄 (0, 0) 걸음 0
꺼냄 (1, 0) 걸음 1
꺼냄 (0, 1) 걸음 1
꺼냄 (2, 0) 걸음 2
꺼냄 (1, 1) 걸음 2
꺼냄 (1, 1) 걸음 2
꺼냄 (0, 2) 걸음 2
```

**코드 해석**
- 걸음 수가 `0`, `1, 1`, `2, 2, 2, 2`처럼 **작은 것부터 차례로** 나옵니다. 1걸음 칸들을 모두 꺼낸 뒤에야 2걸음 칸이 나옵니다. 1걸음 칸들이 큐에 먼저 들어갔기 때문입니다.
- 이 성질 덕분에, 어떤 칸이 처음 꺼내질 때의 걸음 수가 곧 시작에서 그 칸까지의 **가장 짧은** 걸음 수가 됩니다. Chapter 20의 최단 경로가 이 생각 하나로 만들어집니다.
- `(1, 1)`이 두 번 나왔습니다. `(1, 0)`의 아래쪽과 `(0, 1)`의 오른쪽이 같은 칸이기 때문입니다. 걸음 수 제한이 없다면 같은 칸이 계속 불어나 큐가 끝나지 않습니다. 이미 넣은 칸을 다시 넣지 않는 방법은 Chapter 20에서 만듭니다.

같은 코드에서 `Queue`를 Chapter 08의 `Stack`으로 바꾸면 결과가 완전히 달라집니다. 스택은 **나중에 넣은 것이 먼저** 나오므로, 방금 넣은 아래쪽 칸을 바로 꺼내고, 또 그 아래쪽을 꺼내는 식으로 한 방향으로 끝까지 파고든 뒤에야 돌아옵니다. 그러면 처음 꺼낸 순간의 걸음 수가 가장 짧다는 보장이 사라집니다. 가까운 곳부터 한 겹씩 넓혀 가야 하는 일에는 큐를, 한 길로 끝까지 가 보고 되돌아오는 일에는 스택을 씁니다.

| 자료구조 | 꺼내는 순서 | 퍼지는 모양 | 어울리는 일 |
|---|---|---|---|
| `Queue` | 먼저 넣은 것 먼저 | 가까운 곳부터 한 겹씩 | 최단 거리, 행동 예약, 입력 버퍼 |
| `Stack` | 나중에 넣은 것 먼저 | 한 방향으로 깊이 | 되돌리기, 미로를 한 길로 끝까지 가 보기 |

> **Unity에서는** 격투 게임이나 액션 게임의 선입력을 09-7과 같은 `Queue` 입력 버퍼로 만들고, 턴제 전투의 행동 순서는 09-5처럼 꺼낸 캐릭터를 다시 뒤에 넣는 큐로 돌립니다. 칸 좌표는 Unity가 제공하는 `struct`인 `Vector2Int`가 이 장의 `Cell`과 같은 역할을 합니다.

### 09-11 프로그래머스에서 풀어 보기

- 기능개발: https://school.programmers.co.kr/learn/courses/30/lessons/42586
  09-4의 올림 나눗셈으로 걸리는 날을 구해 큐에 넣고, 맨 앞을 꺼낸 뒤 `Peek`으로 보며 묶어 꺼내는 생각을 씁니다.
- 프로세스: https://school.programmers.co.kr/learn/courses/30/lessons/42587
  09-6처럼 큐에 번호를 넣고, 줄에 더 급한 것이 있으면 다시 뒤에 넣으며 꺼낸 차례를 세는 생각을 씁니다.
- 다리를 지나는 트럭: https://school.programmers.co.kr/learn/courses/30/lessons/42583
  09-8처럼 칸 수가 정해진 큐에 빈 칸을 `0`으로 넣고 1초씩 흘리는 생각을 씁니다.

## 연습문제

### 1. 가득 찬 원형 큐

09-2의 `IntQueue`를 그대로 쓰고, 칸이 3개인 큐로 아래 순서를 실행하세요. `1, 2, 3` 넣기 → 하나 꺼내기 → `4` 넣기 → `5` 넣기 시도 → 남은 값 모두 꺼내기. `5`를 넣을 때 난 예외는 `try-catch`로 메시지만 출력하고, 마지막 꺼내기는 `while (queue.Count() > 0)`을 씁니다.

```text
꺼냄: 1
큐가 가득 찼습니다
2 3 4 
```

<details><summary>정답</summary>

```csharp
using System;

class IntQueue
{
    int[] items;
    int head;
    int count;

    public IntQueue(int capacity)
    {
        items = new int[capacity];
        head = 0;
        count = 0;
    }

    public int Count()
    {
        return count;
    }

    public void Enqueue(int value)
    {
        if (count == items.Length)
        {
            throw new Exception("큐가 가득 찼습니다");
        }
        int tail = (head + count) % items.Length;
        items[tail] = value;
        count++;
    }

    public int Dequeue()
    {
        if (count == 0)
        {
            throw new Exception("큐가 비었습니다");
        }
        int value = items[head];
        head = (head + 1) % items.Length;
        count--;
        return value;
    }
}

class Program
{
    static void Main()
    {
        IntQueue queue = new IntQueue(3);
        queue.Enqueue(1);
        queue.Enqueue(2);
        queue.Enqueue(3);
        Console.WriteLine($"꺼냄: {queue.Dequeue()}");
        queue.Enqueue(4);

        try
        {
            queue.Enqueue(5);
        }
        catch (Exception ex)
        {
            Console.WriteLine(ex.Message);
        }

        while (queue.Count() > 0)
        {
            Console.Write($"{queue.Dequeue()} ");
        }
        Console.WriteLine();
    }
}
```

칸이 3개이므로 `1`을 꺼낸 뒤 `4`는 `(1 + 2) % 3`인 0번 칸에 들어가고, `5`에서는 `count`가 3이라 가득 찹니다.

</details>

### 2. 독 늪의 턴 순서

용사, 궁수, 마법사가 독 늪에 빠졌습니다. 번호 순서대로 차례가 돌아오고, 차례가 올 때마다 독 피해 `2`를 받습니다. HP가 남으면 줄 맨 뒤로 가서 다음 차례를 기다리고, HP가 `0` 이하가 되면 쓰러져 줄에서 빠집니다. 처음 HP는 `5`, `2`, `4`입니다. 큐에는 번호를 넣고, 이름과 HP는 배열에서 찾습니다.

```csharp
string[] names = { "용사", "궁수", "마법사" };
int[] hp = { 5, 2, 4 };
```

```text
용사: HP 3
궁수: HP 0, 쓰러짐
마법사: HP 2
용사: HP 1
마법사: HP 0, 쓰러짐
용사: HP -1, 쓰러짐
```

<details><summary>정답</summary>

09-5와 같은 모양입니다. 꺼낸 번호의 HP를 깎고, 남았을 때만 같은 번호를 다시 넣습니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int PoisonDamage = 2;

    static void Main()
    {
        string[] names = { "용사", "궁수", "마법사" };
        int[] hp = { 5, 2, 4 };

        Queue<int> turns = new Queue<int>();
        for (int i = 0; i < hp.Length; i++)
        {
            turns.Enqueue(i);
        }

        while (turns.Count > 0)
        {
            int id = turns.Dequeue();
            hp[id] -= PoisonDamage;

            if (hp[id] > 0)
            {
                turns.Enqueue(id);
                Console.WriteLine($"{names[id]}: HP {hp[id]}");
            }
            else
            {
                Console.WriteLine($"{names[id]}: HP {hp[id]}, 쓰러짐");
            }
        }
    }
}
```

</details>

### 3. 버퍼를 1칸으로 줄이기

09-7의 입력 버퍼에서 `MaxBuffer`를 `1`로 바꾸고 같은 `input` `"J.KLJK........."`로 실행하세요. 코드에서 `MaxBuffer` 한 줄만 바꿉니다. 어떤 키가 버려지는지 예상한 뒤 실행 결과와 비교합니다. 버려지는 키가 있는 프레임마다 `버퍼가 가득 차서 버림` 줄이 나오고, 동작 시작 줄은 세 번입니다.

```text
3프레임: L 입력 → 버퍼가 가득 차서 버림
```

<details><summary>정답</summary>

키를 넣는 일이 꺼내는 일보다 **먼저**라서, `3`프레임에는 `K`가 아직 버퍼에 있는 상태로 `L`이 들어오려다 버려집니다. 그 뒤 `K`가 꺼내지고, `4`프레임의 `J`는 빈 버퍼에 들어가며, `5`프레임의 `K`는 다시 버려집니다. 동작은 `J`, `K`, `J` 순서입니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int MaxBuffer = 1;
    const int ActionFrames = 3;

    static void Main()
    {
        string input = "J.KLJK.........";
        Queue<char> buffer = new Queue<char>();
        int busyFrames = 0;

        for (int frame = 0; frame < input.Length; frame++)
        {
            char key = input[frame];
            if (key != '.')
            {
                if (buffer.Count < MaxBuffer)
                {
                    buffer.Enqueue(key);
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼에 넣음 (버퍼 {buffer.Count}개)");
                }
                else
                {
                    Console.WriteLine($"{frame}프레임: {key} 입력 → 버퍼가 가득 차서 버림");
                }
            }

            if (busyFrames > 0)
            {
                busyFrames--;
            }
            else if (buffer.Count > 0)
            {
                char action = buffer.Dequeue();
                busyFrames = ActionFrames - 1;
                Console.WriteLine($"{frame}프레임:     {action} 동작 시작");
            }
        }
    }
}
```

```text
0프레임: J 입력 → 버퍼에 넣음 (버퍼 1개)
0프레임:     J 동작 시작
2프레임: K 입력 → 버퍼에 넣음 (버퍼 1개)
3프레임: L 입력 → 버퍼가 가득 차서 버림
3프레임:     K 동작 시작
4프레임: J 입력 → 버퍼에 넣음 (버퍼 1개)
5프레임: K 입력 → 버퍼가 가득 차서 버림
6프레임:     J 동작 시작
```

</details>

### 4. 더 튼튼한 벨트

09-8의 컨베이어 벨트에서 `MaxWeight`를 `11`로 바꾸고 같은 상자 `6`, `5`, `3`, `4`로 실행하세요. 코드에서 `MaxWeight` 한 줄만 바꿉니다. 모두 옮기는 데 몇 초가 걸리는지 종이에 벨트 3칸을 그려 1초씩 따라가 본 뒤 실행 결과와 비교합니다.

```text
모두 옮기는 데 8초
```

<details><summary>정답</summary>

한도가 `11`이면 `2`초에 `6 + 5`를 함께 실을 수 있습니다. `3`초에는 `11 + 3`이 한도를 넘어 한 번 기다리고, `4`초에 `6`이 내려간 뒤 `3`을, `5`초에 `5`가 내려간 뒤 `4`를 올립니다. 마지막 상자를 `5`초에 올렸으므로 벨트 길이 `3`을 더한 `8`초에 끝납니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const int BeltLength = 3;
    const int MaxWeight = 11;

    static void Main()
    {
        int[] boxes = { 6, 5, 3, 4 };

        Queue<int> belt = new Queue<int>();
        for (int i = 0; i < BeltLength; i++)
        {
            belt.Enqueue(0);
        }

        int time = 0;
        int onBelt = 0;
        int next = 0;

        while (next < boxes.Length || onBelt > 0)
        {
            time++;

            int leaving = belt.Dequeue();
            if (leaving > 0)
            {
                onBelt -= leaving;
                Console.WriteLine($"{time}초: 무게 {leaving} 상자 내림");
            }

            if (next < boxes.Length && onBelt + boxes[next] <= MaxWeight)
            {
                belt.Enqueue(boxes[next]);
                onBelt += boxes[next];
                Console.WriteLine($"{time}초: 무게 {boxes[next]} 상자 올림, 벨트 위 무게 {onBelt}");
                next++;
            }
            else
            {
                belt.Enqueue(0);
                if (next < boxes.Length)
                {
                    Console.WriteLine($"{time}초: 무게 {boxes[next]} 상자는 기다림, 벨트 위 무게 {onBelt}");
                }
            }
        }

        Console.WriteLine($"모두 옮기는 데 {time}초");
    }
}
```

```text
1초: 무게 6 상자 올림, 벨트 위 무게 6
2초: 무게 5 상자 올림, 벨트 위 무게 11
3초: 무게 3 상자는 기다림, 벨트 위 무게 11
4초: 무게 6 상자 내림
4초: 무게 3 상자 올림, 벨트 위 무게 8
5초: 무게 5 상자 내림
5초: 무게 4 상자 올림, 벨트 위 무게 7
7초: 무게 3 상자 내림
8초: 무게 4 상자 내림
모두 옮기는 데 8초
```

</details>

---

[<< 이전 문서](./08-stack.md) / [다음 문서 >>](./10-linked-list.md)

[상위 문서로 돌아가기](./README.md)
