class Novedad
  def initialize(datos)
    @titulo = datos['titulo']
    @nombre_episodio = datos['nombre_episodio']
    @episodio = datos['episodio']
    @temporada = datos['temporada']
  end

  def to_s
    return @titulo if @episodio.nil?

    "Episodio #{@episodio}: #{@nombre_episodio} - Temporada #{@temporada} - #{@titulo}"
  end
end
