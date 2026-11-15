class SugerenciaDistender
  GENERO_LLUVIA = 'Drama'.freeze

  def self.sugerir(contenidos, contenidos_vistos, lloviendo)
    new(contenidos, contenidos_vistos, lloviendo).sugerir
  end

  def initialize(contenidos, contenidos_vistos, lloviendo)
    @contenidos = contenidos
    @contenidos_vistos = contenidos_vistos
    @lloviendo = lloviendo
  end

  def sugerir
    if @lloviendo
      @contenidos.select { |contenido| contenido.genero.casecmp?(GENERO_LLUVIA) }
    else
      @contenidos.select { |contenido| contenido.genero.casecmp?(GENERO_LLUVIA) == false }
    end
  end
end
