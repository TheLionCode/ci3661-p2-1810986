% Mundo Chiquito (CI-3661). Jugadas, camino mínimo, validación y archivo.
:- encoding(utf8).

:- dynamic mostro/4.
:- dynamic conjuro/1.
:- dynamic en_mazo/2.
:- dynamic en_mano/1.

% Borra la base actual y la reemplaza por los hechos del archivo.
cargar_mazo(Archivo) :-
    borrar_base,
    setup_call_cleanup(
        open(Archivo, read, Stream, [encoding(utf8)]),
        leer_hechos(Stream),
        close(Stream)
    ).

borrar_base :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

leer_hechos(Stream) :-
    read(Stream, Termino),
    (   Termino == end_of_file
    ->  true
    ;   assertz(Termino),
        leer_hechos(Stream)
    ).

% Comparten exactamente una entre nivel, atributo y poder.
% Un mostro no es compatible consigo mismo.
compatibles(A, B) :-
    mostro(A, NivelA, AtributoA, PoderA),
    mostro(B, NivelB, AtributoB, PoderB),
    A \== B,
    coincidencia(NivelA, NivelB, Nivel),
    coincidencia(AtributoA, AtributoB, Atributo),
    coincidencia(PoderA, PoderB, Poder),
    Nivel + Atributo + Poder =:= 1.

coincidencia(X, Y, N) :-
    (   X == Y
    ->  N = 1
    ;   N = 0
    ).

% M está en la mano. P y B están en el mazo y cada par seguido es compatible.
% B puede llamarse igual que M: también tiene que estar en el mazo, y aquí
% B se elige del mazo. Un conjuro no tiene hecho mostro/4, así que no entra.
terna(M, P, B) :-
    en_mano(M),
    mostro(M, _, _, _),
    en_el_mazo(P),
    compatibles(M, P),
    en_el_mazo(B),
    compatibles(P, B).

en_el_mazo(Nombre) :-
    en_mazo(Nombre, Copias),
    Copias >= 1,
    mostro(Nombre, _, _, _).

% Puentes del mazo entre M y B, ordenados y sin repetidos.
puentes(M, B, Ps) :-
    findall(P, puente(M, B, P), Lista),
    sort(Lista, Ps).

puente(M, B, P) :-
    en_el_mazo(P),
    compatibles(M, P),
    compatibles(P, B).

% Una línea por terna. sort/2 quita las repetidas y las deja en orden.
mundo_chiquito :-
    findall(Linea, linea_terna(Linea), Lineas),
    sort(Lineas, Ordenadas),
    imprimir_lineas(Ordenadas).

linea_terna(Linea) :-
    terna(M, P, B),
    format(atom(Linea), '~w ~w ~w', [M, P, B]).

imprimir_lineas([]).
imprimir_lineas([Linea|Resto]) :-
    writeln(Linea),
    imprimir_lineas(Resto).

% Camino más corto por el catálogo. Cada paso une mostros compatibles.
% Corte verde: de un mostro a sí mismo el único mínimo es [X]; no se busca.
cadena_minima(X, X, [X]) :- !.
cadena_minima(X, Y, Cadena) :-
    X \== Y,
    busqueda_anchura([[X]], [X], Y, Cadena).

% La frontera es una lista de caminos del mismo largo, escritos al revés.
% La primera vez que el destino aparece, esos caminos son los más cortos.
busqueda_anchura(Nivel, Visitados, Destino, Cadena) :-
    llegadas(Nivel, Destino, Llegadas),
    (   Llegadas = [_|_]
    ->  entregar(Llegadas, Camino),
        invertir(Camino, Cadena)
    ;   extender_nivel(Nivel, Visitados, Siguiente, Visitados2),
        Siguiente \== [],
        busqueda_anchura(Siguiente, Visitados2, Destino, Cadena)
    ).

llegadas([], _, []).
llegadas([Camino|Caminos], Destino, Llegadas) :-
    Camino = [Actual|_],
    (   Actual == Destino
    ->  Llegadas = [Camino|Resto]
    ;   Llegadas = Resto
    ),
    llegadas(Caminos, Destino, Resto).

entregar([Camino|_], Camino).
entregar([_|Caminos], Camino) :-
    entregar(Caminos, Camino).

extender_nivel([], Visitados, [], Visitados).
extender_nivel([Camino|Caminos], Visitados, Siguiente, VisitadosFinal) :-
    Camino = [Actual|_],
    vecinos_nuevos(Actual, Visitados, Vecinos),
    anteponer(Vecinos, Camino, Nuevos),
    anotar(Vecinos, Visitados, Visitados2),
    extender_nivel(Caminos, Visitados2, Resto, VisitadosFinal),
    anexar(Nuevos, Resto, Siguiente).

vecinos_nuevos(Actual, Visitados, Vecinos) :-
    findall(Vecino, vecino_nuevo(Actual, Visitados, Vecino), Lista),
    sort(Lista, Vecinos).

vecino_nuevo(Actual, Visitados, Vecino) :-
    compatibles(Actual, Vecino),
    \+ contiene(Vecino, Visitados).

anteponer([], _, []).
anteponer([Vecino|Vecinos], Camino, [[Vecino|Camino]|Resto]) :-
    anteponer(Vecinos, Camino, Resto).

anotar([], Visitados, Visitados).
anotar([Nombre|Resto], Visitados, Final) :-
    anotar(Resto, [Nombre|Visitados], Final).

contiene(Nombre, [Nombre|_]).
contiene(Nombre, [_|Resto]) :-
    contiene(Nombre, Resto).

anexar([], Lista, Lista).
anexar([Cabeza|Resto], Lista, [Cabeza|Resultado]) :-
    anexar(Resto, Lista, Resultado).

invertir(Camino, Cadena) :-
    invertir(Camino, [], Cadena).

invertir([], Acumulado, Acumulado).
invertir([Cabeza|Resto], Acumulado, Cadena) :-
    invertir(Resto, [Cabeza|Acumulado], Cadena).

% findall reúne cada error y sort/2 los ordena sin repetir el mismo término.
% La negación va después de un nombre ya sacado de un hecho: si el nombre
% estuviera libre, \+ se cumpliría o fallaría por un caso cualquiera.
errores_mazo(Errores) :-
    findall(Error, error_mazo(Error), Lista),
    sort(Lista, Errores).

mazo_valido :-
    errores_mazo([]).

error_mazo(copias_invalidas(Nombre, Copias)) :-
    en_mazo(Nombre, Copias),
    \+ copias_validas(Copias).

error_mazo(repetida_en_mazo(Nombre)) :-
    en_mazo(Nombre, _),
    findall(1, en_mazo(Nombre, _), Hechos),
    length(Hechos, Total),
    Total >= 2.

error_mazo(desconocida(Nombre)) :-
    carta_usada(Nombre),
    \+ en_catalogo(Nombre).

error_mazo(mano_no_mostro(Nombre)) :-
    en_mano(Nombre),
    conjuro(Nombre),
    \+ mostro(Nombre, _, _, _).

error_mazo(duplicada(Nombre)) :-
    en_catalogo(Nombre),
    findall(1, definicion_catalogo(Nombre), Definiciones),
    length(Definiciones, Total),
    Total >= 2.

error_mazo(nivel_invalido(Nombre, Nivel)) :-
    mostro(Nombre, Nivel, _, _),
    \+ nivel_valido(Nivel).

error_mazo(poder_invalido(Nombre, Poder)) :-
    mostro(Nombre, _, _, Poder),
    \+ poder_valido(Poder).

error_mazo(atributo_invalido(Nombre, Atributo)) :-
    mostro(Nombre, _, Atributo, _),
    \+ atributo_valido(Atributo).

copias_validas(Copias) :-
    integer(Copias),
    Copias >= 1,
    Copias =< 3.

nivel_valido(Nivel) :-
    integer(Nivel),
    Nivel >= 1,
    Nivel =< 12.

poder_valido(Poder) :-
    integer(Poder),
    Poder >= 0,
    Poder mod 50 =:= 0.

atributo_valido(agua).
atributo_valido(fuego).
atributo_valido(viento).
atributo_valido(tierra).
atributo_valido(luz).
atributo_valido(oscuridad).
atributo_valido(divino).

en_catalogo(Nombre) :-
    definicion_catalogo(Nombre).

definicion_catalogo(Nombre) :-
    mostro(Nombre, _, _, _).
definicion_catalogo(Nombre) :-
    conjuro(Nombre).

carta_usada(Nombre) :-
    en_mazo(Nombre, _).
carta_usada(Nombre) :-
    en_mano(Nombre).

% Hechos Prolog, uno por línea, en el orden de la base actual.
guardar_mazo(Archivo) :-
    setup_call_cleanup(
        open(Archivo, write, Stream, [encoding(utf8)]),
        escribir_base(Stream),
        close(Stream)
    ).

escribir_base(Stream) :-
    forall(mostro(Nombre, Nivel, Atributo, Poder),
           format(Stream, '~q.~n', [mostro(Nombre, Nivel, Atributo, Poder)])),
    forall(conjuro(Nombre),
           format(Stream, '~q.~n', [conjuro(Nombre)])),
    forall(en_mazo(Nombre, Copias),
           format(Stream, '~q.~n', [en_mazo(Nombre, Copias)])),
    forall(en_mano(Nombre),
           format(Stream, '~q.~n', [en_mano(Nombre)])).
