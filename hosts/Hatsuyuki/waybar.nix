{
  xdg.configFile."waybar/config".text = builtins.toJSON {
    position = "bottom";
    layer = "top";
    height = 48;
    spacing = 6;
    margin-bottom = 6;
    margin-left = 6;
    margin-right = 6;
    modules-left = [
      "custom/launcher"
      "custom/home"
      "custom/firefox"
      "custom/files"
      "custom/terminal"
      "custom/separator-apps"
      "wlr/taskbar"
    ];
    modules-right = [
      "cpu"
      "memory"
      "custom/gpu"
      "disk"
      "custom/separator-workspaces"
      "niri/workspaces"
      "tray"
      "wireplumber"
      "custom/audio-switch"
      "clock"
      "custom/power"
    ];

    "custom/launcher" = {
      format = "󰍉";
      tooltip = "Applications";
      on-click = "fuzzel";
    };
    "custom/home" = {
      format = "";
      tooltip = "Show desktop (right-click: previous workspace)";
      on-click = "niri msg action focus-workspace desktop";
      on-click-right = "niri msg action focus-workspace-previous";
    };
    "custom/firefox" = {
      format = "";
      tooltip = "Firefox";
      on-click = "firefox";
    };
    "custom/files" = {
      format = "";
      tooltip = "Files";
      on-click = "cosmic-files";
    };
    "custom/terminal" = {
      format = "";
      tooltip = "Terminal";
      on-click = "alacritty --working-directory /home/bikkyue";
    };
    "custom/separator-apps" = {
      format = "│";
      tooltip = false;
    };
    "custom/separator-workspaces" = {
      format = "│";
      tooltip = false;
    };
    cpu = {
      format = " {usage}%";
      tooltip-format = "CPU使用率: {usage}%";
      interval = 2;
    };
    memory = {
      format = " {percentage}%";
      tooltip-format = "メモリ: {used:0.1f} / {total:0.1f} GiB";
      interval = 2;
    };
    disk = {
      format = " {percentage_used}%";
      tooltip-format = "ディスク（{path}）: {used} / {total}";
      interval = 30;
      path = "/";
    };
    "custom/gpu" = {
      exec = "nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits";
      format = "󰢮 {}%";
      tooltip-format = "GPU使用率: {}%";
      interval = 2;
    };
    "wlr/taskbar" = {
      format = "{icon}";
      icon-size = 24;
      tooltip-format = "{title}";
      on-click = "activate";
      on-click-middle = "close";
    };
    "niri/workspaces" = {
      format = "{icon}";
      format-icons.desktop = "";
    };
    tray = {
      icon-size = 18;
      spacing = 8;
    };
    wireplumber = {
      format = "{icon} {volume}%";
      format-muted = "󰖁";
      format-icons = [
        ""
        ""
        ""
      ];
      on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      on-scroll-up = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
      on-scroll-down = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
    };
    "custom/audio-switch" = {
      format = "󰓃";
      tooltip-format = "音声の出力先を切り替え";
      on-click = "/home/bikkyue/.local/bin/audio-switch";
    };
    clock = {
      format = "{:%H:%M}";
      # スクロールで前後の月に移動し、右クリックで今月に戻る
      tooltip-format = "{:%Y-%m-%d %A}\n\n<tt>{calendar}</tt>";
      calendar.format.today = "<span color='#89b4fa'><b><u>{}</u></b></span>";
      actions = {
        on-scroll-up = "shift_down";
        on-scroll-down = "shift_up";
        on-click-right = "shift_reset";
      };
    };
    "custom/power" = {
      format = "󰐥";
      tooltip-format = "電源メニュー";
      on-click = "/home/bikkyue/.local/bin/power-menu";
    };
  };

  xdg.configFile."waybar/style.css".text = ''
    * {
      border: none;
      border-radius: 0;
      font-family: monospace;
      font-size: 14px;
      min-height: 0;
    }

    window#waybar {
      background: rgba(20, 22, 28, 0.72);
      color: #e6e9ef;
      border-radius: 14px;
      opacity: 1;
    }

    .modules-left {
      padding-left: 8px;
    }

    #custom-launcher,
    #custom-home,
    #custom-firefox,
    #custom-files,
    #custom-terminal,
    #cpu,
    #memory,
    #custom-gpu,
    #disk,
    #taskbar button,
    #workspaces button,
    #tray,
    #wireplumber,
    #custom-audio-switch,
    #clock,
    #custom-power {
      padding: 0 12px;
      margin: 5px 0;
      border-radius: 10px;
    }

    #custom-separator-apps,
    #custom-separator-workspaces {
      padding: 0 3px;
      color: rgba(230, 233, 239, 0.45);
    }

    #custom-launcher:hover,
    #custom-home:hover,
    #custom-firefox:hover,
    #custom-files:hover,
    #custom-terminal:hover,
    #custom-audio-switch:hover,
    #custom-gpu:hover,
    #custom-power:hover,
    #cpu:hover,
    #memory:hover,
    #disk:hover,
    #taskbar button:hover,
    #workspaces button:hover {
      background: rgba(255, 255, 255, 0.12);
    }

    /* GTK の既定の最小幅があると、中の文字が左に寄る */
    #workspaces button {
      min-width: 0;
      padding: 0 16px;
      color: #e6e9ef;
    }

    #taskbar button.active,
    #workspaces button.active {
      background: #89b4fa;
      color: #111318;
    }

    #taskbar button.minimized {
      opacity: 0.55;
    }

    #clock {
      font-weight: bold;
    }

    #custom-power {
      margin-right: 6px;
    }

    #wireplumber.muted {
      opacity: 0.55;
    }
  '';
}
