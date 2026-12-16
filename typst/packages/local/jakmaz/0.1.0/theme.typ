// Core palette, typography, monochrome code theme, and brand mark for jakmaz documents.

#let palette = (
  fg: rgb("#0a0a0a"),
  ink: rgb("#171717"),
  sub: rgb("#525252"),
  muted: rgb("#737373"),
  soft: rgb("#a3a3a3"),
  border: rgb("#e5e5e5"),
  surface: rgb("#f7f7f7"),
  code-bg: rgb("#fafafa"),
  quote-bar: rgb("#d4d4d4"),
)

#let fonts = (
  sans: ("Geist", "SF Pro Text", "Helvetica Neue", "Apple Color Emoji"),
  heading: ("Geist", "SF Pro Display", "Helvetica Neue", "Apple Color Emoji"),
  serif: ("Geist Serif", "Geist", "Georgia", "Apple Color Emoji"),
  mono: ("Geist Mono", "JetBrains Mono", "SF NS Mono", "Menlo"),
)

#let mono-theme = bytes("<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">
<plist version=\"1.0\">
<dict>
  <key>name</key><string>Jakmaz Monochrome</string>
  <key>settings</key>
  <array>
    <dict>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#171717</string>
        <key>background</key><string>#fafafa</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>comment, punctuation.definition.comment</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#a3a3a3</string>
        <key>fontStyle</key><string>italic</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>string, constant.numeric, constant.language, constant.character, markup.inline.raw</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#737373</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>keyword, storage.type, storage.modifier, entity.name.tag, support.type.property-name</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#0a0a0a</string>
        <key>fontStyle</key><string>bold</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>entity.name.function, entity.name.type, support.function, variable.function</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#171717</string>
        <key>fontStyle</key><string>bold</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>keyword.operator, punctuation, meta.brace</string>
      <key>settings</key>
      <dict>
        <key>foreground</key><string>#525252</string>
      </dict>
    </dict>
  </array>
</dict>
</plist>")

#let jm-logo(color: "#737373", height: 8.5pt) = image(
  bytes(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"12.85 36.37 109.77 62.72\">"
    + "<g transform=\"matrix(1.0453968,0,0,1.0453968,-3.0748757,-3.0748768)\">"
    + "<path fill=\"" + color + "\" d=\"m 90.233331,97.733332 14.999999,-29.999999 15,29.999999 z\"/>"
    + "<path fill=\"" + color + "\" d=\"M 60.233333,97.733332 H 75.233334 L 97.733335,52.733333 90.233334,37.733335 Z\"/>"
    + "<path fill=\"" + color + "\" d=\"m 15.233335,97.733332 7.5,-15 15,2e-6 22.499998,-44.999999 7.5,14.999998 -22.499999,44.999999 z\"/>"
    + "</g></svg>"
  ),
  format: "svg",
  height: height,
)
