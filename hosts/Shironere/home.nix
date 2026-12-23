{ config, pkgs, ... }:

let
  mountPoint = "${config.home.homeDirectory}/box";

  # Immich を box-crypt:immich_bkup_yyyymmdd にコピーする
  # 前回分と同じファイルは Box 上で複製し（--copy-dest）、差分だけをアップロードする
  # postgres/ は稼働中にコピーすると壊れるため、Immich が毎日作る data/backups の DB ダンプを使う
  immichBackup = pkgs.writeShellScript "immich-backup" ''
    set -euo pipefail
    export PATH=${pkgs.lib.makeBinPath [ pkgs.coreutils pkgs.gnugrep pkgs.rclone ]}
    export TZDIR=${pkgs.tzdata}/share/zoneinfo

    today="immich_bkup_$(TZ=Asia/Tokyo date +%Y%m%d)"
    dirs=$(rclone lsf --dirs-only --dir-slash=false box-crypt:)
    prev=$(grep -E '^immich_bkup_[0-9]{8}$' <<< "$dirs" | grep -vx "$today" | sort | tail -n 1 || true)

    args=()
    if [ -n "$prev" ]; then
      args+=(--copy-dest "box-crypt:$prev")
    fi

    echo "backup: $today (previous: ''${prev:-none})"
    rclone copy "$HOME/docker/immich" "box-crypt:$today" "''${args[@]}" \
      --filter "- .DS_Store" \
      --filter "+ /media/**" \
      --filter "+ /data/library/**" \
      --filter "+ /data/upload/**" \
      --filter "+ /data/profile/**" \
      --filter "+ /data/backups/**" \
      --filter "+ /docker-compose.yml" \
      --filter "+ /.env" \
      --filter "+ /log_conf.json" \
      --filter "+ /*.md" \
      --filter "- *" \
      --stats 5m --stats-one-line --stats-log-level NOTICE
    echo "backup: $today completed"

    # コピーが成功したときだけ、新しい2日分を残して古いものを消す
    dirs=$(rclone lsf --dirs-only --dir-slash=false box-crypt:)
    old=$(grep -E '^immich_bkup_[0-9]{8}$' <<< "$dirs" | sort | head -n -2 || true)
    for dir in $old; do
      echo "prune: $dir"
      rclone purge "box-crypt:$dir"
    done
  '';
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

  # Immich の日次バックアップ（Immich の DB ダンプは 2:00 に作られる）
  systemd.user.services.immich-backup = {
    Unit.Description = "Back up Immich to Box";
    Service = {
      Type = "oneshot";
      ExecStart = "${immichBackup}";
    };
  };
  systemd.user.timers.immich-backup = {
    Unit.Description = "Back up Immich to Box daily";
    Timer = {
      OnCalendar = "*-*-* 03:30:00 Asia/Tokyo";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
