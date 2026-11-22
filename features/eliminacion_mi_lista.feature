# language: es

Característica: US 14 - Eliminación de contenido de Mi Lista
  Como usuario registrado
  Quiero eliminar títulos de Mi Lista
  Para mantener mi lista de seguimiento limpia a medida que ya vi un contenido o perdí interés en él

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"
    Y su lista de contenidos está vacía
    Y que existe la película "Inception" con identificador "PELI001"
    Y que existe la película "El Padrino" con identificador "PELI002"
    Y que existe el capítulo "CAP001" número 1 "Pilot" de la temporada 1 de la serie "Breaking Bad" con identificador "SERIE001"
    Y que existe el capítulo "CAP101" número 1 "1:23:45" de la miniserie "Chernobyl" con identificador "MINI001"

  Regla: Solo los usuarios registrados pueden eliminar contenido de Mi Lista
    @wip
    Escenario: EL1 - Un usuario no registrado no puede eliminar contenido de Mi Lista
      Dado que "nuevo@mail.com" no está registrado como usuario del sistema
      Cuando "nuevo@mail.com" solicita eliminar "Inception" de su lista
      Entonces la solicitud falla indicando que el usuario no está registrado

  Regla: Si el contenido está en Mi Lista, se elimina y se notifica al usuario
    @wip
    Esquema del escenario: EL2 - Eliminación exitosa de una película, serie o miniserie de Mi Lista
      Dado que "juan@mail.com" tiene "<nombre_contenido>" en su lista
      Cuando "juan@mail.com" solicita eliminar "<nombre_contenido>" de su lista
      Entonces se informa que "<nombre_contenido>" fue eliminado de su lista
      Y la lista de "juan@mail.com" no contiene "<nombre_contenido>"

      Ejemplos:
        | nombre_contenido |
        | Inception        |
        | Breaking Bad     |
        | Chernobyl        |
    @wip
    Esquema del escenario: EL3 - La eliminación es insensible a mayúsculas y minúsculas en el nombre del contenido
      Dado que "juan@mail.com" tiene "Inception" en su lista
      Cuando "juan@mail.com" solicita eliminar "<nombre_pedido>" de su lista
      Entonces se informa que "Inception" fue eliminado de su lista
      Y la lista de "juan@mail.com" no contiene "Inception"

      Ejemplos:
        | nombre_pedido |
        | inception     |
        | INCEPTION     |
        | iNcEpTiOn     |
    @wip
    Escenario: EL4 - Un contenido eliminado se puede volver a agregar a Mi Lista
      Dado que "juan@mail.com" tiene "Inception" en su lista
      Y que "juan@mail.com" eliminó "Inception" de su lista
      Cuando "juan@mail.com" solicita agregar "Inception" a su lista
      Entonces la solicitud se completa con un mensaje de éxito
      Y la lista de "juan@mail.com" contiene "Inception"


  Regla: Si el contenido no está en Mi Lista o no existe en el sistema, no hay nada que eliminar y se notifica que no se encuentra en la lista
    @wip
    Escenario: EL5 - Eliminar un contenido existente que no está en Mi Lista falla indicando que no se encuentra en la lista
      Dado que "juan@mail.com" tiene "El Padrino" en su lista
      Cuando "juan@mail.com" solicita eliminar "Inception" de su lista
      Entonces la solicitud falla indicando que el contenido no se encuentra en su lista
      Y la lista de "juan@mail.com" sigue conteniendo "El Padrino"
    @wip
    Escenario: EL6 - Eliminar un contenido de una lista vacía falla indicando que no se encuentra en la lista
      Cuando "juan@mail.com" solicita eliminar "Inception" de su lista
      Entonces la solicitud falla indicando que el contenido no se encuentra en su lista
    @wip
    Escenario: EL7 - Eliminar un contenido que no existe en el sistema falla indicando que no se encuentra en la lista
      Cuando "juan@mail.com" solicita eliminar "Contenido Inexistente" de su lista
      Entonces la solicitud falla indicando que el contenido no se encuentra en su lista
    @wip
    Escenario: EL8 - Eliminar un episodio falla indicando que no se encuentra en la lista
      Cuando "juan@mail.com" solicita eliminar "Pilot" de su lista
      Entonces la solicitud falla indicando que el contenido no se encuentra en su lista