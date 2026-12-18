import sys
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtCore import QUrl

from analyzer import Analyzer


if __name__ == '__main__':
    app = QGuiApplication(sys.argv)
    engine = QQmlApplicationEngine()

    analyzer = Analyzer()
    engine.rootContext().setContextProperty('analyzer', analyzer)

    engine.load(QUrl('qml/Main.qml'))

    sys.exit(app.exec())
