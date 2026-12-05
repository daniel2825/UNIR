(define (problem transport-pack2-city-3)
 (:domain transport-simple)
 (:objects
  city-loc-1 - location
  city-loc-2 - location
  city-loc-3 - location
  truck-1 - vehicle
  truck-2 - vehicle
  truck-3 - vehicle
  package-1 - package
  package-2 - package
  capacity-0 - capacity-number
  capacity-1 - capacity-number
  capacity-2 - capacity-number
  capacity-3 - capacity-number
  capacity-4 - capacity-number
 )
 (:init
  (capacity-predecessor capacity-0 capacity-1)
  (capacity-predecessor capacity-1 capacity-2)
  (capacity-predecessor capacity-2 capacity-3)
  (capacity-predecessor capacity-3 capacity-4)
  (road city-loc-3 city-loc-1)
  (road city-loc-1 city-loc-3)
  (road city-loc-3 city-loc-2)
  (road city-loc-2 city-loc-3)
  (at package-1 city-loc-3)
  (at package-2 city-loc-3)
  (at truck-1 city-loc-3)
  (capacity truck-1 capacity-4)
  (at truck-2 city-loc-3)
  (capacity truck-2 capacity-3)  
  (at truck-3 city-loc-3)
  (capacity truck-3 capacity-3)
;  (funcional truck-3)  
 )
 (:goal (and
  (at package-1 city-loc-2)
  (at package-2 city-loc-2)
  ; se puede cargar el paquete 1 en el camion 1 en un solo paso?
  ; 1. mirar como expresamos que un paquete esta cargado
  ; (in package1 truck1)
  ; 2. mirar si hay una accion que genere ese predicado
  ; pick-up seria la unica posibilidad (operador, general)
  ; como accion tendria que ser pick-up truck1 city-loc-3 package1 capacity-3 capacity-2
  ; 3. mirar si se cumplen las precondiciones de esa accion
  ; (in package-1 truck-3)
 ))
)