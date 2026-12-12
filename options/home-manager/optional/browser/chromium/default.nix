{homes, ...}: {
  programs.chromium = {
    enable = homes.browser.chromium.enable;
    extensions = [
      {id = "ddkjiahejlhfcafbddmgiahcphecmpfh";} # ublock origin lite
      {id = "ghmbeldphafepmbegfdlkpapadhbakde";} # proton pass
    ];
  };
}
