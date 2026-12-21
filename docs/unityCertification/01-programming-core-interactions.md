# Domain 1: Programming Core Interactions

Questions 1 to 12 of 60. Each question has one best answer. Unless a question says otherwise, assume Unity 2021 LTS and the Built-in Render Pipeline.

Exam objectives covered:

- 1.1 Understand the functionality of MonoBehaviours and ScriptableObjects
- 1.2 Implement and configure different methods of inputs as controls in various scenarios
- 1.3 Understand how to configure Physics in Unity and the implications of using Rigidbodies, Colliders, and Constraints in different scenarios
- 1.4 Understand the functions of Cameras in Unity and how they operate within a scene
- 1.5 Understand mathematics critical to 3D interactive development

## Questions

### Question 1

A Programmer is building a tower defense game. A spawner creates projectiles from a prefab and launches them in the same frame:

```csharp
public class Projectile : MonoBehaviour
{
    private Rigidbody rb;

    void Start()
    {
        rb = GetComponent<Rigidbody>();
    }

    public void Launch(Vector3 velocity)
    {
        rb.velocity = velocity;
    }
}

public class Spawner : MonoBehaviour
{
    [SerializeField] private Projectile projectilePrefab;

    public void Fire(Vector3 direction, float speed)
    {
        Projectile p = Instantiate(projectilePrefab, transform.position, transform.rotation);
        p.Launch(direction * speed);
    }
}
```

Every call to `Fire` throws a `NullReferenceException` inside `Launch`. The prefab is active and has a Rigidbody.

**Which change fixes the error with the least impact on the rest of the code?**

A. Change `void Start()` to `IEnumerator Start()` and add `yield return null;` before the `GetComponent` call.

B. Move the `GetComponent<Rigidbody>()` call from `Start` to `Awake`.

C. In Script Execution Order, set `Projectile` to run before `Spawner`.

D. Call `Fire` from the spawner's `Awake` method instead of from gameplay code.

### Question 2

An action game defines enemy tuning values in a ScriptableObject asset. All enemies of the same type reference the same asset:

```csharp
[CreateAssetMenu]
public class EnemyStats : ScriptableObject
{
    public float maxHealth = 100f;
    public float moveSpeed = 3f;
}

public class Enemy : MonoBehaviour
{
    [SerializeField] private EnemyStats stats;

    public void Enrage()
    {
        stats.moveSpeed *= 2f;
    }

    void Update()
    {
        transform.Translate(Vector3.forward * stats.moveSpeed * Time.deltaTime);
    }
}
```

When one enemy becomes enraged, every enemy of that type speeds up. In the Editor, the doubled speed is still in the asset after exiting Play mode.

**What is the best way to fix this while keeping the values editable by designers in one place?**

A. Mark `moveSpeed` with `[System.NonSerialized]` so that changes are not written to the asset.

B. Load the asset with `Resources.Load<EnemyStats>()` in each enemy's `Awake` instead of assigning it in the Inspector.

C. Call `EditorUtility.SetDirty(stats)` after changing `moveSpeed`.

D. Treat the asset as read-only shared data, and copy `moveSpeed` into a field on each `Enemy` instance that `Enrage` modifies.

### Question 3

A HUD script listens for a static event raised by the player. The pause menu deactivates the HUD GameObject while the game is paused and reactivates it on resume:

```csharp
public class HealthBar : MonoBehaviour
{
    void OnEnable()
    {
        PlayerHealth.Changed += Refresh;
    }

    void OnDestroy()
    {
        PlayerHealth.Changed -= Refresh;
    }

    void Refresh(int current, int max)
    {
        Debug.Log("Refresh");
        // update the fill image
    }
}
```

After the player pauses and resumes once, `Refresh` logs twice for every health change. After two pauses it logs three times.

**What should the Programmer change?**

A. Unsubscribe from `PlayerHealth.Changed` in `OnDisable` instead of in `OnDestroy`.

B. Subscribe in `Update` instead of in `OnEnable`.

C. Unsubscribe in `OnApplicationPause` instead of in `OnDestroy`.

D. Call `DontDestroyOnLoad(gameObject)` in `Awake` so that `OnDestroy` is not skipped.

### Question 4

A platformer uses the Input Manager and a Rigidbody-based character. The Fixed Timestep is 0.02. On a 144 Hz monitor, testers report that some jump presses are ignored.

```csharp
void FixedUpdate()
{
    if (Input.GetButtonDown("Jump") && isGrounded)
    {
        rb.AddForce(Vector3.up * jumpForce, ForceMode.Impulse);
    }
}
```

**Which change makes the jump respond to every press?**

A. Replace `Input.GetButtonDown("Jump")` with `Input.GetButton("Jump")`.

B. Increase the Gravity value of the Jump button in the Input Manager.

C. Read `Input.GetButtonDown("Jump")` in `Update`, store the result in a field, and apply the force and clear the field in `FixedUpdate`.

D. Change `ForceMode.Impulse` to `ForceMode.VelocityChange`.

### Question 5

A studio is starting a game that will ship on PC and consoles. The game must support both keyboard with mouse and gamepads. The player can switch devices at any time and can rebind controls from an options screen. The project uses the Input System package.

**Which approach meets these requirements with the least custom code?**

A. Define actions in an Input Actions asset with bindings grouped by control scheme, and respond to the actions' callbacks in gameplay scripts.

B. Poll `Keyboard.current` and `Gamepad.current` in `Update`, and branch on whichever device reported input most recently.

C. Define two axes with the same name for each control in the Input Manager, and read them with `Input.GetAxis`.

D. Read `Event.current` in `OnGUI`, and translate key codes to gameplay commands through a dictionary.

### Question 6

In a sci-fi shooter, a bullet is a small sphere with a SphereCollider and a non-kinematic Rigidbody. It travels at 300 units per second. The walls are static BoxColliders that are 0.1 units thick. Bullets sometimes pass through a wall without `OnCollisionEnter` being called. All Rigidbody settings are at their default values.

**Which change should the Programmer make first?**

A. Set the bullet Rigidbody's Interpolate option to Interpolate.

B. Increase Default Solver Iterations in the Physics settings.

C. Replace each wall's BoxCollider with a convex MeshCollider.

D. Set the bullet Rigidbody's Collision Detection to Continuous Dynamic.

### Question 7

A stealth game has a sliding door and a laser tripwire. The door has a BoxCollider and is moved by a script that sets `transform.position`. The tripwire has a BoxCollider with Is Trigger enabled and this script:

```csharp
void OnTriggerEnter(Collider other)
{
    alarm.Raise();
}
```

Neither object has a Rigidbody. When the door slides through the tripwire, the alarm is never raised.

**What should the Programmer do so that the tripwire detects the door?**

A. Enable Is Trigger on the door's BoxCollider as well.

B. Add a Rigidbody with Is Kinematic enabled to the door.

C. Set `Physics.queriesHitTriggers` to `true`.

D. Rename the method in the tripwire script to `OnCollisionEnter`.

### Question 8

A third-person character is a capsule with a CapsuleCollider and a non-kinematic Rigidbody. It is moved with `AddForce`, jumps, and must be knocked back by explosions. A script turns the character around the Y axis with `Rigidbody.MoveRotation`. When the character runs into the corner of an obstacle, it tips over and rolls on the ground.

**Which Rigidbody setting solves the problem without breaking the other requirements?**

A. Enable Is Kinematic.

B. Enable Freeze Position Y under Constraints.

C. Enable Freeze Rotation X and Freeze Rotation Z under Constraints.

D. Set Angular Drag to 10.

### Question 9

In a first-person shooter that uses the Built-in Render Pipeline, the player's weapon model is a child of the main camera. When the player stands close to a wall, the weapon is drawn inside the wall geometry. The weapon is on its own layer named `Weapon`.

**How should the Programmer make sure the weapon is always drawn on top of the environment?**

A. Add a second camera that has a higher Depth value, renders only the `Weapon` layer, and uses Depth only as its Clear Flags. Remove the `Weapon` layer from the main camera's Culling Mask.

B. Increase the main camera's Near Clipping Plane until the wall no longer overlaps the weapon.

C. Set the Render Queue of the weapon's material to 4000 so that it is drawn after the environment.

D. Scale the weapon model down and move it closer to the camera.

### Question 10

A strategy game shows a marker above each enemy on a Screen Space - Overlay canvas. Every frame, a script positions each marker like this:

```csharp
Vector3 screenPoint = mainCamera.WorldToScreenPoint(enemy.position);
marker.position = screenPoint;
marker.gameObject.SetActive(true);
```

Markers also appear on screen for enemies that are behind the camera.

**What should the Programmer add to fix this?**

A. Convert the position with `WorldToViewportPoint` instead, and multiply the result by the screen size.

B. Change the canvas Render Mode to Screen Space - Camera.

C. Increase the camera's Far Clipping Plane.

D. Show the marker only when `screenPoint.z` is greater than 0.

### Question 11

A guard in a stealth game has a field of view of 90 degrees in total, 45 degrees to each side of its forward direction. `dir` is the normalized direction from the guard to the player.

**Which expression is `true` only when the player is inside the guard's field of view?**

A. `Vector3.Dot(transform.forward, dir) > 45f`

B. `Vector3.Dot(transform.forward, dir) > Mathf.Cos(45f * Mathf.Deg2Rad)`

C. `Vector3.Cross(transform.forward, dir).magnitude > Mathf.Cos(45f * Mathf.Deg2Rad)`

D. `Vector3.Dot(transform.right, dir) > Mathf.Cos(45f * Mathf.Deg2Rad)`

### Question 12

A gun model can be rotated and scaled by gameplay code. A muzzle flash must be spawned at the point `(0f, 0.2f, 1.5f)` expressed in the gun's local space. `offset` holds that vector.

**Which expression returns the correct world-space spawn position?**

A. `transform.position + offset`

B. `transform.TransformDirection(offset)`

C. `transform.TransformPoint(offset)`

D. `transform.InverseTransformPoint(offset)`

## Answers and Explanations

| Question | Answer | Objective |
|---|---|---|
| 1 | B | 1.1 |
| 2 | D | 1.1 |
| 3 | A | 1.1 |
| 4 | C | 1.2 |
| 5 | A | 1.2 |
| 6 | D | 1.3 |
| 7 | B | 1.3 |
| 8 | C | 1.3 |
| 9 | A | 1.4 |
| 10 | D | 1.4 |
| 11 | B | 1.5 |
| 12 | C | 1.5 |

### Explanation 1

**Answer: B.** `Awake` runs inside the `Instantiate` call when the new object is active, so `rb` is already assigned when `Instantiate` returns. `Start` is deferred until just before the object's first `Update`, which is after `Launch` has been called.

- A delays the assignment by one more frame, so `rb` is still `null` in `Launch`.
- C changes the order of the same message between scripts. It does not make `Start` run during `Instantiate`.
- D changes when the spawner fires. The new projectile's `Start` still has not run when `Launch` is called.

### Explanation 2

**Answer: D.** A ScriptableObject asset is one object shared by every reference to it. Writing to it at run time changes the value for all enemies, and in the Editor the change stays in the loaded asset. Shared, designer-authored values stay in the asset, and per-instance state belongs to the instance.

- A removes the field from the Inspector and from the saved asset, so designers can no longer tune it. All enemies would still share the one runtime value.
- B returns the same shared asset instance to every enemy.
- C marks the asset as changed so that the Editor saves it, which makes the unwanted change permanent. It is also Editor-only API.

### Explanation 3

**Answer: A.** `OnEnable` runs every time the GameObject is activated, but `OnDestroy` runs only once. Each resume adds another copy of `Refresh` to the event's invocation list. Pairing `OnEnable` with `OnDisable` keeps exactly one subscription while the object is active.

- B adds a new subscription every frame.
- C runs when the application loses or regains focus on the device, not when the HUD is deactivated by the pause menu.
- D keeps the object alive across scene loads. It has no effect on how many times `OnEnable` runs.

### Explanation 4

**Answer: C.** `GetButtonDown` is `true` only during the frame in which the press happened. At 144 frames per second and 50 physics steps per second, most frames have no `FixedUpdate` call, so a press that lands in one of those frames is never seen. Input is sampled once per frame, so it is read in `Update` and consumed in the next physics step.

- A applies the impulse on every physics step while the button is held, which changes the jump behavior.
- B controls how fast a virtual axis returns to zero. It does not affect button-down detection.
- D changes how the force is scaled by mass. The press is still missed.

### Explanation 5

**Answer: A.** Actions separate what the game does from which control triggers it. Control schemes handle device switching, and bindings on actions can be overridden at run time with the package's rebinding API.

- B hard-codes devices and controls, so switching logic and rebinding must be written by hand.
- C uses the Input Manager, which cannot change its axis definitions at run time.
- D relies on the IMGUI event loop, which is not designed for gameplay input and does not cover gamepad controls.

### Explanation 6

**Answer: D.** With the default Discrete mode, the bullet is tested only at its position in each physics step. At 300 units per second and a 0.02 second step it moves 6 units per step, so it can be on one side of a 0.1 unit wall in one step and on the other side in the next. Continuous modes sweep the collider along its path.

- A only smooths the rendered position between physics steps.
- B improves the stability of contacts and joints that were already detected.
- C changes the collider shape, not how often the bullet is tested against it.

### Explanation 7

**Answer: B.** Trigger messages are sent only when at least one of the two colliders has a Rigidbody. A collider that is moved by script should have a kinematic Rigidbody, which also lets the physics engine handle its movement efficiently.

- A still leaves both colliders without a Rigidbody.
- C controls whether raycasts and other queries hit trigger colliders.
- D does not help: a trigger collider does not produce collision messages, and there is still no Rigidbody.

### Explanation 8

**Answer: C.** Freezing rotation on X and Z stops the physics engine from tipping the capsule, while forces, gravity, and rotation around Y continue to work.

- A removes the character from force-based simulation, so `AddForce`, gravity, and explosion knockback stop working.
- B locks the height of the character, so it can no longer jump or fall.
- D only slows rotation down. The capsule still tips over.

### Explanation 9

**Answer: A.** Cameras render in order of Depth. A second camera with Depth only clear flags keeps the color image from the main camera, clears the depth buffer, and then draws the weapon, so the weapon cannot be hidden by environment geometry.

- B clips nearby geometry, including the weapon itself and walls the player is touching.
- C changes the draw order, but the weapon is still depth tested against the wall and its hidden pixels are rejected.
- D reduces how often the overlap is seen but does not remove it.

### Explanation 10

**Answer: D.** The `z` component returned by `WorldToScreenPoint` is the distance in front of the camera in world units. A negative value means the point is behind the camera, and its `x` and `y` values are then a mirrored projection that can still fall inside the screen.

- A has the same projection and the same behavior for points behind the camera.
- B changes how the canvas is rendered, not which enemies are projected onto the screen.
- C affects how far the camera renders, not the result of the conversion.

### Explanation 11

**Answer: B.** The dot product of two unit vectors is the cosine of the angle between them. The cosine gets larger as the angle gets smaller, so the player is inside the cone when the dot product is greater than the cosine of the half angle.

- A compares a cosine, which is never greater than 1, with an angle in degrees.
- C uses the magnitude of the cross product, which is the sine of the angle. It is `true` for angles between 45 and 135 degrees.
- D measures the angle from the guard's right side instead of from its forward direction.

### Explanation 12

**Answer: C.** `TransformPoint` applies the object's full local-to-world matrix: scale, rotation, and position.

- A ignores the gun's rotation and scale.
- B applies rotation only. The result is a direction, without position or scale.
- D converts in the opposite direction, from world space to local space.

---

... / [다음 문서 >>](./02-working-in-the-art-pipeline.md)

[상위 문서로 돌아가기](./README.md)
