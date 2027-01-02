{
  homeModule = { pkgs, ... }: {
    home.packages = [ pkgs.luciole-unstable ];
  };
}
