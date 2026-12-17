# Decisiones de diseño

Gabriel Carballo, carnet 1810986.

## D1. Cómo `mundo_chiquito` no repite ternas y cómo entran las copias

`terna/3` puede probar la misma jugada más de una vez: dos `mostro/4` con el mismo nombre, dos `en_mazo/2`, o más de un éxito de `compatibles/2`. Imprimir ahí repetiría la línea y no quedaría en orden lexicográfico. `setof` borraría repetidos, pero falla si no hay ninguna jugada.

`mundo_chiquito/0` junta las líneas con `findall` y les pasa `sort/2`, que quita la repetida y las ordena. El duplicado aparece en esa lista y desaparece en el `sort/2`. El buscado sale de `en_el_mazo/1` (`Copias >= 1` y un `mostro/4`): por eso `terna(kyubey, mami, kyubey)` existe solo mientras kyubey está en el mazo. Un conjuro no entra. Una copia en cero tampoco.

## D2. Cómo `errores_mazo` junta todos los errores

`mazos/invalido_validacion.pl` trae nueve errores juntos. Parar en el primero, o usar un `setof` por grupo, deja fuera el resto o obliga a tratar cada lista vacía. `errores_mazo/1` es un `findall` de `error_mazo/1` y un `sort/2`. El generador emite `repetida_en_mazo/1` y `duplicada/1` una vez por hecho; `sort/2` deja un solo término.

Cada cláusula liga el nombre, el nivel, el atributo o el poder en un hecho y solo después niega. Así `\+ en_catalogo(Nombre)` es segura. Si `Nombre` estuviera libre, la negación fallaría en cuanto haya una carta, o tendría éxito una vez con la variable suelta si el catálogo estuviera vacío. Un corte tras el primer error perdería los otros ocho. `mazo_valido/0` es `errores_mazo([])`.

## D3. Precedencia de `no`, `y` y `o` en la DCG

`leer_consulta/2` debe devolver el término de `cartas/2`. `no` liga más que `y`, y `y` más que `o`: «nivel 1 o nivel 2 y atributo luz» es `nivel = 1 o (nivel = 2 y atributo = luz)`. Pedir paréntesis en el texto no hace falta. Una regla recursiva por la izquierda no consume tokens y `phrase/2` no termina.

Quedaron `op(900, fy, no)`, `op(950, xfy, y)` y `op(960, xfy, o)`. `disyuncion` llama a `conjuncion`, esta a `negacion`, y `negacion` es el prefijo o una comparación. `resto_o` y `resto_y` consumen la palabra y vuelven a llamarse por la derecha, así que «a o b o c» queda `a o (b o c)`. Escrita como `disyuncion --> disyuncion, [o], conjuncion`, la recursión no avanza y no termina.

## D4. Los cortes

Opcional. Los cortes están comentados como verdes: ninguno descarta una solución que todavía sirva. El de `cadena_minima(X, X, [X])` fija el camino a sí mismo; la otra cláusula pide `X \== Y`. En la DCG el corte va después de `o`, `y`, `no`, «mayor que», «menor que» o un número, para no releer ese token. En `pruebas.pl`, los de `ultima/2` y `cadena_valida/1` cierran una revisión que ya terminó.

Se podrían cambiar por un condicional. Sin ellos, `phrase/2` dejaría el punto de elección y la prueba de la cadena trivial no sería determinista. No hay cortes rojos.

## D5. La frontera de la búsqueda en anchura

Opcional. `cadena_minima/3` recorre el catálogo. `compatibles/2` es simétrico, así que hay ciclos: una frontera sin visitados no termina. Guardar solo el nodo y un predecesor, o buscar en profundidad con cota, también servía.

`busqueda_anchura/4` lleva caminos del mismo largo, escritos al revés, y anota el nombre en `Visitados` al entrar a la frontera. El primer nivel que contiene el destino es un mínimo; el nivel siguiente sería más largo. Si ese nivel sale vacío, no hay camino. Cada mostro entra a lo sumo una vez y el catálogo es finito, así que la búsqueda termina. De kyubey a walpurgis el largo es 4. `[X]` no pasa por la frontera.

## D6. Cómo se evalúa una condición

Opcional. `cartas/2` recibe `=`, `\=`, `<`, `>`, `=<`, `>=`, `y`, `o` y `no`. Una cláusula por operador repite el mismo cruce. Fallar o lanzar un error en `atributo > luz` también era posible.

`cumple/4` despega el término con `=../2` y, si el functor es uno de los seis, ejecuta la comparación con `call/1`. `y` y `o` tienen su cláusula antes. `atributo > luz` no se rechaza: Prolog compara los átomos y la consulta tiene éxito o falla, sin error. Otro operador no pasa de `operador_comparacion/1`.
