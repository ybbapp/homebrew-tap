class Geminidock < Formula
  desc "Dispatch tasks to Gemini for macOS via CLI and MCP"
  homepage "https://github.com/ybbapp/geminidock"
  url "https://github.com/ybbapp/geminidock/archive/e0f7c71e9387062ebeb22c651f088eb21c1ef572.tar.gz"
  version "1.4.0"
  sha256 "832ed01f5fbe3da113129f1b99fa834e3f0dde5f2c5980b78115d968ca4a0a07"
  license "MIT"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    system "swiftc", "-O", "-framework", "Cocoa", "-framework", "ApplicationServices",
           "ax_helper.swift", "-o", "gemini-ax-helper"
    libexec.install "gemini-ax-helper", "gemini-app-run", "mcp_server.py", "run_status.py",
                    "scripts", "skills", "AGENTS-snippet.md", "MAIN-USE.md", "docs", "examples",
                    "setup-colab.sh", "setup-mcp.sh", "colab_mcp_bridge.py"
    bin.install_symlink libexec/"gemini-app-run" => "geminidock"
    bin.install_symlink libexec/"gemini-app-run"
  end

  def caveats
    <<~EOS
      Sign in to Gemini.app and connect your project folder in Task settings.
      Grant Accessibility access to your host app and #{opt_libexec}/gemini-ax-helper.
      To configure Codex, run:
        bash #{opt_libexec}/scripts/setup-agent.sh --prefix #{opt_libexec} --agent codex --no-agents-md
    EOS
  end

  test do
    assert_match "prepare-pool", shell_output("#{bin}/geminidock --help")
    assert_predicate libexec/"gemini-ax-helper", :executable?
  end
end
