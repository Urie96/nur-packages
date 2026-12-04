{
  lib,
  vimUtils,
  neovim-unwrapped,
  fetchFromGitHub,
  git,
}:
vimUtils.buildVimPlugin {
  pname = "clipreview-nvim";
  version = "0-unstable-2026-12-04";

  src = fetchFromGitHub {
    owner = "Urie96";
    repo = "clipreview.nvim";
    rev = "796825052b3a08b999c9ead20c5cb22c22c39665";
    hash = "sha256-496elNUNMLu2+0Q1PbXGuh+goFka3ROZSxcCUbWfoFc=";
  };

  # `require("clipreview")` must work with only this plugin on the runtimepath.
  nvimRequireCheck = "clipreview";

  # Upstream ships a headless test suite (extmark anchoring, payload shape,
  # clipboard honesty, persistence). It shells out to real `git`.
  doCheck = true;
  nativeCheckInputs = [
    neovim-unwrapped
    git
  ];
  checkPhase = ''
    runHook preCheck

    # persist tests write under stdpath("state"); the build sandbox has no $HOME.
    export HOME="$TMPDIR"
    export XDG_STATE_HOME="$TMPDIR/state"

    ${lib.getExe neovim-unwrapped} --headless --clean \
      --cmd "set rtp+=$PWD" -l tests/run.lua

    runHook postCheck
  '';

  meta = {
    description = "Code review comments from Neovim to your clipboard, exported as one agent-ready markdown payload";
    homepage = "https://github.com/l3aro/clipreview.nvim";
    license = lib.licenses.mit;
  };
}
