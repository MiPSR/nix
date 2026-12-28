# NixOS configurations
<p align="center"><img src="preview.jpg" alt="Preview" width="100%"></p>

This repository contains my personal NixOS configurations for various machines.

## Machines

### Laptop: roxy
An **HP EliteBook 845 G8** laptop with a **Ryzen 5 5650U**.
My main pc, a **Moonlight** client that plays gacha and rhythm games, also handles software development.

### Desktop: ui
A **B550** motherboard, **Ryzen 3 3300X** and **RX 480**.
My gaming and VR pc, and creates Wi-Fi AP for VR.

### Server: homura
An **OptiPlex 3040** with an **i7-6700**.
My home network router. Handles 3 ethernet ports and 2 Wi-Fi.

### Server: lana
An **A520** motherboard, **Ryzen 3 3100** and **GTX 1050 Ti**.
My home NAS and [Wolf](https://github.com/games-on-whales/wolf) server.

## Usage

Each machine picks one of three **profiles** (`pc`, `pc-eac`, `server`)
and adds the features it needs in `modules/hosts/<name>/host.nix`.

Nix **Flakes** manage the configurations, automatically selecting the correct
machine recipe based on the **hostname**.

## Shared across machines
- **Umbriel** compositor with the **Noctalia** shell on roxy and ui.
- **Linux Zen** kernel on roxy, **CachyOS EAC** kernel on ui, latest kernel on the servers.
- **Secure Boot** with **Lanzaboote** on roxy and the servers; ui uses the CachyOS signed EAC boot chain.
- Locale is set to `en_US.UTF-8`, with regional settings in `fr_FR`.

## Shell aliases

Defined for the **fish** shell.

### Desktop maintenance
* `fix-audio`: restarts PipeWire and PipeWire PulseAudio.

### NixOS management
* `nf`: updates the flake lock from `~/code/nix`.
* `np`: pulls the latest changes into `~/code/nix`.
* `ns`: rebuilds the system from `~/code/nix` and applies it instantly.
* `nb`: rebuilds the system from `~/code/nix` and applies it after reboot.
* `nt`: rebuilds the system from `~/code/nix` and applies it temporarily.
* `cln`: cleans the system by removing old generations and optimising the Nix store.

### Laziness
* `ai`: switches to the `kzk` user (roxy only).
* `ff`: `fastfetch`.
* `homura`: SSH into the homura server (roxy only).
* `l`: list files.
* `la`: list all files (`ls -a`).
* `ll`: list files in long format (`ls -l`).
* `lla`: list all files in long format (`ls -la`).
