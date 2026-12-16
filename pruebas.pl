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
