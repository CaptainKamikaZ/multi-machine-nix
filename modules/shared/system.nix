{ vars, ... }:

{
  time.timeZone = vars.timeZone;
  i18n.defaultLocale = vars.locale;

  services.dbus.enable = true;
  services.gnome.gnome-keyring.enable = true;
}
