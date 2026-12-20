{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
}:

buildNpmPackage (finalAttrs: {
  pname = "pi-durable-bot";
  version = "0.9.9";

  src = fetchFromGitHub {
    owner = "Crokily";
    repo = "pi-durable-bot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zCTR7P9bTnVrKq96CWdVEW0R0hRnzRjHMp+ps636MLQ=";
  };

  npmDepsHash = "sha256-ZLmHWNvggVhG+HO+w6g0+Fvqt+udtHwAEXycfUvLbik=";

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
