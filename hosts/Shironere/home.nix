{ config, pkgs, ... }:

let
  mountPoint = "${config.home.homeDirectory}/box";
in
{
  imports = [
    ../../home.nix
  ];

  home.packages = [ pkgs.rclone ];

  # rclone: Box を暗号化（crypt）して ~/box にマウントし、Samba の [box] 共有で配信する（共有設定は nixos-config）
  # 事前に `rclone config create box box token '<rclone authorize box の出力>'` で認証しておく
  # 続けて `rclone config` で box:encrypted を包む crypt リモート box-crypt を作る
  # crypt のパスワードと salt を失うと復号できないため、別の場所に控えておく
  # ログアウト中も動かすため `loginctl enable-linger` が必要
  systemd.user.services.rclone-box = {
    Unit = {
      Description = "Mount Box with rclone";
      After = [ "network-online.target" ];
    };
    Service = {
      Type = "notify";
      # fusermount3 は NixOS の setuid ラッパーを使う
      Environment = [ "PATH=/run/wrappers/bin" ];
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${mountPoint}";
      ExecStart = builtins.concatStringsSep " " [
        "${pkgs.rclone}/bin/rclone mount box-crypt: ${mountPoint}"
        "--allow-other"
        "--vfs-cache-mode full"
        "--vfs-cache-max-size 50G"
      ];
      ExecStop = "/run/wrappers/bin/fusermount3 -u ${mountPoint}";
      Restart = "on-failure";
      RestartSec = 30;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
