args@{ ... }:
{
  programs = {
    virt-manager.enable = true;
  };
  users.groups.libvirtd = { };
  virtualisation.libvirtd.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;
}
