cask "1shot" do
  version "0.12.0"
  sha256 "809518956b155990747e2555ee9cf9424cd9877d955cb9622720a4f9923945b1"

  url "https://github.com/itdar/1shot-dist/releases/download/v0.12.0/1shot-#{version}.zip"
  name "1shot"
  desc "Types stored logins into the focused field without exposing them to agents"
  homepage "https://github.com/itdar/1shot-dist"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "1shot.app"
  binary "#{appdir}/1shot.app/Contents/Helpers/1shot-cli.app/Contents/MacOS/1shot-cli", target: "1shot"

  # Upgrades replace the app: stop the old one first, then start the new one in the background
  # (the field button, the hotkey and the menu bar icon work only while 1shot runs).
  # Not `uninstall quit:`: Homebrew then reopens the app in the foreground with its window.
  preflight do
    system_command "/usr/bin/pkill", args: ["-x", "1shot"], must_succeed: false
  end

  postflight do
    system_command "/usr/bin/open", args: ["-g", "#{appdir}/1shot.app"]
  end

  uninstall signal: [["TERM", "dev.gino.1shot.app"]]

  zap trash: [
    "~/.config/1shot",
    "~/Library/Logs/1shot",
    "~/Library/Preferences/dev.gino.1shot.app.plist",
  ]

  caveats <<~EOS
    Give Accessibility permission to 1shot, to 1shot-cli, and to the app
    that runs `1shot fill` (Terminal, iTerm, or your agent host):
      System Settings > Privacy & Security > Accessibility

    Passwords are in the 1shot-only keychain group. Uninstalling does not
    delete them. Run `1shot reset` first to delete all 1shot data.
  EOS
end
