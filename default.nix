{
  pkgs ? import <nixpkgs> { },
}:

let
  sources = import ./sources/sources.nix { inherit pkgs; };

  hackbook-web = pkgs.callPackage ./pkgs/hackbook-web { };
in
{
  updater = pkgs.callPackage ./pkgs/updater { };
  nivv = pkgs.callPackage ./pkgs/nivv { inherit sources; };

  skills = import ./pkgs/skills { inherit pkgs sources; };
  piExtensions = import ./pkgs/piExtensions { inherit pkgs; };

  inherit (pkgs) home-assistant;
  hassComponents = import ./pkgs/hassComponents { inherit pkgs sources; };

  ncmdump = pkgs.callPackage ./pkgs/ncmdump { };
  translate = pkgs.callPackage ./pkgs/translate { };
  flatnvim = pkgs.callPackage ./pkgs/flatnvim { };
  clipreview-nvim = pkgs.callPackage ./pkgs/clipreview-nvim { };
  courier-nvim = pkgs.callPackage ./pkgs/courier-nvim { };
  herdr-reviewr = pkgs.callPackage ./pkgs/herdr-reviewr { };
  herdr-plugin-sesh = pkgs.callPackage ./pkgs/herdr-plugin-sesh { };
  keywrap = pkgs.callPackage ./pkgs/keywrap { };
  lazydeck = pkgs.callPackage ./pkgs/lazydeck { };
  preview = pkgs.callPackage ./pkgs/preview { };
  NeteaseCloudMusicApi = pkgs.callPackage ./pkgs/NeteaseCloudMusicApi { };
  tencent-cloud-update-ssl = pkgs.callPackage ./pkgs/tencent-cloud-update-ssl { };
  hackbook-web = hackbook-web;
  hackbook = pkgs.callPackage ./pkgs/hackbook { web = hackbook-web; };
  music-tag-web = pkgs.callPackage ./pkgs/music-tag-web { };
  yt-dlp-web-ui = pkgs.callPackage ./pkgs/yt-dlp-web-ui { };
  find-project-root = pkgs.callPackage ./pkgs/find-project-root { };
  fmt-file = pkgs.callPackage ./pkgs/fmt-file { };
  love-yue = pkgs.callPackage ./pkgs/love-yue { };
  apprise-server = pkgs.callPackage ./pkgs/apprise-server { };
  mac-ocr = pkgs.callPackage ./pkgs/mac-ocr { };
  cliclick = pkgs.callPackage ./pkgs/cliclick { };
  app-switch-watcher = pkgs.callPackage ./pkgs/app-switch-watcher { };
  confetti = pkgs.callPackage ./pkgs/confetti { };
  # sing-box = pkgs.callPackage ./pkgs/sing-box { };
  sing-box = pkgs.sing-box;
  llm-api-proxy = pkgs.callPackage ./pkgs/llm-api-proxy { };
  kosync = pkgs.callPackage ./pkgs/kosync { };
  ownfoil = pkgs.callPackage ./pkgs/ownfoil { };
  fira-code-italic = pkgs.callPackage ./pkgs/fira-code-italic { };
  fira-mono-italic = pkgs.callPackage ./pkgs/fira-mono-italic { };
  obscura = pkgs.callPackage ./pkgs/obscura { };

  pi-server = pkgs.callPackage ./pkgs/pi-server { };
  xiaozhi-server-rs = pkgs.callPackage ./pkgs/xiaozhi-server-rs { };
  rime-cli = pkgs.callPackage ./pkgs/rime-cli { };
  skhd-zig = pkgs.callPackage ./pkgs/skhd-zig { };
  split-audio = pkgs.callPackage ./pkgs/split-audio { };
  slim-kitten = pkgs.callPackage ./pkgs/slim-kitten { };
  pick-window = pkgs.callPackage ./pkgs/pick-window { };
  copy = pkgs.callPackage ./pkgs/copy { };
  rbw = pkgs.callPackage ./pkgs/rbw { };
  xopen = pkgs.callPackage ./pkgs/xopen { };
  tgdl = pkgs.callPackage ./pkgs/tgdl { };
  apple-music-api = pkgs.callPackage ./pkgs/apple-music-api { };
  hacbrewpacklz = pkgs.callPackage ./pkgs/hacbrewpacklz { };
  baton = pkgs.callPackage ./pkgs/baton { };

  # binary
  kitty = pkgs.callPackage ./pkgs/kitty { };
  # raycast = pkgs.callPackage ./pkgs/raycast { };
  tinycast = pkgs.callPackage ./pkgs/tinycast { };
  # balenaetcher = pkgs.callPackage ./pkgs/balenaetcher { };
  # arc = pkgs.callPackage ./pkgs/arc { };
  # kicad = pkgs.callPackage ./pkgs/kicad { };
  # calibre = pkgs.callPackage ./pkgs/calibre { };
  # telegram = pkgs.callPackage ./pkgs/telegram { };
  # wechat = pkgs.callPackage ./pkgs/wechat { };
  # bambu-studio = pkgs.callPackage ./pkgs/bambu-studio { };
  # feishu = pkgs.callPackage ./pkgs/feishu { };
  # neteasemusic = pkgs.callPackage ./pkgs/neteasemusic { };
}
