require_relative './abstract_repository'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Pelicula'

  def initialize(repositorio_episodios)
    super()
    @repositorio_episodios = repositorio_episodios
  end

  def save(contenido)
    super
    guardar_episodios(contenido) if contenido.is_a?(ContenidoEpisodico)
    contenido
  end

  def buscar_por_identificador(identificador)
    fila = dataset.where(identificador:).first
    return nil if fila.nil?

    load_object(fila)
  end

  def identificador_en_uso?(identificador)
    !dataset.where(identificador:).empty? || @repositorio_episodios.existe?(identificador)
  end

  def buscar_episodio(identificador)
    @repositorio_episodios.buscar_por_identificador(identificador)
  end

  def buscar_contenido_o_episodio(identificador)
    buscar_por_identificador(identificador) || buscar_episodio(identificador)
  end

  def obtener_peliculas
    load_collection(dataset.where(tipo: Pelicula::TIPO).all)
  end

  def obtener_series
    load_collection(dataset.where(tipo: Serie::TIPO).all)
  end

  def obtener_miniseries
    load_collection(dataset.where(tipo: Miniserie::TIPO).all)
  end

  protected

  def load_object(fila)
    contenido = instanciar_contenido(fila)
    contenido.id = fila[:id]
    contenido.id_externo = fila[:id_externo]
    contenido.resumen = fila[:resumen]
    cargar_episodios(contenido) if contenido.is_a?(ContenidoEpisodico)
    contenido
  end

  def instanciar_contenido(fila)
    clase = clase_segun_tipo(fila[:tipo])
    args = [fila[:identificador], fila[:titulo], fila[:genero], fila[:anio]]
    args << fila[:fecha_carga] if fila[:tipo] == Pelicula::TIPO
    clase.new(*args)
  end

  def clase_segun_tipo(tipo)
    { Pelicula::TIPO => Pelicula, Serie::TIPO => Serie, Miniserie::TIPO => Miniserie }.fetch(tipo)
  end

  def guardar_episodios(serie)
    episodios_nuevos = serie.episodios.select { |episodio| episodio.id.nil? }
    episodios_nuevos.each { |episodio| @repositorio_episodios.guardar(episodio, serie) }
  end

  def cargar_episodios(serie)
    @repositorio_episodios.episodios_de(serie).each { |episodio| serie.agregar_episodio(episodio) }
  end

  def changeset(contenido)
    {
      identificador: contenido.identificador,
      tipo: contenido.tipo,
      titulo: contenido.titulo,
      genero: contenido.genero,
      anio: contenido.anio,
      id_externo: contenido.id_externo,
      resumen: contenido.resumen,
      fecha_carga: (contenido.fecha_carga if contenido.is_a?(Pelicula))
    }
  end
end
