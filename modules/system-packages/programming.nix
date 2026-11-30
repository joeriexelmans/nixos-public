{ config, pkgs, nix-vscode-extensions, ... }:
# let
#   myVsCode = (pkgs.vscode-with-extensions.override {
#     vscodeExtensions = [
#       pkgs.vscode-extensions.jnoortheen.nix-ide
#       pkgs.vscode-marketplace-release.ast-grep.ast-grep-vscode
#     ];
#   });
# in
let
  exts = nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system}.vscode-marketplace-release;

  myVsCode = pkgs.vscode-with-extensions.override {
    vscodeExtensions = [
      pkgs.vscode-extensions.jnoortheen.nix-ide
      exts.ast-grep.ast-grep-vscode
    ];
  };
in
{
  nixpkgs.config.permittedInsecurePackages = [
    # "openssl-1.1.1w" # needed for Sublime Text 4
  ];

  # nixpkgs.overlays = [ nix-vscode-extensions.overlays.default ];

  environment.systemPackages = with pkgs; [
    git
    myVsCode
    ast-grep
    sublime-merge
    graphviz
  ];
}