# Hindsight coding-agents —— 给 codex / pi / claude-code 等 CLI 编码 agent 用的
# 长期记忆插件（https://hindsight.ai/oss/sdks/integrations/coding-agents）。
#
# 上游是个 monorepo（hindsight），npm 包在 hindsight-integrations/coding-agents。
# 源码是 TypeScript，用 tsup 打成一组**自包含**的 bundle：依赖（zod、
# jsonc-parser 等）全部 inline 进 dist/*.js，所以运行时不带 node_modules。这也
# 意味着这里必须真的从源码构建，而 package.json 的 `dependencies` 是空的、
# 只有 devDependencies 装着 tsup/typescript —— 别设 production。
#
# 目录形状要和上游安装器 stage 到 ~/.hindsight/coding-agents 的那份一致
# （见其 src/installer.ts 的 stageRuntime + package.json 的 `files`）：
#   dist/ + skill/ + hooks/ + index.js + plugin.json + package.json
# 宿主配置只按绝对路径引用里面的入口文件，所以 $out 可以直接当那个 runtime
# 目录用。消费方式（以 codex + pi 为例，配置里写 store 路径，不要再软链到
# ~/.hindsight/coding-agents —— 那是上游安装器的目录，auto-update 会往里写）：
#
#   hm.programs.codex.hooks.Stop = [ { hooks = [ {
#     type = "command"; timeout = 60;
#     command = "${hindsight-coding-agents}/dist/codex-stop-hook.js";  # 用 node 跑
#   } ]; } ];
#   hm.programs.codex.settings.mcp_servers.hindsight =
#     { command = "node"; args = [ "${pkg}/dist/mcp-server.js" ];
#       env.HINDSIGHT_MCP_HARNESS = "codex"; };
#   hm.programs.pi-coding-agent.settings.extensions = [ "${pkg}/dist/pi.js" ];
#
# 运行时配置仍在 ~/.hindsight/coding-agent.json（apiUrl 等）；因为 $out 只读，
# 那份配置里要 autoUpdate = false（上游对非 npx 安装的副本本来也不会替换）。
#
# 版本号是 **npm 包**的版本，不是 hindsight 服务端的版本（服务端走 v1.x 的 tag）。
# 上游给这个包的 tag 形态是 integrations/coding-agents/v<version>，见同目录的
# nix-update-args（--version-regex）。
{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "hindsight-coding-agents";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "hindsightai";
    repo = "hindsight";
    tag = "integrations/coding-agents/v${version}";
    hash = "sha256-4ltruawMreO9BxGQnPIk5fs82q4xgCbjALd6WIeNaEw=";
  };

  # monorepo 里只有一个子目录是 npm 包。
  sourceRoot = "source/hindsight-integrations/coding-agents";

  npmDepsHash = "sha256-Al8TtaTsI4rBtj4MxlZmxmNxhcHiWhoUULoHl1b6Vf0=";

  # skill/ 是仓库里直接提交的（不是构建产物），所以不用跑 skill:build。
  # 构建只跑 tsup（`npm run build`），buildNpmPackage 的默认 buildPhase 就是它。
  # 装完不需要 npmInstallHook 那套 $out/lib/node_modules 布局：宿主按绝对路径
  # 引用 dist/ 里的入口，pi 的 extension 也是直接 import 文件。
  dontNpmInstall = true;

  npmFlags = [
    "--ignore-scripts"
    "--no-audit"
    "--no-fund"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r dist skill hooks index.js package.json plugin.json $out/

    runHook postInstall
  '';

  meta = {
    description = "Long-term project memory for coding agents (Hindsight coding-agents plugin)";
    homepage = "https://hindsight.ai/oss/sdks/integrations/coding-agents";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    platforms = lib.platforms.unix;
    maintainers = [ ];
  };
}
