# language: es

Característica: US 8 - Consulta de novedades
  Como usuario registrado
  Quiero poder solicitar las novedades
  Para conocer el último contenido incorporado al catálogo

  Antecedentes:
    Dado que existe un usuario registrado en el sistema con mail "juan@mail.com"
    Y que hoy es "11/11/2026"

  Regla: Se piden las novedades de películas, de series o de miniseries, y se devuelve lo visualizable
    @wip
    Escenario: NV1 - Novedades de películas muestran el título de cada película
      Dado que el "10/11/2026" se cargó la película "Inception" con identificador "PELI001"
      Cuando "juan@mail.com" pide las novedades de "peliculas"
      Entonces recibe las novedades:
        | titulo    |
        | Inception |
    @wip
    Escenario: NV2 - Novedades de series muestran cada episodio con su serie, nombre, número y temporada
      Dado que el "10/11/2026" se cargó el episodio "CAP001" número 1 "Pilot" de la temporada 1 de la serie "Breaking Bad"
      Cuando "juan@mail.com" pide las novedades de "series"
      Entonces recibe las novedades:
        | titulo       | nombre_episodio | episodio | temporada |
        | Breaking Bad | Pilot           | 1        | 1         |
    @wip
    Escenario: NV3 - Novedades de miniseries muestran cada episodio con su miniserie, nombre y número
      Dado que el "10/11/2026" se cargó el episodio "CAP101" número 1 "1:23:45" de la miniserie "Chernobyl"
      Cuando "juan@mail.com" pide las novedades de "miniseries"
      Entonces recibe las novedades:
        | titulo    | nombre_episodio | episodio |
        | Chernobyl | 1:23:45         | 1        |
    @wip
    Escenario: NV4 - Solo se devuelven novedades del tipo pedido
      Dado que el "10/11/2026" se cargó la película "Inception" con identificador "PELI001"
      Y que el "10/11/2026" se cargó el episodio "CAP001" número 1 "Pilot" de la temporada 1 de la serie "Breaking Bad"
      Cuando "juan@mail.com" pide las novedades de "peliculas"
      Entonces recibe 1 novedades
      Y las novedades no incluyen el episodio "CAP001"

  Regla: Se muestran hasta 10 novedades, de la más reciente a la más antigua
    @wip
    Escenario: NV5 - Con menos de 10 películas se muestran todas
      Dado que el "10/11/2026" se cargaron 4 películas
      Cuando "juan@mail.com" pide las novedades de "peliculas"
      Entonces recibe 4 novedades
    @wip
    Escenario: NV6 - Con menos de 10 episodios de series se muestran todos
      Dado que el "10/11/2026" se cargaron 4 episodios de la serie "Breaking Bad"
      Cuando "juan@mail.com" pide las novedades de "series"
      Entonces recibe 4 novedades
    @wip
    Escenario: NV7 - Con menos de 10 episodios de miniseries se muestran todos
      Dado que el "10/11/2026" se cargaron 4 episodios de la miniserie "Chernobyl"
      Cuando "juan@mail.com" pide las novedades de "miniseries"
      Entonces recibe 4 novedades
    @wip
    Escenario: NV8 - Con más de 10 películas se muestran las 10 más recientes
      Dado que el "08/11/2026" se cargaron 5 películas
      Y que el "09/11/2026" se cargaron 5 películas
      Y que el "10/11/2026" se cargaron 3 películas
      Cuando "juan@mail.com" pide las novedades de "peliculas"
      Entonces recibe 10 novedades
      Y incluyen las 3 películas cargadas el "10/11/2026"
      Y incluyen las 5 películas cargadas el "09/11/2026"
      Y incluyen 2 de las películas cargadas el "08/11/2026"
    @wip
    Escenario: NV9 - Con más de 10 episodios de series se muestran los 10 más recientes
      Dado que el "08/11/2026" se cargaron 5 episodios de la serie "Dark"
      Y que el "09/11/2026" se cargaron 5 episodios de la serie "The Bear"
      Y que el "10/11/2026" se cargaron 3 episodios de la serie "Severance"
      Cuando "juan@mail.com" pide las novedades de "series"
      Entonces recibe 10 novedades
      Y incluyen los 3 episodios de la serie "Severance" cargados el "10/11/2026"
      Y incluyen los 5 episodios de la serie "The Bear" cargados el "09/11/2026"
      Y incluyen 2 de los episodios de la serie "Dark" cargados el "08/11/2026"
    @wip
    Escenario: NV10 - Con más de 10 episodios de miniseries se muestran los 10 más recientes
      Dado que el "08/11/2026" se cargaron 5 episodios de la miniserie "Band of Brothers"
      Y que el "09/11/2026" se cargaron 5 episodios de la miniserie "The Queen's Gambit"
      Y que el "10/11/2026" se cargaron 3 episodios de la miniserie "Chernobyl"
      Cuando "juan@mail.com" pide las novedades de "miniseries"
      Entonces recibe 10 novedades
      Y incluyen los 3 episodios de la miniserie "Chernobyl" cargados el "10/11/2026"
      Y incluyen los 5 episodios de la miniserie "The Queen's Gambit" cargados el "09/11/2026"
      Y incluyen 2 de los episodios de la miniserie "Band of Brothers" cargados el "08/11/2026"
    @wip
    Escenario: NV11 - Las novedades de películas se muestran de la más reciente a la más antigua
      Dado que el "08/11/2026" se cargó la película "Interstellar" con identificador "PELI002"
      Y que el "10/11/2026" se cargó la película "Inception" con identificador "PELI001"
      Cuando "juan@mail.com" pide las novedades de "peliculas"
      Entonces recibe las novedades:
        | titulo       |
        | Inception    |
        | Interstellar |
    @wip
    Escenario: NV12 - Las novedades de series se muestran de la más reciente a la más antigua
      Dado que el "08/11/2026" se cargó el episodio "CAP002" número 1 "Ozymandias" de la temporada 5 de la serie "Breaking Bad"
      Y que el "10/11/2026" se cargó el episodio "CAP001" número 1 "Pilot" de la temporada 1 de la serie "The Bear"
      Cuando "juan@mail.com" pide las novedades de "series"
      Entonces recibe las novedades:
        | titulo       | nombre_episodio | episodio | temporada |
        | The Bear     | Pilot           | 1        | 1         |
        | Breaking Bad | Ozymandias      | 1        | 5         |
    @wip
    Escenario: NV13 - Las novedades de miniseries se muestran de la más reciente a la más antigua
      Dado que el "08/11/2026" se cargó el episodio "CAP102" número 1 "Currahee" de la miniserie "Band of Brothers"
      Y que el "10/11/2026" se cargó el episodio "CAP101" número 1 "1:23:45" de la miniserie "Chernobyl"
      Cuando "juan@mail.com" pide las novedades de "miniseries"
      Entonces recibe las novedades:
        | titulo           | nombre_episodio | episodio |
        | Chernobyl        | 1:23:45         | 1        |
        | Band of Brothers | Currahee        | 1        |

  Regla: Todo lo cargado el mismo día es igual de novedoso
    @wip
    Escenario: NV14 - Con más de 10 películas cargadas el mismo día se eligen 10 al azar
      Dado que el "10/11/2026" se cargaron 12 películas
      Cuando "juan@mail.com" pide las novedades de "peliculas"
      Entonces recibe 10 novedades
      Y todas son películas cargadas el "10/11/2026"
    @wip
    Escenario: NV15 - Con más de 10 episodios de distintas series cargados el mismo día se eligen 10 al azar
      Dado que el "10/11/2026" se cargaron 3 episodios de la serie "Glee"
      Y que el "10/11/2026" se cargaron 5 episodios de la serie "Supernatural"
      Y que el "10/11/2026" se cargaron 4 episodios de la serie "Dr House"
      Cuando "juan@mail.com" pide las novedades de "series"
      Entonces recibe 10 novedades
      Y todas son episodios cargados el "10/11/2026"
    @wip
    Escenario: NV16 - Con más de 10 episodios de distintas miniseries cargados el mismo día se eligen 10 al azar
      Dado que el "10/11/2026" se cargaron 3 episodios de la miniserie "Chernobyl"
      Y que el "10/11/2026" se cargaron 5 episodios de la miniserie "The Queen's Gambit"
      Y que el "10/11/2026" se cargaron 4 episodios de la miniserie "Band of Brothers"
      Cuando "juan@mail.com" pide las novedades de "miniseries"
      Entonces recibe 10 novedades
      Y todas son episodios cargados el "10/11/2026"

  Regla: Si no hay contenido del tipo pedido, la consulta falla
    @wip
    Esquema del escenario: NV17 - Falla la consulta si no hay contenido del tipo pedido
      Cuando "juan@mail.com" pide las novedades de "<tipo>"
      Entonces la consulta falla indicando que no hay novedades

      Ejemplos:
        | tipo       |
        | peliculas  |
        | series     |
        | miniseries |