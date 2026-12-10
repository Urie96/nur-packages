{ sources, pkgs }:
{
  recurseForDerivations = true;
  sonoff-lan = pkgs.callPackage ./sonoff-lan.nix { inherit sources; };
  volc-tts = pkgs.callPackage ./volc-tts.nix { inherit sources; };
}
