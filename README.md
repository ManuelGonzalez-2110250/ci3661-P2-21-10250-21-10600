# README
integrantes: 21-10250-y 21-10600

## Ejecución
Para ejecutar pruebas:
(Pruebas propias)
```swipl -g run_tests -t halt pruebas.pl```
(pruebas públicas)
```swipl -g run_tests -t halt pruebas_proyecto2.pl```
(cargar los datos)
```swipl [mundo_chiquito].```

## Comandos
1. Cargar y validar un mazo
?- cargar_mazo('mazos/mitakihara.pl'), mazo_valido.
true.

2. Imprimir todas las jugadas de Mundo Chiquito ordenadas
?- mundo_chiquito.

3. Consultar puentes y cadena mínima en el catálogo
?- puentes(madoka, homura, Ps).
?- cadena_minima(kyubey, walpurgis, Cadena).

4. Filtrar cartas usando operadores lógicos
?- cartas(nivel > 5 y no atributo = oscuridad, L).

5. Traducir una consulta desde español mediante la DCG
?- leer_consulta("cartas con nivel mayor que 5 y no atributo oscuridad", Q).
