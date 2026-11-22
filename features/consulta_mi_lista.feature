# language: es


Característica: US 13 - Consulta de Mi Lista
  Como usuario registrado
  Quiero poder consultar el listado de contenidos guardados en Mi Lista
  Para revisar qué títulos tengo pendientes por ver

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"
    Y su lista de contenidos está vacía
    Y que existe la película "Inception" con identificador "PELI001"
    Y que existe la película "El Padrino" con identificador "PELI002"
    Y que existe el capítulo "CAP001" número 1 "Pilot" de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP101" número 1 "1:23:45" de la miniserie "Chernobyl" con identificador "MINI001"

  Regla: Solo los usuarios registrados pueden consultar Mi Lista
    @wip
    Escenario: CL1 - Un usuario no registrado no puede consultar Mi Lista
      Dado que "nuevo@mail.com" no está registrado como usuario del sistema
      Cuando "nuevo@mail.com" consulta su lista
      Entonces la solicitud falla indicando que el usuario no está registrado


  Regla: Si la lista está vacía se devuelve vacía y se notifica al usuario
    @wip
    Escenario: CL2 - Consultar una lista vacía devuelve una lista vacía y lo notifica
      Cuando "juan@mail.com" consulta su lista
      Entonces la consulta se completa con una lista vacía
      Y se le notifica que no tiene contenidos agregados a su lista


  Regla: Se devuelve toda la lista del usuario, con películas, series y miniseries
    @wip
    Esquema del escenario: CL3 - Consultar una lista con un contenido lo devuelve
      Dado que "juan@mail.com" tiene "<nombre_contenido>" en su lista
      Cuando "juan@mail.com" consulta su lista
      Entonces la consulta devuelve únicamente "<nombre_contenido>"
      Ejemplos:
        | nombre_contenido |
        | Inception        |
        | Breaking Bad     |
        | Chernobyl        |
    @wip
    Escenario: CL4 - Consultar una lista con varios contenidos los devuelve todos
      Dado que "juan@mail.com" tiene "Inception" en su lista
      Y que "juan@mail.com" tiene "Breaking Bad" en su lista
      Y que "juan@mail.com" tiene "Chernobyl" en su lista
      Cuando "juan@mail.com" consulta su lista
      Entonces la consulta devuelve 3 contenidos
      Y la consulta incluye "Inception", "Breaking Bad" y "Chernobyl"
    @wip
    Escenario: CL5 - La consulta devuelve solo la lista del usuario que la pide
      Dado que existe un usuario registrado en el sistema con mail "ana@mail.com"
      Y que "ana@mail.com" tiene "El Padrino" en su lista
      Y que "juan@mail.com" tiene "Inception" en su lista
      Cuando "juan@mail.com" consulta su lista
      Entonces la consulta devuelve únicamente "Inception"