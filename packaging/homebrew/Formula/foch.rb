class Foch < Formula
  desc "EU4 mod analysis, merging and language server toolkit"
  homepage "https://github.com/Acture/foch"
  url "https://github.com/Acture/foch/releases/download/v0.0.2/foch-0.0.2-source.tar.gz"
  sha256 "8d3aafb17d6ed411534773fcb5b225f3857f1aa5eeeab66350da45cd73b0afd4"
  license all_of: ["AGPL-3.0-only", "GPL-3.0-only", "MIT"]

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args(path: "src/apps/foch-cli"), "--bin", "foch"
    pkgshare.install "NOTICE.md", "LICENSE-MERGIRAF.txt"
  end

  test do
    ENV["HOME"] = testpath
    ENV["XDG_CONFIG_HOME"] = testpath/".config"
    (testpath/"local_patch/descriptor.mod").write 'name="Homebrew test"'
    (testpath/"foch.toml").write <<~TOML
      [project]
      game = "eu4"

      [[project.mods]]
      id = "local_patch"
      path = "local_patch"
    TOML

    output = shell_output("#{bin}/foch input inspect #{testpath}/foch.toml")
    assert_match "game: eu4", output
    assert_match "local_patch", output
    assert_match (testpath/"local_patch").to_s, output
    assert_match "cwt-schema", shell_output("#{bin}/foch --version")
  end
end
