require 'sinatra'

post '/peliculas' do
  logger.debug("POST /peliculas: #{@params}")
  procesar_lote do |item|
    sistema_catalogo.cargar_pelicula(item[:id_pelicula], item[:titulo],
                                     item[:genero], item[:anio], item[:id_omdb])
  end
end

post '/series/episodios' do
  logger.debug("POST /series/episodios: #{@params}")
  procesar_lote do |item|
    sistema_catalogo.cargar_episodio_de_serie(datos_contenido(item), datos_episodio(item))
  end
end

post '/miniseries/episodios' do
  logger.debug("POST /miniseries/episodios: #{@params}")
  procesar_lote do |item|
    sistema_catalogo.cargar_episodio_de_miniserie(datos_contenido(item), datos_episodio(item))
  end
end

get '/peliculas/:identificador' do |identificador|
  logger.debug("GET /peliculas/#{identificador}: #{@params}")
  contenido = procesar_obtencion_contenido(identificador, 'peliculas')

  status :ok
  {
    id: contenido.identificador,
    tipo: contenido.tipo,
    titulo: contenido.titulo,
    genero: contenido.genero,
    anio: contenido.anio,
    resumen: contenido.resumen
  }.to_json
end

get '/series/:identificador' do |identificador|
  logger.debug("GET /series/#{identificador}: #{@params}")
  contenido = procesar_obtencion_contenido(identificador, 'series')

  status :ok
  {
    id: contenido.identificador,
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
  logger.debug("GET /miniseries/#{identificador}: #{@params}")
  contenido = procesar_obtencion_contenido(identificador, 'miniseries')

  status :ok
  {
    id: contenido.identificador,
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
