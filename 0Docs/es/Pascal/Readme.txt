== == == == == == Programación en Pascal == == == == == ==

Documentos donde  quiero plasmar pensamientos,  ideas, notas,  trucos sobre  la
programación en Pascal, más específicamente  con //Free Pascal Compiler//,  que
he ido apuntando como recuerdo.

Están  en un  formato  mezcla entre  //MarkDown//  y //Org-Mode//  con  algunas
modificaciones   mías,   por   eso    tienen   extensión   //.txt//   por    el
momento^^#^^{{Un formato //LML// sin nada que lo renderice o lo transforme  en
otro más conocido, como //HTML//, no deja de ser un //.txt// normal.}}.

== == == == == Glosario == == == == ==

En estos documentos no se pretende  ser estrictamente técnicos y por tanto  los
términos  usados  no  serán  totalmente rigurosos.  De  forma  general  y  para
simplificar:

:: //Array//
:= Aunque en  español  existe //Arreglo//,  //Vector//,  //Matriz// se  usa  el
  nombre del tipo  de dato o,  si se  habla de forma  genérica, este tipo  está
  incluido dentro del concepto de //Lista//.

:: Bloque
:= Técnicamente es  una parte  de un declaración  o sentencia  más grande.  Por
  ejemplo: el bloque  ``else`` de un  ``if``; o el  bloque ``else`` del  bloque
  ``except``  de una  sentecia  ``try``. Aquí  puede  que  nos refiramos  a  la
  sentencia completa en si misma o un ``begin..end``.

:: Clase
:= Se usará de forma genérica, pudiendo extrapolarse el contexto a otros  tipos
  que  posean   características  iguales   o  similares,   aunque  tengan   sus
  particularidades.

:: Lista
:= Cualquier   tipo  de   variable   que   contenga   un  conjunto   de   datos
  independientemente  de  la implementación  (//array//  estático  o  dinámico,
  clase, registros enlazados mediante punteros) o su tipo (normal, pila, cola).

:: Método
:= Se  usará  de  forma   genérica  para  cualquier  "Procedimiento,   Función,
  //Constructor//, //Destructor//, Sobrecarga de operador y/o Variable de  Tipo
  //Procedural//  que  puede  ser independiente;  o  perteneciente  una  clase,
  objeto, //record// avanzado,  //type helper//  o clase //Objetive  Pascal//";
  en vez de su significado específico dentro de las clases.

:: Objeto
:= Variable cuyo tipo  es una  clase, no necesariamente  instanciada o  creada.
  Aunque FPC tiene un tipo de  datos ``object`` raramente se hará referencia  a
  este tipo como tal.

:: Propiedad de una clase
:= Dentro de una clase, se refiere habitualmente tanto a las ``property``  como
  a las variables sin métodos de lectura o escritura (//campos//). De la  misma
  forma puede que se use para los  campos de otras estructuras como pueden  ser
  //record//, //type helper//, &c.

:: //Record//
:= En español, //Registro//.  Usar el nombre  del nombre  original del tipo  de
  dato da a  entender inmediatamente a  que se está  refiriendo, el término  de
  forma general  puede  incluir además  a los  //record//  avanzados e  incluso
  //type helpers//. Cuando se usa el término //Clase// de forma genérica  puede
  incluir también este término en ese contexto si es aplicable.
