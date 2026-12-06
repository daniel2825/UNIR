(define (domain Rover-battery-p4)
(:requirements :typing :strips)
(:types rover waypoint store camera mode lander objective
       blevel battery
)

(:predicates (at ?x - rover ?y - waypoint)
             (at_lander ?x - lander ?y - waypoint)
             (can_traverse ?r - rover ?x - waypoint ?y - waypoint)
             (equipped_for_soil_analysis ?r - rover)
             (equipped_for_rock_analysis ?r - rover)
             (equipped_for_imaging ?r - rover)
             (empty ?s - store)
             (have_rock_analysis ?r - rover ?w - waypoint)
             (have_soil_analysis ?r - rover ?w - waypoint)
             (full ?s - store)
             (calibrated ?c - camera ?r - rover)
             (supports ?c - camera ?m - mode)
             (available ?r - rover)
             (visible ?w - waypoint ?p - waypoint)
             (have_image ?r - rover ?o - objective ?m - mode)
             (communicated_soil_data ?w - waypoint)
             (communicated_rock_data ?w - waypoint)
             (communicated_image_data ?o - objective ?m - mode)
             (at_soil_sample ?w - waypoint)
             (at_rock_sample ?w - waypoint)
             (visible_from ?o - objective ?w - waypoint)
             (store_of ?s - store ?r - rover)
             (calibration_target ?i - camera ?o - objective)
             (on_board ?i - camera ?r - rover)
             (channel_free ?l - lander)
             (battery_installed ?r - rover ?b - battery ?bmax ?bcur - blevel)
             (lower ?l1 ?l2 - blevel)
             ; el waypoint es apto para instalar y usar un lander
             (lander_site ?w - waypoint)
             ; ?r1 y ?r2 son rovers distintos
             (different ?r1 ?r2 - rover)
)

; movimiento normal con consumo de un nivel de bateria
(:action navigate-bat
:parameters (?r - rover ?y - waypoint ?z - waypoint
              ?b - battery ?bmax ?bcur ?bnext - blevel
)
:precondition (and (can_traverse ?r ?y ?z) (available ?r) (at ?r ?y)
                (visible ?y ?z)
                (battery_installed ?r ?b ?bmax ?bcur)
                (lower ?bnext ?bcur)
            )
:effect (and (not (at ?r ?y)) (at ?r ?z)
             (not (battery_installed ?r ?b ?bmax ?bcur))
             (battery_installed ?r ?b ?bmax ?bnext)
        )
)

; nueva accion de remolque del lander por dos rovers distintos.
(:action tow_lander
:parameters (?r1 ?r2 - rover ?l - lander ?y ?z - waypoint
              ?b1 ?b2 - battery
              ?bmax1 ?bcur1 ?bnext1 ?bmax2 ?bcur2 ?bnext2 - blevel
)
:precondition (and (different ?r1 ?r2)
                (at ?r1 ?y) (at ?r2 ?y) (at_lander ?l ?y)
                (available ?r1) (available ?r2)
                (can_traverse ?r1 ?y ?z) (can_traverse ?r2 ?y ?z)
                (visible ?y ?z)
                (battery_installed ?r1 ?b1 ?bmax1 ?bcur1)
                (lower ?bnext1 ?bcur1)
                (battery_installed ?r2 ?b2 ?bmax2 ?bcur2)
                (lower ?bnext2 ?bcur2)
            )
:effect (and (not (at ?r1 ?y)) (at ?r1 ?z)
             (not (at ?r2 ?y)) (at ?r2 ?z)
             (not (at_lander ?l ?y)) (at_lander ?l ?z)
             (not (battery_installed ?r1 ?b1 ?bmax1 ?bcur1))
             (battery_installed ?r1 ?b1 ?bmax1 ?bnext1)
             (not (battery_installed ?r2 ?b2 ?bmax2 ?bcur2))
             (battery_installed ?r2 ?b2 ?bmax2 ?bnext2)
        )
)

; recarga solo si el lander esta en un waypoint apto (lander_site)
(:action recharge
:parameters (?r - rover ?l - lander ?w - waypoint
              ?b - battery ?bmax ?bcur - blevel
)
:precondition (and (at ?r ?w) (at_lander ?l ?w)
                (lander_site ?w)
                (battery_installed ?r ?b ?bmax ?bcur)
            )
:effect (and
             (not (battery_installed ?r ?b ?bmax ?bcur))
             (battery_installed ?r ?b ?bmax ?bmax)
        )
)

(:action sample_soil
:parameters (?r - rover ?s - store ?p - waypoint)
:precondition (and (at ?r ?p) (at_soil_sample ?p) (equipped_for_soil_analysis ?r) (store_of ?s ?r) (empty ?s)
        )
:effect (and (not (empty ?s)) (full ?s) (have_soil_analysis ?r ?p) (not (at_soil_sample ?p))
        )
)

(:action sample_rock
:parameters (?r - rover ?s - store ?p - waypoint)
:precondition (and (at ?r ?p) (at_rock_sample ?p) (equipped_for_rock_analysis ?r) (store_of ?s ?r) (empty ?s)
        )
:effect (and (not (empty ?s)) (full ?s) (have_rock_analysis ?r ?p) (not (at_rock_sample ?p))
        )
)

(:action drop
:parameters (?r - rover ?s - store)
:precondition (and (store_of ?s ?r) (full ?s)
        )
:effect (and (not (full ?s)) (empty ?s)
        )
)

(:action calibrate
 :parameters (?r - rover ?i - camera ?t - objective ?w - waypoint)
 :precondition (and (equipped_for_imaging ?r) (calibration_target ?i ?t) (at ?r ?w) (visible_from ?t ?w) (on_board ?i ?r)
        )
 :effect (calibrated ?i ?r)
)

(:action take_image
 :parameters (?r - rover ?p - waypoint ?o - objective ?i - camera ?m - mode)
 :precondition (and (calibrated ?i ?r)
                    (on_board ?i ?r)
                    (equipped_for_imaging ?r)
                    (supports ?i ?m)
                    (visible_from ?o ?p)
                    (at ?r ?p)
               )
 :effect (and (have_image ?r ?o ?m) (not (calibrated ?i ?r))
        )
)

; la comunicacion exige que el lander este en un lander_site
(:action communicate_soil_data
 :parameters (?r - rover ?l - lander ?p - waypoint ?x - waypoint ?y - waypoint)
 :precondition (and (at ?r ?x) (at_lander ?l ?y) (lander_site ?y) (have_soil_analysis ?r ?p)
                   (visible ?x ?y) (available ?r) (channel_free ?l)
            )
 :effect (and (not (available ?r)) (not (channel_free ?l)) (channel_free ?l)
        (communicated_soil_data ?p) (available ?r)
    )
)

; la comunicacion exige que el lander este en un lander_site
(:action communicate_rock_data
 :parameters (?r - rover ?l - lander ?p - waypoint ?x - waypoint ?y - waypoint)
 :precondition (and (at ?r ?x) (at_lander ?l ?y) (lander_site ?y) (have_rock_analysis ?r ?p)
                   (visible ?x ?y) (available ?r) (channel_free ?l)
            )
 :effect (and (not (available ?r)) (not (channel_free ?l)) (channel_free ?l) (communicated_rock_data ?p) (available ?r)
          )
)

; la comunicacion exige que el lander este en un lander_site
(:action communicate_image_data
 :parameters (?r - rover ?l - lander ?o - objective ?m - mode ?x - waypoint ?y - waypoint)
 :precondition (and (at ?r ?x) (at_lander ?l ?y) (lander_site ?y) (have_image ?r ?o ?m) (visible ?x ?y) (available ?r) (channel_free ?l)
            )
 :effect (and (not (available ?r)) (not (channel_free ?l)) (channel_free ?l) (communicated_image_data ?o ?m) (available ?r)
          )
)

)
