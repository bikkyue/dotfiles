# Hatsuyuki（Arch Linux）: アプリ本体は pacman、設定ファイルは Home Manager で管理する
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
  };

  # waybarのボタンから呼び出す、音声の出力先の切り替えスクリプト
  home.file.".local/bin/audio-switch" = {
    source = ./audio-switch;
    executable = true;
  };
}
