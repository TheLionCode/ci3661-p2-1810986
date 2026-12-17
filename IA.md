# Uso de IA

Para mirar el predicado sin salir del editor usé Codeium en Visual Studio Code. Le pedía que releyera lo que ya estaba escrito en el archivo abierto: un corte, un recorrido de lista o una cláusula que no me cuadraba con el caso que estaba probando.

Gemini, en la página web, lo usé con bloques cortos para consultar que fallaba o el predicado suelto, no el proyecto armado.

Donde más me apoyé fue en las ternas, en el armado de `errores_mazo` y en la gramática de `leer_consulta`. El mazo `mazos/basket.pl`, las pruebas y estos textos los cerré con el mismo criterio, sin dejarlos en la respuesta del chat.

En un intento Gemini propuso no escribir la DCG. La idea era reescribir la frase a mano: «mayor que» pasaba a `>`, «menor que» a `<`, y el texto resultante entraba en `term_to_atom/2` para obtener el término. Quedaba más corto que partir en tokens y llamar a `phrase`. Lo rechace puesto que el enunciado exige una DCG propia y deja fuera `term_to_atom`, las expresiones regulares, `dcg/basics` y `dcg/high_order`. Ese atajo tampoco respeta la precedencia: en «nivel 1 o nivel 2 y atributo luz» el `y` entra dentro del segundo lado del `o`, y un `term_to_atom` de la frase no arma ese paréntesis. `leer_consulta` se quedó en la lista de tokens y en la gramática de `consulta//1`.
