{ pkgs, ... }:

let
  # Paired Bluetooth devices in a fuzzel menu: picking one connects it, or
  # disconnects it if it's already connected (highlighted icon = connected).
  # The last entry turns the adapter on or off.
  bluetooth-menu = pkgs.writeShellApplication {
    name = "bluetooth-menu";
    runtimeInputs = with pkgs; [ bluez fuzzel libnotify gnugrep coreutils ];
    text = ''
      powered=$(bluetoothctl show | grep -q 'Powered: yes' && echo yes || echo no)

      macs=()
      names=()
      connected=()
      entries=()
      if [ "$powered" = yes ]; then
        while read -r _ mac name; do
          macs+=("$mac")
          names+=("$name")
          if bluetoothctl info "$mac" | grep -q 'Connected: yes'; then
            connected+=(yes)
            entries+=("󰂱  $name")
          else
            connected+=(no)
            entries+=("󰂯  $name")
          fi
        done < <(bluetoothctl devices Paired)
        entries+=("󰂲  Turn Bluetooth off")
      else
        entries+=("󰂯  Turn Bluetooth on")
      fi

      i=$(printf '%s\n' "''${entries[@]}" \
        | fuzzel --dmenu --index --minimal-lines --width 36 --prompt '󰂯  ') || exit 0

      if [ "$i" -ge "''${#macs[@]}" ]; then
        if [ "$powered" = yes ]; then
          bluetoothctl power off >/dev/null
        else
          bluetoothctl power on >/dev/null
        fi
        exit 0
      fi

      mac=''${macs[$i]}
      name=''${names[$i]}
      if [ "''${connected[$i]}" = yes ]; then
        bluetoothctl disconnect "$mac" >/dev/null
        notify-send -a Bluetooth "Disconnected" "$name"
      else
        notify-send -a Bluetooth "Connecting…" "$name"
        if timeout 30 bluetoothctl connect "$mac" >/dev/null; then
          notify-send -a Bluetooth "Connected" "$name"
        else
          notify-send -a Bluetooth -u critical "Couldn't connect" "$name"
        fi
      fi
    '';
  };
in
{
  home.packages = [ bluetooth-menu ];

  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings.main = {
      layer = "top";
      position = "top";
      height = 30;
      margin-top = 6;
      margin-left = 8;
      margin-right = 8;
      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "hyprland/window" ];
      modules-right = [ "tray" "bluetooth" "pulseaudio" "cpu" "memory" "clock" ];

      clock = {
        format = "󰥔  {:%a %d %b  %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
      };
      bluetooth = {
        format = "󰂯";
        format-off = "󰂲";
        format-disabled = "󰂲";
        format-connected = "󰂱  {device_alias}";
        max-length = 24;
        tooltip-format = "Bluetooth: nothing connected";
        tooltip-format-off = "Bluetooth off";
        tooltip-format-connected = "{device_enumerate}";
        tooltip-format-enumerate-connected = "{device_alias}";
        on-click = "${bluetooth-menu}/bin/bluetooth-menu";
      };
      pulseaudio = {
        format = "{icon}  {volume}%";
        format-muted = "󰖁  muted";
        format-icons = {
          headphone = "󰋋";
          default = [ "󰕿" "󰖀" "󰕾" ];
        };
        on-click = "pavucontrol";
      };
      cpu.format = "󰻠  {usage}%";
      memory.format = "󰍛  {percentage}%";
      tray.spacing = 8;
    };

    # Gruvbox dark, like the Hyprland borders: modules are pills on a
    # translucent bar, the focused workspace in yellow.
    style = ''
      * {
        font-family: "Iosevka Nerd Font";
        font-size: 13px;
        min-height: 0;
        border: none;
        border-radius: 0;
      }

      window#waybar {
        background: alpha(#282828, 0.92);
        color: #ebdbb2;
        border-radius: 8px;
      }

      tooltip {
        background: #282828;
        border: 1px solid #504945;
        border-radius: 6px;
      }
      tooltip label {
        color: #ebdbb2;
      }

      #workspaces {
        margin: 4px 4px;
      }
      #workspaces button {
        padding: 0 8px;
        margin: 0 2px;
        color: #a89984;
        background: transparent;
        border-radius: 6px;
      }
      #workspaces button:hover {
        background: #3c3836;
        box-shadow: none;
        text-shadow: none;
      }
      #workspaces button.active {
        color: #282828;
        background: #d79921;
      }
      #workspaces button.urgent {
        color: #282828;
        background: #cc241d;
      }

      #window {
        color: #d5c4a1;
      }

      #tray,
      #bluetooth,
      #pulseaudio,
      #cpu,
      #memory,
      #clock {
        padding: 0 10px;
        margin: 4px 3px;
        background: #3c3836;
        border-radius: 6px;
      }
      #clock {
        margin-right: 4px;
        color: #fabd2f;
      }

      #bluetooth.connected {
        color: #83a598;
      }
      #bluetooth.off,
      #bluetooth.disabled,
      #pulseaudio.muted {
        color: #928374;
      }
      #bluetooth:hover,
      #pulseaudio:hover {
        background: #504945;
      }
    '';
  };

  # Fuzzel (app launcher and the Bluetooth menu) in the same colors.
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "Iosevka Nerd Font:size=12";
        lines = 10;
        horizontal-pad = 16;
        vertical-pad = 12;
        inner-pad = 8;
      };
      colors = {
        background = "282828f2";
        text = "ebdbb2ff";
        prompt = "d79921ff";
        input = "ebdbb2ff";
        placeholder = "928374ff";
        match = "fabd2fff";
        selection = "504945ff";
        selection-text = "fbf1c7ff";
        selection-match = "fabd2fff";
        border = "d79921ff";
      };
      border = {
        width = 2;
        radius = 8;
      };
    };
  };
}
