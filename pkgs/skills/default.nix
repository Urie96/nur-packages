{
  pkgs,
  mattpocock-skills,
  ui-ux-pro-max-skill,
  anthropic-skills,
}:
let

  lib = pkgs.lib;

  # A skill package bundles Agent Skills (https://agentskills.io/specification)
  # in the same layout `pkgs.agent-browser` ships them:
  #
  #   $out/skills/<name>/SKILL.md
  #   $out/skills/<name>/scripts/…    (optional, symlinked to the CLI's bin)
  #   $out/skills/<name>/references/… (optional)
  #
  # `<package>/skills` is therefore a skills directory (one folder per skill),
  # so a consumer can point an agent at it without knowing the skill names.
  mkSkill =
    {
      name,
      src,
      # package whose `bin/` becomes the skill's `scripts/`, if the skill is
      # backed by a CLI
      scripts ? null,
      # 额外软链进 skill 根目录的东西：`{ 相对路径 = store 路径; }`。用于
      # skill 的脚本要 `import <module>`、但跑脚本的是 PATH 上那个 python
      # （不是 nix 提供的解释器）的情况 —— 把依赖链到 skill 根目录，`python -m
      # scripts.<x>` 时 sys.path[0] 就是根目录，于是谁跑都能 import 到。
      extraPaths ? { },
    }:
    pkgs.runCommand "skill-${name}" { } ''
      mkdir -p $out/skills
      cp -r ${src} $out/skills/${name}
      # The store copy is read-only, but the directory has to stay writable
      # while `scripts` is linked into it.
      chmod -R u+w $out/skills/${name}
      ${lib.optionalString (scripts != null) ''
        ln -s ${scripts}/bin $out/skills/${name}/scripts
      ''}
      ${lib.concatStrings (
        lib.mapAttrsToList (path: target: ''
          mkdir -p $(dirname $out/skills/${name}/${path})
          ln -s ${target} $out/skills/${name}/${path}
        '') extraPaths
      )}
    '';

  callPackage = path: extra: pkgs.callPackage path (extra // { inherit mkSkill; });

  pycall = path: extra: pkgs.python3.pkgs.callPackage path (extra // { inherit mkSkill; });

  skills = {
    tmux = callPackage ./tmux { };
    music-assistant-cli = pycall ./music-assistant-cli { };
    context7-cli = pycall ./context7-cli { };
    # ui-ux-pro-max 是「数据 + 一个 python 检索脚本」的 skill，没有自己的 CLI
    # 可执行文件，所以不走 `scripts = <cli-pkg>` 那条路（那会用软链把整个
    # scripts/ 换成 bin/，把 search.py 弄丢）。上游 `.claude/skills/ui-ux-pro-max`
    # 本身就是标准 skill 目录（SKILL.md + data/ + scripts/ + references/），pin 已经
    # 把它原样装到 `$out/ui-ux-pro-max`，这里整目录交给 mkSkill 即可：
    # 不改 shebang、不加 wrapper，`python scripts/search.py` 用系统 PATH 上的
    # python（SKILL.md 自带 python3 / py -3 fallback）。
    ui-ux-pro-max = mkSkill {
      name = "ui-ux-pro-max";
      src = "${ui-ux-pro-max-skill}/ui-ux-pro-max";
    };
    # anthropics/skills 的 skill-creator（pkgs/anthropic-skills 是它的 pin）。
    # 和 ui-ux-pro-max 同理：上游这棵子树本身就是标准 skill 目录
    # （SKILL.md + agents/ + assets/ + references/ + scripts/ + eval-viewer/），
    # 所以不传 `scripts`，整目录原样交给 mkSkill。
    #
    # pyyaml：scripts/quick_validate.py 里是 `import yaml`（其余脚本纯标准库），
    # 而跑脚本的是 PATH 上那个 python —— NixOS 上它没有 site-packages，所以
    # 不能指望用户自己装。这里把 store 里的 pyyaml 软链进 skill 目录：
    #
    #   $out/skills/skill-creator/yaml         -> 给 `python -m scripts.<x>`
    #                                             （-m 时 sys.path[0] 是 cwd，
    #                                              也就是 skill 根目录）
    #   $out/skills/skill-creator/scripts/yaml -> 给 `python scripts/<x>.py`
    #                                             （直接跑时 sys.path[0] 是
    #                                              scripts/）
    #
    # 两处都链是因为没法预知 agent 选哪种调用方式；软链不复制文件，payload 还是
    # 272K。链接的是下面那个只含 `yaml/` 包目录的小推导，不是 pyyaml 本身：
    # pyyaml 的运行时闭包会把 python3（213MB）拖进来，而这里的 .py 文件本来就
    # 不依赖解释器。上游 pyyaml 是纯 Python（libyaml 的 `_yaml` 扩展只是可选
    # 加速，`import yaml` 里有 try/except 保护），所以随便哪个 3.x python 都能用。
    #
    # 剩下两个运行时前提改不了，只在这里记一笔：
    # - SKILL.md 里按 `python -m scripts.<x>` 调用（脚本之间是 `from scripts.utils
    #   import ...` 的相对引用），所以得在 skill 目录里跑；store 里的目录是只读的，
    #   python 写 `__pycache__` 失败会被静默忽略，不影响运行。
    # - `run_eval.py` / `run_loop.py` 要求 PATH 上有 `claude` CLI（走 `claude -p`），
    #   那是 Claude Code 才有的；没有就跳过描述优化那一段（SKILL.md 自己也这么写）。
    # - 想在 store 里直接跑 `scripts.package_skill` 会报 `ZIP does not support
    #   timestamps before 1980`（Nix 把 mtime 归一到 1970）。要打包先把 skill
    #   目录 `cp -r` 到可写位置；顺带软链的 `yaml` 不会被 os.walk 跟进去，所以
    #   .skill 包里不会多出 pyyaml。
    skill-creator =
      let
        # 只拷 pyyaml 的 `yaml/` 包目录：直接引用 python3Packages.pyyaml 会把
        # python3 解释器拉进这个 skill 的闭包。再把 __pycache__ 和 libyaml 的
        # C 扩展（`_yaml.*.so`）剔掉：.pyc 是给 python3.14 编的，.so 会把
        # glibc + libyaml（共 37MB）拖进来，而这两样都只是加速，删了还是纯 Python
        # 实现（`yaml/__init__.py` 里 `from .cyaml import *` 包在 try/except 里）。
        # 输出里不带任何 store 路径，所以没有运行时依赖。
        pyyamlLib = pkgs.runCommand "skill-creator-pyyaml" { } ''
          mkdir -p $out
          cp -r ${pkgs.python3.pkgs.pyyaml}/${pkgs.python3.sitePackages}/yaml $out/yaml
          chmod -R u+w $out/yaml
          find $out/yaml -name __pycache__ -type d -exec rm -rf {} +
          find $out/yaml -name '*.so' -delete
        '';
      in
      mkSkill {
        name = "skill-creator";
        src = "${anthropic-skills}/skills/skill-creator";
        extraPaths = {
          yaml = "${pyyamlLib}/yaml";
          "scripts/yaml" = "${pyyamlLib}/yaml";
        };
      };
  }
  # 从上游 pin 的源码树里切出各个 skill 子目录；那个 pin 由 nix-update 维护
  # （pkgs/mattpocock-skills）。
  // (
    let
      upstream = mattpocock-skills;
    in

    builtins.listToAttrs (
      builtins.map
        (
          path:
          let
            name = builtins.baseNameOf (builtins.unsafeDiscardStringContext path);
          in
          {
            inherit name;
            value = mkSkill {
              inherit name;
              src = path;
            };
          }
        )
        [
          "${upstream}/skills/productivity/handoff"
          "${upstream}/skills/productivity/teach"
          "${upstream}/skills/productivity/writing-for-agents"
          "${upstream}/skills/productivity/grilling"
        ]
    )
  );
in
# `recurseForDerivations` 让 ci.nix 真的去构建/缓存这些 skill
# （对照 pkgs/piExtensions）。
skills // { recurseForDerivations = true; }
