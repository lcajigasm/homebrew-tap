cask "owncalendar" do
  version "0.3.1"
  sha256 "383503f73d7e632b71cc4327375fd2da7d76a2f34c63ff59d2da66e2654e2865"

  url "https://github.com/lcajigasm/ownCalendar/releases/download/v#{version}/ownCalendar-#{version}-universal.dmg"
  name "ownCalendar"
  desc "Local calendar and tasks with your own sync and booking services"
  homepage "https://lcajigasm.github.io/ownCalendar/"

  # The disk image is named after the version, so each release is checked
  # for its own asset.
  livecheck do
    url :url
    strategy :github_releases do |json, regex|
      json.map do |release|
        next if release["draft"] || release["prerelease"]

        match = release["tag_name"]&.match(regex)
        next unless match

        assets = release.fetch("assets", []).map { |asset| asset["name"] }
        next unless assets.include?("ownCalendar-#{match[1]}-universal.dmg")

        match[1]
      end
    end
  end

  depends_on macos: :sonoma

  # Bundle id dev.owncalendar.mac, with the Widgets and Share extensions.
  app "OwnCalendar.app"

  zap trash: [
    "~/Library/Containers/dev.owncalendar.mac",
    "~/Library/Containers/dev.owncalendar.mac.Share",
    "~/Library/Containers/dev.owncalendar.mac.Widgets",
    "~/Library/Group Containers/group.dev.owncalendar.mac",
  ]
end
