# niri のセッションで常駐するもの（壁紙、自動ロック、通知、認証）
{ config, ... }:

let
  # pacman で入れたパッケージ付属のユニットを、グラフィカルセッションの開始時に起動する
  packagedUnit = name: {
    name = "systemd/user/graphical-session.target.wants/${name}";
    value.source = config.lib.file.mkOutOfStoreSymlink "/usr/lib/systemd/user/${name}";
  };

  sessionService = description: unit: service: {
    Unit = {
      Description = description;
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      Requisite = [ "graphical-session.target" ];
    }
    // unit;
    Service = {
      Restart = "on-failure";
    }
    // service;
    Install.WantedBy = [ "graphical-session.target" ];
  };
in
{
  systemd.user.services = {
    # 壁紙は ~/Pictures/wallpaper.png に置く（なければ何もしない）
    swaybg = sessionService "Wallpaper" { ConditionPathExists = "%h/Pictures/wallpaper.png"; } {
      ExecStart = "/usr/bin/swaybg -m fill -i %h/Pictures/wallpaper.png";
    };

    # 10分の放置とスリープ前にロックし、放置時はその1秒後に消灯する。
    # hyprlock は解除まで終了しないので、niri 経由で起動して swayidle を待たせない
    # （swayidle の再起動に巻き込まれて hyprlock が終了するのも防ぐ）
    swayidle =
      let
        lock = "pidof hyprlock || niri msg action spawn -- hyprlock";
      in
      sessionService "Idle manager" { } {
        ExecStart = "/usr/bin/swayidle -w timeout 600 '${lock}' timeout 601 'niri msg action power-off-monitors' before-sleep '${lock}; sleep 1'";
      };
  };

  xdg.configFile = {
    "hypr/hyprlock.conf".source = ./hyprlock.conf;
  }
  // builtins.listToAttrs (
    map packagedUnit [
      "mako.service"
      "plasma-polkit-agent.service"
    ]
  );
}
