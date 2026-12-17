class Notesticks < Formula
  desc "Sticky note that floats over every app and keeps what you write"
  homepage "https://github.com/nellsavedra/note-sticks"
  url "https://github.com/nellsavedra/note-sticks.git",
      tag:      "v0.1.0",
      revision: "c425ad9e7010496baa5ffbfd94df49e949ca4cb8"
  license "MIT"
  head "https://github.com/nellsavedra/note-sticks.git", branch: "main"

  depends_on macos: :ventura

  uses_from_macos "swift" => :build

  def install
    system "./scripts/build-app.sh", *std_swift_args
    prefix.install "build/NoteSticks.app"

    # Without arguments the app opens through macOS, not as a child of the
    # terminal: otherwise macOS would ask for the microphone for the terminal.
    (bin/"notesticks").write <<~SH
      #!/bin/sh
      app="#{opt_prefix}/NoteSticks.app"
      [ $# -eq 0 ] && exec /usr/bin/open "$app"
      exec "$app/Contents/MacOS/NoteSticks" "$@"
    SH
  end

  def caveats
    <<~EOS
      Open the app with:
        notesticks

      To have it in the Applications folder as well:
        ln -s "#{opt_prefix}/NoteSticks.app" /Applications/

      Your notes are in ~/Library/Application Support/NoteSticks.
      Updating or uninstalling does not touch them.
    EOS
  end

  test do
    ENV["NOTESTICKS_DATA_DIR"] = testpath.to_s
    system bin/"notesticks", "add", "--text", "Hello from Homebrew"
    assert_match "Hello from Homebrew", shell_output("#{bin}/notesticks list")
    system "/usr/bin/codesign", "--verify", "--strict", prefix/"NoteSticks.app"
  end
end
