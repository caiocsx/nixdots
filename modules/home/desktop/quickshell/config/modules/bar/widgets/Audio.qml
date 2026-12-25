import qs.core
import qs.services as Services
import qs.components

IconButton {
    readonly property Services.Audio.Channel output: Services.Audio.output

    visible: output.available
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    iconSize: Theme.font.lg - 1

    icon: Icons.volumeIcon(output.volume, output.muted)

    iconColor: output.muted ? Theme.withAlpha(Theme.muted, 0.7) : Theme.foreground

    onRightClicked: output.toggleMute()
    onScrolled: delta => {
        if (delta !== 0)
            output.setVolume(output.volume + Math.sign(delta) * 0.05);
    }
}
