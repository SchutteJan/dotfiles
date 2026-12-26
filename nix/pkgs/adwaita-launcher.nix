{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gtk4,
  libadwaita,
  pkg-config,
  pop-launcher,
  wrapGAppsHook4,
}:

rustPlatform.buildRustPackage {
  pname = "adwaita-launcher";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "SchutteJan";
    repo = "adwaita-launcher";
    rev = "135814edd69ce685a1d044598625e27e42bcec02";
    hash = "sha256-A+rbtJYiO8lvC1i36GaZunTjAFCXpJlnpPc1ZrZpaUo=";
  };
  # To update: change rev, set both hashes to lib.fakeHash, and rebuild twice.
  # Each time, the error shows the right hash for one of them.
  cargoHash = "sha256-GwyFXLyVvi3E8u7DlmcQU3MYVziepCHze0+kXkBnId0=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
  ];

  # A suffix, so that programs started from the launcher keep their own PATH order.
  preFixup = ''
    gappsWrapperArgs+=(--suffix PATH : ${lib.makeBinPath [ pop-launcher ]})
  '';

  meta = {
    description = "Application launcher for GNOME, based on pop-launcher";
    homepage = "https://github.com/SchutteJan/adwaita-launcher";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "adwaita-launcher";
  };
}
