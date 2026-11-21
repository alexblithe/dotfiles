{config, ...}:

{
  programs.quickshell = {
    enable = true;
    configs.main = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Documents/dotfiles/home/quickshell/config";
    activeConfig = "main";
  };
}
