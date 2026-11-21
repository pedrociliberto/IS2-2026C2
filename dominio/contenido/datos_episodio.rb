class DatosEpisodio
  attr_reader :identificador, :numero, :nombre, :temporada

  def initialize(identificador, numero, nombre, temporada)
    @identificador = identificador
    @numero = numero
    @nombre = nombre
    @temporada = temporada
  end
end
