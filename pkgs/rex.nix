# Rex, Superlogical's terminal (https://www.superlogical.com/rex). Not in
# nixpkgs or Homebrew, so this repackages the official DMG. The app's own
# updater (Sparkle) can't write to the store: to update, put the version the
# latest.dmg link redirects to here and refresh the hash:
#   curl -sI https://blob.superlogical.com/download/rex-app/stable/latest.dmg | grep location
#   nix store prefetch-file <that url>
{
  stdenvNoCC,
  fetchurl,
  undmg,
}:
stdenvNoCC.mkDerivation rec {
  pname = "rex";
  version = "1.0.0-2275";

  src = fetchurl {
    url = "https://dl.superlogical.com/public/rex-app/stable/Rex-${version}.dmg";
    hash = "sha256-bDkZ7sG1zKglqY/LvMSTadlmOuCRzz7IHbShTUCkbb0=";
  };

  nativeBuildInputs = [undmg];
  sourceRoot = ".";
  dontFixup = true; # keep Apple's code signature intact

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications $out/bin
    app=$(find . -maxdepth 2 -name Rex.app -type d | head -n1)
    cp -R "$app" $out/Applications/
    # The `rex` CLI (rex run / wait / capture / send / do ...).
    ln -s "$out/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex" $out/bin/rex
    runHook postInstall
  '';

  meta = {
    description = "Terminal with a built-in multiplexer, built on libghostty";
    homepage = "https://www.superlogical.com/rex";
    platforms = ["aarch64-darwin" "x86_64-darwin"];
    sourceProvenance = [stdenvNoCC.lib.sourceTypes.binaryNativeCode];
  };
}
