{ ... }: {
  services.syncthing = {
    enable = true;
    settings.options.urAccepted = -1;
    overrideDevices = false;
    overrideFolders = false;
    tray.enable = false;
  };
}
