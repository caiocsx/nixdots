import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

ColumnLayout {
    spacing: 10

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
