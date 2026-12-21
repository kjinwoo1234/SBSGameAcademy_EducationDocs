# Domain 2: Working in the Art Pipeline

Questions 13 to 24 of 60. Each question has one best answer. Unless a question says otherwise, assume Unity 2021 LTS and the Built-in Render Pipeline.

Exam objectives covered:

- 2.1 Understand materials, textures, and shaders, and write scripts that interact with Unity's rendering API
- 2.2 Understand how lighting functions in Unity and its impact on performance
- 2.3 Understand 2D and 3D animation and write scripts that interact with Unity's animation API
- 2.4 Understand the impact of art assets on memory usage and performance
- 2.5 Understand the implications of using different Render Pipelines in various scenarios

## Questions

### Question 13

A real-time strategy game draws 500 units that share one material. The material uses a custom shader that declares `_Color` as a per-instance property, and Enable GPU Instancing is turned on. A selected unit is tinted with this script:

```csharp
public class UnitHighlight : MonoBehaviour
{
    private Renderer unitRenderer;

    void Awake()
    {
        unitRenderer = GetComponent<Renderer>();
    }

    public void SetTint(Color tint)
    {
        unitRenderer.material.color = tint;
    }
}
```

As more units are selected during a match, the batch count rises and the Memory Profiler shows hundreds of materials named `Unit (Instance)`.

**Which change tints a single unit without these costs?**

A. Assign the tint to `unitRenderer.sharedMaterial.color` instead of `material.color`.

B. Keep the code, and call `Resources.UnloadUnusedAssets()` after every selection change.

C. Set the tint on a `MaterialPropertyBlock` and pass it to `unitRenderer.SetPropertyBlock`.

D. Create one `new Material(unitRenderer.sharedMaterial)` per unit in `Awake` and tint that copy.

### Question 14

In a puzzle game, a crystal tile must glow when the player activates it. The tile's material uses the Standard shader, and the Emission checkbox is cleared in the Inspector.

```csharp
public class CrystalTile : MonoBehaviour
{
    private static readonly int EmissionColorId = Shader.PropertyToID("_EmissionColor");
    private Material mat;

    void Awake()
    {
        mat = GetComponent<Renderer>().material;
    }

    public void Activate()
    {
        mat.SetColor(EmissionColorId, Color.cyan * 2f);
    }
}
```

`Activate` runs without errors, but the tile does not glow.

**What should the Programmer add?**

A. Call `mat.EnableKeyword("_EMISSION")` before setting the color.

B. Pass the string `"_EmissionColor"` to `SetColor` instead of the cached ID.

C. Read the material from `sharedMaterial` instead of from `material` in `Awake`.

D. Set `mat.globalIlluminationFlags` to `MaterialGlobalIlluminationFlags.RealtimeEmissive`.

### Question 15

An exploration game covers its minimap with a fog texture that is cleared as the player moves. The fog material uses a transparent shader.

```csharp
public class MinimapFog : MonoBehaviour
{
    [SerializeField] private Renderer fogRenderer;
    private Texture2D fogTexture;
    private Color32[] pixels;

    void Start()
    {
        fogTexture = new Texture2D(256, 256, TextureFormat.RGBA32, false);
        pixels = new Color32[256 * 256];
        for (int i = 0; i < pixels.Length; i++)
        {
            pixels[i] = new Color32(0, 0, 0, 255);
        }
        fogTexture.SetPixels32(pixels);
        fogTexture.Apply();
        fogRenderer.material.mainTexture = fogTexture;
    }

    public void Reveal(int x, int y)
    {
        pixels[y * 256 + x].a = 0;
        fogTexture.SetPixels32(pixels);
    }
}
```

The minimap starts black as expected. `Reveal` is called with valid coordinates, but the fog never clears.

**Which change makes the revealed pixels visible?**

A. Pass `true` for the `mipChain` argument when the texture is created.

B. Assign `fogTexture` to `mainTexture` again at the end of `Reveal`.

C. Replace `SetPixels32` with a `SetPixel(x, y, Color.clear)` call in `Reveal`.

D. Call `fogTexture.Apply()` after `SetPixels32` in `Reveal`.

### Question 16

A dungeon crawler targets low-end mobile phones. Each dungeon room is static and is lit by about 40 torches that never move, change color, or turn off. The player and the enemies move through the rooms and use simple blob shadows. With all lights set to Realtime, the game runs at 15 frames per second.

**Which lighting setup gives the lowest run-time cost while the characters are still lit by the torches?**

A. Keep the lights Realtime, and mark the room geometry as static so that its lighting is batched.

B. Set the lights to Baked, bake lightmaps, and place Light Probes where the characters can walk.

C. Set the lights to Mixed with the Shadowmask mode, so that characters are lit in real time.

D. Set the lights to Baked, bake lightmaps, and add Reflection Probes to light the characters.

### Question 17

An open-world racing game for PC uses the Forward rendering path and one real-time directional light with soft shadows. In the Quality settings, Shadow Distance is 500 and Shadow Cascades is Four Cascades. The Frame Debugger shows that more than half of the draw calls in a frame are shadow caster draws. Testers also report that the shadow under the player's car looks blurry.

**Which setting should the Programmer change first?**

A. Reduce Shadow Distance in the Quality settings.

B. Increase Pixel Light Count in the Quality settings.

C. Set Shadow Resolution to Very High Resolution.

D. Change the camera's Rendering Path to Deferred.

### Question 18

In a fighting game, the Animator Controller has a looping Idle state with a clip that is 2 seconds long. The transition from Idle to Attack has one condition, the `Attack` trigger. Has Exit Time is enabled on the transition with an Exit Time of 0.9.

```csharp
public class FighterInput : MonoBehaviour
{
    private static readonly int AttackHash = Animator.StringToHash("Attack");
    [SerializeField] private Animator animator;

    void Update()
    {
        if (Input.GetButtonDown("Fire1"))
        {
            animator.SetTrigger(AttackHash);
        }
    }
}
```

Players report that the attack sometimes starts more than a second after the button press.

**What should the Programmer change so that the attack starts immediately?**

A. Replace the trigger with a bool parameter and call `SetBool` with `true`.

B. Pass the string `"Attack"` to `SetTrigger` instead of the hash.

C. Set the Transition Duration of the transition to 0.

D. Disable Has Exit Time on the Idle to Attack transition.

### Question 19

In an action RPG, a sword attack must apply damage at the moment the blade reaches the target. The attack script starts a coroutine that waits with `WaitForSeconds(0.4f)` and then applies damage. Attack speed buffs change the playback speed of the Attack state through a speed multiplier parameter, and the animators often retime the clip. Damage is now regularly applied too early or too late.

**Which approach keeps the damage synchronized with the animation?**

A. Wait with `WaitForSecondsRealtime(0.4f)` in the coroutine instead of `WaitForSeconds(0.4f)`.

B. Apply the damage in `OnStateEnter` of a `StateMachineBehaviour` on the Attack state.

C. Add an Animation Event at the impact frame of the clip that calls the damage method.

D. Divide the 0.4 second delay by `animator.speed` before the coroutine waits.

### Question 20

A top-down adventure game moves its character with a 1D Blend Tree that blends idle, walk, and run clips by a float parameter named `Speed`.

```csharp
private static readonly int SpeedHash = Animator.StringToHash("Speed");

void Update()
{
    float x = Input.GetAxisRaw("Horizontal");
    float z = Input.GetAxisRaw("Vertical");
    float speed = Mathf.Clamp01(new Vector2(x, z).magnitude) * maxSpeed;

    animator.SetFloat(SpeedHash, speed);
}
```

On a keyboard, the character snaps from the idle pose to the run pose in a single frame, and snaps back when the key is released.

**Which change makes the Blend Tree move smoothly between the clips?**

A. Call `animator.CrossFade` on the Blend Tree state every time `speed` changes.

B. Call `animator.SetFloat(SpeedHash, speed, 0.1f, Time.deltaTime)` instead.

C. Move the `SetFloat` call from `Update` to `LateUpdate`.

D. Set the Animator's Update Mode to Animate Physics.

### Question 21

A mobile card game has 20 full-screen background images that are shown on a UGUI canvas. Each one is imported at 4096 x 4096 in the RGBA 32 bit format with Generate Mip Maps enabled, which is about 85 MB per texture. The largest supported screen is 1920 x 1080, and the backgrounds are never scaled or drawn in 3D. The game runs out of memory on phones with 2 GB of RAM.

**Which import settings reduce texture memory the most without a visible loss of quality?**

A. Turn on Read/Write Enabled so that Unity can release the GPU copy of each texture.

B. Set Filter Mode to Point and Aniso Level to 0 on each background texture.

C. Pack the backgrounds into Sprite Atlases and keep the RGBA 32 bit format.

D. Set Max Size to 2048, use ASTC compression, and disable Generate Mip Maps.

### Question 22

An architectural visualization application loads a building with several hundred unique furniture and fixture meshes. The Memory Profiler shows that the vertex and index data of every mesh is held in system memory in addition to the copy on the GPU. No script reads or changes mesh data at run time.

**Which Model import setting should the Programmer change to remove the extra copy?**

A. Disable Read/Write Enabled.

B. Set Mesh Compression to High.

C. Enable Generate Colliders.

D. Enable Optimize Mesh.

### Question 23

A studio is starting a VR training application for a standalone headset that has a mobile chipset. The application must hold a stable 72 frames per second with MSAA enabled. Scenes are lit by a few real-time lights, and the artists will author their shaders in Shader Graph.

**Which rendering setup is the best choice for this project?**

A. HDRP, with ray tracing and volumetric lighting disabled to reach the target frame rate.

B. URP, with a forward renderer and quality settings tuned for the headset.

C. The Built-in Render Pipeline, with the Deferred rendering path so that lights are cheap.

D. A custom Scriptable Render Pipeline written from scratch, with only the needed features.

### Question 24

A third-person adventure game was built with the Built-in Render Pipeline. The team installs URP and assigns a URP Asset in the Graphics settings, and every material in the project renders magenta. After the Programmer runs the Render Pipeline Converter, materials that used the Standard shader render correctly. Materials that use the studio's hand-written surface shaders for water and foliage are still magenta.

**What must be done to make these materials render correctly?**

A. Run the Render Pipeline Converter again until the remaining materials are upgraded.

B. Enable the SRP Batcher in the URP Asset so that the shaders are compiled for URP.

C. Recreate the shaders for URP, for example in Shader Graph, and assign them to the materials.

D. Add the surface shaders to the Always Included Shaders list in the Graphics settings.

## Answers and Explanations

| Question | Answer | Objective |
|---|---|---|
| 13 | C | 2.1 |
| 14 | A | 2.1 |
| 15 | D | 2.1 |
| 16 | B | 2.2 |
| 17 | A | 2.2 |
| 18 | D | 2.3 |
| 19 | C | 2.3 |
| 20 | B | 2.3 |
| 21 | D | 2.4 |
| 22 | A | 2.4 |
| 23 | B | 2.5 |
| 24 | C | 2.5 |

### Explanation 13

**Answer: C.** The first access to `Renderer.material` clones the shared material for that renderer. Each clone is a separate material that stays in memory until it is destroyed, and renderers with different materials cannot be drawn in the same batch. A `MaterialPropertyBlock` overrides property values for one renderer without creating a material. Because the shader declares `_Color` as a per-instance property, units with different tints can still be drawn together with GPU instancing.

- A changes the one material that all 500 units share, so every unit is tinted. In the Editor the change is also written to the material asset.
- B cannot unload the clones, because the renderers still reference them. The call is also slow, and the batches stay broken.
- D creates the same per-unit materials as the original code, only earlier and for every unit.

### Explanation 14

**Answer: A.** The Standard shader samples emission only in the variants that are compiled with the `_EMISSION` keyword. The Emission checkbox in the Inspector enables that keyword. When it is cleared, the value of `_EmissionColor` is stored on the material but the active shader variant ignores it. In a build, the emissive variant must also be included, for example by another material that has Emission enabled.

- B sets the same property. The cached ID only avoids a string lookup on each call.
- C changes which material object is modified. The keyword is still disabled on it.
- D controls whether emission contributes to global illumination. It does not make the surface itself draw its emission.

### Explanation 15

**Answer: D.** `SetPixels32` changes only the copy of the texture that is kept in system memory. `Apply` uploads that copy to the GPU, and the renderer keeps showing the old data until it is called. `Apply` is expensive, so it should be called once after all changes for the frame are made.

- A adds mipmap levels to the texture. Nothing is uploaded without `Apply`.
- B assigns the same texture object that the material already uses. Its GPU data has not changed.
- C is another way to write to the copy in system memory. It also needs `Apply`.

### Explanation 16

**Answer: B.** Baked lights are computed in the Editor and stored in lightmaps, so they have no lighting cost at run time. Lightmaps apply only to static geometry. Light Probes store the baked lighting at points in space, and moving objects sample them cheaply.

- A does not reduce the cost. In the Forward rendering path, every real-time pixel light still adds a pass for each object it reaches.
- C keeps real-time direct lighting from the Mixed lights on the characters, which the target device cannot afford and the scenario does not need.
- D gives the characters reflections of the room. Reflection Probes do not provide the baked diffuse lighting from the torches.

### Explanation 17

**Answer: A.** Every object inside the Shadow Distance that casts a shadow is drawn again into the shadow map, once for each cascade it overlaps. The shadow map is also stretched over the whole distance, so a large value leaves few texels for objects near the camera. A shorter distance removes shadow caster draws and makes nearby shadows sharper at the same time.

- B raises the number of lights that are shaded per pixel on each object. It does not affect the shadow passes, and the scene has only one light.
- C makes the shadow sharper but increases memory and GPU cost. The number of shadow caster draws stays the same.
- D makes additional lights cheaper to shade. The shadow map is still rendered with the same casters.

### Explanation 18

**Answer: D.** A transition with Has Exit Time enabled can start only when the source state reaches the Exit Time, even when its conditions are already met. Here that is 1.8 seconds into each loop of the Idle clip. The trigger stays set until the transition uses it, so the attack is delayed and not lost.

- A changes the parameter type. The transition still waits for the Exit Time.
- B has the same behavior. The hash only avoids a string lookup on each call.
- C removes the blend between the two states. It does not change when the transition is allowed to start.

### Explanation 19

**Answer: C.** An Animation Event is stored at a time position in the clip and is fired when playback reaches that position. It follows the state's speed, the speed multiplier parameter, and any retiming of the clip, because it is part of the animation data. The event calls a method on a script that is on the same GameObject as the Animator.

- A makes the delay ignore `Time.timeScale`. It is still a fixed delay that does not follow the animation.
- B runs when the state is entered, which is at the start of the swing and not at the impact.
- D uses the Animator's global speed and not the state's multiplier parameter. The fixed 0.4 seconds is also wrong as soon as the clip is retimed.

### Explanation 20

**Answer: B.** `GetAxisRaw` returns the input with no smoothing, so `Speed` jumps between 0 and `maxSpeed` in one frame and the Blend Tree jumps with it. The `SetFloat` overload with `dampTime` and `deltaTime` moves the parameter toward the target value over time, so the blend weights change gradually.

- A starts a transition to the state that is already playing. The parameter still changes in one frame.
- C sets the same value later in the frame.
- D makes the Animator update in step with the physics loop. It does not smooth the parameter.

### Explanation 21

**Answer: D.** An uncompressed 4096 x 4096 RGBA 32 bit texture is about 64 MB, and a full mipmap chain adds one third. Halving the width and the height divides the memory by four and still covers a 1920 x 1080 screen. ASTC reduces a 2048 x 2048 texture to a few megabytes, and mipmaps are wasted on UI images that are always drawn at the same size.

- A keeps an extra copy of each texture in system memory, so memory use goes up.
- B changes how the texture is sampled. The texture data has the same size.
- C can reduce draw calls. The pixels are still stored uncompressed at the same resolution.

### Explanation 22

**Answer: A.** With Read/Write Enabled, Unity keeps the mesh data in system memory after it is uploaded to the GPU, so that scripts can read or change it. When the setting is disabled, the system memory copy is released after the upload. It is needed only for meshes that scripts access at run time.

- B reduces the size of the mesh on disk by lowering precision. The mesh is decompressed when it is loaded and uses the same memory.
- C adds a Mesh Collider for every mesh, which increases memory use.
- D reorders vertices and indices for better GPU performance. The amount of data stays the same.

### Explanation 23

**Answer: B.** URP is designed to scale from mobile hardware to consoles and PCs. Its forward renderer shades the lights of an object in a single pass, supports MSAA, and is a full Shader Graph target.

- A is not possible. HDRP requires compute shader capable desktop and console class hardware and does not support mobile chipsets.
- C is a poor fit. The Deferred path does not support MSAA and its G-buffer is costly on mobile GPUs, and Shader Graph support in the Built-in pipeline is limited.
- D means building and maintaining lighting, VR rendering, and Shader Graph support that URP already provides.

### Explanation 24

**Answer: C.** Shaders written for the Built-in Render Pipeline rely on its passes and lighting code. Surface shaders are not supported by URP at all, so URP falls back to the magenta error shader. The Render Pipeline Converter maps only Unity's own built-in shaders to their URP equivalents. Custom shaders must be rebuilt in Shader Graph or rewritten as URP-compatible shader code.

- A gives the same result every time, because the converter has no mapping for custom shaders.
- B enables a batching method for shaders that are already URP compatible. It does not make an unsupported shader work.
- D forces the shaders into the build. They are found already and still cannot be rendered by URP.

---

[<< 이전 문서](./01-programming-core-interactions.md) / [다음 문서 >>](./03-developing-application-systems.md)

[상위 문서로 돌아가기](./README.md)
