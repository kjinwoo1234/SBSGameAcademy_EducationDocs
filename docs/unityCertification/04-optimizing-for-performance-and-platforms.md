# Domain 4: Optimizing for Performance and Platforms

Questions 35 to 44 of 60. Each question has one best answer. Unless a question says otherwise, assume Unity 2021 LTS and the Built-in Render Pipeline.

Exam objectives covered:

- 4.1 Evaluate errors and address performance issues using tools such as the Unity Profiler
- 4.2 Identify optimizations to address requirements for specific build platforms and/or hardware configurations
- 4.3 Identify methods for implementing GameObject instantiation, destruction, and management
- 4.4 Understand how Unity's canvas-based UI system works in relation to creating a performant UI layout

## Questions

### Question 35

A 2D platformer stutters briefly every few seconds on a mobile device. In the CPU Usage Profiler module, the slow frames contain a `GC.Collect` sample. In the Hierarchy view, `PlayerHud.Update` shows a nonzero value in the GC Alloc column on every frame. The coin and life counts change only a few times per minute.

```csharp
public class PlayerHud : MonoBehaviour
{
    [SerializeField] private Text coinLabel;
    [SerializeField] private Text lifeLabel;
    [SerializeField] private PlayerProgress progress;

    void Update()
    {
        coinLabel.text = "Coins: " + progress.Coins;
        lifeLabel.text = "Lives: " + progress.Lives;
    }
}
```

**Which change removes the cause of the spikes?**

A. Build both strings with `string.Format` instead of the `+` operator.

B. Create a `StringBuilder` in `Update` and use it to build both strings.

C. Call `System.GC.Collect()` at the end of `Update` so that each collection is small.

D. Rebuild a string only when its value differs from the last value displayed.

### Question 36

A mobile puzzle game runs smoothly in Play mode on the team's workstations. Testers report stutter during chain reactions on a mid-range Android phone. The Programmer wants to find out which code is responsible.

**Which approach gives the most reliable data about where the frame time goes on the phone?**

A. Profile Play mode in the Editor with Deep Profile enabled, so that every method call is timed.

B. Make a Development Build with Autoconnect Profiler enabled, and profile it while it runs on the phone.

C. Make a non-development build, run it on the phone, and attach the Editor's Profiler window to it.

D. Profile Play mode in the Editor while the Game view simulates the phone with the Device Simulator.

### Question 37

An architectural visualization application shows an office floor with about 3,000 chairs and desks that are built from a few meshes. The frame rate is low on the target laptop. In the CPU Usage Profiler module, script time is small and most of the main thread time is spent under `Camera.Render`. The Rendering Profiler module reports about 3,000 batches and almost as many SetPass calls, although the furniture was authored with only four materials.

**Which tool should the Programmer use next to find out why the furniture is not batched?**

A. The Memory Profiler package, to compare snapshots of the mesh and material memory.

B. Deep Profile in the CPU Usage module, to see every call made below `Camera.Render`.

C. The Frame Debugger, to step through the draw calls and read why each one starts a new batch.

D. The Overdraw draw mode in the Scene view, to see where the furniture covers other objects.

### Question 38

A casual word game for Android is rejected when it is uploaded to the store. The store reports that the app contains native code but does not support 64-bit devices. In the Player settings, Scripting Backend is set to Mono. Under Target Architectures, ARMv7 is enabled and ARM64 is greyed out.

**What should the Programmer change so that the build is accepted?**

A. Set Scripting Backend to IL2CPP, and enable ARM64 under Target Architectures.

B. Keep Mono, and raise Target API Level to the highest installed Android SDK version.

C. Keep Mono, and change Api Compatibility Level from .NET Standard 2.1 to .NET Framework.

D. Set Scripting Backend to IL2CPP, and set C++ Compiler Configuration to Master.

### Question 39

An RPG for iOS loads its item definitions from JSON files. A third-party JSON library creates the item objects through reflection. Nothing else in the project calls the constructors or the property setters of the item classes. Loading works in the Editor. In the IL2CPP player build, which has Managed Stripping Level set to High to reduce the build size, loading throws a `MissingMethodException` that reports a missing default constructor on an item class.

**How should the Programmer fix the error and keep the small build size?**

A. Set C++ Compiler Configuration to Debug so that unused code is not optimized away.

B. Change Api Compatibility Level to .NET Framework so that the full reflection API is included.

C. Enable Development Build so that the managed code stripping step is skipped.

D. Add a `link.xml` file that lists the item classes, or mark them with the `[Preserve]` attribute.

### Question 40

In an arcade shooter, the player's ship and the enemies fire several hundred bullets per second in total. The Profiler shows a high cost for `Instantiate` and `Destroy`, managed allocations on every frame, and regular garbage collection spikes.

```csharp
public class Weapon : MonoBehaviour
{
    [SerializeField] private Bullet bulletPrefab;
    [SerializeField] private Transform muzzle;

    public void Fire()
    {
        Bullet bullet = Instantiate(bulletPrefab, muzzle.position, muzzle.rotation);
        Destroy(bullet.gameObject, 2f);
    }
}
```

**Which change is the most effective way to remove these costs?**

A. Remove the timed `Destroy`, and have each bullet destroy itself in `OnBecameInvisible`.

B. Keep bullets in a pool: deactivate a bullet instead of destroying it, and reuse it for the next shot.

C. Call `Resources.UnloadUnusedAssets` after each wave so that destroyed bullets are released sooner.

D. Build each bullet with `new GameObject` and `AddComponent` calls instead of from a prefab.

### Question 41

A card game rebuilds the view of the player's hand at the start of each turn:

```csharp
public class HandView : MonoBehaviour
{
    [SerializeField] private Transform handArea;
    [SerializeField] private GameObject cardPrefab;

    public void Rebuild(int cardCount)
    {
        foreach (Transform card in handArea)
        {
            Destroy(card.gameObject);
        }

        for (int i = 0; i < cardCount; i++)
        {
            Instantiate(cardPrefab, handArea);
        }

        Debug.Log(handArea.childCount);
    }
}
```

`Rebuild(3)` is called from a button's click handler while `handArea` has 5 children.

**What does `Rebuild` print to the Console?**

A. 8, because `Destroy` is deferred and the 5 old cards are still children when the count is read.

B. 3, because `Destroy` removes each old card from the hierarchy before the next statement runs.

C. 5, because destroying a child inside the `foreach` loop makes the loop skip every second child.

D. Nothing, because changing the children during the `foreach` loop throws an `InvalidOperationException`.

### Question 42

A naval combat game draws a blip on a radar for every enemy ship. Enemy ships are spawned and removed throughout a battle, and there can be 300 of them at once. Each ship has an `Enemy` component. The Profiler shows that `EnemyRadar.Update` is the most expensive script in the game and that it allocates memory on every frame.

```csharp
public class EnemyRadar : MonoBehaviour
{
    void Update()
    {
        GameObject[] enemies = GameObject.FindGameObjectsWithTag("Enemy");
        foreach (GameObject enemy in enemies)
        {
            DrawBlip(enemy.transform.position);
        }
    }

    void DrawBlip(Vector3 worldPosition)
    {
        // place a blip on the radar
    }
}
```

**Which change gives the radar an always-current list of enemies at the lowest cost?**

A. Replace the call with `FindObjectsOfType<Enemy>()`, and read the positions from the components.

B. Call `FindGameObjectsWithTag` once in `Start`, and store the array in a field that `Update` reads.

C. Run the search from a coroutine every 0.5 seconds, and store the result in a field that `Update` reads.

D. Have each `Enemy` add itself to a shared list in `OnEnable` and remove itself from it in `OnDisable`.

### Question 43

The HUD of a racing game is a single Canvas. It holds about 200 elements that never change during a race, such as frames, icons, and labels. It also holds a lap timer and a speed readout, which are Text components that change every frame. The CPU Usage Profiler shows that the UI system spends time on rebuilding the batches of the whole HUD every frame.

**Which change reduces this cost the most?**

A. Mark the unchanging HUD GameObjects as Batching Static so that their geometry is combined once.

B. Move the lap timer and the speed readout to a separate Canvas or to a nested Canvas of their own.

C. Change the Canvas Render Mode to Screen Space - Camera so that the HUD is batched with the scene.

D. Replace each Text with one Image per digit, and swap the digit sprites when the value changes.

### Question 44

The shop screen of a mobile farming game is a Scroll Rect that contains several hundred Image and Text elements. Most of them are decorative: backgrounds, icons, price labels, and dividers. Only the Buy buttons and the scroll area react to touch. Every element was created with its default settings. While a finger is on the screen, the CPU Usage Profiler shows a high cost under `EventSystem.Update`, most of it inside `GraphicRaycaster.Raycast`.

**Which change reduces this cost without changing how the screen behaves?**

A. Remove the Graphic Raycaster component from the Canvas that holds the shop screen.

B. Pack the sprites that the decorative Images use into a single Sprite Atlas.

C. Disable Raycast Target on every Image and Text that does not need to receive input.

D. Add a Canvas Group to the root of the screen, and disable its Interactable option.

## Answers and Explanations

| Question | Answer | Objective |
|---|---|---|
| 35 | D | 4.1 |
| 36 | B | 4.1 |
| 37 | C | 4.1 |
| 38 | A | 4.2 |
| 39 | D | 4.2 |
| 40 | B | 4.3 |
| 41 | A | 4.3 |
| 42 | D | 4.3 |
| 43 | B | 4.4 |
| 44 | C | 4.4 |

### Explanation 35

**Answer: D.** Each concatenation converts a number to text and creates a new string on the managed heap, even when the value is the same as in the last frame. The unused strings pile up until the garbage collector runs, which is the `GC.Collect` sample. Building a string only when the value changes reduces the allocations from two per frame to a few per minute.

- A still creates a new string on every call, and it also boxes the integer argument.
- B adds a `StringBuilder` allocation on every frame, and `ToString` still creates a new string.
- C forces a full collection on every frame, which costs far more than the spikes. The strings are still allocated.

### Explanation 36

**Answer: B.** Performance must be measured on the target hardware. A Development Build includes the profiling instrumentation, and Autoconnect Profiler makes the player connect to the Editor's Profiler window when it starts. The data then describes the phone's CPU, GPU, and memory, without the overhead of the Editor.

- A measures the workstation and the Editor. Deep Profile also adds heavy overhead to every method call, so it is a way to narrow down a known hot spot, not a way to measure real cost.
- C does not work, because the Profiler can connect only to a player that was built with Development Build enabled.
- D simulates the screen shape, resolution, and device information of the phone. The code still runs on the workstation's hardware inside the Editor.

### Explanation 37

**Answer: C.** The Frame Debugger lists every draw call of a frame in order. When a draw call is selected, it shows the mesh, material, and shader properties that were used and the reason why the call could not be batched with the previous one. That reason would show, for example, that the objects use separate material instances.

- A reports what is in memory. It can show duplicated materials, but it does not explain why a draw call was not batched.
- B instruments managed code. Batching happens in native engine code, so Deep Profile adds overhead without adding the missing information.
- D shows where pixels are drawn more than once. Overdraw is a fill-rate problem and is not related to the batch count.

### Explanation 38

**Answer: A.** In Unity 2021 LTS, the Mono scripting backend for Android can build only 32-bit ARMv7 libraries, which is why ARM64 is greyed out. IL2CPP converts the managed code to C++ and compiles it for each selected architecture, so ARM64 becomes available.

- B sets which Android version the app targets. It has no effect on the CPU architecture of the native libraries.
- C selects which .NET API surface the scripts compile against, not the architecture of the build.
- D chooses the right backend but only changes how the C++ code is optimized. The build still contains ARMv7 libraries only.

### Explanation 39

**Answer: D.** Managed code stripping removes code that static analysis cannot reach. Members that are used only through reflection look unused, so at the High level the linker removes them. A `link.xml` file or the `[Preserve]` attribute tells the linker to keep those types and members, while the rest of the project is still stripped.

- A affects how the generated C++ code is compiled. The constructors were already removed from the managed assemblies before that step.
- B changes the available .NET API surface. It does not stop the linker from removing the project's own unreferenced members.
- C does not skip stripping. The Managed Stripping Level setting applies to development builds as well.

### Explanation 40

**Answer: B.** A pool creates the bullets once, so `Instantiate` and `Destroy` are no longer called during play and no new objects become garbage. Deactivating and reactivating an existing instance is much cheaper than creating one. Unity 2021 includes `UnityEngine.Pool.ObjectPool<T>` for this pattern.

- A only changes the moment at which a bullet is destroyed. Every shot still instantiates and destroys an object.
- C searches all loaded assets for unused ones, which is slow and causes its own hitch. It does not reduce the number of objects that are created.
- D still creates and destroys a GameObject for every shot, and building it component by component is slower than cloning a prefab.

### Explanation 41

**Answer: A.** `Destroy` only marks an object for destruction. Unity removes it after the current Update loop has finished, before rendering. Until then the old cards remain children of `handArea`, so the count is 5 old cards plus 3 new cards. `DestroyImmediate` would remove them at once, but it is intended for Editor code and should not be used in gameplay code.

- B describes `DestroyImmediate`. With `Destroy`, the objects are still in the hierarchy on the next statement.
- C would apply only if the children were removed during the loop. Nothing is removed while the loop runs, so all 5 children are visited.
- D is wrong for the same reason: the children are not changed during the loop, and the enumerator of `Transform` does not throw this exception.

### Explanation 42

**Answer: D.** The search is replaced by a list that the enemies maintain themselves. Adding and removing an entry happens only when an enemy is enabled or disabled, and iterating the list allocates nothing. `OnDisable` also runs when an object is destroyed, so the list never contains a removed enemy.

- A is slower than the tag search and also allocates a new array on every call.
- B misses every enemy that spawns after `Start`, and the array keeps references to enemies that were destroyed.
- C still searches the scene and allocates, and for up to half a second the result can miss new enemies or contain destroyed ones.

### Explanation 43

**Answer: B.** When any element on a Canvas changes, Unity rebuilds the batches of that whole Canvas. A Canvas, including a nested one, is batched separately from its parent, so the two changing elements no longer force the 200 unchanging elements to be processed again every frame.

- A has no effect, because static batching applies to Mesh Renderers and not to the UI system.
- C changes how the HUD is positioned and rendered. The HUD is not batched with scene geometry, and the Canvas is still rebuilt on every change.
- D still changes elements on the same Canvas every frame, and it adds more elements to that Canvas.

### Explanation 44

**Answer: C.** For every pointer event, the Graphic Raycaster tests all graphics on its Canvas that have Raycast Target enabled. The option is enabled by default on Image and Text components, so hundreds of decorative elements are tested for no reason. Disabling it removes them from the test and leaves the buttons and the scroll area working.

- A removes the cost, but the buttons and the Scroll Rect on that Canvas no longer receive any input.
- B can reduce the number of draw calls. It does not change how many graphics are tested by the raycaster.
- D disables the Buy buttons, and the graphics are still tested because raycast blocking is a separate option.

---

[<< 이전 문서](./03-developing-application-systems.md) / [다음 문서 >>](./05-professional-software-development-teams.md)

[상위 문서로 돌아가기](./README.md)
