# -*- coding: utf-8 -*-
"""
Paso 3 del laboratorio de PLN: resultados de las preguntas 1, 2, 3, 4 y 5.

Reproduce exactamente la carga, el barajado y la partición de los notebooks
(misma semilla 1337) y después:
  - P1: tokens promedio con spaCy en 15 ficheros de comp.graphics
  - P2: longitud real de las cabeceras
  - P4: un ejemplo de train/val con su etiqueta
  - P5: distribución de longitudes de los textos
  - P3: reentrena la RED CLÁSICA con validation_split = 0.1 y 0.3

Requisitos (una sola vez, en la terminal):
    pip install spacy
    python -m spacy download en_core_web_sm

Ejecución:
    python paso3_analisis.py > salida_paso3.txt
Tarda unos 2-3 minutos en CPU. Después, pega el contenido de salida_paso3.txt.
"""
import os
os.environ["KERAS_BACKEND"] = "tensorflow"
import pathlib, random
import numpy as np
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras.layers import TextVectorization
import spacy

print("Versión TensorFlow:", tf.__version__, "| Keras:", keras.__version__)

# ---------------------------------------------------------------- datos (igual que el notebook)
data_path = keras.utils.get_file(
    "news20.tar.gz",
    "http://www.cs.cmu.edu/afs/cs.cmu.edu/project/theo-20/www/data/news20.tar.gz",
    untar=True,
)
data_dir = pathlib.Path(data_path).parent / "20_newsgroup"
if not data_dir.exists():  # Keras 3 extrae en una carpeta *_extracted
    data_dir = pathlib.Path(data_path) / "20_newsgroup"
print("data_dir:", data_dir)

list_all_dir = ['alt.atheism', 'comp.graphics', 'comp.sys.mac.hardware', 'comp.windows.x',
                'misc.forsale', 'rec.autos', 'rec.sport.baseball', 'rec.sport.hockey', 'sci.crypt',
                'sci.med', 'sci.space', 'soc.religion.christian', 'talk.politics.guns',
                'talk.politics.misc', 'talk.religion.misc']

samples, labels, class_names = [], [], []
for class_index, dirname in enumerate(list_all_dir):
    class_names.append(dirname)
    dirpath = data_dir / dirname
    for fname in os.listdir(dirpath):
        with open(dirpath / fname, encoding="latin-1") as f:
            content = f.read()
        lines = content.split("\n")[10:]
        samples.append("\n".join(lines))
        labels.append(class_index)
print("Number of samples:", len(samples))

seed = 1337
rng = np.random.RandomState(seed); rng.shuffle(samples)
rng = np.random.RandomState(seed); rng.shuffle(labels)


def particion(validation_split):
    n_val = int(validation_split * len(samples))
    return samples[:-n_val], samples[-n_val:], labels[:-n_val], labels[-n_val:]


train_samples, val_samples, train_labels, val_labels = particion(0.2)

# ---------------------------------------------------------------- PREGUNTA 1
print("\n========== PREGUNTA 1 ==========")
nlp = spacy.load("en_core_web_sm")
cat_dir = data_dir / "comp.graphics"
fnames = sorted(os.listdir(cat_dir))
random.seed(1337)
muestra = random.sample(fnames, 15)
completo, sin_cabecera = [], []
for fname in muestra:
    with open(cat_dir / fname, encoding="latin-1") as f:
        texto = f.read()
    cuerpo = "\n".join(texto.split("\n")[10:])
    n1 = len([t for t in nlp.tokenizer(texto) if not t.is_space])
    n2 = len([t for t in nlp.tokenizer(cuerpo) if not t.is_space])
    completo.append(n1); sin_cabecera.append(n2)
    print(f"{fname}: {n1} tokens (completo) | {n2} tokens (sin cabecera)")
print("Promedio (completo):     %.1f" % np.mean(completo))
print("Promedio (sin cabecera): %.1f" % np.mean(sin_cabecera))
print("Desv. típica: %.1f / %.1f" % (np.std(completo), np.std(sin_cabecera)))
print("Mín/máx completo:", min(completo), max(completo),
      "| sin cabecera:", min(sin_cabecera), max(sin_cabecera))

# ---------------------------------------------------------------- PREGUNTA 2
print("\n========== PREGUNTA 2 ==========")
for categoria in ["comp.graphics"] + [c for c in list_all_dir if c != "comp.graphics"]:
    pos = []
    for fname in os.listdir(data_dir / categoria):
        with open(data_dir / categoria / fname, encoding="latin-1") as f:
            lineas = f.read().split("\n")
        if "" in lineas:
            pos.append(lineas.index(""))
    pos = np.array(pos)
    if categoria == "comp.graphics":
        print("comp.graphics -> fin de cabecera: media %.1f | mín %d | máx %d | >10: %.1f %% | <10: %.1f %%"
              % (pos.mean(), pos.min(), pos.max(), (pos > 10).mean() * 100, (pos < 10).mean() * 100))
        todas = list(pos)
    else:
        todas += list(pos)
todas = np.array(todas)
print("15 categorías -> fin de cabecera: media %.1f | mediana %.0f | mín %d | máx %d | >10: %.1f %% | <10: %.1f %%"
      % (todas.mean(), np.median(todas), todas.min(), todas.max(),
         (todas > 10).mean() * 100, (todas < 10).mean() * 100))
fuga = sum(1 for s in samples
           if any(k in s.split("\n\n")[0] for k in ("Newsgroups:", "Followup-To:")))
print("Muestras que aún contienen 'Newsgroups:' o 'Followup-To:' tras quitar 10 líneas:",
      fuga, "de", len(samples), "(%.1f %%)" % (100 * fuga / len(samples)))

# ---------------------------------------------------------------- PREGUNTA 4
print("\n========== PREGUNTA 4 ==========")
print("train_samples[0]:\n", train_samples[0][:600])
print("train_labels[0]:", train_labels[0], "->", class_names[train_labels[0]])
print("\nval_samples[0]:\n", val_samples[0][:600])
print("val_labels[0]:", val_labels[0], "->", class_names[val_labels[0]])

# ---------------------------------------------------------------- PREGUNTA 5
print("\n========== PREGUNTA 5 ==========")
longitudes = np.array([len(s.split()) for s in train_samples])
print("Mediana: %.0f | Media: %.0f" % (np.median(longitudes), longitudes.mean()))
print("P75: %.0f | P90: %.0f" % (np.percentile(longitudes, 75), np.percentile(longitudes, 90)))
print("%% textos truncados con 200: %.1f %%" % ((longitudes > 200).mean() * 100))

# ---------------------------------------------------------------- PREGUNTA 3
print("\n========== PREGUNTA 3 (red clásica) ==========")
for vs in (0.1, 0.3):
    keras.utils.set_random_seed(seed)
    tr_s, va_s, tr_l, va_l = particion(vs)
    vectorizer = TextVectorization(max_tokens=20000, output_sequence_length=200)
    vectorizer.adapt(tf.data.Dataset.from_tensor_slices(tr_s).batch(128))
    x_tr = vectorizer(np.array([[s] for s in tr_s])).numpy()
    x_va = vectorizer(np.array([[s] for s in va_s])).numpy()
    y_tr, y_va = np.array(tr_l), np.array(va_l)
    m = keras.models.Sequential([
        keras.layers.Embedding(20000, 10), keras.layers.Flatten(),
        keras.layers.Dense(512, activation="relu"), keras.layers.Dropout(0.3),
        keras.layers.Dense(20, activation="softmax")])
    m.compile(loss="sparse_categorical_crossentropy", optimizer="rmsprop", metrics=["acc"])
    h = m.fit(x_tr, y_tr, batch_size=128, epochs=20, validation_data=(x_va, y_va), verbose=0)
    va = h.history["val_acc"]
    print(f"validation_split={vs}: train={len(tr_s)} val={len(va_s)} | "
          f"acc final={h.history['acc'][-1]:.4f} | val_acc final={va[-1]:.4f} | "
          f"mejor val_acc={max(va):.4f} (época {int(np.argmax(va)) + 1}) | "
          f"val_loss mín={min(h.history['val_loss']):.4f}")
print("\nFIN")
