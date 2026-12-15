require 'erb'

def consultar_mi_lista(email)
  ruta = "/mi-lista?email=#{ERB::Util.url_encode(email)}"
  @response = Faraday.get(ruta, nil, HEADERS_JSON)
end

def contenidos_en_respuesta
  JSON.parse(@response.body).fetch('contenidos')
end

Cuando('{string} consulta su lista') do |email|
  consultar_mi_lista(email)
end

Entonces('la consulta se completa con una lista vacía') do
  expect(@response.status).to eq(200)
  expect(contenidos_en_respuesta).to be_empty
end

Entonces('se le notifica que no tiene contenidos agregados a su lista') do
  expect(@response.status).to eq(200)
  cuerpo = JSON.parse(@response.body)
  expect(cuerpo.fetch('contenidos')).to be_empty
  expect(cuerpo['mensaje']).not_to be_empty if cuerpo.key?('mensaje')
end

Entonces('la consulta devuelve únicamente {string}') do |titulo|
  expect(@response.status).to eq(200)
  expect(contenidos_en_respuesta).to contain_exactly(titulo)
end

Entonces('la consulta devuelve {int} contenidos') do |cantidad|
  expect(@response.status).to eq(200)
  expect(contenidos_en_respuesta.size).to eq(cantidad)
end

Entonces('la consulta incluye {string}, {string} y {string}') do |titulo1, titulo2, titulo3|
  expect(@response.status).to eq(200)
  expect(contenidos_en_respuesta).to include(titulo1, titulo2, titulo3)
end
