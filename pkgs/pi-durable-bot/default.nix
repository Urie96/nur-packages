{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
}:

buildNpmPackage (finalAttrs: {
  pname = "pi-durable-bot";
  version = "0.9.10";

  src = fetchFromGitHub {
    owner = "Crokily";
    repo = "pi-durable-bot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3zEpCYo0Xlni9U3h6+6MqLcwrBMA++WYNjX5qS3SFRI=";
  };

  npmDepsHash = "sha256-sTvvIYh1jBPhkgDZpfSABpWp5H3ip3i8+QjttcMWaFU=";

  # 上游要求 Node.js 24+，nixpkgs 的 nodejs 已经满足。
  inherit nodejs;

  meta = {
    description = "The open-source Grok Bot, without the app: a personal agent in your chat apps";
    homepage = "https://github.com/Crokily/pi-durable-bot";
    license = lib.licenses.mit;
    mainProgram = "pots";
    platforms = [ "x86_64-linux" ];
  };
})
