% RoadWatch Ndhiwa
%
% This program shows basic knowledge representation and reasoning in Prolog.
% Facts: road type, drainage, potholes and rainfall for each road.
% Rules: work out bad condition, high risk and maintenance recommendations.
%
% Try these queries:
%   bad_condition(Road).
%   high_risk(Road).
%   recommendation(riat_road, Action).
%   check_road.

:- consult('input.pl').

:- dynamic road/2, drainage/2, potholes/2, rainfall/2.

% Facts: road characteristics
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

% Rules: logical relationships between road conditions

% A road is in bad condition if it has severe potholes.
bad_condition(Road) :-
    potholes(Road, severe).

% A road is in bad condition if potholes are moderate and drainage is poor.
bad_condition(Road) :-
    potholes(Road, moderate),
    drainage(Road, poor).

% A road is at high risk if it is murram, drainage is poor and rainfall is heavy.
high_risk(Road) :-
    road(Road, murram),
    drainage(Road, poor),
    rainfall(Road, heavy).

% Rules: simple maintenance recommendations

% Recommend urgent repair when potholes are severe.
recommendation(Road, 'Urgent pothole repair') :-
    potholes(Road, severe).

% Recommend drainage work when drainage is poor and rainfall is heavy.
recommendation(Road, 'Improve drainage') :-
    drainage(Road, poor),
    rainfall(Road, heavy).

% Recommend routine monitoring when potholes are none and drainage is good.
recommendation(Road, 'Routine monitoring') :-
    potholes(Road, none),
    drainage(Road, good).
