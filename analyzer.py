from pathlib import Path

from PySide6.QtCore import QObject, Signal, Slot, Property, QUrl
from PIL import Image
import numpy as np
from tensorflow.keras.models import load_model

MODELS_FOLDER = Path(__file__).resolve().parent / 'models'
MODEL_NAME    = 'apple_fresh_rotten.keras'  # default model
MODEL_EXTENSIONS = ('.keras', '.h5')


class Analyzer(QObject):
    changed = Signal()

    def __init__(self):
        super().__init__()
        self._verdict = '-'
        self._prob = 0.0
        self._models = self._find_models()
        self._current_model = ''
        self.model = None

        for name in self._models:
            try:
                self._load_model(name)
                break
            except Exception as exc:
                print(f'Failed to load model {name}: {exc}')

    @staticmethod
    def _find_models():
        if not MODELS_FOLDER.is_dir():
            return []
        names = sorted(
            path.name
            for path in MODELS_FOLDER.iterdir()
            if path.is_file() and path.suffix.lower() in MODEL_EXTENSIONS
        )
        if MODEL_NAME in names:
            names.remove(MODEL_NAME)
            names.insert(0, MODEL_NAME)
        return names

    def _load_model(self, name):
        self.model = load_model(str(MODELS_FOLDER / name))
        self._current_model = name

    @Property('QVariantList', notify=changed)
    def models(self):
        return self._models

    @Property(str, notify=changed)
    def currentModel(self):
        return self._current_model

    @Slot(str)
    def selectModel(self, name):
        if name == self._current_model or name not in self._models:
            return
        try:
            self._load_model(name)
        except Exception as exc:
            print(f'Failed to load model {name}: {exc}')
            return
        self._verdict = '-'
        self._prob = 0.0
        self.changed.emit()

    def _classify(self, t_min, t_max, prob):
        """Three-class verdict: fresh / manual review / rotten."""
        if prob < t_min:
            return 'fresh'
        if prob > t_max:
            return 'rotten'
        return 'review'

    @Property(str, notify=changed)
    def verdict(self):
        return self._verdict

    @Property(float, notify=changed)
    def probability(self):
        return self._prob

    @Slot(str, float, float)
    def analyze(self, image_url, t_min, t_max):
        if self.model is None:
            return

        path = QUrl(image_url).toLocalFile() or image_url
        try:
            img = Image.open(path).convert('RGB')
        except Exception as exc:
            print(f'Failed to open image {path}: {exc}')
            return

        img = img.resize((224, 224))
        arr = np.asarray(img, dtype=np.float32)[None, ...]

        prob = float(self.model.predict(arr, verbose=0)[0, 0])

        t_min = min(1.0, max(0.0, float(t_min)))
        t_max = min(1.0, max(0.0, float(t_max)))
        if t_min > t_max:
            t_min, t_max = t_max, t_min

        self._prob = prob
        self._verdict = self._classify(t_min, t_max, prob)

        self.changed.emit()
