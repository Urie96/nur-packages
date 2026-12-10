{
  buildHomeAssistantComponent,
  home-assistant,
  sources,
}:
buildHomeAssistantComponent {
  owner = "urie96";
  domain = "volc_tts";
  # 跟默认分支，sources.json 里的 version 是 nivv 按 commit 日期算的
  # `0-unstable-<date>`。
  version = sources.hass-volc-tts.version;

  # 源码由 sources/sources.nix 从 sources/sources.json 取（nivv 维护），
  # 和 nivv / skills 用的是同一套机制。
  src = sources.hass-volc-tts;

  dependencies = [
    home-assistant.python3Packages.websockets
    home-assistant.python3Packages.propcache
  ];
}
