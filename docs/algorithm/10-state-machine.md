# Chapter 10 enum과 switch로 만드는 상태 머신

## 학습 목표
- 몬스터의 행동을 상태·전이·조건으로 나누고 상태 전이표로 적을 수 있다.
- `enum`과 `switch`로 전이표를 코드로 옮기고, 상태마다 매 턴 하는 일을 나눠 쓸 수 있다.
- 상태가 바뀌는 순간에만 한 번 하는 일을 구분하고, 턴 진행 시뮬레이션으로 상태 변화를 확인할 수 있다.

## 본문

### 10-1 상태 하나로 행동 정하기

C# Chapter 29에서 `enum`으로 "정해진 몇 가지 중 하나"인 값을 만들고, `switch`로 값마다 다른 일을 시켰습니다. 이 두 도구만으로 몬스터 인공지능을 만들 수 있습니다.

먼저 `enum` 없이 만들면 어떻게 되는지 봅시다. 몬스터가 쫓아가는지, 공격하는지를 `bool` 변수로 따로 두었다고 합시다.

```csharp
bool isPatrolling = true;
bool isChasing = false;
bool isAttacking = false;
```

플레이어를 발견하면 `isChasing = true;`로 바꾸고, 가까워지면 `isAttacking = true;`로 바꿉니다. 그런데 `isChasing = false;`를 깜빡 빠뜨리면 두 변수가 동시에 `true`가 되어, 몬스터가 한 턴에 쫓아가면서 공격도 합니다. 변수가 셋이면 참·거짓 조합이 여덟 가지이고, 그중 말이 되는 것은 몇 개뿐입니다.

해결 아이디어는 "몬스터는 한순간에 **딱 하나의 상태**에만 있다"는 규칙을 변수 하나로 지키는 것입니다. `enum` 변수 하나에 지금 상태를 담으면, 두 상태가 동시에 켜질 수가 없습니다. 이렇게 정해진 상태 몇 개 중 하나에 있다가, 조건에 따라 다른 상태로 옮겨 가는 구조를 **상태 머신**이라고 합니다. 머신은 기계라는 뜻이고, "상태를 바꿔 가며 움직이는 장치"라고 생각하면 됩니다.

아래를 실행해 상태 변수 하나와 `switch`로 행동이 정해지는지 확인해 보세요.

```csharp
using System;

enum MonsterState
{
    Idle,
    Patrol,
    Chase,
    Attack
}

class Program
{
    static void Main()
    {
        MonsterState state = MonsterState.Idle;
        Console.WriteLine($"지금 상태: {state}");

        state = MonsterState.Chase;
        Console.WriteLine($"지금 상태: {state}");

        switch (state)
        {
            case MonsterState.Idle:
                Console.WriteLine("가만히 서 있다");
                break;
            case MonsterState.Patrol:
                Console.WriteLine("좌우로 걷는다");
                break;
            case MonsterState.Chase:
                Console.WriteLine("플레이어를 쫓는다");
                break;
            case MonsterState.Attack:
                Console.WriteLine("공격한다");
                break;
        }
    }
}
```

**예상 출력**

```text
지금 상태: Idle
지금 상태: Chase
플레이어를 쫓는다
```

**코드 해석**
- `MonsterState`는 대기 `Idle`, 순찰 `Patrol`, 추적 `Chase`, 공격 `Attack` 네 상태입니다.
- `state`에 `Chase`를 넣는 순간 `Idle`은 저절로 사라집니다. `bool` 셋을 따로 끄고 켤 때 생기던 실수가 구조적으로 막힙니다.
- `switch`는 지금 상태에 맞는 `case` 하나만 실행합니다.

### 10-2 상태·전이·조건과 전이표

상태 머신은 세 가지 말로 설명합니다. **상태**는 지금 무엇을 하고 있는가입니다. **전이**는 한 상태에서 다른 상태로 옮겨 가는 것입니다. **조건**은 언제 옮겨 가는가입니다. 예를 들어 "순찰 중에 플레이어가 4칸 안으로 들어오면 추적으로 바꾼다"에서 순찰과 추적이 상태, 순찰에서 추적으로 가는 것이 전이, "4칸 안"이 조건입니다.

코드를 쓰기 전에 이것을 표로 먼저 적습니다. 이 표를 **상태 전이표**라고 합니다. 여기서 몬스터는 한 줄로 된 복도 위에 있고, 몬스터와 플레이어의 칸 번호 차이를 거리로 씁니다.

| 현재 상태 | 조건 | 다음 상태 |
|---|---|---|
| Idle | 거리 4 이하 | Chase |
| Idle | 이 상태로 2턴이 지남 | Patrol |
| Patrol | 거리 4 이하 | Chase |
| Chase | 거리 1 이하 | Attack |
| Chase | 거리 6 초과 | Patrol |
| Attack | 거리 1 초과 | Chase |

표에 없는 경우는 **지금 상태를 그대로 유지**합니다. 같은 내용을 그림으로 그리면 아래와 같습니다. 화살표 하나가 표의 한 줄이고, 그림에서 `d`는 거리, `2 turns`는 2턴이 지났다는 뜻입니다.

```text
    +--------------- d<=4 ----------------+
    |                                     v
  [Idle] --2 turns--> [Patrol] <--d>6-- [Chase] --d<=1--> [Attack]
                         |                ^ ^                |
                         +---- d<=4 ------+ +----- d>1 ------+
```

전이표를 먼저 적으면 좋은 점이 두 가지 있습니다. 하나는 빠진 경우가 눈에 보인다는 것입니다. 예를 들어 "Attack 중에 플레이어가 아주 멀리 순간이동하면?"이라는 질문에 표를 보고 "Chase로 갔다가 다음 턴에 Patrol로 간다"고 답할 수 있습니다. 다른 하나는 기획자와 프로그래머가 같은 표를 보고 이야기할 수 있다는 것입니다.

조건에 나오는 숫자 4, 6, 1, 2는 코드에서 `const` 상수로 이름을 붙여 둡니다. 감지 거리 `DetectRange`, 놓치는 거리 `LoseRange`, 공격 거리 `AttackRange`, 대기 턴 `IdleTurns`입니다. 추적을 시작하는 거리 4보다 놓치는 거리 6을 크게 둔 것은, 경계선에서 플레이어가 한 칸씩 오갈 때 몬스터가 추적과 순찰을 매 턴 번갈아 바꾸며 떨지 않게 하려는 것입니다.

### 10-3 전이표를 코드로 옮기기

전이표는 거의 그대로 코드가 됩니다. 바깥 `switch`가 표의 "현재 상태" 열이고, 그 안의 `if`가 "조건" 열이며, `return`하는 값이 "다음 상태" 열입니다. 이 일을 하는 메서드를 `NextState`라고 이름 짓습니다. 지금 상태와 거리, 그 상태로 지낸 턴 수를 받아 다음 상태를 돌려줍니다.

아래를 실행해 전이표의 줄마다 한 번씩 넣어 본 결과가 표와 같은지 확인해 보세요.

```csharp
using System;

enum MonsterState
{
    Idle,
    Patrol,
    Chase,
    Attack
}

class Program
{
    const int DetectRange = 4;
    const int LoseRange = 6;
    const int AttackRange = 1;
    const int IdleTurns = 2;

    static MonsterState NextState(MonsterState state, int distance, int stateTurns)
    {
        switch (state)
        {
            case MonsterState.Idle:
                if (distance <= DetectRange) { return MonsterState.Chase; }
                if (stateTurns >= IdleTurns) { return MonsterState.Patrol; }
                return MonsterState.Idle;

            case MonsterState.Patrol:
                if (distance <= DetectRange) { return MonsterState.Chase; }
                return MonsterState.Patrol;

            case MonsterState.Chase:
                if (distance <= AttackRange) { return MonsterState.Attack; }
                if (distance > LoseRange) { return MonsterState.Patrol; }
                return MonsterState.Chase;

            case MonsterState.Attack:
                if (distance > AttackRange) { return MonsterState.Chase; }
                return MonsterState.Attack;

            default:
                return state;
        }
    }

    static void Main()
    {
        Console.WriteLine(NextState(MonsterState.Idle, 8, 0));
        Console.WriteLine(NextState(MonsterState.Idle, 8, 2));
        Console.WriteLine(NextState(MonsterState.Patrol, 3, 0));
        Console.WriteLine(NextState(MonsterState.Chase, 1, 0));
        Console.WriteLine(NextState(MonsterState.Chase, 7, 0));
        Console.WriteLine(NextState(MonsterState.Attack, 2, 0));
    }
}
```

**예상 출력**

```text
Idle
Patrol
Chase
Attack
Patrol
Chase
```

**코드 해석**
- 첫 줄은 대기 중이고 거리가 `8`로 멀며 아직 `0`턴이라 그대로 `Idle`입니다. 둘째 줄은 `2`턴이 지나 `Patrol`이 됩니다.
- 한 `case` 안에 `if`가 둘이면 **위에 있는 조건이 먼저** 검사됩니다. `Idle`에서 플레이어가 가깝고 2턴도 지났다면 위에 적은 `Chase`가 이깁니다. 더 중요한 전이를 위에 둡니다.
- 각 `case`의 마지막 `return`이 "표에 없는 경우는 그대로"를 담당합니다.
- `NextState`는 다음 상태를 **알려 주기만** 하고 몬스터를 움직이지 않습니다. 판단과 행동을 나눠 두면 판단 부분만 이렇게 따로 시험할 수 있습니다.

### 10-4 상태마다 매 턴 하는 일

상태가 정해졌으면 그 상태에서 **매 턴** 할 일을 합니다. 순찰은 한 칸 걷고, 추적은 플레이어 쪽으로 한 칸 가고, 공격은 피해를 줍니다. 여기에도 `switch`를 씁니다. 같은 상태 변수 하나로 판단과 행동이 모두 정해지는 것이 상태 머신의 편한 점입니다.

아래를 실행해 네 상태에서 각각 무엇을 하는지, 몬스터 위치가 어떻게 바뀌는지 확인해 보세요.

```csharp
using System;

enum MonsterState
{
    Idle,
    Patrol,
    Chase,
    Attack
}

class Program
{
    static int Act(MonsterState state, int monsterX, int playerX)
    {
        switch (state)
        {
            case MonsterState.Idle:
                Console.WriteLine("Idle: 제자리에서 두리번거린다");
                return monsterX;

            case MonsterState.Patrol:
                Console.WriteLine("Patrol: 오른쪽으로 한 칸 걷는다");
                return monsterX + 1;

            case MonsterState.Chase:
                if (playerX > monsterX)
                {
                    Console.WriteLine("Chase: 플레이어 쪽 오른쪽으로 한 칸");
                    return monsterX + 1;
                }
                Console.WriteLine("Chase: 플레이어 쪽 왼쪽으로 한 칸");
                return monsterX - 1;

            case MonsterState.Attack:
                Console.WriteLine("Attack: 몽둥이를 휘두른다");
                return monsterX;

            default:
                return monsterX;
        }
    }

    static void Main()
    {
        int x = 5;
        x = Act(MonsterState.Idle, x, 2);
        x = Act(MonsterState.Patrol, x, 2);
        x = Act(MonsterState.Chase, x, 2);
        x = Act(MonsterState.Attack, x, 2);
        Console.WriteLine($"몬스터 위치: {x}");
    }
}
```

**예상 출력**

```text
Idle: 제자리에서 두리번거린다
Patrol: 오른쪽으로 한 칸 걷는다
Chase: 플레이어 쪽 왼쪽으로 한 칸
Attack: 몽둥이를 휘두른다
몬스터 위치: 5
```

**코드 해석**
- `Act`는 상태와 두 위치를 받아 **움직인 뒤의 몬스터 위치**를 돌려줍니다. `x = Act(...)`로 받아야 위치가 바뀝니다.
- 순찰에서 `6`이 되었다가 추적에서 플레이어가 있는 `2` 쪽, 즉 왼쪽으로 한 칸 가서 다시 `5`입니다.
- 추적은 `playerX > monsterX`로 플레이어가 오른쪽에 있는지 묻고 방향을 고릅니다. Chapter 14에서 2차원 맵으로 가면 이 한 줄이 Chapter 13의 길 찾기로 바뀝니다.

### 10-5 상태에 들어갈 때 한 번만 하는 일

몬스터가 플레이어를 발견하면 머리 위에 `!`를 띄우고 싶다고 합시다. 이 출력을 10-4의 `Chase` 칸에 넣으면 추적하는 동안 **매 턴** `!`가 뜹니다. 우리가 원한 것은 **추적을 시작하는 순간 한 번**입니다. 효과음, 애니메이션 시작, 순찰 지점 정하기도 이런 일입니다.

해결 방법은 "다음 상태가 지금 상태와 **다를 때만**" 그 일을 하는 것입니다. 이 순간을 상태 **진입**이라고 부르고, 진입 때 할 일을 `OnEnter` 메서드에 모읍니다. On은 "~할 때"라는 뜻입니다.

아래는 판단 결과가 이미 정해져 있다고 치고, 6턴 동안 상태를 바꿔 봅니다. 실행해 같은 상태가 이어지는 턴에는 `[진입]` 줄이 나오지 않는지 확인해 보세요.

```csharp
using System;

enum MonsterState
{
    Idle,
    Patrol,
    Chase,
    Attack
}

class Program
{
    static void OnEnter(MonsterState state)
    {
        switch (state)
        {
            case MonsterState.Idle:
                Console.WriteLine("  [진입] 하품을 한다");
                break;
            case MonsterState.Patrol:
                Console.WriteLine("  [진입] 순찰을 시작한다");
                break;
            case MonsterState.Chase:
                Console.WriteLine("  [진입] \"!\" 플레이어를 발견했다");
                break;
            case MonsterState.Attack:
                Console.WriteLine("  [진입] 무기를 치켜든다");
                break;
        }
    }

    static void Main()
    {
        MonsterState[] decided =
        {
            MonsterState.Patrol, MonsterState.Chase, MonsterState.Chase,
            MonsterState.Chase, MonsterState.Attack, MonsterState.Attack
        };

        MonsterState state = MonsterState.Idle;
        for (int turn = 0; turn < decided.Length; turn++)
        {
            MonsterState next = decided[turn];
            Console.WriteLine($"{turn + 1}턴: {next}");

            if (next != state)
            {
                state = next;
                OnEnter(state);
            }
        }
    }
}
```

**예상 출력**

```text
1턴: Patrol
  [진입] 순찰을 시작한다
2턴: Chase
  [진입] "!" 플레이어를 발견했다
3턴: Chase
4턴: Chase
5턴: Attack
  [진입] 무기를 치켜든다
6턴: Attack
```

**코드 해석**
- `decided`는 10-3의 `NextState`가 낸 결과라고 생각하고 미리 적어 둔 배열입니다. 진입 처리만 따로 보기 위해서입니다.
- `if (next != state)`가 핵심입니다. 같은 상태가 이어지는 3턴, 4턴, 6턴에는 이 `if`를 통과하지 못해 `OnEnter`가 불리지 않습니다.
- `"\"!\""`의 `\"`는 문자열 안에 큰따옴표 글자를 넣는 표기입니다.
- 상태를 바꾸는 곳이 `if` 안 한 군데뿐이므로, 진입할 때 할 일을 빠뜨릴 수가 없습니다. 상태 변수에 값을 넣는 줄을 여기저기 흩어 두지 않는 것이 요령입니다.

### 10-6 턴 진행 시뮬레이션

이제 10-3의 판단, 10-4의 행동, 10-5의 진입을 한 루프에 합칩니다. 한 턴의 순서는 다음과 같습니다. 거리를 잰다, `NextState`로 다음 상태를 정한다, 바뀌었으면 진입 처리를 한다, 지금 상태의 행동을 한다, 결과를 출력한다. 진입 처리에서는 그 상태로 지낸 턴 수 `stateTurns`도 `0`으로 되돌립니다. `Idle`의 "2턴 지남" 조건이 이 값을 씁니다.

플레이어 위치는 키 입력 대신 턴마다 미리 정한 배열 `playerXs`로 줍니다. 플레이어가 멀리서 다가왔다가, 한 대 맞고 달아나는 상황입니다. 순찰은 `0`번부터 `4`번 칸 사이를 오가고, 끝에 닿으면 방향 `patrolDir`을 뒤집습니다. 거리는 두 위치의 차이인데, 음수가 나오면 `-`를 붙여 양수로 바꿉니다.

아래 전체 코드를 실행하고, 출력 한 줄 한 줄을 10-2의 전이표와 맞춰 보세요.

```csharp
using System;

enum MonsterState
{
    Idle,
    Patrol,
    Chase,
    Attack
}

class Program
{
    const int DetectRange = 4;
    const int LoseRange = 6;
    const int AttackRange = 1;
    const int IdleTurns = 2;
    const int PatrolLeft = 0;
    const int PatrolRight = 4;

    static MonsterState NextState(MonsterState state, int distance, int stateTurns)
    {
        switch (state)
        {
            case MonsterState.Idle:
                if (distance <= DetectRange) { return MonsterState.Chase; }
                if (stateTurns >= IdleTurns) { return MonsterState.Patrol; }
                return MonsterState.Idle;

            case MonsterState.Patrol:
                if (distance <= DetectRange) { return MonsterState.Chase; }
                return MonsterState.Patrol;

            case MonsterState.Chase:
                if (distance <= AttackRange) { return MonsterState.Attack; }
                if (distance > LoseRange) { return MonsterState.Patrol; }
                return MonsterState.Chase;

            case MonsterState.Attack:
                if (distance > AttackRange) { return MonsterState.Chase; }
                return MonsterState.Attack;

            default:
                return state;
        }
    }

    static void OnEnter(MonsterState state)
    {
        switch (state)
        {
            case MonsterState.Patrol:
                Console.WriteLine("        [진입] 순찰을 시작한다");
                break;
            case MonsterState.Chase:
                Console.WriteLine("        [진입] \"!\" 플레이어를 발견했다");
                break;
            case MonsterState.Attack:
                Console.WriteLine("        [진입] 무기를 치켜든다");
                break;
        }
    }

    static void Main()
    {
        int[] playerXs = { 10, 10, 10, 8, 6, 5, 5, 7, 10, 13, 13, 13 };

        int monsterX = 0;
        int patrolDir = 1;
        MonsterState state = MonsterState.Idle;
        int stateTurns = 0;
        int playerHp = 10;

        for (int turn = 0; turn < playerXs.Length; turn++)
        {
            int playerX = playerXs[turn];
            int distance = playerX - monsterX;
            if (distance < 0)
            {
                distance = -distance;
            }

            MonsterState next = NextState(state, distance, stateTurns);
            if (next != state)
            {
                state = next;
                stateTurns = 0;
                OnEnter(state);
            }

            switch (state)
            {
                case MonsterState.Patrol:
                    if (monsterX + patrolDir < PatrolLeft || monsterX + patrolDir > PatrolRight)
                    {
                        patrolDir = -patrolDir;
                    }
                    monsterX += patrolDir;
                    break;
                case MonsterState.Chase:
                    if (playerX > monsterX)
                    {
                        monsterX++;
                    }
                    else
                    {
                        monsterX--;
                    }
                    break;
                case MonsterState.Attack:
                    playerHp -= 3;
                    break;
            }
            stateTurns++;

            Console.WriteLine($"{turn + 1}턴: 플레이어={playerX} 몬스터={monsterX} 거리={distance} {state} HP={playerHp}");
        }
    }
}
```

**예상 출력**

```text
1턴: 플레이어=10 몬스터=0 거리=10 Idle HP=10
2턴: 플레이어=10 몬스터=0 거리=10 Idle HP=10
        [진입] 순찰을 시작한다
3턴: 플레이어=10 몬스터=1 거리=10 Patrol HP=10
4턴: 플레이어=8 몬스터=2 거리=7 Patrol HP=10
        [진입] "!" 플레이어를 발견했다
5턴: 플레이어=6 몬스터=3 거리=4 Chase HP=10
6턴: 플레이어=5 몬스터=4 거리=2 Chase HP=10
        [진입] 무기를 치켜든다
7턴: 플레이어=5 몬스터=4 거리=1 Attack HP=7
        [진입] "!" 플레이어를 발견했다
8턴: 플레이어=7 몬스터=5 거리=3 Chase HP=7
9턴: 플레이어=10 몬스터=6 거리=5 Chase HP=7
        [진입] 순찰을 시작한다
10턴: 플레이어=13 몬스터=5 거리=7 Patrol HP=7
11턴: 플레이어=13 몬스터=4 거리=8 Patrol HP=7
12턴: 플레이어=13 몬스터=3 거리=9 Patrol HP=7
```

**코드 해석**
- 출력의 `거리`는 그 턴에 **판단할 때** 잰 거리이고, `몬스터`는 **행동한 뒤**의 위치입니다.
- 1턴과 2턴은 `Idle`입니다. 2턴에 행동을 마치면 `stateTurns`가 `2`가 되어, 3턴 판단에서 `Patrol`로 바뀝니다.
- 5턴에 거리가 `4`가 되어 `Chase`로 진입합니다. 4턴의 거리 `7`은 감지 거리보다 멀어서 그대로 순찰입니다.
- 7턴에 거리 `1`로 `Attack`에 진입해 HP가 `3` 줄고, 8턴에 플레이어가 달아나 다시 `Chase`가 됩니다. 이때 `!` 진입 줄이 또 나오는 것이 맞습니다. 한 번 놓쳤다가 다시 쫓기 시작했기 때문입니다.
- 10턴에 거리 `7`이 놓치는 거리 `6`을 넘어 `Patrol`로 돌아갑니다. 몬스터가 순찰 범위 밖인 `6`에 있으므로, 순찰 코드가 방향을 뒤집어 범위 쪽인 왼쪽으로 돌아갑니다.
- `Idle`에는 행동 `case`가 없습니다. 아무것도 안 하는 상태라 `switch`에서 빠져도 됩니다.

> **Unity에서는** 같은 구조를 `MonoBehaviour` 안에 그대로 씁니다. 상태 `enum` 필드를 하나 두고, 매 프레임 불리는 `Update`에서 10-3의 `NextState`와 행동 `switch`를 실행합니다. 캐릭터 애니메이션을 고르는 Animator 창도 상태 머신입니다. 상태를 상자로, 전이를 화살표로 그리고 화살표마다 조건을 다는 화면이 10-2의 전이표와 같은 생각입니다.

지금은 턴이 배열 한 칸마다 넘어가지만, 실제 게임은 키를 기다리지 않고 계속 돌아갑니다. 그렇게 계속 도는 루프와 시간 계산은 Chapter 11에서 다룹니다.

## 연습문제

### 1. 문의 상태 전이

문 `DoorState`에 `Closed`, `Open`, `Locked` 세 상태를 두고 전이표를 코드로 옮기세요. 전이는 `Closed`에서 "열기" 명령이면 `Open`, "잠그기"면 `Locked`, `Open`에서 "닫기"면 `Closed`, `Locked`에서 "열쇠"면 `Closed`입니다. 입력은 없고, 명령 배열 `{ "열기", "잠그기", "닫기", "잠그기", "열기", "열쇠", "열기" }`를 처음 상태 `Closed`부터 차례로 넣습니다. `static DoorState NextState(DoorState state, string command)`에 바깥 `switch`와 안쪽 `if`를 쓰고, 표에 없는 명령은 상태를 그대로 둡니다.

```text
열기 → Open
잠그기 → Open
닫기 → Closed
잠그기 → Locked
열기 → Locked
열쇠 → Closed
열기 → Open
```

<details><summary>정답</summary>

```csharp
using System;

enum DoorState
{
    Closed,
    Open,
    Locked
}

class Program
{
    static DoorState NextState(DoorState state, string command)
    {
        switch (state)
        {
            case DoorState.Closed:
                if (command == "열기") { return DoorState.Open; }
                if (command == "잠그기") { return DoorState.Locked; }
                return state;

            case DoorState.Open:
                if (command == "닫기") { return DoorState.Closed; }
                return state;

            case DoorState.Locked:
                if (command == "열쇠") { return DoorState.Closed; }
                return state;

            default:
                return state;
        }
    }

    static void Main()
    {
        string[] commands = { "열기", "잠그기", "닫기", "잠그기", "열기", "열쇠", "열기" };

        DoorState state = DoorState.Closed;
        foreach (string command in commands)
        {
            state = NextState(state, command);
            Console.WriteLine($"{command} → {state}");
        }
    }
}
```

`Open`에서 "잠그기", `Locked`에서 "열기"는 표에 없으므로 각 `case`의 마지막 `return state;`로 상태가 그대로 남습니다.

</details>

### 2. 도망치는 몬스터

10-6의 몬스터에 `Flee` 상태를 더하세요. 어느 상태에서든 몬스터 HP가 `3` 이하이면 `Flee`가 되고, `Flee`에서는 플레이어 반대쪽으로 한 칸 갑니다. 입력은 없습니다. 몬스터 HP는 `10`에서 시작하고, 몬스터가 `Attack` 상태로 행동한 턴마다 플레이어의 반격으로 `4`씩 줄어든다고 칩니다. 플레이어 위치는 `{ 10, 10, 10, 8, 6, 5, 5, 5, 5, 5, 5 }`로, 몬스터 옆에 계속 서서 반격합니다. `NextState`에 몬스터 HP 매개변수를 추가하고, HP 검사를 `switch` **앞**에 두어 모든 상태보다 먼저 검사합니다. 10-6과 같은 형태에 몬스터 HP를 덧붙여 출력하고, HP가 `3` 이하가 된 다음 턴에 `[진입] 도망친다`가 한 번 나와야 합니다.

```text
1턴: 플레이어=10 몬스터=0 거리=10 Idle HP=10 몬스터HP=10
2턴: 플레이어=10 몬스터=0 거리=10 Idle HP=10 몬스터HP=10
        [진입] 순찰을 시작한다
3턴: 플레이어=10 몬스터=1 거리=10 Patrol HP=10 몬스터HP=10
4턴: 플레이어=8 몬스터=2 거리=7 Patrol HP=10 몬스터HP=10
        [진입] "!" 플레이어를 발견했다
5턴: 플레이어=6 몬스터=3 거리=4 Chase HP=10 몬스터HP=10
6턴: 플레이어=5 몬스터=4 거리=2 Chase HP=10 몬스터HP=10
        [진입] 무기를 치켜든다
7턴: 플레이어=5 몬스터=4 거리=1 Attack HP=7 몬스터HP=6
8턴: 플레이어=5 몬스터=4 거리=1 Attack HP=4 몬스터HP=2
        [진입] 도망친다
9턴: 플레이어=5 몬스터=3 거리=1 Flee HP=4 몬스터HP=2
10턴: 플레이어=5 몬스터=2 거리=2 Flee HP=4 몬스터HP=2
11턴: 플레이어=5 몬스터=1 거리=3 Flee HP=4 몬스터HP=2
```

<details><summary>정답</summary>

```csharp
using System;

enum MonsterState
{
    Idle,
    Patrol,
    Chase,
    Attack,
    Flee
}

class Program
{
    const int DetectRange = 4;
    const int LoseRange = 6;
    const int AttackRange = 1;
    const int IdleTurns = 2;
    const int FleeHp = 3;
    const int PatrolLeft = 0;
    const int PatrolRight = 4;

    static MonsterState NextState(MonsterState state, int distance, int stateTurns, int monsterHp)
    {
        if (monsterHp <= FleeHp) { return MonsterState.Flee; }

        switch (state)
        {
            case MonsterState.Idle:
                if (distance <= DetectRange) { return MonsterState.Chase; }
                if (stateTurns >= IdleTurns) { return MonsterState.Patrol; }
                return MonsterState.Idle;

            case MonsterState.Patrol:
                if (distance <= DetectRange) { return MonsterState.Chase; }
                return MonsterState.Patrol;

            case MonsterState.Chase:
                if (distance <= AttackRange) { return MonsterState.Attack; }
                if (distance > LoseRange) { return MonsterState.Patrol; }
                return MonsterState.Chase;

            case MonsterState.Attack:
                if (distance > AttackRange) { return MonsterState.Chase; }
                return MonsterState.Attack;

            default:
                return state;
        }
    }

    static void OnEnter(MonsterState state)
    {
        switch (state)
        {
            case MonsterState.Patrol:
                Console.WriteLine("        [진입] 순찰을 시작한다");
                break;
            case MonsterState.Chase:
                Console.WriteLine("        [진입] \"!\" 플레이어를 발견했다");
                break;
            case MonsterState.Attack:
                Console.WriteLine("        [진입] 무기를 치켜든다");
                break;
            case MonsterState.Flee:
                Console.WriteLine("        [진입] 도망친다");
                break;
        }
    }

    static void Main()
    {
        int[] playerXs = { 10, 10, 10, 8, 6, 5, 5, 5, 5, 5, 5 };

        int monsterX = 0;
        int patrolDir = 1;
        MonsterState state = MonsterState.Idle;
        int stateTurns = 0;
        int playerHp = 10;
        int monsterHp = 10;

        for (int turn = 0; turn < playerXs.Length; turn++)
        {
            int playerX = playerXs[turn];
            int distance = playerX - monsterX;
            if (distance < 0)
            {
                distance = -distance;
            }

            MonsterState next = NextState(state, distance, stateTurns, monsterHp);
            if (next != state)
            {
                state = next;
                stateTurns = 0;
                OnEnter(state);
            }

            switch (state)
            {
                case MonsterState.Patrol:
                    if (monsterX + patrolDir < PatrolLeft || monsterX + patrolDir > PatrolRight)
                    {
                        patrolDir = -patrolDir;
                    }
                    monsterX += patrolDir;
                    break;
                case MonsterState.Chase:
                    if (playerX > monsterX)
                    {
                        monsterX++;
                    }
                    else
                    {
                        monsterX--;
                    }
                    break;
                case MonsterState.Attack:
                    playerHp -= 3;
                    monsterHp -= 4;
                    break;
                case MonsterState.Flee:
                    if (playerX > monsterX)
                    {
                        monsterX--;
                    }
                    else
                    {
                        monsterX++;
                    }
                    break;
            }
            stateTurns++;

            Console.WriteLine($"{turn + 1}턴: 플레이어={playerX} 몬스터={monsterX} 거리={distance} {state} HP={playerHp} 몬스터HP={monsterHp}");
        }
    }
}
```

8턴에 두 번째 반격을 받아 몬스터 HP가 `2`가 되고, 9턴 판단에서 `switch`보다 먼저 있는 HP 검사가 `Flee`를 돌려줍니다. 그 뒤로는 HP가 그대로 `2`라 계속 `Flee`이므로 진입 줄은 한 번만 나옵니다. `Flee`의 행동은 `Chase`와 방향만 반대입니다.

</details>

### 3. 경비병의 전이표

아래 조건으로 경비병의 상태 전이표를 표로만 적으세요. 코드는 쓰지 않습니다. 경비병은 `Guard`, `Suspicious`, `Alert` 셋 중 하나입니다. 소리를 들으면 의심하고, 의심 중 3턴 안에 플레이어를 보면 경보, 3턴이 지나면 다시 경비, 경보는 플레이어가 10칸 밖으로 멀어지면 의심으로 돌아갑니다. `현재 상태 | 조건 | 다음 상태` 세 열의 표로 적고, 표에 없는 경우는 상태를 유지한다는 규칙을 표 아래 한 줄로 적습니다.

```text
현재 상태 | 조건 | 다음 상태
Guard | ... | ...
```

<details><summary>정답</summary>

| 현재 상태 | 조건 | 다음 상태 |
|---|---|---|
| Guard | 소리를 들음 | Suspicious |
| Suspicious | 플레이어를 봄 | Alert |
| Suspicious | 이 상태로 3턴이 지남 | Guard |
| Alert | 거리 10 초과 | Suspicious |

표에 없는 경우는 지금 상태를 그대로 유지합니다.

`Suspicious`의 두 조건이 같은 턴에 함께 참이면 위에 적은 줄이 이깁니다. 플레이어를 본 것이 더 중요하므로 `Alert`로 가는 줄을 위에 둡니다.

</details>

---

[<< 이전 문서](./09-weighted-random-shuffle.md) / [다음 문서 >>](./11-game-loop-delta-time.md)

[상위 문서로 돌아가기](./README.md)
