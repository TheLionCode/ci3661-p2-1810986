% Mundo Chiquito (CI-3661). Carga de mazos y jugadas del conjuro.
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
