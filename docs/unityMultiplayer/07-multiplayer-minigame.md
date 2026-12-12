# Chapter 07 멀티플레이 미니게임 완성

## 학습 목표

- 플레이어마다 NetworkVariable 점수를 두고, 점수판을 모든 화면에 보여 줄 수 있다.
- 서버가 라운드의 시작과 끝, 남은 시간, 승자를 정하는 라운드 관리자를 만들 수 있다.
- 결과 화면을 보여 주고, 빌드한 게임으로 같은 공유기의 친구와 한 판을 끝까지 할 수 있다.
- 멀티플레이 프로젝트에서 누가 무엇을 정하는지 표로 정리해 포트폴리오에 담을 수 있다.

## 본문

### 07-1 경기 규칙 정하기

지금 NetArena는 접속해서 서로 때리고 부활하는 데서 끝납니다. 언제 시작하고 언제 끝나는지, 누가 이겼는지가 없습니다. 규칙을 정합니다.

- 호스트가 Start를 누르면 60초 라운드가 시작된다. 모두 체력이 가득 찬 채 시작 자리에 선다.
- 라운드 중에 상대를 쓰러뜨리면 1점을 얻는다.
- 시간이 다 되면 라운드가 끝나고, 점수가 가장 높은 사람이 이긴다. 결과 화면이 뜬다.
- 호스트가 다시 Start를 누르면 점수를 0으로 되돌리고 새 라운드를 시작한다.

라운드는 세 가지 상태를 오갑니다. 2D 과정 Chapter 17에서 만든 상태 머신과 같은 생각입니다.

| 상태 | 화면 | 다음 상태로 가는 때 |
|---|---|---|
| Waiting | 호스트에게 Start 버튼, 다른 사람에게 Waiting for host | 호스트가 Start를 누름 |
| Playing | 남은 초와 점수판 | 남은 시간이 0 |
| Finished | 결과 화면과 호스트의 Start 버튼 | 호스트가 Start를 누름 |

이 규칙에서 정해야 할 값은 상태, 남은 시간, 점수, 승자입니다. 모두 **서버가 정하고, 늦게 들어온 사람도 알아야 하는 값**입니다. 05장에서 본 대로 NetworkVariable에 담고 쓰기 권한은 `Server`로 둡니다.

### 07-2 플레이어 점수

점수는 플레이어마다 하나씩 있습니다. 체력처럼 플레이어 프리팹에 붙는 스크립트로 둡니다. `Player` 폴더에 `PlayerScore`를 만들어 `Player` 프리팹 루트에 붙입니다.

```csharp
using System;
using System.Collections.Generic;
using Unity.Netcode;

namespace NetArena.Player
{
    /// <summary>이 플레이어의 점수. 서버만 바꾼다.</summary>
    public sealed class PlayerScore : NetworkBehaviour
    {
        /// <summary>지금 네트워크에 있는 모든 플레이어의 점수.</summary>
        public static readonly List<PlayerScore> All = new List<PlayerScore>();

        /// <summary>누군가의 점수가 바뀌었거나, 플레이어가 들어오거나 나갔다.</summary>
        public static event Action AnyChanged;

        NetworkVariable<int> score = new NetworkVariable<int>();

        public int Value => score.Value;

        public override void OnNetworkSpawn()
        {
            All.Add(this);
            score.OnValueChanged += OnScoreChanged;
            AnyChanged?.Invoke();
        }

        public override void OnNetworkDespawn()
        {
            All.Remove(this);
            score.OnValueChanged -= OnScoreChanged;
            AnyChanged?.Invoke();
        }

        void OnScoreChanged(int previous, int current) => AnyChanged?.Invoke();

        public void Add(int amount)
        {
            if (IsServer)
                score.Value += amount;
        }

        public void ResetScore()
        {
            if (IsServer)
                score.Value = 0;
        }
    }
}
```

#### 코드 해석

- `static readonly List<PlayerScore> All`: C# 과정 Chapter 11의 `static`입니다. 모든 `PlayerScore`가 함께 쓰는 목록 하나입니다. 점수판은 이 목록을 돌며 그립니다. 등장할 때 넣고 사라질 때 빼므로, 목록에는 늘 지금 접속한 사람만 있습니다.
- `static event Action AnyChanged`: 어느 플레이어든 점수가 바뀌면 울리는 이벤트입니다. 점수판은 플레이어마다 따로 구독하지 않고 이것 하나만 구독합니다.
- `OnNetworkSpawn`에서도 `AnyChanged`를 울립니다. 05-6처럼, 새 플레이어가 생기거나 늦게 들어와 이미 있던 점수를 받았을 때도 점수판을 다시 그려야 하기 때문입니다.
- `score.Value += amount`: `score.Value = score.Value + amount`와 같습니다. 서버에서만 바꿉니다.

점수를 담는 다른 방법으로 **NetworkList**가 있습니다. NetworkVariable이 값 하나를 맞춘다면, NetworkList는 `List`처럼 값 여러 개를 맞춥니다. 라운드 관리자 하나에 모든 점수를 목록으로 둘 수도 있지만, 그러면 "몇 번째 칸이 누구 점수인가"를 따로 관리해야 하고, 사람이 나갈 때 칸도 직접 지워야 합니다. 점수를 플레이어 자신에게 두면 그 사람이 나갈 때 점수도 함께 사라지므로 더 간단합니다.

### 07-3 누가 쓰러뜨렸나

점수를 주려면 "누가 쓰러뜨렸는지"를 알아야 합니다. 지금 `TakeDamage`는 피해량만 받습니다. 공격한 사람의 번호를 함께 받고, 쓰러졌을 때 바깥에 알리게 바꿉니다.

`PlayerHealth`에 이벤트 하나를 더하고 `TakeDamage`를 아래처럼 바꿉니다.

```csharp
        /// <summary>서버에서만: 누군가 쓰러졌다. 쓰러진 사람, 쓰러뜨린 사람의 번호.</summary>
        public static event Action<PlayerHealth, ulong> AnyDied;
```

```csharp
        public void TakeDamage(int amount, ulong attackerId)
        {
            if (!IsServer || isDead.Value) return;

            health.Value = Mathf.Max(health.Value - amount, 0);
            if (health.Value == 0)
            {
                isDead.Value = true;
                StartCoroutine(RespawnAfterDelay());
                AnyDied?.Invoke(this, attackerId);
            }
        }
```

`PlayerAttack`의 `AttackRpc`에서 부르는 줄도 공격한 사람, 곧 이 캐릭터의 주인 번호를 넘기게 바꿉니다.

```csharp
                target.TakeDamage(damage, OwnerClientId);
```

`AttackRpc`는 서버에서 실행되지만, `OwnerClientId`는 이 캐릭터 주인의 번호라서 서버에서 읽어도 공격한 사람의 번호입니다. 클라이언트가 보낸 값이 아니므로 다른 사람인 척할 수 없습니다.

### 07-4 라운드 관리자

라운드의 상태와 시간은 플레이어 한 명의 것이 아니라 경기장 전체의 것입니다. 그래서 플레이어 프리팹이 아니라 **씬에 미리 놓은** NetworkObject에 둡니다.

1. Hierarchy에서 빈 오브젝트 `RoundManager`를 만든다.
2. **Network Object**와, 아래의 `RoundManager` 스크립트를 붙인다.

씬에 미리 놓은 NetworkObject는 03-2처럼 `Spawn`을 부르지 않아도 됩니다. 서버가 시작될 때 NGO가 씬에서 찾아 스스로 등장시키고, 클라이언트는 접속할 때 자기 씬의 같은 오브젝트와 짝을 맞춥니다. 주인은 서버입니다.

`Game` 폴더에 `RoundManager`를 적습니다.

```csharp
using NetArena.Player;
using Unity.Netcode;
using UnityEngine;

namespace NetArena.Game
{
    public enum RoundState { Waiting, Playing, Finished }

    /// <summary>제한 시간 라운드. 시작과 끝, 남은 시간, 승자는 서버가 정한다.</summary>
    public sealed class RoundManager : NetworkBehaviour
    {
        [SerializeField, Min(10)] int roundSeconds = 60;

        NetworkVariable<RoundState> state = new NetworkVariable<RoundState>(RoundState.Waiting);
        NetworkVariable<int> secondsLeft = new NetworkVariable<int>();
        NetworkVariable<ulong> winnerId = new NetworkVariable<ulong>();

        float timeLeft;

        public static RoundManager Instance { get; private set; }

        public RoundState State => state.Value;
        public int SecondsLeft => secondsLeft.Value;
        public ulong WinnerId => winnerId.Value;

        public override void OnNetworkSpawn()
        {
            Instance = this;
            if (IsServer)
                PlayerHealth.AnyDied += OnPlayerDied;
        }

        public override void OnNetworkDespawn()
        {
            if (IsServer)
                PlayerHealth.AnyDied -= OnPlayerDied;
            if (Instance == this)
                Instance = null;
        }

        public void StartRound()
        {
            if (!IsServer || state.Value == RoundState.Playing) return;

            foreach (NetworkClient client in NetworkManager.ConnectedClientsList)
            {
                if (client.PlayerObject == null) continue;

                client.PlayerObject.GetComponent<PlayerScore>().ResetScore();
                client.PlayerObject.GetComponent<PlayerHealth>().Respawn();
            }

            timeLeft = roundSeconds;
            secondsLeft.Value = roundSeconds;
            state.Value = RoundState.Playing;
        }

        void Update()
        {
            if (!IsServer || state.Value != RoundState.Playing) return;

            timeLeft -= Time.deltaTime;
            secondsLeft.Value = Mathf.Max(Mathf.CeilToInt(timeLeft), 0);

            if (timeLeft <= 0f)
                EndRound();
        }

        void EndRound()
        {
            ulong winner = 0;
            int best = -1;

            foreach (NetworkClient client in NetworkManager.ConnectedClientsList)
            {
                if (client.PlayerObject == null) continue;

                int score = client.PlayerObject.GetComponent<PlayerScore>().Value;
                if (score > best)
                {
                    best = score;
                    winner = client.ClientId;
                }
            }

            winnerId.Value = winner;
            state.Value = RoundState.Finished;
        }

        void OnPlayerDied(PlayerHealth victim, ulong attackerId)
        {
            if (state.Value != RoundState.Playing) return;

            if (NetworkManager.ConnectedClients.TryGetValue(attackerId, out NetworkClient attacker)
                && attacker.PlayerObject != null)
            {
                attacker.PlayerObject.GetComponent<PlayerScore>().Add(1);
            }
        }
    }
}
```

#### 코드 해석

- `enum RoundState`: C# 과정 Chapter 14의 `enum`입니다. 04-3에서 본 것처럼 `enum`은 네트워크로 보낼 수 있으므로 `NetworkVariable<RoundState>`에 바로 담습니다. 괄호 안 `RoundState.Waiting`이 처음 값입니다.
- `static RoundManager Instance`: 화면 스크립트가 라운드 관리자를 쉽게 찾게 하는 자리입니다. 등장할 때 채우고 사라질 때 비웁니다. 접속하지 않았을 때는 `null`이라, 화면 쪽에서 "아직 경기장에 없다"를 알 수 있습니다.
- `NetworkManager.ConnectedClientsList`: 접속한 모든 사람의 목록입니다. **서버에서만** 쓸 수 있습니다. 한 줄 `NetworkClient`에는 번호 `ClientId`와 그 사람의 플레이어 캐릭터 `PlayerObject`가 있습니다. NetworkBehaviour 안에서는 `NetworkManager.Singleton` 대신 `NetworkManager`라고만 써도 됩니다.
- `Respawn()`: 06-5에서 `public`으로 만든 함수입니다. 살아 있는 사람도 체력을 채워 시작 자리로 옮기므로, 모두 같은 조건에서 시작합니다.
- `timeLeft`와 `secondsLeft`: 실제 시간은 서버의 `float` 변수 `timeLeft`로 세고, 모두에게는 올림한 **정수 초**만 보냅니다. `secondsLeft.Value`는 매 프레임 적지만, 05-2에서 본 대로 값이 바뀐 때만, 곧 1초에 한 번만 네트워크로 나갑니다. 남은 시간을 `float`로 맞추면 값이 매 프레임 바뀌어 네트워크 틱마다, 기본 설정으로 1초에 30번 보내게 됩니다.
- `EndRound`: 점수가 가장 높은 사람을 찾습니다. 같은 점수면 먼저 찾은 사람이 이깁니다. 비긴 경우는 연습문제에서 다룹니다.
- `ConnectedClients.TryGetValue(번호, out 값)`: C# 과정 Chapter 20의 `Dictionary`입니다. 번호로 그 사람을 찾습니다. 공격한 사람이 그사이 나갔으면 찾지 못하므로 점수를 주지 않습니다.
- `if (state.Value != RoundState.Playing) return;`: 라운드 밖에서 쓰러뜨린 것은 점수가 되지 않습니다. 기다리는 동안 연습 삼아 싸워도 됩니다.

시간과 점수는 아직 화면에 나오지 않습니다. 여기서 점수가 오르는지는 볼 수 없으므로, 확인은 07-5에서 화면을 만든 뒤에 합니다.

### 07-5 라운드 화면

화면에 남은 시간, 점수판, Start 버튼, 결과를 보여 줍니다. 02장의 `Canvas` 아래에 만듭니다.

| 오브젝트 | 내용 |
|---|---|
| `TimerLabel` | 위 가운데. 글자 크기 48 |
| `ScoreboardLabel` | 오른쪽, Leave 버튼 아래. 왼쪽 정렬, 여러 줄 |
| `StartRoundButton` | 아래 가운데. 글자 Start |
| `ResultPanel` | 화면 가운데의 반투명 검은 패널 |
| └ `ResultLabel` | 글자 크기 64 |

`UI` 폴더에 `RoundUI`를 만들어 `Canvas`에 붙이고 칸을 채웁니다.

```csharp
using System.Collections.Generic;
using NetArena.Game;
using NetArena.Player;
using TMPro;
using Unity.Netcode;
using UnityEngine;
using UnityEngine.UI;

namespace NetArena.UI
{
    /// <summary>남은 시간, 점수판, 시작 버튼, 결과 화면.</summary>
    public sealed class RoundUI : MonoBehaviour
    {
        [SerializeField] TMP_Text timerLabel;
        [SerializeField] TMP_Text scoreboardLabel;
        [SerializeField] Button startButton;
        [SerializeField] GameObject resultPanel;
        [SerializeField] TMP_Text resultLabel;

        void OnEnable() => PlayerScore.AnyChanged += RefreshScoreboard;
        void OnDisable() => PlayerScore.AnyChanged -= RefreshScoreboard;

        void Start()
        {
            startButton.onClick.AddListener(OnStartClicked);
            RefreshScoreboard();
        }

        void OnStartClicked()
        {
            if (RoundManager.Instance != null)
                RoundManager.Instance.StartRound();
        }

        void Update()
        {
            RoundManager round = RoundManager.Instance;
            bool online = round != null;

            timerLabel.gameObject.SetActive(online);
            startButton.gameObject.SetActive(online && NetworkManager.Singleton.IsServer && round.State != RoundState.Playing);
            resultPanel.SetActive(online && round.State == RoundState.Finished);

            if (!online) return;

            switch (round.State)
            {
                case RoundState.Waiting:
                    timerLabel.text = "Waiting for host";
                    break;
                case RoundState.Playing:
                    timerLabel.text = round.SecondsLeft.ToString();
                    break;
                case RoundState.Finished:
                    timerLabel.text = "Finished";
                    if (round.WinnerId == NetworkManager.Singleton.LocalClientId)
                        resultLabel.text = "YOU WIN!";
                    else
                        resultLabel.text = $"Player {round.WinnerId} WINS";
                    break;
            }
        }

        void RefreshScoreboard()
        {
            List<PlayerScore> sorted = new List<PlayerScore>(PlayerScore.All);
            sorted.Sort((a, b) => b.Value.CompareTo(a.Value));

            string text = "";
            foreach (PlayerScore score in sorted)
                text += $"Player {score.OwnerClientId}: {score.Value}\n";

            scoreboardLabel.text = text;
        }
    }
}
```

![왼쪽부터 라운드 중의 클라이언트 창, 끝난 뒤의 호스트 창과 클라이언트 창: 1 위 가운데 남은 초 31, 2 오른쪽 점수판 Player 0: 2, Player 1: 1, 3 이긴 호스트 창의 YOU WIN!, 4 호스트 창에만 보이는 Start 버튼](./img/07-round-ui.png)

#### 코드 해석

- `Update`에서 매 프레임 상태를 읽어 그립니다. 값은 NetworkVariable이 이미 이 컴퓨터에 가져다 두었으므로 읽기만 하면 됩니다. 몇 칸짜리 글자라 매 프레임 그려도 부담이 없습니다.
- `NetworkManager.Singleton.IsServer`: Start 버튼은 서버, 곧 호스트 화면에만 보입니다. 버튼을 숨기는 것은 편의일 뿐이고, 진짜 막는 곳은 `StartRound` 첫 줄의 `if (!IsServer ...)`입니다. 화면을 고친 클라이언트가 버튼을 띄워도 클라이언트의 `StartRound`는 아무 일도 하지 않습니다.
- `round.WinnerId == NetworkManager.Singleton.LocalClientId`: 승자가 이 컴퓨터 사람이면 `YOU WIN!`, 아니면 승자 번호를 보여 줍니다. 같은 승자 값이라도 화면마다 다른 글이 나옵니다.
- `RefreshScoreboard`: 점수판은 점수가 바뀔 때만 다시 그립니다. 원래 목록을 건드리지 않도록 복사본을 만들어 C# 과정 Chapter 19의 람다로 점수 내림차순 정렬합니다.

#### 두 창에서 확인

호스트 창과 클라이언트 창을 나란히 두고, 둘 다 Host와 Client로 접속한 상태에서 합니다.

1. 두 창의 위 가운데 글자를 본다. 둘 다 Waiting for host이다.
2. 호스트 창에는 Start 버튼이 있고, 클라이언트 창에는 없는지 본다.
3. 오른쪽 점수판에 두 창 모두 `Player 0: 0`과 `Player 1: 0`이 있는지 본다.
4. 호스트 창에서 Start를 누른다. 두 창 모두 60에서 줄어들기 시작하고, 같은 숫자인지 본다.
5. 클라이언트 창에서 호스트의 캐릭터가 쓰러질 때까지 공격한다.
6. 두 창 모두 점수판에서 `Player 1`이 1점이 되었는지 본다.

3번이 어긋나면 07-2의 `PlayerScore`를, 4번이 어긋나면 07-4의 `RoundManager`를, 6번에서 점수가 오르지 않으면 07-3의 공격한 사람 번호 전달을 먼저 봅니다.

### 07-6 친구와 한 판

같은 PC에서 Multiplayer Play Mode로 먼저 한 판을 끝까지 해 봅니다. 추가 에디터 둘을 켜 세 명으로 하면, 점수판 정렬과 늦게 들어온 사람까지 함께 확인할 수 있습니다.

| 확인할 것 | 기대하는 결과 |
|---|---|
| 접속 직후 | 모두 Waiting for host, 호스트에게만 Start 버튼 |
| Start | 모두 시작 자리에 체력이 가득 찬 채 서고, 60부터 줄어든다 |
| 쓰러뜨림 | 쓰러뜨린 사람 점수가 1 오르고 모든 화면 점수판이 같다 |
| 라운드 중 늦게 들어옴 | 들어온 사람에게도 남은 초와 다른 사람 점수가 바로 보인다 |
| 시간 끝 | 모두에게 결과 화면, 승자에게는 YOU WIN! |
| 다시 Start | 점수가 모두 0이 되고 새 라운드 |
| 호스트 Leave | 다른 사람은 시작 화면으로 돌아간다 |

모두 되면 빌드합니다. 빌드하기 전에 02-3처럼 `NetworkManager`의 Unity Transport에서 Allow Remote Connections?를 켜고, Address를 호스트가 될 내 PC의 사설 IP로 바꿉니다. 빌드한 게임에는 빌드한 순간의 값이 들어가므로 친구는 주소를 적을 필요가 없습니다. 2D 과정 Chapter 35처럼 Player Settings의 Product Name을 `NetArena`, Version을 `1.0`으로 두고 Windows로 빌드한 뒤, `NetArena_BackUpThisFolder_ButDontShipItWithYourGame` 폴더를 뺀 나머지를 폴더째 압축해 친구에게 보냅니다. 친구가 처음 실행할 때 Windows가 낯선 프로그램이라는 경고를 띄울 수 있는데, 내가 보낸 파일이 맞으면 실행을 허락하게 안내합니다.

같은 공유기에 연결된 PC에서 내가 빌드나 에디터로 Host를 누르면, 친구가 Client를 눌러 들어옵니다. 방화벽이 물으면 내 PC에서 개인 네트워크를 허용합니다. 다른 PC와 하면 06-7의 지연이 같은 PC보다 조금 더 느껴집니다. 사거리나 쿨다운을 조금씩 바꿔 가며 손맛이 어떻게 달라지는지 비교해 봅니다.

### 07-7 포트폴리오 정리

README에 들어갈 기본 항목은 2D 과정 Chapter 35, 3D 과정 Chapter 24-12와 같습니다. 멀티플레이 프로젝트에서 보는 사람이 가장 궁금해하는 것은 **누가 무엇을 정하는가**입니다. 아래 표를 README에 그대로 넣고 내 말로 이유를 덧붙입니다.

| 정하는 것 | 누가 | 어떻게 맞추나 | 이유 |
|---|---|---|---|
| 이동, 점프 | 캐릭터의 주인 | NetworkTransform, Owner 권한 | 내 조작이 바로 반응해야 한다 (Chapter 03) |
| 인사, 공격 연출 | 서버가 검사 후 알림 | RPC, Server → ClientsAndHost | 위치로 남지 않는 일이다 (Chapter 04, 06) |
| 체력, 쓰러짐 | 서버 | NetworkVariable, Server 쓰기 | 치트를 막아야 한다 (Chapter 05) |
| 공격 판정 | 서버 | 주인은 요청만 | 거리, 쿨다운, 피해량을 서버가 정한다 (Chapter 06) |
| 부활 위치 | 서버가 정하고 주인이 옮김 | `SendTo.Owner` RPC | 소유자 권한이라 서버가 직접 못 옮긴다 (Chapter 06) |
| 라운드, 시간, 점수, 승자 | 서버 | 씬에 놓은 NetworkObject의 NetworkVariable | 늦게 들어온 사람도 알아야 한다 (Chapter 07) |

함께 남기면 좋은 것들입니다.

- **두 화면을 나란히 찍은 영상**: 한쪽에서 때리면 다른 쪽 체력바가 줄어드는 장면. 멀티플레이가 실제로 맞춰진다는 것이 한눈에 보인다.
- **부딪힌 문제와 해결**: 05-6의 늦게 들어온 사람 체력바가 가득 차 보이던 문제, 06-5의 소유자 권한 캐릭터를 서버가 옮기지 못하던 문제처럼, 원인과 고친 방법을 짧게 적는다.
- **C# 소켓 과정과의 비교**: 직접 만든 채팅 서버와 NGO가 각각 무엇을 했는지 02-1의 표를 바탕으로 한 단락. 원리를 알고 도구를 쓴다는 것을 보여 준다.
- **실행 방법**: Host와 Client를 누르는 순서, 같은 공유기에서 접속할 때 Address에 적는 주소.

빌드 압축 파일은 2D 과정 Chapter 35처럼 저장소가 아니라 Releases에 올리고, `.gitignore`에 `/[Bb]uilds/`가 있는지 확인합니다.

### 07-8 따라하기 — NetArena 완성

1. `PlayerScore`를 만들어 `Player` 프리팹에 붙인다.
2. `PlayerHealth`에 `AnyDied`를 더하고 `TakeDamage`에 공격한 사람 번호를 받게 바꾼 뒤, `PlayerAttack`의 호출을 고친다.
3. 씬에 `RoundManager` 오브젝트를 놓고 Network Object와 `RoundManager`를 붙인다.
4. 타이머, 점수판, Start 버튼, 결과 패널과 `RoundUI`를 만든다.
5. 호스트 창과 클라이언트 창으로 07-5의 확인을 한다. 호스트에는 Start가 보이고 클라이언트에는 Waiting for host가 보인다. Start를 누르면 두 창의 숫자가 같고, 클라이언트가 호스트를 쓰러뜨리면 두 점수판에서 `Player 1`이 1점이 된다.
6. Multiplayer Play Mode로 세 명이 07-6의 표를 모두 확인한다.
7. Address를 내 사설 IP로 바꿔 빌드하고, 같은 공유기의 친구와 한 판을 끝까지 해 본다.
8. README에 07-7의 표와 영상, 문제 해결 기록을 정리한다.

이것으로 NetArena가 완성됩니다. 접속, 소유권, 위치 동기화, RPC, NetworkVariable, 서버 판정, 라운드만으로 작은 온라인 대전 게임 하나가 돌아갑니다. 다른 집의 친구와 인터넷으로 함께 하는 방법은 Chapter 08에서 다룹니다.

## 연습문제

### 1. 무승부 표시

두 사람이 같은 점수로 끝나면 `DRAW`를 보여 주려고 합니다. `EndRound`와 `RoundUI`를 어떻게 바꿔야 하는지 쓰세요.

- 입력: 0번과 1번이 모두 3점
- 출력: `EndRound`에서 비긴 것을 알아내는 방법과 그 결과를 담을 곳, `RoundUI`에서 보여 주는 방법
- 조건: 비긴 것도 서버가 정할 것

<details><summary>정답</summary>

`EndRound`에서 가장 높은 점수와 같은 점수를 가진 사람 수를 함께 셉니다. `RoundManager`에 `NetworkVariable<bool> isDraw`와 읽기용 `public bool IsDraw => isDraw.Value;`를 더하고, 그 수가 둘 이상이면 `true`, 아니면 `false`로 둡니다. `RoundUI`의 `Finished` 칸에서 `round.IsDraw`가 `true`이면 `DRAW`를 먼저 보여 줍니다.

</details>

### 2. 남은 시간 동기화 양

남은 시간을 `NetworkVariable<float>`로 두고 `Update`에서 `timeLeft`를 그대로 넣으면 무엇이 달라지는지 쓰세요.

- 입력: 60초 라운드, 60프레임으로 도는 서버
- 출력: 네트워크로 나가는 양의 차이와 그 이유
- 조건: 화면에는 정수 초만 보여 준다

<details><summary>정답</summary>

값이 매 프레임 바뀌므로 네트워크 틱마다 보내게 됩니다. 바뀐 값은 틱마다 모아서 나가므로, 서버가 60프레임으로 돌아도 기본 틱인 1초에 30번 나갑니다. 정수 초로 두면 값이 1초에 한 번만 바뀌어 1초에 한 번만 나갑니다. 화면에 필요한 만큼만 보냅니다.

</details>

### 3. 라운드 밖 공격 막기

라운드 중이 아닐 때, 곧 Waiting과 Finished 상태에서는 공격해도 피해가 들어가지 않게 하려고 합니다. 어느 스크립트의 어느 줄에 무엇을 더해야 하는지 쓰세요.

- 입력: `RoundManager.Instance`와 `State`를 쓸 수 있음
- 출력: 더할 검사 한 줄과 그 위치
- 조건: 클라이언트가 검사를 건너뛸 수 없어야 함

<details><summary>정답</summary>

`PlayerAttack`의 `AttackRpc` 맨 앞에 `if (RoundManager.Instance == null || RoundManager.Instance.State != RoundState.Playing) return;`을 더합니다. `AttackRpc`는 서버에서 실행되므로 클라이언트가 건너뛸 수 없습니다. 파일 위에 `using NetArena.Game;`도 더합니다.

</details>

---

[<< 이전 문서](./06-server-authoritative-attack.md) / [다음 문서 >>](./08-relay-session.md)

[상위 문서로 돌아가기](./README.md)
