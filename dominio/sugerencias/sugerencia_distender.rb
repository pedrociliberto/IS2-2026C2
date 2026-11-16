class SugerenciaDistender
  GENERO_LLUVIA = 'Drama'.freeze
  LIMITE_SUGERENCIAS = 3
  FIN_FALTANTES = 0
  PRIORIDAD = [Pelicula::TIPO, Serie::TIPO, Miniserie::TIPO].freeze

  def self.sugerir(contenidos, contenidos_vistos, lloviendo)
    new(contenidos, contenidos_vistos, lloviendo).sugerir
  end

  def initialize(contenidos, contenidos_vistos, lloviendo)
    @contenidos = contenidos
    @contenidos_vistos = contenidos_vistos
    @lloviendo = lloviendo
  end

  def sugerir
    disponibles = filtrar_no_vistos(@contenidos)
    acordes_a_clima = filtrar_por_clima(disponibles)
    seleccionar_por_prioridad(acordes_a_clima)
  end

  private

  def filtrar_no_vistos(contenidos)
    ids_vistos = @contenidos_vistos.map(&:identificador).to_set
    contenidos.reject { |contenido| ids_vistos.include?(contenido.identificador) }
  end

  def filtrar_por_clima(contenidos)
    if @lloviendo
      contenidos.select { |contenido| drama?(contenido) }
    else
      contenidos.reject { |contenido| drama?(contenido) }
    end
  end

  def drama?(contenido)
    contenido.genero.casecmp?(GENERO_LLUVIA)
  end

  def seleccionar_por_prioridad(contenidos)
    agrupados_por_tipo = contenidos.group_by(&:tipo)
    PRIORIDAD.each_with_object([]) do |tipo, resultado|
      faltantes = LIMITE_SUGERENCIAS - resultado.size
      break resultado if faltantes <= FIN_FALTANTES

      candidatos = agrupados_por_tipo.fetch(tipo, [])

      resultado.concat(candidatos.sample(faltantes))
    end
  end
end
