# language: es

Característica: US 23.1 - Compartir a otro usuario
  Como usuario registrado
  Quiero poder sugerirle contenido a otro usuario
  Para poder recomendar lo que veo

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com" y usuario de Telegram "@juan"
    Y que existe un usuario registrado en el sistema con mail "ana@mail.com" y usuario de Telegram "@ana"
    Y que existe la película "Inception" con resumen "A thief who steals corporate secrets by entering people's dreams."
    Y que existe la serie "Breaking Bad" con resumen "A chemistry teacher turns to manufacturing drugs."
    Y que existe la miniserie "Chernobyl" con resumen "The story of the 1986 nuclear disaster."

  Regla: Se puede compartir una película, serie o miniserie, y quien la recibe obtiene su título y resumen
    @wip
    Esquema del escenario: CU1 - Compartir un contenido le envía al otro usuario su título y resumen
      Cuando "juan@mail.com" comparte "<nombre_contenido>" con "@ana"
      Entonces "@ana" recibe el título "<nombre_contenido>" y el resumen "<resumen>"
      Ejemplos:
        | nombre_contenido | resumen                                                            |
        | Inception        | A thief who steals corporate secrets by entering people's dreams. |
        | Breaking Bad     | A chemistry teacher turns to manufacturing drugs.                  |
        | Chernobyl        | The story of the 1986 nuclear disaster.                            |
    @wip
    Escenario: CU2 - Quien recibe el contenido sabe quién se lo compartió
      Cuando "juan@mail.com" comparte "Inception" con "@ana"
      Entonces "@ana" recibe que el contenido se lo compartió "@juan"
    @wip
    Escenario: CU3 - Compartir un contenido sin distinguir mayúsculas y minúsculas
      Cuando "juan@mail.com" comparte "iNcEpTiOn" con "@ana"
      Entonces "@ana" recibe el título "Inception" y el resumen "A thief who steals corporate secrets by entering people's dreams."

  Regla: No se pueden compartir capítulos
    @wip
    Escenario: CU4 - Compartir el nombre de un capítulo falla indicando que el contenido no existe
      Dado que existe el capítulo "CAP001" número 1 "Pilot" de la temporada 1 de la serie "The Office" con identificador "SERIE002"
      Cuando "juan@mail.com" comparte "Pilot" con "@ana"
      Entonces la solicitud falla indicando que el contenido no existe en el sistema