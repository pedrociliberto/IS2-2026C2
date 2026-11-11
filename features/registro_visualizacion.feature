# language: es

Característica: US 2 - Registro de visualización de contenido por usuario
  Como plataforma de Netflix
  Quiero notificar que un usuario (identificado por su mail) miró un determinado contenido
  Para que el sistema actualice su historial de reproducción

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"
    Y que existe la película "Inception" con identificador "PELI001"
    Y que existe el capítulo "CAP001" de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP101" de la miniserie "Chernobyl" con identificador "MINI001"

  Regla: Se registran visualizaciones de películas y de capítulos de series y miniseries, y pasan a formar parte del historial del usuario

    @wip
    Escenario: AC1 - Registro exitoso de visualización de una película
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "PELI001"
      Entonces la visualización se registra exitosamente
      Y el historial de "juan@mail.com" incluye el contenido "PELI001"

    @wip
    Escenario: AC2 - Registro exitoso de visualización de un capítulo de una serie
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "CAP001"
      Entonces la visualización se registra exitosamente
      Y el historial de "juan@mail.com" incluye el contenido "CAP001"

    @wip
    Escenario: AC3 - Registro exitoso de visualización de un capítulo de una miniserie
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "CAP101"
      Entonces la visualización se registra exitosamente
      Y el historial de "juan@mail.com" incluye el contenido "CAP101"

  Regla: Solo se registran visualizaciones de usuarios registrados en el sistema, identificados por su mail

    @wip
    Escenario: AC4 - Registro exitoso para un mail que no pertenece a un usuario del sistema
      Dado que "nuevo@mail.com" no está registrado como usuario del sistema
      Cuando Netflix notifica que "nuevo@mail.com" vio el contenido "PELI001"
      Entonces el registro falla indicando que el usuario no está registrado
      Y no se registra ninguna visualización

  Regla: El contenido notificado debe existir y ser una película o un capítulo

    @wip
    Esquema del escenario: AC5 - Falla el registro si el contenido no existe
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "<id_contenido>"
      Entonces el registro falla indicando que el contenido no existe
      Y no se registra ninguna visualización para "juan@mail.com"

      Ejemplos:
        | id_contenido |
        | PELI999      |
        | CAP999       |

    @wip
    Esquema del escenario: AC6 - Falla el registro si el contenido es una serie o miniserie completa
      Cuando Netflix notifica que "juan@mail.com" vio el contenido "<id_contenido>"
      Entonces el registro falla indicando que se debe notificar un capítulo
      Y no se registra ninguna visualización para "juan@mail.com"

      Ejemplos:
        | id_contenido |
        | SERIE001     |
        | MINI001      |

  Regla: El mail y el identificador de contenido son obligatorios

    @wip
    Escenario: AC7 - Falla el registro si el mail viene vacío
      Cuando Netflix notifica que "" vio el contenido "PELI001"
      Entonces el registro falla indicando que el mail es obligatorio
      Y no se registra ninguna visualización

    @wip
    Escenario: AC8 - Falla el registro si el identificador de contenido viene vacío
      Cuando Netflix notifica que "juan@mail.com" vio el contenido ""
      Entonces el registro falla indicando que el identificador de contenido es obligatorio
      Y no se registra ninguna visualización para "juan@mail.com"
