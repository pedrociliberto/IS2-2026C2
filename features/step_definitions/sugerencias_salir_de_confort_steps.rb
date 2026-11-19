require 'erb'

def pedir_sugerencias_salir_de_confort(email)
  ruta = "/sugerencias/salir-de-confort?email=#{ERB::Util.url_encode(email)}"
  @response = Faraday.get(ruta, nil, HEADERS_JSON)
end

def obtener_pelicula_por_titulo(titulo)
  id = @titulos_por_id.key(titulo)
  respuesta = Faraday.get("/peliculas/#{ERB::Util.url_encode(id)}", nil, HEADERS_JSON)
  expect(respuesta.status).to eq(200)
  JSON.parse(respuesta.body)
end

Dado('que {string} vio un capítulo de {string}') do |email, id_contenido|
  notificar_visualizacion(email, "#{id_contenido}EP1")
  expect(@response.status).to eq(201)
end

Cuando('{string} quiere salir de su zona de confort') do |email|
  pedir_sugerencias_salir_de_confort(email)
end

Entonces('se le sugiere {string}') do |id|
  expect(@response.status).to eq(200)
  sugeridos = JSON.parse(@response.body)['sugerencias']
  expect(sugeridos).to contain_exactly(@titulos_por_id.fetch(id))
end

Entonces('se le sugieren {int} películas de género {string}') do |cantidad, genero|
  expect(@response.status).to eq(200)
  sugeridos = JSON.parse(@response.body)['sugerencias']
  expect(sugeridos.size).to eq(cantidad)
  sugeridos.each do |titulo|
    pelicula = obtener_pelicula_por_titulo(titulo)
    expect(pelicula['tipo']).to eq(Pelicula::TIPO)
    expect(pelicula['genero']).to eq(genero)
  end
end
