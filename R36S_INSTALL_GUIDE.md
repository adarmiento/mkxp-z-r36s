# Play Pokémon Infinite Fusion 2 (Hoenn) on R36S — Beginner's Guide

This step-by-step guide shows how to run **Pokémon Infinite Fusion 2 (Hoenn)** smoothly on an **R36S / S36N** handheld with fast startup times, no intro lag, optional button swap (Nintendo layout), and optional **Italian translation**.

No coding experience needed — just copy and paste the commands below!

---

## What you need

1. An **R36S / S36N** handheld with ArkOS (or compatible OS) and its **SD card** inserted into your computer.
2. **Pokémon Infinite Fusion 2 (Hoenn)** downloaded on your computer (official repo: <https://github.com/infinitefusion/infinitefusion-hoenn-public>).
3. **The `mkxp-z-r36s` engine** (includes the fast-boot optimizer and PortMaster exit hotkey):
   - Fork with all fixes merged: <https://github.com/adarmiento/mkxp-z-r36s>
   - Upstream repo: <https://github.com/Periko21/mkxp-z-r36s>
4. **The patched scripts** (all 13 performance/bugfix PRs + button swap + Italian support):
   - Fork with everything merged: <https://github.com/adarmiento/scripts>
5. *(Optional, for Italian language)* The Italian assets (`Data/italian.dat`, `Data/pokedex/all_entries_it.json`, `Graphics/Localized/it/`):
   - Fork with Italian translation merged: <https://github.com/adarmiento/infinitefusion-hoenn-public/tree/releases>
6. **Ruby** installed on your computer (used once to optimize the game files so it boots in seconds instead of 60+ seconds):
   - **Windows:** download **Ruby+Devkit** from <https://rubyinstaller.org/> and keep the default options.
   - **Mac:** Ruby is already installed! (Or install a newer version via Homebrew: `brew install ruby`).
   - **Linux:** install it with `sudo apt install ruby` (Ubuntu/Debian) or your package manager.

---

## Step 1 — Copy the game files to your SD card

Put your R36S SD card into your computer and open the **`ports`** folder (on the `EASYROMS` partition).

1. Follow the base installation in [`mkxp-z-r36s`](https://github.com/adarmiento/mkxp-z-r36s) so you have the port folder (for example: `ports/mkxp-fusion2/`).
2. Copy the Pokémon Infinite Fusion 2 game files (`Data/`, `Graphics/`, `Audio/`, `Fonts/`) into `ports/mkxp-fusion2/`.

---

## Step 2 — Apply the patched scripts & optimizer

Replace `GAME_DIR` below with the path to your game folder on the SD card (for example, `E:\ports\mkxp-fusion2` on Windows or `/Volumes/EASYROMS/ports/mkxp-fusion2` on Mac).

### Windows (PowerShell)

Open **PowerShell** (Start menu → type `PowerShell` → Enter) and paste these commands one line at a time:

```powershell
git clone https://github.com/adarmiento/scripts.git "$HOME\if-scripts"
git clone https://github.com/adarmiento/mkxp-z-r36s.git "$HOME\mkxp-z-r36s"

# Copy all patched scripts into your game folder
Copy-Item -Path "$HOME\if-scripts\*" -Destination "E:\ports\mkxp-fusion2\Data\Scripts" -Recurse -Force

# Optimize startup speed (add --skip-intro to skip the intro video on boot)
ruby "$HOME\mkxp-z-r36s\tools\optimize-infinite-fusion.rb" --skip-intro "E:\ports\mkxp-fusion2"
```

### Mac / Linux (Terminal)

Open **Terminal** and paste:

```bash
git clone https://github.com/adarmiento/scripts.git ~/if-scripts
git clone https://github.com/adarmiento/mkxp-z-r36s.git ~/mkxp-z-r36s

# Set this to your SD card game folder path:
GAME_DIR="/Volumes/EASYROMS/ports/mkxp-fusion2"   # Linux example: /media/$USER/EASYROMS/ports/mkxp-fusion2

# Copy all patched scripts into your game folder
cp -R ~/if-scripts/* "$GAME_DIR/Data/Scripts/"

# Optimize startup speed (add --skip-intro to skip the intro video on boot)
ruby ~/mkxp-z-r36s/tools/optimize-infinite-fusion.rb --skip-intro "$GAME_DIR"
```

> **Tip:** Want the intro video back later? Just delete the empty `skip-intro.txt` file inside your game folder.

---

## Step 3 — (Optional) Add Italian language

If you want to play in Italian, download these 3 items from [`adarmiento/infinitefusion-hoenn-public` (`releases` branch)](https://github.com/adarmiento/infinitefusion-hoenn-public/tree/releases) and copy them into your game folder:

1. `Data/italian.dat` → `<GAME_DIR>/Data/italian.dat`
2. `Data/pokedex/all_entries_it.json` → `<GAME_DIR>/Data/pokedex/all_entries_it.json`
3. `Graphics/Localized/it/` → `<GAME_DIR>/Graphics/Localized/it/`

Then in-game open **Options → System & Audio Options → Language → Italiano** (or pick **Language** on the load screen).

---

## Step 4 — Play on your R36S!

1. Safely eject the SD card and put it back into your R36S.
2. Open **Ports** and launch **Pokémon Infinite Fusion 2**.
3. **Useful options inside the game:**
   - **Swap Confirm/Cancel:** *Options → System & Audio Options → Swap Confirm/Cancel* (switch to Nintendo / Game Boy button layout).
   - **Swap Cancel/Run:** *Options → System & Audio Options → Swap Cancel/Run*.
   - **Quick exit:** use your PortMaster exit hotkey configured by `mkxp-z-r36s`.

---

## Links

- **All script fixes + Italian hooks + unit tests:** <https://github.com/adarmiento/scripts>
- **R36S engine + startup optimizer + hotkey:** <https://github.com/adarmiento/mkxp-z-r36s>
- **Italian localization assets (Hoenn):** <https://github.com/adarmiento/infinitefusion-hoenn-public/tree/releases>
- **Upstream scripts repo:** <https://github.com/infinitefusion/scripts>
- **Upstream R36S port:** <https://github.com/Periko21/mkxp-z-r36s>
- **Official Infinite Fusion Discord:** <https://discord.gg/infinitefusion>
