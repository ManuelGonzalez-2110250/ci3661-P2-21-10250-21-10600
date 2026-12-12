Se utilizó la IA para generar un esquema base en el que trabajar mundo_chiquito.pl en los puntos 3.1, 3.2 y 3.2
Se utilizó para corregir posibles errores a la hora de escribir predicados.

Un ejemplo de una propuesta de la IA que fue rechazada fue una descición relacion a como se procesaba "M" en "puentes/3".
La IA consideró que M ha de verificarse si estaba en el mazo, no pudiendo reutilizar "terna/3" en su lugar creando una función
auxiliar para poder verificar la condición que creia correcta. Por consistencia se tomó la descición de ignorar la recomendación
de la IA y se consideró como "falso positivo" de la búsqueda de errores, por lo que se dejó con la solución de reusar "terna/3" en
"puentes/3".
