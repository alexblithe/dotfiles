{ config, pkgs, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user = {
        email = "alexrblithe@gmail.com";
        name = "Alex Blithe";
      };
      pull.rebase = false;
    };
  };
}
