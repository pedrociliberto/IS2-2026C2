class SugerenciaJuntarse
  attr_reader :titulo

  def initialize(titulo, otro_usuario_vio_contenido)
    @titulo = titulo
    @otro_usuario_vio_contenido = otro_usuario_vio_contenido
  end

  def hay_sugerencia?
    !@titulo.nil?
  end

  def otro_usuario_vio_contenido?
    @otro_usuario_vio_contenido
  end
end
