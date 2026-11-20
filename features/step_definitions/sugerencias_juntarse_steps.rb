def registrar_usuario_con_handle(email, user_handle)
  @chat_id_juntarse = (@chat_id_juntarse || 1000) + 1
  respuesta_put = Faraday.put("/usuarios/#{@chat_id_juntarse}",
                              { estado: 'registrando', user_handle: }.to_json, HEADERS_JSON)
  expect(respuesta_put.status).to eq(200)

  respuesta_patch = Faraday.patch(
    "/usuarios/#{@chat_id_juntarse}",
    { nombre: 'Nombre', apellido: 'Apellido', email:, estado: 'disponible' }.to_json,
    HEADERS_JSON
  )
  expect(respuesta_patch.status).to eq(200)
end

def pedir_sugerencia_juntarse(email, user_handle = nil)
  parametros = { email: }
  parametros[:user_handle] = user_handle unless user_handle.nil?
  query = URI.encode_www_form(parametros)
  @response = Faraday.get("/sugerencias/juntarse?#{query}", nil, HEADERS_JSON)
end

Dado(
  'que existe un usuario registrado en el sistema con mail {string} y usuario de Telegram {string}'
) do |email, user_handle|
  registrar_usuario_con_handle(email, user_handle)
end

Dado(
  'que existe la serie {string} de género {string} con identificador {string} ' \
  'y episodio {string}'
) do |titulo, genero, id_serie, id_episodio|
  episodio = SERIE_POR_DEFECTO.merge(
    id_serie:,
    id_episodio:,
    titulo_serie: titulo,
    genero:
  )
  registrar_episodio_de_serie(episodio)
end

Dado(
  'que existe la película {string} de género {string} con identificador {string} ' \
  'que se agregó en la fecha {string}'
) do |titulo, genero, id_pelicula, fecha|
  en_fecha(fecha) do
    cargar_pelicula(id_pelicula, titulo, genero, 2010)
    expect(@response.status).to eq(201)
  end
end

Dado('que no existe un usuario registrado con usuario de Telegram {string}') do |_user_handle|
  # nada que hacer: el usuario no fue creado en el sistema
end

Cuando('{string} pide una sugerencia de película de {string}') do |email, user_handle|
  pedir_sugerencia_juntarse(email, user_handle)
end

Cuando('{string} pide una sugerencia para juntarse sin indicar usuario') do |email|
  pedir_sugerencia_juntarse(email)
end

Entonces('se le sugiere cualquiera de las películas del género ganador') do
  expect(@response.status).to eq(200)
  sugerencia = JSON.parse(@response.body)['sugerencia']
  expect(['El Padrino', 'Forrest Gump']).to include(sugerencia)
end

Entonces('se le sugiere únicamente {string}') do |titulo|
  expect(@response.status).to eq(200)
  cuerpo = JSON.parse(@response.body)
  expect(cuerpo['sugerencia']).to eq(titulo)
end

Entonces('se le sugiere cualquiera de las películas de los géneros empatados') do
  expect(@response.status).to eq(200)
  sugerencia = JSON.parse(@response.body)['sugerencia']
  expect(['El Padrino', 'Toy Story']).to include(sugerencia)
end

Entonces(
  'se le informa que {string} no vio nada todavía y se le sugiere {string}'
) do |_user_handle, titulo|
  expect(@response.status).to eq(200)
  cuerpo = JSON.parse(@response.body)
  expect(cuerpo['vio_contenido']).to be(false)
  expect(cuerpo['sugerencia']).to eq(titulo)
end

Entonces('no se le recomienda ninguna película') do
  expect(@response.status).to eq(200)
  cuerpo = JSON.parse(@response.body)
  expect(cuerpo['sugerencia']).to be_nil
end

Entonces(
  'la solicitud falla informando que falta indicar el usuario de Telegram del otro usuario ' \
  'y recomienda revisar todas las sugerencias'
) do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).not_to be_nil
end

Entonces(
  'la solicitud falla informando que {string} no está registrado en el sistema'
) do |_user_handle|
  esperar_rechazo(404, MENSAJES_VISUALIZACION[:usuario_no_registrado])
end
