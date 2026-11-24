require_relative '../novedades/novedades_peliculas'
require_relative '../novedades/novedades_contenido_episodico'

class SistemaCatalogo
  def initialize(repositorio_contenidos, conector_catalogo, proveedor_fecha)
    @repositorio_contenidos = repositorio_contenidos
    @conector_catalogo = conector_catalogo
    @proveedor_fecha = proveedor_fecha
  end

  def buscar_contenido(identificador)
    @repositorio_contenidos.buscar_por_identificador(identificador)
  end

  def cargar_episodio_de_serie(datos_serie, datos_episodio)
    serie = Serie.obtener_para(datos_serie, @repositorio_contenidos)
    serie.completar_con_catalogo(datos_serie.id_externo, @conector_catalogo)
    episodio = Episodio.crear_para(datos_episodio, fecha_actual, @repositorio_contenidos)
    cargar_episodio(serie, episodio)
  end

  def cargar_episodio_de_miniserie(datos_miniserie, datos_episodio)
    miniserie = Miniserie.obtener_para(datos_miniserie, @repositorio_contenidos)
    miniserie.completar_con_catalogo(datos_miniserie.id_externo, @conector_catalogo)
    episodio = Episodio.crear_para(DatosEpisodio.new(datos_episodio.identificador,
                                                     datos_episodio.numero,
                                                     datos_episodio.nombre, nil),
                                   fecha_actual, @repositorio_contenidos)
    cargar_episodio(miniserie, episodio)
  end

  def cargar_pelicula(identificador, titulo, genero, anio, id_externo = nil)
    datos = DatosContenido.new(identificador, titulo, genero, anio, id_externo)
    pelicula = Pelicula.crear_para(datos, fecha_actual, @repositorio_contenidos)
    pelicula.completar_con_catalogo(id_externo, @conector_catalogo)
    guardar_contenido(pelicula)
  end

  def novedades_para(tipo)
    contenidos = @repositorio_contenidos.obtener_por_tipo(tipo)
    clases_de_novedades.fetch(tipo).new(contenidos).obtener
  end

  private

  def fecha_actual
    @proveedor_fecha.hoy
  end

  def clases_de_novedades
    { Pelicula::TIPO => NovedadesPeliculas,
      Serie::TIPO => NovedadesContenidoEpisodico,
      Miniserie::TIPO => NovedadesContenidoEpisodico }
  end

  def cargar_episodio(contenido, episodio)
    contenido.agregar_episodio(episodio)
    guardar_contenido(contenido)
  end

  def guardar_contenido(contenido)
    @repositorio_contenidos.save(contenido)
  end
end
