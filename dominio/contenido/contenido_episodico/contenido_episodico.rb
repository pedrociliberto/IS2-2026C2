require_relative '../contenido'
require_relative '../../errores/errores_contenido'

class ContenidoEpisodico < Contenido
  attr_reader :episodios

  def initialize(identificador, titulo, genero, anio)
    super
    @episodios = []
  end

  def agregar_episodio(episodio)
    raise EpisodioYaRegistradoError if tiene_episodio?(episodio.identificador)
    raise EpisodioRepetidoError if tiene_numero_en_temporada?(episodio.numero, episodio.temporada)

    @episodios << episodio
  end

  private

  def tiene_episodio?(identificador)
    @episodios.any? { |episodio| episodio.identificador == identificador }
  end

  def tiene_numero_en_temporada?(numero, temporada)
    @episodios.any? { |episodio| episodio.numero == numero && episodio.temporada == temporada }
  end
end
