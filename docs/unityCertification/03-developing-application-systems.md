# Domain 3: Developing Application Systems

Questions 25 to 34 of 60. Each question has one best answer. Unless a question says otherwise, assume Unity 2021 LTS and the Built-in Render Pipeline.

Exam objectives covered:

- 3.1 Interpret and analyze scripts for application interface flow such as menu systems, UI navigation, and application settings
- 3.2 Interpret scripts that allow for user-controlled customization in applications such as configurators
- 3.3 Analyze and interpret scripts for saving and retrieving application and user data
- 3.4 Understand how scripts can be used for working with audio and art assets

## Questions

### Question 25

A racing game has a pause menu that fades in over 0.25 seconds. In the Inspector, the panel's CanvasGroup starts with Alpha 0 and Interactable disabled. `Pause` is called from an input script, and the `PauseMenu` component is on a GameObject that stays active:

```csharp
public class PauseMenu : MonoBehaviour
{
    [SerializeField] private CanvasGroup panel;
    [SerializeField] private float fadeTime = 0.25f;

    public void Pause()
    {
        Time.timeScale = 0f;
        panel.gameObject.SetActive(true);
        StartCoroutine(FadeIn());
    }

    private IEnumerator FadeIn()
    {
        float t = 0f;
        while (t < fadeTime)
        {
            t += Time.deltaTime;
            panel.alpha = t / fadeTime;
            yield return null;
        }
        panel.alpha = 1f;
        panel.interactable = true;
    }
}
```

When the player pauses, the race freezes as intended, but the panel never becomes fully visible and its buttons never become clickable.

**Which change makes the menu fade in while the game stays paused?**

A. Replace the `while` loop with `yield return new WaitForSeconds(fadeTime);`.

B. Replace `Time.deltaTime` with `Time.unscaledDeltaTime` in the loop.

C. Move the fade into `FixedUpdate`, and advance `t` by `Time.fixedDeltaTime`.

D. Set `Time.timeScale = 0f` after the `StartCoroutine` call instead of before it.

### Question 26

A console RPG has a main menu and an options panel on the same canvas. The scene has one EventSystem, and the main menu's Play button is assigned to its First Selected field. All buttons use Automatic navigation. The Options button in the main menu calls `Open`, and a Back button in the options panel calls `Close`:

```csharp
public class OptionsPanel : MonoBehaviour
{
    [SerializeField] private GameObject mainMenu;
    [SerializeField] private GameObject firstControl;

    public void Open()
    {
        mainMenu.SetActive(false);
        gameObject.SetActive(true);
    }

    public void Close()
    {
        gameObject.SetActive(false);
        mainMenu.SetActive(true);
    }
}
```

With a mouse, both screens work. With a gamepad, the player can move through the main menu and press the Options button, but in the options panel the stick and the Submit button do nothing.

**Which change makes both screens usable with a gamepad?**

A. Set the Navigation mode of every button on both screens to Explicit, and assign each button's up, down, left, and right targets by hand.

B. Assign `firstControl` to the First Selected field of the EventSystem instead of the Play button, and leave the script unchanged.

C. In `Open` and in `Close`, set `EventSystem.current.sendNavigationEvents` to `true` after the two `SetActive` calls.

D. In `Open`, store `EventSystem.current.currentSelectedGameObject` and select `firstControl` with `SetSelectedGameObject`. In `Close`, select the stored object again.

### Question 27

An open-world adventure game shows a loading screen between regions. The design is: the bar fills, a "Press any key" prompt appears, and the new scene is shown only after a key press. `Load` is started with `StartCoroutine`:

```csharp
public class LoadingScreen : MonoBehaviour
{
    [SerializeField] private Slider progressBar;
    [SerializeField] private GameObject continuePrompt;

    public IEnumerator Load(string sceneName)
    {
        AsyncOperation op = SceneManager.LoadSceneAsync(sceneName);
        op.allowSceneActivation = false;

        while (!op.isDone)
        {
            progressBar.value = op.progress;
            yield return null;
        }

        continuePrompt.SetActive(true);
        yield return new WaitUntil(() => Input.anyKeyDown);
        op.allowSceneActivation = true;
    }
}
```

In testing, the bar stops at 90 percent and the prompt never appears.

**Which change makes the loading screen work as designed?**

A. Change the loop condition to `op.progress < 0.9f`, and scale the bar so that 0.9 is shown as full.

B. Move the line `op.allowSceneActivation = false;` so that it runs after the `while` loop has finished.

C. Pass `LoadSceneMode.Additive` as the second argument of `LoadSceneAsync`, and unload the old scene afterward.

D. Replace the `while` loop with `yield return op;`, and set the bar to 1 on the next line.

### Question 28

A furniture showroom application lets a customer tap one piece of furniture and pick a fabric color. A sofa and two armchairs in the scene all use the same material asset, `Fabric`.

```csharp
public class PartPainter : MonoBehaviour
{
    public void ApplyColor(Renderer selectedPart, Color color)
    {
        selectedPart.sharedMaterial.color = color;
    }
}
```

When the customer recolors one armchair, the sofa and the other armchair change as well. After a test in the Editor, the `Fabric` asset still has the new color when Play mode ends.

**Which change makes `ApplyColor` affect only the selected piece and leave the asset unchanged?**

A. Add `selectedPart.sharedMaterial.enableInstancing = false;` before the assignment.

B. Keep the assignment, and restore the original color of `selectedPart.sharedMaterial` in `OnApplicationQuit`.

C. Replace the assignment with `selectedPart.material.color = color;`.

D. Replace the assignment with `selectedPart.sharedMaterial.SetColor("_Color", color);`.

### Question 29

A car configurator builds one button for each paint option when the paint screen opens:

```csharp
public class ColorMenu : MonoBehaviour
{
    [SerializeField] private Button buttonPrefab;
    [SerializeField] private Transform container;
    [SerializeField] private Color[] options;
    [SerializeField] private Renderer carBody;

    void Start()
    {
        for (int i = 0; i < options.Length; i++)
        {
            Button button = Instantiate(buttonPrefab, container);
            button.image.color = options[i];
            button.onClick.AddListener(() => Apply(options[i]));
        }
    }

    void Apply(Color color)
    {
        carBody.material.color = color;
    }
}
```

Each button is tinted with the correct color. Clicking any of the buttons throws an `IndexOutOfRangeException` inside the lambda.

**Which change fixes the buttons?**

A. Inside the loop, copy `i` to a new local variable, and use that variable in the lambda.

B. Change the loop condition to `i < options.Length - 1` so that `i` never goes past the last index.

C. Call `button.onClick.RemoveAllListeners()` on each new button before the `AddListener` call.

D. Declare `i` as a private field of `ColorMenu` instead of declaring it in the `for` statement.

### Question 30

A mobile city-building game for Android and iOS has two kinds of data to keep between sessions. The options screen stores music volume, sound volume, and language. Each of three save slots stores the player's resources, a list of placed buildings of variable length, and the state of about 200 research items.

**Which storage plan is the most appropriate for both kinds of data?**

A. Store the options in `PlayerPrefs`, and write each save slot as a serialized file under `Application.streamingAssetsPath`.

B. Write the options and each save slot as serialized files in a `Saves` folder under `Application.dataPath`.

C. Store the options in `PlayerPrefs`, and write each save slot as a serialized file under `Application.persistentDataPath`.

D. Keep the options and the save slots in fields of a ScriptableObject asset that the first scene references.

### Question 31

A farming simulation saves the game with `JsonUtility`. After loading a save, players report that part of their progress is missing.

```csharp
[System.Serializable]
public class ItemStack
{
    public string id;
    public int count;
}

[System.Serializable]
public class SaveData
{
    public int level;
    public List<ItemStack> items = new List<ItemStack>();
    public Dictionary<string, int> questStates = new Dictionary<string, int>();
    public float PlayTime { get; set; }
    private int gold;
    [SerializeField] private string checkpoint;
}

// in the save system
string json = JsonUtility.ToJson(saveData);
File.WriteAllText(path, json);
```

**Which members of `SaveData` are written to the JSON string?**

A. `level`, `items`, `questStates`, and `PlayTime`

B. `level`, `items`, `questStates`, and `checkpoint`

C. `level` and `items` only

D. `level`, `items`, and `checkpoint`

### Question 32

A casual puzzle game for Android and iOS saves progress with this script on a GameObject that exists for the whole session:

```csharp
public class AutoSave : MonoBehaviour
{
    [SerializeField] private SaveSystem saveSystem;

    void OnApplicationQuit()
    {
        saveSystem.WriteToDisk();
    }
}
```

In the Editor, progress is always saved when Play mode ends. On devices, players who switch to another app and come back later often find that the game starts again from an older state.

**Which change makes saving reliable on mobile devices?**

A. Move the `WriteToDisk` call to `OnDestroy`, and call `DontDestroyOnLoad(gameObject)` in `Awake`.

B. Also call `WriteToDisk` in `OnApplicationPause` when its `pauseStatus` argument is `true`.

C. Also call `WriteToDisk` in `OnApplicationFocus` when its `hasFocus` argument is `true`.

D. Enable Run In Background in Player Settings so that `OnApplicationQuit` can run while the game is hidden.

### Question 33

A rhythm game has a music volume slider on its settings screen. The Volume of the mixer's Music group is exposed as `MusicVolume`. The slider has a Min Value of 0 and a Max Value of 1.

```csharp
public class VolumeSetting : MonoBehaviour
{
    [SerializeField] private AudioMixer mixer;
    [SerializeField] private Slider slider;

    void Start()
    {
        slider.onValueChanged.AddListener(SetVolume);
    }

    void SetVolume(float value)
    {
        mixer.SetFloat("MusicVolume", value);
    }
}
```

The design requires that the slider changes only the music, that 1 is full volume (0 dB), that 0.5 is half the amplitude (about -6 dB), and that 0 is silent (-80 dB). In testing, the music stays at about full volume at every slider position.

**Which statement should replace the line in `SetVolume`?**

A. `mixer.SetFloat("MusicVolume", Mathf.Lerp(-80f, 0f, Mathf.Clamp01(value)));`

B. `mixer.SetFloat("MusicVolume", Mathf.Log10(value) * 20f);`

C. `mixer.SetFloat("MusicVolume", Mathf.Log10(Mathf.Max(value, 0.0001f)) * 20f);`

D. `AudioListener.volume = Mathf.Clamp01(value);`

### Question 34

An AR shopping application has a catalog of 400 furniture items. Each item is a prefab with a detailed mesh and large textures. A customer places at most three items in the room at a time. The requirements are: only the placed items use memory, the memory is freed when an item is removed, and new items can be published after release without a new build of the application.

**Which approach meets all three requirements?**

A. Mark each item prefab as Addressable, load it with `Addressables.LoadAssetAsync<GameObject>` when it is selected, and pass the handle to `Addressables.Release` when the item is removed.

B. Reference every item prefab from a serialized array on a catalog object in the scene, instantiate the selected prefab, and call `Destroy` on the instance when the item is removed.

C. Put every item prefab in a `Resources` folder, load the selected prefab with `Resources.Load<GameObject>`, and call `Resources.UnloadUnusedAssets` when the item is removed.

D. Put each item in its own scene in Build Settings, load the selected scene with `SceneManager.LoadSceneAsync` in Additive mode, and unload the scene when the item is removed.

## Answers and Explanations

| Question | Answer | Objective |
|---|---|---|
| 25 | B | 3.1 |
| 26 | D | 3.1 |
| 27 | A | 3.1 |
| 28 | C | 3.2 |
| 29 | A | 3.2 |
| 30 | C | 3.3 |
| 31 | D | 3.3 |
| 32 | B | 3.3 |
| 33 | C | 3.4 |
| 34 | A | 3.4 |

### Explanation 25

**Answer: B.** While `Time.timeScale` is 0, `Time.deltaTime` is 0 in every frame, so `t` stops growing and the loop never ends. The coroutine itself keeps running, because `yield return null` resumes on every rendered frame. `Time.unscaledDeltaTime` is not affected by the time scale.

- A never resumes. `WaitForSeconds` counts scaled time, so it would need to be `WaitForSecondsRealtime`.
- C stops the fade completely. `FixedUpdate` is not called while the time scale is 0.
- D only changes the order of two statements in the same frame. In every later frame `Time.deltaTime` is still 0.

### Explanation 26

**Answer: D.** The EventSystem sends move and submit events to the currently selected GameObject. `Open` deactivates the main menu, which held the selected Options button, and nothing in the options panel is selected, so no active control receives the events. Selecting a control when a panel opens, and restoring the earlier selection when it closes, gives the gamepad a starting point on each screen.

- A only defines where the selection moves from the current control. With no active control selected, there is nothing to move from.
- B does not help, because First Selected is applied when the EventSystem starts, not each time a panel opens. The main menu would also lose its starting selection.
- C sets a value that is already `true` by default. The events are sent, but their target is inactive.

### Explanation 27

**Answer: A.** While `allowSceneActivation` is `false`, Unity loads the scene but does not activate it. `progress` stops at 0.9 and `isDone` stays `false` until activation is allowed, so the original loop can never end. Reaching 0.9 is the signal that loading has finished and only activation remains.

- B lets the scene activate as soon as it has loaded, so the scene changes before the prompt is shown.
- C changes whether the old scene is kept. `progress` still stops at 0.9 while activation is not allowed.
- D waits until `isDone` is `true`, which is the same condition as the original loop.

### Explanation 28

**Answer: C.** `sharedMaterial` returns the material asset itself, so the script changes the one object that all three renderers reference, and in the Editor that change stays in the asset. The first access to `material` creates a copy that belongs to that renderer only, and the color is set on the copy. The application is responsible for destroying such copies when they are no longer needed.

- A controls GPU instancing of draw calls. It does not give the renderer its own material, and the added line also writes to the shared asset.
- B removes the leftover color from the asset, but all three pieces still change together while the application runs.
- D writes the same property of the same shared material as the original line.

### Explanation 29

**Answer: A.** A lambda captures the variable, not the value that the variable had when the lambda was created. All of the lambdas share the single loop variable `i`, and when a button is clicked the loop has finished and `i` equals `options.Length`. A variable declared inside the loop body is a new variable in each iteration, so each lambda keeps its own index.

- B removes the exception, but every button then applies the last color and the last option gets no button.
- C has no effect. The new button has only this listener, and the captured variable is the same.
- D still gives every lambda one shared variable.

### Explanation 30

**Answer: C.** `PlayerPrefs` is a key and value store that is meant for a few small settings. `Application.persistentDataPath` is a folder that the application can write to on every platform and that is kept between sessions, so it suits structured data that is serialized to one file per slot.

- A fails on devices. StreamingAssets is shipped inside the build and is read-only there, and on Android it is inside the APK file.
- B works in the Editor, where the path is the project's Assets folder. On devices it points to the installed application's data, which is not a writable save location.
- D loses the data. In a build, run-time changes to a ScriptableObject asset exist only in memory and are gone when the application closes.

### Explanation 31

**Answer: D.** `JsonUtility` follows the rules of Unity's own serializer. It writes public fields and private fields that are marked with `[SerializeField]`, as long as the field type is supported. `List<ItemStack>` is supported because `ItemStack` is marked with `[System.Serializable]`.

- A includes `PlayTime` and `questStates`. Properties are not serialized, and `Dictionary` is not a supported type.
- B includes `questStates`. A dictionary must be saved in another form, such as a list of key and value pairs.
- C leaves out `checkpoint`. A private field is serialized when it has `[SerializeField]`.

### Explanation 32

**Answer: B.** When the player leaves a mobile app, the operating system suspends it and can later end the suspended process without notifying it, so `OnApplicationQuit` is not called. `OnApplicationPause(true)` is the message the game can rely on before it is suspended. Saving at checkpoints as well limits the loss if the application crashes.

- A has the same problem. `OnDestroy` is not called when the operating system ends a suspended process.
- C saves when the application gains focus, which is after the player has come back. If the process was ended, that message never arrives.
- D has no effect on Android and iOS, where a hidden application is suspended regardless of this setting.

### Explanation 33

**Answer: C.** An exposed Volume parameter is an attenuation in decibels, from -80 to +20, not a factor from 0 to 1. The original code sets it between 0 dB and 1 dB, which is full volume or slightly more. A linear amplitude is converted with 20 times its base-10 logarithm: 1 gives 0 dB, 0.5 gives about -6 dB, and the clamp to 0.0001 gives -80 dB at the bottom of the slider.

- A maps the slider linearly onto decibels. At 0.5 the result is -40 dB, which is 1 percent of the amplitude.
- B fails at the bottom of the slider. `Mathf.Log10(0f)` is negative infinity, which is not a valid value for the parameter.
- D scales everything the AudioListener hears, including sound effects, not only the Music group.

### Explanation 34

**Answer: A.** Addressable assets are built into content that is separate from the scenes and can be hosted on a server. `LoadAssetAsync` loads an asset and its dependencies only when it is requested, and `Release` lowers the reference count so that the content can be unloaded when nothing else uses it. A content update can add items without a new build of the application.

- B makes every prefab, with its mesh and textures, a dependency of the scene, so all 400 items are loaded with the scene. Destroying an instance does not unload them.
- C loads on demand, but everything in a `Resources` folder is always part of the player build, so new items require a new build.
- D also frees memory on unload, but scenes in Build Settings are part of the player build, so new items require a new build.

---

[<< 이전 문서](./02-working-in-the-art-pipeline.md) / [다음 문서 >>](./04-optimizing-for-performance-and-platforms.md)

[상위 문서로 돌아가기](./README.md)
