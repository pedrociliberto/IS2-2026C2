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

def id_serie_para(titulo)
  @series_por_titulo ||= {}
  @series_por_titulo[titulo] ||= "SER#{@series_por_titulo.size + 1}"
end

def id_miniserie_para(titulo)
  @miniseries_por_titulo ||= {}
  @miniseries_por_titulo[titulo] ||= "MINI#{@miniseries_por_titulo.size + 1}"
end

def registrar_episodio_cargado(id_episodio, titulo, nombre_capitulo)
  @episodios_cargados ||= {}
  @episodios_cargados[id_episodio] = { titulo:, nombre_capitulo: }
end

def obtener_novedades_respuesta
  expect(@response.status).to eq(200)
  cuerpo = JSON.parse(@response.body)
  cuerpo.is_a?(Hash) ? cuerpo.fetch('novedades') : cuerpo
end

def verificar_cantidad_de_fecha(cantidad, fecha)
  titulos_recibidos = obtener_novedades_respuesta.map { |novedad| novedad['titulo'] }
  titulos_fecha = @peliculas_por_fecha.fetch(fecha)
  expect((titulos_recibidos & titulos_fecha).size).to eq(cantidad)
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
  'que el {string} se cargó el capítulo {string} número {int} {string} ' \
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
end
# rubocop:enable Metrics/ParameterLists

Dado(
  'que el {string} se cargó el capítulo {string} número {int} {string} ' \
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

Cuando('{string} pide las novedades de {string}') do |email, tipo|
  ruta = "/novedades/#{tipo}?email=#{ERB::Util.url_encode(email)}"
  @response = Faraday.get(ruta, nil, HEADERS_JSON)
end

Entonces('recibe las novedades:') do |table|
  novedades = obtener_novedades_respuesta
  esperadas = table.hashes.map do |fila|
    fila_normalizada = { 'titulo' => fila['titulo'] }
    fila_normalizada['nombre_capitulo'] = fila['nombre_capitulo'] if fila.key?('nombre_capitulo')
    fila_normalizada['capitulo'] = fila['capitulo'].to_i if fila.key?('capitulo')
    fila_normalizada['temporada'] = fila['temporada'].to_i if fila.key?('temporada')
    fila_normalizada
  end
  claves = esperadas.first.keys
  obtenidas = novedades.map { |item| item.slice(*claves) }
  expect(obtenidas).to eq(esperadas)
end

Entonces('recibe {int} novedades') do |cantidad|
  expect(obtener_novedades_respuesta.size).to eq(cantidad)
end

Entonces('las novedades no incluyen el capítulo {string}') do |id_episodio|
  novedades = obtener_novedades_respuesta
  ids = novedades.flat_map { |n| [n['id_episodio'], n['identificador'], n['id']].compact }
  expect(ids).not_to include(id_episodio)
  episodio = @episodios_cargados&.dig(id_episodio)
  if episodio
    expect(novedades).not_to include(
      a_hash_including('titulo' => episodio[:titulo],
                       'nombre_capitulo' => episodio[:nombre_capitulo])
    )
  end
end

Entonces('incluyen las {int} películas cargadas el {string}') do |cantidad, fecha|
  verificar_cantidad_de_fecha(cantidad, fecha)
end

Entonces('incluyen {int} de las películas cargadas el {string}') do |cantidad, fecha|
  verificar_cantidad_de_fecha(cantidad, fecha)
end

Entonces('todas son películas cargadas el {string}') do |fecha|
  titulos_recibidos = obtener_novedades_respuesta.map { |novedad| novedad['titulo'] }
  titulos_fecha = @peliculas_por_fecha.fetch(fecha)
  expect(titulos_recibidos.uniq.size).to eq(titulos_recibidos.size)
  expect(titulos_recibidos).to all(satisfy { |titulo| titulos_fecha.include?(titulo) })
end

Entonces('la consulta falla indicando que no hay novedades') do
  expect(@response.status).to eq(404)
  expect(JSON.parse(@response.body)['error']).to match(/no hay novedades/i)
end
