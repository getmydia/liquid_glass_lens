{
  # The pinned render environment behind tool/screenshots.sh and
  # tool/glass-diff.sh. Both scripts enter it on their own (through
  # `nix develop .#render`), locally and in CI, so the committed images in
  # doc/images/ come out pixel-identical on any x86_64 Linux machine with nix:
  #
  #   - Flutter, GTK, Xvfb and ImageMagick from one nixpkgs revision;
  #   - Mesa from the same revision, forced to llvmpipe (software) through
  #     the GL vendor variables below, so the host's drivers never load;
  #   - fonts from a fixed set (FONTCONFIG_FILE), so neither Flutter nor
  #     ImageMagick ever sees a host font.
  #
  # Using the package needs none of this; it is repository tooling and is
  # left out of the pub archive (.pubignore).
  description = "liquid_glass_lens: pinned headless render environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/2786a2a72088ecf32aea5b3ec52099e6a7cff78f";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      lib = pkgs.lib;

      # Outfit is the lab's display face and its glass button font; it
      # is not in nixpkgs on its own, so take the one file from google/fonts
      # at the commit this nixpkgs packages.
      outfit = pkgs.runCommand "outfit-font" { } ''
        install -Dm644 ${
          pkgs.fetchurl {
            name = "Outfit-wght.ttf";
            url = "https://raw.githubusercontent.com/google/fonts/5174b3333331c966c38f4355d50b03ca1c1df2f9/ofl/outfit/Outfit%5Bwght%5D.ttf";
            hash = "sha256-/HKHJz5mkpd24rpU8UT+aZCAvsKfYb9knXDYcUaK6t4=";
          }
        } $out/share/fonts/truetype/Outfit-wght.ttf
      '';

      # Inter is the lab's body face; DejaVu covers every other fallback,
      # including ImageMagick's caption text. Only these three directories:
      # no /etc/fonts, no /usr/share/fonts, no ~/.fonts. The rules are
      # fontconfig's stock conf.d without 50-user and 51-local, which would
      # read the user's and the host's configuration.
      fontRules = pkgs.runCommand "liquid-glass-lens-font-rules" { } ''
        mkdir -p $out
        for f in ${pkgs.fontconfig.out}/etc/fonts/conf.d/*.conf; do
          case $(basename "$f") in 50-user.conf | 51-local.conf) continue ;; esac
          ln -s "$f" $out/
        done
      '';
      fontsConf = pkgs.writeText "liquid-glass-lens-fonts.conf" ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <dir>${pkgs.inter}/share/fonts</dir>
          <dir>${outfit}/share/fonts</dir>
          <dir>${pkgs.dejavu_fonts}/share/fonts</dir>
          <include>${fontRules}</include>
          <cachedir prefix="xdg">liquid_glass_lens/fontconfig</cachedir>
        </fontconfig>
      '';

      mesa = pkgs.mesa;
    in
    {
      devShells.${system}.render = pkgs.mkShellNoCC {
        packages = [
          pkgs.flutter350
          # `flutter build linux` compiles the runner with clang++ and finds
          # GTK through pkg-config. Both come from the shell so a host
          # toolchain (Ubuntu's /usr/bin/clang++ in CI) is never mixed with
          # Nix libraries.
          pkgs.clang
          pkgs.pkg-config
          pkgs.xvfb-run
          pkgs.imagemagick
          pkgs.rsync
          pkgs.git
          pkgs.fontconfig
        ];

        env = {
          # tool/render-lib.sh checks this before re-entering the shell.
          LGL_RENDER_ENV = "1";

          FONTCONFIG_FILE = "${fontsConf}";

          # Pinned Mesa, software rendering only, for both GLX and EGL.
          LIBGL_DRIVERS_PATH = "${mesa}/lib/dri";
          __EGL_VENDOR_LIBRARY_FILENAMES = "${mesa}/share/glvnd/egl_vendor.d/50_mesa.json";
          __GLX_VENDOR_LIBRARY_NAME = "mesa";
          LIBGL_ALWAYS_SOFTWARE = "1";
          GALLIUM_DRIVER = "llvmpipe";
          # llvmpipe otherwise sizes its vectors to the host CPU (AVX2,
          # AVX-512); 128 bits is available on every x86_64 machine.
          LP_NATIVE_VECTOR_WIDTH = "128";
          LD_LIBRARY_PATH = lib.makeLibraryPath [
            mesa
            pkgs.libglvnd
            pkgs.wayland
          ];

          LC_ALL = "C.UTF-8";
        };
      };
    };
}
