{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "esp-config";
  # 0.9.0 needs Rust 1.100, which is newer than the one in nixpkgs 26.11.
  version = "0.8.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-IKpHZ4ztKINfkfUB4e1ZuQoaH/Le+rz6iEM3TWDElQc=";
  };
  cargoHash = "sha256-q/zp8w4r9uLv16a6+wQgGjdSdOo6YSjfSwIQhYPnntA=";

  buildFeatures = [ "tui" ];

  meta = {
    description = "Configure projects using esp-hal and related packages";
    homepage = "https://github.com/esp-rs/esp-hal";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "esp-config";
  };
})
