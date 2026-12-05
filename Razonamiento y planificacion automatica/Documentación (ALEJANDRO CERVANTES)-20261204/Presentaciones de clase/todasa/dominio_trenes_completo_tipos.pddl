(define (domain trenes_completo_tipos)
    (:requirements :strips :typing)
    (:types 
        puerto ciudad fabrica almacen - lugar
        contenedor espacio_vacio - carga
        tren - movil
        lugar movil - almacenaje
        id_espacio  
    )
    (:predicates
        (en ?l - lugar ?m - movil)
        (constante_vacio ?c - carga)
        (conectado ?x - lugar ?y - lugar)
        (espacio ?alm - almacenaje ?id - id_espacio ?carga - carga)
        (puede_procesar ?lugar - lugar)
        (puede_enviar ?lugar - lugar)
        (sin-procesar ?c - contenedor)
        (procesado ?c - contenedor)
        (enviado ?lugar - contenedor)
    )
    (:action mover
        :parameters (?tren - movil ?origen - lugar ?destino - lugar)
        :precondition ( and 
                    (en ?origen ?tren)
                    (conectado ?origen ?destino) 
                )
        :effect ( and 
            (not (en ?origen ?tren))
            (en ?destino ?tren)
        )
    )

    (:action cargar
        :parameters (?tren - movil 
                     ?lugar - lugar 
                     ?contenedor - contenedor 
                     ?id1 ?id2 - id_espacio
                     ?vacio - espacio_vacio )
        :precondition ( and 
                    (en ?lugar ?tren) 
                    (espacio ?lugar ?id1 ?contenedor) 
                    (espacio ?tren ?id2 ?vacio) ; El tren tiene un espacio de id ?id vacio
                )
        :effect ( and 
            (not (espacio ?lugar ?id1 ?contenedor))
            (espacio ?lugar ?id1 ?vacio)
            (not (espacio ?tren ?id2 ?vacio))
            (espacio ?tren ?id2 ?contenedor)
        )
    )

    (:action descargar
        :parameters (?tren - movil 
                     ?lugar - lugar 
                     ?contenedor - contenedor 
                     ?id1 ?id2 - id_espacio
                     ?vacio - espacio_vacio )
        :precondition ( and 
                    (en ?lugar ?tren) 
                    (espacio ?tren ?id1 ?contenedor) 
                    (espacio ?lugar ?id2 ?vacio) 
                )
        :effect ( and 
            (not (espacio ?tren ?id1 ?contenedor))
            (espacio ?tren ?id1 ?vacio)
            (not (espacio ?lugar ?id2 ?vacio))
            (espacio ?lugar ?id2 ?contenedor)
        )
    )


    (:action procesar
        :parameters (?lugar - fabrica 
                    ?contenedor - contenedor 
                    ?id - id_espacio)
        :precondition ( and 
                    (puede_procesar ?lugar)
                    (espacio ?lugar ?id ?contenedor) ; El contenedor ya esta en un espacio
                    (sin-procesar ?contenedor) ; El contenedor no esta procesado
        )
        :effect ( and 
            (procesado ?contenedor)
        )
    )

    (:action enviar
        :parameters (?lugar - almacen
                     ?contenedor - contenedor 
                     ?id - id_espacio
                     ?vacio - espacio_vacio
        )
        :precondition ( and 
                    (puede_enviar ?lugar)
                    (espacio ?lugar ?id ?contenedor) ; El contenedor ya esta en un espacio
                    (procesado ?contenedor) ; El contenedor no esta procesado
                    (constante_vacio ?vacio) ; Tenemos que saber que poner en el espacio para vaciar
        )
        :effect ( and 
            (enviado ?contenedor)
            (not (espacio ?lugar ?id ?contenedor) )
            (espacio ?lugar ?id ?vacio)
        )
    )
)