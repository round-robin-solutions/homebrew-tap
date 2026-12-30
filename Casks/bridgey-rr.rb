cask "bridgey-rr" do
  version "1.1.1"
  sha256 "28f636858b381cd20d3378577f1a3ce9b242f9566d10a45668e236c9a7c0d9a9"

  url "https://github.com/round-robin-solutions/bridgey/releases/download/v#{version}/Bridgey-RR-#{version}-macOS.dmg",
      verified: "github.com/round-robin-solutions/bridgey/"
  name "Bridgey by Round Robin"
  desc "Share clipboard, files and notifications with an Android phone over Wi-Fi"
  homepage "https://github.com/round-robin-solutions/bridgey"

  # Prefer the newest Stable release. Until one exists, the newest beta is the
  # newest build, so betas are accepted as a fallback.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+(?:-rr\.\d+)?(?:-beta\.\d+)?)$/i)
    strategy :github_releases do |json, regex|
      releases = json.reject { |release| release["draft"] }
      stable = releases.reject { |release| release["prerelease"] }
      (stable.presence || releases).filter_map do |release|
        match = release["tag_name"]&.match(regex)
        match[1] if match
      end
    end
  end

  auto_updates true
  depends_on arch: :arm64
  # Homebrew can only name a major version here; the caveats give the real minimum, macOS 13.3.
  depends_on macos: :ventura

  app "Bridgey by Round Robin.app"

  postflight_steps do
    # The app is ad-hoc signed (no Apple Developer membership yet), so Gatekeeper
    # would block the first launch of a quarantined copy. Clear the flag here.
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine", "{{appdir}}/Bridgey by Round Robin.app"],
        writable_paths: ["{{appdir}}/Bridgey by Round Robin.app"],
        must_succeed:   false
  end

  zap trash: [
    "~/Library/Application Support/in.roundrobin.bridgey",
    "~/Library/Caches/in.roundrobin.bridgey",
    "~/Library/HTTPStorages/in.roundrobin.bridgey",
    "~/Library/Preferences/in.roundrobin.bridgey.plist",
    "~/Library/Saved Application State/in.roundrobin.bridgey.savedState",
    "~/Library/WebKit/in.roundrobin.bridgey",
  ]

  caveats "Bridgey needs macOS 13.3 or later."
end
