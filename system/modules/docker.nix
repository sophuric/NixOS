{
  config,
  pkgs,
  util,
  ...
}:
{
  virtualisation.docker = {
    enable = true;
    storageDriver = "btrfs";
  };
}
