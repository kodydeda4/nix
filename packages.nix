{
  pkgs,
  inputs,
}: let
  zed = import ./pkgs/zed.nix {inherit pkgs inputs;};
  zen = import ./pkgs/zen.nix {inherit pkgs inputs;};
  openbubbles = pkgs.callPackage ./pkgs/openbubbles.nix {};
  rex = pkgs.callPackage ./pkgs/rex.nix {}; # Rex terminal (DMG; not in nixpkgs or Homebrew)
  # Bookokrat's flake (not in nixpkgs). Its SVG snapshot tests fail in the Nix
  # build sandbox (3 of 104 at 0.3.14), so skip them; the app itself is fine.
  bookokrat = inputs.bookokrat.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs {
    doCheck = false;
  };
  # nixpkgs' dx (0.7.10) can't `dx serve` on the Mac, for two reasons:
  # - The cached aarch64-darwin binary links Homebrew's OpenSSL
  #   (/opt/homebrew/opt/openssl@3), because openssl-sys prefers that path over
  #   pkg-config on macOS, so dx dies at launch without brew's openssl@3.
  #   Pinning Nix's OpenSSL makes it build from source against the store.
  # - It's built with `no-downloads`, so it runs whatever wasm-bindgen and
  #   tailwindcss are on PATH, and wasm-bindgen must match each project's
  #   Cargo.lock exactly. Without the feature, dx fetches the matching versions
  #   into its own tools dir.
  # Drop this once nixpkgs links Nix's OpenSSL on darwin.
  dioxus-cli =
    if pkgs.stdenv.hostPlatform.isDarwin
    then
      pkgs.dioxus-cli.overrideAttrs (old: {
        buildFeatures = ["disable-telemetry"];
        cargoBuildFeatures = "disable-telemetry";
        cargoCheckFeatures = "disable-telemetry";
        env =
          (old.env or {})
          // {
            OPENSSL_DIR = "${pkgs.lib.getDev pkgs.openssl}";
            OPENSSL_LIB_DIR = "${pkgs.lib.getLib pkgs.openssl}/lib";
            OPENSSL_INCLUDE_DIR = "${pkgs.lib.getDev pkgs.openssl}/include";
          };
        doCheck = false;
      })
    else pkgs.dioxus-cli;
in {
  # -------------------------------------------------------------------------
  # shared
  # -------------------------------------------------------------------------

  shared = with pkgs; [
    brave
    localsend # AirDrop-style file sharing with Android
    obsidian
    slack
    zed
    alejandra
    btop
    bun
    cbonsai
    claude-code
    cmatrix
    cowsay
    delta
    dioxus-cli
    fastfetch
    fd
    firebase-tools
    flyctl # `fly` command (Fly.io deploys)
    fzf
    gh
    herdr
    imagemagick
    git-lfs
    jdk
    jellyfin-tui
    jira-cli-go # `jira` command
    lazygit
    lsd
    neovim
    nodejs
    opencode
    prettier
    ripgrep
    rustlings
    rustup
    shfmt
    smassh
    speedtest-cli
    starship
    stylua
    swiftformat
    tmux
    tree-sitter
    wasm-bindgen-cli_0_2_129
    yazi
    zoxide
    awscli2
    ani-cli
    bookokrat # EPUB reader (Yazi opens .epub with it)
  ];

  fonts = with pkgs; [
    nerd-fonts.meslo-lg
  ];

  # -------------------------------------------------------------------------
  # mac
  # -------------------------------------------------------------------------

  mac = with pkgs; [
    ghostty-bin
    rex
    raycast
    espanso
    mos
    alt-tab-macos
    mkalias
    xcbeautify
  ];

  # Android SDK + NDK for `dx serve --android` (Dioxus). Versions match what
  # dx 0.8's Gradle template builds with (compileSdk 34, AGP 8.7 → build-tools
  # 34.0.0); the SDK is read-only in the store, so Gradle can't fetch extras.
  androidSdk =
    (pkgs.androidenv.composeAndroidPackages {
      platformVersions = ["34"];
      buildToolsVersions = ["34.0.0"];
      includeNDK = true;
      includeEmulator = false;
      includeSystemImages = false;
    }).androidsdk;

  masApps = {
    "Apple Developer" = 640199958;
    "Final Cut Pro" = 424389933;
    "Logic Pro" = 634148309;
    "Magnet" = 441258766;
    "Numbers" = 361304891;
    "TestFlight" = 899247664;
    "Xcode" = 497799835;
  };

  casks = [
    "balenaetcher"
    "betterdisplay"
    "calibre" # nixpkgs marks calibre broken on macOS
    "claude"
    "devcleaner"
    "discord"
    "figma"
    "font-sf-mono"
    "font-sf-pro"
    "github"
    "iina"
    "ik-product-manager"
    "karabiner-elements"
    "macs-fan-control"
    "proxy-audio-device"
    "sf-symbols"
    "soulseek" # SoulseekQt (removed from nixpkgs)
    "tableplus"
    "tailscale-app"
    "zen"
  ];

  brews = [
    "mas"
    "mole"
    "xcode-build-server"
  ];

  # -------------------------------------------------------------------------
  # linux
  # -------------------------------------------------------------------------

  linux = with pkgs; [
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default
    zen
    calibre # the Mac uses the calibre cask
    discord
    geary
    ghostty
    github-desktop
    gnomeExtensions.blur-my-shell
    mpv
    nwg-displays
    openbubbles # iMessage (pkgs/openbubbles.nix; the Mac has Messages)
    overskride
    papirus-icon-theme
    trayscale # Tailscale GUI (the Mac uses the tailscale-app cask)
    python3
    gcc
    git
    gnumake
    unzip
    wl-clipboard
    wf-recorder # Cmd+Shift+5 in Hyprland (dotfiles/hypr/screen-record.sh)
    slurp
  ];
}
