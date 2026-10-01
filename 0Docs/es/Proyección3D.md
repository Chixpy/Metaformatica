# Proyecciones 3D

## Introducción a la Proyección 3D

Existen numerosas formas de representar puntos, o vértices en el espacio
tridimensional y las aristas que los unen, para conformar la malla
(*Wireframe*) de objetos 3D.

Estas formas de representación se basan en calcular cómo se proyectan los
puntos del espacio 3D sobre un plano 2D representado por la pantalla o ventana
de la aplicación. Existen otras técnicas avanzadas basadas en principios
distintos, como el trazado de rayos (*Raytracing*), radiosidad, entre otros.

### Adaptación a Coordenadas de Pantalla

Los puntos 2D resultantes de las proyecciones geométricas deben adaptarse al
sistema de coordenadas del dispositivo de salida:

1. **Desplazamiento del origen:** Se debe sumar el punto dónde se desea
  ubicar el origen de coordenadas de la escena en la pantalla $(O_x, O_y)$.
2. **Inversión del eje vertical:** En la mayoría de los entornos gráficos
  2D (como SDL), el eje $Y$ crece hacia abajo ($Y_{\text{pantalla}} \ge 0$), a
  diferencia del sistema cartesiano matemático estándar donde el eje $Y$ crece
  hacia arriba.

Si $(X', Y')$ son las coordenadas proyectadas en el plano 2D matemático, las
coordenadas finales en pantalla $(X_s, Y_s)$ se calculan como:

> $$X_s = O_x + X'$$
> $$Y_s = O_y - Y'$$

### Convención de Ejes Coordenados

Es indispensable fijar la convención de ejes que se utilizará en la
librería, ya que varía según el ámbito de aplicación:

- **Ámbito clásico de infografía:** Tradicionalmente, $X$ representa el eje
  horizontal (positivo a la derecha), $Y$ el eje vertical (positivo hacia
  arriba) y $Z$ la profundidad. Históricamente, $Z$ positivo apuntaba hacia el
  fondo de la pantalla (sistema levógiro).
- **Convención matemática y estándar moderno (Mano Derecha):** Para cumplir
  con la propiedad del producto vectorial ($\vec{i} \times \vec{j} = \vec{k}$),
  si el eje $X$ va a la derecha y el eje $Y$ hacia arriba, el eje $Z$ positivo
  debe apuntar necesariamente **hacia afuera de la pantalla (hacia la cámara)**.

Se adoptará el sistema estándar dextrógiro moderno (abandonando la convención
clásica de profundidades positivas hacia el fondo). Otra posibles opciones que
también sería compatibles con el producto vectorial son:

- Intercambiar $Y$ y $Z$ (siendo $Z$ la altura, usado en CAD y arquitectura)
- Que $Y$ crezca hacia abajo y $Z$ hacia adelante.

En resumen se usará la siguiente convención:

> $+X$: Eje horizontal hacia la derecha.
> $+Y$: Eje vertical hacia arriba.
> $+Z$: Profundidad hacia la cámara (fuera de la pantalla).

## Proyecciones Paralelas o Cilíndricas

En las proyecciones paralelas, los rayos o líneas de proyección son paralelos
entre sí. Como consecuencia, las líneas que son paralelas en el espacio 3D se
mantienen estrictamente paralelas en la proyección 2D.

No aplican una corrección de perspectiva realista para simular la lejanía (los
objetos no disminuyen su tamaño con la distancia), pero son fundamentales para
conocer dimensiones, proporciones y mantener escalas exactas de los objetos.

### Proyecciones Ortogonales o Rectangulares

Son aquellas donde los rayos de proyección son perpendiculares al plano de
proyección.

#### Perspectiva Diédrica (Vistas)

Representan las vistas técnicas tradicionales. Es habitual mostrar tres de
estas vistas simultáneamente. Cada vista tiene su contrapuesta; si la
representación se limita a mallas (*Wireframe* sin eliminación de caras
ocultas), cambiar a la vista opuesta equivale simplemente a invertir un eje de
proyección.

Son las proyecciones más sencillas de computar, ya que únicamente requieren
ignorar una de las coordenadas 3D e igualar las otras dos al plano 2D:

##### Alzado (Vista Frontal y Posterior)

Se ignora la coordenada de profundidad ($Z$).

- **Frontal (Alzado):** $X' = X$ y $Y' = Y$
- **Posterior (Oculta/Invertida):** $X' = -X$ y $Y' = Y$

##### Perfil / Lateral (Vista Izquierda y Derecha)

Se ignora la coordenada horizontal ($X$) y se utiliza la profundidad ($Z$) para
proyectar sobre la horizontal de la pantalla.

- **Lateral Izquierda:** $X' = Z$ y $Y' = Y$
- **Lateral Derecha:** $X' = -Z$ y $Y' = Y$

##### Planta (Vista Superior e Inferior)

Se ignora la coordenada vertical ($Y$) y se utiliza la profundidad ($Z$) para
proyectar sobre la vertical de la pantalla.

- **Superior (Planta):** - $X' = X$ y $Y' = -Z$
- **Inferior:** $X' = X$ y $Y' = Z$

### Proyecciones Axonométricas (Axonométricas)

Los ejes 3D se representan proyectados en tres direcciones distintas dentro del
plano 2D. Es habitual que el eje vertical ($Y$) coincida verticalmente con la
proyección 2D, variando la inclinación de los otros dos ejes respecto a la
horizontal.

Se aplican factores de reducción (escalado) a los ejes en función de los
ángulos que forman entre ellos en el espacio.

> **Nota sobre el cálculo de Factores de Reducción:**
> Sean $\alpha$ el ángulo entre los ejes $Y$ y $Z$, $\beta$ entre $X$ y $Z$, y
> $\gamma$ entre $X$ y $Y$. Los coeficientes de reducción $R_x, R_y, R_z$ para
> cada eje se obtienen mediante:
>
> $$R_x = \sqrt{\frac{-\cos(\alpha)}{\cos(\beta) \cdot \cos(\gamma)}}$$
> $$R_y = \sqrt{\frac{-\cos(\beta)}{\cos(\alpha) \cdot \cos(\gamma)}}$$
> $$R_z = \sqrt{\frac{-\cos(\gamma)}{\cos(\alpha) \cdot \cos(\beta)}}$$
>
> Sin embargo, suele ser habitual usar unos coeficientes fijos aunque no se
> correspondan con los que serían matemáticamente correctos.

#### Perspectiva Isométrica (Estilo Filmation / Pixel Art)

Los tres ejes forman el mismo ángulo entre sí ($120^\circ$). Al ser simétrica,
se aplica la misma escala en todos los ejes y generalmente se utilizan las
medidas reales sin reducción.

Para una proyección isométrica estándar a $30^\circ$ sobre la horizontal:

> $$X' = (X - Z) \cdot \cos(30^\circ)$$ ($\cos(30^\circ) \approx 0.8660254$)
> $$Y' = Y + (X + Z) \cdot \sin(30^\circ)$$ ($\sin(30^\circ) = 0.5$)

#### Perspectiva Dimétrica

Dos de los ángulos entre ejes son iguales, por lo que dos de los ejes comparten
la misma escala de reducción ($R_y = 1 \neq R_x = R_z$).

Sean $\alpha_x$ y $\alpha_z$ los ángulos de inclinación de los ejes $X$ y $Z$
respecto a la horizontal:

> $$X' = X \cdot R_x \cdot \cos(\alpha_x) - Z \cdot R_z \cdot \cos(\alpha_z)$$
> $$Y' = Y - (X \cdot R_x \cdot \sin(\alpha_x) + Z \cdot R_z \cdot \sin(\alpha_z))$$

#### Perspectiva Trimétrica

Los ejes forman tres ángulos distintos entre sí, por lo que cada eje tiene su
propio factor de escala y dirección ($R_y \neq R_x \neq R_z$):

> $$X' = X \cdot R_x \cdot \cos(\alpha_x) + Y \cdot R_y \cdot \cos(\alpha_y) + Z \cdot R_z \cdot \cos(\alpha_z)$$
> $$Y' = X \cdot R_x \cdot \sin(\alpha_x) + Y \cdot R_y \cdot \sin(\alpha_y) + Z \cdot R_z \cdot \sin(\alpha_z)$$

### Proyecciones Oblicuas

Dos de los ejes proyectados forman un ángulo de $90^\circ$ entre sí,
mientras que el tercer eje se proyecta formando habitualmente un ángulo de
$45^\circ$ o $135^\circ$. Se diferencian de la perspectiva dimétrica en que
solo se aplica un factor de escala especial al eje inclinado.

#### Perspectiva Caballera

Los ejes $X$ y $Y$ forman un ángulo recto ($90^\circ$). El eje $Z$ se
proyecta inclinado con un ángulo $\alpha$ y un factor de reducción
$R_z = \tan^{-1}(\alpha)$.

Para un ángulo estándar de $45^\circ$ ($\sin(45^\circ) = \cos(45^\circ) = \frac{\sqrt{2}}{2} \approx 0.707106781$):

- **Teórico:** $R_z = 0.618$.
- **Práctico / Clásico:** Se suele utilizar $R_z = 0.5$ por simplicidad de cálculo.

Ecuaciones de proyección:

> $$X' = X + Z \cdot R_z \cdot \cos(\alpha)$$
> $$Y' = Y + Z \cdot R_z \cdot \sin(\alpha)$$

#### Perspectiva Militar

En esta perspectiva se utiliza el eje $Y$ como altura. Los ejes $X$ y $Z$
forman un ángulo de $90^\circ$ entre sí en el plano proyectado, pero están
rotados $45^\circ$ respecto a la horizontal.

**Factores de escala:** $R_x = R_z = 1$, mientras que para el eje vertical se
utiliza un factor $R_y = 0.5$ para evitar el solapamiento excesivo de la
altura.

Sean $\alpha_x$ y $\alpha_z$ las inclinaciones de los ejes $X$ y $Z$ respecto
a la horizontal:

> $$X' = X \cdot R_x \cdot \cos(\alpha_x) + Z \cdot R_z \cdot \cos(\alpha_z)$$
> $$Y' = Y \cdot R_y + X \cdot R_x \cdot \sin(\alpha_x) + Z \cdot R_z \cdot \sin(\alpha_z)$$

## Proyecciones Cónicas o Centrales (Perspectiva 3D Realista)

Representan la escena de una forma más fiel a la realidad visual humana,
haciendo que las líneas paralelas converjan en **puntos de fuga** a medida
que se alejan.

El dibujo técnico tradicional distingue tres métodos según los puntos de
fuga utilizados:

1. **Perspectiva Frontal (1 punto de fuga):** El eje de profundidad ($Z$)
  converge en un punto de fuga, mientras que los ejes $X$ y $Y$ mantienen el
  paralelismo.
2. **Perspectiva Oblicua (2 puntos de fuga):** Los ejes horizontal ($X$) y de
  profundidad ($Z$) convergen hacia dos puntos de fuga en el horizonte,
  mientras que el eje vertical ($Y$) se mantiene paralelo.
3. **Perspectiva Aérea (3 puntos de fuga):** Cada uno de los tres ejes
  ($X, Y, Z$) converge en su propio punto de fuga.

### Cálculo Computacional de la Perspectiva

A diferencia del dibujo técnico manual (donde los puntos de fuga se fijan
previamente en la lámina), en computación gráfica la "aparición" de los
puntos de fuga es una consecuencia matemática de la posición y orientación
de la cámara.

La forma básica para proyectar un punto tridimensional $(X, Y, Z)$ mediante
división de perspectiva consiste en dividir las coordenadas $X$ e $Y$ entre
la profundidad $Z$.

Dado que en la convención elegida el eje $+Z$ apunta hacia la cámara (hacia
afuera), los objetos visibles delante de la cámara tienen coordenadas $Z$
negativas ($Z < 0$). Por ello, se divide entre $-Z$ para mantener la
orientación correcta:

> $$X' = \frac{X}{-Z}$$
> $$Y' = \frac{Y}{-Z}$$

### Distancia Focal (*Focal Length*)

Para dotar de mayor realismo a la representación cónica, se introduce el
concepto de **Distancia Focal** ($f$). Formalmente, representa la distancia
física entre el centro óptico de la cámara y el plano de proyección (o la
distancia del observador a la pantalla).

Matemáticamente, actúa como un factor de escala que multiplica la
proyección cónica básica del punto:

> $$X' = \frac{X \cdot f}{-Z}$$
> $$Y' = \frac{Y \cdot f}{-Z}$$

Como resultado directo, la distancia focal representa el **tamaño en
píxeles** de un segmento de una unidad de longitud situado a una unidad de
distancia de la cámara.

Aunque la distancia focal podría ser diferente para cada eje ($f_x, f_y$), si
se asume una relación de aspecto de píxel (*Pixel Aspect Ratio*, PAR) de 1:1
(píxeles cuadrados), ambas distancias focales coinciden ($f_x = f_y = f$).

### Ángulo o Campo de Visión (*Field of View*, FOV)

Dado que definir la distancia focal en píxeles resulta poco intuitivo, suele
utilizarse el **Ángulo o Campo de Visión** ($\text{FOV}$) para calcularla.
Representa la apertura angular (en grados) de la escena que abarca la
proyección o que "ve" la cámara.

La relación matemática entre la distancia focal $f$ y el campo de visión
$\text{FOV}$ es:

> $$f = \frac{\text{Tamaño}}{2 \cdot \tan\left(\frac{$\text{FOV}$}{2}\right)}$$

Donde $\text{Tamaño}$ corresponde al ancho (*Width*) o al alto (*Height*) de
la ventana para calcular $f_x$ o $f_y$ respectivamente.

#### Selección del FOV (Horizontal vs. Vertical)

- **Perspectiva histórica:** Tradicionalmente se definía un FOV horizontal
  debido al predominio de pantallas con relación de aspecto fija de 4:3.
- **Estándar moderno:** Como las pantallas actuales presentan multitud de
  formatos ultrapanorámicos (*Widescreen*), es preferible fijar la distancia
  focal respecto a un **FOV vertical** (habitualmente entre $50^\circ$ y
  $60^\circ$), adaptando el FOV horizontal dinámicamente según la resolución
  y el *aspect ratio* de la pantalla.

### Resumen Práctico de Constantes (FOV Vertical)

Simplificando los cálculos para un FOV vertical fijo respecto a la altura de
la ventana ($\text{AlturaVentana}$):

- **Para FOV vertical = $50^\circ$:**
  $f = \frac{\text{AlturaVentana}}{2 \cdot \tan(25^\circ)} \approx \text{AlturaVentana} \cdot 1.07225346$
- **Para FOV vertical = $60^\circ$:**
  $f = \frac{\text{AlturaVentana}}{2 \cdot \tan(30^\circ)} = \frac{\text{AlturaVentana}}{2 \cdot \frac{1}{\sqrt{3}}} \approx \text{AlturaVentana} \cdot 0.866025404$
- **Aproximación $1:1$ (FOV vertical $\approx 53.13^\circ$):**
  $f \approx \text{AlturaVentana}$
