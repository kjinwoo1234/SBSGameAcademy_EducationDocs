# Chapter 18 트리

## 학습 목표
- 트리의 루트·부모·자식·잎을 구분하고, 이진 트리를 전위·중위·후위 순서로 순회할 수 있다.
- 왼쪽 값이 작고 오른쪽 값이 큰 이진 탐색 트리에서 한쪽으로만 내려가며 값을 찾을 수 있다.
- 완전 이진 트리에 층마다 번호를 붙여 배열에 담고, 번호 계산으로 부모와 자식을 찾을 수 있다.

## 본문

### 18-1 트리와 용어

Chapter 15의 연결 리스트는 노드마다 다음 노드를 **하나** 가리켰습니다. 게임에는 하나가 여러 갈래로 갈라지는 구조도 많습니다. 스킬 트리에서 "기본 공격"을 배우면 "강타"와 "연속 베기" 중 하나를 고를 수 있고, 강타 아래로 다시 두 스킬이 갈라집니다.

```text
              기본 공격
             /         \
         강타           연속 베기
        /     \               \
  내려찍기   방패 부수기     회오리 베기
```

이렇게 위에서 아래로 갈라지기만 하고, 갈라진 가지가 다시 만나지 않는 구조를 나무를 거꾸로 세운 모양이라 해서 **트리**라고 합니다. 트리의 칸 하나하나도 노드라고 부르고, 몇 가지 이름을 붙입니다. 맨 위에 하나 있는 노드가 **루트**입니다. 위의 "기본 공격"이 루트입니다. 어떤 노드 바로 아래에 이어진 노드를 그 노드의 **자식**, 바로 위 노드를 **부모**라고 합니다. "강타"의 부모는 "기본 공격"이고 자식은 "내려찍기"와 "방패 부수기"입니다. 자식이 하나도 없는 노드는 가지 끝의 잎사귀 같다고 해서 **잎**이라고 합니다. 루트를 뺀 모든 노드는 부모가 정확히 하나입니다.

트리를 코드로 만들 때는 노드마다 자식 목록을 `List`로 들고 있게 합니다. 노드는 C# Chapter 09의 클래스로 만들고, 자식 목록에는 C# Chapter 18의 18-11과 18-13에서 배운 `List<T>`에 객체를 담는 방법을 씁니다. 트리 전체를 출력하는 일은 "나를 찍고, 자식마다 같은 일을 시킨다"이므로 Chapter 05의 재귀가 잘 맞습니다. 아래를 실행해 들여쓰기로 트리 모양이 찍히는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class SkillNode
{
    public string Name;
    public List<SkillNode> Children = new List<SkillNode>();

    public SkillNode(string name)
    {
        Name = name;
    }
}

class Program
{
    static void PrintTree(SkillNode node, string indent)
    {
        Console.WriteLine(indent + node.Name);
        foreach (SkillNode child in node.Children)
        {
            PrintTree(child, indent + "  ");
        }
    }

    static void Main()
    {
        SkillNode root = new SkillNode("기본 공격");
        SkillNode smash = new SkillNode("강타");
        SkillNode combo = new SkillNode("연속 베기");

        root.Children.Add(smash);
        root.Children.Add(combo);
        smash.Children.Add(new SkillNode("내려찍기"));
        smash.Children.Add(new SkillNode("방패 부수기"));
        combo.Children.Add(new SkillNode("회오리 베기"));

        PrintTree(root, "");
    }
}
```

**예상 출력**

```text
기본 공격
  강타
    내려찍기
    방패 부수기
  연속 베기
    회오리 베기
```

**코드 해석**
- `Children` 필드는 선언하면서 `new List<SkillNode>()`로 빈 목록을 만들어 둡니다. 그래서 노드를 만들자마자 `Add`할 수 있습니다.
- `PrintTree`의 종료 조건은 따로 없습니다. 잎 노드는 `Children`이 비어 있어 `foreach`가 한 번도 돌지 않고 끝납니다.
- 들여쓰기 깊이는 노드가 루트에서 몇 단계 아래인지와 같습니다. 이 단계 수를 노드의 **깊이**라고 합니다. 루트의 깊이는 0이고 "강타"는 1, "내려찍기"는 2입니다.

> **Unity에서는** Hierarchy 창의 부모·자식 오브젝트가 트리입니다. `PrintTree`처럼 `transform.childCount`와 `transform.GetChild(i)`로 재귀를 돌면 깊이에 상관없이 모든 자식을 찾을 수 있습니다.

### 18-2 이진 트리와 전위 순회

자식이 **최대 두 개**인 트리를 **이진 트리**라고 합니다. 자식 둘을 목록 대신 `Left`, `Right` 두 필드로 두고, 자식이 없는 쪽은 Chapter 15의 `Next`처럼 `null`입니다. 이 소절과 다음 소절에서 쓸 트리는 아래와 같습니다.

```text
        8
      /   \
     3     10
    / \      \
   1   6      14
```

트리의 모든 노드를 빠짐없이 한 번씩 방문하는 것을 **순회**라고 합니다. 이진 트리 순회는 "나, 왼쪽 자식 트리, 오른쪽 자식 트리"를 어떤 순서로 처리하느냐로 이름이 갈립니다. **전위 순회**는 **나를 먼저** 처리하고, 왼쪽을 전부, 그다음 오른쪽을 전부 처리합니다. 노드가 `null`이면 처리할 것이 없으므로 바로 돌아오는 것이 종료 조건입니다.

아래를 실행해 전위 순회 순서를 확인해 보세요.

```csharp
using System;

class TreeNode
{
    public int Value;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int value)
    {
        Value = value;
    }
}

class Program
{
    static void Preorder(TreeNode node)
    {
        if (node == null)
        {
            return;
        }
        Console.Write(node.Value + " ");
        Preorder(node.Left);
        Preorder(node.Right);
    }

    static void Main()
    {
        TreeNode root = new TreeNode(8);
        root.Left = new TreeNode(3);
        root.Right = new TreeNode(10);
        root.Left.Left = new TreeNode(1);
        root.Left.Right = new TreeNode(6);
        root.Right.Right = new TreeNode(14);

        Preorder(root);
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
8 3 1 6 10 14 
```

**코드 해석**
- `root.Left.Left = new TreeNode(1);`은 "루트의 왼쪽 자식의 왼쪽 자식"에 1을 답니다. 점을 따라 화살표를 차례로 타고 내려갑니다.
- `Preorder`는 출력을 **재귀 호출보다 먼저** 합니다. 그래서 8을 찍고, 왼쪽 트리 `3 1 6`을 다 찍은 뒤, 오른쪽 트리 `10 14`를 찍습니다.
- 10의 왼쪽 자식은 `null`이라 `Preorder(null)`은 첫 `if`에서 바로 돌아옵니다.

Visual Studio에서는 `public TreeNode Left;` 줄에 초록 물결선 경고가 보일 수 있습니다. Chapter 15의 `public Node Next;`에 붙던 것과 같은 안내이고 실행에는 문제가 없습니다.

### 18-3 중위 순회와 후위 순회

출력하는 줄의 위치만 옮기면 나머지 두 순회가 됩니다. **중위 순회**는 왼쪽을 전부 처리하고, **나를 가운데에서** 처리한 뒤, 오른쪽을 처리합니다. **후위 순회**는 왼쪽과 오른쪽을 모두 처리하고 **나를 마지막에** 처리합니다. 아래는 18-2 코드에 두 메서드를 더하고 `Main`에서 세 순회를 모두 부르는 전체 코드입니다. 실행해 세 순서를 비교해 보세요.

```csharp
using System;

class TreeNode
{
    public int Value;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int value)
    {
        Value = value;
    }
}

class Program
{
    static void Preorder(TreeNode node)
    {
        if (node == null) return;
        Console.Write(node.Value + " ");
        Preorder(node.Left);
        Preorder(node.Right);
    }

    static void Inorder(TreeNode node)
    {
        if (node == null) return;
        Inorder(node.Left);
        Console.Write(node.Value + " ");
        Inorder(node.Right);
    }

    static void Postorder(TreeNode node)
    {
        if (node == null) return;
        Postorder(node.Left);
        Postorder(node.Right);
        Console.Write(node.Value + " ");
    }

    static void Main()
    {
        TreeNode root = new TreeNode(8);
        root.Left = new TreeNode(3);
        root.Right = new TreeNode(10);
        root.Left.Left = new TreeNode(1);
        root.Left.Right = new TreeNode(6);
        root.Right.Right = new TreeNode(14);

        Console.Write("전위: ");
        Preorder(root);
        Console.WriteLine();

        Console.Write("중위: ");
        Inorder(root);
        Console.WriteLine();

        Console.Write("후위: ");
        Postorder(root);
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
전위: 8 3 1 6 10 14 
중위: 1 3 6 8 10 14 
후위: 1 6 3 14 10 8 
```

**코드 해석**
- 세 메서드는 `Console.Write` 줄의 위치만 다릅니다. 재귀 호출 앞이면 전위, 두 호출 사이면 중위, 두 호출 뒤면 후위입니다.
- 이 트리는 모든 노드에서 왼쪽 자식 쪽 값이 작고 오른쪽 자식 쪽 값이 큽니다. 이런 트리를 **이진 탐색 트리**라고 하고, 중위 순회하면 값이 작은 순서로 나옵니다. 값을 찾을 때도 편합니다. 찾는 값이 지금 노드의 값보다 작으면 왼쪽 자식 쪽에만, 크면 오른쪽 자식 쪽에만 있을 수 있으므로 노드마다 한쪽으로만 내려가고 반대쪽은 보지 않아도 됩니다. 6을 찾는다면 8에서 왼쪽으로, 3에서 오른쪽으로 내려가 세 번째 노드에서 찾습니다.
- 후위 순회는 자식을 모두 처리한 뒤 부모를 처리합니다. 폴더 크기를 구할 때처럼 자식 결과를 모아야 부모를 계산할 수 있는 일에 씁니다.

| 순회 | 처리 순서 | 이 트리의 결과 | 이럴 때 |
|---|---|---|---|
| 전위 | 나 → 왼쪽 → 오른쪽 | `8 3 1 6 10 14` | 트리를 위에서부터 복사하거나 출력할 때 |
| 중위 | 왼쪽 → 나 → 오른쪽 | `1 3 6 8 10 14` | 이진 탐색 트리를 정렬된 순서로 읽을 때 |
| 후위 | 왼쪽 → 오른쪽 → 나 | `1 6 3 14 10 8` | 자식 결과를 모아 부모를 계산하거나 지울 때 |

### 18-4 층마다 번호를 붙여 배열에 담기

`TreeNode`는 노드마다 `Left`, `Right` 화살표 두 개를 들고 있습니다. 트리의 모양이 정해져 있으면 화살표 없이 **배열 하나**에 트리를 담을 수 있습니다. 먼저 노드에 번호를 붙입니다. 루트가 0번이고, 위층부터 아래층으로, 같은 층에서는 왼쪽부터 오른쪽으로 번호를 하나씩 올립니다.

```text
            0번
          /     \
       1번       2번
      /   \     /   \
    3번   4번  5번   6번
```

부모와 자식의 번호를 표로 적어 보면 규칙이 보입니다.

| 부모 번호 | 왼쪽 자식 번호 | 오른쪽 자식 번호 |
|---|---|---|
| 0 | 1 | 2 |
| 1 | 3 | 4 |
| 2 | 5 | 6 |

번호가 `i`인 노드의 왼쪽 자식은 `2 * i + 1`번, 오른쪽 자식은 `2 * i + 2`번입니다. 이유는 번호를 붙인 순서에 있습니다. `i`번 노드보다 먼저 번호를 받은 노드는 0번부터 `i - 1`번까지 `i`개입니다. 자식 번호도 부모 순서대로 붙으므로, 이 `i`개의 노드가 자식 자리를 둘씩, 모두 `2 * i`개 먼저 가져갑니다. 여기에 자식 자리가 아닌 루트 하나를 더하면 `i`번의 왼쪽 자식 앞에는 노드가 `2 * i + 1`개 있습니다. 번호는 0부터 세므로 왼쪽 자식의 번호가 `2 * i + 1`이고, 오른쪽 자식은 바로 그다음 번호입니다.

거꾸로 자식 번호에서 부모 번호를 구할 때는 `(i - 1) / 2`를 계산합니다. `int`끼리의 나눗셈은 소수점 아래를 버리므로 3번과 4번이 모두 1번을 부모로 얻습니다.

| 자식 번호 `i` | `i - 1` | `(i - 1) / 2` |
|---|---|---|
| 3 | 2 | 1 |
| 4 | 3 | 1 |
| 5 | 4 | 2 |
| 6 | 5 | 2 |

번호를 배열의 인덱스로 쓰면 트리가 배열에 들어갑니다. 노드가 여섯 개인 아래 트리는 길이 6인 배열 `{ 50, 30, 40, 10, 20, 35 }`가 됩니다.

```text
            50                 번호   0   1   2   3   4   5
          /    \               값    50  30  40  10  20  35
        30      40
       /  \    /
     10    20 35
```

아래를 실행해 번호 계산만으로 부모와 자식을 찾을 수 있는지 확인해 보세요.

```csharp
using System;

class Program
{
    static void Main()
    {
        int[] tree = { 50, 30, 40, 10, 20, 35 };
        int count = 6;

        for (int i = 0; i < count; i++)
        {
            Console.Write($"{i}번 값 {tree[i]}: ");

            if (i == 0)
            {
                Console.Write("부모 없음");
            }
            else
            {
                int parent = (i - 1) / 2;
                Console.Write($"부모 {tree[parent]}");
            }

            int left = 2 * i + 1;
            int right = 2 * i + 2;
            if (left < count)
            {
                Console.Write($", 왼쪽 자식 {tree[left]}");
            }
            if (right < count)
            {
                Console.Write($", 오른쪽 자식 {tree[right]}");
            }
            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
0번 값 50: 부모 없음, 왼쪽 자식 30, 오른쪽 자식 40
1번 값 30: 부모 50, 왼쪽 자식 10, 오른쪽 자식 20
2번 값 40: 부모 50, 왼쪽 자식 35
3번 값 10: 부모 30
4번 값 20: 부모 30
5번 값 35: 부모 40
```

**코드 해석**
- `count`는 트리에 들어 있는 노드 수입니다. 자식 번호가 `count` 이상이면 그 자리에는 노드가 없습니다. `TreeNode`에서 `null`이 하던 일을 이 비교가 대신합니다.
- 2번 노드 40은 `left`가 5라서 왼쪽 자식이 있고, `right`가 6이라서 오른쪽 자식이 없습니다.
- 0번은 루트라서 부모가 없습니다. `(0 - 1) / 2`를 계산하지 않도록 `i == 0`을 먼저 가려냅니다.

18-2의 순회도 번호만으로 할 수 있습니다. 노드 대신 번호를 넘기고, 종료 조건을 `node == null`에서 `i >= count`로 바꿉니다.

```csharp
using System;

class Program
{
    static void Preorder(int[] tree, int count, int i)
    {
        if (i >= count)
        {
            return;
        }
        Console.Write(tree[i] + " ");
        Preorder(tree, count, 2 * i + 1);
        Preorder(tree, count, 2 * i + 2);
    }

    static void Main()
    {
        int[] tree = { 50, 30, 40, 10, 20, 35 };
        int count = 6;

        Console.Write("배열 순서: ");
        for (int i = 0; i < count; i++)
        {
            Console.Write(tree[i] + " ");
        }
        Console.WriteLine();

        Console.Write("전위: ");
        Preorder(tree, count, 0);
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
배열 순서: 50 30 40 10 20 35 
전위: 50 30 10 20 40 35 
```

**코드 해석**
- 배열을 앞에서부터 읽으면 위층부터 한 층씩, 층 안에서는 왼쪽부터 읽는 순서가 됩니다.
- `Preorder(tree, count, 2 * i + 1)`은 18-2의 `Preorder(node.Left)`와 같은 일을 합니다. 화살표를 따라가는 대신 번호를 계산합니다.

이 방법은 트리에 빈자리가 없을 때만 좋습니다. 마지막 층을 뺀 모든 층이 가득 차 있고, 마지막 층은 왼쪽부터 빈틈없이 채워진 이진 트리를 **완전 이진 트리**라고 합니다. 완전 이진 트리는 노드가 `count`개이면 0번부터 `count - 1`번까지 번호가 빠짐없이 쓰이므로 배열에 빈칸이 생기지 않습니다.

완전 이진 트리가 아니면 번호가 건너뜁니다. 18-2의 트리는 10의 왼쪽 자식이 없어 5번 자리가 비고, 14가 6번에 들어갑니다.

```text
        8                  번호   0   1   2   3   4   5   6
      /   \                값     8   3  10   1   6  빈칸  14
     3     10
    / \      \
   1   6      14
```

빈칸은 "여기에는 노드가 없다"는 표시를 따로 해 두어야 하고, 트리가 한쪽으로 치우칠수록 늘어납니다. 오른쪽 자식만 달고 내려가는 노드 4개짜리 트리는 번호가 0, 2, 6, 14여서 배열 15칸 가운데 4칸만 씁니다.

| 항목 | `TreeNode`를 화살표로 잇기 | 배열에 번호로 담기 |
|---|---|---|
| 자식 찾기 | `node.Left`, `node.Right` | `2 * i + 1`, `2 * i + 2` |
| 부모 찾기 | 필드를 따로 두지 않으면 못 찾음 | `(i - 1) / 2` |
| 노드가 없다는 표시 | `null` | 번호가 `count` 이상 |
| 맞는 트리 | 모양이 자유로운 트리 | 완전 이진 트리 |

Chapter 19의 힙은 노드를 넣고 뺄 때마다 완전 이진 트리 모양을 지키므로 이 배열을 그대로 씁니다.

## 연습문제

### 1. 잎 노드만 출력하기

18-1의 스킬 트리에서 **잎 노드**, 곧 자식이 없는 스킬만 한 줄에 출력하세요. `static void PrintLeaves(SkillNode node)`를 재귀로 만들고, `node.Children.Count == 0`이면 이름을 출력합니다. 입력은 없습니다.

```text
내려찍기 방패 부수기 회오리 베기 
```

<details><summary>정답</summary>

잎이면 이름을 찍고 돌아오고, 잎이 아니면 자식마다 `PrintLeaves`를 부릅니다. `SkillNode` 클래스와 트리를 만드는 코드는 18-1과 같습니다.

```csharp
using System;
using System.Collections.Generic;

class SkillNode
{
    public string Name;
    public List<SkillNode> Children = new List<SkillNode>();

    public SkillNode(string name)
    {
        Name = name;
    }
}

class Program
{
    static void PrintLeaves(SkillNode node)
    {
        if (node.Children.Count == 0)
        {
            Console.Write(node.Name + " ");
            return;
        }
        foreach (SkillNode child in node.Children)
        {
            PrintLeaves(child);
        }
    }

    static void Main()
    {
        SkillNode root = new SkillNode("기본 공격");
        SkillNode smash = new SkillNode("강타");
        SkillNode combo = new SkillNode("연속 베기");

        root.Children.Add(smash);
        root.Children.Add(combo);
        smash.Children.Add(new SkillNode("내려찍기"));
        smash.Children.Add(new SkillNode("방패 부수기"));
        combo.Children.Add(new SkillNode("회오리 베기"));

        PrintLeaves(root);
        Console.WriteLine();
    }
}
```

</details>

### 2. 노드 개수와 높이

18-2의 이진 트리에서 노드 개수와 **높이**를 구하세요. 높이는 루트에서 가장 깊은 잎까지 지나는 노드 수입니다. 빈 트리의 높이는 0입니다. `CountNodes(node)`는 `null`이면 0, 아니면 `1 + 왼쪽 개수 + 오른쪽 개수`를 돌려줍니다. `Height(node)`는 `null`이면 0, 아니면 `1 + 왼쪽과 오른쪽 높이 중 큰 값`을 돌려줍니다. 입력은 없습니다.

```text
노드 개수: 6
높이: 3
```

<details><summary>정답</summary>

두 메서드 모두 `null`일 때 0을 돌려주는 것이 종료 조건입니다. 8에서 3을 거쳐 1이나 6까지 지나는 노드가 3개이므로 높이는 3입니다.

```csharp
using System;

class TreeNode
{
    public int Value;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int value)
    {
        Value = value;
    }
}

class Program
{
    static int CountNodes(TreeNode node)
    {
        if (node == null) return 0;
        return 1 + CountNodes(node.Left) + CountNodes(node.Right);
    }

    static int Height(TreeNode node)
    {
        if (node == null) return 0;
        int left = Height(node.Left);
        int right = Height(node.Right);
        if (left > right) return 1 + left;
        return 1 + right;
    }

    static void Main()
    {
        TreeNode root = new TreeNode(8);
        root.Left = new TreeNode(3);
        root.Right = new TreeNode(10);
        root.Left.Left = new TreeNode(1);
        root.Left.Right = new TreeNode(6);
        root.Right.Right = new TreeNode(14);

        Console.WriteLine($"노드 개수: {CountNodes(root)}");
        Console.WriteLine($"높이: {Height(root)}");
    }
}
```

</details>

### 3. 이진 탐색 트리에서 값 찾기

18-2의 트리는 이진 탐색 트리입니다. 이 트리에 값이 들어 있는지 알려 주는 `static bool Contains(TreeNode root, int target)`을 반복문으로 만드세요. 루트에서 출발해, 찾는 값이 지금 노드의 값보다 작으면 왼쪽 자식으로, 크면 오른쪽 자식으로 내려갑니다. 값이 같으면 `true`를, `null`을 만나면 `false`를 돌려줍니다. 지나간 노드의 값을 차례로 출력하고, 6, 7, 14를 찾은 결과를 아래처럼 출력하세요. 입력은 없습니다.

```text
6 찾기: 8 3 6 있음
7 찾기: 8 3 6 없음
14 찾기: 8 10 14 있음
```

<details><summary>정답</summary>

`current`가 지금 보고 있는 노드입니다. 한 번 내려갈 때마다 반대쪽 자식 트리는 통째로 건너뜁니다. 7을 찾을 때는 6의 오른쪽 자식이 `null`이라 반복이 끝나고 `false`가 나옵니다. 노드가 6개인데 세 번의 비교 안에 답이 나옵니다.

```csharp
using System;

class TreeNode
{
    public int Value;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int value)
    {
        Value = value;
    }
}

class Program
{
    static bool Contains(TreeNode root, int target)
    {
        TreeNode current = root;
        while (current != null)
        {
            Console.Write(current.Value + " ");
            if (target == current.Value)
            {
                return true;
            }
            if (target < current.Value)
            {
                current = current.Left;
            }
            else
            {
                current = current.Right;
            }
        }
        return false;
    }

    static void Search(TreeNode root, int target)
    {
        Console.Write($"{target} 찾기: ");
        if (Contains(root, target))
        {
            Console.WriteLine("있음");
        }
        else
        {
            Console.WriteLine("없음");
        }
    }

    static void Main()
    {
        TreeNode root = new TreeNode(8);
        root.Left = new TreeNode(3);
        root.Right = new TreeNode(10);
        root.Left.Left = new TreeNode(1);
        root.Left.Right = new TreeNode(6);
        root.Right.Right = new TreeNode(14);

        Search(root, 6);
        Search(root, 7);
        Search(root, 14);
    }
}
```

</details>

### 4. 배열 트리에서 루트까지 올라가기

18-4의 배열 `{ 50, 30, 40, 10, 20, 35 }`에서 번호 하나를 받아, 그 노드에서 루트까지 올라가며 만나는 값을 차례로 출력하고 그 노드의 깊이를 괄호 안에 출력하는 `static void PrintPathToRoot(int[] tree, int i)`를 만드세요. 부모 번호는 `(i - 1) / 2`입니다. 5번, 4번, 0번으로 불러 아래처럼 출력하세요. 입력은 없습니다.

```text
35 40 50 (깊이 2)
20 30 50 (깊이 2)
50 (깊이 0)
```

<details><summary>정답</summary>

`i`가 0이 될 때까지 값을 찍고 부모 번호로 옮깁니다. 옮긴 횟수가 루트에서 몇 단계 아래인지와 같으므로 그대로 깊이가 됩니다. 0번은 반복을 한 번도 돌지 않아 깊이가 0입니다.

```csharp
using System;

class Program
{
    static void PrintPathToRoot(int[] tree, int i)
    {
        int depth = 0;
        while (i > 0)
        {
            Console.Write(tree[i] + " ");
            i = (i - 1) / 2;
            depth++;
        }
        Console.WriteLine($"{tree[0]} (깊이 {depth})");
    }

    static void Main()
    {
        int[] tree = { 50, 30, 40, 10, 20, 35 };

        PrintPathToRoot(tree, 5);
        PrintPathToRoot(tree, 4);
        PrintPathToRoot(tree, 0);
    }
}
```

</details>

---

[<< 이전 문서](./17-hash-set.md) / [다음 문서 >>](./19-heap-priority-queue.md)

[상위 문서로 돌아가기](./README.md)
