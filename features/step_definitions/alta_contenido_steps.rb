require 'erb'

HEADERS_JSON = { 'Content-Type' => 'application/json', 'X-API-KEY' => API_KEY_VALIDA }.freeze

PELICULA_POR_DEFECTO = {
  id_pelicula: 'PELI001', titulo: 'Inception', genero: 'Ciencia ficción', anio: 2010
}.freeze

SERIE_POR_DEFECTO = {
  id_serie: 'SER001', id_episodio: 'EP001', titulo_serie: 'El Mentalista', genero: 'Policial',
  temporada: 1, numero_episodio: 1, nombre_capitulo: 'Episodio', anio_episodio: 2008
}.freeze

MINISERIE_POR_DEFECTO = {
  id_serie: 'MINI001', id_episodio: 'MEP001', titulo_serie: 'Gambito de Dama', genero: 'Drama',
  numero_episodio: 1, nombre_capitulo: 'Episodio', anio_episodio: 2020
}.freeze

CAMPOS_PELICULA = {
  'identificador' => :id_pelicula, 'título' => :titulo, 'género' => :genero, 'año' => :anio
}.freeze

CAMPOS_EPISODIO = {
  'identificador de serie' => :id_serie, 'identificador' => :id_episodio,
  'título' => :titulo_serie, 'género' => :genero, 'año' => :anio_episodio,
  'temporada' => :temporada, 'número' => :numero_episodio, 'nombre' => :nombre_capitulo
}.freeze

def enviar_pelicula(pelicula)
  @pelicula = pelicula
  @id_contenido = pelicula[:id_pelicula]
  payload = {
    total: 1,
    contenidos: [pelicula]
  }
  @response = Faraday.post('/peliculas', payload.to_json, HEADERS_JSON)
end

def cargar_pelicula(id, titulo, genero, anio)
  enviar_pelicula({ id_pelicula: id, titulo:, genero:, anio: })
end

def cargar_episodio(ruta, episodio)
  @id_serie = @id_contenido = episodio[:id_serie]
  @id_episodio = episodio[:id_episodio]
  payload = {
    total: 1,
    contenidos: [episodio]
  }
  @response = Faraday.post(ruta, payload.to_json, HEADERS_JSON)
end

def cargar_episodio_de_serie(episodio)
  cargar_episodio('/series/episodios', episodio)
end

def cargar_episodio_de_miniserie(episodio)
  cargar_episodio('/miniseries/episodios', episodio)
end

def registrar_episodio_de_serie(episodio)
  cargar_episodio_de_serie(episodio)
  expect(@response.status).to eq(201)
end

def ruta_pelicula(id)
  "/peliculas/#{ERB::Util.url_encode(id)}"
end

def ruta_serie(id)
  "/series/#{ERB::Util.url_encode(id)}"
end

def ruta_miniserie(id)
  "/miniseries/#{ERB::Util.url_encode(id)}"
end

def obtener_contenido(ruta_contenido)
  respuesta = Faraday.get(ruta_contenido)
  expect(respuesta.status).to eq(200)
  JSON.parse(respuesta.body)
end

def obtener_pelicula(id_pelicula)
  obtener_contenido(ruta_pelicula(id_pelicula))
end

def obtener_serie(id_serie)
  obtener_contenido(ruta_serie(id_serie))
end

def obtener_miniserie(id_miniserie)
  obtener_contenido(ruta_miniserie(id_miniserie))
end

def episodios_de(id_serie)
  obtener_serie(id_serie)['episodios']
end

def buscar_episodio(id_serie, id_episodio)
  episodios_de(id_serie).find { |episodio| episodio['id_episodio'] == id_episodio }
end

def buscar_episodio_miniserie(id_serie, id_episodio)
  obtener_miniserie(id_serie)['episodios'].find do |episodio|
    episodio['id_episodio'] == id_episodio
  end
end

Dado('que no existe contenido registrado con identificador {string}') do |id|
  expect(Faraday.get(ruta_pelicula(id)).status).to eq(404)
  expect(Faraday.get(ruta_serie(id)).status).to eq(404)
  expect(Faraday.get(ruta_miniserie(id)).status).to eq(404)
end

Dado('que existe una película registrada con identificador {string}') do |id|
  cargar_pelicula(id, 'Inception', 'Ciencia ficción', 2010)
  expect(@response.status).to eq(201)
end

Dado(
  'que existe la serie {string} con el episodio {string} número {int} de la temporada {int}'
) do |id_serie, id_episodio, numero, temporada|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: numero, temporada:)
  registrar_episodio_de_serie(episodio)
end

Dado(
  'que la serie {string} tiene registrado el episodio {string} número {int} de la temporada {int}'
) do |id_serie, id_episodio, numero, temporada|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: numero, temporada:)
  registrar_episodio_de_serie(episodio)
end

Dado('que la serie {string} tiene registrado el episodio {string}') do |id_serie, id_episodio|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: 1, temporada: 1)
  registrar_episodio_de_serie(episodio)
end

Dado(
  'que existe la serie {string} con episodios solo de la temporada {int}'
) do |id_serie, temporada|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: 'EP301', numero_episodio: 1,
                                     temporada:)
  registrar_episodio_de_serie(episodio)
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: 'EP302', numero_episodio: 2,
                                     temporada:)
  registrar_episodio_de_serie(episodio)
end

Dado(
  'que existe la serie {string} con título {string} y género {string}'
) do |id_serie, titulo, genero|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: 'EP001', numero_episodio: 1,
                                     temporada: 1, titulo_serie: titulo, genero:)
  registrar_episodio_de_serie(episodio)
end

Cuando(
  'Netflix carga una película con identificador {string}, título {string}, ' \
  'género {string} y año {int}'
) do |id, titulo, genero, anio|
  cargar_pelicula(id, titulo, genero, anio)
end

Cuando(
  'Netflix carga una película con identificador {string} y título {string}'
) do |id, titulo|
  cargar_pelicula(id, titulo, 'Ciencia ficción', 2010)
end

Cuando('Netflix carga una película con identificador {string}') do |id|
  cargar_pelicula(id, 'Inception', 'Ciencia ficción', 2010)
end

Cuando(/^Netflix carga una película sin (identificador|título|género|año)$/) do |campo|
  enviar_pelicula(PELICULA_POR_DEFECTO.except(CAMPOS_PELICULA.fetch(campo)))
end

Cuando(/^Netflix carga una (película|serie) con año "([^"]*)"$/) do |tipo, anio|
  if tipo == 'película'
    cargar_pelicula('PELI001', 'Inception', 'Ciencia ficción', anio)
  else
    episodio = SERIE_POR_DEFECTO.merge(anio_episodio: anio)
    cargar_episodio_de_serie(episodio)
  end
end

# rubocop:disable Metrics/ParameterLists
Cuando(
  'Netflix carga el episodio {string} número {int} {string} de la temporada {int} de la serie ' \
  '{string}, título {string}, género {string} y año {int}'
) do |id_episodio, numero, nombre, temporada, id_serie, titulo, genero, anio|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: numero,
                                     nombre_capitulo: nombre, temporada:, titulo_serie: titulo,
                                     genero:, anio_episodio: anio)
  cargar_episodio_de_serie(episodio)
end
# rubocop:enable Metrics/ParameterLists

Cuando(
  'Netflix carga el episodio {string} número {int} {string} de la temporada {int} ' \
  'de la serie {string}'
) do |id_episodio, numero, nombre, temporada, id_serie|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: numero,
                                     nombre_capitulo: nombre, temporada:)
  cargar_episodio_de_serie(episodio)
end

Cuando(
  'Netflix carga el episodio {string} número {int} de la temporada {int} de la serie {string}'
) do |id_episodio, numero, temporada, id_serie|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: numero, temporada:)
  cargar_episodio_de_serie(episodio)
end

Cuando('Netflix carga el episodio {string} de la serie {string}') do |id_episodio, id_serie|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: 2, temporada: 1)
  cargar_episodio_de_serie(episodio)
end

Cuando(
  'Netflix carga el episodio {string} de la serie {string}, título {string} y género {string}'
) do |id_episodio, id_serie, titulo, genero|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: 2, temporada: 1,
                                     titulo_serie: titulo, genero:)
  cargar_episodio_de_serie(episodio)
end

Cuando('Netflix carga un episodio de la serie {string}') do |id_serie|
  episodio = SERIE_POR_DEFECTO.merge(id_serie:)
  cargar_episodio_de_serie(episodio)
end

Cuando(
  /^Netflix carga un episodio de la (serie|miniserie) "([^"]*)" sin (.+)$/
) do |tipo, id_serie, campo|
  clave = CAMPOS_EPISODIO.fetch(campo)
  if tipo == 'serie'
    cargar_episodio_de_serie(SERIE_POR_DEFECTO.merge(id_serie:).except(clave))
  else
    cargar_episodio_de_miniserie(MINISERIE_POR_DEFECTO.merge(id_serie:).except(clave))
  end
end

# rubocop:disable Metrics/ParameterLists
Cuando(
  'Netflix carga el episodio {string} número {int} {string} de la miniserie {string}, ' \
  'título {string}, género {string} y año {int}'
) do |id_episodio, numero, nombre, id_serie, titulo, genero, anio|
  episodio = MINISERIE_POR_DEFECTO.merge(id_serie:, id_episodio:, numero_episodio: numero,
                                         nombre_capitulo: nombre, titulo_serie: titulo, genero:,
                                         anio_episodio: anio)
  cargar_episodio_de_miniserie(episodio)
end

Cuando(
  'Netflix indica que va a cargar {int} episodios de la serie {string} ' \
  'y envía {int} episodios válidos y {int} sin nombre'
) do |total, id_serie, validos, invalidos|
  @id_serie = id_serie
  lote = []
  validos.times do |i|
    lote << SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: "EP00#{i + 1}", numero_episodio: i + 1,
                                    nombre_capitulo: "Episodio #{i + 1}")
  end
  invalidos.times do |i|
    lote << SERIE_POR_DEFECTO.merge(id_serie:, id_episodio: "EP00#{validos + i + 1}",
                                    numero_episodio: validos + i + 1, nombre_capitulo: nil)
  end
  payload = {
    total: total,
    contenidos: lote
  }
  @response = Faraday.post('/series/episodios', payload.to_json, HEADERS_JSON)
end

# rubocop:enable Metrics/ParameterLists
Entonces('la película se registra exitosamente en el catálogo') do
  expect(@response.status).to eq(201)
  pelicula = obtener_pelicula(@pelicula[:id_pelicula])
  expect(pelicula).to include('id_contenido' => @pelicula[:id_pelicula],
                              'tipo' => 'pelicula', 'titulo' => @pelicula[:titulo],
                              'genero' => @pelicula[:genero], 'anio' => @pelicula[:anio])
end

Entonces('la serie {string} se registra en el catálogo') do |id_serie|
  expect(@response.status).to eq(201)
  expect(obtener_serie(id_serie)).to include('id_contenido' => id_serie, 'tipo' => 'serie')
end

Entonces('la miniserie {string} se registra en el catálogo') do |id_serie|
  expect(@response.status).to eq(201)
  expect(obtener_miniserie(id_serie)).to include('id_contenido' => id_serie, 'tipo' => 'miniserie')
end

Entonces(
  'el episodio {string} queda asociado a la temporada {int} de la serie'
) do |id_episodio, temporada|
  episodio = buscar_episodio(@id_serie, id_episodio)
  expect(episodio).not_to be_nil
  expect(episodio['temporada']).to eq(temporada)
end

Entonces('el episodio {string} queda asociado a la miniserie') do |id_episodio|
  episodio = buscar_episodio_miniserie(@id_serie, id_episodio)
  expect(episodio).not_to be_nil
  expect(episodio['temporada']).to be_nil
end

Entonces(
  'el episodio {string} se agrega a la temporada {int} de la serie'
) do |id_episodio, temporada|
  expect(@response.status).to eq(201)
  step %(el episodio "#{id_episodio}" queda asociado a la temporada #{temporada} de la serie)
end

Entonces('el episodio {string} se registra exitosamente') do |id_episodio|
  expect(@response.status).to eq(201)
  expect(buscar_episodio(@id_serie, id_episodio)).not_to be_nil
end

Entonces('la serie {string} sigue registrada una única vez') do |id_serie|
  expect(episodios_de(id_serie).size).to eq(2)
end

Entonces(
  'la serie {string} pasa a tener las temporadas {int} y {int}'
) do |id_serie, temporada1, temporada2|
  expect(obtener_serie(id_serie)['temporadas']).to eq([temporada1, temporada2])
end

Entonces('la carga es rechazada') do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).not_to be_nil
end

Entonces('el episodio {string} sigue registrado una única vez') do |id_episodio|
  repeticiones = episodios_de(@id_serie).count do |episodio|
    episodio['id_episodio'] == id_episodio
  end
  expect(repeticiones).to eq(1)
end

Entonces(
  'la temporada {int} de la serie {string} sigue teniendo un único episodio número {int}'
) do |temporada, id_serie, numero|
  repeticiones = episodios_de(id_serie).count do |episodio|
    episodio['temporada'] == temporada && episodio['numero_episodio'] == numero
  end
  expect(repeticiones).to eq(1)
end

Entonces(
  'la serie {string} conserva su título {string} y su género {string}'
) do |id_serie, titulo, genero|
  expect(obtener_serie(id_serie)).to include('titulo' => titulo, 'genero' => genero)
end

Entonces('la película {string} sigue registrada una única vez') do |id|
  expect(obtener_pelicula(id)['titulo']).to eq(PELICULA_POR_DEFECTO[:titulo])
end

Entonces(/^(?:la película|el contenido) no se registra$/) do
  expect(Faraday.get(ruta_pelicula(@id_contenido)).status).to eq(404)
end

Entonces('el episodio no se registra') do
  respuesta = Faraday.get(ruta_serie(@id_serie))
  next if [404, 400].include?(respuesta.status)

  episodios = JSON.parse(respuesta.body)['episodios'] || []
  expect(episodios.map { |episodio| episodio['id_episodio'] }).not_to include(@id_episodio)
end

Entonces('la carga responde con error') do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).not_to be_nil
end

Entonces('los {int} episodios válidos quedan registrados en la serie') do |validos|
  expect(episodios_de(@id_serie).size).to eq(validos)
end

Entonces('se informa que se registraron {int} de {int} contenidos') do |procesados, total|
  cuerpo = JSON.parse(@response.body)
  expect(cuerpo['procesados']).to eq(procesados)
  expect(cuerpo['total']).to eq(total)
end

def conector_catalogo
  Sinatra::Application.settings.conector_catalogo
end

Dado('que OMDb tiene un resumen para el identificador {string}') do |id_omdb|
  @resumen_omdb = "Resumen de #{id_omdb}"
  conector_catalogo.agregar_resumen(id_omdb, @resumen_omdb)
end

Dado('que OMDb no tiene información para el identificador {string}') do |_id_omdb|
  # nada que hacer: el conector no conoce ese identificador
end

Cuando(
  'Netflix carga la película {string} con identificador de OMDb {string}'
) do |titulo, id_omdb|
  enviar_pelicula(PELICULA_POR_DEFECTO.merge(titulo:, id_omdb:))
end

Cuando(
  'Netflix carga el episodio {string} de la temporada {int} de la serie {string} ' \
  'con identificador de OMDb {string}'
) do |id_episodio, temporada, titulo, id_omdb|
  episodio = SERIE_POR_DEFECTO.merge(id_episodio:, temporada:, titulo_serie: titulo, id_omdb:)
  cargar_episodio_de_serie(episodio)
end

Entonces('la película queda registrada con el resumen obtenido de OMDb') do
  expect(@response.status).to eq(201)
  expect(obtener_pelicula(@pelicula[:id_pelicula])['resumen']).to eq(@resumen_omdb)
end

Entonces('la serie queda registrada con el resumen obtenido de OMDb') do
  expect(@response.status).to eq(201)
  expect(obtener_serie(@id_serie)['resumen']).to eq(@resumen_omdb)
end

Entonces('el episodio muestra el resumen de la serie completa') do
  expect(buscar_episodio(@id_serie, @id_episodio)['resumen']).to eq(@resumen_omdb)
end

Entonces('la película se registra exitosamente sin resumen') do
  expect(@response.status).to eq(201)
  expect(obtener_pelicula(@pelicula[:id_pelicula])['resumen']).to be_nil
end
