{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
}:

buildNpmPackage (finalAttrs: {
  pname = "pi-durable-bot";
  version = "0-unstable-2026-12-21";

  src = fetchFromGitHub {
    owner = "Urie96";
    repo = "pi-durable-bot";
    rev = "2e1f8bdf2c53f4029932c3ca23b5ccc86a77814d";
    hash = "sha256-f7/kuHNFrg763C1DNNCW8YTqZ6e5LE9crrP5cO7v5Dg=";
  };

  npmDepsHash = "sha256-sTvvIYh1jBPhkgDZpfSABpWp5H3ip3i8+QjttcMWaFU=";

  # 上游要求 Node.js 24+，nixpkgs 的 nodejs 已经满足。
  inherit nodejs;

  meta = {
    description = "The open-source Grok Bot, without the app: a personal agent in your chat apps";
    homepage = "https://github.com/Urie96/pi-durable-bot";
    license = lib.licenses.mit;
    mainProgram = "pots";
    platforms = [ "x86_64-linux" ];
  };
})
