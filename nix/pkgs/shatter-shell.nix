# Fork of Shatter Shell that adds hjkl navigation (branch feat/restore-hjkl).
{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  gjs,
  glib,
  gobject-introspection,
  gtk4,
  libadwaita,
  makeWrapper,
  wrapGAppsHook4,
}:

let
  uuid = "shatter-shell@adilhanney.com";
in
buildNpmPackage {
  pname = "gnome-shell-extension-shatter-shell";
  version = "2.6.3-hjkl";

  src = fetchFromGitHub {
    owner = "SchutteJan";
    repo = "shatter-shell";
    rev = "20fe682f835dea6a40b066fd200d5878435ec28e";
    hash = "sha256-yTKH71/JZR81LwrOW3NJtc1oqfwPXZW67hXTVZuEgks=";
  };
  npmDepsHash = "sha256-8RmkIAasUS5fl2LUIkotOGMFsjQALYUgxxoXVr90cF8=";

  nativeBuildInputs = [
    glib
    gobject-introspection
    makeWrapper
    wrapGAppsHook4
  ];

  buildInputs = [
    gjs
    gtk4
    libadwaita
  ];

  # The settings windows are started with `gjs`, which is not on PATH in NixOS
  # and would not find GTK.
  postPatch = ''
    patchShebangs scripts
    substituteInPlace src/extension.ts src/panel_settings.ts \
      --replace-fail '`gjs --module' "\`$out/libexec/gjs --module"
    substituteInPlace src/extension.ts \
      --replace-fail "['gjs', " "['$out/libexec/gjs', "
    substituteInPlace src/color_dialog/main.ts \
      --replace-fail "'/usr/share/gnome-shell/extensions/'" "'$out/share/gnome-shell/extensions/'"
  '';

  buildPhase = ''
    runHook preBuild
    make compile
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    ext=$out/share/gnome-shell/extensions/${uuid}
    mkdir -p $ext
    cp -r _build/* $ext/
    glib-compile-schemas --strict $ext/schemas
    runHook postInstall
  '';

  dontWrapGApps = true;
  postFixup = ''
    makeWrapper ${lib.getExe' gjs "gjs"} $out/libexec/gjs "''${gappsWrapperArgs[@]}"
  '';

  passthru.extensionUuid = uuid;

  meta = {
    description = "Keyboard-driven tiling window management for GNOME Shell";
    homepage = "https://github.com/SchutteJan/shatter-shell";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
