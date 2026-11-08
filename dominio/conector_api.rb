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
    @cliente.get("usuarios/#{chat_id}")
    nil
  end
end
