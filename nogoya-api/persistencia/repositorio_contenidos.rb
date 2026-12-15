require_relative './abstract_repository'
require_relative './repositorio_episodios'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Contenido'

  CONSTRUCTOR_SEGUN_TIPO = {
    Pelicula::TIPO => :instanciar_pelicula,
    Serie::TIPO => :instanciar_serie,
    Miniserie::TIPO => :instanciar_miniserie
  }.freeze

  def initialize
    super
    @repositorio_episodios = RepositorioEpisodios.new
  end

  def save(contenido)
    super
    guardar_episodios(contenido)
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

  def obtener_por_tipo(tipo)
    load_collection(dataset.where(tipo:).all)
  end

  protected

  def load_object(fila)
    contenido = instanciar_contenido(fila)
    contenido.id = fila[:id]
    contenido.id_externo = fila[:id_externo]
    contenido.resumen = fila[:resumen]
    cargar_episodios(contenido) if contenido.tiene_episodios?
    contenido
  end

  def instanciar_contenido(fila)
    send(CONSTRUCTOR_SEGUN_TIPO.fetch(fila[:tipo]), fila)
  end

  def instanciar_pelicula(fila)
    Pelicula.new(*datos_catalogo(fila), fila[:fecha_carga])
  end

  def instanciar_serie(fila)
    Serie.new(*datos_catalogo(fila))
  end

  def instanciar_miniserie(fila)
    Miniserie.new(*datos_catalogo(fila))
  end

  def datos_catalogo(fila)
    [fila[:identificador], fila[:titulo], fila[:genero], fila[:anio]]
  end

  def guardar_episodios(contenido)
    episodios_nuevos = contenido.episodios.select { |episodio| episodio.id.nil? }
    episodios_nuevos.each do |episodio|
      episodio.contenido_id = contenido.id
      @repositorio_episodios.save(episodio)
    end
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
      fecha_carga: contenido.fecha_carga
    }
  end
end
