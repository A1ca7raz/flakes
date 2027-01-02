{
  homeModule = { pkgs, self, lib, config, ... }: {
    imports = [
      self.homeModules.noctalia
      ./niri.nix
    ];

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
    };
  };

  nixosModule = { config, lib, user, ... }:
  let
    userConfig = config.home-manager.users.${user};
    cursor = userConfig.home.pointerCursor;
    umbriel = userConfig.programs.umbriel or {};
    outputs = lib.filterAttrs (_: output: output ? position) (umbriel.settings.output or {});
    formatOutputs = format: lib.concatMapAttrsStringSep "; "
      (name: output: "${name}:${format output}") outputs;
  in {
    environment.persistence = lib.mkPersistDirsTree user [
      (lib.c "noctalia/plugins")
    ];

    services.displayManager.noctalia-greeter = {
      enable = true;
      cursorTheme = { inherit (cursor) package name; };
      settings = {
        cursor.size = cursor.size;
        user.default = user;

        output = lib.mkIf ((umbriel.enable or false) && outputs != {}) {
          layout = formatOutputs (output: lib.concatMapStringsSep "," toString output.position);
          # Keep the full precision of fractional scales at logical screen edges.
          scales = formatOutputs (output: builtins.toJSON (output.scale or 1));
        };
      };
    };
  };
}
