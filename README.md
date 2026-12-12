# hyprland-use

A [Pi](https://pi.dev) skill for inspecting and operating a Hyprland desktop on
NixOS. It uses `hyprctl` to find windows, `grim` to see them, `wlrctl` to point
and click, and `wtype` or `xdotool` to type on Wayland or XWayland respectively.

## Install

From a checkout, run `pi install "$PWD"` and keep the checkout in place.
Or install directly from Git, replacing `OWNER` and `COMMIT` with the repository
owner and a revision you trust:

```sh
pi install git:github.com/OWNER/hyprland-use@COMMIT
```

Start Pi inside Hyprland, or run `/reload` in an existing session. Try:

```text
/skill:hyprland-use Which of my windows are running under XWayland?
```

Enable Nix flakes and have `hyprctl` on `PATH`. The skill uses its own
`flake.lock` for the other tools. No root, input daemon, or `/dev/uinput` needed.
**This controls your live desktop**, not a sandbox. Review the skill before use.

## Without Pi

From the checkout, run `nix shell` for the toolkit or `nix flake check` to test
it without capturing the screen or sending input.

[MIT](LICENSE) © 2026 John Jorgensen. Built with help from GPT-Astra.
