# language: es

Característica: US 19 - Solicitud de sugerencias "solo quiero distenderme"
  Como usuario registrado
  Quiero pedir sugerencias cuando solo quiero distenderme
  Para recibir contenido acorde al clima del día

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"

  Regla: Si está lloviendo se sugieren dramas

    Antecedentes:
      Dado que está lloviendo
    @wip
    Escenario: SD1 - Con lluvia se sugieren solo dramas
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Forrest Gump" de género "Drama" con identificador "PELI002"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI003"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI004"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le sugieren "PELI001", "PELI002" y "PELI003"
    @wip
    Escenario: SD2 - Con lluvia y sin dramas no hay nada para ofrecer
      Dado que existe la película "Toy Story" de género "Comedia" con identificador "PELI004"
      Y que existe la película "Alien" de género "Terror" con identificador "PELI005"
      Y que existe la serie "Friends" de género "Comedia" con identificador "SERIE002"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le informa "No tengo nada para ofrecerte para hoy"

  Regla: Si no está lloviendo se sugiere contenido que no sea drama

    Antecedentes:
      Dado que no está lloviendo
    @wip
    Escenario: SD3 - Sin lluvia se sugiere contenido que no es drama
      Dado que existe la película "Toy Story" de género "Comedia" con identificador "PELI004"
      Y que existe la película "Alien" de género "Terror" con identificador "PELI005"
      Y que existe la película "Matrix" de género "Ciencia ficción" con identificador "PELI006"
      Y que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le sugieren "PELI004", "PELI005" y "PELI006"
    @wip
    Escenario: SD4 - Sin lluvia y con solo dramas no hay nada para ofrecer
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la serie "The Crown" de género "Drama" con identificador "SERIE001"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le informa "No tengo nada para ofrecerte para hoy"

  Regla: Se sugieren 3 contenidos, primero películas, después series y por último miniseries

    Antecedentes:
      Dado que está lloviendo
    @wip
    Escenario: SD5 - Si hay suficientes películas se sugieren 3 películas
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Forrest Gump" de género "Drama" con identificador "PELI002"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI003"
      Y que existe la serie "The Crown" de género "Drama" con identificador "SERIE001"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le sugieren "PELI001", "PELI002" y "PELI003"
    @wip
    Escenario: SD6 - Si faltan películas se completa con series
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI003"
      Y que existe la serie "The Crown" de género "Drama" con identificador "SERIE001"
      Y que existe la miniserie "Chernobyl" de género "Drama" con identificador "MINI001"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le sugieren "PELI001", "PELI003" y "SERIE001"
    @wip
    Escenario: SD7 - Si faltan películas y series se completa con miniseries
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la miniserie "Chernobyl" de género "Drama" con identificador "MINI001"
      Y que existe la miniserie "Gambito de Dama" de género "Drama" con identificador "MINI002"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le sugieren "PELI001", "MINI001" y "MINI002"
    @wip
    Escenario: SD8 - Si hay menos de 3 contenidos se sugieren los que haya
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la serie "The Crown" de género "Drama" con identificador "SERIE001"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le sugieren "PELI001" y "SERIE001"

  Regla: Solo los usuarios registrados pueden pedir sugerencias
    @wip
    Escenario: SD9 - Un usuario no registrado no puede pedir sugerencias
      Dado que "ana@mail.com" no está registrado como usuario del sistema
      Cuando "ana@mail.com" pide sugerencias para distenderse
      Entonces la solicitud falla indicando que el usuario no está registrado

  Regla: Se sugieren 3 contenidos aleatorios, priorizando primero películas, después series y por último miniseries

    Antecedentes:
      Dado que está lloviendo
    @wip
    Escenario: SD10 - Si hay más de 3 películas disponibles se sugieren 3 de forma variada
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Forrest Gump" de género "Drama" con identificador "PELI002"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI003"
      Y que existe la película "El Club de la Pelea" de género "Drama" con identificador "PELI007"
      Y que existe la película "Pulp Fiction" de género "Drama" con identificador "PELI008"
      Cuando "juan@mail.com" pide sugerencias para distenderse varias veces
      Entonces recibe combinaciones variadas de 3 películas de drama

  Regla: No se sugiere contenido que el usuario ya haya visto

    Antecedentes:
      Dado que está lloviendo
    @wip
    Escenario: SD11 - No se sugiere una película que el usuario ya vio
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Forrest Gump" de género "Drama" con identificador "PELI002"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI003"
      Y que existe la película "El Club de la Pelea" de género "Drama" con identificador "PELI007"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le sugieren "PELI002", "PELI003" y "PELI007"
    @wip
    Escenario: SD12 - Si el usuario ya vio todos los contenidos disponibles no hay nada para ofrecer
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" pide sugerencias para distenderse
      Entonces se le informa "No tengo nada para ofrecerte para hoy"
