{
  nixosModule = { config, user, ... }: {
    services.displayManager.sessionPackages = [
      config.home-manager.users.${user}.programs.umbriel.package
    ];
  };

  homeModule = { self, pkgs, ... }: {
    imports = [
      self.homeModules.umbriel
      ./appearance.nix
      ./input.nix
      ./keybinds.nix
      ./outputs.nix
      ./scratchpads.nix
      ./window-rules.nix
    ];

    systemd.user.sessionVariables = {
      LANG = "zh_CN.UTF-8";
      LC_CTYPE = "en_US.UTF-8";
    };

    programs.umbriel = {
      enable = true;
      package = pkgs.umbriel;
      # Keep Umbriel's Noctalia rules and default shortcuts as a base.
      settings.include.files = [ "${pkgs.umbriel}/share/umbriel/config.toml" ];
    };
  };
}
