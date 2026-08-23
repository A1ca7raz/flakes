{ variables, config, lib, ... }:
let
  inherit (lib)
    filterAttrs
    hasInfix
    mapAttrsToList
    mkIf
    ;

  enabledGateways = filterAttrs (_: gateway: gateway.enable) config.utils.vnet.gateways;

  addressIP = address: builtins.head (lib.splitString "/" address);
  gatewayRule = gateway: address:
    let
      family = if hasInfix ":" address then "ip6" else "ip";
      destination = addressIP address;
    in
    ''
      iifname "${gateway.device}" ${family} daddr ${destination} accept
      ${family} daddr ${destination} drop
    '';
  gatewayRules = lib.concatStringsSep "\n" (
    lib.concatLists (
      mapAttrsToList
        (
          _: gateway: map (gatewayRule gateway) gateway.addresses
        )
        enabledGateways
    )
  );
in
{
  utils.vnet.gateways = {
    local.addresses = variables.vnet.homelab;
    global.addresses = variables.vnet.global;
  };

  # Gateway addresses belong to the host, but are only entry points for the
  # namespaces connected to their corresponding isolated vnet bridge.
  networking.nftables.tables.vnet-gateway-input = mkIf
    (
      config.utils.vnet.enable && enabledGateways != { }
    )
    {
      family = "inet";
      content = ''
        chain input {
          type filter hook input priority -10; policy accept;

          ${gatewayRules}
        }
      '';
    };
}
