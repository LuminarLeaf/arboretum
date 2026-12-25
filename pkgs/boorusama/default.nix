{
  appimageTools,
  fetchurl,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "Boorusama";
  version = "4.7.0";

  src = fetchurl {
    url = "https://github.com/khoadng/Boorusama/releases/download/v${finalAttrs.version}/boorusama-${finalAttrs.version}-linux-x64.AppImage";
    hash = "sha256-yuTd4dTPCt9erdvXWeDB3r5VpcBvHbeF/5zVt/8tBNk=";
  };

  extraPkgs = pkgs: [
    pkgs.mpv
    pkgs.libepoxy
    pkgs.lz4.lib
  ];
})
