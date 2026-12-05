; Este problema no permite ejecutar algunos de los planners 
; BFWS y Lama first terminan en el tiempo fijado
; Delfi no termina
; OPTIC termina (puede depender de la carga del backend)
(define (problem PROBLEMA-TRENES-8C-1T)
 (:domain trenes_completo_tipos)
 (:objects tren1 tren2 - movil
           puerto1 - puerto
           ciudad1 - ciudad 
           fabrica1 fabrica2 - fabrica 
           almacen1 - almacen ; lugares
           c1 c2 c3 c4 c5 c6 c7 c8 - contenedor ; contenedores
           nada - espacio_vacio ; Tipo de carga especial para indicar que el espacio esta vacio
           ; Espacios para los objetos tipo carga
           v1_1 v1_2 - id_espacio ; lugares del tren 1
           v2_1 v2_2 v2_3 v2_4 - id_espacio ; lugares del tren 2
           f1_1 f1_2 f1_3 - id_espacio ; lugares de la fabrica 1
           f2_1 f2_2  - id_espacio ; lugares de la fabrica 2
           c1_1 c1_2 c1_3 c1_4 - id_espacio ; lugares de la ciudad 1
           a1_1 a1_2 - id_espacio ; lugares del almacen
           p1_1 - id_espacio ; lugares del puerto
 )
 (:init 
;    (en puerto1 tren1)
    (en fabrica2 tren2)
    (puede_procesar fabrica1)
    (puede_procesar fabrica2)
    (puede_enviar almacen1)
    ; Vias
    (conectado puerto1 ciudad1)   (conectado ciudad1 puerto1)
    (conectado ciudad1 fabrica2)   (conectado fabrica2 ciudad1)
    (conectado ciudad1 fabrica1)  (conectado fabrica1 ciudad1)
    (conectado almacen1 puerto1)    (conectado puerto1 almacen1) 
    (conectado almacen1 ciudad1)    (conectado ciudad1 almacen1) 
    (conectado almacen1 fabrica2)    (conectado fabrica2 almacen1) 
    ; Estados de los contenedores
    (sin-procesar c1) (sin-procesar c2) (sin-procesar c3) (sin-procesar c4)
    (sin-procesar c5) (sin-procesar c6) (sin-procesar c7) (sin-procesar c8)
    ; Espacios en el tren 1
    (espacio tren1 v1_1 nada) (espacio tren1 v1_2 nada) 
    ; Espacios en el tren 2
    (espacio tren2 v2_1 nada) (espacio tren2 v2_2 nada) 
    (espacio tren2 v2_3 nada) (espacio tren2 v2_4 nada) 
    ; Espacios de las fabricas
    (espacio fabrica1 f1_1 nada) (espacio fabrica1 f1_2 nada) (espacio fabrica1 f1_3 nada)
    (espacio fabrica2 f2_1 nada) (espacio fabrica2 f2_2 nada) 
    ; Espacios del almacen
    (espacio almacen1 a1_1 nada) (espacio almacen1 a1_2 nada)
    ; Espacios de la ciudad
    (espacio ciudad1 c1_1 nada) (espacio ciudad1 c1_2 nada) 
    (espacio ciudad1 c1_3 nada) (espacio ciudad1 c1_4 nada) 
    ; Ubicacion de los contenedores en los espacios del puerto
    (espacio puerto1 p1_1 c1) (espacio puerto1 p1_1 c2) (espacio puerto1 p1_1 c3) (espacio puerto1 p1_1 c4)
    (espacio puerto1 p1_1 c5) (espacio puerto1 p1_1 c6) (espacio puerto1 p1_1 c7) (espacio puerto1 p1_1 c8)
    ; Esto es necesario para saber cual es el nombre de la constante vacia
    ; De este modo evitamos el uso de constantes que no se trata bien en algun planner
    (constante_vacio nada)
 )
 (:goal 
    (and  ; Ejemplo de objetivo, enviar todos
      (enviado c1) (enviado c2) (enviado c3) (enviado c4)
      (enviado c5) (enviado c6) (enviado c7) (enviado c8)
    )
 )
)