import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import "home"

ColumnLayout {
    readonly property bool playerMenuOpen: media.playerMenuOpen
    onVisibleChanged: if (visible) {
        if (Config.weatherEnabled && !Weather.available)
            Weather.refresh();
        if (Config.brightnessAvailable)
            Brightness.refresh();
    }

    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    spacing: Theme.sectionSpacing

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.cardSpacing

        SystemInfoCard {}
        ClockCard {}
    }

    MediaCard {
        id: media
    }
    QuickToggleGrid {}
    DeviceSliders {}
}
