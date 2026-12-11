{ pkgs, mattpocock-skills, ui-ux-pro-max-skill }:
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
