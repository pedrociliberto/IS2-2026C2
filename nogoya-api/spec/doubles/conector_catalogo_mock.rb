class ConectorCatalogoMock
  def initialize
    @resumenes = {}
  end

  def agregar_resumen(id_externo, resumen)
    @resumenes[id_externo] = resumen
  end

  def resumen_de(id_externo)
    @resumenes[id_externo]
  end
end
