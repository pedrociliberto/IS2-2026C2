CANT_SUGERENCIAS_A_ENVIAR = 10

Dado('que está lloviendo') do
  respuesta = Faraday.post('/clima', { lloviendo: true }.to_json, HEADERS_JSON)
  expect(respuesta.status).to eq(200)
end

Dado('que no está lloviendo') do
  respuesta = Faraday.post('/clima', { lloviendo: false }.to_json, HEADERS_JSON)
  expect(respuesta.status).to eq(200)
end

def registrar_titulo(id, titulo)
  @titulos_por_id ||= {}
  @titulos_por_id[id] = titulo
end

Dado(
  'que existe la película {string} de género {string} con identificador {string}'
) do |titulo, genero, id|
  registrar_titulo(id, titulo)
  cargar_pelicula(id, titulo, genero, 2010)
  expect(@response.status).to eq(201)
end

Dado(
  'que existe la serie {string} de género {string} con identificador {string}'
) do |titulo, genero, id_serie|
  registrar_titulo(id_serie, titulo)
  episodio = SERIE_POR_DEFECTO.merge(
    id_serie:,
    id_episodio: "#{id_serie}EP1",
    titulo_serie: titulo,
    genero:
  )
  registrar_episodio_de_serie(episodio)
end

Dado(
  'que existe la miniserie {string} de género {string} con identificador {string}'
) do |titulo, genero, id_miniserie|
  registrar_titulo(id_miniserie, titulo)
  cargar_episodio_de_miniserie(
    MINISERIE_POR_DEFECTO.merge(
      id_serie: id_miniserie,
      id_episodio: "#{id_miniserie}EP1",
      titulo_serie: titulo,
      genero:
    )
  )
  expect(@response.status).to eq(201)
end

def pedir_sugerencias_distender(email)
  ruta = "/sugerencias/distender?email=#{ERB::Util.url_encode(email)}"
  @response = Faraday.get(ruta, nil, HEADERS_JSON)
end

Cuando('{string} pide sugerencias para distenderse') do |email|
  pedir_sugerencias_distender(email)
end

Cuando('{string} pide sugerencias para distenderse varias veces') do |email|
  @combinaciones_sugeridas = Array.new(CANT_SUGERENCIAS_A_ENVIAR) do
    pedir_sugerencias_distender(email)
    expect(@response.status).to eq(200)
    sugerencias = JSON.parse(@response.body)['sugerencias']
    sugerencias.sort
  end
end

Entonces('se le sugieren {string}, {string} y {string}') do |id1, id2, id3|
  expect(@response.status).to eq(200)
  sugeridos = JSON.parse(@response.body)['sugerencias']
  titulos_esperados = [id1, id2, id3].map { |id| @titulos_por_id.fetch(id) }
  expect(sugeridos).to contain_exactly(*titulos_esperados)
end

Entonces('se le sugieren {string} y {string}') do |id1, id2|
  expect(@response.status).to eq(200)
  sugeridos = JSON.parse(@response.body)['sugerencias']
  titulos_esperados = [id1, id2].map { |id| @titulos_por_id.fetch(id) }
  expect(sugeridos).to contain_exactly(*titulos_esperados)
end

Entonces('se le informa {string}') do |mensaje|
  expect(@response.status).to eq(200)
  cuerpo = JSON.parse(@response.body)
  expect(cuerpo['sugerencias']).to be_empty
  expect(cuerpo['mensaje']).to eq(mensaje) if cuerpo.key?('mensaje')
end

Entonces('la solicitud falla indicando que el usuario no está registrado') do
  esperar_rechazo(404, MENSAJES_VISUALIZACION[:usuario_no_registrado])
end

Entonces('recibe combinaciones variadas de {int} películas de drama') do |cantidad|
  expect(@combinaciones_sugeridas).to all(have_attributes(size: cantidad))
  expect(@combinaciones_sugeridas.uniq.size).to be > 1
end
