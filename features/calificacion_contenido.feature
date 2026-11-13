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

  Regla: La calificación es un puntaje del 1 al 5
    @wip
    Escenario: CC3 - Las opciones de calificación son del 1 al 5
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "PELI001"
      Entonces las opciones de calificación para "juan@mail.com" son 1, 2, 3, 4 y 5

    Esquema del escenario: CC4 - Calificación exitosa con un puntaje válido
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" califica el contenido "PELI001" con <puntaje>
      Entonces la calificación se registra exitosamente
      Y la calificación de "juan@mail.com" para "PELI001" es <puntaje>

      Ejemplos:
        | puntaje |
        | 1       |
        | 5       |

  Regla: En series y miniseries se califica cada capítulo, no hay calificación por temporada

    Escenario: CC5 - Cada capítulo visto se califica por separado
      Dado que "juan@mail.com" vio el contenido "CAP001"
      Y que "juan@mail.com" vio el contenido "CAP002"
      Cuando "juan@mail.com" califica el contenido "CAP001" con 5
      Y "juan@mail.com" califica el contenido "CAP002" con 2
      Entonces la calificación de "juan@mail.com" para "CAP001" es 5
      Y la calificación de "juan@mail.com" para "CAP002" es 2

  Regla: Un contenido ya calificado se puede volver a calificar
    @wip
    Escenario: CC6 - Se solicita calificar un contenido ya calificado al volver a verlo
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Y calificó el contenido "PELI001" con 4
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "PELI001"
      Entonces se le solicita a "juan@mail.com" que califique el contenido "PELI001"
    @wip
    Escenario: CC7 - La nueva calificación reemplaza a la anterior
      Dado que "juan@mail.com" vio el contenido "PELI001"
      Y calificó el contenido "PELI001" con 4
      Y volvió a ver el contenido "PELI001"
      Cuando "juan@mail.com" califica el contenido "PELI001" con 2
      Entonces la calificación se registra exitosamente
      Y la calificación de "juan@mail.com" para "PELI001" es 2
      Y "juan@mail.com" tiene una única calificación para "PELI001"
