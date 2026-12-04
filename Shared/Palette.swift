import SwiftUI

/// Moo's color tokens. Values live in Shared/Assets.xcassets (Day and Night appearances); see DESIGN.md.
enum Palette {
    static let background = Color("MooBackground")
    static let card = Color("MooCard")
    static let text = Color("MooText")
    static let quiet = Color("MooQuiet")
    /// The side she fed on last: the filled button, pill or half.
    static let selected = Color("MooNext")
    static let onSelected = Color("MooOnNext")
    static let hairline = Color("MooHairline")
    static let halo = Color("MooHalo")
    static let butter = Color("MooButter")
    static let blush = Color("MooBlush")

    /// Sticker colors for the menu cards. Muted at night so nothing glares in a dark room.
    static let tileClover = Color("MooTileClover")
    static let tileBlush = Color("MooTileBlush")
    static let tileButter = Color("MooTileButter")
    static let tileSpots = Color("MooTileSpots")
    static let tileLilac = Color("MooTileLilac")
    static let tilePeach = Color("MooTilePeach")

    /// The night light glow. Fixed colors: it is always night when it is on.
    enum NightLight {
        static let center = Color(red: 0x4A / 255, green: 0x2C / 255, blue: 0x12 / 255)
        static let middle = Color(red: 0x2A / 255, green: 0x19 / 255, blue: 0x0B / 255)
        static let edge = Color(red: 0x0E / 255, green: 0x09 / 255, blue: 0x06 / 255)
        static let text = Color(red: 0xD3 / 255, green: 0x9E / 255, blue: 0x55 / 255)
    }
}

extension Text {
    func styled(_ font: Font, _ color: Color) -> Text {
        self.font(font).foregroundStyle(color)
    }

    func serifItalic(_ font: Font) -> Text {
        self.font(font).fontDesign(.serif).italic()
    }
}
