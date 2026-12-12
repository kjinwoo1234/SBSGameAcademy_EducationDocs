# Chapter 25 트리와 그래프, DFS와 BFS

## 학습 목표
- 트리의 루트·부모·자식·잎을 구분하고, 이진 트리를 전위·중위·후위 순서로 순회할 수 있다.
- 던전의 방 연결을 그래프로 보고 인접 리스트로 저장할 수 있다.
- 재귀 DFS와 `Queue` BFS로 그래프를 탐색하고, 두 방식의 차이를 표로 설명할 수 있다.

## 본문

### 25-1 트리와 용어

Chapter 24의 연결 리스트는 노드마다 다음 노드를 **하나** 가리켰습니다. 게임에는 하나가 여러 갈래로 갈라지는 구조도 많습니다. 스킬 트리에서 "기본 공격"을 배우면 "강타"와 "연속 베기" 중 하나를 고를 수 있고, 강타 아래로 다시 두 스킬이 갈라집니다.

```text
              기본 공격
             /         \
         강타           연속 베기
        /     \               \
  내려찍기   방패 부수기     회오리 베기
```

이렇게 위에서 아래로 갈라지기만 하고, 갈라진 가지가 다시 만나지 않는 구조를 나무를 거꾸로 세운 모양이라 해서 **트리**라고 합니다. 트리의 칸 하나하나도 노드라고 부르고, 몇 가지 이름을 붙입니다. 맨 위에 하나 있는 노드가 **루트**입니다. 위의 "기본 공격"이 루트입니다. 어떤 노드 바로 아래에 이어진 노드를 그 노드의 **자식**, 바로 위 노드를 **부모**라고 합니다. "강타"의 부모는 "기본 공격"이고 자식은 "내려찍기"와 "방패 부수기"입니다. 자식이 하나도 없는 노드는 가지 끝의 잎사귀 같다고 해서 **잎**이라고 합니다. 루트를 뺀 모든 노드는 부모가 정확히 하나입니다.

트리를 코드로 만들 때는 노드마다 자식 목록을 `List`로 들고 있게 합니다. 트리 전체를 출력하는 일은 "나를 찍고, 자식마다 같은 일을 시킨다"이므로 Chapter 19의 재귀가 잘 맞습니다. 아래를 실행해 들여쓰기로 트리 모양이 찍히는지 확인해 보세요.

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
- 들여쓰기 깊이는 노드가 루트에서 몇 단계 아래인지와 같습니다. 이 단계 수를 노드의 **깊이**라고 합니다.

### 25-2 이진 트리와 전위 순회

자식이 **최대 두 개**인 트리를 **이진 트리**라고 합니다. 자식 둘을 목록 대신 `Left`, `Right` 두 필드로 두고, 자식이 없는 쪽은 Chapter 24처럼 `null`입니다. 이 소절과 다음 소절에서 쓸 트리는 아래와 같습니다.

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

### 25-3 중위 순회와 후위 순회

출력하는 줄의 위치만 옮기면 나머지 두 순회가 됩니다. **중위 순회**는 왼쪽을 전부 처리하고, **나를 가운데에서** 처리한 뒤, 오른쪽을 처리합니다. **후위 순회**는 왼쪽과 오른쪽을 모두 처리하고 **나를 마지막에** 처리합니다. 아래는 25-2 코드에 두 메서드를 더하고 `Main`에서 세 순회를 모두 부르는 전체 코드입니다. 실행해 세 순서를 비교해 보세요.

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
- 이 트리는 모든 노드에서 왼쪽 자식 쪽 값이 작고 오른쪽 자식 쪽 값이 큽니다. 이런 트리를 **이진 탐색 트리**라고 하고, 중위 순회하면 값이 작은 순서로 나옵니다. Chapter 22의 이진 탐색처럼 노드마다 한쪽을 버리며 값을 찾을 수 있습니다.
- 후위 순회는 자식을 모두 처리한 뒤 부모를 처리합니다. 폴더 크기를 구할 때처럼 자식 결과를 모아야 부모를 계산할 수 있는 일에 씁니다.

| 순회 | 처리 순서 | 이 트리의 결과 | 이럴 때 |
|---|---|---|---|
| 전위 | 나 → 왼쪽 → 오른쪽 | `8 3 1 6 10 14` | 트리를 위에서부터 복사하거나 출력할 때 |
| 중위 | 왼쪽 → 나 → 오른쪽 | `1 3 6 8 10 14` | 이진 탐색 트리를 정렬된 순서로 읽을 때 |
| 후위 | 왼쪽 → 오른쪽 → 나 | `1 6 3 14 10 8` | 자식 결과를 모아 부모를 계산하거나 지울 때 |

### 25-4 그래프와 인접 리스트

이번에는 던전 지도입니다. 방이 여섯 개 있고 몇몇 방 사이에 통로가 있습니다.

```text
 [0 입구] ───── [1 복도] ───── [3 연못]
     │                            │
 [2 창고] ───── [4 보물방] ──── [5 보스방]
```

입구에서 복도를 지나 연못으로 갈 수도 있고, 창고와 보물방을 지나 돌아갈 수도 있습니다. 길이 다시 만나므로 트리가 아닙니다. 이렇게 점들과 점 사이의 연결만으로 이루어진 구조를 **그래프**라고 합니다. 점 하나는 **정점**, 연결 하나는 **간선**이라고 부릅니다. 여기서는 방이 정점, 통로가 간선입니다. 트리는 루트가 있고 길이 다시 만나지 않는, 특별한 모양의 그래프입니다.

그래프를 저장하는 가장 흔한 방법은 정점마다 **이웃 정점 목록**을 두는 것입니다. 0번 방의 목록에는 `1, 2`, 1번 방의 목록에는 `0, 3`이 들어갑니다. 이것을 **인접 리스트**라고 합니다. 인접은 "바로 붙어 있다"는 뜻입니다. 통로는 양쪽으로 다닐 수 있으므로 간선 하나를 넣을 때 두 방의 목록에 서로를 넣습니다.

방 번호마다 `List<int>`가 하나씩 필요하므로 `List<int>`를 칸으로 갖는 배열 `List<int>[]`를 만듭니다. 아래를 실행해 방마다 이웃이 맞게 저장되었는지 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void AddEdge(List<int>[] graph, int a, int b)
    {
        graph[a].Add(b);
        graph[b].Add(a);
    }

    static void Main()
    {
        string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

        List<int>[] graph = new List<int>[names.Length];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }

        AddEdge(graph, 0, 1);
        AddEdge(graph, 0, 2);
        AddEdge(graph, 1, 3);
        AddEdge(graph, 2, 4);
        AddEdge(graph, 3, 5);
        AddEdge(graph, 4, 5);

        for (int i = 0; i < graph.Length; i++)
        {
            Console.Write($"{i} {names[i]}: ");
            foreach (int next in graph[i])
            {
                Console.Write(names[next] + " ");
            }
            Console.WriteLine();
        }
    }
}
```

**예상 출력**

```text
0 입구: 복도 창고 
1 복도: 입구 연못 
2 창고: 입구 보물방 
3 연못: 복도 보스방 
4 보물방: 창고 보스방 
5 보스방: 연못 보물방 
```

**코드 해석**
- `new List<int>[6]`은 리스트 6개를 담을 **칸**만 만듭니다. 칸은 처음에 `null`이므로 `for`로 칸마다 `new List<int>()`를 넣어야 `Add`할 수 있습니다.
- `AddEdge`는 `graph[a].Add(b)`와 `graph[b].Add(a)`를 함께 해서 양쪽으로 다닐 수 있는 통로를 만듭니다.
- 방 이름은 `names` 배열에 따로 두고, 그래프에는 방 번호만 저장합니다. 출력할 때 `names[next]`로 번호를 이름으로 바꿉니다.

### 25-5 재귀 DFS

입구에서 갈 수 있는 모든 방을 둘러보려고 합니다. 첫 번째 방법은 미로를 걷는 사람의 방법입니다. 갈 수 있는 통로가 보이면 일단 끝까지 들어가고, 막다른 곳이나 이미 가 본 방만 남으면 한 걸음 되돌아와 다른 통로로 갑니다. 이렇게 **깊이 먼저** 들어가는 탐색을 **깊이 우선 탐색**, 영어 앞 글자를 따서 **DFS**라고 합니다.

"방을 방문하고, 이웃 방 중 안 가 본 곳마다 같은 일을 한다"이므로 Chapter 19에서 배운 재귀로 씁니다. 같은 방을 두 번 가지 않도록 Chapter 13처럼 방문 표시를 남기는데, 방은 번호로 구분하므로 `bool[] visited`를 씁니다. 아래 `Main`은 25-4와 같은 그래프를 만든 뒤 `Dfs`를 부릅니다. 실행해 방문 순서를 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

    static void AddEdge(List<int>[] graph, int a, int b)
    {
        graph[a].Add(b);
        graph[b].Add(a);
    }

    static void Dfs(List<int>[] graph, bool[] visited, int room)
    {
        visited[room] = true;
        Console.Write(names[room] + " ");

        foreach (int next in graph[room])
        {
            if (!visited[next])
            {
                Dfs(graph, visited, next);
            }
        }
    }

    static void Main()
    {
        List<int>[] graph = new List<int>[names.Length];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }
        AddEdge(graph, 0, 1);
        AddEdge(graph, 0, 2);
        AddEdge(graph, 1, 3);
        AddEdge(graph, 2, 4);
        AddEdge(graph, 3, 5);
        AddEdge(graph, 4, 5);

        bool[] visited = new bool[names.Length];
        Dfs(graph, visited, 0);
        Console.WriteLine();
    }
}
```

**예상 출력**

```text
입구 복도 연못 보스방 보물방 창고 
```

**코드 해석**
- `names`는 여러 메서드가 함께 쓰므로 C# Chapter 11의 `static` 필드로 두었습니다.
- 입구의 첫 이웃 복도로 들어가고, 복도의 안 가 본 이웃 연못, 연못에서 보스방, 보스방에서 보물방, 보물방에서 창고까지 한 줄로 깊이 들어갔습니다.
- 창고의 이웃 입구와 보물방은 이미 방문했으므로 더 갈 곳이 없습니다. 그러면 재귀가 차례로 돌아오며 남은 이웃을 확인하고 끝납니다.
- 입구와 바로 붙은 창고가 **맨 마지막**에 방문되었습니다. DFS의 방문 순서는 가까운 순서가 아닙니다.

### 25-6 Queue BFS

두 번째 방법은 Chapter 13에서 격자에 썼던 **BFS**, 곧 **너비 우선 탐색**입니다. 시작 방에서 통로 하나로 갈 수 있는 방을 모두 보고, 그다음 통로 두 개로 갈 수 있는 방을 모두 보는 식으로 한 겹씩 넓혀 갑니다. Chapter 13과 똑같이 `Queue`에 방을 넣고 꺼내며, 거리 배열 `dist`로 방문 표시와 거리를 함께 기록합니다. 다른 점은 이웃을 "위·아래·왼쪽·오른쪽 4칸" 대신 **인접 리스트**에서 꺼낸다는 것뿐입니다.

아래를 실행해 방문 순서와 입구에서 각 방까지 지나는 통로 수를 확인해 보세요.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

    static void AddEdge(List<int>[] graph, int a, int b)
    {
        graph[a].Add(b);
        graph[b].Add(a);
    }

    static int[] Bfs(List<int>[] graph, int start)
    {
        int[] dist = new int[graph.Length];
        for (int i = 0; i < dist.Length; i++)
        {
            dist[i] = -1;
        }

        Queue<int> queue = new Queue<int>();
        dist[start] = 0;
        queue.Enqueue(start);

        while (queue.Count > 0)
        {
            int room = queue.Dequeue();
            Console.Write(names[room] + " ");

            foreach (int next in graph[room])
            {
                if (dist[next] == -1)
                {
                    dist[next] = dist[room] + 1;
                    queue.Enqueue(next);
                }
            }
        }
        Console.WriteLine();
        return dist;
    }

    static void Main()
    {
        List<int>[] graph = new List<int>[names.Length];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }
        AddEdge(graph, 0, 1);
        AddEdge(graph, 0, 2);
        AddEdge(graph, 1, 3);
        AddEdge(graph, 2, 4);
        AddEdge(graph, 3, 5);
        AddEdge(graph, 4, 5);

        int[] dist = Bfs(graph, 0);
        for (int i = 0; i < dist.Length; i++)
        {
            Console.WriteLine($"{names[i]}: 통로 {dist[i]}개");
        }
    }
}
```

**예상 출력**

```text
입구 복도 창고 연못 보물방 보스방 
입구: 통로 0개
복도: 통로 1개
창고: 통로 1개
연못: 통로 2개
보물방: 통로 2개
보스방: 통로 3개
```

**코드 해석**
- `dist`를 모두 `-1`로 채워 "아직 안 감"을 표시합니다. Chapter 13의 거리 배열과 같은 약속입니다.
- 방을 `Enqueue`하는 순간 `dist`를 정하므로, 같은 방이 큐에 두 번 들어가지 않습니다.
- 방문 순서가 입구, 통로 1개짜리 복도·창고, 2개짜리 연못·보물방, 3개짜리 보스방입니다. 25-5의 DFS와 달리 가까운 방부터 나옵니다.
- 큐는 먼저 넣은 방을 먼저 꺼내므로 거리 1인 방을 모두 꺼낸 뒤에야 거리 2인 방을 꺼냅니다. 그래서 처음 정한 `dist`가 언제나 가장 짧은 통로 수입니다.

### 25-7 DFS와 BFS 비교

두 탐색은 모두 "방문 표시를 남기며 이웃으로 퍼진다"는 같은 뼈대입니다. 다음에 갈 곳을 무엇에 담느냐만 다릅니다. 재귀 DFS는 다음에 갈 곳을 호출 스택에 쌓고, BFS는 `Queue`에 담습니다. 재귀 대신 Chapter 23의 `Stack`에 담아도 같은 DFS가 됩니다.

| 항목 | DFS | BFS |
|---|---|---|
| 다음 갈 곳을 담는 곳 | 재귀 호출 스택 또는 `Stack` | `Queue` |
| 퍼지는 모양 | 한 길로 끝까지 갔다가 되돌아옴 | 시작점에서 한 겹씩 넓게 |
| 이 장의 방문 순서 | 입구 복도 연못 보스방 보물방 창고 | 입구 복도 창고 연못 보물방 보스방 |
| 가장 짧은 거리 | 보장하지 않음 | 간선 수 기준으로 보장 |
| 코드 길이 | 재귀로 짧게 | 큐와 거리 배열이 필요 |
| 게임에서 | 연결 확인, 미로 만들기, 스킬 트리 순회 | 최단 경로, 거리 지도, 적 추적 |

Chapter 13의 격자 BFS도 사실 그래프 탐색이었습니다. 격자의 칸 하나가 정점이고, 이웃 4칸으로 이어진 것이 간선입니다. 격자는 이웃을 계산으로 구했고, 던전 방 그래프는 이웃을 인접 리스트에서 꺼냈을 뿐입니다. 어떤 문제든 "무엇이 정점이고 무엇이 간선인가"를 먼저 정하면 이 장의 DFS와 BFS를 그대로 쓸 수 있습니다.

> **Unity에서는** Hierarchy 창의 부모·자식 오브젝트가 트리입니다. 25-1의 `PrintTree`처럼 `transform.childCount`와 `transform.GetChild(i)`로 재귀를 돌면 깊이에 상관없이 모든 자식을 찾을 수 있습니다. 길 찾기 시스템인 **NavMesh**는 걸을 수 있는 바닥을 작은 다각형으로 나누고, 서로 붙은 다각형을 간선으로 잇는 그래프를 만듭니다. 그 위에서 Chapter 17의 A*로 길을 찾습니다.

재귀, 정렬, 탐색, 스택·큐·리스트·트리·그래프는 유니티 과정에서 C# 컬렉션과 엔진 기능 뒤에 숨어 계속 쓰입니다.

## 연습문제

### 1. 잎 노드만 출력하기

25-1의 스킬 트리에서 **잎 노드**, 곧 자식이 없는 스킬만 한 줄에 출력하세요. `static void PrintLeaves(SkillNode node)`를 재귀로 만들고, `node.Children.Count == 0`이면 이름을 출력합니다. 입력은 없습니다.

```text
내려찍기 방패 부수기 회오리 베기 
```

<details><summary>정답</summary>

잎이면 이름을 찍고 돌아오고, 잎이 아니면 자식마다 `PrintLeaves`를 부릅니다. `SkillNode` 클래스와 트리를 만드는 코드는 25-1과 같습니다.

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

25-2의 이진 트리에서 노드 개수와 **높이**를 구하세요. 높이는 루트에서 가장 깊은 잎까지 지나는 노드 수입니다. 빈 트리의 높이는 0입니다. `CountNodes(node)`는 `null`이면 0, 아니면 `1 + 왼쪽 개수 + 오른쪽 개수`를 돌려줍니다. `Height(node)`는 `null`이면 0, 아니면 `1 + 왼쪽과 오른쪽 높이 중 큰 값`을 돌려줍니다. 입력은 없습니다.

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

### 3. 보스방까지 가장 짧은 길

25-6의 BFS에 Chapter 13처럼 **부모 배열**을 더해, 입구에서 보스방까지 가장 짧은 길을 방 이름으로 출력하세요. `int[] parent`를 두고 `dist[next]`를 정할 때 `parent[next] = room;`을 함께 적습니다. 보스방에서 `parent`를 따라 입구까지 거슬러 올라간 뒤 순서를 뒤집어 출력합니다. 입력은 없습니다.

```text
입구 → 복도 → 연못 → 보스방
```

<details><summary>정답</summary>

`parent`는 처음에 모두 `-1`로 채웁니다. 입구는 부모가 없어 `-1`로 남으므로, 보스방 `5`에서 `parent`를 따라가다 `-1`을 만나면 멈춥니다. 모은 길은 보스방부터 거꾸로 쌓였으므로 `Reverse()`로 뒤집습니다. 보스방까지는 연못을 거치는 길과 보물방을 거치는 길이 모두 통로 3개이고, 큐에 먼저 들어간 복도 쪽 길이 나옵니다.

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static string[] names = { "입구", "복도", "창고", "연못", "보물방", "보스방" };

    static void AddEdge(List<int>[] graph, int a, int b)
    {
        graph[a].Add(b);
        graph[b].Add(a);
    }

    static void Bfs(List<int>[] graph, int start, int[] parent)
    {
        int[] dist = new int[graph.Length];
        for (int i = 0; i < dist.Length; i++)
        {
            dist[i] = -1;
            parent[i] = -1;
        }

        Queue<int> queue = new Queue<int>();
        dist[start] = 0;
        queue.Enqueue(start);

        while (queue.Count > 0)
        {
            int room = queue.Dequeue();
            foreach (int next in graph[room])
            {
                if (dist[next] == -1)
                {
                    dist[next] = dist[room] + 1;
                    parent[next] = room;
                    queue.Enqueue(next);
                }
            }
        }
    }

    static void Main()
    {
        List<int>[] graph = new List<int>[names.Length];
        for (int i = 0; i < graph.Length; i++)
        {
            graph[i] = new List<int>();
        }
        AddEdge(graph, 0, 1);
        AddEdge(graph, 0, 2);
        AddEdge(graph, 1, 3);
        AddEdge(graph, 2, 4);
        AddEdge(graph, 3, 5);
        AddEdge(graph, 4, 5);

        int[] parent = new int[names.Length];
        Bfs(graph, 0, parent);

        List<int> path = new List<int>();
        for (int r = 5; r != -1; r = parent[r])
        {
            path.Add(r);
        }
        path.Reverse();

        for (int i = 0; i < path.Count; i++)
        {
            if (i > 0) Console.Write(" → ");
            Console.Write(names[path[i]]);
        }
        Console.WriteLine();
    }
}
```

</details>

---

[<< 이전 문서](./24-linked-list.md) / [다음 문서 >>](./11-game-loop-delta-time.md)

[상위 문서로 돌아가기](./README.md)
