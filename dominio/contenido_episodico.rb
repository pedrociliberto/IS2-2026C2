require_relative './contenido'

class ContenidoEpisodico < Contenido
  attr_reader :episodios

  def initialize(identificador, titulo, genero, anio)
    super
    @episodios = []
  end

  def agregar_episodio(episodio)
    @episodios << episodio
  end
end
