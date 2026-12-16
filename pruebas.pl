% Pruebas de Mundo Chiquito. Crecen con cada parte del proyecto.
%
%     swipl -g run_tests -t halt pruebas.pl
:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).
:- use_module(library(aggregate)).
:- use_module(library(apply)).

:- begin_tests(carga).

test(mitakihara) :-
    cargar_mazo('mazos/mitakihara.pl'),
    aggregate_all(count, mostro(_, _, _, _), Mostros),
    aggregate_all(count, conjuro(_), Conjuros),
    aggregate_all(sum(K), en_mazo(_, K), Copias),
    setof(Nombre, en_mano(Nombre), Mano),
    Mostros =:= 15,
    Conjuros =:= 3,
    Copias =:= 42,
    Mano == [kyubey, madoka],
    conjuro('semilla_de_aflicción').

test(cargar_reemplaza) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    cargar_mazo('mazos/mitakihara.pl'),
    aggregate_all(count, mostro(_, _, _, _), Mostros),
    Mostros =:= 15,
    \+ mostro(walpurgis, 13, _, _).

test(invalido_se_carga) :-
    cargar_mazo('mazos/invalido_validacion.pl'),
    mostro(walpurgis, 13, oscuridad, 4000),
    en_mazo(kyubey, 4),
    en_mano(contrato).

:- end_tests(carga).

cargar_mitakihara :-
    cargar_mazo('mazos/mitakihara.pl').

% El ejemplo de tres mostros del enunciado, los tres en la mano y en el mazo.
% El conjuro está en ambas zonas para comprobar que no entra en una terna.
cargar_ejemplo_tres :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    assertz(mostro(uno, 5, luz, 2100)),
    assertz(mostro(dos, 7, luz, 2400)),
    assertz(mostro(tres, 7, viento, 2500)),
    assertz(conjuro(contrato)),
    assertz(en_mazo(uno, 1)),
    assertz(en_mazo(dos, 1)),
    assertz(en_mazo(tres, 1)),
    assertz(en_mazo(contrato, 1)),
    assertz(en_mano(uno)),
    assertz(en_mano(dos)),
    assertz(en_mano(tres)),
    assertz(en_mano(contrato)).

quitar_del_mazo(Nombre) :-
    retractall(en_mazo(Nombre, _)).

:- begin_tests(nucleo, [setup(cargar_mitakihara)]).

test(compatibles_una_sola) :-
    compatibles(madoka, mami),
    \+ compatibles(madoka, madoka),
    \+ compatibles(elsa_maria, homura).

test(terna_con_copia, [nondet]) :-
    terna(kyubey, mami, kyubey).

test(sin_terna_reflexiva, [fail]) :-
    terna(madoka, madoka, _).

test(puentes_madoka_homura) :-
    puentes(madoka, homura, Ps),
    Ps == [mami].

test(puentes_vacios) :-
    puentes(madoka, walpurgis, Ps),
    Ps == [].

test(ternas_de_mitakihara) :-
    findall(M-P-B, terna(M, P, B), Halladas),
    sort(Halladas, Ternas),
    Ternas == [
        kyubey-mami-elsa_maria,
        kyubey-mami-homura,
        kyubey-mami-kyubey,
        madoka-kyubey-mami,
        madoka-mami-elsa_maria,
        madoka-mami-homura,
        madoka-mami-kyubey,
        madoka-oktavia-sayaka
    ].

test(mundo_chiquito_ordenado) :-
    with_output_to(string(Salida), mundo_chiquito),
    split_string(Salida, "\n", "", Lineas0),
    exclude(==(""), Lineas0, Lineas),
    Lineas == [
        "kyubey mami elsa_maria",
        "kyubey mami homura",
        "kyubey mami kyubey",
        "madoka kyubey mami",
        "madoka mami elsa_maria",
        "madoka mami homura",
        "madoka mami kyubey",
        "madoka oktavia sayaka"
    ].

:- end_tests(nucleo).

:- begin_tests(ejemplo_enunciado, [setup(cargar_ejemplo_tres)]).

test(seis_lineas) :-
    with_output_to(string(Salida), mundo_chiquito),
    split_string(Salida, "\n", "", Lineas0),
    exclude(==(""), Lineas0, Lineas),
    Lineas == [
        "dos tres dos",
        "dos uno dos",
        "tres dos tres",
        "tres dos uno",
        "uno dos tres",
        "uno dos uno"
    ].

test(uno_no_alcanza_a_tres) :-
    \+ compatibles(uno, tres),
    compatibles(uno, dos),
    compatibles(dos, tres).

test(conjuro_no_es_terna, [fail]) :-
    terna(contrato, _, _).

:- end_tests(ejemplo_enunciado).

:- begin_tests(copias).

test(sin_copia_no_se_busca_a_si_mismo, [fail]) :-
    cargar_mitakihara,
    quitar_del_mazo(kyubey),
    terna(kyubey, mami, kyubey).

:- end_tests(copias).

cargar_invalido :-
    cargar_mazo('mazos/invalido_validacion.pl').

% alpha-beta-delta es el único mínimo. alpha-beta-gamma-delta es más largo.
% omega no comparte ninguna característica con el resto.
cargar_grafo_corto :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    assertz(mostro(alpha, 1, luz, 100)),
    assertz(mostro(beta, 1, fuego, 200)),
    assertz(mostro(gamma, 2, fuego, 300)),
    assertz(mostro(delta, 3, fuego, 400)),
    assertz(mostro(omega, 9, tierra, 5000)).

foto_base(foto(Mostros, Conjuros, Mazo, Mano)) :-
    findall(mostro(N, A, B, C), mostro(N, A, B, C), Mostros),
    findall(conjuro(N), conjuro(N), Conjuros),
    findall(en_mazo(N, K), en_mazo(N, K), Mazo),
    findall(en_mano(N), en_mano(N), Mano).

ida_y_vuelta(Archivo) :-
    cargar_mazo(Archivo),
    foto_base(Antes),
    tmp_file(mazo, Temporal),
    guardar_mazo(Temporal),
    cargar_mazo(Temporal),
    foto_base(Antes),
    delete_file(Temporal).

:- begin_tests(busqueda).

test(cadena_trivial) :-
    cargar_mitakihara,
    cadena_minima(madoka, madoka, [madoka]).

test(kyubey_a_walpurgis) :-
    cargar_mitakihara,
    findall(Cadena, cadena_minima(kyubey, walpurgis, Cadena), Cadenas),
    Cadenas \== [],
    cadenas_de_largo(Cadenas, kyubey, walpurgis, 4).

test(sin_camino, [fail]) :-
    cargar_grafo_corto,
    cadena_minima(alpha, omega, _).

test(no_devuelve_un_camino_mas_largo) :-
    cargar_grafo_corto,
    findall(Cadena, cadena_minima(alpha, delta, Cadena), Cadenas),
    Cadenas == [[alpha, beta, delta]].

:- end_tests(busqueda).

cadenas_de_largo([], _, _, _).
cadenas_de_largo([Cadena|Resto], Inicio, Fin, Largo) :-
    Cadena = [Inicio|_],
    ultima(Cadena, Fin),
    cadena_valida(Cadena),
    length(Cadena, Largo),
    cadenas_de_largo(Resto, Inicio, Fin, Largo),
    % Corte verde: la revisión ya terminó; no hay otra respuesta que buscar.
    !.

ultima([Fin], Fin) :-
    % Corte verde: el último elemento ya está; la cláusula recursiva no aplica.
    !.
ultima([_|Resto], Fin) :-
    ultima(Resto, Fin).

cadena_valida([_]) :-
    % Corte verde: una carta sola no tiene un par siguiente que revisar.
    !.
cadena_valida([A, B|Resto]) :-
    compatibles(A, B),
    % Corte verde: basta un sí de compatibles para seguir por la cadena.
    !,
    cadena_valida([B|Resto]).

:- begin_tests(validacion).

test(mitakihara_valido) :-
    cargar_mitakihara,
    errores_mazo([]),
    mazo_valido.

test(nueve_errores) :-
    cargar_invalido,
    errores_mazo(Errores),
    Errores == [
        desconocida(sayaka),
        duplicada(madoka),
        mano_no_mostro(contrato),
        repetida_en_mazo(mami),
        atributo_invalido(homura, tiempo),
        copias_invalidas(homura, 0),
        copias_invalidas(kyubey, 4),
        nivel_invalido(walpurgis, 13),
        poder_invalido(kyubey, 75)
    ],
    \+ mazo_valido.

:- end_tests(validacion).

:- begin_tests(archivo).

test(ida_y_vuelta_mitakihara) :-
    ida_y_vuelta('mazos/mitakihara.pl'),
    errores_mazo([]),
    mazo_valido.

test(ida_y_vuelta_invalido) :-
    ida_y_vuelta('mazos/invalido_validacion.pl'),
    errores_mazo(Errores),
    length(Errores, 9).

:- end_tests(archivo).
