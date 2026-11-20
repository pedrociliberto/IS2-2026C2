# language: es

Característica: US 18 - Solicitud de sugerencias "quiero salir de mi zona de confort"
  Como usuario registrado
  Quiero pedir sugerencias de un género que no suelo ver
  Para descubrir películas fuera de mi zona de confort

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"

  Regla: Se sugieren películas de un género que el usuario nunca vio
    Escenario: ZC1 - Se sugieren las películas del género que el usuario nunca vio
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002"
      Y que existe la película "Shrek" de género "Comedia" con identificador "PELI003"
      Y que existe la película "Mi Pobre Angelito" de género "Comedia" con identificador "PELI004"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugieren "PELI002", "PELI003" y "PELI004"

  Regla: Se sugieren como máximo 3 películas del género ganador
    Escenario: ZC2 - Si hay más de 3 películas del género se sugieren solo 3
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002"
      Y que existe la película "Shrek" de género "Comedia" con identificador "PELI003"
      Y que existe la película "Mi Pobre Angelito" de género "Comedia" con identificador "PELI004"
      Y que existe la película "Click" de género "Comedia" con identificador "PELI005"
      Y que existe la película "Ted" de género "Comedia" con identificador "PELI006"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugieren 3 películas de género "Comedia"
    
    Escenario: ZC3 - Si hay menos de 3 películas del género se sugieren las que hay
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugiere "PELI002"

  Regla: Si un género nunca visto no tiene películas se pasa al siguiente

    Escenario: ZC4 - Se saltea un género nunca visto que no tiene películas
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la serie "Planeta Tierra" de género "Documental" con identificador "SERIE001"
      Y que existe la película "Alien" de género "Terror" con identificador "PELI002"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugiere "PELI002"

  Regla: Si ningún género nunca visto tiene películas se sugiere el género que menos vio

    Escenario: ZC5 - Se sugiere el género que el usuario menos vio
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI002"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI003"
      Y que existe la película "Shrek" de género "Comedia" con identificador "PELI004"
      Y que existe la serie "Planeta Tierra" de género "Documental" con identificador "SERIE001"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Y que "juan@mail.com" vio el contenido "PELI002"
      Y que "juan@mail.com" vio el contenido "PELI003"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugiere "PELI004"

  Regla: No se sugieren películas que el usuario ya vio

    Escenario: ZC6 - Del género menos visto se sugieren solo las películas que no vio
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI002"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI003"
      Y que existe la película "Shrek" de género "Comedia" con identificador "PELI004"
      Y que existe la película "Mi Pobre Angelito" de género "Comedia" con identificador "PELI005"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Y que "juan@mail.com" vio el contenido "PELI002"
      Y que "juan@mail.com" vio el contenido "PELI003"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugieren "PELI004" y "PELI005"

  Regla: Si no hay contenido se informa que no hay nada para sugerir

    Escenario: ZC7 - Sin películas se informa que no hay contenido
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le informa "No contamos con contenido por ahora"

  Regla: Solo los usuarios registrados pueden pedir sugerencias

    Escenario: ZC8 - Un usuario no registrado no puede salir de su zona de confort
      Dado que "ana@mail.com" no está registrado como usuario del sistema
      Cuando "ana@mail.com" quiere salir de su zona de confort
      Entonces la solicitud falla indicando que el usuario no está registrado

  Regla: Solo se sugieren películas

    Escenario: ZC9 - Del género ganador no se sugieren series ni miniseries
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002"
      Y que existe la serie "Friends" de género "Comedia" con identificador "SERIE001"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugiere "PELI002"

  Regla: Si ya vio todas las películas del género menos visto se pasa al siguiente menos visto

    Escenario: ZC10 - Se sugiere el segundo género menos visto si ya vio todo el primero
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI002"
      Y que existe la película "Forrest Gump" de género "Drama" con identificador "PELI003"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI004"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Y que "juan@mail.com" vio el contenido "PELI002"
      Y que "juan@mail.com" vio el contenido "PELI004"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugiere "PELI003"

  Regla: Para elegir el género se cuentan películas, series y miniseries vistas
    @wip
    Escenario: ZC11 - Ver series o miniseries de un género sí cuenta como haber visto ese género
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Titanic" de género "Drama" con identificador "PELI002"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI003"
      Y que existe la serie "Friends" de género "Comedia" con identificador "SERIE001"
      Y que existe la miniserie "The Office Especial" de género "Comedia" con identificador "MINI001"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Y que "juan@mail.com" vio un capítulo de "SERIE001"
      Y que "juan@mail.com" vio un capítulo de "MINI001"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugiere "PELI002"
    @wip
    Escenario: ZC12 - No se sugiere un género que solo fue visto a través de series o miniseries
      Dado que existe la película "El Padrino" de género "Drama" con identificador "PELI001"
      Y que existe la película "Toy Story" de género "Comedia" con identificador "PELI002"
      Y que existe la película "Pulp Fiction" de género "Crimen" con identificador "PELI003"
      Y que existe la película "El Señor de los Anillos" de género "Fantasía" con identificador "PELI004"
      Y que existe la serie "Breaking Bad" de género "Crimen" con identificador "SERIE001"
      Y que existe la miniserie "Chernobyl" de género "Fantasía" con identificador "MINI001"
      Y que "juan@mail.com" vio el contenido "PELI001"
      Y que "juan@mail.com" vio un capítulo de "SERIE001"
      Y que "juan@mail.com" vio un capítulo de "MINI001"
      Cuando "juan@mail.com" quiere salir de su zona de confort
      Entonces se le sugiere "PELI002"