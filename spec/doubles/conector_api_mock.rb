class ConectorApiMock
  EMAIL_VALIDO_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i

  def initialize
    @usuarios = {}
    @datos_usuario = {}
  end

  def recuperar_usuario_con_chat_id(chat_id)
    @usuarios[chat_id]
  end

  def recuperar_datos_usuario(usuario)
    @datos_usuario[usuario.chat_id]
  end

  def guardar_usuario(usuario)
    @usuarios[usuario.chat_id] = usuario
  end

  def registrar_datos_usuario(usuario, datos_registro)
    validar_datos_registro(datos_registro)
    @datos_usuario[usuario.chat_id] = datos_registro
  end

  private

  def validar_datos_registro(datos_registro)
    raise EmailInvalidoError, 'Formato de correo electrónico inválido' unless datos_registro.email =~ EMAIL_VALIDO_REGEX
    if nombre_o_apellido_vacio?(datos_registro)
      raise NombreApellidoVacioError,
            'debe ser una cadena válida'
    end
  end

  def nombre_o_apellido_vacio?(datos_registro)
    datos_registro.nombre.nil? || datos_registro.nombre.strip.empty? || datos_registro.apellido.nil? || datos_registro.apellido.strip.empty?
  end
end
