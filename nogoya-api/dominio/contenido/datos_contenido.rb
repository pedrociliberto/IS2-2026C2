class DatosContenido
  attr_reader :identificador, :titulo, :genero, :anio, :id_externo

  def initialize(identificador, titulo, genero, anio, id_externo = nil)
    @identificador = identificador
    @titulo = titulo
    @genero = genero
    @anio = anio
    @id_externo = id_externo
  end
end
