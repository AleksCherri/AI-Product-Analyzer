import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform as Platform

ApplicationWindow {
    id: window
    width: 900
    height: 760
    visible: true
    title: "Product Freshness Analyzer"

    readonly property color freshColor: "#2ecc71"
    readonly property color reviewColor: "#f1c40f"
    readonly property color rottenColor: "#e74c3c"
    readonly property color neutralColor: "#95a5a6"

    readonly property real lowerThreshold: Math.min(minThreshold.value, maxThreshold.value)
    readonly property real upperThreshold: Math.max(minThreshold.value, maxThreshold.value)

    function mixColors(a, b, t) {
        t = Math.max(0.0, Math.min(1.0, t))
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t,
                       1.0)
    }

    // Green = fresh, yellow = manual review, red = rotten.
    // The color changes smoothly as the probability approaches the thresholds.
    readonly property color frameColor: {
        if (analyzer.verdict === "-")
            return neutralColor
        var p = analyzer.probability
        var lo = lowerThreshold
        var hi = upperThreshold
        if (p <= lo) {
            var t = lo > 0 ? p / lo : 0
            return mixColors(freshColor, reviewColor, t)
        }
        if (p >= hi) {
            var t2 = hi < 1 ? (p - hi) / (1 - hi) : 1
            return mixColors(reviewColor, rottenColor, t2)
        }
        return reviewColor
    }

    readonly property string verdictText: {
        switch (analyzer.verdict) {
        case "fresh":  return "Свежее"
        case "rotten": return "Испорчено"
        case "review": return "Ручной контроль"
        default:       return "—"
        }
    }

    readonly property color verdictColor: {
        switch (analyzer.verdict) {
        case "fresh":  return freshColor
        case "rotten": return rottenColor
        case "review": return reviewColor
        default:       return neutralColor
        }
    }

    readonly property string selectedFileName: {
        var source = preview.source.toString()
        if (source === "")
            return "Открыть файл"
        return decodeURIComponent(source.split('/').pop())
    }

    Platform.FileDialog {
        id: fileDialog
        title: "Выбрать изображение"
        fileMode: Platform.FileDialog.OpenFile
        nameFilters: ["Images (*.jpg *.jpeg *.png *.bmp *.webp)"]
        onAccepted: {
            preview.source = fileDialog.file
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // Model selector
        RowLayout {
            Layout.fillWidth: true
            Label {
                text: "Модель:"
                font.bold: true
            }
            ComboBox {
                id: modelSelector
                Layout.fillWidth: true
                model: analyzer.models
                currentIndex: analyzer.models.indexOf(analyzer.currentModel)
                onActivated: analyzer.selectModel(currentText)
            }
        }

        // Colorful frame around the image. Its color reflects the model's confidence:
        // green = fresh, yellow = manual review, red = rotten.
        Rectangle {
            id: imageFrame
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            clip: true
            color: window.frameColor
            Behavior on color {
                ColorAnimation { duration: 300 }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 10
                radius: 8
                color: "#1b1b1b"

                Image {
                    id: preview
                    anchors.fill: parent
                    anchors.margins: 4
                    fillMode: Image.PreserveAspectFit
                    cache: false
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Button {
                id: openButton
                text: window.selectedFileName
                Layout.maximumWidth: 320
                onClicked: fileDialog.open()
            }

            Button {
                id: analyzeButton
                text: "Анализ"
                enabled: preview.source.toString() !== "" && analyzer.currentModel !== ""
                onClicked: analyzer.analyze(preview.source, minThreshold.value, maxThreshold.value)
            }
        }

        // Minimum threshold (fresh below it)
        RowLayout {
            Layout.fillWidth: true

            Label {
                text: "Мин. порог:"
                Layout.preferredWidth: 100
            }

            Slider {
                id: minThreshold
                Layout.fillWidth: true
                from: 0.0
                to: 1.0
                stepSize: 0.01
                value: 0.4
                onValueChanged: {
                    if (value > maxThreshold.value)
                        maxThreshold.value = value
                }
            }

            TextField {
                id: minThresholdInput
                Layout.preferredWidth: 80
                horizontalAlignment: TextInput.AlignHCenter
                text: minThreshold.value.toFixed(2)
                validator: DoubleValidator {
                    bottom: 0.0
                    top: 1.0
                    decimals: 3
                    notation: DoubleValidator.StandardNotation
                }
                onEditingFinished: {
                    var value = parseFloat(text.replace(',', '.'))
                    if (!isNaN(value)) {
                        value = Math.min(1.0, Math.max(0.0, value))
                        minThreshold.value = value
                        if (maxThreshold.value < value)
                            maxThreshold.value = value
                    }
                    text = minThreshold.value.toFixed(2)
                }
            }

            Connections {
                target: minThreshold
                function onValueChanged() {
                    if (!minThresholdInput.activeFocus)
                        minThresholdInput.text = minThreshold.value.toFixed(2)
                }
            }
        }

        // Maximum threshold (rotten above it)
        RowLayout {
            Layout.fillWidth: true

            Label {
                text: "Макс. порог:"
                Layout.preferredWidth: 100
            }

            Slider {
                id: maxThreshold
                Layout.fillWidth: true
                from: 0.0
                to: 1.0
                stepSize: 0.01
                value: 0.6
                onValueChanged: {
                    if (value < minThreshold.value)
                        minThreshold.value = value
                }
            }

            TextField {
                id: maxThresholdInput
                Layout.preferredWidth: 80
                horizontalAlignment: TextInput.AlignHCenter
                text: maxThreshold.value.toFixed(2)
                validator: DoubleValidator {
                    bottom: 0.0
                    top: 1.0
                    decimals: 3
                    notation: DoubleValidator.StandardNotation
                }
                onEditingFinished: {
                    var value = parseFloat(text.replace(',', '.'))
                    if (!isNaN(value)) {
                        value = Math.min(1.0, Math.max(0.0, value))
                        maxThreshold.value = value
                        if (minThreshold.value > value)
                            minThreshold.value = value
                    }
                    text = maxThreshold.value.toFixed(2)
                }
            }

            Connections {
                target: maxThreshold
                function onValueChanged() {
                    if (!maxThresholdInput.activeFocus)
                        maxThresholdInput.text = maxThreshold.value.toFixed(2)
                }
            }
        }

        // Verdict label with color formatting
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: verdictLabel.implicitHeight + 20
            radius: 10
            color: "#252525"
            border.width: 2
            border.color: window.verdictColor

            Label {
                id: verdictLabel
                anchors.centerIn: parent
                textFormat: Text.RichText
                font.pixelSize: 20
                font.bold: true
                text: "Вердикт: <font color=\"" + window.verdictColor + "\"><b>" + window.verdictText + "</b></font>" +
                      " | P(rotten): <font color=\"" + window.frameColor + "\"><b>" +
                      analyzer.probability.toFixed(3) + "</b></font>"
            }
        }
    }
}
