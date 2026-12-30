# fcitx5 本体は pacman で入れる（fcitx5-im fcitx5-mozc）
# fcitx5 が設定を書き換えてリンクを置き換えるため、force で毎回ここの内容に戻す
{
  xdg.configFile."fcitx5/config" = {
    force = true;
    text = ''
      [Hotkey/TriggerKeys]
      0=Menu
      1=Zenkaku_Hankaku

      [Hotkey/AltTriggerKeys]
      0=Shift+Shift_R
    '';
  };

  xdg.configFile."fcitx5/profile" = {
    force = true;
    text = ''
      [Groups/0]
      Name=Default
      Default Layout=us
      DefaultIM=mozc

      [Groups/0/Items/0]
      Name=keyboard-us
      Layout=

      [Groups/0/Items/1]
      Name=mozc
      Layout=

      [GroupOrder]
      0=Default
    '';
  };
}
