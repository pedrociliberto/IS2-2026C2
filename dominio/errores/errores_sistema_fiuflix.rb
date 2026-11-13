class NoHayProcesamientoParaEstadoError < StandardError
  def initialize
    super('No hay un procesamiento definido para el estado del usuario')
  end
end
