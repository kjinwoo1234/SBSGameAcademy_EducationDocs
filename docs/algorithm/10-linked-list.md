# Chapter 10 연결 리스트

## 학습 목표
- 노드가 다음 노드를 가리키며 이어지는 연결 리스트의 구조를 그림과 코드로 설명할 수 있다.
- 연결 리스트의 앞에 넣기·뒤에 넣기·찾기·지우기를 직접 구현할 수 있다.
- 배열과 연결 리스트의 장단점을 비교하고, C#의 `LinkedList<T>`를 쓸 수 있다.

## 본문

> **먼저 읽고 오세요.** 이 장은 `class`로 만든 변수가 객체 자체가 아니라 객체를 **가리킨다**는 성질을 계속 씁니다. C# 과정 Chapter 24 **메모리 관리**의 06-1 「스택과 힙, 값과 참조」를 먼저 다시 읽고 오세요.

### 10-1 배열 맨 앞에 끼워 넣기의 불편

C# Chapter 27의 뱀 게임은 `List`의 `Insert(0, 값)`으로 새 머리를 맨 앞에 넣었습니다. 편해 보이지만 `List` 안쪽은 배열이라, 맨 앞에 칸을 만들려면 기존 값을 **모두 한 칸씩 뒤로** 옮겨야 합니다. 값이 1만 개이면 한 번 넣을 때마다 1만 번을 옮깁니다. 아래를 실행해 배열 앞에 값 하나를 넣을 때 몇 번 옮기는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] items = new int[8];
        int count = 5;
        for (int i = 0; i < count; i++)
        {
            items[i] = (i + 1) * 10;
        }

        int moves = 0;
        for (int i = count; i > 0; i--)
        {
            items[i] = items[i - 1];
            moves++;
        }
        items[0] = 5;
        count++;

        for (int i = 0; i < count; i++)
        {
            Console.Write(items[i] + " ");
        }
        Console.WriteLine();
        Console.WriteLine($"옮긴 횟수: {moves}");
    }
}
```

**예상 출력**

```text
5 10 20 30 40 50 
옮긴 횟수: 5
```

**코드 해석**
- 뒤에서부터 `items[i] = items[i - 1];`로 한 칸씩 밀어야 앞의 값을 덮어쓰지 않습니다. Chapter 06 삽입 정렬의 밀기와 같습니다.
- 값이 5개라 5번 옮겼습니다. 맨 앞에 넣기는 값 개수에 비례하는 O(n)입니다.

해결 아이디어는 보물찾기 쪽지입니다. 쪽지마다 보물 이름과 함께 "다음 쪽지는 어디에 있다"가 적혀 있으면, 쪽지들은 아무 데나 흩어져 있어도 첫 쪽지만 알면 끝까지 따라갈 수 있습니다. 새 쪽지를 맨 앞에 넣고 싶으면, 새 쪽지에 "다음은 원래 첫 쪽지"라고 적고 이제부터 새 쪽지를 첫 쪽지로 삼으면 끝납니다. 다른 쪽지는 하나도 옮기지 않습니다.

이렇게 값마다 다음 값의 위치를 함께 들고 줄줄이 이어진 자료구조를 **연결 리스트**라고 합니다. 쪽지 한 장에 해당하는 값과 다음 위치의 묶음은 **노드**라고 부릅니다.

### 10-2 `class Node`와 `null`

노드는 C# Chapter 09의 클래스로 만듭니다. 값 `Value`와 다음 노드 `Next` 두 필드가 있습니다. `Next`의 타입이 `Node` 자신이라는 점이 핵심입니다. C# Chapter 24에서 본 것처럼 `class` 타입 변수에는 객체를 가리키는 화살표가 들어가므로, `Next`는 "다음 노드를 가리키는 화살표"가 됩니다.

마지막 노드는 가리킬 다음 노드가 없습니다. 이때 `Next`에는 **`null`**이 들어 있습니다. `null`은 참조 타입 변수가 **아무 객체도 가리키지 않는다**는 뜻의 값이고, 클래스 필드를 따로 정하지 않으면 처음부터 `null`입니다. 그래서 "끝까지 따라가기"는 "`null`을 만날 때까지 `Next`를 따라가기"입니다.

```text
first
  │
  ▼
[10 | ●]──▶[20 | ●]──▶[30 | null]
```

아래를 실행해 노드 세 개를 손으로 이은 뒤, 첫 노드부터 끝까지 따라가 출력해 보세요.

```csharp
using System;

class Node
{
    public int Value;
    public Node Next;

    public Node(int value)
    {
        Value = value;
    }
}

class Program
{
    static void Main()
    {
        Node first = new Node(10);
        Node second = new Node(20);
        Node third = new Node(30);

        first.Next = second;
        second.Next = third;

        Node current = first;
        while (current != null)
        {
            Console.Write(current.Value + " -> ");
            current = current.Next;
        }
        Console.WriteLine("끝");
    }
}
```

**예상 출력**

```text
10 -> 20 -> 30 -> 끝
```

**코드 해석**
- `first.Next = second;`는 `first` 노드의 화살표가 `second` 노드를 가리키게 합니다. 노드를 복사하는 것이 아닙니다.
- `third.Next`는 정하지 않았으므로 `null`입니다. 그래서 세 번째 노드가 끝입니다.
- `current = current.Next;`는 지금 노드에서 화살표를 따라 다음 노드로 한 칸 옮깁니다. `current`가 `null`이 되면 `while`이 끝납니다.
- `current`가 `null`인데 `current.Value`를 읽으면 `NullReferenceException`이 납니다. `while (current != null)` 검사가 이것을 막습니다.

Visual Studio에서는 `public Node Next;` 줄이나 `null`을 다루는 줄에 초록 물결선 경고가 보일 수 있습니다. "`null`이 들어갈 수 있다"는 안내일 뿐 실행에는 문제가 없습니다. 이 경고를 다루는 방법은 C# 과정 Chapter 28에서 배웁니다.

### 10-3 앞에 넣기

노드를 손으로 잇기는 번거로우므로 연결 리스트를 관리하는 클래스 `MyLinkedList`를 만듭니다. 이 클래스는 첫 노드 `head`와 개수 `count`만 기억합니다. 리스트가 비어 있으면 `head`는 `null`입니다.

**앞에 넣기**는 10-1의 쪽지 아이디어 그대로 두 줄입니다. 새 노드의 `Next`가 지금의 `head`를 가리키게 하고, `head`를 새 노드로 바꿉니다. 두 줄의 순서를 바꾸면 원래 첫 노드를 잃어버리므로 순서가 중요합니다.

```text
넣기 전:  head ──▶[20]──▶[30]
1단계:    [10]──▶[20]──▶[30]      newNode.Next = head
2단계:    head ──▶[10]──▶[20]──▶[30]   head = newNode
```

아래를 실행해 나중에 넣은 값이 앞에 오는지 확인해 보세요.

```csharp
using System;

class Node
{
    public int Value;
    public Node Next;

    public Node(int value)
    {
        Value = value;
    }
}

class MyLinkedList
{
    Node head;
    int count;

    public int Count()
    {
        return count;
    }

    public void AddFirst(int value)
    {
        Node newNode = new Node(value);
        newNode.Next = head;
        head = newNode;
        count++;
    }

    public void Print()
    {
        Node current = head;
        while (current != null)
        {
            Console.Write(current.Value + " ");
            current = current.Next;
        }
        Console.WriteLine($"(개수 {count})");
    }
}

class Program
{
    static void Main()
    {
        MyLinkedList list = new MyLinkedList();
        list.AddFirst(30);
        list.AddFirst(20);
        list.AddFirst(10);
        list.Print();
    }
}
```

**예상 출력**

```text
10 20 30 (개수 3)
```

**코드 해석**
- 리스트가 비어 있을 때 `AddFirst(30)`을 하면 `newNode.Next = head;`로 `null`이 들어가 30이 마지막 노드가 됩니다. 빈 리스트를 따로 처리할 필요가 없습니다.
- 값이 몇 개든 `AddFirst`는 두 줄로 끝납니다. 아무것도 옮기지 않으므로 O(1)입니다.
- `Print`는 10-2의 따라가기 `while`을 메서드로 옮긴 것입니다.

### 10-4 뒤에 넣기

**뒤에 넣기**는 마지막 노드의 `Next`가 새 노드를 가리키게 하면 됩니다. 그런데 `MyLinkedList`는 `head`만 기억하므로 마지막 노드를 찾으려면 처음부터 따라가야 합니다. "다음이 `null`인 노드"가 마지막입니다. 리스트가 비어 있으면 마지막 노드가 없으므로 새 노드를 `head`로 삼습니다.

10-3의 `MyLinkedList` 안에 아래 `AddLast` 메서드를 추가하고, `Main`을 바꿔 실행해 보세요.

```csharp
    public void AddLast(int value)
    {
        Node newNode = new Node(value);
        count++;

        if (head == null)
        {
            head = newNode;
            return;
        }

        Node current = head;
        while (current.Next != null)
        {
            current = current.Next;
        }
        current.Next = newNode;
    }
```

`Program`의 `Main`은 아래처럼 바꿉니다.

```csharp
    static void Main()
    {
        MyLinkedList list = new MyLinkedList();
        list.AddLast(10);
        list.AddLast(20);
        list.AddFirst(5);
        list.AddLast(30);
        list.Print();
    }
```

**예상 출력**

```text
5 10 20 30 (개수 4)
```

**코드 해석**
- 10-3의 `while (current != null)`과 달리 여기서는 `while (current.Next != null)`입니다. 마지막 노드에서 멈춰야 그 노드의 `Next`를 바꿀 수 있기 때문입니다.
- 첫 `AddLast(10)`은 리스트가 비어 있어 `head = newNode;`로 끝납니다.
- 노드가 `n`개이면 끝까지 가는 데 `n`번 걸리므로 O(n)입니다. 마지막 노드를 가리키는 `tail` 필드를 하나 더 두면 O(1)로 줄일 수 있습니다. 10-8의 `LinkedList<T>`도 맨 뒤 노드를 바로 찾을 수 있게 만들어져 있습니다.

### 10-5 찾기

연결 리스트에서 값을 찾으려면 `head`부터 하나씩 따라가며 비교합니다. 배열을 앞에서부터 한 칸씩 보며 찾는 것과 같습니다. 배열처럼 `list[3]`으로 바로 건너뛸 수 없다는 점이 연결 리스트의 약점입니다. 세 번째 노드를 보려면 첫째와 둘째를 반드시 거쳐야 합니다.

찾은 노드를 돌려주면 그 노드의 값을 바로 고칠 수 있습니다. 없으면 `null`을 돌려줍니다. 10-4까지 만든 `MyLinkedList` 안에 아래 `Find`를 추가하고 `Main`을 바꿔 실행해 보세요.

```csharp
    public Node Find(int value)
    {
        Node current = head;
        while (current != null)
        {
            if (current.Value == value)
            {
                return current;
            }
            current = current.Next;
        }
        return null;
    }
```

`Main`은 아래처럼 바꿉니다. 20을 찾아 25로 고치고, 없는 값 99도 찾아봅니다.

```csharp
    static void Main()
    {
        MyLinkedList list = new MyLinkedList();
        list.AddLast(10);
        list.AddLast(20);
        list.AddLast(30);

        Node found = list.Find(20);
        if (found != null)
        {
            found.Value = 25;
        }
        list.Print();

        Console.WriteLine(list.Find(99) == null);
    }
```

**예상 출력**

```text
10 25 30 (개수 3)
True
```

**코드 해석**
- `Find`는 같은 값을 만나면 그 **노드**를 돌려줍니다. 돌려받은 `found`는 리스트 안의 노드와 같은 객체를 가리키므로 `found.Value = 25;`가 리스트에 그대로 보입니다.
- 끝까지 없으면 `return null;`입니다. 돌려받은 쪽은 쓰기 전에 `found != null`을 꼭 검사합니다.

### 10-6 지우기

값 20을 지우려면, 20 바로 **앞** 노드의 화살표가 20을 건너뛰어 그다음 노드를 가리키게 하면 됩니다. 아무도 가리키지 않게 된 20 노드는 C# Chapter 24의 GC가 알아서 치웁니다.

```text
지우기 전:  [10]──▶[20]──▶[30]
지운 뒤:    [10]─────────▶[30]      prev.Next = prev.Next.Next
```

그래서 지울 노드가 아니라 그 앞 노드 `prev`를 찾아야 합니다. `prev.Next.Value`가 찾는 값인지 보면서 따라갑니다. 단, 맨 앞 노드는 앞 노드가 없으므로 따로 처리합니다. `head`를 다음 노드로 옮기면 맨 앞이 지워집니다. 아래는 지금까지의 메서드를 모두 모은 전체 코드입니다. 실행해 맨 앞, 가운데, 없는 값 지우기를 확인해 보세요.

```csharp
using System;

class Node
{
    public int Value;
    public Node Next;

    public Node(int value)
    {
        Value = value;
    }
}

class MyLinkedList
{
    Node head;
    int count;

    public int Count()
    {
        return count;
    }

    public void AddFirst(int value)
    {
        Node newNode = new Node(value);
        newNode.Next = head;
        head = newNode;
        count++;
    }

    public void AddLast(int value)
    {
        Node newNode = new Node(value);
        count++;

        if (head == null)
        {
            head = newNode;
            return;
        }

        Node current = head;
        while (current.Next != null)
        {
            current = current.Next;
        }
        current.Next = newNode;
    }

    public Node Find(int value)
    {
        Node current = head;
        while (current != null)
        {
            if (current.Value == value)
            {
                return current;
            }
            current = current.Next;
        }
        return null;
    }

    public bool Remove(int value)
    {
        if (head == null)
        {
            return false;
        }

        if (head.Value == value)
        {
            head = head.Next;
            count--;
            return true;
        }

        Node prev = head;
        while (prev.Next != null)
        {
            if (prev.Next.Value == value)
            {
                prev.Next = prev.Next.Next;
                count--;
                return true;
            }
            prev = prev.Next;
        }
        return false;
    }

    public void Print()
    {
        Node current = head;
        while (current != null)
        {
            Console.Write(current.Value + " ");
            current = current.Next;
        }
        Console.WriteLine($"(개수 {count})");
    }
}

class Program
{
    static void Main()
    {
        MyLinkedList list = new MyLinkedList();
        list.AddLast(10);
        list.AddLast(20);
        list.AddLast(30);
        list.AddLast(40);
        list.Print();

        list.Remove(10);
        list.Print();

        list.Remove(30);
        list.Print();

        Console.WriteLine(list.Remove(99));
    }
}
```

**예상 출력**

```text
10 20 30 40 (개수 4)
20 30 40 (개수 3)
20 40 (개수 2)
False
```

**코드 해석**
- `head.Value == value`이면 `head = head.Next;` 한 줄로 맨 앞이 빠집니다. 10을 지운 뒤 20이 새 첫 노드가 되었습니다.
- 가운데는 `prev.Next.Value`를 보고, 찾으면 `prev.Next = prev.Next.Next;`로 건너뜁니다. 30을 지울 때 `prev`는 20 노드였습니다.
- 지울 노드의 앞 노드를 이미 알고 있다면 지우기는 화살표 하나만 바꾸는 O(1)입니다. 찾는 데 걸리는 시간이 O(n)입니다.
- 없는 값은 끝까지 가도 못 찾아 `false`를 돌려주고, 개수도 그대로입니다.

### 10-7 배열과 연결 리스트 비교

두 자료구조는 잘하는 일이 서로 반대입니다. 배열과 그것을 바탕으로 한 `List<T>`는 칸이 나란히 붙어 있어 번호로 바로 찾아가지만, 중간이나 앞에 넣고 빼려면 뒤쪽 값을 옮겨야 합니다. 연결 리스트는 화살표만 바꾸면 넣고 빼지만, 번호로 바로 찾아갈 수 없고 노드마다 화살표를 담을 공간이 더 듭니다.

| 하는 일 | 배열·`List<T>` | 연결 리스트 |
|---|---|---|
| `k`번째 값 읽기 | O(1). 번호로 바로 감 | O(n). 앞에서부터 따라감 |
| 맨 앞에 넣기·빼기 | O(n). 모두 옮김 | O(1). 화살표만 바꿈 |
| 맨 뒤에 넣기 | 대부분 O(1) | `tail`이 있으면 O(1) |
| 아는 노드 바로 뒤에 넣기·지우기 | O(n). 뒤쪽을 옮김 | O(1). 화살표만 바꿈 |
| 값 찾기 | O(n). 정렬했으면 이진 탐색 O(log n) | O(n). 이진 탐색 불가 |
| 메모리 | 값만 저장 | 값 + 다음 노드 화살표 |

게임 코드에서는 번호로 읽는 일이 훨씬 많아서 보통 `List<T>`를 먼저 씁니다. 맨 앞이나 중간에서 넣고 빼는 일이 아주 잦을 때 연결 리스트를 고릅니다.

### 10-8 C#의 `LinkedList<T>`

C#에는 연결 리스트가 **`LinkedList<T>`**로 이미 들어 있습니다. `using System.Collections.Generic;`이 필요하고, 앞뒤 넣기는 `AddFirst(값)`, `AddLast(값)`, 앞뒤 빼기는 `RemoveFirst()`, `RemoveLast()`입니다. 맨 앞과 맨 뒤 노드는 `First`, `Last` 속성으로 얻고, 노드의 값은 `.Value`로 읽습니다. 맨 뒤 노드를 바로 찾을 수 있고, 노드마다 다음 노드뿐 아니라 앞 노드를 가리키는 화살표도 들고 있습니다. 그래서 맨 뒤를 뺄 때도 앞 노드를 찾으러 처음부터 따라갈 필요가 없어 앞뒤 넣기·빼기가 모두 O(1)입니다. 번호로 읽는 `list[0]` 같은 문법은 없습니다.

화면에 최근 전투 메시지 3줄만 남기는 로그를 만들어 봅시다. 새 메시지는 뒤에 넣고, 3줄을 넘으면 가장 오래된 맨 앞 줄을 뺍니다. 아래를 실행해 오래된 메시지부터 사라지는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void AddLog(LinkedList<string> log, string message)
    {
        log.AddLast(message);
        if (log.Count > 3)
        {
            log.RemoveFirst();
        }
    }

    static void Main()
    {
        LinkedList<string> log = new LinkedList<string>();
        string[] messages = { "슬라임 등장", "공격 12", "슬라임 처치", "금화 5", "박쥐 등장" };

        foreach (string m in messages)
        {
            AddLog(log, m);
        }

        foreach (string line in log)
        {
            Console.WriteLine(line);
        }
        Console.WriteLine($"가장 오래된 줄: {log.First.Value}");
        Console.WriteLine($"가장 최근 줄: {log.Last.Value}");
    }
}
```

**예상 출력**

```text
슬라임 처치
금화 5
박쥐 등장
가장 오래된 줄: 슬라임 처치
가장 최근 줄: 박쥐 등장
```

**코드 해석**
- `log.AddLast(message)`로 뒤에 붙이고, `log.Count > 3`이면 `log.RemoveFirst()`로 맨 앞을 뺍니다. 둘 다 O(1)입니다.
- `foreach`는 10-2의 `while (current != null)` 따라가기를 대신해 줍니다.
- `log.First`는 첫 **노드**이고, 값은 `log.First.Value`입니다. 리스트가 비어 있으면 `First`가 `null`이므로 `.Value`를 읽기 전에 `log.Count > 0`인지 확인해야 합니다.

> **Unity에서는** 게임 코드의 목록 대부분을 `List<T>`로 씁니다. `LinkedList<T>`는 위의 메시지 로그처럼 앞뒤에서 자주 넣고 빼는 곳에 가끔 씁니다. 연결 리스트의 "객체가 다른 객체를 가리킨다"는 생각은 오히려 Unity 곳곳에 있습니다. Hierarchy 창에서 오브젝트마다 부모 `Transform`을 가리키고, 부모는 자식들을 가리킵니다.

## 연습문제

### 1. 모든 값의 합

10-6의 `MyLinkedList`에 모든 노드 값의 합을 돌려주는 `public int Sum()`을 추가하세요. `AddLast`로 `10`, `20`, `30`, `40`을 넣은 뒤 합을 출력합니다. `head`부터 `while (current != null)`로 따라가며 더합니다.

```text
합: 100
```

<details><summary>정답</summary>

```csharp
using System;

class Node
{
    public int Value;
    public Node Next;

    public Node(int value)
    {
        Value = value;
    }
}

class MyLinkedList
{
    Node head;
    int count;

    public void AddLast(int value)
    {
        Node newNode = new Node(value);
        count++;

        if (head == null)
        {
            head = newNode;
            return;
        }

        Node current = head;
        while (current.Next != null)
        {
            current = current.Next;
        }
        current.Next = newNode;
    }

    public int Sum()
    {
        int sum = 0;
        Node current = head;
        while (current != null)
        {
            sum += current.Value;
            current = current.Next;
        }
        return sum;
    }
}

class Program
{
    static void Main()
    {
        MyLinkedList list = new MyLinkedList();
        list.AddLast(10);
        list.AddLast(20);
        list.AddLast(30);
        list.AddLast(40);
        Console.WriteLine($"합: {list.Sum()}");
    }
}
```

`Print`의 따라가기 `while`에서 출력 대신 `sum += current.Value;`로 더합니다. 정답 코드에는 이 문제에 필요한 메서드만 남겼습니다.

</details>

### 2. 찾은 노드 뒤에 넣기

값 `target`인 노드 **바로 뒤**에 새 값을 넣는 `public bool InsertAfter(int target, int value)`를 추가하세요. `target`이 없으면 `false`를 돌려줍니다. `10 20 30 40`인 리스트에서 `InsertAfter(30, 35)`를 한 뒤 출력하고, 그다음 `InsertAfter(99, 1)`의 결과를 출력합니다. `Find`로 노드를 찾고, 새 노드의 `Next`를 먼저 정한 뒤 찾은 노드의 `Next`를 바꿉니다.

```text
10 20 30 35 40 (개수 5)
False
```

<details><summary>정답</summary>

```csharp
using System;

class Node
{
    public int Value;
    public Node Next;

    public Node(int value)
    {
        Value = value;
    }
}

class MyLinkedList
{
    Node head;
    int count;

    public void AddLast(int value)
    {
        Node newNode = new Node(value);
        count++;

        if (head == null)
        {
            head = newNode;
            return;
        }

        Node current = head;
        while (current.Next != null)
        {
            current = current.Next;
        }
        current.Next = newNode;
    }

    public Node Find(int value)
    {
        Node current = head;
        while (current != null)
        {
            if (current.Value == value)
            {
                return current;
            }
            current = current.Next;
        }
        return null;
    }

    public bool InsertAfter(int target, int value)
    {
        Node found = Find(target);
        if (found == null)
        {
            return false;
        }

        Node newNode = new Node(value);
        newNode.Next = found.Next;
        found.Next = newNode;
        count++;
        return true;
    }

    public void Print()
    {
        Node current = head;
        while (current != null)
        {
            Console.Write(current.Value + " ");
            current = current.Next;
        }
        Console.WriteLine($"(개수 {count})");
    }
}

class Program
{
    static void Main()
    {
        MyLinkedList list = new MyLinkedList();
        list.AddLast(10);
        list.AddLast(20);
        list.AddLast(30);
        list.AddLast(40);

        list.InsertAfter(30, 35);
        list.Print();
        Console.WriteLine(list.InsertAfter(99, 1));
    }
}
```

`found.Next = newNode;`를 먼저 하면 원래 `found` 뒤에 있던 40 노드를 가리키는 화살표가 사라져 40을 잃습니다. 그래서 `newNode.Next = found.Next;`가 먼저입니다.

</details>

### 3. 돌아가는 턴 순서

턴 순서를 `LinkedList<string>`으로 관리하세요. 처음 순서는 `전사`, `마법사`, `궁수`입니다. 매 턴 맨 앞 캐릭터가 행동하고 맨 뒤로 갑니다. 5턴을 출력하세요. `First.Value`로 읽고, `RemoveFirst()` 뒤 `AddLast()`를 합니다.

```text
1턴: 전사
2턴: 마법사
3턴: 궁수
4턴: 전사
5턴: 마법사
```

<details><summary>정답</summary>

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void Main()
    {
        LinkedList<string> order = new LinkedList<string>();
        order.AddLast("전사");
        order.AddLast("마법사");
        order.AddLast("궁수");

        for (int turn = 1; turn <= 5; turn++)
        {
            string who = order.First.Value;
            Console.WriteLine($"{turn}턴: {who}");
            order.RemoveFirst();
            order.AddLast(who);
        }
    }
}
```

맨 앞 값을 `who`에 먼저 담아 두어야 `RemoveFirst()`로 뺀 뒤에도 `AddLast(who)`로 다시 넣을 수 있습니다.

</details>

---

[<< 이전 문서](./09-queue-simulation.md) / [다음 문서 >>](./11-hash-table-map.md)

[상위 문서로 돌아가기](./README.md)
