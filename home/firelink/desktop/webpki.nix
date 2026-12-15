{ pkgs, ... }:

let
  version = "2.17.0";

  # Lacuna's native app from their .deb: a self-contained .NET binary that
  # loads ICU, OpenSSL, GTK and X11 from FHS paths at runtime. patchelf breaks
  # the .NET bundle appended to it, so it runs in an FHS environment instead.
  unwrapped = pkgs.stdenvNoCC.mkDerivation {
    pname = "lacuna-webpki-unwrapped";
    inherit version;
    # The server answers this path with its current package whatever version
    # it names and keeps no older ones, so a new release breaks the hash:
    # bump the version and hash together.
    src = pkgs.fetchurl {
      url = "https://get.webpkiplugin.com/Downloads/${version}/setup-deb-64";
      hash = "sha256-zyhGQbs3ht6m8wA/vLXAv4uDzJqzeXWqh/9ozcQqwvQ=";
    };
    nativeBuildInputs = [ pkgs.dpkg ];
    dontUnpack = true;
    installPhase = ''
      dpkg-deb -x $src $out
    '';
    dontFixup = true;
  };

  fhs = pkgs.buildFHSEnv {
    name = "lacuna-webpki";
    targetPkgs = p: with p; [
      icu
      openssl
      zlib
      fontconfig
      freetype
      glib
      gtk3
      libGL
      libx11
      libice
      libsm
      libxcursor
      libxext
      libxi
      libxrandr
      krb5
      pcsclite # smart cards and tokens
      xdg-utils
    ];
    runScript = "${unwrapped}/opt/lacuna-webpki/webpki";
  };

  manifest = extra: builtins.toJSON ({
    name = "com.lacunasoftware.webpki";
    description = "PKI Connector";
    path = "${fhs}/bin/lacuna-webpki";
    type = "stdio";
  } // extra);

  # Native messaging manifests where the Home Manager browser modules look.
  hosts = pkgs.runCommand "lacuna-webpki-${version}" { } ''
    mkdir -p $out/etc/chromium/native-messaging-hosts $out/lib/mozilla/native-messaging-hosts
    cat > $out/etc/chromium/native-messaging-hosts/com.lacunasoftware.webpki.json <<'EOF'
    ${manifest { allowed_origins = [ "chrome-extension://dcngeagmmhegagicpcmpinaoklddcgon/" ]; }}
    EOF
    cat > $out/lib/mozilla/native-messaging-hosts/com.lacunasoftware.webpki.json <<'EOF'
    ${manifest { allowed_extensions = [ "webpki-beta@lacunasoftware.com" "webpki@lacunasoftware.com" ]; }}
    EOF
  '';
in
{
  # Web PKI: lets sites sign with your digital certificates (ICP-Brasil A1
  # files and A3 tokens). The Chrome extension comes from policy in
  # hosts/firelink/desktop.nix.
  programs.google-chrome.nativeMessagingHosts = [ hosts ];
  programs.firefox.nativeMessagingHosts = [ hosts ];

  # Not on AMO: Lacuna hosts it themselves, and its update_url keeps it
  # current after this first install.
  programs.firefox.policies.ExtensionSettings."webpki-beta@lacunasoftware.com" = {
    installation_mode = "normal_installed";
    install_url = "https://get.webpkiplugin.com/firefox-extensions/2_18_2";
  };
}
