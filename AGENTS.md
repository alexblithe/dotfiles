# Overview

This repo is my personal dotfiles, it uses nixos and works with multiple machines and OSes

## Machines
- Macbook - Macbook pro M3 running macos
- house-of-wind - AMD Ryzen 395 AI+ with 128GB of RAM and a RTX 3090 
- luna - a framework mainboard in a desktop container used as a home server for k3s i5 13th gen
- Framework - a framework mainboard in a framework 13 i5 13th gen

## Remote access

Do not use SSH, probe connectivity, or connect directly to a remote machine unless I explicitly ask you to connect to that specific machine for the current task. This applies to read-only checks, builds, and deployments.

When I ask for a change across multiple machines, make and verify the changes locally. Get explicit permission before checking or applying anything on a remote machine.

## Layout
- The layout of the repo is as follows:
  - `home` - contains the home-manager configuration for apps and machines
  - `fonts` - contains the fonts used in the configuration
  - `hosts` - the nixos configuration for the machines
  - `modules` - contains the nixos modules used in the configuration
  - `nvim` - contains the neovim configuration
  - `overlays` contains custom nixpkgs overlays used in the configuration
  - `scripts` - custom ZSH scripts
  - `secrets` - contains secrets used in the configuration uses SOPS to manage secrets
  - `reference` - Any 3rd party doc repos such as the hypr wiki, and quickshell reference

## Reference
Use references to find out more about quickshell and hypr do not search the internet for this information
