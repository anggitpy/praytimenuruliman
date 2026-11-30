# PrayTime 3D Digital Signage

Offline 3D mosque pavilion signage for **Masjid Nurul Iman Pondok Bambu**.
Built with Three.js and a CSS3D board overlay; prayer times are calculated locally
with `praytime.js`. No internet is required at runtime.

## Repository contents

| File | Purpose |
| --- | --- |
| `signage.html` | Main 3D signage page |
| `index.html` / `praytime.js` | Original schedule page and prayer-time library |
| `server.js` | Minimal offline static server (Node.js, port 8787) |
| `vendor/three/` | Bundled Three.js modules (offline) |
| `start.bat` | Windows / Edge kiosk starter |
| `start.sh` | Ubuntu kiosk launcher (server + browser supervisor) |
| `install-ubuntu-kiosk.sh` | Installs GNOME autostart entry and keeps the screen awake |
| `enable-autologin.sh` | Optional one-time GDM auto-login setup (needs sudo) |
| `PERF` notes (below) | Performance profile and URL switches |

## Manual run (any desktop OS)

Serve the directory over HTTP, then open `http://127.0.0.1:8787/signage.html`.
A local server is required because ES modules do not work from `file://`.

```bash
# From this directory
python3 -m http.server 8787 --bind 127.0.0.1
```

Then open the URL in a browser. On Windows, simply double-click `start.bat`.

## Ubuntu kiosk setup

Tested on Ubuntu with GNOME (Wayland), Node via nvm, Google Chrome and Firefox.

### 1. Install the autostart entry

```bash
cd ~/signage
./install-ubuntu-kiosk.sh
```

This:

- creates `~/.config/autostart/praytime-signage.desktop`
- runs `start.sh` 5 seconds after each GUI login
- disables GNOME idle blanking, screen locking and AC sleep

### 2. Enable auto-login (needed for unattended reboot)

Autostart only runs after a user session exists. Enable GDM auto-login once:

```bash
cd ~/signage
sudo ./enable-autologin.sh
```

It backs up `/etc/gdm3/custom.conf` before editing it. Reboot to apply.

### 3. Reboot

After reboot the station should log in automatically, start the local server,
and open `signage.html` fullscreen in kiosk mode.

### Test without rebooting

```bash
~/signage/start.sh
```

The launcher will take over the screen. Press `Ctrl+C` in the terminal to stop it.

## How `start.sh` works

1. Loads nvm so a Node installation from `~/.nvm` is visible.
2. Checks that `http://127.0.0.1:8787/signage.html` responds.
   - If not, it starts `node server.js`.
   - If Node is unavailable, it falls back to `python3 -m http.server`.
3. Waits for the server to be ready.
4. Launches Chrome, Chromium or Firefox in kiosk mode.
5. If the browser exits, it restarts it after 3 seconds.

Logs go to `/tmp/praytime-signage.log`.

### Configuration

Environment variables can be set in the `.desktop` `Exec` line:

| Variable | Default | Description |
| --- | --- | --- |
| `SIGNAGE_PORT` | `8787` | Local HTTP port |
| `SIGNAGE_BROWSER` | auto | Force a browser, e.g. `firefox` |
| `SIGNAGE_PROFILE` | `~/.cache/praytime-signage-kiosk` | Browser profile directory |
| `SIGNAGE_LOG` | `/tmp/praytime-signage.log` | Log file |
| `SIGNAGE_FPS` | unset | Set to `1` to show the FPS meter |

Example `.desktop` line with Firefox and the FPS meter:

```ini
Exec=env SIGNAGE_BROWSER=firefox SIGNAGE_FPS=1 /home/anggitpy/signage/start.sh
```

## Display URL switches

Append these to the signage URL:

- `?quality=high` — restore full-quality rendering (MSAA, 2× pixel ratio,
  automatically updating shadows).
- `?fps=1` — show a live FPS meter with the canvas resolution.

The default is the optimized **performance** profile for integrated GPUs such as
Intel HD 530: MSAA off, pixel ratio capped at 1, and the shadow map refreshed
only when the prayer-window light moves. In local profiling this raised FPS from
roughly 47 to 57–60 at a 1920×1080 internal canvas.

## Troubleshooting

- **Blank page / cannot load modules** — confirm the server is running:
  `curl -I http://127.0.0.1:8787/signage.html`, then check `/tmp/praytime-signage.log`.
- **Port already in use** — `ss -ltnp | grep 8787`. Stop the conflicting process
  or set `SIGNAGE_PORT` to another port.
- **No kiosk after reboot** — verify auto-login is enabled in
  `/etc/gdm3/custom.conf` and that
  `~/.config/autostart/praytime-signage.desktop` exists.
- **Chrome kiosk issues on Wayland** — use Firefox:
  `Exec=env SIGNAGE_BROWSER=firefox /home/anggitpy/signage/start.sh`.
- **Screen still sleeps** — re-run `./install-ubuntu-kiosk.sh` and check
  `gsettings get org.gnome.desktop.session idle-delay` (should be `0`).
- **"The login keyring did not get unlocked"** — auto-login has no password to
  unlock the GNOME keyring. The kiosk launcher already passes Chrome
  `--password-store=basic`, so the signage browser should not trigger it. If
  another app still asks, open **Passwords and Keys**, right-click **login**,
  choose **Change Password**, enter your account password once, then leave the
  new password blank and confirm "Store password unencrypted".
