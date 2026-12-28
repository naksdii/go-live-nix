
{
  lib,
  appimageTools,
  fetchurl,
  symlinkJoin,
  makeDesktopItem,
  stdenv,
}:

let
  pname = "group-sharescreen";
  version = "v1.1.18"; # UPDATE_VERSION

  sources = {
    x86_64-linux = {
      url = "https://github.com/Nem-Tudo/group-sharescreen/releases/download/v1.1.18/Go-Live-1.1.18.AppImage"; # UPDATE_URL
      hash = "sha256-vFhnmt02KFUmO41ZRU3TpG/mh3xqqYv7hw+c0aZASN4="; # UPDATE_HASH
    };
  };

  system = stdenv.hostPlatform.system;

  selectedSource =
    sources.${system} or
      (throw "Architecture ${system} is not supported");

  src = fetchurl {
    inherit (selectedSource) url hash;
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };

  desktopItem = makeDesktopItem {
    name = pname;
    exec = pname;
    icon = pname;
    desktopName = "Group ShareScreen";
    comment = "Group ShareScreen";
    categories = [ "Network" ];
  };

  appimage = appimageTools.wrapType2 {
    inherit pname version src;

    extraPkgs = pkgs: with pkgs; [
      glib
      gtk3
      nss
      nspr
      alsa-lib
      libGL
      libdrm
      mesa
      cups
      dbus
      libx11
      libxext
      libxrandr
      libxcursor
      libxdamage
      libxfixes
      libxcomposite
      libxrender
      libxcb
      libxkbcommon
      pango
      cairo
      gdk-pixbuf
    ];
  };

in
symlinkJoin {
  name = "${pname}-${version}";
  paths = [ appimage ];

  postBuild = ''
    mkdir -p $out/share/applications
    cp ${desktopItem}/share/applications/* $out/share/applications/

    mkdir -p $out/share/icons/hicolor/256x256/apps
    cp -L ${appimageContents}/.DirIcon \
      $out/share/icons/hicolor/256x256/apps/${pname}.png
  '';

  meta = {
    description = "Group ShareScreen desktop application";
    homepage = "https://github.com/Nem-Tudo/group-sharescreen";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = pname;
  };
}
