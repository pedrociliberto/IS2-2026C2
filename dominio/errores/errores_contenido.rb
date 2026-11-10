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
