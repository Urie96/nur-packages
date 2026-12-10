{
  lib,
  buildHomeAssistantComponent,
  home-assistant,
  sources,
}:
buildHomeAssistantComponent {
  owner = "AlexxIT";
  domain = "sonoff";
  # sources.json 里的 version 是 release tag 原样（v3.13.3），去掉 v 前缀
  # 和组件 manifest.json 里的版本号对齐。
  version = lib.removePrefix "v" sources.hass-sonoff-lan.version;

  # 源码由 sources/sources.nix 从 sources/sources.json 取（nivv 维护），
  # 和 nivv / skills 用的是同一套机制。
  src = sources.hass-sonoff-lan;

  dependencies = [ home-assistant.python3Packages.pycryptodome ];
}
