# dotfiles

Home Managerで管理する個人のユーザー環境。
NixOS、macOS、NixOS以外のLinuxのすべてで同じ設定を使用する。

NixOSのシステム設定は別リポジトリの`nixos-config`で管理する。

## 構成
```text
.
├── home.nix
├── hosts/
│   ├── Atarayo/home.nix
│   └── Shironere/home.nix
├── install.sh
└── neovim/
    ├── init.lua
    └── lua/
```

- `home.nix`: 全環境共通のHome Manager設定（パッケージ、Git、zsh、tmux、Neovimなど）
- `hosts/<ホスト名>/home.nix`: `home.nix`を読み込み、ホスト固有の設定を追加する
- `install.sh`: Nixの導入（NixOS以外）とHome Manager設定の適用
- `neovim/`: NeovimのLua設定

## セットアップ

```bash
git clone https://github.com/bikkyue/dotfiles.git
cd dotfiles
bash install.sh
```

`install.sh`は、`nix-channel`に`home-manager`（NixOS以外では`nixpkgs`も）を登録し、
NixOSでは`hosts/$(hostname)/home.nix`、それ以外では`home.nix`の設定を適用する。
初回は`home-manager`コマンドがまだないため、チャンネルからビルドしたものを使う。

## 適用

適用する設定ファイルを`-f`で指定する。

```bash
# NixOS（Atarayo、Shironere）
home-manager switch -f hosts/Atarayo/home.nix

# macOS、NixOS以外のLinux
home-manager switch -f home.nix
```

NixOSでは`<nixpkgs>`がシステム（`nixos-config`）のnixpkgsを指すため、nixpkgsの版は自動的に揃う。

NixOSでは、`nixos-config`でシステムを更新した後に、こちらでユーザー環境を更新する。

## 主なパッケージ

- zsh
- Git
- GitHub CLI（gh）
- Vim
- Neovimとlazy.nvim
- Starship
- fzf
- tmux
- Fastfetch
- ripgrep（Neovim）
- Node.js
- tree-sitterとGCC
- Claude Code（nixpkgsの`claude-code`）
- OpenCode（npx経由で`opencode-ai`を実行）
- Cloudflare CLI（npx経由で`cf@latest`を実行）
- Cloudflared

npmのCLIは、`home.nix`の`npxBin "<コマンド名>" "<npmパッケージ>"`で追加する。
unfreeのパッケージも`home.packages`にそのまま追加できる（`home.nix`で`nixpkgs.config.allowUnfree`を有効化している）。

## 更新

```bash
nix-channel --update
```

更新後は`home-manager switch`を再実行する。
NixOSのnixpkgsは`nixos-config`の更新に従うため、このコマンドではHome Managerだけが更新される。
