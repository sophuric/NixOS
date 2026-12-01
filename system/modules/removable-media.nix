{ ... }: {
  services.udisks2.enable = true;

  systemd.tmpfiles.rules = [
    "L /media - - - - run/media" # quick access to /run/media
  ];
}
