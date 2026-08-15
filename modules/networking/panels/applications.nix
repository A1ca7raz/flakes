{ variables, config, lib, ... }:
let
  removeSuffix = map (cidr: builtins.elemAt (builtins.split "/" cidr) 0);
in {
  utils.vnet.gateways = {
    local.addresses = variables.vnet.homelab;
    global.addresses = variables.vnet.global;
  };

  services.resolved = lib.mkIf config.services.resolved.enable {
    settings.Resolve.DNSStubListenerExtra = [
      (removeSuffix variables.vnet.homelab)
      (removeSuffix variables.vnet.global)
    ];
  };
  # TODO: 屏蔽外部访问
}
