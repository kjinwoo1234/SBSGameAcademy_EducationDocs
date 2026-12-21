# Domain 5: Engaging in Professional Software Development Teams

Questions 45 to 52 of 60. Each question has one best answer. Unless a question says otherwise, assume Unity 2021 LTS and the Built-in Render Pipeline.

Exam objectives covered:

- 5.1 Understand strategies for parallel development within a team
- 5.2 Demonstrate knowledge of developer testing and its impact on the software development process
- 5.3 Recognize techniques for structuring scripts for modularity, readability, and reusability

## Questions

### Question 45

An open-world RPG keeps its whole map in one scene file. Two level designers, a lighting artist, and a Programmer who places quest triggers all change this scene every day. The project uses Git with text serialization. Merge conflicts in the scene file happen several times a week, and resolving them often breaks object references.

**Which change to the project structure best reduces these conflicts?**

A. Split the world into several scenes by region and by discipline, and load them additively at run time.

B. Set Asset Serialization Mode to Force Binary so that the scene file is smaller and is saved faster.

C. Move all the scene content into one prefab so that the team edits the prefab instead of the scene.

D. Give each person a long-lived branch for scene work, and merge all the branches at the end of each sprint.

### Question 46

A small team starts using Git for an architectural visualization project. A Programmer writes `RoomLabel.cs`, adds it to a prefab, and pushes both files. The prefab works on the Programmer's machine. After a teammate pulls, the same prefab shows a missing script where the `RoomLabel` component should be. The script file is present in the teammate's project and compiles without errors. The repository's ignore file contains these lines:

```
Library/
Temp/
*.meta
```

**What should the team change so that the reference survives a pull?**

A. Remove the `Library/` line, and commit the `Library` folder so that every machine shares the same import results.

B. Set Asset Serialization Mode to Force Binary so that references are stored in the same format on every machine.

C. Remove the `*.meta` line, and commit every `.meta` file together with the asset that it belongs to.

D. Ask each teammate to delete the `Library` folder after every pull so that Unity imports all the assets again.

### Question 47

On a racing game, a 3D artist and a technical artist both change `SportsCar.fbx` on the same day. The first one pushes. When the second one pulls, Git reports a conflict in the file, and the only choice is to keep one version and throw the other away. A full day of work is lost. The team uses Git with Git LFS for models, textures, and audio.

**Which process best prevents this kind of loss?**

A. Set Asset Serialization Mode to Force Text so that Git can merge the two versions of the model line by line.

B. Configure UnityYAMLMerge as the merge tool for model, texture, and audio files in the repository settings.

C. Have both artists pull with rebase instead of merge so that their commits are applied one after the other.

D. Mark these file types as lockable, and have each person lock a file before editing it and unlock it after pushing.

### Question 48

A match-3 puzzle game has a `ScoreCalculator` class. It is a plain C# class that takes the number of matched tiles and the current combo count, and returns the score for a move. It does not use MonoBehaviour, scenes, or time. The Programmer wants tests for it that run quickly on every commit.

**Which kind of Unity Test Framework test fits this class best, and why?**

A. A Play Mode test, because NUnit assertions are evaluated only while the game loop is running.

B. An Edit Mode test, because the logic does not need the game loop and the test runs without entering Play mode.

C. A Play Mode test, because scripts under the `Assets` folder can be referenced only from a Play Mode test assembly.

D. An Edit Mode test, because Edit Mode tests are also run in a player build to verify the logic on the target device.

### Question 49

A VR warehouse training application has this test in a Play Mode test assembly:

```csharp
public class CrateTests
{
    [Test]
    public void Crate_Falls_WhenReleased()
    {
        var crate = new GameObject("Crate");
        crate.transform.position = new Vector3(0f, 10f, 0f);
        crate.AddComponent<Rigidbody>();

        float startY = crate.transform.position.y;

        // let the physics simulation run here

        Assert.Less(crate.transform.position.y, startY);
    }
}
```

The test always fails because the crate's position has not changed when the assertion runs.

**Which change makes the test wait for the physics simulation correctly?**

A. Replace the comment with `System.Threading.Thread.Sleep(1000);` so that the simulation has one second to run.

B. Keep `[Test]`, change the return type to `IEnumerator`, and replace the comment with `yield return null;`.

C. Use `[UnityTest]`, return `IEnumerator`, and yield `new WaitForFixedUpdate()` in a loop where the comment is.

D. Replace the comment with `Physics.SyncTransforms();` so that the Transform is updated from the Rigidbody.

### Question 50

An AR maintenance guide shows a hint when the user spends too long on a step. The team runs its tests on every commit in continuous integration. The tests for this class are slow and sometimes fail for no clear reason, because each one has to enter Play mode, create the `GameManager` singleton, and wait for real time to pass.

```csharp
public class StepTimer
{
    private readonly float startTime;

    public StepTimer()
    {
        startTime = Time.time;
    }

    public bool HasTimedOut()
    {
        float limit = GameManager.Instance.Settings.stepTimeLimit;
        return Time.time - startTime > limit;
    }
}
```

**Which change best allows this logic to be covered by fast and reliable tests?**

A. Pass the time source and the time limit into the class through its constructor, and use fake values in the tests.

B. Convert `StepTimer` to a static class so that the tests can call it without creating an instance or a scene.

C. Set `Time.timeScale` to a high value at the start of each test so that the time limit is reached sooner.

D. Remove these tests from continuous integration, and run them by hand on a device before each release.

### Question 51

A top-down shooter has this weapon script. Designers add a new kind of damageable object almost every sprint, and each one requires another branch in `Weapon`, in `Grenade`, and in `SpikeTrap`.

```csharp
public class Weapon : MonoBehaviour
{
    [SerializeField] private int damage = 10;

    public void OnHit(Collider hit)
    {
        Enemy enemy = hit.GetComponent<Enemy>();
        Crate crate = hit.GetComponent<Crate>();
        Turret turret = hit.GetComponent<Turret>();

        if (enemy != null)
        {
            enemy.health -= damage;
        }
        else if (crate != null)
        {
            crate.Break();
        }
        else if (turret != null)
        {
            turret.armor -= damage;
        }
    }
}
```

**Which refactoring best lets the team add new damageable objects without changing the scripts that deal damage?**

A. Give each damageable object a tag, and replace the `GetComponent` calls with a `switch` statement on `hit.tag`.

B. Move the `if` chain into a static `DamageUtility` class that `Weapon`, `Grenade`, and `SpikeTrap` all call.

C. Store the result of the three `GetComponent` calls in a dictionary keyed by collider so that each lookup runs once.

D. Define an `IDamageable` interface that each type implements, and call it through `hit.GetComponent<IDamageable>()`.

### Question 52

A mobile casual game has grown to about 1,500 scripts in the `Assets` folder. The project has no Assembly Definition files. After any small change to one gameplay script, the Editor takes about 40 seconds to compile before the Programmer can continue. The team also wants its test assemblies to reference only the gameplay code that they test.

**Which change best reduces the compile time after a small change to one feature?**

A. Disable Reload Domain in the Enter Play Mode Settings so that the scripts are not reloaded after each change.

B. Add Assembly Definition files that split the code into assemblies by feature, with explicit references between them.

C. Change the Scripting Backend from Mono to IL2CPP so that the scripts are compiled ahead of time to native code.

D. Turn off Auto Refresh in the Preferences, and refresh the Asset Database by hand after a group of changes.

## Answers and Explanations

| Question | Answer | Objective |
|---|---|---|
| 45 | A | 5.1 |
| 46 | C | 5.1 |
| 47 | D | 5.1 |
| 48 | B | 5.2 |
| 49 | C | 5.2 |
| 50 | A | 5.2 |
| 51 | D | 5.3 |
| 52 | B | 5.3 |

### Explanation 45

**Answer: A.** Each scene is a separate file. When regions and disciplines such as lighting, geometry, and gameplay triggers have their own scenes, people who work on different things no longer change the same file. The Editor can open several scenes together, and `LoadSceneMode.Additive` combines them at run time.

- B makes the scene a binary file. It cannot be compared or merged, so every simultaneous edit forces the team to discard one version.
- C still leaves one file that everyone changes. The conflicts move from the scene file to the prefab file.
- D lets more changes build up before they meet, so the conflicts become larger and harder to resolve.

### Explanation 46

**Answer: C.** Unity identifies an asset by the GUID stored in its `.meta` file, and the prefab stores the script reference as that GUID. Without the committed `.meta` file, the teammate's Editor creates a new one with a different GUID, so the GUID saved in the prefab matches nothing. The usual setup is Visible Meta Files, Force Text serialization, every `.meta` file committed, and the `Library` folder ignored.

- A commits a large local cache that Unity rebuilds on each machine. The GUID of the script still comes from the `.meta` file, which is still missing.
- B changes how scenes and prefabs are written to disk. The GUID is still not shared, and binary files cannot be merged.
- D rebuilds the cache from the files that are present. The teammate's project still has a different GUID for the script.

### Explanation 47

**Answer: D.** A binary file cannot be merged, so the only safe way to work is to make sure that one person changes it at a time. Git LFS file locking, or an exclusive checkout in other version control systems, shows the team who owns the file and blocks a push from anyone else.

- A applies to assets that Unity writes, such as scenes, prefabs, and materials. An FBX file is a source file that Unity imports, and it stays binary.
- B merges Unity YAML files such as scenes and prefabs. It cannot merge models, textures, or audio.
- C changes how commits are ordered. The second commit still conflicts with the first, and one version of the file is still discarded.

### Explanation 48

**Answer: B.** Edit Mode tests run in the Editor without entering Play mode, so they start fast and suit pure logic that does not depend on frames, physics, or coroutines. Play Mode tests are for behavior that needs the running game loop.

- A is false. Assertions are ordinary method calls and work the same way in both modes.
- C is false. An Edit Mode test assembly can reference game code through an assembly reference.
- D is reversed. Edit Mode tests run only in the Editor, and Play Mode tests are the ones that can run in a player build.

### Explanation 49

**Answer: C.** A `[Test]` method runs from start to finish inside one frame, so no physics step can happen between creating the crate and the assertion. A `[UnityTest]` method is run as a coroutine. Each `yield` returns control to the engine, and `WaitForFixedUpdate` resumes the test after a physics step.

- A blocks the main thread. The engine cannot run a physics step while the thread sleeps, so the position stays the same.
- B is not a valid NUnit test. A `[Test]` method is not run as a coroutine, so its body is never stepped across frames.
- D applies Transform changes to the physics engine. It does not advance the simulation.

### Explanation 50

**Answer: A.** The class reads `Time` and a singleton directly, so a test cannot control what it sees. When the dependencies are passed in, for example as an interface for the time source, a test can create the class, supply chosen values, and check the result in an Edit Mode test in milliseconds. Fast and stable tests are what make it practical to run them on every commit and to find regressions early.

- B keeps the hidden dependencies on `Time` and `GameManager`, and adds shared static state that can leak from one test to the next.
- C still needs Play mode and the singleton, and the result still depends on frame timing.
- D removes the early warning. A regression is then found days or weeks after the commit that caused it.

### Explanation 51

**Answer: D.** With an interface, the weapon depends on one small contract and not on a list of concrete types. Each object decides how it reacts in its own `TakeDamage` implementation, and a new damageable type needs no change to `Weapon`, `Grenade`, or `SpikeTrap`. `GetComponent` can search for an interface type.

- A still has one branch for each kind of object in every script that deals damage, and adds a dependency on tag strings.
- B removes the duplication, but `DamageUtility` must still be changed for every new type and still knows every concrete class.
- C is a performance change. The scripts that deal damage still depend on every concrete type.

### Explanation 52

**Answer: B.** Without Assembly Definition files, almost all project scripts are compiled into one predefined assembly, so any change recompiles all of them. With separate assemblies, Unity recompiles only the changed assembly and the assemblies that reference it. The explicit references also keep dependencies under control and let a test assembly reference exactly the code that it tests.

- A shortens the time to enter Play mode. Scripts are still compiled and reloaded after a code change.
- C affects player builds. The Editor still compiles the scripts in the same way, and player builds take longer.
- D only delays the compilation. It takes the same time when the refresh runs.

---

[<< 이전 문서](./04-optimizing-for-performance-and-platforms.md) / [다음 문서 >>](./06-common-csharp-programming-constructs.md)

[상위 문서로 돌아가기](./README.md)
