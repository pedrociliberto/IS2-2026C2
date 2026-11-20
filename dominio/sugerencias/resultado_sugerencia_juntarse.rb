class ResultadoSugerenciaJuntarse
  attr_reader :pelicula, :vio_contenido

  def initialize(pelicula, vio_contenido)
    @pelicula = pelicula
    @vio_contenido = vio_contenido
  end

  def ==(other)
    other.is_a?(ResultadoSugerenciaJuntarse) &&
      pelicula == other.pelicula &&
      vio_contenido == other.vio_contenido
  end
end
