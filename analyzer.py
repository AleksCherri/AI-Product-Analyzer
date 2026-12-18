from PySide6.QtCore import QObject, Signal, Slot, Property, QUrl
from PIL import Image
import numpy as np
from tensorflow.keras.models import load_model

MODELS_FOLDER = 'models/'
MODEL_NAME    = 'apple_fresh_rotten.keras' # Add a model selector to the interface

class Analyzer(QObject):
    changed = Signal()

    def __init__(self):
        super().__init__()
        self._verdict = '-'
        self._prob = 0.0
        self.model = load_model(MODELS_FOLDER + MODEL_NAME)

    '''
    def _classify(self, t_min, t_max, prob): # For a three-class verdict
        return
    '''

    @Property(str, notify=changed)
    def verdict(self):
        return self._verdict

    @Property(float, notify=changed)
    def probability(self):
        return self._prob

    @Slot(str, float)
    def analyze(self, image_url, threshold):
        path = QUrl(image_url).toLocalFile()

        img = Image.open(path).convert('RGB')
        img = img.resize((224, 224))
        arr = np.asarray(img, dtype=np.float32)[None, ...]

        prob = float(self.model.predict(arr, verbose=0)[0, 0])

        self._prob = prob
        self._verdict = 'rotten' if prob >= threshold else 'fresh'
        #self._verdict = _classify(prob)

        self.changed.emit()
