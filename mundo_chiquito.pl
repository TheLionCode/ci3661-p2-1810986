% Mundo Chiquito (CI-3661). Carga del catálogo, el mazo y la mano.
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
