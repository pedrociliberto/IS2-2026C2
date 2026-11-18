#language: es

Característica: US 17 - Reporte histórico de likes y dislikes por contenido
  Como plataforma de Netflix
  Quiero consultar la cantidad acumulada de likes y dislikes de un contenido
  Para medir la recepción de cada título en el catálogo

  Antecedentes:
    Dado que existen los usuarios registrados "juan@mail.com", "ana@mail.com" y "pedro@mail.com"
    Y que existe la película "Inception" con identificador "PELI001"
    Y que existe el capítulo "CAP001" número 1 de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP002" número 2 de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP003" número 1 de la temporada 2 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP004" número 2 de la temporada 2 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que la miniserie "Chernobyl" con identificador "MINI001" tiene 5 capítulos, de "CAP101" a "CAP105"

  Regla: En una película, una calificación de 1 o 2 es un dislike
    @wip
    Esquema del escenario: RD1 - Solo una calificación de 1 o 2 cuenta como dislike
      Dado que "juan@mail.com" calificó el contenido "PELI001" con <puntaje>
      Cuando Netflix consulta el reporte de "PELI001"
      Entonces el reporte indica <dislikes> dislikes

      Ejemplos:
        | puntaje | dislikes |
        | 1       | 1        |
        | 2       | 1        |
        | 3       | 0        |
        | 4       | 0        |
        | 5       | 0        |
    @wip
    Escenario: RD2 - Se acumulan los dislikes de todos los usuarios
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 1
      Y que "ana@mail.com" calificó el contenido "PELI001" con 2
      Y que "pedro@mail.com" calificó el contenido "PELI001" con 5
      Cuando Netflix consulta el reporte de "PELI001"
      Entonces el reporte indica 2 dislikes
    @wip
    Escenario: RD3 - Al volver a calificar, cuenta solo la última calificación
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 1
      Y que "juan@mail.com" calificó el contenido "PELI001" con 5
      Cuando Netflix consulta el reporte de "PELI001"
      Entonces el reporte indica 0 dislikes
    @wip
    Escenario: RD4 - Un contenido sin calificaciones tiene 0 dislikes
      Cuando Netflix consulta el reporte de "PELI001"
      Entonces el reporte indica 0 dislikes

  Regla: En una serie cuenta el promedio redondeado de los capítulos de las temporadas completamente calificadas
    @wip
    Escenario: RD5 - Una temporada incompleta no cuenta
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 1
      Cuando Netflix consulta el reporte de "SERIE001"
      Entonces el reporte indica 0 dislikes
    @wip
    Escenario: RD6 - Con una temporada completa cuenta el promedio redondeado
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 1
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 3
      Cuando Netflix consulta el reporte de "SERIE001"
      Entonces el reporte indica 1 dislikes
    @wip
    Escenario: RD7 - Cuenta una temporada completa aunque no se haya calificado la anterior
      Dado que "juan@mail.com" calificó el capítulo "CAP003" de la temporada 2 con 1
      Y que "juan@mail.com" calificó el capítulo "CAP004" de la temporada 2 con 1
      Cuando Netflix consulta el reporte de "SERIE001"
      Entonces el reporte indica 1 dislikes
    @wip
    Escenario: RD8 - Los capítulos de una temporada incompleta no entran al promedio
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 2
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 2
      Y que "juan@mail.com" calificó el capítulo "CAP003" de la temporada 2 con 5
      Cuando Netflix consulta el reporte de "SERIE001"
      Entonces el reporte indica 1 dislikes
    @wip
    Escenario: RD9 - Al completar otra temporada, sus capítulos se suman al promedio
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 1
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 1
      Y que "juan@mail.com" calificó el capítulo "CAP003" de la temporada 2 con 5
      Y que "juan@mail.com" calificó el capítulo "CAP004" de la temporada 2 con 5
      Cuando Netflix consulta el reporte de "SERIE001"
      Entonces el reporte indica 0 dislikes

  Regla: En una miniserie cuenta el promedio redondeado si hay al menos el 60% de los capítulos calificados
    @wip
    Escenario: RD10 - Con el 60% de los capítulos calificados cuenta
      Dado que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 2
      Cuando Netflix consulta el reporte de "MINI001"
      Entonces el reporte indica 1 dislikes
    @wip
    Escenario: RD11 - Con menos del 60% de los capítulos calificados no cuenta
      Dado que "juan@mail.com" calificó los capítulos "CAP101" y "CAP102" con 1
      Cuando Netflix consulta el reporte de "MINI001"
      Entonces el reporte indica 0 dislikes
    @wip
    Escenario: RD12 - Con el 60% de los capítulos calificados pero promedio mayor a 2 no logra dislike
      Dado que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 3
      Cuando Netflix consulta el reporte de "MINI001"
      Entonces el reporte indica 0 dislikes

  Regla: El reporte de un contenido incluye su identificador, título, likes y dislikes
    @wip
    Escenario: RD13 - El reporte de una película incluye su identificador, título, likes y dislikes
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 1
      Cuando Netflix consulta el reporte de "PELI001"
      Entonces el reporte incluye el identificador "PELI001", el título "Inception", 0 likes y 1 dislikes
    @wip
    Escenario: RD14 - El reporte de una serie incluye su identificador, título, likes y dislikes
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 1
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 1
      Cuando Netflix consulta el reporte de "SERIE001"
      Entonces el reporte incluye el identificador "SERIE001", el título "Breaking Bad", 0 likes y 1 dislikes
    @wip
    Escenario: RD15 - El reporte de una miniserie incluye su identificador, título, likes y dislikes
      Dado que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 1
      Cuando Netflix consulta el reporte de "MINI001"
      Entonces el reporte incluye el identificador "MINI001", el título "Chernobyl", 0 likes y 1 dislikes
    @wip
    Escenario: RD16 - El reporte de un contenido unifica sus likes y dislikes
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 1
      Y que "ana@mail.com" calificó el contenido "PELI001" con 5
      Y que "pedro@mail.com" calificó el contenido "PELI001" con 4
      Cuando Netflix consulta el reporte de "PELI001"
      Entonces el reporte incluye el identificador "PELI001", el título "Inception", 2 likes y 1 dislikes

  Regla: Si no se indica un contenido, se devuelve el reporte completo ordenado por tipo
    @wip
    Escenario: RD17 - El reporte sin indicar contenido muestra primero películas, luego series y finalmente miniseries
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 1
      Y que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 2
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 2
      Y que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 1
      Cuando Netflix consulta el reporte sin indicar contenido
      Entonces el reporte completo muestra en orden:
        | tipo      | identificador | título       | likes | dislikes |
        | pelicula  | PELI001       | Inception    | 0     | 1        |
        | serie     | SERIE001      | Breaking Bad | 0     | 1        |
        | miniserie | MINI001       | Chernobyl    | 0     | 1        |

  Regla: El reporte es solo de películas, series y miniseries existentes
    @wip
    Escenario: RD18 - Consultar el reporte de un capítulo falla
      Cuando Netflix consulta el reporte de "CAP001"
      Entonces la consulta falla indicando que el reporte es solo de películas, series y miniseries
    @wip
    Escenario: RD19 - Consultar un contenido inexistente falla
      Cuando Netflix consulta el reporte de "PELI999"
      Entonces la consulta falla indicando que el contenido no existe
