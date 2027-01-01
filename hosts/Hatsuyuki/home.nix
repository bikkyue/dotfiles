# Hatsuyuki（Arch Linux）: アプリ本体は pacman、設定ファイルは Home Manager で管理する
{ config, lib, ... }:

let
  # vimで開くファイルの種類（HTMLとPDFはブラウザのまま）
  textMimeTypes = [
    "text/plain"
    "text/markdown"
    "text/csv"
    "text/css"
    "text/javascript"
    "text/org"
    "text/rust"
    "text/vnd.trolltech.linguist" # .ts はこの種類と判定される
    "text/x-c++hdr"
    "text/x-c++src"
    "text/x-chdr"
    "text/x-csrc"
    "text/x-go"
    "text/x-java"
    "text/x-log"
    "text/x-lua"
    "text/x-makefile"
    "text/x-nix"
    "text/x-patch"
    "text/x-python"
    "text/x-rst"
    "text/x-shellscript"
    "text/x-tex"
    "application/json"
    "application/toml"
    "application/x-shellscript"
    "application/xml"
    "application/yaml"
  ];
in
{
  imports = [
    ../../home.nix
    ./fcitx5.nix
    ./session.nix
    ./waybar.nix
  ];

  xdg.configFile = {
    "niri/config.kdl".source = ./config.kdl;
    "alacritty/alacritty.toml".source = ./alacritty.toml;
    "fuzzel/fuzzel.ini".source = ./fuzzel.ini;
    "fontconfig/fonts.conf".source = ./fonts.conf;

    # mimeapps.list はアプリが書き込むため管理せず、優先度の高い niri 用のファイルに書く
    "niri-mimeapps.list".text = lib.generators.toINI { } {
      "Default Applications" = lib.genAttrs textMimeTypes (_: "vim-alacritty.desktop");
    };

    # リモート操作（システム側の設定は setup-remote.sh）
    "sunshine/sunshine.conf".source = ./sunshine.conf;
    # pacman で入れた Sunshine をグラフィカルセッションの開始時に起動する
    "systemd/user/graphical-session.target.wants/app-dev.lizardbyte.app.Sunshine.service".source =
      config.lib.file.mkOutOfStoreSymlink "/usr/lib/systemd/user/app-dev.lizardbyte.app.Sunshine.service";
  };

  # ファイルマネージャーなどから、alacrittyでvimを開く
  xdg.desktopEntries.vim-alacritty = {
    name = "Vim (Alacritty)";
    genericName = "Text Editor";
    exec = "alacritty -e vim %F";
    icon = "gvim";
    categories = [
      "Utility"
      "TextEditor"
    ];
    mimeType = textMimeTypes;
  };

  # ~/.local/bin のスクリプト（alcom など）を /usr/bin より優先する
  programs.zsh.initContent = ''
    typeset -U path
    path=("$HOME/.local/bin" $path)
  '';

  # waybarのボタンから呼び出す、音声の出力先の切り替えスクリプト
  home.file.".local/bin/audio-switch" = {
    source = ./audio-switch;
    executable = true;
  };

  # waybarのボタンから呼び出す、電源メニュー
  home.file.".local/bin/power-menu" = {
    source = ./power-menu;
    executable = true;
  };
}
