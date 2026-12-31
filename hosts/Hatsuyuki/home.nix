# Hatsuyuki（Arch Linux）: アプリ本体は pacman、設定ファイルは Home Manager で管理する
{ config, ... }:

{
  imports = [
    ../../home.nix
    ./fcitx5.nix
    ./waybar.nix
  ];

  xdg.configFile = {
    "niri/config.kdl".source = ./config.kdl;
    "alacritty/alacritty.toml".source = ./alacritty.toml;
    "fuzzel/fuzzel.ini".source = ./fuzzel.ini;
    "fontconfig/fonts.conf".source = ./fonts.conf;

    # リモート操作（システム側の設定は setup-remote.sh）
    "sunshine/sunshine.conf".source = ./sunshine.conf;
    # pacman で入れた Sunshine をグラフィカルセッションの開始時に起動する
    "systemd/user/graphical-session.target.wants/app-dev.lizardbyte.app.Sunshine.service".source =
      config.lib.file.mkOutOfStoreSymlink "/usr/lib/systemd/user/app-dev.lizardbyte.app.Sunshine.service";
  };

  # waybarのボタンから呼び出す、音声の出力先の切り替えスクリプト
  home.file.".local/bin/audio-switch" = {
    source = ./audio-switch;
    executable = true;
  };
}
