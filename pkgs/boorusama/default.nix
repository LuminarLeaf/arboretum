{
  appimageTools,
  fetchurl,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "Boorusama";
  version = "4.6.3";

  src = fetchurl {
    url = "https://github.com/khoadng/Boorusama/releases/download/v${finalAttrs.version}/boorusama-${finalAttrs.version}-linux-x64.AppImage";
    hash = "sha256-Mx6i9VGPsbSzv/d27+CU4Sv7xa951CakkAy/23QpS/0=";
  };

  extraPkgs = pkgs: [
    pkgs.mpv
    pkgs.libepoxy
    pkgs.lz4.lib
  ];
})
