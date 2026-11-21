# language: es

Característica: US 12 - Incorporación de contenido a Mi Lista
  Como usuario registrado
  Quiero poder agregar películas, series o miniseries a Mi Lista
  Para guardar contenidos de mi interés y mirarlos más adelante

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"
    Y su lista de contenidos está vacía
    Y que existe la película "Inception" con identificador "PELI001"
    Y que existe la película "El Padrino" con identificador "PELI002"
    Y que existe el capítulo "CAP001" número 1 "Pilot" de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP101" número 1 "1:23:45" de la miniserie "Chernobyl" con identificador "MINI001"

  Regla: Solo los usuarios registrados pueden agregar contenido a Mi Lista
    @wip
    Escenario: ML1 - Un usuario no registrado no puede agregar contenido a Mi Lista
      Dado que "nuevo@mail.com" no está registrado como usuario del sistema
      Cuando "nuevo@mail.com" solicita agregar "Inception" a su lista
      Entonces la solicitud falla indicando que el usuario no está registrado

  Regla: Se pueden agregar películas, series y miniseries existentes en el sistema por su nombre, pero no episodios
    @wip
    Esquema del escenario: ML2 - Incorporación exitosa de una película, serie o miniserie a Mi Lista
      Cuando "juan@mail.com" solicita agregar "<nombre_contenido>" a su lista
      Entonces la solicitud se completa con un mensaje de éxito
      Y la lista de "juan@mail.com" contiene "<nombre_contenido>"

      Ejemplos:
        | nombre_contenido |
        | Inception        |
        | Breaking Bad     |
        | Chernobyl        |
    @wip
    Esquema del escenario: ML3 - El agregado de contenido es insensible a mayúsculas y minúsculas en el nombre del contenido
      Cuando "juan@mail.com" solicita agregar "<nombre_pedido>" a su lista
      Entonces la solicitud se completa con un mensaje de éxito
      Y la lista de "juan@mail.com" contiene "Inception"

      Ejemplos:
        | nombre_pedido |
        | inception     |
        | INCEPTION     |
        | iNcEpTiOn     |
    @wip
    Escenario: ML4 - No se pueden agregar episodios a Mi Lista
      Cuando "juan@mail.com" solicita agregar "Pilot" a su lista
      Entonces la solicitud falla indicando que solo se pueden agregar películas, series o miniseries
      Y la lista de "juan@mail.com" no contiene "Pilot"
    @wip
    Escenario: ML5 - Falla la incorporación si el contenido no existe en el sistema
      Cuando "juan@mail.com" solicita agregar "Contenido Inexistente" a su lista
      Entonces la solicitud falla indicando que el contenido no existe en el sistema
      Y la lista de "juan@mail.com" no contiene "Contenido Inexistente"

  Regla: Si el contenido ya está en Mi Lista, no se duplica y se informa al usuario
    @wip
    Escenario: ML6 - Agregar un contenido que ya está en Mi Lista no lo duplica y avisa al usuario
      Dado que "juan@mail.com" tiene "Inception" en su lista
      Cuando "juan@mail.com" solicita agregar "Inception" a su lista
      Entonces se informa que el contenido ya se encuentra en su lista
      Y la lista de "juan@mail.com" contiene "Inception" una única vez

  Regla: Cada usuario tiene su propia lista sin tope de contenidos
    @wip
    Escenario: ML7 - La lista de cada usuario es independiente
      Dado que existe un usuario registrado en el sistema con mail "ana@mail.com"
      Y que "juan@mail.com" tiene "Inception" en su lista
      Cuando "ana@mail.com" solicita agregar "El Padrino" a su lista
      Entonces la solicitud se completa con un mensaje de éxito
      Y la lista de "ana@mail.com" contiene "El Padrino"
      Y la lista de "juan@mail.com" sigue conteniendo "Inception"
    @wip
    Escenario: ML8 - Un usuario puede agregar múltiples contenidos sin límite de cantidad
      Dado que existen 15 películas adicionales registradas en el sistema
      Cuando "juan@mail.com" solicita agregar las 15 películas a su lista
      Entonces todas las solicitudes se completan con un mensaje de éxito
      Y la lista de "juan@mail.com" contiene 15 contenidos
