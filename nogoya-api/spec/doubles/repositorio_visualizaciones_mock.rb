class RepositorioVisualizacionesMock
  def initialize
    @visualizaciones = []
  end

  def save(visualizacion)
    @visualizaciones << visualizacion
    visualizacion
  end

  def all
    @visualizaciones
  end

  def buscar_por_usuario(usuario)
    @visualizaciones.select { |visualizacion| visualizacion.usuario == usuario }
  end
end
