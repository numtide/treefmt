{
  description = "treefmt: the formatter multiplexer";

  nixConfig = {
    extra-substituters = ["https://cache.numtide.com"];
    extra-trusted-public-keys = ["niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="];
  };

  inputs = {
    blueprint = {
      url = "github:numtide/blueprint";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-compat.url = "github:nix-community/flake-compat";
    nix-filter.url = "github:numtide/nix-filter";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Blueprint adds a top-level `__functor` that calls `self.lib.__functor`.
  # Treefmt has no lib, so the call always fails. The `iets-classic`
  # nix-eval-jobs on nixbot calls it and stops with "attribute '__functor'
  # missing". Remove this workaround when the evaluator is fixed.
  outputs = inputs:
    builtins.removeAttrs (inputs.blueprint {
      inherit inputs;
      prefix = "nix/";
    }) ["__functor"];
}
