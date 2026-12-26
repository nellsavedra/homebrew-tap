cask "notesticks" do
  version "0.1.5"
  sha256 "b582ddda8c735ec0d99d0ef3eb64e398950a5cb542aa5856dc3281f7c59ba409"

  url "https://github.com/nellsavedra/note-sticks/archive/refs/tags/v#{version}.tar.gz"
  name "NoteSticks"
  desc "Sticky note that floats over every app and keeps what you write"
  homepage "https://github.com/nellsavedra/note-sticks"

  depends_on macos: :ventura

  app "note-sticks-#{version}/build/NoteSticks.app"
  binary "notesticks"

  # There is no prebuilt app: this compiles the source on this Mac.
  # Homebrew keeps it out of the home folder, where Swift has its caches.
  preflight_steps do
    run "note-sticks-{{version}}/scripts/build-app.sh",
        args:         ["--disable-sandbox", "--cache-path", ".build/cache",
                       "--config-path", ".build/config", "--security-path", ".build/security"],
        base:         :staged_path,
        print_stdout: true
    remove "note-sticks-{{version}}/.build", recursive: true
    # Without arguments the app opens through macOS, not as a child of the
    # terminal: otherwise macOS would ask for the microphone for the terminal.
    write_file "notesticks", <<~SH
      #!/bin/sh
      app="{{appdir}}/NoteSticks.app"
      [ $# -eq 0 ] && exec /usr/bin/open "$app"
      exec "$app/Contents/MacOS/NoteSticks" "$@"
    SH
    set_permissions "notesticks", "0755"
  end

  uninstall quit: "app.notesticks.NoteSticks"

  # The notes stay, even with --zap: ~/Library/Application Support/NoteSticks
  zap trash: "~/Library/Preferences/app.notesticks.NoteSticks.plist"
end
