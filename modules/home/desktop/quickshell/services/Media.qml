pragma Singleton

import Quickshell
import Quickshell.Services.Mpris

Singleton {
    readonly property var players: Mpris.players.values
    property string selectedPlayer: ""
    readonly property MprisPlayer activePlayer: players.find(p => p.dbusName === selectedPlayer) ?? players.find(p => p.isPlaying) ?? players[0] ?? null
}
