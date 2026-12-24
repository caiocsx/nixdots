import QtQuick
import qs.components
import qs.core
import qs.services as Services

IconButton {
    visible: Services.Audio.hasOutput
    acceptedButtons: Qt.RightButton
    iconSize: Theme.font.lg - 1

    icon: {
        if (Services.Audio.muted)
            return Icons.volumeMuted;

        const levels = Icons.volumeLevels;
        const index = Math.floor(Services.Audio.volume * levels.length);
        return levels[Math.min(index, levels.length - 1)];
    }

    iconColor: Services.Audio.muted ? Theme.withAlpha(Theme.muted, 0.7) : Theme.foreground

    onRightClicked: Services.Audio.toggleMute()
    onScrolled: delta => {
        if (delta !== 0)
            Services.Audio.setVolume(Services.Audio.volume + Math.sign(delta) * 0.05);
    }
}
