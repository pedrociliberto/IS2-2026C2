class ContenidoInvalidoError < StandardError
end

class EpisodioYaRegistradoError < ContenidoInvalidoError
  def initialize
    super('El episodio ya está registrado')
  end
end
