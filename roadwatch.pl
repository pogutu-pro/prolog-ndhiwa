

:- consult('input.pl').

:- dynamic road/2, drainage/2, potholes/2, rainfall/2.

road(riat_road, murram).
road(town_road, tarmac).
road(farm_track, murram).

drainage(riat_road, poor).
drainage(town_road, good).
drainage(farm_track, poor).

potholes(riat_road, severe).
potholes(town_road, none).
potholes(farm_track, moderate).

rainfall(riat_road, heavy).
rainfall(town_road, light).
rainfall(farm_track, heavy).


bad_condition(Road) :-
    potholes(Road, severe).

bad_condition(Road) :-
    potholes(Road, moderate),
    drainage(Road, poor).

high_risk(Road) :-
    road(Road, murram),
    drainage(Road, poor),
    rainfall(Road, heavy).


recommendation(Road, 'Urgent pothole repair') :-
    potholes(Road, severe).

recommendation(Road, 'Improve drainage') :-
    drainage(Road, poor),
    rainfall(Road, heavy).

recommendation(Road, 'Routine monitoring') :-
    potholes(Road, none),
    drainage(Road, good).
