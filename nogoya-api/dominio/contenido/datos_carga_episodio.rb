class DatosCargaEpisodio
  attr_reader :datos_contenido, :datos_episodio

  def initialize(datos_contenido, datos_episodio)
    @datos_contenido = datos_contenido
    @datos_episodio = datos_episodio
  end
end
