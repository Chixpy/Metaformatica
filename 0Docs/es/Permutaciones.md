# Generación de Permutaciones

Las permutaciones son cada uno de los ordenes distintos que puede tener una
lista de elemtentos. Si se tiene una lista `[a, b, c]`, ordenarlos de la forma
`[c, a, b]` sería una permutación de la misma.

Si no se quiere mover los elementos como tal, es costoso hacerlo o,
para algunos algoritmos, los datos no son comparables; puede usarse una lista
auxiliar que contenga en que orden usar los elementos. Es decir, inicialmente
sería `[1, 2, 3, ...]` y se realizan permutaciones sobre esta lista auxiliar
que indica el orden que se deben recorre los elementos de la lista principal.

Dependiendo del uso que quiera hacer puede interesar distintos métodos.

También puede ser interesante tener en cuenta que algunas permutaciones sean
equivalentes para el propósito que se quieren obtener:

- **Inversa**: Si `[a, b, c]` es equivalente a `[c, b, a]`.
- **Cíclica**: Si `[a, b, c]` es equivalente a `[b, c, a]` y `[c, a, b]`

Este concepto es usado para conocer la solución a diversos problemas como
por ejemplo el Problema del Viajante (_Traveler Salesperson Problem_) o
barajear naipes.

> ATENCIÓN: Un detalle a tener en cuenta es que hay que valorar si en el
> procesamiento de una permutación la modificación de un valor o característica
> de un dato invalida los procesamientos de las permutaciones anteriores.

## Obtener permutaciones simples

Si el objetivo es obtener un número concreto de permutaciones, hay varios
métodos con las que se pueden conseguir.

Sin embargo, no tienen la intención ni finalidad de obtener todas las
permutaciones posibles ni evitar permutaciones repetidas.

La forma de saber cuando han aparecido todas las permutaciones posibles o si
son repetidas (que cada vez será más dificil que aparezcan) sería guardando
otra lista con las permutaciones ya aparecidas. Conllevando consigo la
necesidad de comprobar además si ha sucedido esta repetición o si ya han salido
`N!` permutaciones distintas.

### Intercambio (aleatorio) de elementos

La forma más simple de obtener una permutación es intercambiar la posicion de
dos (o más) elementos de la lista propiamente.

Para obtener distintas permutaciones se pueden hacer que los elementos a
intercambiar sean elegidos de forma aleatoria cada vez.

Esta forma puede ser útil para obtener un pequeño número de permutaciones que
no varíen excesivamente del orden inicial.

### Reordenación total de los elementos

En vez de intercambiar elementos, se puede "barajear" toda la lista al menos
una vez. Consiste en crear una lista nueva donde se van añadiendo
elementos de forma aleatoria de la lista inicial y en ésta se eliminan según
se van añadiendo.

Es bastante común ver implementada **una variante poco eficiente** que consiste
en generar un número aleatorio, comprobar si no está en la lista y añadirlo,
repitiendo hasta que se obtiene el número de elementos deseado. Como ya se ha
dicho, añadir los últimos elementos es cada vez más costoso hasta que salgan
aleatorimanete los que falten.

De esta forma obtenemos una permutación que muy posiblemente varíe
drásticamente respecto al orden inicial, por ejemplo mezclar naipes,
ya que con el intercambio de elementos debería realizarse multiples veces.

## Métodos para obtener todas permutaciones

En otras ocasiones el interés consiste en obtener todas las permutaciones
posibles sin repetición y con una condición de parada, para aplicarlos 
como fuerza bruta. Para ello es necesario que los elementos sean comparables en
valor o el uso de una lista auxiliar con orden de los índices.

Hacerlo es un problema para resolver en sí mismo, existiendo algoritmos con
diferentes caracteristicas que iteran sobre la permutacion anterior
devuelven una nueva permutacion para operar con ella.

Aunque la eficiencia del propio método y de qué se hace con cada permutacion
influye en el tiempo de resolución, el principal problema es el número de
permutaciones en sí, ya que aumenta factorialmente con el número de elementos
(`N!`).

Dependiendo de la potencia de procesado, listas con 10~13 elementos estarían
en el límite de tiempo que una vaca estaría dispuesta a esperar. Con más de 25
ni el universo esperará antes de autodestruirse.

> NOTA: El estado inicial debe ser procesado antes comenzar la iteración de
> la lista puesto que estos devuelven el siguiente estado.

### Optimizaciones

Antes de los propios métodos se pueden anticipar una serie de optimizaciones
dependiendo de la naturaleza del problema que se quiere resolver.

#### Permutaciones cíclicas

Si para el objetivo que necesitamos las permutaciones ciclicas son
equivalentes, se puede optimizar directamente dejando un elemento en una
posición fija y permutando las demás. Reduciendo el número de permutaciones
necesarias a `(N-1)!`.

#### Permutaciones inversas

Para las permutaciones inversas se puede comprobar si el primer elemento
tiene menor valor que el último (`OrderList[0] < OrderList[High(OrderList)]`)
para realizar los cálculos que deseemos. Sin embargo, aunque optimiza el
no realizar cálculos innecesarios sobre las inversas, el problema real reside
en que las permutaciones son generadas de todas formas.

Con los algoritmos que producen una secuencia Lexicográfica de permutaciones,
se puede optimizar que las permutaciones inversas no se produzcan. Los
Algoritmos Lexicográgicos además de generar todas las permitaciones lo realizan
de tal forma que los generan ordenados de menor a mayor (se entiende mejor
pensando en que los elementos son letras y las "palabras" que forman las
permutaciones se generan en orden alfabético).

Con este tipo de algorithmos se puede dar por terminado cuando se han generado
la mitad de las permutaciones ya que la segunda mitad de las mismas son las
inversas de la primera mitad (aunque sin un orden concreto). Esto permite
reducir el número de permutaciones a la mitad `N! / 2` (y combinable con la
optimizacion de las permutaciones cíclicas haciendo que sean `(N - 1)! / 2`).

> TODO: Buscar si es necesario contar el número de permutaciones o se
> se puede definir una regla que permita decidirlo:
> ¿`OrderList[0] > (N / 2)` para parar? Pero creo que genera permutaciones
> de más si N es impar.

### Algoritmo de Heap (Heap's Algorithm)

Es el estándar de mayor rendimiento para la generación pura de permutaciones.
Genera cada nueva permutación realizando **un único intercambio** entre dos
elementos por iteración.

Al minimizar las escrituras en memoria, es considerablemente más rápido. Su
única desventaja es que el orden generado no es lexicográfico ni intuitivo para
el análisis humano.

> TODO: Buscar el funcionamiento del algoritmo..

### Algoritmo de Steinhaus-Johnson-Trotter

Genera las permutaciones intercambiando exclusivamente elementos adyacentes
(vecinos). También es altamente eficiente en swaps, pero requiere mantener una
estructura de datos paralela para rastrear la "dirección" de movimiento de cada
elemento.

> TODO: Buscar el funcionamiento del algoritmo.

### Algoritmo Léxicográfico de Narayana Pandita

Este algoritmo asegura que el orden en el que se generan las permutaciones es de menor a mayor. Fue creado por en indio Narayana Pandita en el siglo XIV.

Es fácilmente programable y en cada iteración con la lista (que debe comenzar
ordenada de menor a mayor valor):

1. **Encontrar el pivote** `i`: Se busca el **último** par de posiciones
  contiguas de izquierda a derecha tal que `OrderList[i] < OrderList[i+1]`. Se
  conserva el valor de esta posición `i`.

2. **Condición de parada**: Si no se encuentra ninguna posición `i` que cumpla
  la condición anterior (es decir, la lista está ordenada de forma totalmente
  descendente), significa que el algoritmo ya ha terminado de recorrer todas
  las permutaciones posibles. Aquí se puede indicar tal condición o devolver
  el orden inicial ordenado de menor a mayor (que sería invertir la lista en
  su totalidad y sería valida también para casos con valores repetidos o
  no secuenciales)

3. **Encontrar el sucesor** `j`: Se busca la **última** posición (empezando
  desde el final hacia el principio) cuyo valor sea mayor que el de la posición
  `i`. Es decir, que cumpla `OrderList[i] < OrderList[j]`, conservando la
  posición `j`. *Nota: Está garantizado por el paso 1 que al menos la posición*
  `i + 1` *cumple esta condición*.

4. **Intercambio**: Se intercambian los valores almacenados en las posiciones
  `i` y `j` dentro de `OrderList`.

5. **Inversión del sufijo**: Se invierte completamente el orden de los
  elementos de la lista a partir de la posición `i + 1` hasta el final.

Tras estas operaciones, `OrderList` contiene el orden exacto de la siguiente
permutación.

Con este algoritmo se pueden optimizar las permutaciones inversa.

## Algoritmos a problemas específicos

Aparte de los algoritmos que generan permutaciones, la naturaleza del problema
que se quiere resolver puede que permita aplicar otro algoritmo que lo resuelve
de forma mas eficiente sin tener que aplicar la fuerza bruta de generar todas
las permutaciones posibles de los elementos.

Su posible aplicación en otros problemas dependerá de la naturaleza del
problema a resolver y la naturaleza del problema para el que fue creado el
algoritmo.

### Problema del Viajante (_Travel Salesperson Problem_)

Para el Problema del Viajante real, la fuerza bruta pura deja de ser viable en
un ordenador doméstico a partir de las 13 o 14 ciudades. Para resolver este
problema exacto en grupos de hasta 30 ciudades se abandona la generación de
permutaciones y se utiliza el **Algoritmo de Held-Karp**, basado en
programación dinámica, que guarda las sub-rutas ya calculadas en memoria para
no volver a sumarlas. Su complejidad espacial es brutal, pero reduce el tiempo
temporal a `O(N^2 2^N)`.

> TODO: Buscar el funcionamiento de forma general, aunque no es necesario
> detallar el algoritmo en profundidad.

### Heurística, Genética e I.A.

Pues como en todo lo demás campos de programación, se puede entrar en el mundo
de "El programador no sabe lo que pasa, pero el resultado es _suficientemente
bueno_". Estos métodos se pueden usar para obtener resultados satisfactorios
en un tiempo mínimo aunque no sean totalmente perfectos.
