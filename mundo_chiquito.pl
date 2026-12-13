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

bfs([[Fin | Resto] | _], _, Fin,[Fin | Resto]):- !. % Corte rojo: evita que, por backtracking, BFS explore caminos mas largos
bfs([[Actual | Resto] | Cola], Vistos, Fin, Cadena) :-
    findall([Sig, Actual | Resto],
            ( compatibles(Actual, Sig),
              \+ member(Sig, Vistos) ),
            Nuevos),
    findall(Sig, member([Sig | _], Nuevos), Nuevos2),       
    append(Cola, Nuevos, Cola2), 
    append(Vistos, Nuevos2, Vistos2),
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
    ( \+ integer(k);
    K =< 0;
    K > 4
    ).

detectar_error(repetida_en_mazo(N)) :-
    % TODO: N aparece en dos o mas hechos en_mazo/2.
    true.

detectar_error(desconocida(N)) :-
    % TODO: N está en en_mazo/2 o en_mano/1, pero no es ni mostro/4 ni conjuro/1.
    true.

detectar_error(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).

detectar_error(duplicada(N)) :-
    % TODO: N está definido mas de una vez en el catálogo (mostro/4 , conjuro/1).
    true.

detectar_error(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    % TODO: V fuera de 1..12 (o no es entero).
    true.

detectar_error(poder_invalido(N, V)) :-
    mostro(N, _, _, V),
    % TODO: V < 0 o no es múltiplo de 50 (o no es entero).
    true.

detectar_error(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    % TODO: V no pertenece a [agua, fuego, viento, tierra, luz, oscuridad, divino].
    true.
