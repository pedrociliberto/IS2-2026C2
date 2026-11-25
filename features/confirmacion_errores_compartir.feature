# language: es

Característica: US 23.3 - Confirmación y errores
  Como usuario registrado
  Quiero recibir confirmación al compartir un contenido y ser informado ante errores
  Para saber si mi recomendación fue enviada o por qué no se pudo realizar

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com" y usuario de Telegram "@juan"
    Y que existe un usuario registrado en el sistema con mail "ana@mail.com" y usuario de Telegram "@ana"
    Y que existe la película "Inception" con resumen "A thief who steals corporate secrets by entering people's dreams."

  Regla: Quien comparte recibe confirmación cuando el contenido se envía correctamente
    @wip
    Escenario: CE1 - Quien comparte recibe confirmación de que el contenido fue enviado
      Cuando "juan@mail.com" comparte "Inception" con "@ana"
      Entonces se le informa a "juan@mail.com" que el contenido "Inception" fue enviado a "@ana"

  Regla: Se informa un error cuando no es posible compartir el contenido
    @wip
    Escenario: CE2 - Si el usuario destinatario no está registrado, se le informa a quien comparte
      Cuando "juan@mail.com" comparte "Inception" con "@inexistente"
      Entonces se le informa a "juan@mail.com" que el usuario "@inexistente" no está registrado
    @wip
    Escenario: CE3 - Si el contenido no existe, se le informa a quien comparte
      Cuando "juan@mail.com" comparte "Contenido Inexistente" con "@ana"
      Entonces se le informa a "juan@mail.com" que el contenido no existe
    @wip
    Escenario: CE4 - Si se intenta compartir un capítulo, se le informa a quien comparte que solo se pueden compartir películas, series o miniseries
      Dado que existe el capítulo "CAP001" número 1 "Pilot" de la temporada 1 de la serie "The Office" con identificador "SERIE002"
      Cuando "juan@mail.com" comparte "Pilot" con "@ana"
      Entonces se le informa a "juan@mail.com" que solo se pueden compartir películas, series o miniseries
