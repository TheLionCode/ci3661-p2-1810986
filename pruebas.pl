% Pruebas de Mundo Chiquito. Crecen con cada parte del proyecto.
%
%     swipl -g run_tests -t halt pruebas.pl
:- encoding(utf8).
:- consult(mundo_chiquito).
:- use_module(library(plunit)).
:- use_module(library(aggregate)).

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
