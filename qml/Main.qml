import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

ApplicationWindow {
    width: 800
    height: 600
    visible: true
    title: "Apple Freshness Analyzer"

    FileDialog {
        id: fileDialog
        title: "Выбрать изображение"
        nameFilters: ["Images (*.jpg *.jpeg *.png *.bmp *.webp)"]
        onAccepted: {
            preview.source = selectedFile
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10

        // Add a fun, colorful frame around the image widget that describes its probability to be rotten (gradient between red and green)
        Image {
            id: preview
            Layout.fillWidth: true
            Layout.fillHeight: true
            fillMode: Image.PreserveAspectFit
        }

        RowLayout {
            // Error on interaction: qrc:/qt/qml/org/kde/breeze/impl/ButtonBackground.qml:19: TypeError: Cannot call method 'hasOwnProperty' of null
            Button {
                text: "Открыть файл" // Replace it with opened file name
                onClicked: fileDialog.open()
            }

            Button {
                text: "Анализ"
                enabled: preview.source.toString() !== ""
                onClicked: analyzer.analyze(preview.source, threshold.value)
            }
        }

        Slider { // Add an input field for exact values.
            id: threshold
            from: 0.0
            to: 1.0
            value: 0.5
        }

        Label { // Make it clearer and more noticeable; add color formatting to the text
            text: "Вердикт: " + analyzer.verdict +
            " | P(rotten): " + analyzer.probability.toFixed(3)
        }
    }
}
