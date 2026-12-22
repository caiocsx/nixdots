import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components.controls

ColumnLayout {
    spacing: Theme.gap

    function refresh() {
        Brightness.refresh();
    }

    ValueSlider {
        from: 1
        to: 100
        value: Math.round(Brightness.value * 100)
        label: "Brightness"
        suffix: "%"
        onMoved: v => Brightness.setValue(v / 100)
    }
}
