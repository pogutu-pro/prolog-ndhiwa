% input.pl - simple terminal input for testing RoadWatch rules

:- use_module(library(readutil), [read_line_to_string/2]).

% Ask a question and return one value from Options.
ask(Question, Options, Value) :-
    write(Question), nl,
    print_options(Options, 1),
    repeat,
    write('Enter number: '),
    read_line_to_string(user_input, Line),
    ( catch(number_string(N, Line), _, fail),
      nth1(N, Options, Value)
    -> !
    ;  write('Please enter a valid number.'), nl, fail
    ).

print_options([], _).
print_options([H|T], N) :-
    format('  ~w. ~w~n', [N, H]),
    N1 is N + 1,
    print_options(T, N1).

% Ask user for road details, then show recommendations.
check_road :-
    nl, write('--- Check a road ---'), nl,
    write('Road name: '),
    read_line_to_string(user_input, Name0),
    (Name0 == "" -> Name = user_road ; atom_string(Name, Name0)),
    ask('Road type:', [murram, tarmac], Type),
    ask('Drainage:', [good, poor], Drainage),
    ask('Potholes:', [none, moderate, severe], Potholes),
    ask('Rainfall:', [light, heavy], Rain),
    assertz(road(Name, Type)),
    assertz(drainage(Name, Drainage)),
    assertz(potholes(Name, Potholes)),
    assertz(rainfall(Name, Rain)),
    nl, format('Recommendations for ~w:~n', [Name]),
    findall(A, recommendation(Name, A), Actions),
    ( Actions == [] -> write('- No recommendation found.'), nl
    ; forall(member(A, Actions), format('- ~w~n', [A]))
    ),
    retractall(road(Name, _)),
    retractall(drainage(Name, _)),
    retractall(potholes(Name, _)),
    retractall(rainfall(Name, _)),
    write('Done.'), nl.
