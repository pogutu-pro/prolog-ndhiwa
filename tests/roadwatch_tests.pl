:- begin_tests(roadwatch).

:- consult('../roadwatch.pl').

road_values(Drainage, Potholes, Erosion, Rainfall, Traffic, Heavy, Passability, Importance,
            [Drainage, Potholes, Erosion, Rainfall, Traffic, Heavy,
             Passability, Importance]).

test(scenario_a_good_road, setup(load_demo_data)) :-
    road_values(good, minor, none, low, light, rare, good, medium, Values),
    register(test_good_road, 'TEST Good Road', test_location, tarmac,
             Values, [school], []),
    condition(test_good_road, good),
    condition_score(test_good_road, Score),
    assertion(Score =< 3),
    priority(test_good_road, low),
    recommendations(test_good_road, Actions),
    memberchk(monitoring, Actions),
    \+ memberchk(urgent_inspection, Actions).

test(scenario_b_rainfall_damaged_murram, setup(load_demo_data)) :-
    road_values(poor, minor, moderate, severe, heavy, frequent, difficult, high, Values),
    register(test_rainfall_road, 'TEST Rainfall Murram Road', test_riat,
             murram, Values, [hospital, school], [rapid_deterioration]),
    condition(test_rainfall_road, critical),
    deterioration(test_rainfall_road, high),
    rain_risk(test_rainfall_road, high),
    causes(test_rainfall_road, Causes),
    memberchk(poor_drainage, Causes),
    memberchk(heavy_rainfall, Causes),
    memberchk(murram_rainfall_risk, Causes),
    recommendations(test_rainfall_road, Actions),
    memberchk(drainage_improvement, Actions),
    memberchk(surface_reinforcement, Actions),
    priority(test_rainfall_road, Priority),
    assertion(memberchk(Priority, [high, critical])).

test(scenario_c_heavy_vehicle_damage, setup(load_demo_data)) :-
    road_values(fair, severe, moderate, moderate, moderate, frequent, difficult, medium, Values),
    register(test_tractor_road, 'TEST Tractor Damage Road', test_farms,
             murram, Values, [market], [repeated_damage_after_maintenance]),
    causes(test_tractor_road, Causes),
    memberchk(heavy_vehicles, Causes),
    recommendations(test_tractor_road, Actions),
    memberchk(load_assessment, Actions),
    memberchk(pothole_repair, Actions),
    memberchk(structural_assessment, Actions),
    condition(test_tractor_road, Condition),
    assertion(memberchk(Condition, [poor, critical])).

test(scenario_d_critical_access_road, setup(load_demo_data)) :-
    road_values(poor, severe, severe, severe, heavy, frequent, impassable, high, Values),
    register(test_hospital_road, 'TEST Hospital Access Road', test_clinic,
             murram, Values, [hospital], []),
    condition(test_hospital_road, critical),
    priority(test_hospital_road, critical),
    priority_score(test_hospital_road, Score),
    assertion(Score >= 14),
    priority_point(test_hospital_road, evidence(facility, hospital, 3)),
    recommendations(test_hospital_road, Actions),
    memberchk(urgent_inspection, Actions).

test(scenario_e_incomplete_information, setup(load_demo_data)) :-
    road_values(unknown, severe, unknown, moderate, unknown, unknown, difficult, medium, Values),
    register(test_unknown_road, 'TEST Incomplete Road', test_survey,
             tarmac, Values, [clinic], []),
    condition(test_unknown_road, insufficient_information),
    \+ condition(test_unknown_road, critical),
    \+ condition(test_unknown_road, good),
    priority(test_unknown_road, insufficient_information),
    recommendations(test_unknown_road, Actions),
    memberchk(complete_survey, Actions),
    \+ memberchk(urgent_inspection, Actions).

test(condition_rules_are_mutually_exclusive, setup(load_demo_data)) :-
    findall(Class, condition(demo_riat_murram, Class), Classes),
    assertion(Classes == [critical]).

test(cause_label_is_informational, setup(load_demo_data)) :-
    cause_info(poor_drainage, Label, _),
    assertion(Label == 'Poor drainage').

test(add_and_update_road, setup(load_demo_data)) :-
    road_values(good, none, none, low, light, rare, good, low, Values),
    register(test_update_road, 'TEST Update Road', test_location, tarmac,
             Values, [], []),
    set_value(test_update_road, potholes, severe),
    value(test_update_road, potholes, severe),
    set_facility(test_update_road, school, true),
    facilities_of(test_update_road, [school]),
    set_facility(test_update_road, school, false),
    facilities_of(test_update_road, []),
    all_roads(Roads),
    memberchk(test_update_road, Roads).

test(valid_road_identifier) :-
    assertion(valid_id(valid_id_1)),
    assertion(\+ valid_id('bad-id')),
    assertion(\+ valid_id('')).

test(value_domain_rejects_unknown_as_good, setup(load_demo_data)) :-
    value(demo_unknown_survey, drainage, unknown),
    \+ value(demo_unknown_survey, drainage, good),
    condition(demo_unknown_survey, insufficient_information).

:- end_tests(roadwatch).
