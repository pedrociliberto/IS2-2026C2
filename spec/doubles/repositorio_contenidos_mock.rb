class RepositorioContenidosMock
  def initialize
    @contenidos = []
  end

  def save(contenido)
    @contenidos << contenido unless @contenidos.include?(contenido)
    contenido
  end

  def buscar_por_identificador(identificador)
    @contenidos.find { |contenido| contenido.identificador == identificador }
  end

  def all
    @contenidos.dup
  end

  def obtener_peliculas
    @contenidos.select { |contenido| contenido.is_a?(Pelicula) }
  end

  def obtener_series
    @contenidos.select { |contenido| contenido.is_a?(Serie) }
  end

  def obtener_miniseries
    @contenidos.select { |contenido| contenido.is_a?(Miniserie) }
  end

  def buscar_contenido_o_episodio(identificador)
    buscar_por_identificador(identificador) || buscar_episodio(identificador)
  end

  def identificador_en_uso?(identificador)
    @contenidos.any? do |contenido|
      contenido.identificador == identificador || tiene_episodio?(contenido, identificador)
    end
  end

  private

  def buscar_episodio(identificador)
    episodios = @contenidos.select { |contenido| contenido.respond_to?(:episodios) }
                           .flat_map(&:episodios)
    episodios.find { |episodio| episodio.identificador == identificador }
  end

  def tiene_episodio?(contenido, identificador)
    contenido.respond_to?(:episodios) &&
      contenido.episodios.any? { |episodio| episodio.identificador == identificador }
  end
end
