# language: es

Característica: US 23.2 - Compartir a otro usuario - decisión de agregar a Mi Lista
  Como usuario registrado
  Quiero poder decidir si agrego a mi lista el contenido que me comparten
  Para guardar fácilmente lo que me recomiendan

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com" y usuario de Telegram "@juan"
    Y que existe un usuario registrado en el sistema con mail "ana@mail.com" y usuario de Telegram "@ana"
    Y que existe la película "Inception" con resumen "A thief who steals corporate secrets by entering people's dreams."
    Y que existe la serie "Breaking Bad" con resumen "A chemistry teacher turns to manufacturing drugs."
    Y que "juan@mail.com" compartió "Inception" con "@ana"

  Regla: Quien recibe el contenido elige si agregarlo a su lista mediante botones

    @wip
    Escenario: CD1 - Quien recibe un contenido compartido puede elegir entre agregarlo o no a su lista
      Entonces "@ana" recibe las opciones "Agregar" y "Ahora no" para "Inception"

    @wip
    Escenario: CD2 - Elegir "Agregar" guarda el contenido compartido en su lista
      Cuando "@ana" elige "Agregar" para "Inception"
      Entonces "Inception" se encuentra en la lista de "ana@mail.com"
      Y se le informa que "Inception" fue agregada a su lista

    @wip
    Escenario: CD3 - Elegir "Ahora no" no guarda el contenido e informa que puede buscarlo luego
      Cuando "@ana" elige "Ahora no" para "Inception"
      Entonces "Inception" no se encuentra en la lista de "ana@mail.com"
      Y se le informa que puede buscar "Inception" luego en la plataforma

    @wip
    Escenario: CD4 - Elegir "Agregar" con un contenido que ya estaba en su lista informa que ya fue agregado
      Dado que "ana@mail.com" ya tiene "Inception" en su lista
      Cuando "@ana" elige "Agregar" para "Inception"
      Entonces se le informa que "Inception" ya fue agregada a su lista anteriormente

  Regla: Cada contenido compartido se decide por separado

    @wip
    Escenario: CD5 - Con dos contenidos compartidos, elegir "Agregar" en uno guarda solo ese contenido
      Dado que "juan@mail.com" compartió "Breaking Bad" con "@ana"
      Cuando "@ana" elige "Agregar" para "Inception"
      Entonces "Inception" se encuentra en la lista de "ana@mail.com"
      Y "Breaking Bad" no se encuentra en la lista de "ana@mail.com"
      Y "@ana" todavía puede elegir entre "Agregar" y "Ahora no" para "Breaking Bad"

  Regla: Si quien recibe el contenido no elige ninguna opción, puede seguir usando el bot y decidir más tarde

    @wip
    Escenario: CD6 - Consultar su lista sin elegir ninguna opción le muestra su lista y no decide sobre el contenido compartido
      Dado que "ana@mail.com" tiene "Breaking Bad" en su lista
      Cuando "ana@mail.com" consulta su lista
      Entonces la consulta devuelve únicamente "Breaking Bad"
      Y "@ana" todavía puede elegir entre "Agregar" y "Ahora no" para "Inception"
