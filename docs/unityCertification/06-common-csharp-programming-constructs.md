# Domain 6: Common C# Programming Constructs

Questions 53 to 60 of 60. Each question has one best answer. Unless a question says otherwise, assume Unity 2021 LTS and the Built-in Render Pipeline.

Exam objectives covered:

- 6.1 Understand common C# programming constructs and data structures
- 6.2 Analyze and interpret examples of asynchronous code
- 6.3 Understand how delegates, callback systems, and UnityActions are used in code

## Questions

### Question 53

A racing game tracks which checkpoints the player has passed during a lap:

```csharp
public struct Checkpoint
{
    public int id;
    public bool passed;
}

public class LapTracker : MonoBehaviour
{
    private List<Checkpoint> checkpoints = new List<Checkpoint>();

    public void MarkPassed(int id)
    {
        for (int i = 0; i < checkpoints.Count; i++)
        {
            if (checkpoints[i].id == id)
            {
                Checkpoint cp = checkpoints[i];
                cp.passed = true;
            }
        }
    }

    public bool IsLapComplete()
    {
        foreach (Checkpoint cp in checkpoints)
        {
            if (!cp.passed) return false;
        }
        return true;
    }
}
```

The list is filled correctly, and `MarkPassed` is called once for every checkpoint ID. `IsLapComplete` still returns `false`.

**Which change to `MarkPassed` fixes the problem?**

A. Replace the `for` loop with `foreach (Checkpoint cp in checkpoints)` and set `cp.passed = true` on the loop variable.

B. Add the statement `checkpoints[i] = cp;` after `cp.passed = true;` to write the changed value back to the list.

C. Get the element with `checkpoints.Find(c => c.id == id)` and set `passed` to `true` on the value that `Find` returns.

D. Remove the local variable `cp` and write `checkpoints[i].passed = true;` directly inside the `if` block.

### Question 54

An RPG loads about 20,000 item definitions once at startup. The definitions do not change afterward. Each definition has a unique integer `id`, and the IDs are not contiguous. Inventory, loot, and crafting code call `Get` many times per frame:

```csharp
public class ItemDatabase : MonoBehaviour
{
    [SerializeField] private List<ItemDefinition> items;

    public ItemDefinition Get(int id)
    {
        return items.Find(item => item.id == id);
    }
}
```

The Profiler shows that `Get` takes a large part of the frame time.

**Which change gives the fastest lookup by ID?**

A. Copy the items into a `HashSet<ItemDefinition>` at startup, because `Contains` checks membership in near constant time.

B. Copy the items into a `Queue<ItemDefinition>` at startup, because `Dequeue` returns the front item in constant time.

C. Sort the `List<ItemDefinition>` by `id` at startup, because `Find` stops earlier when the list is sorted.

D. Copy the items into a `Dictionary<int, ItemDefinition>` at startup, because lookup by key takes near constant time.

### Question 55

A mobile casual game keeps the player's active power-ups in a list. `Buff` is a class.

```csharp
public class BuffTracker : MonoBehaviour
{
    private List<Buff> activeBuffs = new List<Buff>();

    void Update()
    {
        foreach (Buff buff in activeBuffs)
        {
            buff.remaining -= Time.deltaTime;
            if (buff.remaining <= 0f)
            {
                activeBuffs.Remove(buff);
            }
        }
    }
}
```

When the first buff expires, `Update` throws an `InvalidOperationException`.

**Which change fixes the error and still updates every buff exactly once per frame?**

A. Replace the `foreach` loop with a `for` loop that runs from the last index down to 0 and calls `activeBuffs.RemoveAt(i)`.

B. Replace the `foreach` loop with a `for` loop that runs from index 0 up to `Count - 1` and calls `activeBuffs.RemoveAt(i)`.

C. Wrap the `foreach` loop in a `try` block and catch `InvalidOperationException` so that `Update` can continue.

D. Keep the `foreach` loop and replace the `Remove` call with `activeBuffs.RemoveAt(activeBuffs.IndexOf(buff))`.

### Question 56

A puzzle game shows a title card at the start of each level. This script is on an active GameObject in the scene:

```csharp
public class LevelIntro : MonoBehaviour
{
    void Start()
    {
        Debug.Log("Start 1");
        StartCoroutine(ShowTitle());
        Debug.Log("Start 2");
    }

    IEnumerator ShowTitle()
    {
        Debug.Log("Title 1");
        yield return new WaitForSeconds(2f);
        Debug.Log("Title 2");
    }
}
```

**What does the Console show after 3 seconds?**

A. `Start 1`, `Start 2`, `Title 1`, `Title 2`

B. `Start 1`, `Title 1`, `Title 2`, `Start 2`

C. `Start 1`, `Title 1`, `Start 2`, `Title 2`

D. `Start 1`, `Title 1`, `Start 2`, and `Title 2` is never logged

### Question 57

In a VR training simulator, a warning lamp on a control panel blinks while the panel is visible:

```csharp
public class WarningLamp : MonoBehaviour
{
    [SerializeField] private Renderer lamp;

    void Start()
    {
        StartCoroutine(Blink());
    }

    IEnumerator Blink()
    {
        while (true)
        {
            lamp.enabled = !lamp.enabled;
            yield return new WaitForSeconds(0.5f);
        }
    }
}
```

When the trainee moves to another station, the panel GameObject that holds this script is hidden with `SetActive(false)`. When the trainee comes back, it is shown with `SetActive(true)`. After that, the lamp no longer blinks.

**What is the cause, and what is the correct fix?**

A. Deactivating the GameObject stopped the coroutine. Start the coroutine in `OnEnable` instead of in `Start`.

B. The coroutine is paused while the GameObject is inactive. Start it by method name as a string so that it can resume.

C. `WaitForSeconds` stops counting while the GameObject is inactive. Use `WaitForSecondsRealtime` instead.

D. `Start` ran again on reactivation and its second coroutine cancels the first. Guard `Start` with a Boolean flag.

### Question 58

In a city-building game, the player taps a destination for a delivery truck. The path search runs on a large grid and takes about 1 second. A UI Button calls `OnDestinationChosen` on the main thread:

```csharp
public class TruckRouter : MonoBehaviour
{
    [SerializeField] private Transform marker;
    private GridPathfinder pathfinder;   // plain C# class, safe to call from any thread
    private Vector2Int start;

    public async void OnDestinationChosen(Vector2Int goal)
    {
        await Task.Run(() =>
        {
            List<Vector3> path = pathfinder.FindPath(start, goal);
            marker.position = path[path.Count - 1];
        });
    }
}
```

The marker never moves. In the Editor, the Console shows an exception that says `set_position` can only be called from the main thread.

**Which change fixes the error and keeps the frame rate smooth during the search?**

A. Replace `Task.Run` with `Task.Factory.StartNew`, and pass `TaskCreationOptions.LongRunning` as an argument.

B. Remove `Task.Run`, and execute both statements directly in the body of `OnDestinationChosen`.

C. Append `.ConfigureAwait(false)` to the `Task.Run` call so that the calling context is not captured.

D. Return `path` from the lambda, `await` the task to get it, and set `marker.position` after the `await`.

### Question 59

A turn-based card battler exposes two notifications on its `Deck` class. A UI script uses them:

```csharp
public class Deck : MonoBehaviour
{
    public event Action<int> CardDrawn;
    public Action Emptied;

    public void Draw(int cardId)
    {
        CardDrawn?.Invoke(cardId);
    }
}

public class HandUI : MonoBehaviour
{
    [SerializeField] private Deck deck;

    void Start()
    {
        deck.Emptied = ShowReshuffle;     // Line 1
        deck.Emptied.Invoke();            // Line 2
        deck.CardDrawn = ShowCard;        // Line 3
        deck.CardDrawn -= ShowCard;       // Line 4
    }

    void ShowReshuffle() { }
    void ShowCard(int cardId) { }
}
```

**Which line in `HandUI.Start` fails to compile, and why?**

A. Line 1, because a delegate field of another class can be changed only with `+=` and `-=`.

B. Line 2, because a delegate can be invoked only from inside the class that declares it.

C. Line 3, because outside the declaring class an `event` allows only `+=` and `-=`.

D. Line 4, because a handler that was never added to an `event` cannot be removed from it.

### Question 60

An AR furniture app has one Confirm button that several modes share. Each mode adds its own listener to the button while the mode is active:

```csharp
public class PlacementMode : MonoBehaviour
{
    [SerializeField] private Button confirmButton;

    public void Enter()
    {
        confirmButton.onClick.AddListener(() => PlaceFurniture());
    }

    public void Exit()
    {
        confirmButton.onClick.RemoveListener(() => PlaceFurniture());
    }

    void PlaceFurniture()
    {
        // instantiate the selected furniture at the reticle
    }
}
```

After `Exit` is called, tapping Confirm still places furniture.

**Which change makes `Exit` remove this script's listener without affecting the other modes?**

A. In `Exit`, call `confirmButton.onClick.RemoveAllListeners()` instead of `RemoveListener`.

B. Pass the method itself in both calls: `AddListener(PlaceFurniture)` and `RemoveListener(PlaceFurniture)`.

C. In `Exit`, call `confirmButton.onClick.SetPersistentListenerState(0, UnityEventCallState.Off)`.

D. Declare `PlaceFurniture` as `static` so that both lambda expressions refer to the same target.

## Answers and Explanations

| Question | Answer | Objective |
|---|---|---|
| 53 | B | 6.1 |
| 54 | D | 6.1 |
| 55 | A | 6.1 |
| 56 | C | 6.2 |
| 57 | A | 6.2 |
| 58 | D | 6.2 |
| 59 | C | 6.3 |
| 60 | B | 6.3 |

### Explanation 53

**Answer: B.** `Checkpoint` is a struct, so it is a value type. The indexer of `List<T>` returns a copy of the element, and `cp` is that copy. Setting `cp.passed` changes only the local variable, so the changed value must be assigned back to the list.

- A does not compile. The members of a `foreach` iteration variable of a struct type cannot be modified, and the variable is also only a copy.
- C has the same bug. `Find` returns a copy of the struct, not a reference to the element in the list.
- D does not compile (CS1612). The value returned by the indexer is a temporary copy, not a variable, so its fields cannot be assigned.

### Explanation 54

**Answer: D.** `List<T>.Find` tests the elements one by one, so each call is O(n) and checks 10,000 items on average here. A `Dictionary<TKey, TValue>` hashes the key and goes directly to the entry, which is O(1) on average and does not depend on the number of items.

- A answers whether a given object is in the set. It does not map an ID to its item, so the code still needs the item before it can ask for it.
- B gives access only to the front item, in the order in which the items were added. Finding an item by ID would still be a linear search.
- C does not change the cost. `Find` always scans from the first element and does not know that the list is sorted. Only a binary search could use the order, and it would still be slower than a hash lookup.

### Explanation 55

**Answer: A.** The enumerator that `foreach` uses checks whether the list changed since the enumeration started and throws if it did. A `for` loop uses no enumerator. Going from the last index to the first means that a removal shifts only elements that were already visited, so no element is skipped.

- B does not throw, but after `RemoveAt(i)` the next element moves into index `i` and the loop then advances to `i + 1`. The element after each removed buff is skipped in that frame.
- C hides the exception, but the loop still ends at the first removal. The buffs after it are not updated in that frame, and exceptions are expensive.
- D still changes the list while it is being enumerated, so the same exception is thrown.

### Explanation 56

**Answer: C.** `StartCoroutine` runs the coroutine immediately, up to its first `yield` statement, and then returns to the caller. `Title 1` is therefore logged before `Start 2`. Unity resumes the coroutine about 2 seconds later and logs `Title 2`.

- A assumes that the coroutine does not begin until the next frame. Its first segment runs inside the `StartCoroutine` call.
- B assumes that `StartCoroutine` blocks until the coroutine has finished. It returns at the first `yield`.
- D assumes that the coroutine ends when `Start` returns. The coroutine belongs to the MonoBehaviour and continues as long as its GameObject stays active.

### Explanation 57

**Answer: A.** Deactivating a GameObject stops every coroutine that was started on its MonoBehaviours. The coroutines are not paused, so nothing resumes when the object is activated again. `Start` runs only once in the lifetime of a script, but `OnEnable` runs on every activation, so it starts a new coroutine each time the panel is shown.

- B is wrong about the cause. A stopped coroutine does not resume, and the string overload of `StartCoroutine` does not change that.
- C is wrong about the cause. The coroutine no longer exists, so the type of the wait instruction does not matter. `WaitForSecondsRealtime` only ignores `Time.timeScale`.
- D is wrong about the cause. `Start` is not called again when a GameObject is reactivated.

### Explanation 58

**Answer: D.** The delegate passed to `Task.Run` executes on a thread pool thread, and most Unity API, including the `Transform.position` setter, can be used only on the main thread. Unity installs a synchronization context on the main thread, so the code after an `await` in a method that was called from the main thread resumes on the main thread. The search stays on the worker thread, and only the cheap assignment runs on the main thread.

- A still runs the lambda on a thread other than the main thread, so the same exception is thrown.
- B removes the exception, but the search then blocks the main thread and the game freezes for about 1 second.
- C affects only where the code after the `await` continues. The lambda still sets `marker.position` on a worker thread.

### Explanation 59

**Answer: C.** The `event` keyword restricts code outside the declaring class to adding and removing handlers. Other classes cannot assign the event with `=`, which would discard every other subscriber, and they cannot invoke it. Inside `Deck`, `CardDrawn` can still be used like a normal delegate.

- A compiles. `Emptied` is a public delegate field, so any class can replace its whole invocation list with `=`. This is the risk that `event` removes.
- B compiles. A public delegate field can be invoked from any class. Only an `event` limits invocation to the declaring class.
- D compiles. Removing a handler that is not subscribed does nothing and does not cause an error.

### Explanation 60

**Answer: B.** `RemoveListener` removes a listener that has the same target object and method as the delegate that is passed in. Each lambda expression is compiled to its own method, so the delegate created in `Exit` never matches the one that was added in `Enter`. Two delegates created from the method group `PlaceFurniture` on the same object are equal, so the removal succeeds. Storing one delegate in a `UnityAction` field and passing that field to both calls also works.

- A removes the listeners that the other modes added to the shared button as well.
- C changes a persistent listener, which is one that was assigned in the Inspector. Listeners added with `AddListener` are not persistent.
- D does not help. The delegates are compared by the methods generated for the two lambdas, not by the method that the lambdas call.

---

[<< 이전 문서](./05-professional-software-development-teams.md) / ...

[상위 문서로 돌아가기](./README.md)
