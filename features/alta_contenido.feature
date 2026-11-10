# language: es

Característica: Alta de contenido
  Como plataforma de Netflix
  Quiero cargar información de mi contenido principal (películas, series y miniseries) y su subcontenido (temporadas y episodios)
  Para mantener el catálogo actualizado y posibilitar su recomendación y búsqueda en el sistema

  Regla: Se pueden dar de alta películas

    @wip
    Escenario: AC1 - Alta exitosa de una película
      Dado que no existe contenido registrado con identificador "PELI001"
      Cuando Netflix carga una película con identificador "PELI001", título "Inception", género "Ciencia ficción" y año 2010
      Entonces la película se registra exitosamente en el catálogo

  Regla: Al recibir un episodio de una serie o miniserie no registrada, se registra la serie o miniserie junto con el episodio

    @wip
    Escenario: AC2 - Alta de una serie a partir de cualquier episodio recibido
      Dado que no existe contenido registrado con identificador "SER001"
      Cuando Netflix carga el episodio "EP003" número 3 "Red Tide" de la temporada 1 de la serie "SER001", título "El Mentalista", género "Policial" y año 2008
      Entonces la serie "SER001" se registra en el catálogo
      Y el episodio "EP003" queda asociado a la temporada 1 de la serie

    @wip
    Escenario: AC3 - Alta de una miniserie a partir de cualquier episodio recibido
      Dado que no existe contenido registrado con identificador "MINI001"
      Cuando Netflix carga el episodio "MEP004" número 4 "Medio juego" de la miniserie "MINI001", título "Gambito de Dama", género "Drama" y año 2020
      Entonces la miniserie "MINI001" se registra en el catálogo
      Y el episodio "MEP004" queda asociado a la miniserie

  Regla: Al recibir un episodio de una serie o miniserie ya registrada, se agrega el episodio sin duplicarla

    @wip
    Escenario: AC4 - Alta de un episodio de una serie ya registrada
      Dado que existe la serie "SER001" con el episodio "EP001" número 1 de la temporada 1
      Cuando Netflix carga el episodio "EP002" número 2 "Red Hair and Silver Tape" de la temporada 1 de la serie "SER001"
      Entonces el episodio "EP002" se agrega a la temporada 1 de la serie
      Y la serie "SER001" sigue registrada una única vez

    @wip
    Escenario: AC5 - Alta de un episodio de una temporada aún no registrada
      Dado que existe la serie "SER001" con episodios solo de la temporada 3
      Cuando Netflix carga el episodio "EP101" número 1 de la temporada 1 de la serie "SER001"
      Entonces el episodio "EP101" se registra exitosamente
      Y la serie "SER001" pasa a tener las temporadas 1 y 3

    @wip
    Escenario: AC6 - Rechazo de un episodio con identificador ya registrado
      Dado que la serie "SER001" tiene registrado el episodio "EP001"
      Cuando Netflix carga el episodio "EP001" de la serie "SER001"
      Entonces la carga es rechazada
      Y el episodio "EP001" sigue registrado una única vez

    @wip
    Escenario: AC7 - Rechazo de un episodio que repite número y temporada de otro episodio de la serie
      Dado que la serie "SER001" tiene registrado el episodio "EP001" número 1 de la temporada 1
      Cuando Netflix carga el episodio "EP999" número 1 de la temporada 1 de la serie "SER001"
      Entonces la carga es rechazada
      Y la temporada 1 de la serie "SER001" sigue teniendo un único episodio número 1

    @wip
    Escenario: AC8 - Rechazo de un episodio cuya serie no coincide con la registrada
      Dado que existe la serie "SER001" con título "El Mentalista" y género "Policial"
      Cuando Netflix carga el episodio "EP002" de la serie "SER001", título "Dark" y género "Ciencia ficción"
      Entonces la carga es rechazada
      Y la serie "SER001" conserva su título "El Mentalista" y su género "Policial"

  Regla: Todo contenido tiene un identificador único y alfanumérico asignado por Netflix

    @wip
    Escenario: AC9 - Rechazo de una película con identificador ya registrado
      Dado que existe una película registrada con identificador "PELI001"
      Cuando Netflix carga una película con identificador "PELI001" y título "Otra película"
      Entonces la carga es rechazada
      Y la película "PELI001" sigue registrada una única vez

    @wip
    Escenario: AC10 - Rechazo de un episodio cuya serie tiene el identificador de otro tipo de contenido
      Dado que existe una película registrada con identificador "ABC123"
      Cuando Netflix carga un episodio de la serie "ABC123"
      Entonces la carga es rechazada
      Y el episodio no se registra

    @wip
    Escenario: AC11 - Rechazo de un episodio cuyo identificador pertenece a otro contenido
      Dado que existe una película registrada con identificador "ABC123"
      Cuando Netflix carga el episodio "ABC123" de la serie "SER001"
      Entonces la carga es rechazada
      Y el episodio no se registra

    @wip
    Esquema del escenario: AC12 - Rechazo de contenido con identificador inválido
      Cuando Netflix carga una película con identificador "<identificador>"
      Entonces la carga es rechazada
      Y la película no se registra

      Ejemplos:
        | identificador |
        | PELI-001      |
        | PELI 001      |
        | PELI#001      |
        | PELI_001      |

    @wip
    Esquema del escenario: AC13 - Rechazo de un episodio con identificador de serie o de episodio inválido
      Cuando Netflix carga el episodio "<id_episodio>" de la serie "<id_serie>"
      Entonces la carga es rechazada
      Y el episodio no se registra

      Ejemplos:
        | id_serie | id_episodio |
        | SER-001  | EP001       |
        | SER001   | EP 001      |
        | SER001   | EP#001      |

  Regla: Todo contenido debe tener identificador, título, género y año

    @wip
    Esquema del escenario: AC14 - Rechazo de una película con datos obligatorios faltantes
      Cuando Netflix carga una película sin <campo>
      Entonces la carga es rechazada
      Y la película no se registra

      Ejemplos:
        | campo         |
        | identificador |
        | título        |
        | género        |
        | año           |

    @wip
    Esquema del escenario: AC15 - Rechazo de un episodio con datos obligatorios faltantes
      Cuando Netflix carga un episodio de la <tipo> "<id>" sin <campo>
      Entonces la carga es rechazada
      Y el episodio no se registra

      Ejemplos:
        | tipo      | id      | campo                  |
        | serie     | SER001  | identificador de serie |
        | serie     | SER001  | identificador          |
        | serie     | SER001  | título                 |
        | serie     | SER001  | género                 |
        | serie     | SER001  | año                    |
        | miniserie | MINI001 | identificador de serie |
        | miniserie | MINI001 | identificador          |
        | miniserie | MINI001 | título                 |
        | miniserie | MINI001 | género                 |
        | miniserie | MINI001 | año                    |

    @wip
    Esquema del escenario: AC16 - Rechazo de contenido con año que no es un número
      Cuando Netflix carga una <tipo> con año "<año>"
      Entonces la carga es rechazada
      Y el contenido no se registra

      Ejemplos:
        | tipo     | año     |
        | película | dos mil |
        | película | 2010a   |
        | película | 20.10   |
        | serie    | 2008b   |

  Regla: El episodio de una serie trae número, temporada y nombre; el de una miniserie trae número y nombre

    @wip
    Escenario: AC17 - Rechazo de un episodio de serie sin temporada
      Cuando Netflix carga un episodio de la serie "SER001" sin temporada
      Entonces la carga es rechazada
      Y el episodio no se registra

    @wip
    Esquema del escenario: AC18 - Rechazo de un episodio sin número o sin nombre
      Cuando Netflix carga un episodio de la <tipo> "<id>" sin <campo>
      Entonces la carga es rechazada
      Y el episodio no se registra

      Ejemplos:
        | tipo      | id      | campo  |
        | serie     | SER001  | número |
        | serie     | SER001  | nombre |
        | miniserie | MINI001 | número |
        | miniserie | MINI001 | nombre |

  Regla: Al registrar contenido se obtiene su resumen desde OMDb usando el identificador de OMDb

    @wip
    Escenario: AC19 - La película se registra con el resumen obtenido de OMDb
      Dado que OMDb tiene un resumen para el identificador "tt1375666"
      Cuando Netflix carga la película "Inception" con identificador de OMDb "tt1375666"
      Entonces la película queda registrada con el resumen obtenido de OMDb

    @wip
    Escenario: AC20 - Los episodios muestran el resumen de la serie completa
      Dado que OMDb tiene un resumen para el identificador "tt1196946"
      Cuando Netflix carga el episodio "EP001" de la temporada 1 de la serie "El Mentalista" con identificador de OMDb "tt1196946"
      Entonces la serie queda registrada con el resumen obtenido de OMDb
      Y el episodio muestra el resumen de la serie completa

    @wip
    Escenario: AC21 - El contenido se registra aunque OMDb no tenga su resumen
      Dado que OMDb no tiene información para el identificador "tt9999999"
      Cuando Netflix carga la película "Película Inédita" con identificador de OMDb "tt9999999"
      Entonces la película se registra exitosamente sin resumen

  Regla: Si no se registran todos los contenidos de una carga, se informa el error

    @wip
    Escenario: AC22 - Carga múltiple con contenidos inválidos
      Cuando Netflix indica que va a cargar 3 episodios de la serie "SER001" y envía 2 episodios válidos y 1 sin nombre
      Entonces la carga responde con error
      Y los 2 episodios válidos quedan registrados en la serie
      Y se informa que se registraron 2 de 3 contenidos
