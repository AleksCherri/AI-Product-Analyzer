import sys
from pathlib import Path

from PySide6.QtWidgets import QApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QUrl

from analyzer import Analyzer


if __name__ == '__main__':
    # Qt.labs.platform.FileDialog needs QApplication (Qt Widgets) on Linux
    # to use the native file dialog implementation.
    app = QApplication(sys.argv)
    engine = QQmlApplicationEngine()

    analyzer = Analyzer()
    engine.rootContext().setContextProperty('analyzer', analyzer)

    qml_file = Path(__file__).resolve().parent / 'qml' / 'Main.qml'
    engine.load(QUrl.fromLocalFile(str(qml_file)))

    exit_code = app.exec()
    # Destroy the QML tree before the Analyzer object so bindings are not
    # evaluated against a null context property during shutdown.
    del engine
    sys.exit(exit_code)
