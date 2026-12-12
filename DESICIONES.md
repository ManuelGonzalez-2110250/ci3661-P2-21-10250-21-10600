##¿Cómo garantizan que mundo_chiquito no repita ternas y respete las copias? ¿Dónde aparecen los duplicados si no se hace nada?
Mundo Chiquito verifica todas las posibilidades mediante findall, se garantiza que no repita ternas meidnate sort.
sort por definición no solo ordena, si no que la lista resultante no posee copias.
Si no se hiciese sort, los duplicados aparecerían en el orden en el que son encontrados.
##¿Cómo reúne errores_mazo todos los errores? ¿Qué papel juegan findall y la negación, y en qué casos la negación sería insegura?
##La DCG de las consultas: ¿cómo obtienen la precedencia correcta de no, y, o? ¿Qué pasa con la recursión por la izquierda?
