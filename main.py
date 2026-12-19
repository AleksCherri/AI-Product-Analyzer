import sys
from pathlib import Path

from PySide6.QtWidgets import QApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QUrl

from analyzer import Analyzer


if __name__ == '__main__':
    app = QApplication(sys.argv)
    engine = QQmlApplicationEngine()

    analyzer = Analyzer()
    engine.rootContext().setContextProperty('analyzer', analyzer)

    qml_file = Path(__file__).resolve().parent / 'qml' / 'Main.qml'
    engine.load(QUrl.fromLocalFile(str(qml_file)))

    exit_code = app.exec()

    del engine
    sys.exit(exit_code)
