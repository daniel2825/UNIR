;; Transport sequential
;; 
;;

(define (domain transport-simple)
  (:requirements :typing :negative-preconditions)
  (:types
        location target locatable - object
        vehicle package - locatable
        capacity-number - object
  )

  (:predicates 
     (road ?l1 ?l2 - location) ; Esto quiere decir que hay una carretera entre los dos objetos
     (at ?x - locatable ?v - location) ; el locatable esta en una ubicacion
     (in ?x - package ?v - vehicle)
     (capacity ?v - vehicle ?s1 - capacity-number)
     (capacity-predecessor ?s1 ?s2 - capacity-number)
     (funcional ?v - vehicle)
  )

  (:action drive
    :parameters (?v - vehicle ?l1 ?l2 - location)
    :precondition (and
        (at ?v ?l1)
        (road ?l1 ?l2)
        (funcional ?v)
      )
    :effect (and
        (not (at ?v ?l1))
        (at ?v ?l2)
      )
  )

  (:action reparar
    :parameters (?v - vehicle ?l1 - location)
    :precondition (and
        (at ?v ?l1)
        (not (funcional ?v))
      )
    :effect (and
        (funcional ?v)
      )
  )

 (:action pick-up
    :parameters (?v - vehicle ?l - location ?p - package ?s1 ?s2 - capacity-number)
    :precondition (and
        (at ?v ?l)
        (at ?p ?l) ; el paquete esta en la misma ubicacion que el camion
        (capacity-predecessor ?s1 ?s2) ; el camion tiene capacidad para cargar el paquete
        (capacity ?v ?s2)
      )
    :effect (and
        (not (at ?p ?l))
        (in ?p ?v) ; como quiero generar (in package1 truck1)
        (capacity ?v ?s1)
        (not (capacity ?v ?s2))
      )
  )

 
  (:action drop
    :parameters (?v - vehicle ?l - location ?p - package ?s1 ?s2 - capacity-number)
    :precondition (and
        (at ?v ?l)
        (in ?p ?v)
        (capacity-predecessor ?s1 ?s2)
        (capacity ?v ?s1)
      )
    :effect (and
        (not (in ?p ?v))
        (at ?p ?l)
        (capacity ?v ?s2)
        (not (capacity ?v ?s1))
      )
  )

)