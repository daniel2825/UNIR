import os
os.environ["KERAS_BACKEND"] = "tensorflow"
import pathlib
import numpy as np
from tensorflow import keras

# --- Descarga/lectura del dataset (mismo bloque que el notebook) ---
data_path = keras.utils.get_file(
    "news20.tar.gz",
    "http://www.cs.cmu.edu/afs/cs.cmu.edu/project/theo-20/www/data/news20.tar.gz",
    untar=True,
)
data_dir = pathlib.Path(data_path).parent / "news20_extracted" / "20_newsgroup"

# Las 15 categorías que usa el notebook
list_all_dir = ['alt.atheism', 'comp.graphics', 'comp.sys.mac.hardware', 'comp.windows.x',
                'misc.forsale', 'rec.autos', 'rec.sport.baseball', 'rec.sport.hockey',
                'sci.crypt', 'sci.med', 'sci.space', 'soc.religion.christian',
                'talk.politics.guns', 'talk.politics.misc', 'talk.religion.misc']

# Campos del header que contienen el nombre del foro (la etiqueta)
CAMPOS_ETIQUETA = ("Newsgroups:", "Followup-To:", "Xref:")

long_header = []        # líneas de header de cada fichero
con_fuga = 0            # ficheros donde, tras quitar 10 líneas, queda un campo con la etiqueta
lineas_perdidas = []    # líneas del mensaje real borradas cuando el header es corto

print("========== PREGUNTA 2 ==========")
for dirname in list_all_dir:
    for fname in os.listdir(data_dir / dirname):
        with open(data_dir / dirname / fname, encoding="latin-1") as f:
            lineas = f.read().split("\n")
        if "" not in lineas:
            continue
        h = lineas.index("")                 # la primera línea en blanco marca el fin del header
        long_header.append(h)
        if h > 10:                           # header largo: ¿qué se cuela?
            restos = lineas[10:h]
            if any(l.startswith(CAMPOS_ETIQUETA) for l in restos):
                con_fuga += 1
        elif h < 10:                         # header corto: ¿cuántas líneas del mensaje se borran?
            lineas_perdidas.append(10 - h - 1)   # -1 por la propia línea en blanco

long_header = np.array(long_header)
n = len(long_header)
print("Ficheros analizados:", n)
print("Longitud del header -> media: %.1f | mediana: %.0f | mín: %d | máx: %d"
      % (long_header.mean(), np.median(long_header), long_header.min(), long_header.max()))
print("Header de exactamente 10 líneas: %.1f %%" % ((long_header == 10).mean() * 100))
print("Header de MÁS de 10 líneas (se cuela cabecera): %.1f %%" % ((long_header > 10).mean() * 100))
print("Header de MENOS de 10 líneas (se borra mensaje): %.1f %%" % ((long_header < 10).mean() * 100))
print("Ficheros que conservan un campo con la etiqueta tras quitar 10 líneas: %d (%.1f %%)"
      % (con_fuga, con_fuga / n * 100))
if lineas_perdidas:
    print("Líneas de mensaje borradas en headers cortos -> media: %.1f | máx: %d"
          % (np.mean(lineas_perdidas), max(lineas_perdidas)))

# Distribución: cuántos ficheros tienen cada longitud de header
print("\nDistribución de longitudes del header:")
valores, cuentas = np.unique(long_header, return_counts=True)
for v, c in zip(valores, cuentas):
    print(f"  {v:3d} líneas: {c:5d} ficheros")