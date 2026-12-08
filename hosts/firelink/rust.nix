{ lib, pkgs, unstable, ... }:

let
  # Checkout of rust-lang/rust, built with ./x inside its nix dev shell.
  rustRepo = "/home/samuel/www/rust";

  # The stage1/stage2 rustc built in the dev shell links libstdc++
  # dynamically and only finds it through the shell's LD_LIBRARY_PATH, so
  # outside the shell it fails with "libstdc++.so.6: cannot open shared
  # object file". This toolchain dir wraps it with the same libstdc++ the
  # dev shell uses (its nixpkgs is nixos-unstable). rustc finds its sysroot
  # from the real binary's path, so the wrapper is transparent.
  stageToolchain = stage: pkgs.runCommand "rust-${stage}-toolchain" { } ''
    mkdir -p $out/bin
    cat > $out/bin/rustc <<EOF
    #!${pkgs.runtimeShell}
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ unstable.stdenv.cc.cc.lib ]}\''${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
    exec ${rustRepo}/build/host/${stage}/bin/rustc "\$@"
    EOF
    chmod +x $out/bin/rustc
    ln -s ${rustRepo}/build/host/${stage}/lib $out/lib
  '';
in
{
  # rustup instead of a fixed nixpkgs toolchain, same as on the Mac.
  # nixpkgs' rustup patches the toolchains it downloads to run on NixOS.
  # A project's `nix develop` shell still comes first on PATH.
  environment.systemPackages = [
    pkgs.rustup
    pkgs.gcc # linker for rustc
  ];

  # Same as `rustup toolchain link stageN ...`, kept declarative: use the
  # compiler you built from any folder with `rustc +stage1` / `cargo +stage1`.
  # Cargo falls back to the default toolchain's, since stage1 has none.
  systemd.tmpfiles.rules = [
    "d /home/samuel/.rustup 0755 samuel users -"
    "d /home/samuel/.rustup/toolchains 0755 samuel users -"
    "L+ /home/samuel/.rustup/toolchains/stage1 - - - - ${stageToolchain "stage1"}"
    "L+ /home/samuel/.rustup/toolchains/stage2 - - - - ${stageToolchain "stage2"}"
  ];
}
