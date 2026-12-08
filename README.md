# dotfiles

```
flake.nix               inputs and the two machines
hosts/firelink/         NixOS system: boot, disk, network, ssh, desktop (system side)
hosts/lothric/          nix-darwin (Mac)
modules/                NixOS modules shared by hosts: nix settings, generation label
home/firelink/          Home Manager for samuel@firelink: git, zsh, secrets, Hyprland, Firefox, Ghostty, Zed
home/lothric/           Home Manager for the Mac
config/                 plain config files: ghostty and git (Mac), zellij (Mac and firelink)
```

## firelink

```sh
sudo nixos-rebuild switch --flake .#firelink
```

SSH only answers over Tailscale (`hosts/firelink/ssh.nix`).

Secrets come from the `Nix` vault in 1Password through opnix
(`home/firelink/secrets.nix`). The service account token lives in
`~/.config/opnix/token`, never in the repo.
