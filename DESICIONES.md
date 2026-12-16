## ¿Cómo garantizan que mundo_chiquito no repita ternas y respete las copias? ¿Dónde aparecen los duplicados si no se hace nada?
Se necesita que Mundo Chiquito encuentre todas las combinaciones entre  las ternas <carta, Puente, Objetivo>.
Se Consideró al principio realizar un DFS almacenando los valores y luego un sort/2. pero se decantó por la opción
actual, siendo un findall con sort.
Mundo Chiquito verifica todas las posibilidades mediante findall, se garantiza que no repita ternas meidnate sort.
sort por definición no solo ordena, si no que la lista resultante no posee copias.
Si no se hiciese sort, los duplicados aparecerían en el orden en el que son encontrados.
Como consecuencia directa de esta desición se pierde control que se podría tener sobre el bucle, de usar DFS

## ¿Cómo reúne errores_mazo todos los errores? ¿Qué papel juegan findall y la negación, y en qué casos la negación sería insegura?
Se necesita que errores_mazo no solo enceuntre todos los errores, si no también, que los ordene. Dado que sort/2 es obligatorio, 
La decision estaba entre considerar predicados de error o negar la verificación positiva para encontrar el error. Se decantó por 
conseguir el estado de error.
Se reunen mediante findall a detectarerror. Cada predicado de detectarerror se dedica a buscar un error en concreto, si no hay errores la lista está vacía.
La negación solo toma lugar dentro de detectarerror para ver si una carta no existe o para comprobar si no es un "integer". La negación sería insegura si no se instanciace primero la variable (EJ: usar Mostro(N , _) para saber quien es N) o cuando se usan variables no vinculadas.
Como consecuencia el código puede verse menos legible al no funcionar mediante predicados individuales, si no estados de detectarerror. 

## La DCG de las consultas: ¿cómo obtienen la precedencia correcta de no, y, o? ¿Qué pasa con la recursión por la izquierda?
El predicado `leer_consulta/2` debe traducir consultas escritas en español a términos compuestos de Prolog utilizando una DCG (*Definite Clause Grammar*), sin emplear `term_to_atom` ni expresiones regulares. Las condiciones pueden combinarse con `no`, `y` y `o` sin paréntesis, por lo que la gramática debe respetar estrictamente la precedencia de los operadores declarados (`op(900, fy, no)`, `op(950, xfy, y)`, `op(960, xfy, o)`), donde `no` liga más fuerte que `y`, e `y` liga más fuerte que `o`.

### Opciones consideradas
1. **Gramática plana con operadores infijos directos** (por ejemplo, `cond(C1 o C2) --> cond(C1), [o], cond(C2)`): resulta ambigua y provoca recursión por la izquierda, haciendo que el motor de Prolog entre en un ciclo infinito antes de consumir tokens.
2. **Estratificación por niveles de precedencia con recursión por la derecha**: dividir el análisis de condiciones en no terminales jerárquicos (`cond` → `cond_o` → `cond_y` → `cond_no` → `simple`) donde cada nivel delega en el operador de mayor precedencia y recursa hacia la derecha.

### Decisión
Se implementó la **estratificación por niveles de precedencia con recursión por la derecha** en `cond//1`:

- **Precedencia correcta (`no` > `y` > `o`):** Se ordenaron las reglas de menor a mayor prioridad. `cond_o//1` invoca primero a `cond_y//1`, `cond_y//1` invoca a `cond_no//1`, y `cond_no//1` consume el prefijo `[no]` antes de bajar a `simple//1`. Al quedar `no` en el nivel más profundo y `o` en el más superficial, el árbol sintáctico resultante agrupa primero `no`, luego `y` y por último `o` (por ejemplo, `nivel mayor que 5 y no atributo oscuridad` produce `nivel > 5 y no atributo = oscuridad`).
- **Manejo de la recursión por la izquierda:** Como Prolog traduce cada regla DCG a cláusulas que se evalúan de izquierda a derecha en profundidad, una regla recursiva por la izquierda llamaría a sí misma sin haber consumido ningún token de la lista de entrada, colgándose indefinidamente. Para evitarlo, en las reglas binarias (`cond_o(C1 o C2) --> cond_y(C1), [o], cond_o(C2)` y `cond_y(C1 y C2) --> cond_no(C1), [y], cond_y(C2)`) el no terminal de mayor precedencia aparece a la izquierda (consumiendo tokens antes de recursar) y la llamada recursiva se coloca a la derecha, coincidiendo además con la asociatividad `xfy` de `y` y `o`.

### Consecuencias
- **Positivas:** El análisis siempre termina incluso ante entradas mal formadas, no hay ambigüedad gramatical y el término producido por `phrase(consulta(Consulta), Tokens)` es directamente compatible con `cartas/2`.
- **Negativas / Trade-offs:** Las cláusulas de respaldo en cada nivel (`cond_o(C) --> cond_y(C)`, `cond_y(C) --> cond_no(C)`) dejan puntos de elección abiertos durante el backtracking, lo cual se resolvió envolviendo la llamada en `once(phrase(consulta(Consulta), Tokens))` dentro de `leer_consulta/2` para garantizar determinismo.
