require 'sinatra'

MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO = 'contenido no encontrado'.freeze
MSJ_DE_ERROR_NO_SE_PUEDE_PROCESAR_LOTE = 'No se pudo procesar el lote completo de contenidos'.freeze
MSJ_DE_ERROR_TIPO_INCORRECTO = 'El tipo de contenido no coincide con la ruta utilizada'.freeze

def construir_sistema_catalogo
  SistemaCatalogo.new(settings.repositorio_contenidos, settings.conector_catalogo,
                      settings.proveedor_fecha)
end

configure do
  set :sistema_catalogo, construir_sistema_catalogo
end

def sistema_catalogo
  settings.sistema_catalogo
end

post '/peliculas' do
  logger.debug("POST /peliculas: #{@params}")
  lote = armar_lote(contenidos.map { |item| datos_pelicula(item) })
  responder_carga(sistema_catalogo.cargar_lote_peliculas(lote))
end

post '/series/episodios' do
  logger.debug("POST /series/episodios: #{@params}")
  lote = armar_lote(contenidos.map { |item| datos_carga_episodio(item) })
  responder_carga(sistema_catalogo.cargar_lote_episodios_de_serie(lote))
end

post '/miniseries/episodios' do
  logger.debug("POST /miniseries/episodios: #{@params}")
  lote = armar_lote(contenidos.map { |item| datos_carga_episodio(item) })
  responder_carga(sistema_catalogo.cargar_lote_episodios_de_miniserie(lote))
end

get '/peliculas/:identificador' do |identificador|
  contenido = procesar_obtencion_contenido(identificador, Pelicula::TIPO)

  status :ok
  {
    id_contenido: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen
  }.to_json
end

get '/series/:identificador' do |identificador|
  contenido = procesar_obtencion_contenido(identificador, Serie::TIPO)

  status :ok
  {
    id_contenido: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen,
    temporadas: contenido.temporadas,
    episodios: contenido.episodios.map do |episodio|
      { id_episodio: episodio.identificador, numero_episodio: episodio.numero,
        nombre_capitulo: episodio.nombre, temporada: episodio.temporada,
        resumen: contenido.resumen }
    end
  }.to_json
end

get '/miniseries/:identificador' do |identificador|
  contenido = procesar_obtencion_contenido(identificador, Miniserie::TIPO)

  status :ok
  {
    id_contenido: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen,
    episodios: contenido.episodios.map do |episodio|
      { id_episodio: episodio.identificador, numero_episodio: episodio.numero,
        nombre_capitulo: episodio.nombre, resumen: contenido.resumen }
    end
  }.to_json
end

get '/novedades/peliculas' do
  logger.debug("GET /novedades/peliculas: #{params}")
  novedades = sistema_catalogo.novedades_para(Pelicula::TIPO)

  status :ok
  { novedades: novedades.map { |novedad| datos_novedad(novedad) } }.to_json
rescue SinNovedadesError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/novedades/series' do
  logger.debug("GET /novedades/series: #{params}")
  novedades = sistema_catalogo.novedades_para(Serie::TIPO)

  status :ok
  { novedades: novedades.map { |novedad| datos_novedad(novedad) } }.to_json
rescue SinNovedadesError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

get '/novedades/miniseries' do
  logger.debug("GET /novedades/miniseries: #{params}")
  novedades = sistema_catalogo.novedades_para(Miniserie::TIPO)

  status :ok
  { novedades: novedades.map { |novedad| datos_novedad(novedad) } }.to_json
rescue SinNovedadesError => e
  responder_error(e.message, STATUS_NOT_FOUND)
end

helpers do # Helpers para procesamiento de contenido
  def procesar_obtencion_contenido(identificador, tipo_contenido)
    logger.debug("GET #{request.path_info}: #{@params}")
    validar_test_features
    contenido = sistema_catalogo.buscar_contenido(identificador)
    responder_error(MSJ_DE_ERROR_CONTENIDO_NO_ENCONTRADO, STATUS_NOT_FOUND) if contenido.nil?
    unless coincide_tipo_contenido?(contenido, tipo_contenido)
      responder_error(MSJ_DE_ERROR_TIPO_INCORRECTO,
                      STATUS_BAD_REQUEST)
    end
    contenido
  end

  def coincide_tipo_contenido?(contenido, tipo_contenido)
    contenido.tipo == tipo_contenido
  end

  def contenidos
    @params[:contenidos] || []
  end

  def datos_contenido(item)
    DatosContenido.new(item[:id_serie], item[:titulo_serie], item[:genero],
                       item[:anio_episodio], item[:id_omdb])
  end

  def datos_episodio(item)
    DatosEpisodio.new(item[:id_episodio], item[:numero_episodio],
                      item[:nombre_capitulo], item[:temporada])
  end
end

helpers do # Helpers para procesamiento de lotes de contenido
  def armar_lote(datos)
    lote = LoteContenidos.new(@params[:total])
    datos.each { |dato| lote.agregar(dato) }
    lote
  end

  def datos_pelicula(item)
    DatosContenido.new(item[:id_pelicula], item[:titulo], item[:genero], item[:anio],
                       item[:id_omdb])
  end

  def datos_carga_episodio(item)
    DatosCargaEpisodio.new(datos_contenido(item), datos_episodio(item))
  end

  def responder_carga(resultado)
    if resultado.completo?
      status STATUS_CREATED
      { procesados: resultado.procesados, total: resultado.total_esperado }.to_json
    else
      status STATUS_BAD_REQUEST
      { error: resultado.errores.first || MSJ_DE_ERROR_NO_SE_PUEDE_PROCESAR_LOTE,
        errores: resultado.errores, procesados: resultado.procesados,
        total: resultado.total_esperado }.to_json
    end
  end
end

helpers do # Helpers para procesamiento de novedades
  def datos_novedad(novedad)
    { titulo: novedad.titulo,
      nombre_episodio: novedad.nombre_episodio,
      episodio: novedad.episodio,
      temporada: novedad.temporada }.compact
  end
end
