% input.pl - numbered terminal input for RoadWatch
% Use check_road. to pick a demo road or enter a new one.

:- use_module(library(readutil), [read_line_to_string/2]).

ask(Question, Options, Value) :-
    write(Question), nl,
    print_options(Options, 1),
    repeat,
    write('Enter number: '),
    read_line_to_string(user_input, Line),
    ( catch(number_string(N, Line), _, fail),
      nth1(N, Options, Value)
    -> !
    ;  write('Invalid number, try again.'), nl, fail
    ).

print_options([], _).
print_options([H|T], N) :-
    format('  ~w. ~w~n', [N, H]),
    N1 is N + 1,
    print_options(T, N1).

check_road :-
    nl, write('--- RoadWatch Check ---'), nl,
    ask('Choose road:', [riat_road, town_road, farm_track, enter_new_road], Choice),
    ( Choice == enter_new_road
    -> new_road
    ;  show_recommendations(Choice)
    ).

new_road :-
    write('Road name: '),
    read_line_to_string(user_input, Line),
    (Line == "" -> Name = user_road ; atom_string(Name, Line)),
    ask('Road type:', [murram, tarmac], Type),
    ask('Drainage:', [good, poor], Drainage),
    ask('Potholes:', [none, moderate, severe], Potholes),
    ask('Rainfall:', [light, heavy], Rain),
    assertz(road(Name, Type)),
    assertz(drainage(Name, Drainage)),
    assertz(potholes(Name, Potholes)),
    assertz(rainfall(Name, Rain)),
    show_recommendations(Name),
    retractall(road(Name, _)),
    retractall(drainage(Name, _)),
    retractall(potholes(Name, _)),
    retractall(rainfall(Name, _)).

show_recommendations(Name) :-
    nl, format('Recommendations for ~w:~n', [Name]),
    findall(A, recommendation(Name, A), Actions),
    ( Actions == [] -> write('- No recommendation found.'), nl
    ; forall(member(A, Actions), format('- ~w~n', [A]))
    ),
    write('Done.'), nl.
