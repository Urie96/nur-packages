{
  lib,
  vimUtils,
  neovim-unwrapped,
  fetchFromGitHub,
  git,
}:
vimUtils.buildVimPlugin {
  pname = "clipreview-nvim";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "Urie96";
    repo = "clipreview.nvim";
    rev = "f55b0fe250587cfcfe3ddb5f7ac03fd10ae2d603";
    hash = "sha256-/MoXU10o9fSxLb4AX4/KWveWT3sr9TCGdaGZysqeF6w=";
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
