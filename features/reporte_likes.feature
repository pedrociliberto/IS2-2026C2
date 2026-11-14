# language: es

Característica: US 5 - Reporte histórico de likes por película, serie y miniserie
  Como plataforma de Netflix
  Quiero consultar la cantidad acumulada de likes de un contenido
  Para medir la recepción de cada título en el catálogo

  Antecedentes:
    Dado que existen los usuarios registrados "juan@mail.com", "ana@mail.com" y "pedro@mail.com"
    Y que existe la película "Inception" con identificador "PELI001"
    Y que existe el capítulo "CAP001" número 1 de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP002" número 2 de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP003" número 1 de la temporada 2 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP004" número 2 de la temporada 2 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que la miniserie "Chernobyl" con identificador "MINI001" tiene 5 capítulos, de "CAP101" a "CAP105"

  Regla: En una película, una calificación de 4 o 5 es un like
    @wip
    Esquema del escenario: RL1 - Solo una calificación de 4 o 5 cuenta como like
      Dado que "juan@mail.com" calificó el contenido "PELI001" con <puntaje>
      Cuando Netflix consulta el reporte de likes de "PELI001"
      Entonces el reporte indica <likes> likes

      Ejemplos:
        | puntaje | likes |
        | 5       | 1     |
        | 4       | 1     |
        | 3       | 0     |
        | 2       | 0     |
        | 1       | 0     |
    @wip
    Escenario: RL2 - Se acumulan los likes de todos los usuarios
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 5
      Y que "ana@mail.com" calificó el contenido "PELI001" con 4
      Y que "pedro@mail.com" calificó el contenido "PELI001" con 1
      Cuando Netflix consulta el reporte de likes de "PELI001"
      Entonces el reporte indica 2 likes
    @wip
    Escenario: RL3 - Al volver a calificar, cuenta solo la última calificación
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 5
      Y que "juan@mail.com" calificó el contenido "PELI001" con 1
      Cuando Netflix consulta el reporte de likes de "PELI001"
      Entonces el reporte indica 0 likes
    @wip
    Escenario: RL4 - Un contenido sin calificaciones tiene 0 likes
      Cuando Netflix consulta el reporte de likes de "PELI001"
      Entonces el reporte indica 0 likes

  Regla: En una serie cuenta el promedio redondeado de los capítulos de las temporadas completamente calificadas
    @wip
    Escenario: RL5 - Una temporada incompleta no cuenta
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 5
      Cuando Netflix consulta el reporte de likes de "SERIE001"
      Entonces el reporte indica 0 likes
    @wip
    Escenario: RL6 - Con una temporada completa cuenta el promedio redondeado
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 4
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 3
      Cuando Netflix consulta el reporte de likes de "SERIE001"
      Entonces el reporte indica 1 likes
    @wip
    Escenario: RL7 - Cuenta una temporada completa aunque no se haya calificado la anterior
      Dado que "juan@mail.com" calificó el capítulo "CAP003" de la temporada 2 con 5
      Y que "juan@mail.com" calificó el capítulo "CAP004" de la temporada 2 con 5
      Cuando Netflix consulta el reporte de likes de "SERIE001"
      Entonces el reporte indica 1 likes
    @wip
    Escenario: RL8 - Los capítulos de una temporada incompleta no entran al promedio
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 4
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 4
      Y que "juan@mail.com" calificó el capítulo "CAP003" de la temporada 2 con 1
      Cuando Netflix consulta el reporte de likes de "SERIE001"
      Entonces el reporte indica 1 likes
    @wip
    Escenario: RL9 - Al completar otra temporada, sus capítulos se suman al promedio
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 5
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 5
      Y que "juan@mail.com" calificó el capítulo "CAP003" de la temporada 2 con 1
      Y que "juan@mail.com" calificó el capítulo "CAP004" de la temporada 2 con 1
      Cuando Netflix consulta el reporte de likes de "SERIE001"
      Entonces el reporte indica 0 likes

  Regla: En una miniserie cuenta el promedio redondeado si hay al menos el 60% de los capítulos calificados
    @wip
    Escenario: RL10 - Con el 60% de los capítulos calificados cuenta
      Dado que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 4
      Cuando Netflix consulta el reporte de likes de "MINI001"
      Entonces el reporte indica 1 likes
    @wip
    Escenario: RL11 - Con menos del 60% de los capítulos calificados no cuenta
      Dado que "juan@mail.com" calificó los capítulos "CAP101" y "CAP102" con 5
      Cuando Netflix consulta el reporte de likes de "MINI001"
      Entonces el reporte indica 0 likes
    @wip
    Escenario: RL12 - Con el 60% de los capítulos calificados pero promedio menor a 4 no logra like
      Dado que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 3
      Cuando Netflix consulta el reporte de likes de "MINI001"
      Entonces el reporte indica 0 likes

  Regla: El reporte incluye el identificador, el título y la cantidad de likes del contenido
    @wip
    Escenario: RL13 - El reporte de una película incluye su identificador, título y likes
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 5
      Cuando Netflix consulta el reporte de likes de "PELI001"
      Entonces el reporte incluye el identificador "PELI001", el título "Inception" y 1 likes
    @wip
    Escenario: RL14 - El reporte de una serie incluye su identificador, título y likes
      Dado que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 5
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 5
      Cuando Netflix consulta el reporte de likes de "SERIE001"
      Entonces el reporte incluye el identificador "SERIE001", el título "Breaking Bad" y 1 likes
    @wip
    Escenario: RL15 - El reporte de una miniserie incluye su identificador, título y likes
      Dado que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 5
      Cuando Netflix consulta el reporte de likes de "MINI001"
      Entonces el reporte incluye el identificador "MINI001", el título "Chernobyl" y 1 likes

  Regla: Si no se indica un contenido, se devuelve el reporte completo ordenado por tipo
    @wip
    Escenario: RL16 - El reporte sin indicar contenido muestra primero películas, luego series y finalmente miniseries
      Dado que "juan@mail.com" calificó el contenido "PELI001" con 5
      Y que "juan@mail.com" calificó el capítulo "CAP001" de la temporada 1 con 4
      Y que "juan@mail.com" calificó el capítulo "CAP002" de la temporada 1 con 4
      Y que "juan@mail.com" calificó los capítulos "CAP101", "CAP102" y "CAP103" con 5
      Cuando Netflix consulta el reporte de likes sin indicar contenido
      Entonces el reporte completo muestra en orden:
        | tipo      | identificador | título       | likes |
        | película  | PELI001       | Inception    | 1     |
        | serie     | SERIE001      | Breaking Bad | 1     |
        | miniserie | MINI001       | Chernobyl    | 1     |

  Regla: El reporte es solo de películas, series y miniseries existentes
    @wip
    Escenario: RL17 - Consultar el reporte de un capítulo falla
      Cuando Netflix consulta el reporte de likes de "CAP001"
      Entonces la consulta falla indicando que el reporte es solo de películas, series y miniseries
    @wip
    Escenario: RL18 - Consultar un contenido inexistente falla
      Cuando Netflix consulta el reporte de likes de "PELI999"
      Entonces la consulta falla indicando que el contenido no existe
