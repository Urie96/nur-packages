{ pkgs }:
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
  }
  // (
    let
      mattpocock-skills = pkgs.fetchFromGitHub {
        owner = "mattpocock";
        repo = "skills";
        rev = "v1.2.3";
        hash = "sha256-I/EXHGW92nXz6JCLp8SKGgzXrbbUTkLAfxv8bc/ThwQ=";
      };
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
          "${mattpocock-skills}/skills/productivity/handoff"
          "${mattpocock-skills}/skills/productivity/teach"
          "${mattpocock-skills}/skills/productivity/writing-for-agents"
          "${mattpocock-skills}/skills/productivity/grilling"
        ]
    )
  );
in
skills
