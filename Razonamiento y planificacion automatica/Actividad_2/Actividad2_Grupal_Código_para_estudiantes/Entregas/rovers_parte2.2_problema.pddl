(define (problem roverprob25262-p22) (:domain Rover-battery)
(:objects
	general - Lander
	colour high_res low_res - Mode
	rover0 - Rover
	; segundo rover
	rover1 - Rover
	rover0store - Store
	waypoint0 waypoint1 waypoint2 waypoint3 - Waypoint
	camera0 - Camera
	; camara del rover1
	camera1 - Camera
	objective0 objective1 - Objective
    b0 b1 b2 b3 b4 b5 - Blevel
    bat0 - Battery
    ; bateria del rover1
    bat1 - Battery
	)
(:init
	(visible waypoint1 waypoint0)
	(visible waypoint0 waypoint1)
	(visible waypoint2 waypoint0)
	(visible waypoint0 waypoint2)
	(visible waypoint2 waypoint1)
	(visible waypoint1 waypoint2)
	(visible waypoint3 waypoint0)
	(visible waypoint0 waypoint3)
	(visible waypoint3 waypoint1)
	(visible waypoint1 waypoint3)
	(visible waypoint3 waypoint2)
	(visible waypoint2 waypoint3)
	(at_soil_sample waypoint0)
	(at_rock_sample waypoint1)
	(at_soil_sample waypoint2)
	(at_rock_sample waypoint2)
	(at_soil_sample waypoint3)
	(at_rock_sample waypoint3)
	(at_lander general waypoint2)
	(channel_free general)
	(at rover0 waypoint1)
	(available rover0)
	(store_of rover0store rover0)
	(empty rover0store)
	(equipped_for_soil_analysis rover0)
	(equipped_for_rock_analysis rover0)
	(equipped_for_imaging rover0)
	(can_traverse rover0 waypoint3 waypoint0)
	(can_traverse rover0 waypoint0 waypoint3)
	(can_traverse rover0 waypoint3 waypoint1)
	(can_traverse rover0 waypoint1 waypoint3)
	(can_traverse rover0 waypoint1 waypoint2)
	(can_traverse rover0 waypoint2 waypoint1)
	(on_board camera0 rover0)
	(calibration_target camera0 objective1)
	(supports camera0 colour)
	(supports camera0 high_res)
	; Bateria cargada en rover 0
	(battery_installed rover0 bat0 b4 b2)
	; Niveles de bateria
	(lower b0 b1) (lower b1 b2) (lower b2 b3) (lower b3 b4) (lower b4 b5)
	; definicion del rover1
	; Empieza en waypoint0,
	(at rover1 waypoint0)
	(available rover1)   ; rover1 estara listo para actuar , en acciones como navigate-bat, communicate_soil_data, communicate_rock_data, communicate_image_data
	(equipped_for_imaging rover1)   ; rover1 puede tomar fotos porque tiene equipo de imagen y sus acciones calibrate, take_image
	; Red de movimiento propia del rover1 sin interrupcion con rover0
	(can_traverse rover1 waypoint0 waypoint1)
	(can_traverse rover1 waypoint1 waypoint0)
	(can_traverse rover1 waypoint0 waypoint2)
	(can_traverse rover1 waypoint2 waypoint0)
	(can_traverse rover1 waypoint0 waypoint3)
	(can_traverse rover1 waypoint3 waypoint0)
	; Camara del rover1: soporta los tres modos (necesaria para low_res,
	; que la camera0 no soporta). Se calibra con objective0
	(on_board camera1 rover1)   ; la camera1 esta anadida a rover1
	(calibration_target camera1 objective0)   ; calibracion de camera1 apuntando a objective0 visible en (waypoint0, waypoint1, waypoint2, waypoint3)
	(supports camera1 colour)   ; camera1 puede hacer fotos en color
	(supports camera1 high_res)   ; camera1 puede hacer fotos en alta resolucion
	(supports camera1 low_res)   ; camera1 puede hacer fotos en baja resolucion
	; Bateria propia del rover1, maximo b4 y cargada inicialmente con nivel b2
	(battery_installed rover1 bat1 b4 b2)
	; Visibilidad de objetivos
	(visible_from objective0 waypoint0)
	(visible_from objective0 waypoint1)
	(visible_from objective0 waypoint2)
	(visible_from objective0 waypoint3)
	(visible_from objective1 waypoint0)
	(visible_from objective1 waypoint1)
	(visible_from objective1 waypoint2)
)

(:goal (and
   ; todas las muestras de suelo del problema
   (communicated_soil_data waypoint0)   ; muestra de suelo en waypoint0
   (communicated_soil_data waypoint2)
   (communicated_soil_data waypoint3)   ; muestra de suelo en waypoint3
   ; todas las muestras de roca del problema
   (communicated_rock_data waypoint1)   ; muestra de roca en waypoint1
   (communicated_rock_data waypoint2)   ; muestra de roca en waypoint2
   (communicated_rock_data waypoint3)
   ; imagenes de todos los objetivos en los tres modos
   (communicated_image_data objective0 colour)   ; objetivo0 a color
   (communicated_image_data objective0 high_res)   ; objetivo0 a alta resolucion
   (communicated_image_data objective0 low_res)   ; objetivo0 a baja resolucion
   (communicated_image_data objective1 colour)   ; objetivo1 a color
   (communicated_image_data objective1 high_res)   ; objetivo1 a alta resolucion
   (communicated_image_data objective1 low_res)   ; objetivo1 a baja resolucion
   )
)
)
