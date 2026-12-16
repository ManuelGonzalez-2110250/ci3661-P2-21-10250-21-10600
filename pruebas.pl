:- begin_tests(proyecto2_propio).
:- use_module(library(plunit)).
:- [mundo_chiquito].

% Helper para limpiar la base antes de pruebas unitarias aisladas
limpiar_base :-
    retractall(mostro(_,_,_,_)),
    retractall(conjuro(_)),
    retractall(en_mazo(_,_)),
    retractall(en_mano(_)).

% -------------------------------------------------------------------------
% 1. Núcleo y ternas con copias
% -------------------------------------------------------------------------

test(compatibles_exactamente_una, [setup(limpiar_base)]) :-
    assertz(mostro(a, 5, luz, 1000)),
    assertz(mostro(b, 5, agua, 2000)),   % solo comparte nivel
    assertz(mostro(c, 5, luz, 3000)),    % comparte nivel y atributo (NO compatible)
    assertion(compatibles(a, b)),
    assertion(\+ compatibles(a, c)),
    assertion(\+ compatibles(a, a)).

test(ternas_con_copias_m_igual_b, [setup(limpiar_base)]) :-
    assertz(mostro(uno, 5, luz, 2100)),
    assertz(mostro(dos, 7, luz, 2400)),
    assertz(en_mano(uno)),
    assertz(en_mazo(uno, 2)),
    assertz(en_mazo(dos, 1)),
    % uno (mano) -> dos (mazo, comparte luz) -> uno (mazo, comparte luz)
    assertion(terna(uno, dos, uno)),
    puentes(uno, uno, Ps),
    assertion(Ps == [dos]).

test(ternas_sin_copia_en_mazo_falla, [setup(limpiar_base)]) :-
    assertz(mostro(uno, 5, luz, 2100)),
    assertz(mostro(dos, 7, luz, 2400)),
    assertz(en_mano(uno)),
    assertz(en_mazo(dos, 1)),
    % 'uno' NO está en el mazo, por lo que no puede ser buscado (B)
    assertion(\+ terna(uno, dos, uno)).

% -------------------------------------------------------------------------
% 2. Búsqueda (cadena_minima/3)
% -------------------------------------------------------------------------

test(cadena_minima_camino_y_ciclos, [setup(limpiar_base)]) :-
    assertz(mostro(m1, 1, agua, 100)),
    assertz(mostro(m2, 1, fuego, 200)),
    assertz(mostro(m3, 2, fuego, 300)),
    assertz(mostro(aislado, 12, divino, 5000)),
    cadena_minima(m1, m3, C),
    assertion(C == [m1, m2, m3]),
    assertion(\+ cadena_minima(m1, aislado, _)).

% -------------------------------------------------------------------------
% 3. Validación (errores_mazo/1 y mazo_valido/0)
% -------------------------------------------------------------------------

test(validacion_todos_los_errores, [setup(limpiar_base)]) :-
    assertz(mostro(ok, 4, tierra, 1000)),
    assertz(mostro(ok, 4, tierra, 1000)),        % duplicada(ok)
    assertz(mostro(malo, 15, plasma, 125)),      % nivel, atributo y poder inválidos
    assertz(conjuro(hechizo)),
    assertz(en_mano(hechizo)),                   % mano_no_mostro(hechizo)
    assertz(en_mazo(ok, 5)),                     % copias_invalidas(ok, 5)
    assertz(en_mazo(ok, 1)),                     % repetida_en_mazo(ok)
    assertz(en_mazo(fantasma, 1)),               % desconocida(fantasma)
    errores_mazo(Es),
    assertion(\+ mazo_valido),
    assertion(memberchk(duplicada(ok), Es)),
    assertion(memberchk(nivel_invalido(malo, 15), Es)),
    assertion(memberchk(atributo_invalido(malo, plasma), Es)),
    assertion(memberchk(poder_invalido(malo, 125), Es)),
    assertion(memberchk(mano_no_mostro(hechizo), Es)),
    assertion(memberchk(copias_invalidas(ok, 5), Es)),
    assertion(memberchk(repetida_en_mazo(ok), Es)),
    assertion(memberchk(desconocida(fantasma), Es)).

% -------------------------------------------------------------------------
% 4. Archivo de mazo (ida y vuelta guardar_mazo / cargar_mazo)
% -------------------------------------------------------------------------

test(ida_y_vuelta_guardar_cargar, [setup(limpiar_base), cleanup(delete_file('tmp_test_mazo.pl'))]) :-
    assertz(mostro(alfa, 3, viento, 1200)),
    assertz(conjuro(rayo)),
    assertz(en_mazo(alfa, 2)),
    assertz(en_mano(alfa)),
    guardar_mazo('tmp_test_mazo.pl'),
    limpiar_base,
    cargar_mazo('tmp_test_mazo.pl'),
    assertion(mazo_valido),
    assertion(mostro(alfa, 3, viento, 1200)),
    assertion(conjuro(rayo)),
    assertion(en_mazo(alfa, 2)),
    assertion(en_mano(alfa)).

test(mazo_propio_valido_y_minimo_6_ternas) :-
    cargar_mazo('mazos/mi_mazo.pl'),
    assertion(mazo_valido),
    findall([M, P, B], terna(M, P, B), Bruto),
    sort(Bruto, Ternas),
    length(Ternas, N),
    assertion(N >= 6).

% -------------------------------------------------------------------------
% 5. Operadores, cartas/2 y precedencia en leer_consulta/2
% -------------------------------------------------------------------------

test(cartas_operadores_precedencia, [setup(limpiar_base)]) :-
    assertz(mostro(a, 8, luz, 2500)),
    assertz(mostro(b, 8, oscuridad, 2500)),
    assertz(mostro(c, 3, agua, 1000)),
    % Precedencia: no > y > o  ===>  (nivel = 3) o (nivel > 5 y no(atributo = oscuridad))
    cartas(nivel = 3 o nivel > 5 y no atributo = oscuridad, L),
    assertion(L == [a, c]).

test(leer_consulta_precedencia_y_espacios) :-
    leer_consulta("  CARTAS   con   nivel mayor que 5   y   no   atributo oscuridad   o   poder   1000  ", Q),
    assertion(Q == cartas(nivel > 5 y no (atributo = oscuridad) o poder = 1000)).

test(leer_consulta_cuantas_con_y_sin_tilde) :-
    leer_consulta("Cuántas cartas con atributo luz", Q1),
    leer_consulta("cuantas cartas con atributo luz", Q2),
    assertion(Q1 == cuantas(atributo = luz)),
    assertion(Q2 == cuantas(atributo = luz)).

test(leer_consulta_ternas_puentes_cadena) :-
    leer_consulta("ternas con dragon_ignis", Q1),
    leer_consulta("puentes de dragon_ignis a caballero_alba", Q2),
    leer_consulta("cadena de dragon_ignis a golem_basalto", Q3),
    assertion(Q1 == ternas(dragon_ignis)),
    assertion(Q2 == puentes(dragon_ignis, caballero_alba)),
    assertion(Q3 == cadena(dragon_ignis, golem_basalto)).

test(leer_consulta_invalida_falla) :-
    assertion(\+ leer_consulta("dame todas las cartas", _)).

:- end_tests(proyecto2_propio).