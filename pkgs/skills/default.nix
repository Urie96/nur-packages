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
    # 两个运行时前提，打包时改不了，只在这里记一笔：
    # - SKILL.md 里按 `python -m scripts.<x>` 调用（脚本之间是 `from scripts.utils
    #   import ...` 的相对引用），所以得在 skill 目录里跑；store 里的目录是只读的，
    #   python 写 `__pycache__` 失败会被静默忽略，不影响运行。
    # - `scripts/quick_validate.py` 要 pyyaml（别的是纯标准库），而 NixOS 上
    #   `python3` 默认没有 site-packages。需要校验时用
    #   `nix shell --impure --expr 'let p = import <nixpkgs> {}; in
    #   p.python3.withPackages (ps: [ ps.pyyaml ])'` 里的 python 跑
    #   （实测 `nix shell nixpkgs#python3Packages.pyyaml` 拿到的 python 里没这个包）。
    #   `run_eval.py` / `run_loop.py` 还要求 PATH 上有 `claude` CLI（走 `claude -p`），
    #   那是 Claude Code 才有的，没有就跳过描述优化那一段（SKILL.md 自己也这么写）。
    skill-creator = mkSkill {
      name = "skill-creator";
      src = "${anthropic-skills}/skills/skill-creator";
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
