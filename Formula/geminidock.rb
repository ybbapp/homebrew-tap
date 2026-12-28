class Geminidock < Formula
  desc "Dispatch tasks to Gemini for macOS via CLI and MCP"
  homepage "https://github.com/ybbapp/geminidock"
  url "https://github.com/ybbapp/geminidock/archive/e0f7c71e9387062ebeb22c651f088eb21c1ef572.tar.gz"
  version "1.4.5"
  sha256 "832ed01f5fbe3da113129f1b99fa834e3f0dde5f2c5980b78115d968ca4a0a07"
  license "MIT"
  revision 1

  depends_on arch: :arm64
  depends_on macos: :sequoia

  patch :DATA

  def install
    system "swiftc", "-O", "-framework", "Cocoa", "-framework", "ApplicationServices",
           "ax_helper.swift", "-o", "gemini-ax-helper"
    libexec.install "gemini-ax-helper", "gemini-app-run", "mcp_server.py", "run_status.py",
                    "scripts", "skills", "AGENTS-snippet.md", "MAIN-USE.md", "docs", "examples",
                    "setup-colab.sh", "setup-mcp.sh", "colab_mcp_bridge.py"
    bin.install_symlink libexec/"gemini-ax-helper"
    bin.install_symlink libexec/"gemini-app-run" => "geminidock"
    bin.install_symlink libexec/"gemini-app-run"
  end

  def caveats
    <<~EOS
      Sign in to Gemini.app and connect your project folder in Task settings.
      Request Accessibility access from your host app:
        gemini-ax-helper request-access
      To configure Codex, run:
        bash #{opt_libexec}/scripts/setup-agent.sh --prefix #{opt_libexec} --agent codex --no-agents-md
    EOS
  end

  test do
    assert_match "prepare-pool", shell_output("#{bin}/geminidock --help")
    assert_predicate libexec/"gemini-ax-helper", :executable?
  end
end

__END__
--- a/ax_helper.swift
+++ b/ax_helper.swift
@@ -2924,6 +2924,10 @@
 }
 
 func checkAccessibilityTrustedForGemini() -> Bool {
+    var options: [String: Any] = [:]
+    if cmd == "request-access" {
+        options[kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String] = true
+    }
     if #available(macOS 27.3, *) {
         // macOS 27.3 引入按应用授权（系统与 App 保护覆盖 / 辅助功能）；
         // 仅授权 com.google.GeminiMacOS 时，全局 AXIsProcessTrusted() 会返回 false。
@@ -2931,16 +2935,15 @@
         if let sym = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "kAXTrustedCheckOptionTargetBundleIdentifier"),
            let keyRef = sym.assumingMemoryBound(to: Unmanaged<CFString>?.self).pointee {
             let key = keyRef.takeUnretainedValue() as String
-            let options = [key: kGeminiBundleID] as CFDictionary
-            return AXIsProcessTrustedWithOptions(options)
-        }
-    }
-    return AXIsProcessTrusted()
+            options[key] = kGeminiBundleID
+        }
+    }
+    return AXIsProcessTrustedWithOptions(options as CFDictionary)
 }
 
 let trusted = checkAccessibilityTrustedForGemini()
 
-if cmd == "check" {
+if cmd == "check" || cmd == "request-access" {
     let installed = FileManager.default.fileExists(atPath: kGeminiAppPath)
     let running = getGeminiApp() != nil
     let snap = readScreenLockSleepSnapshot()
