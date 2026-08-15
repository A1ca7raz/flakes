{ ... }:
{
  nix.settings.substituters = [
    "https://mirrors4.tuna.tsinghua.edu.cn/nix-channels/store?priority=10"

    "https://nix-community.cachix.org"
  ];

  nix.settings.trusted-public-keys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  ];
}
