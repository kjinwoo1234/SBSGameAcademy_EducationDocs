# Chapter 23 3D 사운드와 오디오 믹서

## 학습 목표

- 3인칭 게임에서 AudioListener를 어디에 둘지 정하고, 3D 소리의 거리 감쇠 설정을 고를 수 있다.
- 애니메이션 이벤트로 발소리를 내고, 여러 소리 중 하나를 골라 음높이를 흔들어 단조로움을 줄일 수 있다.
- Audio Mixer로 소리를 배경음, 효과음, 환경음 묶음으로 나누고, 설정 음량을 데시벨로 바꿔 넣을 수 있다.
- Audio Reverb Zone으로 사원 안에 들어가면 소리가 울리게 만들 수 있다.

## 본문

### 23-1 3D 게임의 소리

2D 과정 Chapter 32에서 소리의 세 부품(AudioClip, AudioSource, AudioListener)과 `SoundManager`를 만들었고, 함정 소리는 Spatial Blend를 3D로 두어 멀수록 작게 했습니다. 3D 게임에서는 거의 **모든 소리가 위치를 가집니다.** 해골의 발소리, 궁수의 활시위, 골렘의 주먹, 타오르는 등불이 모두 그 자리에서 나야 플레이어가 소리만으로 "왼쪽 뒤에 적이 있다"를 알 수 있습니다.

소리가 여기저기 흩어지면 2D 과정의 방식으로는 문제가 하나 생깁니다. 설정 화면의 "효과음 음량"을 바꿀 때, 씬 곳곳의 AudioSource 수십 개를 모두 찾아 `volume`을 바꿔야 합니다. **Audio Mixer**를 쓰면 소리를 몇 개의 묶음으로 모아 묶음마다 음량을 한 번에 바꿀 수 있습니다.

### 23-2 귀는 어디에 둘까

**AudioListener**(귀)는 처음에 `Main Camera`에 붙어 있습니다. 3인칭 카메라는 모험가보다 4미터 뒤에 있으므로, 귀도 모험가 뒤 4미터에 있는 셈입니다.

| 귀의 위치 | 좋은 점 | 나쁜 점 |
|---|---|---|
| 카메라 | 소리의 좌우가 화면의 좌우와 늘 맞는다 | 거리를 카메라에서 잰다. 모험가 바로 옆 소리도 4미터 떨어진 소리가 된다 |
| 플레이어 | 거리가 캐릭터 기준이라 자연스럽다 | 카메라를 돌려도 귀는 캐릭터 방향을 따라가서, 화면 오른쪽 소리가 왼쪽에서 들릴 수 있다 |

이 게임은 **카메라에 그대로 둡니다.** 좌우가 화면과 어긋나는 쪽이 더 혼란스럽기 때문입니다. 대신 4미터 차이를 생각해 23-3에서 Min Distance를 넉넉히 줍니다.

> 씬에 AudioListener가 둘 이상 있으면 Console에 경고가 계속 찍힙니다. 모델이나 프리팹을 가져올 때 카메라가 딸려 오면 그 카메라의 AudioListener를 지웁니다.

### 23-3 거리에 따라 줄어드는 소리

AudioSource의 **Spatial Blend**를 1로 두면 아래쪽 **3D Sound Settings**가 동작합니다.

| 칸 | 뜻 | 이 게임 |
|---|---|---|
| Volume Rolloff | 거리에 따라 줄어드는 모양 | 대부분 Logarithmic |
| Min Distance | 이 거리까지는 최대 음량 | 5 |
| Max Distance | Logarithmic에서는 이보다 멀면 더 줄지 않는다. Linear에서는 이보다 멀면 들리지 않는다 | 30 |
| Doppler Level | 빠르게 지나가는 소리의 음높이가 바뀌는 정도 | 0 |
| Spread | 소리가 퍼져 들리는 각도. 0이면 한 점, 360이면 사방 | 0 |

| Volume Rolloff | 줄어드는 모양 | 어울리는 소리 |
|---|---|---|
| Logarithmic | 가까울 때 빨리, 멀어지면 천천히 줄어든다. 현실의 소리와 비슷하다 | 발소리, 타격음, 목소리 |
| Linear | 일정하게 줄어 Max Distance에서 0이 된다 | 일정 거리 밖에서는 꼭 안 들려야 하는 소리 |
| Custom | 그래프를 직접 그린다 | 특별한 연출 |

Min Distance를 5로 둔 것은 23-2의 4미터 때문입니다. 모험가 둘레에서 나는 소리는 카메라에서 4~5미터 거리라서, Min Distance 안에 들어와 최대 음량으로 들립니다. **Doppler Level**을 0으로 두는 이유는, 카메라가 빠르게 돌 때 모든 소리의 음높이가 출렁이는 것을 막기 위해서입니다.

![3D Sound Settings와 거리 그래프: 1 Spatial Blend 1, 2 Volume Rolloff Logarithmic, 3 Min Distance 5와 Max Distance 30, 4 Doppler Level 0, 5 거리에 따른 음량 곡선](./img/23-3d-sound-settings.png)

### 23-4 발소리

Chapter 11에서 걷기와 달리기 동작에 `Footstep` 이벤트를 달고 Console에 찍어 두었습니다. 이제 진짜 소리를 냅니다. 같은 발소리 하나를 계속 틀면 기계처럼 들리므로, 소리 몇 개 중 하나를 고르고 음높이를 조금씩 흔듭니다.

1. `Player`의 자식으로 `FootstepAudio` 오브젝트를 만들어 발밑(0, 0.1, 0)에 둔다.
2. AudioSource를 붙이고 Play On Awake를 끄고, 23-3의 3D 설정을 넣는다.
3. 아래 스크립트를 붙이고 **Clips**에 `LanternAssets/Kenney_ImpactSounds/Audio`의 `footstep_grass_000`부터 `footstep_grass_004`까지 발소리 다섯 개를 넣는다.

```csharp
using UnityEngine;

namespace Lantern.Audio
{
    /// <summary>여러 소리 중 하나를 골라 음높이를 조금 흔들어 한 번 재생한다.</summary>
    [RequireComponent(typeof(AudioSource))]
    public sealed class RandomClipPlayer : MonoBehaviour
    {
        [SerializeField] AudioClip[] clips;
        [SerializeField, Range(0f, 0.3f)] float pitchVariation = 0.08f;
        [SerializeField, Range(0f, 1f)] float volume = 0.7f;

        AudioSource source;
        int lastIndex = -1;

        void Awake() => source = GetComponent<AudioSource>();

        public void Play()
        {
            if (clips.Length == 0)
                return;

            int index = Random.Range(0, clips.Length);
            if (clips.Length > 1 && index == lastIndex)
                index = (index + 1) % clips.Length;
            lastIndex = index;

            source.pitch = 1f + Random.Range(-pitchVariation, pitchVariation);
            source.PlayOneShot(clips[index], volume);
        }
    }
}
```

#### 코드 해석

- 같은 소리가 두 번 연달아 나오면 다음 것으로 바꿉니다. Chapter 21의 패턴 고르기와 같은 생각입니다.
- `source.pitch`: 1이면 원래 음높이, 1.08이면 조금 높고 빠르게 들립니다. 2D 과정 `SoundManager`의 음높이 흔들림과 같습니다.
- `PlayOneShot(소리, 음량)`: 앞 소리를 끊지 않고 겹쳐서 한 번 재생합니다. 빠르게 달릴 때 발소리가 끊기지 않습니다.

`PlayerAnimation`의 `OnAnimationEvent`에서 `Debug.Log("발소리")`를 지우고 `footstep.Play();`를 부르게 합니다. `footstep`은 `[SerializeField] RandomClipPlayer footstep;` 칸으로 만들어 `FootstepAudio`를 넣습니다. `RandomClipPlayer`는 `Lantern.Audio` 이름 공간에 있으므로 `PlayerAnimation.cs` 맨 위에 `using Lantern.Audio;`도 더합니다.

해골에게도 같은 `FootstepAudio`를 달고, Chapter 20의 `EnemyAnimationEvents`가 보내는 `EventFired`를 구독해 정해 둔 이벤트가 오면 재생하는 짧은 스크립트를 해골 루트에 붙입니다.

```csharp
using Lantern.Enemies;
using UnityEngine;

namespace Lantern.Audio
{
    /// <summary>적의 애니메이션 이벤트 중 정해 둔 이름이 오면 소리를 낸다.</summary>
    public sealed class AnimationEventSound : MonoBehaviour
    {
        [SerializeField] EnemyAnimationEvents animationEvents;
        [SerializeField] string eventName = "Footstep";
        [SerializeField] RandomClipPlayer sound;

        void OnEnable() => animationEvents.EventFired += OnAnimationEvent;

        void OnDisable() => animationEvents.EventFired -= OnAnimationEvent;

        void OnAnimationEvent(string firedName)
        {
            if (firedName == eventName)
                sound.Play();
        }
    }
}
```

**Animation Events** 칸에는 해골의 `Visual`을, **Sound** 칸에는 해골의 `FootstepAudio`를 넣습니다. 실행해서 해골을 등지고 서 있으면, 해골이 등 뒤에서 다가오는 발소리가 들립니다.

골렘에는 이 스크립트를 세 개 붙이고 **Event Name**을 `Footstep`, `Slam`, `Shockwave`로 둡니다. 골렘도 `Walking_A`로 걸으므로 `Footstep` 이벤트가 오고, Chapter 21에서 단 `Slam`과 `Shockwave` 이벤트는 땅을 치는 소리가 됩니다. **Sound** 칸에 넣을 오브젝트는 아래 표에서 만듭니다.

맞는 소리는 `Health`의 `Damaged` 이벤트에서, 칼과 화염구 소리는 상태가 보내는 이벤트에서 부릅니다. `Scripts/Audio`에 둘을 만듭니다.

```csharp
using Lantern.Combat;
using UnityEngine;

namespace Lantern.Audio
{
    /// <summary>피해를 받을 때마다 맞는 소리를 낸다. 모험가, 해골, 골렘이 함께 쓴다.</summary>
    public sealed class HurtSound : MonoBehaviour
    {
        [SerializeField] Health health;
        [SerializeField] RandomClipPlayer sound;

        void OnEnable() => health.Damaged += OnDamaged;

        void OnDisable() => health.Damaged -= OnDamaged;

        void OnDamaged(DamageInfo _) => sound.Play();
    }
}
```

```csharp
using Lantern.Player;
using UnityEngine;

namespace Lantern.Audio
{
    /// <summary>모험가가 칼을 휘두르거나 화염구를 쏠 때 소리를 낸다.</summary>
    public sealed class PlayerAttackSounds : MonoBehaviour
    {
        [SerializeField] PlayerController player;
        [SerializeField] RandomClipPlayer swing;
        [SerializeField] RandomClipPlayer fire;

        void Start()
        {
            player.AttackState.StepStarted += OnStepStarted;
            player.AimState.Fired += fire.Play;
        }

        void OnDestroy()
        {
            player.AttackState.StepStarted -= OnStepStarted;
            player.AimState.Fired -= fire.Play;
        }

        void OnStepStarted(int step) => swing.Play();
    }
}
```

#### 코드 해석

- `OnDamaged(DamageInfo _)`: 피해 정보는 쓰지 않으므로 이름을 `_`로 둡니다. 구르기 무적 중에는 `Damaged`가 오지 않아 소리도 나지 않습니다.
- `Start`에서 구독하는 이유: 두 상태는 `PlayerController`의 `Awake`에서 만들어집니다. Chapter 17의 `PlayerAnimation`과 같습니다.

소리마다 `FootstepAudio`처럼 자식 오브젝트를 하나 만들어 AudioSource와 `RandomClipPlayer`를 붙입니다. 소리 파일은 `Kenney_ImpactSounds`와 `Kenney_RPGAudio`에서 고릅니다.

| 자식 오브젝트 | 붙이는 곳 | 소리 |
|---|---|---|
| `SwingAudio` | `Player` | `drawKnife1`~`drawKnife3` |
| `FireAudio` | `Player` | `cloth1`~`cloth4` |
| `HurtAudio` | `Player`, 해골 | `impactPunch_medium_000`~`004` |
| `HurtAudio` | 골렘 | `impactMining_000`~`004` |
| `SlamAudio` | 골렘 | `impactPlate_heavy_000`~`004` |
| `FootstepAudio` | 골렘 | `impactSoft_heavy_000`~`004` |

자식 오브젝트는 소리를 낼 준비만 합니다. 언제 낼지 정하는 스크립트를 루트에 붙이고 칸을 채워야 소리가 납니다. 해골은 `SkeletonWarrior`와 `SkeletonArcher` 프리팹을 모두 Prefab Mode로 열어 붙입니다.

| 붙이는 곳 | 스크립트 | 칸 |
|---|---|---|
| `Player`, 해골, 골렘 | `HurtSound` | Health에 자기 자신, Sound에 자기 `HurtAudio` |
| `Player` | `PlayerAttackSounds` | Player에 자기 자신, Swing에 `SwingAudio`, Fire에 `FireAudio` |
| 골렘 | `AnimationEventSound` 세 개 | Animation Events에 모두 `Visual`, Sound에 `Footstep`은 `FootstepAudio`, `Slam`과 `Shockwave`는 `SlamAudio` |

### 23-5 Audio Mixer

**Audio Mixer**는 방송국의 음향 조정 장치와 같습니다. 여러 마이크(AudioSource)의 소리를 몇 개의 **채널**(Group)로 모으고, 채널마다 음량 손잡이를 하나씩 둡니다. 효과음 채널 손잡이를 내리면 그 채널로 들어온 모든 효과음이 한꺼번에 작아집니다.

1. `Assets/_Lantern`에 `Audio` 폴더를 만들고 **Create > Audio > Audio Mixer**로 `LanternMixer`를 만든다.
2. 더블클릭해 **Audio Mixer** 창을 연다. 왼쪽 **Groups**에 `Master`가 있다.
3. `Master`를 선택하고 Groups 옆의 **+** 를 눌러 `Music` 그룹을 만든다. 새 그룹은 선택한 그룹의 자식으로 생기고, 만들자마자 그 그룹이 선택된다. 그래서 `Sfx`와 `Ambience`를 만들 때마다 `Master`를 다시 선택하고 **+** 를 누른다. 세 그룹이 `Master` 바로 아래에 나란히 있어야 한다. `Sfx`가 `Music`의 자식이 되면 배경음을 줄일 때 효과음도 함께 작아진다.
4. 씬의 AudioSource마다 **Output** 칸에서 알맞은 그룹을 고른다. 배경음은 `Music`, 발소리와 타격음은 `Sfx`, 숲 소리와 등불의 불꽃은 `Ambience`.
5. 프리팹 안의 AudioSource도 Prefab Mode로 열어 Output을 정한다.

![Audio Mixer 창: 1 Groups의 Master 아래 Music, Sfx, Ambience, 2 그룹마다 하나씩 있는 음량 막대, 3 AudioSource Inspector의 Output 칸에서 고른 Sfx](./img/23-audio-mixer.png)

실행 중에 Mixer 창 위쪽의 **Edit in Play Mode**를 켜면 막대를 움직여 바로 들어 볼 수 있습니다. 이때 바꾼 값은 Mixer 에셋에 저장되어 멈춘 뒤에도 남으므로, 들어 보기만 했다면 막대를 0으로 되돌립니다.

### 23-6 설정 음량을 Mixer로

2D 과정 Chapter 33의 `GameSettings`를 이름 공간만 `Lantern.Core`로 바꿔 가져옵니다. 2D 과정에서는 `SoundManager`가 AudioSource의 `volume`을 바꿨지만, 이번에는 **Mixer 그룹의 음량**을 바꿉니다.

코드에서 Mixer의 값을 바꾸려면 그 값을 **노출**(Expose)해야 합니다.

1. Mixer 창에서 `Music` 그룹을 선택한다.
2. Inspector의 **Volume** 글자 위에서 우클릭하고 **Expose 'Volume (of Music)' to script**를 누른다.
3. Mixer 창 오른쪽 위 **Exposed Parameters** 목록을 열고, 생긴 이름을 더블클릭해 `MusicVolume`으로 바꾼다.
4. `Sfx`도 같은 방법으로 `SfxVolume`으로 노출한다.

Mixer의 음량은 0\~1이 아니라 **데시벨**(dB)입니다. 0dB이 원래 크기, -80dB이 거의 안 들림입니다. 사람의 귀는 소리 크기를 곱셈처럼 느끼기 때문에, 설정 슬라이더의 0\~1 값을 데시벨로 바꿀 때 **로그**를 씁니다. `Scripts/Audio`에 만듭니다.

```csharp
using Lantern.Core;
using UnityEngine;
using UnityEngine.Audio;

namespace Lantern.Audio
{
    /// <summary>GameSettings의 음량(0~1)을 Audio Mixer의 데시벨 값으로 바꿔 넣는다.</summary>
    public sealed class MixerVolumeApplier : MonoBehaviour
    {
        [SerializeField] AudioMixer mixer;

        void OnEnable() => GameSettings.Changed += Apply;

        void OnDisable() => GameSettings.Changed -= Apply;

        void Start() => Apply();

        void Apply()
        {
            mixer.SetFloat("MusicVolume", ToDecibel(GameSettings.MusicVolume));
            mixer.SetFloat("SfxVolume", ToDecibel(GameSettings.SfxVolume));
        }

        static float ToDecibel(float volume) => Mathf.Log10(Mathf.Max(volume, 0.0001f)) * 20f;
    }
}
```

#### 코드 해석

- `using UnityEngine.Audio;`: `AudioMixer`가 들어 있는 이름 공간입니다.
- `mixer.SetFloat("이름", 값)`: 노출한 이름으로 값을 바꿉니다. 이름이 틀리면 음량은 바뀌지 않고 Console에 `Exposed name does not exist`가 찍히므로, 위 3단계에서 바꾼 이름과 대소문자까지 똑같이 적습니다.
- `Mathf.Log10(음량) * 20f`: 0~1 음량을 데시벨로 바꾸는 식입니다. 1이면 0dB, 0.5면 약 -6dB, 0.1이면 -20dB, 0.0001이면 -80dB입니다.
- `Mathf.Max(volume, 0.0001f)`: 0의 로그는 계산할 수 없으므로 아주 작은 값으로 막습니다. 슬라이더를 0으로 내리면 -80dB이 되어 들리지 않습니다.
- 첫 `Apply()`를 `OnEnable`이 아니라 `Start`에서 부르는 이유: 씬이 열릴 때 Mixer는 처음 값으로 한 번 되돌아갑니다. `Awake`나 `OnEnable`에서 `SetFloat`으로 넣은 값은 이때 덮여 사라지므로, 저장된 음량은 `Start`에서 넣어야 적용됩니다.

빈 오브젝트 `Audio`를 만들어 이 스크립트를 붙이고 Mixer 칸에 `LanternMixer`를 넣습니다. 이제 AudioSource의 `volume`에는 설정 음량을 넣지 않습니다. 2D 과정의 `SoundManager`나 `Trap`처럼 `volume`에 `GameSettings` 값을 넣는 코드를 옮겨 왔다면 그 줄은 지웁니다. Mixer가 대신하므로 두 번 줄어들기 때문입니다.

아직 설정 화면이 없으므로, 음량이 바뀌는지는 시험 코드로 확인합니다. 아래를 잠깐 `MixerVolumeApplier`에 넣고 실행 중에 `-`와 `=` 키를 누릅니다. 파일 맨 위에 `using UnityEngine.InputSystem;`도 더합니다. 확인이 끝나면 지웁니다. 슬라이더로 바꾸는 설정 창은 Chapter 30에서 만듭니다.

```csharp
void Update()
{
    if (Keyboard.current.minusKey.wasPressedThisFrame)
        GameSettings.SfxVolume -= 0.1f;
    if (Keyboard.current.equalsKey.wasPressedThisFrame)
        GameSettings.SfxVolume += 0.1f;
}
```

### 23-7 사원 안의 울림

동굴이나 큰 석조 건물 안에서는 소리가 벽에 맞고 돌아와 울립니다. **Audio Reverb Zone**은 정해진 구역 안에 귀(AudioListener)가 들어오면 모든 소리에 울림을 더합니다.

1. 사원 안 가운데에 빈 오브젝트 `TempleReverb`를 만들고 `Audio Reverb Zone`을 붙인다.
2. **Reverb Preset**을 `Stone Corridor`나 `Cave`로 둔다.
3. **Min Distance**를 사원 안을 덮을 만큼(예: 12), **Max Distance**를 입구 밖까지(예: 18) 둔다. Min 안에서는 울림이 가득하고, Min과 Max 사이에서는 서서히 섞인다.

Chapter 15의 Local Volume처럼 **귀의 위치**로 판단합니다. 귀는 카메라에 있으므로, 카메라가 사원 안으로 들어와야 울립니다.

### 23-8 배경음과 환경음

배경음은 2D 과정처럼 Spatial Blend 0(2D)으로 틉니다. Lantern에는 `SoundManager`가 없으므로 빈 오브젝트 `Music`에 AudioSource를 붙이고, Loop와 Play On Awake를 켜고 Output을 `Music` 그룹으로 둡니다. 소리는 `LanternAssets/Music`의 `bgm_stage`를 넣습니다. 여기에 **환경음**을 더하면 장소의 느낌이 크게 살아납니다. 환경음 파일은 `LanternAssets/Ambience`에 있습니다. 둘 다 AudioSource를 붙이고 Loop와 Play On Awake를 켜고, Output을 `Ambience`로 둡니다.

| 소리 | 파일 | 놓는 곳 | 설정 |
|---|---|---|---|
| 숲의 바람과 새소리 | `amb_forest` | 씬 어디든 하나 | Spatial Blend 0 |
| 등불의 불꽃 | `amb_fire` | `LanternPost` 프리팹 안 | Spatial Blend 1, Doppler Level 0, Linear, Min 1, Max 8 |

등불의 불꽃을 Linear로 두는 이유는 등불이 여러 개이기 때문입니다. Logarithmic은 Max Distance 밖에서도 작은 소리가 계속 남아, 먼 등불의 불꽃까지 모두 겹쳐 들립니다. Linear는 Max Distance 밖에서 음량이 0이 됩니다. Unity는 들리지 않는 소리를 알아서 쉬게 하므로 크게 무겁지 않습니다.

### 23-9 따라하기 — 소리로 알아채는 숲

1. 23-3의 3D 설정으로 모험가와 해골에게 `FootstepAudio`와 `RandomClipPlayer`를 단다.
2. 발소리 이벤트를 `Play()`로 연결한다. 칼, 피격, 화염구, 골렘 주먹 소리도 같은 방법으로 붙인다.
3. `LanternMixer`에 `Music`, `Sfx`, `Ambience` 그룹을 만들고 모든 AudioSource의 Output을 정한다.
4. `MusicVolume`, `SfxVolume`을 노출하고 `MixerVolumeApplier`를 붙인다. 23-6의 시험 코드로 음량이 바뀌는지 확인한다.
5. 사원 안에 `TempleReverb`를 둔다.
6. `Music`에 배경음을 넣고, 숲 소리와 등불 불꽃 환경음을 놓는다.
7. 실행해 눈을 감고 해골이 어느 쪽에서 다가오는지 소리로 알 수 있는지, 사원 안에서 발소리가 울리는지 확인한다.

## 연습문제

### 1. 음량을 데시벨로

설정 음량 0.25를 데시벨로 바꾸면 대략 얼마인지 쓰세요. log10(0.25)는 약 -0.6입니다.

<details><summary>정답</summary>

`Mathf.Log10(0.25f) * 20f`이므로 -0.6 × 20 = 약 -12dB입니다.

</details>

### 2. 너무 짧은 Max Distance

발소리 AudioSource의 Volume Rolloff를 Linear, Min Distance 1, Max Distance 5로 두면 어떤 일이 생기는지 쓰세요. 귀는 카메라에 있고 모험가와 4미터 떨어져 있습니다.

<details><summary>정답</summary>

발밑에서 카메라까지 이미 4미터라, Linear로 (5 - 4) ÷ (5 - 1) = 4분의 1 크기까지 줄어 작게 들립니다. 카메라가 조금만 멀어지거나 위로 올라가 5미터를 넘으면 아예 들리지 않습니다.

</details>

### 3. 두 번 줄어드는 음량

효과음을 Mixer로 줄이게 바꾼 뒤에도 어떤 AudioSource의 `volume`에 `GameSettings.SfxVolume`을 넣는 코드가 남아 있으면 어떻게 되는지 쓰세요.

<details><summary>정답</summary>

설정 음량이 Mixer에서 한 번, AudioSource에서 또 한 번 곱해져 두 번 줄어듭니다. 설정이 0.5면 Mixer에서 0.5배, AudioSource에서 다시 0.5배가 되어 원래의 0.25배 크기로 들립니다.

</details>

---

[<< 이전 문서](./22-world-space-ui.md) / [다음 문서 >>](./24-optimization-build.md)

[상위 문서로 돌아가기](./README.md)
