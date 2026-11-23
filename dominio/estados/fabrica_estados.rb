class FabricaEstados
  ESTADO_DISPONIBLE = :disponible
  ESTADO_REGISTRANDO = :registrando
  ESTADO_CALIFICANDO = :calificando

  def self.estado_para(tipo_de_estado)
    case tipo_de_estado
    when ESTADO_DISPONIBLE
      EstadoDisponible.new
    when ESTADO_REGISTRANDO
      EstadoRegistrando.new
    when ESTADO_CALIFICANDO
      EstadoCalificando.new
    else
      raise NoHayProcesamientoParaEstadoError
    end
  end
end
