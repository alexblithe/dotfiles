{ config, lib, pkgs, ... }:

let
  nvimConfigDir = "${config.home.homeDirectory}/Documents/dotfiles/nvim";
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    # vim.pack manages plugins at runtime. Nix provides their command-line tools.
    extraPackages = with pkgs; [
      # LSP servers
      lua-language-server
      nil # Nix LSP
      pyright
      typescript-language-server
      gopls

      # tree sitter
      gcc

      # Formatters
      stylua
      nixfmt
      isort

      # Tools for telescope and other plugins
      ripgrep
      fd
      git
      lazygit

      # Mason dependencies
      nodejs
      python3
      unzip

    ]
    ++ lib.optionals (pkgs.stdenv.isLinux) [
      # Clipboard support
      wl-clipboard
      xclip
    ];
  };

  # Read Lua from the checkout and keep the config directory writable for the plugin lockfile.
  xdg.configFile = {
    "nvim/init.lua".source = config.lib.file.mkOutOfStoreSymlink "${nvimConfigDir}/init.lua";
    "nvim/lua".source = config.lib.file.mkOutOfStoreSymlink "${nvimConfigDir}/lua";
  };

  # Ensure the nvim config and data directories exist.
  home.activation.createNvimDirs = ''
    mkdir -p ${config.home.homeDirectory}/.local/share/nvim
    mkdir -p ${config.home.homeDirectory}/.config/nvim
  '';
}
