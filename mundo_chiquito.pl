% =========================================================================
% DECLARACIÓN DE HECHOS DINÁMICOS
% =========================================================================

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.


% =========================================================================
% 3.1 NÚCLEO: LAS JUGADAS DE MUNDO CHIQUITO
% =========================================================================

% compatibles(+A, +B)
% Verdadero si A && B son mostros distintos del catálogo, comparten 
% exactamente una característica (nivel, atributo o poder).
compatibles(A, B) :-
    mostro(A, NivelA, AtribA, PoderA),
    mostro(B, NivelB, AtribB, PoderB),
    A \= B,
    (NivelA = NivelB, AtribA \= AtribB, PoderA \= PoderB;
    NivelA \= NivelB, AtribA = AtribB, PoderA \= PoderB;
    NivelA \= NivelB, AtribA \= AtribB, PoderA = PoderB).

% terna(?M, ?P, ?B)
% Verdadero si M está en mano, P en mazo (compatible con M), B en mazo 
% (compatible con P). Ninguno puede ser conjuro.
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, _),
    compatibles(M, P),
    en_mazo(B, _),
    compatibles(P, B).
    % TODO: Verificar compatibilidades (compatibles/2 ya exige que sean mostro/4).
    
imprimir_ternas([]).
imprimir_ternas([[M, P, B] | Cola]) :-
    format('~w ~w ~w~n', [M , P, B]),
    imprimir_ternas(Cola).
    
    
% mundo chiquito: cartmano -> cartmazo 1 caras = cartmano -> agregar desde mazo mostro con una caras 
% mundo_chiquito/0
% Imprime todas las ternas válidas, una por línea, sin repetidos, ordenadas.
mundo_chiquito :-
    findall([M, P, B], terna(M,P,B), Bruto),
    sort(Bruto, Ternas),
    imprimir_ternas(Ternas).

% puentes(+M, +B, -Ps)
% Ps es la lista ordenada, sin repetidos de mostros del mazo que sirven de puente.
puentes(M, B, Ps) :-
    findall(P, terna(M,P,B), Bruto),
    sort(Bruto, Ps).


% =========================================================================
% 3.2 BÚSQUEDA
% =========================================================================

% cadena_minima(+X, +Y, -Cadena)
% Camino mas corto en el catálogo desde X hasta Y usando BFS.
cadena_minima(X, X, [X]) :-
    mostro(X, _, _, _),
    !. % Corte verde: si X = Y, es un mostro válido, la cadena mínima es trivialmente [X].

cadena_minima(X, Y, Cadena) :-
    mostro(X, _, _, _),
    mostro(Y, _, _, _),
    X \= Y,
    % TODO: Iniciar la llamada al predicado auxiliar de búsqueda en anchura:
    bfs([[X]], [X], Y, Inv),reverse(Inv, Cadena).

bfs([[Fin | Resto] | _], _, Fin, [Fin | Resto]) :-
    !. % Corte rojo: detiene BFS al hallar el primer camino (de menor longitud) y evita explorar caminos más largos por backtracking.

bfs([[Actual | Resto] | Cola], Vistos, Fin, Cadena) :-
    findall(Sig,
            ( compatibles(Actual, Sig),
              \+ member(Sig, Vistos)
            ),
            Candidatos0),
    sort(Candidatos0, Candidatos),
    findall([Sig, Actual | Resto],
            member(Sig, Candidatos),
            Nuevos),
    append(Cola, Nuevos, Cola2),
    append(Vistos, Candidatos, Vistos2),
    bfs(Cola2, Vistos2, Fin, Cadena).    

% =========================================================================
% 3.3 VALIDACIÓN
% =========================================================================

% errores_mazo(-Es)
% Es es la lista ordenada de todos los errores presentes en la base actual.
errores_mazo(Es) :-
    findall(E, detectar_error(E), ListaBruta),
    sort(ListaBruta, Es).

% mazo_valido/0
% Tiene éxito si no hay ningún error en el catálogo, mazo o mano.
mazo_valido :-
    errores_mazo([]).

% detectar_error(-Error)
% Cláusulas individuales para cada uno de los 8 tipos de error posibles:

detectar_error(copias_invalidas(N, K)) :-
    en_mazo(N, K),
    ( \+ integer(K);
    K =< 0;
    K > 3
    ).

detectar_error(repetida_en_mazo(N)) :-
   en_mazo(N, _),
   findall(1, en_mazo(N, _), Lista),
   length(Lista, L),
   L >= 2.

detectar_error(desconocida(N)) :-
    ( en_mazo(N, _) ; en_mano(N) ),
    \+ mostro(N, _, _, _),
    \+ conjuro(N).

detectar_error(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).

detectar_error(duplicada(N)) :-
    (mostro(N, _, _, _); conjuro(N) ),
    findall(1, (mostro(N, _, _, _) ; conjuro(N)), Lista),
    length(Lista, L),
    L >= 2.

detectar_error(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    (   \+ integer(V);
        V < 1;
        V > 12).

detectar_error(poder_invalido(N, V)) :-
     mostro(N, _, _, V),
    (   \+ integer(V);
        V < 0;
        V mod 50 =\= 0).
     


detectar_error(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    \+ member(V, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

% =========================================================================
% 3.4 Archivo de mazo
% =========================================================================

cargar_mazo(Archivo) :-
    retractall(mostro(_,_,_,_)),
    retractall(conjuro(_)),
    retractall(en_mazo(_,_)),
    retractall(en_mano(_)),
    setup_call_cleanup(
        open(Archivo, read, In),
        cargar_hechos(In),
        close(In)).

cargar_hechos(In) :-
    read(In, T),
    (   T == end_of_file
    ->  true
    ;   assertz(T), cargar_hechos(In)
    ).

guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Out),
        guardar_hechos(Out),
        close(Out)).

guardar_hechos(Out) :-
    forall(mostro(N,L,A,P), format(Out, 'mostro(~q, ~q, ~q, ~q).~n', [N,L,A,P])),
    forall(conjuro(N),     format(Out, 'conjuro(~q).~n',            [N])),
    forall(en_mazo(N,K),   format(Out, 'en_mazo(~q, ~q).~n',        [N,K])),
    forall(en_mano(N),     format(Out, 'en_mano(~q).~n',            [N])).

% =========================================================================
% 3.5a Operadores y cartas/2
% =========================================================================  

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

cartas(Cond, L) :-
    findall(N, (mostro(N,_,_,_), cumple(N, Cond)), Bruto),
    sort(Bruto, L).

cumple(N, (C1 y C2)) :- !, cumple(N,C1), cumple(N,C2).        % verde: evita caer a la cláusula genérica
cumple(N, (C1 o C2)) :- !, (cumple(N,C1) ; cumple(N,C2)).     % verde: idem
cumple(N, no C)      :- !, \+ cumple(N, C).                   % verde: idem
cumple(N, Cond) :-
    Cond =.. [Op, Car, V],
    member(Car, [nivel, atributo, poder]),
    mostro(N, Niv, Atr, Pod),
    valor(Car, Niv, Atr, Pod, Actual),
    compara(Op, Actual, V).

valor(nivel,    N,_,_,N).
valor(atributo, _,A,_,A).
valor(poder,    _,_,P,P).

compara(=,  X, Y) :- X = Y.
compara(\=, X, Y) :- X \= Y.
compara(<,  X, Y) :- X < Y.
compara(>,  X, Y) :- X > Y.
compara(=<, X, Y) :- X =< Y.
compara(>=, X, Y) :- X >= Y.

% =========================================================================
% 3.5b DCG leer_consulta/2
% ========================================================================= 

leer_consulta(Texto, Consulta) :-
    string_lower(Texto, Lower),
    split_string(Lower, " ", " ", Parts0),
    exclude(==(""), Parts0, Parts),
    maplist(token, Parts, Tokens),
    once(phrase(consulta(Consulta), Tokens)).

token(S, N) :- catch(number_string(N, S), _, fail), !.   % rojo: si no es número, cae al átomo
token(S, A) :- atom_string(A, S).

% --- consultas de nivel superior ---
consulta(ternas(N))       --> [ternas, con, N],            { atom(N) }.
consulta(puentes(M,B))    --> [puentes, de, M, a, B],      { atom(M), atom(B) }.
consulta(cadena(X,Y))     --> [cadena, de, X, a, Y],       { atom(X), atom(Y) }.
consulta(cuantas(C)) --> cuantificador, [cartas, con], cond(C).
consulta(cartas(C))  --> [cartas, con], cond(C).

cuantificador --> [cuantas].
cuantificador --> ['cuántas'].   % o normaliza tildes antes

% --- gramática de condiciones (y liga más que o; no liga más que y) ---
cond(C)      --> cond_o(C).
cond_o(C1 o C2) --> cond_y(C1), [o], cond_o(C2).
cond_o(C)       --> cond_y(C).
cond_y(C1 y C2) --> cond_no(C1), [y], cond_y(C2).
cond_y(C)       --> cond_no(C).
cond_no(no C)   --> [no], cond_no(C).
cond_no(C)      --> simple(C).

simple(nivel = V)    --> [nivel, V],              { integer(V) }.
simple(nivel > V)    --> [nivel, mayor, que, V],  { integer(V) }.
simple(nivel < V)    --> [nivel, menor, que, V],  { integer(V) }.
simple(atributo = V) --> [atributo, V],           { atom(V) }.
simple(atributo = V) --> [atributo, '=', V],      { atom(V) }.
simple(poder = V)    --> [poder, V],              { integer(V) }.
simple(poder > V)    --> [poder, mayor, que, V],  { integer(V) }.
simple(poder < V)    --> [poder, menor, que, V],  { integer(V) }.
