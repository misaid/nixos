# T3 Code nightly, wrapped from the upstream AppImage. nixpkgs only packages
# stable tags (`pkgs.t3code`); nightlies are GitHub prereleases published
# several times a day. The version and hash are pinned: bump them with
# `scripts/update-t3code-nightly.sh`. The in-app updater cannot write to the
# store, so updating means bumping the pin and rebuilding.
{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "t3code-nightly";
  version = "0.1.14-nightly.20261203.5664";

  src = fetchurl {
    url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/T3-Code-Nightly-x86_64.AppImage";
    hash = "sha256-+5TtEVP6Ere1nVTtJ06xyHhOlIXvXmV8CAs0ImxJPv0=";
  };

  extracted = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # Launcher entry and icon from the AppImage, pointed at the wrapped binary.
  extraInstallCommands = ''
    install -Dm444 ${extracted}/t3code.desktop \
      $out/share/applications/t3code-nightly.desktop
    substituteInPlace $out/share/applications/t3code-nightly.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'
    cp -r ${extracted}/usr/share/icons $out/share/icons
  '';

  meta = {
    description = "T3 Code nightly, a desktop control surface for local coding agents";
    homepage = "https://t3.codes";
    downloadPage = "https://github.com/pingdotgg/t3code/releases";
    license = lib.licenses.unfree;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
