class Novedad
  SEPARADOR = ' - '.freeze

  def initialize(datos)
    @titulo = datos['titulo']
    @nombre_episodio = datos['nombre_episodio']
    @episodio = datos['episodio']
    @temporada = datos['temporada']
  end

  def to_s
    return @titulo if @episodio.nil?

    partes = ["Episodio #{@episodio}: #{@nombre_episodio}"]
    partes << "Temporada #{@temporada}" unless @temporada.nil?
    partes << @titulo
    partes.join(SEPARADOR)
  end
end
