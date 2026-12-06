<div align="center">

<img src="hero.svg" width="100%" alt="Super Mario Engine banner with Mario running"/>

### A 16-bit side-scrolling platformer written from scratch in x86 Assembly

<img src="https://img.shields.io/badge/16--bit-x86%20Real%20Mode-E52521?style=for-the-badge" alt="16-bit x86 Real Mode"/>
<img src="https://img.shields.io/badge/Assembler-NASM-049CD8?style=for-the-badge" alt="Assembler NASM"/>
<img src="https://img.shields.io/badge/Runs%20on-DOSBox%200.74--3-43B047?style=for-the-badge" alt="Runs on DOSBox 0.74-3"/>
<img src="https://img.shields.io/badge/Video-VGA%20Mode%2013h-FBD000?style=for-the-badge" alt="Video VGA Mode 13h"/>
<img src="https://img.shields.io/badge/FAST--NUCES-Chiniot--Faisalabad-1F3A5F?style=for-the-badge" alt="FAST-NUCES Chiniot-Faisalabad"/>

**EL2003 · Computer Organization & Assembly Language · BCS-3C · Fall 2026**

[🎮 Features](#-features) · [🌐 Live visuals](#-live-visuals) · [🏗️ Architecture](#-architecture) · [🗺️ Level map](#-level-map) · [🧠 COAL concepts](#-coal-concepts) · [⚙️ Build & run](#-build--run) · [🕹️ Controls](#-controls) · [👥 Team](#-team)

</div>

---

## 📖 About

**Super Mario Engine** is assembled into a single-segment `MARIO.COM` with **NASM** and runs in **DOSBox v0.74-3**. It talks straight to the hardware: pixels go into VGA Mode 13h memory (320×200, 256 colours), **INT 09h** reads the keyboard, **INT 08h** paces the game at 30 FPS through the PIT, and **8.8 fixed-point** maths gives smooth sub-pixel physics. There are no game engines, no C libraries and no external graphics code.

The player crosses a **60-tile (960 px) scrolling level** with ground, two pits, bricks, coin and mushroom blocks, pipes, stairs, Goombas, Koopa Troopas, a flag pole and a castle.

| | |
|:--|:--|
| **Course** | EL2003 – Computer Organization and Assembly Language |
| **Campus** | FAST-NUCES, Chiniot-Faisalabad |
| **Section** | BCS-3C (3rd Semester) |
| **Lab Instructor** | Nayab Ayesha |
| **Project ID** | `COAL_Project_BCS_C_25F-0528_25F-0657_25F-0587` |
| **Allocation → Submission** | 26-10-2026 → 06-12-2026 |

---

## 🎮 Features

<table>
<tr>
<td width="50%" valign="top">

### 🍄 Gameplay
- Small Mario (16×16, HP 1) and Super Mario (16×32, HP 2)
- Walk, run (hold **Shift**) and variable-height jump
- Goombas, Koopa Troopas, kickable and sliding shells
- Stomp chain from 100 to 8000 points, then a 1-UP
- `?` blocks (coin or mushroom) and breakable bricks
- Flag pole points by height, plus a time bonus (×50)
- Pause, Game Over, Life-Lost and Level Complete screens

</td>
<td width="50%" valign="top">

### 🔧 Engine
- Flicker-free **off-screen frame buffer** with VSync
- Custom **17-colour VGA DAC palette**
- One-way scrolling camera with a left-edge wall
- Sprites with transparency, mirroring and clipping
- Axis-separated tile collision plus rectangle overlap
- **32-bit score** with `ADD`/`ADC`, capped at 999,999
- Custom 8×8 bitmap font for the HUD and menus

</td>
</tr>
</table>

| Area | What it does | Implemented with |
|:--|:--|:--|
| 🎨 Graphics | 320×200 in 256 colours | VGA Mode 13h, `INT 10h`, DAC registers via `AX=1010h` |
| ⌨️ Input | Several keys held at once | Custom **INT 09h** ISR and a 128-byte `key_table` |
| ⏱️ Timing | Locked 30 FPS | **INT 08h** ISR, PIT channel 0 reload = 39772 |
| 🏃 Physics | Smooth sub-pixel motion | **8.8 fixed point**, `ADD`/`ADC` carry |
| 💥 Collision | No clipping into walls or floors | Axis-separated checks, `RectOverlap` |
| 🧮 Score | Up to 999,999 | `score_hi:score_lo`, repeated division by 10 |
| 🧭 Flow | Eight game states | Jump table `state_table` |

---

## 🌐 Live visuals

The animations in this README play by themselves. They are SVG files in the repository root, written as code with SMIL animation, so GitHub shows them moving without any image files or JavaScript.

| File | What moves |
|:--|:--|
| `hero.svg` | Mario runs across the title banner |
| `pipeline.svg` | A frame travels from the buffer to the screen, step by step |
| `interrupts.svg` | Timer ticks with `pit_acc` carries, and keys filling `key_table` |
| `fixedpoint.svg` | Mario moves 1.5 px per frame, with carry frames in yellow |
| `statemachine.svg` | A full playthrough lights up each state in turn |
| `level.svg` | World 1-1 scrolls under a one-way camera |

GitHub cannot run JavaScript inside a README. For the fully interactive version with a slider, clickable states and live key presses, open **`super-mario-engine.html`**.

| How to open it | Steps |
|:--|:--|
| 💻 Locally | Double-click `super-mario-engine.html` |
| 🌍 On GitHub Pages | Settings → Pages → deploy from the `main` branch, then open `https://muhammadsameer7220113.github.io/COAL_Project-Super-Mario-_BCS-3C_25F-0528_25F-0657_25F-0587/super-mario-engine.html` |

---

## 🏗️ Architecture

### 1 · Double-buffered VGA pipeline

Every frame is drawn off-screen and copied to video memory only during vertical retrace, so nothing flickers.

<div align="center">
<img src="pipeline.svg" width="100%" alt="Animated frame pipeline"/>
</div>


```mermaid
flowchart LR
    subgraph COM[".COM segment (CS = DS = SS)"]
        A["ORG 0x0100<br/>code and data<br/>map_orig 720 B, map_work<br/>sprites, key_table 128 B"]
    end
    subgraph DOS["DOS memory services"]
        B["INT 21h AH=4Ah<br/>resize to 64 KB"]
        C["INT 21h AH=48h<br/>BX=4000 paragraphs"]
    end
    subgraph FB["fb_seg: frame buffer, 64,000 B"]
        D["ClearBuffer<br/>REP STOSW"]
        E["DrawMap, DrawMushrooms,<br/>DrawEnemies, DrawMario"]
        F["DrawHUD<br/>row 0, 16 px"]
        D --> E --> F
    end
    subgraph VGA["VGA Mode 13h at 0xA000"]
        G["WaitVRetrace<br/>port 0x3DA bit 3"]
        H["CopyBufferToScreen<br/>REP MOVSW x 32,000"]
        G --> H
    end
    A --> B --> C -->|"fb_seg"| D
    F --> G
    H --> I(["320 x 200 display<br/>offset = y*256 + y*64 + x"])

    style COM fill:#1F3A5F,color:#fff,stroke:#1F3A5F
    style DOS fill:#4A4A68,color:#fff,stroke:#4A4A68
    style FB fill:#B85C1C,color:#fff,stroke:#B85C1C
    style VGA fill:#1E8449,color:#fff,stroke:#1E8449
```

### 2 · Interrupts and the 30 FPS loop

<div align="center">
<img src="interrupts.svg" width="100%" alt="Animated timer and keyboard interrupts"/>
</div>


```mermaid
sequenceDiagram
    autonumber
    participant KB as Keyboard port 0x60
    participant K9 as KeyboardISR INT 09h
    participant PIT as PIT channel 0 at 30 Hz
    participant T8 as TimerISR INT 08h
    participant MAIN as Main loop
    participant BIOS as Original BIOS INT 08h

    Note over MAIN: Startup saves the old vectors,<br/>installs both ISRs, sets PIT = 39772
    KB->>K9: scan code (make or break)
    K9->>K9: ignore 0xE0, update key_table
    K9-->>KB: EOI (OUT 20h, 20h)
    PIT->>T8: IRQ0 every 1/30 s
    T8->>T8: ticks++ and pit_acc += 39772
    alt pit_acc overflowed (carry)
        T8->>BIOS: far jump, keeps the DOS clock right
    else no carry
        T8-->>PIT: EOI
    end
    loop every frame
        MAIN->>MAIN: WaitTick
        MAIN->>MAIN: call state_table[game_state]
        MAIN->>MAIN: Esc check
    end
    Note over MAIN: Exit restores PIT rate, INT 08h, INT 09h,<br/>text mode, then INT 21h AH=4Ch
```

### 3 · What happens in one `ST_PLAYING` frame

```mermaid
flowchart TD
    A([WaitTick]) --> B{P pressed?}
    B -->|yes| Z([ST_PAUSED])
    B -->|no| C[MarioHorizontal]
    C --> D[MarioCollideX]
    D --> E[MarioVertical]
    E --> F[MarioCollideY]
    F --> G[UpdateMushrooms]
    G --> H[UpdateEnemies]
    H --> I[MarioVsEnemies]
    I --> J[CollectCoin]
    J --> K[UpdateInvuln and UpdateClock]
    K --> L[CheckFlag]
    L --> M[UpdateCamera]
    M --> N[DrawScene]
    N --> A

    style A fill:#049CD8,color:#fff
    style Z fill:#FBD000,color:#000
    style N fill:#43B047,color:#fff
```

### 4 · Eight-state machine

The main loop doubles `game_state` and calls `state_table[bx]`.

<div align="center">
<img src="statemachine.svg" width="100%" alt="Animated state machine"/>
</div>


```mermaid
stateDiagram-v2
    [*] --> ST_TITLE
    ST_TITLE --> ST_PLAYING: Enter on START GAME
    ST_TITLE --> [*]: Enter on EXIT, restore vectors

    ST_PLAYING --> ST_PAUSED: P
    ST_PAUSED --> ST_PLAYING: P

    ST_PLAYING --> ST_DYING: enemy hit as Small, pit, or time is 0
    ST_DYING --> ST_LIFELOST: about 2 s, lives remain
    ST_DYING --> ST_GAMEOVER: no lives left
    ST_LIFELOST --> ST_PLAYING: about 2 s, ResetLevel
    ST_GAMEOVER --> ST_TITLE: Enter

    ST_PLAYING --> ST_WIN: touch flag pole
    ST_WIN --> ST_COMPLETE: slide and walk, about 2 s
    ST_COMPLETE --> ST_TITLE: Enter

    ST_PLAYING --> ST_TITLE: Esc
    ST_PAUSED --> ST_TITLE: Esc
```

| ID | State | Responsibility |
|:-:|:--|:--|
| 0 | `ST_PLAYING` | Input, physics, collisions, enemies, HUD |
| 1 | `ST_DYING` | Death hop, fall, 60-frame timer |
| 2 | `ST_LIFELOST` | "WORLD 1-1" screen with remaining lives |
| 3 | `ST_GAMEOVER` | Final score, press Enter |
| 4 | `ST_TITLE` | Menu with edge-detected Up, Down and Enter |
| 5 | `ST_PAUSED` | Overlay, clock and physics frozen |
| 6 | `ST_WIN` | Slide down the pole, walk to the castle |
| 7 | `ST_COMPLETE` | Score, time bonus, final score |

---

## 🗺️ Level map

World 1-1 is a 60×12 grid of one-byte tile codes. The animation below scrolls the real map from `map_orig` with a one-way camera. The emoji grid underneath shows the whole level at once.

<div align="center">
<img src="level.svg" width="720" alt="Animated World 1-1 scroll"/>
</div>


<details open>
<summary><b>Show the full 960-pixel level</b> (scroll sideways)</summary>

<br/>

```
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🚩🟦🟦
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦⬜🟦🟦
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦⬜🟦🟦
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦⬜🟦🟦
🟦🟦🟦🟦🟦🟦🟦🟦🧱🧱🧱❓🧱❓🧱🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦❓🟦🟦🟦🟦🟦🧱❓🧱❓🧱🟦🟦🟦🧱🧱🧱🟦🟦🟦🟦🟦🟨🟦🟦🟦🟦⬜🟦🟦
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🪙🪙🪙🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟢🟢🟦🟦🟦🟦🟦🟦🟦🪙🪙🟦🪙🪙🪙🟦🟦🟦🟨🟨🟦🟦🟦🟦⬜🟦🟦
🟦🟦🟦🟦🪙🟦🪙🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟢🟢🟦🟦🟦🟦🟦🟩🟩🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟨🟨🟨🟦🟦🟦🟦⬜🧱🧱
🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟩🟩🟦🟦🟦🟦🟦🟩🟩🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟦🟨🟨🟨🟨🟦🟦🟦🟦🟨⬛🧱
🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟦🟦🟦🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟦🟦🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩🟩
🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟦🟦🟦🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟦🟦🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫🟫
```

| Tile | Meaning | Code | | Tile | Meaning | Code |
|:-:|:--|:-:|:-:|:-:|:--|:-:|
| 🟦 | Sky | `S` | | 🧱 | Brick or castle wall | `B`, `CW` |
| 🟩 🟫 | Grass and dirt | `G` | | ❓ | Coin or mushroom block | `Q`, `M` |
| 🟢 🟩 | Pipe top and body | `PIPE_*`, `PB*` | | 🟨 | Stair block | `T` |
| 🪙 | Coin | `C` | | 🚩 ⬜ | Flag and pole | `F` |
| ⬛ | Castle door | `CD` | | | | |

Pits are the sky tiles cutting through the ground at columns 20–22 and 42–43.

</details>

---

## 🧠 COAL concepts

### 📦 Stack parameter passing

The caller pushes arguments left to right. The callee builds a frame with `BP` and removes the arguments with `RET N`.

| Stack slot | Holds in `putpixel` | Meaning |
|:-:|:--|:--|
| `[BP+8]` | x | Parameter 1, pushed first |
| `[BP+6]` | y | Parameter 2 |
| `[BP+4]` | colour | Parameter 3, pushed last |
| `[BP+2]` | return address | Pushed by `CALL` |
| `[BP+0]` | saved `BP` | `BP` and `SP` point here |
| below | saved `AX`, `BX`, `DI`, `ES` | Registers the routine preserves |

| Procedure | Parameters | Cleanup |
|:--|:--|:-:|
| `putpixel` | x, y, colour | `RET 6` |
| `fillrect` | x, y, w, h, colour | `RET 10` |
| `ClearBuffer` | colour | `RET 2` |
| `DrawSprite` | x, y, sprite address, flags | `RET 8` |
| `DrawText` | x, y, string, colour | `RET 8` |
| `GetTile` | px, py | `RET 4` |
| `RectOverlap` | x1, y1, w1, h1, x2, y2, w2, h2 | `RET 16` |

### 🔢 8.8 fixed-point arithmetic

A signed 16-bit word holds whole pixels in the high byte `AH` and a fraction of 256 in the low byte `AL`.

<div align="center">
<img src="fixedpoint.svg" width="100%" alt="Animated 8.8 fixed point example"/>
</div>


```asm
mov  ax, [mario_vx]      ; 8.8 velocity
add  [mario_xf], al      ; add the fraction, CF = carry
mov  al, ah
cbw                      ; sign-extend the whole part
adc  [mario_x], ax       ; whole pixels plus carry
```

| Value | Hex word | `AH` | `AL` | Meaning |
|:--|:--|:-:|:-:|:-:|:--|
| `WALK_MAX` | `0x0180` | 1 | 128 | 1.5 px/frame |
| `RUN_MAX` | `0x0280` | 2 | 128 | 2.5 px/frame |
| `GRAVITY` | `0x0040` | 0 | 64 | 0.25 px/frame² |
| `JUMP_CUT` | `0xFE00` | −2 | 0 | −2.0 px/frame |
| `JUMP_V` | `0xFA00` | −6 | 0 | −6.0 px/frame |

| Constant | Hex | px/frame | Purpose |
|:--|:--|:-:|:--|
| `ACCEL` | `0x0020` | 0.125 | Horizontal acceleration |
| `BRAKE` | `0x0040` | 0.25 | Turning around |
| `FRICTION` | `0x0010` | 0.0625 | Slowing with no input |
| `FALL_MAX` | `0x0400` | 4.0 | Terminal velocity |
| `STOMP_V` / `STOMP_V_HOLD` | `0xFD00` / `0xFB80` | −3.0 / −4.5 | Stomp bounce, higher while holding Space |
| `DEATH_HOP` | `0xFB33` | about −4.8 | Hop at the start of a death |

### 🎯 Scoring

| Event | Points | Event | Points |
|:--|:--|--:|:--|--:|
| Coin | 200 | Kick a shell | 400 |
| Break a brick (Super) | 50 | Shell kills an enemy | 500 |
| Mushroom | 1000 | Flag pole | 100 – 5000 by height |
| Time bonus | time left × 50 | Stomp chain | 100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000, then 1-UP |

---

## ⚙️ Build & run

**Requirements:** [NASM](https://www.nasm.us/) and [DOSBox v0.74-3](https://www.dosbox.com/)

| Step | Command | Notes |
|:-:|:--|:--|
| 1️⃣ | `git clone https://github.com/muhammadsameer7220113/COAL_Project-Super-Mario-_BCS-3C_25F-0528_25F-0657_25F-0587.git` | Clone the repository |
| 2️⃣ | `cd COAL_Project-Super-Mario-_BCS-3C_25F-0528_25F-0657_25F-0587` | Enter the folder |
| 3️⃣ | `nasm -f bin mario.asm -o MARIO.COM` | Assemble. `art.asm` is included by `%include` |
| 4️⃣ | `mount c .` then `c:` inside DOSBox | Mount the project folder |
| 5️⃣ | `MARIO` | Play 🎉 |

```text
Z:\> mount c C:\path\to\project
Z:\> c:
C:\> MARIO
```

---

## 🕹️ Controls

| Key | Scan code | Action |
|:--|:--|:-:|:--|
| ⬅️ ➡️ | `4Bh` `4Dh` | Move left or right |
| ⇧ Left Shift | `2Ah` | Hold to run |
| ␣ Space | `39h` | Jump, hold for a higher jump |
| ⬆️ ⬇️ | `48h` `50h` | Move through the title menu |
| ↵ Enter | `1Ch` | Select, or continue on end screens |
| **P** | `19h` | Pause and resume |
| **Esc** | `01h` | Back to Title, or exit to DOS from Title |

### 🐞 Debug keys

| Key | Scan code | Effect |
|:-:|:-:|:--|
| `1` | `02h` | Time left becomes **5 seconds** |
| `2` | `03h` | Coins become **99** |
| `3` | `04h` | Become **Super Mario** |
| `4` | `05h` | Become **Small Mario** |

---

## 📂 Repository contents

| Path | Contents |
|:--|:--|
| 📄 `mario.asm` | Engine: ISRs, physics, collisions, state machine, level data |
| 🎨 `art.asm` | VGA palette, 16×16 sprites, Super Mario halves, tiles, dash glyph |
| 🌐 `super-mario-engine.html` | Fully interactive visual page, all drawn by code |
| 🎬 `*.svg` | Six animated SVGs used in this README |
| 💾 `MARIO.COM` | Build output of `nasm -f bin` |
| 📘 `README.md` | This file |

<details>
<summary><b>🧩 Module breakdown (15 modules)</b></summary>

<br/>

| # | Module | Owner | Key routines |
|:-:|:--|:--|:--|
| 1 | Program skeleton and memory | Abdur Rehman | `start`, DOS resize and alloc |
| 2 | VGA Mode 13h and palette | Abdur Rehman | `InitPalette`, `putpixel`, `fillrect` |
| 3 | Level map and tiles | Abdur Rehman | `ResetMap`, `DrawMap`, `GetTile`, `DrawTileBlit` |
| 4 | Sprites | Abdur Rehman | `DrawSprite` (mirror and clip) |
| 5 | Off-screen frame buffer | Abdur Rehman | `ClearBuffer`, `CopyBufferToScreen`, `WaitVRetrace` |
| 6 | One-way camera | Sameer | `UpdateCamera` |
| 7 | Keyboard ISR | Sameer | `InstallKeyboard`, `KeyboardISR`, `RestoreKeyboard` |
| 8 | Timer ISR | Sameer | `InstallTimer`, `TimerISR`, `SetTimerRate`, `WaitTick` |
| 9 | Fixed-point physics | Sameer | `MarioHorizontal`, `MarioVertical` |
| 10 | Collision detection | Sameer | `MarioCollideX/Y`, `IsSolid`, `SideSolid`, `RectOverlap` |
| 11 | Enemies and shells | Wajeeha | `UpdateEnemy`, `MarioVsEnemy`, `ShellKills`, `HitsEnemy` |
| 12 | Blocks, coins, mushroom | Wajeeha | `HitBlock`, `SpawnMushroom`, `CollectCoin`, `SetForm` |
| 13 | 32-bit score and HUD | Wajeeha | `AddScore`, `DrawScore`, `DrawNumber`, `DrawHUD` |
| 14 | State machine | Wajeeha | `state_table`, `State*` handlers |
| 15 | Win, lose and clean exit | Wajeeha | `CheckFlag`, `StateWin`, `CalcBonus`, exit path |

</details>

---

## 🔍 Design notes

<details>
<summary><b>🧠 Memory choices (<code>INT 21h AH=4Ah / 48h</code>)</b></summary>

<br/>

- A `.COM` program receives all free conventional memory. The game first **shrinks its block to 64 KB** with `INT 21h, AH=4Ah, BX=1000h`.
- It then **allocates 4000 paragraphs (64,000 bytes)** with `AH=48h` and stores the segment in `fb_seg`. This is the off-screen canvas for one 320×200 frame.
- Code and data share one segment (`CS = DS = SS`, `ORG 0x0100`). The two 720-byte level maps, sprites and the 128-byte `key_table` all live there.
- Pixel offsets use shifts, `y*256 + y*64 + x`, which avoids `MUL`.
- If either DOS call fails (carry set), the program exits with code 1 through `exit_fail`.

</details>

<details>
<summary><b>✨ Bonus features</b></summary>

<br/>

- ⏰ **Hurry blink:** below 100 seconds the TIME label turns red and the number blinks.
- 🚶 **Walking animation:** Small and Super Mario alternate between standing and running frames, with separate jump poses.
- 🪂 **Variable jump height:** releasing Space mid-jump clamps upward velocity to `JUMP_CUT`.
- 🐢 **Shell mechanics:** an 8-frame kick grace period, sliding shells that kill other enemies, and stationary shells until kicked.
- 🛡️ **Invulnerability blink:** 60 frames (about 2 s) after shrinking, Mario is drawn on alternate frames.
- 🏁 **Height-based flag score** and a time-bonus screen.
- 🎹 **Debug keys** for testing time, coins and form quickly.

</details>

<details>
<summary><b>📝 Deviations</b></summary>

<br/>

| Item | Deviation | Reason |
|:--|:--|:--|
| Enemy table | Fixed at `EN_MAX = 6` records of 16 bytes | Simple indexed traversal, no dynamic allocation |
| Mushrooms | At most `MUSH_MAX = 2` active, 12 bytes each | The level has only two mushroom blocks |
| HUD | A 16 px strip at the top, with a black 8 px band at the bottom | Keeps the HUD out of the tile area |

</details>

<details>
<summary><b>⚠️ Known limitations</b></summary>

<br/>

1. **Single level:** only World 1-1. A second map table and a pointer switch in `ResetLevel` would add more.
2. **No audio:** PC-speaker tones on port `0x61`, driven by the 30 Hz timer, could add sound effects.
3. **No saved high score:** DOS file calls (`INT 21h AH=3Ch/3Dh/3Fh/40h`) could store it on disk.
4. **Static enemy slots:** a maximum of 6. Recycling off-screen slots would allow longer levels.

</details>

---

## 🎓 Learning outcomes

| Member | What they mastered |
|:--|:--|
| **Abdur Rehman** | VGA Mode 13h linear addressing, DAC palette programming, stack-based parameters, string instructions (`REP STOSW`, `REP MOVSW`) |
| **Sameer** | Hooking and restoring hardware interrupts (INT 09h, INT 08h), PIT timing, 8.8 fixed-point motion and collision without floating point |
| **Wajeeha** | 32-bit `ADD`/`ADC` arithmetic, indexed record traversal, jump-table state machines, clean resource restoration on exit |

---

## 👥 Team

<div align="center">

| | Member | Roll No. | Modules | Focus |
|:-:|:--|:-:|:-:|:--|
| 🧱 | **Abdur Rehman** | `25F-0528` | 1 – 5 | Skeleton, VGA Mode 13h, tile map, sprites, frame buffer |
| ⚡ | **Sameer** | `25F-0657` | 6 – 10 | Camera, keyboard and timer ISRs, fixed-point physics, collisions |
| 🎯 | **Wajeeha** | `25F-0587` | 11 – 15 | Enemies, blocks, score and HUD, state machine, clean exit |

</div>

---

## 📚 References

1. Netwide Assembler (NASM) documentation: [nasm.us](https://www.nasm.us/)
2. Ralf Brown's Interrupt List (BIOS INT 10h, DOS INT 21h, hardware INT 08h and 09h)
3. Intel 8086/8088 Family User's Manual: instruction set and addressing modes
4. DOSBox v0.74-3 documentation: [dosbox.com](https://www.dosbox.com/)
5. EL2003 course slides and lab manual, FAST-NUCES

<div align="center">

**Lab Instructor:** Nayab Ayesha · **FAST-NUCES Chiniot-Faisalabad Campus** · **BCS-3C**

<sub>Original work in 16-bit x86 Assembly. No third-party game engines, C libraries or copied assembly sources were used.</sub>

⭐ **If you like this project, give the repo a star!** ⭐

</div>
