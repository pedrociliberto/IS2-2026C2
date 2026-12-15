require 'erb'

def configurar_fecha(fecha)
  respuesta = Faraday.post('/fecha', { fecha: }.to_json, HEADERS_JSON)
  expect(respuesta.status).to eq(200)
end

def en_fecha(fecha)
  configurar_fecha(fecha)
  yield
  configurar_fecha(@fecha_hoy) if @fecha_hoy
end

def registrar_pelicula_en_fecha(fecha, titulo)
  @peliculas_por_fecha ||= {}
  @peliculas_por_fecha[fecha] ||= []
  @peliculas_por_fecha[fecha] << titulo
end

def registrar_episodio_en_fecha(fecha, titulo_obra, nombre_episodio)
  clave = [titulo_obra, nombre_episodio]
  @episodios_por_fecha ||= {}
  @episodios_por_fecha[fecha] ||= []
  @episodios_por_fecha[fecha] << clave

  @episodios_por_obra_y_fecha ||= {}
  @episodios_por_obra_y_fecha[[titulo_obra, fecha]] ||= []
  @episodios_por_obra_y_fecha[[titulo_obra, fecha]] << clave
end

def id_serie_para(titulo)
  @series_por_titulo ||= {}
  @series_por_titulo[titulo] ||= "SER#{@series_por_titulo.size + 1}"
end

def id_miniserie_para(titulo)
  @miniseries_por_titulo ||= {}
  @miniseries_por_titulo[titulo] ||= "MINI#{@miniseries_por_titulo.size + 1}"
end

def registrar_episodio_cargado(id_episodio, titulo, nombre_episodio)
  @episodios_cargados ||= {}
  @episodios_cargados[id_episodio] = { titulo:, nombre_episodio: }
end

def obtener_novedades_respuesta
  expect(@response.status).to eq(200)
  cuerpo = JSON.parse(@response.body)
  cuerpo.is_a?(Hash) ? cuerpo.fetch('novedades') : cuerpo
end

def verificar_cantidad_peliculas_de_fecha(cantidad, fecha)
  titulos_recibidos = obtener_novedades_respuesta.map { |novedad| novedad['titulo'] }
  titulos_fecha = @peliculas_por_fecha.fetch(fecha)
  expect((titulos_recibidos & titulos_fecha).size).to eq(cantidad)
end

def verificar_cantidad_episodios_de_obra_y_fecha(cantidad, titulo_obra, fecha)
  claves_recibidas = obtener_novedades_respuesta.map do |novedad|
    [novedad['titulo'], novedad['nombre_episodio']]
  end
  claves_esperadas = @episodios_por_obra_y_fecha.fetch([titulo_obra, fecha])
  expect((claves_recibidas & claves_esperadas).size).to eq(cantidad)
end

def normalizar_fila_novedad(fila)
  normalizada = { 'titulo' => fila['titulo'] }
  normalizada['nombre_episodio'] = fila['nombre_episodio'] if fila.key?('nombre_episodio')
  normalizada['episodio'] = fila['episodio'].to_i if fila.key?('episodio')
  normalizada['temporada'] = fila['temporada'].to_i if fila.key?('temporada')
  normalizada
end

Dado(/^que hoy es [“"]([^”"]+)[”"]$/) do |fecha|
  @fecha_hoy = fecha
  configurar_fecha(fecha)
end

Dado(
  'que el {string} se cargó la película {string} con identificador {string}'
) do |fecha, titulo, id_pelicula|
  en_fecha(fecha) do
    cargar_pelicula(id_pelicula, titulo, 'Ciencia ficción', 2010)
    expect(@response.status).to eq(201)
  end
  registrar_pelicula_en_fecha(fecha, titulo)
end

# rubocop:disable Metrics/ParameterLists
Dado(
  'que el {string} se cargó el episodio {string} número {int} {string} ' \
  'de la temporada {int} de la serie {string}'
) do |fecha, id_episodio, numero, nombre, temporada, titulo_serie|
  en_fecha(fecha) do
    episodio = SERIE_POR_DEFECTO.merge(
      id_serie: id_serie_para(titulo_serie),
      id_episodio:,
      numero_episodio: numero,
      nombre_capitulo: nombre,
      temporada:,
      titulo_serie:
    )
    registrar_episodio_de_serie(episodio)
  end
  registrar_episodio_cargado(id_episodio, titulo_serie, nombre)
  registrar_episodio_en_fecha(fecha, titulo_serie, nombre)
end
# rubocop:enable Metrics/ParameterLists

Dado(
  'que el {string} se cargó el episodio {string} número {int} {string} ' \
  'de la miniserie {string}'
) do |fecha, id_episodio, numero, nombre, titulo_miniserie|
  en_fecha(fecha) do
    episodio = MINISERIE_POR_DEFECTO.merge(
      id_serie: id_miniserie_para(titulo_miniserie),
      id_episodio:,
      numero_episodio: numero,
      nombre_capitulo: nombre,
      titulo_serie: titulo_miniserie
    )
    cargar_episodio_de_miniserie(episodio)
    expect(@response.status).to eq(201)
  end
  registrar_episodio_cargado(id_episodio, titulo_miniserie, nombre)
  registrar_episodio_en_fecha(fecha, titulo_miniserie, nombre)
end

Dado('que el {string} se cargaron {int} películas') do |fecha, cantidad|
  @contador_peliculas ||= 0
  en_fecha(fecha) do
    cantidad.times do
      @contador_peliculas += 1
      id_pelicula = "PELI#{@contador_peliculas.to_s.rjust(3, '0')}"
      titulo = "Pelicula #{@contador_peliculas}"
      cargar_pelicula(id_pelicula, titulo, 'Ciencia ficción', 2010)
      expect(@response.status).to eq(201)
      registrar_pelicula_en_fecha(fecha, titulo)
    end
  end
end

Dado(
  'que el {string} se cargaron {int} episodios de la serie {string}'
) do |fecha, cantidad, titulo|
  @contador_episodios ||= 0
  en_fecha(fecha) do
    cantidad.times do |indice|
      @contador_episodios += 1
      nombre = "Episodio #{@contador_episodios}"
      episodio = SERIE_POR_DEFECTO.merge(
        id_serie: id_serie_para(titulo),
        id_episodio: "EP#{@contador_episodios.to_s.rjust(3, '0')}",
        numero_episodio: indice + 1,
        nombre_capitulo: nombre,
        temporada: 1,
        titulo_serie: titulo
      )
      registrar_episodio_de_serie(episodio)
      registrar_episodio_en_fecha(fecha, titulo, nombre)
    end
  end
end

Dado(
  'que el {string} se cargaron {int} episodios de la miniserie {string}'
) do |fecha, cantidad, titulo|
  @contador_episodios ||= 0
  en_fecha(fecha) do
    cantidad.times do |indice|
      @contador_episodios += 1
      nombre = "Episodio #{@contador_episodios}"
      episodio = MINISERIE_POR_DEFECTO.merge(
        id_serie: id_miniserie_para(titulo),
        id_episodio: "MEP#{@contador_episodios.to_s.rjust(3, '0')}",
        numero_episodio: indice + 1,
        nombre_capitulo: nombre,
        titulo_serie: titulo
      )
      cargar_episodio_de_miniserie(episodio)
      expect(@response.status).to eq(201)
      registrar_episodio_en_fecha(fecha, titulo, nombre)
    end
  end
end

Cuando('{string} pide las novedades de {string}') do |email, tipo|
  ruta = "/novedades/#{tipo}?email=#{ERB::Util.url_encode(email)}"
  @response = Faraday.get(ruta, nil, HEADERS_JSON)
end

Entonces('recibe las novedades:') do |table|
  novedades = obtener_novedades_respuesta
  esperadas = table.hashes.map { |fila| normalizar_fila_novedad(fila) }
  claves = esperadas.first.keys
  obtenidas = novedades.map { |item| item.slice(*claves) }
  expect(obtenidas).to eq(esperadas)
end

Entonces('recibe {int} novedades') do |cantidad|
  expect(obtener_novedades_respuesta.size).to eq(cantidad)
end

Entonces('las novedades no incluyen el episodio {string}') do |id_episodio|
  novedades = obtener_novedades_respuesta
  ids = novedades.flat_map { |n| [n['id_episodio'], n['identificador'], n['id']].compact }
  expect(ids).not_to include(id_episodio)
  episodio = @episodios_cargados&.dig(id_episodio)
  if episodio
    expect(novedades).not_to include(
      a_hash_including('titulo' => episodio[:titulo],
                       'nombre_episodio' => episodio[:nombre_episodio])
    )
  end
end

Entonces('incluyen las {int} películas cargadas el {string}') do |cantidad, fecha|
  verificar_cantidad_peliculas_de_fecha(cantidad, fecha)
end

Entonces('incluyen {int} de las películas cargadas el {string}') do |cantidad, fecha|
  verificar_cantidad_peliculas_de_fecha(cantidad, fecha)
end

Entonces(
  'incluyen los {int} episodios de la serie {string} cargados el {string}'
) do |cantidad, titulo, fecha|
  verificar_cantidad_episodios_de_obra_y_fecha(cantidad, titulo, fecha)
end

Entonces(
  'incluyen {int} de los episodios de la serie {string} cargados el {string}'
) do |cantidad, titulo, fecha|
  verificar_cantidad_episodios_de_obra_y_fecha(cantidad, titulo, fecha)
end

Entonces(
  'incluyen los {int} episodios de la miniserie {string} cargados el {string}'
) do |cantidad, titulo, fecha|
  verificar_cantidad_episodios_de_obra_y_fecha(cantidad, titulo, fecha)
end

Entonces(
  'incluyen {int} de los episodios de la miniserie {string} cargados el {string}'
) do |cantidad, titulo, fecha|
  verificar_cantidad_episodios_de_obra_y_fecha(cantidad, titulo, fecha)
end

Entonces('todas son películas cargadas el {string}') do |fecha|
  titulos_recibidos = obtener_novedades_respuesta.map { |novedad| novedad['titulo'] }
  titulos_fecha = @peliculas_por_fecha.fetch(fecha)
  expect(titulos_recibidos.uniq.size).to eq(titulos_recibidos.size)
  expect(titulos_recibidos).to all(satisfy { |titulo| titulos_fecha.include?(titulo) })
end

Entonces('todas son episodios cargados el {string}') do |fecha|
  claves_recibidas = obtener_novedades_respuesta.map do |novedad|
    [novedad['titulo'], novedad['nombre_episodio']]
  end
  claves_fecha = @episodios_por_fecha.fetch(fecha)
  expect(claves_recibidas.uniq.size).to eq(claves_recibidas.size)
  expect(claves_recibidas).to all(satisfy { |clave| claves_fecha.include?(clave) })
end

Entonces('la consulta falla indicando que no hay novedades') do
  expect(@response.status).to eq(404)
  expect(JSON.parse(@response.body)['error']).to match(/no hay novedades/i)
end
