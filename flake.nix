{
  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
        {
          packages.default =
            pkgs.rustPlatform.buildRustPackage(_:
              {
                pname = "neptun";
                version = "v2.2.3";
                src = ./.;
                cargoHash = "sha256-iC9ExjPp6OAaMY8rfg9wuzRk4YTbSV/MXB3Nzg4tpYc=";
                prePatch = ''
                      find -name '*.sh' -exec sed -i 's/\/bin\/bash/\/usr\/bin\/env bash/' {} \;
                    '';
                # test result: FAILED. 20 passed; 1 failed; 14 ignored; 0 measured; 0 filtered out; finished in 7.78s
                # doCheck = false;
                buildPhase = ''
                      cargo build --bin neptun-cli --release
                    '';
                installPhase = ''
                      mkdir -p $out/bin
                      cp target/release/neptun-cli $out/bin
                    '';
                env = {
                  RUSTFLAGS = "-C link-arg=-L${pkgs.libpcap}/lib";
                };
                nativeBuildInputs = with pkgs; [ git ];
                propagatedBuildInputs = with pkgs; [ pkg-config libpcap ];
              });
        });
}
