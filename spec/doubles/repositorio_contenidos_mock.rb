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

  def identificador_en_uso?(identificador)
    @contenidos.any? do |contenido|
      contenido.identificador == identificador || tiene_episodio?(contenido, identificador)
    end
  end

  private

  def tiene_episodio?(contenido, identificador)
    contenido.respond_to?(:episodios) &&
      contenido.episodios.any? { |episodio| episodio.identificador == identificador }
  end
end
