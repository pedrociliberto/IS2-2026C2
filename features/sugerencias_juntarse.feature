# language: es

Característica: US 11 - Solicitud de sugerencias para juntarte con alguien
  Como usuario registrado
  Quiero pedir una sugerencia de película a partir del usuario de Telegram de otra persona
  Para elegir qué ver cuando me junto con ella

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com" y usuario de Telegram "@juan"
    Y que existe un usuario registrado en el sistema con mail "ana@mail.com" y usuario de Telegram "@ana"

  Regla: Se recomienda una única película del género más likeado por el otro usuario (calificaciones 4 o 5 en películas vistas)
    @wip
    Escenario: SJ1 - Se sugiere una película del género con más likes del otro usuario
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Forrest Gump" de género "Drama" con identificador "PELI002"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI003"
      Y que "ana@mail.com" vio el contenido "PELI001"
      Y que "ana@mail.com" calificó el contenido "PELI001" con 5
      Y que "ana@mail.com" vio el contenido "PELI002"
      Y que "ana@mail.com" calificó el contenido "PELI002" con 4
      Y que "ana@mail.com" vio el contenido "PELI003"
      Y que "ana@mail.com" calificó el contenido "PELI003" con 5
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces se le sugiere cualquiera de las películas del género ganador
    @wip
    Escenario: SJ2 - Las calificaciones menores a 4 no cuentan como like para elegir el género favorito
      Dado que existe la película "Toy Story" de género "Comedia" con identificador "PELI001"
      Y que existe la película "Superbad" de género "Comedia" con identificador "PELI002"
      Y que existe la película "Alien" de género "Terror" con identificador "PELI003"
      Y que "ana@mail.com" vio el contenido "PELI001"
      Y que "ana@mail.com" calificó el contenido "PELI001" con 2
      Y que "ana@mail.com" vio el contenido "PELI002"
      Y que "ana@mail.com" calificó el contenido "PELI002" con 3
      Y que "ana@mail.com" vio el contenido "PELI003"
      Y que "ana@mail.com" calificó el contenido "PELI003" con 4
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces se le sugiere únicamente "Alien"
    @wip
    Escenario: SJ3 - Los likes en series o miniseries no cuentan para elegir el género favorito de películas
      Dado que existe la serie "Breaking Bad" de género "Drama" con identificador "SERIE001" y episodio "EP001"
      Y que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002"
      Y que "ana@mail.com" vio el contenido "EP001"
      Y que "ana@mail.com" calificó el contenido "EP001" con 5
      Y que "ana@mail.com" vio el contenido "PELI002"
      Y que "ana@mail.com" calificó el contenido "PELI002" con 4
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces se le sugiere únicamente "Toy Story"
    @wip
    Escenario: SJ4 - En caso de empate entre géneros más likeados se elige cualquiera de ellos
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002"
      Y que "ana@mail.com" vio el contenido "PELI001"
      Y que "ana@mail.com" calificó el contenido "PELI001" con 5
      Y que "ana@mail.com" vio el contenido "PELI002"
      Y que "ana@mail.com" calificó el contenido "PELI002" con 5
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces se le sugiere cualquiera de las películas de los géneros empatados
    @wip
    Escenario: SJ5 - Se sugiere la película aunque el usuario consultado o el solicitante ya la hayan visto
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que "ana@mail.com" vio el contenido "PELI001"
      Y que "ana@mail.com" calificó el contenido "PELI001" con 5
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces se le sugiere únicamente "El Padrino"

  Regla: Si el otro usuario no vio contenido o no tiene likes de películas, se sugiere la última película subida
    @wip
    Escenario: SJ6 - Si el otro usuario no vio nada todavía se informa y se sugiere la última película cargada
      Dado que hoy es "12/11/2026"
      Y que existe la película "El Padrino" de género "Drama" con identificador "PELI001" que se agregó en la fecha "10/11/2026"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002" que se agregó en la fecha "11/11/2026"
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces se le informa que "@ana" no vio nada todavía y se le sugiere "Toy Story"
    @wip
    Escenario: SJ7 - Si el otro usuario vio contenido pero no tiene likes de películas se sugiere la última película cargada
      Dado que hoy es "12/11/2026"
      Y que existe la película "El Padrino" de género "Drama" con identificador "PELI001" que se agregó en la fecha "10/11/2026"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002" que se agregó en la fecha "11/11/2026"
      Y que "ana@mail.com" vio el contenido "PELI001"
      Y que "ana@mail.com" calificó el contenido "PELI001" con 2
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces se le sugiere únicamente "Toy Story"

  Regla: Si no hay películas en el catálogo no se recomienda nada
    @wip
    Escenario: SJ8 - Sin películas cargadas en el sistema no se sugiere ninguna película
      Dado que existe la serie "Friends" de género "Comedia" con identificador "SERIE001"
      Cuando "juan@mail.com" pide una sugerencia de película de "@ana"
      Entonces no se le recomienda ninguna película

  Regla: La solicitud requiere un usuario válido y registrado para consultar sus gustos
    @wip
    Escenario: SJ9 - Si falta indicar el otro usuario, la solicitud falla y recomienda revisar las sugerencias
      Cuando "juan@mail.com" pide una sugerencia para juntarse sin indicar usuario
      Entonces la solicitud falla informando que falta indicar el usuario de Telegram del otro usuario y recomienda revisar todas las sugerencias
    @wip
    Escenario: SJ10 - Si el usuario consultado no está registrado, la solicitud falla indicándolo
      Dado que no existe un usuario registrado con usuario de Telegram "@pedro"
      Cuando "juan@mail.com" pide una sugerencia de película de "@pedro"
      Entonces la solicitud falla informando que "@pedro" no está registrado en el sistema