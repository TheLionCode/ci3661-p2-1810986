# Mundo Chiquito

Consulta de mazos para el conjuro Mundo Chiquito, CI-3661.

Gabriel Carballo, carnet 1810986

## Correr

Con SWI-Prolog 9, desde la raíz del repositorio:

```bash
swipl
```

```prolog
?- consult(mundo_chiquito).
?- cargar_mazo('mazos/mitakihara.pl').
?- mundo_chiquito.
```

El mazo propio está en `mazos/basket.pl`. `consult` hace falta en esa sesión; si no, `cargar_mazo` no existe:

```prolog
?- consult(mundo_chiquito).
?- cargar_mazo('mazos/basket.pl').
?- mundo_chiquito.
```

`cargar_mazo(Archivo)` reemplaza el catálogo, el mazo y la mano. `mundo_chiquito` imprime las jugadas, una por línea.

## Pruebas

```bash
swipl -g run_tests -t halt pruebas.pl
swipl -g run_tests -t halt pruebas_proyecto2.pl
```

`pruebas.pl` cubre la carga, las ternas, la búsqueda, la validación, la ida y vuelta de guardar y cargar, las consultas y `mazos/basket.pl`. `pruebas_proyecto2.pl` es el archivo público del material.
