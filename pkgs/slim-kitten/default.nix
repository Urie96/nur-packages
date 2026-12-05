{
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "slim-kitten";
  version = "0-unstable-2026-12-05";

  src = fetchFromGitHub {
    owner = "Urie96";
    repo = pname;
    rev = "80779e3f01e8dda6ad21f1b5892c0f948ee59aca";
    sha256 = "sha256-x3yf5vhbtKE79+Vlxwbk6tD/iFbGwBEICf/yoEimEqY=";
  };

  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
  ];

  meta.mainProgram = "slim-kitten";
}
