# language: es

Característica: US 9 - Calificación de contenido visualizado
  Como usuario registrado
  Quiero poder calificar del 1 al 5 el contenido que miré
  Para dejar asentada mi opinión y que el algoritmo de recomendaciones conozca mis gustos

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"
    Y que existe la película "Inception" con identificador "PELI001"
    Y que existe el capítulo "CAP001" número 1 de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP002" número 2 de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP101" de la miniserie "Chernobyl" con identificador "MINI001"

  Regla: Al registrarse una visualización, se le pide al usuario que califique lo que vio

    Esquema del escenario: CC1 - Se solicita calificar una película o un capítulo al registrarse su visualización
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "<id_contenido>"
      Entonces se le solicita a "juan@mail.com" que califique el contenido "<id_contenido>"

      Ejemplos:
        | id_contenido |
        | PELI001      |
        | CAP001       |
        | CAP101       |
    @wip
    Escenario: CC2 - Con varias visualizaciones pendientes se califican de a una, en orden
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Y que "juan@mail.com" vio el contenido "CAP001"
      Cuando "juan@mail.com" califica el contenido "PELI001" con 4
      Entonces se le solicita a "juan@mail.com" que califique el contenido "CAP001"

  Regla: La calificación debe ser un puntaje numérico del 1 al 5

    Esquema del escenario: CC3 - Calificación exitosa con un puntaje válido del 1 al 5
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" califica el contenido "PELI001" con <puntaje>
      Entonces la calificación se registra exitosamente
      Y la calificación de "juan@mail.com" para "PELI001" es <puntaje>

      Ejemplos:
        | puntaje |
        | 1       |
        | 2       |
        | 3       |
        | 4       |
        | 5       |

    Esquema del escenario: CC4 - Error al intentar calificar con un puntaje fuera del rango del 1 al 5
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" califica el contenido "PELI001" con <puntaje>
      Entonces la calificación es rechazada
      Y la calificación no se registra

      Ejemplos:
        | puntaje |
        | 0       |
        | 6       |

    Esquema del escenario: CC5 - Error al intentar calificar con un valor que no es un número
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" califica el contenido "PELI001" con "<puntaje>"
      Entonces la calificación es rechazada
      Y la calificación no se registra

      Ejemplos:
        | puntaje   |
        | excelente |
        | cuatro    |
        | 5a        |
        | 4.5       |

  Regla: Un contenido ya calificado no se vuelve a solicitar para calificar
    @wip
    Escenario: CC6 - No se solicita calificar un contenido ya calificado al volver a verlo
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Y calificó el contenido "PELI001" con 4
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "PELI001"
      Entonces no se le solicita a "juan@mail.com" que califique el contenido "PELI001"

  Regla: En series y miniseries se califica cada episodio/capítulo, no la serie ni la miniserie completa

    Esquema del escenario: CC7 - Error al intentar calificar una serie o miniserie por su identificador
      Dado que "juan@mail.com" vio el contenido "<id_capitulo>"
      Cuando "juan@mail.com" califica el contenido "<id_contenido>" con 5
      Entonces la calificación es rechazada
      Y la calificación no se registra

      Ejemplos:
        | id_capitulo | id_contenido |
        | CAP001      | SERIE001     |
        | CAP101      | MINI001      |

  Regla: Para calificar, el usuario y el contenido deben existir en el sistema
    @wip
    Escenario: CC8 - Error al intentar registrar una calificación para un usuario inexistente
      Dado que no existe un usuario registrado en el sistema con mail "jesus@mail.com"
      Cuando "jesus@mail.com" califica el contenido "PELI001" con 5
      Entonces la calificación es rechazada
      Y la calificación no se registra
    @wip
    Escenario: CC9 - Error al intentar calificar un contenido inexistente
      Dado que no existe contenido registrado con identificador "CONT999"
      Cuando "juan@mail.com" califica el contenido "CONT999" con 5
      Entonces la calificación es rechazada
      Y la calificación no se registra
