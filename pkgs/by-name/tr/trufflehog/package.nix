{
  lib,
  fetchFromGitHub,
  buildGoModule,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "trufflehog";
  version = "3.100.1";

  src = fetchFromGitHub {
    owner = "trufflesecurity";
    repo = "trufflehog";
    tag = "v${finalAttrs.version}";
    hash = "sha256-z3J8QaCXWD4nGejm6BRpAJCtVK0H9n3MGro0VqTnfTA=";
  };

  vendorHash = "sha256-B4ocfZFvRQIy3+Ve301HIbUFPSxdzvp+t/lSALc6gUU=";

  patches = [ ./disable-self-update.patch ];

  proxyVendor = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/trufflesecurity/trufflehog/v3/pkg/version.BuildVersion=${finalAttrs.version}"
  ];

  # Test cases run git clone and require network access
  doCheck = false;

  postInstall = ''
    rm $out/bin/{generate,snifftest}
  '';

  doInstallCheck = true;

  postInstallCheck = ''
    printf 'benign fixture\n' > "$TMPDIR/trufflehog-fixture.txt"
    scanFixture() {
      "$out/bin/trufflehog" filesystem "$TMPDIR/trufflehog-fixture.txt" \
        --no-verification --fail-on-scan-errors "$@"
    }
    scanFixture
    scanFixture --no-update
  '';

  meta = {
    description = "Find credentials all over the place";
    homepage = "https://github.com/trufflesecurity/trufflehog";
    changelog = "https://github.com/trufflesecurity/trufflehog/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      fab
      sarcasticadmin
    ];
    mainProgram = "trufflehog";
  };
})
