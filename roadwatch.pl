% RoadWatch Ndhiwa
% Demo records only. Replace them with field data before real use.

:- use_module(library(readutil), [read_line_to_string/2, read_file_to_terms/3]).

:- dynamic road/2.
:- dynamic facilities/2.
:- dynamic history/2.

% road data fields:
% name, location, surface, drainage, potholes, erosion,
% rainfall, traffic, heavy vehicles, passability, importance

field_index(name, 1).
field_index(location, 2).
field_index(surface, 3).
field_index(drainage, 4).
field_index(potholes, 5).
field_index(erosion, 6).
field_index(rainfall, 7).
field_index(traffic, 8).
field_index(heavy, 9).
field_index(passability, 10).
field_index(importance, 11).

core_attributes([surface, drainage, potholes, erosion, rainfall,
                 traffic, heavy, passability, importance]).

domain(surface, [murram, tarmac, earth]).
domain(drainage, [good, fair, poor, unknown]).
domain(potholes, [none, minor, moderate, severe]).
domain(erosion, [none, low, moderate, severe]).
domain(rainfall, [low, moderate, severe, unknown]).
domain(traffic, [light, moderate, heavy, unknown]).
domain(heavy, [rare, occasional, frequent, unknown]).
domain(passability, [good, difficult, impassable, unknown]).
domain(importance, [low, medium, high, unknown]).
domain(facility, [hospital, school, market, clinic]).
domain(history, [rapid_deterioration, repeated_damage_after_maintenance]).

demo_road(demo_good_tarmac,
    ['DEMO Ndhiwa Town Tarmac Link', demo_town, tarmac, good, minor, none,
     low, light, rare, good, medium]).
demo_road(demo_riat_murram,
    ['DEMO Ndhiwa-Riat Murram Link', demo_riat, murram, poor, severe, moderate,
     severe, heavy, frequent, difficult, high]).
demo_road(demo_hospital_access,
    ['DEMO Hospital Access Track', demo_hospital, murram, poor, severe, severe,
     severe, heavy, frequent, impassable, high]).
demo_road(demo_tractor_route,
    ['DEMO Tractor Produce Route', demo_farms, murram, fair, severe, moderate,
     moderate, moderate, frequent, difficult, medium]).
demo_road(demo_eroded_culvert,
    ['DEMO Eroded Culvert Approach', demo_culvert, murram, poor, minor, severe,
     severe, light, rare, difficult, medium]).
demo_road(demo_market_link,
    ['DEMO Market Centre Link', demo_market, murram, fair, moderate, moderate,
     moderate, heavy, occasional, good, high]).
demo_road(demo_village_track,
    ['DEMO Village Farm Track', demo_village, earth, poor, moderate, low,
     moderate, light, rare, good, low]).
demo_road(demo_school_spur,
    ['DEMO School Spur Road', demo_school, murram, good, minor, none,
     low, light, rare, good, medium]).
demo_road(demo_repeated_repair,
    ['DEMO Repeated Repair Segment', demo_repair, murram, fair, severe, moderate,
     moderate, heavy, frequent, difficult, high]).
demo_road(demo_unknown_survey,
    ['DEMO Incomplete Survey Segment', demo_survey, tarmac, unknown, severe, unknown,
     moderate, unknown, unknown, difficult, medium]).

demo_facilities(demo_good_tarmac, [school, market]).
demo_facilities(demo_riat_murram, [hospital, school, market]).
demo_facilities(demo_hospital_access, [hospital, clinic]).
demo_facilities(demo_tractor_route, [market]).
demo_facilities(demo_eroded_culvert, [school]).
demo_facilities(demo_market_link, [market, clinic]).
demo_facilities(demo_school_spur, [school]).
demo_facilities(demo_repeated_repair, [school]).
demo_facilities(demo_unknown_survey, [clinic]).

demo_history(demo_riat_murram, [rapid_deterioration]).
demo_history(demo_hospital_access, [rapid_deterioration]).
demo_history(demo_tractor_route, [repeated_damage_after_maintenance]).
demo_history(demo_repeated_repair, [repeated_damage_after_maintenance]).

load_demo_data :-
    retractall(road(_, _)),
    retractall(facilities(_, _)),
    retractall(history(_, _)),
    forall(demo_road(Id, Data), assertz(road(Id, Data))),
    forall(demo_facilities(Id, Fs), assertz(facilities(Id, Fs))),
    forall(demo_history(Id, Hs), assertz(history(Id, Hs))).

clear_road(Id) :-
    retractall(road(Id, _)),
    retractall(facilities(Id, _)),
    retractall(history(Id, _)).

all_roads(Roads) :-
    findall(Id, road(Id, _), Raw),
    sort(Raw, Roads),
    !.

known(Id, Attribute, Value) :-
    road(Id, Data),
    field_index(Attribute, Index),
    nth1(Index, Data, Value).

value(Id, Attribute, Value) :-
    ( known(Id, Attribute, Stored) -> Value = Stored ; Value = not_recorded ),
    !.

name(Id, Name) :-
    value(Id, name, Name),
    !.

facilities_of(Id, Facilities) :-
    ( facilities(Id, Stored) -> Facilities = Stored ; Facilities = [] ),
    !.

history_of(Id, Histories) :-
    ( history(Id, Stored) -> Histories = Stored ; Histories = [] ),
    !.

history_has(Id, Item) :-
    history_of(Id, Histories),
    memberchk(Item, Histories).

unknown_value(unknown).
unknown_value(not_recorded).

missing(Id, Missing) :-
    core_attributes(Attributes),
    findall(Attribute,
            ( member(Attribute, Attributes),
              value(Id, Attribute, Value),
              unknown_value(Value)
            ),
            Missing).

register(Id, Name, Location, Surface, Values, Facilities, Histories) :-
    clear_road(Id),
    Values = [Drainage, Potholes, Erosion, Rainfall, Traffic, Heavy,
              Passability, Importance],
    assertz(road(Id, [Name, Location, Surface, Drainage, Potholes, Erosion,
                      Rainfall, Traffic, Heavy, Passability, Importance])),
    ( Facilities == [] -> true ; assertz(facilities(Id, Facilities)) ),
    ( Histories == [] -> true ; assertz(history(Id, Histories)) ).

set_value(Id, Attribute, NewValue) :-
    field_index(Attribute, Index),
    retract(road(Id, Data)),
    replace_nth(Index, Data, NewValue, NewData),
    assertz(road(Id, NewData)).

replace_nth(1, [_|Tail], Value, [Value|Tail]) :- !.
replace_nth(N, [Head|Tail], Value, [Head|NewTail]) :-
    N > 1,
    N1 is N - 1,
    replace_nth(N1, Tail, Value, NewTail).

set_facility(Id, Facility, true) :-
    facilities_of(Id, Current),
    ( memberchk(Facility, Current) -> true
    ; retractall(facilities(Id, _)),
      append(Current, [Facility], Updated),
      assertz(facilities(Id, Updated))
    ),
    !.
set_facility(Id, Facility, false) :-
    facilities_of(Id, Current),
    delete(Current, Facility, Updated),
    retractall(facilities(Id, _)),
    ( Updated == [] -> true ; assertz(facilities(Id, Updated)) ),
    !.

set_history(Id, Item, true) :-
    history_of(Id, Current),
    ( memberchk(Item, Current) -> true
    ; retractall(history(Id, _)),
      append(Current, [Item], Updated),
      assertz(history(Id, Updated))
    ),
    !.
set_history(Id, Item, false) :-
    history_of(Id, Current),
    delete(Current, Item, Updated),
    retractall(history(Id, _)),
    ( Updated == [] -> true ; assertz(history(Id, Updated)) ),
    !.

state_file('data/roadwatch_state.pl').

save_state :-
    findall(state(road(Id, Data)), road(Id, Data), Roads),
    findall(state(facilities(Id, Fs)), facilities(Id, Fs), Facilities),
    findall(state(history(Id, Hs)), history(Id, Hs), Histories),
    append(Roads, Facilities, A),
    append(A, Histories, Terms),
    state_file(Path),
    ( exists_directory(data) -> true ; make_directory(data) ),
    setup_call_cleanup(
        open(Path, write, Stream),
        forall(member(Term, Terms),
               ( write_term(Stream, Term, [quoted(true)]),
                 write(Stream, '.'), nl(Stream)
               )),
        close(Stream)
    ).

load_state :-
    state_file(Path),
    ( exists_file(Path)
    ->  read_file_to_terms(Path, Terms, []),
        findall(Id, member(state(road(Id, _)), Terms), Ids),
        sort(Ids, Unique),
        forall(member(Id, Unique), clear_road(Id)),
        forall(member(state(Term), Terms), assertz(Term))
    ;   true
    ).

% rules

points(potholes, severe, 3).
points(potholes, moderate, 2).
points(potholes, minor, 1).
points(erosion, severe, 3).
points(erosion, moderate, 2).
points(erosion, low, 1).
points(drainage, poor, 2).
points(drainage, fair, 1).
points(rainfall, severe, 2).
points(rainfall, moderate, 1).
points(traffic, heavy, 1).
points(heavy, frequent, 2).
points(heavy, occasional, 1).
points(passability, impassable, 3).
points(passability, difficult, 2).

condition_evidence(Id, evidence(Attribute, Value, Points)) :-
    core_attributes(Attributes),
    member(Attribute, Attributes),
    value(Id, Attribute, Value),
    points(Attribute, Value, Points).
condition_evidence(Id, evidence(combined, Reason, 1)) :-
    combined_reason(Id, Reason).
condition_evidence(Id, evidence(history, History, 1)) :-
    member(History, [rapid_deterioration, repeated_damage_after_maintenance]),
    history_has(Id, History).

combined_reason(Id, murram_poor_drainage) :-
    value(Id, surface, murram), value(Id, drainage, poor).
combined_reason(Id, severe_rain_and_poor_drainage) :-
    value(Id, rainfall, severe), value(Id, drainage, poor).
combined_reason(Id, impassable_murram) :-
    value(Id, passability, impassable), value(Id, surface, murram).

condition_score(Id, Score) :-
    findall(Points, condition_evidence(Id, evidence(_, _, Points)), Values),
    sum_list(Values, Score).

condition_level(Score, Level) :- Score =< 3, !, Level = good.
condition_level(Score, Level) :- Score =< 6, !, Level = fair.
condition_level(Score, Level) :- Score =< 9, !, Level = poor.
condition_level(_, critical).

condition(Id, insufficient_information) :- missing(Id, [_|_]), !.
condition(Id, Level) :-
    condition_score(Id, Score),
    condition_level(Score, Level).

cause_rule(Id, poor_drainage, [drainage(poor)]) :-
    value(Id, drainage, poor).
cause_rule(Id, heavy_rainfall, [rainfall(severe)]) :-
    value(Id, rainfall, severe).
cause_rule(Id, murram_rainfall_risk, [surface(murram), rainfall(Rain)]) :-
    value(Id, surface, murram),
    member(Rain, [moderate, severe]),
    value(Id, rainfall, Rain).
cause_rule(Id, heavy_vehicles, [heavy(frequent), potholes(Severity)]) :-
    value(Id, heavy, frequent),
    member(Severity, [moderate, severe]),
    value(Id, potholes, Severity).
cause_rule(Id, surface_damage, [potholes(severe), erosion(Erosion)]) :-
    value(Id, potholes, severe),
    member(Erosion, [moderate, severe]),
    value(Id, erosion, Erosion).
cause_rule(Id, water_accumulation, [drainage(poor), rainfall(severe)]) :-
    value(Id, drainage, poor),
    value(Id, rainfall, severe).
cause_rule(Id, drainage_design_concern,
           [drainage(poor), surface(murram), rainfall(severe)]) :-
    value(Id, drainage, poor),
    value(Id, surface, murram),
    value(Id, rainfall, severe).
cause_rule(Id, maintenance_history, [History]) :-
    member(History, [rapid_deterioration, repeated_damage_after_maintenance]),
    history_has(Id, History).

cause_info(poor_drainage, 'Poor drainage',
           'Water can weaken the road when drainage is poor.').
cause_info(heavy_rainfall, 'Heavy rain',
           'Heavy rain was recorded for this road.').
cause_info(murram_rainfall_risk, 'Murram road and rain',
           'Murram roads are easily damaged by moderate or heavy rain.').
cause_info(heavy_vehicles, 'Heavy vehicles',
           'Frequent heavy vehicles can make potholes worse.').
cause_info(surface_damage, 'Surface damage',
           'Severe potholes and erosion were recorded.').
cause_info(water_accumulation, 'Water collecting',
           'Poor drainage plus heavy rain can make water collect on the road.').
cause_info(drainage_design_concern, 'Drainage problem',
           'Poor drainage on a murram road may be a design problem.').
cause_info(maintenance_history, 'Past repairs',
           'Fast or repeated damage may mean earlier work did not last.').

causes(Id, Causes) :-
    findall(Cause, cause_rule(Id, Cause, _), Raw),
    sort(Raw, Causes).

risk_evidence(Id, evidence(combined, murram_poor_severe_rain, 3)) :-
    value(Id, surface, murram),
    value(Id, drainage, poor),
    value(Id, rainfall, severe).
risk_evidence(Id, evidence(combined, poor_drainage_erosion, 2)) :-
    value(Id, drainage, poor),
    member(Erosion, [moderate, severe]),
    value(Id, erosion, Erosion).
risk_evidence(Id, evidence(passability, impassable, 3)) :-
    value(Id, passability, impassable).
risk_evidence(Id, evidence(combined, difficult_passability_rain, 2)) :-
    value(Id, passability, difficult),
    member(Rain, [moderate, severe]),
    value(Id, rainfall, Rain).
risk_evidence(Id, evidence(combined, heavy_vehicle_potholes, 2)) :-
    value(Id, heavy, frequent),
    member(Severity, [moderate, severe]),
    value(Id, potholes, Severity).

risk_score(Id, Score) :-
    findall(Points, risk_evidence(Id, evidence(_, _, Points)), Values),
    sum_list(Values, Score).

risk_level(Score, Level) :- Score >= 5, !, Level = high.
risk_level(Score, Level) :- Score >= 2, !, Level = moderate.
risk_level(_, low).

deterioration(Id, insufficient_information) :- missing(Id, [_|_]), !.
deterioration(Id, Level) :-
    risk_score(Id, Score),
    risk_level(Score, Level).

rain_missing(Id) :-
    member(Attribute, [surface, drainage, rainfall, passability]),
    value(Id, Attribute, V),
    unknown_value(V),
    !.

rain_high(Id, severe_rain_and_difficult_passability) :-
    value(Id, rainfall, severe),
    member(Pass, [difficult, impassable]),
    value(Id, passability, Pass).
rain_high(Id, murram_poor_drainage_severe_rain) :-
    value(Id, surface, murram),
    value(Id, drainage, poor),
    value(Id, rainfall, severe).

rain_moderate(Id, murram_severe_rain) :-
    value(Id, surface, murram), value(Id, rainfall, severe),
    \+ value(Id, drainage, poor).
rain_moderate(Id, poor_drainage_moderate_rain) :-
    value(Id, drainage, poor), value(Id, rainfall, moderate).

rain_reasons(Id, Reasons) :-
    findall(Reason,
            ( rain_high(Id, Reason) ; rain_moderate(Id, Reason) ),
            Raw),
    sort(Raw, Reasons).

rain_risk(Id, insufficient_information) :- rain_missing(Id), !.
rain_risk(Id, high) :- rain_high(Id, _), !.
rain_risk(Id, moderate) :- rain_moderate(Id, _), !.
rain_risk(_, low).

condition_priority_points(critical, 5).
condition_priority_points(poor, 3).
condition_priority_points(fair, 1).

facility_points(hospital, 3).
facility_points(clinic, 2).
facility_points(school, 2).
facility_points(market, 1).

priority_point(Id, evidence(condition, Level, Points)) :-
    condition(Id, Level),
    condition_priority_points(Level, Points).
priority_point(Id, evidence(passability, impassable, 4)) :-
    value(Id, passability, impassable).
priority_point(Id, evidence(passability, difficult, 2)) :-
    value(Id, passability, difficult).
priority_point(Id, evidence(deterioration, high, 3)) :-
    deterioration(Id, high).
priority_point(Id, evidence(deterioration, moderate, 1)) :-
    deterioration(Id, moderate).
priority_point(Id, evidence(rain_risk, high, 3)) :-
    rain_risk(Id, high).
priority_point(Id, evidence(rain_risk, moderate, 1)) :-
    rain_risk(Id, moderate).
priority_point(Id, evidence(heavy, frequent, 2)) :-
    value(Id, heavy, frequent).
priority_point(Id, evidence(drainage, poor, 2)) :-
    value(Id, drainage, poor).
priority_point(Id, evidence(facility, Facility, Points)) :-
    facilities_of(Id, Facilities),
    member(Facility, Facilities),
    facility_points(Facility, Points).
priority_point(Id, evidence(importance, high, 2)) :-
    value(Id, importance, high).
priority_point(Id, evidence(history, History, 1)) :-
    member(History, [rapid_deterioration, repeated_damage_after_maintenance]),
    history_has(Id, History).

priority_score(Id, Score) :-
    findall(Points, priority_point(Id, evidence(_, _, Points)), Values),
    sum_list(Values, Score).

priority_level(Score, Level) :- Score >= 14, !, Level = critical.
priority_level(Score, Level) :- Score >= 9, !, Level = high.
priority_level(Score, Level) :- Score >= 4, !, Level = medium.
priority_level(_, low).

priority(Id, insufficient_information) :- missing(Id, [_|_]), !.
priority(Id, low) :- condition(Id, good), !.
priority(Id, Level) :-
    priority_score(Id, Score),
    priority_level(Score, Level).

priority_ranking(Rankings) :-
    findall(Score-Id,
            ( all_roads(Ids), member(Id, Ids),
              priority(Id, _), priority_score(Id, Score)
            ),
            Pairs),
    sort(Pairs, Ascending),
    reverse(Ascending, Descending),
    findall(ranked(Position, Id, Level, Score),
            ( nth1(Position, Descending, Score-Id),
              priority(Id, Level)
            ),
            Rankings).

rec_rule(Id, complete_survey, [missing_data]) :- missing(Id, [_|_]).
rec_rule(Id, urgent_inspection, [condition_critical]) :- condition(Id, critical).
rec_rule(Id, urgent_inspection, [passability_impassable]) :-
    value(Id, passability, impassable).
rec_rule(Id, drainage_improvement, [drainage_poor]) :-
    value(Id, drainage, poor).
rec_rule(Id, erosion_control, [erosion(Erosion)]) :-
    member(Erosion, [moderate, severe]), value(Id, erosion, Erosion).
rec_rule(Id, pothole_repair, [potholes(Severity)]) :-
    member(Severity, [moderate, severe]), value(Id, potholes, Severity).
rec_rule(Id, surface_reinforcement, [murram, rainfall(Rain)]) :-
    value(Id, surface, murram),
    member(Rain, [moderate, severe]),
    value(Id, rainfall, Rain).
rec_rule(Id, load_assessment, [heavy_frequent, potholes(Severity)]) :-
    value(Id, heavy, frequent),
    member(Severity, [moderate, severe]),
    value(Id, potholes, Severity).
rec_rule(Id, structural_assessment, [History]) :-
    member(History, [rapid_deterioration, repeated_damage_after_maintenance]),
    history_has(Id, History).
rec_rule(Id, monitoring, [condition_good]) :- condition(Id, good).

rec_info(complete_survey, 'Complete survey', 'Fill in the missing road details.').
rec_info(urgent_inspection, 'Urgent inspection', 'Check this road as soon as possible.').
rec_info(drainage_improvement, 'Drainage improvement', 'Clean and improve the drainage.').
rec_info(erosion_control, 'Erosion control', 'Control erosion and repair the surface.').
rec_info(pothole_repair, 'Pothole repair', 'Grade and repair the road surface.').
rec_info(surface_reinforcement, 'Surface reinforcement', 'Improve drainage and strengthen the murram surface.').
rec_info(load_assessment, 'Load assessment', 'Check if the road can handle heavy vehicles.').
rec_info(structural_assessment, 'Structural assessment', 'Find out why the road is damaging so fast.').
rec_info(monitoring, 'Routine monitoring', 'Keep checking the road.').

recommendation_order([complete_survey, urgent_inspection, drainage_improvement,
                      erosion_control, pothole_repair, surface_reinforcement,
                      load_assessment, structural_assessment, monitoring]).

recommendations(Id, Actions) :-
    findall(Action, rec_rule(Id, Action, _), Raw),
    sort(Raw, Present),
    recommendation_order(Order),
    findall(Action, (member(Action, Order), memberchk(Action, Present)), Actions).

% printed reports

print_header(Title) :-
    format('~n========================================~n~w~n========================================~n', [Title]).

print_items(_, []) :- format('  - none~n', []).
print_items(Prefix, Items) :-
    forall(member(Item, Items), format('  ~w~w~n', [Prefix, Item])).

report(Id) :-
    print_header('ROAD ASSESSMENT REPORT'),
    name(Id, Name),
    value(Id, surface, Surface),
    format('Road: ~w (~w)~nSurface: ~w~n', [Name, Id, Surface]),
    format('~nCONDITIONS:~n'),
    forall(member(A, [drainage, potholes, erosion, rainfall, traffic,
                      heavy, passability, importance]),
           ( value(Id, A, V), format('  - ~w: ~w~n', [A, V]) )),
    condition(Id, Condition),
    condition_score(Id, Score),
    format('~nCONDITION: ~w (score ~w)~n', [Condition, Score]),
    format('~nPOSSIBLE CAUSES:~n'),
    causes(Id, Causes),
    print_causes(Id, Causes),
    deterioration(Id, Deterioration),
    format('~nDETERIORATION RISK: ~w~n', [Deterioration]),
    rain_risk(Id, RainRisk),
    rain_reasons(Id, RainReasons),
    format('RAINFALL IMPASSABILITY RISK: ~w ~w~n', [RainRisk, RainReasons]),
    priority(Id, Priority),
    priority_score(Id, PriorityScore),
    format('~nMAINTENANCE PRIORITY: ~w (score ~w)~n', [Priority, PriorityScore]),
    format('~nRECOMMENDATIONS:~n'),
    recommendations(Id, Actions),
    print_actions(Actions),
    format('~nWHY?~n'),
    findall(E, condition_evidence(Id, E), Evidence),
    print_items('', Evidence),
    ( missing(Id, Missing), Missing \== []
    -> format('~nINSUFFICIENT DATA: ~w~n', [Missing])
    ; true
    ),
    !.

print_causes(_, []) :-
    format('  - No clear cause from the data given.~n').
print_causes(Id, Causes) :-
    forall(nth1(N, Causes, Cause),
           ( cause_info(Cause, Label, Reason),
             cause_rule(Id, Cause, Evidence),
             format('  ~d. ~w~n     Reason: ~w~n     Evidence: ~w~n',
                    [N, Label, Reason, Evidence])
           )).

print_actions(Actions) :-
    forall(nth1(N, Actions, Action),
           ( rec_info(Action, Label, Text),
             format('  ~d. ~w: ~w~n', [N, Label, Text])
           )).

summary_report :-
    print_header('REGISTERED ROADS'),
    all_roads(Ids),
    forall(member(Id, Ids),
           ( name(Id, Name), condition(Id, C), priority(Id, P),
             format('  ~w (~w) | condition: ~w | priority: ~w~n', [Name, Id, C, P])
           )).

priority_report :-
    print_header('MAINTENANCE PRIORITY LIST'),
    priority_ranking(Rankings),
    forall(member(ranked(N, Id, Level, Score), Rankings),
           ( name(Id, Name),
             format('  ~d. ~w (~w) | ~w | score ~w~n', [N, Name, Id, Level, Score])
           )).

search_report(Term) :-
    print_header('SEARCH RESULTS'),
    downcase_atom(Term, Needle),
    findall(Id,
            ( all_roads(Ids), member(Id, Ids),
              name(Id, Name), downcase_atom(Name, Lower),
              sub_atom(Lower, _, _, _, Needle)
            ),
            Found),
    print_items('', Found).

% menu and input

trim(S, Clean) :-
    split_string(S, "", " \t\r\n", Parts),
    atomics_to_string(Parts, " ", Clean).

ask(Prompt, Atom) :-
    repeat,
    format('~w: ', [Prompt]), flush_output,
    read_line_to_string(user_input, Line),
    trim(Line, Clean),
    ( Clean \== "" -> atom_string(Atom, Clean), !
    ; format('Input cannot be empty.~n')
    ).

valid_id(Id) :-
    atom_chars(Id, [First|Rest]),
    id_char(First),
    forall(member(C, Rest), id_char(C)).
id_char(C) :- atom_codes(C, [N]), N >= 0'a, N =< 0'z.
id_char(C) :- atom_codes(C, [N]), N >= 0'0, N =< 0'9.
id_char('_').

ask_id(Id) :-
    repeat,
    ask('Road identifier', Candidate),
    ( valid_id(Candidate) -> Id = Candidate, !
    ; format('Use letters, numbers and underscore only.~n')
    ).

choose(Prompt, Options, Choice) :-
    format('~w~n', [Prompt]),
    forall(nth1(N, Options, Option), format('  ~d. ~w~n', [N, Option])),
    repeat,
    format('Select: '), flush_output,
    read_line_to_string(user_input, Line),
    trim(Line, Clean),
    ( parse_choice(Clean, Options, Choice) -> !
    ; format('Invalid selection.~n')
    ).

parse_choice(Line, Options, Choice) :-
    number_string(N, Line), integer(N),
    nth1(N, Options, Choice), !.
parse_choice(Line, Options, Choice) :-
    atom_string(Atom, Line),
    memberchk(Atom, Options),
    Choice = Atom.

yes_no(Prompt) :-
    repeat,
    format('~w [y/n]: ', [Prompt]), flush_output,
    read_line_to_string(user_input, Line),
    trim(Line, Clean), atom_string(Atom, Clean),
    ( memberchk(Atom, [y, yes]) -> !
    ; memberchk(Atom, [n, no]) -> !, fail
    ; format('Please answer y or n.~n'), fail
    ).

pause_for_user :-
    format('Press Enter to continue... '), flush_output,
    read_line_to_string(user_input, _).

main :-
    load_demo_data,
    load_state,
    menu.

menu :-
    repeat,
    format('~n========================================~n          ROADWATCH NDHIWA~n========================================~n', []),
    findall(Label, option(Label, _), Labels),
    choose('Select an option', Labels, Label),
    option(Label, Action),
    ( Action == exit
    -> format('~nGoodbye.~n'), !
    ; handle(Action), pause_for_user, fail
    ).

option('View All Roads', view_all).
option('Register New Road', register).
option('Update Road Information', update).
option('Assess Road', assess).
option('Identify Causes', causes).
option('Recommendations', recommendations).
option('Priority List', priority_list).
option('Search Roads', search).
option('Exit', exit).

handle(view_all) :- summary_report.
handle(register) :- register_flow.
handle(update) :- select_road(Id), update_flow(Id).
handle(assess) :- select_road(Id), report(Id).
handle(causes) :- select_road(Id), report(Id).
handle(recommendations) :- select_road(Id), report(Id).
handle(priority_list) :- priority_report.
handle(search) :- ask('Search name', Term), search_report(Term).

select_road(Id) :-
    all_roads(Ids),
    ( Ids == [] -> format('No roads registered.~n'), fail
    ; findall(Label,
              ( member(R, Ids), name(R, N),
                format(atom(Label), '~w (~w)', [N, R])
              ),
              Labels),
      choose('Choose a road', Labels, Chosen),
      findall(R,
              ( member(R, Ids), name(R, N),
                format(atom(Label), '~w (~w)', [N, R]),
                Label == Chosen
              ),
              [Id]),
      !
    ).

register_flow :-
    ask_id(Id),
    ( road(Id, _)
    -> ( yes_no('Overwrite existing road?') -> true
       ; format('Cancelled.~n'), fail
       )
    ; true
    ),
    ask('Road name', Name),
    ask('Location', Location),
    choose('Surface', [murram, tarmac, earth], Surface),
    attribute_values([drainage, potholes, erosion, rainfall,
                      traffic, heavy, passability, importance], Values),
    ask_facilities(Facilities),
    ask_history(Histories),
    register(Id, Name, Location, Surface, Values, Facilities, Histories),
    save_state,
    format('~nRoad ~w registered and saved.~n', [Id]),
    report(Id).

attribute_values([], []).
attribute_values([A|As], [V|Vs]) :-
    domain(A, Options),
    choose(A, Options, V),
    attribute_values(As, Vs).

ask_facilities(Facilities) :-
    ( yes_no('Add an essential facility?')
    -> choose('Facility', [hospital, school, market, clinic], F),
       ask_facilities(Rest),
       ( memberchk(F, Rest) -> Facilities = Rest ; Facilities = [F|Rest] )
    ; Facilities = []
    ).

ask_history(Histories) :-
    findall(H,
            ( member(H, [rapid_deterioration, repeated_damage_after_maintenance]),
              yes_no(H)
            ),
            Histories).

update_flow(Id) :-
    repeat,
    choose('Update field',
           [name, location, surface, drainage, potholes, erosion, rainfall,
            traffic, heavy, passability, importance, facilities, history, done],
           Field),
    ( Field == done -> save_state, !
    ; update_field(Id, Field), fail
    ).

update_field(Id, facilities) :-
    choose('Facility', [hospital, school, market, clinic], F),
    ( yes_no('Served by this road?') -> Status = true ; Status = false ),
    set_facility(Id, F, Status),
    format('Facilities updated.~n').
update_field(Id, history) :-
    choose('History', [rapid_deterioration, repeated_damage_after_maintenance], H),
    ( yes_no('Recorded?') -> Status = true ; Status = false ),
    set_history(Id, H, Status),
    format('History updated.~n').
update_field(Id, name) :- ask('New name', V), set_value(Id, name, V).
update_field(Id, location) :- ask('New location', V), set_value(Id, location, V).
update_field(Id, Field) :-
    domain(Field, Options),
    choose(Field, Options, Value),
    set_value(Id, Field, Value),
    format('~w updated.~n', [Field]).

:- initialization(main, main).
