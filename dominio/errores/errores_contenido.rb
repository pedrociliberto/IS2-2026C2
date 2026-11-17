class ContenidoInvalidoError < StandardError
end

class EpisodioYaRegistradoError < ContenidoInvalidoError
  def initialize
    super('El episodio ya está registrado')
  end
end

class EpisodioRepetidoError < ContenidoInvalidoError
  def initialize
    super('Ya existe un episodio con ese número en esa temporada')
  end
end

class SerieNoCoincideError < ContenidoInvalidoError
  def initialize
    super('Los datos de la serie no coinciden con los registrados')
  end
end

class PeliculaYaRegistradaError < ContenidoInvalidoError
  def initialize
    super('La película ya está registrada')
  end
end

class IdentificadorInvalidoError < ContenidoInvalidoError
  def initialize
    super('El identificador no es válido')
  end
end

class DatosObligatoriosFaltantesError < ContenidoInvalidoError
  def initialize
    super('Faltan datos obligatorios para crear el contenido')
  end
end

class AnioInvalidoError < ContenidoInvalidoError
  def initialize
    super('El año no es válido')
  end
end

class SinNovedadesError < StandardError
  def initialize
    super('No hay novedades del tipo pedido')
  end
end

class ReporteSoloDeObrasError < StandardError
  def initialize
    super('El reporte es solo de películas, series y miniseries')
  end
end
