CHAT_ID = 123

def registrar_usuario(nombre, apellido, email)
  headers = { 'Content-Type' => 'application/json' }
  respuesta_put = Faraday.put("/usuarios/#{CHAT_ID}", { estado: 'registrando' }.to_json, headers)
  expect(respuesta_put.status).to eq(200)
  @response = Faraday.patch("/usuarios/#{CHAT_ID}",
                            { nombre:, apellido:, email:, estado: 'disponible' }.to_json, headers)
  expect(@response.status).to eq(200)
end

Dado('que no soy un usuario registrado') do
  # nada que hacer: la base arranca vacía
end

Cuando(
  'intento registrar una cuenta con nombre {string} apellido {string} y mail {string}'
) do |nombre, apellido, email|
  registrar_usuario(nombre, apellido, email)
end

Entonces('la cuenta se crea exitosamente') do
  respuesta = Faraday.get("/usuarios/#{CHAT_ID}")
  expect(respuesta.status).to eq(200)
  expect(JSON.parse(respuesta.body)['estado']).to eq('disponible')
end

Dado('que ya estoy registrado con nombre {string}') do |nombre|
  registrar_usuario(nombre, 'Perez', 'juanperez@gmail.com')
end

Cuando('envío un mensaje saludando') do
  @response = Faraday.get("/usuarios/#{CHAT_ID}")
end

Entonces('no se me solicita un nuevo registro') do
  expect(@response.status).to eq(200)
  expect(JSON.parse(@response.body)['estado']).to eq('disponible')
end
