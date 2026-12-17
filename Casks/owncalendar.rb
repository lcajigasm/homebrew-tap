cask "owncalendar" do
  version "0.2.1"
  sha256 "8cfa05de121557cf15d8e588f47d92f9b693d1f600b8ea0d3c5eb3cf07053c03"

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
