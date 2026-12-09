cask "lux" do
  version "1.8.4"
  sha256 "d666513ebb2534b435c9864c8f8f7afe38b700fb13288a4a9abf9504f70addc6"

  url "https://github.com/lcajigasm/lux/releases/download/v#{version}/lux-macos-universal.dmg"
  name "Lux"
  desc "Ultra-fast native code editor"
  homepage "https://github.com/lcajigasm/lux"

  livecheck do
    url :url
    strategy :github_releases do |json, regex|
      json.map do |release|
        next if release["draft"] || release["prerelease"]

        assets = release.fetch("assets", []).map { |asset| asset["name"] }
        next unless assets.include?("lux-macos-universal.dmg")

        match = release["tag_name"]&.match(regex)
        next unless match

        match[1]
      end
    end
  end

  depends_on :macos

  # Bundle id dev.lux.editor. Settings live in ~/.config/lux (settings.json).
  app "Lux.app"
  # Puts `lux` on PATH. The bundle CLI opens the running editor or starts Lux.app.
  binary "#{appdir}/Lux.app/Contents/SharedSupport/bin/lux", target: "lux"

  zap trash: [
    "~/.config/lux",
    "~/Library/Saved Application State/dev.lux.editor.savedState",
  ]
end
