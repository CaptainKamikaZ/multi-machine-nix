{
  # Empty fallback so `nix flake check` and fresh clones evaluate using
  # ./vars.example.nix when `--override-input hostVars path:/etc/nixos`
  # is not provided.
  outputs = _: {};
}
