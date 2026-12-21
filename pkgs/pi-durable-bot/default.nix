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
    rev = "8af23202022400277bdf30ad20c7488e2a12b7ba";
    hash = "sha256-edPBgZdDjlBfEpeCu2kUt3nn7T7zQ3BRUDuwQBiSlTM=";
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
