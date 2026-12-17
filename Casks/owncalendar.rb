cask "owncalendar" do
  version "0.2.0"
  sha256 "54c111ee7c754312f98e58b5135862472f16391a4f860bf7eb32e4782c75bdd9"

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
