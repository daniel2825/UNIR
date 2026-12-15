import os
os.environ["KERAS_BACKEND"] = "tensorflow"   
import pathlib
import random
import numpy as np                          
import spacy
from tensorflow import keras

nlp = spacy.load("en_core_web_sm")           # modelo de spaCy para inglés

# --- Descarga/lectura del dataset (mismo bloque que el notebook) ---
data_path = keras.utils.get_file(
    "news20.tar.gz",
    "http://www.cs.cmu.edu/afs/cs.cmu.edu/project/theo-20/www/data/news20.tar.gz",
    untar=True,
)
print(data_path)

# Estructura de directorios del dataset
data_dir = pathlib.Path(data_path).parent / "news20_extracted" / "20_newsgroup"
dirnames = os.listdir(data_dir)
print("Number of directories:", len(dirnames))
print("Directory names:", dirnames)
print("data dir", data_dir)

# --- Pregunta 1: tokens promedio en 15 ficheros de comp.graphics ---
cat_dir = data_dir / "comp.graphics"          # ruta a la carpeta de la categoría
fnames_p1 = sorted(os.listdir(cat_dir))       # lista de los 1.000 ficheros, ordenada
random.seed(1337)                             # fija el azar
muestra = random.sample(fnames_p1, 15)        # elige 15 nombres al azar, sin repetir

completo, sin_cabecera = [], []               # listas donde se guardarán los conteos
print("\n========== PREGUNTA 1 ==========")
for fname in muestra:                         # se repite 15 veces, una por fichero
    with open(cat_dir / fname, encoding="latin-1") as f:
        texto = f.read()                      # texto completo del fichero
    cuerpo = "\n".join(texto.split("\n")[10:])    # mismo texto sin las 10 primeras líneas
    n1 = len([t for t in nlp.tokenizer(texto) if not t.is_space])    # tokens del fichero completo
    n2 = len([t for t in nlp.tokenizer(cuerpo) if not t.is_space])   # tokens sin cabecera
    completo.append(n1)                       # se guardan los conteos
    sin_cabecera.append(n2)
    print(f"{fname}: {n1} tokens (completo) | {n2} tokens (sin cabecera)")

print("\nTotal de tokens (completo / sin cabecera):", sum(completo), "/", sum(sin_cabecera))
print("Promedio (completo):     %.1f" % np.mean(completo))
print("Promedio (sin cabecera): %.1f" % np.mean(sin_cabecera))
print("Mediana: %.0f / %.0f" % (np.median(completo), np.median(sin_cabecera)))
print("Desv. típica: %.1f / %.1f" % (np.std(completo), np.std(sin_cabecera)))
print("Mín/máx completo:", min(completo), max(completo),
      "| sin cabecera:", min(sin_cabecera), max(sin_cabecera))