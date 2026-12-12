{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Browsers
    brave-origin

    # AI
    claude-code
    codex

    # Gaming
    heroic
    xivlauncher
    protonplus
    moonlight-qt
    slatty

    # Files
    cosmic-files

    # Development, as on the desktop: projects bring their own toolchain through `nix develop`,
    # these serve outside it. gh comes with modules/home/programs/git.nix.
    git
    rustc
    cargo
    cargo-edit
    clippy
    rustfmt
    rust-analyzer
    python3
    nodejs
    gcc
    gnumake
    cmake
    pkg-config
    clang-tools
    gdb
    sqlite
    openssl
    shellcheck
    jq
    # wayland-info, which the agents' tests use (modules/home/programs/agents/test.sh)
    wayland-utils

    # Command line
    neovim
    fd
    fzf
    bat
    eza
    ripgrep
    dua
    btop
    trash-cli
  ];
}
