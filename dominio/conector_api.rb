require 'faraday'

class ConectorApi
  def initialize(url_base)
    @cliente = Faraday.new(url: url_base) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
    end
  end

  def recuperar_usuario_con_chat_id(chat_id)
    respuesta = @cliente.get("usuarios/#{chat_id}")
    return nil if respuesta.status == 404

    Usuario.new(respuesta.body['chat_id'], respuesta.body['estado'].to_sym)
  end

  def guardar_usuario(usuario)
    @cliente.put("usuarios/#{usuario.chat_id}", { estado: usuario.estado })
  end

  def registrar_datos_usuario(usuario, datos_registro)
    @cliente.patch("usuarios/#{usuario.chat_id}", {
                     nombre: datos_registro.nombre,
                     apellido: datos_registro.apellido,
                     email: datos_registro.email,
                     estado: usuario.estado
                   })
  end
end
